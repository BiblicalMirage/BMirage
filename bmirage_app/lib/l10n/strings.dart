/// Interface text. Each regional language has its own words; English is always available.
/// Never reuse the Telugu word "Boothulu" in other languages (user rule).
class S {
  static const langs = ['te', 'kn', 'hi', 'ta'];
  static const native = {'te': 'తెలుగు', 'kn': 'ಕನ್ನಡ', 'hi': 'हिन्दी', 'ta': 'தமிழ்'};
  static const englishName = {'te': 'Telugu', 'kn': 'Kannada', 'hi': 'Hindi', 'ta': 'Tamil'};
  static const speech = {'te': 'te-IN', 'kn': 'kn-IN', 'hi': 'hi-IN', 'ta': 'ta-IN'};

  static const _en = {
    'home': 'Home', 'gospels': 'Hidden Gospels', 'contra': 'Bible Contradictions', 'pamphlets': 'Pamphlets',
    'boothulu': 'Explicit Passages', 'families': 'Bible Families', 'search': 'Search', 'settings': 'Settings',
    'qotd': 'Question of the day', 'another': 'Another', 'readVerses': 'Read the verses', 'question': 'The question',
    'explanation': 'Why it matters', 'verses': 'verses', 'questions': 'questions', 'all': 'All', 'language': 'Language',
    'theme': 'Appearance', 'system': 'Like my phone', 'light': 'Day', 'dark': 'Night', 'textSize': 'Text size',
    'reading': 'Reading language', 'both': 'Both', 'start': 'Start reading', 'chooseLang': 'Choose your language',
    'tagline': 'What nobody told you about the Bible', 'checkBible': 'Check every verse in your own Bible',
    'share': 'Share', 'pdf': 'Download PDF', 'sections': 'sections', 'topics': 'topics', 'texts': 'texts',
    'passages': 'passages', 'people': 'people', 'story': 'Story', 'noResults': 'Nothing found — try another word',
    'about': 'About', 'parallels': 'Bible parallels', 'explore': 'Explore', 'searchHint': 'Search names, verses, topics…',
    'continue': 'Continue', 'chapters': 'families', 'sideA': 'One passage says', 'sideB': 'Another says',
    'offline': 'Everything works offline', 'version': 'Version', 'openSource': 'Free and open source',
  };

  static const _r = {
    'te': {
      'home': 'ముఖపత్రం', 'gospels': 'రహస్య సువార్తలు', 'contra': 'బైబిల్ వైరుధ్యాలు', 'pamphlets': 'కరపత్రాలు',
      'boothulu': 'బైబిల్ బూతులు', 'families': 'బైబిల్ కుటుంబాలు', 'search': 'వెతకండి', 'settings': 'అమరికలు',
      'qotd': 'ఈ రోజు ప్రశ్న', 'another': 'మరో ప్రశ్న', 'readVerses': 'వచనాలు చదవండి', 'question': 'ప్రశ్న',
      'explanation': 'ఎందుకు ముఖ్యం', 'verses': 'వచనాలు', 'questions': 'ప్రశ్నలు', 'all': 'అన్నీ', 'language': 'భాష',
      'theme': 'రూపం', 'system': 'ఫోన్ లాగే', 'light': 'పగలు', 'dark': 'రాత్రి', 'textSize': 'అక్షర పరిమాణం',
      'reading': 'చదివే భాష', 'both': 'రెండూ', 'start': 'చదవడం ప్రారంభించండి', 'chooseLang': 'మీ భాషను ఎంచుకోండి',
      'tagline': 'బైబిల్ గురించి మీకు ఎవరూ చెప్పని విషయాలు', 'checkBible': 'ప్రతి వచనాన్ని మీ బైబిల్‌లో మీరే సరిచూసుకోండి',
      'share': 'పంచుకోండి', 'pdf': 'PDF డౌన్‌లోడ్', 'sections': 'భాగాలు', 'topics': 'అంశాలు', 'texts': 'గ్రంథాలు',
      'passages': 'భాగాలు', 'people': 'వ్యక్తులు', 'story': 'కథ', 'noResults': 'ఏమీ దొరకలేదు — వేరే పదం ప్రయత్నించండి',
      'about': 'గురించి', 'parallels': 'బైబిల్ సమాంతర వచనాలు', 'explore': 'అన్వేషించండి', 'searchHint': 'పేర్లు, వచనాలు, అంశాలు వెతకండి…',
      'continue': 'కొనసాగించండి', 'chapters': 'కుటుంబాలు', 'sideA': 'ఒక వచనం ఇలా చెబుతుంది', 'sideB': 'మరో వచనం ఇలా',
      'offline': 'ఇంటర్నెట్ లేకుండానే అన్నీ పనిచేస్తాయి', 'version': 'వెర్షన్', 'openSource': 'ఉచితం, ఓపెన్ సోర్స్',
    },
    'kn': {
      'home': 'ಮುಖಪುಟ', 'gospels': 'ರಹಸ್ಯ ಸುವಾರ್ತೆಗಳು', 'contra': 'ಬೈಬಲ್ ವಿರೋಧಾಭಾಸಗಳು', 'pamphlets': 'ಕರಪತ್ರಗಳು',
      'boothulu': 'ಬೈಬಲ್ ಅಶ್ಲೀಲತೆಗಳು', 'families': 'ಬೈಬಲ್ ಕುಟುಂಬಗಳು', 'search': 'ಹುಡುಕಿ', 'settings': 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು',
      'qotd': 'ಇಂದಿನ ಪ್ರಶ್ನೆ', 'another': 'ಇನ್ನೊಂದು ಪ್ರಶ್ನೆ', 'readVerses': 'ವಚನಗಳನ್ನು ಓದಿ', 'question': 'ಪ್ರಶ್ನೆ',
      'explanation': 'ಇದು ಏಕೆ ಮುಖ್ಯ', 'verses': 'ವಚನಗಳು', 'questions': 'ಪ್ರಶ್ನೆಗಳು', 'all': 'ಎಲ್ಲಾ', 'language': 'ಭಾಷೆ',
      'theme': 'ನೋಟ', 'system': 'ಫೋನ್‌ನಂತೆ', 'light': 'ಹಗಲು', 'dark': 'ರಾತ್ರಿ', 'textSize': 'ಅಕ್ಷರ ಗಾತ್ರ',
      'reading': 'ಓದುವ ಭಾಷೆ', 'both': 'ಎರಡೂ', 'start': 'ಓದಲು ಪ್ರಾರಂಭಿಸಿ', 'chooseLang': 'ನಿಮ್ಮ ಭಾಷೆಯನ್ನು ಆರಿಸಿ',
      'tagline': 'ಬೈಬಲ್ ಬಗ್ಗೆ ನಿಮಗೆ ಯಾರೂ ಹೇಳದ ವಿಷಯಗಳು', 'checkBible': 'ಪ್ರತಿ ವಚನವನ್ನು ನಿಮ್ಮ ಬೈಬಲ್‌ನಲ್ಲಿ ನೀವೇ ಪರಿಶೀಲಿಸಿ',
      'share': 'ಹಂಚಿಕೊಳ್ಳಿ', 'pdf': 'PDF ಡೌನ್‌ಲೋಡ್', 'sections': 'ಭಾಗಗಳು', 'topics': 'ವಿಷಯಗಳು', 'texts': 'ಗ್ರಂಥಗಳು',
      'passages': 'ಭಾಗಗಳು', 'people': 'ವ್ಯಕ್ತಿಗಳು', 'story': 'ಕಥೆ', 'noResults': 'ಏನೂ ಸಿಗಲಿಲ್ಲ — ಬೇರೆ ಪದ ಪ್ರಯತ್ನಿಸಿ',
      'about': 'ಬಗ್ಗೆ', 'parallels': 'ಬೈಬಲ್ ಸಮಾನಾಂತರ ವಚನಗಳು', 'explore': 'ಅನ್ವೇಷಿಸಿ', 'searchHint': 'ಹೆಸರು, ವಚನ, ವಿಷಯ ಹುಡುಕಿ…',
      'continue': 'ಮುಂದುವರಿಸಿ', 'chapters': 'ಕುಟುಂಬಗಳು', 'sideA': 'ಒಂದು ವಚನ ಹೀಗೆ ಹೇಳುತ್ತದೆ', 'sideB': 'ಇನ್ನೊಂದು ಹೀಗೆ',
      'offline': 'ಇಂಟರ್ನೆಟ್ ಇಲ್ಲದೆಯೂ ಎಲ್ಲವೂ ಕೆಲಸ ಮಾಡುತ್ತದೆ', 'version': 'ಆವೃತ್ತಿ', 'openSource': 'ಉಚಿತ, ಓಪನ್ ಸೋರ್ಸ್',
    },
    'hi': {
      'home': 'होम', 'gospels': 'गुप्त सुसमाचार', 'contra': 'बाइबिल के विरोधाभास', 'pamphlets': 'पर्चे',
      'boothulu': 'बाइबिल की अश्लीलताएँ', 'families': 'बाइबिल के परिवार', 'search': 'खोजें', 'settings': 'सेटिंग्स',
      'qotd': 'आज का प्रश्न', 'another': 'दूसरा प्रश्न', 'readVerses': 'आयतें पढ़ें', 'question': 'प्रश्न',
      'explanation': 'यह क्यों मायने रखता है', 'verses': 'आयतें', 'questions': 'प्रश्न', 'all': 'सभी', 'language': 'भाषा',
      'theme': 'रूप', 'system': 'फ़ोन जैसा', 'light': 'दिन', 'dark': 'रात', 'textSize': 'अक्षर का आकार',
      'reading': 'पढ़ने की भाषा', 'both': 'दोनों', 'start': 'पढ़ना शुरू करें', 'chooseLang': 'अपनी भाषा चुनें',
      'tagline': 'बाइबिल के बारे में वो बातें जो आपको किसी ने नहीं बताईं', 'checkBible': 'हर आयत अपनी बाइबिल में स्वयं जाँचें',
      'share': 'साझा करें', 'pdf': 'PDF डाउनलोड', 'sections': 'भाग', 'topics': 'विषय', 'texts': 'ग्रंथ',
      'passages': 'भाग', 'people': 'व्यक्ति', 'story': 'कहानी', 'noResults': 'कुछ नहीं मिला — कोई और शब्द आज़माएँ',
      'about': 'परिचय', 'parallels': 'बाइबिल की समानांतर आयतें', 'explore': 'खोज करें', 'searchHint': 'नाम, आयत, विषय खोजें…',
      'continue': 'जारी रखें', 'chapters': 'परिवार', 'sideA': 'एक आयत कहती है', 'sideB': 'दूसरी कहती है',
      'offline': 'बिना इंटरनेट के सब कुछ चलता है', 'version': 'संस्करण', 'openSource': 'मुफ़्त और ओपन सोर्स',
    },
    'ta': {
      'home': 'முகப்பு', 'gospels': 'மறைவான சுவிசேஷங்கள்', 'contra': 'பைபிள் முரண்பாடுகள்', 'pamphlets': 'துண்டுப்பிரசுரங்கள்',
      'boothulu': 'பைபிள் ஆபாசங்கள்', 'families': 'பைபிள் குடும்பங்கள்', 'search': 'தேடுங்கள்', 'settings': 'அமைப்புகள்',
      'qotd': 'இன்றைய கேள்வி', 'another': 'வேறு கேள்வி', 'readVerses': 'வசனங்களைப் படியுங்கள்', 'question': 'கேள்வி',
      'explanation': 'இது ஏன் முக்கியம்', 'verses': 'வசனங்கள்', 'questions': 'கேள்விகள்', 'all': 'அனைத்தும்', 'language': 'மொழி',
      'theme': 'தோற்றம்', 'system': 'போனைப் போல', 'light': 'பகல்', 'dark': 'இரவு', 'textSize': 'எழுத்து அளவு',
      'reading': 'படிக்கும் மொழி', 'both': 'இரண்டும்', 'start': 'படிக்கத் தொடங்குங்கள்', 'chooseLang': 'உங்கள் மொழியைத் தேர்ந்தெடுங்கள்',
      'tagline': 'பைபிளைப் பற்றி உங்களுக்கு யாரும் சொல்லாத விஷயங்கள்', 'checkBible': 'ஒவ்வொரு வசனத்தையும் உங்கள் பைபிளில் நீங்களே சரிபாருங்கள்',
      'share': 'பகிருங்கள்', 'pdf': 'PDF பதிவிறக்கம்', 'sections': 'பகுதிகள்', 'topics': 'தலைப்புகள்', 'texts': 'நூல்கள்',
      'passages': 'பகுதிகள்', 'people': 'நபர்கள்', 'story': 'கதை', 'noResults': 'எதுவும் கிடைக்கவில்லை — வேறு சொல்லை முயலுங்கள்',
      'about': 'பற்றி', 'parallels': 'பைபிள் இணை வசனங்கள்', 'explore': 'ஆராயுங்கள்', 'searchHint': 'பெயர், வசனம், தலைப்பு தேடுங்கள்…',
      'continue': 'தொடருங்கள்', 'chapters': 'குடும்பங்கள்', 'sideA': 'ஒரு வசனம் சொல்வது', 'sideB': 'இன்னொன்று சொல்வது',
      'offline': 'இணையம் இல்லாமலும் அனைத்தும் இயங்கும்', 'version': 'பதிப்பு', 'openSource': 'இலவசம், திறந்த மூலம்',
    },
  };

  /// Interface word in the regional language.
  /// Short words for the bottom tab bar (one line at 130% text on a 340pt phone; see test).
  static const nav = {
    'te': ['హోమ్', 'వైరుధ్యం', 'సువార్తలు', 'వెతకండి', 'అమరిక'],
    'kn': ['ಹೋಮ್', 'ವಿರೋಧ', 'ಸುವಾರ್ತೆ', 'ಹುಡುಕಿ', 'ಆಯ್ಕೆ'],
    'hi': ['होम', 'विरोध', 'सुसमाचार', 'खोजें', 'सेटिंग्स'],
    'ta': ['முகப்பு', 'முரண்', 'சுவடி', 'தேடல்', 'அமை'],
  };

  static String r(String lang, String key) => _r[lang]?[key] ?? _en[key] ?? key;

  /// Interface word in English.
  static String en(String key) => _en[key] ?? key;

  static Iterable<String> get keys => _en.keys;
  static Map<String, String>? table(String lang) => _r[lang];
}
