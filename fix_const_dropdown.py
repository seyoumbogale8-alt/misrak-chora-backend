files = ["lib/main.dart", "lib/screens/web_chat_screen.dart"]

for path in files:
    with open(path, "r", encoding="utf-8") as f:
        code = f.read()

    idx = code.find("DropdownButtonFormField<String>(")
    if idx == -1:
        print("NO DROPDOWN IN:", path)
        continue

    # Look backwards up to 1500 chars for the nearest 'const ' before 'children: [' or 'Column(' or 'ListView('
    window_start = max(0, idx - 1500)
    prefix = code[window_start:idx]

    # Find the last occurrence of 'const [' or 'const Column(' or 'const ListView(' before idx
    fixed = False
    for token in ["const Column(", "const ListView(", "const ["]:
        pos = prefix.rfind(token)
        if pos != -1:
            abs_pos = window_start + pos
            replacement_token = token.replace("const ", "", 1)
            code = code[:abs_pos] + replacement_token + code[abs_pos + len(token):]
            fixed = True
            break

    # Also if there is 'const children: [' right above it
    if not fixed:
        pos = prefix.rfind("const children:")
        if pos != -1:
            abs_pos = window_start + pos
            code = code[:abs_pos] + "children:" + code[abs_pos + len("const children:"):]
            fixed = True

    with open(path, "w", encoding="utf-8") as f:
        f.write(code)
    print("FIXED CONST IN:", path, "->", fixed)
