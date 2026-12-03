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

amharic_defaults = {
    "lungs": {
        "category": "የሰውነት አካላት ንጽጽር (ጤናማ vs በሽታ)",
        "healthyCaption": "ጤናማ ሳንባ (Healthy Lungs)",
        "diseasedCaption": "በሲጋራ ወይም በበሽታ የተጎዳ ሳንባ (Diseased / Damaged Lungs)",
    },
    "liver": {
        "category": "የሰውነት አካላት ንጽጽር (ጤናማ vs በሽታ)",
        "healthyCaption": "ንጹሕ እና ጤናማ ጉበት (Healthy / Clean Liver)",
        "diseasedCaption": "በመጠጥ (አልኮል) ወይም በበሽታ የተጎዳ ጉበት (Alcohol-Damaged Liver)",
    },
    "kidney": {
        "category": "የሰውነት አካላት ንጽጽር (ጤናማ vs በሽታ)",
        "healthyCaption": "ጤናማ ኩላሊት (Healthy Kidney)",
        "diseasedCaption": "በበሽታ ወይም በጉዳት የተጠቃ ኩላሊት (Diseased Kidney)",
    },
}

afar_specific = {
    "lungs": {
        "category": "Gersi Qokolih Kaxxamta",
        "healthyCaption": "Maqarroh Yan Rooli",
        "diseasedCaption": "Sigaara Anni Biyakih Bayise Rooli",
    },
    "liver": {
        "category": "Gersi Qokolih Kaxxamta",
        "healthyCaption": "Saytun Kee Maqarroh Yan Tiruu",
        "diseasedCaption": "Alkooli Anni Biyakih Bayise Tiruu",
    },
    "kidney": {
        "category": "Gersi Qokolih Kaxxamta",
        "healthyCaption": "Maqarroh Yan Kale'",
        "diseasedCaption": "Biyak Anni Bayisih Bayise Kale'",
    },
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

        # Restore base/Amharic fields so Amharic & other languages are NOT overwritten with Afar
        if key in amharic_defaults:
            item["category"] = amharic_defaults[key]["category"]
            if "healthyCaption" in item:
                item["healthyCaption"] = amharic_defaults[key]["healthyCaption"]
            if "diseasedCaption" in item:
                item["diseasedCaption"] = amharic_defaults[key]["diseasedCaption"]
        elif item.get("category", "").startswith("Gersi "):
            item["category"] = "የሰውነት አካላት ንጽጽር (ጤናማ vs በሽታ)"

        # Put Afar-only strings inside translations["Afar"]
        trans = item.get("translations", {})
        afar_entry = dict(trans.get("Afar", {}))
        if key in afar_specific:
            afar_entry["category"] = afar_specific[key]["category"]
            afar_entry["healthyCaption"] = afar_specific[key]["healthyCaption"]
            afar_entry["diseasedCaption"] = afar_specific[key]["diseasedCaption"]
        elif "ንጽጽር" in item.get("category", ""):
            afar_entry["category"] = "Gersi Qokolih Kaxxamta"

        trans["Afar"] = afar_entry
        item["translations"] = trans

    updated_body = json.dumps(data, ensure_ascii=False, indent=2) + ";"
    text = text[:list_start] + updated_body + text[list_end + 2 :]

    # Ensure UI reads per-language category and captions when available, falling back to base topic fields
    text = re.sub(
        r"\(\(\s*topic\['translations'\]\s+is\s+Map\s*&&\s*topic\['translations'\]\[selectedLang\]\s+is\s+Map\s*&&\s*topic\['translations'\]\[selectedLang\]\['category'\]\s*!=\s*null\s*\)\s*\?\s*topic\['translations'\]\[selectedLang\]\['category'\]\s*:\s*\(topic\['category'\]\s*\?\?\s*''\)\s*\)",
        "((topic['translations'] is Map && topic['translations'][selectedLang] is Map && topic['translations'][selectedLang]['category'] != null) ? topic['translations'][selectedLang]['category'] : (topic['category'] ?? ''))",
        text,
    )
    text = text.replace(
        "topic['category'] ?? ''",
        "((topic['translations'] is Map && topic['translations'][selectedLang] is Map && topic['translations'][selectedLang]['category'] != null) ? topic['translations'][selectedLang]['category'] : (topic['category'] ?? ''))",
    )
    text = text.replace(
        "topic['healthyCaption'] ?? ''",
        "((topic['translations'] is Map && topic['translations'][selectedLang] is Map && topic['translations'][selectedLang]['healthyCaption'] != null) ? topic['translations'][selectedLang]['healthyCaption'] : (topic['healthyCaption'] ?? ''))",
    )
    text = text.replace(
        "topic['diseasedCaption'] ?? ''",
        "((topic['translations'] is Map && topic['translations'][selectedLang] is Map && topic['translations'][selectedLang]['diseasedCaption'] != null) ? topic['translations'][selectedLang]['diseasedCaption'] : (topic['diseasedCaption'] ?? ''))",
    )

    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print("PER-LANGUAGE ISOLATED AFAR IN:", path)
