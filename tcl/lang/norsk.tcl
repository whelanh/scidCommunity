# norsk.tcl
# Text for menu names and status bar help messages in Norwegian.
# First created for Scid 3.2.beta2 by morten.skarstad@sapphire.no.
# Edited for Scid 3.2.beta4
# Thanks to Martin Skjöldebrand, swedish.tcl was of great help to me.

proc setLanguage_O {} {

# File menu:
menuText O File "Fil" 0
menuText O FileNew "Ny..." 0 {Lag en ny Scid-database}
menuText O FileOpen "Åpne..." 0 {Åpne en Scid-database}
menuText O FileClose "Lukk" 0 {Lukk aktiv Scid-database}
menuText O FileFinder "Søk" 0 {Åpne søkevinduet}
menuText O FileBookmarks "Bokmerker" 0 {Bokmerkemeny (snarvei: Ctrl+B)}
menuText O FileBookmarksAdd "Legg til bokmerke" 0 \
  {Sett bokmerke til nåværende database, parti og stilling}
menuText O FileBookmarksFile "Lagre bokmerke" 0 \
  {Lagre et bokmerke for nåværende database, parti og stilling}
menuText O FileBookmarksEdit "Ordne bokmerker" 0 \
  {Vedlikehold av bokmerkene}
menuText O FileBookmarksList "Vis kataloger som enkel liste" 24 \
  {Vis bokmerker som liste, ikke undermenyer}
menuText O FileBookmarksSub "Vis kataloger som undermenyer" 18 \
  {Vis bokmerke-katalogene som undermenyer, ikke liste}
menuText O FileMaint "Vedlikehold" 0 {Verktøy for å vedlikeholde Scid-databasen}
menuText O FileMaintWin "Vedlikeholdsvindu" 0 \
  {Åpne/lukk Scids vedlikeholdsvindu}
menuText O FileMaintCompact "Komprimer database..." 0 \
  {Sletter ubrukte partier og navn}
menuText O FileMaintClass "ECO-klassifiser partier..." 0 \
  {Regn om ECO-koden for alle partier}
menuText O FileMaintSort "Sorter database..." 0 \
  {Sorter alle partier i databasen}
menuText O FileMaintDelete "Slett duplikater..." 6 \
  {Finner like partier og merker en av dem for sletting}
menuText O FileMaintTwin "Duplikatsjekkvindu" 1 \
  {Åpne/oppdatere duplikatsjekkvinduet}
menuText O FileMaintName "Navnestaving" 0 {Redigering og stavekontroll av navn}
menuText O FileMaintNameEditor "Navneredigering" 5 \
  {Åpne/lukk vinduet for navneredigering}
menuText O FileMaintNamePlayer "Kontroller navn..." 0 \
  {Sammenlign navn med stavekontroll-filen}
menuText O FileMaintNameEvent "Kontroller anledninger..." 11 \
  {Sammenlign anledninger med stavekontroll-filen}
menuText O FileMaintNameSite "Kontroller stedsnavn..." 12 \
  {Sammenlign stedsnavn med stavekontroll-filen}
menuText O FileMaintNameRound "Kontroller runde-navn..." 11 \
  {Sammenlign rundenavn med stavekontroll-filen}
menuText O FileReadOnly "Skrivebeskytt..." 6 \
  {Hindrer endringer på databasen}
menuText O FileSwitch "Switch to database" 0 \
  {Switch to a different opened database} ;# ***
menuText O FileOpenLichessTournament "Åpen Lichess-turnering" 0 {Last ned og åpne live kringkastingsspill for Lichess-turneringer}
menuText O FileImportLichess "Importer min Lichess" 0 {Importer spill fra Lichess-kontoen din}
menuText O FileImportChessCom "Importer min chess.com" 0 {Importer spill fra chess.com-kontoen din}
menuText O FileExit "Avslutt" 0 {Avslutt Scid}
menuText O FileMaintFixBase "Reparer ødelagt base" 0 {Prøv å fikse en ødelagt base}

# Edit menu:
menuText O Edit "Rediger" 0
menuText O EditAdd "Legg til variasjon" 0 {Legg til en variasjon av dette trekket i partiet}
menuText O EditDelete "Slett variasjon" 0 {Slett en variasjon av dette trekket}
menuText O EditFirst "Flytt variasjon øverst" 0 \
  {Gjør variasjonen til den øverste på listen}
menuText O EditMain "Gjør variasjon til hovedlinje" 0 \
  {Gjør variasjon til hovedlinje}
menuText O EditStrip "Fjern" 0 {Fjern kommentarer eller variasjoner fra partiet}
menuText O EditUndo "Angre" 0 {Angre siste spillendring}
menuText O EditRedo "Gjenta" 0 {Gjenta siste spillendring}
menuText O EditStripComments "Kommentarer" 0 \
  {Fjern alle kommentarer og annotasjoner fra dette partiet}
menuText O EditStripCommentsNotAnnos "Kommentarer, ikke annotasjoner" 0 \
  {Fjern kommentarer, men behold annotasjoner (NAG-er) i dette partiet}
menuText O EditStripVars "Variasjoner" 0 {Fjern alle variasjoner fra dette partiet}
menuText O EditStripAll "Kommentarer og varianter" 0 \
  {Fjern alle kommentarer, merknader og varianter fra dette spillet}
menuText O EditStripBegin "Moves from the beginning" 1 \
  {Strip moves from the beginning of the game} ;# ***
menuText O EditStripEnd "Moves to the end" 0 \
  {Strip moves to the end of the game} ;# ***
menuText O EditReset "Rensk utklippsbase" 0 \
  {Tømmer utklippsbasen fullstendig}
menuText O EditCopy "Kopier partiet til utklippsbasen" 0 \
  {Kopier dette partiet til utklippsbasen}
menuText O EditPaste "Lim inn siste parti fra utklippsbasen" 0 \
  {Limer inn gjeldende parti fra utklippsbasen her}
menuText O EditPastePGN "Paste Clipboard text as PGN game..." 10 \
  {Interpret the clipboard text as a game in PGN notation and paste it here} ;# ***
menuText O EditNullMove "Null Move" 0 {Sett inn et nulltrekk (hopp over et trekk)}
menuText O EditSetup "Still opp stilling..." 0 \
  {Lag en startstilling for dette partiet}
menuText O EditCopyBoard "Copy position" 6 \
  {Copy the current board in FEN notation to the text selection (clipboard)} ;# ***
menuText O EditPasteBoard "Lim inn stilling" 0 \
  {Lag en startstilling fra gjeldende utvalg (utklippstavle)}
menuText O ConfigureScid "Innstillinger..." 0 {Konfigurer alle alternativer for SCID}

# Game menu:
menuText O Game "Parti" 0
menuText O GameNew "Nytt parti" 0 \
  {Sletter alle trekk og starter et nytt parti}
menuText O GameFirst "Hent første parti" 0 {Henter første parti fra filteret}
menuText O GamePrev "Hent forrige parti" 0 {Henter forrige parti fra filteret}
menuText O GameReload "Hent dette partiet" 0 \
  {Henter dette partiet på nytt og fjerner alle endringer}
menuText O GameNext "Hent neste parti" 0 {Henter neste parti fra filteret}
menuText O GameLast "Hent siste parti" 0 {Henter siste parti fra filteret}
menuText O GameRandom "Hent tilfeldig parti" 8 {Hent tilfeldig parti fra filteret}
menuText O GameNumber "Hent parti nummer..." 0 \
  {Finn et parti ved å angi nummeret}
menuText O GameReplace "Lagre: Erstatt parti..." 0 \
  {Lagre og overskriv dette partiet}
menuText O GameAdd "Lagre som nytt parti..." 0 \
  {Lagre dette partiet som et nytt parti}
menuText O GameDelete "Slett parti" 0 {Slå av og på slett flagg for gjeldende parti}
menuText O GameDeepest "Identifiser åpning" 0 \
  {Gå til dypeste posisjon i dette partiet listet i ECO-boken}
menuText O GameGotoMove "Gå til trekk..." 0 \
  {Gå til et angitt trekk i dette partiet}
menuText O GameNovelty "Finn avvik..." 0 \
  {Finn det første trekket i dette partiet som ikke har blitt spilt tidligere}
menuText O PlayTournament "Spill turnering..." 0 \
    {Spill en motorturnering}

# Search Menu:
menuText O Search "Søk" 0
menuText O SearchQuickFind "Hurtigsøk..." 0 {Søkekommandoer, vinduer, databaser, åpninger, motorer, preferanser og hjelp}
menuText O SearchReset "Nullstill filter" 0 {Nullstill filteret til å inneholde alle partier}
menuText O SearchResetAll "Tilbakestill filtre i alle åpne databaser" 0 {Inkluder hvert spill i hver åpne databases filter}
menuText O SearchNegate "Snu filter" 0 {Reverserer filteret til å kun inneholde eksluderte partier}
menuText O SearchCurrent "Stilling..." 0 {Søk etter denne stillingen}
menuText O SearchHeader "Header..." 0 {Søk etter Header (partier, turnering etc) informasjon}
menuText O SearchMaterial "Kvalitet/stilling..." 0 {Søk på kvalitet eller stilling}
menuText O SearchMoves "Beveger seg..." 0 {Søk etter en sekvens av trekk i hovedlinjen}
menuText O SearchCQL "CQL..." 0 {Søk med en Chess Query Language-spørring}
menuText O SearchComments "Søk i kommentarer..." 0 {Søk i kommentarene til spillene i gjeldende filter}
menuText O SearchUsing "Bruk søkefil..." 0 {Søk vha lagrede søkevilkår}

# Windows menu:
menuText O Windows "Vinduer" 0
menuText O WindowsComment "Kommentarer" 0 {Åpne/lukk kommentarvinduet}
menuText O WindowsGList "Partioversikt" 0 {Åpne/lukk partioversikten}
menuText O WindowsPGN "PGN-vindu" 0 \
  {Åpne/lukk PGN-vinduet}
menuText O WindowsPList "Player Finder" 2 {Open/close the player finder} ;# ***
menuText O WindowsTmt "Turneringsøker" 0 {Åpne/lukk turneringssøkeren}
menuText O WindowsSwitcher "Databasebytter" 0 \
  {Åpne/lukk databasebytteren}
menuText O WindowsMaint "Vedlikeholdsvindu" 0 \
  {Åpne/lukk vedlikeholdsvinduet}
menuText O WindowsECO "ECO-oversikt" 0 {Åpne/lukk ECO-oversikten}
menuText O WindowsStats "Statistikkvindu" 0 \
  {Åpne/lukk statistikk for filteret}
menuText O WindowsTree "Trevindu" 0 {Åpne/lukk trevinduet}
menuText O WindowsBook "Bokvindu" 0 {Åpne/lukk bokvinduet}
menuText O WindowsCorrChess "Korrespondansevindu" 0 {Åpne/lukk korrespondansevinduet}
menuText O WindowsGraph "Analysegraf" 0 {Åpne grafvinduet med trekktider og evalueringer}
menuText O WindowsWebInterface "Webgrensesnitt" 0 {Start nettgrensesnittet og åpne det i nettleseren din (det betjener basemappen og nylig brukte databaser)}
menuText O WindowsWebStop "Stopp webgrensesnitt" 1 {Stopp nettgrensesnittet}
menuText O WindowsPresentationBoard "Presentasjonstavle" 0 {Åpne/lukk et vindu som kun er for brett som følger hovedkortet, for en projektor eller en annen skjerm}
menuText O WindowsPresentationFreeze "Frys presentasjonstavle" 0 {Stopp/gjenoppta presentasjonsbrettet, slik at spillet kan navigeres uten at publikum ser det}
translate O PresentationFrozen {Frozen - presentasjonstavlen følger ikke med}

menuText O WindowsEPD "EPD-vindu..." 0 {Åpne et EPD-redigeringsvindu (posisjonsfil).}

# EPD window:
translate O EpdPasteAnal {Lim inn analyse}
translate O EpdSortOpcodes {Sorter Opcodes}
translate O EpdAddPosition {Legg til posisjon}
translate O EpdFindPos {Finn posisjon i spillet}
translate O EpdAnalPosition {Analyser posisjoner...}
translate O EpdStripOpcodes {Strip Opcodes...}
translate O EpdAnnotateTime {Sekunder per stilling}
translate O EpdCountBestMoves {Tell de beste trekkene}
translate O EpdSaveLog {Lagre resultater til fil}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate O EpdAnalysisTitle {EPD-analyse}
translate O EpdAnalysisRunning {En annen EPD-analyse kjører allerede.}
translate O EpdAnalysisMinTime {Analysetiden må være minst 1 sekund.}
translate O EpdAnalysisStartFailed {Kunne ikke starte analysemotoren: %s}
translate O EpdAnalysisError {EPD-analysefeil: %s}
translate O EpdAnalysisStopped {Analysen stoppet.}
translate O EpdAnalysisStopping {Stopper...}
translate O EpdEngineNotStarted {motoren startet ikke søket}
translate O EpdEngineNoResult {motoren ga ikke noe resultat}
translate O EpdSearchAlreadyRunning {et søk kjører allerede}
translate O EpdNoEngineConfigured {ingen motor er konfigurert}
translate O EpdOnlyUci {Kun UCI-motorer støttes}
translate O EpdEngineDisconnected {motoren koblet fra}
translate O EpdEngineNoAnswer {motoren svarte ikke}
translate O EpdDontSave {Ikke lagre}
translate O EpdReadOnly {skrivebeskyttet}
translate O EpdAltered {endret}
translate O EpdNoMoves {ingen bevegelser}
translate O positions {stillinger}
translate O EpdDeleteRow {Slett rad}
translate O EpdCloseWarning {Denne EPD-filen har blitt endret.\nVil du lagre den?}
translate O EpdDeletePosition {Slett posisjon}
translate O EpdCopyRecord {Kopier posten}
translate O EpdPasteRecord {Lim inn post}

# Tools menu:
menuText O Tools "Verktøy" 0
menuText O ToolsConfigureEngines "Konfigurer motorer" 10 {Administrer motorens konfigurasjon}
menuText O ToolsEngineWindow "Motorvindu..." 0 {Åpne et sjakkmotorvindu}
menuText O ToolsCross "Krysstabell" 0 {Vis turnerigskrystabellen for dette partiet}
menuText O ToolsFilterGraph "Filtergraf" 7 \
  {Åpne/lukk filtergrafvinduet}
menuText O ToolsAbsFilterGraph "Abs. Filtergraf" 7 {Åpne/lukk filtergrafvinduet for absolutte verdier}
menuText O ToolsOpReport "Åpningsrapport" 0 \
  {Lager en åpningsrapport for denne stillingen}
menuText O ToolsOpenBaseAsTree "Åpen base som tre" 0   {Åpne en base og bruk den i trevinduet}
menuText O ToolsOpenRecentBaseAsTree "Åpne nylig base som tre" 0   {Åpne en nylig base og bruk den i trevinduet}
menuText O ToolsTracker "Brikkesporing"  0 {Åpne brikkesporingsvinduet}
menuText O ToolsTraining "Opplæring"  0 {Treningsverktøy (taktikk, åpninger,...)}
menuText O ToolsPlayVsEngine "Spill mot motor"  0 {Spill et spill mot en sjakkmotor}
menuText O ToolsTrainOpenings "Åpninger"  0 {Tren med repertoar}
menuText O ToolsTrainTactics "Taktikk"  0 {Løs taktikk}
menuText O ToolsTrainFindBestMove "Finn det beste trekket"  0 {Finn det beste trekket}
menuText O ToolsTrainFics "Spill på internett"  0 {Spill på freechess.org}
menuText O ToolsEngineTournament "Motorturnering"  0 {Start en turnering mellom sjakkmotorer}
menuText O ToolsTimeAnalysis "Tidsanalyse" 0 {Vis klokketidsgraf for gjeldende spill}
menuText O ToolsBookTuning "Boktuning" 0 {Boktuning}
menuText O ToolsCtgConvert "Konverter CTG til OBR..." 0 {Konverter en ChessBase CTG-bok til en OpenBook Rich (.obr)-bok}
menuText O ToolsOpeningBuilder "Åpner Builder..." 0 {Legg til det åpne spillet, fra brettposisjonen, repertoarlinjene for å studere}
menuText O ToolsRapidAnnotate "Kommenter fra poengdiagram" 0 {Skriv motorscore-grafens evalueringer og merknader inn i det gjeldende spillet (Ctrl+Shift+A)}
menuText O ToolsDownloadTWIC "Last ned TWIC-partier" 0 {Last ned de siste The Week In Chess (TWIC)-partiene}
menuText O ToolsConnectHardware "Koble til maskinvare" 0 {Koble til ekstern maskinvare}

menuText O ToolsPInfo "Spillerinformasjon"  0 \
  {Åpne/oppdater informasjonsvinduet for denne spilleren}
menuText O ToolsPlayerReport "Player Report..." 3 \
  {Generate a player report} ;# ***
menuText O ToolsRating "Ratinggraf" 0 \
  {Tegner ratingen til disse spillerene over tid}
menuText O ToolsExpCurrent "Eksporter parti" 0 \
  {Skriv dette partiet til en tekstfil}
menuText O ToolsExpCurrentPGN "Eksporter parti til PGN-fil..." 0 \
  {Skriv dette partiet til en PGN-fil}
menuText O ToolsExpCurrentHTML "Eksporter parti til HTML fil..." 0 \
  {Skriv dette partiet til en HTML-fil}
menuText O ToolsExpCurrentHTMLJS "Eksporter spillet til HTML- og JavaScript-fil..." 15 {Skriv gjeldende spill til en HTML- og JavaScript-fil}  
menuText O ToolsExpCurrentRTF "Eksporter spillet til RTF-fil..." 15 \
  {Skriv gjeldende spill til en RTF-fil som bevarer kommentarformatering}
menuText O ToolsExpFilter "Eksporter alle partier i filteret" 0 \
  {Skriv alle partier i filteret til en tekstfil}
menuText O ToolsExpFilterPGN "Eksporter filter til PGN-fil..." 0 \
  {Skriv alle partier i filteret til en PGN-fil}
menuText O ToolsExpFilterHTML "Eksporter filter til HTML-fil..." 0 \
  {Skriv alle partier i filteret til en HTML-fil}
menuText O ToolsExpFilterHTMLJS "Eksporter filter til HTML- og JavaScript-fil..." 17 {Skriv alle filtrerte spill til en HTML- og JavaScript-fil}  
menuText O ToolsExpFilterRTF "Eksporter filter til RTF-fil..." 17 \
  {Skriv alle filtrerte spill til en RTF-fil som bevarer kommentarformateringen}
menuText O ToolsExpFilterCB "Eksporter filter til ChessBase..." 17 \
  {Skriv alle filtrerte spill til en ny ChessBase-database}
menuText O ToolsImportOne "Importer ett PGN-parti..." 0 \
  {Importer ett parti fra en PGN-fil}
menuText O ToolsImportFile "Importer fil med PGN-partier..." 0 \
  {Importer partier fra en PGN-fil}
menuText O ToolsImportExportFolder "Importer/eksporter en mappe med databaser..." 0 \
  {Gjør hver PGN- og ChessBase-fil i en mappe til en Scid-database, eller hver Scid-database til en ChessBase-fil}
menuText O DbImportLumbra "Importer Lumbra Gigabase" 7 {Importer Lumbras Gigabase til en ny eller åpen database, og hopp over spill den allerede har}
menuText O DbImportAjedrezCorr "Importer Ajedrez-korrespondanse" 8 {Last ned Ajedrez Data-korrespondansespillene til en ny eller åpen database, og hopp over spill den allerede har}
menuText O DbImportAjedrezOTB "Importer Ajedrez OTB" 16 {Last ned Ajedrez Data over-the-board-spillene til en ny eller en åpen database, og hopp over spill den allerede har}
menuText O DbImportMillionBase "Importer MillionBase" 7 {Last ned MillionBase 3.45 til en ny eller åpen database, og hopp over spill den allerede har}
menuText O ToolsDownloadManager "Nedlastingsbehandler..." 0 {Last ned motorer, skymotorer, databaser og studier}
menuText O FileImportRTF "Importer RTF-spill..." 0 \
  {Importer et spill fra en RTF-fil opprettet av scidCommunity}
menuText O ToolsStartEngine1 "Start motoren 1" 0  {Start motoren 1}
menuText O ToolsStartEngine2 "Start motor 2" 0  {Start motor 2}
menuText O ToolsCaptureBoard "Ta opp gjeldende tavle..." 0  {Lagre gjeldende tavle som et bilde.}

# Play menu
menuText O Play "Spille" 0
menuText O LichessPuzzles "Lichess gåter" 0 {Løs Lichess-oppgaver interaktivt}
menuText O Woodpecker "Hakkespett metode" 0 {Tren taktikk i sykluser: samme sett, raskere hver gang}

# --- Correspondence Chess
menuText O CCResign "Si opp" 0 {Si opp (ikke via e-post)}
menuText O CCClaimDraw "Krev trekning" 0 {Send trekk og krev uavgjort (ikke via e-post)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText O Options "Innstillinger" 0
menuText O OptionsBoardGraphics "Firkanter..." 0 {Velg teksturer for ruter}
translate O OptionsBGW {Velg tekstur for ruter}
translate O OptionsBoardGraphicsText {Velg grafikkfiler for hvite og svarte firkanter:}
menuText O OptionsBoardNames "My Player Names..." 0 {Edit my player names} ;# ***
menuText O OptionsExport "Eksport" 0 {Endre innstillinger for eksport av tekst}
menuText O OptionsExportPGNText "PGN-filtekst" 0
menuText O OptionsExportHTMLText "HTML-filtekst" 0
menuText O OptionsFonts "Skrifttyper" 0 {Endre skrifttyper}
menuText O OptionsFontsRegular "Vanlig" 0 {Endre den vanlige skrifttypen}
menuText O OptionsFontsMenu "Menu" 0 {Change the menu font} ;# ***
menuText O OptionsFontsSmall "Liten" 0 {Endre den lille skrifttypen}
menuText O OptionsFontsTiny "Tiny" 0 {Endre den lille skriften}
menuText O OptionsFontsFixed "Fastbredde" 0 {Endre fastbreddeskrifttypen}
menuText O OptionsGInfo "Partiinformasjon" 0 {Informasjonsinnstillinger}
menuText O OptionsLanguage "Språk" 0 {Velg menyspråk}
menuText O OptionsMovesTranslatePieces "Oversett stykker" 0 {Oversett første bokstav i stykker}
menuText O OptionsMovesHighlightLastMove "Marker siste trekk" 0 {Marker siste trekk}
menuText O OptionsMovesHighlightLastMoveDisplay "Vis Square" 0 {Vis siste trekk Marker}
menuText O OptionsMovesHighlightLastMoveWidth "Bredde" 0 {Tykkelse på linjen}
menuText O OptionsMovesHighlightLastMoveColor "Farge" 0 {Farge på linjen}
menuText O OptionsMovesHighlightLastMoveArrow "Vis pil" 0 {Vis pil med utheving}
menuText O OptionsMovesHighlightLastMoveNag "Vis kommentarsymboler" 0
menuText O OptionsMovesHighlightLastMoveEval "Vis evalueringssymboler" 0
menuText O OptionsMoves "Trekk" 0 {Innstillinger for hvordan trekk angis}
menuText O OptionsGamelist "Spillliste" 0 {Spilllistealternativer}
menuText O OptionsMovesAnimate "Animation time" 1 \
  {Set the amount of time used to animate moves} ;# ***
menuText O OptionsMovesDelay "Autospillforsinkelse..." 0 \
  {Sett forsinkelsen ved automatisk gjennomgang av partiet}
menuText O OptionsMovesCoord "Koordinater" 0 \
  {Tillat angivelse av koordinater ("g1f3")}
menuText O OptionsMovesSuggest "Vis foreslåtte trekk" 0 \
  {Slå av/på forslag til trekk}
menuText O OptionsShowVarPopup "Vis varianter-vinduet" 0 {Slå på/av visningen av et variasjonsvindu}  
menuText O OptionsRepetitionAlert "Gjentakelsesvarsler" 0 {Hvordan kunngjøre en gjentatt posisjon}
menuText O OptionsRepetitionOff "Av" 0 {Ikke kunngjør repetisjoner}
menuText O OptionsRepetitionBanner "Banner" 0 {Vis et ikke-blokkerende banner som blekner av seg selv}
menuText O OptionsRepetitionDialog "Popup-dialog" 0 {Vis en modal dialogboks som må avvises}
translate O RepetitionTwice {2 ganger repetisjon}
translate O RepetitionThreefold {Draw - 3-fold repetisjon}
menuText O OptionsMovesSpace "Legg til mellomrom etter trekknummer" 0 {Legg til mellomrom etter trekknummer}  
menuText O OptionsMovesEngineMoveNumbers "Flytt tall i motorvinduet" 0 {Vis trekknummer på motorvinduets linjer}
menuText O OptionsMovesLichess "Lichess/ChessBase-format for merknader" 0 {Bruk formatet Lichess/ChessBase for firkantede markører og piler}
menuText O OptionsMovesKey "Autofullfør" 0 \
  {Slå av/på autofullføriring av tastaturtrekk}
menuText O OptionsMovesShowVarArrows "Vis piler for varianter" 0 {Slå på/av piler som viser bevegelser i varianter}
menuText O OptionsMovesShowEngineVariationArrows "Vis piler for motorvariasjoner" 0 {Slå på/av-piler som viser motorvariasjonslinjer i multiPV-modus}
menuText O OptionsMovesGlossOfDanger "Fargekodet Gloss of Danger" 0 {Slå på/av fargekodet gloss of fare}
translate O OptionsGlistWheelRows {Rader per hjulhakk}
translate O OptionsMovesTreeDepth {Standard trevindu flyttedybde}
translate O OptionsMovesEnginePvLength {Motor PV-visningslengde}
translate O OptionsMovesEngineHistory {Vis søkehistorikk for motorer}
menuText O OptionsNumbers "Tallformat" 0 {Angi tallformat}
menuText O OptionsTheme "Tema" 0 {Endre utseendet på grensesnittet}
menuText O OptionsWindows "Vinduer" 0 {Vindusinnstillinger}
menuText O OptionsSounds "Sounds" 2 {Configure move announcement sounds} ;# ***
menuText O OptionsResources "Ressurser..." 0 {Velg ressursfiler og mapper}
menuText O OptionsWindowsDock "Dock vinduer" 0 {Dock vinduer}
menuText O OptionsQuickFindBar "Vis Hurtigsøk-linjen" 5 {Vis eller skjul Hurtigsøk-søkefeltet øverst i hovedvinduet}
menuText O OptionsWindowsSaveLayout "Lagre layout" 0 {Lagre layout}
menuText O OptionsWindowsRestoreLayout "Gjenopprett layout" 0 {Gjenopprett layout}
menuText O OptionsResetGeometry "Tilbakestill vindusgeometri" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText O OptionsLayoutDefault "1 (standard)" 0
menuText O OptionsWindowsShowGameInfo "Vis spillinformasjon" 0 {Vis spillinformasjon}
menuText O OptionsWindowsAutoLoadLayout "Last inn første layout automatisk" 0 {Last inn første layout automatisk ved oppstart}
menuText O OptionsECO "Hent ECO-fil" 0 {Henter filen med ECO-klassifiseringer}
menuText O OptionsSpell "Hent stavekontrollfil" 0 \
  {Henter filen med stavekontrollen til Scid}
menuText O OptionsTable "Tabellbasekatalog" 0 \
  {Velg en tabellbase; Alle tabellbaser i katalogen vil bli brukt}
menuText O OptionsRecent "Recent files..." 0 \
  {Change the number of recent files displayed in the File menu} ;# ***
menuText O OptionsBooksDir "Bøker katalog" 0 {Angir åpningsbokkatalogen}
menuText O OptionsTacticsBasesDir "Baser katalog" 0 {Angir taktikk (trening) basekatalogen}
menuText O OptionsPhotosDir "Fotokatalog" 0 {Stiller inn fotobasekatalogen}
menuText O OptionsThemeDir "Temafil:"  0 {Last inn en GUI-temapakkefil}
translate O OptionsThemeOmarchy {Følg Omarchy-temaet}
menuText O OptionsSave "Lagre innstillinger" 0 \
  "Lagre alle instillinger til $::optionsFile"
menuText O OptionsAutoSave "Autolagre innstillinger ved avslutning" 0 \
  {Autolagre alle innstillinger når Scid avsluttes}

# Help menu:
menuText O Help "Hjelp" 0
menuText O HelpContents "Contents" 0 {Show the help contents page} ;# ***
menuText O HelpIndex "Innhold" 0 {Hjelpesystemets innhold}
menuText O HelpGuide "Lynguide" 0 {Vis lynguiden}
menuText O HelpHints "Hint" 0 {Vis hint}
menuText O HelpContact "Kontaktinformasjon" 0 {Vis kontaktinformasjon}
menuText O HelpTip "Dagens tips" 0 {Vis et nyttig Scid-tips}
menuText O HelpStartup "Oppstartsvindu" 0 {Vis oppstartsvindu}
menuText O HelpAbout "Om scidCommunity" 0 {Informasjon om scidCommunity}
menuText O UpdateCheck "Se etter oppdateringer" 0 {Se etter en ny versjon av scidCommunity}
translate O UpdateChecking "Ser etter oppdateringer..."
translate O UpdateUpToDate "Du kjører den nyeste versjonen av scidCommunity (%s)."
translate O UpdateAvailable "En ny versjon av scidCommunity er tilgjengelig: %s\n\nDu kjører for øyeblikket %s."
translate O UpdateDownloadInstall "Last ned og installer"
translate O UpdateViewRelease "Se versjonsnotater"
translate O UpdateNotNow "Ikke nå"
translate O UpdateCheckFailed "scidCommunity kunne ikke se etter oppdateringer. Kontroller Internett-tilkoblingen din og prøv igjen."
translate O UpdateInstallConfirm "scidCommunity %s vil bli lastet ned og installert.\n\nscidCommunity vil lukke når nedlastingen er ferdig, og deretter kjøre installasjonsprogrammet."
translate O UpdateDownloading "Laster ned scidCommunity %s..."
translate O UpdateDownloaded "Lastet ned %s"
translate O UpdateDownloadFailed "Nedlasting av oppdateringen mislyktes. Vennligst prøv igjen senere."

# Toolbar tooltips:
menuText O RotateBoard "Roter brettet" 0 {Roter brettet}

# Game info box popup menu:
menuText O GInfoHideNext "Skjul neste trekk" 0
menuText O GInfoMaterial "Vis kvalitet" 0
menuText O GInfoFEN "Vis FEN" 0
menuText O GInfoMarks "Vis fargede ruter og piler" 0
menuText O GInfoWrap "Tekstbryting" 0
menuText O GInfoFullComment "Vis full kommentar" 0
menuText O GInfoPhotos "Show Photos" 5 ;# ***
menuText O GInfoTBNothing "Tabellbaser: ingenting" 0
menuText O GInfoTBResult "Tabellbaser: kun resultater" 0
menuText O GInfoTBAll "Tabellbaser: resultater og beste trekk" 0
menuText O GInfoDelete "Slett/gjenopprett dette partiet" 0
menuText O GInfoMark "(Av)Merk dette partiet" 0
menuText O GInfoInformant "Konfigurer informantverdier" 0

# General buttons:
translate O QuickFindShortcutHint {Ctrl+K}
translate O QuickFindCatAll {Alle}
translate O QuickFindCatCmd {Kommandoer}
translate O QuickFindCatWin {Windows}
translate O QuickFindCatDb {Databaser}
translate O QuickFindCatChess {Spill og ØKO}
translate O QuickFindCatPlay {Lek og motorer}
translate O QuickFindCatPref {Preferanser}
translate O QuickFindCatHelp {Hjelp}
translate O QuickFindSecCmd {Kommandoer og menyer}
translate O QuickFindSecWin {Vinduer og ruter}
translate O QuickFindSecDb {Databaser, filer og bokmerker}
translate O QuickFindSecChess {Spill, spillere og åpninger (ECO)}
translate O QuickFindSecPlay {Motorer, lek og trening}
translate O QuickFindSecPref {Preferanser}
translate O QuickFindSecHelp {Hjelp}
translate O QuickFindPrefixCmd {> Kommandoer}
translate O QuickFindPrefixWin {seier: Windows}
translate O QuickFindPrefixDb {db: Databaser}
translate O QuickFindPrefixEco {øko: Åpninger}
translate O QuickFindPrefixPlayer {spiller: Spillere}
translate O QuickFindPrefixGame {spill: Spill}
translate O QuickFindPrefixEng {eng: Motorer}
translate O QuickFindPrefixPref {pref: preferanser}
translate O QuickFindPrefixHelp {? Hjelp}
translate O QuickFindViewList {Liste}
translate O QuickFindViewGrid {Rutenett}
translate O QuickFindShowMore {Vis mer (+%d)}
translate O QuickFindShowLess {Vis mindre}
translate O QuickFindSuggested {Foreslått}
translate O QuickFindScopedPrefixes {Avgrensede prefikser}
translate O QuickFindRecentSearches {Nylige søk}
translate O QuickFindClearHistory {Klar}
translate O QuickFindNoHistory {Ingen nylige søk}
translate O QuickFindNoResults {Ingen samsvarende varer}
translate O QuickFindCountAll {%d resultater}
translate O QuickFindCountTop {Topp %d av %d}
translate O QuickFindEmptyHint {Ingen treff funnet. Prøv et annet søkeord eller bytt kategori.}
translate O QuickFindFooterHint {↑↓ Naviger · Enter Åpne · Fanefilter · Esc Lukk}
translate O QuickFindBadgeOpen {Åpne}
translate O QuickFindFocusWindow {Fokuser eller vis}
translate O QuickFindOpenWindow {Åpne vindu}
translate O QuickFindActive {Aktiv}
translate O QuickFindSearchGamesFmt {Søk etter spill i gjeldende database: %s}
translate O QuickFindSearchGamesSub {Filtrer gjeldende database og åpne spillliste}
translate O QuickFindUciEngine {UCI Engine · Start analyse}
translate O QuickFindReasonPlayMode {Spillemodus}
translate O QuickFindReasonNotRunning {Løper ikke}
translate O QuickFindReasonClipbase {Klippbase}
translate O QuickFindReasonReadOnly {Skrivebeskyttet}
translate O QuickFindReasonNoGame {Ingen spill lastet}
translate O QuickFindReasonEmptyDb {Tom database}
translate O QuickFindReasonUnavailable {Utilgjengelig}

translate O LichessOpenExplore {Lichess OpenExplore}
translate O LichessTitle {Lichess åpner Explorer}
translate O LichessApiTokenReq {Lichess API-token (påkrevd):}
translate O LichessDatabase {Database:}
translate O LichessMasters {Mestere}
translate O LichessGames {Lichess spill}
translate O LichessPlayer {Spiller}
translate O LichessNumMoves {Antall trekk:}
translate O LichessTopGames {Toppspill:}
translate O LichessRecentGames {Siste spill:}
translate O LichessSinceYear {Siden år:}
translate O LichessUntilYear {Frem til år:}
translate O LichessSinceMonth {Siden (ÅÅÅÅ-MM):}
translate O LichessUntilMonth {Til (ÅÅÅÅ-MM):}
translate O LichessTimeControls {Tidskontroller}
translate O LichessRatingGroups {Rangeringsgrupper}
translate O LichessPlayerName {Spillerens brukernavn:}
translate O LichessPlayerColor {Spillerfarge:}
translate O LichessWhite {Hvit}
translate O LichessBlack {Svart}
translate O LichessGameModes {Spillmoduser}
translate O LichessRated {Vurdert}
translate O LichessCasual {Tilfeldig}
translate O LichessTokenRequired {Et Lichess API-token kreves.\n\nFra mars 2026 krever Lichess et API-token for å få tilgang til Opening Explorer. Vennligst skriv inn tokenet ditt i "Lichess API Token"-feltet ovenfor.\n\nDu kan opprette et token på: https://lichess.org/account/oauth/token}
translate O LichessPlayerRequired {Vennligst skriv inn et Lichess-brukernavn for spillerdatabasen.}
translate O LichessQuerying {Spørrer Lichess Åpner Explorer...}
translate O LichessFailedQuery {Kunne ikke forespørre Lichess Opening Explorer:\n%s}
translate O LichessPositionNotFound {Posisjon ikke funnet i %s-databasen.\n\nAPI-en returnerte:\n%s}
translate O LichessResultsTitle {Lichess Åpner Utforsker - %s-database}
translate O LichessSummaryInfo {Totalt: %s spill |  Hvite vinner: %s (%s%%) |  Trekninger: %s (%s%%) |  Svarte gevinster: %s (%s%%)}
translate O LichessNoGamesFound {Ingen spill funnet for denne posisjonen.}
translate O LichessMoves {Bevegelser:}
translate O LichessColMove {Flytte}
translate O LichessColWhite {Hvit}
translate O LichessColDraws {Tegner}
translate O LichessColBlack {Svart}
translate O LichessColTotal {Total}
translate O LichessColWinPct {Vinne%}
translate O LichessColAvgRating {Gjennomsnittlig vurdering}
translate O LichessColECO {ØKO}
translate O LichessColOpening {Åpning}
translate O LichessTopGamesTitle {Toppspill:}
translate O LichessRecentGamesTitle {Nylige spill:}
translate O LichessColWinner {Vinner}
translate O LichessColWhiteRating {W.Rating}
translate O LichessColBlackRating {B.Rating}
translate O LichessColDate {Dato}
translate O LichessLoadGameConfirm {Laste spillet %s mot %s (ID: %s) inn i klippbasen?}
translate O LichessLoadGameTitle {Last inn spillet}
translate O LichessFetchGameFailed {Kunne ikke hente spillet %s:\n%s}
translate O LichessGameNotFound {Spillet %s ble ikke funnet på Lichess.}
translate O LichessImportFailed {Kunne ikke importere spillet:\n%s}
translate O LichessGameLoaded {Spillet ble lastet inn i clipbase.}

# Lichess Puzzles
translate O LichessPuzzlesTitle {Lichess gåter}
translate O LichessPuzzlesDailyTitle {Daglig puslespill}
translate O LichessPuzzlesQuerying {Spør på Lichess-oppgaver...}
translate O LichessPuzzlesFailed {Kunne ikke søke i Lichess-oppgaver:\n%s}
translate O LichessPuzzlesParseError {Kunne ikke analysere puslespilldata}
translate O LichessPuzzlesLoadError {Kunne ikke laste puslespillposisjonen}
translate O LichessPuzzlesSolve {Din tur! Finn det beste trekket.}
translate O LichessPuzzlesCorrect {Godt trekk!}
translate O LichessPuzzlesWrong {Det er ikke grepet – prøv noe annet.}
translate O LichessPuzzlesBestMove {Beste trekket!  Fortsett...}
translate O LichessPuzzlesSolved {Gåte løst! Gratulerer!}
translate O LichessPuzzlesPlaying {Løser puslespill...}
translate O LichessPuzzlesStop {Stoppe}
translate O LichessPuzzlesNew {Nytt puslespill}
translate O LichessPuzzlesHint {Få et hint}
translate O LichessPuzzlesViewSolution {Se løsning}
translate O LichessPuzzlesHintMsg {Se på stykket på %s.}
translate O LichessPuzzlesSolutionMsg {Løsning:\n%s}
translate O LichessPuzzlesDifficulty {Vanskelighet:}
translate O LichessPuzzlesDiffEasiest {Lettest}
translate O LichessPuzzlesDiffEasier {Lettere}
translate O LichessPuzzlesDiffNormal {Vanlig}
translate O LichessPuzzlesDiffHarder {Vanskelig}
translate O LichessPuzzlesDiffHardest {Vanskeligst}
translate O LichessPuzzlesColor {Spill som:}
translate O LichessPuzzlesNextColor {Neste puslespillfarge:}
translate O LichessPuzzlesSideToMove {Side å flytte}
translate O LichessPuzzlesSolvedTitle {Gåte løst!}
translate O LichessPuzzlesTheme {Tema:}
translate O LichessPuzzlesMix {Sunn blanding}
translate O LichessPuzzlesId {Puslespill-ID}
translate O LichessPuzzlesPlays {Spiller}
translate O LichessPuzzlesThemes {Temaer}
translate O LichessPuzzlesPerf {Type}
translate O LichessPuzzlesClock {Klokke}
translate O LichessPuzzlesRated {Vurdert}
translate O LichessPuzzlesGame {Spill}
translate O LichessPuzzlesNoNew {Fant ingen nye oppgaver for disse innstillingene.\n\nPrøv å endre tema, vanskelighetsgrad eller puslespillfarge.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate O ObuilderTitle {Åpning av Builder}
translate O ObuilderIntro {Legger til det åpne spillet, fra brettposisjonen, de essensielle linjene å studere. En database med spill gir trekkene: dine er de sterke spillere velger, motstanderens er de du sannsynligvis vil møte. Motorevalueringene til Lichess-skyen sjekker dem og bedømmer hvor hver linje slutter. Trekkene allerede i spillet blir værende.}
translate O ObuilderRepertoire {Repertoar}
translate O ObuilderLevel {Dekning}
translate O ObuilderLevelTip {Hvor mange av motstanderens svar filen dekker. Den velger ikke dine trekk: Motstandernes gjennomsnittlige Elo og stilen gjør det. Rask forberedelse: noen linjer å se over før et spill. Klubb: svarene møttes oftest. Turnering: en fil å studere og spille fra. Encyclopedic: de sjeldne svarene også. Hvert valg fyller ut de avanserte feltene.}
translate O ObuilderLevelDesc_quick {Bare hovedsvarene, å se over før et spill: opp til %s linjer, %s beveger seg dypt}
translate O ObuilderLevelDesc_club {Svarene du vil møte oftest: opptil %s linjer, %s beveger seg dypt}
translate O ObuilderLevelDesc_tournament {Også de mindre vanlige svarene, slik at få motstandere kan overraske deg: opptil %s linjer, beveger %s seg dypt}
translate O ObuilderLevelDesc_encyclopedic {Nesten alt som spilles, sjeldne svar også: opptil %s linjer, %s beveger seg dypt}
translate O ObuilderLevel_quick {Rask forberedelse}
translate O ObuilderLevel_club {Klubb}
translate O ObuilderLevel_tournament {Turnering}
translate O ObuilderLevel_encyclopedic {Encyklopedisk}
translate O ObuilderCustom {Skikk}
translate O ObuilderOppElo {Dine motstanderes gjennomsnittlige Elo}
translate O ObuilderOppEloHelp {Vil du møte sterkere spillere også? Øk dekningen, ikke Elo.}
translate O ObuilderOppEloTip {Gjennomsnittlig vurdering av motstanderne du forventer: for én begivenhet, den begivenhetens; ellers det til motstanderne fra det siste året. Det avgjør begge sider. Svarene deres veies på de siste kampene til motstandere innenfor 200 poeng etter det; jo færre disse er, jo mer teller hele databasen. Trekkene dine er de som er valgt av spillere med minst denne rangeringen (fra 2400 og opp: av minst 2400, over det er spillene for få). Filen holder også mot sterkere motstandere: de forlater den sjeldnere enn gjennomsnittlige. 0 = hver motstander.}
translate O ObuilderStyle {Stilen på bevegelsene dine}
translate O ObuilderStyle_main {Hovedlinjer}
translate O ObuilderStyleDesc_main {Trekkene sterke spillere spiller mest}
translate O ObuilderStyleTip_main {Ved hvert av dine trekk, den som spilles oftest i spillene der din side er vurdert til minst motstanderens Elo (Avansert: Minimum Elo for mine trekk).}
translate O ObuilderStyle_trending {På vei opp}
translate O ObuilderStyleDesc_trending {Hva sterke spillere velger mest de siste årene}
translate O ObuilderStyleTip_trending {Trekningen med høyest andel blant de sterke spillernes spill de siste årene (Avansert: De siste årene).}
translate O ObuilderStyle_sidelines {Sidelinjer}
translate O ObuilderStyleDesc_sidelines {Mindre spilt, men lydbevegelser: de overrasker motstanderen}
translate O ObuilderStyleTip_sidelines {Et trekk med 2-15 % av spillene som er minst like bra som hovedtrekket: ved skyevalueringen (innenfor 0,3 av de beste) når det er en, ellers en green eller ! /!? boktrekk, ellers en poengsum korrigert for antall kamper og en like høy ytelse.}
translate O ObuilderStyle_sharp {Skarp}
translate O ObuilderStyleDesc_sharp {Komplekse stillinger og avgjørende resultater}
translate O ObuilderStyleTip_sharp {Få uavgjorte og en poengsum på minst 45 %; konger kastet på motsatte vinger teller i dens favør.}
translate O ObuilderStyle_gambits {Gambitter}
translate O ObuilderStyleDesc_gambits {Materiale gitt til initiativ og utvikling}
translate O ObuilderStyleTip_gambits {Langs den mest spilte fortsettelsen er din side minst en bonde i løpet av noen få halve trekk; den må fortsatt score minst 42 % og, med skyevalueringen, ikke være dårligere enn omtrent -0,7.}
translate O ObuilderStyle_solid {Fast}
translate O ObuilderStyleDesc_solid {Stille posisjoner, børser og liten risiko}
translate O ObuilderStyleTip_solid {Mange remiser, en poengsum på minst 48 % og brikker byttet i løpet av noen få halve trekk.}
translate O ObuilderStyleFallback {I %s posisjoner fant stilen ingen bevegelse: Hovedlinjer ble brukt der.}
translate O ObuilderSources {Kilder}
translate O ObuilderDatabase {Referansedatabase}
translate O ObuilderDatabaseTip {Spillene statistikken kommer fra. Databasen til et åpent trevindu velges først.}
translate O ObuilderDatabaseHelp {Viktig: hvert trekk og hver prosent kommer fra spillene. Jo større og nyere, jo bedre.}
translate O ObuilderBook {Bok}
translate O ObuilderBookTip {En OpenBook Rich (.obr) bok bedømmer trekkene: rød og ? /?! de blir aldri valgt, grønne og ! /!? de teller som lyd for Sidelines. Enhver bok, også Polyglot (.bin), gir ditt siste trekk på en linje der databasen ikke har noen spill.}
translate O ObuilderNoBook {Ingen bok}
translate O ObuilderOtherBook {Annen...}
translate O ObuilderNoBookHint {Spillene og skyevalueringen avgjør alene. Best er en ChessBase .ctg-bok, som markerer gode og dårlige trekk (Verktøy: Konverter CTG til OBR); uten en, følger Elo2400.bin med programmet.}
translate O ObuilderObrHint {Trekkene den markerer som dårlige blir aldri valgt, de den markerer like gode teller som lydsidelinjer.}
translate O ObuilderBinHint {Avslutter en linje der databasen ikke har noen spill: Elo2400.bin med det spillere over 2400 valgte. Best er en ChessBase .ctg-bok, som også markerer gode og dårlige trekk: Verktøy: Konverter CTG til OBR.}
translate O ObuilderBookMove {bok}
translate O ObuilderCloudEval {Lichess skyevaluering}
translate O ObuilderCloudEvalHelp {En motors mening om Sidelines, Gambits og slutten av hver linje. Stillingene (FEN) sendes til lichess.org.}
translate O ObuilderCloudEvalTip {Gratis og uten konto. Brukes for kvaliteten på sidelinjer og gambiter, et evalueringssymbol på slutten av hver linje, og ditt siste trekk der databasen ikke har noen spill. Dype posisjoner mangler ofte; uten nettverk bygges filen uansett.}
translate O ObuilderEvalDown {Lichess svarte ikke: filen ble bygget uten skyevaluering.}
translate O ObuilderEvalMove {skyevaluering}
translate O ObuilderReplyStats {Skriv hvor ofte hvert svar spilles}
translate O ObuilderReplyStatsHelp {Bare der motstanderen har mer enn ett svar, for eksempel: 3.Bc4 {Nf6 52%, Bc5 43% (52919 spill)}}
translate O ObuilderReplyStatsTip {En kommentar før svarene forteller deg på et øyeblikk hvor ofte hver av dem spilles. Tallene er de for hele databasen på byggedagen, som i trevinduet; rekkefølgen er linjene, først svarene mest sannsynlig i dag fra motstanderne dine (se deres Elo): en som har overgått et svar som er spilt mer tidligere, sier "nylig foran" det. Slå den av for en renere notasjon, for eksempel hvis filen skal gå inn i en maske.}
translate O ObuilderAdvanced {Avansert}
translate O ObuilderOpt_pCutoff {Sannsynlighetsterskel}
translate O ObuilderOptHelp_pCutoff {En motstanders svar inkluderes bare hvis minst denne andelen av spillene fra startposisjon når den. Lavere = større fil.}
translate O ObuilderOptTip_pCutoff {Aksjen teller kun motstanderens valg: dine egne trekk reduserer den ikke. Rask prep-verdi gir noen korte linjer, Tournament er en turneringsspillers fil.}
translate O ObuilderOpt_minGames {Minimum spill}
translate O ObuilderOptHelp_minGames {Et svar spilt i færre spill kommer ikke inn: for få til å skille en vane fra tilfeldighet.}
translate O ObuilderOptTip_minGames {Telt i hele referansedatabasen. Det mest spilte svaret er unntaket: linjen fortsetter med det ned til minimumsspillene for trekk.}
translate O ObuilderOpt_minGamesMine {Minimum spill for dine trekk}
translate O ObuilderOptHelp_minGamesMine {Et av trekkene dine er en kandidat bare hvis sterke spillere har spilt det minst så mange ganger. Med færre spill stopper en linje.}
translate O ObuilderOptTip_minGamesMine {Hvis ingen trekk når det blant de sterke spillernes spill, brukes alle spillene i databasen.}
translate O ObuilderOpt_maxPly {Maksimal dybde}
translate O ObuilderOptHelp_maxPly {Halvbevegelser forbi startposisjonen.}
translate O ObuilderOptTip_maxPly {En linje som stopper på din tur får fortsatt trekk på slutten.}
translate O ObuilderOpt_maxLines {Maks linjer}
translate O ObuilderOptHelp_maxLines {Et tak på antall linjer: de mest sannsynlige beholdes.}
translate O ObuilderOptTip_maxLines {Linjene vokser fra den mest sannsynlige posisjonen først, så hetten kutter de sjeldneste uansett hvor de er.}
translate O ObuilderOpt_maxReplies {Svar per stilling}
translate O ObuilderOptHelp_maxReplies {Hvor mange motstandere som maksimalt svarer for hver posisjon.}
translate O ObuilderOptTip_maxReplies {De mest spilte svarene kommer først.}
translate O ObuilderOpt_myAlternatives {Dine alternativer}
translate O ObuilderOptHelp_myAlternatives {Andre valg for din side, ved siden av hovedtrekket ditt.}
translate O ObuilderOptTip_myAlternatives {0 = kun ett trekk. Et alternativ starter med sannsynligheten multiplisert med vekten nedenfor, så linjene er kortere.}
translate O ObuilderOpt_altFactor {Vekten av alternativene}
translate O ObuilderOptHelp_altFactor {Mellom 0 og 1: jo lavere, desto kortere er linjene dine andre valg.}
translate O ObuilderOptTip_altFactor {Et alternativs sannsynlighet er posisjonens sannsynlighet ganger denne vekten.}
translate O ObuilderOpt_theoryElo {Minimum Elo for mine trekk}
translate O ObuilderOptHelp_theoryElo {Trekkene dine er valgt fra spillene til spillere som er vurdert til minst dette. 0 = motstandernes Elo.}
translate O ObuilderOptTip_theoryElo {Med 0 følger den motstandernes gjennomsnittlige Elo, opp til 2400. Skriv et tall for å lære av sterkere spillere enn de du møter.}
translate O ObuilderOpt_trendYears {De siste årene}
translate O ObuilderOptHelp_trendYears {Hvor mange siste år teller som aktuelle, for motstanderens svar og for Trending-stilen.}
translate O ObuilderOptTip_trendYears {Telt tilbake fra inneværende år. Moter endrer seg: et vanlig svar for tjue år siden kan neppe bli møtt i dag.}
translate O ObuilderOpt_modelGames {Modellspill}
translate O ObuilderOptHelp_modelGames {Avslutter hver linje med et spill å lære av, vunnet ved din side (en uavgjort hvor ingen seier er verdt mye).}
translate O ObuilderOptTip_modelGames {Foretrukket er sterke spillere, fremfor alt på din side og mot en motstander ikke mye svakere, og de siste årene. Et tapt spill vises aldri.}
translate O ObuilderOpt_extendMain {Fortsett linjene}
translate O ObuilderOptHelp_extendMain {Under terskelen fortsetter en linje med det mest spilte svaret i stedet for å stoppe.}
translate O ObuilderOpt_extendFloor {Hvor langt linjene fortsetter}
translate O ObuilderOptHelp_extendFloor {En linje fortsetter under terskelen mens sannsynligheten er minst denne andelen av terskelen.}
translate O ObuilderOptTip_extendFloor {Sjeldne linjer starter nærmere den og slutter raskere enn de viktigste. Høyere = kortere linjer; 0 = opp til maksimal dybde.}
translate O ObuilderOptTip_extendMain {Terskelen bestemmer da hvor filen forgrener seg; linjene fortsetter en stund, jo mer desto mer sannsynlige er de.}
translate O ObuilderCriticals {Legg til sjeldne, men farlige svar}
translate O ObuilderCriticalsHelp {Feller, bevegelser ditt naturlige svar håndterer ikke, feil å straffe: en kort linje, merket "vanskelig" eller "feil"}
translate O ObuilderCriticalsTip {En felle (som spiller den scorer over sin vurdering), et svar der det naturlige svaret ditt mislykkes, et svar med bare ett godt svar, eller en feil som er verdt å straffe (en rask, ikke åpenbar seier eller en skarp posisjon). De to siste trenger skyevaluering.}
translate O ObuilderCritTrap {Vanskelig: spillerne scorer %s Elo over rangeringen}
translate O ObuilderCritNatural {Vanskelig: de naturlige %s-skårene %s%%, %s %s%%}
translate O ObuilderCritOnly {Vanskelig: bare %s holder}
translate O ObuilderCritError {Feil: straff den (%s)}
translate O ObuilderRareLevel {Sjelden på ditt nivå: %s%% av de siste spillene på %s-%s, %s%% av alle spill}
translate O ObuilderRareNow {Nå sjelden: %s%% av nylige spill, %s%% av alle spill}
translate O ObuilderStyled {Stil: %s}
translate O ObuilderRefMain {Hovedlinjer: %s%%, %s spill}
translate O ObuilderRefBest {Motorens beste: %s, %s foran neste trekk på dybden %s}
translate O ObuilderRefOtb {Best over brettet: scorer %s%% mer enn spillernes rangeringer forutsier, sammenlignet med de andre trekkene (%s spillene)}
translate O ObuilderBuild {Bygge}
translate O ObuilderSearching {Søker i databasen...}
translate O ObuilderProgress {Posisjoner: %s, linjer: %s}
translate O ObuilderCancelled {Avbrutt: ingenting ble lagt til spillet}
translate O ObuilderMoved {Brettet endret seg under byggingen: ingenting ble lagt til spillet}
translate O ObuilderSummary {Nå i spillet: %s linjer, %s trekk, %s halvt trekk dypt}
translate O ObuilderFromStart {Fra startposisjonen}
translate O ObuilderGames {%s spill}
translate O ObuilderAhead {nylig foran %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate O WoodpeckerTitle {Hakkespett metode}
translate O WoodpeckerColName {Sett}
translate O WoodpeckerColExercises {Øvelser}
translate O WoodpeckerColCycle {Syklus}
translate O WoodpeckerColProgress {Denne syklusen}
translate O WoodpeckerColLast {Siste økt}
translate O WoodpeckerColDays {Dager}
translate O WoodpeckerColTime {Løse tid}
translate O WoodpeckerColResults {løst/mislyktes}
translate O WoodpeckerColPct {Score}
translate O WoodpeckerColDate {Dato}
translate O WoodpeckerColDuration {Varighet}
translate O WoodpeckerColPoints {Poeng}
translate O WoodpeckerNew {Nytt sett...}
translate O WoodpeckerOpenDatabase {Åpne puslespilldatabase}
translate O WoodpeckerTrain {Tog}
translate O WoodpeckerEvaluate {Evaluere...}
translate O WoodpeckerStats {Statistikk}
translate O WoodpeckerDelete {Slett}
translate O WoodpeckerContinue {Fortsett (Enter)}
translate O WoodpeckerSessionOptions {Sesjon}
translate O WoodpeckerAutoPause {Pause etter hver øvelse}
translate O WoodpeckerNoIdlePause {Ikke sett på pause når den er inaktiv (klokken fortsetter å gå)}
translate O WoodpeckerPausedAfter {Pause etter øvelsen. Gå gjennom løsningen, og trykk deretter på Fortsett (Enter).}
translate O WoodpeckerPause {Pause}
translate O WoodpeckerResume {Gjenoppta}
translate O WoodpeckerEnd {Avslutt økten}
translate O WoodpeckerNoSets {Ikke satt ennå: trykk Nytt sett for å starte med gåtene som følger med Scid, for å laste ned mer fra Lichess, eller for å bruke en PGN-bok.}
translate O WoodpeckerUnrated {%d av %d øvelser har ingen ! /!! karakterer: evaluer settet for å tjene disse bonusene (tidligere økter blir også gjentatt).}
translate O WoodpeckerCycleOver {Syklus %d er fullført. Hvil til %s, så starter neste syklus, med halve dagene.}
translate O WoodpeckerCycleLine {Syklus %d: %d/%d ferdig, %d dager planlagt, frist %s.}
translate O WoodpeckerQuotaLine {I dag: %d av %d øvelser.}
translate O WoodpeckerQuotaRaised {Du er litt bak: dagens mål er %d i stedet for %d.}
translate O WoodpeckerDeadlineMoved {Etter pausen flyttet fristen med %d dager til %s; det daglige målet er %d.}
translate O WoodpeckerOverStretch {Syklusen har nådd det dobbelte av den planlagte lengden: fristen forblir på %s og det daglige målet er %d.}
translate O WoodpeckerDeleteAsk {Vil du slette settet "%s" med dets database og statistikk?}
translate O WoodpeckerNewTitle {Nytt spettsett}
translate O WoodpeckerName {Navn}
translate O WoodpeckerFromLichess {Gåter fra Lichess}
translate O WoodpeckerFromPuzzles {Puslespill inkludert med Scid (graderte Lichess puslespill)}
translate O WoodpeckerAdvanced {Avansert}
translate O WoodpeckerUseLichess {Få puslespill fra Lichess i stedet for de inkluderte settene}
translate O WoodpeckerPicking {Velger gåtene...}
translate O WoodpeckerShortAsk {Bare %d av %d-oppgavene du blir bedt om er igjen på ditt nivå blant de som er inkludert i Scid.

Last ned den andre %d fra Lichess?

Nei: settet er laget med puslespillene som er funnet.}
translate O WoodpeckerNoPuzzles {Ingen puslespill er igjen for dette nivået, temaet og siden.}
translate O WoodpeckerCount {Øvelser}
translate O WoodpeckerDifficulty {Vanskelighet}
translate O WoodpeckerTheme {Tema}
translate O WoodpeckerThemeMix {Blandet (anbefalt)}
translate O WoodpeckerColor {Side}
translate O WoodpeckerColor_both {Både}
translate O WoodpeckerColor_white {Hvit}
translate O WoodpeckerColor_black {Svart}
translate O WoodpeckerToken {Lichess token}
translate O WoodpeckerFromFile {PGN- eller Scid-database (f.eks. en bok)}
translate O WoodpeckerFileHelp {Hvert spill som starter fra en oppsettposisjon blir en øvelse: hovedlinjen er løsningen, variasjoner ignoreres. Forfatterens! og!! holdes.}
translate O WoodpeckerDays1 {Første syklus (dager)}
translate O WoodpeckerRestDays {Hvile mellom sykluser (dager)}
translate O WoodpeckerDaysHelp {Hver senere syklus får halvparten av dagene av den forrige: Målet er å halvere løsningstiden hver syklus.}
translate O WoodpeckerLoad {Omtrent %d treninger om dagen i %d dager.}
translate O WoodpeckerLoadOneDay {Alle %d øvelser på én dag.}
translate O WoodpeckerLoadLeft {Omtrent %d treninger om dagen i de %d dagene som er igjen.}
translate O WoodpeckerCircle {Indre sirkel...}
translate O WoodpeckerCircleTitle {Indre sirkel}
translate O WoodpeckerCircleIntro {Ikke nok tid til hele settet? Behold bare de første øvelsene: de blir din syklus, for å gjenta så ofte du vil, med vanlige hviledager og statistikk. Ingenting slettes: de andre øvelsene venter til du bestemmer deg for hva du skal gjøre med dem.}
translate O WoodpeckerCircleSize {Øvelser i sirkelen}
translate O WoodpeckerCircleOf {av %d}
translate O WoodpeckerCircleDaysLeft {Dager igjen i syklus %d}
translate O WoodpeckerCircleDaysNext {Dager for syklus %d}
translate O WoodpeckerCircleRest {De andre %d øvelsene:}
translate O WoodpeckerCircleKeep {Hold dem låst i dette settet}
translate O WoodpeckerCircleMove {Flytt dem til et nytt sett nå}
translate O WoodpeckerCircleGive {Gi dem tilbake til de inkluderte gåtene}
translate O WoodpeckerCircleKeepHelp {Anbefalt. De blir i settet med sine ! og!! og blir utelatt fra syklusene. Åpne dem senere med Indre sirkel...: de kommer så etter sirkelen.}
translate O WoodpeckerCircleMoveHelp {De blir et sett for seg selv, trent etter sin egen timeplan; dette settet holder bare sirkelen.}
translate O WoodpeckerCircleGiveHelp {De forlater dette settet for godt, og et nytt sett kan tegne dem igjen. Statistikken din over dem forblir.}
translate O WoodpeckerCircleOpenNow {Denne syklusen avslutter sirkelen, og fortsetter deretter med de %d åpnede øvelsene. Hver senere syklus holder den rekkefølgen: sirkelen først, så de andre.}
translate O WoodpeckerCircleOpenNext {Fra syklus %d har hver syklus alle %d øvelser: sirkelen først, deretter de åpnede.}
translate O WoodpeckerCircleNewName {Navnet på det nye settet}
translate O WoodpeckerCircleStart {Start sirkelen}
translate O WoodpeckerCircleState {Dette settet trener en indre sirkel: de første %d øvelsene. De andre %d er låst. Hva skal skje med dem?}
translate O WoodpeckerCircleOpenHere {Åpne dem i dette settet, etter sirkelen}
translate O WoodpeckerCircleOpenMove {Flytt dem til et nytt sett}
translate O WoodpeckerCircleOpenGive {Gi dem tilbake til de inkluderte gåtene}
translate O WoodpeckerCircleOpen {Åpne}
translate O WoodpeckerCircleGiveAsk {Gi %d øvelser tilbake til de inkluderte gåtene? De forlater dette settet for godt (statistikken din forblir), og et nytt sett kan trekke dem igjen.}
translate O WoodpeckerCirclePart {%s, del 2}
translate O WoodpeckerCircleNote {Indre sirkel: du trener de første %d øvelsene; %d flere er låst (indre sirkel... for å åpne dem).}
translate O WoodpeckerCircleNone {Denne syklusen har for få øvelser for en indre sirkel.}
translate O WoodpeckerCircleMoved {%d øvelser flyttet til det nye settet "%s".}
translate O WoodpeckerDanger {Faresone}
translate O WoodpeckerReset {Tilbakestill statistikk...}
translate O WoodpeckerResetTitle {Tilbakestill statistikk}
translate O WoodpeckerResetAsk {Starte "%s" igjen fra syklus 1, som om den var ny?

Statistikken din så langt (%d spilte øvelser) er arkivert i settets mappe, ikke slettet: "Gjenopprett statistikk" bringer dem tilbake. Øvelsene og deres ! og!! bli som de er. En indre sirkel fjernes, så syklusen er hele settet igjen.}
translate O WoodpeckerResetDo {Tilbakestill}
translate O WoodpeckerRestore {Gjenopprett statistikk for %s...}
translate O WoodpeckerRestoreAsk {Vil du bringe tilbake statistikken som er lagt til side for %s?}
translate O WoodpeckerRestoreSwap {De gjeldende (%d øvelsene som spilles) legges til side på plass, slik at du kan bytte tilbake.}
translate O WoodpeckerCreate {Skape}
translate O WoodpeckerBadNumber {Ikke et gyldig nummer: %s}
translate O WoodpeckerNoDifficulty {Velg minst én vanskelighetsgrad og et antall øvelser.}
translate O WoodpeckerDownloading {Laster ned puslespill fra Lichess...}
translate O WoodpeckerBuilding {Bygger settets database...}
translate O WoodpeckerCreateFailed {Settet kunne ikke opprettes:
%s}
translate O WoodpeckerCreated {Sett opprettet: %d øvelser.}
translate O WoodpeckerFewer {Lichess ga %d av %d oppgaver som ble bedt om.}
translate O WoodpeckerNoFile {Kan ikke lese %s}
translate O WoodpeckerSkipped {%d spill ble hoppet over (ingen oppsettposisjon, eller ingen trekk).}
translate O WoodpeckerMarksIncluded {Nøkkelen beveger seg! og!! er allerede merket, så du kan starte. Du kan fortsatt vurdere settet med din egen motor fra menyen.}
translate O WoodpeckerEvalRecommended {Vurdere det nå med anmeldelsen? Anbefales på det sterkeste: det markerer nøkkelbevegelsene! og !!, som tjener bonuspoeng. Det tar omtrent ett sekund per øvelse og kan også gjøres senere.}
translate O WoodpeckerLevel_easiest {Enkleste}
translate O WoodpeckerLevel_easier {Enklere}
translate O WoodpeckerLevel_normal {Normal}
translate O WoodpeckerLevel_harder {Hardere}
translate O WoodpeckerLevel_hardest {Hardest}
translate O WoodpeckerEvalBusy {En evaluering pågår allerede.}
translate O WoodpeckerSomeAnnotated {Merknader er allerede til stede på %d av %d øvelser. Fullføre de andre med anmeldelsen, eller overskrive alt med anmeldelsen?}
translate O WoodpeckerComplete {Komplett med anmeldelsen}
translate O WoodpeckerOverwrite {Overskriv med anmeldelsen}
translate O WoodpeckerAllAnnotated {Alle %d øvelsene er allerede kommentert, så gjennomgangen er valgfri. Overskrive forfatterens karakterer med anmeldelsens?}
translate O WoodpeckerKeep {Behold merknadene}
translate O WoodpeckerEvaluating {Evaluerer settet...}
translate O WoodpeckerEvalPhase_deep {Gjennomgang: søker etter løsningene}
translate O WoodpeckerEvalPhase_shallow {Gjennomgang: hvilke trekk er åpenbare}
translate O WoodpeckerEvalPhase_write {Å skrive merkene}
translate O WoodpeckerEvalDone {Evaluering utført: %d øvelser; %d trekk merket ! og %d merket !!, av %d trekk for å finne.}
translate O WoodpeckerNoEngine {Ingen UCI-motor er konfigurert (Verktøy > Motorer).}
translate O WoodpeckerEvalAsk {Evaluer %d øvelser med denne motoren:}
translate O WoodpeckerOtherMode {En annen trening eller et spill er å bruke brettet.}
translate O WoodpeckerDatabaseBusy {Settets database kan ikke leses mens et annet spill eller trening bruker brettet. Fullfør det, og prøv på nytt.}
translate O WoodpeckerDatabaseUnsaved {Settets database har ulagrede endringer. Lagre eller kast dem før du fortsetter.}
translate O WoodpeckerNoSlot {Ingen ledig databaseplass for økten: lukk en database og prøv igjen.
(%s)}
translate O WoodpeckerRestAsk {Hviledagene slutter på %s. Starte syklusen %d uansett?}
translate O WoodpeckerUnratedShort {%d øvelser blir ikke evaluert: der er det bare linjen som teller.}
translate O WoodpeckerRes1 {løst}
translate O WoodpeckerRes2 {mislyktes}
translate O WoodpeckerPaceHead {Gjennomsnittlig}
translate O WoodpeckerPacePer {per øvelse}
translate O WoodpeckerPaceTarget {mål %s s}
translate O WoodpeckerCardStreak {Streke}
translate O WoodpeckerCardPoints {Poeng}
translate O WoodpeckerCardDeadline {Frist}
translate O WoodpeckerStreakSub {rent på rekke og rad}
translate O WoodpeckerPointsSub {av det mulige}
translate O WoodpeckerDaysLeft {dager igjen}
translate O WoodpeckerExercise {Øvelse %d av %d}
translate O WoodpeckerWhiteToMove {Hvit å flytte}
translate O WoodpeckerBlackToMove {Svart å bevege seg}
translate O WoodpeckerYourMove {Ditt trekk.}
translate O WoodpeckerSolved {Løst!}
translate O WoodpeckerFailed {Mislyktes.}
translate O WoodpeckerPoints {+%s / %s}
translate O WoodpeckerNoMarks {(ikke evaluert: nei! / !! bonus ennå)}
translate O WoodpeckerQuotaDone {Dagens mål nådd! Fortsett, eller avslutt økten.}
translate O WoodpeckerSolutionShown {Gå gjennom løsningen på tavlen eller på kortet, og trykk deretter på Enter.}
translate O WoodpeckerPaused {Pause.}
translate O WoodpeckerAutoPaused {Pause: ingen bevegelse på to minutter. Tiden borte teller ikke.}
translate O WoodpeckerSessionOver {Økt over}
translate O WoodpeckerCycleComplete {Syklus %d fullført!}
translate O WoodpeckerSumDate {Dato}
translate O WoodpeckerSumDuration {Varighet}
translate O WoodpeckerSumExercises {Øvelser gjennomført}
translate O WoodpeckerSumPoints {%s av %s poeng}
translate O WoodpeckerSumAvg {Gjennomsnitt per øvelse}
translate O WoodpeckerSumQuota {Dagens mål}
translate O WoodpeckerSumCompare {Mot forrige syklus: %d raskere, %d tregere, %d feil fikset, %d nye feil.}
translate O WoodpeckerSumReview {For å se gjennom: øvelser %s}
translate O WoodpeckerCyclesTitle {Sykluser}
translate O WoodpeckerSessionsTitle {Økter}
translate O WoodpeckerStatsNote {Poeng bruker karakterene for evaluering %d. Tidligere økter scores på nytt med de samme karakterene, så sykluser sammenlignes ganske.}
translate O WoodpeckerNoData {Ingen syklus ennå}
translate O WoodpeckerChartLegend {søyler: løse tid stiplet: mål (forrige syklus halvert)}
translate O WoodpeckerTagline {Løs det samme settet igjen og igjen, raskere hver gang.}
translate O WoodpeckerExit {Gå ut av økten}
translate O WoodpeckerMore {Flere øvelser}
translate O WoodpeckerToday {I dag}
translate O WoodpeckerCycleShort {Syklus %d}
translate O WoodpeckerDaysPlanned {%d dager planlagt}
translate O WoodpeckerExercisesShort {øvelser}
translate O WoodpeckerDeadline {frist %s}
translate O WoodpeckerHidden {Løsningen vises her.}
translate O WoodpeckerSumCycle {Syklus}
translate O WoodpeckerTokenSave {Lagre og sjekk}
translate O WoodpeckerTokenCreate {Lag et token (omfangspuslespill:les)}
translate O WoodpeckerTokenOk {✓ Token fungerer: %s.}
translate O WoodpeckerTokenRating {Puslespillvurdering %s.}
translate O WoodpeckerTokenNoScope {Dette tokenet mangler puslespillet: les omfang: lag et med lenken ovenfor.}
translate O WoodpeckerTokenInvalid {Lichess kjenner ikke til dette tokenet.}
translate O WoodpeckerTokenUnchecked {Tokenet kunne ikke kontrolleres (ingen tilkobling?). Den skal brukes som den er.}
translate O WoodpeckerTokenChecking {Sjekker tokenet...}
translate O WoodpeckerTokenMissing {Ingen token? Det fungerer også, med puslespillvurderingen angitt ovenfor (Lichess-profil, puslespill). Nedlastingen går tregere og gåter du allerede har løst på Lichess kan dukke opp; med en token er det raskere.}
translate O WoodpeckerPreset_automatic {Automatisk (enklere)}
translate O WoodpeckerPreset_standard {Standard (anbefalt)}
translate O WoodpeckerPreset_challenge {Utfordrende}
translate O WoodpeckerPreset_tough {Tøff (for det meste over ditt nivå)}
translate O WoodpeckerPreset_custom {Skikk...}
translate O WoodpeckerPresetHelp_automatic {For det meste enkle taktikker, for å se dem med en gang: bokens første mål.}
translate O WoodpeckerPresetHelp_standard {En fjerdedel lettere, de fleste rundt nivået ditt, noen få vanskeligere - andelen av bokens Lett- og Middels-seksjoner.}
translate O WoodpeckerPresetHelp_challenge {Rundt og over nivået ditt, for sterke spillere (som bokens Avansert-seksjon).}
translate O WoodpeckerPresetHelp_tough {Stort sett godt over nivået ditt, for sterke spillere som ønsker å strekke seg.}
translate O WoodpeckerPresetHelp_custom {Velg andelen av hvert Lichess nivå selv.}
translate O WoodpeckerPresetRating {Nivåene er i forhold til din Lichess puslespillvurdering (%s).}
translate O WoodpeckerPresetNoRating {Nivåene er i forhold til din Lichess puslespillvurdering.}
translate O WoodpeckerRatingAsk {Din Lichess puslespillvurdering}
translate O WoodpeckerBadRating {Skriv inn din Lichess puslespillvurdering (400-3200): den er på Lichess-profilen din, under Puslespill.}
translate O WoodpeckerPresetStated {Nivåene er i forhold til vurderingen du skrev inn (%s).}
translate O WoodpeckerDataDir {Hakkespettmetode-datamappe (tom: Scids egen)}
translate O WoodpeckerNoDataDir {Hakkespett-datamappen finnes ikke:\n%s\n\nEr stasjonen tilkoblet? Mappen er angitt i Alternativer > Ressurser.}
translate O WoodpeckerDataDirMove {%d Hakkespettsett er i den forrige datamappen:\n%s\n\nFlytte dem til den nye?\n%s\n\nNei: den nye mappen starter tom og settene blir der de er.}
translate O WoodpeckerDataDirHasSets {Den nye datamappen inneholder allerede %d sett (synkronisert fra en annen datamaskin?):\n%s\n\nScid bruker disse. Settene til forrige mappe blir i:\n%s}

# Board screenshot
menuText O ToolsScreenshot "Skjermbilde av bord" 0 \
  {Lagre gjeldende tavleposisjon som et PNG-bilde}
translate O ScreenshotTitle {Skjermbilde av bord}
translate O ScreenshotFileType {PNG-bilder}
translate O ScreenshotOverwrite {En fil med det navnet finnes allerede. Vil du overskrive det?}
translate O ScreenshotError {Skjermbildet kunne ikke lagres.}
translate O ScreenshotSaved {Skjermbilde av tavlen lagret:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText O ToolsPublishLichessStudy "Publiser gjeldende spill til Lichess Study..." 0 \
  {Publiser det nåværende spillet som et nytt kapittel i en av dine Lichess studier}
translate O LichessStudyTitle {Publiser til Lichess studie}
translate O LichessStudyToPublish {For å publisere: %s (ett kapittel per spill)}
translate O LichessStudyToken {Lichess token:}
translate O LichessStudyCreateToken {Opprett et token (omfang study:read og study:write)}
translate O LichessStudySearch {Søk studie:}
translate O LichessStudyChapterSettings {Kapittelinnstillinger}
translate O LichessStudyOrientation {Orientering:}
translate O LichessStudyOrientationAuto {Automatisk}
translate O LichessStudyAnalysisMode {Analysemodus:}
translate O LichessStudyModeNormal {Normal analyse}
translate O LichessStudyModeConceal {Skjul neste trekk}
translate O LichessStudyModePractice {Øv med datamaskin}
translate O LichessStudyModeGamebook {Interaktiv leksjon}
translate O LichessStudyCreateNew {Eller opprette en ny studie}
translate O LichessStudyName {Navn:}
translate O LichessStudyVisibility {Synlighet:}
translate O LichessStudyVisPrivate {Privat}
translate O LichessStudyVisUnlisted {Unotert}
translate O LichessStudyVisPublic {Offentlig}
translate O LichessStudyCreateAndPublish {Opprett og publiser}
translate O LichessStudyAddByLink {Studie du bidrar til (lenke):}
translate O LichessStudyUnnamed {Studer %s}
translate O LichessStudyAddButton {Legge til}
translate O LichessStudyReload {Last inn listen på nytt}
translate O LichessStudyPublishButton {Utgi}
translate O LichessStudyPublishGames {Publiser til Lichess studie (%s)...}
translate O LichessStudyAddedByLink {lagt til via lenke}

translate O LichessStudyNeedToken {Lim inn ditt Lichess token og trykk "Lagre".}
translate O LichessStudyLoading {Laster inn studiene dine...}
translate O LichessStudyAccountStatus {Konto %s: %s studier. Velg en og trykk "Publiser".}
translate O LichessStudyTokenInvalid {Tokenet inneholder ugyldige tegn: kopier det igjen fra Lichess.}
translate O LichessStudySaveTokenFirst {Lagre ditt Lichess token først.}
translate O LichessStudyChecking {Sjekker studien %s...}
translate O LichessStudyPickStudy {Velg en studie fra listen først.}
translate O LichessStudyAddLinkPrompt {Lim inn lenken til en studie, f.eks. https://lichess.org/study/AbCd1234}
translate O LichessStudyNameLength {Studienavnet må være på 2 til 100 tegn.}
translate O LichessStudyCreating {Oppretter studien «%s»...}
translate O LichessStudyCreateFailed {Kunne ikke opprette studien "%s": %s\n\nIngenting ble publisert.}
translate O LichessStudyDbClosed {Databasen er ikke lenger åpen.}
translate O LichessStudyTooManyGames {Du valgte %s spill, men en Lichess studie inneholder på det meste %s kapitler.}
translate O LichessStudyNoGame {Det er ikke noe spill på brettet.\n\nFor å publisere spill fra en database, velg dem i spilllisten og bruk høyreklikkmenyen.}
translate O LichessStudyNoUsername {Kan ikke lese brukernavnet fra Lichess-svaret.}
translate O LichessStudyCurlNotFound {curl ikke funnet: det er nødvendig å snakke med Lichess.}
translate O LichessStudyGameNotFound {Spill %s ikke funnet i databasen.}
translate O LichessStudyCannotRead {Kan ikke lese spillet %s: %s}

translate O LichessStudyFull {studien er full: en Lichess studie inneholder på det meste %s kapitler.}
translate O LichessStudyNoAnswer {Ikke noe svar fra Lichess: sjekk internettforbindelsen din.}
translate O LichessStudy401 {Ugyldig eller utløpt token (401).}
translate O LichessStudy403 {Tillatelse nektet (403): tokenet mangler study:read/study:write-omfanget, eller du kan ikke skrive til denne studien.}
translate O LichessStudy404 {Studien ble ikke funnet (404), eller den er privat og du er ikke medlem.}
translate O LichessStudy429 {For mange forespørsler til Lichess (429): vent et minutt og prøv igjen.}
translate O LichessStudyHttpError {Lichess (HTTP %s): %s}
translate O LichessStudyUnexpected {Uventet svar fra Lichess (HTTP %s). %s}
translate O LichessStudyNetworkError {Nettverksfeil: %s}

translate O LichessStudyOvfFree {"%s" har bare %s gratis kapitler av %s (grensen på Lichess), men du vil publisere %s spill.}
translate O LichessStudyOvfFull {"%s" er full: en Lichess studie inneholder på det meste %s kapitler.}
translate O LichessStudyOvfQuestion {%s\n\nHva vil du gjøre?}
translate O LichessStudyOvfFirst {Publiser bare de første %s spillene her (%s vil ikke bli publisert)}
translate O LichessStudyOvfSplit {Publiser de første %s spillene her og de andre %s i en ny studie}
translate O LichessStudyOvfAllNew {Publiser alle %s spill i en ny studie}
translate O LichessStudyOvfName {Nytt studienavn:}

translate O LichessStudyCancelled {Publisering avbrutt: ingenting ble publisert.}
translate O LichessStudyCheckingFree {Sjekker gratis kapitler i "%s"...}
translate O LichessStudyPublishing {Publiserer %s spill til «%s»...}
translate O LichessStudyGamesNotPublished {Spill ikke publisert fordi studien er full: %s.}
translate O LichessStudyEmptyNew {Den nye studien "%s" ble opprettet, men inneholder ingen av spillene (%s).}
translate O LichessStudyNothingPublished {Ingenting ble publisert.%s}
translate O LichessStudyReport {Opprettet %s av %s kapitler (%s).%s\n\nÅpne studien i nettleseren din?}
translate O LichessStudyReportItem {%s i «%s»}
translate O LichessStudyNoChapters {Ingen kapitler ble opprettet.%s}
translate O LichessStudyReports {Lichess rapporter: %s}

translate O About {Om}
translate O AboutConfigDir {Konfigurasjonskatalog: %s}
translate O Back {Tilbake}
translate O Apply {Bruk}
translate O Browse {Browse} ;# ***
translate O Cancel {Avbryt}
translate O Continue {Fortsette}
translate O Clear {Slett}
translate O Close {Lukk}
translate O Contents {Contents} ;# ***
translate O Defaults {Standard}
translate O InvertSearch {Inverter søk}
translate O Delete {Slett}
translate O Graph {Graf}
translate O Help {Hjelp}
translate O Hide {Gjemme}
translate O Import {Importer}
translate O Index {Innhold}
translate O LoadGame {Hent parti}
translate O PgnOpenInViewer {Åpne i PGN Viewer}
translate O MergeGame {Smelt parti}
translate O MergeVariation {Slå sammen variant}
translate O MergeVariationIn {Slå sammen Variasjon inn}
translate O MergeGames {Slå sammen spill}
translate O MergeIncludeVars {Inkluder varianter og kommentarer}
translate O MergeUpToMove {Opp for å flytte:}
translate O MergeUnsavedGame {det åpne spillet, ikke lagret ennå}
translate O MergeChooseGame {Velg spillet du vil slå sammen i listen.}
translate O MergeNothingNew {Dette spillet har allerede alle disse trekkene.}
translate O Preview {Forhåndsvis}
translate O Revert {Gjør om}
translate O Rename {Gi nytt navn}
translate O Save {Lagre}
translate O Presets {Forhåndsinnstillinger}
translate O SavePreset {Lagre forhåndsinnstilling for søk}
translate O PresetName {Forhåndsinnstilt navn:}
translate O Search {Søk}
translate O Stop {Stopp}
translate O Store {Lagre}
translate O Update {Oppdater}
translate O ChangeOrient {Vend vindu}
translate O ShowIcons {Show Icons} ;# ***
translate O None {Ingen}
translate O First {Første}
translate O Current {Gjeldende}
translate O Last {Siste}

# General messages:
translate O game {parti}
translate O games {partier}
translate O move {trekk}
translate O moves {trekk}
translate O all {alle}
translate O Yes {Ja}
translate O No {Nei}
translate O AreYouSure {Er du sikker?}
translate O Both {Begge}
translate O King {Konge}
translate O Queen {Dronning}
translate O Rook {Tårn}
translate O Bishop {Løper}
translate O Knight {Springer}
translate O Pawn {Bonde}
translate O White {Hvit}
translate O Black {Sort}
translate O Player {Spiller}
translate O Rating {Rating}
translate O RatingDiff {Ratingforskjell (Hvit - Sort)}
translate O AverageRating {Average Rating} ;# ***
translate O Event {Anledning}
translate O Site {Sted}
translate O Country {Land}
translate O IgnoreColors {Overse farger}
translate O Date {Dato}
translate O EventDate {Anledningsdato}
translate O Decade {Decade} ;# ***
translate O Year {År}
translate O Month {Måned}
translate O Months {Januar Februar Mars April Mai Juni Juli August September Oktober November Desember}
translate O Days {Søn Man Tir Ons Tor Fre Lør}
translate O YearToToday {År til i dag}
translate O YearToTodayTooltip {Sett dato fra 1 år tilbake til i dag}
translate O Result {Utfall}
translate O Round {Runde}
translate O Length {Lengde}
translate O ECOCode {ECO-kode}
translate O ECO {ECO}
translate O Deleted {Slettet}
translate O SearchResults {Søk i resultater}
translate O OpeningTheDatabase {Åpningsdatabase}
translate O Database {Database}
translate O MenuDatabaseSlot {Base %d: %s}
translate O MenuImportIntoSlot {inn i %d: %s}
translate O Filter {Filter}
translate O noGames {ingen partier}
translate O allGames {alle partier}
translate O empty {tom}
translate O clipbase {utklippsbase}
translate O score {poeng}
translate O StartPos {Utgangsstilling}
translate O Total {Sammenlagt}
translate O readonly {skrivebeskyttet}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate O DbDlBusy {En spillsamling importeres allerede. Vennligst vent til den er ferdig.}
translate O DbDlTarget {Legg inn spillene:}
translate O DbDlNewBase {En ny database}
translate O DbDlNoDuplicates {Spill som en åpen database allerede har (samme spillere, dato, resultat og trekk) hoppes over, så import på nytt senere legger bare til de nye spillene.}
translate O DbDlNewBaseTitle {Gi den nye databasen et navn}
translate O DbDlBaseOpen {Databasen %s er åpen. Lukk den, eller velg et annet navn.}
translate O DbDlConfirm {%d filer, %s i alt, vil bli lastet ned og pakket ut. Utpakket trenger spillene flere ganger så mye ledig diskplass mens de importeres. Fortsette?}
translate O DbDlDownloading {Laster ned %s: %s av %s}
translate O DbDlDownloadingNoSize {Laster ned %s: %s}
translate O DbDlUnpacking {Pakker ut %s...}
translate O DbDlFailed {%s kunne ikke lastes ned:
%s}
translate O DbDlUnreachable {Serveren kunne ikke nås, eller den har ikke lenger filen.}
translate O DbDlIncomplete {Nedlastingen stoppet før hele filen hadde kommet.}
translate O DbDlNoDownloader {Nedlasting trenger curl, eller Tcl tls-pakken.}
translate O DbDlNo7z {Utpakking av en .7z-fil trenger 7-Zip (7zz, 7z eller 7za) eller bsdtar. Installer en av dem, eller pakk ut filen selv og velg .pgn- eller .si5-filen i den.}
translate O DbDlUnpackFailed {%s kunne ikke pakkes ut:
%s}
translate O DbDlNoGames {Ingen PGN-fil eller Scid-database ble funnet i %s.}
translate O DbDlNeedPgn {Denne filen er en Scid-database, som bare kan bli en ny database. For å legge til spill i en åpen database, last ned en av PGN-filene i stedet.}
translate O DbDlExists {%s eksisterer allerede. Velg et annet navn for den nye databasen.}
translate O DbDlLumbraBrowser {Lumbras Gigabase kan kun lastes ned fra nettsiden, som nå åpnes i nettleseren din.}
translate O DbDlLumbraNew {For en ny database, last ned "Lumbra's Gigabase OTB, si5 - Scid 5.0" (eller "Online"), eller en av PGN-filene.}
translate O DbDlLumbraUpdate {For å oppdatere databasen, last ned en PGN-fil som "OTB delvis %d". Spill databasen allerede har hoppes over.}
translate O DbDlLumbraThenChoose {Når nedlastingen er fullført, velger du den nedlastede filen.}
translate O DbDlLumbraWaiting {Klikk OK når nedlastingen er fullført, og velg deretter den nedlastede filen.}
translate O DbDlLumbraFiles {Lumbras Gigabase-filer}
translate O DbDlChooseFile {Velg den nedlastede Lumbras Gigabase-fil}
translate O DbImportTwicLatest {Importer TWIC (siste)}
translate O DbImportTwicCurrentYear {Importer TWIC (gjeldende år)}
translate O DbImportTwicAll {Importer TWIC (alle problemer)}
translate O DbDlTwicChecking {Sjekker siste TWIC-problem...}
translate O DbDlTwicProgress {Laster ned TWIC #%d (%d av %d)...}
translate O DbDlTwicUnpacking {Utpakking og sammenslåing av TWIC #%d (%d av %d)...}
translate O DbDlTwicMissing {%d av %d TWIC-problemer kunne ikke lastes ned:
%s

Vil du importere problemene som ble lastet ned?}

# Import games (skip duplicates):
translate O ImportInto {Importer til:}
translate O ImportStripComments {Fjern kommentarer fra importerte spill}
translate O Clipbase {Klippbase}
translate O NoWritableDatabases {Det er ingen skrivbare databaser åpne. Vennligst åpne eller opprett en database først.}
translate O Imported {Importert}
translate O Updated {Oppdatert}
translate O Into {inn i}
translate O Skipped {Hoppet over}
translate O DuplicateGame {duplikatspill}
translate O DuplicateGames {dupliserte spill}
translate O PgnErrorsWarnings {PGN-feil/advarsler:}
translate O NoPgnErrorsWarnings {uten PGN-feil eller advarsler.}
translate O NoPgnGameFound {Teksten som skal limes inn inneholder ingen PGN-spill.}
translate O AddGamesConfirm {Vil du legge til %1$d spill i databasen "%2$s"?}
translate O NoGameSelected {Ingen spill er valgt i listen}
translate O GameCopied {Spillet er kopiert til utklippstavlen}
translate O GamesCopied {%d spill kopiert til utklippstavlen}
translate O GamePasted {Spill limt inn fra utklippstavlen}
translate O GamesPasted {%d spill limt inn fra utklippstavlen}

# Standard error messages:
translate O ErrNotOpen {This is not an open database.} ;# ***
translate O ErrReadOnly {This database is read-only; it cannot be altered.} ;# ***
translate O ErrSearchInterrupted {Search was interrupted; results are incomplete.} ;# ***
translate O ErrNoClockComments {Ingen [%clk] klokkekommentarer ble funnet i dette spillet.    Legg til klokketider via kommentarvinduet (Ctrl+E) for å bruke denne funksjonen.}
translate O WebInterfaceMissing {Nettgrensesnittet (scid-web) er ikke en del av denne installasjonen. Den følger med utgivelsespakkene etter versjon 5.1.4.88.}
translate O WebInterfaceFailed {Nettgrensesnittet kunne ikke starte:}
translate O WebInterfaceOpenBases {Databaser åpnes i scidCommunity åpne skrivebeskyttet i nettgrensesnittet. For å lagre spill fra nettleseren, lukk databasen her først.\n\nEn database som er åpnet i nettleseren kan ikke åpnes her før nettgrensesnittet stopper.}
translate O WebInterfaceOpenBasesWin {Databaser åpne i scidCommunity kan ikke åpnes i webgrensesnittet. For å bruke en i nettleseren, lukk den her først.\n\nEn database som er åpnet i nettleseren kan ikke åpnes her før nettgrensesnittet stopper.}
translate O ErrFileInUse {Feil: filen er allerede i bruk. Lukk alle andre programmer som bruker denne databasen.}

# Drag and drop
translate O DndCannotOpenUri {Kan ikke åpne URI}
translate O DndInvalidUri {Ugyldig URI}
translate O DndUriRejected {URI avvist}
translate O DndUriRejectedDetail {Scid-databaser (.si5, .si4, .si3) eller PGN/EPD-filer.}
translate O DndEmptyUriList {Ingen filer funnet i sluppet URI-liste}
translate O DndOwnerDidntRespond {Slipp mislyktes: utvalgseieren svarte ikke}




# Game information:
translate O twin {duplikat}
translate O deleted {slettet}
translate O comment {kommentar}
translate O hidden {skjult}
translate O LastMove {Siste trekk}
translate O NextMove {Neste}
translate O GameStart {Begynnelse på parti}
translate O LineStart {Begynnelse på linje}
translate O GameEnd {Slutt på parti}
translate O LineEnd {Slutt på linje}

# Player information:
translate O PInfoAll {Resultater for <b>alle</b> partier}
translate O PInfoFilter {Resultater for partier i <b>filteret</b>}
translate O PInfoAgainst {Resultater mot}
translate O PInfoMostWhite {Hyppigste åpning som hvit}
translate O PInfoMostBlack {Hyppigste åpning som sort}
translate O PInfoRating {Historisk rating}
translate O PInfoBio {Biografi}
translate O PInfoEditInfo {Rediger informasjon}
translate O PInfoEloFile {Fil}

# Tablebase information:
translate O Draw {Uavgjort}
translate O with {med}
translate O only {kun}
translate O lose {taper} ;# tap?
translate O loses {taper}

# Tip of the day:
translate O Tip {Tips}
translate O TipAtStartup {Tips ved oppstart}
translate O TipConvertPGN {Du kan få bedre ytelse ved å konvertere PGN-filer}

# Tree window menus:
menuText O TreeFile "Fil" 0
menuText O TreeFileFillWithBase "Fyll cachen med base" 0 {Fyll cache-filen med alle spillene i gjeldende base}
menuText O TreeFileFillWithGame "Fyll cachen med spill" 0 {Fyll cache-filen med gjeldende spill i gjeldende base}
menuText O TreeFileSetCacheSize "Bufferstørrelse" 0 {Angi cache-størrelsen}
menuText O TreeFileCacheInfo "Bufferinformasjon" 0 {Få informasjon om cachebruk}
menuText O TreeFileSave "Lagre hurtigbuffer" 0 {Lagrer hurtigbufferfilen (.stc)}
menuText O TreeFileFill "Fyll hurtigbuffer" 0 \
  {Fyller hurtigbufferet med de hyppigste åpningsstillingene}
menuText O TreeFileBest "Idealparti" 0 {Show the best tree games list}
menuText O TreeFileGraph "Grafikk" 0 {Vis grafen for denne grenen av treet}
menuText O TreeFileCopy "Kopier treet til utklippstavlen" 0 \
  {Kopier statistikken for treet til utklippstavlen}
menuText O TreeFileClose "Lukk trevindu" 0 {Lukker trevinduet}
menuText O TreeMask "Maske" 0
menuText O TreeMaskNew "Ny" 0 {Ny maske}
menuText O TreeMaskOpen "Åpne" 0 {Åpen maske}
menuText O TreeMaskOpenRecent "Åpne nylig" 0 {Åpne nylig maske}
menuText O TreeMaskSave "Spare" 0 {Lagre maske}
menuText O TreeMaskClose "Lukke" 0 {Lukk maske}
menuText O TreeMaskFillWithGame "Fyll med spill" 0 {Fyll masken med vilt}
menuText O TreeMaskFillWithBase "Fyll med base" 0 {Fyll maske med alle spillene i basen}
menuText O TreeMaskInfo "Info" 0 {Vis statistikk for gjeldende maske}
menuText O TreeMaskDisplay "Vis maskekart" 0 {Vis maskedata i et treskjema}
menuText O TreeMaskSearch "Søk" 0 {Søk i gjeldende maske}
menuText O TreeSort "Sorter" 0
menuText O TreeSortAlpha "Alfabetisk" 0
menuText O TreeSortECO "ECO-kode" 0
menuText O TreeSortFreq "Hyppighet" 0
menuText O TreeSortScore "Poeng" 0
menuText O TreeOpt "Innstillinger" 0
menuText O TreeOptSlowmode "sakte modus" 0 {Sakte modus for oppdateringer (høy nøyaktighet)}
menuText O TreeOptFastmode "Rask modus" 0 {Rask modus for oppdateringer (ingen flytting-transponering)}
menuText O TreeOptFastAndSlowmode "Rask og sakte modus" 0 {Rask modus og deretter sakte modus for oppdateringer}
menuText O TreeOptStartStop "Automatisk forfriskende" 0 {Slår på automatisk oppdatering av trevinduet}
menuText O TreeOptLock "Lås" 0 {Låser treet til nåværende database}
menuText O TreeOptAutoLoadMask "Last inn siste maske automatisk" 0 \
  {Åpne den sist brukte masken automatisk når et trevindu åpnes}
menuText O TreeOptTraining "Trening" 0 {Slår av/på treningsmodus}
menuText O TreeOptDepth "Flytte dybde" 0 {Antall halve trekk som skal vises i treet (1-4)}
menuText O TreeOptAutosave "Autolagre hurtigbuffer" 0 \
  {Autolagrer hurtigbufferet når vinduet lukkes}
menuText O TreeHelp "Hjelp" 0
menuText O TreeHelpTree "Tre hjelp" 0
menuText O TreeHelpIndex "Innholdsfortegnelse" 0
menuText O TreeFindGames "Finn partier med kommentar" 0 {Bygg listen over partier der dette trekket ble spilt med en kommentar}
translate O SaveCache {Lagre hurtigbuffer}
translate O Training {Trening}
translate O PlayFromHere {Spill herfra}
translate O PlayFromHereHelp {Motoren svarer når enten tids- eller dybdegrensen nås først. Null betyr ingen grense for det feltet.}
translate O PlayFromHereLimit {Still inn tids- og dybdegrense}
translate O PlayFromHereBusy {Fullfør gjeldende anmeldelse eller Fullfør spillet først.}
translate O TreeTrainingEndOfLine {Enden av linjen nådd.}
translate O TreeTrainingMoveNotInBase {Dette trekket er ikke i databasen.}
translate O LockTree {Lås}
translate O TreeDepth {Tredybde (halve bevegelser):}
translate O TreeLocked {låst}
translate O TreeTimingSearch {søk}
translate O TreeTimingStats {statistikk}
translate O TreeBest {Beste}
translate O TreeBestGames {Idealtrepartier}
translate O TreeFindAnyAnn {enhver kommentar}
translate O TreeFindStalePos {Den gjeldende stillingen samsvarer ikke lenger med den kommenterte trestillingen.\nGå tilbake til den og prøv igjen.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate O TreeTitleRow \
{Move                          ECO       Frequency    Score  AvElo Perf avLen AvYear %Draws     %Vinne} ;# ***
translate O TreeTotal {SAMMENLAGT}
translate O TreeWindowTitle {Tre}
translate O DoYouWantToSaveFirst {Vil du spare først}
translate O AddToMask {Legg til maske}
translate O RemoveFromMask {Fjern fra masken}
translate O AddThisMoveToMask {Legg til dette trekket til Mask}
translate O SearchMask {Søk i Mask}
translate O DisplayMask {Vis maske}
translate O Nag {Nag kode}
translate O Marker {Markør}
translate O Include {Inkludere}
translate O Exclude {Utelukke}
translate O MainLine {Hovedlinje}
translate O Bookmark {Bokmerke}
translate O NewLine {Ny linje}
translate O ToBeVerified {Skal verifiseres}
translate O ToTrain {Å trene}
translate O Dubious {Tvilsomt}
translate O ToRemove {For å fjerne}
translate O NoMarker {Ingen markør}
translate O ColorMarker {Farge}
translate O WhiteMark {Hvit}
translate O GreenMark {Grønn}
translate O YellowMark {Gul}
translate O BlueMark {Blå}
translate O RedMark {Rød}
translate O CommentMove {Kommentar flytte}
translate O CommentPosition {Kommentarposisjon}
translate O AddMoveToMaskFirst {Legg først trekk til masken}
translate O OpenAMaskFileFirst {Åpne en maskefil først}
translate O Positions {Stillinger}
translate O Moves {Beveger seg}

# Finder window:
menuText O FinderFile "Fil" 0
menuText O FinderFileSubdirs "Let i underkataloger" 0
menuText O FinderFileClose "Lukk søkevindu" 0
menuText O FinderSort "Sorter" 0
menuText O FinderSortType "Type" 0
menuText O FinderSortSize "Størrelse" 0
menuText O FinderSortMod "Endret" 0
menuText O FinderSortName "Navn" 0
menuText O FinderSortPath "Sti" 0
menuText O FinderTypes "Typer" 0
menuText O FinderTypesScid "Scid-databaser" 0
menuText O FinderTypesOld "Scid-databaser i gammelt format" 0
menuText O FinderTypesPGN "PGN-filer" 0
menuText O FinderTypesEPD "EPD-filer" 0
menuText O FinderTypesRep "Repertoire-filer" 0
menuText O FinderHelp "Hjelp" 0
menuText O FinderHelpFinder "Søkehjelp" 0
menuText O FinderHelpIndex "Innholdsfortegnelse" 0
translate O FileFinder {Søkeverktøy}
translate O FinderDir {Katalog}
translate O FinderDirs {Kataloger}
translate O FinderFiles {Filer}
translate O FinderUpDir {opp}
translate O FinderCtxOpen {Åpne}
translate O FinderCtxBackup {Sikkerhetskopiering}
translate O FinderCtxCopy {Kopiere}
translate O FinderCtxMove {Flytte}
translate O FinderCtxDelete {Slett}

# Player finder:
menuText O PListFile "Fil" 0
menuText O PListFileUpdate "Oppdater" 0
menuText O PListFileClose "Close Player Finder" 0 ;# ***
menuText O PListSort "Sorter" 0
menuText O PListSortName "Name" 0 ;# ***
menuText O PListSortElo "Elo" 0
menuText O PListSortGames "Partier" 0
menuText O PListSortOldest "Oldest" 0 ;# ***
menuText O PListSortNewest "Newest" 0 ;# ***

# Tournament finder:
menuText O TmtFile "Fil" 0
menuText O TmtFileUpdate "Oppdater" 0
menuText O TmtFileClose "Lukk turneringssøker" 0
menuText O TmtSort "Sorter" 0
menuText O TmtSortDate "Dato" 0
menuText O TmtSortPlayers "Players" 0
menuText O TmtSortGames "Partier" 0
menuText O TmtSortElo "Elo" 0
menuText O TmtSortSite "Sted" 0
menuText O TmtSortEvent "Anledning" 1
menuText O TmtSortWinner "Vinner" 0
translate O TmtLimit "Listegrense"
translate O TmtMeanElo "Laveste middel-ELO"
translate O TmtNone "Ingen passende turneringer funnet."

# Graph windows:
menuText O GraphFile "Fil" 0
menuText O GraphFileColor "Lagre som farget PostScript..." 0
menuText O GraphFileGrey "Lagre som gråtonet PostScript..." 0
menuText O GraphFileClose "Lukk vindu" 0
menuText O GraphOptions "Innstillinger" 0
menuText O GraphOptionsWhite "Hvit" 0
menuText O GraphOptionsBlack "Sort" 0
menuText O GraphOptionsBoth "Begge" 0
menuText O GraphOptionsPInfo "Spiller Info spiller" 0
menuText O GraphOptionsEloFile "Elo fra vurderingsfil" 0
menuText O GraphOptionsEloDB "Elo fra databasen" 0
translate O GraphFilterTitle "Filtergraf: hyppighet per 1000 partier"
translate O GraphAbsFilterTitle "Filter Graph: frekvens av spillene"
translate O GraphWinPctTitle "Filtergraf: vinn % (1-0 og 0-1) ved nåværende posisjon etter år"
translate O ConfigureFilter {Konfigurer X-akser for år, vurdering og trekk}
translate O FilterEstimate "Beregne"
translate O TitleFilterGraph "scidCommunity: Filter Graph"
translate O WinPct "Vinn %"
translate O GraphLine "Linjediagram"
translate O GraphBar "Søylediagram"
translate O GraphPopup "Popup-tavle"
translate O PgnVarClose {Lukk alle varianter}
translate O PgnVarOpen {Åpne alle varianter}
translate O PgnEvaluate {Evaluere}
translate O PgnSaveEval {Lagre evaluering}
translate O PgnOptShort "Kort (3-linjers) topptekst"
translate O PgnOptSymbols "Symbolske merknader"
translate O PgnOptIndentC "Innrykk kommentarer"
translate O PgnOptIndentV "Innrykkvarianter"
translate O PgnOptColumn "Kolonnestil (ett trekk per linje)"
translate O PgnOptSpace "Mellomrom etter flyttetall"
translate O PgnOptStripMarks "Fjern fargede ruter/pilkoder"
translate O PgnOptBoldMainLine "Bruk fet tekst for hovedlinjebevegelser"
translate O PgnOptCenter "Senter gjeldende trekk"

# Analysis window:
translate O AddAllVariations {Legg til alle varianter}
translate O AddMove {Legg til trekk}
translate O RemoveMove {Fjern Move}
translate O Annotate {Annoter}
translate O FinishGame {Fullfør spillet}
translate O StartEngine {Start motoren}
translate O LockEngine {Lås motoren til gjeldende posisjon}
translate O AnalysisCommand {Analysekommando}
translate O PreviousChoices {Tidligere valg}
translate O AnnotateTime {Tid mellom trekk i sekunder}
translate O AnnotateAll {For trekk av begge sider}
translate O AnnotateWhite {Kun for hvite trekk}
translate O AnnotateBlack {Kun for sorte trekk}
translate O AnnotateBlundersOnlyScoreChange {Analyse rapporterer feil, med poengsendringer fra/til:}
translate O LowPriority {Low CPU priority} ;# ***
translate O ConfigureInformant {Informant}
translate O Informant!? {Interessant trekk}
translate O Informant? {Dårlig trekk}
translate O Informant?? {Bommert}
translate O Informant?! {Tvilsomt trekk}
translate O Informant+= {Hvit har en liten fordel}
translate O Informant+/- {Hvit har en moderat fordel}
translate O Informant+- {Hvit har en avgjørende fordel}
translate O Informant+-- {Hvit har en knusende fordel}
translate O AnalysisAutoCommentTooltip {Generer AI-kommentarer for hele spillet}
translate O MoveLabelBest {Best}
translate O MoveLabelExcellent {Utmerket}
translate O MoveLabelGood {God}
translate O MoveLabelInaccuracy {Unøyaktighet}
translate O MoveLabelMistake {Feil}
translate O MoveLabelBlunder {Grov feil}
translate O MoveLabelBrilliant {Strålende}
translate O MoveLabelGreat {Fremragende}
translate O MoveLabelMiss {Tapt sjanse}
translate O MoveLabelForced {Tvunget}
translate O MoveLabelBook {Teori}
translate O GameComment {Spillkommentar}
translate O GameCommentTooltip {Skann spillet for kommenterte trekk og generer AI-sammendrag}
translate O ReviewGameButton {Vurder partiet}
translate O ReviewGameButtonTooltip {Vurder hvert trekk i gjeldende linje og sett en merkelapp}
translate O ReviewMoveButton {Trekkkommentar}
translate O ReviewMoveButtonTooltip {Vurder trekket som ble spilt herfra og skriv det inn}
translate O ReviewSettings {Innstillinger for vurdering}
translate O ReviewSettingsTooltip {Configure the review settings}
translate O ToolsWhatThreat {Hva truer?}
translate O ToolsWhatThreatTooltip {Spør motoren hva siden i trekket truer}
translate O WhatThreatRunning {En trusselanalyse pågår allerede.}
translate O WhatThreatNoEngine {Ingen motor er satt opp. Velg en i Verktøy -> Motorliste, eller åpne først et motorvindu.}
translate O WhatThreatNoPosition {Det er ingen stilling å se på.}
translate O WhatThreatNoMove {Det er ikke noe trekk å kommentere her. Gå først til et trekk i partiet.}
translate O WhatThreatFailed {Trusselanalysen kunne ikke kjøres: %s}
translate O WhatThreatNothingForcing {%s har ingenting tvingende her: ingen trekk vinner materiale eller gir sjakk.}
translate O ReviewVerifier {Verifiseringsmotor}
translate O ReviewVerifierOff {Av (ingen verifisering)}
translate O ReviewVarLines {Varianter som skal skrives}
translate O ReviewVarCp {Variantmargin (cp)}
translate O ReviewReplaceMarks {Bytt ut motstridende karakterer og vurderinger}
translate O ReviewLabelsTab {Etiketter}
translate O ReviewLabelsIntro {Disse velger hvilke ord anmeldelsen skriver inn i spillets trekkkommentarer (spillanmeldelse, batch-kommentar og flyttkommentar); [%eval …] skrives alltid; tavlemerkene endres ikke av disse boksene.}
translate O ReviewLabelDescBest {topptrekket, motorens førstevalg}
translate O ReviewLabelDescExcellent {en kupong, mindre enn 2 % vinnersjanse tapt}
translate O ReviewLabelDescGood {en slip, 2–5 % vinnersjanse tapt}
translate O ReviewLabelDescInaccuracy {en feil, 5–10 % vinnersjanse tapt}
translate O ReviewLabelDescMistake {en feil, 10–20 % vinnersjanse tapt}
translate O ReviewLabelDescBlunder {en feil, 20 % eller mer vinnersjanse tapt}
translate O ReviewLabelDescBrilliant {et forsvarlig offer, topptrekket og ikke allerede å vinne}
translate O ReviewLabelDescGreat {det eneste trekket, holder spillet eller redder en tapt posisjon}
translate O ReviewLabelDescMiss {en vinnende fordel kastet bort}
translate O ReviewLabelDescForced {det eneste lovlige trekket, ingen andre trekk kan spilles}
translate O ReviewLabelDescBook {et boktrekk, følger åpningsboken}
translate O ReviewMoveWait {Vent på vurderingsdybden}
translate O ReviewMovetime {Tidsgrense (ms)}
translate O ReviewCloudAdopted {%s from the cloud}
translate O ReviewCloudEval {Cloud pre-pass}
translate O ReviewEstimatedRating {prestasjonsvurdering (fra dette partiet)}
translate O ReviewOpeningMoves {Åpningsbevegelser}
translate O ReviewFromPreset {%s (fra motorprofilen)}
translate O ReviewProgress {Vurderer stilling %s av %s}
translate O ReviewWaitForDepth {Venter på dybde %s}
translate O ReviewFailed {Vurderingen mislyktes: %s}
translate O ReviewCoach {Trenertekst}
translate O ReviewCoachProgress {merker %s av %s · tekst %s av %s}
translate O ReviewCoachStreamWaiting {Venter på svar...}
translate O ReviewWriting {Skriver gjennomgangen...}
translate O ReviewCoachSettings {Trenerinnstillinger...}
translate O ReviewTab {Gjennomgå}
translate O ReviewCoachTab {Trener}
translate O CoachRequestCeilingLabel {Total tidsbegrensning (sekunder):}
translate O CoachRequestCeilingHint {Hele forespørselen stoppes etter så lang tid, selv mens den fortsatt svarer. Ingen grense lar en treg modell fullføre hvor lang tid den trenger.}
translate O CoachCeilingNoLimit {Ingen grense}
translate O CoachIdleTimeoutLabel {Gi opp etter ingen svar i (minutter):}
translate O CoachIdleTimeoutHint {Hvis ingen data kommer i løpet av så mange minutter, stoppes forespørselen og forsøkes på nytt (0 slår den av). Den totale fristen ovenfor kan fortsatt stoppe et svar som fortsatt kommer.}
translate O CoachEffortLabel {Resonneringsinnsats:}
translate O CoachEffortOllamaHint {Ollamas tankesetting for denne modellen.}
translate O CoachEffortOllamaUnreadHint {Modellens tenkekontroller kunne ikke leses; sant eller usant sendes som Ollamas tenke-innstilling.}
translate O CoachEffortOpenAIHint {Verdier som dette endepunktet godtar for denne modellen. En verdi den ikke godtar kan mislykkes i forespørselen.}
translate O CoachEffortOpenAIUnknownHint {Dette endepunktet annonserer ikke sine resonnementnivåer; disse er vanlige navn, ikke en garantert liste.}
translate O CoachEffortPGSHint {Sendt som resonnement_innsats. modell standard sender ingenting; ingen slår av å tenke der modellen støtter det, og høyere nivåer ber om mer tenkning.}
translate O CoachEffortPGSThinkOff {Dokumentert for denne modellen: den tenker ikke som standard; velg høy eller maks for å slå på tenkningen.}
translate O CoachEffortPGSThinkOn {Dokumentert for denne modellen: den tenker som standard; velg ingen for et raskt, direkte svar.}
translate O CoachThinkingLevelLabel {Tenkenivå:}
translate O CoachThinkingBudgetLabel {Tenkebudsjett:}
translate O CoachEffortGeminiLevelHint {Hvor mye modellen kan tenke før den svarer.}
translate O CoachEffortGeminiBudgetHint {Tokens modellen kan bruke på å tenke, eller 0 for å slå av tenkning der modellen tillater det.}
translate O CoachEffortDeepSeekHint {DeepSeeks resonnementarbeid for denne forespørselen.}
translate O CoachModelsLoading {Laster inn modeller...}
translate O CoachModelsNeedKey {Skriv inn en API-nøkkel først for å laste modelllisten.}
translate O CoachModelsNeedEndpoint {Angi et endepunkt først for å laste modelllisten.}
translate O CoachModelsFailed {Kunne ikke laste inn modelllisten fra}
translate O CoachPresetLabel {Forhåndsinnstilling:}
translate O CoachPresetSaveAs {Lagre som...}
translate O CoachPresetUpdate {Oppdater}
translate O CoachPresetDelete {Slett}
translate O CoachPresetName {Forhåndsinnstilt navn:}
translate O CoachPresetSaveTitle {Lagre forhåndsinnstilling}
translate O ReviewCoachNoModel {Trenertekst er på, men ingen modell er satt opp. Åpne innstillingene for gjennomgangen og velg Coach-fanen for å velge leverandør og modell.}
translate O ReviewCoachKept {Gjennomgang avbrutt: %s av %s trenernotater ble beholdt.}
translate O ReviewCoachFailed {Trenerprosa: %s av %s svar mislyktes; %s kom tilbake med prosa. Den første feilen var: %s}
translate O ReviewCoachDiscarded {Gjennomgangen er ferdig, men trenerteksten ble forkastet: et annet parti ble åpnet mens modellen skrev.}
translate O ReviewCoachSummaryLabel {Sammendrag}
translate O ReviewCoachLevelLabel {Nivå}
translate O ReviewCoachOpeningLabel {Åpning}
translate O ReviewCoachOpeningPhase {Åpningsfase}
translate O ReviewCoachMiddlegamePhase {Mellomspillfase}
translate O ReviewCoachEndgamePhase {Sluttspillfase}
translate O ReviewCoachPhase {beveger seg %d-%d - nøyaktighet W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate O ReviewReportMarker {Spillanmeldelse}
translate O ReviewReportSide {%s: %s%% nøyaktighet, ACPL %d}
translate O ReviewReportKeyMoments {Viktige øyeblikk: %s}
translate O ReviewReportPhases {Faser: %s}
translate O ReviewReportPhase {%s flytter %d-%d (%s %.1f / %s %.1f)}
translate O ReviewReportOpening {åpning}
translate O ReviewReportMiddlegame {mellomspill}
translate O ReviewReportEndgame {sluttspill}
translate O TimeMs {Tid (ms)}


# Book window
translate O Book {Bok}
translate O OtherBookMoves {Motstanderens bok}
translate O OtherBookMovesTooltip {Trekk som motstanderen har et svar på}
translate O Alphabetical {Alfabetisk}
translate O BookCount {Bøker}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate O ObrBookMove {Flytte}
translate O ObrBookGames {Spill}
translate O ObrBookFrequency {Hyppighet}
translate O ObrBookScore {Score}
translate O ObrBookWDB {W/D/B %}
translate O ObrBookElo {Elo}
translate O ObrBookPerf {Perf}
translate O ObrBookNoStats {(ingen statistikk)}
translate O ObrBookDetail {%s  %d spill (frekvens %.1f%%): +%d =%d -%d (Hvit/Remis/Sort) poengsum %.1f%%  Elo %s  Perf %s  farge %s  flagg 0x%02X}
translate O ObrColourRed {rød}
translate O ObrColourBlue {blå}
translate O ObrColourGreen {grønn}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate O CtgChooseSource {Velg CTG-boken (.ctg): dens .cto- og .ctb-filer må være i samme mappe}
translate O CtgChooseDest {Velg hvor du vil lagre OBR-boken (.obr)}
translate O CtgConverting {Konvertering}
translate O CtgConvertDone {Boken er lagret:}

# Configure Engines dialog:
translate O EngineList {Konfigurer motorer}
translate O EngineName {Navn}
translate O EngineCmd {Kommandolinje}
translate O EngineArgs {Parametre}
translate O EngineLimits {Grenser}
translate O EngineLimitsHint {Tomt felt betyr ingen grense.}
translate O EngineLimitsInvalid {Dybden må være 1-500 og tidsgrensen 1-3600000 ms; et tomt felt betyr ingen grense.}
translate O EngineDir {Katalog}
translate O EngineElo {Elo}
translate O EngineTime {Dato}
translate O EngineNew {Ny}
translate O EngineEdit {Rediger}
translate O EngineRequired {Fete felter er nødvendige, de øvrige er valgfrie}
translate O EngineNameInUse {Det finnes allerede en motor som heter %s. Lagre denne som %s?}
translate O EngineProtocol {Kommunikasjonsprotokoll}
translate O EngineNotation {Notasjon av trekkene}
translate O EngineFlipEvaluation {Flip evalueringsperspektiv}
translate O EngineShowLog {Vis kommunikasjonslogg}
translate O EboardGuideReplay {E-board: guidet reprise}
translate O EboardGuideReplayTip {Når du har gjort trekket, lyser brettet, gå videre til spillets neste trekk}
translate O EboardGuidePause {E-board: pause før neste trekk (sekunder)}
translate O EboardGuidePauseTip {På tide å tenke etter at du har gjort et trekk, før brettet tenner det neste}
translate O EboardGuidePauseAnnotated {E-board: stopp på kommenterte trekk}
translate O EboardGuidePauseAnnotatedTip {Når et trekk har en kommentar eller merknad (!!, !, !?, ?!, ?, ??), vent på Fremover før du tenner på neste trekk}
translate O EngineNetworkd {Godta eksterne tilkoblinger}
translate O EngineSelect {Velg gjeldende motor}
translate O EngineAddLocal {Legg til en lokal motor}
translate O EngineAddRemote {Legg til en ekstern motor}
translate O EngineReload {Last inn gjeldende motor på nytt}
translate O EngineClone {Lag en kopi av gjeldende motor}
translate O EngineDuplicate {Dupliser}
translate O EngineDelete {Slett gjeldende motor}
translate O EngineOpenWindow {Åpne motorvinduet}
translate O EngineShortcut {Snarvei}
translate O EngineShortcutNone {Ingen}
translate O EngineShortcutWindow {Vindu %s (%s)}
translate O EngineShortcutKeys {Snarveistaster}
translate O EngineShortcutKeysHelp {Velg nøkkelen som starter hvert motorvindu. Trykk Endre... og deretter tastekombinasjonen du ønsker. En nøkkel som allerede er brukt av en annen kommando, blir avvist.}
translate O EngineShortcutChange {Endre...}
translate O EngineShortcutReset {Tilbakestill til F2 og F3}
translate O EngineShortcutPress {Trykk på den nye tastekombinasjonen for Engine Window %s.\nEscape avbryter.}
translate O EngineShortcutInUse {Nøkkelen %s brukes allerede av en annen kommando. Velg en annen.}
translate O EngineShortcutUnsafe {Velg en funksjonstast, eller en tastekombinasjon som inkluderer Ctrl, Alt eller Kommando.}
translate O EngineShortcutReserved {Denne nøkkelen er reservert av operativsystemet eller ved tekstredigering. Velg en annen.}

# PGN window menus:
menuText O PgnFile "Fil" 0
menuText O PgnFileCopy "Copy Game to Clipboard" 0 ;# ***
menuText O PgnFilePrint "Skriv til fil..." 0
menuText O PgnFileClose "Lukk PGN-vindu" 0
menuText O PgnOpt "Vis" 0
menuText O PgnOptColor "Vis farger" 0
menuText O PgnOptShort "Kort (3 linjer) header" 0
menuText O PgnOptSymbols "Symbolnotasjon" 0
menuText O PgnOptIndentC "Rykk inn kommentarer" 0
menuText O PgnOptIndentV "Rykk inn variasjoner" 0
menuText O PgnOptColumn "Bruk kolonner (ett trekk per linje)" 0
menuText O PgnOptSpace "Mellomrom etter trekknummer" 0
menuText O PgnOptStripMarks "Fjern fargekoder" 0
menuText O PgnOptBoldMainLine "Use Bold Text for Main Line Moves" 4 ;# ***
menuText O PgnOptCenter "Senter gjeldende trekk" 7
menuText O PgnColor "Farger" 0
menuText O PgnColorHeader "Header..." 0
menuText O PgnColorAnno "Annotasjoner..." 0
menuText O PgnColorComments "Kommentarer..." 0
menuText O PgnColorVars "Variasjoner..." 0
menuText O PgnColorBackground "Bakgrunn..." 0
menuText O PgnColorMain "Hovedlinje..." 0
menuText O PgnColorCurrent "Gjeldende flyttbakgrunn..." 1
menuText O PgnHelp "Hjelp" 0
menuText O PgnHelpPgn "PGN-hjelp" 0
menuText O PgnHelpIndex "Innholdsfortegnelse" 0
translate O PgnWindowTitle {Game Notation - game %u} ;# ***

# Notation pane (PGN window) button tooltips:
translate O TBLookupTooltip {Tabellbaseoppslag på Lichess}
translate O LichessEvalTooltip {Lichess skyevaluering for nåværende stilling}
translate O LichessUploadTooltip {Last opp spillet til Lichess.org}
translate O ChessComTooltip {Åpent spill i Chess.com analysebrett}
translate O ChessDBTooltip {Åpne nåværende stilling i ChessDB.cn}
translate O LichessOpenExTooltip {Lichess Åpner Explorer for gjeldende posisjon}
translate O LichessMonitorTooltip {Pause/gjenoppta liveoppdateringer}

# Crosstable window menus:
menuText O CrosstabFile "Fil" 0
menuText O CrosstabFileText "Skriv til tekstfil..." 0
menuText O CrosstabFileHtml "Skriv til HTML-fil..." 0
menuText O CrosstabFileClose "Lukk krysstabellvindu" 0
menuText O CrosstabEdit "Rediger" 0
menuText O CrosstabEditEvent "Anledning" 0
menuText O CrosstabEditSite "Sted" 0
menuText O CrosstabEditDate "Dato" 0
menuText O CrosstabOpt "Vis" 0
menuText O CrosstabOptAll "Alle-mot-alle" 0
menuText O CrosstabOptSwiss "Sveitsisk" 0
menuText O CrosstabOptKnockout "Kun vinnere" 0
menuText O CrosstabOptAuto "Auto" 0
menuText O CrosstabOptAges "Aldre i år" 0
menuText O CrosstabOptNats "Nasjonaliteter" 0
menuText O CrosstabOptRatings "Ratinger" 0
menuText O CrosstabOptTitles "Titler" 0
menuText O CrosstabOptBreaks "Poengfordel" 0
menuText O CrosstabOptDeleted "Include deleted games" 8 ;# ***
menuText O CrosstabOptColors "Farger (kun sveitsisk)" 0
menuText O CrosstabOptColumnNumbers "Nummererte kolonner (kun alle-mot-alle-tabeller)" 0
menuText O CrosstabOptGroup "Gruppepoeng" 0
menuText O CrosstabSort "Sorter" 0
menuText O CrosstabSortName "Navn" 0
menuText O CrosstabSortRating "Rating" 0
menuText O CrosstabSortScore "Poeng" 0
menuText O CrosstabColor "Farge" 0
menuText O CrosstabColorPlain "Ren tekst" 0
menuText O CrosstabColorHyper "Hypertekst" 0
menuText O CrosstabHelp "Hjelp" 0
menuText O CrosstabHelpCross "Krysstabell hjelp" 0
menuText O CrosstabHelpIndex "Innholdsfortegnelse" 0
translate O SetFilter {Sett filter}
translate O AddToFilter {Legg til i filter}
translate O Swiss {Sveitsisk}
translate O Category {Category} ;# ***

# Opening report window menus:
menuText O OprepFile "Fil" 0
menuText O OprepFileText "Skriv til tekstfil..." 0
menuText O OprepFileHtml "Skriv til HTML-fil..." 0
menuText O OprepFileOptions "Innstillinger..." 0
menuText O OprepFileClose "Lukk rapport-vindu" 0
menuText O OprepFavorites "Favorites" 1 ;# ***
menuText O OprepFavoritesAdd "Add Report..." 0 ;# ***
menuText O OprepFavoritesEdit "Edit Report Favorites..." 0 ;# ***
menuText O OprepFavoritesGenerate "Generate Reports..." 0 ;# ***
menuText O OprepHelp "Hjelp" 0
menuText O OprepHelpReport "Åpningsrapport hjelp" 0
menuText O OprepHelpIndex "Innholdsfortegnelse" 0

# Header search:
translate O HeaderSearch {Headersøk}
translate O EndSideToMove {Side to move at end of game} ;# ***
translate O GamesWithNoECO {Partier uten ECO?}
translate O GameLength {Partilengde}
translate O FindGamesWith {Finn partier merket med...}
translate O StdStart {Vanlig utgangsstilling}
translate O Promotions {Forfremmelser}
translate O Variations {Variasjoner}
translate O Annotations {Annotasjoner}
translate O DeleteFlag {Slettet}
translate O WhiteOpFlag {Hvit åpning}
translate O BlackOpFlag {Sort åpning}
translate O MiddlegameFlag {Midtspill}
translate O EndgameFlag {Sluttspill}
translate O NoveltyFlag {Avvik}
translate O PawnFlag {Bondestruktur}
translate O TacticsFlag {Taktikk}
translate O QsideFlag {Spill på dronningsiden}
translate O KsideFlag {Spill på kongesiden}
translate O BrilliancyFlag {Brillians}
translate O BlunderFlag {Tabbe}
translate O UserFlag {Bruker}
translate O PgnContains {PGN inneholder tekst}
translate O PgnTag {Tag}
translate O TagContains {inneholder}
translate O TagValuesTip {List opp alle verdiene til denne taggen (for eksempel alle kommentatorene) og antall spill for hver enkelt}
translate O TagValuesNone {Ingen spill har taggen "%s".}
translate O TagValuesTotal {%1$s navn, %2$s spill}
translate O EcoCodesTotal {%1$s koder, %2$s spill}
translate O TagValuesWritten {Med tekst}
translate O TagValuesReplaceTip {Velg ett eller flere navn i listen og erstatt dem med dette}
translate O TagValuesConfirm {Vil du endre taggen "%1$s" for %2$s spill til "%3$s"?}
translate O Variant {Variant}
translate O Annotator {Annotator}
translate O Cmnts {Kun kommenterte spill}

# Game list window:
translate O GlistNumber {Nummer}
translate O GlistWhite {Hvit}
translate O GlistBlack {Sort}
translate O GlistWElo {H-Elo}
translate O GlistBElo {S-Elo}
translate O GlistEvent {Anledning}
translate O GlistSite {Sted}
translate O GlistRound {Runde}
translate O GlistDate {Dato}
translate O GlistYear {År}
translate O GlistEDate {AnledningDato}
translate O GlistResult {Resultat}
translate O GlistLength {Lengde}
translate O GlistCountry {Land}
translate O GlistECO {ECO}
translate O GlistOpening {Åpning}
translate O GlistEndMaterial {Slutt-kvalitet}
translate O GlistDeleted {Slettet}
translate O GlistFlags {Flagg}
translate O GlistVars {Variasjoner}
translate O GlistComments {Kommentarer}
translate O GlistAnnos {Annotasjoner}
translate O GlistStart {Start}
translate O GlistGameNumber {Parti nummer}
translate O GlistAverageElo {Gjennomsnittlig Elo}
translate O GlistRating {Vurdering}
translate O GlistFindText {Finn tekst}
translate O GlistMoveField {Trekk}
translate O GlistEditField {Still inn}
translate O GlistAddField {Legg til}
translate O GlistDeleteField {Fjern}
translate O GlistWidth {Bredde}
translate O GlistAlign {Justering}
translate O GlistAlignL {Juster: venstre}
translate O GlistAlignR {Juster: høyre}
translate O GlistAlignC {Juster: senter}
translate O GlistColor {Farge}
translate O GlistSep {Skilletegn}
translate O GlistCurrentSep {-- Nåværende --}
translate O GlistNewSort {Ny}
translate O GlistAddToSort {Legge til}

# base sorting
translate O GsortSort {Sortere...}
translate O GsortDate {Dato}
translate O GsortYear {År}
translate O GsortEvent {Hendelse}
translate O GsortSite {nettsted}
translate O GsortRound {Rund}
translate O GsortWhiteName {Hvitt navn}
translate O GsortBlackName {Svart navn}
translate O GsortECO {ØKO}
translate O GsortResult {Resultat}
translate O GsortMoveCount {Flytt Count}
translate O GsortAverageElo {Gjennomsnittlig Elo}
translate O GsortCountry {Land}
translate O GsortDeleted {Slettet}
translate O GsortEventDate {Hendelsesdato}
translate O GsortWhiteElo {Hvit Elo}
translate O GsortBlackElo {Svart Elo}
translate O GsortComments {Kommentarer}
translate O GsortVariations {Variasjoner}
translate O GsortNAGs {NAGs}
translate O GsortAscending {Stigende}
translate O GsortDescending {Synkende}
translate O GsortAdd {Legge til}
translate O GsortStore {Lager}
translate O GsortLoad {Laste}

# menu shown with right mouse button down on game list.
translate O GlistRemoveSelectedFromFilter {Fjern valgte spill fra filter}
translate O GlistExportSelected {Eksporter utvalgte spill...}
translate O GlistRemoveThisGameFromFilter  {Fjern dette spillet fra Filter}
translate O GlistRemoveGameAndAboveFromFilter  {Fjern spillet (og alt over det) fra Filter}
translate O GlistRemoveGameAndBelowFromFilter  {Fjern spillet (og alt under det) fra Filter}
translate O GlistDeleteGame {(Av) Slett dette spillet} 
translate O GlistDeleteAllGames {Slett alle spill i filteret} 
translate O GlistUndeleteAllGames {Angre sletting av alle spill i filteret} 
translate O GlistMergeGameInBase {Slå sammen spillet i en annen base} 

# Maintenance window:
translate O DatabaseName {Databasenavn:}
translate O TypeIcon {Ikon:}
translate O NumOfGames {Partier:}
translate O NumDeletedGames {Slettede partier:}
translate O NumFilterGames {Partier i filter:}
translate O YearRange {Til/fra år:}
translate O RatingRange {Til/fra rating:}
translate O Description {Description} ;# ***
translate O Flag {Flagg}
translate O CustomFlags {Egendefinerte flagg}
translate O DeleteCurrent {Slett gjeldende parti}
translate O DeleteFilter {Slett filtrerte partier}
translate O DeleteAll {Slett alle partier}
translate O UndeleteCurrent {Gjenopprett gjeldende parti}
translate O UndeleteFilter {Gjenopprett filtrerte partier}
translate O UndeleteAll {Gjenopprett alle partier}
translate O DeleteTwins {Slett duplikatpartier}
translate O MarkCurrent {Merk gjeldende parti}
translate O MarkFilter {Merk filtrerte partier}
translate O MarkAll {Merk alle partier}
translate O UnmarkCurrent {Fjern merking på gjeldende parti}
translate O UnmarkFilter {Fjern merking på filtrerte partier}
translate O UnmarkAll {Fjern merking på alle partier}
translate O Spellchecking {Stavekontroll}
translate O Players {Spillere}
translate O Events {Anledninger}
translate O Sites {Steder}
translate O Rounds {Runder}
translate O DatabaseOps {Databasebehandling}
translate O ReclassifyGames {ECO-klassifiser partier}
translate O CompactDatabase {Komprimer database}
translate O SortDatabase {Sorter database}
translate O AddEloRatings {Legg til ELO-ratinger}
translate O AutoloadGame {Start med parti nummer}
translate O StripTags {Fjern PGN-merker}
translate O StripTag {Fjern merke}
translate O Cleaner {Opprydding}
translate O CleanerHelp {
Scid-opprydding vil utføre alle handlinger du velger fra listen under på gjeldende database.

Gjeldende innstillinger i ECO-klassifiseringen og duplikatslettingdialogene vil virke inn om du velger disse funksjonene.
}
translate O CleanerConfirm {
Når oppryddingen er i gang kan den ikke avbrytes!

Dette kan ta lang tid på en stor databse, avhengig av funksjonene du har valgt og disses gjeldende innstillinger.

Er du sikker på at du vil starte vedlikeholdsfunksjonene du har valgt?
}
# Twinchecker
translate O TwinCheckUndelete {å snu; "u" angre sletting av begge)}
translate O TwinCheckprevPair {Forrige par}
translate O TwinChecknextPair {Neste par}
translate O TwinChecker {scidCommunity: Tvillingspillsjekker}
translate O TwinCheckTournament {Spill i turneringen:}
translate O TwinCheckNoTwin {Ingen tvilling}
translate O TwinCheckNoTwinfound {Ingen tvilling ble oppdaget for dette spillet.\nIkke vis tvillinger med dette vinduet, du må først bruke funksjonen "Slett tvillingspill...".}
translate O TwinCheckTag {Del tagger...}
translate O TwinCheckFound1 {Scid fant $result tvillingspill}
translate O TwinCheckFound2 {og sett sletteflaggene deres}
translate O TwinCheckNoDelete {Det er ingen spill i denne databasen å slette.}
translate O TwinCriteria1 {Innstillingene dine for å finne tvillingspill vil sannsynligvis føre til at ikke-tvillingspill med lignende trekk blir merket som tvillinger.}
translate O TwinCriteria2 {Det anbefales at hvis du velger "Nei" for "samme trekk", bør du velge "Ja" for innstillingene for farger, hendelse, side, runde, år og måned.\nVil du fortsette og slette tvillinger likevel?}
translate O TwinCriteria3 {Det anbefales at du spesifiserer "Ja" for minst to av innstillingene "samme side", "samme runde" og "samme år".\nVil du fortsette og slette tvillinger likevel?}
translate O TwinCriteriaConfirm {scidCommunity: Bekreft tvillinginnstillinger}
translate O TwinChangeTag "Endre følgende spillkoder:\n\n"
translate O AllocRatingDescription "Denne kommandoen vil bruke gjeldende stavekontrollfil for å legge til Elo-vurderinger til spill i denne databasen. Uansett hvor en spiller ikke har noen nåværende vurdering, men hans/hennes vurdering på tidspunktet for spillet er oppført i stavekontrollfilen, vil denne vurderingen bli lagt til."
translate O RatingOverride "Vil du overskrive eksisterende vurderinger som ikke er null?"
translate O AddRatings "Legg til vurderinger til:"
translate O AddedRatings {Scid la til $r Elo-rangeringer i $g-spill.}

#Bookmark editor
translate O NewSubmenu "Ny undermeny"

# Comment editor:
translate O AnnotationSymbols  {Notasjonssymboler:}
translate O NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate O Comment {Kommentar:}
translate O Format {Format}
translate O Bold {Fet}
translate O Italic {Kursiv}
translate O Underline {Understrek}
translate O TextColor {Tekstfarge...}
translate O CommentDefaultColor {Standard kommentarfarge...}
translate O CommentFont {Font...}
translate O RemoveFormatting {Fjern formatering}
translate O Family {Familie}
translate O Size {Størrelse}
translate O FontSizeWarning {Skriftstørrelsen må være et positivt heltall.}
translate O Green {Grønn}
translate O Blue {Blå}
translate O Red {Rød}
translate O Brown {Brun}
translate O CustomColor {Egendefinert farge...}
translate O InsertMark {Insert mark} ;# ***
translate O InsertMarkHelp {
Insert/remove mark: Select color, type, square.
Insert/remove arrow: Right-click two squares.
} ;# ***

# Nag buttons in comment editor:
translate O GoodMove {Good move} ;# ***
translate O PoorMove {Poor move} ;# ***
translate O ExcellentMove {Excellent move} ;# ***
translate O Blunder {Tabbe}
translate O InterestingMove {Interesting move} ;# ***
translate O DubiousMove {Dubious move} ;# ***
translate O WhiteDecisiveAdvantage {White has a decisive advantage} ;# ***
translate O BlackDecisiveAdvantage {Black has a decisive advantage} ;# ***
translate O WhiteClearAdvantage {White has a clear advantage} ;# ***
translate O BlackClearAdvantage {Black has a clear advantage} ;# ***
translate O WhiteSlightAdvantage {White has a slight advantage} ;# ***
translate O BlackSlightAdvantage {Black has a slight advantage} ;# ***
translate O WhiteCrushing {Hvit har en knusende fordel}
translate O BlackCrushing {Svart har en knusende fordel}
translate O Equality {Equality} ;# ***
translate O Unclear {Unclear} ;# ***
translate O Diagram {Diagram} ;# ***
translate O OnlyMove {Bare flytt}
translate O ActiveEquality {Like sjanser, aktiv stilling}
translate O WhiteInitiative {White har initiativet}
translate O BlackInitiative {Svart har initiativet}
translate O WhiteAttack {Hvit har angrepet}
translate O BlackAttack {Svart har angrepet}
translate O BetterIs {Bedre er}
translate O WorseMove {Verre trekk}
translate O EquivalentMove {Tilsvarende trekk}

# Board search:
translate O BoardSearch {Stillingsøk}
translate O FilterOperation {Operasjoner på gjeldende filter:}
translate O SearchAllOpenDatabases {Alle åpne databaser}
translate O SearchAllSkipped {Søket stoppet etter en feil. %d åpne database(r) ble ikke søkt.}

# Choosing the databases a search runs on:
translate O SelectDatabases {Databaser}
translate O DBSelectTitle {Databaser å søke i}
translate O SelectDBPreset {Forhåndsinnstilling:}
translate O DBColumnName {Navn}
translate O DBColumnStatus {Status}
translate O DBColumnGames {Spill}
translate O DBColumnMemory {Hukommelse}
translate O DBColumnFile {Fil}
translate O DBColumnFolder {Mappe}
translate O DBStatusOpen {Åpne #%s}
translate O DBStatusClosed {Ikke åpen}
translate O DBSelectNone {Ingen database er valgt}
translate O DBSelectOne {%s (Database %s)}
translate O DBSelectOneClosed {%s (ikke åpen)}
translate O DBSelectMany {%s databaser — %s ikke åpne}
translate O DBSelectPicked {%s valgt — %s ikke åpen}
translate O DBSelectSearchMany {Søker i %s databasers filtre.}
translate O DBSelectFailedOpen {%s database(r) kunne ikke åpnes og ble ikke søkt i: %s}
translate O DBSelectSets {Visninger}
translate O DBSelectSetsHint {En visning viser et søks resultat over flere databaser. Søk på nytt inne i den for å avgrense den.}
translate O DBSelectSet {Utsikt}
translate O DBSelectSetUse {Søk i denne visningen}
translate O DBSelectSetClose {Lukk visning}
translate O MergedListTitle {Sammenslått spillliste}
translate O MergedViewTitle {Se %s}
translate O MergedPrev {Forrige side}
translate O MergedNext {Neste side}
translate O MergedStatus {%s databaser, %s spill; viser %s}
translate O Number {Høy}
translate O MergedCopyPgn {Kopier spill som PGN}
translate O MergedOneList {En liste som standard}
translate O MergedDatabases {Database (%s)}
translate O MergedPagerAuto {Auto (%s rader)}
translate O MergedPagerAll {Alt søl}
translate O MergedPagerCustom {Egendefinert … %s}
translate O MergedPagerCustomAsk {Skikk…}
translate O MergedPagerRows {Søl per side:}
translate O MergedPagerPage {Side %s av %s}
translate O MergedMembersTitle {Databaser}
translate O MergedMembersAdd {Legg til databasen...}
translate O MergedMembersRemove {Fjerne}
translate O MergedNoSet {Denne visningen er ikke et resultat av et søk, så den har ingen databaser å redigere.}
translate O MergedChainGone {Søkene som gjorde denne visningen er ikke lenger tilgjengelig, så en database kan ikke bringes til samme resultat.}
translate O MergedReplay {Bruker søkene på %s}
translate O MergedStaleDatabase {En database på denne listen ble stengt. Søk på nytt for å oppdatere lytte.}
translate O MergedFlagFailed {%s av %s spill kunne ikke endres: %s}
translate O SearchSetName {Se %s · %s}
translate O DBPresetReplace {En forhåndsinnstilling med dette navnet finnes — Lagre erstatter den.}
translate O DBPresetHint {Forhåndsutfylt fra de valgte databasene; rediger navnet for å lagre en andre forhåndsinnstilling over de samme databasene.}
translate O DBPresetDelete {Vil du slette forhåndsinnstillingen "%s"?}
translate O SearchResultGone {Partiet dette resultatet kommer fra, finnes ikke lenger i den databasen.}
translate O FilterAnd {AND (Kun på filter)}
translate O FilterOr {OR (Legg til filter)}
translate O FilterIgnore {IGNORE (Nullstill filter)}
translate O FilterInvert {Inverter}
translate O SearchType {Søketype:}
translate O SearchBoardExact {Nøyaktig stilling (alle brikker på samme felt)}
translate O SearchBoardPawns {Bønder (samme kvalitet, alle bønder på samme felt)}
translate O SearchBoardFiles {Kolonner (samme kvalitet, alle bønder på samme kolonner)}
translate O SearchBoardAny {Alle (samme kvalitet, bønder og brikker hvor som helst)}
translate O SearchInRefDatabase {Søk i basen}
translate O LookInVars {Søk i variasjoner}

# Moves search:
translate O MovesSearchHint {SAN beveger seg i rekkefølge, f.eks. e4 e5 Nf3. "?" matcher ethvert enkelt trekk.}
translate O LastMoveIsMate {Siste trekk er kompis}

# Material search:
translate O MaterialSearch {Kvalitetssøk}
translate O Material {Kvalitet}
translate O Patterns {Mønstre}
translate O Zero {Null}
translate O Any {Hvilke som helst}
translate O CurrentBoard {Gjeldende stilling}
translate O CommonEndings {Vanlige sluttspill}
translate O CommonPatterns {Vanlige mønstre}
translate O MaterialDiff {Kvalitetsforskjell}
translate O squares {felt}
translate O SameColor {Samme farge}
translate O OppColor {Motsatt farge}
translate O Either {Begge}
translate O MoveNumberRange {Fra/til trekk nummer}
translate O MatchForAtLeast {Treff i minst}
translate O HalfMoves {halvtrekk}

# Common endings in material search:
translate O EndingPawns {Pawn endings} ;# ***
translate O EndingRookVsPawns {Rook vs. Pawn(s)} ;# ***
translate O EndingRookPawnVsRook {Rook and 1 Pawn vs. Rook} ;# ***
translate O EndingRookPawnsVsRook {Rook and Pawn(s) vs. Rook} ;# ***
translate O EndingRooks {Rook vs. Rook endings} ;# ***
translate O EndingRooksPassedA {Rook vs. Rook endings with a passed a-pawn} ;# ***
translate O EndingRooksDouble {Double Rook endings} ;# ***
translate O EndingBishops {Bishop vs. Bishop endings} ;# ***
translate O EndingBishopVsKnight {Bishop vs. Knight endings} ;# ***
translate O EndingKnights {Knight vs. Knight endings} ;# ***
translate O EndingQueens {Queen vs. Queen endings} ;# ***
translate O EndingQueenPawnVsQueen {Queen and 1 Pawn vs. Queen} ;# ***
translate O BishopPairVsKnightPair {Two Bishops vs. Two Knights middlegame} ;# ***

# Common patterns in material search:
translate O PatternWhiteIQP {White IQP} ;# ***
translate O PatternWhiteIQPBreakE6 {White IQP: d4-d5 break vs. e6} ;# ***
translate O PatternWhiteIQPBreakC6 {White IQP: d4-d5 break vs. c6} ;# ***
translate O PatternBlackIQP {Black IQP} ;# ***
translate O PatternWhiteBlackIQP {White IQP vs. Black IQP} ;# ***
translate O PatternCoupleC3D4 {White c3+d4 Isolated Pawn Couple} ;# ***
translate O PatternHangingC5D5 {Black Hanging Pawns on c5 and d5} ;# ***
translate O PatternMaroczy {Maroczy Center (with Pawns on c4 and e4)} ;# ***
translate O PatternRookSacC3 {Rook Sacrifice on c3} ;# ***
translate O PatternKc1Kg8 {O-O-O vs. O-O (Kc1 vs. Kg8)} ;# ***
translate O PatternKg1Kc8 {O-O vs. O-O-O (Kg1 vs. Kc8)} ;# ***
translate O PatternLightFian {Light-Square Fianchettos (Bishop-g2 vs. Bishop-b7)} ;# ***
translate O PatternDarkFian {Dark-Square Fianchettos (Bishop-b2 vs. Bishop-g7)} ;# ***
translate O PatternFourFian {Four Fianchettos (Bishops on b2,g2,b7,g7)} ;# ***

# Game saving:
translate O SaveExtraTagsHint {Ekstra tagger: (eksempelformat: Annotator "Anand, V")}
translate O Today {I dag}
translate O ClassifyGame {Klassifiser parti}

# Setup position:
translate O EmptyBoard {Tøm brett}
translate O InitialBoard {Utgangsstilling}
translate O Chess960Position: {Chess960-posisjon (0-959):}
translate O SideToMove {Side i trekk}
translate O MoveNumber {Trekk nummer}
translate O Castling {Rokkade}
translate O EnPassantFile {En Passant-kolonne}
translate O ClearFen {Slett FEN}
translate O PasteFen {Lim inn FEN}

translate O SaveAndContinue {Lagre og fortsett}
translate O DiscardChangesAndContinue {Forkast endringer\og fortsett}
translate O GoBack {Gå tilbake}

# Replace move dialog:
translate O ReplaceMove {Erstatt trekk}
translate O AddNewVar {Legg til ny variasjon}
translate O NewMainLine {Ny hovedlinje}
translate O ReplaceMoveMessage {Et trekk eksisterer allerede her.

Du kan erstatte det og slette alle følgende trekk, eller du kan legge det til som en variasjon.

(Du kan unngå denne meldingen i fremtiden ved å slå av Spør før trekk erstattes-innstillingen i Innstillinger:Trekk-menyen.)}

# Make database read-only dialog:
translate O ReadOnlyDialog {Hvis du skrivebeskytter denne databasen tillates ikke lenger endringer på den. Ingen partier kan lagres eller erstattes, og ingen sletteflagg kan endres. All sortering eller ECO-klassifisering vil være midlertidig.

Du kan enkelt slå av skrivebeskyttelsen på databasen ved å lukke og gjenåpne den.

Vil du virkelig skrivebeskytte denne databasen?}

# Clear game dialog:
translate O ClearGameDialog {Dette partiet har blitt endret.

Vil du virkelig forkaste endringene som er gjort?
}

# Exit dialog:
translate O ExitDialog {Vil du virkelig avslutte Scid?}
translate O ExitUnsaved {Følgende baser har ulagrede endringer i partier. Hvis du avslutter nå vil disse endringene gå tapt.}

# Import window:
translate O PasteCurrentGame {Lim inn gjeldende parti}
translate O ImportHelp1 {Skriv eller lim inn et PGN-parti i feltet over.}
translate O ImportHelp2 {Feil i importen vil vises her.}
translate O OverwriteExistingMoves {Overskrive eksisterende trekk?}

# ECO Browser:
translate O ECOAllSections {alle ECO-deler}
translate O ECOSection {ECO-del}
translate O ECOSummary {Sammendrag for}
translate O ECOFrequency {Hyppighet eller underkoder for}

# Opening Report:
translate O OprepReportFor {Rapporter for}
translate O OprepTitle {Åpningsrapport}
translate O OprepReport {Rapport}
translate O OprepGenerated {Generert av}
translate O OprepStatsHist {Statistikk og historie}
translate O OprepStats {Statistikk}
translate O OprepStatAll {Alle rapporterte partier}
translate O OprepStatBoth {Begge med rating}
translate O OprepStatSince {Siden}
translate O OprepOldest {Eldste partier}
translate O OprepNewest {Nyeste partier}
translate O OprepPopular {Trend}
translate O OprepFreqAll {Frekvens i år:   }
translate O OprepFreq1   {Det siste året: }
translate O OprepFreq5   {De siste 5 årene: }
translate O OprepFreq10  {De siste 10 årene: }
translate O OprepEvery {hvert %u parti}
translate O OprepUp {opp %u%s fra alle år}
translate O OprepDown {ned %u%s fra alle år}
translate O OprepSame {ingen endring fra alle år}
translate O OprepMostFrequent {Hyppigste spillere}
translate O OprepMostFrequentOpponents {Most frequent opponents} ;# ***
translate O OprepRatingsPerf {Ratinger og resultater}
translate O OprepAvgPerf {Middelratinger og -resultater}
translate O OprepWRating {Hvit rating}
translate O OprepBRating {Sort rating}
translate O OprepWPerf {Hvite resultater}
translate O OprepBPerf {Sorte resultater}
translate O OprepHighRating {Parti med høyeste gjennomsnittsrating}
translate O OprepTrends {Resultattrend}
translate O OprepResults {Resultatlengde og -hyppighet}
translate O OprepLength {Partilengde}
translate O OprepFrequency {Hyppighet}
translate O OprepWWins {Hvit vinner: }
translate O OprepBWins {Sort vinner: }
translate O OprepDraws {Uavgjort:      }
translate O OprepWholeDB {hele databasen}
translate O OprepShortest {Korteste seire}
translate O OprepMovesThemes {Trekk og temaer}
translate O OprepMoveOrders {Trekkrekkefølger til rapportert stilling}
translate O OprepMoveOrdersOne \
  {Det var kun en trekkrekkefølge som førte til denne stillingen:}
translate O OprepMoveOrdersAll \
  {Det var %u trekkrekkefølger som førte til denne stillingen:}
translate O OprepMoveOrdersMany \
  {There were %u move orders reaching this position. The top %u are:}
translate O OprepMovesFrom {Trekk fra rapportert stilling}
translate O OprepMostFrequentEcoCodes {Most frequent ECO codes} ;# ***
translate O OprepThemes {Stillingstemaer}
translate O OprepThemeDescription {Frequency of themes in the first %u moves of each game} ;# ***
translate O OprepThemeSameCastling {Rokkade til samme side}
translate O OprepThemeOppCastling {Rokkade til motsatt side}
translate O OprepThemeNoCastling {Ingen konger rokert}
translate O OprepThemeKPawnStorm {Bondestorm på kongesiden}
translate O OprepThemeQueenswap {Byttede dronninger}
translate O OprepThemeWIQP {White Isolated Queen Pawn} ;# ***
translate O OprepThemeBIQP {Black Isolated Queen Pawn} ;# ***
translate O OprepThemeWP567 {Hvit bonde på rekke 5/6/7}
translate O OprepThemeBP234 {Sort bonde på rekke 2/3/4}
translate O OprepThemeOpenCDE {Åpen c/d/e-kolonne}
translate O OprepTheme1BishopPair {Kun en side har to løpere}
translate O OprepEndgames {Sluttspill}
translate O OprepReportGames {Rapporterte partier}
translate O OprepAllGames    {Alle partier}
translate O OprepEndClass {Materiale i sluttspillet}
translate O OprepTheoryTable {Teoritabell}
translate O OprepTableComment {Generert fra de %u høyest ratede partiene.}
translate O OprepExtraMoves {Ytterligere trekk notert i teoritabellen}
translate O OprepMaxGames {Maksimalt antall partier i teoritabellen}
translate O OprepMergeMoves {Flyttegrense for sammenslåtte spill}
translate O OprepMergeUnique {Slå bare sammen unike spill}
translate O OprepViewHTML {View HTML} ;# ***

# Player Report:
translate O PReportTitle {Player Report} ;# ***
translate O PReportColorWhite {with the White pieces} ;# ***
translate O PReportColorBlack {with the Black pieces} ;# ***
translate O PReportMoves {after %s} ;# ***
translate O PReportOpenings {Openings} ;# ***
translate O PReportClipbase {Empty clipbase and copy matching games to it} ;# ***

# Piece Tracker window:
translate O TrackerSelectSingle {Venstre museknapp merker denne brikken}
translate O TrackerSelectPair {Venstre museknapp merker denne brikken; høyre merker alle brikker av denne typen.}
translate O TrackerSelectPawn {Venstre museknapp merker denne brikken; høyre merker alle brikker av denne typen.}
translate O TrackerStat {Statistikk}
translate O TrackerGames {% partier med trekk til felt}
translate O TrackerTime {% tid på hvert felt}
translate O TrackerMoves {Trekk}
translate O TrackerMovesStart {Oppgi trekket hvor sporingen skal begynne.}
translate O TrackerMovesStop {Oppgi trekket hvor sporingen skal stoppe.}

# Game selection dialogs:
translate O SelectAllGames {Alle partier i databasen}
translate O SelectFilterGames {Kun partier i filteret}
translate O SelectTournamentGames {Kun partier i gjeldende turnering}
translate O SelectOlderGames {Kun eldre partier}

# Delete Twins window:
translate O TwinsNote {For å være duplikater må to partier minst ha de samme to spillerene, og kriterier du kan angi under. Når to duplikater finnes blir det korteste partiet slettet. Tips: Det er best å kjøre en stavekontroll før duplikatsjekken, da det forbedrer søket.}
translate O TwinsCriteria {Kriterier: Duplikater må ha...}
translate O TwinsWhich {Undersøk hvilke partier}
translate O TwinsColors {Spillere samme farge?}
translate O TwinsEvent {Samme anledning?}
translate O TwinsSite {Samme sted?}
translate O TwinsRound {Samme runde?}
translate O TwinsYear {Samme år?}
translate O TwinsMonth {Samme måned?}
translate O TwinsDay {Samme dag?}
translate O TwinsResult {Samme utfall?}
translate O TwinsECO {Samme ECO-kode?}
translate O TwinsMoves {Samme trekk?}
translate O TwinsPlayers {Sammenlign spillernavn:}
translate O TwinsPlayersExact {Nøyaktig like}
translate O TwinsPlayersPrefix {Kun første 4 bokstaver}
translate O TwinsWhen {Når duplikatpartier slettes}
translate O TwinsSkipShort {Overse alle partier kortere enn 5 trekk?}
translate O TwinsUndelete {Gjenopprett alle partier først?}
translate O TwinsSetFilter {Sett filter til alle slettede duplikatpartier?}
translate O TwinsComments {Behold alltid partier med kommentarer?}
translate O TwinsVars {Behold alltid partier med variasjoner?}
translate O TwinsDeleteWhich {Slett hvilket parti:}
translate O TwinsDeleteShorter {Korteste parti}
translate O TwinsDeleteOlder {Laveste partinummer}
translate O TwinsDeleteNewer {Høyeste partinummer}
translate O TwinsDelete {Slett partier}

# Name editor window:
translate O NameEditType {Navnetype som skal redigeres}
translate O NameEditSelect {Partier som skal redigeres}
translate O NameEditReplace {Erstatt}
translate O NameEditWith {med}
translate O NameEditMatches {Treff: Trykk Ctrl+1 til Ctrl+9 for å velge}
translate O NameEditWildcard {Jokertegn for navn: * = alle tegn (1* = starter med 1, *Whelan = slutter med Whelan)}

# Check games window:
translate O CheckGames {Sjekk spill}
translate O CheckGamesWhich {Sjekk spill}
translate O CheckAll {Alle spill}
translate O CheckSelectFilterGames {Bare spill i filter}

# Classify window:
translate O Classify {Klassifiser}
translate O ClassifyWhich {ECO-klassifiser hvilke partier}
translate O ClassifyAll {Alle partier (overskriv gamle ECO-koder)}
translate O ClassifyYear {Aller partier det siste året}
translate O ClassifyMonth {Alle partier den siste måneden}
translate O ClassifyNew {Kun partier uten ECO-kode}
translate O ClassifyCodes {ECO-koder som skal brukes}
translate O ClassifyBasic {Kun standardkoder ("B12", ...)}
translate O ClassifyExtended {Scid-utvidet ("B12j", ...)}
translate O ClassifyResult {ECO-klassifisering fullført: $resultatspill(er) oppdatert.}

# Compaction:
translate O NameFile {Navnefil}
translate O GameFile {Partifil}
translate O Names {Navn}
translate O Unused {Ubrukte}
translate O SizeKb {Størrelse (kb)}
translate O CurrentState {Nåværende}
translate O AfterCompaction {Etter komprimering}
translate O CompactNames {Komrimer navnefil}
translate O CompactGames {Komprimer partifil}
translate O NoUnusedNames "Det er ingen ubrukte navn, så navnefilen er allerede fullstendig komprimert."
translate O NoUnusedGames "Spillfilen er allerede fullstendig komprimert."
translate O GameFileCompacted {Spillfilen for databasen ble komprimert.}

# Sorting:
translate O SortCriteria {Kriterier}
translate O AddCriteria {Legg til kriterie}
translate O CommonSorts {Vanlige sorteringer}
translate O Sort {Sorter}

# Exporting:
translate O AddToExistingFile {Legg partier til en eksisterende fil}
translate O ExportComments {Eksporter kommentarer}
translate O ExportVariations {Eksporter variasjoner}
translate O IndentComments {Rykk inn kommentarer}
translate O IndentVariations {Rykk inn variasjoner}
translate O ExportColumnStyle {Bruk kolonner (ett trekk per linje)}
translate O ExportSymbolStyle {Symbolnotasjoner}
translate O ExportStripMarks {Fjern alle fargekoder og piler fra kommentarer?}
translate O OptionsExportEol {Linjeavslutninger:}
translate O OptionsExportEolNative {Innfødt}
translate O OptionsPGNExport {PGN-eksport}
translate O OptionsTagOrderIntro {Rekkefølgen på de gjenværende PGN-taggene når du skriver et spill. Seven Tag Roster skrives alltid først, i henhold til PGN-standarden.}
translate O OptionsTagOrderStr {Seven Tag Roster (fast): Event, Site, Date, Round, White, Black, Result}
translate O OptionsTagOrderWhite {Hvit vurdering}
translate O OptionsTagOrderBlack {Svart vurdering}
translate O OptionsTagOrderOthers {Andre tagger}
translate O OptionsTagOrderSort {Sorter andre tagger alfabetisk (ellers opprinnelig rekkefølge)}
translate O Up {Opp}
translate O Down {Ned}

# Goto game/move dialogs:
translate O LoadGameNumber {Angi partinummer som skal lastes inn:}
translate O GotoMoveNumber {Gå til trekk nummer:}

# Copy games dialog:
translate O CopyAllGames {Kopier alle spill til}
translate O CopyGames {Kopier partier}
translate O CopyConfirm {
Vil du virkelig kopiere de [::utils::thousands $nGamesToCopy] filtrerte partiene fra "$fromName"
 til databasen "$targetName"?
}
translate O CopyErr {Kan ikke kopiere partiene}
translate O CopyErrSource {kildedatabasen}
translate O CopyErrTarget {måldatabasen}
translate O CopyErrNoGames {har ingen partier i sitt filter}
translate O CopyErrReadOnly {er skrivebeskyttet}
translate O CopyErrNotOpen {er ikke åpnet}

# Colors:
translate O LightSquares {Lyse felt}
translate O DarkSquares {Mørke felt}
translate O PickColorFromScreen {Velg farge fra skjermen}
translate O SaveCurrentColors {Lagre gjeldende farger}
translate O SaveCurrentColorsHint {Legg til gjeldende tavlefarger til forhåndsinnstillingslisten}
translate O RemoveSavedColor {Fjern denne lagrede fargeforhåndsinnstillingen}
translate O ColorPresetExists {Disse fargene er allerede lagret som forhåndsinnstilling %d}
translate O SelectedSquares {Merkede felt}
translate O SuggestedSquares {Foreslåtte trekkfelt}
translate O WhitePieces {Hvite brikker}
translate O BlackPieces {Sorte brikker}
translate O WhiteBorder {Hvit ramme}
translate O BlackBorder {Sort ramme}

# Novelty window:
translate O FindNovelty {Finn avvik}
translate O Novelty {Avvik}
translate O NoveltyInterrupt {Avvikssøk avbrutt}
translate O NoveltyNone {Ingen avvik ble funnet i dette partiet}
translate O NoveltyHelp {
Scid vil finne det første trekket i det gjeldende partiet som fører til en stilling som ikke finnes i den valgte databasen eller i ECO-åpningsboken.}

# Sounds configuration:
translate O SoundsFolder {Sound Files Folder} ;# ***
translate O SoundsFolderHelp {The folder should contain the files King.wav, a.wav, 1.wav, etc} ;# ***
translate O SoundsTheme {Lydtema}
translate O SoundsThemeDefault {Standard (Scid)}
translate O SoundsThemeHelp {Bevegelses-/hendelseslyder kommer fra det valgte temaet. For å legge til et tilpasset tema, kopier en mappe med dine egne lyder til temakatalogen.}
translate O SoundsAnnounceOptions {Move Announcement Options} ;# ***
translate O SoundsAnnounceNew {Announce new moves as they are made} ;# ***
translate O SoundsMoveSoundOnly {Bare flytt lyd (deaktiver kunngjøringer)}
translate O SoundsAnnounceForward {Announce moves when moving forward one move} ;# ***
translate O SoundsAnnounceBack {Announce when retracting or moving back one move} ;# ***
translate O SoundsAnnotationCues {Lydsignaler for merknader (!!, !, !?, ?!, ?, ??) og kommentarer når du går videre}
translate O SoundsSoundDisabled {Scid kunne ikke finne Snack-lydpakken ved oppstart;\nLyden er deaktivert.}

# Upgrading databases:
translate O Upgrading {Oppgraderer}
translate O ConfirmOpenNew {
Dette er en database i gammelt format (Scid 3) som ikke kan åpnes i Scid 4, men en ny versjon (Scid 4) har allerede blitt opprettet.

Vil du åpne versjonen som er i det nye formatet?
}
translate O ConfirmUpgrade {
Dette er en database i gammelt format (Scid3). En versjon i nytt format må opprettes før den kan brukes i Scid 4.

Oppgradering vil opprette en ny versjon av databasen.

Dette kan ta en stund, men det trenger kun å gjøres en gang. Du kan avbryte om det tar for lang tid.

Ønsker du å oppgradere databasen nå?
}

# Recent files options:
translate O RecentFilesMenu {Number of recent files in File menu} ;# ***
translate O RecentFilesExtra {Number of recent files in extra submenu} ;# ***

# My Player Names options:
translate O MyPlayerNamesDescription {Skriv inn en liste over foretrukne spillernavn nedenfor, ett navn per linje. Jokertegn (f.eks. "?" for et enkelt tegn, "*" for en sekvens av tegn) er tillatt.
Hver gang et spill med en spiller i listen lastes, vil hovedvinduets sjakkbrett roteres om nødvendig for å vise spillet fra spillerens perspektiv.
}

# Computer Tournament:
translate O configComp {Konfigurer turnering}
translate O Tournament {Turnering}
translate O Available {Tilgjengelig}
translate O Selected {Valgt}
translate O RoundRobin {Round Robin}
translate O Gauntlet {Hanske}
translate O CompGameNext {Neste kamp:}
translate O TimeperGame {Tid per spill}
translate O TimeperMove {Tid per\Flytt}
translate O compStoreTime {Lagringstid:}
translate O Clock {Klokke}
translate O compConcurrent {Samtidige spill:}
translate O compShowBoards {Vis brett}
translate O compCarousel {Karusellsystem}
translate O compSaveEval {Lagre evaluering}
translate O compCanceledGames {Avlyste eller tidsavbrutt spill:}
translate O Replay {Replay}
translate O compStart {Start}
translate O compSave {Lagre etter hvert spill}
translate O compStop {Stopp etter endt handling. spill}
translate O compRunning {Turnering pågår}
translate O Restart {Start på nytt}
translate O compFinished {Turneringen avsluttet}
translate O compStopped {Turneringen stoppet}
translate O compForceDraw {Tving uavgjort}
translate O compForceResign {Tvinge opp}
translate O compAfterMove {Etter flytting:}
translate O compNumMoves {Antall trekk:}
translate O compScoreLess {Poengsum <:}
translate O compScoreGreater {Poengsum >:}
translate O compRepeatReverse {Gjenta omvendt}

#Coach
translate O showblunderexists {Vis at feil eksisterer}
translate O showblundervalue {vise feilverdi}
translate O showscore {vis poengsum}
translate O coachgame {trenerspill}
translate O white {hvit}
translate O black {svart}
translate O both {både}
translate O configurePlayEngine {Spill mot motor}
translate O UseChessClock {Bruk sjakkklokke}
translate O Play {Spille}
translate O Noblunder {Ingen tabbe}
translate O blunder {tabbe}
translate O Noinfo {-- Ingen info --}
translate O moveblunderthreshold {flytting er en tabbe hvis tapet er større enn}
translate O limitanalysis {begrense motoranalysetiden}
translate O seconds {sekunder}
translate O Abort {Avbryt}
translate O Resume {Gjenoppta}
translate O OutOfOpening {Ute av åpning}
translate O NotFollowedLine {Du fulgte ikke linjen}
translate O DoYouWantContinue {Vil du fortsette?}
translate O CoachIsWatching {Treneren ser på}
translate O Ponder {Permanent tenkning}
translate O LimitELO {Begrens ELO-styrken}
translate O DubiousMovePlayedTakeBack {Tvilsomt trekk spilt, vil du ta tilbake?}
translate O WeakMovePlayedTakeBack {Svak trekk spilt, vil du ta tilbake?}
translate O BadMovePlayedTakeBack {Dårlig trekk spilt, vil du ta tilbake?}
translate O Iresign {Jeg sier opp}
translate O ResultSaved {Resultatet er lagret}
translate O yourmoveisnotgood {trekket ditt er ikke bra}
translate O EndOfVar {Slutt på variasjon}
translate O Openingtrainer {Åpningstrener}
translate O DisplayCM {Vis kandidattrekk}
translate O DisplayCMValue {Visningskandidat flytter verdi}
translate O DisplayOpeningStats {Vis statistikk}
translate O ShowReport {Vis rapport}
translate O NumberOfGoodMovesPlayed {gode trekk spilt}
translate O NumberOfDubiousMovesPlayed {tvilsomme trekk spilt}
translate O NumberOfMovesPlayedNotInRepertoire {trekk spilt ikke på repertoar}
translate O NumberOfTimesPositionEncountered {ganger posisjon påtruffet}
translate O PlayerBestMove  {Tillat bare de beste trekk}
translate O OpponentBestMove {Motstanderen spiller de beste trekkene}
translate O OnlyFlaggedLines {Kun flaggede linjer}
translate O resetStats {Tilbakestill statistikk}
translate O Repertoiretrainingconfiguration {Repertoartreningskonfigurasjon}
translate O Loadingrepertoire {Laster repertoar}
translate O Movesloaded {Trekk lastet}
translate O Repertoirenotfound {Repertoar ikke funnet}
translate O Openfirstrepertoirewithtype {Åpne først en repertoardatabase med ikon/type satt til høyre side}
translate O Movenotinrepertoire {Beveg deg ikke i repertoaret}
translate O PositionsInRepertoire {Posisjoner på repertoar}
translate O PositionsNotPlayed {Stillinger ikke spilt}
translate O PositionsPlayed {Stillinger spilt}
translate O Success {Suksess}
translate O DubiousMoves {Tvilsomme trekk}
translate O OutOfRepertoire {OutOfRepertoar}
translate O ConfigureTactics {Konfigurer taktikk}
translate O ResetScores {Tilbakestill score}
translate O LoadingBase {Lastebase}
translate O Tactics {Taktikk}
translate O ShowSolution {Vis løsning}
translate O NextExercise {Neste øvelse}
translate O PrevExercise {forrige øvelse}
translate O StopTraining {Slutt å trene}
translate O Next {Neste}
translate O ResettingScore {Tilbakestiller poengsummen}
translate O LoadingGame {Laster spillet}
translate O MateFound {Kompis funnet}
translate O BestSolutionNotFound {Beste løsningen ble IKKE funnet!}
translate O MateNotFound {Kompis ikke funnet}
translate O ShorterMateExists {Kortere kompis finnes}
translate O ScorePlayed {Score spilt}
translate O Expected {forventet}
translate O ChooseTrainingBase {Velg treningsgrunnlag}
translate O Thinking {Tenker}
translate O AnalyzeDone {Analysen er utført}
translate O WinWonGame {Vinn vunnet spill}
translate O TacticsEngineStartFail {Kunne ikke starte taktikkmotoren: %s}
translate O TacticsEngineGone {Taktikkmotoren stoppet: %s}
translate O TacticsNoAssessment {Motoren ga ingen vurdering for denne stillingen}
translate O Lines {Linjer}
translate O ConfigureUCIengine {Konfigurer UCI-motoren}
translate O SpecificOpening {Spesifikk åpning}
translate O StartNewGame {Start nytt spill}
translate O Opening {Åpning}
translate O StartFromCurrentPosition {Start fra nåværende posisjon}
translate O ShowDigitalClock {Show digital clock}
translate O ClockFromGame {Start from the time recorded in the game}
translate O ClocksContinued {Clocks continued from the game}
translate O ClocksRestarted {Clocks restarted}
translate O FixedDepth {Fast dybde}
translate O Nodes {Noder} 
translate O Depth {Dybde}
translate O Time {Tid} 
translate O SecondsPerMove {Sekunder per trekk}
translate O Engine {Motor}
translate O TimeMode {Tidsmodus}
translate O TimeBonus {Tid + bonus}
translate O TimeMin {min}
translate O TimeSec {sek}
translate O AllExercisesDone {Alle øvelser utført}
translate O FindOpeningErrors {Finn åpningsfeil}
translate O MarkTacticalExercises {Merk taktiske øvelser}
translate O UseBook {Bruk bok}
translate O MultiPV {Flere varianter}
translate O Hash {Hash-minne}
translate O OwnBook {Bruk motorbok}
translate O BookFile {Åpningsbok}
translate O AddScoreToShortAnnotations {Legg poengsum til korte merknader}
translate O AddScoreToAllMoves {Legg til poengsum til alle trekk}
translate O Export {Eksport}
translate O BookPartiallyLoaded {Boken er delvis lastet}
# Opening names used in tacgame.tcl
translate O Reti {Reti}
translate O English {engelsk}
translate O d4Nf6Miscellaneous {1.d4 Nf6 Diverse}
translate O Trompowsky {Trompowsky}
translate O Budapest {Budapest}
translate O OldIndian {Gammel indisk}
translate O BenkoGambit {Benko Gambit}
translate O ModernBenoni {Moderne Benoni}
translate O DutchDefence {nederlandsk forsvar}
translate O Scandinavian {skandinavisk}
translate O AlekhineDefence {Alekhines forsvar}
translate O Pirc {Pirc}
translate O CaroKann {Caro-Kann}
translate O CaroKannAdvance {Caro-Kann Advance}
translate O Sicilian {siciliansk}
translate O SicilianAlapin {Siciliansk Alapin}
translate O SicilianClosed {Siciliansk stengt}
translate O SicilianRauzer {Siciliansk Rauzer}
translate O SicilianDragon {Siciliansk drage}
translate O SicilianScheveningen {Sicilianske Scheveningen}
translate O SicilianNajdorf {sicilianske Najdorf}
translate O OpenGame {Åpne spill}
translate O Vienna {Wien}
translate O KingsGambit {Kongens Gambit}
translate O RussianGame {Russisk spill}
translate O ItalianTwoKnights {Italiensk/To riddere}
translate O Spanish {spansk}
translate O SpanishExchange {Spansk utveksling}
translate O SpanishOpen {Spansk Open}
translate O SpanishClosed {Spansk stengt}
translate O FrenchDefence {Fransk forsvar}
translate O FrenchAdvance {French Advance}
translate O FrenchTarrasch {Fransk Tarrasch}
translate O FrenchWinawer {Fransk Winawer}
translate O FrenchExchange {fransk utveksling}
translate O QueensPawn {Dronningens bonde}
translate O Slav {slavisk}
translate O QGA {QGA}
translate O QGD {QGD}
translate O QGDExchange {QGD Exchange}
translate O SemiSlav {Semi-slavisk}
translate O QGDwithBg5 {QGD med Bg5}
translate O QGDOrthodox {QGD ortodoks}
translate O Grunfeld {Grünfeld}
translate O GrunfeldExchange {Grünfeld Exchange}
translate O GrunfeldRussian {Grünfeld russisk}
translate O Catalan {katalansk}
translate O CatalanOpen {Catalan Open}
translate O CatalanClosed {Katalansk stengt}
translate O QueensIndian {Queen's Indian}
translate O NimzoIndian {Nimzo-indisk}
translate O NimzoIndianClassical {Nimzo-indisk klassisk}
translate O NimzoIndianRubinstein {Nimzo-indiske Rubinstein}
translate O KingsIndian {King's Indian}
translate O KingsIndianSamisch {King's Indian Sämisch}
translate O KingsIndianMainLine {King's Indian Main Line}

# FICS
translate O ConfigureFics {Konfigurer FICS}
translate O FICSGuest {Logg inn som gjest}
translate O FICSServerPort {Serverport}
translate O FICSServerAddress {IP-adresse}
translate O FICSRefresh {Forfriske}
translate O FICSTimesealPort {Tidsegl havn}
translate O FICSSilence {Stillhet}
translate O FICSOffers {Tilbud}
translate O FICSConsole {Konsoll}
translate O FICSGames {Spill}
translate O FICSUnobserve {Slutt å observere spillet}
translate O FICSProfile {Vis historikken og profilen din}
translate O FICSRelayedGames {Reléspill}
translate O FICSFindOpponent {Finn motstander}
translate O FICSTakeback {Tilbaketak}
translate O FICSTakeback2 {Tilbaketak 2}
translate O FICSInitTime {Starttid (min)}
translate O FICSIncrement {Øk (sek)}
translate O FICSRatedGame {Vurdert spill}
translate O FICSAutoColour {automatisk}
translate O FICSManualConfirm {bekrefte manuelt}
translate O FICSFilterFormula {Filtrer med formel}
translate O FICSIssueSeek {Problemsøk}
translate O FICSChallenge {Utfordring}
translate O FICSAccept {akseptere}
translate O FICSDecline {avslå}
translate O FICSColour {Farge}
translate O FICSSend {sende}
translate O FICSConnect {Koble til}
translate O FICSdefaultuservars {Bruk standardvariabler}
translate O FICSObserveconfirm {Vil du observere vilt}
translate O FICSpremove {Aktiver premove}
translate O FICSObserve {Observere}
translate O FICSRatedGames {Vurderte spill}
translate O FICSUnratedGames {Uvurderte spill}
translate O FICSRated {Vurdert}
translate O FICSUnrated {Ikke vurdert}
translate O FICSRegisteredPlayer {Kun registrerte spillere}
translate O FICSFreePlayer {Kun gratis spiller}
translate O FICSNetError {Nettverksfeil\Kan ikke koble til}
translate O OptionsFICS {FICS}
translate O FICSTerminalColor {Terminalfarge}
translate O FICSTextColor {Tekstfarge}

# Game review

# Correspondence Chess Dialogs:
translate O CCDlgCGeneraloptions {Generelle alternativer}
translate O CCDlgLoginName  {Påloggingsnavn:}
translate O CCDlgPassword   {Passord:}
translate O CCDlgShowPassword {Vis passord}

# Rotate the board (board context menu)
translate O IERotate  {Rotere}

translate O Board {Borde}
translate O showGameInfo {Vis spillinformasjon}
translate O autoResizeBoard {Automatisk endring av størrelse på brett}
translate O DockTop {Flytt til toppen}
translate O DockBottom {Flytt til bunnen}
translate O DockLeft {Flytt til venstre}
translate O DockRight {Flytt til høyre}
translate O Undock {Koble fra}
translate O Dock {Dokk}

# Switcher window
translate O AboutDatabase {Om denne databasen}
translate O ChangeIcon {Endre ikon...}
translate O NewGameListWindow {Nytt spilllistevindu}
translate O LoadatStartup {Last ved oppstart}

# Gamelist window
translate O ShowHideDB {Vis/skjul databaser}
translate O ChangeFilter {Bytt filter}
translate O ChangeLayout {Last inn/Lagre/Endre sorteringskriterier og kolonneoppsett}
translate O ShowHideStatistic {Vis/skjul statistikk}
translate O BoardFilter {Vis kun spill som samsvarer med gjeldende brettposisjon}
translate O CopyGameTo {Kopier spillet til}
translate O FindBar {Finn Bar}
translate O FindCurrentGame {Finn gjeldende spill}
translate O DeleteGame {Slett spillet}
translate O UndeleteGame {Angre sletting av spill}
translate O ResetSort {Tilbakestill sortering}
translate O LayoutExists {Layout '%s' eksisterer allerede.}
translate O ConfirmDeleteLayout {Er du sikker på at du vil slette layouten '%s'?}
translate O NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate O ConfirmStripGames {Vil du fjerne kommentarer og varianter fra %d valgte spill?}

translate O ConvertNullMove {Konverter null-trekk til kommentarer}
translate O ExportNagComments {Skriv symboler Lichess ignorerer (bedre trekk, verre trekk...) som kommentarer}
translate O SetupBoard {Oppsettbrett}
translate O Rotate {Rotere}
translate O SwitchColors {Bytt farger}
translate O FlipBoard {Flipbrett}
translate O Board3D {3D-brett}
translate O Board3DReset {Tilbakestill}
translate O Board3DResetTip {Tilbakestill kameraet til standardvisning}
translate O Board3DZoomIn {Zoom inn}
translate O Board3DZoomOut {Zoom ut}
translate O Board3DDragToRotate {Dra for å rotere}
translate O Board3DScrollToZoom {Rull for å zoome}
translate O ImportPGN {Importer PGN-spill}
translate O ImportingFiles {Importerer PGN-filer inn}
translate O ImportingFrom {Importerer fra}
translate O ImportingIn {Importer spill inn}
translate O ChessBaseDatabases {ChessBase databaser}
translate O ExportToChessBase {Eksporter til ChessBase}
translate O ChessBaseExportNote {Oppretter en ChessBase-database i 2CBH-formatet, som åpnes i ChessBase 17 (2022) og senere.}
translate O ExportingTo {Eksporterer til}
translate O Exported {Eksportert}
translate O ExportLeftOut {Utelatt kan ikke ChessBase lagre dem: %d-tagger, %d ekstra NAG-er, %d firkanter eller piler som ikke er grønne, gule eller røde.}
translate O ImportExportFolderTitle {Importer eller eksporter databaser}
translate O SourceFolder {Kilde mappe:}
translate O DestinationFolder {Destinasjonsmappe:}
translate O KeepFolderStructure {Behold mappestrukturen}
translate O KeepFolderStructureHelp {Hver undermappe av kilden får samme undermappe i destinasjonen.}
translate O AllInOneFolder {Alt i én mappe}
translate O AllInOneFolderHelp {Hver database går rett inn i målmappen; gjentatte navn får _2, _3...}
translate O ConvertFolderNote {Hver .pgn-, .2cbh- og .cbh-fil, inkludert undermapper, blir en ny Scid-database (.si5). Databaser som allerede er i destinasjonen blir stående urørt.}
translate O FolderImport {Import: PGN- og ChessBase-filer blir Scid-databaser}
translate O FolderExport {Eksport: Scid-databaser blir ChessBase-databaser (2CBH)}
translate O ExportFolderNote {Hver Scid-database (.si5), inkludert undermapper, blir en ny ChessBase-database (.2cbh). Databaser som allerede er i destinasjonen blir stående urørt.}
translate O Convert {Konvertere}
translate O ChooseBothFolders {Velg en eksisterende kildemappe og en eksisterende målmappe.}
translate O AlreadyExistsSkipped {hoppet over, eksisterer allerede}
translate O CannotRemoveFile {Kunne ikke fjerne en delvis databasefil:}
translate O ConvertFolderDone {Databaser opprettet: %d, hoppet over: %d, mislyktes: %d.}
translate O PgnAndChessBase {PGN- og ChessBase-filer}
translate O ImportErrorsWarnings {Feil/advarsler:}
translate O NoImportErrorsWarnings {uten feil eller advarsler.}
translate O UseLastTag {Bruk siste\nspillets tagger}
translate O Random {Tilfeldig}
translate O BackToMainline {Gå tilbake til hovedlinjen}
translate O LeaveVariant {La variant}
translate O Autoplay {Automatisk avspilling}
translate O ShowHideCoords {Vis/skjul koordinering.}
translate O ShowHideEvalBar {Vis/skjul evalueringslinje}
translate O ShowHideMaterial {Vis/skjul materiale}
translate O SelectMarker {Velg Marker}
translate O FullScreen {Fullskjerm}
translate O FilterStatistic {Filtrer statistikk}
translate O MakeCorrections {Foreta rettelser}
translate O Surnames {Etternavn}
translate O Ambiguous {Tvetydig}

#Preferences Dialog
translate O OptionsToolbar "Verktøylinje i hovedvindu"
translate O OptionsBoard "Brett"
translate O OptionsAnalysis {Analyse}
translate O OptionsSearch {Søk}
translate O OptionsSearchKeepAbove {Hold søkevinduer over hovedvinduet}
translate O OptionsSearchCloseAfter {Lukk et søkevindu etter et søk}
translate O OptionsMisc {Diverse}
translate O OptionsQuickFindOwnRow {Plasser Hurtigsøk-linjen på sin egen rad}
translate O OptionsQuickFindOwnRowDesc {Vis Hurtigsøk-søkelinjen på en egen rad under menylinjen i stedet for ved siden av Hjelp i topplinjen.}
translate O OptionsEvalBarRange {Evaluering Bar Range}
translate O OptionsBoardSize "Brettstørrelse"
translate O OptionsBoardPieces "Brikkeutseende"
translate O OptionsInternationalization "Internasjonalisering"
translate O OptionsTablebaseDir "Velg opptil 4 tabellgrunnmapper:"

# Evaluation bar
translate O BestMoveArrow "Beste flyttepil"
translate O NewLocalEngine "+ Ny motor..."

# Batch Annotate
translate O BatchAnnotate {Batch Annotate}
translate O BatchEngineSelection {Motorvalg}
translate O BatchChessEngine {Sjakkmotor:}
translate O BatchNumberOfInstances {Antall forekomster:}
translate O BatchTimePerMove {Tid per trekk (sek):}
translate O BatchAnnotateBlunders {Merk kun feil}
translate O BatchBlunderThreshold {Bommertsgrense:}
translate O BatchVariationLength {Variasjonslengde (bevegelser):}
translate O BatchOpeningBook {Åpningsbok}
translate O BatchUseBook {Bruk bok}
translate O BatchAnnotateVariations {Kommenter varianter}
translate O BatchShortAnnotations {Korte merknader}
translate O BatchAddScoreToShort {Legg poengsum til korte merknader}
translate O BatchClearOld {Fjern gamle kommentarer og varianter}
translate O BatchInitializingEngines {Initialiserer motorer...}
translate O BatchAnalyzingGames {Analyserer spill...}
translate O BatchProgress {Batchkommentarfremgang}
translate O BatchComplete {Batch-annotering fullført!}
translate O BatchCancelled {Batch-anmerkning kansellert}
translate O BatchStart {Start}
translate O BatchCancel {Kansellere}
translate O BatchCompleted {fullført}
translate O BatchGames {spill}
translate O BatchProcessed {behandlet}
translate O BatchUnscoredPlies {halvtrekk uten dom: %s}
translate O TablebaseWindow {Tablebase-vindu}
translate O TBWinMoves {--- Vinnende trekk ---}
translate O TBDrawMoves {--- Tegning Moves ---}
translate O TBLossMoves {--- Tapte trekk ---}
translate O TBUnknownMoves {--- Ukjente trekk ---}
translate O TBNoMoves {Ingen lovlige trekk funnet.}
translate O TBTooMany {For mange stykker. Lichess bordbunn støtter opptil 7 deler.}
translate O TBQuerying {Spørrer Lichess API...}
translate O TBError {Feil ved start av curl for å spørre Lichess.}
translate O TBQueryError {Ugyldig svar fra tablebase API.}
translate O TBNotFound {Finner ikke posisjon i tabellbase eller API-feil.}
translate O TBCategory {Stillingskategori:}
translate O TBTrainingHidden {(Opplæringsmodus; resultatene er skjult)}
translate O TBRefresh {Forfriske}
translate O TBLookupTitle {Tabellbaseoppslag}
translate O TBResultTitle {Lichess Sluttspilltabellbaseresultat}
translate O TBPosition {Stilling:}
translate O TBBestMove {Beste trekk: %s}
translate O TBLookupFailed {Kunne ikke spørre tabellbase: %s}
translate O TBEmptyResponse {Tabellbasen returnerte et tomt svar.\n\nDette betyr vanligvis at forespørselen ble blokkert (proxy, brannmur eller antivirus) eller at nettverkstilkoblingen mislyktes. Vennligst prøv igjen.}
translate O TBUnexpectedResponse {Uventet svar fra tabellbasen:}
translate O TBNoCategory {Kunne ikke lese tabellbasesvaret (intet kategorifelt):}
translate O TBWin {Denne stillingen er **vinnende** for %s.}
translate O TBWinDTZ {Posisjonen kan vinnes i %s halve trekk til neste fangst- eller bondetrekk.}
translate O TBWinMate {Tvunget kompis i %s halve trekk.}
translate O TBLoss {Denne posisjonen er **tap** for %s (vinner for %s).}
translate O TBLossDTZ {%s kan vinne i %s halvtrekk til neste fangst- eller bondetrekk.}
translate O TBLossMate {%s har en tvunget kompis i %s halvtrekk.}
translate O TBDraw {Denne posisjonen er en **uavgjort** med perfekt spill.}
translate O TBCursedWin {Denne posisjonen er en **forbannet seier** for %s.}
translate O TBCursedWinWhy {Mens man vinner teknisk, vil 50-trekksregelen nås før konvertering med mindre motstanderen gjør en feil.}
translate O TBBlessedLoss {Denne stillingen er et **velsignet tap** for %s.}
translate O TBBlessedLossWhy {Mens han taper teknisk, kan %s tvinge frem uavgjort etter 50-trekksregelen med perfekt forsvar.}
translate O TBMaybeWin {Denne posisjonen er en **sannsynlig seier** for %s (delvis 8-manns analyse).}
translate O TBMaybeWinWhy {Tabellbaseanalysen er ufullstendig for denne stillingen på 8 personer, men de tilgjengelige dataene antyder en vinnerposisjon.}
translate O TBMaybeLoss {Denne stillingen er et **sannsynlig tap** for %s (delvis 8-manns analyse).}
translate O TBMaybeLossWhy {Tabellbaseanalysen er ufullstendig for denne 8-mannsstillingen, men de tilgjengelige dataene tyder på en tapsposisjon.}
translate O TBDistanceToConversion {Avstand til konvertering: %s halve bevegelser.}
translate O TBOutsideCoverage {Denne posisjonen er utenfor bordbunnsdekningen.}
translate O TBSyzygyWin {Denne posisjonen er **vinnende** for %s, men 50-trekksregelen kan tillate uavgjort.}
translate O TBSyzygyWinWhy {Tabellbasens avstand til neste fangst eller bondetrekk er avrundet, så den kan ikke fortelle om gevinsten kommer i tide.}
translate O TBSyzygyLoss {Denne posisjonen er **tap** for %s, men 50-trekksregelen kan tillate remis.}
translate O TBSyzygyLossWhy {Tabellbasens avstand til neste fangst eller bondetrekk er avrundet, så den kan ikke fortelle om %s vinner i tide.}

# ICCF (International Correspondence Chess Federation)
menuText O ToolsTrainICCF "Spill på ICCF" 0 {Spill på ICCF}
translate O ICCFTitle {Spill på ICCF}
translate O ICCFLogin {Brukernavn}
translate O ICCFPassword {Passord}
translate O ICCFConnect {Koble til}
translate O ICCFClose {Lukke}
translate O ICCFUpdateGames {Oppdater spill}
translate O ICCFSendMoves {Send trekk}
translate O ICCFEvaluate {Evaluere}
translate O ICCFEvaluating {Evaluerer spillet %s av %s...}
translate O ICCFEvaluated {Evaluert: %s trekk lagt til, %s hoppet over, %s mislyktes}
translate O ICCFEvaluateNoEngine {Ingen motor er tilgjengelig. Tilordne en motor til F2-snarveien i Konfigurer motorer først.}
translate O ICCFYourMessage {Din melding}
translate O ICCFGameID {Spill}
translate O ICCFOpponent {Motstander}
translate O ICCFEvent {Hendelse}
translate O ICCFLastMove {Siste trekk}
translate O ICCFSent {Sendt}
translate O ICCFYourMove {Ditt trekk}
translate O ICCFOfferDraw {Tilbudstrekning}
translate O ICCFResign {Si opp}
translate O ICCFWaiting {Venter}
translate O ICCFYourTurn {Din tur}
translate O ICCFCredentialsNeeded {Vennligst skriv inn ditt ICCF-brukernavn og passord.}
translate O ICCFUpdating {Henter spill fra ICCF-serveren...}
translate O ICCFGamesUpdated {Spill: %s lagt til, %s trekk oppdatert, %s oppdatert}
translate O ICCFSendingMoves {Sender trekk til ICCF-server...}
translate O ICCFMovesSent {Flytt sendt: %s vellykket, %s mislyktes}
translate O ICCFNoGamesFound {Ingen spill funnet.}
translate O ICCFFilterError {Filterfeil.}
translate O ICCFConnectionFailed {Kunne ikke koble til ICCF-serveren. Sjekk nettverket ditt.}
translate O ICCFAuthFailed {Autentisering mislyktes. Sjekk brukernavnet og passordet ditt.}
translate O ICCFNeedUpdate {Vennligst trykk "Oppdater spill" først for å hente gjeldende spilldata fra serveren.}
translate O ICCFNoDatabase {Ingen database er åpen for øyeblikket. Vennligst åpne en database først.}
translate O ICCFMyTime {Klokken min}
translate O ICCFOppTime {Opp Klokke}
translate O ICCFDrawOffered {Trekning tilbys}
# LSS (Lechenicher SchachServer)
menuText O ToolsTrainLSS "Spill på LSS" 0 {Spill på Lechenicher SchachServer}
translate O LSSTitle {Spill på LSS - Lechenicher SchachServer}
translate O LSSConfigure {Konfigurer LSS}
translate O LSSServer {LSS-server}
translate O LSSLogin {Brukernavn}
translate O LSSPassword {Passord}
translate O LSSConnect {Koble til}
translate O LSSClose {Lukke}
translate O LSSUpdateGames {Oppdater spill}
translate O LSSSendMoves {Send trekk}
translate O LSSEvaluate {Evaluere}
translate O LSSEvaluating {Evaluerer spillet %s av %s...}
translate O LSSEvaluated {Evaluert: %s trekk lagt til, %s hoppet over, %s mislyktes}
translate O LSSEvaluateNoEngine {Ingen motor er tilgjengelig. Tilordne en motor til F2-snarveien i Konfigurer motorer først.}
translate O LSSGamesList {Spillliste}
translate O LSSOpponentMessage {Motstanders melding}
translate O LSSYourMessage {Din melding}
translate O LSSGameID {Spill}
translate O LSSOpponent {Motstander}
translate O LSSTime {Tid}
translate O LSSWhiteElo {WElo}
translate O LSSBlackElo {BElo}
translate O LSSEvent {Hendelse}
translate O LSSLastMove {Siste trekk}
translate O LSSSent {Sendt}
translate O LSSYourMove {Ditt trekk}
translate O LSSOfferDraw {Tilbudstrekning}
translate O LSSResign {Si opp}
translate O LSSWaiting {Venter}
translate O LSSYourTurn {Din tur}
translate O LSSCredentialsNeeded {Vennligst skriv inn ditt LSS-brukernavn og passord.}
translate O LSSUpdating {Henter spill fra LSS-server...}
translate O LSSGamesUpdated {Spill: %s lagt til, %s trekk oppdatert, %s oppdatert}
translate O LSSSendingMoves {Sender trekk til LSS-server...}
translate O LSSMovesSent {Flytt sendt: %s vellykket, %s mislyktes}
translate O LSSNoGamesFound {Ingen spill funnet.}
translate O LSSFilterError {Filterfeil.}
translate O LSSConnectionFailed {Kunne ikke koble til LSS-serveren. Sjekk nettverket ditt.}
translate O LSSAuthFailed {Autentisering mislyktes. Sjekk brukernavnet og passordet ditt.}
translate O LSSNeedUpdate {Vennligst trykk "Oppdater spill" først for å hente gjeldende spilldata fra serveren.}
translate O LSSNoDatabase {Ingen database er åpen for øyeblikket. Vennligst åpne en database først.}
translate O LSSGameNumber {LSS}
translate O LSSMyTime {Min tid}
translate O LSSOppTime {Opp tid}
translate O LSSDrawOffered {Trekning tilbys}

# RTF Export and Import
translate O RtfExportTitle {Eksporter til RTF-fil}
translate O RtfExportError {Feil ved eksport til RTF}
translate O RtfImportTitle {Importer RTF-fil}
translate O RtfImportError {Feil ved import av RTF-fil}
translate O RtfNotScidFile {Denne filen ble ikke eksportert av scidCommunity med kommentarformatering, eller den er ødelagt.}
translate O RtfImportSuccess {Spillet ble importert til utklippstavledatabasen.}
translate O RtfImportSuccessMulti {%d spill ble importert til utklippstavledatabasen.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate O ReviewProgressTitle {Gjennomgå fremdriften}
translate O ReviewProgressIdle {Ingen gjennomgang kjører}
translate O ReviewProgressGameOf {spill %s av %s}
translate O ReviewProgressEngineWindow {Motorvinduer %s}
translate O ReviewProgressRapid {Rask merknad}
translate O FinishGameGameChanged {spillet endret seg mens Finish Game kjørte; ingenting ble skrevet}
translate O FinishGameAtEnd {Fullfør Spillet starter fra slutten av hovedlinjen; gå til slutten av spillet først}
# CQL search:
translate O CQLQuery {CQL-spørring}
translate O CQLQueryHint {CQL-spørring, f.eks. cql() mate eller cql(:gamenumber 1 10) K. Ctrl+Enter søker.}
translate O CQLQueryEmpty {Skriv inn en CQL-spørring før du søker.}
translate O CQLSearchFailed {CQL-søket mislyktes:}
translate O CQLUnreadableGames {%d parti(er) kunne ikke leses}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate O NagLimitReached {This move already carries the maximum number of annotation symbols}

translate O StackTitle {Rediger stabelen}
translate O StackEdit {Rediger stabelen}
translate O StackChain {Kjede}
translate O StackWholeChain {Påføres hele kjeden}
translate O StackEvaluates {Vurderer som}
translate O StackStep {Skritt}
translate O StackOperator {Operatør}
translate O StackGroup {Gruppe}
translate O StackUngroup {Del grupperingen}
translate O StackGroupNeeds {Gruppe bryter trinn som står i samme liste; disse er innenfor forskjellige parenteser. Del dem opp først.}
translate O StackMatchInverted {Match omvendt}
translate O StackNegate {Neger stabelen}
translate O StackApply {Påfør og kjør på nytt}
translate O StackInvert {Inverter}
translate O StackInvertHint {komplement til resultatet ovenfor}
translate O StackRemoved {%s spill er fjernet}
translate O StackRemovedOne {1 spill}
translate O StackRemove {Fjerne}
translate O StackNone {Ingenting brukes på hele kjeden.}
translate O StackNothing {Ingenting å kjøre på nytt.}
translate O StackFreeTip {Ingenting å kjøre på nytt: trinnene før tipset er allerede der, i %s databaser.}
translate O StackRerun {Kjører %s av %s trinn på nytt i %s databaser.}
translate O StackReplaying {Påføring av stabelen på nytt}
translate O StackReplayingBase {Bruker stabelen på nytt på %s}
translate O StackReapplying {Bruker trinn %s av %s på nytt: %s}
translate O StackEarlier {… %s tidligere}
translate O StackInvertLine {snu hele resultatet}
translate O StackRemoveLine {fjern deretter %s spill}
translate O StackRemoveLineOne {fjern deretter 1 spill}
translate O StackHeader {Overskriftssøk}
translate O StackPosition {Posisjon}
translate O StackCQL {CQL}
translate O StackTags {Tagger}
translate O MergedRemoveFromFilter {Fjern fra filteret}

# Download Manager
translate O DmTabEngines {Motorer}
translate O DmTabDatabases {Databaser}
translate O DmTabStudies {Studier}
translate O DmTabLocal {Lokalt}
translate O DmTabCloud {Sky}
translate O DmTabOtherLucas {Annet (Lucas Chess)}
translate O DmTabEndgames {Sluttspill}
translate O DmTabOpenings {Åpninger}
translate O DmTabMiddlegames {Mellomspill}
translate O DmTabGameCollections {Spillsamlinger}
translate O DmTabTournaments {Turneringsspill}
translate O DmDetails {Detaljer}
translate O DmOpenWebsite {Åpne nettstedet}
translate O DmFilter {Filter}
translate O DmShowAvailOnly {Vis kun tilgjengelig}
translate O DmLoadLocalEngine {Last inn lokal motor...}
translate O DmOpenLocalDb {Åpne lokal fil...}
translate O DmOpenLocalPgn {Åpne lokal PGN...}
translate O DmCloudHint {Legg til en skyevalueringstjeneste til motorlisten din for å analysere posisjoner direkte inne i motorvinduet (F2 / F3).}
translate O DmCloudEngine {Cloud Engine}
translate O DmColName {Navn}
translate O DmColVersion {Versjon}
translate O DmColReleaseDate {Utgivelsesdato}
translate O DmColOwner {Eier}
translate O DmColSize {Størrelse}
translate O DmColSource {Kilde}
translate O DmColStatus {Status}
translate O DmColLucasElo {Lucas ELO-innstillinger}
translate O DmColProvider {Leverandørens URL}
translate O DmColType {Type}
translate O DmColGames {Spill}
translate O DmColPlayers {Spillere}
translate O DmColMethod {Metode}
translate O DmColTitle {Tittel}
translate O DmColAuthor {Forfatter}
translate O DmStatusInstalled {Installert}
translate O DmStatusAdded {Lagt til}
translate O DmStatusAvailable {Tilgjengelig}
translate O DmStatusUnavailable {Utilgjengelig}
translate O DmInstall {Installer}
translate O DmReinstall {Installer på nytt}
translate O DmRemove {Fjerne}
translate O DmAdd {Legge til}
translate O DmReady {Ferdig.}
translate O DmCancelling {Stopper...}
translate O DmSelectItemHint {Velg et element ovenfor for å se detaljer og installere.}
translate O DmBrowseLichess {Bla gjennom Lichess...}
translate O DmBrowseListudy {Bla gjennom liste...}
translate O DmDirectImport {Importer etter URL / ID eller Lichess brukernavn}
translate O DmStudyUrlLabel {Studiens URL/ID:}
translate O DmImportUrl {Import}
translate O DmLichessUserLabel {Lichess Bruker:}
translate O DmFetchUser {Hent}
translate O DmCloudAdded {Lagt til skymotor "%s".}
translate O DmCloudAddedMsg {Skymotoren «%s» er lagt til motorlisten din.

Du kan åpne den fra Verktøy > Konfigurer motorer eller direkte via "Åpne motorvindu"-knappen.}
translate O DmEngineInstalledMsg {Motoren "%s" er installert og lagt til motorlisten din.

Sted: %s}
translate O DmLocalEngineLoadedMsg {Lastet den lokale UCI-motoren "%s" og la den til motorlisten din.

Sted: %s}
translate O DmRemoveConfirm {Vil du fjerne «%s» fra motorlisten din?}
translate O DmRemoveConfirmFiles {Vil du fjerne «%s» fra motorlisten din?

Klikk Ja for også å slette den nedlastede motormappen på disken:
%s

Klikk Nei for å fjerne bare forhåndsinnstillingen for motorliste, eller Avbryt for å beholde den.}
translate O DmRemoved {Fjernet "%s".}
translate O DmRemovedFolderLeft {Fjernet "%s" fra motorlisten din, men mappen kunne ikke slettes (kjører motoren fortsatt?). Du kan slette den selv:
%s}
translate O DmInstallFailed {Kunne ikke installere "%s":

%s}
translate O DmStudyUrlEmpty {Skriv inn en Lichess studie-URL/ID (f.eks. https://lichess.org/study/ZkCxh0nB) eller en listestudie-URL.}
translate O DmStudyUrlInvalid {Ukjent studielink eller ID. Lim inn en Lichess studie-URL/ID eller en Listudy-studie-URL (https://listudy.org/en/studies/...).}
translate O DmLichessUserEmpty {Skriv inn et Lichess brukernavn for å vise de offentlige studiene deres.}
translate O DmLichessUserNone {Ingen offentlige studier ble funnet for Lichess-brukeren "%s".}
translate O DmLichessUserFound {Lastet %d offentlige studier av %s.}
translate O DmCancelCloseConfirm {En nedlasting pågår for øyeblikket. Vil du stoppe det og lukke nedlastingsbehandlingen?}
}
# end of english.tcl


############################################################
#
# Norwegian tip of the day
# Machine-translated scaffold - please review and correct.

set tips(O) {
  {
    scidCommunity har over 40 <a Index>hjelpesider</a>, og i de fleste scidCommunity-vinduer vil et trykk på <b>F1</b>-tasten produsere hjelpesiden om det vinduet.
  }
  {
    Noen scidCommunity-vinduer (f.eks. spillinformasjonsområdet, databasen <a Switcher>switcher</a>) har en meny med høyre museknapp. Prøv å trykke på høyre museknapp i hvert vindu for å se om det har en og hvilke funksjoner som er tilgjengelige.
  }
  {
    scidCommunity tilbyr deg mer enn én måte å legge inn sjakktrekk, slik at du kan velge det som passer deg best. Du kan bruke musen (med eller uten bevegelsesforslag) eller tastaturet (med eller uten fullføring av bevegelse). Les hjelpesiden for <a Moves>inntasting av sjakktrekk</a> for detaljer.
  }
  {
    Hvis du har noen få databaser du åpner ofte, legg til et <a Bookmarks>bokmerke</a> for hver enkelt, og så vil du kunne åpne dem raskere ved å bruke bokmerkemenyen.
  }
  {
    Du kan følge store sjakkturneringer i sanntid ved å bruke <b>Open Lichess Tournament</b>-funksjonen i <b>File</b>-menyen. scidCommunity vil automatisk overvåke og oppdatere live-spillene for deg.
  }
  {
    Du kan se alle trekkene i det gjeldende spillet (med alle varianter og kommentarer) ved å bruke <a PGN>PGN-vinduet</a>. I PGN-vinduet kan du gå til et hvilket som helst trekk ved å klikke med venstre museknapp på det, eller bruke midt- eller høyre museknapp for å se en forhåndsvisning av den posisjonen.
  }
  {
    Du kan kopiere spill fra en database til en annen ved å dra og slippe med venstre museknapp i <a Switcher>databasebyttervinduet </a>.
  }
  {
    scidCommunity kan åpne PGN-filer, selv om de er komprimert med Gzip (med et .gz-filnavnsuffiks). PGN-filer åpnes skrivebeskyttet, så hvis du ønsker å redigere en PGN-fil i scidCommunity, oppretter du en ny scidCommunity-database og kopierer PGN-filspillene til den ved å bruke <a Switcher>database switcher</a>.
  }
  {
    Hvis du har en stor database du bruker med <a Tree>tree</a>-vinduet ofte, er det verdt å velge <b>Fyll cache-fil</b> fra filmenyen i trevinduet. Dette vil huske trestatistikk for mange vanlige åpningsposisjoner, noe som gjør tretilgang raskere for databasen.
  }
  {
    <a Tree>treet</a>-vinduet kan vise deg alle trekk som er spilt fra gjeldende posisjon, men hvis du også vil se alle trekkordrene som nådde denne posisjonen, kan du finne dem ved å generere en <a OpReport>åpningsrapport</a>.
  }
  {
    For raskt å importere dine egne spill fra nettsider, bruk <b>Import my Lichess</b> eller <b>Import my chess.com</b> fra <b>File</b>-menyen. Bare skriv inn brukernavnet ditt og en startdato for å laste ned spillene dine med full metadata.
  }
  {
    I <a GameList>spillliste</a>-vinduet, trykk venstre eller høyre museknapp på overskriften til hver kolonne for å justere bredden.
  }
  {
    Med <a PInfo>spillerinformasjon</a>-vinduet (bare klikk på et av spillernes navn i spillinformasjonsområdet under hovedvinduets sjakkbrett for å åpne det), kan du enkelt stille inn <a Searches Filter>filteret</a> til å inneholde alle spill av en bestemt spiller med et bestemt resultat ved å klikke på en verdi som vises <red> i rød tekst </red>.
  }
  {
    Når du studerer en åpning, kan det være veldig nyttig å gjøre et <a Searches Board>brettsøk</a> med <b>Pawns</b> eller <b>Files</b> alternativet på en viktig åpningsposisjon, da dette kan avsløre andre åpninger som når samme bondestruktur.
  }
  {
    I spillinformasjonsområdet (under sjakkbrettet) kan du trykke på høyre museknapp for å lage en meny for å tilpasse den. For eksempel kan du få scidCommunity til å skjule neste trekk, noe som er nyttig for trening ved å spille gjennom et spill som gjetter trekkene.
  }
  {
    Hvis du ofte utfører mye database <a Maintenance>vedlikehold</a> på en stor database, kan du utføre flere vedlikeholdsjobber samtidig ved å bruke <a Maintenance Cleaner>cleaner</a>.
  }
  {
    <a PGN>PGN-vinduet</a> har hurtigtilgangsknapper for å laste opp ditt nåværende spill til <b>Lichess.org</b> eller <b>Chess.com</b>. Dette lar deg bruke deres kraftige skybaserte motoranalyse og delingsfunksjoner umiddelbart.
  }
  {
    Hvis du har en stor database der de fleste spillene har en EventDate og du vil ha spillene i datorekkefølge, vurder å <a Sorting>sorting</a> den etter EventDate og deretter Event i stedet for Date og deretter Event, da dette vil bidra til å holde spill i samme turnering med forskjellige datoer sammen (forutsatt at de alle har samme EventDate, selvfølgelig).
  }
  {
    Før <a Maintenance Twins>sletter tvillingspill</a>, er det en god idé å <a Maintenance Spellcheck>stavesjekke</a> databasen din, siden dette vil gjøre det mulig for scidCommunity å finne flere tvillinger og merke dem for sletting.
  }
  {
    <a Flags>Flagg</a> er nyttige for å markere databasespill med egenskaper du kanskje vil søke etter på et senere tidspunkt, som bondestruktur, taktikk osv. Du kan søke etter flagg med et <a Searches Header>hodesøk</a>.
  }
  {
    For å finne de mest fremtredende spillene (med høyt rangerte motstandere) som når en bestemt posisjon, åpner du <a Tree>treet</a>-vinduet og åpner listen over beste spill derfra. Du kan til og med begrense listen over beste spill til kun å vise spill med et bestemt resultat.
  }
  {
    Bruk <b>chessdb Engine Tree</b>-knappen i <a PGN>PGN-vinduet</a> for å konsultere <b>ChessDB.cn</b> skydatabasen. Den inneholder milliarder av forhåndsanalyserte stillinger og datamaskinevalueringer for nesten alle åpninger.
  }
  {
    En fin måte å studere en åpning ved å bruke en stor database med spill er å slå på treningsmodus i <a Tree>tree</a>-vinduet, og deretter spille mot databasen for å se hvilke linjer som forekommer ofte.
  }
  {
    Hvis du har to databaser åpne, og ønsker å se <a Tree>tree</a>-statistikk for den første databasen mens du undersøker et spill fra den andre databasen, trykker du bare på <b>Lock</b>-knappen i trevinduet for å låse den til den første databasen og deretter bytte til den andre basen.
  }
  {
    <a Tmt>turneringsfinneren</a> er ikke bare nyttig for å finne en bestemt turnering, men kan også brukes til å se hvilke turneringer en bestemt spiller har konkurrert i nylig eller bla gjennom de beste turneringene som spilles i et bestemt land.
  }
  {
    Det er en rekke vanlige mønstre definert i <a Searches Material>Material/Pattern</a> søkevinduet som du kan finne nyttige for åpninger eller mellomspillstudier.
  }
  {
    Når du søker etter en bestemt materiell situasjon i <a Searches Material>Material/Pattern</a> søkevinduet, er det ofte nyttig å begrense søket til spill som matcher i minst et par halve trekk for å eliminere spill der den søkte situasjonen bare skjedde kort.
  }
  {
    Hvis du når et sluttspill med 7 eller færre brikker, klikk på <b>Table Base</b>-knappen i <a PGN>PGN-vinduet</a> for å få perfekt analyse fra Lichess sluttspilltabellbaser.
  }
  {
    Hvis du har en viktig database du ikke vil endre ved et uhell, velger du <b>Skrivebeskyttet...</b> fra <b>Fil</b>-menyen etter å ha åpnet den, eller endre filtillatelsene til å være skrivebeskyttet.
  }
  {
    Hvis du bruker XBoard eller WinBoard (eller et annet sjakkprogram som kan kopiere en sjakkposisjon i standard FEN-notasjon til utklippstavlen) og ønsker å kopiere den nåværende sjakkposisjonen til scidCommunity, er den raskeste og enkleste måten å velge <b>Kopier posisjon</b> fra Fil-menyen i XBoard/WinBoard, deretter <b>Lim inn startbrett</b> fra Rediger-menyen i scidCommunity.
  }
  {
    I et <a Searches Header>header-søk</a>, er navn på spiller/begivenhet/nettsted/runde skille mellom store og små bokstaver og samsvarer hvor som helst i et navn. Du kan velge å gjøre et søk med jokertegn som skiller mellom store og små bokstaver (der "?" = et enkelt tegn og "*" = null eller flere tegn) ved å skrive inn søketeksten "i anførselstegn". Skriv for eksempel "*BEL" (med anførselstegn) i sidefeltet for å finne alle spill som spilles i Belgia, men ikke Beograd.
  }
  {
    Hvis du vil korrigere et trekk i et spill uten å tape alle trekkene som er spilt etter det, åpner du <a Import>Import</a>-vinduet, trykker på <b>Lim inn gjeldende spill</b>-knappen, redigerer feil trekk og trykker deretter <b>Import</b>.
  }
  {
    Hvis du har en ECO-klassifiseringsfil lastet, kan du gå til den dypeste klassifiserte posisjonen i det gjeldende spillet med <b>Identifiser åpning</b> i <b>Spill</b>-menyen (snarvei: Ctrl+Shift+D).
  }
  {
    Hold deg oppdatert med de nyeste spillene fra hele verden ved å bruke <b>Last ned TWIC Games</b> i <b>Tools</b>-menyen. Den laster automatisk ned og åpner den siste ukentlige PGN fra <b>The Week In Chess</b>.
  }
  {
    Hvis du vil sjekke størrelsen på en fil eller datoen for siste endring før du åpner den, bruk <a Finder>filsøkeren</a> for å åpne den.
  }
  {
    En <a OpReport>åpningsrapport</a> er flott for å lære mer om en bestemt stilling. Du kan se hvor godt det scorer, om det fører til hyppige korte trekninger og vanlige posisjonstemaer.
  }
  {
    Du kan legge til de vanligste merknadssymbolene (!, !?, +=, osv.) til gjeldende trekk eller posisjon med hurtigtaster uten å måtte bruke <a Comment>kommentarredigering</a> -- for eksempel, skriv "!" deretter returtasten for å legge til et "!" merknadssymbol. Se hjelpesiden <a Moves>Entering sjakktrekk</a> for detaljer.
  }
  {
    Hvis du blar gjennom åpninger i en database med <a Tree>treet</a>, kan du se en nyttig oversikt over hvor godt den nåværende åpningen scorer nylig og mellom høyt rangerte spillere ved å åpne statistikkvinduet (snarvei: Ctrl+I).
  }
  {
    Etter et <a Searches>søk</a>, kan du enkelt bla gjennom alle matchende spill ved å holde nede <b>Ctrl</b> og trykke på <b>Opp</b> eller <b>Ned</b>-tasten for å laste forrige eller neste <a Searches Filter>filter</a>spill.
  }
  {
    Windows kan dokkes ved å sjekke den aktuelle oppføringen i alternativmenyen. Faner kan dras og slippes fra en notatbok til en annen og legges ut ved å høyreklikke på fanemodulen.
  }
}
