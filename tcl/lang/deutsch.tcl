### deutsch.tcl:
#  German language support for Scid.
#  Contributors: Bernhard Bialas, Jürgen Clos, Frank Eschenauer  et al.
#  Untranslated messages are marked with a "***" comment.
#
#  Hinweis (aus tcl/lang/english.tcl):
#
# (4) [...]
#
#     A menu command has the format:
#         menuText L tag "Name..." underline {HelpMessage...}
#
#     [...]
#
#     where "L" is the language letter, "tag" is the name of the menu entry
#     or the button widget name, and "underline" is the index of the letter
#     to underline, counting from zero as the first letter. Two menu entries
#     that appear in the same menu should have a different underlined letter.

proc setLanguage_D {} {

# File menu:
menuText D File "Datei" 0
menuText D FileNew "Neu..." 0 {Neue Scid-Datenbank anlegen}
menuText D FileOpen "Öffnen..." 0 {Existierende Scid-Datenbank öffnen}
menuText D FileClose "Schließen" 0 {Aktive Scid-Datenbank schließen}
menuText D FileFinder "Dateisuche" 0 {Dateisuchfenster öffnen}
menuText D FileBookmarks "Lesezeichen" 0 {Lesezeichenmenü}
menuText D FileBookmarksAdd "Lesezeichen zur Liste hinzufügen" 0 \
  {Lesezeichen für die aktuelle Partie und Datenbank}
menuText D FileBookmarksFile "Lesezeichen hinzufügen in Verzeichnis" 26 \
  {Lesezeichen für die aktuelle Stellung und Partie zum Verzeichnis hinzufügen}
menuText D FileBookmarksEdit "Lesezeichen editieren..." 12 \
  {Lesezeichen bearbeiten}
menuText D FileBookmarksList "Listenansicht" 1 \
  {Lesezeichen als Liste zeigen, ohne Unterverzeichnisse}
menuText D FileBookmarksSub "Verzeichnisansicht" 3 \
  {Lesezeichen in Verzeichnissen zeigen, nicht als Gesamtliste}
menuText D FileMaint "Wartung" 0 {Das Scid-Datenbankwartungsfenster}
menuText D FileMaintWin "Wartungfenster" 0 \
  {Datenbank-Wartungsfenster öffnen/schließen}
menuText D FileMaintCompact "Datenbank komprimieren..." 10 \
  {Datenbank komprimieren, gelöschte Spiele und unbenutzte Namen entfernen}
menuText D FileMaintClass "Partien ECO-klassifizieren..." 8 \
{Neuklassifizierung aller Partien nach dem ECO-Code}
menuText D FileMaintSort "Sortieren..." 0 \
  {Alle Partien in der aktuellen Datenbank sortieren}
menuText D FileMaintDelete "Dubletten löschen..." 0 \
  {Dubletten finden und Löschkennzeichen setzen}
menuText D FileMaintTwin "Dubletten prüfen" 10 \
  {Dublettenfenster öffnen/erneuern}
menuText D FileMaintName "Namen" 0 \
  {Namenseditor und Rechtschreibprüfung}
menuText D FileMaintNameEditor "Namenseditor" 0 \
  {Namenseditorfenster öffnen/schließen}
menuText D FileMaintNamePlayer "Schreibkorrektur Spieler..." 17 \
  {Schreibkorrektur der Spielernamen mit Hilfe der .ssp-Datei}
menuText D FileMaintNameEvent "Schreibkorrektur Ereignis..." 17 \
  {Schreibkorrektur der Ereignisse mit Hilfe der .ssp-Datei}
menuText D FileMaintNameSite "Schreibkorrektur Ort..." 17 \
  {Schreibkorrektur der Orte mit Hilfe der .ssp-Datei}
menuText D FileMaintNameRound "Schreibkorrektur Runde..." 17 \
  {Schreibkorrektur der Runden mit Hilfe der .ssp-Datei}
menuText D FileReadOnly "Schreibschutz..." 3 \
  {Datenbank als schreibgeschützt behandeln, Änderungen verhindern}
menuText D FileSwitch "Datenbank wechseln" 0 \
  {Zu einer anderen geöffneten Datenbank umschalten}
menuText D FileOpenLichessTournament "Lichess-Turnier öffnen" 0 {Live-Partien eines Lichess-Turniers herunterladen und öffnen}
menuText D FileImportLichess "Meine Lichess-Partien importieren" 0 {Partien aus Ihrem Lichess-Konto importieren}
menuText D FileImportChessCom "Meine Chess.com-Partien importieren" 0 {Partien aus Ihrem Chess.com-Konto importieren}
menuText D FileExit "Ende" 0 {Scid beenden}
menuText D FileMaintFixBase "Inkonsistenzen beseitigen" 0 {Versuche eine inkonsistente Datenbank zu reparieren}

# Edit menu:
menuText D Edit "Bearbeiten" 0
menuText D EditAdd "Variante hinzufügen" 0 \
  {Füge zu diesem Zug eine Variante hinzu}
menuText D EditDelete "Variante löschen" 9 \
  {Lösche eine Variante zu diesen Zug}
menuText D EditFirst "Als erste Variante setzen" 4 \
  {Variante an erste Stelle in der Liste setzten}
menuText D EditMain "Variante als Partiefortsetzung" 13 \
  {Variante zur Partiefolge machen (und umgekehrt)}
menuText D EditStrip "Entfernen" 1 \
   {Kommentare oder Varianten aus der Partie entfernen}
menuText D EditUndo "Rückgängig" 0 {Macht die letzte Änderung rückgängig}
menuText D EditRedo "Wiederherstellen" 0 {Redo last game change}
menuText D EditStripComments "Kommentare" 0 \
  {Alle Kommentare und Kommentarzeichen aus dieser Partie entfernen}
menuText D EditStripCommentsNotAnnos "Kommentare, keine Anmerkungen" 0 \
  {Kommentare entfernen, aber Anmerkungen (NAGs) dieser Partie beibehalten}
menuText D EditStripVars "Varianten" 0 \
  {Alle Varianten aus der Partie entfernen}
menuText D EditStripAll "Kommentare und Variationen" 0 \
  {Entfernen Sie alle Kommentare, Anmerkungen und Variationen aus diesem Spiel}
menuText D EditStripBegin "Züge ab Anfang" 8 \
  {Entferne Züge ab Partieanfang}
menuText D EditStripEnd "Züge bis Ende" 9 \
  {Entferne Züge bis Partieende}
menuText D EditReset "Ablage leeren" 0 \
   {Inhalt der Ablage-Datenbank löschen}
menuText D EditCopy "Partie in Ablage kopieren" 17 \
  {Diese Partie in die Ablage-Datenbank kopieren}
menuText D EditPaste "Partie aus Ablage einfügen" 19 \
  {Die aktuele Partie aus der Ablagedatenbank hier einfügen}
menuText D EditPastePGN "PGN-Partie aus Ablage einfügen..." 1 \
  {Interpretiere den Inhalt der Zwischenablage als PGN-Notation und füge ihn hier ein}
menuText D EditNullMove "Null-Bewegung" 0 {Einen Nullzug einfügen (einen Zug überspringen)}
menuText D EditSetup "Stellungseingabe..." 0 \
  {Neue Stellung eingeben (FEN oder manuell)}
menuText D EditCopyBoard "Stellung kopieren" 10 \
  {Aktuelle Brettposition in die Zwischenablage kopieren (im FEN-Format)}
menuText D EditPasteBoard "Stellung einfügen" 12 \
  {Stellung aus der Zwischenablage (im FEN-Format) einfügen}
menuText D ConfigureScid "Einstellungen..." 0 {Alle Optionen für SCID einstellen}

# Game menu:
menuText D Game "Partie" 0
menuText D GameNew "Neue Partie" 5 {Neue Partie beginnen}
menuText D GameFirst "Erste Partie laden" 0 {Erste Partie im Filter laden}
menuText D GamePrev "Vorherige Partie laden" 0 \
  {Vorherige Partie im Filter laden}
menuText D GameReload "Partie wiederladen" 7 \
  {Diese Partie erneut laden, dabei alle Änderungen verwerfen}
menuText D GameNext "Nächste Partie laden" 0 {Nächste Partie im Filter laden}
menuText D GameLast "Letzte Partie laden" 0 {Letzte Partie im Filter laden}
menuText D GameRandom "Zufällige Partie laden" 1 \
  {Zufällig ausgewählte Partie im Filter laden}
menuText D GameNumber "Lade Partie Nummer..." 14 \
  {Partie durch Angabe der Nummer laden}
menuText D GameReplace "Partie ersetzen..." 8 \
  {Diese Partie sichern, dabei alte Version überschreiben}
menuText D GameAdd "Partie speichern..." 7 \
  {Diese Partie als neue Partie in der Datenbank sichern}
menuText D GameDelete "Spiel löschen" 0 {Löschmarkierung des aktuellen Spiels umschalten}
menuText D GameDeepest "Eröffnung identifizieren" 10 \
  {Zur Position der längstmöglichen Zugfolge nach ECO-Klassifikation gehen}
menuText D GameGotoMove "Zugnummer..." 0 \
  {Zur angegebenen Zugnummer in der aktuellen Partie gehen}
menuText D GameNovelty "Finde Neuerung..." 0 \
  {Ersten Zug dieser Partie finden, der vorher noch nie gespielt wurde}
menuText D PlayTournament "Turnier spielen..." 0 \
    {Spielen Sie ein Motorenturnier}

# Search Menu:
menuText D Search "Suchen" 0
menuText D SearchQuickFind "Schnellsuche..." 0 {Suchbefehle, Fenster, Datenbanken, Öffnungen, Engines, Einstellungen und Hilfe}
menuText D SearchReset "Filter zurücksetzen" 0 \
  {Alle Partien in den Filter einschließen}
menuText D SearchResetAll "Filter in allen geöffneten Datenbanken zurücksetzen" 0 {Beziehen Sie jedes Spiel in den Filter jeder geöffneten Datenbank ein}
menuText D SearchNegate "Filter invertieren" 7 \
  {Alle ausgeschlossenen Partien in den Filter nehmen}
menuText D SearchCurrent "Brett..." 0 \
  {Aktuelle Brettposition suchen}
menuText D SearchHeader "Partiedaten..." 0 \
  {Partiedaten (Spieler, Turnier etc.) suchen}
menuText D SearchMaterial "Material/Muster..." 0 \
  {Nach Material- oder Stellungsmustern suchen}
menuText D SearchMoves "Zugfolge..." 0 {Suchen Sie nach einer Zugfolge in der Hauptlinie}
menuText D SearchCQL "CQL..." 0 {Mit einer Chess-Query-Language-Abfrage suchen}
menuText D SearchComments "Kommentare durchsuchen..." 0 {Durchsuchen Sie die Kommentare der Spiele im aktuellen Filter}
menuText D SearchUsing "Mit Suchoptionsdatei..." 4 \
  {Mit Suchoptionsdatei suchen}

# Windows menu:
menuText D Windows "Fenster" 0
menuText D WindowsComment "Kommentareditor" 0 {Kommentareditor öffnen/schließen}
menuText D WindowsGList "Partieliste" 6 {Partieliste öffnen/schließen}
menuText D WindowsPGN "PGN-Fenster" 0 {PGN-Fenster (Partienotation) öffnen/schließen}
menuText D WindowsPList "Spielersuche" 0 {Spielersuche öffnen/schließen}
menuText D WindowsTmt "Turniersuche" 0 {Turniersuche öffnen/schließen}
menuText D WindowsSwitcher "Datenbank-Umschalter" 0 \
  {Datenbank-Umschalter öffnen/schließen}
menuText D WindowsMaint "Wartungsfenster" 0 {(Datenbank-)Wartungsfenster öffnen/schließen}
menuText D WindowsECO "ECO-Auswertung" 0 {ECO-Auswertung öffnen/schließen}
menuText D WindowsStats "Statistik" 4 {Filterstatistik öffnen/schließen}
menuText D WindowsTree "Zugbaum" 0 {Zugbaum öffnen/schließen}
menuText D WindowsBook "Buchfenster" 0 {Buchfenster öffnen/schließen}
menuText D WindowsCorrChess "Fernschachfenster" 0 {Öffnet/schließt das Fernschachfenster}
menuText D WindowsGraph "Analysediagramm" 0 {Öffnen Sie das Diagrammfenster mit den Zugzeiten und -bewertungen}
menuText D WindowsWebInterface "Webinterface" 0 {Starten Sie das Webinterface und öffnen Sie es in Ihrem Webbrowser (es dient Ihrem Basisordner und den zuletzt verwendeten Datenbanken).}
menuText D WindowsWebStop "Webschnittstelle beenden" 1 {Den Server für die Weboberfläche beenden}
menuText D WindowsPresentationBoard "Präsentationsbrett" 0 {Öffnen/Schließen Sie ein reines Brett-Fenster, dass das Hauptbrett spiegelt (für einen Projektor oder einen zweiten Bildschirm)}
menuText D WindowsPresentationFreeze "Präsentationsbrett fixieren" 0 {Präsentationsbrett in aktueller Stellung fixieren/lösen.}
translate D PresentationFrozen {Fixiert – das Präsentationsbrett folgt nicht dem Hauptbrett}

menuText D WindowsEPD "EPD-Fenster..." 0 {Öffnen Sie ein EPD-Editorfenster (Positionsdatei).}

# EPD window:
translate D EpdPasteAnal {Paste-Analyse}
translate D EpdSortOpcodes {Opcodes sortieren}
translate D EpdAddPosition {Position hinzufügen}
translate D EpdFindPos {Position im Spiel finden}
translate D EpdAnalPosition {Positionen analysieren...}
translate D EpdStripOpcodes {Opcodes entfernen...}
translate D EpdAnnotateTime {Sekunden pro Position}
translate D EpdCountBestMoves {Zähle die besten Züge}
translate D EpdSaveLog {Ergebnisse in Datei speichern}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate D EpdAnalysisTitle {EPD-Analyse}
translate D EpdAnalysisRunning {Eine weitere EPD-Analyse läuft bereits.}
translate D EpdAnalysisMinTime {Die Analysezeit muss mindestens 1 Sekunde betragen.}
translate D EpdAnalysisStartFailed {Analyse-Engine konnte nicht gestartet werden: %s}
translate D EpdAnalysisError {EPD-Analysefehler: %s}
translate D EpdAnalysisStopped {Die Analyse wurde gestoppt.}
translate D EpdAnalysisStopping {Stoppen...}
translate D EpdEngineNotStarted {Die Engine hat die Suche nicht gestartet}
translate D EpdEngineNoResult {Die Engine hat kein Ergebnis zurückgegeben}
translate D EpdSearchAlreadyRunning {eine Suche läuft bereits}
translate D EpdNoEngineConfigured {Es ist keine Engine konfiguriert}
translate D EpdOnlyUci {Es werden nur UCI-Engines unterstützt}
translate D EpdEngineDisconnected {der Motor ist abgeklemmt}
translate D EpdEngineNoAnswer {Der Motor antwortete nicht}
translate D EpdDontSave {Nicht speichern}
translate D EpdReadOnly {schreibgeschützt}
translate D EpdAltered {verändert}
translate D EpdNoMoves {keine Bewegungen}
translate D positions {Positionen}
translate D EpdDeleteRow {Zeile löschen}
translate D EpdCloseWarning {Diese EPD-Datei wurde geändert.\nMöchten Sie sie speichern?}
translate D EpdDeletePosition {Position löschen}
translate D EpdCopyRecord {Datensatz kopieren}
translate D EpdPasteRecord {Datensatz einfügen}

# Tools menu:
menuText D Tools "Werkzeuge" 0
menuText D ToolsConfigureEngines "Engine konfigurieren" 10 {Manage engines' configuration}
menuText D ToolsEngineWindow "Motorfenster..." 0 {Öffnen Sie ein Schach-Engine-Fenster}
menuText D ToolsCross "Turniertabelle" 0 {Turniertabelle für diese Partie anzeigen}
menuText D ToolsFilterGraph "Rel. Filtergrafik" 0 \
  {Filtergrafik mit relativen Werten öffnen/schließen}
menuText D ToolsAbsFilterGraph "Abs. Filtergrafik" 11 \
  {Filtergrafik mit absoluten Werten öffnen/schließen}
menuText D ToolsOpReport "Eröffnungsbericht" 0 \
  {Ausführliche Eröffnungsübersicht für die aktuelle Position erstellen}
menuText D ToolsOpenBaseAsTree "Öffne DB als Baum" 0   {Öffne DB und verwende sie im Zugbaum-Fenster}
menuText D ToolsOpenRecentBaseAsTree "Letzte DB als Baum" 0   {Öffne zuletzt verwendete DB im Zugbaum-Fenster}
menuText D ToolsTracker "Figurenverteilung"  7 \
  {Figurenverteilungsfenster öffnen}
menuText D ToolsTraining "Training"  0 {Trainingswerkzeuge (Taktik, Eröffnungen,...) }
menuText D ToolsPlayVsEngine "Spielen gegen Engine"  0 {Spielen Sie eine Partie gegen eine Schachmaschine}
menuText D ToolsTrainOpenings "Eröffnungen"  0 {Eröffnungsrepertoire trainieren}
menuText D ToolsTrainTactics "Taktik"  0 {Taktische Stellungen lösen}
menuText D ToolsTrainFindBestMove "Besten Zug finden"  0 {Find best move}
menuText D ToolsTrainFics "Internetpartie (FICS)"  0 {Internetpartie auf freechess.org}
menuText D ToolsEngineTournament "Engine Turnier"  0 {Start a tournament between chess engines}
menuText D ToolsTimeAnalysis "Zeitanalyse" 0 {Uhrzeitdiagramm für das aktuelle Spiel anzeigen}
menuText D ToolsBookTuning "Buch abstimmen" 0 {Buch abstimmen}
menuText D ToolsCtgConvert "CTG in OBR konvertieren..." 0 {Konvertieren Sie ein ChessBase-CTG-Buch in ein OpenBook Rich-Buch (.obr).}
menuText D ToolsOpeningBuilder "Builder wird geöffnet..." 0 {Fügen Sie dem offenen Spiel von der Brettposition aus die zu studierenden Repertoirelinien hinzu}
menuText D ToolsRapidAnnotate "Kommentieren Sie aus dem Score-Diagramm" 0 {Schreiben Sie die Bewertungen und Anmerkungen des Engine-Score-Diagramms in das aktuelle Spiel (Strg+Umschalt+A).}
menuText D ToolsDownloadTWIC "TWIC-Partien herunterladen" 0 {Laden Sie die neueste The Week In Chess (TWIC)-Datei herunter}
menuText D ToolsConnectHardware "Hardware verbinden" 0 {Externe Hardware mit Scid verbinden}

menuText D ToolsPInfo "Spielerinformation"  0 \
  {Spielerinformation öffnen/schließen}
menuText D ToolsPlayerReport "Spielerbericht..." 7 \
  {Erzeuge einen Spielerbericht}
menuText D ToolsRating "ELO-Zahl-Verlauf" 4 \
  {Wertungsverlauf beider Spieler grafisch darstellen}
menuText D ToolsExpCurrent "Partie exportieren" 8 \
  {Aktuelle Partie in eine Textdatei schreiben}
menuText D ToolsExpCurrentPGN "Partie in PGN-Datei exportieren..." 10 \
  {Aktuelle Partie in eine PGN-Datei schreiben}
menuText D ToolsExpCurrentHTML "Partie in HTML-Datei exportieren..." 10 \
  {Aktuelle Partie in eine HTML-Datei schreiben}
menuText D ToolsExpCurrentHTMLJS "Partie in HTML/JavaScript-Datei exportieren..." 15 {Aktuelle Partie wird in eine HTML und JavaScript Datei exportiert.}  
menuText D ToolsExpCurrentRTF "Spiel in RTF-Datei exportieren..." 15 \
  {Schreiben Sie das aktuelle Spiel in eine RTF-Datei und behalten Sie dabei die Kommentarformatierung bei}
menuText D ToolsExpFilter "Alles im Filter exportieren" 16 \
  {Alle Partien im Filter in eine Textdatei schreiben}
menuText D ToolsExpFilterPGN "Filter in PGN-Datei exportieren..." 10 \
  {Alle Partien im Filter in eine PGN-Datei schreiben}
menuText D ToolsExpFilterHTML "Filter in HTML-Datei exportieren..." 10 \
  {Alle Partien im Filter in eine HTML-Datei schreiben}
menuText D ToolsExpFilterHTMLJS "Filter in HTML/JavaScript exportieren..." 17 {Alle Partien im Filter werden in eine HTML und JavaScript Datei exportiert.}  
menuText D ToolsExpFilterRTF "Filter in RTF-Datei exportieren..." 17 \
  {Schreiben Sie alle gefilterten Spiele in eine RTF-Datei, wobei die Kommentarformatierung erhalten bleibt}
menuText D ToolsExpFilterCB "Filter nach ChessBase exportieren..." 17 \
  {Schreiben Sie alle gefilterten Partien in eine neue ChessBase-Datenbank}
menuText D ToolsImportOne "Eine PGN-Partie importieren..." 16 \
  {Eine Partie im PGN-Format eingeben oder einfügen}
menuText D ToolsImportFile "PGN-Partien importieren..." 0 \
  {Partien aus einer PGN-Datei lesen}
menuText D ToolsImportExportFolder "Ordner mit Datenbanken konvertieren..." 0 \
  {Verwandeln Sie jede PGN- und ChessBase-Datei in einem Ordner in eine Scid-Datenbank oder jede Scid-Datenbank in eine ChessBase-Datenbank}
menuText D DbImportLumbra "Lumbra Gigabase importieren" 7 {Importieren Sie die Gigabase von Lumbra in eine neue oder offene Datenbank und überspringen Sie dabei bereits vorhandene Spiele}
menuText D DbImportAjedrezCorr "Ajedrez-Korrespondenz importieren" 8 {Laden Sie die Ajedrez Data-Korrespondenzspiele in eine neue oder offene Datenbank herunter und überspringen Sie die bereits vorhandenen Spiele}
menuText D DbImportAjedrezOTB "Ajedrez OTB importieren" 16 {Laden Sie die Ajedrez Data-Over-the-Board-Spiele in eine neue oder offene Datenbank herunter und überspringen Sie die bereits vorhandenen Spiele}
menuText D DbImportMillionBase "MillionBase importieren" 7 {Laden Sie MillionBase 3.45 in eine neue oder offene Datenbank herunter und überspringen Sie die bereits vorhandenen Spiele}
menuText D ToolsDownloadManager "Download-Manager..." 0 {Laden Sie Engines, Cloud-Engines, Datenbanken und Studien herunter}
menuText D FileImportRTF "RTF-Spiel importieren..." 0 \
  {Importieren Sie ein Spiel aus einer von scidCommunity erstellten RTF-Datei}
menuText D ToolsStartEngine1 "Starte Engine1" 0  {Starte Analyse von Analyse-Engine1}
menuText D ToolsStartEngine2 "Starte Engine2" 0  {Starte Analyse von Analyse-Engine2}
menuText D ToolsCaptureBoard "Brettfoto..." 0  {Aktuelles Brett als Bild speichern.}

# Play menu
menuText D Play "Spielen" 0 {Partien spielen}
menuText D LichessPuzzles "Lichess-Rätsel" 0 {Lösen Sie Lichess-Rätsel interaktiv}
menuText D Woodpecker "Spechtmethode" 0 {Trainieren Sie Taktiken in Zyklen: der gleiche Satz, jedes Mal schneller}

# --- Correspondence Chess
menuText D CCResign "Aufgeben" 0 {Partie aufgeben (funktioniert nicht via eMail)}
menuText D CCClaimDraw "Remis erklären" 1 {Zug senden und Partie Remis erklären (funktioniert nicht via eMail)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText D Options "Optionen" 0
menuText D OptionsBoardGraphics "Brettfelder..." 3 {Grafik für Brettfelder auswählen}
translate D OptionsBGW {Grafikdatei für Felder auswählen}
translate D OptionsBoardGraphicsText {Grafikdateien für helle und dunkle Felder auswählen:}
menuText D OptionsBoardNames "Meine Spielernamen..." 0 {Editiere meine Spielernamen}
menuText D OptionsExport "Export" 1 {Textausgabeoptionen ändern}
menuText D OptionsExportPGNText "PGN-Dateitext" 0
menuText D OptionsExportHTMLText "HTML-Dateitext" 0
menuText D OptionsFonts "Schriftarten" 3 {Schriftarten auswählen}
menuText D OptionsFontsRegular "Normal" 0 {Standardzeichensatz}
menuText D OptionsFontsMenu "Menü" 0 {Schriftart für Menüs}
menuText D OptionsFontsSmall "Klein" 0 {Kleine Zeichen}
menuText D OptionsFontsTiny "Winzig" 0 {Kleinster Font}
menuText D OptionsFontsFixed "Fest" 0 {Schriftart mit fester Breite (nicht-proportional)}
menuText D OptionsGInfo "Partieinformation" 0 {Optionen für Informationsbereich}
menuText D OptionsLanguage "Sprache" 0 {Sprache wählen}
menuText D OptionsMovesTranslatePieces "Figurennamen übersetzen" 0 {Übersetze den ersten Buchstaben der Figurenbezeichnung}
menuText D OptionsMovesHighlightLastMove "Letzen Zug hervorheben" 0 {Rahmt Start- und Zielfeld des letzten Zuges farbig ein}
menuText D OptionsMovesHighlightLastMoveDisplay "Felder anzeigen" 0 {Hervorhebung des letzen Zuges anzeigen}
menuText D OptionsMovesHighlightLastMoveWidth "Dicke" 0 {Dicke der Linie}
menuText D OptionsMovesHighlightLastMoveColor "Farbe" 0 {Farbe der Linie}
menuText D OptionsMovesHighlightLastMoveArrow "Pfeil anzeigen" 0 {mit einem Pfeil hervorheben}
menuText D OptionsMovesHighlightLastMoveNag "Zugbewertung anzeigen" 0
menuText D OptionsMovesHighlightLastMoveEval "Stellungsbewertung anzeigen" 0
menuText D OptionsMoves "Züge" 0 {Zugeingabeoptionen}
menuText D OptionsGamelist "Partieliste" 0 {Optionen für die Partieliste}
menuText D OptionsMovesAnimate "Animation" 0 \
  {Zeit für Zuganimation einstellen}
menuText D OptionsMovesDelay "Autom. Vorspielen..." 7 \
  {Zeit für automatisches Vorspielen einstellen}
menuText D OptionsMovesCoord "Tastatureingabe" 0 \
  {Zugeingabe über Koordinaten ("g1f3") akzeptieren}
menuText D OptionsMovesSuggest "Zugvorschlag zeigen" 0 \
  {Zugvorschlag ein-/ausschalten}
menuText D OptionsShowVarPopup "Variantenfenster zeigen" 0 { Anzeige des Variantenauswahlfensters ein/ausschalten}  
menuText D OptionsRepetitionAlert "Wiederholungswarnungen" 0 {So kündigen Sie eine wiederholte Position an}
menuText D OptionsRepetitionOff "Aus" 0 {Kündigen Sie keine Wiederholungen an}
menuText D OptionsRepetitionBanner "Banner" 0 {Zeigen Sie ein nicht blockierendes Banner an, das von selbst ausblendet}
menuText D OptionsRepetitionDialog "Popup-Dialog" 0 {Zeigt einen modalen Dialog an, der geschlossen werden muss}
translate D RepetitionTwice {2-fache Wiederholung}
translate D RepetitionThreefold {Unentschieden – 3-fache Wiederholung}
menuText D OptionsMovesSpace "Leerzeichen nach Zugnummer einfügen" 0 {Leerzeichen nach Zugnummer einfügen}  
menuText D OptionsMovesEngineMoveNumbers "Verschieben Sie Zahlen im Engine-Fenster" 0 {Zeige Zugnummern in den Zeilen des Engine-Fensters an}
menuText D OptionsMovesLichess "Lichess/ChessBase-Format für Anmerkungen" 0 {Lichess/ChessBase-Format für Anmerkungen}
menuText D OptionsMovesKey "Autom. Zugergänzung" 10 \
  {Automatische Zugergänzung ein-/ausschalten}
menuText D OptionsMovesShowVarArrows "Pfeile für Varianten anzeigen" 0 {Zeige Pfeile in Varianten an: ja/nein}
menuText D OptionsMovesShowEngineVariationArrows "Engine-Varianten-Pfeile" 0 {Schaltet die mehrfarbigen drei Variantenpfeile im multiPV Modus aus}
menuText D OptionsMovesGlossOfDanger "Bedrohte Figuren einfärben" 0 {Markieren von gefärdeten Figuren ein/ausschalten}
translate D OptionsGlistWheelRows {Zeilen pro Mausrad-Bewegung}
translate D OptionsMovesTreeDepth {Standardmäßige Verschiebetiefe des Baumfensters}
translate D OptionsMovesEnginePvLength {Länge der Motor-PV-Anzeige}
translate D OptionsMovesEngineHistory {Suchverlauf der Suchmaschine anzeigen}
menuText D OptionsNumbers "Zahlenformat" 5 {Zahlenformat wählen}
menuText D OptionsTheme "Design" 0 {Verändert das Aussehen der Oberfläche}
menuText D OptionsWindows "Fenster" 6 {Fenster-Optionen}
menuText D OptionsSounds "Sprachausgabe" 0 {Sprachausgabe für Zugankündigung einstellen}
menuText D OptionsResources "Ressourcen..." 0 {Standard Dateien und Verzeichnisse einstellen}
menuText D OptionsWindowsDock "Fenster anheften" 0 {Fenster in der Hauptanwendung öffnen}
menuText D OptionsQuickFindBar "Schnellsuchleiste anzeigen" 5 {Blenden Sie die Suchleiste für die Schnellsuche oben im Hauptfenster ein oder aus}
menuText D OptionsWindowsSaveLayout "Layout speichern" 0 {Speichern des aktuellen Fensterlayout}
menuText D OptionsWindowsRestoreLayout "Layout laden" 0 {Gespeichertes Fensterlayout wieder herstellen}
menuText D OptionsResetGeometry "Fenstergeometrie zurücksetzen" 0 "Alle gespeicherten Fensterpositionen und -größen auf Standardwerte zurücksetzten"
menuText D OptionsLayoutDefault "1 (Standard)" 0
menuText D OptionsWindowsShowGameInfo "Partieinformationen" 0 {Partieinformation anzeigen}
menuText D OptionsWindowsAutoLoadLayout "Automatisch laden: 1. Layout" 0 {Lädt das erste definierte Layout automatisch beim Programmstart}
menuText D OptionsECO "ECO-Datei" 0 {ECO-Klassifikationsdatei laden}
menuText D OptionsSpell "Schreibkorrekturdatei" 7 \
  {Datei für Scid-Rechtschreibprüfung laden}
menuText D OptionsTable "Verzeichnisse der Endspieltabellen" 16 \
  {Eine Endspieltabellendatei wählen (und damit alle Tabellen in diesem Verzeichnis)}
menuText D OptionsRecent "Letzte Dateien" 9 \
   {Anzahl der aktuellen Dateien im Dateimenü ändern}
menuText D OptionsBooksDir "Verzeichnis für Eröffnungsbücher" 0 {Eröffnungsbuchverzeichnis einstellen}
menuText D OptionsTacticsBasesDir "Verzeichnis für Taktikdatenbanken" 0 {Verzeichnis für taktische Trainingsdatenbanken einstellen}
menuText D OptionsPhotosDir "Verzeichnis für Spielerbilder" 0 {Verzeichnis für Bilder einstellen}
menuText D OptionsThemeDir "Datei mit Design(s)"  0 { Packetdatei für GUI Design Themen einstellen }
translate D OptionsThemeOmarchy {Folgen Sie dem Omarchy-Thema}
menuText D OptionsSave "Optionen speichern" 0 \
  "Alle einstellbaren Optionen in der Datei $::optionsFile sichern"
menuText D OptionsAutoSave "Speichern beim Beenden" 0 \
  {Alle Optionen beim Beenden von Scid automatisch speichern}

# Help menu:
menuText D Help "Hilfe" 0
menuText D HelpContents "Inhalt" 0 {Gehe zum Inhaltsverzeichnis}
menuText D HelpIndex "Index" 4 {Gehe zum Hilfeindex}
menuText D HelpGuide "Kurzanleitung" 4 {Ein Scid-Schnelldurchgang}
menuText D HelpHints "Hinweise" 0 {Die Scid-Kurztips}
menuText D HelpContact "Kontaktinformation" 0 {Hilfe zur Kontaktinformation}
menuText D HelpTip "Tagestip" 0 {Zeigt einen nützlichen Tip an}
menuText D HelpStartup "Startfenster" 0 {Startfenster zeigen}
menuText D HelpAbout "Über scidCommunity" 0 {Informationen zu scidCommunity}
menuText D UpdateCheck "Suchen Sie nach Updates" 0 {Suchen Sie nach einer neuen Version von scidCommunity}
translate D UpdateChecking "Suche nach Updates..."
translate D UpdateUpToDate "Sie verwenden die neueste Version von scidCommunity (%s)."
translate D UpdateAvailable "Eine neue Version von scidCommunity ist verfügbar: %s\n\nSie führen derzeit %s aus."
translate D UpdateDownloadInstall "Herunterladen und installieren"
translate D UpdateViewRelease "Versionshinweise anzeigen"
translate D UpdateNotNow "Nicht jetzt"
translate D UpdateCheckFailed "scidCommunity konnte nicht nach Updates suchen. Bitte überprüfen Sie Ihre Internetverbindung und versuchen Sie es erneut."
translate D UpdateInstallConfirm "scidCommunity %s wird heruntergeladen und installiert.\n\nscidCommunity wird geschlossen, wenn der Download abgeschlossen ist, und führt dann das Installationsprogramm aus."
translate D UpdateDownloading "scidCommunity wird heruntergeladen %s..."
translate D UpdateDownloaded "Heruntergeladen %s"
translate D UpdateDownloadFailed "Das Herunterladen des Updates ist fehlgeschlagen. Bitte versuchen Sie es später noch einmal."

# Toolbar tooltips:
menuText D RotateBoard "Brett drehen" 0 {Brett drehen}

# Game info box popup menu:
menuText D GInfoHideNext "Nächsten Zug verbegen" 13
menuText D GInfoMaterial "Materialwerte zeigen" 0
menuText D GInfoFEN "FEN zeigen" 0
menuText D GInfoMarks "Gefärbte Felder und Pfeile zeigen" 0
menuText D GInfoWrap "Umbruch bei langen Zeilen" 0
menuText D GInfoFullComment "Vollständigen Kommentar zeigen" 14
menuText D GInfoPhotos "Fotos zeigen" 1
menuText D GInfoTBNothing "Endspieltabellen: nichts" 18
menuText D GInfoTBResult "Endspieltabellen: nur Ergebnis" 22
menuText D GInfoTBAll "Endspieltabellen: Ergebnis und bester Zug" 31
menuText D GInfoDelete "(Ent)Lösche diese Partie" 5
menuText D GInfoMark "(Un)Markiere diese Partie" 4
menuText D GInfoInformant "Informatorwerte konfigurieren" 0

# General buttons:
translate D QuickFindShortcutHint {Strg+K}
translate D QuickFindCatAll {Alle}
translate D QuickFindCatCmd {Befehle}
translate D QuickFindCatWin {Windows}
translate D QuickFindCatDb {Datenbanken}
translate D QuickFindCatChess {Spiele & ECO}
translate D QuickFindCatPlay {Spiel & Motoren}
translate D QuickFindCatPref {Präferenzen}
translate D QuickFindCatHelp {Helfen}
translate D QuickFindSecCmd {Befehle und Menüs}
translate D QuickFindSecWin {Fenster und Scheiben}
translate D QuickFindSecDb {Datenbanken, Dateien und Lesezeichen}
translate D QuickFindSecChess {Spiele, Spieler und Eröffnungen (ECO)}
translate D QuickFindSecPlay {Motoren, Spiel & Training}
translate D QuickFindSecPref {Präferenzen}
translate D QuickFindSecHelp {Helfen}
translate D QuickFindPrefixCmd {> Befehle}
translate D QuickFindPrefixWin {Sieg: Windows}
translate D QuickFindPrefixDb {db: Datenbanken}
translate D QuickFindPrefixEco {eco: Eröffnungen}
translate D QuickFindPrefixPlayer {Spieler: Spieler}
translate D QuickFindPrefixGame {Spiel: Spiele}
translate D QuickFindPrefixEng {engl.: Motoren}
translate D QuickFindPrefixPref {pref: Einstellungen}
translate D QuickFindPrefixHelp {? Helfen}
translate D QuickFindViewList {Liste}
translate D QuickFindViewGrid {Netz}
translate D QuickFindShowMore {Mehr anzeigen (+%d)}
translate D QuickFindShowLess {Weniger anzeigen}
translate D QuickFindSuggested {Empfohlen}
translate D QuickFindScopedPrefixes {Bereichsbezogene Präfixe}
translate D QuickFindRecentSearches {Aktuelle Suchanfragen}
translate D QuickFindClearHistory {Klar}
translate D QuickFindNoHistory {Keine aktuellen Suchanfragen}
translate D QuickFindNoResults {Keine passenden Artikel}
translate D QuickFindCountAll {%d Ergebnisse}
translate D QuickFindCountTop {Oben %d von %d}
translate D QuickFindEmptyHint {Keine Übereinstimmungen gefunden. Versuchen Sie es mit einem anderen Schlüsselwort oder wechseln Sie die Kategorie.}
translate D QuickFindFooterHint {↑↓ Navigieren · Enter Öffnen · Tab Filter · Esc Schließen}
translate D QuickFindBadgeOpen {Offen}
translate D QuickFindFocusWindow {Fokussieren oder zeigen}
translate D QuickFindOpenWindow {Fenster öffnen}
translate D QuickFindActive {Aktiv}
translate D QuickFindSearchGamesFmt {Spiele in der aktuellen Datenbank suchen: %s}
translate D QuickFindSearchGamesSub {Filtern Sie die aktuelle Datenbank und öffnen Sie die Spieleliste}
translate D QuickFindUciEngine {UCI Engine · Analyse starten}
translate D QuickFindReasonPlayMode {Spielmodus}
translate D QuickFindReasonNotRunning {Läuft nicht}
translate D QuickFindReasonClipbase {Clipbase}
translate D QuickFindReasonReadOnly {Schreibgeschützt}
translate D QuickFindReasonNoGame {Kein Spiel geladen}
translate D QuickFindReasonEmptyDb {Leere Datenbank}
translate D QuickFindReasonUnavailable {Nicht verfügbar}

translate D LichessOpenExplore {Lichess OpenExplore}
translate D LichessTitle {Lichess Opening Explorer}
translate D LichessApiTokenReq {Lichess API-Token (erforderlich):}
translate D LichessDatabase {Datenbank:}
translate D LichessMasters {Meister}
translate D LichessGames {Lichess-Spiele}
translate D LichessPlayer {Spieler}
translate D LichessNumMoves {Anzahl der Züge:}
translate D LichessTopGames {Top-Spiele:}
translate D LichessRecentGames {Aktuelle Spiele:}
translate D LichessSinceYear {Seit Jahr:}
translate D LichessUntilYear {Bis Jahr:}
translate D LichessSinceMonth {Seit (JJJJ-MM):}
translate D LichessUntilMonth {Bis (JJJJ-MM):}
translate D LichessTimeControls {Zeitkontrollen}
translate D LichessRatingGroups {Bewertungsgruppen}
translate D LichessPlayerName {Benutzername des Spielers:}
translate D LichessPlayerColor {Spielerfarbe:}
translate D LichessWhite {Weiß}
translate D LichessBlack {Schwarz}
translate D LichessGameModes {Spielmodi}
translate D LichessRated {Bewertet}
translate D LichessCasual {Lässig}
translate D LichessTokenRequired {Ein Lichess-API-Token ist erforderlich.\n\nAb März 2026 benötigt Lichess ein API-Token, um auf den Opening Explorer zuzugreifen. Bitte geben Sie Ihren Token oben in das Feld „Lichess API Token“ ein.\n\nSie können einen Token erstellen unter: https://lichess.org/account/oauth/token}
translate D LichessPlayerRequired {Bitte geben Sie einen Lichess-Benutzernamen für die Spielerdatenbank ein.}
translate D LichessQuerying {Lichess-Explorer wird abgefragt...}
translate D LichessFailedQuery {Abfrage des Lichess-Öffnungs-Explorers fehlgeschlagen:\n%s}
translate D LichessPositionNotFound {Position in der %s-Datenbank nicht gefunden.\n\nDie API hat Folgendes zurückgegeben:\n%s}
translate D LichessResultsTitle {Lichess-Explorer öffnen – %s-Datenbank}
translate D LichessSummaryInfo {Gesamt: %s Spiele |  Weiß gewinnt: %s (%s%%) |  Zieht: %s (%s%%) |  Schwarz gewinnt: %s (%s%%)}
translate D LichessNoGamesFound {Für diese Position wurden keine Spiele gefunden.}
translate D LichessMoves {Züge:}
translate D LichessColMove {Zug}
translate D LichessColWhite {Weiß}
translate D LichessColDraws {Remis}
translate D LichessColBlack {Schwarz}
translate D LichessColTotal {Gesamt}
translate D LichessColWinPct {Gewinn %}
translate D LichessColAvgRating {Durchschnittliche Bewertung}
translate D LichessColECO {ECO}
translate D LichessColOpening {Öffnung}
translate D LichessTopGamesTitle {Top-Spiele:}
translate D LichessRecentGamesTitle {Letzte Spiele:}
translate D LichessColWinner {Gewinner}
translate D LichessColWhiteRating {W.Bewertung}
translate D LichessColBlackRating {B.Bewertung}
translate D LichessColDate {Datum}
translate D LichessLoadGameConfirm {Spiel %s gegen %s (ID: %s) in die Clipbase laden?}
translate D LichessLoadGameTitle {Spiel laden}
translate D LichessFetchGameFailed {Das Spiel %s:\n%s konnte nicht abgerufen werden}
translate D LichessGameNotFound {Spiel %s wurde auf Lichess nicht gefunden.}
translate D LichessImportFailed {Spiel konnte nicht importiert werden:\n%s}
translate D LichessGameLoaded {Das Spiel wurde erfolgreich in Clipbase geladen.}

# Lichess Puzzles
translate D LichessPuzzlesTitle {Lichess-Rätsel}
translate D LichessPuzzlesDailyTitle {Tägliches Rätsel}
translate D LichessPuzzlesQuerying {Lichess-Rätsel werden abgefragt...}
translate D LichessPuzzlesFailed {Lichess-Rätsel konnten nicht abgefragt werden:\n%s}
translate D LichessPuzzlesParseError {Rätseldaten konnten nicht analysiert werden}
translate D LichessPuzzlesLoadError {Die Puzzle-Position konnte nicht geladen werden}
translate D LichessPuzzlesSolve {Du bist dran! Finde den besten Zug.}
translate D LichessPuzzlesCorrect {Guter Schachzug!}
translate D LichessPuzzlesWrong {Das ist nicht der richtige Schritt – probieren Sie etwas anderes.}
translate D LichessPuzzlesBestMove {Bester Schachzug!  Weitermachen...}
translate D LichessPuzzlesSolved {Rätsel gelöst! Glückwunsch!}
translate D LichessPuzzlesPlaying {Rätsel lösen...}
translate D LichessPuzzlesStop {Stoppen}
translate D LichessPuzzlesNew {Neues Puzzle}
translate D LichessPuzzlesHint {Holen Sie sich einen Hinweis}
translate D LichessPuzzlesViewSolution {Lösung anzeigen}
translate D LichessPuzzlesHintMsg {Schauen Sie sich die Figur auf %s an.}
translate D LichessPuzzlesSolutionMsg {Lösung:\n%s}
translate D LichessPuzzlesDifficulty {Schwierigkeit:}
translate D LichessPuzzlesDiffEasiest {Am einfachsten}
translate D LichessPuzzlesDiffEasier {Einfacher}
translate D LichessPuzzlesDiffNormal {Normal}
translate D LichessPuzzlesDiffHarder {Schwieriger}
translate D LichessPuzzlesDiffHardest {Am schwierigsten}
translate D LichessPuzzlesColor {Spielen Sie als:}
translate D LichessPuzzlesNextColor {Nächste Puzzlefarbe:}
translate D LichessPuzzlesSideToMove {Seite zum Bewegen}
translate D LichessPuzzlesSolvedTitle {Rätsel gelöst!}
translate D LichessPuzzlesTheme {Thema:}
translate D LichessPuzzlesMix {Gesunde Mischung}
translate D LichessPuzzlesId {Puzzle-ID}
translate D LichessPuzzlesPlays {Spielt}
translate D LichessPuzzlesThemes {Themen}
translate D LichessPuzzlesPerf {Typ}
translate D LichessPuzzlesClock {Uhr}
translate D LichessPuzzlesRated {Bewertet}
translate D LichessPuzzlesGame {Spiel}
translate D LichessPuzzlesNoNew {Für diese Einstellungen wurden keine neuen Rätsel gefunden.\n\nVersuchen Sie, das Thema, den Schwierigkeitsgrad oder die Rätselfarbe zu ändern.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate D ObuilderTitle {Eröffnungs-Builder}
translate D ObuilderIntro {Erweitert das offene Spiel von der Brettposition aus um die wesentlichen Linien, die es zu lernen gilt. Eine Datenbank mit Partien liefert die Spielzüge: Starke Spieler wählen Ihre eigenen, die des Gegners diejenigen, auf die Sie wahrscheinlich treffen werden. Die Engine-Auswertungen der Lichess-Cloud überprüfen sie und beurteilen, wo jede Zeile endet. Die bereits im Spiel befindlichen Züge bleiben bestehen.}
translate D ObuilderRepertoire {Repertoire}
translate D ObuilderLevel {Abdeckung}
translate D ObuilderLevelTip {Wie viele Antworten des Gegners sind in der Akte enthalten? Es wählt nicht Ihre Bewegungen aus: Der durchschnittliche Elo und der Stil Ihrer Gegner tun es. Kurze Vorbereitung: Ein paar Zeilen zum Durchsehen vor einem Spiel. Club: Die Antworten kamen am häufigsten vor. Turnier: eine Datei zum Lernen und Spielen. Enzyklopädisch: auch die seltenen Antworten. Jede Auswahl füllt die erweiterten Felder aus.}
translate D ObuilderLevelDesc_quick {Nur die wichtigsten Antworten, die man vor einem Spiel durchsehen sollte: Bis zu %s Zeilen, %s bewegt sich tief}
translate D ObuilderLevelDesc_club {Die Antworten, denen Sie am häufigsten begegnen werden: bis zu %s Zeilen, %s bewegt sich tief}
translate D ObuilderLevelDesc_tournament {Auch die selteneren Antworten, damit Sie nur wenige Gegner überraschen können: Bis zu %s Zeilen, %s bewegt sich tief}
translate D ObuilderLevelDesc_encyclopedic {Fast alles, was gespielt wird, auch seltene Antworten: bis zu %s Zeilen, %s bewegt sich tief}
translate D ObuilderLevel_quick {Schnelle Vorbereitung}
translate D ObuilderLevel_club {Verein}
translate D ObuilderLevel_tournament {Turnier}
translate D ObuilderLevel_encyclopedic {Enzyklopädisch}
translate D ObuilderCustom {Brauch}
translate D ObuilderOppElo {Das durchschnittliche Elo Ihrer Gegner}
translate D ObuilderOppEloHelp {Wirst du auch auf stärkere Spieler treffen? Erhöhen Sie die Abdeckung, nicht den Elo.}
translate D ObuilderOppEloTip {Die durchschnittliche Bewertung der Gegner, die Sie erwarten: für ein Event die dieses Events; ansonsten das der Gegner Ihres letzten Jahres. Es entscheidet beide Seiten. Ihre Antworten basieren auf den jüngsten Spielen der Gegner, die weniger als 200 Punkte davon entfernt sind. je weniger es sind, desto mehr zählt die gesamte Datenbank. Deine Züge sind diejenigen, die von Spielern mindestens dieser Wertung gewählt werden (ab 2400: von mindestens 2400, darüber sind die Spiele zu wenig). Auch stärkeren Gegnern hält die Feile stand: Sie verlassen sie seltener als der Durchschnitt. 0 = jeder Gegner.}
translate D ObuilderStyle {Stil Ihrer Bewegungen}
translate D ObuilderStyle_main {Hauptlinien}
translate D ObuilderStyleDesc_main {Die Bewegungen, die starke Spieler am häufigsten spielen}
translate D ObuilderStyleTip_main {Bei jedem Ihrer Züge, der am häufigsten gespielte in den Spielen, in denen Ihre Seite mindestens die Elo-Wertung Ihres Gegners hat (Fortgeschritten: Mindest-Elo für meine Züge).}
translate D ObuilderStyle_trending {Im Trend}
translate D ObuilderStyleDesc_trending {Was starke Spieler in den letzten Jahren am meisten ausgewählt haben}
translate D ObuilderStyleTip_trending {Der Zug mit dem höchsten Anteil unter den starken Spielerspielen der letzten Jahre (Fortgeschritten: Letzte Jahre).}
translate D ObuilderStyle_sidelines {Nebentätigkeiten}
translate D ObuilderStyleDesc_sidelines {Weniger gespielte, aber solide Bewegungen: Sie überraschen den Gegner}
translate D ObuilderStyleTip_sidelines {Ein Zug, der in 2-15 % der Spiele mindestens so gut ist wie der Hauptzug: nach der Wolkenbewertung (innerhalb von 0,3 vom Besten), wenn einer vorhanden ist, sonst ein Grün oder ! / !? Buchzug, ansonsten eine um die Anzahl der Spiele korrigierte Punktzahl und eine ebenso hohe Leistung.}
translate D ObuilderStyle_sharp {Scharf}
translate D ObuilderStyleDesc_sharp {Komplexe Positionen und entscheidende Ergebnisse}
translate D ObuilderStyleTip_sharp {Wenig Unentschieden und eine Punktzahl von mindestens 45 %; Könige auf gegenüberliegenden Flügeln zählen zu seinen Gunsten.}
translate D ObuilderStyle_gambits {Gambits}
translate D ObuilderStyleDesc_gambits {Material für Initiative und Entwicklung}
translate D ObuilderStyleTip_gambits {In der am häufigsten gespielten Fortsetzung hat Ihre Seite innerhalb weniger Halbzüge mindestens einen Bauern weniger; Er muss immer noch mindestens 42 % erreichen und darf bei der Wolkenbewertung nicht schlechter als etwa -0,7 sein.}
translate D ObuilderStyle_solid {Solide}
translate D ObuilderStyleDesc_solid {Ruhige Positionen, Börsen und wenig Risiko}
translate D ObuilderStyleTip_solid {Viele Remisen, ein Punktestand von mindestens 48 % und Figurentausch innerhalb weniger Halbzüge.}
translate D ObuilderStyleFallback {In %s-Positionen fand der Stil keine Bewegung: Dort wurden Hauptlinien verwendet.}
translate D ObuilderSources {Quellen}
translate D ObuilderDatabase {Referenzdatenbank}
translate D ObuilderDatabaseTip {Die Spiele, aus denen die Statistiken stammen. Zuerst wird die Datenbank eines geöffneten Baumfensters ausgewählt.}
translate D ObuilderDatabaseHelp {Wesentlich: Jeder Zug und jeder Prozentsatz kommt von seinen Spielen. Je größer und aktueller, desto besser.}
translate D ObuilderBook {Buch}
translate D ObuilderBookTip {Ein OpenBook Rich-Buch (.obr) beurteilt die Bewegungen: Rot und ? / ?! diejenigen werden nie ausgewählt, grün und ! / !? diejenigen zählen als Sound für Sidelines. Jedes Buch, auch Polyglot (.bin), gibt Ihren letzten Zug in einer Reihe an, in der die Datenbank keine Partien enthält.}
translate D ObuilderNoBook {Kein Buch}
translate D ObuilderOtherBook {Andere...}
translate D ObuilderNoBookHint {Die Spiele und die Cloud-Auswertung entscheiden allein. Am besten eignet sich ein ChessBase .ctg-Buch, das gute und schlechte Züge markiert (Tools: CTG in OBR konvertieren); ohne eine wird Elo2400.bin mit dem Programm geliefert.}
translate D ObuilderObrHint {Die Züge, die es als schlecht markiert, werden nie ausgewählt, diejenigen, die es als gut markiert, gelten als solide Nebenvarianten.}
translate D ObuilderBinHint {Beendet eine Zeile, in der die Datenbank keine Spiele enthält: Elo2400.bin mit der Auswahl von Spielern über 2400. Am besten eignet sich ein ChessBase-.ctg-Buch, das auch gute und schlechte Züge markiert: Tools: CTG in OBR konvertieren.}
translate D ObuilderBookMove {Buch}
translate D ObuilderCloudEval {Lichess Cloud-Auswertung}
translate D ObuilderCloudEvalHelp {Die Meinung einer Engine zu Nebenlinien, Gambits und dem Ende jeder Linie. Die Positionen (FEN) werden an lichess.org gesendet.}
translate D ObuilderCloudEvalTip {Kostenlos und ohne Konto. Wird für die Qualität von Nebenlinien und Gambits verwendet, ein Bewertungssymbol am Ende jeder Linie und Ihr letzter Zug, wenn in der Datenbank keine Partien vorhanden sind. Oft fehlen tiefe Positionen; Ohne Netzwerk wird die Datei trotzdem erstellt.}
translate D ObuilderEvalDown {Lichess hat nicht geantwortet: Die Datei wurde ohne die Cloud-Auswertung erstellt.}
translate D ObuilderEvalMove {Cloud-Auswertung}
translate D ObuilderReplyStats {Schreiben Sie, wie oft jede Antwort abgespielt wird}
translate D ObuilderReplyStatsHelp {Nur wenn der Gegner mehr als eine Antwort hat, zum Beispiel: 3.Lc4 {Sf6 52 %, Lc5 43 % (52919 Partien)}}
translate D ObuilderReplyStatsTip {Ein Kommentar vor den Antworten verrät Ihnen auf einen Blick, wie oft die einzelnen Antworten gespielt werden. Die Zahlen entsprechen denen der gesamten Datenbank am Tag der Erstellung, wie im Baumfenster; Die Reihenfolge ist die der Zeilen, zuerst die heute wahrscheinlichsten Antworten Ihrer Gegner (siehe deren Elo): Eine, die eine in der Vergangenheit häufiger gespielte Antwort überholt hat, sagt „kürzlich davor“. Deaktivieren Sie diese Option für eine sauberere Notation, beispielsweise wenn die Datei in eine Maske verschoben wird.}
translate D ObuilderAdvanced {Fortschrittlich}
translate D ObuilderOpt_pCutoff {Wahrscheinlichkeitsschwelle}
translate D ObuilderOptHelp_pCutoff {Die Antwort eines Gegners wird nur dann berücksichtigt, wenn ihn mindestens dieser Anteil der Spiele von der Startposition aus erreicht. Niedriger = größere Datei.}
translate D ObuilderOptTip_pCutoff {Der Anteil zählt nur die Entscheidungen des Gegners; Ihre eigenen Züge reduzieren ihn nicht. Der Wert der schnellen Vorbereitung ergibt sich aus ein paar kurzen Zeilen. Das Turnier ist die Akte eines Turnierspielers.}
translate D ObuilderOpt_minGames {Mindestspiele}
translate D ObuilderOptHelp_minGames {Eine in weniger Spielen gespielte Antwort geht nicht ein: zu wenige, um eine Gewohnheit vom Zufall zu unterscheiden.}
translate D ObuilderOptTip_minGames {Gezählt in der gesamten Referenzdatenbank. Die am häufigsten gespielte Antwort ist eine Ausnahme: Die Linie geht damit bis zu den Mindestspielen für Ihre Züge weiter.}
translate D ObuilderOpt_minGamesMine {Mindestspiele für Ihre Züge}
translate D ObuilderOptHelp_minGamesMine {Einer Ihrer Züge ist nur dann ein Kandidat, wenn starke Spieler ihn mindestens so oft gespielt haben. Bei weniger Spielen bleibt eine Linie stehen.}
translate D ObuilderOptTip_minGamesMine {Wenn es unter den Partien der starken Spieler keinen Zug gibt, werden alle Partien der Datenbank verwendet.}
translate D ObuilderOpt_maxPly {Maximale Tiefe}
translate D ObuilderOptHelp_maxPly {Halbbewegungen über die Ausgangsposition hinaus.}
translate D ObuilderOptTip_maxPly {Eine Linie, die in Ihrem Zug stoppt, erhält am Ende immer noch Ihren Zug.}
translate D ObuilderOpt_maxLines {Maximale Anzahl an Zeilen}
translate D ObuilderOptHelp_maxLines {Eine Obergrenze für die Anzahl der Zeilen: Die wahrscheinlichsten werden beibehalten.}
translate D ObuilderOptTip_maxLines {Die Linien werden von der wahrscheinlichsten Position aus zuerst gezogen, sodass die Kappe die seltensten Linien abschneidet, wo auch immer sie sich befinden.}
translate D ObuilderOpt_maxReplies {Antworten pro Position}
translate D ObuilderOptHelp_maxReplies {Wie viele Gegner höchstens auf jede Position antworten.}
translate D ObuilderOptTip_maxReplies {Die am häufigsten gespielten Antworten kommen zuerst.}
translate D ObuilderOpt_myAlternatives {Ihre Alternativen}
translate D ObuilderOptHelp_myAlternatives {Zweite Wahl für Ihre Seite, neben Ihrem Hauptzug.}
translate D ObuilderOptTip_myAlternatives {0 = nur ein Zug. Eine Alternative beginnt mit der Wahrscheinlichkeit, die mit der untenstehenden Gewichtung multipliziert wird, sodass ihre Linien kürzer sind.}
translate D ObuilderOpt_altFactor {Gewicht der Alternativen}
translate D ObuilderOptHelp_altFactor {Zwischen 0 und 1: Je niedriger, desto kürzer sind die Zeilen Ihrer zweiten Auswahl.}
translate D ObuilderOptTip_altFactor {Die Wahrscheinlichkeit einer Alternative ist die Wahrscheinlichkeit der Position multipliziert mit diesem Gewicht.}
translate D ObuilderOpt_theoryElo {Minimaler Elo für meine Bewegungen}
translate D ObuilderOptHelp_theoryElo {Ihre Züge werden aus den Spielen von Spielern mit mindestens dieser Bewertung ausgewählt. 0 = Elo deiner Gegner.}
translate D ObuilderOptTip_theoryElo {Mit 0 folgt es dem durchschnittlichen Elo Ihrer Gegner, bis zu 2400. Schreiben Sie eine Zahl, um von stärkeren Spielern zu lernen als denen, denen Sie begegnen.}
translate D ObuilderOpt_trendYears {Letzte Jahre}
translate D ObuilderOptHelp_trendYears {Wie viele der letzten Jahre zählen als aktuell, für die Antworten des Gegners und für den Trending-Stil?}
translate D ObuilderOptTip_trendYears {Vom aktuellen Jahr zurückgezählt. Moden ändern sich: Eine vor zwanzig Jahren übliche Antwort kann heute kaum noch erfüllt werden.}
translate D ObuilderOpt_modelGames {Modellspiele}
translate D ObuilderOptHelp_modelGames {Beendet jede Zeile mit einem Spiel, aus dem Sie lernen können und das Ihre Seite gewonnen hat (ein Unentschieden, bei dem kein Sieg viel wert ist).}
translate D ObuilderOptTip_modelGames {Bevorzugt werden starke Spieler, vor allem auf Ihrer Seite und gegen einen Gegner, der nicht viel schwächer ist und jüngere Jahre hat. Ein verlorenes Spiel wird nie angezeigt.}
translate D ObuilderOpt_extendMain {Zeilen fortsetzen}
translate D ObuilderOptHelp_extendMain {Unterhalb des Schwellenwerts wird eine Zeile mit der am häufigsten gespielten Antwort fortgesetzt, anstatt anzuhalten.}
translate D ObuilderOpt_extendFloor {Wie weit gehen die Linien weiter?}
translate D ObuilderOptHelp_extendFloor {Eine Linie verläuft unterhalb des Schwellenwerts, solange ihre Wahrscheinlichkeit mindestens diesem Anteil des Schwellenwerts entspricht.}
translate D ObuilderOptTip_extendFloor {Seltene Linien beginnen näher daran und enden früher als die Hauptlinien. Höher = kürzere Zeilen; 0 = bis zur maximalen Tiefe.}
translate D ObuilderOptTip_extendMain {Der Schwellenwert entscheidet dann, wo die Datei verzweigt; Die Linien dauern eine Weile, je mehr, desto wahrscheinlicher sind sie.}
translate D ObuilderCriticals {Fügen Sie seltene, aber gefährliche Antworten hinzu}
translate D ObuilderCriticalsHelp {Fallen, Bewegungen, mit denen Ihre natürliche Antwort nicht zurechtkommt, Fehler, die Sie bestrafen: eine kurze Zeile mit der Aufschrift „Tricky“ oder „Mistake“}
translate D ObuilderCriticalsTip {Eine Falle (wer sie spielt, punktet über seiner Wertung), eine Antwort, bei der Ihre natürliche Antwort fehlschlägt, eine Antwort mit nur einer guten Antwort oder ein Fehler, der eine Bestrafung wert ist (ein schneller, nicht offensichtlicher Sieg oder eine scharfe Stellung). Die letzten beiden benötigen die Cloud-Auswertung.}
translate D ObuilderCritTrap {Knifflig: Seine Spieler erzielen einen Elo-Wert von %s über ihrer Wertung}
translate D ObuilderCritNatural {Knifflig: Das natürliche %s punktet mit %s%%, %s %s%%}
translate D ObuilderCritOnly {Knifflig: Nur %s gilt}
translate D ObuilderCritError {Fehler: Bestrafe es (%s)}
translate D ObuilderRareLevel {Selten auf Ihrem Niveau: %s%% der letzten Spiele bei %s-%s, %s%% aller Spiele}
translate D ObuilderRareNow {Jetzt selten: %s%% der letzten Spiele, %s%% aller Spiele}
translate D ObuilderStyled {Stil: %s}
translate D ObuilderRefMain {Hauptlinien: %s%%, %s Spiele}
translate D ObuilderRefBest {Das Beste der Engine: %s, %s vor der nächsten Bewegung in der Tiefe %s}
translate D ObuilderRefOtb {Am besten auf dem Brett: Erzielt %s%% mehr Punkte, als die Bewertungen der Spieler vorhersagen, im Vergleich zu den anderen Zügen (%s Spiele)}
translate D ObuilderBuild {Bauen}
translate D ObuilderSearching {Suche in der Datenbank...}
translate D ObuilderProgress {Positionen: %s, Zeilen: %s}
translate D ObuilderCancelled {Abgebrochen: Dem Spiel wurde nichts hinzugefügt}
translate D ObuilderMoved {Das Spielbrett hat sich während des Aufbaus geändert: Dem Spiel wurde nichts hinzugefügt}
translate D ObuilderSummary {Jetzt im Spiel: %s Linien, %s Züge, %s Halbzüge tief}
translate D ObuilderFromStart {Von der Ausgangsposition aus}
translate D ObuilderGames {%s Spiele}
translate D ObuilderAhead {kürzlich vor %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate D WoodpeckerTitle {Spechtmethode}
translate D WoodpeckerColName {Satz}
translate D WoodpeckerColExercises {Übungen}
translate D WoodpeckerColCycle {Zyklus}
translate D WoodpeckerColProgress {Dieser Zyklus}
translate D WoodpeckerColLast {Letzte Sitzung}
translate D WoodpeckerColDays {Tage}
translate D WoodpeckerColTime {Lösungszeit}
translate D WoodpeckerColResults {gelöst/fehlgeschlagen}
translate D WoodpeckerColPct {Punktzahl}
translate D WoodpeckerColDate {Datum}
translate D WoodpeckerColDuration {Dauer}
translate D WoodpeckerColPoints {Punkte}
translate D WoodpeckerNew {Neues Set...}
translate D WoodpeckerOpenDatabase {Öffnen Sie die Puzzle-Datenbank}
translate D WoodpeckerTrain {Zug}
translate D WoodpeckerEvaluate {Auswerten...}
translate D WoodpeckerStats {Statistiken}
translate D WoodpeckerDelete {Löschen}
translate D WoodpeckerContinue {Weiter (Eingabe)}
translate D WoodpeckerSessionOptions {Sitzung}
translate D WoodpeckerAutoPause {Machen Sie nach jeder Übung eine Pause}
translate D WoodpeckerNoIdlePause {Im Leerlauf nicht pausieren (die Uhr läuft weiter)}
translate D WoodpeckerPausedAfter {Nach der Übung pausiert. Gehen Sie die Lösung schrittweise durch und drücken Sie dann Weiter (Eingabetaste).}
translate D WoodpeckerPause {Pause}
translate D WoodpeckerResume {Wieder aufnehmen}
translate D WoodpeckerEnd {Sitzung beenden}
translate D WoodpeckerNoSets {Noch kein Set: Klicken Sie auf „Neues Set“, um mit den in Scid enthaltenen Rätseln zu beginnen, weitere von Lichess herunterzuladen oder ein PGN-Buch zu verwenden.}
translate D WoodpeckerUnrated {%d von %d Übungen haben kein ! / !! Noten: Bewerten Sie das Set, um diese Boni zu erhalten (frühere Sitzungen werden ebenfalls neu bewertet).}
translate D WoodpeckerCycleOver {Zyklus %d ist abgeschlossen. Ruhen Sie bis %s, dann beginnt der nächste Zyklus mit der Hälfte der Tage.}
translate D WoodpeckerCycleLine {Zyklus %d: %d/%d erledigt, %d Tage geplant, Frist %s.}
translate D WoodpeckerQuotaLine {Heute: %d von %d Übungen.}
translate D WoodpeckerQuotaRaised {Sie liegen etwas zurück: Das heutige Ziel ist %d statt %d.}
translate D WoodpeckerDeadlineMoved {Nach der Pause verschob sich die Frist um %d Tage auf %s; Das Tagesziel ist %d.}
translate D WoodpeckerOverStretch {Der Zyklus hat die doppelte geplante Länge erreicht: Die Frist bleibt bei %s und das Tagesziel ist %d.}
translate D WoodpeckerDeleteAsk {Den Satz „%s“ mit seiner Datenbank und seinen Statistiken löschen?}
translate D WoodpeckerNewTitle {Neues Specht-Set}
translate D WoodpeckerName {Name}
translate D WoodpeckerFromLichess {Rätsel von Lichess}
translate D WoodpeckerFromPuzzles {In Scid enthaltene Rätsel (bewertet mit Lichess Rätseln)}
translate D WoodpeckerAdvanced {Fortschrittlich}
translate D WoodpeckerUseLichess {Holen Sie sich Rätsel von Lichess anstelle der enthaltenen Sets}
translate D WoodpeckerPicking {Auswahl der Rätsel...}
translate D WoodpeckerShortAsk {Von den in Scid enthaltenen Rätseln sind nur noch %d der angeforderten %d-Rätsel auf Ihrem Level.

Das andere %d von Lichess herunterladen?

Nein: Das Set wird mit den gefundenen Rätseln erstellt.}
translate D WoodpeckerNoPuzzles {Für dieses Level, Thema und diese Seite ist kein Rätsel mehr übrig.}
translate D WoodpeckerCount {Übungen}
translate D WoodpeckerDifficulty {Schwierigkeit}
translate D WoodpeckerTheme {Thema}
translate D WoodpeckerThemeMix {Gemischt (empfohlen)}
translate D WoodpeckerColor {Seite}
translate D WoodpeckerColor_both {Beide}
translate D WoodpeckerColor_white {Weiß}
translate D WoodpeckerColor_black {Schwarz}
translate D WoodpeckerToken {Lichess-Token}
translate D WoodpeckerFromFile {PGN- oder Scid-Datenbank (z. B. ein Buch)}
translate D WoodpeckerFileHelp {Jedes Spiel, das von einer vorbereiteten Position aus beginnt, wird zu einer Übung: Die Hauptlinie ist die Lösung, Variationen werden ignoriert. Der Autor! Und !! werden aufbewahrt.}
translate D WoodpeckerDays1 {Erster Zyklus (Tage)}
translate D WoodpeckerRestDays {Ruhezeit zwischen den Zyklen (Tage)}
translate D WoodpeckerDaysHelp {Jeder spätere Zyklus erhält die Hälfte der Tage des vorherigen: Ziel ist es, die Lösungszeit in jedem Zyklus zu halbieren.}
translate D WoodpeckerLoad {Ungefähr %d Übungen pro Tag für %d Tage.}
translate D WoodpeckerLoadOneDay {Alle %d Übungen an einem Tag.}
translate D WoodpeckerLoadLeft {Ungefähr %d Übungen pro Tag für die verbleibenden %d Tage.}
translate D WoodpeckerCircle {Innerer Kreis...}
translate D WoodpeckerCircleTitle {Innerer Kreis}
translate D WoodpeckerCircleIntro {Nicht genug Zeit für das ganze Set? Behalten Sie nur die ersten Übungen bei: Sie werden zu Ihrem Zyklus, den Sie beliebig oft wiederholen können, mit den üblichen Ruhetagen und Statistiken. Es wird nichts gelöscht: Die anderen Übungen warten, bis Sie entscheiden, was mit ihnen geschehen soll.}
translate D WoodpeckerCircleSize {Übungen im Kreis}
translate D WoodpeckerCircleOf {von %d}
translate D WoodpeckerCircleDaysLeft {Verbleibende Tage im Zyklus %d}
translate D WoodpeckerCircleDaysNext {Tage für Zyklus %d}
translate D WoodpeckerCircleRest {Die anderen %d Übungen:}
translate D WoodpeckerCircleKeep {Bewahren Sie sie in diesem Set auf}
translate D WoodpeckerCircleMove {Verschieben Sie sie jetzt in ein neues Set}
translate D WoodpeckerCircleGive {Gib sie den mitgelieferten Rätseln zurück}
translate D WoodpeckerCircleKeepHelp {Empfohlen. Sie bleiben mit ihrem im Set! Und !! und werden aus den Zyklen ausgeschlossen. Öffnen Sie sie später mit Inner Circle...: Sie folgen dann dem Circle.}
translate D WoodpeckerCircleMoveHelp {Sie werden zu einer eigenen Gruppe, die nach ihrem eigenen Zeitplan trainiert wird. Dieses Set behält nur den Kreis.}
translate D WoodpeckerCircleGiveHelp {Sie verlassen dieses Set endgültig und ein neues Set kann sie wieder anlocken. Ihre Statistiken darüber bleiben erhalten.}
translate D WoodpeckerCircleOpenNow {Dieser Zyklus schließt den Kreis ab und fährt dann mit den geöffneten %d-Übungen fort. In jedem späteren Zyklus wird diese Reihenfolge beibehalten: zuerst der Kreis, dann die anderen.}
translate D WoodpeckerCircleOpenNext {Ab Zyklus %d hat jeder Zyklus alle %d Übungen: zuerst den Kreis, dann die geöffneten.}
translate D WoodpeckerCircleNewName {Name des neuen Sets}
translate D WoodpeckerCircleStart {Starten Sie den Kreis}
translate D WoodpeckerCircleState {Dieses Set trainiert einen inneren Kreis: die ersten %d-Übungen. Die anderen %d sind gesperrt. Was soll mit ihnen passieren?}
translate D WoodpeckerCircleOpenHere {Öffnen Sie sie in diesem Set nach dem Kreis}
translate D WoodpeckerCircleOpenMove {Verschieben Sie sie in einen neuen Satz}
translate D WoodpeckerCircleOpenGive {Gib sie den mitgelieferten Rätseln zurück}
translate D WoodpeckerCircleOpen {Offen}
translate D WoodpeckerCircleGiveAsk {%d Übungen zu den enthaltenen Rätseln zurückgeben? Sie verlassen diesen Satz endgültig (Ihre Statistiken bleiben erhalten) und ein neuer Satz kann sie erneut ziehen.}
translate D WoodpeckerCirclePart {%s, Teil 2}
translate D WoodpeckerCircleNote {Innerer Kreis: Du trainierst die ersten %d-Übungen; %d weitere sind gesperrt (Innerer Kreis... um sie zu öffnen).}
translate D WoodpeckerCircleNone {Dieser Zyklus enthält zu wenige Übungen für einen inneren Kreis.}
translate D WoodpeckerCircleMoved {%d-Übungen wurden in den neuen Satz „%s“ verschoben.}
translate D WoodpeckerDanger {Gefahrenzone}
translate D WoodpeckerReset {Statistiken zurücksetzen...}
translate D WoodpeckerResetTitle {Statistiken zurücksetzen}
translate D WoodpeckerResetAsk {„%s“ ab Zyklus 1 erneut starten, als wäre es neu?

Ihre bisherigen Statistiken (%d gespielte Übungen) werden im Ordner des Satzes archiviert und nicht gelöscht: „Statistik wiederherstellen“ bringt sie zurück. Die Übungen und ihre ! Und !! bleib wie sie sind. Ein innerer Kreis wird entfernt, sodass der Zyklus wieder die gesamte Menge darstellt.}
translate D WoodpeckerResetDo {Zurücksetzen}
translate D WoodpeckerRestore {Statistiken von %s wiederherstellen...}
translate D WoodpeckerRestoreAsk {Die auf %s beiseite gelegten Statistiken zurückbringen?}
translate D WoodpeckerRestoreSwap {Die aktuellen (%d gespielten Übungen) werden an ihrer Stelle beiseite gelegt, sodass Sie zurückwechseln können.}
translate D WoodpeckerCreate {Erstellen}
translate D WoodpeckerBadNumber {Keine gültige Nummer: %s}
translate D WoodpeckerNoDifficulty {Wählen Sie mindestens einen Schwierigkeitsgrad und mehrere Übungen.}
translate D WoodpeckerDownloading {Rätsel werden von Lichess heruntergeladen...}
translate D WoodpeckerBuilding {Aufbau der Datenbank des Sets...}
translate D WoodpeckerCreateFailed {Das Set konnte nicht erstellt werden:
%s}
translate D WoodpeckerCreated {Set erstellt: %d Übungen.}
translate D WoodpeckerFewer {Lichess hat %d der angeforderten %d Rätsel gegeben.}
translate D WoodpeckerNoFile {%s kann nicht gelesen werden}
translate D WoodpeckerSkipped {%d Spiele wurden übersprungen (keine Aufbauposition oder keine Züge).}
translate D WoodpeckerMarksIncluded {Die wichtigsten Schritte! Und !! sind bereits markiert, sodass es losgehen kann. Sie können das Set weiterhin über das Menü mit Ihrer eigenen Engine bewerten.}
translate D WoodpeckerEvalRecommended {Bewerten Sie es jetzt mit der Rezension? Sehr zu empfehlen: Es markiert die wichtigsten Schritte! und !!, die Bonuspunkte bringen. Es dauert etwa eine Sekunde pro Übung und kann auch später durchgeführt werden.}
translate D WoodpeckerLevel_easiest {Am einfachsten}
translate D WoodpeckerLevel_easier {Einfacher}
translate D WoodpeckerLevel_normal {Normal}
translate D WoodpeckerLevel_harder {Schwerer}
translate D WoodpeckerLevel_hardest {Am schwierigsten}
translate D WoodpeckerEvalBusy {Eine Auswertung läuft bereits.}
translate D WoodpeckerSomeAnnotated {Zu %d von %d Übungen sind bereits Anmerkungen vorhanden. Die anderen mit der Rezension ergänzen oder alles mit der Rezension überschreiben?}
translate D WoodpeckerComplete {Komplett mit der Rezension}
translate D WoodpeckerOverwrite {Mit der Bewertung überschreiben}
translate D WoodpeckerAllAnnotated {Alle %d-Übungen sind bereits kommentiert, daher ist die Durchsicht optional. Die Noten des Autors mit denen der Rezension überschreiben?}
translate D WoodpeckerKeep {Behalten Sie die Anmerkungen}
translate D WoodpeckerEvaluating {Bewertung des Sets...}
translate D WoodpeckerEvalPhase_deep {Rückblick: Suche nach Lösungen}
translate D WoodpeckerEvalPhase_shallow {Rückblick: Welche Spielzüge sind offensichtlich}
translate D WoodpeckerEvalPhase_write {Schreiben der Noten}
translate D WoodpeckerEvalDone {Auswertung durchgeführt: %d Übungen; %d Züge markiert ! und %d mit !! markiert, aus %d Zügen zu finden.}
translate D WoodpeckerNoEngine {Es ist keine UCI-Engine konfiguriert (Tools > Engines).}
translate D WoodpeckerEvalAsk {Bewerten Sie %d Übungen mit dieser Engine:}
translate D WoodpeckerOtherMode {Ein weiteres Training oder Spiel ist die Verwendung des Bretts.}
translate D WoodpeckerDatabaseBusy {Die Datenbank des Sets kann nicht gelesen werden, während ein anderes Spiel oder Training das Brett nutzt. Beenden Sie es und versuchen Sie es dann erneut.}
translate D WoodpeckerDatabaseUnsaved {Die Datenbank des Sets enthält nicht gespeicherte Änderungen. Speichern oder verwerfen Sie sie, bevor Sie fortfahren.}
translate D WoodpeckerNoSlot {Kein freier Datenbankplatz für die Sitzung: Schließen Sie eine Datenbank und versuchen Sie es erneut.
(%s)}
translate D WoodpeckerRestAsk {Die Ruhetage enden am %s. Zyklus %d trotzdem starten?}
translate D WoodpeckerUnratedShort {%d Übungen werden nicht ausgewertet, da zählt nur die Zeile.}
translate D WoodpeckerRes1 {gelöst}
translate D WoodpeckerRes2 {fehlgeschlagen}
translate D WoodpeckerPaceHead {Durchschnitt}
translate D WoodpeckerPacePer {pro Übung}
translate D WoodpeckerPaceTarget {Ziel %s s}
translate D WoodpeckerCardStreak {Strähne}
translate D WoodpeckerCardPoints {Punkte}
translate D WoodpeckerCardDeadline {Frist}
translate D WoodpeckerStreakSub {sauber hintereinander}
translate D WoodpeckerPointsSub {des Möglichen}
translate D WoodpeckerDaysLeft {Tage übrig}
translate D WoodpeckerExercise {Übung %d von %d}
translate D WoodpeckerWhiteToMove {Weiß am Zug}
translate D WoodpeckerBlackToMove {Schwarz am Zug}
translate D WoodpeckerYourMove {Ihr Zug.}
translate D WoodpeckerSolved {Gelöst!}
translate D WoodpeckerFailed {Fehlgeschlagen.}
translate D WoodpeckerPoints {+%s / %s}
translate D WoodpeckerNoMarks {(nicht ausgewertet: noch kein ! / !! Bonus)}
translate D WoodpeckerQuotaDone {Das heutige Ziel erreicht! Fahren Sie fort oder beenden Sie die Sitzung.}
translate D WoodpeckerSolutionShown {Gehen Sie die Lösung auf der Tafel oder der Karte durch und drücken Sie dann die Eingabetaste.}
translate D WoodpeckerPaused {Angehalten.}
translate D WoodpeckerAutoPaused {Angehalten: zwei Minuten lang kein Zug. Die Abwesenheit zählt nicht.}
translate D WoodpeckerSessionOver {Sitzung beendet}
translate D WoodpeckerCycleComplete {Zyklus %d abgeschlossen!}
translate D WoodpeckerSumDate {Datum}
translate D WoodpeckerSumDuration {Dauer}
translate D WoodpeckerSumExercises {Übungen abgeschlossen}
translate D WoodpeckerSumPoints {%s von %s Punkten}
translate D WoodpeckerSumAvg {Durchschnitt pro Übung}
translate D WoodpeckerSumQuota {Das heutige Ziel}
translate D WoodpeckerSumCompare {Gegenüber dem vorherigen Zyklus: %d schneller, %d langsamer, %d Fehler behoben, %d neue Fehler.}
translate D WoodpeckerSumReview {Zur Wiederholung: Übungen %s}
translate D WoodpeckerCyclesTitle {Zyklen}
translate D WoodpeckerSessionsTitle {Sitzungen}
translate D WoodpeckerStatsNote {Punkte verwenden die Bewertungszeichen %d. Frühere Sitzungen werden mit denselben Noten neu bewertet, sodass die Zyklen fair verglichen werden können.}
translate D WoodpeckerNoData {Noch kein Zyklus}
translate D WoodpeckerChartLegend {Balken: Lösungszeit gestrichelt: Ziel (vorheriger Zyklus halbiert)}
translate D WoodpeckerTagline {Lösen Sie den gleichen Satz immer wieder, jedes Mal schneller.}
translate D WoodpeckerExit {Verlassen Sie die Sitzung}
translate D WoodpeckerMore {Weitere Übungen}
translate D WoodpeckerToday {Heute}
translate D WoodpeckerCycleShort {Zyklus %d}
translate D WoodpeckerDaysPlanned {%d Tage geplant}
translate D WoodpeckerExercisesShort {Übungen}
translate D WoodpeckerDeadline {Frist %s}
translate D WoodpeckerHidden {Die Lösung erscheint hier.}
translate D WoodpeckerSumCycle {Zyklus}
translate D WoodpeckerTokenSave {Speichern und prüfen}
translate D WoodpeckerTokenCreate {Erstellen Sie ein Token (Scope-Puzzle:Lesen)}
translate D WoodpeckerTokenOk {✓ Token funktioniert: %s.}
translate D WoodpeckerTokenRating {Rätselbewertung %s.}
translate D WoodpeckerTokenNoScope {Diesem Token fehlt der Bereich „puzzle:read“: Erstellen Sie einen mit dem obigen Link.}
translate D WoodpeckerTokenInvalid {Lichess kennt dieses Token nicht.}
translate D WoodpeckerTokenUnchecked {Der Token konnte nicht überprüft werden (keine Verbindung?). Es wird so verwendet, wie es ist.}
translate D WoodpeckerTokenChecking {Überprüfung des Tokens...}
translate D WoodpeckerTokenMissing {Kein Token? Es funktioniert auch mit der oben eingegebenen Puzzle-Bewertung (Lichess Profil, Puzzles). Der Download ist langsamer und es können Rätsel auftauchen, die Sie bereits auf Lichess gelöst haben. Mit einem Token geht es schneller.}
translate D WoodpeckerPreset_automatic {Automatisch (einfacher)}
translate D WoodpeckerPreset_standard {Standard (empfohlen)}
translate D WoodpeckerPreset_challenge {Herausfordernd}
translate D WoodpeckerPreset_tough {Hart (meistens über deinem Niveau)}
translate D WoodpeckerPreset_custom {Angepasst ...}
translate D WoodpeckerPresetHelp_automatic {Meistens einfache Taktiken, sie sofort zu erkennen: das erste Ziel des Buches.}
translate D WoodpeckerPresetHelp_standard {Ein Viertel einfacher, die meisten ungefähr Ihrem Niveau, ein paar schwieriger – der Anteil der einfachen und mittelschweren Abschnitte des Buches.}
translate D WoodpeckerPresetHelp_challenge {Ungefähr und über Ihrem Niveau, für starke Spieler (wie der Abschnitt „Fortgeschritten“ im Buch).}
translate D WoodpeckerPresetHelp_tough {Meistens deutlich über Ihrem Niveau, für starke Spieler, die sich weiterentwickeln wollen.}
translate D WoodpeckerPresetHelp_custom {Wählen Sie den Anteil jedes Lichess-Levels selbst.}
translate D WoodpeckerPresetRating {Die Level beziehen sich auf Ihre Lichess Rätselbewertung (%s).}
translate D WoodpeckerPresetNoRating {Die Level sind relativ zu Ihrer Lichess-Rätselbewertung.}
translate D WoodpeckerRatingAsk {Ihre Lichess Puzzle-Bewertung}
translate D WoodpeckerBadRating {Geben Sie Ihre Lichess-Rätselbewertung (400-3200) ein: Sie befindet sich in Ihrem Lichess-Profil unter „Rätsel“.}
translate D WoodpeckerPresetStated {Die Stufen beziehen sich auf die von Ihnen eingegebene Bewertung (%s).}
translate D WoodpeckerDataDir {Datenordner der Woodpecker-Methode (leer: Scids eigener)}
translate D WoodpeckerNoDataDir {Der Woodpecker-Datenordner kann nicht gefunden werden:\n%s\n\nIst das Laufwerk angeschlossen? Der Ordner wird unter Optionen > Ressourcen festgelegt.}
translate D WoodpeckerDataDirMove {%d Woodpecker-Sets befinden sich im vorherigen Datenordner:\n%s\n\nIn den neuen verschieben?\n%s\n\nNein: Der neue Ordner beginnt leer und die Sets bleiben dort, wo sie sind.}
translate D WoodpeckerDataDirHasSets {Der neue Datenordner enthält bereits %d-Sätze (von einem anderen Computer synchronisiert?):\n%s\n\nScid verwendet diese. Die Sätze des vorherigen Ordners bleiben unter:\n%s}

# Board screenshot
menuText D ToolsScreenshot "Brett-Screenshot" 0 \
  {Speichern Sie die aktuelle Brettposition als PNG-Bild}
translate D ScreenshotTitle {Brett-Screenshot}
translate D ScreenshotFileType {PNG-Bilder}
translate D ScreenshotOverwrite {Eine Datei mit diesem Namen existiert bereits. Überschreiben?}
translate D ScreenshotError {Der Screenshot konnte nicht gespeichert werden.}
translate D ScreenshotSaved {Brett-Screenshot gespeichert:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText D ToolsPublishLichessStudy "Aktuelles Spiel auf Lichess Study veröffentlichen..." 0 \
  {Veröffentlichen Sie das aktuelle Spiel als neues Kapitel einer Ihrer Lichess-Studien}
translate D LichessStudyTitle {In der Studie Lichess veröffentlichen}
translate D LichessStudyToPublish {Zu veröffentlichen: %s (ein Kapitel pro Spiel)}
translate D LichessStudyToken {Lichess-Token:}
translate D LichessStudyCreateToken {Erstellen Sie ein Token (Bereiche „studieren:lesen“ und „studieren:schreiben“)}
translate D LichessStudySearch {Suchstudie:}
translate D LichessStudyChapterSettings {Kapiteleinstellungen}
translate D LichessStudyOrientation {Orientierung:}
translate D LichessStudyOrientationAuto {Automatisch}
translate D LichessStudyAnalysisMode {Analysemodus:}
translate D LichessStudyModeNormal {Normale Analyse}
translate D LichessStudyModeConceal {Nächste Züge ausblenden}
translate D LichessStudyModePractice {Übe mit dem Computer}
translate D LichessStudyModeGamebook {Interaktive Lektion}
translate D LichessStudyCreateNew {Oder erstellen Sie eine neue Studie}
translate D LichessStudyName {Name:}
translate D LichessStudyVisibility {Sichtweite:}
translate D LichessStudyVisPrivate {Privat}
translate D LichessStudyVisUnlisted {Nicht gelistet}
translate D LichessStudyVisPublic {Öffentlich}
translate D LichessStudyCreateAndPublish {Erstellen und veröffentlichen}
translate D LichessStudyAddByLink {Studie, zu der Sie beitragen (Link):}
translate D LichessStudyUnnamed {Studiere %s}
translate D LichessStudyAddButton {Hinzufügen}
translate D LichessStudyReload {Liste neu laden}
translate D LichessStudyPublishButton {Veröffentlichen}
translate D LichessStudyPublishGames {In Lichess-Studie veröffentlichen (%s)...}
translate D LichessStudyAddedByLink {per Link hinzugefügt}

translate D LichessStudyNeedToken {Fügen Sie Ihren Lichess-Token ein und klicken Sie auf „Speichern“.}
translate D LichessStudyLoading {Laden Sie Ihr Studium...}
translate D LichessStudyAccountStatus {Konto %s: %s Studien. Wählen Sie eines aus und klicken Sie auf „Veröffentlichen“.}
translate D LichessStudyTokenInvalid {Das Token enthält ungültige Zeichen: Kopieren Sie es erneut von Lichess.}
translate D LichessStudySaveTokenFirst {Speichern Sie zuerst Ihren Lichess-Token.}
translate D LichessStudyChecking {Studie wird analysiert %s...}
translate D LichessStudyPickStudy {Wählen Sie zunächst eine Studie aus der Liste aus.}
translate D LichessStudyAddLinkPrompt {Fügen Sie den Link einer Studie ein, z.B. https://lichess.org/study/AbCd1234}
translate D LichessStudyNameLength {Der Studienname muss 2 bis 100 Zeichen lang sein.}
translate D LichessStudyCreating {Studie „%s“ wird erstellt...}
translate D LichessStudyCreateFailed {Die Studie „%s“ konnte nicht erstellt werden: %s\n\nEs wurde nichts veröffentlicht.}
translate D LichessStudyDbClosed {Die Datenbank ist nicht mehr geöffnet.}
translate D LichessStudyTooManyGames {Sie haben %s Spiele ausgewählt, aber eine Lichess-Studie enthält höchstens %s Kapitel.}
translate D LichessStudyNoGame {Es gibt kein Spiel auf dem Spielbrett.\n\nUm Spiele aus einer Datenbank zu veröffentlichen, wählen Sie sie in der Spieleliste aus und verwenden Sie das Rechtsklick-Menü.}
translate D LichessStudyNoUsername {Der Benutzername kann aus der Lichess-Antwort nicht gelesen werden.}
translate D LichessStudyCurlNotFound {Curl nicht gefunden: Es wird benötigt, um mit Lichess zu sprechen.}
translate D LichessStudyGameNotFound {Spiel %s nicht in der Datenbank gefunden.}
translate D LichessStudyCannotRead {Spiel %s kann nicht gelesen werden: %s}

translate D LichessStudyFull {Die Studie ist voll: Eine Lichess-Studie umfasst höchstens %s Kapitel.}
translate D LichessStudyNoAnswer {Keine Antwort von Lichess: Überprüfen Sie Ihre Internetverbindung.}
translate D LichessStudy401 {Ungültiges oder abgelaufenes Token (401).}
translate D LichessStudy403 {Berechtigung verweigert (403): Dem Token fehlen die Bereiche „study:read/study:write“, oder Sie können nicht in diese Studie schreiben.}
translate D LichessStudy404 {Studie nicht gefunden (404), oder sie ist privat und Sie sind kein Mitglied.}
translate D LichessStudy429 {Zu viele Anfragen an Lichess (429): Warten Sie eine Minute und versuchen Sie es erneut.}
translate D LichessStudyHttpError {Lichess (HTTP %s): %s}
translate D LichessStudyUnexpected {Unerwartete Antwort von Lichess (HTTP %s). %s}
translate D LichessStudyNetworkError {Netzwerkfehler: %s}

translate D LichessStudyOvfFree {„%s“ hat nur %s kostenlose Kapitel von %s (Lichess-Limit), aber Sie möchten %s Spiele veröffentlichen.}
translate D LichessStudyOvfFull {„%s“ ist voll: Eine Lichess-Studie enthält höchstens %s Kapitel.}
translate D LichessStudyOvfQuestion {%s\n\nWas möchten Sie tun?}
translate D LichessStudyOvfFirst {Veröffentlichen Sie hier nur die ersten %s Spiele (%s wird nicht veröffentlicht)}
translate D LichessStudyOvfSplit {Veröffentlichen Sie die ersten %s Spiele hier und die anderen %s in einer neuen Studie}
translate D LichessStudyOvfAllNew {Veröffentlichen Sie alle %s Spiele in einer neuen Studie}
translate D LichessStudyOvfName {Neuer Studienname:}

translate D LichessStudyCancelled {Veröffentlichung abgebrochen: Es wurde nichts veröffentlicht.}
translate D LichessStudyCheckingFree {Suche nach freien Kapiteln in „%s“...}
translate D LichessStudyPublishing {%s Spiel(e) auf „%s“ veröffentlichen...}
translate D LichessStudyGamesNotPublished {Spiele nicht veröffentlicht, da die Studie voll ist: %s.}
translate D LichessStudyEmptyNew {Die neue Studie „%s“ wurde erstellt, enthält aber keines der Spiele (%s).}
translate D LichessStudyNothingPublished {Es wurde nichts veröffentlicht.%s}
translate D LichessStudyReport {Erstellt %s von %s Kapiteln (%s).%s\n\nDie Studie in Ihrem Browser öffnen?}
translate D LichessStudyReportItem {%s in „%s“}
translate D LichessStudyNoChapters {Es wurde kein Kapitel erstellt.%s}
translate D LichessStudyReports {Lichess-Berichte: %s}

translate D About {Über}
translate D AboutConfigDir {Konfigurationsverzeichnis: %s}
translate D Back {Zurück}
translate D Apply {Anwenden}
translate D Browse {Auswählen}
translate D Cancel {Abbrechen}
translate D Continue {Weiter}
translate D Clear {Leeren}
translate D Close {Schließen}
translate D Contents {Inhalt}
translate D Defaults {Standard}
translate D InvertSearch {Suche invertieren}
translate D Delete {Lösche}
translate D Graph {Grafik}
translate D Help {Hilfe}
translate D Hide {Verbergen}
translate D Import {Importieren}
translate D Index {Index}
translate D LoadGame {Partie laden}
translate D PgnOpenInViewer {Im PGN Viewer öffnen}
translate D MergeGame {Partie zusammenfügen}
translate D MergeVariation {Variation zusammenführen}
translate D MergeVariationIn {Variation in zusammenführen}
translate D MergeGames {Partien kombinieren}
translate D MergeIncludeVars {Fügen Sie Variationen und Kommentare hinzu}
translate D MergeUpToMove {Bis zum Zug:}
translate D MergeUnsavedGame {das offene Spiel, noch nicht gespeichert}
translate D MergeChooseGame {Wählen Sie in der Liste das Spiel aus, mit dem Sie zusammenführen möchten.}
translate D MergeNothingNew {Dieses Spiel hat bereits alle diese Züge.}
translate D Preview {Vorschau} ;# Voransicht!? (KDE)
translate D Revert {Invertieren}
translate D Rename {Umbenennen}
translate D Save {Speichern}
translate D Presets {Voreinstellungen}
translate D SavePreset {Suchvoreinstellung speichern}
translate D PresetName {Name der Voreinstellung:}
translate D Search {Suchen}
translate D Stop {Halt}
translate D Store {Speichern}
translate D Update {Aktualisieren}
translate D ChangeOrient {Fensterausrichtung ändern}
translate D ShowIcons {Symbole anzeigen}
translate D None {Keine}
translate D First {Erste}
translate D Current {Aktuelle}
translate D Last {Letzte}

# General messages:
translate D game {Partie}
translate D games {Partien}
translate D move {Zug}
translate D moves {Züge}
translate D all {Alle}
translate D Yes {Ja}
translate D No {Nein}
translate D AreYouSure {Bist du sicher?}
translate D Both {Beide}
translate D King {König}
translate D Queen {Dame}
translate D Rook {Turm}
translate D Bishop {Läufer}
translate D Knight {Springer}
translate D Pawn {Bauer}
translate D White {Weiß}
translate D Black {Schwarz}
translate D Player {Spieler}
translate D Rating {Elo}
translate D RatingDiff {Elo-Differenz (Weiß - Schwarz)}
translate D AverageRating {Elo-Durchschnitt}
translate D Event {Turnier}
translate D Site {Ort}
translate D Country {Land}
translate D IgnoreColors {Farben ignorieren}
translate D Date {Datum}
translate D EventDate {Turnierdatum}
translate D Decade {Dekade}
translate D Year {Jahr}
translate D Month {Monat}
translate D Months {Januar Februar März April Mai Juni Juli August September Oktober November Dezember}
translate D Days {Son Mon Die Mit Don Fre Sam}
translate D YearToToday {-1J}
translate D YearToTodayTooltip {Setze das Datum 1 Jahr zurück bis heute}
translate D Result {Ergebnis}
translate D Round {Runde}
translate D Length {Länge}
translate D ECOCode {ECO-Code}
translate D ECO {ECO}
translate D Deleted {Gelöscht}
translate D SearchResults {Suchergebnisse}
translate D OpeningTheDatabase {Datenbank öffnen}
translate D Database {Datenbank}
translate D MenuDatabaseSlot {Basis %d: %s}
translate D MenuImportIntoSlot {in %d: %s}
translate D Filter {Filter}
translate D noGames {keine Partien}
translate D allGames {alle Partien}
translate D empty {leer}
translate D clipbase {Ablage}
translate D score {Punkte}
translate D StartPos {Stellung}
translate D Total {Summe}
translate D readonly {schreibgeschützt}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate D DbDlBusy {Eine Spielesammlung wird bereits importiert. Bitte warten Sie, bis der Vorgang abgeschlossen ist.}
translate D DbDlTarget {Legen Sie die Spiele ein:}
translate D DbDlNewBase {Eine neue Datenbank}
translate D DbDlNoDuplicates {Spiele, die in einer offenen Datenbank bereits vorhanden sind (gleiche Spieler, gleiches Datum, gleiches Ergebnis und gleiche Züge), werden übersprungen, sodass bei einem späteren erneuten Import nur die neuen Spiele hinzugefügt werden.}
translate D DbDlNewBaseTitle {Benennen Sie die neue Datenbank}
translate D DbDlBaseOpen {Die Datenbank %s ist geöffnet. Schließen Sie es oder wählen Sie einen anderen Namen.}
translate D DbDlConfirm {%d Dateien, insgesamt %s, werden heruntergeladen und entpackt. Entpackt benötigen die Spiele beim Importieren ein Vielfaches an freiem Speicherplatz. Weitermachen?}
translate D DbDlDownloading {Herunterladen von %s: %s von %s}
translate D DbDlDownloadingNoSize {Herunterladen von %s: %s}
translate D DbDlUnpacking {Auspacken von %s...}
translate D DbDlFailed {%s konnte nicht heruntergeladen werden:
%s}
translate D DbDlUnreachable {Der Server konnte nicht erreicht werden oder die Datei ist nicht mehr vorhanden.}
translate D DbDlIncomplete {Der Download wurde gestoppt, bevor die gesamte Datei angekommen war.}
translate D DbDlNoDownloader {Zum Herunterladen ist curl oder das Tcl-TLS-Paket erforderlich.}
translate D DbDlNo7z {Zum Entpacken einer .7z-Datei ist 7-Zip (7zz, 7z oder 7za) oder bsdtar erforderlich. Installieren Sie eine davon oder entpacken Sie die Datei selbst und wählen Sie die darin enthaltene .pgn- oder .si5-Datei aus.}
translate D DbDlUnpackFailed {%s konnte nicht entpackt werden:
%s}
translate D DbDlNoGames {In %s wurde keine PGN-Datei oder Scid-Datenbank gefunden.}
translate D DbDlNeedPgn {Bei dieser Datei handelt es sich um eine Scid-Datenbank, die nur zu einer neuen Datenbank werden kann. Um Spiele zu einer offenen Datenbank hinzuzufügen, laden Sie stattdessen eine der PGN-Dateien herunter.}
translate D DbDlExists {%s existiert bereits. Wählen Sie einen anderen Namen für die neue Datenbank.}
translate D DbDlLumbraBrowser {Die Gigabase von Lumbra kann nur von der Webseite heruntergeladen werden, die nun in Ihrem Browser geöffnet wird.}
translate D DbDlLumbraNew {Für eine neue Datenbank laden Sie „Lumbra's Gigabase OTB, si5 – Scid 5.0“ (oder „Online“) oder eine der PGN-Dateien herunter.}
translate D DbDlLumbraUpdate {Um die Datenbank auf den neuesten Stand zu bringen, laden Sie eine PGN-Datei wie „OTB partielle %d“ herunter. Spiele, die bereits in der Datenbank vorhanden sind, werden übersprungen.}
translate D DbDlLumbraThenChoose {Wenn der Download abgeschlossen ist, wählen Sie die heruntergeladene Datei aus.}
translate D DbDlLumbraWaiting {Klicken Sie auf „OK“, wenn der Download abgeschlossen ist, und wählen Sie dann die heruntergeladene Datei aus.}
translate D DbDlLumbraFiles {Lumbras Gigabase-Dateien}
translate D DbDlChooseFile {Wählen Sie die heruntergeladene Gigabase-Datei von Lumbra}
translate D DbImportTwicLatest {TWIC importieren (Neueste)}
translate D DbImportTwicCurrentYear {TWIC importieren (aktuelles Jahr)}
translate D DbImportTwicAll {TWIC importieren (alle Ausgaben)}
translate D DbDlTwicChecking {Überprüfe die neueste TWIC-Ausgabe...}
translate D DbDlTwicProgress {TWIC #%d (%d von %d) wird heruntergeladen...}
translate D DbDlTwicUnpacking {Entpacken und Zusammenführen von TWIC #%d (%d von %d) ...}
translate D DbDlTwicMissing {%d von %d TWIC-Ausgaben konnten nicht heruntergeladen werden:
%s

Die heruntergeladenen Ausgaben importieren?}

# Import games (skip duplicates):
translate D ImportInto {Importieren in:}
translate D ImportStripComments {Entfernen Sie Kommentare aus importierten Spielen}
translate D Clipbase {Clipbase}
translate D NoWritableDatabases {Es sind keine beschreibbaren Datenbanken geöffnet. Bitte öffnen oder erstellen Sie zunächst eine Datenbank.}
translate D Imported {Importiert}
translate D Updated {Aktualisiert}
translate D Into {hinein}
translate D Skipped {Übersprungen}
translate D DuplicateGame {Spiel duplizieren}
translate D DuplicateGames {doppelte Spiele}
translate D PgnErrorsWarnings {PGN-Fehler/Warnungen:}
translate D NoPgnErrorsWarnings {ohne PGN-Fehler oder Warnungen.}
translate D NoPgnGameFound {Der einzufügende Text enthält kein PGN-Spiel.}
translate D AddGamesConfirm {%1$d Spiele zur Datenbank „%2$s“ hinzufügen?}
translate D NoGameSelected {In der Liste ist kein Spiel ausgewählt}
translate D GameCopied {Spiel in die Zwischenablage kopiert}
translate D GamesCopied {%d Spiele in die Zwischenablage kopiert}
translate D GamePasted {Spiel aus der Zwischenablage eingefügt}
translate D GamesPasted {%d Spiele aus der Zwischenablage eingefügt}

# Standard error messages:
translate D ErrNotOpen {Dies ist keine geöffnete Datenbank.}
translate D ErrReadOnly \
  {Diese Datenbank ist schreibgeschützt; sie kann nicht geändert werden.}
translate D ErrSearchInterrupted \
  {Suche wurde unterbrochen; Ergebnisse sind unvollständig.}
translate D ErrNoClockComments {In diesem Spiel wurden keine [%clk] Uhrkommentare gefunden.    Fügen Sie Uhrzeiten über das Kommentarfenster (Strg+E) hinzu, um diese Funktion zu nutzen.}
translate D WebInterfaceMissing {Das Webinterface (scid-web) ist nicht Teil dieser Installation. Es wird mit den Release-Paketen nach Version 5.1.4.88 geliefert.}
translate D WebInterfaceFailed {Das Webinterface konnte nicht gestartet werden:}
translate D WebInterfaceOpenBases {In scidCommunity geöffnete Datenbanken sind in der Weboberfläche schreibgeschützt. Um Spiele aus dem Browser zu speichern, schließen Sie zuerst die Datenbank hier.\n\nEine im Browser geöffnete Datenbank kann hier erst geöffnet werden, wenn die Weboberfläche stoppt.}
translate D WebInterfaceOpenBasesWin {In scidCommunity geöffnete Datenbanken können nicht im Webinterface geöffnet werden. Um eine im Browser zu verwenden, schließen Sie sie zuerst hier.\n\nEine im Browser geöffnete Datenbank kann hier erst geöffnet werden, wenn die Weboberfläche stoppt.}
translate D ErrFileInUse {Fehler: Die Datei wird bereits verwendet. Bitte schließen Sie alle anderen Anwendungen, die diese Datenbank verwenden.}

# Drag and drop
translate D DndCannotOpenUri {URI kann nicht geöffnet werden}
translate D DndInvalidUri {Ungültiger URI}
translate D DndUriRejected {URI abgelehnt}
translate D DndUriRejectedDetail {Scid-Datenbanken (.si5, .si4, .si3) oder PGN/EPD-Dateien.}
translate D DndEmptyUriList {In der abgelegten URI-Liste wurden keine Dateien gefunden}
translate D DndOwnerDidntRespond {Ziehen fehlgeschlagen: Der Eigentümer der Auswahl hat nicht geantwortet}




# Game information:
translate D twin {Dublette}
translate D deleted {gelöscht}
translate D comment {Kommentar}
translate D hidden {versteckt}
translate D LastMove {letzter Zug}
translate D NextMove {nächster Zug}
translate D GameStart {Partieanfang}
translate D LineStart {Beginn der Zugfolge}
translate D GameEnd {Partieende}
translate D LineEnd {Ende der Zugfolge}

# Player information:
translate D PInfoAll {Ergebnisse für <b>alle</b> Spiele}
translate D PInfoFilter {Ergebnisse für <b>Filter</b>-Spiele}
translate D PInfoAgainst {Ergebnisse gegen}
translate D PInfoMostWhite {Häufigste Eröffnungen als Weißer}
translate D PInfoMostBlack {Häufigste Eröffnungen als Schwarzer}
translate D PInfoRating {ELO-Historie}
translate D PInfoBio {Biographie}
translate D PInfoEditInfo {Informationen bearbeiten}
translate D PInfoEloFile {Datei}

# Tablebase information:
translate D Draw {Remis}
translate D with {mit}
translate D only {nur}
translate D lose {verlieren}
translate D loses {verliert}

# Tip of the day:
translate D Tip {Tip}
translate D TipAtStartup {Tip beim Starten}
translate D TipConvertPGN {Sie können eine bessere Leistung erreichen, wenn die PGN-Dateien konvertiert werden.}

# Tree window menus:
menuText D TreeFile "Datei" 0
menuText D TreeFileFillWithBase "Cache mit Datenbank füllen" 0 {Die Cache-Datei wird mit allen Partien der aktuellen Datenbank befüllt.}
menuText D TreeFileFillWithGame "Cache mit Partie füllen" 0 {Die Cache-Datei wird mit der aktuellen Partien befüllt.}
menuText D TreeFileSetCacheSize "Cache Größe" 0 {Cachegröße auswählen.}
menuText D TreeFileCacheInfo "Cache info" 0 {Info über Cachenutzung anzeigen.}
menuText D TreeFileSave "Cache-Datei sichern" 12 \
  {Speichere die Zugbaum-Cache-Datei (.stc)}
menuText D TreeFileFill "Cache-Datei füllen" 12 \
  {Fülle die Cache-Datei mit häufigen Eröffnungspositionen}
menuText D TreeFileBest "Beste Partien" 0 \
  {Zeige die Liste bester Partien im Baum}
menuText D TreeFileGraph "Grafikfenster" 0 \
  {Zeige die Grafik für diesen Ast}
menuText D TreeFileCopy "Kopiere Baumfenster in Zwischenablage" 0 \
  {Kopiere die Zugbaum-Statistik in die Zwischenablage}
menuText D TreeFileClose "Baumfenster schließen" 12 {Schließe Zugbaum}
menuText D TreeMask "Maskieren" 0
menuText D TreeMaskNew "Neu" 0 {Neue Maske anlegen}
menuText D TreeMaskOpen "Öffnen" 0 {Maske öffnen}
menuText D TreeMaskOpenRecent "Aktuelle Masken" 0 {Zuletzt geöffnete Masken erneut laden}
menuText D TreeMaskSave "Speichern" 0 {Maske speichern}
menuText D TreeMaskClose "Schließen" 0 {Maske schließen}
menuText D TreeMaskFillWithGame "Mit aktueller Partie füllen" 0 {Maske mit der aktuellen Partie füllen}
menuText D TreeMaskFillWithBase "Mit Datenbank füllen" 0 {Maske mit Datenbankpartien füllen}
menuText D TreeMaskInfo "Info" 0 {Statistik für die aktuelle Maske anzeigen}
menuText D TreeMaskDisplay "Maske als Baum" 0 {Zeigt den Inhalt der aktuellen Maske als Zugbaum}
menuText D TreeMaskSearch "Suchen" 0 {Suchen innerhalb der aktuellen Maske}
menuText D TreeSort "Sortieren" 0
menuText D TreeSortAlpha "Alphabetisch" 0
menuText D TreeSortECO "ECO-Code" 0
menuText D TreeSortFreq "Häufigkeit" 0
menuText D TreeSortScore "Punkte" 0
menuText D TreeOpt "Optionen" 0
menuText D TreeOptSlowmode "Gründliche Suche" 0 {Update mit hoher Genauigkeit, langsamer}
menuText D TreeOptFastmode "Schneller Modus" 0 {Schnelles Update (ignoriert Zugumstellungen)}
menuText D TreeOptFastAndSlowmode "Gründlicher und Schneller Modus" 0 {Zunächst schneller Updatemodus, dann nacharbeit im gründlichen Modus}
menuText D TreeOptStartStop "Automatisch aktualisieren" 0 {Schaltet das automatische aktualisieren ein/aus}
menuText D TreeOptLock "Anbinden" 0 \
  {Zugbaum an aktive Datenbank anbinden(/lösen)}
menuText D TreeOptAutoLoadMask "Letzte Maske automatisch laden" 0 \
  {Öffnen Sie automatisch die zuletzt verwendete Maske, wenn ein Baumfenster geöffnet wird}
menuText D TreeOptTraining "Training" 0 {Trainingsmodus ein-/ausschalten}
menuText D TreeOptDepth "Baumtiefe (Halbzüge)" 0 {Anzahl der im Baum anzuzeigenden Halbzüge (1-4)}
menuText D TreeOptAutosave "Autom. Cache-Datei sichern" 4 \
  {Beim Schließen des Zugbaums automatisch Cache-Datei sichern}
menuText D TreeHelp "Hilfe" 0
menuText D TreeHelpTree "Zugbaumhilfe" 0
menuText D TreeHelpIndex "Index" 0
menuText D TreeFindGames "Partien mit Anmerkung finden" 0 {Liste der Partien erstellen, in denen dieser Zug mit einer Anmerkung gespielt wurde}
translate D SaveCache {Cache sichern}
translate D Training {Training}
translate D PlayFromHere {Spielen Sie von hier aus}
translate D PlayFromHereHelp {Die Engine antwortet, wenn entweder das Zeit- oder Tiefenlimit zuerst erreicht wird. Null bedeutet, dass es für dieses Feld keine Begrenzung gibt.}
translate D PlayFromHereLimit {Zeit- und Tiefenlimit festlegen}
translate D PlayFromHereBusy {Beenden Sie zuerst die aktuelle Rezension oder beenden Sie das Spiel.}
translate D TreeTrainingEndOfLine {Zeilenende erreicht.}
translate D TreeTrainingMoveNotInBase {Dieser Zug ist nicht in der Datenbank.}
translate D LockTree {Anbinden}
translate D TreeDepth {Baumtiefe (halbe Züge):}
translate D TreeLocked {angebunden}
translate D TreeTimingSearch {suchen}
translate D TreeTimingStats {Statistiken}
translate D TreeBest {Beste}
translate D TreeBestGames {Beste Zugbaumpartien}
translate D TreeFindAnyAnn {beliebige Anmerkung}
translate D TreeFindStalePos {Die aktuelle Stellung stimmt nicht mehr mit der kommentierten Baumstellung überein.\nGehen Sie zu ihr zurück und versuchen Sie es erneut.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate D TreeTitleRow \
{    Zug                       ECO       Häufigkeit   Pkte   Elo   Erfl avLen Jahr   %Remis     %Gew}
translate D TreeTotal {SUMME}
translate D TreeWindowTitle {Baum}
translate D DoYouWantToSaveFirst {Soll zuerst gespeichert werden}
translate D AddToMask {Zur Maske hinzufügen}
translate D RemoveFromMask {Entferne von Maske}
translate D AddThisMoveToMask {Diesen Zug zur Maske hinzufügen}
translate D SearchMask {Suche in einer Maske}
translate D DisplayMask {Maske als Zugbaum}
translate D Nag {NAG Code}
translate D Marker {Marker}
translate D Include {Enthalten}
translate D Exclude {Ausgeschlossen}
translate D MainLine {Hauptvariante}
translate D Bookmark {Lesezeichen}
translate D NewLine {Neue Variante}
translate D ToBeVerified {Überprüfen}
translate D ToTrain {Trainieren}
translate D Dubious {Zweifelhaft}
translate D ToRemove {Entfernen}
translate D NoMarker {Keine Kennzeichen}
translate D ColorMarker {Farbe}
translate D WhiteMark {Weiß}
translate D GreenMark {Grün}
translate D YellowMark {Gelb}
translate D BlueMark {Blau}
translate D RedMark {Rot}
translate D CommentMove {Zug kommentieren}
translate D CommentPosition {Position kommentieren}
translate D AddMoveToMaskFirst {Zug zuerst zur Maske hinzufüngen}
translate D OpenAMaskFileFirst {Zunächst Maske öffnen}
translate D Positions {Positionen}
translate D Moves {Züge}

# Finder window:
menuText D FinderFile "Datei" 0
menuText D FinderFileSubdirs "mit Unterverzeichnissen" 0
menuText D FinderFileClose "Dateisuche schließen" 0
menuText D FinderSort "Sortieren" 0
menuText D FinderSortType "Typ" 0
menuText D FinderSortSize "Größe" 0
menuText D FinderSortMod "Modifiziert" 0
menuText D FinderSortName "Namen" 0
menuText D FinderSortPath "Pfad" 0
menuText D FinderTypes "Typen" 0
menuText D FinderTypesScid "Scid-Datenbanken" 0
menuText D FinderTypesOld "Datenbanken im alten Format" 0
menuText D FinderTypesPGN "PGN-Dateien" 0
menuText D FinderTypesEPD "EPD-Dateien" 0
menuText D FinderTypesRep "Repertoire-Dateien" 0
menuText D FinderHelp "Hilfe" 0
menuText D FinderHelpFinder "Hilfe für Dateisuche" 0
menuText D FinderHelpIndex "Index" 0
translate D FileFinder {Dateisuche}
translate D FinderDir {Verzeichnis}
translate D FinderDirs {Verzeichnisse}
translate D FinderFiles {Dateien}
translate D FinderUpDir {hoch}
translate D FinderCtxOpen {Öffnen}
translate D FinderCtxBackup {Sicherungskopie}
translate D FinderCtxCopy {Kopieren}
translate D FinderCtxMove {Verschieben}
translate D FinderCtxDelete {Löschen}

# Player finder:
menuText D PListFile "Datei" 0
menuText D PListFileUpdate "Aktualisieren" 0
menuText D PListFileClose "Spielersuche schließen" 7
menuText D PListSort "Sortieren" 0
menuText D PListSortName "Name" 0
menuText D PListSortElo "Elo" 0
menuText D PListSortGames "Partien" 0
menuText D PListSortOldest "Älteste" 0
menuText D PListSortNewest "Neueste" 0

# Tournament finder:
menuText D TmtFile "Datei" 0
menuText D TmtFileUpdate "Aktualisieren" 0
menuText D TmtFileClose "Turniersuche schließen" 0
menuText D TmtSort "Sortieren" 0
menuText D TmtSortDate "Datum" 0
menuText D TmtSortPlayers "Spieler" 0
menuText D TmtSortGames "Partien" 0
menuText D TmtSortElo "Elo" 0
menuText D TmtSortSite "Ort" 0
menuText D TmtSortEvent "Turnier" 1
menuText D TmtSortWinner "Gewinner" 0
translate D TmtLimit "Anzeigelimit"
translate D TmtMeanElo "Elo-Durchschnitt"
translate D TmtNone "Keine zutreffenden Turniere gefunden."

# Graph windows:
menuText D GraphFile "Datei" 0
menuText D GraphFileColor "Als Farb-Postscript speichern..." 4
menuText D GraphFileGrey "Als Graustufen-Postscript speichern..." 4
menuText D GraphFileClose "Fenster schließen" 0
menuText D GraphOptions "Optionen" 0
menuText D GraphOptionsWhite "Weiß" 0
menuText D GraphOptionsBlack "Schwarz" 0
menuText D GraphOptionsBoth "Beide" 0
menuText D GraphOptionsPInfo "Spielerinfo Spieler" 1
menuText D GraphOptionsEloFile "Elo von Rating-Datei" 0
menuText D GraphOptionsEloDB "Elo von Datenbank" 0
translate D GraphFilterTitle "Filtergrafik: Häufigkeit pro 1000 Partien"
translate D GraphAbsFilterTitle "Filtergrafik: Häufigkeit der Partien"
translate D GraphWinPctTitle "Filterdiagramm: Gewinn % (1-0 und 0-1) an der aktuellen Position pro Jahr"
translate D ConfigureFilter "X-Achse für Jahr, Elo und Züge konfigurieren"
translate D FilterEstimate "Schätzen"
translate D TitleFilterGraph "scidCommunity: Filtergrafik"
translate D WinPct "Gewinnen %"
translate D GraphLine "Liniendiagramm"
translate D GraphBar "Balkendiagramm"
translate D GraphPopup "Popup-Board"
translate D PgnVarClose {Schließen Sie alle Varianten}
translate D PgnVarOpen {Alle Varianten öffnen}
translate D PgnEvaluate {Auswerten}
translate D PgnSaveEval {Auswertung speichern}
translate D PgnOptShort "Kurzer (3-zeiliger) Header"
translate D PgnOptSymbols "Symbolische Anmerkungen"
translate D PgnOptIndentC "Kommentare einrücken"
translate D PgnOptIndentV "Variationen einrücken"
translate D PgnOptColumn "Spaltenstil (eine Bewegung pro Zeile)"
translate D PgnOptSpace "Leerzeichen nach Zugnummern"
translate D PgnOptStripMarks "Entfernen Sie farbige Quadrat-/Pfeilcodes"
translate D PgnOptBoldMainLine "Verwenden Sie fetten Text für Hauptlinienbewegungen"
translate D PgnOptCenter "Aktuellen Zug zentrieren"

# Analysis window:
translate D AddAllVariations {Alle Varianten hinzufügen}
translate D AddMove {Zug hinzufügen}
translate D RemoveMove {Verschieben entfernen}
translate D Annotate {Autom. kommentieren}
translate D FinishGame {Partie beenden}
translate D StartEngine {Engine starten}
translate D LockEngine {Anbinden an aktuelle Position}
translate D AnalysisCommand {Analysebefehl}
translate D PreviousChoices {Vorherige Wahl}
translate D AnnotateTime {Zeit pro Zug in Sek.}
translate D AnnotateAll {Für Züge beider Seiten}
translate D AnnotateWhite {Nur für Züge von Weiß}
translate D AnnotateBlack {Nur für Züge von Schwarz}
translate D AnnotateBlundersOnlyScoreChange {Analyse berichtet Fehler, Bewertungsänderung von/nach: }
translate D LowPriority {Niedrige CPU-Priorität}
translate D ConfigureInformant {Informatorwerte}
translate D Informant!? {Interessanter Zug}
translate D Informant? {Schwacher Zug}
translate D Informant?? {Fehler}
translate D Informant?! {Zweifelhafter Zug}
translate D Informant+= {Weiß hat leichten Vorteil}
translate D Informant+/- {Weiß hat klaren Vorteil}
translate D Informant+- {Weiß hat großen Vorteil}
translate D Informant+-- {Weiß hat erdrückenden Vorteil}
translate D AnalysisAutoCommentTooltip {Generieren Sie KI-Kommentare für das gesamte Spiel}
translate D MoveLabelBest {Beste}
translate D MoveLabelExcellent {Ausgezeichnet}
translate D MoveLabelGood {Gut}
translate D MoveLabelInaccuracy {Ungenauigkeit}
translate D MoveLabelMistake {Fehler}
translate D MoveLabelBlunder {Grober Fehler}
translate D MoveLabelBrilliant {Brillant}
translate D MoveLabelGreat {Großartig}
translate D MoveLabelMiss {Verpasste Chance}
translate D MoveLabelForced {Erzwungen}
translate D MoveLabelBook {Theorie}
translate D GameComment {Partie Kritik}
translate D GameCommentTooltip {Durchsuchen Sie das Spiel nach kommentierten Zügen und erstellen Sie eine KI-Zusammenfassung}
translate D ReviewGameButton {Partie kommentieren}
translate D ReviewGameButtonTooltip {Alle Züge der aktuellen Partie bewerten und kommentieren}
translate D ReviewMoveButton {Zugkommentar}
translate D ReviewMoveButtonTooltip {Aktuellen Zug bewerten und eintragen}
translate D ReviewSettings {Einstellungen der Kommentierung}
translate D ReviewSettingsTooltip {Bewertungsvorgaben konfigurieren}
translate D ToolsWhatThreat {Was droht?}
translate D ToolsWhatThreatTooltip {Frage die Engine, was der Seite am Zug droht}
translate D WhatThreatRunning {Eine Drohungsanalyse läuft bereits.}
translate D WhatThreatNoEngine {Keine Engine eingerichtet. Wähle unter Werkzeuge -> Engine konfigurieren oder öffne zuerst ein Engine-Fenster.}
translate D WhatThreatNoPosition {Es gibt keine Stellung zum Ansehen.}
translate D WhatThreatNoMove {Hier gibt es keinen Zug zum Kommentieren. Gehe zuerst zu einem Zug in der Partie.}
translate D WhatThreatFailed {Die Drohungsanalyse konnte nicht laufen: %s}
translate D WhatThreatNothingForcing {%s hat hier nichts Zwingendes: kein Zug gewinnt Material oder gibt Schach.}
translate D ReviewVerifier {Prüf-Engine}
translate D ReviewVerifierOff {Aus (keine Prüfung)}
translate D ReviewVarLines {Zu schreibende Varianten}
translate D ReviewVarCp {Variantenabstand (cp)}
translate D ReviewReplaceMarks {Ersetzen Sie widersprüchliche Noten und Bewertungen}
translate D ReviewLabelsTab {Etiketten}
translate D ReviewLabelsIntro {Diese legen fest, welche Wörter die Rezension in die Zugkommentare des Spiels schreibt (Spielrezension, Stapelanmerkung und Bewegungskommentar gleichermaßen); [%eval …] wird immer geschrieben; die Tafelmarken werden durch diese Kästchen nicht verändert.}
translate D ReviewLabelDescBest {der oberste Zug, die erste Wahl des Motors}
translate D ReviewLabelDescExcellent {ein Ausrutscher, weniger als 2 % Gewinnchance verloren}
translate D ReviewLabelDescGood {ein Ausrutscher, 2–5 % Gewinnchance verloren}
translate D ReviewLabelDescInaccuracy {ein Fehler, 5–10 % Gewinnchance verloren}
translate D ReviewLabelDescMistake {ein Fehler, 10–20 % Gewinnchance verloren}
translate D ReviewLabelDescBlunder {ein Fehler, 20 % oder mehr Gewinnchance verloren}
translate D ReviewLabelDescBrilliant {ein gesundes Opfer, der Topzug und noch nicht gewonnen}
translate D ReviewLabelDescGreat {Der einzige Zug hält das Spiel aufrecht oder rettet eine verlorene Stellung}
translate D ReviewLabelDescMiss {ein weggeworfener Gewinnvorteil}
translate D ReviewLabelDescForced {der einzige legale Zug, kein anderer Zug spielbar}
translate D ReviewLabelDescBook {Ein Buchzug folgt auf das Eröffnungsbuch}
translate D ReviewMoveWait {Auf die Prüfungstiefe warten}
translate D ReviewMovetime {Zeitlimit (ms)}
translate D ReviewCloudAdopted {%s from the cloud}
translate D ReviewCloudEval {Cloud pre-pass}
translate D ReviewEstimatedRating {Leistungswertung (aus dieser Partie)}
translate D ReviewOpeningMoves {Eröffnungszüge}
translate D ReviewFromPreset {%s (aus dem Motorprofil)}
translate D ReviewProgress {Position %s von %s wird analysiert}
translate D ReviewWaitForDepth {Warte auf Tiefe %s}
translate D ReviewFailed {Prüfung fehlgeschlagen: %s}
translate D ReviewCoach {Trainertext}
translate D ReviewCoachProgress {Annotierung %s von %s · Text %s von %s}
translate D ReviewCoachStreamWaiting {Warte auf die Antwort...}
translate D ReviewWriting {Bericht wird geschrieben...}
translate D ReviewCoachSettings {Trainer-Einstellungen...}
translate D ReviewTab {Rezension}
translate D ReviewCoachTab {Trainer}
translate D CoachRequestCeilingLabel {Gesamtzeitlimit (Sekunden):}
translate D CoachRequestCeilingHint {Die gesamte Anfrage wird nach dieser Zeit gestoppt, auch während sie noch antwortet. Kein Limit lässt ein langsames Modell so lange fertig werden, wie es benötigt.}
translate D CoachCeilingNoLimit {Keine Begrenzung}
translate D CoachIdleTimeoutLabel {Nach (Minuten) keiner Antwort aufgeben:}
translate D CoachIdleTimeoutHint {Wenn für diese viele Minuten keine Daten eintreffen, wird die Anfrage gestoppt und erneut versucht (0 schaltet sie aus). Die oben genannte Gesamtfrist kann dennoch dazu führen, dass eine Antwort, die noch eintrifft, gestoppt wird.}
translate D CoachEffortLabel {Argumentationsaufwand:}
translate D CoachEffortOllamaHint {Ollamas Denkeinstellung für dieses Modell.}
translate D CoachEffortOllamaUnreadHint {Die Denkkontrollen des Modells konnten nicht gelesen werden; wahr oder falsch wird als Ollamas Denkeinstellung gesendet.}
translate D CoachEffortOpenAIHint {Werte, die dieser Endpunkt für dieses Modell akzeptiert. Ein nicht akzeptierter Wert kann dazu führen, dass die Anfrage fehlschlägt.}
translate D CoachEffortOpenAIUnknownHint {Dieser Endpunkt gibt seine Argumentationsebenen nicht bekannt. Dies sind gebräuchliche Namen, keine garantierte Liste.}
translate D CoachEffortPGSHint {Gesendet als reasoning_effort. Modellstandard sendet nichts; Keiner schaltet das Denken dort ab, wo das Modell es unterstützt, und höhere Ebenen verlangen mehr Denken.}
translate D CoachEffortPGSThinkOff {Für dieses Modell dokumentiert: Es denkt nicht standardmäßig; Wählen Sie „Hoch“ oder „Max“, um das Denken anzuregen.}
translate D CoachEffortPGSThinkOn {Für dieses Modell dokumentiert: Es denkt standardmäßig; Wählen Sie „Keine“, um eine schnelle und direkte Antwort zu erhalten.}
translate D CoachThinkingLevelLabel {Denkebene:}
translate D CoachThinkingBudgetLabel {Denkbudget:}
translate D CoachEffortGeminiLevelHint {Wie viel das Modell denken kann, bevor es antwortet.}
translate D CoachEffortGeminiBudgetHint {Token, die das Modell zum Nachdenken ausgeben kann, oder 0, um das Nachdenken dort auszuschalten, wo das Modell dies zulässt.}
translate D CoachEffortDeepSeekHint {Der Begründungsaufwand von DeepSeek für diese Anfrage.}
translate D CoachModelsLoading {Modelle werden geladen...}
translate D CoachModelsNeedKey {Geben Sie zunächst einen API-Schlüssel ein, um die Modellliste zu laden.}
translate D CoachModelsNeedEndpoint {Geben Sie zuerst einen Endpunkt ein, um die Modellliste zu laden.}
translate D CoachModelsFailed {Die Modellliste konnte nicht geladen werden}
translate D CoachPresetLabel {Voreinstellung:}
translate D CoachPresetSaveAs {Speichern unter...}
translate D CoachPresetUpdate {Aktualisieren}
translate D CoachPresetDelete {Löschen}
translate D CoachPresetName {Name der Voreinstellung:}
translate D CoachPresetSaveTitle {Voreinstellung speichern}
translate D ReviewCoachNoModel {Trainertext ist eingeschaltet, aber kein Modell eingerichtet. Öffnen Sie die Bericht-Einstellungen und öffnen Sie den Reiter Coach, um Anbieter und Modell zu wählen.}
translate D ReviewCoachKept {Bericht abgebrochen: %s von %s Trainer-Notizen wurden behalten.}
translate D ReviewCoachFailed {Coach-Prosa: %s von %s Antworten fehlgeschlagen; %s kam mit Prosa zurück. Der erste Fehler war: %s}
translate D ReviewCoachDiscarded {Der Bericht ist fertig, aber der Trainertext wurde verworfen: Während das Modell schrieb, wurde eine andere Partie geöffnet.}
translate D ReviewCoachSummaryLabel {Zusammenfassung}
translate D ReviewCoachLevelLabel {Ebene}
translate D ReviewCoachOpeningLabel {Öffnung}
translate D ReviewCoachOpeningPhase {Eröffnungsphase}
translate D ReviewCoachMiddlegamePhase {Mittelspielphase}
translate D ReviewCoachEndgamePhase {Endspielphase}
translate D ReviewCoachPhase {bewegt sich %d-%d - Genauigkeit W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate D ReviewReportMarker {Spielrezension}
translate D ReviewReportSide {%s: %s%% Genauigkeit, ACPL %d}
translate D ReviewReportKeyMoments {Schlüsselmomente: %s}
translate D ReviewReportPhases {Phasen: %s}
translate D ReviewReportPhase {%s bewegt sich %d-%d (%s %.1f / %s %.1f)}
translate D ReviewReportOpening {Öffnung}
translate D ReviewReportMiddlegame {Mittelspiel}
translate D ReviewReportEndgame {Endspiel}
translate D TimeMs {Zeit (ms)}


# Book window
translate D Book {Buch}
translate D OtherBookMoves {Eröffnungsbuch des Gegners}
translate D OtherBookMovesTooltip {Züge, für die der Gegner eine Antwort kennt}
translate D Alphabetical {Alphabetisch}
translate D BookCount {Bücher}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate D ObrBookMove {Bewegen}
translate D ObrBookGames {Spiele}
translate D ObrBookFrequency {Frequenz}
translate D ObrBookScore {Punktzahl}
translate D ObrBookWDB {W/T/B%}
translate D ObrBookElo {Elo}
translate D ObrBookPerf {Perf}
translate D ObrBookNoStats {(keine Statistik)}
translate D ObrBookDetail {%s %d Spiele (Häufigkeit %.1f%%): +%d =%d -%d (Weiß/Unentschieden/Schwarz) Punktzahl %.1f%% Elo %s Perf %s Farbe %s Flags 0x%02X}
translate D ObrColourRed {Rot}
translate D ObrColourBlue {Blau}
translate D ObrColourGreen {Grün}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate D CtgChooseSource {Wählen Sie das CTG-Buch (.ctg): Die Dateien .cto und .ctb müssen sich im selben Ordner befinden}
translate D CtgChooseDest {Wählen Sie, wo das OBR-Buch (.obr) gespeichert werden soll.}
translate D CtgConverting {Konvertieren}
translate D CtgConvertDone {Buch gespeichert:}

# Configure Engines dialog:
translate D EngineList {Engine konfigurieren}
translate D EngineName {Name}
translate D EngineCmd {Befehl}
translate D EngineArgs {Parameter}
translate D EngineLimits {Grenzen}
translate D EngineLimitsHint {Feld leer lassen: keine Grenze.}
translate D EngineLimitsInvalid {Die Tiefe muss 1-500 und das Zeitlimit 1-3600000 ms sein; ein leeres Feld bedeutet keine Grenze.}
translate D EngineDir {Verzeichnis}
translate D EngineElo {Elo}
translate D EngineTime {Datum}
translate D EngineNew {Neu}
translate D EngineEdit {Bearbeiten}
translate D EngineRequired {Fettgedruckte Parameter obligatorisch, andere optional}
translate D EngineNameInUse {Eine Engine namens %s existiert bereits. Diese stattdessen als %s speichern?}
translate D EngineProtocol {Kommunikationsprotokoll}
translate D EngineNotation {Notation der Züge}
translate D EngineFlipEvaluation {Bewertungsperspektive umdrehen}
translate D EngineShowLog {Kommunikationsprotokoll anzeigen}
translate D EboardGuideReplay {E-Board: geführte Wiedergabe}
translate D EboardGuideReplayTip {Sobald Sie den Zug ausgeführt haben, leuchtet das Spielbrett auf und Sie können mit dem nächsten Zug des Spiels fortfahren}
translate D EboardGuidePause {E-Board: Pause vor dem nächsten Zug (Sekunden)}
translate D EboardGuidePauseTip {Zeit zum Nachdenken, nachdem Sie einen Zug gemacht haben, bevor die Tafel den nächsten anzündet}
translate D EboardGuidePauseAnnotated {E-Board: Stoppen Sie bei kommentierten Zügen}
translate D EboardGuidePauseAnnotatedTip {Wenn ein Zug ein Kommentar- oder Anmerkungszeichen hat (!!, !, !?, ?!, ?, ??), warten Sie auf „Weiter“, bevor Sie den nächsten Zug starten}
translate D EngineNetworkd {Akzeptieren Sie Remoteverbindungen}
translate D EngineSelect {Wählen Sie die aktuelle Engine aus}
translate D EngineAddLocal {Fügen Sie eine lokale Engine hinzu}
translate D EngineAddRemote {Fügen Sie eine Remote-Engine hinzu}
translate D EngineReload {Laden Sie die aktuelle Engine neu}
translate D EngineClone {Erstellen Sie eine Kopie der aktuellen Engine}
translate D EngineDuplicate {Duplizieren}
translate D EngineDelete {Löschen Sie die aktuelle Engine}
translate D EngineOpenWindow {Öffnen Sie das Engine-Fenster}
translate D EngineShortcut {Abkürzung}
translate D EngineShortcutNone {Keiner}
translate D EngineShortcutWindow {Fenster %s (%s)}
translate D EngineShortcutKeys {Tastenkombinationen}
translate D EngineShortcutKeysHelp {Wählen Sie die Taste aus, mit der das jeweilige Enginefenster geöffnet wird. Klicken Sie auf „Ändern…“ und geben Sie dann die gewünschte Tastenkombination ein. Eine bereits verwendete Taste wird nicht akzeptiert.}
translate D EngineShortcutChange {Ändern...}
translate D EngineShortcutReset {Zurücksetzen auf F2 und F3}
translate D EngineShortcutPress {Drücken Sie die neue Tastenkombination für Engine Window %s.\nEscape bricht ab.}
translate D EngineShortcutInUse {Der Schlüssel %s wird bereits von einem anderen Befehl verwendet. Wählen Sie ein anderes.}
translate D EngineShortcutUnsafe {Wählen Sie eine Funktionstaste oder eine Tastenkombination, die Strg, Alt oder Befehl enthält.}
translate D EngineShortcutReserved {Dieser Schlüssel wird vom Betriebssystem oder durch Textbearbeitung reserviert. Wählen Sie ein anderes.}

# PGN window menus:
menuText D PgnFile "Datei" 0
menuText D PgnFileCopy "Kopiere Spiel in Zwischenablage" 0
menuText D PgnFilePrint "Drucken in Datei..." 0
menuText D PgnFileClose "PGN-Fenster schließen" 0
menuText D PgnOpt "Ausgabe" 0
menuText D PgnOptColor "Farbige Darstellung" 0
menuText D PgnOptShort "Kurzer (3-Zeilen) Vorspann (Header)" 8
menuText D PgnOptSymbols "Symbolische Darstellung" 0
menuText D PgnOptIndentC "Kommentare einrücken" 0
menuText D PgnOptIndentV "Varianten einrücken" 0
menuText D PgnOptColumn "Tabellarisch (ein Zug pro Zeile)" 0
menuText D PgnOptSpace "Leerzeichen nach Zugnummer" 0
menuText D PgnOptStripMarks "Farbfelder-/Pfeile-Zeichen entfernen" 27
menuText D PgnOptBoldMainLine "Partiezüge in Fettdruck" 0
menuText D PgnOptCenter "Aktuellen Zug zentrieren" 7
menuText D PgnColor "Farben" 0
menuText D PgnColorHeader "Vorspann..." 0
menuText D PgnColorAnno "Anmerkungen..." 0
menuText D PgnColorComments "Kommentare..." 0
menuText D PgnColorVars "Varianten..." 0
menuText D PgnColorBackground "Hintergrund..." 0
menuText D PgnColorMain "Partieverlauf..." 0
menuText D PgnColorCurrent "Hintergrund aktueller Zug..." 1
menuText D PgnHelp "Hilfe" 0
menuText D PgnHelpPgn "PGN-Hilfe" 0
menuText D PgnHelpIndex "Index" 0
translate D PgnWindowTitle {Partienotation - Partie %u}

# Notation pane (PGN window) button tooltips:
translate D TBLookupTooltip {Tablebase-Suche auf Lichess}
translate D LichessEvalTooltip {Lichess.org Bewertung für die aktuelle Stellung}
translate D LichessUploadTooltip {Partie auf Lichess.org hochladen}
translate D ChessComTooltip {Partie im Analyseforum von Chess.com öffnen}
translate D ChessDBTooltip {Aktuelle Stellung in ChessDB.cn öffnen}
translate D LichessOpenExTooltip {Lichess-Eröffnungs-Datenbank für die aktuelle Stellung}
translate D LichessMonitorTooltip {Live-Updates anhalten/fortsetzen}

# Crosstable window menus:
menuText D CrosstabFile "Datei" 0
menuText D CrosstabFileText "Ausgabe in Textdatei..." 11
menuText D CrosstabFileHtml "Ausgabe in HTML-Datei..." 11
menuText D CrosstabFileClose "Turniertabelle schließen" 0
menuText D CrosstabEdit "Bearbeiten" 0
menuText D CrosstabEditEvent "Ereignis" 0
menuText D CrosstabEditSite "Ort" 0
menuText D CrosstabEditDate "Datum" 0
menuText D CrosstabOpt "Ausgabe" 0
menuText D CrosstabOptAll "Jeder gegen jeden" 0
menuText D CrosstabOptSwiss "Schweizer System" 0
menuText D CrosstabOptKnockout "K.o.-System" 0
menuText D CrosstabOptAuto "Automatisch" 1
menuText D CrosstabOptAges "Alter in Jahren" 0
menuText D CrosstabOptNats "Nationalität" 0
menuText D CrosstabOptRatings "Elo" 0
menuText D CrosstabOptTitles "Titel" 0
menuText D CrosstabOptBreaks "Stichkampfpunkte" 10
menuText D CrosstabOptDeleted "Inklusive gelöschte Partien" 10
menuText D CrosstabOptColors "Farben (nur Schweizer System)" 0
menuText D CrosstabOptColumnNumbers "Numerierte Spalten (Nur jeder-gegen-jeden-Tabelle)" 2
menuText D CrosstabOptGroup "Punktgruppen" 5
menuText D CrosstabSort "Sortieren" 0
menuText D CrosstabSortName "Name" 0
menuText D CrosstabSortRating "Elo" 0
menuText D CrosstabSortScore "Punkte" 0
menuText D CrosstabColor "Farben" 0
menuText D CrosstabColorPlain "Text" 0
menuText D CrosstabColorHyper "Hypertext" 0
menuText D CrosstabHelp "Hilfe" 0
menuText D CrosstabHelpCross "Turniertabelle-Hilfe" 0
menuText D CrosstabHelpIndex "Index" 0
translate D SetFilter {Filter setzen}
translate D AddToFilter {Zum Filter hinzufügen}
translate D Swiss {Schweizer}
translate D Category {Kategorie}

# Opening report window menus:
menuText D OprepFile "Datei" 0
menuText D OprepFileText "Ausgabe in Textdatei..." 11
menuText D OprepFileHtml "Ausgabe in HTML-Datei..." 11
menuText D OprepFileOptions "Optionen..." 0
menuText D OprepFileClose "Berichtsfenster schließen" 0
menuText D OprepFavorites "Favoriten" 0
menuText D OprepFavoritesAdd "Bericht hinzufügen..." 8
menuText D OprepFavoritesEdit "Favoritenbericht editieren..." 0
menuText D OprepFavoritesGenerate "Berichte erzeugen..." 9
menuText D OprepHelp "Hilfe" 0
menuText D OprepHelpReport "Eröffnungsbericht-Hilfe" 0
menuText D OprepHelpIndex "Index" 0

# Header search:
translate D HeaderSearch {Partiedaten suchen}
translate D EndSideToMove {Wer ist beim Partieende am Zug?}
translate D GamesWithNoECO {Partien ohne ECO}
translate D GameLength {Partielänge}
translate D FindGamesWith {Finde Partien mit Kennzeichen}
translate D StdStart {Grundstellung}
translate D Promotions {Umwandlung}
translate D Variations {Varianten}
translate D Annotations {Anmerkungen}
translate D DeleteFlag {Löschkennzeichen}
translate D WhiteOpFlag {Eröffnung Weiß}
translate D BlackOpFlag {Eröffnung Schwarz}
translate D MiddlegameFlag {Mittelspiel}
translate D EndgameFlag {Endspiel}
translate D NoveltyFlag {Neuerung}
translate D PawnFlag {Bauernstruktur}
translate D TacticsFlag {Taktik}
translate D QsideFlag {Damenflügel}
translate D KsideFlag {Königsflügel}
translate D BrilliancyFlag {Glänzend}
translate D BlunderFlag {Grober Fehler}
translate D UserFlag {Benutzer}
translate D PgnContains {PGN enthält Text}
translate D PgnTag {Etikett}
translate D TagContains {enthält}
translate D TagValuesTip {Listen Sie alle Werte dieses Tags (z. B. alle Annotatoren) und die Anzahl der Spiele jedes einzelnen auf}
translate D TagValuesNone {Kein Spiel hat den Tag „%s“.}
translate D TagValuesTotal {%1$s Namen, %2$s Spiele}
translate D EcoCodesTotal {%1$s-Codes, %2$s-Spiele}
translate D TagValuesWritten {Mit Text}
translate D TagValuesReplaceTip {Wählen Sie einen oder mehrere Namen in der Liste aus und ersetzen Sie sie durch diesen}
translate D TagValuesConfirm {Den Tag „%1$s“ von %2$s Spielen in „%3$s“ ändern?}
translate D Variant {Variante}
translate D Annotator {Kommentator}
translate D Cmnts {Nur kommentierte Partien}

# Game list window:
translate D GlistNumber {Nummer}
translate D GlistWhite {Weiß}
translate D GlistBlack {Schwarz}
translate D GlistWElo {W-Elo}
translate D GlistBElo {S-Elo}
translate D GlistEvent {Turnier}
translate D GlistSite {Ort}
translate D GlistRound {Runde}
translate D GlistDate {Datum}
translate D GlistYear {Jahr}
translate D GlistEDate {Turnierdatum}
translate D GlistResult {Ergebnis}
translate D GlistLength {Länge}
translate D GlistCountry {Land}
translate D GlistECO {ECO}
translate D GlistOpening {Eröffnung}
translate D GlistEndMaterial {Endmaterial}
translate D GlistDeleted {Gelöscht}
translate D GlistFlags {Kennzeichen}
translate D GlistVars {Varianten}
translate D GlistComments {Kommentare}
translate D GlistAnnos {Anmerkungen}
translate D GlistStart {Stellung}
translate D GlistGameNumber {Partie Nummer}
translate D GlistAverageElo {ELO Durchschnitt}
translate D GlistRating {Wertungszahl}
translate D GlistFindText {Text finden}
translate D GlistMoveField {Züge}
translate D GlistEditField {Konfigurieren}
translate D GlistAddField {Hinzufügen}
translate D GlistDeleteField {Löschen}
translate D GlistWidth {Breite}
translate D GlistAlign {Ausrichtung}
translate D GlistAlignL {Ausrichtung: links}
translate D GlistAlignR {Ausrichtung: rechts}
translate D GlistAlignC {Ausrichtung: zentriert}
translate D GlistColor {Farbe}
translate D GlistSep {Trennlinie}
translate D GlistCurrentSep {-- Aktuell --}
translate D GlistNewSort {Neu}
translate D GlistAddToSort {Hinzufügen}

# base sorting
translate D GsortSort {Sortieren...}
translate D GsortDate {Datum}
translate D GsortYear {Jahr}
translate D GsortEvent {Event}
translate D GsortSite {Ort}
translate D GsortRound {Runde}
translate D GsortWhiteName {Name Weiß}
translate D GsortBlackName {Name Schwarz}
translate D GsortECO {ECO}
translate D GsortResult {Ergebnis}
translate D GsortMoveCount {Zahl der Züge}
translate D GsortAverageElo {Eloschnitt}
translate D GsortCountry {Land}
translate D GsortDeleted {Gelöscht}
translate D GsortEventDate {Event Datum}
translate D GsortWhiteElo {ELO Weiß}
translate D GsortBlackElo {ELO Schwarz}
translate D GsortComments {Kommentare}
translate D GsortVariations {Varianten}
translate D GsortNAGs {NAGs}
translate D GsortAscending {Aufsteigend}
translate D GsortDescending {Fallend}
translate D GsortAdd {Hinzufügen}
translate D GsortStore {Speichern}
translate D GsortLoad {Laden}

# menu shown with right mouse button down on game list.
translate D GlistRemoveSelectedFromFilter {Ausgewählte Spiele aus dem Filter entfernen}
translate D GlistExportSelected {Ausgewählte Spiele exportieren...}
translate D GlistRemoveThisGameFromFilter  {Partie aus Filter entfernen}
translate D GlistRemoveGameAndAboveFromFilter  {Partie (und alle oberhalb) aus Filter entfernen}
translate D GlistRemoveGameAndBelowFromFilter  {Partie (und alle darunter) aus Filter entfernen}
translate D GlistDeleteGame {(Ent)Loesche Partie}
translate D GlistDeleteAllGames {Lösche alle Partien im Filter} 
translate D GlistUndeleteAllGames {Alle Partien im Filter wiederherstellen}
translate D GlistMergeGameInBase {Mit Partie in anderer Datebank zusammenführen} 

# Maintenance window:
translate D DatabaseName {Datenbankname:}
translate D TypeIcon {Symbol:}
translate D NumOfGames {Partien:}
translate D NumDeletedGames {Gelöschte Partien:}
translate D NumFilterGames {Partien im Filter:}
translate D YearRange {Jahr-Spanne:}
translate D RatingRange {Elo-Spanne:}
translate D Description {Beschreibung}
translate D Flag {Kennzeichen}
translate D CustomFlags {Benutzerdefinierte Kennzeichen}
translate D DeleteCurrent {Lösche aktuelle Partie}
translate D DeleteFilter {Lösche Partien im Filter}
translate D DeleteAll {Lösche alle Partien}
translate D UndeleteCurrent {Aktuelle Partie wiederherstellen}
translate D UndeleteFilter {Partien im Filter wiederherstellen}
translate D UndeleteAll {Alle Partien wiederherstellen}
translate D DeleteTwins {Lösche Dubletten}
translate D MarkCurrent {Markiere aktuelle Partie}
translate D MarkFilter {Markiere Partien im Filter}
translate D MarkAll {Markiere alle Partien}
translate D UnmarkCurrent {Entmarkiere aktuelle Partie}
translate D UnmarkFilter {Entmarkiere Partien im Filter}
translate D UnmarkAll {Entmarkiere alle Partien}
translate D Spellchecking {Schreibkorrektur}
translate D Players {Spieler}
translate D Events {Ereignis}
translate D Sites {Ort}
translate D Rounds {Runde}
translate D DatabaseOps {Datenbankoperationen}
translate D ReclassifyGames {Partien ECO-klassifizieren}
translate D CompactDatabase {Datenbank komprimieren}
translate D SortDatabase {Datenbank sortieren}
translate D AddEloRatings {ELO-Zahlen hinzufügen}
translate D AutoloadGame {Lade automatisch Partie Nr.}
translate D StripTags {PGN-Kennungen entfernen}
translate D StripTag {Kennungen entfernen}
translate D Cleaner {Bereiniger}
translate D CleanerHelp {
Der Scid-Bereiniger wird für die aktuelle Datenbank alle Wartungsarbeiten ausführen, welche aus der unten stehenden Liste ausgewählt werden.
Aktuelle Einstellungen in den Menüs "ECO-Klassifikation" und "Dubletten löschen" werden bei Auswahl dieser Funktionen verwendet.}
translate D CleanerConfirm {
Ist der Bereiniger einmal gestartet, kann er nicht mehr unterbrochen werden!

Dies kann lange dauern, speziell bei großen Datenbanken, abhängig von den
ausgewählten Funktionen und deren Einstellungen.

Sind Sie sicher, dass Sie die ausgewählten Wartungsarbeiten starten möchten?
}
# Twinchecker
translate D TwinCheckUndelete { umdrehen; "u" beide wiederherstellen)}
translate D TwinCheckprevPair {Vorheriges Paar}
translate D TwinChecknextPair {Nächstes Paar}
translate D TwinChecker {scidCommunity: Dublettenprüfer}
translate D TwinCheckTournament {Partien im Turnier:}
translate D TwinCheckNoTwin {Keine Dublette}
translate D TwinCheckNoTwinfound {Kein Dublette für diese Partie gefunden.

Um Dubletten anzuzeigen, bitte zuerst die Funktion "Lösche Dubletten" benutzen.}
translate D TwinCheckTag {Nutze Tag...}
translate D TwinCheckFound1 {scidCommunity hat $result Dubletten gefunden}
translate D TwinCheckFound2 { und das Gelöscht-Flag gesetzt}
translate D TwinCheckNoDelete {In dieser Datenbank sind keine Partien zu löschen.}
translate D TwinCriteria1 {Ihre Auswahlkriterien der Dublettensuche haben eine hohe Wahrscheinlichkeit auch Partien mit ähnlichen Zügen als Dubletten zu erkennen.
}
translate D TwinCriteria2 {Es wird empfohlen, dass bei der Auswahl "Nein" für "gleiche Züge" die Auswahl "Ja" für Farbe, Ereignis, Ort, Runde, Jahr und Monat ausgewählt wird.

Wollen Sie fortsetzen und mit dieser Auswahl die Dubletten löschen? }
translate D TwinCriteria3 {Es wird empfohlen, dass bei der Auswahl "Ja" für mindestens 2 der Parameter "gleicher Ort", "gleiche Runde" und "gleiches Jahr" gesetzt werden.
    
Wollen Sie fortsetzen und mit dieser Auswahl die Dubletten löschen?}
translate D TwinCriteriaConfirm {scidCommunity: Bestätigen der Dublettensuchparameter}
translate D TwinChangeTag "Ändern der folgenden Partie-Tags:\n\n"
translate D AllocRatingDescription "Es werden die ELO-Werte aus der Schreibkorrekturdatei den Partien hinzugefügt, wenn der/die Spieler/in keinen aktuellen Wert in der Partie besitzt, aber in der Korrekturdatei ein Wert für den Zeitraum der Partie vorhanden ist."
translate D RatingOverride "Existierende ELO-Werte überschreiben"
translate D AddRatings "Elo-Werte hinzufügen"
translate D AddedRatings {scidCommunity hat $r Elo-Werte in $g Partien hinzugefügt.}

#Bookmark editor
translate D NewSubmenu "Neues Untermenü"

# Comment editor:
translate D AnnotationSymbols  {Kommentarzeichen:}
translate D NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate D Comment {Kommentar:}
translate D Format {Format}
translate D Bold {Deutlich}
translate D Italic {Kursiv}
translate D Underline {Unterstreichen}
translate D TextColor {Textfarbe...}
translate D CommentDefaultColor {Standard-Kommentarfarbe...}
translate D CommentFont {Schriftart...}
translate D RemoveFormatting {Formatierung entfernen}
translate D Family {Familie}
translate D Size {Größe}
translate D FontSizeWarning {Die Schriftgröße muss eine positive ganze Zahl sein.}
translate D Green {Grün}
translate D Blue {Blau}
translate D Red {Rot}
translate D Brown {Braun}
translate D CustomColor {Benutzerdefinierte Farbe...}
translate D InsertMark {Markierung einfügen}
translate D InsertMarkHelp {
Markierung einfügen/löschen: Farbe, Typ, Feld wählen.
Pfeil einfügen/löschen: Rechtsklick auf zwei Felder.
}

# Nag buttons in comment editor:
translate D GoodMove {Guter Zug}
translate D PoorMove {Schwacher Zug}
translate D ExcellentMove {Ausgezeichneter Zug}
translate D Blunder {Grober Fehler}
translate D InterestingMove {Interessanter Zug}
translate D DubiousMove {Zweifelhafter Zug}
translate D WhiteDecisiveAdvantage {Weiß hat großen Vorteil}
translate D BlackDecisiveAdvantage {Schwarz hat großen Vorteil}
translate D WhiteClearAdvantage {Weiß hat klaren Vorteil}
translate D BlackClearAdvantage {Schwarz hat klaren Vorteil}
translate D WhiteSlightAdvantage {Weiß hat leichten Vorteil}
translate D BlackSlightAdvantage {Schwarz hat leichten Vorteil}
translate D WhiteCrushing {Weiß hat erdrückenden Vorteil}
translate D BlackCrushing {Schwarz hat erdrückenden Vorteil}
translate D Equality {Gleiche Chancen}
translate D Unclear {Unklar}
translate D Diagram {Diagramm}
translate D OnlyMove {Nur bewegen}
translate D ActiveEquality {Gleiche Chancen, aktive Position}
translate D WhiteInitiative {Weiß hat die Initiative}
translate D BlackInitiative {Schwarz hat die Initiative}
translate D WhiteAttack {Weiß hat den Angriff}
translate D BlackAttack {Schwarz hat den Angriff}
translate D BetterIs {Besser ist}
translate D WorseMove {Schlimmer noch}
translate D EquivalentMove {Gleichwertiger Zug}

# Board search:
translate D BoardSearch {Brettsuche}
translate D FilterOperation {Suche im aktuellen Filter:}
translate D SearchAllOpenDatabases {Alle offenen Datenbanken}
translate D SearchAllSkipped {Die Suche wurde nach einem Fehler abgebrochen. %d offene Datenbank(en) wurden nicht durchsucht.}

# Choosing the databases a search runs on:
translate D SelectDatabases {Datenbanken}
translate D DBSelectTitle {Datenbanken zum Durchsuchen}
translate D SelectDBPreset {Voreinstellung:}
translate D DBColumnName {Name}
translate D DBColumnStatus {Status}
translate D DBColumnGames {Spiele}
translate D DBColumnMemory {Erinnerung}
translate D DBColumnFile {Datei}
translate D DBColumnFolder {Ordner}
translate D DBStatusOpen {Öffnen Sie #%s}
translate D DBStatusClosed {Nicht geöffnet}
translate D DBSelectNone {Keine Datenbank ausgewählt}
translate D DBSelectOne {%s (Datenbank %s)}
translate D DBSelectOneClosed {%s (nicht geöffnet)}
translate D DBSelectMany {%s Datenbanken – %s nicht geöffnet}
translate D DBSelectPicked {%s ausgewählt – %s nicht geöffnet}
translate D DBSelectSearchMany {Durchsuchen der Filter von %s-Datenbanken.}
translate D DBSelectFailedOpen {%s Datenbank(en) konnten nicht geöffnet werden und wurden nicht durchsucht: %s}
translate D DBSelectSets {Ansichten}
translate D DBSelectSetsHint {Eine Ansicht zeigt das Ergebnis einer Suche über mehrere Datenbanken hinweg. Suchen Sie erneut darin, um es zu verfeinern.}
translate D DBSelectSet {Sicht}
translate D DBSelectSetUse {Durchsuchen Sie diese Ansicht}
translate D DBSelectSetClose {Ansicht schließen}
translate D MergedListTitle {Zusammengeführte Spieleliste}
translate D MergedViewTitle {Anzeigen %s}
translate D MergedPrev {Vorherige Seite}
translate D MergedNext {Nächste Seite}
translate D MergedStatus {%s Datenbanken, %s Spiele; zeigt %s}
translate D Number {Nummer}
translate D MergedCopyPgn {Spiele als PGN kopieren}
translate D MergedOneList {Standardmäßig eine Liste}
translate D MergedDatabases {Datenbanken (%s)}
translate D MergedPagerAuto {Automatisch (%s Zeilen)}
translate D MergedPagerAll {Alle Spiele}
translate D MergedPagerCustom {Benutzerdefiniert… %s}
translate D MergedPagerCustomAsk {Angepasst…}
translate D MergedPagerRows {Spiele pro Seite:}
translate D MergedPagerPage {Seite %s von %s}
translate D MergedMembersTitle {Datenbanken}
translate D MergedMembersAdd {Datenbank hinzufügen…}
translate D MergedMembersRemove {Entfernen}
translate D MergedNoSet {Diese Ansicht ist nicht das Ergebnis einer Suche und verfügt daher über keine zu bearbeitenden Datenbanken.}
translate D MergedChainGone {Die Suchvorgänge, die zu dieser Ansicht geführt haben, sind nicht mehr verfügbar, sodass eine Datenbank nicht zu demselben Ergebnis führen kann.}
translate D MergedReplay {Anwenden der Suchen auf %s}
translate D MergedStaleDatabase {Eine Datenbank in dieser Liste wurde geschlossen. Suchen Sie erneut, um die Liste zu aktualisieren.}
translate D MergedFlagFailed {%s von %s Spielen konnte nicht geändert werden: %s}
translate D SearchSetName {Anzeigen %s · %s}
translate D DBPresetReplace {Es gibt eine Voreinstellung mit diesem Namen – „Speichern“ ersetzt sie.}
translate D DBPresetHint {Aus den ausgewählten Datenbanken vorausgefüllt; Bearbeiten Sie den Namen, um eine zweite Voreinstellung über denselben Datenbanken zu speichern.}
translate D DBPresetDelete {Voreinstellung „%s“ löschen?}
translate D SearchResultGone {Die Partie, aus der dieses Ergebnis stammt, ist nicht mehr in dieser Datenbank.}
translate D FilterAnd {UND\nBeschränke Filter}
translate D FilterOr {ODER\nZum Filter hinzufügen}
translate D FilterIgnore {IGNORIEREN\nFilter zurücksetzen}
translate D FilterInvert {Invertieren}
translate D SearchType {Suche nach Typ:}
translate D SearchBoardExact {Exakte Position (alle Steine auf gleichen Feldern)}
translate D SearchBoardPawns {Bauern (gleiche Figuren, alle Bauern auf gleichen Feldern)}
translate D SearchBoardFiles {Linien (gleiches Material, alle Bauern auf gleichen Linien)}
translate D SearchBoardAny {Material (gleiches Material, Bauern und Figuren beliebig)}
translate D SearchInRefDatabase { In folgender Datenbank suchen }
translate D LookInVars {Schaue in Varianten}

# Moves search:
translate D MovesSearchHint {SAN bewegt sich der Reihe nach, z.B. e4 e5 Sf3. „?“ passt zu jedem einzelnen Zug.}
translate D LastMoveIsMate {Der letzte Zug ist Matt}

# Material search:
translate D MaterialSearch {Materialsuche}
translate D Material {Material}
translate D Patterns {Muster}
translate D Zero {Null}
translate D Any {Irgendeine}
translate D CurrentBoard {Aktuelle Stellung}
translate D CommonEndings {Endspiele}
translate D CommonPatterns {Häufige Muster}
translate D MaterialDiff {Materialdifferenz}
translate D squares {Felder}
translate D SameColor {Gleichfarbige}
translate D OppColor {Ungleichfarbige}
translate D Either {Beides}
translate D MoveNumberRange {Zugnummernbereich}
translate D MatchForAtLeast {Zutreffend für mindestens}
translate D HalfMoves {Halbzüge}

# Common endings in material search:
translate D EndingPawns {Bauernendspiele}
translate D EndingRookVsPawns {Turm gegen Bauer(n)}
translate D EndingRookPawnVsRook {Turm und 1 Bauer gegen Turm}
translate D EndingRookPawnsVsRook {Turm und Bauer(n) gegen Turm}
translate D EndingRooks {Turm gegen Turm}
translate D EndingRooksPassedA {Turm gegen Turm mit Freibauer}
translate D EndingRooksDouble {Doppelturm-Endspiele}
translate D EndingBishops {Läufer gegen Läufer}
translate D EndingBishopVsKnight {Läufer gegen Springer}
translate D EndingKnights {Springer gegen Springer}
translate D EndingQueens {Dame gegen Dame} ;# *** Damenendspiele !?
translate D EndingQueenPawnVsQueen {Dame und 1 Bauer gegen Dame}
translate D BishopPairVsKnightPair {Zwei Läufer gegen zwei Springer im Mittelspiel}

# Common patterns in material search:
translate D PatternWhiteIQP {Weißer isolierter Damenbauer}
translate D PatternWhiteIQPBreakE6 {Weißer Isolani: Durchbruch d4-d5 gegen e6}
translate D PatternWhiteIQPBreakC6 {Weißer Isolani: Durchbruch d4-d5 gegen c6}
translate D PatternBlackIQP {Schwarzer isolierter Damenbauer}
translate D PatternWhiteBlackIQP {Weißer gegen schwarzer Damenbauerisolani}
translate D PatternCoupleC3D4 {Isoliertes Bauernpaar c3+d4}
translate D PatternHangingC5D5 {Hängende Bauern c5 und d5 von Schwarz}
translate D PatternMaroczy {Maroczy-Zentrum (mit Bauern auf c4 und e4)}
translate D PatternRookSacC3 {Turmopfer auf c3}
translate D PatternKc1Kg8 {0-0-0 gegen 0-0 (Kc1 gegen Kg8)}
translate D PatternKg1Kc8 {0-0 gegen 0-0-0 (Kg1 gegen Kc8)}
translate D PatternLightFian {Weißfeldrige Fianchettos (Läufer g2 gegen Läufer b7)}
translate D PatternDarkFian {Schwarzfeldrige Fianchettos (Läufer b2 gegen Läufer g7)}
translate D PatternFourFian {Beiderseitiges Doppelfianchetto (Läufer auf b2,g2,b7,g7)}

# Game saving:
translate D SaveExtraTagsHint {Zusätzliche Tags: (Beispielformat: Annotator „Anand, V“)}
translate D Today {Heute}
translate D ClassifyGame {Partie klassifizieren}

# Setup position:
translate D EmptyBoard {Brett leeren}
translate D InitialBoard {Initialisiere Brett}
translate D Chess960Position: {Chess960-Position (0-959):}
translate D SideToMove {Zugrecht}
translate D MoveNumber {Zugnummer}
translate D Castling {Rochade}
translate D EnPassantFile {EnPassant-Linie}
translate D ClearFen {FEN löschen}
translate D PasteFen {FEN einfügen}

translate D SaveAndContinue {Speichern und weiter}
translate D DiscardChangesAndContinue {Verwerfen und weiter}
translate D GoBack {Zurück}

# Replace move dialog:
translate D ReplaceMove {Zug ersetzen}
translate D AddNewVar {Neue Variante}
translate D NewMainLine {Neue Hauptvariante}
translate D ReplaceMoveMessage {Hier existiert bereits ein Zug.

Sie können diesen Zug ersetzen - unter Verlust aller nachfolgender Züge - oder mit dem Zug eine neue Variante hinzufügen.

(Sie können diese Anzeige vermeiden, indem Sie die Option "Fragen vor Ersetzen" im Menü Optionen:Züge deaktivieren)}

# Make database read-only dialog:
translate D ReadOnlyDialog {Wenn Sie diese Datenbank mit Schreibschutz
versehen, sind keine Änderungen möglich. Es können keine Partien gespeichert
oder ersetzt und keine Löschkennzeichen geändert werden. Alle Sortierungen oder
ECO-Klassifikationsergebnisse sind nur temporär.

Sie können den Schreibschutz einfach entfernen, indem Sie die Datenbank
schließen und wieder öffnen.
Wollen Sie diese Datenbank wirklich schreibschützen?}

# Clear game dialog:
translate D ClearGameDialog {Diese Partie wurde geändert.

Wollen Sie wirklich fortsetzen und die Änderungen verwerfen?
}

# Exit dialog:
translate D ExitDialog {Möchten Sie scidCommunity beenden?}
translate D ExitUnsaved {Die folgenden Datenbanken haben ungesicherte Partieänderungen. Wenn Sie jetzt beenden, gehen diese Änderungen verloren.}

# Import window:
translate D PasteCurrentGame {Aktuelle Partie einfügen}
translate D ImportHelp1 {Eingeben oder Einfügen einer Partie im PGN-Format in den oberen Rahmen.}
translate D ImportHelp2 {Hier werden Fehler beim Importieren angezeigt.}
translate D OverwriteExistingMoves {Bestehende Züge überschreiben?}

# ECO Browser:
translate D ECOAllSections {alle ECO-Gruppen}
translate D ECOSection {ECO-Gruppe}
translate D ECOSummary {Zusammenfassung für}
translate D ECOFrequency {Häufigkeit der Untercodes für}

# Opening Report:
translate D OprepReportFor {Bericht für}
translate D OprepTitle {Eröffnungsbericht}
translate D OprepReport {Bericht}
translate D OprepGenerated {Erzeugt durch}
translate D OprepStatsHist {Statistiken und Geschichte}
translate D OprepStats {Statistiken}
translate D OprepStatAll {Alle Berichtspartien}
translate D OprepStatBoth {Beide Spieler}
translate D OprepStatSince {Nach}
translate D OprepOldest {Älteste Partien}
translate D OprepNewest {Neuste Partien}
translate D OprepPopular {Popularität}
translate D OprepFreqAll {Häufigkeit in allen Jahren: }
translate D OprepFreq1   {im letzten Jahr:            }
translate D OprepFreq5   {der letzten  5 Jahre:       }
translate D OprepFreq10  {der letzten 10 Jahre:       }
translate D OprepEvery {Eine pro %u Partien}
translate D OprepUp {mehr als %u%s von allen Jahren}
translate D OprepDown {weniger als %u%s von allen Jahren}
translate D OprepSame {keine Änderung in allen Jahren}
translate D OprepMostFrequent {Häufigste Spieler}
translate D OprepMostFrequentOpponents {Häufigste Gegner}
translate D OprepRatingsPerf {ELO und Performance}
translate D OprepAvgPerf {Durchschnitts-ELO und Performance}
translate D OprepWRating {ELO Weiß}
translate D OprepBRating {ELO Schwarz}
translate D OprepWPerf {Performance Weiß}
translate D OprepBPerf {Performance Schwarz}
translate D OprepHighRating {Spiele mit höchstem ELO-Durchschnitt}
translate D OprepTrends {Ergebnistrend}
translate D OprepResults {Ergebnis nach Längen und Häufigkeiten}
translate D OprepLength {Partielänge}
translate D OprepFrequency {Häufigkeit}
translate D OprepWWins {Weißsiege:    }
translate D OprepBWins {Schwarzsiege: }
translate D OprepDraws {Remis:        }
translate D OprepWholeDB {ganze Datenbank}
translate D OprepShortest {Kürzester Sieg}
translate D OprepMovesThemes {Züge und Themen}
translate D OprepMoveOrders {Zugfolgen zum Erreichen\nder Berichtsposition}
translate D OprepMoveOrdersOne \
  {Es gab nur eine Zugfolge zur erreichten Position:}
translate D OprepMoveOrdersAll \
  {Es gab %u Zugfolgen zur erreichten Position:}
translate D OprepMoveOrdersMany \
  {Es gab  %u Zugfolgen zur erreichten Position. Die ersten %u sind:}
translate D OprepMovesFrom {Züge ab der Berichtsposition}
translate D OprepMostFrequentEcoCodes {Häufigste ECO-Codes}
translate D OprepThemes {Themen}
translate D OprepThemeDescription {Häufigkeit der Themen in den ersten %u Zügen jeder Partie}
translate D OprepThemeSameCastling {Gleichseitige Rochaden}
translate D OprepThemeOppCastling {Verschiedenseitige Rochaden}
translate D OprepThemeNoCastling {Beide Seiten unrochiert}
translate D OprepThemeKPawnStorm {Bauernsturm auf König}
translate D OprepThemeQueenswap {Damen getauscht}
translate D OprepThemeWIQP {Weißer isolierter Damenbauer}
translate D OprepThemeBIQP {Schwarzer isolierter Damenbauer}
translate D OprepThemeWP567 {Weißer Bauer auf Reihe 5/6/7}
translate D OprepThemeBP234 {Schwarzer Bauer auf Reihe 2/3/4}
translate D OprepThemeOpenCDE {Offene c/d/e-Linie}
translate D OprepTheme1BishopPair {Eine Seite hat Läuferpaar}
translate D OprepEndgames {Endspiele}
translate D OprepReportGames {Berichtspartien}
translate D OprepAllGames {Alle Partien}
translate D OprepEndClass {Materialklassifikation von Endspielstellungen}
translate D OprepTheoryTable {Theorietabelle}
translate D OprepTableComment {Erzeugt aus %u Partien mit höchster ELO-Zahl.}
translate D OprepExtraMoves {Zusätzliche Züge in der Theorietabelle}
translate D OprepMaxGames {Maximale Partien in der Theorietabelle}
translate D OprepMergeMoves {Bewegungslimit für zusammengeführte Spiele}
translate D OprepMergeUnique {Führen Sie nur einzigartige Spiele zusammen}
translate D OprepViewHTML {Zeige HTML}

# Player Report:
translate D PReportTitle {Spielerbericht}
translate D PReportColorWhite {mit den weißen Steinen}
translate D PReportColorBlack {mit den schwarzen Steinen}
translate D PReportMoves {nach %s}
translate D PReportOpenings {Eröffnungen}
translate D PReportClipbase {Leere Zwischenablage und kopiere gefundene Spiele}

# Piece Tracker window:
translate D TrackerSelectSingle {Linke Maustaste wählt diese Figur.}
translate D TrackerSelectPair \
  {Linke Maustaste wählt diese Figur; rechte Maustaste wählt das Figurenpaar.}
translate D TrackerSelectPawn \
  {Linke Maustaste wählt diesen Bauern; rechte Maustaste wählt alle 8 Bauern.}
translate D TrackerStat {Statistik}
translate D TrackerGames {% der Partien mit Zug auf das Feld}
translate D TrackerTime {% der Zeit auf jedem Feld}
translate D TrackerMoves {Züge}
translate D TrackerMovesStart \
  {Zugnummer, ab der die Verteilungsberechnung beginnen soll.}
translate D TrackerMovesStop \
  {Zugnummer, wo die Verteilungsberechnung enden soll.}

# Game selection dialogs:
translate D SelectAllGames {Alle Partien in der Datenbank}
translate D SelectFilterGames {Nur Partien im Filter}
translate D SelectTournamentGames {Nur Partien des aktuellen Turniers}
translate D SelectOlderGames {Nur ältere Partien}

# Delete Twins window:
translate D TwinsNote {Damit zwei Spiele Dubletten sind, müssen diese mindestens die beiden selben Spieler haben und die folgenden Kriterien, die Sie auswählen können, erfüllen. Wenn zwei Dubletten gefunden werden, so wird die kürzere der beiden Spiele gelöscht. Tip: am besten führt man erst eine Schreibkorrektur durch, da dadurch das Finden von Dubletten verbessert wird.}
translate D TwinsCriteria {Kriterium: Dubletten müssen haben ...}
translate D TwinsWhich {Überprüfe Partien}
translate D TwinsColors {gleiche Spielerfarbe}
translate D TwinsEvent {gleiches Ereignis}
translate D TwinsSite {gleichen Ort}
translate D TwinsRound {gleiche Runde}
translate D TwinsYear {gleiches Jahr}
translate D TwinsMonth {gleichen Monat}
translate D TwinsDay {gleichen Tag}
translate D TwinsResult {gleiches Ergebnis}
translate D TwinsECO {gleichen ECO-Code}
translate D TwinsMoves {gleiche Züge}
translate D TwinsPlayers {Vergleiche Spielernamen}
translate D TwinsPlayersExact {Exakte Treffer}
translate D TwinsPlayersPrefix {Nur erste 4 Buchstaben}
translate D TwinsWhen {Beim Löschen der Dubletten}
translate D TwinsSkipShort {Partien unter 5 Zügen ignorieren}
translate D TwinsUndelete {Zuerst alle Partien entlöschen}
translate D TwinsSetFilter {Filter auf Dubletten setzen}
translate D TwinsComments {Spiele mit Kommentar immer behalten}
translate D TwinsVars {Spiele mit Varianten immer behalten}
translate D TwinsDeleteWhich {Lösche Partie}
translate D TwinsDeleteShorter {Kürzere Partie}
translate D TwinsDeleteOlder {Kleinere Partienummer}
translate D TwinsDeleteNewer {Größere Partienummer}
translate D TwinsDelete {Lösche Spiele}

# Name editor window:
translate D NameEditType {Namen ändern von}
translate D NameEditSelect {Welche Spiele sollen geändert werden?}
translate D NameEditReplace {Ersetze}
translate D NameEditWith {durch}
translate D NameEditMatches {Vorschlag mit Strg+1 - Strg+9 auswählen}
translate D NameEditWildcard {Platzhalter für Namen: * = beliebige Zeichen (1* = beginnt mit 1, *Whelan = endet mit Whelan)}

# Check games window:
translate D CheckGames {Konsistenzprüfung}
translate D CheckGamesWhich {Konsistenzprüfung}
translate D CheckAll {Alle Partien}
translate D CheckSelectFilterGames {Partien im Filter}

# Classify window:
translate D Classify {Klassifiziere}
translate D ClassifyWhich {Partien ECO-klassifizieren}
translate D ClassifyAll {Alle Spiele (überschreibe alte ECO-Codes)}
translate D ClassifyYear {Alle Spiele  aus dem letzten Jahr}
translate D ClassifyMonth {Alle Spiele aus dem letzten Monat}
translate D ClassifyNew {Nur Spiele ohne ECO-Code}
translate D ClassifyCodes {ECO-Codes verwenden}
translate D ClassifyBasic {Standard Codes ("B12", ...)}
translate D ClassifyExtended {mit Scid-Erweiterung ("B12j", ...)}
translate D ClassifyResult {ECO-Klassifizierung abgeschlossen: $result-Spiel(e) aktualisiert.}

# Compaction:
translate D NameFile {Namendatenbank}
translate D GameFile {Partiendatenbank}
translate D Names {Namen}
translate D Unused {Unbenutzt}
translate D SizeKb {Größe (kB)}
translate D CurrentState {Momentaner Stand}
translate D AfterCompaction {nach Kompression}
translate D CompactNames {Komprimiere Namen}
translate D CompactGames {Komprimiere Partien}
translate D NoUnusedNames "Es gibt keine unbenutzen Namen, die Namensdatei ist vollständig komprimiert."
translate D NoUnusedGames "Die Partiedatei ist vollständig komprimiert."
translate D GameFileCompacted {Die Partiedatei der Datenbank wurde komprimiert.}

# Sorting:
translate D SortCriteria {Kriterium}
translate D AddCriteria {Füge Sortierkriterium hinzu}
translate D CommonSorts {Übliche Sortierkriterien}
translate D Sort {Sortiere}

# Exporting:
translate D AddToExistingFile {Anhängen an eine bestehende Datei}
translate D ExportComments {Kommentare exportieren}
translate D ExportVariations {Varianten exportieren}
translate D IndentComments {Kommentare einrücken}
translate D IndentVariations {Varianten einrücken}
translate D ExportColumnStyle {Tabellarisch: ein Zug pro Zeile}
translate D ExportSymbolStyle {Symbolische Notation }
translate D ExportStripMarks \
  {Felder-/Pfeilemarkierzeichen\naus den Kommentaren entfernen}
translate D OptionsExportEol {Zeilenenden:}
translate D OptionsExportEolNative {Nativ}
translate D OptionsPGNExport {PGN-Export}
translate D OptionsTagOrderIntro {Reihenfolge der verbleibenden PGN-Tags beim Schreiben eines Spiels. Der Seven Tag Roster wird gemäß dem PGN-Standard immer zuerst geschrieben.}
translate D OptionsTagOrderStr {Sieben-Tag-Liste (fest): Ereignis, Ort, Datum, Runde, Weiß, Schwarz, Ergebnis}
translate D OptionsTagOrderWhite {Weiße Bewertung}
translate D OptionsTagOrderBlack {Schwarze Bewertung}
translate D OptionsTagOrderOthers {Andere Tags}
translate D OptionsTagOrderSort {Andere Tags alphabetisch sortieren (ansonsten ursprüngliche Reihenfolge)}
translate D Up {Hoch}
translate D Down {Runter}

# Goto game/move dialogs:
translate D LoadGameNumber {Geben Sie die zu ladende Spielnr. ein:}
translate D GotoMoveNumber {Gehe zu Zugnr.:}

# Copy games dialog:
translate D CopyAllGames {Kopiere alle Spiele nach}
translate D CopyGames {Kopiere Spiele}
translate D CopyConfirm {
 Möchten sie wirklich die [::utils::thousands $nGamesToCopy]
 Spiele aus dem Filter
 in der Datenbank "$fromName"
 in die Datenbank "$targetName"
 kopieren?
}
translate D CopyErr {Kann Spiele nicht kopieren}
translate D CopyErrSource {Die Quelldatenbank}
translate D CopyErrTarget {Die Zieldatenbank}
translate D CopyErrNoGames {hat keine Spiele im Filter}
translate D CopyErrReadOnly {ist schreibgeschützt}
translate D CopyErrNotOpen {ist nicht geöffnet}

# Colors:
translate D LightSquares {Helle Felder}
translate D DarkSquares {Dunkle Felder}
translate D PickColorFromScreen {Wählen Sie eine Farbe vom Bildschirm aus}
translate D SaveCurrentColors {Aktuelle Farben speichern}
translate D SaveCurrentColorsHint {Fügen Sie die aktuellen Platinenfarben zur Voreinstellungsliste hinzu}
translate D RemoveSavedColor {Entfernen Sie diese gespeicherte Farbvoreinstellung}
translate D ColorPresetExists {Diese Farben sind bereits als Voreinstellung %d gespeichert}
translate D SelectedSquares {Ausgewählte Felder}
translate D SuggestedSquares {Zugvorschlagsfelder}
translate D WhitePieces {Weiße Steine}
translate D BlackPieces {Schwarze Steine}
translate D WhiteBorder {Weiße Umrandung}
translate D BlackBorder {Schwarze Umrandung}

# Novelty window:
translate D FindNovelty {Finde Neuerung}
translate D Novelty {Neuerung}
translate D NoveltyInterrupt {Neuerungensuche abgebrochen}
translate D NoveltyNone {In dieser Partie wurde keine Neuerung gefunden}
translate D NoveltyHelp {scidCommunity wird den ersten Zug aus der aktuellen Partie finden, welcher zu einer Position führt, die nicht in der gewählten Datenbank oder in dem ECO-Eröffnungsbuch enthalten ist.}

# Sounds configuration:
translate D SoundsFolder {Verzeichnis für Sprachausgabedateien}
translate D SoundsFolderHelp {Das Verzeichnis sollte enthalten: King.wav, a.wav, 1.wav etc.}
translate D SoundsTheme {Soundthema}
translate D SoundsThemeDefault {Standard (Scid)}
translate D SoundsThemeHelp {Bewegungs-/Ereignisgeräusche stammen aus dem ausgewählten Thema. Um ein benutzerdefiniertes Thema hinzuzufügen, kopieren Sie einen Ordner mit Ihren eigenen Sounds in das Themenverzeichnis.}
translate D SoundsAnnounceOptions {Optionen für Zugankündigung}
translate D SoundsAnnounceNew {Kündige neue Züge an, wenn sie ausgeführt werden}
translate D SoundsMoveSoundOnly {Nur Ton bewegen (Ansagen deaktivieren)}
translate D SoundsAnnounceForward {Künde Zug an beim Vorwärtspielen}
translate D SoundsAnnounceBack {Kündige Zug an beim Zurückgehen}
translate D SoundsAnnotationCues {Akustische Hinweise für Anmerkungen (!!, !, !?, ?!, ?, ??) und Kommentare im weiteren Verlauf}
translate D SoundsSoundDisabled {scidCommunity hat das Snack Audio Paket beim Start nicht gefunden.\nTon ist abgeschaltet.}

# Upgrading databases:
translate D Upgrading {Upgrading}
translate D ConfirmOpenNew {
Dies ist eine Datenbank im alten (Scid 3.x) Format, die nicht in Scid 4.x
geöffnet werden kann. Aber eine Version im neuen Format wurde schon erstellt.

Wollen Sie die Version der Datenbank im neuen Format öffnen?
}
translate D ConfirmUpgrade {
Dies ist eine Datenbank im alten (Scid 3.x) Format. Vor der Verwendung in
Scid 4 muß eine Version im neuen Format der Datenbank erstellt werden.

Beim Erstellen der neuen Version der Datenbank bleiben die Dateien der alten Version erhalten.

Dieser Vorgang kann eine Zeitlang dauern, muß aber nur einmal durchgeführt
werden. Sie können jederzeit abbrechen, wenn es Ihnen zu lange dauert.

Soll das Erstellen der Datenbank im neuen Format jetzt durchgeführt werden?
}

# Recent files options:
translate D RecentFilesMenu {Anzahl letzter Dateien im Dateimenü}
translate D RecentFilesExtra {Anzahl letzter Dateien im Untermenü}

# My Player Names options:
translate D MyPlayerNamesDescription {Geben Sie unten eine Liste der bevorzugten Spielernamen ein, ein Name pro Zeile. Platzhalterzeichen (z.B. "?" für ein beliebiges einzelnes Zeichen, "*" für jede beliebige Folge von Zeichen) sind erlaubt.
Jedesmal, wenn ein Spiel mit einem aufgelisteten Spielernamen geladen wird, wird das Schachbrett im Hauptfenster erforderlichenfalls gedreht, um das Spiel aus der Sicht des betreffenden Spielers zu zeigen.
}

# Computer Tournament:
translate D configComp {Turnier konfigurieren}
translate D Tournament {Turnier}
translate D Available {Verfügbar}
translate D Selected {Ausgewählt}
translate D RoundRobin {Round Robin}
translate D Gauntlet {Stulpe}
translate D CompGameNext {Nächstes Spiel:}
translate D TimeperGame {Zeit pro
Spiel}
translate D TimeperMove {Zeit pro Zug}
translate D compStoreTime {Lagerzeit:}
translate D Clock {Uhr}
translate D compConcurrent {Gleichzeitige Spiele:}
translate D compShowBoards {Bretter anzeigen}
translate D compCarousel {Karussellsystem}
translate D compSaveEval {Auswertung speichern}
translate D compCanceledGames {Abgebrochene oder abgelaufene Spiele:}
translate D Replay {Wiederholung}
translate D compStart {Start}
translate D compSave {Speichern Sie nach jedem Spiel}
translate D compStop {Stoppen Sie nach dem Ende des Vorgangs. Spiel}
translate D compRunning {Turnier läuft}
translate D Restart {Neustart}
translate D compFinished {Turnier beendet}
translate D compStopped {Das Turnier wurde gestoppt}
translate D compForceDraw {Remis erzwingen}
translate D compForceResign {Aufgeben erzwingen}
translate D compAfterMove {Nach Zug:}
translate D compNumMoves {Anzahl Züge:}
translate D compScoreLess {Ergebnis <:}
translate D compScoreGreater {Ergebnis >:}
translate D compRepeatReverse {Wiederholen mit vertauschten Farben}

#Coach
translate D showblunderexists {Enginefehler anzeigen}
translate D showblundervalue {Fehlerbewertung anzeigen}
translate D showscore {Bewertung anzeigen}
translate D coachgame {Coach Partie}
translate D white {Weiß}
translate D black {Schwarz}
translate D both {beide}
translate D configurePlayEngine {Spielen gegen Engine}
translate D UseChessClock {Mit Schachuhr spielen}
translate D Play {Spielen}
translate D Noblunder {Kein Fehler}
translate D blunder {Fehler}
translate D Noinfo {-- Keine Info --}
translate D moveblunderthreshold {fehlerhafter Zug, wenn Verlust größer als}
translate D limitanalysis {Analysezeit der Engine begrenzen}
translate D seconds {Sekunden}
translate D Abort {Abbrechen}
translate D Resume {Fortfahren}
translate D OutOfOpening {Ende der Eröffnung}
translate D NotFollowedLine {You did not follow the line}
translate D DoYouWantContinue {Möchten sie fortfahren?}
translate D CoachIsWatching {Coach schaut zu}
translate D Ponder {Berechnen im Hintergrund}
translate D LimitELO {Stärke begrenzen (ELO)}
translate D DubiousMovePlayedTakeBack {Zweifelhafter Zug gespielt, wollen Sie ihn zurücknehmen?}
translate D WeakMovePlayedTakeBack {Dies ist kein guter Zug, wollen Sie ihn zurücknehmen?}
translate D BadMovePlayedTakeBack {Dies ist ein schlechter Zug, wollen Sie ihn zurücknehmen?}
translate D Iresign {Ich gebe auf}
translate D ResultSaved {Ergebnis gespeichert}
translate D yourmoveisnotgood {Ihr Zug ist nicht gut}
translate D EndOfVar {Variantenende}
translate D Openingtrainer {Eröffnungstrainer}
translate D DisplayCM {Kandidatenzüge anzeigen}
translate D DisplayCMValue {Wert der Kandidatenzüge anzeigen}
translate D DisplayOpeningStats {Statistik anzeigen}
translate D ShowReport {Bericht anzeigen}
translate D NumberOfGoodMovesPlayed {gute Züge gespielt}
translate D NumberOfDubiousMovesPlayed {zweischneidige Züge gespielt}
translate D NumberOfMovesPlayedNotInRepertoire {Züge außerhalb des Repertoirs gespielt}
translate D NumberOfTimesPositionEncountered {Wiederholungen der Position}
translate D PlayerBestMove  {Nur beste Züge erlauben}
translate D OpponentBestMove {Gegner spielt besten Zug}
translate D OnlyFlaggedLines {Nur markierte Linien}
translate D resetStats {Statistik zurücksetzen}
translate D Repertoiretrainingconfiguration {Konfiguration Trainingsrepertoire}
translate D Loadingrepertoire {Lade Repertoire}
translate D Movesloaded {Züge geladen}
translate D Repertoirenotfound {Repertoire nicht gefunden}
translate D Openfirstrepertoirewithtype {Zuerst eine Eröffnungsdatenbank mit entsprechendem Type/Icon öffnen.}
translate D Movenotinrepertoire {Zug nicht im Repertoire}
translate D PositionsInRepertoire {Positionen im Repertoire}
translate D PositionsNotPlayed {nicht gespielte Positionen}
translate D PositionsPlayed {gespielte Positionen}
translate D Success {Erfolgreich}
translate D DubiousMoves {Zweifelhafte Züge}
translate D OutOfRepertoire {Nicht im Repertoire}
translate D ConfigureTactics {Taktik konfigurieren}
translate D ResetScores {"Gelöst" zurücksetzten}
translate D LoadingBase {Lade Datenbank}
translate D Tactics {Taktik}
translate D ShowSolution {Lösung zeigen}
translate D NextExercise {Nächste Aufgabe}
translate D PrevExercise {Vorherige Aufgabe}
translate D StopTraining {Training beenden}
translate D Next {Nächste}
translate D ResettingScore {"Gelöst" zurücksetzen}
translate D LoadingGame {Lade Partie}
translate D MateFound {Matt gefunden}
translate D BestSolutionNotFound {Beste Lösung NICHT gefunden!}
translate D MateNotFound {Matt nicht gefunden}
translate D ShorterMateExists {Kürzeres Matt existiert}
translate D ScorePlayed {Bewertung gepielt}
translate D Expected {erwarted}
translate D ChooseTrainingBase {Trainingsdatenbank auswählen}
translate D Thinking {Denke...}
translate D AnalyzeDone {Analyse beendet}
translate D WinWonGame {Gewinne gewonnene Partie}
translate D TacticsEngineStartFail {Die Taktik-Engine konnte nicht gestartet werden: %s}
translate D TacticsEngineGone {Die Taktik-Engine wurde beendet: %s}
translate D TacticsNoAssessment {Die Engine hat für diese Stellung keine Bewertung geliefert}
translate D Lines {Variantenzahl}
translate D ConfigureUCIengine {UCI Engine konfigurieren}
translate D SpecificOpening {Ausgewählte Eröffnung}
translate D StartNewGame {Neue Partie}
translate D Opening {Eröffnung}
translate D StartFromCurrentPosition {Von aktueller Position starten}
translate D ShowDigitalClock {Digitaluhr anzeigen}
translate D ClockFromGame {Mit der in der Partie gespeicherten Zeit starten}
translate D ClocksContinued {Uhr aus der Partie übernehmen}
translate D ClocksRestarted {Uhren zurücksetzen}
translate D FixedDepth {Feste Tiefe}
translate D Nodes {Knoten} 
translate D Depth {Tiefe}
translate D Time {Zeit} 
translate D SecondsPerMove {Sekunden pro Zug}
translate D Engine {Engine}
translate D TimeMode {Zeitmodus}
translate D TimeBonus {Zeit+\nBonus}
translate D TimeMin {min}
translate D TimeSec {s}
translate D AllExercisesDone {Alle Übungen gemacht}
translate D FindOpeningErrors {Eröffnungsfehler finden}
translate D MarkTacticalExercises {Taktische Übungen markieren}
translate D UseBook {Buch benutzen}
translate D MultiPV {Multivariantenmodus}
translate D Hash {Hash Speicher}
translate D OwnBook {Engine Buch verwenden}
translate D BookFile {Eröffnungsbuch}
translate D AddScoreToShortAnnotations {Bewertung hinzufügen}
translate D AddScoreToAllMoves {Alle Züge bewerten}
translate D Export {Export}
translate D BookPartiallyLoaded {Buch teilweise geladen}
# Opening names used in tacgame.tcl
translate D Reti {Reti}
translate D English {Englische Eröffnung}
translate D d4Nf6Miscellaneous {1.d4 Nf6 Verschiedene}
translate D Trompowsky {Trompowsky}
translate D Budapest {Budapest}
translate D OldIndian {Altindische Verteidigung}
translate D BenkoGambit {Benko Gambit}
translate D ModernBenoni {Moderne/Benoni-Verteidigung}
translate D DutchDefence {Holländische Verteidigung}
translate D Scandinavian {Skandinavische Verteidigung}
translate D AlekhineDefence {Aljechin Verteidigung}
translate D Pirc {Pirc-Verteidigung}
translate D CaroKann {Caro-Kann}
translate D CaroKannAdvance {Caro-Kann Vorstoßvariante}
translate D Sicilian {Sizilianisch}
translate D SicilianAlapin {Sizilianisch, Alapin Variante}
translate D SicilianClosed {Geschlossene Sizilianische Verteidigung}
translate D SicilianRauzer {Sizilianisch, Rauzer Angriff}
translate D SicilianDragon {Sizilianisch, Drachenvariante}
translate D SicilianScheveningen {Sizilianisch, Scheveningen}
translate D SicilianNajdorf {Sizilianisch, Najdorf}
translate D OpenGame {Offene Spiele}
translate D Vienna {Wiener Verteidigung}
translate D KingsGambit {Königsgambit}
translate D RussianGame {Russische Verteidigung}
translate D ItalianTwoKnights {Italienische Eröffnung}
translate D Spanish {Spanisch Partie}
translate D SpanishExchange {Spanisch, Abtauschvariante}
translate D SpanishOpen {Spanisch, offene Systeme}
translate D SpanishClosed {Spanisch, geschlossene Systeme}
translate D FrenchDefence {Französische Verteidigung}
translate D FrenchAdvance {Französisch, Vorstoßvariante}
translate D FrenchTarrasch {Französisch, Tarrasch}
translate D FrenchWinawer {Französisch, Winawer}
translate D FrenchExchange {Französisch, Abtauschvariante}
translate D QueensPawn {Damenbauernspiel}
translate D Slav {Slavisch}
translate D QGA {Angenommenes Damengambit}
translate D QGD {Abgelehntes Damengambit}
translate D QGDExchange {Abgelehntes Damengambit, Abtauschvariante}
translate D SemiSlav {Semi-Slawisch}
translate D QGDwithBg5 {Abgelehntes Damengambit mit Lg5}
translate D QGDOrthodox {Abgelehntes Damengambit, Orthodoxe Variante}
translate D Grunfeld {Grünfeld-Verteidigung}
translate D GrunfeldExchange {Grünfeld, Abtauschvariante}
translate D GrunfeldRussian {Grünfeld-Verteidigung, Russische Variante}
translate D Catalan {Katalanische Verteidigung}
translate D CatalanOpen {Katalanisch, offen}
translate D CatalanClosed {Katalanisch, geschlossen}
translate D QueensIndian {Dameninsche Verteidigung}
translate D NimzoIndian {Nimzoindische Verteidigung}
translate D NimzoIndianClassical {Nimzoindisch, Klassische Variante}
translate D NimzoIndianRubinstein {Nimzoinsisch, Rubinstein}
translate D KingsIndian {Königsindische Verteidigung}
translate D KingsIndianSamisch {Königsindisch, Sämisch}
translate D KingsIndianMainLine {Königsindisch, Hauptvariante}

# FICS
translate D ConfigureFics {FICS Konfigurieren}
translate D FICSGuest {Gastlogin}
translate D FICSServerPort {Serverport}
translate D FICSServerAddress {IP Adresse}
translate D FICSRefresh {Aktualisieren}
translate D FICSTimesealPort {Timeseal Port}
translate D FICSSilence {Konsolenfilter}
translate D FICSOffers {Herausforderungen}
translate D FICSConsole {Konsole}
translate D FICSGames {laufende Partien}
translate D FICSUnobserve {Beobachtung abbrechen}
translate D FICSProfile {Eigenes Profil ausgeben}
translate D FICSRelayedGames {Übertragene Partien}
translate D FICSFindOpponent {Gegner suchen}
translate D FICSTakeback {Zurücknehmen}
translate D FICSTakeback2 {2 zurücknehmen}
translate D FICSInitTime {Zeit (min)}
translate D FICSIncrement {Inkrement (s)}
translate D FICSRatedGame {Wertungspartie}
translate D FICSAutoColour {automatisch}
translate D FICSManualConfirm {manuell bestätigen}
translate D FICSFilterFormula {Filterformel anwenden}
translate D FICSIssueSeek {Partie anbieten}
translate D FICSChallenge {Herausfordern}
translate D FICSAccept {Nehmen Sie an?}
translate D FICSDecline {Ablehnen}
translate D FICSColour {Farbe auswählen}
translate D FICSSend {senden}
translate D FICSConnect {Verbinden}
translate D FICSdefaultuservars {Standardvariablen verwenden}
translate D FICSObserveconfirm {Bestätige Beobachtung der Partie}
translate D FICSpremove {Premoves aktivieren}
translate D FICSObserve {Beobachten}
translate D FICSRatedGames {Bewertete Partien}
translate D FICSUnratedGames {Unbewertete Partien}
translate D FICSRated {Bewertet}
translate D FICSUnrated {Unbewertet}
translate D FICSRegisteredPlayer {Nur registrierte Spieler}
translate D FICSFreePlayer {Nur freie Spieler}
translate D FICSNetError {Netzwerkfehler\nKeine Verbindung zu }
translate D OptionsFICS {FICS}
translate D FICSTerminalColor {Hintergrundfarbe}
translate D FICSTextColor {Textfarbe}

# Game review

# Correspondence Chess Dialogs:
translate D CCDlgCGeneraloptions {Allgemeine Einstellungen}
translate D CCDlgLoginName  {Login Name:}
translate D CCDlgPassword   {Passwort:}
translate D CCDlgShowPassword {Passwort anzeigen}

# Rotate the board (board context menu)
translate D IERotate  {Brett drehen}

translate D Board {Brett}
translate D showGameInfo {Partieinformation anzeigen}
translate D autoResizeBoard {Brettgröße automatisch berechnen}
translate D DockTop {Nach oben}
translate D DockBottom {Nach unten}
translate D DockLeft {Nach links}
translate D DockRight {Nach rechts}
translate D Undock {Fenster lösen}
translate D Dock {Andocken}

# Switcher window
translate D AboutDatabase {Über diese Datenbank}
translate D ChangeIcon {Datenbank Icon ändern...}
translate D NewGameListWindow {Neue Partieliste}
translate D LoadatStartup {Beim Starten laden}

# Gamelist window
translate D ShowHideDB {Datenbank anzeigen/verbergen}
translate D ChangeFilter {Filter ändern}
translate D ChangeLayout {Sortierkriterien und Spaltenlayout laden/speichern/ändern }
translate D ShowHideStatistic {Statistik anzeigen/verbergen}
translate D BoardFilter {Nur Partien, die gleich der aktuellen Brettstellung sind, anzeigen}
translate D CopyGameTo {Kopiere Partie nach}
translate D FindBar {Suchleiste}
translate D FindCurrentGame {Aktuelle Partie finden}
translate D DeleteGame {Partie löschen}
translate D UndeleteGame {Partie wiederherstellen}
translate D ResetSort {Sortierung zurücksetzten}
translate D LayoutExists {Layout „%s“ existiert bereits.}
translate D ConfirmDeleteLayout {Sind Sie sicher, dass Sie das Layout „%s“ löschen möchten?}
translate D NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate D ConfirmStripGames {Anmerkungen von %d ausgewählten Spielen entfernen?}

translate D ConvertNullMove {Null-Züge in Kommentare umwandeln}
translate D ExportNagComments {Schreibe Symbole, die Lichess ignoriert (besserer Zug, schlechterer Zug...) als Kommentare}
translate D SetupBoard {Stellung eingeben}
translate D Rotate {Drehen}
translate D SwitchColors {Farbe wechseln}
translate D FlipBoard {Brett drehen}
translate D Board3D {3D-Brett}
translate D Board3DReset {Zurücksetzen}
translate D Board3DResetTip {Kamera auf Standardansicht zurücksetzen}
translate D Board3DZoomIn {Vergrößern}
translate D Board3DZoomOut {Herauszoomen}
translate D Board3DDragToRotate {Zum Drehen ziehen}
translate D Board3DScrollToZoom {Zum Zoomen scrollen}
translate D ImportPGN {Importiere PGN Partieen}
translate D ImportingFiles {Importiere PGN Dateien nach}
translate D ImportingFrom {Importiere von}
translate D ImportingIn {Importiere Partien nach}
translate D ChessBaseDatabases {ChessBase-Datenbanken}
translate D ExportToChessBase {Export nach ChessBase}
translate D ChessBaseExportNote {Erstellt eine ChessBase-Datenbank im 2CBH-Format, die in ChessBase 17 (2022) und höher geöffnet wird.}
translate D ExportingTo {Exportieren nach}
translate D Exported {Exportiert}
translate D ExportLeftOut {Wenn sie weggelassen werden, kann ChessBase sie nicht speichern: %d Tags, %d zusätzliche NAGs, %d Quadrate oder Pfeile, die nicht grün, gelb oder rot sind.}
translate D ImportExportFolderTitle {Datenbanken importieren oder exportieren}
translate D SourceFolder {Quellordner:}
translate D DestinationFolder {Zielordner:}
translate D KeepFolderStructure {Behalten Sie die Ordnerstruktur bei}
translate D KeepFolderStructureHelp {Jeder Unterordner der Quelle erhält denselben Unterordner im Ziel.}
translate D AllInOneFolder {Alles in einem Ordner}
translate D AllInOneFolderHelp {Jede Datenbank wird direkt in den Zielordner verschoben. Wiederholte Namen erhalten _2, _3...}
translate D ConvertFolderNote {Jede .pgn-, .2cbh- und .cbh-Datei, einschließlich Unterordnern, wird zu einer neuen Scid-Datenbank (.si5). Datenbanken, die sich bereits im Ziel befinden, bleiben unverändert.}
translate D FolderImport {Import: PGN- und ChessBase-Dateien werden zu Scid-Datenbanken}
translate D FolderExport {Export: Scid-Datenbanken werden zu ChessBase-Datenbanken (2CBH)}
translate D ExportFolderNote {Jede Scid-Datenbank (.si5), inklusive Unterordner, wird zu einer neuen ChessBase-Datenbank (.2cbh). Datenbanken, die sich bereits im Ziel befinden, bleiben davon unverändert.}
translate D Convert {Konvertieren}
translate D ChooseBothFolders {Wählen Sie einen vorhandenen Quellordner und einen vorhandenen Zielordner.}
translate D AlreadyExistsSkipped {übersprungen, existiert bereits}
translate D CannotRemoveFile {Eine teilweise Datenbankdatei konnte nicht entfernt werden:}
translate D ConvertFolderDone {Datenbanken erstellt: %d, übersprungen: %d, fehlgeschlagen: %d.}
translate D PgnAndChessBase {PGN- und ChessBase-Dateien}
translate D ImportErrorsWarnings {Fehler/Warnungen:}
translate D NoImportErrorsWarnings {ohne Fehler oder Warnungen.}
translate D UseLastTag {Letzte Tags\nverwenden}
translate D Random {Zufällig}
translate D BackToMainline {Zurück zur Hauptvariante}
translate D LeaveVariant {Variante verlassen}
translate D Autoplay {Vorspielen}
translate D ShowHideCoords {Beschriftung ein/aus}
translate D ShowHideEvalBar {Bewertungsleiste ein-/ausblenden}
translate D ShowHideMaterial {Material ein/aus}
translate D SelectMarker {Wählen Sie Markierung aus}
translate D FullScreen {Vollbild}
translate D FilterStatistic {Filter Statistik}
translate D MakeCorrections {Korrigieren}
translate D Surnames {Nachnamen}
translate D Ambiguous {Mehrdeutig}

#Preferences Dialog
translate D OptionsToolbar "Werkzeugleiste"
translate D OptionsBoard "Schachbrett"
translate D OptionsAnalysis {Analyse}
translate D OptionsSearch {Suchen}
translate D OptionsSearchKeepAbove {Behalten Sie die Suchfenster oberhalb des Hauptfensters bei}
translate D OptionsSearchCloseAfter {Schließen Sie ein Suchfenster nach einer Suche}
translate D OptionsMisc {Sonstiges}
translate D OptionsQuickFindOwnRow {Platzieren Sie die Schnellsuchleiste in einer eigenen Zeile}
translate D OptionsQuickFindOwnRowDesc {Zeigen Sie die Suchleiste für die Schnellsuche in einer separaten Zeile unterhalb der Menüleiste an, anstatt neben der Hilfe in der oberen Leiste.}
translate D OptionsEvalBarRange {Bereich der Bewertungsleiste}
translate D OptionsBoardSize "Brettgröße"
translate D OptionsBoardPieces "Figurensatz"
translate D OptionsInternationalization "Sprachumgebung"
translate D OptionsTablebaseDir "Bis zu 4 Verzeichnisse der Endspieltabellen auswählen:"

# Evaluation bar
translate D BestMoveArrow "Besten Zug anzeigen"
translate D NewLocalEngine "+ Neue Engine ..."

# Batch Annotate
translate D BatchAnnotate {Batch-Anmerkung}
translate D BatchEngineSelection {Motorauswahl}
translate D BatchChessEngine {Schach-Engine:}
translate D BatchNumberOfInstances {Anzahl der Instanzen:}
translate D BatchTimePerMove {Zeit pro Zug (Sek.):}
translate D BatchAnnotateBlunders {Kommentieren Sie nur Fehler}
translate D BatchBlunderThreshold {Fehlerschwelle:}
translate D BatchVariationLength {Variationslänge (Züge):}
translate D BatchOpeningBook {Eröffnungsbuch}
translate D BatchUseBook {Verwenden Sie Buch}
translate D BatchAnnotateVariations {Kommentieren Sie Variationen}
translate D BatchShortAnnotations {Kurze Anmerkungen}
translate D BatchAddScoreToShort {Fügen Sie kurzen Anmerkungen eine Partitur hinzu}
translate D BatchClearOld {Löschen Sie alte Kommentare und Variationen}
translate D BatchInitializingEngines {Motoren werden initialisiert...}
translate D BatchAnalyzingGames {Spiele analysieren...}
translate D BatchProgress {Batch-Kommentarfortschritt}
translate D BatchComplete {Stapelanmerkung abgeschlossen!}
translate D BatchCancelled {Stapelanmerkung abgebrochen}
translate D BatchStart {Start}
translate D BatchCancel {Abbrechen}
translate D BatchCompleted {Beendet}
translate D BatchGames {Spiele}
translate D BatchProcessed {verarbeitet}
translate D BatchUnscoredPlies {Halbzüge ohne Urteil: %s}
translate D TablebaseWindow {Endspieltabellen}
translate D TBWinMoves {--- Gewinnzüge ---}
translate D TBDrawMoves {--- Remiszüge ---}
translate D TBLossMoves {--- Verlustzüge ---}
translate D TBUnknownMoves {--- Unbekannte Bewegungen ---}
translate D TBNoMoves {Keine legalen Züge gefunden.}
translate D TBTooMany {Es sind maximal 7 Figuren für die Lichess-Endspieltabellen möglich.}
translate D TBQuerying {Lichess-API wird abgefragt...}
translate D TBError {Fehler beim Starten von Curl zur Abfrage von Lichess.}
translate D TBQueryError {Ungültige Antwort von der Endspieltabellen-API.}
translate D TBNotFound {Position in der Endspieltabelle nicht gefunden oder API-Fehler.}
translate D TBCategory {Positionskategorie:}
translate D TBTrainingHidden {(Trainingsmodus; Ergebnisse werden ausgeblendet)}
translate D TBRefresh {Aktualisieren}
translate D TBLookupTitle {Tablebase-Suche}
translate D TBResultTitle {Lichess Endgame Tablebase-Ergebnis}
translate D TBPosition {Position:}
translate D TBBestMove {Bester Schachzug: %s}
translate D TBLookupFailed {Abfrage der Tabellenbasis fehlgeschlagen: %s}
translate D TBEmptyResponse {Die Tabellenbasis hat eine leere Antwort zurückgegeben.\n\nDies bedeutet normalerweise, dass die Anfrage blockiert wurde (Proxy, Firewall oder Antivirus) oder die Netzwerkverbindung fehlgeschlagen ist. Bitte versuchen Sie es erneut.}
translate D TBUnexpectedResponse {Unerwartete Antwort von der Tabellenbasis:}
translate D TBNoCategory {Die Tablebase-Antwort konnte nicht gelesen werden (kein Kategoriefeld):}
translate D TBWin {Diese Position ist **gewinnend** für %s.}
translate D TBWinDTZ {Die Stellung kann in %s Halbzügen bis zum nächsten Schlag oder Bauernzug ​​gewonnen werden.}
translate D TBWinMate {Erzwungenes Matt in %s Halbzügen.}
translate D TBLoss {Diese Position ist **verlierend** für %s (gewinnend für %s).}
translate D TBLossDTZ {%s kann in %s Halbzügen bis zum nächsten Schlag oder Bauernzug ​​gewinnen.}
translate D TBLossMate {%s hat in %s Halbzügen ein erzwungenes Matt.}
translate D TBDraw {Diese Stellung ist ein **Unentschieden** mit perfektem Spiel.}
translate D TBCursedWin {Diese Position ist ein **verfluchter Sieg** für %s.}
translate D TBCursedWinWhy {Beim technischen Gewinnen wird die 50-Züge-Regel vor der Umwandlung erreicht, es sei denn, der Gegner macht einen Fehler.}
translate D TBBlessedLoss {Diese Position ist ein **gesegneter Verlust** für %s.}
translate D TBBlessedLossWhy {Obwohl %s technisch gesehen verliert, kann er mit perfekter Verteidigung ein Unentschieden nach der 50-Züge-Regel erzwingen.}
translate D TBMaybeWin {Diese Position ist ein **wahrscheinlicher Sieg** für %s (teilweise 8-Mann-Analyse).}
translate D TBMaybeWinWhy {Die Tablebase-Analyse ist für diese 8-Mann-Stellung unvollständig, aber die verfügbaren Daten deuten auf eine Gewinnstellung hin.}
translate D TBMaybeLoss {Diese Position ist ein **wahrscheinlicher Verlust** für %s (teilweise 8-Mann-Analyse).}
translate D TBMaybeLossWhy {Die Tablebase-Analyse ist für diese 8-Mann-Stellung unvollständig, aber die verfügbaren Daten deuten auf eine Verluststellung hin.}
translate D TBDistanceToConversion {Entfernung zur Konvertierung: %s Halbbewegungen.}
translate D TBOutsideCoverage {Diese Position liegt außerhalb der Tablebase-Abdeckung.}
translate D TBSyzygyWin {Diese Stellung ist für %s **gewinnend**, aber die 50-Züge-Regel erlaubt möglicherweise ein Remis.}
translate D TBSyzygyWinWhy {Der Abstand der Tischbasis zum nächsten Schlag oder Bauernzug ​​wird gerundet, sodass nicht festgestellt werden kann, ob der Gewinn rechtzeitig eintrifft.}
translate D TBSyzygyLoss {Diese Stellung ist für %s **verlierend**, aber die 50-Züge-Regel erlaubt möglicherweise ein Remis.}
translate D TBSyzygyLossWhy {Der Abstand der Tablebase zum nächsten Schlag oder Bauernzug ​​wird gerundet, sodass nicht festgestellt werden kann, ob %s rechtzeitig gewinnt.}

# ICCF (International Correspondence Chess Federation)
menuText D ToolsTrainICCF "Spielen Sie auf ICCF" 0 {Spielen Sie auf ICCF}
translate D ICCFTitle {Spielen Sie auf ICCF}
translate D ICCFLogin {Benutzername}
translate D ICCFPassword {Passwort}
translate D ICCFConnect {Verbinden}
translate D ICCFClose {Schließen}
translate D ICCFUpdateGames {Spiele aktualisieren}
translate D ICCFSendMoves {Bewegungen senden}
translate D ICCFEvaluate {Auswerten}
translate D ICCFEvaluating {Bewertung des Spiels %s von %s...}
translate D ICCFEvaluated {Ausgewertet: %s Züge hinzugefügt, %s übersprungen, %s fehlgeschlagen}
translate D ICCFEvaluateNoEngine {Es ist kein Motor verfügbar. Weisen Sie zunächst unter „Engines konfigurieren“ der F2-Verknüpfung eine Engine zu.}
translate D ICCFYourMessage {Ihre Nachricht}
translate D ICCFGameID {Spiel}
translate D ICCFOpponent {Gegner}
translate D ICCFEvent {Ereignis}
translate D ICCFLastMove {Letzter Zug}
translate D ICCFSent {Gesendet}
translate D ICCFYourMove {Ihr Zug}
translate D ICCFOfferDraw {Remis anbieten}
translate D ICCFResign {Zurücktreten}
translate D ICCFWaiting {Warten}
translate D ICCFYourTurn {Du bist dran}
translate D ICCFCredentialsNeeded {Bitte geben Sie Ihren ICCF-Benutzernamen und Ihr Passwort ein.}
translate D ICCFUpdating {Spiele vom ICCF-Server abrufen...}
translate D ICCFGamesUpdated {Spiele: %s hinzugefügt, %s Bewegungen aktualisiert, %s auf dem neuesten Stand}
translate D ICCFSendingMoves {Bewegungen werden an den ICCF-Server gesendet...}
translate D ICCFMovesSent {Gesendete Bewegungen: %s erfolgreich, %s fehlgeschlagen}
translate D ICCFNoGamesFound {Keine Spiele gefunden.}
translate D ICCFFilterError {Filterfehler.}
translate D ICCFConnectionFailed {Es konnte keine Verbindung zum ICCF-Server hergestellt werden. Überprüfen Sie Ihr Netzwerk.}
translate D ICCFAuthFailed {Die Authentifizierung ist fehlgeschlagen. Überprüfen Sie Ihren Benutzernamen und Ihr Passwort.}
translate D ICCFNeedUpdate {Bitte klicken Sie zunächst auf „Spiele aktualisieren“, um aktuelle Spieldaten vom Server abzurufen.}
translate D ICCFNoDatabase {Derzeit ist keine Datenbank geöffnet. Bitte öffnen Sie zunächst eine Datenbank.}
translate D ICCFMyTime {Meine Uhr}
translate D ICCFOppTime {Opp Uhr}
translate D ICCFDrawOffered {Auslosung angeboten}
# LSS (Lechenicher SchachServer)
menuText D ToolsTrainLSS "Spielen Sie auf LSS" 0 {Spielen Sie auf dem Lechenicher SchachServer}
translate D LSSTitle {Spielen Sie auf LSS - Lechenicher SchachServer}
translate D LSSConfigure {LSS konfigurieren}
translate D LSSServer {LSS-Server}
translate D LSSLogin {Benutzername}
translate D LSSPassword {Passwort}
translate D LSSConnect {Verbinden}
translate D LSSClose {Schließen}
translate D LSSUpdateGames {Spiele aktualisieren}
translate D LSSSendMoves {Bewegungen senden}
translate D LSSEvaluate {Auswerten}
translate D LSSEvaluating {Bewertung des Spiels %s von %s...}
translate D LSSEvaluated {Ausgewertet: %s Züge hinzugefügt, %s übersprungen, %s fehlgeschlagen}
translate D LSSEvaluateNoEngine {Es ist kein Motor verfügbar. Weisen Sie zunächst unter „Engines konfigurieren“ der F2-Verknüpfung eine Engine zu.}
translate D LSSGamesList {Spieleliste}
translate D LSSOpponentMessage {Botschaft des Gegners}
translate D LSSYourMessage {Ihre Nachricht}
translate D LSSGameID {Spiel}
translate D LSSOpponent {Gegner}
translate D LSSTime {Zeit}
translate D LSSWhiteElo {WLO}
translate D LSSBlackElo {BElo}
translate D LSSEvent {Ereignis}
translate D LSSLastMove {Letzter Zug}
translate D LSSSent {Gesendet}
translate D LSSYourMove {Ihr Zug}
translate D LSSOfferDraw {Angebotsverlosung}
translate D LSSResign {Zurücktreten}
translate D LSSWaiting {Warten}
translate D LSSYourTurn {Du bist dran}
translate D LSSCredentialsNeeded {Bitte geben Sie Ihren LSS-Benutzernamen und Ihr Passwort ein.}
translate D LSSUpdating {Spiele vom LSS-Server abrufen...}
translate D LSSGamesUpdated {Spiele: %s hinzugefügt, %s Bewegungen aktualisiert, %s auf dem neuesten Stand}
translate D LSSSendingMoves {Bewegungen werden an den LSS-Server gesendet...}
translate D LSSMovesSent {Gesendete Bewegungen: %s erfolgreich, %s fehlgeschlagen}
translate D LSSNoGamesFound {Keine Spiele gefunden.}
translate D LSSFilterError {Filterfehler.}
translate D LSSConnectionFailed {Verbindung zum LSS-Server konnte nicht hergestellt werden. Überprüfen Sie Ihr Netzwerk.}
translate D LSSAuthFailed {Authentifizierung fehlgeschlagen. Überprüfen Sie Ihren Benutzernamen und Ihr Passwort.}
translate D LSSNeedUpdate {Bitte klicken Sie zunächst auf „Spiele aktualisieren“, um aktuelle Spieldaten vom Server abzurufen.}
translate D LSSNoDatabase {Derzeit ist keine Datenbank geöffnet. Bitte öffnen Sie zunächst eine Datenbank.}
translate D LSSGameNumber {LSS}
translate D LSSMyTime {Meine Zeit}
translate D LSSOppTime {Opp Zeit}
translate D LSSDrawOffered {Auslosung angeboten}

# RTF Export and Import
translate D RtfExportTitle {In RTF-Datei exportieren}
translate D RtfExportError {Fehler beim Exportieren nach RTF}
translate D RtfImportTitle {RTF-Datei importieren}
translate D RtfImportError {Fehler beim Importieren der RTF-Datei}
translate D RtfNotScidFile {Diese Datei wurde von scidCommunity nicht mit Kommentarformatierung exportiert oder ist beschädigt.}
translate D RtfImportSuccess {Das Spiel wurde erfolgreich in die Zwischenablage-Datenbank importiert.}
translate D RtfImportSuccessMulti {%d Spiele wurden erfolgreich in die Zwischenablage-Datenbank importiert.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate D ReviewProgressTitle {Partie kommentieren}
translate D ReviewProgressIdle {Es läuft keine Partiekommentierung}
translate D ReviewProgressGameOf {Partie %s von %s}
translate D ReviewProgressEngineWindow {Enginefenster %s}
translate D ReviewProgressRapid {Schnelles Kommentieren}
translate D FinishGameGameChanged {die Partie hat sich geändert, während „Spiel beenden“ lief; es wurde nichts gespeichert}
translate D FinishGameAtEnd {Finish-Partie beginnt am Ende der Hauptvariante. Gehe zuerst bis zum Ende des Spiels}
# CQL search:
translate D CQLQuery {CQL-Abfrage}
translate D CQLQueryHint {CQL-Abfrage, z. B. cql() mate oder cql(:gamenumber 1 10) K. Strg+Enter sucht.}
translate D CQLQueryEmpty {Geben Sie vor der Suche eine CQL-Abfrage ein.}
translate D CQLSearchFailed {Die CQL-Suche ist fehlgeschlagen:}
translate D CQLUnreadableGames {%d Partie(n) konnten nicht gelesen werden}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate D NagLimitReached {Dieser Zug enthält bereits die maximale Anzahl an Anmerkungssymbolen.}

translate D StackTitle {Stapel bearbeiten}
translate D StackEdit {Stapel bearbeiten}
translate D StackChain {Kette}
translate D StackWholeChain {Auf die gesamte Kette angewendet}
translate D StackEvaluates {Bewertet als}
translate D StackStep {Schritt}
translate D StackOperator {Operator}
translate D StackGroup {Gruppe}
translate D StackUngroup {Gruppierung aufheben}
translate D StackGroupNeeds {Die Gruppe umschließt Schritte, die in derselben Liste stehen. diese stehen in unterschiedlichen Klammern. Gruppieren Sie sie zuerst.}
translate D StackMatchInverted {Übereinstimmung umgekehrt}
translate D StackNegate {Stapel negieren}
translate D StackApply {Anwenden und erneut ausführen}
translate D StackInvert {Invertieren}
translate D StackInvertHint {Ergänzung des obigen Ergebnisses}
translate D StackRemoved {%s Spiele entfernt}
translate D StackRemovedOne {1 Spiel}
translate D StackRemove {Entfernen}
translate D StackNone {Auf die gesamte Kette wird nichts angewendet.}
translate D StackNothing {Nichts, was noch einmal ausgeführt werden muss.}
translate D StackFreeTip {Nichts muss erneut ausgeführt werden: Die Schritte vor dem Tipp sind bereits in den %s-Datenbanken vorhanden.}
translate D StackRerun {Führt %s von %s Schritten in %s-Datenbanken erneut aus.}
translate D StackReplaying {Erneutes Anwenden des Stapels}
translate D StackReplayingBase {Erneutes Anwenden des Stapels auf %s}
translate D StackReapplying {Erneutes Anwenden von Schritt %s von %s: %s}
translate D StackEarlier {… %s früher}
translate D StackInvertLine {Kehren Sie das gesamte Ergebnis um}
translate D StackRemoveLine {Entfernen Sie dann %s Spiele}
translate D StackRemoveLineOne {dann 1 Spiel entfernen}
translate D StackHeader {Header-Suche}
translate D StackPosition {Position}
translate D StackCQL {CQL}
translate D StackTags {Schlagworte}
translate D MergedRemoveFromFilter {Aus dem Filter nehmen}

# Download Manager
translate D DmTabEngines {Motoren}
translate D DmTabDatabases {Datenbanken}
translate D DmTabStudies {Studien}
translate D DmTabLocal {Lokal}
translate D DmTabCloud {Wolke}
translate D DmTabOtherLucas {Andere (Lucas Chess)}
translate D DmTabEndgames {Endspiele}
translate D DmTabOpenings {Eröffnungen}
translate D DmTabMiddlegames {Mittelspiele}
translate D DmTabGameCollections {Spielesammlungen}
translate D DmTabTournaments {Turnierspiele}
translate D DmDetails {Einzelheiten}
translate D DmOpenWebsite {Website öffnen}
translate D DmFilter {Filter}
translate D DmShowAvailOnly {Nur verfügbar anzeigen}
translate D DmLoadLocalEngine {Lokale Engine laden...}
translate D DmOpenLocalDb {Lokale Datei öffnen...}
translate D DmOpenLocalPgn {Lokales PGN öffnen...}
translate D DmCloudHint {Fügen Sie Ihrer Engine-Liste einen Cloud-Bewertungsdienst hinzu, um Positionen direkt im Engine-Fenster (F2/F3) zu analysieren.}
translate D DmCloudEngine {Cloud Engine}
translate D DmColName {Name}
translate D DmColVersion {Version}
translate D DmColReleaseDate {Veröffentlichungsdatum}
translate D DmColOwner {Eigentümer}
translate D DmColSize {Größe}
translate D DmColSource {Quelle}
translate D DmColStatus {Status}
translate D DmColLucasElo {Lucas ELO-Einstellungen}
translate D DmColProvider {Anbieter-URL}
translate D DmColType {Typ}
translate D DmColGames {Spiele}
translate D DmColPlayers {Spieler}
translate D DmColMethod {Verfahren}
translate D DmColTitle {Titel}
translate D DmColAuthor {Autor}
translate D DmStatusInstalled {Installiert}
translate D DmStatusAdded {Hinzugefügt}
translate D DmStatusAvailable {Verfügbar}
translate D DmStatusUnavailable {Nicht verfügbar}
translate D DmInstall {Installieren}
translate D DmReinstall {Neu installieren}
translate D DmRemove {Entfernen}
translate D DmAdd {Hinzufügen}
translate D DmReady {Bereit.}
translate D DmCancelling {Stoppen...}
translate D DmSelectItemHint {Wählen Sie oben ein Element aus, um Details anzuzeigen und zu installieren.}
translate D DmBrowseLichess {Durchsuchen Lichess...}
translate D DmBrowseListudy {Liste durchsuchen...}
translate D DmDirectImport {Importieren nach URL/ID oder Lichess Benutzername}
translate D DmStudyUrlLabel {Studien-URL/ID:}
translate D DmImportUrl {Import}
translate D DmLichessUserLabel {Lichess Benutzer:}
translate D DmFetchUser {Bringen}
translate D DmCloudAdded {Cloud-Engine „%s“ hinzugefügt.}
translate D DmCloudAddedMsg {Die Cloud-Engine „%s“ wurde Ihrer Engine-Liste hinzugefügt.

Sie können es über Tools > Engines konfigurieren oder direkt über die Schaltfläche „Engine-Fenster öffnen“ öffnen.}
translate D DmEngineInstalledMsg {Engine „%s“ wurde installiert und zu Ihrer Engine-Liste hinzugefügt.

Standort: %s}
translate D DmLocalEngineLoadedMsg {Lokale UCI-Engine „%s“ geladen und zu Ihrer Engine-Liste hinzugefügt.

Standort: %s}
translate D DmRemoveConfirm {„%s“ aus Ihrer Engine-Liste entfernen?}
translate D DmRemoveConfirmFiles {„%s“ aus Ihrer Engine-Liste entfernen?

Klicken Sie auf „Ja“, um auch den heruntergeladenen Engine-Ordner auf der Festplatte zu löschen:
%s

Klicken Sie auf „Nein“, um nur die Voreinstellung „Engine-Liste“ zu entfernen, oder auf „Abbrechen“, um sie beizubehalten.}
translate D DmRemoved {„%s“ entfernt.}
translate D DmRemovedFolderLeft {„%s“ wurde aus Ihrer Engine-Liste entfernt, aber sein Ordner konnte nicht gelöscht werden (läuft die Engine noch?). Sie können es selbst löschen:
%s}
translate D DmInstallFailed {„%s“ konnte nicht installiert werden:

%s}
translate D DmStudyUrlEmpty {Geben Sie eine Lichess-Studien-URL/-ID (z. B. https://lichess.org/study/ZkCxh0nB) oder eine Listudy-Studien-URL ein.}
translate D DmStudyUrlInvalid {Studienlink oder ID wurde nicht erkannt. Fügen Sie eine Lichess-Studien-URL/-ID oder eine Listudy-Studien-URL (https://listudy.org/en/studies/...) ein.}
translate D DmLichessUserEmpty {Geben Sie einen Lichess-Benutzernamen ein, um ihre öffentlichen Studien aufzulisten.}
translate D DmLichessUserNone {Für den Lichess-Benutzer „%s“ wurden keine öffentlichen Studien gefunden.}
translate D DmLichessUserFound {Geladen %d öffentliche Studien von %s.}
translate D DmCancelCloseConfirm {Ein Download wird derzeit durchgeführt. Stoppen Sie es und schließen Sie den Download-Manager?}
}
# end of english.tcl


############################################################
#
# German tip of the day
# Machine-translated scaffold - please review and correct.

set tips(D) {
  {
    scidCommunity hat über 40 <a Index>Hilfeseiten</a> und in den meisten scidCommunity-Fenstern wird durch Drücken der Taste <b>F1</b> die Hilfeseite zu diesem Fenster angezeigt.
  }
  {
    Einige scidCommunity-Fenster (z. B. der Spielinformationsbereich, der Datenbank-<a Switcher>-Switcher</a>) verfügen über ein Menü mit der rechten Maustaste. Versuchen Sie, in jedem Fenster die rechte Maustaste zu drücken, um zu sehen, ob es eines gibt und welche Funktionen verfügbar sind.
  }
  {
    scidCommunity bietet Ihnen mehr als eine Möglichkeit, Schachzüge einzugeben, sodass Sie auswählen können, welche am besten zu Ihnen passt. Sie können die Maus (mit oder ohne Zugvorschlag) oder die Tastatur (mit oder ohne Zugabschluss) verwenden. Weitere Informationen finden Sie auf der Hilfeseite <a Moves>Eingabe von Schachzügen </a>.
  }
  {
    Wenn Sie einige Datenbanken häufig öffnen, fügen Sie für jede Datenbank ein <a Bookmarks>Lesezeichen</a> hinzu. Dann können Sie sie über das Lesezeichenmenü schneller öffnen.
  }
  {
    Sie können große Schachturniere in Echtzeit verfolgen, indem Sie die Funktion <b>Lichess-Turnier öffnen </b> im Menü <b>Datei </b> verwenden. scidCommunity überwacht und aktualisiert die Live-Spiele automatisch für Sie.
  }
  {
    Sie können alle Züge der aktuellen Partie (mit etwaigen Variationen und Kommentaren) im <a PGN>PGN-Fenster </a> sehen. Im PGN-Fenster können Sie zu jedem Zug gehen, indem Sie mit der linken Maustaste darauf klicken, oder die mittlere oder rechte Maustaste verwenden, um eine Vorschau dieser Position anzuzeigen.
  }
  {
    Sie können Spiele per Drag & Drop mit der linken Maustaste im Fenster <a Switcher>Datenbankumschalter </a> von einer Datenbank in eine andere kopieren.
  }
  {
    scidCommunity kann PGN-Dateien öffnen, auch wenn sie mit Gzip komprimiert sind (mit dem Dateinamensuffix .gz). PGN-Dateien werden schreibgeschützt geöffnet. Wenn Sie also eine PGN-Datei in scidCommunity bearbeiten möchten, erstellen Sie eine neue scidCommunity-Datenbank und kopieren Sie die PGN-Datei mit dem in diese Datenbank <a Switcher>Datenbankumschalter</a>.
  }
  {
    Wenn Sie eine große Datenbank haben, die Sie häufig mit dem Fenster <a Tree>Baum </a> verwenden, lohnt es sich, im Menü Datei des Baumfensters die Option <b>Cache-Datei füllen </b> auszuwählen. Dadurch werden Baumstatistiken für viele gängige Eröffnungspositionen gespeichert, wodurch der Baumzugriff für die Datenbank beschleunigt wird.
  }
  {
    Das <a Tree>Baum</a>-Fenster kann Ihnen alle Züge anzeigen, die von der aktuellen Position aus gespielt wurden. Wenn Sie jedoch auch alle Zugbefehle sehen möchten, die diese Position erreicht haben, können Sie diese finden, indem Sie einen <a OpReport>Eröffnungsbericht </a> erstellen.
  }
  {
    Um Ihre eigenen Partien schnell von Online-Sites zu importieren, verwenden Sie <b>Import my Lichess</b> oder <b>Import my chess.com</b> aus dem Menü <b>Datei</b>. Geben Sie einfach Ihren Benutzernamen und ein Startdatum ein, um Ihre Spiele mit vollständigen Metadaten herunterzuladen.
  }
  {
    Drücken Sie im Fenster <a GameList>Spieleliste</a> die linke oder rechte Maustaste auf die Überschrift jeder Spalte, um deren Breite anzupassen.
  }
  {
    Mit dem <a PInfo>Spielerinformationen</a> Fenster (klicken Sie einfach auf einen der Spielernamen im Spielinfobereich unter dem Schachbrett des Hauptfensters, um es zu öffnen), können Sie das ganz einfach festlegen <a Searches Filter>Filter</a> um alle Spiele eines bestimmten Spielers mit einem bestimmten Ergebnis anzuzeigen, indem Sie auf einen beliebigen angezeigten Wert klicken <red>in roter Schrift</red>.
  }
  {
    Beim Studium einer Eröffnung kann es sehr nützlich sein, eine <a Searches Board>Brettsuche</a> mit der Option <b>Bauern</b> oder <b>Dateien</b> an einer wichtigen Eröffnungsposition durchzuführen, da dadurch möglicherweise andere Eröffnungen aufgedeckt werden, die die gleiche Bauernstruktur erreichen.
  }
  {
    Im Spielinformationsbereich (unterhalb des Schachbretts) können Sie mit der rechten Maustaste ein Menü zum Anpassen öffnen. Beispielsweise können Sie scidCommunity veranlassen, den nächsten Zug auszublenden, was für das Training nützlich ist, indem Sie ein Spiel durchspielen und die Züge erraten.
  }
  {
    Wenn Sie häufig viele Datenbanken bearbeiten <a Maintenance>Wartung</a> In einer großen Datenbank können Sie mit dem mehrere Wartungsaufgaben gleichzeitig ausführen <a Maintenance Cleaner>Reiniger</a>.
  }
  {
    Das <a PGN>PGN-Fenster </a> verfügt über Schnellzugriffsschaltflächen zum Hochladen Ihrer aktuellen Partie auf <b>Lichess.org</b> oder <b>Chess.com</b>. Dadurch können Sie die leistungsstarken cloudbasierten Engine-Analyse- und Freigabefunktionen sofort nutzen.
  }
  {
    Wenn Sie über eine große Datenbank verfügen, in der die meisten Spiele ein EventDate haben, und Sie die Spiele in der Datumsreihenfolge haben möchten, sollten Sie eine <a Sorting>Sortierung</a> nach EventDate, dann Event statt nach Date, dann Event in Betracht ziehen, da dies dabei hilft, Spiele im selben Turnier mit unterschiedlichen Daten zusammenzuhalten (vorausgesetzt natürlich, sie haben alle das gleiche EventDate).
  }
  {
    Bevor Sie Zwillingsspiele <a Maintenance Twins> löschen </a>, ist es eine gute Idee, Ihre Datenbank <a Maintenance Spellcheck> einer Rechtschreibprüfung </a> zu unterziehen, da dies es scidCommunity ermöglicht, weitere Zwillinge zu finden und sie zum Löschen zu markieren.
  }
  {
    <a Flags>Flags</a> sind nützlich, um Datenbankspiele mit Merkmalen zu markieren, nach denen Sie möglicherweise später suchen möchten, wie z. B. Bauernstruktur, Taktik usw. Sie können mit einer <a Searches Header>Header-Suche </a> nach Flaggen suchen.
  }
  {
    Um die prominentesten Spiele (mit hoch bewerteten Gegnern) zu finden, die eine bestimmte Position erreichen, öffnen Sie das Fenster <a Tree>Baum</a> und öffnen Sie von dort aus die Liste der besten Spiele. Sie können die Liste der besten Spiele sogar einschränken, um nur Spiele mit einem bestimmten Ergebnis anzuzeigen.
  }
  {
    Verwenden Sie die Schaltfläche <b>chessdb Engine Tree </b> im <a PGN>PGN-Fenster </a>, um die Cloud-Datenbank <b>ChessDB.cn</b> zu konsultieren. Es enthält Milliarden vorab analysierter Stellungen und Computerbewertungen für nahezu jede Eröffnung.
  }
  {
    Eine gute Möglichkeit, eine Eröffnung mithilfe einer großen Datenbank an Partien zu studieren, besteht darin, den Trainingsmodus im Fenster <a Tree>Baum</a> zu aktivieren und dann gegen die Datenbank zu spielen, um zu sehen, welche Varianten häufig vorkommen.
  }
  {
    Wenn Sie zwei Datenbanken geöffnet haben und <a Tree>Baum</a>-Statistiken der ersten Datenbank sehen möchten, während Sie ein Spiel aus der zweiten Datenbank untersuchen, drücken Sie einfach die Schaltfläche <b>Sperren</b> im Baumfenster, um es an die erste Datenbank zu binden, und wechseln Sie dann zur zweiten Datenbank.
  }
  {
    Der <a Tmt>Turnierfinder</a> ist nicht nur nützlich, um ein bestimmtes Turnier zu finden, sondern kann auch verwendet werden, um zu sehen, an welchen Turnieren ein bestimmter Spieler kürzlich teilgenommen hat, oder um die Top-Turniere zu durchsuchen, die in einem bestimmten Land gespielt werden.
  }
  {
    Im Suchfenster <a Searches Material>Material/Muster</a> sind eine Reihe gängiger Muster definiert, die für Eröffnungen oder Mittelspielstudien nützlich sein können.
  }
  {
    Bei der Suche nach einer bestimmten Materialsituation im Suchfenster <a Searches Material>Material/Muster</a> ist es oft sinnvoll, die Suche auf Partien zu beschränken, die mindestens für einige Halbzüge übereinstimmen, um Partien auszuschließen, bei denen die gesuchte Situation nur kurz vorkam.
  }
  {
    Wenn Sie ein Endspiel mit 7 oder weniger Teilen erreichen, klicken Sie auf <b>Tischbasis</b> Schaltfläche in der <a PGN>PGN-Fenster</a> um eine perfekte Analyse der Lichess-Endspieltabellenbasen zu erhalten.
  }
  {
    Wenn Sie eine wichtige Datenbank haben, die Sie nicht versehentlich ändern möchten, wählen Sie nach dem Öffnen die Option <b>Schreibgeschützt...</b> aus dem Menü <b>Datei</b> oder ändern Sie die Dateiberechtigungen auf schreibgeschützt.
  }
  {
    Wenn Sie XBoard oder WinBoard (oder ein anderes Schachprogramm, das eine Schachposition in der Standard-FEN-Notation in die Zwischenablage kopieren kann) verwenden und die aktuelle Schachposition in scidCommunity kopieren möchten, ist die Auswahl die schnellste und einfachste Möglichkeit <b>Position kopieren</b> dann über das Menü „Datei“ in XBoard/WinBoard <b>Starttafel einfügen</b> aus dem Bearbeiten-Menü in scidCommunity.
  }
  {
    Bei einer <a Searches Header>Header-Suche </a> wird bei Spieler-/Ereignis-/Standort-/Rundennamen die Groß-/Kleinschreibung nicht beachtet und sie stimmen überall im Namen überein. Sie können stattdessen eine Suche mit Platzhaltern unter Berücksichtigung der Groß- und Kleinschreibung durchführen (wobei „?“ = ein beliebiges einzelnes Zeichen und „*“ = null oder mehr Zeichen), indem Sie den Suchtext „in Anführungszeichen“ eingeben. Geben Sie beispielsweise „*BEL“ (mit Anführungszeichen) in das Site-Feld ein, um alle Spiele zu finden, die in Belgien, aber nicht in Belgrad gespielt werden.
  }
  {
    Wenn Sie einen Zug in einer Partie korrigieren möchten, ohne alle danach gespielten Züge zu verlieren, öffnen Sie das Fenster <a Import>Importieren </a>, klicken Sie auf die Schaltfläche <b>Aktuelle Partie einfügen </b>, bearbeiten Sie den falschen Zug und drücken Sie dann auf <b>Importieren </b>.
  }
  {
    Wenn Sie eine ECO-Klassifizierungsdatei geladen haben, können Sie mit <b>Eröffnung identifizieren </b> im Menü <b>Partie</b> zur tiefsten klassifizierten Position in der aktuellen Partie gehen (Tastenkürzel: Strg+Umschalt+D).
  }
  {
    Bleiben Sie über die neuesten Spiele aus der ganzen Welt auf dem Laufenden, indem Sie <b>TWIC-Spiele herunterladen </b> im Menü <b>Tools </b> verwenden. Es lädt automatisch die neueste wöchentliche PGN von <b>The Week In Chess</b> herunter und öffnet sie.
  }
  {
    Wenn Sie vor dem Öffnen die Größe einer Datei oder das Datum der letzten Änderung überprüfen möchten, öffnen Sie sie mit dem <a Finder>Dateifinder </a>.
  }
  {
    Ein <a OpReport>Eröffnungsbericht</a> eignet sich hervorragend, um mehr über eine bestimmte Position zu erfahren. Sie können sehen, wie gut es abschneidet, ob es zu häufigen Short Draws und häufigen Positionsthemen führt.
  }
  {
    Sie können der aktuellen Bewegung oder Position mit Tastaturkürzeln die gängigsten Anmerkungssymbole (!, !?, += usw.) hinzufügen, ohne den <a Comment>Kommentareditor</a> verwenden zu müssen – geben Sie beispielsweise „!“ ein. dann die Eingabetaste, um ein „!“ hinzuzufügen. Anmerkungssymbol. Weitere Informationen finden Sie auf der Hilfeseite <a Moves>Eingabe von Schachzügen </a>.
  }
  {
    Wenn Sie Eröffnungen in einer Datenbank mit dem <a Tree>-Baum </a> durchsuchen, können Sie einen nützlichen Überblick darüber sehen, wie gut die aktuelle Eröffnung in letzter Zeit und zwischen hoch bewerteten Spielern gepunktet hat, indem Sie das Statistikfenster öffnen (Tastenkürzel: Strg+I).
  }
  {
    Nach einer <a Searches>Suche</a> können Sie ganz einfach alle passenden Spiele durchsuchen, indem Sie <b>Strg</b> gedrückt halten und die Taste <b>Nach oben </b> oder <b>Nach unten </b> drücken, um das vorherige oder nächste <a Searches Filter>Filter</a>-Spiel zu laden.
  }
  {
    Fenster können angedockt werden, indem der entsprechende Eintrag im Optionsmenü aktiviert wird. Registerkarten können per Drag-and-Drop von einem Notizbuch in ein anderes gezogen und durch Klicken mit der rechten Maustaste auf das Registerkarten-Widget angeordnet werden.
  }
}
