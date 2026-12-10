class OfflineIcd11Search {
  static const Map<String, Map<String, String>> _labels = {
    'am': {
      'prompt': 'የICD-11 ኮድ ወይም የበሽታ ስም ያስገቡ።',
      'dataUnavailable': 'የOffline ICD-11 ዳታ አልተገኘም። እባክዎ የአፑን ጭነት ያረጋግጡ።',
      'notFound': 'ለ “{query}” ተዛማጅ በሽታ አልተገኘም።',
      'details': 'የበሽታ ዝርዝር መረጃ',
      'code': 'ኮድ',
      'disease': 'በሽታ',
      'chapter': 'ምዕራፍ',
      'synonyms': 'ተመሳሳይ ስሞች',
      'description': 'መግለጫ',
      'additional': 'ተጨማሪ መረጃ',
      'missing': 'በኦፍላይን መዝገቡ ውስጥ ዝርዝር መግለጫ የለም።',
      'matches': 'የተገኙ ውጤቶች',
    },
    'en': {
      'prompt': 'Enter an ICD-11 code or disease name.',
      'dataUnavailable': 'Offline ICD-11 data is unavailable. Please check the app installation.',
      'notFound': 'No matching disease was found for "{query}".',
      'details': 'Disease details',
      'code': 'Code',
      'disease': 'Disease',
      'chapter': 'Chapter',
      'synonyms': 'Other names',
      'description': 'Description',
      'additional': 'Additional information',
      'missing': 'No detailed description is available in this offline record.',
      'matches': 'Matching results',
    },
    'ti': {
      'prompt': 'ኮድ ICD-11 ወይ ስም እቲ ሕማም ኣእትዉ።',
      'dataUnavailable': 'ናይ Offline ICD-11 ዳታ ኣይተረኽበን። እባክኩም ኣፕ ኣረጋግጹ።',
      'notFound': 'ን “{query}” ዝሰማማዕ ሕማም ኣይተረኽበን።',
      'details': 'ዝርዝር ሓበሬታ ሕማም',
      'code': 'ኮድ',
      'disease': 'ሕማም',
      'chapter': 'ምዕራፍ',
      'synonyms': 'ካልእ ስማት',
      'description': 'መግለጺ',
      'additional': 'ተወሳኺ ሓበሬታ',
      'missing': 'ኣብዚ ኦፍላይን መዝገብ ዝርዝር መግለጺ የለን።',
      'matches': 'ዝተረኽቡ ውጽኢታት',
    },
    'om': {
      'prompt': 'Koodii ICD-11 ykn maqaa dhukkubaa galchi.',
      'dataUnavailable':
          'Odeeffannoon ICD-11 offline hin jiru. Appicha mirkaneessi.',
      'notFound': 'Dhukkubni “{query}” waliin walsimu hin argamne.',
      'details': 'Odeeffannoo dhukkubichaa',
      'code': 'Koodii',
      'disease': 'Dhukkuba',
      'chapter': 'Boqonnaa',
      'synonyms': 'Maqaawwan biroo',
      'description': 'Ibsa',
      'additional': 'Odeeffannoo dabalataa',
      'missing': 'Galmee offline kana keessatti ibsi bal’aan hin jiru.',
      'matches': 'Bu’aawwan walsiman',
    },
    'aa': {
      'prompt': 'ICD-11 koodih hinnay biyak migaq gex.',
      'dataUnavailable':
          'Offline ICD-11 daata hinnay. Appi gexsittoh wagittam.',
      'notFound': '“{query}” luk geytimta biyak hinnay.',
      'details': 'Biyakih tatrusak maqaane',
      'code': 'Koodih',
      'disease': 'Biyak',
      'chapter': 'Qaynat',
      'synonyms': 'Migaqitte kalah',
      'description': 'Taqbiyya',
      'additional': 'Kalah taqab',
      'missing': 'Taqbi offline daatal xiqot geytima ma.',
      'matches': 'Geytime taqbiitte',
    },
    'so': {
      'prompt': 'Geli koodhka ICD-11 ama magaca cudurka.',
      'dataUnavailable':
          'Xogta ICD-11 ee offline-ka ah lama hayo. Hubi rakibidda app-ka.',
      'notFound': 'Lama helin cudur la jaanqaadaya “{query}”.',
      'details': 'Faahfaahinta cudurka',
      'code': 'Koodh',
      'disease': 'Cudur',
      'chapter': 'Cutub',
      'synonyms': 'Magacyo kale',
      'description': 'Sharaxaad',
      'additional': 'Macluumaad dheeraad ah',
      'missing': 'Sharaxaad faahfaahsan kuma jirto diiwaankan offline-ka ah.',
      'matches': 'Natiijooyinka la helay',
    },
  };

  static String search({
    required List items,
    required String query,
    required String languageCode,
    required bool dataLoaded,
  }) {
    final labels = _labels[languageCode] ?? _labels['en']!;
    final normalizedQuery = _normalize(query);

    if (normalizedQuery.isEmpty) return labels['prompt']!;
    if (!dataLoaded || items.isEmpty) {
      return labels['dataUnavailable']!;
    }

    final exact = <Map>[];
    final partial = <Map>[];
    for (final raw in items) {
      if (raw is! Map) continue;

      final code = _normalize((raw['code'] ?? '').toString());
      final name = _normalize((raw['name'] ?? '').toString());
      final synonyms = (raw['synonyms'] ?? '')
          .toString()
          .split(RegExp(r'[;|,\n]'))
          .map(_normalize)
          .where((value) => value.isNotEmpty);

      if (code == normalizedQuery ||
          name == normalizedQuery ||
          synonyms.contains(normalizedQuery)) {
        exact.add(raw);
        continue;
      }

      if (code.startsWith(normalizedQuery) ||
          name.contains(normalizedQuery) ||
          synonyms.any((synonym) => synonym.contains(normalizedQuery))) {
        partial.add(raw);
      }
    }

    if (exact.isNotEmpty) {
      return _formatDetails(exact.first, labels);
    }
    if (partial.isEmpty) {
      return labels['notFound']!.replaceAll('{query}', query.trim());
    }

    final results = partial.take(10).map((item) {
      final code = (item['code'] ?? '').toString().trim();
      final name = (item['name'] ?? '').toString().trim();
      return '• $code — $name';
    });
    return '${labels['matches']}:\n${results.join('\n')}';
  }

  static String _formatDetails(Map item, Map<String, String> labels) {
    final lines = <String>[
      labels['details']!,
      '${labels['code']}: ${(item['code'] ?? '').toString()}',
      '${labels['disease']}: ${(item['name'] ?? '').toString()}',
    ];

    void addField(String key, String label) {
      final value = (item[key] ?? '').toString().trim();
      if (value.isNotEmpty) lines.add('$label: $value');
    }

    addField('chapter', labels['chapter']!);
    addField('synonyms', labels['synonyms']!);
    addField('definition', labels['description']!);
    addField('extra', labels['additional']!);
    if (lines.length == 3) lines.add(labels['missing']!);
    return lines.join('\n');
  }

  static String _normalize(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}
