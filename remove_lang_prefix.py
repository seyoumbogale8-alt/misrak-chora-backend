import json, re

files = ["lib/main.dart", "lib/screens/web_chat_screen.dart"]

# 1. Remove '[$_selectedHandbookLang] $baseVal' prefix so it never shows [English] etc.
for path in files:
    with open(path, "r", encoding="utf-8") as f:
        code = f.read()

    code = re.sub(
        r"return\s+['\"]\[\$_selectedHandbookLang\]\s*\$baseVal['\"];",
        "return baseVal;",
        code,
    )

    with open(path, "w", encoding="utf-8") as f:
        f.write(code)
    print("REMOVED PREFIX IN:", path)
