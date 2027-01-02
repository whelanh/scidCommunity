# Hebrew language support for scidCommunity.
# Untranslated messages are marked with a "***" comment.

proc setLanguage_V {} {

# File menu:
menuText V File "קוֹבֶץ" 0
menuText V FileNew "חָדָשׁ..." 0 {צור מסד נתונים חדש של Scid}
menuText V FileOpen "לִפְתוֹחַ..." 0 {פתח מסד נתונים קיים של Scid}
menuText V FileClose "לִסְגוֹר" 0 {סגור את מסד הנתונים הפעיל של Scid}
menuText V FileFinder "מוֹצֵא" 0 {פתח את חלון מאתר הקבצים}
menuText V FileBookmarks "סימניות" 0 {תפריט סימניות}
menuText V FileBookmarksAdd "הוסף סימניה" 0 \
  {סמן את המשחק והמיקום הנוכחי של מסד הנתונים}
menuText V FileBookmarksFile "קובץ סימניה" 0 \
  {קובץ סימניה עבור המשחק והמיקום הנוכחיים}
menuText V FileBookmarksEdit "ערוך סימניות..." 0 \
  {ערוך את תפריטי הסימניות}
menuText V FileBookmarksList "הצג תיקיות כרשימה בודדת" 0 \
  {הצג תיקיות סימניות כרשימה יחידה, לא כתפריטי משנה}
menuText V FileBookmarksSub "הצג תיקיות כתפריטי משנה" 0 \
  {הצג תיקיות סימניות כתפריטי משנה, לא רשימה אחת}
menuText V FileMaint "תַחזוּקָה" 0 {כלי תחזוקת מסדי נתונים Scid}
menuText V FileMaintWin "חלון תחזוקה" 0 \
  {פתח/סגור את חלון תחזוקת מסד הנתונים של Scid}
menuText V FileMaintCompact "מסד נתונים קומפקטי..." 0 \
  {קבצי מסד נתונים קומפקטיים, הסרת משחקים שנמחקו ושמות שאינם בשימוש}
menuText V FileMaintClass "ECO-Classify משחקים..." 2 \
  {חשב מחדש את קוד ה-ECO של כל המשחקים}
menuText V FileMaintSort "מיין מסד נתונים..." 0 \
  {מיין את כל המשחקים במסד הנתונים}
menuText V FileMaintDelete "מחק משחקי תאומים..." 0 \
  {מצא משחקי תאומים והגדר אותם למחיקה}
menuText V FileMaintTwin "חלון דמקה תאומים" 0 \
  {פתח/עדכן את חלון הבודק התאומים}
menuText V FileMaintName "איות שם" 0 {כלי עריכת שמות ואיות}
menuText V FileMaintNameEditor "עורך שמות" 0 \
  {פתח/סגור את חלון עורך השמות}
menuText V FileMaintNamePlayer "בדיקת איות שמות שחקנים..." 11 \
  {בדיקת איות שמות שחקנים באמצעות קובץ בדיקת האיות}
menuText V FileMaintNameEvent "בדיקת איות שמות אירועים..." 11 \
  {בדיקת איות שמות אירועים באמצעות קובץ בדיקת האיות}
menuText V FileMaintNameSite "בדיקת איות שמות אתרים..." 11 \
  {בדיקת איות שמות אתרים באמצעות קובץ בדיקת האיות}
menuText V FileMaintNameRound "בדיקת איות שמות סיבובים..." 11 \
  {בדיקת איות שמות סיבובים באמצעות קובץ בדיקת האיות}
menuText V FileReadOnly "לקריאה בלבד..." 0 \
  {התייחס למסד הנתונים הנוכחי כקריאה בלבד, מניעת שינויים}
menuText V FileSwitch "עבור למסד נתונים" 0 \
  {עבור למסד נתונים פתוח אחר}
menuText V FileOpenLichessTournament "טורניר ליצ'ס פתוח" 0 {הורד ופתח משחקי שידור של טורניר Lichess בשידור חי}
menuText V FileImportLichess "ייבא את ליצ'ס שלי" 0 {יבא משחקים מחשבון Lichess שלך}
menuText V FileImportChessCom "ייבא את chess.com שלי" 0 {ייבא משחקים מחשבון chess.com שלך}
menuText V FileExit "יְצִיאָה" 1 {צא מ-Scid}
menuText V FileMaintFixBase "בסיס תיקון" 0 {נסה לתקן בסיס פגום}

# Edit menu:
menuText V Edit "לַעֲרוֹך" 0
menuText V EditAdd "הוסף וריאציה" 0 {הוסף וריאציה במהלך זה במשחק}
menuText V EditDelete "מחק וריאציה" 0 {מחק וריאציה עבור מהלך זה}
menuText V EditFirst "צור וריאציה ראשונה" 5 \
  {קדם וריאציה להיות ראשונה ברשימה}
menuText V EditMain "קדם וריאציה לקו ראשי" 21 \
  {קדם וריאציה להיות הקו הראשי}
menuText V EditStrip "לְהִתְפַּשֵׁט" 3 {הסר הערות או וריאציות מהמשחק הזה}
menuText V EditUndo "לְבַטֵל" 0 {בטל את השינוי במשחק האחרון}
menuText V EditRedo "לַעֲשׂוֹת שׁוּב" 0 {בצע מחדש את השינוי במשחק האחרון}
menuText V EditStripComments "הערות" 0 \
  {הסר את כל ההערות וההערות מהמשחק הזה}
menuText V EditStripCommentsNotAnnos "הערות, לא סימני הערכה" 0 \
  {הסר את ההערות אך השאר את סימני ההערכה (NAGs) במשחק הזה}
menuText V EditStripVars "וריאציות" 0 {הסר את כל הווריאציות מהמשחק הזה}
menuText V EditStripAll "הערות וגיוונים" 0 \
  {הסר את כל ההערות, ההערות והווריאציות מהמשחק הזה}
menuText V EditStripBegin "נע מההתחלה" 1 \
  {רצועת מהלכים מתחילת המשחק}
menuText V EditStripEnd "נע עד הסוף" 0 \
  {רצועה עוברת לסוף המשחק}
menuText V EditReset "בסיס קליפ ריק" 0 \
  {אפס את בסיס הקליפ להיות ריק לחלוטין}
menuText V EditCopy "העתק את המשחק הזה ל-Clipbase" 0 \
  {העתק את המשחק הזה למסד הנתונים של Clipbase}
menuText V EditPaste "הדבק את משחק ה-Clipbase האחרון" 0 \
  {הדבק את משחק Clipbase הפעיל כאן}
menuText V EditPastePGN "הדבק את טקסט הלוח כמשחק PGN..." 18 \
  {פרש את טקסט הלוח כמשחק בסימון PGN והדבק אותו כאן}
menuText V EditNullMove "Null Move" 0 {הוסף מהלך ריק (דלג על מהלך)}
menuText V EditSetup "הגדר לוח התחלה..." 0 \
  {הגדר את עמדת ההתחלה למשחק זה}
menuText V EditCopyBoard "העתק עמדה" 6 \
  {העתק את הלוח הנוכחי בסימון FEN לבחירת הטקסט (לוח)}
menuText V EditPasteBoard "הדבק לוח התחלה" 12 \
  {הגדר את לוח ההתחלה מבחירת הטקסט הנוכחית (לוח)}
menuText V ConfigureScid "העדפות..." 0 {הגדר את כל האפשרויות עבור SCID}

# Game menu:
menuText V Game "מִשְׂחָק" 0
menuText V GameNew "משחק חדש" 0 {אפס למשחק ריק}
menuText V GameFirst "טען את המשחק הראשון" 5 {טען את המשחק המסונן הראשון}
menuText V GamePrev "טען את המשחק הקודם" 5 {טען את המשחק המסונן הקודם}
menuText V GameReload "טען מחדש את המשחק הנוכחי" 3 \
  {טען מחדש את המשחק הזה, בטל את כל השינויים שבוצעו}
menuText V GameNext "טען את המשחק הבא" 7 {טען את המשחק המסונן הבא}
menuText V GameLast "טען את המשחק האחרון" 8 {טען את המשחק האחרון שסונן}
menuText V GameRandom "טען משחק אקראי" 8 {טען משחק מסונן אקראי}
menuText V GameNumber "טען מספר משחק..." 5 \
  {טען משחק על ידי הזנת מספרו}
menuText V GameReplace "שמור: החלף משחק..." 6 \
  {שמור את המשחק הזה, מחליף את הגרסה הישנה}
menuText V GameAdd "שמור: הוסף משחק חדש..." 6 \
  {שמור את המשחק הזה כמשחק חדש במסד הנתונים}
menuText V GameDelete "מחק את המשחק" 0 {החלף את דגל המחיקה של המשחק הנוכחי}
menuText V GameDeepest "זיהוי פתח" 0 \
  {עבור אל עמדת המשחק העמוקה ביותר הרשומה בספר ECO}
menuText V GameGotoMove "עבור למספר העברה..." 5 \
  {עבור למספר מהלך מוגדר במשחק הנוכחי}
menuText V GameNovelty "מצא חידוש..." 7 \
  {מצא את המהלך הראשון של המשחק הזה שלא שיחק בעבר}
menuText V PlayTournament "לשחק טורניר..." 0 \
    {שחקו בטורניר מנועים}

# Search Menu:
menuText V Search "לְחַפֵּשׂ" 0
menuText V SearchQuickFind "חיפוש מהיר..." 0 {פקודות חיפוש, חלונות, מסדי נתונים, פתחים, מנועים, העדפות ועזרה}
menuText V SearchReset "אפס מסנן" 0 {אפס את המסנן כך שכל המשחקים ייכללו}
menuText V SearchResetAll "אפס מסננים בכל מסדי הנתונים הפתוחים" 0 {כלול כל משחק במסנן של כל מסד נתונים פתוח}
menuText V SearchNegate "שלילת מסנן" 0 {שלל את המסנן כך שיכלול רק משחקים שלא נכללו}
menuText V SearchCurrent "המועצה הנוכחית..." 0 {חפש את עמדת הדירקטוריון הנוכחית}
menuText V SearchHeader "כּוֹתֶרֶת..." 0 {חפש לפי כותרת מידע (שחקן, אירוע וכו').}
menuText V SearchMaterial "חומר/דפוס..." 0 {חפש חומר או דפוסי לוח}
menuText V SearchMoves "מהלכים..." 0 {חפש רצף של מהלכים בשורה הראשית}
menuText V SearchCQL "CQL..." 0 {חיפוש עם שאילתת Chess Query Language}
menuText V SearchComments "חפש תגובות..." 0 {חפש את ההערות של המשחקים במסנן הנוכחי}
menuText V SearchUsing "משתמש בקובץ חיפוש..." 0 {חפש באמצעות קובץ SearchOptions}

# Windows menu:
menuText V Windows "חלונות" 0
menuText V WindowsComment "עורך תגובות" 0 {פתח/סגור את עורך ההערות}
menuText V WindowsGList "רשימת משחקים" 0 {פתח/סגור את חלון רשימת המשחקים}
menuText V WindowsPGN "חלון PGN" 0 \
  {פתח/סגור את חלון PGN (סימוני משחק).}
menuText V WindowsPList "Finder Player" 2 {פתח/סגור את מאתר השחקנים}
menuText V WindowsTmt "מאתר טורנירים" 2 {פתח/סגור את מאתר הטורנירים}
menuText V WindowsSwitcher "מחליף מסדי נתונים" 0 \
  {פתח/סגור את חלון מחליף מסד הנתונים}
menuText V WindowsMaint "חלון תחזוקה" 0 \
  {פתח/סגור את חלון התחזוקה}
menuText V WindowsECO "דפדפן ECO" 0 {פתח/סגור את חלון דפדפן ECO}
menuText V WindowsStats "חלון סטטיסטיקה" 0 \
  {פתח/סגור את חלון הנתונים הסטטיסטיים של הסינון}
menuText V WindowsTree "חלון עץ" 0 {פתח/סגור את חלון העץ}
menuText V WindowsBook "חלון ספרים" 0 {פתח/סגור את חלון הספר}
menuText V WindowsCorrChess "חלון התכתבות" 0 {פתח/סגור את חלון ההתכתבות}
menuText V WindowsGraph "גרף ניתוח" 0 {פתח את חלון הגרף עם זמני המהלכים והערכות}
menuText V WindowsWebInterface "ממשק אינטרנט" 0 {הפעל את ממשק האינטרנט ופתח אותו בדפדפן האינטרנט שלך (הוא משרת את תיקיית הבסיסים שלך ואת מסדי הנתונים שבהם השתמשת לאחרונה)}
menuText V WindowsWebStop "עצור ממשק אינטרנט" 1 {עצור את ממשק האינטרנט}
menuText V WindowsPresentationBoard "לוח מצגות" 0 {פתח/סגור חלון ללוח בלבד העוקב אחר הלוח הראשי, עבור מקרן או מסך שני}
menuText V WindowsPresentationFreeze "הקפאת לוח מצגות" 0 {עצור/המשך את לוח המצגת, כך שניתן יהיה לנווט במשחק מבלי שהקהל יראה אותו}
translate V PresentationFrozen {קפוא - לוח המצגת לא עוקב}

menuText V WindowsEPD "חלון EPD..." 0 {פתח חלון עורך EPD (קובץ מיקום).}

# EPD window:
translate V EpdPasteAnal {ניתוח הדבק}
translate V EpdSortOpcodes {מיון אופקודים}
translate V EpdAddPosition {הוסף עמדה}
translate V EpdFindPos {מצא מיקום במשחק}
translate V EpdAnalPosition {ניתוח עמדות...}
translate V EpdStripOpcodes {הסר קודים...}
translate V EpdAnnotateTime {שניות לכל תפקיד}
translate V EpdCountBestMoves {ספור את המהלכים הטובים ביותר}
translate V EpdSaveLog {שמור תוצאות לקובץ}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate V EpdAnalysisTitle {ניתוח EPD}
translate V EpdAnalysisRunning {ניתוח EPD נוסף כבר פועל.}
translate V EpdAnalysisMinTime {זמן הניתוח חייב להיות שנייה אחת לפחות.}
translate V EpdAnalysisStartFailed {הפעלת מנוע הניתוח נכשלה: %s}
translate V EpdAnalysisError {שגיאת ניתוח EPD: %s}
translate V EpdAnalysisStopped {הניתוח נעצר.}
translate V EpdAnalysisStopping {סְתִימָה...}
translate V EpdEngineNotStarted {המנוע לא התחיל את החיפוש}
translate V EpdEngineNoResult {המנוע לא החזיר תוצאה}
translate V EpdSearchAlreadyRunning {חיפוש כבר פועל}
translate V EpdNoEngineConfigured {אין מנוע מוגדר}
translate V EpdOnlyUci {רק מנועי UCI נתמכים}
translate V EpdEngineDisconnected {המנוע התנתק}
translate V EpdEngineNoAnswer {המנוע לא ענה}
translate V EpdDontSave {אל תחסוך}
translate V EpdReadOnly {לקריאה בלבד}
translate V EpdAltered {השתנה}
translate V EpdNoMoves {ללא תנועות}
translate V positions {עמדות}
translate V EpdDeleteRow {מחק שורה}
translate V EpdCloseWarning {קובץ EPD זה השתנה.\nהאם ברצונך לשמור אותו?}
translate V EpdDeletePosition {מחק עמדה}
translate V EpdCopyRecord {העתק רשומה}
translate V EpdPasteRecord {הדבק רשומה}

# Tools menu:
menuText V Tools "כְּלֵי עֲבוֹדָה" 0
menuText V ToolsConfigureEngines "הגדר מנועים" 10 {נהל את תצורת המנועים}
menuText V ToolsEngineWindow "חלון מנוע..." 0 {פתח חלון מנוע שחמט}
menuText V ToolsCross "שולחן הצלבה" 0 {הצג את טבלת ההצלבה של הטורניר למשחק זה}
menuText V ToolsFilterGraph "Rel. גרף סינון" 12 {פתח/סגור את חלון גרף הסינון עבור ערכים יחסיים}
menuText V ToolsAbsFilterGraph "Abs. גרף סינון" 7 {פתח/סגור את חלון גרף הסינון עבור ערכים מוחלטים}
menuText V ToolsOpReport "דוח פתיחה" 0 {הפק דוח פתיחה לתפקיד הנוכחי}
menuText V ToolsOpenBaseAsTree "בסיס פתוח כעץ..." 0   {פתח בסיס והשתמש בו בחלון עץ}
menuText V ToolsOpenRecentBaseAsTree "פתח את הבסיס האחרון כעץ" 0   {פתח בסיס אחרון והשתמש בו בחלון עץ}
menuText V ToolsTracker "Piece Tracker"  6 {פתח את החלון Piece Tracker}
menuText V ToolsTraining "הַדְרָכָה"  0 {כלי אימון (טקטיקות, פתיחות,...)}
menuText V ToolsPlayVsEngine "משחק מול מנוע"  0 {שחקו משחק נגד מנוע שחמט}
menuText V ToolsTrainOpenings "פתחים"  0 {אימון עם רפרטואר}
menuText V ToolsTrainTactics "טַקטִיקָה"  0 {לפתור טקטיקות}
menuText V ToolsTrainFindBestMove "מצא את המהלך הטוב ביותר"  0 {מצא את המהלך הטוב ביותר}
menuText V ToolsTrainFics "שחקו ב-FICS"  0 {שחקו ב-freechess.org}
menuText V ToolsEngineTournament "טורניר מנועים"  0 {התחל טורניר בין מנועי שחמט}
menuText V ToolsTimeAnalysis "ניתוח זמן" 0 {הצג גרף זמן שעון עבור המשחק הנוכחי}
menuText V ToolsBookTuning "כוונון ספרים" 0 {כוונון ספרים}
menuText V ToolsCtgConvert "המרת CTG ל-OBR..." 0 {המר ספר ChessBase CTG לספר OpenBook Rich (.obr).}
menuText V ToolsOpeningBuilder "פותח את Builder..." 0 {הוסף למשחק הפתוח, מעמדת הלוח, את שורות הרפרטואר ללימוד}
menuText V ToolsRapidAnnotate "הערה מגרף הניקוד" 0 {כתוב את ההערכות וההערות של גרף ניקוד המנוע לתוך המשחק הנוכחי (Ctrl+Shift+A)}
menuText V ToolsDownloadTWIC "Download TWIC Games" 0 {הורד את המשחקים האחרונים של The Week In Chess (TWIC).}
menuText V ToolsConnectHardware "חבר חומרה" 8 {חבר חומרה חיצונית}

menuText V ToolsPInfo "מידע על שחקן"  0 \
  {פתח/עדכן את חלון מידע הנגן}
menuText V ToolsPlayerReport "דוח שחקן..." 3 \
  {הפק דוח שחקן}
menuText V ToolsRating "גרף דירוג" 0 \
  {גרף את היסטוריית הדירוג של שחקני המשחק הנוכחיים}
menuText V ToolsExpCurrent "ייצוא משחק נוכחי" 8 \
  {כתוב את המשחק הנוכחי לקובץ טקסט}
menuText V ToolsExpCurrentPGN "ייצא משחק לקובץ PGN..." 15 \
  {כתוב את המשחק הנוכחי לקובץ PGN}
menuText V ToolsExpCurrentHTML "ייצוא משחק לקובץ HTML..." 15 \
  {כתוב את המשחק הנוכחי לקובץ HTML}
menuText V ToolsExpCurrentHTMLJS "ייצוא משחק לקובץ HTML ו-JavaScript..." 15 {כתוב את המשחק הנוכחי לקובץ HTML ו-JavaScript}
menuText V ToolsExpCurrentRTF "ייצוא משחק לקובץ RTF..." 15 \
  {כתוב את המשחק הנוכחי לקובץ RTF המשמר את עיצוב ההערות}
menuText V ToolsExpFilter "ייצא את כל משחקי הסינון" 1 \
  {כתוב את כל המשחקים המסוננים לקובץ טקסט}
menuText V ToolsExpFilterPGN "ייצא מסנן לקובץ PGN..." 17 \
  {כתוב את כל המשחקים המסוננים לקובץ PGN}
menuText V ToolsExpFilterHTML "ייצוא מסנן לקובץ HTML..." 17 \
  {כתוב את כל המשחקים המסוננים לקובץ HTML}
menuText V ToolsExpFilterHTMLJS "ייצוא מסנן לקובץ HTML ו-JavaScript..." 17 {כתוב את כל המשחקים המסוננים לקובץ HTML ו-JavaScript}
menuText V ToolsExpFilterRTF "ייצוא מסנן לקובץ RTF..." 17 \
  {כתוב את כל המשחקים המסוננים לקובץ RTF המשמר את עיצוב ההערות}
menuText V ToolsExpFilterCB "ייצוא מסנן ל-ChessBase..." 17 \
  {כתוב את כל המשחקים המסוננים למסד נתונים חדש של ChessBase}
menuText V ToolsImportOne "ייבוא משחק PGN אחד..." 0 \
  {ייבא משחק מטקסט PGN}
menuText V ToolsImportFile "ייבוא משחקים מקבצי PGN..." 7 {ייבוא משחקים מקבצי PGN}
menuText V ToolsImportExportFolder "ייבוא/ייצוא תיקיית מסדי נתונים..." 0 \
  {הפוך כל קובץ PGN ו-ChessBase בתיקייה למסד נתונים של Scid, או כל מסד נתונים של Scid ל-ChessBase}
menuText V DbImportLumbra "ייבוא ​​Lumbra Gigabase" 7 {ייבא את Gigabase של Lumbra למסד נתונים חדש או פתוח, תוך דילוג על משחקים שכבר יש לו}
menuText V DbImportAjedrezCorr "ייבוא ​​התכתבות של אג'דרז" 8 {הורד את משחקי ההתכתבות של Ajedrez Data למסד נתונים חדש או פתוח, תוך דילוג על משחקים שכבר יש לו}
menuText V DbImportAjedrezOTB "ייבוא ​​Ajedrez OTB" 16 {הורד את משחקי ה-Ajedrez Data מעל הלוח למסד נתונים חדש או פתוח, תוך דילוג על משחקים שכבר יש לו}
menuText V DbImportMillionBase "ייבוא ​​MillionBase" 7 {הורד את MillionBase 3.45 למסד נתונים חדש או פתוח, תוך דילוג על משחקים שכבר יש לו}
menuText V ToolsDownloadManager "מנהל הורדות..." 0 {הורד מנועים, מנועי ענן, מסדי נתונים ומחקרים}
menuText V FileImportRTF "ייבוא ​​משחק RTF..." 0 \
  {ייבא משחק מקובץ RTF שנוצר על ידי scidCommunity}
menuText V ToolsStartEngine1 "הפעל מנוע 1" 13  {הפעל מנוע 1}
menuText V ToolsStartEngine2 "הפעל מנוע 2" 13  {הפעל מנוע 2}
menuText V ToolsCaptureBoard "לכידת לוח נוכחי..." 5  {שמור את הלוח הנוכחי כתמונה.}

# Play menu
menuText V Play "לְשַׂחֵק" 0
menuText V LichessPuzzles "פאזלים של ליצ'ס" 0 {פתור חידות ליצ'ס באופן אינטראקטיבי}
menuText V Woodpecker "שיטת נקר" 0 {אימון טקטיקות במחזוריות: אותו סט, מהיר יותר בכל פעם}

# --- Correspondence Chess
menuText V CCResign "לְהִתְפַּטֵר" 1 {התפטר (לא באמצעות דואר אלקטרוני)}
menuText V CCClaimDraw "תבע ציור" 6 {שלח מהלך ותבע הגרלה (לא באמצעות דואר אלקטרוני)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText V Options "אפשרויות" 0
menuText V OptionsBoardGraphics "ריבועים..." 0 {בחר מרקמים לריבועים}
translate V OptionsBGW {בחר מרקם לריבועים}
translate V OptionsBoardGraphicsText {בחר קבצים גרפיים עבור ריבועים לבנים ושחורים:}
menuText V OptionsBoardNames "שמות השחקנים שלי..." 0 {ערוך את שמות השחקנים שלי}
menuText V OptionsExport "מייצא" 0 {שנה אפשרויות ייצוא טקסט}
menuText V OptionsExportPGNText "טקסט קובץ PGN" 0
menuText V OptionsExportHTMLText "טקסט קובץ HTML" 0
menuText V OptionsFonts "גופנים" 0 {שנה גופנים}
menuText V OptionsFontsRegular "קָבוּעַ" 0 {שנה את הגופן הרגיל}
menuText V OptionsFontsMenu "תַפרִיט" 0 {שנה את גופן התפריט}
menuText V OptionsFontsSmall "קָטָן" 0 {שנה את הגופן הקטן}
menuText V OptionsFontsTiny "זָעִיר" 0 {שנה את הגופן הקטן}
menuText V OptionsFontsFixed "קָבוּעַ" 0 {שנה את הגופן ברוחב הקבוע}
menuText V OptionsGInfo "מידע על המשחק" 0 {אפשרויות מידע על משחק}
menuText V OptionsLanguage "שָׂפָה" 0 {בחר שפת תפריט}
menuText V OptionsMovesTranslatePieces "תרגם קטעים" 0 {תרגם את האות הראשונה של חלקים}
menuText V OptionsMovesHighlightLastMove "הדגש את המהלך האחרון" 0 {הדגש את המהלך האחרון}
menuText V OptionsMovesHighlightLastMoveDisplay "Show Square" 0 {הדגש את המהלך האחרון}
menuText V OptionsMovesHighlightLastMoveWidth "רוֹחַב" 0 {עובי הקו}
menuText V OptionsMovesHighlightLastMoveColor "צֶבַע" 0 {צבע הקו}
menuText V OptionsMovesHighlightLastMoveArrow "הצג חץ" 0 {הצג חץ עם סימון}
menuText V OptionsMovesHighlightLastMoveNag "הצג סמלי הערות" 0
menuText V OptionsMovesHighlightLastMoveEval "הצג סמלי הערכה" 0
menuText V OptionsMoves "מהלכים" 0 {הזז אפשרויות כניסה}
menuText V OptionsGamelist "רשימת משחקים" 0 {אפשרויות רשימת משחקים}
menuText V OptionsMovesAnimate "זמן אנימציה" 1 \
  {הגדר את משך הזמן המשמש להנפשת מהלכים}
menuText V OptionsMovesDelay "השהיית זמן להפעלה אוטומטית..." 1 \
  {הגדר את השהיית הזמן עבור מצב הפעלה אוטומטית}
menuText V OptionsMovesCoord "תיאום הזזת כניסה" 0 \
  {קבל ערך מהלך בסגנון קואורדינטות (למשל "g1f3")}
menuText V OptionsMovesSuggest "הצג מהלכים מוצעים" 0 \
  {הפעלה/כיבוי של הצעת תנועה}
menuText V OptionsShowVarPopup "הצג חלון וריאציות" 0 {הפעל/כבה את התצוגה של חלון וריאציות}
menuText V OptionsRepetitionAlert "התראות חוזרות" 0 {כיצד להכריז על עמדה חוזרת}
menuText V OptionsRepetitionOff "כבוי" 0 {אל תכריז על חזרות}
menuText V OptionsRepetitionBanner "דֶגֶל" 0 {הצג באנר לא חוסם שנמוג מעצמו}
menuText V OptionsRepetitionDialog "דו-שיח מוקפץ" 0 {הצג תיבת דו-שיח מודאלית שיש לסגור}
translate V RepetitionTwice {חזרה פי 2}
translate V RepetitionThreefold {צייר - חזרה 3 קיפולים}
menuText V OptionsMovesSpace "הוסף רווחים לאחר מספר המהלך" 0 {הוסף רווחים לאחר מספר המהלך}
menuText V OptionsMovesEngineMoveNumbers "הזז מספרים בחלון מנוע" 0 {הצג מספרי תנועה על השורות של חלון המנוע}
menuText V OptionsMovesLichess "פורמט Lichess/ChessBase להערות" 0 {השתמש בפורמט Lichess/ChessBase עבור סמנים וחצים מרובעים}
menuText V OptionsMovesKey "השלמת מקלדת" 0 \
  {הפעל/כיבוי השלמה אוטומטית של הזזת מקלדת}
menuText V OptionsMovesShowVarArrows "הצג חצים לווריאציות" 0 {הפעל/כיבוי חצים המציגים מהלכים בווריאציות}
menuText V OptionsMovesShowEngineVariationArrows "הצג חצים עבור וריאציות מנוע" 0 {הפעל/כיבוי חצים המציגים קווי וריאציה של המנוע במצב multiPV}
menuText V OptionsMovesGlossOfDanger "מבריק של סכנה בקוד צבע" 0 {הפעל/כבה את מבריק סכנה עם קוד צבע}
translate V OptionsGlistWheelRows {שורות לכל חריץ גלגל}
translate V OptionsMovesTreeDepth {עומק הזזת חלון עץ ברירת מחדל}
translate V OptionsMovesEnginePvLength {אורך תצוגת PV מנוע}
translate V OptionsMovesEngineHistory {הצג היסטוריית חיפוש במנוע}
menuText V OptionsNumbers "פורמט מספר" 0 {בחר את תבנית המספר}
menuText V OptionsTheme "נוֹשֵׂא" 0 {שנה את מראה הממשק}
menuText V OptionsWindows "חלונות" 0 {אפשרויות חלון}
menuText V OptionsSounds "צלילים" 2 {הגדר את צלילי הכרזה על העברה}
menuText V OptionsResources "אֶמְצָעִי..." 0 {בחר קבצי משאבים ותיקיות}
menuText V OptionsWindowsDock "חלונות עגינה" 0 {עגינה חלונות (צריך הפעלה מחדש)}
menuText V OptionsQuickFindBar "הצג סרגל חיפוש מהיר" 5 {הצג או הסתר את שורת החיפוש 'חיפוש מהיר' בחלק העליון של החלון הראשי}
menuText V OptionsWindowsSaveLayout "שמור פריסה" 0 {שמור פריסה}
menuText V OptionsWindowsRestoreLayout "שחזר פריסה" 0 {שחזר פריסה}
menuText V OptionsResetGeometry "אפס את גיאומטריית החלון" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText V OptionsLayoutDefault "1 (ברירת מחדל)" 0
menuText V OptionsWindowsShowGameInfo "הצג מידע על המשחק" 0 {הצג מידע על המשחק}
menuText V OptionsWindowsAutoLoadLayout "טען אוטומטית את הפריסה הראשונה" 0 {טען אוטומטית את הפריסה הראשונה בעת האתחול}
menuText V OptionsECO "קובץ ECO" 7 {טען את קובץ הסיווג ECO}
menuText V OptionsSpell "קובץ בדיקת איות" 11 \
  {טען את קובץ בדיקת האיות של Scid}
menuText V OptionsTable "מדריך טבלאות" 10 \
  {בחר קובץ בסיס טבלה; כל בסיסי הטבלאות בספרייה שלו ישמשו}
menuText V OptionsRecent "קבצים אחרונים" 0 {שנה את מספר הקבצים האחרונים המוצגים בתפריט קובץ}
menuText V OptionsBooksDir "ספריית ספרים" 0 {מגדיר את ספריית הפתיחה של ספרי הפתיחה}
menuText V OptionsTacticsBasesDir "ספריית בסיסים" 0 {מגדיר את ספריית הבסיסים של הטקטיקה (אימון).}
menuText V OptionsPhotosDir "ספריית תמונות" 0 {מגדיר את ספריית בסיסי התמונות}
menuText V OptionsThemeDir "קובץ ערכות נושא"  0 {טען קובץ חבילת ערכת נושא של GUI}
translate V OptionsThemeOmarchy {עקוב אחר נושא Omarchy}
menuText V OptionsSave "שמור אפשרויות" 0 "Save all settable options to the file $::optionsFile"
menuText V OptionsAutoSave "אפשרויות שמירה אוטומטית ביציאה" 0 \
  {שמור אוטומטית את כל האפשרויות בעת יציאה מ-Scid}

# Help menu:
menuText V Help "עֶזרָה" 0
menuText V HelpContents "תוֹכֶן" 0 {הצג את דף תוכן העזרה}
menuText V HelpIndex "מַדָד" 0 {הצג את דף אינדקס העזרה}
menuText V HelpGuide "מדריך מהיר" 0 {הצג את דף העזרה של המדריך המהיר}
menuText V HelpHints "רמזים" 0 {הצג את דף העזרה של הרמזים}
menuText V HelpContact "פרטי יצירת קשר" 1 {הצג את דף העזרה של פרטי הקשר}
menuText V HelpTip "טיפ היום" 0 {הצג טיפ שימושי של Scid}
menuText V HelpStartup "חלון הפעלה" 0 {הצג את חלון האתחול}
menuText V HelpAbout "אוֹדוֹת" 0 {מידע על ScidCommunity}
menuText V UpdateCheck "בדוק אם קיימים עדכונים" 0 {בדוק אם יש גרסה חדשה של scidCommunity}
translate V UpdateChecking "מחפש עדכונים..."
translate V UpdateUpToDate "אתה מפעיל את הגרסה האחרונה של scidCommunity (%s)."
translate V UpdateAvailable "גרסה חדשה של scidCommunity זמינה: %s\n\nאתה מפעיל כרגע את %s."
translate V UpdateDownloadInstall "הורד והתקן"
translate V UpdateViewRelease "צפה בהערות פרסום"
translate V UpdateNotNow "לא עכשיו"
translate V UpdateCheckFailed "scidCommunity לא הצליחה לחפש עדכונים. בדוק את חיבור האינטרנט שלך ונסה שוב."
translate V UpdateInstallConfirm "scidCommunity %s תוריד ותותקן.\n\nscidCommunity תיסגר כשההורדה תסתיים, ולאחר מכן הפעל את תוכנית ההתקנה."
translate V UpdateDownloading "מוריד את scidCommunity %s..."
translate V UpdateDownloaded "הורדת %s"
translate V UpdateDownloadFailed "הורדת העדכון נכשלה. אנא נסה שוב מאוחר יותר."

# Toolbar tooltips:
menuText V RotateBoard "סובב את הלוח" 0 {סובב את הלוח}

# Game info box popup menu:
menuText V GInfoHideNext "הסתר את המהלך הבא" 0
menuText V GInfoMaterial "הצג ערכי חומרים" 0
menuText V GInfoFEN "הצג FEN" 5
menuText V GInfoMarks "הצג ריבועים וחצים צבעוניים" 5
menuText V GInfoWrap "לעטוף קווים ארוכים" 0
menuText V GInfoFullComment "הצג את התגובה המלאה" 10
menuText V GInfoPhotos "הצג תמונות" 5
menuText V GInfoTBNothing "בסיס שולחנות: כלום" 12
menuText V GInfoTBResult "בסיסי טבלאות: תוצאה בלבד" 12
menuText V GInfoTBAll "בסיסי טבלאות: תוצאה והמהלכים הטובים ביותר" 19
menuText V GInfoDelete "(בטל) מחק את המשחק הזה" 4
menuText V GInfoMark "(בטל) סמן את המשחק הזה" 4
menuText V GInfoInformant "הגדר ערכי מודיע" 0

# General buttons:
translate V QuickFindShortcutHint {Ctrl+K}
translate V QuickFindCatAll {כֹּל}
translate V QuickFindCatCmd {פקודות}
translate V QuickFindCatWin {חלונות}
translate V QuickFindCatDb {מאגרי מידע}
translate V QuickFindCatChess {משחקים & ECO}
translate V QuickFindCatPlay {משחק ומנועים}
translate V QuickFindCatPref {העדפות}
translate V QuickFindCatHelp {עֶזרָה}
translate V QuickFindSecCmd {פקודות ותפריטים}
translate V QuickFindSecWin {חלונות וחלונות}
translate V QuickFindSecDb {מסדי נתונים, קבצים וסימניות}
translate V QuickFindSecChess {משחקים, שחקנים ופתיחות (ECO)}
translate V QuickFindSecPlay {מנועים, משחק והדרכה}
translate V QuickFindSecPref {העדפות}
translate V QuickFindSecHelp {עֶזרָה}
translate V QuickFindPrefixCmd {> פקודות}
translate V QuickFindPrefixWin {win: Windows}
translate V QuickFindPrefixDb {db: מסדי נתונים}
translate V QuickFindPrefixEco {eco: פתחים}
translate V QuickFindPrefixPlayer {שחקן: שחקנים}
translate V QuickFindPrefixGame {משחק: משחקים}
translate V QuickFindPrefixEng {מה: מנועים}
translate V QuickFindPrefixPref {העדפות: העדפות}
translate V QuickFindPrefixHelp {? עֶזרָה}
translate V QuickFindViewList {רְשִׁימָה}
translate V QuickFindViewGrid {רֶשֶׁת}
translate V QuickFindShowMore {הצג עוד (+%d)}
translate V QuickFindShowLess {הצג פחות}
translate V QuickFindSuggested {מוּצָע}
translate V QuickFindScopedPrefixes {קידומות בהיקף}
translate V QuickFindRecentSearches {חיפושים אחרונים}
translate V QuickFindClearHistory {בָּרוּר}
translate V QuickFindNoHistory {אין חיפושים אחרונים}
translate V QuickFindNoResults {אין פריטים תואמים}
translate V QuickFindCountAll {%d תוצאות}
translate V QuickFindCountTop {%d מובילים של %d}
translate V QuickFindEmptyHint {לא נמצאו התאמות. נסה מילת מפתח אחרת או החלף קטגוריה.}
translate V QuickFindFooterHint {↑↓ ניווט · Enter Open · מסנן כרטיסיות · Esc Close}
translate V QuickFindBadgeOpen {לִפְתוֹחַ}
translate V QuickFindFocusWindow {התמקד או הצג}
translate V QuickFindOpenWindow {פתח חלון}
translate V QuickFindActive {פָּעִיל}
translate V QuickFindSearchGamesFmt {חפש משחקים במסד הנתונים הנוכחי: %s}
translate V QuickFindSearchGamesSub {סנן את מסד הנתונים הנוכחי ופתח את רשימת המשחקים}
translate V QuickFindUciEngine {UCI Engine · ניתוח התחל}
translate V QuickFindReasonPlayMode {מצב הפעלה}
translate V QuickFindReasonNotRunning {לא רץ}
translate V QuickFindReasonClipbase {בסיס קליפ}
translate V QuickFindReasonReadOnly {לקריאה בלבד}
translate V QuickFindReasonNoGame {לא נטען משחק}
translate V QuickFindReasonEmptyDb {מסד נתונים ריק}
translate V QuickFindReasonUnavailable {לא זמין}

translate V LichessOpenExplore {ליצ'ס OpenExplore}
translate V LichessTitle {ליצ'ס פתיחת סייר}
translate V LichessApiTokenReq {אסימון API של Lichess (נדרש):}
translate V LichessDatabase {מסד נתונים:}
translate V LichessMasters {מאסטרים}
translate V LichessGames {משחקי ליצ'ס}
translate V LichessPlayer {נַגָן}
translate V LichessNumMoves {מספר מהלכים:}
translate V LichessTopGames {משחקים מובילים:}
translate V LichessRecentGames {משחקים אחרונים:}
translate V LichessSinceYear {מאז שנה:}
translate V LichessUntilYear {עד שנה:}
translate V LichessSinceMonth {מאז (YYYY-MM):}
translate V LichessUntilMonth {עד (YYYY-MM):}
translate V LichessTimeControls {בקרות זמן}
translate V LichessRatingGroups {קבוצות דירוג}
translate V LichessPlayerName {שם משתמש של שחקן:}
translate V LichessPlayerColor {צבע שחקן:}
translate V LichessWhite {לָבָן}
translate V LichessBlack {שָׁחוֹר}
translate V LichessGameModes {מצבי משחק}
translate V LichessRated {מדורג}
translate V LichessCasual {אַגָבִי}
translate V LichessTokenRequired {נדרש אסימון API של Lichess.\n\nנכון למרץ 2026, Lichess דורש אסימון API כדי לגשת ל-Opening Explorer. אנא הזן את האסימון שלך בשדה "אסימון API של Lichess" למעלה.\n\nתוכל ליצור אסימון בכתובת: https://lichess.org/account/oauth/token}
translate V LichessPlayerRequired {אנא הזן שם משתמש של Lichess עבור מסד הנתונים של הנגן.}
translate V LichessQuerying {שאילתה של Lichess פותח את סייר...}
translate V LichessFailedQuery {השאילתה של Lichess Opening Explorer נכשלה:\n%s}
translate V LichessPositionNotFound {המיקום לא נמצא במסד הנתונים של %s.\n\nה-API החזיר:\n%s}
translate V LichessResultsTitle {Lichess פתיחת סייר - %s מסד נתונים}
translate V LichessSummaryInfo {סה"כ: %s משחקים |  זכיות לבנים: %s (%s%%) |  הגרלות: %s (%s%%) |  זכיות שחורות: %s (%s%%)}
translate V LichessNoGamesFound {לא נמצאו משחקים לעמדה זו.}
translate V LichessMoves {מהלכים:}
translate V LichessColMove {מַהֲלָך}
translate V LichessColWhite {לָבָן}
translate V LichessColDraws {ציור}
translate V LichessColBlack {שָׁחוֹר}
translate V LichessColTotal {סַך הַכֹּל}
translate V LichessColWinPct {לְנַצֵחַ%}
translate V LichessColAvgRating {דירוג ממוצע}
translate V LichessColECO {ECO}
translate V LichessColOpening {פְּתִיחָה}
translate V LichessTopGamesTitle {משחקים מובילים:}
translate V LichessRecentGamesTitle {משחקים אחרונים:}
translate V LichessColWinner {זוֹכֵה}
translate V LichessColWhiteRating {W.Rating}
translate V LichessColBlackRating {דירוג B}
translate V LichessColDate {תַאֲרִיך}
translate V LichessLoadGameConfirm {לטעון את המשחק %s לעומת %s (מזהה: %s) לבסיס הקליפ?}
translate V LichessLoadGameTitle {טען משחק}
translate V LichessFetchGameFailed {אחזור המשחק %s:\n%s נכשל}
translate V LichessGameNotFound {המשחק %s לא נמצא ב-Lichess.}
translate V LichessImportFailed {ייבוא ​​המשחק נכשל:\n%s}
translate V LichessGameLoaded {המשחק נטען ל-clipbase בהצלחה.}

# Lichess Puzzles
translate V LichessPuzzlesTitle {פאזלים של ליצ'ס}
translate V LichessPuzzlesDailyTitle {פאזל יומי}
translate V LichessPuzzlesQuerying {מחפש חידות של ליצ'ס...}
translate V LichessPuzzlesFailed {השאילתה של חידות Lichess נכשלה:\n%s}
translate V LichessPuzzlesParseError {ניתוח נתוני פאזל נכשל}
translate V LichessPuzzlesLoadError {טעינת עמדת הפאזל נכשלה}
translate V LichessPuzzlesSolve {תורך! מצא את המהלך הטוב ביותר.}
translate V LichessPuzzlesCorrect {מהלך טוב!}
translate V LichessPuzzlesWrong {זה לא המהלך - נסה משהו אחר.}
translate V LichessPuzzlesBestMove {המהלך הכי טוב!  לְהַמשִׁיך לָלֶכֶת...}
translate V LichessPuzzlesSolved {חידה נפתרה! מזל טוב!}
translate V LichessPuzzlesPlaying {פותרים חידה...}
translate V LichessPuzzlesStop {לְהַפְסִיק}
translate V LichessPuzzlesNew {פאזל חדש}
translate V LichessPuzzlesHint {קבלו רמז}
translate V LichessPuzzlesViewSolution {צפה בפתרון}
translate V LichessPuzzlesHintMsg {תסתכל על היצירה ב-%s.}
translate V LichessPuzzlesSolutionMsg {פתרון:\n%s}
translate V LichessPuzzlesDifficulty {קוֹשִׁי:}
translate V LichessPuzzlesDiffEasiest {קלה ביותר}
translate V LichessPuzzlesDiffEasier {קלה מאוד}
translate V LichessPuzzlesDiffNormal {רגילה}
translate V LichessPuzzlesDiffHarder {קשה מאוד}
translate V LichessPuzzlesDiffHardest {קשה ביותר}
translate V LichessPuzzlesColor {שחק בתור:}
translate V LichessPuzzlesNextColor {צבע הפאזל הבא:}
translate V LichessPuzzlesSideToMove {צד לזוז}
translate V LichessPuzzlesSolvedTitle {חידה נפתרה!}
translate V LichessPuzzlesTheme {נוֹשֵׂא:}
translate V LichessPuzzlesMix {תערובת בריאה}
translate V LichessPuzzlesId {מזהה פאזל}
translate V LichessPuzzlesPlays {מחזות}
translate V LichessPuzzlesThemes {ערכות נושא}
translate V LichessPuzzlesPerf {סוּג}
translate V LichessPuzzlesClock {שָׁעוֹן}
translate V LichessPuzzlesRated {מדורג}
translate V LichessPuzzlesGame {מִשְׂחָק}
translate V LichessPuzzlesNoNew {לא נמצאו פאזלים חדשים עבור ההגדרות האלה.\n\nנסה לשנות את הנושא, הקושי או צבע הפאזל.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate V ObuilderTitle {פתיחת Builder}
translate V ObuilderIntro {מוסיף למשחק הפתוח, מעמדת הלוח, את הקווים החיוניים ללימוד. מאגר משחקים נותן את המהלכים: שלך הם אלה ששחקנים חזקים בוחרים, של היריב אלה שאתה צפוי לפגוש. הערכות המנוע של ענן Lichess בודקות אותן ושפוטות היכן מסתיימת כל שורה. המהלכים כבר במשחק נשארים.}
translate V ObuilderRepertoire {רֶפֶּרטוּאָר}
translate V ObuilderLevel {כיסוי}
translate V ObuilderLevelTip {כמה מהתשובות של היריב מכסה הקובץ. זה לא בוחר את המהלכים שלך: אלו הממוצע של היריבים שלך והסגנון כן. הכנה מהירה: כמה שורות להסתכל עליהם לפני משחק. מועדון: התשובות נפגשו לרוב. טורניר: קובץ ללמוד ולשחק ממנו. אנציקלופדית: גם התשובות הנדירות. כל בחירה ממלאת את השדות המתקדם.}
translate V ObuilderLevelDesc_quick {רק התשובות הראשיות, להסתכל עליהן לפני משחק: עד %s שורות, %s נע לעומק}
translate V ObuilderLevelDesc_club {התשובות שתפגשו בתדירות הגבוהה ביותר: עד %s שורות, %s נע לעומק}
translate V ObuilderLevelDesc_tournament {גם התשובות הפחות נפוצות, כך שמעט יריבים יכולים להפתיע אותך: עד %s שורות, %s נע עמוק}
translate V ObuilderLevelDesc_encyclopedic {כמעט כל מה שמושמע, גם תשובות נדירות: עד %s שורות, %s נע עמוק}
translate V ObuilderLevel_quick {הכנה מהירה}
translate V ObuilderLevel_club {מוֹעֲדוֹן}
translate V ObuilderLevel_tournament {טוּרנִיר}
translate V ObuilderLevel_encyclopedic {אנציקלופדית}
translate V ObuilderCustom {מִנְהָג}
translate V ObuilderOppElo {אלו ממוצע של היריבים שלך}
translate V ObuilderOppEloHelp {האם תפגשו גם שחקנים חזקים יותר? הרם את הכיסוי, לא את האל.}
translate V ObuilderOppEloTip {הדירוג הממוצע של היריבים שאתה מצפה להם: עבור אירוע אחד, של אותו אירוע; אחרת זה של היריבים של השנה האחרונה שלך. זה מחליט על שני הצדדים. התשובות שלהם נשקללות על המשחקים האחרונים של היריבים בטווח של 200 נקודות ממנו; ככל שפחות אלה, כך מסד הנתונים כולו נחשב יותר. המהלכים שלך הם אלו שנבחרו על ידי שחקנים בדירוג הזה לפחות (מ-2400 ומעלה: של לפחות 2400, מעל זה המשחקים מעטים מדי). הקובץ מחזיק גם נגד יריבים חזקים יותר: הם עוזבים אותו בתדירות נמוכה יותר מאשר יריבים ממוצעים. 0 = כל יריב.}
translate V ObuilderStyle {סגנון המהלכים שלך}
translate V ObuilderStyle_main {קווים ראשיים}
translate V ObuilderStyleDesc_main {המהלכים ששחקנים חזקים משחקים הכי הרבה}
translate V ObuilderStyleTip_main {בכל אחד מהמהלכים שלך, זה ששיחק הכי הרבה במשחקים שבהם הצד שלך מדורג לפחות אלו של היריבים שלך (מתקדם: מינימום אלו למהלכים שלי).}
translate V ObuilderStyle_trending {מגמות}
translate V ObuilderStyleDesc_trending {איזה שחקנים חזקים הכי בוחרים בשנים האחרונות}
translate V ObuilderStyleTip_trending {המהלך עם הנתח הגבוה ביותר מבין משחקי השחקנים החזקים של השנים האחרונות (מתקדם: השנים האחרונות).}
translate V ObuilderStyle_sidelines {קווי צד}
translate V ObuilderStyleDesc_sidelines {פחות משוחק אבל מהלכים קוליים: הם מפתיעים את היריב}
translate V ObuilderStyleTip_sidelines {מהלך עם 2-15% מהמשחקים שהוא טוב לפחות כמו המהלך הראשי: לפי הערכת הענן (בטווח של 0.3 מהטובים ביותר) כשיש אחד, אחר ירוק או ! /!? מהלך ספר, אחרת ציון מתוקן למספר המשחקים וביצועים גבוהים.}
translate V ObuilderStyle_sharp {חַד}
translate V ObuilderStyleDesc_sharp {עמדות מורכבות ותוצאות מכריעות}
translate V ObuilderStyleTip_sharp {מעט תיקו וציון של 45% לפחות; מלכים המוצבים על כנפיים מנוגדות נחשבים לטובתו.}
translate V ObuilderStyle_gambits {גמביטים}
translate V ObuilderStyleDesc_gambits {חומר שניתן ליוזמה ופיתוח}
translate V ObuilderStyleTip_gambits {לאורך ההמשך המשוחק ביותר הצד שלך הוא לפחות פיון למטה תוך כמה מהלכים למחצה; הוא עדיין חייב לקבל ציון של לפחות 42%, ועם הערכת הענן, לא להיות גרוע יותר מ-0.7 בערך.}
translate V ObuilderStyle_solid {מוּצָק}
translate V ObuilderStyleDesc_solid {עמדות שקטות, חילופים ומעט סיכון}
translate V ObuilderStyleTip_solid {תוצאות תיקו רבות, ציון של לפחות 48% וחתיכות שהוחלפו תוך כמה מהלכים למחצה.}
translate V ObuilderStyleFallback {בעמדות %s הסגנון לא מצא מהלך: שם נעשה שימוש בקווים ראשיים.}
translate V ObuilderSources {מקורות}
translate V ObuilderDatabase {מאגר מידע}
translate V ObuilderDatabaseTip {המשחקים מהם מגיעות הסטטיסטיקה. מסד הנתונים של חלון עץ פתוח נבחר תחילה.}
translate V ObuilderDatabaseHelp {חיוני: כל מהלך ואחוז מגיעים מהמשחקים שלו. כמה שיותר גדול ועדכני יותר, יותר טוב.}
translate V ObuilderBook {סֵפֶר}
translate V ObuilderBookTip {ספר OpenBook עשיר (.obr) שופט את המהלכים: אדום ו-? /?! אלה לעולם לא נבחרו, ירוק ו! /!? אלה נחשבים כסאונד עבור Sidelines. כל ספר, גם Polyglot (.bin), נותן את המהלך האחרון שלך בשורה שבה למסד הנתונים אין משחקים.}
translate V ObuilderNoBook {אין ספר}
translate V ObuilderOtherBook {אַחֵר...}
translate V ObuilderNoBookHint {המשחקים והערכת הענן מחליטים לבד. Best הוא ספר ChessBase .ctg, המסמן מהלכים טובים ורעים (כלים: המרת CTG ל-OBR); בלי אחד, Elo2400.bin מגיע עם התוכנית.}
translate V ObuilderObrHint {המהלכים שהוא מסמן כרעים לעולם אינם נבחרים, אלו שהוא מסמן כטובים נחשבים כשולי צלילים.}
translate V ObuilderBinHint {מסתיימת שורה שבה למסד הנתונים אין משחקים: Elo2400.bin עם מה ששחקנים מעל 2400 בחרו. Best הוא ספר ChessBase .ctg, המסמן גם מהלכים טובים ורעים: כלים: המרת CTG ל-OBR.}
translate V ObuilderBookMove {סֵפֶר}
translate V ObuilderCloudEval {Lichess הערכת ענן}
translate V ObuilderCloudEvalHelp {חוות דעת של מנוע על Sidelines, Gambits וסוף כל שורה. העמדות (FEN) נשלחות אל lichess.org.}
translate V ObuilderCloudEvalTip {חינם וללא חשבון. משמש לאיכות של Sidelines ו-Gambits, סמל הערכה בסוף כל שורה, והצעד האחרון שלך שבו במסד הנתונים אין משחקים. לעתים קרובות חסרות עמדות עמוקות; ללא רשת הקובץ נבנה בכל מקרה.}
translate V ObuilderEvalDown {Lichess לא ענה: הקובץ נבנה ללא הערכת הענן.}
translate V ObuilderEvalMove {הערכת ענן}
translate V ObuilderReplyStats {כתוב באיזו תדירות כל תשובה מושמעת}
translate V ObuilderReplyStatsHelp {רק כאשר ליריב יש יותר מתשובה אחת, למשל: 3.Bc4 {Nf6 52%, Bc5 43% (52919 משחקים)}}
translate V ObuilderReplyStatsTip {הערה לפני התשובות אומרת לך במבט חטוף באיזו תדירות כל אחד מהם מושמע. המספרים הם אלה של מסד הנתונים כולו ביום הבנייה, כמו בחלון העץ; הסדר הוא זה של השורות, ראשית התשובות שסביר להניח שהיום מיריבים שלך (ראה את ה-Elo שלהם): אחד שעקף תשובה ששיחקה יותר בעבר אומר "לאחרונה לפניה". כבה את זה עבור סימון נקי יותר, למשל אם הקובץ ייכנס למסכה.}
translate V ObuilderAdvanced {מִתקַדֵם}
translate V ObuilderOpt_pCutoff {סף הסתברות}
translate V ObuilderOptHelp_pCutoff {תשובת יריב נכללת רק אם לפחות חלק זה של המשחקים מעמדת ההתחלה מגיע אליו. תחתון = קובץ גדול יותר.}
translate V ObuilderOptTip_pCutoff {המניה סופרת רק את הבחירות של היריב: המהלכים שלך לא מפחיתים אותה. הערך של הכנה מהירה נותן כמה שורות קצרות, טורניר הוא קובץ של שחקן בטורניר.}
translate V ObuilderOpt_minGames {מינימום משחקים}
translate V ObuilderOptHelp_minGames {תשובה ששיחקה בפחות משחקים לא נכנסת: מעט מדי מכדי להבחין בין הרגל למקרה.}
translate V ObuilderOptTip_minGames {נספר בכל מסד הנתונים של הפניות. התגובה המשוחקת ביותר היא היוצא מן הכלל: הקו ממשיך איתה עד למינימום המשחקים עבור המהלכים שלך.}
translate V ObuilderOpt_minGamesMine {מינימום משחקים למהלכים שלך}
translate V ObuilderOptHelp_minGamesMine {אחד המהלכים שלך הוא מועמד רק אם שחקנים חזקים שיחקו בו לפחות כמה פעמים. עם פחות משחקים קו עוצר.}
translate V ObuilderOptTip_minGamesMine {אם שום מהלך לא מגיע אליו בין משחקי השחקנים החזקים, נעשה שימוש בכל משחקי המאגר.}
translate V ObuilderOpt_maxPly {עומק מקסימלי}
translate V ObuilderOptHelp_maxPly {חצי נע מעבר לעמדת ההתחלה.}
translate V ObuilderOptTip_maxPly {קו שעוצר בתור שלך עדיין מקבל את המהלך שלך בסוף.}
translate V ObuilderOpt_maxLines {מקסימום קווים}
translate V ObuilderOptHelp_maxLines {מגבלה על מספר השורות: הסבירות ביותר נשמרות.}
translate V ObuilderOptTip_maxLines {הקווים גדלים מהמיקום הסביר ביותר תחילה, כך שהכובע חותך את הנדירים ביותר באשר הם.}
translate V ObuilderOpt_maxReplies {תשובות לכל תפקיד}
translate V ObuilderOptHelp_maxReplies {כמה יריב עונה לכל היותר לכל עמדה.}
translate V ObuilderOptTip_maxReplies {התשובות המושמעות ביותר מגיעות קודם.}
translate V ObuilderOpt_myAlternatives {האלטרנטיבות שלך}
translate V ObuilderOptHelp_myAlternatives {בחירות שניות לצד שלך, ליד המהלך הראשי שלך.}
translate V ObuilderOptTip_myAlternatives {0 = מהלך אחד בלבד. חלופה מתחילה בהסתברות שלה כפול המשקל למטה, כך שהקווים שלה קצרים יותר.}
translate V ObuilderOpt_altFactor {משקל החלופות}
translate V ObuilderOptHelp_altFactor {בין 0 ל-1: ככל שנמוך יותר, הקווים של הבחירה השנייה קצרים יותר.}
translate V ObuilderOptTip_altFactor {ההסתברות של חלופה היא ההסתברות של העמדה כפול משקל זה.}
translate V ObuilderOpt_theoryElo {מינימום אלו למהלכים שלי}
translate V ObuilderOptHelp_theoryElo {המהלכים שלך נבחרים מהמשחקים של שחקנים שדורגו לפחות זה. 0 = אלו של היריבים שלך.}
translate V ObuilderOptTip_theoryElo {עם 0 הוא עוקב אחר הממוצע של האל של היריבים שלך, עד 2400. כתוב מספר כדי ללמוד משחקנים חזקים יותר מאלה שאתה פוגש.}
translate V ObuilderOpt_trendYears {השנים האחרונות}
translate V ObuilderOptHelp_trendYears {כמה שנים האחרונות נחשבות עדכניות, עבור תשובות היריב ועבור סגנון המגמה.}
translate V ObuilderOptTip_trendYears {נספר לאחור מהשנה הנוכחית. אופנות משתנות: תשובה נפוצה לפני עשרים שנה אולי בקושי תתקבל היום.}
translate V ObuilderOpt_modelGames {משחקי מודל}
translate V ObuilderOptHelp_modelGames {מסיים כל שורה במשחק ללמוד ממנו, ניצחה לצידך (תיקו שבו שום ניצחון לא שווה הרבה).}
translate V ObuilderOptTip_modelGames {מועדפים שחקנים חזקים, מעל הכל בצד שלך ונגד יריב לא הרבה יותר חלש, והשנים האחרונות. משחק אבוד לעולם לא מוצג.}
translate V ObuilderOpt_extendMain {המשך קווים}
translate V ObuilderOptHelp_extendMain {מתחת לסף ממשיכה שורה עם התגובה המושמעת ביותר במקום לעצור.}
translate V ObuilderOpt_extendFloor {עד כמה התורים ממשיכים}
translate V ObuilderOptHelp_extendFloor {קו ממשיך מתחת לסף בעוד שההסתברות שלו היא לפחות חלק זה של הסף.}
translate V ObuilderOptTip_extendFloor {קווים נדירים מתחילים קרוב יותר אליו ומסתיימים מוקדם יותר מהראשיים. גבוה יותר = קווים קצרים יותר; 0 = עד לעומק המרבי.}
translate V ObuilderOptTip_extendMain {לאחר מכן הסף מחליט היכן מסתעף הקובץ; הקווים נמשכים לזמן מה, ככל שהם סבירים יותר.}
translate V ObuilderCriticals {הוסף תשובות נדירות אך מסוכנות}
translate V ObuilderCriticalsHelp {לוכדת, תנועות התשובה הטבעית שלך לא מטפלת, טעויות להעניש: שורה קצרה, מסומנת "טריקי" או "טעות"}
translate V ObuilderCriticalsTip {מלכודת (מי שמשחק בה ניקוד מעל הדירוג שלו), תשובה שבה התשובה הטבעית שלך נכשלת, תשובה עם תשובה אחת טובה בלבד, או טעות ששווה להעניש (ניצחון מהיר, לא ברור, או עמדה חדה). שני האחרונים צריכים את הערכת הענן.}
translate V ObuilderCritTrap {מסובך: השחקנים שלה קולעים %s אלו מעל הדירוג שלהם}
translate V ObuilderCritNatural {מסובך: הציונים הטבעיים של %s %s%%, %s %s%%}
translate V ObuilderCritOnly {מסובך: רק %s מחזיק}
translate V ObuilderCritError {טעות: להעניש אותו (%s)}
translate V ObuilderRareLevel {נדיר ברמה שלך: %s%% מהמשחקים האחרונים ב-%s-%s, %s%% מכל המשחקים}
translate V ObuilderRareNow {כעת נדיר: %s%% מהמשחקים האחרונים, %s%% מכל המשחקים}
translate V ObuilderStyled {סגנון: %s}
translate V ObuilderRefMain {שורות עיקריות: %s%%, %s משחקים}
translate V ObuilderRefBest {המנוע הטוב ביותר: %s, %s לפני המהלך הבא בעומק %s}
translate V ObuilderRefOtb {הטוב ביותר על הלוח: ניקוד %s%% יותר ממה שצפוי הרייטינג של השחקנים, בהשוואה למהלכים האחרים (%s משחקים)}
translate V ObuilderBuild {לִבנוֹת}
translate V ObuilderSearching {חיפוש במסד הנתונים...}
translate V ObuilderProgress {מיקומים: %s, שורות: %s}
translate V ObuilderCancelled {בוטל: שום דבר לא התווסף למשחק}
translate V ObuilderMoved {הלוח השתנה במהלך הבנייה: שום דבר לא התווסף למשחק}
translate V ObuilderSummary {עכשיו במשחק: %s שורות, %s מהלכים, %s חצי מהלכים עמוקים}
translate V ObuilderFromStart {מעמדת המוצא}
translate V ObuilderGames {%s משחקים}
translate V ObuilderAhead {לאחרונה לפני %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate V WoodpeckerTitle {שיטת נקר}
translate V WoodpeckerColName {מַעֲרֶכֶת}
translate V WoodpeckerColExercises {תרגילים}
translate V WoodpeckerColCycle {מַחזוֹר}
translate V WoodpeckerColProgress {המחזור הזה}
translate V WoodpeckerColLast {מפגש אחרון}
translate V WoodpeckerColDays {ימים}
translate V WoodpeckerColTime {פתרון זמן}
translate V WoodpeckerColResults {נפתר/נכשל}
translate V WoodpeckerColPct {צִיוּן}
translate V WoodpeckerColDate {תַאֲרִיך}
translate V WoodpeckerColDuration {מֶשֶׁך}
translate V WoodpeckerColPoints {נקודות}
translate V WoodpeckerNew {סט חדש...}
translate V WoodpeckerOpenDatabase {פתח את מסד הנתונים של פאזלים}
translate V WoodpeckerTrain {רַכֶּבֶת}
translate V WoodpeckerEvaluate {לְהַעֲרִיך...}
translate V WoodpeckerStats {סטָטִיסטִיקָה}
translate V WoodpeckerDelete {לִמְחוֹק}
translate V WoodpeckerContinue {המשך (Enter)}
translate V WoodpeckerSessionOptions {מוֹשָׁב}
translate V WoodpeckerAutoPause {הפסקה לאחר כל תרגיל}
translate V WoodpeckerNoIdlePause {אל תשהה כשלא פעיל (השעון ממשיך לרוץ)}
translate V WoodpeckerPausedAfter {הושהה לאחר התרגיל. עברו על הפתרון, ואז הקש על המשך (Enter).}
translate V WoodpeckerPause {הַפסָקָה}
translate V WoodpeckerResume {קוֹרוֹת חַיִים}
translate V WoodpeckerEnd {סיום הפגישה}
translate V WoodpeckerNoSets {עדיין אין הגדרה: לחץ על קבוצה חדשה כדי להתחיל עם הפאזלים הכלולים ב-Scid, כדי להוריד עוד מ-Lichess, או כדי להשתמש בספר PGN.}
translate V WoodpeckerUnrated {%d מתוך %d תרגילים אין ! /!! ציונים: הערך את הסט כדי להרוויח את הבונוסים האלה (גם למפגשים קודמים יש ניקוד).}
translate V WoodpeckerCycleOver {מחזור %d הושלם. מנוחה עד %s, ואז מתחיל המחזור הבא, עם חצי מהימים.}
translate V WoodpeckerCycleLine {מחזור %d: %d/%d בוצע, %d ימים מתוכננים, דדליין %s.}
translate V WoodpeckerQuotaLine {היום: %d מתוך %d תרגילים.}
translate V WoodpeckerQuotaRaised {אתה קצת בפיגור: היעד של היום הוא %d במקום %d.}
translate V WoodpeckerDeadlineMoved {לאחר ההפסקה הדדליין עבר %d ימים, ל %s; היעד היומי הוא %d.}
translate V WoodpeckerOverStretch {המחזור הגיע פי שניים מאורכו המתוכנן: המועד האחרון נשאר ב-%s והיעד היומי הוא %d.}
translate V WoodpeckerDeleteAsk {האם למחוק את הסט "%s" עם מסד הנתונים והסטטיסטיקות שלו?}
translate V WoodpeckerNewTitle {סט נקר חדש}
translate V WoodpeckerName {שֵׁם}
translate V WoodpeckerFromLichess {חידות מ-Lichess}
translate V WoodpeckerFromPuzzles {פאזלים הכלולים עם Scid (פאזלים מדורגים Lichess)}
translate V WoodpeckerAdvanced {מִתקַדֵם}
translate V WoodpeckerUseLichess {קבל פאזלים מ-Lichess במקום הסטים הכלולים}
translate V WoodpeckerPicking {בחירת החידות...}
translate V WoodpeckerShortAsk {רק %d מהפאזלים %d שהתבקשו נותרו ברמה שלך מבין אלה הכלולים ב-Scid.

להוריד את %d האחרים מ-Lichess?

לא: הסט נוצר עם הפאזלים שנמצאו.}
translate V WoodpeckerNoPuzzles {לא נשאר פאזל עבור הרמה, הנושא והצד הזה.}
translate V WoodpeckerCount {תרגילים}
translate V WoodpeckerDifficulty {קוֹשִׁי}
translate V WoodpeckerTheme {נוֹשֵׂא}
translate V WoodpeckerThemeMix {מעורב (מומלץ)}
translate V WoodpeckerColor {צַד}
translate V WoodpeckerColor_both {שְׁנֵיהֶם}
translate V WoodpeckerColor_white {לָבָן}
translate V WoodpeckerColor_black {שָׁחוֹר}
translate V WoodpeckerToken {Lichess אסימון}
translate V WoodpeckerFromFile {מסד נתונים PGN או Scid (למשל ספר)}
translate V WoodpeckerFileHelp {כל משחק שמתחיל מעמדת הגדרה הופך לתרגיל: הקו העיקרי שלו הוא הפתרון, מתעלמים מהווריאציות. של המחבר! ו!! נשמרים.}
translate V WoodpeckerDays1 {מחזור ראשון (ימים)}
translate V WoodpeckerRestDays {מנוחה בין מחזורים (ימים)}
translate V WoodpeckerDaysHelp {כל מחזור מאוחר יותר מקבל מחצית מהימים מקודמו: המטרה היא להפחית בחצי את זמן הפתרון בכל מחזור.}
translate V WoodpeckerLoad {בערך %d תרגילים ביום במשך %d ימים.}
translate V WoodpeckerLoadOneDay {כל התרגילים %d ביום אחד.}
translate V WoodpeckerLoadLeft {בערך %d תרגילים ביום למשך הימים %d שנותרו.}
translate V WoodpeckerCircle {מעגל פנימי...}
translate V WoodpeckerCircleTitle {מעגל פנימי}
translate V WoodpeckerCircleIntro {אין מספיק זמן לכל הסט? שמור רק על התרגילים הראשונים שלו: הם הופכים למחזור שלך, כדי לחזור על כך לעתים קרובות ככל שתרצה, עם ימי המנוחה והסטטיסטיקה הרגילים. שום דבר לא נמחק: התרגילים האחרים ממתינים עד שתחליטו מה לעשות איתם.}
translate V WoodpeckerCircleSize {תרגילים במעגל}
translate V WoodpeckerCircleOf {מתוך %d}
translate V WoodpeckerCircleDaysLeft {נותרו ימים במחזור %d}
translate V WoodpeckerCircleDaysNext {ימים למחזור %d}
translate V WoodpeckerCircleRest {שאר התרגילים %d:}
translate V WoodpeckerCircleKeep {השאר אותם נעולים בסט הזה}
translate V WoodpeckerCircleMove {העבר אותם לסט חדש עכשיו}
translate V WoodpeckerCircleGive {החזר אותם לחידות הכלולים}
translate V WoodpeckerCircleKeepHelp {מוּמלָץ. הם נשארים בסט עם שלהם! ו!! ונשארים מחוץ למחזורים. פתח אותם מאוחר יותר עם מעגל פנימי...: אז הם באים אחרי המעגל.}
translate V WoodpeckerCircleMoveHelp {הם הופכים לסט משלהם, מאומנים לפי לוח הזמנים שלו; סט זה שומר רק על המעגל.}
translate V WoodpeckerCircleGiveHelp {הם עוזבים את הסט הזה לתמיד, וסט חדש יכול לצייר אותם שוב. הסטטיסטיקה שלך עליהם נשארת.}
translate V WoodpeckerCircleOpenNow {מחזור זה מסיים את המעגל, ואז ממשיך עם %d התרגילים שנפתחו. כל מחזור מאוחר יותר שומר על הסדר הזה: תחילה המעגל, ואז האחרים.}
translate V WoodpeckerCircleOpenNext {ממחזור %d בכל מחזור יש את כל התרגילים %d: תחילה המעגל, ואז הפתוחים.}
translate V WoodpeckerCircleNewName {שם הסט החדש}
translate V WoodpeckerCircleStart {התחל את המעגל}
translate V WoodpeckerCircleState {הסט הזה מאמן מעגל פנימי: התרגילים הראשונים של %d. %d האחרים נעולים. מה צריך לקרות להם?}
translate V WoodpeckerCircleOpenHere {פתח אותם בסט הזה, אחרי העיגול}
translate V WoodpeckerCircleOpenMove {העבר אותם לסט חדש}
translate V WoodpeckerCircleOpenGive {החזר אותם לחידות הכלולים}
translate V WoodpeckerCircleOpen {לִפְתוֹחַ}
translate V WoodpeckerCircleGiveAsk {האם להחזיר %d תרגילים לחידות הכלולים? הם עוזבים את הסט הזה לתמיד (הסטטיסטיקה שלך נשארת), וקבוצה חדשה יכולה למשוך אותם שוב.}
translate V WoodpeckerCirclePart {%s, חלק 2}
translate V WoodpeckerCircleNote {מעגל פנימי: אתה מאמן את התרגילים הראשונים %d; %d נוספים נעולים (עיגול פנימי... כדי לפתוח אותם).}
translate V WoodpeckerCircleNone {במחזור הזה יש מעט מדי תרגילים למעגל פנימי.}
translate V WoodpeckerCircleMoved {%d תרגילים הועברו לסט החדש "%s.}
translate V WoodpeckerDanger {אזור סכנה}
translate V WoodpeckerReset {אפס סטטיסטיקה...}
translate V WoodpeckerResetTitle {אפס סטטיסטיקה}
translate V WoodpeckerResetAsk {להתחיל שוב את "%s" ממחזור 1, כאילו הוא חדש?

הנתונים הסטטיסטיים שלך עד כה (%d תרגילים ששיחקו) מאוחסנים בתיקיית הסט, לא נמחקים: "שחזר סטטיסטיקה" מחזיר אותם. התרגילים ושלהם! ו!! להישאר כמו שהם. מעגל פנימי מוסר, כך שהמחזור הוא שוב כל הסט.}
translate V WoodpeckerResetDo {אִתחוּל}
translate V WoodpeckerRestore {שחזר נתונים סטטיסטיים של %s...}
translate V WoodpeckerRestoreAsk {להחזיר את הסטטיסטיקה שהונחה בצד על %s?}
translate V WoodpeckerRestoreSwap {התרגילים הנוכחיים (%d ששיחקו) מונחים בצד במקומם, כדי שתוכל לעבור חזרה.}
translate V WoodpeckerCreate {לִיצוֹר}
translate V WoodpeckerBadNumber {מספר לא חוקי: %s}
translate V WoodpeckerNoDifficulty {בחרו לפחות קושי אחד ומספר תרגילים.}
translate V WoodpeckerDownloading {מוריד פאזלים מ-Lichess...}
translate V WoodpeckerBuilding {בניית מסד הנתונים של הסט...}
translate V WoodpeckerCreateFailed {לא ניתן ליצור את הסט:
%s}
translate V WoodpeckerCreated {סט נוצר: %d תרגילים.}
translate V WoodpeckerFewer {Lichess נתן %d מהחידות %d שביקשו.}
translate V WoodpeckerNoFile {לא יכול לקרוא %s}
translate V WoodpeckerSkipped {%d משחקים דילגו (ללא עמדת הגדרה, או ללא מהלכים).}
translate V WoodpeckerMarksIncluded {המפתח זז! ו!! כבר מסומנים, אז אתה יכול להתחיל. אתה עדיין יכול להעריך את הסט עם המנוע שלך מהתפריט שלו.}
translate V WoodpeckerEvalRecommended {להעריך את זה עכשיו עם הביקורת? מומלץ בחום: זה מסמן את מהלכי המפתח! ו!!, אשר צוברים נקודות בונוס. זה לוקח בערך שניה לכל תרגיל וניתן לעשות אותו גם מאוחר יותר.}
translate V WoodpeckerLevel_easiest {הכי קל}
translate V WoodpeckerLevel_easier {קל יותר}
translate V WoodpeckerLevel_normal {נוֹרמָלִי}
translate V WoodpeckerLevel_harder {קשה יותר}
translate V WoodpeckerLevel_hardest {הכי קשה}
translate V WoodpeckerEvalBusy {הערכה כבר פועלת.}
translate V WoodpeckerSomeAnnotated {הערות כבר קיימות ב- %d שֶׁל %d תרגילים. להשלים את האחרים עם הביקורת, או להחליף הכל עם הביקורת?}
translate V WoodpeckerComplete {השלם עם הסקירה}
translate V WoodpeckerOverwrite {החלף עם הביקורת}
translate V WoodpeckerAllAnnotated {כל התרגילים %d כבר מוערים, כך שהסקירה היא אופציונלית. להחליף את סימני המחבר בסימני הביקורת?}
translate V WoodpeckerKeep {שמור את ההערות}
translate V WoodpeckerEvaluating {מעריך את הסט...}
translate V WoodpeckerEvalPhase_deep {סקירה: חיפוש הפתרונות}
translate V WoodpeckerEvalPhase_shallow {סקירה: אילו מהלכים ברורים}
translate V WoodpeckerEvalPhase_write {כתיבת הסימנים}
translate V WoodpeckerEvalDone {הערכה שנעשתה: %d תרגילים; %d מהלכים מסומנים! ו %d מסומן !!, מתוך %d מהלכים למצוא.}
translate V WoodpeckerNoEngine {לא מוגדר מנוע UCI (כלים > מנועים).}
translate V WoodpeckerEvalAsk {הערכת %d תרגילים עם המנוע הזה:}
translate V WoodpeckerOtherMode {אימון או משחק אחר הוא שימוש בלוח.}
translate V WoodpeckerDatabaseBusy {לא ניתן לקרוא את מסד הנתונים של הסט בזמן שמשחק או אימון אחר משתמשים בלוח. סיים אותו ואז נסה שוב.}
translate V WoodpeckerDatabaseUnsaved {במסד הנתונים של הסט יש שינויים שלא נשמרו. שמור או השלך אותם לפני שתמשיך.}
translate V WoodpeckerNoSlot {אין משבצת מסד נתונים פנוי עבור ההפעלה: סגור מסד נתונים ונסה שוב.
(%s)}
translate V WoodpeckerRestAsk {ימי המנוחה מסתיימים %s. התחל מחזור %d בכל מקרה?}
translate V WoodpeckerUnratedShort {%d תרגילים אינם מוערכים: שם רק השורה נחשבת.}
translate V WoodpeckerRes1 {נפתרה}
translate V WoodpeckerRes2 {נִכשָׁל}
translate V WoodpeckerPaceHead {מְמוּצָע}
translate V WoodpeckerPacePer {לכל תרגיל}
translate V WoodpeckerPaceTarget {יעד %s שניות}
translate V WoodpeckerCardStreak {פַּס}
translate V WoodpeckerCardPoints {נקודות}
translate V WoodpeckerCardDeadline {מוֹעֵד אַחֲרוֹן}
translate V WoodpeckerStreakSub {לנקות ברצף}
translate V WoodpeckerPointsSub {של האפשרי}
translate V WoodpeckerDaysLeft {ימים שנותרו}
translate V WoodpeckerExercise {תרגיל %d מתוך %d}
translate V WoodpeckerWhiteToMove {לבן לזוז}
translate V WoodpeckerBlackToMove {שחור לזוז}
translate V WoodpeckerYourMove {המהלך שלך.}
translate V WoodpeckerSolved {נפתרה!}
translate V WoodpeckerFailed {נִכשָׁל.}
translate V WoodpeckerPoints {+%s / %s}
translate V WoodpeckerNoMarks {(לא הוערך: לא ! / !! בונוס עדיין)}
translate V WoodpeckerQuotaDone {היעד של היום הושג! המשך, או סיים את הפגישה.}
translate V WoodpeckerSolutionShown {עבור על הפתרון על הלוח או על הכרטיס, ולאחר מכן הקש Enter.}
translate V WoodpeckerPaused {מושהה.}
translate V WoodpeckerAutoPaused {מושהה: אין תנועה במשך שתי דקות. הזמן מחוץ לא נחשב.}
translate V WoodpeckerSessionOver {הסשן הסתיים}
translate V WoodpeckerCycleComplete {מחזור %d הושלם!}
translate V WoodpeckerSumDate {תַאֲרִיך}
translate V WoodpeckerSumDuration {מֶשֶׁך}
translate V WoodpeckerSumExercises {תרגילים הושלמו}
translate V WoodpeckerSumPoints {%s מתוך %s נקודות}
translate V WoodpeckerSumAvg {ממוצע לתרגיל}
translate V WoodpeckerSumQuota {היעד של היום}
translate V WoodpeckerSumCompare {מול המחזור הקודם: %d מהר יותר, %d לאט יותר, %d שגיאות תוקנה, %d שגיאות חדשות.}
translate V WoodpeckerSumReview {לסקירה: תרגילים %s}
translate V WoodpeckerCyclesTitle {מחזורים}
translate V WoodpeckerSessionsTitle {הפעלות}
translate V WoodpeckerStatsNote {נקודות משתמשות בסימני ההערכה %d. מפגשים מוקדמים יותר נמדדים עם אותם סימנים, כך שהמחזורים משתווים בצורה הוגנת.}
translate V WoodpeckerNoData {עדיין אין מחזור}
translate V WoodpeckerChartLegend {עמודות: פתרון זמן מקווקו: יעד (מחזור קודם חצוי)}
translate V WoodpeckerTagline {פתור את אותה סט שוב ​​ושוב, מהר יותר בכל פעם.}
translate V WoodpeckerExit {עזוב את הפגישה}
translate V WoodpeckerMore {עוד תרגילים}
translate V WoodpeckerToday {הַיוֹם}
translate V WoodpeckerCycleShort {מחזור %d}
translate V WoodpeckerDaysPlanned {%d ימים מתוכננים}
translate V WoodpeckerExercisesShort {תרגילים}
translate V WoodpeckerDeadline {דדליין %s}
translate V WoodpeckerHidden {הפתרון יופיע כאן.}
translate V WoodpeckerSumCycle {מַחזוֹר}
translate V WoodpeckerTokenSave {שמור ובדוק}
translate V WoodpeckerTokenCreate {צור אסימון (פאזל היקף:קריאה)}
translate V WoodpeckerTokenOk {✓ אסימון עובד: %s.}
translate V WoodpeckerTokenRating {דירוג פאזל %s.}
translate V WoodpeckerTokenNoScope {האסימון הזה חסר את הפאזל: היקף לקרוא: צור אחד עם הקישור למעלה.}
translate V WoodpeckerTokenInvalid {Lichess לא מכיר את האסימון הזה.}
translate V WoodpeckerTokenUnchecked {לא ניתן היה לבדוק את האסימון (אין חיבור?). זה ישמש כמו שהוא.}
translate V WoodpeckerTokenChecking {בודק את האסימון...}
translate V WoodpeckerTokenMissing {אין אסימון? זה עובד גם, עם דירוג הפאזל שהוזן למעלה (פרופיל Lichess, פאזלים). ההורדה איטית יותר וייתכנו חידות שכבר פתרת ב-Lichess. עם אסימון זה מהיר יותר.}
translate V WoodpeckerPreset_automatic {אוטומטי (קל יותר)}
translate V WoodpeckerPreset_standard {סטנדרטי (מומלץ)}
translate V WoodpeckerPreset_challenge {מאתגר}
translate V WoodpeckerPreset_tough {קשוח (בעיקר מעל הרמה שלך)}
translate V WoodpeckerPreset_custom {מִנְהָג...}
translate V WoodpeckerPresetHelp_automatic {בעיקר טקטיקות פשוטות, לראות אותן בבת אחת: המטרה הראשונה של הספר.}
translate V WoodpeckerPresetHelp_standard {רבע קל יותר, רובם סביב הרמה שלך, כמה קשים יותר - הפרופורציה של החלקים הקלים והבינוניים של הספר.}
translate V WoodpeckerPresetHelp_challenge {סביב הרמה שלך ומעליה, לשחקנים חזקים (כמו הקטע המתקדם של הספר).}
translate V WoodpeckerPresetHelp_tough {בעיקר הרבה מעל הרמה שלך, לשחקנים חזקים שרוצים להימתח.}
translate V WoodpeckerPresetHelp_custom {בחר את הנתח של כל רמה Lichess בעצמך.}
translate V WoodpeckerPresetRating {הרמות הן יחסית לדירוג הפאזל Lichess שלך (%s).}
translate V WoodpeckerPresetNoRating {הרמות הן יחסית לדירוג הפאזל Lichess שלך.}
translate V WoodpeckerRatingAsk {דירוג הפאזל ה-Lichess שלך}
translate V WoodpeckerBadRating {הזן את דירוג הפאזל Lichess שלך (400-3200): הוא נמצא בפרופיל Lichess שלך, תחת פאזלים.}
translate V WoodpeckerPresetStated {הרמות הן יחסית לדירוג שהזנת (%s).}
translate V WoodpeckerDataDir {תיקיית הנתונים של שיטת נקר (ריקה: של Scid משלו)}
translate V WoodpeckerNoDataDir {לא ניתן למצוא את תיקיית הנתונים של נקר:\n%s\n\nהאם הכונן מחובר? התיקיה מוגדרת באפשרויות > משאבים.}
translate V WoodpeckerDataDirMove {%d ערכות נקר נמצאות בתיקיית הנתונים הקודמת:\n%s\n\nהעבר אותם לחדשה?\n%s\n\nלא: התיקיה החדשה מתחילה ריקה והסטים נשארים היכן שהם נמצאים.}
translate V WoodpeckerDataDirHasSets {תיקיית הנתונים החדשה כבר מכילה ערכות %d (מסונכרן ממחשב אחר?):\n%s\n\nScid משתמש באלו. הקבוצות של התיקיה הקודמת נשארות ב:\n%s}

# Board screenshot
menuText V ToolsScreenshot "צילום מסך של לוח" 0 \
  {שמור את מיקום הלוח הנוכחי כתמונת PNG}
translate V ScreenshotTitle {צילום מסך של לוח}
translate V ScreenshotFileType {תמונות PNG}
translate V ScreenshotOverwrite {קובץ בשם זה כבר קיים. להחליף אותו?}
translate V ScreenshotError {לא ניתן היה לשמור את צילום המסך.}
translate V ScreenshotSaved {צילום מסך לוח נשמר:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText V ToolsPublishLichessStudy "פרסם משחק נוכחי למחקר של Lichess..." 0 \
  {פרסם את המשחק הנוכחי כפרק חדש באחד ממחקרי ה-Lichess שלך}
translate V LichessStudyTitle {פרסם למחקר של Lichess}
translate V LichessStudyToPublish {לפרסום: %s (פרק אחד לכל משחק)}
translate V LichessStudyToken {אסימון ליצ'ס:}
translate V LichessStudyCreateToken {צור אסימון (מחקר:קריאה ולימוד:כתיבה)}
translate V LichessStudySearch {מחקר חיפוש:}
translate V LichessStudyChapterSettings {הגדרות פרק}
translate V LichessStudyOrientation {הִתמַצְאוּת:}
translate V LichessStudyOrientationAuto {אוֹטוֹמָטִי}
translate V LichessStudyAnalysisMode {מצב ניתוח:}
translate V LichessStudyModeNormal {ניתוח רגיל}
translate V LichessStudyModeConceal {הסתר את המהלכים הבאים}
translate V LichessStudyModePractice {תרגול עם מחשב}
translate V LichessStudyModeGamebook {שיעור אינטראקטיבי}
translate V LichessStudyCreateNew {או ליצור מחקר חדש}
translate V LichessStudyName {שֵׁם:}
translate V LichessStudyVisibility {רְאוּת:}
translate V LichessStudyVisPrivate {פְּרָטִי}
translate V LichessStudyVisUnlisted {לא רשום}
translate V LichessStudyVisPublic {פּוּמְבֵּי}
translate V LichessStudyCreateAndPublish {צור ופרסם}
translate V LichessStudyAddByLink {מחקר שאתה תורם לו (קישור):}
translate V LichessStudyUnnamed {מחקר %s}
translate V LichessStudyAddButton {לְהוֹסִיף}
translate V LichessStudyReload {טען מחדש רשימה}
translate V LichessStudyPublishButton {לְפַרְסֵם}
translate V LichessStudyPublishGames {פרסם למחקר של Lichess (%s)...}
translate V LichessStudyAddedByLink {נוסף על ידי קישור}

translate V LichessStudyNeedToken {הדבק את אסימון ה-Lichess שלך ולחץ על "שמור".}
translate V LichessStudyLoading {טוען את הלימודים...}
translate V LichessStudyAccountStatus {חשבון %s: %s מחקרים. בחר אחד ולחץ על "פרסם".}
translate V LichessStudyTokenInvalid {האסימון מכיל תווים לא חוקיים: העתק אותו שוב מ-Lichess.}
translate V LichessStudySaveTokenFirst {שמור תחילה את אסימון ה-Lichess שלך.}
translate V LichessStudyChecking {בודק את המחקר %s...}
translate V LichessStudyPickStudy {בחר תחילה מחקר מהרשימה.}
translate V LichessStudyAddLinkPrompt {הדבק את הקישור של מחקר, למשל. https://lichess.org/study/AbCd1234}
translate V LichessStudyNameLength {שם המחקר חייב להיות באורך של 2 עד 100 תווים.}
translate V LichessStudyCreating {יוצר מחקר "%s"...}
translate V LichessStudyCreateFailed {לא ניתן ליצור את המחקר "%s": %s\n\nשום דבר לא פורסם.}
translate V LichessStudyDbClosed {מסד הנתונים אינו פתוח יותר.}
translate V LichessStudyTooManyGames {בחרת %s משחקים, אבל מחקר של ליצ'ס מכיל לכל היותר %s פרקים.}
translate V LichessStudyNoGame {אין משחק על הלוח.\n\nכדי לפרסם משחקים ממסד נתונים, בחר אותם ברשימת המשחקים והשתמש בתפריט לחיצה ימנית.}
translate V LichessStudyNoUsername {לא ניתן לקרוא את שם המשתמש מהתשובה של Lichess.}
translate V LichessStudyCurlNotFound {curl לא נמצא: יש צורך לדבר עם ליצ'ס.}
translate V LichessStudyGameNotFound {המשחק %s לא נמצא במסד הנתונים.}
translate V LichessStudyCannotRead {לא יכול לקרוא את המשחק %s: %s}

translate V LichessStudyFull {המחקר מלא: מחקר של ליצ'ס מכיל לכל היותר %s פרקים.}
translate V LichessStudyNoAnswer {אין תשובה מליצ'ס: בדוק את חיבור האינטרנט שלך.}
translate V LichessStudy401 {אסימון לא חוקי או שפג תוקפו (401).}
translate V LichessStudy403 {הרשאה נדחתה (403): האסימון חסר את היקפי המחקר:קריאה/לימוד:כתיבה, או שאינך יכול לכתוב למחקר זה.}
translate V LichessStudy404 {המחקר לא נמצא (404), או שהוא פרטי ואתה לא חבר.}
translate V LichessStudy429 {יותר מדי בקשות ל-Lichess (429): המתן דקה ונסה שוב.}
translate V LichessStudyHttpError {ליצ'ס (HTTP %s): %s}
translate V LichessStudyUnexpected {תשובה לא צפויה מ-Lichess (HTTP %s). %s}
translate V LichessStudyNetworkError {שגיאת רשת: %s}

translate V LichessStudyOvfFree {"%s"יש רק %s פרקים חינם מתוך %s (המגבלה של ליצ'ס), אבל אתה רוצה לפרסם %s משחקים.}
translate V LichessStudyOvfFull {"%s" מלא: מחקר של ליצ'ס מכיל לכל היותר %s פרקים.}
translate V LichessStudyOvfQuestion {%s\n\nמה אתה רוצה לעשות?}
translate V LichessStudyOvfFirst {פרסם כאן רק את המשחקים הראשונים %s (%s לא יפורסמו)}
translate V LichessStudyOvfSplit {פרסם כאן את המשחקים הראשונים %s ואת %s האחרים במחקר חדש}
translate V LichessStudyOvfAllNew {פרסם את כל המשחקים %s במחקר חדש}
translate V LichessStudyOvfName {שם המחקר החדש:}

translate V LichessStudyCancelled {הפרסום בוטל: שום דבר לא פורסם.}
translate V LichessStudyCheckingFree {בודק פרקים בחינם ב"%s"...}
translate V LichessStudyPublishing {מפרסם %s משחקים ב-"%s"...}
translate V LichessStudyGamesNotPublished {משחקים לא פורסמו כי המחקר מלא: %s.}
translate V LichessStudyEmptyNew {המחקר החדש "%s" נוצר אך לא מכיל אף אחד מהמשחקים (%s).}
translate V LichessStudyNothingPublished {שום דבר לא פורסם.%s}
translate V LichessStudyReport {יצרה %s מתוך %s פרקים (%s).%s\n\nלפתוח את המחקר בדפדפן?}
translate V LichessStudyReportItem {%s ב-"%s"}
translate V LichessStudyNoChapters {לא נוצר פרק.%s}
translate V LichessStudyReports {דיווחי ליצ'ס: %s}

translate V About {אוֹדוֹת}
translate V AboutConfigDir {תיקיית הגדרות: %s}
translate V Back {בְּחֲזָרָה}
translate V Apply {לִפְנוֹת}
translate V Browse {לְדַפדֵף}
translate V Cancel {לְבַטֵל}
translate V Continue {לְהַמשִׁיך}
translate V Clear {בָּרוּר}
translate V Close {לִסְגוֹר}
translate V Contents {תוֹכֶן}
translate V Defaults {ברירות מחדל}
translate V InvertSearch {הפוך את החיפוש}
translate V Delete {לִמְחוֹק}
translate V Graph {גרָף}
translate V Help {עֶזרָה}
translate V Hide {לְהַסתִיר}
translate V Import {יְבוּא}
translate V Index {מַדָד}
translate V LoadGame {טען משחק}
translate V PgnOpenInViewer {פתח ב-PGN Viewer}
translate V MergeGame {משחק מיזוג}
translate V MergeVariation {מיזוג וריאציה}
translate V MergeVariationIn {מיזוג וריאציה ב}
translate V MergeGames {מיזוג משחקים}
translate V MergeIncludeVars {כלול וריאציות והערות}
translate V MergeUpToMove {עד לזוז:}
translate V MergeUnsavedGame {המשחק הפתוח, עדיין לא נשמר}
translate V MergeChooseGame {בחר את המשחק שאליו אתה מתמזג ברשימה.}
translate V MergeNothingNew {במשחק הזה כבר יש את כל המהלכים האלה.}
translate V Preview {תצוגה מקדימה}
translate V Revert {לַחֲזוֹר}
translate V Rename {שנה שם}
translate V Save {לְהַצִיל}
translate V Presets {הגדרות קבועות מראש}
translate V SavePreset {שמור קביעת חיפוש מראש}
translate V PresetName {שם מוגדר מראש:}
translate V Search {לְחַפֵּשׂ}
translate V Stop {לְהַפְסִיק}
translate V Store {חנות}
translate V Update {לְעַדְכֵּן}
translate V ChangeOrient {שנה כיוון החלון}
translate V ShowIcons {הצג אייקונים}
translate V None {אַף לֹא אֶחָד}
translate V First {רֵאשִׁית}
translate V Current {נוֹכְחִי}
translate V Last {אַחֲרוֹן}

# General messages:
translate V game {מִשְׂחָק}
translate V games {משחקים}
translate V move {מַהֲלָך}
translate V moves {מהלכים}
translate V all {כֹּל}
translate V Yes {כֵּן}
translate V No {לֹא}
translate V AreYouSure {אתה בטוח?}
translate V Both {שְׁנֵיהֶם}
translate V King {מֶלֶך}
translate V Queen {מַלכָּה}
translate V Rook {צָרִיחַ}
translate V Bishop {בִּישׁוֹף}
translate V Knight {אַבִּיר}
translate V Pawn {לְמַשְׁכֵּן}
translate V White {לָבָן}
translate V Black {שָׁחוֹר}
translate V Player {נַגָן}
translate V Rating {דֵרוּג}
translate V RatingDiff {הבדל דירוג (לבן - שחור)}
translate V AverageRating {דירוג ממוצע}
translate V Event {מִקרֶה}
translate V Site {אֲתַר}
translate V Country {מְדִינָה}
translate V IgnoreColors {התעלם מהצבעים}
translate V Date {תַאֲרִיך}
translate V EventDate {תאריך האירוע}
translate V Decade {עָשׂוֹר}
translate V Year {שָׁנָה}
translate V Month {חוֹדֶשׁ}
translate V Months {ינואר פברואר מרץ אפריל מאי יוני יולי אוגוסט ספטמבר אוקטובר נובמבר דצמבר}
translate V Days {א' שני ג' רביעי ה' ו' שבת}
translate V YearToToday {-1Y}
translate V YearToTodayTooltip {קבע תאריך משנה אחת אחורה להיום}
translate V Result {תוֹצָאָה}
translate V Round {עִגוּל}
translate V Length {מֶשֶׁך}
translate V ECOCode {קוד ECO}
translate V ECO {ECO}
translate V Deleted {נמחק}
translate V SearchResults {תוצאות חיפוש}
translate V OpeningTheDatabase {פתיחת מסד נתונים}
translate V Database {מסד נתונים}
translate V MenuDatabaseSlot {בסיס %d: %s}
translate V MenuImportIntoSlot {אל %d: %s}
translate V Filter {לְסַנֵן}
translate V noGames {אין משחקים}
translate V allGames {כל המשחקים}
translate V empty {רֵיק}
translate V clipbase {בסיס קליפ}
translate V score {צִיוּן}
translate V StartPos {עמדת התחלה}
translate V Total {סַך הַכֹּל}
translate V readonly {לקריאה בלבד}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate V DbDlBusy {אוסף משחקים כבר מיובא. אנא המתן עד שזה יסתיים.}
translate V DbDlTarget {תכניס את המשחקים ל:}
translate V DbDlNewBase {מסד נתונים חדש}
translate V DbDlNoDuplicates {משחקים שכבר יש למסד נתונים פתוח (אותם שחקנים, תאריך, תוצאה ומהלכים) מדלגים, כך שיבוא שוב מאוחר יותר מוסיף רק את המשחקים החדשים.}
translate V DbDlNewBaseTitle {תן שם למסד הנתונים החדש}
translate V DbDlBaseOpen {מסד הנתונים %s פתוח. סגור אותו, או בחר שם אחר.}
translate V DbDlConfirm {%d קבצים, %s בסך הכל, יורדו ויפרקו. כשהם לא מארזים, המשחקים צריכים פי כמה משטח דיסק פנוי בזמן שהם מיובאים. לְהַמשִׁיך?}
translate V DbDlDownloading {מוריד את %s: %s מתוך %s}
translate V DbDlDownloadingNoSize {מוריד את %s: %s}
translate V DbDlUnpacking {מפרק את %s...}
translate V DbDlFailed {לא ניתן היה להוריד את %s:
%s}
translate V DbDlUnreachable {לא ניתן היה להגיע לשרת, או שכבר אין לו את הקובץ.}
translate V DbDlIncomplete {ההורדה נעצרה לפני שהקובץ כולו הגיע.}
translate V DbDlNoDownloader {ההורדה צריכה curl, או חבילת Tcl tls.}
translate V DbDlNo7z {לפרוק קובץ .7z צריך 7-Zip (7zz, 7z או 7za) או bsdtar. התקן אחד מהם, או פרק את הקובץ בעצמך ובחר את קובץ ה-.pgn או .si5 שבתוכו.}
translate V DbDlUnpackFailed {לא ניתן היה לפרק את %s:
%s}
translate V DbDlNoGames {לא נמצאו קובץ PGN או מסד נתונים של Scid %s.}
translate V DbDlNeedPgn {הקובץ הזה הוא מסד נתונים Scid, שיכול להפוך רק למסד נתונים חדש. כדי להוסיף משחקים למסד נתונים פתוח, הורד את אחד מקבצי ה-PGN במקום זאת.}
translate V DbDlExists {%s כבר קיים. בחר שם אחר למסד הנתונים החדש.}
translate V DbDlLumbraBrowser {ניתן להוריד את Gigabase של Lumbra רק מדף האינטרנט שלו, שייפתח כעת בדפדפן שלך.}
translate V DbDlLumbraNew {למסד נתונים חדש, הורד את "Lumbra's Gigabase OTB, si5 - Scid 5.0" (או "Online"), או אחד מקבצי ה-PGN.}
translate V DbDlLumbraUpdate {כדי לעדכן את מסד הנתונים, הורד קובץ PGN כגון "OTB חלקי %d". דילוגים על משחקים שכבר יש למסד הנתונים.}
translate V DbDlLumbraThenChoose {בסיום ההורדה, תבחר את הקובץ שהורדת.}
translate V DbDlLumbraWaiting {לחץ על אישור כשההורדה תסתיים, ולאחר מכן בחר את הקובץ שהורדת.}
translate V DbDlLumbraFiles {קבצי Gigabase של Lumbra}
translate V DbDlChooseFile {בחר את קובץ Gigabase של Lumbra שהורד}
translate V DbImportTwicLatest {ייבוא ​​TWIC (האחרון)}
translate V DbImportTwicCurrentYear {ייבוא ​​TWIC (שנה נוכחית)}
translate V DbImportTwicAll {ייבוא ​​TWIC (כל הבעיות)}
translate V DbDlTwicChecking {בודק את בעיית ה-TWIC האחרונה...}
translate V DbDlTwicProgress {מוריד את TWIC #%d (%d מתוך %d)...}
translate V DbDlTwicUnpacking {פריקה ומיזוג של TWIC #%d (%d מתוך %d)...}
translate V DbDlTwicMissing {לא ניתן היה להוריד %d מתוך %d בעיות TWIC:
%s

לייבא את הבעיות שהורדו?}

# Import games (skip duplicates):
translate V ImportInto {ייבוא ​​לתוך:}
translate V ImportStripComments {הסר הערות ממשחקים מיובאים}
translate V Clipbase {בסיס קליפ}
translate V NoWritableDatabases {אין מסדי נתונים פתוחים לכתיבה. אנא פתח או צור מסד נתונים תחילה.}
translate V Imported {מְיוֹבָּא}
translate V Updated {מְעוּדכָּן}
translate V Into {לְתוֹך}
translate V Skipped {דילג}
translate V DuplicateGame {משחק משוכפל}
translate V DuplicateGames {משחקים כפולים}
translate V PgnErrorsWarnings {שגיאות/אזהרות PGN:}
translate V NoPgnErrorsWarnings {ללא שגיאות או אזהרות PGN.}
translate V NoPgnGameFound {הטקסט להדבקה אינו מכיל משחק PGN.}
translate V AddGamesConfirm {האם להוסיף %1$d משחקים למסד הנתונים "%2$s"?}
translate V NoGameSelected {לא נבחר משחק ברשימה}
translate V GameCopied {המשחק הועתק ללוח}
translate V GamesCopied {%d משחקים הועתקו ללוח}
translate V GamePasted {המשחק הודבק מהלוח}
translate V GamesPasted {%d משחקים הודבקו מהלוח}

# Standard error messages:
translate V ErrNotOpen {זה לא מסד נתונים פתוח.}
translate V ErrReadOnly {מסד נתונים זה הוא לקריאה בלבד; לא ניתן לשנות אותו.}
translate V ErrSearchInterrupted {החיפוש הופסק; התוצאות אינן שלמות.}
translate V ErrNoClockComments {לא נמצאו הערות לשעון [%clk] במשחק הזה.  הוסף זמני שעון דרך חלון ההערות (Ctrl+E) כדי להשתמש בתכונה זו.}
translate V WebInterfaceMissing {ממשק האינטרנט (scid-web) אינו חלק מהתקנה זו. הוא מגיע עם חבילות השחרור לאחר גרסה 5.1.4.88.}
translate V WebInterfaceFailed {ממשק האינטרנט לא הצליח להפעיל:}
translate V WebInterfaceOpenBases {מסדי נתונים נפתחים ב-scidCommunity פתוחים לקריאה בלבד בממשק האינטרנט. כדי לשמור משחקים מהדפדפן, סגור את מסד הנתונים כאן תחילה.\n\nמסד נתונים שנפתח בדפדפן לא ניתן לפתוח כאן עד שהממשק האינטרנטי עוצר.}
translate V WebInterfaceOpenBasesWin {לא ניתן לפתוח מסדי נתונים הפתוחים ב-scidCommunity בממשק האינטרנט. כדי להשתמש באחד בדפדפן, סגור אותו כאן תחילה.\n\nלא ניתן לפתוח כאן מסד נתונים שנפתח בדפדפן עד שהממשק האינטרנטי יפסיק.}
translate V ErrFileInUse {שגיאה: הקובץ כבר בשימוש. אנא סגור כל יישום אחר המשתמש במסד נתונים זה.}

# Drag and drop
translate V DndCannotOpenUri {לא ניתן לפתוח את URI}
translate V DndInvalidUri {URI לא חוקי}
translate V DndUriRejected {URI נדחה}
translate V DndUriRejectedDetail {מסדי נתונים של Scid (.si5, .si4, .si3), או קבצי PGN/EPD.}
translate V DndEmptyUriList {לא נמצאו קבצים ברשימת ה-URI שנשמט}
translate V DndOwnerDidntRespond {השמטה נכשלה: בעל הבחירה לא הגיב}




# Game information:
translate V twin {תְאוֹם}
translate V deleted {נמחק}
translate V comment {הֶעָרָה}
translate V hidden {מוּסתָר}
translate V LastMove {מהלך אחרון}
translate V NextMove {הַבָּא}
translate V GameStart {תחילת המשחק}
translate V LineStart {תחילת קו}
translate V GameEnd {סוף המשחק}
translate V LineEnd {סוף שורה}

# Player information:
translate V PInfoAll {תוצאות עבור <b>כל</b> המשחקים}
translate V PInfoFilter {תוצאות למשחקי <b>פילטר</b>}
translate V PInfoAgainst {תוצאות נגד}
translate V PInfoMostWhite {הפתחים הנפוצים ביותר כמו לבן}
translate V PInfoMostBlack {הפתחים הנפוצים ביותר כמו שחור}
translate V PInfoRating {היסטוריית דירוג}
translate V PInfoBio {בִּיוֹגְרַפִיָה}
translate V PInfoEditInfo {ערוך מידע}
translate V PInfoEloFile {קוֹבֶץ}

# Tablebase information:
translate V Draw {לִמְשׁוֹך}
translate V with {עִם}
translate V only {רַק}
translate V lose {לְאַבֵּד}
translate V loses {מפסיד}

# Tip of the day:
translate V Tip {עֵצָה}
translate V TipAtStartup {טיפ בהפעלה}
translate V TipConvertPGN {אתה יכול להשיג ביצועים טובים יותר על ידי המרת קבצי PGN}

# Tree window menus:
menuText V TreeFile "קוֹבֶץ" 0
menuText V TreeFileFillWithBase "מלא את המטמון בבסיס" 0 {מלא את קובץ המטמון עם כל המשחקים בבסיס הנוכחי}
menuText V TreeFileFillWithGame "מלא את המטמון במשחק" 0 {מלא את קובץ המטמון עם המשחק הנוכחי בבסיס הנוכחי}
menuText V TreeFileSetCacheSize "גודל המטמון" 0 {הגדר את גודל המטמון}
menuText V TreeFileCacheInfo "מידע מטמון" 0 {קבל מידע על השימוש במטמון}
menuText V TreeFileSave "שמור קובץ מטמון" 0 {שמור את קובץ המטמון של העץ (.stc).}
menuText V TreeFileFill "מילוי קובץ מטמון" 0 \
  {מלא את קובץ המטמון עם עמדות פתיחה נפוצות}
menuText V TreeFileBest "רשימת המשחקים הטובים ביותר" 0 {הצג את רשימת משחקי העץ הטובים ביותר}
menuText V TreeFileGraph "חלון גרף" 0 {הצג את הגרף של ענף העץ הזה}
menuText V TreeFileCopy "העתק טקסט עץ ללוח" 1 \
  {העתק את סטטיסטיקת העץ ללוח}
menuText V TreeFileClose "סגור את חלון העץ" 0 {סגור את חלון העץ}
menuText V TreeMask "מַסֵכָה" 0
menuText V TreeMaskNew "חָדָשׁ" 0 {מסכה חדשה}
menuText V TreeMaskOpen "לִפְתוֹחַ" 0 {מסיכה פתוחה}
menuText V TreeMaskOpenRecent "פתח לאחרונה" 0 {פתח את המסכה האחרונה}
menuText V TreeMaskSave "לְהַצִיל" 0 {שמור מסכה}
menuText V TreeMaskClose "לִסְגוֹר" 0 {סגור מסכה}
menuText V TreeMaskFillWithGame "מלא במשחק" 0 {מילוי מסכה במשחק}
menuText V TreeMaskFillWithBase "ממלאים בבסיס" 0 {מילוי מסכה עם כל המשחקים בבסיס}
menuText V TreeMaskInfo "מידע" 0 {הצג נתונים סטטיסטיים עבור המסכה הנוכחית}
menuText V TreeMaskDisplay "הצגת מפת מסכות" 0 {הצג נתוני מסכה בצורת עץ}
menuText V TreeMaskSearch "לְחַפֵּשׂ" 0 {חפש במסכה הנוכחית}
menuText V TreeSort "סוּג" 0
menuText V TreeSortAlpha "אָלֶף בֵּיתִי" 0
menuText V TreeSortECO "קוד ECO" 0
menuText V TreeSortFreq "תֶדֶר" 0
menuText V TreeSortScore "צִיוּן" 0
menuText V TreeOpt "אפשרויות" 0
menuText V TreeOptSlowmode "מצב איטי" 0 {מצב איטי לעדכונים (דיוק גבוה)}
menuText V TreeOptFastmode "מצב מהיר" 0 {מצב מהיר לעדכונים (ללא העברה)}
menuText V TreeOptFastAndSlowmode "מצב מהיר ואיטי" 0 {מצב מהיר ואז מצב איטי לעדכונים}
menuText V TreeOptStartStop "רענון אוטומטי" 0 {מחליף רענון אוטומטי של חלון העץ}
menuText V TreeOptLock "לִנְעוֹל" 0 {נעל/בטל את נעילת העץ למסד הנתונים הנוכחי}
menuText V TreeOptAutoLoadMask "טען אוטומטית את המסכה האחרונה" 0 \
  {פתח את המסכה האחרונה שבה נעשה שימוש באופן אוטומטי כאשר חלון עץ נפתח}
menuText V TreeOptTraining "הַדְרָכָה" 0 {הפעלה/כיבוי של מצב אימון עצים}
menuText V TreeOptDepth "הזז עומק" 0 {מספר חצאי מהלכים להצגה בעץ (1-4)}
menuText V TreeOptAutosave "שמירה אוטומטית של קובץ מטמון" 0 \
  {שמור אוטומטית את קובץ המטמון בעת סגירת חלון העץ}
menuText V TreeHelp "עֶזרָה" 0
menuText V TreeHelpTree "עזרה לעץ" 0
menuText V TreeHelpIndex "אינדקס עזרה" 0
menuText V TreeFindGames "מצא משחקים עם הערה" 0 {צור רשימה של המשחקים שבהם מהלך זה שוחק עם הערה}
translate V SaveCache {שמור מטמון}
translate V Training {הַדְרָכָה}
translate V PlayFromHere {שחק מכאן}
translate V PlayFromHereHelp {המנוע משיב כשמגיעים תחילה למגבלת הזמן או העומק. אפס אומר שאין הגבלה עבור השדה הזה.}
translate V PlayFromHereLimit {הגדר מגבלת זמן ועומק}
translate V PlayFromHereBusy {סיים קודם את הסקירה הנוכחית או סיים את המשחק.}
translate V TreeTrainingEndOfLine {הגיע סוף השורה.}
translate V TreeTrainingMoveNotInBase {המהלך הזה לא נמצא במסד הנתונים.}
translate V LockTree {לִנְעוֹל}
translate V TreeDepth {עומק עץ (חצי מהלכים):}
translate V TreeLocked {נָעוּל}
translate V TreeTimingSearch {לְחַפֵּשׂ}
translate V TreeTimingStats {סטטיסטיקות}
translate V TreeBest {טוֹב בִּיוֹתֵר}
translate V TreeBestGames {משחקי העץ הטובים ביותר}
translate V TreeFindAnyAnn {כל הערה}
translate V TreeFindStalePos {העמדה הנוכחית אינה תואמת עוד לעמדת העץ המוערת.\nחזור אליה ונסה שוב.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate V TreeTitleRow \
  {מהלכים ECO תדר ציון AvElo Perf avLen AvYear % הגרלות %Win}
translate V TreeTotal {סַך הַכֹּל}
translate V TreeWindowTitle {עֵץ}
translate V DoYouWantToSaveFirst {האם אתה רוצה לשמור קודם}
translate V AddToMask {הוסף למסכה}
translate V RemoveFromMask {הסר מהמסכה}
translate V AddThisMoveToMask {הוסף את המהלך הזה למסכה}
translate V SearchMask {חפש במסכה}
translate V DisplayMask {מסכת תצוגה}
translate V Nag {קוד נאג}
translate V Marker {סַמָן}
translate V Include {לִכלוֹל}
translate V Exclude {אל תכלול}
translate V MainLine {קו ראשי}
translate V Bookmark {סימניה}
translate V NewLine {קו חדש}
translate V ToBeVerified {לאימות}
translate V ToTrain {להתאמן}
translate V Dubious {מְפוּקפָּק}
translate V ToRemove {כדי להסיר}
translate V NoMarker {אין סמן}
translate V ColorMarker {צֶבַע}
translate V WhiteMark {לָבָן}
translate V GreenMark {יָרוֹק}
translate V YellowMark {צָהוֹב}
translate V BlueMark {כְּחוֹל}
translate V RedMark {אָדוֹם}
translate V CommentMove {מהלך תגובה}
translate V CommentPosition {עמדת הערות}
translate V AddMoveToMaskFirst {הוסף תחילה מהלך למסכה}
translate V OpenAMaskFileFirst {פתח קודם קובץ מסכה}
translate V Positions {עמדות}
translate V Moves {מהלכים}

# Finder window:
menuText V FinderFile "קוֹבֶץ" 0
menuText V FinderFileSubdirs "חפש בספריות המשנה" 0
menuText V FinderFileClose "סגור את מאתר הקבצים" 0
menuText V FinderSort "סוּג" 0
menuText V FinderSortType "סוּג" 0
menuText V FinderSortSize "גוֹדֶל" 0
menuText V FinderSortMod "שונה" 0
menuText V FinderSortName "שֵׁם" 0
menuText V FinderSortPath "נָתִיב" 0
menuText V FinderTypes "סוגים" 0
menuText V FinderTypesScid "מסדי נתונים של Scid" 0
menuText V FinderTypesOld "מסדי נתונים Scid בפורמט ישן" 0
menuText V FinderTypesPGN "קבצי PGN" 0
menuText V FinderTypesEPD "קבצי EPD" 0
menuText V FinderTypesRep "קבצי רפרטואר" 0
menuText V FinderHelp "עֶזרָה" 0
menuText V FinderHelpFinder "עזרה לאיתור קבצים" 0
menuText V FinderHelpIndex "אינדקס עזרה" 0
translate V FileFinder {מאתר קבצים}
translate V FinderDir {מַדרִיך}
translate V FinderDirs {מדריכים}
translate V FinderFiles {קבצים}
translate V FinderUpDir {לְמַעלָה}
translate V FinderCtxOpen {לִפְתוֹחַ}
translate V FinderCtxBackup {גיבוי}
translate V FinderCtxCopy {לְהַעְתִיק}
translate V FinderCtxMove {מַהֲלָך}
translate V FinderCtxDelete {לִמְחוֹק}

# Player finder:
menuText V PListFile "קוֹבֶץ" 0
menuText V PListFileUpdate "לְעַדְכֵּן" 0
menuText V PListFileClose "סגור את מאתר הנגנים" 0
menuText V PListSort "סוּג" 0
menuText V PListSortName "שֵׁם" 0
menuText V PListSortElo "אלו" 0
menuText V PListSortGames "משחקים" 0
menuText V PListSortOldest "הכי ותיק" 0
menuText V PListSortNewest "הכי חדש" 2

# Tournament finder:
menuText V TmtFile "קוֹבֶץ" 0
menuText V TmtFileUpdate "לְעַדְכֵּן" 0
menuText V TmtFileClose "סגור את מאתר הטורנירים" 0
menuText V TmtSort "סוּג" 0
menuText V TmtSortDate "תַאֲרִיך" 0
menuText V TmtSortPlayers "שחקנים" 0
menuText V TmtSortGames "משחקים" 0
menuText V TmtSortElo "אלו" 0
menuText V TmtSortSite "אֲתַר" 0
menuText V TmtSortEvent "מִקרֶה" 1
menuText V TmtSortWinner "זוֹכֵה" 0
translate V TmtLimit "מגבלת רשימה"
translate V TmtMeanElo "מתכוון לאלו"
translate V TmtNone "לא נמצאו טורנירים תואמים."

# Graph windows:
menuText V GraphFile "קוֹבֶץ" 0
menuText V GraphFileColor "שמור כ-PostScript צבע..." 8
menuText V GraphFileGrey "שמור כ-PostScript בגווני אפור..." 8
menuText V GraphFileClose "סגור חלון" 6
menuText V GraphOptions "אפשרויות" 0
menuText V GraphOptionsWhite "לָבָן" 0
menuText V GraphOptionsBlack "שָׁחוֹר" 0
menuText V GraphOptionsBoth "שְׁנֵיהֶם" 1
menuText V GraphOptionsPInfo "נגן מידע על שחקן" 0
menuText V GraphOptionsEloFile "אלו מקובץ דירוג" 0
menuText V GraphOptionsEloDB "אלו ממסד הנתונים" 0
translate V GraphFilterTitle "גרף סינון: אחוז המשחקים שהגיעו למיקום"
translate V GraphAbsFilterTitle "גרף סינון: תדירות המשחקים"
translate V GraphWinPctTitle "גרף סינון: % win (1-0 ו-0-1) במיקום הנוכחי לפי שנה"
translate V ConfigureFilter "הגדר את צירי X עבור שנה, דירוג ומהלכים"
translate V FilterEstimate "לְהַעֲרִיך"
translate V TitleFilterGraph "scidCommunity: גרף מסנן"
translate V WinPct "ניצחון %"
translate V GraphLine "תרשים קווים"
translate V GraphBar "תרשים עמודות"
translate V GraphPopup "לוח קופצים"
translate V PgnVarClose {סגור את כל הגרסאות}
translate V PgnVarOpen {פתח את כל הגרסאות}
translate V PgnEvaluate {לְהַעֲרִיך}
translate V PgnSaveEval {שמור הערכה}
translate V PgnOptShort "כותרת קצרה (3 שורות)."
translate V PgnOptSymbols "הערות סמליות"
translate V PgnOptIndentC "הערות לכניסה"
translate V PgnOptIndentV "וריאציות כניסה"
translate V PgnOptColumn "סגנון עמודה (מהלך אחד בכל שורה)"
translate V PgnOptSpace "רווח לאחר מספרי תנועה"
translate V PgnOptStripMarks "הסר קודי ריבוע/חץ צבעוני"
translate V PgnOptBoldMainLine "השתמש בטקסט מודגש עבור מהלכי קו ראשי"
translate V PgnOptCenter "מרכז מהלך נוכחי"

# Analysis window:
translate V AddAllVariations {הוסף את כל הווריאציות}
translate V AddMove {הוסף Move}
translate V RemoveMove {הסר Move}
translate V Annotate {הערה}
translate V FinishGame {סיים משחק}
translate V StartEngine {הפעל מנוע}
translate V LockEngine {נעל את המנוע למצב הנוכחי}
translate V AnalysisCommand {פיקוד ניתוח}
translate V PreviousChoices {בחירות קודמות}
translate V AnnotateTime {זמן לכל מהלך בשניות.}
translate V AnnotateAll {למהלכים של שני הצדדים}
translate V AnnotateWhite {עבור מהלכים לבנים בלבד}
translate V AnnotateBlack {עבור מהלכים שחורים בלבד}
translate V AnnotateBlundersOnlyScoreChange {ניתוח מדווח על טעות, עם שינוי ציון מ/אל:}
translate V LowPriority {עדיפות מעבד נמוכה}
translate V ConfigureInformant {ערכי מידען}
translate V Informant!? {מהלך מעניין}
translate V Informant? {מהלך גרוע}
translate V Informant?? {לְפַשֵׁל}
translate V Informant?! {מהלך מפוקפק}
translate V Informant+= {ללבן יש יתרון קל}
translate V Informant+/- {ללבן יש יתרון ברור}
translate V Informant+- {ללבן יש יתרון מכריע}
translate V Informant+-- {ללבן יש יתרון מוחץ}
translate V AnalysisAutoCommentTooltip {צור פרשנות בינה מלאכותית עבור כל המשחק}
translate V MoveLabelBest {הטוב ביותר}
translate V MoveLabelExcellent {מצוין}
translate V MoveLabelGood {טוב}
translate V MoveLabelInaccuracy {אי-דיוק}
translate V MoveLabelMistake {טעות}
translate V MoveLabelBlunder {טעות חמורה}
translate V MoveLabelBrilliant {מבריק}
translate V MoveLabelGreat {מצוין מאוד}
translate V MoveLabelMiss {החמצה}
translate V MoveLabelForced {כפוי}
translate V MoveLabelBook {תיאוריה}
translate V GameComment {הערת משחק}
translate V GameCommentTooltip {סרוק משחק לאיתור מהלכים מוערים והפק סיכום בינה מלאכותית}
translate V ReviewGameButton {סקירת המשחק}
translate V ReviewGameButtonTooltip {סקור כל מסע בקו הנוכחי ותן לו תווית}
translate V ReviewMoveButton {הערת מסע}
translate V ReviewMoveButtonTooltip {תן תווית למסע ששוחק מכאן וכתוב אותו}
translate V ReviewSettings {הגדרות הסקירה}
translate V ReviewSettingsTooltip {Configure the review settings}
translate V ToolsWhatThreat {מה האיום?}
translate V ToolsWhatThreatTooltip {שאל את המנוע ממה מאיים הצד שבתורו}
translate V WhatThreatRunning {ניתוח איומים כבר פועל.}
translate V WhatThreatNoEngine {לא הוגדר מנוע. בחר אחד בכלים -> רשימת מנועים, או פתח תחילה חלון מנוע.}
translate V WhatThreatNoPosition {אין עמדה להסתכל עליה.}
translate V WhatThreatNoMove {אין כאן מהלך להעיר עליו. עברו תחילה למהלך במשחק.}
translate V WhatThreatFailed {לא ניתן היה להריץ את ניתוח האיומים: %s}
translate V WhatThreatNothingForcing {ל%s אין כאן שום דבר מאלץ: אף מהלך לא מרוויח חומר ולא נותן שח.}
translate V ReviewVerifier {מנוע אימות}
translate V ReviewVerifierOff {כבוי (ללא אימות)}
translate V ReviewVarLines {וריאציות לכתיבה}
translate V ReviewVarCp {מרווח וריאציות (cp)}
translate V ReviewReplaceMarks {החלף סימנים והערכות סותרים}
translate V ReviewLabelsTab {תוויות}
translate V ReviewLabelsIntro {אלה בוחרים אילו מילים הביקורת כותבת להערות המהלך של המשחק (סקירת משחק, הערת אצווה ו-Move Comment כאחד); [%eval …] תמיד כתוב; סימני הלוח אינם משתנים על ידי תיבות אלו.}
translate V ReviewLabelDescBest {המהלך העליון, הבחירה הראשונה של המנוע}
translate V ReviewLabelDescExcellent {תלוש, פחות מ-2% סיכויי זכייה אבדו}
translate V ReviewLabelDescGood {תלוש, 2–5% סיכויי זכייה אבדו}
translate V ReviewLabelDescInaccuracy {טעות, 5-10% סיכויי זכייה אבדו}
translate V ReviewLabelDescMistake {טעות, 10-20% סיכויי זכייה אבדו}
translate V ReviewLabelDescBlunder {טעות, אובד סיכוי של 20% או יותר}
translate V ReviewLabelDescBrilliant {הקרבה קולית, המהלך העליון ולא כבר מנצח}
translate V ReviewLabelDescGreat {המהלך היחיד, שומר על המשחק או מציל עמדה אבודה}
translate V ReviewLabelDescMiss {יתרון מנצח נזרק}
translate V ReviewLabelDescForced {המהלך החוקי היחיד, אין מהלך אחר שניתן לשחק בו}
translate V ReviewLabelDescBook {מהלך ספר, בעקבות ספר הפתיחה}
translate V ReviewMoveWait {המתן לעומק הסקירה}
translate V ReviewMovetime {מגבלת זמן (ms)}
translate V ReviewCloudAdopted {%s from the cloud}
translate V ReviewCloudEval {Cloud pre-pass}
translate V ReviewEstimatedRating {הערכת ביצוע (ממשחק זה)}
translate V ReviewOpeningMoves {מהלכי פתיחה}
translate V ReviewFromPreset {%s (מהגדרות המנוע)}
translate V ReviewProgress {סוקר עמדה %s מתוך %s}
translate V ReviewWaitForDepth {ממתין לעומק %s}
translate V ReviewFailed {הסקירה נכשלה: %s}
translate V ReviewCoach {טקסט המאמן}
translate V ReviewCoachProgress {מסמן %s מתוך %s · טקסט %s מתוך %s}
translate V ReviewCoachStreamWaiting {מחכה לתשובה...}
translate V ReviewWriting {כותב את הסקירה...}
translate V ReviewCoachSettings {הגדרות המאמן...}
translate V ReviewTab {סְקִירָה}
translate V ReviewCoachTab {מְאַמֵן}
translate V CoachRequestCeilingLabel {מגבלת זמן כוללת (שניות):}
translate V CoachRequestCeilingHint {כל הבקשה נעצרת לאחר זמן רב כל כך, גם כשהיא עדיין עונה. אין גבול מאפשר לדגם איטי לסיים כמה זמן שהוא צריך.}
translate V CoachCeilingNoLimit {אין גבול}
translate V CoachIdleTimeoutLabel {התייאשו לאחר שאין תשובה במשך (דקות):}
translate V CoachIdleTimeoutHint {אם לא מגיעים נתונים במשך דקות רבות כל כך, הבקשה נעצרת ומנוסה מחדש (0 מכבה אותה). מגבלת הזמן הכוללת לעיל עדיין יכולה לעצור תשובה שעדיין מגיעה.}
translate V CoachEffortLabel {מאמץ הגיוני:}
translate V CoachEffortOllamaHint {מסגרת החשיבה של אולמה עבור הדגם הזה.}
translate V CoachEffortOllamaUnreadHint {לא ניתן היה לקרוא את בקרות החשיבה של המודל; נכון או שקר נשלח כהגדרת החשיבה של אולמה.}
translate V CoachEffortOpenAIHint {ערכים שנקודת קצה זו מקבלת עבור מודל זה. ערך שהוא לא מקבל יכול להיכשל בבקשה.}
translate V CoachEffortOpenAIUnknownHint {נקודת קצה זו אינה מפרסמת את רמות ההיגיון שלה; אלו שמות נפוצים, לא רשימה מובטחת.}
translate V CoachEffortPGSHint {נשלח כמאמץ_היגיון. ברירת המחדל של הדגם לא שולחת דבר; אף אחד לא מכבה את החשיבה במקום שבו המודל תומך בה, ורמות גבוהות יותר מבקשות חשיבה נוספת.}
translate V CoachEffortPGSThinkOff {מתועד עבור הדגם הזה: הוא לא חושב כברירת מחדל; בחר גבוה או מקסימום כדי להפעיל את החשיבה.}
translate V CoachEffortPGSThinkOn {מתועד עבור הדגם הזה: הוא חושב כברירת מחדל; בחר אף אחד לתשובה מהירה וישירה.}
translate V CoachThinkingLevelLabel {רמת חשיבה:}
translate V CoachThinkingBudgetLabel {תקציב חשיבה:}
translate V CoachEffortGeminiLevelHint {כמה המודל עשוי לחשוב לפני שהוא עונה.}
translate V CoachEffortGeminiBudgetHint {אסימונים שהמודל עשוי להשקיע בחשיבה, או 0 כדי לכבות את החשיבה היכן שהמודל מאפשר זאת.}
translate V CoachEffortDeepSeekHint {מאמץ ההיגיון של DeepSeek לבקשה זו.}
translate V CoachModelsLoading {טוען דגמים...}
translate V CoachModelsNeedKey {הזן תחילה מפתח API כדי לטעון את רשימת הדגמים.}
translate V CoachModelsNeedEndpoint {הזן תחילה נקודת קצה כדי לטעון את רשימת הדגמים.}
translate V CoachModelsFailed {לא ניתן היה לטעון את רשימת הדגמים מ}
translate V CoachPresetLabel {מוגדר מראש:}
translate V CoachPresetSaveAs {שמור בשם...}
translate V CoachPresetUpdate {לְעַדְכֵּן}
translate V CoachPresetDelete {לִמְחוֹק}
translate V CoachPresetName {שם מוגדר מראש:}
translate V CoachPresetSaveTitle {שמור הגדרה מראש}
translate V ReviewCoachNoModel {טקסט המאמן מופעל, אך לא הוגדר מודל. פתח את הגדרות הסקירה ובחר את הכרטיסייה Coach כדי לבחור ספק ומודל.}
translate V ReviewCoachKept {הסקירה בוטלה: נשמרו %s מתוך %s הערות מאמן.}
translate V ReviewCoachFailed {פרוזה של המאמן: %s מתוך %s תשובות נכשלו; %s חזר עם פרוזה. הכישלון הראשון היה: %s}
translate V ReviewCoachDiscarded {הסקירה הושלמה, אך טקסט המאמן נמחק: משחק אחר נפתח בזמן שהמודל כתב.}
translate V ReviewCoachSummaryLabel {תַקצִיר}
translate V ReviewCoachLevelLabel {רָמָה}
translate V ReviewCoachOpeningLabel {פְּתִיחָה}
translate V ReviewCoachOpeningPhase {שלב הפתיחה}
translate V ReviewCoachMiddlegamePhase {שלב משחק האמצע}
translate V ReviewCoachEndgamePhase {שלב סיום המשחק}
translate V ReviewCoachPhase {מהלכים %d-%d - דיוק W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate V ReviewReportMarker {סקירת משחק}
translate V ReviewReportSide {%s: דיוק %s%%, ACPL %d}
translate V ReviewReportKeyMoments {רגעי מפתח: %s}
translate V ReviewReportPhases {שלבים: %s}
translate V ReviewReportPhase {%s מהלכים %d-%d (%s %.1f / %s %.1f)}
translate V ReviewReportOpening {פְּתִיחָה}
translate V ReviewReportMiddlegame {משחק אמצעי}
translate V ReviewReportEndgame {סוף המשחק}
translate V TimeMs {זמן (ms)}


# Book window
translate V Book {סֵפֶר}
translate V OtherBookMoves {ספר היריב}
translate V OtherBookMovesTooltip {מהלכים שאליהם יש ליריב תשובה}
translate V Alphabetical {אָלֶף בֵּיתִי}
translate V BookCount {ספרים}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate V ObrBookMove {מַהֲלָך}
translate V ObrBookGames {משחקים}
translate V ObrBookFrequency {תֶדֶר}
translate V ObrBookScore {צִיוּן}
translate V ObrBookWDB {W/D/B%}
translate V ObrBookElo {אלו}
translate V ObrBookPerf {Perf}
translate V ObrBookNoStats {(ללא סטטיסטיקה)}
translate V ObrBookDetail {%s  %d משחקים (תדירות %.1f%%): +%d =%d -%d ציון (לבן/ציור/שחור). %.1f%%  אלו %s  Perf %s  צֶבַע %s  דגלים 0x%02X}
translate V ObrColourRed {אָדוֹם}
translate V ObrColourBlue {כְּחוֹל}
translate V ObrColourGreen {יָרוֹק}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate V CtgChooseSource {בחר את ספר ה-CTG (.ctg): קבצי ה-.cto ו-.ctb שלו חייבים להיות באותה תיקיה}
translate V CtgChooseDest {בחר היכן לשמור את ספר OBR (.obr)}
translate V CtgConverting {המרה}
translate V CtgConvertDone {הספר נשמר:}

# Configure Engines dialog:
translate V EngineList {הגדר מנועים}
translate V EngineName {שֵׁם}
translate V EngineCmd {פְּקוּדָה}
translate V EngineArgs {פרמטרים}
translate V EngineLimits {גבולות}
translate V EngineLimitsHint {שדה ריק פירושו ללא הגבלה.}
translate V EngineLimitsInvalid {העומק חייב להיות 1-500 ומגבלת הזמן 1-3600000 מ״ש; שדה ריק פירושו ללא הגבלה.}
translate V EngineDir {מַדרִיך}
translate V EngineElo {אלו}
translate V EngineTime {תַאֲרִיך}
translate V EngineNew {חָדָשׁ}
translate V EngineEdit {לַעֲרוֹך}
translate V EngineRequired {שדות מודגשים נדרשים; אחרים הם אופציונליים}
translate V EngineNameInUse {מנוע בשם %s כבר קיים. לשמור את זה בשם %s?}
translate V EngineProtocol {פרוטוקול תקשורת}
translate V EngineNotation {סימון המהלכים}
translate V EngineFlipEvaluation {פרספקטיבה של הערכת היפוך}
translate V EngineShowLog {הצג יומן תקשורת}
translate V EboardGuideReplay {לוח אלקטרוני: שידור חוזר מודרך}
translate V EboardGuideReplayTip {לאחר שביצעתם את המהלך האורות של הלוח, המשיכו למהלך הבא של המשחק}
translate V EboardGuidePause {לוח אלקטרוני: השהה לפני המהלך הבא (שניות)}
translate V EboardGuidePauseTip {הגיע הזמן לחשוב אחרי שאתה עושה מהלך, לפני שהלוח ידליק את הבא}
translate V EboardGuidePauseAnnotated {לוח אלקטרוני: עצור על מהלכים מוערים}
translate V EboardGuidePauseAnnotatedTip {כאשר למהלך יש הערה או סימן הערה (!!, !, !?, ?!, ?, ??), המתן ל-Forward לפני שתדליק את המהלך הבא}
translate V EngineNetworkd {קבל חיבורים מרחוק}
translate V EngineSelect {בחר את המנוע הנוכחי}
translate V EngineAddLocal {הוסף מנוע מקומי}
translate V EngineAddRemote {הוסף מנוע מרוחק}
translate V EngineReload {טען מחדש את המנוע הנוכחי}
translate V EngineClone {צור עותק של המנוע הנוכחי}
translate V EngineDuplicate {שכפל}
translate V EngineDelete {מחק את המנוע הנוכחי}
translate V EngineOpenWindow {פתח את חלון המנוע}
translate V EngineShortcut {קיצור דרך}
translate V EngineShortcutNone {אַף לֹא אֶחָד}
translate V EngineShortcutWindow {חלון %s (%s)}
translate V EngineShortcutKeys {מקשי קיצור}
translate V EngineShortcutKeysHelp {בחר את המפתח שמתחיל כל חלון מנוע. הקש על שנה... ואז על צירוף המקשים הרצוי. מפתח שכבר נעשה בו שימוש בפקודה אחרת נדחה.}
translate V EngineShortcutChange {לְשַׁנוֹת...}
translate V EngineShortcutReset {אפס ל-F2 ו-F3}
translate V EngineShortcutPress {הקש על צירוף המקשים החדש עבור Engine Window %s.\nEscape מבטל.}
translate V EngineShortcutInUse {המפתח %s כבר נמצא בשימוש על ידי פקודה אחרת. בחר אחר.}
translate V EngineShortcutUnsafe {בחר מקש פונקציה, או צירוף מקשים הכולל Ctrl, Alt או Command.}
translate V EngineShortcutReserved {מפתח זה שמור על ידי מערכת ההפעלה או על ידי עריכת טקסט. בחר אחר.}

# PGN window menus:
menuText V PgnFile "קוֹבֶץ" 0
menuText V PgnFileCopy "העתק את המשחק ללוח" 0
menuText V PgnFilePrint "הדפס לקובץ..." 0
menuText V PgnFileClose "סגור את חלון PGN" 10
menuText V PgnOpt "לְהַצִיג" 0
menuText V PgnOptColor "תצוגה צבעונית" 0
menuText V PgnOptShort "כותרת קצרה (3 שורות)." 0
menuText V PgnOptSymbols "הערות סמליות" 1
menuText V PgnOptIndentC "הערות לכניסה" 0
menuText V PgnOptIndentV "וריאציות כניסה" 7
menuText V PgnOptColumn "סגנון עמודה (מהלך אחד בכל שורה)" 1
menuText V PgnOptSpace "רווח לאחר מספרי תנועה" 1
menuText V PgnOptStripMarks "הסר קודי ריבוע/חץ צבעוני" 1
menuText V PgnOptBoldMainLine "השתמש בטקסט מודגש עבור מהלכי קו ראשי" 4
menuText V PgnOptCenter "מרכז מהלך נוכחי" 7
menuText V PgnColor "צבעים" 0
menuText V PgnColorHeader "כּוֹתֶרֶת..." 0
menuText V PgnColorAnno "הערות..." 0
menuText V PgnColorComments "הערות..." 0
menuText V PgnColorVars "וריאציות..." 0
menuText V PgnColorBackground "רֶקַע..." 0
menuText V PgnColorMain "קו ראשי..." 0
menuText V PgnColorCurrent "רקע התנועה הנוכחית..." 1
menuText V PgnHelp "עֶזרָה" 0
menuText V PgnHelpPgn "עזרה של PGN" 0
menuText V PgnHelpIndex "מַדָד" 0
translate V PgnWindowTitle {סימון - משחק %u}

# Notation pane (PGN window) button tooltips:
translate V TBLookupTooltip {בדיקת טבלה ב-Lichess}
translate V LichessEvalTooltip {הערכת ענן ליצ'ס לתפקיד הנוכחי}
translate V LichessUploadTooltip {העלה משחק ל-Lichess.org}
translate V ChessComTooltip {פתח משחק בלוח הניתוח של Chess.com}
translate V ChessDBTooltip {פתח את העמדה הנוכחית ב-ChessDB.cn}
translate V LichessOpenExTooltip {ליצ'ס פתיחת סייר לתפקיד הנוכחי}
translate V LichessMonitorTooltip {השהה/המשך עדכונים חיים}

# Crosstable window menus:
menuText V CrosstabFile "קוֹבֶץ" 0
menuText V CrosstabFileText "הדפס לקובץ טקסט..." 9
menuText V CrosstabFileHtml "הדפס לקובץ HTML..." 9
menuText V CrosstabFileClose "סגור חלון Crosstable" 0
menuText V CrosstabEdit "לַעֲרוֹך" 0
menuText V CrosstabEditEvent "מִקרֶה" 0
menuText V CrosstabEditSite "אֲתַר" 0
menuText V CrosstabEditDate "תַאֲרִיך" 0
menuText V CrosstabOpt "לְהַצִיג" 0
menuText V CrosstabOptAll "הכל-שחק-הכל" 0
menuText V CrosstabOptSwiss "שְׁוֵיצָרִי" 0
menuText V CrosstabOptKnockout "נוקאאוט" 0
menuText V CrosstabOptAuto "אוטומטי" 1
menuText V CrosstabOptAges "גילאים בשנים" 8
menuText V CrosstabOptNats "לאומים" 0
menuText V CrosstabOptRatings "דירוגים" 0
menuText V CrosstabOptTitles "כותרות" 0
menuText V CrosstabOptBreaks "תוצאות שובר שוויון" 4
menuText V CrosstabOptDeleted "כלול משחקים שנמחקו" 8
menuText V CrosstabOptColors "צבעים (שולחן שוויצרי בלבד)" 0
menuText V CrosstabOptColumnNumbers "עמודות ממוספרות (טבלה של כל משחקי הכל בלבד)" 2
menuText V CrosstabOptGroup "ציוני הקבוצה" 0
menuText V CrosstabSort "סוּג" 0
menuText V CrosstabSortName "שֵׁם" 0
menuText V CrosstabSortRating "דֵרוּג" 0
menuText V CrosstabSortScore "צִיוּן" 0
menuText V CrosstabColor "צֶבַע" 0
menuText V CrosstabColorPlain "טקסט רגיל" 0
menuText V CrosstabColorHyper "היפרטקסט" 0
menuText V CrosstabHelp "עֶזרָה" 0
menuText V CrosstabHelpCross "עזרה של Crosstable" 0
menuText V CrosstabHelpIndex "אינדקס עזרה" 0
translate V SetFilter {הגדר מסנן}
translate V AddToFilter {הוסף למסנן}
translate V Swiss {שְׁוֵיצָרִי}
translate V Category {קָטֵגוֹרִיָה}

# Opening report window menus:
menuText V OprepFile "קוֹבֶץ" 0
menuText V OprepFileText "הדפס לקובץ טקסט..." 9
menuText V OprepFileHtml "הדפס לקובץ HTML..." 9
menuText V OprepFileOptions "אפשרויות..." 0
menuText V OprepFileClose "סגור את חלון הדיווח" 0
menuText V OprepFavorites "מועדפים" 1
menuText V OprepFavoritesAdd "הוסף דוח..." 0
menuText V OprepFavoritesEdit "ערוך דוח מועדפים..." 0
menuText V OprepFavoritesGenerate "הפקת דוחות..." 0
menuText V OprepHelp "עֶזרָה" 0
menuText V OprepHelpReport "פתיחת עזרה בדוח" 0
menuText V OprepHelpIndex "אינדקס עזרה" 0

# Header search:
translate V HeaderSearch {חיפוש כותרות}
translate V EndSideToMove {צד לזוז בסוף המשחק}
translate V GamesWithNoECO {משחקים ללא ECO?}
translate V GameLength {אורך המשחק}
translate V FindGamesWith {מצא משחקים עם דגלים}
translate V StdStart {התחלה לא סטנדרטית}
translate V Promotions {מבצעים}
translate V Variations {וריאציות}
translate V Annotations {הערות}
translate V DeleteFlag {מחק דגל}
translate V WhiteOpFlag {פתח לבן}
translate V BlackOpFlag {פתח שחור}
translate V MiddlegameFlag {משחק אמצעי}
translate V EndgameFlag {סוף המשחק}
translate V NoveltyFlag {טְרִיוּת}
translate V PawnFlag {מבנה המשכון}
translate V TacticsFlag {טַקטִיקָה}
translate V QsideFlag {משחק קווינסייד}
translate V KsideFlag {משחק המלך}
translate V BrilliancyFlag {הַברָקָה}
translate V BlunderFlag {לְפַשֵׁל}
translate V UserFlag {מִשׁתַמֵשׁ}
translate V PgnContains {PGN מכיל טקסט}
translate V PgnTag {תָג}
translate V TagContains {מכיל}
translate V TagValuesTip {רשום את כל הערכים של תג זה (לדוגמה, כל הכותבים) ומספר המשחקים של כל אחד מהם}
translate V TagValuesNone {לאף משחק אין את התג "%s".}
translate V TagValuesTotal {%1$s שמות, %2$s משחקים}
translate V EcoCodesTotal {%1$s קודים, %2$s משחקים}
translate V TagValuesWritten {עם טקסט}
translate V TagValuesReplaceTip {בחר שם אחד או יותר ברשימה והחלף אותם בשם זה}
translate V TagValuesConfirm {לשנות את התג "%1$s" של %2$s משחקים ל"%3$s"?}
translate V Variant {גִרְסָה אַחֶרֶת}
translate V Annotator {פַּרשָׁן}
translate V Cmnts {משחקים עם הערות בלבד}

# Game list window:
translate V GlistNumber {מִספָּר}
translate V GlistWhite {לָבָן}
translate V GlistBlack {שָׁחוֹר}
translate V GlistWElo {W-Elo}
translate V GlistBElo {בי-אלו}
translate V GlistEvent {מִקרֶה}
translate V GlistSite {אֲתַר}
translate V GlistRound {עִגוּל}
translate V GlistDate {תַאֲרִיך}
translate V GlistYear {שָׁנָה}
translate V GlistEDate {תאריך אירוע}
translate V GlistResult {תוֹצָאָה}
translate V GlistLength {מֶשֶׁך}
translate V GlistCountry {מְדִינָה}
translate V GlistECO {ECO}
translate V GlistOpening {פְּתִיחָה}
translate V GlistEndMaterial {חומר קצה}
translate V GlistDeleted {נמחק}
translate V GlistFlags {דגלים}
translate V GlistVars {וריאציות}
translate V GlistComments {הערות}
translate V GlistAnnos {הערות}
translate V GlistStart {הַתחָלָה}
translate V GlistGameNumber {מספר משחק}
translate V GlistAverageElo {ממוצע אלו}
translate V GlistRating {דֵרוּג}
translate V GlistFindText {מצא טקסט}
translate V GlistMoveField {מַהֲלָך}
translate V GlistEditField {הגדר}
translate V GlistAddField {לְהוֹסִיף}
translate V GlistDeleteField {לְהַסִיר}
translate V GlistWidth {רוֹחַב}
translate V GlistAlign {יישר}
translate V GlistAlignL {יישור: שמאלה}
translate V GlistAlignR {יישור: ימינה}
translate V GlistAlignC {יישור: במרכז}
translate V GlistColor {צֶבַע}
translate V GlistSep {מפריד}
translate V GlistCurrentSep {-- נוכחי --}
translate V GlistNewSort {חָדָשׁ}
translate V GlistAddToSort {לְהוֹסִיף}

# base sorting
translate V GsortSort {סוּג...}
translate V GsortDate {תַאֲרִיך}
translate V GsortYear {שָׁנָה}
translate V GsortEvent {מִקרֶה}
translate V GsortSite {אֲתַר}
translate V GsortRound {עִגוּל}
translate V GsortWhiteName {שם לבן}
translate V GsortBlackName {שם שחור}
translate V GsortECO {ECO}
translate V GsortResult {תוֹצָאָה}
translate V GsortMoveCount {ספירת תנועה}
translate V GsortAverageElo {ממוצע אלו}
translate V GsortCountry {מְדִינָה}
translate V GsortDeleted {נמחק}
translate V GsortEventDate {תאריך האירוע}
translate V GsortWhiteElo {לבן אלו}
translate V GsortBlackElo {שחור אלו}
translate V GsortComments {הערות}
translate V GsortVariations {וריאציות}
translate V GsortNAGs {NAGs}
translate V GsortAscending {עוֹלֶה}
translate V GsortDescending {יורד}
translate V GsortAdd {לְהוֹסִיף}
translate V GsortStore {חנות}
translate V GsortLoad {לִטעוֹן}

# menu shown with right mouse button down on game list.
translate V GlistRemoveSelectedFromFilter {הסר משחקים נבחרים ממסנן}
translate V GlistExportSelected {ייצא משחקים נבחרים...}
translate V GlistRemoveThisGameFromFilter  {הסר את המשחק הזה ממסנן}
translate V GlistRemoveGameAndAboveFromFilter  {הסר את המשחק (וכל מעליו) ממסנן}
translate V GlistRemoveGameAndBelowFromFilter  {הסר את המשחק (וכל מתחתיו) ממסנן}
translate V GlistDeleteGame {(בטל) מחק את המשחק הזה}
translate V GlistDeleteAllGames {מחק את כל המשחקים בפילטר}
translate V GlistUndeleteAllGames {בטל מחיקת כל המשחקים בפילטר}
translate V GlistMergeGameInBase {מיזוג משחק פנימה}

# Maintenance window:
translate V DatabaseName {שם מסד הנתונים:}
translate V TypeIcon {סוג אייקון:}
translate V NumOfGames {משחקים:}
translate V NumDeletedGames {משחקים שנמחקו:}
translate V NumFilterGames {משחקים בפילטר:}
translate V YearRange {טווח שנים:}
translate V RatingRange {טווח דירוג:}
translate V Description {תֵאוּר}
translate V Flag {דֶגֶל}
translate V CustomFlags {דגלים מותאמים אישית}
translate V DeleteCurrent {מחק את המשחק הנוכחי}
translate V DeleteFilter {מחק משחקי סינון}
translate V DeleteAll {מחק את כל המשחקים}
translate V UndeleteCurrent {בטל מחיקת המשחק הנוכחי}
translate V UndeleteFilter {בטל מחיקת משחקי סינון}
translate V UndeleteAll {בטל מחיקת כל המשחקים}
translate V DeleteTwins {מחק משחקי תאומים}
translate V MarkCurrent {סמן את המשחק הנוכחי}
translate V MarkFilter {סמן משחקי סינון}
translate V MarkAll {סמן את כל המשחקים}
translate V UnmarkCurrent {בטל את סימון המשחק הנוכחי}
translate V UnmarkFilter {בטל סימון של משחקי סינון}
translate V UnmarkAll {בטל את הסימון של כל המשחקים}
translate V Spellchecking {בדיקת איות}
translate V Players {שחקנים}
translate V Events {אירועים}
translate V Sites {אתרים}
translate V Rounds {סיבובים}
translate V DatabaseOps {פעולות במסד נתונים}
translate V ReclassifyGames {משחקים לסיווג ECO}
translate V CompactDatabase {מסד נתונים קומפקטי}
translate V SortDatabase {מיון מסד נתונים}
translate V AddEloRatings {הוסף דירוגי Elo}
translate V AutoloadGame {מספר משחק לטעינה אוטומטית}
translate V StripTags {הסר תגי PGN}
translate V StripTag {תג רצועה}
translate V Cleaner {מְנַקֶה}
translate V CleanerHelp {ה-Scid Cleaner יבצע את כל פעולות התחזוקה שתבחר מהרשימה למטה, במסד הנתונים הנוכחי.
ההגדרות הנוכחיות בסיווג ECO ומחיקת תאומים יחולו אם תבחר בפונקציות אלו.}
translate V CleanerConfirm {לאחר תחילת תחזוקה נקייה, לא ניתן להפריע לה!

זה עשוי להימשך זמן רב במסד נתונים גדול, בהתאם לפונקציות שבחרת ולהגדרות הנוכחיות שלהן.

האם אתה בטוח שברצונך להתחיל בפונקציות התחזוקה שבחרת?}
# Twinchecker
translate V TwinCheckUndelete {להעיף; "u" מבטל את שניהם)}
translate V TwinCheckprevPair {זוג קודם}
translate V TwinChecknextPair {הזוג הבא}
translate V TwinChecker {scidCommunity: בודק משחק תאומים}
translate V TwinCheckTournament {משחקים בטורניר:}
translate V TwinCheckNoTwin {אין תאום}
translate V TwinCheckNoTwinfound {לא זוהה תאומים למשחק זה.\nאל תראה תאומים באמצעות חלון זה, עליך להשתמש תחילה בפונקציה "מחק משחקי תאומים...".}
translate V TwinCheckTag {שתף תגים...}
translate V TwinCheckFound1 {Scid מצא משחקי תאומים של $result}
translate V TwinCheckFound2 {ולהגדיר את דגלי המחיקה שלהם}
translate V TwinCheckNoDelete {אין משחקים במסד הנתונים הזה למחיקה.}
translate V TwinCriteria1 {ההגדרות שלך למציאת משחקי תאומים עלולות לגרום למשחקים שאינם תאומים עם מהלכים דומים לסימון כתאומים.}
translate V TwinCriteria2 {מומלץ שאם תבחר "לא" עבור "אותם מהלכים", תבחר "כן" להגדרות הצבעים, האירוע, האתר, הסבב, השנה והחודש.\nהאם בכל זאת ברצונך להמשיך ולמחוק תאומים?}
translate V TwinCriteria3 {מומלץ לציין "כן" לפחות עבור שתיים מההגדרות "אותו אתר", "אותו סבב" ו"אותה שנה".\nהאם בכל זאת ברצונך להמשיך ולמחוק תאומים?}
translate V TwinCriteriaConfirm {scidCommunity: אשר את הגדרות התאומים}
translate V TwinChangeTag "שנה את תגי המשחק הבאים:\n\n"
translate V AllocRatingDescription "פקודה זו תשתמש בקובץ בדיקת האיות הנוכחי כדי להוסיף דירוגי Elo למשחקים במסד נתונים זה. בכל מקום שלשחקן אין דירוג נוכחי אבל הדירוג שלו בזמן המשחק רשום בקובץ בדיקת האיות, הדירוג הזה יתווסף."
translate V RatingOverride "החלף דירוגים קיימים שאינם אפס"
translate V AddRatings "הוסף דירוגים ל:"
translate V AddedRatings {Scid הוסיף דירוגי $r Elo במשחקים של $g.}

#Bookmark editor
translate V NewSubmenu "תפריט משנה חדש"

# Comment editor:
translate V AnnotationSymbols  {סמלי הערות:}
translate V NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate V Comment {הֶעָרָה:}
translate V Format {פוּרמָט}
translate V Bold {נוֹעָז}
translate V Italic {נטוי}
translate V Underline {לָשִׂים דָגֵשׁ}
translate V TextColor {צבע טקסט...}
translate V CommentDefaultColor {צבע הערה ברירת מחדל...}
translate V CommentFont {גוֹפָן...}
translate V RemoveFormatting {הסר את העיצוב}
translate V Family {מִשׁפָּחָה}
translate V Size {גוֹדֶל}
translate V FontSizeWarning {גודל הגופן חייב להיות מספר שלם חיובי.}
translate V Green {יָרוֹק}
translate V Blue {כְּחוֹל}
translate V Red {אָדוֹם}
translate V Brown {חוּם}
translate V CustomColor {צבע מותאם אישית...}
translate V InsertMark {הכנס סימן}
translate V InsertMarkHelp {הכנס/הסר סימן: בחר צבע, סוג, ריבוע.
חץ הוספה/הסר: לחץ לחיצה ימנית על שני ריבועים.}

# Nag buttons in comment editor:
translate V GoodMove {מהלך טוב}
translate V PoorMove {מהלך גרוע}
translate V ExcellentMove {מהלך מצוין}
translate V Blunder {לְפַשֵׁל}
translate V InterestingMove {מהלך מעניין}
translate V DubiousMove {מהלך מפוקפק}
translate V WhiteDecisiveAdvantage {ללבן יש יתרון מכריע}
translate V BlackDecisiveAdvantage {לשחור יש יתרון מכריע}
translate V WhiteClearAdvantage {ללבן יש יתרון ברור}
translate V BlackClearAdvantage {לשחור יש יתרון ברור}
translate V WhiteSlightAdvantage {ללבן יש יתרון קל}
translate V BlackSlightAdvantage {לשחור יש יתרון קל}
translate V WhiteCrushing {ללבן יש יתרון מוחץ}
translate V BlackCrushing {לשחור יש יתרון מוחץ}
translate V Equality {שִׁויוֹן}
translate V Unclear {לֹא בָּרוּר}
translate V Diagram {תַרשִׁים}
translate V OnlyMove {רק לזוז}
translate V ActiveEquality {סיכוי שווה, עמדה פעילה}
translate V WhiteInitiative {ללבן יש את היוזמה}
translate V BlackInitiative {לשחור יש את היוזמה}
translate V WhiteAttack {לבן יש את ההתקפה}
translate V BlackAttack {לשחור יש את ההתקפה}
translate V BetterIs {עדיף}
translate V WorseMove {מהלך גרוע יותר}
translate V EquivalentMove {מהלך שווה ערך}

# Board search:
translate V BoardSearch {חיפוש לוח}
translate V FilterOperation {פעולה על המסנן הנוכחי:}
translate V SearchAllOpenDatabases {כל מסדי הנתונים הפתוחים}
translate V SearchAllSkipped {החיפוש הופסק לאחר שגיאה. %d מסדי נתונים פתוחים לא בוצעו חיפוש.}

# Choosing the databases a search runs on:
translate V SelectDatabases {מאגרי מידע}
translate V DBSelectTitle {מאגרי מידע לחיפוש}
translate V SelectDBPreset {מוגדר מראש:}
translate V DBColumnName {שֵׁם}
translate V DBColumnStatus {סטָטוּס}
translate V DBColumnGames {משחקים}
translate V DBColumnMemory {זֵכֶר}
translate V DBColumnFile {קוֹבֶץ}
translate V DBColumnFolder {תיקיה}
translate V DBStatusOpen {פתח את #%s}
translate V DBStatusClosed {לא פתוח}
translate V DBSelectNone {לא נבחר מסד נתונים}
translate V DBSelectOne {%s (מסד נתונים %s)}
translate V DBSelectOneClosed {%s (לא פתוח)}
translate V DBSelectMany {%s מסדי נתונים - %s לא פתוחים}
translate V DBSelectPicked {%s נבחר - %s לא פתוח}
translate V DBSelectSearchMany {מחפש מסננים של %s מסדי נתונים.}
translate V DBSelectFailedOpen {לא ניתן היה לפתוח %s מסדי נתונים ולא חיפשו אותם: %s}
translate V DBSelectSets {צפיות}
translate V DBSelectSetsHint {תצוגה מציגה תוצאת חיפוש אחת על פני מספר מסדי נתונים. חפש שוב בתוכו כדי לחדד אותו.}
translate V DBSelectSet {נוֹף}
translate V DBSelectSetUse {חפש בתצוגה זו}
translate V DBSelectSetClose {תצוגה מקרוב}
translate V MergedListTitle {רשימת משחקים מתחם}
translate V MergedViewTitle {הצג %s}
translate V MergedPrev {העמוד הקודם}
translate V MergedNext {העמוד הבא}
translate V MergedStatus {%s מסדי נתונים, %s משחקים; מציג %s}
translate V Number {מִספָּר}
translate V MergedCopyPgn {העתק משחקים בתור PGN}
translate V MergedOneList {רשימה אחת כברירת מחדל}
translate V MergedDatabases {מסדי נתונים (%s)}
translate V MergedPagerAuto {אוטומטי (%s שרל)}
translate V MergedPagerAll {כל המשחקים}
translate V MergedPagerCustom {מותאם אישית... %s}
translate V MergedPagerCustomAsk {מִנְהָג…}
translate V MergedPagerRows {משחקים לכל עמוד:}
translate V MergedPagerPage {עמוד %s מתוך %s}
translate V MergedMembersTitle {מאגרי מידע}
translate V MergedMembersAdd {הוסף מסד נתונים...}
translate V MergedMembersRemove {לְהַסִיר}
translate V MergedNoSet {תצוגה זו אינה תוצאה של חיפוש, אין לה מסדי נתונים לעריכה.}
translate V MergedChainGone {החיפושים שעשו תצוגה זו אינם זמינים יותר, כך שלא ניתן להביא מסד נתונים לאותה תוצאה.}
translate V MergedReplay {החלת חיפושים על %s}
translate V MergedStaleDatabase {מסד נתונים ברשימה זו נסגר. חפש שוב כדי לרענן את הרשימה.}
translate V MergedFlagFailed {%s מתוך %s משחקים לא ניתן לשנות: %s}
translate V SearchSetName {הצג %s · %s}
translate V DBPresetReplace {קיימת הגדרה קבועה מראש בשם זה - שמור מחליפה אותה.}
translate V DBPresetHint {מילוי מראש ממאגרי המידע הנבחרים; ערוך את השם כדי לשמור הגדרה שנייה מראש על אותם מסדי נתונים.}
translate V DBPresetDelete {האם למחוק את הקביעה המוגדרת מראש "%s"?}
translate V SearchResultGone {המשחק שממנו הגיעה התוצאה הזו כבר אינו נמצא במסד הנתונים הזה.}
translate V FilterAnd {AND (הגבלת מסנן)}
translate V FilterOr {או (הוסף למסנן)}
translate V FilterIgnore {התעלם (אפס מסנן)}
translate V FilterInvert {לַהֲפוֹך}
translate V SearchType {סוג חיפוש:}
translate V SearchBoardExact {מיקום מדויק (כל החלקים על אותם ריבועים)}
translate V SearchBoardPawns {פיונים (אותו חומר, כל המשכונים על אותם ריבועים)}
translate V SearchBoardFiles {קבצים (אותו חומר, כל המשכונים באותם קבצים)}
translate V SearchBoardAny {כל (אותו חומר, פיונים וחתיכות בכל מקום)}
translate V SearchInRefDatabase {חיפוש במסד נתונים}
translate V LookInVars {תסתכל בווריאציות}

# Moves search:
translate V MovesSearchHint {SAN נע לפי הסדר, למשל. e4 e5 Nf3. "?" מתאים לכל מהלך בודד.}
translate V LastMoveIsMate {המהלך האחרון הוא בן זוג}

# Material search:
translate V MaterialSearch {חיפוש חומרים}
translate V Material {חוֹמֶר}
translate V Patterns {דפוסים}
translate V Zero {אֶפֶס}
translate V Any {כֹּל}
translate V CurrentBoard {מועצת המנהלים הנוכחית}
translate V CommonEndings {סיומות נפוצות}
translate V CommonPatterns {דפוסים נפוצים}
translate V MaterialDiff {הבדל חומרי}
translate V squares {ריבועים}
translate V SameColor {אותו צבע}
translate V OppColor {צבע הפוך}
translate V Either {אוֹ}
translate V MoveNumberRange {הזז טווח מספרים}
translate V MatchForAtLeast {להתאים לפחות}
translate V HalfMoves {חצי מהלכים}

# Common endings in material search:
translate V EndingPawns {סיומת משכון}
translate V EndingRookVsPawns {רוק נגד פיון(ים)}
translate V EndingRookPawnVsRook {רוק ו-1 פיון לעומת צלע}
translate V EndingRookPawnsVsRook {צריח ומשכון(ים) לעומת צריח}
translate V EndingRooks {רוק לעומת סיומות רוק}
translate V EndingRooksPassedA {צלע לעומת סיומת צלע עם פיון עבר}
translate V EndingRooksDouble {סיומות רוק כפול}
translate V EndingBishops {סיומות בישוף נגד בישוף}
translate V EndingBishopVsKnight {סיומים של בישוף נגד אביר}
translate V EndingKnights {סיומים של אביר נגד אביר}
translate V EndingQueens {סיומים מלכה נגד מלכה}
translate V EndingQueenPawnVsQueen {מלכה ו-1 פיון נגד מלכה}
translate V BishopPairVsKnightPair {משחק אמצע שני בישופים נגד שני אבירים}

# Common patterns in material search:
translate V PatternWhiteIQP {IQP לבן}
translate V PatternWhiteIQPBreakE6 {IQP לבן: הפסקה d4-d5 לעומת e6}
translate V PatternWhiteIQPBreakC6 {IQP לבן: הפסקה d4-d5 לעומת c6}
translate V PatternBlackIQP {IQP שחור}
translate V PatternWhiteBlackIQP {IQP לבן לעומת IQP שחור}
translate V PatternCoupleC3D4 {לבן c3+d4 זוג משכון מבודד}
translate V PatternHangingC5D5 {פיונים תלויים שחורים על c5 ו-d5}
translate V PatternMaroczy {Maroczy Center (עם פיונים על c4 ו-e4)}
translate V PatternRookSacC3 {קורבן צריח ב-c3}
translate V PatternKc1Kg8 {O-O-O לעומת O-O (Kc1 לעומת Kg8)}
translate V PatternKg1Kc8 {O-O לעומת O-O-O (Kg1 לעומת Kc8)}
translate V PatternLightFian {Light-Square Fianchettos (Bishop-g2 נגד Bishop-b7)}
translate V PatternDarkFian {Dark-Square Fianchettos (Bishop-b2 נגד Bishop-g7)}
translate V PatternFourFian {ארבעה פיאנצ'טו (בישופים על b2,g2,b7,g7)}

# Game saving:
translate V SaveExtraTagsHint {תגיות נוספות: (פורמט לדוגמא: מציין "Anand, V")}
translate V Today {הַיוֹם}
translate V ClassifyGame {סיווג משחק}

# Setup position:
translate V EmptyBoard {לוח ריק}
translate V InitialBoard {לוח ראשוני}
translate V Chess960Position: {מיקום Chess960 (0-959):}
translate V SideToMove {צד לזוז}
translate V MoveNumber {העבר מספר}
translate V Castling {הַצרָחָה}
translate V EnPassantFile {קובץ En Passant}
translate V ClearFen {נקה FEN}
translate V PasteFen {הדבק FEN}

translate V SaveAndContinue {שמור והמשך}
translate V DiscardChangesAndContinue {בטל שינויים והמשך}
translate V GoBack {לַחֲזוֹר}

# Replace move dialog:
translate V ReplaceMove {החלף מהלך}
translate V AddNewVar {הוסף וריאציה חדשה}
translate V NewMainLine {קו ראשי חדש}
translate V ReplaceMoveMessage {מהלך כבר קיים כאן.

אתה יכול להחליף אותו, למחוק את כל המהלכים שאחריו, או להוסיף את המהלך שלך כווריאציה חדשה.

(תוכל להימנע מלראות הודעה זו בעתיד על ידי כיבוי האפשרות "שאל לפני החלפת מהלכים" בתפריט אפשרויות: מהלכים).}

# Make database read-only dialog:
translate V ReadOnlyDialog {אם אתה הופך את מסד הנתונים הזה לקריאה בלבד, לא יתאפשרו שינויים.
לא ניתן לשמור או להחליף משחקים, ולא ניתן לשנות דגלי מחיקה.
כל תוצאות מיון או סיווג ECO יהיו זמניות.

אתה יכול בקלות להפוך את מסד הנתונים לכתיבה שוב, על ידי סגירה ופתיחה מחדש שלו.

האם אתה באמת רוצה להפוך את מסד הנתונים הזה לקריאה בלבד?}

# Clear game dialog:
translate V ClearGameDialog {המשחק הזה השתנה.

האם אתה באמת רוצה להמשיך ולבטל את השינויים שנעשו בו?}

# Exit dialog:
translate V ExitDialog {האם אתה באמת רוצה לצאת מ-Scid?}
translate V ExitUnsaved {במסדי הנתונים הבאים יש שינויים במשחק שלא נשמרו. אם תצא עכשיו, השינויים האלה יאבדו.}

# Import window:
translate V PasteCurrentGame {הדבק את המשחק הנוכחי}
translate V ImportHelp1 {הזן או הדבק משחק בפורמט PGN במסגרת למעלה.}
translate V ImportHelp2 {כל שגיאה בייבוא המשחק תוצג כאן.}
translate V OverwriteExistingMoves {להחליף מהלכים קיימים?}

# ECO Browser:
translate V ECOAllSections {כל קטעי ECO}
translate V ECOSection {סעיף ECO}
translate V ECOSummary {סיכום עבור}
translate V ECOFrequency {תדירות של תת-קודים עבור}

# Opening Report:
translate V OprepReportFor {דווח עבור}
translate V OprepTitle {דוח פתיחה}
translate V OprepReport {דִוּוּחַ}
translate V OprepGenerated {נוצר על ידי}
translate V OprepStatsHist {סטטיסטיקה והיסטוריה}
translate V OprepStats {סטָטִיסטִיקָה}
translate V OprepStatAll {כל משחקי הדיווח}
translate V OprepStatBoth {שניהם דירגו}
translate V OprepStatSince {מֵאָז}
translate V OprepOldest {המשחקים העתיקים ביותר}
translate V OprepNewest {המשחקים הכי חדשים}
translate V OprepPopular {פופולריות נוכחית}
translate V OprepFreqAll {תדירות בכל השנים:}
translate V OprepFreq1   {בשנה אחת עד היום:}
translate V OprepFreq5   {ב-5 השנים עד היום:}
translate V OprepFreq10  {ב-10 השנים עד היום:}
translate V OprepEvery {פעם אחת בכל %u משחקים}
translate V OprepUp {עד %u%s מכל השנים}
translate V OprepDown {ירידה של %u%s מכל השנים}
translate V OprepSame {ללא שינוי מכל השנים}
translate V OprepMostFrequent {השחקנים התכופים ביותר}
translate V OprepMostFrequentOpponents {היריבים השכיחים ביותר}
translate V OprepRatingsPerf {דירוגים וביצועים}
translate V OprepAvgPerf {דירוגים וביצועים ממוצעים}
translate V OprepWRating {דירוג לבן}
translate V OprepBRating {דירוג שחור}
translate V OprepWPerf {ביצוע לבן}
translate V OprepBPerf {ביצועים שחורים}
translate V OprepHighRating {משחקים עם הדירוג הממוצע הגבוה ביותר}
translate V OprepTrends {מגמות תוצאות}
translate V OprepResults {אורכי תוצאות ותדרים}
translate V OprepLength {אורך המשחק}
translate V OprepFrequency {תֶדֶר}
translate V OprepWWins {לבן ניצח:}
translate V OprepBWins {שחור ניצח:}
translate V OprepDraws {ציור:}
translate V OprepWholeDB {מסד הנתונים כולו}
translate V OprepShortest {הנצחונות הקצרים ביותר}
translate V OprepMovesThemes {מהלכים ונושאים}
translate V OprepMoveOrders {הזז פקודות המגיעות למיקום הדוח}
translate V OprepMoveOrdersOne \
  {היה רק צו תנועה אחד שהגיע לעמדה הזו:}
translate V OprepMoveOrdersAll \
  {היו %u פקודות הזזה שהגיעו למיקום זה:}
translate V OprepMoveOrdersMany \
  {היו %u פקודות הזזה שהגיעו למיקום זה. %u העליון הם:}
translate V OprepMovesFrom {עובר מעמדת הדיווח}
translate V OprepMostFrequentEcoCodes {קודי ECO הנפוצים ביותר}
translate V OprepThemes {ערכות נושא מיקום}
translate V OprepThemeDescription {תדירות הנושאים ב-%u המהלכים הראשונים של כל משחק}
translate V OprepThemeSameCastling {טירה באותו צד}
translate V OprepThemeOppCastling {מול טירה}
translate V OprepThemeNoCastling {שני המלכים שחררו}
translate V OprepThemeKPawnStorm {סופת חייל המלך}
translate V OprepThemeQueenswap {קווינס החליפו}
translate V OprepThemeWIQP {מלכה מבודדת לבן}
translate V OprepThemeBIQP {מלכה מבודדת שחורה}
translate V OprepThemeWP567 {פאון לבן בדרגה 5/6/7}
translate V OprepThemeBP234 {פיון שחור בדרגה 2/3/4}
translate V OprepThemeOpenCDE {פתח את קובץ c/d/e}
translate V OprepTheme1BishopPair {רק בצד אחד יש זוג בישוף}
translate V OprepEndgames {משחקי סוף}
translate V OprepReportGames {דווח על משחקים}
translate V OprepAllGames    {כל המשחקים}
translate V OprepEndClass {חומר בסוף כל משחק}
translate V OprepTheoryTable {טבלת תיאוריה}
translate V OprepTableComment {נוצר מ-%u המשחקים בעלי הדירוג הגבוה ביותר.}
translate V OprepExtraMoves {מהלכי הערה נוספת בטבלת התיאוריה}
translate V OprepMaxGames {מקסימום משחקים בטבלת התיאוריה}
translate V OprepMergeMoves {מגבלת הזזה עבור משחקים ממוזגים}
translate V OprepMergeUnique {מיזוג רק משחקים ייחודיים}
translate V OprepViewHTML {הצג HTML}

# Player Report:
translate V PReportTitle {דוח שחקן}
translate V PReportColorWhite {עם החלקים הלבנים}
translate V PReportColorBlack {עם החלקים השחורים}
translate V PReportMoves {אחרי %s}
translate V PReportOpenings {פתחים}
translate V PReportClipbase {רוקן את בסיס הקליפים והעתק אליו משחקים תואמים}

# Piece Tracker window:
translate V TrackerSelectSingle {לחצן העכבר השמאלי בוחר את היצירה הזו.}
translate V TrackerSelectPair {לחצן העכבר השמאלי בוחר את היצירה הזו; הכפתור הימני בוחר גם את אחיו.}
translate V TrackerSelectPawn {לחצן העכבר השמאלי בוחר את המשכון הזה; כפתור ימין בוחר את כל 8 הרגלים.}
translate V TrackerStat {סטטיסטיקה}
translate V TrackerGames {% משחקים עם מעבר לריבוע}
translate V TrackerTime {% זמן בכל ריבוע}
translate V TrackerMoves {מהלכים}
translate V TrackerMovesStart {הזן את מספר המהלך שבו המעקב אמור להתחיל.}
translate V TrackerMovesStop {הזן את מספר המהלך שבו המעקב אמור להפסיק.}

# Game selection dialogs:
translate V SelectAllGames {כל המשחקים במסד הנתונים}
translate V SelectFilterGames {רק משחקים בפילטר}
translate V SelectTournamentGames {רק משחקים בטורניר הנוכחי}
translate V SelectOlderGames {רק משחקים ישנים יותר}

# Delete Twins window:
translate V TwinsNote {כדי להיות תאומים, שני משחקים חייבים לפחות את אותם שני שחקנים, וקריטריונים שתוכל להגדיר למטה. כאשר נמצא זוג תאומים, המשחק הקצר יותר נמחק. רמז: עדיף לבדוק איות במסד הנתונים לפני מחיקת תאומים, מכיוון שזה משפר את זיהוי תאומים.}
translate V TwinsCriteria {קריטריונים: משחקי תאומים חייבים להיות...}
translate V TwinsWhich {בדוק אילו משחקים}
translate V TwinsColors {אותם צבעי שחקן}
translate V TwinsEvent {אותו אירוע}
translate V TwinsSite {אותו אתר}
translate V TwinsRound {אותו סיבוב}
translate V TwinsYear {אותה שנה}
translate V TwinsMonth {אותו חודש}
translate V TwinsDay {אותו יום}
translate V TwinsResult {אותה תוצאה}
translate V TwinsECO {אותו קוד ECO}
translate V TwinsMoves {אותם מהלכים}
translate V TwinsPlayers {השוואת שמות שחקנים}
translate V TwinsPlayersExact {התאמה מדויקת}
translate V TwinsPlayersPrefix {4 האותיות הראשונות בלבד}
translate V TwinsWhen {בעת מחיקת משחקי תאומים}
translate V TwinsSkipShort {התעלם מכל המשחקים שאורכם מתחת ל-5 מהלכים}
translate V TwinsUndelete {תחילה בטל את המחיקה של כל המשחקים}
translate V TwinsSetFilter {הגדר מסנן לכל משחקי התאומים שנמחקו}
translate V TwinsComments {שמור תמיד משחקים עם הערות}
translate V TwinsVars {שמור תמיד משחקים עם וריאציות}
translate V TwinsDeleteWhich {מחק את המשחק}
translate V TwinsDeleteShorter {משחק קצר יותר}
translate V TwinsDeleteOlder {מספר משחק קטן יותר}
translate V TwinsDeleteNewer {מספר משחק גדול יותר}
translate V TwinsDelete {מחק משחקים}

# Name editor window:
translate V NameEditType {סוג השם לעריכה}
translate V NameEditSelect {משחקים לעריכה}
translate V NameEditReplace {לְהַחלִיף}
translate V NameEditWith {עִם}
translate V NameEditMatches {התאמות: הקש Ctrl+1 עד Ctrl+9 כדי לבחור}
translate V NameEditWildcard {תו כללי לשמות: * = כל תווים (1* = מתחיל ב-1, *Whelan = מסתיים ב-Whelan)}

# Check games window:
translate V CheckGames {בדוק משחקים}
translate V CheckGamesWhich {בדוק משחקים}
translate V CheckAll {כל המשחקים}
translate V CheckSelectFilterGames {רק משחקים בפילטר}

# Classify window:
translate V Classify {לסווג}
translate V ClassifyWhich {ECO-סיווג אילו משחקים}
translate V ClassifyAll {כל המשחקים (החלף קודי ECO ישנים)}
translate V ClassifyYear {כל המשחקים ששיחקו בשנה האחרונה}
translate V ClassifyMonth {כל המשחקים ששיחקו בחודש האחרון}
translate V ClassifyNew {רק משחקים ללא קוד ECO עדיין}
translate V ClassifyCodes {קודי ECO לשימוש}
translate V ClassifyBasic {קודים בסיסיים בלבד ("B12", ...)}
translate V ClassifyExtended {הרחבות Scid ("B12j", ...)}
translate V ClassifyResult {סיווג ECO הושלם: משחק(ים) של $result עודכנו.}

# Compaction:
translate V NameFile {קובץ שם}
translate V GameFile {קובץ משחק}
translate V Names {שמות}
translate V Unused {לא בשימוש}
translate V SizeKb {גודל (kb)}
translate V CurrentState {מצב נוכחי}
translate V AfterCompaction {לאחר דחיסה}
translate V CompactNames {קובץ שמות קומפקטי}
translate V CompactGames {קובץ משחק קומפקטי}
translate V NoUnusedNames "אין שמות שאינם בשימוש, כך שקובץ השמות כבר דחוס במלואו."
translate V NoUnusedGames "קובץ המשחק כבר דחוס לחלוטין."
translate V GameFileCompacted {קובץ המשחק עבור מסד הנתונים נדחס.}

# Sorting:
translate V SortCriteria {קריטריונים}
translate V AddCriteria {הוסף קריטריונים}
translate V CommonSorts {מיונים נפוצים}
translate V Sort {סוּג}

# Exporting:
translate V AddToExistingFile {הוסף משחקים לקובץ קיים}
translate V ExportComments {ייצא הערות}
translate V ExportVariations {ייצוא וריאציות}
translate V IndentComments {הערות הזחה}
translate V IndentVariations {וריאציות של הזחה}
translate V ExportColumnStyle {סגנון עמודה (מהלך אחד בכל שורה)}
translate V ExportSymbolStyle {סגנון הערות סמלי:}
translate V ExportStripMarks {הסר ריבוע/סימון חץ\nקודים מהערות}
translate V OptionsExportEol {סיום שורה:}
translate V OptionsExportEolNative {יָלִיד}
translate V OptionsPGNExport {יצוא PGN}
translate V OptionsTagOrderIntro {סדר תגי ה-PGN הנותרים בעת כתיבת משחק. רשימת שבעת התגים נכתבת תמיד ראשונה, לפי תקן PGN.}
translate V OptionsTagOrderStr {סגל שבע תגים (קבוע): אירוע, אתר, תאריך, עגול, לבן, שחור, תוצאה}
translate V OptionsTagOrderWhite {דירוג לבן}
translate V OptionsTagOrderBlack {דירוג שחור}
translate V OptionsTagOrderOthers {תגים אחרים}
translate V OptionsTagOrderSort {מיין תגים אחרים בסדר אלפביתי (אחרת בסדר המקורי)}
translate V Up {לְמַעלָה}
translate V Down {לְמַטָה}

# Goto game/move dialogs:
translate V LoadGameNumber {הזן את מספר המשחק לטעינה:}
translate V GotoMoveNumber {עבור למספר העברה:}

# Copy games dialog:
translate V CopyAllGames {העתק את כל המשחקים ל}
translate V CopyGames {העתק משחקים}
translate V CopyConfirm {האם אתה באמת רוצה להעתיק
 המשחקים המסוננים [::utils::thousands $nGamesToCopy]
 במסד הנתונים "$fromName"
 למסד הנתונים "$targetName"?}
translate V CopyErr {לא ניתן להעתיק משחקים}
translate V CopyErrSource {מסד הנתונים של המקור}
translate V CopyErrTarget {מסד הנתונים היעד}
translate V CopyErrNoGames {אין משחקים בפילטר שלו}
translate V CopyErrReadOnly {הוא לקריאה בלבד}
translate V CopyErrNotOpen {אינו פתוח}

# Colors:
translate V LightSquares {ריבועים בהירים}
translate V DarkSquares {ריבועים כהים}
translate V PickColorFromScreen {בחר צבע מהמסך}
translate V SaveCurrentColors {שמור את הצבעים הנוכחיים}
translate V SaveCurrentColorsHint {הוסף את צבעי הלוח הנוכחיים לרשימה המוגדרת מראש}
translate V RemoveSavedColor {הסר את הגדרת הצבע שנשמרה מראש}
translate V ColorPresetExists {הצבעים האלה כבר שמורים כ-%d מוגדר מראש}
translate V SelectedSquares {ריבועים נבחרים}
translate V SuggestedSquares {הצעות להזיז ריבועים}
translate V WhitePieces {חתיכות לבנות}
translate V BlackPieces {חתיכות שחורות}
translate V WhiteBorder {גבול לבן}
translate V BlackBorder {גבול שחור}

# Novelty window:
translate V FindNovelty {מצא חידוש}
translate V Novelty {טְרִיוּת}
translate V NoveltyInterrupt {חיפוש חידושים הופסק}
translate V NoveltyNone {לא נמצא חידוש למשחק הזה}
translate V NoveltyHelp {Scid ימצא את המהלך הראשון של המשחק הנוכחי שמגיע למיקום שלא נמצא במסד הנתונים שנבחר או בספר הפתיחות של ECO.}

# Sounds configuration:
translate V SoundsFolder {תיקיית קבצי קול}
translate V SoundsFolderHelp {התיקיה צריכה להכיל את הקבצים King.wav, a.wav, 1.wav וכו'}
translate V SoundsTheme {נושא סאונד}
translate V SoundsThemeDefault {ברירת מחדל (Scid)}
translate V SoundsThemeHelp {צלילי תנועה/אירוע מגיעים מהנושא שנבחר. כדי להוסיף ערכת נושא מותאמת אישית, העתק תיקייה של הצלילים שלך לספריית ערכות הנושא.}
translate V SoundsAnnounceOptions {הזז אפשרויות הודעה}
translate V SoundsAnnounceNew {הכריזו על מהלכים חדשים תוך כדי ביצוע}
translate V SoundsMoveSoundOnly {הזזת צליל בלבד (השבת הודעות)}
translate V SoundsAnnounceForward {הכריז על מהלכים כאשר אתה מתקדם מהלך אחד}
translate V SoundsAnnounceBack {הכריז בעת נסיגה או הזזה אחורה מהלך אחד}
translate V SoundsAnnotationCues {רמזים קוליים להערות (!!, !, !?, ?!, ?, ??) והערות בעת התקדמות}
translate V SoundsSoundDisabled {Scid לא הצליח למצוא את חבילת השמע Snack בעת ההפעלה;\nהסאונד מושבת.}

# Upgrading databases:
translate V Upgrading {משדרג}
translate V ConfirmOpenNew {זהו מסד נתונים בפורמט ישן (Scid 3) שלא ניתן לפתוח ב-Scid 4, אבל כבר נוצרה גרסה בפורמט חדש (Scid 4).

האם ברצונך לפתוח את הגרסה החדשה של מסד הנתונים בפורמט?}
translate V ConfirmUpgrade {זהו מסד נתונים בפורמט ישן (Scid 3). יש ליצור גרסה בפורמט חדש של מסד הנתונים לפני שניתן יהיה להשתמש בו ב-Scid 4.

השדרוג ייצור גרסה חדשה של מסד הנתונים ולאחר מכן יסיר את הקבצים המקוריים.

זה עשוי לקחת זמן מה, אבל זה צריך להיעשות רק פעם אחת. אתה יכול לבטל אם זה לוקח יותר מדי זמן.

האם אתה רוצה לשדרג את מסד הנתונים הזה עכשיו?}

# Recent files options:
translate V RecentFilesMenu {מספר הקבצים האחרונים בתפריט קובץ}
translate V RecentFilesExtra {מספר הקבצים האחרונים בתפריט משנה נוסף}

# My Player Names options:
translate V MyPlayerNamesDescription {הזן רשימה של שמות שחקנים מועדפים למטה, שם אחד בכל שורה. תווים כלליים (למשל "?" עבור כל תו בודד, "*" עבור כל רצף של תווים) מותרים.
בכל פעם שמשחק עם שחקן ברשימה נטען, לוח השחמט של החלון הראשי יסובב במידת הצורך כדי להציג את המשחק מנקודת המבט של השחקן הזה.}

# Computer Tournament:
translate V configComp {הגדר את הטורניר}
translate V Tournament {טוּרנִיר}
translate V Available {זָמִין}
translate V Selected {נִבחָר}
translate V RoundRobin {רובין עגול}
translate V Gauntlet {כְּפָפַת שִׁריוֹן}
translate V CompGameNext {המשחק הבא:}
translate V TimeperGame {זמן ל\nמשחק}
translate V TimeperMove {זמן לכל תנועה}
translate V compStoreTime {זמן חנות:}
translate V Clock {שָׁעוֹן}
translate V compConcurrent {משחקים במקביל:}
translate V compShowBoards {הצג לוחות}
translate V compCarousel {מערכת קרוסלה}
translate V compSaveEval {שמור הערכה}
translate V compCanceledGames {משחקים שבוטלו או פג פסק זמן:}
translate V Replay {מִשְׂחָק חוֹזֵר}
translate V compStart {הַתחָלָה}
translate V compSave {שמור אחרי כל משחק}
translate V compStop {עצור לאחר סיום המעשה. מִשְׂחָק}
translate V compRunning {הטורניר בעיצומו}
translate V Restart {הפעל מחדש}
translate V compFinished {הטורניר הסתיים}
translate V compStopped {הטורניר הופסק}
translate V compForceDraw {כוח ציור}
translate V compForceResign {להכריח להתפטר}
translate V compAfterMove {לאחר המעבר:}
translate V compNumMoves {מספר מהלכים:}
translate V compScoreLess {ציון <:}
translate V compScoreGreater {ציון >:}
translate V compRepeatReverse {חזור הפוך}

#Coach
translate V showblunderexists {להראות טעות קיימת}
translate V showblundervalue {להראות ערך טעות}
translate V showscore {להראות ציון}
translate V coachgame {משחק מאמן}
translate V white {לָבָן}
translate V black {שָׁחוֹר}
translate V both {שְׁנֵיהֶם}
translate V configurePlayEngine {משחק מול מנוע}
translate V UseChessClock {השתמש בשעון שחמט}
translate V Play {לְשַׂחֵק}
translate V Noblunder {בלי טעות}
translate V blunder {לְפַשֵׁל}
translate V Noinfo {-- אין מידע --}
translate V moveblunderthreshold {המעבר הוא טעות אם ההפסד גדול מ}
translate V limitanalysis {להגביל את זמן ניתוח המנוע}
translate V seconds {שניות}
translate V Abort {לְהַפִּיל}
translate V Resume {קוֹרוֹת חַיִים}
translate V OutOfOpening {מחוץ לפתיחה}
translate V NotFollowedLine {לא הלכת על הקו}
translate V DoYouWantContinue {האם אתה רוצה להמשיך?}
translate V CoachIsWatching {המאמן צופה}
translate V Ponder {חשיבה קבועה}
translate V LimitELO {הגבל את חוזק ה-ELO}
translate V DubiousMovePlayedTakeBack {מהלך מפוקפק שיחק, האם אתה רוצה לקחת בחזרה?}
translate V WeakMovePlayedTakeBack {מהלך חלש שיחק, האם אתה רוצה לקחת בחזרה?}
translate V BadMovePlayedTakeBack {מהלך רע שיחק, האם אתה רוצה לקחת בחזרה?}
translate V Iresign {אני מתפטר}
translate V ResultSaved {התוצאה נשמרה}
translate V yourmoveisnotgood {המהלך שלך לא טוב}
translate V EndOfVar {סוף וריאציה}
translate V Openingtrainer {מאמן פתיחה}
translate V DisplayCM {הצג מהלכי מועמדים}
translate V DisplayCMValue {מועמד לתצוגה מזיז ערך}
translate V DisplayOpeningStats {הצג סטטיסטיקה}
translate V ShowReport {הצג דוח}
translate V NumberOfGoodMovesPlayed {מהלכים טובים שיחק}
translate V NumberOfDubiousMovesPlayed {שיחקו מהלכים מפוקפקים}
translate V NumberOfMovesPlayedNotInRepertoire {מהלכים שמושמעים לא ברפרטואר}
translate V NumberOfTimesPositionEncountered {פעמים שנתקל בעמדה}
translate V PlayerBestMove  {אפשר רק את המהלכים הטובים ביותר}
translate V OpponentBestMove {היריב משחק את המהלכים הטובים ביותר}
translate V OnlyFlaggedLines {רק קווים מסומנים}
translate V resetStats {אפס סטטיסטיקה}
translate V Repertoiretrainingconfiguration {תצורת אימון רפרטוארי}
translate V Loadingrepertoire {טוען רפרטואר}
translate V Movesloaded {המהלכים נטענו}
translate V Repertoirenotfound {הרפרטואר לא נמצא}
translate V Openfirstrepertoirewithtype {פתח תחילה מסד נתונים רפרטוארי עם סמל/סוג מוגדר בצד ימין}
translate V Movenotinrepertoire {זז לא ברפרטואר}
translate V PositionsInRepertoire {תפקידים ברפרטואר}
translate V PositionsNotPlayed {עמדות לא שיחקו}
translate V PositionsPlayed {עמדות שיחק}
translate V Success {הַצלָחָה}
translate V DubiousMoves {מהלכים מפוקפקים}
translate V OutOfRepertoire {OutOfRepertoire}
translate V ConfigureTactics {הגדר טקטיקות}
translate V ResetScores {אפס ציונים}
translate V LoadingBase {בסיס טעינה}
translate V Tactics {טַקטִיקָה}
translate V ShowSolution {הצג פתרון}
translate V NextExercise {התרגיל הבא}
translate V PrevExercise {תרגיל קודם}
translate V StopTraining {תפסיק להתאמן}
translate V Next {הַבָּא}
translate V ResettingScore {איפוס ציון}
translate V LoadingGame {טוען משחק}
translate V MateFound {בן זוג נמצא}
translate V BestSolutionNotFound {הפתרון הטוב ביותר לא נמצא!}
translate V MateNotFound {בן זוג לא נמצא}
translate V ShorterMateExists {בן זוג נמוך יותר קיים}
translate V ScorePlayed {ניקוד שיחק}
translate V Expected {צָפוּי}
translate V ChooseTrainingBase {בחר בסיס אימונים}
translate V Thinking {חֲשִׁיבָה}
translate V AnalyzeDone {הניתוח נעשה}
translate V WinWonGame {ניצחון זכה במשחק}
translate V TacticsEngineStartFail {לא ניתן היה להפעיל את מנוע הטקטיקה: %s}
translate V TacticsEngineGone {מנוע הטקטיקה נעצר: %s}
translate V TacticsNoAssessment {המנוע לא החזיר הערכה לעמדה הזו}
translate V Lines {קווים}
translate V ConfigureUCIengine {Configure UCI engine}
translate V SpecificOpening {פתיחה ספציפית}
translate V StartNewGame {התחל משחק חדש}
translate V Opening {פְּתִיחָה}
translate V StartFromCurrentPosition {התחל מהמיקום הנוכחי}
translate V ShowDigitalClock {Show digital clock}
translate V ClockFromGame {Start from the time recorded in the game}
translate V ClocksContinued {Clocks continued from the game}
translate V ClocksRestarted {Clocks restarted}
translate V FixedDepth {עומק קבוע}
translate V Nodes {צמתים}
translate V Depth {עוֹמֶק}
translate V Time {זְמַן}
translate V SecondsPerMove {שניות לכל מהלך}
translate V Engine {מָנוֹעַ}
translate V TimeMode {מצב זמן}
translate V TimeBonus {זמן + בונוס}
translate V TimeMin {דקה}
translate V TimeSec {שניות}
translate V AllExercisesDone {כל התרגילים בוצעו}
translate V FindOpeningErrors {מצא שגיאות פתיחה}
translate V MarkTacticalExercises {סמן תרגילים טקטיים}
translate V UseBook {השתמש בספר}
translate V MultiPV {וריאציות מרובות}
translate V Hash {זיכרון חשיש}
translate V OwnBook {השתמש בספר מנוע}
translate V BookFile {ספר פתיחה}
translate V AddScoreToShortAnnotations {הוסף ניקוד להערות}
translate V AddScoreToAllMoves {הוסף ניקוד לכל המהלכים}
translate V Export {יְצוּא}
translate V BookPartiallyLoaded {הספר נטען חלקית}
# Opening names used in tacgame.tcl
translate V Reti {רטי}
translate V English {אַנגְלִית}
translate V d4Nf6Miscellaneous {1.d4 Nf6 שונות}
translate V Trompowsky {טרמפובסקי}
translate V Budapest {בודפשט}
translate V OldIndian {הודי ישן}
translate V BenkoGambit {בנקו גמביט}
translate V ModernBenoni {בנוני מודרני}
translate V DutchDefence {הגנה הולנדית}
translate V Scandinavian {סקנדינבי}
translate V AlekhineDefence {אלכין ההגנה}
translate V Pirc {פירק}
translate V CaroKann {קארו-קאן}
translate V CaroKannAdvance {קארו-קאן אדוונס}
translate V Sicilian {סיציליאני}
translate V SicilianAlapin {אלפין הסיציליאני}
translate V SicilianClosed {סיציליאני סגור}
translate V SicilianRauzer {ראוזר סיציליאנית}
translate V SicilianDragon {דרקון סיציליאני}
translate V SicilianScheveningen {סכוונינגן סיציליאנית}
translate V SicilianNajdorf {סיציליאנית ניידורף}
translate V OpenGame {משחק פתוח}
translate V Vienna {וינה}
translate V KingsGambit {גמביט המלך}
translate V RussianGame {משחק רוסי}
translate V ItalianTwoKnights {איטלקי/שני אבירים}
translate V Spanish {סְפָרַדִית}
translate V SpanishExchange {בורסה ספרדית}
translate V SpanishOpen {ספרדית הפתוחה}
translate V SpanishClosed {ספרדית סגורה}
translate V FrenchDefence {ההגנה הצרפתית}
translate V FrenchAdvance {מקדמה צרפתית}
translate V FrenchTarrasch {טאראש צרפתי}
translate V FrenchWinawer {Winawer צרפתי}
translate V FrenchExchange {בורסה צרפתית}
translate V QueensPawn {המשכון של המלכה}
translate V Slav {סלאב}
translate V QGA {QGA}
translate V QGD {QGD}
translate V QGDExchange {QGD Exchange}
translate V SemiSlav {חצי סלאבית}
translate V QGDwithBg5 {QGD עם Bg5}
translate V QGDOrthodox {QGD אורתודוקסי}
translate V Grunfeld {גרינפלד}
translate V GrunfeldExchange {בורסת גרינפלד}
translate V GrunfeldRussian {גרינפלד רוסי}
translate V Catalan {קטלאנית}
translate V CatalanOpen {קטלאנית פתוחה}
translate V CatalanClosed {קטלאנית סגורה}
translate V QueensIndian {המלכה הודית}
translate V NimzoIndian {נימזו-הודי}
translate V NimzoIndianClassical {נמזו-הודי קלאסי}
translate V NimzoIndianRubinstein {נימזו-הודי רובינשטיין}
translate V KingsIndian {הודי של המלך}
translate V KingsIndianSamisch {סמיש ההודית של המלך}
translate V KingsIndianMainLine {הקו הראשי של המלך ההודי}

# FICS
translate V ConfigureFics {הגדר את FICS}
translate V FICSGuest {התחבר כאורח}
translate V FICSServerPort {יציאת שרת}
translate V FICSServerAddress {כתובת IP}
translate V FICSRefresh {לְרַעֲנֵן}
translate V FICSTimesealPort {נמל טיימס}
translate V FICSSilence {מסנן קונסולה}
translate V FICSOffers {הצעות}
translate V FICSConsole {לְנַחֵם}
translate V FICSGames {משחקים}
translate V FICSUnobserve {תפסיק לצפות במשחק}
translate V FICSProfile {הצג את ההיסטוריה והפרופיל שלך}
translate V FICSRelayedGames {משחקי ממסר}
translate V FICSFindOpponent {מצא יריב}
translate V FICSTakeback {חזרה}
translate V FICSTakeback2 {חזרה 2}
translate V FICSInitTime {זמן התחלתי (דקות)}
translate V FICSIncrement {הגדלה (שנייה)}
translate V FICSRatedGame {משחק מדורג}
translate V FICSAutoColour {אוֹטוֹמָטִי}
translate V FICSManualConfirm {לאשר באופן ידני}
translate V FICSFilterFormula {סינון עם נוסחה}
translate V FICSIssueSeek {חיפוש נושא}
translate V FICSChallenge {אֶתגָר}
translate V FICSAccept {האם אתה מקבל?}
translate V FICSDecline {יְרִידָה}
translate V FICSColour {צֶבַע}
translate V FICSSend {לִשְׁלוֹחַ}
translate V FICSConnect {לְחַבֵּר}
translate V FICSdefaultuservars {השתמש במשתני ברירת מחדל}
translate V FICSObserveconfirm {האם אתה רוצה לצפות במשחק}
translate V FICSpremove {הפעל premove}
translate V FICSObserve {לִצְפּוֹת}
translate V FICSRatedGames {משחקים מדורגים}
translate V FICSUnratedGames {משחקים לא מדורגים}
translate V FICSRated {מדורג}
translate V FICSUnrated {לא מדורג}
translate V FICSRegisteredPlayer {שחקן רשום בלבד}
translate V FICSFreePlayer {שחקן חינם בלבד}
translate V FICSNetError {שגיאת רשת\nלא ניתן להתחבר}
translate V OptionsFICS {FICS}
translate V FICSTerminalColor {צבע טרמינל}
translate V FICSTextColor {צבע טקסט}

# Game review

# Correspondence Chess Dialogs:
translate V CCDlgCGeneraloptions {אפשרויות כלליות}
translate V CCDlgLoginName  {שם כניסה:}
translate V CCDlgPassword   {סִיסמָה:}
translate V CCDlgShowPassword {הצג סיסמה}

# Rotate the board (board context menu)
translate V IERotate  {לְסוֹבֵב}

translate V Board {לוּחַ}
translate V showGameInfo {הצג מידע על המשחק}
translate V autoResizeBoard {שינוי גודל אוטומטי של הלוח}
translate V DockTop {העבר למעלה}
translate V DockBottom {עברו למטה}
translate V DockLeft {זז שמאלה}
translate V DockRight {זז ימינה}
translate V Undock {בטל עגינה}
translate V Dock {עגינה}

# Switcher window
translate V AboutDatabase {על מאגר מידע זה}
translate V ChangeIcon {בחר סמל מסד נתונים...}
translate V NewGameListWindow {חלון רשימת משחקים חדש}
translate V LoadatStartup {טען בעת ההפעלה}

# Gamelist window
translate V ShowHideDB {הצג/הסתר מסדי נתונים}
translate V ChangeFilter {שנה מסנן}
translate V ChangeLayout {טען/שמור/שנה קריטריוני מיון ופריסה של עמודות}
translate V ShowHideStatistic {הצג/הסתר נתונים סטטיסטיים}
translate V BoardFilter {הצג רק משחקים התואמים את עמדת הלוח הנוכחית}
translate V CopyGameTo {העתק את המשחק אל}
translate V FindBar {מצא את בר}
translate V FindCurrentGame {מצא את המשחק הנוכחי}
translate V DeleteGame {מחק את המשחק}
translate V UndeleteGame {בטל מחיקת משחק}
translate V ResetSort {אפס מיון}
translate V LayoutExists {הפריסה '%s' כבר קיימת.}
translate V ConfirmDeleteLayout {האם אתה בטוח שברצונך למחוק את הפריסה '%s'?}
translate V NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate V ConfirmStripGames {להסיר הערות מ-%d משחקים נבחרים?}

translate V ConvertNullMove {המר מהלכים אפסים להערות}
translate V ExportNagComments {כתוב סמלים Lichess מתעלמים (מהלך טוב יותר, מהלך גרוע יותר...) כהערות}
translate V SetupBoard {לוח התקנה}
translate V Rotate {לְסוֹבֵב}
translate V SwitchColors {החלף צבעים}
translate V FlipBoard {Flip Board}
translate V Board3D {לוח תלת מימד}
translate V Board3DReset {אִתחוּל}
translate V Board3DResetTip {אפס את המצלמה לתצוגת ברירת המחדל}
translate V Board3DZoomIn {לְהִתְמַקֵד}
translate V Board3DZoomOut {זום אאוט}
translate V Board3DDragToRotate {גרור כדי לסובב}
translate V Board3DScrollToZoom {גלול להגדלה}
translate V ImportPGN {ייבוא משחק PGN}
translate V ImportingFiles {ייבוא קבצי PGN פנימה}
translate V ImportingFrom {מייבא מ}
translate V ImportingIn {ייבא משחקים פנימה}
translate V ChessBaseDatabases {מסדי נתונים של ChessBase}
translate V ExportToChessBase {ייצוא ל-ChessBase}
translate V ChessBaseExportNote {יוצר מסד נתונים של ChessBase בפורמט 2CBH, שנפתח ב-ChessBase 17 (2022) ואילך.}
translate V ExportingTo {מייצא ל}
translate V Exported {מְיוּצָא}
translate V ExportLeftOut {בחוץ, ChessBase לא יכולה לאחסן אותם: %d תגים, %d NAGs מיותרים, %d ריבועים או חיצים שאינם ירוקים, צהובים או אדומים.}
translate V ImportExportFolderTitle {ייבוא ​​או ייצוא מסדי נתונים}
translate V SourceFolder {תיקיית מקור:}
translate V DestinationFolder {תיקיית יעד:}
translate V KeepFolderStructure {שמור על מבנה התיקיות}
translate V KeepFolderStructureHelp {כל תיקיית משנה של המקור מקבלת את אותה תיקיית משנה ביעד.}
translate V AllInOneFolder {הכל בתיקייה אחת}
translate V AllInOneFolderHelp {כל מסד נתונים נכנס ישירות לתיקיית היעד; שמות חוזרים ונשנים מקבלים _2, _3...}
translate V ConvertFolderNote {כל קובץ .pgn, .2cbh ו-.cbh, כולל תיקיות משנה, הופך למסד נתונים חדש של Scid (.si5). מסדי נתונים שכבר נמצאים ביעד נותרים ללא נגיעה.}
translate V FolderImport {ייבוא: קבצי PGN ו-ChessBase הופכים לבסיסי נתונים Scid}
translate V FolderExport {ייצוא: מסדי נתונים של Scid הופכים למסד נתונים של ChessBase (2CBH)}
translate V ExportFolderNote {כל מסד נתונים של Scid (.si5), כולל תיקיות משנה, הופך למסד נתונים חדש של ChessBase (.2cbh). מסדי נתונים שכבר נמצאים ביעד נותרים ללא נגיעה.}
translate V Convert {לְהַמִיר}
translate V ChooseBothFolders {בחר תיקיית מקור קיימת ותיקיית יעד קיימת.}
translate V AlreadyExistsSkipped {דילג, כבר קיים}
translate V CannotRemoveFile {לא ניתן להסיר קובץ מסד נתונים חלקי:}
translate V ConvertFolderDone {מסדי נתונים שנוצרו: %d, דילוג: %d, נכשל: %d.}
translate V PgnAndChessBase {קבצי PGN ו-ChessBase}
translate V ImportErrorsWarnings {שגיאות/אזהרות:}
translate V NoImportErrorsWarnings {ללא שגיאות או אזהרות.}
translate V UseLastTag {השתמש בתגיות\nהמשחק האחרון}
translate V Random {אַקרַאִי}
translate V BackToMainline {חזור לקו הראשי}
translate V LeaveVariant {השאר גרסה}
translate V Autoplay {הפעלה אוטומטית}
translate V ShowHideCoords {הצג/הסתר קוורד.}
translate V ShowHideEvalBar {הצג/הסתר סרגל הערכה}
translate V ShowHideMaterial {הצג/הסתר חומר}
translate V SelectMarker {בחר מרקר}
translate V FullScreen {מסך מלא}
translate V FilterStatistic {סנן סטטיסטיקה}
translate V MakeCorrections {בצע תיקונים}
translate V Surnames {שמות משפחה}
translate V Ambiguous {דוּ מַשְׁמָעִי}

#Preferences Dialog
translate V OptionsToolbar "סרגל כלים"
translate V OptionsBoard "לוח שחמט"
translate V OptionsAnalysis {אָנָלִיזָה}
translate V OptionsSearch {לְחַפֵּשׂ}
translate V OptionsSearchKeepAbove {השאר חלונות חיפוש מעל החלון הראשי}
translate V OptionsSearchCloseAfter {סגור חלון חיפוש לאחר חיפוש}
translate V OptionsMisc {שונות}
translate V OptionsQuickFindOwnRow {מקם סרגל חיפוש מהיר בשורה משלו}
translate V OptionsQuickFindOwnRowDesc {הצג את שורת החיפוש 'חיפוש מהיר' בשורה נפרדת מתחת לשורת התפריטים במקום לצד עזרה בסרגל העליון.}
translate V OptionsEvalBarRange {טווח סרגל הערכה}
translate V OptionsBoardSize "גודל לוח"
translate V OptionsBoardPieces "סגנון חתיכה"
translate V OptionsInternationalization "בִּנאוּם"
translate V OptionsTablebaseDir "בחר עד 4 תיקיות בסיס שולחן:"

# Evaluation bar
translate V BestMoveArrow "חץ התנועה הטוב ביותר"
translate V NewLocalEngine "+ מנוע חדש..."

# Batch Annotate
translate V BatchAnnotate {הערת אצווה}
translate V BatchEngineSelection {בחירת מנוע}
translate V BatchChessEngine {מנוע שחמט:}
translate V BatchNumberOfInstances {מספר מופעים:}
translate V BatchTimePerMove {זמן לכל מהלך (שנייה):}
translate V BatchAnnotateBlunders {הערות על טעויות בלבד}
translate V BatchBlunderThreshold {סף טעות:}
translate V BatchVariationLength {אורך וריאציה (מהלכים):}
translate V BatchOpeningBook {ספר פתיחה}
translate V BatchUseBook {השתמש בספר}
translate V BatchAnnotateVariations {הערה וריאציות}
translate V BatchShortAnnotations {הערות קצרות}
translate V BatchAddScoreToShort {הוסף ניקוד להערות קצרות}
translate V BatchClearOld {נקה הערות וגרסאות ישנות}
translate V BatchInitializingEngines {אתחול מנועים...}
translate V BatchAnalyzingGames {מנתח משחקים...}
translate V BatchProgress {התקדמות הערות אצווה}
translate V BatchComplete {הערת אצווה הושלמה!}
translate V BatchCancelled {הערת אצווה בוטלה}
translate V BatchStart {הַתחָלָה}
translate V BatchCancel {לְבַטֵל}
translate V BatchCompleted {הושלם}
translate V BatchGames {משחקים}
translate V BatchProcessed {מְעוּבָּד}
translate V BatchUnscoredPlies {חצאי מהלכים ללא הכרעה: %s}
translate V TablebaseWindow {חלון בסיס שולחן}
translate V TBWinMoves {--- מהלכים מנצחים ---}
translate V TBDrawMoves {--- ציור מהלכים ---}
translate V TBLossMoves {--- מהלכים מפסידים ---}
translate V TBUnknownMoves {--- מהלכים לא ידועים ---}
translate V TBNoMoves {לא נמצאו מהלכים חוקיים.}
translate V TBTooMany {יותר מדי חתיכות. בסיס השולחן של ליצ'ס תומך בעד 7 חלקים.}
translate V TBQuerying {מחפש את ממשק API של Lichess...}
translate V TBError {שגיאה בהפעלת תלתל לשאילתה של Lichess.}
translate V TBQueryError {תגובה לא חוקית מממשק API של tablebase.}
translate V TBNotFound {המיקום לא נמצא בבסיס הטבלה או בשגיאת API.}
translate V TBCategory {קטגוריית תפקיד:}
translate V TBTrainingHidden {(מצב אימון; התוצאות מוסתרות)}
translate V TBRefresh {לְרַעֲנֵן}
translate V TBLookupTitle {בדיקת בסיס טבלה}
translate V TBResultTitle {Lichess תוצאת בסיס הטבלה של המשחק}
translate V TBPosition {מַצָב:}
translate V TBBestMove {המהלך הטוב ביותר: %s}
translate V TBLookupFailed {כשל בשאילתת בסיס הטבלה: %s}
translate V TBEmptyResponse {בסיס הטבלה החזיר תגובה ריקה.\n\nזה בדרך כלל אומר שהבקשה נחסמה (פרוקסי, חומת אש או אנטי וירוס) או שהחיבור לרשת נכשל. אנא נסה שוב.}
translate V TBUnexpectedResponse {תגובה לא צפויה מבסיס הטבלה:}
translate V TBNoCategory {לא ניתן היה לקרוא את תגובת בסיס הטבלה (ללא שדה קטגוריה):}
translate V TBWin {עמדה זו **מנצחת** עבור %s.}
translate V TBWinDTZ {ניתן לזכות בעמדה בחצי מהלכים %s למהלך הלכידה או הפיון הבא.}
translate V TBWinMate {זוג בכפייה בחצי מהלכים %s.}
translate V TBLoss {עמדה זו **מפסידה** עבור %s (זכייה עבור %s).}
translate V TBLossDTZ {%s יכול לנצח בחצי מהלכים %s למהלך הלכידה או הפיון הבא.}
translate V TBLossMate {%s יש בן זוג כפוי %s חצי מהלכים.}
translate V TBDraw {עמדה זו היא **תיקו** עם משחק מושלם.}
translate V TBCursedWin {עמדה זו היא **זכייה מקוללת** עבור %s.}
translate V TBCursedWinWhy {בעוד טכנית מנצח, כלל 50 המהלכים יושג לפני ההמרה אלא אם היריב יעשה טעות.}
translate V TBBlessedLoss {עמדה זו היא **הפסד מבורך** עבור %s.}
translate V TBBlessedLossWhy {תוך כדי הפסד טכנית, %s יכול לכפות תיקו לפי כלל 50 המהלכים עם הגנה מושלמת.}
translate V TBMaybeWin {עמדה זו היא **סבירות ניצחון** עבור %s (ניתוח חלקי של 8 אנשים).}
translate V TBMaybeWinWhy {ניתוח בסיס הטבלה אינו שלם עבור עמדה זו של 8 אנשים, אך הנתונים הזמינים מצביעים על עמדה מנצחת.}
translate V TBMaybeLoss {עמדה זו היא **הפסד סביר** עבור %s (ניתוח חלקי של 8 אנשים).}
translate V TBMaybeLossWhy {ניתוח בסיס הטבלה אינו שלם עבור עמדה זו של 8 אנשים, אך הנתונים הזמינים מצביעים על עמדה מפסידה.}
translate V TBDistanceToConversion {מרחק להמרה: %s חצי מהלכים.}
translate V TBOutsideCoverage {מיקום זה נמצא מחוץ לכיסוי בסיס השולחן.}
translate V TBSyzygyWin {עמדה זו **מנצחת** עבור %s, אך כלל 50 המהלכים עשוי לאפשר תיקו.}
translate V TBSyzygyWinWhy {המרחק של בסיס הטבלה ללכידה או מהלך הפיון הבא מעוגל, כך שהוא לא יכול לדעת אם הניצחון מגיע בזמן.}
translate V TBSyzygyLoss {עמדה זו **מפסידה** עבור %s, אך כלל 50 המהלכים עשוי לאפשר תיקו.}
translate V TBSyzygyLossWhy {המרחק של בסיס הטבלה ללכידה או מהלך הפיון הבא מעוגל, כך שהוא לא יכול לדעת אם %s מנצח בזמן.}

# ICCF (International Correspondence Chess Federation)
menuText V ToolsTrainICCF "שחקו ב-ICCF" 0 {שחקו ב-ICCF}
translate V ICCFTitle {שחקו ב-ICCF}
translate V ICCFLogin {שם משתמש}
translate V ICCFPassword {סִיסמָה}
translate V ICCFConnect {לְחַבֵּר}
translate V ICCFClose {לִסְגוֹר}
translate V ICCFUpdateGames {עדכן משחקים}
translate V ICCFSendMoves {שלח מהלכים}
translate V ICCFEvaluate {לְהַעֲרִיך}
translate V ICCFEvaluating {מעריך משחק %s מתוך %s...}
translate V ICCFEvaluated {הוערך: %s מהלכים נוספו, %s דילגו, %s נכשלו}
translate V ICCFEvaluateNoEngine {אין מנוע זמין. הקצה מנוע לקיצור הדרך F2 ב-Configure Engines תחילה.}
translate V ICCFYourMessage {ההודעה שלך}
translate V ICCFGameID {מִשְׂחָק}
translate V ICCFOpponent {יָרִיב}
translate V ICCFEvent {מִקרֶה}
translate V ICCFLastMove {מהלך אחרון}
translate V ICCFSent {נשלח}
translate V ICCFYourMove {המהלך שלך}
translate V ICCFOfferDraw {הגרלת הצעה}
translate V ICCFResign {לְהִתְפַּטֵר}
translate V ICCFWaiting {הַמתָנָה}
translate V ICCFYourTurn {התור שלך}
translate V ICCFCredentialsNeeded {אנא הזן את שם המשתמש והסיסמה שלך ב-ICCF.}
translate V ICCFUpdating {מביא משחקים משרת ICCF...}
translate V ICCFGamesUpdated {משחקים: %s נוספו, %s מהלכים עודכנו, %s מעודכנים}
translate V ICCFSendingMoves {שולח מהלכים לשרת ICCF...}
translate V ICCFMovesSent {מהלכים נשלחו: %s הצליחו, %s נכשלו}
translate V ICCFNoGamesFound {לא נמצאו משחקים.}
translate V ICCFFilterError {שגיאת סינון.}
translate V ICCFConnectionFailed {נכשל החיבור לשרת ICCF. בדוק את הרשת שלך.}
translate V ICCFAuthFailed {האימות נכשל. בדוק את שם המשתמש והסיסמה שלך.}
translate V ICCFNeedUpdate {אנא הקש תחילה על "עדכן משחקים" כדי להביא נתוני משחק נוכחיים מהשרת.}
translate V ICCFNoDatabase {אין בסיס נתונים פתוח כרגע. נא לפתוח מסד נתונים תחילה.}
translate V ICCFMyTime {השעון שלי}
translate V ICCFOppTime {שעון אופ}
translate V ICCFDrawOffered {הגרלה מוצעת}
# LSS (Lechenicher SchachServer)
menuText V ToolsTrainLSS "שחקו ב-LSS" 0 {שחקו ב-Lechenicher SchachServer}
translate V LSSTitle {שחק ב-LSS - Lechenicher SchachServer}
translate V LSSConfigure {הגדר את ה-LSS}
translate V LSSServer {שרת LSS}
translate V LSSLogin {שם משתמש}
translate V LSSPassword {סִיסמָה}
translate V LSSConnect {לְחַבֵּר}
translate V LSSClose {לִסְגוֹר}
translate V LSSUpdateGames {עדכן משחקים}
translate V LSSSendMoves {שלח מהלכים}
translate V LSSEvaluate {לְהַעֲרִיך}
translate V LSSEvaluating {מעריך משחק %s מתוך %s...}
translate V LSSEvaluated {הוערך: %s מהלכים נוספו, %s דילגו, %s נכשלו}
translate V LSSEvaluateNoEngine {אין מנוע זמין. הקצה מנוע לקיצור הדרך F2 ב-Configure Engines תחילה.}
translate V LSSGamesList {רשימת משחקים}
translate V LSSOpponentMessage {הודעת היריב}
translate V LSSYourMessage {ההודעה שלך}
translate V LSSGameID {מִשְׂחָק}
translate V LSSOpponent {יָרִיב}
translate V LSSTime {זְמַן}
translate V LSSWhiteElo {WElo}
translate V LSSBlackElo {BElo}
translate V LSSEvent {מִקרֶה}
translate V LSSLastMove {מהלך אחרון}
translate V LSSSent {נשלח}
translate V LSSYourMove {המהלך שלך}
translate V LSSOfferDraw {הגרלת הצעה}
translate V LSSResign {לְהִתְפַּטֵר}
translate V LSSWaiting {הַמתָנָה}
translate V LSSYourTurn {התור שלך}
translate V LSSCredentialsNeeded {נא להזין את שם המשתמש והסיסמה שלך ב-LSS.}
translate V LSSUpdating {מביא משחקים משרת LSS...}
translate V LSSGamesUpdated {משחקים: %s נוספו, %s מהלכים עודכנו, %s מעודכנים}
translate V LSSSendingMoves {שולח מהלכים לשרת LSS...}
translate V LSSMovesSent {מהלכים נשלחו: %s הצליחו, %s נכשלו}
translate V LSSNoGamesFound {לא נמצאו משחקים.}
translate V LSSFilterError {שגיאת סינון.}
translate V LSSConnectionFailed {נכשל החיבור לשרת LSS. בדוק את הרשת שלך.}
translate V LSSAuthFailed {האימות נכשל. בדוק את שם המשתמש והסיסמה שלך.}
translate V LSSNeedUpdate {אנא הקש תחילה על "עדכן משחקים" כדי להביא נתוני משחק נוכחיים מהשרת.}
translate V LSSNoDatabase {אין בסיס נתונים פתוח כרגע. נא לפתוח מסד נתונים תחילה.}
translate V LSSGameNumber {LSS}
translate V LSSMyTime {הזמן שלי}
translate V LSSOppTime {Opp Time}
translate V LSSDrawOffered {הגרלה מוצעת}

# RTF Export and Import
translate V RtfExportTitle {ייצוא לקובץ RTF}
translate V RtfExportError {שגיאה בייצוא ל-RTF}
translate V RtfImportTitle {ייבוא ​​קובץ RTF}
translate V RtfImportError {שגיאה בייבוא ​​קובץ RTF}
translate V RtfNotScidFile {קובץ זה לא יצא על ידי scidCommunity עם עיצוב הערות, או שהוא פגום.}
translate V RtfImportSuccess {המשחק יובא למסד הנתונים של הלוח בהצלחה.}
translate V RtfImportSuccessMulti {%d משחקים יובאו למסד הנתונים של הלוח בהצלחה.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate V ReviewProgressTitle {סקור את ההתקדמות}
translate V ReviewProgressIdle {שום ביקורת לא פועלת}
translate V ReviewProgressGameOf {משחק %s מתוך %s}
translate V ReviewProgressEngineWindow {חלונות מנוע %s}
translate V ReviewProgressRapid {הערה מהירה}
translate V FinishGameGameChanged {המשחק השתנה בזמן שמשחק סיום רץ; שום דבר לא נכתב}
translate V FinishGameAtEnd {משחק סיום מתחיל מסוף הקו הראשי; ללכת קודם לסוף המשחק}
# CQL search:
translate V CQLQuery {שאילתת CQL}
translate V CQLQueryHint {שאילתת CQL, למשל cql() mate או cql(:gamenumber 1 10) K. Ctrl+Enter מפעיל חיפוש.}
translate V CQLQueryEmpty {יש להזין שאילתת CQL לפני החיפוש.}
translate V CQLSearchFailed {חיפוש CQL נכשל:}
translate V CQLUnreadableGames {לא ניתן לקרוא %d משחקים}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate V NagLimitReached {This move already carries the maximum number of annotation symbols}

translate V StackTitle {ערוך מחסנית}
translate V StackEdit {ערוך מחסנית}
translate V StackChain {שַׁרשֶׁרֶת}
translate V StackWholeChain {מיושם על כל השרשרת}
translate V StackEvaluates {מעריך כ}
translate V StackStep {שָׁלָב}
translate V StackOperator {מַפעִיל}
translate V StackGroup {קְבוּצָה}
translate V StackUngroup {בטל קבוצה}
translate V StackGroupNeeds {קבוצה עוטפת שלבים שעומדים באותה רשימה; אלה נמצאים בתוך סוגריים שונים. תחילה תפרק אותם.}
translate V StackMatchInverted {התאמה הפוכה}
translate V StackNegate {מחסנית שלילה}
translate V StackApply {החל והפעל מחדש}
translate V StackInvert {לַהֲפוֹך}
translate V StackInvertHint {השלמה של התוצאה לעיל}
translate V StackRemoved {%s משחקים הוסרו}
translate V StackRemovedOne {משחק 1}
translate V StackRemove {לְהַסִיר}
translate V StackNone {שום דבר לא מוחל על כל השרשרת.}
translate V StackNothing {אין מה להפעיל מחדש.}
translate V StackFreeTip {אין מה להפעיל מחדש: השלבים שלפני הטיפ כבר נמצאים שם, במסדי נתונים של %s.}
translate V StackRerun {מריץ מחדש %s של %s שלבים במסדי נתונים של %s.}
translate V StackReplaying {יישום מחדש של הערימה}
translate V StackReplayingBase {מחיל מחדש את הערימה על %s}
translate V StackReapplying {יישום מחדש של שלב %s של %s: %s}
translate V StackEarlier {… %s מוקדם יותר}
translate V StackInvertLine {להפוך את כל התוצאה הזו}
translate V StackRemoveLine {לאחר מכן הסר %s משחקים}
translate V StackRemoveLineOne {ואז להסיר משחק אחד}
translate V StackHeader {חיפוש כותרות}
translate V StackPosition {מַצָב}
translate V StackCQL {CQL}
translate V StackTags {תגים}
translate V MergedRemoveFromFilter {הסר מהמסנן}

# Download Manager
translate V DmTabEngines {מנועים}
translate V DmTabDatabases {מאגרי מידע}
translate V DmTabStudies {לימודים}
translate V DmTabLocal {מְקוֹמִי}
translate V DmTabCloud {עָנָן}
translate V DmTabOtherLucas {אחר (לוקאס שח)}
translate V DmTabEndgames {משחקי סוף}
translate V DmTabOpenings {פתחים}
translate V DmTabMiddlegames {משחקי אמצעי}
translate V DmTabGameCollections {אוספי משחקים}
translate V DmTabTournaments {משחקי טורניר}
translate V DmDetails {פרטים}
translate V DmOpenWebsite {פתח אתר}
translate V DmFilter {לְסַנֵן}
translate V DmShowAvailOnly {הצג זמין בלבד}
translate V DmLoadLocalEngine {טען מנוע מקומי...}
translate V DmOpenLocalDb {פתח קובץ מקומי...}
translate V DmOpenLocalPgn {פתח PGN מקומי...}
translate V DmCloudHint {הוסף שירות הערכת ענן לרשימת המנועים שלך כדי לנתח עמדות ישירות בתוך חלון המנוע (F2 / F3).}
translate V DmCloudEngine {מנוע ענן}
translate V DmColName {שֵׁם}
translate V DmColVersion {גִרְסָה}
translate V DmColReleaseDate {תאריך יציאה}
translate V DmColOwner {בַּעַל}
translate V DmColSize {גוֹדֶל}
translate V DmColSource {מָקוֹר}
translate V DmColStatus {סטָטוּס}
translate V DmColLucasElo {הגדרות לוקאס ELO}
translate V DmColProvider {כתובת האתר של הספק}
translate V DmColType {סוּג}
translate V DmColGames {משחקים}
translate V DmColPlayers {שחקנים}
translate V DmColMethod {שִׁיטָה}
translate V DmColTitle {כּוֹתֶרֶת}
translate V DmColAuthor {מְחַבֵּר}
translate V DmStatusInstalled {מוּתקָן}
translate V DmStatusAdded {נוסף}
translate V DmStatusAvailable {זָמִין}
translate V DmStatusUnavailable {לא זמין}
translate V DmInstall {לְהַתְקִין}
translate V DmReinstall {התקן מחדש}
translate V DmRemove {לְהַסִיר}
translate V DmAdd {לְהוֹסִיף}
translate V DmReady {מוּכָן.}
translate V DmCancelling {סְתִימָה...}
translate V DmSelectItemHint {בחר פריט למעלה כדי להציג פרטים ולהתקין.}
translate V DmBrowseLichess {עיין ב-Lichess...}
translate V DmBrowseListudy {עיין ברשימה...}
translate V DmDirectImport {ייבוא ​​לפי כתובת אתר / מזהה או שם משתמש Lichess}
translate V DmStudyUrlLabel {כתובת אתר / מזהה של המחקר:}
translate V DmImportUrl {יְבוּא}
translate V DmLichessUserLabel {Lichess משתמש:}
translate V DmFetchUser {לְהָבִיא}
translate V DmCloudAdded {נוסף מנוע הענן "%s".}
translate V DmCloudAddedMsg {מנוע הענן "%s" נוסף לרשימת המנועים שלך.

אתה יכול לפתוח אותו מכלים > הגדר מנועים או ישירות דרך הלחצן "פתח חלון מנוע".}
translate V DmEngineInstalledMsg {המנוע "%s" הותקן והתווסף לרשימת המנועים שלך.

מיקום: %s}
translate V DmLocalEngineLoadedMsg {טען את מנוע ה-UCI המקומי "%s" והוסיף אותו לרשימת המנועים שלך.

מיקום: %s}
translate V DmRemoveConfirm {להסיר את "%s" מרשימת המנועים שלך?}
translate V DmRemoveConfirmFiles {להסיר את "%s" מרשימת המנועים שלך?

לחץ על כן כדי למחוק גם את תיקיית המנוע שהורדת בדיסק:
%s

לחץ על לא כדי להסיר רק את הקביעה המוגדרת מראש של רשימת המנועים, או על ביטול כדי לשמור אותה.}
translate V DmRemoved {הוסר "%s".}
translate V DmRemovedFolderLeft {הוסר "%s" מרשימת המנועים שלך, אך לא ניתן היה למחוק את התיקייה שלו (האם המנוע עדיין פועל?). אתה יכול למחוק את זה בעצמך:
%s}
translate V DmInstallFailed {התקנת "%s" נכשלה:

%s}
translate V DmStudyUrlEmpty {הזן Lichess כתובת אתר/מזהה של מחקר (למשל https://lichess.org/study/ZkCxh0nB) או כתובת אתר למחקר Listudy.}
translate V DmStudyUrlInvalid {קישור מחקר או תעודה מזהה לא מזוהים. הדבק כתובת URL/מזהה של מחקר Lichess או כתובת אתר של מחקר Listudy (https://listudy.org/en/studies/...).}
translate V DmLichessUserEmpty {הזן שם משתמש Lichess כדי לרשום את המחקרים הציבוריים שלהם.}
translate V DmLichessUserNone {לא נמצאו מחקרים ציבוריים עבור משתמש Lichess "%s.}
translate V DmLichessUserFound {נטען %d מחקרים ציבוריים מאת %s.}
translate V DmCancelCloseConfirm {כרגע מתבצעת הורדה. לעצור את זה ולסגור את מנהל ההורדות?}
}
# end of english.tcl


############################################################
#
# Hebrew tip of the day
# Machine-translated scaffold - please review and correct.

set tips(V) {
  {
    ל-scidCommunity יש למעלה מ-40 <a Index> דפי עזרה </a>, וברוב חלונות scidCommunity לחיצה על המקש <b>F1</b> תיצור את דף העזרה לגבי החלון הזה.
  }
  {
    בחלק מהחלונות של scidCommunity (למשל אזור המידע על המשחק, מסד הנתונים <a Switcher> switcher</a>) יש תפריט לחצן ימני בעכבר. נסה ללחוץ על לחצן העכבר הימני בכל חלון כדי לראות אם יש לו חלון ואיזה פונקציות זמינות.
  }
  {
    scidCommunity מציעה לך יותר מדרך אחת להיכנס למהלכי שחמט, ומאפשרת לך לבחור מה הכי מתאים לך. אתה יכול להשתמש בעכבר (עם או בלי הצעת תנועה) או במקלדת (עם או בלי השלמת תנועה). קרא את דף העזרה <a Moves> הזנת מהלכי שחמט </a> לפרטים.
  }
  {
    אם יש לך כמה מסדי נתונים שאתה פותח לעתים קרובות, הוסף <a Bookmarks>סימנייה </a> עבור כל אחד מהם, ואז תוכל לפתוח אותם מהר יותר באמצעות תפריט הסימניות.
  }
  {
    אתה יכול לעקוב אחר טורנירי שחמט גדולים בזמן אמת באמצעות התכונה <b>Open Lichess Tournament</b> בתפריט <b>File</b>. scidCommunity תנטר ותעדכן אוטומטית את המשחקים החיים עבורך.
  }
  {
    אתה יכול לראות את כל המהלכים של המשחק הנוכחי (עם כל וריאציות והערות) באמצעות חלון <a PGN>PGN</a>. בחלון PGN, אתה יכול לעבור לכל מהלך על ידי לחיצה על לחצן העכבר השמאלי עליו, או להשתמש בלחצן העכבר האמצעי או הימני כדי לראות תצוגה מקדימה של המיקום הזה.
  }
  {
    אתה יכול להעתיק משחקים ממסד נתונים אחד למשנהו באמצעות גרירה ושחרור עם לחצן העכבר השמאלי בחלון <a Switcher>מחליף מסד נתונים </a>.
  }
  {
    scidCommunity יכולה לפתוח קובצי PGN, גם אם הם דחוסים עם Gzip (עם סיומת שם קובץ .gz). קובצי PGN נפתחים לקריאה בלבד, אז אם ברצונך לערוך קובץ PGN ב-scidCommunity, צור מסד נתונים חדש של scidCommunity והעתק אליו את משחקי קבצי PGN באמצעות <a Switcher>מחליף מסד נתונים </a>.
  }
  {
    אם יש לך מסד נתונים גדול שאתה משתמש בו עם חלון <a Tree>tree</a> לעתים קרובות, כדאי לבחור <b>Fill cache file</b> מתפריט חלון העץ קובץ. זה יזכור סטטיסטיקות עץ עבור עמדות פתיחה נפוצות רבות, מה שהופך את הגישה לעץ למהירה יותר עבור מסד הנתונים.
  }
  {
    ה <a Tree>עֵץ</a> חלון יכול להראות לך את כל המהלכים ששיחקו מהמיקום הנוכחי, אבל אם אתה רוצה לראות גם את כל פקודות ההעברה שהגיעו לעמדה זו, תוכל למצוא אותם על ידי יצירת <a OpReport>דו"ח פתיחה</a>.
  }
  {
    כדי לייבא במהירות משחקים משלך מאתרים מקוונים, השתמש ב-<b>Import my Lichess</b> או <b>Import my chess.com</b> מהתפריט <b>File</b>. כל שעליך לעשות הוא להזין את שם המשתמש שלך ותאריך התחלה כדי להוריד את המשחקים שלך עם מטא נתונים מלאים.
  }
  {
    בחלון <a GameList>רשימת המשחקים</a>, לחץ על לחצן העכבר השמאלי או הימני בכותרת של כל עמודה כדי להתאים את הרוחב שלה.
  }
  {
    עם החלון <a PInfo>פרטי שחקן</a> (פשוט לחץ על שם השחקן באזור פרטי המשחק מתחת ללוח השחמט של החלון הראשי כדי לפתוח אותו), אתה יכול בקלות להגדיר את <a Searches Filter>filter</a> כך שיכיל את כל המשחקים של שחקן מסוים עם תוצאה מסוימת על ידי לחיצה על כל ערך שמוצג <red> בטקסט אדום </red>.
  }
  {
    כאשר לומדים פתיחה, זה יכול להיות מאוד שימושי לעשות א <a Searches Board>חיפוש לוח</a> עם ה <b>משכונים</b> אוֹ <b>קבצים</b> אפשרות על עמדת פתיחה חשובה, שכן זה עשוי לחשוף פתחים אחרים המגיעים לאותו מבנה פיון.
  }
  {
    באזור מידע המשחק (מתחת ללוח השחמט), ניתן ללחוץ על לחצן העכבר הימני כדי להפיק תפריט להתאמה אישית שלו. לדוגמה, אתה יכול לגרום ל-scidCommunity להסתיר את המהלך הבא שהוא שימושי לאימון על ידי משחק דרך משחק המנחש את המהלכים.
  }
  {
    אם אתה עושה הרבה מסד נתונים <a Maintenance>תַחזוּקָה</a> במסד נתונים גדול, אתה יכול לבצע מספר עבודות תחזוקה בו זמנית באמצעות <a Maintenance Cleaner>מְנַקֶה</a>.
  }
  {
    החלון <a PGN>PGN</a> כולל כפתורי גישה מהירה להעלאת המשחק הנוכחי שלך אל <b>Lichess.org</b> או <b>Chess.com</b>. זה מאפשר לך להשתמש באופן מיידי בתכונות הניתוח והשיתוף העוצמתיות של המנוע מבוסס הענן.
  }
  {
    אם יש לך מסד נתונים גדול שבו לרוב המשחקים יש EventDate ואתה רוצה את המשחקים בסדר תאריך, שקול <a Sorting>מיין </a> אותו לפי EventDate ואז Event במקום Date ואז Event, שכן זה יעזור לשמור משחקים באותו טורניר עם תאריכים שונים ביחד (בהנחה שלכולם יש את אותו EventDate, כמובן).
  }
  {
    לפני <a Maintenance Twins>מחיקת משחקי תאומים</a>, מומלץ <a Maintenance Spellcheck>לבדוק את האיות</a> את מסד הנתונים שלך מכיוון שזה יאפשר scidCommunity למצוא תאומים נוספים ולסמן אותם למחיקה.
  }
  {
    <a Flags>דגלים</a> שימושיים לסימון משחקי מסד נתונים עם מאפיינים שאולי תרצו לחפש אחריהם במועד מאוחר יותר, כגון מבנה המשכון, טקטיקות וכו'. ניתן לחפש לפי דגלים עם <a Searches Header>חיפוש כותרת</a>.
  }
  {
    כדי למצוא את המשחקים הבולטים ביותר (עם יריבים בדירוג גבוה) המגיעים למיקום מסוים, פתחו את החלון <a Tree>tree</a> ומשם, פתחו את רשימת המשחקים הטובים ביותר. אתה יכול אפילו להגביל את רשימת המשחקים הטובים ביותר להציג רק משחקים עם תוצאה מסוימת.
  }
  {
    השתמש בלחצן <b>chessdb Engine Tree</b> בחלון <a PGN>PGN</a> כדי לעיין במסד הנתונים בענן <b>ChessDB.cn</b>. הוא מכיל מיליארדי עמדות מנותחות מראש והערכות ממוחשבות כמעט לכל פתיחה.
  }
  {
    דרך מצוינת ללמוד פתיחה באמצעות מסד נתונים גדול של משחקים היא להפעיל את מצב האימון בחלון <a Tree>tree</a>, ולאחר מכן לשחק נגד מסד הנתונים כדי לראות אילו שורות מתרחשות לעתים קרובות.
  }
  {
    אם יש לך שני מסדי נתונים פתוחים, ואתה רוצה לראות סטטיסטיקות <a Tree>tree</a> של מסד הנתונים הראשון תוך כדי בחינת משחק ממסד הנתונים השני, פשוט לחץ על כפתור <b>Lock</b> בחלון העץ כדי לנעול אותו למסד הנתונים הראשון ולאחר מכן עבור לבסיס השני.
  }
  {
    ה <a Tmt>מאתר טורנירים</a> הוא לא רק שימושי למציאת טורניר מסוים, אלא יכול לשמש גם כדי לראות באילו טורנירים שחקן מסוים התחרה לאחרונה או לעיין בטורנירים המובילים ששיחקו במדינה מסוימת.
  }
  {
    ישנם מספר דפוסים נפוצים המוגדרים בחלון החיפוש <a Searches Material>Material/Pattern</a> שאולי תמצא בהם שימוש לפתיחה או ללימוד באמצע המשחק.
  }
  {
    כאשר מחפשים סיטואציה חומרית מסוימת בחלון החיפוש <a Searches Material>Material/Pattern</a>, לעתים קרובות שימושי להגביל את החיפוש למשחקים שתואמים לפחות כמה מהלכים למחצה כדי לבטל משחקים שבהם הסיטואציה המבוקשת התרחשה רק לזמן קצר.
  }
  {
    אם אתה מגיע למשחק סיום עם 7 או פחות חלקים, לחץ על הלחצן <b>Table Base</b> בחלון <a PGN>PGN</a> כדי לקבל ניתוח מושלם מבסיסי הטבלאות של משחק הסיום של Lichess.
  }
  {
    אם יש לך מסד נתונים חשוב שאינך רוצה לשנות בטעות, בחר <b>קריאה בלבד...</b> מהתפריט <b>File</b> לאחר פתיחתו, או שנה את הרשאות הקובץ שלו לקריאה בלבד.
  }
  {
    אם אתה משתמש ב-XBoard או WinBoard (או תוכנת שחמט אחרת שיכולה להעתיק עמדה שחמט בסימון FEN סטנדרטי ללוח) וברצונך להעתיק את מיקום השחמט הנוכחי שלה ל-scidCommunity, הדרך המהירה והקלה ביותר היא לבחור <b>העתק עמדה</b> מתפריט קובץ ב-XBoard/WinBoard, לאחר מכן <b>הדבק לוח התחלה</b> מתפריט עריכה ב-scidCommunity.
  }
  {
    ב-א <a Searches Header>חיפוש כותרות</a>, שמות שחקנים/אירועים/אתרים/סיבובים אינם תלויי אותיות רישיות ומתאימות לכל מקום בשם. אתה יכול לבחור לבצע חיפוש עם תווים כלליים לרישיות (כאשר "?" = כל תו בודד ו-"*" = אפס או יותר תווים) על ידי הזנת טקסט החיפוש "במרכאות". לדוגמה, הקלד "*BEL" (עם המרכאות) בשדה האתר כדי למצוא את כל המשחקים ששיחקו בבלגיה אך לא בבלגרד.
  }
  {
    אם ברצונך לתקן מהלך במשחק מבלי לאבד את כל המהלכים ששיחקו לאחריו, פתח את החלון <a Import>Import</a>, לחץ על כפתור <b>Peste game current</b>, ערוך את המהלך השגוי ולאחר מכן לחץ על <b>Import</b>.
  }
  {
    אם יש לך קובץ סיווג ECO, אתה יכול ללכת למיקום המסווג העמוק ביותר במשחק הנוכחי עם <b>זיהוי פתיחה</b> בתפריט <b>Game</b> (קיצור דרך: Ctrl+Shift+D).
  }
  {
    הישאר מעודכן עם המשחקים העדכניים ביותר מרחבי העולם באמצעות <b>הורד את TWIC Games</b> בתפריט <b>Tools</b>. זה מוריד ופותח אוטומטית את ה-PGN השבועי האחרון מ-<b>The Week In Chess</b>.
  }
  {
    אם ברצונך לבדוק את גודל הקובץ או את תאריך השינוי האחרון שלו לפני פתיחתו, השתמש ב- <a Finder>מאתר קבצים</a> כדי לפתוח אותו.
  }
  {
    א <a OpReport>דו"ח פתיחה</a> מצוין למידע נוסף על תפקיד מסוים. אתה יכול לראות כמה טוב הוא מקבל ציון, האם זה מוביל להגרלות קצרות תכופות ונושאים מיקוםיים נפוצים.
  }
  {
    אתה יכול להוסיף את סמלי ההערות הנפוצים ביותר (!, !?, += וכו') למהלך או למיקום הנוכחי באמצעות מקשי קיצור מבלי צורך להשתמש <a Comment>בעורך ההערות</a> -- לדוגמה, הקלד "!" ואז מקש Return כדי להוסיף "!" סמל ביאור. עיין בדף העזרה <a Moves>הזנת מהלכי שחמט </a> לפרטים.
  }
  {
    אם אתה גולש פתחים במסד נתונים עם ה <a Tree>עֵץ</a>, תוכל לראות סקירה שימושית של מידת הניקוד של הפתיחה הנוכחית לאחרונה ובין שחקנים בעלי דירוג גבוה על ידי פתיחת חלון הסטטיסטיקה (קיצור דרך: Ctrl+I).
  }
  {
    לאחר א <a Searches>לְחַפֵּשׂ</a>, אתה יכול לדפדף בקלות בין כל המשחקים התואמים על ידי לחיצה ממושכת <b>Ctrl</b> ולחיצה על <b>לְמַעלָה</b> אוֹ <b>לְמַטָה</b> מקש כדי לטעון את הקודם או הבא <a Searches Filter>לְסַנֵן</a> מִשְׂחָק.
  }
  {
    ניתן לעגן את Windows על ידי סימון הערך הרלוונטי בתפריט האפשרויות. ניתן לגרור ולשחרר כרטיסיות ממחברת אחת לאחרת ולפרוס אותן על ידי לחיצה ימנית על ווידג'ט הכרטיסיות.
  }
}
