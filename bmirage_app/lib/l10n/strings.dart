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
    'share': 'Share', 'copy': 'Copy', 'copied': 'Copied', 'videos': 'Animated videos', 'videosSub': 'Each topic as an animated story: the verses side by side, then the question.', 'watch': 'Watch', 'nextTopic': 'Next topic', 'scenes': 'scenes', 'saveVideo': 'Save as 1080p video', 'thisQuestion': 'This question', 'wholeTopic': 'Whole topic', 'makingVoice': 'Recording the voice…', 'drawingVideo': 'Drawing the video…', 'savingVideo': 'Saving the video…', 'videoSaved': 'Saved to Movies › BiblicalMirage', 'videoAndroid': 'Saving videos works in the Android app.', 'cancel': 'Cancel', 'close': 'Close', 'minutes': 'min', 'videoFailed': 'Could not make the video. Please try again.', 'pdf': 'Download PDF', 'sections': 'sections', 'topics': 'topics', 'texts': 'texts',
    'passages': 'passages', 'people': 'people', 'story': 'Story', 'noResults': 'Nothing found — try another word',
    'about': 'About', 'parallels': 'Bible parallels', 'explore': 'Explore', 'searchHint': 'Search names, verses, topics…',
    'continue': 'Continue', 'chapters': 'families', 'sideA': 'One passage says', 'sideB': 'Another says',
    'offline': 'Everything works offline', 'version': 'Version', 'openSource': 'Free and open source',
    'familyTree': 'Family tree', 'relations': 'Marriages & relations', 'context': 'Context', 'oldBible': 'Old Bible', 'modernBible': 'Modern Bible', 'whatChanged': 'What changed', 'themes': 'Themes', 'history': 'History', 'jesusInBook': 'Jesus in this book', 'saved': 'Saved', 'quiz': 'Quiz', 'date': 'Date', 'textLang': 'Language', 'manuscript': 'Manuscript', 'found': 'Found', 'website': 'Website', 'alsoEnglish': 'Show English too', 'alsoEnglishSub': 'Each text with its English beside it', 'gospelPdfNote': 'The full text in your language is in the PDF above; the reading view below is in English.', 'updateTitle': 'A new version is ready', 'updateBody': 'Version {v} of Biblical Mirage is available. Download it and tap Install; your saved items and settings stay.', 'updateNow': 'Update now', 'later': 'Later', 'checkUpdate': 'Check for updates', 'upToDate': 'You have the latest version', 'updateFail': 'Could not check now. Try again with internet.', 'downloading': 'Downloading the update…', 'pdfSaving': 'Downloading the PDF to Downloads › BiblicalMirage. Watch the notification.', 'youtube': 'YouTube channel', 'youtubeSub': 'Videos from Biblical Mirage', 'allPdfs': 'All PDFs', 'allPdfsSub': 'Every book, question topic, explicit section and storybook as a PDF, saved to your phone.', 'storybooks': 'Storybooks', 'more': 'More', 'playStory': 'Play the story', 'exploreTree': 'Explore the tree', 'tapMe': 'Tap anyone to see the whole family through their eyes', 'wholeFamily': 'Whole family', 'lineOf': "{n}'s line", 'kinBlood': 'Blood', 'kinSpouse': 'Marriage', 'kinInlaw': 'In-laws', 'kinIllicit': 'Illicit', 'clear': 'Clear', 'lifeStory': 'Life story', 'makeMe': 'See from here',
    'simpleContra': 'Direct Contradictions', 'simpleContraSub': 'Two verses, side by side. Both cannot be true.', 'bothCant': 'Both cannot be true',
    'failedProph': 'Failed Prophecies', 'failedPropSub': 'What the prophets said, and what really happened.', 'prophecies': 'prophecies',
    'propOT': 'Old Testament prophecies that did not come true', 'propNTclaim': 'New Testament: prophecies said to be fulfilled in Jesus',
    'propNTfail': 'New Testament: predictions that never came true', 'claim': 'The claim', 'inContext': 'Read in context',
    'research': 'Research', 'watchShow': 'Watch the investigation', 'showTitle': 'Was Jesus foretold?',
    'showSub': 'The virgin-birth prophecy and 10 more, tested', 'replay': 'Watch again', 'checked': 'checked', 'fulfilledClaim': 'fulfilled as claimed', 'lawVsLife': 'Law vs life', 'verseVsVerse': 'Verse vs verse', 'ruleSays': 'The Bible commands', 'butDid': 'But in the Bible', 'lawBroken': 'The Bible breaks its own command.',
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
      'share': 'పంచుకోండి', 'copy': 'కాపీ', 'copied': 'కాపీ అయింది', 'videos': 'యానిమేషన్ వీడియోలు', 'videosSub': 'ప్రతి అంశం ఒక యానిమేషన్ కథగా: వచనాలు పక్కపక్కనే, తర్వాత ప్రశ్న.', 'watch': 'చూడండి', 'nextTopic': 'తర్వాతి అంశం', 'scenes': 'దృశ్యాలు', 'saveVideo': '1080p వీడియోగా సేవ్ చేయండి', 'thisQuestion': 'ఈ ప్రశ్న', 'wholeTopic': 'మొత్తం అంశం', 'makingVoice': 'గొంతు రికార్డ్ అవుతోంది…', 'drawingVideo': 'వీడియో తయారవుతోంది…', 'savingVideo': 'వీడియో సేవ్ అవుతోంది…', 'videoSaved': 'Movies › BiblicalMirage లో సేవ్ అయింది', 'videoAndroid': 'వీడియో సేవ్ Android యాప్‌లో పనిచేస్తుంది.', 'cancel': 'రద్దు', 'close': 'మూసివేయి', 'minutes': 'నిమి', 'videoFailed': 'వీడియో తయారు కాలేదు. మళ్ళీ ప్రయత్నించండి.', 'pdf': 'PDF డౌన్‌లోడ్', 'sections': 'భాగాలు', 'topics': 'అంశాలు', 'texts': 'గ్రంథాలు',
      'passages': 'భాగాలు', 'people': 'వ్యక్తులు', 'story': 'కథ', 'noResults': 'ఏమీ దొరకలేదు — వేరే పదం ప్రయత్నించండి',
      'about': 'గురించి', 'parallels': 'బైబిల్ సమాంతర వచనాలు', 'explore': 'అన్వేషించండి', 'searchHint': 'పేర్లు, వచనాలు, అంశాలు వెతకండి…',
      'continue': 'కొనసాగించండి', 'chapters': 'కుటుంబాలు', 'sideA': 'ఒక వచనం ఇలా చెబుతుంది', 'sideB': 'మరో వచనం ఇలా',
      'offline': 'ఇంటర్నెట్ లేకుండానే అన్నీ పనిచేస్తాయి', 'version': 'వెర్షన్', 'openSource': 'ఉచితం, ఓపెన్ సోర్స్',
      'familyTree': 'కుటుంబ వృక్షం', 'relations': 'వివాహాలు, సంబంధాలు', 'context': 'నేపథ్యం', 'oldBible': 'పాత బైబిల్', 'modernBible': 'కొత్త అనువాదం', 'whatChanged': 'ఏమి మారింది', 'themes': 'ముఖ్య అంశాలు', 'history': 'చరిత్ర', 'jesusInBook': 'ఈ గ్రంథంలో యేసు', 'saved': 'దాచినవి', 'quiz': 'ప్రశ్నోత్తరాలు', 'date': 'కాలం', 'textLang': 'భాష', 'manuscript': 'ప్రతి', 'found': 'దొరికింది', 'website': 'వెబ్‌సైట్', 'alsoEnglish': 'ఇంగ్లీష్ కూడా చూపించు', 'alsoEnglishSub': 'ప్రతి విషయం కింద ఇంగ్లీష్ కూడా', 'gospelPdfNote': 'ఈ గ్రంథం పూర్తి తెలుగు అనువాదం పైన ఉన్న PDF లో ఉంది; కింద చదివే భాగం ఇంగ్లీష్‌లో ఉంది.', 'updateTitle': 'కొత్త వెర్షన్ సిద్ధంగా ఉంది', 'updateBody': 'Biblical Mirage వెర్షన్ {v} వచ్చింది. డౌన్‌లోడ్ చేసి Install నొక్కండి; మీరు దాచినవి, అమరికలు అలాగే ఉంటాయి.', 'updateNow': 'ఇప్పుడే అప్‌డేట్ చేయండి', 'later': 'తర్వాత', 'checkUpdate': 'అప్‌డేట్ ఉందేమో చూడండి', 'upToDate': 'మీ దగ్గర తాజా వెర్షన్ ఉంది', 'updateFail': 'ఇప్పుడు చూడలేకపోయాం. ఇంటర్నెట్‌తో మళ్ళీ ప్రయత్నించండి.', 'downloading': 'అప్‌డేట్ డౌన్‌లోడ్ అవుతోంది…', 'pdfSaving': 'PDF డౌన్‌లోడ్ అవుతోంది: Downloads › BiblicalMirage లో దొరుకుతుంది. నోటిఫికేషన్ చూడండి.', 'youtube': 'యూట్యూబ్ ఛానల్', 'youtubeSub': 'Biblical Mirage వీడియోలు', 'allPdfs': 'అన్ని PDF లు', 'allPdfsSub': 'ప్రతి గ్రంథం, వైరుధ్యాల అంశం, బూతుల భాగం, కథల పుస్తకం PDF గా మీ ఫోన్‌లో.', 'storybooks': 'కథల పుస్తకాలు', 'more': 'ఇంకా', 'playStory': 'కథను చూడండి', 'exploreTree': 'వంశవృక్షం చూడండి', 'tapMe': 'ఎవరిపైనైనా నొక్కండి — మిగతా అందరూ వారికి ఏ వరుసో చూపిస్తుంది', 'wholeFamily': 'మొత్తం కుటుంబం', 'lineOf': '{n} వంశం', 'kinBlood': 'రక్త సంబంధం', 'kinSpouse': 'వివాహం', 'kinInlaw': 'పెళ్ళి బంధువులు', 'kinIllicit': 'అక్రమ సంబంధం', 'clear': 'తీసివేయి', 'lifeStory': 'జీవిత కథ', 'makeMe': 'ఈ వ్యక్తి దృష్టిలో',
      'simpleContra': 'నేరుగా వైరుధ్యాలు', 'simpleContraSub': 'రెండు వచనాలు పక్కపక్కనే. రెండూ నిజం కాలేవు.', 'bothCant': 'రెండూ నిజం కాలేవు',
      'failedProph': 'నెరవేరని ప్రవచనాలు', 'failedPropSub': 'ప్రవక్తలు ఏమి చెప్పారు, నిజంగా ఏమి జరిగింది.', 'prophecies': 'ప్రవచనాలు',
      'propOT': 'నెరవేరని పాత నిబంధన ప్రవచనాలు', 'propNTclaim': 'క్రొత్త నిబంధన: యేసులో నెరవేరాయని చెప్పిన ప్రవచనాలు',
      'propNTfail': 'క్రొత్త నిబంధన: ఎన్నడూ నెరవేరని ప్రవచనాలు', 'claim': 'వాదన', 'inContext': 'సందర్భంలో చదివితే',
      'research': 'పరిశోధన', 'watchShow': 'పరిశోధన చూడండి', 'showTitle': 'యేసు గురించి ముందే ప్రవచించబడిందా?',
      'showSub': 'కన్య జనన ప్రవచనం, ఇంకా 10 ప్రవచనాల పరీక్ష', 'replay': 'మళ్ళీ చూడండి', 'checked': 'పరీక్షించినవి', 'fulfilledClaim': 'చెప్పినట్లు నెరవేరినవి', 'lawVsLife': 'ఆజ్ఞ vs ఆచరణ', 'verseVsVerse': 'వచనం vs వచనం', 'ruleSays': 'బైబిల్ ఆజ్ఞ', 'butDid': 'కానీ బైబిల్‌లోనే', 'lawBroken': 'బైబిల్ తన ఆజ్ఞను తానే మీరుతుంది.',
    },
    'kn': {
      'home': 'ಮುಖಪುಟ', 'gospels': 'ರಹಸ್ಯ ಸುವಾರ್ತೆಗಳು', 'contra': 'ಬೈಬಲ್ ವಿರೋಧಾಭಾಸಗಳು', 'pamphlets': 'ಕರಪತ್ರಗಳು',
      'boothulu': 'ಬೈಬಲ್ ಅಶ್ಲೀಲತೆಗಳು', 'families': 'ಬೈಬಲ್ ಕುಟುಂಬಗಳು', 'search': 'ಹುಡುಕಿ', 'settings': 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು',
      'qotd': 'ಇಂದಿನ ಪ್ರಶ್ನೆ', 'another': 'ಇನ್ನೊಂದು ಪ್ರಶ್ನೆ', 'readVerses': 'ವಚನಗಳನ್ನು ಓದಿ', 'question': 'ಪ್ರಶ್ನೆ',
      'explanation': 'ಇದು ಏಕೆ ಮುಖ್ಯ', 'verses': 'ವಚನಗಳು', 'questions': 'ಪ್ರಶ್ನೆಗಳು', 'all': 'ಎಲ್ಲಾ', 'language': 'ಭಾಷೆ',
      'theme': 'ನೋಟ', 'system': 'ಫೋನ್‌ನಂತೆ', 'light': 'ಹಗಲು', 'dark': 'ರಾತ್ರಿ', 'textSize': 'ಅಕ್ಷರ ಗಾತ್ರ',
      'reading': 'ಓದುವ ಭಾಷೆ', 'both': 'ಎರಡೂ', 'start': 'ಓದಲು ಪ್ರಾರಂಭಿಸಿ', 'chooseLang': 'ನಿಮ್ಮ ಭಾಷೆಯನ್ನು ಆರಿಸಿ',
      'tagline': 'ಬೈಬಲ್ ಬಗ್ಗೆ ನಿಮಗೆ ಯಾರೂ ಹೇಳದ ವಿಷಯಗಳು', 'checkBible': 'ಪ್ರತಿ ವಚನವನ್ನು ನಿಮ್ಮ ಬೈಬಲ್‌ನಲ್ಲಿ ನೀವೇ ಪರಿಶೀಲಿಸಿ',
      'share': 'ಹಂಚಿಕೊಳ್ಳಿ', 'copy': 'ಕಾಪಿ', 'copied': 'ಕಾಪಿ ಆಯಿತು', 'videos': 'ಅನಿಮೇಷನ್ ವೀಡಿಯೊಗಳು', 'videosSub': 'ಪ್ರತಿ ವಿಷಯವೂ ಅನಿಮೇಷನ್ ಕಥೆಯಾಗಿ: ವಚನಗಳು ಅಕ್ಕಪಕ್ಕದಲ್ಲಿ, ನಂತರ ಪ್ರಶ್ನೆ.', 'watch': 'ನೋಡಿ', 'nextTopic': 'ಮುಂದಿನ ವಿಷಯ', 'scenes': 'ದೃಶ್ಯಗಳು', 'saveVideo': '1080p ವೀಡಿಯೊ ಆಗಿ ಉಳಿಸಿ', 'thisQuestion': 'ಈ ಪ್ರಶ್ನೆ', 'wholeTopic': 'ಇಡೀ ವಿಷಯ', 'makingVoice': 'ಧ್ವನಿ ರೆಕಾರ್ಡ್ ಆಗುತ್ತಿದೆ…', 'drawingVideo': 'ವೀಡಿಯೊ ತಯಾರಾಗುತ್ತಿದೆ…', 'savingVideo': 'ವೀಡಿಯೊ ಉಳಿಸಲಾಗುತ್ತಿದೆ…', 'videoSaved': 'Movies › BiblicalMirage ನಲ್ಲಿ ಉಳಿಸಲಾಗಿದೆ', 'videoAndroid': 'ವೀಡಿಯೊ ಉಳಿಸುವುದು Android ಆ್ಯಪ್‌ನಲ್ಲಿ ಕೆಲಸ ಮಾಡುತ್ತದೆ.', 'cancel': 'ರದ್ದು', 'close': 'ಮುಚ್ಚಿ', 'minutes': 'ನಿಮಿ', 'videoFailed': 'ವೀಡಿಯೊ ತಯಾರಿಸಲು ಆಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.', 'pdf': 'PDF ಡೌನ್‌ಲೋಡ್', 'sections': 'ಭಾಗಗಳು', 'topics': 'ವಿಷಯಗಳು', 'texts': 'ಗ್ರಂಥಗಳು',
      'passages': 'ಭಾಗಗಳು', 'people': 'ವ್ಯಕ್ತಿಗಳು', 'story': 'ಕಥೆ', 'noResults': 'ಏನೂ ಸಿಗಲಿಲ್ಲ — ಬೇರೆ ಪದ ಪ್ರಯತ್ನಿಸಿ',
      'about': 'ಬಗ್ಗೆ', 'parallels': 'ಬೈಬಲ್ ಸಮಾನಾಂತರ ವಚನಗಳು', 'explore': 'ಅನ್ವೇಷಿಸಿ', 'searchHint': 'ಹೆಸರು, ವಚನ, ವಿಷಯ ಹುಡುಕಿ…',
      'continue': 'ಮುಂದುವರಿಸಿ', 'chapters': 'ಕುಟುಂಬಗಳು', 'sideA': 'ಒಂದು ವಚನ ಹೀಗೆ ಹೇಳುತ್ತದೆ', 'sideB': 'ಇನ್ನೊಂದು ಹೀಗೆ',
      'offline': 'ಇಂಟರ್ನೆಟ್ ಇಲ್ಲದೆಯೂ ಎಲ್ಲವೂ ಕೆಲಸ ಮಾಡುತ್ತದೆ', 'version': 'ಆವೃತ್ತಿ', 'openSource': 'ಉಚಿತ, ಓಪನ್ ಸೋರ್ಸ್',
      'familyTree': 'ಕುಟುಂಬ ವೃಕ್ಷ', 'relations': 'ವಿವಾಹಗಳು ಮತ್ತು ಸಂಬಂಧಗಳು', 'context': 'ಹಿನ್ನೆಲೆ', 'oldBible': 'ಹಳೆಯ ಬೈಬಲ್', 'modernBible': 'ಹೊಸ ಅನುವಾದ', 'whatChanged': 'ಏನು ಬದಲಾಯಿತು', 'themes': 'ಮುಖ್ಯ ವಿಷಯಗಳು', 'history': 'ಇತಿಹಾಸ', 'jesusInBook': 'ಈ ಗ್ರಂಥದಲ್ಲಿ ಯೇಸು', 'saved': 'ಉಳಿಸಿದವು', 'quiz': 'ರಸಪ್ರಶ್ನೆ', 'date': 'ಕಾಲ', 'textLang': 'ಭಾಷೆ', 'manuscript': 'ಹಸ್ತಪ್ರತಿ', 'found': 'ಸಿಕ್ಕಿದ್ದು', 'website': 'ವೆಬ್‌ಸೈಟ್', 'alsoEnglish': 'ಇಂಗ್ಲಿಷ್ ಕೂಡ ತೋರಿಸಿ', 'alsoEnglishSub': 'ಪ್ರತಿ ಪಠ್ಯದ ಕೆಳಗೆ ಇಂಗ್ಲಿಷ್ ಕೂಡ', 'gospelPdfNote': 'ಈ ಗ್ರಂಥದ ಪೂರ್ಣ ಕನ್ನಡ ಅನುವಾದ ಮೇಲಿನ PDF ನಲ್ಲಿದೆ; ಕೆಳಗಿನ ಓದುವ ಭಾಗ ಇಂಗ್ಲಿಷ್‌ನಲ್ಲಿದೆ.', 'updateTitle': 'ಹೊಸ ಆವೃತ್ತಿ ಸಿದ್ಧವಾಗಿದೆ', 'updateBody': 'Biblical Mirage ಆವೃತ್ತಿ {v} ಲಭ್ಯವಿದೆ. ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ Install ಒತ್ತಿ; ನೀವು ಉಳಿಸಿದವು ಮತ್ತು ಆಯ್ಕೆಗಳು ಹಾಗೆಯೇ ಇರುತ್ತವೆ.', 'updateNow': 'ಈಗಲೇ ನವೀಕರಿಸಿ', 'later': 'ನಂತರ', 'checkUpdate': 'ನವೀಕರಣ ಇದೆಯೇ ನೋಡಿ', 'upToDate': 'ನಿಮ್ಮಲ್ಲಿ ಇತ್ತೀಚಿನ ಆವೃತ್ತಿ ಇದೆ', 'updateFail': 'ಈಗ ನೋಡಲಾಗಲಿಲ್ಲ. ಇಂಟರ್ನೆಟ್‌ನೊಂದಿಗೆ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.', 'downloading': 'ನವೀಕರಣ ಡೌನ್‌ಲೋಡ್ ಆಗುತ್ತಿದೆ…', 'pdfSaving': 'PDF ಡೌನ್‌ಲೋಡ್ ಆಗುತ್ತಿದೆ: Downloads › BiblicalMirage ನಲ್ಲಿ ಸಿಗುತ್ತದೆ. ಅಧಿಸೂಚನೆ ನೋಡಿ.', 'youtube': 'ಯೂಟ್ಯೂಬ್ ಚಾನೆಲ್', 'youtubeSub': 'Biblical Mirage ವೀಡಿಯೊಗಳು', 'allPdfs': 'ಎಲ್ಲಾ PDF ಗಳು', 'allPdfsSub': 'ಪ್ರತಿ ಗ್ರಂಥ, ವೈರುಧ್ಯಗಳ ವಿಷಯ, ಅಶ್ಲೀಲ ಭಾಗ, ಕಥಾಪುಸ್ತಕ PDF ಆಗಿ ನಿಮ್ಮ ಫೋನಿಗೆ.', 'storybooks': 'ಕಥಾಪುಸ್ತಕಗಳು', 'more': 'ಇನ್ನಷ್ಟು', 'playStory': 'ಕಥೆ ನೋಡಿ', 'exploreTree': 'ವಂಶವೃಕ್ಷ ನೋಡಿ', 'tapMe': 'ಯಾರ ಮೇಲಾದರೂ ಒತ್ತಿ — ಉಳಿದವರು ಅವರಿಗೆ ಏನಾಗುತ್ತಾರೆ ಎಂದು ತೋರಿಸುತ್ತದೆ', 'wholeFamily': 'ಇಡೀ ಕುಟುಂಬ', 'lineOf': '{n} ವಂಶ', 'kinBlood': 'ರಕ್ತ ಸಂಬಂಧ', 'kinSpouse': 'ವಿವಾಹ', 'kinInlaw': 'ಮದುವೆಯ ಸಂಬಂಧಿಕರು', 'kinIllicit': 'ಅಕ್ರಮ ಸಂಬಂಧ', 'clear': 'ತೆಗೆದುಹಾಕಿ', 'lifeStory': 'ಜೀವನ ಕಥೆ', 'makeMe': 'ಈ ವ್ಯಕ್ತಿಯ ದೃಷ್ಟಿಯಿಂದ',
      'simpleContra': 'ನೇರ ವಿರೋಧಾಭಾಸಗಳು', 'simpleContraSub': 'ಎರಡು ವಚನಗಳು ಅಕ್ಕಪಕ್ಕದಲ್ಲಿ. ಎರಡೂ ಸತ್ಯವಾಗಲು ಸಾಧ್ಯವಿಲ್ಲ.', 'bothCant': 'ಎರಡೂ ಸತ್ಯವಾಗಲಾರವು',
      'failedProph': 'ನೆರವೇರದ ಪ್ರವಾದನೆಗಳು', 'failedPropSub': 'ಪ್ರವಾದಿಗಳು ಏನು ಹೇಳಿದರು, ನಿಜವಾಗಿ ಏನಾಯಿತು.', 'prophecies': 'ಪ್ರವಾದನೆಗಳು',
      'propOT': 'ನೆರವೇರದ ಹಳೆಯ ಒಡಂಬಡಿಕೆಯ ಪ್ರವಾದನೆಗಳು', 'propNTclaim': 'ಹೊಸ ಒಡಂಬಡಿಕೆ: ಯೇಸುವಿನಲ್ಲಿ ನೆರವೇರಿತು ಎನ್ನಲಾದ ಪ್ರವಾದನೆಗಳು',
      'propNTfail': 'ಹೊಸ ಒಡಂಬಡಿಕೆ: ಎಂದಿಗೂ ನೆರವೇರದ ಪ್ರವಾದನೆಗಳು', 'claim': 'ವಾದ', 'inContext': 'ಸಂದರ್ಭದಲ್ಲಿ ಓದಿದರೆ',
      'research': 'ಸಂಶೋಧನೆ', 'watchShow': 'ಸಂಶೋಧನೆ ನೋಡಿ', 'showTitle': 'ಯೇಸುವಿನ ಬಗ್ಗೆ ಮೊದಲೇ ಪ್ರವಾದಿಸಲಾಗಿತ್ತೇ?',
      'showSub': 'ಕನ್ಯಾ ಜನನದ ಪ್ರವಾದನೆ ಮತ್ತು ಇನ್ನೂ 10 ಪ್ರವಾದನೆಗಳ ಪರೀಕ್ಷೆ', 'replay': 'ಮತ್ತೆ ನೋಡಿ', 'checked': 'ಪರೀಕ್ಷಿಸಿದವು', 'fulfilledClaim': 'ಹೇಳಿದಂತೆ ನೆರವೇರಿದವು', 'lawVsLife': 'ಆಜ್ಞೆ vs ಆಚರಣೆ', 'verseVsVerse': 'ವಚನ vs ವಚನ', 'ruleSays': 'ಬೈಬಲ್ ಆಜ್ಞೆ', 'butDid': 'ಆದರೆ ಬೈಬಲ್‌ನಲ್ಲೇ', 'lawBroken': 'ಬೈಬಲ್ ತನ್ನ ಆಜ್ಞೆಯನ್ನು ತಾನೇ ಮೀರುತ್ತದೆ.',
    },
    'hi': {
      'home': 'होम', 'gospels': 'गुप्त सुसमाचार', 'contra': 'बाइबिल के विरोधाभास', 'pamphlets': 'पर्चे',
      'boothulu': 'बाइबिल की अश्लीलताएँ', 'families': 'बाइबिल के परिवार', 'search': 'खोजें', 'settings': 'सेटिंग्स',
      'qotd': 'आज का प्रश्न', 'another': 'दूसरा प्रश्न', 'readVerses': 'आयतें पढ़ें', 'question': 'प्रश्न',
      'explanation': 'यह क्यों मायने रखता है', 'verses': 'आयतें', 'questions': 'प्रश्न', 'all': 'सभी', 'language': 'भाषा',
      'theme': 'रूप', 'system': 'फ़ोन जैसा', 'light': 'दिन', 'dark': 'रात', 'textSize': 'अक्षर का आकार',
      'reading': 'पढ़ने की भाषा', 'both': 'दोनों', 'start': 'पढ़ना शुरू करें', 'chooseLang': 'अपनी भाषा चुनें',
      'tagline': 'बाइबिल के बारे में वो बातें जो आपको किसी ने नहीं बताईं', 'checkBible': 'हर आयत अपनी बाइबिल में स्वयं जाँचें',
      'share': 'साझा करें', 'copy': 'कॉपी', 'copied': 'कॉपी हो गया', 'videos': 'एनिमेशन वीडियो', 'videosSub': 'हर विषय एक एनिमेशन कहानी की तरह: आयतें आमने-सामने, फिर सवाल।', 'watch': 'देखें', 'nextTopic': 'अगला विषय', 'scenes': 'दृश्य', 'saveVideo': '1080p वीडियो के रूप में सेव करें', 'thisQuestion': 'यह प्रश्न', 'wholeTopic': 'पूरा विषय', 'makingVoice': 'आवाज़ रिकॉर्ड हो रही है…', 'drawingVideo': 'वीडियो बन रहा है…', 'savingVideo': 'वीडियो सेव हो रहा है…', 'videoSaved': 'Movies › BiblicalMirage में सेव हो गया', 'videoAndroid': 'वीडियो सेव करना Android ऐप में काम करता है।', 'cancel': 'रद्द करें', 'close': 'बंद करें', 'minutes': 'मिनट', 'videoFailed': 'वीडियो नहीं बन सका। फिर से कोशिश करें।', 'pdf': 'PDF डाउनलोड', 'sections': 'भाग', 'topics': 'विषय', 'texts': 'ग्रंथ',
      'passages': 'भाग', 'people': 'व्यक्ति', 'story': 'कहानी', 'noResults': 'कुछ नहीं मिला — कोई और शब्द आज़माएँ',
      'about': 'परिचय', 'parallels': 'बाइबिल की समानांतर आयतें', 'explore': 'खोज करें', 'searchHint': 'नाम, आयत, विषय खोजें…',
      'continue': 'जारी रखें', 'chapters': 'परिवार', 'sideA': 'एक आयत कहती है', 'sideB': 'दूसरी कहती है',
      'offline': 'बिना इंटरनेट के सब कुछ चलता है', 'version': 'संस्करण', 'openSource': 'मुफ़्त और ओपन सोर्स',
      'familyTree': 'वंश वृक्ष', 'relations': 'विवाह और संबंध', 'context': 'पृष्ठभूमि', 'oldBible': 'पुरानी बाइबिल', 'modernBible': 'नया अनुवाद', 'whatChanged': 'क्या बदला', 'themes': 'मुख्य विषय', 'history': 'इतिहास', 'jesusInBook': 'इस ग्रंथ में यीशु', 'saved': 'सहेजे गए', 'quiz': 'प्रश्नोत्तरी', 'date': 'समय', 'textLang': 'भाषा', 'manuscript': 'पांडुलिपि', 'found': 'खोज', 'website': 'वेबसाइट', 'alsoEnglish': 'अंग्रेज़ी भी दिखाएँ', 'alsoEnglishSub': 'हर पाठ के साथ अंग्रेज़ी भी', 'gospelPdfNote': 'इस ग्रंथ का पूरा हिन्दी अनुवाद ऊपर दिए PDF में है; नीचे पढ़ने वाला भाग अंग्रेज़ी में है।', 'updateTitle': 'नया संस्करण तैयार है', 'updateBody': 'Biblical Mirage का संस्करण {v} उपलब्ध है। डाउनलोड करके Install दबाएँ; आपकी सहेजी चीज़ें और सेटिंग्स बनी रहेंगी।', 'updateNow': 'अभी अपडेट करें', 'later': 'बाद में', 'checkUpdate': 'अपडेट देखें', 'upToDate': 'आपके पास नया संस्करण है', 'updateFail': 'अभी जाँच नहीं हो सकी। इंटरनेट के साथ फिर कोशिश करें।', 'downloading': 'अपडेट डाउनलोड हो रहा है…', 'pdfSaving': 'PDF डाउनलोड हो रहा है: Downloads › BiblicalMirage में मिलेगा। सूचना देखें।', 'youtube': 'यूट्यूब चैनल', 'youtubeSub': 'Biblical Mirage के वीडियो', 'allPdfs': 'सभी PDF', 'allPdfsSub': 'हर ग्रंथ, विरोधाभास का हर विषय, अश्लील भाग और कहानी-पुस्तक PDF में, आपके फ़ोन पर।', 'storybooks': 'कहानी-पुस्तकें', 'more': 'और', 'playStory': 'कहानी देखें', 'exploreTree': 'वंशवृक्ष देखें', 'tapMe': 'किसी पर भी टैप करें — बाकी सब उनके क्या लगते हैं, दिखेगा', 'wholeFamily': 'पूरा परिवार', 'lineOf': '{n} का वंश', 'kinBlood': 'खून का रिश्ता', 'kinSpouse': 'विवाह', 'kinInlaw': 'ससुराल के रिश्ते', 'kinIllicit': 'अवैध संबंध', 'clear': 'हटाएँ', 'lifeStory': 'जीवन कथा', 'makeMe': 'इस व्यक्ति की नज़र से',
      'simpleContra': 'सीधे विरोधाभास', 'simpleContraSub': 'दो वचन, आमने-सामने। दोनों सच नहीं हो सकते।', 'bothCant': 'दोनों सच नहीं हो सकते',
      'failedProph': 'पूरी न हुई भविष्यवाणियाँ', 'failedPropSub': 'नबियों ने क्या कहा, और असल में क्या हुआ।', 'prophecies': 'भविष्यवाणियाँ',
      'propOT': 'पुराने नियम की भविष्यवाणियाँ जो पूरी नहीं हुईं', 'propNTclaim': 'नया नियम: भविष्यवाणियाँ जिन्हें यीशु में पूरा हुआ बताया गया',
      'propNTfail': 'नया नियम: भविष्यवाणियाँ जो कभी पूरी नहीं हुईं', 'claim': 'दावा', 'inContext': 'संदर्भ में पढ़ें तो',
      'research': 'शोध', 'watchShow': 'जाँच देखें', 'showTitle': 'क्या यीशु की भविष्यवाणी पहले से हुई थी?',
      'showSub': 'कुँवारी से जन्म की भविष्यवाणी और 10 और की जाँच', 'replay': 'फिर से देखें', 'checked': 'परखी गईं', 'fulfilledClaim': 'दावे के अनुसार पूरी हुईं', 'lawVsLife': 'आज्ञा बनाम आचरण', 'verseVsVerse': 'वचन बनाम वचन', 'ruleSays': 'बाइबिल की आज्ञा', 'butDid': 'पर बाइबिल में ही', 'lawBroken': 'बाइबिल अपनी ही आज्ञा तोड़ती है।',
    },
    'ta': {
      'home': 'முகப்பு', 'gospels': 'மறைவான சுவிசேஷங்கள்', 'contra': 'பைபிள் முரண்பாடுகள்', 'pamphlets': 'துண்டுப்பிரசுரங்கள்',
      'boothulu': 'பைபிள் ஆபாசங்கள்', 'families': 'பைபிள் குடும்பங்கள்', 'search': 'தேடுங்கள்', 'settings': 'அமைப்புகள்',
      'qotd': 'இன்றைய கேள்வி', 'another': 'வேறு கேள்வி', 'readVerses': 'வசனங்களைப் படியுங்கள்', 'question': 'கேள்வி',
      'explanation': 'இது ஏன் முக்கியம்', 'verses': 'வசனங்கள்', 'questions': 'கேள்விகள்', 'all': 'அனைத்தும்', 'language': 'மொழி',
      'theme': 'தோற்றம்', 'system': 'போனைப் போல', 'light': 'பகல்', 'dark': 'இரவு', 'textSize': 'எழுத்து அளவு',
      'reading': 'படிக்கும் மொழி', 'both': 'இரண்டும்', 'start': 'படிக்கத் தொடங்குங்கள்', 'chooseLang': 'உங்கள் மொழியைத் தேர்ந்தெடுங்கள்',
      'tagline': 'பைபிளைப் பற்றி உங்களுக்கு யாரும் சொல்லாத விஷயங்கள்', 'checkBible': 'ஒவ்வொரு வசனத்தையும் உங்கள் பைபிளில் நீங்களே சரிபாருங்கள்',
      'share': 'பகிருங்கள்', 'copy': 'நகலெடு', 'copied': 'நகலெடுக்கப்பட்டது', 'videos': 'அனிமேஷன் காணொளிகள்', 'videosSub': 'ஒவ்வொரு தலைப்பும் அனிமேஷன் கதையாக: வசனங்கள் அருகருகே, பிறகு கேள்வி.', 'watch': 'பாருங்கள்', 'nextTopic': 'அடுத்த தலைப்பு', 'scenes': 'காட்சிகள்', 'saveVideo': '1080p காணொளியாகச் சேமி', 'thisQuestion': 'இந்தக் கேள்வி', 'wholeTopic': 'முழுத் தலைப்பு', 'makingVoice': 'குரல் பதிவாகிறது…', 'drawingVideo': 'காணொளி உருவாகிறது…', 'savingVideo': 'காணொளி சேமிக்கப்படுகிறது…', 'videoSaved': 'Movies › BiblicalMirage இல் சேமிக்கப்பட்டது', 'videoAndroid': 'காணொளி சேமிப்பு Android செயலியில் வேலை செய்யும்.', 'cancel': 'ரத்து', 'close': 'மூடு', 'minutes': 'நிமி', 'videoFailed': 'காணொளியை உருவாக்க முடியவில்லை. மீண்டும் முயலுங்கள்.', 'pdf': 'PDF பதிவிறக்கம்', 'sections': 'பகுதிகள்', 'topics': 'தலைப்புகள்', 'texts': 'நூல்கள்',
      'passages': 'பகுதிகள்', 'people': 'நபர்கள்', 'story': 'கதை', 'noResults': 'எதுவும் கிடைக்கவில்லை — வேறு சொல்லை முயலுங்கள்',
      'about': 'பற்றி', 'parallels': 'பைபிள் இணை வசனங்கள்', 'explore': 'ஆராயுங்கள்', 'searchHint': 'பெயர், வசனம், தலைப்பு தேடுங்கள்…',
      'continue': 'தொடருங்கள்', 'chapters': 'குடும்பங்கள்', 'sideA': 'ஒரு வசனம் சொல்வது', 'sideB': 'இன்னொன்று சொல்வது',
      'offline': 'இணையம் இல்லாமலும் அனைத்தும் இயங்கும்', 'version': 'பதிப்பு', 'openSource': 'இலவசம், திறந்த மூலம்',
      'familyTree': 'குடும்ப மரம்', 'relations': 'திருமணங்கள், உறவுகள்', 'context': 'பின்னணி', 'oldBible': 'பழைய பைபிள்', 'modernBible': 'புதிய மொழிபெயர்ப்பு', 'whatChanged': 'என்ன மாறியது', 'themes': 'முக்கிய கருத்துகள்', 'history': 'வரலாறு', 'jesusInBook': 'இந்நூலில் இயேசு', 'saved': 'சேமித்தவை', 'quiz': 'வினாடி வினா', 'date': 'காலம்', 'textLang': 'மொழி', 'manuscript': 'கையெழுத்துப் பிரதி', 'found': 'கண்டெடுப்பு', 'website': 'இணையதளம்', 'alsoEnglish': 'ஆங்கிலமும் காட்டு', 'alsoEnglishSub': 'ஒவ்வொன்றின் கீழும் ஆங்கிலமும்', 'gospelPdfNote': 'இந்நூலின் முழு தமிழ் மொழிபெயர்ப்பு மேலே உள்ள PDF-இல் உள்ளது; கீழே படிக்கும் பகுதி ஆங்கிலத்தில் உள்ளது.', 'updateTitle': 'புதிய பதிப்பு தயார்', 'updateBody': 'Biblical Mirage பதிப்பு {v} வந்துள்ளது. பதிவிறக்கி Install அழுத்துங்கள்; நீங்கள் சேமித்தவையும் அமைப்புகளும் அப்படியே இருக்கும்.', 'updateNow': 'இப்போதே புதுப்பி', 'later': 'பிறகு', 'checkUpdate': 'புதுப்பிப்பு உள்ளதா பார்', 'upToDate': 'உங்களிடம் புதிய பதிப்பு உள்ளது', 'updateFail': 'இப்போது பார்க்க முடியவில்லை. இணையத்துடன் மீண்டும் முயலுங்கள்.', 'downloading': 'புதுப்பிப்பு பதிவிறக்கமாகிறது…', 'pdfSaving': 'PDF பதிவிறக்கமாகிறது: Downloads › BiblicalMirage இல் கிடைக்கும். அறிவிப்பைப் பாருங்கள்.', 'youtube': 'யூடியூப் சேனல்', 'youtubeSub': 'Biblical Mirage காணொளிகள்', 'allPdfs': 'எல்லா PDF-களும்', 'allPdfsSub': 'ஒவ்வொரு நூலும், முரண்பாட்டுத் தலைப்பும், ஆபாசப் பகுதியும், கதைப் புத்தகமும் PDF ஆக உங்கள் தொலைபேசியில்.', 'storybooks': 'கதைப் புத்தகங்கள்', 'more': 'மேலும்', 'playStory': 'கதையைப் பாருங்கள்', 'exploreTree': 'வம்சமரத்தைப் பாருங்கள்', 'tapMe': 'யாரையாவது தொடுங்கள் — மற்றவர்கள் அவருக்கு என்ன முறை என்று காட்டும்', 'wholeFamily': 'முழு குடும்பம்', 'lineOf': '{n} வம்சம்', 'kinBlood': 'இரத்த உறவு', 'kinSpouse': 'திருமணம்', 'kinInlaw': 'திருமண உறவினர்', 'kinIllicit': 'முறைகேடான உறவு', 'clear': 'நீக்கு', 'lifeStory': 'வாழ்க்கைக் கதை', 'makeMe': 'இவர் பார்வையில்',
      'simpleContra': 'நேரடி முரண்பாடுகள்', 'simpleContraSub': 'இரண்டு வசனங்கள் அருகருகே. இரண்டும் உண்மையாக இருக்க முடியாது.', 'bothCant': 'இரண்டும் உண்மையாக முடியாது',
      'failedProph': 'நிறைவேறாத தீர்க்கதரிசனங்கள்', 'failedPropSub': 'தீர்க்கதரிசிகள் சொன்னது என்ன, உண்மையில் நடந்தது என்ன.', 'prophecies': 'தீர்க்கதரிசனங்கள்',
      'propOT': 'நிறைவேறாத பழைய ஏற்பாட்டுத் தீர்க்கதரிசனங்கள்', 'propNTclaim': 'புதிய ஏற்பாடு: இயேசுவில் நிறைவேறியதாகச் சொல்லப்படும் தீர்க்கதரிசனங்கள்',
      'propNTfail': 'புதிய ஏற்பாடு: ஒருபோதும் நிறைவேறாத முன்னறிவிப்புகள்', 'claim': 'கூற்று', 'inContext': 'சூழலில் வாசித்தால்',
      'research': 'ஆய்வு', 'watchShow': 'ஆய்வைப் பாருங்கள்', 'showTitle': 'இயேசுவைப் பற்றி முன்பே தீர்க்கதரிசனம் சொல்லப்பட்டதா?',
      'showSub': 'கன்னிப் பிறப்புத் தீர்க்கதரிசனமும் இன்னும் 10-ம் சோதனை', 'replay': 'மீண்டும் பாருங்கள்', 'checked': 'சோதிக்கப்பட்டவை', 'fulfilledClaim': 'சொன்னபடி நிறைவேறியவை', 'lawVsLife': 'கட்டளை vs நடைமுறை', 'verseVsVerse': 'வசனம் vs வசனம்', 'ruleSays': 'பைபிள் கட்டளை', 'butDid': 'ஆனால் பைபிளிலேயே', 'lawBroken': 'பைபிள் தன் கட்டளையைத் தானே மீறுகிறது.',
    },
  };

  /// Short words for the bottom tab bar (one line at 130% text on a 340pt phone; see test).
  static const nav = {
    // tab 4 = the explicit passages (Boothulu is a Telugu-only word; each language has its own)
    'te': ['హోమ్', 'వైరుధ్యం', 'సువార్తలు', 'బూతులు', 'అమరిక'],
    'kn': ['ಹೋಮ್', 'ವಿರೋಧ', 'ಸುವಾರ್ತೆ', 'ಅಶ್ಲೀಲ', 'ಆಯ್ಕೆ'],
    'hi': ['होम', 'विरोध', 'सुसमाचार', 'अश्लील', 'सेटिंग्स'],
    'ta': ['முகப்பு', 'முரண்', 'சுவடி', 'காமம்', 'அமை'],
    'en': ['Home', 'Questions', 'Gospels', 'Explicit', 'Settings'],
  };

  /// The five reading languages the user can pick. 'en' = English only.
  static const choices = ['en', 'te', 'kn', 'hi', 'ta'];
  static String choiceName(String c) => c == 'en' ? 'English' : native[c]!;
  static String choiceSub(String c) => c == 'en' ? 'All content in English' : englishName[c]!;

  /// What the app is showing now (kept in step by AppState): the chosen language,
  /// and whether English is shown alongside a regional language.
  static String ui = 'te';
  static bool alsoEnglish = false;
  static String _dataLang = 'te';
  static void sync({required String choice, required String dataLang, required bool alsoEnglish}) {
    ui = choice; _dataLang = dataLang; S.alsoEnglish = alsoEnglish;
  }

  static List<String> navWords(String lang) => nav[ui == 'en' ? 'en' : lang]!;

  /// Interface word in the chosen language (English when English is chosen).

  static String r(String lang, String key) => ui == 'en' ? (_en[key] ?? key) : (_r[lang]?[key] ?? _en[key] ?? key);

  /// Secondary label: English only when English is shown alongside; otherwise the chosen language.
  static String en(String key) => (ui == 'en' || alsoEnglish) ? (_en[key] ?? key) : r(_dataLang, key);

  /// "regional · English" when both are shown, otherwise just the chosen language's word.
  static String pair(String lang, String key) => (alsoEnglish && ui != 'en') ? '${r(lang, key)} · ${_en[key] ?? key}' : r(lang, key);

  /// Plain English (for the contrast/test tables and English-only spots).
  static String english(String key) => _en[key] ?? key;

  static Iterable<String> get keys => _en.keys;
  static Map<String, String>? table(String lang) => _r[lang];
}
