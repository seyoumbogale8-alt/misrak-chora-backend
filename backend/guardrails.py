import re


_BLOCKED_EN = (
    "military", "army", "weapon", "weapons", "combat", "battle", "war",
    "soldier", "warfare", "ammunition", "armed forces", "military operation",
    "religion", "religious", "faith", "god", "allah", "jesus", "bible", "quran",
    "church", "mosque", "prayer", "hindu", "buddhist", "judaism", "islam",
    "worship", "politics", "political", "politician", "election", "president",
    "parliament", "government", "vote", "voting", "campaign", "policy",
    "democracy", "political party", "porn",
    "pornography", "sexual", "sex", "masturbation", "erotic", "intercourse",
    "nudity", "nude", "orgasm", "racism", "racist", "racial", "ethnic slur",
)
_BLOCKED_AM = (
    "ወታደር", "ወታደራዊ", "ጦርነት", "ጦር", "መሳሪያ", "መሣሪያ", "ጠመንጃ",
    "ቦምብ", "ጥይት", "ስልት", "ሃይማኖት", "ሃይማኖታዊ", "እምነት", "እግዚአብሔር", "አላህ",
    "ክርስቲያን", "እስልምና", "መስጊድ", "ቤተክርስቲያን", "ጸሎት",
    "ፖለቲካ", "ፖለቲካዊ", "ፖሊሲ", "ፓርቲ", "እጩ", "ድምፅ", "መንግስት",
    "ምርጫ", "ፕሬዝዳንት", "ፓርላማ", "ወሲብ", "ወሲባዊ", "ጾታዊ",
    "የጾታ ግንኙነት", "የግብረ ሥጋ", "ዘረኝነት", "ዘረኛ", "የዘር ጥላቻ",
    "የዘር ልዩነት",
)
_HEALTH_EN = (
    "health", "medical", "doctor", "nurse", "symptom", "disease", "illness",
    "sick", "unwell", "pneumonia", "migraine", "common cold", "influenza",
    "allergy", "allergic", "vomiting", "constipation", "urine", "urinary",
    "toothache", "tooth", "earache", "eye pain", "skin", "itch", "swelling",
    "fatigue", "weakness", "sore throat", "menstruation", "period pain",
    "blood pressure", "blood sugar", "epilepsy", "arthritis", "ulcer",
    "syphilis", "gonorrhea", "gonorrhoea", "chickenpox", "measles",
    "respiratory", "pulmonary", "immune", "neurological", "lupus",
    "condition", "pain", "painful", "ache", "hurt", "hurts", "fever", "cough",
    "headache", "stomach", "chest", "breathing", "breathless", "dizzy",
    "dizziness", "nausea", "vomit", "diarrhea", "rash", "bleed", "bleeding",
    "blood", "injury", "wound", "pregnant", "pregnancy", "baby", "medicine",
    "medication", "dose", "treatment", "diagnosis", "infection", "cancer",
    "diabetes", "malaria", "typhoid", "hiv", "aids", "tuberculosis", "stroke",
    "seizure", "heart", "lung", "kidney", "liver", "icd", "medicine",
)
_HEALTH_AM = (
    "ጤና", "ሕክምና", "ህክምና", "ሐኪም", "ዶክተር", "ነርስ", "በሽታ", "ምልክት",
    "ህመም", "ሕመም", "ያመኛል", "ታምሜ", "ትኩሳት", "ሳል", "ራስ ምታት",
    "ሆድ", "ደረት", "ደም", "መተንፈስ", "ማስታወክ", "ተቅማጥ", "እርግዝና",
    "ሕፃን", "መድሃኒት", "መድኃኒት", "ውጋት", "ወባ", "ታይፎይድ", "ኮድ",
    "ኢንፌክሽን", "የጭንቅላት", "የልብ", "የሳንባ", "የኩላሊት", "የጉበት",
    "ጉንፋን", "አለርጂ", "ድካም", "ድክመት", "ማዞር", "ማሳከክ", "ሽፍታ",
    "እብጠት", "የጥርስ", "የጆሮ", "የዓይን", "የደም ግፊት", "ስኳር",
    "የወር አበባ", "የጉሮሮ", "ቁስለት", "ካንሰር", "ስትሮክ",
    "የመተንፈሻ", "መተንፈሻ", "የበሽታ መከላከያ", "ሉፐስ",
)
_APP_EN = (
    "app", "application", "creator", "developer", "who created you",
    "who is created you", "who made you", "who built you", "created this app",
    "version", "offline guide", "offline handbook", "icd-11", "icd11",
)
_APP_AM = (
    "አፕ", "አፕሊኬሽን", "መተግበሪያ", "ፈጣሪ", "ማን ፈጠረ",
    "ማን ሰራ", "ኦፍላይን መመሪያ", "አይሲዲ",
)
_IDENTITY_EN = (
    "who are you", "what is your name", "who created you", "who is created you",
    "who is your creator", "who made you", "who built you", "who developed you",
    "who created this app", "who is the creator",
)
_IDENTITY_AM = (
    "አንተ ማነህ", "አንቺ ማን ነሽ", "ማነህ", "ማን ነህ", "ማን ነሽ",
    "ስምህ ማነው", "ስምህ ማን ነው", "ማን ፈጠረህ", "ማን ሰራህ",
)
_KNOWN_APP_INFO_EN = (
    "what does this app do", "what does the app do", "what can this app do",
    "app feature", "app features", "app purpose", "what is misrak chora",
    "what is this system", "offline guide", "offline handbook",
)
_KNOWN_APP_INFO_AM = (
    "አፑ ምን ያደርጋል", "አፕሊኬሽኑ ምን", "የአፑ አገልግሎት",
    "ስርዓቱ ምን", "የምስራቅ ጮራ ምን", "ኦፍላይን መመሪያ",
)
_CONTEXTUAL_FOLLOW_UP_EN = (
    "it", "this", "that", "they", "them", "these", "those", "what about",
    "how long", "tell me more", "explain more", "continue", "since", "started",
    "still", "yes", "no",
)
_CONTEXTUAL_FOLLOW_UP_AM = (
    "ይህ", "ያ", "እሱ", "እሷ", "እነዚህ", "ከትናንት ጀምሮ", "ትናንት ጀመረ",
    "አዎ", "አይ", "ቀጥል", "ተጨማሪ",
)
_CONTEXTUAL_FOLLOW_UP_EXACT_EN = (
    "why", "when", "where", "how long", "and then", "okay", "ok",
)
_CONTEXTUAL_FOLLOW_UP_EXACT_AM = ("መቼ", "እንዴት", "ከዚያ")


def _contains_term(text: str, term: str) -> bool:
    if term.isascii():
        return re.search(
            rf"(?<![a-z0-9]){re.escape(term)}(?![a-z0-9])", text
        ) is not None
    return term in text


def _contains_any(text: str, terms: tuple[str, ...]) -> bool:
    return any(_contains_term(text, term) for term in terms)


def is_explicitly_blocked_topic(query: str) -> bool:
    text = (query or "").lower()
    return _contains_any(text, _BLOCKED_EN) or _contains_any(text, _BLOCKED_AM)


def is_health_related_query(query: str) -> bool:
    text = (query or "").lower()
    return _contains_any(text, _HEALTH_EN) or _contains_any(text, _HEALTH_AM)


def is_app_info_query(query: str) -> bool:
    text = (query or "").lower()
    return _contains_any(text, _APP_EN) or _contains_any(text, _APP_AM)


def is_identity_query(query: str) -> bool:
    text = (query or "").lower()
    return _contains_any(text, _IDENTITY_EN) or _contains_any(text, _IDENTITY_AM)


def is_known_app_info_query(query: str) -> bool:
    text = (query or "").lower()
    if _contains_any(text, _KNOWN_APP_INFO_EN) or _contains_any(
        text, _KNOWN_APP_INFO_AM
    ):
        return True
    has_icd = "icd-11" in text or "icd11" in text
    asks_about_availability = any(
        phrase in text for phrase in ("offline", "available", "included", "list")
    )
    return has_icd and asks_about_availability


def _is_contextual_follow_up(query: str) -> bool:
    text = (query or "").lower().strip()
    normalized = re.sub(r"[?!.,።፣]+$", "", text).strip()
    word_count = len(normalized.split())
    return word_count <= 8 and (
        _contains_any(text, _CONTEXTUAL_FOLLOW_UP_EN)
        or _contains_any(text, _CONTEXTUAL_FOLLOW_UP_AM)
        or normalized in _CONTEXTUAL_FOLLOW_UP_EXACT_EN
        or normalized in _CONTEXTUAL_FOLLOW_UP_EXACT_AM
    )


def identity_answer(lang: str) -> str:
    if lang == "am":
        return (
            "እኔ የምስራቅ ጮራ AI የጤና መረጃና ክሊኒካል ድጋፍ ስርዓት ነኝ። "
            "የፈጠረኝ የአይ ሲቲ ሙያተኛው አስር አለቃ ስዩም ቦጋለ ነው።"
        )
    return (
        "I am Misrak Chora AI, a health information and clinical support system. "
        "I was created by Corporal Seyoum Bogale, an ICT specialist."
    )


def known_app_info_answer(lang: str) -> str:
    if lang == "am":
        return (
            "የምስራቅ ጮራ AI አፕ የጤና መረጃና ክሊኒካል ድጋፍ ይሰጣል፣ "
            "ከኢንተርኔት ውጭ የሚሰራ የሕክምና መመሪያ አለው፣ "
            "እንዲሁም ለጤና ባለሙያዎች የICD-11 ኮድ ፍለጋ ያቀርባል።"
        )
    return (
        "Misrak Chora AI provides health information and clinical support, an offline "
        "medical handbook, and ICD-11 code lookup for health professionals."
    )


def is_in_scope_query(
    query: str,
    previous_user_query: str = "",
) -> bool:
    if is_explicitly_blocked_topic(query):
        return False
    if is_health_related_query(query) or is_app_info_query(query):
        return True
    return bool(
        previous_user_query
        and not is_explicitly_blocked_topic(previous_user_query)
        and (
            is_health_related_query(previous_user_query)
            or is_app_info_query(previous_user_query)
        )
        and _is_contextual_follow_up(query)
    )


def scope_refusal(lang: str) -> str:
    if lang == "am":
        return (
            "ይህ ስርዓት ስለ ጤናና ሕክምና ወይም በአፑ ውስጥ ስለተመዘገበ መረጃ ብቻ ይመልሳል። "
            "እባክዎ በእነዚህ ርዕሶች ላይ ይጠይቁ።"
        )
    return (
        "I can only help with health and medical questions or information stored in this app. "
        "Please ask about one of those topics."
    )


def blocked_topic_refusal(lang: str) -> str:
    if lang == "am":
        return (
            "ይቅርታ፣ ስለ ወታደራዊ፣ ሃይማኖታዊ፣ ፖለቲካዊ፣ ጾታዊ ወይም ዘረኝነት ጉዳዮች "
            "መመለስ አልተፈቀደልኝም። በዚህ ርዕስ ላይ ውይይቱን እቋርጣለሁ፤ "
            "ስለ ጤና ወይም በአፑ ውስጥ ስለተመዘገበ መረጃ መጠየቅ ይችላሉ።"
        )
    return (
        "Sorry, I’m not permitted to answer military, religious, political, sexual, or racist "
        "questions. I’ll stop this topic here; you can ask about health or information stored in the app."
    )


def is_response_language_consistent(text: str, lang: str) -> bool:
    characters = text or ""
    amharic_letters = sum(
        character.isalpha() and "\u1200" <= character <= "\u137f"
        for character in characters
    )
    latin_letters = sum(
        character.isalpha() and character.isascii()
        for character in characters
    )
    total_letters = sum(character.isalpha() for character in characters)
    if not total_letters:
        return False
    if total_letters != amharic_letters + latin_letters:
        return False
    if lang == "am":
        return amharic_letters > 0 and latin_letters / total_letters <= 0.12
    return latin_letters > 0 and amharic_letters == 0


def unknown_app_info_reply(lang: str) -> str:
    if lang == "am":
        return "ይህ መረጃ በአፑ ውስጥ አልተመዘገበም፤ ስለዚህ አልገምትም።"
    return "That information is not stored in the app, so I won't guess."
