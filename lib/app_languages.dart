class AppLanguages {
  static const List<String> names = [
    'አማርኛ',
    'English',
    'ትግርኛ',
    'Afaan Oromoo',
    'Afar',
    'Somali',
  ];

  static const Map<String, String> codes = {
    'አማርኛ': 'am',
    'English': 'en',
    'ትግርኛ': 'ti',
    'Afaan Oromoo': 'om',
    'Afar': 'aa',
    'Somali': 'so',
  };

  static const Map<String, Map<String, String>> _labels = {
    'am': {
      'new_chat': 'አዲስ ውይይት',
      'offline_guide': 'የሕክምና መጽሐፍ',
      'icd11_list': 'የICD-11 በሽታዎች',
      'consultation': 'የሕክምና አገልግሎት ቦታዎች',
      'hospital_info': 'የሆስፒታል መረጃ',
      'address': 'አድራሻ',
      'creator': 'ፈጣሪ',
      'chat_history': 'የውይይት ታሪክ',
      'no_recent_chats': 'የቅርብ ጊዜ ውይይት የለም',
      'select_language': 'ቋንቋ ይምረጡ',
      'ask_health_question': 'የጤና ጥያቄዎን ያስገቡ',
      'icd_search': 'የICD-11 ኮድ ወይም የበሽታ ስም ያስገቡ',
      'no_answer': 'መልስ አልተገኘም።',
      'connection_error': 'ከሰርቨር ጋር መገናኘት አልተቻለም። እባክዎ የኦፍላይን መመሪያውን ይጠቀሙ።',
      'translation_unavailable': 'ይህ ይዘት ወደ ተመረጠው ቋንቋ አልተተረጎመም።',
    },
    'en': {
      'new_chat': 'New chat',
      'offline_guide': 'Offline health guide',
      'icd11_list': 'ICD-11 diseases',
      'consultation': 'Medical care locations',
      'hospital_info': 'Hospital information',
      'address': 'Address',
      'creator': 'Creator',
      'chat_history': 'Chat history',
      'no_recent_chats': 'No recent chats',
      'select_language': 'Select language',
      'ask_health_question': 'Ask a health question',
      'icd_search': 'Enter an ICD-11 code or disease name',
      'no_answer': 'No answer was returned.',
      'connection_error':
          'Could not reach the server. Please use the offline guide.',
      'translation_unavailable':
          'This content is not available in the selected language.',
    },
    'ti': {
      'new_chat': 'ሓድሽ ዝርርብ',
      'offline_guide': 'መምርሒ ጥዕና',
      'icd11_list': 'ሕማማት ICD-11',
      'consultation': 'ቦታታት ሕክምና',
      'hospital_info': 'ሓበሬታ ሆስፒታል',
      'address': 'ኣድራሻ',
      'creator': 'ፈጣሪ',
      'chat_history': 'ታሪኽ ዝርርብ',
      'no_recent_chats': 'ቀረባ ዝርርብ የለን',
      'select_language': 'ቋንቋ ምረጽ',
      'ask_health_question': 'ሕቶ ጥዕና ሕተት',
      'icd_search': 'ኮድ ICD-11 ወይ ስም ሕማም ኣእቱ',
      'no_answer': 'መልሲ ኣይተረኽበን።',
      'connection_error': 'ናብ ሰርቨር ምትእስሳር ኣይተኻእለን። Offline መምርሒ ተጠቀም።',
      'translation_unavailable': 'እዚ ትሕዝቶ ብቋንቋ ዝተመርጸ ኣይተተርጎመን።',
    },
    'om': {
      'new_chat': 'Haasawa haaraa',
      'offline_guide': 'Qajeelfama fayyaa offline',
      'icd11_list': 'Dhukkuboota ICD-11',
      'consultation': 'Bakka tajaajila fayyaa',
      'hospital_info': 'Odeeffannoo hospitaalaa',
      'address': 'Teessoo',
      'creator': 'Uumaa',
      'chat_history': 'Seenaa haasawaa',
      'no_recent_chats': 'Haasawaan dhihoo hin jiru',
      'select_language': 'Afaan filadhu',
      'ask_health_question': 'Gaaffii fayyaa gaafadhu',
      'icd_search': 'Koodii ICD-11 ykn maqaa dhukkubaa galchi',
      'no_answer': 'Deebiin hin argamne.',
      'connection_error':
          'Serverii bira ga’uun hin danda’amne. Qajeelfama offline fayyadami.',
      'translation_unavailable': 'Qabiyyeen kun afaan filatameen hin hiikamne.',
    },
    'aa': {
      'new_chat': 'Kassa cusub',
      'offline_guide': 'Daktari qafar offline',
      'icd11_list': 'ICD-11 biyakitte',
      'consultation': 'Daktarih hinnay taqabbah',
      'hospital_info': 'Hospitalih taqab',
      'address': 'Araca',
      'creator': 'Gexsi',
      'chat_history': 'Kassa taariik',
      'no_recent_chats': 'Kassa gex hinnay',
      'select_language': 'Qafar doori',
      'ask_health_question': 'Taamoomi kee fanah gex',
      'icd_search': 'ICD-11 koodih hinnay biyak migaq gex',
      'no_answer': 'Tamaat hinnay.',
      'connection_error': 'Server fanah gex ma dandeen. Offline qafar gex.',
      'translation_unavailable': 'Taqab kee fanah tarjuma ma geytimta.',
    },
    'so': {
      'new_chat': 'Sheeko cusub',
      'offline_guide': 'Hagaha caafimaadka offline-ka',
      'icd11_list': 'Cudurrada ICD-11',
      'consultation': 'Goobaha adeegga caafimaadka',
      'hospital_info': 'Macluumaadka isbitaalka',
      'address': 'Cinwaanka',
      'creator': 'Abuuraha',
      'chat_history': 'Taariikhda sheekada',
      'no_recent_chats': 'Sheekooyin dhowaan ma jiraan',
      'select_language': 'Dooro luqadda',
      'ask_health_question': 'Weydii su’aal caafimaad',
      'icd_search': 'Geli koodhka ICD-11 ama magaca cudurka',
      'no_answer': 'Jawaab lama helin.',
      'connection_error':
          'Lama xiriiri karo server-ka. Isticmaal hagaha offline-ka ah.',
      'translation_unavailable':
          'Qoraalkan weli looma turjumin luqadda la doortay.',
    },
  };

  static String codeForName(String name) {
    final code = codes[name];
    if (code == null) {
      throw ArgumentError.value(name, 'name', 'Unsupported app language');
    }
    return code;
  }

  static String label(String languageName, String key) {
    final code = codeForName(languageName);
    return _labels[code]?[key] ?? _labels['en']![key] ?? key;
  }
}
