const String _hospitalInfoAmharic =
    'የምስራቅ ዕዝ ደረጃ 3 ሆስፒታል በድሬዳዋ ከተማ፣ ኩባ ካምፕ ይገኛል። '
    'ስለ ሆስፒታሉ ለመጠየቅ 0252115095 ላይ ይደውሉ። '
    'ምስራቅ ጮራ AI ለአጠቃላይና ለጤና ጥያቄዎች ይረዳል፤ '
    'ከኢንተርኔት ውጭ የሚሰራ የሕክምና መመሪያና የICD-11 ፍለጋም አለው။';

const String _hospitalInfoEnglish =
    'East Command Level 3 Hospital is in Koba Camp, Dire Dawa. '
    'Call 0252115095 for information about the hospital. '
    'Misrak Chora AI can help with general and health questions, and includes an '
    'offline medical handbook and ICD-11 disease-code lookup.';

const String _hospitalRecommendationAmharic =
    'ድሬዳዋ ከተማ ከሆኑና ሕክምና እየፈለጉ ከሆነ፣ በኩባ ካምፕ የሚገኘው '
    'የምስራቅ ዕዝ ደረጃ 3 ሆስፒታል ጥሩ አማራጭ ነው። '
    'ስለሚፈልጉት እርዳታ ለመጠየቅ 0252115095 ላይ ይደውሉ። '
    'ስለ አገልግሎቶቹ ማወቅ ከፈለጉ ይጠይቁኝ፤ ያለኝን መረጃ በደስታ እነግርዎታለሁ።';

const String _hospitalRecommendationEnglish =
    "If you're in Dire Dawa and looking for care, East Command Level 3 Hospital in "
    'Koba Camp is a good local option to consider. Call 0252115095 to ask about '
    "the care you need, and feel free to ask me if you'd like to know more about "
    "the hospital's services.";

const String _hospitalServicesAmharic =
    'የሆስፒታሉ ሙሉ የክፍሎችና የአገልግሎቶች ዝርዝር እዚህ የለኝም። '
    'የሚፈልጉት አገልግሎት መኖሩን ለማረጋገጥ 0252115095 ላይ ይደውሉ።';

const String _hospitalServicesEnglish =
    "I don't have the hospital's complete department and service list here. Call "
    '0252115095 to confirm whether the service you need is available.';

const Map<String, dynamic> offlineHospitalInfoData = {
  'name': 'ምስራቅ ዕዝ ደረጃ 3 ሆስፒታል',
  'location': 'ድሬዳዋ ከተማ፣ ኩባ ካምፕ',
  'description': _hospitalInfoAmharic,
};

bool isHospitalInfoQuestion(String question) {
  final query = question.toLowerCase();
  if (_isDireDawaHospitalRecommendationQuestion(query)) return true;
  const hospitalTerms = [
    'ሆስፒታ',
    'ምስራቅ ዕዝ',
    'ምስራቅ ጮራ',
    'hospital',
    'east command',
    'misrak chora',
  ];
  const infoTerms = [
    'about',
    'info',
    'information',
    'service',
    'purpose',
    'name',
    'creator',
    'created',
    'address',
    'location',
    'located',
    'harar',
    'ሐረር',
    'where',
    'ስለ',
    'መረጃ',
    'አገልግሎት',
    'ስም',
    'ፈጣሪ',
    'አድራሻ',
    'የት',
  ];
  const namedHospitalTerms = [
    'east command',
    'level 3',
    'misrak chora',
    'ምስራቅ ዕዝ',
    'ምስራቅ እዝ',
    'ምስራቅ ጮራ',
  ];
  const hospitalFactTerms = [
    'service',
    'services',
    'department',
    'clinic',
    'offer',
    'provide',
    'price',
    'cost',
    'address',
    'location',
    'located',
    'where',
    'phone',
    'contact',
    'hours',
    'open',
    'ሐረር',
    'ስለ',
    'መረጃ',
    'አገልግሎት',
    'ክፍል',
    'ዋጋ',
    'አድራሻ',
    'ቦታ',
    'የት',
    'ስልክ',
    'ሰዓት',
    'ክፍት',
  ];

  final namesHospital = namedHospitalTerms.any(query.contains);
  final refersToHospital =
      query.contains('the hospital') ||
      query.contains('our hospital') ||
      query.contains('hospital\'s') ||
      query.contains('ሆስፒታሉ') ||
      query.contains('ሆስፒታችን');
  final mentionsHospital = hospitalTerms.any(query.contains);
  final asksSpecificFact = hospitalFactTerms.any(query.contains);
  final asksAboutNamedHospital = namesHospital && infoTerms.any(query.contains);
  return asksAboutNamedHospital ||
      ((mentionsHospital || refersToHospital) && asksSpecificFact);
}

String hospitalInfoOfflineAnswer(String question) {
  final query = question.toLowerCase();
  if (_isDireDawaHospitalRecommendationQuestion(query)) {
    return _containsAmharic(question)
        ? _hospitalRecommendationAmharic
        : _hospitalRecommendationEnglish;
  }
  if (_asksAboutHospitalServices(query)) {
    return _containsAmharic(question)
        ? _hospitalServicesAmharic
        : _hospitalServicesEnglish;
  }

  return _containsAmharic(question)
      ? _hospitalInfoAmharic
      : _hospitalInfoEnglish;
}

bool _isDireDawaHospitalRecommendationQuestion(String query) {
  final hasDireDawa =
      query.contains('ድሬዳዋ') ||
      query.contains('ድሬደዋ') ||
      query.contains('dire dawa');
  final asksWhere = [
    'where',
    'which hospital',
    'what hospital',
    'recommend',
    'best',
    'good hospital',
    'should i go',
    'የት',
    'ወዴት',
    'ብሄድ',
    'ሄድ',
    'ጥሩ',
  ].any(query.contains);
  final asksForCare = [
    'hospital',
    'clinic',
    'treat',
    'medical care',
    'care',
    'ሆስፒታ',
    'ክሊኒክ',
    'ህክምና',
    'ሕክምና',
  ].any(query.contains);
  return hasDireDawa && asksWhere && asksForCare;
}

bool _asksAboutHospitalServices(String query) => [
  'service',
  'department',
  'clinic',
  'offer',
  'provide',
  'አገልግሎት',
  'ክፍል',
].any(query.contains);

bool _containsAmharic(String text) {
  final amharicLetters = text.runes
      .where((rune) => rune >= 0x1200 && rune <= 0x137F)
      .length;
  final latinLetters = RegExp(r'[A-Za-z]').allMatches(text).length;
  return amharicLetters > latinLetters;
}
