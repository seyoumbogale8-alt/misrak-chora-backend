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
    if "liver" in s or "ጉበት" in s or "tiruu" in s:
        return "liver"
    if "kidney" in s or "ኩላሊት" in s or "kale" in s:
        return "kidney"
    return "other"

afar_three = {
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

helper_code = """
String _afarOrDefault(Map<dynamic, dynamic> topic, String lang, String field, String fallback) {
  if (lang == 'Afar') {
    final trans = topic['translations'];
    if (trans is Map && trans['Afar'] is Map) {
      final val = trans['Afar'][field];
      if (val != null && val.toString().trim().isNotEmpty) {
        return val.toString();
      }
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
        continue

    # Ensure _ScreenTier and ClinicalChatScreen declaration are intact
    text = re.sub(r"(?m)^ds StatefulWidget\s*\{", "class ClinicalChatScreen extends StatefulWidget {", text)
    if "enum _ScreenTier" not in text:
        target = "class ClinicalChatScreen extends StatefulWidget"
        idx = text.find(target)
        if idx != -1:
            text = text[:idx] + "enum _ScreenTier { compactPhone, mediumScreen, wideDesktop }\n" + text[idx:]

    m_pos = text.find("kOfflineMedicalTopics")
    if m_pos == -1:
        continue
    eq_pos = text.find("=", m_pos)
    list_start = text.find("[", eq_pos)
    list_end = text.find("];", list_start)
    if list_start == -1 or list_end == -1:
        continue

    data = json.loads(strip_trailing_commas(text[list_start : list_end + 1]))

    for item in data:
        key = detect_key(item.get("name", ""))
        if key in afar_three:
            trans = item.get("translations", {})
            afar_entry = dict(trans.get("Afar", {}))
            afar_entry["category"] = afar_three[key]["category"]
            afar_entry["healthyCaption"] = afar_three[key]["healthyCaption"]
            afar_entry["diseasedCaption"] = afar_three[key]["diseasedCaption"]
            trans["Afar"] = afar_entry
            item["translations"] = trans

    updated_body = json.dumps(data, ensure_ascii=False, indent=2) + ";"
    if "_afarOrDefault(" not in text:
        text = text[:list_start] + updated_body + "\n\n" + helper_code + text[list_end + 2 :]
    else:
        text = text[:list_start] + updated_body + text[list_end + 2 :]

    # Update only those 3 fields to use _afarOrDefault when lang == 'Afar'
    for field in ["category", "healthyCaption", "diseasedCaption"]:
        text = re.sub(
            rf"_langText\(\s*topic\s*,\s*selectedLang\s*,\s*'{field}'\s*,\s*(.+?)\s*\)",
            rf"_afarOrDefault(topic, selectedLang, '{field}', \1)",
            text,
        )
        text = re.sub(
            rf"Text\(\s*topic\['{field}'\]\s*\?\?\s*''\s*\)",
            rf"Text(_afarOrDefault(topic, selectedLang, '{field}', topic['{field}'] ?? ''))",
            text,
        )

    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print("UPDATED ONLY THE 3 AFAR FIELDS IN:", path)
