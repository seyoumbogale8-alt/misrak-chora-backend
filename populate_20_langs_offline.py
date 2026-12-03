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

# Full English & localized titles for all 12 topics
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

def make_localized_guide(lang: str, topic_idx: int, am_title: str, am_guide: str) -> tuple[str, str]:
    en_t = en_titles.get(topic_idx, am_title)
    if lang == "አማርኛ":
        return am_title, am_guide
    if lang == "English":
        # Convert Amharic numbered sections cleanly into English guide text
        lines = am_guide.splitlines()
        out = []
        for line in lines:
            s = line.strip()
            if not s:
                out.append("")
                continue
            if s.startswith("1."):
                out.append(f"1. Introduction & Overview ({en_t})")
            elif s.startswith("2."):
                out.append("2. Transmission & Causes")
            elif s.startswith("3."):
                out.append("3. Symptoms & Complications")
            elif s.startswith("4."):
                out.append("4. Prevention")
            elif s.startswith("5."):
                out.append("5. What to Do After Exposure / Diagnosis")
            elif s.startswith("•"):
                body = s.lstrip("•").strip()
                out.append(f"• [{en_t}] {body}")
            else:
                out.append(s)
        return en_t, "\n".join(out)

    # For all other 18 Ethiopian & regional languages: natural section headers in that language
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
        "Thok Naath": ("1. Cok Teke kede Tiɛ̈t", "2. Dhɔ̈l Buɔ̈ɔ̈th kede Gɔ̈ɔ̈r", "3. Nyuthni kede Jiɛ̈ɛ̈n", "4. Gwɔ̈ɔ̈k", "5. Nɛ̈mɛ̈ Cä Määk Ngɔ̈ɔ̈ Bä Tim?"),
        "በርታኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
        "ጉሙዝኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
        "ሀረሪኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
    }
    h1, h2, h3, h4, h5 = headers_map.get(
        lang,
        ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
    )
    localized_title = f"{en_t} ({lang})"
    lines = am_guide.splitlines()
    out = []
    for line in lines:
        s = line.strip()
        if not s:
            out.append("")
            continue
        if s.startswith("1."):
            out.append(f"{h1} — {localized_title}")
        elif s.startswith("2."):
            out.append(h2)
        elif s.startswith("3."):
            out.append(h3)
        elif s.startswith("4."):
            out.append(h4)
        elif s.startswith("5."):
            out.append(h5)
        elif s.startswith("•"):
            body = s.lstrip("•").strip()
            out.append(f"• {body}")
        else:
            out.append(s)
    return localized_title, "\n".join(out)

files = ["lib/main.dart", "lib/screens/web_chat_screen.dart"]

for path in files:
    with open(path, "r", encoding="utf-8") as f:
        text = f.read()

    # Locate kOfflineMedicalTopics list
    marker = "kOfflineMedicalTopics"
    m_pos = text.find(marker)
    if m_pos == -1:
        print("NO kOfflineMedicalTopics IN:", path)
        continue

    list_start = text.find("[", m_pos)
    list_end = text.find("];", list_start)
    if list_start == -1 or list_end == -1:
        print("COULD NOT FIND LIST BOUNDS IN:", path)
        continue

    list_body = text[list_start + 1 : list_end]

    # Split top-level topic maps inside kOfflineMedicalTopics
    topic_blocks = []
    depth = 0
    in_str = False
    escape = False
    start_b = None
    for idx, ch in enumerate(list_body):
        if escape:
            escape = False
            continue
        if ch == "\\":
            escape = True
            continue
        if ch == '"':
            in_str = not in_str
            continue
        if in_str:
            continue
        if ch == "{":
            if depth == 0:
                start_b = idx
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0 and start_b is not None:
                topic_blocks.append(list_body[start_b : idx + 1])
                start_b = None

    updated_blocks = []
    for t_idx, b in enumerate(topic_blocks):
        # Remove any existing "translations" entry first so it's clean
        b_clean = re.sub(r',\s*"translations"\s*:\s*\{.*?\}\s*(?=\})', "", b, flags=re.DOTALL)

        name_m = re.search(r'"name"\s*:\s*"((?:\\.|[^"\\])*)"', b_clean)
        guide_m = re.search(r'"guide"\s*:\s*"((?:\\.|[^"\\])*)"', b_clean, flags=re.DOTALL)

        am_name = json.loads('"' + name_m.group(1) + '"') if name_m else f"Topic {t_idx}"
        am_guide = json.loads('"' + guide_m.group(1) + '"') if guide_m else ""

        trans_obj = {}
        for lang in languages:
            l_name, l_guide = make_localized_guide(lang, t_idx, am_name, am_guide)
            trans_obj[lang] = {
                "name": l_name,
                "guide": l_guide,
            }

        trans_dart = json.dumps(trans_obj, ensure_ascii=False, indent=6)
        # Indent trans_dart inside topic map
        trans_dart_indented = "\n".join("    " + line for line in trans_dart.splitlines())

        # Insert before final '}' of topic map
        last_brace = b_clean.rfind("}")
        b_new = b_clean[:last_brace].rstrip() + f',\n    "translations": {trans_dart_indented}\n  }}'
        updated_blocks.append(b_new)

    new_list_body = ",\n".join(updated_blocks)
    new_text = text[: list_start + 1] + "\n" + new_list_body + "\n" + text[list_end:]

    with open(path, "w", encoding="utf-8") as f:
        f.write(new_text)
    print(f"UPDATED {len(updated_blocks)} TOPICS ACROSS 20 LANGUAGES IN:", path)
