import re

files = ["lib/main.dart", "lib/screens/web_chat_screen.dart"]

for path in files:
    with open(path, "r", encoding="utf-8") as f:
        code = f.read()

    idx = code.find("DropdownButtonFormField<String>(")
    if idx == -1:
        print("NO DROPDOWN:", path)
        continue

    window_start = max(0, idx - 12000)
    prefix = code[window_start:idx]

    # Find the last 'const ' that starts a widget or list before DropdownButtonFormField
    matches = list(re.finditer(r"\bconst\s+(?=[A-Za-z_][A-Za-z0-9_]*\s*\(|\[)", prefix))
    if matches:
        m = matches[-1]
        abs_start = window_start + m.start()
        abs_end = window_start + m.end()
        # Keep any whitespace right after 'const '
        after_const = code[m.start():m.end()]
        ws_len = len(after_const) - len(after_const.lstrip(" \t\r\n"))
        code = code[:abs_start] + code[abs_end - ws_len:]
        with open(path, "w", encoding="utf-8") as f:
            f.write(code)
        print("FIXED:", path, "removed const at", abs_start)
    else:
        print("NO CONST FOUND IN WINDOW:", path)
