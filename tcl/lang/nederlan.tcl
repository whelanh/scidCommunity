#  nederlan.tcl:
#  Dutch language support for Scid.
#  Added by J.Kees Hofkamp.
#  Changes by J. Krabbenbos.
#  Changes by Leander Laruelle.
# Untranslated messages are marked with a "***" comment.

proc setLanguage_N {} {

# File menu:
menuText N File "Bestand" 0
menuText N FileNew "Nieuw..." 0 {Maak een nieuwe Scid database}
menuText N FileOpen "Openen..." 0 {Open een bestaande Scid database}
menuText N FileClose "Sluiten" 0 {Sluit de  actieve Scid database}
menuText N FileFinder "Bestandzoeker" 0 {Open het bestandszoekvenster}
menuText N FileBookmarks "Bladwijzers" 0 {Bladwijzer menu (sneltoets: Ctrl+B)}
menuText N FileBookmarksAdd "Toevoegen bladwijzer" 0 \
  {Bladwijzer naar huidige databasepartij en stelling}
menuText N FileBookmarksFile "Bladwijzer-bestand" 0 \
  {Maak een bladwijzerbestand voor de huidige partij en stelling}
menuText N FileBookmarksEdit "Wijzigen Bladwijzers..." 0 \
  {Bladwijzermenu's}
menuText N FileBookmarksList "Weergeven bladwijzerfolders als lijst" 0 \
  {Weergeven bladwijzerfolders als lijst, niet als submenu's}
menuText N FileBookmarksSub "Weergeven bladwijzerfolders als submenu's" 0 \
  {Weergeven bladwijzerfolders als submenu's, niet als lijst}
menuText N FileMaint "Onderhoud" 2 {Onderhoud Scid database}
menuText N FileMaintWin "Onderhoudsvenster" 2 \
  {Open/sluit het Scid onderhoudsvenster}
menuText N FileMaintCompact "Reorganiseer database..." 0 \
  {Reorganiseer database bestanden}
menuText N FileMaintClass "Partijen ECO-classificeren..." 10 \
  {Herbereken de ECO code van alle partijen}
menuText N FileMaintSort "Sorteren..." 0 \
  {Sorteer alle partijen in de database}
menuText N FileMaintDelete "Dubbels verwijderen..." 0 \
  {Vind dubbele partijen om ze te verwijderen}
menuText N FileMaintTwin "Dubbels-venster" 1 \
  {Open/bijwerken het dubbels-controle venster}
menuText N FileMaintName "Namen" 0 \
  {Corrigeer namen/spelling}
menuText N FileMaintNameEditor "Namen-bewerker" 6 \
  {Open/sluit het namen-correctie venster}
menuText N FileMaintNamePlayer "Corrigeer naam speler..." 15 \
  {Controleer spelling namen via het spellingcontrole bestand}
menuText N FileMaintNameEvent "Corrigeer naam evenement..." 15 \
  {Controleer spelling evenementen via spellingchecker bestand}
menuText N FileMaintNameSite "Corrigeer naam plaats..." 15 \
  {Controleer plaatsnamen via spellingchecker bestand}
menuText N FileMaintNameRound "Corrigeer ronde..." 10 \
  {Controleer rondenamen via spelling spellingchecker bestand}
menuText N FileReadOnly "Alleen lezen..." 7 \
  {Zet huidige database op alleen-lezen en voorkom veranderingen}
menuText N FileSwitch "Schakel naar andere  database" 0 \
  {Schakel naar een andere geopende database} 
menuText N FileOpenLichessTournament "Open Lichess-toernooi" 0 {Download en open live Lichess-toernooiuitzendingsspellen}
menuText N FileImportLichess "Importeer mijn Lichess" 0 {Importeer games vanuit uw Lichess-account}
menuText N FileImportChessCom "Importeer mijn chess.com" 0 {Importeer partijen vanuit uw chess.com-account}
menuText N FileExit "Einde programma" 0 {Einde Scid}
menuText N FileMaintFixBase "Repareer databank" 0 \
    {Probeer een corrupte databank te repareren}

# Edit menu:
menuText N Edit "Bewerken" 0
menuText N EditAdd "Nieuwe variant" 8 \
 {Voeg op dit punt een variant toe}
menuText N EditDelete "Variant verwijderen" 11 \
 {Verwijder een variant voor deze zet}
menuText N EditFirst "Maak hoofdvariant" 5 \
  {Maak deze variant de eerste in de lijst}
menuText N EditMain "Variatie op hoofdvariant" 13 \
   {Promoveerd de variant als hoofdvariant}
menuText N EditStrip "Verwijder analyse" 2 {Verwijder commentaar of varianten uit deze partij}
menuText N EditUndo "Ongedaan" 0 {Maak laatset verandering ongedaan}
menuText N EditRedo "Opnieuw uitvoeren" 0 {Voer de laatste spelwijziging opnieuw uit}
menuText N EditStripComments "Commentaar" 0 \
  {Verwijder alle commentaar en annotaties uit deze partij}
menuText N EditStripCommentsNotAnnos "Commentaar, geen annotaties" 0 \
  {Verwijder commentaar, maar behoud annotaties (NAG's) in deze partij}
menuText N EditStripVars "Varianten" 0 {Verwijder alle varianten uit deze partij}
menuText N EditStripAll "Opmerkingen en variaties" 0 \
  {Verwijder alle opmerkingen, annotaties en variaties uit dit spel}
menuText N EditStripBegin " Zetten vanaf begin " 1 \
  {Verwijder alle zetten vanaf begin van de partij} ;
menuText N EditStripEnd " Zetten tot het einde  " 0 \
  {Verwijder alle verdere zetten tot het einde van de partij} ;
menuText N EditReset "Klembord leegmaken" 0 \
  {Maak het klembord helemaal leeg}
menuText N EditCopy "Partij naar klembord" 7 \
  {Kopieer deze partij naar het klembord}
menuText N EditPaste "Partij vanuit klembord" 7 \
  {Plak actieve klembord-partij hier}
menuText N EditPastePGN "Plak de Klipbord tekst als  PGN partij..." 10 \
  {Interpreteer de Klipbord tekst als een partij  in PGN notatie en plak die hier} ;
menuText N EditNullMove "Nulbeweging" 0 {Een nulzet invoegen (een zet overslaan)}
menuText N EditSetup "Stelling opzetten..." 0 \
  {Kies een start-stelling voor de partij}
menuText N EditCopyBoard "Copieer stelling " 6 \
  {Copieer de huidige stelling in FEN notatie naar de tekst het tekst clibbord } ;
menuText N EditPasteBoard "Invoegen start stelling" 12 \
  {Maak de start stelling van de huidige tekst selectie (klembord)}
menuText N ConfigureScid "Voorkeuren..." 0 {Configureer alle opties voor SCID}

# Game menu:
menuText N Game "Partij" 0
menuText N GameNew "Partij leegmaken" 7 \
  {Maak partij leeg; sla veranderingen niet op}
menuText N GameFirst "Eerste partij laden" 5 {Laad de eerste gefilterde partij}
menuText N GamePrev "Vorige partij laden" 0 \
  {Laad vorige partij in het filter}
menuText N GameReload "Partij opnieuw laden" 7 \
  {Laad partij opnieuw; sla veranderingen niet op}
menuText N GameNext "Volgende partij laden" 3 \
  {Laad volgende partij in het filter}
menuText N GameLast "Laatste partij laden" 6 {Laad de laatste gefilterde partijd}
menuText N GameRandom "Laad willekeurige partij" 8 {Laad een willekeurige partij}
menuText N GameNumber "Laad partij nummer..." 12 \
  {Laad partijnummer:}
menuText N GameReplace "Partij overschrijven..." 11 \
  {Bewaar partij; overschrijf oude versie}
menuText N GameAdd "Partij toevoegen..." 7 \
  {Bewaar partij en voeg toe aan de database}
menuText N GameDelete "Spel verwijderen" 0 {Schakel de verwijdervlag van het huidige spel in of uit}
menuText N GameDeepest "Opening bepalen" 8 \
  {Ga naar de diepste stelling uit het ECO openingboek}
menuText N GameGotoMove "Zetnummer..." 0 \
  {Ga naar zetnummer .. in de partij}
menuText N GameNovelty "Vind nieuwtje..." 7 \
  {Vind de eerste zet in deze partij die nog niet eerder is gespeeld}
menuText N PlayTournament "Toernooi spelen..." 0 \
    {Speel een motortoernooi}

# Search Menu:
menuText N Search "Selecteren" 0
menuText N SearchQuickFind "Snel zoeken..." 0 {Zoekopdrachten, vensters, databases, openingen, zoekmachines, voorkeuren en hulp}
menuText N SearchReset "Alle partijen" 0 \
  {Reset filter en toon alle partijen}
menuText N SearchResetAll "Reset filters in alle geopende databases" 0 {Neem elk spel op in het filter van elke open database}
menuText N SearchNegate "Selectie omdraaien" 9 \
  {Draai filter om en toon de andere partijen uit de databse}
menuText N SearchCurrent "Zoek huidige stelling" 5 \
  {Zoek in database naar huidige stelling}
menuText N SearchHeader "Partijgegevens..." 5 \
  {Zoek op speciale informatie: speler, evenement enz.}
menuText N SearchMaterial "Materiaal/Kenmerken..." 0 \
  {Zoek op patroon: bord, materiaal enz.}
menuText N SearchMoves "Beweegt..." 0 {Zoek naar een reeks zetten in de hoofdlijn}
menuText N SearchCQL "CQL..." 0 {Zoeken met een Chess Query Language-query}
menuText N SearchComments "Zoek opmerkingen..." 0 {Zoek de commentaren van de games in het huidige filter}
menuText N SearchUsing "Zoekopties" 0 \
  {Zoek met gebruikmaking van opgeslagen opties}

# Windows menu:
menuText N Windows "Venster" 0
menuText N WindowsComment "Bewerk commentaar" 0 \
 {Open/sluit commentaar bewerkings venster}
menuText N WindowsGList "Toon alle partijen" 0 \
  {Open/sluit lijst met partijen}
menuText N WindowsPGN "PGN-venster" 0 \
 {Open/sluit het PGN-notatie venster}
menuText N WindowsPList "Spelervinder" 2 {Open/sluit de spelervinder} ;
menuText N WindowsTmt "Toernooi Zoeker" 2 {Open/sluit het toernooi zoekvenster}
menuText N WindowsSwitcher  "Database wisselen" 0 \
  {Open/sluit het database-wisselen venster}
menuText N WindowsMaint "Onderhoudsvenster" 5 \
  {Open/sluit het onderhoudsvenster}
menuText N WindowsECO "ECO Browser" 0 {Open/sluit het ECO browser venster}
menuText N WindowsStats "Statistiek" 0 \
  {Open/sluit het filter statieken-venster}
menuText N WindowsTree "Openingoverzicht" 0 {Open/sluit het Openingsoverzichtvenster}
menuText N WindowsBook "Boek Venster" 0 {Open/sluit het Boek venster}
menuText N WindowsCorrChess "Correspondentieschaak venster" 0 \
    {Open/sluit het correspondentieschaak venster}
menuText N WindowsGraph "Analyse grafiek" 0 {Open het grafiekvenster met de zettijden en evaluaties}
menuText N WindowsWebInterface "Webinterface" 0 {Start de webinterface en open deze in uw webbrowser (deze bedient uw basismap en recent gebruikte databases)}
menuText N WindowsWebStop "Stop de webinterface" 1 {Stop de webinterface}
menuText N WindowsPresentationBoard "Presentatiebord" 0 {Open/sluit een alleen-bordvenster dat het moederbord volgt, voor een projector of een tweede scherm}
menuText N WindowsPresentationFreeze "Presentatiebord bevriezen" 0 {Stop/hervat het presentatiebord, zodat u door het spel kunt navigeren zonder dat het publiek het ziet}
translate N PresentationFrozen {Frozen - het presentatiebord volgt niet}

menuText N WindowsEPD "EPD-venster..." 0 {Open een EPD-editor (positiebestand).}

# EPD window:
translate N EpdPasteAnal {Plak Analyse}
translate N EpdSortOpcodes {Sorteer opcodes}
translate N EpdAddPosition {Positie toevoegen}
translate N EpdFindPos {Vind positie in het spel}
translate N EpdAnalPosition {Analyseer posities...}
translate N EpdStripOpcodes {Strip-opcodes...}
translate N EpdAnnotateTime {Seconden per positie}
translate N EpdCountBestMoves {Tel de beste zetten}
translate N EpdSaveLog {Resultaten opslaan in bestand}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate N EpdAnalysisTitle {EPD-analyse}
translate N EpdAnalysisRunning {Er loopt al een andere EPD-analyse.}
translate N EpdAnalysisMinTime {De analysetijd moet minimaal 1 seconde bedragen.}
translate N EpdAnalysisStartFailed {Kan de analyse-engine niet starten: %s}
translate N EpdAnalysisError {EPD-analysefout: %s}
translate N EpdAnalysisStopped {De analyse is gestopt.}
translate N EpdAnalysisStopping {Stoppen...}
translate N EpdEngineNotStarted {de motor heeft de zoekactie niet gestart}
translate N EpdEngineNoResult {de motor gaf geen resultaat}
translate N EpdSearchAlreadyRunning {Er wordt al gezocht}
translate N EpdNoEngineConfigured {er is geen motor geconfigureerd}
translate N EpdOnlyUci {Alleen UCI-engines worden ondersteund}
translate N EpdEngineDisconnected {de motor losgekoppeld}
translate N EpdEngineNoAnswer {de motor antwoordde niet}
translate N EpdDontSave {Niet opslaan}
translate N EpdReadOnly {alleen-lezen}
translate N EpdAltered {gewijzigd}
translate N EpdNoMoves {geen bewegingen}
translate N positions {posities}
translate N EpdDeleteRow {Rij verwijderen}
translate N EpdCloseWarning {Dit EPD-bestand is gewijzigd.\nWilt u het opslaan?}
translate N EpdDeletePosition {Positie verwijderen}
translate N EpdCopyRecord {Kopieer opname}
translate N EpdPasteRecord {Plak record}

# Tools menu:
menuText N Tools "Gereedschappen" 0
menuText N ToolsConfigureEngines "Configureer motoren" 10 {Beheer de configuratie van motoren}
menuText N ToolsEngineWindow "Motorraam..." 0 {Open een schaakenginevenster}
menuText N ToolsCross "Kruistabel" 0 \
  {Toon toernooi-kruistabel voor huidige partij}
menuText N ToolsFilterGraph "Filter grafiek" 7 \
  {Openen/sluiten grafisch filter venster}
menuText N ToolsAbsFilterGraph "Abs. Filter Grafiek" 7 {Open/sluit het filter grafiek venster voor absolute waarden}
menuText N ToolsOpReport "Openingen rapportering" 0 \
  {Genereer een openingenrapport voor de huidige stelling}
menuText N ToolsOpenBaseAsTree "Open base als boom" 0   {Open een databank en gebruik ze in een boomvenster}
menuText N ToolsOpenRecentBaseAsTree "Open een recente databank als boom" 0   {Open een recente databank en gebruik ze in een boom venster}
menuText N ToolsTracker "Stuk Spoorvolger "  0 {Open het Stuk Spoorvolger venster}
menuText N ToolsTraining "Training"  0 {Training gereedschappen (taktiek, openingen,...) }
menuText N ToolsPlayVsEngine "Speel versus motor"  0 {Speel een spel tegen een schaakengine}
menuText N ToolsTrainOpenings "Openingen "  0 {Repertoriumtraining}
menuText N ToolsTrainTactics "Tactiek "  0 {Los tactische stellingen op }
menuText N ToolsTrainFindBestMove "Vind de beste zet"  0 {Vind de beste zet}
menuText N ToolsTrainFics "Speel op het internet"  0 {Speel of freechess.org}
menuText N ToolsEngineTournament "Motor toernooi"  0 {Start een toernooi tussen schaakmotoren}
menuText N ToolsTimeAnalysis "Tijdanalyse" 0 {Toon de kloktijdgrafiek voor het huidige spel}
menuText N ToolsBookTuning "Openingenboek afstemming " 0 {Openingenboek afstemming}
menuText N ToolsCtgConvert "Converteer CTG naar OBR..." 0 {Converteer een ChessBase CTG-boek naar een OpenBook Rich (.obr)-boek}
menuText N ToolsOpeningBuilder "Bouwer openen..." 0 {Voeg aan het open spel, vanuit de bordpositie, de repertoireregels toe om te bestuderen}
menuText N ToolsRapidAnnotate "Annoteer vanuit de scoregrafiek" 0 {Schrijf de evaluaties en annotaties van de enginescoregrafiek in het huidige spel (Ctrl+Shift+A)}
menuText N ToolsDownloadTWIC "Download TWIC-spelletjes" 0 {Download de nieuwste The Week In Chess (TWIC)-partijen}
menuText N ToolsConnectHardware "Verbind Hardware" 0 {Verbind externe hardware}

menuText N ToolsPInfo "Speler Informatie"  7 \
  {Open/wijzig het spelerinformatievenster}
menuText N ToolsPlayerReport "Speler Rapport ..." 3 \
  {Genereer een Speler Rapport} ;
menuText N ToolsRating "Elo Klassering geschiedenis" 0 \
  {Grafiek van de Elo Klassering van de twee spelers}
menuText N ToolsExpCurrent "Partij exporteren" 8 \
  {Exporteer huidige partij naar een bestand}
menuText N ToolsExpCurrentPGN "Partij in PGN-formaat exporteren..." 11 \
  {Schrijf huidige partij naar PGN-bestand}
menuText N ToolsExpCurrentHTML "Partij in HTML-formaat exporteren..." 11 \
  {Schrijf huidige partij naar HTML-bestand}
menuText N ToolsExpCurrentHTMLJS "Exporteer Partij naar een HTML en JavaScript Bestand..." 15 {Schrijf de huidige partij naar een HTML en JavaScript bestand}  
menuText N ToolsExpCurrentRTF "Game exporteren naar RTF-bestand..." 15 \
  {Schrijf het huidige spel naar een RTF-bestand met behoud van de commentaaropmaak}
menuText N ToolsExpFilter "Alle partijen in filter exporteren" 17 \
  {Exporteer alle geslecteerde partijen naar een bestand}
menuText N ToolsExpFilterPGN "Filter in PGN-formaat exporteren..." 10 \
  {Schrijf selectie naar PGN-bestand}
menuText N ToolsExpFilterHTML "Filter in HTML-formaat exporteren..." 10 \
  {Schrijf selectie naar HTML-bestand}
menuText N ToolsExpFilterHTMLJS "Exporteer Filter naar HTML en JavaScript Bestand..." 17 {Schrijf alle gefilterde partijen naar een HTML en JavaScript bestand}  
menuText N ToolsExpFilterRTF "Filter exporteren naar RTF-bestand..." 17 \
  {Schrijf alle gefilterde games naar een RTF-bestand met behoud van de commentaaropmaak}
menuText N ToolsExpFilterCB "Filter exporteren naar ChessBase..." 17 \
  {Schrijf alle gefilterde partijen naar een nieuwe ChessBase-database}
menuText N ToolsImportOne "Een PGN partij importeren..." 4 \
  {Importeer PGN partij}
menuText N ToolsImportFile "PGN database importeren..." 4 \
  {Importeer PGN bestand}
menuText N ToolsImportExportFolder "Een map met databases importeren/exporteren..." 0 \
  {Verander elk PGN- en ChessBase-bestand in een map in een Scid-database, of elke Scid-database in een ChessBase-database}
menuText N DbImportLumbra "Importeer Lumbra Gigabase" 7 {Importeer Lumbra's Gigabase in een nieuwe of open database en sla de games die al aanwezig zijn over}
menuText N DbImportAjedrezCorr "Ajedrez-correspondentie importeren" 8 {Download de correspondentiespellen van Ajedrez Data naar een nieuwe of open database en sla de spellen die al aanwezig zijn over}
menuText N DbImportAjedrezOTB "Ajedrez OTB importeren" 16 {Download de over-the-board-spellen van Ajedrez Data naar een nieuwe of open database en sla de spellen die al aanwezig zijn over}
menuText N DbImportMillionBase "MiljoenBase importeren" 7 {Download MillionBase 3.45 naar een nieuwe of open database en sla de games die al aanwezig zijn over}
menuText N ToolsDownloadManager "Beheerder downloaden..." 0 {Download-engines, cloud-engines, databases en onderzoeken}
menuText N FileImportRTF "RTF-game importeren..." 0 \
  {Importeer een game vanuit een RTF-bestand gemaakt door scidCommunity}
menuText N ToolsStartEngine1 "Start engine 1" 0  {Start engine 1}
menuText N ToolsStartEngine2 "Start engine 2" 0  {Start engine 2}
menuText N ToolsCaptureBoard "Huidig ??bord vastleggen..." 5  {Sla het huidige bord op als afbeelding.}

# Play menu
menuText N Play "Speel" 0
menuText N LichessPuzzles "Lichess-puzzels" 0 {Los Lichess-puzzels interactief op}
menuText N Woodpecker "Specht-methode" 0 {Train tactieken in cycli: dezelfde set, elke keer sneller}

# --- Correspondence Chess
menuText N CCResign "Geef op" 0 {Geef op (niet via e-mail)}
menuText N CCClaimDraw "Eis Remise" 0 {Stuur de zet op en eis remise (niet via eMail)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText N Options "Opties" 0
menuText N OptionsBoardGraphics "Vakken..." 0 {Selecteer textures voor de vakken}
translate N OptionsBGW {Selecteer het texture voor de vakken}
translate N OptionsBoardGraphicsText {Selecteer graphische bestanden voor de witte en de zwarte vakken:}
menuText N OptionsBoardNames "Mijn Spelersnamen ..." 0 {Bewerk mijn spelersnamen} ;
menuText N OptionsExport "Export" 1 {Wijzig tekst export opties}
menuText N OptionsExportPGNText "PGN-bestandstekst" 0
menuText N OptionsExportHTMLText "HTML-bestandstekst" 0
menuText N OptionsFonts "Lettertypes" 0 {Wijzig lettertype}
menuText N OptionsFontsRegular "Standaard" 0 {Wijzig het standaard lettertype}
menuText N OptionsFontsMenu "Menu" 0 {Wijzig het menu lettertype}
menuText N OptionsFontsSmall "Klein" 0 {Wijzig het kleine lettertype}
menuText N OptionsFontsTiny "Klein" 0 {Verander het kleine lettertype}
menuText N OptionsFontsFixed "Vaste grootte" 0 {Wijzig dit lettertype}
menuText N OptionsGInfo "Partij Informatie" 0 {Parij-informatie opties}
menuText N OptionsLanguage "Kies taal" 5 {Kies taal}
menuText N OptionsMovesTranslatePieces "Vertaal stukken" 0 {Vertaal de eerste letters van de stukken}
menuText N OptionsMovesHighlightLastMove "Markeer de laatste zet" 0 {Markeer de laatste zet}
menuText N OptionsMovesHighlightLastMoveDisplay "Toon Vakken" 0 {Toon de laatste zet markering}
menuText N OptionsMovesHighlightLastMoveWidth "Breedte" 0 {Variantdikte}
menuText N OptionsMovesHighlightLastMoveColor "Kleur" 0 {Varinatkleur}
menuText N OptionsMovesHighlightLastMoveArrow "Pijl tonen" 0 {Show Arrow with Highlight}
menuText N OptionsMovesHighlightLastMoveNag "Annotatiesymbolen tonen" 0
menuText N OptionsMovesHighlightLastMoveEval "Evaluatiesymbolen tonen" 0
menuText N OptionsMoves "Zetten" 0 {Wijzig optie voor zet-invoer}
menuText N OptionsGamelist "Spel lijst" 0 {Opties voor de spellijst}
menuText N OptionsMovesAnimate "Stuk Animatietijd " 1 \
  {Zet animatietijd van de stukkenbewegingen} ;
menuText N OptionsMovesDelay "Tijdinstelling voor auto-spelen" 10 \
  {Stel de tijd in voor het automatisch spelen van de zetten}
menuText N OptionsMovesCoord "Zet-ingave" 0 \
  {Accepteer de volgende manier van zetten invoeren ("g1f3")}
menuText N OptionsMovesSuggest "Toon hint" 0 \
  {Schakel hints aan of uit}
menuText N OptionsShowVarPopup "Toon het varianten venster" 0 {Toon al dan niet het varianten venster} 
menuText N OptionsRepetitionAlert "Herhalingswaarschuwingen" 0 {Een herhaalde positie aankondigen}
menuText N OptionsRepetitionOff "Uit" 0 {Kondig geen herhalingen aan}
menuText N OptionsRepetitionBanner "Banier" 0 {Laat een niet-blokkerende banner zien die vanzelf vervaagt}
menuText N OptionsRepetitionDialog "Pop-updialoog" 0 {Toon een modale dialoog die moet worden afgewezen}
translate N RepetitionTwice {2-voudige herhaling}
translate N RepetitionThreefold {Tekenen - 3-voudige herhaling}
menuText N OptionsMovesSpace "Voeg spaties toe na het zetnummer" 0 {Voeg spaties toe na het zetnummer}
menuText N OptionsMovesEngineMoveNumbers "Verplaats getallen in het enginevenster" 0 {Toon zetnummers op de regels van het Engine-venster}
menuText N OptionsMovesLichess "Lichess/ChessBase-formaat voor annotaties" 0 {Gebruik het Lichess/ChessBase-formaat voor vierkante markeringen en pijlen}
menuText N OptionsMovesKey "Auto-aanvullen" 0 \
  {Aan/uitschakelen van toetsenbordzet auto-aanvullen}
menuText N OptionsMovesShowVarArrows "Toon Pijlen voor Varianten" 0 {Zet aan/af pijlen om variantenzetten te tonen}
menuText N OptionsMovesShowEngineVariationArrows "Toon pijlen voor motorvariaties" 0 {Aan/uit-pijlen die de motorvariatielijnen weergeven in de multiPV-modus}
menuText N OptionsMovesGlossOfDanger "Kleurgecodeerde glans van gevaar" 0 {Schakel de kleurgecodeerde glans van gevaar in/uit}
translate N OptionsGlistWheelRows {Rijen per wielinkeping}
translate N OptionsMovesTreeDepth {Standaard boomvenster Verplaatsingsdiepte}
translate N OptionsMovesEnginePvLength {Motor-PV-weergavelengte}
translate N OptionsMovesEngineHistory {Toon de zoekgeschiedenis van de motor}
menuText N OptionsNumbers "Getalformaat" 5 \
  {Kies de manier waarop getallen te zien zijn}
menuText N OptionsTheme "Theme" 0 {Verander het uitzicht van de interface}
menuText N OptionsWindows "Vensters" 0 {Venster opties}
menuText N OptionsSounds "Geluiden" 2 {Configureer zet aankondigingsgeluiden} ;
menuText N OptionsResources "Bronnen..." 0 {Kies bronbestanden en -mappen}
menuText N OptionsWindowsDock "Veranker de vensters" 0 {Veranker de vensters}
menuText N OptionsQuickFindBar "Toon snelzoekbalk" 5 {Toon of verberg de zoekbalk Snel zoeken bovenaan het hoofdvenster}
menuText N OptionsWindowsSaveLayout "Opmaak opslaan" 0 {Opmaak opslaan}
menuText N OptionsWindowsRestoreLayout "Opmaak herstellen" 0 {Opmaak herstellen}
menuText N OptionsResetGeometry "Venstergeometrie opnieuw instellen" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText N OptionsLayoutDefault "1 (standaard)" 0
menuText N OptionsWindowsShowGameInfo "Toon de informatie over de partij" 0 {Toon de informatie over de partij}
menuText N OptionsWindowsAutoLoadLayout "Auto laad eerste layout" 0 {Auto laad eerste layout bij opstarten}
menuText N OptionsECO "ECO data laden" 0 \
  {Laad het ECO classificatie bestand}
menuText N OptionsSpell "Laad spelling (namen)" 5 \
  {Laad het Scid spellingbestand}
menuText N OptionsTable "Eindspel database" 9 \
  {Kies een eindspel database, alle in de directory aanwezige worden gebruikt}
menuText N OptionsRecent "Recente bestanden..." 0 \
  {Wijzig het aantal recent gebruikte bestanden in het Bestand menu}
menuText N OptionsBooksDir "Boeken map" 0 {Stel de map met openingsboeken in}
menuText N OptionsTacticsBasesDir "Databases map" 0 {Stel de map met de  taktiek (training) databases in}
menuText N OptionsPhotosDir "Foto's map" 0 {Stelt de fotobasismap in}
menuText N OptionsThemeDir "Thema(s) Bestand:"  0 {Laad een GUI-themapakketbestand}
translate N OptionsThemeOmarchy {Volg het Omarchy-thema}
menuText N OptionsSave "Opties bewaren" 0 \
  "Bewaar alle instellingen in het bestand $::optionsFile"
menuText N OptionsAutoSave "Automatisch bewaren opties tijdens afsluiten" 0 \
  {Automatisch bewaren alle gewijzigde opties bij het afsluiten van Scid}

# Help menu:
menuText N Help "Help" 0
menuText N HelpContents "Inhoud" 0 {Toon de Help Inhoudstabel} ;
menuText N HelpIndex "Index" 0 {Toon de help inhouds pagina}
menuText N HelpGuide "Snelle hulp" 0 {Laat de snelle-hulp pagina zien}
menuText N HelpHints "Hints" 0 {Laat de hints-hulp pagina zien}
menuText N HelpContact "Contact-info" 0 {Laat de contact-infopagina zien}
menuText N HelpTip "Tip van de dag" 0 {Laat een handige Scid tip zien}
menuText N HelpStartup "Startvenster" 5 {Laat het startvenster zien}
menuText N HelpAbout "Over scidCommunity" 0 {Informatie over scidCommunity}
menuText N UpdateCheck "Controleer op updates" 0 {Controleer of er een nieuwe versie van scidCommunity is}
translate N UpdateChecking "Controleren op updates..."
translate N UpdateUpToDate "U gebruikt de nieuwste versie van scidCommunity (%s)."
translate N UpdateAvailable "Er is een nieuwe versie van scidCommunity beschikbaar: %s\n\nJe gebruikt momenteel %s."
translate N UpdateDownloadInstall "Downloaden en installeren"
translate N UpdateViewRelease "Bekijk release-opmerkingen"
translate N UpdateNotNow "Niet nu"
translate N UpdateCheckFailed "scidCommunity kon niet controleren op updates. Controleer uw internetverbinding en probeer het opnieuw."
translate N UpdateInstallConfirm "scidCommunity %s wordt gedownload en geïnstalleerd.\n\nscidCommunity wordt gesloten wanneer de download is voltooid en voert vervolgens het installatieprogramma uit."
translate N UpdateDownloading "scidCommunity %s downloaden..."
translate N UpdateDownloaded "Gedownload %s"
translate N UpdateDownloadFailed "Het downloaden van de update is mislukt. Probeer het later opnieuw."

# Toolbar tooltips:
menuText N RotateBoard "Draai het bord" 0 {Draai het bord}

# Game info box popup menu:
menuText N GInfoHideNext "Verberg volgende zet" 0
menuText N GInfoMaterial "Materiaalverhouding" 0
menuText N GInfoFEN "FEN" 0
menuText N GInfoMarks "Toon gekleurde velden en pijlen. " 5
menuText N GInfoWrap "Lange regels op schermbreedte splitsen." 0
menuText N GInfoFullComment "Volledig commentaar weergeven" 10
menuText N GInfoPhotos "Toon Fotos" 5 ;
menuText N GInfoTBNothing "Eindspel Tablebases: niets" 12
menuText N GInfoTBResult  "Eindspel Tablebases: alleen resultaat" 12
menuText N GInfoTBAll "Eindspel Tablebases: resultaat en beste zetten" 19
menuText N GInfoDelete "Partij wissen/terughalen" 9
menuText N GInfoMark "Partij markeren/niet markeren" 7
menuText N GInfoInformant "Configureer informant waarden" 0

# General buttons:
translate N QuickFindShortcutHint {Ctrl+K}
translate N QuickFindCatAll {Alle}
translate N QuickFindCatCmd {Commando's}
translate N QuickFindCatWin {Ramen}
translate N QuickFindCatDb {Databases}
translate N QuickFindCatChess {Spellen & ECO}
translate N QuickFindCatPlay {Spelen en motoren}
translate N QuickFindCatPref {Voorkeuren}
translate N QuickFindCatHelp {Hulp}
translate N QuickFindSecCmd {Commando's en menu's}
translate N QuickFindSecWin {Ramen en ruiten}
translate N QuickFindSecDb {Databases, bestanden en bladwijzers}
translate N QuickFindSecChess {Spellen, spelers en openingen (ECO)}
translate N QuickFindSecPlay {Motoren, spelen en trainen}
translate N QuickFindSecPref {Voorkeuren}
translate N QuickFindSecHelp {Hulp}
translate N QuickFindPrefixCmd {> Commando's}
translate N QuickFindPrefixWin {winnen: Windows}
translate N QuickFindPrefixDb {db: Databases}
translate N QuickFindPrefixEco {eco: Openingen}
translate N QuickFindPrefixPlayer {speler: Spelers}
translate N QuickFindPrefixGame {spel: Spellen}
translate N QuickFindPrefixEng {nld: Motoren}
translate N QuickFindPrefixPref {voorkeur: Voorkeuren}
translate N QuickFindPrefixHelp {? Hulp}
translate N QuickFindViewList {Lijst}
translate N QuickFindViewGrid {Rooster}
translate N QuickFindShowMore {Meer weergeven (+%d)}
translate N QuickFindShowLess {Laat minder zien}
translate N QuickFindSuggested {Voorgesteld}
translate N QuickFindScopedPrefixes {Bereikte voorvoegsels}
translate N QuickFindRecentSearches {Recente zoekopdrachten}
translate N QuickFindClearHistory {Duidelijk}
translate N QuickFindNoHistory {Geen recente zoekopdrachten}
translate N QuickFindNoResults {Geen overeenkomende artikelen}
translate N QuickFindCountAll {%d resultaten}
translate N QuickFindCountTop {Top %d van %d}
translate N QuickFindEmptyHint {Geen overeenkomsten gevonden. Probeer een ander trefwoord of verander van categorie.}
translate N QuickFindFooterHint {↑↓ Navigeren · Enter Openen · Tabbladfilter · Esc Sluiten}
translate N QuickFindBadgeOpen {Open}
translate N QuickFindFocusWindow {Focus of toon}
translate N QuickFindOpenWindow {Open raam}
translate N QuickFindActive {Actief}
translate N QuickFindSearchGamesFmt {Zoek games in de huidige database: %s}
translate N QuickFindSearchGamesSub {Filter de huidige database en open de spellijst}
translate N QuickFindUciEngine {UCI Engine · Start de analyse}
translate N QuickFindReasonPlayMode {Speelmodus}
translate N QuickFindReasonNotRunning {Niet actief}
translate N QuickFindReasonClipbase {Clipbasis}
translate N QuickFindReasonReadOnly {Alleen-lezen}
translate N QuickFindReasonNoGame {Geen spel geladen}
translate N QuickFindReasonEmptyDb {Lege database}
translate N QuickFindReasonUnavailable {Niet beschikbaar}

translate N LichessOpenExplore {Lichess OpenExplore}
translate N LichessTitle {Lichess Openingsverkenner}
translate N LichessApiTokenReq {Lichess API-token (vereist):}
translate N LichessDatabase {Database:}
translate N LichessMasters {Meesters}
translate N LichessGames {Lichess-spellen}
translate N LichessPlayer {Speler}
translate N LichessNumMoves {Aantal zetten:}
translate N LichessTopGames {Topspellen:}
translate N LichessRecentGames {Recente spellen:}
translate N LichessSinceYear {Sinds jaar:}
translate N LichessUntilYear {Tot jaar:}
translate N LichessSinceMonth {Sinds (JJJJ-MM):}
translate N LichessUntilMonth {Tot (JJJJ-MM):}
translate N LichessTimeControls {Tijdcontroles}
translate N LichessRatingGroups {Beoordelingsgroepen}
translate N LichessPlayerName {Speler gebruikersnaam:}
translate N LichessPlayerColor {Speler kleur:}
translate N LichessWhite {Wit}
translate N LichessBlack {Zwart}
translate N LichessGameModes {Spelmodi}
translate N LichessRated {Beoordeeld}
translate N LichessCasual {Casual}
translate N LichessTokenRequired {Een Lichess API-token is vereist.\n\nVanaf maart 2026 heeft Lichess een API-token nodig om toegang te krijgen tot de Openingsverkenner. Voer uw token in het veld "Lichess API Token" hierboven in.\n\nU kunt een token maken op: https://lichess.org/account/oauth/token}
translate N LichessPlayerRequired {Voer een Lichess-gebruikersnaam in voor de spelersdatabase.}
translate N LichessQuerying {Bevragen bij Lichess Opening Explorer...}
translate N LichessFailedQuery {Kan Lichess niet openen bij het openen van Explorer:\n%s}
translate N LichessPositionNotFound {Positie niet gevonden in de %s database.\n\nDe API retourneerde:\n%s}
translate N LichessResultsTitle {Lichess Opening Explorer - %s Database}
translate N LichessSummaryInfo {Totaal: %s spellen |  Wit wint: %s (%s%%) |  Trekkingen: %s (%s%%) |  Zwart wint: %s (%s%%)}
translate N LichessNoGamesFound {Er zijn geen spellen gevonden voor deze positie.}
translate N LichessMoves {Bewegingen:}
translate N LichessColMove {Beweging}
translate N LichessColWhite {Wit}
translate N LichessColDraws {Trekt}
translate N LichessColBlack {Zwart}
translate N LichessColTotal {Totaal}
translate N LichessColWinPct {Winnen%}
translate N LichessColAvgRating {Gemiddelde beoordeling}
translate N LichessColECO {ECO}
translate N LichessColOpening {Opening}
translate N LichessTopGamesTitle {Topspellen:}
translate N LichessRecentGamesTitle {Recente spellen:}
translate N LichessColWinner {Winnaar}
translate N LichessColWhiteRating {W. Beoordeling}
translate N LichessColBlackRating {B. Beoordeling}
translate N LichessColDate {Datum}
translate N LichessLoadGameConfirm {Spel %s vs. %s (ID: %s) in de clipbase laden?}
translate N LichessLoadGameTitle {Spel laden}
translate N LichessFetchGameFailed {Kan spel %s:\n%s niet ophalen}
translate N LichessGameNotFound {Spel %s niet gevonden op Lichess.}
translate N LichessImportFailed {Kan game:\n%s niet importeren}
translate N LichessGameLoaded {Spel is succesvol in clipbase geladen.}

# Lichess Puzzles
translate N LichessPuzzlesTitle {Lichess-puzzels}
translate N LichessPuzzlesDailyTitle {Dagelijkse puzzel}
translate N LichessPuzzlesQuerying {Lichess-puzzels opvragen...}
translate N LichessPuzzlesFailed {Kan Lichess-puzzels niet opvragen:\n%s}
translate N LichessPuzzlesParseError {Kan puzzelgegevens niet parseren}
translate N LichessPuzzlesLoadError {Kan de puzzelpositie niet laden}
translate N LichessPuzzlesSolve {Jouw beurt! Vind de beste zet.}
translate N LichessPuzzlesCorrect {Goede zet!}
translate N LichessPuzzlesWrong {Dat is niet de bedoeling: probeer iets anders.}
translate N LichessPuzzlesBestMove {Beste zet!  Blijf doorgaan...}
translate N LichessPuzzlesSolved {Puzzel opgelost! Gefeliciteerd!}
translate N LichessPuzzlesPlaying {Puzzel oplossen...}
translate N LichessPuzzlesStop {Stop}
translate N LichessPuzzlesNew {Nieuwe puzzel}
translate N LichessPuzzlesHint {Ontvang een hint}
translate N LichessPuzzlesViewSolution {Bekijk oplossing}
translate N LichessPuzzlesHintMsg {Kijk naar het stuk op %s.}
translate N LichessPuzzlesSolutionMsg {Oplossing:\n%s}
translate N LichessPuzzlesDifficulty {Moeilijkheidsgraad:}
translate N LichessPuzzlesDiffEasiest {Makkelijkst}
translate N LichessPuzzlesDiffEasier {Makkelijker}
translate N LichessPuzzlesDiffNormal {Normaal}
translate N LichessPuzzlesDiffHarder {Moeilijker}
translate N LichessPuzzlesDiffHardest {Het moeilijkst}
translate N LichessPuzzlesColor {Speel als:}
translate N LichessPuzzlesNextColor {Volgende puzzelkleur:}
translate N LichessPuzzlesSideToMove {Kant om te bewegen}
translate N LichessPuzzlesSolvedTitle {Puzzel opgelost!}
translate N LichessPuzzlesTheme {Thema:}
translate N LichessPuzzlesMix {Gezonde mix}
translate N LichessPuzzlesId {Puzzel-ID}
translate N LichessPuzzlesPlays {Speelt}
translate N LichessPuzzlesThemes {Thema's}
translate N LichessPuzzlesPerf {Type}
translate N LichessPuzzlesClock {Klok}
translate N LichessPuzzlesRated {Beoordeeld}
translate N LichessPuzzlesGame {Spel}
translate N LichessPuzzlesNoNew {Er zijn geen nieuwe puzzels gevonden voor deze instellingen.\n\nProbeer het thema, de moeilijkheidsgraad of de puzzelkleur te wijzigen.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate N ObuilderTitle {Bouwer openen}
translate N ObuilderIntro {Voegt aan het open spel, vanuit de bordpositie, de essentiële lijnen toe om te bestuderen. Een database met partijen geeft de zetten weer: die van jou zijn de zetten die de sterke spelers kiezen, en die van de tegenstander die je waarschijnlijk tegenkomt. De engine-evaluaties van de Lichess-wolk controleren ze en beoordelen waar elke lijn eindigt. De zetten die al in het spel aanwezig zijn, blijven.}
translate N ObuilderRepertoire {Repertoire}
translate N ObuilderLevel {Dekking}
translate N ObuilderLevelTip {Hoeveel antwoorden van de tegenstander het bestand omvat. Het kiest niet jouw zetten: de gemiddelde Elo en de stijl van je tegenstanders wel. Snelle voorbereiding: een paar regels om door te lezen vóór een wedstrijd. Club: de antwoorden kwamen het vaakst voor. Toernooi: een bestand om te bestuderen en uit te spelen. Encyclopedisch: ook de zeldzame antwoorden. Elke keuze vult de geavanceerde velden in.}
translate N ObuilderLevelDesc_quick {Alleen de belangrijkste antwoorden, om te bekijken vóór een wedstrijd: tot %s regels, %s gaat diep}
translate N ObuilderLevelDesc_club {De antwoorden die je het vaakst zult tegenkomen: tot %s regels, %s gaat diep}
translate N ObuilderLevelDesc_tournament {Ook de minder gebruikelijke antwoorden, zodat weinig tegenstanders je kunnen verrassen: tot %s lijnen, %s gaat diep}
translate N ObuilderLevelDesc_encyclopedic {Bijna alles wat wordt gespeeld, ook zeldzame antwoorden: tot %s regels, %s gaat diep}
translate N ObuilderLevel_quick {Snelle voorbereiding}
translate N ObuilderLevel_club {Club}
translate N ObuilderLevel_tournament {Toernooi}
translate N ObuilderLevel_encyclopedic {Encyclopedisch}
translate N ObuilderCustom {Aangepast}
translate N ObuilderOppElo {De gemiddelde Elo van je tegenstanders}
translate N ObuilderOppEloHelp {Ontmoet jij ook sterkere spelers? Verhoog de dekking, niet de Elo.}
translate N ObuilderOppEloTip {De gemiddelde beoordeling van de tegenstanders die je verwacht: voor één evenement, dat evenement; anders die van de tegenstanders van je laatste jaar. Het beslist beide kanten. Hun antwoorden worden binnen een straal van 200 punten gewogen op basis van de recente wedstrijden van tegenstanders; hoe minder dit zijn, hoe meer de hele database telt. Jouw zetten zijn de zetten die zijn gekozen door spelers met minimaal deze rating (vanaf 2400: van minimaal 2400, daarboven zijn de partijen te weinig). Het bestand houdt ook stand tegen sterkere tegenstanders: zij verlaten het minder vaak dan de gemiddelde tegenstander. 0 = elke tegenstander.}
translate N ObuilderStyle {Stijl van je bewegingen}
translate N ObuilderStyle_main {Hoofdlijnen}
translate N ObuilderStyleDesc_main {De bewegingen die sterke spelers het meest spelen}
translate N ObuilderStyleTip_main {Bij elk van uw zetten, de zet die het vaakst wordt gespeeld in de spellen waarin uw partij ten minste de Elo van uw tegenstander krijgt (Geavanceerd: Minimale Elo voor mijn zetten).}
translate N ObuilderStyle_trending {Populair}
translate N ObuilderStyleDesc_trending {Waar sterke spelers de afgelopen jaren het meeste voor kiezen}
translate N ObuilderStyleTip_trending {De zet met het hoogste aandeel onder de spellen van de sterke spelers van de afgelopen jaren (Geavanceerd: Recente jaren).}
translate N ObuilderStyle_sidelines {Zijlijnen}
translate N ObuilderStyleDesc_sidelines {Minder gespeelde maar goede bewegingen: ze verrassen de tegenstander}
translate N ObuilderStyleTip_sidelines {Een zet die bij 2-15% van de partijen minstens zo goed is als de hoofdzet: volgens de cloudevaluatie (binnen 0,3 van de beste) als die er is, anders een groene of ! /!? boekzet, anders een score gecorrigeerd voor het aantal partijen en een even hoge prestatie.}
translate N ObuilderStyle_sharp {Scherp}
translate N ObuilderStyleDesc_sharp {Complexe posities en beslissende resultaten}
translate N ObuilderStyleTip_sharp {Weinig gelijke spelen en een score van minimaal 45%; koningen die op tegenovergestelde vleugels zitten, tellen in zijn voordeel.}
translate N ObuilderStyle_gambits {Gambieten}
translate N ObuilderStyleDesc_gambits {Materiaal gegeven voor initiatief en ontwikkeling}
translate N ObuilderStyleTip_gambits {In het meest gespeelde vervolg staat jouw kant binnen een paar halve zetten minimaal een pion achter; het moet nog steeds minimaal 42% scoren en, met de cloudevaluatie, niet slechter zijn dan ongeveer -0,7.}
translate N ObuilderStyle_solid {Stevig}
translate N ObuilderStyleDesc_solid {Rustige posities, uitwisselingen en weinig risico}
translate N ObuilderStyleTip_solid {Veel remises, een score van minimaal 48% en stukken gewisseld binnen enkele halve zetten.}
translate N ObuilderStyleFallback {In %s posities vond de stijl geen zet: daar werden hoofdlijnen gebruikt.}
translate N ObuilderSources {Bronnen}
translate N ObuilderDatabase {Referentiedatabase}
translate N ObuilderDatabaseTip {De games waar de statistieken vandaan komen. De database van een open Tree-venster wordt eerst gekozen.}
translate N ObuilderDatabaseHelp {Essentieel: elke zet en elk percentage komt uit de spellen. Hoe groter en recenter, hoe beter.}
translate N ObuilderBook {Boek}
translate N ObuilderBookTip {Een OpenBook Rich (.obr) boek beoordeelt de zetten: rood en ? /?! degenen worden nooit gekozen, groen en! /!? degenen tellen als geluid voor Sidelines. Elk boek, ook Polyglot (.bin), geeft je laatste zet van een regel waar de database geen partijen bevat.}
translate N ObuilderNoBook {Geen boek}
translate N ObuilderOtherBook {Ander...}
translate N ObuilderNoBookHint {De games en de cloudevaluatie beslissen alleen. Het beste is een ChessBase .ctg-boek, waarin goede en slechte zetten worden aangegeven (Tools: Converteer CTG naar OBR); zonder één wordt Elo2400.bin met het programma geleverd.}
translate N ObuilderObrHint {De zetten die hij als slecht markeert, worden nooit gekozen; de zetten die hij als goed markeert, gelden als gezonde nevenactiviteiten.}
translate N ObuilderBinHint {Beëindigt een regel waar de database geen spellen bevat: Elo2400.bin met wat spelers boven de 2400 hebben gekozen. Het beste is een ChessBase .ctg-boek, waarin ook goede en slechte zetten worden aangegeven: Tools: Converteer CTG naar OBR.}
translate N ObuilderBookMove {boek}
translate N ObuilderCloudEval {Lichess cloudevaluatie}
translate N ObuilderCloudEvalHelp {De mening van een engine over zijlijnen, gokken en het einde van elke regel. De posities (FEN) worden verzonden naar lichess.org.}
translate N ObuilderCloudEvalTip {Gratis en zonder account. Wordt gebruikt voor de kwaliteit van zijlijnen en gokken, een evaluatiesymbool aan het einde van elke regel en uw laatste zet als de database geen partijen bevat. Diepe posities ontbreken vaak; zonder netwerk wordt het bestand toch opgebouwd.}
translate N ObuilderEvalDown {Lichess heeft niet geantwoord: het bestand is gebouwd zonder de cloudevaluatie.}
translate N ObuilderEvalMove {evaluatie van de cloud}
translate N ObuilderReplyStats {Schrijf op hoe vaak elk antwoord wordt afgespeeld}
translate N ObuilderReplyStatsHelp {Alleen als de tegenstander meer dan één antwoord heeft, bijvoorbeeld: 3.Bc4 {Pf6 52%, Bc5 43% (52919 spellen)}}
translate N ObuilderReplyStatsTip {Een opmerking vóór de antwoorden vertelt je in één oogopslag hoe vaak ze worden gespeeld. De cijfers zijn die van de hele database op de dag van de opbouw, zoals in het Boomvenster; de volgorde is die van de regels, eerst de antwoorden die het meest waarschijnlijk vandaag zijn van je tegenstanders (zie hun Elo): een antwoord dat een eerder gespeeld antwoord heeft ingehaald, zegt "recentelijk vooruit". Schakel het uit voor een schonere notatie, bijvoorbeeld als het bestand in een masker terechtkomt.}
translate N ObuilderAdvanced {Geavanceerd}
translate N ObuilderOpt_pCutoff {Waarschijnlijkheidsdrempel}
translate N ObuilderOptHelp_pCutoff {Het antwoord van een tegenstander wordt alleen opgenomen als minimaal dit deel van de partijen vanaf de startpositie hem bereikt. Lager = groter bestand.}
translate N ObuilderOptTip_pCutoff {Het aandeel telt alleen de keuzes van de tegenstander: je eigen zetten verminderen het niet. De waarde van een snelle voorbereiding levert een paar korte regels op. Toernooi is een spelersbestand voor toernooien.}
translate N ObuilderOpt_minGames {Minimale spellen}
translate N ObuilderOptHelp_minGames {Een antwoord dat in minder spellen wordt gespeeld, komt niet binnen: te weinig om een ​​gewoonte van toeval te onderscheiden.}
translate N ObuilderOptTip_minGames {Geteld in de gehele referentiedatabase. Het meest gespeelde antwoord is de uitzondering: de lijn gaat door tot aan het minimum aantal spellen voor uw zetten.}
translate N ObuilderOpt_minGamesMine {Minimale spellen voor uw zetten}
translate N ObuilderOptHelp_minGamesMine {Een van je zetten is alleen kandidaat als sterke spelers deze minstens zo vaak hebben gespeeld. Bij minder games stopt een lijn.}
translate N ObuilderOptTip_minGamesMine {Als er tussen de partijen van de sterke spelers geen enkele zet bereikt, worden alle partijen uit de database gebruikt.}
translate N ObuilderOpt_maxPly {Maximale diepte}
translate N ObuilderOptHelp_maxPly {Halve beweging voorbij de startpositie.}
translate N ObuilderOptTip_maxPly {Een lijn die tijdens jouw beurt stopt, krijgt aan het einde nog steeds jouw zet.}
translate N ObuilderOpt_maxLines {Maximale lijnen}
translate N ObuilderOptHelp_maxLines {Een limiet op het aantal regels: de meest waarschijnlijke worden behouden.}
translate N ObuilderOptTip_maxLines {De lijnen worden eerst vanuit de meest waarschijnlijke positie gegroeid, dus de dop snijdt de zeldzaamste af, waar ze ook zijn.}
translate N ObuilderOpt_maxReplies {Antwoorden per positie}
translate N ObuilderOptHelp_maxReplies {Hoeveel tegenstanders maximaal antwoorden voor elke positie.}
translate N ObuilderOptTip_maxReplies {De meest gespeelde antwoorden komen eerst.}
translate N ObuilderOpt_myAlternatives {Jouw alternatieven}
translate N ObuilderOptHelp_myAlternatives {Tweede keuze voor jouw kant, naast je hoofdzet.}
translate N ObuilderOptTip_myAlternatives {0 = slechts één zet. Een alternatief begint met de waarschijnlijkheid vermenigvuldigd met het gewicht eronder, zodat de lijnen korter zijn.}
translate N ObuilderOpt_altFactor {Gewicht van de alternatieven}
translate N ObuilderOptHelp_altFactor {Tussen 0 en 1: hoe lager, hoe korter de regels van uw tweede keuze.}
translate N ObuilderOptTip_altFactor {De waarschijnlijkheid van een alternatief is de waarschijnlijkheid van de positie maal dit gewicht.}
translate N ObuilderOpt_theoryElo {Minimale Elo voor mijn bewegingen}
translate N ObuilderOptHelp_theoryElo {Je zetten worden gekozen uit de spellen van spelers die minimaal dit hebben beoordeeld. 0 = de Elo van je tegenstanders.}
translate N ObuilderOptTip_theoryElo {Met 0 volgt dit de gemiddelde Elo van je tegenstanders, tot 2400. Schrijf een getal om te leren van sterkere spelers dan degene die je tegenkomt.}
translate N ObuilderOpt_trendYears {Afgelopen jaren}
translate N ObuilderOptHelp_trendYears {Hoeveel recente jaren tellen als actueel, voor de antwoorden van de tegenstander en voor de Trending-stijl.}
translate N ObuilderOptTip_trendYears {Teruggeteld vanaf het lopende jaar. Mode verandert: een antwoord dat twintig jaar geleden gangbaar was, is vandaag de dag misschien nauwelijks te verwezenlijken.}
translate N ObuilderOpt_modelGames {Modelspellen}
translate N ObuilderOptHelp_modelGames {Beëindigt elke regel met een spel om van te leren, dat aan uw zijde wordt gewonnen (een gelijkspel waarbij geen enkele overwinning veel waard is).}
translate N ObuilderOptTip_modelGames {De voorkeur gaat uit naar sterke spelers, vooral aan jouw kant en tegen een niet veel zwakkere tegenstander, en recente jaren. Een verloren spel wordt nooit getoond.}
translate N ObuilderOpt_extendMain {Ga door met lijnen}
translate N ObuilderOptHelp_extendMain {Onder de drempel gaat een regel door met het meest gespeelde antwoord in plaats van te stoppen.}
translate N ObuilderOpt_extendFloor {Hoe ver lijnen doorgaan}
translate N ObuilderOptHelp_extendFloor {Een lijn gaat onder de drempel door terwijl de waarschijnlijkheid ervan minstens dit deel van de drempel bedraagt.}
translate N ObuilderOptTip_extendFloor {Zeldzame lijnen beginnen er dichter bij en eindigen eerder dan de belangrijkste. Hoger = kortere lijnen; 0 = tot de maximale diepte.}
translate N ObuilderOptTip_extendMain {De drempel bepaalt vervolgens waar het bestand zich vertakt; de lijnen gaan een tijdje door, hoe waarschijnlijker ze zijn.}
translate N ObuilderCriticals {Voeg zeldzame maar gevaarlijke antwoorden toe}
translate N ObuilderCriticalsHelp {Vallen, bewegingen die je natuurlijke antwoord niet aankan, fouten om te bestraffen: een korte lijn, gemarkeerd met "Tricky" of "Fout"}
translate N ObuilderCriticalsTip {Een valstrik (wie speelt, scoort boven hun rating), een antwoord waarbij je natuurlijke antwoord faalt, een antwoord met slechts één goed antwoord, of een fout die de moeite waard is om te straffen (een snelle, niet voor de hand liggende overwinning, of een scherpe positie). De laatste twee hebben de cloudevaluatie nodig.}
translate N ObuilderCritTrap {Lastig: de spelers scoren %s Elo boven hun rating}
translate N ObuilderCritNatural {Lastig: de natuurlijke %s scores %s%%, %s %s%%}
translate N ObuilderCritOnly {Lastig: alleen %s geldt}
translate N ObuilderCritError {Fout: straffen (%s)}
translate N ObuilderRareLevel {Zeldzaam op jouw niveau: %s%% van recente games in %s-%s, %s%% van alle games}
translate N ObuilderRareNow {Nu zeldzaam: %s%% van recente games, %s%% van alle games}
translate N ObuilderStyled {Stijl: %s}
translate N ObuilderRefMain {Hoofdlijnen: %s%%, %s spellen}
translate N ObuilderRefBest {Beste engine: %s, %s vóór de volgende zet op diepte %s}
translate N ObuilderRefOtb {Beste over het hele bord: scoort %s%% meer dan de beoordelingen van de spelers voorspellen, vergeleken met de andere zetten (%s games)}
translate N ObuilderBuild {Bouwen}
translate N ObuilderSearching {Zoeken in de databank...}
translate N ObuilderProgress {Posities: %s, lijnen: %s}
translate N ObuilderCancelled {Geannuleerd: er is niets aan het spel toegevoegd}
translate N ObuilderMoved {Het bord veranderde tijdens het bouwen: er werd niets aan het spel toegevoegd}
translate N ObuilderSummary {Nu in het spel: %s lijnen, %s zetten, %s halve zetten diep}
translate N ObuilderFromStart {Vanuit de startpositie}
translate N ObuilderGames {%s-spellen}
translate N ObuilderAhead {onlangs vóór %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate N WoodpeckerTitle {Specht-methode}
translate N WoodpeckerColName {Set}
translate N WoodpeckerColExercises {Oefeningen}
translate N WoodpeckerColCycle {Cyclus}
translate N WoodpeckerColProgress {Deze cyclus}
translate N WoodpeckerColLast {Laatste sessie}
translate N WoodpeckerColDays {Dagen}
translate N WoodpeckerColTime {Tijd oplossen}
translate N WoodpeckerColResults {opgelost/mislukt}
translate N WoodpeckerColPct {Scoren}
translate N WoodpeckerColDate {Datum}
translate N WoodpeckerColDuration {Duur}
translate N WoodpeckerColPoints {Punten}
translate N WoodpeckerNew {Nieuw setje...}
translate N WoodpeckerOpenDatabase {Open puzzeldatabase}
translate N WoodpeckerTrain {Trein}
translate N WoodpeckerEvaluate {Evalueer...}
translate N WoodpeckerStats {Statistieken}
translate N WoodpeckerDelete {Verwijderen}
translate N WoodpeckerContinue {Doorgaan (invoeren)}
translate N WoodpeckerSessionOptions {Sessie}
translate N WoodpeckerAutoPause {Pauzeer na elke oefening}
translate N WoodpeckerNoIdlePause {Pauzeer niet tijdens inactiviteit (de klok blijft lopen)}
translate N WoodpeckerPausedAfter {Gepauzeerd na de oefening. Doorloop de oplossing en druk vervolgens op Doorgaan (Enter).}
translate N WoodpeckerPause {Pauze}
translate N WoodpeckerResume {Cv}
translate N WoodpeckerEnd {Sessie beëindigen}
translate N WoodpeckerNoSets {Nog geen set: druk op Nieuwe set om te beginnen met de puzzels die bij Scid worden geleverd, om meer te downloaden van Lichess, of om een ​​PGN-boek te gebruiken.}
translate N WoodpeckerUnrated {%d van %d oefeningen hebben geen ! / !! punten: evalueer de set om deze bonussen te verdienen (eerdere sessies worden ook opnieuw beoordeeld).}
translate N WoodpeckerCycleOver {Cyclus %d is voltooid. Rust tot %s, dan begint de volgende cyclus, met de helft van de dagen.}
translate N WoodpeckerCycleLine {Cyclus %d: %d/%d voltooid, %d dagen gepland, deadline %s.}
translate N WoodpeckerQuotaLine {Vandaag: %d van %d oefeningen.}
translate N WoodpeckerQuotaRaised {Je loopt een beetje achter: het doel van vandaag is %d in plaats van %d.}
translate N WoodpeckerDeadlineMoved {Na de pauze werd de deadline met %d dagen verplaatst naar %s; het dagelijkse doel is %d.}
translate N WoodpeckerOverStretch {De cyclus heeft tweemaal de geplande lengte bereikt: de deadline blijft op %s en het dagelijkse doel is %d.}
translate N WoodpeckerDeleteAsk {De set "%s" met zijn database en statistieken verwijderen?}
translate N WoodpeckerNewTitle {Nieuwe spechtset}
translate N WoodpeckerName {Naam}
translate N WoodpeckerFromLichess {Puzzels van Lichess}
translate N WoodpeckerFromPuzzles {Puzzels meegeleverd met Scid (puzzels met beoordeling Lichess)}
translate N WoodpeckerAdvanced {Geavanceerd}
translate N WoodpeckerUseLichess {Ontvang puzzels van Lichess in plaats van de meegeleverde sets}
translate N WoodpeckerPicking {Het kiezen van de puzzels...}
translate N WoodpeckerShortAsk {Slechts %d van de gevraagde %d puzzels blijven op jouw niveau over van de puzzels die bij Scid zijn inbegrepen.

De andere %d downloaden van Lichess?

Nee: de set is gemaakt met de gevonden puzzels.}
translate N WoodpeckerNoPuzzles {Er is geen puzzel meer voor dit niveau, thema en kant.}
translate N WoodpeckerCount {Oefeningen}
translate N WoodpeckerDifficulty {Moeilijkheidsgraad}
translate N WoodpeckerTheme {Thema}
translate N WoodpeckerThemeMix {Gemengd (aanbevolen)}
translate N WoodpeckerColor {Kant}
translate N WoodpeckerColor_both {Beide}
translate N WoodpeckerColor_white {Wit}
translate N WoodpeckerColor_black {Zwart}
translate N WoodpeckerToken {Lichess-token}
translate N WoodpeckerFromFile {PGN- of Scid-database (bijvoorbeeld een boek)}
translate N WoodpeckerFileHelp {Elk spel dat vanuit een opzetpositie begint, wordt een oefening: de hoofdlijn is de oplossing, variaties worden genegeerd. Die van de auteur! En !! worden bewaard.}
translate N WoodpeckerDays1 {Eerste cyclus (dagen)}
translate N WoodpeckerRestDays {Rust tussen cycli (dagen)}
translate N WoodpeckerDaysHelp {Elke volgende cyclus krijgt de helft van de dagen van de vorige: het doel is om de oplostijd elke cyclus te halveren.}
translate N WoodpeckerLoad {Ongeveer %d oefeningen per dag gedurende %d dagen.}
translate N WoodpeckerLoadOneDay {Alle %d oefeningen op één dag.}
translate N WoodpeckerLoadLeft {Ongeveer %d oefeningen per dag voor de resterende %d dagen.}
translate N WoodpeckerCircle {Binnenste cirkel...}
translate N WoodpeckerCircleTitle {Binnenste cirkel}
translate N WoodpeckerCircleIntro {Niet genoeg tijd voor de hele set? Bewaar alleen de eerste oefeningen: ze worden uw cyclus, die u zo vaak kunt herhalen als u wilt, met de gebruikelijke rustdagen en statistieken. Er wordt niets verwijderd: de overige oefeningen wachten tot jij beslist wat je ermee gaat doen.}
translate N WoodpeckerCircleSize {Oefeningen in de cirkel}
translate N WoodpeckerCircleOf {van %d}
translate N WoodpeckerCircleDaysLeft {Resterende dagen in cyclus %d}
translate N WoodpeckerCircleDaysNext {Dagen voor cyclus %d}
translate N WoodpeckerCircleRest {De andere %d oefeningen:}
translate N WoodpeckerCircleKeep {Houd ze op slot in deze set}
translate N WoodpeckerCircleMove {Verplaats ze nu naar een nieuwe set}
translate N WoodpeckerCircleGive {Geef ze terug aan de meegeleverde puzzels}
translate N WoodpeckerCircleKeepHelp {Aanbevolen. Ze blijven in de set met hun ! En !! en worden buiten de cycli gelaten. Open ze later met Binnenste cirkel...: ze komen dan na de cirkel.}
translate N WoodpeckerCircleMoveHelp {Ze worden een eigen stel, getraind volgens hun eigen schema; deze set houdt alleen de cirkel vast.}
translate N WoodpeckerCircleGiveHelp {Ze verlaten deze set voorgoed en een nieuwe set kan ze weer tekenen. Uw statistieken over hen blijven.}
translate N WoodpeckerCircleOpenNow {Deze cyclus rondt de cirkel af en gaat vervolgens verder met de %d geopende oefeningen. Elke latere cyclus houdt deze volgorde aan: eerst de cirkel, dan de anderen.}
translate N WoodpeckerCircleOpenNext {Vanaf cyclus %d bevat elke cyclus alle %d oefeningen: eerst de cirkel, daarna de geopende.}
translate N WoodpeckerCircleNewName {Naam van de nieuwe set}
translate N WoodpeckerCircleStart {Begin de cirkel}
translate N WoodpeckerCircleState {Deze set traint een binnencirkel: de eerste %d oefeningen. De andere %d zijn vergrendeld. Wat moet er met hen gebeuren?}
translate N WoodpeckerCircleOpenHere {Open ze in deze set, na de cirkel}
translate N WoodpeckerCircleOpenMove {Verplaats ze naar een nieuwe set}
translate N WoodpeckerCircleOpenGive {Geef ze terug aan de meegeleverde puzzels}
translate N WoodpeckerCircleOpen {Open}
translate N WoodpeckerCircleGiveAsk {%d oefeningen teruggeven aan de meegeleverde puzzels? Ze verlaten deze set voorgoed (je statistieken blijven behouden) en een nieuwe set kan ze opnieuw tekenen.}
translate N WoodpeckerCirclePart {%s, deel 2}
translate N WoodpeckerCircleNote {Binnenste cirkel: je traint de eerste %d oefeningen; %d meer zijn vergrendeld (binnenste cirkel... om ze te openen).}
translate N WoodpeckerCircleNone {Deze cyclus heeft te weinig oefeningen voor een binnencirkel.}
translate N WoodpeckerCircleMoved {%d oefeningen verplaatst naar de nieuwe set "%s".}
translate N WoodpeckerDanger {Gevarenzone}
translate N WoodpeckerReset {Statistieken resetten...}
translate N WoodpeckerResetTitle {Statistieken resetten}
translate N WoodpeckerResetAsk {"%s" opnieuw starten vanaf cyclus 1, alsof het nieuw is?

Je statistieken tot nu toe (%d gespeelde oefeningen) worden gearchiveerd in de map van de set en niet verwijderd: "Statistieken herstellen" brengt ze terug. De oefeningen en hun ! En !! blijven zoals ze zijn. Een binnenste cirkel wordt verwijderd, zodat de cyclus weer de hele set is.}
translate N WoodpeckerResetDo {Opnieuw instellen}
translate N WoodpeckerRestore {Statistieken van %s herstellen...}
translate N WoodpeckerRestoreAsk {De statistieken terughalen die op %s zijn opgeslagen?}
translate N WoodpeckerRestoreSwap {De huidige (%d gespeelde oefeningen) worden op hun plaats gelegd, zodat je terug kunt schakelen.}
translate N WoodpeckerCreate {Creëren}
translate N WoodpeckerBadNumber {Geen geldig nummer: %s}
translate N WoodpeckerNoDifficulty {Kies minimaal één moeilijkheidsgraad en een aantal oefeningen.}
translate N WoodpeckerDownloading {Puzzels downloaden van Lichess...}
translate N WoodpeckerBuilding {De database van de set opbouwen...}
translate N WoodpeckerCreateFailed {De set kan niet worden gemaakt:
%s}
translate N WoodpeckerCreated {Set gemaakt: %d oefeningen.}
translate N WoodpeckerFewer {Lichess gaf %d van de %d puzzels waar om gevraagd werd.}
translate N WoodpeckerNoFile {Kan %s niet lezen}
translate N WoodpeckerSkipped {%d partijen zijn overgeslagen (geen opzetpositie of geen zetten).}
translate N WoodpeckerMarksIncluded {De belangrijkste bewegingen! En !! zijn al gemarkeerd, dus u kunt beginnen. Je kunt de set nog steeds evalueren met je eigen engine vanuit het menu.}
translate N WoodpeckerEvalRecommended {Evalueer het nu met de review? Sterk aanbevolen: het markeert de belangrijkste zetten! en !!, waarmee bonuspunten worden verdiend. Het duurt ongeveer een seconde per oefening en kan ook later gedaan worden.}
translate N WoodpeckerLevel_easiest {Makkelijkst}
translate N WoodpeckerLevel_easier {Makkelijker}
translate N WoodpeckerLevel_normal {Normaal}
translate N WoodpeckerLevel_harder {Moeilijker}
translate N WoodpeckerLevel_hardest {Het moeilijkst}
translate N WoodpeckerEvalBusy {Er loopt al een evaluatie.}
translate N WoodpeckerSomeAnnotated {Annotaties zijn al aanwezig op %d van %d oefeningen. De anderen aanvullen met de recensie, of alles overschrijven met de recensie?}
translate N WoodpeckerComplete {Compleet met de recensie}
translate N WoodpeckerOverwrite {Overschrijven met de recensie}
translate N WoodpeckerAllAnnotated {Alle %d-oefeningen zijn al geannoteerd, dus de herhaling is optioneel. De auteurscijfers overschrijven met die van de recensie?}
translate N WoodpeckerKeep {Bewaar de aantekeningen}
translate N WoodpeckerEvaluating {De set evalueren...}
translate N WoodpeckerEvalPhase_deep {Review: zoeken naar oplossingen}
translate N WoodpeckerEvalPhase_shallow {Review: welke zetten liggen voor de hand}
translate N WoodpeckerEvalPhase_write {Het schrijven van de cijfers}
translate N WoodpeckerEvalDone {Evaluatie gedaan: %d oefeningen; %d bewegingen gemarkeerd ! en %d gemarkeerd !!, van %d zetten om te vinden.}
translate N WoodpeckerNoEngine {Er is geen UCI-engine geconfigureerd (Extra > Engines).}
translate N WoodpeckerEvalAsk {Evalueer %d oefeningen met deze engine:}
translate N WoodpeckerOtherMode {Een andere training of spel is het gebruik van het bord.}
translate N WoodpeckerDatabaseBusy {De database van de set kan niet worden gelezen terwijl een andere wedstrijd of training het bord gebruikt. Maak het af en probeer het opnieuw.}
translate N WoodpeckerDatabaseUnsaved {De database van de set bevat niet-opgeslagen wijzigingen. Bewaar ze of gooi ze weg voordat je verdergaat.}
translate N WoodpeckerNoSlot {Geen vrije databaseruimte voor de sessie: sluit een database en probeer het opnieuw.
(%s)}
translate N WoodpeckerRestAsk {De rustdagen eindigen op %s. Toch cyclus %d starten?}
translate N WoodpeckerUnratedShort {%d oefeningen worden niet geëvalueerd: daar telt alleen de lijn.}
translate N WoodpeckerRes1 {opgelost}
translate N WoodpeckerRes2 {mislukt}
translate N WoodpeckerPaceHead {Gemiddeld}
translate N WoodpeckerPacePer {per oefening}
translate N WoodpeckerPaceTarget {doel %s s}
translate N WoodpeckerCardStreak {Streep}
translate N WoodpeckerCardPoints {Punten}
translate N WoodpeckerCardDeadline {Termijn}
translate N WoodpeckerStreakSub {schoon op een rij}
translate N WoodpeckerPointsSub {van het mogelijke}
translate N WoodpeckerDaysLeft {dagen over}
translate N WoodpeckerExercise {Oefening %d van %d}
translate N WoodpeckerWhiteToMove {Wit aan zet}
translate N WoodpeckerBlackToMove {Zwart aan zet}
translate N WoodpeckerYourMove {Jouw zet.}
translate N WoodpeckerSolved {Opgelost!}
translate N WoodpeckerFailed {Mislukt.}
translate N WoodpeckerPoints {+%s / %s}
translate N WoodpeckerNoMarks {(niet geëvalueerd: nog geen ! / !! bonus)}
translate N WoodpeckerQuotaDone {Het doel van vandaag bereikt! Ga door of beëindig de sessie.}
translate N WoodpeckerSolutionShown {Blader door de oplossing op het bord of op de kaart en druk vervolgens op Enter.}
translate N WoodpeckerPaused {Gepauzeerd.}
translate N WoodpeckerAutoPaused {Gepauzeerd: twee minuten geen beweging. De tijd weg telt niet mee.}
translate N WoodpeckerSessionOver {Sessie voorbij}
translate N WoodpeckerCycleComplete {Cyclus %d voltooid!}
translate N WoodpeckerSumDate {Datum}
translate N WoodpeckerSumDuration {Duur}
translate N WoodpeckerSumExercises {Oefeningen voltooid}
translate N WoodpeckerSumPoints {%s van %s punten}
translate N WoodpeckerSumAvg {Gemiddeld per oefening}
translate N WoodpeckerSumQuota {Het doel van vandaag}
translate N WoodpeckerSumCompare {Tegenover de vorige cyclus: %d sneller, %d langzamer, %d fouten opgelost, %d nieuwe fouten.}
translate N WoodpeckerSumReview {Ter beoordeling: oefeningen %s}
translate N WoodpeckerCyclesTitle {Cycli}
translate N WoodpeckerSessionsTitle {Sessies}
translate N WoodpeckerStatsNote {Punten gebruiken de cijfers van evaluatie %d. Eerdere sessies worden opnieuw beoordeeld met dezelfde cijfers, zodat de cycli redelijk met elkaar vergeleken kunnen worden.}
translate N WoodpeckerNoData {Nog geen cyclus}
translate N WoodpeckerChartLegend {balken: oplossingstijd onderbroken: doel (vorige cyclus gehalveerd)}
translate N WoodpeckerTagline {Los dezelfde set keer op keer op, elke keer sneller.}
translate N WoodpeckerExit {Verlaat de sessie}
translate N WoodpeckerMore {Meer oefeningen}
translate N WoodpeckerToday {Vandaag}
translate N WoodpeckerCycleShort {Cyclus %d}
translate N WoodpeckerDaysPlanned {%d dagen gepland}
translate N WoodpeckerExercisesShort {oefeningen}
translate N WoodpeckerDeadline {deadline %s}
translate N WoodpeckerHidden {De oplossing zal hier verschijnen.}
translate N WoodpeckerSumCycle {Cyclus}
translate N WoodpeckerTokenSave {Opslaan en controleren}
translate N WoodpeckerTokenCreate {Maak een token (scope-puzzel: lezen)}
translate N WoodpeckerTokenOk {✓ Token werkt: %s.}
translate N WoodpeckerTokenRating {Puzzelbeoordeling %s.}
translate N WoodpeckerTokenNoScope {Dit token mist de puzzel: lees bereik: maak er een met de bovenstaande link.}
translate N WoodpeckerTokenInvalid {Lichess kent dit token niet.}
translate N WoodpeckerTokenUnchecked {Het token kon niet worden gecontroleerd (geen verbinding?). Het zal worden gebruikt zoals het is.}
translate N WoodpeckerTokenChecking {Het token controleren...}
translate N WoodpeckerTokenMissing {Geen token? Het werkt ook, met de puzzelbeoordeling die hierboven is ingevoerd (Lichess profiel, Puzzels). Het downloaden is langzamer en er kunnen puzzels verschijnen die je al op Lichess hebt opgelost; met een token is het sneller.}
translate N WoodpeckerPreset_automatic {Automatisch (makkelijker)}
translate N WoodpeckerPreset_standard {Standaard (aanbevolen)}
translate N WoodpeckerPreset_challenge {Uitdagend}
translate N WoodpeckerPreset_tough {Stoer (meestal boven jouw niveau)}
translate N WoodpeckerPreset_custom {Aangepast...}
translate N WoodpeckerPresetHelp_automatic {Meestal eenvoudige tactieken, om ze meteen te zien: het eerste doel van het boek.}
translate N WoodpeckerPresetHelp_standard {Een kwart makkelijker, de meeste rond jouw niveau, een paar moeilijker - de verhouding tussen de secties Gemakkelijk en Gemiddeld in het boek.}
translate N WoodpeckerPresetHelp_challenge {Rond en boven jouw niveau, voor sterke spelers (zoals het gedeelte Gevorderden in het boek).}
translate N WoodpeckerPresetHelp_tough {Meestal ruim boven jouw niveau, voor sterke spelers die willen stretchen.}
translate N WoodpeckerPresetHelp_custom {Kies zelf het aandeel van elk Lichess-niveau.}
translate N WoodpeckerPresetRating {Niveaus zijn gerelateerd aan je puzzelbeoordeling Lichess (%s).}
translate N WoodpeckerPresetNoRating {Niveaus zijn gerelateerd aan je puzzelbeoordeling Lichess.}
translate N WoodpeckerRatingAsk {Jouw Lichess puzzelwaardering}
translate N WoodpeckerBadRating {Voer uw Lichess puzzelbeoordeling in (400-3200): deze staat op uw Lichess profiel, onder Puzzels.}
translate N WoodpeckerPresetStated {Niveaus zijn relatief ten opzichte van de beoordeling die u heeft ingevoerd (%s).}
translate N WoodpeckerDataDir {Woodpecker Method-gegevensmap (leeg: Scid's eigen)}
translate N WoodpeckerNoDataDir {De Woodpecker-gegevensmap kan niet worden gevonden:\n%s\n\nIs de schijf aangesloten? De map wordt ingesteld in Opties > Bronnen.}
translate N WoodpeckerDataDirMove {%d Spechtensets staan ​​in de vorige gegevensmap:\n%s\n\nVerplaatsen naar de nieuwe?\n%s\n\nNee: de nieuwe map begint leeg en de sets blijven waar ze zijn.}
translate N WoodpeckerDataDirHasSets {De nieuwe datamap bevat al %d sets (gesynchroniseerd vanaf een andere computer?):\n%s\n\nScid gebruikt deze. De sets van de vorige map blijven in:\n%s}

# Board screenshot
menuText N ToolsScreenshot "Schermafbeelding van het bord" 0 \
  {Sla de huidige bordpositie op als PNG-afbeelding}
translate N ScreenshotTitle {Schermafbeelding van het bord}
translate N ScreenshotFileType {PNG-afbeeldingen}
translate N ScreenshotOverwrite {Er bestaat al een bestand met die naam. Overschrijven?}
translate N ScreenshotError {De schermafbeelding kon niet worden opgeslagen.}
translate N ScreenshotSaved {Bordscreenshot opgeslagen:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText N ToolsPublishLichessStudy "Publiceer het huidige spel naar Lichess Onderzoek..." 0 \
  {Publiceer het huidige spel als een nieuw hoofdstuk van een van je Lichess-studies}
translate N LichessStudyTitle {Publiceren naar Lichess onderzoek}
translate N LichessStudyToPublish {Publiceren: %s (één hoofdstuk per game)}
translate N LichessStudyToken {Lichess-token:}
translate N LichessStudyCreateToken {Maak een token (scopes study:read en study:write)}
translate N LichessStudySearch {Zoek onderzoek:}
translate N LichessStudyChapterSettings {Hoofdstukinstellingen}
translate N LichessStudyOrientation {Oriëntatie:}
translate N LichessStudyOrientationAuto {Automatisch}
translate N LichessStudyAnalysisMode {Analysemodus:}
translate N LichessStudyModeNormal {Normale analyse}
translate N LichessStudyModeConceal {Volgende zetten verbergen}
translate N LichessStudyModePractice {Oefenen met de computer}
translate N LichessStudyModeGamebook {Interactieve les}
translate N LichessStudyCreateNew {Of maak een nieuwe studie aan}
translate N LichessStudyName {Naam:}
translate N LichessStudyVisibility {Zichtbaarheid:}
translate N LichessStudyVisPrivate {Privé}
translate N LichessStudyVisUnlisted {Niet vermeld}
translate N LichessStudyVisPublic {Openbaar}
translate N LichessStudyCreateAndPublish {Creëer en publiceer}
translate N LichessStudyAddByLink {Onderzoek waaraan u bijdraagt ​​(link):}
translate N LichessStudyUnnamed {Onderzoek %s}
translate N LichessStudyAddButton {Toevoegen}
translate N LichessStudyReload {Lijst opnieuw laden}
translate N LichessStudyPublishButton {Publiceren}
translate N LichessStudyPublishGames {Publiceren naar Lichess onderzoek (%s)...}
translate N LichessStudyAddedByLink {toegevoegd via link}

translate N LichessStudyNeedToken {Plak uw Lichess-token en druk op "Opslaan".}
translate N LichessStudyLoading {Je studies laden...}
translate N LichessStudyAccountStatus {Account %s: %s onderzoeken. Kies er een en druk op "Publiceren".}
translate N LichessStudyTokenInvalid {Het token bevat ongeldige tekens: kopieer het opnieuw vanuit Lichess.}
translate N LichessStudySaveTokenFirst {Sla eerst uw Lichess-token op.}
translate N LichessStudyChecking {Onderzoek controleren %s...}
translate N LichessStudyPickStudy {Kies eerst een onderzoek uit de lijst.}
translate N LichessStudyAddLinkPrompt {Plak de link van een onderzoek, b.v. https://lichess.org/study/AbCd1234}
translate N LichessStudyNameLength {De onderzoeksnaam moet 2 tot 100 tekens lang zijn.}
translate N LichessStudyCreating {Onderzoek "%s" maken...}
translate N LichessStudyCreateFailed {Kon het onderzoek "%s" niet maken: %s\n\nEr is niets gepubliceerd.}
translate N LichessStudyDbClosed {De database is niet langer geopend.}
translate N LichessStudyTooManyGames {Je hebt %s-games geselecteerd, maar een Lichess-onderzoek bevat maximaal %s-hoofdstukken.}
translate N LichessStudyNoGame {Er staat geen spel op het bord.\n\nOm spellen vanuit een database te publiceren, selecteert u ze in de Spellijst en gebruikt u het rechtermuisknopmenu.}
translate N LichessStudyNoUsername {Kan de gebruikersnaam uit het Lichess-antwoord niet lezen.}
translate N LichessStudyCurlNotFound {curl niet gevonden: het is nodig om met Lichess te praten.}
translate N LichessStudyGameNotFound {Spel %s niet gevonden in de database.}
translate N LichessStudyCannotRead {Kan spel %s: %s niet lezen}

translate N LichessStudyFull {de studie is vol: een Lichess studie bevat maximaal %s hoofdstukken.}
translate N LichessStudyNoAnswer {Geen antwoord van Lichess: controleer uw internetverbinding.}
translate N LichessStudy401 {Ongeldig of verlopen token (401).}
translate N LichessStudy403 {Toestemming geweigerd (403): het token mist de bereiken study:read/study:write, of u kunt niet naar dit onderzoek schrijven.}
translate N LichessStudy404 {Studie niet gevonden (404), of deze is privé en je bent geen lid.}
translate N LichessStudy429 {Te veel verzoeken aan Lichess (429): wacht een minuut en probeer het opnieuw.}
translate N LichessStudyHttpError {Lichess (HTTP %s): %s}
translate N LichessStudyUnexpected {Onverwacht antwoord van Lichess (HTTP %s). %s}
translate N LichessStudyNetworkError {Netwerkfout: %s}

translate N LichessStudyOvfFree {"%s" heeft slechts %s gratis hoofdstukken van %s (de Lichess-limiet), maar je wilt %s-games publiceren.}
translate N LichessStudyOvfFull {"%s" is vol: een Lichess studie bevat maximaal %s hoofdstukken.}
translate N LichessStudyOvfQuestion {%s\n\nWat wil je doen?}
translate N LichessStudyOvfFirst {Publiceer hier alleen de eerste %s-games (%s wordt niet gepubliceerd)}
translate N LichessStudyOvfSplit {Publiceer hier de eerste %s-games en de andere %s in een nieuw onderzoek}
translate N LichessStudyOvfAllNew {Publiceer alle %s-games in een nieuw onderzoek}
translate N LichessStudyOvfName {Nieuwe onderzoeksnaam:}

translate N LichessStudyCancelled {Publiceren geannuleerd: er is niets gepubliceerd.}
translate N LichessStudyCheckingFree {Vrije hoofdstukken controleren in "%s"...}
translate N LichessStudyPublishing {%s game(s) publiceren naar "%s...}
translate N LichessStudyGamesNotPublished {Games niet gepubliceerd omdat het onderzoek vol is: %s.}
translate N LichessStudyEmptyNew {De nieuwe studie "%s" is gemaakt, maar bevat geen van de spellen (%s).}
translate N LichessStudyNothingPublished {Er is niets gepubliceerd.%s}
translate N LichessStudyReport {%s van %s hoofdstukken gemaakt (%s).%s\n\nHet onderzoek in je browser openen?}
translate N LichessStudyReportItem {%s in "%s"}
translate N LichessStudyNoChapters {Er is geen hoofdstuk gemaakt.%s}
translate N LichessStudyReports {Lichess rapporteert: %s}

translate N About {Over}
translate N AboutConfigDir {Configuratiemap: %s}
translate N Back {Terug}
translate N Apply {Toepassen}
translate N Browse {Bladeren} ;
translate N Cancel {Annuleren}
translate N Continue {Verder gaane}
translate N Clear {Leegmaken}
translate N Close {Sluiten}
translate N Contents {Inhoud} ;
translate N Defaults {Standaard}
translate N InvertSearch {Zoekopdracht omkeren}
translate N Delete {Wis}
translate N Graph {Grafiek}
translate N Help {Help}
translate N Hide {Verbergen}
translate N Import {Importeren}
translate N Index {Index}
translate N LoadGame {Partij laden}
translate N PgnOpenInViewer {Openen in PGN-viewer}
translate N MergeGame {Partij Samenvoegen}
translate N MergeVariation {Variatie samenvoegen}
translate N MergeVariationIn {Variatie samenvoegen}
translate N MergeGames {Voeg Partijen Samen}
translate N MergeIncludeVars {Voeg variaties en opmerkingen toe}
translate N MergeUpToMove {Tot verplaatsen:}
translate N MergeUnsavedGame {het open spel, nog niet opgeslagen}
translate N MergeChooseGame {Kies het spel waarin u wilt samenvoegen in de lijst.}
translate N MergeNothingNew {Dit spel heeft al deze zetten al.}
translate N Preview {Proefbeeld}
translate N Revert {Terugkeren}
translate N Rename {Hernoemen}
translate N Save {Bewaren}
translate N Presets {Voorinstellingen}
translate N SavePreset {Zoekvoorinstelling opslaan}
translate N PresetName {Voorkeuzenaam:}
translate N Search {Zoeken}
translate N Stop {Stop}
translate N Store {Opbergen}
translate N Update {Bijwerken}
translate N ChangeOrient {Wijzigen venster orientatie}
translate N ShowIcons {Toon Ikonen} ;
translate N None {Geen}
translate N First {Eerste}
translate N Current {Huidige}
translate N Last {Laatste}

# General messages:
translate N game {Partij}
translate N games {Partijen}
translate N move {Zet}
translate N moves {Zetten}
translate N all {Alle}
translate N Yes {Ja}
translate N No {Nee}
translate N AreYouSure {Weet je het zeker?}
translate N Both {Beide}
translate N King {Koning}
translate N Queen {Dame}
translate N Rook {Toren}
translate N Bishop {Loper}
translate N Knight {Paard}
translate N Pawn {Pion}
translate N White {Wit}
translate N Black {Zwart}
translate N Player {Speler}
translate N Rating {Eloklassering}
translate N RatingDiff {EloklasseringsVerschil (Wit - Zwart)}
translate N AverageRating {Gemiddelde elo rangschikking} ;
translate N Event {Evenement}
translate N Site {Plaats}
translate N Country {Land}
translate N IgnoreColors {Kleuren negeren}
translate N Date {Datum}
translate N EventDate {Datum evenement}
translate N Decade {Decennium}
translate N Year {Jaar}
translate N Month {Maand}
translate N Months {Januari Februari Maart April Mei Juni Juli Augustus September October November December}
translate N Days {Zon Maa Din Woe Don Vri Zat}
translate N YearToToday {Een jaar geleden}
translate N YearToTodayTooltip {Stel de datum in van 1 jaar terug naar vandaag}
translate N Result {Uitslag}
translate N Round {Ronde}
translate N Length {Lengte}
translate N ECOCode {ECO Code}
translate N ECO {ECO}
translate N Deleted {Verwijderd}
translate N SearchResults {Zoekresultaten}
translate N OpeningTheDatabase {Database aan het Openen}
translate N Database {Database}
translate N MenuDatabaseSlot {Basis %d: %s}
translate N MenuImportIntoSlot {in %d: %s}
translate N Filter {Filter}
translate N noGames {Geen partijen}
translate N allGames {Alle partijen}
translate N empty {leeg}
translate N clipbase {Klembord}
translate N score {Score}
translate N StartPos {Begin stelling}
translate N Total {Totaal}
translate N readonly {alleen-lezen}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate N DbDlBusy {Er wordt al een gamecollectie geïmporteerd. Wacht tot het klaar is.}
translate N DbDlTarget {Zet de spellen erin:}
translate N DbDlNewBase {Een nieuwe databank}
translate N DbDlNoDuplicates {Partijen die al in een open database staan ​​(dezelfde spelers, datum, resultaat en zetten) worden overgeslagen, dus als u later opnieuw importeert, worden alleen de nieuwe partijen toegevoegd.}
translate N DbDlNewBaseTitle {Geef de nieuwe database een naam}
translate N DbDlBaseOpen {De databank %s is geopend. Sluit het of kies een andere naam.}
translate N DbDlConfirm {%d-bestanden, %s in totaal, worden gedownload en uitgepakt. Uitgepakt hebben de games tijdens het importeren meerdere malen zoveel vrije schijfruimte nodig. Doorgaan?}
translate N DbDlDownloading {%s downloaden: %s van %s}
translate N DbDlDownloadingNoSize {%s downloaden: %s}
translate N DbDlUnpacking {Uitpakken %s...}
translate N DbDlFailed {%s kon niet worden gedownload:
%s}
translate N DbDlUnreachable {De server kan niet worden bereikt of heeft het bestand niet meer.}
translate N DbDlIncomplete {De download stopte voordat het hele bestand was aangekomen.}
translate N DbDlNoDownloader {Voor het downloaden is curl nodig, of het Tcl tls-pakket.}
translate N DbDlNo7z {Voor het uitpakken van een .7z-bestand is 7-Zip (7zz, 7z of 7za) of bsdtar nodig. Installeer een van deze, of pak het bestand zelf uit en kies het .pgn- of .si5-bestand erin.}
translate N DbDlUnpackFailed {%s kon niet worden uitgepakt:
%s}
translate N DbDlNoGames {Er is geen PGN-bestand of Scid-database gevonden in %s.}
translate N DbDlNeedPgn {Dit bestand is een Scid-database, die alleen een nieuwe database kan worden. Om games aan een open database toe te voegen, downloadt u in plaats daarvan een van de PGN-bestanden.}
translate N DbDlExists {%s bestaat al. Kies een andere naam voor de nieuwe database.}
translate N DbDlLumbraBrowser {Lumbra's Gigabase kan alleen worden gedownload vanaf de webpagina, die nu in uw browser wordt geopend.}
translate N DbDlLumbraNew {Voor een nieuwe database downloadt u "Lumbra's Gigabase OTB, si5 - Scid 5.0" (of "Online"), of een van de PGN-bestanden.}
translate N DbDlLumbraUpdate {Om de database up-to-date te houden, downloadt u een PGN-bestand zoals "OTB gedeeltelijk %d". Partijen die al in de database staan, worden overgeslagen.}
translate N DbDlLumbraThenChoose {Wanneer het downloaden is voltooid, kiest u het gedownloade bestand.}
translate N DbDlLumbraWaiting {Klik op OK wanneer het downloaden is voltooid en kies vervolgens het gedownloade bestand.}
translate N DbDlLumbraFiles {Lumbra's Gigabase-bestanden}
translate N DbDlChooseFile {Kies het gedownloade Gigabase-bestand van Lumbra}
translate N DbImportTwicLatest {TWIC importeren (nieuwste)}
translate N DbImportTwicCurrentYear {TWIC importeren (huidig ​​jaar)}
translate N DbImportTwicAll {TWIC importeren (alle problemen)}
translate N DbDlTwicChecking {Laatste TWIC-probleem controleren...}
translate N DbDlTwicProgress {TWIC #%d (%d van %d) downloaden...}
translate N DbDlTwicUnpacking {TWIC # uitpakken en samenvoegen%d (%d van %d)...}
translate N DbDlTwicMissing {%d van %d TWIC-problemen konden niet worden gedownload:
%s

De gedownloade uitgaven importeren?}

# Import games (skip duplicates):
translate N ImportInto {Importeren in:}
translate N ImportStripComments {Verwijder opmerkingen uit geïmporteerde games}
translate N Clipbase {Clipbasis}
translate N NoWritableDatabases {Er zijn geen beschrijfbare databases geopend. Open of maak eerst een database.}
translate N Imported {Geïmporteerd}
translate N Updated {Bijgewerkt}
translate N Into {naar binnen}
translate N Skipped {Overgeslagen}
translate N DuplicateGame {duplicaat spel}
translate N DuplicateGames {dubbele spellen}
translate N PgnErrorsWarnings {PGN-fouten/waarschuwingen:}
translate N NoPgnErrorsWarnings {zonder PGN-fouten of waarschuwingen.}
translate N NoPgnGameFound {De te plakken tekst bevat geen PGN-spel.}
translate N AddGamesConfirm {%1$d partijen toevoegen aan de database "%2$s"?}
translate N NoGameSelected {Er is geen spel geselecteerd in de lijst}
translate N GameCopied {Spel gekopieerd naar het klembord}
translate N GamesCopied {%d games gekopieerd naar het klembord}
translate N GamePasted {Spel geplakt vanaf het klembord}
translate N GamesPasted {%d games geplakt vanaf het klembord}

# Standard error messages:
translate N ErrNotOpen {Deze database is niet geopend.} ;
translate N ErrReadOnly {Deze database is alleen lezen; kan niet veranderd worded.} ;
translate N ErrSearchInterrupted {Zoeken werd onderbroken; de resultaten zijn onvolledig.} ;
translate N ErrNoClockComments {Er zijn geen [%clk] klokcommentaren gevonden in dit spel.    Voeg kloktijden toe via het opmerkingenvenster (Ctrl+E) om deze functie te gebruiken.}
translate N WebInterfaceMissing {De webinterface (scid-web) maakt geen deel uit van deze installatie. Het wordt geleverd met de releasepakketten na versie 5.1.4.88.}
translate N WebInterfaceFailed {De webinterface kan niet starten:}
translate N WebInterfaceOpenBases {Databases die in scidCommunity worden geopend, zijn alleen-lezen geopend in de webinterface. Om games vanuit de browser op te slaan, sluit u eerst hier de database.\n\nEen database die in de browser is geopend, kan hier pas worden geopend als de webinterface stopt.}
translate N WebInterfaceOpenBasesWin {Databases die in scidCommunity zijn geopend, kunnen niet in de webinterface worden geopend. Als u er een in de browser wilt gebruiken, sluit u deze eerst hier.\n\nEen database die in de browser is geopend, kan hier pas worden geopend als de webinterface stopt.}
translate N ErrFileInUse {Fout: het bestand is al in gebruik. Sluit alle andere toepassingen die deze database gebruiken.}

# Drag and drop
translate N DndCannotOpenUri {Kan URI niet openen}
translate N DndInvalidUri {Ongeldige URI}
translate N DndUriRejected {URI afgewezen}
translate N DndUriRejectedDetail {Scid-databases (.si5, .si4, .si3) of PGN/EPD-bestanden.}
translate N DndEmptyUriList {Geen bestanden gevonden in neergezette URI-lijst}
translate N DndOwnerDidntRespond {Neerzetten mislukt: selectie-eigenaar heeft niet gereageerd}




# Game information:
translate N twin {Dubbele partijen}
translate N deleted {Gewist}
translate N comment {Commentaar}
translate N hidden {Verborgen}
translate N LastMove {Laatste zet}
translate N NextMove {Volgende zet}
translate N GameStart {Start partij}
translate N LineStart {Start variant}
translate N GameEnd {Einde partij}
translate N LineEnd {Einde variant}

# Player information:
translate N PInfoAll {Resultaten voor <b>alle</b> partijen}
translate N PInfoFilter {Resultaten voor <b>filter</b> partijen}
translate N PInfoAgainst {Resultaten tegen}
translate N PInfoMostWhite {Meest gespeelde opening als Wit}
translate N PInfoMostBlack {Meest gespeelde opening als Zwart}
translate N PInfoRating {Geschiedenis Elo Klassering}
translate N PInfoBio {Biografie}
translate N PInfoEditInfo {Bewerk informatie}
translate N PInfoEloFile {Bestand}

# Tablebase information:
translate N Draw {Remise}
translate N with {met}
translate N only {alleen}
translate N lose {verliezen}
translate N loses {verliest}

# Tip of the day:
translate N Tip {Tip}
translate N TipAtStartup {Tip bij opstarten}
translate N TipConvertPGN {U kunt betere prestaties verkrijgen door PGN-bestanden te converteren}

# Tree window menus:
menuText N TreeFile "BoomDataBestand" 0
menuText N TreeFileFillWithBase "Vul de Cache met DataBestand" 0 {Vul het cache bestand met alle partijen in het huidige databestand}
menuText N TreeFileFillWithGame "Vul de cache met de partij" 0 {Vul het cache bestand met het huidige speel in het huidige databestand}
menuText N TreeFileSetCacheSize "Cache grootte" 0 {Stel de grootte van het cache bestand in}
menuText N TreeFileCacheInfo "Cache info" 0 {Vraag informatie over het gebruik van de cache}
menuText N TreeFileSave " BoomData Bewaren" 0 {Bewaar de boomdata in een boomcache (.stc) bestand}
menuText N TreeFileFill "Vullen boomcache bestand" 0 \
  {Vul het boomcache bestand met algemene opening stellingen}
menuText N TreeFileBest "Lijst beste partijen" 0 {Weergeven van de lijst met beste partijen}
menuText N TreeFileGraph "Grafiek-venster" 0 \
  {Weergeven van de grafiek voor deze tak}
menuText N TreeFileCopy "Kopieer boom tekst naar klembord" 0 \
  {Kopieren van de boomstatistieken naar het klembord}
menuText N TreeFileClose "Zoekboom venster sluiten" 0 {Sluiten van het zoekboom venster}
menuText N TreeMask "Masker" 0
menuText N TreeMaskNew "Nieuw" 0 {Nieuw masker}
menuText N TreeMaskOpen "Open" 0 {Open mask}
menuText N TreeMaskOpenRecent "Open recent" 0 {Open recent masker}
menuText N TreeMaskSave "Bewaar" 0 {Bewaar het masker}
menuText N TreeMaskClose "Sluiten" 0 {Sluit het masker}
menuText N TreeMaskFillWithGame "Vullen met partij" 0 {Vul het masker met de partij}
menuText N TreeMaskFillWithBase "Vullen met databestand" 0 {Vul het masker met alle partijen in het databestand}
menuText N TreeMaskInfo "Info" 0 {Toon de statistieken voor het huidige masker}
menuText N TreeMaskDisplay "Toon masker overzicht" 0 {Toon maskerdata in boomvorm}
menuText N TreeMaskSearch "Zoek" 0 {Zoek in huidig masker}
menuText N TreeSort "Sorteren" 0
menuText N TreeSortAlpha "Alfabetisch" 0
menuText N TreeSortECO "ECO code" 0
menuText N TreeSortFreq "Frequentie" 0
menuText N TreeSortScore "Punten" 0
menuText N TreeOpt "Opties" 0
menuText N TreeOptSlowmode "Trage modus" 0 {Trage modus voor updates (hoge nauwkeurigheid)}
menuText N TreeOptFastmode "Snelle modus" 0 {Snelle modus voor updates (geen omwisselingen van zetten)}
menuText N TreeOptFastAndSlowmode "Snelle en trage modus" 0 {Eerst snelle modus en daarna trage modus voor updates}
menuText N TreeOptStartStop "Auto verversing" 0 {Zet automatische verversing van het boomvenster op/af}
menuText N TreeOptLock "Vergrendelen" 0 {Vergrendelen/Ontgrendelen van de boom bij de huidige database}
menuText N TreeOptAutoLoadMask "Laatste masker automatisch laden" 0 \
  {Open automatisch het meest recent gebruikte masker wanneer een boomvenster wordt geopend}
menuText N TreeOptTraining "Training" 0 {Aan/Uit zetten training modus}
menuText N TreeOptDepth "Diepte verplaatsen" 0 {Aantal halve zetten dat in de boomstructuur moet worden weergegeven (1-4)}
menuText N TreeOptAutosave "Autom.cache-data Bewaren" 4 \
  {Automatisch bewaren van het cache bestand bij sluiten boomvenster}
menuText N TreeHelp "Help" 0
menuText N TreeHelpTree "Hulp bij zoekboom" 0
menuText N TreeHelpIndex "Index" 0
menuText N TreeFindGames "Partijen met annotatie zoeken" 0 {Maak de lijst met partijen waarin deze zet met een annotatie is gespeeld}
translate N SaveCache {Cache Bewaren}
translate N Training {Training}
translate N PlayFromHere {Speel vanaf hier}
translate N PlayFromHereHelp {De motor antwoordt wanneer de tijd- of dieptelimiet als eerste wordt bereikt. Nul betekent geen limiet voor dat veld.}
translate N PlayFromHereLimit {Stel de tijd- en dieptelimiet in}
translate N PlayFromHereBusy {Voltooi eerst de huidige recensie of voltooi het spel.}
translate N TreeTrainingEndOfLine {Einde van de lijn bereikt.}
translate N TreeTrainingMoveNotInBase {Deze zet staat niet in de database.}
translate N LockTree {Boom Vergrendelen}
translate N TreeDepth {Boomdiepte (halve zetten):}
translate N TreeLocked {Vergrendeld}
translate N TreeTimingSearch {zoekopdracht}
translate N TreeTimingStats {statistieken}
translate N TreeBest {Beste}
translate N TreeBestGames {Boom Beste partijen}
translate N TreeFindAnyAnn {willekeurige annotatie}
translate N TreeFindStalePos {De huidige stelling komt niet meer overeen met de geannoteerde boompositie.\nGa er naar terug en probeer het opnieuw.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate N TreeTitleRow \
{Zet                           ECO    Frekwentie    Score  GemElo Prest avLen GemJaar %Remises  %Winnennen} ;
translate N TreeTotal {TOTAAL}
translate N TreeWindowTitle {Boom}
translate N DoYouWantToSaveFirst {Wil u eerst de verandering bewaren?}
translate N AddToMask {Toevoegen aan het Masker}
translate N RemoveFromMask {Verwijderen uit het Masker}
translate N AddThisMoveToMask {Voeg deze zet toe aan het Masker}
translate N SearchMask {Zoek in Masker}
translate N DisplayMask {Toon Masker}
translate N Nag {Nag code}
translate N Marker {Aanwijzer}
translate N Include {Invoegen}
translate N Exclude {Weglaten}
translate N MainLine {Hoofdvariant}
translate N Bookmark {Bladwijzer}
translate N NewLine {Nieuwe variant}
translate N ToBeVerified {Na te kijken}
translate N ToTrain {Trainen}
translate N Dubious {Twijfelachtig}
translate N ToRemove {Verwijderen}
translate N NoMarker {Geen aanwijzer}
translate N ColorMarker {Kleur}
translate N WhiteMark {Wit}
translate N GreenMark {Groen}
translate N YellowMark {Geel}
translate N BlueMark {Blauw}
translate N RedMark {Rood}
translate N CommentMove {Commentaar op zet}
translate N CommentPosition {Commentaar op stelling}
translate N AddMoveToMaskFirst {Voeg de zet eerst toe aan het masker}
translate N OpenAMaskFileFirst {Open eerst een maskerbestand}
translate N Positions {Stellingen}
translate N Moves {Zetten}

# Finder window:
menuText N FinderFile "Bestand" 0
menuText N FinderFileSubdirs "Kijken in subdirectories" 0
menuText N FinderFileClose "Sluiten bestandszoeker" 0
menuText N FinderSort "Sorteren" 0
menuText N FinderSortType "Type" 0
menuText N FinderSortSize "Grootte" 0
menuText N FinderSortMod "Gewijzigd" 0
menuText N FinderSortName "Naam" 0
menuText N FinderSortPath "Pad" 0
menuText N FinderTypes "Types" 0
menuText N FinderTypesScid "Scid databases" 0
menuText N FinderTypesOld "Oud formaat Scid databases" 0
menuText N FinderTypesPGN "PGN bestanden" 0
menuText N FinderTypesEPD "EPD (boek) bestanden" 0
menuText N FinderTypesRep "Repertorium bestanden" 0
menuText N FinderHelp "Help" 0
menuText N FinderHelpFinder "Bestandszoeker Help" 0
menuText N FinderHelpIndex " Bestandszoeker Help Inhoud" 0
translate N FileFinder {Bestandszoeker}
translate N FinderDir {Folder}
translate N FinderDirs {Folders}
translate N FinderFiles {Bestanden}
translate N FinderUpDir {Hogere Folder}
translate N FinderCtxOpen {Open}
translate N FinderCtxBackup {Reservecopie}
translate N FinderCtxCopy {Copieren}
translate N FinderCtxMove {Verplaatsen}
translate N FinderCtxDelete {Verwijderen}

# Player finder:
menuText N PListFile "Bestand" 0
menuText N PListFileUpdate "Bijwerken" 0
menuText N PListFileClose "Dichtbij Speler Vinder" 0 ;
menuText N PListSort "Sorteren" 0
menuText N PListSortName "Naam" 0 ;
menuText N PListSortElo "Elo" 0
menuText N PListSortGames "Partijen" 0 ;
menuText N PListSortOldest "Oudste" 0 ;
menuText N PListSortNewest "Niewste" 0 ;

# Tournament finder:
menuText N TmtFile "Bestand" 0
menuText N TmtFileUpdate "Bijwerken" 0
menuText N TmtFileClose "Sluiten Toernooi zoeker" 0
menuText N TmtSort "Sorteren" 0
menuText N TmtSortDate "Datum" 0
menuText N TmtSortPlayers "Spelers" 0
menuText N TmtSortGames "Partijen" 0
menuText N TmtSortElo "Elo" 0
menuText N TmtSortSite "Plaats" 0
menuText N TmtSortEvent "Evenement" 1
menuText N TmtSortWinner "Winnaar" 0
translate N TmtLimit "Limiet Lijst"
translate N TmtMeanElo "Laagste gem. Elo" 
translate N TmtNone "Geen toernooien gevonden."

# Graph windows:
menuText N GraphFile "Bestand" 0
menuText N GraphFileColor "Bewaren als kleuren Postscript..." 8
menuText N GraphFileGrey "Bewaren als grijze Postscript..." 8
menuText N GraphFileClose "Venster sluiten" 0
menuText N GraphOptions "Opties" 0
menuText N GraphOptionsWhite "Wit" 0
menuText N GraphOptionsBlack "Zwart" 0
menuText N GraphOptionsBoth "Beide" 1
menuText N GraphOptionsPInfo "Speler informatie" 0
menuText N GraphOptionsEloFile "Elo uit beoordelingsbestand" 0
menuText N GraphOptionsEloDB "Elo uit de database" 0
translate N GraphFilterTitle "Filtergrafiek: frequentie per 1000 partijen"
translate N GraphAbsFilterTitle "Filtergrafiek: frequentie van de partijen"
translate N GraphWinPctTitle "Filtergrafiek: win% (1-0 en 0-1) op huidige positie per jaar"
translate N ConfigureFilter {Configureer de X-as voor Jaar, Elo en Zetten}
translate N FilterEstimate "Schat"
translate N TitleFilterGraph "scidCommunity: Filtergrafiek"
translate N WinPct "Win%"
translate N GraphLine "Lijndiagram"
translate N GraphBar "Staafdiagram"
translate N GraphPopup "Pop-upbord"
translate N PgnVarClose {Sluit alle varianten}
translate N PgnVarOpen {Open alle varianten}
translate N PgnEvaluate {Evalueer}
translate N PgnSaveEval {Evaluatie opslaan}
translate N PgnOptShort "Korte koptekst (3 regels)."
translate N PgnOptSymbols "Symbolische annotaties"
translate N PgnOptIndentC "Opmerkingen inspringen"
translate N PgnOptIndentV "Variaties inspringen"
translate N PgnOptColumn "Kolomstijl (één zet per regel)"
translate N PgnOptSpace "Spatie na zetnummers"
translate N PgnOptStripMarks "Verwijder de gekleurde vierkant-/pijlcodes"
translate N PgnOptBoldMainLine "Gebruik vetgedrukte tekst voor hoofdlijnverplaatsingen"
translate N PgnOptCenter "Centrum huidige beweging"

# Analysis window:
translate N AddAllVariations {Voeg alle varianten toe}
translate N AddMove {Toevoegen zet}
translate N RemoveMove {Verplaats verwijderen}
translate N Annotate {Annotatie}
translate N FinishGame {Beeindig de partij}
translate N StartEngine {Start de engine}
translate N LockEngine {Fixeer de engine op de huidige stelling}
translate N AnalysisCommand {Analyse commando}
translate N PreviousChoices {Voorgaande keuzes}
translate N AnnotateTime {Geef de analysetijd in seconden per zet}
translate N AnnotateAll {Voor zetten van beide zijden}
translate N AnnotateWhite {Alleen voor zetten door Wit}
translate N AnnotateBlack { Alleen voor zetten door Zwart}
translate N AnnotateBlundersOnlyScoreChange {Blunder Analyse rapport, met scorewijziging van/naar: }
translate N LowPriority {Lage CPU prioriteit} ;
translate N ConfigureInformant {Informant}
translate N Informant!? {Interessante zet}
translate N Informant? {Slechte zet}
translate N Informant?? {Blunder}
translate N Informant?! {Twijfelachtige zet}
translate N Informant+= {Wit heeft een klein voordeel}
translate N Informant+/- {Wit heeft een gematigd voordeel}
translate N Informant+- {Wit heeft een beslissend voordeel}
translate N Informant+-- {Deze partij kan als gewonnen beschouwd worden}
translate N AnalysisAutoCommentTooltip {Genereer AI-commentaar voor het hele spel}
translate N MoveLabelBest {Beste}
translate N MoveLabelExcellent {Uitstekend}
translate N MoveLabelGood {Goed}
translate N MoveLabelInaccuracy {Onnauwkeurigheid}
translate N MoveLabelMistake {Fout}
translate N MoveLabelBlunder {Grove fout}
translate N MoveLabelBrilliant {Briljant}
translate N MoveLabelGreat {Zeer goed}
translate N MoveLabelMiss {Gemiste kans}
translate N MoveLabelForced {Gedwongen}
translate N MoveLabelBook {Theorie}
translate N GameComment {Spelcommentaar}
translate N GameCommentTooltip {Scan het spel op geannoteerde zetten en genereer een AI-samenvatting}
translate N ReviewGameButton {Partij beoordelen}
translate N ReviewGameButtonTooltip {Beoordeel elke zet van de huidige lijn en geef er een label}
translate N ReviewMoveButton {Zetcommentaar}
translate N ReviewMoveButtonTooltip {Beoordeel de gespeelde zet vanaf hier en schrijf die in}
translate N ReviewSettings {Instellingen voor beoordeling}
translate N ReviewSettingsTooltip {Configure the review settings}
translate N ToolsWhatThreat {Wat is de dreiging?}
translate N ToolsWhatThreatTooltip {Vraag de engine wat de partij aan zet dreigt}
translate N WhatThreatRunning {Er loopt al een dreigingsanalyse.}
translate N WhatThreatNoEngine {Er is geen engine ingesteld. Kies er een in Gereedschappen -> Configureer motoren, of open eerst een enginevenster.}
translate N WhatThreatNoPosition {Er is geen stelling om te bekijken.}
translate N WhatThreatNoMove {Hier is geen zet om te becommentariëren. Ga eerst naar een zet in de partij.}
translate N WhatThreatFailed {De dreigingsanalyse kon niet starten: %s}
translate N WhatThreatNothingForcing {%s heeft hier niets dwingends: geen zet wint materiaal of geeft schaak.}
translate N ReviewVerifier {Verificatie-engine}
translate N ReviewVerifierOff {Uit (geen verificatie)}
translate N ReviewVarLines {Varianten om te schrijven}
translate N ReviewVarCp {Variantmarge (cp)}
translate N ReviewReplaceMarks {Vervang conflicterende cijfers en beoordelingen}
translate N ReviewLabelsTab {Etiketten}
translate N ReviewLabelsIntro {Deze kiezen welke woorden de recensie in de zetcommentaren van het spel schrijft (zowel Game Review, batchannotaties als Move Commentaar); [%eval …] wordt altijd geschreven; de bordmarkeringen worden door deze vakken niet gewijzigd.}
translate N ReviewLabelDescBest {de bovenste zet, de eerste keuze van de motor}
translate N ReviewLabelDescExcellent {een slip, minder dan 2% winstkans verloren}
translate N ReviewLabelDescGood {een slip, 2-5% winstkans verloren}
translate N ReviewLabelDescInaccuracy {een fout, 5-10% winstkans verloren}
translate N ReviewLabelDescMistake {een fout, 10-20% winstkans verloren}
translate N ReviewLabelDescBlunder {een fout, 20% of meer winstkans verloren}
translate N ReviewLabelDescBrilliant {een goed offer, de beste zet en nog niet gewonnen}
translate N ReviewLabelDescGreat {de enige zet, behoudt het spel of slaat een verloren positie op}
translate N ReviewLabelDescMiss {een winnend voordeel weggegooid}
translate N ReviewLabelDescForced {de enige legale zet, geen andere zet speelbaar}
translate N ReviewLabelDescBook {een boekzet volgt op het openingsboek}
translate N ReviewMoveWait {Wacht op de beoordelingsdiepte}
translate N ReviewMovetime {Tijdslimiet (ms)}
translate N ReviewCloudAdopted {%s from the cloud}
translate N ReviewCloudEval {Cloud pre-pass}
translate N ReviewEstimatedRating {prestatiebeoordeling (uit deze partij)}
translate N ReviewOpeningMoves {Openingszetten}
translate N ReviewFromPreset {%s (uit het engineprofiel)}
translate N ReviewProgress {Positie %s van %s wordt beoordeeld}
translate N ReviewWaitForDepth {Wachten op diepte %s}
translate N ReviewFailed {Beoordeling mislukt: %s}
translate N ReviewCoach {Coachtekst}
translate N ReviewCoachProgress {annoteren %s van %s · tekst %s van %s}
translate N ReviewCoachStreamWaiting {Wachten op het antwoord...}
translate N ReviewWriting {Bezig het verslag te schrijven...}
translate N ReviewCoachSettings {Coachinstellingen...}
translate N ReviewTab {Beoordeling}
translate N ReviewCoachTab {Coach}
translate N CoachRequestCeilingLabel {Totale tijdslimiet (seconden):}
translate N CoachRequestCeilingHint {Het hele verzoek wordt na deze lange tijd stopgezet, zelfs terwijl het nog steeds beantwoordt. Er is geen limiet die een langzaam model laat afwerken hoe lang het ook nodig is.}
translate N CoachCeilingNoLimit {Geen limiet}
translate N CoachIdleTimeoutLabel {Opgeven na geen antwoord gedurende (minuten):}
translate N CoachIdleTimeoutHint {Als er gedurende dit aantal minuten geen gegevens binnenkomen, wordt het verzoek gestopt en opnieuw geprobeerd (0 schakelt het uit). De bovenstaande totale tijdslimiet kan nog steeds een antwoord tegenhouden dat nog steeds binnenkomt.}
translate N CoachEffortLabel {Redeneringsinspanning:}
translate N CoachEffortOllamaHint {Ollama's denksetting voor dit model.}
translate N CoachEffortOllamaUnreadHint {De denkcontroles van het model konden niet worden gelezen; waar of onwaar wordt verzonden als Ollama's denkinstelling.}
translate N CoachEffortOpenAIHint {Waarden die dit eindpunt accepteert voor dit model. Een waarde die niet wordt geaccepteerd, kan de aanvraag mislukken.}
translate N CoachEffortOpenAIUnknownHint {Dit eindpunt maakt geen reclame voor zijn redeneerniveaus; dit zijn veel voorkomende namen, geen gegarandeerde lijst.}
translate N CoachEffortPGSHint {Verzonden als redenering_inspanning. standaardmodel verzendt niets; niemand wijst het denken af ​​waar het model het ondersteunt, en hogere niveaus vragen om meer nadenken.}
translate N CoachEffortPGSThinkOff {Gedocumenteerd voor dit model: het denkt niet standaard; kies hoog of maximaal om het denken aan te zetten.}
translate N CoachEffortPGSThinkOn {Gedocumenteerd voor dit model: het denkt standaard; kies geen voor een snel, direct antwoord.}
translate N CoachThinkingLevelLabel {Denkniveau:}
translate N CoachThinkingBudgetLabel {Denkbudget:}
translate N CoachEffortGeminiLevelHint {Hoeveel het model mag nadenken voordat het antwoordt.}
translate N CoachEffortGeminiBudgetHint {Tokens die het model aan denken mag besteden, of 0 om het denken uit te schakelen waar het model dit toestaat.}
translate N CoachEffortDeepSeekHint {De redenering van DeepSeek voor dit verzoek.}
translate N CoachModelsLoading {Modellen laden...}
translate N CoachModelsNeedKey {Voer eerst een API-sleutel in om de modellijst te laden.}
translate N CoachModelsNeedEndpoint {Voer eerst een eindpunt in om de modellijst te laden.}
translate N CoachModelsFailed {Kan de modellijst niet laden}
translate N CoachPresetLabel {Voorinstelling:}
translate N CoachPresetSaveAs {Opslaan als...}
translate N CoachPresetUpdate {Update}
translate N CoachPresetDelete {Verwijderen}
translate N CoachPresetName {Voorkeuzenaam:}
translate N CoachPresetSaveTitle {Voorinstelling opslaan}
translate N ReviewCoachNoModel {Coachtekst staat aan, maar er is geen model ingesteld. Open de verslaginstellingen en kies het tabblad Coach om een provider en model te kiezen.}
translate N ReviewCoachKept {Verslag geannuleerd: %s van %s coachnotities zijn bewaard.}
translate N ReviewCoachFailed {Coachproza: %s van %s antwoorden mislukten; %s kwam terug met proza. De eerste fout was: %s}
translate N ReviewCoachDiscarded {Het verslag is klaar, maar de coachtekst is weggegooid: er is een andere partij geopend terwijl het model schreef.}
translate N ReviewCoachSummaryLabel {Samenvatting}
translate N ReviewCoachLevelLabel {Niveau}
translate N ReviewCoachOpeningLabel {Opening}
translate N ReviewCoachOpeningPhase {Openingsfase}
translate N ReviewCoachMiddlegamePhase {Middenspel fase}
translate N ReviewCoachEndgamePhase {Eindspel fase}
translate N ReviewCoachPhase {beweegt %d-%d - nauwkeurigheid W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate N ReviewReportMarker {Spelrecensie}
translate N ReviewReportSide {%s: %s%% nauwkeurigheid, ACPL %d}
translate N ReviewReportKeyMoments {Belangrijke momenten: %s}
translate N ReviewReportPhases {Fasen: %s}
translate N ReviewReportPhase {%s beweegt %d-%d (%s %.1f / %s %.1f)}
translate N ReviewReportOpening {opening}
translate N ReviewReportMiddlegame {middenspel}
translate N ReviewReportEndgame {eindspel}
translate N TimeMs {Tijd (ms)}


# Book window
translate N Book {Openingenboek}
translate N OtherBookMoves {Boek van de tegenspeler}
translate N OtherBookMovesTooltip {Zetten waarvoor de tegenspeler een antwoord heeft}
translate N Alphabetical {Alfabetisch}
translate N BookCount {Boeken}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate N ObrBookMove {Beweging}
translate N ObrBookGames {Spellen}
translate N ObrBookFrequency {Frequentie}
translate N ObrBookScore {Scoren}
translate N ObrBookWDB {W/D/B%}
translate N ObrBookElo {Elo}
translate N ObrBookPerf {Perf}
translate N ObrBookNoStats {(geen statistieken)}
translate N ObrBookDetail {%s %d games (frequentie %.1f%%): +%d =%d -%d (wit/gelijkspel/zwart) score %.1f%% Elo %s Perf %s kleur %s markeert 0x%02X}
translate N ObrColourRed {rood}
translate N ObrColourBlue {blauw}
translate N ObrColourGreen {groente}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate N CtgChooseSource {Kies het CTG-boek (.ctg): de .cto- en .ctb-bestanden moeten in dezelfde map staan}
translate N CtgChooseDest {Kies waar u het OBR-boek (.obr) wilt opslaan}
translate N CtgConverting {Converteren}
translate N CtgConvertDone {Boek opgeslagen:}

# Configure Engines dialog:
translate N EngineList {Configureer motoren}
translate N EngineName {Naam}
translate N EngineCmd {Commando}
translate N EngineArgs {Parameters}
translate N EngineLimits {Limieten}
translate N EngineLimitsHint {Laat een veld leeg voor geen limiet.}
translate N EngineLimitsInvalid {De diepte moet 1-500 zijn en de tijdslimiet 1-3600000 ms; laat een veld leeg voor geen limiet.}
translate N EngineDir {Folder}
translate N EngineElo {Elo}
translate N EngineTime {Datum}
translate N EngineNew {Nieuw}
translate N EngineEdit {Bewerk}
translate N EngineRequired {Velden in <b>vet</b> zijn vereist; de andere facultatief}
translate N EngineNameInUse {Er bestaat al een engine met de naam %s. Deze opslaan als %s?}
translate N EngineProtocol {Communicatieprotocol}
translate N EngineNotation {Notatie van de zetten}
translate N EngineFlipEvaluation {Evaluatieperspectief omdraaien}
translate N EngineShowLog {Toon communicatielogboek}
translate N EboardGuideReplay {E-board: begeleide herhaling}
translate N EboardGuideReplayTip {Zodra u de zet heeft gedaan, licht het bord op en gaat u verder met de volgende zet van het spel}
translate N EboardGuidePause {E-board: pauzeren voor de volgende zet (seconden)}
translate N EboardGuidePauseTip {Tijd om na te denken nadat u een zet heeft gedaan, voordat het bord de volgende oplicht}
translate N EboardGuidePauseAnnotated {E-board: stop bij geannoteerde zetten}
translate N EboardGuidePauseAnnotatedTip {Wanneer een zet een commentaar- of annotatiemarkering heeft (!!, !, !?, ?!, ?, ??), wacht dan op Vooruit voordat je de volgende zet aansteekt}
translate N EngineNetworkd {Accepteer externe verbindingen}
translate N EngineSelect {Selecteer de huidige motor}
translate N EngineAddLocal {Voeg een lokale engine toe}
translate N EngineAddRemote {Voeg een externe motor toe}
translate N EngineReload {Herlaad de huidige engine}
translate N EngineClone {Maak een kopie van de huidige engine}
translate N EngineDuplicate {Dupliceren}
translate N EngineDelete {Verwijder de huidige engine}
translate N EngineOpenWindow {Open het motorvenster}
translate N EngineShortcut {Snelkoppeling}
translate N EngineShortcutNone {Geen}
translate N EngineShortcutWindow {Venster %s (%s)}
translate N EngineShortcutKeys {Sneltoetsen}
translate N EngineShortcutKeysHelp {Kies de sleutel waarmee elk motorvenster wordt gestart. Druk op Wijzigen... en vervolgens op de gewenste toetsencombinatie. Een sleutel die al door een ander commando wordt gebruikt, wordt geweigerd.}
translate N EngineShortcutChange {Wijziging...}
translate N EngineShortcutReset {Resetten naar F2 en F3}
translate N EngineShortcutPress {Druk op de nieuwe toetsencombinatie voor Engine Window %s.\nEscape wordt geannuleerd.}
translate N EngineShortcutInUse {De sleutel %s wordt al gebruikt door een ander commando. Kies een andere.}
translate N EngineShortcutUnsafe {Kies een functietoets of een toetsencombinatie die Ctrl, Alt of Command bevat.}
translate N EngineShortcutReserved {Die sleutel wordt gereserveerd door het besturingssysteem of door tekstbewerking. Kies een andere.}

# PGN window menus:
menuText N PgnFile "Bestand" 0
menuText N PgnFileCopy "Copieer Partij naar Klipbord" 0 ;#
menuText N PgnFilePrint "Als pgn bestand Bewaren..." 0
menuText N PgnFileClose "PGN-venster sluiten" 0
menuText N PgnOpt "Opties" 0
menuText N PgnOptColor "Instellen kleuren" 10
menuText N PgnOptShort "Korte (3 regelige) kop" 0
menuText N PgnOptSymbols "Symbolen annotaties" 10
menuText N PgnOptIndentC "Inspringen (commentaar)" 12
menuText N PgnOptIndentV "Inspringen (variant)" 12
menuText N PgnOptColumn "Kolom stijl (een zet per regel)" 0
menuText N PgnOptSpace "Spatie na zetnummer" 0
menuText N PgnOptStripMarks "Verwijder gekleurde vierkante haken codes" 1
menuText N PgnOptBoldMainLine "Gebrui Dikke Tekst voo Hoofdvariant Zetten" 4 ;
menuText N PgnOptCenter "Centrum huidige beweging" 7
menuText N PgnColor "Kleuren" 0
menuText N PgnColorHeader "Kop..." 0
menuText N PgnColorAnno "Annotaties..." 0
menuText N PgnColorComments "Commentaar..." 0
menuText N PgnColorVars "Varianten..." 0
menuText N PgnColorBackground "Achtergrond kleur..." 0
menuText N PgnColorMain "Main line..." 0
menuText N PgnColorCurrent "Current move background..." 1
menuText N PgnHelp "Help" 0
menuText N PgnHelpPgn "PGN help" 0
menuText N PgnHelpIndex "Inhoud" 0
translate N PgnWindowTitle {Partij Notatie - partij %u} ;

# Notation pane (PGN window) button tooltips:
translate N TBLookupTooltip {Tablebase opzoeken op Lichess}
translate N LichessEvalTooltip {Lichess-wolkevaluatie voor huidige positie}
translate N LichessUploadTooltip {Upload het spel naar Lichess.org}
translate N ChessComTooltip {Open het spel op het Chess.com-analysebord}
translate N ChessDBTooltip {Open huidige positie in ChessDB.cn}
translate N LichessOpenExTooltip {Lichess Opening Explorer voor huidige positie}
translate N LichessMonitorTooltip {Pauzeer/hervat live updates}

# Crosstable window menus:
menuText N CrosstabFile "Bestand" 0
menuText N CrosstabFileText "Bewaren in tekstformaat..." 13
menuText N CrosstabFileHtml " Bewaren in HTML-formaat..." 13
menuText N CrosstabFileClose "Kruistabel sluiten" 0
menuText N CrosstabEdit "Bewerken" 0
menuText N CrosstabEditEvent "Evenement" 0
menuText N CrosstabEditSite "Plaats" 0
menuText N CrosstabEditDate "Datum" 0
menuText N CrosstabOpt "Opties" 0
menuText N CrosstabOptAll "Gesloten" 0
menuText N CrosstabOptSwiss "Zwitsers" 0
menuText N CrosstabOptKnockout "Knockout" 0
menuText N CrosstabOptAuto "Auto" 0
menuText N CrosstabOptAges "Leeftijd in jaren" 8
menuText N CrosstabOptNats "Nationaliteiten" 1
menuText N CrosstabOptRatings "Elo" 0
menuText N CrosstabOptTitles "Titels" 0
menuText N CrosstabOptBreaks "Tie-break scores" 4
menuText N CrosstabOptDeleted "Inclusief gewiste partijen" 8
menuText N CrosstabOptColors "Kleuren (alleen bij Zwitsers)" 0
menuText N CrosstabOptColumnNumbers "Genummerde kolommen (Alleen bij gesloten tabel)" 2
menuText N CrosstabOptGroup "Punten (groep)" 0
menuText N CrosstabSort "Sorteren" 0
menuText N CrosstabSortName "Naam" 0
menuText N CrosstabSortRating "Elo" 0
menuText N CrosstabSortScore "Score" 0
menuText N CrosstabColor "Kleuren" 0
menuText N CrosstabColorPlain "Tekst" 0
menuText N CrosstabColorHyper "Hypertekst" 1
menuText N CrosstabHelp "Help" 0
menuText N CrosstabHelpCross "Help (kruistabel)" 0
menuText N CrosstabHelpIndex "Inhoud" 0
translate N SetFilter {Zet Filter}
translate N AddToFilter {Toevoegen aan selectie}
translate N Swiss {Zwitsers}
translate N Category {Categorie} ;

# Opening report window menus:
menuText N OprepFile "Bestand" 0
menuText N OprepFileText "Bewaren in tekstformaat..." 13
menuText N OprepFileHtml " Bewaren in HTML-formaat..." 13
menuText N OprepFileOptions "Opties..." 0
menuText N OprepFileClose "Sluit rapportvenster" 0
menuText N OprepFavorites "Favorieten" 1 ;
menuText N OprepFavoritesAdd "Voeg Rapport toe..." 0 ;
menuText N OprepFavoritesEdit "Bewerk Favoriete Rapport..." 0 ;
menuText N OprepFavoritesGenerate "Genereer Rapporten..." 0 ;
menuText N OprepHelp "Help" 0
menuText N OprepHelpReport "Help (openingsrapport)" 0
menuText N OprepHelpIndex "Inhoud" 0

# Header search:
translate N HeaderSearch {Zoek naar kop}
translate N EndSideToMove {Zijde aan zet bij partijeinde} ;
translate N GamesWithNoECO {Partijen zonder ECO?}
translate N GameLength {Lengte partij}
translate N FindGamesWith {Vind partijen met vlag}
translate N StdStart {Ab-normaal begin}
translate N Promotions {Promoties}
translate N Variations {Varianten}
translate N Annotations {Annotaties}
translate N DeleteFlag {Gewist-markeringen}
translate N WhiteOpFlag {Wit opening}
translate N BlackOpFlag {Zwart opening}
translate N MiddlegameFlag {Middenspel}
translate N EndgameFlag {Eindspel}
translate N NoveltyFlag {Nieuwtje}
translate N PawnFlag {Pionnenstructur}
translate N TacticsFlag {Tactiek}
translate N QsideFlag {Damevleugel}
translate N KsideFlag {Koningsvleugel}
translate N BrilliancyFlag {Briljant}
translate N BlunderFlag {Blunder}
translate N UserFlag {Gebruiker}
translate N PgnContains {PGN bevat tekst}
translate N PgnTag {Label}
translate N TagContains {bevat}
translate N TagValuesTip {Maak een lijst van alle waarden van deze tag (bijvoorbeeld alle annotators) en het aantal games van elke tag}
translate N TagValuesNone {Geen enkel spel heeft de tag "%s".}
translate N TagValuesTotal {%1$s namen, %2$s spellen}
translate N EcoCodesTotal {%1$s-codes, %2$s spellen}
translate N TagValuesWritten {Met tekst}
translate N TagValuesReplaceTip {Selecteer een of meer namen in de lijst en vervang ze door deze}
translate N TagValuesConfirm {De tag "%1$s" van %2$s games wijzigen in "%3$s"?}
translate N Variant {Variant}
translate N Annotator {Annotator}
translate N Cmnts {Alleen geannoteerde spellen}

# Game list window:
translate N GlistNumber {Nummer}
translate N GlistWhite {Wit}
translate N GlistBlack {Zwart}
translate N GlistWElo {W-Elo}
translate N GlistBElo {Z-Elo}
translate N GlistEvent {Evenement}
translate N GlistSite {Plaats}
translate N GlistRound {Ronde}
translate N GlistDate {Datum}
translate N GlistYear {Jaar}
translate N GlistEDate {Datum evenement}
translate N GlistResult {Uitslag}
translate N GlistLength {Lengte}
translate N GlistCountry {Country}
translate N GlistECO {ECO}
translate N GlistOpening {Opening}
translate N GlistEndMaterial {Eind-Material}
translate N GlistDeleted {Verwijderd}
translate N GlistFlags {Markeringen}
translate N GlistVars {Varianten}
translate N GlistComments {Commentaar}
translate N GlistAnnos {Annotaties}
translate N GlistStart {Start}
translate N GlistGameNumber {Partij nummer}
translate N GlistAverageElo {Gemiddelde Elo}
translate N GlistRating {Beoordeling}
translate N GlistFindText {Tekst vinden}
translate N GlistMoveField {Zet}
translate N GlistEditField {Configuratie}
translate N GlistAddField {Voeg toe}
translate N GlistDeleteField {Verwijder}
translate N GlistWidth {Breedte}
translate N GlistAlign {Uitlijnen}
translate N GlistAlignL {Uitlijnen: links}
translate N GlistAlignR {Uitlijnen: rechts}
translate N GlistAlignC {Uitlijnen: centreren}
translate N GlistColor {Kleuren}
translate N GlistSep {Separator}
translate N GlistCurrentSep {-- Huidig ??--}
translate N GlistNewSort {Nieuw}
translate N GlistAddToSort {Toevoegen}

# base sorting
translate N GsortSort {Soort...}
translate N GsortDate {Datum}
translate N GsortYear {Jaar}
translate N GsortEvent {Evenement}
translate N GsortSite {Locatie}
translate N GsortRound {Ronde}
translate N GsortWhiteName {Witte naam}
translate N GsortBlackName {Zwarte naam}
translate N GsortECO {ECO}
translate N GsortResult {Resultaat}
translate N GsortMoveCount {Aantal verplaatsingen}
translate N GsortAverageElo {Gemiddelde Elo}
translate N GsortCountry {Land}
translate N GsortDeleted {Verwijderd}
translate N GsortEventDate {Datum evenement}
translate N GsortWhiteElo {Witte Elo}
translate N GsortBlackElo {Zwarte Elo}
translate N GsortComments {Opmerkingen}
translate N GsortVariations {Variaties}
translate N GsortNAGs {NAG's}
translate N GsortAscending {Oplopend}
translate N GsortDescending {Aflopend}
translate N GsortAdd {Toevoegen}
translate N GsortStore {Winkel}
translate N GsortLoad {Laden}

# menu shown with right mouse button down on game list.
translate N GlistRemoveSelectedFromFilter {Verwijder geselecteerde games uit het filter}
translate N GlistExportSelected {Geselecteerde games exporteren...}
translate N GlistRemoveThisGameFromFilter  {Remove this game from Filter}
translate N GlistRemoveGameAndAboveFromFilter  {Remove game (and all above it) from Filter}
translate N GlistRemoveGameAndBelowFromFilter  {Remove game (and all below it) from Filter}
translate N GlistDeleteGame {Maak de verwijdering van deze partij ongedaan} 
translate N GlistDeleteAllGames {Verwijder alle partijen in de filter} 
translate N GlistUndeleteAllGames {Maak de verwijdering van alle partijen in de filter ongedaan} 
translate N GlistMergeGameInBase {Voeg Partij toe aan een andere database} 

# Maintenance window:
translate N DatabaseName {Naam database:}
translate N TypeIcon {Type icoon:}
translate N NumOfGames {Partijen:}
translate N NumDeletedGames {Gewiste partijen:}
translate N NumFilterGames {Partijen in selectie:}
translate N YearRange {JaarBereik:}
translate N RatingRange {EloBereik (laag/hoog):}
translate N Description {Beschrijving} ;
translate N Flag {Markering}
translate N CustomFlags {Markering volgens keus}
translate N DeleteCurrent {Wis huidige partij}
translate N DeleteFilter {Wis geselecteerde partijen}
translate N DeleteAll {Wis alle partijen}
translate N UndeleteCurrent {Haal huidige partij terug}
translate N UndeleteFilter {Haal geselecteerde partijen terug}
translate N UndeleteAll {Haal alle partijen terug}
translate N DeleteTwins {Wis doublures}
translate N MarkCurrent {Markeer huidige partij}
translate N MarkFilter {Markeer geselecteerde partijen}
translate N MarkAll {Markeer alle partijen}
translate N UnmarkCurrent {Verwijder Markering huidige partij)}
translate N UnmarkFilter {Verwijder Markering geselecteerde partijen)}
translate N UnmarkAll {Verwijder Markering alle partijen)}
translate N Spellchecking {Spellingscontrole}
translate N Players {Spelers}
translate N Events {Evenementen}
translate N Sites {Plaatsen}
translate N Rounds {Rondes}
translate N DatabaseOps {Database bewerkingen}
translate N ReclassifyGames {Partijen ECO-classificeren...}
translate N CompactDatabase {Database compact maken = optimaliseren}
translate N SortDatabase {Database sorteren}
translate N AddEloRatings {Toevoegen Elo classificatie}
translate N AutoloadGame {Auto-laden partij nummer}
translate N StripTags {Verwijder PGN labels}
translate N StripTag {Verwijder label}
translate N Cleaner {Reiniger}
translate N CleanerHelp {
De Scid Reiniger zal alle onderhoudsactiviteiten die u selecteert uit onderstaande lijst, uitvoeren op de huidige database. 
De dialogen van de huidige instellingen in de ECO classificatie en verwijderen van doublures zullen worden toegepast indien u deze functies selecteert.
}
translate N CleanerConfirm {
Eens het Reiniger onderhoud is gestart, kan dit niet worden onderbroken!

Dit kan lang duren op een grote database, afhankelijk van de geselecteerde functies en de huidige instellingen.

Weet u zeker dat u de geselecteerde onderhoudsfuncties wilt uitvoeren?
}
# Twinchecker
translate N TwinCheckUndelete {omwisselen; "u" maakt de verwijdering van beide ongedaan)}
translate N TwinCheckprevPair {Vorige paar}
translate N TwinChecknextPair {Volgende paar}
translate N TwinChecker {scidCommunity: Tweeling partij verifieerder}
translate N TwinCheckTournament {Partijen in het toernooi:}
translate N TwinCheckNoTwin {Geen tweeling  }
translate N TwinCheckNoTwinfound {Er werd geen tweeling gedetecteerd voor deze partij.\n
Om tweelingen te laten zien met dit venster moet U eerst de "Verwijder tweeling partijen..." functie gebruiken. }
translate N TwinCheckTag {Deel etiket...}
translate N TwinCheckFound1 {Scid vond $result tweeling partijen}
translate N TwinCheckFound2 { en zet hun verwijder vlaggen}
translate N TwinCheckNoDelete {Er zijn geen partijen in deze databank om te verwijderen.}
translate N TwinCriteria1 { Uw instellingen voor het vinden van tweeling partijen kunnen mogelijkerwijs \n tot gevolg hebben dat partijen met gelijkaardige zetten ten onrechte als tweelingen worden aangegeven.}
translate N TwinCriteria2 {Het wordt aangeraden dat indien U "Nee" selecteert voor "dezelfde zetten" dat U dan "Ja" selecteert voor de kleuren, event, plaats, ronde, jaar en maand instellingen.\n Wil U doorgaan en de tweelingen toch verwijderen?}
translate N TwinCriteria3 {Het wordt aangeraden dat U "Ja" selecteert voor tenminste twee instellingen uit "zelfde plaats", "zelfde ronde" en "zelfde jaar".\n Wil U doorgaan en de tweelingen toch verwijderen?}
translate N TwinCriteriaConfirm {scidCommunity: Bevestig tweeling instellingen}
translate N TwinChangeTag "Veranderder de volgende partij labels:\n\n"
translate N AllocRatingDescription "Dit commando zal het huidige spellingscontrole bestand gebruiken om Elo punten toe te voegen aan partijen in deze databank. Indien een speler geen huidige Elo punten heeft maar zijn/haar punten op het moment van het spel zijn aanwezig in het spellingscontrole bestand dan zullen deze punten toegevoegd worden."
translate N RatingOverride "Overschrijf bestaande, van nul verschillende, punten?"
translate N AddRatings "Voeg Elo punten to aan:"
translate N AddedRatings {Scid voegde $r Elo punten toe aan $g partijen.}

#Bookmark editor
translate N NewSubmenu "Nieuw submenu"

# Comment editor:
translate N AnnotationSymbols  {Symbolen voor annotatie:}
translate N NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate N Comment {Commentaar:}
translate N Format {Formaat}
translate N Bold {Vetgedrukt}
translate N Italic {Cursief}
translate N Underline {Onderstrepen}
translate N TextColor {Tekstkleur...}
translate N CommentDefaultColor {Standaard commentaarkleur...}
translate N CommentFont {Lettertype...}
translate N RemoveFormatting {Opmaak verwijderen}
translate N Family {Familie}
translate N Size {Maat}
translate N FontSizeWarning {De lettergrootte moet een positief geheel getal zijn.}
translate N Green {Groente}
translate N Blue {Blauw}
translate N Red {Rood}
translate N Brown {Bruin}
translate N CustomColor {Aangepaste kleur...}
translate N InsertMark {Voeg markering toe} ;
translate N InsertMarkHelp {
Voeg toe/verwijder markering: Selecteer  kleur, type, veld.
Voeg toe/verwijder pijl: Rechtsklik twee velden.
} ;

# Nag buttons in comment editor:
translate N GoodMove {Goede zet} ;
translate N PoorMove {Slechte zet} ;
translate N ExcellentMove {Excellente zet} ;
translate N Blunder {Blunder}
translate N InterestingMove {Interessante zet} ;
translate N DubiousMove {Twijfelachtige zet} ;
translate N WhiteDecisiveAdvantage {Wit heeft beslissend voordeel} ;
translate N BlackDecisiveAdvantage {Zwart heeft beslissend voordee} ;
translate N WhiteClearAdvantage {Wit heeft duidelijk voordeel} ;
translate N BlackClearAdvantage {Zwart heeft beslissend voordeel} ;
translate N WhiteSlightAdvantage {Wit heeft licht voordeel} ;
translate N BlackSlightAdvantage {Zwart heeft licht voordee} ;
translate N WhiteCrushing {Wit heeft een verpletterend voordeel}
translate N BlackCrushing {Zwart heeft een verpletterend voordeel}
translate N Equality {Gelijk} ;
translate N Unclear {Onduidelijk} ;
translate N Diagram {Diagram} ;
translate N OnlyMove {Alleen bewegen}
translate N ActiveEquality {Gelijke kansen, actieve positie}
translate N WhiteInitiative {Wit heeft het initiatief}
translate N BlackInitiative {Zwart heeft het initiatief}
translate N WhiteAttack {Wit heeft de aanval}
translate N BlackAttack {Zwart heeft de aanval}
translate N BetterIs {Beter wel}
translate N WorseMove {Slechtere zet}
translate N EquivalentMove {Gelijkwaardige beweging}

# Board search:
translate N BoardSearch {Zoeken Bord}
translate N FilterOperation {Toepassen op huidige selectie:}
translate N SearchAllOpenDatabases {Alle geopende databases}
translate N SearchAllSkipped {Het zoeken is gestopt na een fout. %d open database(s) zijn niet doorzocht.}

# Choosing the databases a search runs on:
translate N SelectDatabases {Databases}
translate N DBSelectTitle {Databases om te doorzoeken}
translate N SelectDBPreset {Voorinstelling:}
translate N DBColumnName {Naam}
translate N DBColumnStatus {Status}
translate N DBColumnGames {Spellen}
translate N DBColumnMemory {Geheugen}
translate N DBColumnFile {Bestand}
translate N DBColumnFolder {Map}
translate N DBStatusOpen {Open #%s}
translate N DBStatusClosed {Niet geopend}
translate N DBSelectNone {Geen database geselecteerd}
translate N DBSelectOne {%s (Database %s)}
translate N DBSelectOneClosed {%s (niet geopend)}
translate N DBSelectMany {%s databases — %s niet geopend}
translate N DBSelectPicked {%s geselecteerd — %s niet geopend}
translate N DBSelectSearchMany {Zoeken in de filters van %s-databases.}
translate N DBSelectFailedOpen {%s database(s) konden niet worden geopend en werden niet doorzocht: %s}
translate N DBSelectSets {Bekeken}
translate N DBSelectSetsHint {Een weergave toont het resultaat van één zoekopdracht over verschillende databases. Zoek er opnieuw in om het te verfijnen.}
translate N DBSelectSet {Zie}
translate N DBSelectSetUse {Doorzoek deze weergave}
translate N DBSelectSetClose {dichtbij dichtbij}
translate N MergedListTitle {Samengevoegde spellijst}
translate N MergedViewTitle {Bekijk %s}
translate N MergedPrev {Vorige pagina}
translate N MergedNext {Volgende pagina}
translate N MergedStatus {%s databases, %s spellen; toont %s}
translate N Number {Nummer}
translate N MergedCopyPgn {Kopieerspellen als PGN}
translate N MergedOneList {Standaard één lijst}
translate N MergedDatabases {Databases (%s)}
translate N MergedPagerAuto {Automatisch (%s rijen)}
translate N MergedPagerAll {Alle spellen}
translate N MergedPagerCustom {Aangepast... %s}
translate N MergedPagerCustomAsk {Aangepast…}
translate N MergedPagerRows {Spellen per pagina:}
translate N MergedPagerPage {Pagina %s van %s}
translate N MergedMembersTitle {Databases}
translate N MergedMembersAdd {Database toevoegen…}
translate N MergedMembersRemove {Verwijderen}
translate N MergedNoSet {Deze weergave is niet het resultaat van een zoekopdracht en vereist dus geen databases om te bewerken.}
translate N MergedChainGone {De zoekopdrachten die deze weergave hebben opgeleverd, zijn niet meer beschikbaar, dus een database kan niet tot hetzelfde resultaat worden opgeleverd.}
translate N MergedReplay {De zoekopdrachten toepassen op %s}
translate N MergedStaleDatabase {Een database in deze lijst is gesloten. Zoek opnieuw om de lijst te vernieuwen.}
translate N MergedFlagFailed {%s van %s games konden niet worden gewijzigd: %s}
translate N SearchSetName {Bekijk %s · %s}
translate N DBPresetReplace {Er bestaat een voorinstelling met deze naam. Opslaan vervangt deze.}
translate N DBPresetHint {Vooraf ingevuld vanuit de geselecteerde databases; bewerk de naam om een ​​tweede voorinstelling over dezelfde databases op te slaan.}
translate N DBPresetDelete {De voorinstelling "%s" verwijderen?}
translate N SearchResultGone {De partij waar dit resultaat vandaan komt, staat niet meer in die database.}
translate N FilterAnd {AND (Selectie beperken)}
translate N FilterOr {OR (Selectie uitbreiden)}
translate N FilterIgnore {Selectie Ongedaan maken}
translate N FilterInvert {Omkeren}
translate N SearchType {Zoek type stelling:}
translate N SearchBoardExact {Exacte stelling (stukken op dezelfde velden)}
translate N SearchBoardPawns {Pionnen (hetzelfde materiaal, alle pionnen op dezelfde velden)}
translate N SearchBoardFiles {Lijnen (hetzelfde materiaal, alle pionnen op dezelfde lijnen)}
translate N SearchBoardAny {Willekeurig (hetzelfde materiaal, pionnen en stukken willekeurig)}
translate N SearchInRefDatabase { Zoek in database }
translate N LookInVars {Zoek in varianten}

# Moves search:
translate N MovesSearchHint {SAN beweegt in volgorde, b.v. e4 e5 Nf3. "?" komt overeen met elke enkele zet.}
translate N LastMoveIsMate {De laatste zet is mat}

# Material search:
translate N MaterialSearch {Zoeken Materiaal}
translate N Material {Materiaal}
translate N Patterns {Patroon}
translate N Zero {Niets}
translate N Any {Willekeurig}
translate N CurrentBoard {Huidige stelling}
translate N CommonEndings {Veel Voorkomende Eindspelen}
translate N CommonPatterns { Veel Voorkomende patronen}
translate N MaterialDiff {Material onevenwicht}
translate N squares {Velden}
translate N SameColor {Gelijke kleur}
translate N OppColor {Ongelijke kleur}
translate N Either {Beide}
translate N MoveNumberRange {Zet bereik }
translate N MatchForAtLeast {Op z'n minst gelijk}
translate N HalfMoves {halve zetten}

# Common endings in material search:
translate N EndingPawns {Pionnen eindspel} ;
translate N EndingRookVsPawns {Toren tegen Pion(nen)} ;
translate N EndingRookPawnVsRook {Toren en 1 Pion tegen Toren} ;
translate N EndingRookPawnsVsRook {Toren en Pionnen tegen Toren} ;
translate N EndingRooks {Toren tegen Toren Eindspel} ;
translate N EndingRooksPassedA {Toren tegen Toren met een vrije a-pion} ;
translate N EndingRooksDouble {Dubbele Toren eindspelen} ;
translate N EndingBishops {Loper tegen Loper eindspel} ;
translate N EndingBishopVsKnight {Loper tegen Paard eindspe} ;
translate N EndingKnights {Paard tegenPaard eindspel} ;
translate N EndingQueens {Dame tegen Dame eindspel} ;
translate N EndingQueenPawnVsQueen {Dame +1 pion tegen Dame} ;
translate N BishopPairVsKnightPair {Loperpaar tegen 2 Paarden middenspel} ;

# Common patterns in material search:
translate N PatternWhiteIQP {Witte Geïsoleerde pion} ;
translate N PatternWhiteIQPBreakE6 {Witte Geïsoleerde pion: d4-d5 doorbraak vs. e6} ;
translate N PatternWhiteIQPBreakC6 {Witte Geïsoleerde pion: d4-d5 doorbraak vs. c6} ;
translate N PatternBlackIQP {Zwarte Geïsoleerde pion} ;
translate N PatternWhiteBlackIQP {Witte Geïsoleerde pion  vs. Zwarte Geïsoleerde pion} ;
translate N PatternCoupleC3D4 {Witte hangende pionnen c3+d4 } ;
translate N PatternHangingC5D5 {Zwarte hangende pionnen c5+d5} ;
translate N PatternMaroczy {Maroczy Centrum ( Pionnen op c4 en e4)} ;
translate N PatternRookSacC3 {Torenoffer op c3} ;
translate N PatternKc1Kg8 {O-O-O vs. O-O (Kc1 vs. Kg8)} ;
translate N PatternKg1Kc8 {O-O vs. O-O-O (Kg1 vs. Kc8)} ;
translate N PatternLightFian {Light-Square Fianchettos (Loper-g2 vs. Loper-b7)} ;
translate N PatternDarkFian {Dark-Square Fianchettos (Loper-b2 vs. Loper-g7)} ;
translate N PatternFourFian {Four Fianchettos (Lopers op b2,g2,b7,g7)} ;

# Game saving:
translate N SaveExtraTagsHint {Extra tags: (voorbeeldformaat: Annotator "Anand, V")}
translate N Today {Nu}
translate N ClassifyGame {Partij classificeren}

# Setup position:
translate N EmptyBoard {Bord leegmaken}
translate N InitialBoard {Beginstelling}
translate N Chess960Position: {Schaak960-positie (0-959):}
translate N SideToMove {Aan zet:}
translate N MoveNumber {Zetnummer}
translate N Castling {Rokade}
translate N EnPassantFile {En Passant lijn}
translate N ClearFen {FEN leegmaken}
translate N PasteFen {FEN plakken}

translate N SaveAndContinue {Bewaar en ga door}
translate N DiscardChangesAndContinue {Laat veranderingen vallen\nen ga door}
translate N GoBack {Ga terug}

# Replace move dialog:
translate N ReplaceMove {Zet vervangen}
translate N AddNewVar {Voeg Nieuwe Variant Toe}
translate N NewMainLine {Nieuwe Hoofd Variant}
translate N ReplaceMoveMessage {Hier is al een zet.  

U kunt hem vervangen en alle volgende zetten wissen, of uw zet toevoegen als een nieuwe variant.

(U kunt deze boodschap in de toekeomst vermijden door de optie "Zet vervangen bevestigen" uit te zetten in het menu:Zetten)}

# Make database read-only dialog:
translate N ReadOnlyDialog {Als u deze database "alleen-lezen" maakt, zijn geen veranderingen toegestaan.
Er kunnen geen partijen meer worden opgeslagen of veranderd en ook geen wis-markeringen toegevoegd of verwijderd.
Elke sortering of ECO-classificering zal tijdelijk zijn dan voor deze database.

U kunt de database weer schrijf-toegankelijk maken door hem te sluiten en weer te openen.

Wilt u echt deze database alleen-lezen maken?}

# Clear game dialog:
translate N ClearGameDialog {Deze partij is gewijzigd.

Wilt u echt doorgaan en de wijzigingen niet doorvoeren?
}

# Exit dialog:
translate N ExitDialog {Wilt u Scid werkelijk afsluiten?}
translate N ExitUnsaved {De volgende databases hebben nog onopgeslagen wijzigingen in hun partijen.  Als u nu afsluit zullen deze wijzigingen verloren gaan.}

# Import window:
translate N PasteCurrentGame {Plak huidige partij}
translate N ImportHelp1 {Invoeren of plak een PGN-formaat partij in het venster hierboven.}
translate N ImportHelp2 {Alle import-fouten worden hier weergegeven.}
translate N OverwriteExistingMoves {Overschrijf bestaande zetten ?}

# ECO Browser:
translate N ECOAllSections {alle ECO code secties}
translate N ECOSection {ECO sectie}
translate N ECOSummary {Samenvatting voor}
translate N ECOFrequency {Frequentie van subcodes voor}

# Opening Report:
translate N OprepReportFor {Rapport voor}
translate N OprepTitle {Openings Rapportage}
translate N OprepReport {Rapportage}
translate N OprepGenerated {Samengesteld door }
translate N OprepStatsHist {Statistieken en Geschiedenis}
translate N OprepStats {Statistieken}
translate N OprepStatAll {Alle Rapportage Partijen}
translate N OprepStatBoth {Beide Spelers Elo}
translate N OprepStatSince {Sinds}
translate N OprepOldest {Oudste partijen}
translate N OprepNewest {Meest recente partijen}
translate N OprepPopular {Huidige Populariteit}
translate N OprepFreqAll {Frequentie over alle jaren: }
translate N OprepFreq1   {In het afgelopen jaar:      }
translate N OprepFreq5   {In de afgelopen 5 jaar:    }
translate N OprepFreq10  {In de afgelopen 10 jaar:    }
translate N OprepEvery {Eens per %u partijen}
translate N OprepUp {%u%s hoger dan alle jaren}
translate N OprepDown {%u%s lager dan alle jaren}
translate N OprepSame {zelfde als alle jaren}
translate N OprepMostFrequent {Meest frequente spelers}
translate N OprepMostFrequentOpponents {Frekwentste tegenstanders} ;
translate N OprepRatingsPerf {Elo Classificatie en Resultaten}
translate N OprepAvgPerf {Gemiddelde Elo Classificatie en Resultaten }
translate N OprepWRating {Witte Elo Classificatie }
translate N OprepBRating {Zwarte Elo Classificatie }
translate N OprepWPerf {Prestatie wit}
translate N OprepBPerf {Prestatie zwart}
translate N OprepHighRating {Partijen met de hoogste gemiddelde Elo Classificatie }
translate N OprepTrends {Resultaten trends}
translate N OprepResults {Resultaat lengtes en frequenties}
translate N OprepLength {Partij lengte}
translate N OprepFrequency {Frequentie}
translate N OprepWWins {Overwinningen wit:   }
translate N OprepBWins {Overwinningen zwart: }
translate N OprepDraws {Remises: }
translate N OprepWholeDB {hele database}
translate N OprepShortest {Kortste winst}
translate N OprepMovesThemes {Zetten en thema's}
translate N OprepMoveOrders {Zetvolgorde om rapportstelling te bereiken}
translate N OprepMoveOrdersOne \
  {Er was slechts 1 volgorde om deze stelling te bereiken:}
translate N OprepMoveOrdersAll \
  {Er waren %u zet-volgordes om deze stelling te bereiken:}
translate N OprepMoveOrdersMany \
  {Er waren %u zet-volgordes om deze stelling te bereiken. De top %u zijn:}
translate N OprepMovesFrom {Zetten vanuit de rapportstelling:}
translate N OprepMostFrequentEcoCodes {Frekwentste ECO codes} ;
translate N OprepThemes {Positionele Thema's}
translate N OprepThemeDescription {Frekwentie van  themas in de eerste %u zetten van elke partij} ;
translate N OprepThemeSameCastling {Gelijke rochades}
translate N OprepThemeOppCastling {Tegengestelde rochades}
translate N OprepThemeNoCastling {Beide zijden niet gerocheerd}
translate N OprepThemeKPawnStorm {Pionnenstorm op koningsvleugel}
translate N OprepThemeQueenswap {Dameruil}
translate N OprepThemeWIQP {Witte Geïsoleerde Damepion} ;
translate N OprepThemeBIQP {Zwarte Geïsoleerde Damepion} ;
translate N OprepThemeWP567 {Witte pion op de 5/6/7de rij}
translate N OprepThemeBP234 {Zwarte pion op de 2/3/4de rij}
translate N OprepThemeOpenCDE {Open c/d/e lijn}
translate N OprepTheme1BishopPair {Slechts 1 kant heeft loperpaar}
translate N OprepEndgames {Eindspelen}
translate N OprepReportGames {Rapportage partijen}
translate N OprepAllGames {Alle partijen}
translate N OprepEndClass {Materiaal classificatie van eindstellingen}
translate N OprepTheoryTable {Theorie tabel}
translate N OprepTableComment {Samengesteld uit de %u partijen met de hoogste Elo classificatie.}
translate N OprepExtraMoves {Extra zetten in theorie tabel}
translate N OprepMaxGames {Maximaal aantal partijen in theorie tabel}
translate N OprepMergeMoves {Verplaatsingslimiet voor samengevoegde spellen}
translate N OprepMergeUnique {Voeg alleen unieke spellen samen}
translate N OprepViewHTML { HTML zicht} ;

# Player Report:
translate N PReportTitle {Speler Rapport} ;
translate N PReportColorWhite {met Wit} ;
translate N PReportColorBlack {mee Zwart} ;
translate N PReportMoves {na %s} ;
translate N PReportOpenings {Openingen} ;
translate N PReportClipbase {Maak klipbord leeg en copieer de aan voorwaarden vervullende partijen ernaar} ;

# Piece Tracker window:
translate N TrackerSelectSingle {Linkse muisknop selecteert dit stuk.}
translate N TrackerSelectPair { Linkse muisknop selecteert dit stuk; de rechtermuisknop selecteert zijn buur.}
translate N TrackerSelectPawn { Linkse muisknop selcteert deze pion; ; de rechtermuisknop selecteert alle 8 pionnen.}
translate N TrackerStat {Statistiek}
translate N TrackerGames {% partijen met zet naar dit veld.}
translate N TrackerTime {% keer op ieder veld.}
translate N TrackerMoves {Zetten}
translate N TrackerMovesStart {Voer de zet in waar de Spoorvolger moet beginnen.}
translate N TrackerMovesStop { Voer de zet in waar de Spoorvolger moet stoppen.}

# Game selection dialogs:
translate N SelectAllGames {Alle partijen in de database}
translate N SelectFilterGames {Alleen partijen uit selectiefilter}
translate N SelectTournamentGames {Alleen partijen in huidig toernooi}
translate N SelectOlderGames {Alleen oudere partijen}

# Delete Twins window:
translate N TwinsNote {Om een dubbele partij te zijn moet deze minimaal dezelfde twee spelers en de onderstaande te selecteren criteria bevatten. Bij vondst van twee dubbele partijen wordt de kortste verwijderd. Hint: Controleer de database op spelfouten voordat doublures worden verwijderd. Dit verhoogt de kans op vinden van dubbele partijen. }
translate N TwinsCriteria {Criteria: Dubbele partijen moeten hebben...}
translate N TwinsWhich {Onderzoek welke partijen}
translate N TwinsColors {Spelers dezelfde kleur?}
translate N TwinsEvent {Hetzelfde evenement?}
translate N TwinsSite {Dezelfde lokatie?}
translate N TwinsRound {Dezelfde ronde?}
translate N TwinsYear {Hetzelfde jaar?}
translate N TwinsMonth {Dezelfde maand?}
translate N TwinsDay {Dezelfde dag?}
translate N TwinsResult {Hetzelfde resultaat?}
translate N TwinsECO {Dezelfde ECO code?}
translate N TwinsMoves {Dezelfde zetten?}
translate N TwinsPlayers {Vergelijken speler namen:}
translate N TwinsPlayersExact {Exacte overeenkomst}
translate N TwinsPlayersPrefix {Alleen eerste 4 letters}
translate N TwinsWhen {Wanner doublures verwijderen}
translate N TwinsSkipShort {Negeer alle partijen korter dan 5 zetten?}
translate N TwinsUndelete {Haal alle voor wissen gemarkeerde partijen eerst terug?}
translate N TwinsSetFilter {Selecteer alle verwijderde dubbele partijen?}
translate N TwinsComments {Altijd partijen met commentaar bewaren?}
translate N TwinsVars {Altijd partijen met varianten bewaren?}
translate N TwinsDeleteWhich {Welke partij wissen:}
translate N TwinsDeleteShorter {Kortste partij}
translate N TwinsDeleteOlder {Laagste partijnummer}
translate N TwinsDeleteNewer {Hoogste partijnummer}
translate N TwinsDelete {Verwijder partijen}

# Name editor window:
translate N NameEditType {Type naam om te wijzigen}
translate N NameEditSelect {Partijen om te wijzigen}
translate N NameEditReplace {Vervangen}
translate N NameEditWith {met}
translate N NameEditMatches {Gelijken: Druk Ctrl+1 tot Ctrl+9 om te selecteren}
translate N NameEditWildcard {Wildcard voor namen: * = willekeurige tekens (1* = begint met 1, *Whelan = eindigt met Whelan)}

# Check games window:
translate N CheckGames {Controleer spellen}
translate N CheckGamesWhich {Controleer spellen}
translate N CheckAll {Alle spellen}
translate N CheckSelectFilterGames {Alleen games in filter}

# Classify window:
translate N Classify {Classificeren}
translate N ClassifyWhich {ECO-Classificatie: welke partijen}
translate N ClassifyAll {Alle partijen (overschrijven oude ECO codes)}
translate N ClassifyYear {Alle partijen gespeeld in het afgelopen jaar}
translate N ClassifyMonth {Alle partijen gespeeld in de afgelopen maand}
translate N ClassifyNew {Alleen partijen zonder ECO code}
translate N ClassifyCodes {ECO Codes om te gebruiken}
translate N ClassifyBasic {Alleen basis codes ("B12", ...)}
translate N ClassifyExtended {Scid extenties ("B12j", ...)}
translate N ClassifyResult {ECO-classificatie voltooid: $result game(s) bijgewerkt.}

# Compaction:
translate N NameFile {Namen Bestand}
translate N GameFile {Partijen Bestand}
translate N Names {Namen}
translate N Unused {Ongebruikt}
translate N SizeKb {Grootte (Kb)}
translate N CurrentState {Huidige toestand}
translate N AfterCompaction {Na comprimeren}
translate N CompactNames {Gecomprimeerde namen bestand}
translate N CompactGames {Gecomprimeerd partijen bestand}
translate N NoUnusedNames "Er zijn geen ongebruikte namen dus het naambestand is reeds volledig gecomprimeerd."
translate N NoUnusedGames "Het partijen bestand is reeds volledig gecomprimeerd."
translate N GameFileCompacted {Het namen bestand voor de databank werd comprimeerd.}

# Sorting:
translate N SortCriteria {Criteria}
translate N AddCriteria {Toevoegen criteria}
translate N CommonSorts {Algemene sorteringen}
translate N Sort {Sorteren}

# Exporting:
translate N AddToExistingFile {Toevoegen partijen aan bestaand bestand?}
translate N ExportComments {Exporteren commentaar?}
translate N ExportVariations {Exporteren varianten?}
translate N IndentComments {Inspringen commentaar?}
translate N IndentVariations {Inspringen varianten?}
translate N ExportColumnStyle {Kolomstijl (een zet per regel)?}
translate N ExportSymbolStyle {Symbolische annotatie stijl:}
translate N ExportStripMarks {Wis vierkante haken/pijlen markeer codes uit de commentaar?}
translate N OptionsExportEol {Regeleinden:}
translate N OptionsExportEolNative {Oorspronkelijk}
translate N OptionsPGNExport {PGN-export}
translate N OptionsTagOrderIntro {Volgorde van de resterende PGN-tags bij het schrijven van een game. Het Seven Tag Roster wordt altijd als eerste geschreven, volgens de PGN-standaard.}
translate N OptionsTagOrderStr {Zeven Tag Roster (vast): Evenement, Locatie, Datum, Ronde, Wit, Zwart, Resultaat}
translate N OptionsTagOrderWhite {Witte beoordeling}
translate N OptionsTagOrderBlack {Zwarte beoordeling}
translate N OptionsTagOrderOthers {Andere labels}
translate N OptionsTagOrderSort {Sorteer andere tags alfabetisch (anders originele volgorde)}
translate N Up {Omhoog}
translate N Down {Omlaag}

# Goto game/move dialogs:
translate N LoadGameNumber {Geef het nummer van de te laden partij:}
translate N GotoMoveNumber {Ga naar zetnummer:}

# Copy games dialog:
translate N CopyAllGames {Kopieer alle spellen naar}
translate N CopyGames {Kopiëren partijen}
translate N CopyConfirm {
 Wilt u echt kopieren
 de [::utils::thousands $nGamesToCopy] geselecteerde partijen
 van database "$fromName"
 naar database "$targetName"?
}
translate N CopyErr {Kan partijen niet kopieren}
translate N CopyErrSource {de bron database}
translate N CopyErrTarget {de doel database}
translate N CopyErrNoGames {heeft geen partijen in het filter}
translate N CopyErrReadOnly {is alleen-lezen}
translate N CopyErrNotOpen {is niet geopend}

# Colors:
translate N LightSquares {Lichte velden}
translate N DarkSquares {Donkere velden}
translate N PickColorFromScreen {Kies kleur op het scherm}
translate N SaveCurrentColors {Bewaar huidige kleuren}
translate N SaveCurrentColorsHint {Voeg de huidige bordkleuren toe aan de vooraf ingestelde lijst}
translate N RemoveSavedColor {Verwijder deze opgeslagen kleurvoorinstelling}
translate N ColorPresetExists {Deze kleuren zijn al opgeslagen als voorinstelling %d}
translate N SelectedSquares {Geselecteerde velden}
translate N SuggestedSquares {Zetsuggestie velden}
translate N WhitePieces {Witte stukken}
translate N BlackPieces {Zwarte stukken}
translate N WhiteBorder {Witte rand}
translate N BlackBorder {Zwarte rand}

# Novelty window:
translate N FindNovelty {Vind Nieuwtje}
translate N Novelty {Nieuwtje}
translate N NoveltyInterrupt {Zoeken nieuwtje onderbroken}
translate N NoveltyNone {In deze partij is geen nieuwtje gevonden}
translate N NoveltyHelp {
Scid zal de eerste zet vinden in de huidige partij, waarna een stelling ontstaat die nog niet was gevonden in de database of in het ECO openingsboek.
}

# Sounds configuration:
translate N SoundsFolder {Geluidsbestanden Map} ;
translate N SoundsFolderHelp {De map moet de bestanden King.wav, a.wav, 1.wav, enz. bevatten} ;
translate N SoundsTheme {Geluid thema}
translate N SoundsThemeDefault {Standaard (Scid)}
translate N SoundsThemeHelp {Bewegings-/gebeurtenisgeluiden komen uit het geselecteerde thema. Om een ​​aangepast thema toe te voegen, kopieert u een map met uw eigen geluiden naar de themamap.}
translate N SoundsAnnounceOptions {Zet Aankondigingen Opties} ;
translate N SoundsAnnounceNew {Kondig nieuwe zetten aan als ze gedaan worden} ;
translate N SoundsMoveSoundOnly {Alleen geluid verplaatsen (aankondigingen uitschakelen)}
translate N SoundsAnnounceForward {Kondig  aan als één zet vooruit gedaan wordt} ;
translate N SoundsAnnounceBack {Kondig  aan als één zet terug gedaan of genomen wordt} ;
translate N SoundsAnnotationCues {Geluidssignalen voor annotaties (!!, !, !?, ?!, ?, ??) en opmerkingen bij het vooruitgaan}
translate N SoundsSoundDisabled {Scid kon het snack-audiopakket niet vinden bij het opstarten;\nhet geluid is uitgeschakeld.}

# Upgrading databases:
translate N Upgrading {Bijwerken}
translate N ConfirmOpenNew {
Dit is een oud formaat (Scid 3) database welke in Scid 4 niet kan worden geopend. Maar een nieuwe versie (Scid 4) is reeds aangemaakt.

Wilt u de database in het nieuwe formaat openen?
}
translate N ConfirmUpgrade {
Dit is een oud formaat (Scid 3) database. Een versie in het nieuwe formaat moet worden gemaakt, voordat het in Scid 4 kan worden gebruikt.

Bijwerken creëert een nieuwe versie van de database.

Dit kan enige tijd duren, maar het hoeft slechts eenmalig plaats te vinden. U kunt het afbreken indien het te lang duurt.

Wilt u de database nu bijwerken?
}

# Recent files options:
translate N RecentFilesMenu {Aantal recente bestanden in Bestand menu}
translate N RecentFilesExtra {Aantal recente bestand in extra submenu}

# My Player Names options:
translate N MyPlayerNamesDescription {Voeg hieronder een lijst met voorkeur spelernamen in, 1 speler per regel. Jokers (bvb "?" voor elke letter, "*" voor een reeks letters) zijn toegelaten.
Telkens een partij uit de lijst word geladen, zal het schaakbord worden gedraaid indien nodig om de partij vanuit die speler zijn perspektief te tonen.
} ;

# Computer Tournament:
translate N configComp {Toernooi configureren}
translate N Tournament {Toernooi}
translate N Available {Beschikbaar}
translate N Selected {Gekozen}
translate N RoundRobin {Ronde Robin}
translate N Gauntlet {Handschoen}
translate N CompGameNext {Volgende spel:}
translate N TimeperGame {Tijd per spel}
translate N TimeperMove {Tijd per zet}
translate N compStoreTime {Winkeltijd:}
translate N Clock {Klok}
translate N compConcurrent {Gelijktijdige spellen:}
translate N compShowBoards {Borden tonen}
translate N compCarousel {Carrousel systeem}
translate N compSaveEval {Evaluatie opslaan}
translate N compCanceledGames {Geannuleerde of time-out wedstrijden:}
translate N Replay {Opnieuw afspelen}
translate N compStart {Begin}
translate N compSave {Bewaar na elk spel}
translate N compStop {Stop na einde van actie}
translate N compRunning {Toernooi in uitvoering}
translate N Restart {Opnieuw opstarten}
translate N compFinished {Toernooi afgelopen}
translate N compStopped {Toernooi gestopt}
translate N compForceDraw {Forceer gelijkspel}
translate N compForceResign {Forceer opgeven}
translate N compAfterMove {Na zet:}
translate N compNumMoves {Aantal zetten:}
translate N compScoreLess {Score <:}
translate N compScoreGreater {Score >:}
translate N compRepeatReverse {Herhaal omgekeerd}

#Coach
translate N showblunderexists {toon dat er een blunder is}
translate N showblundervalue {toon blunder waarde}
translate N showscore {toon score}
translate N coachgame {coach partij}
translate N white {wit}
translate N black {zwart}
translate N both {beide}
translate N configurePlayEngine {Speel versus motor}
translate N UseChessClock {Gebruik schaakklok}
translate N Play {Spel}
translate N Noblunder {Geen blunder}
translate N blunder {Blunder}
translate N Noinfo {-- Geen info --}
translate N moveblunderthreshold {zet is blunder als het verlies groter is dan}
translate N limitanalysis {limiet engine analyse tijd}
translate N seconds {seconden}
translate N Abort {Breek af}
translate N Resume {Herneem}
translate N OutOfOpening {Uit de opening}
translate N NotFollowedLine {Je volgde de variant niet}
translate N DoYouWantContinue {Wil je verder gaan?}
translate N CoachIsWatching {De coach kijkt toe}
translate N Ponder {Altijd denken}
translate N LimitELO {Beperk ELO sterkte}
translate N DubiousMovePlayedTakeBack {Twijfelachtige zet gespeeld. Wil je terugnemen ?}
translate N WeakMovePlayedTakeBack {Zwakke zet gespeeld, wil je terugnemen ?}
translate N BadMovePlayedTakeBack {Slechte zet gespeeld, wil je terugnemen ?}
translate N Iresign {Ik geef op}
translate N ResultSaved {Resultaat opgeslagen}
translate N yourmoveisnotgood {Je zet is niet goed}
translate N EndOfVar {Eind van variant}
translate N Openingtrainer {Opening trainer}
translate N DisplayCM {Toon kandidaat zetten}
translate N DisplayCMValue {Toon waarde kandidaat zetten}
translate N DisplayOpeningStats {Toon statistieken}
translate N ShowReport {Toon het rapport}
translate N NumberOfGoodMovesPlayed {gespeelde goede zetten}
translate N NumberOfDubiousMovesPlayed {gespeelde twijfelachtige zetten}
translate N NumberOfMovesPlayedNotInRepertoire {gespeelde zetten niet in het repertorium}
translate N NumberOfTimesPositionEncountered {aantal keer dat deze stelling voorkwam}
translate N PlayerBestMove  {Laat alleen beste zetten toe}
translate N OpponentBestMove {Tegenstander speelt beste zetten}
translate N OnlyFlaggedLines {Enkel gemarkeerde varianten}
translate N resetStats {Herstart de statistieken}
translate N Repertoiretrainingconfiguration {Repertorium training configuratie}
translate N Loadingrepertoire {Repertorium Laden}
translate N Movesloaded {Zetten geladen}
translate N Repertoirenotfound {Repertorium niet gevonden}
translate N Openfirstrepertoirewithtype {Open eerste repertorium database met ikoon/type aan rechterzijde gezet}
translate N Movenotinrepertoire {Zet niet in Repertorium}
translate N PositionsInRepertoire {Stellingen in het repertorium}
translate N PositionsNotPlayed {Niet gespeelde stellingen}
translate N PositionsPlayed {Gespeelde stellingen}
translate N Success {Succes}
translate N DubiousMoves {Twijfelachtige zetten}
translate N OutOfRepertoire {Uit het repertorium}
translate N ConfigureTactics {Configureer takiek}
translate N ResetScores {Initialiseer scores}
translate N LoadingBase {Laad database}
translate N Tactics {Taktiek}
translate N ShowSolution {Toon oplossing}
translate N NextExercise {Volgende oefening}
translate N PrevExercise {Voorgaande oefening}
translate N StopTraining {Stop training}
translate N Next {Volgende}
translate N ResettingScore {Initialiseer score}
translate N LoadingGame {Laad partij}
translate N MateFound {Mat gevonden}
translate N BestSolutionNotFound {Beste oplossing NIET gevonden!}
translate N MateNotFound {Mat NIET gevonden}
translate N ShorterMateExists {Korter mat bestaat}
translate N ScorePlayed {Score gespeeld}
translate N Expected {verwacht}
translate N ChooseTrainingBase {Kies training base}
translate N Thinking {Denkend}
translate N AnalyzeDone {Analyse gedaan}
translate N WinWonGame {Win gewonnen partij}
translate N TacticsEngineStartFail {Kan de tactiekmotor niet starten: %s}
translate N TacticsEngineGone {De tactiekmotor is gestopt: %s}
translate N TacticsNoAssessment {De engine gaf geen beoordeling voor deze stelling}
translate N Lines {Varianten}
translate N ConfigureUCIengine {Configureer UCI engine}
translate N SpecificOpening {Specifieke opening}
translate N StartNewGame {Start nieuwe partij}
translate N Opening {Opening}
translate N StartFromCurrentPosition {Start vanaf de huidige stelling}
translate N ShowDigitalClock {Show digital clock}
translate N ClockFromGame {Start from the time recorded in the game}
translate N ClocksContinued {Clocks continued from the game}
translate N ClocksRestarted {Clocks restarted}
translate N FixedDepth {Vaste diepte}
translate N Nodes {Knooppunten} 
translate N Depth {Diepte}
translate N Time {Tijd} 
translate N SecondsPerMove {Seconden per zet}
translate N Engine {Engine}
translate N TimeMode {Tijd methode}
translate N TimeBonus {Tiid + bonus}
translate N TimeMin {min}
translate N TimeSec {sec}
translate N AllExercisesDone {Alle oefeningen gedaan}
translate N FindOpeningErrors {Vind openingsfouten}
translate N MarkTacticalExercises {Markeer de tactische oefeningen}
translate N UseBook {Gebruik boek}
translate N MultiPV {Meerder varianten}
translate N Hash {Hash Geheugentabel}
translate N OwnBook {Gebruik engine boek}
translate N BookFile {Opening boek}
translate N AddScoreToShortAnnotations {Voeg de score toe aan de korte commentaren}
translate N AddScoreToAllMoves {Voeg score toe aan alle zetten}
translate N Export {Export}
translate N BookPartiallyLoaded {Boek gedeeltelijk geladen}
# Opening names used in tacgame.tcl
translate N Reti {Reti}
translate N English {Engels}
translate N d4Nf6Miscellaneous {1.d4 Nf6 Verscheidene}
translate N Trompowsky {Trompowsky}
translate N Budapest {Boedapest}
translate N OldIndian {Oud Indisch}
translate N BenkoGambit {Benko Gambiet}
translate N ModernBenoni {Moderne Benoni}
translate N DutchDefence {Dutch Defence}
translate N Scandinavian {Scandinavian}
translate N AlekhineDefence {Alechin Verdediging}
translate N Pirc {Pirc}
translate N CaroKann {Caro-Kann}
translate N CaroKannAdvance {Caro-Kann Doorschuif}
translate N Sicilian {Siciliaans}
translate N SicilianAlapin {Siciliaans Alapin}
translate N SicilianClosed {Siciliaans Gesloten}
translate N SicilianRauzer {Siciliaans Rauzer}
translate N SicilianDragon {Siciliaans Draak}
translate N SicilianScheveningen {Siciliaans Scheveningen}
translate N SicilianNajdorf {Siciliaans Najdorf}
translate N OpenGame {Open Spel}
translate N Vienna {Weens}
translate N KingsGambit {Konings Gambiet}
translate N RussianGame {Russisch}
translate N ItalianTwoKnights {Italiaans/Tweepaardenspel}
translate N Spanish {Spaans}
translate N SpanishExchange {Spaans Ruil}
translate N SpanishOpen {Spaans Open}
translate N SpanishClosed {Spaans Gesloten}
translate N FrenchDefence {Frans}
translate N FrenchAdvance {Frans Doorschuif}
translate N FrenchTarrasch {Frans Tarrasch}
translate N FrenchWinawer {Frans Winawer}
translate N FrenchExchange {Frans Ruil}
translate N QueensPawn {Damepion}
translate N Slav {Slavisch}
translate N QGA {Aangenomen Damegambiet}
translate N QGD {Damegambiet}
translate N QGDExchange {Damegambiet Ruil}
translate N SemiSlav {Half-Slavisch}
translate N QGDwithBg5 {Damegambiet met Lg5}
translate N QGDOrthodox {Damegambiet Orthodox}
translate N Grunfeld {Grünfeld}
translate N GrunfeldExchange {Grünfeld Ruil}
translate N GrunfeldRussian {Grünfeld Russisch}
translate N Catalan {Catalaans}
translate N CatalanOpen {Catalaans Open}
translate N CatalanClosed {Catalaans Gesloten}
translate N QueensIndian {Dameindisch}
translate N NimzoIndian {Nimzo-Indisch}
translate N NimzoIndianClassical {Nimzo-Indisch Klassiek Dc2}
translate N NimzoIndianRubinstein {Nimzo-Indisch Rubinstein}
translate N KingsIndian {Koningsindisch}
translate N KingsIndianSamisch {Koningsindisch Sämisch}
translate N KingsIndianMainLine {Koningsindisch Hoofdvariant}

# FICS
translate N ConfigureFics {Configureer FICS}
translate N FICSGuest {Login als Gast}
translate N FICSServerPort {Server poort}
translate N FICSServerAddress {IP Addres}
translate N FICSRefresh {Ververs}
translate N FICSTimesealPort {Tijdsoverschrijdingspoort}
translate N FICSSilence {Stilte}
translate N FICSOffers {Biedt aan}
translate N FICSConsole {Console}
translate N FICSGames {Partiejen}
translate N FICSUnobserve {Stop gadeslaan partij}
translate N FICSProfile {Toon jouw geschiedenis en profiel}
translate N FICSRelayedGames {Doorgezonden partijen}
translate N FICSFindOpponent {Zoek opponent}
translate N FICSTakeback {Terugnemen}
translate N FICSTakeback2 {Terugnemen 2}
translate N FICSInitTime {Initiële tijd (min)}
translate N FICSIncrement {Toename (sec)}
translate N FICSRatedGame {De Betreffende Partij}
translate N FICSAutoColour {Automatisch}
translate N FICSManualConfirm {Bevestig manueel}
translate N FICSFilterFormula {Filter met fromule}
translate N FICSIssueSeek {Zoek uitdager}
translate N FICSChallenge {Uitdagen}
translate N FICSAccept {Aanvaard}
translate N FICSDecline {weiger}
translate N FICSColour {Kleur}
translate N FICSSend {Zend}
translate N FICSConnect {Verbind}
translate N FICSdefaultuservars {Gebruik standaard waarden}
translate N FICSObserveconfirm {Wil je de partij gadeslaan}
translate N FICSpremove {Schakel premove in}
translate N FICSObserve {Observeer}
translate N FICSRatedGames {Beoordeelde spellen}
translate N FICSUnratedGames {Niet-geclassificeerde spellen}
translate N FICSRated {Beoordeeld}
translate N FICSUnrated {Niet beoordeeld}
translate N FICSRegisteredPlayer {Alleen geregistreerde spelers}
translate N FICSFreePlayer {Alleen gratis speler}
translate N FICSNetError {Netwerkfout\Kan geen verbinding maken met}
translate N OptionsFICS {FICS}
translate N FICSTerminalColor {Eindkleur}
translate N FICSTextColor {Tekstkleur}

# Game review

# Correspondence Chess Dialogs:
translate N CCDlgCGeneraloptions {Algemene Opties}
translate N CCDlgLoginName  {Login Naam:}
translate N CCDlgPassword   {Paswoord:}
translate N CCDlgShowPassword {Wachtwoord tonen}

# Rotate the board (board context menu)
translate N IERotate  {Roteer}

translate N Board {Bord}
translate N showGameInfo {Toon de partij informatie}
translate N autoResizeBoard {Verander bord automatisch van grootte}
translate N DockTop {Zend naar eeste plaats}
translate N DockBottom {Zend naar laatste plaats}
translate N DockLeft {Zend naar links}
translate N DockRight {Zend naar rechts}
translate N Undock {Undock}
translate N Dock {Dok}

# Switcher window
translate N AboutDatabase {Over deze databank}
translate N ChangeIcon {Verander ikoon...}
translate N NewGameListWindow {Nieuw spellijstvenster}
translate N LoadatStartup {Laden bij opstarten}

# Gamelist window
translate N ShowHideDB {Databases tonen/verbergen}
translate N ChangeFilter {Filter wijzigen}
translate N ChangeLayout {Sorteercriteria en kolomindeling laden/opslaan/wijzigen}
translate N ShowHideStatistic {Statistieken tonen/verbergen}
translate N BoardFilter {Toon alleen partijen die overeenkomen met de huidige bordpositie}
translate N CopyGameTo {Kopieer het spel naar}
translate N FindBar {Zoek Bar}
translate N FindCurrentGame {Zoek het huidige spel}
translate N DeleteGame {Spel verwijderen}
translate N UndeleteGame {Spel ongedaan maken}
translate N ResetSort {Sortering opnieuw instellen}
translate N LayoutExists {Lay-out '%s' bestaat al.}
translate N ConfirmDeleteLayout {Weet u zeker dat u de lay-out '%s' wilt verwijderen?}
translate N NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate N ConfirmStripGames {Annotaties van %d geselecteerde games verwijderen?}

translate N ConvertNullMove {Converteer nulbewegingen naar opmerkingen}
translate N ExportNagComments {Schrijf symbolen die Lichess negeert (betere zet, slechtere zet...) als commentaar}
translate N SetupBoard {Opstellingsbord}
translate N Rotate {Draaien}
translate N SwitchColors {Wissel van kleur}
translate N FlipBoard {Flipbord}
translate N Board3D {3D-bord}
translate N Board3DReset {Opnieuw instellen}
translate N Board3DResetTip {Reset de camera naar de standaardweergave}
translate N Board3DZoomIn {Inzoomen}
translate N Board3DZoomOut {Uitzoomen}
translate N Board3DDragToRotate {Sleep om te roteren}
translate N Board3DScrollToZoom {Scroll om te zoomen}
translate N ImportPGN {PGN-spel importeren}
translate N ImportingFiles {PGN-bestanden importeren in}
translate N ImportingFrom {Importeren van}
translate N ImportingIn {Games importeren}
translate N ChessBaseDatabases {ChessBase-databases}
translate N ExportToChessBase {Exporteren naar ChessBase}
translate N ChessBaseExportNote {Creëert een ChessBase-database in het 2CBH-formaat, die wordt geopend in ChessBase 17 (2022) en later.}
translate N ExportingTo {Exporteren naar}
translate N Exported {Geëxporteerd}
translate N ExportLeftOut {Als we dit buiten beschouwing laten, kan ChessBase ze niet opslaan: %d tags, %d extra NAGs, %d vierkanten of pijlen die niet groen, geel of rood zijn.}
translate N ImportExportFolderTitle {Databases importeren of exporteren}
translate N SourceFolder {Bronmap:}
translate N DestinationFolder {Bestemmingsmap:}
translate N KeepFolderStructure {Behoud de mappenstructuur}
translate N KeepFolderStructureHelp {Elke submap van de bron krijgt dezelfde submap in de bestemming.}
translate N AllInOneFolder {Alles in één map}
translate N AllInOneFolderHelp {Elke database gaat rechtstreeks naar de doelmap; herhaalde namen krijgen _2, _3...}
translate N ConvertFolderNote {Elk .pgn-, .2cbh- en .cbh-bestand, inclusief submappen, wordt een nieuwe Scid-database (.si5). Databases die zich al op de bestemming bevinden, blijven onaangeroerd.}
translate N FolderImport {Importeren: PGN- en ChessBase-bestanden worden Scid-databases}
translate N FolderExport {Exporteren: Scid-databases worden ChessBase-databases (2CBH)}
translate N ExportFolderNote {Elke Scid-database (.si5), inclusief submappen, wordt een nieuwe ChessBase-database (.2cbh). Databases die zich al op de bestemming bevinden, blijven onaangeroerd.}
translate N Convert {Overzetten}
translate N ChooseBothFolders {Kies een bestaande bronmap en een bestaande doelmap.}
translate N AlreadyExistsSkipped {overgeslagen, bestaat al}
translate N CannotRemoveFile {Kan een gedeeltelijk databasebestand niet verwijderen:}
translate N ConvertFolderDone {Databases gemaakt: %d, overgeslagen: %d, mislukt: %d.}
translate N PgnAndChessBase {PGN- en ChessBase-bestanden}
translate N ImportErrorsWarnings {Fouten/waarschuwingen:}
translate N NoImportErrorsWarnings {zonder fouten of waarschuwingen.}
translate N UseLastTag {Gebruik de tags van de laatste\ngame}
translate N Random {Willekeurig}
translate N BackToMainline {Ga terug naar de hoofdlijn}
translate N LeaveVariant {Variant verlaten}
translate N Autoplay {Automatisch afspelen}
translate N ShowHideCoords {Coördinatie tonen/verbergen.}
translate N ShowHideEvalBar {Evaluatiebalk tonen/verbergen}
translate N ShowHideMaterial {Materiaal tonen/verbergen}
translate N SelectMarker {Selecteer Markering}
translate N FullScreen {Volledig scherm}
translate N FilterStatistic {Statistieken filteren}
translate N MakeCorrections {Correcties aanbrengen}
translate N Surnames {Achternamen}
translate N Ambiguous {Ambigu}

#Preferences Dialog
translate N OptionsToolbar "Gereedschappenbalk"
translate N OptionsBoard "Bord"
translate N OptionsAnalysis {Analyse}
translate N OptionsSearch {Zoekopdracht}
translate N OptionsSearchKeepAbove {Houd zoekvensters boven het hoofdvenster}
translate N OptionsSearchCloseAfter {Sluit een zoekvenster na een zoekopdracht}
translate N OptionsMisc {Diversen}
translate N OptionsQuickFindOwnRow {Plaats de snelzoekbalk op zijn eigen rij}
translate N OptionsQuickFindOwnRowDesc {Toon de zoekbalk Snel zoeken op een aparte rij onder de menubalk in plaats van naast Help in de bovenste balk.}
translate N OptionsEvalBarRange {Evaluatiebalkbereik}
translate N OptionsBoardSize "Grootte van bord"
translate N OptionsBoardPieces "Bord Stukken Stijl"
translate N OptionsInternationalization "Internationalisering"
translate N OptionsTablebaseDir "Selecteer tot 4 tabelbasiskaarten:"

# Evaluation bar
translate N BestMoveArrow "Beste zetpijl"
translate N NewLocalEngine "+ Nieuwe motor ..."

# Batch Annotate
translate N BatchAnnotate {Batch-aantekeningen}
translate N BatchEngineSelection {Motorselectie}
translate N BatchChessEngine {Schaakengine:}
translate N BatchNumberOfInstances {Aantal exemplaren:}
translate N BatchTimePerMove {Tijd per zet (sec):}
translate N BatchAnnotateBlunders {Annoteer alleen blunders}
translate N BatchBlunderThreshold {Blunderdrempel:}
translate N BatchVariationLength {Variatielengte (zetten):}
translate N BatchOpeningBook {Openingsboek}
translate N BatchUseBook {Gebruik Boek}
translate N BatchAnnotateVariations {Annoteer variaties}
translate N BatchShortAnnotations {Korte annotaties}
translate N BatchAddScoreToShort {Voeg score toe aan korte annotaties}
translate N BatchClearOld {Wis oude opmerkingen en variaties}
translate N BatchInitializingEngines {Motoren initialiseren...}
translate N BatchAnalyzingGames {Spelletjes analyseren...}
translate N BatchProgress {Batch annoteer de voortgang}
translate N BatchComplete {Batchannotatie voltooid!}
translate N BatchCancelled {Batchannotatie geannuleerd}
translate N BatchStart {Begin}
translate N BatchCancel {Annuleren}
translate N BatchCompleted {voltooid}
translate N BatchGames {spellen}
translate N BatchProcessed {verwerkt}
translate N BatchUnscoredPlies {halfzetten zonder oordeel: %s}
translate N TablebaseWindow {Tablebase-venster}
translate N TBWinMoves {--- Winnende zetten ---}
translate N TBDrawMoves {--- Tekenbewegingen ---}
translate N TBLossMoves {--- Verliezende zetten ---}
translate N TBUnknownMoves {--- Onbekende zetten ---}
translate N TBNoMoves {Geen legale zetten gevonden.}
translate N TBTooMany {Te veel stukken. Lichess tafelonderstel ondersteunt maximaal 7 stuks.}
translate N TBQuerying {Lichess-API opvragen...}
translate N TBError {Fout bij het starten van curl om Lichess te ondervragen.}
translate N TBQueryError {Ongeldig antwoord van tablebase API.}
translate N TBNotFound {Positie niet gevonden in tablebase of API-fout.}
translate N TBCategory {Functiecategorie:}
translate N TBTrainingHidden {(Trainingsmodus; resultaten zijn verborgen)}
translate N TBRefresh {Vernieuwen}
translate N TBLookupTitle {Tablebase opzoeken}
translate N TBResultTitle {Lichess Eindspel Tablebase-resultaat}
translate N TBPosition {Positie:}
translate N TBBestMove {Beste zet: %s}
translate N TBLookupFailed {Kan tablebase niet opvragen: %s}
translate N TBEmptyResponse {De tablebase heeft een leeg antwoord geretourneerd.\n\nDit betekent meestal dat het verzoek is geblokkeerd (proxy, firewall of antivirus) of dat de netwerkverbinding is mislukt. Probeer het opnieuw.}
translate N TBUnexpectedResponse {Onverwachte reactie van de tablebase:}
translate N TBNoCategory {Kon het tablebase-antwoord niet lezen (geen categorieveld):}
translate N TBWin {Deze positie is **winnend** voor %s.}
translate N TBWinDTZ {De stelling kan worden gewonnen in %s halve zetten tot aan de volgende slag- of pionzet.}
translate N TBWinMate {Gedwongen mat in %s halve zetten.}
translate N TBLoss {Deze positie is **verliezend** voor %s (winnend voor %s).}
translate N TBLossDTZ {%s kan winnen in %s halve zetten tot de volgende slag of pionzet.}
translate N TBLossMate {%s heeft een gedwongen mat in %s halve zetten.}
translate N TBDraw {Deze positie is een **gelijkspel** met perfect spel.}
translate N TBCursedWin {Deze positie is een **vervloekte overwinning** voor %s.}
translate N TBCursedWinWhy {Hoewel technisch gesproken winnend is, wordt de 50-zettenregel vóór de conversie bereikt, tenzij de tegenstander een fout maakt.}
translate N TBBlessedLoss {Deze positie is een **gezegend verlies** voor %s.}
translate N TBBlessedLossWhy {Hoewel hij technisch gesproken verliest, kan %s remise afdwingen via de 50-zettenregel met perfecte verdediging.}
translate N TBMaybeWin {Deze positie is een **waarschijnlijke overwinning** voor %s (gedeeltelijke 8-mananalyse).}
translate N TBMaybeWinWhy {De tablebase-analyse is onvolledig voor deze 8-manspositie, maar de beschikbare gegevens duiden op een winnende positie.}
translate N TBMaybeLoss {Deze positie is een **waarschijnlijk verlies** voor %s (gedeeltelijke 8-mananalyse).}
translate N TBMaybeLossWhy {De tablebase-analyse is onvolledig voor deze 8-manspositie, maar de beschikbare gegevens duiden op een verliezende positie.}
translate N TBDistanceToConversion {Afstand tot conversie: %s halve zetten.}
translate N TBOutsideCoverage {Deze positie valt buiten de tablebase-dekking.}
translate N TBSyzygyWin {Deze stelling is **winnend** voor %s, maar de 50-zettenregel kan remise toestaan.}
translate N TBSyzygyWinWhy {De afstand van de tafelbasis tot de volgende slag- of pionnenzet is afgerond, zodat niet kan worden bepaald of de overwinning op tijd arriveert.}
translate N TBSyzygyLoss {Deze stelling is **verliezend** voor %s, maar de 50-zettenregel kan remise toestaan.}
translate N TBSyzygyLossWhy {De afstand van de tafelbasis tot de volgende slag- of pionzet wordt afgerond, zodat niet kan worden bepaald of %s op tijd wint.}

# ICCF (International Correspondence Chess Federation)
menuText N ToolsTrainICCF "Speel op ICCF" 0 {Speel op ICCF}
translate N ICCFTitle {Speel op ICCF}
translate N ICCFLogin {Gebruikersnaam}
translate N ICCFPassword {Wachtwoord}
translate N ICCFConnect {Verbinden}
translate N ICCFClose {Dichtbij}
translate N ICCFUpdateGames {Spelletjes bijwerken}
translate N ICCFSendMoves {Verzend bewegingen}
translate N ICCFEvaluate {Evalueer}
translate N ICCFEvaluating {Evalueer spel %s van %s...}
translate N ICCFEvaluated {Geëvalueerd: %s zetten toegevoegd, %s overgeslagen, %s mislukt}
translate N ICCFEvaluateNoEngine {Er is geen motor beschikbaar. Wijs eerst een engine toe aan de F2-snelkoppeling in Engines configureren.}
translate N ICCFYourMessage {Jouw bericht}
translate N ICCFGameID {Spel}
translate N ICCFOpponent {Tegenstander}
translate N ICCFEvent {Evenement}
translate N ICCFLastMove {Laatste zet}
translate N ICCFSent {Verstuurd}
translate N ICCFYourMove {Jouw zet}
translate N ICCFOfferDraw {Aanbieding gelijkspel}
translate N ICCFResign {Ontslag nemen}
translate N ICCFWaiting {Wachten}
translate N ICCFYourTurn {Jouw beurt}
translate N ICCFCredentialsNeeded {Voer uw ICCF-gebruikersnaam en wachtwoord in.}
translate N ICCFUpdating {Games ophalen van de ICCF-server...}
translate N ICCFGamesUpdated {Spellen: %s toegevoegd, %s zetten bijgewerkt, %s up-to-date}
translate N ICCFSendingMoves {Bewegingen naar de ICCF-server verzenden...}
translate N ICCFMovesSent {Verzonden bewegingen: %s succesvol, %s mislukt}
translate N ICCFNoGamesFound {Geen spellen gevonden.}
translate N ICCFFilterError {Filterfout.}
translate N ICCFConnectionFailed {Kan geen verbinding maken met de ICCF-server. Controleer uw netwerk.}
translate N ICCFAuthFailed {Authenticatie mislukt. Controleer uw gebruikersnaam en wachtwoord.}
translate N ICCFNeedUpdate {Druk eerst op "Games bijwerken" om de huidige spelgegevens van de server op te halen.}
translate N ICCFNoDatabase {Er is momenteel geen database geopend. Open eerst een database.}
translate N ICCFMyTime {Mijn klok}
translate N ICCFOppTime {Op klok}
translate N ICCFDrawOffered {Gelijkspel aangeboden}
# LSS (Lechenicher SchachServer)
menuText N ToolsTrainLSS "Speel op LSS" 0 {Speel op Lechenicher SchachServer}
translate N LSSTitle {Speel op LSS - Lechenicher SchachServer}
translate N LSSConfigure {LSS configureren}
translate N LSSServer {LSS-server}
translate N LSSLogin {Gebruikersnaam}
translate N LSSPassword {Wachtwoord}
translate N LSSConnect {Verbinden}
translate N LSSClose {Dichtbij}
translate N LSSUpdateGames {Spelletjes bijwerken}
translate N LSSSendMoves {Verzend bewegingen}
translate N LSSEvaluate {Evalueer}
translate N LSSEvaluating {Evalueer spel %s van %s...}
translate N LSSEvaluated {Geëvalueerd: %s zetten toegevoegd, %s overgeslagen, %s mislukt}
translate N LSSEvaluateNoEngine {Er is geen motor beschikbaar. Wijs eerst een engine toe aan de F2-snelkoppeling in Engines configureren.}
translate N LSSGamesList {Lijst met spellen}
translate N LSSOpponentMessage {Bericht van de tegenstander}
translate N LSSYourMessage {Jouw bericht}
translate N LSSGameID {Spel}
translate N LSSOpponent {Tegenstander}
translate N LSSTime {Tijd}
translate N LSSWhiteElo {WElo}
translate N LSSBlackElo {BElo}
translate N LSSEvent {Evenement}
translate N LSSLastMove {Laatste zet}
translate N LSSSent {Verstuurd}
translate N LSSYourMove {Jouw zet}
translate N LSSOfferDraw {Aanbieding gelijkspel}
translate N LSSResign {Ontslag nemen}
translate N LSSWaiting {Wachten}
translate N LSSYourTurn {Jouw beurt}
translate N LSSCredentialsNeeded {Voer uw LSS-gebruikersnaam en wachtwoord in.}
translate N LSSUpdating {Games ophalen van de LSS-server...}
translate N LSSGamesUpdated {Spellen: %s toegevoegd, %s zetten bijgewerkt, %s up-to-date}
translate N LSSSendingMoves {Verplaatsen naar de LSS-server verzenden...}
translate N LSSMovesSent {Verzonden bewegingen: %s succesvol, %s mislukt}
translate N LSSNoGamesFound {Geen spellen gevonden.}
translate N LSSFilterError {Filterfout.}
translate N LSSConnectionFailed {Kan geen verbinding maken met de LSS-server. Controleer uw netwerk.}
translate N LSSAuthFailed {Authenticatie mislukt. Controleer uw gebruikersnaam en wachtwoord.}
translate N LSSNeedUpdate {Druk eerst op "Games bijwerken" om de huidige spelgegevens van de server op te halen.}
translate N LSSNoDatabase {Er is momenteel geen database geopend. Open eerst een database.}
translate N LSSGameNumber {LSS}
translate N LSSMyTime {Mijn tijd}
translate N LSSOppTime {Op tijd}
translate N LSSDrawOffered {Gelijkspel aangeboden}

# RTF Export and Import
translate N RtfExportTitle {Exporteren naar RTF-bestand}
translate N RtfExportError {Fout bij exporteren naar RTF}
translate N RtfImportTitle {RTF-bestand importeren}
translate N RtfImportError {Fout bij het importeren van RTF-bestand}
translate N RtfNotScidFile {Dit bestand is niet door scidCommunity geëxporteerd met commentaaropmaak, of is beschadigd.}
translate N RtfImportSuccess {Spel is succesvol geïmporteerd in de klemborddatabase.}
translate N RtfImportSuccessMulti {%d games zijn succesvol geïmporteerd in de klemborddatabase.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate N ReviewProgressTitle {Beoordeel de voortgang}
translate N ReviewProgressIdle {Er is geen beoordeling actief}
translate N ReviewProgressGameOf {spel %s van %s}
translate N ReviewProgressEngineWindow {Motorruiten %s}
translate N ReviewProgressRapid {Snel annoteren}
translate N FinishGameGameChanged {het spel veranderde terwijl Finish Game actief was; er werd niets geschreven}
translate N FinishGameAtEnd {Finish Game begint vanaf het einde van de hoofdlijn; ga eerst naar het einde van het spel}
# CQL search:
translate N CQLQuery {CQL-query}
translate N CQLQueryHint {CQL-query, bijv. cql() mate of cql(:gamenumber 1 10) K. Ctrl+Enter zoekt.}
translate N CQLQueryEmpty {Voer een CQL-query in voordat u gaat zoeken.}
translate N CQLSearchFailed {De CQL-zoekopdracht is mislukt:}
translate N CQLUnreadableGames {%d partij(en) konden niet worden gelezen}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate N NagLimitReached {This move already carries the maximum number of annotation symbols}

translate N StackTitle {Stapel bewerken}
translate N StackEdit {Stapel bewerken}
translate N StackChain {Ketting}
translate N StackWholeChain {Toegepast op de hele keten}
translate N StackEvaluates {Evalueert als}
translate N StackStep {Stap}
translate N StackOperator {Exploitant}
translate N StackGroup {Groep}
translate N StackUngroup {Degroeperen}
translate N StackGroupNeeds {Groep wraps stappen die in dezelfde lijst staan; deze staan ​​tussen verschillende haakjes. Degroepeer ze eerst.}
translate N StackMatchInverted {Wedstrijd omgekeerd}
translate N StackNegate {Negeer stapel}
translate N StackApply {Toepassen en opnieuw uitvoeren}
translate N StackInvert {Omkeren}
translate N StackInvertHint {aanvulling op het bovenstaande resultaat}
translate N StackRemoved {%s spellen verwijderd}
translate N StackRemovedOne {1 spel}
translate N StackRemove {Verwijderen}
translate N StackNone {Op de hele keten wordt niets toegepast.}
translate N StackNothing {Niets om opnieuw uit te voeren.}
translate N StackFreeTip {Niets om opnieuw uit te voeren: de stappen vóór de tip zijn al aanwezig in %s-databases.}
translate N StackRerun {Voert %s van %s stappen opnieuw uit in %s databases.}
translate N StackReplaying {De stapel opnieuw aanbrengen}
translate N StackReplayingBase {De stapel opnieuw toepassen op %s}
translate N StackReapplying {Stap %s van %s opnieuw toepassen: %s}
translate N StackEarlier {… %s eerder}
translate N StackInvertLine {keer dat hele resultaat om}
translate N StackRemoveLine {verwijder vervolgens %s-spellen}
translate N StackRemoveLineOne {verwijder dan 1 spel}
translate N StackHeader {Koptekst zoeken}
translate N StackPosition {Positie}
translate N StackCQL {CQL}
translate N StackTags {Labels}
translate N MergedRemoveFromFilter {Verwijder uit het filter}

# Download Manager
translate N DmTabEngines {Motoren}
translate N DmTabDatabases {Databases}
translate N DmTabStudies {Studies}
translate N DmTabLocal {Lokaal}
translate N DmTabCloud {Wolk}
translate N DmTabOtherLucas {Anders (Lucas Schaken)}
translate N DmTabEndgames {Eindspelen}
translate N DmTabOpenings {Openingen}
translate N DmTabMiddlegames {Middenspelen}
translate N DmTabGameCollections {Spelcollecties}
translate N DmTabTournaments {Toernooi spellen}
translate N DmDetails {Details}
translate N DmOpenWebsite {Website openen}
translate N DmFilter {Filter}
translate N DmShowAvailOnly {Toon alleen beschikbaar}
translate N DmLoadLocalEngine {Lokale engine laden...}
translate N DmOpenLocalDb {Lokaal bestand openen...}
translate N DmOpenLocalPgn {Lokale PGN openen...}
translate N DmCloudHint {Voeg een cloudevaluatieservice toe aan uw Enginelijst om posities rechtstreeks in het Enginevenster (F2 / F3) te analyseren.}
translate N DmCloudEngine {Cloud-engine}
translate N DmColName {Naam}
translate N DmColVersion {Versie}
translate N DmColReleaseDate {Releasedatum}
translate N DmColOwner {Eigenaar}
translate N DmColSize {Maat}
translate N DmColSource {Bron}
translate N DmColStatus {Status}
translate N DmColLucasElo {Lucas ELO-instellingen}
translate N DmColProvider {Provider-URL}
translate N DmColType {Type}
translate N DmColGames {Spellen}
translate N DmColPlayers {Spelers}
translate N DmColMethod {Methode}
translate N DmColTitle {Titel}
translate N DmColAuthor {Auteur}
translate N DmStatusInstalled {Geïnstalleerd}
translate N DmStatusAdded {Toegevoegd}
translate N DmStatusAvailable {Beschikbaar}
translate N DmStatusUnavailable {Niet beschikbaar}
translate N DmInstall {Installeren}
translate N DmReinstall {Opnieuw installeren}
translate N DmRemove {Verwijderen}
translate N DmAdd {Toevoegen}
translate N DmReady {Klaar.}
translate N DmCancelling {Stoppen...}
translate N DmSelectItemHint {Selecteer hierboven een item om details te bekijken en te installeren.}
translate N DmBrowseLichess {Blader door Lichess...}
translate N DmBrowseListudy {Blader door lijststudie...}
translate N DmDirectImport {Importeer via URL / ID of Lichess Gebruikersnaam}
translate N DmStudyUrlLabel {Studie-URL / ID:}
translate N DmImportUrl {Importeren}
translate N DmLichessUserLabel {Lichess Gebruiker:}
translate N DmFetchUser {Ophalen}
translate N DmCloudAdded {Cloud-engine "%s" toegevoegd.}
translate N DmCloudAddedMsg {Cloudengine "%s" is toegevoegd aan uw enginelijst.

Je kunt het openen via Extra > Engines configureren of rechtstreeks via de knop "Engine-venster openen".}
translate N DmEngineInstalledMsg {Engine "%s" is geïnstalleerd en toegevoegd aan uw enginelijst.

Locatie: %s}
translate N DmLocalEngineLoadedMsg {Lokale UCI-engine "%s" geladen en toegevoegd aan uw enginelijst.

Locatie: %s}
translate N DmRemoveConfirm {"%s" verwijderen uit uw enginelijst?}
translate N DmRemoveConfirmFiles {"%s" verwijderen uit uw enginelijst?

Klik op Ja om ook de gedownloade enginemap op schijf te verwijderen:
%s

Klik op Nee om alleen de voorinstelling voor de Enginelijst te verwijderen, of op Annuleren om deze te behouden.}
translate N DmRemoved {"%s" verwijderd.}
translate N DmRemovedFolderLeft {"%s" is verwijderd uit uw enginelijst, maar de map ervan kon niet worden verwijderd (draait de engine nog?). Je kunt het zelf verwijderen:
%s}
translate N DmInstallFailed {Kan "%s" niet installeren:

%s}
translate N DmStudyUrlEmpty {Voer een Lichess-onderzoeks-URL/ID in (bijvoorbeeld https://lichess.org/study/ZkCxh0nB) of een Listudy-onderzoeks-URL.}
translate N DmStudyUrlInvalid {Onbekende studielink of ID. Plak een Lichess-onderzoeks-URL/ID of een Listudy-onderzoeks-URL (https://listudy.org/en/studies/...).}
translate N DmLichessUserEmpty {Voer een Lichess-gebruikersnaam in om hun openbare onderzoeken weer te geven.}
translate N DmLichessUserNone {Er zijn geen openbare onderzoeken gevonden voor Lichess-gebruiker "%s".}
translate N DmLichessUserFound {%d openbare onderzoeken geladen door %s.}
translate N DmCancelCloseConfirm {Er wordt momenteel een download uitgevoerd. Stoppen en de Download Manager sluiten?}
}
# end of english.tcl


############################################################
#
# Dutch tip of the day
# Machine-translated scaffold - please review and correct.

set tips(N) {
  {
    scidCommunity heeft meer dan 40 <a Index>helppagina's </a>, en in de meeste scidCommunity-vensters zal het indrukken van de toets <b>F1</b> de helppagina over dat venster openen.
  }
  {
    Sommige scidCommunity-vensters (bijvoorbeeld het spelinformatiegebied, de database <a Switcher>switcher </a>) hebben een rechtermuisknopmenu. Probeer in elk venster op de rechtermuisknop te drukken om te zien of er een is en welke functies beschikbaar zijn.
  }
  {
    scidCommunity biedt u meer dan één manier om schaakzetten in te voeren, zodat u kunt kiezen welke het beste bij u past. U kunt de muis (met of zonder zetsuggestie) of het toetsenbord (met of zonder zetvoltooiing) gebruiken. Lees de helppagina <a Moves>invoeren van schaakzetten </a> voor details.
  }
  {
    Als u een paar databases heeft die u vaak opent, voeg dan voor elke database een <a Bookmarks>bladwijzer</a> toe, zodat u ze sneller kunt openen via het bladwijzermenu.
  }
  {
    Je kunt grote schaaktoernooien in realtime volgen met de functie <b>Open Lichess Tournament</b> in het menu <b>Bestand</b>. scidCommunity zal de live games automatisch voor u controleren en bijwerken.
  }
  {
    U kunt alle zetten van het huidige spel (met eventuele variaties en commentaar) bekijken in het <a PGN>PGN-venster </a>. In het PGN-venster kunt u naar elke zet gaan door er met de linkermuisknop op te klikken, of u kunt de middelste of rechtermuisknop gebruiken om een ​​voorbeeld van die positie te zien.
  }
  {
    U kunt partijen van de ene database naar de andere kopiëren door middel van slepen en neerzetten met de linkermuisknop in het venster <a Switcher>databaseswitcher</a>.
  }
  {
    scidCommunity kan PGN-bestanden openen, zelfs als ze zijn gecomprimeerd met Gzip (met het achtervoegsel .gz-bestandsnaam). PGN-bestanden worden alleen-lezen geopend, dus als u een PGN-bestand in scidCommunity wilt bewerken, maakt u een nieuwe scidCommunity-database en kopieert u de PGN-bestandspellen ernaartoe met behulp van de <a Switcher>databaseswitcher </a>.
  }
  {
    Als u een grote database heeft die u vaak gebruikt met het venster <a Tree>boom</a>, is het de moeite waard om <b>Cachebestand vullen</b> te selecteren in het menu Bestand van het boomvenster. Dit onthoudt stamboomstatistieken voor veel voorkomende openingsposities, waardoor de toegang tot de stamboom sneller wordt voor de database.
  }
  {
    In het <a Tree>boomvenster </a> kunt u alle zetten zien die vanaf de huidige positie zijn gespeeld, maar als u ook alle zetorders wilt zien die deze positie hebben bereikt, kunt u deze vinden door een <a OpReport> openingsrapport </a> te genereren.
  }
  {
    Om snel uw eigen partijen van online sites te importeren, gebruikt u <b> Mijn Lichess importeren </b> of <b> Mijn chess.com importeren </b> vanuit het menu <b> Bestand </b>. Voer eenvoudig uw gebruikersnaam en een startdatum in om uw games met volledige metadata te downloaden.
  }
  {
    In het venster <a GameList>spellenlijst</a> drukt u met de linker- of rechtermuisknop op de kop van elke kolom om de breedte ervan aan te passen.
  }
  {
    Met het venster <a PInfo>spelerinformatie</a> (klik gewoon op een van de spelersnamen in het spelinfogebied onder het hoofdvensterschaakbord om het te openen), kunt u eenvoudig het <a Searches Filter>filter</a> instellen om alle partijen van een bepaalde speler met een bepaald resultaat te bevatten door op een waarde te klikken die wordt weergegeven <red> in rode tekst </red>.
  }
  {
    Bij het bestuderen van een opening kan het erg handig zijn om een ​​<a Searches Board>bordzoekopdracht</a> uit te voeren met de optie <b>Pionnen</b> of <b>Bestanden</b> op een belangrijke openingspositie, omdat dit andere openingen kan onthullen die dezelfde pionnenstructuur bereiken.
  }
  {
    In het spelinformatiegebied (onder het schaakbord) kunt u op de rechtermuisknop drukken om een ​​menu te openen waarmee u het schaakbord kunt aanpassen. U kunt scidCommunity bijvoorbeeld de volgende zet laten verbergen, wat handig is voor training door een spel te spelen waarbij u de zetten raadt.
  }
  {
    Als u vaak veel database-<a Maintenance>onderhoud</a> uitvoert op een grote database, kunt u met de <a Maintenance Cleaner>cleaner</a> meerdere onderhoudswerkzaamheden tegelijk uitvoeren.
  }
  {
    Het <a PGN>PGN-venster </a> bevat sneltoetsen waarmee u uw huidige partij kunt uploaden naar <b>Lichess.org</b> of <b>Chess.com</b>. Hierdoor kunt u direct gebruik maken van hun krachtige cloudgebaseerde engine-analyse- en deelfuncties.
  }
  {
    Als je een grote database hebt waarin de meeste games een EventDate hebben en je wilt de games in datumvolgorde, overweeg dan om <a Sorting> te sorteren </a> op EventDate en vervolgens Event in plaats van Date en Event, omdat dit helpt om games in hetzelfde toernooi met verschillende data bij elkaar te houden (ervan uitgaande dat ze allemaal dezelfde EventDate hebben natuurlijk).
  }
  {
    Voordat u <a Maintenance Twins> dubbele spellen verwijdert </a>, is het een goed idee om uw database <a Maintenance Spellcheck> op spelling te controleren </a>, omdat scidCommunity hierdoor meer tweelingen kan vinden en deze kan markeren voor verwijdering.
  }
  {
    <a Flags>Vlaggen</a> zijn handig voor het markeren van databasepartijen met kenmerken waarnaar u later misschien wilt zoeken, zoals pionnenstructuur, tactieken, enz. U kunt zoeken op vlaggen met een <a Searches Header>koptekstzoekopdracht</a>.
  }
  {
    Om de meest prominente spellen (met hoog gewaardeerde tegenstanders) te vinden die een bepaalde positie bereiken, opent u het <a Tree>boom</a>-venster en opent u van daaruit de lijst met beste spellen. Je kunt zelfs de lijst met beste games beperken, zodat alleen games met een bepaald resultaat worden weergegeven.
  }
  {
    Gebruik de <b>chessdb Engine Tree</b> knop in het <a PGN>PGN venster</a> om de <b>ChessDB.cn</b> cloud database te raadplegen. Het bevat miljarden vooraf geanalyseerde posities en computerevaluaties voor vrijwel elke opening.
  }
  {
    Een geweldige manier om een ​​opening te bestuderen met behulp van een grote database met partijen, is door de trainingsmodus in het <a Tree>boom</a>-venster in te schakelen en vervolgens tegen de database te spelen om te zien welke lijnen vaak voorkomen.
  }
  {
    Als u twee databases open heeft en u wilt de <a Tree>boom</a>-statistieken van de eerste database bekijken terwijl u een partij uit de tweede database onderzoekt, drukt u gewoon op de knop <b>Vergrendelen</b> in het boomvenster om deze te vergrendelen op de eerste database en vervolgens over te schakelen naar het tweede honk.
  }
  {
    De <a Tmt>toernooizoeker </a> is niet alleen handig om een ​​bepaald toernooi te vinden, maar kan ook worden gebruikt om te zien aan welke toernooien een bepaalde speler onlangs heeft deelgenomen of om door de toptoernooien te bladeren die in een bepaald land zijn gespeeld.
  }
  {
    Er zijn een aantal algemene patronen gedefinieerd in het zoekvenster <a Searches Material>Materiaal/Patroon</a> die u wellicht handig vindt voor het bestuderen van openingen of middenspel.
  }
  {
    Bij het zoeken naar een bepaalde materiële situatie in het zoekvenster <a Searches Material>Materiaal/Patroon</a>, is het vaak nuttig om de zoekopdracht te beperken tot partijen die minstens een paar halve zetten overeenkomen, om partijen te elimineren waarin de gezochte situatie slechts kortstondig voorkwam.
  }
  {
    Als u een eindspel met 7 of minder stukken bereikt, klikt u op de knop <b>Tafelbasis</b> in het <a PGN>PGN-venster</a> om een ​​perfecte analyse te krijgen van de Lichess-eindspeltabelbasissen.
  }
  {
    Als u een belangrijke database heeft die u niet per ongeluk wilt wijzigen, selecteert u <b>Alleen-lezen...</b> in het menu <b>Bestand</b> nadat u deze hebt geopend, of wijzigt u de bestandsrechten zodat deze alleen-lezen is.
  }
  {
    Als u XBoard of WinBoard gebruikt (of een ander schaakprogramma dat een schaakpositie in standaard FEN-notatie naar het klembord kan kopiëren) en de huidige schaakpositie naar scidCommunity wilt kopiëren, is de snelste en gemakkelijkste manier om <b> Positie kopiëren </b> te selecteren in het menu Bestand in XBoard/WinBoard, en vervolgens <b> Startbord plakken </b> in het menu Bewerken scidGemeenschap.
  }
  {
    Bij een <a Searches Header>koptekstzoekopdracht </a> zijn de namen van spelers/evenementen/sites/rondes hoofdlettergevoelig en komen ze overal in de naam overeen. U kunt ervoor kiezen om in plaats daarvan een hoofdlettergevoelige zoekopdracht met jokertekens uit te voeren (waarbij "?" = een enkel teken en "*" = nul of meer tekens) door de zoektekst "tussen aanhalingstekens" in te voeren. Typ bijvoorbeeld "*BEL" (met de aanhalingstekens) in het siteveld om alle games te vinden die in België worden gespeeld, maar niet in Belgrado.
  }
  {
    Als u een zet in een partij wilt corrigeren zonder alle zetten die erna zijn gespeeld te verliezen, opent u het venster <a Import>Importeren</a>, drukt u op de knop <b>Huidige partij plakken</b>, bewerkt u de onjuiste zet en drukt u vervolgens op <b>Importeren</b>.
  }
  {
    Als je een ECO-classificatiebestand hebt geladen, kun je naar de diepste geclassificeerde positie in het huidige spel gaan met <b>Identificeer opening</b> in het menu <b>Spel</b> (sneltoets: Ctrl+Shift+D).
  }
  {
    Blijf op de hoogte van de nieuwste games van over de hele wereld door <b>TWIC Games </b> te downloaden in het menu <b>Extra </b>. Het downloadt en opent automatisch de nieuwste wekelijkse PGN van <b> The Week In Chess </b>.
  }
  {
    Als u de grootte van een bestand of de datum van de laatste wijziging wilt controleren voordat u het opent, gebruikt u de <a Finder>bestandszoeker </a> om het te openen.
  }
  {
    Een <a OpReport> openingsrapport </a> is ideaal om meer over een bepaalde functie te weten te komen. U kunt zien hoe goed het scoort, of het leidt tot frequente korte trekkingen en gemeenschappelijke positionele thema's.
  }
  {
    U kunt de meest voorkomende annotatiesymbolen (!, !?, +=, enz.) aan de huidige zet of positie toevoegen met sneltoetsen zonder dat u de <a Comment>commentaareditor</a> hoeft te gebruiken - typ bijvoorbeeld "!" en vervolgens de Return-toets om een ​​"!" annotatie symbool. Zie de helppagina <a Moves>Schaakzetten invoeren </a> voor details.
  }
  {
    Als u door openingen in een database bladert met de <a Tree>boom</a>, kunt u een handig overzicht zien van hoe goed de huidige opening recentelijk scoort en tussen spelers met een hoge rating door het venster Statistieken te openen (sneltoets: Ctrl+I).
  }
  {
    Na een <a Searches>zoekopdracht</a> kunt u eenvoudig door alle overeenkomende spellen bladeren door <b>Ctrl</b> ingedrukt te houden en op de toets <b>Omhoog</b> of <b>Omlaag</b> te drukken om het vorige of volgende <a Searches Filter>filter</a> spel te laden.
  }
  {
    Windows kan worden gedockt door het relevante item in het optiemenu aan te vinken. Tabbladen kunnen van het ene notitieboekje naar het andere worden gesleept en neergezet en worden opgemaakt door met de rechtermuisknop op de tabbladwidget te klikken.
  }
}
