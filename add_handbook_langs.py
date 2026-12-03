import re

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

lang_dart_list = ",\n  ".join([f"'{x.replace(chr(39), chr(92)+chr(39))}'" for x in languages])

state_snippet = """  String _selectedHandbookLang = 'አማርኛ';
  static const List<String> _kHandbookLanguages = [
""" + lang_dart_list + """
  ];

  String _getLocalizedHandbookField(Map item, String field) {
    final baseVal = (item[field] ?? '').toString();
    final translations = item['translations'];
    if (translations is Map) {
      final langMap = translations[_selectedHandbookLang];
      if (langMap is Map) {
        final localized = (langMap[field] ?? '').toString().trim();
        if (localized.isNotEmpty) {
          return localized;
        }
      }
    }
    if (_selectedHandbookLang == 'አማርኛ') {
      return baseVal;
    }
    return '[$_selectedHandbookLang] $baseVal';
  }
"""

files = ["lib/main.dart", "lib/screens/web_chat_screen.dart"]

for path in files:
    with open(path, "r", encoding="utf-8") as f:
        code = f.read()

    if "_kHandbookLanguages" not in code:
        target = "int _selectedOfflineIndex = 0;"
        if target in code:
            code = code.replace(target, target + "\n" + state_snippet, 1)

    # Update titleText & guideText inside _buildOfflineHandbookPanel
    code = code.replace(
        'final titleText = (selectedItem["name"] ?? "").toString();',
        'final titleText = _getLocalizedHandbookField(selectedItem, "name");'
    )
    code = code.replace(
        "(selectedItem[\"guide\"] ?? \"\").toString()",
        "_getLocalizedHandbookField(selectedItem, \"guide\")"
    )
    code = code.replace(
        '(selectedItem["guide"] ?? "").toString()',
        '_getLocalizedHandbookField(selectedItem, "guide")'
    )

    # Add language selector right below the handbook header row if not already present
    selector_widget = """          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _selectedHandbookLang,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'ቋንቋ ይምረጡ (Language)',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: _kHandbookLanguages
                .map((lang) => DropdownMenuItem<String>(
                      value: lang,
                      child: Text(lang, overflow: TextOverflow.ellipsis),
                    ))
                .toList(),
            onChanged: (val) {
              if (val != null) {
                setState(() {
                  _selectedHandbookLang = val;
                });
              }
            },
          ),"""

    if "ቋንቋ ይምረጡ (Language)" not in code and "'የሕክምና መጽሐፍ (Offline Guide)'" in code:
        # Insert after the closing parenthesis of the header Row/Text block
        pattern = r"('የሕክምና መጽሐፍ \(Offline Guide\)',\s*style:\s*const TextStyle\([^)]*\),\s*\),\s*\),\s*\),)"
        if re.search(pattern, code):
            code = re.sub(pattern, r"\1\n" + selector_widget, code, count=1)

    with open(path, "w", encoding="utf-8") as f:
        f.write(code)
    print("UPDATED:", path)
