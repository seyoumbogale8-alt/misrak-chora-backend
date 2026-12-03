import re

with open("lib/main.dart", "r", encoding="utf-8") as f:
    text = f.read()

names = re.findall(r'"name"\s*:\s*"([^"]+)"', text)
print("TOPICS FOUND:", len(names))
for i, n in enumerate(names):
    print(f"{i}: {n}")
