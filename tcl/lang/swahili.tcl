### swahili.tcl:
#  
proc setLanguage_Z {} {

# File menu:
menuText Z File "Faili" 0
menuText Z FileNew "Mpya..." 0 {Unda hifadhidata mpya ya Scid}
menuText Z FileOpen "Fungua..." 0 {Fungua hifadhidata iliyopo ya Scid}
menuText Z FileClose "Funga" 0 {Funga hifadhidata amilifu ya Scid}
menuText Z FileFinder "Mpataji" 0 {Fungua dirisha la Kitafuta Faili}
menuText Z FileBookmarks "Alamisho" 0 {Menyu ya vialamisho}
menuText Z FileBookmarksAdd "Ongeza Alamisho" 0 \
  {Alamisha mchezo wa sasa wa hifadhidata na msimamo}
menuText Z FileBookmarksFile "Alamisho ya Faili" 0 \
  {Weka alamisho kwa mchezo na nafasi ya sasa}
menuText Z FileBookmarksEdit "Hariri Alamisho..." 0 \
  {Hariri menyu za alamisho}
menuText Z FileBookmarksList "Onyesha Folda kama Orodha Moja" 0 \
  {Onyesha folda za alamisho kama orodha moja, si menyu ndogo}
menuText Z FileBookmarksSub "Onyesha Folda kama Menyu ndogo" 0 \
  {Onyesha folda za alamisho kama menyu ndogo, sio orodha moja}
menuText Z FileMaint "Matengenezo" 0 {Zana za matengenezo ya hifadhidata ya Scid}
menuText Z FileMaintWin "Dirisha la matengenezo" 0 \
  {Fungua/funga dirisha la matengenezo ya hifadhidata ya Scid}
menuText Z FileMaintCompact "Hifadhidata Kompakt..." 0 \
  {Database files Compact, kuondoa michezo ilifutwa na majina outnyttjade}
menuText Z FileMaintClass "Michezo ya ECO-Classify..." 2 \
  {Rejesha msimbo wa ECO wa michezo yote}
menuText Z FileMaintSort "Panga Hifadhidata..." 0 \
  {Panga michezo yote kwenye hifadhidata}
menuText Z FileMaintDelete "Futa Michezo Pacha..." 0 \
  {Tafuta michezo pacha na uiweke ili ifutwe}
menuText Z FileMaintTwin "Dirisha la kusahihisha pacha" 0 \
  {Fungua/sasisha kidirisha cha kusahihisha Pacha}
menuText Z FileMaintName "Tahajia ya Jina" 0 {Zana za kuhariri na tahajia}
menuText Z FileMaintNameEditor "Jina Mhariri" 0 \
  {Fungua/funga dirisha la kihariri cha jina}
menuText Z FileMaintNamePlayer "Kagua Majina ya Wachezaji..." 11 \
  {Kagua majina ya wachezaji kwa kutumia faili ya kikagua tahajia}
menuText Z FileMaintNameEvent "Kagua Majina ya Matukio..." 11 \
  {Kagua majina ya matukio kwa kutumia faili ya kikagua tahajia}
menuText Z FileMaintNameSite "Kagua Majina ya Tovuti..." 11 \
  {Kagua majina ya tovuti kwa kutumia faili ya kikagua tahajia}
menuText Z FileMaintNameRound "Kagua Majina ya Mzunguko..." 11 \
  {Kagua majina ya duru ya tahajia kwa kutumia faili ya kikagua tahajia}
menuText Z FileReadOnly "Kusoma pekee..." 0 \
  {Chukulia hifadhidata ya sasa kama ya kusoma tu, kuzuia mabadiliko}
menuText Z FileSwitch "Badili hadi Hifadhidata" 0 \
  {Badili hadi hifadhidata tofauti iliyofunguliwa}
menuText Z FileOpenLichessTournament "Fungua Mashindano ya Lichess" 0 {Pakua na ufungue michezo ya matangazo ya moja kwa moja ya mashindano ya Lichess}
menuText Z FileImportLichess "Ingiza Lichess yangu" 0 {Ingiza michezo kutoka kwa akaunti yako ya Lichess}
menuText Z FileImportChessCom "Ingiza chess.com yangu" 0 {Ingiza michezo kutoka kwa akaunti yako ya chess.com}
menuText Z FileExit "Utgång" 1 {Ondoka kwa Scid}
menuText Z FileMaintFixBase "Msingi wa ukarabati" 0 {Jaribu kurekebisha msingi ulioharibika}

# Edit menu:
menuText Z Edit "Hariri" 0
menuText Z EditAdd "Ongeza Tofauti" 0 {Ongeza tofauti katika hatua hii kwenye mchezo}
menuText Z EditDelete "Futa Tofauti" 0 {Futa tofauti kwa hoja hii}
menuText Z EditFirst "Fanya Tofauti ya Kwanza" 5 \
  {Tangaza tofauti ili uwe wa kwanza kwenye orodha}
menuText Z EditMain "Kuza Tofauti kwa Mstari Mkuu" 21 \
  {Kuza tofauti kuwa mstari mkuu}
menuText Z EditStrip "Ukanda" 3 {Ondoa maoni au tofauti kutoka kwa mchezo huu}
menuText Z EditUndo "Tendua" 0 {Tendua mabadiliko ya mchezo uliopita}
menuText Z EditRedo "Rudia" 0 {Rudia mabadiliko ya mchezo uliopita}
menuText Z EditStripComments "Maoni" 0 \
  {Ondoa maoni na vidokezo vyote kutoka kwa mchezo huu}
menuText Z EditStripCommentsNotAnnos "Maoni, si vidokezo" 0 \
  {Ondoa maoni lakini uhifadhi vidokezo (NAGs) kutoka kwa mchezo huu}
menuText Z EditStripVars "Tofauti" 0 {Ondoa tofauti zote kutoka kwa mchezo huu}
menuText Z EditStripAll "Maoni na Tofauti" 0 \
  {Ondoa maoni yote, vidokezo na tofauti kutoka kwa mchezo huu}
menuText Z EditStripBegin "Inasonga kutoka mwanzo" 1 \
  {Strip inasonga tangu mwanzo wa mchezo}
menuText Z EditStripEnd "Inasonga hadi mwisho" 0 \
  {Strip inasonga hadi mwisho wa mchezo}
menuText Z EditReset "Clipbase Tupu" 0 \
  {Weka upya clipbase ili iwe tupu kabisa}
menuText Z EditCopy "Nakili Mchezo Huu kwenye Clipbase" 0 \
  {Nakili mchezo huu kwenye hifadhidata ya Clipbase}
menuText Z EditPaste "Bandika Mchezo wa Clipbase wa Mwisho" 0 \
  {Bandika mchezo unaotumika wa Clipbase hapa}
menuText Z EditPastePGN "Bandika maandishi ya Ubao wa kunakili kama mchezo wa PGN..." 18 \
  {Tafsiri maandishi ya ubao wa kunakili kama mchezo katika nukuu za PGN na ubandike hapa}
menuText Z EditNullMove "Null Hoja" 0 {Ingiza hoja batili (ruka hoja)}
menuText Z EditSetup "Sanidi Bodi ya Kuanza..." 0 \
  {Weka nafasi ya kuanza kwa mchezo huu}
menuText Z EditCopyBoard "Nakili Nafasi" 6 \
  {Nakili ubao wa sasa katika nukuu ya FEN kwenye uteuzi wa maandishi (ubao wa kunakili)}
menuText Z EditPasteBoard "Bandika Ubao wa Kuanza" 12 \
  {Weka ubao wa kuanza kutoka kwa uteuzi wa maandishi wa sasa (ubao wa kunakili)}
menuText Z ConfigureScid "Mapendeleo..." 0 {Sanidi chaguo zote za SCID}

# Game menu:
menuText Z Game "Mchezo" 0
menuText Z GameNew "Mchezo Mpya" 0 {Weka upya kwa mchezo tupu}
menuText Z GameFirst "Pakia Mchezo wa Kwanza" 5 {Pakia mchezo wa kwanza uliochujwa}
menuText Z GamePrev "Pakia Mchezo Uliopita" 5 {Pakia mchezo uliopita uliochujwa}
menuText Z GameReload "Pakia Upya Mchezo wa Sasa" 3 \
  {Pakia upya mchezo huu, ukitupilia mbali mabadiliko yoyote yaliyofanywa}
menuText Z GameNext "Pakia Mchezo Unaofuata" 7 {Pakia mchezo unaofuata uliochujwa}
menuText Z GameLast "Pakia Mchezo wa Mwisho" 8 {Pakia mchezo wa mwisho uliochujwa}
menuText Z GameRandom "Pakia Mchezo wa Nasibu" 8 {Pakia mchezo uliochujwa bila mpangilio}
menuText Z GameNumber "Pakia Nambari ya Mchezo..." 5 \
  {Pakia mchezo kwa kuweka nambari yake}
menuText Z GameReplace "Hifadhi: Badilisha mchezo..." 6 \
  {Okoa mchezo huu, ukibadilisha toleo la zamani}
menuText Z GameAdd "Hifadhi: Ongeza Mchezo Mpya..." 6 \
  {Hifadhi mchezo huu kama mchezo mpya katika hifadhidata}
menuText Z GameDelete "Futa Mchezo" 0 {Geuza kufuta bendera ya mchezo wa sasa}
menuText Z GameDeepest "Tambua Ufunguzi" 0 \
  {Nenda kwenye nafasi ya ndani kabisa ya mchezo iliyoorodheshwa kwenye kitabu cha ECO}
menuText Z GameGotoMove "Nenda kwa Hoja Nambari..." 5 \
  {Nenda kwa nambari maalum ya kusonga katika mchezo wa sasa}
menuText Z GameNovelty "Tafuta Novelty..." 7 \
  {Tafuta hatua ya kwanza ya mchezo huu ambayo haijacheza hapo awali}
menuText Z PlayTournament "Cheza Mashindano..." 0 \
    {Cheza mashindano ya injini}

# Search Menu:
menuText Z Search "Tafuta" 0
menuText Z SearchQuickFind "Utafutaji wa Haraka..." 0 {Tafuta amri, madirisha, hifadhidata, fursa, injini, mapendeleo na usaidizi}
menuText Z SearchReset "Weka upya Kichujio" 0 {Weka upya kichujio ili michezo yote ijumuishwe}
menuText Z SearchResetAll "Weka upya Vichujio katika Hifadhidata Zote Zilizofunguliwa" 0 {Jumuisha kila mchezo kwenye kichujio cha kila hifadhidata}
menuText Z SearchNegate "Punguza Kichujio" 0 {Punguza kichujio ili kujumuisha michezo isiyojumuishwa pekee}
menuText Z SearchCurrent "Bodi ya Sasa..." 0 {Tafuta nafasi ya sasa ya bodi}
menuText Z SearchHeader "Kijajuu..." 0 {Tafuta kwa Kichwa (mchezaji, tukio, nk) habari}
menuText Z SearchMaterial "Nyenzo/Muundo..." 0 {Tafuta muundo wa nyenzo au ubao}
menuText Z SearchMoves "Inasonga..." 0 {Tafuta mlolongo wa hatua katika mstari kuu}
menuText Z SearchCQL "CQL..." 0 {Tafuta kwa hoja ya Chess Query Language}
menuText Z SearchComments "Tafuta Maoni..." 0 {Tafuta maoni ya michezo kwenye kichujio cha sasa}
menuText Z SearchUsing "Kwa kutumia Faili ya Utafutaji..." 0 {Tafuta kwa kutumia faili ya SearchOptions}

# Windows menu:
menuText Z Windows "Windows" 0
menuText Z WindowsComment "Mhariri wa Maoni" 0 {Fungua/funga kihariri cha maoni}
menuText Z WindowsGList "Orodha ya Mchezo" 0 {Fungua/funga dirisha la orodha ya mchezo}
menuText Z WindowsPGN "Dirisha la PGN" 0 \
  {Fungua/funga dirisha la PGN (nukuu ya mchezo).}
menuText Z WindowsPList "Kitafuta Mchezaji" 2 {Fungua/funga kitafuta mchezaji}
menuText Z WindowsTmt "Mtafutaji wa Mashindano" 2 {Fungua/funga kitafuta mashindano}
menuText Z WindowsSwitcher "Kibadilisha hifadhidata" 0 \
  {Fungua/funga kidirisha cha Kubadilisha Hifadhidata}
menuText Z WindowsMaint "Dirisha la matengenezo" 0 \
  {Fungua/funga dirisha la Matengenezo}
menuText Z WindowsECO "Kivinjari cha ECO" 0 {Fungua/funga dirisha la Kivinjari cha ECO}
menuText Z WindowsStats "Dirisha la Takwimu" 0 \
  {Fungua/funga dirisha la takwimu za kichujio}
menuText Z WindowsTree "Dirisha la mti" 0 {Fungua / funga dirisha la Mti}
menuText Z WindowsBook "Dirisha la Kitabu" 0 {Fungua/funga dirisha la Kitabu}
menuText Z WindowsCorrChess "Dirisha la Mawasiliano" 0 {Fungua/funga dirisha la Mawasiliano}
menuText Z WindowsGraph "Grafu ya Uchambuzi" 0 {Fungua dirisha la Grafu na nyakati za hatua na tathmini}
menuText Z WindowsWebInterface "Kiolesura cha Wavuti" 0 {Anzisha kiolesura cha wavuti na uifungue kwenye kivinjari chako cha wavuti (hutumikia folda yako ya msingi na hifadhidata zilizotumiwa hivi majuzi)}
menuText Z WindowsWebStop "Acha Kiolesura cha Wavuti" 1 {Acha kiolesura cha wavuti}
menuText Z WindowsPresentationBoard "Bodi ya Uwasilishaji" 0 {Fungua/funga dirisha la ubao pekee linalofuata ubao kuu, kwa projekta au skrini ya pili}
menuText Z WindowsPresentationFreeze "Kufungia Bodi ya Wasilisho" 0 {Simamisha/rejesha ubao wa wasilisho, ili mchezo uweze kuangaziwa bila hadhira kuuona}
translate Z PresentationFrozen {Iliyogandishwa - ubao wa uwasilishaji haufuati}

menuText Z WindowsEPD "Dirisha la EPD..." 0 {Fungua dirisha la mhariri wa EPD (faili ya nafasi).}

# EPD window:
translate Z EpdPasteAnal {Uchambuzi wa Bandika}
translate Z EpdSortOpcodes {Panga Opcodes}
translate Z EpdAddPosition {Ongeza Nafasi}
translate Z EpdFindPos {Pata Nafasi katika Mchezo}
translate Z EpdAnalPosition {Changanua Vyeo...}
translate Z EpdStripOpcodes {Misimbo ya Ukanda...}
translate Z EpdAnnotateTime {Sekunde kwa kila nafasi}
translate Z EpdCountBestMoves {Hesabu hatua bora zaidi}
translate Z EpdSaveLog {Hifadhi matokeo kwenye faili}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate Z EpdAnalysisTitle {Uchambuzi wa EPD}
translate Z EpdAnalysisRunning {Uchambuzi mwingine wa EPD tayari unaendelea.}
translate Z EpdAnalysisMinTime {Muda wa uchambuzi lazima uwe angalau sekunde 1.}
translate Z EpdAnalysisStartFailed {Imeshindwa kuanzisha injini ya uchanganuzi: %s}
translate Z EpdAnalysisError {Hitilafu ya uchanganuzi wa EPD: %s}
translate Z EpdAnalysisStopped {Uchambuzi umesimamishwa.}
translate Z EpdAnalysisStopping {Inasimamisha...}
translate Z EpdEngineNotStarted {injini haikuanza utafutaji}
translate Z EpdEngineNoResult {injini haikurudi matokeo}
translate Z EpdSearchAlreadyRunning {utafutaji tayari unaendeshwa}
translate Z EpdNoEngineConfigured {hakuna injini iliyosanidiwa}
translate Z EpdOnlyUci {Injini za UCI pekee ndizo zinazotumika}
translate Z EpdEngineDisconnected {injini imekatika}
translate Z EpdEngineNoAnswer {injini haikujibu}
translate Z EpdDontSave {Usihifadhi}
translate Z EpdReadOnly {kusoma tu}
translate Z EpdAltered {imebadilishwa}
translate Z EpdNoMoves {hakuna hatua}
translate Z positions {nafasi}
translate Z EpdDeleteRow {Futa safu mlalo}
translate Z EpdCloseWarning {Faili hii ya EPD imebadilishwa.\nJe, ungependa kuihifadhi?}
translate Z EpdDeletePosition {Futa Nafasi}
translate Z EpdCopyRecord {Nakili Rekodi}
translate Z EpdPasteRecord {Bandika Rekodi}

# Tools menu:
menuText Z Tools "Zana" 0
menuText Z ToolsConfigureEngines "Sanidi Injini" 10 {Dhibiti usanidi wa injini}
menuText Z ToolsEngineWindow "Dirisha la injini..." 0 {Fungua dirisha la injini ya chess}
menuText Z ToolsCross "Inaweza kubadilika" 0 {Onyesha jedwali la mashindano kwa mchezo huu}
menuText Z ToolsFilterGraph "Rel. Kichujio cha Grafu" 12 {Fungua/funga kidirisha cha grafu ya kichujio kwa thamani jamaa}
menuText Z ToolsAbsFilterGraph "Abs. Kichujio cha Grafu" 7 {Fungua/funga dirisha la grafu ya kichujio kwa thamani kamili}
menuText Z ToolsOpReport "Ripoti ya Ufunguzi" 0 {Tengeneza ripoti ya ufunguzi kwa nafasi ya sasa}
menuText Z ToolsOpenBaseAsTree "Fungua msingi kama mti ..." 0   {Fungua msingi na uitumie kwenye dirisha la Mti}
menuText Z ToolsOpenRecentBaseAsTree "Fungua msingi wa hivi karibuni kama mti" 0   {Fungua msingi wa hivi karibuni na uitumie kwenye dirisha la Mti}
menuText Z ToolsTracker "Kifuatilia Kipande"  6 {Fungua dirisha la Tracker ya kipande}
menuText Z ToolsTraining "Mafunzo"  0 {Vyombo vya mafunzo (mbinu, fursa, ...)}
menuText Z ToolsPlayVsEngine "Cheza dhidi ya Injini"  0 {Cheza mchezo dhidi ya injini ya chess}
menuText Z ToolsTrainOpenings "Ufunguzi"  0 {Treni na repertoire}
menuText Z ToolsTrainTactics "Mbinu"  0 {Tatua mbinu}
menuText Z ToolsTrainFindBestMove "Tafuta hoja bora zaidi"  0 {Tafuta hoja bora zaidi}
menuText Z ToolsTrainFics "Cheza kwenye FICS"  0 {Cheza kwenye freechess.org}
menuText Z ToolsEngineTournament "Mashindano ya injini"  0 {Anzisha mashindano kati ya injini za chess}
menuText Z ToolsTimeAnalysis "Uchambuzi wa Wakati" 0 {Onyesha grafu ya saa ya mchezo wa sasa}
menuText Z ToolsBookTuning "Urekebishaji wa kitabu" 0 {Urekebishaji wa kitabu}
menuText Z ToolsCtgConvert "Badilisha CTG to OBR..." 0 {Badilisha kitabu cha ChessBase CTG kuwa kitabu cha OpenBook Rich (.obr).}
menuText Z ToolsOpeningBuilder "Inafungua Mjenzi..." 0 {Ongeza kwenye mchezo wazi, kutoka kwa nafasi ya ubao, mistari ya repertoire kusoma}
menuText Z ToolsRapidAnnotate "Dokeza kutoka kwa grafu ya alama" 0 {Andika tathmini na maelezo ya grafu ya alama ya injini kwenye mchezo wa sasa (Ctrl+Shift+A)}
menuText Z ToolsDownloadTWIC "Pakua Michezo ya TWIC" 0 {Pakua michezo ya hivi punde ya The Week In Chess (TWIC).}
menuText Z ToolsConnectHardware "Unganisha Vifaa" 8 {Unganisha maunzi ya nje}

menuText Z ToolsPInfo "Taarifa za Mchezaji"  0 \
  {Fungua/sasisha dirisha la Taarifa za Mchezaji}
menuText Z ToolsPlayerReport "Ripoti ya Mchezaji..." 3 \
  {Tengeneza ripoti ya mchezaji}
menuText Z ToolsRating "Grafu ya Ukadiriaji" 0 \
  {Grafu historia ya ukadiriaji wa wachezaji wa sasa wa mchezo}
menuText Z ToolsExpCurrent "Hamisha Mchezo wa Sasa" 8 \
  {Andika mchezo wa sasa kwa faili ya maandishi}
menuText Z ToolsExpCurrentPGN "Hamisha Mchezo kwa Faili ya PGN..." 15 \
  {Andika mchezo wa sasa kwenye faili ya PGN}
menuText Z ToolsExpCurrentHTML "Hamisha Mchezo kwa Faili ya HTML..." 15 \
  {Andika mchezo wa sasa kwenye faili ya HTML}
menuText Z ToolsExpCurrentHTMLJS "Hamisha Mchezo kwa HTML na faili ya JavaScript..." 15 {Andika mchezo wa sasa kwa faili ya HTML na JavaScript}
menuText Z ToolsExpCurrentRTF "Hamisha Mchezo kwa Faili ya RTF..." 15 \
  {Andika mchezo wa sasa kwenye faili ya RTF inayohifadhi umbizo la maoni}
menuText Z ToolsExpFilter "Hamisha Michezo Yote ya Vichujio" 1 \
  {Andika michezo yote iliyochujwa kwenye faili ya maandishi}
menuText Z ToolsExpFilterPGN "Hamisha Kichujio hadi Faili ya PGN..." 17 \
  {Andika michezo yote iliyochujwa kwenye faili ya PGN}
menuText Z ToolsExpFilterHTML "Hamisha Kichujio hadi Faili ya HTML..." 17 \
  {Andika michezo yote iliyochujwa kwenye faili ya HTML}
menuText Z ToolsExpFilterHTMLJS "Hamisha Kichujio kwa HTML na Faili ya JavaScript..." 17 {Andika michezo yote iliyochujwa kwenye faili ya HTML na JavaScript}
menuText Z ToolsExpFilterRTF "Hamisha Kichujio hadi Faili ya RTF..." 17 \
  {Andika michezo yote iliyochujwa kwenye faili ya RTF inayohifadhi umbizo la maoni}
menuText Z ToolsExpFilterCB "Hamisha Kichujio kwa ChessBase..." 17 \
  {Andika michezo yote iliyochujwa kwenye hifadhidata mpya ya ChessBase}
menuText Z ToolsImportOne "Ingiza Mchezo Mmoja wa PGN..." 0 \
  {Ingiza mchezo kutoka kwa maandishi ya PGN}
menuText Z ToolsImportFile "Ingiza Michezo kutoka kwa Faili za PGN..." 7 {Ingiza michezo kutoka kwa faili za PGN}
menuText Z ToolsImportExportFolder "Ingiza/Hamisha Folda ya Hifadhidata..." 0 \
  {Badili kila faili ya PGN na ChessBase kwenye folda kuwa hifadhidata ya Scid, au kila hifadhidata ya Scid kuwa ChessBase moja.}
menuText Z DbImportLumbra "Ingiza Lumbra Gigabase" 7 {Ingiza Gigabase ya Lumbra kwenye hifadhidata mpya au wazi, kuruka michezo ambayo tayari inayo}
menuText Z DbImportAjedrezCorr "Ingiza Mawasiliano ya Ajedrez" 8 {Pakua michezo ya mawasiliano ya Ajedrez Data kwenye hifadhidata mpya au wazi, ukiruka michezo ambayo tayari inayo}
menuText Z DbImportAjedrezOTB "Ingiza Ajedrez OTB" 16 {Pakua michezo ya ubaoni ya Ajedrez Data kwenye hifadhidata mpya au wazi, ukiruka michezo ambayo tayari inayo.}
menuText Z DbImportMillionBase "Ingiza MillionBase" 7 {Pakua MillionBase 3.45 kwenye hifadhidata mpya au wazi, ukiruka michezo ambayo tayari inayo}
menuText Z ToolsDownloadManager "Kidhibiti cha Upakuaji..." 0 {Pakua injini, injini za wingu, hifadhidata na masomo}
menuText Z FileImportRTF "Ingiza Mchezo wa RTF..." 0 \
  {Ingiza mchezo kutoka kwa faili ya RTF iliyoundwa na scidCommunity}
menuText Z ToolsStartEngine1 "Anza injini 1" 13  {Anza injini 1}
menuText Z ToolsStartEngine2 "Anza injini 2" 13  {Anza injini 2}
menuText Z ToolsCaptureBoard "Nasa Bodi ya Sasa..." 5  {Hifadhi ubao wa sasa kama picha.}

# Play menu
menuText Z Play "Cheza" 0
menuText Z LichessPuzzles "Mafumbo ya Lichess" 0 {Tatua mafumbo ya Lichess kwa maingiliano}
menuText Z Woodpecker "Mbinu ya Kigogo" 0 {Mbinu za mafunzo katika mizunguko: seti sawa, haraka kila wakati}

# --- Correspondence Chess
menuText Z CCResign "Kujiuzulu" 1 {Kujiuzulu (sio kupitia barua pepe)}
menuText Z CCClaimDraw "Dai Droo" 6 {Tuma hoja na udai droo (sio kupitia barua pepe)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText Z Options "Chaguo" 0
menuText Z OptionsBoardGraphics "Viwanja..." 0 {Chagua maumbo kwa miraba}
translate Z OptionsBGW {Chagua muundo wa miraba}
translate Z OptionsBoardGraphicsText {Chagua faili za picha za miraba nyeupe na nyeusi:}
menuText Z OptionsBoardNames "Majina yangu ya wachezaji..." 0 {Hariri majina ya wachezaji wangu}
menuText Z OptionsExport "Inasafirisha nje" 0 {Badilisha chaguo za kuhamisha maandishi}
menuText Z OptionsExportPGNText "Nakala ya faili ( PGN)." 0
menuText Z OptionsExportHTMLText "Nakala ya faili ya HTML" 0
menuText Z OptionsFonts "Fonti" 0 {Badilisha fonti}
menuText Z OptionsFontsRegular "Kawaida" 0 {Badilisha fonti ya kawaida}
menuText Z OptionsFontsMenu "Menyu" 0 {Badilisha fonti ya menyu}
menuText Z OptionsFontsSmall "Ndogo" 0 {Badilisha fonti ndogo}
menuText Z OptionsFontsTiny "Kidogo" 0 {Badilisha fonti ndogo}
menuText Z OptionsFontsFixed "Imerekebishwa" 0 {Badilisha fonti ya upana usiobadilika}
menuText Z OptionsGInfo "Habari za Mchezo" 0 {Chaguzi za habari za mchezo}
menuText Z OptionsLanguage "Lugha" 0 {Chagua lugha ya menyu}
menuText Z OptionsMovesTranslatePieces "Tafsiri vipande" 0 {Tafsiri herufi ya kwanza ya vipande}
menuText Z OptionsMovesHighlightLastMove "Angazia hatua ya mwisho" 0 {Angazia hatua ya mwisho}
menuText Z OptionsMovesHighlightLastMoveDisplay "Onyesha Mraba" 0 {Onyesha hatua ya mwisho Angazia}
menuText Z OptionsMovesHighlightLastMoveWidth "Upana" 0 {Unene wa mstari}
menuText Z OptionsMovesHighlightLastMoveColor "Rangi" 0 {Rangi ya mstari}
menuText Z OptionsMovesHighlightLastMoveArrow "Onyesha Mshale" 0 {Onyesha Kishale chenye Kuangazia}
menuText Z OptionsMovesHighlightLastMoveNag "Onyesha alama za maelezo" 0
menuText Z OptionsMovesHighlightLastMoveEval "Onyesha alama za tathmini" 0
menuText Z OptionsMoves "Inasonga" 0 {Hamisha chaguzi za kuingia}
menuText Z OptionsGamelist "Orodha ya mchezo" 0 {Chaguzi za orodha ya mchezo}
menuText Z OptionsMovesAnimate "Muda wa Uhuishaji" 1 \
  {Weka muda unaotumika kuhuisha miondoko}
menuText Z OptionsMovesDelay "Kuchelewa kwa Muda wa Kucheza Kiotomatiki..." 1 \
  {Weka kuchelewa kwa muda kwa modi ya kucheza kiotomatiki}
menuText Z OptionsMovesCoord "Kuratibu Ingizo la Kusogeza" 0 \
  {Kubali ingizo la kuhamisha la mtindo wa kuratibu (k.m. "g1f3")}
menuText Z OptionsMovesSuggest "Onyesha Hatua Zilizopendekezwa" 0 \
  {Washa/zima pendekezo la kusogeza}
menuText Z OptionsShowVarPopup "Onyesha tofauti dirisha" 0 {Washa/zima onyesho la dirisha la mabadiliko}
menuText Z OptionsRepetitionAlert "Arifa za marudio" 0 {Jinsi ya kutangaza msimamo unaorudiwa}
menuText Z OptionsRepetitionOff "Imezimwa" 0 {Usitangaze marudio}
menuText Z OptionsRepetitionBanner "Bango" 0 {Onyesha bango lisilozuia ambalo hufifia lenyewe}
menuText Z OptionsRepetitionDialog "kidirisha ibukizi" 0 {Onyesha kidirisha cha modal ambacho lazima kiondolewe}
translate Z RepetitionTwice {Kurudia mara 2}
translate Z RepetitionThreefold {Chora - Mara 3 kurudia}
menuText Z OptionsMovesSpace "Ongeza nafasi baada ya nambari ya kuhamisha" 0 {Ongeza nafasi baada ya nambari ya kuhamisha}
menuText Z OptionsMovesEngineMoveNumbers "Hamisha nambari kwenye Dirisha la Injini" 0 {Onyesha nambari za kusogeza kwenye mistari ya Dirisha la Injini}
menuText Z OptionsMovesLichess "Muundo wa Lichess/ChessBase kwa Maelezo" 0 {Tumia umbizo la Lichess/ChessBase kwa alama za mraba na mishale}
menuText Z OptionsMovesKey "Kukamilika kwa Kibodi" 0 \
  {Washa/zima ukamilishaji wa kusogeza kibodi kiotomatiki}
menuText Z OptionsMovesShowVarArrows "Onyesha Vishale kwa Tofauti" 0 {Washa/zima vishale vinavyoonyesha mienendo katika tofauti}
menuText Z OptionsMovesShowEngineVariationArrows "Onyesha Vishale kwa Tofauti za Injini" 0 {Washa/zima vishale vinavyoonyesha njia tofauti za injini katika hali ya multiPV}
menuText Z OptionsMovesGlossOfDanger "Mwangaza wa Hatari Wenye Msimbo wa Rangi" 0 {Washa/zima gloss yenye msimbo wa rangi ya hatari}
translate Z OptionsGlistWheelRows {Safu kwa kila noti ya gurudumu}
translate Z OptionsMovesTreeDepth {Dirisha Chaguomsingi la Kusogeza kwa Miti}
translate Z OptionsMovesEnginePvLength {Urefu wa onyesho la PV ya injini}
translate Z OptionsMovesEngineHistory {Onyesha historia ya utafutaji wa injini}
menuText Z OptionsNumbers "Muundo wa Nambari" 0 {Chagua muundo wa nambari}
menuText Z OptionsTheme "Mandhari" 0 {Badilisha mwonekano wa kiolesura}
menuText Z OptionsWindows "Windows" 0 {Chaguzi za dirisha}
menuText Z OptionsSounds "Sauti" 2 {Sanidi sauti za tangazo la kusonga}
menuText Z OptionsResources "Rasilimali..." 0 {Chagua faili za rasilimali na folda}
menuText Z OptionsWindowsDock "Dirisha la kizimbani" 0 {Madirisha ya kituo (inahitaji kuanza tena)}
menuText Z OptionsQuickFindBar "Onyesha Upau wa Kupata Haraka" 5 {Onyesha au ufiche upau wa utafutaji wa Tafuta Haraka juu ya dirisha kuu}
menuText Z OptionsWindowsSaveLayout "Hifadhi mpangilio" 0 {Hifadhi mpangilio}
menuText Z OptionsWindowsRestoreLayout "Rejesha mpangilio" 0 {Rejesha mpangilio}
menuText Z OptionsResetGeometry "Weka upya Jiometri ya Dirisha" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText Z OptionsLayoutDefault "1 (chaguo-msingi)" 0
menuText Z OptionsWindowsShowGameInfo "Onyesha habari za mchezo" 0 {Onyesha habari za mchezo}
menuText Z OptionsWindowsAutoLoadLayout "Pakia mpangilio wa kwanza kiotomatiki" 0 {Pakia mpangilio wa kwanza kiotomatiki wakati wa kuanza}
menuText Z OptionsECO "Faili ya ECO" 7 {Pakia faili ya uainishaji wa ECO}
menuText Z OptionsSpell "Faili ya Kagua Tahajia" 11 \
  {Pakia faili ya Scid ya kukagua tahajia}
menuText Z OptionsTable "Orodha ya Msingi wa Jedwali" 10 \
  {Chagua faili ya msingi wa meza; meza zote kwenye saraka yake zitatumika}
menuText Z OptionsRecent "Faili za Hivi Karibuni" 0 {Badilisha idadi ya faili za hivi majuzi zinazoonyeshwa kwenye menyu ya Faili}
menuText Z OptionsBooksDir "Orodha ya vitabu" 0 {Inaweka saraka ya vitabu vya ufunguzi}
menuText Z OptionsTacticsBasesDir "Saraka ya misingi" 0 {Huweka saraka ya misingi ya mbinu (mafunzo).}
menuText Z OptionsPhotosDir "Saraka ya picha" 0 {Huweka saraka ya misingi ya picha}
menuText Z OptionsThemeDir "Faili ya Mandhari"  0 {Pakia faili ya kifurushi cha mandhari ya GUI}
translate Z OptionsThemeOmarchy {Fuata mandhari ya Omarchy}
menuText Z OptionsSave "Hifadhi Chaguo" 0 "Save all settable options to the file $::optionsFile"
menuText Z OptionsAutoSave "Chaguo za Hifadhi Kiotomatiki unapotoka" 0 \
  {Hifadhi chaguo zote kiotomatiki unapoondoka kwenye Scid}

# Help menu:
menuText Z Help "Msaada" 0
menuText Z HelpContents "Yaliyomo" 0 {Onyesha ukurasa wa yaliyomo ya usaidizi}
menuText Z HelpIndex "Kielezo" 0 {Onyesha ukurasa wa faharasa wa usaidizi}
menuText Z HelpGuide "Mwongozo wa Haraka" 0 {Onyesha ukurasa wa usaidizi wa mwongozo wa haraka}
menuText Z HelpHints "Vidokezo" 0 {Onyesha ukurasa wa msaada wa vidokezo}
menuText Z HelpContact "Maelezo ya Mawasiliano" 1 {Onyesha ukurasa wa usaidizi wa maelezo ya mawasiliano}
menuText Z HelpTip "Kidokezo cha Siku" 0 {Onyesha kidokezo muhimu cha Scid}
menuText Z HelpStartup "Dirisha la Kuanzisha" 0 {Onyesha dirisha la kuanza}
menuText Z HelpAbout "Kuhusu" 0 {Habari kuhusu ScidCommunity}
menuText Z UpdateCheck "Angalia Usasisho" 0 {Angalia toleo jipya la scidCommunity}
translate Z UpdateChecking "Inatafuta masasisho..."
translate Z UpdateUpToDate "Unatumia toleo jipya zaidi la scidCommunity (%s)."
translate Z UpdateAvailable "Toleo jipya la scidCommunity linapatikana: %s\n\nKwa sasa unaendesha %s."
translate Z UpdateDownloadInstall "Pakua na Usakinishe"
translate Z UpdateViewRelease "Tazama Vidokezo vya Kutolewa"
translate Z UpdateNotNow "Sio Sasa"
translate Z UpdateCheckFailed "scidCommunity haikuweza kuangalia masasisho. Tafadhali angalia muunganisho wako wa intaneti na ujaribu tena."
translate Z UpdateInstallConfirm "Jumuiya ya scid %s itapakuliwa na kusakinishwa.\n\nscidJumuiya itafunga upakuaji utakapokamilika, kisha utekeleze kisakinishi."
translate Z UpdateDownloading "Inapakua scidCommunity %s..."
translate Z UpdateDownloaded "Imepakuliwa %s"
translate Z UpdateDownloadFailed "Imeshindwa kupakua sasisho. Tafadhali jaribu tena baadaye."

# Toolbar tooltips:
menuText Z RotateBoard "Zungusha ubao" 0 {Zungusha ubao}

# Game info box popup menu:
menuText Z GInfoHideNext "Ficha Inayofuata" 0
menuText Z GInfoMaterial "Onyesha Thamani za Nyenzo" 0
menuText Z GInfoFEN "Onyesha FEN" 5
menuText Z GInfoMarks "Onyesha Viwanja na Mishale ya Rangi" 5
menuText Z GInfoWrap "Funga Mistari Mirefu" 0
menuText Z GInfoFullComment "Onyesha Maoni Kamili" 10
menuText Z GInfoPhotos "Onyesha Picha" 5
menuText Z GInfoTBNothing "Meza: Hakuna" 12
menuText Z GInfoTBResult "Meza: Matokeo Pekee" 12
menuText Z GInfoTBAll "Meza: Matokeo na Hatua Bora" 19
menuText Z GInfoDelete "(Un)Futa Mchezo Huu" 4
menuText Z GInfoMark "(Un)Weka Mchezo Huu" 4
menuText Z GInfoInformant "Sanidi maadili ya mtoa habari" 0

# General buttons:
translate Z QuickFindShortcutHint {Ctrl+K}
translate Z QuickFindCatAll {Wote}
translate Z QuickFindCatCmd {Amri}
translate Z QuickFindCatWin {Windows}
translate Z QuickFindCatDb {Hifadhidata}
translate Z QuickFindCatChess {Michezo na ECO}
translate Z QuickFindCatPlay {Cheza na Injini}
translate Z QuickFindCatPref {Mapendeleo}
translate Z QuickFindCatHelp {Msaada}
translate Z QuickFindSecCmd {Amri na Menyu}
translate Z QuickFindSecWin {Windows & Paneli}
translate Z QuickFindSecDb {Hifadhidata, Faili na Alamisho}
translate Z QuickFindSecChess {Michezo, Wachezaji na Ufunguzi (ECO)}
translate Z QuickFindSecPlay {Injini, Cheza na Mafunzo}
translate Z QuickFindSecPref {Mapendeleo}
translate Z QuickFindSecHelp {Msaada}
translate Z QuickFindPrefixCmd {> Amri}
translate Z QuickFindPrefixWin {kushinda: Windows}
translate Z QuickFindPrefixDb {db: Hifadhidata}
translate Z QuickFindPrefixEco {eco: Ufunguzi}
translate Z QuickFindPrefixPlayer {mchezaji: Wachezaji}
translate Z QuickFindPrefixGame {mchezo: Michezo}
translate Z QuickFindPrefixEng {Kiingereza: Injini}
translate Z QuickFindPrefixPref {Pref: Mapendeleo}
translate Z QuickFindPrefixHelp {? Msaada}
translate Z QuickFindViewList {Orodha}
translate Z QuickFindViewGrid {Gridi}
translate Z QuickFindShowMore {Onyesha zaidi (+%d)}
translate Z QuickFindShowLess {Onyesha kidogo}
translate Z QuickFindSuggested {Imependekezwa}
translate Z QuickFindScopedPrefixes {Viambishi awali}
translate Z QuickFindRecentSearches {Utafutaji wa Hivi Karibuni}
translate Z QuickFindClearHistory {Wazi}
translate Z QuickFindNoHistory {Hakuna utafutaji wa hivi majuzi}
translate Z QuickFindNoResults {Hakuna vipengee vinavyolingana}
translate Z QuickFindCountAll {%d matokeo}
translate Z QuickFindCountTop {Juu %d ya %d}
translate Z QuickFindEmptyHint {Hakuna zinazolingana zilizopatikana. Jaribu neno kuu lingine au ubadili kategoria.}
translate Z QuickFindFooterHint {↑↓ Abiri · Ingiza Wazi · Kichujio cha Kichupo · Esc Funga}
translate Z QuickFindBadgeOpen {Fungua}
translate Z QuickFindFocusWindow {Kuzingatia au kuonyesha}
translate Z QuickFindOpenWindow {Fungua dirisha}
translate Z QuickFindActive {Inayotumika}
translate Z QuickFindSearchGamesFmt {Tafuta Michezo katika Hifadhidata ya Sasa: ​​%s}
translate Z QuickFindSearchGamesSub {Chuja hifadhidata ya sasa na ufungue Orodha ya Michezo}
translate Z QuickFindUciEngine {Injini ya UCI · Anza uchanganuzi}
translate Z QuickFindReasonPlayMode {Hali ya kucheza}
translate Z QuickFindReasonNotRunning {Sio kukimbia}
translate Z QuickFindReasonClipbase {Clipbase}
translate Z QuickFindReasonReadOnly {Kusoma pekee}
translate Z QuickFindReasonNoGame {Hakuna mchezo uliopakiwa}
translate Z QuickFindReasonEmptyDb {Hifadhidata tupu}
translate Z QuickFindReasonUnavailable {Haipatikani}

translate Z LichessOpenExplore {Lichess OpenExplore}
translate Z LichessTitle {Lichess Ufunguzi Explorer}
translate Z LichessApiTokenReq {Ishara ya API ya Lichess (inahitajika):}
translate Z LichessDatabase {Hifadhidata:}
translate Z LichessMasters {Mabwana}
translate Z LichessGames {Michezo ya Lichess}
translate Z LichessPlayer {Mchezaji}
translate Z LichessNumMoves {Idadi ya hatua:}
translate Z LichessTopGames {Michezo maarufu:}
translate Z LichessRecentGames {Michezo ya hivi majuzi:}
translate Z LichessSinceYear {Tangu mwaka:}
translate Z LichessUntilYear {Hadi mwaka:}
translate Z LichessSinceMonth {Tangu (YYYY-MM):}
translate Z LichessUntilMonth {Hadi (YYYY-MM):}
translate Z LichessTimeControls {Vidhibiti vya Wakati}
translate Z LichessRatingGroups {Vikundi vya Ukadiriaji}
translate Z LichessPlayerName {Jina la mtumiaji la mchezaji:}
translate Z LichessPlayerColor {Rangi ya mchezaji:}
translate Z LichessWhite {Nyeupe}
translate Z LichessBlack {Nyeusi}
translate Z LichessGameModes {Njia za Mchezo}
translate Z LichessRated {Imekadiriwa}
translate Z LichessCasual {Kawaida}
translate Z LichessTokenRequired {Tokeni ya API ya Lichess inahitajika.\n\nKuanzia Machi 2026, Lichess inahitaji tokeni ya API ili kufikia Kichunguzi Ufunguzi. Tafadhali weka tokeni yako katika sehemu ya "Lichess API Token" hapo juu.\n\nUnaweza kuunda tokeni katika: https://lichess.org/account/oauth/token}
translate Z LichessPlayerRequired {Tafadhali ingiza jina la mtumiaji la Lichess kwa hifadhidata ya Mchezaji.}
translate Z LichessQuerying {Inauliza Lichess Inafungua Kivinjari...}
translate Z LichessFailedQuery {Imeshindwa kuuliza Lichess Opening Explorer:\n%s}
translate Z LichessPositionNotFound {Nafasi haijapatikana katika hifadhidata ya %s.\n\nAPI imerudi:\n%s}
translate Z LichessResultsTitle {Lichess Ufunguzi Explorer - %s Hifadhidata}
translate Z LichessSummaryInfo {Jumla: %s michezo |  Ushindi mweupe: %s (%s%%) |  Michoro: %s (%s%%) |  Washindi weusi: %s (%s%%)}
translate Z LichessNoGamesFound {Hakuna michezo iliyopatikana kwa nafasi hii.}
translate Z LichessMoves {Harakati:}
translate Z LichessColMove {Mwendo}
translate Z LichessColWhite {Nyeupe}
translate Z LichessColDraws {Droo}
translate Z LichessColBlack {Nyeusi}
translate Z LichessColTotal {Jumla}
translate Z LichessColWinPct {Shinda%}
translate Z LichessColAvgRating {Ukadiriaji Wastani}
translate Z LichessColECO {ECO}
translate Z LichessColOpening {Ufunguzi}
translate Z LichessTopGamesTitle {Michezo Maarufu:}
translate Z LichessRecentGamesTitle {Michezo ya Hivi Punde:}
translate Z LichessColWinner {Mshindi}
translate Z LichessColWhiteRating {Ukadiriaji wa W}
translate Z LichessColBlackRating {B.Ukadiriaji}
translate Z LichessColDate {Tarehe}
translate Z LichessLoadGameConfirm {Pakia mchezo %s dhidi ya %s (ID: %s) kwenye msingi wa kunakili?}
translate Z LichessLoadGameTitle {Mchezo wa Kupakia}
translate Z LichessFetchGameFailed {Imeshindwa kuleta mchezo %s:\n%s}
translate Z LichessGameNotFound {Mchezo %s haupatikani kwenye Lichess.}
translate Z LichessImportFailed {Imeshindwa kuleta mchezo:\n%s}
translate Z LichessGameLoaded {Mchezo umepakiwa kwenye clipbase.}

# Lichess Puzzles
translate Z LichessPuzzlesTitle {Mafumbo ya Lichess}
translate Z LichessPuzzlesDailyTitle {Mafumbo ya Kila Siku}
translate Z LichessPuzzlesQuerying {Kuuliza mafumbo ya Lichess...}
translate Z LichessPuzzlesFailed {Imeshindwa kuuliza mafumbo ya Lichess:\n%s}
translate Z LichessPuzzlesParseError {Imeshindwa kuchanganua data ya mafumbo}
translate Z LichessPuzzlesLoadError {Imeshindwa kupakia nafasi ya chemshabongo}
translate Z LichessPuzzlesSolve {Zamu yako! Tafuta hatua bora zaidi.}
translate Z LichessPuzzlesCorrect {Hatua nzuri!}
translate Z LichessPuzzlesWrong {Hiyo sio hoja -- jaribu kitu kingine.}
translate Z LichessPuzzlesBestMove {Hoja bora!  Endelea...}
translate Z LichessPuzzlesSolved {Fumbo limetatuliwa! Hongera!}
translate Z LichessPuzzlesPlaying {Inatatua fumbo...}
translate Z LichessPuzzlesStop {Acha}
translate Z LichessPuzzlesNew {Fumbo Mpya}
translate Z LichessPuzzlesHint {Pata Dokezo}
translate Z LichessPuzzlesViewSolution {Tazama Suluhisho}
translate Z LichessPuzzlesHintMsg {Angalia kipande kwenye %s.}
translate Z LichessPuzzlesSolutionMsg {Suluhisho:\n%s}
translate Z LichessPuzzlesDifficulty {Ugumu:}
translate Z LichessPuzzlesDiffEasiest {Rahisi kabisa}
translate Z LichessPuzzlesDiffEasier {Rahisi zaidi}
translate Z LichessPuzzlesDiffNormal {Kawaida}
translate Z LichessPuzzlesDiffHarder {Ngumu zaidi}
translate Z LichessPuzzlesDiffHardest {Ngumu kabisa}
translate Z LichessPuzzlesColor {Cheza kama:}
translate Z LichessPuzzlesNextColor {Rangi inayofuata ya fumbo:}
translate Z LichessPuzzlesSideToMove {Upande wa kusonga}
translate Z LichessPuzzlesSolvedTitle {Fumbo Limetatuliwa!}
translate Z LichessPuzzlesTheme {Mandhari:}
translate Z LichessPuzzlesMix {Mchanganyiko wenye afya}
translate Z LichessPuzzlesId {Kitambulisho cha chemshabongo}
translate Z LichessPuzzlesPlays {Inacheza}
translate Z LichessPuzzlesThemes {Mandhari}
translate Z LichessPuzzlesPerf {Aina}
translate Z LichessPuzzlesClock {Saa}
translate Z LichessPuzzlesRated {Imekadiriwa}
translate Z LichessPuzzlesGame {Mchezo}
translate Z LichessPuzzlesNoNew {Hakuna mafumbo mapya yaliyopatikana kwa mipangilio hii.\n\nJaribu kubadilisha mandhari, ugumu au rangi ya mafumbo.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate Z ObuilderTitle {Kufungua Mjenzi}
translate Z ObuilderIntro {Inaongeza kwa mchezo wazi, kutoka kwa nafasi ya ubao, mistari muhimu ya kusoma. Hifadhidata ya michezo inatoa hatua: wako ndio wachezaji hodari huchagua, wa mpinzani ndio una uwezekano wa kukutana nao. Tathmini za injini za wingu la Lichess huziangalia na kubaini ni wapi kila laini inaishia. Hatua ambazo tayari zimesalia kwenye mchezo.}
translate Z ObuilderRepertoire {Repertoire}
translate Z ObuilderLevel {Chanjo}
translate Z ObuilderLevelTip {Ni majibu mangapi ya wapinzani ambayo faili inashughulikia. Haichagui mienendo yako: Wastani wa Elo wa wapinzani wako na mtindo huchagua. Maandalizi ya haraka: mistari michache ya kuangalia kabla ya mchezo. Klabu: majibu yalikutana mara nyingi. Mashindano: faili ya kusoma na kucheza kutoka. Encyclopedic: majibu adimu pia. Kila chaguo hujaza sehemu za Kina.}
translate Z ObuilderLevelDesc_quick {Majibu makuu pekee, ya kuangalia kabla ya mchezo: hadi %s mistari, %s huenda kwa kina}
translate Z ObuilderLevelDesc_club {Majibu utakayokutana nayo mara nyingi zaidi: hadi %s mistari, %s huenda kwa kina}
translate Z ObuilderLevelDesc_tournament {Pia majibu yasiyo ya kawaida, ili wapinzani wachache waweze kukushangaza: hadi mistari %s, %s inasonga ndani zaidi.}
translate Z ObuilderLevelDesc_encyclopedic {Karibu kila kitu kinachochezwa, majibu ya nadra pia: hadi %s mistari, %s huenda kwa kina}
translate Z ObuilderLevel_quick {Maandalizi ya haraka}
translate Z ObuilderLevel_club {Klabu}
translate Z ObuilderLevel_tournament {Mashindano}
translate Z ObuilderLevel_encyclopedic {Encyclopedic}
translate Z ObuilderCustom {Desturi}
translate Z ObuilderOppElo {Wapinzani wako wastani Elo}
translate Z ObuilderOppEloHelp {Je, utakutana na wachezaji wenye nguvu zaidi? Inua Chanjo, sio Elo.}
translate Z ObuilderOppEloTip {Ukadiriaji wa wastani wa wapinzani unaotarajia: kwa tukio moja, tukio hilo; vinginevyo ile ya wapinzani wa mwaka wako wa mwisho. Inaamua pande zote mbili. Majibu yao yanapimwa kwenye michezo ya hivi karibuni ya wapinzani ndani ya pointi 200; kadiri hizi zilivyo chache, ndivyo hifadhidata nzima inavyohesabiwa. Hatua zako ndizo zilizochaguliwa na wachezaji wa angalau daraja hili (kutoka 2400 kwenda juu: kati ya angalau 2400, juu ya kwamba michezo ni michache sana). Faili inashikilia dhidi ya wapinzani wenye nguvu zaidi: wanaiacha mara chache kuliko wastani. 0 = kila mpinzani.}
translate Z ObuilderStyle {Mtindo wa hatua zako}
translate Z ObuilderStyle_main {Mistari kuu}
translate Z ObuilderStyleDesc_main {Hatua ambazo wachezaji wenye nguvu hucheza zaidi}
translate Z ObuilderStyleTip_main {Katika kila hatua zako, ile inayochezwa mara nyingi zaidi katika michezo ambapo upande wako umekadiriwa angalau Elo ya wapinzani wako (Mahiri: Kiwango cha chini cha Elo kwa miondoko yangu).}
translate Z ObuilderStyle_trending {Zinazovuma}
translate Z ObuilderStyleDesc_trending {Ni wachezaji gani wenye nguvu huchagua zaidi katika miaka ya hivi karibuni}
translate Z ObuilderStyleTip_trending {Hatua iliyo na mgao wa juu zaidi kati ya michezo ya wachezaji hodari wa miaka iliyopita (Mahiri: Miaka ya hivi majuzi).}
translate Z ObuilderStyle_sidelines {Kando}
translate Z ObuilderStyleDesc_sidelines {Imechezwa kidogo lakini hatua za sauti: zinamshangaza mpinzani}
translate Z ObuilderStyleTip_sidelines {Kusonga kwa 2-15% ya michezo ambayo ni nzuri angalau kama hatua kuu: kwa tathmini ya wingu (kati ya 0.3 ya bora) wakati kuna mchezo, mwingine kijani au ! /!? kitabu kusogeza, vinginevyo alama iliyosahihishwa kwa idadi ya michezo na utendaji kuwa wa juu.}
translate Z ObuilderStyle_sharp {Mkali}
translate Z ObuilderStyleDesc_sharp {Nafasi ngumu na matokeo ya kuamua}
translate Z ObuilderStyleTip_sharp {Sare chache na alama ya angalau 45%; wafalme waliokaa juu ya mbawa tofauti wanampendelea.}
translate Z ObuilderStyle_gambits {Michezo}
translate Z ObuilderStyleDesc_gambits {Nyenzo iliyotolewa kwa ajili ya hatua na maendeleo}
translate Z ObuilderStyleTip_gambits {Pamoja na muendelezo uliochezwa zaidi upande wako ni angalau pawn chini ndani ya nusu-hatua chache; lazima bado ipate angalau 42 % na, pamoja na tathmini ya wingu, isiwe mbaya zaidi ya takriban -0.7.}
translate Z ObuilderStyle_solid {Imara}
translate Z ObuilderStyleDesc_solid {Nafasi za utulivu, kubadilishana na hatari kidogo}
translate Z ObuilderStyleTip_solid {Sare nyingi, alama ya angalau 48% na vipande vilivyobadilishwa ndani ya hatua chache za nusu.}
translate Z ObuilderStyleFallback {Katika nafasi za %s mtindo haukusogezwa: Mistari kuu ilitumika hapo.}
translate Z ObuilderSources {Vyanzo}
translate Z ObuilderDatabase {Hifadhidata ya kumbukumbu}
translate Z ObuilderDatabaseTip {Michezo ambayo takwimu zinatoka. Hifadhidata ya dirisha la Mti wazi huchaguliwa kwanza.}
translate Z ObuilderDatabaseHelp {Muhimu: kila hatua na asilimia hutoka kwa michezo yake. Kubwa na hivi karibuni zaidi, ni bora zaidi.}
translate Z ObuilderBook {Kitabu}
translate Z ObuilderBookTip {Kitabu cha OpenBook Rich (.obr) kinahukumu hatua: nyekundu na ? /?! wale hawachaguliwi kamwe, kijani na! /!? ndio huhesabiwa kama sauti kwa Mipaka. Kitabu chochote, Polyglot (.bin) pia, kinatoa hatua yako ya mwisho ya mstari ambapo hifadhidata haina michezo.}
translate Z ObuilderNoBook {Hakuna kitabu}
translate Z ObuilderOtherBook {Nyingine...}
translate Z ObuilderNoBookHint {Michezo na tathmini ya wingu huamua peke yake. Bora zaidi ni kitabu cha ChessBase .ctg, kinachoashiria hatua nzuri na mbaya (Zana: Badilisha CTG hadi OBR); bila moja, Elo2400.bin inakuja na programu.}
translate Z ObuilderObrHint {Hatua inazotia alama kuwa mbaya hazichaguliwi kamwe, zile inazotia alama kuwa nzuri zinahesabiwa kama kando ya sauti.}
translate Z ObuilderBinHint {Humalizia mstari ambapo hifadhidata haina michezo: Elo2400.bin na kile wachezaji zaidi ya 2400 walichagua. Kitabu bora zaidi ni ChessBase .ctg, ambacho pia huashiria hatua nzuri na mbaya: Zana: Badilisha CTG hadi OBR.}
translate Z ObuilderBookMove {kitabu}
translate Z ObuilderCloudEval {Tathmini ya wingu ya Lichess}
translate Z ObuilderCloudEvalHelp {Maoni ya injini kuhusu Sidelines, Gambits na mwisho wa kila mstari. Nafasi (FEN) zinatumwa kwa lichess.org.}
translate Z ObuilderCloudEvalTip {Bure na bila akaunti. Inatumika kwa ubora wa Mistari ya Kando na Gambi, ishara ya tathmini mwishoni mwa kila mstari, na hatua yako ya mwisho ambapo hifadhidata haina michezo. Nafasi za kina mara nyingi hazipo; bila mtandao faili hujengwa hata hivyo.}
translate Z ObuilderEvalDown {Lichess hakujibu: faili ilijengwa bila tathmini ya wingu.}
translate Z ObuilderEvalMove {tathmini ya wingu}
translate Z ObuilderReplyStats {Andika ni mara ngapi kila jibu linachezwa}
translate Z ObuilderReplyStatsHelp {Ambapo tu mpinzani ana jibu zaidi ya moja, kwa mfano: 3.Bc4 {Nf6 52%, Bc5 43% (michezo 52919)}}
translate Z ObuilderReplyStatsTip {Maoni kabla ya majibu hukuambia kwa haraka jinsi kila moja inachezwa. Nambari ni zile za hifadhidata nzima siku ya ujenzi, kama kwenye dirisha la Mti; mpangilio ni ule wa mistari, kwanza majibu yanayowezekana zaidi leo kutoka kwa wapinzani wako (tazama Elo yao): moja ambayo imepita jibu lililochezwa zaidi hapo awali inasema "hivi majuzi mbele yake". Izima kwa nukuu safi, kwa mfano ikiwa faili itaingia kwenye mask.}
translate Z ObuilderAdvanced {Advanced}
translate Z ObuilderOpt_pCutoff {Kizingiti cha uwezekano}
translate Z ObuilderOptHelp_pCutoff {Jibu la mpinzani linajumuishwa tu ikiwa angalau sehemu hii ya michezo kutoka kwa nafasi ya kuanzia itaifikia. Chini = faili kubwa zaidi.}
translate Z ObuilderOptTip_pCutoff {Kushiriki huhesabu tu chaguo la mpinzani: hatua zako mwenyewe hazipunguzi. Thamani ya maandalizi ya haraka hutoa mistari mifupi michache, Mashindano ni faili ya mchezaji wa mashindano.}
translate Z ObuilderOpt_minGames {Kiwango cha chini cha michezo}
translate Z ObuilderOptHelp_minGames {Jibu linalochezwa katika michezo michache haliingii: ni machache sana ya kutofautisha tabia kutoka kwa bahati mbaya.}
translate Z ObuilderOptTip_minGames {Imehesabiwa katika hifadhidata yote ya marejeleo. Jibu lililochezwa zaidi ni ubaguzi: mstari unaendelea nalo hadi kiwango cha chini cha michezo kwa hatua zako.}
translate Z ObuilderOpt_minGamesMine {Kiwango cha chini cha michezo kwa hatua zako}
translate Z ObuilderOptHelp_minGamesMine {Moja ya hatua zako ni mgombea ikiwa tu wachezaji hodari wameicheza angalau mara nyingi hivi. Kwa michezo machache mstari unasimama.}
translate Z ObuilderOptTip_minGamesMine {Ikiwa hakuna hatua inayoifikia kati ya michezo ya wachezaji wenye nguvu, michezo yote ya hifadhidata hutumiwa.}
translate Z ObuilderOpt_maxPly {Upeo wa kina}
translate Z ObuilderOptHelp_maxPly {Nusu-hatua zaidi ya nafasi ya kuanzia.}
translate Z ObuilderOptTip_maxPly {Mstari unaosimama kwa zamu yako bado utapata hatua yako mwishoni.}
translate Z ObuilderOpt_maxLines {Upeo wa mistari}
translate Z ObuilderOptHelp_maxLines {Kofia kwenye idadi ya mistari: zile zinazowezekana zaidi huhifadhiwa.}
translate Z ObuilderOptTip_maxLines {Mistari hupandwa kutoka kwa nafasi inayowezekana zaidi ya kwanza, kwa hivyo kofia hupunguza zile adimu popote zilipo.}
translate Z ObuilderOpt_maxReplies {Majibu kwa kila nafasi}
translate Z ObuilderOptHelp_maxReplies {Ni wapinzani wangapi hujibu zaidi kwa kila nafasi.}
translate Z ObuilderOptTip_maxReplies {Majibu yanayochezwa zaidi huja kwanza.}
translate Z ObuilderOpt_myAlternatives {Njia zako mbadala}
translate Z ObuilderOptHelp_myAlternatives {Chaguo la pili kwa upande wako, karibu na hoja yako kuu.}
translate Z ObuilderOptTip_myAlternatives {0 = hoja moja tu. Njia mbadala huanza na uwezekano wake kuongezeka kwa uzito chini, hivyo mistari yake ni fupi.}
translate Z ObuilderOpt_altFactor {Uzito wa njia mbadala}
translate Z ObuilderOptHelp_altFactor {Kati ya 0 na 1: chini, mistari mifupi ya chaguo zako za pili.}
translate Z ObuilderOptTip_altFactor {Uwezekano wa mbadala ni uwezekano wa nafasi mara ya uzito huu.}
translate Z ObuilderOpt_theoryElo {Kiwango cha chini cha Elo kwa hatua zangu}
translate Z ObuilderOptHelp_theoryElo {Hatua zako zimechaguliwa kutoka kwa michezo ya wachezaji waliokadiriwa angalau hii. 0 = Elo wapinzani wako.}
translate Z ObuilderOptTip_theoryElo {Kwa 0 inafuata wastani wa wapinzani wako Elo, hadi 2400. Andika nambari ili ujifunze kutoka kwa wachezaji wenye nguvu zaidi kuliko wale unaokutana nao.}
translate Z ObuilderOpt_trendYears {Miaka ya hivi karibuni}
translate Z ObuilderOptHelp_trendYears {Ni miaka mingapi ya hivi majuzi inayohesabiwa kuwa ya sasa, kwa majibu ya mpinzani na kwa mtindo wa Kuvuma.}
translate Z ObuilderOptTip_trendYears {Imehesabiwa kurudi kutoka mwaka wa sasa. Mitindo hubadilika: jibu la kawaida miaka ishirini iliyopita huenda lisipatikane leo.}
translate Z ObuilderOpt_modelGames {Michezo ya mfano}
translate Z ObuilderOptHelp_modelGames {Huhitimisha kila mstari kwa mchezo wa kujifunza kutoka kwao, ulioshinda kwa upande wako (sare ambayo hakuna ushindi ina thamani kubwa).}
translate Z ObuilderOptTip_modelGames {Wanaopendelea ni wachezaji wenye nguvu, juu ya yote kwa upande wako na dhidi ya mpinzani sio dhaifu sana, na miaka ya hivi karibuni. Mchezo uliopotea hauonyeshwa kamwe.}
translate Z ObuilderOpt_extendMain {Endelea mistari}
translate Z ObuilderOptHelp_extendMain {Chini ya kizingiti mstari unaendelea na jibu lililochezwa zaidi badala ya kuacha.}
translate Z ObuilderOpt_extendFloor {Jinsi mistari inaendelea}
translate Z ObuilderOptHelp_extendFloor {Mstari unaendelea chini ya kizingiti wakati uwezekano wake ni angalau sehemu hii ya kizingiti.}
translate Z ObuilderOptTip_extendFloor {Mistari adimu huanza karibu nayo na kuishia mapema kuliko ile kuu. Juu = mistari mifupi; 0 = hadi kina cha juu zaidi.}
translate Z ObuilderOptTip_extendMain {Kizingiti kisha huamua wapi matawi ya faili; mistari inaendelea kwa muda, ndivyo inavyowezekana zaidi.}
translate Z ObuilderCriticals {Ongeza majibu adimu lakini hatari}
translate Z ObuilderCriticalsHelp {Mitego, hatua jibu lako la asili halishughulikii, makosa ya kuadhibu: mstari mfupi, uliowekwa alama "Tricky" au "Kosa"}
translate Z ObuilderCriticalsTip {Mtego (ambaye huicheza hupata alama zaidi ya ukadiriaji wake), jibu ambapo jibu lako la kawaida halijafaulu, jibu lenye jibu moja tu zuri, au kosa linalostahili kuadhibiwa (ushindi wa haraka, usio dhahiri, au nafasi kali). Mbili za mwisho zinahitaji tathmini ya wingu.}
translate Z ObuilderCritTrap {Kijanja: wachezaji wake wamefunga %s Elo juu ya ukadiriaji wao}
translate Z ObuilderCritNatural {Ugumu: asili %s alama %s%%, %s %s%%}
translate Z ObuilderCritOnly {Ujanja: pekee %s inashikilia}
translate Z ObuilderCritError {Kosa: iadhibu (%s)}
translate Z ObuilderRareLevel {Nadra katika kiwango chako: %s%% kati ya michezo ya hivi majuzi katika %s-%s, %s%% kati ya michezo yote}
translate Z ObuilderRareNow {Sasa mara chache: %s%% michezo ya hivi karibuni, %s%% ya michezo yote}
translate Z ObuilderStyled {Mtindo: %s}
translate Z ObuilderRefMain {Mistari kuu: %s%%, %s michezo}
translate Z ObuilderRefBest {Injini bora zaidi: %s, %s mbele ya hatua inayofuata kwa kina %s}
translate Z ObuilderRefOtb {Bora zaidi ya ubao: alama %s%% zaidi ya ukadiriaji wa wachezaji ulivyotabiri, ikilinganishwa na hatua nyingine (%s michezo)}
translate Z ObuilderBuild {Jenga}
translate Z ObuilderSearching {Inatafuta hifadhidata...}
translate Z ObuilderProgress {Vyeo: %s, mistari: %s}
translate Z ObuilderCancelled {Imeghairiwa: hakuna chochote kilichoongezwa kwenye mchezo}
translate Z ObuilderMoved {Bodi ilibadilika wakati wa ujenzi: hakuna chochote kilichoongezwa kwenye mchezo}
translate Z ObuilderSummary {Sasa kwenye mchezo: %s mistari, %s hatua, %s nusu-husonga kwa kina}
translate Z ObuilderFromStart {Kutoka nafasi ya kuanzia}
translate Z ObuilderGames {%s michezo}
translate Z ObuilderAhead {hivi majuzi mbele ya %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate Z WoodpeckerTitle {Mbinu ya Kigogo}
translate Z WoodpeckerColName {Weka}
translate Z WoodpeckerColExercises {Mazoezi}
translate Z WoodpeckerColCycle {Mzunguko}
translate Z WoodpeckerColProgress {Mzunguko huu}
translate Z WoodpeckerColLast {Kikao cha mwisho}
translate Z WoodpeckerColDays {Siku}
translate Z WoodpeckerColTime {Muda wa kutatua}
translate Z WoodpeckerColResults {kutatuliwa/imeshindwa}
translate Z WoodpeckerColPct {Alama}
translate Z WoodpeckerColDate {Tarehe}
translate Z WoodpeckerColDuration {Muda}
translate Z WoodpeckerColPoints {Pointi}
translate Z WoodpeckerNew {Seti mpya...}
translate Z WoodpeckerOpenDatabase {Fungua Hifadhidata ya Mafumbo}
translate Z WoodpeckerTrain {Treni}
translate Z WoodpeckerEvaluate {Tathmini...}
translate Z WoodpeckerStats {Takwimu}
translate Z WoodpeckerDelete {Futa}
translate Z WoodpeckerContinue {Endelea (Ingiza)}
translate Z WoodpeckerSessionOptions {Kikao}
translate Z WoodpeckerAutoPause {Pumzika baada ya kila zoezi}
translate Z WoodpeckerNoIdlePause {Usisitishe wakati bila kazi (saa inaendelea kukimbia)}
translate Z WoodpeckerPausedAfter {Imetulia baada ya zoezi hilo. Hatua kupitia suluhisho, kisha bonyeza Endelea (Ingiza).}
translate Z WoodpeckerPause {Sitisha}
translate Z WoodpeckerResume {Endelea}
translate Z WoodpeckerEnd {Maliza kipindi}
translate Z WoodpeckerNoSets {Bado hujaweka: bonyeza Seti Mpya ili kuanza na mafumbo yaliyojumuishwa na Scid, ili kupakua zaidi kutoka Lichess, au kutumia kitabu cha PGN.}
translate Z WoodpeckerUnrated {%d kati ya %d mazoezi hayana ! / !! alama: tathmini seti ili kupata bonasi hizo (vipindi vya awali vinarudiwa pia).}
translate Z WoodpeckerCycleOver {Mzunguko %d umekamilika. Pumzika hadi %s, kisha mzunguko unaofuata uanze, na nusu ya siku.}
translate Z WoodpeckerCycleLine {Mzunguko %d: %d/%d imekamilika, %d siku zilizopangwa, tarehe ya mwisho %s.}
translate Z WoodpeckerQuotaLine {Leo: %d kati ya %d mazoezi.}
translate Z WoodpeckerQuotaRaised {Uko nyuma kidogo: lengo la leo ni %d badala ya %d.}
translate Z WoodpeckerDeadlineMoved {Baada ya mapumziko tarehe ya mwisho ilisogezwa kwa siku %d, hadi %s; lengo la kila siku ni %d.}
translate Z WoodpeckerOverStretch {Mzunguko umefikia mara mbili urefu wake uliopangwa: tarehe ya mwisho inakaa %s na lengo la kila siku ni %d.}
translate Z WoodpeckerDeleteAsk {Ungependa kufuta seti "%s" iliyo na hifadhidata na takwimu zake?}
translate Z WoodpeckerNewTitle {Seti mpya ya Kigogo}
translate Z WoodpeckerName {Jina}
translate Z WoodpeckerFromLichess {Mafumbo kutoka Lichess}
translate Z WoodpeckerFromPuzzles {Mafumbo yaliyojumuishwa na Scid (mafumbo ya daraja la Lichess)}
translate Z WoodpeckerAdvanced {Advanced}
translate Z WoodpeckerUseLichess {Pata mafumbo kutoka kwa Lichess badala ya seti zilizojumuishwa}
translate Z WoodpeckerPicking {Kuchagua mafumbo...}
translate Z WoodpeckerShortAsk {Pekee %d ya %d mafumbo yaliyoombwa yamesalia katika kiwango chako kati ya yale yaliyojumuishwa na Scid.

Pakua nyingine %d kutoka kwa Lichess?

Hapana: seti imeundwa na mafumbo yaliyopatikana.}
translate Z WoodpeckerNoPuzzles {Hakuna fumbo lililosalia kwa kiwango hiki, mada na upande huu.}
translate Z WoodpeckerCount {Mazoezi}
translate Z WoodpeckerDifficulty {Ugumu}
translate Z WoodpeckerTheme {Mandhari}
translate Z WoodpeckerThemeMix {Imechanganywa (inapendekezwa)}
translate Z WoodpeckerColor {Upande}
translate Z WoodpeckerColor_both {Zote mbili}
translate Z WoodpeckerColor_white {Nyeupe}
translate Z WoodpeckerColor_black {Nyeusi}
translate Z WoodpeckerToken {Ishara ya Lichess}
translate Z WoodpeckerFromFile {PGN au hifadhidata ya Scid (k.m. kitabu)}
translate Z WoodpeckerFileHelp {Kila mchezo unaoanza kutoka kwa nafasi ya kuweka inakuwa zoezi: mstari wake kuu ni suluhisho, tofauti hupuuzwa. Ya mwandishi! na !! huhifadhiwa.}
translate Z WoodpeckerDays1 {Mzunguko wa kwanza (siku)}
translate Z WoodpeckerRestDays {Pumzika kati ya mizunguko (siku)}
translate Z WoodpeckerDaysHelp {Kila mzunguko wa baadaye hupata nusu ya siku za ule uliopita: lengo ni kupunguza nusu ya muda wa kutatua kila mzunguko.}
translate Z WoodpeckerLoad {Takriban %d hufanya mazoezi kwa siku kwa siku %d.}
translate Z WoodpeckerLoadOneDay {Mazoezi yote %d kwa siku moja.}
translate Z WoodpeckerLoadLeft {Kuhusu %d mazoezi kwa siku kwa ajili ya %d siku zimebaki.}
translate Z WoodpeckerCircle {Mduara wa ndani...}
translate Z WoodpeckerCircleTitle {Mduara wa ndani}
translate Z WoodpeckerCircleIntro {Je, si muda wa kutosha kwa seti nzima? Weka tu mazoezi yake ya kwanza: huwa mzunguko wako, kurudia mara nyingi unavyopenda, na siku za kawaida za kupumzika na takwimu. Hakuna kinachofutwa: mazoezi mengine subiri hadi uamue la kufanya nao.}
translate Z WoodpeckerCircleSize {Mazoezi katika mduara}
translate Z WoodpeckerCircleOf {kati ya %d}
translate Z WoodpeckerCircleDaysLeft {Siku zilizosalia katika mzunguko %d}
translate Z WoodpeckerCircleDaysNext {Siku kwa mzunguko %d}
translate Z WoodpeckerCircleRest {Mazoezi mengine %d:}
translate Z WoodpeckerCircleKeep {Ziweke zimefungwa kwenye seti hii}
translate Z WoodpeckerCircleMove {Zihamishe hadi kwenye seti mpya sasa}
translate Z WoodpeckerCircleGive {Warudishe kwa mafumbo yaliyojumuishwa}
translate Z WoodpeckerCircleKeepHelp {Imependekezwa. Wanakaa kwenye seti na zao! na !! na wameachwa nje ya mizunguko. Wafungue baadaye kwa Inner circle...: wanakuja baada ya duara.}
translate Z WoodpeckerCircleMoveHelp {Wanakuwa seti yao wenyewe, iliyofunzwa kwa ratiba yake yenyewe; seti hii huweka mduara tu.}
translate Z WoodpeckerCircleGiveHelp {Wanaacha seti hii kwa uzuri, na seti mpya inaweza kuwavuta tena. Takwimu zako juu yao zinabaki.}
translate Z WoodpeckerCircleOpenNow {Mzunguko huu unamaliza mduara, kisha unaendelea na %d mazoezi yaliyofunguliwa. Kila mzunguko wa baadaye huweka utaratibu huo: mduara kwanza, kisha wengine.}
translate Z WoodpeckerCircleOpenNext {Kutoka kwa mzunguko %d kila mzunguko una mazoezi yote %d: mduara kwanza, kisha uliofunguliwa.}
translate Z WoodpeckerCircleNewName {Jina la seti mpya}
translate Z WoodpeckerCircleStart {Anza mduara}
translate Z WoodpeckerCircleState {Seti hii hufunza mduara wa ndani: mazoezi ya kwanza %d. Nyingine %d zimefungwa. Ni nini kinapaswa kutokea kwao?}
translate Z WoodpeckerCircleOpenHere {Wafungue katika seti hii, baada ya mduara}
translate Z WoodpeckerCircleOpenMove {Wahamishe hadi kwenye seti mpya}
translate Z WoodpeckerCircleOpenGive {Warudishe kwa mafumbo yaliyojumuishwa}
translate Z WoodpeckerCircleOpen {Fungua}
translate Z WoodpeckerCircleGiveAsk {Je, ungependa kurejesha %d mazoezi kwa mafumbo yaliyojumuishwa? Wanaacha seti hii kwa uzuri (takwimu zako zinabaki), na seti mpya inaweza kuzichora tena.}
translate Z WoodpeckerCirclePart {%s, sehemu ya 2}
translate Z WoodpeckerCircleNote {Mduara wa ndani: unamfundisha wa kwanza %d mazoezi; %d zaidi zimefungwa (Inner circle... kuzifungua).}
translate Z WoodpeckerCircleNone {Mzunguko huu una mazoezi machache sana kwa mduara wa ndani.}
translate Z WoodpeckerCircleMoved {%d mazoezi yamehamishiwa kwenye seti mpya "%s".}
translate Z WoodpeckerDanger {Eneo la hatari}
translate Z WoodpeckerReset {Weka upya takwimu...}
translate Z WoodpeckerResetTitle {Weka upya takwimu}
translate Z WoodpeckerResetAsk {Anza"%s"tena kutoka kwa mzunguko wa 1, kana kwamba ni mpya?

Takwimu zako hadi sasa (%d mazoezi yaliyochezwa) yamehifadhiwa kwenye folda ya seti, haijafutwa: "Rejesha takwimu" huwaleta tena. Mazoezi na yao! na !! kukaa kama wao. Mduara wa ndani huondolewa, kwa hivyo mzunguko ni seti nzima tena.}
translate Z WoodpeckerResetDo {Weka upya}
translate Z WoodpeckerRestore {Rejesha takwimu za %s...}
translate Z WoodpeckerRestoreAsk {Je, ungependa kurejesha takwimu zilizowekwa kando kwenye %s?}
translate Z WoodpeckerRestoreSwap {Mazoezi ya sasa (%d] yanachezwa) yamewekwa kando mahali pake, ili uweze kubadili nyuma.}
translate Z WoodpeckerCreate {Unda}
translate Z WoodpeckerBadNumber {Si nambari halali: %s}
translate Z WoodpeckerNoDifficulty {Chagua angalau ugumu mmoja na idadi ya mazoezi.}
translate Z WoodpeckerDownloading {Inapakua mafumbo kutoka Lichess...}
translate Z WoodpeckerBuilding {Kuunda hifadhidata ya seti...}
translate Z WoodpeckerCreateFailed {Seti haikuweza kuundwa:
%s}
translate Z WoodpeckerCreated {Seti imeundwa: %d mazoezi.}
translate Z WoodpeckerFewer {Lichess alitoa %d ya %d mafumbo aliuliza.}
translate Z WoodpeckerNoFile {Siwezi kusoma %s}
translate Z WoodpeckerSkipped {%d michezo ilirukwa (hakuna nafasi ya kuweka, au hakuna hatua).}
translate Z WoodpeckerMarksIncluded {Hatua muhimu! na !! tayari zimewekwa alama, kwa hivyo unaweza kuanza. Bado unaweza kutathmini seti na injini yako mwenyewe kutoka kwa menyu yake.}
translate Z WoodpeckerEvalRecommended {Je, uitathmini sasa kwa ukaguzi? Inapendekezwa sana: inaashiria hatua muhimu! na !!, ambayo hupata alama za bonasi. Inachukua sekunde moja kwa kila zoezi na inaweza pia kufanywa baadaye.}
translate Z WoodpeckerLevel_easiest {Rahisi zaidi}
translate Z WoodpeckerLevel_easier {Rahisi zaidi}
translate Z WoodpeckerLevel_normal {Kawaida}
translate Z WoodpeckerLevel_harder {Ngumu zaidi}
translate Z WoodpeckerLevel_hardest {Ngumu zaidi}
translate Z WoodpeckerEvalBusy {Tathmini tayari inaendelea.}
translate Z WoodpeckerSomeAnnotated {Ufafanuzi tayari upo kwenye %d ya %d mazoezi. Je, ukamilishe zingine kwa ukaguzi, au ubadilishe kila kitu kwa ukaguzi?}
translate Z WoodpeckerComplete {Kamilisha na ukaguzi}
translate Z WoodpeckerOverwrite {Andika upya na ukaguzi}
translate Z WoodpeckerAllAnnotated {Mazoezi yote ya %d tayari yamefafanuliwa, kwa hivyo ukaguzi ni wa hiari. Je, ungependa kufuta alama za mwandishi na za ukaguzi?}
translate Z WoodpeckerKeep {Weka vidokezo}
translate Z WoodpeckerEvaluating {Inatathmini seti...}
translate Z WoodpeckerEvalPhase_deep {Mapitio: kutafuta suluhu}
translate Z WoodpeckerEvalPhase_shallow {Mapitio: ambayo hatua ni dhahiri}
translate Z WoodpeckerEvalPhase_write {Kuandika alama}
translate Z WoodpeckerEvalDone {Tathmini imefanywa: %d mazoezi; %d hatua zimetiwa alama ! na %d imetiwa alama !!, kati ya %d hatua za kupatikana.}
translate Z WoodpeckerNoEngine {Hakuna injini ya UCI iliyosanidiwa (Zana > Injini).}
translate Z WoodpeckerEvalAsk {Tathmini %d mazoezi ukitumia injini hii:}
translate Z WoodpeckerOtherMode {Mafunzo au mchezo mwingine ni kutumia ubao.}
translate Z WoodpeckerDatabaseBusy {Hifadhidata ya seti haiwezi kusomwa wakati mchezo mwingine au mafunzo yanatumia ubao. Maliza, kisha ujaribu tena.}
translate Z WoodpeckerDatabaseUnsaved {Hifadhidata ya seti ina mabadiliko ambayo hayajahifadhiwa. Zihifadhi au uzitupe kabla ya kuendelea.}
translate Z WoodpeckerNoSlot {Hakuna hifadhidata isiyolipishwa ya kipindi: funga hifadhidata na ujaribu tena.
(%s)}
translate Z WoodpeckerRestAsk {Siku za mapumziko zitaisha %s. Je, ungependa kuanza mzunguko %d?}
translate Z WoodpeckerUnratedShort {%d mazoezi hayatathminiwi: kuna hesabu za mstari tu.}
translate Z WoodpeckerRes1 {kutatuliwa}
translate Z WoodpeckerRes2 {imeshindwa}
translate Z WoodpeckerPaceHead {Wastani}
translate Z WoodpeckerPacePer {kwa zoezi}
translate Z WoodpeckerPaceTarget {lengwa %s s}
translate Z WoodpeckerCardStreak {Mfululizo}
translate Z WoodpeckerCardPoints {Pointi}
translate Z WoodpeckerCardDeadline {Tarehe ya mwisho}
translate Z WoodpeckerStreakSub {safi mfululizo}
translate Z WoodpeckerPointsSub {ya iwezekanavyo}
translate Z WoodpeckerDaysLeft {siku zimebaki}
translate Z WoodpeckerExercise {Zoezi %d kati ya %d}
translate Z WoodpeckerWhiteToMove {Nyeupe kusonga}
translate Z WoodpeckerBlackToMove {Nyeusi kusonga}
translate Z WoodpeckerYourMove {Hoja yako.}
translate Z WoodpeckerSolved {Imetatuliwa!}
translate Z WoodpeckerFailed {Imeshindwa.}
translate Z WoodpeckerPoints {+%s / %s}
translate Z WoodpeckerNoMarks {(haijatathminiwa: hapana! / !! bonasi bado)}
translate Z WoodpeckerQuotaDone {Lengo la leo limefikiwa! Endelea, au umalize kipindi.}
translate Z WoodpeckerSolutionShown {Pitia suluhisho kwenye ubao au kwenye kadi, kisha ubofye Ingiza.}
translate Z WoodpeckerPaused {Imesitishwa.}
translate Z WoodpeckerAutoPaused {Imesitishwa: hakuna kusonga kwa dakika mbili. Wakati wa mbali hauhesabu.}
translate Z WoodpeckerSessionOver {Kikao kimekwisha}
translate Z WoodpeckerCycleComplete {Mzunguko %d umekamilika!}
translate Z WoodpeckerSumDate {Tarehe}
translate Z WoodpeckerSumDuration {Muda}
translate Z WoodpeckerSumExercises {Mazoezi yamekamilika}
translate Z WoodpeckerSumPoints {%s ya pointi %s}
translate Z WoodpeckerSumAvg {Wastani kwa kila zoezi}
translate Z WoodpeckerSumQuota {Lengo la leo}
translate Z WoodpeckerSumCompare {Kinyume na mzunguko uliopita: %d haraka, %d polepole, %d makosa yaliyowekwa, %d makosa mapya.}
translate Z WoodpeckerSumReview {Ili kukagua: mazoezi %s}
translate Z WoodpeckerCyclesTitle {Mizunguko}
translate Z WoodpeckerSessionsTitle {Vikao}
translate Z WoodpeckerStatsNote {Alama hutumia alama za tathmini %d. Vipindi vya awali vinarudiwa kwa alama sawa, kwa hivyo mizunguko inalinganishwa kwa usawa.}
translate Z WoodpeckerNoData {Hakuna mzunguko bado}
translate Z WoodpeckerChartLegend {pau: muda wa kusuluhisha umekatika: lengo (mzunguko uliopita ulipunguzwa kwa nusu)}
translate Z WoodpeckerTagline {Tatua seti sawa tena na tena, haraka kila wakati.}
translate Z WoodpeckerExit {Ondoka kwenye kikao}
translate Z WoodpeckerMore {Mazoezi zaidi}
translate Z WoodpeckerToday {Leo}
translate Z WoodpeckerCycleShort {Mzunguko %d}
translate Z WoodpeckerDaysPlanned {%d siku zilizopangwa}
translate Z WoodpeckerExercisesShort {mazoezi}
translate Z WoodpeckerDeadline {tarehe ya mwisho %s}
translate Z WoodpeckerHidden {Suluhisho litaonekana hapa.}
translate Z WoodpeckerSumCycle {Mzunguko}
translate Z WoodpeckerTokenSave {Hifadhi na uangalie}
translate Z WoodpeckerTokenCreate {Unda ishara (fumbo la upeo:soma)}
translate Z WoodpeckerTokenOk {✓ Tokeni inafanya kazi: %s.}
translate Z WoodpeckerTokenRating {Ukadiriaji wa chemshabongo %s.}
translate Z WoodpeckerTokenNoScope {Tokeni hii haina fumbo:mawanda ya kusoma: unda moja na kiungo kilicho hapo juu.}
translate Z WoodpeckerTokenInvalid {Lichess hajui ishara hii.}
translate Z WoodpeckerTokenUnchecked {Ishara haikuweza kuangaliwa (hakuna muunganisho?). Itatumika kama ilivyo.}
translate Z WoodpeckerTokenChecking {Inakagua tokeni...}
translate Z WoodpeckerTokenMissing {Hakuna ishara? Inafanya kazi pia, na alama ya chemshabongo iliyoingizwa hapo juu (wasifu wa Lichess, Mafumbo). Upakuaji ni polepole na mafumbo ambayo tayari umesuluhisha kwenye Lichess yanaweza kutokea; kwa ishara ni kasi zaidi.}
translate Z WoodpeckerPreset_automatic {Otomatiki (rahisi zaidi)}
translate Z WoodpeckerPreset_standard {Kawaida (inapendekezwa)}
translate Z WoodpeckerPreset_challenge {Changamoto}
translate Z WoodpeckerPreset_tough {Mgumu (zaidi juu ya kiwango chako)}
translate Z WoodpeckerPreset_custom {Maalum...}
translate Z WoodpeckerPresetHelp_automatic {Mbinu rahisi zaidi, kuziona mara moja: lengo la kwanza la kitabu.}
translate Z WoodpeckerPresetHelp_standard {Robo rahisi zaidi, karibu na kiwango chako, ngumu zaidi - idadi ya sehemu za kitabu Rahisi na za Kati.}
translate Z WoodpeckerPresetHelp_challenge {Karibu na juu ya kiwango chako, kwa wachezaji wenye nguvu (kama vile sehemu ya Kitabu ya Kina).}
translate Z WoodpeckerPresetHelp_tough {Mara nyingi zaidi ya kiwango chako, kwa wachezaji wenye nguvu ambao wanataka kunyoosha.}
translate Z WoodpeckerPresetHelp_custom {Chagua mgao wa kila kiwango cha Lichess wewe mwenyewe.}
translate Z WoodpeckerPresetRating {Viwango vinahusiana na ukadiriaji wako wa mafumbo Lichess (%s).}
translate Z WoodpeckerPresetNoRating {Viwango vinahusiana na ukadiriaji wako wa mafumbo Lichess.}
translate Z WoodpeckerRatingAsk {Ukadiriaji wako wa fumbo la Lichess}
translate Z WoodpeckerBadRating {Weka daraja lako la fumbo la Lichess (400-3200): liko kwenye wasifu wako wa Lichess, chini ya Mafumbo.}
translate Z WoodpeckerPresetStated {Viwango vinahusiana na ukadiriaji ulioweka (%s).}
translate Z WoodpeckerDataDir {Folda ya data ya Mbinu ya Woodpecker (tupu: Scid's own)}
translate Z WoodpeckerNoDataDir {Folda ya data ya Woodpecker haiwezi kupatikana:\n%s\n\nJe, hifadhi imeunganishwa? Folda imewekwa katika Chaguzi > Rasilimali.}
translate Z WoodpeckerDataDirMove {%d Seti za vigogo ziko kwenye folda ya awali ya data:\n%s\n\nUngependa kuzihamisha hadi kwenye mpya?\n%s\n\nHapana: folda mpya huanza tupu na seti hubaki pale zilipo.}
translate Z WoodpeckerDataDirHasSets {Folda mpya ya data tayari inashikilia %d seti (zimesawazishwa kutoka kwa kompyuta nyingine?):\n%s\n\nScid hutumia hizo. Seti za folda iliyotangulia hukaa katika:\n%s}

# Board screenshot
menuText Z ToolsScreenshot "Picha ya skrini ya Bodi" 0 \
  {Hifadhi nafasi ya sasa ya ubao kama picha ya PNG}
translate Z ScreenshotTitle {Picha ya skrini ya Bodi}
translate Z ScreenshotFileType {Picha za PNG}
translate Z ScreenshotOverwrite {Faili yenye jina hilo tayari ipo. Ungependa kuifuta?}
translate Z ScreenshotError {Picha ya skrini haikuweza kuhifadhiwa.}
translate Z ScreenshotSaved {Picha ya skrini ya ubao imehifadhiwa:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText Z ToolsPublishLichessStudy "Chapisha Mchezo wa Sasa kwa Lichess Utafiti..." 0 \
  {Chapisha mchezo wa sasa kama sura mpya ya mojawapo ya tafiti zako za Lichess}
translate Z LichessStudyTitle {Chapisha kwa Lichess utafiti}
translate Z LichessStudyToPublish {Ili kuchapisha: %s (sura moja kwa kila mchezo)}
translate Z LichessStudyToken {Ishara ya Lichess:}
translate Z LichessStudyCreateToken {Unda tokeni (somo la upeo:soma na usome:andika)}
translate Z LichessStudySearch {Tafuta utafiti:}
translate Z LichessStudyChapterSettings {Mipangilio ya sura}
translate Z LichessStudyOrientation {Mwelekeo:}
translate Z LichessStudyOrientationAuto {Otomatiki}
translate Z LichessStudyAnalysisMode {Hali ya uchanganuzi:}
translate Z LichessStudyModeNormal {Uchambuzi wa kawaida}
translate Z LichessStudyModeConceal {Ficha hatua zinazofuata}
translate Z LichessStudyModePractice {Fanya mazoezi na kompyuta}
translate Z LichessStudyModeGamebook {Somo la mwingiliano}
translate Z LichessStudyCreateNew {Au unda utafiti mpya}
translate Z LichessStudyName {Jina:}
translate Z LichessStudyVisibility {Mwonekano:}
translate Z LichessStudyVisPrivate {Privat}
translate Z LichessStudyVisUnlisted {Haijaorodheshwa}
translate Z LichessStudyVisPublic {Hadharani}
translate Z LichessStudyCreateAndPublish {Unda na uchapishe}
translate Z LichessStudyAddByLink {Jifunze unachochangia kwa (kiungo):}
translate Z LichessStudyUnnamed {Soma %s}
translate Z LichessStudyAddButton {Ongeza}
translate Z LichessStudyReload {Pakia upya orodha}
translate Z LichessStudyPublishButton {Chapisha}
translate Z LichessStudyPublishGames {Chapisha kwa Lichess utafiti (%s)...}
translate Z LichessStudyAddedByLink {imeongezwa kwa kiungo}

translate Z LichessStudyNeedToken {Bandika tokeni yako ya Lichess na ubonyeze "Hifadhi".}
translate Z LichessStudyLoading {Inapakia masomo yako...}
translate Z LichessStudyAccountStatus {Akaunti %s: %s masomo. Chagua moja na ubonyeze "Chapisha".}
translate Z LichessStudyTokenInvalid {Tokeni ina vibambo batili: nakili tena kutoka Lichess.}
translate Z LichessStudySaveTokenFirst {Hifadhi tokeni yako ya Lichess kwanza.}
translate Z LichessStudyChecking {Inakagua utafiti %s...}
translate Z LichessStudyPickStudy {Chagua utafiti kutoka kwenye orodha kwanza.}
translate Z LichessStudyAddLinkPrompt {Bandika kiungo cha utafiti, k.m. https://lichess.org/study/AbCd1234}
translate Z LichessStudyNameLength {Jina la utafiti lazima liwe na urefu wa vibambo 2 hadi 100.}
translate Z LichessStudyCreating {Inaunda somo "%s"...}
translate Z LichessStudyCreateFailed {Haikuweza kuunda utafiti"%s": %s\n\nHakuna kilichochapishwa.}
translate Z LichessStudyDbClosed {Hifadhidata haijafunguliwa tena.}
translate Z LichessStudyTooManyGames {Umechagua michezo %s, lakini utafiti wa Lichess unachukua angalau sura %s.}
translate Z LichessStudyNoGame {Hakuna mchezo kwenye ubao.\n\nIli kuchapisha michezo kutoka kwa hifadhidata, iteue katika Orodha ya Michezo na utumie menyu ya kubofya kulia.}
translate Z LichessStudyNoUsername {Haiwezi kusoma jina la mtumiaji kutoka kwa jibu la Lichess.}
translate Z LichessStudyCurlNotFound {curl haipatikani: inahitajika kuzungumza na Lichess.}
translate Z LichessStudyGameNotFound {Mchezo %s haupatikani kwenye hifadhidata.}
translate Z LichessStudyCannotRead {Haiwezi kusoma mchezo %s: %s}

translate Z LichessStudyFull {utafiti umejaa: utafiti Lichess] una angalau sura %s.}
translate Z LichessStudyNoAnswer {Hakuna jibu kutoka kwa Lichess: angalia muunganisho wako wa intaneti.}
translate Z LichessStudy401 {Tokeni batili au iliyoisha muda wake (401).}
translate Z LichessStudy403 {Ruhusa imekataliwa (403): tokeni haina upeo wa study:read/study:write, au huwezi kuandika kwa utafiti huu.}
translate Z LichessStudy404 {Utafiti haujapatikana (404), au ni wa faragha na wewe si mwanachama.}
translate Z LichessStudy429 {Maombi mengi sana kwa Lichess (429): subiri kidogo na ujaribu tena.}
translate Z LichessStudyHttpError {Lichess (HTTP %s): %s}
translate Z LichessStudyUnexpected {Jibu lisilotarajiwa kutoka kwa Lichess (HTTP %s) %s}
translate Z LichessStudyNetworkError {Hitilafu ya mtandao: %s}

translate Z LichessStudyOvfFree {"%s" ina tu %s bure sura nje ya %s (kikomo cha Lichess), lakini unataka kuchapisha %s michezo.}
translate Z LichessStudyOvfFull {"%s" imejaa: utafiti wa Lichess unashikilia zaidi %s sura.}
translate Z LichessStudyOvfQuestion {%s\n\nUnataka kufanya nini?}
translate Z LichessStudyOvfFirst {Chapisha michezo ya kwanza %s pekee hapa (%s haitachapishwa)}
translate Z LichessStudyOvfSplit {Chapisha michezo ya kwanza %s hapa na mingine %s katika utafiti mpya}
translate Z LichessStudyOvfAllNew {Chapisha michezo yote %s katika utafiti mpya}
translate Z LichessStudyOvfName {Jina jipya la utafiti:}

translate Z LichessStudyCancelled {Uchapishaji umeghairiwa: hakuna kilichochapishwa.}
translate Z LichessStudyCheckingFree {Kuangalia sura za bure katika "%s"...}
translate Z LichessStudyPublishing {Inachapisha %s mchezo kwa "%s"...}
translate Z LichessStudyGamesNotPublished {Michezo haijachapishwa kwa sababu utafiti umejaa: %s.}
translate Z LichessStudyEmptyNew {Utafiti mpya "%s" uliundwa lakini hauchukui mchezo wowote (%s).}
translate Z LichessStudyNothingPublished {Hakuna kilichochapishwa.%s}
translate Z LichessStudyReport {Umeunda %s kati ya sura za %s (%s).%s\n\nUngependa kufungua utafiti katika kivinjari chako?}
translate Z LichessStudyReportItem {%s katika"%s"}
translate Z LichessStudyNoChapters {Hakuna sura iliyoundwa.%s}
translate Z LichessStudyReports {Lichess anaripoti: %s}

translate Z About {Kuhusu}
translate Z AboutConfigDir {Saraka ya usanidi: %s}
translate Z Back {Nyuma}
translate Z Apply {Tumia}
translate Z Browse {Vinjari}
translate Z Cancel {Ghairi}
translate Z Continue {Endelea}
translate Z Clear {Safisha}
translate Z Close {Funga}
translate Z Contents {Yaliyomo}
translate Z Defaults {Chaguomsingi}
translate Z InvertSearch {Geuza Utafutaji}
translate Z Delete {Futa}
translate Z Graph {Grafu}
translate Z Help {Msaada}
translate Z Hide {Ficha}
translate Z Import {Ingiza}
translate Z Index {Kielezo}
translate Z LoadGame {Mchezo wa Kupakia}
translate Z PgnOpenInViewer {Fungua katika Kitazamaji cha PGN}
translate Z MergeGame {Unganisha Mchezo}
translate Z MergeVariation {Unganisha Tofauti}
translate Z MergeVariationIn {Unganisha Tofauti katika}
translate Z MergeGames {Unganisha Michezo}
translate Z MergeIncludeVars {Jumuisha tofauti na maoni}
translate Z MergeUpToMove {Juu ya kusonga:}
translate Z MergeUnsavedGame {mchezo wazi, bado haujahifadhiwa}
translate Z MergeChooseGame {Chagua mchezo wa kuunganisha katika orodha.}
translate Z MergeNothingNew {Mchezo huu tayari una hatua hizi zote.}
translate Z Preview {Hakiki}
translate Z Revert {Rudisha}
translate Z Rename {Badilisha jina}
translate Z Save {Hifadhi}
translate Z Presets {Mipangilio mapema}
translate Z SavePreset {Hifadhi usanidi wa utafutaji}
translate Z PresetName {Jina lililowekwa mapema:}
translate Z Search {Tafuta}
translate Z Stop {Acha}
translate Z Store {Hifadhi}
translate Z Update {Sasisha}
translate Z ChangeOrient {Badilisha mwelekeo wa dirisha}
translate Z ShowIcons {Onyesha Ikoni}
translate Z None {Hakuna}
translate Z First {Kwanza}
translate Z Current {Ya sasa}
translate Z Last {Mwisho}

# General messages:
translate Z game {mchezo}
translate Z games {michezo}
translate Z move {hoja}
translate Z moves {hatua}
translate Z all {zote}
translate Z Yes {Ndiyo}
translate Z No {Hapana}
translate Z AreYouSure {Je, una uhakika?}
translate Z Both {Zote mbili}
translate Z King {Mfalme}
translate Z Queen {Malkia}
translate Z Rook {Ngome}
translate Z Bishop {Askofu}
translate Z Knight {Farasi}
translate Z Pawn {Askari}
translate Z White {Nyeupe}
translate Z Black {Nyeusi}
translate Z Player {Mchezaji}
translate Z Rating {Ukadiriaji}
translate Z RatingDiff {Tofauti ya ukadiriaji (Nyeupe - Nyeusi)}
translate Z AverageRating {Ukadiriaji Wastani}
translate Z Event {Tukio}
translate Z Site {Tovuti}
translate Z Country {Nchi}
translate Z IgnoreColors {Puuza rangi}
translate Z Date {Tarehe}
translate Z EventDate {Tarehe ya tukio}
translate Z Decade {Muongo}
translate Z Year {Mwaka}
translate Z Month {Mwezi}
translate Z Months {Januari Februari Machi Aprili Mei Juni Julai Agosti Septemba Oktoba Novemba Desemba}
translate Z Days {Jumapili Jumatatu Jumanne Jumatano Alhamisi Ijumaa Jumamosi}
translate Z YearToToday {-1Y}
translate Z YearToTodayTooltip {Weka tarehe ya kuanzia mwaka 1 hadi leo}
translate Z Result {Matokeo}
translate Z Round {Mzunguko}
translate Z Length {Urefu}
translate Z ECOCode {Nambari ya ECO}
translate Z ECO {ECO}
translate Z Deleted {Imefutwa}
translate Z SearchResults {Matokeo ya Utafutaji}
translate Z OpeningTheDatabase {Kufungua hifadhidata}
translate Z Database {Hifadhidata}
translate Z MenuDatabaseSlot {Msingi %d: %s}
translate Z MenuImportIntoSlot {ndani ya %d: %s}
translate Z Filter {Chuja}
translate Z noGames {hakuna michezo}
translate Z allGames {michezo yote}
translate Z empty {tupu}
translate Z clipbase {clipbase}
translate Z score {alama}
translate Z StartPos {Nafasi ya kuanza}
translate Z Total {Jumla}
translate Z readonly {kusoma tu}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate Z DbDlBusy {Mkusanyiko wa mchezo tayari unaletwa. Tafadhali subiri imalize.}
translate Z DbDlTarget {Weka michezo ndani:}
translate Z DbDlNewBase {Hifadhidata mpya}
translate Z DbDlNoDuplicates {Michezo ambayo hifadhidata iliyo wazi tayari inayo (wachezaji sawa, tarehe, matokeo na hatua) inarukwa, kwa hivyo kuleta tena baadaye huongeza michezo mipya pekee.}
translate Z DbDlNewBaseTitle {Taja hifadhidata mpya}
translate Z DbDlBaseOpen {Hifadhidata %s imefunguliwa. Ifunge, au uchague jina lingine.}
translate Z DbDlConfirm {%d faili, %s kwa jumla, itapakuliwa na kufunguliwa. Haijapakiwa, michezo inahitaji mara kadhaa ya nafasi hiyo isiyolipishwa ya diski wakati inaletwa. Ungependa kuendelea?}
translate Z DbDlDownloading {Inapakua %s: %s kati ya %s}
translate Z DbDlDownloadingNoSize {Inapakua %s: %s}
translate Z DbDlUnpacking {Inafungua %s...}
translate Z DbDlFailed {%s haikuweza kupakuliwa:
%s}
translate Z DbDlUnreachable {Seva haikuweza kufikiwa, au haina faili tena.}
translate Z DbDlIncomplete {Upakuaji ulisimamishwa kabla ya faili nzima kufika.}
translate Z DbDlNoDownloader {Inapakua mahitaji curl, au kifurushi cha Tcl tls.}
translate Z DbDlNo7z {Kufungua faili ya .7z kunahitaji 7-Zip (7zz, 7z au 7za) au bsdtar. Sakinisha mojawapo, au fungua faili mwenyewe na uchague faili ya .pgn au .si5 ndani yake.}
translate Z DbDlUnpackFailed {%s haikuweza kufunguliwa:
%s}
translate Z DbDlNoGames {Hakuna faili ya PGN au hifadhidata ya Scid iliyopatikana katika %s.}
translate Z DbDlNeedPgn {Faili hii ni hifadhidata ya Scid, ambayo inaweza kuwa hifadhidata mpya pekee. Ili kuongeza michezo kwenye hifadhidata iliyo wazi, pakua faili mojawapo ya PGN badala yake.}
translate Z DbDlExists {%s tayari ipo. Chagua jina lingine la hifadhidata mpya.}
translate Z DbDlLumbraBrowser {Gigabase ya Lumbra inaweza tu kupakuliwa kutoka kwa ukurasa wake wa wavuti, ambao sasa utafunguliwa kwenye kivinjari chako.}
translate Z DbDlLumbraNew {Kwa hifadhidata mpya, pakua "Lumbra's Gigabase OTB, si5 - Scid 5.0" (au "Mkondoni"), au mojawapo ya faili za PGN.}
translate Z DbDlLumbraUpdate {Ili kusasisha hifadhidata, pakua faili ya PGN kama vile "OTB sehemu %d". Michezo ambayo hifadhidata tayari inayo imerukwa.}
translate Z DbDlLumbraThenChoose {Wakati upakuaji umekamilika, utachagua faili iliyopakuliwa.}
translate Z DbDlLumbraWaiting {Bofya SAWA wakati upakuaji umekamilika, kisha uchague faili iliyopakuliwa.}
translate Z DbDlLumbraFiles {Faili za Gigabase za Lumbra}
translate Z DbDlChooseFile {Chagua faili ya Gigabase ya Lumbra iliyopakuliwa}
translate Z DbImportTwicLatest {Ingiza TWIC (ya hivi punde)}
translate Z DbImportTwicCurrentYear {Ingiza TWIC (Mwaka wa Sasa)}
translate Z DbImportTwicAll {Ingiza TWIC (Masuala Yote)}
translate Z DbDlTwicChecking {Inaangalia suala la hivi punde la TWIC...}
translate Z DbDlTwicProgress {Inapakua TWIC #%d (%d kati ya %d)...}
translate Z DbDlTwicUnpacking {Inafungua na kuunganisha TWIC #%d (%d kati ya %d)...}
translate Z DbDlTwicMissing {%d ya %d Masuala ya TWIC hayakuweza kupakuliwa:
%s

Je, ungependa kuleta masuala ambayo yamepakuliwa?}

# Import games (skip duplicates):
translate Z ImportInto {Ingiza kwenye:}
translate Z ImportStripComments {Ondoa maoni kutoka kwa michezo iliyoingizwa}
translate Z Clipbase {Clipbase}
translate Z NoWritableDatabases {Hakuna hifadhidata zinazoweza kuandikwa zilizofunguliwa. Tafadhali fungua au unda hifadhidata kwanza.}
translate Z Imported {Imeingizwa}
translate Z Updated {Imesasishwa}
translate Z Into {ndani}
translate Z Skipped {Imerukwa}
translate Z DuplicateGame {mchezo wa kurudia}
translate Z DuplicateGames {michezo ya nakala}
translate Z PgnErrorsWarnings {Makosa/maonyo ya PGN:}
translate Z NoPgnErrorsWarnings {bila makosa au maonyo ya PGN.}
translate Z NoPgnGameFound {Maandishi ya kubandika hayana mchezo wa PGN.}
translate Z AddGamesConfirm {Ongeza %1$d michezo kwenye hifadhidata"%2$s"?}
translate Z NoGameSelected {Hakuna mchezo uliochaguliwa kwenye orodha}
translate Z GameCopied {Mchezo umenakiliwa kwenye ubao wa kunakili}
translate Z GamesCopied {%d michezo imenakiliwa kwenye ubao wa kunakili}
translate Z GamePasted {Mchezo umebandikwa kutoka kwenye ubao wa kunakili}
translate Z GamesPasted {%d michezo iliyobandikwa kutoka kwenye ubao wa kunakili}

# Standard error messages:
translate Z ErrNotOpen {Hii si hifadhidata iliyo wazi.}
translate Z ErrReadOnly {Hifadhidata hii ni ya kusoma tu; haiwezi kubadilishwa.}
translate Z ErrSearchInterrupted {Utafutaji ulikatizwa; matokeo hayajakamilika.}
translate Z ErrNoClockComments {Hakuna maoni ya saa [%clk] yaliyopatikana katika mchezo huu.  Ongeza saa za saa kupitia Dirisha la Maoni (Ctrl+E) ili kutumia kipengele hiki.}
translate Z WebInterfaceMissing {Kiolesura cha wavuti (scid-web) si sehemu ya usakinishaji huu. Inakuja na vifurushi vya kutolewa baada ya toleo la 5.1.4.88.}
translate Z WebInterfaceFailed {Kiolesura cha wavuti hakikuweza kuanza:}
translate Z WebInterfaceOpenBases {Hifadhidata hufunguliwa katika scidCommunity wazi kusoma tu katika kiolesura cha wavuti. Ili kuhifadhi michezo kutoka kwa kivinjari, funga hifadhidata hapa kwanza.\n\nHifadhi hifadhidata iliyofunguliwa katika kivinjari haiwezi kufunguliwa hapa hadi kiolesura cha wavuti kisimame.}
translate Z WebInterfaceOpenBasesWin {Hifadhidata zilizofunguliwa katika scidCommunity haziwezi kufunguliwa katika kiolesura cha wavuti. Ili kutumia moja kwenye kivinjari, ifunge hapa kwanza.\n\nHifadhidata iliyofunguliwa katika kivinjari haiwezi kufunguliwa hapa hadi kiolesura cha wavuti kisimame.}
translate Z ErrFileInUse {Hitilafu: faili tayari inatumika. Tafadhali funga programu nyingine yoyote kwa kutumia hifadhidata hii.}

# Drag and drop
translate Z DndCannotOpenUri {Haiwezi kufungua URI}
translate Z DndInvalidUri {URI batili}
translate Z DndUriRejected {URI imekataliwa}
translate Z DndUriRejectedDetail {Hifadhidata za Scid (.si5, .si4, .si3), au faili za PGN/EPD.}
translate Z DndEmptyUriList {Hakuna faili zilizopatikana katika orodha iliyodondoshwa ya URI}
translate Z DndOwnerDidntRespond {Imeshindwa kuangusha: mmiliki wa uteuzi hakujibu}




# Game information:
translate Z twin {pacha}
translate Z deleted {imefutwa}
translate Z comment {maoni}
translate Z hidden {siri}
translate Z LastMove {Hatua ya mwisho}
translate Z NextMove {Inayofuata}
translate Z GameStart {Mwanzo wa mchezo}
translate Z LineStart {Mwanzo wa mstari}
translate Z GameEnd {Mwisho wa mchezo}
translate Z LineEnd {Mwisho wa mstari}

# Player information:
translate Z PInfoAll {Matokeo ya michezo <b>yote</b>}
translate Z PInfoFilter {Matokeo ya michezo ya <b>chuja</b>}
translate Z PInfoAgainst {Matokeo dhidi ya}
translate Z PInfoMostWhite {Nafasi nyingi za kawaida kama Nyeupe}
translate Z PInfoMostBlack {Nafasi nyingi za kawaida kama Nyeusi}
translate Z PInfoRating {Historia ya ukadiriaji}
translate Z PInfoBio {Wasifu}
translate Z PInfoEditInfo {Hariri Maelezo}
translate Z PInfoEloFile {Faili}

# Tablebase information:
translate Z Draw {Droo}
translate Z with {na}
translate Z only {pekee}
translate Z lose {kupoteza}
translate Z loses {hupoteza}

# Tip of the day:
translate Z Tip {Kidokezo}
translate Z TipAtStartup {Kidokezo wakati wa kuanza}
translate Z TipConvertPGN {Unaweza kupata utendakazi bora kwa kubadilisha faili za PGN}

# Tree window menus:
menuText Z TreeFile "Faili" 0
menuText Z TreeFileFillWithBase "Jaza Cache na msingi" 0 {Jaza faili ya kache na michezo yote katika msingi wa sasa}
menuText Z TreeFileFillWithGame "Jaza Cache na mchezo" 0 {Jaza faili ya kache na mchezo wa sasa katika msingi wa sasa}
menuText Z TreeFileSetCacheSize "Saizi ya akiba" 0 {Weka ukubwa wa cache}
menuText Z TreeFileCacheInfo "Maelezo ya akiba" 0 {Pata maelezo kuhusu matumizi ya akiba}
menuText Z TreeFileSave "Hifadhi Faili ya Cache" 0 {Hifadhi akiba ya mti (.stc) faili}
menuText Z TreeFileFill "Jaza Faili ya Cache" 0 \
  {Jaza faili ya kache na nafasi za kawaida za ufunguzi}
menuText Z TreeFileBest "Orodha Bora ya Michezo" 0 {Onyesha orodha bora ya michezo ya miti}
menuText Z TreeFileGraph "Dirisha la Grafu" 0 {Onyesha grafu ya tawi hili la mti}
menuText Z TreeFileCopy "Nakili Maandishi ya Mti kwenye Ubao wa kunakili" 1 \
  {Nakili takwimu za mti kwenye ubao wa kunakili}
menuText Z TreeFileClose "Funga Dirisha la Mti" 0 {Funga dirisha la mti}
menuText Z TreeMask "Kinyago" 0
menuText Z TreeMaskNew "Mpya" 0 {Mask mpya}
menuText Z TreeMaskOpen "Fungua" 0 {Fungua mask}
menuText Z TreeMaskOpenRecent "Fungua hivi karibuni" 0 {Fungua mask ya hivi karibuni}
menuText Z TreeMaskSave "Hifadhi" 0 {Hifadhi mask}
menuText Z TreeMaskClose "Funga" 0 {Funga mask}
menuText Z TreeMaskFillWithGame "Jaza na mchezo" 0 {Jaza mask na mchezo}
menuText Z TreeMaskFillWithBase "Jaza na msingi" 0 {Jaza barakoa na michezo yote kwenye msingi}
menuText Z TreeMaskInfo "Habari" 0 {Onyesha takwimu za barakoa ya sasa}
menuText Z TreeMaskDisplay "Onyesha ramani ya barakoa" 0 {Onyesha data ya mask katika umbo la mti}
menuText Z TreeMaskSearch "Tafuta" 0 {Tafuta katika mask ya sasa}
menuText Z TreeSort "Panga" 0
menuText Z TreeSortAlpha "Kialfabeti" 0
menuText Z TreeSortECO "Kanuni ya ECO" 0
menuText Z TreeSortFreq "Mzunguko" 0
menuText Z TreeSortScore "Alama" 0
menuText Z TreeOpt "Chaguo" 0
menuText Z TreeOptSlowmode "hali ya polepole" 0 {Hali ya polepole ya sasisho (usahihi wa juu)}
menuText Z TreeOptFastmode "Njia ya haraka" 0 {Hali ya haraka ya sasisho (hakuna uhamisho wa kusonga)}
menuText Z TreeOptFastAndSlowmode "Njia ya haraka na polepole" 0 {Hali ya haraka kisha hali ya polepole kwa masasisho}
menuText Z TreeOptStartStop "Inaonyesha upya kiotomatiki" 0 {Hugeuza uonyeshaji upya kiotomatiki wa dirisha la mti}
menuText Z TreeOptLock "Funga" 0 {Funga/fungua mti kwa hifadhidata ya sasa}
menuText Z TreeOptAutoLoadMask "Pakia kiotomatiki barakoa ya mwisho" 0 \
  {Fungua kinyago kilichotumiwa hivi karibuni kiotomatiki dirisha la mti linapofunguliwa}
menuText Z TreeOptTraining "Mafunzo" 0 {Washa/zima hali ya mafunzo ya mti}
menuText Z TreeOptDepth "Sogeza kina" 0 {Idadi ya hatua nusu zitaonyeshwa kwenye mti (1-4)}
menuText Z TreeOptAutosave "Hifadhi Faili ya Cache kiotomatiki" 0 \
  {Hifadhi kiotomatiki faili ya kache wakati wa kufunga dirisha la mti}
menuText Z TreeHelp "Msaada" 0
menuText Z TreeHelpTree "Msaada wa Mti" 0
menuText Z TreeHelpIndex "Msaada Index" 0
menuText Z TreeFindGames "Tafuta michezo yenye maelezo" 0 {Tengeneza orodha ya michezo ambapo hatua hii ilichezwa ikiwa na maelezo}
translate Z SaveCache {Hifadhi Cache}
translate Z Training {Mafunzo}
translate Z PlayFromHere {Cheza kutoka hapa}
translate Z PlayFromHereHelp {Injini hujibu wakati kikomo cha muda au kina kinapofikiwa kwanza. Sufuri inamaanisha hakuna kikomo kwa uga huo.}
translate Z PlayFromHereLimit {Weka kikomo cha muda na kina}
translate Z PlayFromHereBusy {Maliza ukaguzi wa sasa au Maliza Mchezo kwanza.}
translate Z TreeTrainingEndOfLine {Mwisho wa mstari umefikiwa.}
translate Z TreeTrainingMoveNotInBase {Hatua hii haiko kwenye hifadhidata.}
translate Z LockTree {Funga}
translate Z TreeDepth {Kina cha mti (nusu hatua):}
translate Z TreeLocked {imefungwa}
translate Z TreeTimingSearch {tafuta}
translate Z TreeTimingStats {takwimu}
translate Z TreeBest {Bora zaidi}
translate Z TreeBestGames {Michezo Bora ya Miti}
translate Z TreeFindAnyAnn {maelezo yoyote}
translate Z TreeFindStalePos {Nafasi ya sasa hailingani tena na nafasi ya mti iliyofafanuliwa.\nRudi kwayo kisha ujaribu tena.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate Z TreeTitleRow \
  {Move(s) ECO Frequency Score AvElo Perf avLen AvYear %Draws %Shinda}
translate Z TreeTotal {JUMLA}
translate Z TreeWindowTitle {Mti}
translate Z DoYouWantToSaveFirst {Je, unataka kuokoa kwanza}
translate Z AddToMask {Ongeza kwa Mask}
translate Z RemoveFromMask {Ondoa kutoka kwa Mask}
translate Z AddThisMoveToMask {Ongeza hoja hii kwa Mask}
translate Z SearchMask {Tafuta kwenye Mask}
translate Z DisplayMask {Onyesha Mask}
translate Z Nag {Nambari ya nambari}
translate Z Marker {Alama}
translate Z Include {Jumuisha}
translate Z Exclude {Ondoa}
translate Z MainLine {Mstari kuu}
translate Z Bookmark {Alamisho}
translate Z NewLine {Mstari mpya}
translate Z ToBeVerified {Ili kuthibitishwa}
translate Z ToTrain {Ili kutoa mafunzo}
translate Z Dubious {Inatia shaka}
translate Z ToRemove {Ili kuondoa}
translate Z NoMarker {Hakuna alama}
translate Z ColorMarker {Rangi}
translate Z WhiteMark {Nyeupe}
translate Z GreenMark {Kijani}
translate Z YellowMark {Njano}
translate Z BlueMark {Bluu}
translate Z RedMark {Nyekundu}
translate Z CommentMove {Hoja ya maoni}
translate Z CommentPosition {Nafasi ya maoni}
translate Z AddMoveToMaskFirst {Ongeza hoja kwenye mask kwanza}
translate Z OpenAMaskFileFirst {Fungua faili ya mask kwanza}
translate Z Positions {Vyeo}
translate Z Moves {Inasonga}

# Finder window:
menuText Z FinderFile "Faili" 0
menuText Z FinderFileSubdirs "Angalia katika Subdirectories" 0
menuText Z FinderFileClose "Funga Kitafuta Faili" 0
menuText Z FinderSort "Panga" 0
menuText Z FinderSortType "Aina" 0
menuText Z FinderSortSize "Ukubwa" 0
menuText Z FinderSortMod "Imebadilishwa" 0
menuText Z FinderSortName "Jina" 0
menuText Z FinderSortPath "Njia" 0
menuText Z FinderTypes "Aina" 0
menuText Z FinderTypesScid "Hifadhidata za Scid" 0
menuText Z FinderTypesOld "Hifadhidata za Scid za Umbizo la Zamani" 0
menuText Z FinderTypesPGN "Faili za PGN" 0
menuText Z FinderTypesEPD "Faili za EPD" 0
menuText Z FinderTypesRep "Faili za Repertoire" 0
menuText Z FinderHelp "Msaada" 0
menuText Z FinderHelpFinder "Msaada wa Kitafuta Faili" 0
menuText Z FinderHelpIndex "Msaada Index" 0
translate Z FileFinder {Kitafuta Faili}
translate Z FinderDir {Orodha}
translate Z FinderDirs {Saraka}
translate Z FinderFiles {Faili}
translate Z FinderUpDir {juu}
translate Z FinderCtxOpen {Fungua}
translate Z FinderCtxBackup {Hifadhi nakala}
translate Z FinderCtxCopy {Nakili}
translate Z FinderCtxMove {Sogeza}
translate Z FinderCtxDelete {Futa}

# Player finder:
menuText Z PListFile "Faili" 0
menuText Z PListFileUpdate "Sasisha" 0
menuText Z PListFileClose "Funga Kitafuta Mchezaji" 0
menuText Z PListSort "Panga" 0
menuText Z PListSortName "Jina" 0
menuText Z PListSortElo "Elo" 0
menuText Z PListSortGames "Michezo" 0
menuText Z PListSortOldest "Kongwe zaidi" 0
menuText Z PListSortNewest "Mpya zaidi" 2

# Tournament finder:
menuText Z TmtFile "Faili" 0
menuText Z TmtFileUpdate "Sasisha" 0
menuText Z TmtFileClose "Funga Kitafuta Mashindano" 0
menuText Z TmtSort "Panga" 0
menuText Z TmtSortDate "Tarehe" 0
menuText Z TmtSortPlayers "Wachezaji" 0
menuText Z TmtSortGames "Michezo" 0
menuText Z TmtSortElo "Elo" 0
menuText Z TmtSortSite "Tovuti" 0
menuText Z TmtSortEvent "Tukio" 1
menuText Z TmtSortWinner "Mshindi" 0
translate Z TmtLimit "Kikomo cha Orodha"
translate Z TmtMeanElo "Inamaanisha Elo"
translate Z TmtNone "Hakuna mashindano yanayolingana yaliyopatikana."

# Graph windows:
menuText Z GraphFile "Faili" 0
menuText Z GraphFileColor "Hifadhi kama Rangi PostScript..." 8
menuText Z GraphFileGrey "Hifadhi kama Greyscale PostScript..." 8
menuText Z GraphFileClose "Funga Dirisha" 6
menuText Z GraphOptions "Chaguo" 0
menuText Z GraphOptionsWhite "Nyeupe" 0
menuText Z GraphOptionsBlack "Nyeusi" 0
menuText Z GraphOptionsBoth "Zote mbili" 1
menuText Z GraphOptionsPInfo "Kicheza Maelezo ya Mchezaji" 0
menuText Z GraphOptionsEloFile "Elo kutoka kwa faili ya ukadiriaji" 0
menuText Z GraphOptionsEloDB "Elo kutoka hifadhidata" 0
translate Z GraphFilterTitle "Kichujio cha Grafu: asilimia ya michezo inayofikia nafasi"
translate Z GraphAbsFilterTitle "Kichujio cha Grafu: marudio ya michezo"
translate Z GraphWinPctTitle "Kichujio cha Grafu: shinda % (1-0 na 0-1) katika nafasi ya sasa baada ya mwaka"
translate Z ConfigureFilter "Sanidi X-Axes kwa Mwaka, Ukadiriaji na Uhamishaji"
translate Z FilterEstimate "Kadiria"
translate Z TitleFilterGraph "scidCommunity: Grafu ya Kichujio"
translate Z WinPct "Shinda %"
translate Z GraphLine "Chati ya mstari"
translate Z GraphBar "Chati ya Baa"
translate Z GraphPopup "Bodi Ibukizi"
translate Z PgnVarClose {Funga vibadala vyote}
translate Z PgnVarOpen {Fungua anuwai zote}
translate Z PgnEvaluate {Tathmini}
translate Z PgnSaveEval {Hifadhi Tathmini}
translate Z PgnOptShort "Kichwa kifupi (cha mistari-3)."
translate Z PgnOptSymbols "Maelezo ya Alama"
translate Z PgnOptIndentC "Pendekeza Maoni"
translate Z PgnOptIndentV "Tofauti za Ident"
translate Z PgnOptColumn "Mtindo wa Safu wima (sogea moja kwa kila mstari)"
translate Z PgnOptSpace "Nafasi baada ya Nambari za Kusonga"
translate Z PgnOptStripMarks "Ondoa Misimbo ya Rangi ya Mraba/Arrow"
translate Z PgnOptBoldMainLine "Tumia Maandishi Makali kwa Usogezaji Mstari Mkuu"
translate Z PgnOptCenter "Hoja ya Sasa ya Kituo"

# Analysis window:
translate Z AddAllVariations {Ongeza Tofauti Zote}
translate Z AddMove {Ongeza Hoja}
translate Z RemoveMove {Ondoa Hoja}
translate Z Annotate {Dokeza}
translate Z FinishGame {Maliza mchezo}
translate Z StartEngine {Anza injini}
translate Z LockEngine {Funga injini kwa nafasi ya sasa}
translate Z AnalysisCommand {Amri ya Uchambuzi}
translate Z PreviousChoices {Chaguo Zilizotangulia}
translate Z AnnotateTime {Muda kwa kila hoja kwa sekunde.}
translate Z AnnotateAll {Kwa hatua za pande zote mbili}
translate Z AnnotateWhite {Kwa miondoko ya Nyeupe pekee}
translate Z AnnotateBlack {Kwa miondoko ya Nyeusi pekee}
translate Z AnnotateBlundersOnlyScoreChange {Uchanganuzi unaripoti makosa, na mabadiliko ya alama kutoka/hadi:}
translate Z LowPriority {Kipaumbele cha Chini cha CPU}
translate Z ConfigureInformant {Thamani za habari}
translate Z Informant!? {Hoja ya kuvutia}
translate Z Informant? {Hoja mbaya}
translate Z Informant?? {Blunder}
translate Z Informant?! {Hoja ya kutia shaka}
translate Z Informant+= {Nyeupe ina faida kidogo}
translate Z Informant+/- {Nyeupe ina faida wazi}
translate Z Informant+- {Nyeupe ina faida ya kuamua}
translate Z Informant+-- {Nyeupe ina faida ya kuponda}
translate Z AnalysisAutoCommentTooltip {Tengeneza maoni ya AI kwa mchezo mzima}
translate Z MoveLabelBest {Bora}
translate Z MoveLabelExcellent {Bora sana}
translate Z MoveLabelGood {Nzuri}
translate Z MoveLabelInaccuracy {Ukosefu wa usahihi}
translate Z MoveLabelMistake {Kosa}
translate Z MoveLabelBlunder {Kosa kubwa}
translate Z MoveLabelBrilliant {Bora zaidi}
translate Z MoveLabelGreat {Nzuri mno}
translate Z MoveLabelMiss {Nafasi iliyokosekana}
translate Z MoveLabelForced {Lazima}
translate Z MoveLabelBook {Nadharia}
translate Z GameComment {Maoni ya Mchezo}
translate Z GameCommentTooltip {Changanua mchezo kwa hatua zilizofafanuliwa na utoe muhtasari wa AI}
translate Z ReviewGameButton {Mapitio ya mchezo}
translate Z ReviewGameButtonTooltip {Pitia kila hatua ya mstari wa sasa na ipe lebo}
translate Z ReviewMoveButton {Maoni ya hatua}
translate Z ReviewMoveButtonTooltip {Ipe lebo hatua iliyochezwa hapa na iandike}
translate Z ReviewSettings {Mipangilio ya mapitio}
translate Z ReviewSettingsTooltip {Configure the review settings}
translate Z ToolsWhatThreat {Tishio ni nini?}
translate Z ToolsWhatThreatTooltip {Uliza injini upande unaocheza unatishia nini}
translate Z WhatThreatRunning {Uchambuzi wa vitisho tayari unaendelea.}
translate Z WhatThreatNoEngine {Hakuna injini iliyowekwa. Chagua moja katika Zana -> Orodha ya injini, au fungua kwanza dirisha la injini.}
translate Z WhatThreatNoPosition {Hakuna nafasi ya kuangalia.}
translate Z WhatThreatNoMove {Hakuna hatua ya kutoa maoni hapa. Nenda kwanza kwenye hatua katika mchezo.}
translate Z WhatThreatFailed {Uchambuzi wa vitisho haukuweza kuendeshwa: %s}
translate Z WhatThreatNothingForcing {%s hana kitu cha kulazimisha hapa: hakuna hatua inayoshinda nyenzo au kutoa cheki.}
translate Z ReviewVerifier {Injini ya uthibitishaji}
translate Z ReviewVerifierOff {Imezimwa (hakuna uthibitisho)}
translate Z ReviewVarLines {Mibadala ya kuandika}
translate Z ReviewVarCp {Tofauti ya mibadala (cp)}
translate Z ReviewReplaceMarks {Badilisha alama na tathmini zinazokinzana}
translate Z ReviewLabelsTab {Lebo}
translate Z ReviewLabelsIntro {Hizi huchagua maneno ambayo ukaguzi huandika katika maoni ya hoja ya mchezo (Mapitio ya Mchezo, maelezo ya kundi na Hamisha Maoni sawa); %eval ...] huandikwa kila wakati; alama za ubao hazibadilishwi na masanduku haya.}
translate Z ReviewLabelDescBest {hoja ya juu, chaguo la kwanza la injini}
translate Z ReviewLabelDescExcellent {kuteleza, chini ya 2% nafasi ya kushinda iliyopotea}
translate Z ReviewLabelDescGood {kuteleza, nafasi ya kushinda 2–5% imepotea}
translate Z ReviewLabelDescInaccuracy {hitilafu, nafasi ya kushinda 5–10% imepotea}
translate Z ReviewLabelDescMistake {hitilafu, nafasi ya kushinda 10–20% imepotea}
translate Z ReviewLabelDescBlunder {kosa, 20% au zaidi nafasi ya kushinda imepotea}
translate Z ReviewLabelDescBrilliant {sadaka ya sauti, hoja ya juu na si tayari kushinda}
translate Z ReviewLabelDescGreat {hoja pekee, huweka mchezo au kuokoa nafasi iliyopotea}
translate Z ReviewLabelDescMiss {faida ya kushinda kutupwa mbali}
translate Z ReviewLabelDescForced {hoja pekee ya kisheria, hakuna hoja nyingine inayoweza kuchezwa}
translate Z ReviewLabelDescBook {hoja ya kitabu, hufuata kitabu cha ufunguzi}
translate Z ReviewMoveWait {Subiri kina cha mapitio}
translate Z ReviewMovetime {Kikomo cha muda (ms)}
translate Z ReviewCloudAdopted {%s from the cloud}
translate Z ReviewCloudEval {Cloud pre-pass}
translate Z ReviewEstimatedRating {alama ya utendaji (kutoka mchezo huu)}
translate Z ReviewOpeningMoves {Hatua za kufungua}
translate Z ReviewFromPreset {%s (kutoka wasifu wa injini)}
translate Z ReviewProgress {Inapitia nafasi %s kati ya %s}
translate Z ReviewWaitForDepth {Inasubiri kina %s}
translate Z ReviewFailed {Mapitio yameshindikana: %s}
translate Z ReviewCoach {Maandishi ya kocha}
translate Z ReviewCoachProgress {inaandika %s kati ya %s · maandishi %s kati ya %s}
translate Z ReviewCoachStreamWaiting {Inasubiri jibu...}
translate Z ReviewWriting {Inaandika ukaguzi...}
translate Z ReviewCoachSettings {Mipangilio ya kocha...}
translate Z ReviewTab {Kagua}
translate Z ReviewCoachTab {Kocha}
translate Z CoachRequestCeilingLabel {Jumla ya kikomo cha muda (sekunde):}
translate Z CoachRequestCeilingHint {Ombi zima limesimamishwa baada ya muda mrefu, hata wakati bado linajibu. Hakuna kikomo kinachoruhusu mtindo wa polepole kumaliza hata hivyo kwa muda mrefu unahitaji.}
translate Z CoachCeilingNoLimit {Hakuna kikomo}
translate Z CoachIdleTimeoutLabel {Kataa baada ya kutojibu kwa (dakika):}
translate Z CoachIdleTimeoutHint {Ikiwa hakuna data inayofika kwa dakika hii nyingi ombi litasimamishwa na kujaribiwa tena (0 huizima). Jumla ya muda ulio juu bado unaweza kusimamisha jibu ambalo bado linawasili.}
translate Z CoachEffortLabel {Juhudi za hoja:}
translate Z CoachEffortOllamaHint {Mpangilio wa mawazo wa Olivera kwa mtindo huu.}
translate Z CoachEffortOllamaUnreadHint {Udhibiti wa kufikiri wa mfano haukuweza kusoma; kweli au uongo hutumwa kama mpangilio wa fikra wa Ollama.}
translate Z CoachEffortOpenAIHint {Thamani kipengele hiki kinakubaliwa kwa muundo huu. Thamani ambayo haikubali inaweza kushindwa ombi.}
translate Z CoachEffortOpenAIUnknownHint {Mwisho huu hautangazi viwango vyake vya hoja; haya ni majina ya kawaida, si orodha ya uhakika.}
translate Z CoachEffortPGSHint {Imetumwa kama juhudi_ya_kusababu. chaguo-msingi ya mfano haitumii chochote; hakuna anayezima kufikiria ni wapi mtindo unaiunga mkono, na viwango vya juu vinauliza kufikiria zaidi.}
translate Z CoachEffortPGSThinkOff {Imeandikwa kwa mfano huu: haifikirii kwa default; chagua juu au upeo wa kuwasha fikra.}
translate Z CoachEffortPGSThinkOn {Imeandikwa kwa mfano huu: inafikiri kwa chaguo-msingi; usichague lolote kwa jibu la haraka na la moja kwa moja.}
translate Z CoachThinkingLevelLabel {Kiwango cha kufikiria:}
translate Z CoachThinkingBudgetLabel {Bajeti ya kufikiria:}
translate Z CoachEffortGeminiLevelHint {Ni kiasi gani mfano unaweza kufikiria kabla ya kujibu.}
translate Z CoachEffortGeminiBudgetHint {Ishara ambazo mtindo unaweza kutumia kufikiria, au 0 kuzima kufikiria mahali ambapo mtindo unaruhusu.}
translate Z CoachEffortDeepSeekHint {Juhudi za DeepSeek za hoja kwa ombi hili.}
translate Z CoachModelsLoading {Inapakia miundo...}
translate Z CoachModelsNeedKey {Ingiza ufunguo wa API kwanza ili kupakia orodha ya muundo.}
translate Z CoachModelsNeedEndpoint {Weka mwisho kwanza ili kupakia orodha ya miundo.}
translate Z CoachModelsFailed {Haikuweza kupakia orodha ya muundo kutoka}
translate Z CoachPresetLabel {Weka Mapema:}
translate Z CoachPresetSaveAs {Hifadhi kama...}
translate Z CoachPresetUpdate {Sasisha}
translate Z CoachPresetDelete {Futa}
translate Z CoachPresetName {Jina lililowekwa mapema:}
translate Z CoachPresetSaveTitle {Hifadhi kuweka mapema}
translate Z ReviewCoachNoModel {Maandishi ya kocha yamewashwa, lakini hakuna modeli iliyowekwa. Fungua mipangilio ya ukaguzi na uchague kichupo cha Coach kuchagua mtoa huduma na modeli.}
translate Z ReviewCoachKept {Ukaguzi umeghairiwa: %s kati ya %s maelezo ya kocha yamehifadhiwa.}
translate Z ReviewCoachFailed {Kocha nathari: %s ya %s majibu yameshindwa; %s akarudi na nathari. Ushindi wa kwanza ulikuwa: %s}
translate Z ReviewCoachDiscarded {Ukaguzi umekamilika, lakini maandishi ya kocha yametupwa: mchezo mwingine ulifunguliwa wakati modeli ilikuwa inaandika.}
translate Z ReviewCoachSummaryLabel {Muhtasari}
translate Z ReviewCoachLevelLabel {Kiwango}
translate Z ReviewCoachOpeningLabel {Ufunguzi}
translate Z ReviewCoachOpeningPhase {Awamu ya ufunguzi}
translate Z ReviewCoachMiddlegamePhase {Awamu ya mchezo wa kati}
translate Z ReviewCoachEndgamePhase {Awamu ya mwisho ya mchezo}
translate Z ReviewCoachPhase {husogeza %d-%d - usahihi W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate Z ReviewReportMarker {Tathmini ya mchezo}
translate Z ReviewReportSide {%s: %s%% usahihi, ACPL %d}
translate Z ReviewReportKeyMoments {Matukio muhimu: %s}
translate Z ReviewReportPhases {Awamu: %s}
translate Z ReviewReportPhase {%s husogeza %d-%d (%s %.1f / %s %.1f)}
translate Z ReviewReportOpening {ufunguzi}
translate Z ReviewReportMiddlegame {mchezo wa kati}
translate Z ReviewReportEndgame {mwisho wa mchezo}
translate Z TimeMs {Saa(ms)}


# Book window
translate Z Book {Kitabu}
translate Z OtherBookMoves {Kitabu cha mpinzani}
translate Z OtherBookMovesTooltip {Hatua ambazo mpinzani ana jibu}
translate Z Alphabetical {Kialfabeti}
translate Z BookCount {Vitabu}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate Z ObrBookMove {Sogeza}
translate Z ObrBookGames {Michezo}
translate Z ObrBookFrequency {Mzunguko}
translate Z ObrBookScore {Alama}
translate Z ObrBookWDB {W/D/B%}
translate Z ObrBookElo {Elo}
translate Z ObrBookPerf {Perf}
translate Z ObrBookNoStats {(hakuna takwimu)}
translate Z ObrBookDetail {%s  %d michezo (frequency %.1f%%): +%d =%d -%d (Nyeupe/Sare/Nyeusi) alama %.1f%%  Elo %s  Perf %s  rangi %s  bendera 0x%02X}
translate Z ObrColourRed {nyekundu}
translate Z ObrColourBlue {bluu}
translate Z ObrColourGreen {kijani}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate Z CtgChooseSource {Chagua kitabu cha CTG (.ctg): faili zake za .cto na .ctb lazima ziwe kwenye folda moja}
translate Z CtgChooseDest {Chagua mahali pa kuhifadhi kitabu cha OBR (.obr)}
translate Z CtgConverting {Kugeuza}
translate Z CtgConvertDone {Kitabu kimehifadhiwa:}

# Configure Engines dialog:
translate Z EngineList {Sanidi Injini}
translate Z EngineName {Jina}
translate Z EngineCmd {Amri}
translate Z EngineArgs {Vigezo}
translate Z EngineLimits {Mipaka}
translate Z EngineLimitsHint {Acha uwanja tupu maana hakuna kikomo.}
translate Z EngineLimitsInvalid {Kina 1-500 na kikomo cha muda 1-3600000 ms; acha uwanja tupu maana hakuna kikomo.}
translate Z EngineDir {Orodha}
translate Z EngineElo {Elo}
translate Z EngineTime {Tarehe}
translate Z EngineNew {Mpya}
translate Z EngineEdit {Hariri}
translate Z EngineRequired {Maeneo yenye herufi nzito yanahitajika; wengine ni hiari}
translate Z EngineNameInUse {Injini iitwayo %s ipo tayari. Hifadhi hii kama %s?}
translate Z EngineProtocol {Itifaki ya mawasiliano}
translate Z EngineNotation {Nukuu ya hatua}
translate Z EngineFlipEvaluation {Geuza mtazamo wa tathmini}
translate Z EngineShowLog {Onyesha logi ya mawasiliano}
translate Z EboardGuideReplay {E-board: mchezo wa marudiano unaoongozwa}
translate Z EboardGuideReplayTip {Mara tu unaposogeza taa za ubao, nenda kwenye hatua inayofuata ya mchezo}
translate Z EboardGuidePause {E-board: sitisha kabla ya hatua inayofuata (sekunde)}
translate Z EboardGuidePauseTip {Wakati wa kufikiria baada ya kuchukua hatua, kabla ya ubao kuwasha inayofuata}
translate Z EboardGuidePauseAnnotated {Ubao wa kielektroniki: acha kwenye miondoko ya maelezo}
translate Z EboardGuidePauseAnnotatedTip {Wakati hoja ina maoni au alama ya kidokezo (!!, !, !?, ?!, ?, ??), subiri Mbele kabla ya kuwasha hatua inayofuata.}
translate Z EngineNetworkd {Kubali miunganisho ya mbali}
translate Z EngineSelect {Chagua injini ya sasa}
translate Z EngineAddLocal {Ongeza injini ya ndani}
translate Z EngineAddRemote {Ongeza injini ya mbali}
translate Z EngineReload {Pakia tena injini ya sasa}
translate Z EngineClone {Unda nakala ya injini ya sasa}
translate Z EngineDuplicate {Nakili}
translate Z EngineDelete {Futa injini ya sasa}
translate Z EngineOpenWindow {Fungua Dirisha la Injini}
translate Z EngineShortcut {Njia ya mkato}
translate Z EngineShortcutNone {Hakuna}
translate Z EngineShortcutWindow {Dirisha %s (%s)}
translate Z EngineShortcutKeys {Vifunguo vya njia ya mkato}
translate Z EngineShortcutKeysHelp {Chagua ufunguo unaoanza kila dirisha la injini. Bonyeza Badilisha ..., kisha mchanganyiko muhimu unayotaka. Kitufe ambacho tayari kimetumiwa na amri nyingine kimekataliwa.}
translate Z EngineShortcutChange {Badilisha...}
translate Z EngineShortcutReset {Weka upya kwa F2 na F3}
translate Z EngineShortcutPress {Bonyeza mchanganyiko mpya wa vitufe kwa Dirisha la Injini %s.\nEscape inaghairi.}
translate Z EngineShortcutInUse {Ufunguo %s tayari unatumiwa na amri nyingine. Chagua nyingine.}
translate Z EngineShortcutUnsafe {Chagua kitufe cha kukokotoa, au mseto wa vitufe unaojumuisha Ctrl, Alt au Amri.}
translate Z EngineShortcutReserved {Ufunguo huo umehifadhiwa na mfumo wa uendeshaji au kwa uhariri wa maandishi. Chagua nyingine.}

# PGN window menus:
menuText Z PgnFile "Faili" 0
menuText Z PgnFileCopy "Nakili Mchezo kwenye Ubao wa kunakili" 0
menuText Z PgnFilePrint "Chapisha hadi Faili..." 0
menuText Z PgnFileClose "Funga Dirisha la PGN" 10
menuText Z PgnOpt "Onyesho" 0
menuText Z PgnOptColor "Onyesho la Rangi" 0
menuText Z PgnOptShort "Kichwa kifupi (cha mistari-3)." 0
menuText Z PgnOptSymbols "Maelezo ya Alama" 1
menuText Z PgnOptIndentC "Weka Maoni" 0
menuText Z PgnOptIndentV "Tofauti za Ident" 7
menuText Z PgnOptColumn "Mtindo wa Safu wima (sogea moja kwa kila mstari)" 1
menuText Z PgnOptSpace "Nafasi baada ya Nambari za Kusonga" 1
menuText Z PgnOptStripMarks "Ondoa Misimbo ya Rangi ya Mraba/Arrow" 1
menuText Z PgnOptBoldMainLine "Tumia Maandishi Makali kwa Usogezaji Mstari Mkuu" 4
menuText Z PgnOptCenter "Hoja ya Sasa ya Kituo" 7
menuText Z PgnColor "Rangi" 0
menuText Z PgnColorHeader "Kijajuu..." 0
menuText Z PgnColorAnno "Vidokezo..." 0
menuText Z PgnColorComments "Maoni..." 0
menuText Z PgnColorVars "Tofauti..." 0
menuText Z PgnColorBackground "Mandharinyuma..." 0
menuText Z PgnColorMain "Mstari mkuu..." 0
menuText Z PgnColorCurrent "Mandharinyuma ya sasa ya kusogeza..." 1
menuText Z PgnHelp "Msaada" 0
menuText Z PgnHelpPgn "Msaada wa PGN" 0
menuText Z PgnHelpIndex "Kielezo" 0
translate Z PgnWindowTitle {Nukuu - mchezo %u}

# Notation pane (PGN window) button tooltips:
translate Z TBLookupTooltip {Utaftaji wa Jedwali kwenye Lichess}
translate Z LichessEvalTooltip {Tathmini ya wingu ya Lichess kwa nafasi ya sasa}
translate Z LichessUploadTooltip {Pakia mchezo kwa Lichess.org}
translate Z ChessComTooltip {Fungua mchezo katika bodi ya uchanganuzi ya Chess.com}
translate Z ChessDBTooltip {Fungua nafasi ya sasa katika ChessDB.cn}
translate Z LichessOpenExTooltip {Lichess Ufunguzi Explorer kwa nafasi ya sasa}
translate Z LichessMonitorTooltip {Sitisha/Rejesha masasisho ya moja kwa moja}

# Crosstable window menus:
menuText Z CrosstabFile "Faili" 0
menuText Z CrosstabFileText "Chapisha hadi Faili ya Maandishi..." 9
menuText Z CrosstabFileHtml "Chapisha hadi Faili ya HTML..." 9
menuText Z CrosstabFileClose "Funga Dirisha linaloweza kuvuka" 0
menuText Z CrosstabEdit "Hariri" 0
menuText Z CrosstabEditEvent "Tukio" 0
menuText Z CrosstabEditSite "Tovuti" 0
menuText Z CrosstabEditDate "Tarehe" 0
menuText Z CrosstabOpt "Onyesho" 0
menuText Z CrosstabOptAll "Cheza-yote" 0
menuText Z CrosstabOptSwiss "Uswisi" 0
menuText Z CrosstabOptKnockout "Mtoano" 0
menuText Z CrosstabOptAuto "Otomatiki" 1
menuText Z CrosstabOptAges "Umri katika Miaka" 8
menuText Z CrosstabOptNats "Utaifa" 0
menuText Z CrosstabOptRatings "Ukadiriaji" 0
menuText Z CrosstabOptTitles "Majina" 0
menuText Z CrosstabOptBreaks "Alama za Mapumziko" 4
menuText Z CrosstabOptDeleted "Jumuisha Michezo Iliyofutwa" 8
menuText Z CrosstabOptColors "Rangi (Jedwali la Uswizi pekee)" 0
menuText Z CrosstabOptColumnNumbers "Safu wima zenye nambari (Jedwali la kucheza-yote pekee)" 2
menuText Z CrosstabOptGroup "Alama za Kikundi" 0
menuText Z CrosstabSort "Panga" 0
menuText Z CrosstabSortName "Jina" 0
menuText Z CrosstabSortRating "Ukadiriaji" 0
menuText Z CrosstabSortScore "Alama" 0
menuText Z CrosstabColor "Rangi" 0
menuText Z CrosstabColorPlain "Maandishi Sahihi" 0
menuText Z CrosstabColorHyper "Hypertext" 0
menuText Z CrosstabHelp "Msaada" 0
menuText Z CrosstabHelpCross "Msaada wa Mtambuka" 0
menuText Z CrosstabHelpIndex "Msaada Index" 0
translate Z SetFilter {Weka Kichujio}
translate Z AddToFilter {Ongeza kwenye Kichujio}
translate Z Swiss {Uswisi}
translate Z Category {Kategoria}

# Opening report window menus:
menuText Z OprepFile "Faili" 0
menuText Z OprepFileText "Chapisha hadi Faili ya Maandishi..." 9
menuText Z OprepFileHtml "Chapisha hadi Faili ya HTML..." 9
menuText Z OprepFileOptions "Chaguo..." 0
menuText Z OprepFileClose "Funga Dirisha la Ripoti" 0
menuText Z OprepFavorites "Vipendwa" 1
menuText Z OprepFavoritesAdd "Ongeza Ripoti..." 0
menuText Z OprepFavoritesEdit "Hariri Ripoti Vipendwa..." 0
menuText Z OprepFavoritesGenerate "Tengeneza Ripoti..." 0
menuText Z OprepHelp "Msaada" 0
menuText Z OprepHelpReport "Msaada wa Kufungua Ripoti" 0
menuText Z OprepHelpIndex "Msaada Index" 0

# Header search:
translate Z HeaderSearch {Utafutaji wa Kichwa}
translate Z EndSideToMove {Upande wa kusonga mwisho wa mchezo}
translate Z GamesWithNoECO {Michezo bila ECO?}
translate Z GameLength {Urefu wa mchezo}
translate Z FindGamesWith {Tafuta michezo iliyo na bendera}
translate Z StdStart {Anza isiyo ya kawaida}
translate Z Promotions {Matangazo}
translate Z Variations {Tofauti}
translate Z Annotations {Maelezo}
translate Z DeleteFlag {Futa bendera}
translate Z WhiteOpFlag {Ufunguzi mweupe}
translate Z BlackOpFlag {Ufunguzi mweusi}
translate Z MiddlegameFlag {Mchezo wa kati}
translate Z EndgameFlag {Mwisho wa mchezo}
translate Z NoveltyFlag {Upya}
translate Z PawnFlag {Muundo wa pawn}
translate Z TacticsFlag {Mbinu}
translate Z QsideFlag {Mchezo wa Queenside}
translate Z KsideFlag {Kingside kucheza}
translate Z BrilliancyFlag {Kipaji}
translate Z BlunderFlag {Blunder}
translate Z UserFlag {Mtumiaji}
translate Z PgnContains {PGN ina maandishi}
translate Z PgnTag {Lebo}
translate Z TagContains {ina}
translate Z TagValuesTip {Orodhesha thamani zote za lebo hii (kwa mfano, wachambuzi wote) na idadi ya michezo ya kila mchezo.}
translate Z TagValuesNone {Hakuna mchezo ulio na lebo "%s".}
translate Z TagValuesTotal {%1$s majina, michezo %2$s}
translate Z EcoCodesTotal {%1$s misimbo, michezo %2$s}
translate Z TagValuesWritten {Na maandishi}
translate Z TagValuesReplaceTip {Chagua jina moja au zaidi kwenye orodha na ubadilishe na hili}
translate Z TagValuesConfirm {Badilisha lebo "%1$s"ya %2$s michezo kwa"%3$s"?}
translate Z Variant {Lahaja}
translate Z Annotator {Mchambuzi}
translate Z Cmnts {Michezo yenye maelezo pekee}

# Game list window:
translate Z GlistNumber {Nambari}
translate Z GlistWhite {Nyeupe}
translate Z GlistBlack {Nyeusi}
translate Z GlistWElo {W-Elo}
translate Z GlistBElo {B-Elo}
translate Z GlistEvent {Tukio}
translate Z GlistSite {Tovuti}
translate Z GlistRound {Mzunguko}
translate Z GlistDate {Tarehe}
translate Z GlistYear {Mwaka}
translate Z GlistEDate {Tarehe ya tukio}
translate Z GlistResult {Matokeo}
translate Z GlistLength {Urefu}
translate Z GlistCountry {Nchi}
translate Z GlistECO {ECO}
translate Z GlistOpening {Ufunguzi}
translate Z GlistEndMaterial {Mwisho-Nyenzo}
translate Z GlistDeleted {Imefutwa}
translate Z GlistFlags {Bendera}
translate Z GlistVars {Tofauti}
translate Z GlistComments {Maoni}
translate Z GlistAnnos {Maelezo}
translate Z GlistStart {Anza}
translate Z GlistGameNumber {Nambari ya mchezo}
translate Z GlistAverageElo {Wastani wa Elo}
translate Z GlistRating {Ukadiriaji}
translate Z GlistFindText {Tafuta maandishi}
translate Z GlistMoveField {Sogeza}
translate Z GlistEditField {Sanidi}
translate Z GlistAddField {Ongeza}
translate Z GlistDeleteField {Ondoa}
translate Z GlistWidth {Upana}
translate Z GlistAlign {Pangilia}
translate Z GlistAlignL {Pangilia: kushoto}
translate Z GlistAlignR {Pangilia: kulia}
translate Z GlistAlignC {Pangilia: katikati}
translate Z GlistColor {Rangi}
translate Z GlistSep {Kitenganishi}
translate Z GlistCurrentSep {-- Sasa --}
translate Z GlistNewSort {Mpya}
translate Z GlistAddToSort {Ongeza}

# base sorting
translate Z GsortSort {Panga...}
translate Z GsortDate {Tarehe}
translate Z GsortYear {Mwaka}
translate Z GsortEvent {Tukio}
translate Z GsortSite {Tovuti}
translate Z GsortRound {Mzunguko}
translate Z GsortWhiteName {Jina Nyeupe}
translate Z GsortBlackName {Jina Nyeusi}
translate Z GsortECO {ECO}
translate Z GsortResult {Matokeo}
translate Z GsortMoveCount {Hesabu ya Kusogeza}
translate Z GsortAverageElo {Wastani wa Elo}
translate Z GsortCountry {Nchi}
translate Z GsortDeleted {Imefutwa}
translate Z GsortEventDate {Tarehe ya Tukio}
translate Z GsortWhiteElo {Elo Nyeupe}
translate Z GsortBlackElo {Elo Nyeusi}
translate Z GsortComments {Maoni}
translate Z GsortVariations {Tofauti}
translate Z GsortNAGs {NAGs}
translate Z GsortAscending {Kupanda}
translate Z GsortDescending {Kushuka}
translate Z GsortAdd {Ongeza}
translate Z GsortStore {Hifadhi}
translate Z GsortLoad {Mzigo}

# menu shown with right mouse button down on game list.
translate Z GlistRemoveSelectedFromFilter {Ondoa Michezo Iliyochaguliwa Kutoka kwa Kichujio}
translate Z GlistExportSelected {Hamisha Michezo Uliyochaguliwa...}
translate Z GlistRemoveThisGameFromFilter  {Ondoa mchezo huu kwenye Kichujio}
translate Z GlistRemoveGameAndAboveFromFilter  {Ondoa mchezo (na yote yaliyo juu yake) kutoka kwa Kichujio}
translate Z GlistRemoveGameAndBelowFromFilter  {Ondoa mchezo (na yote chini yake) kutoka kwa Kichujio}
translate Z GlistDeleteGame {(Un)Futa mchezo huu}
translate Z GlistDeleteAllGames {Futa michezo yote kwenye kichujio}
translate Z GlistUndeleteAllGames {Futa michezo yote kwenye kichujio}
translate Z GlistMergeGameInBase {Unganisha Mchezo ndani}

# Maintenance window:
translate Z DatabaseName {Jina la Hifadhidata:}
translate Z TypeIcon {Aikoni ya Aina:}
translate Z NumOfGames {Michezo:}
translate Z NumDeletedGames {Michezo iliyofutwa:}
translate Z NumFilterGames {Michezo katika kichujio:}
translate Z YearRange {Masafa ya mwaka:}
translate Z RatingRange {Kiwango cha ukadiriaji:}
translate Z Description {Maelezo}
translate Z Flag {Bendera}
translate Z CustomFlags {Bendera maalum}
translate Z DeleteCurrent {Futa mchezo wa sasa}
translate Z DeleteFilter {Futa michezo ya vichungi}
translate Z DeleteAll {Futa michezo yote}
translate Z UndeleteCurrent {Ondoa mchezo wa sasa}
translate Z UndeleteFilter {Ondoa michezo ya vichungi}
translate Z UndeleteAll {Futa michezo yote}
translate Z DeleteTwins {Futa michezo pacha}
translate Z MarkCurrent {Weka alama kwenye mchezo wa sasa}
translate Z MarkFilter {Weka alama kwenye michezo ya kichujio}
translate Z MarkAll {Weka alama kwenye michezo yote}
translate Z UnmarkCurrent {Ondoa alama kwenye mchezo wa sasa}
translate Z UnmarkFilter {Ondoa alama kwenye michezo ya vichungi}
translate Z UnmarkAll {Ondoa alama kwenye michezo yote}
translate Z Spellchecking {Ukaguzi wa tahajia}
translate Z Players {Wachezaji}
translate Z Events {Matukio}
translate Z Sites {Maeneo}
translate Z Rounds {Mizunguko}
translate Z DatabaseOps {Shughuli za hifadhidata}
translate Z ReclassifyGames {Michezo ya kuainisha ECO}
translate Z CompactDatabase {Database kompakt}
translate Z SortDatabase {Panga hifadhidata}
translate Z AddEloRatings {Ongeza ukadiriaji wa Elo}
translate Z AutoloadGame {Pakia nambari ya mchezo kiotomatiki}
translate Z StripTags {Futa lebo za PGN}
translate Z StripTag {Lebo ya strip}
translate Z Cleaner {Kisafishaji}
translate Z CleanerHelp {Scid Cleaner itafanya vitendo vyote vya matengenezo utakavyochagua kutoka kwenye orodha iliyo hapa chini, kwenye hifadhidata ya sasa.
Mipangilio ya sasa katika uainishaji wa ECO na vidadisi viwili vya kufuta itatumika ukiteua vipengele hivyo.}
translate Z CleanerConfirm {Mara tu matengenezo ya Kisafishaji yanapoanzishwa, haiwezi kukatizwa!

Hii inaweza kuchukua muda mrefu kwenye hifadhidata kubwa, kulingana na kazi ulizochagua na mipangilio yao ya sasa.

Je, una uhakika unataka kuanza utendakazi wa matengenezo uliyochagua?}
# Twinchecker
translate Z TwinCheckUndelete {kupindua; "u" inafuta zote mbili)}
translate Z TwinCheckprevPair {Jozi iliyotangulia}
translate Z TwinChecknextPair {Jozi inayofuata}
translate Z TwinChecker {scidCommunity: Kikagua mchezo pacha}
translate Z TwinCheckTournament {Michezo katika mashindano:}
translate Z TwinCheckNoTwin {Hakuna pacha}
translate Z TwinCheckNoTwinfound {Hakuna pacha aliyetambuliwa kwa mchezo huu.\nIsionyeshe mapacha kwa kutumia dirisha hili, lazima kwanza utumie chaguo la "Futa michezo pacha...".}
translate Z TwinCheckTag {Shiriki lebo...}
translate Z TwinCheckFound1 {Scid amepata michezo pacha ya $matokeo}
translate Z TwinCheckFound2 {na kuweka bendera zao za kufuta}
translate Z TwinCheckNoDelete {Hakuna michezo katika hifadhidata hii ya kufuta.}
translate Z TwinCriteria1 {Mipangilio yako ya kutafuta michezo pacha inaweza\kusababisha michezo isiyo ya mapacha yenye hatua zinazofanana kuwekewa alama ya kuwa mapacha.}
translate Z TwinCriteria2 {Inapendekezwa kuwa ukichagua "Hapana" kwa "hatua sawa", unapaswa kuchagua "Ndiyo" kwa rangi, tukio, tovuti, mipangilio ya mzunguko, mwaka na mwezi.\nJe, ungependa kuendelea na kufuta mapacha hata hivyo?}
translate Z TwinCriteria3 {Inapendekezwa kwamba ubainishe "Ndiyo" kwa angalau mipangilio miwili ya "tovuti moja", "raundi sawa" na "mwaka mmoja".\nJe, ungependa kuendelea na kufuta mapacha hata hivyo?}
translate Z TwinCriteriaConfirm {scidCommunity: Thibitisha mipangilio pacha}
translate Z TwinChangeTag "Badilisha lebo za mchezo zifuatazo:\n\n"
translate Z AllocRatingDescription "Amri hii itatumia faili ya sasa ya kukagua tahajia kuongeza ukadiriaji wa Elo kwa michezo katika hifadhidata hii. Popote ambapo mchezaji hana ukadiriaji wa sasa lakini ukadiriaji wake wakati wa mchezo umeorodheshwa kwenye faili ya kikagua tahajia, ukadiriaji huo utaongezwa."
translate Z RatingOverride "Batilisha ukadiriaji uliopo ambao sio sifuri"
translate Z AddRatings "Ongeza ukadiriaji kwa:"
translate Z AddedRatings {Scid aliongeza ukadiriaji wa $r Elo katika michezo ya $g.}

#Bookmark editor
translate Z NewSubmenu "Menyu ndogo mpya"

# Comment editor:
translate Z AnnotationSymbols  {Alama za Ufafanuzi:}
translate Z NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate Z Comment {Maoni:}
translate Z Format {Umbizo}
translate Z Bold {Ujasiri}
translate Z Italic {Italiki}
translate Z Underline {Piga mstari}
translate Z TextColor {Rangi ya maandishi...}
translate Z CommentDefaultColor {Rangi ya maoni chaguomsingi...}
translate Z CommentFont {Fonti...}
translate Z RemoveFormatting {Ondoa umbizo}
translate Z Family {Familia}
translate Z Size {Ukubwa}
translate Z FontSizeWarning {Ukubwa wa herufi lazima uwe nambari kamili chanya.}
translate Z Green {Kijani}
translate Z Blue {Bluu}
translate Z Red {Nyekundu}
translate Z Brown {Brown}
translate Z CustomColor {Rangi maalum...}
translate Z InsertMark {Weka alama}
translate Z InsertMarkHelp {Weka/ondoa alama: Chagua rangi, aina, mraba.
Weka/ondoa kishale: Bofya kulia miraba miwili.}

# Nag buttons in comment editor:
translate Z GoodMove {Hatua nzuri}
translate Z PoorMove {Hoja mbaya}
translate Z ExcellentMove {Hoja bora}
translate Z Blunder {Blunder}
translate Z InterestingMove {Hoja ya kuvutia}
translate Z DubiousMove {Hoja ya kutia shaka}
translate Z WhiteDecisiveAdvantage {Nyeupe ina faida ya kuamua}
translate Z BlackDecisiveAdvantage {Nyeusi ina faida ya kuamua}
translate Z WhiteClearAdvantage {Nyeupe ina faida wazi}
translate Z BlackClearAdvantage {Nyeusi ina faida wazi}
translate Z WhiteSlightAdvantage {Nyeupe ina faida kidogo}
translate Z BlackSlightAdvantage {Nyeusi ina faida kidogo}
translate Z WhiteCrushing {Nyeupe ina faida ya kuponda}
translate Z BlackCrushing {Nyeusi ina faida ya kuponda}
translate Z Equality {Usawa}
translate Z Unclear {Si wazi}
translate Z Diagram {Mchoro}
translate Z OnlyMove {Sogeza tu}
translate Z ActiveEquality {Nafasi sawa, nafasi ya kazi}
translate Z WhiteInitiative {Nyeupe ina mpango}
translate Z BlackInitiative {Black ina mpango}
translate Z WhiteAttack {Nyeupe ina shambulio}
translate Z BlackAttack {Black ina mashambulizi}
translate Z BetterIs {Bora ni}
translate Z WorseMove {Hoja mbaya zaidi}
translate Z EquivalentMove {Hoja sawa}

# Board search:
translate Z BoardSearch {Utafutaji wa Bodi}
translate Z FilterOperation {Uendeshaji kwenye kichujio cha sasa:}
translate Z SearchAllOpenDatabases {Hifadhidata zote wazi}
translate Z SearchAllSkipped {Utafutaji ulisimamishwa baada ya hitilafu. %d hifadhidata huria haikutafutwa.}

# Choosing the databases a search runs on:
translate Z SelectDatabases {Hifadhidata}
translate Z DBSelectTitle {Hifadhidata za kutafuta}
translate Z SelectDBPreset {Weka mapema:}
translate Z DBColumnName {Jina}
translate Z DBColumnStatus {Hali}
translate Z DBColumnGames {Michezo}
translate Z DBColumnMemory {Kumbukumbu}
translate Z DBColumnFile {Faili}
translate Z DBColumnFolder {Folda}
translate Z DBStatusOpen {Fungua #%s}
translate Z DBStatusClosed {Haijafunguliwa}
translate Z DBSelectNone {Hakuna hifadhidata iliyochaguliwa}
translate Z DBSelectOne {%s (Hifadhi %s)}
translate Z DBSelectOneClosed {%s (haijafunguliwa)}
translate Z DBSelectMany {%s hifadhidata — %s haijafunguliwa}
translate Z DBSelectPicked {%s imechaguliwa — %s haijafunguliwa}
translate Z DBSelectSearchMany {Inatafuta %s vichujio vya hifadhidata.}
translate Z DBSelectFailedOpen {%s hifadhidata haikuweza kufunguliwa na haikutafutwa: %s}
translate Z DBSelectSets {Maoni}
translate Z DBSelectSetsHint {Mwonekano u matokeo ya utafutaji mmoja juu ya hifadhidata. Tafuta tena ndani yake ili kuboresha.}
translate Z DBSelectSet {Tazama}
translate Z DBSelectSetUse {Tafuta mwonekano huu}
translate Z DBSelectSetClose {Mwonekano wa karibu}
translate Z MergedListTitle {Orodha ya michezo iliyounganishwa}
translate Z MergedViewTitle {Tazama %s}
translate Z MergedPrev {Ukurasa uliotangulia}
translate Z MergedNext {Tukio unaofuata}
translate Z MergedStatus {%s hifadhidata, michezo %s; wewe %s}
translate Z Number {Nambari}
translate Z MergedCopyPgn {Nakili michezo kama PGN}
translate Z MergedOneList {Orodha moja kwa chaguo-msingi}
translate Z MergedDatabases {Hifadhidata (%s)}
translate Z MergedPagerAuto {Safu mlalo (%s otomatiki)}
translate Z MergedPagerAll {Michezo yote}
translate Z MergedPagerCustom {Maalum... %s}
translate Z MergedPagerCustomAsk {Maalum...}
translate Z MergedPagerRows {Michezo kwa kila ukurasa:}
translate Z MergedPagerPage {Tengeneza %s wa %s}
translate Z MergedMembersTitle {Hifadhidata}
translate Z MergedMembersAdd {Ongeza hifadhidata...}
translate Z MergedMembersRemove {Ondoa}
translate Z MergedNoSet {Mwonekano huu sio matokeo ya utafutaji, kwa hivyo hifadhidata za kuhariri.}
translate Z MergedChainGone {Utafutaji ambao ulifanya mtazamo huu haupatikani tena, kwa hifadhidata haiwezi kuletwa kwa matokeo sawa.}
translate Z MergedReplay {Utafutaji kwenye %s}
translate Z MergedStaleDatabase {Hifadhidata katika orodha hii ilifungwa. Tafuta tena ili kuonyesha upya orodha.}
translate Z MergedFlagFailed {%s kati ya michezo %s haikuweza kubadilishwa: %s}
translate Z SearchSetName {Tazama %s · %s}
translate Z DBPresetReplace {Seti ya awali yenye jina hili ipo - Hifadhi itaibadilisha.}
translate Z DBPresetHint {Imejazwa awali kutoka kwa hifadhidata zilizochaguliwa; hariri jina ili kuhifadhi uwekaji awali wa pili juu ya hifadhidata zilezile.}
translate Z DBPresetDelete {Ungependa kufuta "%s" iliyowekwa mapema?}
translate Z SearchResultGone {Mchezo ambao matokeo haya yametoka kuwa haupo tena katika hifadhidata hiyo.}
translate Z FilterAnd {NA (Zuia kichujio)}
translate Z FilterOr {AU (Ongeza kwenye kichujio)}
translate Z FilterIgnore {IGNORE (Weka upya kichujio)}
translate Z FilterInvert {Geuza}
translate Z SearchType {Aina ya utafutaji:}
translate Z SearchBoardExact {Msimamo halisi (vipande vyote kwenye miraba sawa)}
translate Z SearchBoardPawns {Pauni (nyenzo sawa, pawn zote kwenye miraba sawa)}
translate Z SearchBoardFiles {Faili (nyenzo sawa, pawns zote kwenye faili sawa)}
translate Z SearchBoardAny {Yoyote (nyenzo sawa, pawns na vipande popote)}
translate Z SearchInRefDatabase {Tafuta katika hifadhidata ya kumbukumbu}
translate Z LookInVars {Angalia katika tofauti}

# Moves search:
translate Z MovesSearchHint {SAN husogea kwa mpangilio, k.m. e4 e5 Nf3. "?" inalingana na hoja yoyote.}
translate Z LastMoveIsMate {Hatua ya mwisho ni mwenzio}

# Material search:
translate Z MaterialSearch {Utafutaji wa Nyenzo}
translate Z Material {Nyenzo}
translate Z Patterns {Sampuli}
translate Z Zero {Sifuri}
translate Z Any {Yoyote}
translate Z CurrentBoard {Bodi ya Sasa}
translate Z CommonEndings {Mwisho wa Kawaida}
translate Z CommonPatterns {Miundo ya Kawaida}
translate Z MaterialDiff {Tofauti ya nyenzo}
translate Z squares {mraba}
translate Z SameColor {Rangi sawa}
translate Z OppColor {Rangi ya kinyume}
translate Z Either {Ama}
translate Z MoveNumberRange {Hamisha safu ya nambari}
translate Z MatchForAtLeast {Mechi kwa angalau}
translate Z HalfMoves {nusu-hatua}

# Common endings in material search:
translate Z EndingPawns {Mwisho wa pawn}
translate Z EndingRookVsPawns {Rook dhidi ya Pawn}
translate Z EndingRookPawnVsRook {Rook na Pawn 1 dhidi ya Rook}
translate Z EndingRookPawnsVsRook {Rook na Pawn dhidi ya Rook}
translate Z EndingRooks {Rook dhidi ya mwisho wa Rook}
translate Z EndingRooksPassedA {Miisho ya Rook dhidi ya Rook kwa kupitisha pawn}
translate Z EndingRooksDouble {Mwisho wa Rook mbili}
translate Z EndingBishops {Mwisho wa Askofu dhidi ya Askofu}
translate Z EndingBishopVsKnight {Mwisho wa Askofu dhidi ya Knight}
translate Z EndingKnights {Mwisho wa Knight dhidi ya Knight}
translate Z EndingQueens {Mwisho wa Malkia dhidi ya Malkia}
translate Z EndingQueenPawnVsQueen {Malkia na Pawn 1 dhidi ya Malkia}
translate Z BishopPairVsKnightPair {Maaskofu wawili dhidi ya Two Knights middlegame}

# Common patterns in material search:
translate Z PatternWhiteIQP {IQP nyeupe}
translate Z PatternWhiteIQPBreakE6 {IQP nyeupe: mapumziko ya d4-d5 dhidi ya e6}
translate Z PatternWhiteIQPBreakC6 {IQP nyeupe: mapumziko ya d4-d5 dhidi ya c6}
translate Z PatternBlackIQP {IQP nyeusi}
translate Z PatternWhiteBlackIQP {IQP Nyeupe dhidi ya IQP Nyeusi}
translate Z PatternCoupleC3D4 {C3+d4 Wanandoa Wa Pekee wa Pawn}
translate Z PatternHangingC5D5 {Pauni Nyeusi za Kuning'inia kwenye c5 na d5}
translate Z PatternMaroczy {Maroczy Center (iliyo na Pawns kwenye c4 na e4)}
translate Z PatternRookSacC3 {Sadaka ya Rook kwenye c3}
translate Z PatternKc1Kg8 {O-O-O dhidi ya O-O (Kc1 dhidi ya Kg8)}
translate Z PatternKg1Kc8 {O-O dhidi ya O-O-O (Kg1 dhidi ya Kc8)}
translate Z PatternLightFian {Fianchetto za Light-Square (Bishop-g2 dhidi ya Bishop-b7)}
translate Z PatternDarkFian {Fianchetto za Mraba Mweusi (Bishop-b2 dhidi ya Bishop-g7)}
translate Z PatternFourFian {Fianchetto wanne (Maaskofu kwenye b2,g2,b7,g7)}

# Game saving:
translate Z SaveExtraTagsHint {Lebo za Ziada: (muundo wa mfano: Annotator "Anand, V")}
translate Z Today {Leo}
translate Z ClassifyGame {Kuainisha mchezo}

# Setup position:
translate Z EmptyBoard {Ubao tupu}
translate Z InitialBoard {Bodi ya awali}
translate Z Chess960Position: {Nafasi ya Chess960 (0-959):}
translate Z SideToMove {Upande wa kusonga}
translate Z MoveNumber {Hamisha nambari}
translate Z Castling {Castling}
translate Z EnPassantFile {En Passant faili}
translate Z ClearFen {Futa FEN}
translate Z PasteFen {Bandika FEN}

translate Z SaveAndContinue {Hifadhi na uendelee}
translate Z DiscardChangesAndContinue {Tupa mabadiliko na uendelee}
translate Z GoBack {Rudi nyuma}

# Replace move dialog:
translate Z ReplaceMove {Badilisha hoja}
translate Z AddNewVar {Ongeza tofauti mpya}
translate Z NewMainLine {Mstari Mkuu Mpya}
translate Z ReplaceMoveMessage {Tayari kuna hoja hapa.

Unaweza kuibadilisha, ukitupilia mbali hatua zote baada yake, au kuongeza hoja yako kama toleo jipya.

(Unaweza kuepuka kuona ujumbe huu siku zijazo kwa kuzima chaguo la "Uliza kabla ya kubadilisha miondoko" katika menyu ya Chaguzi:Hamisha.)}

# Make database read-only dialog:
translate Z ReadOnlyDialog {Ukifanya hifadhidata hii isomwe tu, hakuna mabadiliko yataruhusiwa.
Hakuna michezo inayoweza kuhifadhiwa au kubadilishwa, na hakuna alama za kufuta zinazoweza kubadilishwa.
Matokeo yoyote ya kupanga au uainishaji wa ECO yatakuwa ya muda mfupi.

Unaweza kufanya hifadhidata iweze kuandikwa tena kwa urahisi, kwa kuifunga na kuifungua tena.

Je, kweli unataka kufanya hifadhidata hii isomeke tu?}

# Clear game dialog:
translate Z ClearGameDialog {Mchezo huu umebadilishwa.

Je, kweli unataka kuendelea na kutupa mabadiliko yaliyofanywa kwayo?}

# Exit dialog:
translate Z ExitDialog {Je, kweli unataka kuondoka kwenye Scid?}
translate Z ExitUnsaved {Hifadhidata zifuatazo zina mabadiliko ya mchezo ambayo hayajahifadhiwa. Ukiondoka sasa, mabadiliko haya yatapotea.}

# Import window:
translate Z PasteCurrentGame {Bandika mchezo wa sasa}
translate Z ImportHelp1 {Ingiza au ubandike mchezo wa umbizo la PGN katika fremu iliyo hapo juu.}
translate Z ImportHelp2 {Hitilafu zozote za kuleta mchezo zitaonyeshwa hapa.}
translate Z OverwriteExistingMoves {Je, ungependa kufuta hatua zilizopo?}

# ECO Browser:
translate Z ECOAllSections {sehemu zote za ECO}
translate Z ECOSection {Sehemu ya ECO}
translate Z ECOSummary {Muhtasari wa}
translate Z ECOFrequency {Mzunguko wa misimbo ndogo ya}

# Opening Report:
translate Z OprepReportFor {Ripoti kwa}
translate Z OprepTitle {Ripoti ya Ufunguzi}
translate Z OprepReport {Ripoti}
translate Z OprepGenerated {Imetolewa na}
translate Z OprepStatsHist {Takwimu na Historia}
translate Z OprepStats {Takwimu}
translate Z OprepStatAll {Ripoti michezo yote}
translate Z OprepStatBoth {Wote wawili walikadiriwa}
translate Z OprepStatSince {Tangu}
translate Z OprepOldest {Michezo kongwe}
translate Z OprepNewest {Michezo mipya zaidi}
translate Z OprepPopular {Umaarufu wa sasa}
translate Z OprepFreqAll {Mara kwa mara katika miaka yote:}
translate Z OprepFreq1   {Katika mwaka 1 hadi leo:}
translate Z OprepFreq5   {Katika miaka 5 hadi leo:}
translate Z OprepFreq10  {Katika miaka 10 hadi leo:}
translate Z OprepEvery {mara moja kwa kila michezo %u}
translate Z OprepUp {imeongezeka %u%s kutoka miaka yote}
translate Z OprepDown {chini %u%s kutoka miaka yote}
translate Z OprepSame {hakuna mabadiliko kutoka kwa miaka yote}
translate Z OprepMostFrequent {Wachezaji wa mara kwa mara}
translate Z OprepMostFrequentOpponents {Wapinzani wengi wa mara kwa mara}
translate Z OprepRatingsPerf {Ukadiriaji na Utendaji}
translate Z OprepAvgPerf {Ukadiriaji wa wastani na utendaji}
translate Z OprepWRating {Ukadiriaji mweupe}
translate Z OprepBRating {Ukadiriaji mweusi}
translate Z OprepWPerf {Utendaji mweupe}
translate Z OprepBPerf {Utendaji mweusi}
translate Z OprepHighRating {Michezo yenye ukadiriaji wa juu zaidi}
translate Z OprepTrends {Mitindo ya Matokeo}
translate Z OprepResults {Urefu wa matokeo na masafa}
translate Z OprepLength {Urefu wa mchezo}
translate Z OprepFrequency {Mzunguko}
translate Z OprepWWins {Ushindi mweupe:}
translate Z OprepBWins {Weusi wameshinda:}
translate Z OprepDraws {Huchora:}
translate Z OprepWholeDB {database nzima}
translate Z OprepShortest {Ushindi mfupi zaidi}
translate Z OprepMovesThemes {Vitendo na Mandhari}
translate Z OprepMoveOrders {Hamisha maagizo kufikia nafasi ya ripoti}
translate Z OprepMoveOrdersOne \
  {Kulikuwa na agizo moja tu la kuhama kufikia nafasi hii:}
translate Z OprepMoveOrdersAll \
  {Kulikuwa na maagizo %u ya kuhamisha kufikia nafasi hii:}
translate Z OprepMoveOrdersMany \
  {Kulikuwa na maagizo %u ya kuhamisha kufikia nafasi hii. %u za juu ni:}
translate Z OprepMovesFrom {Inasonga kutoka nafasi ya ripoti}
translate Z OprepMostFrequentEcoCodes {Nambari za mara kwa mara za ECO}
translate Z OprepThemes {Mandhari ya Nafasi}
translate Z OprepThemeDescription {Mfululizo wa mandhari katika miondoko %u ya kwanza ya kila mchezo}
translate Z OprepThemeSameCastling {Kasri ya upande mmoja}
translate Z OprepThemeOppCastling {Kasri ya kinyume}
translate Z OprepThemeNoCastling {Wafalme wote wawili bila ngome}
translate Z OprepThemeKPawnStorm {Dhoruba ya pawn ya Kingside}
translate Z OprepThemeQueenswap {Queens kubadilishana}
translate Z OprepThemeWIQP {Nyeupe Pekee Malkia Pawn}
translate Z OprepThemeBIQP {Nyeusi Pekee Malkia Pawn}
translate Z OprepThemeWP567 {White Pawn kwenye cheo cha 5/6/7}
translate Z OprepThemeBP234 {Pawn Nyeusi kwenye safu ya 2/3/4}
translate Z OprepThemeOpenCDE {Fungua faili ya c/d/e}
translate Z OprepTheme1BishopPair {Upande mmoja tu una jozi ya Askofu}
translate Z OprepEndgames {Mwisho wa michezo}
translate Z OprepReportGames {Ripoti michezo}
translate Z OprepAllGames    {Michezo yote}
translate Z OprepEndClass {Nyenzo mwishoni mwa kila mchezo}
translate Z OprepTheoryTable {Jedwali la Nadharia}
translate Z OprepTableComment {Imetolewa kutoka kwa michezo %u iliyokadiriwa zaidi.}
translate Z OprepExtraMoves {Kidokezo cha ziada kinasogea katika jedwali la nadharia}
translate Z OprepMaxGames {Upeo wa michezo katika jedwali la nadharia}
translate Z OprepMergeMoves {Sogeza kikomo kwa michezo iliyounganishwa}
translate Z OprepMergeUnique {Unganisha michezo ya kipekee pekee}
translate Z OprepViewHTML {Tazama HTML}

# Player Report:
translate Z PReportTitle {Ripoti ya Mchezaji}
translate Z PReportColorWhite {na vipande vyeupe}
translate Z PReportColorBlack {na vipande vya Nyeusi}
translate Z PReportMoves {baada ya %s}
translate Z PReportOpenings {Ufunguzi}
translate Z PReportClipbase {Safisha msingi wa klipu na unakili humo michezo inayolingana}

# Piece Tracker window:
translate Z TrackerSelectSingle {Kitufe cha kushoto cha kipanya huchagua kipande hiki.}
translate Z TrackerSelectPair {Kitufe cha kushoto cha panya huchagua kipande hiki; kitufe cha kulia pia huchagua ndugu yake.}
translate Z TrackerSelectPawn {Kitufe cha kushoto cha kipanya huchagua pawn hii; kitufe cha kulia huchagua pawn zote 8.}
translate Z TrackerStat {Takwimu}
translate Z TrackerGames {% michezo iliyo na hoja hadi mraba}
translate Z TrackerTime {% wakati kwa kila mraba}
translate Z TrackerMoves {Inasonga}
translate Z TrackerMovesStart {Weka nambari ya kuhamisha ambapo ufuatiliaji unapaswa kuanza.}
translate Z TrackerMovesStop {Weka nambari ya kuhamisha ambapo ufuatiliaji unapaswa kukomeshwa.}

# Game selection dialogs:
translate Z SelectAllGames {Michezo yote kwenye hifadhidata}
translate Z SelectFilterGames {Michezo katika kichujio pekee}
translate Z SelectTournamentGames {Michezo pekee katika mashindano ya sasa}
translate Z SelectOlderGames {Michezo ya zamani tu}

# Delete Twins window:
translate Z TwinsNote {Ili kuwa mapacha, michezo miwili lazima angalau iwe na wachezaji wawili sawa, na vigezo unavyoweza kuweka hapa chini. Wakati jozi ya mapacha hupatikana, mchezo mfupi zaidi unafutwa. Kidokezo: ni bora kukagua hifadhidata kabla ya kufuta mapacha, kwani inaboresha utambuzi wa pacha.}
translate Z TwinsCriteria {Vigezo: Michezo pacha lazima iwe na...}
translate Z TwinsWhich {Chunguza ni michezo gani}
translate Z TwinsColors {Rangi za mchezaji sawa}
translate Z TwinsEvent {Tukio sawa}
translate Z TwinsSite {Tovuti sawa}
translate Z TwinsRound {Mzunguko sawa}
translate Z TwinsYear {Mwaka huo huo}
translate Z TwinsMonth {Mwezi huo huo}
translate Z TwinsDay {Siku hiyo hiyo}
translate Z TwinsResult {Matokeo sawa}
translate Z TwinsECO {Nambari ya ECO sawa}
translate Z TwinsMoves {Hatua sawa}
translate Z TwinsPlayers {Kulinganisha majina ya wachezaji}
translate Z TwinsPlayersExact {Inalingana kabisa}
translate Z TwinsPlayersPrefix {Barua 4 za kwanza pekee}
translate Z TwinsWhen {Wakati wa kufuta michezo pacha}
translate Z TwinsSkipShort {Puuza michezo yote chini ya hatua 5 ndefu}
translate Z TwinsUndelete {Ondoa michezo yote kwanza}
translate Z TwinsSetFilter {Weka kichujio kwa michezo yote pacha iliyofutwa}
translate Z TwinsComments {Weka michezo na maoni kila wakati}
translate Z TwinsVars {Weka michezo na tofauti kila wakati}
translate Z TwinsDeleteWhich {Futa mchezo}
translate Z TwinsDeleteShorter {Mchezo mfupi zaidi}
translate Z TwinsDeleteOlder {Nambari ndogo ya mchezo}
translate Z TwinsDeleteNewer {Nambari kubwa ya mchezo}
translate Z TwinsDelete {Futa michezo}

# Name editor window:
translate Z NameEditType {Aina ya jina la kuhariri}
translate Z NameEditSelect {Michezo ya kuhariri}
translate Z NameEditReplace {Badilisha}
translate Z NameEditWith {na}
translate Z NameEditMatches {Zinazolingana: Bonyeza Ctrl+1 hadi Ctrl+9 ili kuchagua}
translate Z NameEditWildcard {Wildcard kwa majina: * = herufi zozote (1* = huanza na 1, *Whelan = inaisha na Whelan)}

# Check games window:
translate Z CheckGames {Angalia michezo}
translate Z CheckGamesWhich {Angalia michezo}
translate Z CheckAll {Michezo yote}
translate Z CheckSelectFilterGames {Michezo katika kichujio pekee}

# Classify window:
translate Z Classify {Kuainisha}
translate Z ClassifyWhich {ECO-Ainisho ni michezo gani}
translate Z ClassifyAll {Michezo yote (batilisha misimbo ya zamani ya ECO)}
translate Z ClassifyYear {Michezo yote iliyochezwa mwaka uliopita}
translate Z ClassifyMonth {Michezo yote iliyochezwa katika mwezi uliopita}
translate Z ClassifyNew {Ni michezo pekee isiyo na msimbo wa ECO}
translate Z ClassifyCodes {Nambari za ECO za kutumia}
translate Z ClassifyBasic {Nambari za msingi pekee ("B12", ...)}
translate Z ClassifyExtended {Upanuzi wa Scid ("B12j", ...)}
translate Z ClassifyResult {Uainishaji wa ECO umekamilika: michezo ya matokeo ya $$imesasishwa.}

# Compaction:
translate Z NameFile {Faili ya jina}
translate Z GameFile {Faili ya mchezo}
translate Z Names {Majina}
translate Z Unused {Isiyotumika}
translate Z SizeKb {Ukubwa (kb)}
translate Z CurrentState {Jimbo la Sasa}
translate Z AfterCompaction {Baada ya kuunganishwa}
translate Z CompactNames {Faili ya jina iliyounganishwa}
translate Z CompactGames {Faili ya mchezo Compact}
translate Z NoUnusedNames "Hakuna majina ambayo hayajatumiwa, kwa hivyo faili ya jina tayari imeunganishwa kikamilifu."
translate Z NoUnusedGames "Faili ya mchezo tayari imeunganishwa kikamilifu."
translate Z GameFileCompacted {Faili ya mchezo ya hifadhidata iliunganishwa.}

# Sorting:
translate Z SortCriteria {Vigezo}
translate Z AddCriteria {Ongeza vigezo}
translate Z CommonSorts {Aina za kawaida}
translate Z Sort {Panga}

# Exporting:
translate Z AddToExistingFile {Ongeza michezo kwenye faili iliyopo}
translate Z ExportComments {Hamisha maoni}
translate Z ExportVariations {Hamisha tofauti}
translate Z IndentComments {Weka maoni ndani}
translate Z IndentVariations {Tofauti za ndani}
translate Z ExportColumnStyle {Mtindo wa safu wima (sogea moja kwa kila mstari)}
translate Z ExportSymbolStyle {Mtindo wa ufafanuzi wa ishara:}
translate Z ExportStripMarks {Ondoa alama ya mraba/mshale\misimbo kutoka kwa maoni}
translate Z OptionsExportEol {Mwisho wa mstari:}
translate Z OptionsExportEolNative {Asili}
translate Z OptionsPGNExport {Usafirishaji wa PGN}
translate Z OptionsTagOrderIntro {Agizo la lebo zilizosalia za PGN wakati wa kuandika mchezo. Orodha ya Lebo Saba huandikwa kila mara kwanza, kulingana na kiwango cha PGN.}
translate Z OptionsTagOrderStr {Orodha Saba za Lebo (zisizohamishika): Tukio, Tovuti, Tarehe, Mzunguko, Nyeupe, Nyeusi, Matokeo}
translate Z OptionsTagOrderWhite {Ukadiriaji mweupe}
translate Z OptionsTagOrderBlack {Ukadiriaji mweusi}
translate Z OptionsTagOrderOthers {Lebo zingine}
translate Z OptionsTagOrderSort {Panga vitambulisho vingine kwa alfabeti (vinginevyo mpangilio halisi)}
translate Z Up {Juu}
translate Z Down {Chini}

# Goto game/move dialogs:
translate Z LoadGameNumber {Weka nambari ya mchezo ili kupakia:}
translate Z GotoMoveNumber {Nenda kwa kuhamisha nambari:}

# Copy games dialog:
translate Z CopyAllGames {Nakili michezo yote kwa}
translate Z CopyGames {Nakili michezo}
translate Z CopyConfirm {Je, kweli unataka kunakili
 michezo [::utils::maelfu $nGamesToCopy] iliyochujwa
 katika hifadhidata "$fromName"
 kwa hifadhidata "$targetName"?}
translate Z CopyErr {Haiwezi kunakili michezo}
translate Z CopyErrSource {hifadhidata ya chanzo}
translate Z CopyErrTarget {hifadhidata inayolengwa}
translate Z CopyErrNoGames {haina michezo katika kichujio chake}
translate Z CopyErrReadOnly {ni ya kusoma tu}
translate Z CopyErrNotOpen {haijafunguliwa}

# Colors:
translate Z LightSquares {Viwanja vya mwanga}
translate Z DarkSquares {Viwanja vya giza}
translate Z PickColorFromScreen {Chagua rangi kutoka skrini}
translate Z SaveCurrentColors {Hifadhi rangi za sasa}
translate Z SaveCurrentColorsHint {Ongeza rangi za sasa za ubao kwenye orodha iliyowekwa mapema}
translate Z RemoveSavedColor {Ondoa mpangilio huu wa rangi uliohifadhiwa}
translate Z ColorPresetExists {Rangi hizo tayari zimehifadhiwa kama zilivyowekwa awali %d}
translate Z SelectedSquares {Viwanja vilivyochaguliwa}
translate Z SuggestedSquares {Miraba inayopendekezwa ya kusogezwa}
translate Z WhitePieces {Vipande vyeupe}
translate Z BlackPieces {Vipande vya rangi nyeusi}
translate Z WhiteBorder {Mpaka mweupe}
translate Z BlackBorder {Mpaka mweusi}

# Novelty window:
translate Z FindNovelty {Tafuta Novelty}
translate Z Novelty {Upya}
translate Z NoveltyInterrupt {Utafutaji mpya umekatizwa}
translate Z NoveltyNone {Hakuna jambo jipya lililopatikana kwa mchezo huu}
translate Z NoveltyHelp {Scid itapata hatua ya kwanza ya mchezo wa sasa ambao unafikia nafasi ambayo haipatikani kwenye hifadhidata iliyochaguliwa au katika kitabu cha fursa za ECO.}

# Sounds configuration:
translate Z SoundsFolder {Folda ya Faili za Sauti}
translate Z SoundsFolderHelp {Folda inapaswa kuwa na faili King.wav, a.wav, 1.wav, nk}
translate Z SoundsTheme {Mandhari ya sauti}
translate Z SoundsThemeDefault {Chaguomsingi (Scid)}
translate Z SoundsThemeHelp {Sauti za hoja/tukio hutoka kwa mada iliyochaguliwa. Ili kuongeza mandhari maalum, nakili folda ya sauti zako mwenyewe kwenye saraka ya mada.}
translate Z SoundsAnnounceOptions {Hamisha Chaguo za Tangazo}
translate Z SoundsAnnounceNew {Tangaza hatua mpya zinapofanywa}
translate Z SoundsMoveSoundOnly {Sogeza sauti pekee (zima matangazo)}
translate Z SoundsAnnounceForward {Tangaza hatua unaposonga mbele hatua moja}
translate Z SoundsAnnounceBack {Tangaza unapofuta au kurudi nyuma hatua moja}
translate Z SoundsAnnotationCues {Viashiria vya sauti vya ufafanuzi (!!, !, !?, ?!, ?, ??) na maoni wakati wa kusonga mbele}
translate Z SoundsSoundDisabled {Scid haikuweza kupata kifurushi cha sauti cha Snack wakati wa kuanza;\nSauti imezimwa.}

# Upgrading databases:
translate Z Upgrading {Kuboresha}
translate Z ConfirmOpenNew {Hii ni hifadhidata ya umbizo la zamani (Scid 3) ambayo haiwezi kufunguliwa katika Scid 4, lakini toleo la umbizo jipya (Scid 4) tayari limeundwa.

Je, ungependa kufungua toleo la umbizo jipya la hifadhidata?}
translate Z ConfirmUpgrade {Hii ni hifadhidata ya umbizo la zamani (Scid 3). Toleo la umbizo jipya la hifadhidata lazima liundwe kabla ya kutumika katika Scid 4.

Kuboresha kutaunda toleo jipya la hifadhidata na baada ya hapo kuondoa faili asili.

Hii inaweza kuchukua muda, lakini inahitaji tu kufanywa mara moja. Unaweza kughairi ikiwa itachukua muda mrefu sana.

Je, unataka kuboresha hifadhidata hii sasa?}

# Recent files options:
translate Z RecentFilesMenu {Idadi ya faili za hivi majuzi kwenye menyu ya Faili}
translate Z RecentFilesExtra {Idadi ya faili za hivi majuzi katika menyu ndogo ya ziada}

# My Player Names options:
translate Z MyPlayerNamesDescription {Ingiza orodha ya majina ya wachezaji unayopendelea hapa chini, jina moja kwa kila mstari. Kadi za pori (k.m. "?" kwa herufi yoyote moja, "*" kwa mfuatano wowote wa herufi) zinaruhusiwa.
Kila wakati mchezo ulio na mchezaji katika orodha unapopakiwa, dirisha kuu la chessboard litazungushwa ikiwa ni lazima ili kuonyesha mchezo kutoka kwa mtazamo huo wa wachezaji.}

# Computer Tournament:
translate Z configComp {Sanidi Mashindano}
translate Z Tournament {Mashindano}
translate Z Available {Inapatikana}
translate Z Selected {Imechaguliwa}
translate Z RoundRobin {Mzunguko wa Robin}
translate Z Gauntlet {Gauntlet}
translate Z CompGameNext {Mchezo unaofuata:}
translate Z TimeperGame {Muda kwa Mchezo}
translate Z TimeperMove {Muda kwa Hamisha}
translate Z compStoreTime {Saa ya Kuhifadhi:}
translate Z Clock {Saa}
translate Z compConcurrent {Michezo ya pamoja:}
translate Z compShowBoards {Onyesha Vibao}
translate Z compCarousel {Mfumo wa jukwa}
translate Z compSaveEval {Hifadhi tathmini}
translate Z compCanceledGames {Michezo iliyoghairiwa au kuisha muda:}
translate Z Replay {Cheza tena}
translate Z compStart {Anza}
translate Z compSave {Okoa baada ya kila mchezo}
translate Z compStop {Simamisha baada ya mchezo wa mwisho}
translate Z compRunning {Mashindano yanaendelea}
translate Z Restart {Anzisha upya}
translate Z compFinished {Mashindano yamekamilika}
translate Z compStopped {Mashindano yamesimamishwa}
translate Z compForceDraw {Lazimisha Kuteka}
translate Z compForceResign {Lazimisha Kujiuzulu}
translate Z compAfterMove {Baada ya mwendo:}
translate Z compNumMoves {Idadi ya mawendo:}
translate Z compScoreLess {Alama <:}
translate Z compScoreGreater {Alama >:}
translate Z compRepeatReverse {Rudia kinyume}

#Coach
translate Z showblunderexists {show blunder ipo}
translate Z showblundervalue {onyesha thamani ya makosa}
translate Z showscore {onyesha alama}
translate Z coachgame {mchezo wa kocha}
translate Z white {nyeupe}
translate Z black {nyeusi}
translate Z both {zote mbili}
translate Z configurePlayEngine {Cheza dhidi ya Injini}
translate Z UseChessClock {Tumia saa ya chess}
translate Z Play {Cheza}
translate Z Noblunder {Hakuna kosa}
translate Z blunder {blunder}
translate Z Noinfo {-- Hakuna habari --}
translate Z moveblunderthreshold {hoja ni kosa ikiwa hasara ni kubwa kuliko}
translate Z limitanalysis {punguza muda wa uchambuzi wa injini}
translate Z seconds {sekunde}
translate Z Abort {Toa mimba}
translate Z Resume {Endelea}
translate Z OutOfOpening {Nje ya ufunguzi}
translate Z NotFollowedLine {Hukufuata mstari}
translate Z DoYouWantContinue {Je, ungependa kuendelea?}
translate Z CoachIsWatching {Kocha anatazama}
translate Z Ponder {Kufikiri kwa kudumu}
translate Z LimitELO {Punguza nguvu za ELO}
translate Z DubiousMovePlayedTakeBack {Hoja mbaya imechezwa, ungependa kuchukua tena?}
translate Z WeakMovePlayedTakeBack {Hoja dhaifu imechezwa, ungependa kuchukua tena?}
translate Z BadMovePlayedTakeBack {Hoja mbaya imechezwa, ungependa kuchukua tena?}
translate Z Iresign {najiuzulu}
translate Z ResultSaved {Matokeo yamehifadhiwa}
translate Z yourmoveisnotgood {hoja yako si nzuri}
translate Z EndOfVar {Mwisho wa tofauti}
translate Z Openingtrainer {Mkufunzi wa ufunguzi}
translate Z DisplayCM {Onyesha hoja za mgombea}
translate Z DisplayCMValue {Onyesha mgombea husogeza thamani}
translate Z DisplayOpeningStats {Onyesha takwimu}
translate Z ShowReport {Onyesha ripoti}
translate Z NumberOfGoodMovesPlayed {hatua nzuri zilichezwa}
translate Z NumberOfDubiousMovesPlayed {hatua zenye mashaka zilichezwa}
translate Z NumberOfMovesPlayedNotInRepertoire {hatua zilizochezwa sio kwenye repertoire}
translate Z NumberOfTimesPositionEncountered {mara msimamo uliokutana nao}
translate Z PlayerBestMove  {Ruhusu miondoko bora pekee}
translate Z OpponentBestMove {Mpinzani anacheza hatua bora zaidi}
translate Z OnlyFlaggedLines {Mistari iliyoalamishwa pekee}
translate Z resetStats {Weka upya takwimu}
translate Z Repertoiretrainingconfiguration {Mpangilio wa mafunzo ya repertoire}
translate Z Loadingrepertoire {Inapakia repertoire}
translate Z Movesloaded {Misogeo imepakiwa}
translate Z Repertoirenotfound {Repertoire haipatikani}
translate Z Openfirstrepertoirewithtype {Fungua kwanza hifadhidata ya repertoire iliyo na ikoni/aina iliyowekwa upande wa kulia}
translate Z Movenotinrepertoire {Sogeza sio kwenye repertoire}
translate Z PositionsInRepertoire {Nafasi katika repertoire}
translate Z PositionsNotPlayed {Nafasi hazichezwi}
translate Z PositionsPlayed {Nafasi zilizochezwa}
translate Z Success {Mafanikio}
translate Z DubiousMoves {Hatua za kutisha}
translate Z OutOfRepertoire {OutOfRepertoire}
translate Z ConfigureTactics {Sanidi mbinu}
translate Z ResetScores {Weka upya alama}
translate Z LoadingBase {Inapakia msingi}
translate Z Tactics {Mbinu}
translate Z ShowSolution {Onyesha suluhisho}
translate Z NextExercise {Zoezi linalofuata}
translate Z PrevExercise {Zoezi la awali}
translate Z StopTraining {Acha mafunzo}
translate Z Next {Inayofuata}
translate Z ResettingScore {Inaweka upya alama}
translate Z LoadingGame {Inapakia mchezo}
translate Z MateFound {Mate kupatikana}
translate Z BestSolutionNotFound {Suluhisho bora HAIJApatikana!}
translate Z MateNotFound {Mwenzi hajapatikana}
translate Z ShorterMateExists {Mwenzi mfupi yupo}
translate Z ScorePlayed {Alama imechezwa}
translate Z Expected {inayotarajiwa}
translate Z ChooseTrainingBase {Chagua msingi wa mafunzo}
translate Z Thinking {Kufikiri}
translate Z AnalyzeDone {Uchambuzi umefanywa}
translate Z WinWonGame {Kushinda alishinda mchezo}
translate Z TacticsEngineStartFail {Imeshindwa kuanzisha injini ya mbinu: %s}
translate Z TacticsEngineGone {Injini ya mbinu imesimama: %s}
translate Z TacticsNoAssessment {Injini haikurejesha tathmini kwa nafasi hii}
translate Z Lines {Mistari}
translate Z ConfigureUCIengine {Sanidi injini ya UCI}
translate Z SpecificOpening {Ufunguzi maalum}
translate Z StartNewGame {Anza mchezo mpya}
translate Z Opening {Ufunguzi}
translate Z StartFromCurrentPosition {Anza kutoka kwa nafasi ya sasa}
translate Z ShowDigitalClock {Show digital clock}
translate Z ClockFromGame {Start from the time recorded in the game}
translate Z ClocksContinued {Clocks continued from the game}
translate Z ClocksRestarted {Clocks restarted}
translate Z FixedDepth {Kina kisichobadilika}
translate Z Nodes {Nodi}
translate Z Depth {Kina}
translate Z Time {Wakati}
translate Z SecondsPerMove {Sekunde kwa kila hoja}
translate Z Engine {Injini}
translate Z TimeMode {Hali ya wakati}
translate Z TimeBonus {Muda + bonasi}
translate Z TimeMin {min}
translate Z TimeSec {sekunde}
translate Z AllExercisesDone {Mazoezi yote yamefanyika}
translate Z FindOpeningErrors {Tafuta makosa ya ufunguzi}
translate Z MarkTacticalExercises {Weka alama kwenye mazoezi ya mbinu}
translate Z UseBook {Tumia kitabu}
translate Z MultiPV {Tofauti nyingi}
translate Z Hash {Kumbukumbu ya hash}
translate Z OwnBook {Tumia kitabu cha injini}
translate Z BookFile {Kitabu cha ufunguzi}
translate Z AddScoreToShortAnnotations {Ongeza alama kwa vidokezo}
translate Z AddScoreToAllMoves {Ongeza alama kwa hatua zote}
translate Z Export {Hamisha}
translate Z BookPartiallyLoaded {Kitabu kimejaa kiasi}
# Opening names used in tacgame.tcl
translate Z Reti {Reti}
translate Z English {Kiingereza}
translate Z d4Nf6Miscellaneous {1.d4 Nf6 Nyinginezo}
translate Z Trompowsky {Trompowsky}
translate Z Budapest {Budapest}
translate Z OldIndian {Mzee wa Kihindi}
translate Z BenkoGambit {Benko Gambit}
translate Z ModernBenoni {Benoni ya kisasa}
translate Z DutchDefence {Ulinzi wa Uholanzi}
translate Z Scandinavian {Scandinavia}
translate Z AlekhineDefence {Ulinzi wa Alekhine}
translate Z Pirc {Pirc}
translate Z CaroKann {Caro-Kann}
translate Z CaroKannAdvance {Caro-Kann Advance}
translate Z Sicilian {Sicilian}
translate Z SicilianAlapin {Sicilian Alapin}
translate Z SicilianClosed {Sicilian Imefungwa}
translate Z SicilianRauzer {Sicilian Rauzer}
translate Z SicilianDragon {Joka la Sicilian}
translate Z SicilianScheveningen {Sicilian Scheveningen}
translate Z SicilianNajdorf {Sicilian Najdorf}
translate Z OpenGame {Fungua Mchezo}
translate Z Vienna {Vienna}
translate Z KingsGambit {Gambit ya Mfalme}
translate Z RussianGame {Mchezo wa Kirusi}
translate Z ItalianTwoKnights {Kiitaliano / Knights mbili}
translate Z Spanish {Kihispania}
translate Z SpanishExchange {Kihispania Exchange}
translate Z SpanishOpen {Spanish Open}
translate Z SpanishClosed {Kihispania Imefungwa}
translate Z FrenchDefence {Ulinzi wa Ufaransa}
translate Z FrenchAdvance {Kifaransa Advance}
translate Z FrenchTarrasch {Tarrasch ya Ufaransa}
translate Z FrenchWinawer {Winawer wa Ufaransa}
translate Z FrenchExchange {Kubadilishana kwa Kifaransa}
translate Z QueensPawn {Pauni ya Malkia}
translate Z Slav {Kislavoni}
translate Z QGA {QGA}
translate Z QGD {QGD}
translate Z QGDExchange {Kubadilishana kwa QGD}
translate Z SemiSlav {Semi-Slav}
translate Z QGDwithBg5 {QGD na Bg5}
translate Z QGDOrthodox {Orthodox ya QGD}
translate Z Grunfeld {Grünfeld}
translate Z GrunfeldExchange {Grünfeld Exchange}
translate Z GrunfeldRussian {Grünfeld Kirusi}
translate Z Catalan {Kikatalani}
translate Z CatalanOpen {Kikatalani Open}
translate Z CatalanClosed {Kikatalani Imefungwa}
translate Z QueensIndian {Mhindi wa Malkia}
translate Z NimzoIndian {Nimzo-Mhindi}
translate Z NimzoIndianClassical {Nimzo-Indian Classical}
translate Z NimzoIndianRubinstein {Nimzo-Kihindi Rubinstein}
translate Z KingsIndian {Mfalme wa India}
translate Z KingsIndianSamisch {King's Indian Sämisch}
translate Z KingsIndianMainLine {King's Indian Main Line}

# FICS
translate Z ConfigureFics {Sanidi FICS}
translate Z FICSGuest {Ingia kama Mgeni}
translate Z FICSServerPort {Mlango wa seva}
translate Z FICSServerAddress {Anwani ya IP}
translate Z FICSRefresh {Onyesha upya}
translate Z FICSTimesealPort {Bandari ya wakati}
translate Z FICSSilence {Kichujio cha Console}
translate Z FICSOffers {Matoleo}
translate Z FICSConsole {Console}
translate Z FICSGames {Michezo}
translate Z FICSUnobserve {Acha kutazama mchezo}
translate Z FICSProfile {Onyesha historia na wasifu wako}
translate Z FICSRelayedGames {Michezo inayopitishwa}
translate Z FICSFindOpponent {Tafuta mpinzani}
translate Z FICSTakeback {Rudisha}
translate Z FICSTakeback2 {Kurudisha nyuma 2}
translate Z FICSInitTime {Muda wa awali (dakika)}
translate Z FICSIncrement {Ongezeko (sekunde)}
translate Z FICSRatedGame {Mchezo Uliokadiriwa}
translate Z FICSAutoColour {moja kwa moja}
translate Z FICSManualConfirm {thibitisha mwenyewe}
translate Z FICSFilterFormula {Chuja kwa fomula}
translate Z FICSIssueSeek {Suala kutafuta}
translate Z FICSChallenge {Changamoto}
translate Z FICSAccept {Je, unakubali?}
translate Z FICSDecline {kupungua}
translate Z FICSColour {Rangi}
translate Z FICSSend {tuma}
translate Z FICSConnect {Unganisha}
translate Z FICSdefaultuservars {Tumia vigezo chaguo-msingi}
translate Z FICSObserveconfirm {Je! unataka kutazama mchezo}
translate Z FICSpremove {Wezesha kutoa mapema}
translate Z FICSObserve {Angalia}
translate Z FICSRatedGames {Michezo Iliyokadiriwa}
translate Z FICSUnratedGames {Michezo Isiyokadiriwa}
translate Z FICSRated {Imekadiriwa}
translate Z FICSUnrated {Haijakadiriwa}
translate Z FICSRegisteredPlayer {Mchezaji aliyesajiliwa pekee}
translate Z FICSFreePlayer {Mchezaji wa bure pekee}
translate Z FICSNetError {Hitilafu ya mtandao\Imeshindwa kuunganisha}
translate Z OptionsFICS {FICS}
translate Z FICSTerminalColor {Rangi ya terminal}
translate Z FICSTextColor {Rangi ya maandishi}

# Game review

# Correspondence Chess Dialogs:
translate Z CCDlgCGeneraloptions {Chaguzi za Jumla}
translate Z CCDlgLoginName  {Jina la Kuingia:}
translate Z CCDlgPassword   {Nenosiri:}
translate Z CCDlgShowPassword {Onyesha nenosiri}

# Rotate the board (board context menu)
translate Z IERotate  {Zungusha}

translate Z Board {Bodi}
translate Z showGameInfo {Onyesha habari za mchezo}
translate Z autoResizeBoard {Badilisha ukubwa wa bodi kiotomatiki}
translate Z DockTop {Sogeza juu}
translate Z DockBottom {Sogeza hadi chini}
translate Z DockLeft {Sogeza kushoto}
translate Z DockRight {Sogeza kulia}
translate Z Undock {Tendua}
translate Z Dock {Gati}

# Switcher window
translate Z AboutDatabase {Kuhusu Hifadhidata Hii}
translate Z ChangeIcon {Chagua ikoni ya hifadhidata...}
translate Z NewGameListWindow {Dirisha Jipya la Orodha ya Michezo}
translate Z LoadatStartup {Pakia wakati wa kuanza}

# Gamelist window
translate Z ShowHideDB {Onyesha/Ficha hifadhidata}
translate Z ChangeFilter {Badilisha kichujio}
translate Z ChangeLayout {Pakia/Hifadhi/Badilisha vigezo vya kupanga na mpangilio wa safu wima}
translate Z ShowHideStatistic {Onyesha/Ficha takwimu}
translate Z BoardFilter {Onyesha michezo inayolingana na nafasi ya sasa ya ubao pekee}
translate Z CopyGameTo {Nakili Mchezo kwa}
translate Z FindBar {Tafuta Baa}
translate Z FindCurrentGame {Tafuta mchezo wa sasa}
translate Z DeleteGame {Futa mchezo}
translate Z UndeleteGame {Ondoa mchezo}
translate Z ResetSort {Weka upya kupanga}
translate Z LayoutExists {Muundo '%s' tayari upo.}
translate Z ConfirmDeleteLayout {Je, una uhakika unataka kufuta mpangilio wa '%s'?}
translate Z NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate Z ConfirmStripGames {Ungependa kufuta vidokezo kutoka michezo %d iliyochaguliwa?}

translate Z ConvertNullMove {Badilisha miondoko batili kuwa maoni}
translate Z ExportNagComments {Andika alama Lichess hupuuza (sogeza bora, sogeza mbaya zaidi...) kama maoni}
translate Z SetupBoard {Bodi ya Kuweka}
translate Z Rotate {Zungusha}
translate Z SwitchColors {Badilisha rangi}
translate Z FlipBoard {Ubao Mgeuzo}
translate Z Board3D {Bodi ya 3D}
translate Z Board3DReset {Weka upya}
translate Z Board3DResetTip {Weka upya kamera iwe mwonekano chaguomsingi}
translate Z Board3DZoomIn {Kuza}
translate Z Board3DZoomOut {Zoom Out}
translate Z Board3DDragToRotate {Buruta ili kuzungusha}
translate Z Board3DScrollToZoom {Sogeza ili kukuza}
translate Z ImportPGN {Ingiza mchezo wa PGN}
translate Z ImportingFiles {Inaleta faili za PGN ndani}
translate Z ImportingFrom {Inaleta kutoka}
translate Z ImportingIn {Ingiza michezo ndani}
translate Z ChessBaseDatabases {Hifadhidata za ChessBase}
translate Z ExportToChessBase {Hamisha kwa ChessBase}
translate Z ChessBaseExportNote {Huunda hifadhidata ya ChessBase katika umbizo la 2CBH, ambalo hufunguliwa katika ChessBase 17 (2022) na baadaye.}
translate Z ExportingTo {Inasafirisha kwa}
translate Z Exported {Imesafirishwa}
translate Z ExportLeftOut {Ikiachwa, ChessBase haiwezi kuzihifadhi: %d vitambulisho, %d NAG za ziada, %d mraba au mishale si ya kijani, njano au nyekundu.}
translate Z ImportExportFolderTitle {Ingiza au Hamisha Hifadhidata}
translate Z SourceFolder {Folda ya chanzo:}
translate Z DestinationFolder {Folda lengwa:}
translate Z KeepFolderStructure {Weka muundo wa folda}
translate Z KeepFolderStructureHelp {Kila folda ndogo ya chanzo hupata folda ndogo sawa katika lengwa.}
translate Z AllInOneFolder {Yote kwenye folda moja}
translate Z AllInOneFolderHelp {Kila hifadhidata huenda moja kwa moja kwenye kabrasha lengwa; majina yanayorudiwa pata _2, _3...}
translate Z ConvertFolderNote {Kila faili ya .pgn, .2cbh na .cbh, folda ndogo zinajumuishwa, huwa hifadhidata mpya ya Scid (.si5). Hifadhidata zilizo tayari kwenye lengwa zimeachwa bila kuguswa.}
translate Z FolderImport {Ingiza: Faili za PGN na ChessBase huwa hifadhidata za Scid}
translate Z FolderExport {Hamisha: Hifadhidata za Scid zinakuwa hifadhidata za ChessBase (2CBH)}
translate Z ExportFolderNote {Kila hifadhidata ya Scid (.si5), folda ndogo zilizojumuishwa, huwa hifadhidata mpya ya ChessBase (.2cbh). Hifadhidata zilizo tayari kwenye lengwa zimeachwa bila kuguswa.}
translate Z Convert {Geuza}
translate Z ChooseBothFolders {Chagua folda ya chanzo iliyopo na folda ya lengwa iliyopo.}
translate Z AlreadyExistsSkipped {ruka, tayari ipo}
translate Z CannotRemoveFile {Haikuweza kuondoa sehemu ya faili ya hifadhidata:}
translate Z ConvertFolderDone {Hifadhidata zilizoundwa: %d, zimerukwa: %d, hazijafaulu: %d.}
translate Z PgnAndChessBase {Faili za PGN na ChessBase}
translate Z ImportErrorsWarnings {Makosa/maonyo:}
translate Z NoImportErrorsWarnings {bila makosa au maonyo.}
translate Z UseLastTag {Tumia lebo za\ngame za mwisho}
translate Z Random {Nasibu}
translate Z BackToMainline {Rudi kwa njia kuu}
translate Z LeaveVariant {Acha lahaja}
translate Z Autoplay {Cheza kiotomatiki}
translate Z ShowHideCoords {Onyesha/Ficha Uratibu.}
translate Z ShowHideEvalBar {Onyesha/Ficha Upau wa Tathmini}
translate Z ShowHideMaterial {Onyesha/Ficha Nyenzo}
translate Z SelectMarker {Chagua Alama}
translate Z FullScreen {Skrini Kamili}
translate Z FilterStatistic {Chuja Takwimu}
translate Z MakeCorrections {Fanya Marekebisho}
translate Z Surnames {Majina ya ukoo}
translate Z Ambiguous {Utata}

#Preferences Dialog
translate Z OptionsToolbar "Upau wa vidhibiti"
translate Z OptionsBoard "Ubao wa Chess"
translate Z OptionsAnalysis {Uchambuzi}
translate Z OptionsSearch {Tafuta}
translate Z OptionsSearchKeepAbove {Weka madirisha ya utafutaji juu ya dirisha kuu}
translate Z OptionsSearchCloseAfter {Funga dirisha la utafutaji baada ya utafutaji}
translate Z OptionsMisc {Nyingine.}
translate Z OptionsQuickFindOwnRow {Weka upau wa Tafuta Haraka kwenye safu mlalo yake yenyewe}
translate Z OptionsQuickFindOwnRowDesc {Onyesha upau wa utafutaji wa Upataji Haraka kwenye safu mlalo tofauti chini ya upau wa menyu badala ya kando ya Usaidizi katika upau wa juu.}
translate Z OptionsEvalBarRange {Safu ya Upau wa Tathmini}
translate Z OptionsBoardSize "Ukubwa wa bodi"
translate Z OptionsBoardPieces "Mtindo wa kipande"
translate Z OptionsInternationalization "Kimataifa"
translate Z OptionsTablebaseDir "Chagua hadi folda 4 za msingi za jedwali:"

# Evaluation bar
translate Z BestMoveArrow "Mshale bora wa kusonga"
translate Z NewLocalEngine "+ Injini mpya ..."

# Batch Annotate
translate Z BatchAnnotate {Dokezo la Kundi}
translate Z BatchEngineSelection {Uchaguzi wa injini}
translate Z BatchChessEngine {Injini ya Chess:}
translate Z BatchNumberOfInstances {Idadi ya Matukio:}
translate Z BatchTimePerMove {Muda kwa kila hoja (sekunde):}
translate Z BatchAnnotateBlunders {Dondosha makosa pekee}
translate Z BatchBlunderThreshold {Kizingiti cha Blunder:}
translate Z BatchVariationLength {Urefu wa mabadiliko (hamisha):}
translate Z BatchOpeningBook {Kitabu cha Ufunguzi}
translate Z BatchUseBook {Tumia Kitabu}
translate Z BatchAnnotateVariations {Fafanua tofauti}
translate Z BatchShortAnnotations {Maelezo mafupi}
translate Z BatchAddScoreToShort {Ongeza alama kwa ufafanuzi mfupi}
translate Z BatchClearOld {Futa maoni na tofauti za zamani}
translate Z BatchInitializingEngines {Inaanzisha injini...}
translate Z BatchAnalyzingGames {Inachanganua Michezo...}
translate Z BatchProgress {Kundi Dokeza Maendeleo}
translate Z BatchComplete {Ufafanuzi wa Kundi Umekamilika!}
translate Z BatchCancelled {Ufafanuzi wa Kundi Umeghairiwa}
translate Z BatchStart {Anza}
translate Z BatchCancel {Ghairi}
translate Z BatchCompleted {imekamilika}
translate Z BatchGames {michezo}
translate Z BatchProcessed {imechakatwa}
translate Z BatchUnscoredPlies {nusu-hatua bila uamuzi: %s}
translate Z TablebaseWindow {Dirisha la Meza}
translate Z TBWinMoves {--- Hatua za Ushindi ---}
translate Z TBDrawMoves {--- Hatua za Kuchora ---}
translate Z TBLossMoves {--- Kupoteza harakati ----}
translate Z TBUnknownMoves {--- Mienendo Isiyojulikana ---}
translate Z TBNoMoves {Hakuna hatua za kisheria zilizopatikana.}
translate Z TBTooMany {Vipande vingi sana. Tablebase ya Lichess inasaidia hadi vipande 7.}
translate Z TBQuerying {Querying Lichess API...}
translate Z TBError {Hitilafu imetokea wakati wa kuzindua curl ili kuuliza Lichess.}
translate Z TBQueryError {Jibu batili kutoka kwa tablebase API.}
translate Z TBNotFound {Nafasi haipatikani kwenye msingi wa meza au hitilafu ya API.}
translate Z TBCategory {Kitengo cha Nafasi:}
translate Z TBTrainingHidden {(Njia ya mafunzo; matokeo yamefichwa)}
translate Z TBRefresh {Onyesha upya}
translate Z TBLookupTitle {Utafutaji wa Meza}
translate Z TBResultTitle {Matokeo ya Lichess Endgame Tablebase}
translate Z TBPosition {Nafasi:}
translate Z TBBestMove {Usogezaji Bora: %s}
translate Z TBLookupFailed {Imeshindwa kuuliza msingi wa meza: %s}
translate Z TBEmptyResponse {Msingi wa meza ulileta jibu tupu.\n\nHii kwa kawaida inamaanisha kuwa ombi lilizuiwa (proksi, ngome au kingavirusi) au muunganisho wa mtandao umeshindwa. Tafadhali jaribu tena.}
translate Z TBUnexpectedResponse {Jibu lisilotarajiwa kutoka kwa msingi wa jedwali:}
translate Z TBNoCategory {Haikuweza kusoma majibu ya msingi wa meza (hakuna uga wa kategoria):}
translate Z TBWin {Nafasi hii ni **imeshinda** kwa %s.}
translate Z TBWinDTZ {Nafasi inaweza kushinda katika %s hatua ya nusu hadi ukamataji unaofuata au uhamishaji wa pawn.}
translate Z TBWinMate {Mwenza wa kulazimishwa katika %s hatua za nusu.}
translate Z TBLoss {Nafasi hii ni **kupoteza** kwa %s (kushinda kwa %s).}
translate Z TBLossDTZ {%s anaweza kushinda ndani %s nusu inasogea hadi ukamataji unaofuata au uhamishaji wa pawn.}
translate Z TBLossMate {%s ana mwenza wa kulazimishwa %s nusu inasonga.}
translate Z TBDraw {Nafasi hii ni **droo** yenye uchezaji mzuri.}
translate Z TBCursedWin {Nafasi hii ni **ushindi uliolaaniwa** kwa %s.}
translate Z TBCursedWinWhy {Huku ikishinda kiufundi, sheria ya hatua 50 itafikiwa kabla ya ubadilishaji isipokuwa mpinzani atafanya makosa.}
translate Z TBBlessedLoss {Nafasi hii ni **baraka hasara** kwa %s.}
translate Z TBBlessedLossWhy {Ingawa inashindwa kiufundi, %s inaweza kulazimisha sare kwa kanuni ya hatua 50 kwa ulinzi kamili.}
translate Z TBMaybeWin {Nafasi hii ni **inayoweza kushinda** kwa %s (uchanganuzi wa watu 8 ambao haujakamilika).}
translate Z TBMaybeWinWhy {Uchanganuzi wa msingi wa jedwali haujakamilika kwa nafasi hii ya watu 8, lakini data inayopatikana inapendekeza nafasi ya kushinda.}
translate Z TBMaybeLoss {Nafasi hii ni **uwezekano wa hasara** kwa %s (uchanganuzi wa sehemu ya watu 8).}
translate Z TBMaybeLossWhy {Uchanganuzi wa msingi wa jedwali haujakamilika kwa nafasi hii ya watu 8, lakini data inayopatikana inapendekeza nafasi ya kupoteza.}
translate Z TBDistanceToConversion {Umbali hadi ubadilishaji: %s husogezwa nusu.}
translate Z TBOutsideCoverage {Nafasi hii iko nje ya kifuniko cha msingi wa meza.}
translate Z TBSyzygyWin {Nafasi hii ni **imeshinda** kwa %s, lakini sheria ya hoja 50 inaweza kuruhusu sare.}
translate Z TBSyzygyWinWhy {Umbali wa msingi wa meza hadi ukamataji unaofuata au uhamishaji wa pawn umezungushwa, kwa hivyo haiwezi kujua kama ushindi utafika kwa wakati.}
translate Z TBSyzygyLoss {Nafasi hii ni **kupoteza** kwa %s, lakini sheria ya hoja 50 inaweza kuruhusu sare.}
translate Z TBSyzygyLossWhy {Umbali wa msingi wa jedwali hadi utekaji nyara unaofuata au kusogezwa kwa pawn umezungushwa, kwa hivyo haiwezi kujua kama %s itashinda kwa wakati.}

# ICCF (International Correspondence Chess Federation)
menuText Z ToolsTrainICCF "Cheza kwenye ICCF" 0 {Cheza kwenye ICCF}
translate Z ICCFTitle {Cheza kwenye ICCF}
translate Z ICCFLogin {Jina la mtumiaji}
translate Z ICCFPassword {Nenosiri}
translate Z ICCFConnect {Unganisha}
translate Z ICCFClose {Funga}
translate Z ICCFUpdateGames {Sasisha Michezo}
translate Z ICCFSendMoves {Tuma Miondoko}
translate Z ICCFEvaluate {Tathmini}
translate Z ICCFEvaluating {Inatathmini mchezo %s kati ya %s...}
translate Z ICCFEvaluated {Imetathminiwa: %s hatua zimeongezwa, %s zimerukwa, %s hazijafaulu}
translate Z ICCFEvaluateNoEngine {Hakuna injini inayopatikana. Agiza injini kwa njia ya mkato ya F2 katika Mipangilio ya Kusanidi kwanza.}
translate Z ICCFYourMessage {Ujumbe Wako}
translate Z ICCFGameID {Mchezo}
translate Z ICCFOpponent {Mpinzani}
translate Z ICCFEvent {Tukio}
translate Z ICCFLastMove {Hoja ya Mwisho}
translate Z ICCFSent {Imetumwa}
translate Z ICCFYourMove {Hoja Yako}
translate Z ICCFOfferDraw {Toa Droo}
translate Z ICCFResign {Kujiuzulu}
translate Z ICCFWaiting {Kusubiri}
translate Z ICCFYourTurn {Zamu Yako}
translate Z ICCFCredentialsNeeded {Tafadhali weka jina lako la mtumiaji na nenosiri la ICCF.}
translate Z ICCFUpdating {Inaleta michezo kutoka kwa seva ya ICCF...}
translate Z ICCFGamesUpdated {Michezo: %s imeongezwa, %s hatua zimesasishwa, %s zimesasishwa}
translate Z ICCFSendingMoves {Inatuma uhamisho kwa seva ya ICCF...}
translate Z ICCFMovesSent {Uhamishaji umetumwa: %s imefaulu, %s imeshindwa}
translate Z ICCFNoGamesFound {Hakuna michezo iliyopatikana.}
translate Z ICCFFilterError {Hitilafu ya kichujio.}
translate Z ICCFConnectionFailed {Imeshindwa kuunganisha kwenye seva ya ICCF. Angalia mtandao wako.}
translate Z ICCFAuthFailed {Uthibitishaji umeshindwa. Angalia jina lako la mtumiaji na nenosiri.}
translate Z ICCFNeedUpdate {Tafadhali bonyeza "Sasisha Michezo" kwanza ili kuleta data ya sasa ya mchezo kutoka kwa seva.}
translate Z ICCFNoDatabase {Hakuna hifadhidata iliyofunguliwa kwa sasa. Tafadhali fungua hifadhidata kwanza.}
translate Z ICCFMyTime {Saa Yangu}
translate Z ICCFOppTime {Saa ya Opp}
translate Z ICCFDrawOffered {Droo Imetolewa}
# LSS (Lechenicher SchachServer)
menuText Z ToolsTrainLSS "Cheza kwenye LSS" 0 {Cheza kwenye Lechenicher SchachServer}
translate Z LSSTitle {Cheza kwenye LSS - Lechenicher SchachServer}
translate Z LSSConfigure {Sanidi LSS}
translate Z LSSServer {Seva ya LSS}
translate Z LSSLogin {Jina la mtumiaji}
translate Z LSSPassword {Nenosiri}
translate Z LSSConnect {Unganisha}
translate Z LSSClose {Funga}
translate Z LSSUpdateGames {Sasisha Michezo}
translate Z LSSSendMoves {Tuma Miondoko}
translate Z LSSEvaluate {Tathmini}
translate Z LSSEvaluating {Inatathmini mchezo %s kati ya %s...}
translate Z LSSEvaluated {Imetathminiwa: %s hatua zimeongezwa, %s zimerukwa, %s hazijafaulu}
translate Z LSSEvaluateNoEngine {Hakuna injini inayopatikana. Agiza injini kwa njia ya mkato ya F2 katika Mipangilio ya Kusanidi kwanza.}
translate Z LSSGamesList {Orodha ya Michezo}
translate Z LSSOpponentMessage {Ujumbe wa Mpinzani}
translate Z LSSYourMessage {Ujumbe Wako}
translate Z LSSGameID {Mchezo}
translate Z LSSOpponent {Mpinzani}
translate Z LSSTime {Muda}
translate Z LSSWhiteElo {WElo}
translate Z LSSBlackElo {BElo}
translate Z LSSEvent {Tukio}
translate Z LSSLastMove {Hoja ya Mwisho}
translate Z LSSSent {Imetumwa}
translate Z LSSYourMove {Hoja Yako}
translate Z LSSOfferDraw {Toa Droo}
translate Z LSSResign {Kujiuzulu}
translate Z LSSWaiting {Kusubiri}
translate Z LSSYourTurn {Zamu Yako}
translate Z LSSCredentialsNeeded {Tafadhali ingiza jina lako la mtumiaji na nenosiri la LSS.}
translate Z LSSUpdating {Inaleta michezo kutoka kwa seva ya LSS...}
translate Z LSSGamesUpdated {Michezo: %s imeongezwa, %s hatua zimesasishwa, %s zimesasishwa}
translate Z LSSSendingMoves {Inatuma hoja kwa seva ya LSS...}
translate Z LSSMovesSent {Uhamishaji umetumwa: %s imefaulu, %s imeshindwa}
translate Z LSSNoGamesFound {Hakuna michezo iliyopatikana.}
translate Z LSSFilterError {Hitilafu ya kichujio.}
translate Z LSSConnectionFailed {Imeshindwa kuunganisha kwenye seva ya LSS. Angalia mtandao wako.}
translate Z LSSAuthFailed {Uthibitishaji umeshindwa. Angalia jina lako la mtumiaji na nenosiri.}
translate Z LSSNeedUpdate {Tafadhali bonyeza "Sasisha Michezo" kwanza ili kuleta data ya sasa ya mchezo kutoka kwa seva.}
translate Z LSSNoDatabase {Hakuna hifadhidata iliyofunguliwa kwa sasa. Tafadhali fungua hifadhidata kwanza.}
translate Z LSSGameNumber {LSS}
translate Z LSSMyTime {Wakati Wangu}
translate Z LSSOppTime {Muda wa Opp}
translate Z LSSDrawOffered {Droo Imetolewa}

# RTF Export and Import
translate Z RtfExportTitle {Hamisha kwa Faili ya RTF}
translate Z RtfExportError {Hitilafu katika kuhamisha kwa RTF}
translate Z RtfImportTitle {Ingiza Faili ya RTF}
translate Z RtfImportError {Hitilafu katika kuleta faili ya RTF}
translate Z RtfNotScidFile {Faili hii haikuhamishwa na scidCommunity yenye umbizo la maoni, au imeharibika.}
translate Z RtfImportSuccess {Mchezo umeingizwa kwenye hifadhidata ya ubao wa kunakili.}
translate Z RtfImportSuccessMulti {Michezo %d imeingizwa kwenye hifadhidata ya ubao wa kunakili.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate Z ReviewProgressTitle {Kagua maendeleo}
translate Z ReviewProgressIdle {Hakuna ukaguzi unaoendeshwa}
translate Z ReviewProgressGameOf {mchezo %s kati ya %s}
translate Z ReviewProgressEngineWindow {Dirisha la injini %s}
translate Z ReviewProgressRapid {Maelezo ya haraka}
translate Z FinishGameGameChanged {mchezo ulibadilika wakati Finish Game ikiendelea; hakuna kilichoandikwa}
translate Z FinishGameAtEnd {Kumaliza Mchezo huanza kutoka mwisho wa mstari kuu; kwenda mwisho wa mchezo kwanza}
# CQL search:
translate Z CQLQuery {Hoja ya CQL}
translate Z CQLQueryHint {Hoja ya CQL, k.m. cql() mate au cql(:gamenumber 1 10) K. Ctrl+Enter hutafuta.}
translate Z CQLQueryEmpty {Weka hoja ya CQL kabla ya kutafuta.}
translate Z CQLSearchFailed {Utafutaji wa CQL umeshindikana:}
translate Z CQLUnreadableGames {michezo %d haikuweza kusomwa}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate Z NagLimitReached {This move already carries the maximum number of annotation symbols}

translate Z StackTitle {Badilisha safu}
translate Z StackEdit {Badilisha safu}
translate Z StackChain {Mnyororo}
translate Z StackWholeChain {Inatumika kwa mlolongo mzima}
translate Z StackEvaluates {Hutathmini kama}
translate Z StackStep {Hatua}
translate Z StackOperator {Opereta}
translate Z StackGroup {Kikundi}
translate Z StackUngroup {Tenganisha kikundi}
translate Z StackGroupNeeds {Kikundi hufunga hatua ambazo zinasimama katika orodha sawa; hizi ziko ndani ya mabano tofauti. Watenge kwanza.}
translate Z StackMatchInverted {Ulinganisho umegeuzwa}
translate Z StackNegate {Kanusha mrundikano}
translate Z StackApply {Omba na endesha tena}
translate Z StackInvert {Geuza}
translate Z StackInvertHint {inayosaidia matokeo hapo juu}
translate Z StackRemoved {%s michezo kuondolewa}
translate Z StackRemovedOne {1 mchezo}
translate Z StackRemove {Ondoa}
translate Z StackNone {Hakuna kinachotumika kwa mlolongo mzima.}
translate Z StackNothing {Hakuna cha kukimbia tena.}
translate Z StackFreeTip {Hakuna cha kutekeleza tena: hatua kabla ya kidokezo tayari zipo, katika hifadhidata za %s.}
translate Z StackRerun {Huendesha tena %s ya hatua %s katika hifadhidata %s.}
translate Z StackReplaying {Kuweka tena rafu}
translate Z StackReplayingBase {Kuweka rafu tena kwa %s}
translate Z StackReapplying {Hatua ya kuomba tena %s ya %s: %s}
translate Z StackEarlier {... %s mapema}
translate Z StackInvertLine {Geuza matokeo hayo yote}
translate Z StackRemoveLine {kisha uondoe michezo %s}
translate Z StackRemoveLineOne {kisha uondoe mchezo 1}
translate Z StackHeader {Utafutaji wa kichwa}
translate Z StackPosition {Nafasi}
translate Z StackCQL {CQL}
translate Z StackTags {Lebo}
translate Z MergedRemoveFromFilter {Ondoa kwenye kichujio}

# Download Manager
translate Z DmTabEngines {Injini}
translate Z DmTabDatabases {Hifadhidata}
translate Z DmTabStudies {Masomo}
translate Z DmTabLocal {Ndani}
translate Z DmTabCloud {Wingu}
translate Z DmTabOtherLucas {Nyingine (Lucas Chess)}
translate Z DmTabEndgames {Mwisho wa michezo}
translate Z DmTabOpenings {Ufunguzi}
translate Z DmTabMiddlegames {Michezo ya kati}
translate Z DmTabGameCollections {Mkusanyiko wa Mchezo}
translate Z DmTabTournaments {Michezo ya Mashindano}
translate Z DmDetails {Maelezo}
translate Z DmOpenWebsite {Fungua Tovuti}
translate Z DmFilter {Chuja}
translate Z DmShowAvailOnly {Onyesha inapatikana tu}
translate Z DmLoadLocalEngine {Pakia Injini ya Ndani...}
translate Z DmOpenLocalDb {Fungua Faili ya Karibu...}
translate Z DmOpenLocalPgn {Fungua PGN ya Karibu...}
translate Z DmCloudHint {Ongeza huduma ya kutathmini wingu kwenye Orodha yako ya Injini ili kuchanganua nafasi moja kwa moja ndani ya Dirisha la Injini (F2 / F3).}
translate Z DmCloudEngine {Injini ya Wingu}
translate Z DmColName {Jina}
translate Z DmColVersion {Toleo}
translate Z DmColReleaseDate {Tarehe ya Kutolewa}
translate Z DmColOwner {Mmiliki}
translate Z DmColSize {Ukubwa}
translate Z DmColSource {Chanzo}
translate Z DmColStatus {Hali}
translate Z DmColLucasElo {Mipangilio ya Lucas ELO}
translate Z DmColProvider {URL ya mtoa huduma}
translate Z DmColType {Aina}
translate Z DmColGames {Michezo}
translate Z DmColPlayers {Wachezaji}
translate Z DmColMethod {Mbinu}
translate Z DmColTitle {Kichwa}
translate Z DmColAuthor {Mwandishi}
translate Z DmStatusInstalled {Imesakinishwa}
translate Z DmStatusAdded {Imeongezwa}
translate Z DmStatusAvailable {Inapatikana}
translate Z DmStatusUnavailable {Haipatikani}
translate Z DmInstall {Sakinisha}
translate Z DmReinstall {Sakinisha upya}
translate Z DmRemove {Ondoa}
translate Z DmAdd {Ongeza}
translate Z DmReady {Tayari.}
translate Z DmCancelling {Inasimamisha...}
translate Z DmSelectItemHint {Chagua kipengee hapo juu ili kuona maelezo na kusakinisha.}
translate Z DmBrowseLichess {Vinjari Lichess...}
translate Z DmBrowseListudy {Vinjari Listudy...}
translate Z DmDirectImport {Ingiza kwa URL / Kitambulisho au Lichess Jina la mtumiaji}
translate Z DmStudyUrlLabel {URL ya kusoma / kitambulisho:}
translate Z DmImportUrl {Ingiza}
translate Z DmLichessUserLabel {Mtumiaji wa Lichess:}
translate Z DmFetchUser {Leta}
translate Z DmCloudAdded {Imeongeza injini ya wingu "%s".}
translate Z DmCloudAddedMsg {Injini ya wingu "%s" imeongezwa kwenye Orodha yako ya Injini.

Unaweza kuifungua kutoka Kutools > Sanidi Injini au moja kwa moja kupitia kitufe cha "Open Engine Window".}
translate Z DmEngineInstalledMsg {Injini "%s" imesakinishwa na kuongezwa kwenye Orodha ya Injini zako.

Mahali: %s}
translate Z DmLocalEngineLoadedMsg {Imepakia injini ya ndani ya UCI "%s" na kuiongeza kwenye Orodha yako ya Injini.

Mahali: %s}
translate Z DmRemoveConfirm {Je, ungependa kuondoa "%s" kutoka kwa Orodha ya Injini zako?}
translate Z DmRemoveConfirmFiles {Ondoa"%s" kutoka kwa Orodha yako ya Injini?

Bofya Ndiyo ili pia kufuta folda ya injini iliyopakuliwa kwenye diski:
%s

Bofya Hapana ili kuondoa tu Orodha ya Injini iliyowekwa mapema, au Ghairi ili kuiweka.}
translate Z DmRemoved {Imeondolewa "%s".}
translate Z DmRemovedFolderLeft {Imeondolewa"%s" kutoka kwa Orodha yako ya Injini, lakini folda yake haikuweza kufutwa (je injini bado inafanya kazi?). Unaweza kuifuta mwenyewe:
%s}
translate Z DmInstallFailed {Imeshindwa kusakinisha "%s":

%s}
translate Z DmStudyUrlEmpty {Weka Lichess URL/ID ya utafiti (k.m. https://lichess.org/study/ZkCxh0nB) au URL ya utafiti wa Listudy.}
translate Z DmStudyUrlInvalid {Kiungo cha utafiti au kitambulisho kisichotambulika. Bandika Lichess URL/ID ya utafiti au URL ya utafiti ya Listudy (https://listudy.org/en/studies/...).}
translate Z DmLichessUserEmpty {Weka Lichess jina la mtumiaji ili kuorodhesha masomo yao ya umma.}
translate Z DmLichessUserNone {Hakuna masomo ya umma yaliyopatikana kwa mtumiaji wa Lichess "%s".}
translate Z DmLichessUserFound {Imepakiwa %d masomo ya umma na %s.}
translate Z DmCancelCloseConfirm {Upakuaji unaendelea kwa sasa. Uikomeshe na ufunge Kidhibiti cha Upakuaji?}
}
# end of english.tcl


############################################################
#
# Swahili tip of the day
# Machine-translated scaffold - please review and correct.

set tips(Z) {
  {
    scidCommunity ina zaidi ya kurasa 40 <a Index> za usaidizi</a>, na katika madirisha mengi ya scidCommunity kubonyeza kitufe cha <b>F1</b> kitatoa ukurasa wa usaidizi kuhusu dirisha hilo.
  }
  {
    Baadhi ya madirisha ya scidJumuiya (k.m. eneo la taarifa ya mchezo, hifadhidata <a Switcher>kibadilisha</a>) yana menyu ya kitufe cha kulia cha kipanya. Jaribu kubonyeza kitufe cha kulia cha panya kwenye kila dirisha ili kuona ikiwa ina moja na ni kazi gani zinazopatikana.
  }
  {
    scidCommunity inakupa zaidi ya njia moja ya kuingiza miondoko ya chess, huku ikikuruhusu kuchagua ni ipi inayokufaa zaidi. Unaweza kutumia kipanya (pamoja na au bila pendekezo la kusogeza) au kibodi (ikiwa na au bila kukamilika kwa kusogeza). Soma ukurasa wa usaidizi wa <a Moves>kuingia kwenye chess move</a> kwa maelezo zaidi.
  }
  {
    Ikiwa una hifadhidata chache ambazo unafungua mara kwa mara, ongeza a <a Bookmarks>alamisho</a> kwa kila moja, na kisha utaweza kuzifungua kwa kasi kwa kutumia menyu ya alamisho.
  }
  {
    Unaweza kufuata mashindano makubwa ya chess katika muda halisi ukitumia kipengele cha <b>Open Lichess Tournament</b> kwenye menyu ya <b>Faili</b>. scidCommunity itafuatilia na kusasisha michezo ya moja kwa moja kwa ajili yako kiotomatiki.
  }
  {
    Unaweza kuona hatua zote za mchezo wa sasa (pamoja na tofauti zozote na maoni) kwa kutumia <a PGN>PGN window</a>. Katika dirisha la PGN, unaweza kwenda kwa hoja yoyote kwa kubofya kitufe cha kushoto cha kipanya juu yake, au tumia kitufe cha kati au cha kulia ili kuona onyesho la kukagua nafasi hiyo.
  }
  {
    Unaweza kunakili michezo kutoka hifadhidata moja hadi nyingine kwa kuburuta na kudondosha kwa kitufe cha kushoto cha kipanya kwenye kidirisha cha <a Switcher>kibadilisha hifadhidata</a>.
  }
  {
    scidCommunity inaweza kufungua faili za PGN, hata kama zimebanwa na Gzip (na kiambishi tamati cha .gz cha jina la faili). Faili za PGN hufunguliwa kusoma pekee, kwa hivyo ikiwa unataka kuhariri faili ya PGN katika scidCommunity, unda hifadhidata mpya ya scidCommunity na unakili michezo ya faili ya PGN ukitumia <a Switcher>kibadilisha hifadhidata</a>.
  }
  {
    Ikiwa una hifadhidata kubwa unayotumia na dirisha la <a Tree>mti</a> mara nyingi, inafaa kuchagua <b>Jaza faili ya kache</b> kutoka kwa menyu ya Faili ya dirisha la mti. Hii itakumbuka takwimu za miti kwa nafasi nyingi za kawaida za ufunguzi, na kufanya ufikiaji wa mti kwa hifadhidata haraka.
  }
  {
    The <a Tree>mti</a> dirisha linaweza kukuonyesha hatua zote zinazochezwa kutoka kwa nafasi ya sasa, lakini ikiwa pia unataka kuona maagizo yote ya kusogeza yaliyofikia nafasi hii, unaweza kuyapata kwa kutengeneza <a OpReport>ripoti ya ufunguzi</a>.
  }
  {
    Ili kuleta kwa haraka michezo yako mwenyewe kutoka kwa tovuti za mtandaoni, tumia <b>Leta Lichess yangu</b> au <b>Leta chess.com</b> yangu kutoka kwenye menyu ya <b>Faili</b>. Ingiza tu jina lako la mtumiaji na tarehe ya kuanza kupakua michezo yako na metadata kamili.
  }
  {
    Katika <a GameList>orodha ya mchezo</a> dirisha, bonyeza kitufe cha kushoto au kulia cha kipanya kwenye kichwa cha kila safu ili kurekebisha upana wake.
  }
  {
    Pamoja na <a PInfo>habari za mchezaji</a> dirisha (bonyeza tu jina la mchezaji katika eneo la habari la mchezo chini ya dirisha kuu la chessboard ili kuifungua), unaweza kuweka kwa urahisi <a Searches Filter>chujio</a> ili kujumuisha michezo yote ya mchezaji fulani na matokeo fulani kwa kubofya thamani yoyote inayoonyeshwa <red>katika maandishi nyekundu</red>.
  }
  {
    Wakati wa kusoma ufunguzi, inaweza kuwa muhimu sana kufanya utafutaji wa <a Searches Board> ubao </a> na chaguo la <b>Pawns</b> au <b>Files</b> kwenye nafasi muhimu ya ufunguzi, kwa kuwa hii inaweza kufunua fursa nyingine zinazofikia muundo sawa wa pawn.
  }
  {
    Katika eneo la maelezo ya mchezo (chini ya ubao wa chess), unaweza kubofya kitufe cha kulia cha kipanya ili kutoa menyu ya kuibinafsisha. Kwa mfano, unaweza kufanya scidCommunity kuficha hatua inayofuata ambayo ni muhimu kwa mafunzo kwa kucheza ingawa mchezo unakisia mienendo.
  }
  {
    Ikiwa mara nyingi unafanya hifadhidata nyingi <a Maintenance>utunzaji</a> kwenye hifadhidata kubwa, unaweza kufanya kazi kadhaa za matengenezo mara moja kwa kutumia <a Maintenance Cleaner>cleaner</a>.
  }
  {
    Dirisha la <a PGN>PGN</a> linaangazia vitufe vya ufikiaji wa haraka ili kupakia mchezo wako wa sasa kwenye <b>Lichess.org</b> au <b>Chess.com</b>. Hii hukuruhusu kutumia papo hapo uchanganuzi wao wa nguvu wa injini inayotegemea wingu na vipengele vya kushiriki.
  }
  {
    Ikiwa una hifadhidata kubwa ambapo michezo mingi ina Tarehe ya Tukio na unataka michezo kwa mpangilio wa tarehe, zingatia <a Sorting> kupanga </a> kulingana na Tarehe ya Tukio kisha Tukio badala ya Tarehe kisha Tukio, kwani hii itasaidia kuweka michezo katika mashindano sawa na tarehe tofauti pamoja (ikizingatiwa kuwa zote zina Tarehe ya Tukio sawa, bila shaka).
  }
  {
    Kabla ya <a Maintenance Twins>kufuta michezo pacha</a>, ni vyema <a Maintenance Spellcheck>kukagua</a> hifadhidata yako kwa kuwa hii itawezesha scidCommunity kupata mapacha zaidi na kuwatia alama ili kufutwa.
  }
  {
    <a Flags>Alamisho</a> ni muhimu kwa kuashiria michezo ya hifadhidata yenye sifa ambazo unaweza kutaka kuzitafuta baadaye, kama vile muundo wa pawn, mbinu, n.k. Unaweza kutafuta kwa kutumia bendera kwa utafutaji wa <a Searches Header>kichwa </a>.
  }
  {
    Ili kupata michezo maarufu zaidi (iliyo na wapinzani wa viwango vya juu) kufikia nafasi fulani, fungua dirisha la <a Tree>mti</a> na kutoka hapo, fungua orodha ya michezo bora zaidi. Unaweza hata kuzuia orodha bora ya michezo ili kuonyesha michezo iliyo na matokeo mahususi pekee.
  }
  {
    Tumia kitufe cha <b>chessdb Engine Tree</b> katika dirisha la <a PGN>PGN</a> ili kuangalia hifadhidata ya wingu <b>ChessDB.cn</b>. Ina mabilioni ya nafasi zilizochanganuliwa awali na tathmini za kompyuta kwa karibu ufunguzi wowote.
  }
  {
    Njia nzuri ya kusoma ufunguzi kwa kutumia hifadhidata kubwa ya michezo ni kuwasha modi ya mafunzo kwenye dirisha la <a Tree>mti</a>, kisha ucheze dhidi ya hifadhidata ili kuona ni mistari gani hutokea mara kwa mara.
  }
  {
    Ikiwa una hifadhidata mbili zilizofunguliwa, na unataka kuona takwimu <a Tree>tree</a> za hifadhidata ya kwanza huku ukichunguza mchezo kutoka kwa hifadhidata ya pili, bonyeza tu kitufe cha <b>Funga</b> kwenye dirisha la mti ili kuifunga kwa hifadhidata ya kwanza na kisha ubadilishe hadi msingi wa pili.
  }
  {
    Kitafuta <a Tmt>tournament finder</a> sio tu muhimu kwa kutafuta mashindano fulani, lakini pia inaweza kutumika kuona ni mashindano gani mchezaji fulani ameshiriki hivi karibuni au kuvinjari mashindano ya juu yaliyochezwa katika nchi fulani.
  }
  {
    Kuna idadi ya miundo ya kawaida iliyofafanuliwa katika <a Searches Material>Nyenzo/Muundo</a> dirisha la utafutaji ambalo unaweza kupata kufaa kwa fursa au utafiti wa mchezo wa kati.
  }
  {
    Unapotafuta hali fulani ya nyenzo katika dirisha la utafutaji la <a Searches Material>Nyenzo/Muundo</a>, mara nyingi ni muhimu kuzuia utafutaji kwenye michezo inayolingana na angalau hatua chache za nusu ili kuondoa michezo ambapo hali iliyotafutwa ilitokea kwa muda mfupi tu.
  }
  {
    Ukifikia tamati ya vipande 7 au chache, bofya kitufe cha <b>Jedwali</b> kwenye <a PGN>PGN window</a> ili kupata uchanganuzi kamili kutoka kwa misingi ya mchezo wa mwisho wa Lichess.
  }
  {
    Iwapo una hifadhidata muhimu ambayo hutaki kuibadilisha kimakosa, chagua <b>Soma-tu...</b> kutoka kwenye menyu ya <b>Faili</b> baada ya kuifungua, au ubadilishe ruhusa zake za faili zisomwe tu.
  }
  {
    Ikiwa unatumia XBoard au WinBoard (au programu nyingine ya chess inayoweza kunakili nafasi ya chess katika nukuu ya kawaida ya FEN kwenye ubao wa kunakili) na unataka kunakili nafasi yake ya sasa ya chess kwa scidCommunity, njia ya haraka na rahisi zaidi ni kuchagua. <b>Nakili Nafasi</b> kutoka kwa menyu ya Faili katika XBoard/WinBoard, basi <b>Bandika ubao wa kuanza</b> kutoka kwa menyu ya Hariri katika scidCommunity.
  }
  {
    Katika <a Searches Header>utafutaji wa kichwa</a>, majina ya wachezaji/tukio/tovuti/ duru hayajali ukubwa na yanalingana popote katika jina. Unaweza kuchagua kufanya utafutaji wa kadi-mwitu unaozingatia kesi badala yake (wapi "?" = herufi yoyote na "*" = sifuri au herufi zaidi) kwa kuingiza maandishi ya utafutaji "katika nukuu". Kwa mfano, andika "*BEL" (kwa vibambo vya kunukuu) katika uga wa tovuti ili kupata michezo yote inayochezwa nchini Ubelgiji lakini si Belgrade.
  }
  {
    Ikiwa ungependa kusahihisha hatua katika mchezo bila kupoteza hatua zote zilizochezwa baada yake, fungua dirisha la <a Import>Ingiza</a>, bonyeza kitufe cha <b>Bandika mchezo wa sasa</b>, hariri hatua isiyo sahihi kisha ubonyeze <b>Ingiza</b>.
  }
  {
    Ikiwa una faili ya uainishaji wa ECO iliyopakiwa, unaweza kwenda kwenye nafasi iliyoainishwa ya kina zaidi katika mchezo wa sasa kwa <b>Tambua ufunguzi</b> katika menyu ya <b>Mchezo</b> (njia ya mkato: Ctrl+Shift+D).
  }
  {
    Pata habari kuhusu michezo ya hivi punde kutoka duniani kote kwa kutumia <b>Pakua Michezo ya TWIC</b> katika menyu ya <b>Zana</b>. Inapakua kiotomatiki na kufungua PGN ya hivi punde ya kila wiki kutoka <b>The Week In Chess</b>.
  }
  {
    Ikiwa unataka kuangalia saizi ya faili au tarehe yake ya marekebisho ya mwisho kabla ya kuifungua, tumia <a Finder>kitafuta faili</a> kuifungua.
  }
  {
    An <a OpReport>ripoti ya ufunguzi</a> ni nzuri kwa kujifunza zaidi kuhusu nafasi fulani. Unaweza kuona jinsi inavyopata alama, iwe inaongoza kwa michoro fupi za mara kwa mara, na mandhari ya kawaida ya nafasi.
  }
  {
    Unaweza kuongeza alama za ufafanuzi za kawaida (!, !?, +=, n.k) kwenye hatua ya sasa au nafasi ukitumia mikato ya kibodi bila kuhitaji kutumia <a Comment>kihariri cha maoni</a> -- kwa mfano, andika "!" kisha kitufe cha Kurudi ili kuongeza "!" alama ya kidokezo. Tazama ukurasa wa usaidizi wa <a Moves>Kuingia kwa miondoko ya chess</a> kwa maelezo.
  }
  {
    Ikiwa unavinjari fursa katika hifadhidata kwa <a Tree>mti</a>, unaweza kuona muhtasari muhimu wa jinsi nafasi ya sasa inavyopata bao hivi majuzi na kati ya wachezaji walio na viwango vya juu kwa kufungua dirisha la Takwimu (njia ya mkato: Ctrl+I).
  }
  {
    Baada ya a <a Searches>tafuta</a>, unaweza kuvinjari kwa urahisi michezo yote inayolingana kwa kushikilia chini <b>Ctrl</b> na kushinikiza <b>Juu</b> au <b>Chini</b> ufunguo wa kupakia uliopita au ujao <a Searches Filter>chujio</a> mchezo.
  }
  {
    Windows inaweza kuunganishwa kwa kuangalia ingizo linalofaa kwenye menyu ya chaguo. Vichupo vinaweza kuburutwa na kudondoshwa kutoka daftari moja hadi nyingine na kuwekwa nje kwa kubofya kulia kwenye wijeti ya kichupo.
  }
}
