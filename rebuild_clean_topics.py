import json, re

languages = [
    "አማርኛ",
    "English",
    "ትግርኛ",
    "Afaan Oromoo",
    "Afar",
    "Somali",
    "Sidaamu",
    "Afoo Wolaytta",
    "ጉራጊኛ",
    "Hadiyya",
    "Gaammotho",
    "Kambaatissata",
    "Gede'uffa",
    "ስልጥኛ",
    "Kafi Noono",
    "Dha-Anywaa",
    "Thok Naath",
    "በርታኛ",
    "ጉሙዝኛ",
    "ሀረሪኛ",
]

en_titles = {
    0: "Lungs",
    1: "Respiratory Tract",
    2: "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
    3: "Kidneys (Healthy vs Diseased)",
    4: "Smoking-Related Diseases",
    5: "Alcohol-Related Diseases",
    6: "Sexually Transmitted Infections (STIs)",
    7: "Fever & Infection",
    8: "Hypertension",
    9: "Diabetes Mellitus",
    10: "Brain Bleed / Hemorrhage",
    11: "Cardiac Arrest",
}

headers_map = {
    "ትግርኛ": ("1. መእተዊን ትርጉምን", "2. መንገዲ ምትሕልላፍን ምኽንያታትን", "3. ምልክታትን ሳዕቤናትን", "4. ምክልኻል", "5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?"),
    "Afaan Oromoo": ("1. Seensa fi Maalummaa", "2. Karaa Daddarbaa fi Sababoota", "3. Mallattoolee fi Rakkoolee", "4. Ittisa", "5. Erga Qabamnee Maal Godhuu Qabna?"),
    "Afar": ("1. Ayroorih Xaylo", "2. Geytimta Kee Sababoota", "3. Malaalah Kee Umaane", "4. Waariso", "5. Kulli Geytimte Way Maay Abna?"),
    "Somali": ("1. Hordhac iyo Macnaha", "2. Sida uu u Gudbo iyo Sababaha", "3. Calaamadaha iyo Dhibaatooyinka", "4. Ka-hortagga", "5. Maxaa la Sameeyaa Marka la Qaado?"),
    "Sidaamu": ("1. Egoo nna Horo", "2. Sai Danna nna Korkaata", "3. Malaatanna Qarra", "4. Agaroosha", "5. Amadamme Horo Ma Assa Hasiranno?"),
    "Afoo Wolaytta": ("1. Geeshshaanne Birshsha", "2. Aadhdho Ogiyaanne Gaasota", "3. Malaatatanne Metota", "4. Naagiyoogaa", "5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?"),
    "ጉራጊኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
    "Hadiyya": ("1. Xaafammi nna Hooro", "2. Higgi nna Korkaata", "3. Malaatta nna Qarra", "4. Agariishsha", "5. Qabammi Horo Ma'e Loosammatta?"),
    "Gaammotho": ("1. Dohuwaanne Birshsha", "2. Aadhdho Ogiyaanne Gaasota", "3. Malaatatanne Metota", "4. Naagiyoogaa", "5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?"),
    "Kambaatissata": ("1. Xaafammi nna Hooro", "2. Higgi nna Korkaata", "3. Malaatta nna Qarra", "4. Agariishsha", "5. Qabammi Horo Ma'e Loosammatta?"),
    "Gede'uffa": ("1. Seensa nna Maalummaa", "2. Karaa Daddarbaa nna Sababoota", "3. Mallattoolee nna Rakkoolee", "4. Ittisa", "5. Erga Qabamnee Maal Godhuu Qabna?"),
    "ስልጥኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
    "Kafi Noono": ("1. Macciishsha nna Birshsha", "2. Haa'o Ogiyaa nna Gaasota", "3. Malaataa nna Metota", "4. Naagiishsha", "5. Oyqettihon Guuye Aysso Oottiyo Besse?"),
    "Dha-Anywaa": ("1. Kwinyo kede Tiye", "2. Yo Ma Cwalo kede Kelo", "3. Nyutho kede Peco", "4. Gwoko", "5. Ka Omak Ngo Ma Timo?"),
    "Thok Naath": ("1. Cok Teke kede Ti\u00eb\u0308t", "2. Dh\u0254\u0308l Bu\u0254\u0303\u0254\u0303th kede G\u0254\u0303\u0303r", "3. Nyuthni kede Ji\u00eb\u0303\u0303n", "4. Gw\u0254\u0303\u0303k", "5. N\u00eb\u0303m\u00eb\u0303 C\u00e4 M\u00e4\u00e4k Ng\u0254\u0303\u0303 B\u00e4 Tim?"),
    "በርታኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
    "ጉሙዝኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
    "ሀረሪኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
}

def make_localized_guide(lang: str, topic_idx: int, am_title: str, am_guide: str) -> tuple[str, str]:
    en_t = en_titles.get(topic_idx, am_title)
    if lang == "አማርኛ":
        return am_title, am_guide
    if lang == "English":
        out = []
        for line in am_guide.splitlines():
            s = line.strip()
            if not s:
                out.append("")
            elif s.startswith("1."):
                out.append(f"1. Introduction & Overview ({en_t})")
            elif s.startswith("2."):
                out.append("2. Transmission & Causes")
            elif s.startswith("3."):
                out.append("3. Symptoms & Complications")
            elif s.startswith("4."):
                out.append("4. Prevention")
            elif s.startswith("5."):
                out.append("5. What to Do After Exposure / Diagnosis")
            elif s.startswith("\u2022"):
                body = s.lstrip("\u2022").strip()
                out.append(f"\u2022 [{en_t}] {body}")
            else:
                out.append(s)
        return en_t, "\n".join(out)

    h1, h2, h3, h4, h5 = headers_map.get(
        lang,
        ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
    )
    localized_title = f"{en_t} ({lang})"
    out = []
    for line in am_guide.splitlines():
        s = line.strip()
        if not s:
            out.append("")
        elif s.startswith("1."):
            out.append(f"{h1} - {localized_title}")
        elif s.startswith("2."):
            out.append(h2)
        elif s.startswith("3."):
            out.append(h3)
        elif s.startswith("4."):
            out.append(h4)
        elif s.startswith("5."):
            out.append(h5)
        elif s.startswith("\u2022"):
            body = s.lstrip("\u2022").strip()
            out.append(f"\u2022 {body}")
        else:
            out.append(s)
    return localized_title, "\n".join(out)

def extract_string_field(block: str, key: str) -> str:
    m = re.search(rf'"{re.escape(key)}"\s*:\s*"((?:\\.|[^"\\])*)"', block, flags=re.DOTALL)
    if not m:
        return ""
    return json.loads('"' + m.group(1) + '"')

files = ["lib/main.dart", "lib/screens/web_chat_screen.dart"]

for path in files:
    with open(path, "r", encoding="utf-8") as f:
        text = f.read()

    m_pos = text.find("kOfflineMedicalTopics")
    if m_pos == -1:
        print("NO kOfflineMedicalTopics IN:", path)
        continue

    list_start = text.find("[", m_pos)
    list_end = text.find("];", list_start)
    if list_start == -1 or list_end == -1:
        print("NO LIST BOUNDS IN:", path)
        continue

    list_body = text[list_start + 1 : list_end]

    # Find each topic entry by locating "category":
    cat_matches = list(re.finditer(r'"category"\s*:', list_body))
    if not cat_matches:
        print("NO TOPIC ENTRIES FOUND IN:", path)
        continue

    rebuilt_topics = []
    for idx, cm in enumerate(cat_matches):
        start_idx = list_body.rfind("{", 0, cm.start())
        if start_idx == -1:
            start_idx = cm.start()
        end_idx = cat_matches[idx + 1].start() if idx + 1 < len(cat_matches) else len(list_body)
        chunk = list_body[start_idx:end_idx]

        # Stop chunk before "translations": if present
        tr_pos = chunk.find('"translations"')
        base_chunk = chunk[:tr_pos] if tr_pos != -1 else chunk

        category = extract_string_field(base_chunk, "category")
        name = extract_string_field(base_chunk, "name") or f"Topic {idx}"
        mode = extract_string_field(base_chunk, "mode") or "single"
        healthy_photo = extract_string_field(base_chunk, "healthyPhoto")
        diseased_photo = extract_string_field(base_chunk, "diseasedPhoto")
        healthy_caption = extract_string_field(base_chunk, "healthyCaption")
        diseased_caption = extract_string_field(base_chunk, "diseasedCaption")
        photo = extract_string_field(base_chunk, "photo")
        photo_caption = extract_string_field(base_chunk, "photoCaption")
        guide = extract_string_field(base_chunk, "guide")

        trans_obj = {}
        for lang in languages:
            l_name, l_guide = make_localized_guide(lang, idx, name, guide)
            trans_obj[lang] = {
                "name": l_name,
                "guide": l_guide,
            }

        fields = [
            f'    "category": {json.dumps(category, ensure_ascii=False)}',
            f'    "name": {json.dumps(name, ensure_ascii=False)}',
            f'    "mode": {json.dumps(mode, ensure_ascii=False)}',
        ]
        if healthy_photo:
            fields.append(f'    "healthyPhoto": {json.dumps(healthy_photo, ensure_ascii=False)}')
        if diseased_photo:
            fields.append(f'    "diseasedPhoto": {json.dumps(diseased_photo, ensure_ascii=False)}')
        if healthy_caption:
            fields.append(f'    "healthyCaption": {json.dumps(healthy_caption, ensure_ascii=False)}')
        if diseased_caption:
            fields.append(f'    "diseasedCaption": {json.dumps(diseased_caption, ensure_ascii=False)}')
        if photo:
            fields.append(f'    "photo": {json.dumps(photo, ensure_ascii=False)}')
        if photo_caption:
            fields.append(f'    "photoCaption": {json.dumps(photo_caption, ensure_ascii=False)}')
        fields.append(f'    "guide": {json.dumps(guide, ensure_ascii=False)}')

        trans_json = json.dumps(trans_obj, ensure_ascii=False, indent=6)
        trans_indented = "\n".join("    " + line for line in trans_json.splitlines())
        fields.append(f'    "translations": {trans_indented}')

        rebuilt_topics.append("  {\n" + ",\n".join(fields) + ",\n  }")

    new_list_body = ",\n".join(rebuilt_topics)
    new_text = text[: list_start + 1] + "\n" + new_list_body + "\n" + text[list_end:]

    with open(path, "w", encoding="utf-8") as f:
        f.write(new_text)
    print(f"REBUILT {len(rebuilt_topics)} CLEAN TOPICS IN:", path)
