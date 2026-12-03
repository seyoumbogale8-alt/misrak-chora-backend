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

afar_map = {
    "lungs": {
        "name": "Rooli",
        "category": "Gersi Qokolih Kaxxamta",
        "healthyCaption": "Maqarroh Yan Rooli",
        "diseasedCaption": "Sigaara Anni Biyakih Bayise Rooli",
    },
    "respiratory": {
        "name": "Nefisih Gersi",
        "category": "Nefisih Gersi Oyti",
        "photoCaption": "Nefisih Gersi Oyti Kee Waariso",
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
    "smoking": {
        "name": "Sigaarah Bayiso",
        "category": "Sigaarah Sababih Geytima Biyak",
        "photoCaption": "Sigaarah Bayiso Kee Waariso",
    },
    "alcohol": {
        "name": "Alkoolih Bayiso",
        "category": "Alkoolih Sababih Geytima Biyak",
        "photoCaption": "Alkoolih Bayiso Kee Waariso",
    },
    "sti": {
        "name": "Gersi Gexot Geytima Biyak",
        "category": "Gersi Gexot Geytima Biyak",
        "photoCaption": "Gersi Gexot Geytima Biyak Kee Waariso",
    },
    "fever": {
        "name": "Ni'o Kee Cawwi",
        "category": "Ni'o Kee Cawwi",
        "photoCaption": "Ni'o Kee Cawwi Waariso",
    },
    "hypertension": {
        "name": "Xoxxoh Dhiibba",
        "category": "Wakti Gexot Xoxxoh Dhiibba",
        "photoCaption": "Xoxxoh Dhiibba Kee Waariso",
    },
    "diabetes": {
        "name": "Sukkari Biyak",
        "category": "Wakti Gexot Sukkari Biyak",
        "photoCaption": "Sukkari Biyak Kee Waariso",
    },
    "brain_bleed": {
        "name": "Matah Xoxxoh Gexot",
        "category": "Saqal Narvi Kee Matah Cawwi",
        "photoCaption": "Matah Xoxxoh Gexot Saqal Waariso",
    },
    "cardiac_arrest": {
        "name": "Sadi Taama Gersi",
        "category": "Saqal Sadi Cawwi",
        "photoCaption": "Sadi Taama Gersi Saqal Waariso",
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
        afar_entry = dict(trans.get("Afar", {}))
        cfg = afar_map[key]

        afar_entry["name"] = cfg["name"]
        afar_entry["category"] = cfg["category"]
        if "healthyCaption" in cfg:
            afar_entry["healthyCaption"] = cfg["healthyCaption"]
        if "diseasedCaption" in cfg:
            afar_entry["diseasedCaption"] = cfg["diseasedCaption"]
        if "photoCaption" in cfg:
            afar_entry["photoCaption"] = cfg["photoCaption"]

        trans["Afar"] = afar_entry
        item["translations"] = trans

    updated_body = json.dumps(data, ensure_ascii=False, indent=2) + ";"
    text = text[:list_start] + updated_body + text[list_end + 2 :]

    if "_langText(" not in text:
        text = text[:list_start] + updated_body + "\n\n" + dart_lang_helper + text[list_end + 2 :]

    # Replace category / healthyCaption / diseasedCaption / photoCaption Text() expressions cleanly
    text = re.sub(
        r"Text\(\s*(?:topic\['category'\]\s*\?\?\s*''|\(\(\s*topic\['translations'\][^;]*?\)\s*\))",
        "Text(_langText(topic, selectedLang, 'category', topic['category'] ?? '')",
        text,
    )
    text = re.sub(
        r"Text\(\s*(?:topic\['healthyCaption'\]\s*\?\?\s*''|\(\(\s*topic\['translations'\][^;]*?\)\s*\))",
        "Text(_langText(topic, selectedLang, 'healthyCaption', topic['healthyCaption'] ?? '')",
        text,
    )
    text = re.sub(
        r"Text\(\s*(?:topic\['diseasedCaption'\]\s*\?\?\s*''|\(\(\s*topic\['translations'\][^;]*?\)\s*\))",
        "Text(_langText(topic, selectedLang, 'diseasedCaption', topic['diseasedCaption'] ?? '')",
        text,
    )
    text = re.sub(
        r"Text\(\s*(?:topic\['photoCaption'\]\s*\?\?\s*''|\(\(\s*topic\['translations'\][^;]*?\)\s*\))",
        "Text(_langText(topic, selectedLang, 'photoCaption', topic['photoCaption'] ?? '')",
        text,
    )

    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print("UPDATED AFAR ONLY IN:", path)
