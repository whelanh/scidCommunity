### bengali.tcl:
#  
proc setLanguage_b {} {

# File menu:
menuText b File "ফাইল" 0
menuText b FileNew "নতুন..." 0 {একটি নতুন Scid ডাটাবেস তৈরি করুন}
menuText b FileOpen "খোলা..." 0 {একটি বিদ্যমান Scid ডাটাবেস খুলুন}
menuText b FileClose "বন্ধ" 0 {সক্রিয় Scid ডাটাবেস বন্ধ করুন}
menuText b FileFinder "ফাইন্ডার" 0 {ফাইল ফাইন্ডার উইন্ডো খুলুন}
menuText b FileBookmarks "বুকমার্ক" 0 {বুকমার্ক মেনু}
menuText b FileBookmarksAdd "বুকমার্ক যোগ করুন" 0 \
  {বর্তমান ডাটাবেস গেম এবং অবস্থান বুকমার্ক করুন}
menuText b FileBookmarksFile "ফাইল বুকমার্ক" 0 \
  {বর্তমান খেলা এবং অবস্থানের জন্য একটি বুকমার্ক ফাইল করুন}
menuText b FileBookmarksEdit "বুকমার্ক সম্পাদনা করুন..." 0 \
  {বুকমার্ক মেনু সম্পাদনা করুন}
menuText b FileBookmarksList "একক তালিকা হিসাবে ফোল্ডারগুলি প্রদর্শন করুন" 0 \
  {বুকমার্ক ফোল্ডারগুলিকে একক তালিকা হিসাবে প্রদর্শন করুন, সাবমেনু নয়}
menuText b FileBookmarksSub "সাবমেনাস হিসাবে ফোল্ডারগুলি প্রদর্শন করুন" 0 \
  {বুকমার্ক ফোল্ডারগুলিকে সাবমেনু হিসাবে প্রদর্শন করুন, একটি একক তালিকা নয়}
menuText b FileMaint "রক্ষণাবেক্ষণ" 0 {Scid ডাটাবেস রক্ষণাবেক্ষণ সরঞ্জাম}
menuText b FileMaintWin "রক্ষণাবেক্ষণ উইন্ডো" 0 \
  {Scid ডাটাবেস রক্ষণাবেক্ষণ উইন্ডো খুলুন/বন্ধ করুন}
menuText b FileMaintCompact "কমপ্যাক্ট ডাটাবেস..." 0 \
  {কমপ্যাক্ট ডাটাবেস ফাইল, মুছে ফেলা গেম এবং অব্যবহৃত নাম অপসারণ}
menuText b FileMaintClass "ECO-শ্রেণীবদ্ধ গেম..." 2 \
  {সমস্ত গেমের ECO কোড পুনরায় গণনা করুন}
menuText b FileMaintSort "ডাটাবেস সাজান..." 0 \
  {ডাটাবেসে সমস্ত গেম সাজান}
menuText b FileMaintDelete "টুইন গেম মুছুন..." 0 \
  {টুইন গেম খুঁজুন এবং সেগুলি মুছে ফেলার জন্য সেট করুন}
menuText b FileMaintTwin "টুইন চেকার উইন্ডো" 0 \
  {টুইন চেকার উইন্ডো খুলুন/আপডেট করুন}
menuText b FileMaintName "নামের বানান" 0 {নাম সম্পাদনা এবং বানান সরঞ্জাম}
menuText b FileMaintNameEditor "নাম সম্পাদক" 0 \
  {নাম সম্পাদক উইন্ডো খুলুন/বন্ধ করুন}
menuText b FileMaintNamePlayer "প্লেয়ারের নাম বানান..." 11 \
  {বানান চেক ফাইল ব্যবহার করে প্লেয়ারের নাম বানান চেক করুন}
menuText b FileMaintNameEvent "বানান পরীক্ষা ইভেন্টের নাম..." 11 \
  {বানান চেক ফাইল ব্যবহার করে ইভেন্টের নাম বানান পরীক্ষা করুন}
menuText b FileMaintNameSite "সাইটের নাম বানান পরীক্ষা করুন..." 11 \
  {বানান চেক ফাইল ব্যবহার করে সাইটের নাম বানান পরীক্ষা করুন}
menuText b FileMaintNameRound "বানান চেক রাউন্ড নাম..." 11 \
  {বানান চেক ফাইল ব্যবহার করে রাউন্ড নামের বানান পরীক্ষা করুন}
menuText b FileReadOnly "শুধুমাত্র পঠনযোগ্য..." 0 \
  {বর্তমান ডাটাবেসকে শুধুমাত্র পঠন হিসাবে বিবেচনা করুন, পরিবর্তনগুলি প্রতিরোধ করুন}
menuText b FileSwitch "ডাটাবেসে স্যুইচ করুন" 0 \
  {একটি ভিন্ন খোলা ডাটাবেসে স্যুইচ করুন}
menuText b FileOpenLichessTournament "ওপেন লিচেস টুর্নামেন্ট" 0 {লাইভ লিচেস টুর্নামেন্ট সম্প্রচার গেমগুলি ডাউনলোড করুন এবং খুলুন}
menuText b FileImportLichess "আমার Lichess আমদানি" 0 {আপনার Lichess অ্যাকাউন্ট থেকে গেম আমদানি করুন}
menuText b FileImportChessCom "আমার chess.com আমদানি করুন" 0 {আপনার chess.com অ্যাকাউন্ট থেকে গেম আমদানি করুন}
menuText b FileExit "প্রস্থান করুন" 1 {প্রস্থান করুন Scid}
menuText b FileMaintFixBase "মেরামত বেস" 0 {একটি দূষিত বেস মেরামত করার চেষ্টা করুন}

# Edit menu:
menuText b Edit "সম্পাদনা করুন" 0
menuText b EditAdd "বৈচিত্র যোগ করুন" 0 {গেমের এই পদক্ষেপে একটি বৈচিত্র যোগ করুন}
menuText b EditDelete "বৈচিত্র মুছুন" 0 {এই পদক্ষেপের জন্য একটি বৈচিত্র মুছুন}
menuText b EditFirst "প্রথম পরিবর্তন করুন" 5 \
  {তালিকায় প্রথম হওয়ার জন্য একটি বৈচিত্র প্রচার করুন}
menuText b EditMain "বৈচিত্র্যকে প্রধান লাইনে উন্নীত করুন" 21 \
  {প্রধান লাইন হতে একটি বৈচিত্র প্রচার করুন}
menuText b EditStrip "স্ট্রিপ" 3 {এই গেম থেকে মন্তব্য বা তারতম্য ফালা}
menuText b EditUndo "পূর্বাবস্থায় ফেরান" 0 {শেষ খেলা পরিবর্তন পূর্বাবস্থায় ফেরান}
menuText b EditRedo "আবার করুন" 0 {শেষ খেলা পরিবর্তন পুনরায় করুন}
menuText b EditStripComments "মন্তব্য" 0 \
  {এই গেম থেকে সমস্ত মন্তব্য এবং টীকা ছিনিয়ে নিন}
menuText b EditStripCommentsNotAnnos "মন্তব্য, টীকা নয়" 0 \
  {এই গেম থেকে মন্তব্যগুলি সরান, তবে টীকাগুলি (NAGs) রাখুন}
menuText b EditStripVars "বৈচিত্র" 0 {এই গেম থেকে সমস্ত বৈচিত্র বাদ দিন}
menuText b EditStripAll "মন্তব্য এবং বৈচিত্র" 0 \
  {এই গেম থেকে সমস্ত মন্তব্য, টীকা এবং বৈচিত্র বাদ দিন}
menuText b EditStripBegin "শুরু থেকেই চলে" 1 \
  {খেলার শুরু থেকেই স্ট্রিপ মুভ করে}
menuText b EditStripEnd "শেষ পর্যন্ত চলে" 0 \
  {স্ট্রিপ খেলার শেষে চলে যায়}
menuText b EditReset "খালি ক্লিপবেস" 0 \
  {সম্পূর্ণ খালি হতে ক্লিপবেস রিসেট করুন}
menuText b EditCopy "এই গেমটি ক্লিপবেসে কপি করুন" 0 \
  {ক্লিপবেস ডাটাবেসে এই গেমটি কপি করুন}
menuText b EditPaste "শেষ ক্লিপবেস গেমটি আটকান" 0 \
  {সক্রিয় ক্লিপবেস গেমটি এখানে পেস্ট করুন}
menuText b EditPastePGN "PGN গেম হিসাবে ক্লিপবোর্ড পাঠ্য আটকান..." 18 \
  {PGN স্বরলিপিতে ক্লিপবোর্ড পাঠ্যটিকে একটি গেম হিসাবে ব্যাখ্যা করুন এবং এটি এখানে পেস্ট করুন}
menuText b EditNullMove "নাল মুভ" 0 {একটি নাল মুভ ঢোকান (একটি পদক্ষেপ এড়িয়ে যান)}
menuText b EditSetup "স্টার্ট বোর্ড সেট আপ করুন..." 0 \
  {এই গেমের জন্য শুরুর অবস্থান সেট করুন}
menuText b EditCopyBoard "কপি অবস্থান" 6 \
  {পাঠ্য নির্বাচন (ক্লিপবোর্ড) এ FEN স্বরলিপিতে বর্তমান বোর্ডটি অনুলিপি করুন}
menuText b EditPasteBoard "স্টার্ট বোর্ড আটকান" 12 \
  {বর্তমান পাঠ্য নির্বাচন থেকে স্টার্ট বোর্ড সেট করুন (ক্লিপবোর্ড)}
menuText b ConfigureScid "পছন্দ..." 0 {SCID-এর জন্য সমস্ত বিকল্প কনফিগার করুন}

# Game menu:
menuText b Game "খেলা" 0
menuText b GameNew "নতুন খেলা" 0 {একটি খালি খেলা রিসেট}
menuText b GameFirst "প্রথম খেলা লোড করুন" 5 {প্রথম ফিল্টার করা খেলা লোড করুন}
menuText b GamePrev "আগের খেলা লোড করুন" 5 {আগের ফিল্টার করা গেমটি লোড করুন}
menuText b GameReload "বর্তমান গেমটি পুনরায় লোড করুন" 3 \
  {এই গেমটি পুনরায় লোড করুন, করা যেকোনো পরিবর্তন বাতিল করে}
menuText b GameNext "পরবর্তী গেম লোড করুন" 7 {পরবর্তী ফিল্টার করা গেমটি লোড করুন}
menuText b GameLast "শেষ খেলা লোড করুন" 8 {শেষ ফিল্টার করা খেলা লোড করুন}
menuText b GameRandom "লোড র্যান্ডম খেলা" 8 {একটি এলোমেলো ফিল্টার করা গেম লোড করুন}
menuText b GameNumber "গেম নম্বর লোড করুন..." 5 \
  {একটি গেম এর নম্বর লিখুন লোড করুন}
menuText b GameReplace "সংরক্ষণ করুন: গেমটি প্রতিস্থাপন করুন..." 6 \
  {পুরানো সংস্করণ প্রতিস্থাপন, এই গেম সংরক্ষণ করুন}
menuText b GameAdd "সংরক্ষণ করুন: নতুন গেম যোগ করুন..." 6 \
  {এই গেমটিকে ডাটাবেসে একটি নতুন গেম হিসাবে সংরক্ষণ করুন}
menuText b GameDelete "গেম মুছুন" 0 {বর্তমান গেমের পতাকা মুছুন টগল করুন}
menuText b GameDeepest "খোলার সনাক্তকরণ" 0 \
  {ECO বইতে তালিকাভুক্ত গভীরতম গেমের অবস্থানে যান}
menuText b GameGotoMove "মুভ নম্বরে যান..." 5 \
  {বর্তমান গেমে একটি নির্দিষ্ট সরানো নম্বরে যান}
menuText b GameNovelty "নতুনত্ব খুঁজুন..." 7 \
  {এই গেমের প্রথম চালটি খুঁজুন যা আগে খেলেনি}
menuText b PlayTournament "টুর্নামেন্ট খেলুন..." 0 \
    {একটি ইঞ্জিন টুর্নামেন্ট খেলুন}

# Search Menu:
menuText b Search "অনুসন্ধান করুন" 0
menuText b SearchQuickFind "দ্রুত খুঁজুন..." 0 {অনুসন্ধান কমান্ড, উইন্ডোজ, ডাটাবেস, খোলা, ইঞ্জিন, পছন্দ এবং সাহায্য}
menuText b SearchReset "ফিল্টার রিসেট করুন" 0 {ফিল্টার রিসেট করুন যাতে সমস্ত গেম অন্তর্ভুক্ত করা হয়}
menuText b SearchResetAll "সমস্ত খোলা ডেটাবেসে ফিল্টার রিসেট করুন" 0 {প্রতিটি খোলা ডাটাবেসের ফিল্টারে প্রতিটি গেম অন্তর্ভুক্ত করুন}
menuText b SearchNegate "নেগেট ফিল্টার" 0 {শুধুমাত্র বাদ দেওয়া গেমগুলিকে অন্তর্ভুক্ত করতে ফিল্টারটি বাতিল করুন৷}
menuText b SearchCurrent "বর্তমান বোর্ড..." 0 {বর্তমান বোর্ড অবস্থানের জন্য অনুসন্ধান করুন}
menuText b SearchHeader "হেডার..." 0 {হেডার (প্লেয়ার, ইভেন্ট, ইত্যাদি) তথ্য দ্বারা অনুসন্ধান করুন}
menuText b SearchMaterial "উপাদান/প্যাটার্ন..." 0 {উপাদান বা বোর্ড নিদর্শন জন্য অনুসন্ধান}
menuText b SearchMoves "চলে..." 0 {মূল লাইনে চলনের একটি ক্রম অনুসন্ধান করুন}
menuText b SearchCQL "CQL..." 0 {Chess Query Language কোয়েরি দিয়ে অনুসন্ধান করুন}
menuText b SearchComments "মন্তব্য অনুসন্ধান করুন..." 0 {বর্তমান ফিল্টারে গেমের মন্তব্য অনুসন্ধান করুন}
menuText b SearchUsing "অনুসন্ধান ফাইল ব্যবহার করে..." 0 {একটি SearchOptions ফাইল ব্যবহার করে অনুসন্ধান করুন}

# Windows menu:
menuText b Windows "উইন্ডোজ" 0
menuText b WindowsComment "মন্তব্য সম্পাদক" 0 {মন্তব্য সম্পাদক খুলুন/বন্ধ করুন}
menuText b WindowsGList "খেলা তালিকা" 0 {গেম লিস্ট উইন্ডো খুলুন/বন্ধ করুন}
menuText b WindowsPGN "পিজিএন উইন্ডো" 0 \
  {PGN (গেম নোটেশন) উইন্ডো খুলুন/বন্ধ করুন}
menuText b WindowsPList "প্লেয়ার ফাইন্ডার" 2 {প্লেয়ার ফাইন্ডার খুলুন/বন্ধ করুন}
menuText b WindowsTmt "টুর্নামেন্ট ফাইন্ডার" 2 {টুর্নামেন্ট ফাইন্ডার খুলুন/বন্ধ করুন}
menuText b WindowsSwitcher "ডাটাবেস সুইচার" 0 \
  {ডাটাবেস সুইচার উইন্ডো খুলুন/বন্ধ করুন}
menuText b WindowsMaint "রক্ষণাবেক্ষণ উইন্ডো" 0 \
  {রক্ষণাবেক্ষণ উইন্ডো খুলুন/বন্ধ করুন}
menuText b WindowsECO "ECO ব্রাউজার" 0 {ECO ব্রাউজার উইন্ডো খুলুন/বন্ধ করুন}
menuText b WindowsStats "পরিসংখ্যান উইন্ডো" 0 \
  {ফিল্টার পরিসংখ্যান উইন্ডো খুলুন/বন্ধ করুন}
menuText b WindowsTree "গাছের জানালা" 0 {ট্রি উইন্ডো খুলুন/বন্ধ করুন}
menuText b WindowsBook "বইয়ের জানালা" 0 {বইয়ের উইন্ডো খুলুন/বন্ধ করুন}
menuText b WindowsCorrChess "চিঠিপত্র উইন্ডো" 0 {চিঠিপত্র উইন্ডো খুলুন/বন্ধ করুন}
menuText b WindowsGraph "বিশ্লেষণ গ্রাফ" 0 {মুভের সময় এবং মূল্যায়ন সহ গ্রাফ উইন্ডোটি খুলুন}
menuText b WindowsWebInterface "ওয়েব ইন্টারফেস" 0 {ওয়েব ইন্টারফেস শুরু করুন এবং এটি আপনার ওয়েব ব্রাউজারে খুলুন (এটি আপনার বেস ফোল্ডার এবং সম্প্রতি ব্যবহৃত ডাটাবেস পরিবেশন করে)}
menuText b WindowsWebStop "ওয়েব ইন্টারফেস বন্ধ করুন" 1 {ওয়েব ইন্টারফেস বন্ধ করুন}
menuText b WindowsPresentationBoard "উপস্থাপনা বোর্ড" 0 {প্রজেক্টর বা দ্বিতীয় স্ক্রীনের জন্য শুধুমাত্র বোর্ডের উইন্ডোটি খুলুন/বন্ধ করুন যা প্রধান বোর্ড অনুসরণ করে}
menuText b WindowsPresentationFreeze "ফ্রিজ প্রেজেন্টেশন বোর্ড" 0 {উপস্থাপনা বোর্ড বন্ধ/পুনরায় শুরু করুন, যাতে দর্শকরা না দেখেই গেমটি নেভিগেট করা যায়}
translate b PresentationFrozen {হিমায়িত - উপস্থাপনা বোর্ড অনুসরণ করছে না}

menuText b WindowsEPD "EPD উইন্ডো..." 0 {একটি EPD (পজিশন ফাইল) সম্পাদক উইন্ডো খুলুন}

# EPD window:
translate b EpdPasteAnal {পেস্ট বিশ্লেষণ}
translate b EpdSortOpcodes {অপকোড সাজান}
translate b EpdAddPosition {অবস্থান যোগ করুন}
translate b EpdFindPos {গেমে অবস্থান খুঁজুন}
translate b EpdAnalPosition {অবস্থান বিশ্লেষণ করুন...}
translate b EpdStripOpcodes {স্ট্রিপ অপকোড...}
translate b EpdAnnotateTime {অবস্থান প্রতি সেকেন্ড}
translate b EpdCountBestMoves {সেরা চাল গণনা}
translate b EpdSaveLog {ফাইলে ফলাফল সংরক্ষণ করুন}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate b EpdAnalysisTitle {EPD বিশ্লেষণ}
translate b EpdAnalysisRunning {আরেকটি EPD বিশ্লেষণ ইতিমধ্যেই চলছে।}
translate b EpdAnalysisMinTime {বিশ্লেষণের সময় কমপক্ষে 1 সেকেন্ড হতে হবে।}
translate b EpdAnalysisStartFailed {বিশ্লেষণ ইঞ্জিন শুরু করতে ব্যর্থ হয়েছে: %s}
translate b EpdAnalysisError {EPD বিশ্লেষণ ত্রুটি: %s}
translate b EpdAnalysisStopped {বিশ্লেষণ বন্ধ।}
translate b EpdAnalysisStopping {থামছে...}
translate b EpdEngineNotStarted {ইঞ্জিন অনুসন্ধান শুরু করেনি}
translate b EpdEngineNoResult {ইঞ্জিন কোন ফলাফল ফিরে}
translate b EpdSearchAlreadyRunning {একটি অনুসন্ধান ইতিমধ্যেই চলছে}
translate b EpdNoEngineConfigured {কোন ইঞ্জিন কনফিগার করা হয় না}
translate b EpdOnlyUci {শুধুমাত্র UCI ইঞ্জিন সমর্থিত}
translate b EpdEngineDisconnected {ইঞ্জিন সংযোগ বিচ্ছিন্ন}
translate b EpdEngineNoAnswer {ইঞ্জিন উত্তর দেয়নি}
translate b EpdDontSave {সংরক্ষণ করবেন না}
translate b EpdReadOnly {শুধুমাত্র পঠনযোগ্য}
translate b EpdAltered {পরিবর্তিত}
translate b EpdNoMoves {কোন নড়াচড়া}
translate b positions {অবস্থান}
translate b EpdDeleteRow {সারি মুছুন}
translate b EpdCloseWarning {এই EPD ফাইলটি পরিবর্তন করা হয়েছে।\nআপনি কি এটি সংরক্ষণ করতে চান?}
translate b EpdDeletePosition {অবস্থান মুছুন}
translate b EpdCopyRecord {কপি রেকর্ড}
translate b EpdPasteRecord {পেস্ট রেকর্ড}

# Tools menu:
menuText b Tools "টুলস" 0
menuText b ToolsConfigureEngines "ইঞ্জিন কনফিগার করুন" 10 {ইঞ্জিনের কনফিগারেশন পরিচালনা করুন}
menuText b ToolsEngineWindow "ইঞ্জিন উইন্ডো..." 0 {একটি দাবা ইঞ্জিনের জানালা খুলুন}
menuText b ToolsCross "ক্রসস্টেবল" 0 {এই গেমের জন্য টুর্নামেন্ট ক্রসটেবল দেখান}
menuText b ToolsFilterGraph "রিল ফিল্টার গ্রাফ" 12 {আপেক্ষিক মানগুলির জন্য ফিল্টার গ্রাফ উইন্ডো খুলুন/বন্ধ করুন}
menuText b ToolsAbsFilterGraph "অ্যাবস ফিল্টার গ্রাফ" 7 {পরম মানগুলির জন্য ফিল্টার গ্রাফ উইন্ডো খুলুন/বন্ধ করুন}
menuText b ToolsOpReport "উদ্বোধনী প্রতিবেদন" 0 {বর্তমান অবস্থানের জন্য একটি উদ্বোধনী প্রতিবেদন তৈরি করুন}
menuText b ToolsOpenBaseAsTree "গাছ হিসাবে খোলা ভিত্তি ..." 0   {একটি বেস খুলুন এবং এটি ট্রি উইন্ডোতে ব্যবহার করুন}
menuText b ToolsOpenRecentBaseAsTree "গাছ হিসাবে সাম্প্রতিক বেস খুলুন" 0   {একটি সাম্প্রতিক বেস খুলুন এবং এটি ট্রি উইন্ডোতে ব্যবহার করুন}
menuText b ToolsTracker "পিস ট্র্যাকার"  6 {পিস ট্র্যাকার উইন্ডো খুলুন}
menuText b ToolsTraining "প্রশিক্ষণ"  0 {প্রশিক্ষণের সরঞ্জাম (কৌশল, খোলা,...)}
menuText b ToolsPlayVsEngine "খেলা বনাম ইঞ্জিন"  0 {একটি দাবা ইঞ্জিনের বিরুদ্ধে একটি খেলা খেলুন}
menuText b ToolsTrainOpenings "খোলা"  0 {একটি সংগ্রহশালা সঙ্গে ট্রেন}
menuText b ToolsTrainTactics "কৌশল"  0 {কৌশল সমাধান করুন}
menuText b ToolsTrainFindBestMove "সেরা পদক্ষেপ খুঁজুন"  0 {সেরা পদক্ষেপ খুঁজুন}
menuText b ToolsTrainFics "FICS এ খেলুন"  0 {freechess.org এ খেলুন}
menuText b ToolsEngineTournament "ইঞ্জিন টুর্নামেন্ট"  0 {দাবা ইঞ্জিনের মধ্যে একটি টুর্নামেন্ট শুরু করুন}
menuText b ToolsTimeAnalysis "সময় বিশ্লেষণ" 0 {বর্তমান গেমের জন্য ঘড়ির সময় গ্রাফ দেখান}
menuText b ToolsBookTuning "বই টিউনিং" 0 {বই টিউনিং}
menuText b ToolsCtgConvert "CTG কে OBR এ রূপান্তর করুন..." 0 {একটি ChessBase CTG বইকে একটি OpenBook Rich (.obr) বইতে রূপান্তর করুন৷}
menuText b ToolsOpeningBuilder "বিল্ডার খোলা হচ্ছে..." 0 {খোলা খেলা যোগ করুন, বোর্ড অবস্থান থেকে, সংগ্রহশালা লাইন অধ্যয়ন}
menuText b ToolsRapidAnnotate "স্কোর গ্রাফ থেকে টীকা" 0 {বর্তমান গেমে ইঞ্জিন স্কোর গ্রাফের মূল্যায়ন এবং টীকা লিখুন (Ctrl+Shift+A)}
menuText b ToolsDownloadTWIC "TWIC গেম ডাউনলোড করুন" 0 {সর্বশেষ দ্য উইক ইন চেস (TWIC) গেম ডাউনলোড করুন}
menuText b ToolsConnectHardware "হার্ডওয়্যার সংযোগ করুন" 8 {বাহ্যিক হার্ডওয়্যার সংযোগ করুন}

menuText b ToolsPInfo "প্লেয়ার তথ্য"  0 \
  {প্লেয়ার তথ্য উইন্ডো খুলুন/আপডেট করুন}
menuText b ToolsPlayerReport "প্লেয়ার রিপোর্ট..." 3 \
  {একটি প্লেয়ার রিপোর্ট তৈরি করুন}
menuText b ToolsRating "রেটিং গ্রাফ" 0 \
  {বর্তমান গেম প্লেয়ারদের রেটিং ইতিহাস গ্রাফ করুন}
menuText b ToolsExpCurrent "বর্তমান খেলা রপ্তানি করুন" 8 \
  {একটি টেক্সট ফাইল বর্তমান খেলা লিখুন}
menuText b ToolsExpCurrentPGN "PGN ফাইলে গেম রপ্তানি করুন..." 15 \
  {একটি PGN ফাইলে বর্তমান গেমটি লিখুন}
menuText b ToolsExpCurrentHTML "HTML ফাইলে গেম রপ্তানি করুন..." 15 \
  {একটি HTML ফাইলে বর্তমান গেম লিখুন}
menuText b ToolsExpCurrentHTMLJS "HTML এবং JavaScript ফাইলে গেম রপ্তানি করুন..." 15 {একটি HTML এবং JavaScript ফাইলে বর্তমান গেমটি লিখুন}
menuText b ToolsExpCurrentRTF "RTF ফাইলে গেম রপ্তানি করুন..." 15 \
  {মন্তব্য বিন্যাস সংরক্ষণ করে একটি RTF ফাইলে বর্তমান গেমটি লিখুন}
menuText b ToolsExpFilter "সমস্ত ফিল্টার গেম রপ্তানি করুন" 1 \
  {সমস্ত ফিল্টার করা গেমগুলি একটি পাঠ্য ফাইলে লিখুন}
menuText b ToolsExpFilterPGN "PGN ফাইলে ফিল্টার রপ্তানি করুন..." 17 \
  {একটি PGN ফাইলে সমস্ত ফিল্টার করা গেম লিখুন}
menuText b ToolsExpFilterHTML "HTML ফাইলে ফিল্টার রপ্তানি করুন..." 17 \
  {সমস্ত ফিল্টার করা গেম একটি HTML ফাইলে লিখুন}
menuText b ToolsExpFilterHTMLJS "HTML এবং JavaScript ফাইলে ফিল্টার রপ্তানি করুন..." 17 {একটি HTML এবং JavaScript ফাইলে সমস্ত ফিল্টার করা গেম লিখুন}
menuText b ToolsExpFilterRTF "RTF ফাইলে ফিল্টার রপ্তানি করুন..." 17 \
  {সমস্ত ফিল্টার করা গেমগুলিকে মন্তব্য বিন্যাস সংরক্ষণ করে একটি RTF ফাইলে লিখুন}
menuText b ToolsExpFilterCB "চেসবেসে ফিল্টার রপ্তানি করুন..." 17 \
  {একটি নতুন চেসবেস ডাটাবেসে সমস্ত ফিল্টার করা গেমগুলি লিখুন৷}
menuText b ToolsImportOne "একটি PGN গেম আমদানি করুন..." 0 \
  {PGN পাঠ্য থেকে একটি গেম আমদানি করুন৷}
menuText b ToolsImportFile "PGN ফাইল থেকে গেম ইম্পোর্ট করুন..." 7 {PGN ফাইল(গুলি) থেকে গেম ইম্পোর্ট করুন}
menuText b ToolsImportExportFolder "ডাটাবেসের একটি ফোল্ডার আমদানি/রপ্তানি..." 0 \
  {একটি ফোল্ডারের প্রতিটি PGN এবং ChessBase ফাইলকে একটি Scid ডাটাবেসে পরিণত করুন, অথবা প্রতিটি Scid ডাটাবেসকে একটি ChessBase এ পরিণত করুন}
menuText b DbImportLumbra "লুম্ব্রা গিগাবেস আমদানি করুন" 7 {Lumbra এর গিগাবেসকে একটি নতুন বা একটি উন্মুক্ত ডাটাবেসে আমদানি করুন, এটি ইতিমধ্যেই রয়েছে এমন গেমগুলি এড়িয়ে যান}
menuText b DbImportAjedrezCorr "Ajedrez করেসপন্ডেন্স আমদানি করুন" 8 {Ajedrez ডেটা চিঠিপত্র গেমগুলিকে একটি নতুন বা একটি উন্মুক্ত ডাটাবেসে ডাউনলোড করুন, এটি ইতিমধ্যেই রয়েছে এমন গেমগুলি এড়িয়ে যান}
menuText b DbImportAjedrezOTB "Ajedrez OTB আমদানি করুন" 16 {Ajedrez ডেটা ওভার-দ্য-বোর্ড গেমগুলিকে একটি নতুন বা একটি উন্মুক্ত ডাটাবেসে ডাউনলোড করুন, এটি ইতিমধ্যেই রয়েছে এমন গেমগুলি এড়িয়ে যান}
menuText b DbImportMillionBase "MillionBase আমদানি করুন" 7 {MillionBase 3.45 একটি নতুন বা একটি উন্মুক্ত ডাটাবেসে ডাউনলোড করুন, এটি ইতিমধ্যেই রয়েছে এমন গেমগুলি এড়িয়ে যান৷}
menuText b ToolsDownloadManager "ডাউনলোড ম্যানেজার..." 0 {ইঞ্জিন, ক্লাউড ইঞ্জিন, ডাটাবেস এবং স্টাডি ডাউনলোড করুন}
menuText b FileImportRTF "RTF গেম আমদানি করুন..." 0 \
  {scidCommunity দ্বারা তৈরি একটি RTF ফাইল থেকে একটি গেম আমদানি করুন৷}
menuText b ToolsStartEngine1 "স্টার্ট ইঞ্জিন ১" 13  {স্টার্ট ইঞ্জিন ১}
menuText b ToolsStartEngine2 "স্টার্ট ইঞ্জিন 2" 13  {স্টার্ট ইঞ্জিন 2}
menuText b ToolsCaptureBoard "বর্তমান বোর্ড ক্যাপচার করুন..." 5  {বর্তমান বোর্ডটিকে একটি চিত্র হিসাবে সংরক্ষণ করুন।}

# Play menu
menuText b Play "খেলা" 0
menuText b LichessPuzzles "লিচেস পাজল" 0 {লিচেস পাজলগুলি ইন্টারেক্টিভভাবে সমাধান করুন}
menuText b Woodpecker "কাঠঠোকরা পদ্ধতি" 0 {চক্রে প্রশিক্ষণের কৌশল: একই সেট, প্রতিবার দ্রুত}

# --- Correspondence Chess
menuText b CCResign "পদত্যাগ করুন" 1 {পদত্যাগ করুন (ইমেলের মাধ্যমে নয়)}
menuText b CCClaimDraw "দাবি ড্র" 6 {সরানো পাঠান এবং একটি ড্র দাবি করুন (ইমেলের মাধ্যমে নয়)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText b Options "অপশন" 0
menuText b OptionsBoardGraphics "বর্গক্ষেত্র..." 0 {বর্গক্ষেত্রের জন্য টেক্সচার নির্বাচন করুন}
translate b OptionsBGW {বর্গক্ষেত্রের জন্য টেক্সচার নির্বাচন করুন}
translate b OptionsBoardGraphicsText {সাদা এবং কালো স্কোয়ারের জন্য গ্রাফিক ফাইল নির্বাচন করুন:}
menuText b OptionsBoardNames "আমার খেলোয়াড়ের নাম..." 0 {আমার খেলোয়াড়ের নাম সম্পাদনা করুন}
menuText b OptionsExport "রপ্তানি হচ্ছে" 0 {টেক্সট এক্সপোর্ট বিকল্প পরিবর্তন করুন}
menuText b OptionsExportPGNText "PGN ফাইলের পাঠ্য" 0
menuText b OptionsExportHTMLText "HTML ফাইলের পাঠ্য" 0
menuText b OptionsFonts "হরফ" 0 {ফন্ট পরিবর্তন করুন}
menuText b OptionsFontsRegular "নিয়মিত" 0 {নিয়মিত ফন্ট পরিবর্তন করুন}
menuText b OptionsFontsMenu "মেনু" 0 {মেনু ফন্ট পরিবর্তন করুন}
menuText b OptionsFontsSmall "ছোট" 0 {ছোট ফন্ট পরিবর্তন করুন}
menuText b OptionsFontsTiny "ক্ষুদ্র" 0 {ছোট ফন্ট পরিবর্তন করুন}
menuText b OptionsFontsFixed "স্থির" 0 {স্থির-প্রস্থের ফন্ট পরিবর্তন করুন}
menuText b OptionsGInfo "খেলা তথ্য" 0 {খেলা তথ্য বিকল্প}
menuText b OptionsLanguage "ভাষা" 0 {মেনু ভাষা নির্বাচন করুন}
menuText b OptionsMovesTranslatePieces "টুকরা অনুবাদ" 0 {টুকরা প্রথম অক্ষর অনুবাদ}
menuText b OptionsMovesHighlightLastMove "শেষ পদক্ষেপ হাইলাইট করুন" 0 {শেষ পদক্ষেপ হাইলাইট করুন}
menuText b OptionsMovesHighlightLastMoveDisplay "স্কোয়ার দেখান" 0 {শেষ মুভ হাইলাইট প্রদর্শন করুন}
menuText b OptionsMovesHighlightLastMoveWidth "প্রস্থ" 0 {লাইনের পুরুত্ব}
menuText b OptionsMovesHighlightLastMoveColor "রঙ" 0 {লাইনের রঙ}
menuText b OptionsMovesHighlightLastMoveArrow "তীর দেখান" 0 {হাইলাইট সহ একটি তীর দেখান}
menuText b OptionsMovesHighlightLastMoveNag "টীকা চিহ্ন দেখান" 0
menuText b OptionsMovesHighlightLastMoveEval "মূল্যায়ন চিহ্ন দেখান" 0
menuText b OptionsMoves "নড়াচড়া করে" 0 {প্রবেশের বিকল্পগুলি সরান}
menuText b OptionsGamelist "খেলার তালিকা" 0 {গেম তালিকার বিকল্প}
menuText b OptionsMovesAnimate "অ্যানিমেশন সময়" 1 \
  {চালগুলি অ্যানিমেট করতে ব্যবহৃত সময়ের পরিমাণ সেট করুন}
menuText b OptionsMovesDelay "অটোপ্লে সময় বিলম্ব..." 1 \
  {অটোপ্লে মোডের জন্য সময় বিলম্ব সেট করুন}
menuText b OptionsMovesCoord "স্থানাঙ্ক সরানো এন্ট্রি" 0 \
  {স্থানাঙ্ক-শৈলী সরানো এন্ট্রি গ্রহণ করুন (যেমন "g1f3")}
menuText b OptionsMovesSuggest "প্রস্তাবিত পদক্ষেপগুলি দেখান৷" 0 \
  {সরানোর পরামর্শ চালু/বন্ধ করুন}
menuText b OptionsShowVarPopup "বৈচিত্র্যের উইন্ডো দেখান" 0 {একটি ভিন্নতা উইন্ডোর প্রদর্শন চালু/বন্ধ করুন}
menuText b OptionsRepetitionAlert "পুনরাবৃত্তি সতর্কতা" 0 {কিভাবে একটি বারবার অবস্থান ঘোষণা}
menuText b OptionsRepetitionOff "বন্ধ" 0 {পুনরাবৃত্তি ঘোষণা করবেন না}
menuText b OptionsRepetitionBanner "ব্যানার" 0 {একটি নন-ব্লকিং ব্যানার দেখান যা নিজে থেকেই বিবর্ণ হয়ে যায়}
menuText b OptionsRepetitionDialog "পপ-আপ ডায়ালগ" 0 {একটি মডেল ডায়ালগ দেখান যা অবশ্যই খারিজ করতে হবে}
translate b RepetitionTwice {2-গুণ পুনরাবৃত্তি}
translate b RepetitionThreefold {আঁকা - 3 ভাঁজ পুনরাবৃত্তি}
menuText b OptionsMovesSpace "স্থানান্তর নম্বরের পরে স্পেস যোগ করুন" 0 {স্থানান্তর নম্বরের পরে স্পেস যোগ করুন}
menuText b OptionsMovesEngineMoveNumbers "ইঞ্জিন উইন্ডোতে নম্বর সরান" 0 {ইঞ্জিন উইন্ডোর লাইনে সরানো সংখ্যা দেখান}
menuText b OptionsMovesLichess "টীকাগুলির জন্য লিচেস/চেসবেস বিন্যাস" 0 {বর্গাকার মার্কার এবং তীরগুলির জন্য Lichess/ChessBase বিন্যাস ব্যবহার করুন}
menuText b OptionsMovesKey "কীবোর্ড সমাপ্তি" 0 \
  {চালু/বন্ধ কীবোর্ড সরানো স্বয়ংক্রিয়-সম্পূর্ণতা}
menuText b OptionsMovesShowVarArrows "বৈচিত্র্যের জন্য তীর দেখান" 0 {বৈচিত্র্যের চাল দেখানো তীরগুলি চালু/বন্ধ করুন}
menuText b OptionsMovesShowEngineVariationArrows "ইঞ্জিন বৈচিত্র্যের জন্য তীর দেখান" 0 {মাল্টিপিভি মোডে ইঞ্জিনের বৈচিত্র্যের লাইন দেখানো তীরগুলি চালু/বন্ধ করুন}
menuText b OptionsMovesGlossOfDanger "কালার কোডেড গ্লস অফ ডেঞ্জার" 0 {বিপদের রঙিন কোডেড গ্লস চালু/বন্ধ করুন}
translate b OptionsGlistWheelRows {চাকার খাঁজ প্রতি সারি}
translate b OptionsMovesTreeDepth {ডিফল্ট ট্রি উইন্ডো সরানোর গভীরতা}
translate b OptionsMovesEnginePvLength {ইঞ্জিন পিভি প্রদর্শনের দৈর্ঘ্য}
translate b OptionsMovesEngineHistory {ইঞ্জিন অনুসন্ধান ইতিহাস দেখান}
menuText b OptionsNumbers "নম্বর বিন্যাস" 0 {নম্বর বিন্যাস নির্বাচন করুন}
menuText b OptionsTheme "থিম" 0 {ইন্টারফেসের চেহারা পরিবর্তন করুন}
menuText b OptionsWindows "উইন্ডোজ" 0 {উইন্ডো বিকল্প}
menuText b OptionsSounds "শব্দ" 2 {সরানো ঘোষণার শব্দ কনফিগার করুন}
menuText b OptionsResources "সম্পদ..." 0 {সম্পদ ফাইল এবং ফোল্ডার নির্বাচন করুন}
menuText b OptionsWindowsDock "ডক জানালা" 0 {ডক উইন্ডোজ (পুনরায় চালু করতে হবে)}
menuText b OptionsQuickFindBar "কুইক ফাইন্ড বার দেখান" 5 {প্রধান উইন্ডোর শীর্ষে কুইক ফাইন্ড সার্চ বার দেখান বা লুকান}
menuText b OptionsWindowsSaveLayout "বিন্যাস সংরক্ষণ করুন" 0 {বিন্যাস সংরক্ষণ করুন}
menuText b OptionsWindowsRestoreLayout "লেআউট পুনরুদ্ধার করুন" 0 {লেআউট পুনরুদ্ধার করুন}
menuText b OptionsResetGeometry "উইন্ডো জ্যামিতি রিসেট করুন" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText b OptionsLayoutDefault "1 (ডিফল্ট)" 0
menuText b OptionsWindowsShowGameInfo "খেলার তথ্য দেখান" 0 {খেলার তথ্য দেখান}
menuText b OptionsWindowsAutoLoadLayout "অটো লোড প্রথম লেআউট" 0 {স্টার্টআপে প্রথম লেআউট স্বয়ংক্রিয়ভাবে লোড করুন}
menuText b OptionsECO "ECO ফাইল" 7 {ECO শ্রেণীবিভাগ ফাইল লোড করুন}
menuText b OptionsSpell "বানান পরীক্ষা ফাইল" 11 \
  {Scid বানান পরীক্ষা ফাইলটি লোড করুন}
menuText b OptionsTable "টেবিলবেস ডিরেক্টরি" 10 \
  {একটি টেবিলবেস ফাইল নির্বাচন করুন; এর ডিরেক্টরির সমস্ত টেবিলবেস ব্যবহার করা হবে}
menuText b OptionsRecent "সাম্প্রতিক ফাইল" 0 {ফাইল মেনুতে প্রদর্শিত সাম্প্রতিক ফাইলের সংখ্যা পরিবর্তন করুন}
menuText b OptionsBooksDir "বই ডিরেক্টরি" 0 {খোলার বই ডিরেক্টরি সেট করে}
menuText b OptionsTacticsBasesDir "বেস ডিরেক্টরি" 0 {কৌশল (প্রশিক্ষণ) বেস ডিরেক্টরি সেট করে}
menuText b OptionsPhotosDir "ফটো ডিরেক্টরি" 0 {ফটো বেস ডিরেক্টরি সেট করে}
menuText b OptionsThemeDir "থিম(গুলি) ফাইল"  0 {একটি GUI থিম প্যাকেজ ফাইল লোড করুন}
translate b OptionsThemeOmarchy {Omarchy থিম অনুসরণ করুন}
menuText b OptionsSave "সেভ অপশন" 0 "Save all settable options to the file $::optionsFile"
menuText b OptionsAutoSave "প্রস্থান করার সময় স্বয়ংক্রিয় সংরক্ষণ বিকল্প" 0 \
  {Scid থেকে প্রস্থান করার সময় সমস্ত বিকল্প স্বয়ংক্রিয়ভাবে সংরক্ষণ করুন}

# Help menu:
menuText b Help "সাহায্য" 0
menuText b HelpContents "বিষয়বস্তু" 0 {সাহায্য বিষয়বস্তু পৃষ্ঠা দেখান}
menuText b HelpIndex "সূচক" 0 {সাহায্য সূচী পৃষ্ঠা দেখান}
menuText b HelpGuide "দ্রুত গাইড" 0 {দ্রুত গাইড সাহায্য পৃষ্ঠা দেখান}
menuText b HelpHints "ইঙ্গিত" 0 {ইঙ্গিত সাহায্য পৃষ্ঠা দেখান}
menuText b HelpContact "যোগাযোগের তথ্য" 1 {যোগাযোগ তথ্য সাহায্য পৃষ্ঠা দেখান}
menuText b HelpTip "দিনের টিপ" 0 {একটি দরকারী Scid টিপ দেখান}
menuText b HelpStartup "স্টার্টআপ উইন্ডো" 0 {স্টার্টআপ উইন্ডো দেখান}
menuText b HelpAbout "সম্পর্কে" 0 {ScidCommunity সম্পর্কে তথ্য}
menuText b UpdateCheck "আপডেটের জন্য চেক করুন" 0 {scidCommunity-এর একটি নতুন সংস্করণের জন্য পরীক্ষা করুন}
translate b UpdateChecking "আপডেটের জন্য পরীক্ষা করা হচ্ছে..."
translate b UpdateUpToDate "আপনি scidCommunity (%s) এর সর্বশেষ সংস্করণ চালাচ্ছেন।"
translate b UpdateAvailable "scidCommunity-এর একটি নতুন সংস্করণ উপলব্ধ: %s\n\nআপনি বর্তমানে %s চালাচ্ছেন৷"
translate b UpdateDownloadInstall "ডাউনলোড এবং ইনস্টল করুন"
translate b UpdateViewRelease "রিলিজ নোট দেখুন"
translate b UpdateNotNow "এখন না"
translate b UpdateCheckFailed "scidCommunity আপডেটের জন্য চেক করতে পারেনি। আপনার ইন্টারনেট সংযোগ পরীক্ষা করুন এবং আবার চেষ্টা করুন."
translate b UpdateInstallConfirm "scidCommunity %s ডাউনলোড এবং ইনস্টল করা হবে।\n\nডাউনলোড শেষ হলে সিডকমিউনিটি বন্ধ হয়ে যাবে, তারপরে ইনস্টলার চালান।"
translate b UpdateDownloading "ডাউনলোড হচ্ছে scidCommunity %s..."
translate b UpdateDownloaded "ডাউনলোড করা হয়েছে %s"
translate b UpdateDownloadFailed "আপডেট ডাউনলোড করা ব্যর্থ হয়েছে৷ পরে আবার চেষ্টা করুন."

# Toolbar tooltips:
menuText b RotateBoard "বোর্ড ঘোরান" 0 {বোর্ড ঘোরান}

# Game info box popup menu:
menuText b GInfoHideNext "পরবর্তী মুভ লুকান" 0
menuText b GInfoMaterial "উপাদান মান দেখান" 0
menuText b GInfoFEN "FEN দেখান" 5
menuText b GInfoMarks "রঙিন স্কোয়ার এবং তীর দেখান" 5
menuText b GInfoWrap "লম্বা লাইন মোড়ানো" 0
menuText b GInfoFullComment "সম্পূর্ণ মন্তব্য দেখান" 10
menuText b GInfoPhotos "ফটো দেখান" 5
menuText b GInfoTBNothing "টেবিলবেস: কিছুই না" 12
menuText b GInfoTBResult "টেবিলবেস: শুধুমাত্র ফলাফল" 12
menuText b GInfoTBAll "টেবিলবেস: ফলাফল এবং সেরা পদক্ষেপ" 19
menuText b GInfoDelete "(আন)এই গেমটি মুছুন" 4
menuText b GInfoMark "(আন)এই গেমটিকে চিহ্নিত করুন" 4
menuText b GInfoInformant "তথ্যদাতা মান কনফিগার করুন" 0

# General buttons:
translate b QuickFindShortcutHint {Ctrl+K}
translate b QuickFindCatAll {সব}
translate b QuickFindCatCmd {কমান্ড}
translate b QuickFindCatWin {উইন্ডোজ}
translate b QuickFindCatDb {ডাটাবেস}
translate b QuickFindCatChess {গেমস এবং ইকো}
translate b QuickFindCatPlay {প্লে এবং ইঞ্জিন}
translate b QuickFindCatPref {পছন্দসমূহ}
translate b QuickFindCatHelp {সাহায্য}
translate b QuickFindSecCmd {কমান্ড এবং মেনু}
translate b QuickFindSecWin {উইন্ডোজ এবং প্যানেস}
translate b QuickFindSecDb {ডাটাবেস, ফাইল এবং বুকমার্ক}
translate b QuickFindSecChess {গেমস, প্লেয়ার এবং ওপেনিংস (ECO)}
translate b QuickFindSecPlay {ইঞ্জিন, খেলা এবং প্রশিক্ষণ}
translate b QuickFindSecPref {পছন্দসমূহ}
translate b QuickFindSecHelp {সাহায্য}
translate b QuickFindPrefixCmd {> কমান্ড}
translate b QuickFindPrefixWin {জয়: উইন্ডোজ}
translate b QuickFindPrefixDb {db: ডাটাবেস}
translate b QuickFindPrefixEco {eco: খোলা}
translate b QuickFindPrefixPlayer {player: খেলোয়াড়}
translate b QuickFindPrefixGame {খেলা: গেম}
translate b QuickFindPrefixEng {eng: ইঞ্জিন}
translate b QuickFindPrefixPref {pref: পছন্দ}
translate b QuickFindPrefixHelp {? সাহায্য}
translate b QuickFindViewList {তালিকা}
translate b QuickFindViewGrid {গ্রিড}
translate b QuickFindShowMore {আরও দেখান (+%d)}
translate b QuickFindShowLess {কম দেখান}
translate b QuickFindSuggested {প্রস্তাবিত}
translate b QuickFindScopedPrefixes {স্কোপড উপসর্গ}
translate b QuickFindRecentSearches {সাম্প্রতিক অনুসন্ধান}
translate b QuickFindClearHistory {পরিষ্কার}
translate b QuickFindNoHistory {কোন সাম্প্রতিক অনুসন্ধান}
translate b QuickFindNoResults {কোন মিল আইটেম}
translate b QuickFindCountAll {%d ফলাফল}
translate b QuickFindCountTop {শীর্ষ %d এর %d}
translate b QuickFindEmptyHint {কোন মিল পাওয়া যায়নি. অন্য কীওয়ার্ড চেষ্টা করুন বা বিভাগ পরিবর্তন করুন।}
translate b QuickFindFooterHint {↑↓ নেভিগেট করুন · খুলুন · ট্যাব ফিল্টার · Esc বন্ধ করুন}
translate b QuickFindBadgeOpen {খোলা}
translate b QuickFindFocusWindow {ফোকাস বা প্রদর্শন}
translate b QuickFindOpenWindow {খোলা জানালা}
translate b QuickFindActive {সক্রিয়}
translate b QuickFindSearchGamesFmt {বর্তমান ডাটাবেসে গেম খুঁজুন: %s}
translate b QuickFindSearchGamesSub {বর্তমান ডাটাবেস ফিল্টার করুন এবং গেমের তালিকা খুলুন}
translate b QuickFindUciEngine {UCI ইঞ্জিন · বিশ্লেষণ শুরু করুন}
translate b QuickFindReasonPlayMode {প্লে মোড}
translate b QuickFindReasonNotRunning {চলছে না}
translate b QuickFindReasonClipbase {ক্লিপবেস}
translate b QuickFindReasonReadOnly {শুধুমাত্র পঠনযোগ্য}
translate b QuickFindReasonNoGame {কোন খেলা লোড}
translate b QuickFindReasonEmptyDb {খালি ডাটাবেস}
translate b QuickFindReasonUnavailable {অনুপলব্ধ}

translate b LichessOpenExplore {Lichess OpenExplore}
translate b LichessTitle {লিচেস ওপেনিং এক্সপ্লোরার}
translate b LichessApiTokenReq {Lichess API টোকেন (প্রয়োজনীয়):}
translate b LichessDatabase {ডাটাবেস:}
translate b LichessMasters {মাস্টার্স}
translate b LichessGames {লিচেস গেমস}
translate b LichessPlayer {প্লেয়ার}
translate b LichessNumMoves {চালের সংখ্যা:}
translate b LichessTopGames {সেরা গেম:}
translate b LichessRecentGames {সাম্প্রতিক গেম:}
translate b LichessSinceYear {বছর থেকে:}
translate b LichessUntilYear {বছর পর্যন্ত:}
translate b LichessSinceMonth {যেহেতু (YYYY-MM):}
translate b LichessUntilMonth {পর্যন্ত (YYYY-MM):}
translate b LichessTimeControls {সময় নিয়ন্ত্রণ}
translate b LichessRatingGroups {রেটিং গ্রুপ}
translate b LichessPlayerName {প্লেয়ার ব্যবহারকারীর নাম:}
translate b LichessPlayerColor {প্লেয়ারের রঙ:}
translate b LichessWhite {সাদা}
translate b LichessBlack {কালো}
translate b LichessGameModes {গেম মোড}
translate b LichessRated {রেট}
translate b LichessCasual {নৈমিত্তিক}
translate b LichessTokenRequired {একটি Lichess API টোকেন প্রয়োজন৷\n\nমার্চ 2026 থেকে, Lichess-এর ওপেনিং এক্সপ্লোরার অ্যাক্সেস করার জন্য একটি API টোকেন প্রয়োজন৷ অনুগ্রহ করে উপরের "Lichess API টোকেন" ক্ষেত্রে আপনার টোকেন লিখুন৷\n\nআপনি এখানে একটি টোকেন তৈরি করতে পারেন: https://lichess.org/account/oauth/token}
translate b LichessPlayerRequired {প্লেয়ার ডাটাবেসের জন্য একটি Lichess ব্যবহারকারীর নাম লিখুন.}
translate b LichessQuerying {লিচেস ওপেনিং এক্সপ্লোরার অনুসন্ধান করা হচ্ছে...}
translate b LichessFailedQuery {লিচেস ওপেনিং এক্সপ্লোরারকে জিজ্ঞাসা করতে ব্যর্থ হয়েছে:\n%s}
translate b LichessPositionNotFound {%s ডাটাবেসে অবস্থান পাওয়া যায়নি।\n\nAPI ফেরত দিয়েছে:\n%s}
translate b LichessResultsTitle {লিচেস ওপেনিং এক্সপ্লোরার - %s ডেটাবেস}
translate b LichessSummaryInfo {মোট: %s গেম |  সাদা জিতেছে: %s (%s%%) |  ড্র: %s (%s%%) |  কালো জয়: %s (%s%%)}
translate b LichessNoGamesFound {এই অবস্থানের জন্য কোন গেম পাওয়া যায়নি.}
translate b LichessMoves {চালনা:}
translate b LichessColMove {সরান}
translate b LichessColWhite {সাদা}
translate b LichessColDraws {ড্র করে}
translate b LichessColBlack {কালো}
translate b LichessColTotal {মোট}
translate b LichessColWinPct {জয়%}
translate b LichessColAvgRating {গড় রেটিং}
translate b LichessColECO {ইসিও}
translate b LichessColOpening {খোলা হচ্ছে}
translate b LichessTopGamesTitle {সেরা গেম:}
translate b LichessRecentGamesTitle {সাম্প্রতিক গেমস:}
translate b LichessColWinner {বিজয়ী}
translate b LichessColWhiteRating {W. রেটিং}
translate b LichessColBlackRating {বি রেটিং}
translate b LichessColDate {তারিখ}
translate b LichessLoadGameConfirm {ক্লিপবেসে খেলা %s বনাম %s (আইডি: %s) লোড করবেন?}
translate b LichessLoadGameTitle {লোড গেম}
translate b LichessFetchGameFailed {খেলা %s আনতে ব্যর্থ হয়েছে:\n%s}
translate b LichessGameNotFound {গেম %s লিচেসে পাওয়া যায়নি।}
translate b LichessImportFailed {খেলা আমদানি করতে ব্যর্থ হয়েছে:\n%s}
translate b LichessGameLoaded {ক্লিপবেসে খেলা সফলভাবে লোড হয়েছে৷}

# Lichess Puzzles
translate b LichessPuzzlesTitle {লিচেস পাজল}
translate b LichessPuzzlesDailyTitle {দৈনিক ধাঁধা}
translate b LichessPuzzlesQuerying {লিচেস পাজল জিজ্ঞাসা করা হচ্ছে...}
translate b LichessPuzzlesFailed {লিচেস পাজল জিজ্ঞাসা করতে ব্যর্থ হয়েছে:\n%s}
translate b LichessPuzzlesParseError {ধাঁধার ডেটা পার্স করতে ব্যর্থ হয়েছে৷}
translate b LichessPuzzlesLoadError {ধাঁধার অবস্থান লোড করতে ব্যর্থ হয়েছে৷}
translate b LichessPuzzlesSolve {তোমার পালা! সেরা পদক্ষেপ খুঁজুন.}
translate b LichessPuzzlesCorrect {ভাল পদক্ষেপ!}
translate b LichessPuzzlesWrong {এটি পদক্ষেপ নয় -- অন্য কিছু চেষ্টা করুন।}
translate b LichessPuzzlesBestMove {সেরা পদক্ষেপ!  চালিয়ে যান...}
translate b LichessPuzzlesSolved {ধাঁধার সমাধান! অভিনন্দন!}
translate b LichessPuzzlesPlaying {ধাঁধা সমাধান করা হচ্ছে...}
translate b LichessPuzzlesStop {থামো}
translate b LichessPuzzlesNew {নতুন ধাঁধা}
translate b LichessPuzzlesHint {একটি ইঙ্গিত পান}
translate b LichessPuzzlesViewSolution {সমাধান দেখুন}
translate b LichessPuzzlesHintMsg {%s-এ অংশটি দেখুন।}
translate b LichessPuzzlesSolutionMsg {সমাধান:\n%s}
translate b LichessPuzzlesDifficulty {অসুবিধা:}
translate b LichessPuzzlesDiffEasiest {খুবই সহজ}
translate b LichessPuzzlesDiffEasier {সহজ}
translate b LichessPuzzlesDiffNormal {সাধারন}
translate b LichessPuzzlesDiffHarder {কঠিন}
translate b LichessPuzzlesDiffHardest {খুবই কঠিন}
translate b LichessPuzzlesColor {এইভাবে খেলুন:}
translate b LichessPuzzlesNextColor {পরবর্তী ধাঁধার রঙ:}
translate b LichessPuzzlesSideToMove {পাশ সরানো}
translate b LichessPuzzlesSolvedTitle {ধাঁধা সমাধান!}
translate b LichessPuzzlesTheme {থিম:}
translate b LichessPuzzlesMix {স্বাস্থ্যকর মিশ্রণ}
translate b LichessPuzzlesId {ধাঁধা আইডি}
translate b LichessPuzzlesPlays {নাটক করে}
translate b LichessPuzzlesThemes {থিম}
translate b LichessPuzzlesPerf {টাইপ}
translate b LichessPuzzlesClock {ঘড়ি}
translate b LichessPuzzlesRated {রেট}
translate b LichessPuzzlesGame {খেলা}
translate b LichessPuzzlesNoNew {এই সেটিংসের জন্য কোনো নতুন ধাঁধা পাওয়া যায়নি।\n\nথিম, অসুবিধা বা ধাঁধার রঙ পরিবর্তন করার চেষ্টা করুন।}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate b ObuilderTitle {ওপেনিং বিল্ডার}
translate b ObuilderIntro {খোলা খেলা যোগ করে, বোর্ড অবস্থান থেকে, অধ্যয়ন অপরিহার্য লাইন. গেমগুলির একটি ডাটাবেস চালগুলি দেয়: শক্তিশালী খেলোয়াড়রা আপনার পছন্দের, প্রতিপক্ষের যাদের আপনি দেখা করতে পারেন। Lichess ক্লাউডের ইঞ্জিন মূল্যায়ন সেগুলি পরীক্ষা করে এবং প্রতিটি লাইন কোথায় শেষ হয় তা বিচার করে। চালগুলি ইতিমধ্যেই খেলায় থাকে।}
translate b ObuilderRepertoire {সংগ্রহশালা}
translate b ObuilderLevel {কভারেজ}
translate b ObuilderLevelTip {প্রতিপক্ষের কতগুলো জবাব ফাইল কভার করে। এটি আপনার চালগুলি বেছে নেয় না: আপনার প্রতিপক্ষের গড় ইলো এবং শৈলী করে। দ্রুত প্রস্তুতি: একটি খেলার আগে দেখার জন্য কয়েকটি লাইন। ক্লাব: উত্তর প্রায়ই দেখা হয়. টুর্নামেন্ট: অধ্যয়ন এবং খেলার জন্য একটি ফাইল। বিশ্বকোষীয়: বিরল উত্তরও। প্রতিটি পছন্দ উন্নত ক্ষেত্র পূরণ করে।}
translate b ObuilderLevelDesc_quick {শুধুমাত্র প্রধান উত্তর, একটি খেলার আগে দেখার জন্য: %s লাইন পর্যন্ত, %s গভীরে চলে}
translate b ObuilderLevelDesc_club {আপনি প্রায়শই যে উত্তরগুলির সাথে দেখা করবেন: %s লাইন পর্যন্ত, %s গভীরে চলে যায়}
translate b ObuilderLevelDesc_tournament {এছাড়াও কম সাধারণ উত্তর, যাতে কিছু বিরোধীরা আপনাকে অবাক করে দিতে পারে: %s লাইন পর্যন্ত, %s গভীরে চলে}
translate b ObuilderLevelDesc_encyclopedic {প্রায় সমস্ত কিছু যা খেলা হয়, বিরল উত্তরগুলিও: %s লাইন পর্যন্ত, %s গভীরে চলে}
translate b ObuilderLevel_quick {দ্রুত প্রস্তুতি}
translate b ObuilderLevel_club {ক্লাব}
translate b ObuilderLevel_tournament {টুর্নামেন্ট}
translate b ObuilderLevel_encyclopedic {বিশ্বকোষীয়}
translate b ObuilderCustom {কাস্টম}
translate b ObuilderOppElo {আপনার প্রতিপক্ষের গড় এলো}
translate b ObuilderOppEloHelp {আপনি কি শক্তিশালী খেলোয়াড়দের সাথেও দেখা করবেন? কভারেজ বাড়ান, এলো নয়।}
translate b ObuilderOppEloTip {প্রতিপক্ষের গড় রেটিং আপনি আশা করেন: একটি ইভেন্টের জন্য, সেই ইভেন্টের; অন্যথায় আপনার গত বছরের বিরোধীদের যে. এটি উভয় পক্ষের সিদ্ধান্ত নেয়। তাদের জবাব 200 পয়েন্টের মধ্যে বিরোধীদের সাম্প্রতিক খেলার উপর ওজন করা হয়; এগুলি যত কম হবে, পুরো ডাটাবেস তত বেশি গণনা করবে। আপনার চালগুলি হল অন্তত এই রেটিং-এর খেলোয়াড়দের দ্বারা নির্বাচিত (2400 থেকে: অন্তত 2400-এর উপরে, গেমগুলি খুব কম)। ফাইলটি শক্তিশালী বিরোধীদের বিরুদ্ধেও ধারণ করে: তারা এটিকে গড়ের চেয়ে কম প্রায়ই ছেড়ে দেয়। 0 = প্রতিটি প্রতিপক্ষ।}
translate b ObuilderStyle {আপনার চালচলন শৈলী}
translate b ObuilderStyle_main {প্রধান লাইন}
translate b ObuilderStyleDesc_main {চালগুলি শক্তিশালী খেলোয়াড়রা সবচেয়ে বেশি খেলে}
translate b ObuilderStyleTip_main {আপনার প্রতিটি চালে, যেটি গেমগুলিতে প্রায়শই খেলা হয় যেখানে আপনার পক্ষকে কমপক্ষে আপনার প্রতিপক্ষের Elo রেট দেওয়া হয় (উন্নত: আমার চালের জন্য সর্বনিম্ন ইলো)।}
translate b ObuilderStyle_trending {প্রবণতা}
translate b ObuilderStyleDesc_trending {সাম্প্রতিক বছরগুলিতে সবচেয়ে শক্তিশালী খেলোয়াড়রা কী বেছে নেয়}
translate b ObuilderStyleTip_trending {গত বছরগুলির শক্তিশালী খেলোয়াড়দের গেমগুলির মধ্যে সর্বাধিক শেয়ার সহ পদক্ষেপ (উন্নত: সাম্প্রতিক বছর)।}
translate b ObuilderStyle_sidelines {সাইডলাইন}
translate b ObuilderStyleDesc_sidelines {কম খেলা কিন্তু শব্দ চালনা: তারা প্রতিপক্ষকে চমকে দেয়}
translate b ObuilderStyleTip_sidelines {2-15 % গেমের সাথে একটি পদক্ষেপ যা অন্ততপক্ষে মূল পদক্ষেপের মতো ভাল: ক্লাউড মূল্যায়ন দ্বারা (সেরা 0.3 এর মধ্যে) যখন একটি থাকে, অন্যথায় একটি সবুজ বা! /!? বুক মুভ, অন্যথায় গেমের সংখ্যা এবং পারফরম্যান্সের জন্য একটি স্কোর সংশোধন করা হয়েছে।}
translate b ObuilderStyle_sharp {তীক্ষ্ণ}
translate b ObuilderStyleDesc_sharp {জটিল অবস্থান এবং সিদ্ধান্তমূলক ফলাফল}
translate b ObuilderStyleTip_sharp {অল্প ড্র এবং কমপক্ষে 45% স্কোর; বিপরীত উইং উপর castled রাজারা তার পক্ষে গণনা.}
translate b ObuilderStyle_gambits {গ্যাম্বিটস}
translate b ObuilderStyleDesc_gambits {উদ্যোগ এবং উন্নয়নের জন্য দেওয়া উপাদান}
translate b ObuilderStyleTip_gambits {সবথেকে বেশি খেলার ধারাবাহিকতা ধরে আপনার দলটি কয়েক হাফ-চালের মধ্যে অন্তত একটি প্যান ডাউন হয়; এটি এখনও কমপক্ষে 42% স্কোর করতে হবে এবং ক্লাউড মূল্যায়নের সাথে -0.7 এর চেয়ে খারাপ হবে না।}
translate b ObuilderStyle_solid {কঠিন}
translate b ObuilderStyleDesc_solid {শান্ত অবস্থান, বিনিময় এবং সামান্য ঝুঁকি}
translate b ObuilderStyleTip_solid {অনেকগুলি ড্র, কমপক্ষে 48% এর স্কোর এবং কয়েকটি অর্ধ-চালের মধ্যে টুকরা বিনিময় হয়।}
translate b ObuilderStyleFallback {%s পজিশনে শৈলীটি কোনো নড়াচড়া খুঁজে পায়নি: সেখানে প্রধান লাইন ব্যবহার করা হয়েছে।}
translate b ObuilderSources {সূত্র}
translate b ObuilderDatabase {রেফারেন্স ডাটাবেস}
translate b ObuilderDatabaseTip {পরিসংখ্যান থেকে আসা গেম. একটি খোলা ট্রি উইন্ডোর ডাটাবেস প্রথমে বেছে নেওয়া হয়।}
translate b ObuilderDatabaseHelp {অপরিহার্য: প্রতিটি পদক্ষেপ এবং শতাংশ তার গেম থেকে আসে। যত বড় এবং সাম্প্রতিক, তত ভাল।}
translate b ObuilderBook {বই}
translate b ObuilderBookTip {একটি ওপেনবুক রিচ (.obr) বই এই পদক্ষেপের বিচার করে: লাল এবং ? /?! বেশী নির্বাচিত হয় না, সবুজ এবং! /!? বেশী সাইডলাইন জন্য শব্দ হিসাবে গণনা. যেকোন বই, পলিগ্লট (.bin)ও, একটি লাইনের আপনার শেষ মুভ দেয় যেখানে ডাটাবেসের কোন গেম নেই।}
translate b ObuilderNoBook {বই নেই}
translate b ObuilderOtherBook {অন্যান্য...}
translate b ObuilderNoBookHint {গেমস এবং ক্লাউড মূল্যায়ন একাই সিদ্ধান্ত নেয়। সর্বোত্তম হল একটি ChessBase .ctg বই, যা ভাল এবং খারাপ পদক্ষেপগুলি চিহ্নিত করে (সরঞ্জাম: CTG কে OBR তে রূপান্তর করুন); একটি ছাড়া, Elo2400.bin প্রোগ্রামের সাথে আসে।}
translate b ObuilderObrHint {এটি যে পদক্ষেপগুলিকে খারাপ হিসাবে চিহ্নিত করে তা কখনই বেছে নেওয়া হয় না, যেগুলি এটি শব্দের পার্শ্বরেখা হিসাবে ভাল গণনা হিসাবে চিহ্নিত করে৷}
translate b ObuilderBinHint {একটি লাইন শেষ করে যেখানে ডাটাবেসের কোনো গেম নেই: Elo2400.bin যা 2400-এর বেশি খেলোয়াড় বেছে নিয়েছে। সেরা হল একটি ChessBase .ctg বই, যা ভাল এবং খারাপ পদক্ষেপগুলিও চিহ্নিত করে: টুলস: CTG-কে OBR-তে রূপান্তর করুন।}
translate b ObuilderBookMove {বই}
translate b ObuilderCloudEval {Lichess ক্লাউড মূল্যায়ন}
translate b ObuilderCloudEvalHelp {সাইডলাইন, গ্যাম্বিট এবং প্রতিটি লাইনের শেষে একটি ইঞ্জিনের মতামত। পজিশন (FEN) lichess.org এ পাঠানো হয়।}
translate b ObuilderCloudEvalTip {বিনামূল্যে এবং একটি অ্যাকাউন্ট ছাড়া. Sidelines এবং Gambits এর গুণমানের জন্য ব্যবহৃত হয়, প্রতিটি লাইনের শেষে একটি মূল্যায়ন চিহ্ন এবং আপনার শেষ পদক্ষেপ যেখানে ডাটাবেসের কোনো গেম নেই। গভীর অবস্থান প্রায়ই অনুপস্থিত; একটি নেটওয়ার্ক ছাড়া ফাইল যাইহোক নির্মিত হয়.}
translate b ObuilderEvalDown {Lichess উত্তর দেয়নি: ফাইলটি ক্লাউড মূল্যায়ন ছাড়াই তৈরি করা হয়েছিল।}
translate b ObuilderEvalMove {মেঘ মূল্যায়ন}
translate b ObuilderReplyStats {প্রতিটি উত্তর কত ঘন ঘন বাজানো হয় তা লিখুন}
translate b ObuilderReplyStatsHelp {শুধুমাত্র যেখানে প্রতিপক্ষের একাধিক উত্তর আছে, উদাহরণস্বরূপ: 3.Bc4 {Nf6 52%, Bc5 43% (52919 গেম)}}
translate b ObuilderReplyStatsTip {উত্তরের আগে একটি মন্তব্য আপনাকে এক নজরে বলে দেয় যে প্রতিটি কত ঘন ঘন বাজানো হয়। ট্রি উইন্ডোর মতো বিল্ডের দিনে পুরো ডাটাবেসের সংখ্যাগুলি হল; ক্রমটি হল লাইনগুলির, প্রথমে আপনার প্রতিপক্ষের কাছ থেকে সম্ভবত উত্তরগুলি (তাদের ইলো দেখুন): অতীতে যে উত্তরটি বেশি বাজানো হয়েছে তাকে "সম্প্রতি এগিয়ে" বলে। ক্লিনার নোটেশনের জন্য এটি বন্ধ করুন, উদাহরণস্বরূপ যদি ফাইলটি একটি মাস্কে চলে যায়।}
translate b ObuilderAdvanced {উন্নত}
translate b ObuilderOpt_pCutoff {সম্ভাবনা থ্রেশহোল্ড}
translate b ObuilderOptHelp_pCutoff {একটি প্রতিপক্ষের উত্তর শুধুমাত্র তখনই অন্তর্ভুক্ত করা হয় যদি শুরুর অবস্থান থেকে গেমের অন্তত এই অংশটি এটিতে পৌঁছায়। নিম্ন = বড় ফাইল।}
translate b ObuilderOptTip_pCutoff {শেয়ারটি শুধুমাত্র প্রতিপক্ষের পছন্দকে গণনা করে: আপনার নিজের চালগুলি এটিকে হ্রাস করে না। দ্রুত প্রস্তুতির মান কয়েকটি ছোট লাইন দেয়, টুর্নামেন্ট একটি টুর্নামেন্ট খেলোয়াড়ের ফাইল।}
translate b ObuilderOpt_minGames {ন্যূনতম গেম}
translate b ObuilderOptHelp_minGames {কম গেমে খেলা একটি উত্তর প্রবেশ করে না: সুযোগ থেকে একটি অভ্যাস বলার জন্য খুব কম।}
translate b ObuilderOptTip_minGames {পুরো রেফারেন্স ডাটাবেসে গণনা করা হয়েছে। সবচেয়ে বেশি খেলা উত্তর হল ব্যতিক্রম: লাইনটি আপনার পদক্ষেপের জন্য ন্যূনতম গেমগুলিতে এটির সাথে চলে যায়।}
translate b ObuilderOpt_minGamesMine {আপনার পদক্ষেপের জন্য ন্যূনতম গেম}
translate b ObuilderOptHelp_minGamesMine {আপনার চালগুলির মধ্যে একটি কেবল তখনই প্রার্থী হয় যদি শক্তিশালী খেলোয়াড়রা এটি অন্তত অনেকবার খেলে থাকে। কম গেমের সাথে একটি লাইন থেমে যায়।}
translate b ObuilderOptTip_minGamesMine {শক্তিশালী খেলোয়াড়দের গেমগুলির মধ্যে যদি কোনও পদক্ষেপ না পৌঁছায় তবে ডাটাবেসের সমস্ত গেম ব্যবহার করা হয়।}
translate b ObuilderOpt_maxPly {সর্বোচ্চ গভীরতা}
translate b ObuilderOptHelp_maxPly {প্রারম্ভিক অবস্থানের বাইরে অর্ধ-চালনা।}
translate b ObuilderOptTip_maxPly {একটি লাইন যা আপনার মোড়ের উপর থেমে যায় তা শেষ পর্যন্ত আপনার পদক্ষেপ পায়।}
translate b ObuilderOpt_maxLines {সর্বোচ্চ লাইন}
translate b ObuilderOptHelp_maxLines {লাইনের সংখ্যার উপর একটি ক্যাপ: সর্বাধিক সম্ভাব্যগুলি রাখা হয়।}
translate b ObuilderOptTip_maxLines {রেখাগুলি প্রথমে সবচেয়ে সম্ভাব্য অবস্থান থেকে বড় হয়, তাই ক্যাপটি যেখানেই হোক না কেন বিরলতমগুলিকে কেটে দেয়।}
translate b ObuilderOpt_maxReplies {অবস্থান প্রতি উত্তর}
translate b ObuilderOptHelp_maxReplies {প্রতিটি অবস্থানের জন্য সর্বাধিক কতজন প্রতিপক্ষ উত্তর দেয়।}
translate b ObuilderOptTip_maxReplies {সবচেয়ে বেশি খেলা উত্তর প্রথমে আসে।}
translate b ObuilderOpt_myAlternatives {আপনার বিকল্প}
translate b ObuilderOptHelp_myAlternatives {আপনার পক্ষের জন্য দ্বিতীয় পছন্দ, আপনার প্রধান পদক্ষেপের পাশে।}
translate b ObuilderOptTip_myAlternatives {0 = শুধুমাত্র একটি পদক্ষেপ। একটি বিকল্প তার সম্ভাব্যতা নীচের ওজন দ্বারা গুন দিয়ে শুরু হয়, তাই এর লাইন ছোট হয়।}
translate b ObuilderOpt_altFactor {বিকল্প ওজন}
translate b ObuilderOptHelp_altFactor {0 এবং 1 এর মধ্যে: আপনার দ্বিতীয় পছন্দের লাইন যত কম হবে, তত ছোট হবে।}
translate b ObuilderOptTip_altFactor {বিকল্পের সম্ভাব্যতা হল অবস্থানের সম্ভাব্যতা বার এই ওজন।}
translate b ObuilderOpt_theoryElo {আমার পদক্ষেপের জন্য সর্বনিম্ন Elo}
translate b ObuilderOptHelp_theoryElo {আপনার চালগুলি অন্তত এই রেট করা খেলোয়াড়দের গেম থেকে বাছাই করা হয়। 0 = আপনার প্রতিপক্ষের ইলো।}
translate b ObuilderOptTip_theoryElo {0 এর সাথে এটি আপনার প্রতিপক্ষের গড় Elo অনুসরণ করে, 2400 পর্যন্ত। আপনি যাদের সাথে দেখা করেন তাদের থেকে শক্তিশালী খেলোয়াড়দের কাছ থেকে শিখতে একটি সংখ্যা লিখুন।}
translate b ObuilderOpt_trendYears {সাম্প্রতিক বছর}
translate b ObuilderOptHelp_trendYears {প্রতিপক্ষের উত্তর এবং প্রবণতা শৈলীর জন্য কত সাম্প্রতিক বছর বর্তমান হিসাবে গণনা করা হয়।}
translate b ObuilderOptTip_trendYears {চলতি বছর থেকে ফিরে গণনা করা হয়েছে। ফ্যাশন পরিবর্তন: বিশ বছর আগের একটি সাধারণ উত্তর আজ হয়তো কমই মিলবে।}
translate b ObuilderOpt_modelGames {মডেল গেম}
translate b ObuilderOptHelp_modelGames {আপনার পক্ষ থেকে জিতে নেওয়া একটি খেলা দিয়ে প্রতিটি লাইন শেষ হয় (যেখানে কোনো জয়ের মূল্য বেশি নয়)।}
translate b ObuilderOptTip_modelGames {শক্তিশালী খেলোয়াড়দের পছন্দ করা হয়, সর্বোপরি আপনার পক্ষে এবং এমন প্রতিপক্ষের বিরুদ্ধে যা খুব বেশি দুর্বল নয়, এবং সাম্প্রতিক বছরগুলি। একটি হারানো খেলা দেখানো হয় না.}
translate b ObuilderOpt_extendMain {লাইনগুলি চালিয়ে যান}
translate b ObuilderOptHelp_extendMain {থ্রেশহোল্ডের নীচে একটি লাইন থামার পরিবর্তে সর্বাধিক বাজানো উত্তর দিয়ে চলে।}
translate b ObuilderOpt_extendFloor {কতদূর লাইন চলতে থাকে}
translate b ObuilderOptHelp_extendFloor {একটি লাইন থ্রেশহোল্ডের নীচে চলে যায় যখন এটির সম্ভাব্যতা থ্রেশহোল্ডের অন্তত এই ভাগ।}
translate b ObuilderOptTip_extendFloor {বিরল রেখাগুলি এটির কাছাকাছি শুরু হয় এবং প্রধানগুলির চেয়ে তাড়াতাড়ি শেষ হয়৷ উচ্চতর = ছোট লাইন; 0 = সর্বোচ্চ গভীরতা পর্যন্ত।}
translate b ObuilderOptTip_extendMain {থ্রেশহোল্ড তারপর সিদ্ধান্ত নেয় ফাইলের শাখা কোথায়; লাইনগুলি কিছুক্ষণের জন্য চলতে থাকে, তাদের সম্ভাবনা তত বেশি।}
translate b ObuilderCriticals {বিরল কিন্তু বিপজ্জনক উত্তর যোগ করুন}
translate b ObuilderCriticalsHelp {ফাঁদ, সরানো আপনার স্বাভাবিক উত্তর পরিচালনা করে না, শাস্তি দিতে ভুল: একটি ছোট লাইন, চিহ্নিত "কঠিন" বা "ভুল"}
translate b ObuilderCriticalsTip {একটি ফাঁদ (যারা এটি খেলে তাদের রেটিংয়ের উপরে), একটি উত্তর যেখানে আপনার স্বাভাবিক উত্তর ব্যর্থ হয়, শুধুমাত্র একটি ভাল উত্তর সহ একটি উত্তর, বা শাস্তি দেওয়ার মতো একটি ভুল (একটি দ্রুত, স্পষ্ট জয় নয়, বা একটি তীক্ষ্ণ অবস্থান)। শেষ দুটি ক্লাউড মূল্যায়ন প্রয়োজন.}
translate b ObuilderCritTrap {কৌতুকপূর্ণ: এর খেলোয়াড়রা তাদের রেটিংয়ের উপরে এলো %s স্কোর করে}
translate b ObuilderCritNatural {জটিল: প্রাকৃতিক %s স্কোর %s%%, %s %s%%}
translate b ObuilderCritOnly {কৌশলী: শুধুমাত্র %s ধরে}
translate b ObuilderCritError {ভুল: শাস্তি দাও (%s)}
translate b ObuilderRareLevel {আপনার স্তরে বিরল: %s%% সাম্প্রতিক গেমগুলির %s-%s, %s%% সব গেমের}
translate b ObuilderRareNow {এখন বিরল: সাম্প্রতিক গেমগুলির %s%%, সমস্ত গেমের %s%%}
translate b ObuilderStyled {শৈলী: %s}
translate b ObuilderRefMain {প্রধান লাইন: %s%%, %s গেম}
translate b ObuilderRefBest {ইঞ্জিনের সেরা: %s, %s গভীরতায় পরবর্তী পদক্ষেপের আগে %s}
translate b ObuilderRefOtb {বোর্ডে সেরা: স্কোর %s%% খেলোয়াড়দের রেটিং পূর্বাভাসের চেয়ে বেশি, অন্যান্য চালের তুলনায় (%s গেমস)}
translate b ObuilderBuild {নির্মাণ করুন}
translate b ObuilderSearching {ডাটাবেস অনুসন্ধান করা হচ্ছে...}
translate b ObuilderProgress {অবস্থান: %s, লাইন: %s}
translate b ObuilderCancelled {বাতিল: গেমটিতে কিছুই যোগ করা হয়নি}
translate b ObuilderMoved {নির্মাণের সময় বোর্ড পরিবর্তিত হয়েছে: গেমটিতে কিছুই যোগ করা হয়নি}
translate b ObuilderSummary {এখন খেলায়: %s লাইন, %s নড়াচড়া, %s অর্ধ-চালিত গভীর}
translate b ObuilderFromStart {শুরুর অবস্থান থেকে}
translate b ObuilderGames {%s গেম}
translate b ObuilderAhead {সম্প্রতি %s এর আগে}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate b WoodpeckerTitle {কাঠঠোকরা পদ্ধতি}
translate b WoodpeckerColName {সেট}
translate b WoodpeckerColExercises {ব্যায়াম}
translate b WoodpeckerColCycle {চক্র}
translate b WoodpeckerColProgress {এই চক্র}
translate b WoodpeckerColLast {শেষ সেশন}
translate b WoodpeckerColDays {দিন}
translate b WoodpeckerColTime {সমাধানের সময়}
translate b WoodpeckerColResults {সমাধান/ব্যর্থ}
translate b WoodpeckerColPct {স্কোর}
translate b WoodpeckerColDate {তারিখ}
translate b WoodpeckerColDuration {সময়কাল}
translate b WoodpeckerColPoints {পয়েন্ট}
translate b WoodpeckerNew {নতুন সেট...}
translate b WoodpeckerOpenDatabase {ধাঁধা ডাটাবেস খুলুন}
translate b WoodpeckerTrain {ট্রেন}
translate b WoodpeckerEvaluate {মূল্যায়ন...}
translate b WoodpeckerStats {পরিসংখ্যান}
translate b WoodpeckerDelete {মুছে দিন}
translate b WoodpeckerContinue {চালিয়ে যান (প্রবেশ করুন)}
translate b WoodpeckerSessionOptions {অধিবেশন}
translate b WoodpeckerAutoPause {প্রতিটি ব্যায়ামের পরে বিরতি দিন}
translate b WoodpeckerNoIdlePause {নিষ্ক্রিয় অবস্থায় বিরতি দেবেন না (ঘড়ি চলতে থাকে)}
translate b WoodpeckerPausedAfter {ব্যায়াম পরে বিরতি. সমাধানের মাধ্যমে ধাপে ধাপে, তারপর Continue (Enter) টিপুন।}
translate b WoodpeckerPause {বিরতি}
translate b WoodpeckerResume {পুনরায় শুরু করুন}
translate b WoodpeckerEnd {সেশন শেষ করুন}
translate b WoodpeckerNoSets {এখনও কোন সেট নেই: Scid এর সাথে অন্তর্ভুক্ত ধাঁধাগুলি দিয়ে শুরু করতে, Lichess থেকে আরও ডাউনলোড করতে, অথবা একটি PGN বই ব্যবহার করতে নতুন সেট টিপুন।}
translate b WoodpeckerUnrated {%d এর মধ্যে %d ব্যায়াম নেই! /!! চিহ্ন: সেই বোনাসগুলি অর্জন করতে সেটটি মূল্যায়ন করুন (আগের সেশনগুলিও পুনরুদ্ধার করা হয়)।}
translate b WoodpeckerCycleOver {চক্র %d সম্পূর্ণ। %s পর্যন্ত বিশ্রাম নিন, তারপর পরবর্তী চক্র শুরু হবে, অর্ধেক দিন দিয়ে।}
translate b WoodpeckerCycleLine {চক্র %d: %d/%d সম্পন্ন, %d দিনের পরিকল্পনা, সময়সীমা %s।}
translate b WoodpeckerQuotaLine {আজ: %d এর %d ব্যায়াম}
translate b WoodpeckerQuotaRaised {তুমি একটু পিছিয়ে: আজকের টার্গেট %d পরিবর্তে %d.}
translate b WoodpeckerDeadlineMoved {বিরতির পর সময়সীমা %d দিন, %s এ সরানো হয়েছে; দৈনিক লক্ষ্য হল %d।}
translate b WoodpeckerOverStretch {চক্রটি তার পরিকল্পিত দৈর্ঘ্যের দ্বিগুণে পৌঁছেছে: সময়সীমা %s এ থাকে এবং দৈনিক লক্ষ্য %d।}
translate b WoodpeckerDeleteAsk {সেটটি "%s" এর ডাটাবেস এবং পরিসংখ্যান সহ মুছে ফেলবেন?}
translate b WoodpeckerNewTitle {নতুন কাঠঠোকরা সেট}
translate b WoodpeckerName {নাম}
translate b WoodpeckerFromLichess {Lichess থেকে ধাঁধা}
translate b WoodpeckerFromPuzzles {Scid সহ ধাঁধা অন্তর্ভুক্ত (গ্রেড করা Lichess ধাঁধা)}
translate b WoodpeckerAdvanced {উন্নত}
translate b WoodpeckerUseLichess {অন্তর্ভুক্ত সেটের পরিবর্তে Lichess থেকে পাজল পান}
translate b WoodpeckerPicking {ধাঁধা নির্বাচন করা হচ্ছে...}
translate b WoodpeckerShortAsk {শুধুমাত্র %d ধাঁধার জন্য চাওয়া %d ধাঁধাগুলি আপনার স্তরে Scid এর সাথে অন্তর্ভুক্ত রয়েছে।

Lichess থেকে অন্য %d ডাউনলোড করবেন?

না: সেটটি পাওয়া ধাঁধা দিয়ে তৈরি করা হয়েছে।}
translate b WoodpeckerNoPuzzles {এই স্তর, থিম এবং পাশের জন্য কোন ধাঁধা বাকি নেই।}
translate b WoodpeckerCount {ব্যায়াম}
translate b WoodpeckerDifficulty {অসুবিধা}
translate b WoodpeckerTheme {থিম}
translate b WoodpeckerThemeMix {মিশ্র (প্রস্তাবিত)}
translate b WoodpeckerColor {পাশ}
translate b WoodpeckerColor_both {উভয়}
translate b WoodpeckerColor_white {সাদা}
translate b WoodpeckerColor_black {কালো}
translate b WoodpeckerToken {Lichess টোকেন}
translate b WoodpeckerFromFile {PGN বা Scid ডাটাবেস (যেমন একটি বই)}
translate b WoodpeckerFileHelp {প্রতিটি খেলা যা একটি সেট-আপ অবস্থান থেকে শুরু হয় একটি অনুশীলনে পরিণত হয়: এর প্রধান লাইন হল সমাধান, বৈচিত্রগুলি উপেক্ষা করা হয়। লেখকের! এবং!! রাখা হয়}
translate b WoodpeckerDays1 {প্রথম চক্র (দিন)}
translate b WoodpeckerRestDays {চক্রের মধ্যে বিশ্রাম (দিন)}
translate b WoodpeckerDaysHelp {প্রতিটি পরবর্তী চক্র আগের দিনের অর্ধেক দিন পায়: লক্ষ্য হল প্রতিটি চক্রের সমাধানের সময় অর্ধেক করা।}
translate b WoodpeckerLoad {প্রায় %d দিনে %d দিনের জন্য ব্যায়াম করে।}
translate b WoodpeckerLoadOneDay {একদিনে সমস্ত %d ব্যায়াম।}
translate b WoodpeckerLoadLeft {সম্পর্কে %d জন্য একটি দিন ব্যায়াম %d দিন বাকি}
translate b WoodpeckerCircle {অভ্যন্তরীণ বৃত্ত...}
translate b WoodpeckerCircleTitle {অভ্যন্তরীণ বৃত্ত}
translate b WoodpeckerCircleIntro {পুরো সেটের জন্য যথেষ্ট সময় নেই? শুধুমাত্র তার প্রথম ব্যায়াম রাখুন: সেগুলি আপনার চক্র হয়ে ওঠে, স্বাভাবিক বিশ্রামের দিন এবং পরিসংখ্যান সহ যতবার খুশি পুনরাবৃত্তি করুন। কিছুই মুছে ফেলা হয় না: অন্যান্য অনুশীলনগুলি অপেক্ষা করে যতক্ষণ না আপনি তাদের সাথে কী করবেন তা সিদ্ধান্ত নিন।}
translate b WoodpeckerCircleSize {বৃত্তে ব্যায়াম}
translate b WoodpeckerCircleOf {%d}
translate b WoodpeckerCircleDaysLeft {চক্রে দিন বাকি %d}
translate b WoodpeckerCircleDaysNext {চক্রের জন্য দিন %d}
translate b WoodpeckerCircleRest {অন্যান্য %d ব্যায়াম:}
translate b WoodpeckerCircleKeep {তাদের এই সেটে লক করে রাখুন}
translate b WoodpeckerCircleMove {এখন একটি নতুন সেট তাদের সরান}
translate b WoodpeckerCircleGive {অন্তর্ভুক্ত ধাঁধা তাদের ফিরিয়ে দিন}
translate b WoodpeckerCircleKeepHelp {প্রস্তাবিত সেটে ওদের সঙ্গেই থাকে তারা! এবং!! এবং চক্রের বাইরে থাকে। অভ্যন্তরীণ বৃত্ত দিয়ে পরে তাদের খুলুন...: তারা তারপর বৃত্তের পরে আসে।}
translate b WoodpeckerCircleMoveHelp {তারা তাদের নিজস্ব একটি সেট হয়ে ওঠে, তার নিজস্ব সময়সূচীতে প্রশিক্ষিত হয়; এই সেট শুধুমাত্র বৃত্ত রাখে.}
translate b WoodpeckerCircleGiveHelp {তারা ভাল জন্য এই সেট ছেড়ে, এবং একটি নতুন সেট তাদের আবার আঁকা যাবে. তাদের উপর আপনার পরিসংখ্যান থাকবে.}
translate b WoodpeckerCircleOpenNow {এই চক্রটি বৃত্তটি শেষ করে, তারপরে %d খোলা অনুশীলনের সাথে চলে। প্রতিটি পরবর্তী চক্র সেই ক্রম ধরে রাখে: প্রথমে বৃত্ত, তারপর অন্যগুলো।}
translate b WoodpeckerCircleOpenNext {চক্র %d থেকে প্রতিটি চক্রের সমস্ত %d অনুশীলন রয়েছে: প্রথমে বৃত্ত, তারপর খোলা।}
translate b WoodpeckerCircleNewName {নতুন সেটের নাম}
translate b WoodpeckerCircleStart {বৃত্ত শুরু করুন}
translate b WoodpeckerCircleState {এই সেটটি একটি অভ্যন্তরীণ বৃত্তকে প্রশিক্ষণ দেয়: প্রথম %d অনুশীলন। অন্যান্য %d লক করা আছে। তাদের কি হওয়া উচিত?}
translate b WoodpeckerCircleOpenHere {বৃত্তের পরে, এই সেটে তাদের খুলুন}
translate b WoodpeckerCircleOpenMove {তাদের একটি নতুন সেটে নিয়ে যান}
translate b WoodpeckerCircleOpenGive {অন্তর্ভুক্ত ধাঁধা তাদের ফিরিয়ে দিন}
translate b WoodpeckerCircleOpen {খোলা}
translate b WoodpeckerCircleGiveAsk {অন্তর্ভুক্ত ধাঁধাগুলিতে %d অনুশীলনগুলি ফিরিয়ে দেবেন? তারা এই সেটটি ভালোর জন্য ছেড়ে দেয় (আপনার পরিসংখ্যান থাকে), এবং একটি নতুন সেট তাদের আবার আঁকতে পারে।}
translate b WoodpeckerCirclePart {%s, পার্ট 2}
translate b WoodpeckerCircleNote {অভ্যন্তরীণ বৃত্ত: আপনি প্রথম %d ব্যায়াম প্রশিক্ষণ দেন; %d আরও লক করা আছে (অভ্যন্তরীণ বৃত্ত... খোলার জন্য)।}
translate b WoodpeckerCircleNone {এই চক্রের একটি অভ্যন্তরীণ বৃত্তের জন্য খুব কম ব্যায়াম আছে।}
translate b WoodpeckerCircleMoved {%d ব্যায়াম নতুন সেট "%s" এ সরানো হয়েছে।}
translate b WoodpeckerDanger {বিপদ অঞ্চল}
translate b WoodpeckerReset {পরিসংখ্যান রিসেট করুন...}
translate b WoodpeckerResetTitle {পরিসংখ্যান রিসেট করুন}
translate b WoodpeckerResetAsk {চক্র 1 থেকে আবার "%s" শুরু করুন, যেন এটি নতুন?

আপনার পরিসংখ্যান এখন পর্যন্ত (%d অনুশীলন করা হয়েছে) সেটের ফোল্ডারে সংরক্ষণাগারভুক্ত করা হয়েছে, মুছে ফেলা হয়নি: "পরিসংখ্যান পুনরুদ্ধার করুন" তাদের ফিরিয়ে আনে। ব্যায়াম এবং তাদের! এবং!! তারা যেমন আছে তেমনি থাকুন। একটি অভ্যন্তরীণ বৃত্ত সরানো হয়, তাই চক্র আবার পুরো সেট।}
translate b WoodpeckerResetDo {রিসেট করুন}
translate b WoodpeckerRestore {%s এর পরিসংখ্যান পুনরুদ্ধার করুন...}
translate b WoodpeckerRestoreAsk {%s-এর পরিসংখ্যান একপাশে ফিরিয়ে আনবেন?}
translate b WoodpeckerRestoreSwap {বর্তমান (%d ব্যায়াম খেলা) তাদের জায়গায় একপাশে রাখা হয়, যাতে আপনি ফিরে যেতে পারেন।}
translate b WoodpeckerCreate {তৈরি করুন}
translate b WoodpeckerBadNumber {একটি বৈধ সংখ্যা নয়: %s}
translate b WoodpeckerNoDifficulty {অন্তত একটি অসুবিধা এবং ব্যায়াম একটি সংখ্যা চয়ন করুন.}
translate b WoodpeckerDownloading {Lichess থেকে পাজল ডাউনলোড করা হচ্ছে...}
translate b WoodpeckerBuilding {সেটের ডাটাবেস তৈরি করা হচ্ছে...}
translate b WoodpeckerCreateFailed {সেট তৈরি করা যায়নি:
%s}
translate b WoodpeckerCreated {তৈরি করা সেট: %d ব্যায়াম।}
translate b WoodpeckerFewer {লিচেস দিয়েছে %d এর %d ধাঁধা জিজ্ঞাসা.}
translate b WoodpeckerNoFile {পড়া যাবে না %s}
translate b WoodpeckerSkipped {%d গেমগুলি বাদ দেওয়া হয়েছে (কোন সেট-আপ পজিশন, বা কোন মুভ)।}
translate b WoodpeckerMarksIncluded {চাবি নড়াচড়া! এবং!! ইতিমধ্যেই চিহ্নিত, তাই আপনি শুরু করতে পারেন। আপনি এখনও তার মেনু থেকে আপনার নিজের ইঞ্জিন দিয়ে সেট মূল্যায়ন করতে পারেন.}
translate b WoodpeckerEvalRecommended {এখন রিভিউ দিয়ে মূল্যায়ন করবেন? দৃঢ়ভাবে প্রস্তাবিত: এটি কী চালগুলি চিহ্নিত করে! এবং!!, যা বোনাস পয়েন্ট অর্জন করে। এটি প্রতি ব্যায়ামে প্রায় এক সেকেন্ড সময় নেয় এবং পরেও করা যেতে পারে।}
translate b WoodpeckerLevel_easiest {সবচেয়ে সহজ}
translate b WoodpeckerLevel_easier {সহজ}
translate b WoodpeckerLevel_normal {স্বাভাবিক}
translate b WoodpeckerLevel_harder {কঠিন}
translate b WoodpeckerLevel_hardest {কঠিনতম}
translate b WoodpeckerEvalBusy {ইতিমধ্যে একটি মূল্যায়ন চলছে।}
translate b WoodpeckerSomeAnnotated {টীকা ইতিমধ্যে উপস্থিত আছে %d এর %d ব্যায়াম রিভিউ দিয়ে অন্যগুলো সম্পূর্ণ করবেন, নাকি রিভিউ দিয়ে সবকিছু ওভাররাইট করবেন?}
translate b WoodpeckerComplete {পর্যালোচনা সঙ্গে সম্পূর্ণ}
translate b WoodpeckerOverwrite {পর্যালোচনার সাথে ওভাররাইট করুন}
translate b WoodpeckerAllAnnotated {সমস্ত %d ব্যায়াম ইতিমধ্যেই টীকা করা হয়েছে, তাই পর্যালোচনা ঐচ্ছিক। রিভিউ এর সাথে লেখকের চিহ্ন ওভাররাইট করবেন?}
translate b WoodpeckerKeep {টীকা রাখুন}
translate b WoodpeckerEvaluating {সেট মূল্যায়ন করা হচ্ছে...}
translate b WoodpeckerEvalPhase_deep {পর্যালোচনা: সমাধান অনুসন্ধান}
translate b WoodpeckerEvalPhase_shallow {পর্যালোচনা: কোন পদক্ষেপগুলি সুস্পষ্ট}
translate b WoodpeckerEvalPhase_write {চিহ্ন লেখা}
translate b WoodpeckerEvalDone {মূল্যায়ন সম্পন্ন: %d ব্যায়াম; %d পদক্ষেপ চিহ্নিত! এবং %d চিহ্নিত!!, %d এর মধ্যে খুঁজে বের করতে চলে।}
translate b WoodpeckerNoEngine {কোন UCI ইঞ্জিন কনফিগার করা নেই (সরঞ্জাম > ইঞ্জিন)।}
translate b WoodpeckerEvalAsk {এই ইঞ্জিনের সাথে %d অনুশীলনের মূল্যায়ন করুন:}
translate b WoodpeckerOtherMode {আরেকটি প্রশিক্ষণ বা খেলা বোর্ড ব্যবহার করা হয়.}
translate b WoodpeckerDatabaseBusy {অন্য গেম বা প্রশিক্ষণ বোর্ড ব্যবহার করার সময় সেটের ডাটাবেস পড়া যাবে না। এটি শেষ করুন, তারপর আবার চেষ্টা করুন।}
translate b WoodpeckerDatabaseUnsaved {সেটের ডাটাবেসে অসংরক্ষিত পরিবর্তন আছে। চালিয়ে যাওয়ার আগে সেগুলি সংরক্ষণ বা বাতিল করুন।}
translate b WoodpeckerNoSlot {সেশনের জন্য কোনো বিনামূল্যের ডাটাবেস স্লট নেই: একটি ডাটাবেস বন্ধ করে আবার চেষ্টা করুন।
(%s)}
translate b WoodpeckerRestAsk {বাকি দিনগুলি %s-এ শেষ হয়৷ যাইহোক সাইকেল %d শুরু করবেন?}
translate b WoodpeckerUnratedShort {%d অনুশীলনের মূল্যায়ন করা হয় না: সেখানে শুধুমাত্র লাইন গণনা করা হয়।}
translate b WoodpeckerRes1 {সমাধান করা}
translate b WoodpeckerRes2 {ব্যর্থ}
translate b WoodpeckerPaceHead {গড়}
translate b WoodpeckerPacePer {ব্যায়াম প্রতি}
translate b WoodpeckerPaceTarget {লক্ষ্য %s s}
translate b WoodpeckerCardStreak {স্ট্রিক}
translate b WoodpeckerCardPoints {পয়েন্ট}
translate b WoodpeckerCardDeadline {সময়সীমা}
translate b WoodpeckerStreakSub {এক সারিতে পরিষ্কার}
translate b WoodpeckerPointsSub {সম্ভাব্য}
translate b WoodpeckerDaysLeft {দিন বাকি}
translate b WoodpeckerExercise {ব্যায়াম %d এর %d}
translate b WoodpeckerWhiteToMove {সরানোর জন্য সাদা}
translate b WoodpeckerBlackToMove {সরানো কালো}
translate b WoodpeckerYourMove {তোমার চাল।}
translate b WoodpeckerSolved {সমাধান করা হয়েছে!}
translate b WoodpeckerFailed {ব্যর্থ হয়েছে।}
translate b WoodpeckerPoints {+%s / %s}
translate b WoodpeckerNoMarks {(মূল্যায়ন করা হয়নি: না!/!! বোনাস এখনো)}
translate b WoodpeckerQuotaDone {আজকের টার্গেটে পৌঁছেছে! চালিয়ে যান, অথবা অধিবেশন শেষ করুন।}
translate b WoodpeckerSolutionShown {বোর্ডে বা কার্ডে সমাধানের মাধ্যমে ধাপ করুন, তারপর এন্টার টিপুন।}
translate b WoodpeckerPaused {বিরতি দেওয়া হয়েছে।}
translate b WoodpeckerAutoPaused {বিরাম দেওয়া হয়েছে: দুই মিনিটের জন্য কোন নড়াচড়া নেই। দূরে সময় গণনা করা হয় না.}
translate b WoodpeckerSessionOver {সেশন শেষ}
translate b WoodpeckerCycleComplete {চক্র %d সম্পূর্ণ!}
translate b WoodpeckerSumDate {তারিখ}
translate b WoodpeckerSumDuration {সময়কাল}
translate b WoodpeckerSumExercises {ব্যায়াম সম্পন্ন হয়েছে}
translate b WoodpeckerSumPoints {%s এর %s পয়েন্ট}
translate b WoodpeckerSumAvg {ব্যায়াম প্রতি গড়}
translate b WoodpeckerSumQuota {আজকের টার্গেট}
translate b WoodpeckerSumCompare {পূর্ববর্তী চক্রের বিপরীতে: %d দ্রুত, %d ধীর, %d ত্রুটিগুলি সংশোধন করা হয়েছে, %d] নতুন ত্রুটি৷}
translate b WoodpeckerSumReview {পর্যালোচনা করতে: ব্যায়াম %s}
translate b WoodpeckerCyclesTitle {সাইকেল}
translate b WoodpeckerSessionsTitle {সেশন}
translate b WoodpeckerStatsNote {পয়েন্টগুলি মূল্যায়নের চিহ্ন ব্যবহার করে %d। আগের সেশনগুলি একই চিহ্নের সাথে পুনরুদ্ধার করা হয়, তাই চক্রগুলি মোটামুটি তুলনা করে।}
translate b WoodpeckerNoData {এখনো কোন সাইকেল নেই}
translate b WoodpeckerChartLegend {বার: সমাধান করার সময় ড্যাশড: লক্ষ্য (আগের চক্র অর্ধেক)}
translate b WoodpeckerTagline {একই সেট বার বার সমাধান করুন, প্রতিবার দ্রুত।}
translate b WoodpeckerExit {অধিবেশন ছেড়ে দিন}
translate b WoodpeckerMore {আরও ব্যায়াম}
translate b WoodpeckerToday {আজ}
translate b WoodpeckerCycleShort {চক্র %d}
translate b WoodpeckerDaysPlanned {%d দিনের পরিকল্পনা করা হয়েছে}
translate b WoodpeckerExercisesShort {ব্যায়াম}
translate b WoodpeckerDeadline {সময়সীমা %s}
translate b WoodpeckerHidden {সমাধান এখানে প্রদর্শিত হবে.}
translate b WoodpeckerSumCycle {চক্র}
translate b WoodpeckerTokenSave {সংরক্ষণ করুন এবং পরীক্ষা করুন}
translate b WoodpeckerTokenCreate {একটি টোকেন তৈরি করুন (স্কোপের ধাঁধা: পড়ুন)}
translate b WoodpeckerTokenOk {✓ টোকেন কাজ করে: %s।}
translate b WoodpeckerTokenRating {ধাঁধা রেটিং %s।}
translate b WoodpeckerTokenNoScope {এই টোকেনটিতে ধাঁধা নেই:পড়ার সুযোগ: উপরের লিঙ্কটি দিয়ে একটি তৈরি করুন।}
translate b WoodpeckerTokenInvalid {Lichess এই টোকেনটি জানেন না।}
translate b WoodpeckerTokenUnchecked {টোকেন চেক করা যায়নি (কোন সংযোগ নেই?) এটি যেমন আছে তেমন ব্যবহার করা হবে।}
translate b WoodpeckerTokenChecking {টোকেন চেক করা হচ্ছে...}
translate b WoodpeckerTokenMissing {টোকেন নেই? এটি উপরে (Lichess প্রোফাইল, ধাঁধা) প্রবেশ করা ধাঁধা রেটিং সহও কাজ করে। ডাউনলোড ধীরগতির এবং আপনি ইতিমধ্যেই Lichess এ সমাধান করেছেন এমন ধাঁধা আসতে পারে; একটি টোকেন দিয়ে এটি দ্রুত।}
translate b WoodpeckerPreset_automatic {স্বয়ংক্রিয় (সহজ)}
translate b WoodpeckerPreset_standard {স্ট্যান্ডার্ড (প্রস্তাবিত)}
translate b WoodpeckerPreset_challenge {চ্যালেঞ্জিং}
translate b WoodpeckerPreset_tough {কঠিন (বেশিরভাগই আপনার স্তরের উপরে)}
translate b WoodpeckerPreset_custom {কাস্টম...}
translate b WoodpeckerPresetHelp_automatic {বেশিরভাগই সহজ কৌশল, সেগুলো একবারে দেখতে: বইটির প্রথম লক্ষ্য।}
translate b WoodpeckerPresetHelp_standard {এক চতুর্থাংশ সহজ, বেশিরভাগ আপনার স্তরের কাছাকাছি, কয়েকটা কঠিন - বইয়ের সহজ এবং মধ্যবর্তী বিভাগের অনুপাত।}
translate b WoodpeckerPresetHelp_challenge {আপনার স্তরের চারপাশে এবং উপরে, শক্তিশালী খেলোয়াড়দের জন্য (যেমন বইয়ের উন্নত বিভাগ)।}
translate b WoodpeckerPresetHelp_tough {বেশিরভাগই আপনার স্তরের উপরে, শক্তিশালী খেলোয়াড়দের জন্য যারা প্রসারিত করতে চান।}
translate b WoodpeckerPresetHelp_custom {প্রতিটি Lichess স্তরের ভাগ নিজেই বেছে নিন।}
translate b WoodpeckerPresetRating {স্তরগুলি আপনার Lichess ধাঁধা রেটিং (%s) এর সাথে আপেক্ষিক।}
translate b WoodpeckerPresetNoRating {স্তরগুলি আপনার Lichess ধাঁধা রেটিং এর সাথে আপেক্ষিক।}
translate b WoodpeckerRatingAsk {আপনার Lichess ধাঁধা রেটিং}
translate b WoodpeckerBadRating {আপনার Lichess ধাঁধা রেটিং লিখুন (400-3200): এটি আপনার Lichess প্রোফাইলে, পাজল এর অধীনে।}
translate b WoodpeckerPresetStated {স্তরগুলি আপনি যে রেটিং দিয়েছেন তার সাথে আপেক্ষিক (%s)।}
translate b WoodpeckerDataDir {উডপেকার মেথড ডেটা ফোল্ডার (খালি: Scid এর নিজস্ব)}
translate b WoodpeckerNoDataDir {Woodpecker ডেটা ফোল্ডারটি পাওয়া যাবে না:\n%s\n\nড্রাইভটি কি সংযুক্ত? ফোল্ডারটি বিকল্প > সম্পদে সেট করা আছে।}
translate b WoodpeckerDataDirMove {%d উডপেকার সেটগুলি আগের ডেটা ফোল্ডারে রয়েছে:\n%s\n\nএগুলিকে নতুনটিতে সরান?\n%s\n\nনা: নতুন ফোল্ডারটি খালি শুরু হয় এবং সেটগুলি যেখানে থাকে সেখানেই থাকে৷}
translate b WoodpeckerDataDirHasSets {নতুন ডেটা ফোল্ডারে ইতিমধ্যেই %d সেট রয়েছে (অন্য কম্পিউটার থেকে সিঙ্ক্রোনাইজ করা হয়েছে?):\n%s\n\nScid সেগুলি ব্যবহার করে। পূর্ববর্তী ফোল্ডারের সেটগুলি এখানে থাকে:\n%s}

# Board screenshot
menuText b ToolsScreenshot "বোর্ড স্ক্রিনশট" 0 \
  {একটি PNG ইমেজ হিসাবে বর্তমান বোর্ড অবস্থান সংরক্ষণ করুন}
translate b ScreenshotTitle {বোর্ড স্ক্রিনশট}
translate b ScreenshotFileType {PNG ছবি}
translate b ScreenshotOverwrite {এই নামের একটি ফাইল ইতিমধ্যেই বিদ্যমান। এটা ওভাররাইট?}
translate b ScreenshotError {স্ক্রিনশট সংরক্ষণ করা যায়নি.}
translate b ScreenshotSaved {বোর্ড স্ক্রিনশট সংরক্ষিত:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText b ToolsPublishLichessStudy "লিচেস স্টাডির জন্য বর্তমান গেম প্রকাশ করুন..." 0 \
  {আপনার লিচেস অধ্যয়নের একটি নতুন অধ্যায় হিসাবে বর্তমান গেমটি প্রকাশ করুন}
translate b LichessStudyTitle {Lichess অধ্যয়ন প্রকাশ করুন}
translate b LichessStudyToPublish {প্রকাশ করার জন্য: %s (প্রতি খেলায় একটি অধ্যায়)}
translate b LichessStudyToken {লিচেস টোকেন:}
translate b LichessStudyCreateToken {একটি টোকেন তৈরি করুন (স্কোপের অধ্যয়ন:পড়ুন এবং অধ্যয়ন:লিখুন)}
translate b LichessStudySearch {অনুসন্ধান অধ্যয়ন:}
translate b LichessStudyChapterSettings {অধ্যায় সেটিংস}
translate b LichessStudyOrientation {অভিযোজন:}
translate b LichessStudyOrientationAuto {স্বয়ংক্রিয়}
translate b LichessStudyAnalysisMode {বিশ্লেষণ মোড:}
translate b LichessStudyModeNormal {স্বাভাবিক বিশ্লেষণ}
translate b LichessStudyModeConceal {পরবর্তী পদক্ষেপগুলি লুকান}
translate b LichessStudyModePractice {কম্পিউটারের সাথে অনুশীলন করুন}
translate b LichessStudyModeGamebook {ইন্টারেক্টিভ পাঠ}
translate b LichessStudyCreateNew {অথবা একটি নতুন গবেষণা তৈরি করুন}
translate b LichessStudyName {নাম:}
translate b LichessStudyVisibility {দৃশ্যমানতা:}
translate b LichessStudyVisPrivate {ব্যক্তিগত}
translate b LichessStudyVisUnlisted {তালিকাভুক্ত নয়}
translate b LichessStudyVisPublic {পাবলিক}
translate b LichessStudyCreateAndPublish {তৈরি করুন এবং প্রকাশ করুন}
translate b LichessStudyAddByLink {আপনি যে অধ্যয়নে অবদান রাখেন (লিংক):}
translate b LichessStudyUnnamed {অধ্যয়ন %s}
translate b LichessStudyAddButton {যোগ করুন}
translate b LichessStudyReload {তালিকা পুনরায় লোড করুন}
translate b LichessStudyPublishButton {প্রকাশ করুন}
translate b LichessStudyPublishGames {লিচেস স্টাডিতে প্রকাশ করুন (%s)...}
translate b LichessStudyAddedByLink {লিঙ্ক দ্বারা যোগ করা হয়েছে}

translate b LichessStudyNeedToken {আপনার লিচেস টোকেন পেস্ট করুন এবং "সংরক্ষণ করুন" টিপুন।}
translate b LichessStudyLoading {আপনার পড়াশোনা লোড হচ্ছে...}
translate b LichessStudyAccountStatus {অ্যাকাউন্ট %s: %s গবেষণা। একটি বেছে নিন এবং "প্রকাশ করুন" টিপুন।}
translate b LichessStudyTokenInvalid {টোকেনে অবৈধ অক্ষর রয়েছে: Lichess থেকে আবার কপি করুন।}
translate b LichessStudySaveTokenFirst {প্রথমে আপনার লিচেস টোকেন সংরক্ষণ করুন।}
translate b LichessStudyChecking {অধ্যয়ন পরীক্ষা করা হচ্ছে %s...}
translate b LichessStudyPickStudy {প্রথমে তালিকা থেকে একটি অধ্যয়ন বাছাই করুন।}
translate b LichessStudyAddLinkPrompt {একটি অধ্যয়নের লিঙ্ক পেস্ট করুন, যেমন https://lichess.org/study/AbCd1234}
translate b LichessStudyNameLength {অধ্যয়নের নাম অবশ্যই 2 থেকে 100 অক্ষরের হতে হবে।}
translate b LichessStudyCreating {অধ্যয়ন তৈরি করা হচ্ছে "%s"...}
translate b LichessStudyCreateFailed {"%s" অধ্যয়নটি তৈরি করা যায়নি: %s\n\nকিছুই প্রকাশিত হয়নি।}
translate b LichessStudyDbClosed {ডাটাবেস আর খোলা নেই।}
translate b LichessStudyTooManyGames {আপনি %s গেম নির্বাচন করেছেন, কিন্তু একটি Lichess গবেষণায় সর্বাধিক %s অধ্যায় রয়েছে।}
translate b LichessStudyNoGame {বোর্ডে কোনো গেম নেই৷\n\nএকটি ডাটাবেস থেকে গেমগুলি প্রকাশ করতে, সেগুলিকে গেমের তালিকায় নির্বাচন করুন এবং ডান-ক্লিক মেনু ব্যবহার করুন৷}
translate b LichessStudyNoUsername {Lichess উত্তর থেকে ব্যবহারকারীর নাম পড়া যাবে না.}
translate b LichessStudyCurlNotFound {curl পাওয়া যায়নি: এটি লিচেসের সাথে কথা বলার প্রয়োজন।}
translate b LichessStudyGameNotFound {গেমটি %s ডাটাবেসে পাওয়া যায়নি।}
translate b LichessStudyCannotRead {খেলা পড়া যাবে না %s: %s}

translate b LichessStudyFull {অধ্যয়নটি সম্পূর্ণ: একটি লিচেস গবেষণা সর্বাধিক %s অধ্যায় ধারণ করে।}
translate b LichessStudyNoAnswer {Lichess থেকে কোন উত্তর নেই: আপনার ইন্টারনেট সংযোগ পরীক্ষা করুন.}
translate b LichessStudy401 {অবৈধ বা মেয়াদোত্তীর্ণ টোকেন (401)।}
translate b LichessStudy403 {অনুমতি অস্বীকৃত (403): টোকেনে অধ্যয়ন:পঠন/অধ্যয়ন:লেখার সুযোগ নেই, অথবা আপনি এই গবেষণায় লিখতে পারবেন না।}
translate b LichessStudy404 {অধ্যয়ন পাওয়া যায়নি (404), অথবা এটি ব্যক্তিগত এবং আপনি একজন সদস্য নন।}
translate b LichessStudy429 {Lichess (429) এর কাছে অনেক বেশি অনুরোধ: এক মিনিট অপেক্ষা করুন এবং আবার চেষ্টা করুন।}
translate b LichessStudyHttpError {লিচেস (HTTP %s): %s}
translate b LichessStudyUnexpected {Lichess থেকে অপ্রত্যাশিত উত্তর (HTTP %s)। %s}
translate b LichessStudyNetworkError {নেটওয়ার্ক ত্রুটি: %s}

translate b LichessStudyOvfFree {"%s"শুধু আছে %s বিনামূল্যে অধ্যায় আউট %s (লিচেস সীমা), কিন্তু আপনি প্রকাশ করতে চান %s গেম}
translate b LichessStudyOvfFull {"%s" পূর্ণ: একটি Lichess গবেষণা সর্বাধিক %s অধ্যায় ধারণ করে।}
translate b LichessStudyOvfQuestion {%s\n\nআপনি কি করতে চান?}
translate b LichessStudyOvfFirst {এখানে শুধুমাত্র প্রথম %s গেমগুলি প্রকাশ করুন (%s প্রকাশ করা হবে না)}
translate b LichessStudyOvfSplit {একটি নতুন গবেষণায় প্রথম %s গেমগুলি এখানে এবং অন্যান্য %s প্রকাশ করুন}
translate b LichessStudyOvfAllNew {একটি নতুন গবেষণায় সমস্ত %s গেমগুলি প্রকাশ করুন৷}
translate b LichessStudyOvfName {নতুন অধ্যয়নের নাম:}

translate b LichessStudyCancelled {প্রকাশ বাতিল করা হয়েছে: কিছুই প্রকাশিত হয়নি।}
translate b LichessStudyCheckingFree {"%s"-এ বিনামূল্যের অধ্যায় পরীক্ষা করা হচ্ছে...}
translate b LichessStudyPublishing {প্রকাশনা %s গেম) থেকে "%s"...}
translate b LichessStudyGamesNotPublished {গেমগুলি প্রকাশিত হয়নি কারণ গবেষণাটি পূর্ণ: %s।}
translate b LichessStudyEmptyNew {নতুন অধ্যয়ন "%s" তৈরি করা হয়েছে কিন্তু কোনো খেলাই (%s) নেই।}
translate b LichessStudyNothingPublished {কিছুই প্রকাশিত হয়নি।%s}
translate b LichessStudyReport {তৈরি হয়েছে %s এর %s অধ্যায় (%s)%s\n\nআপনার ব্রাউজারে অধ্যয়নটি খুলবেন?}
translate b LichessStudyReportItem {%s মধ্যে "%s"}
translate b LichessStudyNoChapters {কোনো অধ্যায় তৈরি হয়নি।%s}
translate b LichessStudyReports {লিচেস রিপোর্ট: %s}

translate b About {সম্পর্কে}
translate b AboutConfigDir {কনফিগারেশন ডিরেক্টরি: %s}
translate b Back {ফিরে}
translate b Apply {প্রয়োগ করুন}
translate b Browse {ব্রাউজ করুন}
translate b Cancel {বাতিল করুন}
translate b Continue {চালিয়ে যান}
translate b Clear {পরিষ্কার করুন}
translate b Close {বন্ধ করুন}
translate b Contents {বিষয়বস্তু}
translate b Defaults {ডিফল্ট}
translate b InvertSearch {ইনভার্ট সার্চ}
translate b Delete {মুছে দিন}
translate b Graph {গ্রাফ}
translate b Help {সাহায্য}
translate b Hide {লুকান}
translate b Import {আমদানি}
translate b Index {সূচক}
translate b LoadGame {লোড গেম}
translate b PgnOpenInViewer {PGN ভিউয়ারে খুলুন}
translate b MergeGame {গেম মার্জ করুন}
translate b MergeVariation {একত্রীকরণ বৈচিত্র}
translate b MergeVariationIn {এর মধ্যে বৈচিত্র একত্রিত করুন}
translate b MergeGames {গেম মার্জ করুন}
translate b MergeIncludeVars {বৈচিত্র এবং মন্তব্য অন্তর্ভুক্ত করুন}
translate b MergeUpToMove {সরানো পর্যন্ত:}
translate b MergeUnsavedGame {খোলা খেলা, এখনও সংরক্ষিত না}
translate b MergeChooseGame {তালিকায় একত্রিত করতে গেমটি বেছে নিন।}
translate b MergeNothingNew {এই গেমটি ইতিমধ্যে এই সমস্ত চাল আছে.}
translate b Preview {পূর্বরূপ}
translate b Revert {প্রত্যাবর্তন}
translate b Rename {নাম পরিবর্তন করুন}
translate b Save {সংরক্ষণ করুন}
translate b Presets {প্রিসেট}
translate b SavePreset {অনুসন্ধান প্রিসেট সংরক্ষণ করুন}
translate b PresetName {পূর্বনির্ধারিত নাম:}
translate b Search {অনুসন্ধান করুন}
translate b Stop {থামো}
translate b Store {দোকান}
translate b Update {আপডেট}
translate b ChangeOrient {উইন্ডোর অভিযোজন পরিবর্তন করুন}
translate b ShowIcons {আইকন দেখান}
translate b None {কোনোটিই নয়}
translate b First {প্রথম}
translate b Current {কারেন্ট}
translate b Last {শেষ}

# General messages:
translate b game {খেলা}
translate b games {গেম}
translate b move {সরানো}
translate b moves {চলে}
translate b all {সব}
translate b Yes {হ্যাঁ}
translate b No {না}
translate b AreYouSure {আপনি কি নিশ্চিত?}
translate b Both {উভয়}
translate b King {রাজা}
translate b Queen {রানী}
translate b Rook {নৌকা}
translate b Bishop {হাতি}
translate b Knight {ঘোড়া}
translate b Pawn {বোড়ে}
translate b White {সাদা}
translate b Black {কালো}
translate b Player {প্লেয়ার}
translate b Rating {রেটিং}
translate b RatingDiff {রেটিং পার্থক্য (সাদা - কালো)}
translate b AverageRating {গড় রেটিং}
translate b Event {ঘটনা}
translate b Site {সাইট}
translate b Country {দেশ}
translate b IgnoreColors {রং উপেক্ষা করুন}
translate b Date {তারিখ}
translate b EventDate {ইভেন্ট তারিখ}
translate b Decade {দশক}
translate b Year {বছর}
translate b Month {মাস}
translate b Months {জানুয়ারি ফেব্রুয়ারি মার্চ এপ্রিল মে জুন জুলাই আগস্ট সেপ্টেম্বর অক্টোবর নভেম্বর ডিসেম্বর}
translate b Days {রবি সোম মঙ্গল বুধ শুক্র শনি}
translate b YearToToday {-1Y}
translate b YearToTodayTooltip {1 বছর আগে থেকে আজ পর্যন্ত তারিখ সেট করুন}
translate b Result {ফলাফল}
translate b Round {গোলাকার}
translate b Length {দৈর্ঘ্য}
translate b ECOCode {ECO কোড}
translate b ECO {ইসিও}
translate b Deleted {মুছে ফেলা হয়েছে}
translate b SearchResults {অনুসন্ধান ফলাফল}
translate b OpeningTheDatabase {ডাটাবেস খোলা হচ্ছে}
translate b Database {ডাটাবেস}
translate b MenuDatabaseSlot {ভিত্তি %d: %s}
translate b MenuImportIntoSlot {%d]: %s}
translate b Filter {ফিল্টার}
translate b noGames {কোন খেলা নেই}
translate b allGames {সব গেম}
translate b empty {খালি}
translate b clipbase {ক্লিপবেস}
translate b score {স্কোর}
translate b StartPos {অবস্থান শুরু করুন}
translate b Total {মোট}
translate b readonly {শুধুমাত্র পড়ার জন্য}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate b DbDlBusy {একটি গেম সংগ্রহ ইতিমধ্যেই আমদানি করা হচ্ছে৷ এটি শেষ করার জন্য অপেক্ষা করুন.}
translate b DbDlTarget {গেমগুলি এতে রাখুন:}
translate b DbDlNewBase {একটি নতুন ডাটাবেস}
translate b DbDlNoDuplicates {একটি খোলা ডাটাবেসে ইতিমধ্যেই রয়েছে এমন গেমগুলি (একই প্লেয়ার, তারিখ, ফলাফল এবং চালনা) বাদ দেওয়া হয়েছে, তাই পরে আবার আমদানি করলে শুধুমাত্র নতুন গেমগুলি যোগ করা হবে৷}
translate b DbDlNewBaseTitle {নতুন ডাটাবেসের নাম দিন}
translate b DbDlBaseOpen {ডাটাবেস %s খোলা আছে। এটি বন্ধ করুন, অথবা অন্য নাম চয়ন করুন।}
translate b DbDlConfirm {%d ফাইল, %s সব মিলিয়ে ডাউনলোড করা হবে এবং আনপ্যাক করা হবে। আনপ্যাক করা, গেমগুলি আমদানি করার সময় অনেকগুণ বেশি ফ্রি ডিস্ক স্পেস প্রয়োজন। চালিয়ে যান?}
translate b DbDlDownloading {ডাউনলোড হচ্ছে %s: %s এর %s}
translate b DbDlDownloadingNoSize {ডাউনলোড হচ্ছে %s: %s}
translate b DbDlUnpacking {আনপ্যাক করা হচ্ছে %s...}
translate b DbDlFailed {%s ডাউনলোড করা যায়নি:
%s}
translate b DbDlUnreachable {সার্ভারে পৌঁছানো যায়নি, বা এটিতে আর ফাইল নেই৷}
translate b DbDlIncomplete {পুরো ফাইলটি আসার আগেই ডাউনলোড বন্ধ হয়ে গেছে।}
translate b DbDlNoDownloader {ডাউনলোড করার প্রয়োজন curl, অথবা Tcl tls প্যাকেজ।}
translate b DbDlNo7z {একটি .7z ফাইল আনপ্যাক করার জন্য 7-Zip (7zz, 7z বা 7za) বা bsdtar প্রয়োজন। তাদের মধ্যে একটি ইনস্টল করুন, অথবা ফাইলটি নিজেই আনপ্যাক করুন এবং এর ভিতরে .pgn বা .si5 ফাইলটি চয়ন করুন৷}
translate b DbDlUnpackFailed {%s আনপ্যাক করা যায়নি:
%s}
translate b DbDlNoGames {%s-এ কোনো PGN ফাইল বা Scid ডাটাবেস পাওয়া যায়নি।}
translate b DbDlNeedPgn {এই ফাইলটি একটি Scid ডাটাবেস, যা শুধুমাত্র একটি নতুন ডাটাবেস হতে পারে। একটি খোলা ডাটাবেসে গেম যোগ করতে, পরিবর্তে PGN ফাইলগুলির একটি ডাউনলোড করুন।}
translate b DbDlExists {%s ইতিমধ্যেই বিদ্যমান। নতুন ডাটাবেসের জন্য অন্য নাম নির্বাচন করুন।}
translate b DbDlLumbraBrowser {Lumbra's Gigabase শুধুমাত্র এর ওয়েব পৃষ্ঠা থেকে ডাউনলোড করা যাবে, যা এখন আপনার ব্রাউজারে খুলবে।}
translate b DbDlLumbraNew {একটি নতুন ডাটাবেসের জন্য, "Lumbra's Gigabase OTB, si5 - Scid 5.0" (বা "অনলাইন"), অথবা PGN ফাইলগুলির একটি ডাউনলোড করুন৷}
translate b DbDlLumbraUpdate {ডাটাবেস আপ টু ডেট আনতে, একটি PGN ফাইল ডাউনলোড করুন যেমন "OTB আংশিক %d"। ইতিমধ্যে ডাটাবেস আছে গেম এড়িয়ে গেছে.}
translate b DbDlLumbraThenChoose {ডাউনলোড শেষ হলে, আপনি ডাউনলোড করা ফাইলটি বেছে নেবেন।}
translate b DbDlLumbraWaiting {ডাউনলোড শেষ হলে ওকে ক্লিক করুন, তারপর ডাউনলোড করা ফাইলটি বেছে নিন।}
translate b DbDlLumbraFiles {লুম্বার গিগাবেস ফাইল}
translate b DbDlChooseFile {ডাউনলোড করা Lumbra এর Gigabase ফাইলটি বেছে নিন}
translate b DbImportTwicLatest {TWIC আমদানি করুন (সর্বশেষ)}
translate b DbImportTwicCurrentYear {TWIC আমদানি করুন (চলতি বছর)}
translate b DbImportTwicAll {TWIC আমদানি করুন (সমস্ত সমস্যা)}
translate b DbDlTwicChecking {সর্বশেষ TWIC সমস্যা পরীক্ষা করা হচ্ছে...}
translate b DbDlTwicProgress {TWIC # ডাউনলোড হচ্ছে%d (%d এর %d)...}
translate b DbDlTwicUnpacking {TWIC #%d (%d এর %d) আনপ্যাকিং এবং মার্জ করা হচ্ছে...}
translate b DbDlTwicMissing {%d এর মধ্যে %d TWIC সমস্যা ডাউনলোড করা যায়নি:
%s

ডাউনলোড করা সমস্যা আমদানি করবেন?}

# Import games (skip duplicates):
translate b ImportInto {এতে আমদানি করুন:}
translate b ImportStripComments {আমদানি করা গেম থেকে মন্তব্য ফালা}
translate b Clipbase {ক্লিপবেস}
translate b NoWritableDatabases {কোন লিখনযোগ্য ডাটাবেস খোলা নেই. অনুগ্রহ করে প্রথমে একটি ডাটাবেস খুলুন বা তৈরি করুন।}
translate b Imported {আমদানিকৃত}
translate b Updated {আপডেট করা হয়েছে}
translate b Into {মধ্যে}
translate b Skipped {এড়িয়ে গেছে}
translate b DuplicateGame {ডুপ্লিকেট খেলা}
translate b DuplicateGames {ডুপ্লিকেট গেম}
translate b PgnErrorsWarnings {PGN ত্রুটি/সতর্কতা:}
translate b NoPgnErrorsWarnings {কোন PGN ত্রুটি বা সতর্কতা ছাড়া.}
translate b NoPgnGameFound {পেস্ট করা পাঠ্যটিতে কোনো PGN গেম নেই।}
translate b AddGamesConfirm {ডাটাবেস "%2$s" এ %1$d গেম যোগ করবেন?}
translate b NoGameSelected {তালিকায় কোনো খেলা নির্বাচিত নেই}
translate b GameCopied {গেমটি ক্লিপবোর্ডে অনুলিপি করা হয়েছে}
translate b GamesCopied {%d গেম ক্লিপবোর্ডে কপি করা হয়েছে}
translate b GamePasted {ক্লিপবোর্ড থেকে খেলা আটকানো হয়েছে}
translate b GamesPasted {ক্লিপবোর্ড থেকে %d গেম আটকানো হয়েছে}

# Standard error messages:
translate b ErrNotOpen {এটি একটি খোলা ডাটাবেস নয়।}
translate b ErrReadOnly {এই ডাটাবেস শুধুমাত্র পঠনযোগ্য; এটা পরিবর্তন করা যাবে না।}
translate b ErrSearchInterrupted {অনুসন্ধান ব্যাহত হয়েছিল; ফলাফল অসম্পূর্ণ।}
translate b ErrNoClockComments {এই গেমটিতে কোনো [%clk] ঘড়ির মন্তব্য পাওয়া যায়নি।  এই বৈশিষ্ট্যটি ব্যবহার করতে মন্তব্য উইন্ডো (Ctrl+E) এর মাধ্যমে ঘড়ির সময় যোগ করুন।}
translate b WebInterfaceMissing {ওয়েব ইন্টারফেস (scid-web) এই ইনস্টলেশনের অংশ নয়। এটি সংস্করণ 5.1.4.88 এর পরে রিলিজ প্যাকেজ সহ আসে।}
translate b WebInterfaceFailed {ওয়েব ইন্টারফেস শুরু করা যায়নি:}
translate b WebInterfaceOpenBases {ডাটাবেসগুলি scidCommunity-এ খোলা ওয়েব ইন্টারফেসে শুধুমাত্র পঠনযোগ্য। ব্রাউজার থেকে গেমগুলি সংরক্ষণ করতে, প্রথমে এখানে ডাটাবেস বন্ধ করুন।\n\nওয়েব ইন্টারফেস বন্ধ না হওয়া পর্যন্ত ব্রাউজারে খোলা একটি ডাটাবেস এখানে খোলা যাবে না।}
translate b WebInterfaceOpenBasesWin {scidCommunity-এ খোলা ডেটাবেসগুলি ওয়েব ইন্টারফেসে খোলা যাবে না। ব্রাউজারে একটি ব্যবহার করার জন্য, প্রথমে এটি এখানে বন্ধ করুন৷\n\nওয়েব ইন্টারফেস বন্ধ না হওয়া পর্যন্ত ব্রাউজারে খোলা একটি ডাটাবেস এখানে খোলা যাবে না৷}
translate b ErrFileInUse {ত্রুটি: ফাইলটি ইতিমধ্যেই ব্যবহার করা হচ্ছে৷ এই ডাটাবেস ব্যবহার করে অন্য কোনো অ্যাপ্লিকেশন বন্ধ করুন.}

# Drag and drop
translate b DndCannotOpenUri {URI খুলতে পারে না}
translate b DndInvalidUri {অবৈধ URI}
translate b DndUriRejected {URI প্রত্যাখ্যান করা হয়েছে}
translate b DndUriRejectedDetail {Scid ডাটাবেস (.si5, .si4, .si3), বা PGN/EPD ফাইল।}
translate b DndEmptyUriList {বাদ দেওয়া ইউআরআই তালিকায় কোনো ফাইল পাওয়া যায়নি}
translate b DndOwnerDidntRespond {ড্রপ ব্যর্থ হয়েছে: নির্বাচনের মালিক সাড়া দেননি}




# Game information:
translate b twin {যমজ}
translate b deleted {মুছে ফেলা}
translate b comment {মন্তব্য}
translate b hidden {লুকানো}
translate b LastMove {শেষ চাল}
translate b NextMove {পরবর্তী}
translate b GameStart {খেলার শুরু}
translate b LineStart {লাইনের শুরু}
translate b GameEnd {খেলা শেষ}
translate b LineEnd {লাইনের শেষ}

# Player information:
translate b PInfoAll {<b>সমস্ত</b> গেমের ফলাফল}
translate b PInfoFilter {<b>ফিল্টার</b> গেমের ফলাফল}
translate b PInfoAgainst {বিরুদ্ধে ফলাফল}
translate b PInfoMostWhite {সাদা হিসাবে সবচেয়ে সাধারণ খোলার}
translate b PInfoMostBlack {কালো হিসাবে সবচেয়ে সাধারণ খোলার}
translate b PInfoRating {রেটিং ইতিহাস}
translate b PInfoBio {জীবনী}
translate b PInfoEditInfo {তথ্য সম্পাদনা করুন}
translate b PInfoEloFile {ফাইল}

# Tablebase information:
translate b Draw {ড্র}
translate b with {সঙ্গে}
translate b only {শুধুমাত্র}
translate b lose {হার}
translate b loses {হেরে যায়}

# Tip of the day:
translate b Tip {টিপ}
translate b TipAtStartup {শুরুতে টিপ}
translate b TipConvertPGN {আপনি PGN ফাইলগুলিকে রূপান্তর করে আরও ভাল পারফরম্যান্স পেতে পারেন}

# Tree window menus:
menuText b TreeFile "ফাইল" 0
menuText b TreeFileFillWithBase "বেস দিয়ে ক্যাশে পূরণ করুন" 0 {বর্তমান বেসে সমস্ত গেম দিয়ে ক্যাশে ফাইলটি পূরণ করুন}
menuText b TreeFileFillWithGame "খেলা দিয়ে ক্যাশে পূরণ করুন" 0 {বর্তমান বেসে বর্তমান গেমের সাথে ক্যাশে ফাইলটি পূরণ করুন}
menuText b TreeFileSetCacheSize "ক্যাশে আকার" 0 {ক্যাশ সাইজ সেট করুন}
menuText b TreeFileCacheInfo "ক্যাশে তথ্য" 0 {ক্যাশে ব্যবহারের তথ্য পান}
menuText b TreeFileSave "ক্যাশে ফাইল সংরক্ষণ করুন" 0 {ট্রি ক্যাশে (.stc) ফাইলটি সংরক্ষণ করুন}
menuText b TreeFileFill "ক্যাশে ফাইল পূরণ করুন" 0 \
  {সাধারণ খোলার অবস্থানের সাথে ক্যাশে ফাইলটি পূরণ করুন}
menuText b TreeFileBest "সেরা গেম তালিকা" 0 {সেরা গাছ গেম তালিকা দেখান}
menuText b TreeFileGraph "গ্রাফ উইন্ডো" 0 {এই গাছের শাখার জন্য গ্রাফ দেখান}
menuText b TreeFileCopy "ট্রি টেক্সট ক্লিপবোর্ডে কপি করুন" 1 \
  {ক্লিপবোর্ডে গাছের পরিসংখ্যান কপি করুন}
menuText b TreeFileClose "গাছের জানালা বন্ধ করুন" 0 {গাছের জানালা বন্ধ করুন}
menuText b TreeMask "মুখোশ" 0
menuText b TreeMaskNew "নতুন" 0 {নতুন মুখোশ}
menuText b TreeMaskOpen "খোলা" 0 {মুখোশ খুলুন}
menuText b TreeMaskOpenRecent "সাম্প্রতিক খুলুন" 0 {সাম্প্রতিক মাস্ক খুলুন}
menuText b TreeMaskSave "সংরক্ষণ করুন" 0 {মাস্ক সংরক্ষণ করুন}
menuText b TreeMaskClose "বন্ধ" 0 {মুখোশ বন্ধ করুন}
menuText b TreeMaskFillWithGame "খেলা দিয়ে পূরণ করুন" 0 {খেলা দিয়ে মুখোশ পূরণ করুন}
menuText b TreeMaskFillWithBase "বেস দিয়ে পূরণ করুন" 0 {বেস সব গেম সঙ্গে মাস্ক পূরণ করুন}
menuText b TreeMaskInfo "তথ্য" 0 {বর্তমান মাস্কের পরিসংখ্যান দেখান}
menuText b TreeMaskDisplay "ডিসপ্লে মাস্ক ম্যাপ" 0 {একটি গাছ আকারে মাস্ক ডেটা দেখান}
menuText b TreeMaskSearch "অনুসন্ধান করুন" 0 {বর্তমান মাস্কে অনুসন্ধান করুন}
menuText b TreeSort "সাজান" 0
menuText b TreeSortAlpha "বর্ণানুক্রমিক" 0
menuText b TreeSortECO "ECO কোড" 0
menuText b TreeSortFreq "ফ্রিকোয়েন্সি" 0
menuText b TreeSortScore "স্কোর" 0
menuText b TreeOpt "অপশন" 0
menuText b TreeOptSlowmode "ধীর মোড" 0 {আপডেটের জন্য ধীর মোড (উচ্চ নির্ভুলতা)}
menuText b TreeOptFastmode "দ্রুত মোড" 0 {আপডেটের জন্য দ্রুত মোড (কোন সরানো স্থানান্তর নেই)}
menuText b TreeOptFastAndSlowmode "দ্রুত এবং ধীর মোড" 0 {আপডেটের জন্য দ্রুত মোড তারপর ধীর মোড}
menuText b TreeOptStartStop "স্বয়ংক্রিয় রিফ্রেশিং" 0 {ট্রি উইন্ডোর স্বয়ংক্রিয় রিফ্রেশিং টগল করে}
menuText b TreeOptLock "তালা" 0 {বর্তমান ডাটাবেসে গাছটিকে লক/আনলক করুন}
menuText b TreeOptAutoLoadMask "অটো-লোড শেষ মাস্ক" 0 \
  {একটি গাছের জানালা খুললে অতি সম্প্রতি ব্যবহৃত মাস্কটি স্বয়ংক্রিয়ভাবে খুলুন}
menuText b TreeOptTraining "প্রশিক্ষণ" 0 {ট্রি ট্রেনিং মোড চালু/বন্ধ করুন}
menuText b TreeOptDepth "গভীরতা সরান" 0 {গাছে প্রদর্শিত অর্ধেক চালের সংখ্যা (1-4)}
menuText b TreeOptAutosave "অটো-সেভ ক্যাশে ফাইল" 0 \
  {ট্রি উইন্ডো বন্ধ করার সময় ক্যাশে ফাইলটি স্বয়ংক্রিয়ভাবে সংরক্ষণ করুন}
menuText b TreeHelp "সাহায্য" 0
menuText b TreeHelpTree "গাছ সাহায্য" 0
menuText b TreeHelpIndex "সাহায্য সূচক" 0
menuText b TreeFindGames "টীকা সহ গেম খুঁজুন" 0 {যেসব খেলায় এই চালটি টীকা সহ খেলা হয়েছিল তার তালিকা তৈরি করুন}
translate b SaveCache {ক্যাশে সংরক্ষণ করুন}
translate b Training {প্রশিক্ষণ}
translate b PlayFromHere {এখান থেকে খেলুন}
translate b PlayFromHereHelp {ইঞ্জিন উত্তর দেয় যখন হয় সময় বা গভীরতার সীমা প্রথমে পৌঁছে যায়। শূন্য মানে সেই ক্ষেত্রের সীমা নেই।}
translate b PlayFromHereLimit {সময় এবং গভীরতা সীমা সেট করুন}
translate b PlayFromHereBusy {বর্তমান পর্যালোচনা শেষ করুন বা প্রথমে গেমটি শেষ করুন।}
translate b TreeTrainingEndOfLine {লাইনের শেষে পৌঁছে গেছে।}
translate b TreeTrainingMoveNotInBase {এই পদক্ষেপটি ডাটাবেসের মধ্যে নেই।}
translate b LockTree {তালা}
translate b TreeDepth {গাছের গভীরতা (অর্ধেক চাল):}
translate b TreeLocked {তালাবদ্ধ}
translate b TreeTimingSearch {অনুসন্ধান}
translate b TreeTimingStats {পরিসংখ্যান}
translate b TreeBest {সেরা}
translate b TreeBestGames {সেরা গাছ গেম}
translate b TreeFindAnyAnn {যেকোনো টীকা}
translate b TreeFindStalePos {বর্তমান অবস্থানটি টীকাযুক্ত ট্রি অবস্থানের সাথে আর মিলছে না।\nসেটিতে ফিরে যান এবং আবার চেষ্টা করুন।}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate b TreeTitleRow \
  {মুভ(গুলি) ECO ফ্রিকোয়েন্সি স্কোর AvElo Perf avLen AvYear % Draws % Win}
translate b TreeTotal {মোট}
translate b TreeWindowTitle {গাছ}
translate b DoYouWantToSaveFirst {আপনি প্রথমে সংরক্ষণ করতে চান}
translate b AddToMask {মাস্কে যোগ করুন}
translate b RemoveFromMask {মাস্ক থেকে সরান}
translate b AddThisMoveToMask {এই পদক্ষেপটি মাস্কে যুক্ত করুন}
translate b SearchMask {মাস্কে অনুসন্ধান করুন}
translate b DisplayMask {ডিসপ্লে মাস্ক}
translate b Nag {নাগ কোড}
translate b Marker {মার্কার}
translate b Include {অন্তর্ভুক্ত করুন}
translate b Exclude {বাদ দিন}
translate b MainLine {প্রধান লাইন}
translate b Bookmark {বুকমার্ক}
translate b NewLine {নতুন লাইন}
translate b ToBeVerified {যাচাই করতে হবে}
translate b ToTrain {প্রশিক্ষণ দিতে}
translate b Dubious {সন্দেহজনক}
translate b ToRemove {অপসারণ করতে}
translate b NoMarker {কোন মার্কার নেই}
translate b ColorMarker {রঙ}
translate b WhiteMark {সাদা}
translate b GreenMark {সবুজ}
translate b YellowMark {হলুদ}
translate b BlueMark {নীল}
translate b RedMark {লাল}
translate b CommentMove {মন্তব্য সরানো}
translate b CommentPosition {মন্তব্য অবস্থান}
translate b AddMoveToMaskFirst {প্রথমে মাস্কে সরানো যোগ করুন}
translate b OpenAMaskFileFirst {প্রথমে একটি মাস্ক ফাইল খুলুন}
translate b Positions {পদ}
translate b Moves {নড়াচড়া করে}

# Finder window:
menuText b FinderFile "ফাইল" 0
menuText b FinderFileSubdirs "সাবডিরেক্টরিতে দেখুন" 0
menuText b FinderFileClose "ফাইল ফাইন্ডার বন্ধ করুন" 0
menuText b FinderSort "সাজান" 0
menuText b FinderSortType "টাইপ" 0
menuText b FinderSortSize "আকার" 0
menuText b FinderSortMod "পরিবর্তিত" 0
menuText b FinderSortName "নাম" 0
menuText b FinderSortPath "পথ" 0
menuText b FinderTypes "প্রকারভেদ" 0
menuText b FinderTypesScid "Scid ডাটাবেস" 0
menuText b FinderTypesOld "পুরানো-ফরম্যাট Scid ডেটাবেস" 0
menuText b FinderTypesPGN "PGN ফাইল" 0
menuText b FinderTypesEPD "EPD ফাইল" 0
menuText b FinderTypesRep "সংগ্রহশালা ফাইল" 0
menuText b FinderHelp "সাহায্য" 0
menuText b FinderHelpFinder "ফাইল ফাইন্ডার সহায়তা" 0
menuText b FinderHelpIndex "সাহায্য সূচক" 0
translate b FileFinder {ফাইল ফাইন্ডার}
translate b FinderDir {ডিরেক্টরি}
translate b FinderDirs {ডিরেক্টরি}
translate b FinderFiles {ফাইল}
translate b FinderUpDir {আপ}
translate b FinderCtxOpen {খোলা}
translate b FinderCtxBackup {ব্যাকআপ}
translate b FinderCtxCopy {কপি}
translate b FinderCtxMove {সরান}
translate b FinderCtxDelete {মুছে দিন}

# Player finder:
menuText b PListFile "ফাইল" 0
menuText b PListFileUpdate "আপডেট" 0
menuText b PListFileClose "প্লেয়ার ফাইন্ডার বন্ধ করুন" 0
menuText b PListSort "সাজান" 0
menuText b PListSortName "নাম" 0
menuText b PListSortElo "এলো" 0
menuText b PListSortGames "গেমস" 0
menuText b PListSortOldest "প্রাচীনতম" 0
menuText b PListSortNewest "সবথেকে নতুন" 2

# Tournament finder:
menuText b TmtFile "ফাইল" 0
menuText b TmtFileUpdate "আপডেট" 0
menuText b TmtFileClose "টুর্নামেন্ট ফাইন্ডার বন্ধ করুন" 0
menuText b TmtSort "সাজান" 0
menuText b TmtSortDate "তারিখ" 0
menuText b TmtSortPlayers "খেলোয়াড়" 0
menuText b TmtSortGames "গেমস" 0
menuText b TmtSortElo "এলো" 0
menuText b TmtSortSite "সাইট" 0
menuText b TmtSortEvent "ঘটনা" 1
menuText b TmtSortWinner "বিজয়ী" 0
translate b TmtLimit "তালিকা সীমা"
translate b TmtMeanElo "মানে এলো"
translate b TmtNone "কোন ম্যাচিং টুর্নামেন্ট পাওয়া যায়নি."

# Graph windows:
menuText b GraphFile "ফাইল" 0
menuText b GraphFileColor "রঙিন পোস্টস্ক্রিপ্ট হিসাবে সংরক্ষণ করুন..." 8
menuText b GraphFileGrey "গ্রেস্কেল পোস্টস্ক্রিপ্ট হিসাবে সংরক্ষণ করুন..." 8
menuText b GraphFileClose "উইন্ডো বন্ধ করুন" 6
menuText b GraphOptions "অপশন" 0
menuText b GraphOptionsWhite "সাদা" 0
menuText b GraphOptionsBlack "কালো" 0
menuText b GraphOptionsBoth "উভয়" 1
menuText b GraphOptionsPInfo "প্লেয়ার ইনফো প্লেয়ার" 0
menuText b GraphOptionsEloFile "রেটিং ফাইল থেকে Elo" 0
menuText b GraphOptionsEloDB "ডাটাবেস থেকে Elo" 0
translate b GraphFilterTitle "ফিল্টার গ্রাফ: পজিশনে পৌঁছানোর গেমের শতাংশ"
translate b GraphAbsFilterTitle "ফিল্টার গ্রাফ: গেমের ফ্রিকোয়েন্সি"
translate b GraphWinPctTitle "ফিল্টার গ্রাফ: বছর অনুসারে বর্তমান অবস্থানে জয় % (1-0 এবং 0-1)"
translate b ConfigureFilter "বছর, রেটিং এবং মুভের জন্য X-অক্ষ কনফিগার করুন"
translate b FilterEstimate "অনুমান"
translate b TitleFilterGraph "scidCommunity: ফিল্টার গ্রাফ"
translate b WinPct "জয় %"
translate b GraphLine "লাইন চার্ট"
translate b GraphBar "বার চার্ট"
translate b GraphPopup "পপআপ বোর্ড"
translate b PgnVarClose {সমস্ত বৈকল্পিক বন্ধ করুন}
translate b PgnVarOpen {সমস্ত বৈকল্পিক খুলুন}
translate b PgnEvaluate {মূল্যায়ন করুন}
translate b PgnSaveEval {মূল্যায়ন সংরক্ষণ করুন}
translate b PgnOptShort "ছোট (3-লাইন) হেডার"
translate b PgnOptSymbols "প্রতীকী টীকা"
translate b PgnOptIndentC "ইন্ডেন্ট মন্তব্য"
translate b PgnOptIndentV "ইন্ডেন্ট বৈচিত্র"
translate b PgnOptColumn "কলাম শৈলী (প্রতি লাইনে এক মুভ)"
translate b PgnOptSpace "স্থানান্তর নম্বর পরে স্থান"
translate b PgnOptStripMarks "রঙিন স্কোয়ার/তীর কোডগুলি বের করুন"
translate b PgnOptBoldMainLine "মেইন লাইন মুভের জন্য বোল্ড টেক্সট ব্যবহার করুন"
translate b PgnOptCenter "কেন্দ্র বর্তমান সরানো"

# Analysis window:
translate b AddAllVariations {সমস্ত বৈচিত্র যোগ করুন}
translate b AddMove {সরান যোগ করুন}
translate b RemoveMove {সরান সরান}
translate b Annotate {টীকা}
translate b FinishGame {খেলা শেষ করুন}
translate b StartEngine {ইঞ্জিন চালু করুন}
translate b LockEngine {বর্তমান অবস্থানে ইঞ্জিন লক করুন}
translate b AnalysisCommand {বিশ্লেষণ কমান্ড}
translate b PreviousChoices {পূর্ববর্তী পছন্দ}
translate b AnnotateTime {সেকেন্ডে প্রতি মুভ করার সময়।}
translate b AnnotateAll {উভয় পক্ষের দ্বারা পদক্ষেপের জন্য}
translate b AnnotateWhite {শুধুমাত্র সাদা চাল জন্য}
translate b AnnotateBlack {শুধুমাত্র কালো চাল জন্য}
translate b AnnotateBlundersOnlyScoreChange {বিশ্লেষণ ভুল রিপোর্ট করে, স্কোর পরিবর্তন থেকে/তে:}
translate b LowPriority {কম সিপিইউ অগ্রাধিকার}
translate b ConfigureInformant {তথ্যমূলক মান}
translate b Informant!? {আকর্ষণীয় পদক্ষেপ}
translate b Informant? {দরিদ্র পদক্ষেপ}
translate b Informant?? {ব্লন্ডার}
translate b Informant?! {সন্দেহজনক পদক্ষেপ}
translate b Informant+= {সাদা একটি সামান্য সুবিধা আছে}
translate b Informant+/- {সাদা একটি স্পষ্ট সুবিধা আছে}
translate b Informant+- {সাদা একটি নিষ্পত্তিমূলক সুবিধা আছে}
translate b Informant+-- {সাদা একটি নিষ্পেষণ সুবিধা আছে}
translate b AnalysisAutoCommentTooltip {পুরো গেমের জন্য AI ধারাভাষ্য তৈরি করুন}
translate b MoveLabelBest {সেরা}
translate b MoveLabelExcellent {চমৎকার}
translate b MoveLabelGood {ভালো}
translate b MoveLabelInaccuracy {অযথার্থতা}
translate b MoveLabelMistake {ভুল}
translate b MoveLabelBlunder {গুরুতর ভুল}
translate b MoveLabelBrilliant {অসাধারণ}
translate b MoveLabelGreat {খুব ভালো}
translate b MoveLabelMiss {সুযোগ হাতছাড়া}
translate b MoveLabelForced {বাধ্যতামূলক}
translate b MoveLabelBook {তত্ত্ব}
translate b GameComment {খেলা মন্তব্য}
translate b GameCommentTooltip {টীকাযুক্ত পদক্ষেপের জন্য গেম স্ক্যান করুন এবং এআই সারাংশ তৈরি করুন}
translate b ReviewGameButton {খেলার পর্যালোচনা}
translate b ReviewGameButtonTooltip {বর্তমান লাইনের প্রতিটি চাল পর্যালোচনা করে লেবেল দিন}
translate b ReviewMoveButton {চালের মন্তব্য}
translate b ReviewMoveButtonTooltip {এখান থেকে খেলা চালটি লেবেল করুন ও লিখুন}
translate b ReviewSettings {পর্যালোচনার সেটিংস}
translate b ReviewSettingsTooltip {Configure the review settings}
translate b ToolsWhatThreat {হুমকি কী?}
translate b ToolsWhatThreatTooltip {ইঞ্জিনকে জিজ্ঞাসা করুন চালের পালা যে পক্ষ, সে কী হুমকি দিচ্ছে}
translate b WhatThreatRunning {হুমকি বিশ্লেষণ ইতিমধ্যে চলছে।}
translate b WhatThreatNoEngine {কোনো ইঞ্জিন কনফিগার করা নেই। সরঞ্জাম -> ইঞ্জিন তালিকা থেকে একটি বেছে নিন, অথবা আগে একটি ইঞ্জিন উইন্ডো খুলুন।}
translate b WhatThreatNoPosition {দেখার মতো কোনো অবস্থান নেই।}
translate b WhatThreatNoMove {এখানে মন্তব্য করার মতো কোনো চাল নেই। আগে খেলার কোনো চালে যান।}
translate b WhatThreatFailed {হুমকি বিশ্লেষণ চালানো যায়নি: %s}
translate b WhatThreatNothingForcing {%s-এর এখানে বাধ্যকর কিছু নেই: কোনো চাল দ্রব্য জেতে না বা চেক দেয় না।}
translate b ReviewVerifier {যাচাইকরণ ইঞ্জিন}
translate b ReviewVerifierOff {বন্ধ (কোনো যাচাই নেই)}
translate b ReviewVarLines {যে ভ্যারিয়েশনগুলো লিখতে হবে}
translate b ReviewVarCp {ভ্যারিয়েশনের ব্যবধান (cp)}
translate b ReviewReplaceMarks {পরস্পরবিরোধী চিহ্ন এবং মূল্যায়ন প্রতিস্থাপন করুন}
translate b ReviewLabelsTab {লেবেল}
translate b ReviewLabelsIntro {গেমের মুভ কমেন্টে রিভিউ কোন শব্দ লিখবে তা বেছে নেয় (গেম রিভিউ, ব্যাচের টীকা এবং মুভ কমেন্ট একইভাবে); [%eval …] সবসময় লেখা হয়; বোর্ডের চিহ্নগুলি এই বাক্সগুলির দ্বারা পরিবর্তিত হয় না।}
translate b ReviewLabelDescBest {শীর্ষ পদক্ষেপ, ইঞ্জিনের প্রথম পছন্দ}
translate b ReviewLabelDescExcellent {একটি স্লিপ, 2% এর কম জয়ের সুযোগ হারিয়েছে}
translate b ReviewLabelDescGood {একটি স্লিপ, 2-5% জয়ের সুযোগ হারিয়েছে}
translate b ReviewLabelDescInaccuracy {একটি ত্রুটি, 5-10% জয়ের সুযোগ হারিয়েছে}
translate b ReviewLabelDescMistake {একটি ত্রুটি, 10-20% জয়ের সুযোগ হারিয়েছে}
translate b ReviewLabelDescBlunder {একটি ত্রুটি, 20% বা তার বেশি জয়ের সুযোগ হারিয়েছে}
translate b ReviewLabelDescBrilliant {একটি ভাল ত্যাগ, শীর্ষ পদক্ষেপ এবং ইতিমধ্যে জয়ী না}
translate b ReviewLabelDescGreat {একমাত্র পদক্ষেপ, গেমটি রাখে বা হারানো অবস্থান সংরক্ষণ করে}
translate b ReviewLabelDescMiss {একটি বিজয়ী সুবিধা দূরে নিক্ষিপ্ত}
translate b ReviewLabelDescForced {একমাত্র আইনি পদক্ষেপ, অন্য কোন পদক্ষেপ খেলার যোগ্য}
translate b ReviewLabelDescBook {একটি বই সরানো, খোলার বই অনুসরণ করে}
translate b ReviewMoveWait {পর্যালোচনার গভীরতার জন্য অপেক্ষা করুন}
translate b ReviewMovetime {সময়সীমা (ms)}
translate b ReviewCloudAdopted {%s from the cloud}
translate b ReviewCloudEval {Cloud pre-pass}
translate b ReviewEstimatedRating {প্রদর্শন রেটিং (এই খেলা থেকে)}
translate b ReviewOpeningMoves {ওপেনিং চলন}
translate b ReviewFromPreset {%s (ইঞ্জিন প্রিসেট থেকে)}
translate b ReviewProgress {অবস্থান %s / %s পর্যালোচনা করা হচ্ছে}
translate b ReviewWaitForDepth {গভীরতা %s-এর জন্য অপেক্ষা}
translate b ReviewFailed {পর্যালোচনা ব্যর্থ: %s}
translate b ReviewCoach {কোচের লেখা}
translate b ReviewCoachProgress {%s / %s চিহ্নিত · লেখা %s / %s}
translate b ReviewCoachStreamWaiting {উত্তরের জন্য অপেক্ষা করছি...}
translate b ReviewWriting {পর্যালোচনা লেখা হচ্ছে...}
translate b ReviewCoachSettings {কোচ সেটিংস...}
translate b ReviewTab {পর্যালোচনা}
translate b ReviewCoachTab {কোচ}
translate b CoachRequestCeilingLabel {মোট সময়সীমা (সেকেন্ড):}
translate b CoachRequestCeilingHint {পুরো অনুরোধটি এতদিন পরে বন্ধ হয়ে যায়, এমনকি এটি এখনও উত্তর দিচ্ছে। কোন সীমা একটি ধীর মডেল শেষ করতে দেয় যত দীর্ঘ এটি প্রয়োজন.}
translate b CoachCeilingNoLimit {কোন সীমা নেই}
translate b CoachIdleTimeoutLabel {(মিনিট) কোন উত্তর না দেওয়ার পরে ছেড়ে দিন:}
translate b CoachIdleTimeoutHint {যদি এই অনেক মিনিটের জন্য কোনও ডেটা না আসে তবে অনুরোধটি বন্ধ করে আবার চেষ্টা করা হয় (0 এটি বন্ধ করে)। উপরের মোট সময়সীমা এখনও একটি উত্তর যে এখনও আসছে তা থামাতে পারে।}
translate b CoachEffortLabel {যুক্তির প্রচেষ্টা:}
translate b CoachEffortOllamaHint {এই মডেলের জন্য ওল্লামার চিন্তাধারা।}
translate b CoachEffortOllamaUnreadHint {মডেলের চিন্তা নিয়ন্ত্রণ পড়া যাবে না; সত্য বা মিথ্যা ওল্লামার থিঙ্ক সেটিং হিসাবে পাঠানো হয়।}
translate b CoachEffortOpenAIHint {এই মডেলের জন্য এই এন্ডপয়েন্ট গ্রহণ করা মান। এটি গ্রহণ করে না এমন একটি মান অনুরোধ ব্যর্থ করতে পারে।}
translate b CoachEffortOpenAIUnknownHint {এই শেষ বিন্দু তার যুক্তির মাত্রার বিজ্ঞাপন দেয় না; এগুলি সাধারণ নাম, গ্যারান্টিযুক্ত তালিকা নয়।}
translate b CoachEffortPGSHint {যুক্তি_প্রচেষ্টা হিসেবে পাঠানো হয়েছে। মডেল ডিফল্ট কিছুই পাঠায় না; মডেলটি যেখানে সমর্থন করে সেখানে কেউ চিন্তা বন্ধ করে না এবং উচ্চ স্তরগুলি আরও চিন্তা করার জন্য জিজ্ঞাসা করে।}
translate b CoachEffortPGSThinkOff {এই মডেলের জন্য নথিভুক্ত: এটি ডিফল্টরূপে মনে হয় না; চিন্তা চালু করতে উচ্চ বা সর্বোচ্চ বেছে নিন।}
translate b CoachEffortPGSThinkOn {এই মডেলের জন্য নথিভুক্ত: এটি ডিফল্টভাবে চিন্তা করে; দ্রুত, সরাসরি উত্তরের জন্য কোনোটি বেছে নেবেন না।}
translate b CoachThinkingLevelLabel {চিন্তার স্তর:}
translate b CoachThinkingBudgetLabel {চিন্তা বাজেট:}
translate b CoachEffortGeminiLevelHint {উত্তর দেওয়ার আগে মডেল কতটা ভাবতে পারে।}
translate b CoachEffortGeminiBudgetHint {টোকেনগুলি মডেলটি চিন্তা করতে ব্যয় করতে পারে, বা মডেলটি যেখানে অনুমতি দেয় সেখানে চিন্তা বন্ধ করতে 0।}
translate b CoachEffortDeepSeekHint {এই অনুরোধের জন্য ডিপসিকের যুক্তিযুক্ত প্রচেষ্টা।}
translate b CoachModelsLoading {মডেল লোড হচ্ছে...}
translate b CoachModelsNeedKey {মডেল তালিকা লোড করতে প্রথমে একটি API কী লিখুন।}
translate b CoachModelsNeedEndpoint {মডেল তালিকা লোড করতে প্রথমে একটি শেষ পয়েন্ট লিখুন।}
translate b CoachModelsFailed {থেকে মডেল তালিকা লোড করা যায়নি}
translate b CoachPresetLabel {প্রিসেট:}
translate b CoachPresetSaveAs {হিসাবে সংরক্ষণ করুন...}
translate b CoachPresetUpdate {আপডেট}
translate b CoachPresetDelete {মুছে দিন}
translate b CoachPresetName {পূর্বনির্ধারিত নাম:}
translate b CoachPresetSaveTitle {প্রিসেট সংরক্ষণ করুন}
translate b ReviewCoachNoModel {কোচের লেখা চালু আছে, কিন্তু কোনো মডেল কনফিগার করা হয়নি। পর্যালোচনা সেটিংস খুলুন এবং সরবরাহকারী ও মডেল বেছে নিতে Coach ট্যাব বেছে নিন।}
translate b ReviewCoachKept {পর্যালোচনা বাতিল: %s / %s কোচের নোট রাখা হয়েছে।}
translate b ReviewCoachFailed {কোচ গদ্য: %s %s উত্তর ব্যর্থ হয়েছে; %s গদ্য নিয়ে ফিরে এসেছিল। প্রথম ব্যর্থতা ছিল: %s}
translate b ReviewCoachDiscarded {পর্যালোচনা সম্পন্ন, কিন্তু কোচের লেখা বাদ দেওয়া হয়েছে: মডেল লেখার সময় অন্য একটি খেলা খোলা হয়েছিল।}
translate b ReviewCoachSummaryLabel {সারাংশ}
translate b ReviewCoachLevelLabel {স্তর}
translate b ReviewCoachOpeningLabel {খোলা হচ্ছে}
translate b ReviewCoachOpeningPhase {উদ্বোধনী পর্ব}
translate b ReviewCoachMiddlegamePhase {মধ্য খেলার পর্ব}
translate b ReviewCoachEndgamePhase {খেলার শেষ পর্ব}
translate b ReviewCoachPhase {মুভ %d-%d - সঠিকতা W %.1f%% B %.1f%%, ACPL W %d B %d।}
translate b ReviewReportMarker {খেলা পর্যালোচনা}
translate b ReviewReportSide {%s: %s%% নির্ভুলতা, ACPL %d}
translate b ReviewReportKeyMoments {গুরুত্বপূর্ণ মুহূর্ত: %s}
translate b ReviewReportPhases {পর্যায়: %s}
translate b ReviewReportPhase {%s সরানো %d-%d (%s %.1f / %s %.1f)}
translate b ReviewReportOpening {খোলা}
translate b ReviewReportMiddlegame {মধ্য খেলা}
translate b ReviewReportEndgame {শেষ খেলা}
translate b TimeMs {সময়(ms)}


# Book window
translate b Book {বই}
translate b OtherBookMoves {প্রতিপক্ষের বই}
translate b OtherBookMovesTooltip {প্রতিপক্ষের একটি উত্তর আছে যা চালনা}
translate b Alphabetical {বর্ণানুক্রমিক}
translate b BookCount {বই}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate b ObrBookMove {সরান}
translate b ObrBookGames {গেমস}
translate b ObrBookFrequency {ফ্রিকোয়েন্সি}
translate b ObrBookScore {স্কোর}
translate b ObrBookWDB {W/D/B%}
translate b ObrBookElo {এলো}
translate b ObrBookPerf {পারফ}
translate b ObrBookNoStats {(কোন পরিসংখ্যান নেই)}
translate b ObrBookDetail {%s  %d গেমস (ফ্রিকোয়েন্সি %.1f%%): +%d =%d -%d (সাদা/ড্র/ব্ল্যাক) স্কোর %.1f%%  এলো %s  পারফ %s  রঙ %s  পতাকা 0x%02X}
translate b ObrColourRed {লাল}
translate b ObrColourBlue {নীল}
translate b ObrColourGreen {সবুজ}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate b CtgChooseSource {CTG বই (.ctg) চয়ন করুন: এর .cto এবং .ctb ফাইলগুলি একই ফোল্ডারে থাকতে হবে}
translate b CtgChooseDest {OBR বইটি কোথায় সংরক্ষণ করবেন তা চয়ন করুন (.obr)}
translate b CtgConverting {রূপান্তর}
translate b CtgConvertDone {বই সংরক্ষিত:}

# Configure Engines dialog:
translate b EngineList {ইঞ্জিন কনফিগার করুন}
translate b EngineName {নাম}
translate b EngineCmd {আদেশ}
translate b EngineArgs {পরামিতি}
translate b EngineLimits {সীমা}
translate b EngineLimitsHint {খালি রাখলে কোনো সীমা নেই।}
translate b EngineLimitsInvalid {গভীরতা ১-৫০০ এবং সময়সীমা ১-৩৬০০০০০ মি.সে. হতে হবে; খালি রাখলে কোনো সীমা নেই।}
translate b EngineDir {ডিরেক্টরি}
translate b EngineElo {এলো}
translate b EngineTime {তারিখ}
translate b EngineNew {নতুন}
translate b EngineEdit {সম্পাদনা করুন}
translate b EngineRequired {গাঢ় ক্ষেত্র প্রয়োজন; অন্যরা ঐচ্ছিক}
translate b EngineNameInUse {%s নামের একটি ইঞ্জিন ইতিমধ্যে আছে। এটিকে %s হিসেবে সংরক্ষণ করবেন?}
translate b EngineProtocol {যোগাযোগ প্রোটোকল}
translate b EngineNotation {পদক্ষেপের স্বরলিপি}
translate b EngineFlipEvaluation {ফ্লিপ মূল্যায়ন দৃষ্টিকোণ}
translate b EngineShowLog {যোগাযোগ লগ দেখান}
translate b EboardGuideReplay {ই-বোর্ড: নির্দেশিত রিপ্লে}
translate b EboardGuideReplayTip {একবার আপনি বোর্ড লাইটগুলি সরানোর পরে, গেমের পরবর্তী পদক্ষেপে যান}
translate b EboardGuidePause {ই-বোর্ড: পরবর্তী পদক্ষেপের আগে বিরাম দিন (সেকেন্ড)}
translate b EboardGuidePauseTip {আপনি একটি পদক্ষেপ করার পরে চিন্তা করার সময়, বোর্ড পরবর্তী একটি আলো আগে}
translate b EboardGuidePauseAnnotated {ই-বোর্ড: টীকাযুক্ত পদক্ষেপে থামুন}
translate b EboardGuidePauseAnnotatedTip {যখন একটি পদক্ষেপে একটি মন্তব্য বা টীকা চিহ্ন (!!, !, !?, ?!, ?, ??), পরবর্তী পদক্ষেপটি আলোকিত করার আগে ফরওয়ার্ডের জন্য অপেক্ষা করুন}
translate b EngineNetworkd {দূরবর্তী সংযোগ গ্রহণ করুন}
translate b EngineSelect {বর্তমান ইঞ্জিন নির্বাচন করুন}
translate b EngineAddLocal {একটি স্থানীয় ইঞ্জিন যোগ করুন}
translate b EngineAddRemote {একটি দূরবর্তী ইঞ্জিন যোগ করুন}
translate b EngineReload {বর্তমান ইঞ্জিন পুনরায় লোড করুন}
translate b EngineClone {বর্তমান ইঞ্জিনের একটি অনুলিপি তৈরি করুন}
translate b EngineDuplicate {অনুলিপি করুন}
translate b EngineDelete {বর্তমান ইঞ্জিন মুছুন}
translate b EngineOpenWindow {ইঞ্জিন উইন্ডো খুলুন}
translate b EngineShortcut {শর্টকাট}
translate b EngineShortcutNone {কোনোটিই নয়}
translate b EngineShortcutWindow {উইন্ডো %s (%s)}
translate b EngineShortcutKeys {শর্টকাট কী}
translate b EngineShortcutKeysHelp {প্রতিটি ইঞ্জিন উইন্ডো শুরু করে এমন কী চয়ন করুন। চেঞ্জ টিপুন..., তারপর আপনি যে কী সমন্বয় চান। অন্য কমান্ড দ্বারা ইতিমধ্যে ব্যবহৃত একটি কী প্রত্যাখ্যান করা হয়েছে।}
translate b EngineShortcutChange {পরিবর্তন...}
translate b EngineShortcutReset {F2 এবং F3 রিসেট করুন}
translate b EngineShortcutPress {ইঞ্জিন উইন্ডো %s-এর জন্য নতুন কী সমন্বয় টিপুন।\nএস্কেপ বাতিল।}
translate b EngineShortcutInUse {কী %s ইতিমধ্যেই অন্য কমান্ড দ্বারা ব্যবহৃত হয়। অন্যটি বেছে নিন।}
translate b EngineShortcutUnsafe {একটি ফাংশন কী বা একটি কী সমন্বয় চয়ন করুন যাতে Ctrl, Alt বা Command অন্তর্ভুক্ত থাকে।}
translate b EngineShortcutReserved {সেই কীটি অপারেটিং সিস্টেম বা টেক্সট এডিটিং দ্বারা সংরক্ষিত। অন্যটি বেছে নিন।}

# PGN window menus:
menuText b PgnFile "ফাইল" 0
menuText b PgnFileCopy "ক্লিপবোর্ডে গেমটি অনুলিপি করুন" 0
menuText b PgnFilePrint "ফাইলে প্রিন্ট করুন..." 0
menuText b PgnFileClose "PGN উইন্ডো বন্ধ করুন" 10
menuText b PgnOpt "প্রদর্শন" 0
menuText b PgnOptColor "কালার ডিসপ্লে" 0
menuText b PgnOptShort "ছোট (3-লাইন) হেডার" 0
menuText b PgnOptSymbols "প্রতীকী টীকা" 1
menuText b PgnOptIndentC "ইন্ডেন্ট মন্তব্য" 0
menuText b PgnOptIndentV "ইন্ডেন্ট বৈচিত্র" 7
menuText b PgnOptColumn "কলাম শৈলী (প্রতি লাইনে এক মুভ)" 1
menuText b PgnOptSpace "স্থানান্তর নম্বর পরে স্থান" 1
menuText b PgnOptStripMarks "রঙিন স্কোয়ার/তীর কোডগুলি বের করুন" 1
menuText b PgnOptBoldMainLine "মেইন লাইন মুভের জন্য বোল্ড টেক্সট ব্যবহার করুন" 4
menuText b PgnOptCenter "কেন্দ্র বর্তমান সরানো" 7
menuText b PgnColor "রং" 0
menuText b PgnColorHeader "হেডার..." 0
menuText b PgnColorAnno "টীকা..." 0
menuText b PgnColorComments "মন্তব্য..." 0
menuText b PgnColorVars "বৈচিত্র..." 0
menuText b PgnColorBackground "পটভূমি..." 0
menuText b PgnColorMain "প্রধান লাইন..." 0
menuText b PgnColorCurrent "বর্তমান সরানো পটভূমি..." 1
menuText b PgnHelp "সাহায্য" 0
menuText b PgnHelpPgn "PGN সাহায্য" 0
menuText b PgnHelpIndex "সূচক" 0
translate b PgnWindowTitle {স্বরলিপি - খেলা %u}

# Notation pane (PGN window) button tooltips:
translate b TBLookupTooltip {লিচেসে টেবিলবেস লুকআপ}
translate b LichessEvalTooltip {বর্তমান অবস্থানের জন্য লিচেস ক্লাউড মূল্যায়ন}
translate b LichessUploadTooltip {Lichess.org এ গেম আপলোড করুন}
translate b ChessComTooltip {Chess.com বিশ্লেষণ বোর্ডে খেলা খুলুন}
translate b ChessDBTooltip {ChessDB.cn এ বর্তমান অবস্থান খুলুন}
translate b LichessOpenExTooltip {বর্তমান অবস্থানের জন্য লিচেস ওপেনিং এক্সপ্লোরার}
translate b LichessMonitorTooltip {লাইভ আপডেটগুলি বিরতি/পুনরায় শুরু করুন}

# Crosstable window menus:
menuText b CrosstabFile "ফাইল" 0
menuText b CrosstabFileText "টেক্সট ফাইলে প্রিন্ট করুন..." 9
menuText b CrosstabFileHtml "HTML ফাইলে প্রিন্ট করুন..." 9
menuText b CrosstabFileClose "ক্রসস্টেবল উইন্ডো বন্ধ করুন" 0
menuText b CrosstabEdit "সম্পাদনা করুন" 0
menuText b CrosstabEditEvent "ঘটনা" 0
menuText b CrosstabEditSite "সাইট" 0
menuText b CrosstabEditDate "তারিখ" 0
menuText b CrosstabOpt "প্রদর্শন" 0
menuText b CrosstabOptAll "অল-প্লে-সব" 0
menuText b CrosstabOptSwiss "সুইস" 0
menuText b CrosstabOptKnockout "নকআউট" 0
menuText b CrosstabOptAuto "অটো" 1
menuText b CrosstabOptAges "বছরের মধ্যে বয়স" 8
menuText b CrosstabOptNats "জাতীয়তা" 0
menuText b CrosstabOptRatings "রেটিং" 0
menuText b CrosstabOptTitles "শিরোনাম" 0
menuText b CrosstabOptBreaks "টাই-ব্রেক স্কোর" 4
menuText b CrosstabOptDeleted "মুছে ফেলা গেমগুলি অন্তর্ভুক্ত করুন" 8
menuText b CrosstabOptColors "রং (শুধুমাত্র সুইস টেবিল)" 0
menuText b CrosstabOptColumnNumbers "সংখ্যাযুক্ত কলাম (শুধুমাত্র সমস্ত-সকল টেবিল)" 2
menuText b CrosstabOptGroup "গ্রুপ স্কোর" 0
menuText b CrosstabSort "সাজান" 0
menuText b CrosstabSortName "নাম" 0
menuText b CrosstabSortRating "রেটিং" 0
menuText b CrosstabSortScore "স্কোর" 0
menuText b CrosstabColor "রঙ" 0
menuText b CrosstabColorPlain "প্লেইন টেক্সট" 0
menuText b CrosstabColorHyper "হাইপারটেক্সট" 0
menuText b CrosstabHelp "সাহায্য" 0
menuText b CrosstabHelpCross "ক্রসস্টেবল সাহায্য" 0
menuText b CrosstabHelpIndex "সাহায্য সূচক" 0
translate b SetFilter {ফিল্টার সেট করুন}
translate b AddToFilter {ফিল্টারে যোগ করুন}
translate b Swiss {সুইস}
translate b Category {শ্রেণী}

# Opening report window menus:
menuText b OprepFile "ফাইল" 0
menuText b OprepFileText "টেক্সট ফাইলে প্রিন্ট করুন..." 9
menuText b OprepFileHtml "HTML ফাইলে প্রিন্ট করুন..." 9
menuText b OprepFileOptions "বিকল্প..." 0
menuText b OprepFileClose "রিপোর্ট উইন্ডো বন্ধ করুন" 0
menuText b OprepFavorites "প্রিয়" 1
menuText b OprepFavoritesAdd "প্রতিবেদন যোগ করুন..." 0
menuText b OprepFavoritesEdit "প্রতিবেদন পছন্দ সম্পাদনা করুন..." 0
menuText b OprepFavoritesGenerate "প্রতিবেদন তৈরি করুন..." 0
menuText b OprepHelp "সাহায্য" 0
menuText b OprepHelpReport "খোলার রিপোর্ট সাহায্য" 0
menuText b OprepHelpIndex "সাহায্য সূচক" 0

# Header search:
translate b HeaderSearch {শিরোনাম অনুসন্ধান}
translate b EndSideToMove {খেলা শেষে সরানোর জন্য পাশ}
translate b GamesWithNoECO {কোন ECO সঙ্গে গেম?}
translate b GameLength {খেলার দৈর্ঘ্য}
translate b FindGamesWith {পতাকা সহ গেম খুঁজুন}
translate b StdStart {অ-মানক শুরু}
translate b Promotions {প্রচার}
translate b Variations {বৈচিত্র}
translate b Annotations {টীকা}
translate b DeleteFlag {পতাকা মুছুন}
translate b WhiteOpFlag {সাদা খোলার}
translate b BlackOpFlag {কালো খোলার}
translate b MiddlegameFlag {মিডলগেম}
translate b EndgameFlag {শেষ খেলা}
translate b NoveltyFlag {অভিনবত্ব}
translate b PawnFlag {প্যান গঠন}
translate b TacticsFlag {কৌশল}
translate b QsideFlag {কুইনসাইড খেলা}
translate b KsideFlag {কিংসাইড খেলা}
translate b BrilliancyFlag {উজ্জ্বলতা}
translate b BlunderFlag {ব্লন্ডার}
translate b UserFlag {ব্যবহারকারী}
translate b PgnContains {PGN তে পাঠ্য রয়েছে}
translate b PgnTag {ট্যাগ}
translate b TagContains {ধারণ করে}
translate b TagValuesTip {এই ট্যাগের সমস্ত মান তালিকাভুক্ত করুন (উদাহরণস্বরূপ, সমস্ত টীকাকারী) এবং প্রতিটির গেমের সংখ্যা}
translate b TagValuesNone {কোনো গেমে "%s" ট্যাগ নেই।}
translate b TagValuesTotal {%1$s নাম, %2$s গেম}
translate b EcoCodesTotal {%1$s কোড, %2$s গেম}
translate b TagValuesWritten {পাঠ্য সহ}
translate b TagValuesReplaceTip {তালিকায় এক বা একাধিক নাম নির্বাচন করুন এবং এটির সাথে তাদের প্রতিস্থাপন করুন}
translate b TagValuesConfirm {%2$s গেমের ট্যাগ "%1$s" পরিবর্তন করে "%3$s" করবেন?}
translate b Variant {বৈকল্পিক}
translate b Annotator {টীকাকার}
translate b Cmnts {শুধুমাত্র টীকা খেলা}

# Game list window:
translate b GlistNumber {সংখ্যা}
translate b GlistWhite {সাদা}
translate b GlistBlack {কালো}
translate b GlistWElo {W-Elo}
translate b GlistBElo {বি-এলো}
translate b GlistEvent {ঘটনা}
translate b GlistSite {সাইট}
translate b GlistRound {গোলাকার}
translate b GlistDate {তারিখ}
translate b GlistYear {বছর}
translate b GlistEDate {ইভেন্ট তারিখ}
translate b GlistResult {ফলাফল}
translate b GlistLength {দৈর্ঘ্য}
translate b GlistCountry {দেশ}
translate b GlistECO {ইসিও}
translate b GlistOpening {খোলা হচ্ছে}
translate b GlistEndMaterial {শেষ উপাদান}
translate b GlistDeleted {মুছে ফেলা হয়েছে}
translate b GlistFlags {পতাকা}
translate b GlistVars {বৈচিত্র}
translate b GlistComments {মন্তব্য}
translate b GlistAnnos {টীকা}
translate b GlistStart {শুরু করুন}
translate b GlistGameNumber {গেম নম্বর}
translate b GlistAverageElo {গড় Elo}
translate b GlistRating {রেটিং}
translate b GlistFindText {পাঠ্য খুঁজুন}
translate b GlistMoveField {সরান}
translate b GlistEditField {কনফিগার করুন}
translate b GlistAddField {যোগ করুন}
translate b GlistDeleteField {সরান}
translate b GlistWidth {প্রস্থ}
translate b GlistAlign {সারিবদ্ধ}
translate b GlistAlignL {সারিবদ্ধ: বাম}
translate b GlistAlignR {সারিবদ্ধ: ডান}
translate b GlistAlignC {সারিবদ্ধ: কেন্দ্র}
translate b GlistColor {রঙ}
translate b GlistSep {বিভাজক}
translate b GlistCurrentSep {--বর্তমান --}
translate b GlistNewSort {নতুন}
translate b GlistAddToSort {যোগ করুন}

# base sorting
translate b GsortSort {সাজান...}
translate b GsortDate {তারিখ}
translate b GsortYear {বছর}
translate b GsortEvent {ঘটনা}
translate b GsortSite {সাইট}
translate b GsortRound {গোলাকার}
translate b GsortWhiteName {সাদা নাম}
translate b GsortBlackName {কালো নাম}
translate b GsortECO {ইসিও}
translate b GsortResult {ফলাফল}
translate b GsortMoveCount {গণনা সরান}
translate b GsortAverageElo {গড় Elo}
translate b GsortCountry {দেশ}
translate b GsortDeleted {মুছে ফেলা হয়েছে}
translate b GsortEventDate {ইভেন্টের তারিখ}
translate b GsortWhiteElo {সাদা ইলো}
translate b GsortBlackElo {কালো ইলো}
translate b GsortComments {মন্তব্য}
translate b GsortVariations {বৈচিত্র}
translate b GsortNAGs {এনএজি}
translate b GsortAscending {আরোহী}
translate b GsortDescending {অবরোহী}
translate b GsortAdd {যোগ করুন}
translate b GsortStore {দোকান}
translate b GsortLoad {লোড}

# menu shown with right mouse button down on game list.
translate b GlistRemoveSelectedFromFilter {ফিল্টার থেকে নির্বাচিত গেমগুলি সরান}
translate b GlistExportSelected {নির্বাচিত গেম রপ্তানি করুন...}
translate b GlistRemoveThisGameFromFilter  {ফিল্টার থেকে এই গেমটি সরান}
translate b GlistRemoveGameAndAboveFromFilter  {ফিল্টার থেকে গেম (এবং এর উপরে সব) সরান}
translate b GlistRemoveGameAndBelowFromFilter  {ফিল্টার থেকে গেম (এবং এর নীচের সমস্ত) সরান}
translate b GlistDeleteGame {(আন)এই গেমটি মুছুন}
translate b GlistDeleteAllGames {ফিল্টারে থাকা সমস্ত গেম মুছুন}
translate b GlistUndeleteAllGames {ফিল্টারে থাকা সমস্ত গেম মুছে ফেলুন}
translate b GlistMergeGameInBase {গেমটি একত্রিত করুন}

# Maintenance window:
translate b DatabaseName {ডাটাবেসের নাম:}
translate b TypeIcon {টাইপ আইকন:}
translate b NumOfGames {গেম:}
translate b NumDeletedGames {মুছে ফেলা গেম:}
translate b NumFilterGames {ফিল্টারে গেম:}
translate b YearRange {বছরের পরিসীমা:}
translate b RatingRange {রেটিং পরিসীমা:}
translate b Description {বর্ণনা}
translate b Flag {পতাকা}
translate b CustomFlags {কাস্টম পতাকা}
translate b DeleteCurrent {বর্তমান গেম মুছুন}
translate b DeleteFilter {ফিল্টার গেম মুছুন}
translate b DeleteAll {সমস্ত গেম মুছুন}
translate b UndeleteCurrent {বর্তমান গেমটি মুছে ফেলুন}
translate b UndeleteFilter {ফিল্টার গেমগুলি মুছে ফেলুন}
translate b UndeleteAll {সমস্ত গেম মুছে ফেলুন}
translate b DeleteTwins {টুইন গেম মুছুন}
translate b MarkCurrent {বর্তমান খেলা চিহ্নিত করুন}
translate b MarkFilter {ফিল্টার গেম চিহ্নিত করুন}
translate b MarkAll {সমস্ত গেম চিহ্নিত করুন}
translate b UnmarkCurrent {বর্তমান গেমটি চিহ্নমুক্ত করুন}
translate b UnmarkFilter {ফিল্টার গেমগুলি চিহ্নমুক্ত করুন}
translate b UnmarkAll {সমস্ত গেম চিহ্নমুক্ত করুন}
translate b Spellchecking {বানান-পরীক্ষা}
translate b Players {খেলোয়াড়}
translate b Events {ঘটনা}
translate b Sites {সাইট}
translate b Rounds {বৃত্তাকার}
translate b DatabaseOps {ডাটাবেস অপারেশন}
translate b ReclassifyGames {ECO-শ্রেণীবদ্ধ গেম}
translate b CompactDatabase {কমপ্যাক্ট ডাটাবেস}
translate b SortDatabase {ডাটাবেস সাজান}
translate b AddEloRatings {Elo রেটিং যোগ করুন}
translate b AutoloadGame {অটোলোড গেম নম্বর}
translate b StripTags {স্ট্রিপ PGN ট্যাগ}
translate b StripTag {স্ট্রিপ ট্যাগ}
translate b Cleaner {ক্লিনার}
translate b CleanerHelp {Scid ক্লিনার বর্তমান ডাটাবেসে নীচের তালিকা থেকে আপনার নির্বাচন করা সমস্ত রক্ষণাবেক্ষণের কাজ সম্পাদন করবে।
আপনি যদি এই ফাংশনগুলি নির্বাচন করেন তবে ECO শ্রেণীবিভাগের বর্তমান সেটিংস এবং টুইন ডিলিট ডায়ালগগুলি প্রযোজ্য হবে৷}
translate b CleanerConfirm {একবার ক্লিনার রক্ষণাবেক্ষণ শুরু হলে, এটি বাধা দেওয়া যাবে না!

আপনার নির্বাচিত ফাংশন এবং তাদের বর্তমান সেটিংসের উপর নির্ভর করে এটি একটি বড় ডাটাবেসে দীর্ঘ সময় নিতে পারে।

আপনি কি আপনার নির্বাচিত রক্ষণাবেক্ষণ ফাংশনগুলি শুরু করার বিষয়ে নিশ্চিত?}
# Twinchecker
translate b TwinCheckUndelete {উল্টানো; "u" উভয়ই মুছে ফেলে)}
translate b TwinCheckprevPair {আগের জুটি}
translate b TwinChecknextPair {পরের জুটি}
translate b TwinChecker {scidCommunity: টুইন গেম চেকার}
translate b TwinCheckTournament {টুর্নামেন্টে খেলা:}
translate b TwinCheckNoTwin {যমজ নেই}
translate b TwinCheckNoTwinfound {এই গেমটির জন্য কোন যমজ শনাক্ত করা হয়নি৷\nএই উইন্ডোটি ব্যবহার করে যমজ দেখান না, আপনাকে প্রথমে "যমজ গেম মুছুন..." ফাংশন ব্যবহার করতে হবে৷}
translate b TwinCheckTag {ট্যাগ শেয়ার করুন...}
translate b TwinCheckFound1 {Scid $result টুইন গেম খুঁজে পেয়েছে}
translate b TwinCheckFound2 {এবং তাদের মুছে ফেলা পতাকা সেট}
translate b TwinCheckNoDelete {মুছে ফেলার জন্য এই ডাটাবেসে কোন গেম নেই।}
translate b TwinCriteria1 {যমজ গেমগুলি খোঁজার জন্য আপনার সেটিংস সম্ভবত যমজ হিসাবে চিহ্নিত হওয়ার জন্য অনুরূপ চাল সহ নন-টুইন গেমগুলির কারণ হতে পারে৷}
translate b TwinCriteria2 {এটি সুপারিশ করা হয় যে আপনি যদি "একই চাল" এর জন্য "না" নির্বাচন করেন, তাহলে রং, ইভেন্ট, সাইট, রাউন্ড, বছর এবং মাসের সেটিংসের জন্য আপনাকে "হ্যাঁ" নির্বাচন করা উচিত।\nআপনি কি যাইহোক যমজ সন্তানকে চালিয়ে যেতে এবং মুছতে চান?}
translate b TwinCriteria3 {এটি বাঞ্ছনীয় যে আপনি "একই সাইট", "একই রাউন্ড" এবং "একই বছর" সেটিংসের অন্তত দুটির জন্য "হ্যাঁ" নির্দিষ্ট করুন৷\nআপনি কি যাইহোক যমজ সন্তানকে চালিয়ে যেতে এবং মুছতে চান?}
translate b TwinCriteriaConfirm {scidCommunity: টুইন সেটিংস নিশ্চিত করুন}
translate b TwinChangeTag "নিম্নলিখিত গেম ট্যাগ পরিবর্তন করুন:\n\n"
translate b AllocRatingDescription "এই কমান্ডটি এই ডাটাবেসের গেমগুলিতে Elo রেটিং যোগ করতে বর্তমান বানান পরীক্ষা ফাইল ব্যবহার করবে। যেখানেই একজন খেলোয়াড়ের বর্তমান রেটিং নেই কিন্তু খেলার সময় তার রেটিং বানান পরীক্ষা ফাইলে তালিকাভুক্ত করা হয়েছে, সেই রেটিং যোগ করা হবে।"
translate b RatingOverride "বিদ্যমান নন-জিরো রেটিং ওভাররাইট করুন"
translate b AddRatings "এতে রেটিং যোগ করুন:"
translate b AddedRatings {Scid $g গেমগুলিতে $r Elo রেটিং যোগ করেছে।}

#Bookmark editor
translate b NewSubmenu "নতুন সাবমেনু"

# Comment editor:
translate b AnnotationSymbols  {টীকা চিহ্ন:}
translate b NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate b Comment {মন্তব্য:}
translate b Format {বিন্যাস}
translate b Bold {সাহসী}
translate b Italic {তির্যক}
translate b Underline {আন্ডারলাইন করুন}
translate b TextColor {পাঠ্যের রঙ...}
translate b CommentDefaultColor {ডিফল্ট মন্তব্য রঙ...}
translate b CommentFont {হরফ...}
translate b RemoveFormatting {বিন্যাস সরান}
translate b Family {পরিবার}
translate b Size {আকার}
translate b FontSizeWarning {হরফের আকার অবশ্যই একটি ধনাত্মক পূর্ণসংখ্যা হতে হবে।}
translate b Green {সবুজ}
translate b Blue {নীল}
translate b Red {লাল}
translate b Brown {বাদামী}
translate b CustomColor {কাস্টম রঙ...}
translate b InsertMark {চিহ্ন ঢোকান}
translate b InsertMarkHelp {চিহ্ন সন্নিবেশ/মুছে ফেলুন: রঙ, প্রকার, বর্গ নির্বাচন করুন।
তীর ঢোকান/সরান: দুটি বর্গক্ষেত্রে ডান-ক্লিক করুন।}

# Nag buttons in comment editor:
translate b GoodMove {ভাল পদক্ষেপ}
translate b PoorMove {দরিদ্র পদক্ষেপ}
translate b ExcellentMove {চমৎকার পদক্ষেপ}
translate b Blunder {ব্লন্ডার}
translate b InterestingMove {আকর্ষণীয় পদক্ষেপ}
translate b DubiousMove {সন্দেহজনক পদক্ষেপ}
translate b WhiteDecisiveAdvantage {সাদা একটি নিষ্পত্তিমূলক সুবিধা আছে}
translate b BlackDecisiveAdvantage {কালো একটি নিষ্পত্তিমূলক সুবিধা আছে}
translate b WhiteClearAdvantage {সাদা একটি স্পষ্ট সুবিধা আছে}
translate b BlackClearAdvantage {কালো একটি স্পষ্ট সুবিধা আছে}
translate b WhiteSlightAdvantage {সাদা একটি সামান্য সুবিধা আছে}
translate b BlackSlightAdvantage {কালো একটি সামান্য সুবিধা আছে}
translate b WhiteCrushing {সাদা একটি নিষ্পেষণ সুবিধা আছে}
translate b BlackCrushing {কালো একটি নিষ্পেষণ সুবিধা আছে}
translate b Equality {সমতা}
translate b Unclear {অস্পষ্ট}
translate b Diagram {ডায়াগ্রাম}
translate b OnlyMove {শুধু সরানো}
translate b ActiveEquality {সমান সম্ভাবনা, সক্রিয় অবস্থান}
translate b WhiteInitiative {শুভ্র উদ্যোগ আছে}
translate b BlackInitiative {কালোর উদ্যোগ আছে}
translate b WhiteAttack {সাদা আক্রমণ করেছে}
translate b BlackAttack {কালো আক্রমণ করেছে}
translate b BetterIs {আরও ভালো হয়}
translate b WorseMove {আরও খারাপ পদক্ষেপ}
translate b EquivalentMove {সমতুল্য পদক্ষেপ}

# Board search:
translate b BoardSearch {বোর্ড অনুসন্ধান}
translate b FilterOperation {বর্তমান ফিল্টার অপারেশন:}
translate b SearchAllOpenDatabases {সমস্ত খোলা ডাটাবেস}
translate b SearchAllSkipped {একটি ত্রুটি পরে অনুসন্ধান বন্ধ. %d খোলা ডাটাবেস(গুলি) অনুসন্ধান করা হয়নি।}

# Choosing the databases a search runs on:
translate b SelectDatabases {ডাটাবেস}
translate b DBSelectTitle {অনুসন্ধান করার জন্য ডাটাবেস}
translate b SelectDBPreset {পূর্বনির্ধারিত:}
translate b DBColumnName {নাম}
translate b DBColumnStatus {স্ট্যাটাস}
translate b DBColumnGames {গেমস}
translate b DBColumnMemory {স্মৃতি}
translate b DBColumnFile {ফাইল}
translate b DBColumnFolder {ফোল্ডার}
translate b DBStatusOpen {খুলুন #%s}
translate b DBStatusClosed {খোলা নেই}
translate b DBSelectNone {কোন ডাটাবেস নির্বাচন করা হয়নি}
translate b DBSelectOne {%s (ডাটাবেস %s)}
translate b DBSelectOneClosed {%s (খোলা নয়)}
translate b DBSelectMany {%s ডেটাবেস — %s খোলা নেই}
translate b DBSelectPicked {%s নির্বাচিত — %s খোলা নেই৷}
translate b DBSelectSearchMany {%s ডেটাবেসের ফিল্টার অনুসন্ধান করা হচ্ছে।}
translate b DBSelectFailedOpen {%s ডেটাবেস(গুলি) খোলা যায়নি এবং অনুসন্ধান করা হয়নি: %s}
translate b DBSelectSets {ভিউ}
translate b DBSelectSetsHint {একটি ভিউ বিভিন্ন ডাটাবেসের উপর একটি অনুসন্ধানের ফলাফল দেখায়। এটি পরিমার্জিত করার জন্য এটির ভিতরে আবার অনুসন্ধান করুন।}
translate b DBSelectSet {দেখুন}
translate b DBSelectSetUse {এই দৃশ্য অনুসন্ধান করুন}
translate b DBSelectSetClose {ক্লোজ ভিউ}
translate b MergedListTitle {একত্রিত খেলা}
translate b MergedViewTitle {দেখুন %s}
translate b MergedPrev {তৃতীয় পাতা}
translate b MergedNext {পরবর্তী পৃষ্ঠা}
translate b MergedStatus {%s ডাটাবেস, %s গেমস; দেখাচ্ছে %s}
translate b Number {সংখ্যা}
translate b MergedCopyPgn {PGN হিসাবে গেম কপি করুন}
translate b MergedOneList {ডিফল্ট একটি তালিকা}
translate b MergedDatabases {ডাটাবেস (%s)}
translate b MergedPagerAuto {স্বয়ংক্রিয় (%s সারি)}
translate b MergedPagerAll {সব খেলা}
translate b MergedPagerCustom {কাম... %s}
translate b MergedPagerCustomAsk {কাস্টম…}
translate b MergedPagerRows {প্রতি পৃষ্ঠা গেম:}
translate b MergedPagerPage {পাতা %s এর %s}
translate b MergedMembersTitle {ডাটাবেস}
translate b MergedMembersAdd {ডাটাবেস যোগ করুন...}
translate b MergedMembersRemove {সরান}
translate b MergedNoSet {এই দৃশ্যটি অনুসন্ধানের ফলাফল নয়, তাই এটি প্রকাশ করার জন্য কোন তথ্যবেস নেই৷}
translate b MergedChainGone {এই দৃশ্যের ফলাফল অনুসন্ধান করা হবে না।}
translate b MergedReplay {অনুসন্ধানগুলি %s এ প্রয়োগ করা হচ্ছে}
translate b MergedStaleDatabase {এই তালিকার একটি ডাটাবেস বন্ধ করা হয়েছে। রিফ্রেশ করতে আবার অনুসন্ধান করুন।}
translate b MergedFlagFailed {%s এর %s গেম পরিবর্তন করা যাবে না: %s}
translate b SearchSetName {দেখুন %s · %s}
translate b DBPresetReplace {এই নামের একটি প্রিসেট বিদ্যমান — সংরক্ষণ এটি প্রতিস্থাপন করে।}
translate b DBPresetHint {নির্বাচিত ডাটাবেস থেকে প্রিফিল করা হয়েছে; একই ডাটাবেসের উপর দ্বিতীয় প্রিসেট সংরক্ষণ করতে নাম সম্পাদনা করুন।}
translate b DBPresetDelete {প্রিসেট "%s" মুছবেন?}
translate b SearchResultGone {যে গেম থেকে এই ফলাফল এসেছে সেটি আর সেই ডাটাবেসে নেই।}
translate b FilterAnd {এবং (ফিল্টার সীমাবদ্ধ)}
translate b FilterOr {বা (ফিল্টারে যোগ করুন)}
translate b FilterIgnore {উপেক্ষা করুন (ফিল্টার রিসেট করুন)}
translate b FilterInvert {উল্টানো}
translate b SearchType {অনুসন্ধানের ধরন:}
translate b SearchBoardExact {সঠিক অবস্থান (একই বর্গক্ষেত্রে সমস্ত টুকরা)}
translate b SearchBoardPawns {প্যানস (একই উপাদান, একই বর্গক্ষেত্রের সমস্ত প্যান)}
translate b SearchBoardFiles {ফাইল (একই উপাদান, একই ফাইলের সব প্যান)}
translate b SearchBoardAny {যে কোন (একই উপাদান, প্যান এবং টুকরা যে কোন জায়গায়)}
translate b SearchInRefDatabase {রেফারেন্স ডাটাবেস অনুসন্ধান করুন}
translate b LookInVars {বৈচিত্র দেখুন}

# Moves search:
translate b MovesSearchHint {SAN ক্রমানুসারে চলে, যেমন e4 e5 Nf3. "?" যে কোনো একক পদক্ষেপের সাথে মেলে।}
translate b LastMoveIsMate {শেষ চাল সাথী}

# Material search:
translate b MaterialSearch {উপাদান অনুসন্ধান}
translate b Material {উপাদান}
translate b Patterns {নিদর্শন}
translate b Zero {শূন্য}
translate b Any {যে কোন}
translate b CurrentBoard {বর্তমান বোর্ড}
translate b CommonEndings {কমন এন্ডিংস}
translate b CommonPatterns {সাধারণ নিদর্শন}
translate b MaterialDiff {উপাদান পার্থক্য}
translate b squares {বর্গক্ষেত্র}
translate b SameColor {একই রঙ}
translate b OppColor {বিপরীত রঙ}
translate b Either {হয়}
translate b MoveNumberRange {নম্বর পরিসীমা সরান}
translate b MatchForAtLeast {অন্তত জন্য ম্যাচ}
translate b HalfMoves {অর্ধেক চাল}

# Common endings in material search:
translate b EndingPawns {প্যান শেষ}
translate b EndingRookVsPawns {রুক বনাম প্যান(গুলি)}
translate b EndingRookPawnVsRook {রুক এবং 1 প্যান বনাম রুক}
translate b EndingRookPawnsVsRook {রুক এবং প্যান(গুলি) বনাম রুক}
translate b EndingRooks {রুক বনাম রুক শেষ}
translate b EndingRooksPassedA {রুক বনাম রুক শেষ হয় একটি পাস করা প্যান দিয়ে}
translate b EndingRooksDouble {ডাবল রুক শেষ}
translate b EndingBishops {বিশপ বনাম বিশপ শেষ}
translate b EndingBishopVsKnight {বিশপ বনাম নাইট শেষ}
translate b EndingKnights {নাইট বনাম নাইট শেষ}
translate b EndingQueens {রানী বনাম রানী শেষ}
translate b EndingQueenPawnVsQueen {রানী এবং 1 প্যান বনাম রানী}
translate b BishopPairVsKnightPair {দুই বিশপ বনাম দুই নাইট মধ্যম খেলা}

# Common patterns in material search:
translate b PatternWhiteIQP {সাদা আইকিউপি}
translate b PatternWhiteIQPBreakE6 {সাদা IQP: d4-d5 বিরতি বনাম e6}
translate b PatternWhiteIQPBreakC6 {সাদা IQP: d4-d5 বিরতি বনাম c6}
translate b PatternBlackIQP {কালো আইকিউপি}
translate b PatternWhiteBlackIQP {সাদা আইকিউপি বনাম কালো আইকিউপি}
translate b PatternCoupleC3D4 {সাদা c3+d4 বিচ্ছিন্ন প্যান দম্পতি}
translate b PatternHangingC5D5 {c5 এবং d5-এ কালো ঝুলন্ত প্যান}
translate b PatternMaroczy {Maroczy Center (c4 এবং e4 এ প্যান সহ)}
translate b PatternRookSacC3 {সি 3 তে রুক স্যাক্রিফাইস}
translate b PatternKc1Kg8 {O-O-O বনাম O-O (Kc1 বনাম Kg8)}
translate b PatternKg1Kc8 {O-O বনাম O-O-O (Kg1 বনাম Kc8)}
translate b PatternLightFian {লাইট-স্কোয়ার ফিয়ানচেটোস (বিশপ-জি২ বনাম বিশপ-বি৭)}
translate b PatternDarkFian {ডার্ক-স্কোয়ার ফিয়ানচেটোস (বিশপ-বি২ বনাম বিশপ-জি৭)}
translate b PatternFourFian {চার ফিয়ানচেটোস (বিশপস অন b2,g2,b7,g7)}

# Game saving:
translate b SaveExtraTagsHint {অতিরিক্ত ট্যাগ: (উদাহরণ বিন্যাস: টীকাকার "আনন্দ, ভি")}
translate b Today {আজ}
translate b ClassifyGame {খেলা শ্রেণীবদ্ধ করুন}

# Setup position:
translate b EmptyBoard {খালি বোর্ড}
translate b InitialBoard {প্রাথমিক বোর্ড}
translate b Chess960Position: {দাবা 960 অবস্থান (0-959):}
translate b SideToMove {পাশ সরানো}
translate b MoveNumber {নম্বর সরান}
translate b Castling {কাসলিং}
translate b EnPassantFile {En Passant ফাইল}
translate b ClearFen {সাফ FEN}
translate b PasteFen {ফেন পেস্ট করুন}

translate b SaveAndContinue {সংরক্ষণ করুন এবং চালিয়ে যান}
translate b DiscardChangesAndContinue {পরিবর্তনগুলি বাতিল করুন এবং চালিয়ে যান}
translate b GoBack {ফিরে যান}

# Replace move dialog:
translate b ReplaceMove {সরান প্রতিস্থাপন}
translate b AddNewVar {নতুন বৈচিত্র যোগ করুন}
translate b NewMainLine {নতুন মেইন লাইন}
translate b ReplaceMoveMessage {একটি সরানো ইতিমধ্যেই এখানে বিদ্যমান.

আপনি এটিকে প্রতিস্থাপন করতে পারেন, এটির পরে সমস্ত চাল বাদ দিয়ে বা একটি নতুন পরিবর্তন হিসাবে আপনার পদক্ষেপ যোগ করতে পারেন৷

(আপনি বিকল্প: মুভস মেনুতে "চালগুলি প্রতিস্থাপন করার আগে জিজ্ঞাসা করুন" বিকল্পটি বন্ধ করে ভবিষ্যতে এই বার্তাটি দেখা এড়াতে পারেন।)}

# Make database read-only dialog:
translate b ReadOnlyDialog {আপনি যদি এই ডাটাবেসটিকে শুধুমাত্র পঠনযোগ্য করে তোলেন, তাহলে কোনো পরিবর্তন অনুমোদিত হবে না।
কোন গেম সংরক্ষণ বা প্রতিস্থাপন করা যাবে না, এবং কোন মুছে ফেলা পতাকা পরিবর্তন করা যাবে না.
কোনো বাছাই বা ECO-শ্রেণীবিভাগের ফলাফল অস্থায়ী হবে।

আপনি সহজেই ডাটাবেসটিকে আবার লেখার যোগ্য করে তুলতে পারেন, এটি বন্ধ এবং পুনরায় খোলার মাধ্যমে।

আপনি কি সত্যিই এই ডাটাবেস শুধুমাত্র পঠন করতে চান?}

# Clear game dialog:
translate b ClearGameDialog {এই খেলা পরিবর্তন করা হয়েছে.

আপনি কি সত্যিই এটিতে করা পরিবর্তনগুলি চালিয়ে যেতে এবং বাতিল করতে চান?}

# Exit dialog:
translate b ExitDialog {আপনি কি সত্যিই Scid প্রস্থান করতে চান?}
translate b ExitUnsaved {নিম্নলিখিত ডাটাবেসে অসংরক্ষিত গেম পরিবর্তন আছে। আপনি এখন প্রস্থান করলে, এই পরিবর্তনগুলি হারিয়ে যাবে।}

# Import window:
translate b PasteCurrentGame {বর্তমান খেলা আটকান}
translate b ImportHelp1 {উপরের ফ্রেমে একটি PGN-ফরম্যাট গেম লিখুন বা পেস্ট করুন।}
translate b ImportHelp2 {গেমটি আমদানি করার সময় যে কোনো ত্রুটি এখানে প্রদর্শিত হবে।}
translate b OverwriteExistingMoves {বিদ্যমান চালগুলি ওভাররাইট করবেন?}

# ECO Browser:
translate b ECOAllSections {সমস্ত ECO বিভাগ}
translate b ECOSection {ECO বিভাগ}
translate b ECOSummary {জন্য সারাংশ}
translate b ECOFrequency {এর জন্য সাবকোডের ফ্রিকোয়েন্সি}

# Opening Report:
translate b OprepReportFor {জন্য রিপোর্ট}
translate b OprepTitle {উদ্বোধনী প্রতিবেদন}
translate b OprepReport {রিপোর্ট}
translate b OprepGenerated {দ্বারা উত্পন্ন}
translate b OprepStatsHist {পরিসংখ্যান এবং ইতিহাস}
translate b OprepStats {পরিসংখ্যান}
translate b OprepStatAll {সমস্ত রিপোর্ট গেম}
translate b OprepStatBoth {উভয় রেট}
translate b OprepStatSince {যেহেতু}
translate b OprepOldest {প্রাচীনতম গেম}
translate b OprepNewest {নতুন গেম}
translate b OprepPopular {বর্তমান জনপ্রিয়তা}
translate b OprepFreqAll {সমস্ত বছরের ফ্রিকোয়েন্সি:}
translate b OprepFreq1   {আজ থেকে 1 বছরের মধ্যে:}
translate b OprepFreq5   {আজ থেকে 5 বছরে:}
translate b OprepFreq10  {আজ থেকে 10 বছরে:}
translate b OprepEvery {প্রতি %u গেমে একবার}
translate b OprepUp {সমস্ত বছর থেকে %u%s পর্যন্ত}
translate b OprepDown {সমস্ত বছর থেকে %u%s কম৷}
translate b OprepSame {সব বছর থেকে কোন পরিবর্তন}
translate b OprepMostFrequent {সবচেয়ে ঘন ঘন খেলোয়াড়}
translate b OprepMostFrequentOpponents {সবচেয়ে ঘন ঘন প্রতিপক্ষ}
translate b OprepRatingsPerf {রেটিং এবং কর্মক্ষমতা}
translate b OprepAvgPerf {গড় রেটিং এবং কর্মক্ষমতা}
translate b OprepWRating {সাদা রেটিং}
translate b OprepBRating {কালো রেটিং}
translate b OprepWPerf {সাদা কর্মক্ষমতা}
translate b OprepBPerf {কালো কর্মক্ষমতা}
translate b OprepHighRating {সর্বোচ্চ গড় রেটিং সহ গেম}
translate b OprepTrends {ফলাফল প্রবণতা}
translate b OprepResults {ফলাফলের দৈর্ঘ্য এবং ফ্রিকোয়েন্সি}
translate b OprepLength {খেলার দৈর্ঘ্য}
translate b OprepFrequency {ফ্রিকোয়েন্সি}
translate b OprepWWins {সাদা জয়:}
translate b OprepBWins {কালো জয়:}
translate b OprepDraws {ড্র:}
translate b OprepWholeDB {পুরো ডাটাবেস}
translate b OprepShortest {সংক্ষিপ্ততম জয়}
translate b OprepMovesThemes {চলন এবং থিম}
translate b OprepMoveOrders {রিপোর্ট অবস্থানে পৌঁছানোর আদেশ সরান}
translate b OprepMoveOrdersOne \
  {এই অবস্থানে পৌঁছানোর জন্য শুধুমাত্র একটি সরানোর আদেশ ছিল:}
translate b OprepMoveOrdersAll \
  {এই অবস্থানে পৌঁছানোর জন্য %u সরানোর আদেশ ছিল:}
translate b OprepMoveOrdersMany \
  {এই অবস্থানে পৌঁছানোর জন্য %u সরানোর আদেশ ছিল৷ শীর্ষ %u হল:}
translate b OprepMovesFrom {রিপোর্ট অবস্থান থেকে সরানো}
translate b OprepMostFrequentEcoCodes {সর্বাধিক ঘন ঘন ECO কোড}
translate b OprepThemes {অবস্থানগত থিম}
translate b OprepThemeDescription {প্রতিটি গেমের প্রথম %u চালে থিমের ফ্রিকোয়েন্সি}
translate b OprepThemeSameCastling {একই দিকের কাস্টলিং}
translate b OprepThemeOppCastling {বিপরীত castling}
translate b OprepThemeNoCastling {উভয় কিং uncastled}
translate b OprepThemeKPawnStorm {Kingside pawn storm}
translate b OprepThemeQueenswap {কুইন্স বিনিময়}
translate b OprepThemeWIQP {সাদা বিচ্ছিন্ন রানী প্যান}
translate b OprepThemeBIQP {কালো বিচ্ছিন্ন রানী প্যান}
translate b OprepThemeWP567 {5/6/7ম র‌্যাঙ্কে হোয়াইট প্যান}
translate b OprepThemeBP234 {2/3/4th র‌্যাঙ্কে ব্ল্যাক প্যান}
translate b OprepThemeOpenCDE {c/d/e ফাইল খুলুন}
translate b OprepTheme1BishopPair {শুধু এক পাশে বিশপ জুটি আছে}
translate b OprepEndgames {এন্ডগেমস}
translate b OprepReportGames {রিপোর্ট গেম}
translate b OprepAllGames    {সব গেম}
translate b OprepEndClass {প্রতিটি খেলা শেষে উপাদান}
translate b OprepTheoryTable {তত্ত্ব টেবিল}
translate b OprepTableComment {%u সর্বোচ্চ রেট দেওয়া গেমগুলি থেকে তৈরি করা হয়েছে৷}
translate b OprepExtraMoves {তত্ত্ব টেবিলে অতিরিক্ত নোট চলে}
translate b OprepMaxGames {তত্ত্ব টেবিলে সর্বাধিক গেম}
translate b OprepMergeMoves {মার্জ করা গেমের জন্য সরানোর সীমা}
translate b OprepMergeUnique {শুধুমাত্র অনন্য গেম মার্জ}
translate b OprepViewHTML {HTML দেখুন}

# Player Report:
translate b PReportTitle {প্লেয়ার রিপোর্ট}
translate b PReportColorWhite {সাদা টুকরা সঙ্গে}
translate b PReportColorBlack {কালো টুকরা সঙ্গে}
translate b PReportMoves {%s পরে}
translate b PReportOpenings {খোলা}
translate b PReportClipbase {খালি ক্লিপবেস এবং এটিতে ম্যাচিং গেম কপি করুন}

# Piece Tracker window:
translate b TrackerSelectSingle {বাম মাউস বোতাম এই টুকরা নির্বাচন করে.}
translate b TrackerSelectPair {বাম মাউস বোতাম এই টুকরা নির্বাচন করে; ডান বোতামটি তার ভাইবোনকেও নির্বাচন করে।}
translate b TrackerSelectPawn {বাম মাউস বোতাম এই প্যান নির্বাচন করে; ডান বোতাম সব 8 প্যান নির্বাচন করে.}
translate b TrackerStat {পরিসংখ্যান}
translate b TrackerGames {বর্গক্ষেত্রে সরানো সহ % গেম}
translate b TrackerTime {প্রতি বর্গক্ষেত্রে % সময়}
translate b TrackerMoves {নড়াচড়া করে}
translate b TrackerMovesStart {ট্র্যাকিং শুরু করা উচিত যেখানে সরানো নম্বর লিখুন.}
translate b TrackerMovesStop {সরানো নম্বর লিখুন যেখানে ট্র্যাকিং বন্ধ করা উচিত।}

# Game selection dialogs:
translate b SelectAllGames {ডাটাবেসের সমস্ত গেম}
translate b SelectFilterGames {ফিল্টারে শুধুমাত্র গেম}
translate b SelectTournamentGames {বর্তমান টুর্নামেন্টে শুধুমাত্র খেলা}
translate b SelectOlderGames {শুধুমাত্র পুরোনো গেম}

# Delete Twins window:
translate b TwinsNote {যমজ হওয়ার জন্য, দুটি গেমে কমপক্ষে একই দুই খেলোয়াড় থাকতে হবে, এবং মানদণ্ড আপনি নীচে সেট করতে পারেন। যখন এক জোড়া যমজ পাওয়া যায়, ছোট খেলাটি মুছে ফেলা হয়। ইঙ্গিত: যমজ মুছে ফেলার আগে ডাটাবেসের বানান পরীক্ষা করা ভাল, যেহেতু এটি যমজ সনাক্তকরণ উন্নত করে।}
translate b TwinsCriteria {মানদণ্ড: যমজ গেম থাকতে হবে...}
translate b TwinsWhich {কোন গেমগুলি পরীক্ষা করুন}
translate b TwinsColors {একই প্লেয়ার রং}
translate b TwinsEvent {একই ঘটনা}
translate b TwinsSite {একই সাইট}
translate b TwinsRound {একই গোলাকার}
translate b TwinsYear {একই বছর}
translate b TwinsMonth {একই মাস}
translate b TwinsDay {একই দিন}
translate b TwinsResult {একই ফলাফল}
translate b TwinsECO {একই ECO কোড}
translate b TwinsMoves {একই চাল}
translate b TwinsPlayers {খেলোয়াড়ের নাম তুলনা করা}
translate b TwinsPlayersExact {হুবহু মিল}
translate b TwinsPlayersPrefix {প্রথম 4টি অক্ষর মাত্র}
translate b TwinsWhen {টুইন গেম মুছে ফেলার সময়}
translate b TwinsSkipShort {5 মুভের নিচে সব গেম উপেক্ষা করুন}
translate b TwinsUndelete {প্রথমে সমস্ত গেম মুছে ফেলুন}
translate b TwinsSetFilter {সমস্ত মুছে ফেলা যমজ গেম ফিল্টার সেট করুন}
translate b TwinsComments {সবসময় মন্তব্য সহ গেম রাখুন}
translate b TwinsVars {সবসময় বৈচিত্র্য সহ গেম রাখুন}
translate b TwinsDeleteWhich {গেমটি মুছুন}
translate b TwinsDeleteShorter {ছোট খেলা}
translate b TwinsDeleteOlder {ছোট গেম নম্বর}
translate b TwinsDeleteNewer {বড় খেলা সংখ্যা}
translate b TwinsDelete {গেমগুলি মুছুন}

# Name editor window:
translate b NameEditType {সম্পাদনা করার জন্য নামের প্রকার}
translate b NameEditSelect {সম্পাদনা করার জন্য গেম}
translate b NameEditReplace {প্রতিস্থাপন করুন}
translate b NameEditWith {সঙ্গে}
translate b NameEditMatches {মিল: নির্বাচন করতে Ctrl+1 থেকে Ctrl+9 টিপুন}
translate b NameEditWildcard {নামের জন্য ওয়াইল্ডকার্ড: * = যেকোনো অক্ষর (1* = 1 দিয়ে শুরু হয়, *Whelan = Whelan দিয়ে শেষ হয়)}

# Check games window:
translate b CheckGames {গেম চেক করুন}
translate b CheckGamesWhich {গেম চেক করুন}
translate b CheckAll {সব গেম}
translate b CheckSelectFilterGames {ফিল্টার মধ্যে শুধুমাত্র গেম}

# Classify window:
translate b Classify {শ্রেণীবদ্ধ করুন}
translate b ClassifyWhich {ECO- শ্রেণীবদ্ধ করুন কোন গেম}
translate b ClassifyAll {সমস্ত গেম (পুরানো ECO কোডগুলি ওভাররাইট করুন)}
translate b ClassifyYear {গত বছরে সব খেলাই হয়েছে}
translate b ClassifyMonth {গত মাসে খেলা সব খেলা}
translate b ClassifyNew {এখনও কোন ECO কোড ছাড়া শুধুমাত্র গেম}
translate b ClassifyCodes {ব্যবহার করার জন্য ECO কোড}
translate b ClassifyBasic {শুধুমাত্র মৌলিক কোড ("B12", ...)}
translate b ClassifyExtended {Scid এক্সটেনশন ("B12j", ...)}
translate b ClassifyResult {ECO শ্রেণীবিভাগ সম্পূর্ণ: $result গেম(গুলি) আপডেট করা হয়েছে।}

# Compaction:
translate b NameFile {নাম ফাইল}
translate b GameFile {গেম ফাইল}
translate b Names {নাম}
translate b Unused {অব্যবহৃত}
translate b SizeKb {আকার (kb)}
translate b CurrentState {বর্তমান রাজ্য}
translate b AfterCompaction {কম্প্যাকশন পরে}
translate b CompactNames {কমপ্যাক্ট নামের ফাইল}
translate b CompactGames {কমপ্যাক্ট গেম ফাইল}
translate b NoUnusedNames "কোন অব্যবহৃত নাম নেই, তাই নামের ফাইলটি ইতিমধ্যেই সম্পূর্ণ সংকুচিত হয়েছে।"
translate b NoUnusedGames "গেমের ফাইলটি ইতিমধ্যেই সম্পূর্ণরূপে কম্প্যাক্ট করা হয়েছে।"
translate b GameFileCompacted {ডাটাবেসের জন্য গেম ফাইলটি কম্প্যাক্ট করা হয়েছিল।}

# Sorting:
translate b SortCriteria {মানদণ্ড}
translate b AddCriteria {মানদণ্ড যোগ করুন}
translate b CommonSorts {সাধারণ ধরনের}
translate b Sort {সাজান}

# Exporting:
translate b AddToExistingFile {একটি বিদ্যমান ফাইলে গেম যোগ করুন}
translate b ExportComments {মন্তব্য রপ্তানি}
translate b ExportVariations {রপ্তানি বৈচিত্র}
translate b IndentComments {ইন্ডেন্ট মন্তব্য}
translate b IndentVariations {ইন্ডেন্ট বৈচিত্র}
translate b ExportColumnStyle {কলাম শৈলী (প্রতি লাইনে এক মুভ)}
translate b ExportSymbolStyle {প্রতীকী টীকা শৈলী:}
translate b ExportStripMarks {স্ট্রিপ বর্গ/তীর চিহ্ন\nমন্তব্য থেকে কোড}
translate b OptionsExportEol {লাইন শেষ:}
translate b OptionsExportEolNative {নেটিভ}
translate b OptionsPGNExport {পিজিএন এক্সপোর্ট}
translate b OptionsTagOrderIntro {একটি গেম লেখার সময় অবশিষ্ট PGN ট্যাগের ক্রম। PGN মান অনুযায়ী সেভেন ট্যাগ রোস্টার সর্বদা প্রথমে লেখা হয়।}
translate b OptionsTagOrderStr {সেভেন ট্যাগ রোস্টার (নির্দিষ্ট): ইভেন্ট, সাইট, তারিখ, গোলাকার, সাদা, কালো, ফলাফল}
translate b OptionsTagOrderWhite {সাদা রেটিং}
translate b OptionsTagOrderBlack {কালো রেটিং}
translate b OptionsTagOrderOthers {অন্যান্য ট্যাগ}
translate b OptionsTagOrderSort {অন্যান্য ট্যাগগুলিকে বর্ণানুক্রমিকভাবে সাজান (অন্যথায় মূল ক্রম)}
translate b Up {উপরে}
translate b Down {নিচে}

# Goto game/move dialogs:
translate b LoadGameNumber {লোড করতে গেম নম্বর লিখুন:}
translate b GotoMoveNumber {যান স্থানান্তর নম্বর:}

# Copy games dialog:
translate b CopyAllGames {সব গেম কপি করুন}
translate b CopyGames {কপি গেম}
translate b CopyConfirm {আপনি সত্যিই অনুলিপি করতে চান
 [::utils:: হাজার হাজার $nGamesToCopy] ফিল্টার করা গেম
 ডাটাবেসে "$fromName"
 ডাটাবেসে "$targetName"?}
translate b CopyErr {গেম কপি করা যাবে না}
translate b CopyErrSource {উৎস ডাটাবেস}
translate b CopyErrTarget {লক্ষ্য ডাটাবেস}
translate b CopyErrNoGames {এর ফিল্টারে কোন গেম নেই}
translate b CopyErrReadOnly {শুধুমাত্র পঠনযোগ্য}
translate b CopyErrNotOpen {খোলা হয় না}

# Colors:
translate b LightSquares {হালকা স্কোয়ার}
translate b DarkSquares {গাঢ় বর্গক্ষেত্র}
translate b PickColorFromScreen {পর্দা থেকে রঙ চয়ন করুন}
translate b SaveCurrentColors {বর্তমান রং সংরক্ষণ করুন}
translate b SaveCurrentColorsHint {প্রিসেট তালিকায় বর্তমান বোর্ডের রং যোগ করুন}
translate b RemoveSavedColor {এই সংরক্ষিত রঙ প্রিসেট সরান}
translate b ColorPresetExists {এই রঙগুলি ইতিমধ্যেই প্রিসেট %d হিসাবে সংরক্ষিত হয়েছে৷}
translate b SelectedSquares {নির্বাচিত বর্গক্ষেত্র}
translate b SuggestedSquares {প্রস্তাবিত সরানো বর্গক্ষেত্র}
translate b WhitePieces {সাদা টুকরা}
translate b BlackPieces {কালো টুকরা}
translate b WhiteBorder {সাদা সীমানা}
translate b BlackBorder {কালো সীমানা}

# Novelty window:
translate b FindNovelty {অভিনবত্ব খুঁজুন}
translate b Novelty {অভিনবত্ব}
translate b NoveltyInterrupt {অভিনবত্ব অনুসন্ধান বিঘ্নিত}
translate b NoveltyNone {এই গেমের জন্য কোন নতুনত্ব পাওয়া যায়নি}
translate b NoveltyHelp {Scid বর্তমান গেমের প্রথম পদক্ষেপটি খুঁজে পাবে যা নির্বাচিত ডাটাবেসে বা ECO খোলার বইতে পাওয়া যায় না এমন অবস্থানে পৌঁছেছে।}

# Sounds configuration:
translate b SoundsFolder {সাউন্ড ফাইল ফোল্ডার}
translate b SoundsFolderHelp {ফোল্ডারে King.wav, a.wav, 1.wav ইত্যাদি ফাইল থাকা উচিত}
translate b SoundsTheme {সাউন্ড থিম}
translate b SoundsThemeDefault {ডিফল্ট (Scid)}
translate b SoundsThemeHelp {সরানো/ইভেন্টের শব্দ নির্বাচিত থিম থেকে আসে। একটি কাস্টম থিম যোগ করতে, থিম ডিরেক্টরিতে আপনার নিজস্ব শব্দের একটি ফোল্ডার অনুলিপি করুন।}
translate b SoundsAnnounceOptions {ঘোষণার বিকল্পগুলি সরান৷}
translate b SoundsAnnounceNew {সেগুলি তৈরি হওয়ার সাথে সাথে নতুন পদক্ষেপগুলি ঘোষণা করুন}
translate b SoundsMoveSoundOnly {শুধুমাত্র শব্দ সরান (ঘোষণা নিষ্ক্রিয় করুন)}
translate b SoundsAnnounceForward {এক চাল এগিয়ে যাওয়ার সময় পদক্ষেপগুলি ঘোষণা করুন}
translate b SoundsAnnounceBack {এক চাল প্রত্যাহার বা সরানোর সময় ঘোষণা করুন}
translate b SoundsAnnotationCues {টীকা (!!, !, !?, ?!, ?, ??) এবং মন্তব্যের জন্য সাউন্ড ইঙ্গিত}
translate b SoundsSoundDisabled {Scid স্টার্টআপে স্ন্যাক অডিও প্যাকেজ খুঁজে পায়নি;\nসাউন্ড নিষ্ক্রিয়।}

# Upgrading databases:
translate b Upgrading {আপগ্রেড হচ্ছে}
translate b ConfirmOpenNew {এটি একটি পুরানো-ফরম্যাট (Scid 3) ডাটাবেস যা Scid 4 এ খোলা যাবে না, তবে একটি নতুন-ফর্ম্যাট (Scid 4) সংস্করণ ইতিমধ্যেই তৈরি করা হয়েছে।

আপনি কি ডাটাবেসের নতুন ফর্ম্যাট সংস্করণ খুলতে চান?}
translate b ConfirmUpgrade {এটি একটি পুরানো ফর্ম্যাট (Scid 3) ডাটাবেস। Scid 4 এ ব্যবহার করার আগে ডাটাবেসের একটি নতুন ফর্ম্যাট সংস্করণ তৈরি করতে হবে।

আপগ্রেড করা ডাটাবেসের একটি নতুন সংস্করণ তৈরি করবে এবং তারপরে আসল ফাইলগুলি সরিয়ে ফেলবে।

এটি একটি সময় নিতে পারে, কিন্তু এটি শুধুমাত্র একবার করা প্রয়োজন। খুব বেশি সময় লাগলে আপনি বাতিল করতে পারেন।

আপনি কি এখন এই ডাটাবেস আপগ্রেড করতে চান?}

# Recent files options:
translate b RecentFilesMenu {ফাইল মেনুতে সাম্প্রতিক ফাইলের সংখ্যা}
translate b RecentFilesExtra {অতিরিক্ত সাবমেনুতে সাম্প্রতিক ফাইলের সংখ্যা}

# My Player Names options:
translate b MyPlayerNamesDescription {নিচে পছন্দের প্লেয়ারের নামের তালিকা লিখুন, প্রতি লাইনে একটি নাম। ওয়াইল্ডকার্ড (যেমন "?" যেকোনো একক অক্ষরের জন্য, "*" অক্ষরের যেকোনো অনুক্রমের জন্য) অনুমোদিত।
প্রতিবার তালিকার একজন খেলোয়াড়ের সাথে একটি খেলা লোড করা হলে, সেই খেলোয়াড়দের দৃষ্টিকোণ থেকে খেলাটি দেখানোর জন্য প্রয়োজনে মূল উইন্ডো চেসবোর্ডটি ঘোরানো হবে।}

# Computer Tournament:
translate b configComp {টুর্নামেন্ট কনফিগার করুন}
translate b Tournament {টুর্নামেন্ট}
translate b Available {পাওয়া যায়}
translate b Selected {নির্বাচিত}
translate b RoundRobin {রাউন্ড রবিন}
translate b Gauntlet {গান্টলেট}
translate b CompGameNext {পরবর্তী খেলা:}
translate b TimeperGame {খেলা প্রতি সময়}
translate b TimeperMove {সময় প্রতি \ মুভ}
translate b compStoreTime {দোকান সময়:}
translate b Clock {ঘড়ি}
translate b compConcurrent {সমসাময়িক গেম:}
translate b compShowBoards {বোর্ড দেখান}
translate b compCarousel {ক্যারোজেল সিস্টেম}
translate b compSaveEval {মূল্যায়ন সংরক্ষণ করুন}
translate b compCanceledGames {বাতিল বা টাইম আউট গেম:}
translate b Replay {রিপ্লে}
translate b compStart {শুরু করুন}
translate b compSave {প্রতিটি খেলার পরে সংরক্ষণ করুন}
translate b compStop {কাজ শেষ হওয়ার পরে থামুন। খেলা}
translate b compRunning {টুর্নামেন্ট চলছে}
translate b Restart {রিস্টার্ট করুন}
translate b compFinished {টুর্নামেন্ট শেষ}
translate b compStopped {টুর্নামেন্ট বন্ধ}
translate b compForceDraw {ফোর্স ড্র}
translate b compForceResign {জোর করে পদত্যাগ করুন}
translate b compAfterMove {সরানোর পরে:}
translate b compNumMoves {নম মুভ:}
translate b compScoreLess {স্কোর <:}
translate b compScoreGreater {স্কোর >:}
translate b compRepeatReverse {বিপরীত পুনরাবৃত্তি}

#Coach
translate b showblunderexists {শো ভুল বিদ্যমান}
translate b showblundervalue {ভুল মান দেখান}
translate b showscore {স্কোর দেখান}
translate b coachgame {কোচ খেলা}
translate b white {সাদা}
translate b black {কালো}
translate b both {উভয়}
translate b configurePlayEngine {খেলা বনাম ইঞ্জিন}
translate b UseChessClock {দাবা ঘড়ি ব্যবহার করুন}
translate b Play {খেলা}
translate b Noblunder {কোন ভুল নেই}
translate b blunder {ভুল}
translate b Noinfo {-- কোন তথ্য নেই --}
translate b moveblunderthreshold {ক্ষতির চেয়ে বেশি হলে সরানো একটি ভুল}
translate b limitanalysis {ইঞ্জিন বিশ্লেষণের সময় সীমিত করুন}
translate b seconds {সেকেন্ড}
translate b Abort {গর্ভপাত}
translate b Resume {পুনরায় শুরু করুন}
translate b OutOfOpening {খোলার বাইরে}
translate b NotFollowedLine {আপনি লাইন অনুসরণ করেননি}
translate b DoYouWantContinue {আপনি কি চালিয়ে যেতে চান?}
translate b CoachIsWatching {কোচ দেখছেন}
translate b Ponder {স্থায়ী চিন্তা}
translate b LimitELO {ELO শক্তি সীমিত করুন}
translate b DubiousMovePlayedTakeBack {সন্দেহজনক পদক্ষেপ খেলেছে, আপনি কি ফিরিয়ে নিতে চান?}
translate b WeakMovePlayedTakeBack {দুর্বল পদক্ষেপ খেলেছে, আপনি কি ফিরিয়ে নিতে চান?}
translate b BadMovePlayedTakeBack {খারাপ চাল খেলেছে, ফিরিয়ে নিতে চান?}
translate b Iresign {আমি পদত্যাগ করি}
translate b ResultSaved {ফলাফল সংরক্ষিত}
translate b yourmoveisnotgood {তোমার চাল ভালো না}
translate b EndOfVar {বৈচিত্র্যের সমাপ্তি}
translate b Openingtrainer {উদ্বোধনী প্রশিক্ষক}
translate b DisplayCM {প্রার্থীর চলন প্রদর্শন করুন}
translate b DisplayCMValue {ডিসপ্লে ক্যান্ডিডেট মুভ ভ্যালু}
translate b DisplayOpeningStats {পরিসংখ্যান দেখান}
translate b ShowReport {রিপোর্ট দেখান}
translate b NumberOfGoodMovesPlayed {ভালো চাল খেলেছে}
translate b NumberOfDubiousMovesPlayed {সন্দেহজনক চাল খেলেছে}
translate b NumberOfMovesPlayedNotInRepertoire {চালগুলি ভাণ্ডার মধ্যে খেলা না}
translate b NumberOfTimesPositionEncountered {বার অবস্থান সম্মুখীন}
translate b PlayerBestMove  {শুধুমাত্র সেরা পদক্ষেপের অনুমতি দিন}
translate b OpponentBestMove {প্রতিপক্ষ সেরা মুভ খেলে}
translate b OnlyFlaggedLines {শুধুমাত্র পতাকা লাগানো লাইন}
translate b resetStats {পরিসংখ্যান রিসেট করুন}
translate b Repertoiretrainingconfiguration {সংগ্রহশালা প্রশিক্ষণ কনফিগারেশন}
translate b Loadingrepertoire {ভাণ্ডার লোড হচ্ছে}
translate b Movesloaded {চালিত লোড}
translate b Repertoirenotfound {সংগ্রহশালা পাওয়া যায়নি}
translate b Openfirstrepertoirewithtype {প্রথমে ডানদিকে আইকন/টাইপ সেট সহ একটি রেপারটোয়ার ডাটাবেস খুলুন}
translate b Movenotinrepertoire {ভাণ্ডার মধ্যে সরানো না}
translate b PositionsInRepertoire {ভাণ্ডার মধ্যে অবস্থান}
translate b PositionsNotPlayed {পজিশন খেলা হয়নি}
translate b PositionsPlayed {পজিশন খেলেছে}
translate b Success {সফলতা}
translate b DubiousMoves {সন্দেহজনক চাল}
translate b OutOfRepertoire {OutOf Repertoire}
translate b ConfigureTactics {কৌশল কনফিগার করুন}
translate b ResetScores {স্কোর রিসেট করুন}
translate b LoadingBase {বেস লোড হচ্ছে}
translate b Tactics {কৌশল}
translate b ShowSolution {সমাধান দেখান}
translate b NextExercise {পরবর্তী ব্যায়াম}
translate b PrevExercise {আগের ব্যায়াম}
translate b StopTraining {প্রশিক্ষণ বন্ধ করুন}
translate b Next {পরবর্তী}
translate b ResettingScore {স্কোর রিসেট করা হচ্ছে}
translate b LoadingGame {খেলা লোড হচ্ছে}
translate b MateFound {সাথী পাওয়া গেছে}
translate b BestSolutionNotFound {সেরা সমাধান পাওয়া যায়নি!}
translate b MateNotFound {সাথী পাওয়া যায়নি}
translate b ShorterMateExists {খাটো সঙ্গী বিদ্যমান}
translate b ScorePlayed {স্কোর খেলেছে}
translate b Expected {প্রত্যাশিত}
translate b ChooseTrainingBase {প্রশিক্ষণ বেস চয়ন করুন}
translate b Thinking {ভাবছেন}
translate b AnalyzeDone {বিশ্লেষণ সম্পন্ন}
translate b WinWonGame {জয় জিতেছে খেলা}
translate b TacticsEngineStartFail {কৌশল ইঞ্জিন চালু করা যায়নি: %s}
translate b TacticsEngineGone {কৌশল ইঞ্জিন বন্ধ হয়ে গেছে: %s}
translate b TacticsNoAssessment {ইঞ্জিন এই অবস্থানের জন্য কোনো মূল্যায়ন ফেরত দেয়নি}
translate b Lines {লাইন}
translate b ConfigureUCIengine {UCI ইঞ্জিন কনফিগার করুন}
translate b SpecificOpening {নির্দিষ্ট খোলার}
translate b StartNewGame {নতুন গেম শুরু করুন}
translate b Opening {খোলা হচ্ছে}
translate b StartFromCurrentPosition {বর্তমান অবস্থান থেকে শুরু করুন}
translate b ShowDigitalClock {Show digital clock}
translate b ClockFromGame {Start from the time recorded in the game}
translate b ClocksContinued {Clocks continued from the game}
translate b ClocksRestarted {Clocks restarted}
translate b FixedDepth {স্থির গভীরতা}
translate b Nodes {নোড}
translate b Depth {গভীরতা}
translate b Time {সময়}
translate b SecondsPerMove {প্রতি পদক্ষেপে সেকেন্ড}
translate b Engine {ইঞ্জিন}
translate b TimeMode {সময় মোড}
translate b TimeBonus {সময় + বোনাস}
translate b TimeMin {মিনিট}
translate b TimeSec {সেকেন্ড}
translate b AllExercisesDone {সমস্ত ব্যায়াম সম্পন্ন}
translate b FindOpeningErrors {খোলার ত্রুটি খুঁজুন}
translate b MarkTacticalExercises {কৌশলগত অনুশীলন চিহ্নিত করুন}
translate b UseBook {বই ব্যবহার করুন}
translate b MultiPV {একাধিক বৈচিত্র}
translate b Hash {হ্যাশ মেমরি}
translate b OwnBook {ইঞ্জিন বই ব্যবহার করুন}
translate b BookFile {খোলা বই}
translate b AddScoreToShortAnnotations {টীকাগুলিতে স্কোর যোগ করুন}
translate b AddScoreToAllMoves {সমস্ত চালে স্কোর যোগ করুন}
translate b Export {রপ্তানি}
translate b BookPartiallyLoaded {বই আংশিক লোড}
# Opening names used in tacgame.tcl
translate b Reti {রেটি}
translate b English {ইংরেজি}
translate b d4Nf6Miscellaneous {1.d4 Nf6 বিবিধ}
translate b Trompowsky {ট্রম্পোস্কি}
translate b Budapest {বুদাপেস্ট}
translate b OldIndian {পুরাতন ভারতীয়}
translate b BenkoGambit {বেনকো গ্যাম্বিট}
translate b ModernBenoni {আধুনিক বেনোনি}
translate b DutchDefence {ডাচ প্রতিরক্ষা}
translate b Scandinavian {স্ক্যান্ডিনেভিয়ান}
translate b AlekhineDefence {আলেখাইন প্রতিরক্ষা}
translate b Pirc {পির}
translate b CaroKann {ক্যারো-কান}
translate b CaroKannAdvance {ক্যারো-কান অ্যাডভান্স}
translate b Sicilian {সিসিলিয়ান}
translate b SicilianAlapin {সিসিলিয়ান আলাপিন}
translate b SicilianClosed {সিসিলিয়ান বন্ধ}
translate b SicilianRauzer {সিসিলিয়ান রাউজার}
translate b SicilianDragon {সিসিলিয়ান ড্রাগন}
translate b SicilianScheveningen {সিসিলিয়ান শেভেনিঞ্জেন}
translate b SicilianNajdorf {সিসিলিয়ান নাজডর্ফ}
translate b OpenGame {ওপেন গেম}
translate b Vienna {ভিয়েনা}
translate b KingsGambit {রাজার গ্যাম্বিট}
translate b RussianGame {রাশিয়ান খেলা}
translate b ItalianTwoKnights {ইতালীয়/দুই নাইট}
translate b Spanish {স্প্যানিশ}
translate b SpanishExchange {স্প্যানিশ এক্সচেঞ্জ}
translate b SpanishOpen {স্প্যানিশ ওপেন}
translate b SpanishClosed {স্প্যানিশ বন্ধ}
translate b FrenchDefence {ফরাসি প্রতিরক্ষা}
translate b FrenchAdvance {ফরাসি অগ্রিম}
translate b FrenchTarrasch {ফরাসি টাররাশ}
translate b FrenchWinawer {ফরাসি উইনাওয়ার}
translate b FrenchExchange {ফরাসি এক্সচেঞ্জ}
translate b QueensPawn {রানীর প্যান}
translate b Slav {স্লাভ}
translate b QGA {কিউজিএ}
translate b QGD {QGD}
translate b QGDExchange {কিউজিডি এক্সচেঞ্জ}
translate b SemiSlav {আধা-স্লাভ}
translate b QGDwithBg5 {Bg5 সহ QGD}
translate b QGDOrthodox {QGD অর্থোডক্স}
translate b Grunfeld {গ্রুনফেল্ড}
translate b GrunfeldExchange {গ্রুনফেল্ড এক্সচেঞ্জ}
translate b GrunfeldRussian {গ্রুনফেল্ড রাশিয়ান}
translate b Catalan {কাতালান}
translate b CatalanOpen {কাতালান ওপেন}
translate b CatalanClosed {কাতালান বন্ধ}
translate b QueensIndian {রানীর ভারতীয়}
translate b NimzoIndian {নিমজো-ভারতীয়}
translate b NimzoIndianClassical {নিমজো-ইন্ডিয়ান ক্লাসিক্যাল}
translate b NimzoIndianRubinstein {নিমজো-ভারতীয় রুবিনস্টাইন}
translate b KingsIndian {রাজার ভারতীয়}
translate b KingsIndianSamisch {রাজার ভারতীয় Sämisch}
translate b KingsIndianMainLine {রাজার ভারতীয় প্রধান লাইন}

# FICS
translate b ConfigureFics {FICS কনফিগার করুন}
translate b FICSGuest {অতিথি হিসেবে লগইন করুন}
translate b FICSServerPort {সার্ভার পোর্ট}
translate b FICSServerAddress {আইপি ঠিকানা}
translate b FICSRefresh {রিফ্রেশ}
translate b FICSTimesealPort {টাইমসিল পোর্ট}
translate b FICSSilence {কনসোল ফিল্টার}
translate b FICSOffers {অফার করে}
translate b FICSConsole {কনসোল}
translate b FICSGames {গেমস}
translate b FICSUnobserve {খেলা পর্যবেক্ষণ বন্ধ করুন}
translate b FICSProfile {আপনার ইতিহাস এবং প্রোফাইল প্রদর্শন করুন}
translate b FICSRelayedGames {রিলেড গেম}
translate b FICSFindOpponent {প্রতিপক্ষ খুঁজুন}
translate b FICSTakeback {টেকব্যাক}
translate b FICSTakeback2 {টেকব্যাক 2}
translate b FICSInitTime {প্রাথমিক সময় (মিনিট)}
translate b FICSIncrement {বৃদ্ধি (সেকেন্ড)}
translate b FICSRatedGame {রেটেড গেম}
translate b FICSAutoColour {স্বয়ংক্রিয়}
translate b FICSManualConfirm {ম্যানুয়ালি নিশ্চিত করুন}
translate b FICSFilterFormula {সূত্র দিয়ে ফিল্টার করুন}
translate b FICSIssueSeek {ইস্যু খোঁজা}
translate b FICSChallenge {চ্যালেঞ্জ}
translate b FICSAccept {আপনি কি গ্রহণ করেন?}
translate b FICSDecline {হ্রাস}
translate b FICSColour {রঙ}
translate b FICSSend {পাঠান}
translate b FICSConnect {সংযোগ করুন}
translate b FICSdefaultuservars {ডিফল্ট ভেরিয়েবল ব্যবহার করুন}
translate b FICSObserveconfirm {আপনি খেলা পর্যবেক্ষণ করতে চান}
translate b FICSpremove {প্রিমুভ সক্ষম করুন}
translate b FICSObserve {পর্যবেক্ষণ করুন}
translate b FICSRatedGames {রেট করা গেম}
translate b FICSUnratedGames {রেটিংহীন গেম}
translate b FICSRated {রেট}
translate b FICSUnrated {মূল্যহীন}
translate b FICSRegisteredPlayer {শুধুমাত্র নিবন্ধিত খেলোয়াড়}
translate b FICSFreePlayer {শুধুমাত্র ফ্রি প্লেয়ার}
translate b FICSNetError {নেটওয়ার্ক ত্রুটি\nকানেক্ট করা যাচ্ছে না}
translate b OptionsFICS {FICS}
translate b FICSTerminalColor {টার্মিনাল রঙ}
translate b FICSTextColor {পাঠ্যের রঙ}

# Game review

# Correspondence Chess Dialogs:
translate b CCDlgCGeneraloptions {সাধারণ বিকল্প}
translate b CCDlgLoginName  {লগইন নাম:}
translate b CCDlgPassword   {পাসওয়ার্ড:}
translate b CCDlgShowPassword {পাসওয়ার্ড দেখান}

# Rotate the board (board context menu)
translate b IERotate  {ঘোরান}

translate b Board {বোর্ড}
translate b showGameInfo {খেলার তথ্য দেখান}
translate b autoResizeBoard {বোর্ডের স্বয়ংক্রিয় আকার পরিবর্তন}
translate b DockTop {উপরে সরান}
translate b DockBottom {নীচে সরান}
translate b DockLeft {বাম দিকে সরান}
translate b DockRight {ডানদিকে সরান}
translate b Undock {আনডক করুন}
translate b Dock {ডক করুন}

# Switcher window
translate b AboutDatabase {এই ডাটাবেস সম্পর্কে}
translate b ChangeIcon {ডাটাবেস আইকন নির্বাচন করুন...}
translate b NewGameListWindow {নতুন গেম লিস্ট উইন্ডো}
translate b LoadatStartup {স্টার্টআপে লোড করুন}

# Gamelist window
translate b ShowHideDB {ডাটাবেস দেখান/লুকান}
translate b ChangeFilter {ফিল্টার পরিবর্তন করুন}
translate b ChangeLayout {সাজানোর মানদণ্ড এবং কলাম বিন্যাস লোড/সংরক্ষণ/পরিবর্তন করুন}
translate b ShowHideStatistic {পরিসংখ্যান দেখান/লুকান}
translate b BoardFilter {শুধুমাত্র বর্তমান বোর্ড অবস্থানের সাথে মেলে এমন গেমগুলি দেখান৷}
translate b CopyGameTo {গেম কপি করুন}
translate b FindBar {বার খুঁজুন}
translate b FindCurrentGame {বর্তমান খেলা খুঁজুন}
translate b DeleteGame {গেমটি মুছুন}
translate b UndeleteGame {খেলা অপসারণ}
translate b ResetSort {সাজানোর রিসেট করুন}
translate b LayoutExists {লেআউট '%s' ইতিমধ্যেই বিদ্যমান।}
translate b ConfirmDeleteLayout {আপনি কি '%s' লেআউট মুছে ফেলার বিষয়ে নিশ্চিত?}
translate b NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate b ConfirmStripGames {%dটি নির্বাচিত গেমগুলি থেকে স্ট্রিপ টীকা?}

translate b ConvertNullMove {নাল চালগুলিকে মন্তব্যে রূপান্তর করুন}
translate b ExportNagComments {চিহ্নগুলি লিখুন Lichess উপেক্ষা করে (ভাল পদক্ষেপ, খারাপ পদক্ষেপ...) মন্তব্য হিসাবে}
translate b SetupBoard {সেটআপ বোর্ড}
translate b Rotate {ঘোরান}
translate b SwitchColors {রঙ পরিবর্তন করুন}
translate b FlipBoard {ফ্লিপ বোর্ড}
translate b Board3D {3D বোর্ড}
translate b Board3DReset {রিসেট করুন}
translate b Board3DResetTip {ডিফল্ট ভিউতে ক্যামেরা রিসেট করুন}
translate b Board3DZoomIn {জুম ইন করুন}
translate b Board3DZoomOut {জুম আউট করুন}
translate b Board3DDragToRotate {ঘোরাতে টেনে আনুন}
translate b Board3DScrollToZoom {জুম করতে স্ক্রোল করুন}
translate b ImportPGN {PGN গেম ইম্পোর্ট করুন}
translate b ImportingFiles {PGN ফাইল আমদানি করা হচ্ছে}
translate b ImportingFrom {থেকে আমদানি করা হচ্ছে}
translate b ImportingIn {গেম ইম্পোর্ট করুন}
translate b ChessBaseDatabases {চেসবেস ডাটাবেস}
translate b ExportToChessBase {ChessBase এ রপ্তানি করুন}
translate b ChessBaseExportNote {2CBH বিন্যাসে একটি ChessBase ডাটাবেস তৈরি করে, যা ChessBase 17 (2022) এবং পরবর্তীতে খোলে।}
translate b ExportingTo {রপ্তানি করা হচ্ছে}
translate b Exported {রপ্তানি হয়েছে}
translate b ExportLeftOut {বাদ দিলে, ChessBase এগুলি সংরক্ষণ করতে পারে না: %d ট্যাগ, %d অতিরিক্ত NAG, %d বর্গক্ষেত্র বা তীরগুলি সবুজ, হলুদ বা লাল নয়।}
translate b ImportExportFolderTitle {ডাটাবেস আমদানি বা রপ্তানি করুন}
translate b SourceFolder {উৎস ফোল্ডার:}
translate b DestinationFolder {গন্তব্য ফোল্ডার:}
translate b KeepFolderStructure {ফোল্ডার গঠন রাখুন}
translate b KeepFolderStructureHelp {উৎসের প্রতিটি সাবফোল্ডার গন্তব্যে একই সাবফোল্ডার পায়।}
translate b AllInOneFolder {সব এক ফোল্ডারে}
translate b AllInOneFolderHelp {প্রতিটি ডাটাবেস সরাসরি গন্তব্য ফোল্ডারে যায়; বারবার নাম পাওয়া যায় _2, _3...}
translate b ConvertFolderNote {প্রতিটি .pgn, .2cbh এবং .cbh ফাইল, সাবফোল্ডার অন্তর্ভুক্ত, একটি নতুন Scid ডাটাবেসে পরিণত হয় (.si5)৷ ইতিমধ্যেই গন্তব্যে থাকা ডাটাবেসগুলি অপরিবর্তিত রয়েছে৷}
translate b FolderImport {আমদানি: PGN এবং ChessBase ফাইলগুলি Scid ডাটাবেসে পরিণত হয়}
translate b FolderExport {রপ্তানি: Scid ডাটাবেস চেসবেস ডাটাবেসে পরিণত হয় (2CBH)}
translate b ExportFolderNote {প্রতিটি Scid ডাটাবেস (.si5), সাবফোল্ডার অন্তর্ভুক্ত, একটি নতুন ChessBase ডাটাবেস (.2cbh) হয়ে যায়। ইতিমধ্যেই গন্তব্যে থাকা ডাটাবেসগুলি অপরিবর্তিত রয়েছে৷}
translate b Convert {রূপান্তর করুন}
translate b ChooseBothFolders {একটি বিদ্যমান উত্স ফোল্ডার এবং একটি বিদ্যমান গন্তব্য ফোল্ডার চয়ন করুন৷}
translate b AlreadyExistsSkipped {বাদ দেওয়া হয়েছে, ইতিমধ্যেই আছে}
translate b CannotRemoveFile {একটি আংশিক ডাটাবেস ফাইল সরানো যায়নি:}
translate b ConvertFolderDone {ডেটাবেস তৈরি করা হয়েছে: %d, এড়িয়ে যাওয়া হয়েছে: %d, ব্যর্থ হয়েছে: %d।}
translate b PgnAndChessBase {PGN এবং ChessBase ফাইল}
translate b ImportErrorsWarnings {ত্রুটি/সতর্কতা:}
translate b NoImportErrorsWarnings {কোন ত্রুটি বা সতর্কতা ছাড়া.}
translate b UseLastTag {শেষ\ngগেমের ট্যাগ ব্যবহার করুন}
translate b Random {এলোমেলো}
translate b BackToMainline {মেইনলাইনে ফিরে যান}
translate b LeaveVariant {বৈকল্পিক ছেড়ে}
translate b Autoplay {অটোপ্লে}
translate b ShowHideCoords {কর্ড দেখান/লুকান।}
translate b ShowHideEvalBar {মূল্যায়ন বার দেখান/লুকান}
translate b ShowHideMaterial {উপাদান দেখান/লুকান}
translate b SelectMarker {মার্কার নির্বাচন করুন}
translate b FullScreen {পূর্ণ পর্দা}
translate b FilterStatistic {ফিল্টার পরিসংখ্যান}
translate b MakeCorrections {সংশোধন করুন}
translate b Surnames {উপাধি}
translate b Ambiguous {অস্পষ্ট}

#Preferences Dialog
translate b OptionsToolbar "টুলবার"
translate b OptionsBoard "দাবাবোর্ড"
translate b OptionsAnalysis {বিশ্লেষণ}
translate b OptionsSearch {অনুসন্ধান করুন}
translate b OptionsSearchKeepAbove {সার্চ উইন্ডোগুলিকে প্রধান উইন্ডোর উপরে রাখুন}
translate b OptionsSearchCloseAfter {অনুসন্ধানের পরে একটি অনুসন্ধান উইন্ডো বন্ধ করুন}
translate b OptionsMisc {বিবিধ}
translate b OptionsQuickFindOwnRow {নিজের সারিতে কুইক ফাইন্ড বার রাখুন}
translate b OptionsQuickFindOwnRowDesc {উপরের বারে সাহায্যের পাশের পরিবর্তে মেনু বারের নীচে একটি পৃথক সারিতে দ্রুত খুঁজুন অনুসন্ধান বারটি দেখান।}
translate b OptionsEvalBarRange {মূল্যায়ন বার পরিসীমা}
translate b OptionsBoardSize "বোর্ডের আকার"
translate b OptionsBoardPieces "টুকরা শৈলী"
translate b OptionsInternationalization "আন্তর্জাতিকীকরণ"
translate b OptionsTablebaseDir "4টি টেবিল বেস ফোল্ডার পর্যন্ত নির্বাচন করুন:"

# Evaluation bar
translate b BestMoveArrow "সেরা সরানো তীর"
translate b NewLocalEngine "+ নতুন ইঞ্জিন..."

# Batch Annotate
translate b BatchAnnotate {ব্যাচ টীকা}
translate b BatchEngineSelection {ইঞ্জিন নির্বাচন}
translate b BatchChessEngine {দাবা ইঞ্জিন:}
translate b BatchNumberOfInstances {দৃষ্টান্তের সংখ্যা:}
translate b BatchTimePerMove {প্রতি মুভ করার সময় (সেকেন্ড):}
translate b BatchAnnotateBlunders {শুধুমাত্র ভুলগুলো টীকা করুন}
translate b BatchBlunderThreshold {ভুল থ্রেশহোল্ড:}
translate b BatchVariationLength {পরিবর্তনের দৈর্ঘ্য (চালনা):}
translate b BatchOpeningBook {খোলা বই}
translate b BatchUseBook {বই ব্যবহার করুন}
translate b BatchAnnotateVariations {বৈচিত্র টীকা}
translate b BatchShortAnnotations {সংক্ষিপ্ত টীকা}
translate b BatchAddScoreToShort {সংক্ষিপ্ত টীকাগুলিতে স্কোর যোগ করুন}
translate b BatchClearOld {পুরানো মন্তব্য এবং বৈচিত্র পরিষ্কার করুন}
translate b BatchInitializingEngines {ইঞ্জিন শুরু করা হচ্ছে...}
translate b BatchAnalyzingGames {গেম বিশ্লেষণ করা হচ্ছে...}
translate b BatchProgress {ব্যাচ টীকা অগ্রগতি}
translate b BatchComplete {ব্যাচ টীকা সম্পূর্ণ!}
translate b BatchCancelled {ব্যাচ টীকা বাতিল করা হয়েছে}
translate b BatchStart {শুরু করুন}
translate b BatchCancel {বাতিল করুন}
translate b BatchCompleted {সম্পন্ন}
translate b BatchGames {গেম}
translate b BatchProcessed {প্রক্রিয়া করা}
translate b BatchUnscoredPlies {রায় ছাড়া অর্ধচাল: %s}
translate b TablebaseWindow {টেবিলবেস উইন্ডো}
translate b TBWinMoves {--- উইনিং মুভ ---}
translate b TBDrawMoves {--- অঙ্কন চালনা ---}
translate b TBLossMoves {--- হারানো চালগুলি ---}
translate b TBUnknownMoves {--- অজানা চালগুলি ---}
translate b TBNoMoves {কোন আইনি পদক্ষেপ পাওয়া যায়নি.}
translate b TBTooMany {অনেক টুকরা. লিচেস টেবিলবেস 7 টুকরা পর্যন্ত সমর্থন করে।}
translate b TBQuerying {Lichess API জিজ্ঞাসা করা হচ্ছে...}
translate b TBError {Lichess ক্যোয়ারী করতে কার্ল চালু করতে ত্রুটি৷}
translate b TBQueryError {টেবিলবেস API থেকে অবৈধ প্রতিক্রিয়া।}
translate b TBNotFound {টেবিলবেস বা API ত্রুটিতে অবস্থান পাওয়া যায়নি।}
translate b TBCategory {অবস্থান বিভাগ:}
translate b TBTrainingHidden {(প্রশিক্ষণ মোড; ফলাফল লুকানো আছে)}
translate b TBRefresh {রিফ্রেশ}
translate b TBLookupTitle {টেবিলবেস লুকআপ}
translate b TBResultTitle {Lichess এন্ডগেম টেবিলবেস ফলাফল}
translate b TBPosition {অবস্থান:}
translate b TBBestMove {সেরা পদক্ষেপ: %s}
translate b TBLookupFailed {টেবিলবেস অনুসন্ধান করতে ব্যর্থ হয়েছে: %s}
translate b TBEmptyResponse {টেবিলবেস একটি খালি প্রতিক্রিয়া ফিরিয়ে দিয়েছে৷\n\nএর মানে সাধারণত অনুরোধটি ব্লক করা হয়েছে (প্রক্সি, ফায়ারওয়াল বা অ্যান্টিভাইরাস) বা নেটওয়ার্ক সংযোগ ব্যর্থ হয়েছে৷ আবার চেষ্টা করুন.}
translate b TBUnexpectedResponse {টেবিলবেস থেকে অপ্রত্যাশিত প্রতিক্রিয়া:}
translate b TBNoCategory {টেবিলবেস প্রতিক্রিয়া পড়তে পারেনি (কোনও বিভাগ ক্ষেত্র নেই):}
translate b TBWin {এই অবস্থানটি %s এর জন্য **জয়ী**।}
translate b TBWinDTZ {পজিশনটি পরবর্তী ক্যাপচার বা প্যান মুভের জন্য %s হাফ মুভে জেতা যায়।}
translate b TBWinMate {জোর করে সাথীকে ভিতরে ঢুকিয়েছে %s হাফ মুভ}
translate b TBLoss {এই অবস্থানটি %s এর জন্য **পরাজয়** (%s] এর জন্য জয়ী)।}
translate b TBLossDTZ {%s %s পরবর্তী ক্যাপচার বা প্যান মুভের হাফ মুভগুলিতে জিততে পারে।}
translate b TBLossMate {%s এর %s হাফ মুভের মধ্যে একটি জোরপূর্বক সঙ্গী আছে।}
translate b TBDraw {এই অবস্থান নিখুঁত খেলা সহ একটি **ড্র**।}
translate b TBCursedWin {এই অবস্থানটি %s-এর জন্য একটি **অভিশপ্ত জয়**।}
translate b TBCursedWinWhy {টেকনিক্যালি বিজয়ী হওয়ার সময়, 50-চালের নিয়ম রূপান্তরের আগে পৌঁছে যাবে যদি না প্রতিপক্ষ ভুল করে।}
translate b TBBlessedLoss {এই অবস্থান %s এর জন্য একটি **আশীর্বাদপূর্ণ ক্ষতি**।}
translate b TBBlessedLossWhy {টেকনিক্যালি হেরে যাওয়ার সময়, %s নিখুঁত ডিফেন্স সহ 50-চালের নিয়মে ড্র করতে বাধ্য করতে পারে।}
translate b TBMaybeWin {এই অবস্থানটি %s-এর জন্য **সম্ভাব্য জয়** (আংশিক 8-ম্যান বিশ্লেষণ)।}
translate b TBMaybeWinWhy {এই 8-ম্যান পজিশনের জন্য টেবিলবেস বিশ্লেষণ অসম্পূর্ণ, তবে উপলব্ধ ডেটা একটি বিজয়ী অবস্থানের পরামর্শ দেয়।}
translate b TBMaybeLoss {এই অবস্থানটি %s এর জন্য একটি **সম্ভাব্য ক্ষতি** (আংশিক 8-ম্যান বিশ্লেষণ)।}
translate b TBMaybeLossWhy {এই 8-মানুষ অবস্থানের জন্য টেবিলবেস বিশ্লেষণ অসম্পূর্ণ, তবে উপলব্ধ ডেটা হারানো অবস্থানের পরামর্শ দেয়।}
translate b TBDistanceToConversion {রূপান্তরের দূরত্ব: %s হাফ মুভ।}
translate b TBOutsideCoverage {এই অবস্থানটি টেবিলবেস কভারেজের বাইরে।}
translate b TBSyzygyWin {এই অবস্থানটি %s-এর জন্য **জয়ী**, কিন্তু 50-চালানোর নিয়ম ড্র করতে পারে।}
translate b TBSyzygyWinWhy {পরবর্তী ক্যাপচার বা প্যান মুভের জন্য টেবিলবেসের দূরত্ব বৃত্তাকার, তাই জয় সময়মতো আসবে কিনা তা বলা যাবে না।}
translate b TBSyzygyLoss {এই অবস্থানটি %s-এর জন্য **হারাচ্ছে**, কিন্তু 50-চালানোর নিয়ম ড্র করার অনুমতি দিতে পারে।}
translate b TBSyzygyLossWhy {পরবর্তী ক্যাপচার বা প্যান মুভের জন্য টেবিলবেসের দূরত্ব বৃত্তাকার, তাই এটি %s সময়ে জিতবে কিনা তা বলা যাবে না।}

# ICCF (International Correspondence Chess Federation)
menuText b ToolsTrainICCF "আইসিসিএফ-এ খেলুন" 0 {আইসিসিএফ-এ খেলুন}
translate b ICCFTitle {আইসিসিএফ-এ খেলুন}
translate b ICCFLogin {ব্যবহারকারীর নাম}
translate b ICCFPassword {পাসওয়ার্ড}
translate b ICCFConnect {সংযোগ করুন}
translate b ICCFClose {বন্ধ}
translate b ICCFUpdateGames {গেম আপডেট করুন}
translate b ICCFSendMoves {মুভ পাঠান}
translate b ICCFEvaluate {মূল্যায়ন করুন}
translate b ICCFEvaluating {খেলা মূল্যায়ন %s এর %s...}
translate b ICCFEvaluated {মূল্যায়ন করা হয়েছে: %s পদক্ষেপ যোগ করা হয়েছে, %s এড়িয়ে গেছে, %s ব্যর্থ হয়েছে}
translate b ICCFEvaluateNoEngine {কোন ইঞ্জিন পাওয়া যায় না। প্রথমে কনফিগার ইঞ্জিনে F2 শর্টকাটে একটি ইঞ্জিন বরাদ্দ করুন।}
translate b ICCFYourMessage {আপনার বার্তা}
translate b ICCFGameID {খেলা}
translate b ICCFOpponent {প্রতিপক্ষ}
translate b ICCFEvent {ঘটনা}
translate b ICCFLastMove {লাস্ট মুভ}
translate b ICCFSent {পাঠানো হয়েছে}
translate b ICCFYourMove {আপনার পদক্ষেপ}
translate b ICCFOfferDraw {অফার ড্র}
translate b ICCFResign {পদত্যাগ করুন}
translate b ICCFWaiting {অপেক্ষা করছে}
translate b ICCFYourTurn {আপনার পালা}
translate b ICCFCredentialsNeeded {অনুগ্রহ করে আপনার ICCF ব্যবহারকারীর নাম এবং পাসওয়ার্ড লিখুন।}
translate b ICCFUpdating {ICCF সার্ভার থেকে গেম আনা হচ্ছে...}
translate b ICCFGamesUpdated {গেম: %s যোগ করা হয়েছে, %s মুভ আপডেট করা হয়েছে, %s আপ টু ডেট}
translate b ICCFSendingMoves {ICCF সার্ভারে সরানো হচ্ছে...}
translate b ICCFMovesSent {প্রেরণ করা হয়েছে: %s সফল, %s ব্যর্থ হয়েছে৷}
translate b ICCFNoGamesFound {কোনো গেম পাওয়া যায়নি।}
translate b ICCFFilterError {ফিল্টার ত্রুটি।}
translate b ICCFConnectionFailed {ICCF সার্ভারের সাথে সংযোগ করতে ব্যর্থ হয়েছে৷ আপনার নেটওয়ার্ক পরীক্ষা করুন.}
translate b ICCFAuthFailed {প্রমাণীকরণ ব্যর্থ হয়েছে৷ আপনার ব্যবহারকারীর নাম এবং পাসওয়ার্ড পরীক্ষা করুন.}
translate b ICCFNeedUpdate {সার্ভার থেকে বর্তমান গেম ডেটা আনতে প্রথমে "আপডেট গেমস" টিপুন৷}
translate b ICCFNoDatabase {বর্তমানে কোনো ডাটাবেস খোলা নেই। প্রথমে একটি ডাটাবেস খুলুন.}
translate b ICCFMyTime {আমার ঘড়ি}
translate b ICCFOppTime {ঘড়ির বিপরীতে}
translate b ICCFDrawOffered {ড্র অফার করা হয়েছে}
# LSS (Lechenicher SchachServer)
menuText b ToolsTrainLSS "LSS এ খেলুন" 0 {Lechenicher SchachServer এ খেলুন}
translate b LSSTitle {LSS-এ খেলুন - Lechenicher SchachServer}
translate b LSSConfigure {LSS কনফিগার করুন}
translate b LSSServer {LSS সার্ভার}
translate b LSSLogin {ব্যবহারকারীর নাম}
translate b LSSPassword {পাসওয়ার্ড}
translate b LSSConnect {সংযোগ করুন}
translate b LSSClose {বন্ধ}
translate b LSSUpdateGames {গেম আপডেট করুন}
translate b LSSSendMoves {মুভ পাঠান}
translate b LSSEvaluate {মূল্যায়ন করুন}
translate b LSSEvaluating {খেলা মূল্যায়ন %s এর %s...}
translate b LSSEvaluated {মূল্যায়ন করা হয়েছে: %s পদক্ষেপ যোগ করা হয়েছে, %s এড়িয়ে গেছে, %s ব্যর্থ হয়েছে}
translate b LSSEvaluateNoEngine {কোন ইঞ্জিন পাওয়া যায় না। প্রথমে কনফিগার ইঞ্জিনে F2 শর্টকাটে একটি ইঞ্জিন বরাদ্দ করুন।}
translate b LSSGamesList {গেমের তালিকা}
translate b LSSOpponentMessage {প্রতিপক্ষের বার্তা}
translate b LSSYourMessage {আপনার বার্তা}
translate b LSSGameID {খেলা}
translate b LSSOpponent {প্রতিপক্ষ}
translate b LSSTime {সময়}
translate b LSSWhiteElo {ওয়েল}
translate b LSSBlackElo {বেলো}
translate b LSSEvent {ঘটনা}
translate b LSSLastMove {লাস্ট মুভ}
translate b LSSSent {পাঠানো হয়েছে}
translate b LSSYourMove {আপনার পদক্ষেপ}
translate b LSSOfferDraw {অফার ড্র}
translate b LSSResign {পদত্যাগ করুন}
translate b LSSWaiting {অপেক্ষা করছে}
translate b LSSYourTurn {আপনার পালা}
translate b LSSCredentialsNeeded {অনুগ্রহ করে আপনার LSS ব্যবহারকারীর নাম এবং পাসওয়ার্ড লিখুন।}
translate b LSSUpdating {LSS সার্ভার থেকে গেম আনা হচ্ছে...}
translate b LSSGamesUpdated {গেম: %s যোগ করা হয়েছে, %s মুভ আপডেট করা হয়েছে, %s আপ টু ডেট}
translate b LSSSendingMoves {LSS সার্ভারে সরানো হচ্ছে...}
translate b LSSMovesSent {প্রেরণ করা হয়েছে: %s সফল, %s ব্যর্থ হয়েছে৷}
translate b LSSNoGamesFound {কোনো গেম পাওয়া যায়নি।}
translate b LSSFilterError {ফিল্টার ত্রুটি।}
translate b LSSConnectionFailed {LSS সার্ভারের সাথে সংযোগ করতে ব্যর্থ হয়েছে৷ আপনার নেটওয়ার্ক পরীক্ষা করুন.}
translate b LSSAuthFailed {প্রমাণীকরণ ব্যর্থ হয়েছে৷ আপনার ব্যবহারকারীর নাম এবং পাসওয়ার্ড পরীক্ষা করুন.}
translate b LSSNeedUpdate {সার্ভার থেকে বর্তমান গেম ডেটা আনতে প্রথমে "আপডেট গেমস" টিপুন৷}
translate b LSSNoDatabase {বর্তমানে কোনো ডাটাবেস খোলা নেই। প্রথমে একটি ডাটাবেস খুলুন.}
translate b LSSGameNumber {এলএসএস}
translate b LSSMyTime {আমার সময়}
translate b LSSOppTime {সময় বিপরীত}
translate b LSSDrawOffered {ড্র অফার করা হয়েছে}

# RTF Export and Import
translate b RtfExportTitle {RTF ফাইলে রপ্তানি করুন}
translate b RtfExportError {RTF এ রপ্তানি করার সময় ত্রুটি৷}
translate b RtfImportTitle {RTF ফাইল আমদানি করুন}
translate b RtfImportError {RTF ফাইল আমদানিতে ত্রুটি৷}
translate b RtfNotScidFile {এই ফাইলটি মন্তব্য বিন্যাস সহ scidCommunity দ্বারা রপ্তানি করা হয়নি, বা দূষিত হয়েছে৷}
translate b RtfImportSuccess {গেম সফলভাবে ক্লিপবোর্ড ডাটাবেসে আমদানি করা হয়েছে।}
translate b RtfImportSuccessMulti {%d গেম সফলভাবে ক্লিপবোর্ড ডাটাবেসে আমদানি করা হয়েছে।}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate b ReviewProgressTitle {অগ্রগতি পর্যালোচনা করুন}
translate b ReviewProgressIdle {কোনো পর্যালোচনা চলছে না}
translate b ReviewProgressGameOf {খেলা %s এর %s}
translate b ReviewProgressEngineWindow {ইঞ্জিনের জানালা %s}
translate b ReviewProgressRapid {দ্রুত টীকা}
translate b FinishGameGameChanged {ফিনিশ গেম চলাকালীন গেমটি পরিবর্তিত হয়েছে; কিছুই লেখা ছিল না}
translate b FinishGameAtEnd {ফিনিশ গেমটি মূল লাইনের শেষ থেকে শুরু হয়; প্রথমে খেলার শেষে যান}
# CQL search:
translate b CQLQuery {CQL কোয়েরি}
translate b CQLQueryHint {CQL কোয়েরি, যেমন cql() mate বা cql(:gamenumber 1 10) K। Ctrl+Enter অনুসন্ধান করে।}
translate b CQLQueryEmpty {অনুসন্ধানের আগে একটি CQL কোয়েরি লিখুন।}
translate b CQLSearchFailed {CQL অনুসন্ধান ব্যর্থ হয়েছে:}
translate b CQLUnreadableGames {%d টি গেম পড়া যায়নি}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate b NagLimitReached {This move already carries the maximum number of annotation symbols}

translate b StackTitle {স্ট্যাক সম্পাদনা করুন}
translate b StackEdit {স্ট্যাক সম্পাদনা করুন}
translate b StackChain {চেইন}
translate b StackWholeChain {পুরো চেইনে প্রয়োগ করা হয়েছে}
translate b StackEvaluates {হিসাবে মূল্যায়ন করে}
translate b StackStep {ধাপ}
translate b StackOperator {অপারেটর}
translate b StackGroup {গ্রুপ}
translate b StackUngroup {আনগ্রুপ করুন}
translate b StackGroupNeeds {গ্রুপ মোড়ক ধাপগুলি একই তালিকায় দাঁড়ানো; এই বিভিন্ন বন্ধনী ভিতরে আছে. তাদের প্রথমে আনগ্রুপ করুন।}
translate b StackMatchInverted {ম্যাচ উল্টানো}
translate b StackNegate {নেগেট স্ট্যাক}
translate b StackApply {আবেদন করুন এবং পুনরায় চালান}
translate b StackInvert {উল্টানো}
translate b StackInvertHint {উপরের ফলাফলের পরিপূরক}
translate b StackRemoved {%s গেম সরানো হয়েছে}
translate b StackRemovedOne {১টি খেলা}
translate b StackRemove {সরান}
translate b StackNone {পুরো চেইনে কিছুই প্রয়োগ করা হয় না।}
translate b StackNothing {পুনরায় চালানোর কিছু নেই.}
translate b StackFreeTip {পুনরায় চালানোর কিছু নেই: %s ডাটাবেসে, টিপের আগের ধাপগুলি ইতিমধ্যেই আছে।}
translate b StackRerun {আবার রান করে %s এর %s পদক্ষেপ %s ডাটাবেস}
translate b StackReplaying {স্ট্যাক পুনরায় প্রয়োগ করা হচ্ছে}
translate b StackReplayingBase {স্ট্যাকটি %s এ পুনরায় প্রয়োগ করা হচ্ছে}
translate b StackReapplying {পুনরায় আবেদনের ধাপ %s এর %s: %s}
translate b StackEarlier {… %s আগে}
translate b StackInvertLine {যে পুরো ফলাফল উল্টানো}
translate b StackRemoveLine {তারপর অপসারণ %s গেম}
translate b StackRemoveLineOne {তারপর 1 গেম সরান}
translate b StackHeader {হেডার অনুসন্ধান}
translate b StackPosition {অবস্থান}
translate b StackCQL {সিকিউএল}
translate b StackTags {ট্যাগ}
translate b MergedRemoveFromFilter {ফিল্টার থেকে সরান}

# Download Manager
translate b DmTabEngines {ইঞ্জিন}
translate b DmTabDatabases {ডাটাবেস}
translate b DmTabStudies {অধ্যয়ন}
translate b DmTabLocal {স্থানীয়}
translate b DmTabCloud {মেঘ}
translate b DmTabOtherLucas {অন্যান্য (লুকাস দাবা)}
translate b DmTabEndgames {এন্ডগেমস}
translate b DmTabOpenings {খোলা}
translate b DmTabMiddlegames {মিডলগেমস}
translate b DmTabGameCollections {খেলা সংগ্রহ}
translate b DmTabTournaments {টুর্নামেন্ট গেমস}
translate b DmDetails {বিস্তারিত}
translate b DmOpenWebsite {ওয়েবসাইট খুলুন}
translate b DmFilter {ফিল্টার}
translate b DmShowAvailOnly {শুধুমাত্র উপলব্ধ দেখান}
translate b DmLoadLocalEngine {স্থানীয় ইঞ্জিন লোড করুন...}
translate b DmOpenLocalDb {স্থানীয় ফাইল খুলুন...}
translate b DmOpenLocalPgn {স্থানীয় PGN খুলুন...}
translate b DmCloudHint {সরাসরি ইঞ্জিন উইন্ডো (F2 / F3) এর ভিতরে অবস্থান বিশ্লেষণ করতে আপনার ইঞ্জিন তালিকায় একটি ক্লাউড মূল্যায়ন পরিষেবা যোগ করুন।}
translate b DmCloudEngine {ক্লাউড ইঞ্জিন}
translate b DmColName {নাম}
translate b DmColVersion {সংস্করণ}
translate b DmColReleaseDate {মুক্তির তারিখ}
translate b DmColOwner {মালিক}
translate b DmColSize {আকার}
translate b DmColSource {উৎস}
translate b DmColStatus {স্ট্যাটাস}
translate b DmColLucasElo {লুকাস ELO সেটিংস}
translate b DmColProvider {প্রদানকারী URL}
translate b DmColType {টাইপ}
translate b DmColGames {গেমস}
translate b DmColPlayers {খেলোয়াড়}
translate b DmColMethod {পদ্ধতি}
translate b DmColTitle {শিরোনাম}
translate b DmColAuthor {লেখক}
translate b DmStatusInstalled {ইনস্টল করা হয়েছে}
translate b DmStatusAdded {যোগ করা হয়েছে}
translate b DmStatusAvailable {পাওয়া যায়}
translate b DmStatusUnavailable {অনুপলব্ধ}
translate b DmInstall {ইনস্টল করুন}
translate b DmReinstall {পুনরায় ইনস্টল করুন}
translate b DmRemove {সরান}
translate b DmAdd {যোগ করুন}
translate b DmReady {প্রস্তুত.}
translate b DmCancelling {থামছে...}
translate b DmSelectItemHint {বিবরণ দেখতে এবং ইনস্টল করতে উপরে একটি আইটেম নির্বাচন করুন.}
translate b DmBrowseLichess {ব্রাউজ করুন Lichess...}
translate b DmBrowseListudy {তালিকা ব্রাউজ করুন...}
translate b DmDirectImport {ইউআরএল / আইডি বা Lichess ব্যবহারকারীর নাম দ্বারা আমদানি করুন}
translate b DmStudyUrlLabel {অধ্যয়ন URL/আইডি:}
translate b DmImportUrl {আমদানি}
translate b DmLichessUserLabel {Lichess ব্যবহারকারী:}
translate b DmFetchUser {আনুন}
translate b DmCloudAdded {ক্লাউড ইঞ্জিন "%s" যোগ করা হয়েছে।}
translate b DmCloudAddedMsg {ক্লাউড ইঞ্জিন "%s" আপনার ইঞ্জিন তালিকায় যোগ করা হয়েছে৷

আপনি এটি টুলস > কনফিগার ইঞ্জিন বা সরাসরি "ওপেন ইঞ্জিন উইন্ডো" বোতামের মাধ্যমে খুলতে পারেন।}
translate b DmEngineInstalledMsg {ইঞ্জিন "%s" ইনস্টল করা হয়েছে এবং আপনার ইঞ্জিন তালিকায় যোগ করা হয়েছে।

অবস্থান: %s}
translate b DmLocalEngineLoadedMsg {স্থানীয় UCI ইঞ্জিন "%s" লোড করা হয়েছে এবং এটিকে আপনার ইঞ্জিন তালিকায় যুক্ত করেছে৷

অবস্থান: %s}
translate b DmRemoveConfirm {আপনার ইঞ্জিন তালিকা থেকে "%s" সরাতে চান?}
translate b DmRemoveConfirmFiles {আপনার ইঞ্জিন তালিকা থেকে "%s" সরাতে চান?

ডিস্কে ডাউনলোড করা ইঞ্জিন ফোল্ডারটি মুছতে হ্যাঁ ক্লিক করুন:
%s

শুধুমাত্র ইঞ্জিন তালিকা প্রিসেট অপসারণ করতে না ক্লিক করুন, অথবা এটি রাখতে বাতিল করুন।}
translate b DmRemoved {"%s" সরানো হয়েছে।}
translate b DmRemovedFolderLeft {আপনার ইঞ্জিন তালিকা থেকে "%s" সরানো হয়েছে, কিন্তু এর ফোল্ডার মুছে ফেলা যায়নি (ইঞ্জিন এখনও চলছে?) আপনি নিজেই এটি মুছে ফেলতে পারেন:
%s}
translate b DmInstallFailed {"%s" ইনস্টল করতে ব্যর্থ:

%s}
translate b DmStudyUrlEmpty {একটি Lichess স্টাডি URL/ID লিখুন (যেমন https://lichess.org/study/ZkCxh0nB) বা একটি তালিকা অধ্যয়ন URL।}
translate b DmStudyUrlInvalid {অচেনা অধ্যয়ন লিঙ্ক বা আইডি। একটি Lichess অধ্যয়ন URL/ID বা একটি তালিকা অধ্যয়ন URL (https://listudy.org/en/studies/...) আটকে দিন।}
translate b DmLichessUserEmpty {তাদের পাবলিক স্টাডি তালিকাভুক্ত করতে একটি Lichess ব্যবহারকারীর নাম লিখুন।}
translate b DmLichessUserNone {Lichess ব্যবহারকারী "%s" এর জন্য কোনো পাবলিক স্টাডি পাওয়া যায়নি।}
translate b DmLichessUserFound {লোড করা হয়েছে %d দ্বারা পাবলিক স্টাডিজ %s.}
translate b DmCancelCloseConfirm {একটি ডাউনলোড বর্তমানে চলছে৷ এটা বন্ধ করে ডাউনলোড ম্যানেজার বন্ধ করবেন?}
}
# end of english.tcl


############################################################
#
# Bengali tip of the day
# Machine-translated scaffold - please review and correct.

set tips(b) {
  {
    scidCommunity-এর 40 টির বেশি <a Index> সহায়তা পৃষ্ঠা </a> রয়েছে এবং বেশিরভাগ scidCommunity উইন্ডোতে <b>F1</b> কী টিপে সেই উইন্ডো সম্পর্কে সহায়তা পৃষ্ঠা তৈরি হবে।
  }
  {
    কিছু scidCommunity উইন্ডোতে (যেমন গেম তথ্য এলাকা, ডাটাবেস <a Switcher> সুইচার </a>) একটি ডান-মাউস বোতাম মেনু আছে। প্রতিটি উইন্ডোতে মাউসের ডান বোতাম টিপে দেখুন এটির একটি আছে কিনা এবং কী কী ফাংশন পাওয়া যায়।
  }
  {
    scidCommunity আপনাকে দাবা চালনায় প্রবেশের একাধিক উপায় অফার করে, আপনাকে বেছে নিতে দেয় কোনটি আপনার জন্য সবচেয়ে উপযুক্ত। আপনি মাউস ব্যবহার করতে পারেন (সরানোর পরামর্শ সহ বা ছাড়া) বা কীবোর্ড (সরানো সমাপ্তির সাথে বা ছাড়া)। বিস্তারিত জানার জন্য <a Moves>প্রবেশকারী দাবা চালনা </a> সহায়তা পৃষ্ঠাটি পড়ুন।
  }
  {
    আপনার যদি কয়েকটি ডেটাবেস থাকে যা আপনি প্রায়শই খোলেন, তবে প্রতিটির জন্য একটি <a Bookmarks>বুকমার্ক</a> যোগ করুন এবং তারপর আপনি বুকমার্ক মেনু ব্যবহার করে দ্রুত সেগুলি খুলতে সক্ষম হবেন৷
  }
  {
    আপনি <b>ফাইল</b> মেনুতে <b>Open Lichess Tournament</b> বৈশিষ্ট্যটি ব্যবহার করে রিয়েল-টাইমে বড় দাবা টুর্নামেন্টগুলি অনুসরণ করতে পারেন। scidCommunity স্বয়ংক্রিয়ভাবে আপনার জন্য লাইভ গেমগুলি নিরীক্ষণ এবং আপডেট করবে।
  }
  {
    আপনি <a PGN>PGN উইন্ডো</a> ব্যবহার করে বর্তমান গেমের সমস্ত চাল দেখতে পারেন (যেকোন ভিন্নতা এবং মন্তব্য সহ)। PGN উইন্ডোতে, আপনি এটিতে বাম মাউস বোতামটি ক্লিক করে যেকোনো পদক্ষেপে যেতে পারেন, অথবা সেই অবস্থানের পূর্বরূপ দেখতে মাঝখানে বা ডান মাউস বোতামটি ব্যবহার করতে পারেন।
  }
  {
    আপনি <a Switcher> ডাটাবেস সুইচার </a> উইন্ডোতে বাম মাউস বোতাম দিয়ে টেনে আনুন এবং ড্রপ ব্যবহার করে একটি ডাটাবেস থেকে অন্য ডাটাবেসে গেম কপি করতে পারেন।
  }
  {
    scidCommunity PGN ফাইল খুলতে পারে, এমনকি যদি সেগুলি Gzip দিয়ে সংকুচিত হয় (.gz ফাইলের নাম প্রত্যয় সহ)। PGN ফাইলগুলি শুধুমাত্র পড়ার জন্য খোলা হয়, তাই আপনি যদি scidCommunity-এ একটি PGN ফাইল সম্পাদনা করতে চান, একটি নতুন scidCommunity ডাটাবেস তৈরি করুন এবং <a Switcher> ডাটাবেস সুইচার </a> ব্যবহার করে PGN ফাইল গেমগুলি কপি করুন৷
  }
  {
    আপনার যদি একটি বড় ডাটাবেস থাকে যা আপনি প্রায়শই <a Tree>tree</a> উইন্ডোর সাথে ব্যবহার করেন, তাহলে ট্রি উইন্ডো ফাইল মেনু থেকে <b>ফিল ক্যাশে ফাইল </b> নির্বাচন করা মূল্যবান। এটি অনেক সাধারণ খোলার অবস্থানের জন্য গাছের পরিসংখ্যান মনে রাখবে, ডাটাবেসের জন্য গাছের অ্যাক্সেসকে দ্রুত করে তুলবে।
  }
  {
    <a Tree>tree</a> উইন্ডোটি আপনাকে বর্তমান অবস্থান থেকে চালানো সমস্ত চাল দেখাতে পারে, কিন্তু আপনি যদি এই অবস্থানে পৌঁছে যাওয়া সমস্ত সরানোর আদেশ দেখতে চান তবে আপনি একটি <a OpReport> খোলার প্রতিবেদন </a> তৈরি করে সেগুলি খুঁজে পেতে পারেন।
  }
  {
    অনলাইন সাইটগুলি থেকে আপনার নিজের গেমগুলি দ্রুত আমদানি করতে, <b>Import my Lichess</b> অথবা <b>Import my chess.com</b> <b>File</b> মেনু থেকে ব্যবহার করুন৷ সম্পূর্ণ মেটাডেটা সহ আপনার গেমগুলি ডাউনলোড করতে কেবল আপনার ব্যবহারকারীর নাম এবং একটি শুরুর তারিখ লিখুন৷
  }
  {
    <a GameList>গেম তালিকা </a> উইন্ডোতে, প্রতিটি কলামের শিরোনামের প্রস্থ সামঞ্জস্য করতে বাম বা ডান মাউস বোতাম টিপুন।
  }
  {
    সঙ্গে <a PInfo>প্লেয়ার তথ্য</a> উইন্ডো (এটি খোলার জন্য মূল উইন্ডো চেসবোর্ডের নীচে গেমের তথ্য অঞ্চলে যেকোন একজন খেলোয়াড়ের নামের উপর ক্লিক করুন), আপনি সহজেই সেট করতে পারেন <a Searches Filter>ফিল্টার</a> একটি নির্দিষ্ট খেলোয়াড়ের দ্বারা সমস্ত গেম ধারণ করার জন্য একটি নির্দিষ্ট ফলাফলের সাথে প্রদর্শিত যে কোনও মান ক্লিক করে <red>লাল টেক্সটে</red>.
  }
  {
    একটি খোলার অধ্যয়ন করার সময়, এটি একটি করতে খুব দরকারী হতে পারে <a Searches Board>বোর্ড অনুসন্ধান</a> সঙ্গে <b>প্যানস</b> বা <b>ফাইল</b> একটি গুরুত্বপূর্ণ ওপেনিং পজিশনের বিকল্প, কারণ এটি একই প্যান স্ট্রাকচারে পৌঁছানো অন্যান্য ওপেনিং প্রকাশ করতে পারে।
  }
  {
    গেমের তথ্য এলাকায় (চেসবোর্ডের নীচে), আপনি এটি কাস্টমাইজ করার জন্য একটি মেনু তৈরি করতে ডান মাউস বোতাম টিপুন। উদাহরণ স্বরূপ, আপনি scidCommunity কে পরবর্তী পদক্ষেপটি লুকিয়ে রাখতে পারেন যা একটি গেম খেলার মাধ্যমে প্রশিক্ষণের জন্য উপযোগী, যদিও চাল অনুমান করে।
  }
  {
    আপনি যদি প্রায়ই একটি বড় ডাটাবেসে প্রচুর ডাটাবেস <a Maintenance> রক্ষণাবেক্ষণ </a> করেন, আপনি <a Maintenance Cleaner> ক্লিনার </a> ব্যবহার করে একসাথে বেশ কয়েকটি রক্ষণাবেক্ষণের কাজ করতে পারেন।
  }
  {
    <a PGN>PGN উইন্ডো</a> আপনার বর্তমান গেমটি <b>Lichess.org</b> বা <b>Chess.com</b> এ আপলোড করার জন্য দ্রুত-অ্যাক্সেস বোতামগুলি বৈশিষ্ট্যযুক্ত। এটি আপনাকে অবিলম্বে তাদের শক্তিশালী ক্লাউড-ভিত্তিক ইঞ্জিন বিশ্লেষণ এবং ভাগ করে নেওয়ার বৈশিষ্ট্যগুলি ব্যবহার করতে দেয়৷
  }
  {
    আপনার যদি একটি বড় ডাটাবেস থাকে যেখানে বেশিরভাগ গেমের একটি ইভেন্ট তারিখ থাকে এবং আপনি গেমগুলি তারিখের ক্রমে চান, বিবেচনা করুন <a Sorting>বাছাই</a> তারিখ তারপর ইভেন্টের পরিবর্তে ইভেন্ট ডেট তারপর ইভেন্ট দ্বারা এটি, কারণ এটি একই টুর্নামেন্টে বিভিন্ন তারিখের সাথে গেমগুলিকে একসাথে রাখতে সাহায্য করবে (অবশ্যই তাদের সকলের একই ইভেন্ট তারিখ রয়েছে)।
  }
  {
    <a Maintenance Twins> টুইন গেম </a> মুছে ফেলার আগে, আপনার ডাটাবেস <a Maintenance Spellcheck> বানান পরীক্ষা </a> করা একটি ভাল ধারণা কারণ এটি scidCommunity আরও যমজদের খুঁজে বের করতে এবং তাদের মুছে ফেলার জন্য চিহ্নিত করতে সক্ষম করবে৷
  }
  {
    <a Flags>পতাকাগুলি</a> ডাটাবেস গেমগুলিকে চিহ্নিত করার জন্য উপযোগী যা আপনি পরবর্তী সময়ে অনুসন্ধান করতে চান, যেমন প্যান গঠন, কৌশল ইত্যাদি। আপনি একটি <a Searches Header> শিরোনাম অনুসন্ধান </a> দিয়ে পতাকা দ্বারা অনুসন্ধান করতে পারেন।
  }
  {
    একটি নির্দিষ্ট অবস্থানে পৌঁছে সবচেয়ে বিশিষ্ট গেমগুলি (উচ্চ-রেটযুক্ত প্রতিপক্ষের সাথে) খুঁজে পেতে, <a Tree>tree</a> উইন্ডোটি খুলুন এবং সেখান থেকে সেরা গেমের তালিকা খুলুন। আপনি এমনকি একটি নির্দিষ্ট ফলাফলের সাথে শুধুমাত্র গেমগুলি দেখানোর জন্য সেরা গেম তালিকা সীমাবদ্ধ করতে পারেন।
  }
  {
    <b>ChessDB.cn</b> ক্লাউড ডাটাবেসের সাথে পরামর্শ করতে <a PGN>PGN উইন্ডোতে </a> <b>chessdb ইঞ্জিন ট্রি </b> বোতামটি ব্যবহার করুন। এটি প্রায় কোনো খোলার জন্য বিলিয়ন প্রাক-বিশ্লেষিত অবস্থান এবং কম্পিউটার মূল্যায়ন ধারণ করে।
  }
  {
    গেমগুলির একটি বড় ডাটাবেস ব্যবহার করে একটি খোলার অধ্যয়ন করার একটি দুর্দান্ত উপায় হল <a Tree>tree</a> উইন্ডোতে প্রশিক্ষণ মোড চালু করা, তারপর কোন লাইনগুলি প্রায়শই ঘটে তা দেখতে ডাটাবেসের বিপরীতে খেলুন।
  }
  {
    যদি আপনার দুটি ডাটাবেস খোলা থাকে এবং দ্বিতীয় ডাটাবেস থেকে একটি গেম পরীক্ষা করার সময় প্রথম ডাটাবেসের <a Tree>tree</a> পরিসংখ্যান দেখতে চান, তাহলে প্রথম ডাটাবেসে লক করতে ট্রি উইন্ডোতে <b>Lock</b> বোতাম টিপুন এবং তারপরে দ্বিতীয় বেসে স্যুইচ করুন।
  }
  {
    <a Tmt> টুর্নামেন্ট ফাইন্ডার </a> শুধুমাত্র একটি নির্দিষ্ট টুর্নামেন্ট খোঁজার জন্যই উপযোগী নয়, একটি নির্দিষ্ট খেলোয়াড় সম্প্রতি কোন টুর্নামেন্টে প্রতিদ্বন্দ্বিতা করেছে তা দেখতে বা একটি নির্দিষ্ট দেশে খেলা শীর্ষ টুর্নামেন্টগুলি ব্রাউজ করতেও ব্যবহার করা যেতে পারে।
  }
  {
    <a Searches Material>Material/Pattern</a> সার্চ উইন্ডোতে অনেকগুলি সাধারণ প্যাটার্ন সংজ্ঞায়িত করা হয়েছে যেগুলি আপনি ওপেনিং বা মিডলগেম অধ্যয়নের জন্য দরকারী বলে মনে করতে পারেন।
  }
  {
    <a Searches Material>Material/Pattern</a> সার্চ উইন্ডোতে একটি নির্দিষ্ট বস্তুগত পরিস্থিতির জন্য অনুসন্ধান করার সময়, যেখানে অনুসন্ধান করা পরিস্থিতি শুধুমাত্র সংক্ষিপ্তভাবে ঘটেছে এমন গেমগুলিকে নির্মূল করার জন্য অন্তত কয়েকটি অর্ধ-চালের জন্য মেলে এমন গেমগুলিতে অনুসন্ধান সীমাবদ্ধ করা প্রায়ই উপযোগী।
  }
  {
    আপনি যদি 7 বা তার কম টুকরো নিয়ে একটি এন্ডগেমে পৌঁছান, তাহলে ক্লিক করুন <b>টেবিল বেস</b> এর মধ্যে বোতাম <a PGN>পিজিএন উইন্ডো</a> Lichess endgame tablebases থেকে নিখুঁত বিশ্লেষণ পেতে.
  }
  {
    যদি আপনার কাছে একটি গুরুত্বপূর্ণ ডাটাবেস থাকে যা আপনি দুর্ঘটনাক্রমে পরিবর্তন করতে চান না, এটি খোলার পরে <b>ফাইল</b> মেনু থেকে <b>Read-Only...</b> নির্বাচন করুন, অথবা এর ফাইলের অনুমতিগুলিকে শুধুমাত্র-পঠন করার জন্য পরিবর্তন করুন৷
  }
  {
    আপনি যদি XBoard বা WinBoard ব্যবহার করেন (বা অন্য কিছু দাবা প্রোগ্রাম যা ক্লিপবোর্ডে স্ট্যান্ডার্ড FEN স্বরলিপিতে একটি দাবা অবস্থান অনুলিপি করতে পারে) এবং তার বর্তমান দাবা অবস্থানটি scidCommunity-এ অনুলিপি করতে চান, সবচেয়ে দ্রুত এবং সহজ উপায় হল নির্বাচন করা <b>কপি অবস্থান</b> XBoard/WinBoard-এর ফাইল মেনু থেকে, তারপর <b>স্টার্ট বোর্ড পেস্ট করুন</b> scidCommunity-এর সম্পাদনা মেনু থেকে।
  }
  {
    একটি <a Searches Header> শিরোনাম অনুসন্ধানে </a>, প্লেয়ার/ইভেন্ট/সাইট/রাউন্ডের নামগুলি কেস-সংবেদনশীল এবং একটি নামের যে কোনও জায়গায় মেলে৷ আপনি "উদ্ধৃতিগুলির মধ্যে" অনুসন্ধান পাঠ্য প্রবেশ করে পরিবর্তে একটি কেস-সংবেদনশীল ওয়াইল্ডকার্ড অনুসন্ধান করতে পারেন (কোথায় "?" = যেকোনো একক অক্ষর এবং "*" = শূন্য বা তার বেশি অক্ষর)। উদাহরণস্বরূপ, বেলজিয়ামে খেলা কিন্তু বেলগ্রেডে নয় এমন সমস্ত গেম খুঁজে পেতে সাইটের ক্ষেত্রে "*BEL" (উদ্ধৃতি অক্ষর সহ) টাইপ করুন৷
  }
  {
    আপনি যদি একটি গেমের পরে খেলা সমস্ত চাল না হারিয়ে একটি মুভ সংশোধন করতে চান, তাহলে <a Import>Import</a> উইন্ডোটি খুলুন, <b>বর্তমান গেম পেস্ট করুন</b> বোতাম টিপুন, ভুল পদক্ষেপটি সম্পাদনা করুন এবং তারপরে <b>Import</b> টিপুন৷
  }
  {
    আপনার যদি একটি ECO শ্রেণীবিভাগ ফাইল লোড করা থাকে, তাহলে আপনি <b>Identify opening </b> দিয়ে <b>Game</b> মেনুতে (শর্টকাট: Ctrl+Shift+D) দিয়ে বর্তমান গেমের গভীরতম শ্রেণীবদ্ধ অবস্থানে যেতে পারেন।
  }
  {
    ব্যবহার করে বিশ্বজুড়ে সর্বশেষ গেমগুলির সাথে আপ টু ডেট থাকুন <b>TWIC গেম ডাউনলোড করুন</b> মধ্যে <b>টুলস</b> মেনু এটি স্বয়ংক্রিয়ভাবে ডাউনলোড করে এবং এখান থেকে সর্বশেষ সাপ্তাহিক PGN খোলে <b>দাবাতে সপ্তাহ</b>.
  }
  {
    আপনি যদি একটি ফাইল খোলার আগে এর আকার বা এটির সর্বশেষ পরিবর্তনের তারিখ পরীক্ষা করতে চান তবে এটি খুলতে <a Finder> ফাইল ফাইন্ডার </a> ব্যবহার করুন।
  }
  {
    একটি <a OpReport> উদ্বোধনী প্রতিবেদন </a> একটি নির্দিষ্ট অবস্থান সম্পর্কে আরও জানার জন্য দুর্দান্ত। আপনি দেখতে পাচ্ছেন এটি কতটা ভাল স্কোর করে, এটি ঘন ঘন ছোট ড্র এবং সাধারণ অবস্থানগত থিমের দিকে নিয়ে যায় কিনা।
  }
  {
    আপনি <a Comment>মন্তব্য সম্পাদক</a> ব্যবহার করার প্রয়োজন ছাড়াই কিবোর্ড শর্টকাট সহ বর্তমান মুভ বা অবস্থানে সবচেয়ে সাধারণ টীকা চিহ্ন (!, !?, +=, ইত্যাদি) যোগ করতে পারেন -- উদাহরণস্বরূপ, টাইপ করুন "!" তারপর রিটার্ন কী যোগ করতে একটি "!" টীকা প্রতীক। বিস্তারিত জানার জন্য <a Moves>এন্টারিং চেস চাল </a> সহায়তা পৃষ্ঠাটি দেখুন।
  }
  {
    আপনি যদি <a Tree> ট্রি</a> দিয়ে একটি ডাটাবেসে খোলার স্থানগুলি ব্রাউজ করছেন, তাহলে আপনি পরিসংখ্যান উইন্ডো (শর্টকাট: Ctrl+I) খোলার মাধ্যমে বর্তমান ওপেনিংটি সাম্প্রতিককালে এবং উচ্চ-রেটপ্রাপ্ত খেলোয়াড়দের মধ্যে কতটা ভাল স্কোর করছে তার একটি দরকারী ওভারভিউ দেখতে পাবেন।
  }
  {
    পরে ক <a Searches>অনুসন্ধান</a>, আপনি চেপে ধরে সব মিলে যাওয়া গেমগুলি সহজেই ব্রাউজ করতে পারেন <b>Ctrl</b> এবং টিপে <b>উপরে</b> বা <b>নিচে</b> পূর্ববর্তী বা পরবর্তী লোড করার জন্য কী <a Searches Filter>ফিল্টার</a> খেলা
  }
  {
    বিকল্প মেনুতে প্রাসঙ্গিক এন্ট্রি চেক করে উইন্ডোজ ডক করা যেতে পারে। ট্যাবগুলিকে একটি নোটবুক থেকে অন্য নোটবুকে টেনে এনে ফেলে দেওয়া যেতে পারে এবং ট্যাব উইজেটে ডান ক্লিক করে বিন্যস্ত করা যেতে পারে।
  }
}
