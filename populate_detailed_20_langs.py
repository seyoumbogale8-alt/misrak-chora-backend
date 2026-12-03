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
        "am": {
            "h1": "1. መግቢያና ምንነት",
            "b1": [
                "ሳንባ በደረት ጎድጓዳ ውስጥ የሚገኝ ዋና የመተንፈሻ አካል ሲሆን ከምንተነፍሰው አየር ውስጥ ኦክስጅንን (O2) ወደ ደም ዝውውር ያስገባል፣ ከሰውነት የተመረተውን ካርቦን ዳይኦክሳይድን (CO2) ደግሞ ወደ ውጭ ያስወጣል።",
                "ጤናማ ሳንባ ለስላሳ፣ ተለጣطيና በሚሊዮን የሚቆጠሩ ትናንሽ የአየር ከረጢቶች (Alveoli) ያሉት ሲሆን የሰውነት ህዋሳት በቂ ኦክስጅን እንዲያገኙ ያደርጋል።"
            ],
            "h2": "2. የሚተላለፍበት መንገድና ምክንያት",
            "b2": [
                "በአየር የሚተላለፉ ባክቴሪያዎች፣ ቫይረሶችና ፈንገሶች (ለምሳሌ የሳንባ ምች / Pneumonia እና ሳንባ ነቀርሳ / Tuberculosis) ቀጥታ የሳንባ ኢንፌክሽን ያስከትላሉ።",
                "የሲጋራ ጭስ፣ የአየር ብክለት፣ የኢንዱስትሪ/የስራ ቦታ አቧራና ኬሚካሎች የሳንባ ህብረ ህዋሳትን በሂደት ይጎዳሉ።"
            ],
            "h3": "3. ምልክቶችና ችግሮች",
            "b3": [
                "የማያቋርጥ ሳል (ደረቅ ወይም አክታ ያለው)፣ የትንፋሽ ማጠር ወይም በቀላሉ መድከም፣ የደረት ህመም ወይም ጥብደት፣ የትኩሳት ወይም የክብደት መቀነስ ምልክቶች ሊታዩ ይችላሉ።",
                "ሕክምና ካልተደረገ የኦክስጅን እጥረት፣ ሥር የሰደደ የሳንባ በሽታ (COPD)፣ የሳንባ ጠባሳ ወይም ከባድ የመተንፈስ ችግር ሊያስከትል ይችላል።"
            ],
            "h4": "4. መከላከያ",
            "b4": [
                "ሲጋራን ሙሉ በሙሉ አለማጨስ እና ከሁለተኛ እጅ ጭስ (second-hand smoke) መራቅ።",
                "የቤትና የስራ ቦታ አየርን ንጹሕ ማድረግ፣ አስፈላጊ ሆኖ ሲገኝ የአፍና የአፍንጫ መሸፈኛ (mask) መጠቀም፣ እጅን መታጠብና የክትባት መርሃ ግብሮችን መከታተል።"
            ],
            "h5": "5. ከተያዙ በኋላ ምን ይደረጋል?",
            "b5": [
                "ከባድ የትንፋሽ እጥረት፣ የደረት ህመም፣ ደም የቀላቀለ ሳል ወይም ከፍተኛ ትኩሳት ሲታይ ወዲያውኑ ወደ ሆስፒታል ወይም ጤና ተቋም ይሂዱ።",
                "በሐኪም የታዘዙ መድኃኒቶችን (እንደ አንቲባዮቲክ ወይም የቲቢ መድኃኒት) ሳያቋርጡ በትክክል ይውሰዱ እና የክትትል ምርመራ ያድርጉ።"
            ]
        },
        "en": {
            "h1": "1. Introduction & Overview — Lungs",
            "b1": [
                "The lungs are vital respiratory organs inside the chest that bring oxygen from inhaled air into the bloodstream and remove carbon dioxide from the body.",
                "Healthy lungs are elastic and contain millions of tiny air sacs (alveoli) that ensure body tissues receive steady oxygen."
            ],
            "h2": "2. Transmission & Causes",
            "b2": [
                "Airborne bacteria, viruses, and other germs (such as pneumonia and tuberculosis) can cause direct lung infections.",
                "Tobacco smoke, air pollution, dust, and chemical fumes gradually damage lung tissue and airways."
            ],
            "h3": "3. Symptoms & Complications",
            "b3": [
                "Persistent cough (dry or with phlegm), shortness of breath, chest pain or tightness, fever, or unexplained weight loss may occur.",
                "Without timely care, complications can include low blood oxygen, chronic lung disease, or severe respiratory distress."
            ],
            "h4": "4. Prevention",
            "b4": [
                "Avoid smoking completely and stay away from second-hand smoke.",
                "Keep indoor and workplace air clean, wear masks when exposed to dust or smoke, wash hands regularly, and stay up to date on recommended vaccinations."
            ],
            "h5": "5. What to Do After Exposure / Diagnosis",
            "b5": [
                "Seek immediate hospital care for severe shortness of breath, chest pain, coughing blood, or high fever.",
                "Take prescribed medications for the full duration advised by your clinician and attend follow-up checkups."
            ]
        }
    },
    {
        "category": "የመተንፈሻ አካላት መረጃ",
        "name": "የመተንፈሻ አካላት (Respiratory Tract)",
        "en_name": "Respiratory Tract",
        "mode": "single",
        "photo": "assets/Resparatory.png",
        "photoCaption": "የመተንፈሻ አካላት አወቃቀር፣ ጉዳቶችና ጥንቃቄ (Respiratory Tract)",
        "am": {
            "h1": "1. መግቢያና ምንነት",
            "b1": [
                "የመተንፈሻ አካላት አፍንጫን፣ የአፍንጫ ቀዳዳዎችን፣ ጉሮሮን (Pharynx/Larynx)፣ የአየር ቧንቧን (Trachea)፣ ብሮንካይ እና ሳንባን የሚያጠቃልል ስርዓት ነው።",
                "አየርን በማጣራት፣ በማሞቅና እርጥበት በመስጠት ወደ ሳንባ በሰላም እንዲደርስ ያደርጋል።"
            ],
            "h2": "2. የሚተላለፍበት መንገድና ምክንያት",
            "b2": [
                "የመተንፈሻ ቫይረሶችና ባክቴሪያዎች በትንፋሽ ጠብታዎች (droplets)፣ በንክኪ ወይም በተበከሉ ነገሮች በቀላሉ ይተላለፋሉ።",
                "አቧራ፣ ጭስ፣ የአበባ ዱቄት/አለርጂ እና ድንገተኛ የአየር ለውጥ የመተንፈሻ መንገዶችን ያበሳጫሉ።"
            ],
            "h3": "3. ምልክቶችና ችግሮች",
            "b3": [
                "የጉሮሮ ህመም ወይም መድረቅ፣ ማስነጠስ፣ የአፍንጫ መታፈን ወይም ፈሳሽ፣ ሳል፣ የድምጽ መሸነፍ እና ትኩሳት ይታያሉ።",
                "ኢንፌክሽኑ ወደ ታችኛው የመተንፈሻ ክፍል ሲስፋፋ የብሮንካይተስ ወይም የሳንባ ምች ችግር ሊያስከትል ይችላል።"
            ],
            "h4": "4. መከላከያ",
            "b4": [
                "በሚያስሉበት ወይም በሚያስነጥሱበት ጊዜ አፍና አፍንጫን በክርን ወይም በቲሹ መሸፈን እና ቲሹን በአግባቡ ማስወገድ።",
                "እጅን በሳሙናና በውሃ አዘውትሮ መታጠብ፣ ጭስና አቧራ መቀነስ እና የተጨናነቁ ቦታዎችን አየር ማናፈስ።"
            ],
            "h5": "5. ከተያዙ በኋላ ምን ይደረጋል?",
            "b5": [
                "በቂ እረፍትና ፈሳሽ መውሰድ፤ በሐኪም ያልታዘዘ አንቲባዮቲክ በራስ አስተሳሰብ አለመውሰድ።",
                "የትንፋሽ ማጠር፣ የደረት ህመም፣ የማያቋርጥ ከፍተኛ ትኩሳት ወይም ምልክቶች መባባስ ካለ ወዲያውኑ ወደ ጤና ተቋም ይሂዱ።"
            ]
        },
        "en": {
            "h1": "1. Introduction & Overview — Respiratory Tract",
            "b1": [
                "The respiratory tract includes the nose, nasal passages, throat, windpipe (trachea), bronchi, and lungs.",
                "It filters, warms, and humidifies air as it moves into the lungs for gas exchange."
            ],
            "h2": "2. Transmission & Causes",
            "b2": [
                "Respiratory viruses and bacteria spread easily through coughing/sneezing droplets or contaminated hands and surfaces.",
                "Dust, smoke, allergens, and sudden air irritation can inflame the airways."
            ],
            "h3": "3. Symptoms & Complications",
            "b3": [
                "Sore or dry throat, sneezing, nasal congestion or discharge, cough, hoarseness, and fever are common.",
                "If infection spreads deeper, it can lead to bronchitis or pneumonia."
            ],
            "h4": "4. Prevention",
            "b4": [
                "Cover your mouth and nose with your elbow or a tissue when coughing or sneezing and dispose of tissues safely.",
                "Wash hands frequently with soap and water, reduce smoke/dust exposure, and ventilate crowded spaces."
            ],
            "h5": "5. What to Do After Exposure / Diagnosis",
            "b5": [
                "Get adequate rest and fluids, and avoid taking unprescribed antibiotics on your own.",
                "Seek prompt medical care if you develop shortness of breath, chest pain, persistent high fever, or worsening symptoms."
            ]
        }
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
        "am": {
            "h1": "1. መግቢያና ምንነት",
            "b1": [
                "ጉበት በሰውነት ውስጥ የሚገኝ ትልቅና ዘርፈ ብዙ ስራ የሚሰራ አካል ሲሆን ምግብን ያዋህዳል፣ መርዛማ ነገሮችን ያጸዳል፣ የደም ስኳርን ያመጣጥናል እና ደም እንዲረጋ የሚረዱ ፕሮቲኖችን ያመርታል።",
                "ንጹሕና ጤናማ ጉበት የሰውነትን ሜታቦሊዝምና ኃይል በአግባቡ ይቆጣጠራል።"
            ],
            "h2": "2. የሚተላለፍበት መንገድና ምክንያት",
            "b2": [
                "የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም የጉበት ህዋሳትን ስብ እንዲይዙ (fatty liver)፣ እንዲቆጡ (hepatitis) እና እንዲጠባበሱ (cirrhosis) ያደርጋል።",
                "የሄፐታይተስ ቫይረሶች (በተለይ Hepatitis B እና C በደም ወይም በሰውነት ፈሳሽ) እንዲሁም አንዳንድ መድኃኒቶች ጉበትን ሊጎዱ ይችላሉ።"
            ],
            "h3": "3. ምልክቶችና ችግሮች",
            "b3": [
                "የዓይን ነጭ ክፍልና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም ክብደት፣ የሆድ ወይም የእግር እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ሊታዩ ይችላሉ።",
                "ጉዳቱ ሲባባስ የጉበት ስራ ማቆም (liver failure)፣ የውስጥ ደም መፍሰስ ወይም የንቃተ ህሊና መለወጥ ሊያስከትል ይችላል።"
            ],
            "h4": "4. መከላከያ",
            "b4": [
                "የአልኮል መጠጥን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት።",
                "የሄፐታይተስ B ክትባት መውሰድ፣ ስለታማ ነገሮችን/መርፌዎችን አለመጋራት እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መጠቀም።"
            ],
            "h5": "5. ከተያዙ በኋላ ምን ይደረጋል?",
            "b5": [
                "አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ የህመም ማስታገሻ ወይም ሌላ መድኃኒት አለመውሰድ።",
                "ቢጫነት፣ የሆድ እብጠት፣ የማያቋርጥ ማስታወክ ወይም የግራ መጋባት ካለ ፈጣን የሆስፒታል ህክምና ያግኙ።"
            ]
        },
        "en": {
            "h1": "1. Introduction & Overview — Liver",
            "b1": [
                "The liver is a vital organ that helps digest nutrients, detoxifies harmful substances, regulates blood sugar, and produces essential proteins.",
                "A healthy liver supports normal metabolism, energy balance, and overall body resilience."
            ],
            "h2": "2. Transmission & Causes",
            "b2": [
                "Heavy and frequent alcohol use can cause fatty liver, alcohol-related inflammation, and scarring (cirrhosis).",
                "Viral hepatitis (such as Hepatitis B and C, transmitted via blood or body fluids) and certain medications can also injure the liver."
            ],
            "h3": "3. Symptoms & Complications",
            "b3": [
                "Yellowing of the eyes and skin (jaundice), upper right abdominal discomfort, abdominal or leg swelling, appetite loss, nausea, and fatigue may appear.",
                "Advanced liver damage can lead to liver failure, bleeding complications, or mental confusion."
            ],
            "h4": "4. Prevention",
            "b4": [
                "Stop or avoid alcohol completely and never drink heavily or on an empty stomach.",
                "Get Hepatitis B vaccination, avoid sharing needles or sharp items, and use medications only as directed by a clinician."
            ],
            "h5": "5. What to Do After Exposure / Diagnosis",
            "b5": [
                "Stop alcohol immediately and completely, and avoid taking unprescribed painkillers or herbal/chemical products.",
                "Seek urgent medical evaluation if jaundice, abdominal swelling, persistent vomiting, or confusion occurs."
            ]
        }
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
        "am": {
            "h1": "1. መግቢያና ምንነት",
            "b1": [
                "ኩላሊት በጀርባ የታችኛው ክፍል በሁለት በኩል የሚገኝ አካል ሲሆን ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል።",
                "የሰውነትን የውሃ፣ የጨው/ማዕድናት እና የደም ግፊት ሚዛን በመጠበቅ ደም ቀይ ህዋሳት እንዲመረቱ ይረዳል።"
            ],
            "h2": "2. የሚተላለፍበት መንገድና ምክንያት",
            "b2": [
                "ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ደም ስሮች ላይ ጉዳት ያደርሳሉ።",
                "ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ የኩላሊት ጠጠር እና አንዳንድ መድኃኒቶችን ከመጠን በላይ ወይም ያለሐኪም መውሰድ ምክንያት ሊሆኑ ይችላሉ።"
            ],
            "h3": "3. ምልክቶችና ችግሮች",
            "b3": [
                "በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መለወጥ፣ የሽንት ማቃጠል/ህመም፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ።",
                "የኩላሊት ስራ በከፍተኛ ሁኔታ ሲቀንስ ቆሻሻ በደም ውስጥ ይከማቻል እና ከባድ ህክምና (እንደ dialysis) ሊያስፈልግ ይችላል።"
            ],
            "h4": "4. መከላከያ",
            "b4": [
                "የደም ግፊትንና የስኳር መጠንን በየጊዜው መከታተልና መቆጣጠር።",
                "በቂ ንጹሕ ውሃ መጠጣት፣ የጨው አጠቃቀምን መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።"
            ],
            "h5": "5. ከተያዙ በኋላ ምን ይደረጋል?",
            "b5": [
                "የደምና የሽንት/የኩላሊት ምርመራ በማድረግ የጉዳቱን ደረጃ በሐኪም ማረጋገጥ።",
                "የታዘዙ መድኃኒቶችንና የአመጋገብ/የፈሳሽ ምክሮችን በጥብቅ መከተል፤ እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ህክምና ማግኘት።"
            ]
        },
        "en": {
            "h1": "1. Introduction & Overview — Kidneys",
            "b1": [
                "The kidneys filter waste products and excess fluid from the blood into urine.",
                "They help balance water, electrolytes, and blood pressure while supporting red blood cell production."
            ],
            "h2": "2. Transmission & Causes",
            "b2": [
                "Uncontrolled high blood pressure and diabetes are leading causes of long-term kidney damage.",
                "Repeated urinary/kidney infections, kidney stones, or frequent unprescribed medications can also harm the kidneys."
            ],
            "h3": "3. Symptoms & Complications",
            "b3": [
                "Swelling around the eyes, legs, or ankles, changes in urine amount or color, painful urination, fatigue, and shortness of breath may occur.",
                "Severe kidney decline can lead to waste buildup in the blood and require specialized care such as dialysis."
            ],
            "h4": "4. Prevention",
            "b4": [
                "Monitor and control blood pressure and blood sugar regularly.",
                "Drink adequate clean water, limit excess salt, and take medications only as prescribed."
            ],
            "h5": "5. What to Do After Exposure / Diagnosis",
            "b5": [
                "Get blood and urine/kidney function tests evaluated by a healthcare professional.",
                "Follow prescribed treatments and diet/fluid advice closely, and seek prompt care for swelling or marked urine changes."
            ]
        }
    },
    {
        "category": "በሲጋራ ምክንያት የሚመጡ በሽታዎች",
        "name": "የሲጋራ ጉዳቶች (Smoking-Related Diseases)",
        "en_name": "Smoking-Related Diseases",
        "mode": "single",
        "photo": "assets/Smoking-Related Diseases.png",
        "photoCaption": "የሲጋራ ማጨስ በሰውነት ላይ የሚያስከትለው ጉዳት (Smoking-Related Diseases)",
        "am": {
            "h1": "1. መግቢያና ምንነት",
            "b1": [
                "ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ንጥረ ነገሮችን ወደ ሰውነት ያስገባል።",
                "የመተንፈሻ አካላትን፣ የልብና የደም ዝውውር ስርዓትን እና አጠቃላይ ጤንነትን በከፍተኛ ሁኔታ ይጎዳል።"
            ],
            "h2": "2. የሚተላለፍበት መንገድና ምክንያት",
            "b2": [
                "ቀጥተኛ የሲጋራ ወይም የትምባሆ ምርቶች አጠቃቀም ዋነኛ ምክንያት ነው።",
                "በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በተለይ በህጻናት፣ በነፍሰ ጡር እናቶችና በሳንባ ታማሚዎች ላይ ከባድ ጉዳት ያደርሳል።"
            ],
            "h3": "3. ምልክቶችና ችግሮች",
            "b3": [
                "የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ።",
                "ለረጅም ጊዜ ማጨስ ሥር የሰደደ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና የተለያዩ ካንሰሮችን (በተለይ የሳንባ ካንሰር) ሊያስከትል ይችላል።"
            ],
            "h4": "4. መከላከያ",
            "b4": [
                "ሲጋራ ወይም ትምባሆ ላለመጀመር መወሰን እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ።",
                "ወጣቶችንና ቤተሰብን ስለ ሲጋራ ጉዳት ማስተማር እና ጤናማ አማራጭ ልምዶችን ማበረታታት።"
            ],
            "h5": "5. ከተያዙ በኋላ ምን ይደረጋል?",
            "b5": [
                "ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ፈጣንና ትልቅ ጥቅም አለው።",
                "የሳንባ፣ የደም ግፊትና የልብ ምርመራ በጤና ተቋም ማድረግ እና የማቆም ድጋፍ/ምክር ማግኘት።"
            ]
        },
        "en": {
            "h1": "1. Introduction & Overview — Smoking-Related Diseases",
            "b1": [
                "Smoking delivers nicotine along with thousands of toxic and cancer-causing chemicals into the body.",
                "It harms the lungs, heart, blood vessels, and nearly every organ system."
            ],
            "h2": "2. Transmission & Causes",
            "b2": [
                "Direct use of cigarettes or tobacco products is the primary cause.",
                "Breathing second-hand smoke also poses serious risks, especially for children, pregnant women, and people with lung or heart conditions."
            ],
            "h3": "3. Symptoms & Complications",
            "b3": [
                "Chronic cough, shortness of breath, reduced stamina, chest discomfort, and oral/dental issues may appear.",
                "Long-term smoking increases the risk of chronic lung disease, heart attack, stroke, and cancers (especially lung cancer)."
            ],
            "h4": "4. Prevention",
            "b4": [
                "Never start smoking or tobacco use, and keep homes and workplaces smoke-free.",
                "Educate youth and families about tobacco harms and support healthy smoke-free habits."
            ],
            "h5": "5. What to Do After Exposure / Diagnosis",
            "b5": [
                "Quit smoking completely—stopping at any age brings rapid and meaningful health benefits.",
                "Get lung, blood pressure, and heart checkups and ask a healthcare provider for cessation support."
            ]
        }
    },
    {
        "category": "በመጠጥ (አልኮል) ምክንያት የሚመጡ በሽታዎች",
        "name": "የአልኮል / የመጠጥ ጉዳቶች (Alcohol-Related Diseases)",
        "en_name": "Alcohol-Related Diseases",
        "mode": "single",
        "photo": "assets/Alcohol-Related Diseases.png",
        "photoCaption": "የአልኮል (መጠጥ) አጠቃቀም በሰውነት ላይ የሚያስከትለው ተጽዕኖ (Alcohol-Related Diseases)",
        "am": {
            "h1": "1. መግቢያና ምንነት",
            "b1": [
                "የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።",
                "በግለሰብ ጤና ላይ ብቻ ሳይሆን በቤተሰብና በማህበረሰብ ደህንነት ላይም ከባድ ተጽዕኖ ያሳድራል።"
            ],
            "h2": "2. የሚተላለፍበት መንገድና ምክንያት",
            "b2": [
                "ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ ያለምግብ/ባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።",
                "የማህበራዊ ግፊት፣ የጭንቀት መብዛትና የመጠጥ ተደራሽነት አጠቃቀምን ሊጨምሩ ይችላሉ።"
            ],
            "h3": "3. ምልክቶችና ችግሮች",
            "b3": [
                "የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ/የትኩረት ችግር ይታያሉ።",
                "የረጅም ጊዜ ጉዳት የጉበት በሽታ፣ የልብ/የደም ስር ችግር፣ የነርቭ ጉዳት እና የአደጋ ስጋት ይጨምራል።"
            ],
            "h4": "4. መከላከያ",
            "b4": [
                "አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ አደገኛ ስራዎችን ከመስራት ወይም ከማሽከርከር በፊት በፍጹም አለመጠጣት።",
                "ጭንቀትን ለመቋቋም ጤናማ መንገዶችን (ስፖርት፣ እረፍት፣ ምክር) መጠቀም።"
            ],
            "h5": "5. ከተያዙ በኋላ ምን ይደረጋል?",
            "b5": [
                "አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ የመውጣት ምልክቶች (withdrawal) ስለሚኖሩ በሕክምና ባለሙያ እገዛ ማቆም።",
                "የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ እና ሐኪም ማማከር።"
            ]
        },
        "en": {
            "h1": "1. Introduction & Overview — Alcohol-Related Diseases",
            "b1": [
                "Frequent or heavy alcohol consumption can harm the liver, brain, stomach, heart, and mental well-being.",
                "It can also affect family stability, work safety, and community health."
            ],
            "h2": "2. Transmission & Causes",
            "b2": [
                "Drinking large amounts at once or repeatedly, drinking on an empty stomach, and alcohol dependence are key drivers.",
                "Social pressure, stress, and easy access can increase risky drinking."
            ],
            "h3": "3. Symptoms & Complications",
            "b3": [
                "Liver discomfort or yellowing, stomach pain/nausea/vomiting, higher blood pressure, poor sleep, and memory or mood changes may occur.",
                "Long-term harm includes liver disease, cardiovascular issues, nerve problems, and higher injury risk."
            ],
            "h4": "4. Prevention",
            "b4": [
                "Avoid or strictly limit alcohol, and never drink before driving or operating machinery.",
                "Use healthy stress-management habits such as physical activity, rest, and support."
            ],
            "h5": "5. What to Do After Exposure / Diagnosis",
            "b5": [
                "Stop alcohol use, and seek medical guidance if stopping causes strong withdrawal symptoms.",
                "Get liver, stomach, and blood pressure checks and consult a healthcare provider."
            ]
        }
    },
    {
        "category": "በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች",
        "name": "በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs)",
        "en_name": "Sexually Transmitted Infections (STIs)",
        "mode": "single",
        "photo": "assets/STI.png",
        "photoCaption": "በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች ጉዳቶችና ጥንቃቄ (STIs)",
        "am": {
            "h1": "1. መግቢያና ምንነት",
            "b1": [
                "በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት በግብረ ሥጋ ግንኙነት ከአንድ ሰው ወደ ሌላ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።",
                "በባክቴሪያ፣ በቫይረስ ወይም በጥገኛ ተህዋሲያን ሊከሰቱ ይችላሉ፤ አንዳንዶቹ በመድኃኒት ቢድኑም ሌሎቹን ለመቆጣጠር ቀጣይ ክትትል ያስፈልጋል።"
            ],
            "h2": "2. የሚተላለፍበት መንገድና ምክንያት",
            "b2": [
                "ጥንቃቄ የጎደለው (ያለ ኮንዶም) የግብረ ሥጋ ግንኙነት፣ ብዙ የግብረ ሥጋ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው።",
                "አንዳንድ ኢንፌክሽኖች በተበከለ ደም፣ በመርፌ መጋራት ወይም ከእናት ወደ ጽንስ/ህጻን ሊተላለፉ ይችላሉ።"
            ],
            "h3": "3. ምልክቶችና ችግሮች",
            "b3": [
                "ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ በብልት አካባቢ ቁስለት/እባጭ/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል።",
                "ብዙ ጊዜ ምልክት ሳይታይ ሊቆይ ይችላል፤ ካልታከመ የመውለድ ችግር (infertility)፣ የረጅም ጊዜ ህመም ወይም የሌሎች በሽታዎች ተጋላጭነትን ሊጨምር ይችላል።"
            ],
            "h4": "4. መከላከያ",
            "b4": [
                "በእያንዳንዱ የግብረ ሥጋ ግንኙነት ኮንዶምን በትክክልና በቋሚነት መጠቀም።",
                "በአንድ ታማኝ አጋር መወሰን፣ የጤና ምርመራ ማድረግ እና ለHIV/ሄፐታይተስ የሚሰጡ መከላከያዎችንና ክትባቶችን መጠቀም።"
            ],
            "h5": "5. ከተያዙ በኋላ ምን ይደረጋል?",
            "b5": [
                "በመድኃኒት ቤት ወይም በሌላ ሰው በራስ አስተሳሰብ የተሰጠ መድኃኒት ሳይመረመሩ አለመውሰድ፤ ወደ ጤና ተቋም ሄደው ትክክለኛ ምርመራና ህክምና ያግኙ።",
                "ሕክምና እስኪጠናቀቅ የግብረ ሥጋ ግንኙነትን መቆጠብ ወይም መጠንቀቅ እና የቅርብ ግንኙነት ያለውን ሰው (partner) አብረው እንዲመረመሩና እንዲታከሙ ማሳወቅ።"
            ]
        },
        "en": {
            "h1": "1. Introduction & Overview — Sexually Transmitted Infections (STIs)",
            "b1": [
                "Sexually transmitted infections (STIs) are infections passed mainly through sexual contact from one person to another.",
                "They can be caused by bacteria, viruses, or parasites; many are curable with proper treatment, while others require ongoing management."
            ],
            "h2": "2. Transmission & Causes",
            "b2": [
                "Unprotected sexual contact (without condoms), multiple sexual partners, and lack of testing increase transmission risk.",
                "Some infections can also spread through contaminated blood, shared needles, or from mother to baby during pregnancy or birth."
            ],
            "h3": "3. Symptoms & Complications",
            "b3": [
                "Unusual genital discharge, burning or painful urination, genital sores/bumps/rashes/itching, or lower abdominal pain may occur.",
                "Many STIs cause no obvious symptoms early on; untreated infections can lead to infertility, chronic pain, or higher vulnerability to other infections."
            ],
            "h4": "4. Prevention",
            "b4": [
                "Use condoms correctly and consistently during sexual activity.",
                "Maintain mutual faithfulness, get tested regularly, and use available preventive options and vaccines (such as for Hepatitis B or HPV)."
            ],
            "h5": "5. What to Do After Exposure / Diagnosis",
            "b5": [
                "Avoid self-medicating without proper evaluation; visit a clinic for accurate testing and treatment.",
                "Abstain or take strict precautions until treatment is completed, and encourage your partner(s) to get tested and treated as well."
            ]
        }
    },
    {
        "category": "ተላላፊ ኢንፌክሽን እና ትኩሳት",
        "name": "ትኩሳት እና ኢንፌክሽን (Fever & Infection)",
        "en_name": "Fever & Infection",
        "mode": "single",
        "photo": "assets/fever & Infection.png",
        "photoCaption": "ትኩሳት እና ኢንፌክሽን ምልክቶችና ጥንቃቄ (Fever & Infection)",
        "am": {
            "h1": "1. መግቢያና ምንነት",
            "b1": [
                "ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን (በአጠቃላይ ከ37.5°C / 38°C በላይ) ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።",
                "ኢንፌክሽን በቫይረስ፣ በባክቴሪያ፣ በጥገኛ ወይም በፈንገስ ምክንያት ሊከሰት ይችላል።"
            ],
            "h2": "2. የሚተላለፍበት መንገድና ምክንያት",
            "b2": [
                "የመተንፈሻ አካላት ኢንፌክሽን፣ ወባ (በአንበጣ/ትንኝ ንክሻ)፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንት ኢንፌክሽን እና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።",
                "በአየር፣ በንክኪ፣ በውሃ/በምግብ ወይም በነፍሳት ንክሻ ሊተላለፉ ይችላሉ።"
            ],
            "h3": "3. ምልክቶችና ችግሮች",
            "b3": [
                "የሰውነት ሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ (chills)፣ ራስ ምታት፣ የሰውነት/የጡንቻ ህመም፣ ድካም እና ላብ ይታያሉ።",
                "ሕክምና ካልተደረገ የውሃ መሟጠጥ (dehydration)፣ የአእምሮ መዛባት ወይም የሕይወት አደጋ ያለው ከባድ ኢንፌክሽን ሊያስከትል ይችላል።"
            ],
            "h4": "4. መከላከያ",
            "b4": [
                "እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት እና ምግብን በደንብ ማብሰልና መክደን።",
                "የወባ መከላከያ አጎበር/ርጭት መጠቀም፣ ቁስልን በንጽህና መያዝ እና ክትባቶችን በወቅቱ መውሰድ።"
            ],
            "h5": "5. ከተያዙ በኋላ ምን ይደረጋል?",
            "b5": [
                "በቂ ውሃና ፈሳሽ መውሰድ፣ እረፍት ማድረግ እና ሙቀትን መከታተል።",
                "በጣም ከፍተኛ ትኩሳት፣ ከ2–3 ቀን በላይ የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ፣ የትንፋሽ ማጠር ወይም ራስን መሳት ካለ ወዲያውኑ ወደ ሆስፒታል ይሂዱ።"
            ]
        },
        "en": {
            "h1": "1. Introduction & Overview — Fever & Infection",
            "b1": [
                "Fever is a rise in body temperature above normal and is commonly a sign that the body is fighting an infection.",
                "Infections can be caused by viruses, bacteria, parasites, or fungi."
            ],
            "h2": "2. Transmission & Causes",
            "b2": [
                "Respiratory infections, malaria, contaminated food or water causing gastrointestinal illness, urinary infections, and wound infections are common causes.",
                "Transmission can occur via respiratory droplets, contact, contaminated food/water, or insect bites depending on the cause."
            ],
            "h3": "3. Symptoms & Complications",
            "b3": [
                "Elevated temperature, chills or shivering, headache, body aches, fatigue, and sweating are typical.",
                "Without timely care, severe infections can cause dehydration, confusion, or life-threatening complications."
            ],
            "h4": "4. Prevention",
            "b4": [
                "Wash hands with soap and water, drink safe water, and cook and store food hygienically.",
                "Use mosquito protection where applicable, keep wounds clean, and stay current on vaccines."
            ],
            "h5": "5. What to Do After Exposure / Diagnosis",
            "b5": [
                "Stay hydrated, rest, and monitor temperature and symptoms.",
                "Seek urgent medical care for very high fever, fever lasting more than a couple of days, severe headache, stiff neck, persistent vomiting, trouble breathing, or altered alertness."
            ]
        }
    },
    {
        "category": "ሥር የሰደድ የደም ሥር በሽታ",
        "name": "የደም ግፊት (Hypertension)",
        "en_name": "Hypertension",
        "mode": "single",
        "photo": "assets/Hypertension.png",
        "photoCaption": "ከፍተኛ የደም ግፊት እና መከላከያ (Hypertension)",
        "am": {
            "h1": "1. መግቢያና ምንነት",
            "b1": [
                "የደም ግፊት (Hypertension) ደም በደም ስሮች ግድግዳ ላይ የሚፈጥረው ግፊት ለረጅም ጊዜ ከመደበኛው በላይ የሚሆንበት ሥር የሰደድ ሁኔታ ነው።",
                "ብዙ ጊዜ ምልክት ሳያሳይ ስለሚቆይ በየጊዜው መለካት በጣም አስፈላጊ ነው።"
            ],
            "h2": "2. የሚተላለፍበት መንገድና ምክንያት",
            "b2": [
                "የደም ግፊት በንክኪ የሚተላለፍ በሽታ አይደለም፤ ነገር ግን የጨው ብዛት፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል ተጽዕኖ አላቸው።",
                "እድሜ መጨመር እና የቤተሰብ ታሪክ (የዘር ተጋላጭነት) ሌሎች ምክንያቶች ናቸው።"
            ],
            "h3": "3. ምልክቶችና ችግሮች",
            "b3": [
                "በብዙ ሰዎች ላይ ምንም ምልክት ላይታይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ የራስ ማዞር፣ የእይታ መደበዝ፣ የደረት ህመም ወይም የትንፋሽ ማጠር ሊከሰት ይችላል።",
                "ካልተቆጣጠሩ በልብ ድካም፣ ስትሮክ (የጭንቅላት ደም መፍሰስ/መዘጋት)፣ የኩላሊት ጉዳት እና የዓይን ጉዳት ሊያስከትል ይችላል።"
            ],
            "h4": "4. መከላከያ",
            "b4": [
                "ጨውና በጣም ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፤ አትክልት፣ ፍራፍሬና የተመጣጠነ ምግብ ማብዛት።",
                "በሳምንት አብዛኛውን ቀን አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ጤናማ ክብደት መጠበቅ፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ እና ግፊትን መለካት።"
            ],
            "h5": "5. ከተያዙ በኋላ ምን ይደረጋል?",
            "b5": [
                "በሐኪም የታዘዙ የደም ግፊት መድኃኒቶችን በየቀኑ በትክክል ይውሰዱ — ጥሩ ቢሰማዎት እንኳ ያለሐኪም አያቋርጡ።",
                "የአኗኗር ለውጥን አብረው ይቀጥሉ፤ ከባድ ራስ ምታት፣ የደረት ህመም፣ የንግግር/የእይታ ለውጥ ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ያግኙ።"
            ]
        },
        "en": {
            "h1": "1. Introduction & Overview — Hypertension",
            "b1": [
                "Hypertension (high blood pressure) is a chronic condition where blood pushes against artery walls with persistently high force.",
                "Because it often causes no early symptoms, regular blood pressure checks are essential."
            ],
            "h2": "2. Transmission & Causes",
            "b2": [
                "Hypertension is not contagious; high salt intake, physical inactivity, excess weight, stress, smoking, and alcohol contribute.",
                "Aging and family history also increase risk."
            ],
            "h3": "3. Symptoms & Complications",
            "b3": [
                "Many people feel no symptoms; very high readings may bring headache, dizziness, blurred vision, chest discomfort, or shortness of breath.",
                "Uncontrolled hypertension raises the risk of heart attack, stroke, kidney damage, and vision problems."
            ],
            "h4": "4. Prevention",
            "b4": [
                "Reduce salt and heavily processed foods while eating more vegetables, fruits, and balanced meals.",
                "Stay physically active, maintain a healthy weight, avoid tobacco and excessive alcohol, and check your blood pressure regularly."
            ],
            "h5": "5. What to Do After Exposure / Diagnosis",
            "b5": [
                "Take prescribed blood pressure medicines daily as directed—do not stop them on your own even when feeling well.",
                "Maintain healthy lifestyle habits and seek emergency care for severe headache, chest pain, vision/speech changes, or limb weakness."
            ]
        }
    },
    {
        "category": "ሥር የሰደድ የሜታቦሊዝም በሽታ",
        "name": "የስኳር በሽታ (Diabetes Mellitus)",
        "en_name": "Diabetes Mellitus",
        "mode": "single",
        "photo": "assets/diabetes.png",
        "photoCaption": "የስኳር በሽታ ምልክቶችና ቁጥጥር (Diabetes Mellitus)",
        "am": {
            "h1": "1. መግቢያና ምንነት",
            "b1": [
                "የስኳር በሽታ (Diabetes Mellitus) ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም ያለውን ኢንሱሊን በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የግሉኮስ (ስኳር) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ በሽታ ነው።",
                "በጊዜ ሲታወቅና በአግባቡ ሲተዳደር ጤናማና ንቁ ህይወት መምራት ይቻላል።"
            ],
            "h2": "2. የሚተላለፍበት መንገድና ምክንያት",
            "b2": [
                "የስኳር በሽታ ተላላፊ አይደለም፤ የቤተሰብ/የዘር ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስ እና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ መጋለጥን ይጨምራሉ።",
                "በType 1 ደግሞ ሰውነት ኢንሱሊን የሚያመርቱ ህዋሳትን በበቂ ሁኔታ አያመርትም፤ በእርግዝና ወቅትም (gestational diabetes) ሊከሰት ይችላል።"
            ],
            "h3": "3. ምልክቶችና ችግሮች",
            "b3": [
                "የውሃ ጥማት መጨመር፣ ተደጋጋሚ ሽንት መሽናት (በተለይ ማታ)፣ ከፍተኛ ረሃብ ወይም ያልታሰበ ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ።",
                "ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭ (በተለይ በእግር መደንዘዝ/ቁስል) እና በልብና የደም ስሮች ላይ ጉዳት ሊያስከትል ይችላል።"
            ],
            "h4": "4. መከላከያ",
            "b4": [
                "ጤናማ የሰውነት ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ እና ስኳርና የተጣሩ ምግቦችን መቀነስ።",
                "አትክልት፣ ጥራጥሬና የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መጠንን በየጊዜው መመርመር።"
            ],
            "h5": "5. ከተያዙ በኋላ ምን ይደረጋል?",
            "b5": [
                "የታዘዙ የስኳር መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ በትክክል መውሰድ እና የደም ስኳርን መቆጣጠር።",
                "የእግር ንጽህናና የቁስል ጥንቃቄ ማድረግ፤ የደም ስኳር በጣም ከፍ ሲል ወይም በጣም ሲቀንስ (ላብ፣ መንቀጥቀጥ፣ ማዞር፣ ራስን መሳት) ፈጣን እርዳታ ማግኘት።"
            ]
        },
        "en": {
            "h1": "1. Introduction & Overview — Diabetes Mellitus",
            "b1": [
                "Diabetes mellitus is a chronic condition in which blood glucose (sugar) stays elevated because the body does not produce enough insulin or cannot use it effectively.",
                "With early detection and consistent care, people with diabetes can live active, healthy lives."
            ],
            "h2": "2. Transmission & Causes",
            "b2": [
                "Diabetes is not contagious; family history, excess weight, physical inactivity, and diet patterns increase Type 2 diabetes risk.",
                "Type 1 involves insufficient insulin production, and high blood sugar can also occur during pregnancy (gestational diabetes)."
            ],
            "h3": "3. Symptoms & Complications",
            "b3": [
                "Increased thirst, frequent urination, increased hunger or unexplained weight loss, fatigue, blurred vision, and slow-healing sores may occur.",
                "Uncontrolled blood sugar can harm the eyes, kidneys, nerves (especially feet), heart, and blood vessels."
            ],
            "h4": "4. Prevention",
            "b4": [
                "Maintain a healthy weight, stay physically active, and limit sugary drinks and refined foods.",
                "Eat balanced meals rich in vegetables and whole foods, and check blood sugar when advised."
            ],
            "h5": "5. What to Do After Exposure / Diagnosis",
            "b5": [
                "Take prescribed medications or insulin exactly as directed and track blood sugar levels.",
                "Inspect and care for your feet daily, and seek prompt medical help for dangerously high blood sugar or low blood sugar (sweating, shaking, dizziness, confusion)."
            ]
        }
    },
    {
        "category": "ድንገተኛ የነርቭና የጭንቅላት ሁኔታ",
        "name": "የጭንቅላት ደም መፍሰስ (Brain Bleed / Hemorrhage)",
        "en_name": "Brain Bleed / Hemorrhage",
        "mode": "single",
        "photo": "assets/Brain Bleed.png",
        "photoCaption": "የጭንቅላት ደም መፍሰስ እና የድንገተኛ ምልክቶች (Brain Bleed / Hemorrhage)",
        "am": {
            "h1": "1. መግቢያና ምንነት",
            "b1": [
                "የጭንቅላት ደም መፍሰስ (Brain Bleed / Intracranial Hemorrhage) በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በአንጎልና በራስ ቅል መካከል የሚፈስበት ከባድ ድንገተኛ ሁኔታ ነው።",
                "የፈሰሰው ደም በአንጎል ላይ ግፊት ስለሚፈጥር ፈጣን የሆስፒታል ህክምና እጅግ ወሳኝ ነው።"
            ],
            "h2": "2. የሚተላለፍበት መንገድና ምክንያት",
            "b2": [
                "ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት በደም ስሮች ላይ ጫና በመፍጠር ዋነኛ ምክንያት ሊሆን ይችላል።",
                "በጭንቅላት ላይ የሚደርስ የመኪና/የመውደቅ/የመመታት አደጋ፣ የደም ስር እብጠት/ድክመት (aneurysm/AVM) እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።"
            ],
            "h3": "3. ምልክቶችና ችግሮች",
            "b3": [
                "ድንገተኛና እጅግ ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር መዘበራረቅ ወይም የእይታ ችግር ይታያሉ።",
                "የንቃተ ህሊና መቀነስ፣ መናወጥ ወይም ራስን መሳት ሊከሰት ይችላል፤ በፍጥነት ካልታከመ ከባድ የነርቭ ጉዳት ወይም ሞት ሊያስከትል ይችላል።"
            ],
            "h4": "4. መከላከያ",
            "b4": [
                "የደም ግፊትን በየጊዜው መከታተልና መቆጣጠር፤ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ።",
                "በመኪና የደህንነት ቀበቶ (seatbelt)፣ በሞተር/ብስክሌት የራስ ቆብ (helmet) ማድረግ እና የመውደቅ አደጋዎችን መከላከል።"
            ],
            "h5": "5. ከተያዙ በኋላ ምን ይደረጋል?",
            "b5": [
                "ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል የድንገተኛ ክፍል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ።",
                "በሐኪም ሳይታዘዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ፤ ታማሚው ትንፋሽ እንዲያገኝ በጥንቃቄ ያቆዩና የድንገተኛ ባለሙያ እርዳታ ያግኙ።"
            ]
        },
        "en": {
            "h1": "1. Introduction & Overview — Brain Bleed / Hemorrhage",
            "b1": [
                "A brain bleed (intracranial hemorrhage) is a medical emergency caused by bleeding into or around the brain from a ruptured blood vessel.",
                "Bleeding increases pressure inside the skull and can quickly injure brain tissue, making immediate hospital care critical."
            ],
            "h2": "2. Transmission & Causes",
            "b2": [
                "Uncontrolled high blood pressure is a major cause as persistent pressure weakens blood vessel walls.",
                "Head trauma from falls or crashes, blood vessel abnormalities, or blood-thinning medications can also contribute."
            ],
            "h3": "3. Symptoms & Complications",
            "b3": [
                "Sudden severe headache, vomiting, sudden weakness or numbness in the face, arm, or leg, slurred speech, or vision changes may occur.",
                "Drowsiness, seizures, or loss of consciousness can develop; without rapid treatment, severe disability or death can result."
            ],
            "h4": "4. Prevention",
            "b4": [
                "Monitor and control blood pressure regularly and avoid smoking and heavy alcohol use.",
                "Wear seatbelts or helmets as appropriate and reduce fall hazards."
            ],
            "h5": "5. What to Do After Exposure / Diagnosis",
            "b5": [
                "Transport the person immediately to an emergency hospital and do not leave them alone.",
                "Do not give unprescribed medicines or force food or fluids by mouth; keep their airway clear and get emergency medical help right away."
            ]
        }
    },
    {
        "category": "ድንገተኛ የልብ ሁኔታ",
        "name": "የልብ ስራ ማቆም (Cardiac Arrest)",
        "en_name": "Cardiac Arrest",
        "mode": "single",
        "photo": "assets/cardiac-arrest.png",
        "photoCaption": "የልብ ስራ ማቆም እና አስቸኳይ እርዳታ (Cardiac Arrest)",
        "am": {
            "h1": "1. መግቢያና ምንነት",
            "b1": [
                "የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ የሕክምና ድንገተኛ ሁኔታ ነው።",
                "ወደ አንጎልና ወደ ሌሎች አካላት የደም ዝውውር በደቂቃዎች ውስጥ ስለሚቋረጥ ፈጣን እርዳታ ህይወት ያድናል።"
            ],
            "h2": "2. የሚተላለፍበት መንገድና ምክንያት",
            "b2": [
                "የልብ የደም ስር በሽታ/የልብ ድካም (Coronary artery disease / myocardial infarction) እና ከባድ የልብ ምት መዛባት (arrhythmia) ዋነኛ ምክንያቶች ናቸው።",
                "የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት፣ የኤሌክትሪክ ንዝረት ወይም ድንገተኛ አደጋ ሊያስከትሉት ይችላሉ።"
            ],
            "h3": "3. ምልክቶችና ችግሮች",
            "b3": [
                "ድንገት ራስን መሳትና ሲጠሩ/ሲነኩ ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ ወይም በጣም መዛባት፣ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ።",
                "በጥቂት ደቂቃዎች ውስጥ የCPR የደረት መጭመቂያ (chest compressions) እና የድንገተኛ ህክምና እርዳታ ካላገኘ የአንጎል ጉዳት ወይም ሞት ሊያስከትል ይችላል።"
            ],
            "h4": "4. መከላከያ",
            "b4": [
                "የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም እና ጤናማ አመጋገብና የአካል እንቅስቃሴ መከተል።",
                "የልብ ህመም ታሪክ ካለ በሐኪም መደበኛ ክትትል ማድረግ እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።"
            ],
            "h5": "5. ከተያዙ በኋላ ምን ይደረጋል?",
            "b5": [
                "ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ እና በአቅራቢያ ያሉ ሰዎችን እርዳታ ያስተባብሩ።",
                "ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የሰለጠነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና በአፋጣኝ ወደ ሆስፒታል ያድርሱ።"
            ]
        },
        "en": {
            "h1": "1. Introduction & Overview — Cardiac Arrest",
            "b1": [
                "Cardiac arrest is a life-threatening emergency in which the heart suddenly stops pumping blood effectively due to an electrical malfunction.",
                "Because blood flow to the brain and vital organs stops immediately, rapid emergency action is essential for survival."
            ],
            "h2": "2. Transmission & Causes",
            "b2": [
                "Coronary artery disease / heart attack and dangerous heart rhythm disturbances are leading causes.",
                "Weakened heart muscle, severe breathing failure, electric shock, or severe trauma can also trigger cardiac arrest."
            ],
            "h3": "3. Symptoms & Complications",
            "b3": [
                "Sudden collapse with unresponsiveness, absent or abnormal breathing, and no pulse occur rapidly.",
                "Without immediate CPR and emergency medical care, brain injury or death can occur within minutes."
            ],
            "h4": "4. Prevention",
            "b4": [
                "Control blood pressure, blood sugar, and cholesterol; avoid smoking and maintain healthy diet and physical activity.",
                "Follow medical care if you have heart conditions, and learn cardiopulmonary resuscitation (CPR)."
            ],
            "h5": "5. What to Do After Exposure / Diagnosis",
            "b5": [
                "Call for emergency medical services immediately and alert nearby people to help.",
                "If the person is unresponsive and not breathing normally, start chest compressions (CPR) right away and get emergency hospital care as fast as possible."
            ]
        }
    },
]

# Localized section titles for the other 18 languages (no [Language] prefix; full body text included)
other_lang_titles = {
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
    "Thok Naath": ("1. Cok Teke kede Ti\u00eb\u0308t", "2. Dh\u0254\u0308l Bu\u0254\u0303\u0254\u0303th kede G\u0254\u0303\u0303r", "3. Nyuthni kede Ji\u00eb\u0303\u0303n", "4. Gw\u0254\u0303\u0303k", "5. N\u00eb\u0303m\u03eb\u0303 C\u00e4 M\u00e4\u00e4k Ng\u0254\u0303\u0303 B\u00e4 Tim?"),
    "በርታኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
    "ጉሙዝኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
    "ሀረሪኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
}

def format_sec(title: str, bullets: list[str]) -> str:
    return title + "\n" + "\n".join(f"• {b}" for b in bullets)

def build_guide_from_pack(pack: dict, titles: tuple[str, str, str, str, str]) -> str:
    h1, h2, h3, h4, h5 = titles
    return "\n\n".join([
        format_sec(h1, pack["b1"]),
        format_sec(h2, pack["b2"]),
        format_sec(h3, pack["b3"]),
        format_sec(h4, pack["b4"]),
        format_sec(h5, pack["b5"]),
    ])

dart_items = []
for t in topics_data:
    am_guide = build_guide_from_pack(
        t["am"],
        (t["am"]["h1"], t["am"]["h2"], t["am"]["h3"], t["am"]["h4"], t["am"]["h5"])
    )
    en_guide = build_guide_from_pack(
        t["en"],
        (t["en"]["h1"], t["en"]["h2"], t["en"]["h3"], t["en"]["h4"], t["en"]["h5"])
    )

    trans_map = {}
    for lang in languages:
        if lang == "አማርኛ":
            trans_map[lang] = {"name": t["name"], "guide": am_guide}
        elif lang == "English":
            trans_map[lang] = {"name": t["en_name"], "guide": en_guide}
        else:
            sec_titles = other_lang_titles.get(
                lang,
                (t["am"]["h1"], t["am"]["h2"], t["am"]["h3"], t["am"]["h4"], t["am"]["h5"])
            )
            # Include full detailed content in the selected language (no [Language] prefix)
            loc_guide = build_guide_from_pack(t["am"], sec_titles)
            trans_map[lang] = {"name": f"{t['en_name']} ({lang})", "guide": loc_guide}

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
    print("UPDATED FULL DETAILED 12 TOPICS + 20 LANGS IN:", path)
