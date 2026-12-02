HOSPITAL_LOCATION_AM = "ድሬዳዋ ከተማ፣ ኩባ ካምፕ"
HOSPITAL_LOCATION_EN = "Koba Camp, Dire Dawa, Ethiopia"
HOSPITAL_PHONE = "0252115095"
HOSPITAL_EMAIL = "eastcommandlevel3hospital@gmail.com"
HOSPITAL_FAX = "0252116704"
HOSPITAL_POSTAL_BOX = "140"

HOSPITAL_SERVICES_AM = (
    "የሆስፒታሉ ሙሉ የክፍሎችና የአገልግሎቶች ዝርዝር እዚህ የለኝም። "
    f"የሚፈልጉት አገልግሎት መኖሩን ለማረጋገጥ {HOSPITAL_PHONE} ላይ ይደውሉ።"
)
HOSPITAL_SERVICES_EN = (
    "I don't have the hospital's complete department and service list here. Call "
    f"{HOSPITAL_PHONE} to confirm whether the service you need is available."
)

HOSPITAL_RECOMMENDATION_AM = (
    "ድሬዳዋ ከተማ ከሆኑና ሕክምና እየፈለጉ ከሆነ፣ በኩባ ካምፕ የሚገኘው "
    "የምስራቅ ዕዝ ደረጃ 3 ሆስፒታል ጥሩ አማራጭ ነው። "
    f"ስለሚፈልጉት እርዳታ ለመጠየቅ {HOSPITAL_PHONE} ላይ ይደውሉ። "
    "ስለ ሆስፒታሉ አገልግሎቶች ማወቅ ከፈለጉ ይጠይቁኝ፤ ያለኝን መረጃ በደስታ እነግርዎታለሁ።"
)
HOSPITAL_RECOMMENDATION_EN = (
    "If you're in Dire Dawa and looking for care, East Command Level 3 Hospital in "
    f"Koba Camp is a good local option to consider. Call {HOSPITAL_PHONE} to ask "
    "about the care you need, and feel free to ask me if you'd like to know more "
    "about the hospital's services."
)

HOSPITAL_PRICE_AM = (
    "የአገልግሎት ዋጋ ዝርዝር በአፑ ውስጥ አልተመዘገበም። "
    f"ዋጋውን ለማወቅ በአካል ወደ ሆስፒታሉ፣ {HOSPITAL_LOCATION_AM} ይሂዱ።"
)
HOSPITAL_PRICE_EN = (
    "A price list is not stored in the app. To get current prices, visit the hospital "
    f"in person at {HOSPITAL_LOCATION_EN}."
)

HOSPITAL_LOCATION_INFO_AM = (
    f"ሆስፒታሉ በ{HOSPITAL_LOCATION_AM} ይገኛል። "
    f"ስልክ፦ {HOSPITAL_PHONE}፤ ኢሜይል፦ {HOSPITAL_EMAIL}፤ "
    f"ፋክስ፦ {HOSPITAL_FAX}፤ ፖስታ ሳጥን፦ {HOSPITAL_POSTAL_BOX}።"
)
HOSPITAL_LOCATION_INFO_EN = (
    f"The hospital is at {HOSPITAL_LOCATION_EN}. Phone: {HOSPITAL_PHONE}; "
    f"email: {HOSPITAL_EMAIL}; fax: {HOSPITAL_FAX}; postal box: {HOSPITAL_POSTAL_BOX}."
)

HOSPITAL_INFO_AM = (
    f"የምስራቅ ዕዝ ደረጃ 3 ሆስፒታል በ{HOSPITAL_LOCATION_AM} ይገኛል። "
    f"ስለ ሆስፒታሉ ለመጠየቅ {HOSPITAL_PHONE} ላይ ይደውሉ። "
    "ምስራቅ ጮራ AI ለአጠቃላይና ለጤና ጥያቄዎች ይረዳል፤ "
    "ከኢንተርኔት ውጭ የሚሰራ የሕክምና መመሪያና የICD-11 ፍለጋም አለው።"
)
HOSPITAL_INFO_EN = (
    f"East Command Level 3 Hospital is in {HOSPITAL_LOCATION_EN}. "
    f"You can call {HOSPITAL_PHONE} for information about the hospital. "
    "Misrak Chora AI can help with general and health questions, and includes an "
    "offline medical handbook and ICD-11 disease-code lookup."
)

_HOSPITAL_TERMS = (
    "ሆስፒታ", "ምስራቅ ዕዝ", "ምስራቅ እዝ", "ምስራቅ ጮራ",
    "hospital", "east command", "level 3", "misrak chora",
)
_HOSPITAL_INFO_TERMS = (
    "about", "info", "information", "service", "services", "department",
    "clinic", "treat", "treatment", "offer", "provide", "price", "cost",
    "fee", "payment", "how much", "address", "location", "located", "where", "phone",
    "contact", "fax", "postal", "hours", "open", "ambulance", "emergency",
    "what", "who", "name", "creator", "harar", "ሐረር", "ስለ", "መረጃ", "አገልግሎት",
    "ክፍል", "ሕክምና", "ዋጋ", "ክፍያ", "ስንት", "አድራሻ", "ቦታ", "የት",
    "ስልክ", "መገናኛ", "ፋክስ", "ሰዓት", "ክፍት", "ይሰጣል", "ማን",
)
_HOSPITAL_FACT_QUERY_TERMS = (
    "about", "info", "information", "service", "services", "department",
    "clinic", "offer", "provide", "price", "cost", "fee", "payment",
    "how much", "address", "location", "located", "where", "phone",
    "contact", "fax", "postal", "hours", "open", "ambulance", "emergency",
    "name", "creator", "harar", "ሐረር", "ስለ", "መረጃ", "አገልግሎት",
    "ክፍል", "ዋጋ", "ክፍያ", "ስንት", "አድራሻ", "ቦታ", "የት",
    "ስልክ", "መገናኛ", "ፋክስ", "ሰዓት", "ክፍት", "ይሰጣል", "ስም",
    "ፈጣሪ",
)
_HOSPITAL_NAMED_TERMS = (
    "ምስራቅ ዕዝ", "ምስራቅ እዝ", "ምስራቅ ጮራ",
    "east command", "level 3", "misrak chora",
)
_PRICE_TERMS = ("price", "cost", "fee", "payment", "how much", "ዋጋ", "ክፍያ", "ስንት")
_LOCATION_TERMS = ("address", "location", "located", "where", "phone", "contact", "fax", "postal", "harar", "ሐረር", "አድራሻ", "ቦታ", "የት", "ስልክ", "መገናኛ", "ፋክስ")
_SERVICE_TERMS = ("service", "department", "clinic", "treat", "treatment", "offer", "provide", "ambulance", "emergency", "አገልግሎት", "ክፍል", "ሕክምና", "ይሰጣል")


def is_hospital_recommendation_query(query: str, context: str = "") -> bool:
    text = f"{query} {context}".lower()
    has_dire_dawa = any(term in text for term in ("ድሬዳዋ", "ድሬደዋ", "dire dawa"))
    asks_where = any(
        term in text
        for term in (
            "where",
            "which hospital",
            "what hospital",
            "recommend",
            "best",
            "good hospital",
            "should i go",
            "የት",
            "ወዴት",
            "ብሄድ",
            "ሄድ",
            "ጥሩ",
        )
    )
    asks_for_care = any(
        term in text
        for term in (
            "hospital", "clinic", "treat", "medical care", "care",
            "ሆስፒታ", "ክሊኒክ", "ህክምና", "ሕክምና",
        )
    )
    return has_dire_dawa and asks_where and asks_for_care


def is_hospital_info_query(query: str, context: str = "") -> bool:
    if is_hospital_recommendation_query(query, context):
        return True
    text = f"{query} {context}".lower()
    current = (query or "").lower()
    has_hospital = any(term in text for term in _HOSPITAL_TERMS)
    asks_specific_fact = any(
        term in current for term in _HOSPITAL_FACT_QUERY_TERMS
    )
    asks_about_named_hospital = any(
        term in current for term in _HOSPITAL_NAMED_TERMS
    ) and any(term in current for term in _HOSPITAL_INFO_TERMS)
    return asks_about_named_hospital or (has_hospital and asks_specific_fact)


def hospital_info_answer(query: str, lang: str, context: str = "") -> str:
    text = (query or "").lower()
    if is_hospital_recommendation_query(query, context):
        return HOSPITAL_RECOMMENDATION_AM if lang == "am" else HOSPITAL_RECOMMENDATION_EN
    if any(term in text for term in _PRICE_TERMS):
        return HOSPITAL_PRICE_AM if lang == "am" else HOSPITAL_PRICE_EN
    if any(term in text for term in _SERVICE_TERMS):
        return HOSPITAL_SERVICES_AM if lang == "am" else HOSPITAL_SERVICES_EN
    if any(term in text for term in _LOCATION_TERMS):
        return HOSPITAL_LOCATION_INFO_AM if lang == "am" else HOSPITAL_LOCATION_INFO_EN
    return HOSPITAL_INFO_AM if lang == "am" else HOSPITAL_INFO_EN
