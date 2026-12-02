HOSPITAL_LOCATION_AM = "ድሬዳዋ ከተማ፣ ኩባ ካምፕ"
HOSPITAL_LOCATION_EN = "Koba Camp, Dire Dawa, Ethiopia"
HOSPITAL_PHONE = "0252115095"
HOSPITAL_EMAIL = "eastcommandlevel3hospital@gmail.com"
HOSPITAL_FAX = "0252116704"
HOSPITAL_POSTAL_BOX = "140"

_APP_SERVICES_AM = (
    "በአፑ የተመዘገቡ አገልግሎቶች፦ የጤና መረጃና ክሊኒካል ድጋፍ፣ "
    "ከኢንተርኔት ውጭ የሚሰራ የሕክምና መመሪያ፣ እና የICD-11 የበሽታ ኮድ ፍለጋ።"
)
_APP_SERVICES_EN = (
    "App services recorded here are health information and clinical support, "
    "an offline medical handbook, and ICD-11 disease-code lookup."
)

HOSPITAL_SERVICES_AM = (
    f"{_APP_SERVICES_AM} የሆስፒታሉ ሙሉ የሕክምና ክፍሎችና አገልግሎቶች ዝርዝር "
    "በአፑ ውስጥ አልተመዘገበም፤ ስለዚህ አልገምትም። ሙሉውን ዝርዝር በቀጥታ "
    f"በሆስፒታሉ {HOSPITAL_LOCATION_AM} ያረጋግጡ።"
)
HOSPITAL_SERVICES_EN = (
    f"{_APP_SERVICES_EN} The app does not contain the hospital's complete clinical "
    "department and service list, so I won't guess. Please confirm the full list "
    f"directly with the hospital at {HOSPITAL_LOCATION_EN}."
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
    "የምስራቅ ዕዝ ደረጃ 3 ሆስፒታል፦\n"
    f"ቦታ፦ {HOSPITAL_LOCATION_AM}።\n"
    f"መገናኛ፦ {HOSPITAL_PHONE}፣ {HOSPITAL_EMAIL}፣ ፋክስ {HOSPITAL_FAX}፣ "
    f"ፖስታ ሳጥን {HOSPITAL_POSTAL_BOX}።\n"
    "የስርዓቱ ስም፦ ምስራቅ ጮራ AI።\n"
    "ፈጣሪ፦ አስር አለቃ ስዩም ቦጋለ፣ የአይ ሲቲ ሙያተኛ።\n"
    f"{_APP_SERVICES_AM}\n"
    "የሆስፒታሉ ሙሉ የሕክምና አገልግሎትና ዋጋ ዝርዝር በአፑ ውስጥ አልተመዘገበም፤ "
    "ዋጋ ለማወቅ በአካል ሆስፒታሉን ይጎብኙ።"
)
HOSPITAL_INFO_EN = (
    "East Command Level 3 Hospital:\n"
    f"Location: {HOSPITAL_LOCATION_EN}.\n"
    f"Contact: {HOSPITAL_PHONE}; {HOSPITAL_EMAIL}; fax {HOSPITAL_FAX}; "
    f"postal box {HOSPITAL_POSTAL_BOX}.\n"
    "System: Misrak Chora AI.\n"
    "Creator: Corporal Seyoum Bogale, an ICT specialist.\n"
    f"{_APP_SERVICES_EN}\n"
    "The complete hospital clinical-service and price lists are not stored in the app. "
    "Visit the hospital for current prices."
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
_PRICE_TERMS = ("price", "cost", "fee", "payment", "how much", "ዋጋ", "ክፍያ", "ስንት")
_LOCATION_TERMS = ("address", "location", "located", "where", "phone", "contact", "fax", "postal", "harar", "ሐረር", "አድራሻ", "ቦታ", "የት", "ስልክ", "መገናኛ", "ፋክስ")
_SERVICE_TERMS = ("service", "department", "clinic", "treat", "treatment", "offer", "provide", "ambulance", "emergency", "አገልግሎት", "ክፍል", "ሕክምና", "ይሰጣል")


def is_hospital_info_query(query: str, context: str = "") -> bool:
    text = f"{query} {context}".lower()
    current = (query or "").lower()
    has_hospital = any(term in text for term in _HOSPITAL_TERMS)
    asks_info = any(term in current for term in _HOSPITAL_INFO_TERMS)
    return has_hospital and asks_info


def hospital_info_answer(query: str, lang: str) -> str:
    text = (query or "").lower()
    if any(term in text for term in _PRICE_TERMS):
        return HOSPITAL_PRICE_AM if lang == "am" else HOSPITAL_PRICE_EN
    if any(term in text for term in _SERVICE_TERMS):
        return HOSPITAL_SERVICES_AM if lang == "am" else HOSPITAL_SERVICES_EN
    if any(term in text for term in _LOCATION_TERMS):
        return HOSPITAL_LOCATION_INFO_AM if lang == "am" else HOSPITAL_LOCATION_INFO_EN
    return HOSPITAL_INFO_AM if lang == "am" else HOSPITAL_INFO_EN
