import json
import re

clean_afar_bullets = {
    "lungs": [
        [
            "Rooli (Lungs) sanduqih addat yan nefisih gersi kinni; nefisne way uksijiini (O2) xoxxoh gexot culsa, kaarboon daayi'oksaayidi (CO2) kay qellih fanah yeyyee.",
            "Maqarroh yan rooli laafah yanih, miliyoonah tekkek dumaay uksijiini xoxxoh gexot yeyye uwwayti (Alveoli) le."
        ],
        [
            "Cawwih gexot geytima bakteeriya, fayrus kee faylas (meqe leemah niimooniyaay tiibi) roolih cawwih sababa yakkal.",
            "Sigaarah qiddi, cawwih wasak, biro kee keemikaalitte roolih gersi wakti gexot bayissa."
        ],
        [
            "Maqarroh akko qara (kooroh yanih annah cawwih akko), nefis xiqso kee daggaawuh madik, sanduqih xiqso kee caddo, ni'o kee laqoh madik yable.",
            "Dawa hinne way uksijiin xiqso, dumak nefisih biyak (COPD) kee kaxxa nefisih cawwih yakkal."
        ],
        [
            "Sigaara gexot uqbinna, lammat gaba qiddik (second-hand smoke) qaffot.",
            "Buqreh kee taamah araca cawwi saytunnoys, qiddi kee biro ayroorih way maask (mask) xoros, gaba culus kee waqdi le taqbi gey."
        ],
        [
            "Kaxxa nefis xiqso, sanduqih xiqso, akko biltat luk yable gersi kaxxa ni'o yable way saqal hospitaal gex.",
            "Daktari meqe dawa (antibayootik annah tiibih dawa) hinne way uqbi kee xexxa gey."
        ]
    ],
    "respiratory": [
        [
            "Nefisih gersi sonih, sonih gexot, qunqa, cawwih gexot (Trachea), birunkay kee rooli yable nizaami kinni.",
            "Cawwi saytunnoysuh, kulusuh kee ramad leemah roolih fanah yeyye."
        ],
        [
            "Nefisih fayrus kee bakteeriya qara waqdi kaxxa cawwih biltat luk, gaba luk annah wasak leemah gersi luk gexot geytima.",
            "Biro, qiddi, alarji kee cawwih biddo nefisih gexot yeyye."
        ],
        [
            "Qunqah xiqso kee kooro, qara, sonih caddo kee biltat, cawwih biddo kee ni'o yable.",
            "Cawwi gersi fanah yeyye way birunkaytis annah niimooniya yakkal."
        ],
        [
            "Qara waqdi af kee soni gaba qaffah annah tishuuh luk qaffah kee tishu meqe leemah qallay.",
            "Gaba saabuun kee lee luk taqdi gey, qiddi kee biro xiqsoys kee gexot cawwi saytunnoys."
        ],
        [
            "Meqe sissik kee lee uqbi; daktari hinne way antibayootik uma leemah hin uqbin.",
            "Nefis xiqso, sanduqih xiqso, kaxxa ni'o annah akko gersi yable way saqal cawwih buxa gex."
        ]
    ],
    "liver": [
        [
            "Tiruu (Liver) qunxo gexosuh, sumaq leemah saytunnoysuh, xoxxoh sukkari madaaluh kee meqe pirootiini uwwaysuh yan kaxxa gersi kinni. Maqarroh yan tiruu laqoh kee meetaaboolizmi dafeysa."
        ],
        [
            "Alkooli (qasri) uqbi gersi tiruut suba yayse, ni'o kee duma yakkal. Hepaataaytis fayrus (B kee C) kee duma dawa tiruu bayissa."
        ],
        [
            "Inti kee gogah maqarroh biddo (Jaundice), migdi sonah gersi xiqso annah caddo, qunxo uqbih dabe, qara kee daggaawuh yable. Dawa hinne way tiruu taama wawway yakkal."
        ],
        [
            "Alkooli uqbi gersi gexot uqbinna; xiqso leemah annah uqbi luk hin uqbin. Hepaataaytis taqbi gey, qara leemah hin geysin kee dawa daktari amri luk uqbi."
        ],
        [
            "Alkooli saqal kee gexot uqbi; daktari hinne way gersi dawa hin uqbin. Maqarroh biddo, gersi caddo annah qara yable way saqal dawa gey."
        ]
    ],
    "kidney": [
        [
            "Kale' (Kidneys) xoxxoh addak wasak kee gersi lee fincaanih luk qellih fanah yeyyee. Laqoh lee, ma'din kee xoxxoh dhiibba madaali dafeysa."
        ],
        [
            "Kaxxa xoxxoh dhiibba kee sukkari biyak waqdi hinne way kale' bayissa. Fincaanih cawwi, xaba kee daktari hinne way dawa sababa yakkal."
        ],
        [
            "Inti gersi, luk annah qara caddo, fincaanih uqbi annah biddo, daggaawuh kee nefis xiqso yable. Kaxxa bayiso wasak yaysa."
        ],
        [
            "Xoxxoh dhiibba kee sukkari uqbi madaali, meqe saytun lee uqbi, caddo xiqsoys kee dawa daktari amri luk uqbi."
        ],
        [
            "Xoxxoh, fincaan kee kale' taama madaali gey; dawa kee qunxo leemah meqe leemah gey. Caddo annah fincaan biddo yable way daktari gey."
        ]
    ],
    "smoking": [
        [
            "Sigaara uqbi nikootiini luk kaxxa sumaq kee kaansari yaysa keemikaalitte laqoh addat culsa, rooli, sadi kee xoxxoh gexot bayissa."
        ],
        [
            "Sigaara annah tumaaba uqbi kaxxa sababa kinni. Gersi mari uqba qiddi nefis (second-hand smoke) uwwayti kee gersi leemah kaxxa bayiso yakkal."
        ],
        [
            "Maqarroh akko, nefis xiqso, laqoh xiqso, sanduqih xiqso kee af/ilka biyak yable. Wakti gexot uqbi roolih biyak, sadi gersi, istirook kee kaansari yakkal."
        ],
        [
            "Sigaara annah tumaaba hin uqbin kee buqre kee taamah araca qiddik saytunnoys. Sigaarah bayiso barsiis kee meqe leemah dafeysi."
        ],
        [
            "Sigaara gersi gexot uqbi — umri gersi gexot uqbi laqoh meqe le. Rooli, xoxxoh dhiibba kee sadi madaali gey."
        ]
    ],
    "alcohol": [
        [
            "Alkooli waqdi le annah uqbi luk uqbi tiruu, sammu, qunxo, sadi kee sammuh laqoh bayissa."
        ],
        [
            "Kaxxa alkooli adda annah gersi gexot uqbi, xiqso leemah uqbi kee alkoolih gersi kaxxa sababa kinni."
        ],
        [
            "Tiruu xiqso annah maqarroh biddo, qunxo xiqso/qara, xoxxoh dhiibba uqbi, sadi biddo kee xexxa biyak yable."
        ],
        [
            "Alkooli uqbi gersi uqbi xiqsoys; gexot gersi annah kaxxa taama gersi way hin uqbin. Xiqso meqe leemah gey."
        ],
        [
            "Alkooli uqbi gersi kaxxa gersi way daktari gersi luk uqbi. Tiruu, qunxo kee xoxxoh dhiibba madaali gey."
        ]
    ],
    "sti": [
        [
            "Gersi gexot geytima biyak (STIs) kaxxa leemah gersi gexot gersi leemah geytima cawwi kinni."
        ],
        [
            "Koondomi hinne way gersi gexot, gersi leemah gey kee madaali xiqso kaxxa sababa kinni. Xoxxoh annah uwwayti fanah gersi gexot yakkal."
        ],
        [
            "Gersi biltat, fincaan gersi annah xiqso, mada/qara/xiqso annah gersi xiqso yable; gersi gexot yable way gersi gexot yakkal."
        ],
        [
            "Koondomi meqe kee waqdi le xoros, gersi leemah gey kee madaali kee meqe taqbi xoros."
        ],
        [
            "Gersi daktari hinne way dawa hin uqbin; cawwih buxa gex madaali kee dawa gey kee gersi leemah gey daktari gey."
        ]
    ],
    "fever": [
        [
            "Ni'o (Fever) laqoh kulus gersi leemah yakkal way kinni, gersi gexot laqoh fayrus, bakteeriya annah gersi cawwi luk gersi gexot yeyye."
        ],
        [
            "Nefisih cawwi, guba, wasak le lee annah qunxo gersi gexot yakkal qunxo cawwi, fincaan kee mada cawwi sababa yakkal."
        ],
        [
            "Kulus uqbi, gersi annah gersi, matah xiqso, laqoh xiqso, daggaawuh kee gersi yable. Dawa hinne way lee gersi annah kaxxa cawwi yakkal."
        ],
        [
            "Gaba saabuun kee lee luk taqdi gey, saytun lee uqbi, qunxo meqe leemah gey, guba gersi xoros kee taqbi waqdi gey."
        ],
        [
            "Meqe lee kee sissik uqbi kee sissik gey. Kaxxa annah gersi gexot ni'o, kaxxa matah xiqso, qunqa caddo, qara annah nefis xiqso yable way saqal hospitaal gex."
        ]
    ],
    "hypertension": [
        [
            "Kaxxa xoxxoh dhiibba (Hypertension) xoxxoh gexot geytima dhiibba gersi gexot yakkal biyak kinni, waqdi le madaali kaxxa meqe le."
        ],
        [
            "Kaxxa caddo xoros, laqoh gersi xiqso, gersi uqbi, xiqso, sigaara kee alkooli gersi umri kee buqreh gersi gexot yakkal."
        ],
        [
            "Gersi gexot yable way gersi gexot yakkal; dhiibba kaxxa way matah xiqso, gersi, inti gersi annah sanduqih xiqso yable. Dawa hinne way istirook, sadi gersi kee kale' gersi yakkal."
        ],
        [
            "Caddo kee caddo/gersi qunxo xiqsoys, kudura kee mudura uqbi, laqoh gersi gey, sigaara kee alkooli gersi kee xoxxoh dhiibba madaali."
        ],
        [
            "Daktari meqe xoxxoh dhiibba dawa ayro le meqe leemah uqbi (daktari hinne way hin geysin). Kaxxa matah xiqso, sanduqih xiqso annah laqoh xiqso yable way saqal gersi gey."
        ]
    ],
    "diabetes": [
        [
            "Sukkari biyak (Diabetes Mellitus) laqoh meqe insuuliini hin geysin annah meqe leemah hin xorosin xoxxoh addat yan sukkari (glukoosi) uqbi gersi gexot yakkal biyak kinni."
        ],
        [
            "Buqreh gersi, gersi uqbi, laqoh gersi xiqso kee qunxo leemah Type 2 sukkari biyak gersi uqbi. Type 1 kee gersi gexot yakkal."
        ],
        [
            "Lee gersi uqbi, gersi fincaan, kaxxa gersi annah gersi xiqso, daggaawuh, inti gersi kee mada gersi leemah hin geysin yable. Dawa hinne way inti, kale', narvi kee sadi gersi yakkal."
        ],
        [
            "Meqe gersi dafey, waqdi le laqoh gersi gey, sukkari kee gersi qunxo xiqsoys, meqe qunxo uqbi kee xoxxoh sukkari madaali."
        ],
        [
            "Meqe dawa annah insuuliini daktari gersi luk uqbi, xoxxoh sukkari madaali, luk saytun gey kee sukkari uqbi gersi gexot way saqal gersi gey."
        ]
    ],
    "brain_bleed": [
        [
            "Matah addat xoxxoh gexot (Brain Bleed / Hemorrhage) matah addat yan xoxxoh gexot gersi gexot xoxxoh sammu gersi gersi gexot kaxxa saqal biyak kinni, saqal hospitaal dawa gey."
        ],
        [
            "Madaali hinne way kaxxa xoxxoh dhiibba kaxxa sababa yakkal. Matah gersi/gersi, xoxxoh gersi xiqso kee xoxxoh gersi dawa gersi sababa yakkal."
        ],
        [
            "Gersi gexot kee kaxxa matah xiqso, qara, gersi/gaba annah luk gersi gexot/xiqso, gersi annah inti gersi, gersi annah gersi gexot yable."
        ],
        [
            "Xoxxoh dhiibba waqdi le madaali, sigaara kee kaxxa alkooli gersi, gersi/gersi xoros kee gersi gersi gey."
        ],
        [
            "Waqti hin geysin saqal hospitaal gex; gersi gersi hin geysin. Daktari amri hinne way dawa annah qunxo/lee gersi luk hin culsin."
        ]
    ],
    "cardiac_arrest": [
        [
            "Sadi taama gersi (Cardiac Arrest) sadih gersi nizaami gersi gexot gersi sadi xoxxoh gersi taama gersi gexot kaxxa saqal biyak kinni, saqal gersi laqoh gey."
        ],
        [
            "Sadih xoxxoh gersi/sadi xiqso kee kaxxa sadi gersi biddo kaxxa sababa yakkal. Sadi gersi xiqso, kaxxa nefis xiqso annah gersi yakkal."
        ],
        [
            "Gersi gersi kee gersi hin geysin, meqe nefis gersi kee sadi gersi gersi gexot yable. Sissik daqiiqa addat gersi hin geysin rabi yakkal."
        ],
        [
            "Xoxxoh dhiibba, sukkari kee koolestrooli madaali; sigaara gersi, meqe qunxo kee ispoorti gey kee CPR gersi gersi gey."
        ],
        [
            "Saqal saqal gersi gey. Gersi gersi hin geysin kee meqe leemah hin nefis way CPR sadi gersi saqal gey kee hospitaal gey."
        ]
    ]
}

titles = ("1. Ayroorih Xaylo", "2. Geytimta Kee Sababoota", "3. Malaalah Kee Umaane", "4. Waariso", "5. Kulli Geytimte Way Maay Abna?")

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

def build_afar_guide(key: str) -> str:
    b_list = clean_afar_bullets[key]
    secs = [titles[i] + "\n" + "\n".join(f"• {x}" for x in b_list[i]) for i in range(5)]
    return "\n\n".join(secs)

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

    raw_json_body = strip_trailing_commas(text[list_start : list_end + 1])
    data = json.loads(raw_json_body)

    for item in data:
        key = detect_key(item.get("name", ""))
        afar_guide = build_afar_guide(key)
        trans = item.get("translations", {})
        afar_entry = trans.get("Afar", {})
        afar_name = afar_entry.get("name", item.get("name", ""))
        trans["Afar"] = {
            "name": afar_name,
            "guide": afar_guide,
        }
        item["translations"] = trans

    updated_body = json.dumps(data, ensure_ascii=False, indent=2) + ";"
    updated = text[:list_start] + updated_body + text[list_end + 2 :]
    with open(path, "w", encoding="utf-8") as f:
        f.write(updated)
    print("UPDATED FULL AFAR GUIDE IN:", path)
