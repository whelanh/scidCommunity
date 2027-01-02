### hindi.tcl:
#  
proc setLanguage_h {} {

# File menu:
menuText h File "फ़ाइल" 0
menuText h FileNew "नया..." 0 {एक नया स्किड डेटाबेस बनाएं}
menuText h FileOpen "खुला..." 0 {मौजूदा स्किड डेटाबेस खोलें}
menuText h FileClose "बंद करना" 0 {सक्रिय स्किड डेटाबेस बंद करें}
menuText h FileFinder "खोजक" 0 {फ़ाइल खोजक विंडो खोलें}
menuText h FileBookmarks "बुकमार्क" 0 {बुकमार्क मेनू}
menuText h FileBookmarksAdd "बुकमार्क जोड़ें" 0 \
  {वर्तमान डेटाबेस गेम और स्थिति को बुकमार्क करें}
menuText h FileBookmarksFile "फ़ाइल बुकमार्क" 0 \
  {वर्तमान गेम और स्थिति के लिए एक बुकमार्क दर्ज करें}
menuText h FileBookmarksEdit "बुकमार्क संपादित करें..." 0 \
  {बुकमार्क मेनू संपादित करें}
menuText h FileBookmarksList "फ़ोल्डरों को एकल सूची के रूप में प्रदर्शित करें" 0 \
  {बुकमार्क फ़ोल्डरों को एकल सूची के रूप में प्रदर्शित करें, सबमेनू के रूप में नहीं}
menuText h FileBookmarksSub "फ़ोल्डर्स को सबमेनू के रूप में प्रदर्शित करें" 0 \
  {बुकमार्क फ़ोल्डरों को सबमेनू के रूप में प्रदर्शित करें, एकल सूची के रूप में नहीं}
menuText h FileMaint "रखरखाव" 0 {स्किड डेटाबेस रखरखाव उपकरण}
menuText h FileMaintWin "रखरखाव विंडो" 0 \
  {स्किड डेटाबेस रखरखाव विंडो खोलें/बंद करें}
menuText h FileMaintCompact "कॉम्पैक्ट डेटाबेस..." 0 \
  {हटाए गए गेम और अप्रयुक्त नामों को हटाकर डेटाबेस फ़ाइलों को संक्षिप्त करें}
menuText h FileMaintClass "ईसीओ-वर्गीकृत खेल..." 2 \
  {सभी खेलों के ईसीओ कोड की पुनः गणना करें}
menuText h FileMaintSort "डेटाबेस क्रमित करें..." 0 \
  {डेटाबेस में सभी गेम को क्रमबद्ध करें}
menuText h FileMaintDelete "ट्विन गेम हटाएं..." 0 \
  {ट्विन गेम ढूंढें और उन्हें हटाने के लिए सेट करें}
menuText h FileMaintTwin "ट्विन चेकर विंडो" 0 \
  {ट्विन चेकर विंडो खोलें/अपडेट करें}
menuText h FileMaintName "नाम की वर्तनी" 0 {नाम संपादन और वर्तनी उपकरण}
menuText h FileMaintNameEditor "नाम संपादक" 0 \
  {नाम संपादक विंडो खोलें/बंद करें}
menuText h FileMaintNamePlayer "खिलाड़ियों के नाम की वर्तनी जांचें..." 11 \
  {वर्तनी जांच फ़ाइल का उपयोग करके खिलाड़ियों के नाम की वर्तनी जांचें}
menuText h FileMaintNameEvent "इवेंट नामों की वर्तनी जांचें..." 11 \
  {वर्तनी जांच फ़ाइल का उपयोग करके ईवेंट नामों की वर्तनी जांचें}
menuText h FileMaintNameSite "साइट नामों की वर्तनी जांचें..." 11 \
  {वर्तनी जांच फ़ाइल का उपयोग करके साइट नामों की वर्तनी जांचें}
menuText h FileMaintNameRound "गोल नामों की वर्तनी जांचें..." 11 \
  {वर्तनी जांच फ़ाइल का उपयोग करके गोल नामों की वर्तनी जांचें}
menuText h FileReadOnly "केवल पढ़ने के लिए..." 0 \
  {परिवर्तनों को रोकते हुए, वर्तमान डेटाबेस को केवल-पढ़ने के लिए मानें}
menuText h FileSwitch "डेटाबेस पर स्विच करें" 0 \
  {किसी भिन्न खुले डेटाबेस पर स्विच करें}
menuText h FileOpenLichessTournament "ओपन लिचेस टूर्नामेंट" 0 {लाइव लिचेस टूर्नामेंट प्रसारण गेम डाउनलोड करें और खोलें}
menuText h FileImportLichess "मेरी लाइकेस आयात करें" 0 {अपने Lichess खाते से गेम आयात करें}
menuText h FileImportChessCom "मेरा शतरंज.कॉम आयात करें" 0 {अपने शतरंज.कॉम खाते से गेम आयात करें}
menuText h FileExit "बाहर निकलना" 1 {स्किड से बाहर निकलें}
menuText h FileMaintFixBase "मरम्मत आधार" 0 {दूषित आधार को सुधारने का प्रयास करें}

# Edit menu:
menuText h Edit "संपादन करना" 0
menuText h EditAdd "विविधता जोड़ें" 0 {खेल में इस कदम पर एक बदलाव जोड़ें}
menuText h EditDelete "विविधता हटाएँ" 0 {इस कदम के लिए एक भिन्नता हटाएँ}
menuText h EditFirst "पहले बदलाव करें" 5 \
  {सूची में प्रथम स्थान पाने के लिए किसी विविधता को बढ़ावा दें}
menuText h EditMain "मेन लाइन में विविधता को बढ़ावा दें" 21 \
  {किसी भिन्नता को मुख्य पंक्ति बनाने के लिए प्रचारित करें}
menuText h EditStrip "पट्टी" 3 {इस गेम से टिप्पणियाँ या विविधताएँ हटाएँ}
menuText h EditUndo "पूर्ववत" 0 {अंतिम गेम परिवर्तन पूर्ववत करें}
menuText h EditRedo "फिर से करना" 0 {अंतिम गेम परिवर्तन फिर से करें}
menuText h EditStripComments "टिप्पणियाँ" 0 \
  {इस गेम से सभी टिप्पणियाँ और टिप्पणियाँ हटा दें}
menuText h EditStripCommentsNotAnnos "टिप्पणियाँ, विश्लेषण चिह्न नहीं" 0 \
  {इस खेल से टिप्पणियाँ हटाएँ, लेकिन विश्लेषण चिह्न (NAGs) रखें}
menuText h EditStripVars "बदलाव" 0 {इस खेल से सभी विविधताएँ हटाएँ}
menuText h EditStripAll "टिप्पणियाँ और विविधताएँ" 0 \
  {इस गेम से सभी टिप्पणियाँ और विविधताएँ हटा दें}
menuText h EditStripBegin "प्रारंभ से चलता है" 1 \
  {खेल की शुरुआत से ही स्ट्रिप चलती रहती है}
menuText h EditStripEnd "अंत की ओर बढ़ता है" 0 \
  {स्ट्रिप खेल के अंत तक चलती है}
menuText h EditReset "खाली क्लिपबेस" 0 \
  {क्लिपबेस को पूरी तरह से खाली करने के लिए रीसेट करें}
menuText h EditCopy "इस गेम को क्लिपबेस पर कॉपी करें" 0 \
  {इस गेम को क्लिपबेस डेटाबेस में कॉपी करें}
menuText h EditPaste "अंतिम क्लिपबेस गेम चिपकाएँ" 0 \
  {सक्रिय क्लिपबेस गेम को यहां पेस्ट करें}
menuText h EditPastePGN "क्लिपबोर्ड टेक्स्ट को पीजीएन गेम के रूप में चिपकाएँ..." 18 \
  {क्लिपबोर्ड टेक्स्ट को पीजीएन नोटेशन में एक गेम के रूप में समझें और इसे यहां पेस्ट करें}
menuText h EditNullMove "अशक्त चाल" 0 {एक शून्य चाल डालें (एक चाल छोड़ें)}
menuText h EditSetup "स्टार्ट बोर्ड सेट करें..." 0 \
  {इस गेम के लिए आरंभिक स्थिति निर्धारित करें}
menuText h EditCopyBoard "स्थिति कॉपी करें" 6 \
  {वर्तमान बोर्ड को FEN नोटेशन में टेक्स्ट चयन (क्लिपबोर्ड) पर कॉपी करें}
menuText h EditPasteBoard "स्टार्ट बोर्ड चिपकाएँ" 12 \
  {वर्तमान पाठ चयन (क्लिपबोर्ड) से प्रारंभ बोर्ड सेट करें}
menuText h ConfigureScid "प्राथमिकताएँ..." 0 {SCID के लिए सभी विकल्प कॉन्फ़िगर करें}

# Game menu:
menuText h Game "खेल" 0
menuText h GameNew "नया खेल" 0 {किसी खाली गेम पर रीसेट करें}
menuText h GameFirst "पहला गेम लोड करें" 5 {पहला फ़िल्टर किया गया गेम लोड करें}
menuText h GamePrev "पिछला गेम लोड करें" 5 {पिछला फ़िल्टर किया गया गेम लोड करें}
menuText h GameReload "वर्तमान गेम को पुनः लोड करें" 3 \
  {किए गए किसी भी बदलाव को छोड़कर, इस गेम को पुनः लोड करें}
menuText h GameNext "अगला गेम लोड करें" 7 {अगला फ़िल्टर किया गया गेम लोड करें}
menuText h GameLast "अंतिम गेम लोड करें" 8 {अंतिम फ़िल्टर किया गया गेम लोड करें}
menuText h GameRandom "रैंडम गेम लोड करें" 8 {एक यादृच्छिक फ़िल्टर किया गया गेम लोड करें}
menuText h GameNumber "गेम नंबर लोड करें..." 5 \
  {किसी गेम का नंबर दर्ज करके उसे लोड करें}
menuText h GameReplace "सहेजें: गेम बदलें..." 6 \
  {पुराने संस्करण को प्रतिस्थापित करके इस गेम को सहेजें}
menuText h GameAdd "सहेजें: नया गेम जोड़ें..." 6 \
  {इस गेम को डेटाबेस में एक नए गेम के रूप में सेव करें}
menuText h GameDelete "गेम हटाएं" 0 {वर्तमान गेम के डिलीट फ़्लैग को टॉगल करें}
menuText h GameDeepest "उद्घाटन को पहचानें" 0 \
  {ईसीओ पुस्तक में सूचीबद्ध सबसे गहरी गेम स्थिति प्राप्त करें}
menuText h GameGotoMove "गोटो मूव नंबर..." 5 \
  {वर्तमान गेम में निर्दिष्ट चाल संख्या पर जाएँ}
menuText h GameNovelty "नवीनता खोजें..." 7 \
  {इस खेल की पहली चाल खोजें जो पहले नहीं खेली गई हो}
menuText h PlayTournament "टूर्नामेंट खेलें..." 0 \
    {एक इंजन टूर्नामेंट खेलें}

# Search Menu:
menuText h Search "खोज" 0
menuText h SearchQuickFind "त्वरित खोज..." 0 {कमांड, विंडो, डेटाबेस, ओपनिंग, इंजन, प्राथमिकताएं और सहायता खोजें}
menuText h SearchReset "फ़िल्टर रीसेट करें" 0 {फ़िल्टर को रीसेट करें ताकि सभी गेम शामिल हो जाएं}
menuText h SearchResetAll "सभी खुले डेटाबेस में फ़िल्टर रीसेट करें" 0 {प्रत्येक खुले डेटाबेस के फ़िल्टर में प्रत्येक गेम को शामिल करें}
menuText h SearchNegate "नकारात्मक फ़िल्टर" 0 {केवल बहिष्कृत खेलों को शामिल करने के लिए फ़िल्टर को अस्वीकार करें}
menuText h SearchCurrent "वर्तमान बोर्ड..." 0 {वर्तमान बोर्ड स्थिति खोजें}
menuText h SearchHeader "हेडर..." 0 {हेडर (खिलाड़ी, घटना, आदि) जानकारी द्वारा खोजें}
menuText h SearchMaterial "सामग्री/पैटर्न..." 0 {सामग्री या बोर्ड पैटर्न खोजें}
menuText h SearchMoves "चाल..." 0 {मुख्य लाइन में चालों का क्रम खोजें}
menuText h SearchCQL "CQL..." 0 {Chess Query Language क्वेरी से खोजें}
menuText h SearchComments "टिप्पणियाँ खोजें..." 0 {वर्तमान फ़िल्टर में गेम की टिप्पणियाँ खोजें}
menuText h SearchUsing "खोज फ़ाइल का उपयोग करना..." 0 {SearchOptions फ़ाइल का उपयोग करके खोजें}

# Windows menu:
menuText h Windows "खिड़कियाँ" 0
menuText h WindowsComment "टिप्पणी संपादक" 0 {टिप्पणी संपादक खोलें/बंद करें}
menuText h WindowsGList "खेल सूची" 0 {गेम सूची विंडो खोलें/बंद करें}
menuText h WindowsPGN "पीजीएन विंडो" 0 \
  {पीजीएन (गेम नोटेशन) विंडो खोलें/बंद करें}
menuText h WindowsPList "प्लेयर खोजक" 2 {प्लेयर खोजक को खोलें/बंद करें}
menuText h WindowsTmt "टूर्नामेंट खोजक" 2 {टूर्नामेंट खोजक को खोलें/बंद करें}
menuText h WindowsSwitcher "डेटाबेस स्विचर" 0 \
  {डेटाबेस स्विचर विंडो खोलें/बंद करें}
menuText h WindowsMaint "रखरखाव विंडो" 0 \
  {रखरखाव विंडो खोलें/बंद करें}
menuText h WindowsECO "ईसीओ ब्राउज़र" 0 {ईसीओ ब्राउज़र विंडो खोलें/बंद करें}
menuText h WindowsStats "सांख्यिकी विंडो" 0 \
  {फ़िल्टर आँकड़े विंडो खोलें/बंद करें}
menuText h WindowsTree "पेड़ की खिड़की" 0 {ट्री विंडो खोलें/बंद करें}
menuText h WindowsBook "बुक विंडो" 0 {पुस्तक विंडो खोलें/बंद करें}
menuText h WindowsCorrChess "पत्राचार विंडो" 0 {पत्राचार विंडो खोलें/बंद करें}
menuText h WindowsGraph "विश्लेषण ग्राफ़" 0 {चाल के समय और मूल्यांकन के साथ ग्राफ़ विंडो खोलें}
menuText h WindowsWebInterface "वेब इंटरफ़ेस" 0 {वेब इंटरफ़ेस प्रारंभ करें और इसे अपने वेब ब्राउज़र में खोलें (यह आपके आधार फ़ोल्डर और हाल ही में उपयोग किए गए डेटाबेस पर काम करता है)}
menuText h WindowsWebStop "वेब इंटरफ़ेस बंद करें" 1 {वेब इंटरफ़ेस बंद करें}
menuText h WindowsPresentationBoard "प्रस्तुति बोर्ड" 0 {प्रोजेक्टर या दूसरी स्क्रीन के लिए मुख्य बोर्ड के बाद वाली केवल-बोर्ड विंडो खोलें/बंद करें}
menuText h WindowsPresentationFreeze "फ़्रीज़ प्रेजेंटेशन बोर्ड" 0 {प्रेजेंटेशन बोर्ड को रोकें/फिर से शुरू करें, ताकि दर्शकों को देखे बिना गेम को नेविगेट किया जा सके}
translate h PresentationFrozen {जमे हुए - प्रेजेंटेशन बोर्ड अनुसरण नहीं कर रहा है}

menuText h WindowsEPD "ईपीडी विंडो..." 0 {एक ईपीडी (स्थिति फ़ाइल) संपादक विंडो खोलें}

# EPD window:
translate h EpdPasteAnal {विश्लेषण चिपकाएँ}
translate h EpdSortOpcodes {ऑपकोड को क्रमबद्ध करें}
translate h EpdAddPosition {स्थिति जोड़ें}
translate h EpdFindPos {खेल में स्थान खोजें}
translate h EpdAnalPosition {पदों का विश्लेषण करें...}
translate h EpdStripOpcodes {स्ट्रिप ऑपकोड...}
translate h EpdAnnotateTime {प्रति स्थिति सेकंड}
translate h EpdCountBestMoves {सर्वोत्तम चालें गिनें}
translate h EpdSaveLog {फ़ाइल में परिणाम सहेजें}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate h EpdAnalysisTitle {ईपीडी विश्लेषण}
translate h EpdAnalysisRunning {एक अन्य ईपीडी विश्लेषण पहले से ही चल रहा है।}
translate h EpdAnalysisMinTime {विश्लेषण का समय कम से कम 1 सेकंड होना चाहिए।}
translate h EpdAnalysisStartFailed {विश्लेषण इंजन प्रारंभ करने में विफल: %s}
translate h EpdAnalysisError {ईपीडी विश्लेषण त्रुटि: %s}
translate h EpdAnalysisStopped {विश्लेषण बंद हो गया.}
translate h EpdAnalysisStopping {रुकना...}
translate h EpdEngineNotStarted {इंजन ने खोज शुरू नहीं की}
translate h EpdEngineNoResult {इंजन ने कोई परिणाम नहीं दिया}
translate h EpdSearchAlreadyRunning {एक खोज पहले से ही चल रही है}
translate h EpdNoEngineConfigured {कोई इंजन कॉन्फ़िगर नहीं है}
translate h EpdOnlyUci {केवल यूसीआई इंजन समर्थित हैं}
translate h EpdEngineDisconnected {इंजन डिस्कनेक्ट हो गया}
translate h EpdEngineNoAnswer {इंजन ने उत्तर नहीं दिया}
translate h EpdDontSave {सहेजें मत}
translate h EpdReadOnly {केवल पढ़ने के लिए}
translate h EpdAltered {बदल}
translate h EpdNoMoves {कोई चाल नहीं}
translate h positions {पदों}
translate h EpdDeleteRow {पंक्ति को हटाएं}
translate h EpdCloseWarning {यह EPD फ़ाइल बदल दी गई है.\nक्या आप इसे सहेजना चाहते हैं?}
translate h EpdDeletePosition {स्थिति हटाएँ}
translate h EpdCopyRecord {रिकॉर्ड कॉपी करें}
translate h EpdPasteRecord {रिकार्ड चिपकाएँ}

# Tools menu:
menuText h Tools "औजार" 0
menuText h ToolsConfigureEngines "इंजन कॉन्फ़िगर करें" 10 {इंजनों का कॉन्फ़िगरेशन प्रबंधित करें}
menuText h ToolsEngineWindow "इंजन विंडो..." 0 {शतरंज इंजन विंडो खोलें}
menuText h ToolsCross "क्रॉसटेबल" 0 {इस गेम के लिए टूर्नामेंट क्रॉसटेबल दिखाएं}
menuText h ToolsFilterGraph "रिले. फ़िल्टर ग्राफ़" 12 {सापेक्ष मानों के लिए फ़िल्टर ग्राफ़ विंडो खोलें/बंद करें}
menuText h ToolsAbsFilterGraph "पेट. फ़िल्टर ग्राफ़" 7 {निरपेक्ष मानों के लिए फ़िल्टर ग्राफ़ विंडो खोलें/बंद करें}
menuText h ToolsOpReport "प्रारंभिक रिपोर्ट" 0 {वर्तमान स्थिति के लिए एक प्रारंभिक रिपोर्ट तैयार करें}
menuText h ToolsOpenBaseAsTree "वृक्ष के रूप में खुला आधार..." 0   {एक आधार खोलें और इसे ट्री विंडो में उपयोग करें}
menuText h ToolsOpenRecentBaseAsTree "हालिया आधार को पेड़ के रूप में खोलें" 0   {एक हालिया आधार खोलें और इसे ट्री विंडो में उपयोग करें}
menuText h ToolsTracker "टुकड़ा ट्रैकर"  6 {पीस ट्रैकर विंडो खोलें}
menuText h ToolsTraining "प्रशिक्षण"  0 {प्रशिक्षण उपकरण (रणनीति, उद्घाटन,...)}
menuText h ToolsPlayVsEngine "प्ले बनाम इंजन"  0 {शतरंज इंजन के विरुद्ध एक खेल खेलें}
menuText h ToolsTrainOpenings "उद्घाटन"  0 {प्रदर्शनों की सूची के साथ प्रशिक्षण लें}
menuText h ToolsTrainTactics "युक्ति"  0 {रणनीति हल करें}
menuText h ToolsTrainFindBestMove "सर्वोत्तम चाल खोजें"  0 {सर्वोत्तम चाल खोजें}
menuText h ToolsTrainFics "FICS पर खेलें"  0 {freechess.org पर खेलें}
menuText h ToolsEngineTournament "इंजन टूर्नामेंट"  0 {शतरंज इंजनों के बीच एक टूर्नामेंट शुरू करें}
menuText h ToolsTimeAnalysis "समय विश्लेषण" 0 {वर्तमान गेम के लिए घड़ी का समय ग्राफ़ दिखाएँ}
menuText h ToolsBookTuning "पुस्तक ट्यूनिंग" 0 {पुस्तक ट्यूनिंग}
menuText h ToolsCtgConvert "CTG को OBR में बदलें..." 0 {ChessBase CTG पुस्तक को ओपनबुक रिच (.obr) पुस्तक में परिवर्तित करें}
menuText h ToolsOpeningBuilder "बिल्डर खोल रहा है..." 0 {खुले खेल में, बोर्ड की स्थिति से, अध्ययन के लिए प्रदर्शनों की सूची जोड़ें}
menuText h ToolsRapidAnnotate "स्कोर ग्राफ़ से एनोटेट करें" 0 {वर्तमान गेम में इंजन स्कोर ग्राफ़ के मूल्यांकन और एनोटेशन लिखें (Ctrl+Shift+A)}
menuText h ToolsDownloadTWIC "TWIC गेम्स डाउनलोड करें" 0 {नवीनतम द वीक इन चेस (TWIC) गेम डाउनलोड करें}
menuText h ToolsConnectHardware "हार्डवेयर कनेक्ट करें" 8 {बाहरी हार्डवेयर कनेक्ट करें}

menuText h ToolsPInfo "खिलाड़ी की जानकारी"  0 \
  {प्लेयर सूचना विंडो खोलें/अपडेट करें}
menuText h ToolsPlayerReport "प्लेयर रिपोर्ट..." 3 \
  {एक खिलाड़ी रिपोर्ट तैयार करें}
menuText h ToolsRating "रेटिंग ग्राफ़" 0 \
  {वर्तमान गेम खिलाड़ियों के रेटिंग इतिहास का ग्राफ़ बनाएं}
menuText h ToolsExpCurrent "वर्तमान गेम निर्यात करें" 8 \
  {वर्तमान गेम को टेक्स्ट फ़ाइल में लिखें}
menuText h ToolsExpCurrentPGN "गेम को पीजीएन फ़ाइल में निर्यात करें..." 15 \
  {वर्तमान गेम को पीजीएन फ़ाइल में लिखें}
menuText h ToolsExpCurrentHTML "गेम को HTML फ़ाइल में निर्यात करें..." 15 \
  {वर्तमान गेम को HTML फ़ाइल में लिखें}
menuText h ToolsExpCurrentHTMLJS "गेम को HTML और JavaScript फ़ाइल में निर्यात करें..." 15 {वर्तमान गेम को HTML और जावास्क्रिप्ट फ़ाइल में लिखें}
menuText h ToolsExpCurrentRTF "गेम को आरटीएफ फ़ाइल में निर्यात करें..." 15 \
  {टिप्पणी स्वरूपण को संरक्षित करते हुए वर्तमान गेम को आरटीएफ फ़ाइल में लिखें}
menuText h ToolsExpFilter "सभी फ़िल्टर गेम निर्यात करें" 1 \
  {सभी फ़िल्टर किए गए गेम को एक टेक्स्ट फ़ाइल में लिखें}
menuText h ToolsExpFilterPGN "PGN फ़ाइल में फ़िल्टर निर्यात करें..." 17 \
  {सभी फ़िल्टर किए गए गेम को PGN फ़ाइल में लिखें}
menuText h ToolsExpFilterHTML "फ़िल्टर को HTML फ़ाइल में निर्यात करें..." 17 \
  {सभी फ़िल्टर किए गए गेम को HTML फ़ाइल में लिखें}
menuText h ToolsExpFilterHTMLJS "HTML और JavaScript फ़ाइल में फ़िल्टर निर्यात करें..." 17 {सभी फ़िल्टर किए गए गेम को HTML और जावास्क्रिप्ट फ़ाइल में लिखें}
menuText h ToolsExpFilterRTF "आरटीएफ फ़ाइल में फ़िल्टर निर्यात करें..." 17 \
  {टिप्पणी स्वरूपण को संरक्षित करते हुए सभी फ़िल्टर किए गए गेम को आरटीएफ फ़ाइल में लिखें}
menuText h ToolsExpFilterCB "चेसबेस पर फ़िल्टर निर्यात करें..." 17 \
  {सभी फ़िल्टर किए गए गेम को एक नए ChessBase डेटाबेस में लिखें}
menuText h ToolsImportOne "एक पीजीएन गेम आयात करें..." 0 \
  {पीजीएन टेक्स्ट से गेम आयात करें}
menuText h ToolsImportFile "पीजीएन फ़ाइलों से गेम आयात करें..." 7 {पीजीएन फ़ाइल(फ़ाइलों) से गेम आयात करें}
menuText h ToolsImportExportFolder "डेटाबेस का एक फ़ोल्डर आयात/निर्यात करें..." 0 \
  {प्रत्येक PGN और ChessBase फ़ाइल को एक फ़ोल्डर में एक Scid डेटाबेस में बदलें, या प्रत्येक Scid डेटाबेस को एक ChessBase में बदलें}
menuText h DbImportLumbra "लुम्ब्रा गीगाबेस आयात करें" 7 {लुम्ब्रा के गीगाबेस को एक नए या खुले डेटाबेस में आयात करें, इसमें पहले से मौजूद गेम को छोड़ दें}
menuText h DbImportAjedrezCorr "एजेड्रेज़ पत्राचार आयात करें" 8 {Ajedrez डेटा पत्राचार गेम को पहले से मौजूद गेम को छोड़कर, एक नए या खुले डेटाबेस में डाउनलोड करें}
menuText h DbImportAjedrezOTB "एजेड्रेज़ ओटीबी आयात करें" 16 {Ajedrez डेटा ओवर-द-बोर्ड गेम को एक नए या खुले डेटाबेस में डाउनलोड करें, पहले से मौजूद गेम को छोड़ दें}
menuText h DbImportMillionBase "मिलियनबेस आयात करें" 7 {पहले से मौजूद गेम्स को छोड़कर, MillionBase 3.45 को एक नए या खुले डेटाबेस में डाउनलोड करें}
menuText h ToolsDownloadManager "अधःभारण प्रबंधक..." 0 {इंजन, क्लाउड इंजन, डेटाबेस और अध्ययन डाउनलोड करें}
menuText h FileImportRTF "आरटीएफ गेम आयात करें..." 0 \
  {Import a game from an RTF file created by scidCommunity}
menuText h ToolsStartEngine1 "इंजन प्रारंभ करें 1" 13  {इंजन प्रारंभ करें 1}
menuText h ToolsStartEngine2 "इंजन 2 प्रारंभ करें" 13  {इंजन 2 प्रारंभ करें}
menuText h ToolsCaptureBoard "वर्तमान बोर्ड कैप्चर करें..." 5  {वर्तमान बोर्ड को एक छवि के रूप में सहेजें।}

# Play menu
menuText h Play "खेल" 0
menuText h LichessPuzzles "लाइकेस पहेलियाँ" 0 {लाइकेस पहेलियों को अंतःक्रियात्मक रूप से हल करें}
menuText h Woodpecker "कठफोड़वा विधि" 0 {चक्रों में प्रशिक्षण की रणनीति: एक ही सेट, हर बार तेज़}

# --- Correspondence Chess
menuText h CCResign "इस्तीफ़ा देना" 1 {इस्तीफा दें (ईमेल के माध्यम से नहीं)}
menuText h CCClaimDraw "दावा ड्रा" 6 {स्थानांतरण भेजें और ड्रा का दावा करें (ईमेल के माध्यम से नहीं)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText h Options "विकल्प" 0
menuText h OptionsBoardGraphics "वर्ग..." 0 {वर्गों के लिए बनावट चुनें}
translate h OptionsBGW {वर्गों के लिए बनावट का चयन करें}
translate h OptionsBoardGraphicsText {सफ़ेद और काले वर्गों के लिए ग्राफ़िक फ़ाइलें चुनें:}
menuText h OptionsBoardNames "मेरे खिलाड़ियों के नाम..." 0 {मेरे खिलाड़ियों के नाम संपादित करें}
menuText h OptionsExport "निर्यात" 0 {टेक्स्ट निर्यात विकल्प बदलें}
menuText h OptionsExportPGNText "पीजीएन फ़ाइल पाठ" 0
menuText h OptionsExportHTMLText "HTML फ़ाइल पाठ" 0
menuText h OptionsFonts "फ़ॉन्ट्स" 0 {फ़ॉन्ट बदलें}
menuText h OptionsFontsRegular "नियमित" 0 {नियमित फ़ॉन्ट बदलें}
menuText h OptionsFontsMenu "मेनू" 0 {मेनू फ़ॉन्ट बदलें}
menuText h OptionsFontsSmall "छोटा" 0 {छोटा फ़ॉन्ट बदलें}
menuText h OptionsFontsTiny "छोटा" 0 {छोटा फ़ॉन्ट बदलें}
menuText h OptionsFontsFixed "तय" 0 {निश्चित-चौड़ाई वाला फ़ॉन्ट बदलें}
menuText h OptionsGInfo "खेल सूचना" 0 {खेल सूचना विकल्प}
menuText h OptionsLanguage "भाषा" 0 {मेनू भाषा चुनें}
menuText h OptionsMovesTranslatePieces "टुकड़ों का अनुवाद करें" 0 {टुकड़ों के पहले अक्षर का अनुवाद करें}
menuText h OptionsMovesHighlightLastMove "अंतिम चाल को हाइलाइट करें" 0 {अंतिम चाल को हाइलाइट करें}
menuText h OptionsMovesHighlightLastMoveDisplay "स्क्वायर दिखाएँ" 0 {अंतिम चाल हाइलाइट प्रदर्शित करें}
menuText h OptionsMovesHighlightLastMoveWidth "चौड़ाई" 0 {लाइन की मोटाई}
menuText h OptionsMovesHighlightLastMoveColor "रंग" 0 {रेखा का रंग}
menuText h OptionsMovesHighlightLastMoveArrow "तीर दिखाओ" 0 {हाइलाइट के साथ एक तीर दिखाएँ}
menuText h OptionsMovesHighlightLastMoveNag "एनोटेशन प्रतीक दिखाएँ" 0
menuText h OptionsMovesHighlightLastMoveEval "मूल्यांकन चिह्न दिखाएँ" 0
menuText h OptionsMoves "चालें" 0 {प्रवेश विकल्प ले जाएँ}
menuText h OptionsGamelist "खेल सूची" 0 {खेल सूची विकल्प}
menuText h OptionsMovesAnimate "एनिमेशन समय" 1 \
  {चालों को चेतन करने के लिए उपयोग किए जाने वाले समय की मात्रा निर्धारित करें}
menuText h OptionsMovesDelay "ऑटोप्ले समय विलंब..." 1 \
  {ऑटोप्ले मोड के लिए समय विलंब निर्धारित करें}
menuText h OptionsMovesCoord "समन्वय चाल प्रविष्टि" 0 \
  {समन्वय-शैली चाल प्रविष्टि स्वीकार करें (उदाहरण के लिए "g1f3")}
menuText h OptionsMovesSuggest "सुझाई गई चालें दिखाएँ" 0 \
  {स्थानांतरण सुझाव चालू/बंद करें}
menuText h OptionsShowVarPopup "विविधता विंडो दिखाएँ" 0 {विविधता विंडो का प्रदर्शन चालू/बंद करें}
menuText h OptionsRepetitionAlert "दोहराव अलर्ट" 0 {बार-बार पद की घोषणा कैसे करें}
menuText h OptionsRepetitionOff "बंद" 0 {दोहराव की घोषणा न करें}
menuText h OptionsRepetitionBanner "बैनर" 0 {एक गैर-अवरोधक बैनर दिखाएँ जो अपने आप फीका पड़ जाए}
menuText h OptionsRepetitionDialog "पॉप-अप संवाद" 0 {एक मॉडल संवाद दिखाएँ जिसे ख़ारिज किया जाना चाहिए}
translate h RepetitionTwice {2 गुना पुनरावृत्ति}
translate h RepetitionThreefold {ड्रा - 3 गुना दोहराव}
menuText h OptionsMovesSpace "चाल संख्या के बाद रिक्त स्थान जोड़ें" 0 {चाल संख्या के बाद रिक्त स्थान जोड़ें}
menuText h OptionsMovesEngineMoveNumbers "इंजन विंडो में नंबरों को स्थानांतरित करें" 0 {इंजन विंडो की तर्ज पर चाल संख्याएँ दिखाएँ}
menuText h OptionsMovesLichess "एनोटेशन के लिए लाइकेस/चेसबेस प्रारूप" 0 {वर्गाकार मार्करों और तीरों के लिए लाइकेस/चेसबेस प्रारूप का उपयोग करें}
menuText h OptionsMovesKey "कीबोर्ड समापन" 0 \
  {कुंजीपटल चाल स्वत: पूर्णता को चालू/बंद करें}
menuText h OptionsMovesShowVarArrows "विविधताओं के लिए तीर दिखाएँ" 0 {विविधताओं में चाल दिखाने वाले तीरों को चालू/बंद करें}
menuText h OptionsMovesShowEngineVariationArrows "इंजन विविधताओं के लिए तीर दिखाएँ" 0 {मल्टीपीवी मोड में इंजन वेरिएशन लाइनें दिखाने वाले तीरों को चालू/बंद करें}
menuText h OptionsMovesGlossOfDanger "रंग कोडित खतरे की चमक" 0 {खतरे के रंग कोडित चमक को चालू/बंद करें}
translate h OptionsGlistWheelRows {पंक्तियाँ प्रति पहिया पायदान}
translate h OptionsMovesTreeDepth {डिफ़ॉल्ट ट्री विंडो चाल गहराई}
translate h OptionsMovesEnginePvLength {इंजन पीवी डिस्प्ले लंबाई}
translate h OptionsMovesEngineHistory {इंजन खोज इतिहास दिखाएँ}
menuText h OptionsNumbers "संख्या स्वरूप" 0 {संख्या प्रारूप का चयन करें}
menuText h OptionsTheme "विषय" 0 {इंटरफ़ेस का स्वरूप बदलें}
menuText h OptionsWindows "खिड़कियाँ" 0 {विंडो विकल्प}
menuText h OptionsSounds "ध्वनि" 2 {चाल घोषणा ध्वनियाँ कॉन्फ़िगर करें}
menuText h OptionsResources "संसाधन..." 0 {संसाधन फ़ाइलें और फ़ोल्डर चुनें}
menuText h OptionsWindowsDock "डॉक खिड़कियाँ" 0 {डॉक विंडोज़ (पुनः आरंभ करने की आवश्यकता है)}
menuText h OptionsQuickFindBar "त्वरित खोज बार दिखाएँ" 5 {मुख्य विंडो के शीर्ष पर त्वरित खोज खोज बार दिखाएँ या छिपाएँ}
menuText h OptionsWindowsSaveLayout "लेआउट सहेजें" 0 {लेआउट सहेजें}
menuText h OptionsWindowsRestoreLayout "लेआउट पुनर्स्थापित करें" 0 {लेआउट पुनर्स्थापित करें}
menuText h OptionsResetGeometry "विंडो ज्योमेट्री रीसेट करें" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText h OptionsLayoutDefault "1 (डिफ़ॉल्ट)" 0
menuText h OptionsWindowsShowGameInfo "खेल की जानकारी दिखाएँ" 0 {खेल की जानकारी दिखाएँ}
menuText h OptionsWindowsAutoLoadLayout "पहला लेआउट स्वतः लोड करें" 0 {स्टार्टअप पर पहला लेआउट ऑटो लोड करें}
menuText h OptionsECO "ईसीओ फ़ाइल" 7 {ईसीओ वर्गीकरण फ़ाइल लोड करें}
menuText h OptionsSpell "वर्तनी जांच फ़ाइल" 11 \
  {स्किड स्पेलचेक फ़ाइल लोड करें}
menuText h OptionsTable "टेबलबेस निर्देशिका" 10 \
  {एक टेबलबेस फ़ाइल चुनें; इसकी निर्देशिका के सभी टेबलबेस का उपयोग किया जाएगा}
menuText h OptionsRecent "हाल की फ़ाइलें" 0 {फ़ाइल मेनू में प्रदर्शित नवीनतम फ़ाइलों की संख्या बदलें}
menuText h OptionsBooksDir "पुस्तकें निर्देशिका" 0 {प्रारंभिक पुस्तकें निर्देशिका सेट करता है}
menuText h OptionsTacticsBasesDir "आधार निर्देशिका" 0 {रणनीति (प्रशिक्षण) आधार निर्देशिका सेट करता है}
menuText h OptionsPhotosDir "फ़ोटो निर्देशिका" 0 {फ़ोटो आधार निर्देशिका सेट करता है}
menuText h OptionsThemeDir "थीम फ़ाइल"  0 {GUI थीम पैकेज फ़ाइल लोड करें}
translate h OptionsThemeOmarchy {Omarchy थीम का पालन करें}
menuText h OptionsSave "विकल्प सहेजें" 0 "Save all settable options to the file $::optionsFile"
menuText h OptionsAutoSave "बाहर निकलने पर ऑटो-सेव विकल्प" 0 \
  {स्किड से बाहर निकलने पर सभी विकल्प स्वतः सहेजें}

# Help menu:
menuText h Help "मदद" 0
menuText h HelpContents "अंतर्वस्तु" 0 {सहायता सामग्री पृष्ठ दिखाएँ}
menuText h HelpIndex "अनुक्रमणिका" 0 {सहायता सूचकांक पृष्ठ दिखाएँ}
menuText h HelpGuide "त्वरित मार्गदर्शिका" 0 {त्वरित मार्गदर्शिका सहायता पृष्ठ दिखाएँ}
menuText h HelpHints "संकेत" 0 {संकेत सहायता पृष्ठ दिखाएँ}
menuText h HelpContact "संपर्क सूचना" 1 {संपर्क जानकारी सहायता पृष्ठ दिखाएँ}
menuText h HelpTip "दिन की सर्वश्रेष्ठ टिप" 0 {एक उपयोगी स्किड युक्ति दिखाएँ}
menuText h HelpStartup "स्टार्टअप विंडो" 0 {स्टार्टअप विंडो दिखाएँ}
menuText h HelpAbout "के बारे में" 0 {स्किडकम्युनिटी के बारे में जानकारी}
menuText h UpdateCheck "अद्यतन के लिए जाँच" 0 {स्किडकम्युनिटी के नए संस्करण की जाँच करें}
translate h UpdateChecking "अपडेट के लिए जांच कर रहा है..."
translate h UpdateUpToDate "आप स्किडकम्युनिटी (%s) का नवीनतम संस्करण चला रहे हैं।"
translate h UpdateAvailable "स्किडकम्युनिटी का एक नया संस्करण उपलब्ध है: %s\n\nआप वर्तमान में %s चला रहे हैं।"
translate h UpdateDownloadInstall "डाउनलोड करें और इंस्टॉल करें"
translate h UpdateViewRelease "देखें निर्गमन टिप्पणी"
translate h UpdateNotNow "अभी नहीं"
translate h UpdateCheckFailed "स्किडकम्युनिटी अपडेट की जांच नहीं कर सका। अपने इंटरनेट कनेक्शन की जाँच करें और पुन: प्रयास करें।"
translate h UpdateInstallConfirm "स्किडकम्युनिटी %s डाउनलोड और इंस्टॉल किया जाएगा।\n\nscidCmunity डाउनलोड खत्म होने पर बंद हो जाएगा, फिर इंस्टॉलर चलाएं।"
translate h UpdateDownloading "स्किडकम्युनिटी डाउनलोड हो रहा है %s..."
translate h UpdateDownloaded "डाउनलोड किया गया %s"
translate h UpdateDownloadFailed "अद्यतन डाउनलोड करना विफल रहा. कृपया बाद में पुन: प्रयास करें।"

# Toolbar tooltips:
menuText h RotateBoard "बोर्ड घुमाएँ" 0 {बोर्ड घुमाएँ}

# Game info box popup menu:
menuText h GInfoHideNext "अगला कदम छिपाएँ" 0
menuText h GInfoMaterial "भौतिक मूल्य दिखाएँ" 0
menuText h GInfoFEN "FEN दिखाएँ" 5
menuText h GInfoMarks "रंगीन वर्ग और तीर दिखाएँ" 5
menuText h GInfoWrap "लंबी लाइनें लपेटें" 0
menuText h GInfoFullComment "पूर्ण टिप्पणी दिखाएँ" 10
menuText h GInfoPhotos "तस्वीरें दिखाएँ" 5
menuText h GInfoTBNothing "टेबलबेस: कुछ नहीं" 12
menuText h GInfoTBResult "टेबलबेस: केवल परिणाम" 12
menuText h GInfoTBAll "टेबलबेस: परिणाम और सर्वोत्तम चालें" 19
menuText h GInfoDelete "(अन)इस गेम को हटाएं" 4
menuText h GInfoMark "(अन)इस गेम को चिह्नित करें" 4
menuText h GInfoInformant "मुखबिर मान कॉन्फ़िगर करें" 0

# General buttons:
translate h QuickFindShortcutHint {Ctrl+K}
translate h QuickFindCatAll {सभी}
translate h QuickFindCatCmd {आदेश}
translate h QuickFindCatWin {खिड़कियाँ}
translate h QuickFindCatDb {डेटाबेस}
translate h QuickFindCatChess {खेल और ईसीओ}
translate h QuickFindCatPlay {खेलें और इंजन}
translate h QuickFindCatPref {प्राथमिकताएँ}
translate h QuickFindCatHelp {मदद}
translate h QuickFindSecCmd {आदेश और मेनू}
translate h QuickFindSecWin {खिड़कियाँ और शीशे}
translate h QuickFindSecDb {डेटाबेस, फ़ाइलें और बुकमार्क}
translate h QuickFindSecChess {खेल, खिलाड़ी और उद्घाटन (ईसीओ)}
translate h QuickFindSecPlay {इंजन, खेल और प्रशिक्षण}
translate h QuickFindSecPref {प्राथमिकताएँ}
translate h QuickFindSecHelp {मदद}
translate h QuickFindPrefixCmd {> आदेश}
translate h QuickFindPrefixWin {जीतो: खिड़कियाँ}
translate h QuickFindPrefixDb {डीबी: डेटाबेस}
translate h QuickFindPrefixEco {इको: उद्घाटन}
translate h QuickFindPrefixPlayer {खिलाड़ी: खिलाड़ी}
translate h QuickFindPrefixGame {खेल: खेल}
translate h QuickFindPrefixEng {इंजी: इंजन}
translate h QuickFindPrefixPref {प्रीफ़: प्राथमिकताएँ}
translate h QuickFindPrefixHelp {? मदद}
translate h QuickFindViewList {सूची}
translate h QuickFindViewGrid {ग्रिड}
translate h QuickFindShowMore {और दिखाएँ (+%d)}
translate h QuickFindShowLess {कम दिखाओ}
translate h QuickFindSuggested {सुझाव दिया}
translate h QuickFindScopedPrefixes {स्कोप्ड उपसर्ग}
translate h QuickFindRecentSearches {हाल की खोजें}
translate h QuickFindClearHistory {स्पष्ट}
translate h QuickFindNoHistory {कोई हालिया खोज नहीं}
translate h QuickFindNoResults {कोई मेल खाने वाला आइटम नहीं}
translate h QuickFindCountAll {%d परिणाम}
translate h QuickFindCountTop {शीर्ष %d का %d}
translate h QuickFindEmptyHint {कोई मेल नहीं मिले। कोई अन्य कीवर्ड आज़माएँ या श्रेणी बदलें।}
translate h QuickFindFooterHint {↑↓ नेविगेट करें · ओपन दर्ज करें · टैब फ़िल्टर · ईएससी बंद करें}
translate h QuickFindBadgeOpen {खुला}
translate h QuickFindFocusWindow {फोकस या दिखाओ}
translate h QuickFindOpenWindow {खुली खिड़की}
translate h QuickFindActive {सक्रिय}
translate h QuickFindSearchGamesFmt {वर्तमान डेटाबेस में गेम खोजें: %s}
translate h QuickFindSearchGamesSub {वर्तमान डेटाबेस को फ़िल्टर करें और गेम सूची खोलें}
translate h QuickFindUciEngine {यूसीआई इंजन · विश्लेषण प्रारंभ करें}
translate h QuickFindReasonPlayMode {प्ले मोड}
translate h QuickFindReasonNotRunning {नहीं चल रहा है}
translate h QuickFindReasonClipbase {क्लिपबेस}
translate h QuickFindReasonReadOnly {केवल पढ़ने के लिए}
translate h QuickFindReasonNoGame {कोई गेम लोड नहीं किया गया}
translate h QuickFindReasonEmptyDb {खाली डेटाबेस}
translate h QuickFindReasonUnavailable {अनुपलब्ध}

translate h LichessOpenExplore {लाइकेस ओपनएक्सप्लोर}
translate h LichessTitle {लाइकेस ओपनिंग एक्सप्लोरर}
translate h LichessApiTokenReq {लाइकेस एपीआई टोकन (आवश्यक):}
translate h LichessDatabase {डेटाबेस:}
translate h LichessMasters {मास्टर्स}
translate h LichessGames {लाइकेस गेम्स}
translate h LichessPlayer {खिलाड़ी}
translate h LichessNumMoves {चालों की संख्या:}
translate h LichessTopGames {शीर्ष खेल:}
translate h LichessRecentGames {हाल के खेल:}
translate h LichessSinceYear {वर्ष से:}
translate h LichessUntilYear {वर्ष तक:}
translate h LichessSinceMonth {चूँकि (YYYY-MM):}
translate h LichessUntilMonth {जब तक (YYYY-MM):}
translate h LichessTimeControls {समय नियंत्रण}
translate h LichessRatingGroups {रेटिंग समूह}
translate h LichessPlayerName {प्लेयर उपयोगकर्ता नाम:}
translate h LichessPlayerColor {प्लेयर का रंग:}
translate h LichessWhite {सफ़ेद}
translate h LichessBlack {काला}
translate h LichessGameModes {खेल के अंदाज़ में}
translate h LichessRated {रेटेड}
translate h LichessCasual {अनौपचारिक}
translate h LichessTokenRequired {एक लिचेस एपीआई टोकन की आवश्यकता है।\n\nमार्च 2026 तक, लिचेस को ओपनिंग एक्सप्लोरर तक पहुंचने के लिए एक एपीआई टोकन की आवश्यकता है। कृपया ऊपर दिए गए "Lichess API टोकन" फ़ील्ड में अपना टोकन दर्ज करें।\n\nआप यहां एक टोकन बना सकते हैं: https://lichess.org/account/oauth/token}
translate h LichessPlayerRequired {कृपया प्लेयर डेटाबेस के लिए एक लिचेस उपयोगकर्ता नाम दर्ज करें।}
translate h LichessQuerying {लाइकेस ओपनिंग एक्सप्लोरर के बारे में पूछताछ की जा रही है...}
translate h LichessFailedQuery {लाइकेस ओपनिंग एक्सप्लोरर से पूछताछ करने में विफल:\n%s}
translate h LichessPositionNotFound {%s डेटाबेस में स्थिति नहीं मिली.\n\nएपीआई लौटाया गया:\n%s}
translate h LichessResultsTitle {लाइकेस ओपनिंग एक्सप्लोरर - %s डेटाबेस}
translate h LichessSummaryInfo {कुल: %s गेम्स |  व्हाइट की जीत: %s (%s%%) |  ड्रा: %s (%s%%) |  ब्लैक की जीत: %s (%s%%)}
translate h LichessNoGamesFound {इस पद के लिए कोई गेम नहीं मिला.}
translate h LichessMoves {चालें:}
translate h LichessColMove {कदम}
translate h LichessColWhite {सफ़ेद}
translate h LichessColDraws {ड्रॉ}
translate h LichessColBlack {काला}
translate h LichessColTotal {कुल}
translate h LichessColWinPct {जीतना%}
translate h LichessColAvgRating {औसत रेटिंग}
translate h LichessColECO {ECO}
translate h LichessColOpening {प्रारंभिक}
translate h LichessTopGamesTitle {शीर्ष खेल:}
translate h LichessRecentGamesTitle {हाल के खेल:}
translate h LichessColWinner {विजेता}
translate h LichessColWhiteRating {डब्ल्यू रेटिंग}
translate h LichessColBlackRating {बी.रेटिंग}
translate h LichessColDate {तारीख}
translate h LichessLoadGameConfirm {गेम %s बनाम %s (आईडी: %s) को क्लिपबेस में लोड करें?}
translate h LichessLoadGameTitle {खेल लोड करें}
translate h LichessFetchGameFailed {गेम %s लाने में विफल:\n%s}
translate h LichessGameNotFound {गेम %s लिचेस पर नहीं मिला।}
translate h LichessImportFailed {गेम आयात करने में विफल:\n%s}
translate h LichessGameLoaded {गेम सफलतापूर्वक क्लिपबेस में लोड हो गया।}

# Lichess Puzzles
translate h LichessPuzzlesTitle {लाइकेस पहेलियाँ}
translate h LichessPuzzlesDailyTitle {दैनिक पहेली}
translate h LichessPuzzlesQuerying {लाइकेस पहेलियां पूछी जा रही हैं...}
translate h LichessPuzzlesFailed {लाइकेस पहेलियाँ क्वेरी करने में विफल:\n%s}
translate h LichessPuzzlesParseError {पहेली डेटा को पार्स करने में विफल}
translate h LichessPuzzlesLoadError {पहेली स्थिति लोड करने में विफल}
translate h LichessPuzzlesSolve {आपकी बारी! सर्वोत्तम चाल खोजें.}
translate h LichessPuzzlesCorrect {अच्छा कदम!}
translate h LichessPuzzlesWrong {यह कदम नहीं है - कुछ और प्रयास करें।}
translate h LichessPuzzlesBestMove {सर्वोत्तम कदम!  जाता रहना...}
translate h LichessPuzzlesSolved {पहेली सुलझ गई! बधाई हो!}
translate h LichessPuzzlesPlaying {पहेली सुलझा रहा हूँ...}
translate h LichessPuzzlesStop {रुकना}
translate h LichessPuzzlesNew {नई पहेली}
translate h LichessPuzzlesHint {एक संकेत प्राप्त करें}
translate h LichessPuzzlesViewSolution {समाधान देखें}
translate h LichessPuzzlesHintMsg {%s पर अंश देखें.}
translate h LichessPuzzlesSolutionMsg {समाधान:\n%s}
translate h LichessPuzzlesDifficulty {कठिनाई:}
translate h LichessPuzzlesDiffEasiest {सबसे आसान}
translate h LichessPuzzlesDiffEasier {आसान}
translate h LichessPuzzlesDiffNormal {समान्य}
translate h LichessPuzzlesDiffHarder {कठिन}
translate h LichessPuzzlesDiffHardest {सबसे कठिन}
translate h LichessPuzzlesColor {इस प्रकार खेलें:}
translate h LichessPuzzlesNextColor {अगला पहेली रंग:}
translate h LichessPuzzlesSideToMove {स्थानांतरित करने के लिए पक्ष}
translate h LichessPuzzlesSolvedTitle {पहेली सुलझ गई!}
translate h LichessPuzzlesTheme {विषय:}
translate h LichessPuzzlesMix {स्वास्थ्यवर्धक मिश्रण}
translate h LichessPuzzlesId {पहेली आईडी}
translate h LichessPuzzlesPlays {नाटकों}
translate h LichessPuzzlesThemes {विषय-वस्तु}
translate h LichessPuzzlesPerf {प्रकार}
translate h LichessPuzzlesClock {घड़ी}
translate h LichessPuzzlesRated {रेटेड}
translate h LichessPuzzlesGame {खेल}
translate h LichessPuzzlesNoNew {इन सेटिंग्स के लिए कोई नई पहेली नहीं मिली।\n\nथीम, कठिनाई या पहेली का रंग बदलने का प्रयास करें।}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate h ObuilderTitle {ओपनिंग बिल्डर}
translate h ObuilderIntro {खुले खेल में, बोर्ड की स्थिति से, अध्ययन के लिए आवश्यक पंक्तियाँ जोड़ता है। खेलों का एक डेटाबेस चालें बताता है: मजबूत खिलाड़ी वे हैं जिन्हें आप चुनते हैं, प्रतिद्वंद्वी वे हैं जिनसे आपसे मिलने की संभावना है। Lichess क्लाउड के इंजन मूल्यांकन उनकी जांच करते हैं और निर्णय लेते हैं कि प्रत्येक पंक्ति कहां समाप्त होती है। खेल में पहले से मौजूद चालें बनी रहती हैं।}
translate h ObuilderRepertoire {प्रदर्शनों की सूची}
translate h ObuilderLevel {कवरेज}
translate h ObuilderLevelTip {फ़ाइल प्रतिद्वंद्वी के कितने उत्तरों को कवर करती है. यह आपकी चालें नहीं चुनता: आपके विरोधियों की औसत एलो और शैली चुनती है। त्वरित तैयारी: खेल से पहले देखने के लिए कुछ पंक्तियाँ। क्लब: उत्तर सबसे अधिक बार मिले। टूर्नामेंट: अध्ययन करने और खेलने के लिए एक फ़ाइल। विश्वकोश: दुर्लभ उत्तर भी। प्रत्येक विकल्प उन्नत फ़ील्ड भरता है।}
translate h ObuilderLevelDesc_quick {खेल से पहले देखने के लिए केवल मुख्य उत्तर: %s लाइनों तक, %s गहराई तक चलता है}
translate h ObuilderLevelDesc_club {आपको सबसे अधिक बार उत्तर मिलेंगे: %s पंक्तियों तक, %s गहराई तक चलती है}
translate h ObuilderLevelDesc_tournament {इसके अलावा कम आम उत्तर, ताकि कुछ प्रतिद्वंद्वी आपको आश्चर्यचकित कर सकें: %s लाइनों तक, %s गहराई तक चलता है}
translate h ObuilderLevelDesc_encyclopedic {लगभग सब कुछ जो खेला जाता है, दुर्लभ उत्तर भी: %s पंक्तियों तक, %s गहराई तक चलता है}
translate h ObuilderLevel_quick {त्वरित तैयारी}
translate h ObuilderLevel_club {क्लब}
translate h ObuilderLevel_tournament {टूर्नामेंट}
translate h ObuilderLevel_encyclopedic {विश्वकोश}
translate h ObuilderCustom {रिवाज़}
translate h ObuilderOppElo {आपके विरोधियों का औसत एलो}
translate h ObuilderOppEloHelp {क्या आप मजबूत खिलाड़ियों से भी मिलेंगे? कवरेज बढ़ाएँ, एलो नहीं।}
translate h ObuilderOppEloTip {आपके द्वारा अपेक्षित विरोधियों की औसत रेटिंग: एक घटना के लिए, उस घटना की; अन्यथा आपके पिछले वर्ष के विरोधियों की। यह दोनों पक्षों का फैसला करता है. उनके उत्तरों को 200 अंकों के भीतर विरोधियों के हाल के खेलों पर तौला जाता है; ये जितने कम होंगे, संपूर्ण डेटाबेस उतना ही अधिक मायने रखेगा। आपकी चालें कम से कम इस रेटिंग के खिलाड़ियों द्वारा चुनी गई हैं (2400 से ऊपर: कम से कम 2400 में से, इससे ऊपर गेम बहुत कम हैं)। फ़ाइल मजबूत विरोधियों के विरुद्ध भी टिकती है: वे इसे औसत विरोधियों की तुलना में कम बार छोड़ते हैं। 0 = प्रत्येक प्रतिद्वंद्वी।}
translate h ObuilderStyle {आपकी चाल की शैली}
translate h ObuilderStyle_main {मुख्य पंक्तियाँ}
translate h ObuilderStyleDesc_main {मजबूत खिलाड़ी सबसे अधिक चालें खेलते हैं}
translate h ObuilderStyleTip_main {आपकी प्रत्येक चाल में, वह खेल में सबसे अधिक बार खेला जाता है जहां आपके पक्ष को कम से कम आपके विरोधियों के एलो का दर्जा दिया जाता है (उन्नत: मेरी चाल के लिए न्यूनतम एलो)।}
translate h ObuilderStyle_trending {रुझान}
translate h ObuilderStyleDesc_trending {हाल के वर्षों में कौन से मजबूत खिलाड़ी सबसे अधिक चुनते हैं}
translate h ObuilderStyleTip_trending {पिछले वर्षों के मजबूत खिलाड़ियों के खेल में सबसे अधिक हिस्सेदारी वाला कदम (उन्नत: हाल के वर्ष)।}
translate h ObuilderStyle_sidelines {किनारे}
translate h ObuilderStyleDesc_sidelines {कम बजाया जाता है लेकिन ध्वनि चलती है: वे प्रतिद्वंद्वी को आश्चर्यचकित कर देते हैं}
translate h ObuilderStyleTip_sidelines {2-15% खेलों के साथ एक चाल जो कम से कम मुख्य चाल जितनी ही अच्छी है: क्लाउड मूल्यांकन द्वारा (सर्वोत्तम के 0.3 के भीतर) जब एक हो, अन्यथा हरा या! /!? पुस्तक चाल, अन्यथा खेल की संख्या और उच्च प्रदर्शन के लिए एक अंक सही किया गया।}
translate h ObuilderStyle_sharp {तीखा}
translate h ObuilderStyleDesc_sharp {जटिल स्थिति और निर्णायक परिणाम}
translate h ObuilderStyleTip_sharp {कुछ ड्रा और कम से कम 45% का स्कोर; विपरीत पंखों पर खड़े राजा इसके पक्ष में गिने जाते हैं।}
translate h ObuilderStyle_gambits {गैम्बिट्स}
translate h ObuilderStyleDesc_gambits {पहल और विकास के लिए दी गई सामग्री}
translate h ObuilderStyleTip_gambits {सबसे अधिक खेली जाने वाली निरंतरता के साथ आपका पक्ष कुछ आधी-चालों के भीतर कम से कम एक मोहरा बन जाता है; इसे अभी भी कम से कम 42% स्कोर करना होगा और, क्लाउड मूल्यांकन के साथ, लगभग -0.7 से भी बदतर नहीं होना चाहिए।}
translate h ObuilderStyle_solid {ठोस}
translate h ObuilderStyleDesc_solid {शांत स्थिति, आदान-प्रदान और थोड़ा जोखिम}
translate h ObuilderStyleTip_solid {कई ड्रा, कम से कम 48% का स्कोर और कुछ आधी चालों के भीतर टुकड़ों का आदान-प्रदान।}
translate h ObuilderStyleFallback {%s स्थितियों में शैली में कोई बदलाव नहीं आया: वहां मुख्य लाइनों का उपयोग किया गया था।}
translate h ObuilderSources {सूत्रों का कहना है}
translate h ObuilderDatabase {संदर्भ डेटाबेस}
translate h ObuilderDatabaseTip {जिन खेलों से आँकड़े आते हैं। एक खुली ट्री विंडो का डेटाबेस पहले चुना जाता है।}
translate h ObuilderDatabaseHelp {आवश्यक: प्रत्येक चाल और प्रतिशत इसके खेल से आता है। जितना बड़ा और ताज़ा, उतना बेहतर।}
translate h ObuilderBook {किताब}
translate h ObuilderBookTip {एक ओपनबुक रिच (.obr) पुस्तक चालों का मूल्यांकन करती है: लाल और ? / ?! वाले कभी नहीं चुने जाते, हरे और ! /!? इन्हें साइडलाइन के लिए ध्वनि के रूप में गिना जाता है। कोई भी किताब, पॉलीग्लोट (.bin) भी, आपको उस पंक्ति की अंतिम चाल देती है जहां डेटाबेस में कोई गेम नहीं है।}
translate h ObuilderNoBook {पुस्तक नहीं}
translate h ObuilderOtherBook {अन्य...}
translate h ObuilderNoBookHint {गेम और क्लाउड मूल्यांकन अकेले निर्णय लेते हैं। सर्वोत्तम एक ChessBase .ctg पुस्तक है, जो अच्छी और बुरी चालों को चिह्नित करती है (उपकरण: CTG को OBR में परिवर्तित करें); बिना किसी के, Elo2400.bin प्रोग्राम के साथ आता है।}
translate h ObuilderObrHint {जिन चालों को यह खराब के रूप में चिह्नित करता है उन्हें कभी नहीं चुना जाता है, जिन चालों को यह अच्छी तरह से चिह्नित करता है उन्हें ध्वनि किनारे के रूप में गिना जाता है।}
translate h ObuilderBinHint {एक पंक्ति समाप्त होती है जहां डेटाबेस में कोई गेम नहीं है: Elo2400.bin जिसमें 2400 से अधिक खिलाड़ियों ने क्या चुना। सर्वश्रेष्ठ एक ChessBase .ctg पुस्तक है, जो अच्छी और बुरी चालों को भी चिह्नित करती है: उपकरण: CTG को OBR में परिवर्तित करें।}
translate h ObuilderBookMove {किताब}
translate h ObuilderCloudEval {Lichess क्लाउड मूल्यांकन}
translate h ObuilderCloudEvalHelp {साइडलाइन्स, गैम्बिट्स और प्रत्येक पंक्ति के अंत पर एक इंजन की राय। पद (FEN) lichess.org पर भेजे जाते हैं।}
translate h ObuilderCloudEvalTip {मुफ़्त और बिना खाते के. साइडलाइन और गैम्बिट्स की गुणवत्ता के लिए उपयोग किया जाता है, प्रत्येक पंक्ति के अंत में एक मूल्यांकन प्रतीक, और आपकी अंतिम चाल जहां डेटाबेस में कोई गेम नहीं है। गहरे स्थान अक्सर गायब रहते हैं; नेटवर्क के बिना फ़ाइल वैसे भी बनाई जाती है।}
translate h ObuilderEvalDown {Lichess ने उत्तर नहीं दिया: फ़ाइल क्लाउड मूल्यांकन के बिना बनाई गई थी।}
translate h ObuilderEvalMove {बादल मूल्यांकन}
translate h ObuilderReplyStats {लिखें कि प्रत्येक उत्तर कितनी बार चलाया गया}
translate h ObuilderReplyStatsHelp {केवल वहीं जहां प्रतिद्वंद्वी के पास एक से अधिक उत्तर हों, उदाहरण के लिए: 3.Bc4 {Nf6 52%, Bc5 43% (52919 गेम)}}
translate h ObuilderReplyStatsTip {उत्तरों से पहले एक टिप्पणी आपको एक नज़र में बताती है कि प्रत्येक को कितनी बार खेला जाता है। संख्याएँ निर्माण के दिन पूरे डेटाबेस की होती हैं, जैसे ट्री विंडो में; क्रम पंक्तियों का है, सबसे पहले आपके विरोधियों से आज सबसे अधिक संभावना वाले उत्तर (उनका एलो देखें): जो अतीत में अधिक खेले गए उत्तर से आगे निकल गया है वह "हाल ही में आगे" कहता है। साफ़ नोटेशन के लिए इसे बंद कर दें, उदाहरण के लिए यदि फ़ाइल मास्क में चली जाएगी।}
translate h ObuilderAdvanced {विकसित}
translate h ObuilderOpt_pCutoff {संभाव्यता सीमा}
translate h ObuilderOptHelp_pCutoff {एक प्रतिद्वंद्वी का उत्तर तभी शामिल किया जाता है जब शुरुआती स्थिति से खेल का कम से कम यह हिस्सा उस तक पहुंचता है। निचली = बड़ी फ़ाइल.}
translate h ObuilderOptTip_pCutoff {शेयर केवल प्रतिद्वंद्वी की पसंद को गिनता है: आपकी अपनी चालें इसे कम नहीं करती हैं। त्वरित तैयारी का मूल्य कुछ छोटी पंक्तियाँ देता है, टूर्नामेंट एक टूर्नामेंट खिलाड़ी की फ़ाइल है।}
translate h ObuilderOpt_minGames {न्यूनतम खेल}
translate h ObuilderOptHelp_minGames {कम खेलों में खेले गए उत्तर में प्रवेश नहीं होता है: संयोग से किसी आदत को बताने के लिए बहुत कम।}
translate h ObuilderOptTip_minGames {संपूर्ण संदर्भ डेटाबेस में गिना जाता है. सबसे अधिक खेला जाने वाला उत्तर अपवाद है: आपकी चाल के लिए न्यूनतम गेम तक लाइन इसके साथ चलती रहती है।}
translate h ObuilderOpt_minGamesMine {आपकी चाल के लिए न्यूनतम खेल}
translate h ObuilderOptHelp_minGamesMine {आपकी कोई चाल केवल तभी उम्मीदवार होती है जब मजबूत खिलाड़ियों ने इसे कम से कम इतनी बार खेला हो। कम गेम होने से एक लाइन रुक जाती है।}
translate h ObuilderOptTip_minGamesMine {यदि मजबूत खिलाड़ियों के गेम के बीच कोई चाल उस तक नहीं पहुंचती है, तो डेटाबेस के सभी गेम का उपयोग किया जाता है।}
translate h ObuilderOpt_maxPly {अधिकतम गहराई}
translate h ObuilderOptHelp_maxPly {प्रारंभिक स्थिति से आगे आधा कदम।}
translate h ObuilderOptTip_maxPly {एक पंक्ति जो आपकी बारी पर रुकती है फिर भी अंत में आपकी चाल चलती है।}
translate h ObuilderOpt_maxLines {अधिकतम पंक्तियाँ}
translate h ObuilderOptHelp_maxLines {पंक्तियों की संख्या पर एक सीमा: सबसे अधिक संभावित पंक्तियों को रखा जाता है।}
translate h ObuilderOptTip_maxLines {लाइनें सबसे पहले सबसे संभावित स्थिति से उगाई जाती हैं, इसलिए टोपी दुर्लभ लाइनों को काट देती है, चाहे वे कहीं भी हों।}
translate h ObuilderOpt_maxReplies {प्रति स्थिति उत्तर}
translate h ObuilderOptHelp_maxReplies {प्रत्येक स्थिति के लिए अधिकतम कितने प्रतिद्वंद्वी उत्तर देते हैं।}
translate h ObuilderOptTip_maxReplies {सबसे ज्यादा खेले जाने वाले उत्तर पहले आते हैं।}
translate h ObuilderOpt_myAlternatives {आपके विकल्प}
translate h ObuilderOptHelp_myAlternatives {आपके मुख्य कदम के बगल में, आपके पक्ष के लिए दूसरा विकल्प।}
translate h ObuilderOptTip_myAlternatives {0 = केवल एक चाल। एक विकल्प इसकी संभाव्यता को नीचे दिए गए भार से गुणा करके शुरू होता है, इसलिए इसकी रेखाएँ छोटी होती हैं।}
translate h ObuilderOpt_altFactor {विकल्पों का वजन}
translate h ObuilderOptHelp_altFactor {0 और 1 के बीच: जितना निचला, आपकी दूसरी पसंद की पंक्तियाँ उतनी ही छोटी।}
translate h ObuilderOptTip_altFactor {एक विकल्प की संभाव्यता स्थिति की संभाव्यता का इस भार से गुणा है।}
translate h ObuilderOpt_theoryElo {मेरी चाल के लिए न्यूनतम एलो}
translate h ObuilderOptHelp_theoryElo {आपकी चालें कम से कम इतनी रेटिंग वाले खिलाड़ियों के खेल से चुनी जाती हैं। 0 = आपके विरोधियों का एलो।}
translate h ObuilderOptTip_theoryElo {0 के साथ यह आपके विरोधियों के औसत एलो का अनुसरण करता है, 2400 तक। जिन खिलाड़ियों से आप मिलते हैं उनसे अधिक मजबूत खिलाड़ियों से सीखने के लिए एक संख्या लिखें।}
translate h ObuilderOpt_trendYears {हाल के वर्ष}
translate h ObuilderOptHelp_trendYears {प्रतिद्वंद्वी के उत्तरों और ट्रेंडिंग शैली के लिए हाल के कितने वर्षों को वर्तमान के रूप में गिना जाता है।}
translate h ObuilderOptTip_trendYears {चालू वर्ष से गणना की गई। फ़ैशन बदलते हैं: बीस साल पहले जो जवाब आम था, वह आज शायद ही मिले।}
translate h ObuilderOpt_modelGames {मॉडल खेल}
translate h ObuilderOptHelp_modelGames {प्रत्येक पंक्ति को सीखने के लिए एक गेम के साथ समाप्त करें, जो आपकी तरफ से जीता गया हो (एक ड्रॉ जहां कोई भी जीत ज्यादा मायने नहीं रखती)।}
translate h ObuilderOptTip_modelGames {मजबूत खिलाड़ियों को प्राथमिकता दी जाती है, सबसे पहले आपके पक्ष में और ऐसे प्रतिद्वंद्वी के खिलाफ जो ज्यादा कमजोर न हो, और हाल के वर्षों के हों। हारा हुआ खेल कभी नहीं दिखाया जाता.}
translate h ObuilderOpt_extendMain {पंक्तियाँ जारी रखें}
translate h ObuilderOptHelp_extendMain {सीमा के नीचे सबसे अधिक खेले जाने वाले उत्तर के साथ रुकने के बजाय एक पंक्ति चलती रहती है।}
translate h ObuilderOpt_extendFloor {कितनी दूर तक लाइनें चलती रहती हैं}
translate h ObuilderOptHelp_extendFloor {एक रेखा सीमा के नीचे जाती है जबकि इसकी संभावना कम से कम सीमा का यह हिस्सा होती है।}
translate h ObuilderOptTip_extendFloor {दुर्लभ रेखाएँ इसके करीब से शुरू होती हैं और मुख्य रेखाओं की तुलना में जल्दी समाप्त होती हैं। उच्चतर = छोटी रेखाएँ; 0 = अधिकतम गहराई तक.}
translate h ObuilderOptTip_extendMain {तब सीमा यह तय करती है कि फ़ाइल कहाँ शाखा करती है; लाइनें थोड़ी देर तक चलती रहती हैं, उनकी संभावना उतनी ही अधिक होती है।}
translate h ObuilderCriticals {दुर्लभ लेकिन खतरनाक उत्तर जोड़ें}
translate h ObuilderCriticalsHelp {जाल, चालें आपका स्वाभाविक उत्तर संभाल नहीं पातीं, सज़ा देने के लिए गलतियाँ: एक छोटी पंक्ति, "मुश्किल" या "गलती" के रूप में चिह्नित}
translate h ObuilderCriticalsTip {एक ट्रैप (जो इसे खेलता है उसे अपनी रेटिंग से अधिक अंक मिलते हैं), एक ऐसा उत्तर जहां आपका स्वाभाविक उत्तर विफल हो जाता है, एक ऐसा उत्तर जिसमें केवल एक ही अच्छा उत्तर होता है, या दंड देने लायक गलती (एक त्वरित, स्पष्ट जीत नहीं, या एक तीव्र स्थिति)। अंतिम दो को क्लाउड मूल्यांकन की आवश्यकता है।}
translate h ObuilderCritTrap {पेचीदा: ​​इसके खिलाड़ी अपनी रेटिंग से ऊपर %s एलो स्कोर करते हैं}
translate h ObuilderCritNatural {पेचीदा: ​​प्राकृतिक %s स्कोर %s%%, %s %s%%}
translate h ObuilderCritOnly {पेचीदा: ​​केवल %s धारण करता है}
translate h ObuilderCritError {गलती: इसे सज़ा दें (%s)}
translate h ObuilderRareLevel {आपके स्तर पर दुर्लभ: %s%% हाल के खेलों में से %s-%s, %s%% सभी खेल}
translate h ObuilderRareNow {अब दुर्लभ: %s%% हाल के खेलों में से, %s%% सभी खेलों में}
translate h ObuilderStyled {शैली: %s}
translate h ObuilderRefMain {मुख्य पंक्तियाँ: %s%%, %s खेल}
translate h ObuilderRefBest {इंजन का सर्वोत्तम: %s, %s गहराई पर अगली चाल से आगे %s}
translate h ObuilderRefOtb {बोर्ड पर सर्वश्रेष्ठ: स्कोर %s%% अन्य चालों की तुलना में, खिलाड़ियों की रेटिंग की भविष्यवाणी से अधिक (%s खेल)}
translate h ObuilderBuild {निर्माण}
translate h ObuilderSearching {डेटाबेस खोजा जा रहा है...}
translate h ObuilderProgress {पद: %s, पंक्तियाँ: %s}
translate h ObuilderCancelled {रद्द किया गया: खेल में कुछ भी नहीं जोड़ा गया}
translate h ObuilderMoved {निर्माण के दौरान बोर्ड बदल गया: खेल में कुछ भी नहीं जोड़ा गया}
translate h ObuilderSummary {अब गेम में: %s लाइनें, %s चालें, %s आधी-अधूरी चालें}
translate h ObuilderFromStart {आरंभिक स्थिति से}
translate h ObuilderGames {%s खेल}
translate h ObuilderAhead {हाल ही में %s से आगे}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate h WoodpeckerTitle {कठफोड़वा विधि}
translate h WoodpeckerColName {तय करना}
translate h WoodpeckerColExercises {अभ्यास}
translate h WoodpeckerColCycle {चक्र}
translate h WoodpeckerColProgress {यह चक्र}
translate h WoodpeckerColLast {पिछला सत्र}
translate h WoodpeckerColDays {दिन}
translate h WoodpeckerColTime {समाधान का समय}
translate h WoodpeckerColResults {हल/विफल}
translate h WoodpeckerColPct {अंक}
translate h WoodpeckerColDate {तारीख}
translate h WoodpeckerColDuration {अवधि}
translate h WoodpeckerColPoints {अंक}
translate h WoodpeckerNew {नया सेट...}
translate h WoodpeckerOpenDatabase {पहेली डेटाबेस खोलें}
translate h WoodpeckerTrain {रेलगाड़ी}
translate h WoodpeckerEvaluate {मूल्यांकन करना...}
translate h WoodpeckerStats {आंकड़े}
translate h WoodpeckerDelete {मिटाना}
translate h WoodpeckerContinue {जारी रखें (प्रवेश करें)}
translate h WoodpeckerSessionOptions {सत्र}
translate h WoodpeckerAutoPause {प्रत्येक व्यायाम के बाद रुकें}
translate h WoodpeckerNoIdlePause {निष्क्रिय होने पर रुकें नहीं (घड़ी चलती रहती है)}
translate h WoodpeckerPausedAfter {अभ्यास के बाद रुका. समाधान के माध्यम से आगे बढ़ें, फिर जारी रखें (एंटर) दबाएँ।}
translate h WoodpeckerPause {विराम}
translate h WoodpeckerResume {फिर शुरू करना}
translate h WoodpeckerEnd {सत्र समाप्त}
translate h WoodpeckerNoSets {अभी तक कोई सेट नहीं: स्किड के साथ शामिल पहेलियों से शुरुआत करने के लिए, Lichess से अधिक डाउनलोड करने के लिए, या पीजीएन पुस्तक का उपयोग करने के लिए नया सेट दबाएं।}
translate h WoodpeckerUnrated {%d में से %d व्यायामों में कोई नहीं है ! /!! अंक: उन बोनस को अर्जित करने के लिए सेट का मूल्यांकन करें (पहले के सत्र भी दोबारा बनाए गए हैं)।}
translate h WoodpeckerCycleOver {चक्र %d पूरा हो गया है। %s तक आराम करें, फिर अगला चक्र शुरू होता है, आधे दिनों के साथ।}
translate h WoodpeckerCycleLine {चक्र %d: %d/%d हो गया, %d नियोजित दिन, समय सीमा %s।}
translate h WoodpeckerQuotaLine {आज: %d में से %d व्यायाम।}
translate h WoodpeckerQuotaRaised {आप थोड़ा पीछे हैं: आज का लक्ष्य है %d के बजाय %d.}
translate h WoodpeckerDeadlineMoved {ब्रेक के बाद समय सीमा %d दिन बढ़कर %s हो गई; दैनिक लक्ष्य %d है।}
translate h WoodpeckerOverStretch {चक्र अपनी नियोजित लंबाई से दोगुना तक पहुंच गया है: समय सीमा %s पर बनी हुई है और दैनिक लक्ष्य %d है।}
translate h WoodpeckerDeleteAsk {सेट "%s" को उसके डेटाबेस और आँकड़ों के साथ हटाएँ?}
translate h WoodpeckerNewTitle {नया कठफोड़वा सेट}
translate h WoodpeckerName {नाम}
translate h WoodpeckerFromLichess {Lichess से पहेलियाँ}
translate h WoodpeckerFromPuzzles {स्किड के साथ शामिल पहेलियाँ (श्रेणीबद्ध Lichess पहेलियाँ)}
translate h WoodpeckerAdvanced {विकसित}
translate h WoodpeckerUseLichess {शामिल सेट के बजाय Lichess से पहेलियाँ प्राप्त करें}
translate h WoodpeckerPicking {पहेलियाँ चुनना...}
translate h WoodpeckerShortAsk {केवल %d की %d स्किड के साथ शामिल पहेलियों में से आपके स्तर पर पूछी गई पहेलियाँ छोड़ दी जाती हैं।

अन्य डाउनलोड करें %d लाइकेस से?

नहीं: सेट पाई गई पहेलियों से बनाया गया है।}
translate h WoodpeckerNoPuzzles {इस स्तर, विषय और पक्ष के लिए कोई पहेली नहीं बची है।}
translate h WoodpeckerCount {अभ्यास}
translate h WoodpeckerDifficulty {कठिनाई}
translate h WoodpeckerTheme {विषय}
translate h WoodpeckerThemeMix {मिश्रित (अनुशंसित)}
translate h WoodpeckerColor {ओर}
translate h WoodpeckerColor_both {दोनों}
translate h WoodpeckerColor_white {सफ़ेद}
translate h WoodpeckerColor_black {काला}
translate h WoodpeckerToken {Lichess टोकन}
translate h WoodpeckerFromFile {पीजीएन या स्किड डेटाबेस (उदाहरण के लिए एक किताब)}
translate h WoodpeckerFileHelp {प्रत्येक खेल जो एक सेट-अप स्थिति से शुरू होता है वह एक अभ्यास बन जाता है: इसकी मुख्य पंक्ति समाधान है, विविधताओं को नजरअंदाज कर दिया जाता है। लेखक का ! और !! रखे गए हैं.}
translate h WoodpeckerDays1 {पहला चक्र (दिन)}
translate h WoodpeckerRestDays {चक्रों के बीच आराम करें (दिन)}
translate h WoodpeckerDaysHelp {प्रत्येक बाद के चक्र को पिछले चक्र के आधे दिन मिलते हैं: इसका उद्देश्य प्रत्येक चक्र को हल करने का समय आधा करना है।}
translate h WoodpeckerLoad {लगभग %d प्रतिदिन %d दिनों तक व्यायाम करता है।}
translate h WoodpeckerLoadOneDay {सभी %d व्यायाम एक ही दिन में।}
translate h WoodpeckerLoadLeft {के बारे में %d के लिए एक दिन व्यायाम करें %d दिन शेष।}
translate h WoodpeckerCircle {इनर सर्कल...}
translate h WoodpeckerCircleTitle {इनर सर्कल}
translate h WoodpeckerCircleIntro {पूरे सेट के लिए पर्याप्त समय नहीं? केवल इसके पहले अभ्यास ही रखें: वे आपका चक्र बन जाते हैं, सामान्य आराम के दिनों और आँकड़ों के साथ, जितनी बार चाहें उतनी बार दोहराएँ। कुछ भी नहीं हटाया जाता है: अन्य अभ्यास तब तक प्रतीक्षा करते हैं जब तक आप यह तय नहीं कर लेते कि उनके साथ क्या करना है।}
translate h WoodpeckerCircleSize {घेरे में व्यायाम}
translate h WoodpeckerCircleOf {%d का}
translate h WoodpeckerCircleDaysLeft {चक्र में शेष दिन %d}
translate h WoodpeckerCircleDaysNext {चक्र के लिए दिन %d}
translate h WoodpeckerCircleRest {अन्य %d व्यायाम:}
translate h WoodpeckerCircleKeep {उन्हें इस सेट में बंद करके रखें}
translate h WoodpeckerCircleMove {अब उन्हें एक नए सेट पर ले जाएं}
translate h WoodpeckerCircleGive {उन्हें शामिल पहेलियों में वापस दें}
translate h WoodpeckerCircleKeepHelp {अनुशंसित। वे सेट पर अपने साथ रहते हैं! और !! और चक्र से बाहर रह जाते हैं। उन्हें बाद में इनर सर्कल से खोलें...: फिर वे सर्कल के बाद आते हैं।}
translate h WoodpeckerCircleMoveHelp {वे अपना स्वयं का एक समूह बन जाते हैं, अपने स्वयं के समय पर प्रशिक्षित होते हैं; यह सेट केवल वृत्त रखता है।}
translate h WoodpeckerCircleGiveHelp {वे इस सेट को हमेशा के लिए छोड़ देते हैं, और एक नया सेट उन्हें फिर से आकर्षित कर सकता है। उन पर आपके आँकड़े कायम हैं।}
translate h WoodpeckerCircleOpenNow {यह चक्र वृत्त को समाप्त करता है, फिर %d खोले गए अभ्यासों के साथ आगे बढ़ता है। प्रत्येक बाद का चक्र उस क्रम को बनाए रखता है: पहले चक्र, फिर अन्य।}
translate h WoodpeckerCircleOpenNext {चक्र %d से प्रत्येक चक्र में सभी %d अभ्यास होते हैं: पहले चक्र, फिर खुले हुए।}
translate h WoodpeckerCircleNewName {नये सेट का नाम}
translate h WoodpeckerCircleStart {चक्र प्रारंभ करें}
translate h WoodpeckerCircleState {यह सेट एक आंतरिक चक्र को प्रशिक्षित करता है: पहला %d अभ्यास। अन्य %d बंद हैं। उनका क्या होना चाहिए?}
translate h WoodpeckerCircleOpenHere {सर्कल के बाद, उन्हें इस सेट में खोलें}
translate h WoodpeckerCircleOpenMove {उन्हें एक नए सेट में ले जाएँ}
translate h WoodpeckerCircleOpenGive {उन्हें शामिल पहेलियों में वापस दें}
translate h WoodpeckerCircleOpen {खुला}
translate h WoodpeckerCircleGiveAsk {शामिल पहेलियों पर वापस %d अभ्यास दें? वे इस सेट को हमेशा के लिए छोड़ देते हैं (आपके आँकड़े बने रहते हैं), और एक नया सेट उन्हें फिर से आकर्षित कर सकता है।}
translate h WoodpeckerCirclePart {%s, भाग 2}
translate h WoodpeckerCircleNote {आंतरिक वृत्त: आप पहले %d अभ्यासों को प्रशिक्षित करते हैं; %d और भी लॉक हैं (इनर सर्कल...उन्हें खोलने के लिए)।}
translate h WoodpeckerCircleNone {इस चक्र में आंतरिक चक्र के लिए बहुत कम व्यायाम हैं।}
translate h WoodpeckerCircleMoved {%d अभ्यासों को नए सेट "%s" में स्थानांतरित कर दिया गया।}
translate h WoodpeckerDanger {खतरा क्षेत्र}
translate h WoodpeckerReset {सांख्यिकीय को रीसेट करें...}
translate h WoodpeckerResetTitle {सांख्यिकीय को रीसेट करें}
translate h WoodpeckerResetAsk {"%s" को चक्र 1 से फिर से शुरू करें, जैसे कि यह नया हो?

आपके अब तक के आंकड़े (%d खेले गए अभ्यास) सेट के फ़ोल्डर में संग्रहीत हैं, हटाए नहीं गए हैं: "आंकड़े पुनर्स्थापित करें" उन्हें वापस लाता है। अभ्यास और उनके ! और !! वे जैसे हैं वैसे ही रहें. एक आंतरिक चक्र हटा दिया जाता है, इसलिए चक्र फिर से पूरा सेट हो जाता है।}
translate h WoodpeckerResetDo {रीसेट करें}
translate h WoodpeckerRestore {%s के आँकड़े पुनर्स्थापित करें...}
translate h WoodpeckerRestoreAsk {%s पर अलग रखे गए आँकड़े वापस लाएँ?}
translate h WoodpeckerRestoreSwap {वर्तमान (%d खेले गए अभ्यास) को उनके स्थान पर एक तरफ रख दिया गया है, ताकि आप वापस स्विच कर सकें।}
translate h WoodpeckerCreate {बनाएं}
translate h WoodpeckerBadNumber {मान्य संख्या नहीं: %s}
translate h WoodpeckerNoDifficulty {कम से कम एक कठिनाई और अनेक अभ्यास चुनें।}
translate h WoodpeckerDownloading {Lichess से पहेलियां डाउनलोड हो रही हैं...}
translate h WoodpeckerBuilding {सेट का डेटाबेस बनाना...}
translate h WoodpeckerCreateFailed {सेट नहीं बनाया जा सका:
%s}
translate h WoodpeckerCreated {सेट बनाया गया: %d अभ्यास।}
translate h WoodpeckerFewer {लाइकेस ने दिया %d की %d पहेलियाँ माँगी गईं।}
translate h WoodpeckerNoFile {%s पढ़ा नहीं जा सकता}
translate h WoodpeckerSkipped {%d खेल छोड़ दिए गए (कोई सेट-अप स्थिति नहीं, या कोई चाल नहीं)।}
translate h WoodpeckerMarksIncluded {कुंजी चलती है! और !! पहले से ही चिह्नित हैं, इसलिए आप शुरू कर सकते हैं। आप अभी भी इसके मेनू से अपने स्वयं के इंजन के साथ सेट का मूल्यांकन कर सकते हैं।}
translate h WoodpeckerEvalRecommended {अब समीक्षा से इसका मूल्यांकन करें? पुरजोर अनुशंसा: यह प्रमुख चालों को चिह्नित करता है! और!!, जो बोनस अंक अर्जित करते हैं। प्रत्येक व्यायाम में लगभग एक सेकंड का समय लगता है और इसे बाद में भी किया जा सकता है।}
translate h WoodpeckerLevel_easiest {सबसे आसान}
translate h WoodpeckerLevel_easier {आसान}
translate h WoodpeckerLevel_normal {सामान्य}
translate h WoodpeckerLevel_harder {और जोर से}
translate h WoodpeckerLevel_hardest {मुश्किल}
translate h WoodpeckerEvalBusy {एक मूल्यांकन पहले से ही चल रहा है.}
translate h WoodpeckerSomeAnnotated {एनोटेशन पहले से ही मौजूद हैं %d का %d व्यायाम. समीक्षा के साथ अन्य को पूरा करें, या समीक्षा के साथ सब कुछ अधिलेखित कर दें?}
translate h WoodpeckerComplete {समीक्षा के साथ पूरा करें}
translate h WoodpeckerOverwrite {समीक्षा के साथ अधिलेखित करें}
translate h WoodpeckerAllAnnotated {सभी %d अभ्यास पहले से ही एनोटेट किए गए हैं, इसलिए समीक्षा वैकल्पिक है। समीक्षा के साथ लेखक के अंक अधिलेखित करें?}
translate h WoodpeckerKeep {टिप्पणियाँ रखें}
translate h WoodpeckerEvaluating {सेट का मूल्यांकन...}
translate h WoodpeckerEvalPhase_deep {समीक्षा: समाधान खोजना}
translate h WoodpeckerEvalPhase_shallow {समीक्षा करें: कौन सी चालें स्पष्ट हैं}
translate h WoodpeckerEvalPhase_write {अंक लिखना}
translate h WoodpeckerEvalDone {मूल्यांकन किया गया: %d व्यायाम; %d चालें चिह्नित! और %d चिह्नित !!, %d में से खोजने के लिए आगे बढ़ता है।}
translate h WoodpeckerNoEngine {कोई यूसीआई इंजन कॉन्फ़िगर नहीं किया गया है (टूल्स > इंजन)।}
translate h WoodpeckerEvalAsk {इस इंजन के साथ %d अभ्यास का मूल्यांकन करें:}
translate h WoodpeckerOtherMode {एक अन्य प्रशिक्षण या खेल बोर्ड का उपयोग करना है।}
translate h WoodpeckerDatabaseBusy {जब कोई अन्य गेम या प्रशिक्षण बोर्ड का उपयोग कर रहा हो तो सेट के डेटाबेस को नहीं पढ़ा जा सकता है। इसे समाप्त करें, फिर पुनः प्रयास करें।}
translate h WoodpeckerDatabaseUnsaved {सेट के डेटाबेस में सहेजे न गए परिवर्तन हैं. जारी रखने से पहले उन्हें सहेजें या हटा दें.}
translate h WoodpeckerNoSlot {सत्र के लिए कोई निःशुल्क डेटाबेस स्लॉट नहीं: डेटाबेस बंद करें और पुनः प्रयास करें।
(%s)}
translate h WoodpeckerRestAsk {बाकी दिन %s पर समाप्त होते हैं। फिर भी चक्र %d प्रारंभ करें?}
translate h WoodpeckerUnratedShort {%d अभ्यासों का मूल्यांकन नहीं किया जाता: वहां केवल रेखा ही मायने रखती है।}
translate h WoodpeckerRes1 {हल हो गया}
translate h WoodpeckerRes2 {असफल}
translate h WoodpeckerPaceHead {औसत}
translate h WoodpeckerPacePer {प्रति व्यायाम}
translate h WoodpeckerPaceTarget {लक्ष्य %s एस}
translate h WoodpeckerCardStreak {धारी}
translate h WoodpeckerCardPoints {अंक}
translate h WoodpeckerCardDeadline {अंतिम तारीख}
translate h WoodpeckerStreakSub {एक पंक्ति में साफ़ करें}
translate h WoodpeckerPointsSub {संभव का}
translate h WoodpeckerDaysLeft {दिन शेष}
translate h WoodpeckerExercise {व्यायाम %d का %d}
translate h WoodpeckerWhiteToMove {हिलने के लिए सफेद}
translate h WoodpeckerBlackToMove {चलने के लिए काला}
translate h WoodpeckerYourMove {अपनी चाल।}
translate h WoodpeckerSolved {हल!}
translate h WoodpeckerFailed {असफल।}
translate h WoodpeckerPoints {+%s / %s}
translate h WoodpeckerNoMarks {(मूल्यांकन नहीं किया गया: नहीं ! /!! बोनस अभी तक)}
translate h WoodpeckerQuotaDone {आज का लक्ष्य पूरा हो गया! आगे बढ़ें, या सत्र समाप्त करें।}
translate h WoodpeckerSolutionShown {बोर्ड या कार्ड पर समाधान डालें, फिर Enter दबाएँ।}
translate h WoodpeckerPaused {रुका हुआ.}
translate h WoodpeckerAutoPaused {रुका हुआ: दो मिनट तक कोई हलचल नहीं। दूर का समय मायने नहीं रखता.}
translate h WoodpeckerSessionOver {सत्र ख़त्म}
translate h WoodpeckerCycleComplete {चक्र %d पूरा!}
translate h WoodpeckerSumDate {तारीख}
translate h WoodpeckerSumDuration {अवधि}
translate h WoodpeckerSumExercises {अभ्यास पूरा हुआ}
translate h WoodpeckerSumPoints {%s में से %s अंक}
translate h WoodpeckerSumAvg {प्रति व्यायाम औसत}
translate h WoodpeckerSumQuota {आज का लक्ष्य}
translate h WoodpeckerSumCompare {पिछले चक्र की तुलना में: %d तेज़, %d धीमा, %d त्रुटियाँ ठीक की गईं, %d नई त्रुटियाँ।}
translate h WoodpeckerSumReview {समीक्षा करने के लिए: व्यायाम %s}
translate h WoodpeckerCyclesTitle {साइकिल}
translate h WoodpeckerSessionsTitle {सत्र}
translate h WoodpeckerStatsNote {अंक मूल्यांकन के अंकों का उपयोग करते हैं %d। पहले के सत्रों को समान अंकों के साथ पुनः प्राप्त किया जाता है, इसलिए चक्रों की तुलना निष्पक्ष रूप से की जाती है।}
translate h WoodpeckerNoData {अभी तक कोई चक्र नहीं}
translate h WoodpeckerChartLegend {बार: हल करने का समय धराशायी: लक्ष्य (पिछला चक्र आधा)}
translate h WoodpeckerTagline {एक ही सेट को बार-बार, हर बार तेजी से हल करें।}
translate h WoodpeckerExit {सत्र छोड़ें}
translate h WoodpeckerMore {अधिक व्यायाम}
translate h WoodpeckerToday {आज}
translate h WoodpeckerCycleShort {साइकिल %d}
translate h WoodpeckerDaysPlanned {%d दिनों की योजना बनाई गई}
translate h WoodpeckerExercisesShort {अभ्यास}
translate h WoodpeckerDeadline {समय सीमा %s}
translate h WoodpeckerHidden {समाधान यहां दिखाई देगा.}
translate h WoodpeckerSumCycle {चक्र}
translate h WoodpeckerTokenSave {सहेजें और जांचें}
translate h WoodpeckerTokenCreate {एक टोकन बनाएं (स्कोप पहेली: पढ़ें)}
translate h WoodpeckerTokenOk {✓ टोकन कार्य: %s।}
translate h WoodpeckerTokenRating {पहेली रेटिंग %s।}
translate h WoodpeckerTokenNoScope {इस टोकन में पहेली का अभाव है: पढ़ने का दायरा: ऊपर दिए गए लिंक के साथ एक बनाएं।}
translate h WoodpeckerTokenInvalid {Lichess इस टोकन को नहीं जानता।}
translate h WoodpeckerTokenUnchecked {टोकन की जाँच नहीं की जा सकी (कोई कनेक्शन नहीं?)। जैसा है वैसा ही उपयोग किया जायेगा.}
translate h WoodpeckerTokenChecking {टोकन की जाँच हो रही है...}
translate h WoodpeckerTokenMissing {कोई टोकन नहीं? यह ऊपर दर्ज की गई पहेली रेटिंग (Lichess प्रोफ़ाइल, पहेलियाँ) के साथ भी काम करता है। डाउनलोड धीमा है और आपके द्वारा Lichess पर पहले ही हल की गई पहेलियां सामने आ सकती हैं; एक टोकन के साथ यह तेज़ है।}
translate h WoodpeckerPreset_automatic {स्वचालित (आसान)}
translate h WoodpeckerPreset_standard {मानक (अनुशंसित)}
translate h WoodpeckerPreset_challenge {चुनौतीपूर्ण}
translate h WoodpeckerPreset_tough {कठिन (ज्यादातर आपके स्तर से ऊपर)}
translate h WoodpeckerPreset_custom {रिवाज़...}
translate h WoodpeckerPresetHelp_automatic {अधिकतर सरल युक्तियाँ, उन्हें एक बार में देखना: पुस्तक का पहला उद्देश्य।}
translate h WoodpeckerPresetHelp_standard {एक चौथाई आसान, अधिकांश आपके स्तर के आसपास, कुछ कठिन - पुस्तक के आसान और मध्यवर्ती अनुभागों का अनुपात।}
translate h WoodpeckerPresetHelp_challenge {मजबूत खिलाड़ियों के लिए, आपके स्तर के आसपास और ऊपर (पुस्तक के उन्नत अनुभाग की तरह)।}
translate h WoodpeckerPresetHelp_tough {अधिकतर आपके स्तर से काफी ऊपर, उन मजबूत खिलाड़ियों के लिए जो आगे बढ़ना चाहते हैं।}
translate h WoodpeckerPresetHelp_custom {प्रत्येक Lichess स्तर का हिस्सा स्वयं चुनें।}
translate h WoodpeckerPresetRating {स्तर आपकी Lichess पहेली रेटिंग (%s) से संबंधित हैं।}
translate h WoodpeckerPresetNoRating {स्तर आपकी Lichess पहेली रेटिंग से संबंधित हैं।}
translate h WoodpeckerRatingAsk {आपकी Lichess पहेली रेटिंग}
translate h WoodpeckerBadRating {अपनी Lichess पहेली रेटिंग (400-3200) दर्ज करें: यह आपके Lichess प्रोफ़ाइल पर, पहेलियाँ के अंतर्गत है।}
translate h WoodpeckerPresetStated {स्तर आपके द्वारा दर्ज की गई रेटिंग (%s) से संबंधित हैं।}
translate h WoodpeckerDataDir {कठफोड़वा विधि डेटा फ़ोल्डर (खाली: स्किड का अपना)}
translate h WoodpeckerNoDataDir {वुडपेकर डेटा फ़ोल्डर नहीं मिल सका:\n%s\n\nक्या ड्राइव कनेक्ट है? फ़ोल्डर विकल्प > संसाधन में सेट है।}
translate h WoodpeckerDataDirMove {%d वुडपेकर सेट पिछले डेटा फ़ोल्डर में हैं:\n%s\n\nउन्हें नए में ले जाएं?\n%s\n\nनहीं: नया फ़ोल्डर खाली शुरू होता है और सेट वहीं रहते हैं जहां वे हैं।}
translate h WoodpeckerDataDirHasSets {नए डेटा फ़ोल्डर में पहले से ही %d सेट हैं (किसी अन्य कंप्यूटर से सिंक्रनाइज़?):\n%s\n\nScid उनका उपयोग करता है। पिछले फ़ोल्डर के सेट यहां रहते हैं:\n%s}

# Board screenshot
menuText h ToolsScreenshot "बोर्ड स्क्रीनशॉट" 0 \
  {वर्तमान बोर्ड स्थिति को पीएनजी छवि के रूप में सहेजें}
translate h ScreenshotTitle {बोर्ड स्क्रीनशॉट}
translate h ScreenshotFileType {पीएनजी छवियाँ}
translate h ScreenshotOverwrite {उस नाम की एक फ़ाइल पहले से मौजूद है. इसे अधिलेखित करें?}
translate h ScreenshotError {स्क्रीनशॉट सहेजा नहीं जा सका.}
translate h ScreenshotSaved {बोर्ड स्क्रीनशॉट सहेजा गया:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText h ToolsPublishLichessStudy "लाइकेस अध्ययन के लिए वर्तमान गेम प्रकाशित करें..." 0 \
  {वर्तमान गेम को अपने लिचेस अध्ययन के एक नए अध्याय के रूप में प्रकाशित करें}
translate h LichessStudyTitle {लाइकेस अध्ययन पर प्रकाशित करें}
translate h LichessStudyToPublish {प्रकाशित करने के लिए: %s (प्रति गेम एक अध्याय)}
translate h LichessStudyToken {लाइकेस टोकन:}
translate h LichessStudyCreateToken {एक टोकन बनाएं (स्कोप्स अध्ययन:पढ़ें और अध्ययन करें:लिखें)}
translate h LichessStudySearch {खोज अध्ययन:}
translate h LichessStudyChapterSettings {अध्याय सेटिंग}
translate h LichessStudyOrientation {अभिविन्यास:}
translate h LichessStudyOrientationAuto {स्वचालित}
translate h LichessStudyAnalysisMode {विश्लेषण मोड:}
translate h LichessStudyModeNormal {सामान्य विश्लेषण}
translate h LichessStudyModeConceal {अगली चालें छिपाएँ}
translate h LichessStudyModePractice {कंप्यूटर से अभ्यास करें}
translate h LichessStudyModeGamebook {इंटरैक्टिव पाठ}
translate h LichessStudyCreateNew {या एक नया अध्ययन बनाएं}
translate h LichessStudyName {नाम:}
translate h LichessStudyVisibility {दृश्यता:}
translate h LichessStudyVisPrivate {निजी}
translate h LichessStudyVisUnlisted {गैर-सूचीबद्ध}
translate h LichessStudyVisPublic {जनता}
translate h LichessStudyCreateAndPublish {बनाएं और प्रकाशित करें}
translate h LichessStudyAddByLink {अध्ययन जिसमें आप योगदान करते हैं (लिंक):}
translate h LichessStudyUnnamed {अध्ययन %s}
translate h LichessStudyAddButton {जोड़ना}
translate h LichessStudyReload {सूची पुनः लोड करें}
translate h LichessStudyPublishButton {प्रकाशित करना}
translate h LichessStudyPublishGames {लाइकेस अध्ययन पर प्रकाशित करें (%s)...}
translate h LichessStudyAddedByLink {लिंक द्वारा जोड़ा गया}

translate h LichessStudyNeedToken {अपना लाइकेस टोकन चिपकाएँ और "सहेजें" दबाएँ।}
translate h LichessStudyLoading {आपकी पढ़ाई लोड हो रही है...}
translate h LichessStudyAccountStatus {खाता %s: %s अध्ययन। एक चुनें और "प्रकाशित करें" दबाएँ।}
translate h LichessStudyTokenInvalid {टोकन में अमान्य वर्ण हैं: इसे लिचेस से दोबारा कॉपी करें।}
translate h LichessStudySaveTokenFirst {पहले अपना लिचेस टोकन सहेजें।}
translate h LichessStudyChecking {अध्ययन की जाँच हो रही है %s...}
translate h LichessStudyPickStudy {पहले सूची से एक अध्ययन चुनें।}
translate h LichessStudyAddLinkPrompt {किसी अध्ययन का लिंक चिपकाएँ, उदा. https://lichess.org/study/AbCd1234}
translate h LichessStudyNameLength {अध्ययन का नाम 2 से 100 अक्षर लंबा होना चाहिए।}
translate h LichessStudyCreating {अध्ययन बनाया जा रहा है "%s"...}
translate h LichessStudyCreateFailed {"%s" अध्ययन नहीं बनाया जा सका: %s\n\nकुछ भी प्रकाशित नहीं हुआ।}
translate h LichessStudyDbClosed {डेटाबेस अब खुला नहीं है.}
translate h LichessStudyTooManyGames {आपने %s खेलों का चयन किया, लेकिन लिचेस अध्ययन में अधिकतम %s अध्याय हैं।}
translate h LichessStudyNoGame {बोर्ड पर कोई गेम नहीं है।\n\nडेटाबेस से गेम प्रकाशित करने के लिए, उन्हें गेम सूची में चुनें और राइट-क्लिक मेनू का उपयोग करें।}
translate h LichessStudyNoUsername {Lichess उत्तर से उपयोगकर्ता नाम नहीं पढ़ सकता।}
translate h LichessStudyCurlNotFound {curl नहीं मिला: लिचेस से बात करने के लिए इसकी आवश्यकता है।}
translate h LichessStudyGameNotFound {गेम %s डेटाबेस में नहीं मिला।}
translate h LichessStudyCannotRead {गेम नहीं पढ़ सकता %s: %s}

translate h LichessStudyFull {अध्ययन पूरा हो गया है: एक लाइकेस अध्ययन में अधिकतम %s अध्याय होते हैं।}
translate h LichessStudyNoAnswer {लिचेस की ओर से कोई उत्तर नहीं: अपना इंटरनेट कनेक्शन जांचें।}
translate h LichessStudy401 {अमान्य या समाप्त टोकन (401)।}
translate h LichessStudy403 {अनुमति अस्वीकृत (403): टोकन में अध्ययन:पढ़ने/अध्ययन:लिखने के दायरे का अभाव है, या आप इस अध्ययन में नहीं लिख सकते।}
translate h LichessStudy404 {अध्ययन नहीं मिला (404), या यह निजी है और आप सदस्य नहीं हैं।}
translate h LichessStudy429 {लिचेस (429) से बहुत अधिक अनुरोध: एक मिनट प्रतीक्षा करें और पुनः प्रयास करें।}
translate h LichessStudyHttpError {लाइकेस (HTTP %s): %s}
translate h LichessStudyUnexpected {लाइकेस से अप्रत्याशित उत्तर (HTTP %s)। %s}
translate h LichessStudyNetworkError {नेटवर्क त्रुटि: %s}

translate h LichessStudyOvfFree {"%s"केवल है %s निःशुल्क अध्याय से बाहर %s (लाइकेस सीमा), लेकिन आप प्रकाशित करना चाहते हैं %s खेल.}
translate h LichessStudyOvfFull {"%s" भरा हुआ है: एक लाइकेस अध्ययन में अधिकतम %s अध्याय होते हैं।}
translate h LichessStudyOvfQuestion {%s\n\nआप क्या करना चाहते हैं?}
translate h LichessStudyOvfFirst {यहां केवल पहले %s गेम प्रकाशित करें (%s प्रकाशित नहीं किया जाएगा)}
translate h LichessStudyOvfSplit {पहले %s गेम को यहां प्रकाशित करें और दूसरे %s को एक नए अध्ययन में प्रकाशित करें}
translate h LichessStudyOvfAllNew {एक नए अध्ययन में सभी %s गेम प्रकाशित करें}
translate h LichessStudyOvfName {नये अध्ययन का नाम:}

translate h LichessStudyCancelled {प्रकाशन रद्द: कुछ भी प्रकाशित नहीं हुआ.}
translate h LichessStudyCheckingFree {"%s" में निःशुल्क अध्यायों की जाँच की जा रही है...}
translate h LichessStudyPublishing {%s गेम को "%s" में प्रकाशित किया जा रहा है...}
translate h LichessStudyGamesNotPublished {गेम प्रकाशित नहीं किए गए क्योंकि अध्ययन पूरा हो गया है: %s।}
translate h LichessStudyEmptyNew {नया अध्ययन "%s" बनाया गया था लेकिन इसमें कोई भी गेम (%s) शामिल नहीं है।}
translate h LichessStudyNothingPublished {कुछ भी प्रकाशित नहीं हुआ।%s}
translate h LichessStudyReport {बनाया था %s का %s अध्याय (%s).%s\n\nअध्ययन को अपने ब्राउज़र में खोलें?}
translate h LichessStudyReportItem {%s "%s" में}
translate h LichessStudyNoChapters {कोई अध्याय नहीं बनाया गया।%s}
translate h LichessStudyReports {लाइकेस रिपोर्ट: %s}

translate h About {के बारे में}
translate h AboutConfigDir {कॉन्फ़िगरेशन निर्देशिका: %s}
translate h Back {पीछे}
translate h Apply {लागू करें}
translate h Browse {ब्राउज़}
translate h Cancel {रद्द करें}
translate h Continue {जारी रखें}
translate h Clear {साफ करें}
translate h Close {बंद करें}
translate h Contents {अंतर्वस्तु}
translate h Defaults {चूक}
translate h InvertSearch {उलटा खोजें}
translate h Delete {मिटाना}
translate h Graph {ग्राफ़}
translate h Help {मदद}
translate h Hide {छिपाना}
translate h Import {आयात}
translate h Index {अनुक्रमणिका}
translate h LoadGame {खेल लोड करें}
translate h PgnOpenInViewer {पीजीएन व्यूअर में खोलें}
translate h MergeGame {मर्ज गेम}
translate h MergeVariation {मर्ज वेरिएशन}
translate h MergeVariationIn {वेरिएशन को इसमें मर्ज करें}
translate h MergeGames {खेलों को मर्ज करें}
translate h MergeIncludeVars {विविधताएँ और टिप्पणियाँ शामिल करें}
translate h MergeUpToMove {स्थानांतरित करने के लिए ऊपर:}
translate h MergeUnsavedGame {खुला खेल, अभी तक सहेजा नहीं गया}
translate h MergeChooseGame {सूची में शामिल होने के लिए गेम चुनें.}
translate h MergeNothingNew {इस गेम में ये सभी चालें पहले से ही मौजूद हैं।}
translate h Preview {पूर्व दर्शन}
translate h Revert {फिर लौट आना}
translate h Rename {नाम बदलें}
translate h Save {सहेजें}
translate h Presets {प्रीसेट}
translate h SavePreset {खोज प्रीसेट सहेजें}
translate h PresetName {पूर्व निर्धारित नाम:}
translate h Search {खोजें}
translate h Stop {रुकें}
translate h Store {सहेजें}
translate h Update {अद्यतन}
translate h ChangeOrient {विंडो ओरिएंटेशन बदलें}
translate h ShowIcons {प्रतीक दिखाएँ}
translate h None {कोई नहीं}
translate h First {पहला}
translate h Current {मौजूदा}
translate h Last {अंतिम}

# General messages:
translate h game {खेल}
translate h games {खेल}
translate h move {कदम}
translate h moves {चाल}
translate h all {सभी}
translate h Yes {हाँ}
translate h No {नहीं}
translate h AreYouSure {क्या आपको यकीन है?}
translate h Both {दोनों}
translate h King {राजा}
translate h Queen {रानी}
translate h Rook {हाथी}
translate h Bishop {ऊँट}
translate h Knight {घोड़ा}
translate h Pawn {प्यादा}
translate h White {सफ़ेद}
translate h Black {काला}
translate h Player {खिलाड़ी}
translate h Rating {रेटिंग}
translate h RatingDiff {रेटिंग अंतर (सफ़ेद - काला)}
translate h AverageRating {औसत श्रेणी}
translate h Event {आयोजन}
translate h Site {साइट}
translate h Country {देश}
translate h IgnoreColors {रंगों पर ध्यान न दें}
translate h Date {तारीख}
translate h EventDate {कार्यक्रम की तिथि}
translate h Decade {दशक}
translate h Year {वर्ष}
translate h Month {महीना}
translate h Months {जनवरी फरवरी मार्च अप्रैल मई जून जुलाई अगस्त सितंबर अक्टूबर नवंबर दिसंबर}
translate h Days {रवि सोम मंगल बुध गुरु शुक्र शनि}
translate h YearToToday {-1Y}
translate h YearToTodayTooltip {1 वर्ष पहले से आज तक की तिथि निर्धारित करें}
translate h Result {परिणाम}
translate h Round {गोल}
translate h Length {लंबाई}
translate h ECOCode {ईसीओ कोड}
translate h ECO {पर्यावरण}
translate h Deleted {हटाए गए}
translate h SearchResults {खोज के परिणाम}
translate h OpeningTheDatabase {डेटाबेस खुल रहा है}
translate h Database {डेटाबेस}
translate h MenuDatabaseSlot {आधार %d: %s}
translate h MenuImportIntoSlot {%d में: %s}
translate h Filter {फ़िल्टर}
translate h noGames {कोई गेम नहीं}
translate h allGames {सभी खेल}
translate h empty {खाली}
translate h clipbase {क्लिपबेस}
translate h score {अंक}
translate h StartPos {आरंभ स्थिति}
translate h Total {कुल}
translate h readonly {केवल पढ़ने के लिए}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate h DbDlBusy {गेम संग्रह पहले से ही आयात किया जा रहा है. कृपया इसके ख़त्म होने तक प्रतीक्षा करें.}
translate h DbDlTarget {खेलों को इसमें रखें:}
translate h DbDlNewBase {एक नया डेटाबेस}
translate h DbDlNoDuplicates {वे गेम जो एक खुले डेटाबेस में पहले से मौजूद हैं (समान खिलाड़ी, दिनांक, परिणाम और चालें) छोड़ दिए जाते हैं, इसलिए बाद में फिर से आयात करने पर केवल नए गेम जुड़ते हैं।}
translate h DbDlNewBaseTitle {नए डेटाबेस को नाम दें}
translate h DbDlBaseOpen {डेटाबेस %s खुला है। इसे बंद करें, या कोई अन्य नाम चुनें.}
translate h DbDlConfirm {%d फ़ाइलें, %s कुल मिलाकर, डाउनलोड और अनपैक की जाएंगी। अनपैक्ड, गेम्स को आयात करते समय कई गुना अधिक खाली डिस्क स्थान की आवश्यकता होती है। जारी रखना?}
translate h DbDlDownloading {%s को डाउनलोड किया जा रहा है: %s में से %s}
translate h DbDlDownloadingNoSize {डाउनलोड हो रहा है %s: %s}
translate h DbDlUnpacking {अनपैकिंग %s...}
translate h DbDlFailed {%s डाउनलोड नहीं किया जा सका:
%s}
translate h DbDlUnreachable {सर्वर तक नहीं पहुंचा जा सका, या उसके पास अब फ़ाइल नहीं है।}
translate h DbDlIncomplete {पूरी फ़ाइल आने से पहले ही डाउनलोड रुक गया।}
translate h DbDlNoDownloader {डाउनलोड करने के लिए curl, या Tcl tls पैकेज की आवश्यकता है।}
translate h DbDlNo7z {.7z फ़ाइल को अनपैक करने के लिए 7-ज़िप (7zz, 7z या 7za) या bsdtar की आवश्यकता होती है। उनमें से एक को स्थापित करें, या फ़ाइल को स्वयं अनपैक करें और उसके अंदर .pgn या .si5 फ़ाइल चुनें।}
translate h DbDlUnpackFailed {%s अनपैक नहीं किया जा सका:
%s}
translate h DbDlNoGames {%s में कोई पीजीएन फ़ाइल या स्किड डेटाबेस नहीं मिला।}
translate h DbDlNeedPgn {यह फ़ाइल एक स्किड डेटाबेस है, जो केवल एक नया डेटाबेस बन सकता है। किसी खुले डेटाबेस में गेम जोड़ने के लिए, इसके बजाय PGN फ़ाइलों में से एक डाउनलोड करें।}
translate h DbDlExists {%s पहले से मौजूद है। नए डेटाबेस के लिए दूसरा नाम चुनें.}
translate h DbDlLumbraBrowser {लुम्ब्रा के गीगाबेस को केवल इसके वेब पेज से डाउनलोड किया जा सकता है, जो अब आपके ब्राउज़र में खुलेगा।}
translate h DbDlLumbraNew {नए डेटाबेस के लिए, "लुम्ब्रा'स गीगाबेस ओटीबी, एसआई5 - स्किड 5.0" (या "ऑनलाइन"), या पीजीएन फाइलों में से एक डाउनलोड करें।}
translate h DbDlLumbraUpdate {डेटाबेस को अद्यतन करने के लिए, एक पीजीएन फ़ाइल डाउनलोड करें जैसे "ओटीबी आंशिक %d"। डेटाबेस में पहले से मौजूद गेम्स को छोड़ दिया गया है।}
translate h DbDlLumbraThenChoose {जब डाउनलोड समाप्त हो जाए, तो आप डाउनलोड की गई फ़ाइल चुनेंगे।}
translate h DbDlLumbraWaiting {डाउनलोड समाप्त होने पर ओके पर क्लिक करें, फिर डाउनलोड की गई फ़ाइल चुनें।}
translate h DbDlLumbraFiles {लुम्ब्रा की गीगाबेस फ़ाइलें}
translate h DbDlChooseFile {डाउनलोड की गई लुम्ब्रा की गीगाबेस फ़ाइल चुनें}
translate h DbImportTwicLatest {आयात TWIC (नवीनतम)}
translate h DbImportTwicCurrentYear {आयात TWIC (चालू वर्ष)}
translate h DbImportTwicAll {आयात TWIC (सभी मुद्दे)}
translate h DbDlTwicChecking {नवीनतम TWIC मुद्दे की जाँच कर रहा है...}
translate h DbDlTwicProgress {TWIC डाउनलोड हो रहा है #%d (%d में से %d)...}
translate h DbDlTwicUnpacking {TWIC को अनपैक करना और विलय करना #%d (%d का %d)...}
translate h DbDlTwicMissing {%d में से %d TWIC अंक डाउनलोड नहीं किए जा सके:
%s

डाउनलोड किए गए अंक आयात करें?}

# Import games (skip duplicates):
translate h ImportInto {इसमें आयात करें:}
translate h ImportStripComments {आयातित खेलों से टिप्पणियाँ हटाएँ}
translate h Clipbase {क्लिपबेस}
translate h NoWritableDatabases {कोई लिखने योग्य डेटाबेस खुला नहीं है. कृपया पहले एक डेटाबेस खोलें या बनाएं।}
translate h Imported {आयातित}
translate h Updated {अद्यतन}
translate h Into {में}
translate h Skipped {छोड़ा गया}
translate h DuplicateGame {डुप्लिकेट गेम}
translate h DuplicateGames {डुप्लिकेट गेम}
translate h PgnErrorsWarnings {पीजीएन त्रुटियाँ/चेतावनियाँ:}
translate h NoPgnErrorsWarnings {बिना पीजीएन त्रुटियों या चेतावनियों के।}
translate h NoPgnGameFound {चिपकाने वाले टेक्स्ट में कोई पीजीएन गेम नहीं है।}
translate h AddGamesConfirm {%1$d गेम को डेटाबेस "%2$s" में जोड़ें?}
translate h NoGameSelected {सूची में कोई खेल नहीं चुना गया है}
translate h GameCopied {गेम को क्लिपबोर्ड पर कॉपी किया गया}
translate h GamesCopied {%d गेम को क्लिपबोर्ड पर कॉपी किया गया}
translate h GamePasted {गेम को क्लिपबोर्ड से पेस्ट किया गया}
translate h GamesPasted {%d गेम क्लिपबोर्ड से चिपकाए गए}

# Standard error messages:
translate h ErrNotOpen {यह एक खुला डेटाबेस नहीं है.}
translate h ErrReadOnly {यह डेटाबेस केवल पढ़ने योग्य है; इसे बदला नहीं जा सकता.}
translate h ErrSearchInterrupted {खोज बाधित हुई; परिणाम अधूरे हैं.}
translate h ErrNoClockComments {इस गेम में कोई [%clk] घड़ी टिप्पणियाँ नहीं मिलीं।  इस सुविधा का उपयोग करने के लिए टिप्पणी विंडो (Ctrl+E) के माध्यम से घड़ी का समय जोड़ें।}
translate h WebInterfaceMissing {वेब इंटरफ़ेस (स्किड-वेब) इस इंस्टॉलेशन का हिस्सा नहीं है। यह संस्करण 5.1.4.88 के बाद रिलीज़ पैकेज के साथ आता है।}
translate h WebInterfaceFailed {वेब इंटरफ़ेस प्रारंभ नहीं हो सका:}
translate h WebInterfaceOpenBases {स्किडकम्युनिटी में खुलने वाले डेटाबेस वेब इंटरफ़ेस में केवल-पढ़ने के लिए खुलते हैं। ब्राउज़र से गेम को सेव करने के लिए, पहले यहां डेटाबेस को बंद करें।\n\nब्राउज़र में खोला गया डेटाबेस तब तक यहां नहीं खोला जा सकता जब तक कि वेब इंटरफ़ेस बंद न हो जाए।}
translate h WebInterfaceOpenBasesWin {स्किडकम्युनिटी में खुले डेटाबेस को वेब इंटरफ़ेस में नहीं खोला जा सकता है। ब्राउज़र में किसी एक का उपयोग करने के लिए, पहले इसे यहां बंद करें।\n\nब्राउज़र में खोला गया डेटाबेस तब तक यहां नहीं खोला जा सकता जब तक कि वेब इंटरफ़ेस बंद न हो जाए।}
translate h ErrFileInUse {त्रुटि: फ़ाइल पहले से ही उपयोग में है. कृपया इस डेटाबेस का उपयोग करने वाले किसी अन्य एप्लिकेशन को बंद करें।}

# Drag and drop
translate h DndCannotOpenUri {यूआरआई नहीं खोला जा सकता}
translate h DndInvalidUri {अमान्य यूआरआई}
translate h DndUriRejected {यूआरआई अस्वीकृत}
translate h DndUriRejectedDetail {स्किड डेटाबेस (.si5, .si4, .si3), या PGN/EPD फ़ाइलें।}
translate h DndEmptyUriList {हटाई गई यूआरआई सूची में कोई फ़ाइल नहीं मिली}
translate h DndOwnerDidntRespond {ड्रॉप विफल: चयन स्वामी ने कोई उत्तर नहीं दिया}




# Game information:
translate h twin {जुड़वां}
translate h deleted {हटाए गए}
translate h comment {टिप्पणी}
translate h hidden {छिपा हुआ}
translate h LastMove {आखिरी चाल}
translate h NextMove {अगला}
translate h GameStart {खेल की शुरुआत}
translate h LineStart {लाइन की शुरुआत}
translate h GameEnd {खेल का अंत}
translate h LineEnd {पंक्ति का अंत}

# Player information:
translate h PInfoAll {<b>सभी</b> खेलों के परिणाम}
translate h PInfoFilter {<b>फ़िल्टर</b> गेम्स के परिणाम}
translate h PInfoAgainst {परिणाम विरुद्ध}
translate h PInfoMostWhite {सफेद के रूप में सबसे आम उद्घाटन}
translate h PInfoMostBlack {ब्लैक के रूप में सबसे आम उद्घाटन}
translate h PInfoRating {रेटिंग इतिहास}
translate h PInfoBio {जीवनी}
translate h PInfoEditInfo {जानकारी संपादित करें}
translate h PInfoEloFile {फ़ाइल}

# Tablebase information:
translate h Draw {ड्रा}
translate h with {साथ}
translate h only {केवल}
translate h lose {हार}
translate h loses {हारता है}

# Tip of the day:
translate h Tip {बख्शीश}
translate h TipAtStartup {स्टार्टअप पर टिप}
translate h TipConvertPGN {आप पीजीएन फ़ाइलों को परिवर्तित करके बेहतर प्रदर्शन प्राप्त कर सकते हैं}

# Tree window menus:
menuText h TreeFile "फ़ाइल" 0
menuText h TreeFileFillWithBase "आधार के साथ कैश भरें" 0 {वर्तमान आधार में सभी गेम के साथ कैश फ़ाइल भरें}
menuText h TreeFileFillWithGame "खेल के साथ कैश भरें" 0 {वर्तमान आधार में वर्तमान गेम के साथ कैश फ़ाइल भरें}
menuText h TreeFileSetCacheSize "कैचे आकार" 0 {कैश आकार सेट करें}
menuText h TreeFileCacheInfo "कैश जानकारी" 0 {कैशे उपयोग के बारे में जानकारी प्राप्त करें}
menuText h TreeFileSave "कैश फ़ाइल सहेजें" 0 {ट्री कैश (.stc) फ़ाइल सहेजें}
menuText h TreeFileFill "कैश फ़ाइल भरें" 0 \
  {कैश फ़ाइल को सामान्य प्रारंभिक स्थितियों से भरें}
menuText h TreeFileBest "सर्वश्रेष्ठ खेलों की सूची" 0 {सर्वश्रेष्ठ ट्री गेम्स की सूची दिखाएँ}
menuText h TreeFileGraph "ग्राफ़ विंडो" 0 {इस पेड़ की शाखा के लिए ग्राफ़ दिखाएँ}
menuText h TreeFileCopy "ट्री टेक्स्ट को क्लिपबोर्ड पर कॉपी करें" 1 \
  {ट्री आँकड़ों को क्लिपबोर्ड पर कॉपी करें}
menuText h TreeFileClose "ट्री विंडो बंद करें" 0 {पेड़ की खिड़की बंद करें}
menuText h TreeMask "नकाब" 0
menuText h TreeMaskNew "नया" 0 {नया मुखौटा}
menuText h TreeMaskOpen "खुला" 0 {मुखौटा खोलो}
menuText h TreeMaskOpenRecent "हाल ही वाला खोलें" 0 {हालिया मास्क खोलें}
menuText h TreeMaskSave "बचाना" 0 {मुखौटा बचाओ}
menuText h TreeMaskClose "बंद करना" 0 {मुखौटा बंद करो}
menuText h TreeMaskFillWithGame "खेल से भरें" 0 {खेल के साथ मुखौटा भरें}
menuText h TreeMaskFillWithBase "आधार भरें" 0 {बेस में सभी खेलों के साथ मास्क भरें}
menuText h TreeMaskInfo "जानकारी" 0 {वर्तमान मास्क के आँकड़े दिखाएँ}
menuText h TreeMaskDisplay "मुखौटा मानचित्र प्रदर्शित करें" 0 {मास्क डेटा को ट्री रूप में दिखाएँ}
menuText h TreeMaskSearch "खोज" 0 {वर्तमान मास्क में खोजें}
menuText h TreeSort "क्रम से लगाना" 0
menuText h TreeSortAlpha "वर्णमाला" 0
menuText h TreeSortECO "ईसीओ कोड" 0
menuText h TreeSortFreq "आवृत्ति" 0
menuText h TreeSortScore "अंक" 0
menuText h TreeOpt "विकल्प" 0
menuText h TreeOptSlowmode "धीमा मोड" 0 {अपडेट के लिए धीमा मोड (उच्च सटीकता)}
menuText h TreeOptFastmode "तेज़ मोड" 0 {अपडेट के लिए तेज़ मोड (कोई स्थानांतरण स्थानांतरण नहीं)}
menuText h TreeOptFastAndSlowmode "तेज़ और धीमी मोड" 0 {अपडेट के लिए फास्ट मोड और फिर स्लो मोड}
menuText h TreeOptStartStop "स्वतः ताज़ा होना" 0 {ट्री विंडो की स्वचालित रीफ़्रेशिंग को टॉगल करता है}
menuText h TreeOptLock "ताला" 0 {ट्री को वर्तमान डेटाबेस में लॉक/अनलॉक करें}
menuText h TreeOptAutoLoadMask "अंतिम मास्क को स्वतः लोड करें" 0 \
  {ट्री विंडो खुलने पर सबसे हाल ही में उपयोग किया गया मास्क स्वचालित रूप से खोलें}
menuText h TreeOptTraining "प्रशिक्षण" 0 {ट्री प्रशिक्षण मोड चालू/बंद करें}
menuText h TreeOptDepth "गहराई ले जाएँ" 0 {पेड़ में प्रदर्शित करने के लिए आधी चालों की संख्या (1-4)}
menuText h TreeOptAutosave "कैश फ़ाइल को स्वतः सहेजें" 0 \
  {ट्री विंडो बंद करते समय कैश फ़ाइल को स्वतः सहेजें}
menuText h TreeHelp "मदद" 0
menuText h TreeHelpTree "वृक्ष सहायता" 0
menuText h TreeHelpIndex "सहायता सूचकांक" 0
menuText h TreeFindGames "टिप्पणी वाले खेल खोजें" 0 {उन खेलों की सूची बनाएं जहां यह चाल टिप्पणी के साथ खेली गई थी}
translate h SaveCache {कैश सहेजें}
translate h Training {प्रशिक्षण}
translate h PlayFromHere {यहां से खेलें}
translate h PlayFromHereHelp {इंजन तब प्रतिक्रिया करता है जब समय या गहराई सीमा पहले पूरी हो जाती है। शून्य का मतलब उस क्षेत्र के लिए कोई सीमा नहीं है।}
translate h PlayFromHereLimit {समय और गहराई सीमा निर्धारित करें}
translate h PlayFromHereBusy {पहले वर्तमान समीक्षा समाप्त करें या गेम समाप्त करें।}
translate h TreeTrainingEndOfLine {पंक्ति के अंत तक पहुँच गया.}
translate h TreeTrainingMoveNotInBase {यह कदम डेटाबेस में नहीं है.}
translate h LockTree {ताला}
translate h TreeDepth {पेड़ की गहराई (आधी चाल):}
translate h TreeLocked {बंद}
translate h TreeTimingSearch {खोज}
translate h TreeTimingStats {आँकड़े}
translate h TreeBest {श्रेष्ठ}
translate h TreeBestGames {सर्वश्रेष्ठ वृक्ष खेल}
translate h TreeFindAnyAnn {कोई भी टिप्पणी}
translate h TreeFindStalePos {वर्तमान स्थिति अब एनोटेट की गई ट्री स्थिति से मेल नहीं खाती।\nउस पर वापस जाएं और पुनः प्रयास करें।}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate h TreeTitleRow \
  {मूव(एं) ईसीओ फ्रीक्वेंसी स्कोर एवएलो पर्फ avLen एवीवर्ष %ड्रॉ %जीत}
translate h TreeTotal {कुल}
translate h TreeWindowTitle {पेड़}
translate h DoYouWantToSaveFirst {क्या आप पहले बचत करना चाहते हैं?}
translate h AddToMask {मास्क में जोड़ें}
translate h RemoveFromMask {मास्क से हटाएँ}
translate h AddThisMoveToMask {इस कदम को मास्क में जोड़ें}
translate h SearchMask {मास्क में खोजें}
translate h DisplayMask {प्रदर्शन मुखौटा}
translate h Nag {नाग कोड}
translate h Marker {निशान}
translate h Include {शामिल करना}
translate h Exclude {बहिष्कृत करें}
translate h MainLine {मुख्य लाइन}
translate h Bookmark {बुकमार्क}
translate h NewLine {नई लाइन}
translate h ToBeVerified {सत्यापित किया जाना है}
translate h ToTrain {प्रशिक्षित करना}
translate h Dubious {संदिग्ध}
translate h ToRemove {दूर करना।}
translate h NoMarker {कोई मार्कर नहीं}
translate h ColorMarker {रंग}
translate h WhiteMark {सफ़ेद}
translate h GreenMark {हरा}
translate h YellowMark {पीला}
translate h BlueMark {नीला}
translate h RedMark {लाल}
translate h CommentMove {टिप्पणी चाल}
translate h CommentPosition {टिप्पणी स्थिति}
translate h AddMoveToMaskFirst {पहले मास्क में मूव जोड़ें}
translate h OpenAMaskFileFirst {सबसे पहले एक मास्क फ़ाइल खोलें}
translate h Positions {स्थितियां}
translate h Moves {चालें}

# Finder window:
menuText h FinderFile "फ़ाइल" 0
menuText h FinderFileSubdirs "उपनिर्देशिकाओं में देखें" 0
menuText h FinderFileClose "फ़ाइल खोजक बंद करें" 0
menuText h FinderSort "क्रम से लगाना" 0
menuText h FinderSortType "प्रकार" 0
menuText h FinderSortSize "आकार" 0
menuText h FinderSortMod "संशोधित" 0
menuText h FinderSortName "नाम" 0
menuText h FinderSortPath "पथ" 0
menuText h FinderTypes "प्रकार" 0
menuText h FinderTypesScid "स्किड डेटाबेस" 0
menuText h FinderTypesOld "पुराने प्रारूप वाले स्किड डेटाबेस" 0
menuText h FinderTypesPGN "पीजीएन फ़ाइलें" 0
menuText h FinderTypesEPD "ईपीडी फ़ाइलें" 0
menuText h FinderTypesRep "प्रदर्शनों की सूची फ़ाइलें" 0
menuText h FinderHelp "मदद" 0
menuText h FinderHelpFinder "फ़ाइल खोजक सहायता" 0
menuText h FinderHelpIndex "सहायता सूचकांक" 0
translate h FileFinder {फ़ाइल खोजक}
translate h FinderDir {निर्देशिका}
translate h FinderDirs {निर्देशिका}
translate h FinderFiles {फ़ाइलें}
translate h FinderUpDir {ऊपर}
translate h FinderCtxOpen {खुला}
translate h FinderCtxBackup {बैकअप}
translate h FinderCtxCopy {प्रतिलिपि}
translate h FinderCtxMove {कदम}
translate h FinderCtxDelete {मिटाना}

# Player finder:
menuText h PListFile "फ़ाइल" 0
menuText h PListFileUpdate "अद्यतन" 0
menuText h PListFileClose "प्लेयर खोजक बंद करें" 0
menuText h PListSort "क्रम से लगाना" 0
menuText h PListSortName "नाम" 0
menuText h PListSortElo "एलो" 0
menuText h PListSortGames "खेल" 0
menuText h PListSortOldest "सबसे पुराने" 0
menuText h PListSortNewest "नवीनतम" 2

# Tournament finder:
menuText h TmtFile "फ़ाइल" 0
menuText h TmtFileUpdate "अद्यतन" 0
menuText h TmtFileClose "टूर्नामेंट खोजक बंद करें" 0
menuText h TmtSort "क्रम से लगाना" 0
menuText h TmtSortDate "तारीख" 0
menuText h TmtSortPlayers "खिलाड़ी" 0
menuText h TmtSortGames "खेल" 0
menuText h TmtSortElo "एलो" 0
menuText h TmtSortSite "साइट" 0
menuText h TmtSortEvent "आयोजन" 1
menuText h TmtSortWinner "विजेता" 0
translate h TmtLimit "सूची सीमा"
translate h TmtMeanElo "मतलब एलो"
translate h TmtNone "कोई मेल खाता टूर्नामेंट नहीं मिला."

# Graph windows:
menuText h GraphFile "फ़ाइल" 0
menuText h GraphFileColor "रंगीन पोस्टस्क्रिप्ट के रूप में सहेजें..." 8
menuText h GraphFileGrey "ग्रेस्केल पोस्टस्क्रिप्ट के रूप में सहेजें..." 8
menuText h GraphFileClose "विंडो बंद" 6
menuText h GraphOptions "विकल्प" 0
menuText h GraphOptionsWhite "सफ़ेद" 0
menuText h GraphOptionsBlack "काला" 0
menuText h GraphOptionsBoth "दोनों" 1
menuText h GraphOptionsPInfo "प्लेयर जानकारी प्लेयर" 0
menuText h GraphOptionsEloFile "रेटिंग फ़ाइल से एलो" 0
menuText h GraphOptionsEloDB "डेटाबेस से एलो" 0
translate h GraphFilterTitle "फ़िल्टर ग्राफ़: स्थिति तक पहुँचने वाले खेलों का प्रतिशत"
translate h GraphAbsFilterTitle "फ़िल्टर ग्राफ़: खेलों की आवृत्ति"
translate h GraphWinPctTitle "फ़िल्टर ग्राफ़: वर्ष के अनुसार वर्तमान स्थिति पर जीत% (1-0 और 0-1)।"
translate h ConfigureFilter "वर्ष, रेटिंग और चाल के लिए एक्स-एक्सिस कॉन्फ़िगर करें"
translate h FilterEstimate "अनुमान लगाना"
translate h TitleFilterGraph "स्किड: फ़िल्टर ग्राफ़"
translate h WinPct "जीतना %"
translate h GraphLine "लाइन चार्ट"
translate h GraphBar "बार चार्ट"
translate h GraphPopup "पॉपअप बोर्ड"
translate h PgnVarClose {सभी प्रकार बंद करें}
translate h PgnVarOpen {सभी प्रकार खोलें}
translate h PgnEvaluate {मूल्यांकन करना}
translate h PgnSaveEval {मूल्यांकन सहेजें}
translate h PgnOptShort "लघु (3-पंक्ति) हेडर"
translate h PgnOptSymbols "प्रतीकात्मक टिप्पणियाँ"
translate h PgnOptIndentC "इंडेंट टिप्पणियाँ"
translate h PgnOptIndentV "इंडेंट विविधताएँ"
translate h PgnOptColumn "स्तंभ शैली (प्रति पंक्ति एक चाल)"
translate h PgnOptSpace "चाल संख्या के बाद स्थान"
translate h PgnOptStripMarks "रंगीन चौकोर/तीर कोड हटा दें"
translate h PgnOptBoldMainLine "मेन लाइन मूव्स के लिए बोल्ड टेक्स्ट का उपयोग करें"
translate h PgnOptCenter "केंद्र वर्तमान चाल"

# Analysis window:
translate h AddAllVariations {सभी विविधताएँ जोड़ें}
translate h AddMove {स्थानांतरण जोड़ें}
translate h RemoveMove {हटो हटाओ}
translate h Annotate {एन्नोटेट}
translate h FinishGame {खेल ख़त्म करो}
translate h StartEngine {इंजन प्रारंभ करें}
translate h LockEngine {इंजन को वर्तमान स्थिति में लॉक करें}
translate h AnalysisCommand {विश्लेषण आदेश}
translate h PreviousChoices {पिछला विकल्प}
translate h AnnotateTime {प्रति चाल समय सेकंड में.}
translate h AnnotateAll {दोनों पक्षों की चाल के लिए}
translate h AnnotateWhite {केवल सफेद चालों के लिए}
translate h AnnotateBlack {केवल काली चालों के लिए}
translate h AnnotateBlundersOnlyScoreChange {विश्लेषण रिपोर्ट में त्रुटि, स्कोर में/से परिवर्तन के साथ:}
translate h LowPriority {कम सीपीयू प्राथमिकता}
translate h ConfigureInformant {मुखबिर मूल्य}
translate h Informant!? {दिलचस्प कदम}
translate h Informant? {ख़राब चाल}
translate h Informant?? {बड़ी भूल}
translate h Informant?! {संदिग्ध कदम}
translate h Informant+= {सफेद रंग का थोड़ा फायदा है}
translate h Informant+/- {सफेद रंग का स्पष्ट लाभ है}
translate h Informant+- {सफेद को निर्णायक लाभ है}
translate h Informant+-- {सफेद रंग का जबरदस्त फायदा है}
translate h AnalysisAutoCommentTooltip {पूरे गेम के लिए AI कमेंट्री जेनरेट करें}
translate h MoveLabelBest {सर्वश्रेष्ठ}
translate h MoveLabelExcellent {उत्कृष्ट}
translate h MoveLabelGood {अच्छा}
translate h MoveLabelInaccuracy {अशुद्धि}
translate h MoveLabelMistake {गलती}
translate h MoveLabelBlunder {गंभीर गलती}
translate h MoveLabelBrilliant {शानदार}
translate h MoveLabelGreat {बहुत अच्छा}
translate h MoveLabelMiss {चूक}
translate h MoveLabelForced {बाध्य}
translate h MoveLabelBook {सिद्धांत}
translate h GameComment {खेल टिप्पणी}
translate h GameCommentTooltip {एनोटेटेड चालों के लिए गेम को स्कैन करें और एआई सारांश तैयार करें}
translate h ReviewGameButton {गेम समीक्षा}
translate h ReviewGameButtonTooltip {वर्तमान लाइन के हर चाल की समीक्षा करें और उसे वर्ग दें}
translate h ReviewMoveButton {चाल टिप्पणी}
translate h ReviewMoveButtonTooltip {यहाँ से खेली गई चाल को वर्ग दें और लिखें}
translate h ReviewSettings {समीक्षा सेटिंग्स}
translate h ReviewSettingsTooltip {Configure the review settings}
translate h ToolsWhatThreat {खतरा क्या है?}
translate h ToolsWhatThreatTooltip {इंजन से पूछें कि चाल वाला पक्ष किसकी धमकी दे रहा है}
translate h WhatThreatRunning {खतरे का विश्लेषण पहले से चल रहा है।}
translate h WhatThreatNoEngine {कोई इंजन कॉन्फ़िगर नहीं है। उपकरण -> इंजन सूची में से एक चुनें, या पहले इंजन विंडो खोलें।}
translate h WhatThreatNoPosition {देखने के लिए कोई स्थिति नहीं है।}
translate h WhatThreatNoMove {यहाँ टिप्पणी करने के लिए कोई चाल नहीं है। पहले खेल की किसी चाल पर जाएँ।}
translate h WhatThreatFailed {खतरे का विश्लेषण नहीं चल सका: %s}
translate h WhatThreatNothingForcing {%s के पास यहाँ कुछ भी बाध्यकारी नहीं है: कोई चाल सामग्री नहीं जीतती और न ही शह देती है।}
translate h ReviewVerifier {सत्यापन इंजिन}
translate h ReviewVerifierOff {बंद (कोई सत्यापन नहीं)}
translate h ReviewVarLines {लिखने के लिए वेरिएशन}
translate h ReviewVarCp {वेरिएशन अंतर (cp)}
translate h ReviewReplaceMarks {परस्पर विरोधी अंक और मूल्यांकन बदलें}
translate h ReviewLabelsTab {लेबल}
translate h ReviewLabelsIntro {ये चुनते हैं कि समीक्षा गेम की चाल टिप्पणियों में कौन से शब्द लिखती है (गेम समीक्षा, बैच एनोटेट और मूव टिप्पणी समान रूप से); [%eवैल …] हमेशा लिखा जाता है; इन बक्सों से बोर्ड के निशान नहीं बदले जाते।}
translate h ReviewLabelDescBest {शीर्ष चाल, इंजन की पहली पसंद}
translate h ReviewLabelDescExcellent {एक चूक, 2% से कम जीतने की संभावना खो गई}
translate h ReviewLabelDescGood {एक चूक, 2-5% जीतने का मौका खो गया}
translate h ReviewLabelDescInaccuracy {एक त्रुटि, 5-10% जीतने का मौका खो गया}
translate h ReviewLabelDescMistake {एक त्रुटि, 10-20% जीतने का मौका खो गया}
translate h ReviewLabelDescBlunder {एक त्रुटि, 20% या अधिक जीतने का मौका खो गया}
translate h ReviewLabelDescBrilliant {एक ठोस बलिदान, शीर्ष चाल और पहले से ही जीतना नहीं}
translate h ReviewLabelDescGreat {एकमात्र चाल खेल को बनाए रखती है या खोई हुई स्थिति को बचाती है}
translate h ReviewLabelDescMiss {एक विजयी लाभ को दूर फेंक दिया गया}
translate h ReviewLabelDescForced {एकमात्र कानूनी कदम, कोई अन्य कदम खेलने योग्य नहीं}
translate h ReviewLabelDescBook {एक पुस्तक चाल, आरंभिक पुस्तक का अनुसरण करती है}
translate h ReviewMoveWait {समीक्षा गहराई की प्रतीक्षा करें}
translate h ReviewMovetime {समय सीमा (ms)}
translate h ReviewCloudAdopted {%s from the cloud}
translate h ReviewCloudEval {Cloud pre-pass}
translate h ReviewEstimatedRating {प्रदर्शन रेटिंग (इस खेल से)}
translate h ReviewOpeningMoves {खुलने की चाल}
translate h ReviewFromPreset {%s (इंजन प्रीसेट से)}
translate h ReviewProgress {स्थिति %s / %s की समीक्षा हो रही है}
translate h ReviewWaitForDepth {गहराई %s की प्रतीक्षा}
translate h ReviewFailed {समीक्षा विफल: %s}
translate h ReviewCoach {कोच की टिप्पणी}
translate h ReviewCoachProgress {%2$s में से %1$s पर टिप्पणी · पाठ %4$s में से %3$s}
translate h ReviewCoachStreamWaiting {उत्तर की प्रतीक्षा में...}
translate h ReviewWriting {समीक्षा लिखी जा रही है...}
translate h ReviewCoachSettings {कोच सेटिंग्स...}
translate h ReviewTab {समीक्षा}
translate h ReviewCoachTab {प्रशिक्षक}
translate h CoachRequestCeilingLabel {कुल समय सीमा (सेकंड):}
translate h CoachRequestCeilingHint {इतनी देर के बाद पूरा अनुरोध रोक दिया जाता है, भले ही वह अभी भी उत्तर दे रहा हो। कोई भी सीमा धीमे मॉडल को समाप्त होने की अनुमति नहीं देती, चाहे उसे कितना भी समय लगे।}
translate h CoachCeilingNoLimit {कोई सीमा नहीं}
translate h CoachIdleTimeoutLabel {(मिनटों तक) कोई उत्तर न मिलने पर हार मान लें:}
translate h CoachIdleTimeoutHint {यदि इतने मिनटों तक कोई डेटा नहीं आता है तो अनुरोध रोक दिया जाता है और पुनः प्रयास किया जाता है (0 इसे बंद कर देता है)। उपरोक्त कुल समय सीमा अभी भी आने वाले उत्तर को रोक सकती है।}
translate h CoachEffortLabel {तर्क प्रयास:}
translate h CoachEffortOllamaHint {इस मॉडल के लिए ओलामा की थिंक सेटिंग।}
translate h CoachEffortOllamaUnreadHint {मॉडल के सोच नियंत्रण को पढ़ा नहीं जा सका; सत्य या असत्य को ओलामा की विचार सेटिंग के रूप में भेजा जाता है।}
translate h CoachEffortOpenAIHint {इस मॉडल के लिए यह समापन बिंदु मान स्वीकार करता है। जिस मान को वह स्वीकार नहीं करता वह अनुरोध को विफल कर सकता है।}
translate h CoachEffortOpenAIUnknownHint {यह समापन बिंदु अपने तर्क स्तरों का विज्ञापन नहीं करता है; ये सामान्य नाम हैं, कोई गारंटीशुदा सूची नहीं।}
translate h CoachEffortPGSHint {Reasoning_effort के रूप में भेजा गया. मॉडल डिफ़ॉल्ट कुछ नहीं भेजता; जहां मॉडल इसका समर्थन करता है वहां कोई भी सोचना बंद नहीं करता है, और उच्च स्तर अधिक सोच के लिए कहते हैं।}
translate h CoachEffortPGSThinkOff {इस मॉडल के लिए प्रलेखित: यह डिफ़ॉल्ट रूप से नहीं सोचता है; सोच को चालू करने के लिए उच्च या अधिकतम चुनें।}
translate h CoachEffortPGSThinkOn {इस मॉडल के लिए दस्तावेज़ीकृत: यह डिफ़ॉल्ट रूप से सोचता है; त्वरित, सीधे उत्तर के लिए कोई नहीं चुनें।}
translate h CoachThinkingLevelLabel {सोच का स्तर:}
translate h CoachThinkingBudgetLabel {सोच बजट:}
translate h CoachEffortGeminiLevelHint {मॉडल जवाब देने से पहले कितना सोच सकता है.}
translate h CoachEffortGeminiBudgetHint {मॉडल सोचने में खर्च कर सकता है, या जहां मॉडल इसकी अनुमति देता है वहां सोचने को बंद करने के लिए 0 टोकन खर्च कर सकता है।}
translate h CoachEffortDeepSeekHint {इस अनुरोध के लिए डीपसीक का तर्कपूर्ण प्रयास।}
translate h CoachModelsLoading {मॉडल लोड हो रहे हैं...}
translate h CoachModelsNeedKey {मॉडल सूची लोड करने के लिए पहले एक एपीआई कुंजी दर्ज करें।}
translate h CoachModelsNeedEndpoint {मॉडल सूची लोड करने के लिए पहले एक समापन बिंदु दर्ज करें।}
translate h CoachModelsFailed {से मॉडल सूची लोड नहीं की जा सकी}
translate h CoachPresetLabel {पूर्व निर्धारित:}
translate h CoachPresetSaveAs {के रूप रक्षित करें...}
translate h CoachPresetUpdate {अद्यतन}
translate h CoachPresetDelete {मिटाना}
translate h CoachPresetName {पूर्व निर्धारित नाम:}
translate h CoachPresetSaveTitle {प्रीसेट सहेजें}
translate h ReviewCoachNoModel {कोच की टिप्पणी चालू है, लेकिन कोई मॉडल कॉन्फ़िगर नहीं है। समीक्षा सेटिंग्स खोलें और प्रदाता तथा मॉडल चुनने के लिए Coach टैब चुनें।}
translate h ReviewCoachKept {समीक्षा रद्द: %2$s में से %1$s कोच टिप्पणियाँ रखी गईं।}
translate h ReviewCoachFailed {कोच गद्य: %s में से %s उत्तर विफल रहे; %s गद्य के साथ वापस आये। पहली विफलता थी: %s}
translate h ReviewCoachDiscarded {समीक्षा पूरी हुई, लेकिन कोच की टिप्पणी हटा दी गई: मॉडल के लिखते समय दूसरा खेल खोला गया।}
translate h ReviewCoachSummaryLabel {सारांश}
translate h ReviewCoachLevelLabel {स्तर}
translate h ReviewCoachOpeningLabel {प्रारंभिक}
translate h ReviewCoachOpeningPhase {उद्घाटन चरण}
translate h ReviewCoachMiddlegamePhase {मध्य खेल चरण}
translate h ReviewCoachEndgamePhase {खेल समाप्ति चरण}
translate h ReviewCoachPhase {चाल %d-%d - सटीकता W %.1f%% B %.1f%%, ACPL W %d B %d।}
translate h ReviewReportMarker {खेल समीक्षा}
translate h ReviewReportSide {%s: %s%% सटीकता, ACPL %d}
translate h ReviewReportKeyMoments {मुख्य क्षण: %s}
translate h ReviewReportPhases {चरण: %s}
translate h ReviewReportPhase {%s चलता है %d-%d (%s %.1f / %s %.1f)}
translate h ReviewReportOpening {उद्घाटन}
translate h ReviewReportMiddlegame {बीच का खेल}
translate h ReviewReportEndgame {एंडगेम}
translate h TimeMs {समय(एमएस)}


# Book window
translate h Book {किताब}
translate h OtherBookMoves {विरोधी की किताब}
translate h OtherBookMovesTooltip {ऐसी चालें जिनका प्रतिद्वंद्वी के पास उत्तर हो}
translate h Alphabetical {वर्णानुक्रम}
translate h BookCount {किताबें}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate h ObrBookMove {कदम}
translate h ObrBookGames {खेल}
translate h ObrBookFrequency {आवृत्ति}
translate h ObrBookScore {अंक}
translate h ObrBookWDB {डब्ल्यू/डी/बी%}
translate h ObrBookElo {एलो}
translate h ObrBookPerf {पर्फ़}
translate h ObrBookNoStats {(कोई आँकड़े नहीं)}
translate h ObrBookDetail {%s  %d खेल (आवृत्ति %.1f%%): +%d =%d -%d (सफ़ेद/ड्रा/काला) स्कोर %.1f%%  एलो %s  पर्फ़ %s  रंग %s  झंडे 0x%02X}
translate h ObrColourRed {लाल}
translate h ObrColourBlue {नीला}
translate h ObrColourGreen {हरा}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate h CtgChooseSource {CTG पुस्तक (.ctg) चुनें: इसकी .cto और .ctb फ़ाइलें एक ही फ़ोल्डर में होनी चाहिए}
translate h CtgChooseDest {चुनें कि ओबीआर पुस्तक को कहाँ सहेजना है (.obr)}
translate h CtgConverting {परिवर्तित}
translate h CtgConvertDone {पुस्तक सहेजी गई:}

# Configure Engines dialog:
translate h EngineList {इंजन कॉन्फ़िगर करें}
translate h EngineName {नाम}
translate h EngineCmd {आज्ञा}
translate h EngineArgs {पैरामीटर}
translate h EngineLimits {सीमाएँ}
translate h EngineLimitsHint {खाली छोड़ने का अर्थ है कोई सीमा नहीं।}
translate h EngineLimitsInvalid {गहराई 1-500 और समय सीमा 1-3600000 मि.से. होनी चाहिए; खाली छोड़ने का अर्थ है कोई सीमा नहीं।}
translate h EngineDir {निर्देशिका}
translate h EngineElo {एलो}
translate h EngineTime {तारीख}
translate h EngineNew {नया}
translate h EngineEdit {संपादन करना}
translate h EngineRequired {जो बोल्ड में हैं वें फ़ील्ड आवश्यक हैं; अन्य वैकल्पिक हैं}
translate h EngineNameInUse {%s नाम का इंजन पहले से मौजूद है। इसे %s के रूप में सहेजें?}
translate h EngineProtocol {संचार प्रोटोकॉल}
translate h EngineNotation {चालों का अंकन}
translate h EngineFlipEvaluation {मूल्यांकन परिप्रेक्ष्य पलटें}
translate h EngineShowLog {संचार लॉग दिखाएँ}
translate h EboardGuideReplay {ई-बोर्ड: गाइडेड रीप्ले}
translate h EboardGuideReplayTip {एक बार जब आप चाल चल लें तो बोर्ड की रोशनी शुरू हो जाए, खेल की अगली चाल पर आगे बढ़ें}
translate h EboardGuidePause {ई-बोर्ड: अगली चाल से पहले रुकें (सेकंड)}
translate h EboardGuidePauseTip {एक कदम उठाने के बाद सोचने का समय, इससे पहले कि बोर्ड अगला कदम उठाए}
translate h EboardGuidePauseAnnotated {ई-बोर्ड: एनोटेटेड चालों पर रोकें}
translate h EboardGuidePauseAnnotatedTip {जब किसी चाल पर कोई टिप्पणी या एनोटेशन चिह्न (!!, !, !?, ?!, ?, ??) हो, तो अगली चाल पर प्रकाश डालने से पहले फॉरवर्ड की प्रतीक्षा करें}
translate h EngineNetworkd {दूरस्थ कनेक्शन स्वीकार करें}
translate h EngineSelect {वर्तमान इंजन का चयन करें}
translate h EngineAddLocal {एक स्थानीय इंजन जोड़ें}
translate h EngineAddRemote {एक रिमोट इंजन जोड़ें}
translate h EngineReload {वर्तमान इंजन को पुनः लोड करें}
translate h EngineClone {वर्तमान इंजन की एक प्रति बनाएँ}
translate h EngineDuplicate {प्रतिलिपि बनाएँ}
translate h EngineDelete {वर्तमान इंजन हटाएँ}
translate h EngineOpenWindow {इंजन विंडो खोलें}
translate h EngineShortcut {शॉर्टकट}
translate h EngineShortcutNone {कोई नहीं}
translate h EngineShortcutWindow {विंडो %s (%s)}
translate h EngineShortcutKeys {शॉर्टकट कुंजियाँ}
translate h EngineShortcutKeysHelp {वह कुंजी चुनें जो प्रत्येक इंजन विंडो को प्रारंभ करती है। परिवर्तन... दबाएँ, फिर वह कुंजी संयोजन जो आप चाहते हैं। किसी अन्य कमांड द्वारा पहले से ही उपयोग की गई कुंजी को अस्वीकार कर दिया गया है।}
translate h EngineShortcutChange {परिवर्तन...}
translate h EngineShortcutReset {F2 और F3 पर रीसेट करें}
translate h EngineShortcutPress {इंजन विंडो %s के लिए नया कुंजी संयोजन दबाएँ।\nएस्केप रद्द।}
translate h EngineShortcutInUse {कुंजी %s पहले से ही किसी अन्य कमांड द्वारा उपयोग की जाती है। दुसरे का चयन करें।}
translate h EngineShortcutUnsafe {एक फ़ंक्शन कुंजी, या एक कुंजी संयोजन चुनें जिसमें Ctrl, Alt या Command शामिल हो।}
translate h EngineShortcutReserved {वह कुंजी ऑपरेटिंग सिस्टम या टेक्स्ट संपादन द्वारा आरक्षित है। दुसरे का चयन करें।}

# PGN window menus:
menuText h PgnFile "फ़ाइल" 0
menuText h PgnFileCopy "गेम को क्लिपबोर्ड पर कॉपी करें" 0
menuText h PgnFilePrint "नत्थी करने के लिए छपे..." 0
menuText h PgnFileClose "पीजीएन विंडो बंद करें" 10
menuText h PgnOpt "प्रदर्शन" 0
menuText h PgnOptColor "रंग प्रदर्शन" 0
menuText h PgnOptShort "लघु (3-पंक्ति) हेडर" 0
menuText h PgnOptSymbols "प्रतीकात्मक टिप्पणियाँ" 1
menuText h PgnOptIndentC "इंडेंट टिप्पणियाँ" 0
menuText h PgnOptIndentV "इंडेंट विविधताएँ" 7
menuText h PgnOptColumn "स्तंभ शैली (प्रति पंक्ति एक चाल)" 1
menuText h PgnOptSpace "चाल संख्या के बाद स्थान" 1
menuText h PgnOptStripMarks "रंगीन चौकोर/तीर कोड हटा दें" 1
menuText h PgnOptBoldMainLine "मेन लाइन मूव्स के लिए बोल्ड टेक्स्ट का उपयोग करें" 4
menuText h PgnOptCenter "केंद्र वर्तमान चाल" 7
menuText h PgnColor "रंग" 0
menuText h PgnColorHeader "हेडर..." 0
menuText h PgnColorAnno "टिप्पणियाँ..." 0
menuText h PgnColorComments "टिप्पणियाँ..." 0
menuText h PgnColorVars "विविधताएं..." 0
menuText h PgnColorBackground "पृष्ठभूमि..." 0
menuText h PgnColorMain "मुख्य लाइन..." 0
menuText h PgnColorCurrent "वर्तमान चाल पृष्ठभूमि..." 1
menuText h PgnHelp "मदद" 0
menuText h PgnHelpPgn "पीजीएन सहायता" 0
menuText h PgnHelpIndex "अनुक्रमणिका" 0
translate h PgnWindowTitle {संकेतन - खेल %u}

# Notation pane (PGN window) button tooltips:
translate h TBLookupTooltip {लाइकेस पर टेबलबेस लुकअप}
translate h LichessEvalTooltip {वर्तमान स्थिति के लिए लाइकेस क्लाउड मूल्यांकन}
translate h LichessUploadTooltip {गेम को Lichess.org पर अपलोड करें}
translate h ChessComTooltip {Chess.com विश्लेषण बोर्ड में खुला खेल}
translate h ChessDBTooltip {ChessDB.cn में वर्तमान स्थिति खोलें}
translate h LichessOpenExTooltip {वर्तमान स्थिति के लिए लाइकेस ओपनिंग एक्सप्लोरर}
translate h LichessMonitorTooltip {लाइव अपडेट रोकें/फिर से शुरू करें}

# Crosstable window menus:
menuText h CrosstabFile "फ़ाइल" 0
menuText h CrosstabFileText "टेक्स्ट फ़ाइल पर प्रिंट करें..." 9
menuText h CrosstabFileHtml "HTML फ़ाइल पर प्रिंट करें..." 9
menuText h CrosstabFileClose "क्रॉसटेबल विंडो बंद करें" 0
menuText h CrosstabEdit "संपादन करना" 0
menuText h CrosstabEditEvent "आयोजन" 0
menuText h CrosstabEditSite "साइट" 0
menuText h CrosstabEditDate "तारीख" 0
menuText h CrosstabOpt "प्रदर्शन" 0
menuText h CrosstabOptAll "सभी नाटक के सभी" 0
menuText h CrosstabOptSwiss "स्विस" 0
menuText h CrosstabOptKnockout "नॉक आउट" 0
menuText h CrosstabOptAuto "ऑटो" 1
menuText h CrosstabOptAges "उम्र वर्षों में" 8
menuText h CrosstabOptNats "राष्ट्रीयताओं" 0
menuText h CrosstabOptRatings "रेटिंग" 0
menuText h CrosstabOptTitles "टाइटल" 0
menuText h CrosstabOptBreaks "टाई-ब्रेक स्कोर" 4
menuText h CrosstabOptDeleted "हटाए गए गेम शामिल करें" 8
menuText h CrosstabOptColors "रंग (केवल स्विस टेबल)" 0
menuText h CrosstabOptColumnNumbers "क्रमांकित कॉलम (केवल ऑल-प्ले-ऑल टेबल)" 2
menuText h CrosstabOptGroup "समूह स्कोर" 0
menuText h CrosstabSort "क्रम से लगाना" 0
menuText h CrosstabSortName "नाम" 0
menuText h CrosstabSortRating "रेटिंग" 0
menuText h CrosstabSortScore "अंक" 0
menuText h CrosstabColor "रंग" 0
menuText h CrosstabColorPlain "सादे पाठ" 0
menuText h CrosstabColorHyper "हाइपरटेक्स्ट" 0
menuText h CrosstabHelp "मदद" 0
menuText h CrosstabHelpCross "क्रॉसटेबल सहायता" 0
menuText h CrosstabHelpIndex "सहायता सूचकांक" 0
translate h SetFilter {फ़िल्टर सेट करें}
translate h AddToFilter {फ़िल्टर में जोड़ें}
translate h Swiss {स्विस}
translate h Category {वर्ग}

# Opening report window menus:
menuText h OprepFile "फ़ाइल" 0
menuText h OprepFileText "टेक्स्ट फ़ाइल पर प्रिंट करें..." 9
menuText h OprepFileHtml "HTML फ़ाइल पर प्रिंट करें..." 9
menuText h OprepFileOptions "विकल्प..." 0
menuText h OprepFileClose "रिपोर्ट विंडो बंद करें" 0
menuText h OprepFavorites "पसंदीदा" 1
menuText h OprepFavoritesAdd "रिपोर्ट जोड़ें..." 0
menuText h OprepFavoritesEdit "पसंदीदा रिपोर्ट संपादित करें..." 0
menuText h OprepFavoritesGenerate "रिपोर्ट जनरेट करें..." 0
menuText h OprepHelp "मदद" 0
menuText h OprepHelpReport "प्रारंभिक रिपोर्ट सहायता" 0
menuText h OprepHelpIndex "सहायता सूचकांक" 0

# Header search:
translate h HeaderSearch {शीर्षलेख खोज}
translate h EndSideToMove {खेल के अंत में आगे बढ़ने के लिए साइड}
translate h GamesWithNoECO {बिना ईसीओ वाले खेल?}
translate h GameLength {खेल की लंबाई}
translate h FindGamesWith {झंडों वाले गेम ढूंढें}
translate h StdStart {गैर-मानक शुरुआत}
translate h Promotions {प्रचार}
translate h Variations {बदलाव}
translate h Annotations {एनोटेशन}
translate h DeleteFlag {ध्वज हटाएँ}
translate h WhiteOpFlag {सफ़ेद उद्घाटन}
translate h BlackOpFlag {काला उद्घाटन}
translate h MiddlegameFlag {मध्य खेल}
translate h EndgameFlag {एंडगेम}
translate h NoveltyFlag {नवीनता}
translate h PawnFlag {प्यादे की संरचना}
translate h TacticsFlag {युक्ति}
translate h QsideFlag {क्वींससाइड खेल}
translate h KsideFlag {किंगसाइड प्ले}
translate h BrilliancyFlag {चमक}
translate h BlunderFlag {बड़ी भूल}
translate h UserFlag {उपयोगकर्ता}
translate h PgnContains {पीजीएन में पाठ शामिल है}
translate h PgnTag {टैग}
translate h TagContains {रोकना}
translate h TagValuesTip {इस टैग के सभी मान (उदाहरण के लिए, सभी एनोटेटर) और प्रत्येक के गेम की संख्या सूचीबद्ध करें}
translate h TagValuesNone {किसी भी गेम में "%s" टैग नहीं है।}
translate h TagValuesTotal {%1$s नाम, %2$s खेल}
translate h EcoCodesTotal {%1$s कोड, %2$s गेम}
translate h TagValuesWritten {पाठ के साथ}
translate h TagValuesReplaceTip {सूची में एक या अधिक नाम चुनें और उन्हें इस नाम से बदलें}
translate h TagValuesConfirm {टैग बदलें "%1$s" का %2$s खेल के लिए "%3$s"?}
translate h Variant {प्रकार}
translate h Annotator {व्याख्याकार}
translate h Cmnts {केवल एनोटेटेड गेम}

# Game list window:
translate h GlistNumber {संख्या}
translate h GlistWhite {सफ़ेद}
translate h GlistBlack {काला}
translate h GlistWElo {डब्ल्यू-एलो}
translate h GlistBElo {बी-एलो}
translate h GlistEvent {आयोजन}
translate h GlistSite {साइट}
translate h GlistRound {गोल}
translate h GlistDate {तारीख}
translate h GlistYear {वर्ष}
translate h GlistEDate {कार्यक्रम की तिथि}
translate h GlistResult {परिणाम}
translate h GlistLength {लंबाई}
translate h GlistCountry {देश}
translate h GlistECO {पर्यावरण}
translate h GlistOpening {प्रारंभिक}
translate h GlistEndMaterial {अंत-सामग्री}
translate h GlistDeleted {हटाए गए}
translate h GlistFlags {झंडे}
translate h GlistVars {बदलाव}
translate h GlistComments {टिप्पणियाँ}
translate h GlistAnnos {एनोटेशन}
translate h GlistStart {शुरू}
translate h GlistGameNumber {गेम नंबर}
translate h GlistAverageElo {औसत एलो}
translate h GlistRating {रेटिंग}
translate h GlistFindText {पाठ ढूंढना}
translate h GlistMoveField {कदम}
translate h GlistEditField {कॉन्फ़िगर}
translate h GlistAddField {जोड़ना}
translate h GlistDeleteField {निकालना}
translate h GlistWidth {चौड़ाई}
translate h GlistAlign {संरेखित}
translate h GlistAlignL {संरेखित करें: बाएँ}
translate h GlistAlignR {संरेखित करें: ठीक है}
translate h GlistAlignC {मध्य में संरेखित करें}
translate h GlistColor {रंग}
translate h GlistSep {सेपरेटर}
translate h GlistCurrentSep {-- मौजूदा --}
translate h GlistNewSort {नया}
translate h GlistAddToSort {जोड़ना}

# base sorting
translate h GsortSort {क्रम से लगाना...}
translate h GsortDate {तारीख}
translate h GsortYear {वर्ष}
translate h GsortEvent {आयोजन}
translate h GsortSite {साइट}
translate h GsortRound {गोल}
translate h GsortWhiteName {सफ़ेद नाम}
translate h GsortBlackName {काला नाम}
translate h GsortECO {पर्यावरण}
translate h GsortResult {परिणाम}
translate h GsortMoveCount {गिनती ले जाएँ}
translate h GsortAverageElo {औसत एलो}
translate h GsortCountry {देश}
translate h GsortDeleted {हटाए गए}
translate h GsortEventDate {कार्यक्रम की तिथि}
translate h GsortWhiteElo {सफ़ेद एलो}
translate h GsortBlackElo {ब्लैक एलो}
translate h GsortComments {टिप्पणियाँ}
translate h GsortVariations {बदलाव}
translate h GsortNAGs {एनएजी}
translate h GsortAscending {आरोही}
translate h GsortDescending {अवरोही}
translate h GsortAdd {जोड़ना}
translate h GsortStore {इकट्ठा करना}
translate h GsortLoad {भार}

# menu shown with right mouse button down on game list.
translate h GlistRemoveSelectedFromFilter {चयनित गेम्स को फ़िल्टर से हटाएँ}
translate h GlistExportSelected {चयनित गेम निर्यात करें...}
translate h GlistRemoveThisGameFromFilter  {इस गेम को फ़िल्टर से हटाएँ}
translate h GlistRemoveGameAndAboveFromFilter  {फ़िल्टर से गेम (और उसके ऊपर के सभी) को हटा दें}
translate h GlistRemoveGameAndBelowFromFilter  {फ़िल्टर से गेम (और उसके नीचे के सभी) को हटा दें}
translate h GlistDeleteGame {(अन)इस गेम को हटाएं}
translate h GlistDeleteAllGames {फ़िल्टर में सभी गेम हटाएं}
translate h GlistUndeleteAllGames {फ़िल्टर में सभी गेम को अनडिलीट करें}
translate h GlistMergeGameInBase {गेम को इसमें मर्ज करें}

# Maintenance window:
translate h DatabaseName {डेटाबेस का नाम:}
translate h TypeIcon {चिह्न टाइप करें:}
translate h NumOfGames {खेल:}
translate h NumDeletedGames {हटाए गए गेम:}
translate h NumFilterGames {फ़िल्टर में खेल:}
translate h YearRange {वर्ष सीमा:}
translate h RatingRange {रेटिंग रेंज:}
translate h Description {विवरण}
translate h Flag {झंडा}
translate h CustomFlags {कस्टम झंडे}
translate h DeleteCurrent {वर्तमान गेम हटाएं}
translate h DeleteFilter {फ़िल्टर गेम हटाएँ}
translate h DeleteAll {सभी गेम हटाएं}
translate h UndeleteCurrent {मौजूदा गेम को अनडिलीट करें}
translate h UndeleteFilter {फ़िल्टर गेम को हटाना रद्द करें}
translate h UndeleteAll {सभी गेम अनडिलीट करें}
translate h DeleteTwins {जुड़वां खेल हटाएँ}
translate h MarkCurrent {वर्तमान गेम को चिह्नित करें}
translate h MarkFilter {फ़िल्टर गेम्स को चिह्नित करें}
translate h MarkAll {सभी खेलों को चिह्नित करें}
translate h UnmarkCurrent {वर्तमान गेम को अचिह्नित करें}
translate h UnmarkFilter {फ़िल्टर गेम को अचिह्नित करें}
translate h UnmarkAll {सभी खेलों को अचिह्नित करें}
translate h Spellchecking {वर्तनी जाँच}
translate h Players {खिलाड़ी}
translate h Events {घटनाएँ}
translate h Sites {साइटों}
translate h Rounds {राउंड}
translate h DatabaseOps {डेटाबेस संचालन}
translate h ReclassifyGames {ईसीओ-वर्गीकृत खेल}
translate h CompactDatabase {कॉम्पैक्ट डेटाबेस}
translate h SortDatabase {डेटाबेस को क्रमबद्ध करें}
translate h AddEloRatings {एलो रेटिंग जोड़ें}
translate h AutoloadGame {ऑटोलोड गेम नंबर}
translate h StripTags {पीजीएन टैग हटाएं}
translate h StripTag {स्ट्रिप टैग}
translate h Cleaner {क्लीनर}
translate h CleanerHelp {स्किड क्लीनर वर्तमान डेटाबेस पर नीचे दी गई सूची से आपके द्वारा चुनी गई सभी रखरखाव क्रियाएं निष्पादित करेगा।
यदि आप उन कार्यों का चयन करते हैं तो ईसीओ वर्गीकरण और जुड़वां विलोपन संवाद में वर्तमान सेटिंग्स लागू होंगी।}
translate h CleanerConfirm {एक बार क्लीनर रखरखाव शुरू हो जाने के बाद, इसे बाधित नहीं किया जा सकता है!

आपके द्वारा चुने गए फ़ंक्शन और उनकी वर्तमान सेटिंग्स के आधार पर, बड़े डेटाबेस पर इसमें लंबा समय लग सकता है।

क्या आप वाकई अपने द्वारा चुने गए रखरखाव कार्यों को शुरू करना चाहते हैं?}
# Twinchecker
translate h TwinCheckUndelete {पलटने करने के लिए; "यू" दोनों को अनडिलीट करता है)}
translate h TwinCheckprevPair {पिछली जोड़ी}
translate h TwinChecknextPair {अगली जोड़ी}
translate h TwinChecker {स्किड: ट्विन गेम चेकर}
translate h TwinCheckTournament {टूर्नामेंट में खेल:}
translate h TwinCheckNoTwin {कोई जुड़वाँ नहीं}
translate h TwinCheckNoTwinfound {इस गेम के लिए किसी भी ट्विन का पता नहीं चला।\nइस विंडो का उपयोग करके जुड़वा बच्चों को न दिखाएं, आपको पहले "डिलीट ट्विन गेम..." फ़ंक्शन का उपयोग करना होगा।}
translate h TwinCheckTag {टैग साझा करें...}
translate h TwinCheckFound1 {स्किड को $result ट्विन गेम मिले}
translate h TwinCheckFound2 {और उनके डिलीट फ़्लैग सेट करें}
translate h TwinCheckNoDelete {इस डेटाबेस में हटाने के लिए कोई गेम नहीं हैं।}
translate h TwinCriteria1 {जुड़वां गेम ढूंढने के लिए आपकी सेटिंग्स संभावित रूप से समान चाल वाले गैर-जुड़वा गेम को जुड़वां के रूप में चिह्नित किए जाने की संभावना रखती हैं।}
translate h TwinCriteria2 {यह अनुशंसा की जाती है कि यदि आप "समान चाल" के लिए "नहीं" चुनते हैं, तो आपको रंग, घटना, साइट, दौर, वर्ष और महीने की सेटिंग्स के लिए "हां" का चयन करना चाहिए।\nक्या आप फिर भी जुड़वा बच्चों को जारी रखना और हटाना चाहते हैं?}
translate h TwinCriteria3 {यह अनुशंसा की जाती है कि आप "समान साइट", "समान दौर" और "समान वर्ष" सेटिंग्स में से कम से कम दो के लिए "हां" निर्दिष्ट करें।\nक्या आप फिर भी जुड़वाँ को जारी रखना और हटाना चाहते हैं?}
translate h TwinCriteriaConfirm {स्किड: ट्विन सेटिंग्स की पुष्टि करें}
translate h TwinChangeTag "निम्नलिखित गेम टैग बदलें:\n\n"
translate h AllocRatingDescription "यह कमांड इस डेटाबेस में गेम में एलो रेटिंग जोड़ने के लिए वर्तमान वर्तनी जांच फ़ाइल का उपयोग करेगा। जहां भी किसी खिलाड़ी की कोई वर्तमान रेटिंग नहीं है, लेकिन खेल के समय उसकी रेटिंग वर्तनी जांच फ़ाइल में सूचीबद्ध है, वह रेटिंग जोड़ दी जाएगी।"
translate h RatingOverride "मौजूदा गैर-शून्य रेटिंग को अधिलेखित करें"
translate h AddRatings "इसमें रेटिंग जोड़ें:"
translate h AddedRatings {स्किड ने $g गेम्स में $r Elo रेटिंग जोड़ी।}

#Bookmark editor
translate h NewSubmenu "नया सबमेनू"

# Comment editor:
translate h AnnotationSymbols  {एनोटेशन प्रतीक:}
translate h NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate h Comment {टिप्पणी:}
translate h Format {प्रारूप}
translate h Bold {बोल्ड}
translate h Italic {तिरछा}
translate h Underline {रेखांकन}
translate h TextColor {पाठ का रंग...}
translate h CommentDefaultColor {डिफ़ॉल्ट टिप्पणी रंग...}
translate h CommentFont {फ़ॉन्ट...}
translate h RemoveFormatting {फ़ॉर्मेटिंग हटाएँ}
translate h Family {परिवार}
translate h Size {आकार}
translate h FontSizeWarning {फ़ॉन्ट का आकार एक धनात्मक पूर्णांक होना चाहिए.}
translate h Green {हरा}
translate h Blue {नीला}
translate h Red {लाल}
translate h Brown {भूरा}
translate h CustomColor {कस्टम रंग...}
translate h InsertMark {निशान डालें}
translate h InsertMarkHelp {चिह्न डालें/हटाएँ: रंग, प्रकार, वर्ग चुनें।
तीर डालें/निकालें: दो वर्गों पर राइट-क्लिक करें।}

# Nag buttons in comment editor:
translate h GoodMove {अच्छा कदम}
translate h PoorMove {ख़राब चाल}
translate h ExcellentMove {बेहतरीन कदम}
translate h Blunder {बड़ी भूल}
translate h InterestingMove {दिलचस्प कदम}
translate h DubiousMove {संदिग्ध कदम}
translate h WhiteDecisiveAdvantage {सफेद को निर्णायक लाभ है}
translate h BlackDecisiveAdvantage {ब्लैक को निर्णायक बढ़त हासिल है}
translate h WhiteClearAdvantage {सफेद रंग का स्पष्ट लाभ है}
translate h BlackClearAdvantage {काले रंग का स्पष्ट लाभ है}
translate h WhiteSlightAdvantage {सफेद रंग का थोड़ा फायदा है}
translate h BlackSlightAdvantage {काले रंग का थोड़ा फायदा है}
translate h WhiteCrushing {सफेद रंग का जबरदस्त फायदा है}
translate h BlackCrushing {काले रंग का जबरदस्त फायदा है}
translate h Equality {समानता}
translate h Unclear {अस्पष्ट}
translate h Diagram {आरेख}
translate h OnlyMove {केवल हिलो}
translate h ActiveEquality {समान अवसर, सक्रिय स्थिति}
translate h WhiteInitiative {व्हाइट के पास पहल है}
translate h BlackInitiative {ब्लैक के पास पहल है}
translate h WhiteAttack {व्हाइट पर हमला है}
translate h BlackAttack {ब्लैक पर आक्रमण है}
translate h BetterIs {बेहतर है}
translate h WorseMove {इससे भी बदतर कदम}
translate h EquivalentMove {समतुल्य चाल}

# Board search:
translate h BoardSearch {बोर्ड खोज}
translate h FilterOperation {वर्तमान फ़िल्टर पर संचालन:}
translate h SearchAllOpenDatabases {सभी खुले डेटाबेस}
translate h SearchAllSkipped {एक त्रुटि के बाद खोज बंद हो गई. %d खुले डेटाबेस की खोज नहीं की गई।}

# Choosing the databases a search runs on:
translate h SelectDatabases {डेटाबेस}
translate h DBSelectTitle {खोजने के लिए डेटाबेस}
translate h SelectDBPreset {पूर्व निर्धारित:}
translate h DBColumnName {नाम}
translate h DBColumnStatus {स्थिति}
translate h DBColumnGames {खेल}
translate h DBColumnMemory {याद}
translate h DBColumnFile {फ़ाइल}
translate h DBColumnFolder {फ़ोल्डर}
translate h DBStatusOpen {#%s खोलें}
translate h DBStatusClosed {खुला नहीं}
translate h DBSelectNone {कोई डेटाबेस चयनित नहीं है}
translate h DBSelectOne {%s (डेटाबेस %s)}
translate h DBSelectOneClosed {%s (खुला नहीं)}
translate h DBSelectMany {%s डेटाबेस - %s खुला नहीं है}
translate h DBSelectPicked {%s चयनित - %s खुला नहीं}
translate h DBSelectSearchMany {%s डेटाबेस के फ़िल्टर खोज रहे हैं।}
translate h DBSelectFailedOpen {%s डेटाबेस खोला नहीं जा सका और खोजा नहीं गया: %s}
translate h DBSelectSets {दृश्य}
translate h DBSelectSetsHint {एक खोज पर कई रिसर्चरों का एक दृश्य प्रकाशित हुआ है। इसे नए सिरे से तैयार करें।}
translate h DBSelectSet {देखना}
translate h DBSelectSetUse {यह दृश्य अवलोकन}
translate h DBSelectSetClose {निकट का दृश्य}
translate h MergedListTitle {मर्ज की गेम सूची}
translate h MergedViewTitle {देखें %s}
translate h MergedPrev {पिछला पृष्ठ}
translate h MergedNext {अगला पृष्ठ}
translate h MergedStatus {%s विवरण, %s खेल; %s दिख रहा है}
translate h Number {संख्या}
translate h MergedCopyPgn {गेम्स को पिज्जाएन के रूप में कॉपी करें}
translate h MergedOneList {उद्धरण रूप से एक सूची}
translate h MergedDatabases {(%s)}
translate h MergedPagerAuto {ऑटो (%s पंक्तियाँ)}
translate h MergedPagerAll {सभी खेल}
translate h MergedPagerCustom {कस्टम… %s}
translate h MergedPagerCustomAsk {रीति…}
translate h MergedPagerRows {प्रति पृष्ठ खेल:}
translate h MergedPagerPage {पृष्ठ %s में से %s}
translate h MergedMembersTitle {उत्तर}
translate h MergedMembersAdd {अंतिम तिथि...}
translate h MergedMembersRemove {न}
translate h MergedNoSet {यह दृश्य किसी भी खोज का परिणाम नहीं है, इसमें शामिल होने के लिए कोई आधार नहीं है।}
translate h MergedChainGone {जिन खोजों से यह दृश्य बना, वे अब उपलब्ध नहीं हैं, इसलिए किसी भी तरह की खोजों से संबंधित परिणाम पर नहीं लाया जा सकता है।}
translate h MergedReplay {खोजों को %s पर लागू करना}
translate h MergedStaleDatabase {इस सूची में एक स्टॉक बंद कर दिया गया था। सूची को ताज़ा करने के लिए फिर से देखें।}
translate h MergedFlagFailed {%s का %s गेम नहीं बदला जा सकता: %s}
translate h SearchSetName {देखें %s · %s}
translate h DBPresetReplace {इस नाम का एक प्रीसेट मौजूद है - सेव इसे प्रतिस्थापित करता है।}
translate h DBPresetHint {चयनित डेटाबेस से पहले से भरा हुआ; समान डेटाबेस पर दूसरा प्रीसेट सहेजने के लिए नाम संपादित करें।}
translate h DBPresetDelete {प्रीसेट "%s" हटाएं?}
translate h SearchResultGone {जिस बाज़ी से यह परिणाम आया है, वह अब उस डेटाबेस में नहीं है।}
translate h FilterAnd {और (फ़िल्टर प्रतिबंधित करें)}
translate h FilterOr {या (फ़िल्टर में जोड़ें)}
translate h FilterIgnore {अनदेखा करें (फ़िल्टर रीसेट करें)}
translate h FilterInvert {औंधाना}
translate h SearchType {तलाश की विधि:}
translate h SearchBoardExact {सटीक स्थिति (सभी टुकड़े एक ही वर्ग पर)}
translate h SearchBoardPawns {प्यादे (एक ही सामग्री, एक ही वर्ग पर सभी प्यादे)}
translate h SearchBoardFiles {फ़ाइलें (एक ही सामग्री, एक ही फ़ाइलों पर सभी प्यादे)}
translate h SearchBoardAny {कोई भी (समान सामग्री, प्यादे और टुकड़े कहीं भी)}
translate h SearchInRefDatabase {संदर्भ डेटाबेस में खोजें}
translate h LookInVars {विविधताओं में देखें}

# Moves search:
translate h MovesSearchHint {SAN क्रम में चलता है, उदा. e4 e5 Nf3. "?" किसी एक चाल से मेल खाता है।}
translate h LastMoveIsMate {आखिरी चाल है दोस्त}

# Material search:
translate h MaterialSearch {सामग्री खोज}
translate h Material {सामग्री}
translate h Patterns {पैटर्न्स}
translate h Zero {शून्य}
translate h Any {कोई}
translate h CurrentBoard {वर्तमान बोर्ड}
translate h CommonEndings {सामान्य अंत}
translate h CommonPatterns {सामान्य पैटर्न}
translate h MaterialDiff {भौतिक अंतर}
translate h squares {चौकों}
translate h SameColor {एक ही रंग}
translate h OppColor {विपरीत रंग}
translate h Either {दोनों में से एक}
translate h MoveNumberRange {संख्या सीमा ले जाएँ}
translate h MatchForAtLeast {कम से कम के लिए मिलान करें}
translate h HalfMoves {आधी चाल}

# Common endings in material search:
translate h EndingPawns {प्यादा अंत}
translate h EndingRookVsPawns {रूक बनाम प्यादा}
translate h EndingRookPawnVsRook {रूक और 1 प्यादा बनाम रूक}
translate h EndingRookPawnsVsRook {रूक और प्यादा बनाम रूक}
translate h EndingRooks {रूक बनाम रूक अंत}
translate h EndingRooksPassedA {रूक बनाम रूक का अंत एक पारित मोहरे के साथ होता है}
translate h EndingRooksDouble {डबल रूक अंत}
translate h EndingBishops {बिशप बनाम बिशप अंत}
translate h EndingBishopVsKnight {बिशप बनाम नाइट अंत}
translate h EndingKnights {नाइट बनाम नाइट अंत}
translate h EndingQueens {रानी बनाम रानी अंत}
translate h EndingQueenPawnVsQueen {रानी और 1 प्यादा बनाम रानी}
translate h BishopPairVsKnightPair {दो बिशप बनाम दो शूरवीर मध्य खेल}

# Common patterns in material search:
translate h PatternWhiteIQP {सफेद आईक्यूपी}
translate h PatternWhiteIQPBreakE6 {सफ़ेद IQP: d4-d5 ब्रेक बनाम e6}
translate h PatternWhiteIQPBreakC6 {सफ़ेद IQP: d4-d5 ब्रेक बनाम c6}
translate h PatternBlackIQP {ब्लैक आईक्यूपी}
translate h PatternWhiteBlackIQP {सफ़ेद IQP बनाम काला IQP}
translate h PatternCoupleC3D4 {सफ़ेद c3+d4 पृथक प्यादा युगल}
translate h PatternHangingC5D5 {c5 और d5 पर काले लटकते प्यादे}
translate h PatternMaroczy {मैरोज़ी सेंटर (c4 और e4 पर प्यादों के साथ)}
translate h PatternRookSacC3 {सी3 पर रूक बलिदान}
translate h PatternKc1Kg8 {O-O-O बनाम O-O (Kc1 बनाम Kg8)}
translate h PatternKg1Kc8 {O-O बनाम O-O-O (Kg1 बनाम Kc8)}
translate h PatternLightFian {लाइट-स्क्वायर फियानचेतोस (बिशप-जी2 बनाम बिशप-बी7)}
translate h PatternDarkFian {डार्क-स्क्वायर फियानचेतोस (बिशप-बी2 बनाम बिशप-जी7)}
translate h PatternFourFian {चार फियानचेतोस (बी2,जी2,बी7,जी7 पर बिशप)}

# Game saving:
translate h SaveExtraTagsHint {अतिरिक्त टैग: (उदाहरण प्रारूप: एनोटेटर "आनंद, वी")}
translate h Today {आज}
translate h ClassifyGame {खेल को वर्गीकृत करें}

# Setup position:
translate h EmptyBoard {खाली बोर्ड}
translate h InitialBoard {प्रारंभिक बोर्ड}
translate h Chess960Position: {शतरंज960 स्थिति (0-959):}
translate h SideToMove {स्थानांतरित करने के लिए पक्ष}
translate h MoveNumber {संख्या ले जाएँ}
translate h Castling {कैसलिंग}
translate h EnPassantFile {एन पासेंट फ़ाइल}
translate h ClearFen {साफ़ FEN}
translate h PasteFen {FEN चिपकाएँ}

translate h SaveAndContinue {सहेजें और जारी रखें}
translate h DiscardChangesAndContinue {परिवर्तन त्यागें और जारी रखें}
translate h GoBack {वापस जाओ}

# Replace move dialog:
translate h ReplaceMove {चाल बदलें}
translate h AddNewVar {नई विविधता जोड़ें}
translate h NewMainLine {नई मुख्य लाइन}
translate h ReplaceMoveMessage {यहां एक चाल पहले से ही मौजूद है.

आप इसके बाद की सभी चालों को हटाकर इसे बदल सकते हैं, या अपनी चाल को एक नए बदलाव के रूप में जोड़ सकते हैं।

(आप विकल्प:चाल मेनू में "चाल बदलने से पहले पूछें" विकल्प को बंद करके भविष्य में इस संदेश को देखने से बच सकते हैं।)}

# Make database read-only dialog:
translate h ReadOnlyDialog {यदि आप इस डेटाबेस को केवल-पढ़ने के लिए बनाते हैं, तो किसी भी बदलाव की अनुमति नहीं दी जाएगी।
किसी भी गेम को सहेजा या प्रतिस्थापित नहीं किया जा सकता है, और किसी भी डिलीट फ़्लैग को बदला नहीं जा सकता है।
कोई भी छँटाई या ईसीओ-वर्गीकरण परिणाम अस्थायी होंगे।

आप डेटाबेस को बंद करके और दोबारा खोलकर आसानी से दोबारा लिखने योग्य बना सकते हैं।

क्या आप सचमुच इस डेटाबेस को केवल पढ़ने योग्य बनाना चाहते हैं?}

# Clear game dialog:
translate h ClearGameDialog {इस गेम को बदल दिया गया है.

क्या आप वास्तव में इसमें किए गए परिवर्तनों को जारी रखना और त्यागना चाहते हैं?}

# Exit dialog:
translate h ExitDialog {क्या आप सचमुच स्किड से बाहर निकलना चाहते हैं?}
translate h ExitUnsaved {निम्नलिखित डेटाबेस में सहेजे नहीं गए गेम परिवर्तन हैं। यदि आप अभी बाहर निकलते हैं, तो ये परिवर्तन खो जाएंगे।}

# Import window:
translate h PasteCurrentGame {वर्तमान गेम चिपकाएँ}
translate h ImportHelp1 {उपरोक्त फ़्रेम में PGN-प्रारूप वाला गेम दर्ज करें या चिपकाएँ।}
translate h ImportHelp2 {गेम को आयात करने में कोई भी त्रुटि यहां प्रदर्शित की जाएगी।}
translate h OverwriteExistingMoves {मौजूदा चालों को अधिलेखित करें?}

# ECO Browser:
translate h ECOAllSections {सभी ईसीओ अनुभाग}
translate h ECOSection {ईसीओ अनुभाग}
translate h ECOSummary {के लिए सारांश}
translate h ECOFrequency {के लिए उपकोड की आवृत्ति}

# Opening Report:
translate h OprepReportFor {के लिए विवरण}
translate h OprepTitle {प्रारंभिक रिपोर्ट}
translate h OprepReport {प्रतिवेदन}
translate h OprepGenerated {द्वारा उत्पन्न}
translate h OprepStatsHist {सांख्यिकी और इतिहास}
translate h OprepStats {आंकड़े}
translate h OprepStatAll {सभी रिपोर्ट गेम}
translate h OprepStatBoth {दोनों का मूल्यांकन किया गया}
translate h OprepStatSince {तब से}
translate h OprepOldest {सबसे पुराने खेल}
translate h OprepNewest {नवीनतम खेल}
translate h OprepPopular {वर्तमान लोकप्रियता}
translate h OprepFreqAll {सभी वर्षों में आवृत्ति:}
translate h OprepFreq1   {1 वर्ष से आज तक:}
translate h OprepFreq5   {आज तक के 5 वर्षों में:}
translate h OprepFreq10  {आज तक के 10 वर्षों में:}
translate h OprepEvery {प्रत्येक %u गेम में एक बार}
translate h OprepUp {सभी वर्षों से %u%s ऊपर}
translate h OprepDown {सभी वर्षों से %u%s नीचे}
translate h OprepSame {सभी वर्षों से कोई परिवर्तन नहीं}
translate h OprepMostFrequent {सबसे अधिक बार खेलने वाले खिलाड़ी}
translate h OprepMostFrequentOpponents {सबसे लगातार प्रतिद्वंद्वी}
translate h OprepRatingsPerf {रेटिंग और प्रदर्शन}
translate h OprepAvgPerf {औसत रेटिंग और प्रदर्शन}
translate h OprepWRating {श्वेत रेटिंग}
translate h OprepBRating {काली रेटिंग}
translate h OprepWPerf {श्वेत प्रदर्शन}
translate h OprepBPerf {काला प्रदर्शन}
translate h OprepHighRating {उच्चतम औसत रेटिंग वाले खेल}
translate h OprepTrends {परिणाम रुझान}
translate h OprepResults {परिणाम की लंबाई और आवृत्तियाँ}
translate h OprepLength {खेल की लंबाई}
translate h OprepFrequency {आवृत्ति}
translate h OprepWWins {व्हाइट जीतता है:}
translate h OprepBWins {ब्लैक जीतता है:}
translate h OprepDraws {ड्रा:}
translate h OprepWholeDB {संपूर्ण डेटाबेस}
translate h OprepShortest {सबसे छोटी जीत}
translate h OprepMovesThemes {चालें और विषय-वस्तु}
translate h OprepMoveOrders {रिपोर्ट स्थिति तक पहुँचने वाले आदेशों को स्थानांतरित करें}
translate h OprepMoveOrdersOne \
  {इस स्थिति तक पहुँचने के लिए केवल एक ही स्थानांतरण आदेश था:}
translate h OprepMoveOrdersAll \
  {इस स्थिति तक पहुँचने के लिए %u स्थानांतरण आदेश थे:}
translate h OprepMoveOrdersMany \
  {इस स्थिति तक पहुँचने के लिए %u स्थानांतरण आदेश थे। शीर्ष %u हैं:}
translate h OprepMovesFrom {रिपोर्ट स्थिति से हट जाता है}
translate h OprepMostFrequentEcoCodes {सबसे अधिक बार आने वाले ईसीओ कोड}
translate h OprepThemes {स्थितीय विषय-वस्तु}
translate h OprepThemeDescription {प्रत्येक खेल की पहली %u चालों में विषयों की आवृत्ति}
translate h OprepThemeSameCastling {एक ही तरफ महल}
translate h OprepThemeOppCastling {विपरीत महल}
translate h OprepThemeNoCastling {दोनों राजा निर्वस्त्र हो गये}
translate h OprepThemeKPawnStorm {किंग्ससाइड प्यादा तूफ़ान}
translate h OprepThemeQueenswap {रानियों का आदान-प्रदान हुआ}
translate h OprepThemeWIQP {सफ़ेद पृथक रानी प्यादा}
translate h OprepThemeBIQP {ब्लैक आइसोलेटेड क्वीन प्यादा}
translate h OprepThemeWP567 {5/6/7वीं रैंक पर सफेद प्यादा}
translate h OprepThemeBP234 {2/3/4 रैंक पर ब्लैक पॉन}
translate h OprepThemeOpenCDE {सी/डी/ई फ़ाइल खोलें}
translate h OprepTheme1BishopPair {केवल एक पक्ष में बिशप की जोड़ी है}
translate h OprepEndgames {एंडगेम्स}
translate h OprepReportGames {खेलों की रिपोर्ट करें}
translate h OprepAllGames    {सभी खेल}
translate h OprepEndClass {प्रत्येक खेल के अंत में सामग्री}
translate h OprepTheoryTable {सिद्धांत तालिका}
translate h OprepTableComment {%u उच्चतम-रेटेड गेम्स से उत्पन्न।}
translate h OprepExtraMoves {सिद्धांत तालिका में अतिरिक्त नोट चलता है}
translate h OprepMaxGames {सिद्धांत तालिका में अधिकतम खेल}
translate h OprepMergeMoves {मर्ज किए गए गेम के लिए स्थानांतरण सीमा}
translate h OprepMergeUnique {केवल अद्वितीय गेम मर्ज करें}
translate h OprepViewHTML {HTML देखें}

# Player Report:
translate h PReportTitle {प्लेयर रिपोर्ट}
translate h PReportColorWhite {सफ़ेद टुकड़ों के साथ}
translate h PReportColorBlack {काले टुकड़ों के साथ}
translate h PReportMoves {%s के बाद}
translate h PReportOpenings {उद्घाटन}
translate h PReportClipbase {क्लिपबेस खाली करें और उसमें मिलते-जुलते गेम कॉपी करें}

# Piece Tracker window:
translate h TrackerSelectSingle {बायाँ माउस बटन इस टुकड़े का चयन करता है।}
translate h TrackerSelectPair {बायाँ माउस बटन इस टुकड़े का चयन करता है; दायाँ बटन उसके सहोदर का भी चयन करता है।}
translate h TrackerSelectPawn {बाईं माउस बटन इस मोहरे का चयन करती है; दायां बटन सभी 8 प्यादों का चयन करता है।}
translate h TrackerStat {सांख्यिकीय}
translate h TrackerGames {वर्ग में जाने के साथ % खेल}
translate h TrackerTime {प्रत्येक वर्ग पर % समय}
translate h TrackerMoves {चालें}
translate h TrackerMovesStart {वह स्थान संख्या दर्ज करें जहां से ट्रैकिंग शुरू होनी चाहिए।}
translate h TrackerMovesStop {वह चाल संख्या दर्ज करें जहां ट्रैकिंग रुकनी चाहिए।}

# Game selection dialogs:
translate h SelectAllGames {डेटाबेस में सभी गेम}
translate h SelectFilterGames {फ़िल्टर में केवल गेम}
translate h SelectTournamentGames {वर्तमान टूर्नामेंट में केवल खेल}
translate h SelectOlderGames {केवल पुराने खेल}

# Delete Twins window:
translate h TwinsNote {जुड़वाँ होने के लिए, दो खेलों में कम से कम दो समान खिलाड़ी होने चाहिए, और मानदंड आप नीचे निर्धारित कर सकते हैं। जब जुड़वा बच्चों का जोड़ा पाया जाता है, तो छोटा गेम हटा दिया जाता है। संकेत: जुड़वा बच्चों को हटाने से पहले डेटाबेस की वर्तनी जांच करना सबसे अच्छा है, क्योंकि इससे जुड़वा बच्चों का पता लगाने में सुधार होता है।}
translate h TwinsCriteria {मानदंड: ट्विन गेम अवश्य होना चाहिए...}
translate h TwinsWhich {जांचें कि कौन से खेल हैं}
translate h TwinsColors {एक ही खिलाड़ी के रंग}
translate h TwinsEvent {वही घटना}
translate h TwinsSite {वही साइट}
translate h TwinsRound {वही दौर}
translate h TwinsYear {उसी वर्ष}
translate h TwinsMonth {वही महीना}
translate h TwinsDay {एक ही दिन}
translate h TwinsResult {वही परिणाम}
translate h TwinsECO {वही ईसीओ कोड}
translate h TwinsMoves {वही चाल}
translate h TwinsPlayers {खिलाड़ियों के नामों की तुलना}
translate h TwinsPlayersExact {बिल्कुल मेल}
translate h TwinsPlayersPrefix {केवल प्रथम 4 अक्षर}
translate h TwinsWhen {ट्विन गेम हटाते समय}
translate h TwinsSkipShort {5 चालों से कम लंबे सभी खेलों पर ध्यान न दें}
translate h TwinsUndelete {सबसे पहले सभी गेम को अनडिलीट करें}
translate h TwinsSetFilter {सभी हटाए गए ट्विन गेम पर फ़िल्टर सेट करें}
translate h TwinsComments {हमेशा टिप्पणियों के साथ गेम रखें}
translate h TwinsVars {गेम को हमेशा विविधताओं के साथ रखें}
translate h TwinsDeleteWhich {गेम हटाएं}
translate h TwinsDeleteShorter {छोटा खेल}
translate h TwinsDeleteOlder {छोटा गेम नंबर}
translate h TwinsDeleteNewer {बड़ा गेम नंबर}
translate h TwinsDelete {गेम हटाएं}

# Name editor window:
translate h NameEditType {संपादित करने के लिए नाम का प्रकार}
translate h NameEditSelect {संपादित करने के लिए खेल}
translate h NameEditReplace {प्रतिस्थापित करें}
translate h NameEditWith {साथ}
translate h NameEditMatches {मिलान: चयन करने के लिए Ctrl+1 से Ctrl+9 दबाएँ}
translate h NameEditWildcard {नामों के लिए वाइल्डकार्ड: * = कोई भी अक्षर (1* = 1 से शुरू होता है, *व्हेलन = व्हेलन पर समाप्त होता है)}

# Check games window:
translate h CheckGames {खेलों की जाँच करें}
translate h CheckGamesWhich {खेलों की जाँच करें}
translate h CheckAll {सभी खेल}
translate h CheckSelectFilterGames {फ़िल्टर में केवल गेम}

# Classify window:
translate h Classify {वर्गीकृत करें}
translate h ClassifyWhich {ईसीओ-वर्गीकृत करें कि कौन से खेल हैं}
translate h ClassifyAll {सभी गेम (पुराने ईसीओ कोड को अधिलेखित करें)}
translate h ClassifyYear {पिछले वर्ष खेले गए सभी खेल}
translate h ClassifyMonth {पिछले महीने में खेले गए सभी खेल}
translate h ClassifyNew {केवल ऐसे गेम जिनमें अभी तक कोई ECO कोड नहीं है}
translate h ClassifyCodes {उपयोग हेतु ईसीओ कोड}
translate h ClassifyBasic {केवल मूल कोड ("बी12", ...)}
translate h ClassifyExtended {स्किड एक्सटेंशन ("बी12जे", ...)}
translate h ClassifyResult {ईसीओ वर्गीकरण पूर्ण: $परिणाम गेम अपडेट किया गया।}

# Compaction:
translate h NameFile {नाम फ़ाइल}
translate h GameFile {गेम फ़ाइल}
translate h Names {नाम}
translate h Unused {अप्रयुक्त}
translate h SizeKb {आकार (केबी)}
translate h CurrentState {वर्तमान स्थिति}
translate h AfterCompaction {संघनन के बाद}
translate h CompactNames {संक्षिप्त नाम फ़ाइल}
translate h CompactGames {कॉम्पैक्ट गेम फ़ाइल}
translate h NoUnusedNames "कोई अप्रयुक्त नाम नहीं है, इसलिए नाम फ़ाइल पहले से ही पूरी तरह से संकुचित है।"
translate h NoUnusedGames "गेम फ़ाइल पहले से ही पूरी तरह से संकुचित है."
translate h GameFileCompacted {डेटाबेस के लिए गेम फ़ाइल को संकुचित कर दिया गया था।}

# Sorting:
translate h SortCriteria {मानदंड}
translate h AddCriteria {मानदंड जोड़ें}
translate h CommonSorts {सामान्य प्रकार}
translate h Sort {क्रम से लगाना}

# Exporting:
translate h AddToExistingFile {किसी मौजूदा फ़ाइल में गेम जोड़ें}
translate h ExportComments {टिप्पणियाँ निर्यात करें}
translate h ExportVariations {निर्यात विविधताएँ}
translate h IndentComments {इंडेंट टिप्पणियाँ}
translate h IndentVariations {इंडेंट विविधताएं}
translate h ExportColumnStyle {स्तंभ शैली (प्रति पंक्ति एक चाल)}
translate h ExportSymbolStyle {प्रतीकात्मक टिप्पणी शैली:}
translate h ExportStripMarks {टिप्पणियों से वर्ग/तीर चिह्न\nकोड हटाएँ}
translate h OptionsExportEol {पंक्ति अंत:}
translate h OptionsExportEolNative {देशी}
translate h OptionsPGNExport {पीजीएन निर्यात}
translate h OptionsTagOrderIntro {गेम लिखते समय शेष पीजीएन टैग का क्रम। पीजीएन मानक के अनुसार सेवन टैग रोस्टर हमेशा पहले लिखा जाता है।}
translate h OptionsTagOrderStr {सात टैग रोस्टर (निश्चित): घटना, साइट, तिथि, गोल, सफेद, काला, परिणाम}
translate h OptionsTagOrderWhite {सफ़ेद रेटिंग}
translate h OptionsTagOrderBlack {काली रेटिंग}
translate h OptionsTagOrderOthers {अन्य टैग}
translate h OptionsTagOrderSort {अन्य टैग को वर्णानुक्रम में क्रमबद्ध करें (अन्यथा मूल क्रम में)}
translate h Up {ऊपर}
translate h Down {नीचे}

# Goto game/move dialogs:
translate h LoadGameNumber {लोड करने के लिए गेम नंबर दर्ज करें:}
translate h GotoMoveNumber {गोटो मूव नंबर:}

# Copy games dialog:
translate h CopyAllGames {सभी गेम को यहां कॉपी करें}
translate h CopyGames {गेम कॉपी करें}
translate h CopyConfirm {क्या आप वाकई कॉपी करना चाहते हैं
 [::utils::हज़ारों $nGamesToCopy] फ़िल्टर किए गए गेम
 डेटाबेस में "$fromName"
 डेटाबेस "$targetName" में?}
translate h CopyErr {गेम्स की नकल नहीं कर सकते}
translate h CopyErrSource {स्रोत डेटाबेस}
translate h CopyErrTarget {लक्ष्य डेटाबेस}
translate h CopyErrNoGames {इसके फ़िल्टर में कोई गेम नहीं है}
translate h CopyErrReadOnly {केवल पढ़ने योग्य है}
translate h CopyErrNotOpen {खुला नहीं है}

# Colors:
translate h LightSquares {हल्के वर्ग}
translate h DarkSquares {अंधेरे वर्ग}
translate h PickColorFromScreen {स्क्रीन से रंग चुनें}
translate h SaveCurrentColors {वर्तमान रंग सहेजें}
translate h SaveCurrentColorsHint {वर्तमान बोर्ड रंगों को पूर्व निर्धारित सूची में जोड़ें}
translate h RemoveSavedColor {इस सहेजे गए रंग प्रीसेट को हटा दें}
translate h ColorPresetExists {वे रंग पहले से ही प्रीसेट %d के रूप में सहेजे गए हैं}
translate h SelectedSquares {चयनित वर्ग}
translate h SuggestedSquares {सुझाए गए चाल वर्ग}
translate h WhitePieces {सफ़ेद टुकड़े}
translate h BlackPieces {काले टुकड़े}
translate h WhiteBorder {सफेद सीमा}
translate h BlackBorder {काली सीमा}

# Novelty window:
translate h FindNovelty {नवीनता खोजें}
translate h Novelty {नवीनता}
translate h NoveltyInterrupt {नवीनता खोज बाधित हुई}
translate h NoveltyNone {इस गेम के लिए कोई नवीनता नहीं मिली}
translate h NoveltyHelp {स्किड वर्तमान गेम की पहली चाल ढूंढेगा जो उस स्थिति तक पहुंचती है जो चयनित डेटाबेस या ईसीओ ओपनिंग बुक में नहीं मिलती है।}

# Sounds configuration:
translate h SoundsFolder {ध्वनि फ़ाइलें फ़ोल्डर}
translate h SoundsFolderHelp {फ़ोल्डर में King.wav, a.wav, 1.wav इत्यादि फ़ाइलें होनी चाहिए}
translate h SoundsTheme {ध्वनि विषय}
translate h SoundsThemeDefault {डिफ़ॉल्ट (स्किड)}
translate h SoundsThemeHelp {चाल/घटना ध्वनियाँ चयनित थीम से आती हैं। एक कस्टम थीम जोड़ने के लिए, अपनी खुद की ध्वनियों के एक फ़ोल्डर को थीम निर्देशिका में कॉपी करें।}
translate h SoundsAnnounceOptions {घोषणा विकल्प ले जाएँ}
translate h SoundsAnnounceNew {जैसे ही नए कदम उठाए जाएं, उनकी घोषणा करें}
translate h SoundsMoveSoundOnly {केवल ध्वनि स्थानांतरित करें (घोषणाएँ अक्षम करें)}
translate h SoundsAnnounceForward {एक कदम आगे बढ़ने पर चाल की घोषणा करें}
translate h SoundsAnnounceBack {एक चाल पीछे हटते या पीछे हटते समय घोषणा करें}
translate h SoundsAnnotationCues {आगे बढ़ते समय एनोटेशन (!!, !, !?, ?!, ?, ??) और टिप्पणियों के लिए ध्वनि संकेत}
translate h SoundsSoundDisabled {स्किड को स्टार्टअप पर स्नैक ऑडियो पैकेज नहीं मिला;\nध्वनि अक्षम है।}

# Upgrading databases:
translate h Upgrading {उन्नयन}
translate h ConfirmOpenNew {यह एक पुराने प्रारूप (स्किड 3) डेटाबेस है जिसे स्किड 4 में नहीं खोला जा सकता है, लेकिन एक नया प्रारूप (स्किड 4) संस्करण पहले ही बनाया जा चुका है।

क्या आप डेटाबेस का नया प्रारूप संस्करण खोलना चाहते हैं?}
translate h ConfirmUpgrade {यह एक पुराने प्रारूप (स्किड 3) डेटाबेस है। स्किड 4 में उपयोग करने से पहले डेटाबेस का एक नया प्रारूप संस्करण बनाया जाना चाहिए।

अपग्रेड करने से डेटाबेस का एक नया संस्करण तैयार हो जाएगा और उसके बाद मूल फ़ाइलें हटा दी जाएंगी।

इसमें कुछ समय लग सकता है, लेकिन इसे केवल एक बार ही करने की आवश्यकता है। यदि इसमें अधिक समय लगे तो आप रद्द कर सकते हैं।

क्या आप अब इस डेटाबेस को अपग्रेड करना चाहते हैं?}

# Recent files options:
translate h RecentFilesMenu {फ़ाइल मेनू में हाल की फ़ाइलों की संख्या}
translate h RecentFilesExtra {अतिरिक्त सबमेनू में हाल की फ़ाइलों की संख्या}

# My Player Names options:
translate h MyPlayerNamesDescription {नीचे पसंदीदा खिलाड़ियों के नामों की सूची दर्ज करें, प्रति पंक्ति एक नाम। वाइल्डकार्ड (जैसे किसी एकल वर्ण के लिए "?", वर्णों के किसी भी क्रम के लिए "*") की अनुमति है।
हर बार जब सूची में किसी खिलाड़ी के साथ गेम लोड किया जाता है, तो गेम को उस खिलाड़ी के दृष्टिकोण से दिखाने के लिए यदि आवश्यक हो तो मुख्य विंडो शतरंज की बिसात को घुमाया जाएगा।}

# Computer Tournament:
translate h configComp {टूर्नामेंट कॉन्फ़िगर करें}
translate h Tournament {टूर्नामेंट}
translate h Available {उपलब्ध}
translate h Selected {चयनित}
translate h RoundRobin {राउंड रोबिन}
translate h Gauntlet {लोहे का दस्ताना}
translate h CompGameNext {अगला गेम:}
translate h TimeperGame {प्रति गेम समय}
translate h TimeperMove {प्रति चाल समय}
translate h compStoreTime {स्टोर का समय:}
translate h Clock {घड़ी}
translate h compConcurrent {समवर्ती खेल:}
translate h compShowBoards {बोर्ड दिखाएँ}
translate h compCarousel {हिंडोला प्रणाली}
translate h compSaveEval {मूल्यांकन सहेजें}
translate h compCanceledGames {रद्द किए गए या समयबद्ध खेल:}
translate h Replay {REPLAY}
translate h compStart {शुरू}
translate h compSave {प्रत्येक गेम के बाद सहेजें}
translate h compStop {कार्य समाप्ति के बाद रुकें। खेल}
translate h compRunning {टूर्नामेंट चल रहा है}
translate h Restart {पुनः आरंभ करें}
translate h compFinished {टूर्नामेंट ख़त्म}
translate h compStopped {टूर्नामेंट रुक गया}
translate h compForceDraw {बलपूर्वक ड्रा}
translate h compForceResign {जबरन इस्तीफा दें}
translate h compAfterMove {चाल के बाद:}
translate h compNumMoves {संख्या चालें:}
translate h compScoreLess {स्कोर <:}
translate h compScoreGreater {स्कोर >:}
translate h compRepeatReverse {उलटा दोहराएँ}

#Coach
translate h showblunderexists {दिखाएँ भूल मौजूद है}
translate h showblundervalue {भूल मूल्य दिखाओ}
translate h showscore {स्कोर दिखाओ}
translate h coachgame {कोच खेल}
translate h white {सफ़ेद}
translate h black {काला}
translate h both {दोनों}
translate h configurePlayEngine {प्ले बनाम इंजन}
translate h UseChessClock {शतरंज की घड़ी का प्रयोग करें}
translate h Play {खेल}
translate h Noblunder {कोई भूल नहीं}
translate h blunder {बड़ी भूल}
translate h Noinfo {--कोई जानकारी नहीं --}
translate h moveblunderthreshold {यदि हानि अधिक हो तो यह कदम एक भूल है}
translate h limitanalysis {इंजन विश्लेषण समय सीमित करें}
translate h seconds {सेकंड}
translate h Abort {बीच में बंद करें}
translate h Resume {फिर शुरू करना}
translate h OutOfOpening {खुलने से बाहर}
translate h NotFollowedLine {आपने लाइन का पालन नहीं किया}
translate h DoYouWantContinue {क्या आप जारी रखना चाहते हैं ?}
translate h CoachIsWatching {कोच देख रहा है}
translate h Ponder {स्थाई सोच}
translate h LimitELO {ईएलओ ताकत सीमित करें}
translate h DubiousMovePlayedTakeBack {खेला गया संदिग्ध कदम, क्या आप वापस लेना चाहेंगे?}
translate h WeakMovePlayedTakeBack {कमजोर चाल चली, क्या आप वापस लेना चाहेंगे?}
translate h BadMovePlayedTakeBack {खराब चाल चली, क्या आप वापस लेना चाहेंगे?}
translate h Iresign {मैंने इस्तीफा दिया}
translate h ResultSaved {परिणाम सहेजा गया}
translate h yourmoveisnotgood {आपका कदम अच्छा नहीं है}
translate h EndOfVar {भिन्नता का अंत}
translate h Openingtrainer {उद्घाटन प्रशिक्षक}
translate h DisplayCM {उम्मीदवार की चालें प्रदर्शित करें}
translate h DisplayCMValue {उम्मीदवार की चाल का मान प्रदर्शित करें}
translate h DisplayOpeningStats {आंकड़े दिखाएं}
translate h ShowReport {रिपोर्ट दिखाओ}
translate h NumberOfGoodMovesPlayed {अच्छी चालें चलीं}
translate h NumberOfDubiousMovesPlayed {संदिग्ध चालें चलीं}
translate h NumberOfMovesPlayedNotInRepertoire {चालें प्रदर्शनों की सूची में नहीं खेली गईं}
translate h NumberOfTimesPositionEncountered {कई बार स्थिति का सामना करना पड़ा}
translate h PlayerBestMove  {केवल सर्वोत्तम चालों की अनुमति दें}
translate h OpponentBestMove {प्रतिद्वंद्वी बेहतरीन चालें चलता है}
translate h OnlyFlaggedLines {केवल ध्वजांकित पंक्तियाँ}
translate h resetStats {सांख्यिकीय को रीसेट करें}
translate h Repertoiretrainingconfiguration {प्रदर्शनों की सूची प्रशिक्षण विन्यास}
translate h Loadingrepertoire {प्रदर्शनों की सूची लोड हो रही है}
translate h Movesloaded {चालें भरी हुई हैं}
translate h Repertoirenotfound {प्रदर्शनों की सूची नहीं मिली}
translate h Openfirstrepertoirewithtype {सबसे पहले दाईं ओर आइकन/प्रकार सेट के साथ एक प्रदर्शन सूची डेटाबेस खोलें}
translate h Movenotinrepertoire {प्रदर्शनों की सूची में नहीं ले जाएँ}
translate h PositionsInRepertoire {प्रदर्शनों की सूची में पद}
translate h PositionsNotPlayed {पद नहीं खेले गए}
translate h PositionsPlayed {पद खेले गए}
translate h Success {सफलता}
translate h DubiousMoves {संदिग्ध चाल}
translate h OutOfRepertoire {प्रदर्शनों की सूची से बाहर}
translate h ConfigureTactics {रणनीति कॉन्फ़िगर करें}
translate h ResetScores {स्कोर रीसेट करें}
translate h LoadingBase {आधार लोड हो रहा है}
translate h Tactics {युक्ति}
translate h ShowSolution {समाधान दिखाओ}
translate h NextExercise {अगला अभ्यास}
translate h PrevExercise {पिछला अभ्यास}
translate h StopTraining {प्रशिक्षण बंद करो}
translate h Next {अगला}
translate h ResettingScore {स्कोर रीसेट करना}
translate h LoadingGame {गेम लोड हो रहा है}
translate h MateFound {साथी मिल गया}
translate h BestSolutionNotFound {सर्वोत्तम समाधान नहीं मिला!}
translate h MateNotFound {साथी नहीं मिला}
translate h ShorterMateExists {छोटा साथी मौजूद है}
translate h ScorePlayed {स्कोर खेला}
translate h Expected {अपेक्षित}
translate h ChooseTrainingBase {प्रशिक्षण आधार चुनें}
translate h Thinking {सोच}
translate h AnalyzeDone {विश्लेषण हो गया}
translate h WinWonGame {जीतो खेल जीतो}
translate h TacticsEngineStartFail {रणनीति इंजन शुरू नहीं हो सका: %s}
translate h TacticsEngineGone {रणनीति इंजन रुक गया: %s}
translate h TacticsNoAssessment {इंजन ने इस स्थिति के लिए कोई मूल्यांकन नहीं लौटाया}
translate h Lines {पंक्तियां}
translate h ConfigureUCIengine {यूसीआई इंजन कॉन्फ़िगर करें}
translate h SpecificOpening {विशिष्ट उद्घाटन}
translate h StartNewGame {नया खेल प्रारंभ करें}
translate h Opening {प्रारंभिक}
translate h StartFromCurrentPosition {वर्तमान स्थिति से प्रारंभ करें}
translate h ShowDigitalClock {Show digital clock}
translate h ClockFromGame {Start from the time recorded in the game}
translate h ClocksContinued {Clocks continued from the game}
translate h ClocksRestarted {Clocks restarted}
translate h FixedDepth {निश्चित गहराई}
translate h Nodes {नोड्स}
translate h Depth {गहराई}
translate h Time {समय}
translate h SecondsPerMove {प्रति चाल सेकंड}
translate h Engine {इंजन}
translate h TimeMode {समय विधा}
translate h TimeBonus {समय + बोनस}
translate h TimeMin {मिन}
translate h TimeSec {सेकंड}
translate h AllExercisesDone {सारे व्यायाम हो गए}
translate h FindOpeningErrors {प्रारंभिक त्रुटियाँ ढूँढ़ें}
translate h MarkTacticalExercises {सामरिक अभ्यासों को चिह्नित करें}
translate h UseBook {पुस्तक का प्रयोग करें}
translate h MultiPV {एकाधिक विविधताएँ}
translate h Hash {हैश मेमोरी}
translate h OwnBook {इंजन बुक का प्रयोग करें}
translate h BookFile {किताब खोलना}
translate h AddScoreToShortAnnotations {एनोटेशन में स्कोर जोड़ें}
translate h AddScoreToAllMoves {सभी चालों में स्कोर जोड़ें}
translate h Export {निर्यात}
translate h BookPartiallyLoaded {पुस्तक आंशिक रूप से भरी हुई है}
# Opening names used in tacgame.tcl
translate h Reti {रेती}
translate h English {अंग्रेज़ी}
translate h d4Nf6Miscellaneous {1.d4 Nf6 विविध}
translate h Trompowsky {ट्रॉम्पोस्की}
translate h Budapest {बुडापेस्ट}
translate h OldIndian {पुराना भारतीय}
translate h BenkoGambit {बेन्को गैम्बिट}
translate h ModernBenoni {आधुनिक बेनोनी}
translate h DutchDefence {डच रक्षा}
translate h Scandinavian {स्कैंडिनेवियाई}
translate h AlekhineDefence {अलेखिन रक्षा}
translate h Pirc {पिर्क}
translate h CaroKann {कारो-सारी}
translate h CaroKannAdvance {कैरो-कन्न एडवांस}
translate h Sicilian {सिसिली का}
translate h SicilianAlapin {सिसिलियन अलापिन}
translate h SicilianClosed {सिसिलियन बंद}
translate h SicilianRauzer {सिसिली राउज़र}
translate h SicilianDragon {सिसिलियन ड्रैगन}
translate h SicilianScheveningen {सिसिलियन शेवेनिंगेन}
translate h SicilianNajdorf {सिसिलियन नजदोर्फ़}
translate h OpenGame {खुला खेल}
translate h Vienna {वियना}
translate h KingsGambit {राजा का दांव}
translate h RussianGame {रूसी खेल}
translate h ItalianTwoKnights {इतालवी/दो शूरवीर}
translate h Spanish {स्पैनिश}
translate h SpanishExchange {स्पैनिश एक्सचेंज}
translate h SpanishOpen {स्पैनिश ओपन}
translate h SpanishClosed {स्पैनिश बंद}
translate h FrenchDefence {फ्रांसीसी रक्षा}
translate h FrenchAdvance {फ्रेंच एडवांस}
translate h FrenchTarrasch {फ़्रेंच टैराश}
translate h FrenchWinawer {फ़्रेंच विनावर}
translate h FrenchExchange {फ़्रेंच एक्सचेंज}
translate h QueensPawn {रानी का मोहरा}
translate h Slav {स्लाव}
translate h QGA {क्यूजीए}
translate h QGD {क्यूजीडी}
translate h QGDExchange {क्यूजीडी एक्सचेंज}
translate h SemiSlav {अर्ध-स्लाव}
translate h QGDwithBg5 {Bg5 के साथ QGD}
translate h QGDOrthodox {क्यूजीडी रूढ़िवादी}
translate h Grunfeld {ग्रुनफेल्ड}
translate h GrunfeldExchange {ग्रुनफेल्ड एक्सचेंज}
translate h GrunfeldRussian {ग्रुनफेल्ड रूसी}
translate h Catalan {कातालान}
translate h CatalanOpen {कैटलन ओपन}
translate h CatalanClosed {कैटलन बंद}
translate h QueensIndian {रानी की भारतीय}
translate h NimzoIndian {निम्ज़ो-इंडियन}
translate h NimzoIndianClassical {निम्ज़ो-भारतीय शास्त्रीय}
translate h NimzoIndianRubinstein {निम्ज़ो-इंडियन रुबिनस्टीन}
translate h KingsIndian {किंग्स इंडियन}
translate h KingsIndianSamisch {किंग्स इंडियन सैमिश}
translate h KingsIndianMainLine {किंग्स इंडियन मेन लाइन}

# FICS
translate h ConfigureFics {FICS कॉन्फ़िगर करें}
translate h FICSGuest {अतिथि के रूप में लॉगिन करें}
translate h FICSServerPort {सर्वर पोर्ट}
translate h FICSServerAddress {आईपी ​​पता}
translate h FICSRefresh {ताज़ा करना}
translate h FICSTimesealPort {टाइमसील बंदरगाह}
translate h FICSSilence {कंसोल फ़िल्टर}
translate h FICSOffers {ऑफर}
translate h FICSConsole {सांत्वना देना}
translate h FICSGames {खेल}
translate h FICSUnobserve {खेल का अवलोकन करना बंद करो}
translate h FICSProfile {अपना इतिहास और प्रोफ़ाइल प्रदर्शित करें}
translate h FICSRelayedGames {रिले किए गए खेल}
translate h FICSFindOpponent {प्रतिद्वंद्वी खोजें}
translate h FICSTakeback {वापिस लो}
translate h FICSTakeback2 {वापस लेना 2}
translate h FICSInitTime {प्रारंभिक समय (मिनट)}
translate h FICSIncrement {वेतन वृद्धि (सेकंड)}
translate h FICSRatedGame {रेटेड गेम}
translate h FICSAutoColour {स्वचालित}
translate h FICSManualConfirm {मैन्युअल रूप से पुष्टि करें}
translate h FICSFilterFormula {फ़ॉर्मूला से फ़िल्टर करें}
translate h FICSIssueSeek {मुद्दे की तलाश}
translate h FICSChallenge {चुनौती}
translate h FICSAccept {आप स्वीकार करते हैं ?}
translate h FICSDecline {गिरावट}
translate h FICSColour {रंग}
translate h FICSSend {भेजना}
translate h FICSConnect {जोड़ना}
translate h FICSdefaultuservars {डिफ़ॉल्ट चर का प्रयोग करें}
translate h FICSObserveconfirm {क्या आप खेल का अवलोकन करना चाहते हैं}
translate h FICSpremove {प्रीमूव सक्षम करें}
translate h FICSObserve {निरीक्षण}
translate h FICSRatedGames {रेटेड खेल}
translate h FICSUnratedGames {अनरेटेड गेम्स}
translate h FICSRated {रेटेड}
translate h FICSUnrated {अनरेटेड}
translate h FICSRegisteredPlayer {केवल पंजीकृत खिलाड़ी}
translate h FICSFreePlayer {केवल निःशुल्क खिलाड़ी}
translate h FICSNetError {नेटवर्क त्रुटि\nकनेक्ट नहीं हो पा रहा है}
translate h OptionsFICS {एफआईसीएस}
translate h FICSTerminalColor {टर्मिनल रंग}
translate h FICSTextColor {पाठ का रंग}

# Game review

# Correspondence Chess Dialogs:
translate h CCDlgCGeneraloptions {आम विकल्प}
translate h CCDlgLoginName  {लॉगिन नाम:}
translate h CCDlgPassword   {पासवर्ड:}
translate h CCDlgShowPassword {पासवर्ड दिखाए}

# Rotate the board (board context menu)
translate h IERotate  {घुमाएँ}

translate h Board {तख़्ता}
translate h showGameInfo {खेल की जानकारी दिखाएँ}
translate h autoResizeBoard {बोर्ड का स्वचालित आकार बदलना}
translate h DockTop {शीर्ष पर जाएँ}
translate h DockBottom {नीचे की ओर ले जाएँ}
translate h DockLeft {बाईं ओर जाएँ}
translate h DockRight {दाईं ओर जाएँ}
translate h Undock {अनडॉक}
translate h Dock {डॉक}

# Switcher window
translate h AboutDatabase {इस डेटाबेस के बारे में}
translate h ChangeIcon {डेटाबेस आइकन चुनें...}
translate h NewGameListWindow {नई गेम सूची विंडो}
translate h LoadatStartup {स्टार्टअप पर लोड करें}

# Gamelist window
translate h ShowHideDB {डेटाबेस दिखाएँ/छिपाएँ}
translate h ChangeFilter {फ़िल्टर बदलें}
translate h ChangeLayout {सॉर्टिंग मानदंड और कॉलम लेआउट लोड/सहेजें/बदलें}
translate h ShowHideStatistic {आँकड़े दिखाएँ/छिपाएँ}
translate h BoardFilter {केवल वही गेम दिखाएं जो वर्तमान बोर्ड स्थिति से मेल खाते हों}
translate h CopyGameTo {गेम को यहां कॉपी करें}
translate h FindBar {बार खोजें}
translate h FindCurrentGame {वर्तमान गेम ढूंढें}
translate h DeleteGame {गेम हटाएं}
translate h UndeleteGame {गेम को अनडिलीट करें}
translate h ResetSort {सॉर्ट रीसेट करें}
translate h LayoutExists {लेआउट '%s' पहले से मौजूद है.}
translate h ConfirmDeleteLayout {क्या आप वाकई '%s' लेआउट को हटाना चाहते हैं?}
translate h NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate h ConfirmStripGames {%d चयनित गेम से एनोटेशन स्ट्रिप करें?}

translate h ConvertNullMove {शून्य चालों को टिप्पणियों में बदलें}
translate h ExportNagComments {टिप्पणियों के रूप में उन प्रतीकों को लिखें जिन्हें लाइकेस अनदेखा करता है (बेहतर कदम, बदतर कदम...)।}
translate h SetupBoard {सेटअप बोर्ड}
translate h Rotate {घुमाएँ}
translate h SwitchColors {रंग बदलें}
translate h FlipBoard {फ्लिप बोर्ड}
translate h Board3D {3डी बोर्ड}
translate h Board3DReset {रीसेट करें}
translate h Board3DResetTip {कैमरे को डिफ़ॉल्ट दृश्य पर रीसेट करें}
translate h Board3DZoomIn {ज़ूम इन}
translate h Board3DZoomOut {ज़ूम आउट}
translate h Board3DDragToRotate {घुमाने के लिए खींचें}
translate h Board3DScrollToZoom {ज़ूम करने के लिए स्क्रॉल करें}
translate h ImportPGN {पीजीएन गेम आयात करें}
translate h ImportingFiles {पीजीएन फ़ाइलें आयात करना}
translate h ImportingFrom {से आयात किया जा रहा है}
translate h ImportingIn {गेम आयात करें}
translate h ChessBaseDatabases {चेसबेस डेटाबेस}
translate h ExportToChessBase {चेसबेस पर निर्यात करें}
translate h ChessBaseExportNote {2CBH प्रारूप में एक ChessBase डेटाबेस बनाता है, जो ChessBase 17 (2022) और बाद में खुलता है।}
translate h ExportingTo {को निर्यात किया जा रहा है}
translate h Exported {निर्यात किए गए}
translate h ExportLeftOut {छोड़े जाने पर, ChessBase उन्हें संग्रहीत नहीं कर सकता: %d टैग, %d अतिरिक्त NAG, %d वर्ग या तीर जो हरे, पीले या लाल नहीं हैं।}
translate h ImportExportFolderTitle {डेटाबेस आयात या निर्यात करें}
translate h SourceFolder {सोर्स फोल्डर:}
translate h DestinationFolder {गंतव्य फ़ोल्डर:}
translate h KeepFolderStructure {फ़ोल्डर संरचना रखें}
translate h KeepFolderStructureHelp {स्रोत के प्रत्येक सबफ़ोल्डर को गंतव्य में समान सबफ़ोल्डर मिलता है।}
translate h AllInOneFolder {सभी एक फ़ोल्डर में}
translate h AllInOneFolderHelp {प्रत्येक डेटाबेस सीधे गंतव्य फ़ोल्डर में चला जाता है; बार-बार नाम रखने पर _2, _3 मिलते हैं...}
translate h ConvertFolderNote {प्रत्येक .pgn, .2cbh और .cbh फ़ाइल, सबफ़ोल्डर शामिल, एक नया Scid डेटाबेस (.si5) बन जाता है। गंतव्य में पहले से मौजूद डेटाबेस अछूते रह गए हैं।}
translate h FolderImport {आयात: पीजीएन और चेसबेस फ़ाइलें स्किड डेटाबेस बन जाती हैं}
translate h FolderExport {निर्यात: स्किड डेटाबेस चेसबेस डेटाबेस बन जाते हैं (2CBH)}
translate h ExportFolderNote {प्रत्येक स्किड डेटाबेस (.si5), जिसमें सबफ़ोल्डर शामिल हैं, एक नया ChessBase डेटाबेस (.2cbh) बन जाता है। गंतव्य में पहले से मौजूद डेटाबेस अछूते रह गए हैं।}
translate h Convert {बदलना}
translate h ChooseBothFolders {एक मौजूदा स्रोत फ़ोल्डर और एक मौजूदा गंतव्य फ़ोल्डर चुनें।}
translate h AlreadyExistsSkipped {छोड़ दिया गया, पहले से मौजूद है}
translate h CannotRemoveFile {आंशिक डेटाबेस फ़ाइल को हटाया नहीं जा सका:}
translate h ConvertFolderDone {बनाए गए डेटाबेस: %d, छोड़े गए: %d, विफल: %d।}
translate h PgnAndChessBase {पीजीएन और चेसबेस फ़ाइलें}
translate h ImportErrorsWarnings {त्रुटियाँ/चेतावनियाँ:}
translate h NoImportErrorsWarnings {बिना किसी त्रुटि या चेतावनी के।}
translate h UseLastTag {पिछले\nगेम के टैग का उपयोग करें}
translate h Random {यादृच्छिक}
translate h BackToMainline {मेनलाइन पर वापस जाएँ}
translate h LeaveVariant {वैरिएंट छोड़ें}
translate h Autoplay {स्वत: प्ले}
translate h ShowHideCoords {समन्वय दिखाएँ/छिपाएँ।}
translate h ShowHideEvalBar {मूल्यांकन बार दिखाएँ/छिपाएँ}
translate h ShowHideMaterial {सामग्री दिखाएँ/छिपाएँ}
translate h SelectMarker {मार्कर का चयन करें}
translate h FullScreen {पूर्ण स्क्रीन}
translate h FilterStatistic {फ़िल्टर आँकड़े}
translate h MakeCorrections {सुधार करें}
translate h Surnames {कुलनाम}
translate h Ambiguous {अस्पष्ट}

#Preferences Dialog
translate h OptionsToolbar "उपकरण पट्टी"
translate h OptionsBoard "बिसात"
translate h OptionsAnalysis {विश्लेषण}
translate h OptionsSearch {खोज}
translate h OptionsSearchKeepAbove {खोज विंडो को मुख्य विंडो के ऊपर रखें}
translate h OptionsSearchCloseAfter {खोज के बाद खोज विंडो बंद करें}
translate h OptionsMisc {विविध.}
translate h OptionsQuickFindOwnRow {त्वरित खोज बार को उसकी अपनी पंक्ति पर रखें}
translate h OptionsQuickFindOwnRowDesc {त्वरित खोज खोज बार को शीर्ष बार में सहायता के बजाय मेनू बार के नीचे एक अलग पंक्ति में दिखाएं।}
translate h OptionsEvalBarRange {मूल्यांकन बार रेंज}
translate h OptionsBoardSize "बोर्ड का आकार"
translate h OptionsBoardPieces "टुकड़ा शैली"
translate h OptionsInternationalization "अंतर्राष्ट्रीयकरण"
translate h OptionsTablebaseDir "अधिकतम 4 टेबल बेस फ़ोल्डर चुनें:"

# Evaluation bar
translate h BestMoveArrow "सबसे अच्छा चाल तीर"
translate h NewLocalEngine "+ नया इंजन..."

# Batch Annotate
translate h BatchAnnotate {बैच एनोटेट}
translate h BatchEngineSelection {इंजन चयन}
translate h BatchChessEngine {शतरंज इंजन:}
translate h BatchNumberOfInstances {उदाहरणों की संख्या:}
translate h BatchTimePerMove {प्रति चाल समय (सेकंड):}
translate h BatchAnnotateBlunders {केवल भूलों पर टिप्पणी करें}
translate h BatchBlunderThreshold {भूल सीमा:}
translate h BatchVariationLength {भिन्नता लंबाई (चाल):}
translate h BatchOpeningBook {आरंभिक पुस्तक}
translate h BatchUseBook {पुस्तक का प्रयोग करें}
translate h BatchAnnotateVariations {विविधताओं पर टिप्पणी करें}
translate h BatchShortAnnotations {लघु टिप्पणियाँ}
translate h BatchAddScoreToShort {संक्षिप्त एनोटेशन में स्कोर जोड़ें}
translate h BatchClearOld {पुरानी टिप्पणियाँ और विविधताएँ साफ़ करें}
translate h BatchInitializingEngines {इंजन प्रारंभ किया जा रहा है...}
translate h BatchAnalyzingGames {खेलों का विश्लेषण किया जा रहा है...}
translate h BatchProgress {बैच एनोटेट प्रगति}
translate h BatchComplete {बैच एनोटेशन पूर्ण!}
translate h BatchCancelled {बैच एनोटेशन रद्द कर दिया गया}
translate h BatchStart {शुरू}
translate h BatchCancel {रद्द करना}
translate h BatchCompleted {पुरा होना}
translate h BatchGames {खेल}
translate h BatchProcessed {प्रसंस्कृत}
translate h BatchUnscoredPlies {बिना निर्णय वाले अर्धचाल: %s}
translate h TablebaseWindow {टेबलबेस विंडो}
translate h TBWinMoves {---जीतने की चालें ---}
translate h TBDrawMoves {--- ड्राइंग चालें ---}
translate h TBLossMoves {--- हारने वाली चालें ---}
translate h TBUnknownMoves {--- अज्ञात चालें ---}
translate h TBNoMoves {कोई कानूनी कदम नहीं मिला.}
translate h TBTooMany {बहुत सारे टुकड़े. लाइकेस टेबलबेस 7 टुकड़ों तक का समर्थन करता है।}
translate h TBQuerying {लाइकेस एपीआई को क्वेरी किया जा रहा है...}
translate h TBError {लिचेस को क्वेरी करने के लिए कर्ल लॉन्च करने में त्रुटि।}
translate h TBQueryError {टेबलबेस एपीआई से अमान्य प्रतिक्रिया।}
translate h TBNotFound {टेबलबेस या एपीआई त्रुटि में स्थिति नहीं मिली।}
translate h TBCategory {पद श्रेणी:}
translate h TBTrainingHidden {(प्रशिक्षण मोड; परिणाम छिपे हुए हैं)}
translate h TBRefresh {ताज़ा करना}
translate h TBLookupTitle {टेबलबेस लुकअप}
translate h TBResultTitle {Lichess एंडगेम टेबलबेस परिणाम}
translate h TBPosition {पद:}
translate h TBBestMove {सर्वश्रेष्ठ चाल: %s}
translate h TBLookupFailed {टेबलबेस से क्वेरी करने में विफल: %s}
translate h TBEmptyResponse {टेबलबेस ने एक खाली प्रतिक्रिया दी।\n\nइसका आमतौर पर मतलब है कि अनुरोध अवरुद्ध हो गया था (प्रॉक्सी, फ़ायरवॉल या एंटीवायरस) या नेटवर्क कनेक्शन विफल हो गया। कृपया पुन: प्रयास करें।}
translate h TBUnexpectedResponse {टेबलबेस से अप्रत्याशित प्रतिक्रिया:}
translate h TBNoCategory {टेबलबेस प्रतिक्रिया नहीं पढ़ सका (कोई श्रेणी फ़ील्ड नहीं):}
translate h TBWin {यह स्थिति %s के लिए **जीतने वाली** है।}
translate h TBWinDTZ {स्थिति को अगले कब्जे या मोहरे की चाल तक आधी चालों में %s में जीता जा सकता है।}
translate h TBWinMate {%s आधी चाल में जबरन साथी।}
translate h TBLoss {यह स्थिति %s के लिए **हार** है (%s के लिए जीत रही है)।}
translate h TBLossDTZ {%s अगले कैप्चर या प्यादा चाल तक आधी चाल में %s जीत सकता है।}
translate h TBLossMate {%s के पास %s आधी चाल में एक मजबूर साथी है।}
translate h TBDraw {यह स्थिति उत्तम खेल के साथ एक **ड्रा** है।}
translate h TBCursedWin {यह स्थिति %s के लिए **शापित जीत** है।}
translate h TBCursedWinWhy {तकनीकी रूप से जीतते समय, 50-चाल नियम रूपांतरण से पहले हासिल किया जाएगा जब तक कि प्रतिद्वंद्वी कोई गलती न करे।}
translate h TBBlessedLoss {यह स्थिति %s के लिए एक **धन्य हानि** है।}
translate h TBBlessedLossWhy {तकनीकी रूप से हारते समय, %s पूर्ण बचाव के साथ 50-चाल नियम द्वारा ड्रा को मजबूर कर सकता है।}
translate h TBMaybeWin {यह स्थिति %s (आंशिक 8-आदमी विश्लेषण) के लिए **संभावित जीत** है।}
translate h TBMaybeWinWhy {इस 8-सदस्यीय स्थिति के लिए टेबलबेस विश्लेषण अधूरा है, लेकिन उपलब्ध डेटा जीतने वाली स्थिति का सुझाव देता है।}
translate h TBMaybeLoss {यह स्थिति %s (आंशिक 8-आदमी विश्लेषण) के लिए **संभावित हानि** है।}
translate h TBMaybeLossWhy {इस 8-आदमी पद के लिए टेबलबेस विश्लेषण अधूरा है, लेकिन उपलब्ध डेटा खोने वाली स्थिति का सुझाव देता है।}
translate h TBDistanceToConversion {रूपांतरण की दूरी: %s आधी चाल।}
translate h TBOutsideCoverage {यह स्थिति टेबलबेस कवरेज के बाहर है।}
translate h TBSyzygyWin {यह स्थिति %s के लिए **जीतने वाली** है, लेकिन 50-चाल वाला नियम ड्रॉ की अनुमति दे सकता है।}
translate h TBSyzygyWinWhy {टेबलबेस की अगली कैप्चर या प्यादा चाल तक की दूरी गोल है, इसलिए यह नहीं बता सकता कि जीत समय पर आती है या नहीं।}
translate h TBSyzygyLoss {यह स्थिति %s के लिए **हार** है, लेकिन 50-चाल वाला नियम ड्रॉ की अनुमति दे सकता है।}
translate h TBSyzygyLossWhy {टेबलबेस की अगली कैप्चर या प्यादा चाल तक की दूरी गोल है, इसलिए यह नहीं बता सकता कि %s समय पर जीतता है या नहीं।}

# ICCF (International Correspondence Chess Federation)
menuText h ToolsTrainICCF "आईसीसीएफ पर खेलें" 0 {आईसीसीएफ पर खेलें}
translate h ICCFTitle {आईसीसीएफ पर खेलें}
translate h ICCFLogin {उपयोगकर्ता नाम}
translate h ICCFPassword {पासवर्ड}
translate h ICCFConnect {जोड़ना}
translate h ICCFClose {बंद करना}
translate h ICCFUpdateGames {गेम अपडेट करें}
translate h ICCFSendMoves {चालें भेजें}
translate h ICCFEvaluate {मूल्यांकन करना}
translate h ICCFEvaluating {खेल का मूल्यांकन %s का %s...}
translate h ICCFEvaluated {मूल्यांकन किया गया: %s चालें जोड़ी गईं, %s छोड़ी गईं, %s विफल रहीं}
translate h ICCFEvaluateNoEngine {कोई इंजन उपलब्ध नहीं है. पहले कॉन्फिगर इंजन में F2 शॉर्टकट के लिए एक इंजन असाइन करें।}
translate h ICCFYourMessage {आपका संदेश}
translate h ICCFGameID {खेल}
translate h ICCFOpponent {प्रतिद्वंद्वी}
translate h ICCFEvent {आयोजन}
translate h ICCFLastMove {अंतिम चाल}
translate h ICCFSent {भेजा}
translate h ICCFYourMove {अपनी चाल}
translate h ICCFOfferDraw {ड्रॉ की पेशकश करेंं}
translate h ICCFResign {इस्तीफ़ा देना}
translate h ICCFWaiting {इंतज़ार में}
translate h ICCFYourTurn {आपकी बारी}
translate h ICCFCredentialsNeeded {कृपया अपना ICCF उपयोगकर्ता नाम और पासवर्ड दर्ज करें।}
translate h ICCFUpdating {ICCF सर्वर से गेम लाये जा रहे हैं...}
translate h ICCFGamesUpdated {गेम्स: %s जोड़ा गया, %s चालें अपडेट की गईं, %s अपडेट किया गया}
translate h ICCFSendingMoves {ICCF सर्वर पर स्थानांतरण भेजा जा रहा है...}
translate h ICCFMovesSent {चालें भेजी गईं: %s सफल, %s विफल}
translate h ICCFNoGamesFound {कोई गेम नहीं मिला.}
translate h ICCFFilterError {फ़िल्टर त्रुटि.}
translate h ICCFConnectionFailed {ICCF सर्वर से कनेक्ट करने में विफल. अपना नेटवर्क जांचें.}
translate h ICCFAuthFailed {प्रमाणीकरण विफल होना। अपना उपयोगकर्ता नाम और पासवर्ड जांचें.}
translate h ICCFNeedUpdate {कृपया सर्वर से वर्तमान गेम डेटा लाने के लिए पहले "अपडेट गेम्स" दबाएँ।}
translate h ICCFNoDatabase {फिलहाल कोई डेटाबेस खुला नहीं है. कृपया पहले एक डेटाबेस खोलें.}
translate h ICCFMyTime {मेरी घड़ी}
translate h ICCFOppTime {विपरीत घड़ी}
translate h ICCFDrawOffered {ड्रा की पेशकश की गई}
# LSS (Lechenicher SchachServer)
menuText h ToolsTrainLSS "एलएसएस पर खेलें" 0 {लेचेनिचर स्कैचसर्वर पर खेलें}
translate h LSSTitle {एलएसएस पर खेलें - लेचेनिचर स्कैचसर्वर}
translate h LSSConfigure {एलएसएस कॉन्फ़िगर करें}
translate h LSSServer {एलएसएस सर्वर}
translate h LSSLogin {उपयोगकर्ता नाम}
translate h LSSPassword {पासवर्ड}
translate h LSSConnect {जोड़ना}
translate h LSSClose {बंद करना}
translate h LSSUpdateGames {गेम अपडेट करें}
translate h LSSSendMoves {चालें भेजें}
translate h LSSEvaluate {मूल्यांकन करना}
translate h LSSEvaluating {खेल का मूल्यांकन %s का %s...}
translate h LSSEvaluated {मूल्यांकन किया गया: %s चालें जोड़ी गईं, %s छोड़ी गईं, %s विफल रहीं}
translate h LSSEvaluateNoEngine {कोई इंजन उपलब्ध नहीं है. पहले कॉन्फिगर इंजन में F2 शॉर्टकट के लिए एक इंजन असाइन करें।}
translate h LSSGamesList {खेलों की सूची}
translate h LSSOpponentMessage {विरोधी का संदेश}
translate h LSSYourMessage {आपका संदेश}
translate h LSSGameID {खेल}
translate h LSSOpponent {प्रतिद्वंद्वी}
translate h LSSTime {समय}
translate h LSSWhiteElo {वेलो}
translate h LSSBlackElo {बेलो}
translate h LSSEvent {आयोजन}
translate h LSSLastMove {अंतिम चाल}
translate h LSSSent {भेजा}
translate h LSSYourMove {अपनी चाल}
translate h LSSOfferDraw {ड्रॉ की पेशकश करेंं}
translate h LSSResign {इस्तीफ़ा देना}
translate h LSSWaiting {इंतज़ार में}
translate h LSSYourTurn {आपकी बारी}
translate h LSSCredentialsNeeded {कृपया अपना एलएसएस उपयोगकर्ता नाम और पासवर्ड दर्ज करें।}
translate h LSSUpdating {एलएसएस सर्वर से गेम लाये जा रहे हैं...}
translate h LSSGamesUpdated {गेम्स: %s जोड़ा गया, %s चालें अपडेट की गईं, %s अपडेट किया गया}
translate h LSSSendingMoves {एलएसएस सर्वर पर चालें भेजी जा रही हैं...}
translate h LSSMovesSent {चालें भेजी गईं: %s सफल, %s विफल}
translate h LSSNoGamesFound {कोई गेम नहीं मिला.}
translate h LSSFilterError {फ़िल्टर त्रुटि.}
translate h LSSConnectionFailed {LSS सर्वर से कनेक्ट करने में विफल. अपना नेटवर्क जांचें.}
translate h LSSAuthFailed {प्रमाणीकरण विफल होना। अपना उपयोगकर्ता नाम और पासवर्ड जांचें.}
translate h LSSNeedUpdate {कृपया सर्वर से वर्तमान गेम डेटा लाने के लिए पहले "अपडेट गेम्स" दबाएँ।}
translate h LSSNoDatabase {फिलहाल कोई डेटाबेस खुला नहीं है. कृपया पहले एक डेटाबेस खोलें.}
translate h LSSGameNumber {एलएसएस}
translate h LSSMyTime {मेरा समय}
translate h LSSOppTime {विपरीत समय}
translate h LSSDrawOffered {ड्रा की पेशकश की गई}

# RTF Export and Import
translate h RtfExportTitle {आरटीएफ फ़ाइल में निर्यात करें}
translate h RtfExportError {आरटीएफ में निर्यात करने में त्रुटि}
translate h RtfImportTitle {आरटीएफ फ़ाइल आयात करें}
translate h RtfImportError {आरटीएफ फ़ाइल आयात करने में त्रुटि}
translate h RtfNotScidFile {यह फ़ाइल टिप्पणी स्वरूपण के साथ स्किडकम्युनिटी द्वारा निर्यात नहीं की गई थी, या दूषित है।}
translate h RtfImportSuccess {गेम को क्लिपबोर्ड डेटाबेस में सफलतापूर्वक आयात किया गया।}
translate h RtfImportSuccessMulti {%d गेम्स को क्लिपबोर्ड डेटाबेस में सफलतापूर्वक आयात किया गया।}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate h ReviewProgressTitle {प्रगति की समीक्षा करें}
translate h ReviewProgressIdle {कोई समीक्षा नहीं चल रही है}
translate h ReviewProgressGameOf {खेल %s का %s}
translate h ReviewProgressEngineWindow {इंजन खिड़कियाँ %s}
translate h ReviewProgressRapid {त्वरित व्याख्या}
translate h FinishGameGameChanged {फ़िनिश गेम चलने के दौरान गेम बदल गया; कुछ भी नहीं लिखा गया}
translate h FinishGameAtEnd {फ़िनिश गेम मुख्य पंक्ति के अंत से शुरू होता है; सबसे पहले खेल के अंत तक जाएँ}
# CQL search:
translate h CQLQuery {CQL क्वेरी}
translate h CQLQueryHint {CQL क्वेरी, जैसे cql() mate या cql(:gamenumber 1 10) K। Ctrl+Enter खोजता है।}
translate h CQLQueryEmpty {खोजने से पहले CQL क्वेरी दर्ज करें।}
translate h CQLSearchFailed {CQL खोज विफल रही:}
translate h CQLUnreadableGames {%d गेम पढ़े नहीं जा सके}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate h NagLimitReached {This move already carries the maximum number of annotation symbols}

translate h StackTitle {स्टैक संपादित करें}
translate h StackEdit {स्टैक संपादित करें}
translate h StackChain {जंजीर}
translate h StackWholeChain {पूरी श्रृंखला पर लागू किया गया}
translate h StackEvaluates {के रूप में मूल्यांकन करता है}
translate h StackStep {कदम}
translate h StackOperator {संचालिका}
translate h StackGroup {समूह}
translate h StackUngroup {असमूहीकृत}
translate h StackGroupNeeds {समूह उन चरणों को लपेटता है जो एक ही सूची में हैं; ये अलग-अलग ब्रैकेट के अंदर हैं। पहले उन्हें अनग्रुप करें.}
translate h StackMatchInverted {मिलान उलटा}
translate h StackNegate {नकारात्मक ढेर}
translate h StackApply {लागू करें और पुनः चलाएँ}
translate h StackInvert {औंधाना}
translate h StackInvertHint {उपरोक्त परिणाम का पूरक}
translate h StackRemoved {%s गेम हटा दिए गए}
translate h StackRemovedOne {1 गेम}
translate h StackRemove {निकालना}
translate h StackNone {पूरी शृंखला पर कुछ भी लागू नहीं होता है.}
translate h StackNothing {पुनः चलाने के लिए कुछ भी नहीं.}
translate h StackFreeTip {दोबारा चलाने के लिए कुछ भी नहीं: टिप से पहले के चरण %s डेटाबेस में पहले से ही मौजूद हैं।}
translate h StackRerun {फिर से रन %s का %s हस्तक्षेप करना %s डेटाबेस।}
translate h StackReplaying {स्टैक को दोबारा लगाना}
translate h StackReplayingBase {%s पर स्टैक को दोबारा लागू करना}
translate h StackReapplying {पुनः आवेदन करने का चरण %s का %s: %s}
translate h StackEarlier {… %s पहले}
translate h StackInvertLine {उस पूरे परिणाम को उलट दें}
translate h StackRemoveLine {फिर %s गेम हटा दें}
translate h StackRemoveLineOne {फिर 1 गेम हटा दें}
translate h StackHeader {शीर्षलेख खोज}
translate h StackPosition {पद}
translate h StackCQL {सीक्यूएल}
translate h StackTags {टैग}
translate h MergedRemoveFromFilter {फ़िल्टर से निकालें}

# Download Manager
translate h DmTabEngines {इंजन}
translate h DmTabDatabases {डेटाबेस}
translate h DmTabStudies {अध्ययन करते हैं}
translate h DmTabLocal {स्थानीय}
translate h DmTabCloud {बादल}
translate h DmTabOtherLucas {अन्य (लुकास शतरंज)}
translate h DmTabEndgames {एंडगेम्स}
translate h DmTabOpenings {उद्घाटन}
translate h DmTabMiddlegames {मध्य खेल}
translate h DmTabGameCollections {खेल संग्रह}
translate h DmTabTournaments {टूर्नामेंट खेल}
translate h DmDetails {विवरण}
translate h DmOpenWebsite {वेबसाइट खोलें}
translate h DmFilter {फ़िल्टर}
translate h DmShowAvailOnly {केवल शो उपलब्ध है}
translate h DmLoadLocalEngine {स्थानीय इंजन लोड करें...}
translate h DmOpenLocalDb {स्थानीय फ़ाइल खोलें...}
translate h DmOpenLocalPgn {स्थानीय पीजीएन खोलें...}
translate h DmCloudHint {सीधे इंजन विंडो (F2/F3) के अंदर स्थिति का विश्लेषण करने के लिए अपनी इंजन सूची में एक क्लाउड मूल्यांकन सेवा जोड़ें।}
translate h DmCloudEngine {क्लाउड इंजन}
translate h DmColName {नाम}
translate h DmColVersion {संस्करण}
translate h DmColReleaseDate {रिलीज़ की तारीख}
translate h DmColOwner {मालिक}
translate h DmColSize {आकार}
translate h DmColSource {स्रोत}
translate h DmColStatus {स्थिति}
translate h DmColLucasElo {लुकास ईएलओ सेटिंग्स}
translate h DmColProvider {प्रदाता यूआरएल}
translate h DmColType {प्रकार}
translate h DmColGames {खेल}
translate h DmColPlayers {खिलाड़ी}
translate h DmColMethod {तरीका}
translate h DmColTitle {शीर्षक}
translate h DmColAuthor {लेखक}
translate h DmStatusInstalled {स्थापित}
translate h DmStatusAdded {जोड़ा}
translate h DmStatusAvailable {उपलब्ध}
translate h DmStatusUnavailable {अनुपलब्ध}
translate h DmInstall {स्थापित करना}
translate h DmReinstall {पुनर्स्थापित}
translate h DmRemove {निकालना}
translate h DmAdd {जोड़ना}
translate h DmReady {तैयार।}
translate h DmCancelling {रुकना...}
translate h DmSelectItemHint {विवरण देखने और इंस्टॉल करने के लिए ऊपर एक आइटम का चयन करें।}
translate h DmBrowseLichess {ब्राउज़ करें Lichess...}
translate h DmBrowseListudy {सूची अध्ययन ब्राउज़ करें...}
translate h DmDirectImport {यूआरएल/आईडी या Lichess उपयोगकर्ता नाम द्वारा आयात करें}
translate h DmStudyUrlLabel {अध्ययन यूआरएल/आईडी:}
translate h DmImportUrl {आयात}
translate h DmLichessUserLabel {Lichess उपयोगकर्ता:}
translate h DmFetchUser {लाना}
translate h DmCloudAdded {क्लाउड इंजन "%s" जोड़ा गया।}
translate h DmCloudAddedMsg {क्लाउड इंजन "%s" को आपकी इंजन सूची में जोड़ा गया है।

आप इसे टूल्स > कॉन्फिगर इंजन से या सीधे "ओपन इंजन विंडो" बटन के माध्यम से खोल सकते हैं।}
translate h DmEngineInstalledMsg {इंजन "%s" स्थापित कर दिया गया है और आपकी इंजन सूची में जोड़ दिया गया है।

स्थान: %s}
translate h DmLocalEngineLoadedMsg {स्थानीय यूसीआई इंजन "%s" लोड किया और इसे आपकी इंजन सूची में जोड़ा।

स्थान: %s}
translate h DmRemoveConfirm {अपनी इंजन सूची से "%s" हटाएं?}
translate h DmRemoveConfirmFiles {अपनी इंजन सूची से "%s" हटाएं?

डिस्क पर डाउनलोड किए गए इंजन फ़ोल्डर को हटाने के लिए हाँ पर क्लिक करें:
%s

केवल इंजन सूची प्रीसेट को हटाने के लिए नहीं पर क्लिक करें, या इसे बनाए रखने के लिए रद्द करें पर क्लिक करें।}
translate h DmRemoved {"%s" हटा दिया गया।}
translate h DmRemovedFolderLeft {आपकी इंजन सूची से "%s" हटा दिया गया है, लेकिन इसका फ़ोल्डर हटाया नहीं जा सका (क्या इंजन अभी भी चल रहा है?)। आप इसे स्वयं हटा सकते हैं:
%s}
translate h DmInstallFailed {"%s" स्थापित करने में विफल:

%s}
translate h DmStudyUrlEmpty {एक Lichess अध्ययन यूआरएल/आईडी (उदाहरण के लिए https://lichess.org/study/ZkCxh0nB) या एक लिस्टुडी अध्ययन यूआरएल दर्ज करें।}
translate h DmStudyUrlInvalid {अपरिचित अध्ययन लिंक या आईडी. एक Lichess अध्ययन यूआरएल/आईडी या एक लिस्टुडी अध्ययन यूआरएल (https://listudy.org/en/studies/...) चिपकाएँ।}
translate h DmLichessUserEmpty {उनके सार्वजनिक अध्ययनों को सूचीबद्ध करने के लिए एक Lichess उपयोगकर्ता नाम दर्ज करें।}
translate h DmLichessUserNone {Lichess उपयोगकर्ता "%s" के लिए कोई सार्वजनिक अध्ययन नहीं मिला।}
translate h DmLichessUserFound {%d द्वारा लोड किया गया सार्वजनिक अध्ययन %s।}
translate h DmCancelCloseConfirm {एक डाउनलोड अभी प्रगति पर है. इसे रोकें और डाउनलोड मैनेजर बंद करें?}
}
# end of english.tcl


############################################################
#
# Hindi tip of the day
# Machine-translated scaffold - please review and correct.

set tips(h) {
  {
    स्किडकम्युनिटी में 40 से अधिक <a Index>सहायता पृष्ठ </a> हैं, और अधिकांश स्किडकम्युनिटी विंडो में <b>F1</b> कुंजी दबाने पर उस विंडो के बारे में सहायता पृष्ठ तैयार हो जाएगा।
  }
  {
    कुछ स्किडकम्युनिटी विंडो (उदाहरण के लिए गेम सूचना क्षेत्र, डेटाबेस <a Switcher>स्विचर</a>) में राइट-माउस बटन मेनू होता है। यह देखने के लिए कि क्या इसमें कोई है और कौन से फ़ंक्शन उपलब्ध हैं, प्रत्येक विंडो में दायाँ माउस बटन दबाने का प्रयास करें।
  }
  {
    स्किडकम्युनिटी आपको शतरंज की चालों में प्रवेश करने के एक से अधिक तरीके प्रदान करता है, जिससे आप चुन सकते हैं कि कौन सा आपके लिए सबसे उपयुक्त है। आप माउस का उपयोग (चाल सुझाव के साथ या उसके बिना) या कीबोर्ड (चाल पूर्ण होने के साथ या उसके बिना) का उपयोग कर सकते हैं। विवरण के लिए <a Moves> शतरंज चालें दर्ज करना </a> सहायता पृष्ठ पढ़ें।
  }
  {
    यदि आपके पास कुछ डेटाबेस हैं जिन्हें आप अक्सर खोलते हैं, तो प्रत्येक के लिए एक <a Bookmarks>बुकमार्क</a> जोड़ें, और फिर आप बुकमार्क मेनू का उपयोग करके उन्हें तेजी से खोलने में सक्षम होंगे।
  }
  {
    आप <b> फ़ाइल </b> मेनू में <b> ओपन लाइकेस टूर्नामेंट </b> सुविधा का उपयोग करके वास्तविक समय में प्रमुख शतरंज टूर्नामेंटों का अनुसरण कर सकते हैं। स्किडकम्युनिटी स्वचालित रूप से आपके लिए लाइव गेम की निगरानी और अपडेट करेगी।
  }
  {
    आप <a PGN>PGN विंडो </a> का उपयोग करके वर्तमान गेम की सभी चालें (किसी भी विविधता और टिप्पणी के साथ) देख सकते हैं। पीजीएन विंडो में, आप बाईं माउस बटन पर क्लिक करके किसी भी चाल पर जा सकते हैं, या उस स्थिति का पूर्वावलोकन देखने के लिए मध्य या दाएं माउस बटन का उपयोग कर सकते हैं।
  }
  {
    आप <a Switcher> डेटाबेस स्विचर </a> विंडो में बाएं माउस बटन के साथ ड्रैग और ड्रॉप का उपयोग करके गेम को एक डेटाबेस से दूसरे डेटाबेस में कॉपी कर सकते हैं।
  }
  {
    स्किडकम्युनिटी पीजीएन फ़ाइलें खोल सकती है, भले ही वे Gzip (.gz फ़ाइल नाम प्रत्यय के साथ) के साथ संपीड़ित हों। पीजीएन फाइलें केवल पढ़ने के लिए खोली जाती हैं, इसलिए यदि आप स्किडकम्युनिटी में पीजीएन फाइल को संपादित करना चाहते हैं, तो एक नया स्किडकम्युनिटी डेटाबेस बनाएं और <a Switcher>डेटाबेस स्विचर </a> का उपयोग करके पीजीएन फ़ाइल गेम को इसमें कॉपी करें।
  }
  {
    यदि आपके पास एक बड़ा डेटाबेस है जिसका उपयोग आप अक्सर <a Tree> ट्री </a> विंडो के साथ करते हैं, तो ट्री विंडो फ़ाइल मेनू से <b> कैश फ़ाइल भरें </b> का चयन करना उचित है। यह कई सामान्य शुरुआती स्थितियों के लिए ट्री आँकड़ों को याद रखेगा, जिससे डेटाबेस के लिए ट्री की पहुँच तेज़ हो जाएगी।
  }
  {
    <a Tree>tree</a> विंडो आपको वर्तमान स्थिति से खेले गए सभी चाल दिखा सकती है, लेकिन यदि आप इस स्थिति तक पहुंचने वाले सभी चाल आदेश भी देखना चाहते हैं, तो आप उन्हें <a OpReport> उद्घाटन रिपोर्ट </a> उत्पन्न करके पा सकते हैं।
  }
  {
    ऑनलाइन साइटों से अपने गेम तुरंत आयात करने के लिए, <b> फ़ाइल </b> मेनू से <b> आयात मेरी लाइकेस </b> या <b> आयात मेरी शतरंज.com </b> का उपयोग करें। पूर्ण मेटाडेटा के साथ अपने गेम डाउनलोड करने के लिए बस अपना उपयोगकर्ता नाम और आरंभ तिथि दर्ज करें।
  }
  {
    <a GameList> गेम सूची </a> विंडो में, प्रत्येक कॉलम की चौड़ाई समायोजित करने के लिए उसके शीर्षक पर बाएँ या दाएँ माउस बटन दबाएँ।
  }
  {
    साथ <a PInfo>खिलाड़ी की जानकारी</a> विंडो (इसे खोलने के लिए मुख्य विंडो शतरंजबोर्ड के नीचे खेल जानकारी क्षेत्र में किसी भी खिलाड़ी के नाम पर क्लिक करें), आप आसानी से सेट कर सकते हैं <a Searches Filter>फ़िल्टर</a> प्रदर्शित होने वाले किसी भी मूल्य पर क्लिक करके एक निश्चित परिणाम के साथ एक निश्चित खिलाड़ी द्वारा सभी खेलों को शामिल करना <red>लाल पाठ में</red>.
  }
  {
    किसी उद्घाटन का अध्ययन करते समय, यह करना बहुत उपयोगी हो सकता है <a Searches Board>बोर्ड खोज</a> साथ <b>प्यादे</b> या <b>फ़ाइलें</b> एक महत्वपूर्ण प्रारंभिक स्थिति पर विकल्प, क्योंकि इससे अन्य उद्घाटन प्रकट हो सकते हैं जो समान प्यादा संरचना तक पहुंचते हैं।
  }
  {
    खेल सूचना क्षेत्र में (शतरंज की बिसात के नीचे), आप इसे अनुकूलित करने के लिए एक मेनू बनाने के लिए दायां माउस बटन दबा सकते हैं। उदाहरण के लिए, आप स्किडकम्युनिटी को अगली चाल को छिपाने के लिए कह सकते हैं जो चालों का अनुमान लगाने वाला गेम खेलकर प्रशिक्षण के लिए उपयोगी है।
  }
  {
    यदि आप अक्सर बड़े डेटाबेस पर बहुत सारे डेटाबेस <a Maintenance> रखरखाव </a> करते हैं, तो आप <a Maintenance Cleaner> क्लीनर </a> का उपयोग करके एक साथ कई रखरखाव कार्य कर सकते हैं।
  }
  {
    <a PGN>PGN विंडो </a> में आपके वर्तमान गेम को <b>Lichess.org</b> या <b>Chess.com</b> पर अपलोड करने के लिए त्वरित-एक्सेस बटन की सुविधा है। यह आपको उनके शक्तिशाली क्लाउड-आधारित इंजन विश्लेषण और साझाकरण सुविधाओं का तुरंत उपयोग करने की अनुमति देता है।
  }
  {
    यदि आपके पास एक बड़ा डेटाबेस है जहां अधिकांश गेम में इवेंटडेट है और आप गेम को तिथि क्रम में चाहते हैं, तो इसे इवेंटडेट और फिर इवेंट के बजाय इवेंटडेट और फिर इवेंट के आधार पर <a Sorting> सॉर्ट करने </a> पर विचार करें, क्योंकि इससे गेम को अलग-अलग तिथियों के साथ एक ही टूर्नामेंट में रखने में मदद मिलेगी (मान लें कि निश्चित रूप से उन सभी की इवेंटडेट समान है)।
  }
  {
    <a Maintenance Twins> ट्विन गेम्स </a> को हटाने से पहले, अपने डेटाबेस को <a Maintenance Spellcheck> स्पेलचेक </a> करना एक अच्छा विचार है क्योंकि इससे स्किड समुदाय अधिक ट्विन्स ढूंढने और उन्हें हटाने के लिए चिह्नित करने में सक्षम होगा।
  }
  {
    <a Flags> फ़्लैग </a> डेटाबेस गेम को उन विशेषताओं के साथ चिह्नित करने के लिए उपयोगी होते हैं जिन्हें आप बाद में खोजना चाहेंगे, जैसे प्यादा संरचना, रणनीति, आदि। आप <a Searches Header> हेडर सर्च </a> के साथ फ़्लैग द्वारा खोज सकते हैं।
  }
  {
    किसी विशेष स्थान पर पहुंचने वाले सबसे प्रमुख गेम (उच्च-रेटेड विरोधियों के साथ) को खोजने के लिए, <a Tree> ट्री </a> विंडो खोलें और वहां से, सर्वश्रेष्ठ गेम सूची खोलें। आप सर्वोत्तम गेम सूची को केवल किसी विशेष परिणाम वाले गेम दिखाने के लिए प्रतिबंधित भी कर सकते हैं।
  }
  {
    <b>ChessDB.cn</b> क्लाउड डेटाबेस से परामर्श करने के लिए <a PGN>PGN विंडो </a> में <b>chessdb इंजन ट्री</b> बटन का उपयोग करें। इसमें लगभग किसी भी उद्घाटन के लिए अरबों पूर्व-विश्लेषित पद और कंप्यूटर मूल्यांकन शामिल हैं।
  }
  {
    गेम के बड़े डेटाबेस का उपयोग करके किसी ओपनिंग का अध्ययन करने का एक शानदार तरीका <a Tree> ट्री </a> विंडो में प्रशिक्षण मोड चालू करना है, फिर डेटाबेस के विरुद्ध खेलकर देखें कि कौन सी लाइनें अक्सर होती हैं।
  }
  {
    यदि आपके पास दो डेटाबेस खुले हैं, और दूसरे डेटाबेस से गेम की जांच करते समय पहले डेटाबेस के <a Tree>tree</a> आंकड़े देखना चाहते हैं, तो इसे पहले डेटाबेस पर लॉक करने के लिए ट्री विंडो में <b>Lock</b> बटन दबाएं और फिर दूसरे बेस पर स्विच करें।
  }
  {
    <a Tmt> टूर्नामेंट खोजक </a> न केवल किसी विशेष टूर्नामेंट को खोजने के लिए उपयोगी है, बल्कि इसका उपयोग यह देखने के लिए भी किया जा सकता है कि किसी निश्चित खिलाड़ी ने हाल ही में कौन से टूर्नामेंट में भाग लिया है या किसी विशेष देश में खेले गए शीर्ष टूर्नामेंट ब्राउज़ करें।
  }
  {
    <a Searches Material> सामग्री/पैटर्न </a> खोज विंडो में कई सामान्य पैटर्न परिभाषित हैं जो आपको ओपनिंग या मिडलगेम अध्ययन के लिए उपयोगी लग सकते हैं।
  }
  {
    <a Searches Material> सामग्री/पैटर्न </a> खोज विंडो में किसी विशेष भौतिक स्थिति की खोज करते समय, खोज को उन खेलों तक सीमित रखना अक्सर उपयोगी होता है जो कम से कम कुछ आधे-चालों के लिए मेल खाते हैं ताकि उन खेलों को खत्म किया जा सके जहां खोजी गई स्थिति केवल संक्षेप में हुई थी।
  }
  {
    यदि आप 7 या उससे कम टुकड़ों के साथ खेल के अंत तक पहुँचते हैं, तो क्लिक करें <b>टेबल बेस</b> में बटन <a PGN>पीजीएन विंडो</a> लिचेस एंडगेम टेबलबेस से सही विश्लेषण प्राप्त करने के लिए।
  }
  {
    यदि आपके पास कोई महत्वपूर्ण डेटाबेस है जिसे आप गलती से बदलना नहीं चाहते हैं, तो इसे खोलने के बाद <b>फ़ाइल</b> मेनू से <b>रीड-ओनली...</b> का चयन करें, या इसकी फ़ाइल अनुमतियों को केवल-पढ़ने के लिए बदलें।
  }
  {
    यदि आप XBoard या WinBoard (या कोई अन्य शतरंज प्रोग्राम जो मानक FEN नोटेशन में शतरंज की स्थिति को क्लिपबोर्ड पर कॉपी कर सकता है) का उपयोग करते हैं और इसकी वर्तमान शतरंज स्थिति को स्किड कम्यूनिटी में कॉपी करना चाहते हैं, तो सबसे तेज़ और आसान तरीका है XBoard/WinBoard में फ़ाइल मेनू से <b> कॉपी पोजीशन </b> का चयन करें, फिर स्किड कम्यूनिटी में संपादन मेनू से <b> पेस्ट स्टार्ट बोर्ड </b> का चयन करें।
  }
  {
    <a Searches Header> हेडर सर्च </a> में, प्लेयर/इवेंट/साइट/राउंड नाम केस-असंवेदनशील होते हैं और नाम में कहीं भी मेल खाते हैं। आप इसके बजाय केस-संवेदी वाइल्डकार्ड खोज करना चुन सकते हैं (जहां "?" = कोई एकल वर्ण और "*" = शून्य या अधिक वर्ण) खोज पाठ "उद्धरण में" दर्ज करके। उदाहरण के लिए, बेल्जियम में नहीं बल्कि बेलग्रेड में खेले गए सभी खेलों को खोजने के लिए साइट फ़ील्ड में "*BEL" (उद्धरण वर्णों के साथ) टाइप करें।
  }
  {
    यदि आप किसी गेम में किसी चाल को उसके बाद खेली गई सभी चालों को खोए बिना सही करना चाहते हैं, तो <a Import>आयात</a> विंडो खोलें, <b>वर्तमान गेम चिपकाएँ</b> बटन दबाएँ, गलत चाल को संपादित करें और फिर <b>आयात</b> दबाएँ।
  }
  {
    यदि आपके पास एक ईसीओ वर्गीकरण फ़ाइल लोड है, तो आप <b> गेम </b> मेनू (शॉर्टकट: Ctrl + Shift + D) में <b> पहचान उद्घाटन </b> के साथ वर्तमान गेम में सबसे गहरी वर्गीकृत स्थिति में जा सकते हैं।
  }
  {
    इसका उपयोग करके दुनिया भर के नवीनतम गेम से अपडेट रहें <b>TWIC गेम्स डाउनलोड करें</b> में <b>औजार</b> मेनू. यह स्वचालित रूप से नवीनतम साप्ताहिक पीजीएन को डाउनलोड और खोलता है <b>शतरंज में सप्ताह</b>.
  }
  {
    यदि आप किसी फ़ाइल को खोलने से पहले उसके आकार या अंतिम संशोधन की तारीख की जांच करना चाहते हैं, तो इसे खोलने के लिए <a Finder> फ़ाइल खोजक </a> का उपयोग करें।
  }
  {
    किसी विशेष स्थिति के बारे में अधिक जानने के लिए एक <a OpReport> प्रारंभिक रिपोर्ट </a> बहुत अच्छी है। आप देख सकते हैं कि यह कितना अच्छा स्कोर करता है, क्या यह बार-बार छोटे ड्रा और सामान्य स्थितिगत विषयों की ओर ले जाता है।
  }
  {
    आप <a Comment>टिप्पणी संपादक</a> का उपयोग किए बिना कीबोर्ड शॉर्टकट के साथ वर्तमान चाल या स्थिति में सबसे सामान्य एनोटेशन प्रतीकों (!, !?, +=, आदि) को जोड़ सकते हैं - उदाहरण के लिए, "!" टाइप करें। फिर "!" जोड़ने के लिए रिटर्न कुंजी एनोटेशन प्रतीक. विवरण के लिए <a Moves> शतरंज चालें दर्ज करना </a> सहायता पृष्ठ देखें।
  }
  {
    यदि आप <a Tree> ट्री </a> के साथ डेटाबेस में ओपनिंग ब्राउज़ कर रहे हैं, तो आप सांख्यिकी विंडो (शॉर्टकट: Ctrl + I) खोलकर हाल ही में और उच्च-रेटेड खिलाड़ियों के बीच वर्तमान ओपनिंग कितनी अच्छी तरह स्कोर कर रही है, इसका एक उपयोगी अवलोकन देख सकते हैं।
  }
  {
    बाद एक <a Searches>खोज</a>, आप नीचे दबाकर सभी मिलान वाले गेम को आसानी से ब्राउज़ कर सकते हैं <b>Ctrl</b> और दबा रहा हूँ <b>ऊपर</b> या <b>नीचे</b> पिछला या अगला लोड करने की कुंजी <a Searches Filter>फ़िल्टर</a> खेल।
  }
  {
    विकल्प मेनू में संबंधित प्रविष्टि की जाँच करके विंडोज़ को डॉक किया जा सकता है। टैब को एक नोटबुक से दूसरे नोटबुक में खींचा और छोड़ा जा सकता है और टैब विजेट पर राइट क्लिक करके लेआउट किया जा सकता है।
  }
}
