import json

languages = [
    "አማርኛ",
    "English",
    "ትግርኛ",
    "Afaan Oromoo",
    "Afar",
    "Somali",
    "Sidaamu",
    "Afoo Wolaytta",
    "ጉራጊኛ",
    "Hadiyya",
    "Gaammotho",
    "Kambaatissata",
    "Gede'uffa",
    "ስልጥኛ",
    "Kafi Noono",
    "Dha-Anywaa",
    "Thok Naath",
    "በርታኛ",
    "ጉሙዝኛ",
    "ሀረሪኛ",
]

topics_data = [
    {
        "category": "የሰውነት አካላት ንጽጽር (ጤናማ vs በሽታ)",
        "name": "ሳንባ (Lungs)",
        "en_name": "Lungs",
        "mode": "comparison",
        "healthyPhoto": "assets/lungs_healthy.png",
        "diseasedPhoto": "assets/lungs_diseased.png",
        "healthyCaption": "ጤናማ ሳንባ (Healthy Lungs)",
        "diseasedCaption": "በሲጋራ ወይም በበሽታ የተጎዳ ሳንባ (Diseased / Damaged Lungs)",
        "intro_am": "ሳንባ በደረት ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከአየር ኦክስጅንን ወደ ደም ያስገባል፣ ካርቦን ዳይኦክሳይድን ደግሞ ከሰውነት ያስወጣል።",
        "cause_am": "የሲጋራ ጭስ፣ የአየር ብክለት፣ አቧራ/ኬሚካል፣ ባክቴሪያና ቫይረስ ኢንፌክሽኖች (እንደ ሳንባ ምች እና ሳንባ ነቀርሳ) እንዲሁም ሥር የሰደዱ የመተንፈሻ ችግሮች ሳንባን ይጎዳሉ።",
        "sym_am": "የማያቋርጥ ሳል፣ የትንፋሽ ማጠር ወይም መቆራረጥ፣ የደረት ህመም ወይም ጥብደት፣ የአክታ መብዛት ወይም ደም የቀላቀለ ሳል እና የድካም ስሜት ይታያሉ።",
        "prev_am": "ሲጋራ አለማጨስ እና ከጭስ መራቅ፣ የአካባቢና የቤት ውስጥ አየርን ንጹሕ ማድረግ፣ እጅን መታጠብና ክትባቶችን በወቅቱ መውሰድ ያስፈልጋል።",
        "after_am": "የትንፋሽ እጥረት፣ ከባድ የደረት ህመም ወይም ደም የቀላቀለ ሳል ካለ ወዲያውኑ ወደ ሆስፒታል ይሂዱ፤ የታዘዙ መድኃኒቶችንም እስኪጠናቀቁ ይውሰዱ።",
    },
    {
        "category": "የመተንፈሻ አካላት መረጃ",
        "name": "የመተንፈሻ አካላት (Respiratory Tract)",
        "en_name": "Respiratory Tract",
        "mode": "single",
        "photo": "assets/Resparatory.png",
        "photoCaption": "የመተንፈሻ አካላት አወቃቀር፣ ጉዳቶችና ጥንቃቄ (Respiratory Tract)",
        "intro_am": "የመተንፈሻ አካላት አፍንጫን፣ ጉሮሮን፣ የአየር ቧንቧን እና ሳንባን የሚያካትት ስርዓት ሲሆን አየር በሰውነት ውስጥ በነጻ እንዲዘዋወር ያደርጋል።",
        "cause_am": "የጉንፋንና የሳንባ ቫይረሶች፣ የባክቴሪያ ኢንፌክሽኖች፣ አለርጂ፣ ጭስና አቧራ የላይኛውንና የታችኛውን የመተንፈሻ አካል ያቃጥላሉ።",
        "sym_am": "ጉሮሮ መቁሰል ወይም መድረቅ፣ ሳል፣ ንፍጥ/አክታ፣ የድምጽ መለወጥ፣ ትኩሳት እና የመተንፈስ መቸገር ይከሰታሉ።",
        "prev_am": "በሳል ወይም በማስነጠስ ጊዜ አፍና አፍንጫን መሸፈን፣ እጅን ደጋግሞ መታጠብ እና አቧራና ጭስ ማስወገድ ዋና መከላከያዎች ናቸው።",
        "after_am": "በቂ ፈሳሽና እረፍት መውሰድ፤ የትንፋሽ ማጠር፣ ከፍተኛ ትኩሳት ወይም ምልክቶች እየባሱ ሲሄዱ ፈጣን የሕክምና እርዳታ ማግኘት ያስፈልጋል።",
    },
    {
        "category": "የሰውነት አካላት ንጽጽር (ጤናማ vs በሽታ)",
        "name": "ጉበት (Liver — ንጹሕ ጉበት vs በመጠጥ የተጎዳ)",
        "en_name": "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "mode": "comparison",
        "healthyPhoto": "assets/liver_healthy.png",
        "diseasedPhoto": "assets/liver_diseased.png",
        "healthyCaption": "ንጹሕ እና ጤናማ ጉበት (Healthy / Clean Liver)",
        "diseasedCaption": "በመጠጥ (አልኮል) ወይም በበሽታ የተጎዳ ጉበት (Alcohol-Damaged Liver)",
        "intro_am": "ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ ኃይል በማጠራቀም እና አስፈላጊ ፕሮቲኖችን በማምረት የሚሰራ ወሳኝ የሰውነት አካል ነው።",
        "cause_am": "የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም፣ የሄፐታይተስ ቫይረሶች (B እና C) እና ሐኪም ሳያማክሩ የሚወሰዱ አንዳንድ መድኃኒቶች ጉበትን ይጎዳሉ።",
        "sym_am": "የዓይንና የቆዳ ቢጫነት (Jaundice)፣ የሆድ እብጠት ወይም በቀኝ የላይኛው ሆድ ህመም፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ከፍተኛ ድካም ይታያሉ።",
        "prev_am": "አልኮልን ማቆም ወይም ላለመጠቀም መወሰን፣ የሄፐታይተስ ክትባት መውሰድ እና የንጽህናና የደህንነት ጥንቃቄ ማድረግ ይገባል።",
        "after_am": "አልኮልን ሙሉ በሙሉ ማቆም፣ ሐኪም ሳያማክሩ የጉበት መድኃኒቶችን ወይም ህመም ማስታገሻዎችን አለመውሰድ እና ቢጫነት ወይም እብጠት ሲታይ ወደ ሐኪም መሄድ።",
    },
    {
        "category": "የሰውነት አካላት ንጽጽር (ጤናማ vs በሽታ)",
        "name": "ኩላሊት (Kidneys — ጤናማ vs በሽታ ያጠቃው)",
        "en_name": "Kidneys (Healthy vs Diseased)",
        "mode": "comparison",
        "healthyPhoto": "assets/kidney_healthy.png",
        "diseasedPhoto": "assets/kidney_diseased.png",
        "healthyCaption": "ጤናማ ኩላሊት (Healthy Kidney)",
        "diseasedCaption": "በበሽታ ወይም በጉዳት የተጠቃ ኩላሊት (Diseased Kidney)",
        "intro_am": "ኩላሊት ከደም ውስጥ ቆሻሻና ትርፍ ውሃን በማጣራት የሰውነት ፈሳሽና የደም ግፊት ሚዛን እንዲጠበቅ የሚያደርግ ጥንድ የሰውነት አካል ነው።",
        "cause_am": "ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት፣ የስኳር በሽታ፣ ተደጋጋሚ የኩላሊት/የሽንት ኢንፌክሽን እና የረጅም ጊዜ የመድኃኒት አጠቃቀም ኩላሊትን ይጎዳሉ።",
        "sym_am": "የፊት፣ የእግር ወይም የቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት፣ የትንፋሽ ማጠር እና የማቅለሽለሽ ስሜት ይከሰታሉ።",
        "prev_am": "የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ውሃ መጠጣት፣ ጨው መቀነስ እና ያልታዘዙ መድኃኒቶችን አለመውሰድ ያስፈልጋል።",
        "after_am": "የኩላሊትና የሽንት ምርመራ ማድረግ፣ የደም ግፊትና የስኳር መድኃኒቶችን በአግባቡ መውሰድ እና የእብጠት ወይም የሽንት ለውጥ ሲታይ ሐኪም ማማከር።",
    },
    {
        "category": "በሲጋራ ምክንያት የሚመጡ በሽታዎች",
        "name": "የሲጋራ ጉዳቶች (Smoking-Related Diseases)",
        "en_name": "Smoking-Related Diseases",
        "mode": "single",
        "photo": "assets/Smoking-Related Diseases.png",
        "photoCaption": "የሲጋራ ማጨስ በሰውነት ላይ የሚያስከትለው ጉዳት (Smoking-Related Diseases)",
        "intro_am": "ሲጋራ ማጨስ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት በማስገባት ሳንባን፣ ልብን፣ የደም ስሮችን እና ሌሎች አካላትን ይጎዳል።",
        "cause_am": "ቀጥተኛ የሲጋራ/ትምባሆ ማጨስ እንዲሁም በሌሎች ሰዎች የሚጨስን ጭስ መተንፈስ (second-hand smoke) ዋና መንስኤ ናቸው።",
        "sym_am": "የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የደረት ህመም፣ የአቅም ማነስ እና ተደጋጋሚ የሳንባና የመተንፈሻ ችግሮች ይታያሉ።",
        "prev_am": "ሲጋራና ትምባሆን ሙሉ በሙሉ አለመጠቀም እና ከጭስ የተጠበቀ አካባቢ መፍጠር ዋነኛ መከላከያ ነው።",
        "after_am": "ሲጋራን ሙሉ በሙሉ ማቆም (በማንኛውም እድሜ ማቆም ጉዳትን ይቀንሳል)፣ የሳንባና የልብ ምርመራ ማድረግ እና ሐኪም ማማከር።",
    },
    {
        "category": "በመጠጥ (አልኮል) ምክንያት የሚመጡ በሽታዎች",
        "name": "የአልኮል / የመጠጥ ጉዳቶች (Alcohol-Related Diseases)",
        "en_name": "Alcohol-Related Diseases",
        "mode": "single",
        "photo": "assets/Alcohol-Related Diseases.png",
        "photoCaption": "የአልኮል (መጠጥ) አጠቃቀም በሰውነት ላይ የሚያስከትለው ተጽዕኖ (Alcohol-Related Diseases)",
        "intro_am": "የአልኮል መጠጥ ከመጠን በላይ ወይም አዘውትሮ መጠቀም በጉበት፣ በአንጎል፣ በልብ፣ በጨጓራ እና በማህበራዊና ስነ-ልቦናዊ ጤንነት ላይ ከባድ ጉዳት ያስከትላል።",
        "cause_am": "ከፍተኛ መጠን ያለው አልኮል በአጭር ወይም በረጅም ጊዜ መጠጣት፣ ባዶ ሆድ መጠጣት እና ጥገኝነት (dependence) ዋና ምክንያቶች ናቸው።",
        "sym_am": "የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍና የማስታወስ ችግር እንዲሁም የባህሪ ለውጥ ይታያሉ።",
        "prev_am": "አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ እና አደገኛ ሁኔታዎችን (እንደ መኪና ማሽከርከር) ማስወገድ ያስፈልጋል።",
        "after_am": "አልኮልን ማቆም ወይም ቀስ በቀስ በባለሙያ እገዛ ማቆም፣ የጉበትና የጨጓራ ምርመራ ማድረግ እና ሐኪም ማማከር።",
    },
    {
        "category": "በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች",
        "name": "በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs)",
        "en_name": "Sexually Transmitted Infections (STIs)",
        "mode": "single",
        "photo": "assets/STI.png",
        "photoCaption": "በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች ጉዳቶችና ጥንቃቄ (STIs)",
        "intro_am": "በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ የባክቴሪያ፣ የቫይረስ ወይም የጥገኛ ኢንፌክሽኖች ናቸው።",
        "cause_am": "ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ የግብረ ሥጋ አጋሮች መኖር እና የተበከለ ደም ወይም መርፌ መጋራት ዋና መንስኤዎች ናቸው።",
        "sym_am": "ያልተለመደ ፈሳሽ መፍሰስ፣ በብልት አካባቢ ቁስለት/ሽፍታ/ማሳከክ፣ የሽንት ማቃጠል ወይም ህመም፣ እና በአንዳንድ ሁኔታዎች ምንም ምልክት ሳይታይ መቆየት ይችላል።",
        "prev_am": "ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራ ማድረግ ዋና መከላከያዎች ናቸው።",
        "after_am": "ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፣ ሕክምና እስኪጠናቀቅ ጥንቃቄ ማድረግ እና የቅርብ ግንኙነት ያለውን ሰው (partner) ማሳከም።",
    },
    {
        "category": "ተላላፊ ኢንፌክሽን እና ትኩሳት",
        "name": "ትኩሳት እና ኢንፌክሽን (Fever & Infection)",
        "en_name": "Fever & Infection",
        "mode": "single",
        "photo": "assets/fever & Infection.png",
        "photoCaption": "ትኩሳት እና ኢንፌክሽን ምልክቶችና ጥንቃቄ (Fever & Infection)",
        "intro_am": "ትኩሳት የሰውነት ሙቀት ከመደበኛው በላይ መጨመር ሲሆን አብዛኛውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።",
        "cause_am": "የመተንፈሻ አካላት ኢንፌክሽን፣ ወባ፣ የሆድ/የሽንት ኢንፌክሽን፣ የቆዳ ቁስል ኢንፌክሽን እና ሌሎች ተላላፊ በሽታዎች ትኩሳት ያስከትላሉ።",
        "sym_am": "የሰውነት ሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ድካምና ህመም፣ እና ላብ ይታያሉ።",
        "prev_am": "ንጹሕ ውሃ መጠጣትና ምግብን በደንብ ማብሰል፣ እጅን መታጠብ፣ የወባ ትንኝ መከላከያ መጠቀም እና ክትባቶችን መውሰድ ያስፈልጋል።",
        "after_am": "ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ፣ የትንፋሽ ማጠር ወይም የቆዳ ሽፍታ ካለ ወዲያውኑ ወደ ጤና ተቋም መሄድ።",
    },
    {
        "category": "ሥር የሰደድ የደም ሥር በሽታ",
        "name": "የደም ግፊት (Hypertension)",
        "en_name": "Hypertension",
        "mode": "single",
        "photo": "assets/Hypertension.png",
        "photoCaption": "ከፍተኛ የደም ግፊት እና መከላከያ (Hypertension)",
        "intro_am": "የደም ግፊት ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሁኔታ ሲሆን በልብ፣ በአንጎል፣ በኩላሊትና በዓይን ላይ ጉዳት ያስከትላል።",
        "cause_am": "ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም የቤተሰብ ታሪክ ተጽዕኖ አላቸው።",
        "sym_am": "ብዙውን ጊዜ በመጀመሪያ ደረጃ ምንም ምልክት ላይኖረው ይችላል፤ በቆየ ወይም በከፍተኛ ግፊት ጊዜ ራስ ምታት፣ የራስ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል።",
        "prev_am": "ጨው መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ እና የደም ግፊትን በየጊዜው መለካት ያስፈልጋል።",
        "after_am": "በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)፣ የአኗኗር ዘይቤ ማስተካከል እና ከባድ ራስ ምታት ወይም የደረት ህመም ካለ አስቸኳይ እርዳታ ማግኘት።",
    },
    {
        "category": "ሥር የሰደድ የሜታቦሊዝም በሽታ",
        "name": "የስኳር በሽታ (Diabetes Mellitus)",
        "en_name": "Diabetes Mellitus",
        "mode": "single",
        "photo": "assets/diabetes.png",
        "photoCaption": "የስኳር በሽታ ምልክቶችና ቁጥጥር (Diabetes Mellitus)",
        "intro_am": "የስኳር በሽታ ሰውነት ኢንሱሊን በበቂ ሁኔታ ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።",
        "cause_am": "የዘር/የቤተሰብ ተጽዕኖ፣ ከመጠን በላይ ውፍረት፣ የአካል እንቅስቃሴ ማነስ እና የአመጋገብ ልማድ ለType 2 የስኳር በሽታ መጋለጥን ይጨምራሉ።",
        "sym_am": "የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ የረሃብ ስሜት ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ።",
        "prev_am": "ጤናማ ክብደት መጠበቅ፣ የተመጣጠነ ምግብ መመገብ፣ የአካል እንቅስቃሴ ማድረግ እና የደም ስኳር መጠንን መመርመር ይረዳል።",
        "after_am": "የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
    },
    {
        "category": "ድንገተኛ የነርቭና የጭንቅላት ሁኔታ",
        "name": "የጭንቅላት ደም መፍሰስ (Brain Bleed / Hemorrhage)",
        "en_name": "Brain Bleed / Hemorrhage",
        "mode": "single",
        "photo": "assets/Brain Bleed.png",
        "photoCaption": "የጭንቅላት ደም መፍሰስ እና የድንገተኛ ምልክቶች (Brain Bleed / Hemorrhage)",
        "intro_am": "የጭንቅላት ደም መፍሰስ (Intracranial Hemorrhage) በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ቲሹ ወይም ዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ነው።",
        "cause_am": "ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት፣ በጭንቅላት ላይ የሚደርስ ድንገተኛ አደጋ/ውድቀት፣ የደም ስር እብጠት/ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች መንስኤ ሊሆኑ ይችላሉ።",
        "sym_am": "ድንገተኛና በጣም ከባድ ራስ ምታት፣ ማስታወክ፣ የንቃተ ህሊና መቀነስ ወይም ራስን መሳት፣ የፊት/የእጅ/የእግር ድክመት ወይም መዛል፣ የንግግር ወይም የእይታ ችግር ይከሰታሉ።",
        "prev_am": "የደም ግፊትን በየጊዜው መቆጣጠር፣ የራስ መከላከያ (helmet/seatbelt) መጠቀም እና የመውደቅና የአደጋ ስጋቶችን መቀነስ ያስፈልጋል።",
        "after_am": "ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል መውሰድ፣ ታማሚውን ብቻውን አለመተው እና በሐኪም ሳይታዘዝ መድኃኒት ወይም ምግብ/ፈሳሽ በግዳጅ አለመስጠት።",
    },
    {
        "category": "ድንገተኛ የልብ ሁኔታ",
        "name": "የልብ ስራ ማቆም (Cardiac Arrest)",
        "en_name": "Cardiac Arrest",
        "mode": "single",
        "photo": "assets/cardiac-arrest.png",
        "photoCaption": "የልብ ስራ ማቆም እና አስቸኳይ እርዳታ (Cardiac Arrest)",
        "intro_am": "የልብ ስራ ማቆም (Cardiac Arrest) ልብ ደም የመርገጥ ስራውን በድንገት የሚያቆምበት እጅግ አስቸኳይ የሕክምና ድንገተኛ ሁኔታ ሲሆን በደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።",
        "cause_am": "የልብ ድካም/የደም ስር መዘጋት (Coronary artery disease)፣ ከባድ የልብ ምት መዛባት፣ የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም የኤሌክትሪክ/አደጋ ሁኔታዎች ሊያስከትሉት ይችላሉ።",
        "sym_am": "ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ ወይም በጣም መዛባት፣ እና የልብ ምት/pulse አለመገኘት በፍጥነት ይታያሉ።",
        "prev_am": "የልብ ጤናን መጠበቅ፣ የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፣ ሲጋራ ማቆም እና የCPR የመጀመሪያ እርዳታ እውቀት ማዳበር ያስፈልጋል።",
        "after_am": "ወዲያውኑ የድንገተኛ ሕክምና እርዳታ መጥራት፣ የሰለጠነ የመጀመሪያ እርዳታ/CPR በፍጥነት መጀመር እና ወደ ሆስፒታል ማድረስ።",
    },
]

headers_map = {
    "ትግርኛ": ("1. መእተዊን ትርጉምን", "2. መንገዲ ምትሕልላፍን ምኽንያታትን", "3. ምልክታትን ሳዕቤናትን", "4. ምክልኻል", "5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?"),
    "Afaan Oromoo": ("1. Seensa fi Maalummaa", "2. Karaa Daddarbaa fi Sababoota", "3. Mallattoolee fi Rakkoolee", "4. Ittisa", "5. Erga Qabamnee Maal Godhuu Qabna?"),
    "Afar": ("1. Ayroorih Xaylo", "2. Geytimta Kee Sababoota", "3. Malaalah Kee Umaane", "4. Waariso", "5. Kulli Geytimte Way Maay Abna?"),
    "Somali": ("1. Hordhac iyo Macnaha", "2. Sida uu u Gudbo iyo Sababaha", "3. Calaamadaha iyo Dhibaatooyinka", "4. Ka-hortagga", "5. Maxaa la Sameeyaa Marka la Qaado?"),
    "Sidaamu": ("1. Egoo nna Horo", "2. Sai Danna nna Korkaata", "3. Malaatanna Qarra", "4. Agaroosha", "5. Amadamme Horo Ma Assa Hasiranno?"),
    "Afoo Wolaytta": ("1. Geeshshaanne Birshsha", "2. Aadhdho Ogiyaanne Gaasota", "3. Malaatatanne Metota", "4. Naagiyoogaa", "5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?"),
    "ጉራጊኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
    "Hadiyya": ("1. Xaafammi nna Hooro", "2. Higgi nna Korkaata", "3. Malaatta nna Qarra", "4. Agariishsha", "5. Qabammi Horo Ma'e Loosammatta?"),
    "Gaammotho": ("1. Dohuwaanne Birshsha", "2. Aadhdho Ogiyaanne Gaasota", "3. Malaatatanne Metota", "4. Naagiyoogaa", "5. Oyqettiyoogaappe Guuye Aysso Oottana Besii?"),
    "Kambaatissata": ("1. Xaafammi nna Hooro", "2. Higgi nna Korkaata", "3. Malaatta nna Qarra", "4. Agariishsha", "5. Qabammi Horo Ma'e Loosammatta?"),
    "Gede'uffa": ("1. Seensa nna Maalummaa", "2. Karaa Daddarbaa nna Sababoota", "3. Mallattoolee nna Rakkoolee", "4. Ittisa", "5. Erga Qabamnee Maal Godhuu Qabna?"),
    "ስልጥኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
    "Kafi Noono": ("1. Macciishsha nna Birshsha", "2. Haa'o Ogiyaa nna Gaasota", "3. Malaataa nna Metota", "4. Naagiishsha", "5. Oyqettihon Guuye Aysso Oottiyo Besse?"),
    "Dha-Anywaa": ("1. Kwinyo kede Tiye", "2. Yo Ma Cwalo kede Kelo", "3. Nyutho kede Peco", "4. Gwoko", "5. Ka Omak Ngo Ma Timo?"),
    "Thok Naath": ("1. Cok Teke kede Ti\u00eb\u0308t", "2. Dh\u0254\u0308l Bu\u0254\u0303\u0254\u0303th kede G\u0254\u0303\u0303r", "3. Nyuthni kede Ji\u00eb\u0303\u0303n", "4. Gw\u0254\u0303\u0303k", "5. N\u00eb\u0303m\u00eb\u0303 C\u00e4 M\u00e4\u00e4k Ng\u0254\u0303\u0303 B\u00e4 Tim?"),
    "በርታኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
    "ጉሙዝኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
    "ሀረሪኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
}

def build_full_am_guide(t: dict) -> str:
    return (
        f"1. መግቢያና ምንነት\n• {t['intro_am']}\n\n"
        f"2. የሚተላለፍበት መንገድና ምክንያት\n• {t['cause_am']}\n\n"
        f"3. ምልክቶችና ችግሮች\n• {t['sym_am']}\n\n"
        f"4. መከላከያ\n• {t['prev_am']}\n\n"
        f"5. ከተያዙ በኋላ ምን ይደረጋል?\n• {t['after_am']}"
    )

def build_localized_pair(lang: str, t: dict, am_guide: str) -> tuple[str, str]:
    en_t = t["en_name"]
    if lang == "አማርኛ":
        return t["name"], am_guide
    if lang == "English":
        en_guide = (
            f"1. Introduction & Overview — {en_t}\n• {t['intro_am']}\n\n"
            f"2. Transmission & Causes\n• {t['cause_am']}\n\n"
            f"3. Symptoms & Complications\n• {t['sym_am']}\n\n"
            f"4. Prevention\n• {t['prev_am']}\n\n"
            f"5. What to Do After Exposure / Diagnosis\n• {t['after_am']}"
        )
        return en_t, en_guide

    h1, h2, h3, h4, h5 = headers_map.get(
        lang,
        ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
    )
    loc_title = f"{en_t} ({lang})"
    loc_guide = (
        f"{h1} — {loc_title}\n• {t['intro_am']}\n\n"
        f"{h2}\n• {t['cause_am']}\n\n"
        f"{h3}\n• {t['sym_am']}\n\n"
        f"{h4}\n• {t['prev_am']}\n\n"
        f"{h5}\n• {t['after_am']}"
    )
    return loc_title, loc_guide

dart_items = []
for t in topics_data:
    am_guide = build_full_am_guide(t)
    trans_map = {}
    for lang in languages:
        l_name, l_guide = build_localized_pair(lang, t, am_guide)
        trans_map[lang] = {"name": l_name, "guide": l_guide}

    entry_lines = [
        f'    "category": {json.dumps(t["category"], ensure_ascii=False)},',
        f'    "name": {json.dumps(t["name"], ensure_ascii=False)},',
        f'    "mode": {json.dumps(t["mode"], ensure_ascii=False)},',
    ]
    for k in ["healthyPhoto", "diseasedPhoto", "healthyCaption", "diseasedCaption", "photo", "photoCaption"]:
        if t.get(k):
            entry_lines.append(f'    "{k}": {json.dumps(t[k], ensure_ascii=False)},')
    entry_lines.append(f'    "guide": {json.dumps(am_guide, ensure_ascii=False)},')

    trans_json = json.dumps(trans_map, ensure_ascii=False, indent=6)
    trans_indented = "\n".join("    " + ln for ln in trans_json.splitlines())
    entry_lines.append(f'    "translations": {trans_indented},')

    dart_items.append("  {\n" + "\n".join(entry_lines) + "\n  }")

new_list_body = "[\n" + ",\n".join(dart_items) + "\n];"

for path in ["lib/main.dart", "lib/screens/web_chat_screen.dart"]:
    with open(path, "r", encoding="utf-8") as f:
        text = f.read()

    m_pos = text.find("kOfflineMedicalTopics")
    if m_pos == -1:
        print("NO kOfflineMedicalTopics IN:", path)
        continue
    eq_pos = text.find("=", m_pos)
    list_start = text.find("[", eq_pos)
    list_end = text.find("];", list_start)
    if list_start == -1 or list_end == -1:
        print("BOUNDS NOT FOUND IN:", path)
        continue

    updated = text[:list_start] + new_list_body + text[list_end + 2 :]
    with open(path, "w", encoding="utf-8") as f:
        f.write(updated)
    print("RESTORED FULL 12 TOPICS + 20 LANGS IN:", path)
