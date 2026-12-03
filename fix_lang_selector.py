files = ["lib/main.dart", "lib/screens/web_chat_screen.dart"]

selector_code = """          const SizedBox(height: 12),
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

    if "ቋንቋ ይምረጡ (Language)" in code:
        print("ALREADY HAS SELECTOR:", path)
        continue

    anchor = "'የሕክምና መጽሐፍ (Offline Guide)'"
    idx = code.find(anchor)
    if idx == -1:
        print("ANCHOR NOT FOUND:", path)
        continue

    # Find the end of the header container/row/card (first '),\n' or '),\r\n' that closes the Row/Container)
    # Specifically, look for the closing '),\n' right after the Text widget inside the header Row
    search_start = idx
    # Find the closing ')' of Text(...)
    text_end = code.find("),", search_start)
    if text_end == -1:
        print("TEXT END NOT FOUND:", path)
        continue

    # Advance past '),'
    pos = text_end + 2
    # Skip whitespace/newlines
    while pos < len(code) and code[pos] in " \r\n\t":
        pos += 1

    # Now close Expanded (if present) and Row (if present) -> look for '),' followed by '),'
    inserted = False
    for _ in range(4):
        next_close = code.find("),", pos)
        if next_close == -1:
            break
        after_close = next_close + 2
        # Check if this ')' closes a multi-line Row/Container (preceded by newline)
        snippet_before = code[pos:next_close]
        if "\n" in snippet_before:
            # Insert right after this '),'
            insert_pos = after_close
            code = code[:insert_pos] + "\n" + selector_code + code[insert_pos:]
            inserted = True
            break
        pos = after_close

    with open(path, "w", encoding="utf-8") as f:
        f.write(code)
    print("INSERTED SELECTOR:", path, "->", inserted)
