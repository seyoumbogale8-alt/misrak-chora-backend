import json
import re

def strip_trailing_commas(s: str) -> str:
    prev = None
    while prev != s:
        prev = s
        s = re.sub(r",\s*([}\]])", r"\1", s)
    return s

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

afar_topic_labels = {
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
}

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

        afar_name = afar_topic_labels.get(key, afar_entry.get("name", item.get("name", "")))
        afar_cat = (
            "Gersi Qokolih Kaxxamta (Maqarroh Yanih vs Biyak)"
            if ("ንጽጽር" in item.get("category", "") or key in ("lungs", "liver", "kidney"))
            else afar_entry.get("category", item.get("category", ""))
        )

        new_afar = dict(afar_entry)
        new_afar["name"] = afar_name
        new_afar["category"] = afar_cat
        if "guide" in afar_entry:
            new_afar["guide"] = afar_entry["guide"]

        if key == "lungs":
            new_afar["healthyCaption"] = "Maqarroh Yan Rooli (Healthy Lungs)"
            new_afar["diseasedCaption"] = "Sigaara Anni Biyakih Bayise Rooli (Diseased / Damaged Lungs)"
        elif key == "liver":
            new_afar["healthyCaption"] = "Saytun Kee Maqarroh Yan Tiruu (Healthy / Clean Liver)"
            new_afar["diseasedCaption"] = "Alkooli Anni Biyakih Bayise Tiruu (Alcohol-Damaged Liver)"
        elif key == "kidney":
            new_afar["healthyCaption"] = "Maqarroh Yan Kale' (Healthy Kidney)"
            new_afar["diseasedCaption"] = "Biyak Anni Bayisih Bayise Kale' (Diseased Kidney)"

        trans["Afar"] = new_afar
        item["translations"] = trans

    updated_body = json.dumps(data, ensure_ascii=False, indent=2) + ";"
    text = text[:list_start] + updated_body + text[list_end + 2 :]

    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print("RESTORED LABELS & TRANSLATED LUNG/COMPARISON AFAR IN:", path)
