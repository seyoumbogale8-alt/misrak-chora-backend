files = ["lib/main.dart", "lib/screens/web_chat_screen.dart"]

clean_selector = """          const SizedBox(height: 12),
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

for path in files:
    with open(path, "r", encoding="utf-8") as f:
        code = f.read()

    # Remove misplaced DropdownButtonFormField block if inside Row
    start_tag = "          SizedBox(height: 12),\n          DropdownButtonFormField<String>("
    end_tag = "          ),\n            ],\n          ),"
    s_idx = code.find(start_tag)
    if s_idx != -1:
        e_idx = code.find(end_tag, s_idx)
        if e_idx != -1:
            # Keep the Row closing '            ],\n          ),' and move selector right after it
            row_close = "            ],\n          ),"
            code = code[:s_idx] + row_close + "\n" + clean_selector + code[e_idx + len(end_tag):]
            print("MOVED SELECTOR BELOW ROW IN:", path)

    # Also localize ChoiceChip topic labels
    code = code.replace(
        '(cond["name"] ?? "").toString(),',
        '_getLocalizedHandbookField(cond, "name"),'
    )

    with open(path, "w", encoding="utf-8") as f:
        f.write(code)
    print("SAVED:", path)
