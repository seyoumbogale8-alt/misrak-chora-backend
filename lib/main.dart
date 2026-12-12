import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'app_languages.dart';
import 'offline_guide_expansions.dart';
import 'services/offline_icd11_search.dart';
import 'services/ai_data_consent.dart';
import 'screens/consultation_access_screen.dart';
import 'screens/hospital_info_screen.dart';
import 'screens/portal_route_guard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) usePathUrlStrategy();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MisrakChoraApp());
}

class MisrakChoraApp extends StatelessWidget {
  const MisrakChoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Misrak Chora - የምስራቅ ጮራ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF9FAFB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1D4ED8),
          primary: const Color(0xFF1D4ED8),
          surface: const Color(0xFFFFFFFF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        final path = Uri.tryParse(settings.name ?? '/')?.path ?? '/';
        if (path == '/consultation') {
          final uri = Uri.tryParse(settings.name ?? '');
          final languageCode = switch (uri?.queryParameters['language']) {
            'en' => 'en',
            'ti' => 'ti',
            'om' => 'om',
            'aa' => 'aa',
            'so' => 'so',
            _ => 'am',
          };
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) =>
                ConsultationAccessScreen(languageCode: languageCode),
          );
        }
        const roleRoutes = {
          '/doctor': 'doctor',
          '/doctor-login': 'doctor',
          '/card-room': 'card_room',
          '/pharmacy': 'pharmacy',
          '/laboratory': 'lab',
          '/radiology': 'radiology',
          '/finance': 'finance',
          '/ict-admin': 'ict_admin',
          '/staff-review': 'staff',
        };
        if (path != '/' && !roleRoutes.containsKey(path)) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) =>
                const Scaffold(body: Center(child: Text('Page not found.'))),
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => PortalRouteGuard(
            expectedRole: roleRoutes[path],
            patientBuilder: () => const ClinicalChatScreen(),
          ),
        );
      },
    );
  }
}

class _ChatSession {
  final String id;
  String title;
  final bool isIcd11Mode;
  final List messages;

  _ChatSession({
    required this.id,
    required this.title,
    this.isIcd11Mode = false,
    required this.messages,
  });

  Map toJson() => {
    "id": id,
    "title": title,
    "isIcd11Mode": isIcd11Mode,
    "messages": messages,
  };

  factory _ChatSession.fromJson(Map json) {
    final rawMsgs = json["messages"];
    final parsedMsgs = [];
    if (rawMsgs is List) {
      for (final m in rawMsgs) {
        if (m is Map) {
          parsedMsgs.add({
            "sender": (m["sender"] ?? "").toString(),
            "text": (m["text"] ?? "").toString(),
          });
        }
      }
    }
    return _ChatSession(
      id: (json["id"] ?? "").toString(),
      title: (json["title"] ?? "Chat").toString(),
      isIcd11Mode: json["isIcd11Mode"] == true,
      messages: parsedMsgs,
    );
  }
}

const List kOfflineMedicalTopics = [
  {
    "category": "የሰውነት አካላት ንጽጽር",
    "name": "ሳንባ",
    "mode": "comparison",
    "healthyPhoto": "assets/lungs_healthy.png",
    "diseasedPhoto": "assets/lungs_diseased.png",
    "healthyCaption": "ጤናማ ሳንባ",
    "diseasedCaption": "በሲጋራ የተጎዳ ሳንባ",
    "guide": "1. መግቢያና ምንነት\n• ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን  ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን  ደግሞ ወደ ውጭ ያስወጣል።\n• ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች  ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች እና ሳንባ ነቀርሳ) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።\n• የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።\n\n3. ምልክቶችና ችግሮች\n• የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።\n• ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ ፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ  መራቅ።\n• የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ  መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።\n• በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።",
    "translations": {
      "አማርኛ": {
        "name": "ሳንባ (Lungs)",
        "guide": "1. መግቢያና ምንነት\n• ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን (O2) ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን (CO2) ደግሞ ወደ ውጭ ያስወጣል።\n• ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች (Alveoli) ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች / Pneumonia እና ሳንባ ነቀርሳ / Tuberculosis) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።\n• የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።\n\n3. ምልክቶችና ችግሮች\n• የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።\n• ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ (COPD)፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ (second-hand smoke) መራቅ።\n• የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ (mask) መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።\n• በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።",
      },
      "English": {
        "name": "Lungs",
        "healthyCaption": "Healthy lungs",
        "diseasedCaption": "Smoking-damaged lungs",
        "guide": "1. Introduction & Overview — Lungs\n• The lungs are vital respiratory organs inside the chest that bring oxygen from inhaled air into the bloodstream and remove carbon dioxide from the body.\n• Healthy lungs are elastic and contain millions of tiny air sacs (alveoli) that ensure body tissues receive steady oxygen.\n\n2. Transmission & Causes\n• Airborne bacteria, viruses, and other germs (such as pneumonia and tuberculosis) can cause direct lung infections.\n• Tobacco smoke, air pollution, dust, and chemical fumes gradually damage lung tissue and airways.\n\n3. Symptoms & Complications\n• Persistent cough (dry or with phlegm), shortness of breath, chest pain or tightness, fever, or unexplained weight loss may occur.\n• Without timely care, complications can include low blood oxygen, chronic lung disease, or severe respiratory distress.\n\n4. Prevention\n• Avoid smoking completely and stay away from second-hand smoke.\n• Keep indoor and workplace air clean, wear masks when exposed to dust or smoke, wash hands regularly, and stay up to date on recommended vaccinations.\n\n5. What to Do After Exposure / Diagnosis\n• Seek immediate hospital care for severe shortness of breath, chest pain, coughing blood, or high fever.\n• Take prescribed medications for the full duration advised by your clinician and attend follow-up checkups.",
      },
      "ትግርኛ": {
        "name": "ሳንባ",
        "healthyCaption": "ጥዑይ ሳንባ",
        "diseasedCaption": "ብሽጋራ ዝተጎድአ ሳንባ",
        "guide": "1. መእተዊን ትርጉምን — ሳንባ\n• ሳንባ ኣብ ውሽጢ ሕቑፊ ዝርከብ ቀንዲ ኣካል ምስትንፋስ ኮይኑ፡ ካብ እንስትንፍሶ ኣየር ኦክስጅን (O2) ናብ ደም የእቱ፡ ካብ ሰብነት ዝወጸ ካርቦን ዳይኦክሳይድ (CO2) ድማ ናብ ወጻኢ የውጽእ።\n• ጥዑይ ሳንባ ልስሉስን ተጣጣፍን ኮይኑ፡ ብሚልዮናት ዝቑጸሩ ናእሽቱ ከረጢታት ኣየር (Alveoli) ኣለዎ፡ እዚ ድማ ኣካላት ሰብነት እኹል ኦክስጅን ክረኽቡ ይሕግዝ።\n\n2. መንገዲ ምትሕልላፍን ምኽንያታትን\n• ብኣየር ዝመሓላለፉ ባክተርያታት፡ ቫይረሳትን ፈንገሳትን (ንኣብነት ኒሞንያን ቲቢን) ቀጥታ ናይ ሳንባ ረኽሲ የስዕቡ።\n• ትኪ ሽጋራ፡ ብከላ ኣየር፡ ሓመድን ኬሚካላትን ብቀስታ ንሕብረ ህዋሳት ሳንባ ይጎድኡ።\n\n3. ምልክታትን ሳዕቤናትን\n• ዘይቋርጽ ስዓል፡ ምሕጻር ትንፋስ ወይ ቀልጢፍካ ምድካም፡ ቃንዛ ወይ ምጥባቕ ኣብ ሕቑፊ፡ ረስኒ ወይ ምንካይ ክብደት ክርአ ይኽእል።\n• ሕክምና እንተዘይተገይሩ፡ ሕጽረት ኦክስጅን፡ ስር ዝሰደደ ሕማም ሳንባ ወይ ከቢድ ጸገም ምስትንፋስ ከስዕብ ይኽእል።\n\n4. ምክልኻል\n• ሽጋራ ምሉእ ብምሉእ ዘይምትካኽን ካብ ትኪ ሽጋራ ምርሓቕን።\n• ኣየር ገዛን ቦታ ስራሕን ጽሩይ ምግባር፡ ኣድላዪ ኮይኑ ምስ ዝርከብ ማስክ ምጥቃም፡ ኢድ ምሕጻብን ክታበት ብግቡእ ምውሳድን።\n\n5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?\n• ከቢድ ሕጽረት ትንፋስ፡ ቃንዛ ሕቑፊ፡ ደም ዝሓወሰ ስዓል ወይ ልዑል ረስኒ እንተሃልዩ ቀልጢፍካ ናብ ሆስፒታል ምኻድ።\n• ዝተኣዘዙ መድሃኒታት ከየቋረጽካ ምውሳድን ምክትታል ምግባርን።",
      },
      "Afaan Oromoo": {
        "name": "Sombaa",
        "healthyCaption": "Sombaa fayyaa qabu",
        "diseasedCaption": "Sombaa aaraan sigaaraa miidhame",
        "guide": "1. Seensa fi Maalummaa — Sombaa\n• Sombaan qaama hargansuu qoma keessatti argamu yoo ta'u, qilleensa afuuffannu keessaa oksijiinii (O2) gara dhiigaatti dabarsa, kaarboon daayi'oksaayidii (CO2) ammoo gara alaatti baasa.\n• Sombaan fayyaa qabu laafaa fi daddabaa ta'ee, qalqalloo qilleensaa miliyoonaan lakkaa'aman (Alveoli) qabaachuun qaamni oksijiinii gahaa akka argatu godha.\n\n2. Karaa Daddarbaa fi Sababoota\n• Baakteeriyaa, vaayirasii fi jarmoota qilleensaan daddarban (fkn. Dhukkuba Sombaa / Pneumonia fi TB) infekshinii sombaa fidu.\n• Aara sigaaraa, faalama qilleensaa, awwaaraa fi keemikaalota yeroo dheeraa keessatti tishuu sombaa miidhu.\n\n3. Mallattoolee fi Rakkoolee\n• Qufaa walirraa hin cinne, hargansuu ciccituu ykn dafanii dadhabuu, dhukkubbii ykn dhiphina qomaa, ho'ina qaamaa fi ulfaatinni hir'achuu mul'achuu danda'a.\n• Yoo dafanii hin yaalamne, hanqina oksijiinii, dhukkuba sombaa yeroo dheeraa fi rakkina hargansuu cimaa fiduu danda'a.\n\n4. Ittisa\n• Sigaaraa xuuxuu guutummaatti dhiisuu fi aara sigaaraa irraa fagaachuu.\n• Qilleensa manaa fi bakka hojii qulqulleessuu, yeroo barbaachisutti maaskii fayyadamuu, harka dhiqachuu fi talaallii fudhachuu.\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• Hanqina hargansuu cimaa, dhukkubbii qomaa, qufaa dhiiga qabu ykn ho'ina qaamaa guddaa yoo argame dafanii gara hospitaalaa deemu.\n• Qoricha ogeessaan ajajame osoo addaan hin kutin sirriitti fudhachuu fi hordoffii gochuu.",
      },
      "Afar": {
        "name": "Rooli",
        "category": "Gersi Qokolih Kaxxamta",
        "guide": "1. Ayroorih Xaylo\n• Rooli sanduqih addat yan nefisih gersi kinni; nefisne way uksijiini (O2) xoxxoh gexot culsa, kaarboon daayi'oksaayidi (CO2) kay qellih fanah yeyyee.\n• Maqarroh yan rooli laafah yanih, miliyoonah tekkek dumaay uksijiini xoxxoh gexot yeyye uwwayti (Alveoli) le.\n\n2. Geytimta Kee Sababoota\n• Cawwih gexot geytima bakteeriya, fayrus kee faylas (meqe leemah niimooniyaay tiibi) roolih cawwih sababa yakkal.\n• Sigaarah qiddi, cawwih wasak, biro kee keemikaalitte roolih gersi wakti gexot bayissa.\n\n3. Malaalah Kee Umaane\n• Maqarroh akko qara (kooroh yanih annah cawwih akko), nefis xiqso kee daggaawuh madik, sanduqih xiqso kee caddo, ni'o kee laqoh madik yable.\n• Dawa hinne way uksijiin xiqso, dumak nefisih biyak (COPD) kee kaxxa nefisih cawwih yakkal.\n\n4. Waariso\n• Sigaara gexot uqbinna, lammat gaba qiddik (second-hand smoke) qaffot.\n• Buqreh kee taamah araca cawwi saytunnoys, qiddi kee biro ayroorih way maask (mask) xoros, gaba culus kee waqdi le taqbi gey.\n\n5. Kulli Geytimte Way Maay Abna?\n• Kaxxa nefis xiqso, sanduqih xiqso, akko biltat luk yable gersi kaxxa ni'o yable way saqal hospitaal gex.\n• Daktari meqe dawa (antibayootik annah tiibih dawa) hinne way uqbi kee xexxa gey.",
        "healthyCaption": "Maqarroh Yan Rooli",
        "diseasedCaption": "Sigaara Anni Biyakih Bayise Rooli",
      },
      "Somali": {
        "name": "Sambabka",
        "healthyCaption": "Sambab caafimaad qaba",
        "diseasedCaption": "Sambab sigaarku waxyeelleeyay",
        "guide": "1. Hordhac iyo Macnaha — Sambabka\n• Sambabku waa xubinta ugu muhiimsan ee neefsashada oo ku taal laabta, waxayna ogsijiinta (O2) ka soo qaaddaa hawada la neefsado iyadoo gelisa dhiigga, halka ay kaarboon laba-ogsaydh (CO2) ka saarto jirka.\n• Sambabka caafimaadka qaba waa mid dabacsan oo leh malaayiin kiishash yar yar oo hawo ah (Alveoli) kuwaas oo hubiya in unugyada jirku helaan ogsijiin ku filan.\n\n2. Sida uu u Gudbo iyo Sababaha\n• Bakteeriyada, fayrasyada iyo jeermiska hawada la isugu gudbiyo (sida oof-wareenka/Pneumonia iyo qaaxada/TB) waxay keenaan caabuq sambabka ah.\n• Qiiqu sigaarka, wasakhowga hawada, boodhka iyo kiimikooyinka ayaa si tartiib ah u dhaawaca unugyada sambabka.\n\n3. Calaamadaha iyo Dhibaatooyinka\n• Qufac joogto ah, neefsashada oo ku dhegta ama daal degdeg ah, xanuun ama ciriiri laabta ah, qandho ama miisaanka oo yaraada ayaa laga yaabaa inay muuqdaan.\n• Haddii aan la daweyn waxaa iman kara ogsijiin yari, cudur sambabka ah oo daba dheeraada ama dhibaato neefsasho oo halis ah.\n\n4. Ka-hortagga\n• Ka fogaanshaha sigaarka gabi ahaanba iyo ka fogaanshaha qiiqa sigaarka ee dadka kale cabbaan.\n• Nadaafadda hawada guriga iyo goobta shaqada, xirashada maaskaro marka boodh ama qiiq jiro, gacmaha oo la dhaqo iyo qaadashada tallaalka.\n\n5. Maxaa la Sameeyaa Marka la Qaado?\n• Raadi daryeel caafimaad oo degdeg ah haddii aad aragto neefsasho la'aan daran, xanuun laabta ah, qufac dhiig leh ama qandho sare.\n• Qaado dawooyinka uu dhakhtarku qoray ilaa ay ka dhammaadaan oo samee la socosho caafimaad.",
      },
      "Sidaamu": {
        "name": "Lungs",
        "guide": "1. Egoo nna Horo\n• ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን (O2) ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን (CO2) ደግሞ ወደ ውጭ ያስወጣል።\n• ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች (Alveoli) ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።\n\n2. Sai Danna nna Korkaata\n• በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች / Pneumonia እና ሳንባ ነቀርሳ / Tuberculosis) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።\n• የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።\n\n3. Malaatanna Qarra\n• የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።\n• ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ (COPD)፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።\n\n4. Agaroosha\n• ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ (second-hand smoke) መራቅ።\n• የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ (mask) መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።\n\n5. Amadamme Horo Ma Assa Hasiranno?\n• ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።\n• በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።",
      },
      "Afoo Wolaytta": {
        "name": "Lungs",
        "guide": "1. Geeshshaanne Birshsha\n• ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን (O2) ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን (CO2) ደግሞ ወደ ውጭ ያስወጣል።\n• ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች (Alveoli) ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች / Pneumonia እና ሳንባ ነቀርሳ / Tuberculosis) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።\n• የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።\n\n3. Malaatatanne Metota\n• የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።\n• ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ (COPD)፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።\n\n4. Naagiyoogaa\n• ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ (second-hand smoke) መራቅ።\n• የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ (mask) መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።\n• በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።",
      },
      "ጉራጊኛ": {
        "name": "Lungs",
        "guide": "1. መግቢያና ትርጉም\n• ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን (O2) ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን (CO2) ደግሞ ወደ ውጭ ያስወጣል።\n• ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች (Alveoli) ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች / Pneumonia እና ሳንባ ነቀርሳ / Tuberculosis) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።\n• የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።\n\n3. ምልክቶችና ችግሮች\n• የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።\n• ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ (COPD)፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ (second-hand smoke) መራቅ።\n• የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ (mask) መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።\n• በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።",
      },
      "Hadiyya": {
        "name": "Lungs",
        "guide": "1. Xaafammi nna Hooro\n• ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን (O2) ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን (CO2) ደግሞ ወደ ውጭ ያስወጣል።\n• ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች (Alveoli) ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።\n\n2. Higgi nna Korkaata\n• በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች / Pneumonia እና ሳንባ ነቀርሳ / Tuberculosis) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።\n• የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።\n\n3. Malaatta nna Qarra\n• የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።\n• ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ (COPD)፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።\n\n4. Agariishsha\n• ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ (second-hand smoke) መራቅ።\n• የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ (mask) መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።\n• በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።",
      },
      "Gaammotho": {
        "name": "Lungs",
        "guide": "1. Dohuwaanne Birshsha\n• ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን (O2) ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን (CO2) ደግሞ ወደ ውጭ ያስወጣል።\n• ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች (Alveoli) ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች / Pneumonia እና ሳንባ ነቀርሳ / Tuberculosis) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።\n• የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።\n\n3. Malaatatanne Metota\n• የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።\n• ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ (COPD)፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።\n\n4. Naagiyoogaa\n• ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ (second-hand smoke) መራቅ።\n• የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ (mask) መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።\n• በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።",
      },
      "Kambaatissata": {
        "name": "Lungs",
        "guide": "1. Xaafammi nna Hooro\n• ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን (O2) ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን (CO2) ደግሞ ወደ ውጭ ያስወጣል።\n• ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች (Alveoli) ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።\n\n2. Higgi nna Korkaata\n• በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች / Pneumonia እና ሳንባ ነቀርሳ / Tuberculosis) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።\n• የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።\n\n3. Malaatta nna Qarra\n• የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።\n• ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ (COPD)፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።\n\n4. Agariishsha\n• ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ (second-hand smoke) መራቅ።\n• የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ (mask) መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።\n• በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።",
      },
      "Gede'uffa": {
        "name": "Lungs",
        "guide": "1. Seensa nna Maalummaa\n• ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን (O2) ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን (CO2) ደግሞ ወደ ውጭ ያስወጣል።\n• ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች (Alveoli) ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።\n\n2. Karaa Daddarbaa nna Sababoota\n• በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች / Pneumonia እና ሳንባ ነቀርሳ / Tuberculosis) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።\n• የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።\n\n3. Mallattoolee nna Rakkoolee\n• የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።\n• ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ (COPD)፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።\n\n4. Ittisa\n• ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ (second-hand smoke) መራቅ።\n• የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ (mask) መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።\n• በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።",
      },
      "ስልጥኛ": {
        "name": "Lungs",
        "guide": "1. መግቢያና ትርጉም\n• ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን (O2) ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን (CO2) ደግሞ ወደ ውጭ ያስወጣል።\n• ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች (Alveoli) ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች / Pneumonia እና ሳንባ ነቀርሳ / Tuberculosis) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።\n• የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።\n\n3. ምልክቶችና ችግሮች\n• የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።\n• ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ (COPD)፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ (second-hand smoke) መራቅ።\n• የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ (mask) መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።\n• በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።",
      },
      "Kafi Noono": {
        "name": "Lungs",
        "guide": "1. Macciishsha nna Birshsha\n• ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን (O2) ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን (CO2) ደግሞ ወደ ውጭ ያስወጣል።\n• ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች (Alveoli) ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።\n\n2. Haa'o Ogiyaa nna Gaasota\n• በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች / Pneumonia እና ሳንባ ነቀርሳ / Tuberculosis) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።\n• የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።\n\n3. Malaataa nna Metota\n• የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።\n• ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ (COPD)፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።\n\n4. Naagiishsha\n• ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ (second-hand smoke) መራቅ።\n• የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ (mask) መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።\n\n5. Oyqettihon Guuye Aysso Oottiyo Besse?\n• ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።\n• በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።",
      },
      "Dha-Anywaa": {
        "name": "Lungs",
        "guide": "1. Kwinyo kede Tiye\n• ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን (O2) ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን (CO2) ደግሞ ወደ ውጭ ያስወጣል።\n• ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች (Alveoli) ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።\n\n2. Yo Ma Cwalo kede Kelo\n• በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች / Pneumonia እና ሳንባ ነቀርሳ / Tuberculosis) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።\n• የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።\n\n3. Nyutho kede Peco\n• የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።\n• ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ (COPD)፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።\n\n4. Gwoko\n• ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ (second-hand smoke) መራቅ።\n• የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ (mask) መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።\n\n5. Ka Omak Ngo Ma Timo?\n• ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።\n• በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።",
      },
      "Thok Naath": {
        "name": "Lungs",
        "guide": "1. Cok Teke kede Tië̈t\n• ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን (O2) ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን (CO2) ደግሞ ወደ ውጭ ያስወጣል።\n• ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች (Alveoli) ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።\n\n2. Dhɔ̈l Buɔ̃ɔ̃th kede Gɔ̃̃r\n• በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች / Pneumonia እና ሳንባ ነቀርሳ / Tuberculosis) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።\n• የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።\n\n3. Nyuthni kede Jië̃̃n\n• የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።\n• ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ (COPD)፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።\n\n4. Gwɔ̃̃k\n• ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ (second-hand smoke) መራቅ።\n• የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ (mask) መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።\n\n5. Në̃më̃ Cä Mǟk Ngɔ̃̃ Bä Tim?\n• ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።\n• በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።",
      },
      "በርታኛ": {
        "name": "Lungs",
        "guide": "1. መግቢያና ትርጉም\n• ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን (O2) ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን (CO2) ደግሞ ወደ ውጭ ያስወጣል።\n• ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች (Alveoli) ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች / Pneumonia እና ሳንባ ነቀርሳ / Tuberculosis) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።\n• የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።\n\n3. ምልክቶችና ችግሮች\n• የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።\n• ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ (COPD)፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ (second-hand smoke) መራቅ።\n• የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ (mask) መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።\n• በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።",
      },
      "ጉሙዝኛ": {
        "name": "Lungs",
        "guide": "1. መግቢያና ትርጉም\n• ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን (O2) ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን (CO2) ደግሞ ወደ ውጭ ያስወጣል።\n• ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች (Alveoli) ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች / Pneumonia እና ሳንባ ነቀርሳ / Tuberculosis) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።\n• የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።\n\n3. ምልክቶችና ችግሮች\n• የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።\n• ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ (COPD)፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ (second-hand smoke) መራቅ።\n• የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ (mask) መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።\n• በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።",
      },
      "ሀረሪኛ": {
        "name": "Lungs",
        "guide": "1. መግቢያና ትርጉም\n• ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን (O2) ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን (CO2) ደግሞ ወደ ውጭ ያስወጣል።\n• ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች (Alveoli) ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች / Pneumonia እና ሳንባ ነቀርሳ / Tuberculosis) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።\n• የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።\n\n3. ምልክቶችና ችግሮች\n• የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።\n• ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ (COPD)፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ (second-hand smoke) መራቅ።\n• የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ (mask) መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።\n• በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።",
      },
    },
  },
  {
    "category": "የመተንፈሻ አካላት መረጃ",
    "name": "የመተንፈሻ አካላት",
    "mode": "single",
    "photo": "assets/Resparatory.png",
    "photoCaption": "የመተንፈሻ አካላት አወቃቀር፣ ጉዳቶችና ጥንቃቄ",
    "guide": "1. መግቢያና ምንነት\n• የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን ፣ የአየር ቧንቧን ፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።\n• አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች ፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።\n• አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።\n\n3. ምልክቶችና ችግሮች\n• የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።\n• ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።\n• እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።\n• የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።",
    "translations": {
      "አማርኛ": {
        "name": "የመተንፈሻ አካላት (Respiratory Tract)",
        "guide": "1. መግቢያና ምንነት\n• የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን (Pharynx/Larynx)፣ የአየር ቧንቧን (Trachea)፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።\n• አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች (droplets)፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።\n• አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።\n\n3. ምልክቶችና ችግሮች\n• የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።\n• ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።\n• እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።\n• የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።",
      },
      "English": {
        "name": "Respiratory Tract",
        "guide": "1. Introduction & Overview — Respiratory Tract\n• The respiratory tract includes the nose, nasal passages, throat, windpipe (trachea), bronchi, and lungs.\n• It filters, warms, and humidifies air as it moves into the lungs for gas exchange.\n\n2. Transmission & Causes\n• Respiratory viruses and bacteria spread easily through coughing/sneezing droplets or contaminated hands and surfaces.\n• Dust, smoke, allergens, and sudden air irritation can inflame the airways.\n\n3. Symptoms & Complications\n• Sore or dry throat, sneezing, nasal congestion or discharge, cough, hoarseness, and fever are common.\n• If infection spreads deeper, it can lead to bronchitis or pneumonia.\n\n4. Prevention\n• Cover your mouth and nose with your elbow or a tissue when coughing or sneezing and dispose of tissues safely.\n• Wash hands frequently with soap and water, reduce smoke/dust exposure, and ventilate crowded spaces.\n\n5. What to Do After Exposure / Diagnosis\n• Get adequate rest and fluids, and avoid taking unprescribed antibiotics on your own.\n• Seek prompt medical care if you develop shortness of breath, chest pain, persistent high fever, or worsening symptoms.",
      },
      "ትግርኛ": {
        "name": "ኣካላት ምስትንፋስ",
        "guide": "1. መእተዊን ትርጉምን — ኣካላት ምስትንፋስ\n• ኣካላት ምስትንፋስ ንኣፍንጫ፡ ጎረሮ፡ መትረብ ኣየር (Trachea)፡ ብሮንካይን ሳንባን ዘጠቓልል ስርዓት እዩ።\n• ኣየር ብምጽራይ፡ ብምምዋቕን ርጥብነት ብምሃብን ናብ ሳንባ ብድሕንነት ክኣቱ ይገብር።\n\n2. መንገዲ ምትሕልላፍን ምኽንያታትን\n• ቫይረሳትን ባክተርያታትን ምስትንፋስ ብምስዓል ወይ ብምህንጣስ ኣብ ዝወጽእ ጠብታታትን ብምትንካፍን ብቐሊሉ ይመሓላለፉ።\n• ሓመድ፡ ትኪ፡ ኣለርጂን ሃንደበታዊ ለውጢ ኣየርን ንመተሓላለፊ ኣየር የቚጥዑ።\n\n3. ምልክታትን ሳዕቤናትን\n• ቃንዛ ወይ ምድራቕ ጎረሮ፡ ምህንጣስ፡ ምዕጻው ኣፍንጫ፡ ስዓል፡ ምቕያር ድምጽን ረስንን ይርአ።\n• እቲ ረኽሲ ናብ ታሕታይ ክፋል እንተተዘርጊሑ ብሮንካይተስ ወይ ኒሞንያ ከስዕብ ይኽእል።\n\n4. ምክልኻል\n• ኣብ እዋን ስዓል ወይ ምህንጣስ ኣፍን ኣፍንጫን ብኲርናዕ ኢድ ወይ ብቲሹ ምሽፋን።\n• ኢድ ብሳሙናን ማይን ምሕጻብ፡ ትኪን ሓመድን ምንካይን ኣየር ምዝዋርን።\n\n5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?\n• እኹል ዕረፍትን ፈሳስን ምውሳድ፡ ብሓኪም ዘይተኣዘዘ ኣንቲባዮቲክ ዘይምውሳድ።\n• ሕጽረት ትንፋስ፡ ቃንዛ ሕቑፊ፡ ቀጻሊ ልዑል ረስኒ ወይ ምግዳድ ምልክታት እንተሃልዩ ቀልጢፍካ ናብ ትካል ጥዕና ምኻድ።",
      },
      "Afaan Oromoo": {
        "name": "Qaamolee Hargansuu",
        "guide": "1. Seensa fi Maalummaa — Qaamolee Hargansuu\n• Qaamoleen hargansuu funyaan, qoonqoo, ujummoo qilleensaa (trachea), birookaayii fi sombaa of keessaa qabu.\n• Qilleensa calaluun, ho'isuu fi jiidhessuun gara sombaatti nagaan akka seenu godhu.\n\n2. Karaa Daddarbaa fi Sababoota\n• Vaayirasii fi baakteeriyaan hargansuu qufa'uu fi haxxifachuun, ykn tuqaa fi meeshaalee faalaman irraa salphaatti daddarbu.\n• Awwaaraa, aara, alarjii fi jijjiiramni qilleensaa tasa ujummoo hargansuu aarsuu danda'a.\n\n3. Mallattoolee fi Rakkoolee\n• Dhukkubbii ykn goguu qoonqoo, haxxifachuu, cufamuu funyaanii, qufaa, sagalee jijjiiramuu fi ho'ina qaamaa mul'atu.\n• Infekshinichi gara gadiitti yoo babal'ate birookaayitii ykn dhukkuba sombaa fiduu danda'a.\n\n4. Ittisa\n• Yeroo qufa'an ykn haxxifatan afaanii fi funyaan ciqilee harkaatiin ykn tishuun haguuguu.\n• Harka saamunaa fi bishaaniin yeroo hunda dhiqachuu, aaraa fi awwaara hir'isuu fi qilleensa gaarii argachuu.\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• Boqonnaa fi dhangala'aa gahaa fudhachuu; qoricha ogeessaan hin ajajamne ofii keenyaaf hin fudhatin.\n• Hanqina hargansuu, dhukkubbii qomaa, ho'ina qaamaa guddaa ykn mallattoon yoo hammaate dafanii gara dhaabbata fayyaa deemu.",
      },
      "Afar": {
        "name": "Nefisih Gersi",
        "category": "Nefisih Gersi Oyti",
        "guide": "1. Ayroorih Xaylo\n• Nefisih gersi sonih, sonih gexot, qunqa, cawwih gexot (Trachea), birunkay kee rooli yable nizaami kinni.\n• Cawwi saytunnoysuh, kulusuh kee ramad leemah roolih fanah yeyye.\n\n2. Geytimta Kee Sababoota\n• Nefisih fayrus kee bakteeriya qara waqdi kaxxa cawwih biltat luk, gaba luk annah wasak leemah gersi luk gexot geytima.\n• Biro, qiddi, alarji kee cawwih biddo nefisih gexot yeyye.\n\n3. Malaalah Kee Umaane\n• Qunqah xiqso kee kooro, qara, sonih caddo kee biltat, cawwih biddo kee ni'o yable.\n• Cawwi gersi fanah yeyye way birunkaytis annah niimooniya yakkal.\n\n4. Waariso\n• Qara waqdi af kee soni gaba qaffah annah tishuuh luk qaffah kee tishu meqe leemah qallay.\n• Gaba saabuun kee lee luk taqdi gey, qiddi kee biro xiqsoys kee gexot cawwi saytunnoys.\n\n5. Kulli Geytimte Way Maay Abna?\n• Meqe sissik kee lee uqbi; daktari hinne way antibayootik uma leemah hin uqbin.\n• Nefis xiqso, sanduqih xiqso, kaxxa ni'o annah akko gersi yable way saqal cawwih buxa gex.",
        "photoCaption": "Nefisih Gersi Oyti Kee Waariso",
      },
      "Somali": {
        "name": "Jirka Neefsashada",
        "guide": "1. Hordhac iyo Macnaha — Jirka Neefsashada\n• Jirka neefsashadu wuxuu ka kooban yahay sanka, dhuunta, dhuunta hawada (trachea), laamaha hawada iyo sambabka.\n• Wuxuu sifeeyaa, kululeeyaa oo qoyaan siiyaa hawada si ay nabad ugu gaarto sambabka.\n\n2. Sida uu u Gudbo iyo Sababaha\n• Fayrasyada iyo bakteeriyada neefsashada waxay si fudud ugu gudbaan dhibcaha qufaca/hindhisada, taabashada ama walxaha wasakhowday.\n• Boodhka, qiiqa, xasaasiyadda iyo isbeddelka degdegga ah ee hawada ayaa xanaajiya marin-haweedka.\n\n3. Calaamadaha iyo Dhibaatooyinka\n• Cune-xanuun ama qallal, hindhiso, san-xirmo ama dareere, qufac, codka oo isbeddela iyo qandho ayaa dhaca.\n• Haddii caabuqu ku fido qaybta hoose wuxuu keeni karaa oof-wareen ama caabuqa sambabka.\n\n4. Ka-hortagga\n• Ku dabool afka iyo sanka suxulka ama unug marka aad qufacdo ama hindhisto.\n• Gacmaha ku dhaq saabuun iyo biyo, yaree qiiqa iyo boodhka, kana hawoobi meelaha ciriiriga ah.\n\n5. Maxaa la Sameeyaa Marka la Qaado?\n• Qaado nasasho iyo dareere ku filan, hana qaadan antibiyootik uusan dhakhtar qorin.\n• Raadi daryeel caafimaad oo degdeg ah haddii neefsashada kugu adkaato, xanuun laabta ah ama qandho joogto ah ku hayso.",
      },
      "Sidaamu": {
        "name": "Respiratory Tract",
        "guide": "1. Egoo nna Horo\n• የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን (Pharynx/Larynx)፣ የአየር ቧንቧን (Trachea)፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።\n• አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።\n\n2. Sai Danna nna Korkaata\n• የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች (droplets)፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።\n• አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።\n\n3. Malaatanna Qarra\n• የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።\n• ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።\n\n4. Agaroosha\n• በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።\n• እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።\n\n5. Amadamme Horo Ma Assa Hasiranno?\n• በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።\n• የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።",
      },
      "Afoo Wolaytta": {
        "name": "Respiratory Tract",
        "guide": "1. Geeshshaanne Birshsha\n• የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን (Pharynx/Larynx)፣ የአየር ቧንቧን (Trachea)፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።\n• አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች (droplets)፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።\n• አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።\n\n3. Malaatatanne Metota\n• የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።\n• ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።\n\n4. Naagiyoogaa\n• በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።\n• እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።\n• የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።",
      },
      "ጉራጊኛ": {
        "name": "Respiratory Tract",
        "guide": "1. መግቢያና ትርጉም\n• የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን (Pharynx/Larynx)፣ የአየር ቧንቧን (Trachea)፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።\n• አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች (droplets)፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።\n• አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።\n\n3. ምልክቶችና ችግሮች\n• የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።\n• ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።\n• እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።\n• የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።",
      },
      "Hadiyya": {
        "name": "Respiratory Tract",
        "guide": "1. Xaafammi nna Hooro\n• የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን (Pharynx/Larynx)፣ የአየር ቧንቧን (Trachea)፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።\n• አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።\n\n2. Higgi nna Korkaata\n• የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች (droplets)፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።\n• አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።\n\n3. Malaatta nna Qarra\n• የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።\n• ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።\n\n4. Agariishsha\n• በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።\n• እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።\n• የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።",
      },
      "Gaammotho": {
        "name": "Respiratory Tract",
        "guide": "1. Dohuwaanne Birshsha\n• የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን (Pharynx/Larynx)፣ የአየር ቧንቧን (Trachea)፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።\n• አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች (droplets)፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።\n• አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።\n\n3. Malaatatanne Metota\n• የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።\n• ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።\n\n4. Naagiyoogaa\n• በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።\n• እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።\n• የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።",
      },
      "Kambaatissata": {
        "name": "Respiratory Tract",
        "guide": "1. Xaafammi nna Hooro\n• የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን (Pharynx/Larynx)፣ የአየር ቧንቧን (Trachea)፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።\n• አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።\n\n2. Higgi nna Korkaata\n• የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች (droplets)፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።\n• አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።\n\n3. Malaatta nna Qarra\n• የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።\n• ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።\n\n4. Agariishsha\n• በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።\n• እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።\n• የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።",
      },
      "Gede'uffa": {
        "name": "Respiratory Tract",
        "guide": "1. Seensa nna Maalummaa\n• የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን (Pharynx/Larynx)፣ የአየር ቧንቧን (Trachea)፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።\n• አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።\n\n2. Karaa Daddarbaa nna Sababoota\n• የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች (droplets)፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።\n• አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።\n\n3. Mallattoolee nna Rakkoolee\n• የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።\n• ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።\n\n4. Ittisa\n• በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።\n• እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።\n• የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።",
      },
      "ስልጥኛ": {
        "name": "Respiratory Tract",
        "guide": "1. መግቢያና ትርጉም\n• የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን (Pharynx/Larynx)፣ የአየር ቧንቧን (Trachea)፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።\n• አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች (droplets)፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።\n• አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።\n\n3. ምልክቶችና ችግሮች\n• የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።\n• ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።\n• እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።\n• የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።",
      },
      "Kafi Noono": {
        "name": "Respiratory Tract",
        "guide": "1. Macciishsha nna Birshsha\n• የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን (Pharynx/Larynx)፣ የአየር ቧንቧን (Trachea)፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።\n• አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።\n\n2. Haa'o Ogiyaa nna Gaasota\n• የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች (droplets)፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።\n• አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።\n\n3. Malaataa nna Metota\n• የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።\n• ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።\n\n4. Naagiishsha\n• በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።\n• እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።\n\n5. Oyqettihon Guuye Aysso Oottiyo Besse?\n• በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።\n• የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።",
      },
      "Dha-Anywaa": {
        "name": "Respiratory Tract",
        "guide": "1. Kwinyo kede Tiye\n• የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን (Pharynx/Larynx)፣ የአየር ቧንቧን (Trachea)፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።\n• አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።\n\n2. Yo Ma Cwalo kede Kelo\n• የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች (droplets)፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።\n• አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።\n\n3. Nyutho kede Peco\n• የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።\n• ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።\n\n4. Gwoko\n• በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።\n• እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።\n\n5. Ka Omak Ngo Ma Timo?\n• በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።\n• የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።",
      },
      "Thok Naath": {
        "name": "Respiratory Tract",
        "guide": "1. Cok Teke kede Tië̈t\n• የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን (Pharynx/Larynx)፣ የአየር ቧንቧን (Trachea)፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።\n• አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።\n\n2. Dhɔ̈l Buɔ̃ɔ̃th kede Gɔ̃̃r\n• የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች (droplets)፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።\n• አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።\n\n3. Nyuthni kede Jië̃̃n\n• የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።\n• ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።\n\n4. Gwɔ̃̃k\n• በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።\n• እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።\n\n5. Në̃më̃ Cä Mǟk Ngɔ̃̃ Bä Tim?\n• በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።\n• የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።",
      },
      "በርታኛ": {
        "name": "Respiratory Tract",
        "guide": "1. መግቢያና ትርጉም\n• የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን (Pharynx/Larynx)፣ የአየር ቧንቧን (Trachea)፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።\n• አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች (droplets)፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።\n• አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።\n\n3. ምልክቶችና ችግሮች\n• የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።\n• ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።\n• እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።\n• የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።",
      },
      "ጉሙዝኛ": {
        "name": "Respiratory Tract",
        "guide": "1. መግቢያና ትርጉም\n• የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን (Pharynx/Larynx)፣ የአየር ቧንቧን (Trachea)፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።\n• አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች (droplets)፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።\n• አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።\n\n3. ምልክቶችና ችግሮች\n• የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።\n• ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።\n• እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።\n• የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።",
      },
      "ሀረሪኛ": {
        "name": "Respiratory Tract",
        "guide": "1. መግቢያና ትርጉም\n• የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን (Pharynx/Larynx)፣ የአየር ቧንቧን (Trachea)፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።\n• አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች (droplets)፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።\n• አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።\n\n3. ምልክቶችና ችግሮች\n• የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።\n• ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።\n• እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።\n• የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።",
      },
    },
  },
  {
    "category": "የሰውነት አካላት ንጽጽር",
    "name": "ጉበት",
    "mode": "comparison",
    "healthyPhoto": "assets/liver_healthy.png",
    "diseasedPhoto": "assets/liver_diseased.png",
    "healthyCaption": "ንጹሕ እና ጤናማ ጉበት",
    "diseasedCaption": "በመጠጥ የተጎዳ ጉበት",
    "guide": "1. መግቢያና ምንነት\n• ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች ቢ እና ሲ እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።\n\n3. ምልክቶችና ችግሮች\n• የዓይንና የቆዳ ቢጫነት ፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
    "translations": {
      "አማርኛ": {
        "name": "ጉበት (Liver — ንጹሕ ጉበት vs በመጠጥ የተጎዳ)",
        "guide": "1. መግቢያና ምንነት\n• ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች (B እና C) እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።\n\n3. ምልክቶችና ችግሮች\n• የዓይንና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
      },
      "English": {
        "name": "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "healthyCaption": "Healthy liver",
        "diseasedCaption": "Alcohol-damaged liver",
        "guide": "1. Introduction & Overview — Liver (Healthy Liver vs Alcohol-Damaged Liver)\n• The liver digests nutrients, detoxifies harmful substances, balances blood sugar, and produces essential proteins. A healthy liver supports metabolism and energy.\n\n2. Transmission & Causes\n• Heavy and frequent alcohol use can cause fatty liver, inflammation, and scarring (cirrhosis). Viral hepatitis (B and C) and certain medicines can also harm the liver.\n\n3. Symptoms & Complications\n• Yellowing of eyes or skin (jaundice), upper right abdominal pain or swelling, poor appetite, nausea, and fatigue may occur. Advanced damage risks liver failure.\n\n4. Prevention\n• Stop or avoid alcohol completely and avoid heavy drinking. Get Hepatitis B vaccination, avoid sharing sharp items, and use medicines only as prescribed.\n\n5. What to Do After Exposure / Diagnosis\n• Stop alcohol immediately and completely, and avoid unprescribed drugs. Seek urgent hospital care for jaundice, abdominal swelling, or persistent vomiting.",
      },
      "ትግርኛ": {
        "name": "ጉበት",
        "healthyCaption": "ጥዑይ ጉበት",
        "diseasedCaption": "ብኣልኮል ዝተጎድአ ጉበት",
        "guide": "1. መእተዊን ትርጉምን — ጉበት\n• ጉበት ምግብ ብምውሓድ፡ መርዛማ ነገራት ብምጽራይ፡ ጸቕጢ ሽኮር ብምምጥጣንን ጠቓሚ ፕሮቲናት ብምፍራይን ዝሰርሕ ቀንዲ ኣካል እዩ።\n\n2. መንገዲ ምትሕልላፍን ምኽንያታትን\n• ብዝሒ ኣልኮል ምስታይ፡ ቫይረሳት ሄፐታይተስ (Bን Cን) ከምኡውን ዘይተኣዘዙ መድሃኒታት ንጉበት ይጎድኡ።\n\n3. ምልክታትን ሳዕቤናትን\n• ቢጫነት ዓይንን ቆርበትን፡ ቃንዛ ወይ ሕበጥ ኣብ የማናይ ላዕላይ ከብዲ፡ ምሕጻር ድሌት ምግቢ፡ ድኻምን ምትፋእን ይርአ።\n\n4. ምክልኻል\n• ኣልኮል ምቚራጽ፡ ክታበት ሄፐታይተስ ምውሳድ፡ ስለታማ ነገራት ዘይምክፋልን መድሃኒት ብትእዛዝ ሓኪም ጥራይ ምጥቃምን።\n\n5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?\n• ኣልኮል ብቕልጡፍን ምሉእ ብምሉእን ምቚራጽ፡ ቢጫነት ወይ ሕበጥ ከብዲ ምስ ዝርአ ቀልጢፍካ ናብ ሆስፒታል ምኻድ።",
      },
      "Afaan Oromoo": {
        "name": "Tiruu",
        "healthyCaption": "Tiruu fayyaa qabdu",
        "diseasedCaption": "Tiruu alkooliin miidhame",
        "guide": "1. Seensa fi Maalummaa — Tiruu\n• Tiruun qaama nyaata bullessu, wantoota summaa'oo qulleessu, sukkaara dhiigaa madaalu fi pirootiinii barbaachisaa oomishu dha.\n\n2. Karaa Daddarbaa fi Sababoota\n• Dhugaatii alkoolii baay'isuu, vaayirasii hepaataayitii (B fi C) fi qoricha ogeessaan hin ajajamne tiruu miidhu.\n\n3. Mallattoolee fi Rakkoolee\n• Diimaachuu/keelloo ta'uu ijaa fi gogaa, dhukkubbii ykn dhiita'uu garaa mirgaa, dhabamuu fedhii nyaataa fi dadhabbii mul'ata.\n\n4. Ittisa\n• Alkoolii guutummaatti dhiisuu, talaallii hepaataayitii fudhachuu, meeshaalee qara qaban waliif qooduu dhiisuu fi qoricha ajaja ogeessaan qofa fudhachuu.\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• Alkoolii yeruma sana dhiisuu fi yoo iji/gogaan keelloo ta'e ykn dhiita'uun garaa mudate dafanii gara hospitaalaa deemu.",
      },
      "Afar": {
        "name": "Tiruu",
        "category": "Gersi Qokolih Kaxxamta",
        "guide": "1. Ayroorih Xaylo\n• Tiruu qunxo gexosuh, sumaq leemah saytunnoysuh, xoxxoh sukkari madaaluh kee meqe pirootiini uwwaysuh yan kaxxa gersi kinni. Maqarroh yan tiruu laqoh kee meetaaboolizmi dafeysa.\n\n2. Geytimta Kee Sababoota\n• Alkooli uqbi gersi tiruut suba yayse, ni'o kee duma yakkal. Hepaataaytis fayrus (B kee C) kee duma dawa tiruu bayissa.\n\n3. Malaalah Kee Umaane\n• Inti kee gogah maqarroh biddo (Jaundice), migdi sonah gersi xiqso annah caddo, qunxo uqbih dabe, qara kee daggaawuh yable. Dawa hinne way tiruu taama wawway yakkal.\n\n4. Waariso\n• Alkooli uqbi gersi gexot uqbinna; xiqso leemah annah uqbi luk hin uqbin. Hepaataaytis taqbi gey, qara leemah hin geysin kee dawa daktari amri luk uqbi.\n\n5. Kulli Geytimte Way Maay Abna?\n• Alkooli saqal kee gexot uqbi; daktari hinne way gersi dawa hin uqbin. Maqarroh biddo, gersi caddo annah qara yable way saqal dawa gey.",
        "healthyCaption": "Saytun Kee Maqarroh Yan Tiruu",
        "diseasedCaption": "Alkooli Anni Biyakih Bayise Tiruu",
      },
      "Somali": {
        "name": "Beerka",
        "healthyCaption": "Beer caafimaad qaba",
        "diseasedCaption": "Beer khamrigu waxyeelleeyay",
        "guide": "1. Hordhac iyo Macnaha — Beerka\n• Beerku waa xubin muhiim ah oo burburiya cuntada, nadiifiya sunta, dheellitira sonkorta dhiiggaa, kanaas soo saara borotiin muhiim ah.\n\n2. Sida uu u Gudbo iyo Sababaha\n• Cabitaanka khamriga oo la badiyo, fayraska cagaarshowga (B iyo C) iyo dawooyinka aan dhakhtar qorin ayaa waxyeelleeya beerka.\n\n3. Calaamadaha iyo Dhibaatooyinka\n• Cagaarshowga indhaha iyo maqaarka, xanuun ama barar caloosha midig, rabti la'aan, lalabo iyo daal ayaa lagu arkaa.\n\n4. Ka-hortagga\n• Joojinta khamriga gabi ahaanba, qaadashada tallaalka cagaarshowga, wadaagid la'aanta walxaha fiiqan iyo isticmaalka dawo uu dhakhtar qoray.\n\n5. Maxaa la Sameeyaa Marka la Qaado?\n• Jooji khamriga isla markiiba oo raadi daryeel isbitaal oo degdeg ah haddii cagaarshow ama barar caloosha ah soo baxo.",
      },
      "Sidaamu": {
        "name": "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "guide": "1. Egoo nna Horo\n• ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።\n\n2. Sai Danna nna Korkaata\n• የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች (B እና C) እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።\n\n3. Malaatanna Qarra\n• የዓይንና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።\n\n4. Agaroosha\n• አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።\n\n5. Amadamme Horo Ma Assa Hasiranno?\n• አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
      },
      "Afoo Wolaytta": {
        "name": "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "guide": "1. Geeshshaanne Birshsha\n• ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች (B እና C) እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።\n\n3. Malaatatanne Metota\n• የዓይንና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።\n\n4. Naagiyoogaa\n• አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
      },
      "ጉራጊኛ": {
        "name": "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "guide": "1. መግቢያና ትርጉም\n• ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች (B እና C) እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።\n\n3. ምልክቶችና ችግሮች\n• የዓይንና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
      },
      "Hadiyya": {
        "name": "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "guide": "1. Xaafammi nna Hooro\n• ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።\n\n2. Higgi nna Korkaata\n• የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች (B እና C) እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።\n\n3. Malaatta nna Qarra\n• የዓይንና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።\n\n4. Agariishsha\n• አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
      },
      "Gaammotho": {
        "name": "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "guide": "1. Dohuwaanne Birshsha\n• ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች (B እና C) እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።\n\n3. Malaatatanne Metota\n• የዓይንና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።\n\n4. Naagiyoogaa\n• አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
      },
      "Kambaatissata": {
        "name": "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "guide": "1. Xaafammi nna Hooro\n• ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።\n\n2. Higgi nna Korkaata\n• የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች (B እና C) እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።\n\n3. Malaatta nna Qarra\n• የዓይንና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።\n\n4. Agariishsha\n• አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
      },
      "Gede'uffa": {
        "name": "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "guide": "1. Seensa nna Maalummaa\n• ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።\n\n2. Karaa Daddarbaa nna Sababoota\n• የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች (B እና C) እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።\n\n3. Mallattoolee nna Rakkoolee\n• የዓይንና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።\n\n4. Ittisa\n• አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
      },
      "ስልጥኛ": {
        "name": "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "guide": "1. መግቢያና ትርጉም\n• ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች (B እና C) እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።\n\n3. ምልክቶችና ችግሮች\n• የዓይንና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
      },
      "Kafi Noono": {
        "name": "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "guide": "1. Macciishsha nna Birshsha\n• ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።\n\n2. Haa'o Ogiyaa nna Gaasota\n• የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች (B እና C) እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።\n\n3. Malaataa nna Metota\n• የዓይንና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።\n\n4. Naagiishsha\n• አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።\n\n5. Oyqettihon Guuye Aysso Oottiyo Besse?\n• አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
      },
      "Dha-Anywaa": {
        "name": "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "guide": "1. Kwinyo kede Tiye\n• ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።\n\n2. Yo Ma Cwalo kede Kelo\n• የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች (B እና C) እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።\n\n3. Nyutho kede Peco\n• የዓይንና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።\n\n4. Gwoko\n• አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።\n\n5. Ka Omak Ngo Ma Timo?\n• አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
      },
      "Thok Naath": {
        "name": "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "guide": "1. Cok Teke kede Tië̈t\n• ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።\n\n2. Dhɔ̈l Buɔ̃ɔ̃th kede Gɔ̃̃r\n• የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች (B እና C) እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።\n\n3. Nyuthni kede Jië̃̃n\n• የዓይንና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።\n\n4. Gwɔ̃̃k\n• አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።\n\n5. Në̃më̃ Cä Mǟk Ngɔ̃̃ Bä Tim?\n• አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
      },
      "በርታኛ": {
        "name": "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "guide": "1. መግቢያና ትርጉም\n• ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች (B እና C) እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።\n\n3. ምልክቶችና ችግሮች\n• የዓይንና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
      },
      "ጉሙዝኛ": {
        "name": "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "guide": "1. መግቢያና ትርጉም\n• ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች (B እና C) እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።\n\n3. ምልክቶችና ችግሮች\n• የዓይንና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
      },
      "ሀረሪኛ": {
        "name": "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "guide": "1. መግቢያና ትርጉም\n• ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች (B እና C) እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።\n\n3. ምልክቶችና ችግሮች\n• የዓይንና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።\n\n4. መከላከያ\n• አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
      },
    },
  },
  {
    "category": "የሰውነት አካላት ንጽጽር",
    "name": "ኩላሊት",
    "mode": "comparison",
    "healthyPhoto": "assets/kidney_healthy.png",
    "diseasedPhoto": "assets/kidney_diseased.png",
    "healthyCaption": "ጤናማ ኩላሊት",
    "diseasedCaption": "በበሽታ የተጎዳ ኩላሊት",
    "guide": "1. መግቢያና ምንነት\n• ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።\n\n4. መከላከያ\n• የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
    "translations": {
      "አማርኛ": {
        "name": "ኩላሊት (Kidneys — ጤናማ vs በሽታ ያጠቃው)",
        "guide": "1. መግቢያና ምንነት\n• ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።\n\n4. መከላከያ\n• የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
      },
      "English": {
        "name": "Kidneys (Healthy vs Diseased)",
        "healthyCaption": "Healthy kidneys",
        "diseasedCaption": "Diseased kidneys",
        "guide": "1. Introduction & Overview — Kidneys (Healthy vs Diseased)\n• The kidneys filter waste products and excess fluid from the blood into urine while balancing water, electrolytes, and blood pressure.\n\n2. Transmission & Causes\n• Uncontrolled high blood pressure and diabetes are leading causes of kidney damage. Repeated urinary infections, kidney stones, or unprescribed medicines can also harm them.\n\n3. Symptoms & Complications\n• Swelling around eyes, legs, or ankles, urine changes, fatigue, and shortness of breath may occur. Severe decline can cause waste buildup in the blood.\n\n4. Prevention\n• Control blood pressure and blood sugar, drink adequate clean water, reduce excess salt, and take medications only as prescribed.\n\n5. What to Do After Exposure / Diagnosis\n• Get blood, urine, and kidney function tests, follow treatment and diet advice closely, and seek prompt care for swelling or urine changes.",
      },
      "ትግርኛ": {
        "name": "ኩላሊት",
        "healthyCaption": "ጥዑይ ኩላሊት",
        "diseasedCaption": "ብሕማም ዝተጎድኡ ኩላሊት",
        "guide": "1. መእተዊን ትርጉምን — ኩላሊት\n• ኩላሊት ካብ ደም ጎሓፍን ትርፍ ፈሳስን ብሽንቲ የውጽእ፡ ሚዛን ማይን ጸቕጢ ደምን ድማ ይሕሉ።\n\n2. መንገዲ ምትሕልላፍን ምኽንያታትን\n• ልዑል ጸቕጢ ደምን ሕማም ሽኮርን እንተዘይተቈጻጸሩ፡ ተደጋጋሚ ረኽሲ ሽንትን እምኒ ኩላሊትን ንኩላሊት ይጎድኡ።\n\n3. ምልክታትን ሳዕቤናትን\n• ሕበጥ ኣብ ዙርያ ዓይኒ፡ እግር ወይ ጨቈር፡ ለውጢ ሽንቲ፡ ድኻምን ሕጽረት ትንፋስን ክርአ ይኽእል።\n\n4. ምክልኻል\n• ጸቕጢ ደምን ሽኮርን ምቍጽጻር፡ እኹል ጽሩይ ማይ ምስታይ፡ ጨው ምንካይን መድሃኒት ብትእዛዝ ሓኪም ጥራይ ምውሳድን።\n\n5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?\n• መርመራ ደም፡ ሽንትን ኩላሊትን ምግባር፡ ሕበጥ ወይ ለውጢ ሽንቲ ምስ ዝርአ ቀልጢፍካ ሓኪም ምምኽር።",
      },
      "Afaan Oromoo": {
        "name": "Kale'",
        "healthyCaption": "Kalee fayyaa qabu",
        "diseasedCaption": "Kalee dhukkubaan miidhame",
        "guide": "1. Seensa fi Maalummaa — Kale'\n• Kaleen xuraa fi dhangala'aa dhiiga keessa jiru fincaaniin baasa; madaallii bishaanii fi dhiibbaa dhiigaa eega.\n\n2. Karaa Daddarbaa fi Sababoota\n• Dhiibbaa dhiigaa ol'aanaa fi dhukkuba sukkaaraa to'achuu dhiisuu, infekshinii fincaanii deddeebi'uu fi dhagaa kalee kalee miidhu.\n\n3. Mallattoolee fi Rakkoolee\n• Dhiita'uu naannoo ijaa, miilaa ykn qurxummii, jijjiiramuu fincaanii, dadhabbii fi hargansuu ciccituu mul'achuu danda'a.\n\n4. Ittisa\n• Dhiibbaa dhiigaa fi sukkaara to'achuu, bishaan qulqulluu gahaa dhuguu, soogidda hir'isuu fi qoricha ajaja ogeessaan qofa fudhachuu.\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• Qorannoo dhiigaa, fincaanii fi kalee gochuu; dhiita'uun ykn jijjiiramni fincaanii yoo mul'ate dafanii ogeessa fayyaa mariisuu.",
      },
      "Afar": {
        "name": "Kale'",
        "category": "Gersi Qokolih Kaxxamta",
        "guide": "1. Ayroorih Xaylo\n• Kale' xoxxoh addak wasak kee gersi lee fincaanih luk qellih fanah yeyyee. Laqoh lee, ma'din kee xoxxoh dhiibba madaali dafeysa.\n\n2. Geytimta Kee Sababoota\n• Kaxxa xoxxoh dhiibba kee sukkari biyak waqdi hinne way kale' bayissa. Fincaanih cawwi, xaba kee daktari hinne way dawa sababa yakkal.\n\n3. Malaalah Kee Umaane\n• Inti gersi, luk annah qara caddo, fincaanih uqbi annah biddo, daggaawuh kee nefis xiqso yable. Kaxxa bayiso wasak yaysa.\n\n4. Waariso\n• Xoxxoh dhiibba kee sukkari uqbi madaali, meqe saytun lee uqbi, caddo xiqsoys kee dawa daktari amri luk uqbi.\n\n5. Kulli Geytimte Way Maay Abna?\n• Xoxxoh, fincaan kee kale' taama madaali gey; dawa kee qunxo leemah meqe leemah gey. Caddo annah fincaan biddo yable way daktari gey.",
        "healthyCaption": "Maqarroh Yan Kale'",
        "diseasedCaption": "Biyak Anni Bayisih Bayise Kale'",
      },
      "Somali": {
        "name": "Kelyaha",
        "healthyCaption": "Kelyo caafimaad qaba",
        "diseasedCaption": "Kelyo cudurku waxyeelleeyay",
        "guide": "1. Hordhac iyo Macnaha — Kelyaha\n• Kelyuhu waxay ka sifayaan dhiigga wasakhda iyo dareeraha ziadka ah iyagoo u marinaya kaadida, waxayna ilaaliyaan dheelitirka biyaha iyo cadaadiska dhiigga.\n\n2. Sida uu u Gudbo iyo Sababaha\n• Dhiig-karka aan la xakamayn iyo macaanka, caabuqa kaadida ee soo noqnoqda iyo dhagaxa kelyaha ayaa waxyeelleeya kelyaha.\n\n3. Calaamadaha iyo Dhibaatooyinka\n• Barar ku yimaadda indhaha agagaarkooda, lugaha ama anqawga, isbeddelka kaadida, daal iyo neefsasho gaaban ayaa dhici kara.\n\n4. Ka-hortagga\n• Xakamaynta dhiig-karka iyo sonkorta, cabbitaanka biyo nadiif ah oo ku filan, yaraynta cusbo iyo qaadashada dawo uu dhakhtar qoray.\n\n5. Maxaa la Sameeyaa Marka la Qaado?\n• Samee baaritaanka dhiigga, kaadida iyo kelyaha; raadi daryeel degdeg ah haddii barar ama isbeddel kaadi ah yimaado.",
      },
      "Sidaamu": {
        "name": "Kidneys (Healthy vs Diseased)",
        "guide": "1. Egoo nna Horo\n• ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።\n\n2. Sai Danna nna Korkaata\n• ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Malaatanna Qarra\n• በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።\n\n4. Agaroosha\n• የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።\n\n5. Amadamme Horo Ma Assa Hasiranno?\n• የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
      },
      "Afoo Wolaytta": {
        "name": "Kidneys (Healthy vs Diseased)",
        "guide": "1. Geeshshaanne Birshsha\n• ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Malaatatanne Metota\n• በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።\n\n4. Naagiyoogaa\n• የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
      },
      "ጉራጊኛ": {
        "name": "Kidneys (Healthy vs Diseased)",
        "guide": "1. መግቢያና ትርጉም\n• ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።\n\n4. መከላከያ\n• የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
      },
      "Hadiyya": {
        "name": "Kidneys (Healthy vs Diseased)",
        "guide": "1. Xaafammi nna Hooro\n• ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።\n\n2. Higgi nna Korkaata\n• ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Malaatta nna Qarra\n• በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።\n\n4. Agariishsha\n• የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
      },
      "Gaammotho": {
        "name": "Kidneys (Healthy vs Diseased)",
        "guide": "1. Dohuwaanne Birshsha\n• ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Malaatatanne Metota\n• በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።\n\n4. Naagiyoogaa\n• የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
      },
      "Kambaatissata": {
        "name": "Kidneys (Healthy vs Diseased)",
        "guide": "1. Xaafammi nna Hooro\n• ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።\n\n2. Higgi nna Korkaata\n• ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Malaatta nna Qarra\n• በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።\n\n4. Agariishsha\n• የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
      },
      "Gede'uffa": {
        "name": "Kidneys (Healthy vs Diseased)",
        "guide": "1. Seensa nna Maalummaa\n• ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።\n\n2. Karaa Daddarbaa nna Sababoota\n• ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Mallattoolee nna Rakkoolee\n• በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።\n\n4. Ittisa\n• የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
      },
      "ስልጥኛ": {
        "name": "Kidneys (Healthy vs Diseased)",
        "guide": "1. መግቢያና ትርጉም\n• ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።\n\n4. መከላከያ\n• የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
      },
      "Kafi Noono": {
        "name": "Kidneys (Healthy vs Diseased)",
        "guide": "1. Macciishsha nna Birshsha\n• ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።\n\n2. Haa'o Ogiyaa nna Gaasota\n• ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Malaataa nna Metota\n• በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።\n\n4. Naagiishsha\n• የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።\n\n5. Oyqettihon Guuye Aysso Oottiyo Besse?\n• የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
      },
      "Dha-Anywaa": {
        "name": "Kidneys (Healthy vs Diseased)",
        "guide": "1. Kwinyo kede Tiye\n• ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።\n\n2. Yo Ma Cwalo kede Kelo\n• ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Nyutho kede Peco\n• በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።\n\n4. Gwoko\n• የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።\n\n5. Ka Omak Ngo Ma Timo?\n• የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
      },
      "Thok Naath": {
        "name": "Kidneys (Healthy vs Diseased)",
        "guide": "1. Cok Teke kede Tië̈t\n• ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።\n\n2. Dhɔ̈l Buɔ̃ɔ̃th kede Gɔ̃̃r\n• ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Nyuthni kede Jië̃̃n\n• በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።\n\n4. Gwɔ̃̃k\n• የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።\n\n5. Në̃më̃ Cä Mǟk Ngɔ̃̃ Bä Tim?\n• የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
      },
      "በርታኛ": {
        "name": "Kidneys (Healthy vs Diseased)",
        "guide": "1. መግቢያና ትርጉም\n• ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።\n\n4. መከላከያ\n• የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
      },
      "ጉሙዝኛ": {
        "name": "Kidneys (Healthy vs Diseased)",
        "guide": "1. መግቢያና ትርጉም\n• ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።\n\n4. መከላከያ\n• የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
      },
      "ሀረሪኛ": {
        "name": "Kidneys (Healthy vs Diseased)",
        "guide": "1. መግቢያና ትርጉም\n• ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።\n\n4. መከላከያ\n• የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
      },
    },
  },
  {
    "category": "በሲጋራ ምክንያት የሚመጡ በሽታዎች",
    "name": "የሲጋራ ጉዳቶች",
    "mode": "single",
    "photo": "assets/Smoking-Related Diseases.png",
    "photoCaption": "የሲጋራ ማጨስ በሰውነት ላይ የሚያስከትለው ጉዳት",
    "guide": "1. መግቢያና ምንነት\n• ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ  በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።\n\n3. ምልክቶችና ችግሮች\n• የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።\n\n4. መከላከያ\n• ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
    "translations": {
      "አማርኛ": {
        "name": "የሲጋራ ጉዳቶች (Smoking-Related Diseases)",
        "guide": "1. መግቢያና ምንነት\n• ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።\n\n3. ምልክቶችና ችግሮች\n• የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።\n\n4. መከላከያ\n• ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
      },
      "English": {
        "name": "Smoking-Related Diseases",
        "guide": "1. Introduction & Overview — Smoking-Related Diseases\n• Smoking delivers nicotine and thousands of toxic, cancer-causing chemicals into the body, harming the lungs, heart, and blood vessels.\n\n2. Transmission & Causes\n• Direct cigarette or tobacco use is the main cause. Breathing second-hand smoke also harms children, pregnant women, and people with heart or lung conditions.\n\n3. Symptoms & Complications\n• Chronic cough, shortness of breath, reduced stamina, chest discomfort, and oral issues may occur. Long-term smoking raises risks of lung disease, heart attack, stroke, and cancer.\n\n4. Prevention\n• Never start smoking or tobacco use, keep homes and workplaces smoke-free, and promote smoke-free habits.\n\n5. What to Do After Exposure / Diagnosis\n• Quit smoking completely—stopping at any age benefits health—and get lung, blood pressure, and heart checkups.",
      },
      "ትግርኛ": {
        "name": "ጉድኣት ሽጋራ",
        "guide": "1. መእተዊን ትርጉምን — ጉድኣት ሽጋራ\n• ሽጋራ ምትካኽ ኒኮቲንን ካልኦት ኣሽሓት መርዛማን ካንሰር ዘምጽኡን ኬሚካላትን ናብ ሰብነት የእቱ፡ ንሳንባን ልብን ድማ ይጎድእ።\n\n2. መንገዲ ምትሕልላፍን ምኽንያታትን\n• ቀጥታ ሽጋራ ምትካኽን ካብ ካልኦት ዝወጽእ ትኪ ሽጋራ ምስትንፋስን ቀንዲ ምኽንያት እዩ።\n\n3. ምልክታትን ሳዕቤናትን\n• ዘይቋርጽ ስዓል፡ ሕጽረት ትንፋስ፡ ምድካምን ቃንዛ ሕቑፍን ይርአ፡ ንነዊሕ እዋን ምትካኽ ሕማም ልቢ፡ ስትሮክን ካንሰርን የስዕብ።\n\n4. ምክልኻል\n• ሽጋራ ዘይምትካኽን ገዛን ቦታ ስራሕን ካብ ትኪ ናጻ ምግባርን።\n\n5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?\n• ሽጋራ ምሉእ ብምሉእ ምቚራጽ፡ መርመራ ሳንባ፡ ጸቕጢ ደምን ልብን ምግባር።",
      },
      "Afaan Oromoo": {
        "name": "Miidhaa Sigaaraa",
        "guide": "1. Seensa fi Maalummaa — Miidhaa Sigaaraa\n• Sigaaraa xuuxuun nikootiinii fi keemikaalota kumaatamaan lakkaa'aman qaama keessa galchuun sombaa, onnee fi ujummoo dhiigaa miidha.\n\n2. Karaa Daddarbaa fi Sababoota\n• Sigaaraa kallattiin xuuxuu fi aara sigaaraa namoonni biroo xuuxan hargansuu (second-hand smoke) sababa guddaa dha.\n\n3. Mallattoolee fi Rakkoolee\n• Qufaa walirraa hin cinne, hargansuu ciccituu, dadhabbii fi dhukkubbii qomaa mul'ata; yeroo dheeraaf xuuxuun dhukkuba onnee, istirookii fi kaansarii fida.\n\n4. Ittisa\n• Sigaaraa xuuxuu dhiisuu fi manaafi bakka hojii aara irraa bilisa gochuu.\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• Sigaaraa guutummaatti dhiisuu; qorannoo sombaa, dhiibbaa dhiigaa fi onnee gochuu.",
      },
      "Afar": {
        "name": "Sigaarah Bayiso",
        "category": "Sigaarah Sababih Geytima Biyak",
        "guide": "1. Ayroorih Xaylo\n• Sigaara uqbi nikootiini luk kaxxa sumaq kee kaansari yaysa keemikaalitte laqoh addat culsa, rooli, sadi kee xoxxoh gexot bayissa.\n\n2. Geytimta Kee Sababoota\n• Sigaara annah tumaaba uqbi kaxxa sababa kinni. Gersi mari uqba qiddi nefis (second-hand smoke) uwwayti kee gersi leemah kaxxa bayiso yakkal.\n\n3. Malaalah Kee Umaane\n• Maqarroh akko, nefis xiqso, laqoh xiqso, sanduqih xiqso kee af/ilka biyak yable. Wakti gexot uqbi roolih biyak, sadi gersi, istirook kee kaansari yakkal.\n\n4. Waariso\n• Sigaara annah tumaaba hin uqbin kee buqre kee taamah araca qiddik saytunnoys. Sigaarah bayiso barsiis kee meqe leemah dafeysi.\n\n5. Kulli Geytimte Way Maay Abna?\n• Sigaara gersi gexot uqbi — umri gersi gexot uqbi laqoh meqe le. Rooli, xoxxoh dhiibba kee sadi madaali gey.",
        "photoCaption": "Sigaarah Bayiso Kee Waariso",
      },
      "Somali": {
        "name": "Dhibaatooyinka Sigaarka",
        "guide": "1. Hordhac iyo Macnaha — Dhibaatooyinka Sigaarka\n• Sigaarka oo la cabbo wuxuu jirka geliyaa nikootiin iyo kumanaan kiimikooyin sun ah oo keena kansar, wuxuuna waxyeelleeyaa sambabka iyo wadnaha.\n\n2. Sida uu u Gudbo iyo Sababaha\n• Cabitaanka tooska ah ee sigaarka ama tubaakada iyo neefsashada qiiqa sigaarka dadka kale cabbaan ayaa sabab u ah.\n\n3. Calaamadaha iyo Dhibaatooyinka\n• Qufac joogto ah, neefsasho gaaban, daal iyo xanuun laabta ah ayaa dhaca; cabitaanka muddada dheer wuxuu keenaa cudur sambab, wadne-xanuun, istaroog iyo kansar.\n\n4. Ka-hortagga\n• Ha bilaabin cabitaanka sigaarka, ka dhig guriga iyo goobta shaqada meelo qiiqoodu ka fog yahay oo dhiirrigeli caadooyin caafimaad leh.\n\n5. Maxaa la Sameeyaa Marka la Qaado?\n• Jooji sigaarka gabi ahaanba—joojintiisu xilli kasta waxay faa'iido u leedahay caafimaadka—oo samee baaritaan sambab, dhiig-kar iyo wadne.",
      },
      "Sidaamu": {
        "name": "Smoking-Related Diseases",
        "guide": "1. Egoo nna Horo\n• ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።\n\n2. Sai Danna nna Korkaata\n• ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።\n\n3. Malaatanna Qarra\n• የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።\n\n4. Agaroosha\n• ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።\n\n5. Amadamme Horo Ma Assa Hasiranno?\n• ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
      },
      "Afoo Wolaytta": {
        "name": "Smoking-Related Diseases",
        "guide": "1. Geeshshaanne Birshsha\n• ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።\n\n3. Malaatatanne Metota\n• የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።\n\n4. Naagiyoogaa\n• ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
      },
      "ጉራጊኛ": {
        "name": "Smoking-Related Diseases",
        "guide": "1. መግቢያና ትርጉም\n• ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።\n\n3. ምልክቶችና ችግሮች\n• የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።\n\n4. መከላከያ\n• ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
      },
      "Hadiyya": {
        "name": "Smoking-Related Diseases",
        "guide": "1. Xaafammi nna Hooro\n• ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።\n\n2. Higgi nna Korkaata\n• ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።\n\n3. Malaatta nna Qarra\n• የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።\n\n4. Agariishsha\n• ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
      },
      "Gaammotho": {
        "name": "Smoking-Related Diseases",
        "guide": "1. Dohuwaanne Birshsha\n• ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።\n\n3. Malaatatanne Metota\n• የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።\n\n4. Naagiyoogaa\n• ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
      },
      "Kambaatissata": {
        "name": "Smoking-Related Diseases",
        "guide": "1. Xaafammi nna Hooro\n• ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።\n\n2. Higgi nna Korkaata\n• ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።\n\n3. Malaatta nna Qarra\n• የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።\n\n4. Agariishsha\n• ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
      },
      "Gede'uffa": {
        "name": "Smoking-Related Diseases",
        "guide": "1. Seensa nna Maalummaa\n• ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።\n\n2. Karaa Daddarbaa nna Sababoota\n• ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።\n\n3. Mallattoolee nna Rakkoolee\n• የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።\n\n4. Ittisa\n• ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
      },
      "ስልጥኛ": {
        "name": "Smoking-Related Diseases",
        "guide": "1. መግቢያና ትርጉም\n• ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።\n\n3. ምልክቶችና ችግሮች\n• የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።\n\n4. መከላከያ\n• ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
      },
      "Kafi Noono": {
        "name": "Smoking-Related Diseases",
        "guide": "1. Macciishsha nna Birshsha\n• ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።\n\n2. Haa'o Ogiyaa nna Gaasota\n• ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።\n\n3. Malaataa nna Metota\n• የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።\n\n4. Naagiishsha\n• ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።\n\n5. Oyqettihon Guuye Aysso Oottiyo Besse?\n• ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
      },
      "Dha-Anywaa": {
        "name": "Smoking-Related Diseases",
        "guide": "1. Kwinyo kede Tiye\n• ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።\n\n2. Yo Ma Cwalo kede Kelo\n• ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።\n\n3. Nyutho kede Peco\n• የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።\n\n4. Gwoko\n• ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።\n\n5. Ka Omak Ngo Ma Timo?\n• ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
      },
      "Thok Naath": {
        "name": "Smoking-Related Diseases",
        "guide": "1. Cok Teke kede Tië̈t\n• ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።\n\n2. Dhɔ̈l Buɔ̃ɔ̃th kede Gɔ̃̃r\n• ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።\n\n3. Nyuthni kede Jië̃̃n\n• የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።\n\n4. Gwɔ̃̃k\n• ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።\n\n5. Në̃më̃ Cä Mǟk Ngɔ̃̃ Bä Tim?\n• ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
      },
      "በርታኛ": {
        "name": "Smoking-Related Diseases",
        "guide": "1. መግቢያና ትርጉም\n• ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።\n\n3. ምልክቶችና ችግሮች\n• የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።\n\n4. መከላከያ\n• ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
      },
      "ጉሙዝኛ": {
        "name": "Smoking-Related Diseases",
        "guide": "1. መግቢያና ትርጉም\n• ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።\n\n3. ምልክቶችና ችግሮች\n• የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።\n\n4. መከላከያ\n• ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
      },
      "ሀረሪኛ": {
        "name": "Smoking-Related Diseases",
        "guide": "1. መግቢያና ትርጉም\n• ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።\n\n3. ምልክቶችና ችግሮች\n• የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።\n\n4. መከላከያ\n• ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
      },
    },
  },
  {
    "category": "በመጠጥ (አልኮል) ምክንያት የሚመጡ በሽታዎች",
    "name": "የአልኮል ጉዳቶች",
    "mode": "single",
    "photo": "assets/Alcohol-Related Diseases.png",
    "photoCaption":
        "የአልኮል (መጠጥ) አጠቃቀም በሰውነት ላይ የሚያስከትለው ተጽዕኖ (Alcohol-Related Diseases)",
    "guide": "1. መግቢያና ምንነት\n• የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።\n\n3. ምልክቶችና ችግሮች\n• የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።\n\n4. መከላከያ\n• አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
    "translations": {
      "አማርኛ": {
        "name": "የአልኮል / የመጠጥ ጉዳቶች (Alcohol-Related Diseases)",
        "guide": "1. መግቢያና ምንነት\n• የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።\n\n3. ምልክቶችና ችግሮች\n• የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።\n\n4. መከላከያ\n• አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
      },
      "English": {
        "name": "Alcohol-Related Diseases",
        "guide": "1. Introduction & Overview — Alcohol-Related Diseases\n• Frequent or heavy alcohol use can harm the liver, brain, stomach, heart, and mental well-being.\n\n2. Transmission & Causes\n• Drinking large amounts at once or repeatedly, drinking on an empty stomach, and alcohol dependence are key causes.\n\n3. Symptoms & Complications\n• Liver discomfort or yellowing, stomach pain/nausea/vomiting, raised blood pressure, poor sleep, and memory or mood issues may occur.\n\n4. Prevention\n• Avoid or strictly limit alcohol, never drink before driving or hazardous tasks, and use healthy stress coping habits.\n\n5. What to Do After Exposure / Diagnosis\n• Stop alcohol use—seeking medical support if withdrawal occurs—and get liver, stomach, and blood pressure checks.",
      },
      "ትግርኛ": {
        "name": "ጉድኣት ኣልኮል",
        "guide": "1. መእተዊን ትርጉምን — ጉድኣት ኣልኮል\n• ኣልኮል ብዝሒ ወይ ቀጻሊ ምስታይ ንጉበት፡ ሓንጎል፡ ጨጉሪ፡ ልብን ኣእምሮኣዊ ጥዕናን ይጎድእ።\n\n2. መንገዲ ምትሕልላፍን ምኽንያታትን\n• ብዝሒ ኣልኮል ብሓንሳብ ወይ ብተደጋጋሚ ምስታይ፡ ብጥምየት ምስታይን ጥገኝነት ኣልኮልን ቀንዲ ምኽንያታት እዮም።\n\n3. ምልክታትን ሳዕቤናትን\n• ቃንዛ ጉበት ወይ ቢጫነት፡ ቃንዛ ጨጉሪ/ምትፋእ፡ ምውሳኽ ጸቕጢ ደም፡ ምዝባዕ ድቃስን ጸገም ምዝካርን ይርአ።\n\n4. ምክልኻል\n• ኣልኮል ምቚራጽ ወይ ምውሳን፡ ቅድሚ ምዝዋር መኪና ዘይምስታይን ጭንቀት ብጥዑይ መንገድ ምቍጽጻርን።\n\n5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?\n• ኣልኮል ምቚራጽ፡ መርመራ ጉበት፡ ጨጉርን ጸቕጢ ደምን ምግባርን ሓኪም ምምኽርን።",
      },
      "Afaan Oromoo": {
        "name": "Miidhaa Alkoolii",
        "guide": "1. Seensa fi Maalummaa — Miidhaa Alkoolii\n• Alkoolii baay'isuu ykn yeroo hundaa dhuguun tiruu, sammuu, garaacha, onnee fi fayyaa sammuu miidha.\n\n2. Karaa Daddarbaa fi Sababoota\n• Alkoolii hedduu yeroo tokkotti ykn deddeebi'anii dhuguu, garaa duwwaatti dhuguu fi itti araaramuu sababoota ijoo dha.\n\n3. Mallattoolee fi Rakkoolee\n• Dhukkubbii tiruu ykn keelloo ta'uu, dhukkubbii garaachaa/ol-deebisuu, dhiibbaan dhiigaa dabaluu, hirribni dhabamuu fi rakkoo yaadannoo mul'ata.\n\n4. Ittisa\n• Alkoolii dhiisuu ykn baay'ee daangessuu, osoo hin oofiiniin dura dhuguu dhiisuu fi dhiphina karaa fayyaa qabeessaan furuu.\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• Alkoolii dhiisuu; qorannoo tiruu, garaachaa fi dhiibbaa dhiigaa gochuu fi ogeessa fayyaa mariisuu.",
      },
      "Afar": {
        "name": "Alkoolih Bayiso",
        "category": "Alkoolih Sababih Geytima Biyak",
        "guide": "1. Ayroorih Xaylo\n• Alkooli waqdi le annah uqbi luk uqbi tiruu, sammu, qunxo, sadi kee sammuh laqoh bayissa.\n\n2. Geytimta Kee Sababoota\n• Kaxxa alkooli adda annah gersi gexot uqbi, xiqso leemah uqbi kee alkoolih gersi kaxxa sababa kinni.\n\n3. Malaalah Kee Umaane\n• Tiruu xiqso annah maqarroh biddo, qunxo xiqso/qara, xoxxoh dhiibba uqbi, sadi biddo kee xexxa biyak yable.\n\n4. Waariso\n• Alkooli uqbi gersi uqbi xiqsoys; gexot gersi annah kaxxa taama gersi way hin uqbin. Xiqso meqe leemah gey.\n\n5. Kulli Geytimte Way Maay Abna?\n• Alkooli uqbi gersi kaxxa gersi way daktari gersi luk uqbi. Tiruu, qunxo kee xoxxoh dhiibba madaali gey.",
        "photoCaption": "Alkoolih Bayiso Kee Waariso",
      },
      "Somali": {
        "name": "Dhibaatooyinka Alkoolka",
        "guide": "1. Hordhac iyo Macnaha — Dhibaatooyinka Alkoolka\n• Cabitaanka khamriga oo joogto ah ama badan wuxuu waxyeelleeyaa beerka, maskaxda, caloosha, wadnaha iyo caafimaadka maskaxda.\n\n2. Sida uu u Gudbo iyo Sababaha\n• Cabitaanka khamri badan hal mar ama si joogto ah, cabitaanka calool madhan iyo la qabsiga khamriga ayaa sababaha ugu waaweyn ah.\n\n3. Calaamadaha iyo Dhibaatooyinka\n• Xanuunka beerka ama cagaarshow, xanuun caloosha/lalabo/matag, cadaadiska dhiigga oo kaca, hurdo la'aan iyo dhibaato xasuus ayaa dhici kara.\n\n4. Ka-hortagga\n• Ka fogow ama aad u xaddid khamriga, ha cabin ka hor intaadan baabuur wadin ama shaqo halis ah qaban oo isticmaal habab caafimaad leh oo lagu wajaho walaaca.\n\n5. Maxaa la Sameeyaa Marka la Qaado?\n• Jooji khamriga—raadso caawimaad caafimaad haddii calaamado ka-joojin ah yimaadaan—oo samee baaritaanka beerka, caloosha iyo cadaadiska dhiigga.",
      },
      "Sidaamu": {
        "name": "Alcohol-Related Diseases",
        "guide": "1. Egoo nna Horo\n• የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።\n\n2. Sai Danna nna Korkaata\n• ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።\n\n3. Malaatanna Qarra\n• የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።\n\n4. Agaroosha\n• አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።\n\n5. Amadamme Horo Ma Assa Hasiranno?\n• አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
      },
      "Afoo Wolaytta": {
        "name": "Alcohol-Related Diseases",
        "guide": "1. Geeshshaanne Birshsha\n• የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።\n\n3. Malaatatanne Metota\n• የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።\n\n4. Naagiyoogaa\n• አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
      },
      "ጉራጊኛ": {
        "name": "Alcohol-Related Diseases",
        "guide": "1. መግቢያና ትርጉም\n• የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።\n\n3. ምልክቶችና ችግሮች\n• የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።\n\n4. መከላከያ\n• አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
      },
      "Hadiyya": {
        "name": "Alcohol-Related Diseases",
        "guide": "1. Xaafammi nna Hooro\n• የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።\n\n2. Higgi nna Korkaata\n• ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።\n\n3. Malaatta nna Qarra\n• የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።\n\n4. Agariishsha\n• አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
      },
      "Gaammotho": {
        "name": "Alcohol-Related Diseases",
        "guide": "1. Dohuwaanne Birshsha\n• የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።\n\n3. Malaatatanne Metota\n• የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።\n\n4. Naagiyoogaa\n• አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
      },
      "Kambaatissata": {
        "name": "Alcohol-Related Diseases",
        "guide": "1. Xaafammi nna Hooro\n• የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።\n\n2. Higgi nna Korkaata\n• ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።\n\n3. Malaatta nna Qarra\n• የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።\n\n4. Agariishsha\n• አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
      },
      "Gede'uffa": {
        "name": "Alcohol-Related Diseases",
        "guide": "1. Seensa nna Maalummaa\n• የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።\n\n2. Karaa Daddarbaa nna Sababoota\n• ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።\n\n3. Mallattoolee nna Rakkoolee\n• የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።\n\n4. Ittisa\n• አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
      },
      "ስልጥኛ": {
        "name": "Alcohol-Related Diseases",
        "guide": "1. መግቢያና ትርጉም\n• የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።\n\n3. ምልክቶችና ችግሮች\n• የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።\n\n4. መከላከያ\n• አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
      },
      "Kafi Noono": {
        "name": "Alcohol-Related Diseases",
        "guide": "1. Macciishsha nna Birshsha\n• የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።\n\n2. Haa'o Ogiyaa nna Gaasota\n• ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።\n\n3. Malaataa nna Metota\n• የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።\n\n4. Naagiishsha\n• አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።\n\n5. Oyqettihon Guuye Aysso Oottiyo Besse?\n• አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
      },
      "Dha-Anywaa": {
        "name": "Alcohol-Related Diseases",
        "guide": "1. Kwinyo kede Tiye\n• የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።\n\n2. Yo Ma Cwalo kede Kelo\n• ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።\n\n3. Nyutho kede Peco\n• የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።\n\n4. Gwoko\n• አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።\n\n5. Ka Omak Ngo Ma Timo?\n• አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
      },
      "Thok Naath": {
        "name": "Alcohol-Related Diseases",
        "guide": "1. Cok Teke kede Tië̈t\n• የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።\n\n2. Dhɔ̈l Buɔ̃ɔ̃th kede Gɔ̃̃r\n• ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።\n\n3. Nyuthni kede Jië̃̃n\n• የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።\n\n4. Gwɔ̃̃k\n• አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።\n\n5. Në̃më̃ Cä Mǟk Ngɔ̃̃ Bä Tim?\n• አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
      },
      "በርታኛ": {
        "name": "Alcohol-Related Diseases",
        "guide": "1. መግቢያና ትርጉም\n• የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።\n\n3. ምልክቶችና ችግሮች\n• የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።\n\n4. መከላከያ\n• አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
      },
      "ጉሙዝኛ": {
        "name": "Alcohol-Related Diseases",
        "guide": "1. መግቢያና ትርጉም\n• የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።\n\n3. ምልክቶችና ችግሮች\n• የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።\n\n4. መከላከያ\n• አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
      },
      "ሀረሪኛ": {
        "name": "Alcohol-Related Diseases",
        "guide": "1. መግቢያና ትርጉም\n• የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።\n\n3. ምልክቶችና ችግሮች\n• የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።\n\n4. መከላከያ\n• አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
      },
    },
  },
  {
    "category": "በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች",
    "name": "በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች",
    "mode": "single",
    "photo": "assets/STI.png",
    "photoCaption": "በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች ጉዳቶችና ጥንቃቄ",
    "guide": "1. መግቢያና ምንነት\n• በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች  በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።\n\n4. መከላከያ\n• ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን  ማሳከም።",
    "translations": {
      "አማርኛ": {
        "name": "በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs)",
        "guide": "1. መግቢያና ምንነት\n• በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።\n\n4. መከላከያ\n• ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን (partner) ማሳከም።",
      },
      "English": {
        "name": "Sexually Transmitted Infections (STIs)",
        "guide": "1. Introduction & Overview — Sexually Transmitted Infections (STIs)\n• Sexually transmitted infections (STIs) are infections passed mainly through unprotected sexual contact from one person to another.\n\n2. Transmission & Causes\n• Unprotected sex (without condoms), multiple partners, and lack of testing are key causes; some can also spread via blood or from mother to baby.\n\n3. Symptoms & Complications\n• Unusual genital discharge, burning/painful urination, sores/bumps/rashes/itching, or lower abdominal pain may occur, often without early symptoms.\n\n4. Prevention\n• Use condoms consistently and correctly, stay faithful to one partner, and get regular testing and relevant vaccines.\n\n5. What to Do After Exposure / Diagnosis\n• Avoid self-medication; get proper clinic testing and treatment, abstain until cured/treated as advised, and have your partner(s) evaluated too.",
      },
      "ትግርኛ": {
        "name": "ብርኽሰት ጾታዊ ርክብ ዝመሓላለፉ ሕማማት",
        "guide": "1. መእተዊን ትርጉምን — ብርኽሰት ጾታዊ ርክብ ዝመሓላለፉ ሕማማት\n• ብጾታዊ ርክብ ዝመሓላለፉ ሕማማት (STIs) ብቐንዲ ብዘይ ጥንቃቐ ዝግበር ጾታዊ ርክብ ካብ ሰብ ናብ ሰብ ዝመሓላለፉ ረኽስታት እዮም።\n\n2. መንገዲ ምትሕልላፍን ምኽንያታትን\n• ብዘይ ኮንዶም ዝግበር ርክብ፡ ብዙሓት መሻርኽቲ ምህላውን ምርመራ ዘይምግባርን ቀንዲ ምኽንያታት እዮም።\n\n3. ምልክታትን ሳዕቤናትን\n• ዘይልሙድ ፈሳሲ፡ ምንዳድ ወይ ቃንዛ ሽንቲ፡ ቁስሊ/ሕክክ ወይ ቃንዛ ታሕታይ ከብዲ ክርአ ይኽእል፤ ሓድሓደ ግዜ ምልክት ከይሃበ ይጸንሕ።\n\n4. ምክልኻል\n• ኮንዶም ብግቡእን ቀጻልን ምጥቃም፡ ኣብ ሓደ እሙን መሻርኽቲ ምውሳንን ምርመራ ምግባርን።\n\n5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?\n• ብርእስኻ መድሃኒት ዘይምውሳድ፡ ናብ ትካል ጥዕና ኸይድካ ምርመራን ሕክምናን ምርካብን መሻርኽቲ ምሕካምን።",
      },
      "Afaan Oromoo": {
        "name": "Dhukkuboota Walqunnamtii Saalaatiin Daddarban",
        "guide": "1. Seensa fi Maalummaa — Dhukkuboota Walqunnamtii Saalaatiin Daddarban\n• Dhukkuboonni walqunnamtii saalaatiin daddarban (STIs) irra caalaa walqunnamtii saalaa of eeggannoo hin qabneen nama irraa namatti darbu.\n\n2. Karaa Daddarbaa fi Sababoota\n• Walqunnamtii saalaa koondomii malee gochuu, hiriyaa hedduu qabaachuu fi qorannoo dhabuu sababoota ijoo dha.\n\n3. Mallattoolee fi Rakkoolee\n• Dhangala'aan qaama saalaa addaa addaa, yeroo fincaanii gubachuu ykn dhukkubbuu, madaa/fincila/dhukkubbii garaa jalaa mul'achuu danda'a.\n\n4. Ittisa\n• Koondomii sirriitti yeroo hunda fayyadamuu, hiriyaa tokkoof amanamuu fi qorannoo gochuu.\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• Qoricha ofii keenyaaf osoo hin qoratamin fudhachuu dhiisuu; gara dhaabbata fayyaa deemuun yaalamuu fi hiriyaa ofiis yaalchisuu.",
      },
      "Afar": {
        "name": "Gersi Gexot Geytima Biyak",
        "category": "Gersi Gexot Geytima Biyak",
        "guide": "1. Ayroorih Xaylo\n• Gersi gexot geytima biyak (STIs) kaxxa leemah gersi gexot gersi leemah geytima cawwi kinni.\n\n2. Geytimta Kee Sababoota\n• Koondomi hinne way gersi gexot, gersi leemah gey kee madaali xiqso kaxxa sababa kinni. Xoxxoh annah uwwayti fanah gersi gexot yakkal.\n\n3. Malaalah Kee Umaane\n• Gersi biltat, fincaan gersi annah xiqso, mada/qara/xiqso annah gersi xiqso yable; gersi gexot yable way gersi gexot yakkal.\n\n4. Waariso\n• Koondomi meqe kee waqdi le xoros, gersi leemah gey kee madaali kee meqe taqbi xoros.\n\n5. Kulli Geytimte Way Maay Abna?\n• Gersi daktari hinne way dawa hin uqbin; cawwih buxa gex madaali kee dawa gey kee gersi leemah gey daktari gey.",
        "photoCaption": "Gersi Gexot Geytima Biyak Kee Waariso",
      },
      "Somali": {
        "name": "Cudurrada Galmada Laga Qaado",
        "guide": "1. Hordhac iyo Macnaha — Cudurrada Galmada Laga Qaado\n• Cudurrada galmada laga qaado (STIs) waxaa inta badan la isugu gudbiyaa galmo aan lahayn taxaddar ku filan.\n\n2. Sida uu u Gudbo iyo Sababaha\n• Galmo aan cinjir lahayn, lamaane badan iyo baaritaan la'aan ayaa sababaha ugu waaweyn ah; dhiigga ama hooyada ilmahana way u gudbi karaan.\n\n3. Calaamadaha iyo Dhibaatooyinka\n• Dheecaan aan caadi ahayn, gubasho ama xanuun marka la kaadinayo, nabar/cuncun ama xanuun caloosha hoose ah ayaa iman kara.\n\n4. Ka-hortagga\n• Isticmaal cinjir si joogto ah oo sax ah, ku ekaan lammaane aamin ah oo samee baaritaan caafimaad.\n\n5. Maxaa la Sameeyaa Marka la Qaado?\n• Ha qaadan dawo aan baaritaan lagu samayn; u tag xarun caafimaad si laguugu baaro oo laguu daweeyo, lammaanahaagana ha la daweeyo.",
      },
      "Sidaamu": {
        "name": "Sexually Transmitted Infections (STIs)",
        "guide": "1. Egoo nna Horo\n• በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።\n\n2. Sai Danna nna Korkaata\n• ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።\n\n3. Malaatanna Qarra\n• ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።\n\n4. Agaroosha\n• ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።\n\n5. Amadamme Horo Ma Assa Hasiranno?\n• ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን (partner) ማሳከም።",
      },
      "Afoo Wolaytta": {
        "name": "Sexually Transmitted Infections (STIs)",
        "guide": "1. Geeshshaanne Birshsha\n• በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።\n\n2. Aadhdho Ogiyaanne Gaasota\n• ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።\n\n3. Malaatatanne Metota\n• ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።\n\n4. Naagiyoogaa\n• ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን (partner) ማሳከም።",
      },
      "ጉራጊኛ": {
        "name": "Sexually Transmitted Infections (STIs)",
        "guide": "1. መግቢያና ትርጉም\n• በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።\n\n4. መከላከያ\n• ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን (partner) ማሳከም።",
      },
      "Hadiyya": {
        "name": "Sexually Transmitted Infections (STIs)",
        "guide": "1. Xaafammi nna Hooro\n• በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።\n\n2. Higgi nna Korkaata\n• ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።\n\n3. Malaatta nna Qarra\n• ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።\n\n4. Agariishsha\n• ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን (partner) ማሳከም።",
      },
      "Gaammotho": {
        "name": "Sexually Transmitted Infections (STIs)",
        "guide": "1. Dohuwaanne Birshsha\n• በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።\n\n2. Aadhdho Ogiyaanne Gaasota\n• ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።\n\n3. Malaatatanne Metota\n• ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።\n\n4. Naagiyoogaa\n• ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን (partner) ማሳከም።",
      },
      "Kambaatissata": {
        "name": "Sexually Transmitted Infections (STIs)",
        "guide": "1. Xaafammi nna Hooro\n• በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።\n\n2. Higgi nna Korkaata\n• ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።\n\n3. Malaatta nna Qarra\n• ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።\n\n4. Agariishsha\n• ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን (partner) ማሳከም።",
      },
      "Gede'uffa": {
        "name": "Sexually Transmitted Infections (STIs)",
        "guide": "1. Seensa nna Maalummaa\n• በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።\n\n2. Karaa Daddarbaa nna Sababoota\n• ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።\n\n3. Mallattoolee nna Rakkoolee\n• ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።\n\n4. Ittisa\n• ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን (partner) ማሳከም።",
      },
      "ስልጥኛ": {
        "name": "Sexually Transmitted Infections (STIs)",
        "guide": "1. መግቢያና ትርጉም\n• በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።\n\n4. መከላከያ\n• ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን (partner) ማሳከም።",
      },
      "Kafi Noono": {
        "name": "Sexually Transmitted Infections (STIs)",
        "guide": "1. Macciishsha nna Birshsha\n• በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።\n\n2. Haa'o Ogiyaa nna Gaasota\n• ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።\n\n3. Malaataa nna Metota\n• ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።\n\n4. Naagiishsha\n• ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።\n\n5. Oyqettihon Guuye Aysso Oottiyo Besse?\n• ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን (partner) ማሳከም።",
      },
      "Dha-Anywaa": {
        "name": "Sexually Transmitted Infections (STIs)",
        "guide": "1. Kwinyo kede Tiye\n• በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።\n\n2. Yo Ma Cwalo kede Kelo\n• ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።\n\n3. Nyutho kede Peco\n• ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።\n\n4. Gwoko\n• ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።\n\n5. Ka Omak Ngo Ma Timo?\n• ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን (partner) ማሳከም።",
      },
      "Thok Naath": {
        "name": "Sexually Transmitted Infections (STIs)",
        "guide": "1. Cok Teke kede Tië̈t\n• በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።\n\n2. Dhɔ̈l Buɔ̃ɔ̃th kede Gɔ̃̃r\n• ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።\n\n3. Nyuthni kede Jië̃̃n\n• ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።\n\n4. Gwɔ̃̃k\n• ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።\n\n5. Në̃më̃ Cä Mǟk Ngɔ̃̃ Bä Tim?\n• ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን (partner) ማሳከም።",
      },
      "በርታኛ": {
        "name": "Sexually Transmitted Infections (STIs)",
        "guide": "1. መግቢያና ትርጉም\n• በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።\n\n4. መከላከያ\n• ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን (partner) ማሳከም።",
      },
      "ጉሙዝኛ": {
        "name": "Sexually Transmitted Infections (STIs)",
        "guide": "1. መግቢያና ትርጉም\n• በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።\n\n4. መከላከያ\n• ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን (partner) ማሳከም።",
      },
      "ሀረሪኛ": {
        "name": "Sexually Transmitted Infections (STIs)",
        "guide": "1. መግቢያና ትርጉም\n• በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።\n\n4. መከላከያ\n• ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን (partner) ማሳከም።",
      },
    },
  },
  {
    "category": "የኤችአይቪ እና ኤድስ ትምህርት",
    "name": "ኤችአይቪ እና ኤድስ",
    "mode": "single",
    "photo": "assets/hiv_aids.png",
    "photoCaption": "ስለ ኤችአይቪ እና ኤድስ ግንዛቤና ድጋፍ",
    "guide": "1. ምንነት\n• ኤችአይቪ የሰውነትን የመከላከያ ስርዓት የሚያጠቃ ቫይረስ ነው። ኤድስ ኤችአይቪ ሳይታከም ሲቆይ ሊደርስ የሚችል ከባድ ደረጃ ነው፤ ሁለቱ አንድ አይደሉም። መድኃኒት ቫይረሱን ይቆጣጠራል፣ ግን ሙሉ በሙሉ የሚያጠፋ መድኃኒት አሁን የለም።\n\n2. የሚተላለፍበት መንገድ\n• በደም፣ በዘር ፈሳሽ፣ በሴት ብልትና በፊንጢጣ ፈሳሽ፣ እንዲሁም በጡት ወተት ሊተላለፍ ይችላል። ያለ መከላከያ ወሲባዊ ግንኙነት፣ መርፌ መጋራት፣ ያልተመረመረ ደም መውሰድ፣ ወይም ከእናት ወደ ልጅ በእርግዝና፣ በወሊድና በጡት ማጥባት ጊዜ ሊተላለፍ ይችላል።\n• በመጨባበጥ፣ በማቀፍ፣ ምግብ ወይም መጸዳጃ ቤት በመጋራት፣ ወይም በትንኝ አይተላለፍም።\n\n3. ምልክቶችና ምርመራ\n• ትኩሳት፣ ድካም ወይም የጉሮሮ ህመም ሊኖር ይችላል፤ ምልክት ሳይኖርም ለረጅም ጊዜ ሊቆይ ይችላል። ምልክት ብቻ ኤችአይቪን አያረጋግጥም፤ ምርመራ ብቻ ያረጋግጣል።\n\n4. መከላከያ\n• ኮንዶም ይጠቀሙ፣ መርፌ አይጋሩ፣ የደም ደህንነቱ መረጋገጡን ያረጋግጡ፣ እና ስለ ቅድመ መከላከያ መድኃኒት ከጤና ባለሙያ ጋር ይወያዩ። ሊያጋልጥ የሚችል ነገር ከተፈጠረ፣ ከተጋላጭነት በኋላ የሚሰጠውን መከላከያ ሕክምና ለማግኘት በ72 ሰዓት ውስጥ ወደ ጤና ተቋም ይሂዱ።\n\n5. ሕክምናና ቀጣይ እርምጃ\n• ቫይረሱን የሚቆጣጠር መድኃኒት በየቀኑ በባለሙያ መመሪያ ይውሰዱ፤ አታቋርጡ እና የክትትል ምርመራ ያድርጉ። በሕክምና ክትትል የቫይረሱ መጠን በተደጋጋሚ ምርመራ የማይታይ ደረጃ ላይ ከቆየ፣ በወሲባዊ ግንኙነት አይተላለፍም። ለምርመራ፣ ለሕክምና ወይም ከተጋላጭነት በኋላ እርዳታ ወደ ጤና ተቋም ይሂዱ፤ የታካሚዎችን ግላዊነት ያክብሩ።",
    "translations": {
      "English": {
        "category": "HIV and AIDS education",
        "name": "HIV and AIDS",
        "photoCaption": "HIV and AIDS awareness and support",
        "guide": "1. What HIV and AIDS Mean\n• HIV is a virus that attacks the immune system. AIDS is the most advanced stage of HIV infection when it is untreated; they are not the same thing. Treatment can control HIV, but there is currently no cure.\n\n2. How HIV Is Transmitted\n• HIV can pass through blood, semen, vaginal fluids, rectal fluids, and breast milk. Transmission can occur through sex without effective protection, sharing needles or syringes, unscreened blood, and from parent to child during pregnancy, birth, or breastfeeding.\n• HIV is not spread by hugging, handshakes, sharing food or toilets, or mosquito bites.\n\n3. Symptoms and Testing\n• Some people have a short illness with fever or fatigue, while many have no symptoms for years. Symptoms cannot confirm HIV; only a test can.\n\n4. Prevention\n• Use condoms, do not share needles, make sure blood is screened, and ask a health professional about pre-exposure prevention medicine (PrEP). If a possible exposure occurs, seek post-exposure prevention medicine (PEP) urgently and within 72 hours.\n\n5. Treatment and Next Steps\n• Take HIV treatment every day as prescribed and attend follow-up tests; do not stop treatment without a clinician. When treatment keeps the viral load undetectable, confirmed by regular testing, HIV is not transmitted through sex. Visit a health facility for testing, treatment, or help after a possible exposure, and respect patients' privacy.",
      },
      "ትግርኛ": {
        "category": "ትምህርቲ ኤችኣይቪን ኤድስን",
        "name": "ኤችኣይቪን ኤድስን",
        "photoCaption": "ትምህርቲን ደገፍን ኤችኣይቪን ኤድስን",
        "guide": "1. ትርጉም ኤችኣይቪን ኤድስን\n• ኤችኣይቪ ንስርዓት ምክልኻል ሰብነት ዝጎድእ ቫይረስ እዩ። ኤድስ ኤችኣይቪ ከይተሓከመ እንተጸኒሑ ዝመጽእ ዝለዓለ ደረጃ ሕማም እዩ፤ ክልቲኦም ሓደ ኣይኮኑን። ሕክምና ነቲ ቫይረስ ይቆጻጸሮ፣ ግን ንምሉእ ብምሉእ ዘጥፍእ መድሃኒት ኣይተረኽበን።\n\n2. ኣገባብ ምትሕልላፍ\n• ኤችኣይቪ ብደም፣ ብፈሳሲ ዘርኢ፣ ብፈሳሲ ብልዕቲ፣ ብፈሳሲ መቐመጫን ብጸባ ኣደን ክመሓላለፍ ይኽእል። ብዘይ ውጽኢታዊ ምክልኻል ዝግበር ጾታዊ ርክብ፣ መርፍእ ምክፋል፣ ዘይተመርመረ ደም፣ ወይ ካብ ወላዲ ናብ ቆልዓ ኣብ ግዜ ጥንሲ፣ ሕርሲ ወይ ምጥባው ክመሓላለፍ ይኽእል።\n• ብምሕቋፍ፣ ብምስላም፣ ምግቢ ወይ ሽቓቕ ብምክፋል፣ ወይ ብትንኝ ኣይመሓላለፍን።\n\n3. ምልክታትን ምርመራን\n• ረስኒ፣ ድኻም ወይ ቃንዛ ጎሮሮ ክህሉ ይኽእል፤ ብዙሓት ሰባት ንነዊሕ ግዜ ምልክት የብሎምን። ምልክታት ኤችኣይቪ ኣየረጋግጹን፤ ምርመራ ጥራይ የረጋግጽ።\n\n4. ምክልኻል\n• ኮንዶም ተጠቐም፣ መርፍእ ኣይትካፈል፣ ደም ከምዝተመርመረ ኣረጋግጽ፣ ከምኡውን ቅድሚ ምግላጽ ዝወሃብ መከላኸሊ መድሃኒት ብዛዕባ ምስ በዓል ሞያ ተዛረብ። ምግላጽ እንተጋጢሙ፣ ድሕሪ ምግላጽ ዝወሃብ መከላኸሊ ሕክምና ንምርካብ ብቕልጡፍን ኣብ ውሽጢ 72 ሰዓትን ናብ ትካል ጥዕና ኪድ።\n\n5. ሕክምናን ቀጻሊ ስጉምትን\n• መድሃኒት ቁጽጽር ቫይረስ ብመምርሒ ሓኪም መዓልታዊ ውሰድ፣ ኣይተቋርጽ፣ ናይ ክትትል ምርመራ ኣካይድ። ብተደጋጋሚ ምርመራ መጠን ቫይረስ ዘይርአ ኮይኑ እንተጸኒሑ፣ ብጾታዊ ርክብ ኣይመሓላለፍን። ንምርመራ፣ ሕክምና ወይ ሓገዝ ናብ ትካል ጥዕና ኪድ፤ ምስጢርን ክብርን ተሓከምቲ ሓሉ።",
      },
      "Afaan Oromoo": {
        "category": "Barnoota HIV fi AIDS",
        "name": "HIV fi AIDS",
        "photoCaption": "Barnoota fi deeggarsa HIV fi AIDS",
        "guide": "1. HIV fi AIDS jechuun maal?\n• HIV vaayirasii sirna ittisa qaamaa miidhu dha. AIDS sadarkaa dhukkubichaa cimaa HIV yaalamuu dhabee yeroo dheeraa turetti uumamu dha; lamaan isaanii tokko miti. Qorichi HIV to'ata, garuu ammaaf qorichi guutumaan guutuutti balleessu hin jiru.\n\n2. Karaa ittiin daddarbu\n• HIV dhiiga, sanyii dhiiraa, dhangala'aa qaama saalaa dubartii, dhangala'aa qaama saalaa duubaa fi aannaan harmaatiin daddarbuu danda'a. Saalqunnamtii ittisa gahaa hin qabne, lilmoo qooddachuu, dhiiga hin qoramne fudhachuu, akkasumas haadha irraa gara daa'imaatti yeroo ulfaa, da'umsaa ykn hoosisuu daddarbuu danda'a.\n• Wal-hammatanii, harka walqabanii, nyaata ykn mana fincaanii qooddachuun yookaan bookee busaan hin daddarbu.\n\n3. Mallattoolee fi qorannoo\n• Ho'inni qaamaa, dadhabbii ykn dhukkubbiin qoonqoo uumamuu danda'a; namoonni baay'een waggootaaf mallattoo hin qabaatan. Mallattoon qofti HIV hin mirkaneessu; qorannoon qofa mirkaneessa.\n\n4. Ittisa\n• Koondomii fayyadami, lilmoo hin qoodin, dhiigni qoramuu isaa mirkaneessi, qoricha ittisa duraa (PrEP) ilaalchisee ogeessa fayyaa gaafadhu. Saaxilamni uumame yoo ta'e, qoricha ittisa saaxilamummaa booda (PEP) argachuuf hatattamaan, sa'aatii 72 keessatti gara dhaabbata fayyaa deemi.\n\n5. Yaala fi tarkaanfii itti aanu\n• Qoricha HIV to'atu akka ogeessi ajajetti guyyaa guyyaan fudhadhu, hin dhaabin, qorannoo hordoffii taasisi. Qorannoon irra deddeebi'amee yoo baay'inni vaayirasii hin mul'anne mirkaneesse, HIV saalqunnamtiidhaan hin darbu. Qorannoo, yaala ykn gargaarsa saaxilamummaa booda argachuuf gara dhaabbata fayyaa deemi; iccitii namoota dhukkubsatanii eegi.",
      },
      "Afar": {
        "category": "HIV Kee AIDSih Baritto",
        "name": "HIV Kee AIDS",
        "photoCaption": "HIV Kee AIDSih baritto kee qokol",
        "guide": "1. HIV Kee AIDS Maali?\n• HIV cawwi kinni, gersi kee cawwi kee meqe gersi geysi. AIDS HIV dawa ma geyin waqdi umaane xiqso yan gersi kinni; wohin seecaan hinnay. Dawa HIV gersi xiqso gersi madaali, laakin dawa hinnay.\n\n2. Geytimta Karaa\n• HIV dhiig, gersi cawwi, gersi leemah cawwi, kee annah uwwayti fanah geyta. Koondomi hinne gersi gexot, ma'adaali gersi qoodim, madaali hinne dhiig kee annah fanah uwwayti gersi geyta.\n• Qokol, gersi, qunxo qoodim kee cawwi gersi hin geyta.\n\n3. Malaalah Kee Madaali\n• Xoxxoh, gersi kee cawwi xiqso malaal yakkal, laakin gersi qansar fanah malaalah hinnay. Malaalah kaxxa kee HIV hin geyta; madaali qofa geyta.\n\n4. Waariso\n• Koondomi meqe waqdi, ma'adaali qoodim, dhiig meqe madaali, kee daktari kee HIV waaris dawa fanah warsiy. Gersi gexot gersi geyte way, 72 saaqat addat cawwi buxa gex kee PEP dawa gey.\n\n5. Dawa Kee Gexsi\n• HIV dawa daktari amrih waqdi kulli ayro uqbi, dawa hin taqri, madaali kee daktari qokol gey. Dawa waqdi kee madaali kee HIV gersi qansar hin geyta; gersi leemah gexot HIV ma geyta. Madaali, dawa kee cawwi fanah daktari buxa gex; cawwi kaxxa kee gersi taqab gey.",
      },
      "Somali": {
        "category": "Waxbarashada HIV iyo AIDS",
        "name": "HIV iyo AIDS",
        "photoCaption": "Wacyigelinta iyo taageerada HIV iyo AIDS",
        "guide": "1. Waa maxay HIV iyo AIDS?\n• HIV waa fayras weerara hab-dhiska difaaca jirka. AIDS waa heerka ugu dambeeya ee HIV aan la daawayn; isku mid ma aha. Daawadu way xakamayn kartaa HIV, balse hadda ma jiro dawo gebi ahaanba baabi'isa.\n\n2. Sida uu u Gudbo\n• HIV wuxuu ku gudbi karaa dhiigga, shahwada, dheecaanka siilka, dheecaanka malawadka iyo caanaha naaska. Wuxuu ku gudbi karaa galmo aan si wax ku ool ah looga hortagin, irbado la wadaago, dhiig aan la baarin, iyo hooyada oo u gudbisa ilmaha xilliga uurka, dhalmada ama naasnuujinta.\n• Kuma gudbo salaanta, isku duubista, wadaagista cuntada ama musqusha, ama qaniinyada kaneecada.\n\n3. Calaamadaha iyo Baaritaanka\n• Qandho, daal ama cune-xanuun ayaa dhici kara, laakiin dad badan calaamado ma yeeshaan muddo dheer. Calaamado keliya laguma xaqiijin karo HIV; baaritaan ayaa xaqiijiya.\n\n4. Ka-hortagga\n• Isticmaal kondhom, ha wadaagin irbado, hubi in dhiigga la baaray, oo kala hadal xirfadle caafimaad daawada ka-hortagga ka hor soo-gaadhista (PrEP). Haddii aad u malaynayso inaad la kulantay fayraska, si degdeg ah u raadi daawada ka-hortagga ka dib soo-gaadhista (PEP), ugu dambayn 72 saacadood gudahood.\n\n5. Daaweynta iyo Tallaabada Xigta\n• Daawada HIV u qaado maalin kasta sida laguu qoray, hana joojin adigoon la tashan xirfadle caafimaad; tag baaritaannada dabagalka. Marka baaritaanno joogto ahi xaqiijiyaan in heerka fayrasku aanu muuqan, HIV galmo kuma gudbo. U tag xarun caafimaad si laguu baaro, laguugu daweeyo ama laguu caawiyo ka dib soo-gaadhis; ilaali asturnaanta bukaanka.",
      },
    },
  },
  {
    "category": "ተላላፊ ኢንፌክሽን እና ትኩሳት",
    "name": "ትኩሳት እና ኢንፌክሽን",
    "mode": "single",
    "photo": "assets/fever & Infection.png",
    "photoCaption": "ትኩሳት እና ኢንፌክሽን ምልክቶችና ጥንቃቄ",
    "guide": "1. መግቢያና ምንነት\n• ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።\n\n4. መከላከያ\n• እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
    "translations": {
      "አማርኛ": {
        "name": "ትኩሳት እና ኢንፌክሽን (Fever & Infection)",
        "guide": "1. መግቢያና ምንነት\n• ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።\n\n4. መከላከያ\n• እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
      },
      "English": {
        "name": "Fever & Infection",
        "guide": "1. Introduction & Overview — Fever & Infection\n• Fever is a rise in body temperature above normal, commonly indicating that the body is fighting a viral, bacterial, or other infection.\n\n2. Transmission & Causes\n• Respiratory infections, malaria, food/waterborne gastrointestinal infections, urinary infections, and wound infections are common causes.\n\n3. Symptoms & Complications\n• Higher temperature, chills or shivering, headache, body aches, fatigue, and sweating occur; untreated severe infection can cause dehydration or serious illness.\n\n4. Prevention\n• Wash hands with soap and water, drink clean water, cook food thoroughly, use malaria protection where needed, and stay vaccinated.\n\n5. What to Do After Exposure / Diagnosis\n• Stay hydrated and rest; seek urgent hospital care for very high or persistent fever, severe headache, stiff neck, vomiting, or breathing trouble.",
      },
      "ትግርኛ": {
        "name": "ረስንን ረኽስን",
        "guide": "1. መእተዊን ትርጉምን — ረስንን ረኽስን\n• ረስኒ ሙቐት ሰብነት ካብ ልሙድ ክብር ምብዛሕ ኮይኑ፡ መብዛሕትኡ ግዜ ሰብነት ምስ ረኽሲ ይቃለስ ከምዘሎ የርኢ።\n\n2. መንገዲ ምትሕልላፍን ምኽንያታትን\n• ረኽሲ ምስትንፋስ፡ ዓሶ፡ ብዝተበከለ ማይ ወይ መግቢ ዝመጽእ ረኽሲ ከብዲ፡ ረኽሲ ሽንትን ቍስልን ምኽንያት ክኾኑ ይኽእሉ።\n\n3. ምልክታትን ሳዕቤናትን\n• ምውሳኽ ሙቐት፡ ምንቅጥቃጥ/ቁሪ ምስማዕ፡ ሕማም ርእሲ፡ ሕማም ሰብነት፡ ድኻምን ረሃጽን ይርአ።\n\n4. ምክልኻል\n• ኢድ ብሳሙናን ማይን ምሕጻብ፡ ጽሩይ ማይ ምስታይ፡ ምግቢ ብግቡእ ምብሳል፡ መከላኸሊ ዓሶ ምጥቃምን ክታበት ምውሳድን።\n\n5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?\n• እኹል ፈሳስ ምስታይን ምዕራፍን፤ ልዑል ወይ ነዊሕ ዝጸንሐ ረስኒ፡ ጽኑዕ ሕማም ርእሲ ወይ ሕጽረት ትንፋስ እንተሃልዩ ቀልጢፍካ ናብ ሆስፒታል ምኻድ።",
      },
      "Afaan Oromoo": {
        "name": "Ho'ina Qaamaa fi Infekshinii",
        "guide": "1. Seensa fi Maalummaa — Ho'ina Qaamaa fi Infekshinii\n• Ho'inni qaamaa (Fever) ol ka'uu hoo'a qaamaa yoo ta'u, yeroo baay'ee qaamni infekshinii vaayirasii ykn baakteeriyaa wajjin wal'aansoo qabaachuu agarsiisa.\n\n2. Karaa Daddarbaa fi Sababoota\n• Infekshinii hargansuu, busaa, nyaataa fi bishaan faalame irraa dhufu, infekshinii fincaanii fi madaa sababoota ta'uu danda'u.\n\n3. Mallattoolee fi Rakkoolee\n• Hoo'a qaamaa dabaluu, hollachuu/qorra itti dhaga'amuu, bowwoo mataa, dhukkubbii qaamaa, dadhabbii fi dafqa mul'ata.\n\n4. Ittisa\n• Harka saamunaa fi bishaaniin dhiqachuu, bishaan qulqulluu dhuguu, nyaata sirriitti bilcheessuu, ittisa busaa fayyadamuu fi talaallii fudhachuu.\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• Dhangala'aa gahaa dhuguu fi boqochuu; ho'ina qaamaa baay'ee guddaa ykn yeroo dheeraa ture, bowwoo mataa cimaa ykn hargansuu ciccituu yoo mudate dafanii gara hospitaalaa deemu.",
      },
      "Afar": {
        "name": "Ni'o Kee Cawwi",
        "category": "Ni'o Kee Cawwi",
        "guide": "1. Ayroorih Xaylo\n• Ni'o laqoh kulus gersi leemah yakkal way kinni, gersi gexot laqoh fayrus, bakteeriya annah gersi cawwi luk gersi gexot yeyye.\n\n2. Geytimta Kee Sababoota\n• Nefisih cawwi, guba, wasak le lee annah qunxo gersi gexot yakkal qunxo cawwi, fincaan kee mada cawwi sababa yakkal.\n\n3. Malaalah Kee Umaane\n• Kulus uqbi, gersi annah gersi, matah xiqso, laqoh xiqso, daggaawuh kee gersi yable. Dawa hinne way lee gersi annah kaxxa cawwi yakkal.\n\n4. Waariso\n• Gaba saabuun kee lee luk taqdi gey, saytun lee uqbi, qunxo meqe leemah gey, guba gersi xoros kee taqbi waqdi gey.\n\n5. Kulli Geytimte Way Maay Abna?\n• Meqe lee kee sissik uqbi kee sissik gey. Kaxxa annah gersi gexot ni'o, kaxxa matah xiqso, qunqa caddo, qara annah nefis xiqso yable way saqal hospitaal gex.",
        "photoCaption": "Ni'o Kee Cawwi Waariso",
      },
      "Somali": {
        "name": "Qandho iyo Caabuq",
        "guide": "1. Hordhac iyo Macnaha — Qandho iyo Caabuq\n• Qandhoowgu waa kororka heerkulka jirka oo ka sarreeya inta caadiga ah, badanaana waxay muujisaa in jirku la tacaalayo caabuq.\n\n2. Sida uu u Gudbo iyo Sababaha\n• Caabuqa neefsashada, duumada, caabuqa caloosha ee ka dhasha biyo ama cunto wasakhaysan, caabuqa kaadida iyo nabarada ayaa keeni kara.\n\n3. Calaamadaha iyo Dhibaatooyinka\n• Heerkulka oo kaca, gariir/dhaxan, madax-xanuun, xanuun jirka ah, daal iyo dhidid ayaa dhaca.\n\n4. Ka-hortagga\n• Gacmaha ku dhaq saabuun iyo biyo, cab biyo nadiif ah, si fiican u kari cuntada, isticmaal ka-hortagga duumada oo qaado tallaalka.\n\n5. Maxaa la Sameeyaa Marka la Qaado?\n• Cab dareere ku filan oo naso; raadi daryeel isbitaal oo degdeg ah haddii qandho aad u sarreysa ama joogto ah, madax-xanuun daran ama neefsasho la'aan timaado.",
      },
      "Sidaamu": {
        "name": "Fever & Infection",
        "guide": "1. Egoo nna Horo\n• ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።\n\n2. Sai Danna nna Korkaata\n• የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Malaatanna Qarra\n• የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።\n\n4. Agaroosha\n• እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።\n\n5. Amadamme Horo Ma Assa Hasiranno?\n• በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
      },
      "Afoo Wolaytta": {
        "name": "Fever & Infection",
        "guide": "1. Geeshshaanne Birshsha\n• ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Malaatatanne Metota\n• የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።\n\n4. Naagiyoogaa\n• እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
      },
      "ጉራጊኛ": {
        "name": "Fever & Infection",
        "guide": "1. መግቢያና ትርጉም\n• ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።\n\n4. መከላከያ\n• እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
      },
      "Hadiyya": {
        "name": "Fever & Infection",
        "guide": "1. Xaafammi nna Hooro\n• ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።\n\n2. Higgi nna Korkaata\n• የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Malaatta nna Qarra\n• የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።\n\n4. Agariishsha\n• እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
      },
      "Gaammotho": {
        "name": "Fever & Infection",
        "guide": "1. Dohuwaanne Birshsha\n• ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Malaatatanne Metota\n• የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።\n\n4. Naagiyoogaa\n• እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
      },
      "Kambaatissata": {
        "name": "Fever & Infection",
        "guide": "1. Xaafammi nna Hooro\n• ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።\n\n2. Higgi nna Korkaata\n• የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Malaatta nna Qarra\n• የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።\n\n4. Agariishsha\n• እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
      },
      "Gede'uffa": {
        "name": "Fever & Infection",
        "guide": "1. Seensa nna Maalummaa\n• ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።\n\n2. Karaa Daddarbaa nna Sababoota\n• የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Mallattoolee nna Rakkoolee\n• የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።\n\n4. Ittisa\n• እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
      },
      "ስልጥኛ": {
        "name": "Fever & Infection",
        "guide": "1. መግቢያና ትርጉም\n• ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።\n\n4. መከላከያ\n• እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
      },
      "Kafi Noono": {
        "name": "Fever & Infection",
        "guide": "1. Macciishsha nna Birshsha\n• ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።\n\n2. Haa'o Ogiyaa nna Gaasota\n• የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Malaataa nna Metota\n• የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።\n\n4. Naagiishsha\n• እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።\n\n5. Oyqettihon Guuye Aysso Oottiyo Besse?\n• በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
      },
      "Dha-Anywaa": {
        "name": "Fever & Infection",
        "guide": "1. Kwinyo kede Tiye\n• ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።\n\n2. Yo Ma Cwalo kede Kelo\n• የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Nyutho kede Peco\n• የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።\n\n4. Gwoko\n• እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።\n\n5. Ka Omak Ngo Ma Timo?\n• በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
      },
      "Thok Naath": {
        "name": "Fever & Infection",
        "guide": "1. Cok Teke kede Tië̈t\n• ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።\n\n2. Dhɔ̈l Buɔ̃ɔ̃th kede Gɔ̃̃r\n• የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።\n\n3. Nyuthni kede Jië̃̃n\n• የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።\n\n4. Gwɔ̃̃k\n• እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።\n\n5. Në̃më̃ Cä Mǟk Ngɔ̃̃ Bä Tim?\n• በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
      },
      "በርታኛ": {
        "name": "Fever & Infection",
        "guide": "1. መግቢያና ትርጉም\n• ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።\n\n4. መከላከያ\n• እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
      },
      "ጉሙዝኛ": {
        "name": "Fever & Infection",
        "guide": "1. መግቢያና ትርጉም\n• ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።\n\n4. መከላከያ\n• እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
      },
      "ሀረሪኛ": {
        "name": "Fever & Infection",
        "guide": "1. መግቢያና ትርጉም\n• ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።\n\n4. መከላከያ\n• እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
      },
    },
  },
  {
    "category": "ሥር የሰደድ የደም ሥር በሽታ",
    "name": "የደም ግፊት",
    "mode": "single",
    "photo": "assets/Hypertension.png",
    "photoCaption": "ከፍተኛ የደም ግፊት እና መከላከያ",
    "guide": "1. መግቢያና ምንነት\n• የደም ግፊት  ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።\n\n3. ምልክቶችና ችግሮች\n• ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።\n\n4. መከላከያ\n• ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
    "translations": {
      "አማርኛ": {
        "name": "የደም ግፊት (Hypertension)",
        "guide": "1. መግቢያና ምንነት\n• የደም ግፊት (Hypertension) ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።\n\n3. ምልክቶችና ችግሮች\n• ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።\n\n4. መከላከያ\n• ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
      },
      "English": {
        "name": "Hypertension",
        "guide": "1. Introduction & Overview — Hypertension\n• Hypertension is a chronic condition in which blood pressure in the arteries remains elevated over time; regular checks are essential.\n\n2. Transmission & Causes\n• High salt intake, physical inactivity, excess weight, stress, smoking, alcohol, age, and family history contribute to high blood pressure.\n\n3. Symptoms & Complications\n• Often symptomless early on; very high pressure may cause headache, dizziness, blurred vision, or chest discomfort, and untreated it raises risks of stroke, heart attack, and kidney damage.\n\n4. Prevention\n• Reduce salt and processed foods, eat more vegetables and fruits, stay active, avoid smoking and excess alcohol, and check blood pressure regularly.\n\n5. What to Do After Exposure / Diagnosis\n• Take prescribed blood pressure medications daily without stopping on your own, and seek emergency care for severe headache, chest pain, or weakness.",
      },
      "ትግርኛ": {
        "name": "ልዑል ጸቕጢ ደም",
        "guide": "1. መእተዊን ትርጉምን — ልዑል ጸቕጢ ደም\n• ልዑል ጸቕጢ ደም ንነዊሕ እዋን ጸቕጢ ደም ኣብ መትረብ ደም ልዕል ኢሉ ዝጸንሓሉ ስር ዝሰደደ ኩነታት እዩ።\n\n2. መንገዲ ምትሕልላፍን ምኽንያታትን\n• ብዝሒ ጨው፡ ሕጽረት ምንቅስቓስ ኣካላት፡ ዝያዳ ክብደት፡ ጭንቀት፡ ሽጋራን ኣልኮልን ተጽዕኖ ኣለዎም።\n\n3. ምልክታትን ሳዕቤናትን\n• መብዛሕትኡ ግዜ ምልክት ከይሃበ ይጸንሕ፤ ልዑል ምስ ዝኸውን ሕማም ርእሲ፡ ምዙርባዕ፡ ምድብታብ ራእይ ወይ ቃንዛ ሕቑፊ ክርአ ይኽእል።\n\n4. ምክልኻል\n• ጨው ምንካይ፡ ኣሕምልትን ፍረታትን ምብዛሕ፡ ምንቅስቓስ ኣካላት ምግባር፡ ሽጋራን ኣልኮልን ምውጋድን ጸቕጢ ደም ምዕቃንን።\n\n5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?\n• ብሓኪም ዝተኣዘዙ መድሃኒታት ኣብ ኩሉ መዓልቲ ብግቡእ ምውሳድ፤ ጽኑዕ ሕማም ርእሲ ወይ ቃንዛ ሕቑፊ እንተሃልዩ ህጹጽ ሓገዝ ምርካብ።",
      },
      "Afaan Oromoo": {
        "name": "Dhiibbaa Dhiigaa Ol'aanaa",
        "guide": "1. Seensa fi Maalummaa — Dhiibbaa Dhiigaa Ol'aanaa\n• Dhiibbaan dhiigaa ol'aanaa yeroo dheeraaf dhiibbaan dhiigaa ujummoo dhiigaa keessaa ol ka'ee turu dha; yeroo hundaa safaruun barbaachisaa dha.\n\n2. Karaa Daddarbaa fi Sababoota\n• Soogidda baay'isuu, sochii qaamaa dhabuu, ulfaatina dabaluu, dhiphina, sigaaraa fi alkoolii dhiibbaa dhiigaa ni dabalu.\n\n3. Mallattoolee fi Rakkoolee\n• Yeroo baay'ee mallattoo malee turuu danda'a; yoo baay'ee ol ka'e bowwoo mataa, gaggabdoo, ija jaamuu ykn dhukkubbii qomaa fiduu danda'a.\n\n4. Ittisa\n• Soogidda hir'isuu, kuduraa fi muduraa baay'isuu, sochii qaamaa gochuu, sigaaraa fi alkoolii dhiisuu fi dhiibbaa dhiigaa safaruu.\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• Qoricha dhiibbaa dhiigaa ogeessaan ajajame guyyaa guyyaan fudhachuu; bowwoo mataa cimaa ykn dhukkubbii qomaa yoo mudate gargaarsa hatattamaa barbaaduu.",
      },
      "Afar": {
        "name": "Xoxxoh Dhiibba",
        "category": "Wakti Gexot Xoxxoh Dhiibba",
        "guide": "1. Ayroorih Xaylo\n• Kaxxa xoxxoh dhiibba xoxxoh gexot geytima dhiibba gersi gexot yakkal biyak kinni, waqdi le madaali kaxxa meqe le.\n\n2. Geytimta Kee Sababoota\n• Kaxxa caddo xoros, laqoh gersi xiqso, gersi uqbi, xiqso, sigaara kee alkooli gersi umri kee buqreh gersi gexot yakkal.\n\n3. Malaalah Kee Umaane\n• Gersi gexot yable way gersi gexot yakkal; dhiibba kaxxa way matah xiqso, gersi, inti gersi annah sanduqih xiqso yable. Dawa hinne way istirook, sadi gersi kee kale' gersi yakkal.\n\n4. Waariso\n• Caddo kee caddo/gersi qunxo xiqsoys, kudura kee mudura uqbi, laqoh gersi gey, sigaara kee alkooli gersi kee xoxxoh dhiibba madaali.\n\n5. Kulli Geytimte Way Maay Abna?\n• Daktari meqe xoxxoh dhiibba dawa ayro le meqe leemah uqbi (daktari hinne way hin geysin). Kaxxa matah xiqso, sanduqih xiqso annah laqoh xiqso yable way saqal gersi gey.",
        "photoCaption": "Xoxxoh Dhiibba Kee Waariso",
      },
      "Somali": {
        "name": "Dhiig-kar",
        "guide": "1. Hordhac iyo Macnaha — Dhiig-kar\n• Dhiig-karku waa xaalad daba-dheeraataa ah oo cadaadiska dhiigga ee xididada dhiigga uu kor u kaco muddo dheer; baaritaan joogto ah ayaa muhiim ah.\n\n2. Sida uu u Gudbo iyo Sababaha\n• Cusbada oo la badiyo, jimicsi la'aan, miisaan siyaado ah, walaac, sigaarka iyo khamriga ayaa sababa dhiig-karka.\n\n3. Calaamadaha iyo Dhibaatooyinka\n• Badanaa calaamado ma muujiyo bilowga; haddii uu aad u kaco waxaa iman kara madax-xanuun, wareer, aragga oo xumaada ama xanuun laabta ah.\n\n4. Ka-hortagga\n• Yaree cusbo iyo cuntooyinka warshadaysan, cun khudrad iyo miro badan, samee jimicsi, ka fogow sigaarka iyo khamriga oo cabbir cadaadiska dhiigga.\n\n5. Maxaa la Sameeyaa Marka la Qaado?\n• Qaado dawooyinka dhiig-karka maalin walba sida uu dhakhtarku qoray; raadi gargaar degdeg ah haddii madax-xanuun daran ama xanuun laabta ah ku qabto.",
      },
      "Sidaamu": {
        "name": "Hypertension",
        "guide": "1. Egoo nna Horo\n• የደም ግፊት (Hypertension) ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።\n\n2. Sai Danna nna Korkaata\n• ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።\n\n3. Malaatanna Qarra\n• ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።\n\n4. Agaroosha\n• ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።\n\n5. Amadamme Horo Ma Assa Hasiranno?\n• በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
      },
      "Afoo Wolaytta": {
        "name": "Hypertension",
        "guide": "1. Geeshshaanne Birshsha\n• የደም ግፊት (Hypertension) ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።\n\n2. Aadhdho Ogiyaanne Gaasota\n• ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።\n\n3. Malaatatanne Metota\n• ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።\n\n4. Naagiyoogaa\n• ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
      },
      "ጉራጊኛ": {
        "name": "Hypertension",
        "guide": "1. መግቢያና ትርጉም\n• የደም ግፊት (Hypertension) ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።\n\n3. ምልክቶችና ችግሮች\n• ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።\n\n4. መከላከያ\n• ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
      },
      "Hadiyya": {
        "name": "Hypertension",
        "guide": "1. Xaafammi nna Hooro\n• የደም ግፊት (Hypertension) ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።\n\n2. Higgi nna Korkaata\n• ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።\n\n3. Malaatta nna Qarra\n• ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።\n\n4. Agariishsha\n• ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
      },
      "Gaammotho": {
        "name": "Hypertension",
        "guide": "1. Dohuwaanne Birshsha\n• የደም ግፊት (Hypertension) ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።\n\n2. Aadhdho Ogiyaanne Gaasota\n• ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።\n\n3. Malaatatanne Metota\n• ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።\n\n4. Naagiyoogaa\n• ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
      },
      "Kambaatissata": {
        "name": "Hypertension",
        "guide": "1. Xaafammi nna Hooro\n• የደም ግፊት (Hypertension) ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።\n\n2. Higgi nna Korkaata\n• ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።\n\n3. Malaatta nna Qarra\n• ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።\n\n4. Agariishsha\n• ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
      },
      "Gede'uffa": {
        "name": "Hypertension",
        "guide": "1. Seensa nna Maalummaa\n• የደም ግፊት (Hypertension) ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።\n\n2. Karaa Daddarbaa nna Sababoota\n• ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።\n\n3. Mallattoolee nna Rakkoolee\n• ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።\n\n4. Ittisa\n• ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
      },
      "ስልጥኛ": {
        "name": "Hypertension",
        "guide": "1. መግቢያና ትርጉም\n• የደም ግፊት (Hypertension) ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።\n\n3. ምልክቶችና ችግሮች\n• ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።\n\n4. መከላከያ\n• ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
      },
      "Kafi Noono": {
        "name": "Hypertension",
        "guide": "1. Macciishsha nna Birshsha\n• የደም ግፊት (Hypertension) ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።\n\n2. Haa'o Ogiyaa nna Gaasota\n• ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።\n\n3. Malaataa nna Metota\n• ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።\n\n4. Naagiishsha\n• ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።\n\n5. Oyqettihon Guuye Aysso Oottiyo Besse?\n• በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
      },
      "Dha-Anywaa": {
        "name": "Hypertension",
        "guide": "1. Kwinyo kede Tiye\n• የደም ግፊት (Hypertension) ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።\n\n2. Yo Ma Cwalo kede Kelo\n• ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።\n\n3. Nyutho kede Peco\n• ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።\n\n4. Gwoko\n• ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።\n\n5. Ka Omak Ngo Ma Timo?\n• በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
      },
      "Thok Naath": {
        "name": "Hypertension",
        "guide": "1. Cok Teke kede Tië̈t\n• የደም ግፊት (Hypertension) ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።\n\n2. Dhɔ̈l Buɔ̃ɔ̃th kede Gɔ̃̃r\n• ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።\n\n3. Nyuthni kede Jië̃̃n\n• ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።\n\n4. Gwɔ̃̃k\n• ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።\n\n5. Në̃më̃ Cä Mǟk Ngɔ̃̃ Bä Tim?\n• በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
      },
      "በርታኛ": {
        "name": "Hypertension",
        "guide": "1. መግቢያና ትርጉም\n• የደም ግፊት (Hypertension) ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።\n\n3. ምልክቶችና ችግሮች\n• ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።\n\n4. መከላከያ\n• ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
      },
      "ጉሙዝኛ": {
        "name": "Hypertension",
        "guide": "1. መግቢያና ትርጉም\n• የደም ግፊት (Hypertension) ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።\n\n3. ምልክቶችና ችግሮች\n• ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።\n\n4. መከላከያ\n• ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
      },
      "ሀረሪኛ": {
        "name": "Hypertension",
        "guide": "1. መግቢያና ትርጉም\n• የደም ግፊት (Hypertension) ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።\n\n3. ምልክቶችና ችግሮች\n• ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።\n\n4. መከላከያ\n• ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
      },
    },
  },
  {
    "category": "ሥር የሰደድ የሜታቦሊዝም በሽታ",
    "name": "የስኳር በሽታ",
    "mode": "single",
    "photo": "assets/diabetes.png",
    "photoCaption": "የስኳር በሽታ ምልክቶችና ቁጥጥር",
    "guide": "1. መግቢያና ምንነት\n• የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለዓይነት 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በዓይነት 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።\n\n3. ምልክቶችና ችግሮች\n• የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።\n\n4. መከላከያ\n• ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
    "translations": {
      "አማርኛ": {
        "name": "የስኳር በሽታ (Diabetes Mellitus)",
        "guide": "1. መግቢያና ምንነት\n• የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በType 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።\n\n3. ምልክቶችና ችግሮች\n• የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።\n\n4. መከላከያ\n• ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
      },
      "English": {
        "name": "Diabetes Mellitus",
        "guide": "1. Introduction & Overview — Diabetes Mellitus\n• Diabetes mellitus is a chronic condition in which blood sugar stays high because the body does not make enough insulin or use it effectively.\n\n2. Transmission & Causes\n• Family history, excess weight, physical inactivity, and diet patterns raise Type 2 diabetes risk; it can also occur in Type 1 or during pregnancy.\n\n3. Symptoms & Complications\n• Increased thirst, frequent urination, increased hunger or weight loss, fatigue, blurred vision, and slow-healing sores may occur; uncontrolled diabetes can harm eyes, kidneys, nerves, and heart.\n\n4. Prevention\n• Maintain a healthy weight, stay physically active, limit sugary and refined foods, eat balanced meals, and check blood sugar when advised.\n\n5. What to Do After Exposure / Diagnosis\n• Take prescribed medicines or insulin as directed, monitor blood sugar, care for your feet daily, and seek prompt help for severe highs or lows.",
      },
      "ትግርኛ": {
        "name": "ሕማም ሽኮር",
        "guide": "1. መእተዊን ትርጉምን — ሕማም ሽኮር\n• ሕማም ሽኮር ሰብነት እኹል ኢንሱሊን ስለዘይፈጥር ወይ ብግቡእ ስለዘይጥቀም ጸቕጢ ሽኮር ኣብ ደም ልዕል ኢሉ ዝጸንሓሉ ሕማም እዩ።\n\n2. መንገዲ ምትሕልላፍን ምኽንያታትን\n• ታሪኽ ስድራቤት፡ ዝያዳ ክብደት፡ ሕጽረት ምንቅስቓስን ልምዲ ኣመጋግባን ተጋላጽነት ይውስኹ።\n\n3. ምልክታትን ሳዕቤናትን\n• ጽምኢ ማይ ምብዛሕ፡ ቀጻሊ ሽንቲ፡ ጥምየት ወይ ምንካይ ክብደት፡ ድኻምን ቍስሊ ቀልጢፉ ዘይምሕዋይን ይርአ።\n\n4. ምክልኻል\n• ጥዑይ ክብደት ምሕላው፡ ምንቅስቓስ ኣካላት ምግባር፡ ሽኮር ምንካይን ጸቕጢ ሽኮር ምምርማርን።\n\n5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?\n• ዝተኣዘዙ መድሃኒታት ወይ ኢንሱሊን ብትእዛዝ ሓኪም ምውሳድ፡ ጽምቚ እግሪ ምሕላው ሽኮር ኣብ ዝልወጥ ህጹጽ ሓገዝ ምርካብ።",
      },
      "Afaan Oromoo": {
        "name": "Dhukkuba Sukkaaraa",
        "guide": "1. Seensa fi Maalummaa — Dhukkuba Sukkaaraa\n• Dhukkubni sukkaaraa yeroo dheeraaf sukkaalli dhiigaa ol ka'ee turuu dha sababa qaamni insuuliinii gahaa hin oomishine ykn sirriitti hin fayyadamneef.\n\n2. Karaa Daddarbaa fi Sababoota\n• Seenaa maatii, ulfaatina dabaluu, sochii qaamaa dhabuu fi nyaata sukkaaraa baay'isuu carraa dhukkuba sukkaaraa ni dabalu.\n\n3. Mallattoolee fi Rakkoolee\n• Dheebuu bishaanii baay'achuu, yeroo baay'ee fincaa'uu, beela'uu ykn ulfaatinni hir'achuu, dadhabbii fi madaan dafee fayyuu dhabuu mul'ata.\n\n4. Ittisa\n• Ulfaatina madaalawaa eeggachuu, sochii qaamaa gochuu, sukkaara hir'isuu, nyaata madaalawaa nyaachuu fi sukkaara dhiigaa sakatta'uu.\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• Qoricha ykn insuuliinii ogeessaan ajajame fudhachuu, sukkaara to'achuu, miila eeggachuu fi yoo sukkaalli baay'ee ol ka'e ykn gadi bu'e dafanii yaalamuu.",
      },
      "Afar": {
        "name": "Sukkari Biyak",
        "category": "Wakti Gexot Sukkari Biyak",
        "guide": "1. Ayroorih Xaylo\n• Sukkari biyak laqoh meqe insuuliini hin geysin annah meqe leemah hin xorosin xoxxoh addat yan sukkari (glukoosi) uqbi gersi gexot yakkal biyak kinni.\n\n2. Geytimta Kee Sababoota\n• Buqreh gersi, gersi uqbi, laqoh gersi xiqso kee qunxo leemah Type 2 sukkari biyak gersi uqbi. Type 1 kee gersi gexot yakkal.\n\n3. Malaalah Kee Umaane\n• Lee gersi uqbi, gersi fincaan, kaxxa gersi annah gersi xiqso, daggaawuh, inti gersi kee mada gersi leemah hin geysin yable. Dawa hinne way inti, kale', narvi kee sadi gersi yakkal.\n\n4. Waariso\n• Meqe gersi dafey, waqdi le laqoh gersi gey, sukkari kee gersi qunxo xiqsoys, meqe qunxo uqbi kee xoxxoh sukkari madaali.\n\n5. Kulli Geytimte Way Maay Abna?\n• Meqe dawa annah insuuliini daktari gersi luk uqbi, xoxxoh sukkari madaali, luk saytun gey kee sukkari uqbi gersi gexot way saqal gersi gey.",
        "photoCaption": "Sukkari Biyak Kee Waariso",
      },
      "Somali": {
        "name": "Macaanka (Diabetes)",
        "guide": "1. Hordhac iyo Macnaha — Macaanka (Diabetes)\n• Macaanku (Diabetes) waa xaalad daba-dheeraataa ah oo sonkorta dhiiggu ay sarreeyso maadaama jirku uusan soo saarayn ama uusan si fiican uga faa'iidaysanayn insulinta.\n\n2. Sida uu u Gudbo iyo Sababaha\n• Taariikhda qoyska, miisaan siyaado ah, jimicsi la'aan iyo cuntooyinka sonkorta badan leh ayaa kordhiya khatarta macaanka.\n\n3. Calaamadaha iyo Dhibaatooyinka\n• Harraad badan, kaadin badan, gaajo ama miisaan dhicis, daal, aragga oo daciifa iyo boogaha oo aan si degdeg ah u bogsan ayaa lagu arkaa.\n\n4. Ka-hortagga\n• Ilaali miisaan caafimaad qaba, samee jimicsi, yaree sonkorta iyo cuntooyinka la safeeyay, cun cunto dheellitiran oo baar sonkorta dhiigga.\n\n5. Maxaa la Sameeyaa Marka la Qaado?\n• Qaado dawooyinka ama insulinta sida uu dhakhtarku faray, la soco sonkorta, daryeel cagahaaga oo raadi caawimaad degdeg ah marka sonkortu isbeddel weyn samayso.",
      },
      "Sidaamu": {
        "name": "Diabetes Mellitus",
        "guide": "1. Egoo nna Horo\n• የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።\n\n2. Sai Danna nna Korkaata\n• የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በType 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።\n\n3. Malaatanna Qarra\n• የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።\n\n4. Agaroosha\n• ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።\n\n5. Amadamme Horo Ma Assa Hasiranno?\n• የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
      },
      "Afoo Wolaytta": {
        "name": "Diabetes Mellitus",
        "guide": "1. Geeshshaanne Birshsha\n• የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።\n\n2. Aadhdho Ogiyaanne Gaasota\n• የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በType 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።\n\n3. Malaatatanne Metota\n• የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።\n\n4. Naagiyoogaa\n• ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
      },
      "ጉራጊኛ": {
        "name": "Diabetes Mellitus",
        "guide": "1. መግቢያና ትርጉም\n• የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በType 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።\n\n3. ምልክቶችና ችግሮች\n• የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።\n\n4. መከላከያ\n• ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
      },
      "Hadiyya": {
        "name": "Diabetes Mellitus",
        "guide": "1. Xaafammi nna Hooro\n• የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።\n\n2. Higgi nna Korkaata\n• የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በType 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።\n\n3. Malaatta nna Qarra\n• የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።\n\n4. Agariishsha\n• ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
      },
      "Gaammotho": {
        "name": "Diabetes Mellitus",
        "guide": "1. Dohuwaanne Birshsha\n• የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።\n\n2. Aadhdho Ogiyaanne Gaasota\n• የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በType 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።\n\n3. Malaatatanne Metota\n• የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።\n\n4. Naagiyoogaa\n• ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
      },
      "Kambaatissata": {
        "name": "Diabetes Mellitus",
        "guide": "1. Xaafammi nna Hooro\n• የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።\n\n2. Higgi nna Korkaata\n• የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በType 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።\n\n3. Malaatta nna Qarra\n• የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።\n\n4. Agariishsha\n• ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
      },
      "Gede'uffa": {
        "name": "Diabetes Mellitus",
        "guide": "1. Seensa nna Maalummaa\n• የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።\n\n2. Karaa Daddarbaa nna Sababoota\n• የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በType 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።\n\n3. Mallattoolee nna Rakkoolee\n• የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።\n\n4. Ittisa\n• ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
      },
      "ስልጥኛ": {
        "name": "Diabetes Mellitus",
        "guide": "1. መግቢያና ትርጉም\n• የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በType 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።\n\n3. ምልክቶችና ችግሮች\n• የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።\n\n4. መከላከያ\n• ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
      },
      "Kafi Noono": {
        "name": "Diabetes Mellitus",
        "guide": "1. Macciishsha nna Birshsha\n• የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።\n\n2. Haa'o Ogiyaa nna Gaasota\n• የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በType 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።\n\n3. Malaataa nna Metota\n• የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።\n\n4. Naagiishsha\n• ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።\n\n5. Oyqettihon Guuye Aysso Oottiyo Besse?\n• የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
      },
      "Dha-Anywaa": {
        "name": "Diabetes Mellitus",
        "guide": "1. Kwinyo kede Tiye\n• የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።\n\n2. Yo Ma Cwalo kede Kelo\n• የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በType 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።\n\n3. Nyutho kede Peco\n• የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።\n\n4. Gwoko\n• ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።\n\n5. Ka Omak Ngo Ma Timo?\n• የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
      },
      "Thok Naath": {
        "name": "Diabetes Mellitus",
        "guide": "1. Cok Teke kede Tië̈t\n• የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።\n\n2. Dhɔ̈l Buɔ̃ɔ̃th kede Gɔ̃̃r\n• የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በType 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።\n\n3. Nyuthni kede Jië̃̃n\n• የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።\n\n4. Gwɔ̃̃k\n• ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።\n\n5. Në̃më̃ Cä Mǟk Ngɔ̃̃ Bä Tim?\n• የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
      },
      "በርታኛ": {
        "name": "Diabetes Mellitus",
        "guide": "1. መግቢያና ትርጉም\n• የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በType 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።\n\n3. ምልክቶችና ችግሮች\n• የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።\n\n4. መከላከያ\n• ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
      },
      "ጉሙዝኛ": {
        "name": "Diabetes Mellitus",
        "guide": "1. መግቢያና ትርጉም\n• የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በType 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።\n\n3. ምልክቶችና ችግሮች\n• የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።\n\n4. መከላከያ\n• ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
      },
      "ሀረሪኛ": {
        "name": "Diabetes Mellitus",
        "guide": "1. መግቢያና ትርጉም\n• የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በType 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።\n\n3. ምልክቶችና ችግሮች\n• የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።\n\n4. መከላከያ\n• ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
      },
    },
  },
  {
    "category": "ድንገተኛ የነርቭና የጭንቅላት ሁኔታ",
    "name": "የጭንቅላት ደም መፍሰስ",
    "mode": "single",
    "photo": "assets/Brain Bleed.png",
    "photoCaption": "የጭንቅላት ደም መፍሰስ እና የድንገተኛ ምልክቶች",
    "guide": "1. መግቢያና ምንነት\n• የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።\n\n3. ምልክቶችና ችግሮች\n• ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።\n\n4. መከላከያ\n• የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
    "translations": {
      "አማርኛ": {
        "name": "የጭንቅላት ደም መፍሰስ (Brain Bleed / Hemorrhage)",
        "guide": "1. መግቢያና ምንነት\n• የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።\n\n3. ምልክቶችና ችግሮች\n• ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።\n\n4. መከላከያ\n• የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
      },
      "English": {
        "name": "Brain Bleed / Hemorrhage",
        "guide": "1. Introduction & Overview — Brain Bleed / Hemorrhage\n• A brain bleed (intracranial hemorrhage) is a medical emergency caused by a ruptured blood vessel bleeding into or around the brain, requiring immediate hospital care.\n\n2. Transmission & Causes\n• Uncontrolled high blood pressure is a major cause; head injury/falls, blood vessel weaknesses, and blood-thinning medications can also contribute.\n\n3. Symptoms & Complications\n• Sudden severe headache, vomiting, sudden weakness or numbness in face, arm, or leg, speech or vision changes, seizures, or loss of consciousness can occur.\n\n4. Prevention\n• Control blood pressure regularly, avoid smoking and heavy alcohol, wear seatbelts/helmets as appropriate, and prevent falls.\n\n5. What to Do After Exposure / Diagnosis\n• Go to an emergency hospital immediately, do not leave the person alone, and never force medicines, food, or fluids by mouth without medical instruction.",
      },
      "ትግርኛ": {
        "name": "ምፍሳስ ደም ኣብ ርእሲ",
        "guide": "1. መእተዊን ትርጉምን — ምፍሳስ ደም ኣብ ርእሲ\n• ምፍሳስ ደም ኣብ ርእሲ መትረብ ደም ኣብ ውሽጢ ርእሲ ብምፍንዳቑ ደም ናብ ሓንጎል ዝፈሰሉ ህጹጽ ኩነታት ጥዕና እዩ።\n\n2. መንገዲ ምትሕልላፍን ምኽንያታትን\n• ልዑል ጸቕጢ ደም፡ ሓደጋ/ውድቀት ኣብ ርእሲ፡ ድኽመት መትረብ ደምን መድሃኒታት ምቅጣን ደምን ምኽንያት ክኾኑ ይኽእሉ።\n\n3. ምልክታትን ሳዕቤናትን\n• ሃንደበታዊ ጽኑዕ ሕማም ርእሲ፡ ምትፋእ፡ ድኽመት ገጽ/ኢድ/እግሪ፡ ጸገም ዘረባ ወይ ራእይን ራእሲ ምስሓትን ይርአ።\n\n4. ምክልኻል\n• ጸቕጢ ደም ምቍጽጻር፡ ሽጋራን ኣልኮልን ምውጋድ፡ ቀበቶ ደሕንነት/ቆብ ምጥቃምን ሓደጋ ምውዳቕ ምክልኻልን።\n\n5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?\n• ጊዜ ከይጠፋእካ ቀልጢፍካ ናብ ሆስፒታል ምውሳድ፡ ንሕሙም በይኑ ዘይምሕዳግን መድሃኒት/ፈሳስ ብግዲ ዘይምሃብን።",
      },
      "Afaan Oromoo": {
        "name": "Dhiigni Sammuu Keessatti Dhangala'uu",
        "guide": "1. Seensa fi Maalummaa — Dhiigni Sammuu Keessatti Dhangala'uu\n• Dhiigni sammuu keessatti dhangala'uun balaa hatattamaa fayyaa yoo ta'u, dafanii gara hospitaalaa deemuun murteessaa dha.\n\n2. Karaa Daddarbaa fi Sababoota\n• Dhiibbaa dhiigaa to'achuu dhiisuu, miidhaa mataa/kufaatii, dadhabuu ujummoo dhiigaa fi qoricha dhiiga qal'isu sababoota ta'uu danda'u.\n\n3. Mallattoolee fi Rakkoolee\n• Bowwoo mataa cimaa tasa dhufu, ol-deebisuu, dadhabuu fuulaa/harkaa/miilaa, rakkoo dubbii ykn argaa fi of wallaaluu mul'ata.\n\n4. Ittisa\n• Dhiibbaa dhiigaa safaruu, sigaaraa fi alkoolii dhiisuu, wixinee nageenyaa/koofiyyaa fayyadamuu fi kufaatii ittisu.\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• Yeroo osoo hin fixin dafanii gara hospitaalaa geessuu, nama dhukkubsate kophaa hin dhiisuu fi dirqamaan qoricha/nyaata hin kennin.",
      },
      "Afar": {
        "name": "Matah Xoxxoh Gexot",
        "category": "Saqal Narvi Kee Matah Cawwi",
        "guide": "1. Ayroorih Xaylo\n• Matah addat xoxxoh gexot matah addat yan xoxxoh gexot gersi gexot xoxxoh sammu gersi gersi gexot kaxxa saqal biyak kinni, saqal hospitaal dawa gey.\n\n2. Geytimta Kee Sababoota\n• Madaali hinne way kaxxa xoxxoh dhiibba kaxxa sababa yakkal. Matah gersi/gersi, xoxxoh gersi xiqso kee xoxxoh gersi dawa gersi sababa yakkal.\n\n3. Malaalah Kee Umaane\n• Gersi gexot kee kaxxa matah xiqso, qara, gersi/gaba annah luk gersi gexot/xiqso, gersi annah inti gersi, gersi annah gersi gexot yable.\n\n4. Waariso\n• Xoxxoh dhiibba waqdi le madaali, sigaara kee kaxxa alkooli gersi, gersi/gersi xoros kee gersi gersi gey.\n\n5. Kulli Geytimte Way Maay Abna?\n• Waqti hin geysin saqal hospitaal gex; gersi gersi hin geysin. Daktari amri hinne way dawa annah qunxo/lee gersi luk hin culsin.",
        "photoCaption": "Matah Xoxxoh Gexot Saqal Waariso",
      },
      "Somali": {
        "name": "Dhiig-baxa Maskaxda",
        "guide": "1. Hordhac iyo Macnaha — Dhiig-baxa Maskaxda\n• Dhiig-baxa maskaxda waa xaalad caafimaad oo degdeg ah oo ka dhalata xidid dhiig oo dillaaca oo dhiig ku shubo maskaxda ama hareeraheeda.\n\n2. Sida uu u Gudbo iyo Sababaha\n• Dhiig-kar aan la xakamayn, dhaawac madaxa/dhicitaan, daciifnimo xididada dhiigga iyo dawooyinka dhiig-qallajinta ayaa sababi kara.\n\n3. Calaamadaha iyo Dhibaatooyinka\n• Madax-xanuun degdeg ah oo daran, matag, daciifnimo wajiga/gacanta/lugta ah, dhibaato hadal ama arag ah, suuxdin ama miyir-beel ayaa dhaca.\n\n4. Ka-hortagga\n• La soco cadaadiska dhiigga, ka fogow sigaarka iyo khamriga, xiro suunka badbaadada/koofiyadda oo ka taxaddar dhicitaanka.\n\n5. Maxaa la Sameeyaa Marka la Qaado?\n• Ula carar isbitaalka isla markiiba, ha kaga tegin qofka keligiis, hana siin dawo ama cunto/cabitaan khasab ah amar dhakhtar la'aantiis.",
      },
      "Sidaamu": {
        "name": "Brain Bleed / Hemorrhage",
        "guide": "1. Egoo nna Horo\n• የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።\n\n2. Sai Danna nna Korkaata\n• ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።\n\n3. Malaatanna Qarra\n• ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።\n\n4. Agaroosha\n• የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።\n\n5. Amadamme Horo Ma Assa Hasiranno?\n• ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
      },
      "Afoo Wolaytta": {
        "name": "Brain Bleed / Hemorrhage",
        "guide": "1. Geeshshaanne Birshsha\n• የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።\n\n3. Malaatatanne Metota\n• ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።\n\n4. Naagiyoogaa\n• የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
      },
      "ጉራጊኛ": {
        "name": "Brain Bleed / Hemorrhage",
        "guide": "1. መግቢያና ትርጉም\n• የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።\n\n3. ምልክቶችና ችግሮች\n• ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።\n\n4. መከላከያ\n• የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
      },
      "Hadiyya": {
        "name": "Brain Bleed / Hemorrhage",
        "guide": "1. Xaafammi nna Hooro\n• የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።\n\n2. Higgi nna Korkaata\n• ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።\n\n3. Malaatta nna Qarra\n• ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።\n\n4. Agariishsha\n• የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
      },
      "Gaammotho": {
        "name": "Brain Bleed / Hemorrhage",
        "guide": "1. Dohuwaanne Birshsha\n• የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።\n\n3. Malaatatanne Metota\n• ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።\n\n4. Naagiyoogaa\n• የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
      },
      "Kambaatissata": {
        "name": "Brain Bleed / Hemorrhage",
        "guide": "1. Xaafammi nna Hooro\n• የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።\n\n2. Higgi nna Korkaata\n• ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።\n\n3. Malaatta nna Qarra\n• ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።\n\n4. Agariishsha\n• የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
      },
      "Gede'uffa": {
        "name": "Brain Bleed / Hemorrhage",
        "guide": "1. Seensa nna Maalummaa\n• የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።\n\n2. Karaa Daddarbaa nna Sababoota\n• ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።\n\n3. Mallattoolee nna Rakkoolee\n• ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።\n\n4. Ittisa\n• የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
      },
      "ስልጥኛ": {
        "name": "Brain Bleed / Hemorrhage",
        "guide": "1. መግቢያና ትርጉም\n• የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።\n\n3. ምልክቶችና ችግሮች\n• ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።\n\n4. መከላከያ\n• የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
      },
      "Kafi Noono": {
        "name": "Brain Bleed / Hemorrhage",
        "guide": "1. Macciishsha nna Birshsha\n• የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።\n\n2. Haa'o Ogiyaa nna Gaasota\n• ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።\n\n3. Malaataa nna Metota\n• ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።\n\n4. Naagiishsha\n• የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።\n\n5. Oyqettihon Guuye Aysso Oottiyo Besse?\n• ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
      },
      "Dha-Anywaa": {
        "name": "Brain Bleed / Hemorrhage",
        "guide": "1. Kwinyo kede Tiye\n• የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።\n\n2. Yo Ma Cwalo kede Kelo\n• ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።\n\n3. Nyutho kede Peco\n• ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።\n\n4. Gwoko\n• የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።\n\n5. Ka Omak Ngo Ma Timo?\n• ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
      },
      "Thok Naath": {
        "name": "Brain Bleed / Hemorrhage",
        "guide": "1. Cok Teke kede Tië̈t\n• የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።\n\n2. Dhɔ̈l Buɔ̃ɔ̃th kede Gɔ̃̃r\n• ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።\n\n3. Nyuthni kede Jië̃̃n\n• ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።\n\n4. Gwɔ̃̃k\n• የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።\n\n5. Në̃më̃ Cä Mǟk Ngɔ̃̃ Bä Tim?\n• ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
      },
      "በርታኛ": {
        "name": "Brain Bleed / Hemorrhage",
        "guide": "1. መግቢያና ትርጉም\n• የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።\n\n3. ምልክቶችና ችግሮች\n• ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።\n\n4. መከላከያ\n• የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
      },
      "ጉሙዝኛ": {
        "name": "Brain Bleed / Hemorrhage",
        "guide": "1. መግቢያና ትርጉም\n• የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።\n\n3. ምልክቶችና ችግሮች\n• ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።\n\n4. መከላከያ\n• የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
      },
      "ሀረሪኛ": {
        "name": "Brain Bleed / Hemorrhage",
        "guide": "1. መግቢያና ትርጉም\n• የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።\n\n3. ምልክቶችና ችግሮች\n• ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።\n\n4. መከላከያ\n• የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
      },
    },
  },
  {
    "category": "ድንገተኛ የልብ ሁኔታ",
    "name": "የልብ ስራ ማቆም",
    "mode": "single",
    "photo": "assets/cardiac-arrest.png",
    "photoCaption": "የልብ ስራ ማቆም እና አስቸኳይ እርዳታ",
    "guide": "1. መግቢያና ምንነት\n• የልብ ስራ ማቆም  የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።\n\n4. መከላከያ\n• የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የድንገተኛ የልብና የመተንፈሻ እርዳታ ክህሎት መማር።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
    "translations": {
      "አማርኛ": {
        "name": "የልብ ስራ ማቆም (Cardiac Arrest)",
        "guide": "1. መግቢያና ምንነት\n• የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።\n\n4. መከላከያ\n• የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
      },
      "English": {
        "name": "Cardiac Arrest",
        "guide": "1. Introduction & Overview — Cardiac Arrest\n• Cardiac arrest is a life-threatening emergency in which the heart suddenly stops pumping blood due to an electrical malfunction, requiring immediate action.\n\n2. Transmission & Causes\n• Coronary artery disease/heart attack and dangerous heart rhythm disturbances are leading causes; weakened heart muscle, severe breathing failure, or trauma can also trigger it.\n\n3. Symptoms & Complications\n• Sudden collapse with unresponsiveness, absent or abnormal breathing, and no pulse occur rapidly; without help within minutes, brain injury or death can follow.\n\n4. Prevention\n• Control blood pressure, blood sugar, and cholesterol, avoid smoking, maintain healthy diet and exercise, and learn CPR.\n\n5. What to Do After Exposure / Diagnosis\n• Call emergency services immediately, start chest compressions (CPR) right away if unresponsive and not breathing normally, and get urgent hospital care.",
      },
      "ትግርኛ": {
        "name": "ምቁራጽ ስራሕ ልቢ",
        "guide": "1. መእተዊን ትርጉምን — ምቁራጽ ስራሕ ልቢ\n• ምቁራጽ ስራሕ ልቢ ኤሌክትሪካዊ ስርዓት ልቢ ሃንደበት ብምቁራጹ ልቢ ደም ምንፋሕ ደው ዝብለሉ ህጹጽ ኩነታት እዩ።\n\n2. መንገዲ ምትሕልላፍን ምኽንያታትን\n• ሕማም መትረብ ደም ልቢ/ድኻም ልቢ፡ ምዝባዕ ምት ልቢ፡ ድኽመት ጭዋዳ ልቢ ወይ ሓደጋ ምኽንያት ክኾኑ ይኽእሉ።\n\n3. ምልክታትን ሳዕቤናትን\n• ሃንደበት ራእሲ ምስሓት፡ ምቁራጽ መደበኛ ምስትንፋስን ምስኣን ምት ልብን ይርአ።\n\n4. ምክልኻል\n• ጸቕጢ ደም፡ ሽኮርን ኮሌስትሮልን ምቍጽጻር፡ ሽጋራ ምቚራጽ፡ ጥዑይ መግብን ስፖርትን ምትካልን CPR ምምሃርን።\n\n5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?\n• ብቕልጡፍ ህጹጽ ሓገዝ ምጽዋዕ፤ ሰብ ምላሽ እንተዘይሃበን እንተዘይተንፈሰን ቀልጢፍካ CPR ምጅማርን ናብ ሆስፒታል ምብጻሕን።",
      },
      "Afaan Oromoo": {
        "name": "Dhaabbachuu Hojii Onnee",
        "guide": "1. Seensa fi Maalummaa — Dhaabbachuu Hojii Onnee\n• Dhaabbachuun hojii onnee yeroo tasaa onneen dhiiga raabsuu dhaabu yoo ta'u, gargaarsa hatattamaa lubbuu oolcha.\n\n2. Karaa Daddarbaa fi Sababoota\n• Dhukkuba ujummoo dhiigaa onnee/dadhabuu onnee, jeequmsa rukuttaa onnee fi balaa tasaa sababa ta'uu danda'u.\n\n3. Mallattoolee fi Rakkoolee\n• Tasa of wallaaluu fi deebii dhabuu, hargansuu dhaabachuu fi rukuttaan onnee dhabamuu dafee mul'ata.\n\n4. Ittisa\n• Dhiibbaa dhiigaa, sukkaara fi koolestroolii to'achuu, sigaaraa dhiisuu, sochii qaamaa gochuu fi gargaarsa jalqabaa CPR barachuu.\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• Dafanii gargaarsa hatattamaa waamuu; yoo namichi deebii hin kennine fi hin harganne dafanii CPR jalqabuu fi gara hospitaalaa geessuu.",
      },
      "Afar": {
        "name": "Sadi Taama Gersi",
        "category": "Saqal Sadi Cawwi",
        "guide": "1. Ayroorih Xaylo\n• Sadi taama gersi sadih gersi nizaami gersi gexot gersi sadi xoxxoh gersi taama gersi gexot kaxxa saqal biyak kinni, saqal gersi laqoh gey.\n\n2. Geytimta Kee Sababoota\n• Sadih xoxxoh gersi/sadi xiqso kee kaxxa sadi gersi biddo kaxxa sababa yakkal. Sadi gersi xiqso, kaxxa nefis xiqso annah gersi yakkal.\n\n3. Malaalah Kee Umaane\n• Gersi gersi kee gersi hin geysin, meqe nefis gersi kee sadi gersi gersi gexot yable. Sissik daqiiqa addat gersi hin geysin rabi yakkal.\n\n4. Waariso\n• Xoxxoh dhiibba, sukkari kee koolestrooli madaali; sigaara gersi, meqe qunxo kee ispoorti gey kee CPR gersi gersi gey.\n\n5. Kulli Geytimte Way Maay Abna?\n• Saqal saqal gersi gey. Gersi gersi hin geysin kee meqe leemah hin nefis way CPR sadi gersi saqal gey kee hospitaal gey.",
        "photoCaption": "Sadi Taama Gersi Saqal Waariso",
      },
      "Somali": {
        "name": "Wadnaha oo Istaaga",
        "guide": "1. Hordhac iyo Macnaha — Wadnaha oo Istaaga\n• Wadnaha oo istaaga waa xaalad degdeg ah oo nafta halis gelisa halkaas oo wadnuhu si lama filaan ah u joojiyo shaqadii uu dhiigga ku pump-garaynayay.\n\n2. Sida uu u Gudbo iyo Sababaha\n• Cudurka xididada wadnaha/wadnaha oo xanuunsada, garaaca wadnaha oo khalkhalma ama dhaawac degdeg ah ayaa sababi kara.\n\n3. Calaamadaha iyo Dhibaatooyinka\n• Miyir-beel degdeg ah iyo jawaab la'aan, neefsashada oo joogsata iyo garaaca wadnaha oo la waayo ayaa dhaca.\n\n4. Ka-hortagga\n• Xakamee dhiig-karka, sonkorta iyo kolestaroolka, jooji sigaarka, cun cunto caafimaad leh, jimicso oo baro gargaarka degdegga ah (CPR).\n\n5. Maxaa la Sameeyaa Marka la Qaado?\n• Wac adeegga degdegga ah isla markiiba; haddii qofku uusan jawaab celin oo uusan si caadi ah u neefsanayn bilow CPR degdeg ah oo gaarsii isbitaal.",
      },
      "Sidaamu": {
        "name": "Cardiac Arrest",
        "guide": "1. Egoo nna Horo\n• የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።\n\n2. Sai Danna nna Korkaata\n• የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።\n\n3. Malaatanna Qarra\n• ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።\n\n4. Agaroosha\n• የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።\n\n5. Amadamme Horo Ma Assa Hasiranno?\n• ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
      },
      "Afoo Wolaytta": {
        "name": "Cardiac Arrest",
        "guide": "1. Geeshshaanne Birshsha\n• የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።\n\n3. Malaatatanne Metota\n• ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።\n\n4. Naagiyoogaa\n• የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
      },
      "ጉራጊኛ": {
        "name": "Cardiac Arrest",
        "guide": "1. መግቢያና ትርጉም\n• የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።\n\n4. መከላከያ\n• የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
      },
      "Hadiyya": {
        "name": "Cardiac Arrest",
        "guide": "1. Xaafammi nna Hooro\n• የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።\n\n2. Higgi nna Korkaata\n• የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።\n\n3. Malaatta nna Qarra\n• ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።\n\n4. Agariishsha\n• የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
      },
      "Gaammotho": {
        "name": "Cardiac Arrest",
        "guide": "1. Dohuwaanne Birshsha\n• የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።\n\n2. Aadhdho Ogiyaanne Gaasota\n• የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።\n\n3. Malaatatanne Metota\n• ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።\n\n4. Naagiyoogaa\n• የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።\n\n5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?\n• ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
      },
      "Kambaatissata": {
        "name": "Cardiac Arrest",
        "guide": "1. Xaafammi nna Hooro\n• የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።\n\n2. Higgi nna Korkaata\n• የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።\n\n3. Malaatta nna Qarra\n• ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።\n\n4. Agariishsha\n• የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።\n\n5. Qabammi Horo Ma'e Loosammatta?\n• ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
      },
      "Gede'uffa": {
        "name": "Cardiac Arrest",
        "guide": "1. Seensa nna Maalummaa\n• የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።\n\n2. Karaa Daddarbaa nna Sababoota\n• የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።\n\n3. Mallattoolee nna Rakkoolee\n• ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።\n\n4. Ittisa\n• የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።\n\n5. Erga Qabamnee Maal Godhuu Qabna?\n• ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
      },
      "ስልጥኛ": {
        "name": "Cardiac Arrest",
        "guide": "1. መግቢያና ትርጉም\n• የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።\n\n4. መከላከያ\n• የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
      },
      "Kafi Noono": {
        "name": "Cardiac Arrest",
        "guide": "1. Macciishsha nna Birshsha\n• የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።\n\n2. Haa'o Ogiyaa nna Gaasota\n• የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።\n\n3. Malaataa nna Metota\n• ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።\n\n4. Naagiishsha\n• የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።\n\n5. Oyqettihon Guuye Aysso Oottiyo Besse?\n• ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
      },
      "Dha-Anywaa": {
        "name": "Cardiac Arrest",
        "guide": "1. Kwinyo kede Tiye\n• የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።\n\n2. Yo Ma Cwalo kede Kelo\n• የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።\n\n3. Nyutho kede Peco\n• ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።\n\n4. Gwoko\n• የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።\n\n5. Ka Omak Ngo Ma Timo?\n• ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
      },
      "Thok Naath": {
        "name": "Cardiac Arrest",
        "guide": "1. Cok Teke kede Tië̈t\n• የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።\n\n2. Dhɔ̈l Buɔ̃ɔ̃th kede Gɔ̃̃r\n• የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።\n\n3. Nyuthni kede Jië̃̃n\n• ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።\n\n4. Gwɔ̃̃k\n• የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።\n\n5. Në̃më̃ Cä Mǟk Ngɔ̃̃ Bä Tim?\n• ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
      },
      "በርታኛ": {
        "name": "Cardiac Arrest",
        "guide": "1. መግቢያና ትርጉም\n• የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።\n\n4. መከላከያ\n• የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
      },
      "ጉሙዝኛ": {
        "name": "Cardiac Arrest",
        "guide": "1. መግቢያና ትርጉም\n• የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።\n\n4. መከላከያ\n• የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
      },
      "ሀረሪኛ": {
        "name": "Cardiac Arrest",
        "guide": "1. መግቢያና ትርጉም\n• የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።\n\n2. የሚተላለፍበት መንገድና ምክንያት\n• የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።\n\n3. ምልክቶችና ችግሮች\n• ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።\n\n4. መከላከያ\n• የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።\n\n5. ከተያዙ በኋላ ምን ይደረጋል?\n• ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
      },
    },
  },
];

enum _ScreenTier { compactPhone, mediumScreen, wideDesktop }

class ClinicalChatScreen extends StatefulWidget {
  const ClinicalChatScreen({super.key});

  @override
  State<ClinicalChatScreen> createState() => _ClinicalChatScreenState();
}

class _ClinicalChatScreenState extends State<ClinicalChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List _messages = [];
  final List _chatHistory = [];
  String? _currentSessionId;
  bool _isLoading = false;
  bool _hasConsentedToExternalAI = false;
  int _selectedOfflineIndex = 0;
  String _selectedAppLang = 'አማርኛ';
  String _selectedHandbookLang = 'አማርኛ';
  static const List<String> _kHandbookLanguages = AppLanguages.names;
  static const String _legacyLanguagePreferenceKey = 'misrak_chora_language';
  static const String _appLanguagePreferenceKey = 'misrak_chora_app_language';
  static const String _handbookLanguagePreferenceKey =
      'misrak_chora_handbook_language';

  String _ui(String key) => AppLanguages.label(_selectedAppLang, key);

  String _guideUi(String key) => AppLanguages.label(_selectedHandbookLang, key);

  String _getLocalizedHandbookField(Map item, String field) {
    final baseVal = (item[field] ?? '').toString();
    var localizedValue = baseVal;
    if (_selectedHandbookLang != 'አማርኛ') {
      final translations = item['translations'];
      var translation = '';
      if (translations is Map) {
        final langMap = translations[_selectedHandbookLang];
        if (langMap is Map) {
          translation = (langMap[field] ?? '').toString().trim();
        }
      }
      if (translation.isEmpty) {
        if (baseVal.trim().isEmpty) return '';
        return _guideUi('translation_unavailable');
      }
      localizedValue = translation;
    }

    if (field == 'guide') {
      final topicName = (item['name'] ?? '').toString();
      return expandOfflineGuide(
        topicName: topicName,
        language: _selectedHandbookLang,
        guide: localizedValue,
      );
    }
    return localizedValue;
  }

  String _activeView = 'chat';
  String _selectedNav = 'new_chat';
  bool _icd11SearchMode = false;

  List _icd11Items = [];
  final List _icd11Suggestions = [];
  bool _icd11Loaded = false;

  static const String _historyStorageKey = "misrak_chora_chat_history_v1";
  final String apiUrl = "https://misrak-chora-backend.onrender.com/api/ask";
  static const String _hospitalLogoPath = "assets/logo.jpg";
  static const String _stethoscopeImagePath = "assets/ICONE.png";
  static const String _userImagePath = "assets/user.png";

  static const Color _bgMain = Color(0xFFF9FAFB);
  static const Color _bgSidebar = Color(0xFF1D4ED8);
  static const Color _bgSidebarDeep = Color(0xFF1E3A8A);
  static const Color _bgCard = Color(0xFFFFFFFF);
  static const Color _bgAiBubble = Color(0xFF1E3A8A);
  static const Color _borderAiBubble = Color(0xFF172554);
  static const Color _bgUserBubble = Color(0xFF1D4ED8);
  static const Color _accentBlue = Color(0xFF1D4ED8);
  static const Color _textDark = Color(0xFF1E293B);
  static const Color _textMuted = Color(0xFF475569);

  static const List _quickPrompts = [
    {
      "label": "ትኩሳት እና ራስ ምታት",
      "prompt": "ትኩሳት እና ራስ ምታት ሲኖር ምን ሊሆን ይችላል እና ምን ማድረግ አለብኝ?",
    },
    {
      "label": "ሳል እና የመተንፈስ ችግር",
      "prompt": "ሳል እና የመተንፈስ ችግር ምልክቶች ምን ያመለክታሉ?",
    },
    {
      "label": "የሆድ ህመም / ተቅማጥ",
      "prompt": "የሆድ ህመም ወይም ተቅማጥ ሲከሰት የመጀመሪያ ጥንቃቄ ምንድን ነው?",
    },
    {
      "label": "የደረት ህመም / ድንገተኛ",
      "prompt": "የደረት ህመም እና የመተንፈስ እጥረት ተሰምቶኛል — ምን ማድረግ አለብኝ?",
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadSavedChatHistory();
    _loadOfflineIcd11();
    _loadSelectedLanguages();
  }

  Future<void> _loadSelectedLanguages() async {
    final prefs = await SharedPreferences.getInstance();
    final legacyLanguage = prefs.getString(_legacyLanguagePreferenceKey);
    final savedAppLanguage = prefs.getString(_appLanguagePreferenceKey);
    final savedHandbookLanguage = prefs.getString(
      _handbookLanguagePreferenceKey,
    );
    final appLanguage = AppLanguages.names.contains(savedAppLanguage)
        ? savedAppLanguage!
        : AppLanguages.names.contains(legacyLanguage)
        ? legacyLanguage!
        : 'አማርኛ';
    final handbookLanguage = AppLanguages.names.contains(savedHandbookLanguage)
        ? savedHandbookLanguage!
        : AppLanguages.names.contains(legacyLanguage)
        ? legacyLanguage!
        : 'አማርኛ';

    if (mounted) {
      setState(() {
        _selectedAppLang = appLanguage;
        _selectedHandbookLang = handbookLanguage;
      });
    }
  }

  Future<void> _selectAppLanguage(String language) async {
    setState(() {
      _selectedAppLang = language;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_appLanguagePreferenceKey, language);
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save language preference: $error')),
      );
    }
  }

  Future<void> _selectHandbookLanguage(String language) async {
    setState(() {
      _selectedHandbookLang = language;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_handbookLanguagePreferenceKey, language);
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save language preference: $error')),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  _ScreenTier _tierForWidth(double width) {
    if (width < 600) return _ScreenTier.compactPhone;
    if (width < 1024) return _ScreenTier.mediumScreen;
    return _ScreenTier.wideDesktop;
  }

  Future<void> _loadOfflineIcd11() async {
    try {
      final raw = await rootBundle.loadString('assets/icd11_kb.json');
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final loaded = [];
        for (final row in decoded) {
          if (row is Map) {
            loaded.add({
              "code": (row["code"] ?? "").toString().trim(),
              "name": (row["name"] ?? "").toString().trim(),
              "chapter": (row["chapter"] ?? "").toString().trim(),
              "definition": (row["definition"] ?? "").toString().trim(),
              "synonyms": (row["synonyms"] ?? "").toString().trim(),
              "extra": (row["extra"] ?? "").toString().trim(),
            });
          }
        }
        if (!mounted) return;
        setState(() {
          _icd11Items = loaded;
          _icd11Loaded = loaded.isNotEmpty;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _icd11Loaded = false;
      });
    }
  }

  void _updateIcd11Suggestions(String rawText) {
    if (!_icd11SearchMode || !_icd11Loaded || _icd11Items.isEmpty) {
      if (_icd11Suggestions.isNotEmpty) {
        setState(() {
          _icd11Suggestions.clear();
        });
      }
      return;
    }

    final q = rawText.trim().toLowerCase();
    if (q.isEmpty) {
      if (_icd11Suggestions.isNotEmpty) {
        setState(() {
          _icd11Suggestions.clear();
        });
      }
      return;
    }

    final found = [];
    final seenSug = <String>{};
    for (final raw in _icd11Items) {
      if (raw is Map) {
        final code = (raw["code"] ?? "").toString();
        final name = (raw["name"] ?? "").toString();
        final syns = (raw["synonyms"] ?? "").toString();
        final cLow = code.toLowerCase();
        final nLow = name.toLowerCase();
        final sLow = syns.toLowerCase();

        if (cLow.startsWith(q) ||
            nLow.startsWith(q) ||
            nLow.contains(q) ||
            sLow.contains(q)) {
          final dKey =
              "${code.trim().toLowerCase()}|${name.trim().toLowerCase()}";
          if (seenSug.contains(dKey)) continue;
          seenSug.add(dKey);
          found.add({"code": code, "name": name});
          if (found.length >= 50) break;
        }
      }
    }

    setState(() {
      _icd11Suggestions
        ..clear()
        ..addAll(found);
    });
  }

  String _searchOfflineIcd11(String query) {
    return OfflineIcd11Search.search(
      items: _icd11Items,
      query: query,
      languageCode: AppLanguages.codeForName(_selectedAppLang),
      dataLoaded: _icd11Loaded,
    );
  }

  List _cloneMessages(List source) {
    final copied = [];
    for (final item in source) {
      if (item is Map) {
        copied.add({
          "sender": (item["sender"] ?? "").toString(),
          "text": (item["text"] ?? "").toString(),
        });
      }
    }
    return copied;
  }

  Future<void> _loadSavedChatHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawJson = prefs.getString(_historyStorageKey);
      if (rawJson == null || rawJson.isEmpty) return;

      final decoded = jsonDecode(rawJson);
      if (decoded is List) {
        final loaded = [];
        for (final item in decoded) {
          if (item is Map) {
            loaded.add(_ChatSession.fromJson(item));
          }
        }
        if (mounted) {
          setState(() {
            _chatHistory.clear();
            _chatHistory.addAll(loaded);
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _persistChatHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encodedList = [];
      for (final s in _chatHistory) {
        if (s is _ChatSession) {
          encodedList.add(s.toJson());
        }
      }
      await prefs.setString(_historyStorageKey, jsonEncode(encodedList));
    } catch (_) {}
  }

  _ChatSession _ensureActiveSession(String firstPrompt, bool isIcd11) {
    if (_currentSessionId != null) {
      for (final s in _chatHistory) {
        if (s is _ChatSession && s.id == _currentSessionId) {
          return s;
        }
      }
    }

    final titleText = isIcd11 ? "ICD-11: $firstPrompt" : firstPrompt;
    final newSession = _ChatSession(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: titleText,
      isIcd11Mode: isIcd11,
      messages: _cloneMessages(_messages),
    );
    _chatHistory.insert(0, newSession);
    _currentSessionId = newSession.id;
    return newSession;
  }

  void _syncSessionMessages() {
    if (_currentSessionId == null) return;
    for (final s in _chatHistory) {
      if (s is _ChatSession && s.id == _currentSessionId) {
        s.messages
          ..clear()
          ..addAll(_cloneMessages(_messages));
        break;
      }
    }
    _persistChatHistory();
  }

  Future<void> _deleteChatSession(
    _ChatSession session, {
    BuildContext? drawerCtx,
  }) async {
    final bool wasCurrentSession = _currentSessionId == session.id;

    setState(() {
      _chatHistory.removeWhere(
        (item) => item is _ChatSession && item.id == session.id,
      );
      if (wasCurrentSession) {
        _currentSessionId = null;
        _messages.clear();
        _controller.clear();
        _icd11Suggestions.clear();
        _isLoading = false;
        _icd11SearchMode = false;
        if (_activeView == 'chat') {
          _selectedNav = 'new_chat';
        }
      }
    });

    await _persistChatHistory();

    if (drawerCtx != null && drawerCtx.mounted) {
      _closeDrawerIfOpen(drawerCtx);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ቻቱ ተሰርዟል።'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _confirmDeleteChatSession(
    _ChatSession session, {
    BuildContext? drawerCtx,
  }) async {
    final String displayTitle = session.title.length > 36
        ? '${session.title.substring(0, 36)}...'
        : session.title;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _bgCard,
        surfaceTintColor: _bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFBFDBFE)),
        ),
        title: const Row(
          children: [
            Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
            SizedBox(width: 8),
            Text(
              'ቻት ይጥፋ?',
              style: TextStyle(
                color: _textDark,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          '"$displayTitle" የሚለውን የንግግር ታሪክ ማጥፋት እንደሚፈልጉ እርግጠኛ ነዎት?',
          style: const TextStyle(color: _textDark, fontSize: 14, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('ይቅር', style: TextStyle(color: _textMuted)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('አጥፋ'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _deleteChatSession(
        session,
        drawerCtx: drawerCtx?.mounted == true ? drawerCtx : null,
      );
    }
  }

  Future<void> _deleteSingleMessage(int index) async {
    if (index < 0 || index >= _messages.length) return;

    setState(() {
      _messages.removeAt(index);
      if (_currentSessionId != null) {
        for (final s in _chatHistory) {
          if (s is _ChatSession && s.id == _currentSessionId) {
            s.messages
              ..clear()
              ..addAll(_cloneMessages(_messages));
            break;
          }
        }
      }
    });

    await _persistChatHistory();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('መልዕክቱ ተሰርዟል።'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _showMessageOptions(int index) async {
    if (index < 0 || index >= _messages.length) return;
    final msg = _messages[index] as Map;
    final fullText = (msg["text"] ?? "").toString();
    final preview = fullText.trim().replaceAll('\n', ' ');
    final shortPreview = preview.length > 45
        ? '${preview.substring(0, 45)}...'
        : preview;

    final String? action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _bgCard,
        surfaceTintColor: _bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFBFDBFE)),
        ),
        title: const Row(
          children: [
            Icon(Icons.more_horiz_rounded, color: _accentBlue),
            SizedBox(width: 8),
            Text(
              'Message options',
              style: TextStyle(
                color: _textDark,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          shortPreview.isEmpty
              ? 'ይህን መልዕክት ምን ማድረግ ይፈልጋሉ?'
              : '"$shortPreview"\n\nይህን መልዕክት ምን ማድረግ ይፈልጋሉ?',
          style: const TextStyle(color: _textDark, fontSize: 13.5, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('cancel'),
            child: const Text('Cancel', style: TextStyle(color: _textMuted)),
          ),
          TextButton.icon(
            onPressed: () => Navigator.of(ctx).pop('copy'),
            icon: const Icon(Icons.copy_rounded, size: 17, color: _accentBlue),
            label: const Text(
              'Copy',
              style: TextStyle(color: _accentBlue, fontWeight: FontWeight.w600),
            ),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop('delete'),
            icon: const Icon(Icons.delete_outline_rounded, size: 17),
            label: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (action == 'copy') {
      await Clipboard.setData(ClipboardData(text: fullText));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('መልዕክቱ ኮፒ ተደርጓል።'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } else if (action == 'delete') {
      await _deleteSingleMessage(index);
    }
  }

  void _closeDrawerIfOpen(BuildContext context) {
    if (Scaffold.of(context).hasDrawer && Scaffold.of(context).isDrawerOpen) {
      Navigator.of(context).pop();
    }
  }

  List _buildHistoryPayload() {
    final startIdx = _messages.length > 8 ? _messages.length - 8 : 0;
    final slice = _messages.sublist(startIdx);
    final payload = [];
    for (final m in slice) {
      if (m is Map) {
        payload.add({
          "sender": (m["sender"] ?? "").toString(),
          "text": (m["text"] ?? "").toString(),
        });
      }
    }
    return payload;
  }

  Future<void> _sendQuery([String? customQuery]) async {
    if (_activeView != 'chat') return;
    final query = (customQuery ?? _controller.text).trim();
    if (query.isEmpty || _isLoading) return;

    final bool useOfflineIcd11 = _icd11SearchMode;
    final languageCode = AppLanguages.codeForName(_selectedAppLang);
    if (!useOfflineIcd11 && !_hasConsentedToExternalAI) {
      final consented = await AiDataConsent.request(context, languageCode);
      if (!mounted) return;
      if (!consented) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AiDataConsent.declinedMessage(languageCode))),
        );
        return;
      }
      _hasConsentedToExternalAI = true;
    }
    final historyPayload = _buildHistoryPayload();

    setState(() {
      _activeView = 'chat';
      _selectedNav = useOfflineIcd11 ? 'icd11_list' : 'chat';
      _icd11Suggestions.clear();
      _messages.add({"sender": "user", "text": query});
      final session = _ensureActiveSession(query, useOfflineIcd11);
      session.messages
        ..clear()
        ..addAll(_cloneMessages(_messages));
      _isLoading = true;
    });
    await _persistChatHistory();

    if (customQuery == null) {
      _controller.clear();
    }
    _scrollToBottom();

    if (useOfflineIcd11) {
      final offlineResult = _searchOfflineIcd11(query);
      setState(() {
        _messages.add({"sender": "ai", "text": offlineResult});
        _syncSessionMessages();
        _isLoading = false;
      });
      _scrollToBottom();
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "question": query,
          "language": languageCode,
          "ai_data_consent": _hasConsentedToExternalAI,
          "history": historyPayload,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final backendText = (data["answer"] ?? "").toString().trim();
        setState(() {
          _messages.add({
            "sender": "ai",
            "text": backendText.isEmpty ? _ui('no_answer') : backendText,
          });
          _syncSessionMessages();
        });
      } else {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final backendText = (data["answer"] ?? "").toString().trim();
        setState(() {
          _messages.add({
            "sender": "ai",
            "text": backendText.isNotEmpty
                ? backendText
                : "ሰርቨሩ በጊዜው ምላሽ መስጠት አልቻለም (Status ${response.statusCode})።",
          });
          _syncSessionMessages();
        });
      }
    } catch (e) {
      setState(() {
        _messages.add({"sender": "ai", "text": _ui('connection_error')});
        _syncSessionMessages();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _openHistorySession(_ChatSession session, {BuildContext? drawerCtx}) {
    if (drawerCtx != null) {
      _closeDrawerIfOpen(drawerCtx);
    }
    setState(() {
      _activeView = 'chat';
      _icd11SearchMode = session.isIcd11Mode;
      _icd11Suggestions.clear();
      _selectedNav = session.isIcd11Mode
          ? 'icd11_list'
          : 'history_${session.id}';
      _currentSessionId = session.id;
      _messages
        ..clear()
        ..addAll(_cloneMessages(session.messages));
      _controller.clear();
    });
    _scrollToBottom();
  }

  void _startNewChat({BuildContext? drawerCtx, bool icd11 = false}) {
    if (drawerCtx != null) {
      _closeDrawerIfOpen(drawerCtx);
    }
    setState(() {
      _activeView = 'chat';
      _icd11SearchMode = icd11;
      _icd11Suggestions.clear();
      _selectedNav = icd11 ? 'icd11_list' : 'new_chat';
      _currentSessionId = null;
      _messages.clear();
      _controller.clear();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 140,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _buildHospitalLogo({double size = 44, bool highlighted = false}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _bgCard,
        border: Border.all(color: _accentBlue, width: highlighted ? 3.5 : 1.6),
        boxShadow: highlighted
            ? [
                BoxShadow(
                  color: _accentBlue.withValues(alpha: 0.16),
                  blurRadius: 28,
                  spreadRadius: 3,
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        _hospitalLogoPath,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Icon(
          Icons.local_hospital_rounded,
          color: _accentBlue,
          size: size * 0.56,
        ),
      ),
    );
  }

  Widget _buildChatWatermarkLogo({required _ScreenTier tier}) {
    final double wmSize = switch (tier) {
      _ScreenTier.compactPhone => 200,
      _ScreenTier.mediumScreen => 300,
      _ScreenTier.wideDesktop => 400,
    };
    return IgnorePointer(
      child: Center(
        child: Opacity(
          opacity: 0.18,
          child: Container(
            width: wmSize,
            height: wmSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _bgCard,
              border: Border.all(color: const Color(0xFFBFDBFE), width: 3),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              _hospitalLogoPath,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStethoscopeBadge() {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _bgCard,
        border: Border.all(color: _bgAiBubble, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(5),
      child: Image.asset(
        _stethoscopeImagePath,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const Icon(
          Icons.medical_services_rounded,
          color: _bgAiBubble,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildUserBadge() {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _bgCard,
        border: Border.all(color: _bgUserBubble, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(5),
      child: Image.asset(
        _userImagePath,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) =>
            const Icon(Icons.person_rounded, color: _bgUserBubble, size: 20),
      ),
    );
  }

  Widget _buildPhotoCard({
    required String assetPath,
    required String caption,
    required Color badgeColor,
    required Color borderColor,
    required Color bgColor,
    required _ScreenTier tier,
  }) {
    final double photoHeight = switch (tier) {
      _ScreenTier.compactPhone => 185,
      _ScreenTier.mediumScreen => 215,
      _ScreenTier.wideDesktop => 255,
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: photoHeight,
            width: double.infinity,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _bgCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Center(
              child: Image.asset(
                assetPath,
                fit: BoxFit.contain,
                width: double.infinity,
                height: double.infinity,
                alignment: Alignment.center,
                errorBuilder: (_, _, _) => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.image_not_supported_outlined,
                      size: 32,
                      color: badgeColor,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      assetPath,
                      style: const TextStyle(
                        color: _textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: badgeColor,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSinglePhotoBox({
    required String assetPath,
    required String caption,
    required _ScreenTier tier,
  }) {
    final double boxSide = switch (tier) {
      _ScreenTier.compactPhone => 270,
      _ScreenTier.mediumScreen => 340,
      _ScreenTier.wideDesktop => 420,
    };
    return Center(
      child: Container(
        width: boxSide,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: double.infinity,
              height: boxSide - 20,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: _bgCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Center(
                child: Image.asset(
                  assetPath,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                  alignment: Alignment.center,
                  errorBuilder: (_, _, _) => Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.image_not_supported_outlined,
                        size: 32,
                        color: _bgSidebarDeep,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        assetPath,
                        style: const TextStyle(
                          color: _textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              caption,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _bgSidebarDeep,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoComparisonBox({
    required String healthyPhoto,
    required String diseasedPhoto,
    required String healthyCaption,
    required String diseasedCaption,
    required _ScreenTier tier,
  }) {
    final leftPhoto = _buildPhotoCard(
      assetPath: healthyPhoto,
      caption: healthyCaption,
      badgeColor: const Color(0xFF14532D),
      borderColor: const Color(0xFF86EFAC),
      bgColor: const Color(0xFFF0FDF4),
      tier: tier,
    );

    final rightPhoto = _buildPhotoCard(
      assetPath: diseasedPhoto,
      caption: diseasedCaption,
      badgeColor: const Color(0xFF7F1D1D),
      borderColor: const Color(0xFFFCA5A5),
      bgColor: const Color(0xFFFEF2F2),
      tier: tier,
    );

    if (tier == _ScreenTier.compactPhone) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [leftPhoto, const SizedBox(height: 10), rightPhoto],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: leftPhoto),
        const SizedBox(width: 12),
        Expanded(child: rightPhoto),
      ],
    );
  }

  Widget _buildOfflineHandbookPanel({required _ScreenTier tier}) {
    final selectedItem = kOfflineMedicalTopics[_selectedOfflineIndex] as Map;
    final titleText = _getLocalizedHandbookField(selectedItem, "name");
    final categoryText = _getLocalizedHandbookField(selectedItem, "category");
    final mode = (selectedItem["mode"] ?? "none").toString();
    final healthyPhoto = (selectedItem["healthyPhoto"] ?? "").toString();
    final diseasedPhoto = (selectedItem["diseasedPhoto"] ?? "").toString();
    final healthyCaption = _getLocalizedHandbookField(
      selectedItem,
      "healthyCaption",
    );
    final diseasedCaption = _getLocalizedHandbookField(
      selectedItem,
      "diseasedCaption",
    );
    final singlePhoto = (selectedItem["photo"] ?? "").toString();
    final singleCaption = _getLocalizedHandbookField(
      selectedItem,
      "photoCaption",
    );
    final guideText = _getLocalizedHandbookField(selectedItem, "guide");

    final double outerPad = tier == _ScreenTier.compactPhone ? 8 : 16;
    final double innerPad = tier == _ScreenTier.compactPhone ? 12 : 20;

    return Container(
      margin: EdgeInsets.all(outerPad),
      padding: EdgeInsets.all(innerPad),
      decoration: BoxDecoration(
        color: _bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBFDBFE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_rounded, color: _accentBlue, size: 22),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  _guideUi('offline_guide'),
                  style: TextStyle(
                    color: _textDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedHandbookLang,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: _guideUi('select_language'),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            items: _kHandbookLanguages
                .map(
                  (lang) => DropdownMenuItem<String>(
                    value: lang,
                    child: Text(lang, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (val) {
              if (val != null) {
                _selectHandbookLanguage(val);
              }
            },
          ),
          const Divider(color: Color(0xFFBFDBFE), height: 18),
          Align(
            alignment: Alignment.center,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: List.generate(kOfflineMedicalTopics.length, (idx) {
                final cond = kOfflineMedicalTopics[idx] as Map;
                final bool active = idx == _selectedOfflineIndex;
                return ChoiceChip(
                  selected: active,
                  selectedColor: _accentBlue,
                  label: Text(
                    _getLocalizedHandbookField(cond, "name"),
                    style: TextStyle(
                      color: active ? Colors.white : _textDark,
                      fontWeight: FontWeight.w600,
                      fontSize: tier == _ScreenTier.compactPhone ? 11.5 : 12.5,
                    ),
                  ),
                  onSelected: (_) {
                    setState(() {
                      _selectedOfflineIndex = idx;
                    });
                  },
                );
              }),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(
                  tier == _ScreenTier.compactPhone ? 12 : 20,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (categoryText.isNotEmpty)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDBEAFE),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            categoryText,
                            style: const TextStyle(
                              color: _bgSidebarDeep,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    Center(
                      child: SelectableText(
                        titleText,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _bgSidebarDeep,
                          fontSize: switch (tier) {
                            _ScreenTier.compactPhone => 16.5,
                            _ScreenTier.mediumScreen => 18.5,
                            _ScreenTier.wideDesktop => 20.5,
                          },
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const Divider(color: Color(0xFFCBD5E1), height: 22),
                    if (mode == "comparison") ...[
                      _buildPhotoComparisonBox(
                        healthyPhoto: healthyPhoto,
                        diseasedPhoto: diseasedPhoto,
                        healthyCaption: healthyCaption,
                        diseasedCaption: diseasedCaption,
                        tier: tier,
                      ),
                      const SizedBox(height: 16),
                    ] else if (mode == "single" && singlePhoto.isNotEmpty) ...[
                      _buildSinglePhotoBox(
                        assetPath: singlePhoto,
                        caption: singleCaption,
                        tier: tier,
                      ),
                      const SizedBox(height: 16),
                    ],
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _bgCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: SelectableText(
                        guideText,
                        style: TextStyle(
                          color: _textDark,
                          fontSize: tier == _ScreenTier.compactPhone
                              ? 13.5
                              : 15,
                          height: 1.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressPanel({required _ScreenTier tier}) {
    final bool compact = tier == _ScreenTier.compactPhone;
    return Container(
      margin: EdgeInsets.all(compact ? 10 : 16),
      padding: EdgeInsets.all(compact ? 16 : 24),
      decoration: BoxDecoration(
        color: _bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBFDBFE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListView(
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: _accentBlue,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Address, Contact & Location',
                  style: TextStyle(
                    color: _textDark,
                    fontSize: compact ? 17 : 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const Divider(color: Color(0xFFBFDBFE), height: 24),
          const Text(
            'Location / አድራሻ',
            style: TextStyle(
              color: _accentBlue,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'ምስራቅ ዕዝ ደረጃ 3 ሆስፒታል (East Command Level 3 Hospital - ECL3H)\n'
            'ከተማ (City): ድሬዳዋ (Dire Dawa), Ethiopia',
            style: TextStyle(color: _textDark, fontSize: 14.5, height: 1.6),
          ),
          const SizedBox(height: 22),
          const Text(
            'Contact / የመገናኛ አድራሻዎች',
            style: TextStyle(
              color: _accentBlue,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Phone: 0252115095\n'
            'Email: eastcommandlevel3hospital@gmail.com\n'
            'Fax: 0252116704\n'
            'Postal Box: 140',
            style: TextStyle(color: _textDark, fontSize: 14.5, height: 1.7),
          ),
        ],
      ),
    );
  }

  Widget _buildCreatorPanel({required _ScreenTier tier}) {
    final bool compact = tier == _ScreenTier.compactPhone;
    return Container(
      margin: EdgeInsets.all(compact ? 10 : 16),
      padding: EdgeInsets.all(compact ? 16 : 24),
      decoration: BoxDecoration(
        color: _bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBFDBFE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListView(
        children: [
          Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                color: _accentBlue,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Creator / ስለ ፈጣሪው',
                  style: TextStyle(
                    color: _textDark,
                    fontSize: compact ? 17 : 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const Divider(color: Color(0xFFBFDBFE), height: 24),
          const Text(
            'አስር አለቃ ስዩም ቦጋለ',
            style: TextStyle(
              color: _accentBlue,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'የሳይንስ ባችለር ዲግሪ በኢንፎርሜሽን ኮሙኒኬሽን ቴክኖሎጂ',
            style: TextStyle(
              color: _textDark,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'ሙያና የምሰራቸው አገልግሎቶች',
            style: TextStyle(
              color: _accentBlue,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'የኢንፎርሜሽን እና ኮሙኒኬሽን ቴክኖሎጂ (ICT) ባለሙያ፣ እንዲሁም ዌብሳይት (Website) እና አፕሊኬሽን (Application) ማበልፀግ።\n'
            'የምንሰጣቸው አገልግሎቶች፡ ዘመናዊ ድረ-ገጾች (Websites)፣ የሞባይል እና የዴስክቶፕ አፕሊኬሽኖች (Mobile & Desktop Applications)፣ የሶፍትዌርና የሲስተም ልማት (Software & System Development)፣ ዳታቤዝና ባክኤንድ ስርዓቶች (Backend & Database)፣ UI/UX ዲዛይን እና ሌሎች ተዛማጅ ዲጂታል መፍትሄዎችን ማዘጋጀት።',
            style: TextStyle(color: _textDark, fontSize: 14.5, height: 1.65),
          ),
          const Divider(color: Color(0xFFBFDBFE), height: 28),
          const Text(
            'Corporal Seyoum Bogale',
            style: TextStyle(
              color: _accentBlue,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Bachelor of Science (BSc) in Information and Communication Technology (ICT)',
            style: TextStyle(
              color: _textDark,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Profession & Services',
            style: TextStyle(
              color: _accentBlue,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'ICT professional and Web & Application Developer holding a Bachelor of Science (BSc) in Information and Communication Technology (ICT). '
            'Develop websites, mobile and desktop applications, custom software and information systems, backend APIs and databases, UI/UX designs, and related digital solutions.',
            style: TextStyle(color: _textMuted, fontSize: 14, height: 1.65),
          ),
          const SizedBox(height: 20),
          const Text(
            'Contact / መገናኛ አድራሻዎች',
            style: TextStyle(
              color: _accentBlue,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const SelectableText(
            'Telegram: https://t.me/SaintMikaele12\n'
            'Phone: +251946183542\n'
            'Email: elshuseyoum@gmail.com',
            style: TextStyle(color: _textDark, fontSize: 14.5, height: 1.7),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar({BuildContext? drawerCtx, double width = 268}) {
    return Container(
      width: width,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_bgSidebar, _bgSidebarDeep],
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _bgCard,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                _buildHospitalLogo(size: 44),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Misrak Chora',
                        style: TextStyle(
                          color: _textDark,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'የምስራቅ ጮራ',
                        style: TextStyle(
                          color: _textMuted,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedAppLang,
                isExpanded: true,
                dropdownColor: _bgSidebarDeep,
                iconEnabledColor: Colors.white,
                style: const TextStyle(color: Colors.white),
                items: _kHandbookLanguages
                    .map(
                      (language) => DropdownMenuItem(
                        value: language,
                        child: Text(language),
                      ),
                    )
                    .toList(),
                onChanged: (language) {
                  if (language != null) _selectAppLanguage(language);
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          _SidebarTile(
            icon: Icons.edit_square,
            label: _ui('new_chat'),
            selected:
                _activeView == 'chat' &&
                !_icd11SearchMode &&
                _selectedNav == 'new_chat',
            onTap: () => _startNewChat(drawerCtx: drawerCtx, icd11: false),
          ),
          const SizedBox(height: 8),
          _SidebarTile(
            icon: Icons.menu_book_rounded,
            label: _ui('offline_guide'),
            selected: _activeView == 'offline_guide',
            onTap: () {
              if (drawerCtx != null) _closeDrawerIfOpen(drawerCtx);
              setState(() {
                _activeView = 'offline_guide';
                _selectedNav = 'offline_guide';
                _icd11Suggestions.clear();
                _controller.clear();
              });
            },
          ),
          const SizedBox(height: 8),
          _SidebarTile(
            icon: Icons.format_list_bulleted_rounded,
            label: _ui('icd11_list'),
            selected: _activeView == 'chat' && _icd11SearchMode,
            onTap: () => _startNewChat(drawerCtx: drawerCtx, icd11: true),
          ),
          const SizedBox(height: 8),
          _SidebarTile(
            icon: Icons.medical_services_outlined,
            label: _ui('consultation'),
            selected: false,
            onTap: () {
              if (drawerCtx != null) _closeDrawerIfOpen(drawerCtx);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ConsultationAccessScreen(
                    languageCode: AppLanguages.codeForName(_selectedAppLang),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Text(
              _ui('chat_history'),
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: _chatHistory.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Text(
                      _ui('no_recent_chats'),
                      style: TextStyle(color: Colors.white70, fontSize: 12.5),
                    ),
                  )
                : ListView.builder(
                    itemCount: _chatHistory.length,
                    itemBuilder: (_, index) {
                      final session = _chatHistory[index] as _ChatSession;
                      final isSelected =
                          _activeView == 'chat' &&
                          _currentSessionId == session.id;
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? _bgCard
                              : Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: ListTile(
                          dense: true,
                          visualDensity: VisualDensity.compact,
                          contentPadding: const EdgeInsets.only(
                            left: 12,
                            right: 4,
                          ),
                          leading: Icon(
                            session.isIcd11Mode
                                ? Icons.format_list_bulleted_rounded
                                : Icons.chat_bubble_outline,
                            size: 16,
                            color: isSelected ? _accentBlue : Colors.white,
                          ),
                          title: Text(
                            session.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isSelected ? _textDark : Colors.white,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              fontSize: 13,
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: 'Delete chat',
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: isSelected ? _textMuted : Colors.white70,
                            ),
                            onPressed: () => _confirmDeleteChatSession(
                              session,
                              drawerCtx: drawerCtx,
                            ),
                          ),
                          onTap: () => _openHistorySession(
                            session,
                            drawerCtx: drawerCtx,
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Divider(color: Colors.white.withValues(alpha: 0.22), height: 20),
          _SidebarTile(
            icon: Icons.local_hospital_outlined,
            label: _ui('hospital_info'),
            selected: _activeView == 'hospital_info',
            onTap: () {
              if (drawerCtx != null) _closeDrawerIfOpen(drawerCtx);
              setState(() {
                _activeView = 'hospital_info';
                _selectedNav = 'hospital_info';
                _icd11Suggestions.clear();
                _controller.clear();
              });
            },
          ),
          const SizedBox(height: 6),
          _SidebarTile(
            icon: Icons.location_on_outlined,
            label: _ui('address'),
            selected: _activeView == 'address',
            onTap: () {
              if (drawerCtx != null) _closeDrawerIfOpen(drawerCtx);
              setState(() {
                _activeView = 'address';
                _selectedNav = 'address';
                _icd11Suggestions.clear();
                _controller.clear();
              });
            },
          ),
          const SizedBox(height: 6),
          _SidebarTile(
            icon: Icons.person_outline_rounded,
            label: _ui('creator'),
            selected: _activeView == 'creator',
            onTap: () {
              if (drawerCtx != null) _closeDrawerIfOpen(drawerCtx);
              setState(() {
                _activeView = 'creator';
                _selectedNav = 'creator';
                _icd11Suggestions.clear();
                _controller.clear();
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCenterArea({required _ScreenTier tier}) {
    final bool compact = tier == _ScreenTier.compactPhone;
    final double padMargin = compact ? 8 : 16;

    if (_activeView == 'offline_guide') {
      return _buildOfflineHandbookPanel(tier: tier);
    }

    if (_activeView == 'hospital_info') {
      return Container(
        margin: EdgeInsets.all(padMargin),
        decoration: BoxDecoration(
          color: _bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFBFDBFE)),
        ),
        clipBehavior: Clip.antiAlias,
        child: const HospitalInfoScreen(),
      );
    }

    if (_activeView == 'address') {
      return _buildAddressPanel(tier: tier);
    }

    if (_activeView == 'creator') {
      return _buildCreatorPanel(tier: tier);
    }

    if (_messages.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(compact ? 14 : 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHospitalLogo(
                size: switch (tier) {
                  _ScreenTier.compactPhone => 136,
                  _ScreenTier.mediumScreen => 190,
                  _ScreenTier.wideDesktop => 250,
                },
                highlighted: true,
              ),
              const SizedBox(height: 16),
              Text(
                _icd11SearchMode
                    ? 'ICD-11 Diseases List'
                    : 'Misrak Chora - የምስራቅ ጮራ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _bgSidebarDeep,
                  fontSize: switch (tier) {
                    _ScreenTier.compactPhone => 20,
                    _ScreenTier.mediumScreen => 25,
                    _ScreenTier.wideDesktop => 31,
                  },
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
              if (!_icd11SearchMode) ...[
                const SizedBox(height: 8),
                Text(
                  'የምስራቅ ዕዝ ደረጃ 3 ሆስፒታል — የጤና መረጃና ክሊኒካል ድጋፍ\n'
                  'Eastern Command Level 3 Hospital — Health Information and Clinical Support',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _bgSidebarDeep,
                    fontSize: compact ? 13 : 15,
                    fontWeight: FontWeight.w700,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: _quickPrompts.map((item) {
                    final mapItem = item as Map;
                    final labelText = (mapItem["label"] ?? "").toString();
                    final promptText = (mapItem["prompt"] ?? "").toString();
                    return ActionChip(
                      backgroundColor: _bgCard,
                      side: const BorderSide(color: Color(0xFF93C5FD)),
                      label: Text(
                        labelText,
                        style: TextStyle(
                          color: _bgSidebarDeep,
                          fontWeight: FontWeight.w700,
                          fontSize: compact ? 12 : 13,
                        ),
                      ),
                      onPressed: () => _sendQuery(promptText),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Container(
                  constraints: const BoxConstraints(maxWidth: 680),
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 12 : 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Text(
                    'ማሳሰቢያ፡ ይህ ስርዓት የጤና መረጃ እና የመጀመሪያ ደረጃ ድጋፍ ይሰጣል፤ የሐኪም ምርመራን አይተካም። '
                    'ከባድ ወይም የድንገተኛ ምልክቶች ካሉ ወዲያውኑ ወደ ሆስፒታል ይሂዱ።',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _textDark,
                      fontSize: compact ? 11.5 : 12.5,
                      fontWeight: FontWeight.w600,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        _buildChatWatermarkLogo(tier: tier),
        ListView.builder(
          controller: _scrollController,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 24,
            vertical: compact ? 14 : 22,
          ),
          itemCount: _messages.length + (_isLoading ? 1 : 0),
          itemBuilder: (_, index) {
            if (index == _messages.length) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStethoscopeBadge(),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: _bgAiBubble,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: _borderAiBubble,
                            width: 1.4,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                'መልስ በማዘጋጀት ላይ...',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            final msg = _messages[index] as Map;
            final sender = (msg["sender"] ?? "").toString();
            final text = (msg["text"] ?? "").toString();
            final isUser = sender == "user";

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: isUser
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isUser) ...[
                    _buildStethoscopeBadge(),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(20),
                          topRight: const Radius.circular(20),
                          bottomLeft: Radius.circular(isUser ? 20 : 6),
                          bottomRight: Radius.circular(isUser ? 6 : 20),
                        ),
                        onTap: () => _showMessageOptions(index),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: compact ? 14 : 18,
                            vertical: compact ? 11 : 14,
                          ),
                          constraints: BoxConstraints(
                            maxWidth: compact ? 290 : 700,
                          ),
                          decoration: BoxDecoration(
                            color: isUser ? _bgUserBubble : _bgAiBubble,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(20),
                              topRight: const Radius.circular(20),
                              bottomLeft: Radius.circular(isUser ? 20 : 6),
                              bottomRight: Radius.circular(isUser ? 6 : 20),
                            ),
                            border: Border.all(
                              color: isUser
                                  ? const Color(0xFF1E3A8A)
                                  : _borderAiBubble,
                              width: 1.4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.14),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: SelectableText(
                            text,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: compact ? 13.5 : 14.5,
                              fontWeight: FontWeight.w500,
                              height: 1.55,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (isUser) ...[const SizedBox(width: 8), _buildUserBadge()],
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildIcd11SuggestionBar({required _ScreenTier tier}) {
    if (!_icd11SearchMode || _icd11Suggestions.isEmpty) {
      return const SizedBox.shrink();
    }
    final bool compact = tier == _ScreenTier.compactPhone;

    return Container(
      constraints: const BoxConstraints(maxWidth: 780, maxHeight: 320),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF93C5FD), width: 1.3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: _icd11Suggestions.length,
        separatorBuilder: (_, _) =>
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
        itemBuilder: (_, idx) {
          final item = _icd11Suggestions[idx] as Map;
          final code = (item["code"] ?? "").toString();
          final name = (item["name"] ?? "").toString();

          return ListTile(
            dense: true,
            visualDensity: VisualDensity.compact,
            leading: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Text(
                code,
                style: const TextStyle(
                  color: _accentBlue,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
            title: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _textDark,
                fontSize: compact ? 12.5 : 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            onTap: () {
              setState(() {
                _icd11Suggestions.clear();
              });
              _sendQuery(code.isNotEmpty ? code : name);
            },
          );
        },
      ),
    );
  }

  Widget _buildInputBubble({required _ScreenTier tier}) {
    if (_activeView != 'chat') {
      return const SizedBox.shrink();
    }
    final bool compact = tier == _ScreenTier.compactPhone;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 12 : 24,
        6,
        compact ? 12 : 24,
        compact ? 12 : 20,
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildIcd11SuggestionBar(tier: tier),
            Container(
              constraints: const BoxConstraints(maxWidth: 780),
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 12 : 18,
                vertical: compact ? 4 : 6,
              ),
              decoration: BoxDecoration(
                color: _bgCard,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFBFDBFE), width: 1.3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    _icd11SearchMode
                        ? Icons.qr_code_2_rounded
                        : Icons.health_and_safety_outlined,
                    color: _accentBlue,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: TextStyle(
                        color: _textDark,
                        fontSize: compact ? 14 : 15,
                      ),
                      onChanged: (val) => _updateIcd11Suggestions(val),
                      onSubmitted: (_) => _sendQuery(),
                      decoration: InputDecoration(
                        hintText: _icd11SearchMode
                            ? _ui('icd_search')
                            : _ui('ask_health_question'),
                        hintStyle: TextStyle(
                          color: _textMuted,
                          fontSize: compact ? 14 : 15,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: _bgUserBubble,
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 19,
                      ),
                      onPressed: () => _sendQuery(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final _ScreenTier tier = _tierForWidth(screenWidth);

    if (tier == _ScreenTier.compactPhone) {
      return Scaffold(
        backgroundColor: _bgMain,
        appBar: AppBar(
          backgroundColor: _bgSidebar,
          foregroundColor: Colors.white,
          elevation: 1,
          titleSpacing: 4,
          title: Row(
            children: [
              _buildHospitalLogo(size: 32),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _icd11SearchMode
                      ? 'ICD-11 Diseases List'
                      : 'Misrak Chora - የምስራቅ ጮራ',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        drawer: Builder(
          builder: (drawerCtx) =>
              Drawer(child: _buildSidebar(drawerCtx: drawerCtx)),
        ),
        body: Column(
          children: [
            Expanded(child: _buildCenterArea(tier: tier)),
            if (_activeView == 'chat') _buildInputBubble(tier: tier),
          ],
        ),
      );
    }

    final double sidebarWidth = tier == _ScreenTier.mediumScreen ? 225 : 268;

    return Scaffold(
      backgroundColor: _bgMain,
      body: Row(
        children: [
          _buildSidebar(width: sidebarWidth),
          Expanded(
            child: Column(
              children: [
                Expanded(child: _buildCenterArea(tier: tier)),
                if (_activeView == 'chat') _buildInputBubble(tier: tier),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SidebarTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Colors.white : Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(
                icon,
                size: 19,
                color: selected ? const Color(0xFF1D4ED8) : Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected ? const Color(0xFF1E293B) : Colors.white,
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
