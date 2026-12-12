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
      'quick_prompt_1_label': 'ትኩሳት እና ራስ ምታት',
      'quick_prompt_1_prompt':
          'ትኩሳት እና ራስ ምታት ሲኖር ምን ሊሆን ይችላል እና ምን ማድረግ አለብኝ?',
      'quick_prompt_2_label': 'ሳል እና የመተንፈስ ችግር',
      'quick_prompt_2_prompt': 'ሳል እና የመተንፈስ ችግር ምልክቶች ምን ያመለክታሉ?',
      'quick_prompt_3_label': 'የሆድ ህመም / ተቅማጥ',
      'quick_prompt_3_prompt': 'የሆድ ህመም ወይም ተቅማጥ ሲከሰት የመጀመሪያ ጥንቃቄ ምንድን ነው?',
      'quick_prompt_4_label': 'የደረት ህመም / ድንገተኛ',
      'quick_prompt_4_prompt': 'የደረት ህመም እና የመተንፈስ እጥረት ተሰምቶኛል — ምን ማድረግ አለብኝ?',
      'disclaimer': 'ማሳሰቢያ፡ ይህ ስርዓት የጤና መረጃ እና የመጀመሪያ ደረጃ ድጋፍ ይሰጣል፤ የሐኪም ምርመራን አይተካም። ከባድ ወይም የድንገተኛ ምልክቶች ካሉ ወዲያውኑ ወደ ሆስፒታል ይሂዱ።',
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
      'quick_prompt_1_label': 'Fever and headache',
      'quick_prompt_1_prompt':
          'What could fever and headache mean, and what should I do?',
      'quick_prompt_2_label': 'Cough and breathing difficulty',
      'quick_prompt_2_prompt':
          'What might cough and breathing difficulty indicate?',
      'quick_prompt_3_label': 'Stomach pain / diarrhea',
      'quick_prompt_3_prompt':
          'What first precautions should I take for stomach pain or diarrhea?',
      'quick_prompt_4_label': 'Chest pain / emergency',
      'quick_prompt_4_prompt':
          'I have chest pain and shortness of breath — what should I do?',
      'disclaimer': 'Notice: This system provides health information and initial guidance; it does not replace a clinician. For severe or emergency symptoms, go to a hospital immediately.',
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
      'quick_prompt_1_label': 'ሓሙምን ርእሲ ምታትን',
      'quick_prompt_1_prompt':
          'ሓሙምን ርእሲ ምታትን ክኸውን ዝኽእል እንታይ እዩ ከምኡውን እንታይ ክገብር?',
      'quick_prompt_2_label': 'ሰዓልን ምትንፋስ ጸገምን',
      'quick_prompt_2_prompt': 'ሰዓልን ምትንፋስ ጸገምን እንታይ ይምልክቱ?',
      'quick_prompt_3_label': 'ሕማም ከረጺት / ተቅማጥ',
      'quick_prompt_3_prompt': 'ሕማም ከረጺት ወይ ተቅማጥ ኣሎ እንታይ መጀመርታ ጥንቃቐ ክገብር?',
      'quick_prompt_4_label': 'ሕማም ደረት / ህጹጽ',
      'quick_prompt_4_prompt': 'ሕማም ደረትን ምትንፋስ ጸገምን ኣለኒ — እንታይ ክገብር?',
      'disclaimer': 'መጠንቀቕታ፡ እዚ ስርዓት ሓበሬታ ጥዕናን መጀመርታ መምርሒን ይህብ ጥራይ እዩ፤ ምርመራ ሓኪም ኣይተካእልን። ብዙሕ ወይ ህጹጽ ምልክታት ኣለካ ብቕጽታ ናብ ሆስፒታል ኪድ።',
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
      'quick_prompt_1_label': 'Ho’aa qaamaa fi dhukkuba mataa',
      'quick_prompt_1_prompt': 'Ho’aa qaamaa fi dhukkuba mataa maaltu ta’aachuu danda’a? Maal gochuun qaba?',
      'quick_prompt_2_label': 'Qufaa fi rakkina hargansuu',
      'quick_prompt_2_prompt':
          'Mallattoon qufaa fi rakkina hargansuu maal agarsiisa?',
      'quick_prompt_3_label': 'Dhukkuba garaa / garaa kaasaa',
      'quick_prompt_3_prompt': 'Dhukkuba garaa ykn garaa kaasaa yoo qabame eegaltee maal eeguu qaba?',
      'quick_prompt_4_label': 'Dhukkuba qoma / hatattamaa',
      'quick_prompt_4_prompt':
          'Dhukkuba qoma fi rakkina hargansuu qaba — maal gochuun qaba?',
      'disclaimer': 'Hubachiisa: Sirni kun odeeffannoo fayyaa fi qajeelfama jalqabaa kenna; yaala ogeessaa hin bakka bu’u. Mallattooleen cimdanii ykn hatattamaa yoo jiraatan dafii hospitaala deemi.',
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
      'quick_prompt_1_label': 'Qad / rasu rahma',
      'quick_prompt_1_prompt': 'Qad kee rasu rahma kee yemeetelem, maal gibta?',
      'quick_prompt_2_label': 'Hinka / naba baxsa',
      'quick_prompt_2_prompt': 'Hinka kee naba baxsa mal taqabba?',
      'quick_prompt_3_label': 'Gara rahma / dibi',
      'quick_prompt_3_prompt':
          'Gara rahma hinnay dibi yemeetelem, maal gexak geytimta?',
      'quick_prompt_4_label': 'Gara qolo / emergency',
      'quick_prompt_4_prompt':
          'Gara qolo kee naba baxsa — maal gexak geytimta?',
      'disclaimer': 'Xayyow: Taqab kee taamoomi gexak daktarih qokol ma. Cimi hinnay emergency taqab yemeetelem, dakka hospital fanah gex.',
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
      'quick_prompt_1_label': 'Qandho iyo madax-xanuun',
      'quick_prompt_1_prompt':
          'Qandho iyo madax-xanuun muxuu noqon karaa, maxaan qabtaa?',
      'quick_prompt_2_label': 'Habeen iyo neefsasho adag',
      'quick_prompt_2_prompt':
          'Habeen iyo neefsasho adag muxuu tilmaami karaa?',
      'quick_prompt_3_label': 'Calool-xanuun / shuban',
      'quick_prompt_3_prompt': 'Calool-xanuun ama shuban haddii ay dhacaan, tallaabooyinka hore waa maxay?',
      'quick_prompt_4_label': 'Laab-xanuun / degdeg',
      'quick_prompt_4_prompt':
          'Laab-xanuun iyo neefsasho adag — maxaan qabtaa?',
      'disclaimer': 'Digniin: Nidaamkan wuxuu bixiyaa macluumaad caafimaad iyo hagitaan bilow ah; dhaqtarka ma beddelayo. Calaamado daran ama degdeg ah haddii ay jiraan, isla markiiba isbitaal tag.',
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
