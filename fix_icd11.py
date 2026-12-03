for p in ["lib/main.dart", "lib/screens/web_chat_screen.dart"]:
    try:
        with open(p, "r", encoding="utf-8") as f:
            s = f.read()
    except FileNotFoundError:
        continue

    s = s.replace("if (found.length >= 6) break;", "if (found.length >= 50) break;")
    s = s.replace("final shown = matches.take(15).toList();", "final shown = matches.take(500).toList();")
    s = s.replace('matches.length > 15 ? " — የመጀመሪያዎቹ 15" : ""', 'matches.length > 500 ? " — የመጀመሪያዎቹ 500" : ""')
    s = s.replace("maxHeight: 190", "maxHeight: 320")

    old_sug = """found.add({
            "code": code,
            "name": name,
          });"""
    new_sug = """final dKey = "${code.trim().toLowerCase()}|${name.trim().toLowerCase()}";
          if (seenSug.contains(dKey)) continue;
          seenSug.add(dKey);
          found.add({
            "code": code,
            "name": name,
          });"""

    if "final seenSug = <String>{};" not in s and old_sug in s:
        s = s.replace("final found = [];", "final found = [];\n    final seenSug = <String>{};", 1)
        s = s.replace(old_sug, new_sug, 1)

    if "final seenMatch = <String>{};" not in s and "matches.add(raw);" in s:
        s = s.replace("final matches = [];", "final matches = [];\n    final seenMatch = <String>{};", 1)
        s = s.replace(
            "matches.add(raw);",
            """final mKey = "${(raw is Map ? (raw["code"] ?? "") : "").toString().trim().toLowerCase()}|${(raw is Map ? (raw["name"] ?? "") : "").toString().trim().toLowerCase()}";
          if (!seenMatch.contains(mKey)) { seenMatch.add(mKey); matches.add(raw); }""",
        )

    with open(p, "w", encoding="utf-8") as f:
        f.write(s)
    print("FIXED:", p)
