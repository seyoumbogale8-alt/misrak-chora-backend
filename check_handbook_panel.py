with open("lib/main.dart", "r", encoding="utf-8") as f:
    lines = f.readlines()

start = next((i for i, l in enumerate(lines) if "_buildOfflineHandbookPanel" in l), 1390)
for i in range(start, min(len(lines), start + 125)):
    print(f"{i+1}: {lines[i]}", end="")
