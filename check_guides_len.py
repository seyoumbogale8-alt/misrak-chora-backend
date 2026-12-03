import json, re

for path in ["lib/main.dart", "lib/screens/web_chat_screen.dart"]:
    with open(path, "r", encoding="utf-8") as f:
        t = f.read()
    guides = re.findall(r'"guide"\s*:\s*"((?:\\.|[^"\\])*)"', t, flags=re.DOTALL)
    print(path, "-> guides count:", len(guides))
    for i, g in enumerate(guides[:3]):
        val = json.loads('"' + g + '"')
        print(f"  Topic {i} len={len(val)} preview={repr(val[:120])}")
