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

am_base = {
    "lungs": {
        "category": "የሰውነት አካላት ንጽጽር",
        "healthyCaption": "ጤናማ ሳንባ",
        "diseasedCaption": "በሲጋራ የተጎዳ ሳንባ",
    },
    "liver": {
        "category": "የሰውነት አካላት ንጽጽር",
        "healthyCaption": "ንጹሕ እና ጤናማ ጉበት",
        "diseasedCaption": "በመጠጥ የተጎዳ ጉበት",
    },
    "kidney": {
        "category": "የሰውነት አካላት ንጽጽር",
        "healthyCaption": "ጤናማ ኩላሊት",
        "diseasedCaption": "በበሽታ የተጎዳ ኩላሊት",
    },
}

afar_only = {
    "lungs": {
        "name": "Rooli",
        "category": "Gersi Qokolih Kaxxamta",
        "healthyCaption": "Maqarroh Yan Rooli",
        "diseasedCaption": "Sigaara Anni Biyakih Bayise Rooli",
    },
    "liver": {
        "name": "Tiruu",
        "category": "Gersi Qokolih Kaxxamta",
        "healthyCaption": "Saytun Kee Maqarroh Yan Tiruu",
        "diseasedCaption": "Alkooli Anni Biyakih Bayise Tiruu",
    },
    "kidney": {
        "name": "Kale'",
        "category": "Gersi Qokolih Kaxxamta",
        "healthyCaption": "Maqarroh Yan Kale'",
        "diseasedCaption": "Biyak Anni Bayisih Bayise Kale'",
    },
}

dart_lang_helper = """
String _langText(Map<dynamic, dynamic> topic, String lang, String key, String fallback) {
  final trans = topic['translations'];
  if (trans is Map) {
    final langMap = trans[lang];
    if (langMap is Map && langMap[key] != null && langMap[key].toString().trim().isNotEmpty) {
      return langMap[key].toString();
    }
  }
  return fallback;
}
"""

for path in ["lib/main.dart", "lib/screens/web_chat_screen.dart"]:
    try:
        with open(path, "r", encoding="utf-8") as f:
            text = f.read()
    except FileNotFoundError:
        print("FILE NOT FOUND:", path)
        continue

    text = re.sub(r"(?m)^ds StatefulWidget\s*\{", "class ClinicalChatScreen extends StatefulWidget {", text)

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

        # Keep base fields in Amharic only
        if key in am_base:
            item["category"] = am_base[key]["category"]
            if "healthyCaption" in item:
                item["healthyCaption"] = am_base[key]["healthyCaption"]
            if "diseasedCaption" in item:
                item["diseasedCaption"] = am_base[key]["diseasedCaption"]
        elif "ንጽጽር" in item.get("category", ""):
            item["category"] = "የሰውነት አካላት ንጽጽር"

        # Put Afar strings strictly inside translations["Afar"]
        trans = item.get("translations", {})
        afar_entry = dict(trans.get("Afar", {}))
        if key in afar_only:
            afar_entry["name"] = afar_only[key]["name"]
            afar_entry["category"] = afar_only[key]["category"]
            afar_entry["healthyCaption"] = afar_only[key]["healthyCaption"]
            afar_entry["diseasedCaption"] = afar_only[key]["diseasedCaption"]
        elif "ንጽጽር" in item.get("category", ""):
            afar_entry["category"] = "Gersi Qokolih Kaxxamta"

        trans["Afar"] = afar_entry
        item["translations"] = trans

    updated_body = json.dumps(data, ensure_ascii=False, indent=2) + ";"
    if "_langText(" not in text:
        text = text[:list_start] + updated_body + "\n\n" + dart_lang_helper + text[list_end + 2 :]
    else:
        text = text[:list_start] + updated_body + text[list_end + 2 :]

    for field in ["category", "healthyCaption", "diseasedCaption", "photoCaption"]:
        pattern = rf"Text\(\s*topic\['{field}'\]\s*\?\?\s*''\s*\)"
        replacement = f"Text(_langText(topic, selectedLang, '{field}', topic['{field}'] ?? ''))"
        text = re.sub(pattern, replacement, text)

    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print("UPDATED AMHARIC BASE + AFAR-ONLY TRANSLATIONS IN:", path)
