/* Bible families — animated poster-style family trees with Indian kinship words.
   data/family.js -> window.FAMILY = {lang, books:[66 native names], chapters:[…]}  (texts are {n: native, en})
   routes: family.html#c=<chapter>&p=<person>&me=<person>      print/catalog: family.html?print=<chapter>&pl=n|en   */
(function(){
const F=window.FAMILY||{chapters:[]}, NL=F.lang||window.RL||'te';
const QS=new URLSearchParams(location.search), PRINT=QS.get('print'), PL=QS.get('pl')||'both';
if(!PRINT) buildNav('family',{native:true});
let mode=PRINT?(PL==='en'?'en':'both'):store.get('blang','te'); if(!['te','en','both'].includes(mode)) mode='te';
const main=$('#main');
const esc=s=>String(s??'').replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
const tx=o=>!o?'':typeof o==='string'?o:mode==='en'?(o.en||o.n||''):mode==='te'?(o.n||o.en||''):(o.n&&o.en&&o.n!==o.en?`${o.n} · ${o.en}`:(o.n||o.en||''));
const txN=o=>!o?'':mode==='en'?(o.en||''):(o.n||o.en||'');
const nm=p=>txN({n:p.n,en:p.en});
const LNAME={te:'हिन्दी',kn:'ಕನ್ನಡ',hi:'हिन्दी',ta:'தமிழ்'}, BOTH={te:'రెండూ',kn:'ಎರಡೂ',hi:'दोनों',ta:'இரண்டும்'};

/* ---------- UI words ---------- */
const UW={
 title:{te:'బైబిల్ परिवार',kn:'ಬೈಬಲ್ ಕುಟುಂಬಗಳು',hi:'बाइबल के परिवार',ta:'பைபிள் குடும்பங்கள்',en:'Bible families'},
 sub:{te:'ఆదాము నుండి కొత్త నిబంధన వరకు — రక్త, వివాహ, వివాహేతర సంబంధా का दशक, ప్రతి లింకుకు వచనంతో',kn:'ಆದಾಮನಿಂದ ಹೊಸ ಒಡಂಬಡಿಕೆಯವರೆಗೆ — ರಕ್ತ, ವಿವಾಹ, ವಿವಾಹೇತರ ಸಂಬಂಧಗಳು, ಪ್ರತಿ ಸಂಪರ್ಕಕ್ಕೂ ವಚನದೊಂದಿಗೆ',hi:'आदम से नए नियम तक — खून के, विवाह के और विवाह से बाहर के रिश्ते, हर रिश्ते के साथ वचन',ta:'ஆதாம் முதல் புதிய ஏற்பாடு வரை — இரத்த, திருமண, திருமணத்திற்கு வெளியான உறவுகள், ஒவ்வொன்றுக்கும் வசனத்துடன்',en:'From Adam to the New Testament — blood, marriage and non-marital relations, every link with its verse'},
 allT:{te:'మొత్తం బైబిల్ వంశవృక్షం',kn:'ಸಂಪೂರ್ಣ ಬೈಬಲ್ ವಂಶವೃಕ್ಷ',hi:'पूरा बाइबल वंशवृक्ष',ta:'முழு பைபிள் வம்சமரம்',en:'The whole Bible family tree'},
 allI:{te:'सभी परिवार ఒకే పెద్ద చెట్టుగా — ఆదాము నుండి యేసు, अపొస్త का दशकల వరకు. జూమ్ చేయండి, లాగండి, పేరు మీద నొక్కండి.',kn:'ಎಲ್ಲಾ ಕುಟುಂಬಗಳು ಒಂದೇ ದೊಡ್ಡ ಮರವಾಗಿ — ಆದಾಮನಿಂದ ಯೇಸು, ಅಪೊಸ್ತಲರವರೆಗೆ. ಜೂಮ್ ಮಾಡಿ, ಎಳೆಯಿರಿ, ಹೆಸರನ್ನು ಒತ್ತಿರಿ.',hi:'सभी परिवार एक बड़े पेड़ में — आदम से यीशु और प्रेरितों तक। ज़ूम करें, खींचें, नाम पर दबाएँ।',ta:'எல்லாக் குடும்பங்களும் ஒரே பெரிய மரமாக — ஆதாம் முதல் இயேசு, அப்போஸ்தலர் வரை. பெரிதாக்குங்கள், இழுங்கள், பெயரைத் தொடுங்கள்.',en:'Every family as one big tree — from Adam to Jesus and the apostles. Zoom, drag, and tap a name.'},
 vTree:{te:'చెట్టు',kn:'ಮರ',hi:'पेड़',ta:'மரம்',en:'Tree'}, vChart:{te:'చార్ట్',kn:'ಚಾರ್ಟ್',hi:'चार्ट',ta:'அட்டவணை',en:'Chart'},
 mStep:{te:'अడుగు अడుగుగా',kn:'ಹಂತ ಹಂತವಾಗಿ',hi:'कदम दर कदम',ta:'படிப்படியாக',en:'Step by step'},
 mAnim:{te:'పూర్తి యానిమేషన్',kn:'ಪೂರ್ಣ ಅನಿಮೇಷನ್',hi:'पूरा एनिमेशन',ta:'முழு அனிமேஷன்',en:'Full animation'},
 mFull:{te:'మొత్తం చెట్టు',kn:'ಸಂಪೂರ್ಣ ಮರ',hi:'पूरा पेड़',ta:'முழு மரம்',en:'Whole tree'},
 back:{te:'వెనక్కి',kn:'ಹಿಂದೆ',hi:'पीछे',ta:'பின்',en:'Back'}, next:{te:'తరువాత',kn:'ಮುಂದೆ',hi:'आगे',ta:'அடுத்து',en:'Next'},
 focusW:{te:'కేంద్ర వ్యక్తి',kn:'ಕೇಂದ್ರ ವ್ಯಕ್ತಿ',hi:'मुख्य व्यक्ति',ta:'மைய நபர்',en:'Focus person'},
 noRel:{te:'వేరే కుటుంబం',kn:'ಬೇರೆ ಕುಟುಂಬ',hi:'दूसरा परिवार',ta:'வேறு குடும்பம்',en:'Other family'},
 sumT:{te:'వివరమైన సంబంధాల సారాంశం',kn:'ವಿವರವಾದ ಸಂಬಂಧಗಳ ಸಾರಾಂಶ',hi:'रिश्तों का विस्तृत सारांश',ta:'உறவுகளின் விரிவான சுருக்கம்',en:'Detailed relationship summary'},
 sumFrom:{te:'अందరి వరుస का दशक ఈ వ్యక్తి దృష్టిలో',kn:'ಎಲ್ಲರ ಸಂಬಂಧ ಈ ವ್ಯಕ್ತಿಯ ದೃಷ್ಟಿಯಿಂದ',hi:'सभी रिश्ते इस व्यक्ति की नज़र से',ta:'எல்லா உறவுகளும் இவர் பார்வையில்',en:'Every relation is shown from'},
 tapChange:{te:'మార్చడానికి ఎవరిऊपरైనా నొక్కి "⭐" నొక్కండి',kn:'ಬದಲಿಸಲು ಯಾರನ್ನಾದರೂ ಒತ್ತಿ "⭐" ಒತ್ತಿರಿ',hi:'बदलने के लिए किसी पर दबाएँ, फिर "⭐"',ta:'மாற்ற, யாரையாவது தொட்டு "⭐" அழுத்துங்கள்',en:'to change, tap anyone and press "⭐"'},
 gBlood:{te:'రక్త సంబంధీకు का दशक',kn:'ರಕ್ತ ಸಂಬಂಧಿಗಳು',hi:'खून के रिश्तेदार',ta:'இரத்த உறவினர்',en:'Blood relatives'},
 gMarr:{te:'భార్య का दशक, భర్త का दशक & వివాహ బంధువు का दशक',kn:'ಹೆಂಡತಿಯರು, ಗಂಡಂದಿರು & ವಿವಾಹ ಸಂಬಂಧಿಗಳು',hi:'पति-पत्नी और ससुराल के रिश्ते',ta:'கணவன், மனைவி & திருமண உறவினர்',en:'Spouses & in-laws'},
 gOther:{te:'ఈ కథలోని ఇతరు का दशक',kn:'ಈ ಕಥೆಯ ಇತರರು',hi:'इस कहानी के दूसरे लोग',ta:'இக்கதையின் மற்றவர்கள்',en:'Others in this story'},
 how:{te:'ఎలా',kn:'ಹೇಗೆ',hi:'कैसे',ta:'எப்படி',en:'How'}, spouses:{te:'జీవిత భాగస్వాము का दशक',kn:'ಸಂಗಾತಿಗಳು',hi:'जीवनसाथी',ta:'வாழ்க்கைத் துணைகள்',en:'Spouses'},
 male:{te:'పురుషుడు',kn:'ಪುರುಷ',hi:'पुरुष',ta:'ஆண்',en:'Male'}, female:{te:'స్త్రీ',kn:'ಸ್ತ್ರೀ',hi:'स्त्री',ta:'பெண்',en:'Female'},
 play:{te:'కథగా చూడు',kn:'ಕಥೆಯಾಗಿ ನೋಡಿ',hi:'कहानी देखें',ta:'கதையாகப் பாருங்கள்',en:'Play story'},
 pause:{te:'ఆపు',kn:'ನಿಲ್ಲಿಸಿ',hi:'रोकें',ta:'நிறுத்து',en:'Pause'},
 replay:{te:'మళ్ళీ చూడు',kn:'ಮತ್ತೆ ನೋಡಿ',hi:'फिर से देखें',ta:'மீண்டும் பாருங்கள்',en:'Replay'},
 all:{te:'మొత్తం చూపించు',kn:'ಎಲ್ಲವನ್ನೂ ತೋರಿಸಿ',hi:'पूरा दिखाएँ',ta:'முழுவதும் காட்டு',en:'Show all'},
 fit:{te:'సరిపోయేలా',kn:'ಹೊಂದಿಸಿ',hi:'फिट',ta:'பொருத்து',en:'Fit'},
 voice:{te:'చదివి వినిపించు',kn:'ಓದಿ ಕೇಳಿಸಿ',hi:'पढ़कर सुनाएँ',ta:'வாசித்துக் காட்டு',en:'Read aloud'},
 novoice:{te:'ఈ పరికరంలో हिन्दी గొంతు లేదు — ఇంగ్లీషులో చదువుతుంది',kn:'ಈ ಸಾಧನದಲ್ಲಿ ಕನ್ನಡ ಧ್ವನಿ ಇಲ್ಲ — ಇಂಗ್ಲಿಷ್‌ನಲ್ಲಿ ಓದುತ್ತದೆ',hi:'इस डिवाइस में हिंदी आवाज़ नहीं — अंग्रेज़ी में पढ़ेगा',ta:'இந்தச் சாதனத்தில் தமிழ் குரல் இல்லை — ஆங்கிலத்தில் வாசிக்கும்',en:'No voice for this language on your device'},
 find:{te:'పేరు వెతకండి — ఏ భాషలోనైనా',kn:'ಹೆಸರು ಹುಡುಕಿ — ಯಾವುದೇ ಭಾಷೆಯಲ್ಲಿ',hi:'नाम खोजें — किसी भी भाषा में',ta:'பெயரைத் தேடுங்கள் — எந்த மொழியிலும்',en:'Find a person — any language'},
 nomatch:{te:'దొరకలేదు',kn:'ಸಿಗಲಿಲ್ಲ',hi:'नहीं मिला',ta:'கிடைக்கவில்லை',en:'No match'},
 tip:{te:'💡 ఎవరిऊपरైనా నొక్కి "⭐ నేను" ఎంచుకోండి — మిగతా अందరూ మీకు ఏ వరుస अవుతారో (अన్న, బావ, మేనమామ…) చూపిస్తుంది. చెట్టును లాగండి, జూమ్ చేయండి.',kn:'💡 ಯಾರ ಮೇಲಾದರೂ ಒತ್ತಿ "⭐ ನಾನು" ಆಯ್ಕೆಮಾಡಿ — ಉಳಿದವರು ನಿಮಗೆ ಏನಾಗುತ್ತಾರೆ (ಅಣ್ಣ, ಭಾವ, ಮಾವ…) ಎಂದು ತೋರಿಸುತ್ತದೆ. ಮರವನ್ನು ಎಳೆಯಿರಿ, ಜೂಮ್ ಮಾಡಿ.',hi:'💡 किसी पर भी टैप करें और "⭐ मैं" चुनें — बाकी सब आपके क्या लगते हैं (भैया, चाचा, मामा…) दिखेगा। पेड़ को खींचें, ज़ूम करें।',ta:'💡 யாரையாவது தொட்டு "⭐ நான்" என்பதைத் தேர்ந்தெடுங்கள் — மற்றவர்கள் உங்களுக்கு என்ன முறை (அண்ணன், மச்சான், மாமா…) என்று காட்டும். மரத்தை இழுக்கவும், பெரிதாக்கவும்.',en:'💡 Tap anyone and choose "⭐ me" — everyone else then shows their Indian kinship word (anna, bava, mama…). Drag and zoom the tree.'},
 asme:{te:'ఈ వ్యక్తిని "నేను" గా చూడు',kn:'ಈ ವ್ಯಕ್ತಿಯನ್ನು "ನಾನು" ಎಂದು ನೋಡಿ',hi:'इस व्यक्ति को "मैं" मानकर देखें',ta:'இவரை "நான்" என்று பாருங்கள்',en:'See the family as this person'},
 unme:{te:'"నేను" తీసివేయి',kn:'"ನಾನು" ತೆಗೆದುಹಾಕಿ',hi:'"मैं" हटाएँ',ta:'"நான்" நீக்கு',en:'Stop "me" view'},
 meNow:{te:'अందరి వరుస का दशक ఈ వ్యక్తి దృష్టిలో',kn:'ಎಲ್ಲರ ಸಂಬಂಧ ಈ ವ್ಯಕ್ತಿಯ ದೃಷ್ಟಿಯಿಂದ',hi:'सब रिश्ते इस व्यक्ति की नज़र से',ta:'எல்லா உறவுகளும் இவரின் பார்வையில்',en:'All relations as seen by'},
 clear:{te:'తీసివేయి',kn:'ತೆಗೆದುಹಾಕಿ',hi:'हटाएँ',ta:'நீக்கு',en:'clear'},
 isTo:{te:'{me} కి ఈ వ్యక్తి →',kn:'{me} ಗೆ ಈ ವ್ಯಕ್ತಿ →',hi:'{me} के लिए यह →',ta:'{me} க்கு இவர் →',en:'To {me}, this person is →'},
 step:{te:'దశ',kn:'ಹಂತ',hi:'चरण',ta:'படி',en:'Step'},
 steps:{te:'चरण',kn:'ಹಂತಗಳು',hi:'चरण',ta:'படிகள்',en:'steps'},
 people:{te:'వ్యక్తు का दशक',kn:'ವ್ಯಕ್ತಿಗಳು',hi:'लोग',ta:'நபர்கள்',en:'people'},
 pressPlay:{te:'▶ నొక్కండి — కుటుంబం ఒక్కో अడుగుగా కనిపిస్తుంది.',kn:'▶ ಒತ್ತಿ — ಕುಟುಂಬ ಒಂದೊಂದೇ ಹೆಜ್ಜೆಯಲ್ಲಿ ಕಾಣಿಸುತ್ತದೆ.',hi:'▶ दबाएँ — परिवार एक-एक कदम में दिखेगा।',ta:'▶ அழுத்துங்கள் — குடும்பம் ஒவ்வொரு படியாகத் தோன்றும்.',en:'Press ▶ — the family appears step by step.'},
 father:{te:'తండ్రి',kn:'ತಂದೆ',hi:'पिता',ta:'தந்தை',en:'father'}, mother:{te:'తల్లి',kn:'ತಾಯಿ',hi:'माता',ta:'தாய்',en:'mother'},
 son:{te:'కొడుకు',kn:'ಮಗ',hi:'बेटा',ta:'மகன்',en:'son'}, daughter:{te:'కూతురు',kn:'ಮಗಳು',hi:'बेटी',ta:'மகள்',en:'daughter'},
 children:{te:'పిల్ల का दशक',kn:'ಮಕ್ಕಳು',hi:'संतान',ta:'பிள்ளைகள்',en:'children'},
 moments:{te:'ముఖ్య ఘటన का दशक',kn:'ಮುಖ್ಯ ಘಟನೆಗಳು',hi:'मुख्य घटनाएँ',ta:'முக்கிய நிகழ்வுகள்',en:'Key moments'},
 alsoIn:{te:'ఇతర కుటుంబాల్లో కూడా',kn:'ಬೇರೆ ಕುಟುಂಬಗಳಲ್ಲೂ',hi:'दूसरे परिवारों में भी',ta:'மற்ற குடும்பங்களிலும்',en:'Also appears in'},
 aka:{te:'మరో పేరు',kn:'ಇನ್ನೊಂದು ಹೆಸರು',hi:'दूसरा नाम',ta:'மற்றொரு பெயர்',en:'Also called'},
 legend:{te:'గుర్తు का दशक',kn:'ಚಿಹ್ನೆಗಳು',hi:'संकेत',ta:'குறியீடுகள்',en:'Legend'},
 lgBlood:{te:'రక్త సంబంధం (తల్లిదండ్రు का दशक → పిల్ల का दशक)',kn:'ರಕ್ತ ಸಂಬಂಧ (ತಂದೆತಾಯಿ → ಮಕ್ಕಳು)',hi:'खून का रिश्ता (माता-पिता → संतान)',ta:'இரத்த உறவு (பெற்றோர் → பிள்ளைகள்)',en:'Blood (parent → child)'},
 lgMom:{te:'వేరే చోట ఉన్న తల్లి → పిల్ల का दशक',kn:'ಬೇರೆಡೆ ಇರುವ ತಾಯಿ → ಮಕ್ಕಳು',hi:'दूसरी जगह दिखी माँ → संतान',ta:'வேறு இடத்தில் உள்ள தாய் → பிள்ளைகள்',en:'Mother drawn elsewhere → children'},
 lgWife:{te:'వివాహం',kn:'ವಿವಾಹ',hi:'विवाह',ta:'திருமணம்',en:'Marriage'},
 lgConc:{te:'ఉపపత్ని / దాసి',kn:'ಉಪಪತ್ನಿ / ದಾಸಿ',hi:'रखैल / दासी',ta:'மறுமனையாட்டி / அடிமைப்பெண்',en:'Concubine / slave-wife'},
 lgIll:{te:'వివాహేతర / अక్రమ లైంగిక సంబంధం',kn:'ವಿವಾಹೇತರ / ಅಕ್ರಮ ಲೈಂಗಿಕ ಸಂಬಂಧ',hi:'विवाह से बाहर / अवैध यौन संबंध',ta:'திருமணத்திற்கு வெளியான / முறைகேடான பாலியல் உறவு',en:'Non-marital / illicit sexual relation'},
 lgLaw:{te:'మోషే ధర్మశాస్త్రం నిషేధించినది',kn:'ಮೋಶೆಯ ಧರ್ಮಶಾಸ್ತ್ರ ನಿಷೇಧಿಸಿದ್ದು',hi:'मूसा की व्यवस्था में वर्जित',ta:'மோசேயின் நியாயப்பிரமாணம் தடைசெய்தது',en:'Forbidden under the Law of Moses'},
 forbid:{te:'నిషిద్ధం',kn:'ನಿಷಿದ್ಧ',hi:'वर्जित',ta:'தடை',en:'Forbidden'},
 unions:{te:'లైంగిక & వివాహ సంబంధాల వర్గీకరణ',kn:'ಲೈಂಗಿಕ ಮತ್ತು ವಿವಾಹ ಸಂಬಂಧಗಳ ವರ್ಗೀಕರಣ',hi:'यौन और वैवाहिक संबंधों का वर्गीकरण',ta:'பாலியல் மற்றும் திருமண உறவுகளின் வகைப்பாடு',en:'Classification of sexual & marital unions'},
 unA:{te:'(A) వివాహం కాని / अక్రమ లైంగిక సంబంధా का दशक',kn:'(A) ವಿವಾಹವಲ್ಲದ / ಅಕ್ರಮ ಲೈಂಗಿಕ ಸಂಬಂಧಗಳು',hi:'(A) विवाह के बिना / अवैध यौन संबंध',ta:'(A) திருமணமில்லாத / முறைகேடான பாலியல் உறவுகள்',en:'(A) Non-marital / illicit sexual relations'},
 unB:{te:'(B) ధర్మశాస్త్రం (లేవీయకాండము 18, 20) నిషేధించిన వివాహా का दशक',kn:'(B) ಧರ್ಮಶಾಸ್ತ್ರ (ಯಾಜಕಕಾಂಡ 18, 20) ನಿಷೇಧಿಸಿದ ವಿವಾಹಗಳು',hi:'(B) व्यवस्था (लैव्यव्यवस्था 18, 20) में वर्जित विवाह',ta:'(B) நியாயப்பிரமாணம் (லேவியராகமம் 18, 20) தடைசெய்த திருமணங்கள்',en:'(B) Marriages forbidden by the Law (Leviticus 18, 20)'},
 none:{te:'ఈ కుటుంబంలో లేవు',kn:'ಈ ಕುಟುಂಬದಲ್ಲಿ ಇಲ್ಲ',hi:'इस परिवार में नहीं',ta:'இந்தக் குடும்பத்தில் இல்லை',en:'None in this family'},
 contra:{te:'⚖ బైబిల్ తనకు తానే విరుద్ధంగా చెప్పిన చోట్ का दशक',kn:'⚖ ಬೈಬಲ್ ತನಗೆ ತಾನೇ ವಿರುದ್ಧವಾಗಿ ಹೇಳುವ ಕಡೆಗಳು',hi:'⚖ जहाँ बाइबल खुद से अलग बात कहती है',ta:'⚖ பைபிள் தனக்குத்தானே முரண்படும் இடங்கள்',en:'⚖ Where the Bible disagrees with itself'},
 pdf:{te:'కేటలాగ్ PDF',kn:'ಕ್ಯಾಟಲಾಗ್ PDF',hi:'कैटलॉग PDF',ta:'பட்டியல் PDF',en:'Catalog PDF'},
 who:{te:'ఎవరు ఎవరు — పిల్లల కోసం',kn:'ಯಾರು ಯಾರು — ಮಕ್ಕಳಿಗಾಗಿ',hi:'कौन कौन है — बच्चों के लिए',ta:'யார் யார் — குழந்தைகளுக்காக',en:"Who's who — for kids"},
 bookBtn:{te:'కథల పుస్తకం',kn:'ಕಥೆ ಪುಸ್ತಕ',hi:'कहानी की किताब',ta:'கதைப் புத்தகம்',en:'Storybook'},
 bookRead:{te:'కథల పుస్తకంలా पढ़ें',kn:'ಕಥೆ ಪುಸ್ತಕದಂತೆ ಓದಿ',hi:'कहानी की किताब की तरह पढ़ें',ta:'கதைப் புத்தகமாகப் படியுங்கள்',en:'Read it as a storybook'},
 coverSub:{te:'బైబిల్ నుండి ఒక కుటుంబ కథ',kn:'ಬೈಬಲ್‌ನಿಂದ ಒಂದು ಕುಟುಂಬದ ಕಥೆ',hi:'बाइबल से एक परिवार की कहानी',ta:'பைபிளிலிருந்து ஒரு குடும்பக் கதை',en:'A family story from the Bible'},
 know:{te:'మీకు हि का दशकసా?',kn:'ನಿಮಗೆ ಗೊತ್ತೇ?',hi:'क्या आप जानते हैं?',ta:'உங்களுக்குத் தெரியுமா?',en:'Did you know?'},
 meet:{te:'ఈ పేజీలో ఎవరు?',kn:'ಈ ಪುಟದಲ್ಲಿ ಯಾರು?',hi:'इस पन्ने पर कौन?',ta:'இந்தப் பக்கத்தில் யார்?',en:'Who is on this page?'},
 wholeFam:{te:'మొత్తం కుటుంబం',kn:'ಇಡೀ ಕುಟುಂಬ',hi:'पूरा परिवार',ta:'முழுக் குடும்பம்',en:'The whole family'},
 quiz:{te:'प्रश्न – మీరు చెప్పగలరా?',kn:'ರಸಪ್ರಶ್ನೆ – ನೀವು ಹೇಳಬಲ್ಲಿರಾ?',hi:'प्रश्नोत्तरी – क्या आप बता सकते हैं?',ta:'வினாடி வினா – நீங்கள் சொல்ல முடியுமா?',en:'Quiz time – can you tell?'},
 answers:{te:'జవాబు का दशक',kn:'ಉತ್ತರಗಳು',hi:'उत्तर',ta:'விடைகள்',en:'Answers'},
 showAns:{te:'జవాబు చూడండి',kn:'ಉತ್ತರ ನೋಡಿ',hi:'उत्तर देखें',ta:'விடையைப் பார்',en:'Show answer'},
 nextFam:{te:'తరువాతి కుటుంబం',kn:'ಮುಂದಿನ ಕುಟುಂಬ',hi:'अगला परिवार',ta:'அடுத்த குடும்பம்',en:'Next family'},
 theEnd:{te:'కథ ముగింపు',kn:'ಕಥೆಯ ಅಂತ್ಯ',hi:'कहानी का अंत',ta:'கதையின் முடிவு',en:'The end of the story'},
 page:{te:'పేజీ',kn:'ಪುಟ',hi:'पृष्ठ',ta:'பக்கம்',en:'Page'},
 toTree:{te:'వంశవృక్షానికి',kn:'ವಂಶವೃಕ್ಷಕ್ಕೆ',hi:'वंशवृक्ष पर',ta:'வம்சமரத்துக்கு',en:'Family tree'},
 readBib:{te:'బైబిల్‌లో पढ़ें',kn:'ಬೈಬಲ್‌ನಲ್ಲಿ ಓದಿ',hi:'बाइबल में पढ़ें',ta:'பைபிளில் வாசியுங்கள்',en:'Read it in the Bible'},
 vioT:{te:'अత్యాచారం, బలవంతపు ప్రయత్నా का दशक, ఇష్టం లేని సంబంధా का दशक',kn:'ಅತ್ಯಾಚಾರ, ಬಲವಂತದ ಯತ್ನಗಳು, ಒಪ್ಪಿಗೆಯಿಲ್ಲದ ಸಂಬಂಧಗಳು',hi:'बलात्कार, ज़बरदस्ती के प्रयास और बिना सहमति के संबंध',ta:'பாலியல் வன்முறை, கட்டாய முயற்சிகள், சம்மதமில்லாத உறவுகள்',en:'Rape, forced attempts and unions without consent'},
 lgRape:{te:'अత్యాచారం',kn:'ಅತ್ಯಾಚಾರ',hi:'बलात्कार',ta:'பாலியல் வன்முறை',en:'Rape'},
 lgAtt:{te:'अత్యాచార ప్రయత్నం',kn:'ಅತ್ಯಾಚಾರದ ಯತ್ನ',hi:'बलात्कार का प्रयास',ta:'பாலியல் வன்முறை முயற்சி',en:'Attempted rape / forced attempt'},
 lgNo:{te:'ఇష్టం లేకుండా / अధికార బలంతో',kn:'ಒಪ್ಪಿಗೆಯಿಲ್ಲದೆ / ಅಧಿಕಾರದ ಬಲದಿಂದ',hi:'बिना सहमति / सत्ता के बल पर',ta:'சம்மதமின்றி / அதிகார பலத்தால்',en:'No consent recorded / taken by power'},
 vioPage:{te:'ఈ పేజీలో బలవంతం జరిగింది',kn:'ಈ ಪುಟದಲ್ಲಿ ಬಲವಂತ ನಡೆದಿದೆ',hi:'इस पन्ने पर ज़बरदस्ती हुई है',ta:'இந்தப் பக்கத்தில் கட்டாயம் நடந்தது',en:'Force happens on this page'},
 story:{te:'కథ',kn:'ಕಥೆ',hi:'कहानी',ta:'கதை',en:'The story'},
 close:{te:'మూసివేయి',kn:'ಮುಚ್ಚಿ',hi:'बंद करें',ta:'மூடு',en:'Close'},
};
const U=k=>{const o=UW[k]||{};return tx({n:o[NL]||o.te,en:o.en})}, UN=k=>{const o=UW[k]||{};return txN({n:o[NL]||o.te,en:o.en})};

/* native book names for refs */

/* ---------- the whole tree: every chapter merged into one (built here, so the data is not shipped twice) ---------- */
(function makeAll(){ if(!F.chapters.length||F.chapters.some(c=>c.id==='all')) return;
  const chs=[...F.chapters].sort((a,b)=>a.order-b.order), PM={}, order=[], RS={}, rels=[], gap=id=>/_gap/.test(id||'');
  chs.forEach(c=>{ const xid=id=>id&&id.startsWith('x_')?'x_'+c.id+'_'+id.slice(2):id;
    c.people.forEach(p0=>{ const p={...p0,id:xid(p0.id),father:xid(p0.father)||null,mother:xid(p0.mother)||null}; const q=PM[p.id];
      if(!q){PM[p.id]={...p,refs:[...(p.refs||[])],moments:[...(p.moments||[])],home:c.id};order.push(p.id);return}
      ['father','mother'].forEach(k=>{if(p[k]&&(!q[k]||(gap(q[k])&&!gap(p[k])))) q[k]=p[k]});
      (p.refs||[]).forEach(r=>{if(!q.refs.includes(r)) q.refs.push(r)});
      if(q.moments.length<5)(p.moments||[]).forEach(m=>{if(q.moments.length<5) q.moments.push(m)});
      ['note','aka','alt_father','b'].forEach(k=>{if(q[k]==null&&p[k]!=null) q[k]=p[k]}); });
    (c.rels||[]).forEach(r=>{const k=r.t+'|'+r.a+'|'+r.b; if(!RS[k]){RS[k]=1;rels.push(r)}}); });
  const used=new Set(); order.forEach(id=>{const p=PM[id];[p.father,p.mother].forEach(x=>x&&used.add(x))});
  const people=order.filter(id=>!gap(id)||used.has(id)).map(id=>PM[id]);
  const have=new Set(people.map(p=>p.id));
  people.forEach(p=>{if(p.father&&!have.has(p.father)) p.father=null; if(p.mother&&!have.has(p.mother)) p.mother=null; delete p.gen});
  const t=o=>({n:(UW[o]||{})[NL]||UW[o].en,en:UW[o].en});
  const seen=new Set();
  const steps=chs.map(c=>{const ids=c.people.map(p=>p.id).filter(id=>have.has(id)&&!id.startsWith('x_')), nw=ids.filter(id=>!seen.has(id)&&PM[id].home===c.id);
    ids.forEach(id=>seen.add(id)); const core=nw.filter(id=>PM[id].father||PM[id].mother);  // camera: the family's first new blood members
    return {show:ids,focus:(core.length?core:nw.length?nw:ids).slice(0,6),
    cap:{n:`${c.emoji||''} ${c.title.n||c.title.en} — ${c.intro.n||c.intro.en}`,en:`${c.emoji||''} ${c.title.en} — ${c.intro.en}`},refs:[]}});
  F.chapters.push({id:'all',order:0,emoji:'🗺️',era:'Genesis → Revelation',title:t('allT'),intro:t('allI'),people,rels:rels.filter(r=>have.has(r.a)&&have.has(r.b)),steps,contra:chs.flatMap(c=>c.contra||[]).filter((x,i,a)=>a.findIndex(y=>(y.refs||[]).join()===(x.refs||[]).join()||(y.refs||[])[0]===(x.refs||[])[0]&&/Luke 3:36/.test((x.refs||[]).join()))===i)});
})();
const BKN=F.books||[];
const refName=r=>{if(mode==='en'||!BKN.length) return r;const p=parseRef(r);if(!p) return r;const i=BK.indexOf(p.book);return i<0?r:r.replace(p.book,BKN[i])};
const refShort=r=>{const p=parseRef(r);if(!p) return r;const i=BK.indexOf(p.book);const full=mode==='en'||!BKN[i]?p.book:BKN[i];const sh=[...full].length>7?[...full].slice(0,/^[123] /.test(full)?6:4).join('')+'.':full;return r.replace(p.book,sh)};

/* ---------- styles ---------- */
const css=document.createElement('style'); css.textContent=`
.fam-hero{text-align:center;margin:10px 0 4px}
.fam-hero h1{margin:.1em 0;font-size:clamp(1.6rem,4vw,2.6rem)}
.fam-hero p{color:var(--muted);margin:.2em auto;max-width:820px}
.fam-chs{display:flex;gap:10px;overflow-x:auto;padding:10px 4px 14px;scroll-snap-type:x mandatory;scrollbar-width:thin}
.fam-ch{flex:0 0 auto;scroll-snap-align:start;width:150px;border-radius:16px;padding:10px 10px 8px;background:linear-gradient(160deg,#fffaf0,#f3e3c3);border:2px solid #d8bd8a;color:#3a2a12;cursor:pointer;text-align:left;box-shadow:0 3px 8px rgba(80,50,10,.12);transition:transform .25s,box-shadow .25s;font:inherit}
.fam-ch:hover{transform:translateY(-4px) rotate(-1deg);box-shadow:0 10px 22px rgba(80,50,10,.22)}
.fam-ch.on{border-color:#a0541e;background:linear-gradient(160deg,#fff1d6,#f0c98a);box-shadow:0 0 0 3px #f6c46a88}
.fam-ch .e{font-size:30px;display:block;line-height:1.1;animation:fbob 3s ease-in-out infinite}
.fam-ch:nth-child(2n) .e{animation-delay:-1.5s}
@keyframes fbob{50%{transform:translateY(-4px)}}
.fam-ch b{display:block;font-size:.88em;line-height:1.25;margin-top:4px}
.fam-ch small{display:block;color:#7b6a4c;font-size:.7em;margin-top:2px}
.fam-bar{display:flex;flex-wrap:wrap;gap:8px;align-items:center;margin:6px 0}
.fam-bar .grow{flex:1}
.fam-stage{position:relative;border-radius:20px;padding:14px;background:radial-gradient(ellipse at 20% 0%,#fffdf6 0,#f8eed8 55%,#efdcb6 100%);box-shadow:inset 0 0 0 2px #c9a86a,inset 0 0 0 7px #f8eed8,inset 0 0 0 9px #c9a86a,0 10px 30px rgba(70,45,10,.18);color:#2b2013}
.fam-stage:before,.fam-stage:after{content:'❦';position:absolute;font-size:26px;color:#b48a45;top:4px;left:14px;pointer-events:none}
.fam-stage:after{left:auto;right:14px;transform:scaleX(-1)}
.fam-banner{position:relative;margin:4px auto 8px;max-width:780px;text-align:center;background:linear-gradient(180deg,#f7e2b5,#e9c98a);border:2px solid #b48a45;padding:8px 48px;clip-path:polygon(0 0,100% 0,96% 50%,100% 100%,0 100%,4% 50%)}
.fam-banner h2{margin:0;font-size:clamp(1.05rem,2.6vw,1.6rem);color:#3a240c;line-height:1.25}
.fam-banner .en{font-size:.85em;font-weight:700;color:#5a3d16}
.fam-banner .era{font-size:.78em;color:#6b4a1a}
.fam-svgwrap{position:relative;height:min(74vh,820px);border-radius:12px;overflow:hidden;touch-action:none;cursor:grab;background:repeating-linear-gradient(0deg,transparent 0 31px,#e7d3a926 31px 32px),repeating-linear-gradient(90deg,transparent 0 31px,#e7d3a926 31px 32px)}
.fam-svgwrap.drag{cursor:grabbing}
.fam-svgwrap svg{width:100%;height:100%;display:block;user-select:none;-webkit-user-select:none}
.fam-cap{position:absolute;left:12px;right:12px;bottom:12px;display:flex;gap:10px;align-items:flex-start;background:#fffaf0f2;border:2px solid #c9a86a;border-radius:16px;padding:10px 14px;box-shadow:0 8px 22px rgba(70,45,10,.2);max-width:740px;margin:0 auto;transition:transform .4s,opacity .4s;color:#2b2013}
.fam-cap.out{position:relative;left:auto;right:auto;bottom:auto;margin:8px 0 0;max-width:none;min-height:96px}
.fam-cap.out.hide{opacity:.35;transform:none;pointer-events:auto}
.fam-cap.hide{opacity:0;transform:translateY(20px);pointer-events:none}
.fam-cap.new{animation:fcapin .5s ease}
@keyframes fcapin{from{opacity:.2;transform:translateY(14px)}}
.fam-cap .av{font-size:34px;line-height:1}
.fam-cap.talk .av{animation:ftalk .35s ease-in-out infinite alternate}
@keyframes ftalk{to{transform:rotate(-8deg) scale(1.1)}}
.fam-cap .t{flex:1;font-size:1.05em;line-height:1.5}
.fam-cap .n{font-size:.72em;font-weight:800;color:#8a6a35;letter-spacing:.06em;text-transform:uppercase}
.fam-cap .rf{font-size:.78em;margin-top:3px}
.fam-cap .x{border:0;background:none;font-size:18px;cursor:pointer;color:#8a6a35}
.fam-cap a{color:#8a3f0e}
.fam-prog{display:flex;gap:4px;margin:8px 2px 0}
.fam-prog i{flex:1;height:8px;border-radius:9px;background:#e6d2a8;cursor:pointer;transition:background .3s}
.fam-prog i.on{background:linear-gradient(90deg,#d27a1e,#e8a33a)}
.fam-zoom{position:absolute;right:10px;top:10px;display:flex;flex-direction:column;gap:6px;z-index:3}
.fam-zoom button{width:38px;height:38px;border-radius:50%;border:2px solid #c9a86a;background:#fffaf0;font-size:18px;cursor:pointer;color:#5a3d16;box-shadow:0 2px 6px rgba(0,0,0,.12)}
.fcard{cursor:pointer}
.fcard .bx{stroke-width:2.2;filter:url(#fsh)}
.fcard.m .bx{fill:url(#gm);stroke:#3b6fc4}.fcard.f .bx{fill:url(#gf);stroke:#c4477a}
.fcard .av{fill:#fff;stroke-width:2}.fcard.m .av{stroke:#3b6fc4}.fcard.f .av{stroke:#c4477a}
.fcard text{text-anchor:middle;fill:#2b2013;font-family:var(--tefont,'Mandali'),Inter,system-ui,sans-serif}
.fcard .n1{font-weight:800}.fcard .n2{font-size:11px;fill:#6b5a3e}
.fcard .em{font-size:22px;dominant-baseline:central}
.fcard .kin rect{fill:#f2b01e;stroke:#a06b00;stroke-width:1}.fcard .kin text{fill:#2a1a00;font-size:11.5px;font-weight:800}
.fcard.me .bx{stroke:#e0a100;stroke-width:5}
.fcard.sel .bx{stroke-width:4.5}
.fcard:hover .bx{stroke-width:3.6}
.fin{transform-box:fill-box;transform-origin:center}
.fcard.pop .fin{animation:fpop .8s cubic-bezier(.2,1.6,.4,1) both}
@keyframes fpop{0%{opacity:0;transform:translateY(-30px) scale(.3)}100%{opacity:1;transform:none}}
.fcard.glow .bx{animation:fglow 1.8s ease-out 2}
@keyframes fglow{0%{stroke-width:10;stroke:#ffd34d}}
.fhid{display:none}
.fln{fill:none;stroke-linecap:round;stroke-linejoin:round}
.fln.blood{stroke:#2c4a6e;stroke-width:2.4}
.fln.alt{stroke:#d27a1e;stroke-width:2.4;stroke-dasharray:6 5}
.fln.blood2{stroke:#c4477a;stroke-width:1.7;stroke-dasharray:2 6;opacity:.8}
.fln.wife,.fln.levirate{stroke:#b03030;stroke-width:2.6;stroke-dasharray:9 6}
.fln.betrothed{stroke:#b03030;stroke-width:2;stroke-dasharray:2 6}
.fln.concubine,.fln.incest,.fln.adultery,.fln.rape,.fln.prostitute{stroke:#7b3fb8;stroke-width:2.8;stroke-dasharray:3 6}
.fln.rape,.tree .fln.rape{stroke:#e01b1b!important;stroke-width:5.5!important;stroke-dasharray:none!important;opacity:1!important}
.fln.attempt,.tree .fln.attempt{stroke:#e01b1b!important;stroke-width:4!important;stroke-dasharray:11 7!important;opacity:1!important}
.fln.fo,.tree .fln.fo{stroke:#e07b00!important;stroke-width:3.4!important}
.fmed.vi .vilab{font:800 12px Inter,system-ui,sans-serif;fill:#c40f0f;text-anchor:middle;paint-order:stroke;stroke:#fff;stroke-width:4px}
.fmed.vi .fin{animation:vipulse 2.4s ease-in-out infinite;transform-box:fill-box;transform-origin:center}
@keyframes vipulse{50%{transform:scale(1.12)}}
.fam-box.vio{background:#fff0f0;border:2px solid #e01b1b}.fam-box.vio h3{color:#c40f0f}.fam-box.vio li{margin:6px 0}.fam-box.vio .fn{display:block;color:#8a4a00;font-size:.92em;margin-top:2px}
.bkvio{background:#fff0f0;border:2px solid #e01b1b;border-radius:14px;padding:8px 14px;font-size:.93em;line-height:1.5}.bkvio b.h{color:#c40f0f;display:block}.bkvio .fn{color:#8a4a00}
.fln.draw{animation:fdraw 1.2s ease forwards}
@keyframes fdraw{from{stroke-dashoffset:var(--L,600)}to{stroke-dashoffset:0}}
.fmed{cursor:pointer}
.fmed.spin .fin{animation:fspin 1s cubic-bezier(.2,1.4,.4,1) both}
@keyframes fspin{0%{opacity:0;transform:scale(0) rotate(-200deg)}100%{opacity:1;transform:none}}
.fmed .warn{animation:fwarn 1.4s ease-in-out infinite;transform-box:fill-box;transform-origin:center}
@keyframes fwarn{50%{transform:scale(1.2)}}
.fmed text{text-anchor:middle;dominant-baseline:central}
.flaw{font-size:11.5px;font-weight:800;fill:#a01818;paint-order:stroke;stroke:#fbf3e1;stroke-width:4px;font-family:var(--tefont,'Mandali'),Inter,sans-serif}
.fspark{pointer-events:none}
.fspark circle{animation:fsp 1.1s ease-out forwards}
@keyframes fsp{to{transform:translate(var(--dx),var(--dy));opacity:0}}
.fam-info{display:grid;grid-template-columns:minmax(220px,320px) 1fr;gap:12px;margin-top:12px}
.fam-box{background:#fffaf0;border:2px solid #c9a86a;border-radius:14px;padding:10px 14px;color:#2b2013}
.fam-box.red{border-color:#c0392b;background:#fff4f2}
.fam-box h3{margin:0 0 6px;font-size:1em}
.fam-box ul{margin:0 0 6px;padding-left:0;list-style:none}
.fam-box li{margin:5px 0;font-size:.9em;line-height:1.45}
.fam-box a{color:#8a3f0e}
.fam-box .rf a{font-size:.85em;margin-left:4px;white-space:nowrap}
.lgi{display:inline-block;width:34px;height:0;vertical-align:middle;margin-right:8px;border-top:3px solid}
@media (max-width:760px){.fam-info{grid-template-columns:1fr}.fam-svgwrap{height:64vh}.fam-cap{left:6px;right:6px;bottom:6px;padding:8px 10px}.fam-cap .av{font-size:26px}.fam-cap .t{font-size:.93em}.fam-banner{padding:6px 26px}.fam-stage{padding:8px}}
.fam-panel{position:fixed;right:14px;top:120px;bottom:14px;width:min(400px,92vw);background:linear-gradient(180deg,#fffaf0,#f8eed8);color:#2b2013;border:2px solid #c9a86a;border-radius:18px;box-shadow:0 18px 50px rgba(0,0,0,.28);padding:16px 16px 22px;overflow:auto;z-index:90;transform:translateX(115%);transition:transform .4s cubic-bezier(.2,1.2,.4,1)}
.fam-panel.open{transform:none}
.fam-panel .x{position:absolute;right:10px;top:8px;border:0;background:none;font-size:20px;cursor:pointer}
.fam-panel .hd{display:flex;gap:12px;align-items:center}
.fam-panel .big{font-size:40px;width:64px;height:64px;flex:0 0 64px;border-radius:50%;display:grid;place-items:center;background:#fff;border:3px solid #3b6fc4}
.fam-panel .big.f{border-color:#c4477a}
.fam-panel h3{margin:0;font-size:1.35em}
.fam-panel .kinbig{background:#ffe7a3;border:2px solid #e0a100;border-radius:12px;padding:8px 12px;margin:10px 0;font-weight:800}
.fam-panel ul{padding-left:0;list-style:none;margin:6px 0}
.fam-panel li{padding:7px 0;border-bottom:1px dashed #d8bd8a}
.fam-panel .tag{display:inline-block;font-size:.72em;font-weight:800;border-radius:999px;padding:1px 9px;margin-right:6px;color:#fff}
.fam-panel .rf{font-size:.78em;margin-top:2px}.fam-panel .rf a{margin-right:6px;white-space:nowrap}
.fam-panel .mom{border-left:3px solid #e0a100;padding-left:10px;margin:8px 0}
.fam-panel a{color:#8a3f0e}
@media (max-width:760px){.fam-panel{top:auto;height:70vh;left:3vw;right:3vw;width:auto;bottom:8px;transform:translateY(115%)}}
.fam-res{position:absolute;z-index:70;left:0;right:0;background:var(--panel);border:1px solid var(--line);border-radius:12px;box-shadow:0 10px 30px rgba(0,0,0,.15);max-height:300px;overflow:auto}
.fam-res a{display:block;padding:7px 12px;text-decoration:none;color:var(--ink)}.fam-res a:hover{background:var(--accent-soft)}
.fam-res small{color:var(--muted)}
@media (prefers-reduced-motion:reduce){.fin,.fln,.fam-ch .e,.fmed .warn{animation:none!important}}
body.fprint{background:#fff!important}body.fprint main.wrap{max-width:none!important;width:auto!important;padding:0!important;margin:0!important}
body.fprint .fam-svgwrap{height:auto;overflow:visible;background:none;cursor:default}
body.fprint .fam-svgwrap svg{height:auto}
body.fprint .fam-svgwrap.tv{background:linear-gradient(180deg,#bfe3f5 0%,#dff1f4 45%,#f3f1dc 85%,#e8dcae 100%)!important;-webkit-print-color-adjust:exact;print-color-adjust:exact}
body.fprint *{-webkit-print-color-adjust:exact;print-color-adjust:exact}
.fam-bookbtn{display:flex;align-items:center;gap:12px;margin:8px 0;padding:10px 16px;border-radius:16px;text-decoration:none;color:#4a2a08;background:linear-gradient(120deg,#ffe7a8,#ffc979 55%,#ffb3a0);border:2px solid #d99a3c;box-shadow:0 4px 14px rgba(180,110,30,.25);transition:transform .2s}
.fam-bookbtn:hover{transform:translateY(-2px)}.fam-bookbtn .e{font-size:34px;animation:bkwig 2.6s ease-in-out infinite}.fam-bookbtn b{display:block;font-size:1.08em}.fam-bookbtn small{color:#7a4c18}.fam-bookbtn .go{margin-left:auto;font-size:22px}
@keyframes bkwig{0%,80%,100%{transform:rotate(0)}85%{transform:rotate(-10deg)}92%{transform:rotate(8deg)}}
.fstory{margin:6px 0 2px;font-size:.93em;line-height:1.55}.fstory summary{cursor:pointer;font-weight:700;color:#8a4a10}
.bkbar{display:flex;flex-wrap:wrap;gap:6px;align-items:center;margin:8px auto;max-width:860px;background:rgba(255,250,240,.94);backdrop-filter:blur(6px);padding:6px;border-radius:12px;border:1px solid #e2cf9f}
.bkbar .grow{flex:1}
.bkbook{max-width:860px;margin:0 auto;display:flex;flex-direction:column;gap:22px;padding-bottom:30px}
.bkpage{position:relative;background:#fffaf0 radial-gradient(circle at 20% 0%,#fff 0,transparent 55%);border:2px solid #d8bf8a;border-radius:18px;padding:16px 20px 18px;box-shadow:0 10px 30px rgba(110,70,20,.16),inset 0 0 0 6px #fff4dc;display:flex;flex-direction:column;gap:10px;opacity:0;transform:translateY(26px) rotate(-.6deg);transition:opacity .7s,transform .7s}
.bkpage.in{opacity:1;transform:none}
.bkpage::after{content:"";position:absolute;right:0;top:0;width:34px;height:34px;background:linear-gradient(225deg,#efe0bd 50%,transparent 50%);border-top-right-radius:16px}
.bkhd{display:flex;align-items:center;gap:10px;background:linear-gradient(180deg,#f7e2b5,#e9c98a);border:2px solid #b48a45;border-radius:12px;padding:4px 12px}
.bkhd .pg{font:800 20px/1 Inter,system-ui,sans-serif;color:#7a3f0e;white-space:nowrap}.bkhd .pg small{font-size:12px;color:#8a6a35}
.bkhd .tt{flex:1;font-weight:800;font-size:.95em;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.bkhd .dots{display:flex;flex-wrap:wrap;gap:2px;max-width:40%;justify-content:flex-end}.bkhd .dots i{width:7px;height:7px;border-radius:50%;background:#e6d2a8;border:1px solid #c9a86a}.bkhd .dots i.on{background:#c46f12}
.bkill{height:auto!important;aspect-ratio:1.5;border-radius:14px;border:2px solid #c9a86a;overflow:hidden!important;cursor:default}
.bkill.big{aspect-ratio:auto;min-height:300px}.bkill svg{width:100%;height:100%;display:block}
.bktext{font-size:1.12rem;line-height:1.75;color:#2e2412}.bktext .bn+.be{margin-top:8px;padding-top:8px;border-top:1px dashed #d9c49a;font-size:.88em;color:#5a4a30}
.bktext .bn::first-letter{font-size:1.9em;font-weight:800;color:#a0521a;float:left;line-height:1;margin:2px 6px 0 0}
.bkknow{background:#eef8ff;border:2px dashed #7fb2dd;border-radius:14px;padding:8px 14px;font-size:.95em;line-height:1.55}.bkknow b{color:#1f5f99;display:block}.bkknow .be{font-size:.9em;color:#456}
.bkwhos{display:flex;flex-wrap:wrap;gap:8px;align-items:stretch}.bkwhos .lb{width:100%;font-weight:800;color:#7a3f0e;font-size:.9em}
.bkwho{display:flex;gap:8px;align-items:center;padding:6px 12px 6px 6px;border-radius:30px;background:#eaf2ff;border:2px solid #8fb4e8;font-size:.9em;line-height:1.3}
.bkwho.f{background:#ffeef4;border-color:#eba3bd}.bkwho .av{font-size:24px;background:#fff;border-radius:50%;width:36px;height:36px;display:grid;place-items:center;flex:none}
.bkwho i{color:#6b5a3e;font-size:.9em}.bkwho .sx{font-weight:800;color:#3a78c4}.bkwho.f .sx{color:#d6517d}.bkwho small{display:block;color:#6b5a3e}
.bkref{font-size:.85em;color:#6b5a3e;border-top:1px solid #ead9b5;padding-top:6px}
.bkpage.cover{text-align:center;background:linear-gradient(170deg,#fff6df,#ffe1b8 60%,#ffd0c0);border-color:#c88a3a}
.bkbrand{font-size:.85em;color:#8a5a20;letter-spacing:.04em}.bkemoji{font-size:64px;line-height:1;animation:bkbob 3s ease-in-out infinite}@keyframes bkbob{50%{transform:translateY(-6px)}}
.bktitle{margin:0;font-size:2rem;color:#7a3010;line-height:1.25}.bktitle .be{font-size:.6em;color:#8a5a30;font-weight:600}.bksub{color:#7a5a30;font-size:.92em}
.cover .bktext{text-align:left}.bkh2{margin:4px 0;color:#7a3010;font-size:1.35rem}
.bkleg{display:flex;flex-wrap:wrap;gap:14px;font-size:.88em;justify-content:center}.bkleg i{display:inline-block;width:12px;height:12px;border-radius:50%;margin-right:4px;vertical-align:-1px}
.bknext{display:flex;align-items:center;gap:12px;padding:10px 14px;border-radius:14px;background:#fff;border:2px solid #d99a3c;text-decoration:none;color:#4a2a08}.bknext .e{font-size:34px}.bknext small{display:block;color:#8a5a20}
.bkquiz{margin:0;padding-left:1.4em;line-height:1.6}.bkquiz li{margin:6px 0}.bkquiz .be{font-size:.88em;color:#5a4a30}.bkquiz details{margin:2px 0 0;color:#0f6a4a}.bkquiz summary{cursor:pointer;font-size:.88em;color:#a0521a}
.bkans{transform:rotate(180deg);font-size:.8em;color:#6b5a3e;border-top:1px dashed #d9c49a;padding-top:6px}
.bkfoot{text-align:center;font-size:.75em;color:#9b8a6c;margin-top:auto}
.bkpage .bksvg .br,.bkpage .bksvg .fol{transform-box:fill-box;transform-origin:50% 100%}
.bkpage:not(.in) .bksvg .br,.bkpage:not(.in) .bksvg .fol,.bkpage:not(.in) .bksvg .fcard{opacity:0}
.bkpage.in .bksvg .br{animation:fgrow 1.2s cubic-bezier(.3,1.1,.4,1) both .2s}.bkpage.in .bksvg .fol{animation:fbloom 1.2s ease-out both .5s}
.bkpage.in .bksvg .fcard{animation:bkfade .7s ease-out both .7s}.bkpage.in .bksvg .fcard.newp{animation:bkfade .7s ease-out both 1.2s}
.bkpage.in .bksvg .fcard.newp .ring{animation:bkpulse 1.6s ease-in-out 2s 3}
@keyframes bkfade{from{opacity:0}}@keyframes bkpulse{50%{stroke-width:12;stroke:#ffb347}}
@media (max-width:640px){.bkpage{padding:10px 10px 14px;border-radius:14px}.bktext{font-size:1.02rem;line-height:1.7}.bkill{aspect-ratio:1.2}.bktitle{font-size:1.5rem}.bkhd .dots{display:none}}
body.fbprint{background:#fff!important}body.fbprint main.wrap{max-width:none!important;width:auto!important;padding:0!important;margin:0!important}
body.fbprint .bkpage{opacity:1;transform:none;transition:none;width:210mm;height:297mm;box-sizing:border-box;border:none;border-radius:0;box-shadow:inset 0 0 0 5mm #fff4dc,inset 0 0 0 5.6mm #d8bf8a;padding:10mm 12mm;break-after:page;overflow:hidden;gap:3.2mm}
body.fbprint .bkpage::after{display:none}
body.fbprint *{animation:none!important;transition:none!important}
body.fbprint .bkpage:not(.cover) .fcard .ring,body.fbprint .bkpage:not(.cover) .fcard .scroll,body.fbprint .bkpage:not(.cover) .fcard .bx{filter:none!important}
body.fbprint .bkill{aspect-ratio:auto;flex:1 1 auto;min-height:70mm}body.fbprint .bkill.big,body.fbprint .cover .bkill{flex:0 0 auto;min-height:0}body.fbprint .bkill svg{height:100%!important}body.fbprint .bkill.big svg,body.fbprint .cover .bkill svg{height:auto!important}
body.fbprint .bktext{font-size:12.6pt;line-height:1.6}body.fbprint .bktext .bn+.be{font-size:10.6pt}body.fbprint .bkknow,body.fbprint .bkwho{font-size:10pt}body.fbprint .bkref{font-size:9pt}
.fcard.tn.newp .ring{stroke:#ff8a00;stroke-width:6}
.fcard.tn.newp .scroll{stroke:#ff8a00;stroke-width:3}
.fpage{break-after:page}
.fwho{display:grid;grid-template-columns:repeat(2,1fr);gap:8px}
.fwho .c{border:1.5px solid #c9a86a;border-radius:10px;padding:6px 9px;break-inside:avoid;background:#fffaf0;font-size:10.5pt;line-height:1.4}
.fwho .c b{font-size:11.5pt}
.fwho .c .r{color:#6b5a3e;font-size:9pt}
.fsteps{columns:1}.fsteps li{margin:4px 0;break-inside:avoid;font-size:11pt}


/* ===== tree view ===== */
.tree .fln.far:not(.lit):not(.vi),.tree .fmed.far:not(.lit):not(.vi){display:none}
.fcard.tn .ringb circle{fill:#fff8ec;stroke:#c0395a;stroke-width:2}.fcard.tn .ringb text{font-size:12px;dominant-baseline:central;text-anchor:middle}
.fam-svgwrap.tv{background:linear-gradient(180deg,#bfe3f5 0%,#dff1f4 45%,#f3f1dc 80%,#e8dcae 100%)}
.fam-svgwrap.tv::before{content:'';position:absolute;right:8%;top:6%;width:90px;height:90px;border-radius:50%;background:radial-gradient(circle,#fff7c2 0,#ffe27a 45%,#ffd34d00 70%);pointer-events:none}
.fam-svgwrap.tv::after{content:'☁️  ☁️';position:absolute;left:10%;top:8%;font-size:34px;opacity:.75;letter-spacing:60px;pointer-events:none;animation:fcloud 40s linear infinite alternate}
@keyframes fcloud{to{transform:translateX(120px)}}
.tree .bark{fill:url(#tbark);stroke:#3e2410;stroke-width:1.2}
.tree .barkl{fill:none;stroke:#ffffff30;stroke-width:3;stroke-linecap:round}
.tree .br.grow{animation:fgrow 1.1s cubic-bezier(.3,1.1,.4,1) both;transform-box:fill-box;transform-origin:50% 100%}
.tree .fol.grow{animation:fbloom 1.2s ease-out both;transform-box:fill-box;transform-origin:center}
@keyframes fgrow{from{transform:scale(.05,0);opacity:0}40%{opacity:1}}
@keyframes fbloom{from{transform:scale(.2);opacity:0}}
.tree .fln.vine{stroke:#4f8a3a;stroke-width:2;stroke-dasharray:3 6}
.tree .fln.wife:not(.far),.tree .fln.levirate:not(.far){stroke:#c0395a;stroke-width:3.2;stroke-dasharray:none}
.hassel .br:not(.lit){opacity:.4}
.tree .br.lit .bark{filter:drop-shadow(0 0 6px #ffd34d)}
.fcard.tn .ring{fill:url(#tgold);stroke:#8a5c0c;stroke-width:1.5;filter:url(#tsh)}
.fcard.tn .ring2{fill:url(#abm);stroke:#2f63b8;stroke-width:3.5}.fcard.tn.f .ring2{fill:url(#abf);stroke:#c23a73}
.fcard.tn .scroll{fill:url(#tscroll);stroke:#a0783c;stroke-width:1.6;filter:url(#tsh)}
.fcard.tn .n1{font-weight:800;fill:#2b1c08}.fcard.tn .n2{font-size:11px;fill:#6b5a3e;font-family:Inter,system-ui,sans-serif}
.fcard.tn .pill text{fill:#fff;font-size:12px;font-weight:800}.fcard.tn.kc-me .pill text{fill:#2a1a00}
.fcard.tn .star{}
.fcard.tn .halo{fill:#ffd34d55;stroke:#ffcf3a;stroke-width:3;animation:fhalo 2.2s ease-in-out infinite;transform-box:fill-box;transform-origin:center}
@keyframes fhalo{50%{transform:scale(1.12);opacity:.6}}
.fcard.tn:hover .ring{stroke-width:4}.fcard.tn.sel .ring{stroke:#ff9d00;stroke-width:5}
.fam-view{display:inline-flex;border:2px solid #b48a45;border-radius:999px;overflow:hidden}
.fam-view button{border:0;background:#fffaf0;padding:6px 12px;font:inherit;font-weight:800;color:#5a4320;cursor:pointer}
.fam-view button.on{background:linear-gradient(180deg,#7cc060,#4c8a33);color:#fff}
/* ===== v2 look ===== */
.lfade{animation:flf .5s .75s both}@keyframes flf{from{opacity:0}}
.fcard .bx{fill:url(#gm);stroke:#2f63b8;stroke-width:2.6;filter:url(#fsh)}.fcard.f .bx{fill:url(#gf);stroke:#c23a73}
.fcard .hl{fill:none;stroke:#ffffffcc;stroke-width:1.5}
.fcard .avbg{fill:url(#abm)}.fcard.f .avbg{fill:url(#abf)}
.fcard .avr{fill:none;stroke:#2f63b8;stroke-width:3}.fcard.f .avr{stroke:#c23a73}
.fcard .sxb circle{fill:#2f63b8;stroke:#fff;stroke-width:2}.fcard.f .sxb circle{fill:#c23a73}
.fcard .sxb text{fill:#fff;font-size:12px;font-weight:900;dominant-baseline:central;font-family:system-ui,sans-serif}
.fcard .n1{font-weight:800;fill:#1f1a12}.fcard .n2{font-size:11.5px;fill:#5d4d33;font-family:Inter,system-ui,sans-serif}
.fcard .rb text{fill:#fff;font-weight:800;dominant-baseline:auto}.fcard .rb .r1{font-size:13px}.fcard .rb .r2{font-size:10.5px;opacity:.92;font-family:Inter,system-ui,sans-serif}
.fcard.kc-me .rb text{fill:#2a1a00}
.fcard.foc .bx{stroke:#e0a100;stroke-width:5}
.fcard .star circle{fill:#fff6d6;stroke:#e0a100;stroke-width:2.5}.fcard .star text{font-size:15px;dominant-baseline:central}
.fcard.sel .bx{stroke-width:5;stroke:#f2a400}
.fcard:hover .bx{stroke-width:4}
.fcard.dim{opacity:.32;transition:opacity .35s}
.fcard.pop .fin{animation:fpop2 .9s cubic-bezier(.2,1.5,.4,1) both}
@keyframes fpop2{0%{transform:scale(.2) translateY(40px);opacity:0}60%{opacity:1}100%{transform:none}}
.fln.blood{stroke:#4d6487;stroke-width:2.8}
.fln.far{opacity:.28;stroke-width:1.6!important}
.hassel .fln:not(.lit){opacity:.15}.hassel .fmed:not(.lit){opacity:.25}
.fln.lit{opacity:1!important;stroke-width:3.8!important;filter:drop-shadow(0 0 4px #ffd34d)}
.fmed.far{opacity:.5}.fmed.far .flaw{display:none}.fmed.lit{opacity:1!important}.fmed.lit .flaw{display:block}
.fam-modes{display:grid;grid-template-columns:repeat(3,1fr);gap:6px;background:linear-gradient(180deg,#f6e8cb,#ecd6a8);border:2px solid #d2b57c;border-radius:18px;padding:5px;margin:10px 0 6px}
.fam-modes button{border:0;border-radius:14px;padding:9px 6px;background:transparent;font:inherit;font-weight:800;color:#5a4320;cursor:pointer;display:flex;flex-direction:column;align-items:center;gap:3px;line-height:1.15;transition:background .25s,transform .2s}
.fam-modes button .i{font-size:24px}
.fam-modes button:hover{transform:translateY(-1px)}
.fam-modes button.on{background:linear-gradient(180deg,#fffdf6,#ffe2a1);box-shadow:0 4px 12px rgba(120,80,10,.25);color:#2e2008}
.fam-step{display:flex;align-items:center;justify-content:center;gap:10px;margin:10px 0 6px;flex-wrap:wrap}
.fam-step .sbtn{border:2px solid #b48a45;background:linear-gradient(180deg,#fffaf0,#f1d9a6);border-radius:999px;padding:8px 18px;font:inherit;font-weight:800;color:#3a2a12;cursor:pointer;min-height:44px;box-shadow:0 2px 6px rgba(80,50,10,.15)}
.fam-step .sbtn:active{transform:scale(.96)}
.fam-step .play{background:linear-gradient(180deg,#f0ab45,#c46f12);color:#fff;border-color:#9a540c;min-width:56px}
.fam-step .cnt{font-weight:800;min-width:74px;text-align:center;color:#5a4320}
.fam-sum{margin-top:18px}
.fam-sum h2{font-family:'Cormorant Garamond',serif;font-size:1.7em;margin:6px 0}
.fam-sum .from{background:#fff3cf;border:2px solid #e8c25a;border-radius:14px;padding:8px 12px;margin:6px 0 10px}
.fam-chips{display:flex;flex-wrap:wrap;gap:6px;margin:8px 0}
.fam-chips span{display:inline-flex;align-items:center;gap:5px;border-radius:999px;padding:3px 10px;font-size:.82em;font-weight:700;background:#fffaf0;border:1.5px solid #d8bd8a}
.fam-chips i{width:12px;height:12px;border-radius:50%;display:inline-block}
details.sg{border:2px solid #d8bd8a;border-radius:18px;background:linear-gradient(180deg,#fffaf0,#f8eed8);margin:10px 0;padding:4px 14px 10px}
details.sg>summary{cursor:pointer;font-weight:800;font-size:1.12em;padding:8px 0;list-style:none;display:flex;align-items:center;gap:8px}
details.sg>summary::-webkit-details-marker{display:none}
details.sg>summary::after{content:'▾';margin-left:auto;transition:transform .25s}details.sg:not([open])>summary::after{transform:rotate(-90deg)}
.sgrid{display:grid;grid-template-columns:repeat(auto-fill,minmax(290px,1fr));gap:10px}
.si{display:flex;gap:10px;align-items:flex-start;background:#fffdf8;border:1.5px solid #e6d3aa;border-left:6px solid #2f63b8;border-radius:14px;padding:10px;box-shadow:0 2px 6px rgba(80,50,10,.08)}
.si.f{border-left-color:#c23a73}.si.me{background:#fff6d9;border-color:#e8c25a}
.sav{width:54px;height:54px;flex:0 0 54px;border-radius:50%;border:3px solid #2f63b8;background:radial-gradient(circle at 50% 35%,#e6f0ff,#8fb3ea)}
.sav.f{border-color:#c23a73;background:radial-gradient(circle at 50% 35%,#ffe9f1,#f19ac0)}
.si .nm{font-weight:800;font-size:1.05em}.si .nm a{color:inherit;text-decoration:none}.si .nm small{font-weight:500;color:#6b5a3e}
.si .sxg{font-weight:900;margin-left:4px;color:#2f63b8}.si.f .sxg{color:#c23a73}
.si .rel{display:inline-block;color:#fff;border-radius:999px;padding:2px 11px;font-weight:800;font-size:.86em;margin:4px 0 2px}
.si .how{font-size:.8em;color:#6b5a3e;margin:2px 0}
.si .fl{font-size:.84em;margin-top:3px}.si .fl b{color:#5a4320}
.si .rf{font-size:.76em;margin-top:4px}.si .rf a{margin-right:6px;white-space:nowrap}
@media (max-width:760px){.fam-modes button{font-size:.8em;padding:8px 2px}.fam-modes button .i{font-size:21px}.fam-svgwrap{height:60vh}.sgrid{grid-template-columns:1fr}.fam-step{flex-wrap:nowrap;gap:6px}.fam-step .sbtn{padding:8px 11px;font-size:.88em}.fam-step .cnt{min-width:46px;font-size:.84em}.fam-bar{font-size:.88em;gap:6px}.fam-ch{width:128px}}
`;
document.head.appendChild(css);

/* ---------- chapter model ---------- */
let CH=null, PP={}, kidsOf={}, REL=[], POS={}, CAMV=null;
const vis=id=>!!(id&&PP[id]&&!id.startsWith('x_'));
const sx=id=>PP[id]&&PP[id].sex;
const par=id=>PP[id]?[PP[id].father,PP[id].mother].filter(Boolean):[];
const kids=id=>kidsOf[id]||[];
const sib=(a,b)=>a!==b&&!!PP[a]&&!!PP[b]&&!!((PP[a].father&&PP[a].father===PP[b].father)||(PP[a].mother&&PP[a].mother===PP[b].mother));
const half=(a,b)=>{const A=PP[a],B=PP[b];if(A.father&&A.father===B.father&&A.mother&&B.mother&&A.mother!==B.mother)return 'f';if(A.mother&&A.mother===B.mother&&A.father&&B.father&&A.father!==B.father)return 'm';return null};
const older=(a,b)=>{if(!sib(a,b))return null;const x=PP[a].b,y=PP[b].b;return x==null||y==null?null:x<y};
const sibs=id=>Object.keys(PP).filter(o=>sib(id,o));
const MAR=['wife','levirate','betrothed','concubine'], ILL=['incest','adultery','rape','attempt','prostitute'], VIOL=['rape','attempt'];
const medOf=r=>r.t==='rape'?'🚨':r.t==='attempt'?'🛑':r.force?'✋':r.t==='concubine'?'🔗':ILL.includes(r.t)?'⚠️':'💍';
const spouses=id=>REL.filter(r=>MAR.includes(r.t)&&(r.a===id||r.b===id)).map(r=>({id:r.a===id?r.b:r.a,t:r.t}));
const lpOf=id=>{const p=PP[id];return vis(p.father)?p.father:vis(p.mother)?p.mother:null};

/* ---------- kinship engine: tokens rendered per language ---------- */
function kin(me,x){
  const out=[];const add=t=>{const k=JSON.stringify(t);if(!out.some(o=>JSON.stringify(o)===k))out.push(t)};
  if(!vis(me)||!vis(x)) return out;
  if(me===x) return [{k:'me'}];
  const X=sx(x);
  if(PP[me].father===x||PP[me].mother===x) add({k:'par',sex:X});
  if(PP[x].father===me||PP[x].mother===me) add({k:'child',sex:X});
  if(sib(me,x)) add({k:'sib',sex:X,old:older(x,me),half:half(x,me)});
  const direct=out.length>0;
  REL.forEach(r=>{if(!((r.a===me&&r.b===x)||(r.b===me&&r.a===x)))return;
    if(MAR.includes(r.t)) add({k:'spouse',sex:X,t:r.t}); else add({k:'sexrel',t:r.t})});
  if(sx(me)==='f'&&X==='f'){const mine=spouses(me).map(s=>s.id);if(spouses(x).some(s=>mine.includes(s.id))) add({k:'cowife'})}
  par(me).forEach(p=>{ if(!PP[p]) return; const side=sx(p)==='m'?'f':'m'; // f = father's side, m = mother's side
    if(PP[p].father===x||PP[p].mother===x) add({k:'gp',side,sex:X});
    if(sib(p,x)) add({k:'psib',side,sex:X,old:older(x,p)});
    if(!direct) sibs(p).forEach(q=>{ if(spouses(q).some(s=>s.id===x&&s.t!=='concubine')) add({k:'psibsp',side,ps:sx(q),sex:X}) });
    if(!direct) par(x).forEach(q=>{ if(sib(p,q)) add({k:'cousin',cross:sx(p)!==sx(q),side,ps:sx(q),sex:X,ego:sx(me)}) }) });
  kids(me).forEach(c=>{ if(PP[x].father===c||PP[x].mother===c) add({k:'gc',via:sx(c),sex:X});
    if(spouses(c).some(s=>s.id===x&&s.t!=='concubine')) add({k:'childsp',sex:X}) });
  sibs(me).forEach(s=>{ if(PP[x].father===s||PP[x].mother===s) add({k:'sibch',ss:sx(s),sex:X,ego:sx(me)});
    if(spouses(s).some(z=>z.id===x&&z.t!=='concubine')) add({k:'sibsp',ss:sx(s),old:older(s,me),sex:X}) });
  spouses(me).filter(s=>s.t!=='concubine').forEach(sp=>{ const s=sp.id; if(PP[s].father===x||PP[s].mother===x) add({k:'spp',sex:X});
    if(sib(s,x)) add({k:'spsib',sex:X,old:older(x,s),ego:sx(me)}) });
  if(!out.length){const p=path(me,x); if(p) add(p)}
  return out;
}
function path(a,b){
  const nb=id=>{const r=[];par(id).filter(vis).forEach(p=>r.push([p,sx(p)==='m'?'father':'mother']));kids(id).filter(vis).forEach(c=>r.push([c,sx(c)==='m'?'son':'daughter']));
    sibs(id).filter(vis).forEach(s=>r.push([s,sx(s)==='m'?'brother':'sister']));spouses(id).forEach(s=>r.push([s.id,sx(s.id)==='m'?'husband':'wife']));return r};
  const prev={[a]:null},q=[a];
  while(q.length){const c=q.shift();if(c===b)break;for(const [n,l] of nb(c)){if(!(n in prev)){prev[n]=[c,l];q.push(n)}}}
  if(!(b in prev)) return null; const st=[];let c=b;while(prev[c]){st.unshift(prev[c][1]);c=prev[c][0]}
  if(st.length>8) return null;
  if(st.length>=3&&st.every(s=>s==='father'||s==='mother')) return {k:'ggp',n:st.length,sex:sx(b),steps:st};
  if(st.length>=3&&st.every(s=>s==='son'||s==='daughter')) return {k:'ggc',n:st.length,sex:sx(b),steps:st};
  return {k:'path',steps:st};
}
const KW={
te:{me:'నేను ⭐',father:'నాన్న',mother:'अమ్మ',son:'కొడుకు',daughter:'కూతురు',brother:'సోదరుడు',sister:'సోదరి',husband:'భర్త',wife:'భార్య',
  eB:'अన్న',yB:'తమ్ముడు',B:'अన్న / తమ్ముడు',eS:'अక్క',yS:'చెల్లి',S:'अక్క / చెల్లి',halfP:'సవతి ',halfF:'ఒకే తండ్రి, వేరే తల్లి',halfM:'ఒకే తల్లి, వేరే తండ్రి',
  concF:'ఉపపత్ని',concM:'యజమాని (ఈమె अతని ఉపపత్ని)',levF:'భార్య (చనిపోయిన సోదరుని భార్య)',levM:'భర్త (చనిపోయిన భర్త సోదరుడు)',betF:'కాబోయే భార్య',betM:'కాబోయే భర్త',cowife:'సవతి',
  incest:'వావివరుస का दशक తప్పిన లైంగిక సంబంధం',adultery:'अక్రమ సంబంధం',rape:'अత్యాచారం',attempt:'अత్యాచార ప్రయత్నం',prostitute:'వేశ్యతో సంబంధం',
  gp:{fm:'తాత (నాన్న నాన్న)',ff:'నాయనమ్మ',mm:'తాత (अమ్మ నాన్న)',mf:'अమ్మమ్మ'},gc:['మనవడు','మనవరా का दशक','మనవడు','మనవరా का दशक'],
  FeB:'పెదనాన్న',FyB:'బాబాయి',FB:'పెదనాన్న / బాబాయి',FZ:'अత్త (నాన్న సోదరి)',MB:'మేనమామ',MeZ:'పెద్దమ్మ',MyZ:'పిన్ని',MZ:'పెద్దమ్మ / పిన్ని',
  FBW:'పెద్దమ్మ / పిన్ని',FZH:'మామయ్య (अత్త భర్త)',MBW:'अత్త (మేనమామ భార్య)',MZH:'పెదనాన్న / బాబాయి',
  par:' వరుస',crossM:{m:'బావ / బావమరిది',f:'బావ'},crossF:'వదిన / మరద का दशक',crossTag:' (మేనరికం)',
  sibchP:['కొడుకు వరుస','కూతురు వరుస'],sibchX:['మేనల్ का दशकడు','మేనకోడ का दशक'],childsp:['अల్ का दशकడు','కోడ का दशक'],
  bw:['వదిన','మరద का दशक'],sh:['బావ (अక్క భర్త)','బావ / మరిది (చెల్లి భర్త)'],spp:['మామ (మామగారు)','अత్త (अత్తగారు)'],
  wb:['బావ','బావమరిది'],ws:['వదిన','మరద का दशक'],hb:['బావ','మరిది'],hs:['వదిన','ఆడపడుచు'],
  ggp:['ముత్తాత','ముత్తవ్వ'],ggc:['మునిమనవడు','మునిమనవరా का दशक'],gen:n=>` (${n} తరా का दशक)`},
kn:{me:'ನಾನು ⭐',father:'ಅಪ್ಪ',mother:'ಅಮ್ಮ',son:'ಮಗ',daughter:'ಮಗಳು',brother:'ಸಹೋದರ',sister:'ಸಹೋದರಿ',husband:'ಗಂಡ',wife:'ಹೆಂಡತಿ',
  eB:'ಅಣ್ಣ',yB:'ತಮ್ಮ',B:'ಅಣ್ಣ / ತಮ್ಮ',eS:'ಅಕ್ಕ',yS:'ತಂಗಿ',S:'ಅಕ್ಕ / ತಂಗಿ',halfP:'ಮಲ-',halfF:'ಒಂದೇ ತಂದೆ, ಬೇರೆ ತಾಯಿ',halfM:'ಒಂದೇ ತಾಯಿ, ಬೇರೆ ತಂದೆ',
  concF:'ಉಪಪತ್ನಿ',concM:'ಯಜಮಾನ (ಈಕೆ ಅವನ ಉಪಪತ್ನಿ)',levF:'ಹೆಂಡತಿ (ಸತ್ತ ಸಹೋದರನ ಹೆಂಡತಿ)',levM:'ಗಂಡ (ಸತ್ತ ಗಂಡನ ಸಹೋದರ)',betF:'ನಿಶ್ಚಿತ ವಧು',betM:'ನಿಶ್ಚಿತ ವರ',cowife:'ಸವತಿ',
  incest:'ವರಸೆ ತಪ್ಪಿದ ಲೈಂಗಿಕ ಸಂಬಂಧ',adultery:'ಅಕ್ರಮ ಸಂಬಂಧ',rape:'ಅತ್ಯಾಚಾರ',attempt:'ಅತ್ಯಾಚಾರದ ಯತ್ನ',prostitute:'ವೇಶ್ಯೆಯೊಂದಿಗೆ ಸಂಬಂಧ',
  gp:{fm:'ಅಜ್ಜ (ಅಪ್ಪನ ಅಪ್ಪ)',ff:'ಅಜ್ಜಿ (ಅಪ್ಪನ ಅಮ್ಮ)',mm:'ಅಜ್ಜ (ಅಮ್ಮನ ಅಪ್ಪ)',mf:'ಅಜ್ಜಿ (ಅಮ್ಮನ ಅಮ್ಮ)'},gc:['ಮೊಮ್ಮಗ','ಮೊಮ್ಮಗಳು','ಮೊಮ್ಮಗ','ಮೊಮ್ಮಗಳು'],
  FeB:'ದೊಡ್ಡಪ್ಪ',FyB:'ಚಿಕ್ಕಪ್ಪ',FB:'ದೊಡ್ಡಪ್ಪ / ಚಿಕ್ಕಪ್ಪ',FZ:'ಅತ್ತೆ (ಅಪ್ಪನ ಸಹೋದರಿ)',MB:'ಸೋದರಮಾವ',MeZ:'ದೊಡ್ಡಮ್ಮ',MyZ:'ಚಿಕ್ಕಮ್ಮ',MZ:'ದೊಡ್ಡಮ್ಮ / ಚಿಕ್ಕಮ್ಮ',
  FBW:'ದೊಡ್ಡಮ್ಮ / ಚಿಕ್ಕಮ್ಮ',FZH:'ಮಾವ (ಅತ್ತೆಯ ಗಂಡ)',MBW:'ಅತ್ತೆ (ಮಾವನ ಹೆಂಡತಿ)',MZH:'ದೊಡ್ಡಪ್ಪ / ಚಿಕ್ಕಪ್ಪ',
  par:' ವರಸೆ',crossM:{m:'ಭಾವ / ಮೈದುನ',f:'ಭಾವ'},crossF:'ಅತ್ತಿಗೆ / ನಾದಿನಿ',crossTag:' (ಸೋದರ ಸಂಬಂಧ)',
  sibchP:['ಮಗ ವರಸೆ','ಮಗಳು ವರಸೆ'],sibchX:['ಸೋದರಳಿಯ','ಸೋದರ ಸೊಸೆ'],childsp:['ಅಳಿಯ','ಸೊಸೆ'],
  bw:['ಅತ್ತಿಗೆ','ನಾದಿನಿ (ತಮ್ಮನ ಹೆಂಡತಿ)'],sh:['ಭಾವ (ಅಕ್ಕನ ಗಂಡ)','ಭಾವ / ಮೈದುನ (ತಂಗಿಯ ಗಂಡ)'],spp:['ಮಾವ (ಮಾವನವರು)','ಅತ್ತೆ (ಅತ್ತೆಯವರು)'],
  wb:['ಭಾವ','ಬಾವಮೈದುನ'],ws:['ಅತ್ತಿಗೆ','ನಾದಿನಿ'],hb:['ಭಾವ','ಮೈದುನ'],hs:['ಅತ್ತಿಗೆ','ನಾದಿನಿ'],
  ggp:['ಮುತ್ತಜ್ಜ','ಮುತ್ತಜ್ಜಿ'],ggc:['ಮರಿಮೊಮ್ಮಗ','ಮರಿಮೊಮ್ಮಗಳು'],gen:n=>` (${n} ತಲೆಮಾರು)`},
hi:{me:'मैं ⭐',father:'पिता',mother:'माँ',son:'बेटा',daughter:'बेटी',brother:'भाई',sister:'बहन',husband:'पति',wife:'पत्नी',
  eB:'बड़ा भाई (भैया)',yB:'छोटा भाई',B:'भाई',eS:'बड़ी बहन (दीदी)',yS:'छोटी बहन',S:'बहन',halfP:'सौतेला ',halfPF:'सौतेली ',halfF:'एक पिता, अलग माँ',halfM:'एक माँ, अलग पिता',
  concF:'रखैल (उपपत्नी)',concM:'मालिक (वह उसकी रखैल थी)',levF:'पत्नी (मरे भाई की विधवा)',levM:'पति (मरे पति का भाई)',betF:'मंगेतर',betM:'मंगेतर',cowife:'सौतन',
  incest:'परिवार में वर्जित यौन संबंध',adultery:'अवैध संबंध (व्यभिचार)',rape:'बलात्कार',attempt:'बलात्कार का प्रयास',prostitute:'वेश्या से संबंध',
  gp:{fm:'दादा',ff:'दादी',mm:'नाना',mf:'नानी'},gc:['पोता','पोती','नाती','नातिन'],
  FeB:'ताऊ',FyB:'चाचा',FB:'ताऊ / चाचा',FZ:'बुआ',MB:'मामा',MeZ:'मौसी',MyZ:'मौसी',MZ:'मौसी',
  FBW:'ताई / चाची',FZH:'फूफा',MBW:'मामी',MZH:'मौसा',
  cous:{fm:'चचेरा',ff:'फुफेरा',mm:'ममेरा',mf:'मौसेरा'},
  sibchB:['भतीजा','भतीजी'],sibchZ:['भांजा','भांजी'],childsp:['दामाद','बहू'],
  bw:['भाभी','छोटे भाई की पत्नी'],sh:['जीजा','बहनोई'],spp:['ससुर','सास'],
  wb:['साला','साला'],ws:['साली','साली'],hb:['जेठ','देवर'],hs:['ननद','ननद'],
  ggp:['परदादा','परदादी'],ggc:['परपोता','परपोती'],gen:n=>` (${n} पीढ़ी)`},
ta:{me:'நான் ⭐',father:'அப்பா',mother:'அம்மா',son:'மகன்',daughter:'மகள்',brother:'சகோதரன்',sister:'சகோதரி',husband:'கணவன்',wife:'மனைவி',
  eB:'அண்ணன்',yB:'தம்பி',B:'அண்ணன் / தம்பி',eS:'அக்கா',yS:'தங்கை',S:'அக்கா / தங்கை',halfP:'',halfF:'ஒரே தந்தை, வேறு தாய்',halfM:'ஒரே தாய், வேறு தந்தை',
  concF:'மறுமனையாட்டி',concM:'எஜமான் (இவள் அவனுடைய மறுமனையாட்டி)',levF:'மனைவி (இறந்த சகோதரனின் மனைவி)',levM:'கணவன் (இறந்த கணவனின் சகோதரன்)',betF:'நிச்சயிக்கப்பட்ட பெண்',betM:'நிச்சயிக்கப்பட்ட மணமகன்',cowife:'சக்களத்தி',
  incest:'முறைகேடான உறவு (நெருங்கிய உறவினருடன்)',adultery:'கள்ள உறவு (விபசாரம்)',rape:'பாலியல் வன்முறை',attempt:'பாலியல் வன்முறை முயற்சி',prostitute:'வேசியுடன் உறவு',
  gp:{fm:'தாத்தா (அப்பாவின் அப்பா)',ff:'பாட்டி (அப்பாவின் அம்மா)',mm:'தாத்தா (அம்மாவின் அப்பா)',mf:'பாட்டி (அம்மாவின் அம்மா)'},gc:['பேரன்','பேத்தி','பேரன்','பேத்தி'],
  FeB:'பெரியப்பா',FyB:'சித்தப்பா',FB:'பெரியப்பா / சித்தப்பா',FZ:'அத்தை',MB:'மாமா',MeZ:'பெரியம்மா',MyZ:'சித்தி',MZ:'பெரியம்மா / சித்தி',
  FBW:'பெரியம்மா / சித்தி',FZH:'மாமா (அத்தையின் கணவர்)',MBW:'அத்தை (மாமாவின் மனைவி)',MZH:'பெரியப்பா / சித்தப்பா',
  par:' முறை',crossM:{m:'மச்சான்',f:'அத்தான்'},crossF:{m:'முறைப்பெண்',f:'மச்சினி'},crossTag:' (அத்தை/மாமன் பிள்ளை)',
  sibchP:['மகன் முறை','மகள் முறை'],sibchX:['மருமகன்','மருமகள்'],childsp:['மருமகன்','மருமகள்'],
  bw:['அண்ணி','தம்பியின் மனைவி'],sh:['அத்தான் (அக்காவின் கணவர்)','மைத்துனன் (தங்கையின் கணவர்)'],spp:['மாமனார்','மாமியார்'],
  wb:['மைத்துனன்','மைத்துனன்'],ws:['மச்சினி','மச்சினி'],hb:['மூத்த மைத்துனர்','கொழுந்தன்'],hs:['நாத்தனார்','நாத்தனார்'],
  ggp:['கொள்ளுத் தாத்தா','கொள்ளுப் பாட்டி'],ggc:['கொள்ளுப் பேரன்','கொள்ளுப் பேத்தி'],gen:n=>` (${n} தலைமுறை)`},
en:{me:'me ⭐',father:'father',mother:'mother',son:'son',daughter:'daughter',brother:'brother',sister:'sister',husband:'husband',wife:'wife',
  eB:'elder brother',yB:'younger brother',B:'brother',eS:'elder sister',yS:'younger sister',S:'sister',halfP:'half-',halfF:'same father, different mother',halfM:'same mother, different father',
  concF:'concubine',concM:'master (she was his concubine)',levF:"wife (dead brother's widow)",levM:"husband (dead husband's brother)",betF:'fiancée',betM:'fiancé',cowife:'co-wife',
  incest:'incest (sex within the family)',adultery:'adultery / illicit affair',rape:'rape',attempt:'attempted rape / forced attempt',prostitute:'with a prostitute',
  gp:{fm:"grandfather (father's side)",ff:"grandmother (father's side)",mm:"grandfather (mother's side)",mf:"grandmother (mother's side)"},gc:["grandson (son's son)","granddaughter (son's daughter)","grandson (daughter's son)","granddaughter (daughter's daughter)"],
  FeB:"uncle (father's elder brother)",FyB:"uncle (father's younger brother)",FB:"uncle (father's brother)",FZ:"aunt (father's sister)",MB:"uncle (mother's brother)",MeZ:"aunt (mother's elder sister)",MyZ:"aunt (mother's younger sister)",MZ:"aunt (mother's sister)",
  FBW:"aunt (father's brother's wife)",FZH:"uncle (father's sister's husband)",MBW:"aunt (mother's brother's wife)",MZH:"uncle (mother's sister's husband)",
  sibchB:['nephew','niece'],sibchZ:['nephew','niece'],childsp:['son-in-law','daughter-in-law'],
  bw:["sister-in-law (elder brother's wife)","sister-in-law (younger brother's wife)"],sh:["brother-in-law (elder sister's husband)","brother-in-law (younger sister's husband)"],spp:['father-in-law','mother-in-law'],
  wb:["brother-in-law (wife's brother)","brother-in-law (wife's brother)"],ws:["sister-in-law (wife's sister)","sister-in-law (wife's sister)"],hb:["brother-in-law (husband's brother)","brother-in-law (husband's brother)"],hs:["sister-in-law (husband's sister)","sister-in-law (husband's sister)"],
  ggp:['great-grandfather','great-grandmother'],ggc:['great-grandson','great-granddaughter'],gen:n=>''}
};
function kword(t,L){
  const W=KW[L]||KW.te, f=t.sex==='f', I=f?1:0;
  const sibw=(sex,old)=>sex==='m'?(old==null?W.B:old?W.eB:W.yB):(old==null?W.S:old?W.eS:W.yS);
  const chain=st=>st.map(s=>W[s]).join(' → ');
  switch(t.k){
  case 'me': return W.me;
  case 'par': return f?W.mother:W.father;
  case 'child': return f?W.daughter:W.son;
  case 'sib': {let w=sibw(t.sex,t.old); if(t.half) w=(L==='hi'&&f?W.halfPF:W.halfP)+w+' ('+(t.half==='f'?W.halfF:W.halfM)+')'; return w}
  case 'spouse': return t.t==='concubine'?(f?W.concF:W.concM):t.t==='levirate'?(f?W.levF:W.levM):t.t==='betrothed'?(f?W.betF:W.betM):(f?W.wife:W.husband);
  case 'cowife': return W.cowife;
  case 'sexrel': return W[t.t];
  case 'gp': return W.gp[t.side+(f?'f':'m')];
  case 'gc': return W.gc[(t.via==='f'?2:0)+I];
  case 'psib': return t.side==='m'?(f?(t.old==null?W.MZ:t.old?W.MeZ:W.MyZ):W.MB):(f?W.FZ:(t.old==null?W.FB:t.old?W.FeB:W.FyB));
  case 'psibsp': return t.side==='m'?(t.ps==='m'?W.MBW:W.MZH):(t.ps==='m'?W.FBW:W.FZH);
  case 'cousin': {
    if(L==='hi') return W.cous[t.side+t.ps].replace(/ा$/,f?'ी':'ा')+' '+(f?W.S:W.B);
    if(L==='en') return t.cross?'cross-cousin (a marriage-cousin in South India)':'parallel cousin (counted as a '+(f?'sister':'brother')+' in India)';
    if(!t.cross) return sibw(t.sex,null)+W.par;
    return (f?(typeof W.crossF==='string'?W.crossF:W.crossF[t.ego]):W.crossM[t.ego])+W.crossTag }
  case 'sibch': if(L==='hi'||L==='en') return (t.ss==='m'?W.sibchB:W.sibchZ)[I]+(L==='en'?(t.ss==='m'?" (brother's child)":" (sister's child)"):'');
    return (t.ss===t.ego?W.sibchP:W.sibchX)[I];
  case 'childsp': return W.childsp[I];
  case 'sibsp': return t.ss==='m'?W.bw[t.old===false?1:0]:W.sh[t.old===false?1:0];
  case 'spp': return W.spp[I];
  case 'spsib': {const y=t.old===false?1:0; return t.ego==='m'?(f?W.ws[y]:W.wb[y]):(f?W.hs[y]:W.hb[y])}
  case 'ggp': return W.ggp[I]+(L==='en'?(t.n>3?' ×'+(t.n-2):''):(t.n>3?W.gen(t.n):'')+' ('+chain(t.steps)+')');
  case 'ggc': return W.ggc[I]+(L==='en'?(t.n>3?' ×'+(t.n-2):''):(t.n>3?W.gen(t.n):'')+' ('+chain(t.steps)+')');
  case 'path': return chain(t.steps);
  }
  return '';
}
const kinTx=t=>tx({n:kword(t,NL),en:kword(t,'en')});
const kinShort=t=>{let s=mode==='en'?kword(t,'en'):kword(t,NL);if(t.k==='path'){const p=s.split(' → ');s=p.length>2?'…→ '+p.slice(-2).join(' → '):s}s=s.replace(/ \(.*\)$/,'');return [...s].length>18?[...s].slice(0,17).join('')+'…':s};

/* ---------- automatic layout ---------- */

/* ---------- v2 helpers: focus person, relation category, avatars ---------- */
const FOC=()=>st.me&&vis(st.me)?st.me:(CH&&vis(CH._focus)?CH._focus:null);
const KCAT={par:'b',child:'b',sib:'b',gp:'b',gc:'b',ggp:'b',ggc:'b',psib:'b',cousin:'b',sibch:'b',spouse:'s',cowife:'s',childsp:'i',sibsp:'i',spp:'i',spsib:'i',psibsp:'i',sexrel:'x',me:'me'};
const KCOL={b:'#a86a12',s:'#c0395a',i:'#1f7f74',x:'#6f3aa8',o:'#7a6a50',me:'#d49b00',n:'#b9a888'};
function kcat(ks){ if(!ks||!ks.length) return 'n'; if(ks.some(t=>t.k==='sexrel')) return 'x';
  const t=ks[0]; if(t.k==='path') return t.steps.every(x=>/father|mother|son|daughter|brother|sister/.test(x))?'b':'o'; return KCAT[t.k]||'o' }
function kwClean(t,L){ let w=kword(t,L)||''; if(t.k==='path'){const p=w.split(' → ');w=p.length>2?'…→ '+p.slice(-2).join(' → '):w} return w.replace(/ \(.*?\)/g,'') }
const cut=(w,n)=>[...w].length>n?[...w].slice(0,n-1).join('')+'…':w;
function relTxt(ks,L){ if(!ks.length) return UW.noRel[L]||UW.noRel.en; if(ks[0].k==='me') return (UW.focusW[L]||UW.focusW.en);
  return cut(ks.slice(0,2).map(t=>kwClean(t,L)).join(' + '),24) }
function pathIds(a,b){ const nb=id=>[...par(id),...kids(id),...sibs(id),...spouses(id).map(s=>s.id)].filter(vis);
  const prev={[a]:null},q=[a]; while(q.length){const c=q.shift();if(c===b)break;for(const n of nb(c)) if(!(n in prev)){prev[n]=c;q.push(n)}}
  if(!(b in prev)) return null; const r=[b]; let c=b; while(prev[c]){c=prev[c];r.unshift(c)} return r }
function avk(p){ const e=icon(p); return e==='👥'?'grp':e==='👑'?(p.sex==='f'?'q':'k'):e==='👴'?'mo':e==='🧔'?'m':e==='👦'?'b':e==='👵'?'fo':e==='👩'?'f':e==='👧'?'g':(p.sex==='f'?'f':'m') }
const AVDEFS=(()=>{ const SK='#f1c6a0',HR='#3d2614',GR='#dcd6cc';
  const robe=c=>`<path d="M5,64 C7,46 17,40 30,40 C43,40 53,46 55,64 Z" fill="${c}"/><path d="M25,40 L30,53 L35,40 Z" fill="#ffffff66"/>`;
  const face=(smile=1)=>`<circle cx="30" cy="27" r="11" fill="${SK}"/><circle cx="26" cy="26.5" r="1.4" fill="#3a2414"/><circle cx="34" cy="26.5" r="1.4" fill="#3a2414"/><circle cx="23.5" cy="30" r="2" fill="#f29c9c" opacity=".55"/><circle cx="36.5" cy="30" r="2" fill="#f29c9c" opacity=".55"/>${smile?'<path d="M26.5,31.5 Q30,34.5 33.5,31.5" stroke="#9a4a2a" stroke-width="1.3" fill="none" stroke-linecap="round"/>':''}`;
  const cap=h=>`<path d="M18.6,26 C17.5,12.5 42.5,12.5 41.4,26 C38,19.5 22,19.5 18.6,26Z" fill="${h}"/>`;
  const beard=h=>`<path d="M19.2,27.5 C19.5,42 40.5,42 40.8,27.5 C38,34.5 22,34.5 19.2,27.5Z" fill="${h}"/><path d="M26.5,33 Q30,35 33.5,33" stroke="#7a3a1a" stroke-width="1.2" fill="none"/>`;
  const crown=`<path d="M19,14 L20.5,5 L25.3,10.5 L30,3 L34.7,10.5 L39.5,5 L41,14 Z" fill="#f6c02a" stroke="#9a6a00" stroke-width="1.1"/><circle cx="30" cy="9.5" r="1.6" fill="#d23a3a"/>`;
  const hairBack=h=>`<path d="M17,42 C13,22 18,13.5 30,13.5 C42,13.5 47,22 43,42 Z" fill="${h}"/>`;
  const veil=v=>`<path d="M14.5,44 C12,20 18,11.5 30,11.5 C42,11.5 48,20 45.5,44 L41,44 C42,25 38,18.5 30,18.5 C22,18.5 18,25 19,44Z" fill="${v}"/>`;
  const man=(h,b,c,extra='')=>robe(c)+face(!b)+cap(h)+(b?beard(b):'')+extra;
  const woman=(h,v,c,extra='')=>hairBack(h)+robe(c)+face()+(v?veil(v):`<path d="M19,25 C19,14.5 41,14.5 41,25 C36,18.5 24,18.5 19,25Z" fill="${h}"/>`)+extra;
  const sym=(id,body)=>`<symbol id="av-${id}" viewBox="0 0 60 60"><g clip-path="url(#avclip)">${body}</g></symbol>`;
  const mini=(x,y,sc,b)=>`<g transform="translate(${x},${y}) scale(${sc})">${b}</g>`;
  return `<clipPath id="avclip"><circle cx="30" cy="30" r="29.5"/></clipPath>`+
   sym('m',man(HR,HR,'#2f5fae'))+sym('mo',man(GR,GR,'#4b5f8a'))+sym('b',man(HR,'','#3f86c9'))+
   sym('f',woman(HR,'#f4e3c1','#c23a73'))+sym('fo',woman(GR,'#ece7df','#9a4a73'))+
   sym('g',woman(HR,'','#e0679a','<circle cx="18" cy="38" r="3.4" fill="'+HR+'"/><circle cx="42" cy="38" r="3.4" fill="'+HR+'"/>'))+
   sym('k',man(HR,HR,'#7a2fa8',crown))+sym('q',woman(HR,'','#7a2fa8',crown))+
   sym('grp',mini(-4,10,.62,woman(HR,'#f4e3c1','#c23a73'))+mini(26,10,.62,man(HR,HR,'#2f5fae'))+mini(11,2,.66,man(HR,'','#3f86c9')));
})();
const avSvg=(p,cls='sav')=>`<svg class="${cls} ${p.sex}" viewBox="0 0 60 60" aria-hidden="true"><use href="#av-${avk(p)}"/></svg>`;
const CW=184,CHH=100,GX=26,UX=CW+GX,UY=190,PAD=100;
function layout(){
  POS={}; const LS=st.all?null:shown().n, lv=id=>vis(id)&&(!LS||LS.has(id)), lpOf=id=>{const p=PP[id];return lv(p.father)?p.father:lv(p.mother)?p.mother:null};
  const ids=Object.keys(PP).filter(lv); const attach={};
  const descOf=(o,id)=>{let c=o,n=0;while(c&&n++<60){const p=PP[c];if(p.father===id||p.mother===id) return true;c=lpOf(c)||attach[c]}return false};
  const partnerCands=id=>REL.filter(r=>r.a===id||r.b===id).sort((a,b)=>(MAR.includes(b.t)?1:0)-(MAR.includes(a.t)?1:0)).map(r=>r.a===id?r.b:r.a).filter(lv);
  // pass 0: someone with no parents here sits next to a partner who has parents here
  // pass 1: a woman with no parents sits next to her partner; pass 2: anyone left
  for(let pass=0;pass<3;pass++) ids.forEach(id=>{ if(lpOf(id)||attach[id]) return;
    if(pass===1&&sx(id)!=='f') return;
    for(const o of partnerCands(id)){ if(attach[o]===id||descOf(o,id)) continue; if(pass===0&&!lpOf(o)) continue; attach[id]=attach[o]||o; break } });
  const partnersOf=id=>ids.filter(o=>attach[o]===id);
  const ordk=(a,b)=>((PP[a].b??50)-(PP[b].b??50))||(CH.people.indexOf(PP[a])-CH.people.indexOf(PP[b]));
  const childrenOf=id=>ids.filter(c=>{const l=lpOf(c);return l===id||(l&&attach[l]===id&&!lv(PP[c].father))});
  function measure(id,d){
    const parts=partnersOf(id);
    const left=parts.filter((p,i)=>i%2===1).reverse(), right=parts.filter((p,i)=>i%2===0);
    const rowIds=[...left,id,...right];
    const other=c=>{const p=PP[c];return p.father===id?p.mother:p.father};
    const gkey=c=>{const p=PP[c],ix=[p.father,p.mother].map(q=>rowIds.indexOf(q)).filter(i=>i>=0);return ix.length?ix.reduce((t,i)=>t+i,0)/ix.length:rowIds.indexOf(id)+0.5};
    // children of this person AND of partners who married in (they have no block of their own)
    const ks=[...new Set([...childrenOf(id),...parts.flatMap(q=>ids.filter(c=>lpOf(c)===q))])].sort((a,b)=>gkey(a)-gkey(b)||ordk(a,b));
    const isLeaf=c=>!childrenOf(c).length&&!partnersOf(c).length&&PP[c].gen==null;
    const leafs=ks.filter(isLeaf), grid=leafs.length>(VIEW==='tree'?3:6);
    const items=[]; let gi=null;
    ks.forEach(c=>{ if(grid&&isLeaf(c)){ if(!gi){const rows=Math.max(2,Math.ceil(leafs.length/(VIEW==='tree'?4:7))),cols=Math.ceil(leafs.length/rows);gi={grid:leafs,cols,rows,w:cols+0.5,d:d+1};items.push(gi)} } else items.push(measure(c,d+1)) });
    if(gi&&items.length>2){items.splice(items.indexOf(gi),1);items.splice(Math.floor(items.length/2),0,gi)}   // childless children sit right above the parent, bigger families to the sides
    const kw=items.reduce((s,b)=>s+b.w,0);
    return {id,d,rowIds,kids:ks,kb:items,w:Math.max(rowIds.length,kw,1),rw:rowIds.length,kw};
  }
  function place(B,x0){
    if(B.grid){ B.grid.forEach((c,k)=>{const r=Math.floor(k/B.cols),col=k%B.cols;POS[c]={x:x0+col+0.5+(r%2?0.5:0),y:B.d+r*0.62}}); return }
    const y=PP[B.id].gen??B.d;
    let cx=x0+(B.w-B.kw)/2; B.kb.forEach(k=>{place(k,cx);cx+=k.w});
    let mid=x0+B.w/2; if(B.kb.length){const xs=B.kids.map(c=>POS[c].x);mid=(Math.min(...xs)+Math.max(...xs))/2}
    const meI=B.rowIds.indexOf(B.id); let start=mid-meI-0.5; start=Math.max(x0,Math.min(start,x0+B.w-B.rw));
    B.rowIds.forEach((r,i)=>POS[r]={x:start+i+0.5,y:PP[r].gen??y});
  }
  const roots=ids.filter(id=>!lpOf(id)&&!attach[id]);
  let x=0; roots.forEach(r=>{const B=measure(r,0);place(B,x);x+=B.w+0.35});
  FB=ids.filter(id=>!POS[id]); ids.forEach(id=>{if(!POS[id]){POS[id]={x:x+0.5,y:0};x+=1}});
  ATT=attach; MAXY=Math.max(0,...Object.values(POS).map(q=>q.y));
  { const cols=Math.max(1,...Object.values(POS).map(q=>q.x)), a=PRINT?1.5:Math.max(.55,aspect()); UYT=Math.round(Math.min(430,Math.max(MAXY>10?205:235,(cols*UX/a-520)/(MAXY+1.2)))) }
}
let PNEW=null, FB=[], UYT=235, ATT={}, MAXY=0, VIEW=(QS.get('view')||store.get('famview','tree'))==='chart'?'chart':'tree';
const P=id=>VIEW==='tree'?{x:PAD+POS[id].x*UX,y:PAD+90+(MAXY-POS[id].y)*UYT}:{x:PAD+POS[id].x*UX,y:PAD+POS[id].y*UY};

/* ---------- state ---------- */
let st={step:-1,all:true,playing:false,timer:null,me:null,sel:null,voice:store.get('famvoice',false)};
function shown(){
  const S=CH.steps, mention=new Set(S.flatMap(s=>s.show.filter(k=>k.includes('+'))));
  if(st.all) return {n:new Set(Object.keys(PP).filter(vis)),r:null,mention};
  const n=new Set(),r=new Set();S.slice(0,st.step+1).forEach(s=>s.show.forEach(k=>k.includes('+')?r.add(k):n.add(k)));return {n,r,mention};
}
const rkey=r=>r.a+'+'+r.b;
const relOn=(r,sh)=>!sh.r||sh.r.has(rkey(r))||(!sh.mention.has(rkey(r))&&sh.n.has(r.a)&&sh.n.has(r.b));

/* ---------- SVG ---------- */
function icon(p){
  if(p.icon) return p.icon;
  if(/group|men_of|_men$|sons$|daughters$|people/.test(p.id)) return '👥';
  const en=((p.note||{}).en||'')+' '+((p.aka||{}).en||'');
  if(/\b(became king|was king|reigned|ruled as|became queen|ruled Judah|ruled Israel|king of Judah|king of Israel)\b/i.test(en)&&!/(wife|daughter|mother|son|sister) of (the )?king/i.test(en)) return '👑';
  const ch=kids(p.id).filter(vis), gch=ch.some(c=>kids(c).some(vis));
  return p.sex==='m'?(gch?'👴':ch.length?'🧔':'👦'):(gch?'👵':ch.length?'👩':'👧');
}
function lawLabel(r){ return r.law&&r.law.length?UN('forbid')+': '+r.law.map(refShort).join(', '):'' }

/* ---------- illustrated tree view: trunk, tapered bark branches, leaves, portrait medallions ---------- */
function rng(seed){let h=2166136261;for(const ch of String(seed))h=Math.imul(h^ch.charCodeAt(0),16777619);return ()=>{h+=0x6D2B79F5;let t=h;t=Math.imul(t^t>>>15,t|1);t^=t+Math.imul(t^t>>>7,t|61);return((t^t>>>14)>>>0)/4294967296}}
function taper(x0,y0,x1,y1,w0,w1,fan){ const k=(y0-y1), c1x=x0+(x1-x0)*(fan?.55:.18),c1y=y0-k*(fan?.3:.55),c2x=x1,c2y=y1+k*.42, L=[],R=[], n=16;
  const bz=(t,a,b,c,d)=>(1-t)**3*a+3*(1-t)**2*t*b+3*(1-t)*t*t*c+t**3*d, dz=(t,a,b,c,d)=>3*(1-t)**2*(b-a)+6*(1-t)*t*(c-b)+3*t*t*(d-c);
  for(let i=0;i<=n;i++){const t=i/n,x=bz(t,x0,c1x,c2x,x1),y=bz(t,y0,c1y,c2y,y1),dx=dz(t,x0,c1x,c2x,x1),dy=dz(t,y0,c1y,c2y,y1),l=Math.hypot(dx,dy)||1,w=(w0+(w1-w0)*t)/2,nx=-dy/l*w,ny=dx/l*w;L.push([x+nx,y+ny]);R.push([x-nx,y-ny])}
  const pts=[...L,...R.reverse()]; return {d:'M'+pts.map(q=>q[0].toFixed(1)+','+q[1].toFixed(1)).join(' L')+'Z', at:t=>({x:bz(t,x0,c1x,c2x,x1),y:bz(t,y0,c1y,c2y,y1),a:Math.atan2(dz(t,x0,c1x,c2x,x1),-dz(t,y0,c1y,c2y,y1))})} }
const LEAF='M0,0 C5,-7 14,-7 19,0 C14,7 5,7 0,0Z', GREENS=['#4f9a3a','#6bb04a','#3d7f2e','#88c060','#5aa845'];
function leaves(seed,path,n,from=.25,to=.85){ const r=rng(seed); let o='';
  for(let i=0;i<n;i++){const t=from+(to-from)*(i+r()*.6)/n, q=path.at(t), side=i%2?1:-1, ang=q.a*180/Math.PI+side*(55+r()*35), sc=.75+r()*.6;
    o+=`<path d="${LEAF}" fill="${GREENS[Math.floor(r()*GREENS.length)]}" transform="translate(${q.x.toFixed(1)},${q.y.toFixed(1)}) rotate(${ang.toFixed(0)}) scale(${sc.toFixed(2)})"/>`}
  return o }
function buildTree(){
  const has=id=>vis(id)&&!!POS[id], ids=Object.keys(PP).filter(has), sh=shown(); const lpOf=id=>{const p=PP[id];return has(p.father)?p.father:has(p.mother)?p.mother:null};
  if(!ids.length) return {W:900,H:560,svg:`<svg id="famsvg" viewBox="0 0 900 560" xmlns="http://www.w3.org/2000/svg"><defs>${AVDEFS}</defs><g id="famcam"></g></svg>`};
  const W_=Math.max(...ids.map(i=>P(i).x))+CW/2+PAD, GY=Math.max(...ids.map(i=>P(i).y))+260, H_=GY+90;
  const kidsH=id=>kids(id).filter(has), dm={}, desc=id=>dm[id]??(dm[id]=kidsH(id).reduce((t,c)=>t+1+desc(c),0));
  const wid=id=>Math.min(34,6+3.2*Math.sqrt(desc(id)+1));
  const ME=FOC(), SEL=st.sel&&has(st.sel)?st.sel:null, HOME=CH.id==='all'&&!st.me, HUE=['#a86a12','#2f7f5f','#8a4fb0','#c0395a','#1f6fa8','#9a6a1a','#3a8a3a','#b04a2a','#5a5ab0','#a0306a'];
  const near=SEL?new Set([SEL,...par(SEL),...kids(SEL),...sibs(SEL),...REL.filter(r=>r.a===SEL||r.b===SEL).map(r=>r.a===SEL?r.b:r.a)]):null;
  let G='',T='',FO='',B='',E='',M='',N=''; const FARU={};
  // ground + grass
  const gx0=-400,gx1=W_+400; let gp=`M${gx0},${GY+20}`; for(let x=gx0;x<=gx1;x+=160) gp+=` Q${x+80},${GY-6+((x/160)%2?10:-4)} ${x+160},${GY+14}`;
  G+=`<path d="${gp} L${gx1},${H_+6000} L${gx0},${H_+6000}Z" fill="url(#tgrass)"/>`;
  { const r=rng('grass'+CH.id); for(let x=gx0+40;x<gx1;x+=55+r()*60){const y=GY+12+r()*30;G+=`<path d="M${x},${y} q2,-12 5,-16 M${x+4},${y} q1,-9 -3,-14 M${x+8},${y} q3,-8 7,-11" stroke="#3f7f2e" stroke-width="2" fill="none" stroke-linecap="round"/>`;
    if(r()<.25) G+=`<g transform="translate(${x+14},${y-4})"><circle r="4" fill="${['#f6c14a','#f08ab0','#ffffff','#b48af0'][Math.floor(r()*4)]}"/><circle r="1.6" fill="#a0541e"/></g>` } }
  // trunks for roots that anchor children
  ids.forEach(id=>{ if(lpOf(id)||ATT[id]) return; if(!ids.some(c=>lpOf(c)===id||(lpOf(c)&&ATT[lpOf(c)]===id))) return; const c=P(id), w=wid(id)*1.5, x=c.x;
    T+=`<g class="br ${sh.n.has(id)?'':'fhid'}" data-k="t:${id}"><path class="bark" d="M${x-w*1.6},${GY+16} Q${x-w*.55},${GY-30} ${x-w/2},${c.y+30} L${x+w/2},${c.y+30} Q${x+w*.55},${GY-30} ${x+w*1.6},${GY+16}Z"/><path class="barkl" d="M${x-w*.15},${GY} Q${x-w*.05},${(GY+c.y)/2} ${x-w*.2},${c.y+40}"/></g>` });
  // branches parent -> child
  const grp={}, gk=c=>{const p=PP[c], fa=has(p.father)?p.father:null, mo=has(p.mother)?p.mother:null; if(!fa&&!mo) return null;
    const adj=fa&&mo&&Math.abs(POS[fa].y-POS[mo].y)<.01&&Math.abs(POS[fa].x-POS[mo].x)<1.01; return adj?fa+'+'+mo:lpOf(c)};
  ids.forEach(c=>{const k=gk(c); if(k)(grp[k]=grp[k]||[]).push(c)}); Object.values(grp).forEach(g=>g.sort((a,b)=>POS[a].x-POS[b].x));
  ids.forEach(c=>{ const p=PP[c], fa=has(p.father)?p.father:null, mo=has(p.mother)?p.mother:null; if(!fa&&!mo) return;
    const lp=lpOf(c), L=P(lp), cp=P(c), a=fa&&P(fa), b=mo&&P(mo);
    const adj=a&&b&&Math.abs(POS[fa].y-POS[mo].y)<.01&&Math.abs(POS[fa].x-POS[mo].x)<1.01;
    const g=grp[gk(c)]||[c], gi=g.indexOf(c), gn=g.length, bx=adj?(a.x+b.x)/2:L.x, by=adj?a.y-6:L.y-30;
    // many children: one stem rises from the parent and forks, so branches fan out instead of running side by side
    const fy=gn>2?by-Math.min(110,Math.max(50,(by-Math.min(...g.map(q=>P(q).y)))*.3)):by, sw=gn>2?Math.min(34,12+gn*2):0;
    if(gn>2&&gi===0){ const st=taper(bx,by,bx,fy-6,sw,sw*.8); B+=`<g class="br ${SEL&&(SEL===fa||SEL===mo)?'lit':''} ${sh.n.has(c)?'':'fhid'}" data-k="s:${gk(c)}"><path class="bark" d="${st.d}"/></g>` }
    const ax=bx+(gn>2?(gi-(gn-1)/2)*(sw*.6/gn):0), ay=fy, w0=gn>2?Math.max(5,Math.min(wid(c)*1.1,sw*.8)):wid(c)*1.15, w1=Math.max(4,wid(c)*.55);
    const pt=taper(ax,ay,cp.x,cp.y+34,w0,w1,gn>2), on=sh.n.has(c), lit=SEL&&(SEL===c||SEL===fa||SEL===mo);
    B+=`<g class="br ${lit?'lit':''} ${on?'':'fhid'}" data-k="p:${c}"><path class="bark" d="${pt.d}"/>${leaves(c,pt,3+Math.min(4,Math.round(desc(c)/3)))}</g>`;
    if(a&&b&&!adj){ const oid=lp===fa?mo:fa, o=P(oid);
      E+=`<path class="fln vine far${SEL&&(SEL===c||SEL===oid)?' lit':''} ${on&&sh.n.has(oid)?'':'fhid'}" data-k="q:${c}" d="M${o.x},${o.y-30} C${o.x},${o.y-120} ${cp.x+40},${cp.y+120} ${cp.x+14},${cp.y+40}"/>` } });
  // foliage behind people
  ids.forEach(id=>{ const c=P(id), r=rng('f'+id), leaf=!kidsH(id).length, n=leaf?4:2, on=sh.n.has(id);
    let o=''; for(let i=0;i<n;i++){const a=r()*6.28,d=leaf?30+r()*26:18+r()*14;o+=`<circle cx="${(c.x+Math.cos(a)*d).toFixed(0)}" cy="${(c.y-10+Math.sin(a)*d*.7).toFixed(0)}" r="${(leaf?50:38)+r()*18|0}" fill="url(#tfol${i%3})"/>`}
    FO+=`<g class="fol ${on?'':'fhid'}" data-k="f:${id}">${o}</g>` });
  // alt fathers
  ids.forEach(c=>{ const af=PP[c].alt_father; if(!has(af)) return; const o=P(af),cp=P(c),on=sh.n.has(c)&&sh.n.has(af);
    E+=`<path class="fln alt ${on?'':'fhid'}" data-k="a:${c}" marker-end="url(#arr2)" d="M${o.x},${o.y-40} C${o.x},${o.y-140} ${cp.x-50},${cp.y+140} ${cp.x-16},${cp.y+44}"/>`;
    M+=`<g class="fmed ${on?'':'fhid'}" data-k="am:${c}" data-alt="${c}" transform="translate(${(o.x+cp.x)/2},${(o.y+cp.y)/2})"><g class="fin"><circle r="15" fill="#fffaf0" stroke="#d27a1e" stroke-width="2.2"/><text font-size="16">⚖️</text></g></g>` });
  // unions
  REL.forEach((r,i)=>{ if(!has(r.a)||!has(r.b)) return; const a=P(r.a),b=P(r.b),on=relOn(r,sh);
    const same=Math.abs(a.y-b.y)<1, lo=Math.min(POS[r.a].x,POS[r.b].x), hi=Math.max(POS[r.a].x,POS[r.b].x);
    const between=same&&ids.some(o=>o!==r.a&&o!==r.b&&Math.abs(POS[o].y-POS[r.a].y)<.01&&POS[o].x>lo&&POS[o].x<hi);
    const dup=REL.filter((q,j)=>j<i&&((q.a===r.a&&q.b===r.b)||(q.a===r.b&&q.b===r.a))).length;
    const far=!(same&&!between&&!dup)||(hi-lo)>2.2, cur=!st.all&&st.step>=0&&CH.steps[st.step].show.includes(rkey(r)), lit=(SEL&&(r.a===SEL||r.b===SEL))||cur, fl=(far?' far':'')+(lit?' lit':'');
    const vi=VIOL.includes(r.t); if(on&&(vi||r.force)){FARU[r.b]=medOf(r);if(vi)FARU[r.a]=medOf(r)} else if(far&&on&&!FARU[r.a]){FARU[r.a]=FARU[r.b]=medOf(r)}
    let d,mx,my;
    if(!far){const dir=a.x<b.x?1:-1;d=`M${a.x+dir*44},${a.y-4} Q${(a.x+b.x)/2},${a.y-30} ${b.x-dir*44},${b.y-4}`;mx=(a.x+b.x)/2;my=a.y-17}
    else{ const cx=(a.x+b.x)/2+(same?0:(dup?70:-70)), cy=same?Math.min(a.y,b.y)-70-(hi-lo)*14-dup*36:(a.y+b.y)/2-40-dup*34;
      d=`M${a.x},${a.y-44} Q${cx},${cy} ${b.x},${b.y-44}`; mx=(a.x+2*cx+b.x)/4; my=(a.y-44+2*cy+b.y-44)/4 }
    E+=`<path class="fln ${r.t}${fl}${vi?' vi':''}${r.force?' fo':''} ${on?'':'fhid'}" data-k="r:${i}" d="${d}"/>`;
    const ill=ILL.includes(r.t), law=lawLabel(r), med=medOf(r);
    M+=`<g class="fmed${fl}${vi?' vi':''}${r.force?' fo':''} ${on?'':'fhid'}" data-k="m:${i}" data-r="${i}" transform="translate(${mx},${my})"><g class="fin"><circle r="${vi?19:15}" fill="${vi?'#ffe1e1':'#fffaf0'}" stroke="${vi?'#e01b1b':r.force?'#e07b00':ill?'#a01818':r.t==='concubine'?'#7b3fb8':'#b03030'}" stroke-width="${vi?3.4:2.2}"/><text class="${ill?'warn':''}" font-size="${vi?19:16}">${med}</text>${vi?`<text class="vilab" y="${law?46:33}">${esc(kinTx({k:'sexrel',t:r.t}))}</text>`:''}${law?`<text class="flaw" y="${vi?31:29}">⚠ ${esc(law)}</text>`:''}</g></g>`; });
  // people: portrait medallion + name scroll + relation pill
  ids.forEach(id=>{ const p=PP[id],c=P(id),ks=ME&&!HOME?kin(ME,id):[], kc=ME?kcat(ks):'n', hc=HOME&&F.chapters.find(x=>x.id===p.home);
    const n1=nm(p), n2=mode==='both'&&p.en!==p.n?p.en:'', len=[...n1].length, fs=len>13?13.5:len>9?15:16.5;
    const rN=hc?cut(`${hc.emoji||''} ${hc.title.n||hc.title.en}`,22):ME?relTxt(ks,NL):'', rE=hc?cut(hc.title.en,24):ME?relTxt(ks,'en'):'', two=mode==='both'&&rN!==rE;
    const rt=two?`${rN} · ${rE}`:(mode==='en'?rE:rN), pw=Math.min(178,Math.max(64,[...rt].length*(two||mode==='en'?6.4:8.2)+22)), bh=n2?40:28, by=46;
    N+=`<g class="fcard tn ${PNEW&&PNEW.has(id)?'newp':''} ${p.sex} kc-${kc} ${ME===id?'foc':''} ${SEL===id?'sel':''} ${near&&!near.has(id)?'dim':''} ${sh.n.has(id)?'':'fhid'}" data-id="${id}" transform="translate(${c.x},${c.y})" tabindex="0" role="button" aria-label="${esc(p.en)}"><g class="fin">
      ${ME===id?'<circle class="halo" r="54"/>':''}
      <circle class="ring" r="44"/><circle class="ring2" r="38"/>
      <use href="#av-${avk(p)}" x="-37" y="-37" width="74" height="74"/>
      <g class="sxb" transform="translate(31,28)"><circle r="10"/><text y="0.5">${p.sex==='f'?'♀':'♂'}</text></g>
      ${ME===id?'<g class="star" transform="translate(-34,-34)"><circle r="13"/><text y="1">⭐</text></g>':''}${FARU[id]&&ME!==id?`<g class="ringb" transform="translate(-33,-30)"><circle r="11"/><text y="1">${FARU[id]}</text></g>`:''}
      <path class="scroll" d="M-80,${by} H80 L72,${by+bh/2} L80,${by+bh} H-80 L-72,${by+bh/2} Z"/>
      <text class="n1" y="${by+(n2?17:19)}" font-size="${fs}">${esc(n1)}</text>${n2?`<text class="n2" y="${by+33}">${esc(n2)}</text>`:''}
      ${ME&&rt?`<g class="pill"><rect x="${-pw/2}" y="${by+bh+5}" width="${pw}" height="21" rx="10.5" fill="${hc?HUE[Math.round(hc.order*2)%HUE.length]:KCOL[kc]}"/><text y="${by+bh+19.5}">${esc(rt)}</text></g>`:''}</g></g>`; });
  return {W:W_,H:H_,svg:`<svg id="famsvg" class="tree" viewBox="0 0 ${W_} ${H_}" preserveAspectRatio="xMidYMid meet" xmlns="http://www.w3.org/2000/svg">
  <defs>${AVDEFS}<radialGradient id="abm" cx=".5" cy=".35" r=".7"><stop offset="0" stop-color="#e6f0ff"/><stop offset="1" stop-color="#8fb3ea"/></radialGradient><radialGradient id="abf" cx=".5" cy=".35" r=".7"><stop offset="0" stop-color="#ffe9f1"/><stop offset="1" stop-color="#f19ac0"/></radialGradient>
  <linearGradient id="tbark" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#5b3a1e"/><stop offset=".45" stop-color="#8a5a30"/><stop offset="1" stop-color="#4a2d16"/></linearGradient>
  <linearGradient id="tgrass" gradientUnits="userSpaceOnUse" x1="0" y1="${GY}" x2="0" y2="${GY+700}"><stop offset="0" stop-color="#8fca5e"/><stop offset=".3" stop-color="#6fae45"/><stop offset="1" stop-color="#3f7a2b"/></linearGradient>
  <radialGradient id="tfol0"><stop offset="0" stop-color="#8fd06a" stop-opacity=".55"/><stop offset="1" stop-color="#5aa845" stop-opacity="0"/></radialGradient>
  <radialGradient id="tfol1"><stop offset="0" stop-color="#6fbf55" stop-opacity=".5"/><stop offset="1" stop-color="#3d8a33" stop-opacity="0"/></radialGradient>
  <radialGradient id="tfol2"><stop offset="0" stop-color="#b5e08a" stop-opacity=".55"/><stop offset="1" stop-color="#7cc060" stop-opacity="0"/></radialGradient>
  <linearGradient id="tgold" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#ffe9a8"/><stop offset=".5" stop-color="#e4b23c"/><stop offset="1" stop-color="#a87412"/></linearGradient>
  <linearGradient id="tscroll" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fffaf0"/><stop offset="1" stop-color="#f1dfb6"/></linearGradient>
  <filter id="tsh" x="-30%" y="-30%" width="160%" height="170%"><feDropShadow dx="0" dy="4" stdDeviation="4" flood-color="#2a3a10" flood-opacity=".35"/></filter>
  <marker id="arr2" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#d27a1e"/></marker></defs>
  <g id="famcam" class="${SEL?'hassel':''}">${G}${FO}${T}${B}${E}${M}${N}</g></svg>`};
}
function buildSVG(){ if(VIEW==='tree') return buildTree();

  const has=id=>vis(id)&&!!POS[id], ids=Object.keys(PP).filter(has); const sh=shown(); const lpOf=id=>{const p=PP[id];return has(p.father)?p.father:has(p.mother)?p.mother:null};
  const W_=ids.length?Math.max(...ids.map(i=>P(i).x))+CW/2+PAD:900, H_=ids.length?Math.max(...ids.map(i=>P(i).y))+CHH/2+PAD+40:560;
  let E='',M='',N=''; const bars={};
  ids.forEach(c=>{ const p=PP[c], fa=has(p.father)?p.father:null, mo=has(p.mother)?p.mother:null; if(!fa&&!mo) return;
    const cp=P(c), a=fa?P(fa):null, b=mo?P(mo):null;
    const adj=a&&b&&Math.abs(POS[fa].y-POS[mo].y)<.01&&Math.abs(POS[fa].x-POS[mo].x)<1.01;
    const lp=lpOf(c), L=P(lp); let sxp,syp,sameRow=a&&b&&!adj&&Math.abs(POS[fa].y-POS[mo].y)<.01;
    if(adj){sxp=(a.x+b.x)/2;syp=a.y}
    else if(sameRow){ const key=fa+'+'+mo; let U=bars[key];
      if(!U){ const k=Object.values(bars).filter(u=>u.fa===fa).length; const sib=ids.filter(q=>PP[q].father===fa&&PP[q].mother===mo);
        const cx=sib.reduce((t,q)=>t+P(q).x,0)/sib.length; U=bars[key]={fa,y:a.y+CHH/2+10+k*7,x:Math.max(Math.min(a.x,b.x)+20,Math.min(Math.max(a.x,b.x)-20,cx)),on:sh.n.has(fa)&&sh.n.has(mo)};
        E+=`<path class="fln blood ${U.on?'':'fhid'}" data-k="u:${key}" style="stroke-width:1.8" d="M${a.x},${a.y+CHH/2} V${U.y} H${b.x} V${b.y+CHH/2}"/>` }
      sxp=U.x; syp=U.y }
    else{sxp=L.x;syp=L.y+CHH/2}
    const top=cp.y-CHH/2-4, my=Math.min(top-14,Math.max(syp+16,L.y+UY/2)), r=8, dir=cp.x>sxp?1:-1;
    const d=Math.abs(cp.x-sxp)<2?`M${sxp},${syp} V${top}`:`M${sxp},${syp} V${my-r} Q${sxp},${my} ${sxp+dir*r},${my} H${cp.x-dir*r} Q${cp.x},${my} ${cp.x},${my+r} V${top}`;
    E+=`<path class="fln blood ${sh.n.has(c)?'':'fhid'}" data-k="p:${c}" marker-end="url(#arr)" d="${d}"/>`;
    if(a&&b&&!adj&&!sameRow){ const oid=lp===fa?mo:fa, o=P(oid);
      E+=`<path class="fln blood2 far${st.sel&&(st.sel===c||st.sel===oid)?' lit':''} ${sh.n.has(c)&&sh.n.has(oid)?'':'fhid'}" data-k="q:${c}" d="M${o.x},${o.y+CHH/2} C${o.x},${o.y+CHH/2+80} ${cp.x+30},${top-70} ${cp.x+16},${top}"/>` }
  });
  ids.forEach(c=>{ const af=PP[c].alt_father; if(!has(af)) return; const o=P(af),cp=P(c),on=sh.n.has(c)&&sh.n.has(af);
    const d=`M${o.x},${o.y+CHH/2} C${o.x},${o.y+CHH/2+90} ${cp.x-40},${cp.y-CHH/2-90} ${cp.x-12},${cp.y-CHH/2-4}`;
    E+=`<path class="fln alt ${on?'':'fhid'}" data-k="a:${c}" marker-end="url(#arr2)" d="${d}"/>`;
    M+=`<g class="fmed ${on?'':'fhid'}" data-k="am:${c}" data-alt="${c}" transform="translate(${(o.x+cp.x)/2},${(o.y+cp.y)/2})"><g class="fin"><circle r="15" fill="#fffaf0" stroke="#d27a1e" stroke-width="2.2"/><text font-size="16">⚖️</text></g></g>`; });
  REL.forEach((r,i)=>{ if(!has(r.a)||!has(r.b)) return; const a=P(r.a),b=P(r.b),on=relOn(r,sh);
    const same=Math.abs(a.y-b.y)<1, lo=Math.min(POS[r.a].x,POS[r.b].x), hi=Math.max(POS[r.a].x,POS[r.b].x);
    const between=same&&ids.some(o=>o!==r.a&&o!==r.b&&Math.abs(POS[o].y-POS[r.a].y)<.01&&POS[o].x>lo&&POS[o].x<hi);
    const dup=REL.filter((q,j)=>j<i&&((q.a===r.a&&q.b===r.b)||(q.a===r.b&&q.b===r.a))).length;
    let d,mx,my;
    if(same&&!between&&!dup){const dir=a.x<b.x?1:-1;d=`M${a.x+dir*CW/2},${a.y} L${b.x-dir*CW/2},${b.y}`;mx=(a.x+b.x)/2;my=a.y}
    else{ const ay=same?a.y-CHH/2:a.y, by=same?b.y-CHH/2:b.y;
      const cx=(a.x+b.x)/2+(same?0:(dup?70:-70)), cy=same?Math.min(ay,by)-(46+(hi-lo)*12+dup*36):(ay+by)/2-30-dup*34;
      d=`M${a.x},${ay} Q${cx},${cy} ${b.x},${by}`; mx=(a.x+2*cx+b.x)/4; my=(ay+2*cy+by)/4 }
    const far=!(same&&!between&&!dup), cur=!st.all&&st.step>=0&&CH.steps[st.step].show.includes(rkey(r)), lit=(st.sel&&(r.a===st.sel||r.b===st.sel))||cur, fl=(far?' far':'')+(lit?' lit':'');
    const vi=VIOL.includes(r.t); E+=`<path class="fln ${r.t}${fl}${vi?' vi':''}${r.force?' fo':''} ${on?'':'fhid'}" data-k="r:${i}" d="${d}"/>`;
    const ill=ILL.includes(r.t), law=lawLabel(r), med=medOf(r);
    M+=`<g class="fmed${fl}${vi?' vi':''} ${on?'':'fhid'}" data-k="m:${i}" data-r="${i}" transform="translate(${mx},${my})"><g class="fin"><circle r="${vi?18:15}" fill="${vi?'#ffe1e1':'#fffaf0'}" stroke="${vi?'#e01b1b':r.force?'#e07b00':ill?'#a01818':r.t==='concubine'?'#7b3fb8':'#b03030'}" stroke-width="${vi?3.2:2.2}"/><text class="${ill?'warn':''}" font-size="16">${med}</text>${law?`<text class="flaw" y="29">⚠ ${esc(law)}</text>`:''}</g></g>`;
  });
  const ME=FOC(), SEL=st.sel&&vis(st.sel)?st.sel:null;
  const near=SEL&&POS[SEL]?new Set([SEL,...par(SEL),...kids(SEL),...sibs(SEL),...REL.filter(r=>r.a===SEL||r.b===SEL).map(r=>r.a===SEL?r.b:r.a)]):null;
  const HOME=CH.id==='all'&&!st.me, HUE=['#a86a12','#2f7f5f','#8a4fb0','#c0395a','#1f6fa8','#9a6a1a','#3a8a3a','#b04a2a','#5a5ab0','#a0306a'];
  ids.forEach(id=>{ const p=PP[id],c=P(id),ks=ME&&!HOME?kin(ME,id):[], kc=ME?kcat(ks):'n', hc=HOME&&F.chapters.find(x=>x.id===p.home);
    const n1=nm(p), n2=mode==='both'&&p.en!==p.n?p.en:'';
    const len=[...n1].length, lat=/^[\x00-\x7f]*$/.test(n1), fs=len>13?13.5:len>9?15.5:17.5, est=len*fs*(lat?0.56:0.74), fit=est>108?` textLength="108" lengthAdjust="spacingAndGlyphs"`:'';
    const rN=hc?cut(`${hc.emoji||''} ${hc.title.n||hc.title.en}`,24):ME?relTxt(ks,NL):'', rE=hc?cut(`${hc.emoji||''} ${hc.title.en}`,26):ME?relTxt(ks,'en'):'', two=mode==='both'&&rN!==rE;
    const ry=CHH/2-30, hw=CW/2;
    N+=`<g class="fcard ${p.sex} kc-${kc} ${ME===id?'foc':''} ${SEL===id?'sel':''} ${near&&!near.has(id)?'dim':''} ${sh.n.has(id)?'':'fhid'}" data-id="${id}" transform="translate(${c.x},${c.y})" tabindex="0" role="button" aria-label="${esc(p.en)}"><g class="fin">
      <rect class="bx" x="${-hw}" y="${-CHH/2}" width="${CW}" height="${CHH}" rx="18"/>
      <rect class="hl" x="${-hw+4}" y="${-CHH/2+4}" width="${CW-8}" height="${CHH-8}" rx="15"/>
      <g transform="translate(${-hw+34},${-CHH/2+35})"><circle class="avbg" r="27"/><use href="#av-${avk(p)}" x="-27" y="-27" width="54" height="54"/><circle class="avr" r="27"/>
        <g class="sxb" transform="translate(20,18)"><circle r="9"/><text y="0.5">${p.sex==='f'?'♀':'♂'}</text></g></g>
      <text class="n1" x="33" y="${n2?-22:-14}" font-size="${fs}"${fit}>${esc(n1)}</text>${n2?`<text class="n2" x="33" y="-3"${[...n2].length>17?' textLength="114" lengthAdjust="spacingAndGlyphs"':''}>${esc(n2)}</text>`:''}
      ${ME?`<g class="rb"><path d="M${-hw},${ry} H${hw} V${CHH/2-18} a18,18 0 0 1 -18,18 H${-hw+18} a18,18 0 0 1 -18,-18 Z" fill="${hc?HUE[Math.round(hc.order*2)%HUE.length]:KCOL[kc]}"/>${two?`<text class="r1" y="${ry+13}">${esc(rN)}</text><text class="r2" y="${ry+25}">${esc(rE)}</text>`:`<text class="r1" y="${ry+19}">${esc(mode==='en'?rE:rN)}</text>`}</g>`:''}
      ${ME===id?`<g class="star" transform="translate(${hw-6},${-CHH/2+2})"><circle r="14"/><text y="1">⭐</text></g>`:''}</g></g>`; });
  return {W:W_,H:H_,svg:`<svg id="famsvg" viewBox="0 0 ${W_} ${H_}" preserveAspectRatio="xMidYMid meet" xmlns="http://www.w3.org/2000/svg">
  <defs>${AVDEFS}<radialGradient id="abm" cx=".5" cy=".35" r=".7"><stop offset="0" stop-color="#e6f0ff"/><stop offset="1" stop-color="#8fb3ea"/></radialGradient><radialGradient id="abf" cx=".5" cy=".35" r=".7"><stop offset="0" stop-color="#ffe9f1"/><stop offset="1" stop-color="#f19ac0"/></radialGradient><linearGradient id="gm" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fbfdff"/><stop offset=".6" stop-color="#e6effd"/><stop offset="1" stop-color="#cfe0fb"/></linearGradient>
  <linearGradient id="gf" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fffbfd"/><stop offset=".6" stop-color="#fde9f1"/><stop offset="1" stop-color="#f9d2e2"/></linearGradient>
  <filter id="fsh" x="-20%" y="-20%" width="140%" height="150%"><feDropShadow dx="0" dy="3" stdDeviation="3" flood-color="#5a3a10" flood-opacity=".25"/></filter>
  <marker id="arr2" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#d27a1e"/></marker><marker id="arr" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#2c4a6e"/></marker></defs>
  <g id="famcam" class="${SEL?'hassel':''}">${E}${M}${N}</g></svg>`};
}

/* ---------- camera ---------- */
let VB=null, FULL=null, tw=null;
function setVB(v){if(!v||!(v.w>0&&v.h>0)||!isFinite(v.x+v.y+v.w+v.h)) return; VB=v;const s=$('#famsvg');if(s) s.setAttribute('viewBox',`${v.x} ${v.y} ${v.w} ${v.h}`)}
function aspect(){const w=$('#fwrap');return w&&w.clientHeight?w.clientWidth/w.clientHeight:1.6}
function fitBox(){const a=aspect();let w=FULL.W,h=FULL.H+70;if(w/h>a)h=w/a;else w=h*a;return VIEW==='tree'?{x:(FULL.W-w)/2,y:FULL.H-h+20,w,h}:{x:(FULL.W-w)/2,y:(FULL.H-h)/2+35,w,h}}
function boxFor(ids){const ps=ids.filter(i=>POS[i]&&vis(i)).map(P);if(!ps.length) return fitBox();
  const capH=40; let x0=Math.min(...ps.map(p=>p.x))-CW/2-70,x1=Math.max(...ps.map(p=>p.x))+CW/2+70,y0=Math.min(...ps.map(p=>p.y))-CHH/2-80,y1=Math.max(...ps.map(p=>p.y))+CHH/2+capH;
  let w=x1-x0,h=y1-y0;const a=aspect();const minW=Math.min(FULL.W,innerWidth<760?2.4*UX:4.2*UX);if(w<minW){x0-=(minW-w)/2;w=minW}
  if(w/h>a){const nh=w/a;y0-=(nh-h)/2;h=nh}else{const nw=h*a;x0-=(nw-w)/2;w=nw}if(innerWidth<760&&w>4.5*UX){const cx=x0+w/2,cy=y0+h/2;w=4.5*UX;h=w/a;x0=cx-w/2;y0=cy-h/2}return {x:x0,y:y0,w,h}}
function tween(to,ms=950){cancelAnimationFrame(tw);if(!VB){setVB(to);return}const from={...VB},t0=performance.now();const e=t=>t<.5?4*t*t*t:1-Math.pow(-2*t+2,3)/2;
  const f=now=>{const k=Math.min(1,(now-t0)/ms),q=e(k);setVB({x:from.x+(to.x-from.x)*q,y:from.y+(to.y-from.y)*q,w:from.w+(to.w-from.w)*q,h:from.h+(to.h-from.h)*q});if(k<1)tw=requestAnimationFrame(f)};tw=requestAnimationFrame(f)}
function zoomBy(k,cx,cy){const v=VB;cx=cx??v.x+v.w/2;cy=cy??v.y+v.h/2;const w=Math.max(280,Math.min(FULL.W*2.5,v.w*k)),h=w*(v.h/v.w);setVB({x:cx-(cx-v.x)*(w/v.w),y:cy-(cy-v.y)*(h/v.h),w,h})}
function wireCam(){
  const wrap=$('#fwrap'); if(!wrap) return; const pts=new Map(); let moved=0,last=null,pinch=null;
  const toSvg=(cx,cy)=>{const r=wrap.getBoundingClientRect();const s=Math.max(VB.w/r.width,VB.h/r.height);const ox=(r.width*s-VB.w)/2,oy=(r.height*s-VB.h)/2;return {x:VB.x-ox+(cx-r.left)*s,y:VB.y-oy+(cy-r.top)*s,s}};
  wrap.onpointerdown=e=>{if(e.target.closest('.fam-cap,.fam-zoom'))return;wrap.setPointerCapture(e.pointerId);pts.set(e.pointerId,{x:e.clientX,y:e.clientY});moved=0;last={x:e.clientX,y:e.clientY};cancelAnimationFrame(tw);
    if(pts.size===2){const [p1,p2]=[...pts.values()];pinch={d:Math.hypot(p1.x-p2.x,p1.y-p2.y)}}};
  wrap.onpointermove=e=>{if(!pts.has(e.pointerId))return;pts.set(e.pointerId,{x:e.clientX,y:e.clientY});
    if(pts.size===2&&pinch){const [p1,p2]=[...pts.values()];const d=Math.hypot(p1.x-p2.x,p1.y-p2.y);const c=toSvg((p1.x+p2.x)/2,(p1.y+p2.y)/2);zoomBy(pinch.d/Math.max(1,d),c.x,c.y);pinch.d=d;moved=99;return}
    const dx=e.clientX-last.x,dy=e.clientY-last.y;moved+=Math.abs(dx)+Math.abs(dy);if(moved>5){wrap.classList.add('drag');const s=toSvg(0,0).s;setVB({...VB,x:VB.x-dx*s,y:VB.y-dy*s})}last={x:e.clientX,y:e.clientY}};
  const up=e=>{const was=pts.has(e.pointerId);pts.delete(e.pointerId);if(pts.size<2)pinch=null;wrap.classList.remove('drag');
    if(was&&moved<=5&&e.type==='pointerup'){wrap.releasePointerCapture&&wrap.releasePointerCapture(e.pointerId);const el=document.elementFromPoint(e.clientX,e.clientY);const card=el&&el.closest('.fcard'),med=el&&el.closest('.fmed');
      if(card) panel(card.dataset.id); else if(med) med.dataset.alt?panel(med.dataset.alt):relPanel(+med.dataset.r)}};
  wrap.onpointerup=up;wrap.onpointercancel=up;
  wrap.addEventListener('wheel',e=>{e.preventDefault();const c=toSvg(e.clientX,e.clientY);zoomBy(e.deltaY>0?1.12:1/1.12,c.x,c.y)},{passive:false});
  wrap.onkeydown=e=>{const c=e.target.closest&&e.target.closest('.fcard');if(c&&(e.key==='Enter'||e.key===' ')){e.preventDefault();panel(c.dataset.id)}};
}

/* ---------- page ---------- */
function refLinks(refs){return (refs||[]).map(r=>{const u=bibleUrls(r);if(!u) return esc(r);return `<span class="rf notranslate" translate="no"><b>${esc(refName(r))}</b> <a href="${u.te}" target="_blank" rel="noopener">${NL==='te'?'సజీవ వాహిని':'Sajeeva Vahini'} ↗</a> <a href="${u.en}" target="_blank" rel="noopener">Bible Gateway ↗</a></span>`}).join(' ')}
const pdfHref=(c,l)=>F.pdfbase?F.pdfbase+`${c.id}_${l==='en'?'en':NL}.pdf`:l==='en'?(NL==='te'?'':'../')+`family/${c.id}_en.pdf`:`family/${c.id}_${NL}.pdf`;
function render(){
  const chs=[...F.chapters].sort((a,b)=>a.order-b.order);
  main.innerHTML=`<section class="fam-hero"><h1 class="${mode==='en'?'':'tef'}">👪 ${U('title')}</h1><p>${U('sub')}</p></section>
  <div class="fam-chs" id="fchs" role="tablist">${chs.map(c=>`<button class="fam-ch ${c.id===CH.id?'on':''}" data-ch="${c.id}" role="tab" aria-selected="${c.id===CH.id}"><span class="e">${c.emoji||'👪'}</span><b>${esc(txN(c.title))}</b><small>${esc(c.era||'')} · ${c.people.filter(p=>!p.id.startsWith('x_')).length} ${UN('people')}</small></button>`).join('')}</div>
  <div class="csearch" style="position:relative;margin:4px 0"><input class="search" type="search" id="fq" aria-label="${esc(UN('find'))}" placeholder="🔎 ${esc(UN('find'))}"><div class="fam-res" id="fres" hidden></div></div>
  ${CH.id!=='all'?`<a class="fam-bookbtn" href="?book=${CH.id}"><span class="e">📖</span><span><b>${esc(UN('bookRead'))}</b><small>${esc(txN((CH.book||{}).title||CH.title))}</small></span><span class="go">➜</span></a>`:''}
  <div class="fam-modes" id="fmodes" role="tablist"><button data-m="step" role="tab"><span class="i">👣</span>${UN('mStep')}</button><button data-m="anim" role="tab"><span class="i">🎬</span>${UN('mAnim')}</button><button data-m="full" role="tab"><span class="i">🌳</span>${UN('mFull')}</button></div>
  <div class="fam-bar">
    <span class="fam-view" id="fview"><button data-v="tree" class="${VIEW==='tree'?'on':''}">🌳 ${UN('vTree')}</button><button data-v="chart" class="${VIEW==='chart'?'on':''}">🗂 ${UN('vChart')}</button></span>
    <button class="ibtn ${st.voice?'on':''}" id="fvoice" aria-pressed="${st.voice}">🔊 ${UN('voice')}</button>
    <span class="seg"><button class="ibtn ${mode==='te'?'on':''}" data-l="te">${LNAME[NL]}</button><button class="ibtn ${mode==='en'?'on':''}" data-l="en">English</button><button class="ibtn ${mode==='both'?'on':''}" data-l="both">${BOTH[NL]} · Both</button></span>
    <span class="grow"></span>
    ${(F.pdfs||[]).includes(CH.id)?`<a class="ibtn" href="${pdfHref(CH,'n')}" target="_blank" rel="noopener">📄 ${UN('pdf')}</a>`:''}${(F.pdfsEn||[]).includes(CH.id)?`<a class="ibtn" href="${pdfHref(CH,'en')}" target="_blank" rel="noopener">📄 English</a>`:''}
  </div>
  <div id="fme" style="margin:6px 0;font-size:.92em">${meLine()}</div>
  <div class="fam-stage">
    <div class="fam-banner"><h2 class="${mode==='en'?'':'tef'}">${CH.emoji||''} ${esc(txN(CH.title))}</h2>${mode==='both'?`<div class="en">${esc(CH.title.en)}</div>`:''}<div class="era">${esc(CH.era||'')}</div></div>
    <div class="fam-svgwrap ${VIEW==='tree'?'tv':''}" id="fwrap" tabindex="0" aria-label="Family tree"><div id="fsvg" style="height:100%"></div>
      <div class="fam-zoom"><button id="fzi" aria-label="Zoom in">＋</button><button id="fzo" aria-label="Zoom out">－</button><button id="ffit" aria-label="${esc(UN('fit'))}" title="${esc(UN('fit'))}">⤢</button></div>
</div>
    <div class="fam-cap out" id="fcap"></div>
    <div class="fam-step" id="fstep"><button class="sbtn" id="fprev">◀ ${UN('back')}</button><button class="sbtn play" id="fplay" aria-label="${esc(UN('play'))}">▶</button><span class="cnt" id="fcnt"></span><button class="sbtn" id="fnext">${UN('next')} ▶</button></div>
    <div class="fam-prog" id="fprog">${CH.steps.map((s,i)=>`<i data-s="${i}" title="${UN('step')} ${i+1}" class="${!st.all&&i<=st.step?'on':''}"></i>`).join('')}</div>
  </div>
  <div id="finfo">${sumHTML()}</div>
  <aside class="fam-panel" id="fpanel" aria-live="polite"></aside>`;
  draw(); wire(); caption(); if(st.sel) panel(st.sel,false); if(typeof finishPage==='function') finishPage();
}
function meLine(){const f=FOC();if(f) return `<span class="tip">⭐ ${U('sumFrom')}: <b>${esc(nm(PP[f]))}</b> — ${UN('tapChange')}${st.me?` · <a href="#" id="fmeclr">${UN('clear')}</a>`:''}</span>`;return st.me?`<span class="tip">⭐ ${U('meNow')}: <b>${esc(nm(PP[st.me]))}</b> · <a href="#" id="fmeclr">${UN('clear')}</a></span>`:`<span class="muted">${U('tip')}</span>`}
function relWord(r){const t=ILL.includes(r.t)?{k:'sexrel',t:r.t}:{k:'spouse',t:r.t,sex:'f'};return kinTx(t)}
function infoHTML(){
  const li=r=>`<li><b>${esc(nm(PP[r.a]))} & ${esc(nm(PP[r.b]))}</b> — ${esc(relWord(r))}${r.note?': '+esc(tx(r.note)):''} ${r.law&&r.law.length?`<span style="color:#a01818;font-weight:800">⚠ ${esc(UN('forbid'))}: ${esc(r.law.map(refName).join(', '))}</span>`:''}<div>${refLinks([...(r.refs||[]),...(r.law||[])])}</div></li>`;
  const V=REL.filter(r=>VIOL.includes(r.t)||r.force), vli=r=>`<li><b>${medOf(r)} ${esc(nm(PP[r.a]))} → ${esc(nm(PP[r.b]))}</b> — ${esc(VIOL.includes(r.t)?relWord(r):U('lgNo'))}${r.note?': '+esc(tx(r.note)):''}${r.force?`<span class="fn">✋ ${esc(tx(r.forcenote))}</span>`:''}<div>${refLinks(r.refs)}</div></li>`;
  const A=REL.filter(r=>(ILL.includes(r.t)||r.t==='concubine')&&!VIOL.includes(r.t)), B=REL.filter(r=>!ILL.includes(r.t)&&r.t!=='concubine'&&r.law&&r.law.length);
  return `<div class="fam-box"><h3>${U('legend')}</h3><ul>
    <li><span class="lgi" style="border-color:#2c4a6e"></span>${U('lgBlood')}</li>
    <li><span class="lgi" style="border-color:#c4477a;border-top-style:dotted;border-top-width:2px"></span>${U('lgMom')}</li>
    <li><span class="lgi" style="border-color:#b03030;border-top-style:dashed"></span>💍 ${U('lgWife')}</li>
    <li><span class="lgi" style="border-color:#7b3fb8;border-top-style:dotted"></span>🔗 ${U('lgConc')}</li>
    <li><span class="lgi" style="border-color:#7b3fb8;border-top-style:dotted"></span>⚠️ ${U('lgIll')}</li>
    <li><span class="lgi" style="border-color:#e01b1b;border-top-width:5px"></span>🚨 ${U('lgRape')}</li>
    <li><span class="lgi" style="border-color:#e01b1b;border-top-style:dashed;border-top-width:4px"></span>🛑 ${U('lgAtt')}</li>
    <li><span class="lgi" style="border-color:#e07b00;border-top-width:3px"></span>✋ ${U('lgNo')}</li>
    <li><span style="color:#a01818;font-weight:800">⚠ ${UN('forbid')}</span> — ${U('lgLaw')}</li></ul></div>
  ${V.length?`<div class="fam-box vio"><h3>🚨 ${U('vioT')}</h3><ul>${V.map(vli).join('')}</ul></div>`:''}
  <div class="fam-box red"><h3>⚠️ ${U('unions')}</h3><b>${U('unA')}</b><ul>${A.map(li).join('')||`<li>${U('none')}</li>`}</ul><b>${U('unB')}</b><ul>${B.map(li).join('')||`<li>${U('none')}</li>`}</ul></div>
  ${(CH.contra||[]).length?`<div class="fam-box" style="grid-column:1/-1"><h3>${U('contra')}</h3><ul>${CH.contra.map(c=>`<li>${esc(tx(c))}<div>${refLinks(c.refs)}</div></li>`).join('')}</ul></div>`:''}`;
}

function sumHTML(){
  if(CH.id==='all'&&!st.me){ const chs=F.chapters.filter(c=>c.id!=='all').sort((a,b)=>a.order-b.order);
    return `<section class="fam-sum"><h2>📚 ${U('allT')}</h2><p>${esc(tx(CH.intro))}</p><div class="sgrid">${chs.map(c=>`<div class="si" style="border-left-color:#b48a45"><div class="sav" style="display:grid;place-items:center;font-size:28px;border-color:#b48a45;background:#fff6df">${c.emoji||'👪'}</div><div><div class="nm"><a href="#" data-ch3="${c.id}">${esc(txN(c.title))}</a>${mode!=='en'?` <small>· ${esc(c.title.en)}</small>`:''}</div><div class="how">${esc(c.era||'')} · ${c.people.filter(p=>!p.id.startsWith('x_')).length} ${UN('people')}</div><div class="fl">${esc(tx(c.intro))}</div></div></div>`).join('')}</div></section>` }
  const me=FOC(), ids=Object.keys(PP).filter(vis); if(!me) return infoHTML();
  const G={b:[],s:[],o:[]}; ids.forEach(id=>{ if(id===me) return; const ks=kin(me,id), c=kcat(ks); (c==='b'?G.b:(c==='s'||c==='i'||c==='x')?G.s:G.o).push([id,ks]) });
  const Q=k=>POS[k]||{x:999,y:999}, ord=(a,b)=>Q(a[0]).y-Q(b[0]).y||Q(a[0]).x-Q(b[0]).x; Object.values(G).forEach(g=>g.sort(ord));
  const lnk=id=>`<a href="#" data-go="${id}">${esc(nm(PP[id]))}</a>`;
  const item=(id,ks)=>{ const p=PP[id], c=id===me?'me':kcat(ks), fam=[];
    const rel=id===me?UN('focusW'):ks.length?ks.map(t=>kinTx(t).replace(/ \(.*?\)/g,'')).join(' + '):UN('noRel');
    const pi=id!==me&&ks.length&&!['par','child','spouse','sib'].includes(ks[0].k)?pathIds(me,id):null;
    if(vis(p.father)) fam.push(`<b>${UN('father')}:</b> ${lnk(p.father)}`); if(vis(p.mother)) fam.push(`<b>${UN('mother')}:</b> ${lnk(p.mother)}`);
    const sp=REL.filter(r=>r.a===id||r.b===id); if(sp.length) fam.push(`<b>${UN('spouses')}:</b> `+sp.map(r=>{const o=r.a===id?r.b:r.a;return lnk(o)+' <small>('+esc(kinTx(MAR.includes(r.t)?{k:'spouse',t:r.t,sex:sx(o)}:{k:'sexrel',t:r.t}).replace(/ \(.*?\)/g,''))+(r.law&&r.law.length?' ⚠':'')+')</small>'}).join(', '));
    const ch=kids(id).filter(vis); if(ch.length) fam.push(`<b>${UN('children')}:</b> `+ch.map(lnk).join(', '));
    return `<div class="si ${p.sex} ${id===me?'me':''}">${avSvg(p)}<div style="min-width:0">
      <div class="nm"><a href="#" data-go="${id}">${esc(nm(p))}</a>${mode!=='en'&&p.en!==p.n?` <small>· ${esc(p.en)}</small>`:''}<span class="sxg" title="${esc(UN(p.sex==='f'?'female':'male'))}">${p.sex==='f'?'♀':'♂'}</span></div>
      <span class="rel" style="background:${KCOL[c]};${c==='me'?'color:#2a1a00':''}">${id===me?'⭐ ':''}${esc(rel)}</span>
      ${pi&&pi.length>2?`<div class="how">🧭 ${UN('how')}: ${pi.map(q=>esc(nm(PP[q]))).join(' → ')}</div>`:''}
      ${p.note&&(p.note.n||p.note.en)?`<div class="how">${esc(tx(p.note))}</div>`:''}
      ${fam.length?`<div class="fl">${fam.join(' · ')}</div>`:''}
      <div class="rf">📖 ${refLinks((p.refs||[]).slice(0,3))}</div></div></div>` };
  const grp=(icon,key,list,open)=>list.length?`<details class="sg" ${open?'open':''}><summary>${icon} ${U(key)} <small>(${list.length})</small></summary><div class="sgrid">${list.map(([id,ks])=>item(id,ks)).join('')}</div></details>`:'';
  const chip=(c,t)=>`<span><i style="background:${KCOL[c]}"></i>${esc(t)}</span>`;
  return `<section class="fam-sum"><h2>🧾 ${U('sumT')}</h2>
    <div class="fam-chips">${chip('b',UN('gBlood'))}${chip('s',UN('lgWife'))}${chip('i',UN('gMarr'))}${chip('x',UN('lgIll'))}<span><i style="background:#2f63b8"></i>♂ ${esc(UN('male'))}</span><span><i style="background:#c23a73"></i>♀ ${esc(UN('female'))}</span></div>
    <div class="sgrid">${item(me,[])}</div>
    ${grp('🩸','gBlood',G.b,true)}${grp('💍','gMarr',G.s,true)}
    <details class="sg"><summary>⚠️ ${U('unions')}</summary><div class="fam-info">${infoHTML()}</div></details>
    ${grp('🌿','gOther',G.o,false)}</section>`;
}
function wireSum(){ $$('#finfo [data-ch3]').forEach(a=>a.onclick=e=>{e.preventDefault();openCh(a.dataset.ch3);scrollTo({top:0,behavior:'smooth'})}); $$('#finfo [data-go]').forEach(a=>a.onclick=e=>{e.preventDefault();$('#fwrap').scrollIntoView({behavior:'smooth',block:'center'});panel(a.dataset.go)}) }
function syncUI(){ const m=st.playing?'anim':st.all?'full':'step'; $$('#fmodes button').forEach(b=>{b.classList.toggle('on',b.dataset.m===m);b.setAttribute('aria-selected',b.dataset.m===m)});
  const c=$('#fcnt'); if(c) c.textContent=st.all?`${CH.steps.length} ${UN('steps')}`:`${st.step+1} / ${CH.steps.length}`;
  const pb=$('#fplay'); if(pb) pb.textContent=st.playing?'⏸':'▶' }
function fitNames(){ $$('#famsvg .fcard:not(.fhid) .n1, #famsvg .fcard:not(.fhid) .n2').forEach(t=>{try{if(t.getComputedTextLength()>108){t.setAttribute('textLength',108);t.setAttribute('lengthAdjust','spacingAndGlyphs')}}catch(e){}}) }
function rebuild(){ layout(); const b=buildSVG(); $('#fsvg').innerHTML=b.svg; FULL={W:b.W,H:b.H}; fitNames(); }
function startBox(){const f=fitBox(),w=$('#fwrap');if(!w||w.clientWidth/f.w>0.8) return f;
  const ids=Object.keys(PP).filter(i=>vis(i)&&POS[i]), score=i=>kids(i).filter(vis).length*2+spouses(i).length+(POS[i].y<1?1:0); if(!ids.length) return f;
  const main=(POS[FOC()]&&FOC())||ids.reduce((m,i)=>score(i)>score(m)?i:m,ids[0]), c=P(main), a=aspect();
  const W=Math.min(f.w,Math.max(2.2*UX,w.clientWidth/(innerWidth<760?0.8:0.92))), H=W/a; return {x:c.x-W/2,y:c.y-H*0.32,w:W,h:H}}
function draw(){ const keep=VB&&CAMV===CH.id?VB:null; rebuild(); CAMV=CH.id;
  const wr=$('#fwrap'); if(wr&&!PRINT){ if(VIEW==='tree'&&st.all){const want=wr.clientWidth*(FULL.H+60)/FULL.W;wr.style.height=Math.round(Math.max(innerWidth<760?380:460,Math.min(want,innerHeight*(innerWidth<760?.66:.8))))+'px'} else wr.style.height='' }
  setVB(keep||startBox()); }
function animateIn(keys,stagger=0){
  const svg=$('#famsvg'); if(!svg) return;
  keys.forEach((k,i)=>{ const el=svg.querySelector(`[data-k="${k}"],[data-id="${k}"]`); if(!el) return; const delay=stagger*i;
    if(el.classList.contains('fcard')){el.firstElementChild.style.animationDelay=delay+'ms';el.classList.add('pop','glow');if(!stagger) sparkle(k,delay)}
    else if(el.classList.contains('fmed')){el.firstElementChild.style.animationDelay=(delay+500)+'ms';el.classList.add('spin')}
    else if(el.classList.contains('br')||el.classList.contains('fol')){ el.style.animationDelay=delay+'ms'; el.classList.add('grow'); setTimeout(()=>el.classList.remove('grow'),1400+delay) }
    else { const L=Math.ceil(el.getTotalLength?el.getTotalLength():600); el.style.setProperty('--L',L); el.style.strokeDasharray=L; el.style.animationDelay=delay+'ms'; el.classList.add('draw');
      setTimeout(()=>{el.style.strokeDasharray='';el.classList.remove('draw')},1300+delay) } });
}
function sparkle(id,delay){ if(matchMedia('(prefers-reduced-motion: reduce)').matches||!POS[id]) return; const c=P(id),NS='http://www.w3.org/2000/svg',g=document.createElementNS(NS,'g');g.setAttribute('class','fspark');g.setAttribute('transform',`translate(${c.x},${c.y})`);
  const cols=['#f2b01e','#e8506f','#4a8fe0','#52b36b','#b06be0'];
  for(let i=0;i<16;i++){const a=i/16*Math.PI*2,r=80+Math.random()*50;const ci=document.createElementNS(NS,'circle');ci.setAttribute('r',3+Math.random()*3.5);ci.setAttribute('fill',cols[i%5]);ci.style.setProperty('--dx',Math.cos(a)*r+'px');ci.style.setProperty('--dy',Math.sin(a)*r+'px');ci.style.animationDelay=(delay+250)+'ms';g.appendChild(ci)}
  const cam=$('#famcam'); if(cam){cam.appendChild(g); setTimeout(()=>g.remove(),1800+delay)} }
function caption(){const c=$('#fcap'); if(!c) return;
  if(st.all||st.step<0){c.className='fam-cap'+' out';c.innerHTML=`<div class="av">📜</div><div class="t"><div class="n">${CH.steps.length} ${UN('steps')} · ${Object.keys(PP).filter(vis).length} ${UN('people')}</div>${esc(tx(CH.intro))}<div style="margin-top:4px;font-weight:700">${U('pressPlay')}</div></div><button class="x" aria-label="${esc(UN('close'))}">✕</button>`}
  else{const s=CH.steps[st.step];c.className='fam-cap new'+' out'+(speaking?' talk':'');c.innerHTML=`<div class="av">${['👴','📜','🧒','👵'][st.step%4]}</div><div class="t"><div class="n">${UN('step')} ${st.step+1} / ${CH.steps.length}</div>${mode==='both'?`<div class="tef">${esc(s.cap.n)}</div><div style="font-size:.9em;color:#5a4a30">${esc(s.cap.en)}</div>`:esc(txN(s.cap))}${((CH.book||{}).steps||[])[st.step]?`<details class="fstory"><summary>📖 ${esc(UN('bookBtn'))}</summary>${esc(tx(CH.book.steps[st.step].story))}</details>`:''}<div class="rf">${refLinks(s.refs)}</div></div><button class="x" aria-label="${esc(UN('close'))}">✕</button>`}
  c.querySelector('.x').onclick=()=>c.classList.add('hide');
  $$('#fprog i').forEach((e,i)=>e.classList.toggle('on',!st.all&&i<=st.step)); syncUI();
}
function go(i){
  i=Math.max(0,Math.min(CH.steps.length-1,i)); const wasAll=st.all, before=shown(); st.all=false; st.step=i; const after=shown();
  const prevN=wasAll?new Set():before.n, cards=[], lines=[], meds=[];
  after.n.forEach(id=>{if(!prevN.has(id)){cards.push(id);lines.push('p:'+id,'q:'+id,'a:'+id,'t:'+id,'f:'+id);meds.push('am:'+id)}});
  REL.forEach((r,k)=>{ if(relOn(r,after)&&(wasAll||!relOn(r,before))){lines.push('r:'+k,'u:'+r.a+'+'+r.b);meds.push('m:'+k)} });
  const oldP={}; Object.keys(POS).forEach(k=>{oldP[k]=P(k)}); const v=VB; rebuild();
  const keep=Object.keys(oldP).filter(k=>POS[k]&&prevN.has(k)); const F0=FOC(), anc=keep.includes(F0)?F0:keep[0];
  let ax=0,ay=0; if(anc){const np=P(anc);ax=np.x-oldP[anc].x;ay=np.y-oldP[anc].y} setVB(v?{...v,x:v.x+ax,y:v.y+ay}:fitBox());
  const svg=$('#famsvg'), moved=[];
  keep.forEach(k=>{const np=P(k),dx=oldP[k].x+ax-np.x,dy=oldP[k].y+ay-np.y; if(Math.abs(dx)+Math.abs(dy)<1) return; const g=svg.querySelector(`.fcard[data-id="${k}"] .fin`); if(!g) return; g.style.transition='none'; g.style.transform=`translate(${dx}px,${dy}px)`; moved.push(g)});
  if(moved.length){ void svg.getBBox(); requestAnimationFrame(()=>moved.forEach(g=>{g.style.transition='transform .9s cubic-bezier(.3,1.15,.4,1)';g.style.transform=''}));
    const fresh=new Set([...lines,...meds]); svg.querySelectorAll('.fln,.fmed').forEach(e=>{if(!fresh.has(e.dataset.k)) e.classList.add('lfade')}) }
  animateIn(lines); animateIn(cards,110); animateIn(meds);
  caption(); const fresh=CH.steps[i].show.flatMap(k=>k.includes('+')?k.split('+'):[k]);
  const f2=fresh.filter(id=>vis(id)&&after.n.has(id));
  const foc=(CH.steps[i].focus||[]).filter(vis); if(foc.length) tween(boxFor(foc));
  else if(f2.length){ const near=f2.flatMap(par).filter(q=>vis(q)&&after.n.has(q)&&f2.some(c=>Math.abs(POS[q].x-POS[c].x)<3.5));
    tween(boxFor([...f2,...near]));
    f2.filter(id=>!cards.includes(id)).forEach(id=>{const g=$('#famsvg').querySelector(`.fcard[data-id="${id}"]`);if(g){g.classList.remove('glow');void g.getBBox();g.classList.add('glow')}}) }
  speak(CH.steps[i].cap);
}
let speaking=false;
function speak(cap){ if(!st.voice||!('speechSynthesis' in window)) return; speechSynthesis.cancel();
  const useEn=mode==='en', lang=useEn?'en-IN':RLS[NL].sp, vs=speechSynthesis.getVoices();
  let v=vs.find(v=>(v.lang||'').replace('_','-').toLowerCase().startsWith(lang.slice(0,2))), text=useEn?cap.en:cap.n;
  if(!v&&!useEn){v=vs.find(v=>/^en/i.test(v.lang));text=cap.en;if(!speak.warned){toast(UN('novoice'));speak.warned=1}}
  const u=new SpeechSynthesisUtterance(text); if(v){u.voice=v;u.lang=v.lang}else u.lang=lang; u.rate=.92;
  u.onstart=()=>{speaking=true;const c=$('#fcap');c&&c.classList.add('talk')};
  u.onend=u.onerror=()=>{speaking=false;const c=$('#fcap');c&&c.classList.remove('talk');if(st.playing){clearTimeout(st.timer);st.timer=setTimeout(tick,900)}};
  speechSynthesis.speak(u) }
function setPlayBtn(t){syncUI()}
function play(){ st.playing=!st.playing;
  if(st.playing){ if(st.all||st.step>=CH.steps.length-1){st.step=-1;st.all=false;rebuild();tween(fitBox(),500)} st.timer=setTimeout(tick,400) }
  else {clearTimeout(st.timer); if('speechSynthesis' in window) speechSynthesis.cancel()}
  setPlayBtn(st.playing?'⏸ '+UN('pause'):'▶ '+UN('play')) }
function tick(){ if(!st.playing) return;
  if(st.step>=CH.steps.length-1){st.playing=false;setPlayBtn('🔁 '+UN('replay'));setTimeout(()=>tween(fitBox(),1500),1800);return}
  go(st.step+1);
  if(!(st.voice&&'speechSynthesis' in window)){const len=[...(txN(CH.steps[st.step].cap)||'')].length; st.timer=setTimeout(tick,Math.max(4500,Math.min(9500,len*75)))} }
function panel(id,move=true){ if(!PP[id]) return; st.sel=id; {const v=VB;rebuild();if(v)setVB(v)} const p=PP[id], el=$('#fpanel'); const L=[];
  const line=(tag,col,other,refs,note)=>L.push(`<li><span class="tag" style="background:${col}">${esc(tag)}</span>${other?`<a href="#" data-go="${other}"><b>${esc(nm(PP[other]))}</b></a> `:''}${note?esc(note):''}${refs&&refs.length?`<div class="rf">${refLinks(refs)}</div>`:''}</li>`);
  if(vis(p.father)) line(UN('father'),'#2c4a6e',p.father); if(vis(p.alt_father)) line('⚖️ '+UN('father')+' ?','#d27a1e',p.alt_father); if(vis(p.mother)) line(UN('mother'),'#2c4a6e',p.mother);
  REL.filter(r=>r.a===id||r.b===id).forEach(r=>{const o=r.a===id?r.b:r.a;const t=MAR.includes(r.t)?{k:'spouse',t:r.t,sex:sx(o)}:{k:'sexrel',t:r.t};
    line((VIOL.includes(r.t)?medOf(r)+' ':r.force?'✋ ':'')+kinTx(t),VIOL.includes(r.t)?'#e01b1b':ILL.includes(r.t)?'#a01818':r.t==='concubine'?'#7b3fb8':'#b03030',o,[...(r.refs||[]),...(r.law||[])],(r.law&&r.law.length?'⚠ '+lawLabel(r)+'. ':'')+(r.note?tx(r.note):'')+(r.force?' ✋ '+tx(r.forcenote):''))});
  kids(id).filter(vis).forEach(c=>line(UN(sx(c)==='m'?'son':'daughter'),'#3b8a5a',c,PP[c].refs&&PP[c].refs.slice(0,1)));
  sibs(id).filter(vis).forEach(s=>line(kinTx({k:'sib',sex:sx(s),old:older(s,id),half:half(s,id)}).replace(/ \(.*?\)/g,''),half(s,id)?'#a0522d':'#5f7f9f',s));
  const F0=FOC(), kk=F0&&F0!==id?kin(F0,id):[];
  const other=F.chapters.filter(c=>c.id!==CH.id&&c.people.some(q=>q.id===id));
  el.innerHTML=`<button class="x" id="fpx" aria-label="${esc(UN('close'))}">✕</button>
   <div class="hd"><div class="big ${p.sex}">${icon(p)}</div><div><h3 class="${mode==='en'?'':'tef'}">${esc(nm(p))}</h3>${mode!=='en'&&p.en!==p.n?`<div style="color:#6b5a3e">${esc(p.en)}</div>`:''}${p.aka?`<div style="font-size:.85em">${UN('aka')}: ${esc(tx(p.aka))}</div>`:''}</div></div>
   ${p.note&&(p.note.n||p.note.en)?`<p>${esc(tx(p.note))}</p>`:''}
   ${kk.length?`<div class="kinbig">${esc(UN('isTo').replace('{me}',nm(PP[F0])))} ${kk.map(k=>esc(kinTx(k))).join(' + ')}</div>`:''}
   <button class="btn" id="fasme">⭐ ${st.me===id?UN('unme'):UN('asme')}</button>
   <ul>${L.join('')}</ul>
   ${(p.moments||[]).length?`<h4 style="margin:10px 0 4px">${UN('moments')}</h4>${p.moments.map(m=>`<div class="mom">${esc(tx(m))}<div class="rf">${refLinks(m.refs)}</div></div>`).join('')}`:''}
   <div class="rf" style="margin-top:8px">📖 ${refLinks(p.refs)}</div>
   ${other.length?`<p style="margin-top:10px">${UN('alsoIn')}: ${other.map(c=>`<a href="#" data-ch2="${c.id}" data-p2="${id}">${c.emoji||''} ${esc(txN(c.title))}</a>`).join(' · ')}</p>`:''}`;
  el.classList.add('open'); $$('.fcard').forEach(g=>g.classList.toggle('sel',g.dataset.id===id));
  $('#fpx').onclick=()=>{el.classList.remove('open');st.sel=null;const v=VB;rebuild();setVB(v)};
  $('#fasme').onclick=()=>{st.me=st.me===id?null:id;$('#fme').innerHTML=meLine();wireMe();$('#finfo').innerHTML=sumHTML();wireSum();panel(id,false)};
  el.querySelectorAll('[data-go]').forEach(a=>a.onclick=e=>{e.preventDefault();panel(a.dataset.go)});
  el.querySelectorAll('[data-ch2]').forEach(a=>a.onclick=e=>{e.preventDefault();openCh(a.dataset.ch2,a.dataset.p2)});
  if(move&&POS[id]&&$('#famsvg').querySelector(`.fcard[data-id="${id}"]:not(.fhid)`)) tween(boxFor([id,...par(id),...kids(id)].filter(vis)),750);
}
function relPanel(i){const r=REL[i];panel(ILL.includes(r.t)?r.b:r.a)}
function wireMe(){const mc=$('#fmeclr'); if(mc) mc.onclick=e=>{e.preventDefault();st.me=null;const v=VB;rebuild();setVB(v);$('#fme').innerHTML=meLine();wireMe();$('#finfo').innerHTML=sumHTML();wireSum()}}
function stopPlay(){st.playing=false;clearTimeout(st.timer);if('speechSynthesis' in window) speechSynthesis.cancel();setPlayBtn('▶ '+UN('play'))}
function cascade(){const ord=Object.keys(PP).filter(i=>vis(i)&&POS[i]).sort((a,b)=>POS[a].y-POS[b].y||POS[a].x-POS[b].x);if(VIEW==='tree') animateIn(ord.flatMap(i=>['t:'+i,'p:'+i]),Math.max(10,Math.min(40,1200/ord.length)));animateIn(Object.keys(PP).filter(i=>vis(i)&&POS[i]).sort((a,b)=>POS[a].y-POS[b].y||POS[a].x-POS[b].x),Math.max(12,Math.min(45,1400/Object.keys(PP).length)))}
function wire(){ wireCam(); wireMe();
  $('#fplay').onclick=play;
  $('#fprev').onclick=()=>{stopPlay();go(st.all?0:st.step-1)};
  $('#fnext').onclick=()=>{stopPlay();go(st.all?0:st.step+1)};
  const showAll=()=>{stopPlay();st.all=true;st.step=-1;rebuild();caption();tween(fitBox());cascade()};
  $$('#fmodes button').forEach(b=>b.onclick=()=>{const m=b.dataset.m;
    if(m==='full') showAll(); else if(m==='step'){stopPlay();go(st.all?0:Math.max(0,st.step))} else {stopPlay();st.all=true;play()} syncUI()});
  wireSum(); syncUI();
  $$('#fview button').forEach(b=>b.onclick=()=>{VIEW=b.dataset.v;store.set('famview',VIEW);VB=null;render();cascade()});
  $('#fvoice').onclick=()=>{st.voice=!st.voice;store.set('famvoice',st.voice);$('#fvoice').classList.toggle('on',st.voice);$('#fvoice').setAttribute('aria-pressed',st.voice);if(!st.voice&&'speechSynthesis' in window)speechSynthesis.cancel();else if(!st.all&&st.step>=0)speak(CH.steps[st.step].cap)};
  $('#fzi').onclick=()=>zoomBy(1/1.25); $('#fzo').onclick=()=>zoomBy(1.25); $('#ffit').onclick=()=>tween(fitBox(),600);
  $$('#fprog i').forEach(e=>e.onclick=()=>{stopPlay();go(+e.dataset.s)});
  $$('[data-l]').forEach(b=>b.onclick=()=>{mode=b.dataset.l;store.set('blang',mode);const v=VB;render();if(v)setVB(v)});
  $$('[data-ch]').forEach(b=>b.onclick=()=>openCh(b.dataset.ch));
  const q=$('#fq'),res=$('#fres'); q.oninput=()=>{const s=q.value.trim().toLowerCase(); if(!s){res.hidden=true;return}
    const hits=[];F.chapters.filter(c=>c.id!=='all').forEach(c=>c.people.forEach(p=>{if(!p.id.startsWith('x_')&&[p.n,p.en,p.aka&&p.aka.n,p.aka&&p.aka.en].some(v=>v&&v.toLowerCase().includes(s)))hits.push([c,p])}));
    res.innerHTML=hits.slice(0,30).map(([c,p])=>`<a href="#" data-c="${c.id}" data-p="${p.id}">${esc(p.n)} · ${esc(p.en)} <small>— ${c.emoji||''} ${esc(txN(c.title))}</small></a>`).join('')||`<div style="padding:8px">${UN('nomatch')}</div>`; res.hidden=false;
    res.querySelectorAll('a').forEach(a=>a.onclick=e=>{e.preventDefault();res.hidden=true;q.value='';openCh(a.dataset.c,a.dataset.p)})};
  if(typeof micify==='function') micify(q);
  const on=$('#fchs .on'); if(on) on.scrollIntoView({inline:'center',block:'nearest'});
}
function openCh(id,pid){ stopPlay();
  if(!CH||id!==CH.id){setCh(id);VB=null;render();history.replaceState(null,'','#c='+id);cascade()}
  if(pid&&PP[pid]){if(!st.all){st.all=true;st.step=-1;rebuild();caption()}setTimeout(()=>panel(pid),250)} }
function setCh(id){CH=F.chapters.find(c=>c.id===id)||[...F.chapters].filter(c=>c.id!=='all').sort((a,b)=>a.order-b.order)[0];PP={};kidsOf={};CH.people.forEach(p=>PP[p.id]=p);REL=CH.rels||[];
  CH.people.forEach(p=>[p.father,p.mother].forEach(x=>{if(x)(kidsOf[x]=kidsOf[x]||[]).push(p.id)}));
  if(!CH._focus){const s0=((CH.steps[0]||{}).show||[]).filter(k=>!k.includes('+')&&vis(k));const sc=k=>kids(k).filter(vis).length*2+REL.filter(r=>r.a===k||r.b===k).length+(s0.includes(k)?1:0), all=Object.keys(PP).filter(vis);CH._focus=CH.focus&&vis(CH.focus)?CH.focus:CH.id==='all'&&vis('adam')?'adam':all.reduce((m,k)=>sc(k)>sc(m)?k:m,all[0])}
  st.step=-1;st.all=true;st.sel=null;
  if(st.me&&!PP[st.me]) st.me=null; layout()}

/* ---------- print / catalog ---------- */
function renderPrint(){
  document.body.classList.add('fprint'); setCh(PRINT);
  if(['book','flip'].includes(QS.get('part'))){ renderBookPrint(); return; }
  const ids=Object.keys(PP).filter(vis).sort((a,b)=>POS[a].y-POS[b].y||POS[a].x-POS[b].x);
  const who=ids.map(id=>{const p=PP[id],rel=[];
    if(vis(p.father)) rel.push(UN('father')+': '+nm(PP[p.father])); if(vis(p.mother)) rel.push(UN('mother')+': '+nm(PP[p.mother]));
    REL.filter(r=>r.a===id||r.b===id).forEach(r=>{const o=r.a===id?r.b:r.a;rel.push(kinTx(MAR.includes(r.t)?{k:'spouse',t:r.t,sex:sx(o)}:{k:'sexrel',t:r.t})+': '+nm(PP[o])+(r.law&&r.law.length?' ⚠ '+r.law.map(refName).join(', '):''))});
    const ks=kids(id).filter(vis); if(ks.length) rel.push(UN('children')+': '+ks.map(c=>nm(PP[c])).join(', '));
    return `<div class="c"><b>${icon(p)} ${esc(nm(p))}</b>${mode==='both'&&p.en!==p.n?` <span class="r">(${esc(p.en)})</span>`:''}${p.note?`<div>${esc(tx(p.note))}</div>`:''}<div class="r">${esc(rel.join(' · '))}</div><div class="r notranslate">📖 ${esc((p.refs||[]).map(refName).join('; '))}</div></div>`}).join('');
  main.innerHTML=`<div class="fpage poster"><div class="fam-stage"><div class="fam-banner"><h2>${CH.emoji||''} ${esc(txN(CH.title))}</h2>${mode==='both'?`<div class="en">${esc(CH.title.en)}</div>`:''}<div class="era">${esc(CH.era||'')}</div></div>
    <p style="text-align:center;margin:2px 0 6px">${esc(tx(CH.intro))}</p><div class="fam-svgwrap ${VIEW==='tree'?'tv':''}" id="fwrap"><div id="fsvg"></div></div></div>
    <p style="text-align:center;font-size:9pt;color:#7b6a4c;margin:4px">Biblical Mirage · biblicalmirage.github.io/BMirage/${NL==='te'?'':NL+'/'}family.html#c=${CH.id}</p></div>
  <div class="fpage"><div class="fam-info">${infoHTML()}</div></div>
  <div class="fpage"><h2>📜 ${U('story')}</h2><ol class="fsteps">${CH.steps.map(s=>`<li>${esc(tx(s.cap))} <span class="notranslate" style="color:#6b5a3e;font-size:9pt">— ${esc((s.refs||[]).map(refName).join('; '))}</span></li>`).join('')}</ol></div>
  <div><h2>👪 ${U('who')}</h2><div class="fwho">${who}</div></div>`;
  const b=buildSVG(); $('#fsvg').innerHTML=b.svg.replace('preserveAspectRatio="xMidYMid meet"','preserveAspectRatio="xMidYMin meet"');
  const s=$('#famsvg'); s.setAttribute('viewBox',`0 0 ${b.W} ${b.H}`); s.style.width='100%'; s.style.height='auto';
  document.title=txN(CH.title)+' — Biblical Mirage';
  const part=QS.get('part')||'all';
  if(part==='poster') $$('#main>div').forEach(e=>{if(!e.classList.contains('poster')) e.remove()});
  if(part==='cat') $$('.fpage.poster').forEach(e=>e.remove());
  const wmm=Math.max(420,Math.round(b.W*0.17)), hmm=Math.max(220,Math.round(wmm*(b.H+250)/b.W));   // poster page sized to the tree (vector: zoom in the PDF)
  const pg=document.createElement('style');pg.textContent=part==='poster'?`@page{size:${wmm}mm ${hmm}mm;margin:8mm}html{font-size:${Math.max(16,Math.round(16*wmm/420))}px}`:'@page{size:A4 portrait;margin:10mm}';document.head.appendChild(pg);
  window.FAM_READY=true;
}

/* ---------- storybook (screen: ?book=<id>, print: ?print=<id>&part=book) ---------- */
function bookPages(){
  VIEW='tree'; const B=CH.book||{}, N=CH.steps.length, two=mode==='both', LL=mode==='en'?'en':NL, out=[];
  const T=o=>!o?'':two&&o.n&&o.en&&o.n!==o.en?`<div class="bn">${esc(o.n)}</div><div class="be">${esc(o.en)}</div>`:`<div class="bn">${esc(txN(o))}</div>`;
  const RF=r=>PRINT?`<span class="notranslate">${esc((r||[]).map(refName).join('; '))}</span>`:refLinks(r);
  let UQ=0; const uq=sv=>{const k=UQ++; if(!k||PRINT) return sv; return sv.replace(/\bid="([^"]+)"/g,`id="$1_${k}"`).replace(/url\(#([\w-]+)\)/g,`url(#$1_${k})`).replace(/href="#([\w-]+)"/g,`href="#$1_${k}"`)};
  const ill=(b,vb,cls='')=>`<div class="fam-svgwrap tv bkill ${cls}">${uq(b.svg).replace(/<svg id="famsvg(?:_\d+)?"([^>]*?)viewBox="[^"]*"/,(m,a)=>`<svg${a.includes('class="')?a.replace('class="','class="bksvg '):' class="bksvg"'+a}viewBox="${vb||`0 0 ${b.W} ${b.H}`}"`)}</div>`;
  const AS=PRINT?1.3:1.5;
  const boxOf=ids=>{const ps=ids.filter(i=>POS[i]&&vis(i)).map(P);if(!ps.length) return null;
    let x0=Math.min(...ps.map(q=>q.x))-CW/2-60,x1=Math.max(...ps.map(q=>q.x))+CW/2+60,y0=Math.min(...ps.map(q=>q.y))-120,y1=Math.max(...ps.map(q=>q.y))+130,w=x1-x0,h=y1-y0;
    const mw=3.3*UX; if(w<mw){x0-=(mw-w)/2;w=mw} if(w/h>AS){const nh=w/AS;y0-=(nh-h)/2;h=nh}else{const nw=h*AS;x0-=(nw-w)/2;w=nw} return `${x0|0} ${y0|0} ${w|0} ${h|0}`};
  const hd=(i,lbl)=>`<div class="bkhd"><span class="pg">${lbl}</span><span class="tt">${CH.emoji||''} ${esc(txN(B.title||CH.title))}</span>${i>=0?`<span class="dots">${CH.steps.map((_,k)=>`<i class="${k<=i?'on':''}"></i>`).join('')}</span>`:''}</div>`;
  st.all=true; st.step=-1; PNEW=null; layout(); const full=buildSVG(), foc=FOC();
  out.push(`<section class="bkpage cover">${PRINT?'':''}<div class="bkbrand">📚 Biblical Mirage · ${esc(UN('coverSub'))}</div><div class="bkemoji">${CH.emoji||'👪'}</div>
    <h1 class="bktitle">${T(B.title||CH.title)}</h1><div class="bksub">${esc(txN(CH.title))} · ${esc(CH.era||'')} · ${CH.people.filter(p=>vis(p.id)).length} ${esc(UN('people'))}</div>
    ${ill(full,null,'grow1')}<div class="bktext intro">${T(B.intro||CH.intro)}</div></section>`);
  CH.steps.forEach((s,i)=>{ st.all=false; st.step=i; const nw=[...new Set(s.show.flatMap(k=>k.split('+')))].filter(vis); PNEW=new Set(nw); layout();
    const ctx=new Set(nw); s.show.filter(k=>!k.includes('+')&&vis(k)).forEach(id=>{const p=PP[id];[p.father,p.mother].forEach(q=>{if(vis(q)&&POS[q]) ctx.add(q)});REL.forEach(r=>{if(r.a===id&&POS[r.b]) ctx.add(r.b);if(r.b===id&&POS[r.a]) ctx.add(r.a)})});
    const b=buildSVG(), bs=(B.steps||[])[i]||{};
    const who=s.show.filter(k=>!k.includes('+')&&vis(k)).slice(0,6).map(id=>{const p=PP[id],rl=foc&&foc!==id?relTxt(kin(foc,id),LL):'';
      return `<div class="bkwho ${p.sex}"><span class="av">${icon(p)}</span><span><b>${esc(nm(p))}</b>${two&&p.en&&p.en!==p.n?` <i>${esc(p.en)}</i>`:''} <span class="sx">${p.sex==='f'?'♀':'♂'}</span>${rl?`<small>${esc(nm(PP[foc]))}: ${esc(rl)}</small>`:''}</span></div>`}).join('');
    out.push(`<section class="bkpage">${hd(i,`${esc(UN('page'))} ${i+1}<small>/${N}</small>`)}${ill(b,boxOf([...ctx]))}
      <div class="bktext">${bs.story?T(bs.story):T(s.cap)}</div>
      ${(()=>{const vr=REL.filter(r=>(VIOL.includes(r.t)||r.force)&&s.show.includes(rkey(r)));return vr.length?`<div class="bkvio"><b class="h">🚨 ${esc(UN('vioPage'))}</b>${vr.map(r=>`<div>${medOf(r)} <b>${esc(nm(PP[r.a]))} → ${esc(nm(PP[r.b]))}</b>: ${esc(VIOL.includes(r.t)?relWord(r):UN('lgNo'))}${r.force?` — <span class="fn">${esc(txN(r.forcenote))}</span>`:''}</div>`).join('')}</div>`:''})()}
      ${bs.know?`<div class="bkknow"><b>💡 ${esc(UN('know'))}</b>${T(bs.know)}</div>`:''}
      ${who?`<div class="bkwhos"><div class="lb">👪 ${esc(UN('meet'))}</div>${who}</div>`:''}
      <div class="bkref">📖 ${esc(UN('readBib'))}: ${RF(s.refs)}</div></section>`) });
  st.all=true; st.step=-1; PNEW=null; layout();
  out.push(`<section class="bkpage">${hd(-1,'🌳')}<h2 class="bkh2">${esc(UN('wholeFam'))}</h2>${ill(full,null,'big')}
    <div class="bkleg"><span><i style="background:#3a78c4"></i>♂ ${esc(UN('male'))}</span><span><i style="background:#d6517d"></i>♀ ${esc(UN('female'))}</span><span>💍 ${esc(UN('gMarr'))}</span><span>⚠️ ${esc(UN('gOther'))}</span><span style="color:#c40f0f">🚨 ${esc(UN('lgRape'))}</span><span style="color:#c40f0f">🛑 ${esc(UN('lgAtt'))}</span><span style="color:#a05a00">✋ ${esc(UN('lgNo'))}</span></div></section>`);
  const chs=F.chapters.filter(c=>c.id!=='all').sort((a,b)=>a.order-b.order), nx=chs[chs.findIndex(c=>c.id===CH.id)+1];
  const q=B.quiz||[];
  out.push(`<section class="bkpage end">${hd(-1,'🏁')}<h2 class="bkh2">${esc(UN('theEnd'))}</h2><div class="bktext">${T(B.end||CH.intro)}</div>
    ${nx?`<a class="bknext" ${PRINT?'':`href="?book=${nx.id}"`}><span class="e">${nx.emoji||'👪'}</span><span><small>${esc(UN('nextFam'))} ➜</small><b>${esc(txN((nx.book||{}).title||nx.title))}</b></span></a>`:''}
    ${q.length?`<h2 class="bkh2">❓ ${esc(UN('quiz'))}</h2><ol class="bkquiz">${q.map(x=>`<li>${T(x.q)}${PRINT?'':`<details><summary>${esc(UN('showAns'))}</summary>${T(x.a)}</details>`}</li>`).join('')}</ol>
      ${PRINT?`<div class="bkans"><b>${esc(UN('answers'))}:</b> ${q.map((x,k)=>`${k+1}. ${esc(txN(x.a))}`).join(' · ')}</div>`:''}`:''}
    <div class="bkfoot">Biblical Mirage · biblicalmirage.github.io/BMirage/${NL==='te'?'':NL+'/'}family.html#c=${CH.id}</div></section>`);
  return out;
}
function fitBookNames(){ $$('.bksvg .fcard .n1, .bksvg .fcard .n2').forEach(t=>{try{const w=t.getComputedTextLength();if(w>112){const fs=parseFloat(getComputedStyle(t).fontSize)||14;t.style.fontSize=(Math.floor(fs*112/w*2)/2)+'px'}}catch(e){}}) }
function renderBook(){
  setCh(QS.get('book')); document.body.classList.add('fbook');
  const draw=()=>{ const pages=bookPages();
    main.innerHTML=`<div class="bkbar"><a class="ibtn" href="family.html#c=${CH.id}">🌳 ${esc(UN('toTree'))}</a>
      <span class="seg"><button class="ibtn ${mode==='te'?'on':''}" data-l="te">${LNAME[NL]}</button><button class="ibtn ${mode==='en'?'on':''}" data-l="en">English</button><button class="ibtn ${mode==='both'?'on':''}" data-l="both">${BOTH[NL]} · Both</button></span>
      <button class="ibtn" id="bkvoice">🔊 ${esc(UN('voice'))}</button><span class="grow"></span>${(F.pdfs||[]).includes(CH.id)?`<a class="ibtn" href="${pdfHref(CH,'n')}" target="_blank" rel="noopener">📄 PDF</a>`:''}${(F.pdfsEn||[]).includes(CH.id)?`<a class="ibtn" href="${pdfHref(CH,'en')}" target="_blank" rel="noopener">📄 English PDF</a>`:''}</div>
      <div class="bkbook">${pages.join('')}</div>`;
    fitBookNames();
    $$('.bkbar [data-l]').forEach(b=>b.onclick=()=>{mode=b.dataset.l;store.set('blang',mode);draw()});
    const io='IntersectionObserver' in window?new IntersectionObserver(es=>es.forEach(e=>{if(e.isIntersecting){e.target.classList.add('in');io.unobserve(e.target)}}),{threshold:.18}):null;
    $$('.bkpage').forEach(p=>io?io.observe(p):p.classList.add('in'));
    $('#bkvoice').onclick=()=>{ if(!('speechSynthesis' in window)) return; const pg=[...$$('.bkpage')].find(p=>{const r=p.getBoundingClientRect();return r.bottom>innerHeight*.35})||$('.bkpage');
      const t=[...pg.querySelectorAll('.bktext .bn,.bktext .be')].filter(e=>mode!=='both'||e.classList.contains('bn')).map(e=>e.textContent).join(' ');
      st.voice=true; speak({n:t,en:t}) };
    document.title=txN((CH.book||{}).title||CH.title)+' — '+UN('bookBtn')+' — Biblical Mirage'; if(typeof finishPage==='function') finishPage(); };
  draw();
}
function renderBookPrint(){
  document.body.classList.add('fbook','fbprint'); const pages=bookPages(); main.innerHTML=pages.join(''); $$('.bkpage').forEach(p=>p.classList.add('in')); fitBookNames();
  // every page must fit its A4 sheet (Edge's printer fails on overflowing pages): shrink the picture, then the text
  $$('.bkpage').forEach(pg=>{ const ill=pg.querySelector('.bkill'); let k=1;
    if(ill&&pg.scrollHeight>pg.clientHeight+1) ill.style.minHeight='38mm';
    while(pg.scrollHeight>pg.clientHeight+1&&k>.62){k-=.04;pg.style.fontSize=(k*100)+'%';pg.querySelectorAll('.bktext,.bkknow,.bkvio,.bkwho,.bkref').forEach(e=>e.style.zoom=k)} });
  const mx=+QS.get('max')||0; if(mx) $$('.bkpage').forEach((p,i)=>{if(i>=mx)p.remove()});
  const pk=QS.get('pages'); if(pk){const k=pk.split(',').map(Number);$$('.bkpage').forEach((p,i)=>{if(!k.includes(i))p.remove()})}
  const pg=document.createElement('style');pg.textContent='@page{size:A4 portrait;margin:0}'+(QS.get('xcss')||'');document.head.appendChild(pg);
  document.title=txN((CH.book||{}).title||CH.title)+' — Biblical Mirage'; window.FAM_READY=true;
}

/* ---------- start ---------- */
if(PRINT){ renderPrint(); return; }
if(QS.get('book')){ renderBook(); return; }
const h=new URLSearchParams(location.hash.slice(1)); setCh(h.get('c')||'');
if(h.get('me')&&PP[h.get('me')]) st.me=h.get('me');
render(); cascade();
if(h.get('p')&&PP[h.get('p')]) setTimeout(()=>panel(h.get('p')),400);
let rt; addEventListener('resize',()=>{clearTimeout(rt);rt=setTimeout(()=>{if(FULL&&$('#famsvg')) setVB(fitBox())},250)});
if('speechSynthesis' in window) speechSynthesis.getVoices();
window.FAMDBG=()=>F.chapters.map(c=>{setCh(c.id);return [c.id,FB.length,FB.slice(0,6).join(',')]}).filter(r=>r[1]); window.FAMKIN=(a,b,L)=>kin(a,b).map(t=>kword(t,L||NL)); window.FAMSET=setCh;
})();
