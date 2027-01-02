# hungary.tcl:
# Hungarian text for menu names and status bar help messages for SCID
# Translated by: Gábor Szõts

proc setLanguage_H {} {

# File menu:
menuText H File "Fájl" 0
menuText H FileNew "Új..." 0 {Új SCID-adatbázis létrehozása}
menuText H FileOpen "Megnyit..." 3 {Meglévõ SCID-adatbázis megnyitása}
menuText H FileClose "Bezár" 2 {Az aktív SCID-adatbázis bezárása}
menuText H FileFinder "Fájlkeresõ" 0 {Kinyitja a Fájlkeresõ ablakot.}
menuText H FileBookmarks "Könyvjelzõk" 0 {Könyvjelzõmenü (gyorsbillentyû: Ctrl+B)}
menuText H FileBookmarksAdd "Új könyvjelzõ" 0 \
  {Megjelöli az aktuális játszmát és állást.}
menuText H FileBookmarksFile "Könyvjelzõ mentése" 11 \
  {Az álláshoz tartozó könyvjelzõt külön könyvtárba teszi.}
menuText H FileBookmarksEdit "Könyvjelzõk szerkesztése..." 13 \
  {Könyvjelzõk szerkesztése}
menuText H FileBookmarksList "Megjelenítés listaként" 13 \
  {A könyvjelzõk könyvtárai nem almenüként, hanem listaként jelennek meg.}
menuText H FileBookmarksSub "Megjelenítés almenüként" 13 \
  {A könyvjelzõk könyvtárai nem listaként, hanem almenüként jelennek meg.}
menuText H FileMaint "Gondozás" 0 {SCID adatbázisgondozó eszközök}
menuText H FileMaintWin "Adatbázisgondozó ablak" 0 \
  {Kinyitja/becsukja az SCID adatbázisgondozó ablakot.}
menuText H FileMaintCompact "Adatbázis tömörítése..." 10 \
  {Eltávolítja az adatbázisból a törölt játszmákat és a használaton kívül álló neveket.}
menuText H FileMaintClass "Osztályba sorolás..." 0 \
  {Újra kiszámítja az összes játszma ECO-kódját.}
menuText H FileMaintSort "Rendezés..." 0 \
  {Rendezi az adatbázis összes játszmáját.}
menuText H FileMaintDelete "Ikerjátszmák törlése..." 0 \
  {Megkeresi az ikerjátszmákat, és megjelöli õket törlésre.}
menuText H FileMaintTwin "Ikerkeresõ ablak" 4 \
  {Kinyitja/becsukja az ikerkeresõ ablakot.}
menuText H FileMaintName "Nevek helyesírása" 0 {Névszerkesztõ és helyesírási eszközök}
menuText H FileMaintNameEditor "Névszerkesztõ" 0 \
  {Kinyitja/becsukja a névszerkesztõ ablakot.}
menuText H FileMaintNamePlayer "Játékosnevek ellenõrzése..." 0 \
  {A helyesírás-ellenõrzõ fájl segítségével ellenõrzi a játékosok nevét.}
menuText H FileMaintNameEvent "Eseménynevek ellenõrzése..." 0 \
  {A helyesírás-ellenõrzõ fájl segítségével ellenõrzi események nevét.}
menuText H FileMaintNameSite "Helynevek ellenõrzése..." 0 \
  {A helyesírás-ellenõrzõ fájl segítségével ellenõrzi a helyszínek nevét.}
menuText H FileMaintNameRound "Fordulónevek ellenõrzése..." 0 \
  {A helyesírás-ellenõrzõ fájl segítségével ellenõrzi a fordulók nevét.}
menuText H FileReadOnly "Írásvédelem..." 0 \
  {Az aktuális adatbázist csak olvashatóvá teszi, nehogy meg lehessen változtatni.}
menuText H FileSwitch "Adatbázisváltás" 0 \
  {Átvált egy másik megnyitott adatbázisra.}
menuText H FileOpenLichessTournament "Nyílt Lichess torna" 0 {Töltse le és nyissa meg az élõ Lichess verseny közvetített játékait}
menuText H FileImportLichess "Importálja a Lichess-emet" 0 {Importáljon játékokat Lichess-fiókjából}
menuText H FileImportChessCom "Importálja a chess.com-omat" 0 {Importáljon játékokat a chess.com fiókjából}
menuText H FileExit "Kilép" 2 {Kilép SCID-bõl.}
menuText H FileMaintFixBase "Megrongálódott adatbázis javítása" 25 {Megpróbálja megjavítani a megrongálódott adatbázist.}

# Edit menu:
menuText H Edit "Szerkesztés" 1
menuText H EditAdd "Új változat" 0 {Ennél a lépésnél új változatot szúr be a játszmába.}
menuText H EditDelete "Változat törlése" 9 {Töröl egy változatot ennél a lépésnél.}
menuText H EditFirst "Elsõ változattá tesz" 0 \
  {Elsõ helyre teszi a változatot a listán.}
menuText H EditMain "Fõváltozattá tesz" 0 \
  {A változatot fõváltozattá lépteti elõ.}
menuText H EditStrip "Lecsupaszít" 2 {Eltávolítja a megjegyzéseket vagy a változatokat ebbõl a játszmából.}
menuText H EditUndo "Visszavonás" 0 {Az utolsó játékmódosítás visszavonása}
menuText H EditRedo "Újra" 0 {Hajtsa végre a legutóbbi játékmódosítást}
menuText H EditStripComments "Megjegyzések" 0 \
  {Eltávolítja az összes megjegyzést és elemzést ebbõl a játszmából.}
menuText H EditStripCommentsNotAnnos "Megjegyzések, nem értékelő jelek" 0 \
  {Eltávolítja a megjegyzéseket, de megtartja az értékelő jeleket (NAG-kat) ebből a játszmából.}
menuText H EditStripVars "Változatok" 0 {Eltávolítja az összes változatot ebbõl a játszmából.}
menuText H EditStripAll "Megjegyzések és variációk" 0 \
  {Távolíts el minden megjegyzést és változatot ebből a játékból}
menuText H EditStripBegin "Az elejétõl" 3 \
  {Levágja a játszma elejét}
menuText H EditStripEnd "A végéig" 2 \
  {Levágja a játszma végét}
menuText H EditReset "Kiüríti a Vágóasztalt" 2 \
  {Alaphelyzetbe hozza a Vágóasztalt, hogy az teljesen üres legyen.}
menuText H EditCopy "A Vágóasztalra másolja ezt a játszmát." 15 \
  {Ezt a játszmát átmásolja a Vágóasztal adatbázisba.}
menuText H EditPaste "Beilleszti az utolsó játszmát a Vágóasztalról." 0 \
  {A Vágóasztal aktív játszmáját beilleszti ide.}
menuText H EditPastePGN "A vágólap tartalmát PGN-játszmaként beilleszti" 20 \
  {A vágólap tartalmát PGN-jelölésû játszmának tekinti, és idemásolja.}
menuText H EditNullMove "Null Move" 0 {Nulla mozgás beszúrása (mozgatás kihagyása)}
menuText H EditSetup "Kezdõállás felállítása..." 14 \
  {Felállítja a kezdõállást ehhez a játszmához.}
menuText H EditCopyBoard "Állás másolása FEN-ként" 17 \
  {Az aktuális állást FEN-jelöléssel a vágólapra másolja.}
menuText H EditPasteBoard "Kezdõállás beillesztése" 13 \
  {Felállítja a kezdõállást kijelölt szöveg (vágólap) alapján.}
menuText H ConfigureScid "Beállítások..." 0 {Konfigurálja az SCID összes beállítását}

# Game menu:
menuText H Game "Játszma" 0
menuText H GameNew "Új játszma" 0 \
  {Új játszmát kezd; a változtatásokat elveti.}
menuText H GameFirst "Betölti az elsõ játszmát." 11 {Betölti az elsõ szûrt játszmát.}
menuText H GamePrev "Betölti az elõzõ játszmát." 12 {Betölti az elõzõ szûrt játszmát.}
menuText H GameReload "Ismét betölti az aktuális játszmát." 0 \
  {Újra betölti ezt a játszmát; elvet minden változtatást.}
menuText H GameNext "Betölti a következõ játszmát." 10 {Betölti a következõ szûrt játszmát.}
menuText H GameLast "Betölti az utolsó játszmát." 11 {Betölti az utolsó szûrt játszmát.}
menuText H GameRandom "Véletlenszerûen betölt egy játszmát." 0 {Véletlenszerûen betölt egy szûrt játszmát.}
menuText H GameNumber "Megadott sorszámú játszma betöltése..." 9 \
  {Betölti a sorszámmal megadott játszmát.}
menuText H GameReplace "Mentés cserével..." 7 \
  {Elmenti ezt a játszmát; felülírja a régi változatot.}
menuText H GameAdd "Mentés új játszmaként..." 0 \
  {Elmenti ezt a játszmát; új játszmát hoz létre az adatbázisban.}
menuText H GameDelete "Játszma törlése" 0 {Az aktuális játszma törlési jelzőjének be- és kikapcsolása}
menuText H GameDeepest "Megnyitás azonosítása" 10 \
  {Az ECO-könyvben szereplõ legnagyobb mélységig megy bele a játszmába.}
menuText H GameGotoMove "Ugrás megadott sorszámú lépéshez..." 1 \
  {Megadott sorszámú lépéshez ugrik az aktuális játszmában.}
menuText H GameNovelty "Újítás keresése..." 1 \
  {Megkeresi ebben a játszmában az elsõ olyan lépést, amely korábban nem fordult elõ.}
menuText H PlayTournament "Játssz versenyt..." 0 \
    {Játssz egy motorversenyt}

# Search Menu:
menuText H Search "Keresés" 0
menuText H SearchQuickFind "Gyors keresés..." 0 {Parancsok, ablakok, adatbázisok, nyílások, motorok, beállítások és súgó keresése}
menuText H SearchReset "Szûrõ törlése" 6 {Alaphelyzetbe hozza a szûrõt, hogy az összes játszma benne legyen.}
menuText H SearchResetAll "Állítsa vissza a szűrőket az összes nyílt adatbázisban" 0 {Tartalmazzon minden játékot minden nyitott adatbázis szűrőjében}
menuText H SearchNegate "Szûrõ negálása" 6 {Negálja a szûrõt, hogy csak a kizárt játszmák legyenek benne.}
menuText H SearchCurrent "Aktuális állás..." 0 {A táblán lévõ állást keresi.}
menuText H SearchHeader "Fejléc..." 0 {Keresés fejléc (játékos, esemény, stb.) alapján}
menuText H SearchMaterial "Anyag/szerkezet..." 6 {Keresés anyag vagy állásszerkezet alapján}
menuText H SearchMoves "Mozdul..." 0 {Keressen egy mozdulatsort a fő sorban}
menuText H SearchCQL "CQL..." 0 {Keresés Chess Query Language lekérdezéssel}
menuText H SearchComments "Keresés a megjegyzésekben..." 0 {Keresés a játékok megjegyzései között az aktuális szűrőben}
menuText H SearchUsing "Keresõfájl használata..." 0 {Keresés SearchOptions fájl használatával}

# Windows menu:
menuText H Windows "Ablakok" 0
menuText H WindowsComment "Megjegyzésszerkesztõ" 0 {Megnyitja/bezárja a megjegyzésszerkesztõt.}
menuText H WindowsGList "Játszmák listája" 9 {Kinyitja/becsukja a játszmák listáját mutató ablakot.}
menuText H WindowsPGN "PGN" 0 \
  {Kinyitja/becsukja a PGN-(játszmajegyzés)-ablakot.}
menuText H WindowsPList "Játékoskeresõ" 0 {Kinyitja/becsukja a játékoskeresõt.}
menuText H WindowsTmt "Versenykeresõ" 0 {Kinyitja/becsukja a versenykeresõt.}
menuText H WindowsSwitcher "Adatbázisváltó" 0 \
  {Kinyitja/becsukja az adatbázisváltó ablakot.}
menuText H WindowsMaint "Adatbázisgondozó" 9 \
  {Kinyitja/becsukja az adatbázisgondozó ablakot.}
menuText H WindowsECO "ECO-böngészõ" 0 {Kinyitja/becsukja az ECO-böngészõ ablakot.}
menuText H WindowsStats "Statisztika" 0 \
  {Kinyitja/becsukja a szûrési statisztika ablakát.}
menuText H WindowsTree "Faszerkezet" 0 {Kinyitja/becsukja a faszerkezet-ablakot.}
menuText H WindowsBook "Megnyitástárablak" 3 {Kinyitja/becsukja a megnyitástárablakot.}
menuText H WindowsCorrChess "Levelezési sakk" 14 {Open/close the Correspondence window}
menuText H WindowsGraph "Elemzési grafikon" 0 {Nyissa meg a Grafikon ablakot a lépések idejével és értékelésével}
menuText H WindowsWebInterface "Webes felület" 0 {Indítsa el a webes felületet, és nyissa meg a böngészőjében (az alapmappát és a legutóbb használt adatbázisokat szolgálja ki)}
menuText H WindowsWebStop "Állítsa le a webes felületet" 1 {Állítsa le a webes felületet}
menuText H WindowsPresentationBoard "Bemutató Testület" 0 {Nyissa meg/zárja be a csak táblára szolgáló ablakot, amely a fő táblát követi, projektor vagy második képernyő számára}
menuText H WindowsPresentationFreeze "Freeze Presentation Board" 0 {Állítsa le/folytassa a bemutató táblát, hogy a játékban navigálni lehessen anélkül, hogy a közönség látná}
translate H PresentationFrozen {Fagyott – a bemutató tábla nem követi}

menuText H WindowsEPD "EPD ablak..." 0 {Nyisson meg egy EPD (pozíciófájl) szerkesztő ablakot}

# EPD window:
translate H EpdPasteAnal {Beillesztés elemzése}
translate H EpdSortOpcodes {Opcodes rendezése}
translate H EpdAddPosition {Pozíció hozzáadása}
translate H EpdFindPos {Találja meg a pozíciót a játékban}
translate H EpdAnalPosition {Pozíciók elemzése...}
translate H EpdStripOpcodes {Opkódok levágása...}
translate H EpdAnnotateTime {Másodperc pozíciónként}
translate H EpdCountBestMoves {Számold meg a legjobb mozdulatokat}
translate H EpdSaveLog {Az eredmények mentése fájlba}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate H EpdAnalysisTitle {EPD elemzés}
translate H EpdAnalysisRunning {Egy másik EPD-elemzés már fut.}
translate H EpdAnalysisMinTime {Az elemzési időnek legalább 1 másodpercnek kell lennie.}
translate H EpdAnalysisStartFailed {Nem sikerült elindítani az elemzőmotort: ​​%s}
translate H EpdAnalysisError {EPD elemzési hiba: %s}
translate H EpdAnalysisStopped {Az elemzés leállt.}
translate H EpdAnalysisStopping {Leállítás...}
translate H EpdEngineNotStarted {a motor nem indította el a keresést}
translate H EpdEngineNoResult {a motor nem adott eredményt}
translate H EpdSearchAlreadyRunning {már fut a keresés}
translate H EpdNoEngineConfigured {nincs motor konfigurálva}
translate H EpdOnlyUci {Csak az UCI motorok támogatottak}
translate H EpdEngineDisconnected {a motor lekapcsolt}
translate H EpdEngineNoAnswer {a motor nem válaszolt}
translate H EpdDontSave {Ne mentse}
translate H EpdReadOnly {csak olvasható}
translate H EpdAltered {megváltozott}
translate H EpdNoMoves {nincs mozdulat}
translate H positions {pozíciókat}
translate H EpdDeleteRow {Sor törlése}
translate H EpdCloseWarning {Ez az EPD-fájl módosult.\nSzeretné menteni?}
translate H EpdDeletePosition {Pozíció törlése}
translate H EpdCopyRecord {Rekord másolása}
translate H EpdPasteRecord {Rekord beillesztése}

# Tools menu:
menuText H Tools "Eszközök" 0
menuText H ToolsConfigureEngines "Motorok konfigurálása" 10 {A motorok konfigurációjának kezelése}
menuText H ToolsEngineWindow "Motor ablak..." 0 {Nyissa ki a sakkmotor ablakát}
menuText H ToolsCross "Versenytáblázat" 0 {Megmutatja az ehhez a játszmához tartozó verseny táblázatát.}
menuText H ToolsFilterGraph "Szûrõgrafikon" 0 \
  {Kinyitja/becsukja a szûrõgrafikont mutató ablakot.}
menuText H ToolsAbsFilterGraph "Abszolút szûrõgrafikon" 0 {Kinyitja/becsukja az abszolút értékeket mutató szûrõgrafikon-ablakot}
menuText H ToolsOpReport "Megnyitási összefoglaló" 0 \
  {Ismertetõt készít az aktuális álláshoz tartozó megnyitásról.}
menuText H ToolsOpenBaseAsTree "Adatbázis megnyitása faként" 10   {Faszerkezet-ablakban megnyit egy adatbázist.}
menuText H ToolsOpenRecentBaseAsTree "Nemrég használt adatbázis megnyitása faként" 7   {Faszerkezet-ablakban megnyit egy nemrég használt adatbázist.}
menuText H ToolsTracker "Figurakövetõ"  0 {Kinyitja/becsukja a figurakövetõ ablakot.}
menuText H ToolsTraining "Edzés"  0 {Segédeszközök edzéshez (taktika, megnyitás,...) }
menuText H ToolsPlayVsEngine "Play versus Engine"  0 {Játssz egy játékot sakkmotor ellen}
menuText H ToolsTrainOpenings "Megnyitás"  0 {Edzés repertoárral}
menuText H ToolsTrainTactics "Taktika"  0 {Feladványok megfejtése}
menuText H ToolsTrainFindBestMove "Legjobb lépés"  0 {A legjobb lépés megkeresése}
menuText H ToolsTrainFics "Internetes játszma"  0 {Játék a freechess.org szerveren}
menuText H ToolsEngineTournament "Motorverseny"  0 {Indítson versenyt a sakkmotorok között}
menuText H ToolsTimeAnalysis "Idõelemzés" 0 {Az aktuális játék óra-ideje grafikonjának megjelenítése}
menuText H ToolsBookTuning "Megnyitástár-hangolás" 13 {Megnyitástár-hangolás}
menuText H ToolsCtgConvert "CTG konvertálása OBR-re..." 0 {Konvertálja a ChessBase CTG könyvet OpenBook Rich (.obr) könyvvé}
menuText H ToolsOpeningBuilder "Builder megnyitása..." 0 {Adja hozzá a nyitott játékhoz a tábla pozíciójából a repertoár sorait a tanulmányozáshoz}
menuText H ToolsRapidAnnotate "Jegyzet a pontszám grafikonjáról" 0 {Írja be a motor pontszám grafikonjának értékeléseit és megjegyzéseit az aktuális játékba (Ctrl+Shift+A)}
menuText H ToolsDownloadTWIC "TWIC játékok letöltése" 0 {Töltse le a legújabb The Week In Chess (TWIC) játékokat}
menuText H ToolsConnectHardware "Hardver csatlakoztatása" 8 {Külsõ hardver csatlakoztatása}

menuText H ToolsPInfo "Játékosinformáció"  0 \
  {Kinyitja/frissíti a játékos adatait tartalmazó ablakot.}
menuText H ToolsPlayerReport "Összefoglaló játékosról..." 0 \
    {Összefoglalót készít a játékosról}
menuText H ToolsRating "Értékszám alakulása" 0\
  {Grafikusan ábrázolja, hogyan alakult az aktuális játszma résztvevõinek értékszáma.}
menuText H ToolsExpCurrent "Az aktuális játszma exportálása" 21 \
  {Szövegfájlba írja az aktuális játszmát.}
menuText H ToolsExpCurrentPGN "Exportálás PGN-fájlba..." 11 \
  {PGN-fájlba írja az aktuális játszmát.}
menuText H ToolsExpCurrentHTML "Exportálás HTML-fájlba..." 11 \
  {HTML-fájlba írja az aktuális játszmát.}
menuText H ToolsExpCurrentHTMLJS "Játszma exportálása HTML és JavaScript fájlba" 28 {Az aktuális játszmát HTML és JavaScript fájlba írja.}  
menuText H ToolsExpCurrentRTF "Játék exportálása RTF fájlba..." 15 \
  {Írja az aktuális játékot egy RTF fájlba, megőrizve a megjegyzés formázását}
menuText H ToolsExpFilter "Az összes szûrt játszma exportálása" 11 \
  {Szövegfájlba írja az összes szûrt játszmát.}
menuText H ToolsExpFilterPGN "Szûrõ exportálása PGN-fájlba..." 18 \
  {PGN-fájlba írja az összes szûrt játszmát.}
menuText H ToolsExpFilterHTML "Szûrõ exportálása HTML-fájlba..." 18 \
  {HTML-fájlba írja az összes szûrt játszmát.}
menuText H ToolsExpFilterHTMLJS "Szûrõ exportálása HTML és JavaScript fájlba" 30 {Az összes kiszûrt játszmát HTML és JavaScript fájlba írja.}  
menuText H ToolsExpFilterRTF "Szűrő exportálása RTF fájlba..." 17 \
  {Írja az összes szűrt játékot RTF-fájlba, megőrizve a megjegyzések formázását}
menuText H ToolsExpFilterCB "Szűrő exportálása a ChessBase-be..." 17 \
  {Írja be az összes szűrt játékot egy új ChessBase adatbázisba}
menuText H ToolsImportOne "PGN-játszma importálása..." 0 \
  {PGN-formátumú játszma importálása}
menuText H ToolsImportFile "PGN-fájl importálása..." 2 \
  {PGN-fájl összes játszmájának importálása}
menuText H ToolsImportExportFolder "Adatbázismappák importálása/exportálása..." 0 \
  {Minden egyes mappában lévő PGN és ChessBase fájlt alakítson Scid adatbázissá, vagy minden Scid adatbázist ChessBase adatbázissá}
menuText H DbImportLumbra "Importálja a Lumbra Gigabase-t" 7 {Importálja a Lumbra Gigabase-jét egy új vagy egy nyitott adatbázisba, kihagyva a már meglévő játékokat}
menuText H DbImportAjedrezCorr "Import Ajedrez levelezés" 8 {Töltse le az Ajedrez Data levelezési játékokat egy új vagy egy nyitott adatbázisba, kihagyva a már meglévő játékokat}
menuText H DbImportAjedrezOTB "Import Ajedrez OTB" 16 {Töltse le az Ajedrez Data over-the-board játékokat egy új vagy egy nyílt adatbázisba, kihagyva a már meglévő játékokat}
menuText H DbImportMillionBase "Importálja a MillionBase-t" 7 {Töltse le a MillionBase 3.45-öt egy új vagy egy nyitott adatbázisba, és hagyja ki a már meglévő játékokat}
menuText H ToolsDownloadManager "Letöltéskezelő..." 0 {Motorok, felhőmotorok, adatbázisok és tanulmányok letöltése}
menuText H FileImportRTF "RTF játék importálása..." 0 \
  {Játék importálása a scidCommunity által létrehozott RTF-fájlból}
menuText H ToolsStartEngine1 "Az 1. motor elindítása" 3  {Elindítja az 1. motort.}
menuText H ToolsStartEngine2 "A 2. motor elindítása" 2  {Elindítja a 2. motort.}
menuText H ToolsCaptureBoard "Az aktuális tábla rögzítése..." 0  {Mentse el az aktuális táblát képként.}

# Play menu
menuText H Play "Játék" 0
menuText H LichessPuzzles "Lichess rejtvények" 0 {Oldja meg a Lichess rejtvényeket interaktívan}
menuText H Woodpecker "Harkály módszer" 0 {Tanítási taktika ciklusokban: ugyanaz a készlet, minden alkalommal gyorsabb}

# --- Correspondence Chess
menuText H CCResign "Feladás" 0 {Feladás (nem eMail útján)}
menuText H CCClaimDraw "Döntetlen igénylése" 10 {Lépés elküldése és döntetlen igénylése (nem eMail útján)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText H Options "Beállítások" 0
menuText H OptionsBoardGraphics "Mezõk..." 0 {A mezõk rajzolatának megváltoztatása}
translate H OptionsBGW {A mezõk rajzolatának kiválasztása}
translate H OptionsBoardGraphicsText {A világos és sötét mezõk grafikus fájljai:}
menuText H OptionsBoardNames "Játékosnevek..." 0 {Játékosnevek átszerkesztése}
menuText H OptionsExport "Exportálás" 1 {Exportálási beállítások változtatása}
menuText H OptionsExportPGNText "PGN fájl szövege" 0
menuText H OptionsExportHTMLText "HTML fájl szövege" 0
menuText H OptionsFonts "Karakterkészlet" 0 {Karakterkészlet változtatása}
menuText H OptionsFontsRegular "Szokásos" 0 {A szokásos karakterkészlet változtatása}
menuText H OptionsFontsMenu "Menü" 0 {A menük karakterkészletének a változtatása}
menuText H OptionsFontsSmall "Kisbetûs" 0 {A kisbetûs karakterkészlet változtatása}
menuText H OptionsFontsTiny "Apró" 0 {Változtassa meg az apró betûtípust}
menuText H OptionsFontsFixed "Rögzített" 0 {A rögzített szélességû karakterkészlet változtatása}
menuText H OptionsGInfo "Játszmainformáció" 0 {Játszmainformáció változtatása}
menuText H OptionsLanguage "Nyelv" 0 {A menü nyelvének kiválasztása}
menuText H OptionsMovesTranslatePieces "Figurák nevének lefordítása" 0 {Lefordítja a figurák nevének elsõ betûjét.}
menuText H OptionsMovesHighlightLastMove "Az utolsó lépés kiemelése" 0 {Az utolsó lépés kiemelése}
menuText H OptionsMovesHighlightLastMoveDisplay "Show Square" 0 {Utolsó lépés megjelenítése Kiemelés}
menuText H OptionsMovesHighlightLastMoveWidth "Szélesség" 0 {A vonal vastagsága}
menuText H OptionsMovesHighlightLastMoveColor "Szín" 0 {A vonal színe}
menuText H OptionsMovesHighlightLastMoveArrow "Nyíl megjelenítése" 0 {Tartalmazza a nyilat a kiemeléssel}
menuText H OptionsMovesHighlightLastMoveNag "Megjegyzési szimbólumok megjelenítése" 0
menuText H OptionsMovesHighlightLastMoveEval "Az értékelési szimbólumok megjelenítése" 0
menuText H OptionsMoves "Lépések" 0 {Lépések bevitelének beállításai}
menuText H OptionsGamelist "Játéklista" 0 {Játéklista opciók}
menuText H OptionsMovesAnimate "Megelevenítés ideje" 0 \
  {Beállítja az idõt lépések megelevenítéséhez.}
menuText H OptionsMovesDelay "Automatikus visszajátszás késleltetése..." 0 \
  {Beállítja a késleltetést automatikus visszajátszáshoz.}
menuText H OptionsMovesCoord "Lépés megadása koordinátákkal" 15 \
  {Koordinátákkal megadott lépést ("g1f3") is elfogad.}
menuText H OptionsMovesSuggest "Javaslat" 0 \
  {Be/kikapcsolja a lépésjavaslatot.}
menuText H OptionsShowVarPopup "Változatok ablaka" 0 {Be- vagy kikapcsolja a változatokat megjelenítõ ablakot.}  
menuText H OptionsRepetitionAlert "Ismétlési figyelmeztetések" 0 {Hogyan jelentsünk be ismételt pozíciót}
menuText H OptionsRepetitionOff "Le" 0 {Ne jelentsen be ismétléseket}
menuText H OptionsRepetitionBanner "Transzparens" 0 {Nem blokkoló szalaghirdetés megjelenítése, amely magától elhalványul}
menuText H OptionsRepetitionDialog "Felugró párbeszédpanel" 0 {Mutasson egy modális párbeszédpanelt, amelyet el kell vetni}
translate H RepetitionTwice {2-szeres ismétlés}
translate H RepetitionThreefold {Döntetlen – 3-szoros ismétlés}
menuText H OptionsMovesSpace "Szóközök a lépés sorszáma után" 0 {Szóközökkel egészíti ki a lépés sorszámát.}  
menuText H OptionsMovesEngineMoveNumbers "Számok mozgatása a motor ablakban" 0 {A mozgási számok megjelenítése a motorablak sorain}
menuText H OptionsMovesLichess "Lichess/ChessBase formátum megjegyzésekhez" 0 {Használja a Lichess/ChessBase formátumot négyzetes jelölõkhöz és nyilakhoz}
menuText H OptionsMovesKey "Billentyû-kiegészítés" 0 \
  {Be/kikapcsolja a billentyûzettel részlegesen bevitt lépések automatikus kiegészítését.}
menuText H OptionsMovesShowVarArrows "Nyilak megjelenítése a variációkhoz" 0 {Kapcsolja be/ki a nyilakat, amelyek különbözõ változatokban mutatják a mozgásokat}
menuText H OptionsMovesShowEngineVariationArrows "Nyilak megjelenítése a motorváltozatokhoz" 0 {Kapcsolja be/ki a nyilakat, amelyek a motor változási vonalait mutatják többPV módban}
menuText H OptionsMovesGlossOfDanger "Színkódolt Gloss of Danger" 0 {Kapcsolja be/ki a veszély színkódolt fényét}
translate H OptionsGlistWheelRows {Sorok kerékbevágásonként}
translate H OptionsMovesTreeDepth {Alapértelmezett fa ablak mozgási mélység}
translate H OptionsMovesEnginePvLength {Motor PV kijelző hossza}
translate H OptionsMovesEngineHistory {Motor keresési előzményeinek megjelenítése}
menuText H OptionsNumbers "Számformátum" 1 {Számformátum kiválasztása}
menuText H OptionsTheme "Téma" 0 {A program megjelenésének megváltoztatása}
menuText H OptionsWindows "Ablakok" 0 {Ablakbeállítások}
menuText H OptionsSounds "Hangok" 3 {Lépéseket bejelentõ hangok definiálása}
menuText H OptionsResources "Erõforrás..." 0 {Válasszon erõforrásfájlokat és mappákat}
menuText H OptionsWindowsDock "Ablakok helyhez rögzítése" 8 {Dock windows}
menuText H OptionsQuickFindBar "Gyorskereső sáv megjelenítése" 5 {A Gyorskeresés keresősáv megjelenítése vagy elrejtése a főablak tetején}
menuText H OptionsWindowsSaveLayout "Elrendezés mentése" 11 {Ablakelrendezés mentése}
menuText H OptionsWindowsRestoreLayout "Elrendezés visszaállítása" 11 {Ablakelrendezés visszaállítása}
menuText H OptionsResetGeometry "Állítsa vissza az ablak geometriáját" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText H OptionsLayoutDefault "1 (alapértelmezett)" 0
menuText H OptionsWindowsShowGameInfo "Játszmainformáció" 0 {Játszma adatainak megjelenítése ablakban}
menuText H OptionsWindowsAutoLoadLayout "Az elsõ elrendezés automatikus betöltése" 19 {Induláskor automatikusan betölti az elsõ ablakelrendezést.}
menuText H OptionsECO "ECO-fájl betöltése" 2 {Betölti az ECO-osztályozó fájlt.}
menuText H OptionsSpell "Helyesírás-ellenõrzõ fájl betöltése" 0 \
  {Betölti a helyesírás-ellenõrzõ fájlt.}
menuText H OptionsTable "Végjátéktáblázatok könyvtára" 0 \
  {Végjátéktáblázat-fájl kiválasztása; a könyvtárban levõ összes végjátéktáblázatot használatba veszi.}
menuText H OptionsRecent "Aktuális fájlok..." 3 \
  {A Fájl menüben megjelenített aktuális fájlok számának megváltoztatása}
menuText H OptionsBooksDir "A megnyitástár könyvtára" 6 {Kijelöli a megnyitástár könyvtárát.}
menuText H OptionsTacticsBasesDir "Az adatbázisok könyvtára" 4 {Kijelöli a taktikai (edzés) adatbázisok könyvtárát.}
menuText H OptionsPhotosDir "Fotók könyvtár" 0 {Beállítja a fényképek alapkönyvtárát}
menuText H OptionsThemeDir "Téma(k) Fájl:"  0 {Töltsön be egy GUI-témacsomag fájlt}
translate H OptionsThemeOmarchy {Kövesse az Omarchy témát}
menuText H OptionsSave "Beállítások mentése" 12 \
  "Minden beállítható értéket elment a $::optionsFile fájlba."
menuText H OptionsAutoSave "Beállítások automatikus mentése kilépéskor." 0 \
  {Automatikusan elment minden beállítást, amikor kilépsz SCID-bõl.}

# Help menu:
menuText H Help "Segítség" 0
menuText H HelpContents "Tartalomjegyzék" 0 {Megjeleníti a tartalomjegyzéket}
menuText H HelpIndex "Tárgymutató" 1 {Megjeleníti a tárgymutatót}
menuText H HelpGuide "Rövid ismertetõ" 0 {Rövid ismertetõt nyújt a program használatáról.}
menuText H HelpHints "Kérdés-felelet" 0 {Néhány hasznos tanács}
menuText H HelpContact "Címek" 0 {Fontosabb internetcímek}
menuText H HelpTip "A nap tippje" 2 {Hasznos tipp SCID használatához}
menuText H HelpStartup "Induló ablak" 0 {A program indításakor megjelenõ ablak}
menuText H HelpAbout "scidCommunity-rõl" 0 {Tájékoztatás scidCommunity-rõl}
menuText H UpdateCheck "Ellenőrizze a frissítéseket" 0 {Keresse meg a scidCommunity új verzióját}
translate H UpdateChecking "Frissítések keresése..."
translate H UpdateUpToDate "Ön a scidCommunity legújabb verzióját (%s) futtatja."
translate H UpdateAvailable "Elérhető a scidCommunity új verziója: %s\n\nJelenleg a következőt futtatod: %s."
translate H UpdateDownloadInstall "Letöltés és telepítés"
translate H UpdateViewRelease "Kiadási megjegyzések megtekintése"
translate H UpdateNotNow "Most nem"
translate H UpdateCheckFailed "A scidCommunity nem tudott frissítéseket keresni. Kérjük, ellenőrizze internetkapcsolatát, és próbálja újra."
translate H UpdateInstallConfirm "A scidCommunity %s letöltésre és telepítésre kerül.\n\nA scidCommunity bezárul, amikor a letöltés befejeződik, majd futtassa a telepítőt."
translate H UpdateDownloading "ScidCommunity %s letöltése..."
translate H UpdateDownloaded "Letöltve %s"
translate H UpdateDownloadFailed "A frissítés letöltése nem sikerült. Kérjük, próbálja újra később."

# Toolbar tooltips:
menuText H RotateBoard "Forgassa a táblát" 0 {Forgassa a táblát}

# Game info box popup menu:
menuText H GInfoHideNext "Elrejti a következõ lépést." 0
menuText H GInfoMaterial "Anyagi helyzetet." 0
menuText H GInfoFEN "FEN-formátum" 0
menuText H GInfoMarks "Mutatja a színes mezõket és nyilakat." 10
menuText H GInfoWrap "Hosszú sorok tördelése" 0
menuText H GInfoFullComment "Teljes kommentár" 7
menuText H GInfoPhotos "Fényképek" 1
menuText H GInfoTBNothing "Végjátéktáblázatok: nincs információ" 20
menuText H GInfoTBResult "Végjátéktáblázatok: csak eredmény" 20
menuText H GInfoTBAll "Végjátéktáblázatok: eredmény és a legjobb lépések" 42
menuText H GInfoDelete "Törli/helyreállítja ezt a játszmát." 0
menuText H GInfoMark "Megjelöli ezt a játszmát/megszünteti a jelölést." 0
menuText H GInfoInformant "Tájékoztató értékek határainak beállítása" 0

# General buttons:
translate H QuickFindShortcutHint {Ctrl+K}
translate H QuickFindCatAll {Minden}
translate H QuickFindCatCmd {Parancsok}
translate H QuickFindCatWin {Windows}
translate H QuickFindCatDb {Adatbázisok}
translate H QuickFindCatChess {Játékok és ECO}
translate H QuickFindCatPlay {Play & Engines}
translate H QuickFindCatPref {Preferences}
translate H QuickFindCatHelp {Segítség}
translate H QuickFindSecCmd {Parancsok és menük}
translate H QuickFindSecWin {Windows és ablaktáblák}
translate H QuickFindSecDb {Adatbázisok, fájlok és könyvjelzők}
translate H QuickFindSecChess {Játékok, játékosok és nyitások (ECO)}
translate H QuickFindSecPlay {Motorok, játék és edzés}
translate H QuickFindSecPref {Preferences}
translate H QuickFindSecHelp {Segítség}
translate H QuickFindPrefixCmd {> Parancsok}
translate H QuickFindPrefixWin {win: Windows}
translate H QuickFindPrefixDb {db: Adatbázisok}
translate H QuickFindPrefixEco {eco: Nyitások}
translate H QuickFindPrefixPlayer {játékos: Játékosok}
translate H QuickFindPrefixGame {játék: Játékok}
translate H QuickFindPrefixEng {hun: Motorok}
translate H QuickFindPrefixPref {pref: Preferences}
translate H QuickFindPrefixHelp {? Segítség}
translate H QuickFindViewList {Lista}
translate H QuickFindViewGrid {Rács}
translate H QuickFindShowMore {Továbbiak megjelenítése (+%d)}
translate H QuickFindShowLess {Mutass kevesebbet}
translate H QuickFindSuggested {Javasolt}
translate H QuickFindScopedPrefixes {Hatáskörű előtagok}
translate H QuickFindRecentSearches {Legutóbbi keresések}
translate H QuickFindClearHistory {Világos}
translate H QuickFindNoHistory {Nincsenek legutóbbi keresések}
translate H QuickFindNoResults {Nincsenek megfelelő elemek}
translate H QuickFindCountAll {%d eredmények}
translate H QuickFindCountTop {Top %d a %d}
translate H QuickFindEmptyHint {Nincs találat. Próbálkozzon másik kulcsszóval, vagy váltson kategóriát.}
translate H QuickFindFooterHint {↑↓ Navigálás · Enter Open · Tab Filter · Esc Close}
translate H QuickFindBadgeOpen {Nyitott}
translate H QuickFindFocusWindow {Fókusz vagy mutasd}
translate H QuickFindOpenWindow {Nyissa meg az ablakot}
translate H QuickFindActive {Aktív}
translate H QuickFindSearchGamesFmt {Játékok keresése a jelenlegi adatbázisban: %s}
translate H QuickFindSearchGamesSub {Az aktuális adatbázis szűrése és a játéklista megnyitása}
translate H QuickFindUciEngine {UCI motor · Indítsa el az elemzést}
translate H QuickFindReasonPlayMode {Lejátszási mód}
translate H QuickFindReasonNotRunning {Nem fut}
translate H QuickFindReasonClipbase {Klipbázis}
translate H QuickFindReasonReadOnly {Csak olvasható}
translate H QuickFindReasonNoGame {Nincs játék betöltve}
translate H QuickFindReasonEmptyDb {Üres adatbázis}
translate H QuickFindReasonUnavailable {Nem elérhető}

translate H LichessOpenExplore {Lichess OpenExplore}
translate H LichessTitle {Lichess Opening Explorer}
translate H LichessApiTokenReq {Lichess API token (kötelező):}
translate H LichessDatabase {Adatbázis:}
translate H LichessMasters {Mesterek}
translate H LichessGames {Lichess játékok}
translate H LichessPlayer {Játékos}
translate H LichessNumMoves {Lépések száma:}
translate H LichessTopGames {Legnépszerűbb játékok:}
translate H LichessRecentGames {Legutóbbi játékok:}
translate H LichessSinceYear {év óta:}
translate H LichessUntilYear {Évig:}
translate H LichessSinceMonth {óta (ÉÉÉÉ-HH):}
translate H LichessUntilMonth {Eddig (ÉÉÉÉ-HH):}
translate H LichessTimeControls {Időszabályzók}
translate H LichessRatingGroups {Értékelési csoportok}
translate H LichessPlayerName {Játékos felhasználónév:}
translate H LichessPlayerColor {Játékos színe:}
translate H LichessWhite {Fehér}
translate H LichessBlack {Fekete}
translate H LichessGameModes {Játékmódok}
translate H LichessRated {Értékelt}
translate H LichessCasual {Alkalmi}
translate H LichessTokenRequired {Lichess API token szükséges.\n\n2026 márciusától a Lichessnek API-tokenre van szüksége az Opening Explorer eléréséhez. Kérjük, írja be a tokent a fenti „Lichess API Token” mezőbe.\n\nTokent a következő címen hozhat létre: https://lichess.org/account/oauth/token}
translate H LichessPlayerRequired {Adjon meg egy Lichess felhasználónevet a Player adatbázishoz.}
translate H LichessQuerying {Lichess lekérdezése Intéző megnyitása...}
translate H LichessFailedQuery {Nem sikerült lekérdezni a Lichess Opening Explorert:\n%s}
translate H LichessPositionNotFound {A pozíció nem található a %s adatbázisban.\n\nAz API a következőt adta vissza:\n%s}
translate H LichessResultsTitle {Lichess Opening Explorer - %s adatbázis}
translate H LichessSummaryInfo {Összesen: %s játék |  Fehér nyer: %s (%s%%) |  Sorsolás: %s (%s%%) |  Fekete győzelem: %s (%s%%)}
translate H LichessNoGamesFound {Nem található játék erre a pozícióra.}
translate H LichessMoves {Mozgás:}
translate H LichessColMove {Lépés}
translate H LichessColWhite {Fehér}
translate H LichessColDraws {Döntetlen}
translate H LichessColBlack {Fekete}
translate H LichessColTotal {Teljes}
translate H LichessColWinPct {Győzelem%}
translate H LichessColAvgRating {Átl. értékelés}
translate H LichessColECO {ECO}
translate H LichessColOpening {Nyílás}
translate H LichessTopGamesTitle {Legnépszerűbb játékok:}
translate H LichessRecentGamesTitle {Legutóbbi játékok:}
translate H LichessColWinner {Győztes}
translate H LichessColWhiteRating {W.Rating}
translate H LichessColBlackRating {B. Értékelés}
translate H LichessColDate {Dátum}
translate H LichessLoadGameConfirm {Betölti a %s vs %s játékot (azonosító: %s) a klipbázisba?}
translate H LichessLoadGameTitle {Játék betöltése}
translate H LichessFetchGameFailed {Nem sikerült letölteni a következő játékot: %s:\n%s}
translate H LichessGameNotFound {A(z) %s játék nem található a Lichessen.}
translate H LichessImportFailed {Nem sikerült importálni a játékot:\n%s}
translate H LichessGameLoaded {A játék sikeresen betöltődött a klipbázisba.}

# Lichess Puzzles
translate H LichessPuzzlesTitle {Lichess rejtvények}
translate H LichessPuzzlesDailyTitle {Napi puzzle}
translate H LichessPuzzlesQuerying {Lichess rejtvények lekérdezése...}
translate H LichessPuzzlesFailed {Nem sikerült lekérdezni a Lichess rejtvényeket:\n%s}
translate H LichessPuzzlesParseError {Nem sikerült elemezni a rejtvényadatokat}
translate H LichessPuzzlesLoadError {Nem sikerült betölteni a rejtvény pozícióját}
translate H LichessPuzzlesSolve {Ön a sor! Találja meg a legjobb lépést.}
translate H LichessPuzzlesCorrect {Jó lépés!}
translate H LichessPuzzlesWrong {Nem ez a lépés – próbáljon ki valami mást.}
translate H LichessPuzzlesBestMove {A legjobb lépés!  Folytasd...}
translate H LichessPuzzlesSolved {Rejtvény megoldva! Gratulálok!}
translate H LichessPuzzlesPlaying {Rejtvény megoldása...}
translate H LichessPuzzlesStop {Állj}
translate H LichessPuzzlesNew {Új rejtvény}
translate H LichessPuzzlesHint {Kap egy tippet}
translate H LichessPuzzlesViewSolution {Megoldás megtekintése}
translate H LichessPuzzlesHintMsg {Nézd meg a darabot a %s oldalon.}
translate H LichessPuzzlesSolutionMsg {Megoldás:\n%s}
translate H LichessPuzzlesDifficulty {Nehézség:}
translate H LichessPuzzlesDiffEasiest {Nagyon könnyű}
translate H LichessPuzzlesDiffEasier {Könnyű}
translate H LichessPuzzlesDiffNormal {Közepes}
translate H LichessPuzzlesDiffHarder {Nehéz}
translate H LichessPuzzlesDiffHardest {Nagyon nehéz}
translate H LichessPuzzlesColor {Játssz mint:}
translate H LichessPuzzlesNextColor {Következő puzzle színe:}
translate H LichessPuzzlesSideToMove {Oldalt a mozgáshoz}
translate H LichessPuzzlesSolvedTitle {Rejtvény megoldva!}
translate H LichessPuzzlesTheme {Téma:}
translate H LichessPuzzlesMix {Egészséges keverék}
translate H LichessPuzzlesId {Puzzle ID}
translate H LichessPuzzlesPlays {Játszik}
translate H LichessPuzzlesThemes {Témák}
translate H LichessPuzzlesPerf {Írja be}
translate H LichessPuzzlesClock {Óra}
translate H LichessPuzzlesRated {Névleges}
translate H LichessPuzzlesGame {Játék}
translate H LichessPuzzlesNoNew {Nem találhatók új rejtvények ezekhez a beállításokhoz.\n\nMódosítsa a témát, a nehézségi fokot vagy a rejtvény színét.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate H ObuilderTitle {Builder megnyitása}
translate H ObuilderIntro {Hozzáadja a nyitott játékhoz, az asztali pozícióból a tanulnivaló lényeges sorokat. A játékok adatbázisa adja meg a lépéseket: a tiéd azok, akiket erős játékosok választanak, az ellenfélé azok, akikkel valószínűleg találkozni fogsz. A Lichess-felhő motorértékelései ellenőrzik őket, és megítélik, hogy az egyes sorok hol végződnek. A játékban lévő lépések megmaradnak.}
translate H ObuilderRepertoire {Repertoár}
translate H ObuilderLevel {Lefedettség}
translate H ObuilderLevelTip {Az ellenfél válaszai közül hányat takar a fájl. Nem az Ön lépéseit választja meg: az ellenfelek átlagos Elo-ja és stílusa igen. Gyors felkészülés: néhány sor, amit érdemes megnézni a meccs előtt. Klub: a válaszok találkoztak leggyakrabban. Verseny: egy fájl tanulmányozásra és lejátszásra. Enciklopédia: a ritka válaszok is. Minden választás kitölti a Speciális mezőket.}
translate H ObuilderLevelDesc_quick {Csak a fő válaszok, hogy megnézzük a meccs előtt: %s sorig, a %s mélyen mozog}
translate H ObuilderLevelDesc_club {A leggyakrabban előforduló válaszok: legfeljebb %s sor, a %s mélyen mozog}
translate H ObuilderLevelDesc_tournament {A ritkább válaszok is, hogy kevés ellenfél tudjon meglepni: akár %s sorig, %s mélyen mozog}
translate H ObuilderLevelDesc_encyclopedic {Szinte minden, amit lejátszanak, ritkán válaszol is: legfeljebb %s sorokig, a %s mélyre mozog}
translate H ObuilderLevel_quick {Gyors előkészület}
translate H ObuilderLevel_club {Klub}
translate H ObuilderLevel_tournament {Verseny}
translate H ObuilderLevel_encyclopedic {Enciklopédikus}
translate H ObuilderCustom {Szokás}
translate H ObuilderOppElo {Az ellenfelek átlagos Elo}
translate H ObuilderOppEloHelp {Találkozni fogsz erősebb játékosokkal is? Emelje a lefedettséget, ne az Elót.}
translate H ObuilderOppEloTip {Az Ön által várt ellenfelek átlagos értékelése: egy esemény esetében az adott eseményé; egyébként az elmúlt éved ellenfeleié. Mindkét oldalról dönt. Válaszaikat az ellenfelek közelmúltbeli meccseihez mérik 200 ponton belül; minél kevesebb ez, annál többet számít a teljes adatbázis. Az Ön lépéseit a legalább ilyen besorolású játékosok választják (2400-tól felfelé: legalább 2400-tól, e fölött túl kevés a játék). A fájl az erősebb ellenfelekkel szemben is megállja a helyét: ritkábban hagyják el, mint az átlagosak. 0 = minden ellenfél.}
translate H ObuilderStyle {A mozdulatok stílusa}
translate H ObuilderStyle_main {Fő vonalak}
translate H ObuilderStyleDesc_main {Azok a lépések, amelyeket az erős játékosok játszanak leginkább}
translate H ObuilderStyleTip_main {Minden lépésednél az, amelyet a leggyakrabban játszott azokban a játékokban, ahol az oldalad legalább az ellenfeled Elo-ja (haladó: Minimális Elo az én lépéseimhez).}
translate H ObuilderStyle_trending {Felkapott}
translate H ObuilderStyleDesc_trending {Milyen erős játékosok választanak leginkább az elmúlt években}
translate H ObuilderStyleTip_trending {Az elmúlt évek erős játékosai közül a legnagyobb arányú lépés (Advanced: Recent years).}
translate H ObuilderStyle_sidelines {Mellékvonalak}
translate H ObuilderStyleDesc_sidelines {Kevésbé játszott, de hangos mozdulatok: meglepik az ellenfelet}
translate H ObuilderStyleTip_sidelines {Olyan lépés a játékok 2-15%-ával, ami legalább olyan jó, mint a főlépés: felhőértékeléssel (a legjobb 0,3-án belül), ha van ilyen, különben zöld vagy ! / !? könyv mozdulat, különben a meccsek számával korrigált pontszám és a teljesítmény olyan magas.}
translate H ObuilderStyle_sharp {Éles}
translate H ObuilderStyleDesc_sharp {Összetett pozíciók és döntő eredmények}
translate H ObuilderStyleTip_sharp {Kevés döntetlen és legalább 45%-os pontszám; ellentétes szárnyakra várt királyok számítanak a javára.}
translate H ObuilderStyle_gambits {Gambitok}
translate H ObuilderStyleDesc_gambits {Kezdeményezésre és fejlesztésre adott anyag}
translate H ObuilderStyleTip_gambits {A legtöbbet játszott folytatásban az oldalad legalább egy gyalog lefelé van néhány féllépésen belül; ennek is legalább 42%-os pontszámot kell elérnie, és a felhőértékeléssel nem lehet rosszabb körülbelül -0,7-nél.}
translate H ObuilderStyle_solid {Szilárd}
translate H ObuilderStyleDesc_solid {Csendes pozíciók, cserék és csekély kockázat}
translate H ObuilderStyleTip_solid {Sok döntetlen, legalább 48%-os eredmény és néhány félmozdulattal felcserélt darabok.}
translate H ObuilderStyleFallback {A %s pozíciókban a stílus nem talált elmozdulást: ott fővonalakat használtak.}
translate H ObuilderSources {Források}
translate H ObuilderDatabase {Referencia adatbázis}
translate H ObuilderDatabaseTip {A statisztikák a játékokból származnak. Először a megnyitott Fa ablak adatbázisát kell kiválasztani.}
translate H ObuilderDatabaseHelp {Lényeges: minden lépés és százalék a játékából származik. Minél nagyobb és frissebb, annál jobb.}
translate H ObuilderBook {Könyv}
translate H ObuilderBookTip {Egy OpenBook Rich (.obr) könyv bírálja el a lépéseket: piros és ? / ?! az egyiket soha nem választják, zöld és ! / !? az egyek hangnak számítanak a Sidelines számára. Bármely könyv, a Polyglot (.bin) is, megadja a sor utolsó lépését, ahol az adatbázisban nincsenek játékok.}
translate H ObuilderNoBook {Nincs könyv}
translate H ObuilderOtherBook {Más...}
translate H ObuilderNoBookHint {A játékok és a felhőértékelés egyedül dönt. A legjobb egy ChessBase .ctg könyv, amely jó és rossz lépéseket jelöl (Eszközök: CTG konvertálása OBR-re); anélkül, hogy az Elo2400.bin jön a programmal.}
translate H ObuilderObrHint {A rossznak jelölt mozdulatokat soha nem választják ki, azok, amelyeket jónak jelöl, hangos mellékvonalnak számítanak.}
translate H ObuilderBinHint {Befejez egy sort, ahol az adatbázisban nincsenek játékok: Elo2400.bin azzal, amit 2400 feletti játékos választott. A legjobb egy ChessBase .ctg könyv, amely a jó és rossz mozdulatokat is megjelöli: Eszközök: CTG konvertálása OBR-re.}
translate H ObuilderBookMove {könyv}
translate H ObuilderCloudEval {Lichess felhőértékelés}
translate H ObuilderCloudEvalHelp {A motor véleménye a Sidelines-ről, a Gambits-ről és az egyes sorok végéről. A pozíciókat (FEN) a lichess.org címre küldjük.}
translate H ObuilderCloudEvalTip {Ingyenes és fiók nélkül. A Sidelines és a Gambits minőségére használatos, minden sor végén egy értékelő szimbólum, és az utolsó lépés, ahol az adatbázisban nincsenek játékok. A mély pozíciók gyakran hiányoznak; hálózat nélkül a fájl úgyis felépül.}
translate H ObuilderEvalDown {Lichess nem válaszolt: a fájl felhőértékelés nélkül készült.}
translate H ObuilderEvalMove {felhő értékelése}
translate H ObuilderReplyStats {Írja le, hogy az egyes válaszokat milyen gyakran játssza le}
translate H ObuilderReplyStatsHelp {Csak ott, ahol az ellenfélnek több válasza van, például: 3.Bc4 {Nf6 52%, Bc5 43% (52919 meccs)}}
translate H ObuilderReplyStatsTip {A válaszok előtti megjegyzés egy pillantással megmutatja, milyen gyakran játsszák le mindegyiket. A számok a felépítés napján érvényes teljes adatbázisra vonatkoznak, mint a Fa ablakban; A sorok sorrendje a sorok sorrendje, először az ellenfelek mai válaszai (lásd az Elo-jukat): az, amelyik megelőzte a régebben játszott választ, azt mondja, hogy "nemrég előtte". Kapcsolja ki a tisztább jelölés érdekében, például ha a fájl maszkba kerül.}
translate H ObuilderAdvanced {Fejlett}
translate H ObuilderOpt_pCutoff {Valószínűségi küszöb}
translate H ObuilderOptHelp_pCutoff {Az ellenfél válasza csak akkor szerepel, ha a játéknak legalább ez a része a kezdő pozícióból eléri azt. Alsó = nagyobb fájl.}
translate H ObuilderOptTip_pCutoff {A részesedés csak az ellenfél döntéseit számítja: a saját lépései nem csökkentik azt. A Quick prep értéke néhány rövid sort ad, a Tournament a verseny játékos fájlja.}
translate H ObuilderOpt_minGames {Minimum játékok}
translate H ObuilderOptHelp_minGames {A kevesebb játékban játszott válasz nem lép be: túl kevés ahhoz, hogy megkülönböztessen egy szokást a véletlentől.}
translate H ObuilderOptTip_minGames {Beszámítva a teljes referencia adatbázisban. A legtöbbet játszott válasz a kivétel: a sor folytatódik vele a lépéseid minimális játékáig.}
translate H ObuilderOpt_minGamesMine {Minimális játékok a mozdulatokhoz}
translate H ObuilderOptHelp_minGamesMine {Az egyik lépésed csak akkor jelölt, ha erős játékosok legalább ennyiszer megjátszották. Kevesebb játéknál egy sor megáll.}
translate H ObuilderOptTip_minGamesMine {Ha az erős játékosok játékai között egyetlen lépés sem éri el, akkor az adatbázis összes játéka kerül felhasználásra.}
translate H ObuilderOpt_maxPly {Maximális mélység}
translate H ObuilderOptHelp_maxPly {Félmozgás a kiindulási helyzeten túl.}
translate H ObuilderOptTip_maxPly {Az a vonal, amelyik megáll a körödben, továbbra is megkapja a lépésedet.}
translate H ObuilderOpt_maxLines {Maximális sorok}
translate H ObuilderOptHelp_maxLines {Korlát a sorok számában: a legvalószínűbbeket megtartjuk.}
translate H ObuilderOptTip_maxLines {A zsinórokat először a legvalószínűbb pozícióból növesztik, így a sapka a legritkábbakat vágja, bárhol is legyenek.}
translate H ObuilderOpt_maxReplies {Válaszok pozíciónként}
translate H ObuilderOptHelp_maxReplies {Legfeljebb hány ellenfél válaszol minden pozícióra.}
translate H ObuilderOptTip_maxReplies {A legtöbbet játszott válaszok az elsők.}
translate H ObuilderOpt_myAlternatives {Az Ön alternatívái}
translate H ObuilderOptHelp_myAlternatives {Második választás az oldaladon, a fő lépésed mellett.}
translate H ObuilderOptTip_myAlternatives {0 = csak egy mozdulat. Egy alternatíva úgy kezdődik, hogy annak valószínűségét megszorozzuk az alábbi súllyal, tehát a vonalai rövidebbek.}
translate H ObuilderOpt_altFactor {Az alternatívák súlya}
translate H ObuilderOptHelp_altFactor {0 és 1 között: minél alacsonyabb, annál rövidebbek a második választás sorai.}
translate H ObuilderOptTip_altFactor {Egy alternatíva valószínűsége a pozíció valószínűsége ennek a súlynak a szorzata.}
translate H ObuilderOpt_theoryElo {Minimum Elo a mozdulataimhoz}
translate H ObuilderOptHelp_theoryElo {A lépéseidet a legalább ennyire értékelt játékosok játékai közül válogatod össze. 0 = az ellenfelek elója.}
translate H ObuilderOptTip_theoryElo {0-val az ellenfelek átlagos elóját követi, egészen 2400-ig. Írj egy számot, hogy tanulj az erősebb játékosoktól, mint akikkel találkozol.}
translate H ObuilderOpt_trendYears {Az utóbbi évek}
translate H ObuilderOptHelp_trendYears {Hány elmúlt év számít aktuálisnak az ellenfél válaszai és a Felkapott stílus szempontjából.}
translate H ObuilderOptTip_trendYears {A folyó évtől visszaszámolva. Változnak a divatok: a húsz évvel ezelőtti válasz ma már aligha találkozik.}
translate H ObuilderOpt_modelGames {Modell játékok}
translate H ObuilderOptHelp_modelGames {Minden sort egy olyan játékkal zár, amelyből tanulni kell, és amelyet az Ön oldalán nyer (egy döntetlen, ahol a győzelem nem sokat ér).}
translate H ObuilderOptTip_modelGames {Előnyben részesítik az erős játékosokat, mindenekelőtt az Ön oldalán és egy nem sokkal gyengébb ellenféllel szemben, valamint az elmúlt években. Egy elvesztett játék soha nem jelenik meg.}
translate H ObuilderOpt_extendMain {Folytasd a sorokat}
translate H ObuilderOptHelp_extendMain {A küszöb alatt egy sor folytatódik a legtöbbet lejátszott válasszal ahelyett, hogy megállna.}
translate H ObuilderOpt_extendFloor {Milyen messzire folytatódnak a sorok}
translate H ObuilderOptHelp_extendFloor {Egy vonal a küszöb alatt megy tovább, miközben annak valószínűsége legalább ez a küszöbérték.}
translate H ObuilderOptTip_extendFloor {A ritka sorok közelebb kezdődnek hozzá, és hamarabb érnek véget, mint a főbbek. Magasabb = rövidebb vonalak; 0 = a maximális mélységig.}
translate H ObuilderOptTip_extendMain {A küszöb ezután dönti el, hogy a fájl hova ágazik; a sorok egy darabig folytatódnak, minél több, annál valószínűbb.}
translate H ObuilderCriticals {Adjon hozzá ritka, de veszélyes válaszokat}
translate H ObuilderCriticalsHelp {Csapdák, mozdulatok, amit a természetes válasz nem kezel, a hibákat meg kell büntetni: rövid sor, "Trükkös" vagy "Hiba" jelzéssel}
translate H ObuilderCriticalsTip {Csapda (aki megjátssza, az a pontszáma felett ér el), válasz, ahol a természetes válasz kudarcot vall, egy válasz csak egy jó választ tartalmaz, vagy egy hiba, amelyet érdemes megbüntetni (gyors, nem nyilvánvaló győzelem vagy éles pozíció). Az utolsó kettőnek felhőértékelésre van szüksége.}
translate H ObuilderCritTrap {Trükkös: játékosai az értékelésük felett %s Elo-t érnek el}
translate H ObuilderCritNatural {Trükkös: a természetes %s %s%%, %s %s%%}
translate H ObuilderCritOnly {Trükkös: csak a %s érvényes}
translate H ObuilderCritError {Hiba: büntesd meg (%s)}
translate H ObuilderRareLevel {Ritka a te szinteden: %s%% a legutóbbi játékok közül %s-%s, %s%% az összes játék közül}
translate H ObuilderRareNow {Most ritka: a legutóbbi játékok %s%%, az összes játék %s%%}
translate H ObuilderStyled {Stílus: %s}
translate H ObuilderRefMain {Fő vonalak: %s%%, %s játékok}
translate H ObuilderRefBest {A motor legjobbja: %s, %s a következő lépés előtt a mélységben %s}
translate H ObuilderRefOtb {Legjobb a táblán: pontszámok %s%% több, mint amennyit a játékosok értékelései előre jeleznek, összehasonlítva a többi lépéssel (%s játékok)}
translate H ObuilderBuild {Épít}
translate H ObuilderSearching {Keresés az adatbázisban...}
translate H ObuilderProgress {Pozíciók: %s, vonalak: %s}
translate H ObuilderCancelled {Törölve: semmit nem adtak hozzá a játékhoz}
translate H ObuilderMoved {A tábla megváltozott az építés során: semmit nem adtak hozzá a játékhoz}
translate H ObuilderSummary {Most a játékban: %s sorok, %s lépések, %s félmozdulatok mélyen}
translate H ObuilderFromStart {A kiinduló helyzetből}
translate H ObuilderGames {%s játékok}
translate H ObuilderAhead {nemrég megelőzte %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate H WoodpeckerTitle {Harkály módszer}
translate H WoodpeckerColName {Készlet}
translate H WoodpeckerColExercises {Gyakorlatok}
translate H WoodpeckerColCycle {Ciklus}
translate H WoodpeckerColProgress {Ezt a ciklust}
translate H WoodpeckerColLast {Utolsó ülés}
translate H WoodpeckerColDays {Napok}
translate H WoodpeckerColTime {Megoldási idő}
translate H WoodpeckerColResults {megoldva/nem sikerült}
translate H WoodpeckerColPct {Pontszám}
translate H WoodpeckerColDate {Dátum}
translate H WoodpeckerColDuration {Időtartam}
translate H WoodpeckerColPoints {Pontok}
translate H WoodpeckerNew {Új készlet...}
translate H WoodpeckerOpenDatabase {Nyissa meg a Puzzle adatbázist}
translate H WoodpeckerTrain {Vonat}
translate H WoodpeckerEvaluate {Értékeld...}
translate H WoodpeckerStats {Statisztika}
translate H WoodpeckerDelete {Töröl}
translate H WoodpeckerContinue {Folytatás (Enter)}
translate H WoodpeckerSessionOptions {Ülés}
translate H WoodpeckerAutoPause {Szünet minden gyakorlat után}
translate H WoodpeckerNoIdlePause {Ne álljon meg üresjáratban (az óra folyamatosan jár)}
translate H WoodpeckerPausedAfter {Az edzés után szünetel. Lépjen végig a megoldáson, majd nyomja meg a Continue (Enter) gombot.}
translate H WoodpeckerPause {Szünet}
translate H WoodpeckerResume {Folytatás}
translate H WoodpeckerEnd {Munkamenet befejezése}
translate H WoodpeckerNoSets {Még nincs beállítva: nyomja meg az Új készlet gombot a Scid-hez mellékelt rejtvények elindításához, további letöltéshez az Lichess oldalról, vagy PGN-könyv használatához.}
translate H WoodpeckerUnrated {%d a %d gyakorlatoknak nincs ! / !! pontok: értékelje a készletet, hogy megszerezze ezeket a bónuszokat (a korábbi munkameneteket is újra pontozzák).}
translate H WoodpeckerCycleOver {A %d ciklus befejeződött. Pihenjen %s-ig, majd kezdődik a következő ciklus, a napok felével.}
translate H WoodpeckerCycleLine {Ciklus %d: %d/%d kész, %d nap tervezett, határidő %s.}
translate H WoodpeckerQuotaLine {Ma: %d a %d gyakorlatokat.}
translate H WoodpeckerQuotaRaised {Kicsit lemaradtál: a mai cél az %d helyett %d.}
translate H WoodpeckerDeadlineMoved {A szünet után a határidő %d nappal, %s-ra tolódott; a napi cél %d.}
translate H WoodpeckerOverStretch {A ciklus elérte a tervezett hosszának kétszeresét: a határidő %s marad, a napi cél pedig %d.}
translate H WoodpeckerDeleteAsk {Törli a "%s" készletet az adatbázisával és a statisztikákkal együtt?}
translate H WoodpeckerNewTitle {Új Woodpecker készlet}
translate H WoodpeckerName {Név}
translate H WoodpeckerFromLichess {Rejtvények a következőtől: Lichess}
translate H WoodpeckerFromPuzzles {Rejtvények a Scid-ben (osztályozott Lichess rejtvények)}
translate H WoodpeckerAdvanced {Fejlett}
translate H WoodpeckerUseLichess {Szerezzen rejtvényeket a Lichess-tól a mellékelt készletek helyett}
translate H WoodpeckerPicking {A rejtvények kiválasztása...}
translate H WoodpeckerShortAsk {Csak %d a %d a kért rejtvények a te szinteden maradnak a Scid-ben szereplők között.

Töltse le a másikat %d Lichesstől?

Nem: a készlet a talált feladványokkal jön létre.}
translate H WoodpeckerNoPuzzles {Ehhez a szinthez, témához és oldalhoz nem maradt rejtvény.}
translate H WoodpeckerCount {Gyakorlatok}
translate H WoodpeckerDifficulty {Nehézség}
translate H WoodpeckerTheme {Téma}
translate H WoodpeckerThemeMix {Vegyes (ajánlott)}
translate H WoodpeckerColor {Oldal}
translate H WoodpeckerColor_both {Mindkét}
translate H WoodpeckerColor_white {Fehér}
translate H WoodpeckerColor_black {Fekete}
translate H WoodpeckerToken {Lichess token}
translate H WoodpeckerFromFile {PGN vagy Scid adatbázis (pl. könyv)}
translate H WoodpeckerFileHelp {Minden játék, amely egy beállított pozícióból indul, gyakorlattá válik: fő vonala a megoldás, a variációkat figyelmen kívül hagyjuk. A szerzőé! és !! tartják.}
translate H WoodpeckerDays1 {Első ciklus (napok)}
translate H WoodpeckerRestDays {Pihenés a ciklusok között (napok)}
translate H WoodpeckerDaysHelp {Minden későbbi ciklus az előző napok felét kapja: a cél az, hogy minden ciklusban felére csökkenjen a megoldási idő.}
translate H WoodpeckerLoad {Körülbelül %d gyakorlatok naponta %d napon keresztül.}
translate H WoodpeckerLoadOneDay {Minden %d gyakorlat egy nap alatt.}
translate H WoodpeckerLoadLeft {Körülbelül %d gyakorlat naponta a %d napig.}
translate H WoodpeckerCircle {Belső kör...}
translate H WoodpeckerCircleTitle {Belső kör}
translate H WoodpeckerCircleIntro {Nincs elég idő az egész készlethez? Csak az első gyakorlatokat tartsa meg: ezek válnak a ciklusodba, és ismételd meg, ahányszor csak akarod, a szokásos pihenőnapokkal és statisztikákkal. Semmi sem törlődik: a többi gyakorlat megvárja, amíg eldönti, mit kezdjen velük.}
translate H WoodpeckerCircleSize {Gyakorlatok a körben}
translate H WoodpeckerCircleOf {a %d}
translate H WoodpeckerCircleDaysLeft {Napok vannak hátra a ciklusból %d}
translate H WoodpeckerCircleDaysNext {A ciklus napjai %d}
translate H WoodpeckerCircleRest {A többi %d gyakorlat:}
translate H WoodpeckerCircleKeep {Tartsa őket zárva ebben a készletben}
translate H WoodpeckerCircleMove {Helyezze át őket most egy új készletbe}
translate H WoodpeckerCircleGive {Add vissza őket a mellékelt rejtvényekhez}
translate H WoodpeckerCircleKeepHelp {Ajánlott. A készletben maradnak a magukkal! és !! és kimaradnak a ciklusokból. Nyissa meg őket később a Belső körrel...: akkor jönnek a kör után.}
translate H WoodpeckerCircleMoveHelp {Önálló halmazzá válnak, amelyet saját ütemterv szerint képeznek ki; ez a halmaz csak a kört tartja meg.}
translate H WoodpeckerCircleGiveHelp {Végleg otthagyják ezt a készletet, és egy új készlet újra megrajzolhatja őket. A statisztikái megmaradnak.}
translate H WoodpeckerCircleOpenNow {Ez a ciklus befejezi a kört, majd folytatódik a %d megnyitott gyakorlatokkal. Minden későbbi ciklus megtartja ezt a sorrendet: először a kör, majd a többi.}
translate H WoodpeckerCircleOpenNext {A %d ciklustól kezdve minden ciklusban megvan az összes %d gyakorlat: először a kör, majd a nyitottak.}
translate H WoodpeckerCircleNewName {Az új készlet neve}
translate H WoodpeckerCircleStart {Indítsa el a kört}
translate H WoodpeckerCircleState {Ez a készlet egy belső kört edz: az első %d gyakorlatokat. A másik %d zárolva van. Mi történjen velük?}
translate H WoodpeckerCircleOpenHere {Nyissa meg őket ebben a készletben, a kör után}
translate H WoodpeckerCircleOpenMove {Helyezze át őket egy új készletbe}
translate H WoodpeckerCircleOpenGive {Add vissza őket a mellékelt rejtvényekhez}
translate H WoodpeckerCircleOpen {Nyitott}
translate H WoodpeckerCircleGiveAsk {Visszaadja a %d gyakorlatokat a mellékelt rejtvényekhez? Végleg elhagyják ezt a halmazt (a statisztikáid megmaradnak), és egy új halmaz ismét megrajzolhatja őket.}
translate H WoodpeckerCirclePart {%s, 2. rész}
translate H WoodpeckerCircleNote {Belső kör: edzi az első %d gyakorlatokat; %d több zárva van (Belső kör... a megnyitáshoz).}
translate H WoodpeckerCircleNone {Ebben a ciklusban túl kevés gyakorlat van egy belső körhöz.}
translate H WoodpeckerCircleMoved {A %d gyakorlatok átkerültek az új "%s készletbe".}
translate H WoodpeckerDanger {Veszélyzóna}
translate H WoodpeckerReset {Statisztikák visszaállítása...}
translate H WoodpeckerResetTitle {Statisztikák visszaállítása}
translate H WoodpeckerResetAsk {Indítsa újra a "%s"-t az 1. ciklustól, mintha új lenne?

Eddigi statisztikáit (%d lejátszott gyakorlatok) a készlet mappájában archiváljuk, nem töröljük: a "Statisztikák visszaállítása" visszahozza őket. A gyakorlatok és azok! és !! maradjanak olyanok, amilyenek. Egy belső kör eltávolításra kerül, így a ciklus ismét a teljes készlet.}
translate H WoodpeckerResetDo {Reset}
translate H WoodpeckerRestore {%s statisztikáinak visszaállítása...}
translate H WoodpeckerRestoreAsk {Visszahozza a %s-on félretett statisztikákat?}
translate H WoodpeckerRestoreSwap {Az aktuálisak (%d gyakorlatok) a helyükre kerülnek, így vissza lehet váltani.}
translate H WoodpeckerCreate {Teremt}
translate H WoodpeckerBadNumber {Érvénytelen szám: %s}
translate H WoodpeckerNoDifficulty {Válasszon legalább egy nehézséget és több gyakorlatot.}
translate H WoodpeckerDownloading {Rejtvények letöltése innen: Lichess...}
translate H WoodpeckerBuilding {A készlet adatbázisának felépítése...}
translate H WoodpeckerCreateFailed {A készlet nem hozható létre:
%s}
translate H WoodpeckerCreated {Készlet készült: %d gyakorlatok.}
translate H WoodpeckerFewer {Lichess adta %d a %d rejtvényeket kértek.}
translate H WoodpeckerNoFile {Nem olvasható %s}
translate H WoodpeckerSkipped {%d a játékokat kihagyták (nincs beállítási pozíció vagy nincs mozgás).}
translate H WoodpeckerMarksIncluded {A kulcs mozog! és !! már meg vannak jelölve, így elkezdheti. A készletet továbbra is saját motorral értékelheti annak menüjéből.}
translate H WoodpeckerEvalRecommended {Értékelje most a felülvizsgálattal? Erősen ajánlott: jelöli a kulcsmozgásokat! és !!, amelyek bónuszpontokat szereznek. Gyakorlatonként körülbelül egy másodpercet vesz igénybe, és később is elvégezhető.}
translate H WoodpeckerLevel_easiest {A legkönnyebb}
translate H WoodpeckerLevel_easier {Könnyebb}
translate H WoodpeckerLevel_normal {Normál}
translate H WoodpeckerLevel_harder {Nehezebben}
translate H WoodpeckerLevel_hardest {A legnehezebb}
translate H WoodpeckerEvalBusy {Az értékelés már folyamatban van.}
translate H WoodpeckerSomeAnnotated {A megjegyzések már jelen vannak a következő napon %d a %d gyakorlatokat. Kiegészíti a többit az ismertetővel, vagy felülír mindent az ismertetővel?}
translate H WoodpeckerComplete {Kiegészítve a felülvizsgálattal}
translate H WoodpeckerOverwrite {Felülírás az ismertetővel}
translate H WoodpeckerAllAnnotated {Az összes %d gyakorlat már jegyzett, így az áttekintés nem kötelező. Felülírja a szerző jelzéseit a recenzióéval?}
translate H WoodpeckerKeep {Tartsa meg a megjegyzéseket}
translate H WoodpeckerEvaluating {A készlet értékelése...}
translate H WoodpeckerEvalPhase_deep {Áttekintés: a megoldások keresése}
translate H WoodpeckerEvalPhase_shallow {Áttekintés: mely lépések nyilvánvalóak}
translate H WoodpeckerEvalPhase_write {A jelek írása}
translate H WoodpeckerEvalDone {Elkészült az értékelés: %d gyakorlatok; %d mozog jelölt ! és %d megjelölve !!, ki %d mozog, hogy megtalálja.}
translate H WoodpeckerNoEngine {Nincs konfigurálva UCI-motor (Eszközök > Motorok).}
translate H WoodpeckerEvalAsk {Értékelje %d gyakorlatok ezzel a motorral:}
translate H WoodpeckerOtherMode {Egy másik edzés vagy játék a tábla használata.}
translate H WoodpeckerDatabaseBusy {A készlet adatbázisa nem olvasható, amíg egy másik játék vagy edzés használja a táblát. Fejezze be, majd próbálja újra.}
translate H WoodpeckerDatabaseUnsaved {A készlet adatbázisában nem mentett módosítások vannak. Mentse el vagy dobja el őket, mielőtt folytatná.}
translate H WoodpeckerNoSlot {Nincs szabad adatbázis-hely a munkamenethez: zárjon be egy adatbázist, és próbálja újra.
(%s)}
translate H WoodpeckerRestAsk {A pihenőnapok a következő napon érnek véget: %s. Egyébként elindítja a ciklust %d?}
translate H WoodpeckerUnratedShort {%d a gyakorlatokat nem értékelik: ott csak a sor számít.}
translate H WoodpeckerRes1 {megoldva}
translate H WoodpeckerRes2 {sikertelen}
translate H WoodpeckerPaceHead {Átlagos}
translate H WoodpeckerPacePer {gyakorlatonként}
translate H WoodpeckerPaceTarget {cél %s s}
translate H WoodpeckerCardStreak {Csík}
translate H WoodpeckerCardPoints {Pontok}
translate H WoodpeckerCardDeadline {Határidő}
translate H WoodpeckerStreakSub {sorban tiszta}
translate H WoodpeckerPointsSub {a lehetséges}
translate H WoodpeckerDaysLeft {napok vannak hátra}
translate H WoodpeckerExercise {Gyakorlat %d a %d}
translate H WoodpeckerWhiteToMove {Fehér a mozgáshoz}
translate H WoodpeckerBlackToMove {Fekete a mozgáshoz}
translate H WoodpeckerYourMove {A te lépésed.}
translate H WoodpeckerSolved {Megoldva!}
translate H WoodpeckerFailed {Sikertelen.}
translate H WoodpeckerPoints {+%s / %s}
translate H WoodpeckerNoMarks {(nincs értékelve: nem ! / !! bónusz még)}
translate H WoodpeckerQuotaDone {A mai cél elérve! Folytasd, vagy fejezd be az ülést.}
translate H WoodpeckerSolutionShown {Lépjen végig a megoldáson a táblán vagy a kártyán, majd nyomja meg az Enter billentyűt.}
translate H WoodpeckerPaused {Szüneteltetve.}
translate H WoodpeckerAutoPaused {Szünet: két percig nem mozdul. A távollét nem számít.}
translate H WoodpeckerSessionOver {Az ülés vége}
translate H WoodpeckerCycleComplete {A ciklus %d kész!}
translate H WoodpeckerSumDate {Dátum}
translate H WoodpeckerSumDuration {Időtartam}
translate H WoodpeckerSumExercises {Gyakorlatok befejezve}
translate H WoodpeckerSumPoints {%s a %s pontokat}
translate H WoodpeckerSumAvg {Gyakorlatonkénti átlag}
translate H WoodpeckerSumQuota {A mai cél}
translate H WoodpeckerSumCompare {Az előző ciklushoz képest: %d gyorsabb, %d lassabb, %d hibák javítva, %d új hibák.}
translate H WoodpeckerSumReview {Áttekintéshez: gyakorlatok %s}
translate H WoodpeckerCyclesTitle {Ciklusok}
translate H WoodpeckerSessionsTitle {Munkamenetek}
translate H WoodpeckerStatsNote {A pontok az értékelési jegyeket %d használják. A korábbi munkamenetek ugyanazokkal a pontokkal vannak újraértékelve, így a ciklusok tisztességesen összehasonlíthatók.}
translate H WoodpeckerNoData {Még nincs ciklus}
translate H WoodpeckerChartLegend {oszlopok: megoldási idő szaggatott: cél (az előző ciklus felére csökkentve)}
translate H WoodpeckerTagline {Oldja meg újra és újra ugyanazt a készletet, minden alkalommal gyorsabban.}
translate H WoodpeckerExit {Hagyja el az ülést}
translate H WoodpeckerMore {További gyakorlatok}
translate H WoodpeckerToday {Ma}
translate H WoodpeckerCycleShort {Ciklus %d}
translate H WoodpeckerDaysPlanned {%d nap tervezett}
translate H WoodpeckerExercisesShort {gyakorlatokat}
translate H WoodpeckerDeadline {határidő %s}
translate H WoodpeckerHidden {A megoldás itt fog megjelenni.}
translate H WoodpeckerSumCycle {Ciklus}
translate H WoodpeckerTokenSave {Mentse el és ellenőrizze}
translate H WoodpeckerTokenCreate {Hozzon létre egy tokent (hatóköri rejtvény: olvassa el)}
translate H WoodpeckerTokenOk {✓ A token működik: %s.}
translate H WoodpeckerTokenRating {Rejtvény értékelése %s.}
translate H WoodpeckerTokenNoScope {Ebből a tokenből hiányzik a puzzle:read hatókör: hozzon létre egyet a fenti hivatkozással.}
translate H WoodpeckerTokenInvalid {Lichess nem ismeri ezt a tokent.}
translate H WoodpeckerTokenUnchecked {A tokent nem lehetett ellenőrizni (nincs kapcsolat?). Úgy fogják használni, ahogy van.}
translate H WoodpeckerTokenChecking {A token ellenőrzése...}
translate H WoodpeckerTokenMissing {Nincs token? Ez is működik, a fent megadott rejtvényértékeléssel (Lichess profil, Rejtvények). A letöltés lassabb, és előkerülhetnek a Lichess-en már megoldott rejtvények; tokennel gyorsabb.}
translate H WoodpeckerPreset_automatic {Automatikus (egyszerűbb)}
translate H WoodpeckerPreset_standard {Normál (ajánlott)}
translate H WoodpeckerPreset_challenge {Kihívó}
translate H WoodpeckerPreset_tough {Kemény (többnyire a szint feletti)}
translate H WoodpeckerPreset_custom {Szokás...}
translate H WoodpeckerPresetHelp_automatic {Többnyire egyszerű taktikák, egyszerre látni őket: a könyv első célja.}
translate H WoodpeckerPresetHelp_standard {Negyeddel könnyebb, a legtöbb a szinted körül, néhány nehezebb – a könyv Könnyű és Középhaladó részeinek aránya.}
translate H WoodpeckerPresetHelp_challenge {A szinted körül és felett, erős játékosoknak (például a könyv Haladó része).}
translate H WoodpeckerPresetHelp_tough {Többnyire jóval a szint felett, erős játékosoknak, akik szeretnének nyújtani.}
translate H WoodpeckerPresetHelp_custom {Válaszd ki magad az egyes Lichess szintek részesedését.}
translate H WoodpeckerPresetRating {A szintek a Lichess rejtvény értékeléséhez (%s) vonatkoznak.}
translate H WoodpeckerPresetNoRating {A szintek a Lichess rejtvény értékeléséhez viszonyítva vannak.}
translate H WoodpeckerRatingAsk {Az Ön Lichess rejtvényértékelése}
translate H WoodpeckerBadRating {Adja meg Lichess rejtvény értékelését (400-3200): ez a Lichess profilodon, a Rejtvények alatt található.}
translate H WoodpeckerPresetStated {A szintek az Ön által megadott értékeléshez (%s) vonatkoznak.}
translate H WoodpeckerDataDir {Woodpecker Method adatmappa (üres: Scid saját)}
translate H WoodpeckerNoDataDir {A Woodpecker adatmappa nem található:\n%s\n\nA meghajtó csatlakoztatva van? A mappa beállítása az Opciók > Erőforrások menüpontban.}
translate H WoodpeckerDataDirMove {%d A harkálykészletek az előző adatmappában vannak:\n%s\n\nÁthelyezi őket az újba?\n%s\n\nNem: az új mappa üresen kezdődik, és a halmazok ott maradnak, ahol vannak.}
translate H WoodpeckerDataDirHasSets {Az új adatmappa már tartalmazza a %d készleteket (más számítógépről szinkronizálva?):\n%s\n\nA Scid ezeket használja. Az előző mappa készletei itt maradnak:\n%s}

# Board screenshot
menuText H ToolsScreenshot "Board Screenshot" 0 \
  {Mentse el az aktuális táblapozíciót PNG-képként}
translate H ScreenshotTitle {Board Screenshot}
translate H ScreenshotFileType {PNG képek}
translate H ScreenshotOverwrite {Már létezik ilyen nevű fájl. Felülírni?}
translate H ScreenshotError {A képernyőképet nem sikerült elmenteni.}
translate H ScreenshotSaved {A tábla képernyőképe mentve:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText H ToolsPublishLichessStudy "Az aktuális játék közzététele a Lichess Study számára..." 0 \
  {Tedd közzé az aktuális játékot egyik Lichess-tanulmányod új fejezeteként}
translate H LichessStudyTitle {Közzététel a Lichess-tanulmányban}
translate H LichessStudyToPublish {Közzététel: %s (játékonként egy fejezet)}
translate H LichessStudyToken {Lichess token:}
translate H LichessStudyCreateToken {Hozzon létre egy tokent (hatókör tanulmányozása: olvasás és tanulmányozás: írás)}
translate H LichessStudySearch {Tanulmány keresése:}
translate H LichessStudyChapterSettings {Fejezet beállításai}
translate H LichessStudyOrientation {Tájolás:}
translate H LichessStudyOrientationAuto {Automatikus}
translate H LichessStudyAnalysisMode {Elemzési mód:}
translate H LichessStudyModeNormal {Normál elemzés}
translate H LichessStudyModeConceal {A következő lépések elrejtése}
translate H LichessStudyModePractice {Gyakorolj számítógéppel}
translate H LichessStudyModeGamebook {Interaktív óra}
translate H LichessStudyCreateNew {Vagy hozzon létre egy új tanulmányt}
translate H LichessStudyName {Név:}
translate H LichessStudyVisibility {Láthatóság:}
translate H LichessStudyVisPrivate {Magán}
translate H LichessStudyVisUnlisted {Nem listázott}
translate H LichessStudyVisPublic {Nyilvános}
translate H LichessStudyCreateAndPublish {Hozzon létre és tegye közzé}
translate H LichessStudyAddByLink {Tanulmány, amelyhez hozzájárul (link):}
translate H LichessStudyUnnamed {Tanulmány %s}
translate H LichessStudyAddButton {Hozzáadás}
translate H LichessStudyReload {Lista újratöltése}
translate H LichessStudyPublishButton {Közzététel}
translate H LichessStudyPublishGames {Közzététel a Lichess-tanulmányban (%s)...}
translate H LichessStudyAddedByLink {linkkel hozzáadva}

translate H LichessStudyNeedToken {Illessze be Lichess tokenjét, és nyomja meg a "Mentés" gombot.}
translate H LichessStudyLoading {Tanulmányaid betöltése...}
translate H LichessStudyAccountStatus {Fiók %s: %s tanulmányok. Válasszon egyet, és nyomja meg a "Közzététel" gombot.}
translate H LichessStudyTokenInvalid {A token érvénytelen karaktereket tartalmaz: másold ki újra a Lichessből.}
translate H LichessStudySaveTokenFirst {Először mentse el a Lichess tokenjét.}
translate H LichessStudyChecking {A %s tanulmány ellenőrzése...}
translate H LichessStudyPickStudy {Először válasszon egy tanulmányt a listáról.}
translate H LichessStudyAddLinkPrompt {Illessze be egy tanulmány linkjét, pl. https://lichess.org/study/AbCd1234}
translate H LichessStudyNameLength {A tanulmány nevének 2–100 karakter hosszúnak kell lennie.}
translate H LichessStudyCreating {„%s” tanulmány létrehozása...}
translate H LichessStudyCreateFailed {Nem sikerült létrehozni a „%s” tanulmányt: %s\n\nSemmit sem tettek közzé.}
translate H LichessStudyDbClosed {Az adatbázis már nincs nyitva.}
translate H LichessStudyTooManyGames {Kiválasztott %s játékot, de egy Lichess-tanulmány legfeljebb %s fejezetet tartalmaz.}
translate H LichessStudyNoGame {A táblán nincs játék.\n\nJátékok adatbázisból való közzétételéhez válassza ki őket a Játéklistában, és használja a jobb gombbal kattintva.}
translate H LichessStudyNoUsername {A felhasználónév nem olvasható ki a Lichess válaszból.}
translate H LichessStudyCurlNotFound {curl nem található: beszélni kell Lichess-szel.}
translate H LichessStudyGameNotFound {A %s játék nem található az adatbázisban.}
translate H LichessStudyCannotRead {Nem olvasható a játék %s: %s}

translate H LichessStudyFull {a tanulmány megtelt: egy Lichess-tanulmány legfeljebb %s fejezetet tartalmaz.}
translate H LichessStudyNoAnswer {Nincs válasz Lichesstől: ellenőrizze az internetkapcsolatot.}
translate H LichessStudy401 {Érvénytelen vagy lejárt token (401).}
translate H LichessStudy403 {Engedély megtagadva (403): a tokenből hiányzik a study:read/study:write hatókör, vagy nem tud írni ebbe a tanulmányba.}
translate H LichessStudy404 {A tanulmány nem található (404), vagy privát, és Ön nem tagja.}
translate H LichessStudy429 {Túl sok kérés érkezett Lichesshez (429): várjon egy percet, és próbálja újra.}
translate H LichessStudyHttpError {Lichess (HTTP %s): %s}
translate H LichessStudyUnexpected {Váratlan válasz Lichesstől (HTTP %s). %s}
translate H LichessStudyNetworkError {Hálózati hiba: %s}

translate H LichessStudyOvfFree {A %s-nak csak %s ingyenes fejezete van a %s-ból (a Lichess-korlát), de Ön %s játékot szeretne közzétenni.}
translate H LichessStudyOvfFull {A "%s" megtelt: egy Lichess-tanulmány legfeljebb %s fejezetet tartalmaz.}
translate H LichessStudyOvfQuestion {%s\n\nMit akarsz csinálni?}
translate H LichessStudyOvfFirst {Csak az első %s játékokat tedd közzé itt (%s nem kerül közzétételre)}
translate H LichessStudyOvfSplit {Tegye közzé az első %s játékot itt, a többit pedig %s egy új tanulmányban}
translate H LichessStudyOvfAllNew {Tegye közzé az összes %s játékot egy új tanulmányban}
translate H LichessStudyOvfName {A tanulmány új neve:}

translate H LichessStudyCancelled {Közzététel törölve: semmit sem tettek közzé.}
translate H LichessStudyCheckingFree {Ingyenes fejezetek ellenőrzése a következőben: "%s"...}
translate H LichessStudyPublishing {%s játék(ok) közzététele a következőben: "%s"...}
translate H LichessStudyGamesNotPublished {A játékokat nem tették közzé, mert a tanulmány megtelt: %s.}
translate H LichessStudyEmptyNew {Az új „%s” tanulmány elkészült, de egyik játékot sem tartalmazza (%s).}
translate H LichessStudyNothingPublished {Semmit sem tettek közzé.%s}
translate H LichessStudyReport {Létrehozva %s a %s fejezetek (%s).%s\n\nMegnyitja a tanulmányt a böngészőben?}
translate H LichessStudyReportItem {%s itt: %s}
translate H LichessStudyNoChapters {Nem készült fejezet.%s}
translate H LichessStudyReports {Lichess jelentések: %s}

translate H About {Körülbelül}
translate H AboutConfigDir {Konfigurációs könyvtár: %s}
translate H Back {Vissza}
translate H Apply {Alkalmazni}
translate H Browse {Tallóz}
translate H Cancel {Mégse}
translate H Continue {Tovább}
translate H Clear {Töröl}
translate H Close {Bezár}
translate H Contents {Tartalom}
translate H Defaults {Alapértékek}
translate H InvertSearch {Invert Search}
translate H Delete {Töröl}
translate H Graph {Grafikon}
translate H Help {Segítség}
translate H Hide {Elrejt}
translate H Import {Import}
translate H Index {Tárgymutató}
translate H LoadGame {Játszma betöltése}
translate H PgnOpenInViewer {Megnyitás a PGN Viewerben}
translate H MergeGame {Játszma beolvasztása}
translate H MergeVariation {Változat egyesítése}
translate H MergeVariationIn {Változat egyesítése}
translate H MergeGames {Játszmák beolvasztása}
translate H MergeIncludeVars {Tartalmazzon változatokat és megjegyzéseket}
translate H MergeUpToMove {Mozgásig:}
translate H MergeUnsavedGame {a nyitott játék, még nincs mentve}
translate H MergeChooseGame {Válassza ki a listából azt a játékot, amelybe bele szeretne kapcsolódni.}
translate H MergeNothingNew {Ebben a játékban már megvannak ezek a lépések.}
translate H Preview {Elõnézet}
translate H Revert {Elvet}
translate H Rename {Átnevezés}
translate H Save {Ment}
translate H Presets {Előbeállítások}
translate H SavePreset {Keresési előbeállítás mentése}
translate H PresetName {Előre beállított név:}
translate H Search {Keres}
translate H Stop {Állj}
translate H Store {Tárol}
translate H Update {Frissít}
translate H ChangeOrient {Ablak elhelyezkedésének változtatása}
translate H ShowIcons {Ikonok megjelenítése} ;# ***
translate H None {Nincs}
translate H First {Elsõ}
translate H Current {Aktuális}
translate H Last {Utolsó}

# General messages:
translate H game {játszma}
translate H games {játszma}
translate H move {lépés}
translate H moves {lépés}
translate H all {mind}
translate H Yes {Igen}
translate H No {Nem}
translate H AreYouSure {Biztos vagy benne?}
translate H Both {Mindkettõ}
translate H King {Király}
translate H Queen {Vezér}
translate H Rook {Bástya}
translate H Bishop {Futó}
translate H Knight {Huszár}
translate H Pawn {Gyalog}
translate H White {Világos}
translate H Black {Sötét}
translate H Player {Játékos}
translate H Rating {Értékszám}
translate H RatingDiff {Értékszámkülönbség (világos - sötét)}
translate H AverageRating {Átlagos értékszám}
translate H Event {Esemény}
translate H Site {Helyszín}
translate H Country {Ország}
translate H IgnoreColors {A szín közömbös}
translate H Date {Dátum}
translate H EventDate {Az esemény dátuma}
translate H Decade {Évtized}
translate H Year {Év}
translate H Month {Hónap}
translate H Months {január február március április május június július augusztus szeptember október november december}
translate H Days {vasárnap hétfõ kedd szerda csütörtök péntek szombat}
translate H YearToToday {Az utolsó egy évben}
translate H YearToTodayTooltip {Dátum beállítása 1 évtõl a mai napig}
translate H Result {Eredmény}
translate H Round {Forduló}
translate H Length {Hossz}
translate H ECOCode {ECO-kód}
translate H ECO {ECO}
translate H Deleted {törölt}
translate H SearchResults {A keresés eredménye}
translate H OpeningTheDatabase {Adatbázis megnyitása}
translate H Database {Adatbázis}
translate H MenuDatabaseSlot {Alap %d: %s}
translate H MenuImportIntoSlot {ide: %d: %s}
translate H Filter {Szûrõ}
translate H noGames {Nincs találat}
translate H allGames {Összes játszma}
translate H empty {üres}
translate H clipbase {vágóasztal}
translate H score {Eredmény}
translate H StartPos {Kezdõállás}
translate H Total {Összesen}
translate H readonly {read-only} ;# ***

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate H DbDlBusy {Már folyamatban van egy játékgyűjtemény importálása. Kérjük, várja meg, amíg befejeződik.}
translate H DbDlTarget {Tedd be a játékokat:}
translate H DbDlNewBase {Egy új adatbázis}
translate H DbDlNoDuplicates {Azok a játékok, amelyek egy nyitott adatbázisban már vannak (ugyanazok a játékosok, dátum, eredmény és lépések), kimaradnak, így a későbbi újraimportálás csak az új játékokat adja hozzá.}
translate H DbDlNewBaseTitle {Nevezze el az új adatbázist}
translate H DbDlBaseOpen {Az adatbázis %s nyitva van. Zárja be, vagy válasszon másik nevet.}
translate H DbDlConfirm {%d fájlok, %s összességében letölti és kicsomagolja. Kicsomagolva a játékoknak többszöröse szabad lemezterületre van szükségük az importálás során. Folytatja?}
translate H DbDlDownloading {Letöltés %s: %s / %s}
translate H DbDlDownloadingNoSize {Letöltés %s: %s}
translate H DbDlUnpacking {Kicsomagolás %s...}
translate H DbDlFailed {%s nem sikerült letölteni:
%s}
translate H DbDlUnreachable {A szervert nem lehetett elérni, vagy már nem rendelkezik a fájllal.}
translate H DbDlIncomplete {A letöltés leállt, mielőtt a teljes fájl megérkezett volna.}
translate H DbDlNoDownloader {A letöltéshez curl vagy a Tcl tls csomag szükséges.}
translate H DbDlNo7z {A .7z fájl kicsomagolásához 7-Zip (7zz, 7z vagy 7za) vagy bsdtar szükséges. Telepítse valamelyiket, vagy csomagolja ki saját maga, és válassza ki a benne lévő .pgn vagy .si5 fájlt.}
translate H DbDlUnpackFailed {%s nem lehetett kicsomagolni:
%s}
translate H DbDlNoGames {Nem található PGN fájl vagy Scid adatbázis itt: %s.}
translate H DbDlNeedPgn {Ez a fájl egy Scid adatbázis, amely csak új adatbázissá válhat. Ha játékokat szeretne hozzáadni egy nyitott adatbázishoz, töltse le a PGN-fájlok egyikét.}
translate H DbDlExists {%s már létezik. Válasszon másik nevet az új adatbázisnak.}
translate H DbDlLumbraBrowser {A Lumbra Gigabase csak a weboldaláról tölthető le, amely most megnyílik a böngészőjében.}
translate H DbDlLumbraNew {Új adatbázishoz töltse le a "Lumbra's Gigabase OTB, si5 - Scid 5.0" (vagy "Online") vagy a PGN-fájlok egyikét.}
translate H DbDlLumbraUpdate {Az adatbázis frissítéséhez töltsön le egy PGN-fájlt, például "OTB részleges %d". Az adatbázisban már meglévő játékok kimaradnak.}
translate H DbDlLumbraThenChoose {Amikor a letöltés befejeződött, kiválasztja a letöltött fájlt.}
translate H DbDlLumbraWaiting {Kattintson az OK gombra, amikor a letöltés befejeződött, majd válassza ki a letöltött fájlt.}
translate H DbDlLumbraFiles {Lumbra Gigabase fájljai}
translate H DbDlChooseFile {Válassza ki a letöltött Lumbra Gigabase fájlját}
translate H DbImportTwicLatest {TWIC importálása (legújabb)}
translate H DbImportTwicCurrentYear {TWIC importálása (jelenlegi év)}
translate H DbImportTwicAll {TWIC importálása (minden probléma)}
translate H DbDlTwicChecking {A legújabb TWIC-probléma ellenőrzése...}
translate H DbDlTwicProgress {TWIC # letöltése%d (%d -ból %d)...}
translate H DbDlTwicUnpacking {TWIC # kicsomagolása és egyesítése%d (%d -ból %d)...}
translate H DbDlTwicMissing {%d -ból %d A TWIC-problémákat nem sikerült letölteni:
%s

Importálja a letöltött problémákat?}

# Import games (skip duplicates):
translate H ImportInto {Importálás ide:}
translate H ImportStripComments {Törölje le az importált játékok megjegyzéseit}
translate H Clipbase {Klipbázis}
translate H NoWritableDatabases {Nincsenek nyitva írható adatbázisok. Először nyissa meg vagy hozzon létre egy adatbázist.}
translate H Imported {Importált}
translate H Updated {Frissítve}
translate H Into {-ba}
translate H Skipped {Kihagyva}
translate H DuplicateGame {duplikált játék}
translate H DuplicateGames {duplikált játékok}
translate H PgnErrorsWarnings {PGN hibák/figyelmeztetések:}
translate H NoPgnErrorsWarnings {PGN hibák vagy figyelmeztetések nélkül.}
translate H NoPgnGameFound {A beillesztendő szöveg nem tartalmaz PGN játékot.}
translate H AddGamesConfirm {Hozzáadás %1$d játékok az adatbázisba "%2$s"?}
translate H NoGameSelected {Nincs játék kiválasztva a listában}
translate H GameCopied {A játék a vágólapra másolva}
translate H GamesCopied {%d vágólapra másolt játékok}
translate H GamePasted {A játék beillesztve a vágólapról}
translate H GamesPasted {%d a vágólapról beillesztett játékok}

# Standard error messages:
translate H ErrNotOpen {Ez az adatbázis nincs megnyitva.}
translate H ErrReadOnly {Ez az adatbázis csak olvasható; nem lehet megváltoztatni.}
translate H ErrSearchInterrupted {Keresés megszakítva; az eredmények hiányosak.}
translate H ErrNoClockComments {Ebben a játékban nem találhatók [%clk] órára vonatkozó megjegyzések.    A funkció használatához adja hozzá az óraidõt a Megjegyzés ablakon keresztül (Ctrl+E).}
translate H WebInterfaceMissing {A webes felület (scid-web) nem része ennek a telepítésnek. Az 5.1.4.88 utáni kiadási csomagokkal együtt érkezik.}
translate H WebInterfaceFailed {A webes felület nem indul el:}
translate H WebInterfaceOpenBases {A scidCommunity-ben megnyitott adatbázisok csak olvashatóak a webes felületen. Ha játékokat szeretne menteni a böngészőből, először zárja be az adatbázist itt.\n\nA böngészőben megnyitott adatbázis nem nyitható meg itt, amíg a webes felület le nem áll.}
translate H WebInterfaceOpenBasesWin {A scidCommunityban megnyitott adatbázisok nem nyithatók meg a webes felületen. Az egyik böngészőben való használatához először zárja be itt.\n\nA böngészőben megnyitott adatbázis nem nyitható meg itt, amíg a webes felület le nem áll.}
translate H ErrFileInUse {Hiba: a fájl már használatban van. Kérjük, zárjon be minden más alkalmazást, amely ezt az adatbázist használja.}

# Drag and drop
translate H DndCannotOpenUri {Az URI nem nyitható meg}
translate H DndInvalidUri {Érvénytelen URI}
translate H DndUriRejected {URI elutasítva}
translate H DndUriRejectedDetail {Scid adatbázisok (.si5, .si4, .si3) vagy PGN/EPD fájlok.}
translate H DndEmptyUriList {Nem található fájl az eldobott URI-listában}
translate H DndOwnerDidntRespond {Az eldobás sikertelen: a kiválasztás tulajdonosa nem válaszolt}




# Game information:
translate H twin {iker}
translate H deleted {törölt}
translate H comment {megjegyzés}
translate H hidden {rejtett}
translate H LastMove {Utolsó lépés}
translate H NextMove {Következõ}
translate H GameStart {Játszma eleje}
translate H LineStart {Elágazás eleje}
translate H GameEnd {Játszma vége}
translate H LineEnd {Elágazás vége}

# Player information:
translate H PInfoAll {Eredmények az <b>összes</b> játszma alapján}
translate H PInfoFilter {Eredmények a <b>szûrt</b> játszmák alapján}
translate H PInfoAgainst {Eredmények, ha az ellenfél}
translate H PInfoMostWhite {Leggyakoribb megnyitások világosként}
translate H PInfoMostBlack {Leggyakoribb megnyitások sötétként}
translate H PInfoRating {Értékszám alakulása}
translate H PInfoBio {Életrajz}
translate H PInfoEditInfo {Információ szerkesztése}
translate H PInfoEloFile {Fájl}

# Tablebase information:
translate H Draw {Döntetlen}
translate H with {with}
translate H only {csak}
translate H lose {veszítenek}
translate H loses {veszít}

# Tip of the day:
translate H Tip {Tipp}
translate H TipAtStartup {Tipp induláskor}
translate H TipConvertPGN {PGN fájlok konvertálásával jobb teljesítményt érhet el}

# Tree window menus:
menuText H TreeFile "Fájl" 0
menuText H TreeFileFillWithBase "Adatbázis betöltése a gyorsítótárba" 0 {Betölti a gyorsítótárba a megnyitott adatbázis összes játszmáját.}
menuText H TreeFileFillWithGame "Játszma betöltése a gyorsítótárba" 0 {Betölti a gyorsítótárba a megnyitott adatbázis aktuális játszmáját.}
menuText H TreeFileSetCacheSize "A gyorsítótár mérete" 14 {Beállítja a gyorsítótár méretét.}
menuText H TreeFileCacheInfo "Gyorsítótár-használat" 12 {Tájékoztató a gyorsítótár használatáról}
menuText H TreeFileSave "Cache-fájl mentése" 11 {Elmenti a faszerkezet-cache-fájlt (.stc)}
menuText H TreeFileFill "Cache-fájl feltöltése" 14 \
  {Feltölti a cache-fájlt gyakori megnyitásokkal.}
menuText H TreeFileBest "Legjobb játszmák listája" 0 {Megmutatja a legjobb játszmákat a fáról.}
menuText H TreeFileGraph "Grafikon" 0 {Megmutatja ennek a faágnak a grafikonját.}
menuText H TreeFileCopy "Szöveg másolása a vágólapra" 0 \
  {A kiírt statisztikai adatokat a vágólapra másolja.}
menuText H TreeFileClose "Faablak bezárása" 10 {Bezárja a faszerkezet-ablakot.}
menuText H TreeMask "Maszk" 0
menuText H TreeMaskNew "Új" 0 {Új maszk}
menuText H TreeMaskOpen "Megnyitás" 0 {Maszk megnyitása}
menuText H TreeMaskOpenRecent "Nyissa meg a legutóbbi lehetõséget" 0 {Nyissa meg a legutóbbi maszkot}
menuText H TreeMaskSave "Mentés" 5 {Maszk mentése}
menuText H TreeMaskClose "Bezárás" 0 {Maszk bezárása}
menuText H TreeMaskFillWithGame "Feltöltés játszmával" 1 {Maszk feltöltése játszmával}
menuText H TreeMaskFillWithBase "Feltöltés adatbázissal" 2 {Maszk feltöltése az adatbázis összes játszmájával}
menuText H TreeMaskInfo "Információ" 0 {Az aktuális maszk fõbb adatai}
menuText H TreeMaskDisplay "Maszk térkép megjelenítése" 0 {Maszkadatok megjelenítése fa formában}
menuText H TreeMaskSearch "Keresés" 0 {Keresés az aktuális maszkban}
menuText H TreeSort "Rendezés" 0
menuText H TreeSortAlpha "ABC" 0
menuText H TreeSortECO "ECO-kód" 0
menuText H TreeSortFreq "Gyakoriság" 0
menuText H TreeSortScore "Pontszám" 0
menuText H TreeOpt "Beállítások" 0
menuText H TreeOptSlowmode "Lassú üzemmód" 0 {Lassú frissítés (nagy pontosság)}
menuText H TreeOptFastmode "Gyors üzemmód" 0 {Gyors frissítés (nincsenek lépéscserék)}
menuText H TreeOptFastAndSlowmode "Gyors és lassú üzemmód" 1 {Gyors majd lassú frissítés}
menuText H TreeOptStartStop "Automatikus frissítés" 0 {Átváltja a faszerkezet-ablak automatikus frissítését.}
menuText H TreeOptLock "Rögzítés" 0 {A fát az aktuális adatbázishoz köti ill. a kötést feloldja.}
menuText H TreeOptAutoLoadMask "Az utolsó maszk automatikus betöltése" 0 \
  {A legutóbb használt maszk automatikus megnyitása, amikor egy fa ablak nyílik meg}
menuText H TreeOptTraining "Edzés" 0 {Edzésüzemmód be- vagy kikapcsolása}
menuText H TreeOptDepth "Mozgassa a mélységet" 0 {A fában megjelenítendõ féllépések száma (1-4)}
menuText H TreeOptAutosave "Cache-fájl automatikus mentése" 11 \
  {A faablak bezárásakor automatikusan elmenti a cache-fájlt.}
menuText H TreeHelp "Segítség" 0
menuText H TreeHelpTree "Segítség a fához" 0
menuText H TreeHelpIndex "Tartalom" 0
menuText H TreeFindGames "Játszmák keresése megjegyzéssel" 0 {Azon játszmák listájának összeállítása, ahol ezt a lépést megjegyzéssel játszották}
translate H SaveCache {Cache mentése}
translate H Training {Edzés}
translate H PlayFromHere {Játssz innen}
translate H PlayFromHereHelp {A motor akkor válaszol, ha először eléri az idő- vagy mélységhatárt. A nulla azt jelenti, hogy nincs korlát erre a mezőre.}
translate H PlayFromHereLimit {Állítsa be az idő- és mélységhatárt}
translate H PlayFromHereBusy {Először fejezze be az aktuális áttekintést, vagy fejezze be a játékot.}
translate H TreeTrainingEndOfLine {Elérkezett a sor vége.}
translate H TreeTrainingMoveNotInBase {Ez a lépés nem szerepel az adatbázisban.}
translate H LockTree {Rögzítés}
translate H TreeDepth {Fa mélysége (fél mozgás):}
translate H TreeLocked {rögzítve}
translate H TreeTimingSearch {keresés}
translate H TreeTimingStats {statisztika}
translate H TreeBest {Legjobb}
translate H TreeBestGames {A fa legjobb játszmái}
translate H TreeFindAnyAnn {bármilyen megjegyzés}
translate H TreeFindStalePos {Az aktuális állás már nem egyezik a fa jegyzetekkel ellátott állásával.\nTérj vissza hozzá, és próbáld újra.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate H TreeTitleRow \
{Lépés                         ECO       Gyakoriság  Eredm. ÁtlÉlõ Telj. avLen Átl.év %Döntetlen %Gyõzelem}
translate H TreeTotal {ÖSSZESEN}
translate H TreeWindowTitle {Fa}
translate H DoYouWantToSaveFirst {Akarod elõbb menteni?}
translate H AddToMask {Add hozzá a maszkhoz}
translate H RemoveFromMask {Vedd ki a maszkból}
translate H AddThisMoveToMask {Add hozzá ezt a lépést a maszkhoz}
translate H SearchMask {Keresés a Maszkban}
translate H DisplayMask {Kijelzõ maszk}
translate H Nag {NAG-kód}
translate H Marker {Jelölés}
translate H Include {Belevesz}
translate H Exclude {Kizár}
translate H MainLine {Fõváltozat}
translate H Bookmark {Könyvjelzõ}
translate H NewLine {Soremelés}
translate H ToBeVerified {Ellenõrizni kell}
translate H ToTrain {Gyakorolni kell}
translate H Dubious {Kétes}
translate H ToRemove {Törölni kell}
translate H NoMarker {Nincs jelölés}
translate H ColorMarker {Szín}
translate H WhiteMark {Fehér}
translate H GreenMark {Zöld}
translate H YellowMark {Sárga}
translate H BlueMark {Kék}
translate H RedMark {Piros}
translate H CommentMove {Lépés kommentálása}
translate H CommentPosition {Állás kommentálása}
translate H AddMoveToMaskFirst {Elõbb add hozzá a lépést a maszkhoz}
translate H OpenAMaskFileFirst {Elõbb nyiss meg egy maszkfájlt}
translate H Positions {Állások}
translate H Moves {Lépések}

# Finder window:
menuText H FinderFile "Fájl" 0
menuText H FinderFileSubdirs "Keresés az alkönyvtárakban" 0
menuText H FinderFileClose "A fájlkeresõ bezárása" 15
menuText H FinderSort "Rendezés" 0
menuText H FinderSortType "Típus" 0
menuText H FinderSortSize "Méret" 0
menuText H FinderSortMod "Idõ" 0
menuText H FinderSortName "Név" 0
menuText H FinderSortPath "Útvonal" 0
menuText H FinderTypes "Típusok" 0
menuText H FinderTypesScid "SCID-adatbázisok" 0
menuText H FinderTypesOld "Régi formátumú SCID-adatbázisok" 5
menuText H FinderTypesPGN "PGN-fájlok" 0
menuText H FinderTypesEPD "EPD-fájlok" 0
menuText H FinderTypesRep "Repertoárfájlok" 0
menuText H FinderHelp "Segítség" 0
menuText H FinderHelpFinder "Segítség a fájlkeresõhöz" 0
menuText H FinderHelpIndex "Tartalom" 0
translate H FileFinder {Fájlkeresõ}
translate H FinderDir {Könyvtár}
translate H FinderDirs {Könyvtárak}
translate H FinderFiles {Fájlok}
translate H FinderUpDir {fel}
translate H FinderCtxOpen {Megnyit}
translate H FinderCtxBackup {Biztonsági másolat}
translate H FinderCtxCopy {Másol}
translate H FinderCtxMove {Áthelyez}
translate H FinderCtxDelete {Töröl}

# Player finder:
menuText H PListFile "Fájl" 0
menuText H PListFileUpdate "Frissít" 0
menuText H PListFileClose "Játékoskeresõ bezárása" 16
menuText H PListSort "Rendezés" 0
menuText H PListSortName "Név" 0
menuText H PListSortElo "Élõ" 0
menuText H PListSortGames "Játszmák" 0
menuText H PListSortOldest "Legrégibb" 0
menuText H PListSortNewest "Legújabb" 3

# Tournament finder:
menuText H TmtFile "Fájl" 0
menuText H TmtFileUpdate "Frissít" 0
menuText H TmtFileClose "A versenykeresõ bezárása" 18
menuText H TmtSort "Rendezés" 0
menuText H TmtSortDate "Dátum" 0
menuText H TmtSortPlayers "Játékosok" 0
menuText H TmtSortGames "Játszmák" 1
menuText H TmtSortElo "Élõ" 0
menuText H TmtSortSite "Helyszín" 0
menuText H TmtSortEvent "Esemény" 0
menuText H TmtSortWinner "Gyõztes" 0
translate H TmtLimit "Lista hossza"
translate H TmtMeanElo "Legkisebb átlagos Élõ"
translate H TmtNone "Nem találtam hozzá versenyt."

# Graph windows:
menuText H GraphFile "Fájl" 0
menuText H GraphFileColor "Mentés Color PostScript-ként..." 7
menuText H GraphFileGrey "Mentés Greyscale PostScript-ként..." 7
menuText H GraphFileClose "Ablak bezárása" 8
menuText H GraphOptions "Beállítások" 0
menuText H GraphOptionsWhite "Világos" 0
menuText H GraphOptionsBlack "Sötét" 0
menuText H GraphOptionsBoth "Mindkettõ" 1
menuText H GraphOptionsPInfo "A játékosinformáció játékosa" 0
menuText H GraphOptionsEloFile "Elo az értékelési fájlból" 0
menuText H GraphOptionsEloDB "Elo adatbázisból" 0
translate H GraphFilterTitle "Szûrõgrafikon: gyakoriság 1000 játszmánként"
translate H GraphAbsFilterTitle "Szûrõgrafikon: játszmák gyakorisága"
translate H GraphWinPctTitle "Szűrési grafikon: Nyerési % (1-0 és 0-1) az aktuális pozíciónál évenként"
translate H ConfigureFilter {Állítsd be az X tengelyt évre, értékszámra vagy lépésre}
translate H FilterEstimate "Becslés"
translate H TitleFilterGraph "scidCommunity: Szûrõgrafikon"
translate H WinPct "Nyerés %"
translate H GraphLine "Vonaldiagram"
translate H GraphBar "Oszlopdiagram"
translate H GraphPopup "Felugró tábla"
translate H PgnVarClose {Zárja be az összes változatot}
translate H PgnVarOpen {Nyissa meg az összes változatot}
translate H PgnEvaluate {Értékelje}
translate H PgnSaveEval {Értékelés mentése}
translate H PgnOptShort "Rövid (3 soros) fejléc"
translate H PgnOptSymbols "Szimbolikus megjegyzések"
translate H PgnOptIndentC "Behúzás Megjegyzések"
translate H PgnOptIndentV "Behúzás Variációk"
translate H PgnOptColumn "Oszlopstílus (soronként egy mozdulat)"
translate H PgnOptSpace "Szóköz a számok áthelyezése után"
translate H PgnOptStripMarks "Távolítsa el a színes négyzet/nyíl kódokat"
translate H PgnOptBoldMainLine "Használjon félkövér szöveget a fővonali mozgásokhoz"
translate H PgnOptCenter "Aktuális mozgás középre"

# Analysis window:
translate H AddAllVariations {Add hozzá az összes változatot}
translate H AddMove {Lépés beszúrása}
translate H RemoveMove {Mozgatás eltávolítása}
translate H Annotate {Lásd el értékelõ jelekkel}
translate H FinishGame {Fejezd be a játszmát}
translate H StartEngine {Indítsd el a motort}
translate H LockEngine {Tartsd a motort ennél az állásnál}
translate H AnalysisCommand {Elemzésparancs}
translate H PreviousChoices {Korábbi választások}
translate H AnnotateTime {Két lépés közötti idõ másodpercben}
translate H AnnotateAll {Mindkét fél lépéseihez}
translate H AnnotateWhite {Csak világos lépéseihez}
translate H AnnotateBlack {Csak sötét lépéseihez}
translate H AnnotateBlundersOnlyScoreChange {Az elemzés durva hibának tekinti a lépést, ha az értékelés megváltozása: }
translate H LowPriority {Alacsony CPU-prioritás}
translate H ConfigureInformant {Értékelõ jelek definiálása}
translate H Informant!? {Érdekes lépés}
translate H Informant? {Gyatra lépés}
translate H Informant?? {Durva hiba}
translate H Informant?! {Kétes lépés}
translate H Informant+= {Világosnak némi elõnye van}
translate H Informant+/- {Világosnak jelentõs elõnye van}
translate H Informant+- {Világosnak döntõ elõnye van}
translate H Informant+-- {A játszma eldölt}
translate H AnalysisAutoCommentTooltip {Generálj mesterséges intelligencia kommentárt az egész játékhoz}
translate H MoveLabelBest {Legjobb}
translate H MoveLabelExcellent {Kiváló}
translate H MoveLabelGood {Jó}
translate H MoveLabelInaccuracy {Pontatlanság}
translate H MoveLabelMistake {Hiba}
translate H MoveLabelBlunder {Durva hiba}
translate H MoveLabelBrilliant {Ragyogó}
translate H MoveLabelGreat {Nagyszerű}
translate H MoveLabelMiss {Elszalasztott lehetőség}
translate H MoveLabelForced {Kényszer}
translate H MoveLabelBook {Elmélet}
translate H GameComment {Játék megjegyzés}
translate H GameCommentTooltip {Keresse meg a játékot megjegyzésekkel ellátott mozdulatok után, és készítsen AI-összefoglalót}
translate H ReviewGameButton {Parti áttekintése}
translate H ReviewGameButtonTooltip {Az aktuális vonal minden lépésének áttekintése és értékelése}
translate H ReviewMoveButton {Lépésmegjegyzés}
translate H ReviewMoveButtonTooltip {Az innen játszott lépés értékelése és beírása}
translate H ReviewSettings {Áttekintés beállításai}
translate H ReviewSettingsTooltip {Configure the review settings}
translate H ToolsWhatThreat {Mi fenyeget?}
translate H ToolsWhatThreatTooltip {Kérdezd meg a motort, mivel fenyeget a soron következő fél}
translate H WhatThreatRunning {Már fut egy fenyegetés-elemzés.}
translate H WhatThreatNoEngine {Nincs beállított motor. Válassz egyet az Eszközök -> Motorlista menüben, vagy nyiss előbb egy motorablakot.}
translate H WhatThreatNoPosition {Nincs mit megvizsgálni.}
translate H WhatThreatNoMove {Itt nincs megjegyzendő lépés. Előbb lépj a játszma egyik lépésére.}
translate H WhatThreatFailed {A fenyegetés-elemzést nem sikerült elindítani: %s}
translate H WhatThreatNothingForcing {%s-nek itt nincs semmi kényszerítő: egy lépés sem nyer anyagot és nem ad sakkot.}
translate H ReviewVerifier {Ellenőrző motor}
translate H ReviewVerifierOff {Kikapcsolva (nincs ellenőrzés)}
translate H ReviewVarLines {Kiírandó változatok}
translate H ReviewVarCp {Változat-küszöb (cp)}
translate H ReviewReplaceMarks {Cserélje ki az ütköző jegyeket és értékeléseket}
translate H ReviewLabelsTab {Címkék}
translate H ReviewLabelsIntro {Ezek választják ki, hogy az ismertető mely szavakat írja be a játék költözési megjegyzéseibe (Játék áttekintése, kötegelt megjegyzések és megjegyzések mozgatása egyaránt); %eval …] mindig ki van írva; a tábla jeleit ezek a dobozok nem változtatják meg.}
translate H ReviewLabelDescBest {a legfelső lépés, a motor első számú választása}
translate H ReviewLabelDescExcellent {csúszás, kevesebb, mint 2% elvesztett nyerési esély}
translate H ReviewLabelDescGood {csúszás, 2–5%-os nyerési esély elveszett}
translate H ReviewLabelDescInaccuracy {hiba, 5-10% elveszett nyerési esély}
translate H ReviewLabelDescMistake {hiba, 10-20% elveszett nyerési esély}
translate H ReviewLabelDescBlunder {hiba, 20% vagy több nyerési esély elveszett}
translate H ReviewLabelDescBrilliant {alapos áldozat, a legjobb lépés és még nem nyert}
translate H ReviewLabelDescGreat {az egyetlen lépés, megtartja a játékot, vagy megment egy elvesztett pozíciót}
translate H ReviewLabelDescMiss {győztes előnyt dobtak el}
translate H ReviewLabelDescForced {az egyetlen legális lépés, más lépés nem játszható}
translate H ReviewLabelDescBook {egy könyvmozdulat – követi a nyitókönyvet}
translate H ReviewMoveWait {Várás az áttekintés mélységére}
translate H ReviewMovetime {Időkorlát (ms)}
translate H ReviewCloudAdopted {%s from the cloud}
translate H ReviewCloudEval {Cloud pre-pass}
translate H ReviewEstimatedRating {teljesítményértékelés (ebből a játszmából)}
translate H ReviewOpeningMoves {Nyitási mozdulatok}
translate H ReviewFromPreset {%s (a motorprofilból)}
translate H ReviewProgress {Áttekintés: %s. pozíció / %s}
translate H ReviewWaitForDepth {Várakozás %s mélységre}
translate H ReviewFailed {Az áttekintés nem sikerült: %s}
translate H ReviewCoach {Edzőszöveg}
translate H ReviewCoachProgress {jelölés %s / %s · szöveg %s / %s}
translate H ReviewCoachStreamWaiting {Várom a választ...}
translate H ReviewWriting {A jelentés írása...}
translate H ReviewCoachSettings {Edző beállításai...}
translate H ReviewTab {Tekintse át}
translate H ReviewCoachTab {Edző}
translate H CoachRequestCeilingLabel {Teljes időkorlát (másodperc):}
translate H CoachRequestCeilingHint {Az egész kérést leállítják ennyi idő után, még akkor is, amikor még válaszol. Nincs korlát lehetővé teszi, hogy egy lassú modell bármennyi ideig befejezze.}
translate H CoachCeilingNoLimit {Nincs korlátozás}
translate H CoachIdleTimeoutLabel {Adja fel válasz nélkül (percig):}
translate H CoachIdleTimeoutHint {Ha ennyi percig nem érkezik adat, a kérés leáll, és újra próbálkozik (0 kikapcsolja). A fenti teljes határidő továbbra is leállíthatja a még beérkező választ.}
translate H CoachEffortLabel {Indoklási erőfeszítés:}
translate H CoachEffortOllamaHint {Ollama gondolkodásmódja ehhez a modellhez.}
translate H CoachEffortOllamaUnreadHint {A modell gondolkodási vezérlőelemei nem olvashatók; igaz vagy hamis Ollama gondolkodási beállításaként kerül elküldésre.}
translate H CoachEffortOpenAIHint {A végpont által ehhez a modellhez elfogadott értékek. Az általa nem fogadott érték meghiúsíthatja a kérést.}
translate H CoachEffortOpenAIUnknownHint {Ez a végpont nem hirdeti az érvelési szintjeit; ezek általános nevek, nem garantált lista.}
translate H CoachEffortPGSHint {Indoklási_erőfeszítésként elküldve. a modell alapértelmezett értéke nem küld semmit; senki sem kapcsolja ki a gondolkodást ott, ahol a modell támogatja, és a magasabb szintek több gondolkodást kérnek.}
translate H CoachEffortPGSThinkOff {Ehhez a modellhez dokumentálva: alapértelmezés szerint nem gondolkodik; válassza a magas vagy a maximum lehetőséget a gondolkodás bekapcsolásához.}
translate H CoachEffortPGSThinkOn {Ehhez a modellhez dokumentálva: alapértelmezés szerint gondolkodik; válaszd egyiket sem a gyors, közvetlen válaszért.}
translate H CoachThinkingLevelLabel {Gondolkodási szint:}
translate H CoachThinkingBudgetLabel {Átgondolt költségvetés:}
translate H CoachEffortGeminiLevelHint {Mennyit gondolkodhat a modell, mielőtt válaszol.}
translate H CoachEffortGeminiBudgetHint {Tokenek, amelyeket a modell gondolkodással tölthet, vagy 0 a gondolkodás kikapcsolásához, ahol a modell ezt lehetővé teszi.}
translate H CoachEffortDeepSeekHint {A DeepSeek okfejtése erre a kérésre.}
translate H CoachModelsLoading {Modellek betöltése...}
translate H CoachModelsNeedKey {Először írjon be egy API-kulcsot a modelllista betöltéséhez.}
translate H CoachModelsNeedEndpoint {Először adjon meg egy végpontot a modelllista betöltéséhez.}
translate H CoachModelsFailed {Nem sikerült betölteni a modelllistát innen}
translate H CoachPresetLabel {Előre beállított:}
translate H CoachPresetSaveAs {Mentés másként...}
translate H CoachPresetUpdate {Frissítés}
translate H CoachPresetDelete {Töröl}
translate H CoachPresetName {Előre beállított név:}
translate H CoachPresetSaveTitle {Előbeállítás mentése}
translate H ReviewCoachNoModel {Az edzőszöveg be van kapcsolva, de nincs modell beállítva. Nyissa meg a jelentés beállításait, és válassza a Coach lapot a szolgáltató és a modell kiválasztásához.}
translate H ReviewCoachKept {Jelentés megszakítva: %s / %s edzőmegjegyzés megmaradt.}
translate H ReviewCoachFailed {Edzőpróza: %s / %s válasz sikertelen; %s prózával tért vissza. Az első hiba a következő volt: %s}
translate H ReviewCoachDiscarded {A jelentés elkészült, de az edzőszöveg elveszett: a modell írása közben másik játszmát nyitott meg.}
translate H ReviewCoachSummaryLabel {Összegzés}
translate H ReviewCoachLevelLabel {Szint}
translate H ReviewCoachOpeningLabel {Nyílás}
translate H ReviewCoachOpeningPhase {Nyitási szakasz}
translate H ReviewCoachMiddlegamePhase {Középjáték fázis}
translate H ReviewCoachEndgamePhase {Végjáték fázis}
translate H ReviewCoachPhase {mozog %d-%d - pontosság W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate H ReviewReportMarker {Játék ismertető}
translate H ReviewReportSide {%s: %s%% pontosság, ACPL %d}
translate H ReviewReportKeyMoments {Legfontosabb pillanatok: %s}
translate H ReviewReportPhases {Fázisok: %s}
translate H ReviewReportPhase {%s lépés: %d-%d (%s %.1f / %s %.1f)}
translate H ReviewReportOpening {nyílás}
translate H ReviewReportMiddlegame {középjáték}
translate H ReviewReportEndgame {végjáték}
translate H TimeMs {Idõ (ms)}


# Book window
translate H Book {Megnyitástár}
translate H OtherBookMoves {Az ellenfél megnyitástára}
translate H OtherBookMovesTooltip {Azok a lépések, amelyekre az ellenfélnek van válasza}
translate H Alphabetical {Betűrendes}
translate H BookCount {Könyvek}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate H ObrBookMove {Mozog}
translate H ObrBookGames {Játékok}
translate H ObrBookFrequency {Frekvencia}
translate H ObrBookScore {Pontszám}
translate H ObrBookWDB {Szé/Mé/B%}
translate H ObrBookElo {Elo}
translate H ObrBookPerf {Perf}
translate H ObrBookNoStats {(nincs statisztika)}
translate H ObrBookDetail {%s  %d játékok (frekvencia %.1f%%): +%d =%d -%d (Fehér/Döntetlen/Fekete) pontszám %.1f%%  Elo %s  Perf %s  szín %s  zászlók 0x%02X}
translate H ObrColourRed {piros}
translate H ObrColourBlue {kék}
translate H ObrColourGreen {zöld}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate H CtgChooseSource {Válassza ki a CTG könyvet (.ctg): a .cto és .ctb fájloknak ugyanabban a mappában kell lenniük}
translate H CtgChooseDest {Válassza ki, hová szeretné menteni az OBR-könyvet (.obr)}
translate H CtgConverting {Konvertálás}
translate H CtgConvertDone {Könyv mentve:}

# Configure Engines dialog:
translate H EngineList {Motorok konfigurálása}
translate H EngineName {Név}
translate H EngineCmd {Parancssor}
translate H EngineArgs {Paraméterek}
translate H EngineLimits {Korlátok}
translate H EngineLimitsHint {Az üres mező azt jelenti, nincs korlát.}
translate H EngineLimitsInvalid {A mélység 1-500, az időkorlát 1-3600000 ms kell legyen; az üres mező azt jelenti, nincs korlát.}
translate H EngineDir {Könyvtár}
translate H EngineElo {Élõ}
translate H EngineTime {Dátum}
translate H EngineNew {Új}
translate H EngineEdit {Szerkesztés}
translate H EngineRequired {A vastagbetûs mezõk szükségesek, a többiek kihagyhatók.}
translate H EngineNameInUse {Már létezik %s nevű motor. Mentse ezt %s néven?}
translate H EngineProtocol {Kommunikációs protokoll}
translate H EngineNotation {A mozdulatok jelölése}
translate H EngineFlipEvaluation {Fordítsa meg az értékelési perspektívát}
translate H EngineShowLog {Kommunikációs napló megjelenítése}
translate H EboardGuideReplay {E-board: irányított visszajátszás}
translate H EboardGuideReplayTip {Miután megtetted a lépést, a tábla világít, folytasd a játék következő lépésével}
translate H EboardGuidePause {E-tábla: szünet a következő lépés előtt (másodpercek)}
translate H EboardGuidePauseTip {Ideje gondolkodni egy lépés után, mielőtt a tábla felgyújtja a következőt}
translate H EboardGuidePauseAnnotated {E-tábla: állj meg a megjegyzésekkel ellátott mozdulatoknál}
translate H EboardGuidePauseAnnotatedTip {Ha egy lépéshez megjegyzés vagy megjegyzés (!!, !, !?, ?!, ?, ??, ?!, ?, ??) tartozik, várja meg az Előre gombot, mielőtt elindítja a következő lépést}
translate H EngineNetworkd {Távoli kapcsolatok elfogadása}
translate H EngineSelect {Válassza ki az aktuális motort}
translate H EngineAddLocal {Adjon hozzá egy helyi motort}
translate H EngineAddRemote {Adjon hozzá egy távoli motort}
translate H EngineReload {Töltse be újra az aktuális motort}
translate H EngineClone {Készítsen másolatot az aktuális motorról}
translate H EngineDuplicate {Duplikálás}
translate H EngineDelete {Törölje az aktuális motort}
translate H EngineOpenWindow {Nyissa meg a motor ablakot}
translate H EngineShortcut {Parancsikon}
translate H EngineShortcutNone {Egyik sem}
translate H EngineShortcutWindow {Ablak %s (%s)}
translate H EngineShortcutKeys {Gyorsbillentyűk}
translate H EngineShortcutKeysHelp {Válassza ki a kulcsot, amely elindítja az egyes motorablakokat. Nyomja meg a Módosítás... gombot, majd a kívánt billentyűkombinációt. Egy másik parancs által már használt kulcs elutasításra kerül.}
translate H EngineShortcutChange {Változás...}
translate H EngineShortcutReset {Állítsa vissza az F2-re és az F3-ra}
translate H EngineShortcutPress {Nyomja meg az Engine Window %s új billentyűkombinációját.\nAz Escape törli.}
translate H EngineShortcutInUse {A %s kulcsot már használja egy másik parancs. Válassz másikat.}
translate H EngineShortcutUnsafe {Válasszon egy funkcióbillentyűt vagy egy Ctrl, Alt vagy Command billentyűkombinációt.}
translate H EngineShortcutReserved {Ezt a kulcsot az operációs rendszer vagy a szövegszerkesztés lefoglalja. Válassz másikat.}

# PGN window menus:
menuText H PgnFile "Fájl" 0
menuText H PgnFileCopy "A vágólapra másolja a játszmát" 2
menuText H PgnFilePrint "Nyomtatás fájlba..." 0
menuText H PgnFileClose "PGN-ablak bezárása" 12
menuText H PgnOpt "Megjelenítés" 0
menuText H PgnOptColor "Színes szöveg" 0
menuText H PgnOptShort "Rövid (3-soros) fejléc" 0
menuText H PgnOptSymbols "Szimbólumok használata" 1
menuText H PgnOptIndentC "Megjegyzések behúzása" 0
menuText H PgnOptIndentV "Változatok behúzása" 0
menuText H PgnOptColumn "Oszlopok stílusa (soronként egy lépés)" 0
menuText H PgnOptSpace "Szóköz a lépés sorszáma után" 3
menuText H PgnOptStripMarks "Színes mezõk és nyilak kifejtése" 2
menuText H PgnOptBoldMainLine "A fõváltozat lépései vastag betûvel" 21
menuText H PgnOptCenter "Aktuális mozgás középre" 7
menuText H PgnColor "Színek" 1
menuText H PgnColorHeader "Fejléc..." 0
menuText H PgnColorAnno "Értékelõ jelek..." 0
menuText H PgnColorComments "Megjegyzések..." 0
menuText H PgnColorVars "Változatok..." 0
menuText H PgnColorBackground "Háttér..." 0
menuText H PgnColorMain "Fõváltozat..." 1
menuText H PgnColorCurrent "Az aktuális lépés háttérszíne..." 3
menuText H PgnHelp "Segítség" 0
menuText H PgnHelpPgn "Segítség PGN-hez" 9
menuText H PgnHelpIndex "Tartalom" 0
translate H PgnWindowTitle {Játszmajegyzés - %u. játszma}

# Notation pane (PGN window) button tooltips:
translate H TBLookupTooltip {Táblázatbázis keresés a Lichess-en}
translate H LichessEvalTooltip {Lichess felhő értékelése a jelenlegi pozícióhoz}
translate H LichessUploadTooltip {Töltsd fel a játékot a Lichess.org oldalra}
translate H ChessComTooltip {Nyissa meg a játékot a Chess.com elemzőtáblán}
translate H ChessDBTooltip {Nyissa meg az aktuális pozíciót a ChessDB.cn oldalon}
translate H LichessOpenExTooltip {Lichess Intéző megnyitása az aktuális pozícióhoz}
translate H LichessMonitorTooltip {Élő frissítések szüneteltetése/folytatása}

# Crosstable window menus:
menuText H CrosstabFile "Fájl" 0
menuText H CrosstabFileText "Nyomtatás szövegfájlba..." 10
menuText H CrosstabFileHtml "Nyomtatás HTML-fájlba..." 10
menuText H CrosstabFileClose "Ablak bezárása" 8
menuText H CrosstabEdit "Szerkesztés" 1
menuText H CrosstabEditEvent "Esemény" 0
menuText H CrosstabEditSite "Helyszín" 0
menuText H CrosstabEditDate "Dátum" 0
menuText H CrosstabOpt "Megjelenítés" 0
menuText H CrosstabOptAll "Körmérkõzés" 0
menuText H CrosstabOptSwiss "Svájci" 0
menuText H CrosstabOptKnockout "Kieséses" 1
menuText H CrosstabOptAuto "Találd ki!" 0
menuText H CrosstabOptAges "Életkor évben" 0
menuText H CrosstabOptNats "Nemzetiség" 0
menuText H CrosstabOptRatings "Értékszámok" 1
menuText H CrosstabOptTitles "Címek" 0
menuText H CrosstabOptBreaks "Pontszám holtverseny eldöntéséhez" 0
menuText H CrosstabOptDeleted "Törölt játszmákkal együtt" 0
menuText H CrosstabOptColors "Színek (csak svájci rendszer esetén)" 2
menuText H CrosstabOptColumnNumbers "Számozott oszlopok (csak körmérkõzéshez)" 2
menuText H CrosstabOptGroup "Pontcsoportok" 1
menuText H CrosstabSort "Rendezés" 0
menuText H CrosstabSortName "Név" 0
menuText H CrosstabSortRating "Értékszám" 0
menuText H CrosstabSortScore "Pontszám" 0
menuText H CrosstabColor "Szín" 2
menuText H CrosstabColorPlain "Közönséges szöveg" 0
menuText H CrosstabColorHyper "Hypertext" 0
menuText H CrosstabHelp "Segítség" 0
menuText H CrosstabHelpCross "Segítség versenytáblázathoz" 0
menuText H CrosstabHelpIndex "Tartalom" 0
translate H SetFilter {Szûrõ beállítása}
translate H AddToFilter {Hozzáadja a szûrõhöz}
translate H Swiss {Svájci}
translate H Category {Kategória}

# Opening report window menus:
menuText H OprepFile "Fájl" 0
menuText H OprepFileText "Nyomtatás szövegfájlba..." 10
menuText H OprepFileHtml "Nyomtatás HTML-fájlba..." 10
menuText H OprepFileOptions "Beállítások..." 0
menuText H OprepFileClose "Ablak bezárása" 8
menuText H OprepFavorites "Kedvencek" 0
menuText H OprepFavoritesAdd "Összefoglaló hozzáadása..." 0
menuText H OprepFavoritesEdit "Kedvencek átszerkesztése..." 0
menuText H OprepFavoritesGenerate "Összefoglaló készítése..." 0
menuText H OprepHelp "Segítség" 0
menuText H OprepHelpReport "Segítség a megnyitási összefoglalóhoz" 0
menuText H OprepHelpIndex "Tárgymutató" 0

# Header search:
translate H HeaderSearch {Keresés fejléc alapján}
translate H EndSideToMove {Aki a játszma végén lépésre következik}
translate H GamesWithNoECO {Játszmák ECO nélkül?}
translate H GameLength {Játszmahossz}
translate H FindGamesWith {Megjelölt játszmák}
translate H StdStart {Különleges kezdés}
translate H Promotions {Gyalogátváltozások}
translate H Variations {Változatok}
translate H Annotations {Értékelõ jelek}
translate H DeleteFlag {Megjelölés törlése}
translate H WhiteOpFlag {Megnyitás világossal}
translate H BlackOpFlag {Megnyitás sötéttel}
translate H MiddlegameFlag {Középjáték}
translate H EndgameFlag {Végjáték}
translate H NoveltyFlag {Újítás}
translate H PawnFlag {Gyalogszerkezet}
translate H TacticsFlag {Taktika}
translate H QsideFlag {Vezérszárnyi játék}
translate H KsideFlag {Királyszárnyi játék}
translate H BrilliancyFlag {Csillogás}
translate H BlunderFlag {Elnézés}
translate H UserFlag {Felhasználó}
translate H PgnContains {Szöveg a PGN-ben}
translate H PgnTag {Címke}
translate H TagContains {tartalmaz}
translate H TagValuesTip {Sorolja fel ennek a címkének az összes értékét (például az összes kommentátort) és az egyes játékok számát}
translate H TagValuesNone {Egy játék sem rendelkezik a „%s címkével”.}
translate H TagValuesTotal {%1$s nevek, %2$s játékok}
translate H EcoCodesTotal {%1$s kódok, %2$s játékok}
translate H TagValuesWritten {Szöveggel}
translate H TagValuesReplaceTip {Válasszon ki egy vagy több nevet a listából, és cserélje le őket ezzel}
translate H TagValuesConfirm {Címke módosítása "%1$s" of %2$s játékok a "%3$s"?}
translate H Variant {Változat}
translate H Annotator {Annotátor}
translate H Cmnts {Csak megjegyzésekkel ellátott játékok}

# Game list window:
translate H GlistNumber {Szám}
translate H GlistWhite {Világos}
translate H GlistBlack {Sötét}
translate H GlistWElo {Világos Élõje}
translate H GlistBElo {Sötét Élõje}
translate H GlistEvent {Esemény}
translate H GlistSite {Helyszín}
translate H GlistRound {Forduló}
translate H GlistDate {Dátum}
translate H GlistYear {Év}
translate H GlistEDate {Az esemény dátuma}
translate H GlistResult {Eredmény}
translate H GlistLength {Hossz}
translate H GlistCountry {Ország}
translate H GlistECO {ECO}
translate H GlistOpening {Megnyitás}
translate H GlistEndMaterial {Végsõ anyagi helyzet}
translate H GlistDeleted {Törölt}
translate H GlistFlags {Megjelölések}
translate H GlistVars {Variations}
translate H GlistComments {Megjegyzések}
translate H GlistAnnos {Értékelõ jelek}
translate H GlistStart {Kezdet}
translate H GlistGameNumber {A játszma sorszáma}
translate H GlistAverageElo {Átlagos Elo}
translate H GlistRating {Értékelés}
translate H GlistFindText {Szöveg keresése}
translate H GlistMoveField {Lépés}
translate H GlistEditField {Konfigurálás}
translate H GlistAddField {Hozzáad}
translate H GlistDeleteField {Eltávolít}
translate H GlistWidth {Szélesség}
translate H GlistAlign {Igazít}
translate H GlistAlignL {Igazítás: balra}
translate H GlistAlignR {Igazítás: jobbra}
translate H GlistAlignC {Igazítás: középre}
translate H GlistColor {Szín}
translate H GlistSep {Elválasztó}
translate H GlistCurrentSep {-- Jelenlegi --}
translate H GlistNewSort {Új}
translate H GlistAddToSort {Hozzáadás}

# base sorting
translate H GsortSort {Fajta...}
translate H GsortDate {Dátum}
translate H GsortYear {Év}
translate H GsortEvent {Esemény}
translate H GsortSite {Telek}
translate H GsortRound {Kerek}
translate H GsortWhiteName {Fehér név}
translate H GsortBlackName {Fekete név}
translate H GsortECO {ECO}
translate H GsortResult {Eredmény}
translate H GsortMoveCount {Mozgásszám}
translate H GsortAverageElo {Átlagos Elo}
translate H GsortCountry {Ország}
translate H GsortDeleted {Törölve}
translate H GsortEventDate {Esemény dátuma}
translate H GsortWhiteElo {Fehér Elo}
translate H GsortBlackElo {Fekete Elo}
translate H GsortComments {Megjegyzések}
translate H GsortVariations {Variációk}
translate H GsortNAGs {NAG-ok}
translate H GsortAscending {Emelkedõ}
translate H GsortDescending {Csökkenõ}
translate H GsortAdd {Hozzáadás}
translate H GsortStore {Bolt}
translate H GsortLoad {Terhelés}

# menu shown with right mouse button down on game list.
translate H GlistRemoveSelectedFromFilter {Távolítsa el a kiválasztott játékokat a szűrőből}
translate H GlistExportSelected {Kiválasztott játékok exportálása...}
translate H GlistRemoveThisGameFromFilter  {Vedd ki ezt a játszmát a szûrõbõl}
translate H GlistRemoveGameAndAboveFromFilter  {Vedd ki a játszmát és az összes fölötte lévõt a szûrõbõl}
translate H GlistRemoveGameAndBelowFromFilter  {Vedd ki a játszmát és az összes alatta lévõt a szûrõbõl}
translate H GlistDeleteGame {Töröld/állítsd helyre ezt a játszmát} 
translate H GlistDeleteAllGames {Töröld a szûrõ összes játszmáját} 
translate H GlistUndeleteAllGames {Állítsd helyre a szûrõ összes játszmáját} 
translate H GlistMergeGameInBase {Merge Game másik bázis} 

# Maintenance window:
translate H DatabaseName {Az adatbázis neve:}
translate H TypeIcon {Típusikon:}
translate H NumOfGames {Játszmák:}
translate H NumDeletedGames {Törölt játszmák:}
translate H NumFilterGames {Szûrt játszmák:}
translate H YearRange {Évtartomány:}
translate H RatingRange {Értékszámtartomány:}
translate H Description {Leírás}
translate H Flag {Megjelölés}
translate H CustomFlags {Egyedi zászlók}
translate H DeleteCurrent {Törli az aktuális játszmát.}
translate H DeleteFilter {Törli a szûrt játszmákat.}
translate H DeleteAll {Minden játszmát töröl.}
translate H UndeleteCurrent {Helyreállítja az aktuális játszmát.}
translate H UndeleteFilter {Helyreállítja a szûrt játszmákat.}
translate H UndeleteAll {Minden játszmát helyreállít.}
translate H DeleteTwins {Törli az ikerjátszmákat.}
translate H MarkCurrent {Megjelöli az aktuális játszmát.}
translate H MarkFilter {Megjelöli a szûrt játszmákat.}
translate H MarkAll {Minden játszmát megjelöl.}
translate H UnmarkCurrent {Eltávolítja az aktuális játszma megjelölését.}
translate H UnmarkFilter {Eltávolítja a szûrt játszmák megjelölését.}
translate H UnmarkAll {Minden játszma megjelölését eltávolítja.}
translate H Spellchecking {Helyesírás-ellenõrzés}
translate H Players {Játékosok}
translate H Events {Események}
translate H Sites {Helyszínek}
translate H Rounds {Fordulók}
translate H DatabaseOps {Adatbázismûveletek}
translate H ReclassifyGames {ECO alapján osztályozza a játszmákat.}
translate H CompactDatabase {Adatbázis tömörítése}
translate H SortDatabase {Adatbázis rendezése}
translate H AddEloRatings {Élõ-értékszámok hozzáadása}
translate H AutoloadGame {Játszmasorszám automatikus betöltése}
translate H StripTags {PGN-címkék eltüntetése}
translate H StripTag {Címke eltüntetése}
translate H Cleaner {Takarító}
translate H CleanerHelp {
SCID Takarítója el fogja végezni az aktuális adatbázison az összes olyan gondozási feladatot, amelyet az alábbi listáról kijelölsz.

Az ECO-osztályozásra és az ikertörlésre vonatkozó jelenlegi beállítások akkor jutnak érvényre, ha ezeket a feladatokat is kijelölöd.
}
translate H CleanerConfirm {
Ha a Takarító már elindult, többé nem lehet megállítani!

Nagy adatbázison a kiválasztott feladatoktól és aktuális beállításaiktól függõen a mûvelet sokáig eltarthat.

Biztos, hogy neki akarsz látni a kijelölt gondozási feladatoknak?
}
# Twinchecker
translate H TwinCheckUndelete {váltás; "u" mindkettõt helyreállítja)}
translate H TwinCheckprevPair {Elõzõ pár}
translate H TwinChecknextPair {Következõ pár}
translate H TwinChecker {scidCommunity: Ikerjátszma-ellenõrzés}
translate H TwinCheckTournament {E verseny játszmái:}
translate H TwinCheckNoTwin {Nem ikrek  }
translate H TwinCheckNoTwinfound {Ennek a játszmának nincs ikertestvére.\nEbben az ablakban akkor lehet megjeleníteni az ikreket, ha elõbb az "Ikerjátszmák törlése..." funkciót használod. }
translate H TwinCheckTag {Címkék ellenõrzése...}
translate H TwinCheckFound1 {Scid $result ikerjátszmát talált,}
translate H TwinCheckFound2 { és megjelölte õket törlésre.}
translate H TwinCheckNoDelete {Ebben az adatbázisban nincsenek törlendõ játszmák.}
translate H TwinCriteria1 {Ikerjátszmák megtalálását célzó beállításaid azzal a veszéllyel járnak,\nhogy hasonló lépéseket tartalmazó (nem-iker) játszmákat is megjelölök törlésre..}
translate H TwinCriteria2 {Ha "azonos lépések"-nél "Nem"-et választottad, akkor célszerû "Igen"-t választani a színek, az esemény, a helyszín, a forduló, az év és a hónap beállításainál.\nAkarod folytatni, és mindenképpen törölni az ikreket?}
translate H TwinCriteria3 {Ajánlatos "azonos helyszín", "azonos forduló" és "azonos év" beállításai közül legalább kettõt "Igen"-nek választani.\nAkarod folytatni, és mindenképpen törölni az ikreket?}
translate H TwinCriteriaConfirm {scidCommunity: Erõsítsd meg az ikerbeállításokat}
translate H TwinChangeTag "Változtasd meg a következõ játszmacímkéket:\n\n"
translate H AllocRatingDescription "Ez a parancs a jelenlegi helyesírásellenõrzõ fájl felhasználásával Élõ-pontokkal látja el az adatbázis játszmáit. Ha egy játékosnak jelenleg nincs Élõje, de a játszma idején érvényes Élõje benne van a helyesírásellenõrzõ fájlban, azt az Élõt fogja kapni."
translate H RatingOverride "Felülírjam a meglévõ 0-tól különbözõ Élõket?"
translate H AddRatings "Adj Élõket ehhez:"
translate H AddedRatings {Scid $r Élõ-értékszámot adott $g játszmához.}

#Bookmark editor
translate H NewSubmenu "Új almenü"

# Comment editor:
translate H AnnotationSymbols  {Értékelõ szimbólumok:}
translate H NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate H Comment {Megjegyzés:}
translate H Format {Formátum}
translate H Bold {Bátor}
translate H Italic {Dőlt}
translate H Underline {Aláhúzás}
translate H TextColor {Szöveg színe...}
translate H CommentDefaultColor {A megjegyzés alapértelmezett színe...}
translate H CommentFont {Betűtípus...}
translate H RemoveFormatting {Távolítsa el a formázást}
translate H Family {Család}
translate H Size {Méret}
translate H FontSizeWarning {A betűméretnek pozitív egész számnak kell lennie.}
translate H Green {Zöld}
translate H Blue {Kék}
translate H Red {Piros}
translate H Brown {Barna}
translate H CustomColor {Egyedi szín...}
translate H InsertMark {Megjelölés beszúrása}
translate H InsertMarkHelp {
Megjelölés beszúrása/törlése: szín, típus, mezõ kiválasztása.
Nyíl beszúrása/törlése: Kattintás a jobb gombbal két mezõn.
}

# Nag buttons in comment editor:
translate H GoodMove {Jó lépés}
translate H PoorMove {Rossz lépés}
translate H ExcellentMove {Kitûnõ lépés}
translate H Blunder {Elnézés}
translate H InterestingMove {Érdekes lépés}
translate H DubiousMove {Kétes értékû lépés}
translate H WhiteDecisiveAdvantage {Világosnak döntõ elõnye van.}
translate H BlackDecisiveAdvantage {Sötétnek döntõ elõnye van.}
translate H WhiteClearAdvantage {Világos elõnye nyilvánvaló.}
translate H BlackClearAdvantage {Sötét elõnye nyilvánvaló.}
translate H WhiteSlightAdvantage {Világos valamivel jobban áll.}
translate H BlackSlightAdvantage {Sötét valamivel jobban áll.}
translate H WhiteCrushing {A fehérnek zúzós elõnye van}
translate H BlackCrushing {A feketének zúzós elõnye van}
translate H Equality {Egyenlõ állás}
translate H Unclear {Tisztázatlan állás}
translate H Diagram {Diagram}
translate H OnlyMove {Csak mozogj}
translate H ActiveEquality {Esélyegyenlőség, aktív pozíció}
translate H WhiteInitiative {White kezében van a kezdeményezés}
translate H BlackInitiative {Fekete kezében van a kezdeményezés}
translate H WhiteAttack {White támad}
translate H BlackAttack {Fekete támad}
translate H BetterIs {Jobb is}
translate H WorseMove {Rosszabb lépés}
translate H EquivalentMove {Egyenértékű lépés}

# Board search:
translate H BoardSearch {Állás keresése}
translate H FilterOperation {Elvégzendõ mûvelet az aktuális szûrõn:}
translate H SearchAllOpenDatabases {Minden nyitott adatbázis}
translate H SearchAllSkipped {A keresés egy hiba után leállt. %d nyitott adatbázis(ok) keresése nem történt meg.}

# Choosing the databases a search runs on:
translate H SelectDatabases {Adatbázisok}
translate H DBSelectTitle {Keresendő adatbázisok}
translate H SelectDBPreset {Előre beállított:}
translate H DBColumnName {Név}
translate H DBColumnStatus {Állapot}
translate H DBColumnGames {Játékok}
translate H DBColumnMemory {Memória}
translate H DBColumnFile {Fájl}
translate H DBColumnFolder {Mappa}
translate H DBStatusOpen {#%s megnyitása}
translate H DBStatusClosed {Nincs nyitva}
translate H DBSelectNone {Nincs kiválasztva adatbázis}
translate H DBSelectOne {%s (Adatbázis %s)}
translate H DBSelectOneClosed {%s (nincs nyitva)}
translate H DBSelectMany {%s adatbázisok – %s nincs nyitva}
translate H DBSelectPicked {%s kiválasztott - %s nincs nyitva}
translate H DBSelectSearchMany {Keresés %s adatbázisok szűrőiben.}
translate H DBSelectFailedOpen {%s adatbázis(ok) nem nyithatók meg, és nem keresték őket: %s}
translate H DBSelectSets {Nézetek}
translate H DBSelectSetsHint {Egy nézet egy keresés eredményét mutatja több adatbázisban. Keressen újra benne a finomításhoz.}
translate H DBSelectSet {Kilátás}
translate H DBSelectSetUse {Keresés ebben a nézetben}
translate H DBSelectSetClose {Nézet bezárása}
translate H MergedListTitle {Összevont játéklista}
translate H MergedViewTitle {Megtekintés %s}
translate H MergedPrev {Előző oldal}
translate H MergedNext {Következő oldal}
translate H MergedStatus {%s adatbázisok, %s játékok; mutatja %s}
translate H Number {Szám}
translate H MergedCopyPgn {Másolja a játékokat PGN-ként}
translate H MergedOneList {Alapértelmezés szerint egy lista}
translate H MergedDatabases {Adatbázisok (%s)}
translate H MergedPagerAuto {Automatikus (%s sor)}
translate H MergedPagerAll {Minden játék}
translate H MergedPagerCustom {Egyéni… %s}
translate H MergedPagerCustomAsk {Szokás…}
translate H MergedPagerRows {Játékok oldalanként:}
translate H MergedPagerPage {oldal %s -ból %s}
translate H MergedMembersTitle {Adatbázisok}
translate H MergedMembersAdd {Adatbázis az…}
translate H MergedMembersRemove {Távolítsa el}
translate H MergedNoSet {Ez a nézet nem keresés eredménye, ezért nincs szerkeszthető adatbázisa.}
translate H MergedChainGone {A nézetet létrehozó keresések már nem érhetők el, így az adatbázis nem hozható ugyanarra a találatra.}
translate H MergedReplay {A keresések alkalmazása a következőre: %s}
translate H MergedStaleDatabase {A listán szereplő adatbázis bezárásra került. A lista frissítéséhez keressen újra.}
translate H MergedFlagFailed {%s -ból %s a játékokat nem lehetett megváltoztatni: %s}
translate H SearchSetName {Megtekintés %s · %s}
translate H DBPresetReplace {Létezik egy ilyen nevű előre beállított beállítás – a Mentés helyettesíti.}
translate H DBPresetHint {Előre kitöltve a kiválasztott adatbázisokból; Szerkessze a nevet, hogy elmentse a második előre beállított értéket ugyanazon az adatbázison.}
translate H DBPresetDelete {Törli a "%s" előre beállított értéket?}
translate H SearchResultGone {A játszma, amelyből ez az eredmény származik, már nincs ebben az adatbázisban.}
translate H FilterAnd {ÉS (Szûrõ szûkítése)}
translate H FilterOr {VAGY (Szûrõ bõvítése)}
translate H FilterIgnore {SEMMI (Szûrõ törlése)}
translate H FilterInvert {Invert}
translate H SearchType {A keresés fajtája:}
translate H SearchBoardExact {Pontos állás (minden figura azonos mezõn)}
translate H SearchBoardPawns {Gyalogok (azonos anyag, minden gyalog azonos mezõn)}
translate H SearchBoardFiles {Vonalak (azonos anyag, minden gyalog azonos vonalon)}
translate H SearchBoardAny {Bármi (azonos anyag, gyalogok és figurák bárhol)}
translate H SearchInRefDatabase {Keresés az alapban}
translate H LookInVars {Változatokban is keres.}

# Moves search:
translate H MovesSearchHint {A SAN sorrendben mozog, pl. e4 e5 Nf3. "?" bármely mozdulattal megegyezik.}
translate H LastMoveIsMate {Az utolsó lépés haver}

# Material search:
translate H MaterialSearch {Keresés anyagra}
translate H Material {Anyag}
translate H Patterns {Alakzatok}
translate H Zero {Nullázás}
translate H Any {Bármi}
translate H CurrentBoard {Aktuális állás}
translate H CommonEndings {Gyakori végjátékok}
translate H CommonPatterns {Gyakori alakzatok}
translate H MaterialDiff {Anyagkülönbség}
translate H squares {mezõk}
translate H SameColor {Azonos szín}
translate H OppColor {Ellenkezõ szín}
translate H Either {Bármelyik}
translate H MoveNumberRange {Lépéstartomány}
translate H MatchForAtLeast {Egyezzen legalább}
translate H HalfMoves {fél lépésig.}

# Common endings in material search:
translate H EndingPawns {Gyalogvégjátékok}
translate H EndingRookVsPawns {Bástya gyalog(ok) ellen}
translate H EndingRookPawnVsRook {Bástya és 1 gyalog bástya ellen}
translate H EndingRookPawnsVsRook {Bástya és gyalogok bástya ellen}
translate H EndingRooks {Bástyavégjátékok}
translate H EndingRooksPassedA {Bástyavégjátékok szabad a-gyaloggal}
translate H EndingRooksDouble {Kettõs bástyavégjátékok}
translate H EndingBishops {Futóvégjátékok}
translate H EndingBishopVsKnight {Futó huszár ellen}
translate H EndingKnights {Huszárvégjátékok}
translate H EndingQueens {Vezérvégjátékok}
translate H EndingQueenPawnVsQueen {Vezér és 1 gyalog vezér ellen}
translate H BishopPairVsKnightPair {Futópár huszárpár ellen a középjátékban}

# Common patterns in material search:
translate H PatternWhiteIQP {Izolált világos vezérgyalog}
translate H PatternWhiteIQPBreakE6 {d4-d5 áttörés e6 ellen}
translate H PatternWhiteIQPBreakC6 {d4-d5 áttörés c6 ellen}
translate H PatternBlackIQP {Izolált sötét vezérgyalog}
translate H PatternWhiteBlackIQP {Izolált világos d-gyalog izolált sötét d-gyalog ellen}
translate H PatternCoupleC3D4 {Izolált világos c3-d4 gyalogpár}
translate H PatternHangingC5D5 {Lógó sötét gyalogok c5-ön és d5-ön}
translate H PatternMaroczy {Maróczy-centrum (gyalogok c4-en és e4-en)}
translate H PatternRookSacC3 {Bástyaáldozat c3-on}
translate H PatternKc1Kg8 {O-O-O O-O ellen (Kc1 és Kg8)}
translate H PatternKg1Kc8 {O-O O-O-O ellen (Kg1 és Kc8)}
translate H PatternLightFian {Világos mezejû fianchetto (g2 futó b7 futó ellen)}
translate H PatternDarkFian {Sötét mezejû fianchetto (b2 futó g7 futó ellen)}
translate H PatternFourFian {Négyes fianchetto (futók b2-n, g2-n, b7-en és g7-en)}

# Game saving:
translate H SaveExtraTagsHint {Extra címkék: (példa formátum: Annotátor "Anand, V")}
translate H Today {Ma}
translate H ClassifyGame {Játszma osztályozása}

# Setup position:
translate H EmptyBoard {Tábla letakarítása}
translate H InitialBoard {Alapállás}
translate H Chess960Position: {Chess960 pozíció (0-959):}
translate H SideToMove {Ki lép?}
translate H MoveNumber {Lépés száma}
translate H Castling {Sáncolás}
translate H EnPassantFile {"en passant"-vonal}
translate H ClearFen {FEN törlése}
translate H PasteFen {FEN beillesztése}

translate H SaveAndContinue {Mentés és folytatás}
translate H DiscardChangesAndContinue {Változtatások elvetése\nés folytatás}
translate H GoBack {Vissza}

# Replace move dialog:
translate H ReplaceMove {Lépés cseréje}
translate H AddNewVar {Új változat beszúrása}
translate H NewMainLine {Új fõváltozat}
translate H ReplaceMoveMessage {Itt már van lépés.

Kicserélheted, miáltal az összes õt követõ lépés elvész, vagy lépésedet beszúrhatod új változatként.

(Ha a jövõben nem akarod látni ezt az üzenetet, kapcsold ki a Beállítások:Lépések menüben a "Lépés cseréje elõtt rákérdez." beállítást.)}

# Make database read-only dialog:
translate H ReadOnlyDialog {Ha ezt az adatbázist kizárólag olvashatóvá teszed, nem lehet változtatásokat végezni rajta. Nem lehet játszmákat elmenteni vagy kicserélni, sem a törléskijelöléseket megváltoztatni. Minden rendezés vagy ECO-osztályozás csak átmeneti lesz.

Könnyen újra írhatóvá teheted az adatbázist, ha bezárod, majd újból megnyitod.

Tényleg kizárólag olvashatóvá akarod tenni ezt az adatbázist?}

# Clear game dialog:
translate H ClearGameDialog {Ez a játszma megváltozott.

Tényleg folytatni akarod, és elvetni a létrehozott változtatásokat?
}

# Exit dialog:
translate H ExitDialog {Tényleg ki akarsz lépni SCID-bõl?}
translate H ExitUnsaved {A következõ adatbázisokban elmentetlen játszmaváltoztatások vannak. Ha most kilépsz, ezek a változtatások elvesznek.}

# Import window:
translate H PasteCurrentGame {Beilleszti az aktuális játszmát.}
translate H ImportHelp1 {Bevisz vagy beilleszt egy PGN-formátumú játszmát a fenti keretbe.}
translate H ImportHelp2 {Itt jelennek meg az importálás közben fellépõ hibák.}
translate H OverwriteExistingMoves {Felülírjam a meglévõ lépéseket?}

# ECO Browser:
translate H ECOAllSections {összes ECO-osztály}
translate H ECOSection {ECO-osztály}
translate H ECOSummary {Összefoglalás:}
translate H ECOFrequency {Alkódok gyakorisága:}

# Opening Report:
translate H OprepReportFor {Jelentés a számára}
translate H OprepTitle {Megnyitási összefoglaló}
translate H OprepReport {Összefoglaló}
translate H OprepGenerated {Készítette:}
translate H OprepStatsHist {Statisztika és történet}
translate H OprepStats {Statisztika}
translate H OprepStatAll {Az összefoglaló összes játszmája}
translate H OprepStatBoth {Mindkettõ}
translate H OprepStatSince {Idõszak kezdete:}
translate H OprepOldest {A legrégibb játszmák}
translate H OprepNewest {A legújabb játszmák}
translate H OprepPopular {Jelenlegi népszerûség}
translate H OprepFreqAll {Gyakoriság a teljes idõszakban:   }
translate H OprepFreq1   {Az utóbbi 1 évben: }
translate H OprepFreq5   {Az utóbbi 5 évben: }
translate H OprepFreq10  {Az utóbbi 10 évben: }
translate H OprepEvery {minden %u játszmában egyszer}
translate H OprepUp {%u%s növekedés az évek során}
translate H OprepDown {%u%s csökkenés az évek során}
translate H OprepSame {nincs változás az évek során}
translate H OprepMostFrequent {Leggyakoribb játékosok}
translate H OprepMostFrequentOpponents {Leggyakoribb ellenfelek}
translate H OprepRatingsPerf {Értékszám és teljesítmény}
translate H OprepAvgPerf {Átlagos értékszám és teljesítmény}
translate H OprepWRating {Világos értékszáma}
translate H OprepBRating {Sötét értékszáma}
translate H OprepWPerf {Világos teljesítménye}
translate H OprepBPerf {Sötét teljesítménye}
translate H OprepHighRating {A legnagyobb átlagértékszámú játszmák}
translate H OprepTrends {Tendenciák}
translate H OprepResults {Eredmény hosszúság és gyakoriság szerint}
translate H OprepLength {Játszmahossz}
translate H OprepFrequency {Gyakoriság}
translate H OprepWWins {Világos nyer: }
translate H OprepBWins {Sötét nyer:   }
translate H OprepDraws {Döntetlen:    }
translate H OprepWholeDB {teljes adatbázis}
translate H OprepShortest {A legrövidebb gyõzelmek}
translate H OprepMovesThemes {Lépések és témák}
translate H OprepMoveOrders {A vizsgált álláshoz vezetõ lépéssorrendek}
translate H OprepMoveOrdersOne \
  {Csak egy lépéssorrend vezetett ehhez az álláshoz:}
translate H OprepMoveOrdersAll \
  {%u lépéssorrend vezetett ehhez az álláshoz:}
translate H OprepMoveOrdersMany \
  {%u lépéssorrend vezetett ehhez az álláshoz. Az elsõ %u:}
translate H OprepMovesFrom {A vizsgált állásban tett lépések}
translate H OprepMostFrequentEcoCodes {Leggyakoribb ECO-kódok}
translate H OprepThemes {Pozíciós témák}
translate H OprepThemeDescription {Témák gyakorisága az egyes játszmák elsõ %u lépésében}
translate H OprepThemeSameCastling {Sáncolás azonos oldalra}
translate H OprepThemeOppCastling {Sáncolás ellenkezõ oldalra}
translate H OprepThemeNoCastling {Egyik király sem sáncolt.}
translate H OprepThemeKPawnStorm {Királyszárnyi gyalogroham}
translate H OprepThemeQueenswap {Vezércsere}
translate H OprepThemeWIQP {Elszigetelt világos vezérgyalog}
translate H OprepThemeBIQP {Elszigetelt sötét vezérgyalog}
translate H OprepThemeWP567 {Világos gyalog az 5./6./7. soron}
translate H OprepThemeBP234 {Sötét gyalog a 4./3./2. soron}
translate H OprepThemeOpenCDE {Nyílt c/d/e-vonal}
translate H OprepTheme1BishopPair {Csak az egyik félnek van futópárja.}
translate H OprepEndgames {Végjátékok}
translate H OprepReportGames {Az összefoglaló játszmái}
translate H OprepAllGames    {Összes játszma}
translate H OprepEndClass {Anyagi viszonyok az egyes játszmák végén}
translate H OprepTheoryTable {Elmélettáblázat}
translate H OprepTableComment {a legnagyobb értékszámú %u játszma alapján}
translate H OprepExtraMoves {A külön megjegyzéssel ellátott lépések száma az elmélettáblázatban}
translate H OprepMaxGames {Az elmélettáblázat létrehozásához felhasználható játszmák maximális száma}
translate H OprepMergeMoves {Az egyesített játékok áthelyezési korlátja}
translate H OprepMergeUnique {Csak egyedi játékokat egyesítsen}
translate H OprepViewHTML {HTML megtekintése}

# Player Report:
translate H PReportTitle {Összefoglaló játékosról}
translate H PReportColorWhite {világossal}
translate H PReportColorBlack {sötéttel}
translate H PReportMoves {%s után}
translate H PReportOpenings {Megnyitások}
translate H PReportClipbase {Kiüríti a vágólapot, és odamásolja a feltételnek megfelelõ játszmákat}

# Piece Tracker window:
translate H TrackerSelectSingle {A bal egérgomb kiválasztja ezt a figurát.}
translate H TrackerSelectPair {A bal egérgomb kiválasztja ezt a figurát; a jobb egérgomb a párját is kiválasztja.}
translate H TrackerSelectPawn {A bal egérgomb kiválasztja ezt a gyalogot; a jobb egérgomb az összes gyalogot kiválasztja.}
translate H TrackerStat {Statisztika}
translate H TrackerGames {Játszmák %-a, amelyekben erre a mezõre lépett}
translate H TrackerTime {Idõ %-a, amelyet az egyes mezõkön töltött}
translate H TrackerMoves {Lépések}
translate H TrackerMovesStart {Add meg a lépés számát, amelynél a nyomkövetésnek el kell kezdõdnie.}
translate H TrackerMovesStop {Add meg a lépés számát, amelynél a nyomkövetésnek be kell fejezõdnie.}

# Game selection dialogs:
translate H SelectAllGames {Az adatbázis összes játszmája}
translate H SelectFilterGames {Csak a szûrt játszmák}
translate H SelectTournamentGames {Csak az aktuális verseny játszmái}
translate H SelectOlderGames {Csak régebbi játszmák}

# Delete Twins window:
translate H TwinsNote {Két játszma akkor iker, ha ugyanazok játsszák õket, és megfelelnek az alant meghatározható kritériumoknak. Az ikerpárból a rövidebb játszma törlõdik. Javaslat: ikrek törlése elõtt érdemes helyesírás-ellenõrzést végezni az adatbázison, mert az javítja az ikerfelderítést.}
translate H TwinsCriteria {Kritériumok: Az ikerjátszmák közös tulajdonságai...}
translate H TwinsWhich {A megvizsgálandó játszmák}
translate H TwinsColors {Azonos szín?}
translate H TwinsEvent {Ugyanaz az esemény?}
translate H TwinsSite {Azonos helyszín?}
translate H TwinsRound {Ugyanaz a forduló?}
translate H TwinsYear {Azonos év?}
translate H TwinsMonth {Azonos hónap?}
translate H TwinsDay {Ugyanaz a nap?}
translate H TwinsResult {Azonos eredmény?}
translate H TwinsECO {Azonos ECO-kód?}
translate H TwinsMoves {Azonos lépések?}
translate H TwinsPlayers {A játékosok nevének összehasonlításakor:}
translate H TwinsPlayersExact {Teljes egyezés kell.}
translate H TwinsPlayersPrefix {Elég az elsõ 4 betûnek egyeznie.}
translate H TwinsWhen {Ikerjátszmák törlésekor}
translate H TwinsSkipShort {Hagyjuk figyelmen kívül az 5 lépésnél rövidebb játszmákat?}
translate H TwinsUndelete {Elõször állítsuk helyre az összes játszmát?}
translate H TwinsSetFilter {A szûrõt állítsuk az összes törölt ikerjátszmára?}
translate H TwinsComments {A megjegyzésekkel ellátott játszmákat mindig tartsuk meg?}
translate H TwinsVars {A változatokat tartalmazó játszmákat mindig tartsuk meg?}
translate H TwinsDeleteWhich {Melyik játszmát töröljem?}
translate H TwinsDeleteShorter {A rövidebbet}
translate H TwinsDeleteOlder {A kisebb sorszámút}
translate H TwinsDeleteNewer {A nagyobb sorszámút}
translate H TwinsDelete {Játszmák törlése}

# Name editor window:
translate H NameEditType {Szerkesztendõ névtípus}
translate H NameEditSelect {Szerkesztendõ játszmák}
translate H NameEditReplace {Cserél}
translate H NameEditWith {Erre}
translate H NameEditMatches {Egyezések: Ctrl+1...Ctrl+9 választ.}
translate H NameEditWildcard {A nevek helyettesítő karaktere: * = tetszőleges karakter (1* = 1-gyel kezdődik, *Whelan = Whelanre végződik)}

# Check games window:
translate H CheckGames {Ellenõrizze a játékokat}
translate H CheckGamesWhich {Ellenõrizze a játékokat}
translate H CheckAll {Minden játék}
translate H CheckSelectFilterGames {Csak játékok a szûrõben}

# Classify window:
translate H Classify {Osztályoz}
translate H ClassifyWhich {Mely játszmák essenek át ECO-osztályozáson?}
translate H ClassifyAll {Az összes (írja felül a régi ECO-kódokat)}
translate H ClassifyYear {Az utóbbi évben játszott játszmák}
translate H ClassifyMonth {Az utóbbi hónapban játszott játszmák}
translate H ClassifyNew {Csak az eddig még nem osztályozott játszmák}
translate H ClassifyCodes {Használandó ECO-kódok}
translate H ClassifyBasic {Csak az alapkódok ("B12", ...)}
translate H ClassifyExtended {Kiterjesztett SCID-kódok ("B12j", ...)}
translate H ClassifyResult {ECO besorolás kész: $eredmény játék(ok) frissítve.}

# Compaction:
translate H NameFile {Névfájl}
translate H GameFile {Játszmafájl}
translate H Names {Nevek}
translate H Unused {Használaton kívül}
translate H SizeKb {Méret (kB)}
translate H CurrentState {Jelenlegi állapot}
translate H AfterCompaction {Tömörítés után}
translate H CompactNames {Névfájl tömörítése}
translate H CompactGames {Játszmafájl tömörítése}
translate H NoUnusedNames "Nincsenek nem használt nevek, úgyhogy a névfájl már teljesen tömör."
translate H NoUnusedGames "A névfájl már teljesen tömör."
translate H GameFileCompacted {Az adatbázis játszmafájlja tömörítve van.}

# Sorting:
translate H SortCriteria {Kritériumok}
translate H AddCriteria {Kritériumok hozzáadása}
translate H CommonSorts {Szokásos rendezések}
translate H Sort {Rendezés}

# Exporting:
translate H AddToExistingFile {Játszmák hozzáadása létezõ fájlhoz?}
translate H ExportComments {Megjegyzések exportálása?}
translate H ExportVariations {Változatok exportálása?}
translate H IndentComments {Megjegyzések igazítása?}
translate H IndentVariations {Változatok igazítása?}
translate H ExportColumnStyle {Oszlop stílusa (soronként egy lépés)?}
translate H ExportSymbolStyle {Szimbólumok stílusa:}
translate H ExportStripMarks {Kivegye a megjegyzésekbõl a mezõ- és nyílmegjelöléseket?}
translate H OptionsExportEol {Sorvégek:}
translate H OptionsExportEolNative {Bennszülött}
translate H OptionsPGNExport {PGN export}
translate H OptionsTagOrderIntro {A fennmaradó PGN címkék sorrendje játék írásakor. A PGN szabvány szerint mindig a Seven Tag névsort írják először.}
translate H OptionsTagOrderStr {Hét címke névsor (rögzített): Esemény, webhely, dátum, forduló, fehér, fekete, eredmény}
translate H OptionsTagOrderWhite {Fehér minősítés}
translate H OptionsTagOrderBlack {Fekete minősítés}
translate H OptionsTagOrderOthers {Egyéb címkék}
translate H OptionsTagOrderSort {Más címkék rendezése ábécé szerint (egyébként eredeti sorrendben)}
translate H Up {Fel}
translate H Down {Le}

# Goto game/move dialogs:
translate H LoadGameNumber {A betöltendõ játszma sorszáma:}
translate H GotoMoveNumber {Ugrás a következõ lépéshez:}

# Copy games dialog:
translate H CopyAllGames {Minden játék másolása ide}
translate H CopyGames {Játszmák másolása}
translate H CopyConfirm {
 Tényleg át akarod másolni
 a [::utils::thousands $nGamesToCopy] szûrt játszmát
 a "$fromName" adatbázisból
 a "$targetName" adatbázisba?
}
translate H CopyErr {Nem tudom átmásolni a játszmákat.}
translate H CopyErrSource {forrás}
translate H CopyErrTarget {cél}
translate H CopyErrNoGames {szûrõjében nincsenek játszmák.}
translate H CopyErrReadOnly {kizárólag olvasható.}
translate H CopyErrNotOpen {nincs megnyitva.}

# Colors:
translate H LightSquares {Világos mezõk}
translate H DarkSquares {Sötét mezõk}
translate H PickColorFromScreen {Válasszon színt a képernyőről}
translate H SaveCurrentColors {Az aktuális színek mentése}
translate H SaveCurrentColorsHint {Adja hozzá az aktuális táblaszíneket az előre beállított listához}
translate H RemoveSavedColor {Távolítsa el ezt a mentett színbeállítást}
translate H ColorPresetExists {Ezek a színek már mentve vannak %d előre beállított értékként}
translate H SelectedSquares {Kiválasztott mezõk}
translate H SuggestedSquares {Javasolt lépések mezõi}
translate H WhitePieces {Világos figurák}
translate H BlackPieces {Sötét figurák}
translate H WhiteBorder {Világos körvonal}
translate H BlackBorder {Sötét körvonal}

# Novelty window:
translate H FindNovelty {Újítás keresése}
translate H Novelty {Újítás}
translate H NoveltyInterrupt {Újításkeresés leállítva}
translate H NoveltyNone {Ebben a játszmában nem találtam újítást.}
translate H NoveltyHelp {
SCID megkeresi az aktuális játszma elsõ olyan lépését, amely nem szerepel sem a kiválasztott adatbázisban, sem az ECO megnyitástárban.
}

# Sounds configuration:
translate H SoundsFolder {Hangfájlok könyvtára}
translate H SoundsFolderHelp {A könyvtárban a King.wav, a.wav, 1.wav, s.í.t. fájloknak kell szerepelniük.}
translate H SoundsTheme {Hang téma}
translate H SoundsThemeDefault {Alapértelmezett (Scid)}
translate H SoundsThemeHelp {A mozgás/esemény hangjai a kiválasztott témából származnak. Egyéni téma hozzáadásához másolja be a saját hangjainak mappáját a témák könyvtárába.}
translate H SoundsAnnounceOptions {Lépésbemondások beállításai}
translate H SoundsAnnounceNew {Új lépés bemondása amint megtesszük}
translate H SoundsMoveSoundOnly {Csak mozgatási hang (bejelentések letiltása)}
translate H SoundsAnnounceForward {Lépés bemondása amikor egy lépést elõre lépünk}
translate H SoundsAnnounceBack {Lépés bemondása amikor visszaveszünk vagy egy lépést hátra lépünk}
translate H SoundsAnnotationCues {Hangjelzések a megjegyzésekhez (!!, !, !?, ?!, ?, ??) és megjegyzésekhez a továbblépéskor}
translate H SoundsSoundDisabled {A Scid nem találta a Snack audiocsomagot indításkor;\nA hang le van tiltva.}

# Upgrading databases:
translate H Upgrading {Felújítás}
translate H ConfirmOpenNew {
Ez régi formátumú (SCID 3) adatbázis, amelyet SCID 4 nem tud megnyitni, de már létrehozott egy új formátumú (SCID 4) verziót.

Szeretnéd megnyitni az adatbázis új formátumú verzióját?
}
translate H ConfirmUpgrade {
Ez régi formátumú (SCID 3) adatbázis. Új formátumú verziót kell létrehozni belõle, hogy SCID 4 használni tudja.

A felújítás új verziót hoz létre az adatbázisból. Az eredeti fájlok sértetlenül megmaradnak.

Az eljárás eltarthat egy darabig, de csak egyszer kell elvégezni. Megszakíthatod, ha túl sokáig tart.

Szeretnéd most felújítani ezt az adatbázist?
}

# Recent files options:
translate H RecentFilesMenu {Az aktuális fájlok száma a Fájl menüben}
translate H RecentFilesExtra {Az aktuális fájlok száma a kiegészítõ almenüben}

# My Player Names options:
translate H MyPlayerNamesDescription {Add meg az általad kedvelt játékosok nevét, soronként egyet. Helyettesítõ karaktereket (pl. "?" tetszõleges karakter helyett, "*" tetszõleges karaktersorozat helyett) is használhatsz.
Amikor betöltöd egy a listán szereplõ játékos játszmáját, a fõablak sakktáblája szükség esetén elfordul, hogy a játszmát annak a játékosnak a szemszögébõl mutassa.
}

# Computer Tournament:
translate H configComp {Verseny konfigurálása}
translate H Tournament {Verseny}
translate H Available {Elérhető}
translate H Selected {Kiválasztott}
translate H RoundRobin {Round Robin}
translate H Gauntlet {Páncélkesztyű}
translate H CompGameNext {Következő meccs:}
translate H TimeperGame {Játékonkénti idő}
translate H TimeperMove {Idő lépésenként}
translate H compStoreTime {Tárolási idő:}
translate H Clock {Óra}
translate H compConcurrent {Párhuzamos játékok:}
translate H compShowBoards {Táblák megjelenítése}
translate H compCarousel {Körhinta rendszer}
translate H compSaveEval {Értékelés mentése}
translate H compCanceledGames {Törölt vagy lejárt játékok:}
translate H Replay {Visszajátszás}
translate H compStart {Indul}
translate H compSave {Mentés minden játék után}
translate H compStop {Az aktus vége után állj le. játék}
translate H compRunning {A torna folyamatban}
translate H Restart {Indítsa újra}
translate H compFinished {A bajnokság befejeződött}
translate H compStopped {A bajnokság leállt}
translate H compForceDraw {Döntetlen kényszerítése}
translate H compForceResign {Lemondás kényszerítése}
translate H compAfterMove {Költözés után:}
translate H compNumMoves {Mozdulatok száma:}
translate H compScoreLess {Pontszám <:}
translate H compScoreGreater {Pontszám >:}
translate H compRepeatReverse {Ismételje meg fordítva}

#Coach
translate H showblunderexists {Jelezd a durva hibát}
translate H showblundervalue {Mutasd a durva hiba mértékét}
translate H showscore {Mutasd az értékelést}
translate H coachgame {Edzõ bekapcsolása}
translate H white {világos}
translate H black {sötét}
translate H both {mindkettõ}
translate H configurePlayEngine {Play versus Engine}
translate H UseChessClock {Használj sakkórát}
translate H Play {Játék}
translate H Noblunder {Nincs durva hiba}
translate H blunder {durva hiba}
translate H Noinfo {-- Nincs adat --}
translate H moveblunderthreshold {egy lépés durva hiba, ha a veszteség nagyobb mint}
translate H limitanalysis {A motor ennyi ideig elemezhet}
translate H seconds {másodperc}
translate H Abort {Elég}
translate H Resume {Folytasd}
translate H OutOfOpening {Vége a megnyitástárnak}
translate H NotFollowedLine {Eltértél a változattól}
translate H DoYouWantContinue {Akarod folytatni?}
translate H CoachIsWatching {Az edzõ figyel}
translate H Ponder {Folyamatos gondolkodás}
translate H LimitELO {Élõ korlátozása}
translate H DubiousMovePlayedTakeBack {Kétes lépés, visszaveszed?}
translate H WeakMovePlayedTakeBack {Gyenge lépés, visszaveszed?}
translate H BadMovePlayedTakeBack {Rossz lépés, visszaveszed?}
translate H Iresign {Feladom.}
translate H ResultSaved {Eredmény mentve}
translate H yourmoveisnotgood {Ez nem jó lépés.}
translate H EndOfVar {A változatnak vége.}
translate H Openingtrainer {Megnyitásgyakorlás}
translate H DisplayCM {Mutasd a szóba jövõ lépéseket}
translate H DisplayCMValue {Mutasd a szóba jövõ lépések értékelését}
translate H DisplayOpeningStats {Mutasd a statisztikát}
translate H ShowReport {Mutasd a jelentést}
translate H NumberOfGoodMovesPlayed {a jó lépések száma}
translate H NumberOfDubiousMovesPlayed {a kétes lépések száma}
translate H NumberOfMovesPlayedNotInRepertoire {a repertoárban nem szereplõ lépések száma}
translate H NumberOfTimesPositionEncountered {az állás elõfordulásainak a száma}
translate H PlayerBestMove  {Csak a legjobb lépéseket engedélyezi}
translate H OpponentBestMove {Az ellenfél a legjobbakat lépi}
translate H OnlyFlaggedLines {Csak megjelölt változatokat játszhatsz meg}
translate H resetStats {Statisztika törlése}
translate H Repertoiretrainingconfiguration {Repertoárgyakorlás beállításai}
translate H Loadingrepertoire {Repertoár betöltése}
translate H Movesloaded {Betöltött lépések}
translate H Repertoirenotfound {A repertoár nincs meg.}
translate H Openfirstrepertoirewithtype {Elõbb nyiss meg egy repertoár-adatbázist a jobb oldali ikon segítségével.}
translate H Movenotinrepertoire {A lépés nincs a repertoárban.}
translate H PositionsInRepertoire {A repertoárban szereplõ állások}
translate H PositionsNotPlayed {A nem játszott állások}
translate H PositionsPlayed {A megjátszott állások}
translate H Success {Siker}
translate H DubiousMoves {Kétes lépések}
translate H OutOfRepertoire {A repertoár kimerült.}
translate H ConfigureTactics {Taktika beállításai}
translate H ResetScores {Eredmények törlése}
translate H LoadingBase {Adatbázis betöltése}
translate H Tactics {Taktika}
translate H ShowSolution {Mutasd meg a megfejtést.}
translate H NextExercise {Következõ gyakorlat}
translate H PrevExercise {elõzõ gyakorlat}
translate H StopTraining {Hagyja abba az edzést}
translate H Next {Következõ}
translate H ResettingScore {Eredmények törlése}
translate H LoadingGame {Játszma betöltése}
translate H MateFound {Megvan a matt.}
translate H BestSolutionNotFound {Nincs meg a legjobb megoldás!}
translate H MateNotFound {Nincs meg a matt.}
translate H ShorterMateExists {Van rövidebb matt.}
translate H ScorePlayed {A megtett lépés értékelése}
translate H Expected {várt}
translate H ChooseTrainingBase {Válaszd ki az edzésadatbázist.}
translate H Thinking {Gondolkodom...}
translate H AnalyzeDone {Az elemzés kész.}
translate H WinWonGame {Nyert játszma megnyerése}
translate H TacticsEngineStartFail {A taktikai motor nem indult el: %s}
translate H TacticsEngineGone {A taktikai motor leállt: %s}
translate H TacticsNoAssessment {A motor nem adott értékelést ehhez az álláshoz}
translate H Lines {Változatok}
translate H ConfigureUCIengine {UCI-motor beállítása}
translate H SpecificOpening {Meghatározott megnyitás}
translate H StartNewGame {Új játszma}
translate H Opening {Megnyitás}
translate H StartFromCurrentPosition {Ez legyen a kezdõállás}
translate H ShowDigitalClock {Show digital clock}
translate H ClockFromGame {Start from the time recorded in the game}
translate H ClocksContinued {Clocks continued from the game}
translate H ClocksRestarted {Clocks restarted}
translate H FixedDepth {Adott mélység}
translate H Nodes {Csomópont} 
translate H Depth {Mélység}
translate H Time {Idõ} 
translate H SecondsPerMove {Másodperc lépésenként}
translate H Engine {Motor}
translate H TimeMode {Idõbeosztás}
translate H TimeBonus {Idõalap + növekmény}
translate H TimeMin {perc}
translate H TimeSec {másodperc}
translate H AllExercisesDone {Minden gyakorlat kész.}
translate H FindOpeningErrors {Megnyitási hibák keresése}
translate H MarkTacticalExercises {Taktikai gyakorlatok megjelölése}
translate H UseBook {Megnyitástár-használat}
translate H MultiPV {Több változat}
translate H Hash {Hesmemória}
translate H OwnBook {A motor megnyitástárának használata}
translate H BookFile {Megnyitástár}
translate H AddScoreToShortAnnotations {Rövid kommentár kiegészítése értékeléssel}
translate H AddScoreToAllMoves {Add pontszámot az összes lépéshez}
translate H Export {Export}
translate H BookPartiallyLoaded {Megnyitástár részlegesen betöltve}
# Opening names used in tacgame.tcl
translate H Reti {Réti}
translate H English {Angol}
translate H d4Nf6Miscellaneous {1.d4 Nf6 vegyes}
translate H Trompowsky {Trompowsky}
translate H Budapest {Budapest}
translate H OldIndian {Óindiai}
translate H BenkoGambit {Benkõ-csel}
translate H ModernBenoni {Modern Benoni}
translate H DutchDefence {Holland védelem}
translate H Scandinavian {Skandináv}
translate H AlekhineDefence {Aljechin-védelem}
translate H Pirc {Pirc}
translate H CaroKann {Caro-Kann}
translate H CaroKannAdvance {Betolós Caro-Kann}
translate H Sicilian {Szicíliai}
translate H SicilianAlapin {Szicíliai Alapin}
translate H SicilianClosed {Zárt szicíliai}
translate H SicilianRauzer {Szicíliai Rauzer}
translate H SicilianDragon {Szicíliai sárkány}
translate H SicilianScheveningen {Szicíliai Scheveningen}
translate H SicilianNajdorf {Szicíliai Najdorf}
translate H OpenGame {Nyílt megnyitások}
translate H Vienna {Bécsi játék}
translate H KingsGambit {Királycsel}
translate H RussianGame {Orosz védelem}
translate H ItalianTwoKnights {Olasz megnyitás/Kettõs huszárjáték}
translate H Spanish {Spanyol}
translate H SpanishExchange {Cserespanyol}
translate H SpanishOpen {Nyílt spanyol}
translate H SpanishClosed {Zárt spanyol}
translate H FrenchDefence {Francia védelem}
translate H FrenchAdvance {Betolós francia}
translate H FrenchTarrasch {Francia Tarrasch}
translate H FrenchWinawer {Francia Winawer}
translate H FrenchExchange {Cserefrancia}
translate H QueensPawn {Vezérgyalog megnyitás}
translate H Slav {Szláv}
translate H QGA {Elfogadott vezércsel}
translate H QGD {Elhárított vezércsel}
translate H QGDExchange {Elhárított vezércsel - csereváltozat}
translate H SemiSlav {Félszláv}
translate H QGDwithBg5 {Elhárított vezércsel Fg5-tel}
translate H QGDOrthodox {Orthodox vezércsel}
translate H Grunfeld {Grünfeld}
translate H GrunfeldExchange {Grünfeld - csereváltozat}
translate H GrunfeldRussian {Grünfeld - orosz változat}
translate H Catalan {Katalán}
translate H CatalanOpen {Nyílt katalán}
translate H CatalanClosed {Zárt katalán}
translate H QueensIndian {Vezérindiai}
translate H NimzoIndian {Nimzo-indiai}
translate H NimzoIndianClassical {Klasszikus Nimzo-indiai}
translate H NimzoIndianRubinstein {Nimzo-indiai - Rubinstein}
translate H KingsIndian {Királyindiai}
translate H KingsIndianSamisch {Királyindiai - Sämisch}
translate H KingsIndianMainLine {Királyindiai - fõváltozat}

# FICS
translate H ConfigureFics {FICS beállítása}
translate H FICSGuest {Belépés vendégként}
translate H FICSServerPort {Szerverport}
translate H FICSServerAddress {IP-cím}
translate H FICSRefresh {Frissítés}
translate H FICSTimesealPort {Idõbélyegport}
translate H FICSSilence {Csend}
translate H FICSOffers {Ajánlatok}
translate H FICSConsole {Konzol}
translate H FICSGames {Játszmák}
translate H FICSUnobserve {Hagyd abba a játék megfigyelését}
translate H FICSProfile {Jelenítse meg elõzményeit és profilját}
translate H FICSRelayedGames {Közvetített játékok}
translate H FICSFindOpponent {Ellenfélkeresõ}
translate H FICSTakeback {Visszavétel}
translate H FICSTakeback2 {Visszavétel 2}
translate H FICSInitTime {Kezdeti idõ (perc)}
translate H FICSIncrement {Növekmény (másodperc)}
translate H FICSRatedGame {Éles játszma}
translate H FICSAutoColour {automatikus}
translate H FICSManualConfirm {kézi megerõsítés}
translate H FICSFilterFormula {Szûrõformula}
translate H FICSIssueSeek {Keresés}
translate H FICSChallenge {Kihívás}
translate H FICSAccept {elfogad}
translate H FICSDecline {elutasít}
translate H FICSColour {Szín}
translate H FICSSend {küld}
translate H FICSConnect {Csatlakozás}
translate H FICSdefaultuservars {Használjon alapértelmezett változókat}
translate H FICSObserveconfirm {Szeretnéd megfigyelni a játékot}
translate H FICSpremove {Elõmozgatás engedélyezése}
translate H FICSObserve {Figyeld meg}
translate H FICSRatedGames {Értékelt játékok}
translate H FICSUnratedGames {Besorolatlan játékok}
translate H FICSRated {Névleges}
translate H FICSUnrated {Nem minõsített}
translate H FICSRegisteredPlayer {Csak regisztrált játékos}
translate H FICSFreePlayer {Csak ingyenes játékos}
translate H FICSNetError {Hálózati hiba\Nem lehet csatlakozni}
translate H OptionsFICS {FICS}
translate H FICSTerminalColor {A terminál színe}
translate H FICSTextColor {Szöveg színe}

# Game review

# Correspondence Chess Dialogs:
translate H CCDlgCGeneraloptions {Általános lehetõségek}
translate H CCDlgLoginName  {Bejelentkezõ név:}
translate H CCDlgPassword   {Jelszó:}
translate H CCDlgShowPassword {Jelszó megjelenítése}

# Rotate the board (board context menu)
translate H IERotate  {Forgatás}

translate H Board {Sakktábla}
translate H showGameInfo {A játszma adatai}
translate H autoResizeBoard {A sakktábla automatikus átméretezése}
translate H DockTop {Mozgatás felülre}
translate H DockBottom {Mozgatás alulra}
translate H DockLeft {Mozgatás balra}
translate H DockRight {Mozgatás jobbra}
translate H Undock {Feloldás}
translate H Dock {Dokkolás}

# Switcher window
translate H AboutDatabase {Errõl az adatbázisról}
translate H ChangeIcon {Ikon módosítása...}
translate H NewGameListWindow {Új játéklista ablak}
translate H LoadatStartup {Betöltés indításkor}

# Gamelist window
translate H ShowHideDB {Adatbázisok megjelenítése/elrejtése}
translate H ChangeFilter {Cserélje ki a szûrõt}
translate H ChangeLayout {Rendezési feltételek és oszlopelrendezés betöltése/mentése/módosítása}
translate H ShowHideStatistic {Statisztikák megjelenítése/elrejtése}
translate H BoardFilter {Csak azokat a játékokat jelenítse meg, amelyek megfelelnek az aktuális táblapozíciónak}
translate H CopyGameTo {Játék másolása ide}
translate H FindBar {Keresse meg a bárt}
translate H FindCurrentGame {Keresse meg az aktuális játékot}
translate H DeleteGame {Játék törlése}
translate H UndeleteGame {Játék törlésének visszavonása}
translate H ResetSort {Rendezés visszaállítása}
translate H LayoutExists {A „%s” elrendezés már létezik.}
translate H ConfirmDeleteLayout {Biztos, hogy törölni szeretné a(z) '%s' elrendezést?}
translate H NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate H ConfirmStripGames {Töröljük %d kiválasztott játék megjegyzéseit és változatait?}

translate H ConvertNullMove {Konvertálja a null mozgásokat megjegyzésekké}
translate H ExportNagComments {Írjon megjegyzésként olyan szimbólumokat, amelyeket Lichess figyelmen kívül hagy (jobb lépés, rosszabb lépés...).}
translate H SetupBoard {Beállítási tábla}
translate H Rotate {Forog}
translate H SwitchColors {Válts színeket}
translate H FlipBoard {Flip Board}
translate H Board3D {3D tábla}
translate H Board3DReset {Reset}
translate H Board3DResetTip {A kamera visszaállítása az alapértelmezett nézetre}
translate H Board3DZoomIn {Nagyítás}
translate H Board3DZoomOut {Kicsinyítés}
translate H Board3DDragToRotate {Húzza az elforgatáshoz}
translate H Board3DScrollToZoom {Görgessen a nagyításhoz}
translate H ImportPGN {PGN játék importálása}
translate H ImportingFiles {PGN fájlok importálása}
translate H ImportingFrom {Importálás innen}
translate H ImportingIn {Játékok importálása}
translate H ChessBaseDatabases {ChessBase adatbázisok}
translate H ExportToChessBase {Exportálás a ChessBase-be}
translate H ChessBaseExportNote {Létrehoz egy ChessBase adatbázist 2CBH formátumban, amely a ChessBase 17 (2022) és újabb verziókban nyílik meg.}
translate H ExportingTo {Exportálás ide}
translate H Exported {Exportált}
translate H ExportLeftOut {Kihagyva a ChessBase nem tudja tárolni őket: %d címkék, %d extra NAG-ok, %d négyzetek vagy nyilak nem zöld, sárga vagy piros.}
translate H ImportExportFolderTitle {Adatbázisok importálása vagy exportálása}
translate H SourceFolder {Forrás mappa:}
translate H DestinationFolder {Cél mappa:}
translate H KeepFolderStructure {Tartsa meg a mappaszerkezetet}
translate H KeepFolderStructureHelp {A forrás minden almappája ugyanazt az almappát kapja a célhelyen.}
translate H AllInOneFolder {Minden egy mappában}
translate H AllInOneFolderHelp {Minden adatbázis egyenesen a célmappába kerül; az ismétlődő nevek _2, _3...}
translate H ConvertFolderNote {Minden .pgn, .2cbh és .cbh fájl, beleértve az almappákat is, új Scid adatbázis (.si5) lesz. A célhelyen már található adatbázisok érintetlenek maradnak.}
translate H FolderImport {Importálás: A PGN és a ChessBase fájlok Scid adatbázisokká válnak}
translate H FolderExport {Exportálás: A Scid adatbázisok ChessBase adatbázisokká (2CBH) válnak}
translate H ExportFolderNote {Minden Scid adatbázis (.si5), beleértve az almappákat is, új ChessBase adatbázis (.2cbh) lesz. A célállomáson már meglévő adatbázisok érintetlenek maradnak.}
translate H Convert {Megtérít}
translate H ChooseBothFolders {Válasszon egy meglévő forrásmappát és egy meglévő célmappát.}
translate H AlreadyExistsSkipped {kihagyva, már létezik}
translate H CannotRemoveFile {Nem sikerült eltávolítani egy részleges adatbázisfájlt:}
translate H ConvertFolderDone {Létrehozott adatbázisok: %d, kihagyva: %d, sikertelen: %d.}
translate H PgnAndChessBase {PGN és ChessBase fájlok}
translate H ImportErrorsWarnings {Hibák/figyelmeztetések:}
translate H NoImportErrorsWarnings {hiba és figyelmeztetés nélkül.}
translate H UseLastTag {Használja az utolsó\ngame címkéit}
translate H Random {Véletlen}
translate H BackToMainline {Menjen vissza a fõvonalra}
translate H LeaveVariant {Változat elhagyása}
translate H Autoplay {Automatikus lejátszás}
translate H ShowHideCoords {Koordináció megjelenítése/elrejtése.}
translate H ShowHideEvalBar {Értékelõsáv megjelenítése/elrejtése}
translate H ShowHideMaterial {Anyag megjelenítése/elrejtése}
translate H SelectMarker {Válassza a Jelölõt}
translate H FullScreen {Teljes képernyõ}
translate H FilterStatistic {Statisztika szûrése}
translate H MakeCorrections {Javításokat végezzen}
translate H Surnames {Vezetéknevek}
translate H Ambiguous {Kétértelmû}

#Preferences Dialog
translate H OptionsToolbar "Eszköztár"
translate H OptionsBoard "Sakktábla"
translate H OptionsAnalysis {Elemzés}
translate H OptionsSearch {Keresés}
translate H OptionsSearchKeepAbove {Tartsa a keresőablakokat a főablak felett}
translate H OptionsSearchCloseAfter {Keresés után zárjon be egy keresőablakot}
translate H OptionsMisc {Egyéb}
translate H OptionsQuickFindOwnRow {Helyezze a Gyorskereső sávot a saját sorába}
translate H OptionsQuickFindOwnRowDesc {Jelenítse meg a Gyorskeresés keresősávot egy külön sorban a menüsor alatt, a felső sáv Súgó mellett.}
translate H OptionsEvalBarRange {Értékelési sáv tartomány}
translate H OptionsBoardSize "Táblaméret"
translate H OptionsBoardPieces "Figurák stílusa"
translate H OptionsInternationalization "Nemzetközivé válás"
translate H OptionsTablebaseDir "Válasszon ki legfeljebb 4 táblázatbázis mappát:"

# Evaluation bar
translate H BestMoveArrow "Legjobb mozgás nyíl"
translate H NewLocalEngine "+ új motor..."

# Batch Annotate
translate H BatchAnnotate {Kötegelt annotálás}
translate H BatchEngineSelection {Motor kiválasztása}
translate H BatchChessEngine {Sakkmotor:}
translate H BatchNumberOfInstances {Példányok száma:}
translate H BatchTimePerMove {Lépésenkénti idő (mp):}
translate H BatchAnnotateBlunders {Csak a hibákat jegyezze fel}
translate H BatchBlunderThreshold {Tévedés küszöbe:}
translate H BatchVariationLength {Változat hossza (mozgások):}
translate H BatchOpeningBook {Nyitókönyv}
translate H BatchUseBook {Használja a Könyvet}
translate H BatchAnnotateVariations {Annotálja a variációkat}
translate H BatchShortAnnotations {Rövid megjegyzések}
translate H BatchAddScoreToShort {Pontozás hozzáadása a rövid megjegyzésekhez}
translate H BatchClearOld {Törölje a régi megjegyzéseket és változatokat}
translate H BatchInitializingEngines {Motorok inicializálása...}
translate H BatchAnalyzingGames {Játékok elemzése...}
translate H BatchProgress {Kötegelt annotálás előrehaladása}
translate H BatchComplete {A kötegelt megjegyzés kész!}
translate H BatchCancelled {Kötegelt megjegyzés megszakítva}
translate H BatchStart {Indul}
translate H BatchCancel {Mégsem}
translate H BatchCompleted {elkészült}
translate H BatchGames {játékok}
translate H BatchProcessed {feldolgozott}
translate H BatchUnscoredPlies {félmozdulások ítélet nélkül: %s}
translate H TablebaseWindow {Táblázatbázis ablak}
translate H TBWinMoves {--- Nyerő lépések ---}
translate H TBDrawMoves {--- Rajzmozgások ---}
translate H TBLossMoves {--- Vesztes mozdulatok ---}
translate H TBUnknownMoves {--- Ismeretlen lépések ---}
translate H TBNoMoves {Nem található törvényes lépés.}
translate H TBTooMany {Túl sok darab. A Lichess asztallap legfeljebb 7 darabot támogat.}
translate H TBQuerying {Lichess API lekérdezése...}
translate H TBError {Hiba a curl indításakor a Lichess lekérdezéséhez.}
translate H TBQueryError {Érvénytelen válasz a tablebase API-tól.}
translate H TBNotFound {A pozíció nem található a táblázatbázisban vagy API hiba.}
translate H TBCategory {Pozíció kategória:}
translate H TBTrainingHidden {(edzési mód; az eredmények rejtettek)}
translate H TBRefresh {Frissítés}
translate H TBLookupTitle {Táblázatbázis keresés}
translate H TBResultTitle {Lichess Végjáték táblázatbázis eredménye}
translate H TBPosition {Pozíció:}
translate H TBBestMove {Legjobb lépés: %s}
translate H TBLookupFailed {Nem sikerült lekérdezni a táblabázist: %s}
translate H TBEmptyResponse {A táblabázis üres választ adott.\n\nEz általában azt jelenti, hogy a kérést blokkolták (proxy, tűzfal vagy víruskereső), vagy a hálózati kapcsolat meghiúsult. Kérjük, próbálja újra.}
translate H TBUnexpectedResponse {Váratlan válasz a táblázatból:}
translate H TBNoCategory {Nem sikerült beolvasni a táblázatbázis választ (nincs kategóriamező):}
translate H TBWin {Ez a pozíció **nyertes** a %s számára.}
translate H TBWinDTZ {A pozíciót %s féllépésekkel lehet megnyerni a következő elfogáshoz vagy gyaloglépéshez.}
translate H TBWinMate {Kényszerített társ %s félmozdulatokban.}
translate H TBLoss {Ez a pozíció **vesztes** a %s számára (nyertes a %s számára).}
translate H TBLossDTZ {%s nyerhet %s félmozdulat a következő elfogáshoz vagy gyaloglépéshez.}
translate H TBLossMate {%s-nak kényszerített társa van %s félmozdulataiban.}
translate H TBDraw {Ez a pozíció egy **döntetlen** tökéletes játékkal.}
translate H TBCursedWin {Ez a pozíció **átkozott győzelem** %s számára.}
translate H TBCursedWinWhy {Bár technikailag nyerünk, az 50 lépéses szabályt a konverzió előtt elérjük, hacsak az ellenfél nem hibázik.}
translate H TBBlessedLoss {Ez a pozíció **áldott veszteség** a %s számára.}
translate H TBBlessedLossWhy {Bár technikailag veszít, %s tökéletes védekezéssel döntetlenre kényszerítheti az 50 lépéses szabályt.}
translate H TBMaybeWin {Ez a pozíció **valószínű győzelem** a %s számára (részleges 8 fős elemzés).}
translate H TBMaybeWinWhy {A táblázatbázis elemzés erre a 8 fős pozícióra vonatkozóan hiányos, de a rendelkezésre álló adatok nyerő pozícióra utalnak.}
translate H TBMaybeLoss {Ez a pozíció **valószínű veszteség** a %s számára (részleges 8 fős elemzés).}
translate H TBMaybeLossWhy {A táblázatbázis elemzés erre a 8 fős pozícióra vonatkozóan nem teljes, de a rendelkezésre álló adatok vesztes pozícióra utalnak.}
translate H TBDistanceToConversion {Távolság az átalakításig: %s félmozdulat.}
translate H TBOutsideCoverage {Ez a pozíció kívül esik a táblázatbázis lefedettségén.}
translate H TBSyzygyWin {Ez a pozíció **nyertes** a %s számára, de az 50 lépéses szabály döntetlent tesz lehetővé.}
translate H TBSyzygyWinWhy {A táblázatbázis távolsága a következő elfogásig vagy gyaloglépésig kerekített, így nem tudja megállapítani, hogy időben megérkezik-e a győzelem.}
translate H TBSyzygyLoss {Ez a pozíció **vesztes** a %s számára, de az 50 lépéses szabály döntetlent tesz lehetővé.}
translate H TBSyzygyLossWhy {A táblázatbázis távolsága a következő elfogásig vagy gyaloglépésig kerekített, így nem tudja megállapítani, hogy %s nyer-e időben.}

# ICCF (International Correspondence Chess Federation)
menuText H ToolsTrainICCF "Játssz az ICCF-en" 0 {Játssz az ICCF-en}
translate H ICCFTitle {Játssz az ICCF-en}
translate H ICCFLogin {Felhasználónév}
translate H ICCFPassword {Jelszó}
translate H ICCFConnect {Csatlakozás}
translate H ICCFClose {Közeli}
translate H ICCFUpdateGames {Játékok frissítése}
translate H ICCFSendMoves {Mozdulatok küldése}
translate H ICCFEvaluate {Értékelje}
translate H ICCFEvaluating {A játék értékelése %s a %s...}
translate H ICCFEvaluated {Értékelve: %s lépés hozzáadva, %s kihagyva, %s sikertelen}
translate H ICCFEvaluateNoEngine {Motor nem áll rendelkezésre. Először rendeljen hozzá egy motort az F2 parancsikonhoz a Motorok konfigurálása részben.}
translate H ICCFYourMessage {Az Ön üzenete}
translate H ICCFGameID {Játék}
translate H ICCFOpponent {Ellenfél}
translate H ICCFEvent {Esemény}
translate H ICCFLastMove {Utolsó lépés}
translate H ICCFSent {Küldött}
translate H ICCFYourMove {Az Ön lépése}
translate H ICCFOfferDraw {Ajánlatsorsolás}
translate H ICCFResign {Lemond}
translate H ICCFWaiting {Várakozás}
translate H ICCFYourTurn {Az Ön sora}
translate H ICCFCredentialsNeeded {Kérjük, adja meg ICCF felhasználónevét és jelszavát.}
translate H ICCFUpdating {Játékok letöltése az ICCF szerverről...}
translate H ICCFGamesUpdated {Játékok: %s hozzáadva, %s lépés frissítve, %s naprakész}
translate H ICCFSendingMoves {Költözések küldése az ICCF szerverre...}
translate H ICCFMovesSent {Elküldve: %s sikeres, %s sikertelen}
translate H ICCFNoGamesFound {Nem található játék.}
translate H ICCFFilterError {Szűrő hiba.}
translate H ICCFConnectionFailed {Nem sikerült csatlakozni az ICCF-kiszolgálóhoz. Ellenőrizze a hálózatot.}
translate H ICCFAuthFailed {A hitelesítés nem sikerült. Ellenőrizze felhasználónevét és jelszavát.}
translate H ICCFNeedUpdate {Kérjük, először nyomja meg a "Játékok frissítése" gombot az aktuális játékadatok letöltéséhez a szerverről.}
translate H ICCFNoDatabase {Jelenleg nincs megnyitva adatbázis. Kérjük, először nyisson meg egy adatbázist.}
translate H ICCFMyTime {Az én órám}
translate H ICCFOppTime {Opp Óra}
translate H ICCFDrawOffered {Sorsolás Felajánlott}
# LSS (Lechenicher SchachServer)
menuText H ToolsTrainLSS "Játssz LSS-en" 0 {Játssz a Lechenicher SchachServeren}
translate H LSSTitle {Játssz az LSS - Lechenicher SchachServeren}
translate H LSSConfigure {LSS konfigurálása}
translate H LSSServer {LSS szerver}
translate H LSSLogin {Felhasználónév}
translate H LSSPassword {Jelszó}
translate H LSSConnect {Csatlakozás}
translate H LSSClose {Közeli}
translate H LSSUpdateGames {Játékok frissítése}
translate H LSSSendMoves {Mozdulatok küldése}
translate H LSSEvaluate {Értékelje}
translate H LSSEvaluating {A játék értékelése %s a %s...}
translate H LSSEvaluated {Értékelve: %s lépés hozzáadva, %s kihagyva, %s sikertelen}
translate H LSSEvaluateNoEngine {Motor nem áll rendelkezésre. Először rendeljen hozzá egy motort az F2 parancsikonhoz a Motorok konfigurálása részben.}
translate H LSSGamesList {Játékok listája}
translate H LSSOpponentMessage {Az ellenfél üzenete}
translate H LSSYourMessage {Az Ön üzenete}
translate H LSSGameID {Játék}
translate H LSSOpponent {Ellenfél}
translate H LSSTime {Idő}
translate H LSSWhiteElo {WElo}
translate H LSSBlackElo {BElo}
translate H LSSEvent {Esemény}
translate H LSSLastMove {Utolsó lépés}
translate H LSSSent {Küldött}
translate H LSSYourMove {Az Ön lépése}
translate H LSSOfferDraw {Ajánlatsorsolás}
translate H LSSResign {Lemond}
translate H LSSWaiting {Várakozás}
translate H LSSYourTurn {Az Ön sora}
translate H LSSCredentialsNeeded {Kérjük, adja meg LSS felhasználónevét és jelszavát.}
translate H LSSUpdating {Játékok letöltése az LSS szerverről...}
translate H LSSGamesUpdated {Játékok: %s hozzáadva, %s lépés frissítve, %s naprakész}
translate H LSSSendingMoves {Költözések küldése az LSS szerverre...}
translate H LSSMovesSent {Elküldve: %s sikeres, %s sikertelen}
translate H LSSNoGamesFound {Nem található játék.}
translate H LSSFilterError {Szűrő hiba.}
translate H LSSConnectionFailed {Nem sikerült csatlakozni az LSS-kiszolgálóhoz. Ellenőrizze a hálózatot.}
translate H LSSAuthFailed {A hitelesítés nem sikerült. Ellenőrizze felhasználónevét és jelszavát.}
translate H LSSNeedUpdate {Kérjük, először nyomja meg a "Játékok frissítése" gombot az aktuális játékadatok letöltéséhez a szerverről.}
translate H LSSNoDatabase {Jelenleg nincs megnyitva adatbázis. Először nyisson meg egy adatbázist.}
translate H LSSGameNumber {LSS}
translate H LSSMyTime {Az én időm}
translate H LSSOppTime {Opp idő}
translate H LSSDrawOffered {Sorsolás Felajánlott}

# RTF Export and Import
translate H RtfExportTitle {Exportálás RTF fájlba}
translate H RtfExportError {Hiba az RTF-be exportáláskor}
translate H RtfImportTitle {RTF fájl importálása}
translate H RtfImportError {Hiba az RTF-fájl importálásakor}
translate H RtfNotScidFile {Ezt a fájlt a scidCommunity nem exportálta megjegyzésformázással, vagy sérült.}
translate H RtfImportSuccess {A játék sikeresen importálva a vágólap adatbázisba.}
translate H RtfImportSuccessMulti {%d játék sikeresen importálva a vágólap adatbázisba.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate H ReviewProgressTitle {Tekintse át a haladást}
translate H ReviewProgressIdle {Egyetlen felülvizsgálat sem fut}
translate H ReviewProgressGameOf {%s játék: %s}
translate H ReviewProgressEngineWindow {Motor ablakok %s}
translate H ReviewProgressRapid {Gyors annotáció}
translate H FinishGameGameChanged {a játék megváltozott, miközben a Finish Game futott; nem volt írva semmi}
translate H FinishGameAtEnd {Befejezés A játék a fővonal végétől kezdődik; először menj a játék végére}
# CQL search:
translate H CQLQuery {CQL-lekérdezés}
translate H CQLQueryHint {CQL-lekérdezés, pl. cql() mate vagy cql(:gamenumber 1 10) K. A Ctrl+Enter keres.}
translate H CQLQueryEmpty {A keresés előtt adjon meg egy CQL-lekérdezést.}
translate H CQLSearchFailed {A CQL-keresés sikertelen:}
translate H CQLUnreadableGames {%d játszma nem olvasható}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate H NagLimitReached {This move already carries the maximum number of annotation symbols}

translate H StackTitle {Verem szerkesztése}
translate H StackEdit {Verem szerkesztése}
translate H StackChain {Lánc}
translate H StackWholeChain {Az egész láncra vonatkozik}
translate H StackEvaluates {Úgy értékeli, mint}
translate H StackStep {Lépés}
translate H StackOperator {Operátor}
translate H StackGroup {Csoport}
translate H StackUngroup {Csoportbontás feloldása}
translate H StackGroupNeeds {Csoport tördeli azokat a lépéseket, amelyek ugyanabban a listában szerepelnek; ezek különböző zárójelben vannak. Először bontsa szét őket.}
translate H StackMatchInverted {Egyezés megfordítva}
translate H StackNegate {Negatív verem}
translate H StackApply {Alkalmazza és futtassa újra}
translate H StackInvert {Invert}
translate H StackInvertHint {a fenti eredmény kiegészítése}
translate H StackRemoved {%s játékok eltávolítva}
translate H StackRemovedOne {1 játék}
translate H StackRemove {Távolítsa el}
translate H StackNone {Semmi sem vonatkozik az egész láncra.}
translate H StackNothing {Nincs mit újra futtatni.}
translate H StackFreeTip {Nincs mit újra futtatni: a tipp előtti lépések már ott vannak a %s adatbázisokban.}
translate H StackRerun {Újra fut %s -ból %s lép be %s adatbázisok.}
translate H StackReplaying {A verem újbóli alkalmazása}
translate H StackReplayingBase {A verem újbóli alkalmazása a %s}
translate H StackReapplying {Újbóli alkalmazás lépése %s -ból %s: %s}
translate H StackEarlier {… %s korábban}
translate H StackInvertLine {fordítsa meg az egész eredményt}
translate H StackRemoveLine {majd távolítsa el %s játékok}
translate H StackRemoveLineOne {majd távolíts el 1 játékot}
translate H StackHeader {Fejléc keresés}
translate H StackPosition {Pozíció}
translate H StackCQL {CQL}
translate H StackTags {Címkék}
translate H MergedRemoveFromFilter {Vegye ki a szűrőből}

# Download Manager
translate H DmTabEngines {Motorok}
translate H DmTabDatabases {Adatbázisok}
translate H DmTabStudies {Tanulmányok}
translate H DmTabLocal {Helyi}
translate H DmTabCloud {Felhő}
translate H DmTabOtherLucas {Egyéb (Lucas Chess)}
translate H DmTabEndgames {Végjátékok}
translate H DmTabOpenings {Nyitások}
translate H DmTabMiddlegames {Középjátékok}
translate H DmTabGameCollections {Játékgyűjtemények}
translate H DmTabTournaments {Versenyjátékok}
translate H DmDetails {Részletek}
translate H DmOpenWebsite {Webhely megnyitása}
translate H DmFilter {Szűrő}
translate H DmShowAvailOnly {Csak a műsor elérhető}
translate H DmLoadLocalEngine {Helyi motor betöltése...}
translate H DmOpenLocalDb {Helyi fájl megnyitása...}
translate H DmOpenLocalPgn {Helyi PGN megnyitása...}
translate H DmCloudHint {Adjon hozzá egy felhőkiértékelő szolgáltatást a motorlistához, hogy elemezze a pozíciókat közvetlenül a motorablakon belül (F2 / F3).}
translate H DmCloudEngine {Cloud Engine}
translate H DmColName {Név}
translate H DmColVersion {Változat}
translate H DmColReleaseDate {Megjelenés dátuma}
translate H DmColOwner {Tulajdonos}
translate H DmColSize {Méret}
translate H DmColSource {Forrás}
translate H DmColStatus {Állapot}
translate H DmColLucasElo {Lucas ELO beállítások}
translate H DmColProvider {Szolgáltató URL-je}
translate H DmColType {Írja be}
translate H DmColGames {Játékok}
translate H DmColPlayers {Játékosok}
translate H DmColMethod {Módszer}
translate H DmColTitle {Cím}
translate H DmColAuthor {Szerző}
translate H DmStatusInstalled {Telepítve}
translate H DmStatusAdded {Hozzáadva}
translate H DmStatusAvailable {Elérhető}
translate H DmStatusUnavailable {Nem elérhető}
translate H DmInstall {Telepítés}
translate H DmReinstall {Telepítse újra}
translate H DmRemove {Távolítsa el}
translate H DmAdd {Hozzáadás}
translate H DmReady {Kész.}
translate H DmCancelling {Leállítás...}
translate H DmSelectItemHint {A részletek megtekintéséhez és telepítéséhez válasszon egy elemet fent.}
translate H DmBrowseLichess {Tallózás Lichess...}
translate H DmBrowseListudy {Tallózás a listában...}
translate H DmDirectImport {Importálás URL/ID vagy Lichess felhasználónév alapján}
translate H DmStudyUrlLabel {Tanulmány URL/azonosítója:}
translate H DmImportUrl {Importálás}
translate H DmLichessUserLabel {Lichess Felhasználó:}
translate H DmFetchUser {Fetch}
translate H DmCloudAdded {Felhőmotor hozzáadva: „%s”.}
translate H DmCloudAddedMsg {A „%s” felhőmotor hozzáadva a motorlistához.

Megnyithatja az Eszközök > Motorok konfigurálása menüpontból, vagy közvetlenül a "Motorablak megnyitása" gombbal.}
translate H DmEngineInstalledMsg {A(z) "%s" motor telepítve van, és felkerült a motorlistára.

Helyszín: %s}
translate H DmLocalEngineLoadedMsg {Betöltötte a "%s" helyi UCI-motort, és hozzáadta a motorlistához.

Helyszín: %s}
translate H DmRemoveConfirm {Eltávolítja a „%s” elemet a motorlistájáról?}
translate H DmRemoveConfirmFiles {Eltávolítja a „%s” elemet a motorlistájáról?

Kattintson az Igen gombra a letöltött motormappa lemezről való törléséhez:
%s

Kattintson a Nem gombra, ha csak a motorlista előre beállított értéket szeretné eltávolítani, vagy a Mégse gombra a megtartásához.}
translate H DmRemoved {"%s eltávolítva".}
translate H DmRemovedFolderLeft {A "%s" eltávolítva a motorlistáról, de a mappáját nem sikerült törölni (még mindig működik a motor?). Ön is törölheti:
%s}
translate H DmInstallFailed {A "%s" telepítése sikertelen:

%s}
translate H DmStudyUrlEmpty {Adjon meg egy Lichess tanulmány URL-jét/azonosítóját (pl. https://lichess.org/study/ZkCxh0nB) vagy egy Listudy vizsgálat URL-jét.}
translate H DmStudyUrlInvalid {Ismeretlen tanulmányi link vagy azonosító. Illesszen be egy Lichess vizsgálat URL-jét/azonosítóját vagy egy Listudy-tanulmány URL-jét (https://listudy.org/en/studies/...).}
translate H DmLichessUserEmpty {Adjon meg egy Lichess felhasználónevet nyilvános tanulmányaik listázásához.}
translate H DmLichessUserNone {Nem található nyilvános tanulmány a Lichess "%s felhasználóról".}
translate H DmLichessUserFound {Betöltötte %d nyilvános tanulmányait %s.}
translate H DmCancelCloseConfirm {Jelenleg egy letöltés van folyamatban. Leállítja és bezárja a Letöltéskezelőt?}
}
# end of english.tcl


############################################################
#
# Hungarian tip of the day
# Machine-translated scaffold - please review and correct.

set tips(H) {
  {
    A scidCommunity több mint 40 <a Index> súgóoldallal </a> rendelkezik, és a legtöbb scidCommunity ablakban a <b>F1</b> billentyű lenyomása az adott ablakról szóló súgóoldalt hozza létre.
  }
  {
    Néhány scidCommunity ablak (például a játék információs területe, adatbázis <a Switcher> kapcsoló </a>) rendelkezik jobb egérgombos menüvel. Próbálja meg megnyomni a jobb egérgombot minden ablakban, hogy megnézze, van-e ilyen, és milyen funkciók érhetők el.
  }
  {
    A scidCommunity egynél több módot kínál a sakklépések megadására, így kiválaszthatja, melyik a legmegfelelőbb. Használhatja az egeret (mozgatási javaslattal vagy anélkül) vagy a billentyűzetet (mozgatás befejezésével vagy anélkül). A részletekért olvassa el a <a Moves> sakklépések megadása </a> súgóoldalt.
  }
  {
    Ha van néhány gyakran megnyitott adatbázisa, mindegyikhez adjon hozzá egy <a Bookmarks> könyvjelzőt </a>, és a könyvjelzők menü segítségével gyorsabban nyithatja meg őket.
  }
  {
    A nagyobb sakkversenyeket valós időben követheti a <b>Open Lichess Tournament</b> funkció segítségével a <b>File</b> menüben. A scidCommunity automatikusan felügyeli és frissíti az élő játékokat.
  }
  {
    A <a PGN>PGN ablak </a> segítségével megtekintheti az aktuális játék összes lépését (bármilyen változattal és megjegyzéssel). A PGN ablakban a bal egérgombbal kattintva bármelyik lépéshez ugorhat, vagy a középső vagy jobb egérgombbal megtekintheti az adott pozíció előnézetét.
  }
  {
    A <a Switcher>adatbázis-váltó</a> ablakban a bal egérgombbal húzással másolhat játékokat egyik adatbázisból a másikba.
  }
  {
    A scidCommunity meg tudja nyitni a PGN fájlokat, még akkor is, ha azok Gzip-fájllal vannak tömörítve (.gz fájlnév utótaggal). A PGN fájlok csak olvasható módon vannak megnyitva, ezért ha szerkeszteni szeretne egy PGN fájlt a scidCommunity alkalmazásban, hozzon létre egy új scidCommunity adatbázist, és másolja át a PGN fájljátékokat a <a Switcher> adatbázisváltó </a> segítségével.
  }
  {
    Ha nagy adatbázisunk van, amelyet gyakran használunk a <a Tree>tree</a> ablakkal, akkor érdemes a faablak Fájl menüjéből kiválasztani a <b>Cache file kitöltése</b> lehetőséget. Ez megjegyzi a fa statisztikáit számos gyakori nyitási pozícióhoz, ami gyorsabbá teszi az adatbázis elérését.
  }
  {
    A <a Tree>fa</a> ablak megjelenítheti az összes lejátszott lépést az aktuális pozícióból, de ha szeretné látni az összes mozgási parancsot is, amely elérte ezt a pozíciót, akkor megtalálhatja őket egy <a OpReport> nyitójelentés </a> generálásával.
  }
  {
    Saját játékainak online webhelyekről történő gyors importálásához használja a <b>Import my Lichess</b> vagy <b>Import my chess.com</b> parancsot a <b>Fájl</b> menüből. Egyszerűen adja meg felhasználónevét és kezdési dátumát, hogy letöltse a játékait a teljes metaadatokkal együtt.
  }
  {
    A <a GameList>játéklista</a> ablakban nyomja meg a bal vagy jobb egérgombot az egyes oszlopok fejlécén a szélességének beállításához.
  }
  {
    A <a PInfo>játékos információs </a> ablakkal (csak kattintson bármelyik játékos nevére a főablak sakktábla alatti játékinformációs területen) egyszerűen beállíthatja a <a Searches Filter> szűrőt </a>, hogy egy adott játékos összes játékát tartalmazza egy bizonyos eredménnyel, ha rákattint bármely értékre, amely <red> piros szöveggel jelenik meg </red>.
  }
  {
    Egy nyílás tanulmányozásakor nagyon hasznos lehet egy <a Searches Board> táblakeresés </a> a <b>Pawns</b> vagy <b>Files</b> opcióval egy fontos nyitópozíción, mivel ez más nyílásokat is felfedhet, amelyek elérik ugyanazt a gyalogszerkezetet.
  }
  {
    A játék információs területen (a sakktábla alatt) a jobb egérgomb megnyomásával létrehozhat egy menüt a testreszabáshoz. Például beállíthatja, hogy a scidCommunity elrejtse a következő lépést, ami hasznos az edzéshez úgy, hogy egy játékon keresztül kitalálja a mozdulatokat.
  }
  {
    Ha gyakran végez sok adatbázis <a Maintenance> karbantartást </a> egy nagy adatbázison, akkor egyszerre több karbantartási feladatot is elvégezhet a <a Maintenance Cleaner> Cleaner </a> segítségével.
  }
  {
    A <a PGN>PGN ablak </a> gyorselérési gombokkal rendelkezik, amelyekkel feltöltheti aktuális játékát a <b>Lichess.org</b> vagy <b>Chess.com</b> oldalra. Ez lehetővé teszi a hatékony felhőalapú motorelemzési és -megosztási funkciók azonnali használatát.
  }
  {
    Ha van egy nagy adatbázisa, ahol a legtöbb játéknak van EventDate, és szeretné, hogy a játékok dátum szerinti sorrendben legyenek, fontolja meg <a Sorting> rendezését </a> EseményDátum, majd Esemény szerint a Dátum, majd Esemény helyett, mivel ez segít abban, hogy a játékokat ugyanazon a versenyen tartsák, különböző dátumokkal (természetesen feltéve, hogy mindegyiknek ugyanaz az eseménydátuma).
  }
  {
    Mielőtt <a Maintenance Twins> törölné az ikerjátékokat </a>, célszerű <a Maintenance Spellcheck> helyesírás-ellenőrzést</a> elvégezni az adatbázisban, mivel ez lehetővé teszi a scidCommunity számára, hogy további ikreket találjon, és megjelölje őket törlésre.
  }
  {
    <a Flags> A zászlók </a> hasznosak az adatbázisjátékok olyan jellemzőkkel való megjelölésére, amelyekre később érdemes lehet keresni, mint például a gyalogszerkezet, taktika stb. A <a Searches Header> fejléckereséssel </a> kereshet zászlók alapján.
  }
  {
    Ha meg szeretné keresni a legjelentősebb játékokat (magasan értékelt ellenfelekkel), amelyek elértek egy adott pozíciót, nyissa meg a <a Tree>tree</a> ablakot, és onnan nyissa meg a legjobb játékok listáját. Még a legjobb játékok listáját is korlátozhatja, hogy csak az adott eredménnyel rendelkező játékok jelenjenek meg.
  }
  {
    Használja a <b>chessdb Motorfa</b> gombot a <a PGN>PGN ablak</a> konzultálni a <b>ChessDB.cn</b> felhő adatbázis. Több milliárd előre elemzett pozíciót és számítógépes értékelést tartalmaz szinte minden nyitáshoz.
  }
  {
    Nagyszerű módja annak, hogy egy megnyitást tanulmányozzon egy nagy játékadatbázis segítségével, ha bekapcsolja a képzési módot a <a Tree>tree</a> ablakban, majd az adatbázis ellen játszva megnézi, mely vonalak fordulnak elő gyakran.
  }
  {
    Ha két adatbázis van nyitva, és az első adatbázis <a Tree>fa</a> statisztikáit szeretné látni, miközben egy játékot a második adatbázisból vizsgál, csak nyomja meg a <b>Lock</b> gombot a faablakban, hogy zárolja az első adatbázishoz, majd váltson a második bázisra.
  }
  {
    A <a Tmt> versenykereső </a> nem csak egy adott verseny megkeresésére használható, hanem arra is használható, hogy megnézze, milyen versenyeken vett részt a közelmúltban egy adott játékos, vagy böngésszen az adott országban lejátszott legjobb versenyek között.
  }
  {
    A <a Searches Material>Material/Pattern</a> keresőablakban számos gyakori minta van meghatározva, amelyeket hasznosnak találhatsz nyitáskor vagy középjátékos tanulmányozáskor.
  }
  {
    Amikor a <a Searches Material>Material/Pattern</a> keresőablakban egy adott anyagi helyzetet keresünk, gyakran hasznos a keresést olyan játékokra korlátozni, amelyek legalább néhány félmozdulattal megegyeznek, hogy kiküszöböljük azokat a játékokat, ahol a keresett helyzet csak rövid ideig fordult elő.
  }
  {
    Ha egy végjátékhoz érsz 7 vagy kevesebb darabbal, kattints a <b>Table Base</b> gombra a <a PGN>PGN ablakban</a>, hogy tökéletes elemzést kapj a Lichess végjáték táblabázisaiból.
  }
  {
    Ha van egy fontos adatbázisa, amelyet nem szeretne véletlenül megváltoztatni, válassza a lehetőséget <b>Csak olvasható...</b> a <b>Fájl</b> menü megnyitása után, vagy módosítsa a fájljogosultságait írásvédettre.
  }
  {
    Ha XBoard-ot vagy WinBoard-ot használ (vagy más olyan sakkprogramot, amely képes a vágólapra másolni egy sakkpozíciót szabványos FEN-jelöléssel) és át szeretné másolni az aktuális sakkpozíciót a scidCommunityba, akkor a leggyorsabb és legegyszerűbb módja a <b>Másolási pozíció</b> az XBoard/WinBoard Fájl menüjéből, majd <b>Indítótábla beillesztése</b> a scidCommunity Szerkesztés menüjéből.
  }
  {
    A <a Searches Header> fejléckeresésben </a> a játékos/esemény/helyszín/kör neve nem különbözteti meg a kis- és nagybetűket, és a névben bárhol megegyeznek. Választhat helyette a kis- és nagybetűket megkülönböztető helyettesítő karakteres keresést (ahol "?" = tetszőleges karakter, és "*" = nulla vagy több karakter), ha beírja a keresési szöveget "idézőjelbe". Például írja be a „*BEL” szót (az idézet karaktereivel) a webhely mezőbe, hogy megtalálja az összes Belgiumban játszott játékot, de Belgrádban nem.
  }
  {
    Ha úgy szeretne kijavítani egy lépést a játékban, hogy közben nem veszít el minden utána megtett lépést, nyissa meg a <a Import>Import</a> ablakot, nyomja meg a <b>Paste Current game</b> gombot, szerkessze a hibás lépést, majd nyomja meg a <b>Import</b> gombot.
  }
  {
    Ha ECO besorolási fájl van betöltve, az aktuális játékban a <b>Identify opening</b> gombbal léphet a legmélyebb besorolású pozícióba a <b>Game</b> menüben (parancsikon: Ctrl+Shift+D).
  }
  {
    Legyen naprakész a világ legfrissebb játékaival a <b>Download TWIC Games</b> használatával a <b>Tools</b> menüben. Automatikusan letölti és megnyitja a <b>The Week In Chess </b> legfrissebb heti PGN-jét.
  }
  {
    Ha a megnyitás előtt ellenőrizni szeretné egy fájl méretét vagy utolsó módosításának dátumát, használja a <a Finder>fájlkeresőt </a> a megnyitásához.
  }
  {
    A <a OpReport> nyitójelentés </a> kiválóan alkalmas arra, hogy többet megtudjon egy adott pozícióról. Láthatja, hogy milyen jó pontszámot ad, vezet-e gyakori rövid húzáshoz, és gyakori helyzeti témák.
  }
  {
    A <a Comment>megjegyzésszerkesztő</a> használata nélkül hozzáadhatja a leggyakoribb megjegyzésszimbólumokat (!, !?, += stb.) az aktuális mozgáshoz vagy pozícióhoz billentyűparancsokkal – például írja be a "!" majd a Return billentyűvel adjon hozzá egy "!" megjegyzés szimbólum. A részletekért lásd a <a Moves>Sakklépések bevitele </a> súgóoldalt.
  }
  {
    Ha egy adatbázisban a <a Tree>fával </a> böngészik a megnyitások között, akkor a Statisztika ablak megnyitásával hasznos áttekintést kaphat arról, hogy az aktuális nyitás milyen jól teljesít a közelmúltban, illetve a magasan értékelt játékosok között.
  }
  {
    Egy <a Searches> keresés </a> után könnyedén böngészhet az összes megfelelő játék között, ha lenyomva tartja a <b>Ctrl</b> és a <b>Fel</b> vagy <b>Down</b> billentyűt az előző vagy a következő <a Searches Filter>játék</a> szűrő betöltéséhez.
  }
  {
    A Windows az opciómenü megfelelő bejegyzésének ellenőrzésével dokkolható. A lapok áthúzhatók egyik jegyzetfüzetből a másikba, és a fül widgetre való jobb kattintással elhelyezhetők.
  }
}
