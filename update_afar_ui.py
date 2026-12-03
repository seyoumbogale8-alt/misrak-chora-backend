import json
import re

afar_ui_map = {
    "category_comparison": "Gersi Qokolih Kaxxamta (Maqarroh Yanih vs Biyak)",
    "category_respiratory": "Nefisih Gersi Oyti",
    "category_smoking": "Sigaarah Sababih Geytima Biyak",
    "category_alcohol": "Alkoolih Sababih Geytima Biyak",
    "category_sti": "Gersi Gexot Geytima Biyak",
    "category_fever": "Ni'o Kee Cawwi",
    "category_hypertension": "Wakti Gexot Xoxxoh Dhiibba",
    "category_diabetes": "Wakti Gexot Sukkari Biyak",
    "category_brain": "Saqal Narvi Kee Matah Cawwi",
    "category_cardiac": "Saqal Sadi Cawwi",
    "topic_names": {
        "lungs": "Rooli (Lungs)",
        "respiratory": "Nefisih Gersi (Respiratory Tract)",
        "liver": "Tiruu (Liver — Maqarroh Tiruu vs Alkoolih Bayise)",
        "kidney": "Kale' (Kidneys — Maqarroh vs Biyak)",
        "smoking": "Sigaarah Bayiso (Smoking-Related Diseases)",
        "alcohol": "Alkoolih Bayiso (Alcohol-Related Diseases)",
        "sti": "Gersi Gexot Geytima Biyak (STIs)",
        "fever": "Ni'o Kee Cawwi (Fever & Infection)",
        "hypertension": "Xoxxoh Dhiibba (Hypertension)",
        "diabetes": "Sukkari Biyak (Diabetes Mellitus)",
        "brain_bleed": "Matah Xoxxoh Gexot (Brain Bleed / Hemorrhage)",
        "cardiac_arrest": "Sadi Taama Gersi (Cardiac Arrest)",
    },
    "captions": {
        "lungs": ("Maqarroh Yan Rooli (Healthy Lungs)", "Sigaara Anni Biyakih Bayise Rooli (Diseased / Damaged Lungs)"),
        "liver": ("Saytun Kee Maqarroh Yan Tiruu (Healthy / Clean Liver)", "Alkooli Anni Biyakih Bayise Tiruu (Alcohol-Damaged Liver)"),
        "kidney": ("Maqarroh Yan Kale' (Healthy Kidney)", "Biyak Anni Bayisih Bayise Kale' (Diseased Kidney)"),
    }
}

def detect_key(name_val: str) -> str:
    s = name_val.lower()
    if "lung" in s or "ሳንባ" in s:
        return "lungs"
    if "respiratory" in s or "መተንፈሻ" in s:
        return "respiratory"
    if "liver" in s or "ጉበት" in s:
        return "liver"
    if "kidney" in s or "ኩላሊት" in s:
        return "kidney"
    if "smok" in s or "ሲጋራ" in s:
        return "smoking"
    if "alcohol" in s or "አልኮል" in s or "መጠጥ" in s:
        return "alcohol"
    if "sti" in s or "ግብረ" in s:
        return "sti"
    if "fever" in s or "ትኩሳት" in s:
        return "fever"
    if "hypertension" in s or "ግፊት" in s:
        return "hypertension"
    if "diabetes" in s or "ስኳር" in s:
        return "diabetes"
    if "brain" in s or "ጭንቅላት" in s:
        return "brain_bleed"
    return "cardiac_arrest"

def detect_category_afar(cat_val: str, key: str) -> str:
    if "ንጽጽር" in cat_val or key in ("lungs", "liver", "kidney"):
        return afar_ui_map["category_comparison"]
    if key == "respiratory":
        return afar_ui_map["category_respiratory"]
    if key == "smoking":
        return afar_ui_map["category_smoking"]
    if key == "alcohol":
        return afar_ui_map["category_alcohol"]
    if key == "sti":
        return afar_ui_map["category_sti"]
    if key == "fever":
        return afar_ui_map["category_fever"]
    if key == "hypertension":
        return afar_ui_map["category_hypertension"]
    if key == "diabetes":
        return afar_ui_map["category_diabetes"]
    if key == "brain_bleed":
        return afar_ui_map["category_brain"]
    return afar_ui_map["category_cardiac"]

def strip_trailing_commas(s: str) -> str:
    prev = None
    while prev != s:
        prev = s
        s = re.sub(r",\s*([}\]])", r"\1", s)
    return s

for path in ["lib/main.dart", "lib/screens/web_chat_screen.dart"]:
    with open(path, "r", encoding="utf-8") as f:
        text = f.read()

    m_pos = text.find("kOfflineMedicalTopics")
    if m_pos == -1:
        print("NO kOfflineMedicalTopics IN:", path)
        continue
    eq_pos = text.find("=", m_pos)
    list_start = text.find("[", eq_pos)
    list_end = text.find("];", list_start)
    if list_start == -1 or list_end == -1:
        print("BOUNDS NOT FOUND IN:", path)
        continue

    data = json.loads(strip_trailing_commas(text[list_start : list_end + 1]))

    for item in data:
        key = detect_key(item.get("name", ""))
        trans = item.get("translations", {})
        afar_entry = trans.get("Afar", {})
        afar_name = afar_ui_map["topic_names"].get(key, afar_entry.get("name", item.get("name", "")))
        afar_cat = detect_category_afar(item.get("category", ""), key)

        new_afar = {
            "name": afar_name,
            "category": afar_cat,
            "guide": afar_entry.get("guide", item.get("guide", "")),
        }
        if key in afar_ui_map["captions"]:
            hc, dc = afar_ui_map["captions"][key]
            new_afar["healthyCaption"] = hc
            new_afar["diseasedCaption"] = dc
        elif item.get("photoCaption"):
            new_afar["photoCaption"] = f"{afar_name} — Gersi Oyti Kee Waariso"

        trans["Afar"] = new_afar
        item["translations"] = trans

    updated_body = json.dumps(data, ensure_ascii=False, indent=2) + ";"
    text = text[:list_start] + updated_body + text[list_end + 2 :]

    # Make sure category and captions read from selected language translation if available
    text = text.replace(
        "topic['category'] ?? ''",
        "((topic['translations'] is Map && topic['translations'][selectedLang] is Map && topic['translations'][selectedLang]['category'] != null) ? topic['translations'][selectedLang]['category'] : (topic['category'] ?? ''))"
    )
    text = text.replace(
        "topic['healthyCaption'] ?? ''",
        "((topic['translations'] is Map && topic['translations'][selectedLang] is Map && topic['translations'][selectedLang]['healthyCaption'] != null) ? topic['translations'][selectedLang]['healthyCaption'] : (topic['healthyCaption'] ?? ''))"
    )
    text = text.replace(
        "topic['diseasedCaption'] ?? ''",
        "((topic['translations'] is Map && topic['translations'][selectedLang] is Map && topic['translations'][selectedLang]['diseasedCaption'] != null) ? topic['translations'][selectedLang]['diseasedCaption'] : (topic['diseasedCaption'] ?? ''))"
    )
    text = text.replace(
        "topic['photoCaption'] ?? ''",
        "((topic['translations'] is Map && topic['translations'][selectedLang] is Map && topic['translations'][selectedLang]['photoCaption'] != null) ? topic['translations'][selectedLang]['photoCaption'] : (topic['photoCaption'] ?? ''))"
    )

    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print("UPDATED FULL AFAR UI + CAPTIONS + CATEGORY IN:", path)
