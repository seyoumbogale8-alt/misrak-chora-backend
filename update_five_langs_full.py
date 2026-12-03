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
        "ti_name": "ሳንባ",
        "om_name": "Sombaa",
        "so_name": "Sambabka",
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
        },
        "ti": {
            "h1": "1. መእተዊን ትርጉምን — ሳንባ",
            "b1": [
                "ሳንባ ኣብ ውሽጢ ሕቑፊ ዝርከብ ቀንዲ ኣካል ምስትንፋስ ኮይኑ፡ ካብ እንስትንፍሶ ኣየር ኦክስጅን (O2) ናብ ደም የእቱ፡ ካብ ሰብነት ዝወጸ ካርቦን ዳይኦክሳይድ (CO2) ድማ ናብ ወጻኢ የውጽእ።",
                "ጥዑይ ሳንባ ልስሉስን ተጣጣፍን ኮይኑ፡ ብሚልዮናት ዝቑጸሩ ናእሽቱ ከረጢታት ኣየር (Alveoli) ኣለዎ፡ እዚ ድማ ኣካላት ሰብነት እኹል ኦክስጅን ክረኽቡ ይሕግዝ።"
            ],
            "h2": "2. መንገዲ ምትሕልላፍን ምኽንያታትን",
            "b2": [
                "ብኣየር ዝመሓላለፉ ባክተርያታት፡ ቫይረሳትን ፈንገሳትን (ንኣብነት ኒሞንያን ቲቢን) ቀጥታ ናይ ሳንባ ረኽሲ የስዕቡ።",
                "ትኪ ሽጋራ፡ ብከላ ኣየር፡ ሓመድን ኬሚካላትን ብቀስታ ንሕብረ ህዋሳት ሳንባ ይጎድኡ።"
            ],
            "h3": "3. ምልክታትን ሳዕቤናትን",
            "b3": [
                "ዘይቋርጽ ስዓል፡ ምሕጻር ትንፋስ ወይ ቀልጢፍካ ምድካም፡ ቃንዛ ወይ ምጥባቕ ኣብ ሕቑፊ፡ ረስኒ ወይ ምንካይ ክብደት ክርአ ይኽእል።",
                "ሕክምና እንተዘይተገይሩ፡ ሕጽረት ኦክስጅን፡ ስር ዝሰደደ ሕማም ሳንባ ወይ ከቢድ ጸገም ምስትንፋስ ከስዕብ ይኽእል።"
            ],
            "h4": "4. ምክልኻል",
            "b4": [
                "ሽጋራ ምሉእ ብምሉእ ዘይምትካኽን ካብ ትኪ ሽጋራ ምርሓቕን።",
                "ኣየር ገዛን ቦታ ስራሕን ጽሩይ ምግባር፡ ኣድላዪ ኮይኑ ምስ ዝርከብ ማስክ ምጥቃም፡ ኢድ ምሕጻብን ክታበት ብግቡእ ምውሳድን።"
            ],
            "h5": "5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?",
            "b5": [
                "ከቢድ ሕጽረት ትንፋስ፡ ቃንዛ ሕቑፊ፡ ደም ዝሓወሰ ስዓል ወይ ልዑል ረስኒ እንተሃልዩ ቀልጢፍካ ናብ ሆስፒታል ምኻድ።",
                "ዝተኣዘዙ መድሃኒታት ከየቋረጽካ ምውሳድን ምክትታል ምግባርን።"
            ]
        },
        "om": {
            "h1": "1. Seensa fi Maalummaa — Sombaa",
            "b1": [
                "Sombaan qaama hargansuu qoma keessatti argamu yoo ta'u, qilleensa afuuffannu keessaa oksijiinii (O2) gara dhiigaatti dabarsa, kaarboon daayi'oksaayidii (CO2) ammoo gara alaatti baasa.",
                "Sombaan fayyaa qabu laafaa fi daddabaa ta'ee, qalqalloo qilleensaa miliyoonaan lakkaa'aman (Alveoli) qabaachuun qaamni oksijiinii gahaa akka argatu godha."
            ],
            "h2": "2. Karaa Daddarbaa fi Sababoota",
            "b2": [
                "Baakteeriyaa, vaayirasii fi jarmoota qilleensaan daddarban (fkn. Dhukkuba Sombaa / Pneumonia fi TB) infekshinii sombaa fidu.",
                "Aara sigaaraa, faalama qilleensaa, awwaaraa fi keemikaalota yeroo dheeraa keessatti tishuu sombaa miidhu."
            ],
            "h3": "3. Mallattoolee fi Rakkoolee",
            "b3": [
                "Qufaa walirraa hin cinne, hargansuu ciccituu ykn dafanii dadhabuu, dhukkubbii ykn dhiphina qomaa, ho'ina qaamaa fi ulfaatinni hir'achuu mul'achuu danda'a.",
                "Yoo dafanii hin yaalamne, hanqina oksijiinii, dhukkuba sombaa yeroo dheeraa fi rakkina hargansuu cimaa fiduu danda'a."
            ],
            "h4": "4. Ittisa",
            "b4": [
                "Sigaaraa xuuxuu guutummaatti dhiisuu fi aara sigaaraa irraa fagaachuu.",
                "Qilleensa manaa fi bakka hojii qulqulleessuu, yeroo barbaachisutti maaskii fayyadamuu, harka dhiqachuu fi talaallii fudhachuu."
            ],
            "h5": "5. Erga Qabamnee Maal Godhuu Qabna?",
            "b5": [
                "Hanqina hargansuu cimaa, dhukkubbii qomaa, qufaa dhiiga qabu ykn ho'ina qaamaa guddaa yoo argame dafanii gara hospitaalaa deemu.",
                "Qoricha ogeessaan ajajame osoo addaan hin kutin sirriitti fudhachuu fi hordoffii gochuu."
            ]
        },
        "so": {
            "h1": "1. Hordhac iyo Macnaha — Sambabka",
            "b1": [
                "Sambabku waa xubinta ugu muhiimsan ee neefsashada oo ku taal laabta, waxayna ogsijiinta (O2) ka soo qaaddaa hawada la neefsado iyadoo gelisa dhiigga, halka ay kaarboon laba-ogsaydh (CO2) ka saarto jirka.",
                "Sambabka caafimaadka qaba waa mid dabacsan oo leh malaayiin kiishash yar yar oo hawo ah (Alveoli) kuwaas oo hubiya in unugyada jirku helaan ogsijiin ku filan."
            ],
            "h2": "2. Sida uu u Gudbo iyo Sababaha",
            "b2": [
                "Bakteeriyada, fayrasyada iyo jeermiska hawada la isugu gudbiyo (sida oof-wareenka/Pneumonia iyo qaaxada/TB) waxay keenaan caabuq sambabka ah.",
                "Qiiqu sigaarka, wasakhowga hawada, boodhka iyo kiimikooyinka ayaa si tartiib ah u dhaawaca unugyada sambabka."
            ],
            "h3": "3. Calaamadaha iyo Dhibaatooyinka",
            "b3": [
                "Qufac joogto ah, neefsashada oo ku dhegta ama daal degdeg ah, xanuun ama ciriiri laabta ah, qandho ama miisaanka oo yaraada ayaa laga yaabaa inay muuqdaan.",
                "Haddii aan la daweyn waxaa iman kara ogsijiin yari, cudur sambabka ah oo daba dheeraada ama dhibaato neefsasho oo halis ah."
            ],
            "h4": "4. Ka-hortagga",
            "b4": [
                "Ka fogaanshaha sigaarka gabi ahaanba iyo ka fogaanshaha qiiqa sigaarka ee dadka kale cabbaan.",
                "Nadaafadda hawada guriga iyo goobta shaqada, xirashada maaskaro marka boodh ama qiiq jiro, gacmaha oo la dhaqo iyo qaadashada tallaalka."
            ],
            "h5": "5. Maxaa la Sameeyaa Marka la Qaado?",
            "b5": [
                "Raadi daryeel caafimaad oo degdeg ah haddii aad aragto neefsasho la'aan daran, xanuun laabta ah, qufac dhiig leh ama qandho sare.",
                "Qaado dawooyinka uu dhakhtarku qoray ilaa ay ka dhammaadaan oo samee la socosho caafimaad."
            ]
        }
    },
    {
        "category": "የመተንፈሻ አካላት መረጃ",
        "name": "የመተንፈሻ አካላት (Respiratory Tract)",
        "en_name": "Respiratory Tract",
        "ti_name": "ኣካላት ምስትንፋስ",
        "om_name": "Qaamolee Hargansuu",
        "so_name": "Jirka Neefsashada",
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
        },
        "ti": {
            "h1": "1. መእተዊን ትርጉምን — ኣካላት ምስትንፋስ",
            "b1": [
                "ኣካላት ምስትንፋስ ንኣፍንጫ፡ ጎረሮ፡ መትረብ ኣየር (Trachea)፡ ብሮንካይን ሳንባን ዘጠቓልል ስርዓት እዩ።",
                "ኣየር ብምጽራይ፡ ብምምዋቕን ርጥብነት ብምሃብን ናብ ሳንባ ብድሕንነት ክኣቱ ይገብር።"
            ],
            "h2": "2. መንገዲ ምትሕልላፍን ምኽንያታትን",
            "b2": [
                "ቫይረሳትን ባክተርያታትን ምስትንፋስ ብምስዓል ወይ ብምህንጣስ ኣብ ዝወጽእ ጠብታታትን ብምትንካፍን ብቐሊሉ ይመሓላለፉ።",
                "ሓመድ፡ ትኪ፡ ኣለርጂን ሃንደበታዊ ለውጢ ኣየርን ንመተሓላለፊ ኣየር የቚጥዑ።"
            ],
            "h3": "3. ምልክታትን ሳዕቤናትን",
            "b3": [
                "ቃንዛ ወይ ምድራቕ ጎረሮ፡ ምህንጣስ፡ ምዕጻው ኣፍንጫ፡ ስዓል፡ ምቕያር ድምጽን ረስንን ይርአ።",
                "እቲ ረኽሲ ናብ ታሕታይ ክፋል እንተተዘርጊሑ ብሮንካይተስ ወይ ኒሞንያ ከስዕብ ይኽእል።"
            ],
            "h4": "4. ምክልኻል",
            "b4": [
                "ኣብ እዋን ስዓል ወይ ምህንጣስ ኣፍን ኣፍንጫን ብኲርናዕ ኢድ ወይ ብቲሹ ምሽፋን።",
                "ኢድ ብሳሙናን ማይን ምሕጻብ፡ ትኪን ሓመድን ምንካይን ኣየር ምዝዋርን።"
            ],
            "h5": "5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?",
            "b5": [
                "እኹል ዕረፍትን ፈሳስን ምውሳድ፡ ብሓኪም ዘይተኣዘዘ ኣንቲባዮቲክ ዘይምውሳድ።",
                "ሕጽረት ትንፋስ፡ ቃንዛ ሕቑፊ፡ ቀጻሊ ልዑል ረስኒ ወይ ምግዳድ ምልክታት እንተሃልዩ ቀልጢፍካ ናብ ትካል ጥዕና ምኻድ።"
            ]
        },
        "om": {
            "h1": "1. Seensa fi Maalummaa — Qaamolee Hargansuu",
            "b1": [
                "Qaamoleen hargansuu funyaan, qoonqoo, ujummoo qilleensaa (trachea), birookaayii fi sombaa of keessaa qabu.",
                "Qilleensa calaluun, ho'isuu fi jiidhessuun gara sombaatti nagaan akka seenu godhu."
            ],
            "h2": "2. Karaa Daddarbaa fi Sababoota",
            "b2": [
                "Vaayirasii fi baakteeriyaan hargansuu qufa'uu fi haxxifachuun, ykn tuqaa fi meeshaalee faalaman irraa salphaatti daddarbu.",
                "Awwaaraa, aara, alarjii fi jijjiiramni qilleensaa tasa ujummoo hargansuu aarsuu danda'a."
            ],
            "h3": "3. Mallattoolee fi Rakkoolee",
            "b3": [
                "Dhukkubbii ykn goguu qoonqoo, haxxifachuu, cufamuu funyaanii, qufaa, sagalee jijjiiramuu fi ho'ina qaamaa mul'atu.",
                "Infekshinichi gara gadiitti yoo babal'ate birookaayitii ykn dhukkuba sombaa fiduu danda'a."
            ],
            "h4": "4. Ittisa",
            "b4": [
                "Yeroo qufa'an ykn haxxifatan afaanii fi funyaan ciqilee harkaatiin ykn tishuun haguuguu.",
                "Harka saamunaa fi bishaaniin yeroo hunda dhiqachuu, aaraa fi awwaara hir'isuu fi qilleensa gaarii argachuu."
            ],
            "h5": "5. Erga Qabamnee Maal Godhuu Qabna?",
            "b5": [
                "Boqonnaa fi dhangala'aa gahaa fudhachuu; qoricha ogeessaan hin ajajamne ofii keenyaaf hin fudhatin.",
                "Hanqina hargansuu, dhukkubbii qomaa, ho'ina qaamaa guddaa ykn mallattoon yoo hammaate dafanii gara dhaabbata fayyaa deemu."
            ]
        },
        "so": {
            "h1": "1. Hordhac iyo Macnaha — Jirka Neefsashada",
            "b1": [
                "Jirka neefsashadu wuxuu ka kooban yahay sanka, dhuunta, dhuunta hawada (trachea), laamaha hawada iyo sambabka.",
                "Wuxuu sifeeyaa, kululeeyaa oo qoyaan siiyaa hawada si ay nabad ugu gaarto sambabka."
            ],
            "h2": "2. Sida uu u Gudbo iyo Sababaha",
            "b2": [
                "Fayrasyada iyo bakteeriyada neefsashada waxay si fudud ugu gudbaan dhibcaha qufaca/hindhisada, taabashada ama walxaha wasakhowday.",
                "Boodhka, qiiqa, xasaasiyadda iyo isbeddelka degdegga ah ee hawada ayaa xanaajiya marin-haweedka."
            ],
            "h3": "3. Calaamadaha iyo Dhibaatooyinka",
            "b3": [
                "Cune-xanuun ama qallal, hindhiso, san-xirmo ama dareere, qufac, codka oo isbeddela iyo qandho ayaa dhaca.",
                "Haddii caabuqu ku fido qaybta hoose wuxuu keeni karaa oof-wareen ama caabuqa sambabka."
            ],
            "h4": "4. Ka-hortagga",
            "b4": [
                "Ku dabool afka iyo sanka suxulka ama unug marka aad qufacdo ama hindhisto.",
                "Gacmaha ku dhaq saabuun iyo biyo, yaree qiiqa iyo boodhka, kana hawoobi meelaha ciriiriga ah."
            ],
            "h5": "5. Maxaa la Sameeyaa Marka la Qaado?",
            "b5": [
                "Qaado nasasho iyo dareere ku filan, hana qaadan antibiyootik uusan dhakhtar qorin.",
                "Raadi daryeel caafimaad oo degdeg ah haddii neefsashada kugu adkaato, xanuun laabta ah ama qandho joogto ah ku hayso."
            ]
        }
    },
]

extra_topics = [
    (
        "የሰውነት አካላት ንጽጽር (ጤናማ vs በሽታ)",
        "ጉበት (Liver — ንጹሕ ጉበት vs በመጠጥ የተጎዳ)",
        "Liver (Healthy Liver vs Alcohol-Damaged Liver)",
        "ጉበት", "Tiruu", "Beerka",
        "comparison",
        {"healthyPhoto": "assets/liver_healthy.png", "diseasedPhoto": "assets/liver_diseased.png", "healthyCaption": "ንጹሕ እና ጤናማ ጉበት (Healthy / Clean Liver)", "diseasedCaption": "በመጠጥ (አልኮል) ወይም በበሽታ የተጎዳ ጉበት (Alcohol-Damaged Liver)"},
        "ጉበት ምግብን በማዋሃድ፣ መርዛማ ነገሮችን በማጣራት፣ የደም ስኳርን በማመጣጠን እና ጠቃሚ ፕሮቲኖችን በማምረት የሚሰራ ዋና አካል ነው። ጤናማ ጉበት የሰውነትን ኃይልና ሜታቦሊዝም በአግባቡ ይጠብቃል።",
        "የአልኮል (መጠጥ) ከመጠን በላይና አዘውትሮ መጠቀም በጉበት ላይ ስብ እንዲከማች፣ እብጠት እንዲፈጠርና ጠባሳ እንዲመጣ ያደርጋል። የሄፐታይተስ ቫይረሶች (B እና C) እና አንዳንድ መድኃኒቶችም ጉበትን ይጎዳሉ።",
        "የዓይንና የቆዳ ቢጫነት (Jaundice)፣ በቀኝ የላይኛው ሆድ ህመም ወይም እብጠት፣ የምግብ ፍላጎት ማጣት፣ ማቅለሽለሽና ድካም ይታያሉ። ካልታከመ የጉበት ስራ ማቆም ወይም ከባድ የጤና ችግር ሊያስከትል ይችላል።",
        "አልኮልን ማቆም ወይም ሙሉ በሙሉ መቆጠብ፤ በባዶ ሆድ ወይም በብዛት አለመጠጣት። የሄፐታይተስ ክትባት መውሰድ፣ ስለታማ ነገሮችን አለመጋራት እና መድኃኒትን በሐኪም ትዕዛዝ ብቻ መጠቀም።",
        "አልኮልን ወዲያውኑና ሙሉ በሙሉ ማቆም፤ ሐኪም ሳያማክሩ ሌላ መድኃኒት አለመውሰድ። ቢጫነት፣ የሆድ እብጠት ወይም ማስታወክ ሲታይ ፈጣን የሆስፒታል ህክምና ማግኘት።",
        "The liver digests nutrients, detoxifies harmful substances, balances blood sugar, and produces essential proteins. A healthy liver supports metabolism and energy.",
        "Heavy and frequent alcohol use can cause fatty liver, inflammation, and scarring (cirrhosis). Viral hepatitis (B and C) and certain medicines can also harm the liver.",
        "Yellowing of eyes or skin (jaundice), upper right abdominal pain or swelling, poor appetite, nausea, and fatigue may occur. Advanced damage risks liver failure.",
        "Stop or avoid alcohol completely and avoid heavy drinking. Get Hepatitis B vaccination, avoid sharing sharp items, and use medicines only as prescribed.",
        "Stop alcohol immediately and completely, and avoid unprescribed drugs. Seek urgent hospital care for jaundice, abdominal swelling, or persistent vomiting.",
        "ጉበት ምግብ ብምውሓድ፡ መርዛማ ነገራት ብምጽራይ፡ ጸቕጢ ሽኮር ብምምጥጣንን ጠቓሚ ፕሮቲናት ብምፍራይን ዝሰርሕ ቀንዲ ኣካል እዩ።",
        "ብዝሒ ኣልኮል ምስታይ፡ ቫይረሳት ሄፐታይተስ (Bን Cን) ከምኡውን ዘይተኣዘዙ መድሃኒታት ንጉበት ይጎድኡ።",
        "ቢጫነት ዓይንን ቆርበትን፡ ቃንዛ ወይ ሕበጥ ኣብ የማናይ ላዕላይ ከብዲ፡ ምሕጻር ድሌት ምግቢ፡ ድኻምን ምትፋእን ይርአ።",
        "ኣልኮል ምቚራጽ፡ ክታበት ሄፐታይተስ ምውሳድ፡ ስለታማ ነገራት ዘይምክፋልን መድሃኒት ብትእዛዝ ሓኪም ጥራይ ምጥቃምን።",
        "ኣልኮል ብቕልጡፍን ምሉእ ብምሉእን ምቚራጽ፡ ቢጫነት ወይ ሕበጥ ከብዲ ምስ ዝርአ ቀልጢፍካ ናብ ሆስፒታል ምኻድ።",
        "Tiruun qaama nyaata bullessu, wantoota summaa'oo qulleessu, sukkaara dhiigaa madaalu fi pirootiinii barbaachisaa oomishu dha.",
        "Dhugaatii alkoolii baay'isuu, vaayirasii hepaataayitii (B fi C) fi qoricha ogeessaan hin ajajamne tiruu miidhu.",
        "Diimaachuu/keelloo ta'uu ijaa fi gogaa, dhukkubbii ykn dhiita'uu garaa mirgaa, dhabamuu fedhii nyaataa fi dadhabbii mul'ata.",
        "Alkoolii guutummaatti dhiisuu, talaallii hepaataayitii fudhachuu, meeshaalee qara qaban waliif qooduu dhiisuu fi qoricha ajaja ogeessaan qofa fudhachuu.",
        "Alkoolii yeruma sana dhiisuu fi yoo iji/gogaan keelloo ta'e ykn dhiita'uun garaa mudate dafanii gara hospitaalaa deemu.",
        "Beerku waa xubin muhiim ah oo burburiya cuntada, nadiifiya sunta, dheellitira sonkorta dhiiggaa, kanaas soo saara borotiin muhiim ah.",
        "Cabitaanka khamriga oo la badiyo, fayraska cagaarshowga (B iyo C) iyo dawooyinka aan dhakhtar qorin ayaa waxyeelleeya beerka.",
        "Cagaarshowga indhaha iyo maqaarka, xanuun ama barar caloosha midig, rabti la'aan, lalabo iyo daal ayaa lagu arkaa.",
        "Joojinta khamriga gabi ahaanba, qaadashada tallaalka cagaarshowga, wadaagid la'aanta walxaha fiiqan iyo isticmaalka dawo uu dhakhtar qoray.",
        "Jooji khamriga isla markiiba oo raadi daryeel isbitaal oo degdeg ah haddii cagaarshow ama barar caloosha ah soo baxo."
    ),
    (
        "የሰውነት አካላት ንጽጽር (ጤናማ vs በሽታ)",
        "ኩላሊት (Kidneys — ጤናማ vs በሽታ ያጠቃው)",
        "Kidneys (Healthy vs Diseased)",
        "ኩላሊት", "Kale'", "Kelyaha",
        "comparison",
        {"healthyPhoto": "assets/kidney_healthy.png", "diseasedPhoto": "assets/kidney_diseased.png", "healthyCaption": "ጤናማ ኩላሊት (Healthy Kidney)", "diseasedCaption": "በበሽታ ወይም በጉዳት የተጠቃ ኩላሊት (Diseased Kidney)"},
        "ኩላሊት ከደም ውስጥ ቆሻሻዎችንና ትርፍ ፈሳሽን በሽንት መልክ ያስወግዳል። የሰውነትን ውሃ፣ ማዕድናትና የደም ግፊት ሚዛን ይጠብቃል።",
        "ከፍተኛ የደም ግፊት እና የስኳር በሽታ በጊዜ ካልተቆጣጠሩ በኩላሊት ላይ ጉዳት ያደርሳሉ። ተደጋጋሚ የሽንት/የኩላሊት ኢንፌክሽን፣ ጠጠር እና ያልታዘዙ መድኃኒቶች ምክንያት ሊሆኑ ይችላሉ።",
        "በዓይን ዙሪያ፣ በእግር ወይም በቁርጭምጭሚት እብጠት፣ የሽንት መጠን ወይም ቀለም መቀየር፣ የድካም ስሜት እና የትንፋሽ ማጠር ሊታዩ ይችላሉ። ከባድ ጉዳት የቆሻሻ መከማቸት ያስከትላል።",
        "የደም ግፊትንና የስኳር መጠንን መቆጣጠር፣ በቂ ንጹሕ ውሃ መጠጣት፣ ጨው መቀነስ እና መድኃኒቶችን በሐኪም ትዕዛዝ ብቻ መውሰድ።",
        "የደም፣ የሽንትና የኩላሊት ምርመራ ማድረግ፤ የታዘዙ መድኃኒቶችንና የአመጋገብ ምክሮችን በትክክል መከተል። እብጠት ወይም የሽንት ለውጥ ሲታይ ቶሎ ሐኪም ማማከር።",
        "The kidneys filter waste products and excess fluid from the blood into urine while balancing water, electrolytes, and blood pressure.",
        "Uncontrolled high blood pressure and diabetes are leading causes of kidney damage. Repeated urinary infections, kidney stones, or unprescribed medicines can also harm them.",
        "Swelling around eyes, legs, or ankles, urine changes, fatigue, and shortness of breath may occur. Severe decline can cause waste buildup in the blood.",
        "Control blood pressure and blood sugar, drink adequate clean water, reduce excess salt, and take medications only as prescribed.",
        "Get blood, urine, and kidney function tests, follow treatment and diet advice closely, and seek prompt care for swelling or urine changes.",
        "ኩላሊት ካብ ደም ጎሓፍን ትርፍ ፈሳስን ብሽንቲ የውጽእ፡ ሚዛን ማይን ጸቕጢ ደምን ድማ ይሕሉ።",
        "ልዑል ጸቕጢ ደምን ሕማም ሽኮርን እንተዘይተቈጻጸሩ፡ ተደጋጋሚ ረኽሲ ሽንትን እምኒ ኩላሊትን ንኩላሊት ይጎድኡ።",
        "ሕበጥ ኣብ ዙርያ ዓይኒ፡ እግር ወይ ጨቈር፡ ለውጢ ሽንቲ፡ ድኻምን ሕጽረት ትንፋስን ክርአ ይኽእል።",
        "ጸቕጢ ደምን ሽኮርን ምቍጽጻር፡ እኹል ጽሩይ ማይ ምስታይ፡ ጨው ምንካይን መድሃኒት ብትእዛዝ ሓኪም ጥራይ ምውሳድን።",
        "መርመራ ደም፡ ሽንትን ኩላሊትን ምግባር፡ ሕበጥ ወይ ለውጢ ሽንቲ ምስ ዝርአ ቀልጢፍካ ሓኪም ምምኽር።",
        "Kaleen xuraa fi dhangala'aa dhiiga keessa jiru fincaaniin baasa; madaallii bishaanii fi dhiibbaa dhiigaa eega.",
        "Dhiibbaa dhiigaa ol'aanaa fi dhukkuba sukkaaraa to'achuu dhiisuu, infekshinii fincaanii deddeebi'uu fi dhagaa kalee kalee miidhu.",
        "Dhiita'uu naannoo ijaa, miilaa ykn qurxummii, jijjiiramuu fincaanii, dadhabbii fi hargansuu ciccituu mul'achuu danda'a.",
        "Dhiibbaa dhiigaa fi sukkaara to'achuu, bishaan qulqulluu gahaa dhuguu, soogidda hir'isuu fi qoricha ajaja ogeessaan qofa fudhachuu.",
        "Qorannoo dhiigaa, fincaanii fi kalee gochuu; dhiita'uun ykn jijjiiramni fincaanii yoo mul'ate dafanii ogeessa fayyaa mariisuu.",
        "Kelyuhu waxay ka sifayaan dhiigga wasakhda iyo dareeraha ziadka ah iyagoo u marinaya kaadida, waxayna ilaaliyaan dheelitirka biyaha iyo cadaadiska dhiigga.",
        "Dhiig-karka aan la xakamayn iyo macaanka, caabuqa kaadida ee soo noqnoqda iyo dhagaxa kelyaha ayaa waxyeelleeya kelyaha.",
        "Barar ku yimaadda indhaha agagaarkooda, lugaha ama anqawga, isbeddelka kaadida, daal iyo neefsasho gaaban ayaa dhici kara.",
        "Xakamaynta dhiig-karka iyo sonkorta, cabbitaanka biyo nadiif ah oo ku filan, yaraynta cusbo iyo qaadashada dawo uu dhakhtar qoray.",
        "Samee baaritaanka dhiigga, kaadida iyo kelyaha; raadi daryeel degdeg ah haddii barar ama isbeddel kaadi ah yimaado."
    ),
    (
        "በሲጋራ ምክንያት የሚመጡ በሽታዎች",
        "የሲጋራ ጉዳቶች (Smoking-Related Diseases)",
        "Smoking-Related Diseases",
        "ጉድኣት ሽጋራ", "Miidhaa Sigaaraa", "Dhibaatooyinka Sigaarka",
        "single",
        {"photo": "assets/Smoking-Related Diseases.png", "photoCaption": "የሲጋራ ማጨስ በሰውነት ላይ የሚያስከትለው ጉዳት (Smoking-Related Diseases)"},
        "ሲጋራ ማጨስ ኒኮቲንን ጨምሮ በሺዎች የሚቆጠሩ መርዛማና ካንሰር አምጪ ኬሚካሎችን ወደ ሰውነት ያስገባል፣ የሳንባን፣ የልብንና የደም ስሮችን ጤንነት ይጎዳል።",
        "ቀጥተኛ የሲጋራ ወይም የትምባሆ ማጨስ ዋነኛ ምክንያት ነው። በሌሎች ሰዎች የሚጨስ ጭስን መተንፈስ (second-hand smoke) በህጻናትና በነፍሰ ጡር ላይ ከባድ ጉዳት ያስከትላል።",
        "የማያቋርጥ ሳል፣ የትንፋሽ ማጠር፣ የአቅም ማነስ፣ የደረት ህመም እና የአፍ/የጥርስ ችግሮች ይታያሉ። ለረጅም ጊዜ ማጨስ የሳንባ በሽታ፣ የልብ ድካም፣ ስትሮክ እና ካንሰር ያስከትላል።",
        "ሲጋራ ወይም ትምባሆ አለመጠቀም እና ቤትንና የስራ ቦታን ከጭስ ነጻ ማድረግ። ስለ ሲጋራ ጉዳት ማስተማርና ጤናማ ልምድ ማበረታታት።",
        "ሲጋራን ሙሉ በሙሉ ማቆም — በማንኛውም እድሜ ማቆም ለጤና ትልቅ ጥቅም አለው። የሳንባ፣ የደም ግፊትና የልብ ምርመራ ማድረግ።",
        "Smoking delivers nicotine and thousands of toxic, cancer-causing chemicals into the body, harming the lungs, heart, and blood vessels.",
        "Direct cigarette or tobacco use is the main cause. Breathing second-hand smoke also harms children, pregnant women, and people with heart or lung conditions.",
        "Chronic cough, shortness of breath, reduced stamina, chest discomfort, and oral issues may occur. Long-term smoking raises risks of lung disease, heart attack, stroke, and cancer.",
        "Never start smoking or tobacco use, keep homes and workplaces smoke-free, and promote smoke-free habits.",
        "Quit smoking completely—stopping at any age benefits health—and get lung, blood pressure, and heart checkups.",
        "ሽጋራ ምትካኽ ኒኮቲንን ካልኦት ኣሽሓት መርዛማን ካንሰር ዘምጽኡን ኬሚካላትን ናብ ሰብነት የእቱ፡ ንሳንባን ልብን ድማ ይጎድእ።",
        "ቀጥታ ሽጋራ ምትካኽን ካብ ካልኦት ዝወጽእ ትኪ ሽጋራ ምስትንፋስን ቀንዲ ምኽንያት እዩ።",
        "ዘይቋርጽ ስዓል፡ ሕጽረት ትንፋስ፡ ምድካምን ቃንዛ ሕቑፍን ይርአ፡ ንነዊሕ እዋን ምትካኽ ሕማም ልቢ፡ ስትሮክን ካንሰርን የስዕብ።",
        "ሽጋራ ዘይምትካኽን ገዛን ቦታ ስራሕን ካብ ትኪ ናጻ ምግባርን።",
        "ሽጋራ ምሉእ ብምሉእ ምቚራጽ፡ መርመራ ሳንባ፡ ጸቕጢ ደምን ልብን ምግባር።",
        "Sigaaraa xuuxuun nikootiinii fi keemikaalota kumaatamaan lakkaa'aman qaama keessa galchuun sombaa, onnee fi ujummoo dhiigaa miidha.",
        "Sigaaraa kallattiin xuuxuu fi aara sigaaraa namoonni biroo xuuxan hargansuu (second-hand smoke) sababa guddaa dha.",
        "Qufaa walirraa hin cinne, hargansuu ciccituu, dadhabbii fi dhukkubbii qomaa mul'ata; yeroo dheeraaf xuuxuun dhukkuba onnee, istirookii fi kaansarii fida.",
        "Sigaaraa xuuxuu dhiisuu fi manaafi bakka hojii aara irraa bilisa gochuu.",
        "Sigaaraa guutummaatti dhiisuu; qorannoo sombaa, dhiibbaa dhiigaa fi onnee gochuu.",
        "Sigaarka oo la cabbo wuxuu jirka geliyaa nikootiin iyo kumanaan kiimikooyin sun ah oo keena kansar, wuxuuna waxyeelleeyaa sambabka iyo wadnaha.",
        "Cabitaanka tooska ah ee sigaarka ama tubaakada iyo neefsashada qiiqa sigaarka dadka kale cabbaan ayaa sabab u ah.",
        "Qufac joogto ah, neefsasho gaaban, daal iyo xanuun laabta ah ayaa dhaca; cabitaanka muddada dheer wuxuu keenaa cudur sambab, wadne-xanuun, istaroog iyo kansar.",
        "Ha bilaabin cabitaanka sigaarka, ka dhig guriga iyo goobta shaqada meelo qiiqoodu ka fog yahay oo dhiirrigeli caadooyin caafimaad leh.",
        "Jooji sigaarka gabi ahaanba—joojintiisu xilli kasta waxay faa'iido u leedahay caafimaadka—oo samee baaritaan sambab, dhiig-kar iyo wadne."
    ),
    (
        "በመጠጥ (አልኮል) ምክንያት የሚመጡ በሽታዎች",
        "የአልኮል / የመጠጥ ጉዳቶች (Alcohol-Related Diseases)",
        "Alcohol-Related Diseases",
        "ጉድኣት ኣልኮል", "Miidhaa Alkoolii", "Dhibaatooyinka Alkoolka",
        "single",
        {"photo": "assets/Alcohol-Related Diseases.png", "photoCaption": "የአልኮል (መጠጥ) አጠቃቀም በሰውነት ላይ የሚያስከትለው ተጽዕኖ (Alcohol-Related Diseases)"},
        "የአልኮል መጠጥን አዘውትሮ ወይም ከመጠን በላይ መጠቀም በጉበት፣ በአንጎል፣ በጨጓራ፣ በልብና በአእምሮ ጤንነት ላይ ጉዳት ያደርሳል።",
        "ከፍተኛ መጠን ያለው አልኮል በአንድ ጊዜ ወይም በተደጋጋሚ መጠጣት፣ በባዶ ሆድ መጠጣት እና የአልኮል ጥገኝነት ዋና ምክንያቶች ናቸው።",
        "የጉበት ህመም ወይም ቢጫነት፣ የጨጓራ ማቃጠል/ህመም/ማስታወክ፣ የደም ግፊት መጨመር፣ የእንቅልፍ መዛባት እና የማስታወስ ችግር ይታያሉ።",
        "አልኮልን ማቆም ወይም መጠንን በጥብቅ መገደብ፤ ከማሽከርከር ወይም አደገኛ ስራ ከመስራት በፊት አለመጠጣት። ጭንቀትን በጤናማ መንገድ መቋቋም።",
        "አልኮልን ማቆም ወይም በከባድ ጥገኝነት ጊዜ በሕክምና ባለሙያ እገዛ ማቆም። የጉበት፣ የጨጓራና የደም ግፊት ምርመራ ማድረግ።",
        "Frequent or heavy alcohol use can harm the liver, brain, stomach, heart, and mental well-being.",
        "Drinking large amounts at once or repeatedly, drinking on an empty stomach, and alcohol dependence are key causes.",
        "Liver discomfort or yellowing, stomach pain/nausea/vomiting, raised blood pressure, poor sleep, and memory or mood issues may occur.",
        "Avoid or strictly limit alcohol, never drink before driving or hazardous tasks, and use healthy stress coping habits.",
        "Stop alcohol use—seeking medical support if withdrawal occurs—and get liver, stomach, and blood pressure checks.",
        "ኣልኮል ብዝሒ ወይ ቀጻሊ ምስታይ ንጉበት፡ ሓንጎል፡ ጨጉሪ፡ ልብን ኣእምሮኣዊ ጥዕናን ይጎድእ።",
        "ብዝሒ ኣልኮል ብሓንሳብ ወይ ብተደጋጋሚ ምስታይ፡ ብጥምየት ምስታይን ጥገኝነት ኣልኮልን ቀንዲ ምኽንያታት እዮም።",
        "ቃንዛ ጉበት ወይ ቢጫነት፡ ቃንዛ ጨጉሪ/ምትፋእ፡ ምውሳኽ ጸቕጢ ደም፡ ምዝባዕ ድቃስን ጸገም ምዝካርን ይርአ።",
        "ኣልኮል ምቚራጽ ወይ ምውሳን፡ ቅድሚ ምዝዋር መኪና ዘይምስታይን ጭንቀት ብጥዑይ መንገድ ምቍጽጻርን።",
        "ኣልኮል ምቚራጽ፡ መርመራ ጉበት፡ ጨጉርን ጸቕጢ ደምን ምግባርን ሓኪም ምምኽርን።",
        "Alkoolii baay'isuu ykn yeroo hundaa dhuguun tiruu, sammuu, garaacha, onnee fi fayyaa sammuu miidha.",
        "Alkoolii hedduu yeroo tokkotti ykn deddeebi'anii dhuguu, garaa duwwaatti dhuguu fi itti araaramuu sababoota ijoo dha.",
        "Dhukkubbii tiruu ykn keelloo ta'uu, dhukkubbii garaachaa/ol-deebisuu, dhiibbaan dhiigaa dabaluu, hirribni dhabamuu fi rakkoo yaadannoo mul'ata.",
        "Alkoolii dhiisuu ykn baay'ee daangessuu, osoo hin oofiiniin dura dhuguu dhiisuu fi dhiphina karaa fayyaa qabeessaan furuu.",
        "Alkoolii dhiisuu; qorannoo tiruu, garaachaa fi dhiibbaa dhiigaa gochuu fi ogeessa fayyaa mariisuu.",
        "Cabitaanka khamriga oo joogto ah ama badan wuxuu waxyeelleeyaa beerka, maskaxda, caloosha, wadnaha iyo caafimaadka maskaxda.",
        "Cabitaanka khamri badan hal mar ama si joogto ah, cabitaanka calool madhan iyo la qabsiga khamriga ayaa sababaha ugu waaweyn ah.",
        "Xanuunka beerka ama cagaarshow, xanuun caloosha/lalabo/matag, cadaadiska dhiigga oo kaca, hurdo la'aan iyo dhibaato xasuus ayaa dhici kara.",
        "Ka fogow ama aad u xaddid khamriga, ha cabin ka hor intaadan baabuur wadin ama shaqo halis ah qaban oo isticmaal habab caafimaad leh oo lagu wajaho walaaca.",
        "Jooji khamriga—raadso caawimaad caafimaad haddii calaamado ka-joojin ah yimaadaan—oo samee baaritaanka beerka, caloosha iyo cadaadiska dhiigga."
    ),
    (
        "በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች",
        "በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs)",
        "Sexually Transmitted Infections (STIs)",
        "ብርኽሰት ጾታዊ ርክብ ዝመሓላለፉ ሕማማት", "Dhukkuboota Walqunnamtii Saalaatiin Daddarban", "Cudurrada Galmada Laga Qaado",
        "single",
        {"photo": "assets/STI.png", "photoCaption": "በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች ጉዳቶችና ጥንቃቄ (STIs)"},
        "በግብረ ሥጋ ግንኙነት የሚተላለፉ በሽታዎች (STIs) በዋናነት ጥንቃቄ በጎደለው የግብረ ሥጋ ግንኙነት ከሰው ወደ ሰው የሚተላለፉ ኢንፌክሽኖች ናቸው።",
        "ያለ ኮንዶም የሚደረግ የግብረ ሥጋ ግንኙነት፣ ብዙ አጋሮች መኖር እና የምርመራ እጥረት ዋና ምክንያቶች ናቸው። በደም ወይም ከእናት ወደ ልጅም ሊተላለፉ ይችላሉ።",
        "ያልተለመደ የብልት ፈሳሽ፣ የሽንት ማቃጠል ወይም ህመም፣ ቁስለት/ሽፍታ/ማሳከክ ወይም የታችኛው ሆድ ህመም ሊታይ ይችላል፤ ብዙ ጊዜ ምልክት ሳይታይም ሊቆይ ይችላል።",
        "ኮንዶምን በትክክልና አዘውትሮ መጠቀም፣ በአንድ ታማኝ አጋር መወሰን እና ምርመራና ተገቢ ክትባቶችን መጠቀም።",
        "ራስን በራስ ያልተረጋገጠ መድኃኒት አለመውሰድ፤ ወደ ጤና ተቋም ሄዶ ምርመራና ህክምና ማግኘት እና የቅርብ አጋርን (partner) ማሳከም።",
        "Sexually transmitted infections (STIs) are infections passed mainly through unprotected sexual contact from one person to another.",
        "Unprotected sex (without condoms), multiple partners, and lack of testing are key causes; some can also spread via blood or from mother to baby.",
        "Unusual genital discharge, burning/painful urination, sores/bumps/rashes/itching, or lower abdominal pain may occur, often without early symptoms.",
        "Use condoms consistently and correctly, stay faithful to one partner, and get regular testing and relevant vaccines.",
        "Avoid self-medication; get proper clinic testing and treatment, abstain until cured/treated as advised, and have your partner(s) evaluated too.",
        "ብጾታዊ ርክብ ዝመሓላለፉ ሕማማት (STIs) ብቐንዲ ብዘይ ጥንቃቐ ዝግበር ጾታዊ ርክብ ካብ ሰብ ናብ ሰብ ዝመሓላለፉ ረኽስታት እዮም።",
        "ብዘይ ኮንዶም ዝግበር ርክብ፡ ብዙሓት መሻርኽቲ ምህላውን ምርመራ ዘይምግባርን ቀንዲ ምኽንያታት እዮም።",
        "ዘይልሙድ ፈሳሲ፡ ምንዳድ ወይ ቃንዛ ሽንቲ፡ ቁስሊ/ሕክክ ወይ ቃንዛ ታሕታይ ከብዲ ክርአ ይኽእል፤ ሓድሓደ ግዜ ምልክት ከይሃበ ይጸንሕ።",
        "ኮንዶም ብግቡእን ቀጻልን ምጥቃም፡ ኣብ ሓደ እሙን መሻርኽቲ ምውሳንን ምርመራ ምግባርን።",
        "ብርእስኻ መድሃኒት ዘይምውሳድ፡ ናብ ትካል ጥዕና ኸይድካ ምርመራን ሕክምናን ምርካብን መሻርኽቲ ምሕካምን።",
        "Dhukkuboonni walqunnamtii saalaatiin daddarban (STIs) irra caalaa walqunnamtii saalaa of eeggannoo hin qabneen nama irraa namatti darbu.",
        "Walqunnamtii saalaa koondomii malee gochuu, hiriyaa hedduu qabaachuu fi qorannoo dhabuu sababoota ijoo dha.",
        "Dhangala'aan qaama saalaa addaa addaa, yeroo fincaanii gubachuu ykn dhukkubbuu, madaa/fincila/dhukkubbii garaa jalaa mul'achuu danda'a.",
        "Koondomii sirriitti yeroo hunda fayyadamuu, hiriyaa tokkoof amanamuu fi qorannoo gochuu.",
        "Qoricha ofii keenyaaf osoo hin qoratamin fudhachuu dhiisuu; gara dhaabbata fayyaa deemuun yaalamuu fi hiriyaa ofiis yaalchisuu.",
        "Cudurrada galmada laga qaado (STIs) waxaa inta badan la isugu gudbiyaa galmo aan lahayn taxaddar ku filan.",
        "Galmo aan cinjir lahayn, lamaane badan iyo baaritaan la'aan ayaa sababaha ugu waaweyn ah; dhiigga ama hooyada ilmahana way u gudbi karaan.",
        "Dheecaan aan caadi ahayn, gubasho ama xanuun marka la kaadinayo, nabar/cuncun ama xanuun caloosha hoose ah ayaa iman kara.",
        "Isticmaal cinjir si joogto ah oo sax ah, ku ekaan lammaane aamin ah oo samee baaritaan caafimaad.",
        "Ha qaadan dawo aan baaritaan lagu samayn; u tag xarun caafimaad si laguugu baaro oo laguu daweeyo, lammaanahaagana ha la daweeyo."
    ),
    (
        "ተላላፊ ኢንፌክሽን እና ትኩሳት",
        "ትኩሳት እና ኢንፌክሽን (Fever & Infection)",
        "Fever & Infection",
        "ረስንን ረኽስን", "Ho'ina Qaamaa fi Infekshinii", "Qandho iyo Caabuq",
        "single",
        {"photo": "assets/fever & Infection.png", "photoCaption": "ትኩሳት እና ኢንፌክሽን ምልክቶችና ጥንቃቄ (Fever & Infection)"},
        "ትኩሳት የሰውነት ሙቀት ከመደበኛው መጠን ከፍ ማለት ሲሆን ብዙውን ጊዜ ሰውነት ከቫይረስ፣ ከባክቴሪያ ወይም ከሌላ ኢንፌክሽን ጋር እየታገለ መሆኑን ያሳያል።",
        "የመተንፈሻ ኢንፌክሽን፣ ወባ፣ የተበከለ ውሃ ወይም ምግብ የሚያስከትሉ የሆድ ኢንፌክሽኖች፣ የሽንትና የቁስል ኢንፌክሽኖች ምክንያት ሊሆኑ ይችላሉ።",
        "የሙቀት መጨመር፣ ብርድ ብርድ ማለት ወይም መንቀጥቀጥ፣ ራስ ምታት፣ የሰውነት ህመም፣ ድካምና ላብ ይታያሉ። ካልታከመ የውሃ መሟጠጥ ወይም ከባድ ኢንፌክሽን ሊያስከትል ይችላል።",
        "እጅን በሳሙናና በውሃ መታጠብ፣ ንጹሕ ውሃ መጠጣት፣ ምግብን በደንብ ማብሰል፣ የወባ መከላከያ መጠቀም እና ክትባቶችን በወቅቱ መውሰድ።",
        "በቂ ውሃና ፈሳሽ መውሰድና እረፍት ማድረግ። በጣም ከፍተኛ ወይም የቆየ ትኩሳት፣ ከባድ ራስ ምታት፣ የአንገት ጥብደት፣ ማስታወክ ወይም የትንፋሽ ማጠር ካለ ወዲያውኑ ወደ ሆስፒታል መሄድ።",
        "Fever is a rise in body temperature above normal, commonly indicating that the body is fighting a viral, bacterial, or other infection.",
        "Respiratory infections, malaria, food/waterborne gastrointestinal infections, urinary infections, and wound infections are common causes.",
        "Higher temperature, chills or shivering, headache, body aches, fatigue, and sweating occur; untreated severe infection can cause dehydration or serious illness.",
        "Wash hands with soap and water, drink clean water, cook food thoroughly, use malaria protection where needed, and stay vaccinated.",
        "Stay hydrated and rest; seek urgent hospital care for very high or persistent fever, severe headache, stiff neck, vomiting, or breathing trouble.",
        "ረስኒ ሙቐት ሰብነት ካብ ልሙድ ክብር ምብዛሕ ኮይኑ፡ መብዛሕትኡ ግዜ ሰብነት ምስ ረኽሲ ይቃለስ ከምዘሎ የርኢ።",
        "ረኽሲ ምስትንፋስ፡ ዓሶ፡ ብዝተበከለ ማይ ወይ መግቢ ዝመጽእ ረኽሲ ከብዲ፡ ረኽሲ ሽንትን ቍስልን ምኽንያት ክኾኑ ይኽእሉ።",
        "ምውሳኽ ሙቐት፡ ምንቅጥቃጥ/ቁሪ ምስማዕ፡ ሕማም ርእሲ፡ ሕማም ሰብነት፡ ድኻምን ረሃጽን ይርአ።",
        "ኢድ ብሳሙናን ማይን ምሕጻብ፡ ጽሩይ ማይ ምስታይ፡ ምግቢ ብግቡእ ምብሳል፡ መከላኸሊ ዓሶ ምጥቃምን ክታበት ምውሳድን።",
        "እኹል ፈሳስ ምስታይን ምዕራፍን፤ ልዑል ወይ ነዊሕ ዝጸንሐ ረስኒ፡ ጽኑዕ ሕማም ርእሲ ወይ ሕጽረት ትንፋስ እንተሃልዩ ቀልጢፍካ ናብ ሆስፒታል ምኻድ።",
        "Ho'inni qaamaa (Fever) ol ka'uu hoo'a qaamaa yoo ta'u, yeroo baay'ee qaamni infekshinii vaayirasii ykn baakteeriyaa wajjin wal'aansoo qabaachuu agarsiisa.",
        "Infekshinii hargansuu, busaa, nyaataa fi bishaan faalame irraa dhufu, infekshinii fincaanii fi madaa sababoota ta'uu danda'u.",
        "Hoo'a qaamaa dabaluu, hollachuu/qorra itti dhaga'amuu, bowwoo mataa, dhukkubbii qaamaa, dadhabbii fi dafqa mul'ata.",
        "Harka saamunaa fi bishaaniin dhiqachuu, bishaan qulqulluu dhuguu, nyaata sirriitti bilcheessuu, ittisa busaa fayyadamuu fi talaallii fudhachuu.",
        "Dhangala'aa gahaa dhuguu fi boqochuu; ho'ina qaamaa baay'ee guddaa ykn yeroo dheeraa ture, bowwoo mataa cimaa ykn hargansuu ciccituu yoo mudate dafanii gara hospitaalaa deemu.",
        "Qandhoowgu waa kororka heerkulka jirka oo ka sarreeya inta caadiga ah, badanaana waxay muujisaa in jirku la tacaalayo caabuq.",
        "Caabuqa neefsashada, duumada, caabuqa caloosha ee ka dhasha biyo ama cunto wasakhaysan, caabuqa kaadida iyo nabarada ayaa keeni kara.",
        "Heerkulka oo kaca, gariir/dhaxan, madax-xanuun, xanuun jirka ah, daal iyo dhidid ayaa dhaca.",
        "Gacmaha ku dhaq saabuun iyo biyo, cab biyo nadiif ah, si fiican u kari cuntada, isticmaal ka-hortagga duumada oo qaado tallaalka.",
        "Cab dareere ku filan oo naso; raadi daryeel isbitaal oo degdeg ah haddii qandho aad u sarreysa ama joogto ah, madax-xanuun daran ama neefsasho la'aan timaado."
    ),
    (
        "ሥር የሰደድ የደም ሥር በሽታ",
        "የደም ግፊት (Hypertension)",
        "Hypertension",
        "ልዑል ጸቕጢ ደም", "Dhiibbaa Dhiigaa Ol'aanaa", "Dhiig-kar",
        "single",
        {"photo": "assets/Hypertension.png", "photoCaption": "ከፍተኛ የደም ግፊት እና መከላከያ (Hypertension)"},
        "የደም ግፊት (Hypertension) ደም በደም ስሮች ውስጥ የሚያሳልፈው ግፊት ለረጅም ጊዜ ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ሲሆን በየጊዜው መለካት በጣም አስፈላጊ ነው።",
        "ከፍተኛ የጨው አጠቃቀም፣ የአካል እንቅስቃሴ ማነስ፣ ከመጠን በላይ ውፍረት፣ ጭንቀት፣ ሲጋራና አልኮል እንዲሁም እድሜና የቤተሰብ ታሪክ ተጽዕኖ አላቸው።",
        "ብዙ ጊዜ ምንም ምልክት ሳያሳይ ሊቆይ ይችላል፤ ግፊቱ በጣም ከፍ ሲል ራስ ምታት፣ ማዞር፣ የእይታ መደበዝ ወይም የደረት ህመም ሊታይ ይችላል። ካልተቆጣጠሩ ስትሮክ፣ የልብ ድካምና የኩላሊት ጉዳት ያስከትላል።",
        "ጨውና ጨዋማ/የተቀነባበሩ ምግቦችን መቀነስ፣ አትክልትና ፍራፍሬ ማብዛት፣ የአካል እንቅስቃሴ ማድረግ፣ ሲጋራና አልኮል ማስወገድ እና የደም ግፊትን መለካት።",
        "በሐኪም የታዘዙ መድኃኒቶችን በየቀኑ በትክክል መውሰድ (ያለሐኪም አለማቋረጥ)። ከባድ ራስ ምታት፣ የደረት ህመም ወይም የአካል ድክመት ካለ አስቸኳይ እርዳታ ማግኘት።",
        "Hypertension is a chronic condition in which blood pressure in the arteries remains elevated over time; regular checks are essential.",
        "High salt intake, physical inactivity, excess weight, stress, smoking, alcohol, age, and family history contribute to high blood pressure.",
        "Often symptomless early on; very high pressure may cause headache, dizziness, blurred vision, or chest discomfort, and untreated it raises risks of stroke, heart attack, and kidney damage.",
        "Reduce salt and processed foods, eat more vegetables and fruits, stay active, avoid smoking and excess alcohol, and check blood pressure regularly.",
        "Take prescribed blood pressure medications daily without stopping on your own, and seek emergency care for severe headache, chest pain, or weakness.",
        "ልዑል ጸቕጢ ደም ንነዊሕ እዋን ጸቕጢ ደም ኣብ መትረብ ደም ልዕል ኢሉ ዝጸንሓሉ ስር ዝሰደደ ኩነታት እዩ።",
        "ብዝሒ ጨው፡ ሕጽረት ምንቅስቓስ ኣካላት፡ ዝያዳ ክብደት፡ ጭንቀት፡ ሽጋራን ኣልኮልን ተጽዕኖ ኣለዎም።",
        "መብዛሕትኡ ግዜ ምልክት ከይሃበ ይጸንሕ፤ ልዑል ምስ ዝኸውን ሕማም ርእሲ፡ ምዙርባዕ፡ ምድብታብ ራእይ ወይ ቃንዛ ሕቑፊ ክርአ ይኽእል።",
        "ጨው ምንካይ፡ ኣሕምልትን ፍረታትን ምብዛሕ፡ ምንቅስቓስ ኣካላት ምግባር፡ ሽጋራን ኣልኮልን ምውጋድን ጸቕጢ ደም ምዕቃንን።",
        "ብሓኪም ዝተኣዘዙ መድሃኒታት ኣብ ኩሉ መዓልቲ ብግቡእ ምውሳድ፤ ጽኑዕ ሕማም ርእሲ ወይ ቃንዛ ሕቑፊ እንተሃልዩ ህጹጽ ሓገዝ ምርካብ።",
        "Dhiibbaan dhiigaa ol'aanaa yeroo dheeraaf dhiibbaan dhiigaa ujummoo dhiigaa keessaa ol ka'ee turu dha; yeroo hundaa safaruun barbaachisaa dha.",
        "Soogidda baay'isuu, sochii qaamaa dhabuu, ulfaatina dabaluu, dhiphina, sigaaraa fi alkoolii dhiibbaa dhiigaa ni dabalu.",
        "Yeroo baay'ee mallattoo malee turuu danda'a; yoo baay'ee ol ka'e bowwoo mataa, gaggabdoo, ija jaamuu ykn dhukkubbii qomaa fiduu danda'a.",
        "Soogidda hir'isuu, kuduraa fi muduraa baay'isuu, sochii qaamaa gochuu, sigaaraa fi alkoolii dhiisuu fi dhiibbaa dhiigaa safaruu.",
        "Qoricha dhiibbaa dhiigaa ogeessaan ajajame guyyaa guyyaan fudhachuu; bowwoo mataa cimaa ykn dhukkubbii qomaa yoo mudate gargaarsa hatattamaa barbaaduu.",
        "Dhiig-karku waa xaalad daba-dheeraataa ah oo cadaadiska dhiigga ee xididada dhiigga uu kor u kaco muddo dheer; baaritaan joogto ah ayaa muhiim ah.",
        "Cusbada oo la badiyo, jimicsi la'aan, miisaan siyaado ah, walaac, sigaarka iyo khamriga ayaa sababa dhiig-karka.",
        "Badanaa calaamado ma muujiyo bilowga; haddii uu aad u kaco waxaa iman kara madax-xanuun, wareer, aragga oo xumaada ama xanuun laabta ah.",
        "Yaree cusbo iyo cuntooyinka warshadaysan, cun khudrad iyo miro badan, samee jimicsi, ka fogow sigaarka iyo khamriga oo cabbir cadaadiska dhiigga.",
        "Qaado dawooyinka dhiig-karka maalin walba sida uu dhakhtarku qoray; raadi gargaar degdeg ah haddii madax-xanuun daran ama xanuun laabta ah ku qabto."
    ),
    (
        "ሥር የሰደድ የሜታቦሊዝም በሽታ",
        "የስኳር በሽታ (Diabetes Mellitus)",
        "Diabetes Mellitus",
        "ሕማም ሽኮር", "Dhukkuba Sukkaaraa", "Macaanka (Diabetes)",
        "single",
        {"photo": "assets/diabetes.png", "photoCaption": "የስኳር በሽታ ምልክቶችና ቁጥጥር (Diabetes Mellitus)"},
        "የስኳር በሽታ ሰውነት በቂ ኢንሱሊን ባለማምረቱ ወይም በአግባቡ ባለመጠቀሙ በደም ውስጥ ያለ የስኳር (ግሉኮስ) መጠን ከፍ ብሎ የሚቆይበት ሥር የሰደድ ሁኔታ ነው።",
        "የቤተሰብ ታሪክ፣ ከመጠን በላይ ክብደት፣ የአካል እንቅስቃሴ ማነስና የአመጋገብ ልማድ ለType 2 ስኳር በሽታ ተጋላጭነትን ይጨምራሉ። በType 1 እና በእርግዝና ወቅትም ሊከሰት ይችላል።",
        "የውሃ ጥማት መብዛት፣ ተደጋጋሚ ሽንት፣ ከፍተኛ ረሃብ ወይም ክብደት መቀነስ፣ ድካም፣ የእይታ መቀነስ እና ቁስል በቶሎ አለመዳን ይታያሉ። ካልተቆጣጠሩ በዓይን፣ በኩላሊት፣ በነርቭና በልብ ላይ ጉዳት ያደርሳል።",
        "ጤናማ ክብደት መጠበቅ፣ አዘውትሮ የአካል እንቅስቃሴ ማድረግ፣ ስኳርና የተጣሩ ምግቦችን መቀነስ፣ የተመጣጠነ ምግብ መመገብ እና የደም ስኳር መመርመር።",
        "የታዘዙ መድኃኒቶችን ወይም ኢንሱሊንን በሐኪም መመሪያ መውሰድ፣ የደም ስኳርን መቆጣጠር፣ የእግር ንጽህና ማድረግ እና የስኳር መጠን በጣም ሲለዋወጥ ፈጣን እርዳታ ማግኘት።",
        "Diabetes mellitus is a chronic condition in which blood sugar stays high because the body does not make enough insulin or use it effectively.",
        "Family history, excess weight, physical inactivity, and diet patterns raise Type 2 diabetes risk; it can also occur in Type 1 or during pregnancy.",
        "Increased thirst, frequent urination, increased hunger or weight loss, fatigue, blurred vision, and slow-healing sores may occur; uncontrolled diabetes can harm eyes, kidneys, nerves, and heart.",
        "Maintain a healthy weight, stay physically active, limit sugary and refined foods, eat balanced meals, and check blood sugar when advised.",
        "Take prescribed medicines or insulin as directed, monitor blood sugar, care for your feet daily, and seek prompt help for severe highs or lows.",
        "ሕማም ሽኮር ሰብነት እኹል ኢንሱሊን ስለዘይፈጥር ወይ ብግቡእ ስለዘይጥቀም ጸቕጢ ሽኮር ኣብ ደም ልዕል ኢሉ ዝጸንሓሉ ሕማም እዩ።",
        "ታሪኽ ስድራቤት፡ ዝያዳ ክብደት፡ ሕጽረት ምንቅስቓስን ልምዲ ኣመጋግባን ተጋላጽነት ይውስኹ።",
        "ጽምኢ ማይ ምብዛሕ፡ ቀጻሊ ሽንቲ፡ ጥምየት ወይ ምንካይ ክብደት፡ ድኻምን ቍስሊ ቀልጢፉ ዘይምሕዋይን ይርአ።",
        "ጥዑይ ክብደት ምሕላው፡ ምንቅስቓስ ኣካላት ምግባር፡ ሽኮር ምንካይን ጸቕጢ ሽኮር ምምርማርን።",
        "ዝተኣዘዙ መድሃኒታት ወይ ኢንሱሊን ብትእዛዝ ሓኪም ምውሳድ፡ ጽምቚ እግሪ ምሕላው ሽኮር ኣብ ዝልወጥ ህጹጽ ሓገዝ ምርካብ።",
        "Dhukkubni sukkaaraa yeroo dheeraaf sukkaalli dhiigaa ol ka'ee turuu dha sababa qaamni insuuliinii gahaa hin oomishine ykn sirriitti hin fayyadamneef.",
        "Seenaa maatii, ulfaatina dabaluu, sochii qaamaa dhabuu fi nyaata sukkaaraa baay'isuu carraa dhukkuba sukkaaraa ni dabalu.",
        "Dheebuu bishaanii baay'achuu, yeroo baay'ee fincaa'uu, beela'uu ykn ulfaatinni hir'achuu, dadhabbii fi madaan dafee fayyuu dhabuu mul'ata.",
        "Ulfaatina madaalawaa eeggachuu, sochii qaamaa gochuu, sukkaara hir'isuu, nyaata madaalawaa nyaachuu fi sukkaara dhiigaa sakatta'uu.",
        "Qoricha ykn insuuliinii ogeessaan ajajame fudhachuu, sukkaara to'achuu, miila eeggachuu fi yoo sukkaalli baay'ee ol ka'e ykn gadi bu'e dafanii yaalamuu.",
        "Macaanku (Diabetes) waa xaalad daba-dheeraataa ah oo sonkorta dhiiggu ay sarreeyso maadaama jirku uusan soo saarayn ama uusan si fiican uga faa'iidaysanayn insulinta.",
        "Taariikhda qoyska, miisaan siyaado ah, jimicsi la'aan iyo cuntooyinka sonkorta badan leh ayaa kordhiya khatarta macaanka.",
        "Harraad badan, kaadin badan, gaajo ama miisaan dhicis, daal, aragga oo daciifa iyo boogaha oo aan si degdeg ah u bogsan ayaa lagu arkaa.",
        "Ilaali miisaan caafimaad qaba, samee jimicsi, yaree sonkorta iyo cuntooyinka la safeeyay, cun cunto dheellitiran oo baar sonkorta dhiigga.",
        "Qaado dawooyinka ama insulinta sida uu dhakhtarku faray, la soco sonkorta, daryeel cagahaaga oo raadi caawimaad degdeg ah marka sonkortu isbeddel weyn samayso."
    ),
    (
        "ድንገተኛ የነርቭና የጭንቅላት ሁኔታ",
        "የጭንቅላት ደም መፍሰስ (Brain Bleed / Hemorrhage)",
        "Brain Bleed / Hemorrhage",
        "ምፍሳስ ደም ኣብ ርእሲ", "Dhiigni Sammuu Keessatti Dhangala'uu", "Dhiig-baxa Maskaxda",
        "single",
        {"photo": "assets/Brain Bleed.png", "photoCaption": "የጭንቅላት ደም መፍሰስ እና የድንገተኛ ምልክቶች (Brain Bleed / Hemorrhage)"},
        "የጭንቅላት ደም መፍሰስ በጭንቅላት ውስጥ ያለ የደም ስር በመፈንዳቱ ደም ወደ አንጎል ወይም በዙሪያው የሚፈስበት ከባድ ድንገተኛ ሁኔታ ሲሆን ፈጣን የሆስፒታል ህክምና ያስፈልገዋል።",
        "ቁጥጥር ያልተደረገለት ከፍተኛ የደም ግፊት ዋነኛ ምክንያት ሊሆን ይችላል። የጭንቅላት አደጋ/ውድቀት፣ የደም ስር ድክመት እና ደም የሚያቀጥኑ መድኃኒቶች ሌሎች ምክንያቶች ናቸው።",
        "ድንገተኛና ከባድ ራስ ምታት፣ ማስታወክ፣ የፊት/የእጅ ወይም የእግር ድንገተኛ ድክመት/መዛል፣ የንግግር ወይም የእይታ ችግር፣ መናወጥ ወይም ራስን መሳት ይታያሉ።",
        "የደም ግፊትን በየጊዜው መቆጣጠር፣ ሲጋራና ከመጠን ያለፈ አልኮል ማስወገድ፣ የደህንነት ቀበቶ/የራስ ቆብ መጠቀም እና የመውደቅ አደጋዎችን መከላከል።",
        "ጊዜ ሳያጠፉ ወዲያውኑ ወደ ሆስፒታል ይውሰዱ፤ ታማሚውን ብቻውን አይተዉ። ያለሐኪም ትዕዛዝ መድኃኒት ወይም ምግብ/ውሃ በግዳጅ አያስገቡ።",
        "A brain bleed (intracranial hemorrhage) is a medical emergency caused by a ruptured blood vessel bleeding into or around the brain, requiring immediate hospital care.",
        "Uncontrolled high blood pressure is a major cause; head injury/falls, blood vessel weaknesses, and blood-thinning medications can also contribute.",
        "Sudden severe headache, vomiting, sudden weakness or numbness in face, arm, or leg, speech or vision changes, seizures, or loss of consciousness can occur.",
        "Control blood pressure regularly, avoid smoking and heavy alcohol, wear seatbelts/helmets as appropriate, and prevent falls.",
        "Go to an emergency hospital immediately, do not leave the person alone, and never force medicines, food, or fluids by mouth without medical instruction.",
        "ምፍሳስ ደም ኣብ ርእሲ መትረብ ደም ኣብ ውሽጢ ርእሲ ብምፍንዳቑ ደም ናብ ሓንጎል ዝፈሰሉ ህጹጽ ኩነታት ጥዕና እዩ።",
        "ልዑል ጸቕጢ ደም፡ ሓደጋ/ውድቀት ኣብ ርእሲ፡ ድኽመት መትረብ ደምን መድሃኒታት ምቅጣን ደምን ምኽንያት ክኾኑ ይኽእሉ።",
        "ሃንደበታዊ ጽኑዕ ሕማም ርእሲ፡ ምትፋእ፡ ድኽመት ገጽ/ኢድ/እግሪ፡ ጸገም ዘረባ ወይ ራእይን ራእሲ ምስሓትን ይርአ።",
        "ጸቕጢ ደም ምቍጽጻር፡ ሽጋራን ኣልኮልን ምውጋድ፡ ቀበቶ ደሕንነት/ቆብ ምጥቃምን ሓደጋ ምውዳቕ ምክልኻልን።",
        "ጊዜ ከይጠፋእካ ቀልጢፍካ ናብ ሆስፒታል ምውሳድ፡ ንሕሙም በይኑ ዘይምሕዳግን መድሃኒት/ፈሳስ ብግዲ ዘይምሃብን።",
        "Dhiigni sammuu keessatti dhangala'uun balaa hatattamaa fayyaa yoo ta'u, dafanii gara hospitaalaa deemuun murteessaa dha.",
        "Dhiibbaa dhiigaa to'achuu dhiisuu, miidhaa mataa/kufaatii, dadhabuu ujummoo dhiigaa fi qoricha dhiiga qal'isu sababoota ta'uu danda'u.",
        "Bowwoo mataa cimaa tasa dhufu, ol-deebisuu, dadhabuu fuulaa/harkaa/miilaa, rakkoo dubbii ykn argaa fi of wallaaluu mul'ata.",
        "Dhiibbaa dhiigaa safaruu, sigaaraa fi alkoolii dhiisuu, wixinee nageenyaa/koofiyyaa fayyadamuu fi kufaatii ittisu.",
        "Yeroo osoo hin fixin dafanii gara hospitaalaa geessuu, nama dhukkubsate kophaa hin dhiisuu fi dirqamaan qoricha/nyaata hin kennin.",
        "Dhiig-baxa maskaxda waa xaalad caafimaad oo degdeg ah oo ka dhalata xidid dhiig oo dillaaca oo dhiig ku shubo maskaxda ama hareeraheeda.",
        "Dhiig-kar aan la xakamayn, dhaawac madaxa/dhicitaan, daciifnimo xididada dhiigga iyo dawooyinka dhiig-qallajinta ayaa sababi kara.",
        "Madax-xanuun degdeg ah oo daran, matag, daciifnimo wajiga/gacanta/lugta ah, dhibaato hadal ama arag ah, suuxdin ama miyir-beel ayaa dhaca.",
        "La soco cadaadiska dhiigga, ka fogow sigaarka iyo khamriga, xiro suunka badbaadada/koofiyadda oo ka taxaddar dhicitaanka.",
        "Ula carar isbitaalka isla markiiba, ha kaga tegin qofka keligiis, hana siin dawo ama cunto/cabitaan khasab ah amar dhakhtar la'aantiis."
    ),
    (
        "ድንገተኛ የልብ ሁኔታ",
        "የልብ ስራ ማቆም (Cardiac Arrest)",
        "Cardiac Arrest",
        "ምቁራጽ ስራሕ ልቢ", "Dhaabbachuu Hojii Onnee", "Wadnaha oo Istaaga",
        "single",
        {"photo": "assets/cardiac-arrest.png", "photoCaption": "የልብ ስራ ማቆም እና አስቸኳይ እርዳታ (Cardiac Arrest)"},
        "የልብ ስራ ማቆም (Cardiac Arrest) የልብ የኤሌክትሪክ ስርዓት በድንገት በመቋረጡ ልብ ደም የመርገጥ ስራውን የሚያቆምበት እጅግ አስቸኳይ ሁኔታ ሲሆን ፈጣን እርዳታ ህይወት ያድናል።",
        "የልብ የደም ስር በሽታ/የልብ ድካም እና ከባድ የልብ ምት መዛባት ዋነኛ ምክንያቶች ናቸው። የልብ ጡንቻ ድክመት፣ ከባድ የትንፋሽ እጥረት ወይም አደጋ ሊያስከትሉት ይችላሉ።",
        "ድንገት ራስን መሳትና ምላሽ አለመስጠት፣ መደበኛ አተነፋፈስ መቋረጥ እና የልብ ምት አለመኖር በፍጥነት ይታያሉ። በጥቂት ደቂቃዎች ውስጥ እርዳታ ካላገኘ ለሞት ይዳርጋል።",
        "የደም ግፊትን፣ የስኳርንና የኮሌስትሮል መጠንን መቆጣጠር፤ ሲጋራ ማቆም፣ ጤናማ አመጋገብና ስፖርት መከተል እና የCPR የመጀመሪያ እርዳታ ክህሎት መማር።",
        "ወዲያውኑ የድንገተኛ ሕክምና እርዳታ ይጥሩ። ሰውየው ምላሽ የማይሰጥና በትክክል የማይተነፍስ ከሆነ የCPR የደረት መጭመቂያ በፍጥነት ይጀምሩ እና ወደ ሆስፒታል ያድርሱ።",
        "Cardiac arrest is a life-threatening emergency in which the heart suddenly stops pumping blood due to an electrical malfunction, requiring immediate action.",
        "Coronary artery disease/heart attack and dangerous heart rhythm disturbances are leading causes; weakened heart muscle, severe breathing failure, or trauma can also trigger it.",
        "Sudden collapse with unresponsiveness, absent or abnormal breathing, and no pulse occur rapidly; without help within minutes, brain injury or death can follow.",
        "Control blood pressure, blood sugar, and cholesterol, avoid smoking, maintain healthy diet and exercise, and learn CPR.",
        "Call emergency services immediately, start chest compressions (CPR) right away if unresponsive and not breathing normally, and get urgent hospital care.",
        "ምቁራጽ ስራሕ ልቢ ኤሌክትሪካዊ ስርዓት ልቢ ሃንደበት ብምቁራጹ ልቢ ደም ምንፋሕ ደው ዝብለሉ ህጹጽ ኩነታት እዩ።",
        "ሕማም መትረብ ደም ልቢ/ድኻም ልቢ፡ ምዝባዕ ምት ልቢ፡ ድኽመት ጭዋዳ ልቢ ወይ ሓደጋ ምኽንያት ክኾኑ ይኽእሉ።",
        "ሃንደበት ራእሲ ምስሓት፡ ምቁራጽ መደበኛ ምስትንፋስን ምስኣን ምት ልብን ይርአ።",
        "ጸቕጢ ደም፡ ሽኮርን ኮሌስትሮልን ምቍጽጻር፡ ሽጋራ ምቚራጽ፡ ጥዑይ መግብን ስፖርትን ምትካልን CPR ምምሃርን።",
        "ብቕልጡፍ ህጹጽ ሓገዝ ምጽዋዕ፤ ሰብ ምላሽ እንተዘይሃበን እንተዘይተንፈሰን ቀልጢፍካ CPR ምጅማርን ናብ ሆስፒታል ምብጻሕን።",
        "Dhaabbachuun hojii onnee yeroo tasaa onneen dhiiga raabsuu dhaabu yoo ta'u, gargaarsa hatattamaa lubbuu oolcha.",
        "Dhukkuba ujummoo dhiigaa onnee/dadhabuu onnee, jeequmsa rukuttaa onnee fi balaa tasaa sababa ta'uu danda'u.",
        "Tasa of wallaaluu fi deebii dhabuu, hargansuu dhaabachuu fi rukuttaan onnee dhabamuu dafee mul'ata.",
        "Dhiibbaa dhiigaa, sukkaara fi koolestroolii to'achuu, sigaaraa dhiisuu, sochii qaamaa gochuu fi gargaarsa jalqabaa CPR barachuu.",
        "Dafanii gargaarsa hatattamaa waamuu; yoo namichi deebii hin kennine fi hin harganne dafanii CPR jalqabuu fi gara hospitaalaa geessuu.",
        "Wadnaha oo istaaga waa xaalad degdeg ah oo nafta halis gelisa halkaas oo wadnuhu si lama filaan ah u joojiyo shaqadii uu dhiigga ku pump-garaynayay.",
        "Cudurka xididada wadnaha/wadnaha oo xanuunsada, garaaca wadnaha oo khalkhalma ama dhaawac degdeg ah ayaa sababi kara.",
        "Miyir-beel degdeg ah iyo jawaab la'aan, neefsashada oo joogsata iyo garaaca wadnaha oo la waayo ayaa dhaca.",
        "Xakamee dhiig-karka, sonkorta iyo kolestaroolka, jooji sigaarka, cun cunto caafimaad leh, jimicso oo baro gargaarka degdegga ah (CPR).",
        "Wac adeegga degdegga ah isla markiiba; haddii qofku uusan jawaab celin oo uusan si caadi ah u neefsanayn bilow CPR degdeg ah oo gaarsii isbitaal."
    ),
]

for item in extra_topics:
    cat, name, en_n, ti_n, om_n, so_n, mode, media = item[:8]
    a1, a2, a3, a4, a5 = item[8:13]
    e1, e2, e3, e4, e5 = item[13:18]
    t1, t2, t3, t4, t5 = item[18:23]
    o1, o2, o3, o4, o5 = item[23:28]
    s1, s2, s3, s4, s5 = item[28:33]

    entry = {
        "category": cat,
        "name": name,
        "en_name": en_n,
        "ti_name": ti_n,
        "om_name": om_n,
        "so_name": so_n,
        "mode": mode,
        "am": {
            "h1": "1. መግቢያና ምንነት", "b1": [a1],
            "h2": "2. የሚተላለፍበት መንገድና ምክንያት", "b2": [a2],
            "h3": "3. ምልክቶችና ችግሮች", "b3": [a3],
            "h4": "4. መከላከያ", "b4": [a4],
            "h5": "5. ከተያዙ በኋላ ምን ይደረጋል?", "b5": [a5],
        },
        "en": {
            "h1": f"1. Introduction & Overview — {en_n}", "b1": [e1],
            "h2": "2. Transmission & Causes", "b2": [e2],
            "h3": "3. Symptoms & Complications", "b3": [e3],
            "h4": "4. Prevention", "b4": [e4],
            "h5": "5. What to Do After Exposure / Diagnosis", "b5": [e5],
        },
        "ti": {
            "h1": f"1. መእተዊን ትርጉምን — {ti_n}", "b1": [t1],
            "h2": "2. መንገዲ ምትሕልላፍን ምኽንያታትን", "b2": [t2],
            "h3": "3. ምልክታትን ሳዕቤናትን", "b3": [t3],
            "h4": "4. ምክልኻል", "b4": [t4],
            "h5": "5. ድሕሪ ምሓዝ እንታይ ክግበር ኣለዎ?", "b5": [t5],
        },
        "om": {
            "h1": f"1. Seensa fi Maalummaa — {om_n}", "b1": [o1],
            "h2": "2. Karaa Daddarbaa fi Sababoota", "b2": [o2],
            "h3": "3. Mallattoolee fi Rakkoolee", "b3": [o3],
            "h4": "4. Ittisa", "b4": [o4],
            "h5": "5. Erga Qabamnee Maal Godhuu Qabna?", "b5": [o5],
        },
        "so": {
            "h1": f"1. Hordhac iyo Macnaha — {so_n}", "b1": [s1],
            "h2": "2. Sida uu u Gudbo iyo Sababaha", "b2": [s2],
            "h3": "3. Calaamadaha iyo Dhibaatooyinka", "b3": [s3],
            "h4": "4. Ka-hortagga", "b4": [s4],
            "h5": "5. Maxaa la Sameeyaa Marka la Qaado?", "b5": [s5],
        },
    }
    entry.update(media)
    topics_data.append(entry)

other_lang_titles = {
    "Afar": ("1. Ayroorih Xaylo", "2. Geytimta Kee Sababoota", "3. Malaalah Kee Umaane", "4. Waariso", "5. Kulli Geytimte Way Maay Abna?"),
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
    "Thok Naath": ("1. Cok Teke kede Ti\u00eb\u0308t", "2. Dh\u0254\u0308l Bu\u0254\u0303\u0254\u0303th kede G\u0254\u0303\u0303r", "3. Nyuthni kede Ji\u00eb\u0303\u0303n", "4. Gw\u0254\u0303\u0303k", "5. N\u00eb\u0303m\u00eb\u0303 C\u00e4 M\u00e4\u0304k Ng\u0254\u0303\u0303 B\u00e4 Tim?"),
    "በርታኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
    "ጉሙዝኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
    "ሀረሪኛ": ("1. መግቢያና ትርጉም", "2. የሚተላለፍበት መንገድና ምክንያት", "3. ምልክቶችና ችግሮች", "4. መከላከያ", "5. ከተያዙ በኋላ ምን ይደረጋል?"),
}

def fmt_pack(pack: dict, titles=None) -> str:
    h1, h2, h3, h4, h5 = titles if titles else (pack["h1"], pack["h2"], pack["h3"], pack["h4"], pack["h5"])
    secs = [
        h1 + "\n" + "\n".join(f"• {x}" for x in pack["b1"]),
        h2 + "\n" + "\n".join(f"• {x}" for x in pack["b2"]),
        h3 + "\n" + "\n".join(f"• {x}" for x in pack["b3"]),
        h4 + "\n" + "\n".join(f"• {x}" for x in pack["b4"]),
        h5 + "\n" + "\n".join(f"• {x}" for x in pack["b5"]),
    ]
    return "\n\n".join(secs)

dart_items = []
for t in topics_data:
    am_guide = fmt_pack(t["am"])
    en_guide = fmt_pack(t["en"])
    ti_guide = fmt_pack(t["ti"])
    om_guide = fmt_pack(t["om"])
    so_guide = fmt_pack(t["so"])

    trans_map = {}
    for lang in languages:
        if lang == "አማርኛ":
            trans_map[lang] = {"name": t["name"], "guide": am_guide}
        elif lang == "English":
            trans_map[lang] = {"name": t["en_name"], "guide": en_guide}
        elif lang == "ትግርኛ":
            trans_map[lang] = {"name": t["ti_name"], "guide": ti_guide}
        elif lang == "Afaan Oromoo":
            trans_map[lang] = {"name": t["om_name"], "guide": om_guide}
        elif lang == "Somali":
            trans_map[lang] = {"name": t["so_name"], "guide": so_guide}
        else:
            sec_titles = other_lang_titles.get(
                lang,
                (t["am"]["h1"], t["am"]["h2"], t["am"]["h3"], t["am"]["h4"], t["am"]["h5"])
            )
            trans_map[lang] = {
                "name": t["en_name"],
                "guide": fmt_pack(t["am"], sec_titles),
            }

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
    print("UPDATED 5 CORE LANGS + 20 LANGS IN:", path)
