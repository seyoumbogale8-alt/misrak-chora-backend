import 'package:flutter/material.dart';

class AiDataConsent {
  static const Map<String, Map<String, String>> _copy = {
    'am': {
      'title': 'የግላዊነት ፈቃድ',
      'message': 'የጤና ጥያቄዎና የቅርብ የቻት ታሪክዎ ለመልስ ወደ Google Gemini ሊላኩ ይችላሉ። ስም፣ መታወቂያ ቁጥር ወይም ሌላ የግል መረጃ አያስገቡ። ይህ ስርዓት ሐኪም አይደለም። ከተስማሙ ብቻ ይቀጥሉ።',
      'agree': 'እስማማለሁ',
      'decline': 'አልስማማም',
    },
    'en': {
      'title': 'Privacy consent',
      'message': 'Your health question and recent chat context may be sent to Google Gemini to generate a reply. Do not include your name, ID number, or other identifying details. This AI is not a doctor. Continue only if you agree.',
      'agree': 'Agree and continue',
      'decline': 'Do not send',
    },
    'ti': {
      'title': 'ፍቓድ ብሕታዊነት',
      'message': 'ንሕቶኻ መልሲ ንምሃብ ናይ ጥዕና ሕቶኻን ናይ ቀረባ ዝርርብ ታሪኽካን ናብ Google Gemini ክለኣኽ ይኽእል። ስም፣ ቁጽሪ መንነት ወይ ካልእ መለለዪ ሓበሬታ ኣይተእቱ። እዚ AI ሓኪም ኣይኮነን። እንተተሰማሚዕካ ጥራይ ቀጽል።',
      'agree': 'እሰማማዕ',
      'decline': 'ኣይሰማማዕን',
    },
    'om': {
      'title': 'Eeyyama iccitii',
      'message': 'Gaaffiin fayyaa kee fi haalli haasawa dhihoo deebii kennuuf gara Google Gemini ergamuu danda’a. Maqaa, lakkoofsa eenyummaa ykn odeeffannoo si adda baasu hin galchin. AI kun ogeessa fayyaa miti. Yoo walii galtu qofa itti fufi.',
      'agree': 'Waliin gala',
      'decline': 'Hin ergamin',
    },
    'aa': {
      'title': 'Xayyow gurrusiyya',
      'message': 'Tamaat kee kee qaddo gurrusiyya Google Gemini fanah yemeetelem. Migaq, kaddo numma hinnay sin faxximta kalah taqab ma gexin. AI daktari ma. Xayyowteh addat tekkek kaadu.',
      'agree': 'Xayyowta',
      'decline': 'Magaay',
    },
    'so': {
      'title': 'Oggolaanshaha asturnaanta',
      'message': 'Su’aashaada caafimaad iyo qaybta ugu dambeysay ee sheekada waxaa loo diri karaa Google Gemini si jawaab loo diyaariyo. Ha gelin magacaaga, lambarka aqoonsiga, ama xog kale oo lagu aqoonsan karo. AI-gani dhakhtar ma aha. Sii wad oo keliya haddii aad oggolaatay.',
      'agree': 'Waan oggolahay',
      'decline': 'Ha dirin',
    },
  };

  static Future<bool> request(BuildContext context, String languageCode) async {
    final copy = _copy[languageCode] ?? _copy['en']!;
    final consent = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(copy['title']!),
        content: Text(copy['message']!),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(copy['decline']!),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(copy['agree']!),
          ),
        ],
      ),
    );
    return consent == true;
  }

  static String declinedMessage(String languageCode) {
    const messages = {
      'am': 'ጥያቄዎ አልተላከም። የኦፍላይን መመሪያውን መጠቀም ይችላሉ።',
      'en':
          'Your question was not sent. You can use the offline guide instead.',
      'ti': 'ሕቶኻ ኣይተላእከን። Offline መምርሒ ክትጥቀም ትኽእል።',
      'om':
          'Gaaffiin kee hin ergamne. Qajeelfama offline fayyadamuu dandeessa.',
      'aa': 'Tamaat ma yemeete. Offline qafar gex.',
      'so': 'Su’aashaada lama dirin. Waxaad isticmaali kartaa hagaha offline-ka ah.',
    };
    return messages[languageCode] ?? messages['en']!;
  }
}
