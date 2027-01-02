# swedish.tcl:
# Text for menu names and status bar help messages in Swedish.
# Part of Scid (Shane's Chess Information Database).
# Contributed by Martin Skjöldebrand, martin@skjoldebrand.org
# Thanks to: Hans Eriksson, for looking over the translation file

proc setLanguage_W {} {

# File menu:
menuText W File "Arkiv" 0
menuText W FileNew "Ny..." 0 {Skapa en ny Scid databas}
menuText W FileOpen "Öppna..." 0 {Öppna en befintlig Scid databas}
menuText W FileClose "Stäng" 0 {Stäng den aktiva Scid databasen}
menuText W FileFinder "Sök filer" 4 {Öppna sökdialogen}
menuText W FileBookmarks "Bokmärken" 0 {Hantera bokmärken (kortkommando: Ctrl+B)}
menuText W FileBookmarksAdd "Nytt bokmärke" 0 \
  {Markera den aktiva ställningen i partiet}
menuText W FileBookmarksFile "Spara bokmärke" 0 \
  {Spara bokmärket för den aktiva ställningen i partiet}
menuText W FileBookmarksEdit "Redigera bokmärken..." 0 \
  {Redigera bokmärken}
menuText W FileBookmarksList "Visa bokmärken som lista" 19 \
  {Visar bokmärkena som lista, inte undermenyer}
menuText W FileBookmarksSub "Visa bokmärken i undermenyer" 17 \
  {Visar bokmärkena som undermenyer, inte lista}
menuText W FileMaint "Databasverktyg" 0 {Scids databasverktyg}
menuText W FileMaintWin "Verktygsfönster" 0 \
  {Öppna/ stäng verktygsfönstret}
menuText W FileMaintCompact "Komprimera databasen..." 0 \
  {Komprimera databasen, avlägsna raderade partier och oanvända namn}
menuText W FileMaintClass "Klassificera partier enligt ECO..." 2 \
  {Klassificera om alla partier enligt ECO-systemet}
menuText W FileMaintSort "Sortera databasen..." 0 \
  {Sortera partierna i den aktiva databasen}
menuText W FileMaintDelete "Radera dubbletter..." 0 \
  {Sök dubbletter och markera dem som raderingsbara}
menuText W FileMaintTwin "Sök dubbletter" 0 \
  {Öppna/ stäng dubblettfönstret för att söka dubblettpartier}
menuText W FileMaintName "Stavningskontroll" 0 {Namnredigering och stavningskontroll}
menuText W FileMaintNameEditor "Redigera namn" 0 \
  {Redigera spelarnamn utifrån rättstavningsfilen}
menuText W FileMaintNamePlayer "Stavningskontrollera namn..." 22 \
  {Stavningskontrollera namn utifrån rättstavningsfilen}
menuText W FileMaintNameEvent "Stavningskontrollera evenemang..." 21 \
  {Stavningskontrollera evenemang utifrån rättstavningsfilen}
menuText W FileMaintNameSite "Stavningskontrollera platser..." 21 \
  {Stavningskontrollera platser utifrån rättstavningsfilen}
menuText W FileMaintNameRound "Stavningskontrollera ronder..." 21 \
  {Stavningskontrollera ronder utifrån rättstavningsfilen}
menuText W FileReadOnly "Enbart läsbar..." 8 \
  {Avlägsna temporärt redigeringsmöjligheterna till databasen}
menuText W FileSwitch "Byt databas" 0 \
  {Byt till en annan öppnad databas} 
menuText W FileOpenLichessTournament "Öppen Lichess-turnering" 0 {Ladda ner och öppna livesändningsspel från Lichess-turneringar}
menuText W FileImportLichess "Importera min Lichess" 0 {Importera spel från ditt Lichess-konto}
menuText W FileImportChessCom "Importera mitt schack.com" 0 {Importera spel från ditt chess.com-konto}
menuText W FileExit "Avsluta" 0 {Avsluta Scid}
menuText W FileMaintFixBase "Fixa trasig databas" 0 {Försök att fixa en trasig databas}

# Edit menu:
menuText W Edit "Redigera" 0
menuText W EditAdd "Lägg till variant" 0 {Skapa en variant vid denna ställning}
menuText W EditDelete "Radera variant" 0 {Radera en variant vid denna ställning}
menuText W EditFirst "Skapa huvudvariant" 6 \
  {Gör en av varianterna till huvudvariant}
menuText W EditMain "Skapa nytt textdrag" 11 \
  {Gör en av varianterna till partifortsättning}
menuText W EditStrip "Ta bort" 3 {Avlägsna kommentarer eller varianter från partiet}
menuText W EditUndo "Ångra" 0 {Ångra senaste ändring i parti}
menuText W EditRedo "Göra om" 0 {Gör om senaste spelbyte}
menuText W EditStripComments "Kommentarer" 0 \
  {Avlägsna alla kommentarer och noteringar från partiet}
menuText W EditStripCommentsNotAnnos "Kommentarer, inte noteringar" 0 \
  {Avlägsna kommentarer men behåll noteringar (NAG:er) i partiet}
menuText W EditStripVars "Varianter" 0 {Avlägsna alla varianter från partiet}
menuText W EditStripAll "Kommentarer och variationer" 0 \
  {Ta bort alla kommentarer, kommentarer och varianter från detta spel}
menuText W EditStripBegin "Avlägsna tidigare drag" 9 \
  {Avlägsna dragen fram till den aktuella ställningen} 
menuText W EditStripEnd "Avlägsna resterande drag" 0 \
  {Avlägsna partiets resterande drag} 
menuText W EditReset "Töm Clipbase" 1 \
  {Tömmer den temporära databasen}
menuText W EditCopy "Kopiera partiet till Clipbase" 21 \
  {Kopierar det aktuella partiet till Clipbase}
menuText W EditPaste "Klistra in det senaste Clipbasepartiet" 8 \
  {Klistrar in det senaste tillagda i Clipbase i den aktiva databasen}
menuText W EditPastePGN "Klistra in Clipbasetext som PGNparti..." 10 \
  {Tolka Clipbasetexten som ett parti i PGN notation och klistra in det här}
menuText W EditNullMove "Null Move" 0 {Infoga ett nolldrag (hoppa över ett drag)}
menuText W EditSetup "Skapa ställning..." 0 \
  {Skapa en utgångsställning för aktuellt parti}
menuText W EditCopyBoard "Kopiera ställning" 0 \
  {Kopiera den aktuella ställningen i FEN kod till urklippshanteraren} 
menuText W EditPasteBoard "Klistra in utgångsställning" 10 \
  {Klistra in ställningen från aktuellt parti i den temporära databasen}
menuText W ConfigureScid "Inställningar..." 0 {Konfigurera alla alternativ för SCID}

# Game menu:
menuText W Game "Partier" 0
menuText W GameNew "Nytt parti" 0 \
  {Återställ brädet inför ett nytt parti (raderar alla ändringar)}
menuText W GameFirst "Ladda det första partiet" 10 {Laddar det första partiet i filtret}
menuText W GamePrev "Ladda föregående parti" 7 {Ladda föregående parti i filtret}
menuText W GameReload "Börja om partiet" 0 \
  {Återställ partiet (raderar alla ändringar)}
menuText W GameNext "Ladda nästa parti" 6 {Ladda nästa parti i filtret}
menuText W GameLast "Ladda det sista partiet" 10 {Ladda det sista partiet i filtret}
menuText W GameRandom "Ladda parti slumpmässigt" 14 \
  {Ladda ett av datorn slumpmässigt valt parti} 
menuText W GameNumber "Ladda parti nummer..." 6 \
  {Ladda ett parti genom att ange dess nummer}
menuText W GameReplace "Spara: Ersätt parti..." 7 \
  {Spara partiet och ersätt tidigare version}
menuText W GameAdd "Spara: Nytt parti..." 1 \
  {Spara ett nytt parti}
menuText W GameDelete "Ta bort parti" 0 {Växla raderingsflagga för det aktuella partiet}
menuText W GameDeepest "Identifiera öppningen" 0 \
  {Gå till den mest detaljerade ställningen i ECO boken}
menuText W GameGotoMove "Gå till drag nummer..." 8 \
  {Gå till ett specifikt drag i partiet}
menuText W GameNovelty "Hitta nyhet..." 7 \
  {Hitta det första draget i partiet som inte spelats tidigare}
menuText W PlayTournament "Spela turnering..." 0 \
    {Spela en motorturnering}

# Search Menu:
menuText W Search "Sök" 0
menuText W SearchQuickFind "Snabbsökning..." 0 {Sökkommandon, fönster, databaser, öppningar, motorer, inställningar och hjälp}
menuText W SearchReset "Återställ sökfilter" 0 {Återställ sökfiltret så att alla partiet ingår}
menuText W SearchResetAll "Återställ filter i alla öppna databaser" 0 {Inkludera varje spel i varje öppen databas filter}
menuText W SearchNegate "Omvänt filter" 0 {Ta med partier som utesluts av filtret}
menuText W SearchCurrent "Aktuell position..." 8 {Sök partier med aktuell position på brädet}
menuText W SearchHeader "I huvud..." 2 {Använd fast information (spelare, evenemang, plats, mm)}
menuText W SearchMaterial "Material/ställning..." 0 {Sökning baserad på material eller ställning}
menuText W SearchMoves "Rör sig..." 0 {Sök efter en sekvens av drag i huvudraden}
menuText W SearchCQL "CQL..." 0 {Sök med en Chess Query Language-fråga}
menuText W SearchComments "Sök kommentarer..." 0 {Sök igenom kommentarerna till spelen i det aktuella filtret}
menuText W SearchUsing "Använd sökfil..." 10 {Använd en fil med lagrade sökvillkor}

# Windows menu:
menuText W Windows "Fönster" 0
menuText W WindowsComment "Kommentarseditor" 0 {Öppna/ stäng kommentarseditorn}
menuText W WindowsGList "Partilista" 5 {Öppna/ stäng partilistan}
menuText W WindowsPGN "PGN fönster" 0 \
  {Öppna/ stäng PGN fönstret}
menuText W WindowsPList "Spelarförteckning" 7 {Öppna/ stäng en förteckning över spelarna i den aktiva databasen} 
menuText W WindowsTmt "Turneringar" 0 {Lista turneringar}
menuText W WindowsSwitcher "Databasväxlaren" 0 \
  {Öppna/ stäng databasväxlaren}
menuText W WindowsMaint "Verktygsfönster" 0 \
  {Öppna/ stäng verktygsfönstret}
menuText W WindowsECO "ECO fönster" 0 {Öppna/ stäng ECO bläddraren}
menuText W WindowsStats "Statistikfönster" 0 \
  {Öppna/ stäng statistikfönstret}
menuText W WindowsTree "Trädfönster" 2 {Öppna/ stäng variantträdets fönster}
menuText W WindowsBook "Bokfönster" 0 {Öppna/stäng Bokfönstret}
menuText W WindowsCorrChess "Korrespondensfönster" 0 {Öppna/stäng Korrespondensfönstret}
menuText W WindowsGraph "Analysdiagram" 0 {Öppna graffönstret med dragtider och utvärderingar}
menuText W WindowsWebInterface "Webbgränssnitt" 0 {Starta webbgränssnittet och öppna det i din webbläsare (det tjänar din basmapp och nyligen använda databaser)}
menuText W WindowsWebStop "Stoppa webbgränssnitt" 1 {Stoppa webbgränssnittet}
menuText W WindowsPresentationBoard "Presentationstavla" 0 {Öppna/stäng ett fönster endast för kortet som följer huvudkortet, för en projektor eller en andra skärm}
menuText W WindowsPresentationFreeze "Frys presentationstavla" 0 {Stoppa/återuppta presentationstavlan, så att spelet kan navigeras utan att publiken ser det}
translate W PresentationFrozen {Fryst - presentationstavlan följer inte}

menuText W WindowsEPD "EPD-fönster..." 0 {Öppna ett EPD-redigeringsfönster (positionsfil).}

# EPD window:
translate W EpdPasteAnal {Klistra in analys}
translate W EpdSortOpcodes {Sortera Opcodes}
translate W EpdAddPosition {Lägg till position}
translate W EpdFindPos {Hitta position i spelet}
translate W EpdAnalPosition {Analysera positioner...}
translate W EpdStripOpcodes {Avlägsna opkoder...}
translate W EpdAnnotateTime {Sekunder per position}
translate W EpdCountBestMoves {Räkna bästa drag}
translate W EpdSaveLog {Spara resultat till fil}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate W EpdAnalysisTitle {EPD-analys}
translate W EpdAnalysisRunning {En annan EPD-analys är redan igång.}
translate W EpdAnalysisMinTime {Analystiden måste vara minst 1 sekund.}
translate W EpdAnalysisStartFailed {Det gick inte att starta analysmotorn: %s}
translate W EpdAnalysisError {EPD-analysfel: %s}
translate W EpdAnalysisStopped {Analysen stoppades.}
translate W EpdAnalysisStopping {Stoppar...}
translate W EpdEngineNotStarted {motorn startade inte sökningen}
translate W EpdEngineNoResult {motorn gav inget resultat}
translate W EpdSearchAlreadyRunning {en sökning pågår redan}
translate W EpdNoEngineConfigured {ingen motor är konfigurerad}
translate W EpdOnlyUci {Endast UCI-motorer stöds}
translate W EpdEngineDisconnected {motorn frånkopplad}
translate W EpdEngineNoAnswer {motorn svarade inte}
translate W EpdDontSave {Spara inte}
translate W EpdReadOnly {skrivskyddad}
translate W EpdAltered {ändrats}
translate W EpdNoMoves {inga drag}
translate W positions {positioner}
translate W EpdDeleteRow {Ta bort rad}
translate W EpdCloseWarning {Denna EPD-fil har ändrats.\nVill du spara den?}
translate W EpdDeletePosition {Ta bort position}
translate W EpdCopyRecord {Kopiera post}
translate W EpdPasteRecord {Klistra in post}

# Tools menu:
menuText W Tools "Verktyg" 0
menuText W ToolsConfigureEngines "Konfigurera motorer" 10 {Hantera motorernas konfiguration}
menuText W ToolsEngineWindow "Motorfönster..." 0 {Öppna ett schackmotorfönster}
menuText W ToolsCross "Resultattabell" 0 {Visa en resultattabell för den aktuella turneringen}
menuText W ToolsFilterGraph "Filterdiagram" 7 \
  {Öppna/ stäng filterdiagramfönstret} 
menuText W ToolsAbsFilterGraph "Absolut Filtergraf" 7 {Öppna/stäng filtergraffönstret för absolutvärden}
menuText W ToolsOpReport "Öppningsrapport" 0 \
  {Skapa en öppningsrapport utifrån den aktuella ställningen}
menuText W ToolsOpenBaseAsTree "Öppna databas som träd" 0   {Öppna en databas och använd den i Trädfönstret}
menuText W ToolsOpenRecentBaseAsTree "Öppna senaste databasen som träd" 0   {Öppna den senaste databasen och använd den i Trädfönstret}
menuText W ToolsTracker "Sök material"  0 {Öppnar dialog för att söka efter en viss materiell balans} 
menuText W ToolsTraining "Träning"  0 {Träningsverktyg (taktik, öppningar,...) }
menuText W ToolsPlayVsEngine "Spela mot motor"  0 {Spela ett parti mot en schackmotor}
menuText W ToolsTrainOpenings "Öppningar"  0 {Träna med en repetoar}
menuText W ToolsTrainTactics "Taktik"  0 {Lösa taktik}
menuText W ToolsTrainFindBestMove "Hitta bäst drag"  0 {Hitta bästa draget}
menuText W ToolsTrainFics "Spela på Internet"  0 {Spela på freechess.org}
menuText W ToolsEngineTournament "Motorturnering"  0 {Starta en turnering mellan schackmotorer}
menuText W ToolsTimeAnalysis "Tidsanalys" 0 {Visa klocktidsdiagram för det aktuella spelet}
menuText W ToolsBookTuning "Bokfininställning" 0 {Bokfininställning}
menuText W ToolsCtgConvert "Konvertera CTG till OBR..." 0 {Konvertera en ChessBase CTG-bok till en OpenBook Rich (.obr)-bok}
menuText W ToolsOpeningBuilder "Öppnar Builder..." 0 {Lägg till det öppna spelet, från styrelsepositionen, repertoarraderna att studera}
menuText W ToolsRapidAnnotate "Annotera från poängdiagram" 0 {Skriv in motorpoängdiagrammets utvärderingar och kommentarer i det aktuella spelet (Ctrl+Skift+A)}
menuText W ToolsDownloadTWIC "Ladda ner TWIC-spel" 0 {Ladda ner de senaste spelen The Week In Chess (TWIC).}
menuText W ToolsConnectHardware "Anslut Hårdvara" 0 {Anslut extern hårdvara}

menuText W ToolsPInfo "Spelarinformation"  0 \
  {Öppna/ uppdatera spelarinformation}
menuText W ToolsPlayerReport "Spelarrapport..." 3 \
  {Skapa en spelarrapport}
menuText W ToolsRating "Ratingdiagram" 0 \
  {Skapa ett ratingdiagram för spelarna i partiet}
menuText W ToolsExpCurrent "Exportera aktuellt parti" 1 \
  {Spara aktuellt parti till en textfil}
menuText W ToolsExpCurrentPGN "Exportera till PGN..." 15 \
  {Spara aktuellt parti till en PGN-fil}
menuText W ToolsExpCurrentHTML "Exportera till HTML..." 15 \
  {Spara aktuellt parti till en HTML-fil}
menuText W ToolsExpCurrentHTMLJS "Exportera till HTML och JavaScript-fil..." 15 {Spara aktuellt parti till en HTML och JavaScript-fil}  
menuText W ToolsExpCurrentRTF "Exportera spel till RTF-fil..." 15 \
  {Skriv aktuellt spel till en RTF-fil som bevarar kommentarsformateringen}
menuText W ToolsExpFilter "Exportera alla filtrerade partier" 15 \
  {Spara alla filterade partier till en textfil}
menuText W ToolsExpFilterPGN "Exportera till PGN..." 15 \
  {Spara alla filterade partier till en PGN-fil}
menuText W ToolsExpFilterHTML "Exportera till HTML..." 15 \
  {Spara alla filterade partier till en HTML-fil}
menuText W ToolsExpFilterHTMLJS "Exportera filtrerade till HTML och JavaScript-fil..." 17 {Spara alla filtrerade partier till en HTML och JavaScript-fil}  
menuText W ToolsExpFilterRTF "Exportera filter till RTF-fil..." 17 \
  {Skriv alla filtrerade spel till en RTF-fil som bevarar kommentarsformateringen}
menuText W ToolsExpFilterCB "Exportera filter till ChessBase..." 17 \
  {Skriv alla filtrerade spel till en ny ChessBase-databas}
menuText W ToolsImportOne "Importera ett parti i PGN-format..." 0 \
  {Importera ett parti i PGN-format}
menuText W ToolsImportFile "Importera flera partier i PGN-format..." 16 \
  {Importera flera partier i PGN-format från en fil}
menuText W ToolsImportExportFolder "Importera/exportera en mapp med databaser..." 0 \
  {Förvandla varje PGN- och ChessBase-fil i en mapp till en Scid-databas, eller varje Scid-databas till en ChessBase-fil}
menuText W DbImportLumbra "Importera Lumbra Gigabase" 7 {Importera Lumbras Gigabase till en ny eller öppen databas och hoppa över spel som den redan har}
menuText W DbImportAjedrezCorr "Importera Ajedrez-korrespondens" 8 {Ladda ner Ajedrez Data-korrespondensspelen till en ny eller öppen databas och hoppa över spel som redan har}
menuText W DbImportAjedrezOTB "Importera Ajedrez OTB" 16 {Ladda ner Ajedrez Data över brädspelen till en ny eller öppen databas och hoppa över spel som redan har}
menuText W DbImportMillionBase "Importera MillionBase" 7 {Ladda ner MillionBase 3.45 till en ny eller öppen databas och hoppa över spel som den redan har}
menuText W ToolsDownloadManager "Download Manager..." 0 {Ladda ner motorer, molnmotorer, databaser och studier}
menuText W FileImportRTF "Importera RTF-spel..." 0 \
  {Importera ett spel från en RTF-fil skapad av scidCommunity}
menuText W ToolsStartEngine1 "Starta schackmotor 1" 0  {Starta schackmotor 1}
menuText W ToolsStartEngine2 "Starta schackmotor 2" 0  {Starta schackmotor 2}
menuText W ToolsCaptureBoard "Spara aktuellt schackbräde..." 0  {Spara det aktuella schackbrädet som en bild.}

# Play menu
menuText W Play "Spela" 0
menuText W LichessPuzzles "Lichess pussel" 0 {Lös Lichess-pussel interaktivt}
menuText W Woodpecker "Hackspettmetod" 0 {Träna taktik i cykler: samma set, snabbare varje gång}

# --- Correspondence Chess
menuText W CCResign "Ge upp" 0 {Ge upp (inte via eMail)}
menuText W CCClaimDraw "Hävda Remi" 0 {Skicka drag och hävda Remi (inte via eMail)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText W Options "Alternativ" 2
menuText W OptionsBoardGraphics "Rutor..." 0 {Välj texturer för rutor}
translate W OptionsBGW {Välj textur för rutor}
translate W OptionsBoardGraphicsText {Välj grafikfiler för vita och svarta rutor:}
menuText W OptionsBoardNames "Spelarnamn..." 0 {Redigera spelares namn}
menuText W OptionsExport "Export" 0 {Ändra exportalternativ}
menuText W OptionsExportPGNText "PGN-filtext" 0
menuText W OptionsExportHTMLText "HTML-filtext" 0
menuText W OptionsFonts "Typsnitt" 0 {Ändra typsnitt}
menuText W OptionsFontsRegular "Normal" 0 {Ändra det normala typsnittet}
menuText W OptionsFontsMenu "Menu" 0 {Ändra menytypsnittet}
menuText W OptionsFontsSmall "Liten" 0 {Ändra det lilla typsnittet}
menuText W OptionsFontsTiny "Tiny" 0 {Change the tiny font}
menuText W OptionsFontsFixed "Fixerad" 0 {Ändra det fixerade typsnittet}
menuText W OptionsGInfo "Partiinformation" 0 {Alternativ för partiinformation}
menuText W OptionsLanguage "Språk" 0 {Välj språk}
menuText W OptionsMovesTranslatePieces "Översätt pjäser" 0 {Översätt första bokstaven för pjäser}
menuText W OptionsMovesHighlightLastMove "Visa Rutor" 0 {Markera senaste draget}
menuText W OptionsMovesHighlightLastMoveDisplay "Visa" 0 {Visa senaste markerade draget}
menuText W OptionsMovesHighlightLastMoveWidth "Bredd" 0 {Tjockhet på rad}
menuText W OptionsMovesHighlightLastMoveColor "Färg" 0 {Färg på rad}
menuText W OptionsMovesHighlightLastMoveArrow "Visa pil" 0 {Visa pil med markering}
menuText W OptionsMovesHighlightLastMoveNag "Visa kommentarsymboler" 0
menuText W OptionsMovesHighlightLastMoveEval "Visa utvärderingssymboler" 0
menuText W OptionsMoves "Drag" 0 {Alternativ för dragangivelse}
menuText W OptionsGamelist "Spellista" 0 {Alternativ för spellistan}
menuText W OptionsMovesAnimate "Fördröjning vid manuellt spel" 1 \
  {Ange tid mellan varje drag när dragen görs automatiskt}
menuText W OptionsMovesDelay "Fördröjning vid automatspel..." 1 \
  {Ange fördröjning mellan dragen när datorn spelar själv}
menuText W OptionsMovesCoord "Koordinater" 0 \
  {Acceptera koordinater ("g1f3") vid dragangivelse}
menuText W OptionsMovesSuggest "Visa föreslagna drag" 0 \
  {Visa/ Dölj föreslagna drag}
menuText W OptionsShowVarPopup "Visa Variantfönster" 0 {Starta/Avsluta visningen av ett Variantfönster}  
menuText W OptionsRepetitionAlert "Upprepningsvarningar" 0 {Hur man tillkännager en upprepad position}
menuText W OptionsRepetitionOff "Av" 0 {Meddela inte upprepningar}
menuText W OptionsRepetitionBanner "Baner" 0 {Visa en icke-blockerande banner som bleknar av sig själv}
menuText W OptionsRepetitionDialog "Popup-dialog" 0 {Visa en modal dialogruta som måste avvisas}
translate W RepetitionTwice {2-faldig upprepning}
translate W RepetitionThreefold {Rita - Upprepning av 3 gånger}
menuText W OptionsMovesSpace "Lägg till mellanslag efter dragnummer" 0 {Lägg till mellanslag efter dragnummer}  
menuText W OptionsMovesEngineMoveNumbers "Flytta nummer i motorfönstret" 0 {Visa dragnummer på motorfönstrets linjer}
menuText W OptionsMovesLichess "Lichess/ChessBase-format för anteckningar" 0 {Använd formatet Lichess/ChessBase för fyrkantiga markörer och pilar}
menuText W OptionsMovesKey "Tangentkomplettering" 0 \
  {Starta/ stäng av dragkomplettering vid tangentinmatning}
menuText W OptionsMovesShowVarArrows "Visa pilar för variationer" 0 {Växlar på/av pilar som visar drag i variationer}
menuText W OptionsMovesShowEngineVariationArrows "Visa pilar för motorvariationer" 0 {Slå på/av-pilar som visar motorvariationslinjer i multiPV-läge}
menuText W OptionsMovesGlossOfDanger "Färgkodad Gloss of Danger" 0 {Slå på/av färgkodad glans av fara}
translate W OptionsGlistWheelRows {Rader per hjulskåra}
translate W OptionsMovesTreeDepth {Standard trädfönster Flytta djup}
translate W OptionsMovesEnginePvLength {Motorns PV-displaylängd}
translate W OptionsMovesEngineHistory {Visa sökhistorik för motorer}
menuText W OptionsNumbers "Talformat" 3 {Välj hur tal visas}
menuText W OptionsTheme "Tema" 0 {Ändra utseende på gränssnitt}
menuText W OptionsWindows "Fönster" 1 {Fönsteralternativ}
menuText W OptionsSounds "Ljud" 2 {Konfigurera ljud för att annonsera drag}
menuText W OptionsResources "Resurser..." 0 {Välj resursfiler och mappar}
menuText W OptionsWindowsDock "Dockningsfönster" 0 {Dockningsfönster}
menuText W OptionsQuickFindBar "Visa snabbsökningsfältet" 5 {Visa eller dölj snabbsökningsfältet högst upp i huvudfönstret}
menuText W OptionsWindowsSaveLayout "Spara layout" 0 {Sparar layout}
menuText W OptionsWindowsRestoreLayout "Återställ layout" 0 {Återställer layout}
menuText W OptionsResetGeometry "Återställ fönstergeometri" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText W OptionsLayoutDefault "1 (standard)" 0
menuText W OptionsWindowsShowGameInfo "Visa partiinformation" 0 {Visar partiinformation}
menuText W OptionsWindowsAutoLoadLayout "Automatiskt öppna första layouten" 0 {Öppnar automatiskt första layouten vid uppstart}
menuText W OptionsECO "Ladda ECO fil" 7 {Ladda ECO-klassificeringen vid start}
menuText W OptionsSpell "Ladda Rättstavningsfil" 7 \
  {Ladda rättstavningsfilen vid start}
menuText W OptionsTable "Katalog för slutspelsdatabaser" 0 \
  {Välj en fil som innehåller en slutspelsdatabas; alla övriga filer i samma katalog kommer att användas}
menuText W OptionsRecent "Senast använda filer..." 16 \
  {Ãndra antalet senast använda filer som visas i Arkivmenyn} 
menuText W OptionsBooksDir "Öppningsbokskatalog" 0 {Anger Öppningsbokskatalogen}
menuText W OptionsTacticsBasesDir "Taktikbaskatalog" 0 {Anger Taktikbaskatalog (för träning)}
menuText W OptionsPhotosDir "Fotokatalog" 0 {Ställer in fotobaskatalogen}
menuText W OptionsThemeDir "Temafil:"  0 {Ladda en GUI-temapaketfil}
translate W OptionsThemeOmarchy {Följ temat Omarchy}
menuText W OptionsSave "Spara alternativ" 7 \
  "Spara alla alternativ till en inställningsfil"
menuText W OptionsAutoSave "Autospara vid avslut" 1 \
  {Spara alla alternativ när du avslutar Scid}

# Help menu:
menuText W Help "Hjälp" 0
menuText W HelpContents "Innehåll" 0 {Visa innehåll} 
menuText W HelpIndex "Index" 0 {Hjälpsystemets indexsida}
menuText W HelpGuide "Snabbguide" 0 {Visa snabbguiden}
menuText W HelpHints "Tips" 0 {Visa tips}
menuText W HelpContact "Kontaktinformation" 0 {Visa kontaktinformation}
menuText W HelpTip "Dagens tips" 0 {Användbara Scid tips}
menuText W HelpStartup "Startfönster" 5 {Visa startfönstret}
menuText W HelpAbout "Om scidCommunity" 0 {Information om scidCommunity}
menuText W UpdateCheck "Sök efter uppdateringar" 0 {Sök efter en ny version av scidCommunity}
translate W UpdateChecking "Söker efter uppdateringar..."
translate W UpdateUpToDate "Du kör den senaste versionen av scidCommunity (%s)."
translate W UpdateAvailable "En ny version av scidCommunity är tillgänglig: %s\n\nDu kör för närvarande %s."
translate W UpdateDownloadInstall "Ladda ner och installera"
translate W UpdateViewRelease "Se versionskommentarer"
translate W UpdateNotNow "Inte nu"
translate W UpdateCheckFailed "scidCommunity kunde inte söka efter uppdateringar. Kontrollera din internetanslutning och försök igen."
translate W UpdateInstallConfirm "scidCommunity %s kommer att laddas ner och installeras.\n\nscidCommunity stängs när nedladdningen är klar och kör sedan installationsprogrammet."
translate W UpdateDownloading "Laddar ner scidCommunity %s..."
translate W UpdateDownloaded "Laddade ned %s"
translate W UpdateDownloadFailed "Det gick inte att ladda ner uppdateringen. Försök igen senare."

# Toolbar tooltips:
menuText W RotateBoard "Vrid brädet" 0 {Vrid brädet}

# Game info box popup menu:
menuText W GInfoHideNext "Dölj nästa drag" 0
menuText W GInfoMaterial "Visa materialvärden" 0
menuText W GInfoFEN "Visa FEN" 5
menuText W GInfoMarks "Visa färgade fält och pilar" 22 
menuText W GInfoWrap "Radbrytning" 0
menuText W GInfoFullComment "Visa fullständiga kommentarer" 18
menuText W GInfoPhotos "Visa bilder" 5 ;
menuText W GInfoTBNothing "Slutspelsdatabaser: inget" 20
menuText W GInfoTBResult "Slutspelsdatabaser: endast resultat" 28
menuText W GInfoTBAll "Slutspelsdatabaser: resultat och bästa drag" 33
menuText W GInfoDelete "Återta/Radera detta parti" 0
menuText W GInfoMark "(Av-)Markera detta parti" 5
menuText W GInfoInformant "Konfigurera Informant-parametrar" 0

# General buttons:
translate W QuickFindShortcutHint {Ctrl+K}
translate W QuickFindCatAll {Alla}
translate W QuickFindCatCmd {Kommandon}
translate W QuickFindCatWin {Windows}
translate W QuickFindCatDb {Databaser}
translate W QuickFindCatChess {Spel & ECO}
translate W QuickFindCatPlay {Lek & motorer}
translate W QuickFindCatPref {Inställningar}
translate W QuickFindCatHelp {Hjälp}
translate W QuickFindSecCmd {Kommandon och menyer}
translate W QuickFindSecWin {Fönster och rutor}
translate W QuickFindSecDb {Databaser, filer och bokmärken}
translate W QuickFindSecChess {Spel, spelare och öppningar (ECO)}
translate W QuickFindSecPlay {Motorer, lek & träning}
translate W QuickFindSecPref {Inställningar}
translate W QuickFindSecHelp {Hjälp}
translate W QuickFindPrefixCmd {> Kommandon}
translate W QuickFindPrefixWin {vinna: Windows}
translate W QuickFindPrefixDb {db: Databaser}
translate W QuickFindPrefixEco {eco: Öppningar}
translate W QuickFindPrefixPlayer {spelare: Spelare}
translate W QuickFindPrefixGame {spel: Spel}
translate W QuickFindPrefixEng {sv: Motorer}
translate W QuickFindPrefixPref {pref: Inställningar}
translate W QuickFindPrefixHelp {? Hjälp}
translate W QuickFindViewList {Lista}
translate W QuickFindViewGrid {Rutnät}
translate W QuickFindShowMore {Visa mer (+%d)}
translate W QuickFindShowLess {Visa mindre}
translate W QuickFindSuggested {Föreslog}
translate W QuickFindScopedPrefixes {Avgränsade prefix}
translate W QuickFindRecentSearches {Senaste sökningar}
translate W QuickFindClearHistory {Rensa}
translate W QuickFindNoHistory {Inga senaste sökningar}
translate W QuickFindNoResults {Inga matchande föremål}
translate W QuickFindCountAll {%d resultat}
translate W QuickFindCountTop {Topp %d av %d}
translate W QuickFindEmptyHint {Inga matchningar hittades. Försök med ett annat sökord eller byt kategori.}
translate W QuickFindFooterHint {↑↓ Navigera · Enter Öppna · Flikfilter · Esc Stäng}
translate W QuickFindBadgeOpen {Öppna}
translate W QuickFindFocusWindow {Fokusera eller visa}
translate W QuickFindOpenWindow {Öppna fönstret}
translate W QuickFindActive {Aktiv}
translate W QuickFindSearchGamesFmt {Sök efter spel i aktuell databas: %s}
translate W QuickFindSearchGamesSub {Filtrera aktuell databas och öppna spellistan}
translate W QuickFindUciEngine {UCI Engine · Starta analys}
translate W QuickFindReasonPlayMode {Spelläge}
translate W QuickFindReasonNotRunning {Springer inte}
translate W QuickFindReasonClipbase {Clipbase}
translate W QuickFindReasonReadOnly {Skrivskyddad}
translate W QuickFindReasonNoGame {Inget spel laddat}
translate W QuickFindReasonEmptyDb {Tom databas}
translate W QuickFindReasonUnavailable {Inte tillgänglig}

translate W LichessOpenExplore {Lichess OpenExplore}
translate W LichessTitle {Lichess öppnar Explorer}
translate W LichessApiTokenReq {Lichess API-token (krävs):}
translate W LichessDatabase {Databas:}
translate W LichessMasters {Mästare}
translate W LichessGames {Lichess spel}
translate W LichessPlayer {Spelare}
translate W LichessNumMoves {Antal drag:}
translate W LichessTopGames {Toppspel:}
translate W LichessRecentGames {Senaste spel:}
translate W LichessSinceYear {Sedan år:}
translate W LichessUntilYear {Till år:}
translate W LichessSinceMonth {Sedan (ÅÅÅÅ-MM):}
translate W LichessUntilMonth {Till (ÅÅÅÅ-MM):}
translate W LichessTimeControls {Tidskontroller}
translate W LichessRatingGroups {Betygsgrupper}
translate W LichessPlayerName {Spelarens användarnamn:}
translate W LichessPlayerColor {Spelarfärg:}
translate W LichessWhite {Vit}
translate W LichessBlack {Svart}
translate W LichessGameModes {Spellägen}
translate W LichessRated {Betygsatt}
translate W LichessCasual {Tillfällig}
translate W LichessTokenRequired {En Lichess API-token krävs.\n\nFrån och med mars 2026 kräver Lichess en API-token för att komma åt Opening Explorer. Ange din token i fältet "Lichess API Token" ovan.\n\nDu kan skapa en token på: https://lichess.org/account/oauth/token}
translate W LichessPlayerRequired {Ange ett Lichess-användarnamn för spelardatabasen.}
translate W LichessQuerying {Frågar Lichess Öppnar Explorer...}
translate W LichessFailedQuery {Det gick inte att fråga Lichess Opening Explorer:\n%s}
translate W LichessPositionNotFound {Position hittades inte i %s databasen.\n\nAPI:et returnerade:\n%s}
translate W LichessResultsTitle {Lichess öppnar Explorer - %s databas}
translate W LichessSummaryInfo {Totalt: %s spel |  Vita vinster: %s (%s%%) |  Remi: %s (%s%%) |  Svarta vinster: %s (%s%%)}
translate W LichessNoGamesFound {Inga spel hittades för denna position.}
translate W LichessMoves {Drag:}
translate W LichessColMove {Flytta}
translate W LichessColWhite {Vit}
translate W LichessColDraws {Remi}
translate W LichessColBlack {Svart}
translate W LichessColTotal {Total}
translate W LichessColWinPct {Vinster%}
translate W LichessColAvgRating {Genomsnittligt betyg}
translate W LichessColECO {ECO}
translate W LichessColOpening {Öppning}
translate W LichessTopGamesTitle {Toppspel:}
translate W LichessRecentGamesTitle {Senaste spelen:}
translate W LichessColWinner {Vinnare}
translate W LichessColWhiteRating {W.Rating}
translate W LichessColBlackRating {B. Betyg}
translate W LichessColDate {Datum}
translate W LichessLoadGameConfirm {Ladda spelet %s vs %s (ID: %s) i klippbasen?}
translate W LichessLoadGameTitle {Ladda spel}
translate W LichessFetchGameFailed {Det gick inte att hämta spelet %s:\n%s}
translate W LichessGameNotFound {Spelet %s hittades inte på Lichess.}
translate W LichessImportFailed {Det gick inte att importera spel:\n%s}
translate W LichessGameLoaded {Spelet laddades in i clipbase.}

# Lichess Puzzles
translate W LichessPuzzlesTitle {Lichess pussel}
translate W LichessPuzzlesDailyTitle {Dagligt pussel}
translate W LichessPuzzlesQuerying {Frågar Lichess-pussel...}
translate W LichessPuzzlesFailed {Det gick inte att fråga Lichess-pussel:\n%s}
translate W LichessPuzzlesParseError {Det gick inte att analysera pusseldata}
translate W LichessPuzzlesLoadError {Det gick inte att ladda pusselpositionen}
translate W LichessPuzzlesSolve {Din tur! Hitta det bästa draget.}
translate W LichessPuzzlesCorrect {Bra drag!}
translate W LichessPuzzlesWrong {Det är inte flytten – prova något annat.}
translate W LichessPuzzlesBestMove {Bästa draget!  Fortsätta...}
translate W LichessPuzzlesSolved {Pussel löst! Grattis!}
translate W LichessPuzzlesPlaying {Löser pussel...}
translate W LichessPuzzlesStop {Stopp}
translate W LichessPuzzlesNew {Nytt pussel}
translate W LichessPuzzlesHint {Få ett tips}
translate W LichessPuzzlesViewSolution {Visa lösning}
translate W LichessPuzzlesHintMsg {Titta på stycket på %s.}
translate W LichessPuzzlesSolutionMsg {Lösning:\n%s}
translate W LichessPuzzlesDifficulty {Svårighet:}
translate W LichessPuzzlesDiffEasiest {Lättast}
translate W LichessPuzzlesDiffEasier {Lättare}
translate W LichessPuzzlesDiffNormal {Normal}
translate W LichessPuzzlesDiffHarder {Svårare}
translate W LichessPuzzlesDiffHardest {Svårast}
translate W LichessPuzzlesColor {Spela som:}
translate W LichessPuzzlesNextColor {Nästa pusselfärg:}
translate W LichessPuzzlesSideToMove {Sidan att flytta}
translate W LichessPuzzlesSolvedTitle {Pussel löst!}
translate W LichessPuzzlesTheme {Tema:}
translate W LichessPuzzlesMix {Hälsosam mix}
translate W LichessPuzzlesId {Pussel ID}
translate W LichessPuzzlesPlays {Spelar}
translate W LichessPuzzlesThemes {teman}
translate W LichessPuzzlesPerf {Typ}
translate W LichessPuzzlesClock {Klocka}
translate W LichessPuzzlesRated {Betygsatt}
translate W LichessPuzzlesGame {Spel}
translate W LichessPuzzlesNoNew {Inga nya pussel hittades för dessa inställningar.\n\nFörsök att ändra tema, svårighetsgrad eller pusselfärg.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate W ObuilderTitle {Öppna Builder}
translate W ObuilderIntro {Lägger till det öppna spelet, från styrelsepositionen, de väsentliga linjerna att studera. En databas med spel ger dragen: dina är de starka spelare väljer, motståndarens de du sannolikt kommer att möta. Motorutvärderingarna av Lichess molnet kontrollerar dem och bedömer var varje rad slutar. Dragen redan i spelet stannar.}
translate W ObuilderRepertoire {Repertoar}
translate W ObuilderLevel {Rapportering}
translate W ObuilderLevelTip {Hur många av motståndarens svar filen täcker. Den väljer inte dina drag: Dina motståndares genomsnittliga Elo och stilen gör det. Snabb förberedelse: några rader att titta över innan ett spel. Klubb: svaren träffades oftast. Turnering: en fil att studera och spela från. Encyklopedisk: de sällsynta svaren också. Varje val fyller i de avancerade fälten.}
translate W ObuilderLevelDesc_quick {Bara huvudsvaren, att se över innan ett spel: upp till %s rader, %s rör sig djupt}
translate W ObuilderLevelDesc_club {Svaren du kommer att möta oftast: upp till %s rader, %s rör sig djupt}
translate W ObuilderLevelDesc_tournament {Också de mindre vanliga svaren, så att få motståndare kan överraska dig: upp till %s rader, flyttar %s djupt}
translate W ObuilderLevelDesc_encyclopedic {Nästan allt som spelas, sällsynta svar också: upp till %s rader, %s rör sig djupt}
translate W ObuilderLevel_quick {Snabb förberedelse}
translate W ObuilderLevel_club {Klubb}
translate W ObuilderLevel_tournament {Turnering}
translate W ObuilderLevel_encyclopedic {Encyklopedisk}
translate W ObuilderCustom {Beställnings}
translate W ObuilderOppElo {Dina motståndares genomsnittliga Elo}
translate W ObuilderOppEloHelp {Kommer du att möta starkare spelare också? Höj täckningen, inte Elo.}
translate W ObuilderOppEloTip {Det genomsnittliga betyget av motståndarna du förväntar dig: för en händelse, den händelsens; annars det hos motståndarna från ditt förra år. Det avgör båda sidor. Deras svar vägs på de senaste spelen av motståndare inom 200 poäng från det; ju färre dessa är, desto mer räknas hela databasen. Dina drag är de som väljs av spelare med minst detta betyg (från 2400 upp: av minst 2400, däröver är spelen för få). Filen håller också emot starkare motståndare: de lämnar den mer sällan än genomsnittliga. 0 = varje motståndare.}
translate W ObuilderStyle {Stil på dina rörelser}
translate W ObuilderStyle_main {Huvudlinjer}
translate W ObuilderStyleDesc_main {De drag starka spelare spelar mest}
translate W ObuilderStyleTip_main {Vid vart och ett av dina drag, det som spelas oftast i de spel där din sida är bedömd som minst dina motståndares Elo (Avancerat: Minimum Elo för mina drag).}
translate W ObuilderStyle_trending {Trendigt}
translate W ObuilderStyleDesc_trending {Vilka starka spelare väljer mest de senaste åren}
translate W ObuilderStyleTip_trending {Flytten med högst andel bland de senaste årens starka spelare (Avancerat: Senaste åren).}
translate W ObuilderStyle_sidelines {Sidolinjer}
translate W ObuilderStyleDesc_sidelines {Mindre spelade men ljuddrag: de överraskar motståndaren}
translate W ObuilderStyleTip_sidelines {Ett drag med 2-15 % av spelen som är minst lika bra som huvuddraget: av molnutvärderingen (inom 0,3 av de bästa) när det finns en, annars en green eller ! /!? bokdrag, annars en poäng korrigerad för antalet matcher och en prestation lika hög.}
translate W ObuilderStyle_sharp {Skarp}
translate W ObuilderStyleDesc_sharp {Komplexa positioner och avgörande resultat}
translate W ObuilderStyleTip_sharp {Få oavgjorda och en poäng på minst 45 %; kungar kastade på motsatta vingar räknas till dess fördel.}
translate W ObuilderStyle_gambits {Gambits}
translate W ObuilderStyleDesc_gambits {Material ges för initiativ och utveckling}
translate W ObuilderStyleTip_gambits {Längs den mest spelade fortsättningen är din sida åtminstone en bonde nere inom några halva drag; den måste fortfarande få minst 42 % och, med molnutvärderingen, inte vara sämre än cirka -0,7.}
translate W ObuilderStyle_solid {Fast}
translate W ObuilderStyleDesc_solid {Tysta positioner, byten och liten risk}
translate W ObuilderStyleTip_solid {Många drag, en poäng på minst 48 % och pjäser utbytta inom några halva drag.}
translate W ObuilderStyleFallback {I positionerna %s hittade stilen inget drag: Huvudlinjer användes där.}
translate W ObuilderSources {Källor}
translate W ObuilderDatabase {Referensdatabas}
translate W ObuilderDatabaseTip {Spelen statistiken kommer från. Databasen för ett öppet trädfönster väljs först.}
translate W ObuilderDatabaseHelp {Viktigt: varje drag och procent kommer från dess spel. Ju större och nyare, desto bättre.}
translate W ObuilderBook {Boka}
translate W ObuilderBookTip {En OpenBook Rich (.obr) bok bedömer dragen: röd och ? /?! sådana väljs aldrig, gröna och ! /!? sådana räknas som ljud för Sidelines. Vilken bok som helst, även Polyglot (.bin), ger ditt sista drag på en rad där databasen inte har några spel.}
translate W ObuilderNoBook {Ingen bok}
translate W ObuilderOtherBook {Andra...}
translate W ObuilderNoBookHint {Spelen och molnutvärderingen avgör ensamma. Best är en ChessBase .ctg-bok, som markerar bra och dåliga drag (Verktyg: Konvertera CTG till OBR); utan en kommer Elo2400.bin med programmet.}
translate W ObuilderObrHint {De drag den markerar som dåliga väljs aldrig ut, de som den markerar lika bra räknas som sunda sidlinjer.}
translate W ObuilderBinHint {Avslutar en rad där databasen inte har några spel: Elo2400.bin med vad spelare över 2400 valde. Bäst är en ChessBase .ctg-bok, som också markerar bra och dåliga drag: Verktyg: Konvertera CTG till OBR.}
translate W ObuilderBookMove {boka}
translate W ObuilderCloudEval {Lichess molnutvärdering}
translate W ObuilderCloudEvalHelp {En motors åsikt om Sidelines, Gambits och slutet av varje rad. Positionerna (FEN) skickas till lichess.org.}
translate W ObuilderCloudEvalTip {Gratis och utan konto. Används för kvaliteten på Sidelines och Gambits, en utvärderingssymbol i slutet av varje rad, och ditt sista drag där databasen inte har några spel. Djupa positioner saknas ofta; utan nätverk byggs filen ändå.}
translate W ObuilderEvalDown {Lichess svarade inte: filen byggdes utan molnutvärderingen.}
translate W ObuilderEvalMove {molnutvärdering}
translate W ObuilderReplyStats {Skriv hur ofta varje svar spelas}
translate W ObuilderReplyStatsHelp {Endast när motståndaren har mer än ett svar, till exempel: 3.Bc4 {Nf6 52%, Bc5 43% (52919 matcher)}}
translate W ObuilderReplyStatsTip {En kommentar före svaren berättar med en blick hur ofta var och en spelas. Siffrorna är de för hela databasen på dagen för byggandet, som i trädfönstret; ordningsföljden är radernas, först svaren mest troligt idag från dina motståndare (se deras Elo): en som har passerat ett svar som spelat mer tidigare säger "nyligen före" det. Stäng av den för en renare notation, till exempel om filen ska hamna i en mask.}
translate W ObuilderAdvanced {Avancerad}
translate W ObuilderOpt_pCutoff {Sannolikhetströskel}
translate W ObuilderOptHelp_pCutoff {En motståndares svar inkluderas endast om åtminstone denna andel av spelen från startpositionen når den. Lägre = större fil.}
translate W ObuilderOptTip_pCutoff {Aktien räknar bara motståndarens val: dina egna drag minskar den inte. Quick prep värde ger några korta rader, Tournament är en turneringsspelares fil.}
translate W ObuilderOpt_minGames {Minsta spel}
translate W ObuilderOptHelp_minGames {Ett svar spelat i färre matcher kommer inte in: för få för att skilja en vana från en slump.}
translate W ObuilderOptTip_minGames {Räknas i hela referensdatabasen. Det mest spelade svaret är undantaget: linjen fortsätter med det ner till minimispelen för dina drag.}
translate W ObuilderOpt_minGamesMine {Minsta spel för dina rörelser}
translate W ObuilderOptHelp_minGamesMine {Ett av dina drag är bara en kandidat om starka spelare har spelat det minst så många gånger. Med färre spel stannar en rad.}
translate W ObuilderOptTip_minGamesMine {Om inget drag når det bland de starka spelarnas spel, används alla spelen i databasen.}
translate W ObuilderOpt_maxPly {Maximalt djup}
translate W ObuilderOptHelp_maxPly {Halvrörelser bortom startpositionen.}
translate W ObuilderOptTip_maxPly {En linje som stannar på din tur får fortfarande ditt drag i slutet.}
translate W ObuilderOpt_maxLines {Max linjer}
translate W ObuilderOptHelp_maxLines {Ett tak för antalet rader: de mest sannolika hålls.}
translate W ObuilderOptTip_maxLines {Linjerna odlas från den mest sannolika positionen först, så kepsen skär de sällsynta var de än är.}
translate W ObuilderOpt_maxReplies {Svar per position}
translate W ObuilderOptHelp_maxReplies {Hur många motståndare som högst svarar för varje position.}
translate W ObuilderOptTip_maxReplies {De mest spelade svaren kommer först.}
translate W ObuilderOpt_myAlternatives {Dina alternativ}
translate W ObuilderOptHelp_myAlternatives {Andra val för din sida, bredvid ditt huvuddrag.}
translate W ObuilderOptTip_myAlternatives {0 = endast ett drag. Ett alternativ börjar med dess sannolikhet multiplicerat med vikten nedan, så dess linjer är kortare.}
translate W ObuilderOpt_altFactor {Alternativens vikt}
translate W ObuilderOptHelp_altFactor {Mellan 0 och 1: ju lägre, desto kortare rader för dina andra val.}
translate W ObuilderOptTip_altFactor {Ett alternativs sannolikhet är positionens sannolikhet gånger denna vikt.}
translate W ObuilderOpt_theoryElo {Minsta Elo för mina rörelser}
translate W ObuilderOptHelp_theoryElo {Dina drag väljs från spel av spelare som har fått minst detta betyg. 0 = dina motståndares Elo.}
translate W ObuilderOptTip_theoryElo {Med 0 följer den dina motståndares genomsnittliga Elo, upp till 2400. Skriv ett nummer för att lära dig av starkare spelare än de du möter.}
translate W ObuilderOpt_trendYears {Senaste åren}
translate W ObuilderOptHelp_trendYears {Hur många de senaste åren räknas som aktuella, för motståndarens svar och för trendstilen.}
translate W ObuilderOptTip_trendYears {Räknat tillbaka från innevarande år. Modet förändras: ett svar som var vanligt för tjugo år sedan kan knappast nås idag.}
translate W ObuilderOpt_modelGames {Modellspel}
translate W ObuilderOptHelp_modelGames {Avslutar varje rad med ett spel att lära av, vunnet vid din sida (en oavgjord vinst där ingen vinst är värd mycket).}
translate W ObuilderOptTip_modelGames {Att föredra är starka spelare, framför allt på din sida och mot en motståndare som inte är mycket svagare, och de senaste åren. Ett förlorat spel visas aldrig.}
translate W ObuilderOpt_extendMain {Fortsätt linjer}
translate W ObuilderOptHelp_extendMain {Under tröskeln fortsätter en rad med det mest spelade svaret istället för att stanna.}
translate W ObuilderOpt_extendFloor {Hur långt linjerna fortsätter}
translate W ObuilderOptHelp_extendFloor {En linje fortsätter under tröskeln medan dess sannolikhet är åtminstone denna andel av tröskeln.}
translate W ObuilderOptTip_extendFloor {Sällsynta linjer börjar närmare det och slutar tidigare än de viktigaste. Högre = kortare linjer; 0 = upp till maximalt djup.}
translate W ObuilderOptTip_extendMain {Tröskeln avgör sedan var filen förgrenas; linjerna fortsätter ett tag, ju mer desto mer sannolika är de.}
translate W ObuilderCriticals {Lägg till sällsynta men farliga svar}
translate W ObuilderCriticalsHelp {Fångar, flyttar ditt naturliga svar hanterar inte, misstag att bestraffa: en kort rad, märkt "Knepigt" eller "Mistake"}
translate W ObuilderCriticalsTip {En fälla (vem som spelar den får högre betyg), ett svar där ditt naturliga svar misslyckas, ett svar med bara ett bra svar, eller ett misstag värt att straffa (en snabb, inte uppenbar vinst eller en skarp position). De två sista behöver molnutvärderingen.}
translate W ObuilderCritTrap {Knepigt: dess spelare får %s Elo över sitt betyg}
translate W ObuilderCritNatural {Knepigt: de naturliga %s poängen %s%%, %s %s%%}
translate W ObuilderCritOnly {Knepigt: endast %s håller}
translate W ObuilderCritError {Misstag: straffa den (%s)}
translate W ObuilderRareLevel {Sällsynt på din nivå: %s%% av de senaste spelen på %s-%s, %s%% av alla spel}
translate W ObuilderRareNow {Nu sällsynt: %s%% av de senaste spelen, %s%% av alla spel}
translate W ObuilderStyled {Stil: %s}
translate W ObuilderRefMain {Huvudlinjer: %s%%, %s spel}
translate W ObuilderRefBest {Motorns bästa: %s, %s före nästa drag på djupet %s}
translate W ObuilderRefOtb {Bäst över spelplanen: får %s%% mer än vad spelarnas betyg förutspår, jämfört med de andra dragen (%s spelen)}
translate W ObuilderBuild {Bygga}
translate W ObuilderSearching {Söker i databasen...}
translate W ObuilderProgress {Positioner: %s, rader: %s}
translate W ObuilderCancelled {Avbruten: ingenting har lagts till i spelet}
translate W ObuilderMoved {Brädan ändrades under bygget: ingenting lades till spelet}
translate W ObuilderSummary {Nu i spelet: %s linjer, %s drag, %s halva drag djupt}
translate W ObuilderFromStart {Från startpositionen}
translate W ObuilderGames {%s spel}
translate W ObuilderAhead {nyligen före %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate W WoodpeckerTitle {Hackspettmetod}
translate W WoodpeckerColName {Uppsättning}
translate W WoodpeckerColExercises {Övningar}
translate W WoodpeckerColCycle {Cykel}
translate W WoodpeckerColProgress {Denna cykel}
translate W WoodpeckerColLast {Sista sessionen}
translate W WoodpeckerColDays {dagar}
translate W WoodpeckerColTime {Lösningstid}
translate W WoodpeckerColResults {löst/misslyckat}
translate W WoodpeckerColPct {Göra}
translate W WoodpeckerColDate {Datum}
translate W WoodpeckerColDuration {Varaktighet}
translate W WoodpeckerColPoints {Poäng}
translate W WoodpeckerNew {Nytt set...}
translate W WoodpeckerOpenDatabase {Öppna pusseldatabas}
translate W WoodpeckerTrain {Tåg}
translate W WoodpeckerEvaluate {Utvärdera...}
translate W WoodpeckerStats {Statistik}
translate W WoodpeckerDelete {Radera}
translate W WoodpeckerContinue {Fortsätt (Enter)}
translate W WoodpeckerSessionOptions {Session}
translate W WoodpeckerAutoPause {Pausa efter varje övning}
translate W WoodpeckerNoIdlePause {Pausa inte när den är inaktiv (klockan fortsätter att gå)}
translate W WoodpeckerPausedAfter {Pausad efter träningen. Gå igenom lösningen och tryck sedan på Fortsätt (Enter).}
translate W WoodpeckerPause {Paus}
translate W WoodpeckerResume {Resume}
translate W WoodpeckerEnd {Avsluta sessionen}
translate W WoodpeckerNoSets {Inget set ännu: tryck på Ny uppsättning för att börja med pussel som ingår i Scid, för att ladda ner fler från Lichess, eller för att använda en PGN-bok.}
translate W WoodpeckerUnrated {%d av %d övningar har inga ! /!! poäng: utvärdera setet för att tjäna dessa bonusar (tidigare sessioner tas också om).}
translate W WoodpeckerCycleOver {Cykeln %d är klar. Vila tills %s, sedan startar nästa cykel, med halva dagarna.}
translate W WoodpeckerCycleLine {Cykel %d: %d/%d klar, %d dagar planerade, deadline %s.}
translate W WoodpeckerQuotaLine {Idag: %d av %d övningar.}
translate W WoodpeckerQuotaRaised {Du ligger lite efter: dagens mål är %d istället för %d.}
translate W WoodpeckerDeadlineMoved {Efter pausen flyttades deadline med %d dagar till %s; det dagliga målet är %d.}
translate W WoodpeckerOverStretch {Cykeln har nått dubbla sin planerade längd: deadline är %s och det dagliga målet är %d.}
translate W WoodpeckerDeleteAsk {Ta bort uppsättningen "%s" med dess databas och statistik?}
translate W WoodpeckerNewTitle {Nytt hackspettset}
translate W WoodpeckerName {Namn}
translate W WoodpeckerFromLichess {Pussel från Lichess}
translate W WoodpeckerFromPuzzles {Pussel som ingår i Scid (betygsatta Lichess pussel)}
translate W WoodpeckerAdvanced {Avancerad}
translate W WoodpeckerUseLichess {Få pussel från Lichess istället för de medföljande seten}
translate W WoodpeckerPicking {Att välja pussel...}
translate W WoodpeckerShortAsk {Endast %d av de %d pussel som efterfrågas finns kvar på din nivå bland de som ingår i Scid.

Ladda ner den andra %d från Lichess?

Nej: setet skapas med pussel som hittats.}
translate W WoodpeckerNoPuzzles {Inget pussel finns kvar för denna nivå, tema och sida.}
translate W WoodpeckerCount {Övningar}
translate W WoodpeckerDifficulty {Svårighet}
translate W WoodpeckerTheme {Tema}
translate W WoodpeckerThemeMix {Blandat (rekommenderas)}
translate W WoodpeckerColor {Sida}
translate W WoodpeckerColor_both {Både}
translate W WoodpeckerColor_white {Vit}
translate W WoodpeckerColor_black {Svart}
translate W WoodpeckerToken {Lichess token}
translate W WoodpeckerFromFile {PGN- eller Scid-databas (t.ex. en bok)}
translate W WoodpeckerFileHelp {Varje spel som startar från en uppställningsposition blir en övning: dess huvudlinje är lösningen, variationer ignoreras. Författarens! och!! hålls.}
translate W WoodpeckerDays1 {Första cykeln (dagar)}
translate W WoodpeckerRestDays {Vila mellan cyklerna (dagar)}
translate W WoodpeckerDaysHelp {Varje senare cykel får hälften av dagarna av den föregående: målet är att halvera lösningstiden varje cykel.}
translate W WoodpeckerLoad {Ungefär %d träningar per dag i %d dagar.}
translate W WoodpeckerLoadOneDay {Alla %d övningar på en dag.}
translate W WoodpeckerLoadLeft {Ungefär %d träningar om dagen under de återstående %d dagarna.}
translate W WoodpeckerCircle {Inre cirkel...}
translate W WoodpeckerCircleTitle {Inre cirkel}
translate W WoodpeckerCircleIntro {Inte tillräckligt med tid för hela uppsättningen? Behåll bara de första övningarna: de blir din cykel, att upprepa så ofta du vill, med de vanliga vilodagarna och statistiken. Ingenting raderas: de andra övningarna väntar tills du bestämmer dig för vad du ska göra med dem.}
translate W WoodpeckerCircleSize {Övningar i cirkeln}
translate W WoodpeckerCircleOf {av %d}
translate W WoodpeckerCircleDaysLeft {Dagar kvar av cykeln %d}
translate W WoodpeckerCircleDaysNext {Dagar för cykel %d}
translate W WoodpeckerCircleRest {De andra %d övningarna:}
translate W WoodpeckerCircleKeep {Håll dem låsta i denna uppsättning}
translate W WoodpeckerCircleMove {Flytta dem till en ny uppsättning nu}
translate W WoodpeckerCircleGive {Ge dem tillbaka till de medföljande pusslen}
translate W WoodpeckerCircleKeepHelp {Rekommenderad. De stannar i uppsättningen med sina ! och!! och lämnas utanför cyklerna. Öppna dem senare med Inner circle...: de kommer sedan efter cirkeln.}
translate W WoodpeckerCircleMoveHelp {De blir en egen uppsättning, tränade enligt sitt eget schema; denna uppsättning håller bara cirkeln.}
translate W WoodpeckerCircleGiveHelp {De lämnar denna uppsättning för gott, och en ny uppsättning kan rita dem igen. Din statistik över dem stannar.}
translate W WoodpeckerCircleOpenNow {Denna cykel avslutar cirkeln och fortsätter sedan med de %d öppnade övningarna. Varje senare cykel håller den ordningen: cirkeln först, sedan de andra.}
translate W WoodpeckerCircleOpenNext {Från cykel %d har varje cykel alla %d övningar: cirkeln först, sedan de öppnade.}
translate W WoodpeckerCircleNewName {Namnet på den nya uppsättningen}
translate W WoodpeckerCircleStart {Starta cirkeln}
translate W WoodpeckerCircleState {Detta set tränar en inre cirkel: de första %d övningarna. De andra %d är låsta. Vad ska hända med dem?}
translate W WoodpeckerCircleOpenHere {Öppna dem i denna uppsättning, efter cirkeln}
translate W WoodpeckerCircleOpenMove {Flytta dem till en ny uppsättning}
translate W WoodpeckerCircleOpenGive {Ge dem tillbaka till de medföljande pusslen}
translate W WoodpeckerCircleOpen {Öppna}
translate W WoodpeckerCircleGiveAsk {Ge %d övningar tillbaka till de inkluderade pusslen? De lämnar denna uppsättning för gott (din statistik stannar), och en ny uppsättning kan dra dem igen.}
translate W WoodpeckerCirclePart {%s, del 2}
translate W WoodpeckerCircleNote {Inre cirkel: du tränar de första %d övningarna; %d fler är låsta (Inre cirkel... för att öppna dem).}
translate W WoodpeckerCircleNone {Denna cykel har för få övningar för en inre cirkel.}
translate W WoodpeckerCircleMoved {%d övningar flyttade till den nya uppsättningen "%s".}
translate W WoodpeckerDanger {Riskzon}
translate W WoodpeckerReset {Återställ statistik...}
translate W WoodpeckerResetTitle {Återställ statistik}
translate W WoodpeckerResetAsk {Starta "%s" igen från cykel 1, som om det vore nytt?

Din statistik hittills (%d spelade övningar) arkiveras i setets mapp, tas inte bort: "Återställ statistik" tar tillbaka dem. Övningarna och deras ! och!! stanna som de är. En inre cirkel tas bort, så cykeln är hela uppsättningen igen.}
translate W WoodpeckerResetDo {Återställa}
translate W WoodpeckerRestore {Återställ statistik för %s...}
translate W WoodpeckerRestoreAsk {Ta tillbaka statistiken som lagts åt sidan om %s?}
translate W WoodpeckerRestoreSwap {De nuvarande (%d övningarna som spelas) läggs åt sidan på deras plats, så att du kan byta tillbaka.}
translate W WoodpeckerCreate {Skapa}
translate W WoodpeckerBadNumber {Inte ett giltigt nummer: %s}
translate W WoodpeckerNoDifficulty {Välj minst en svårighetsgrad och ett antal övningar.}
translate W WoodpeckerDownloading {Laddar ner pussel från Lichess...}
translate W WoodpeckerBuilding {Bygga uppsättningens databas...}
translate W WoodpeckerCreateFailed {Uppsättningen kunde inte skapas:
%s}
translate W WoodpeckerCreated {Set skapat: %d övningar.}
translate W WoodpeckerFewer {Lichess gav %d av de %d pussel som bad om.}
translate W WoodpeckerNoFile {Kan inte läsa %s}
translate W WoodpeckerSkipped {%d spel hoppades över (ingen uppställningsposition eller inga drag).}
translate W WoodpeckerMarksIncluded {Nyckeln rör sig! och!! är redan markerade, så du kan börja. Du kan fortfarande utvärdera setet med din egen motor från dess meny.}
translate W WoodpeckerEvalRecommended {Utvärdera det nu med recensionen? Rekommenderas starkt: det markerar nyckelrörelserna! och !!, som tjänar bonuspoäng. Det tar ungefär en sekund per övning och kan även göras senare.}
translate W WoodpeckerLevel_easiest {Enklast}
translate W WoodpeckerLevel_easier {Lättare}
translate W WoodpeckerLevel_normal {Normal}
translate W WoodpeckerLevel_harder {Hårdare}
translate W WoodpeckerLevel_hardest {Svårast}
translate W WoodpeckerEvalBusy {En utvärdering pågår redan.}
translate W WoodpeckerSomeAnnotated {Anteckningar finns redan på %d av %d övningar. Komplettera de andra med recensionen, eller skriva över allt med recensionen?}
translate W WoodpeckerComplete {Komplett med recensionen}
translate W WoodpeckerOverwrite {Skriv över med recensionen}
translate W WoodpeckerAllAnnotated {Alla %d övningarna är redan kommenterade, så granskningen är valfri. Skriva över författarens märken med recensionens?}
translate W WoodpeckerKeep {Behåll anteckningarna}
translate W WoodpeckerEvaluating {Utvärderar uppsättningen...}
translate W WoodpeckerEvalPhase_deep {Recension: leta efter lösningarna}
translate W WoodpeckerEvalPhase_shallow {Recension: vilka drag är uppenbara}
translate W WoodpeckerEvalPhase_write {Skriver märkena}
translate W WoodpeckerEvalDone {Utvärdering gjord: %d övningar; %d drag markerade ! och %d markerade !!, av %d flyttar för att hitta.}
translate W WoodpeckerNoEngine {Ingen UCI-motor är konfigurerad (Verktyg > Motorer).}
translate W WoodpeckerEvalAsk {Utvärdera %d övningar med denna motor:}
translate W WoodpeckerOtherMode {En annan träning eller ett spel är att använda brädan.}
translate W WoodpeckerDatabaseBusy {Setets databas kan inte läsas medan ett annat spel eller träning använder brädan. Avsluta det och försök sedan igen.}
translate W WoodpeckerDatabaseUnsaved {Uppsättningens databas har osparade ändringar. Spara eller släng dem innan du fortsätter.}
translate W WoodpeckerNoSlot {Ingen ledig databasplats för sessionen: stäng en databas och försök igen.
(%s)}
translate W WoodpeckerRestAsk {Vilodagarna slutar den %s. Starta cykeln %d ändå?}
translate W WoodpeckerUnratedShort {%d övningar utvärderas inte: där räknas bara raden.}
translate W WoodpeckerRes1 {löst}
translate W WoodpeckerRes2 {misslyckades}
translate W WoodpeckerPaceHead {Genomsnitt}
translate W WoodpeckerPacePer {per övning}
translate W WoodpeckerPaceTarget {mål %s s}
translate W WoodpeckerCardStreak {Strimma}
translate W WoodpeckerCardPoints {Poäng}
translate W WoodpeckerCardDeadline {Tidsfrist}
translate W WoodpeckerStreakSub {städa i rad}
translate W WoodpeckerPointsSub {av det möjliga}
translate W WoodpeckerDaysLeft {dagar kvar}
translate W WoodpeckerExercise {Övning %d av %d}
translate W WoodpeckerWhiteToMove {Vit att flytta}
translate W WoodpeckerBlackToMove {Svart att flytta}
translate W WoodpeckerYourMove {Ditt drag.}
translate W WoodpeckerSolved {Löst!}
translate W WoodpeckerFailed {Misslyckades.}
translate W WoodpeckerPoints {+%s / %s}
translate W WoodpeckerNoMarks {(ej utvärderad: nej! / !! bonus ännu)}
translate W WoodpeckerQuotaDone {Dagens mål nått! Fortsätt eller avsluta sessionen.}
translate W WoodpeckerSolutionShown {Gå igenom lösningen på tavlan eller på kortet och tryck sedan på Enter.}
translate W WoodpeckerPaused {Pausad.}
translate W WoodpeckerAutoPaused {Pausad: ingen rörelse på två minuter. Tiden borta räknas inte.}
translate W WoodpeckerSessionOver {Session över}
translate W WoodpeckerCycleComplete {Cykeln %d är klar!}
translate W WoodpeckerSumDate {Datum}
translate W WoodpeckerSumDuration {Varaktighet}
translate W WoodpeckerSumExercises {Övningar genomförda}
translate W WoodpeckerSumPoints {%s av %s poäng}
translate W WoodpeckerSumAvg {Genomsnitt per övning}
translate W WoodpeckerSumQuota {Dagens mål}
translate W WoodpeckerSumCompare {Mot föregående cykel: %d snabbare, %d långsammare, %d fel fixade, %d nya fel.}
translate W WoodpeckerSumReview {Att granska: övningar %s}
translate W WoodpeckerCyclesTitle {Cyklar}
translate W WoodpeckerSessionsTitle {Sessioner}
translate W WoodpeckerStatsNote {Poäng använder betygen för utvärdering %d. Tidigare sessioner räknas om med samma poäng, så cyklerna jämförs ganska bra.}
translate W WoodpeckerNoData {Ingen cykel ännu}
translate W WoodpeckerChartLegend {staplar: lösa tid streckad: mål (föregående cykel halverad)}
translate W WoodpeckerTagline {Lös samma uppsättning om och om igen, snabbare varje gång.}
translate W WoodpeckerExit {Lämna sessionen}
translate W WoodpeckerMore {Fler övningar}
translate W WoodpeckerToday {I dag}
translate W WoodpeckerCycleShort {Cykla %d}
translate W WoodpeckerDaysPlanned {%d dagar planerade}
translate W WoodpeckerExercisesShort {övningar}
translate W WoodpeckerDeadline {deadline %s}
translate W WoodpeckerHidden {Lösningen kommer att visas här.}
translate W WoodpeckerSumCycle {Cykel}
translate W WoodpeckerTokenSave {Spara och kontrollera}
translate W WoodpeckerTokenCreate {Skapa en token (scope puzzle:read)}
translate W WoodpeckerTokenOk {✓ Token fungerar: %s.}
translate W WoodpeckerTokenRating {Pusselbetyg %s.}
translate W WoodpeckerTokenNoScope {Denna token saknar pusslet:läs omfattning: skapa en med länken ovan.}
translate W WoodpeckerTokenInvalid {Lichess känner inte till denna token.}
translate W WoodpeckerTokenUnchecked {Token kunde inte kontrolleras (ingen anslutning?). Den kommer att användas som den är.}
translate W WoodpeckerTokenChecking {Kontrollerar token...}
translate W WoodpeckerTokenMissing {Ingen token? Det fungerar också, med pusselbetyget som anges ovan (Lichess profil, pussel). Nedladdningen går långsammare och pussel du redan löst på Lichess kan dyka upp; med en token går det snabbare.}
translate W WoodpeckerPreset_automatic {Automatisk (enklare)}
translate W WoodpeckerPreset_standard {Standard (rekommenderas)}
translate W WoodpeckerPreset_challenge {Utmaning}
translate W WoodpeckerPreset_tough {Tuff (för det mesta över din nivå)}
translate W WoodpeckerPreset_custom {Beställnings...}
translate W WoodpeckerPresetHelp_automatic {Mestadels enkel taktik, att se dem på en gång: bokens första mål.}
translate W WoodpeckerPresetHelp_standard {En fjärdedel lättare, mest runt din nivå, några svårare - andelen av bokens Lätt- och Mellanliggande avsnitt.}
translate W WoodpeckerPresetHelp_challenge {Runt och över din nivå, för starka spelare (som bokens avsnitt Avancerat).}
translate W WoodpeckerPresetHelp_tough {Mestadels långt över din nivå, för starka spelare som vill stretcha.}
translate W WoodpeckerPresetHelp_custom {Välj andelen för varje Lichess nivå själv.}
translate W WoodpeckerPresetRating {Nivåerna är relativa till ditt Lichess pusselbetyg (%s).}
translate W WoodpeckerPresetNoRating {Nivåerna är relativa till ditt Lichess pusselbetyg.}
translate W WoodpeckerRatingAsk {Ditt Lichess pusselbetyg}
translate W WoodpeckerBadRating {Ange ditt Lichess pusselbetyg (400-3200): det finns på din Lichess-profil, under Pussel.}
translate W WoodpeckerPresetStated {Nivåerna är relativa till det betyg du angett (%s).}
translate W WoodpeckerDataDir {Datamapp för hackspettmetod (tom: Scids egen)}
translate W WoodpeckerNoDataDir {Det går inte att hitta hackspettens datamapp:\n%s\n\nÄr enheten ansluten? Mappen ställs in i Alternativ > Resurser.}
translate W WoodpeckerDataDirMove {%d Hackspettuppsättningar finns i den tidigare datamappen:\n%s\n\nFlytta dem till den nya?\n%s\n\nNej: den nya mappen börjar tom och uppsättningarna stannar där de är.}
translate W WoodpeckerDataDirHasSets {Den nya datamappen innehåller redan %d uppsättningar (synkroniserad från en annan dator?):\n%s\n\nScid använder dessa. Uppsättningarna från föregående mapp stannar i:\n%s}

# Board screenshot
menuText W ToolsScreenshot "Styrelsens skärmdump" 0 \
  {Spara den aktuella brädpositionen som en PNG-bild}
translate W ScreenshotTitle {Styrelsens skärmdump}
translate W ScreenshotFileType {PNG-bilder}
translate W ScreenshotOverwrite {En fil med det namnet finns redan. Vill du skriva över det?}
translate W ScreenshotError {Det gick inte att spara skärmdumpen.}
translate W ScreenshotSaved {Styrelsens skärmdump sparad:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText W ToolsPublishLichessStudy "Publicera aktuellt spel till Lichess Study..." 0 \
  {Publicera det aktuella spelet som ett nytt kapitel i en av dina Lichess studier}
translate W LichessStudyTitle {Publicera till Lichess studie}
translate W LichessStudyToPublish {För att publicera: %s (ett kapitel per spel)}
translate W LichessStudyToken {Lichess token:}
translate W LichessStudyCreateToken {Skapa en token (omfång study:read och study:write)}
translate W LichessStudySearch {Sök studie:}
translate W LichessStudyChapterSettings {Kapitelinställningar}
translate W LichessStudyOrientation {Orientering:}
translate W LichessStudyOrientationAuto {Automatisk}
translate W LichessStudyAnalysisMode {Analysläge:}
translate W LichessStudyModeNormal {Normal analys}
translate W LichessStudyModeConceal {Dölj nästa drag}
translate W LichessStudyModePractice {Träna med dator}
translate W LichessStudyModeGamebook {Interaktiv lektion}
translate W LichessStudyCreateNew {Eller skapa en ny studie}
translate W LichessStudyName {Namn:}
translate W LichessStudyVisibility {Synlighet:}
translate W LichessStudyVisPrivate {Privat}
translate W LichessStudyVisUnlisted {Onoterat}
translate W LichessStudyVisPublic {Offentlig}
translate W LichessStudyCreateAndPublish {Skapa och publicera}
translate W LichessStudyAddByLink {Studie du bidrar till (länk):}
translate W LichessStudyUnnamed {Studera %s}
translate W LichessStudyAddButton {Tillägga}
translate W LichessStudyReload {Ladda om listan}
translate W LichessStudyPublishButton {Publicera}
translate W LichessStudyPublishGames {Publicera till Lichess studie (%s)...}
translate W LichessStudyAddedByLink {läggs till via länk}

translate W LichessStudyNeedToken {Klistra in din Lichess token och tryck på "Spara".}
translate W LichessStudyLoading {Laddar dina studier...}
translate W LichessStudyAccountStatus {Konto %s: %s studier. Välj en och tryck på "Publicera".}
translate W LichessStudyTokenInvalid {Tokenen innehåller ogiltiga tecken: kopiera den igen från Lichess.}
translate W LichessStudySaveTokenFirst {Spara din Lichess token först.}
translate W LichessStudyChecking {Kontrollerar studien %s...}
translate W LichessStudyPickStudy {Välj först en studie från listan.}
translate W LichessStudyAddLinkPrompt {Klistra in länken till en studie, t.ex. https://lichess.org/study/AbCd1234}
translate W LichessStudyNameLength {Studiens namn måste vara 2 till 100 tecken långt.}
translate W LichessStudyCreating {Skapar studien "%s"...}
translate W LichessStudyCreateFailed {Det gick inte att skapa studien "%s": %s\n\nInget publicerades.}
translate W LichessStudyDbClosed {Databasen är inte längre öppen.}
translate W LichessStudyTooManyGames {Du valde %s spel, men en Lichess studie innehåller högst %s kapitel.}
translate W LichessStudyNoGame {Det finns inget spel på spelplanen.\n\nFör att publicera spel från en databas, välj dem i spellistan och använd högerklicksmenyn.}
translate W LichessStudyNoUsername {Kan inte läsa användarnamnet från Lichess svaret.}
translate W LichessStudyCurlNotFound {curl hittades inte: det behövs för att prata med Lichess.}
translate W LichessStudyGameNotFound {Spelet %s hittades inte i databasen.}
translate W LichessStudyCannotRead {Kan inte läsa spelet %s: %s}

translate W LichessStudyFull {studien är full: en Lichess studie innehåller högst %s kapitel.}
translate W LichessStudyNoAnswer {Inget svar från Lichess: kontrollera din internetanslutning.}
translate W LichessStudy401 {Ogiltig eller utgången token (401).}
translate W LichessStudy403 {Tillstånd nekad (403): token saknar study:read/study:write omfång, eller så kan du inte skriva till denna studie.}
translate W LichessStudy404 {Studien hittades inte (404), eller så är den privat och du är inte medlem.}
translate W LichessStudy429 {För många förfrågningar till Lichess (429): vänta en minut och försök igen.}
translate W LichessStudyHttpError {Lichess (HTTP %s): %s}
translate W LichessStudyUnexpected {Oväntat svar från Lichess (HTTP %s). %s}
translate W LichessStudyNetworkError {Nätverksfel: %s}

translate W LichessStudyOvfFree {"%s" har bara %s gratis kapitel av %s (gränsen Lichess), men du vill publicera %s spel.}
translate W LichessStudyOvfFull {"%s" är fullt: en Lichess studie innehåller högst %s kapitel.}
translate W LichessStudyOvfQuestion {%s\n\nVad vill du göra?}
translate W LichessStudyOvfFirst {Publicera endast den första %s spel här (%s kommer inte att publiceras)}
translate W LichessStudyOvfSplit {Publicera de första %s spelen här och de andra %s i en ny studie}
translate W LichessStudyOvfAllNew {Publicera alla %s spel i en ny studie}
translate W LichessStudyOvfName {Nytt studienamn:}

translate W LichessStudyCancelled {Publiceringen avbröts: ingenting publicerades.}
translate W LichessStudyCheckingFree {Kollar gratis kapitel i "%s"...}
translate W LichessStudyPublishing {Publicerar %s spel till "%s"...}
translate W LichessStudyGamesNotPublished {Spel inte publicerade eftersom studien är full: %s.}
translate W LichessStudyEmptyNew {Den nya studien "%s" skapades men innehåller inget av spelen (%s).}
translate W LichessStudyNothingPublished {Ingenting publicerades.%s}
translate W LichessStudyReport {Skapat %s av %s kapitel (%s).%s\n\nÖppna studien i din webbläsare?}
translate W LichessStudyReportItem {%s i "%s"}
translate W LichessStudyNoChapters {Inget kapitel skapades.%s}
translate W LichessStudyReports {Lichess rapporter: %s}

translate W About {Om}
translate W AboutConfigDir {Konfigurationskatalog: %s}
translate W Back {Tillbaka}
translate W Apply {Tillämpa}
translate W Browse {Bläddra}
translate W Cancel {Avbryt}
translate W Continue {Fortsätt}
translate W Clear {Rensa}
translate W Close {Stäng}
translate W Contents {Innehåll}
translate W Defaults {Standard}
translate W InvertSearch {Invertera sökning}
translate W Delete {Radera}
translate W Graph {Diagram}
translate W Help {Hjälp}
translate W Hide {Dölja}
translate W Import {Importera}
translate W Index {Index}
translate W LoadGame {Ladda parti}
translate W PgnOpenInViewer {Öppna i PGN Viewer}
translate W MergeGame {Slå samman parti}
translate W MergeVariation {Sammanfoga variant}
translate W MergeVariationIn {Slå samman Variation in}
translate W MergeGames {Slå samman partier}
translate W MergeIncludeVars {Inkludera varianter och kommentarer}
translate W MergeUpToMove {Upp för att flytta:}
translate W MergeUnsavedGame {det öppna spelet, inte sparat ännu}
translate W MergeChooseGame {Välj spelet att slås samman i i listan.}
translate W MergeNothingNew {Det här spelet har redan alla dessa drag.}
translate W Preview {Förhandsgranska}
translate W Revert {Ångra inmatning}
translate W Rename {Döpa om}
translate W Save {Spara}
translate W Presets {Förinställningar}
translate W SavePreset {Spara sökförinställning}
translate W PresetName {Förinställt namn:}
translate W Search {Sök}
translate W Stop {Stoppa}
translate W Store {Spara}
translate W Update {Uppdatera}
translate W ChangeOrient {Ãndra fönstrets orientering}
translate W ShowIcons {Visa Ikoner} ;# ***
translate W None {Ingen}
translate W First {Första}
translate W Current {Aktuella}
translate W Last {Sista}

# General messages:
translate W game {parti}
translate W games {partier}
translate W move {drag}
translate W moves {drag}
translate W all {alla}
translate W Yes {Ja}
translate W No {Nej}
translate W AreYouSure {Är du säker?}
translate W Both {Båda}
translate W King {Kung}
translate W Queen {Dam}
translate W Rook {Torn}
translate W Bishop {Löpare}
translate W Knight {Springare}
translate W Pawn {Bonde}
translate W White {Vit}
translate W Black {Svart}
translate W Player {Spelare}
translate W Rating {Rating}
translate W RatingDiff {Ratingskillnad (Vit - Svart)}
translate W AverageRating {Medelrating}
translate W Event {Evenemang}
translate W Site {Plats}
translate W Country {Land}
translate W IgnoreColors {Ignorera färger}
translate W Date {Datum}
translate W EventDate {Evenemangsdatum}
translate W Decade {Decennium}
translate W Year {År}
translate W Month {Månad}
translate W Months {Januari Februari Mars April Maj Juni Juli Augusti September Oktober November December}
translate W Days {Sön Mån Tis Ons Tor Fre Lör}
translate W YearToToday {Idag}
translate W YearToTodayTooltip {Ange datum från 1 år tillbaka till idag}
translate W Result {Resultat}
translate W Round {Rond}
translate W Length {Längd}
translate W ECOCode {ECO kod}
translate W ECO {ECO}
translate W Deleted {Raderad}
translate W SearchResults {Sökresultat}
translate W OpeningTheDatabase {Öppnar databas}
translate W Database {Databas}
translate W MenuDatabaseSlot {Bas %d: %s}
translate W MenuImportIntoSlot {till %d: %s}
translate W Filter {Filter}
translate W noGames {inga partier}
translate W allGames {alla partier}
translate W empty {tom}
translate W clipbase {Clipbase}
translate W score {resultat}
translate W StartPos {Utgångsställning}
translate W Total {Totalt}
translate W readonly {bara läsbar} ;# ***

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate W DbDlBusy {En spelsamling importeras redan. Vänta tills det är klart.}
translate W DbDlTarget {Lägg in spelen:}
translate W DbDlNewBase {En ny databas}
translate W DbDlNoDuplicates {Spel som en öppen databas redan har (samma spelare, datum, resultat och drag) hoppas över, så att importera igen senare lägger bara till de nya spelen.}
translate W DbDlNewBaseTitle {Ge den nya databasen ett namn}
translate W DbDlBaseOpen {Databasen %s är öppen. Stäng den eller välj ett annat namn.}
translate W DbDlConfirm {%d filer, totalt %s kommer att laddas ner och packas upp. Uppackade behöver spelen flera gånger så mycket ledigt diskutrymme medan de importeras. Fortsätta?}
translate W DbDlDownloading {Laddar ned %s: %s av %s}
translate W DbDlDownloadingNoSize {Laddar ned %s: %s}
translate W DbDlUnpacking {Packar upp %s...}
translate W DbDlFailed {%s kunde inte laddas ned:
%s}
translate W DbDlUnreachable {Servern kunde inte nås eller så har den inte längre filen.}
translate W DbDlIncomplete {Nedladdningen avbröts innan hela filen hade kommit.}
translate W DbDlNoDownloader {Nedladdning kräver curl, eller Tcl tls-paketet.}
translate W DbDlNo7z {Uppackning av en .7z-fil behöver 7-Zip (7zz, 7z eller 7za) eller bsdtar. Installera en av dem, eller packa upp filen själv och välj .pgn- eller .si5-filen i den.}
translate W DbDlUnpackFailed {%s kunde inte packas upp:
%s}
translate W DbDlNoGames {Ingen PGN-fil eller Scid-databas hittades i %s.}
translate W DbDlNeedPgn {Denna fil är en Scid-databas, som bara kan bli en ny databas. För att lägga till spel till en öppen databas, ladda ner en av PGN-filerna istället.}
translate W DbDlExists {%s finns redan. Välj ett annat namn för den nya databasen.}
translate W DbDlLumbraBrowser {Lumbras Gigabase kan bara laddas ner från dess webbsida, som nu öppnas i din webbläsare.}
translate W DbDlLumbraNew {För en ny databas, ladda ner "Lumbra's Gigabase OTB, si5 - Scid 5.0" (eller "Online"), eller en av PGN-filerna.}
translate W DbDlLumbraUpdate {Ladda ner en PGN-fil som "OTB partiell %d för att uppdatera databasen. Spel som databasen redan har hoppas över.}
translate W DbDlLumbraThenChoose {När nedladdningen är klar väljer du den nedladdade filen.}
translate W DbDlLumbraWaiting {Klicka på OK när nedladdningen är klar och välj sedan den nedladdade filen.}
translate W DbDlLumbraFiles {Lumbras Gigabase-filer}
translate W DbDlChooseFile {Välj den nedladdade Lumbras Gigabase-fil}
translate W DbImportTwicLatest {Importera TWIC (senaste)}
translate W DbImportTwicCurrentYear {Importera TWIC (nuvarande år)}
translate W DbImportTwicAll {Importera TWIC (alla problem)}
translate W DbDlTwicChecking {Kontrollerar senaste TWIC-problemet...}
translate W DbDlTwicProgress {Laddar ned TWIC #%d (%d av %d)...}
translate W DbDlTwicUnpacking {Uppackning och sammanslagning av TWIC #%d (%d av %d)...}
translate W DbDlTwicMissing {%d av %d TWIC-problem kunde inte laddas ned:
%s

Importera problemen som laddades ner?}

# Import games (skip duplicates):
translate W ImportInto {Importera till:}
translate W ImportStripComments {Ta bort kommentarer från importerade spel}
translate W Clipbase {Clipbase}
translate W NoWritableDatabases {Det finns inga skrivbara databaser öppna. Öppna eller skapa en databas först.}
translate W Imported {Importerad}
translate W Updated {Uppdaterad}
translate W Into {till}
translate W Skipped {Hoppade över}
translate W DuplicateGame {dubblettspel}
translate W DuplicateGames {dubbletter av spel}
translate W PgnErrorsWarnings {PGN-fel/varningar:}
translate W NoPgnErrorsWarnings {utan PGN-fel eller varningar.}
translate W NoPgnGameFound {Texten att klistra in innehåller inget PGN-spel.}
translate W AddGamesConfirm {Lägg till %1$d spel till databasen "%2$s"?}
translate W NoGameSelected {Inget spel är valt i listan}
translate W GameCopied {Spelet har kopierats till urklippet}
translate W GamesCopied {%d spel har kopierats till urklipp}
translate W GamePasted {Spelet klistrat in från urklippet}
translate W GamesPasted {%d spel klistrade in från urklippet}

# Standard error messages:
translate W ErrNotOpen {Databasen är inte öppen.}
translate W ErrReadOnly {Databasen är skrivskyddad. Du kan inte ändra i den.}
translate W ErrSearchInterrupted {Sökningen avbröts; resultatet är inte fullständigt.}
translate W ErrNoClockComments {Inga [%clk] klockkommentarer hittades i det här spelet.    Lägg till klocktider via kommentarsfönstret (Ctrl+E) för att använda den här funktionen.}
translate W WebInterfaceMissing {Webbgränssnittet (scid-web) är inte en del av denna installation. Den kommer med releasepaketen efter version 5.1.4.88.}
translate W WebInterfaceFailed {Webbgränssnittet kunde inte starta:}
translate W WebInterfaceOpenBases {Databaser öppnas i scidCommunity öppnas skrivskyddat i webbgränssnittet. För att spara spel från webbläsaren, stäng databasen här först.\n\nEn databas som öppnats i webbläsaren kan inte öppnas här förrän webbgränssnittet slutar.}
translate W WebInterfaceOpenBasesWin {Databaser öppna i scidCommunity kan inte öppnas i webbgränssnittet. För att använda en i webbläsaren, stäng den här först.\n\nEn databas som öppnats i webbläsaren kan inte öppnas här förrän webbgränssnittet slutar.}
translate W ErrFileInUse {Fel: filen används redan. Stäng alla andra program som använder denna databas.}

# Drag and drop
translate W DndCannotOpenUri {Det går inte att öppna URI}
translate W DndInvalidUri {Ogiltig URI}
translate W DndUriRejected {URI avvisades}
translate W DndUriRejectedDetail {Scid-databaser (.si5, .si4, .si3) eller PGN/EPD-filer.}
translate W DndEmptyUriList {Inga filer hittades i listan med släppta URI:er}
translate W DndOwnerDidntRespond {Släpp misslyckades: urvalets ägare svarade inte}




# Game information:
translate W twin {dubblett}
translate W deleted {raderad}
translate W comment {kommentar}
translate W hidden {dold}
translate W LastMove {Senaste draget}
translate W NextMove {Nästa}
translate W GameStart {Utgångsställning}
translate W LineStart {Varianten börjar}
translate W GameEnd {Slutställning}
translate W LineEnd {Varianten slut}

# Player information:
translate W PInfoAll {Resultat för <b>alla</b> partier}
translate W PInfoFilter {Resultat för <b>filtrerade</b> partier}
translate W PInfoAgainst {Resultat mot}
translate W PInfoMostWhite {De vanligaste öppningarna som vit}
translate W PInfoMostBlack {De vanligaste öppningarna som svart}
translate W PInfoRating {Ratinghistoria}
translate W PInfoBio {Biografisk information}
translate W PInfoEditInfo {Redigera info}
translate W PInfoEloFile {Fil}

# Tablebase information:
translate W Draw {Remi}
translate W with {med}
translate W only {bara}
translate W lose {förlust}
translate W loses {förluster}

# Tip of the day:
translate W Tip {Tips}
translate W TipAtStartup {Tips vid start}
translate W TipConvertPGN {Du kan få bättre prestanda genom att konvertera PGN-filer}

# Tree window menus:
menuText W TreeFile "Fil" 0
menuText W TreeFileFillWithBase "Fyll Cache med databas" 0 {Fyll Cachefilen med alla partier i den aktuella databasen}
menuText W TreeFileFillWithGame "Fyll Cache med parti" 0 {Fyll Cachefilen med aktuellt parti i den aktuella databasen}
menuText W TreeFileSetCacheSize "Cachestorlek" 0 {Ange Cachestorleken}
menuText W TreeFileCacheInfo "Cacheinformation" 0 {Få information om Cacheanvändning}
menuText W TreeFileSave "Spara cachefil" 0 {Spara trädcache (*.stc)-filen}
menuText W TreeFileFill "Fyll cachefil" 0 \
 {Fyll cachefilen med vanliga öppningar}
menuText W TreeFileBest "Lista bästa partier" 0 {Visa lista över de bästa partierna i trädet}
menuText W TreeFileGraph "Diagramfönster" 0 {Visa diagrammet för denna gren i trädet}
menuText W TreeFileCopy "Kopiera träd till urklipp" 1 \
  {Kopierar trädrelaterad statistik till urklipp}
menuText W TreeFileClose "Stäng trädfönstret" 0 {Stäng trädfönstret}
menuText W TreeMask "Sökmask" 0
menuText W TreeMaskNew "Ny" 0 {Ny sökmask}
menuText W TreeMaskOpen "Öppna" 0 {Öppna sökmask}
menuText W TreeMaskOpenRecent "Öppna senaste" 0 {Öppna senaste sökmasken}
menuText W TreeMaskSave "Spara" 0 {Spara sökmask}
menuText W TreeMaskClose "Stäng" 0 {Stäng sökmask}
menuText W TreeMaskFillWithGame "Fyll med parti" 0 {Fyll sökmask med parti}
menuText W TreeMaskFillWithBase "Fyll med databas" 0 {Fyll sökmask med alla partier i databasen}
menuText W TreeMaskInfo "Info om sökmask" 0 {Visa statistik för aktuell sökmask}
menuText W TreeMaskDisplay "Visa sökmaskkarta" 0 {Visa sökmaskdata i trädform}
menuText W TreeMaskSearch "Sök" 0 {Sök i aktuell sökmask}
menuText W TreeSort "Sortera" 0
menuText W TreeSortAlpha "Alfabetiskt" 0
menuText W TreeSortECO "ECO kod" 0
menuText W TreeSortFreq "Frekvens" 0
menuText W TreeSortScore "Resultat" 0
menuText W TreeOpt "Alternativ" 0
menuText W TreeOptSlowmode "Långsam mod" 0 {Långsam mod för uppdateringar (hög noggrannhet)}
menuText W TreeOptFastmode "Snabb mod" 0 {Snabb mod för uppdateringar (ingen dragtranspositionering)}
menuText W TreeOptFastAndSlowmode "Snabb och långsam mod" 0 {Snabb mod sedan långsam mod för uppdateringar}
menuText W TreeOptStartStop "Automatisk uppdatering" 0 {Växlar automatisk uppdatering av trädfönstret}
menuText W TreeOptLock "Lås" 0 {Lås/ lås upp trädet för den aktuella databasen}
menuText W TreeOptAutoLoadMask "Ladda den sista masken automatiskt" 0 \
  {Öppna den senast använda masken automatiskt när ett trädfönster öppnas}
menuText W TreeOptTraining "Träna" 0 {Starta/ stäng av träningsläge}
menuText W TreeOptDepth "Flytta djup" 0 {Antal halva drag som ska visas i trädet (1-4)}
menuText W TreeOptAutosave "Spara cache filen automatiskt" 0 \
  {Spara cachefilen automatiskt när trädfönstret stängs}
menuText W TreeHelp "Hjälp" 0
menuText W TreeHelpTree "Trädhjälp" 0
menuText W TreeHelpIndex "Hjälpindex" 0
menuText W TreeFindGames "Hitta partier med kommentar" 0 {Skapa listan över partier där detta drag spelades med en kommentar}
translate W SaveCache {Spara cache}
translate W Training {Träna}
translate W PlayFromHere {Spela härifrån}
translate W PlayFromHereHelp {Motorn svarar när antingen tids- eller djupgränsen nås först. Noll betyder ingen gräns för det fältet.}
translate W PlayFromHereLimit {Ställ in tids- och djupgräns}
translate W PlayFromHereBusy {Avsluta den aktuella recensionen eller Avsluta spelet först.}
translate W TreeTrainingEndOfLine {Slutet på raden nått.}
translate W TreeTrainingMoveNotInBase {Denna flytt finns inte i databasen.}
translate W LockTree {Lås}
translate W TreeDepth {Träddjup (halva rörelser):}
translate W TreeLocked {Låst}
translate W TreeTimingSearch {söka}
translate W TreeTimingStats {statistik}
translate W TreeBest {Bäst}
translate W TreeBestGames {Bästa partier i trädet}
translate W TreeFindAnyAnn {valfri kommentar}
translate W TreeFindStalePos {Den aktuella ställningen matchar inte längre den kommenterade trädställningen.\nGå tillbaka till den och försök igen.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate W TreeTitleRow \
{Drag                          ECO     Frekvens      Res.    Elo~  Nivå avLen  År~   %Remi      %Vinna} 
translate W TreeTotal {TOTALT} 
translate W TreeWindowTitle {Träd}
translate W DoYouWantToSaveFirst {Vill du spara först}
translate W AddToMask {Lägg till i sökmask}
translate W RemoveFromMask {Ta bort från sökmask}
translate W AddThisMoveToMask {Lägg till deta drag i sökmask}
translate W SearchMask {Sök i sökmask}
translate W DisplayMask {Visa sökmask}
translate W Nag {NAG-kod}
translate W Marker {Markera}
translate W Include {Inkludera}
translate W Exclude {Exkludera}
translate W MainLine {Huvudvariant}
translate W Bookmark {Bokmärke}
translate W NewLine {Ny variant}
translate W ToBeVerified {Att bli verifierad}
translate W ToTrain {Att träna}
translate W Dubious {Tveksam}
translate W ToRemove {Att ta bort}
translate W NoMarker {Ingen markering}
translate W ColorMarker {Färg}
translate W WhiteMark {Vit}
translate W GreenMark {Grön}
translate W YellowMark {Gul}
translate W BlueMark {Blå}
translate W RedMark {Röd}
translate W CommentMove {Kommentera drag}
translate W CommentPosition {Kommentera position}
translate W AddMoveToMaskFirst {Lägg till drag till sökmask först}
translate W OpenAMaskFileFirst {Öppna en sökmaskmaskfil först}
translate W Positions {Positioner}
translate W Moves {Drag}

# Finder window:
menuText W FinderFile "Fil" 0
menuText W FinderFileSubdirs "Sök i underkataloger" 0
menuText W FinderFileClose "Stäng Filsökaren" 0
menuText W FinderSort "Sortera" 0
menuText W FinderSortType "Typ" 0
menuText W FinderSortSize "Storlek" 0
menuText W FinderSortMod "Förändrad" 0
menuText W FinderSortName "Namn" 0
menuText W FinderSortPath "Sökväg" 0
menuText W FinderTypes "Typer" 0
menuText W FinderTypesScid "Sciddatabaser" 0
menuText W FinderTypesOld "Sciddatabaser i äldre format" 0
menuText W FinderTypesPGN "PGN-filer" 0
menuText W FinderTypesEPD "EPD-filer" 0
menuText W FinderTypesRep "Öppningsfiler" 0
menuText W FinderHelp "Hjälp" 0
menuText W FinderHelpFinder "Hjälp för Filsökaren" 0
menuText W FinderHelpIndex "Hjälpindex" 0
translate W FileFinder {Filsökaren}
translate W FinderDir {Katalog}
translate W FinderDirs {Kataloger}
translate W FinderFiles {Filer}
translate W FinderUpDir {upp}
translate W FinderCtxOpen {Öppna}
translate W FinderCtxBackup {Spara}
translate W FinderCtxCopy {Kopiera}
translate W FinderCtxMove {Flytta}
translate W FinderCtxDelete {Ta bort}

# Player finder:
menuText W PListFile "Fil" 0
menuText W PListFileUpdate "Uppdatera" 0
menuText W PListFileClose "Stäng spelarförteckningen" 1 
menuText W PListSort "Sortera" 0
menuText W PListSortName "Namn" 0
menuText W PListSortElo "Elo" 0
menuText W PListSortGames "Partier" 0
menuText W PListSortOldest "Äldst" 0 
menuText W PListSortNewest "Yngst" 0

# Tournament finder:
menuText W TmtFile "Fil" 0
menuText W TmtFileUpdate "Uppdatera" 0
menuText W TmtFileClose "Stäng turneringshanteraren" 0
menuText W TmtSort "Sortera" 0
menuText W TmtSortDate "Datum" 0
menuText W TmtSortPlayers "Spelare" 0
menuText W TmtSortGames "Partier" 0
menuText W TmtSortElo "Elo" 0
menuText W TmtSortSite "Plats" 0
menuText W TmtSortEvent "Evenemang" 1
menuText W TmtSortWinner "Vinnare" 0
translate W TmtLimit "Listbegränsningar"
translate W TmtMeanElo "Lägsta snitt Elo"
translate W TmtNone "Inga turneringar hittades."

# Graph windows:
menuText W GraphFile "Fil" 0
menuText W GraphFileColor "Spara som Postscript (i färg)" 8
menuText W GraphFileGrey "Spara som Postscript (i gråskala)" 8
menuText W GraphFileClose "Stäng fönster" 6
menuText W GraphOptions "Alternativ" 0
menuText W GraphOptionsWhite "Vit" 0
menuText W GraphOptionsBlack "Svart" 0
menuText W GraphOptionsBoth "Båda" 1
menuText W GraphOptionsPInfo "Spelarinformation" 0
menuText W GraphOptionsEloFile "Elo från betygsfil" 0
menuText W GraphOptionsEloDB "Elo från databasen" 0
translate W GraphFilterTitle "Filterdiagram: antal per 1000 partier"
translate W GraphAbsFilterTitle "Filtergraf: frekvens för partierna"
translate W GraphWinPctTitle "Filterdiagram: vinst % (1-0 och 0-1) vid aktuell position per år"
translate W ConfigureFilter {Konfigurera X-axlar för År, Rating och Drag}
translate W FilterEstimate "Uppskatta"
translate W TitleFilterGraph "scidCommunity: Filtergraf"
translate W WinPct "Vinst %"
translate W GraphLine "Linjediagram"
translate W GraphBar "Stapeldiagram"
translate W GraphPopup "Popup-tavla"
translate W PgnVarClose {Stäng alla varianter}
translate W PgnVarOpen {Öppna alla varianter}
translate W PgnEvaluate {Utvärdera}
translate W PgnSaveEval {Spara utvärdering}
translate W PgnOptShort "Kort (3-rads) sidhuvud"
translate W PgnOptSymbols "Symboliska anteckningar"
translate W PgnOptIndentC "Indragskommentarer"
translate W PgnOptIndentV "Indragsvariationer"
translate W PgnOptColumn "Kolumnstil (ett drag per rad)"
translate W PgnOptSpace "Mellanslag efter dragnummer"
translate W PgnOptStripMarks "Ta bort färgade fyrkants-/pilkoder"
translate W PgnOptBoldMainLine "Använd fet text för huvudlinjeförflyttningar"
translate W PgnOptCenter "Centrera aktuellt drag"

# Analysis window:
translate W AddAllVariations {Lägg till alla variationer}
translate W AddMove {Lägg till drag}
translate W RemoveMove {Ta bort Move}
translate W Annotate {Kommentera}
translate W FinishGame {Avsluta parti}
translate W StartEngine {Starta schackmotor}
translate W LockEngine {Lås schackmotor vid nuvarande position}
translate W AnalysisCommand {Analysera}
translate W PreviousChoices {Föregående val}
translate W AnnotateTime {Ange tid mellan drag i sekunder}
translate W AnnotateAll {För båda sidors drag}
translate W AnnotateWhite {Endast vits drag}
translate W AnnotateBlack {Endast svarts drag}
translate W AnnotateBlundersOnlyScoreChange {Analysen rapporterar blunder, med värderingsförändringar från/till: }
translate W LowPriority {Kör som lågprioriterad process} 
translate W ConfigureInformant {Informant-parametrar}
translate W Informant!? {Intressant drag}
translate W Informant? {Dåligt drag}
translate W Informant?? {Blunder}
translate W Informant?! {Tveksamt drag}
translate W Informant+= {Vit har en mindre fördel}
translate W Informant+/- {Vit har en liten fördel}
translate W Informant+- {Vit har en avgörande fördel}
translate W Informant+-- {Partiet anses vara vunnet}
translate W AnalysisAutoCommentTooltip {Generera AI-kommentarer för hela spelet}
translate W MoveLabelBest {Bäst}
translate W MoveLabelExcellent {Utmärkt}
translate W MoveLabelGood {Bra}
translate W MoveLabelInaccuracy {Oprecision}
translate W MoveLabelMistake {Fel}
translate W MoveLabelBlunder {Grovt fel}
translate W MoveLabelBrilliant {Briljant}
translate W MoveLabelGreat {Fantastisk}
translate W MoveLabelMiss {Missat tillfälle}
translate W MoveLabelForced {Tvingat}
translate W MoveLabelBook {Teori}
translate W GameComment {Spelkommentar}
translate W GameCommentTooltip {Skanna spelet efter kommenterade drag och generera AI-sammanfattningar}
translate W ReviewGameButton {Granska partiet}
translate W ReviewGameButtonTooltip {Granska varje drag i aktuell linje och ge det en etikett}
translate W ReviewMoveButton {Dragkommentar}
translate W ReviewMoveButtonTooltip {Etikettera draget som spelades härifrån och skriv in det}
translate W ReviewSettings {Inställningar för granskning}
translate W ReviewSettingsTooltip {Configure the review settings}
translate W ToolsWhatThreat {Vad hotar?}
translate W ToolsWhatThreatTooltip {Fråga motorn vad sidan i draget hotar}
translate W WhatThreatRunning {En hotanalys pågår redan.}
translate W WhatThreatNoEngine {Ingen motor är inställd. Välj en i Verktyg -> Motorlista, eller öppna först ett motorfönster.}
translate W WhatThreatNoPosition {Det finns ingen ställning att titta på.}
translate W WhatThreatNoMove {Det finns inget drag att kommentera här. Gå först till ett drag i partiet.}
translate W WhatThreatFailed {Hotanalysen kunde inte köras: %s}
translate W WhatThreatNothingForcing {%s har inget tvingande här: inget drag vinner material eller ger schack.}
translate W ReviewVerifier {Verifieringsmotor}
translate W ReviewVerifierOff {Av (ingen verifiering)}
translate W ReviewVarLines {Varianter att skriva}
translate W ReviewVarCp {Variantmarginal (cp)}
translate W ReviewReplaceMarks {Byt ut motstridiga betyg och bedömningar}
translate W ReviewLabelsTab {Etiketter}
translate W ReviewLabelsIntro {Dessa väljer vilka ord som recensionen skriver in i spelets dragkommentarer (Spelgranskning, batchkommentarer och Flyttakommentarer likadana); [%eval …] skrivs alltid; brädmärkena ändras inte av dessa rutor.}
translate W ReviewLabelDescBest {toppdraget, motorns första val}
translate W ReviewLabelDescExcellent {en kupong, mindre än 2 % vinstchans förlorad}
translate W ReviewLabelDescGood {en slip, 2–5 % vinstchans förlorad}
translate W ReviewLabelDescInaccuracy {ett fel, 5–10 % vinstchans förlorad}
translate W ReviewLabelDescMistake {ett fel, 10–20 % vinstchans förlorad}
translate W ReviewLabelDescBlunder {ett fel, 20 % eller mer vinstchans förlorad}
translate W ReviewLabelDescBrilliant {en sund uppoffring, toppdraget och inte redan vinna}
translate W ReviewLabelDescGreat {det enda draget, håller spelet eller räddar en förlorad position}
translate W ReviewLabelDescMiss {en vinnande fördel kastas bort}
translate W ReviewLabelDescForced {det enda lagliga draget, inget annat drag kan spelas}
translate W ReviewLabelDescBook {ett bokdrag, följer öppningsboken}
translate W ReviewMoveWait {Vänta på granskningsdjupet}
translate W ReviewMovetime {Tidsgräns (ms)}
translate W ReviewCloudAdopted {%s from the cloud}
translate W ReviewCloudEval {Cloud pre-pass}
translate W ReviewEstimatedRating {prestationsvärdering (från detta parti)}
translate W ReviewOpeningMoves {Öppningsrörelser}
translate W ReviewFromPreset {%s (från motorprofilen)}
translate W ReviewProgress {Granskar ställning %s av %s}
translate W ReviewWaitForDepth {Väntar på djup %s}
translate W ReviewFailed {Granskningen misslyckades: %s}
translate W ReviewCoach {Tränartext}
translate W ReviewCoachProgress {annoterar %s av %s · text %s av %s}
translate W ReviewCoachStreamWaiting {Väntar på svar...}
translate W ReviewWriting {Skriver granskningen...}
translate W ReviewCoachSettings {Tränarinställningar...}
translate W ReviewTab {Recension}
translate W ReviewCoachTab {Tränare}
translate W CoachRequestCeilingLabel {Total tidsgräns (sekunder):}
translate W CoachRequestCeilingHint {Hela förfrågan stoppas efter så här lång tid, även medan den fortfarande svarar. Ingen gräns låter en långsam modell avsluta hur länge den behöver.}
translate W CoachCeilingNoLimit {Ingen gräns}
translate W CoachIdleTimeoutLabel {Ge upp efter inget svar på (minuter):}
translate W CoachIdleTimeoutHint {Om ingen data kommer in under så många minuter stoppas förfrågan och försöker igen (0 stänger av den). Den totala tidsgränsen ovan kan fortfarande stoppa ett svar som fortfarande kommer in.}
translate W CoachEffortLabel {Resonerande ansträngning:}
translate W CoachEffortOllamaHint {Ollamas tankesätt för denna modell.}
translate W CoachEffortOllamaUnreadHint {Modellens tankekontroller gick inte att läsa; sant eller falskt skickas som Ollamas tänkande.}
translate W CoachEffortOpenAIHint {Värden som denna endpoint accepterar för denna modell. Ett värde som den inte accepterar kan misslyckas med begäran.}
translate W CoachEffortOpenAIUnknownHint {Denna endpoint annonserar inte sina resonemangsnivåer; dessa är vanliga namn, inte en garanterad lista.}
translate W CoachEffortPGSHint {Skickat som resonemang_ansträngning. modell standard skickar ingenting; ingen stänger av tänkandet där modellen stödjer det, och högre nivåer ber om mer tänkande.}
translate W CoachEffortPGSThinkOff {Dokumenterat för denna modell: den tänker inte som standard; välj hög eller max för att aktivera tänkandet.}
translate W CoachEffortPGSThinkOn {Dokumenterat för denna modell: den tänker som standard; välj ingen för ett snabbt, direkt svar.}
translate W CoachThinkingLevelLabel {Tankenivå:}
translate W CoachThinkingBudgetLabel {Tänkande budget:}
translate W CoachEffortGeminiLevelHint {Hur mycket modellen får tänka innan den svarar.}
translate W CoachEffortGeminiBudgetHint {Tokens som modellen kan spendera på att tänka, eller 0 för att stänga av tänkandet där modellen tillåter det.}
translate W CoachEffortDeepSeekHint {DeepSeeks resonemang för denna begäran.}
translate W CoachModelsLoading {Laddar modeller...}
translate W CoachModelsNeedKey {Ange en API-nyckel först för att ladda modelllistan.}
translate W CoachModelsNeedEndpoint {Ange en slutpunkt först för att ladda modelllistan.}
translate W CoachModelsFailed {Det gick inte att ladda modelllistan från}
translate W CoachPresetLabel {Förinställa:}
translate W CoachPresetSaveAs {Spara som...}
translate W CoachPresetUpdate {Uppdatera}
translate W CoachPresetDelete {Radera}
translate W CoachPresetName {Förinställt namn:}
translate W CoachPresetSaveTitle {Spara förinställning}
translate W ReviewCoachNoModel {Tränartexten är på, men ingen modell är konfigurerad. Öppna granskningsinställningarna och välj fliken Coach för att välja leverantör och modell.}
translate W ReviewCoachKept {Granskning avbruten: %s av %s tränarnoter behölls.}
translate W ReviewCoachFailed {Coachprosa: %s av %s svar misslyckades; %s kom tillbaka med prosa. Det första felet var: %s}
translate W ReviewCoachDiscarded {Granskningen är klar, men tränartexten kasserades: ett annat parti öppnades medan modellen skrev.}
translate W ReviewCoachSummaryLabel {Sammanfattning}
translate W ReviewCoachLevelLabel {Nivå}
translate W ReviewCoachOpeningLabel {Öppning}
translate W ReviewCoachOpeningPhase {Öppningsfas}
translate W ReviewCoachMiddlegamePhase {Mellanspelsfas}
translate W ReviewCoachEndgamePhase {Slutspelsfasen}
translate W ReviewCoachPhase {flyttar %d-%d - noggrannhet W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate W ReviewReportMarker {Spelrecension}
translate W ReviewReportSide {%s: %s%% noggrannhet, ACPL %d}
translate W ReviewReportKeyMoments {Viktiga ögonblick: %s}
translate W ReviewReportPhases {Faser: %s}
translate W ReviewReportPhase {%s flyttar %d-%d (%s %.1f / %s %.1f)}
translate W ReviewReportOpening {öppning}
translate W ReviewReportMiddlegame {mellanspel}
translate W ReviewReportEndgame {slutspel}
translate W TimeMs {Tid(ms)}


# Book window
translate W Book {Bok}
translate W OtherBookMoves {Motståndarens bok}
translate W OtherBookMovesTooltip {Drag som motståndaren har ett svar på}
translate W Alphabetical {Alfabetisk}
translate W BookCount {Böcker}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate W ObrBookMove {Flytta}
translate W ObrBookGames {Spel}
translate W ObrBookFrequency {Frekvens}
translate W ObrBookScore {Göra}
translate W ObrBookWDB {W/D/B %}
translate W ObrBookElo {Elo}
translate W ObrBookPerf {Perf}
translate W ObrBookNoStats {(ingen statistik)}
translate W ObrBookDetail {%s  %d spel (frekvens %.1f%%): +%d =%d -%d (Vit/Rit/Svart) poäng %.1f%%  Elo %s  Perf %s  färg %s  flaggor 0x%02X}
translate W ObrColourRed {röd}
translate W ObrColourBlue {blå}
translate W ObrColourGreen {grön}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate W CtgChooseSource {Välj CTG-boken (.ctg): dess .cto- och .ctb-filer måste finnas i samma mapp}
translate W CtgChooseDest {Välj var du vill spara OBR-boken (.obr)}
translate W CtgConverting {Konverterar}
translate W CtgConvertDone {Boken sparad:}

# Configure Engines dialog:
translate W EngineList {Konfigurera motorer}
translate W EngineName {Namn}
translate W EngineCmd {Startkommando}
translate W EngineArgs {Parametrar} 
translate W EngineLimits {Gränser}
translate W EngineLimitsHint {Tomt fält betyder ingen gräns.}
translate W EngineLimitsInvalid {Djupet måste vara 1-500 och tidsgränsen 1-3600000 ms; ett tomt fält betyder ingen gräns.}
translate W EngineDir {Katalog}
translate W EngineElo {Elo}
translate W EngineTime {Datum}
translate W EngineNew {Ny}
translate W EngineEdit {Redigera}
translate W EngineRequired {Fet stil indikerar obligatoriska fält; övriga fält är frivilliga} 
translate W EngineNameInUse {Det finns redan en motor med namnet %s. Spara den här som %s?}
translate W EngineProtocol {Kommunikationsprotokoll}
translate W EngineNotation {Notering av rörelserna}
translate W EngineFlipEvaluation {Flip utvärdering perspektiv}
translate W EngineShowLog {Visa kommunikationslogg}
translate W EboardGuideReplay {E-board: guidad repris}
translate W EboardGuideReplayTip {När du har gjort draget tänds brädet, gå vidare till spelets nästa drag}
translate W EboardGuidePause {E-board: pausa innan nästa drag (sekunder)}
translate W EboardGuidePauseTip {Dags att tänka efter efter att du gjort ett drag, innan tavlan tänder nästa}
translate W EboardGuidePauseAnnotated {E-board: stanna vid kommenterade drag}
translate W EboardGuidePauseAnnotatedTip {När ett drag har ett kommentar- eller anteckningsmärke (!!, !, !?, ?!, ?, ??), vänta på Framåt innan du tänder nästa drag}
translate W EngineNetworkd {Acceptera fjärranslutningar}
translate W EngineSelect {Välj den aktuella motorn}
translate W EngineAddLocal {Lägg till en lokal motor}
translate W EngineAddRemote {Lägg till en fjärrmotor}
translate W EngineReload {Ladda om den nuvarande motorn}
translate W EngineClone {Skapa en kopia av den aktuella motorn}
translate W EngineDuplicate {Duplicera}
translate W EngineDelete {Ta bort den aktuella motorn}
translate W EngineOpenWindow {Öppna motorfönstret}
translate W EngineShortcut {Genväg}
translate W EngineShortcutNone {Ingen}
translate W EngineShortcutWindow {Fönster %s (%s)}
translate W EngineShortcutKeys {Genvägstangenter}
translate W EngineShortcutKeysHelp {Välj nyckeln som startar varje motorfönster. Tryck på Ändra... och sedan på tangentkombinationen du vill ha. En nyckel som redan används av ett annat kommando nekas.}
translate W EngineShortcutChange {Ändra...}
translate W EngineShortcutReset {Återställ till F2 och F3}
translate W EngineShortcutPress {Tryck på den nya tangentkombinationen för Engine Window %s.\nEscape avbryts.}
translate W EngineShortcutInUse {Nyckeln %s används redan av ett annat kommando. Välj en annan.}
translate W EngineShortcutUnsafe {Välj en funktionstangent eller en tangentkombination som inkluderar Ctrl, Alt eller Kommando.}
translate W EngineShortcutReserved {Den nyckeln är reserverad av operativsystemet eller genom textredigering. Välj en annan.}

# PGN window menus:
menuText W PgnFile "Fil" 0
menuText W PgnFileCopy "Kopiera partiet till Clipbase" 0
menuText W PgnFilePrint "Skriv ut till..." 0
menuText W PgnFileClose "Stäng PGN-fönster" 0
menuText W PgnOpt "Presentation" 0
menuText W PgnOptColor "Färg" 0
menuText W PgnOptShort "Kort (3-raders) huvud" 0
menuText W PgnOptSymbols "Symbolbaserad kommentar" 1
menuText W PgnOptIndentC "Indragna kommentarer" 0
menuText W PgnOptIndentV "Indragna variationer" 7
menuText W PgnOptColumn "Spaltstil (ett drag per rad)" 1
menuText W PgnOptSpace "Utrymme efter dragnummer" 1
menuText W PgnOptStripMarks "Avlägsna koder för färgade fält och pilar" 1 
menuText W PgnOptBoldMainLine "Använd Fet Text för Huvudvariationsdrag" 4
menuText W PgnOptCenter "Centrera aktuellt drag" 7
menuText W PgnColor "Färger" 0
menuText W PgnColorHeader "Huvud..." 0
menuText W PgnColorAnno "Noteringar..." 0
menuText W PgnColorComments "Kommentarer..." 0
menuText W PgnColorVars "Variationer..." 0
menuText W PgnColorBackground "Bakgrund..." 0
menuText W PgnColorMain "Huvudvariation..." 0
menuText W PgnColorCurrent "Aktuellt drag bakgrund..." 1
menuText W PgnHelp "Hjälp" 0
menuText W PgnHelpPgn "PGN-hjälp" 0
menuText W PgnHelpIndex "Index" 0
translate W PgnWindowTitle {PGN-version av partiet %u} 

# Notation pane (PGN window) button tooltips:
translate W TBLookupTooltip {Tablebase Lookup på Lichess}
translate W LichessEvalTooltip {Lichess molnutvärdering för aktuell position}
translate W LichessUploadTooltip {Ladda upp spelet till Lichess.org}
translate W ChessComTooltip {Öppna spel i Chess.com analystavla}
translate W ChessDBTooltip {Öppna aktuell position i ChessDB.cn}
translate W LichessOpenExTooltip {Lichess Öppna Explorer för aktuell position}
translate W LichessMonitorTooltip {Pausa/återuppta liveuppdateringar}

# Crosstable window menus:
menuText W CrosstabFile "Fil" 0
menuText W CrosstabFileText "Skriv ut till textfil..." 9
menuText W CrosstabFileHtml "Skriv ut till HTML-fil..." 9
menuText W CrosstabFileClose "Stäng resultattabellsfönstret" 0
menuText W CrosstabEdit "Redigera" 0
menuText W CrosstabEditEvent "Evenemang" 0
menuText W CrosstabEditSite "Plats" 0
menuText W CrosstabEditDate "Datum" 0
menuText W CrosstabOpt "Presentation" 0
menuText W CrosstabOptAll "Alla-möter-alla" 0
menuText W CrosstabOptSwiss "Schweizer" 0
menuText W CrosstabOptKnockout "Knock Out" 0
menuText W CrosstabOptAuto "Auto" 1
menuText W CrosstabOptAges "Ålder i år" 8
menuText W CrosstabOptNats "Nationalitet" 0
menuText W CrosstabOptRatings "Rating" 0
menuText W CrosstabOptTitles "Titlar" 0
menuText W CrosstabOptBreaks "Tie-break poäng" 4
menuText W CrosstabOptDeleted "Inkludera raderade partier" 8 
menuText W CrosstabOptColors "Färg (endast Schweizer)" 0
menuText W CrosstabOptColumnNumbers "Numrerade kolumner (Endast alla-mot-alla)" 2 
menuText W CrosstabOptGroup "Gruppresultat" 0
menuText W CrosstabSort "Sortera" 0
menuText W CrosstabSortName "Namn" 0
menuText W CrosstabSortRating "Rating" 0
menuText W CrosstabSortScore "Resultat" 0
menuText W CrosstabColor "Färg" 0
menuText W CrosstabColorPlain "Ren text" 0
menuText W CrosstabColorHyper "Hypertext" 0
menuText W CrosstabHelp "Hjälp" 0
menuText W CrosstabHelpCross "Hjälp för resultattabell" 0
menuText W CrosstabHelpIndex "Hjälpindex" 0
translate W SetFilter {Bestäm filter}
translate W AddToFilter {Utöka filter}
translate W Swiss {Schweizer}
translate W Category {Kategori} 

# Opening report window menus:
menuText W OprepFile "Fil" 0
menuText W OprepFileText "Skriv ut till textfil..." 9
menuText W OprepFileHtml "Skriv ut till HTML-fil..." 9
menuText W OprepFileOptions "Alternativ..." 0
menuText W OprepFileClose "Stäng rapportfönstret" 0
menuText W OprepFavorites "Favoriter" 1 
menuText W OprepFavoritesAdd "Lägg till rapport..." 0 
menuText W OprepFavoritesEdit "Redigera favoritrapport..." 0 
menuText W OprepFavoritesGenerate "Skapa rapport..." 0 
menuText W OprepHelp "Hjälp" 0
menuText W OprepHelpReport "Hjälp för öppningsrapporter" 0
menuText W OprepHelpIndex "Hjälpindex" 0

# Header search:
translate W HeaderSearch {Sök i partihuvud}
translate W EndSideToMove {Sida vid draget vid slutet av partiet}
translate W GamesWithNoECO {Partier utan ECO-kod?}
translate W GameLength {Partilängd}
translate W FindGamesWith {Hitta flaggade partier}
translate W StdStart {Normal utgångsställning}
translate W Promotions {Förvandlingar}
translate W Variations {Variationer}
translate W Annotations {Noteringar}
translate W DeleteFlag {Raderingsflagga}
translate W WhiteOpFlag {Vits öppning}
translate W BlackOpFlag {Svarts öppning}
translate W MiddlegameFlag {Mittspel}
translate W EndgameFlag {Slutspel}
translate W NoveltyFlag {Nyhet}
translate W PawnFlag {Bondestruktur}
translate W TacticsFlag {Taktiska ställningar}
translate W QsideFlag {Damflygelsinitiativ}
translate W KsideFlag {Kungsflygelsinitiativ}
translate W BrilliancyFlag {Utmärkt parti}
translate W BlunderFlag {Bortsättningar}
translate W UserFlag {Användare}
translate W PgnContains {PGN innehåller text}
translate W PgnTag {Märka}
translate W TagContains {innehåller}
translate W TagValuesTip {Lista alla värden för denna tagg (till exempel alla kommentatorer) och antalet spel för var och en}
translate W TagValuesNone {Inget spel har taggen "%s".}
translate W TagValuesTotal {%1$s namn, %2$s spel}
translate W EcoCodesTotal {%1$s koder, %2$s spel}
translate W TagValuesWritten {Med text}
translate W TagValuesReplaceTip {Välj ett eller flera namn i listan och ersätt dem med detta}
translate W TagValuesConfirm {Ändra taggen "%1$s" för %2$s spel till "%3$s"?}
translate W Variant {Variant}
translate W Annotator {Kommentator}
translate W Cmnts {Bara kommenterade partier}

# Game list window:
translate W GlistNumber {Nummer}
translate W GlistWhite {Vit}
translate W GlistBlack {Svart}
translate W GlistWElo {Elo, vit}
translate W GlistBElo {Elo, svart}
translate W GlistEvent {Evenemang}
translate W GlistSite {Plats}
translate W GlistRound {Rond}
translate W GlistDate {Datum}
translate W GlistYear {År}
translate W GlistEDate {Startdatum}
translate W GlistResult {Resultat}
translate W GlistLength {Längd}
translate W GlistCountry {Land}
translate W GlistECO {ECO}
translate W GlistOpening {Öppning}
translate W GlistEndMaterial {Slutmaterial}
translate W GlistDeleted {Raderad}
translate W GlistFlags {Flaggor}
translate W GlistVars {Variationer}
translate W GlistComments {Kommentarer}
translate W GlistAnnos {Noteringar}
translate W GlistStart {Start}
translate W GlistGameNumber {Partinummer}
translate W GlistAverageElo {Medel-Elo}
translate W GlistRating {Rating}
translate W GlistFindText {Sök text}
translate W GlistMoveField {Drag}
translate W GlistEditField {Konfiguration}
translate W GlistAddField {Lägg till}
translate W GlistDeleteField {Ta bort}
translate W GlistWidth {Bredd}
translate W GlistAlign {Justering}
translate W GlistAlignL {Justera: vänster}
translate W GlistAlignR {Justera: höger}
translate W GlistAlignC {Justera: centrera}
translate W GlistColor {Färg}
translate W GlistSep {Separator}
translate W GlistCurrentSep {-- Aktuell --}
translate W GlistNewSort {Ny}
translate W GlistAddToSort {Lägg till}

# base sorting
translate W GsortSort {Sortera...}
translate W GsortDate {Datum}
translate W GsortYear {År}
translate W GsortEvent {Evenemang}
translate W GsortSite {Plats}
translate W GsortRound {Runda}
translate W GsortWhiteName {Vits namn}
translate W GsortBlackName {Svarts namn}
translate W GsortECO {ECO}
translate W GsortResult {Resultat}
translate W GsortMoveCount {Antal drag}
translate W GsortAverageElo {Medel-Elo}
translate W GsortCountry {Land}
translate W GsortDeleted {Borttagen}
translate W GsortEventDate {Evenemangsdatum}
translate W GsortWhiteElo {Vits Elo}
translate W GsortBlackElo {Svarts Elo}
translate W GsortComments {Kommentarer}
translate W GsortVariations {Variationer}
translate W GsortNAGs {Kommentarssymboler}
translate W GsortAscending {Stigande}
translate W GsortDescending {Sjunkande}
translate W GsortAdd {Lägg till}
translate W GsortStore {Spara}
translate W GsortLoad {Öppna}

# menu shown with right mouse button down on game list.
translate W GlistRemoveSelectedFromFilter {Ta bort valda spel från filter}
translate W GlistExportSelected {Exportera valda spel...}
translate W GlistRemoveThisGameFromFilter  {Ta bort detta parti från Filter}
translate W GlistRemoveGameAndAboveFromFilter  {Ta bort parti (och alla ovanför det) från Filter}
translate W GlistRemoveGameAndBelowFromFilter  {Ta bort parti (och alla nedanför det) från Filter}
translate W GlistDeleteGame {Ta tillbaka detta parti} 
translate W GlistDeleteAllGames {Ta bort alla partier i filtret} 
translate W GlistUndeleteAllGames {Ta tillbaka alla partier i filtret} 
translate W GlistMergeGameInBase {Lägg till parti i annan databas} 

# Maintenance window:
translate W DatabaseName {Databasnamn:}
translate W TypeIcon {Ikontyp:}
translate W NumOfGames {Partier:}
translate W NumDeletedGames {Raderade partier:}
translate W NumFilterGames {Partier i filter:}
translate W YearRange {Tidsperiod:}
translate W RatingRange {Ratingintervall:}
translate W Description {Beskrivning} 
translate W Flag {Flagga}
translate W CustomFlags {Anpassade flaggor}
translate W DeleteCurrent {Ta bort aktuellt parti}
translate W DeleteFilter {Ta bort partierna i filtret}
translate W DeleteAll {Ta bort alla partier}
translate W UndeleteCurrent {Återta aktuellt parti}
translate W UndeleteFilter {Återta partierna i filtret}
translate W UndeleteAll {Återta alla partier}
translate W DeleteTwins {Ta bort dubbletter}
translate W MarkCurrent {Markera aktuellt parti}
translate W MarkFilter {Markera partierna i filtret}
translate W MarkAll {Markera alla partier}
translate W UnmarkCurrent {Avmarkera aktuellt parti}
translate W UnmarkFilter {Avmarkera partierna i filtret}
translate W UnmarkAll {Avmarkera alla partier}
translate W Spellchecking {Rättstava}
translate W Players {Spelare}
translate W Events {Evenemang}
translate W Sites {Platser}
translate W Rounds {Ronder}
translate W DatabaseOps {Databashantering}
translate W ReclassifyGames {ECO-klassificera partier}
translate W CompactDatabase {Komprimera databasen}
translate W SortDatabase {Sortera databasen}
translate W AddEloRatings {Lägg till Elorating}
translate W AutoloadGame {Ladda partinummer automatiskt}
translate W StripTags {Avlägsna PGN-taggar}
translate W StripTag {Avlägsna taggar}
translate W Cleaner {Snygga till databasen}
translate W CleanerHelp {
Databasstädaren i Scid genomför allt det underhåll av databasen du väljer nedan på den aktiva databasen.

De nuvarande inställningarna i ECO-klassificering och Radera dubbletter kommer att appliceras om du väljer dessa åtgärder.
}
translate W CleanerConfirm {
När du väl startat Databasstädaren kan du inte avbryta den!

På en stor databas kan detta ta ett bra tag. Tidsåtgången beror på valda åtgärder och deras inställningar.

Ãr du säker på att du vill påbörja databasunderhållet nu?
}
# Twinchecker
translate W TwinCheckUndelete {att växla; "u" tar tillbaka båda)}
translate W TwinCheckprevPair {Tidigare par}
translate W TwinChecknextPair {Nästa par}
translate W TwinChecker {scidCommunity: Dublettpartikontrollerare}
translate W TwinCheckTournament {Partier i turnering:}
translate W TwinCheckNoTwin {Ingen dublett  }
translate W TwinCheckNoTwinfound {Ingen dublett detekterades för detta parti.\nFör att visa dubletter med detta fönster, måste du först använda "Ta bort dublettpartier..."-funktionen. }
translate W TwinCheckTag {Dela taggar...}
translate W TwinCheckFound1 {Scid hittade $result dublettpartier}
translate W TwinCheckFound2 { och ange deras borttagningsflaggor}
translate W TwinCheckNoDelete {Det finns inga partier i denna databas att ta bort.}
translate W TwinCriteria1 { Dina inställningar för att hitta dublettpartier är potentiellt sannorlika att\norsaka att icke-dublettpartier med liknande drag blir markerade som dubletter.}
translate W TwinCriteria2 {Det är rekommenderat att om du väljer "Nej" för "samma drag" och att du väljer "Ja" för Färger, Evenemang, Plats, Runda, År och Månads inställningar.\nVill du fortsätta och ta bort dubletter ändå? }
translate W TwinCriteria3 {Det är rekommenderat att du specificerar "Ja" för åtminstonde två av "samma plats", "samma runda" och "samma år" inställningar.\nVill du fortsätta och ta bort dubletter ändå?}
translate W TwinCriteriaConfirm {scidCommunity: Bekräfta dublettinställningar}
translate W TwinChangeTag "Ändra följande partitaggar:\n\n"
translate W AllocRatingDescription "Detta kommando kommer att använda den aktuella stavningskontrollfilen för att lägga till Elo-rating till partier i denna databas. Där en spelare inte har en aktuell rating men hans/hennes rating vid tiden för partiet är listat i stavningskontrollfilen, kommer denna rating att läggas till."
translate W RatingOverride "Skriv över existerande inte-noll rating?"
translate W AddRatings "Lägg till rating till:"
translate W AddedRatings {Scid lade till $r Elo-ratingar i $g partier.}

#Bookmark editor
translate W NewSubmenu "Ny undermeny"

# Comment editor:
translate W AnnotationSymbols  {Symboler:}
translate W NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate W Comment {Kommentar:}
translate W Format {Formatera}
translate W Bold {Djärv}
translate W Italic {Kursiv}
translate W Underline {Betona}
translate W TextColor {Textfärg...}
translate W CommentDefaultColor {Standardfärg för kommentar...}
translate W CommentFont {Font...}
translate W RemoveFormatting {Ta bort formatering}
translate W Family {Familj}
translate W Size {Storlek}
translate W FontSizeWarning {Teckenstorleken måste vara ett positivt heltal.}
translate W Green {Grön}
translate W Blue {Blå}
translate W Red {Röd}
translate W Brown {Brun}
translate W CustomColor {Anpassad färg...}
translate W InsertMark {Infoga symbol} 
translate W InsertMarkHelp {
Infoga/ta bort markering: Välj färg, typ av markering samt ruta.
Infoga/ta bort pil: Höger-klicka två rutor.
}

# Nag buttons in comment editor:
translate W GoodMove {Bra drag}
translate W PoorMove {Dåligt drag}
translate W ExcellentMove {Utmärkt drag}
translate W Blunder {Blunder}
translate W InterestingMove {Intressant drag}
translate W DubiousMove {Tveksamt drag}
translate W WhiteDecisiveAdvantage {Vit har en avgörande fördel}
translate W BlackDecisiveAdvantage {Svart har en avgörande fördel}
translate W WhiteClearAdvantage {Vit har en klar fördel}
translate W BlackClearAdvantage {Svart har en klar fördel}
translate W WhiteSlightAdvantage {Vit har en liten fördel}
translate W BlackSlightAdvantage {Svart har en liten fördel}
translate W WhiteCrushing {Vitt har en krossande fördel}
translate W BlackCrushing {Svart har en förkrossande fördel}
translate W Equality {Jämnvikt}
translate W Unclear {Oklar}
translate W Diagram {Diagram}
translate W OnlyMove {Bara flytta}
translate W ActiveEquality {Lika chanser, aktiv position}
translate W WhiteInitiative {Vit har initiativet}
translate W BlackInitiative {Svart har initiativet}
translate W WhiteAttack {Vit har attacken}
translate W BlackAttack {Svart har attacken}
translate W BetterIs {Bättre är}
translate W WorseMove {Sämre drag}
translate W EquivalentMove {Motsvarande drag}

# Board search:
translate W BoardSearch {Positionssökningar}
translate W FilterOperation {Hantering av aktuellt filter:}
translate W SearchAllOpenDatabases {Alla öppna databaser}
translate W SearchAllSkipped {Sökningen avbröts efter ett fel. %d öppna databas(er) söktes inte.}

# Choosing the databases a search runs on:
translate W SelectDatabases {Databaser}
translate W DBSelectTitle {Databaser att söka i}
translate W SelectDBPreset {Förinställa:}
translate W DBColumnName {Namn}
translate W DBColumnStatus {Status}
translate W DBColumnGames {Spel}
translate W DBColumnMemory {Minne}
translate W DBColumnFile {Fil}
translate W DBColumnFolder {Mapp}
translate W DBStatusOpen {Öppna #%s}
translate W DBStatusClosed {Inte öppen}
translate W DBSelectNone {Ingen databas har valts}
translate W DBSelectOne {%s (Databas %s)}
translate W DBSelectOneClosed {%s (ej öppen)}
translate W DBSelectMany {%s databaser — %s inte öppna}
translate W DBSelectPicked {%s vald — %s inte öppen}
translate W DBSelectSearchMany {Söker i %s databasers filter.}
translate W DBSelectFailedOpen {%s databas(er) kunde inte öppnas och söktes inte: %s}
translate W DBSelectSets {Visningar}
translate W DBSelectSetsHint {En vy visar och sökningsresultat över flera databaser. Sök igen inuti den för att förfina den.}
translate W DBSelectSet {Se}
translate W DBSelectSetUse {Sök i den här vyn}
translate W DBSelectSetClose {Närbild}
translate W MergedListTitle {Sammanslagen spellista}
translate W MergedViewTitle {Visa %s}
translate W MergedPrev {Föregående sida}
translate W MergedNext {Nästa sida}
translate W MergedStatus {%s databas, %s spel; visar %s}
translate W Number {Antal}
translate W MergedCopyPgn {Kopiera spel som PGN}
translate W MergedOneList {En lista som standard}
translate W MergedDatabases {Databaser (%s)}
translate W MergedPagerAuto {Auto (%s rader)}
translate W MergedPagerAll {Alla spel}
translate W MergedPagerCustom {Anpassad... %s}
translate W MergedPagerCustomAsk {Beställnings...}
translate W MergedPagerRows {Spel per sida:}
translate W MergedPagerPage {Sida %s av %s}
translate W MergedMembersTitle {Databaser}
translate W MergedMembersAdd {Lägg till databas...}
translate W MergedMembersRemove {Ta bort}
translate W MergedNoSet {Den här vyn är inte resultatet av en sökning, så den har inga databaser att redigera.}
translate W MergedChainGone {Sökningarna som gjorde detta vy är inte längre tillgängliga, så en databas kan inte bringas till samma resultat.}
translate W MergedReplay {Tillämpar sökningarna på %s}
translate W MergedStaleDatabase {En databas i denna lista stängdes. Sök igen för att uppdatera listan.}
translate W MergedFlagFailed {%s av %s spel kunde inte ändras: %s}
translate W SearchSetName {Visa %s · %s}
translate W DBPresetReplace {En förinställning med detta namn finns — Spara ersätter den.}
translate W DBPresetHint {Förfylld från de valda databaserna; redigera namnet för att spara en andra förinställning över samma databaser.}
translate W DBPresetDelete {Ta bort förinställningen "%s"?}
translate W SearchResultGone {Partiet som det här resultatet kommer från finns inte längre i den databasen.}
translate W FilterAnd {AND (Restriktivt filter)}
translate W FilterOr {OR (Ackumulativt filter)}
translate W FilterIgnore {IGNORE (Använd ej filter)}
translate W FilterInvert {Invertera}
translate W SearchType {Söktyp:}
translate W SearchBoardExact {Exakt position (alla pjäser på samma rutor)}
translate W SearchBoardPawns {Bönder (samma material, alla bönder på samma rutor)}
translate W SearchBoardFiles {Filer (samma material, alla bönder på samma filer)}
translate W SearchBoardAny {Obestämt (samma material, bönder och pjäser på valfria rutor)}
translate W SearchInRefDatabase {Sök i databas}
translate W LookInVars {Sök i variationer}

# Moves search:
translate W MovesSearchHint {SAN rör sig i ordning, t.ex. e4 e5 Nf3. "?" matchar varje enskilt drag.}
translate W LastMoveIsMate {Sista draget är kompis}

# Material search:
translate W MaterialSearch {Materialsökning}
translate W Material {Material}
translate W Patterns {Ställningar}
translate W Zero {Inga/-en}
translate W Any {Flera}
translate W CurrentBoard {Aktuell ställning}
translate W CommonEndings {Vanliga slutspel}
translate W CommonPatterns {Vanliga ställningar}
translate W MaterialDiff {Skillnad i material}
translate W squares {rutor}
translate W SameColor {Samma färg}
translate W OppColor {Motsatt färg}
translate W Either {Antingen eller}
translate W MoveNumberRange {Dragintervall}
translate W MatchForAtLeast {Träffa minst}
translate W HalfMoves {halvdrag}

# Common endings in material search:
translate W EndingPawns {Bondeslutspel}
translate W EndingRookVsPawns {Torn mot Bonde (Bönder)}
translate W EndingRookPawnVsRook {Torn och 1 Bonde mot Torn}
translate W EndingRookPawnsVsRook {Torn och Bonde (Bönder) mot Torn}
translate W EndingRooks {Torn mot Torn slutspel}
translate W EndingRooksPassedA {Torn mot Torn slutspel med en fri a-bonde}
translate W EndingRooksDouble {Dubbla Torn slutspel}
translate W EndingBishops {Löpare mot Löpare slutspel}
translate W EndingBishopVsKnight {Löpare mot Springare slutspel}
translate W EndingKnights {Springare mot Springare slutspel}
translate W EndingQueens {Dam mot Dam slutspel}
translate W EndingQueenPawnVsQueen {Dam och 1 Bonde mot Dam}
translate W BishopPairVsKnightPair {Två Löpare mot Två Springare mittspel}

# Common patterns in material search:
translate W PatternWhiteIQP {Vit Isolerad dambonde}
translate W PatternWhiteIQPBreakE6 {Vit Isolerad dambonde: d4-d5 brott mot e6}
translate W PatternWhiteIQPBreakC6 {Vit Isolerad dambonde: d4-d5 brott mot c6}
translate W PatternBlackIQP {Svart Isolerad dambonde}
translate W PatternWhiteBlackIQP {Vit Isolerad dambonde mot Svart Isolerad dambonde}
translate W PatternCoupleC3D4 {Vit c3+d4 Isolaterat Bondepar}
translate W PatternHangingC5D5 {Svart Hängande Bönder på c5 och d5}
translate W PatternMaroczy {Maroczy Center (med Bönder på c4 och e4)}
translate W PatternRookSacC3 {Tornoffer på c3}
translate W PatternKc1Kg8 {O-O-O mot O-O (Kc1 mot Kg8)}
translate W PatternKg1Kc8 {O-O mot O-O-O (Kg1 mot Kc8)}
translate W PatternLightFian {Ljus-Ruta Fianchetton (Löpare-g2 mot Löpare-b7)}
translate W PatternDarkFian {Mörk-Ruta Fianchetton (Löpare-b2 mot Löpare-g7)}
translate W PatternFourFian {Fyra Fianchetton (Löpare på b2,g2,b7,g7)}

# Game saving:
translate W SaveExtraTagsHint {Extra Taggar: (exempelformat: Annotator "Anand, V")}
translate W Today {Idag}
translate W ClassifyGame {Klassificera parti}

# Setup position:
translate W EmptyBoard {Töm brädet}
translate W InitialBoard {Utgångsställning}
translate W Chess960Position: {Chess960 position (0-959):}
translate W SideToMove {Färg vid draget}
translate W MoveNumber {Antal drag}
translate W Castling {Rockad}
translate W EnPassantFile {En Passant fil}
translate W ClearFen {Rensa FEN}
translate W PasteFen {Klistra in FEN}

translate W SaveAndContinue {Spara och fortsätt}
translate W DiscardChangesAndContinue {Ignorera ändringar\noch fortsätt}
translate W GoBack {Gå tillbaka}

# Replace move dialog:
translate W ReplaceMove {Ersätt drag}
translate W AddNewVar {Lägg till ny variation}
translate W NewMainLine {Ny huvudvariation}
translate W ReplaceMoveMessage {Det finns redan ett drag i denna ställning.

Du kan ersätta detta drag, och förlora samtliga följande, eller lägga till ditt drag som en ny variation.

(Om du stänger av "Fråga före ersätt drag" i Alternativ:Drag menyn slipper du denna fråga i framtiden.)}

# Make database read-only dialog:
translate W ReadOnlyDialog {Om du ger denna databas endast läsbar kan du inte göra några ändringar i den.
Inga partier kan sparas eller ersättas, och du kan inte ändra flaggor för raderbara partier.
Alla sorteringsinställningar eller ECO-klassificeringar kommer att vara temporära.

Du kan göra den skrivbar igen genom att helt enkelt stänga och öppna den igen.

Vill du verkligen ange att databasen endast ska vara läsbar?}

# Clear game dialog:
translate W ClearGameDialog {Detta parti har ändrats.

Vill du verkligen fortsätta och förlora ändringarna?
}

# Exit dialog:
translate W ExitDialog {Vill du verkligen avsluta Scid?}
translate W ExitUnsaved {De följande databaserna har osparade förändringar. Om du avslutar nu, kommer dessa förändringar att gå förlorade.} 

# Import window:
translate W PasteCurrentGame {Klistra in aktuellt parti}
translate W ImportHelp1 {Ange eller klistra in ett parti i PGN-format i området ovan.}
translate W ImportHelp2 {Eventuella felaktigheter kommer att anges här.}
translate W OverwriteExistingMoves {Skriv över existerande drag ?}

# ECO Browser:
translate W ECOAllSections {alla ECO avdelningar}
translate W ECOSection {ECO avdelning}
translate W ECOSummary {Sammanfattning för}
translate W ECOFrequency {Underkodsfrekvens för}

# Opening Report:
translate W OprepReportFor {Rapport för}
translate W OprepTitle {Öppningsrapport}
translate W OprepReport {Rapport}
translate W OprepGenerated {Skapad av}
translate W OprepStatsHist {Statistik och historik}
translate W OprepStats {Statistik}
translate W OprepStatAll {Rapporterade partier}
translate W OprepStatBoth {Båda med rating}
translate W OprepStatSince {Sedan}
translate W OprepOldest {De äldsta partierna}
translate W OprepNewest {De yngsta partierna}
translate W OprepPopular {Aktuell popularitet}
translate W OprepFreqAll {Frekvens totalt:   }
translate W OprepFreq1   {Under det senaste året: }
translate W OprepFreq5   {Under de 5 senaste åren: }
translate W OprepFreq10  {Under de 10 senaste åren: }
translate W OprepEvery {en gång var %u parti}
translate W OprepUp {ökat %u%s gentemot samtliga år}
translate W OprepDown {minskat %u%s gentemot samtliga år}
translate W OprepSame {ingen förändring gentemot samtliga år}
translate W OprepMostFrequent {Spelas mest av}
translate W OprepMostFrequentOpponents {Vanligaste motståndaren}
translate W OprepRatingsPerf {Rating och resultat}
translate W OprepAvgPerf {Genomsnittrating och resultat}
translate W OprepWRating {Vits rating}
translate W OprepBRating {Svarts rating}
translate W OprepWPerf {Vits resultat}
translate W OprepBPerf {Svarts resultat}
translate W OprepHighRating {Partierna med högst genomsnittsrating}
translate W OprepTrends {Resultattrender}
translate W OprepResults {Längd och frekvens}
translate W OprepLength {Partiets längd}
translate W OprepFrequency {Frekvens}
translate W OprepWWins {Vita vinster: }
translate W OprepBWins {Svarta vinster: }
translate W OprepDraws {Remier:      }
translate W OprepWholeDB {Hela databasen}
translate W OprepShortest {Kortaste vinster}
translate W OprepMovesThemes {Drag och teman}
translate W OprepMoveOrders {Dragordning för att nå rapportställningen}
translate W OprepMoveOrdersOne \
  {Ställningen nåddes bara genom en dragordning:}
translate W OprepMoveOrdersAll \
  {Det fanns %u dragordningar som ledde fram denna ställning:}
translate W OprepMoveOrdersMany \
  {Det fanns %u dragordningar som ledde fram denna ställning. De %u vanligaste är:}
translate W OprepMovesFrom {Drag från rapportställningen}
translate W OprepMostFrequentEcoCodes {De mest förekommande ECO-koderna}
translate W OprepThemes {Positionella teman}
translate W OprepThemeDescription {Temanfrekvens de första %u dragen av varje parti}
translate W OprepThemeSameCastling {Rockad på samma flygel}
translate W OprepThemeOppCastling {Rockad på olika flyglar}
translate W OprepThemeNoCastling {Ingen har gjort rockad}
translate W OprepThemeKPawnStorm {Bondestorm på kungsflygeln}
translate W OprepThemeQueenswap {Dambyte}
translate W OprepThemeWIQP {Isolerad vit dambonde} 
translate W OprepThemeBIQP {Isolerad svart dambonde}
translate W OprepThemeWP567 {Vit bonde på 5e/6e/7e raden}
translate W OprepThemeBP234 {Svart bonde på 2a/3e/4e raden}
translate W OprepThemeOpenCDE {Öppen c/d/e linje}
translate W OprepTheme1BishopPair {Endast den ena sidan har löparparet}
translate W OprepEndgames {Slutspel}
translate W OprepReportGames {Antal partier i rapporten}
translate W OprepAllGames    {Samtliga partier}
translate W OprepEndClass {Material i slutställningen}
translate W OprepTheoryTable {Teorisammanställning}
translate W OprepTableComment {Skapad från de %u högst rankade partierna.}
translate W OprepExtraMoves {Ytterligare antal drag i notförteckningen}
translate W OprepMaxGames {Maximalt antal partier i sammanställningen}
translate W OprepMergeMoves {Flyttgräns för sammanslagna spel}
translate W OprepMergeUnique {Slå endast samman unika spel}
translate W OprepViewHTML {Visa HTML}

# Player Report:
translate W PReportTitle {Spelarrapport} 
translate W PReportColorWhite {med de vita pjäserna} 
translate W PReportColorBlack {med de svarta pjäserna} 
translate W PReportMoves {efter %s} 
translate W PReportOpenings {Öppningar} 
translate W PReportClipbase {Töm Clipbase och kopiera liknande partier dit} 

# Piece Tracker window:
translate W TrackerSelectSingle {Vänsterklicka för att välja denna pjäs.} 
translate W TrackerSelectPair {Vänsterklicka för att välja denna pjäs; använd höger musknapp för att också välja den relaterade pjäsen.}
translate W TrackerSelectPawn {Vänsterklicka för att välja denna pjäs; använd höger musknapp för att välja alla åtta bönder.}
translate W TrackerStat {Statistik}
translate W TrackerGames {% partier med drag till rutan}
translate W TrackerTime {% tid på varje ruta}
translate W TrackerMoves {Drag}
translate W TrackerMovesStart {Ange vid vilket drag sökningen ska börja.}
translate W TrackerMovesStop {Ange vid vilket drag sökningen ska sluta.}

# Game selection dialogs:
translate W SelectAllGames {Alla partier i databasen}
translate W SelectFilterGames {Endast partierna i filtret}
translate W SelectTournamentGames {Endast partierna i den aktuella turneringen}
translate W SelectOlderGames {Endast äldre partier}

# Delete Twins window:
translate W TwinsNote {Partier måste minst ha samma spelare för att kunna identifieras som dubbletter samt uppfylla andra kriterier du kan ange nedan. När dubbletter hittas raderas det kortare partiet. Tips: det bästa är att använda rättstavningen innan dubblettjämförelsen eftersom detta förbättrar möjligheten för upptäckt av dubbletter.}
translate W TwinsCriteria {Kriterium: Dubbletter måste ha...}
translate W TwinsWhich {Ange vilka partier som ska jämföras}
translate W TwinsColors {Samma färger?}
translate W TwinsEvent {Samma evenemang?}
translate W TwinsSite {Samma plats?}
translate W TwinsRound {Samma rond?}
translate W TwinsYear {Samma år?}
translate W TwinsMonth {Samma månad?}
translate W TwinsDay {Samma dag?}
translate W TwinsResult {Samma resultat?}
translate W TwinsECO {Samma ECO-kod?}
translate W TwinsMoves {Samma drag?}
translate W TwinsPlayers {Jämför spelarnas namn:}
translate W TwinsPlayersExact {Exakt kopia}
translate W TwinsPlayersPrefix {Endast de 4 första bokstäverna}
translate W TwinsWhen {När dubbletter tas bort}
translate W TwinsSkipShort {Ignorera alla partier som är kortare än 5 drag?}
translate W TwinsUndelete {Återta alla partier först?}
translate W TwinsSetFilter {Filtrera alla borttagna dubbletter?}
translate W TwinsComments {Spara alltid partier med kommentarer?}
translate W TwinsVars {Spara alltid partier med variationer?}
translate W TwinsDeleteWhich {Ange vilket parti som ska tas bort:} 
translate W TwinsDeleteShorter {Det kortare partiet} 
translate W TwinsDeleteOlder {Partiet med lägst nummer} 
translate W TwinsDeleteNewer {Partiet med högst nummer} 
translate W TwinsDelete {Ta bort partier}

# Name editor window:
translate W NameEditType {Typ av namn att redigera}
translate W NameEditSelect {Partier att redigera}
translate W NameEditReplace {Ersätt}
translate W NameEditWith {med}
translate W NameEditMatches {Matchar: Tryck Ctrl+1 till Ctrl+9 för att välja}
translate W NameEditWildcard {Jokertecken för namn: * = alla tecken (1* = börjar med 1, *Whelan = slutar med Whelan)}

# Check games window:
translate W CheckGames {Kontrollera partier}
translate W CheckGamesWhich {Kontrollera partier}
translate W CheckAll {Alla partier}
translate W CheckSelectFilterGames {Bara partier i filter}

# Classify window:
translate W Classify {Klassificera}
translate W ClassifyWhich {ECO-klassificera vilka partier?}
translate W ClassifyAll {Alla partier (skriv över gamla ECO-koder)}
translate W ClassifyYear {Alla partier spelade under det senaste året}
translate W ClassifyMonth {Alla partier spelade den senaste månaden}
translate W ClassifyNew {Endast partier som ännu ej klassificerats}
translate W ClassifyCodes {ECO-koder som ska användas}
translate W ClassifyBasic {Enbart standardkoder ("B12", ...)}
translate W ClassifyExtended {Scidextensioner ("B12j", ...)}
translate W ClassifyResult {ECO-klassificering klar: $resultatspel uppdaterade.}

# Compaction:
translate W NameFile {Namnfil}
translate W GameFile {Partifil}
translate W Names {Namn}
translate W Unused {Ej använd}
translate W SizeKb {Storlek (kb)}
translate W CurrentState {Aktuell status}
translate W AfterCompaction {Efter komprimering}
translate W CompactNames {Namn, komprimera namnfil}
translate W CompactGames {Partier, komprimera partifil}
translate W NoUnusedNames "Det finns inga oanvända namn, så namnfilen är redan fullt komprimerad."
translate W NoUnusedGames "Partifilen är redan fullt komprimerad."
translate W GameFileCompacted {Partifilen för databasen blev komprimerad.}

# Sorting:
translate W SortCriteria {Kriterium}
translate W AddCriteria {Lägg till kriterium}
translate W CommonSorts {Normal sortering}
translate W Sort {Sortering}

# Exporting:
translate W AddToExistingFile {Lägg till partier till en existerande fil?}
translate W ExportComments {Exportera kommentarer?}
translate W ExportVariations {Exportera variationer?}
translate W IndentComments {Dra in kommentarer?}
translate W IndentVariations {Dra in variationer?}
translate W ExportColumnStyle {Kolumnstil (ett drag per rad)?}
translate W ExportSymbolStyle {Symbolbaserade kommentarer:}
translate W ExportStripMarks {Avlägsna koder för fält och pilar från kommentarerna?} 
translate W OptionsExportEol {Radslut:}
translate W OptionsExportEolNative {Inföding}
translate W OptionsPGNExport {PGN-export}
translate W OptionsTagOrderIntro {Ordning av de återstående PGN-taggarna när du skriver ett spel. Seven Tag Roster skrivs alltid först, enligt PGN-standarden.}
translate W OptionsTagOrderStr {Seven Tag Roster (fast): Event, Site, Date, Round, White, Black, Result}
translate W OptionsTagOrderWhite {Vitt betyg}
translate W OptionsTagOrderBlack {Svart betyg}
translate W OptionsTagOrderOthers {Andra taggar}
translate W OptionsTagOrderSort {Sortera andra taggar i alfabetisk ordning (annars originalordning)}
translate W Up {Upp}
translate W Down {Ner}

# Goto game/move dialogs:
translate W LoadGameNumber {Ange partiets nummer:}
translate W GotoMoveNumber {Gå till drag nummer:}

# Copy games dialog:
translate W CopyAllGames {Kopiera alla spel till}
translate W CopyGames {kopiera partier}
translate W CopyConfirm {
 Vill du verkligen kopiera
 de [::utils::thousands $nGamesToCopy] filtrerade partierna
 ur databasen "$fromName"
 till databasen "$targetName"?
}
translate W CopyErr {Kan ej kopiera partier}
translate W CopyErrSource {källdatabasen}
translate W CopyErrTarget {måldatabasen}
translate W CopyErrNoGames {har inga partier i filtret}
translate W CopyErrReadOnly {kan bara läsas}
translate W CopyErrNotOpen {är ej öppen}

# Colors:
translate W LightSquares {Ljusa fält}
translate W DarkSquares {Mörka fält}
translate W PickColorFromScreen {Välj färg från skärmen}
translate W SaveCurrentColors {Spara aktuella färger}
translate W SaveCurrentColorsHint {Lägg till de aktuella brädfärgerna i förinställningslistan}
translate W RemoveSavedColor {Ta bort denna sparade färgförinställning}
translate W ColorPresetExists {Dessa färger är redan sparade som förinställning %d}
translate W SelectedSquares {Valda fält}
translate W SuggestedSquares {Föreslagna fält}
translate W WhitePieces {Vita pjäser}
translate W BlackPieces {Svarta pjäser}
translate W WhiteBorder {Vit kantlinje}
translate W BlackBorder {Svart kantlinje}

# Novelty window:
translate W FindNovelty {Hitta nyhet}
translate W Novelty {Nyhet}
translate W NoveltyInterrupt {Nyhetssökningen avbröts}
translate W NoveltyNone {Inga nyheter hittades i detta parti}
translate W NoveltyHelp {
Scid kommer att försöka hitta det första draget som leder till en position som inte annars finns i denna databas eller i spelöppingsboken baserad på ECO.
}

# Sounds configuration:
translate W SoundsFolder {Ljudfilskatalog}
translate W SoundsFolderHelp {Katalogen ska ha filerna King.wav, a.wav, 1.wav, etc}
translate W SoundsTheme {Ljudtema}
translate W SoundsThemeDefault {Standard (Scid)}
translate W SoundsThemeHelp {Rörelse-/händelseljud kommer från det valda temat. För att lägga till ett anpassat tema, kopiera en mapp med dina egna ljud till temakatalogen.}
translate W SoundsAnnounceOptions {Inställningar för Dragannonsering}
translate W SoundsAnnounceNew {Annonsera nya drag när de görs}
translate W SoundsMoveSoundOnly {Flytta endast ljud (avaktivera meddelanden)}
translate W SoundsAnnounceForward {Annonsera drag när du går fram ett drag}
translate W SoundsAnnounceBack {Annonsera drag när du går fram eller tillbaka ett drag}
translate W SoundsAnnotationCues {Ljudsignaler för kommentarer (!!, !, !?, ?!, ?, ??) och kommentarer när du går framåt}
translate W SoundsSoundDisabled {Scid kunde inte hitta Snack-ljudpaketet vid start;\nLjudet är inaktiverat.}

# Upgrading databases:
translate W Upgrading {Uppdaterar}
translate W ConfirmOpenNew {
Denna databas är i ett gammal format (Scid 3) och kan inte öppnas i Scid 4, men en databas i det nya formatet (Scid 4) har redan skapats.

Vill du öppna den senare databasen istället?
}
translate W ConfirmUpgrade {
Denna databas är i ett gammalt format (Scid 3). En databas i det nyare formatet måste skapas innan den kan användas i Scid 4.

Genom att uppdatera skapas en databas i det nya formatet med samma innehåll; uppdateringen ändrar ingenting i den gamla databasen.

Detta kan ta ett tag men behöver bara göras en gång. Om du tycker att det tar alltför lång tid kan du avbryta processen.

Vill du uppdatera denna databas nu?
}

# Recent files options:
translate W RecentFilesMenu {Antal senast öppnade filer i Arkivmenyn}
translate W RecentFilesExtra {Antal senast öppnade filer i extra undermeny}

# My Player Names options:
translate W MyPlayerNamesDescription {Ange en lista på dina favoritspelare här nedanför. Skriv ett namn per rad. Jokertecken ("?", t ex, motsvarar ett enstaka tecken medan "*" står för flera tecken) är tillåtna.
Varje gång ett parti med en spelare vars namn står i denna lista öppnas kommer brädet automatiskt att vridas så att partiet visas från spelarens perspektiv.
} 

# Computer Tournament:
translate W configComp {Konfigurera turnering}
translate W Tournament {Turnering}
translate W Available {Tillgänglig}
translate W Selected {Vald}
translate W RoundRobin {Round Robin}
translate W Gauntlet {Gatlopp}
translate W CompGameNext {Nästa match:}
translate W TimeperGame {Tid per spel}
translate W TimeperMove {Tid per\Flytt}
translate W compStoreTime {Butikstid:}
translate W Clock {Klocka}
translate W compConcurrent {Samtidiga spel:}
translate W compShowBoards {Visa brädor}
translate W compCarousel {Karusellsystem}
translate W compSaveEval {Spara utvärdering}
translate W compCanceledGames {Inställda eller tidsgränsade spel:}
translate W Replay {Spela om}
translate W compStart {Start}
translate W compSave {Spara efter varje match}
translate W compStop {Stoppa efter aktens slut. spel}
translate W compRunning {Turneringen pågår}
translate W Restart {Starta om}
translate W compFinished {Turneringen avslutad}
translate W compStopped {Turneringen stoppas}
translate W compForceDraw {Tvinga oavgjort}
translate W compForceResign {Tvinga avgå}
translate W compAfterMove {Efter flytt:}
translate W compNumMoves {Antal drag:}
translate W compScoreLess {Poäng <:}
translate W compScoreGreater {Poäng >:}
translate W compRepeatReverse {Upprepa omvänt}

#Coach
translate W showblunderexists {visa blunder finns}
translate W showblundervalue {visa blundervärde}
translate W showscore {visa värdering}
translate W coachgame {tränarparti}
translate W white {vit}
translate W black {svart}
translate W both {båda}
translate W configurePlayEngine {Spela mot motor}
translate W UseChessClock {Använd schackklocka}
translate W Play {Spela}
translate W Noblunder {Ingen blunder}
translate W blunder {blunder}
translate W Noinfo {-- Ingen information --}
translate W moveblunderthreshold {drag är en blunder om förlust är större än}
translate W limitanalysis {begränsa schackmotors analystid}
translate W seconds {sekunder}
translate W Abort {Avbryt}
translate W Resume {Fortsätt}
translate W OutOfOpening {utanför öppning}
translate W NotFollowedLine {Du följde inte variationen}
translate W DoYouWantContinue {Vill du fortsätta ?}
translate W CoachIsWatching {Tränaren observerar}
translate W Ponder {Permanent tänkande}
translate W LimitELO {Begränsa ELO-styrka}
translate W DubiousMovePlayedTakeBack {Ett tveksamt drag spelades, vill du ta tillbaka det ?}
translate W WeakMovePlayedTakeBack {Ett svagt drag spelades, vill du ta tillbaka det ?}
translate W BadMovePlayedTakeBack {Ett dåligt drag spelades, vill du ta tillbaka det ?}
translate W Iresign {Jag ger upp}
translate W ResultSaved {Resultatet har sparats}
translate W yourmoveisnotgood {ditt drag är inte bra}
translate W EndOfVar {Slut på variation}
translate W Openingtrainer {Öppningstränare}
translate W DisplayCM {Visa kandidatdrag}
translate W DisplayCMValue {Visa kandidatdragens värden}
translate W DisplayOpeningStats {Visa statistik}
translate W ShowReport {Visa rapport}
translate W NumberOfGoodMovesPlayed {bra drag spelade}
translate W NumberOfDubiousMovesPlayed {tveksamma drag spelade}
translate W NumberOfMovesPlayedNotInRepertoire {drag spelade som inte finns i repetoar}
translate W NumberOfTimesPositionEncountered {gånger positionen påträffats}
translate W PlayerBestMove  {Tillåt bara bästa dragen}
translate W OpponentBestMove {Motståndare spelar bästa dragen}
translate W OnlyFlaggedLines {Bara markerade variationer}
translate W resetStats {Nollställ statistik}
translate W Repertoiretrainingconfiguration {Repetoartränings-konfiguration}
translate W Loadingrepertoire {Öppnar repetoar}
translate W Movesloaded {Öppnat drag}
translate W Repertoirenotfound {Repetoar hittades inte}
translate W Openfirstrepertoirewithtype {Öppna först en repetoardatabas med ikon/typ angivet på höger sida}
translate W Movenotinrepertoire {Drag finns inte i repetoar}
translate W PositionsInRepertoire {Positioner i repetoar}
translate W PositionsNotPlayed {Positioner inte spelade}
translate W PositionsPlayed {Positioner spelade}
translate W Success {Framgång}
translate W DubiousMoves {Tveksamma drag}
translate W OutOfRepertoire {Utanför repetoar}
translate W ConfigureTactics {Konfigurera taktik}
translate W ResetScores {Nollställ poäng}
translate W LoadingBase {Öppnar bas}
translate W Tactics {Taktik}
translate W ShowSolution {Visa lösning}
translate W NextExercise {Nästa övning}
translate W PrevExercise {Tidigare övning}
translate W StopTraining {Avbryt träning}
translate W Next {Nästa}
translate W ResettingScore {Nollställer poäng}
translate W LoadingGame {Öppnar parti}
translate W MateFound {Matt hittad}
translate W BestSolutionNotFound {Bästa lösningen hittades INTE !}
translate W MateNotFound {Matt hittades inte}
translate W ShorterMateExists {En kortare matt finns}
translate W ScorePlayed {Poäng spelad}
translate W Expected {förväntat}
translate W ChooseTrainingBase {Välj träningsbas}
translate W Thinking {Tänker}
translate W AnalyzeDone {Analys klar}
translate W WinWonGame {Vinn vunnet parti}
translate W TacticsEngineStartFail {Kunde inte starta taktikmotorn: %s}
translate W TacticsEngineGone {Taktikmotorn stannade: %s}
translate W TacticsNoAssessment {Motorn gav ingen bedömning för den här ställningen}
translate W Lines {Variationer}
translate W ConfigureUCIengine {Konfigurera UCI-schackmotor}
translate W SpecificOpening {Specifik öppning}
translate W StartNewGame {Starta nytt parti}
translate W Opening {Öppning}
translate W StartFromCurrentPosition {Starta från den aktuella positionen}
translate W ShowDigitalClock {Show digital clock}
translate W ClockFromGame {Start from the time recorded in the game}
translate W ClocksContinued {Clocks continued from the game}
translate W ClocksRestarted {Clocks restarted}
translate W FixedDepth {Fast sökdjup}
translate W Nodes {Noder} 
translate W Depth {Sökdjup}
translate W Time {Tid} 
translate W SecondsPerMove {Sekunder per drag}
translate W Engine {Schackmotor}
translate W TimeMode {Tidsmod}
translate W TimeBonus {Tid + bonus}
translate W TimeMin {min}
translate W TimeSec {sek}
translate W AllExercisesDone {Alla övningar gjorda}
translate W FindOpeningErrors {Hitta öppningsfel}
translate W MarkTacticalExercises {Markera taktiska övningar}
translate W UseBook {Använd bok}
translate W MultiPV {Flera variationer}
translate W Hash {Hashminne}
translate W OwnBook {Använd schackmotorbok}
translate W BookFile {Öppningsbok}
translate W AddScoreToShortAnnotations {Lägg till värdering till korta kommentarer}
translate W AddScoreToAllMoves {Lägg till poäng till alla drag}
translate W Export {Exportera}
translate W BookPartiallyLoaded {Bok delvis öppnad}
# Opening names used in tacgame.tcl
translate W Reti {Reti}
translate W English {Engelsk}
translate W d4Nf6Miscellaneous {1.d4 Nf6 Diverse}
translate W Trompowsky {Trompowsky}
translate W Budapest {Budapest}
translate W OldIndian {Gammalindisk}
translate W BenkoGambit {Benko-gambit}
translate W ModernBenoni {Modern Benoni}
translate W DutchDefence {Holländskt försvar}
translate W Scandinavian {Skandinaviskt}
translate W AlekhineDefence {Alekhines försvar}
translate W Pirc {Pirc}
translate W CaroKann {Caro-Kann}
translate W CaroKannAdvance {Caro-Kann Avancemang}
translate W Sicilian {Siciliansk}
translate W SicilianAlapin {Siciliansk Alapin}
translate W SicilianClosed {Stängd Siciliansk}
translate W SicilianRauzer {Siciliansk Rauzer}
translate W SicilianDragon {Siciliansk Drake}
translate W SicilianScheveningen {Siciliansk Scheveningen}
translate W SicilianNajdorf {Siciliansk Najdorf}
translate W OpenGame {Öppet parti}
translate W Vienna {Wiener}
translate W KingsGambit {Kungsgambit}
translate W RussianGame {Ryskt parti}
translate W ItalianTwoKnights {Italianskt/Tvåspringar}
translate W Spanish {Spanskt}
translate W SpanishExchange {Spanskt Avbytesvariant}
translate W SpanishOpen {Öpett Spanskt}
translate W SpanishClosed {Stängt Spanskt}
translate W FrenchDefence {Franskt Försvar}
translate W FrenchAdvance {Fransk Avancemang}
translate W FrenchTarrasch {Fransk Tarrasch}
translate W FrenchWinawer {Fransk Winawer}
translate W FrenchExchange {Fransk Avbytesvariant}
translate W QueensPawn {Dambonde}
translate W Slav {Slav}
translate W QGA {Antagen Damgambit}
translate W QGD {Avböjd Damgambit}
translate W QGDExchange {Avböjd Damgambit Avbytesvariant}
translate W SemiSlav {Semi-Slav}
translate W QGDwithBg5 {Avböjd Damgambit med Bg5}
translate W QGDOrthodox {Avböjd Damgambit Ortodox}
translate W Grunfeld {Grünfeld}
translate W GrunfeldExchange {Grünfeld Avbytesvariant}
translate W GrunfeldRussian {Grünfeld Ryskt}
translate W Catalan {Catalan}
translate W CatalanOpen {Öppen Catalan}
translate W CatalanClosed {Stängd Catalan}
translate W QueensIndian {Damindiskt}
translate W NimzoIndian {Nimzo-Indiskt}
translate W NimzoIndianClassical {Nimzo-Indiskt Klassiskt}
translate W NimzoIndianRubinstein {Nimzo-Indiskt Rubinstein}
translate W KingsIndian {Kungsindiskt}
translate W KingsIndianSamisch {Kungsindiskt Sämisch}
translate W KingsIndianMainLine {Kungsindiskt Huvudvariation}

# FICS
translate W ConfigureFics {Konfigurera FICS}
translate W FICSGuest {Logga in som Gäst}
translate W FICSServerPort {Server-port}
translate W FICSServerAddress {IP-adress}
translate W FICSRefresh {Uppdatera}
translate W FICSTimesealPort {Timeseal-port}
translate W FICSSilence {Tystnad}
translate W FICSOffers {Erbjuder}
translate W FICSConsole {Konsol}
translate W FICSGames {Partier}
translate W FICSUnobserve {Sluta observera parti}
translate W FICSProfile {Visa din historik och profil}
translate W FICSRelayedGames {Återutsända partier}
translate W FICSFindOpponent {Hitta motståndare}
translate W FICSTakeback {Ta tillbaka}
translate W FICSTakeback2 {Ta tillbaka 2}
translate W FICSInitTime {Initialtid (minuter)}
translate W FICSIncrement {Inkrementering (sekunder)}
translate W FICSRatedGame {Ratingparti}
translate W FICSAutoColour {automatisk}
translate W FICSManualConfirm {bekräfta manuellt}
translate W FICSFilterFormula {Filtrera med formel}
translate W FICSIssueSeek {Sökfråga}
translate W FICSChallenge {Utmana}
translate W FICSAccept {acceptera}
translate W FICSDecline {avböj}
translate W FICSColour {färg}
translate W FICSSend {skicka}
translate W FICSConnect {Anslut}
translate W FICSdefaultuservars {Använd standardvariabler}
translate W FICSObserveconfirm {Vill du observera parti} 
translate W FICSpremove {Aktivera premove}
translate W FICSObserve {Observera}
translate W FICSRatedGames {Klassade spel}
translate W FICSUnratedGames {Oklassade spel}
translate W FICSRated {Betygsatt}
translate W FICSUnrated {Ej betygsatt}
translate W FICSRegisteredPlayer {Endast registrerade spelare}
translate W FICSFreePlayer {Endast gratis spelare}
translate W FICSNetError {Nätverksfel\Kan inte ansluta till}
translate W OptionsFICS {FICS}
translate W FICSTerminalColor {Terminalfärg}
translate W FICSTextColor {Textfärg}

# Game review

# Correspondence Chess Dialogs:
translate W CCDlgCGeneraloptions {Generella inställningar}
translate W CCDlgLoginName  {Inloggningsnamn:}
translate W CCDlgPassword   {Lösenord:}
translate W CCDlgShowPassword {Visa lösenord}

# Rotate the board (board context menu)
translate W IERotate  {Rotera}

translate W Board {Bräde}
translate W showGameInfo {Visa partiinformation}
translate W autoResizeBoard {Ändra storleken på brädet automatiskt}
translate W DockTop {Drag överst}
translate W DockBottom {Drag nederst}
translate W DockLeft {Drag till vänster}
translate W DockRight {Drag till höger}
translate W Undock {Avdocka}
translate W Dock {Docka}

# Switcher window
translate W AboutDatabase {Om denna databas}
translate W ChangeIcon {Ändra ikon...}
translate W NewGameListWindow {Nytt spellistafönster}
translate W LoadatStartup {Ladda vid start}

# Gamelist window
translate W ShowHideDB {Visa/dölj databaser}
translate W ChangeFilter {Byt filter}
translate W ChangeLayout {Ladda/Spara/Ändra sorteringskriterier och kolumnlayout}
translate W ShowHideStatistic {Visa/dölj statistik}
translate W BoardFilter {Visa endast spel som matchar den aktuella brädpositionen}
translate W CopyGameTo {Kopiera spelet till}
translate W FindBar {Hitta Bar}
translate W FindCurrentGame {Hitta aktuellt spel}
translate W DeleteGame {Ta bort spelet}
translate W UndeleteGame {Återställ spel}
translate W ResetSort {Återställ sortering}
translate W LayoutExists {Layouten '%s' finns redan.}
translate W ConfirmDeleteLayout {Är du säker på att du vill ta bort layouten '%s'?}
translate W NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate W ConfirmStripGames {Vill du ta bort kommentarer och varianter från %d valda spel?}

translate W ConvertNullMove {Konvertera null-drag till kommentarer}
translate W ExportNagComments {Skriv symboler Lichess ignorerar (bättre drag, sämre drag...) som kommentarer}
translate W SetupBoard {Installationsbräda}
translate W Rotate {Rotera}
translate W SwitchColors {Byt färger}
translate W FlipBoard {Blädderbräda}
translate W Board3D {3D-bräda}
translate W Board3DReset {Återställa}
translate W Board3DResetTip {Återställ kameran till standardvyn}
translate W Board3DZoomIn {Zooma in}
translate W Board3DZoomOut {Zooma ut}
translate W Board3DDragToRotate {Dra för att rotera}
translate W Board3DScrollToZoom {Bläddra för att zooma}
translate W ImportPGN {Importera PGN-spel}
translate W ImportingFiles {Importera PGN-filer till}
translate W ImportingFrom {Importerar från}
translate W ImportingIn {Importera spel till}
translate W ChessBaseDatabases {ChessBase databaser}
translate W ExportToChessBase {Exportera till ChessBase}
translate W ChessBaseExportNote {Skapar en ChessBase-databas i 2CBH-formatet, som öppnas i ChessBase 17 (2022) och senare.}
translate W ExportingTo {Exporterar till}
translate W Exported {Exporterad}
translate W ExportLeftOut {Utelämnad kan ChessBase inte lagra dem: %d taggar, %d extra NAGs, %d rutor eller pilar som inte är gröna, gula eller röda.}
translate W ImportExportFolderTitle {Importera eller exportera databaser}
translate W SourceFolder {Källmapp:}
translate W DestinationFolder {Destinationsmapp:}
translate W KeepFolderStructure {Behåll mappstrukturen}
translate W KeepFolderStructureHelp {Varje undermapp i källan får samma undermapp i destinationen.}
translate W AllInOneFolder {Allt i en mapp}
translate W AllInOneFolderHelp {Varje databas går direkt in i målmappen; upprepade namn får _2, _3...}
translate W ConvertFolderNote {Varje .pgn-, .2cbh- och .cbh-fil, inklusive undermappar, blir en ny Scid-databas (.si5). Databaser som redan finns på destinationen lämnas orörda.}
translate W FolderImport {Import: PGN- och ChessBase-filer blir Scid-databaser}
translate W FolderExport {Export: Scid-databaser blir ChessBase-databaser (2CBH)}
translate W ExportFolderNote {Varje Scid-databas (.si5), inklusive undermappar, blir en ny ChessBase-databas (.2cbh). Databaser som redan finns på destinationen lämnas orörda.}
translate W Convert {Konvertera}
translate W ChooseBothFolders {Välj en befintlig källmapp och en befintlig målmapp.}
translate W AlreadyExistsSkipped {hoppade över, finns redan}
translate W CannotRemoveFile {Kunde inte ta bort en partiell databasfil:}
translate W ConvertFolderDone {Databaser skapade: %d, hoppade över: %d, misslyckades: %d.}
translate W PgnAndChessBase {PGN- och ChessBase-filer}
translate W ImportErrorsWarnings {Fel/varningar:}
translate W NoImportErrorsWarnings {utan fel eller varningar.}
translate W UseLastTag {Använd sista\nspelets taggar}
translate W Random {Slumpmässig}
translate W BackToMainline {Gå tillbaka till huvudlinjen}
translate W LeaveVariant {Lämna variant}
translate W Autoplay {Autouppspelning}
translate W ShowHideCoords {Visa/dölj koordinat.}
translate W ShowHideEvalBar {Visa/dölj utvärderingsfältet}
translate W ShowHideMaterial {Visa/dölj material}
translate W SelectMarker {Välj Markör}
translate W FullScreen {Helskärm}
translate W FilterStatistic {Filtrera statistik}
translate W MakeCorrections {Gör korrigeringar}
translate W Surnames {Efternamn}
translate W Ambiguous {Tvetydig}

#Preferences Dialog
translate W OptionsToolbar "Verktygsfält"
translate W OptionsBoard "Brädet"
translate W OptionsAnalysis {Analys}
translate W OptionsSearch {Söka}
translate W OptionsSearchKeepAbove {Håll sökfönster ovanför huvudfönstret}
translate W OptionsSearchCloseAfter {Stäng ett sökfönster efter en sökning}
translate W OptionsMisc {Övrigt}
translate W OptionsQuickFindOwnRow {Placera snabbsökningsfältet på sin egen rad}
translate W OptionsQuickFindOwnRowDesc {Visa snabbsökningsfältet på en separat rad under menyraden istället för bredvid Hjälp i den översta raden.}
translate W OptionsEvalBarRange {Utvärdering Bar Range}
translate W OptionsBoardSize "Brädstorlek"
translate W OptionsBoardPieces "Pjäsutseende"
translate W OptionsInternationalization "Internationalisering"
translate W OptionsTablebaseDir "Välj upp till 4 tabellbasmappar:"

# Evaluation bar
translate W BestMoveArrow "Bästa flytta pilen"
translate W NewLocalEngine "+ Ny motor..."

# Batch Annotate
translate W BatchAnnotate {Batchkommentar}
translate W BatchEngineSelection {Motorval}
translate W BatchChessEngine {Schackmotor:}
translate W BatchNumberOfInstances {Antal instanser:}
translate W BatchTimePerMove {Tid per drag (sek):}
translate W BatchAnnotateBlunders {Anteckna bara misstag}
translate W BatchBlunderThreshold {Blunder tröskel:}
translate W BatchVariationLength {Variationslängd (rörelser):}
translate W BatchOpeningBook {Öppningsbok}
translate W BatchUseBook {Använd bok}
translate W BatchAnnotateVariations {Anteckna variationer}
translate W BatchShortAnnotations {Korta anteckningar}
translate W BatchAddScoreToShort {Lägg till poäng till korta kommentarer}
translate W BatchClearOld {Rensa gamla kommentarer och varianter}
translate W BatchInitializingEngines {Initierar motorer...}
translate W BatchAnalyzingGames {Analyserar spel...}
translate W BatchProgress {Batch Annotera Framsteg}
translate W BatchComplete {Batch-anteckning klar!}
translate W BatchCancelled {Batch-anteckning avbröts}
translate W BatchStart {Start}
translate W BatchCancel {Avboka}
translate W BatchCompleted {avslutad}
translate W BatchGames {spel}
translate W BatchProcessed {bearbetas}
translate W BatchUnscoredPlies {halvdrag utan omdöme: %s}
translate W TablebaseWindow {Tabellbasfönster}
translate W TBWinMoves {--- Vinnande drag ---}
translate W TBDrawMoves {--- Rita rörelser ---}
translate W TBLossMoves {--- Förlorade drag ---}
translate W TBUnknownMoves {--- Okända drag ---}
translate W TBNoMoves {Inga lagliga drag hittades.}
translate W TBTooMany {För många bitar. Lichess bordsbas stöder upp till 7 delar.}
translate W TBQuerying {Frågar Lichess API...}
translate W TBError {Det gick inte att starta curl för att fråga Lichess.}
translate W TBQueryError {Ogiltigt svar från tablebase API.}
translate W TBNotFound {Positionen hittades inte i tabellbasen eller API-fel.}
translate W TBCategory {Positionskategori:}
translate W TBTrainingHidden {(Träningsläge; resultaten är dolda)}
translate W TBRefresh {Uppdatera}
translate W TBLookupTitle {Tabellbassökning}
translate W TBResultTitle {Lichess Slutspelstabellbasresultat}
translate W TBPosition {Placera:}
translate W TBBestMove {Bästa draget: %s}
translate W TBLookupFailed {Det gick inte att fråga tabellbasen: %s}
translate W TBEmptyResponse {Tabellbasen returnerade ett tomt svar.\n\nDetta betyder vanligtvis att begäran blockerades (proxy, brandvägg eller antivirus) eller att nätverksanslutningen misslyckades. Försök igen.}
translate W TBUnexpectedResponse {Oväntat svar från tabellbasen:}
translate W TBNoCategory {Kunde inte läsa tabellbassvaret (inget kategorifält):}
translate W TBWin {Denna position är **vinnande** för %s.}
translate W TBWinDTZ {Positionen kan vinnas i %s halvdrag till nästa fångst- eller bondedrag.}
translate W TBWinMate {Tvingad kompis i %s halvdrag.}
translate W TBLoss {Denna position är **förlorande** för %s (vinst för %s).}
translate W TBLossDTZ {%s kan vinna i %s halvdrag till nästa fångst- eller bondedrag.}
translate W TBLossMate {%s har en forcerad kompis i %s halvdrag.}
translate W TBDraw {Denna position är ett **oavgjort** med perfekt spel.}
translate W TBCursedWin {Denna position är en **förbannad vinst** för %s.}
translate W TBCursedWinWhy {Medan man vinner tekniskt, kommer 50-dragsregeln att uppnås före konvertering om inte motståndaren gör ett misstag.}
translate W TBBlessedLoss {Denna position är en **välsignad förlust** för %s.}
translate W TBBlessedLossWhy {Medan han förlorar tekniskt kan %s tvinga fram oavgjort enligt 50-dragsregeln med perfekt försvar.}
translate W TBMaybeWin {Denna position är en **sannolik vinst** för %s (delvis 8-mannaanalys).}
translate W TBMaybeWinWhy {Tabellbasanalysen är ofullständig för denna 8-mannaposition, men tillgängliga data tyder på en vinnande position.}
translate W TBMaybeLoss {Denna position är en **sannolik förlust** för %s (delvis 8-mannaanalys).}
translate W TBMaybeLossWhy {Tabellbasanalysen är ofullständig för denna 8-mannaposition, men tillgängliga data tyder på en förlorande position.}
translate W TBDistanceToConversion {Avstånd till konvertering: %s halva rörelser.}
translate W TBOutsideCoverage {Denna position är utanför bordsbastäckningen.}
translate W TBSyzygyWin {Denna position är **vinst** för %s, men 50-dragsregeln kan tillåta oavgjort.}
translate W TBSyzygyWinWhy {Tabellbasens avstånd till nästa fångst- eller bondedrag är avrundat, så det kan inte avgöra om vinsten kommer i tid.}
translate W TBSyzygyLoss {Denna position är **förlorande** för %s, men 50-dragsregeln kan tillåta oavgjort.}
translate W TBSyzygyLossWhy {Tabellbasens avstånd till nästa fångst- eller bondedrag är avrundat, så det kan inte avgöra om %s vinner i tid.}

# ICCF (International Correspondence Chess Federation)
menuText W ToolsTrainICCF "Spela på ICCF" 0 {Spela på ICCF}
translate W ICCFTitle {Spela på ICCF}
translate W ICCFLogin {Användarnamn}
translate W ICCFPassword {Lösenord}
translate W ICCFConnect {Ansluta}
translate W ICCFClose {Stäng}
translate W ICCFUpdateGames {Uppdatera spel}
translate W ICCFSendMoves {Skicka drag}
translate W ICCFEvaluate {Utvärdera}
translate W ICCFEvaluating {Utvärderar spel %s av %s...}
translate W ICCFEvaluated {Utvärderad: %s drag tillagda, %s hoppade över, %s misslyckades}
translate W ICCFEvaluateNoEngine {Ingen motor finns tillgänglig. Tilldela en motor till F2-genvägen i Configure Engines först.}
translate W ICCFYourMessage {Ditt meddelande}
translate W ICCFGameID {Spel}
translate W ICCFOpponent {Motståndare}
translate W ICCFEvent {Händelse}
translate W ICCFLastMove {Sista draget}
translate W ICCFSent {Skickat}
translate W ICCFYourMove {Ditt drag}
translate W ICCFOfferDraw {Erbjud remi}
translate W ICCFResign {Avgå}
translate W ICCFWaiting {Väntan}
translate W ICCFYourTurn {Din tur}
translate W ICCFCredentialsNeeded {Vänligen ange ditt ICCF-användarnamn och lösenord.}
translate W ICCFUpdating {Hämtar spel från ICCF-server...}
translate W ICCFGamesUpdated {Spel: %s tillagda, %s drag uppdaterade, %s uppdaterade}
translate W ICCFSendingMoves {Skickar flyttningar till ICCF-server...}
translate W ICCFMovesSent {Flyttningar skickade: %s lyckades, %s misslyckades}
translate W ICCFNoGamesFound {Inga spel hittades.}
translate W ICCFFilterError {Filterfel.}
translate W ICCFConnectionFailed {Det gick inte att ansluta till ICCF-servern. Kontrollera ditt nätverk.}
translate W ICCFAuthFailed {Autentiseringen misslyckades. Kontrollera ditt användarnamn och lösenord.}
translate W ICCFNeedUpdate {Vänligen tryck på "Uppdatera spel" först för att hämta aktuell speldata från servern.}
translate W ICCFNoDatabase {Ingen databas är för närvarande öppen. Öppna en databas först.}
translate W ICCFMyTime {Min klocka}
translate W ICCFOppTime {Opp klocka}
translate W ICCFDrawOffered {Dragning erbjuds}
# LSS (Lechenicher SchachServer)
menuText W ToolsTrainLSS "Spela på LSS" 0 {Spela på Lechenicher SchachServer}
translate W LSSTitle {Spela på LSS - Lechenicher SchachServer}
translate W LSSConfigure {Konfigurera LSS}
translate W LSSServer {LSS-server}
translate W LSSLogin {Användarnamn}
translate W LSSPassword {Lösenord}
translate W LSSConnect {Ansluta}
translate W LSSClose {Nära}
translate W LSSUpdateGames {Uppdatera spel}
translate W LSSSendMoves {Skicka drag}
translate W LSSEvaluate {Utvärdera}
translate W LSSEvaluating {Utvärderar spel %s av %s...}
translate W LSSEvaluated {Utvärderad: %s drag tillagda, %s hoppade över, %s misslyckades}
translate W LSSEvaluateNoEngine {Ingen motor finns tillgänglig. Tilldela en motor till F2-genvägen i Configure Engines först.}
translate W LSSGamesList {Spellista}
translate W LSSOpponentMessage {Motståndarens budskap}
translate W LSSYourMessage {Ditt meddelande}
translate W LSSGameID {Spel}
translate W LSSOpponent {Motståndare}
translate W LSSTime {Tid}
translate W LSSWhiteElo {WElo}
translate W LSSBlackElo {BElo}
translate W LSSEvent {Händelse}
translate W LSSLastMove {Sista draget}
translate W LSSSent {Skickat}
translate W LSSYourMove {Ditt drag}
translate W LSSOfferDraw {Erbjudandedragning}
translate W LSSResign {Avgå}
translate W LSSWaiting {Väntan}
translate W LSSYourTurn {Din tur}
translate W LSSCredentialsNeeded {Ange ditt LSS-användarnamn och lösenord.}
translate W LSSUpdating {Hämtar spel från LSS-server...}
translate W LSSGamesUpdated {Spel: %s tillagda, %s drag uppdaterade, %s uppdaterade}
translate W LSSSendingMoves {Skickar flyttningar till LSS-server...}
translate W LSSMovesSent {Flyttningar skickade: %s lyckades, %s misslyckades}
translate W LSSNoGamesFound {Inga spel hittades.}
translate W LSSFilterError {Filterfel.}
translate W LSSConnectionFailed {Det gick inte att ansluta till LSS-servern. Kontrollera ditt nätverk.}
translate W LSSAuthFailed {Autentiseringen misslyckades. Kontrollera ditt användarnamn och lösenord.}
translate W LSSNeedUpdate {Vänligen tryck på "Uppdatera spel" först för att hämta aktuell speldata från servern.}
translate W LSSNoDatabase {Ingen databas är för närvarande öppen. Öppna en databas först.}
translate W LSSGameNumber {LSS}
translate W LSSMyTime {Min tid}
translate W LSSOppTime {Upp tid}
translate W LSSDrawOffered {Dragning erbjuds}

# RTF Export and Import
translate W RtfExportTitle {Exportera till RTF-fil}
translate W RtfExportError {Fel vid export till RTF}
translate W RtfImportTitle {Importera RTF-fil}
translate W RtfImportError {Fel vid import av RTF-fil}
translate W RtfNotScidFile {Den här filen exporterades inte av scidCommunity med kommentarsformatering eller är skadad.}
translate W RtfImportSuccess {Spelet har importerats till urklippsdatabasen.}
translate W RtfImportSuccessMulti {%d spel har importerats till urklippsdatabasen.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate W ReviewProgressTitle {Granska framstegen}
translate W ReviewProgressIdle {Ingen recension körs}
translate W ReviewProgressGameOf {spel %s av %s}
translate W ReviewProgressEngineWindow {Motorfönster %s}
translate W ReviewProgressRapid {Snabbkommentar}
translate W FinishGameGameChanged {spelet ändrades medan Finish Game kördes; ingenting skrevs}
translate W FinishGameAtEnd {Avsluta Spelet börjar från slutet av huvudlinjen; gå till slutet av spelet först}
# CQL search:
translate W CQLQuery {CQL-fråga}
translate W CQLQueryHint {CQL-fråga, t.ex. cql() mate eller cql(:gamenumber 1 10) K. Ctrl+Enter söker.}
translate W CQLQueryEmpty {Ange en CQL-fråga innan du söker.}
translate W CQLSearchFailed {CQL-sökningen misslyckades:}
translate W CQLUnreadableGames {%d parti(er) kunde inte läsas}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate W NagLimitReached {This move already carries the maximum number of annotation symbols}

translate W StackTitle {Redigera stack}
translate W StackEdit {Redigera stack}
translate W StackChain {Kedja}
translate W StackWholeChain {Appliceras på hela kedjan}
translate W StackEvaluates {Utvärderar som}
translate W StackStep {Steg}
translate W StackOperator {Operatör}
translate W StackGroup {Grupp}
translate W StackUngroup {Dela upp gruppen}
translate W StackGroupNeeds {Gruppen avslutar steg som står i samma lista; dessa är inom olika parentes. Dela upp dem först.}
translate W StackMatchInverted {Match inverterad}
translate W StackNegate {Negera stack}
translate W StackApply {Applicera och kör igen}
translate W StackInvert {Invertera}
translate W StackInvertHint {komplement till resultatet ovan}
translate W StackRemoved {%s spel har tagits bort}
translate W StackRemovedOne {1 spel}
translate W StackRemove {Ta bort}
translate W StackNone {Ingenting tillämpas på hela kedjan.}
translate W StackNothing {Inget att köra om.}
translate W StackFreeTip {Inget att köra om: stegen före tipset finns redan där, i %s databaser.}
translate W StackRerun {Kör om %s av %s steg i %s databaser.}
translate W StackReplaying {Återapplicera stacken}
translate W StackReplayingBase {Återapplicerar stacken på %s}
translate W StackReapplying {Återtillämpar steg %s av %s: %s}
translate W StackEarlier {… %s tidigare}
translate W StackInvertLine {invertera hela resultatet}
translate W StackRemoveLine {ta sedan bort %s spel}
translate W StackRemoveLineOne {ta sedan bort 1 spel}
translate W StackHeader {Sök rubrik}
translate W StackPosition {Placera}
translate W StackCQL {CQL}
translate W StackTags {Taggar}
translate W MergedRemoveFromFilter {Ta bort från filtret}

# Download Manager
translate W DmTabEngines {Motorer}
translate W DmTabDatabases {Databaser}
translate W DmTabStudies {Studier}
translate W DmTabLocal {Lokal}
translate W DmTabCloud {Moln}
translate W DmTabOtherLucas {Annat (Lucas Chess)}
translate W DmTabEndgames {Slutspel}
translate W DmTabOpenings {Öppningar}
translate W DmTabMiddlegames {Mellanspel}
translate W DmTabGameCollections {Spelsamlingar}
translate W DmTabTournaments {Turneringsspel}
translate W DmDetails {Detaljer}
translate W DmOpenWebsite {Öppna webbplatsen}
translate W DmFilter {Filtrera}
translate W DmShowAvailOnly {Visa endast tillgänglig}
translate W DmLoadLocalEngine {Ladda lokal motor...}
translate W DmOpenLocalDb {Öppna lokal fil...}
translate W DmOpenLocalPgn {Öppna lokal PGN...}
translate W DmCloudHint {Lägg till en molnutvärderingstjänst till din motorlista för att analysera positioner direkt i motorfönstret (F2 / F3).}
translate W DmCloudEngine {Molnmotor}
translate W DmColName {Namn}
translate W DmColVersion {Version}
translate W DmColReleaseDate {Releasedatum}
translate W DmColOwner {Ägare}
translate W DmColSize {Storlek}
translate W DmColSource {Källa}
translate W DmColStatus {Status}
translate W DmColLucasElo {Lucas ELO-inställningar}
translate W DmColProvider {Leverantörs URL}
translate W DmColType {Typ}
translate W DmColGames {Spel}
translate W DmColPlayers {Spelare}
translate W DmColMethod {Metod}
translate W DmColTitle {Titel}
translate W DmColAuthor {Författare}
translate W DmStatusInstalled {Installerad}
translate W DmStatusAdded {Tillagd}
translate W DmStatusAvailable {Tillgänglig}
translate W DmStatusUnavailable {Inte tillgänglig}
translate W DmInstall {Installera}
translate W DmReinstall {Installera om}
translate W DmRemove {Ta bort}
translate W DmAdd {Tillägga}
translate W DmReady {Redo.}
translate W DmCancelling {Stoppar...}
translate W DmSelectItemHint {Välj ett objekt ovan för att se detaljer och installera.}
translate W DmBrowseLichess {Bläddra Lichess...}
translate W DmBrowseListudy {Bläddra i listan...}
translate W DmDirectImport {Importera med URL / ID eller Lichess Användarnamn}
translate W DmStudyUrlLabel {Studiens URL/ID:}
translate W DmImportUrl {Importera}
translate W DmLichessUserLabel {Lichess Användare:}
translate W DmFetchUser {Hämta}
translate W DmCloudAdded {Lade till molnmotor "%s".}
translate W DmCloudAddedMsg {Molnmotorn "%s" har lagts till i din motorlista.

Du kan öppna den från Verktyg > Konfigurera motorer eller direkt via knappen "Öppna motorfönster".}
translate W DmEngineInstalledMsg {Motorn "%s" har installerats och lagts till i din motorlista.

Plats: %s}
translate W DmLocalEngineLoadedMsg {Laddade den lokala UCI-motorn "%s" och la till den i din motorlista.

Plats: %s}
translate W DmRemoveConfirm {Ta bort "%s" från din motorlista?}
translate W DmRemoveConfirmFiles {Ta bort "%s" från din motorlista?

Klicka på Ja för att också ta bort den nedladdade motormappen på disken:
%s

Klicka på Nej för att ta bort endast förinställningen för motorlistan, eller på Avbryt för att behålla den.}
translate W DmRemoved {Tog bort "%s".}
translate W DmRemovedFolderLeft {Tog bort "%s" från din motorlista, men dess mapp kunde inte raderas (kör motorn fortfarande?). Du kan ta bort det själv:
%s}
translate W DmInstallFailed {Det gick inte att installera "%s":

%s}
translate W DmStudyUrlEmpty {Ange en Lichess studie-URL/ID (t.ex. https://lichess.org/study/ZkCxh0nB) eller en Listudy-studie-URL.}
translate W DmStudyUrlInvalid {Okänd studielänk eller ID. Klistra in en Lichess studie-URL/ID eller en Listudy-studie-URL (https://listudy.org/en/studies/...).}
translate W DmLichessUserEmpty {Ange ett Lichess användarnamn för att lista deras offentliga studier.}
translate W DmLichessUserNone {Inga offentliga studier hittades för Lichess användare "%s".}
translate W DmLichessUserFound {Laddade %d offentliga studier av %s.}
translate W DmCancelCloseConfirm {En nedladdning pågår för närvarande. Vill du stoppa det och stänga nedladdningshanteraren?}
}
# end of english.tcl


############################################################
#
# Swedish tip of the day
# Machine-translated scaffold - please review and correct.

set tips(W) {
  {
    scidCommunity har över 40 <a Index>hjälpsidor</a>, och i de flesta scidCommunity-fönster skapas hjälpsidan om det fönstret genom att trycka på <b>F1</b>-tangenten.
  }
  {
    Vissa scidCommunity-fönster (t.ex. spelinformationsområdet, databasen <a Switcher>switcher</a>) har en meny med höger musknapp. Prova att trycka på höger musknapp i varje fönster för att se om det har en och vilka funktioner som är tillgängliga.
  }
  {
    scidCommunity erbjuder dig mer än ett sätt att ange schackdrag, så att du kan välja vilket som passar dig bäst. Du kan använda musen (med eller utan rörelseförslag) eller tangentbordet (med eller utan slutförande av rörelse). Läs hjälpsidan <a Moves> för att skriva in schackdrag </a> för detaljer.
  }
  {
    Om du har några databaser som du öppnar ofta, lägg till ett <a Bookmarks>bokmärke</a> för var och en och sedan kommer du att kunna öppna dem snabbare med hjälp av bokmärkesmenyn.
  }
  {
    Du kan följa stora schackturneringar i realtid med funktionen <b>Open Lichess Tournament</b> i menyn <b>File</b>. scidCommunity kommer automatiskt att övervaka och uppdatera livespelen åt dig.
  }
  {
    Du kan se alla drag i det aktuella spelet (med eventuella variationer och kommentarer) genom att använda <a PGN>PGN-fönstret</a>. I PGN-fönstret kan du gå till valfri rörelse genom att klicka med vänster musknapp på den, eller använd mitten eller höger musknapp för att se en förhandsvisning av den positionen.
  }
  {
    Du kan kopiera spel från en databas till en annan genom att dra och släppa med vänster musknapp i fönstret <a Switcher>database switcher</a>.
  }
  {
    scidCommunity kan öppna PGN-filer, även om de är komprimerade med Gzip (med ett .gz-filnamnssuffix). PGN-filer öppnas skrivskyddat, så om du vill redigera en PGN-fil i scidCommunity, skapa en ny scidCommunity-databas och kopiera PGN-filspelen till den med hjälp av <a Switcher>database switcher</a>.
  }
  {
    Om du har en stor databas som du ofta använder med <a Tree>trädet</a>-fönstret, är det värt att välja <b>Fyll cachefil</b> från trädfönstret Arkiv-menyn. Detta kommer att komma ihåg trädstatistik för många vanliga öppningspositioner, vilket gör trädåtkomsten snabbare för databasen.
  }
  {
    Fönstret <a Tree>trädet</a> kan visa dig alla drag som spelas från den aktuella positionen, men om du också vill se alla dragorder som nådde denna position kan du hitta dem genom att generera en <a OpReport>öppningsrapport</a>.
  }
  {
    För att snabbt importera dina egna spel från onlinesajter, använd <b>Import my Lichess</b> eller <b>Import my chess.com</b> från menyn <b>File</b>. Ange bara ditt användarnamn och ett startdatum för att ladda ner dina spel med fullständig metadata.
  }
  {
    I fönstret <a GameList>spellistan</a> trycker du på vänster eller höger musknapp på rubriken för varje kolumn för att justera dess bredd.
  }
  {
    Med fönstret <a PInfo>spelarinformation</a> (klicka bara på ett av spelarnas namn i spelinformationsområdet under huvudfönstrets schackbräde för att öppna det), kan du enkelt ställa in <a Searches Filter>filtret</a> så att det innehåller alla spel av en viss spelare med ett visst resultat genom att klicka på valfritt värde som visas <red> i röd text </red>.
  }
  {
    När du studerar en öppning kan det vara mycket användbart att göra en <a Searches Board>brädesökning</a> med alternativet <b>Pawns</b> eller <b>Files</b> på en viktig öppningsposition, eftersom detta kan avslöja andra öppningar som når samma bondestruktur.
  }
  {
    I spelinformationsområdet (under schackbrädet) kan du trycka på höger musknapp för att skapa en meny för att anpassa den. Till exempel kan du få scidCommunity att dölja nästa drag, vilket är användbart för träning genom att spela i ett spel och gissa dragen.
  }
  {
    Om du ofta gör mycket databas <a Maintenance>underhåll</a> på en stor databas, kan du utföra flera underhållsjobb samtidigt med <a Maintenance Cleaner>cleaner</a>.
  }
  {
    <a PGN>PGN-fönstret</a> har snabbåtkomstknappar för att ladda upp ditt nuvarande spel till <b>Lichess.org</b> eller <b>Chess.com</b>. Detta gör att du omedelbart kan använda deras kraftfulla molnbaserade motoranalys och delningsfunktioner.
  }
  {
    Om du har en stor databas där de flesta spelen har ett EventDate och du vill ha spelen i datumordning, överväg att <a Sorting>sortera</a> det efter EventDate och sedan Event istället för Date och Event, eftersom detta kommer att hjälpa till att hålla spel i samma turnering med olika datum tillsammans (förutsatt att de alla har samma EventDate, förstås).
  }
  {
    Innan <a Maintenance Twins>tar bort tvillingspel</a>, är det en bra idé att <a Maintenance Spellcheck>stavningskontrollera</a> din databas eftersom detta kommer att göra det möjligt för scidCommunity att hitta fler tvillingar och markera dem för radering.
  }
  {
    <a Flags>Flaggor</a> är användbara för att markera databasspel med egenskaper som du kanske vill söka efter vid ett senare tillfälle, såsom bondstruktur, taktik, etc. Du kan söka efter flaggor med en <a Searches Header>header search</a>.
  }
  {
    För att hitta de mest framträdande spelen (med högt rankade motståndare) som når en viss position, öppna <a Tree>trädet</a>-fönstret och därifrån, öppna listan med bästa spel. Du kan till och med begränsa listan över bästa spel till att endast visa spel med ett visst resultat.
  }
  {
    Använd <b>chessdb Engine Tree</b>-knappen i <a PGN>PGN-fönstret</a> för att konsultera <b>ChessDB.cn</b> molndatabasen. Den innehåller miljarder föranalyserade positioner och datorutvärderingar för nästan alla öppningar.
  }
  {
    Ett bra sätt att studera en öppning med hjälp av en stor databas med spel är att aktivera träningsläget i <a Tree>trädet</a>-fönstret och sedan spela mot databasen för att se vilka linjer som förekommer ofta.
  }
  {
    Om du har två databaser öppna och vill se <a Tree>tree</a> statistik för den första databasen medan du undersöker ett spel från den andra databasen, tryck bara på <b>Lock</b>-knappen i trädfönstret för att låsa den till den första databasen och växla sedan till den andra basen.
  }
  {
    <a Tmt>turneringssökaren</a> är inte bara användbar för att hitta en viss turnering, utan kan också användas för att se vilka turneringar en viss spelare har tävlat i nyligen eller bläddra bland de bästa turneringarna som spelas i ett visst land.
  }
  {
    Det finns ett antal vanliga mönster definierade i <a Searches Material>Material/Pattern</a> sökfönstret som du kan ha nytta av för öppningar eller mellanspel.
  }
  {
    När du söker efter en viss materiell situation i sökfönstret <a Searches Material>Material/Pattern</a>, är det ofta användbart att begränsa sökningen till spel som matchar minst några halva drag för att eliminera spel där den sökta situationen bara inträffade kort.
  }
  {
    Om du når ett slutspel med 7 eller färre pjäser, klicka på knappen <b>Table Base</b> i <a PGN>PGN-fönstret</a> för att få perfekt analys från Lichess slutspelstabellbaser.
  }
  {
    Om du har en viktig databas som du inte vill ändra av misstag, välj <b>Read-only...</b> från menyn <b>File</b> efter att ha öppnat den, eller ändra dess filbehörigheter till att vara skrivskyddad.
  }
  {
    Om du använder XBoard eller WinBoard (eller något annat schackprogram som kan kopiera en schackposition i standard FEN-notation till klippbordet) och vill kopiera dess nuvarande schackposition till scidCommunity, är det snabbaste och enklaste sättet att välja <b>Kopiera position</b> från Arkiv-menyn i XBoard/WinBoard, sedan <b>Klistra in starttavlan</b> från menyn Redigera i scidCommunity.
  }
  {
    I en <a Searches Header>header-sökning</a> är namnen på spelare/evenemang/webbplatser/omgångar skiftlägesokänsliga och matchar var som helst i ett namn. Du kan välja att göra en skiftlägeskänslig jokerteckensökning istället (där "?" = valfritt tecken och "*" = noll eller fler tecken) genom att skriva in söktexten "inom citattecken". Skriv till exempel "*BEL" (med citattecken) i webbplatsfältet för att hitta alla spel som spelas i Belgien men inte Belgrad.
  }
  {
    Om du vill korrigera ett drag i ett spel utan att förlora alla drag som spelas efter det, öppna <a Import>Import</a>-fönstret, tryck på knappen <b>Klistra in aktuellt spel</b>, redigera det felaktiga draget och tryck sedan på <b>Import</b>.
  }
  {
    Om du har en ECO-klassificeringsfil laddad kan du gå till den djupaste klassificerade positionen i det aktuella spelet med <b>Identifiera öppning</b> i menyn <b>Spel</b> (genväg: Ctrl+Skift+D).
  }
  {
    Håll dig uppdaterad med de senaste spelen från hela världen genom att använda <b>Ladda ner TWIC Games</b> i menyn <b>Tools</b>. Den laddar ner och öppnar automatiskt den senaste veckovisa PGN från <b>The Week In Chess</b>.
  }
  {
    Om du vill kontrollera storleken på en fil eller dess datum för senaste ändring innan du öppnar den, använd <a Finder>filsökaren</a> för att öppna den.
  }
  {
    En <a OpReport>öppningsrapport</a> är bra för att lära dig mer om en viss position. Du kan se hur bra det får poäng, om det leder till frekventa korta dragningar och vanliga positionsteman.
  }
  {
    Du kan lägga till de vanligaste anteckningssymbolerna (!, !?, +=, etc) till det aktuella draget eller positionen med kortkommandon utan att behöva använda <a Comment>kommentarredigeraren</a> -- skriv till exempel "!" sedan på returtangenten för att lägga till ett "!" anteckningssymbol. Se hjälpsidan <a Moves>Ange schackdrag</a> för detaljer.
  }
  {
    Om du bläddrar i öppningar i en databas med <a Tree>trädet</a>, kan du se en användbar översikt över hur bra den aktuella öppningen har gjort poäng nyligen och mellan högt rankade spelare genom att öppna statistikfönstret (genväg: Ctrl+I).
  }
  {
    Efter a <a Searches>söka</a>, kan du enkelt bläddra igenom alla matchande spel genom att hålla nere <b>Ctrl</b> och trycker på <b>Upp</b> eller <b>Ner</b> för att ladda föregående eller nästa <a Searches Filter>filtrera</a> spel.
  }
  {
    Windows kan dockas genom att markera relevant post i alternativmenyn. Flikar kan dras och släppas från en anteckningsbok till en annan och läggas ut genom att högerklicka på flikwidgeten.
  }
}
