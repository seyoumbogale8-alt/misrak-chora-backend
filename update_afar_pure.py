import json
import re

afar_pure = {
    "category_comparison": "Gersi Qokolih Kaxxamta",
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
        "lungs": "Rooli",
        "respiratory": "Nefisih Gersi",
        "liver": "Tiruu",
        "kidney": "Kale'",
        "smoking": "Sigaarah Bayiso",
        "alcohol": "Alkoolih Bayiso",
        "sti": "Gersi Gexot Geytima Biyak",
        "fever": "Ni'o Kee Cawwi",
        "hypertension": "Xoxxoh Dhiibba",
        "diabetes": "Sukkari Biyak",
        "brain_bleed": "Matah Xoxxoh Gexot",
        "cardiac_arrest": "Sadi Taama Gersi",
    },
    "captions": {
        "lungs": ("Maqarroh Yan Rooli", "Sigaara Anni Biyakih Bayise Rooli"),
        "liver": ("Saytun Kee Maqarroh Yan Tiruu", "Alkooli Anni Biyakih Bayise Tiruu"),
        "kidney": ("Maqarroh Yan Kale'", "Biyak Anni Bayisih Bayise Kale'"),
    }
}

def detect_key(name_val: str) -> str:
    s = name_val.lower()
    if "lung" in s or "ሳንባ" in s or "rooli" in s:
        return "lungs"
    if "respiratory" in s or "መተንፈሻ" in s or "nefisih" in s:
        return "respiratory"
    if "liver" in s or "ጉበት" in s or "tiruu" in s:
        return "liver"
    if "kidney" in s or "ኩላሊት" in s or "kale" in s:
        return "kidney"
    if "smok" in s or "ሲጋራ" in s or "sigaarah" in s:
        return "smoking"
    if "alcohol" in s or "አልኮል" in s or "መጠጥ" in s or "alkoolih" in s:
        return "alcohol"
    if "sti" in s or "ግብረ" in s:
        return "sti"
    if "fever" in s or "ትኩሳት" in s or "ni'o" in s:
        return "fever"
    if "hypertension" in s or "ግፊት" in s or "dhiibba" in s:
        return "hypertension"
    if "diabetes" in s or "ስኳር" in s or "sukkari" in s:
        return "diabetes"
    if "brain" in s or "ጭንቅላት" in s or "matah" in s:
        return "brain_bleed"
    return "cardiac_arrest"

def detect_category_afar(cat_val: str, key: str) -> str:
    if "ንጽጽር" in cat_val or key in ("lungs", "liver", "kidney"):
        return afar_pure["category_comparison"]
    if key == "respiratory":
        return afar_pure["category_respiratory"]
    if key == "smoking":
        return afar_pure["category_smoking"]
    if key == "alcohol":
        return afar_pure["category_alcohol"]
    if key == "sti":
        return afar_pure["category_sti"]
    if key == "fever":
        return afar_pure["category_fever"]
    if key == "hypertension":
        return afar_pure["category_hypertension"]
    if key == "diabetes":
        return afar_pure["category_diabetes"]
    if key == "brain_bleed":
        return afar_pure["category_brain"]
    return afar_pure["category_cardiac"]

def strip_parens_and_amharic(text_val: str) -> str:
    s = re.sub(r"\s*\([^)]*\)", "", text_val)
    s = re.sub(r"[\u1200-\u137F]+", "", s)
    s = re.sub(r"\s*[—–-]+\s*", " ", s)
    s = re.sub(r"\s+", " ", s).strip()
    return s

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
        afar_name = afar_pure["topic_names"].get(key, strip_parens_and_amharic(afar_entry.get("name", item.get("name", ""))))
        afar_cat = strip_parens_and_amharic(detect_category_afar(item.get("category", ""), key))
        afar_guide = strip_parens_and_amharic(afar_entry.get("guide", item.get("guide", "")))

        new_afar = {
            "name": afar_name,
            "category": afar_cat,
            "guide": afar_guide,
        }
        if key in afar_pure["captions"]:
            hc, dc = afar_pure["captions"][key]
            new_afar["healthyCaption"] = strip_parens_and_amharic(hc)
            new_afar["diseasedCaption"] = strip_parens_and_amharic(dc)
        elif item.get("photoCaption"):
            new_afar["photoCaption"] = strip_parens_and_amharic(f"{afar_name} Gersi Oyti Kee Waariso")

        trans["Afar"] = new_afar
        item["translations"] = trans

    updated_body = json.dumps(data, ensure_ascii=False, indent=2) + ";"
    text = text[:list_start] + updated_body + text[list_end + 2 :]

    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print("UPDATED PURE AFAR ONLY IN:", path)
