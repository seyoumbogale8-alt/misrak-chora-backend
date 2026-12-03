import re

screen_tier_enum = "enum _ScreenTier { compactPhone, mediumScreen, wideDesktop }\n"

for path in ["lib/main.dart", "lib/screens/web_chat_screen.dart"]:
    try:
        with open(path, "r", encoding="utf-8") as f:
            text = f.read()
    except FileNotFoundError:
        print("FILE NOT FOUND:", path)
        continue

    # Fix broken class declaration if present
    text = re.sub(r"(?m)^ds StatefulWidget\s*\{", "class ClinicalChatScreen extends StatefulWidget {", text)

    # Restore enum _ScreenTier if missing
    if "enum _ScreenTier" not in text:
        target = "class ClinicalChatScreen extends StatefulWidget"
        idx = text.find(target)
        if idx != -1:
            text = text[:idx] + screen_tier_enum + text[idx:]
        else:
            text = screen_tier_enum + "\n" + text

    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print("RESTORED _ScreenTier IN:", path)
