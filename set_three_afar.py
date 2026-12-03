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

afar_captions = {
    "lungs": ("Maqarroh Yan Rooli", "Sigaara Anni Biyakih Bayise Rooli"),
    "liver": ("Saytun Kee Maqarroh Yan Tiruu", "Alkooli Anni Biyakih Bayise Tiruu"),
    "kidney": ("Maqarroh Yan Kale'", "Biyak Anni Bayisih Bayise Kale'"),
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
        if "ንጽጽር" in item.get("category", "") or key in ("lungs", "liver", "kidney"):
            item["category"] = "Gersi Qokolih Kaxxamta"
        if key in afar_captions:
            hc, dc = afar_captions[key]
            if "healthyCaption" in item:
                item["healthyCaption"] = hc
            if "diseasedCaption" in item:
                item["diseasedCaption"] = dc

        trans = item.get("translations", {})
        afar_entry = dict(trans.get("Afar", {}))
        if "ንጽጽር" in item.get("category", "") or key in ("lungs", "liver", "kidney"):
            afar_entry["category"] = "Gersi Qokolih Kaxxamta"
        if key in afar_captions:
            hc, dc = afar_captions[key]
            afar_entry["healthyCaption"] = hc
            afar_entry["diseasedCaption"] = dc
        trans["Afar"] = afar_entry
        item["translations"] = trans

    updated_body = json.dumps(data, ensure_ascii=False, indent=2) + ";"
    text = text[:list_start] + updated_body + text[list_end + 2 :]

    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print("UPDATED 3 AFAR ITEMS IN:", path)
