# Copyright (C) 2025-2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later

# Text for menu names and status bar help messages in Romanian.
# Part of Scid (Shane's Chess Information Database).
#
# Instructions for adding a new language:
#
# (1) Choose a letter code for the language. Currently assigned codes are:
#      E=English, D=Deutsch, F=Francais, S=Spanish, B=Brasil Portuguese,
#      P=Polish, N=Nederlands, W=Swedish, O=Norsk, C=Czech, H=Hungarian,
#      Y=Serbian, J=Serbian Cyrillic.
#
# (2) Edit the code below that has the lines "addLanguage ..." and add your
#     new language. The final digit in each line is the index of the
#     letter to underline in the menu, counting from 0 as the first letter.
#
# (3) Copy the section of English menu and help message details below (all
#     the commands that start "menuText E ..." or "helpMsg E ..." or
#     "translate E ...") and change all the "E" letters to the letter you
#     assigned for the new language.
#
# (4) Write the translations. This involves changing anything "in quotes"
#     or {in braces} for the menuText, helpMsg and translate commands.
#
#     A menu command has the format:
#         menuText L tag "Name..." underline {HelpMessage...}
#
#     A status bar help message for a button has the format:
#         helpMsg L tag {HelpMessage...}
#
#     A general word or message translation has the format:
#         translate L tag {message...}
#
#     where "L" is the language letter, "tag" is the name of the menu entry
#     or the button widget name, and "underline" is the index of the letter
#     to underline, counting from zero as the first letter. Two menu entries
#     that appear in the same menu should have a different underlined letter.
#     If in doubt, just make them all "0" and I'll assign sensible underlined
#     letters when your translations are incorporated into Scid.
#
# Additions, corrections? Email: sgh@users.sourceforge.net

proc setLanguage_L {} {

# File menu:
menuText L File "Fişier" 0
menuText L FileNew "Nou..." 0 {Creați o nouă bază de date Scid}
menuText L FileOpen "Deschide..." 0 {Deschideți o bază de date Scid existentă}
menuText L FileClose "Aproape" 0 {Închideți baza de date Scid activă}
menuText L FileFinder "Finder" 0 {Deschideți fereastra Căutare fișiere}
menuText L FileBookmarks "Marcaje" 0 {Meniul de marcaje}
menuText L FileBookmarksAdd "Adăugați marcaj" 0 \
  {Marcați jocul curent și poziția în baza de date}
menuText L FileBookmarksFile "Fișier marcaj" 0 \
  {Introduceți un marcaj pentru jocul și poziția curentă}
menuText L FileBookmarksEdit "Editați marcajele..." 0 \
  {Editați meniurile de marcaje}
menuText L FileBookmarksList "Afișează folderele ca o singură listă" 0 \
  {Afișați folderele cu marcaje ca o singură listă, nu submeniuri}
menuText L FileBookmarksSub "Afișează folderele ca submeniuri" 0 \
  {Afișează folderele cu marcaje ca submeniuri, nu o singură listă}
menuText L FileMaint "Întreţinere" 0 {Instrumente de întreținere a bazei de date Scid}
menuText L FileMaintWin "Fereastra de întreținere" 0 \
  {Deschideți/închideți fereastra de întreținere a bazei de date Scid}
menuText L FileMaintCompact "Baza de date compacta..." 0 \
  {Compactarea fișierelor bazei de date, eliminând jocurile șterse și numele neutilizate}
menuText L FileMaintClass "Jocuri ECO-Clasificare..." 2 \
  {Recalculați codul ECO al tuturor jocurilor}
menuText L FileMaintSort "Sortați baza de date..." 0 \
  {Sortați toate jocurile din baza de date}
menuText L FileMaintDelete "Șterge jocurile gemene..." 0 \
  {Găsiți jocuri gemene și setați-le să fie șterse}
menuText L FileMaintTwin "Fereastra Twin Checker" 0 \
  {Deschide/actualizează fereastra Twin Checker}
menuText L FileMaintName "Ortografia numelui" 0 {Instrumente de editare a numelor și ortografie}
menuText L FileMaintNameEditor "Editor de nume" 0 \
  {Deschide/închide fereastra editorului de nume}
menuText L FileMaintNamePlayer "Verificați ortografic numele jucătorilor..." 11 \
  {Verificați numele jucătorilor folosind fișierul de verificare ortografică}
menuText L FileMaintNameEvent "Verificați ortografic numele evenimentelor..." 11 \
  {Verificați numele evenimentelor folosind fișierul de verificare ortografică}
menuText L FileMaintNameSite "Verificați ortografic numele site-urilor..." 11 \
  {Verificați numele site-urilor folosind fișierul de verificare ortografică}
menuText L FileMaintNameRound "Nume runde de verificare ortografică..." 11 \
  {Verificați ortografic numele rotunde folosind fișierul de verificare ortografică}
menuText L FileReadOnly "Numai citire..." 0 \
  {Tratați baza de date curentă ca fiind doar în citire, prevenind modificările}
menuText L FileSwitch "Comutați la baza de date" 0 \
  {Comutați la o altă bază de date deschisă}
menuText L FileOpenLichessTournament "Turneu deschis Lichess" 0 {Descărcați și deschideți jocurile live ale turneului Lichess}
menuText L FileImportLichess "Importă-mi Lichess" 0 {Importă jocuri din contul tău Lichess}
menuText L FileImportChessCom "Importă-mi chess.com" 0 {Importă jocuri din contul tău chess.com}
menuText L FileExit "Ieșire" 1 {Ieși din Scid}
menuText L FileMaintFixBase "Baza de reparatii" 0 {Încercați să reparați o bază coruptă}

# Edit menu:
menuText L Edit "Edita" 0
menuText L EditAdd "Adăugați o variație" 0 {Adăugați o variație la această mișcare în joc}
menuText L EditDelete "Ștergeți varianta" 0 {Ștergeți o variantă pentru această mutare}
menuText L EditFirst "Faceți prima variație" 5 \
  {Promovați o variantă pentru a fi primul în listă}
menuText L EditMain "Promovați variația la linia principală" 21 \
  {Promovați o variație pentru a fi linia principală}
menuText L EditStrip "Bandă" 3 {Eliminați comentariile sau variațiile din acest joc}
menuText L EditUndo "Anula" 0 {Anulați ultima modificare a jocului}
menuText L EditRedo "Reface" 0 {Reface ultima schimbare de joc}
menuText L EditStripComments "Comentarii" 0 \
  {Eliminați toate comentariile și adnotările din acest joc}
menuText L EditStripCommentsNotAnnos "Comentarii, nu adnotări" 0 \
  {Eliminați comentariile, dar păstrați adnotările (NAG) din acest joc}
menuText L EditStripVars "Variante" 0 {Eliminați toate variantele din acest joc}
menuText L EditStripAll "Comentarii și variații" 0 \
  {Eliminați toate comentariile, adnotările și variațiile din acest joc}
menuText L EditStripBegin "Se mișcă de la început" 1 \
  {Strip se mișcă de la începutul jocului}
menuText L EditStripEnd "Se mută până la capăt" 0 \
  {Strip se mută până la sfârșitul jocului}
menuText L EditReset "Clipbase gol" 0 \
  {Resetați baza de clip pentru a fi complet goală}
menuText L EditCopy "Copiați acest joc în Clipbase" 0 \
  {Copiați acest joc în baza de date Clipbase}
menuText L EditPaste "Paste Last Clipbase Game" 0 \
  {Lipiți aici jocul Clipbase activ}
menuText L EditPastePGN "Lipiți textul Clipboard ca joc PGN..." 18 \
  {Interpretați textul clipboard-ului ca un joc în notație PGN și inserați-l aici}
menuText L EditNullMove "Mișcare nulă" 0 {Inserați o mișcare nulă (săriți o mișcare)}
menuText L EditSetup "Configurați placa de pornire..." 0 \
  {Setați poziția de început pentru acest joc}
menuText L EditCopyBoard "Copiați poziția" 6 \
  {Copiați tabloul curent în notație FEN în selecția de text (clipboard)}
menuText L EditPasteBoard "Lipiți tabla de pornire" 12 \
  {Setați panoul de pornire din selecția curentă de text (clipboard)}
menuText L ConfigureScid "Preferințe..." 0 {Configurați toate opțiunile pentru SCID}

# Game menu:
menuText L Game "Joc" 0
menuText L GameNew "Joc nou" 0 {Resetați la un joc gol}
menuText L GameFirst "Încărcați primul joc" 5 {Încărcați primul joc filtrat}
menuText L GamePrev "Încărcați jocul anterior" 5 {Încărcați jocul filtrat anterior}
menuText L GameReload "Reîncărcați jocul curent" 3 \
  {Reîncărcați acest joc, eliminând orice modificări făcute}
menuText L GameNext "Încărcați următorul joc" 7 {Încărcați următorul joc filtrat}
menuText L GameLast "Încărcați ultimul joc" 8 {Încărcați ultimul joc filtrat}
menuText L GameRandom "Încărcați joc aleatoriu" 8 {Încărcați un joc filtrat aleatoriu}
menuText L GameNumber "Încărcați numărul jocului..." 5 \
  {Încărcați un joc introducând numărul acestuia}
menuText L GameReplace "Salvare: înlocuiți jocul..." 6 \
  {Salvați acest joc, înlocuind versiunea veche}
menuText L GameAdd "Salvare: Adăugați un joc nou..." 6 \
  {Salvați acest joc ca joc nou în baza de date}
menuText L GameDelete "Șterge jocul" 0 {Comută steagul de ștergere pentru jocul curent}
menuText L GameDeepest "Identificați deschiderea" 0 \
  {Mergeți la cea mai profundă poziție de joc listată în cartea ECO}
menuText L GameGotoMove "Du-te la Mută ​​numărul..." 5 \
  {Accesați un număr de mutare specificat în jocul curent}
menuText L GameNovelty "Găsiți noutăți..." 7 \
  {Găsiți prima mișcare a acestui joc care nu a mai jucat înainte}
menuText L PlayTournament "Joacă turneul..." 0 \
    {Joacă un turneu de motoare}

# Search Menu:
menuText L Search "Căutare" 0
menuText L SearchQuickFind "Găsire rapidă..." 0 {Căutați comenzi, ferestre, baze de date, deschideri, motoare, preferințe și ajutor}
menuText L SearchReset "Resetați filtrul" 0 {Resetați filtrul astfel încât toate jocurile să fie incluse}
menuText L SearchResetAll "Resetați filtrele în toate bazele de date deschise" 0 {Includeți fiecare joc în filtrul fiecărei baze de date deschise}
menuText L SearchNegate "Negați filtrul" 0 {Anulați filtrul pentru a include numai jocurile excluse}
menuText L SearchCurrent "Consiliul actual..." 0 {Căutați poziția curentă a consiliului}
menuText L SearchHeader "Antet..." 0 {Căutați informații după antet (jucător, eveniment etc.).}
menuText L SearchMaterial "Material/Model..." 0 {Căutați materiale sau modele de tablă}
menuText L SearchMoves "Se misca..." 0 {Căutați o secvență de mișcări în linia principală}
menuText L SearchCQL "CQL..." 0 {Căutați cu o interogare Chess Query Language}
menuText L SearchComments "Căutați comentarii..." 0 {Căutați comentariile jocurilor în filtrul curent}
menuText L SearchUsing "Se utilizează fișierul de căutare..." 0 {Căutați folosind un fișier SearchOptions}

# Windows menu:
menuText L Windows "Windows" 0
menuText L WindowsComment "Editor de comentarii" 0 {Deschide/închide editorul de comentarii}
menuText L WindowsGList "Lista de jocuri" 0 {Deschide/închide fereastra cu lista de jocuri}
menuText L WindowsPGN "Fereastra PGN" 0 \
  {Deschide/închide fereastra PGN (notație de joc).}
menuText L WindowsPList "Căutare de jucători" 2 {Deschideți/închideți instrumentul de căutare de jucători}
menuText L WindowsTmt "Găsitor de turnee" 2 {Deschide/închide instrumentul de căutare a turneelor}
menuText L WindowsSwitcher "Comutator baze de date" 0 \
  {Deschideți/închideți fereastra de comutare baze de date}
menuText L WindowsMaint "Fereastra de întreținere" 0 \
  {Deschide/închide fereastra de întreținere}
menuText L WindowsECO "Browser ECO" 0 {Deschide/închide fereastra ECO Browser}
menuText L WindowsStats "Fereastra de statistici" 0 \
  {Deschide/închide fereastra cu statistici ale filtrului}
menuText L WindowsTree "Fereastra copacului" 0 {Deschide/închide fereastra Tree}
menuText L WindowsBook "Fereastra de carte" 0 {Deschide/închide fereastra Carte}
menuText L WindowsCorrChess "Fereastra de corespondență" 0 {Deschide/închide fereastra de corespondență}
menuText L WindowsGraph "Graficul de analiză" 0 {Deschideți fereastra Grafic cu timpii și evaluările mișcărilor}
menuText L WindowsWebInterface "Interfață Web" 0 {Porniți interfața web și deschideți-o în browserul dvs. web (servează folderul de baze și bazele de date utilizate recent)}
menuText L WindowsWebStop "Opriți interfața web" 1 {Opriți interfața web}
menuText L WindowsPresentationBoard "Tablă de prezentare" 0 {Deschideți/închideți o fereastră numai de placă care urmează placa principală, pentru un proiector sau un al doilea ecran}
menuText L WindowsPresentationFreeze "Înghețați panoul de prezentare" 0 {Opriți/reluați panoul de prezentare, astfel încât jocul să poată fi navigat fără ca publicul să-l vadă}
translate L PresentationFrozen {Frozen - panoul de prezentare nu urmărește}

menuText L WindowsEPD "Fereastra EPD..." 0 {Deschideți o fereastră de editor EPD (fișier de poziție).}

# EPD window:
translate L EpdPasteAnal {Analiza Pastei}
translate L EpdSortOpcodes {Sortați codurile operaționale}
translate L EpdAddPosition {Adăugați o poziție}
translate L EpdFindPos {Găsiți poziția în joc}
translate L EpdAnalPosition {Analizați pozițiile...}
translate L EpdStripOpcodes {Eliminați codurile operaționale...}
translate L EpdAnnotateTime {Secunde pe poziție}
translate L EpdCountBestMoves {Numără cele mai bune mișcări}
translate L EpdSaveLog {Salvați rezultatele în fișier}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate L EpdAnalysisTitle {Analiza EPD}
translate L EpdAnalysisRunning {O altă analiză EPD este deja în curs de desfășurare.}
translate L EpdAnalysisMinTime {Timpul de analiză trebuie să fie de cel puțin 1 secundă.}
translate L EpdAnalysisStartFailed {Nu s-a pornit motorul de analiză: %s}
translate L EpdAnalysisError {Eroare de analiză EPD: %s}
translate L EpdAnalysisStopped {Analiza s-a oprit.}
translate L EpdAnalysisStopping {Oprire...}
translate L EpdEngineNotStarted {motorul nu a pornit căutarea}
translate L EpdEngineNoResult {motorul nu a dat niciun rezultat}
translate L EpdSearchAlreadyRunning {se execută deja o căutare}
translate L EpdNoEngineConfigured {nici un motor nu este configurat}
translate L EpdOnlyUci {Sunt acceptate doar motoarele UCI}
translate L EpdEngineDisconnected {motorul deconectat}
translate L EpdEngineNoAnswer {motorul nu a raspuns}
translate L EpdDontSave {Nu salvați}
translate L EpdReadOnly {numai pentru citire}
translate L EpdAltered {alterat}
translate L EpdNoMoves {fara miscari}
translate L positions {pozitii}
translate L EpdDeleteRow {Ștergeți rândul}
translate L EpdCloseWarning {Acest fișier EPD a fost modificat.\nDoriți să-l salvați?}
translate L EpdDeletePosition {Șterge poziție}
translate L EpdCopyRecord {Copiați înregistrarea}
translate L EpdPasteRecord {Lipiți înregistrarea}

# Tools menu:
menuText L Tools "Instrumente" 0
menuText L ToolsConfigureEngines "Configurați motoarele" 10 {Gestionați configurația motoarelor}
menuText L ToolsEngineWindow "Geam motor..." 0 {Deschide o fereastră de motor de șah}
menuText L ToolsCross "Tabel încrucișat" 0 {Arată tabelul încrucișat al turneului pentru acest joc}
menuText L ToolsFilterGraph "rel. Filtru grafic" 12 {Deschideți/închideți fereastra graficului de filtrare pentru valori relative}
menuText L ToolsAbsFilterGraph "Abs. Filtru grafic" 7 {Deschideți/închideți fereastra graficului de filtrare pentru valori absolute}
menuText L ToolsOpReport "Raport de deschidere" 0 {Generați un raport de deschidere pentru poziția curentă}
menuText L ToolsOpenBaseAsTree "Baza deschisă ca un copac..." 0   {Deschideți o bază și utilizați-o în fereastra Tree}
menuText L ToolsOpenRecentBaseAsTree "Deschide baza recentă ca arbore" 0   {Deschideți o bază recentă și utilizați-o în fereastra Tree}
menuText L ToolsTracker "Piece Tracker"  6 {Deschideți fereastra Piece Tracker}
menuText L ToolsTraining "Antrenamentul"  0 {Instrumente de antrenament (tactici, deschideri,...)}
menuText L ToolsPlayVsEngine "Joacă împotriva motorului"  0 {Joacă un joc împotriva unui motor de șah}
menuText L ToolsTrainOpenings "Deschideri"  0 {Antrenează-te cu un repertoriu}
menuText L ToolsTrainTactics "Tactici"  0 {Rezolvați tactici}
menuText L ToolsTrainFindBestMove "Găsiți cea mai bună mișcare"  0 {Găsiți cea mai bună mișcare}
menuText L ToolsTrainFics "Joacă pe FICS"  0 {Joacă pe freechess.org}
menuText L ToolsEngineTournament "Turneu de motoare"  0 {Începeți un turneu între motoarele de șah}
menuText L ToolsTimeAnalysis "Analiza timpului" 0 {Afișează graficul timpului ceasului pentru jocul curent}
menuText L ToolsBookTuning "Tuning de carte" 0 {Tuning de carte}
menuText L ToolsCtgConvert "Convertiți CTG în OBR..." 0 {Convertiți o carte ChessBase CTG într-o carte OpenBook Rich (.obr).}
menuText L ToolsOpeningBuilder "Se deschide Builder..." 0 {Adăugați la jocul deschis, din poziția tablei, liniile de repertoriu de studiat}
menuText L ToolsRapidAnnotate "Adnotă din graficul scorului" 0 {Scrieți evaluările și adnotările graficului scorului motorului în jocul curent (Ctrl+Shift+A)}
menuText L ToolsDownloadTWIC "Descărcați jocurile TWIC" 0 {Descărcați cele mai recente jocuri The Week In Chess (TWIC).}
menuText L ToolsConnectHardware "Conectați Hardware" 8 {Conectați hardware extern}

menuText L ToolsPInfo "Informații despre jucător"  0 \
  {Deschide/actualizează fereastra Informații despre jucător}
menuText L ToolsPlayerReport "Raportul jucătorului..." 3 \
  {Generați un raport de jucător}
menuText L ToolsRating "Graficul de evaluare" 0 \
  {Reprezentați grafic istoricul de rating al jucătorilor actuali}
menuText L ToolsExpCurrent "Exportați jocul curent" 8 \
  {Scrieți jocul curent într-un fișier text}
menuText L ToolsExpCurrentPGN "Exportați jocul în fișierul PGN..." 15 \
  {Scrieți jocul curent într-un fișier PGN}
menuText L ToolsExpCurrentHTML "Exportați jocul în fișierul HTML..." 15 \
  {Scrieți jocul curent într-un fișier HTML}
menuText L ToolsExpCurrentHTMLJS "Exportați jocul în fișierul HTML și JavaScript..." 15 {Scrieți jocul curent într-un fișier HTML și JavaScript}
menuText L ToolsExpCurrentRTF "Exportați jocul în fișierul RTF..." 15 \
  {Scrieți jocul curent într-un fișier RTF păstrând formatarea comentariilor}
menuText L ToolsExpFilter "Exportați toate jocurile de filtrare" 1 \
  {Scrieți toate jocurile filtrate într-un fișier text}
menuText L ToolsExpFilterPGN "Exportați filtrul în fișierul PGN..." 17 \
  {Scrieți toate jocurile filtrate într-un fișier PGN}
menuText L ToolsExpFilterHTML "Exportați filtrul în fișierul HTML..." 17 \
  {Scrieți toate jocurile filtrate într-un fișier HTML}
menuText L ToolsExpFilterHTMLJS "Exportați filtrul în fișierul HTML și JavaScript..." 17 {Scrieți toate jocurile filtrate într-un fișier HTML și JavaScript}
menuText L ToolsExpFilterRTF "Exportați filtrul în fișierul RTF..." 17 \
  {Scrieți toate jocurile filtrate într-un fișier RTF, păstrând formatarea comentariilor}
menuText L ToolsExpFilterCB "Exportați filtrul în ChessBase..." 17 \
  {Scrieți toate jocurile filtrate într-o nouă bază de date ChessBase}
menuText L ToolsImportOne "Importă un joc PGN..." 0 \
  {Importați un joc din text PGN}
menuText L ToolsImportFile "Importați jocuri din fișiere PGN..." 7 {Importați jocuri din fișiere PGN}
menuText L ToolsImportExportFolder "Importați/Exportați un folder de baze de date..." 0 \
  {Transformați fiecare fișier PGN și ChessBase dintr-un folder într-o bază de date Scid sau fiecare bază de date Scid într-una ChessBase}
menuText L DbImportLumbra "Importați Lumbra Gigabase" 7 {Importă Gigabase Lumbra într-o bază de date nouă sau deschisă, sărind peste jocurile pe care le are deja}
menuText L DbImportAjedrezCorr "Import Ajedrez Corespondență" 8 {Descărcați jocurile de corespondență Ajedrez Data într-o bază de date nouă sau deschisă, sărind peste jocurile pe care le are deja}
menuText L DbImportAjedrezOTB "Import Ajedrez OTB" 16 {Descărcați jocurile Ajedrez Data over-the-board într-o bază de date nouă sau deschisă, sărind peste jocurile pe care le are deja}
menuText L DbImportMillionBase "Import MillionBase" 7 {Descărcați MillionBase 3.45 într-o bază de date nouă sau deschisă, sărind peste jocurile pe care le are deja}
menuText L ToolsDownloadManager "Manager de descărcare..." 0 {Descărcați motoare, motoare cloud, baze de date și studii}
menuText L FileImportRTF "Import joc RTF..." 0 \
  {Importați un joc dintr-un fișier RTF creat de scidCommunity}
menuText L ToolsStartEngine1 "Porniți motorul 1" 13  {Porniți motorul 1}
menuText L ToolsStartEngine2 "Porniți motorul 2" 13  {Porniți motorul 2}
menuText L ToolsCaptureBoard "Capturați tabloul curent..." 5  {Salvați tabloul curent ca imagine.}

# Play menu
menuText L Play "Juca" 0
menuText L LichessPuzzles "Puzzle-uri Lichess" 0 {Rezolvați puzzle-uri Lichess în mod interactiv}
menuText L Woodpecker "Metoda ciocănitoarei" 0 {Antrenează tactici în cicluri: același set, mai rapid de fiecare dată}

# --- Correspondence Chess
menuText L CCResign "Demisiona" 1 {Demisia (nu prin e-mail)}
menuText L CCClaimDraw "Reclama Retrage" 6 {Trimiteți mutarea și revendicați o remiză (nu prin e-mail)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText L Options "Opțiuni" 0
menuText L OptionsBoardGraphics "Patratele..." 0 {Selectați texturi pentru pătrate}
translate L OptionsBGW {Selectați textura pentru pătrate}
translate L OptionsBoardGraphicsText {Selectați fișierele grafice pentru pătratele albe și negre:}
menuText L OptionsBoardNames "Numele meu de jucător..." 0 {Editează-mi numele jucătorilor}
menuText L OptionsExport "Exportator" 0 {Modificați opțiunile de export de text}
menuText L OptionsExportPGNText "Textul fișierului PGN" 0
menuText L OptionsExportHTMLText "Textul fișierului HTML" 0
menuText L OptionsFonts "Fonturi" 0 {Schimbați fonturile}
menuText L OptionsFontsRegular "Regulat" 0 {Schimbați fontul obișnuit}
menuText L OptionsFontsMenu "Meniu" 0 {Schimbați fontul meniului}
menuText L OptionsFontsSmall "Mic" 0 {Schimbați fontul mic}
menuText L OptionsFontsTiny "Micut" 0 {Schimbați fontul mic}
menuText L OptionsFontsFixed "Fix" 0 {Schimbați fontul cu lățime fixă}
menuText L OptionsGInfo "Informații despre joc" 0 {Opțiuni de informații despre joc}
menuText L OptionsLanguage "Limbă" 0 {Selectați limba meniului}
menuText L OptionsMovesTranslatePieces "Traduceți piese" 0 {Traduceți prima literă de bucăți}
menuText L OptionsMovesHighlightLastMove "Evidențiați ultima mișcare" 0 {Evidențiați ultima mișcare}
menuText L OptionsMovesHighlightLastMoveDisplay "Afișează Square" 0 {Afișează ultima mișcare Evidențiați}
menuText L OptionsMovesHighlightLastMoveWidth "Lăţime" 0 {Grosimea liniei}
menuText L OptionsMovesHighlightLastMoveColor "Culoare" 0 {Culoarea liniei}
menuText L OptionsMovesHighlightLastMoveArrow "Arată săgeata" 0 {Afișați o săgeată cu Evidențiere}
menuText L OptionsMovesHighlightLastMoveNag "Afișați simbolurile de adnotare" 0
menuText L OptionsMovesHighlightLastMoveEval "Afișați simbolurile de evaluare" 0
menuText L OptionsMoves "Mișcări" 0 {Mutați opțiunile de intrare}
menuText L OptionsGamelist "Lista de jocuri" 0 {Opțiuni pentru lista de jocuri}
menuText L OptionsMovesAnimate "Timp de animație" 1 \
  {Setați durata de timp folosită pentru a anima mișcările}
menuText L OptionsMovesDelay "Întârziere redare automată..." 1 \
  {Setați întârzierea pentru modul de redare automată}
menuText L OptionsMovesCoord "Coordonate Mutare Intrare" 0 \
  {Acceptați intrarea de mutare în stilul de coordonate (de exemplu, „g1f3”)}
menuText L OptionsMovesSuggest "Afișați mișcările sugerate" 0 \
  {Activați/dezactivați sugestia de mutare}
menuText L OptionsShowVarPopup "Afișați fereastra de variante" 0 {Activați/dezactivați afișarea unei ferestre de variații}
menuText L OptionsRepetitionAlert "Alerte de repetare" 0 {Cum se anunță o poziție repetată}
menuText L OptionsRepetitionOff "Oprit" 0 {Nu anunța repetări}
menuText L OptionsRepetitionBanner "Banner" 0 {Afișați un banner care nu blochează care se estompează de la sine}
menuText L OptionsRepetitionDialog "Dialog pop-up" 0 {Afișează un dialog modal care trebuie respins}
translate L RepetitionTwice {repetare de 2 ori}
translate L RepetitionThreefold {Remiză - Repetiție de 3 ori}
menuText L OptionsMovesSpace "Adăugați spații după numărul de mutare" 0 {Adăugați spații după numărul de mutare}
menuText L OptionsMovesEngineMoveNumbers "Mutați numerele în fereastra motorului" 0 {Afișați numerele de mișcare pe liniile ferestrei Motor}
menuText L OptionsMovesLichess "Format Lichess/ChessBase pentru adnotări" 0 {Utilizați formatul Lichess/ChessBase pentru marcajele pătrate și săgețile}
menuText L OptionsMovesKey "Finalizarea tastaturii" 0 \
  {Activați/dezactivați completarea automată a mutațiilor de la tastatură}
menuText L OptionsMovesShowVarArrows "Afișați săgețile pentru variații" 0 {Activați/dezactivați săgețile care arată mișcările în variații}
menuText L OptionsMovesShowEngineVariationArrows "Afișați săgețile pentru variațiile de motor" 0 {Porniți/opriți săgețile care arată liniile de variație ale motorului în modul multiPV}
menuText L OptionsMovesGlossOfDanger "Luciu de pericol cu ​​coduri de culoare" 0 {Activați/dezactivați luciul de pericol cu ​​coduri de culoare}
translate L OptionsGlistWheelRows {Rânduri pe crestătură de roată}
translate L OptionsMovesTreeDepth {Adâncimea de mutare a ferestrei arborelui implicit}
translate L OptionsMovesEnginePvLength {Lungimea afișajului motorului PV}
translate L OptionsMovesEngineHistory {Afișează istoricul căutărilor motorului}
menuText L OptionsNumbers "Format de număr" 0 {Selectați formatul numărului}
menuText L OptionsTheme "Temă" 0 {Schimbați aspectul interfeței}
menuText L OptionsWindows "Windows" 0 {Opțiuni de fereastră}
menuText L OptionsSounds "Sunete" 2 {Configurați sunetele anunțului de mutare}
menuText L OptionsResources "Resurse..." 0 {Alegeți fișierele de resurse și folderele}
menuText L OptionsWindowsDock "Ferestre de andocare" 0 {Ferestre de andocare (trebuie repornită)}
menuText L OptionsQuickFindBar "Afișați bara de căutare rapidă" 5 {Afișați sau ascundeți bara de căutare Quick Find din partea de sus a ferestrei principale}
menuText L OptionsWindowsSaveLayout "Salvați aspectul" 0 {Salvați aspectul}
menuText L OptionsWindowsRestoreLayout "Restaurați aspectul" 0 {Restaurați aspectul}
menuText L OptionsResetGeometry "Resetați geometria ferestrei" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText L OptionsLayoutDefault "1 (implicit)" 0
menuText L OptionsWindowsShowGameInfo "Afișează informații despre joc" 0 {Afișează informații despre joc}
menuText L OptionsWindowsAutoLoadLayout "Încărcați automat primul aspect" 0 {Încărcați automat primul aspect la pornire}
menuText L OptionsECO "Fișier ECO" 7 {Încărcați fișierul de clasificare ECO}
menuText L OptionsSpell "Fișier de verificare ortografică" 11 \
  {Încărcați fișierul de verificare ortografică Scid}
menuText L OptionsTable "Director de bază de tabele" 10 \
  {Selectați un fișier de bază de tabele; vor fi folosite toate bazele de tabele din directorul său}
menuText L OptionsRecent "Fișiere recente" 0 {Modificați numărul de fișiere recente afișate în meniul Fișier}
menuText L OptionsBooksDir "Directorul cărților" 0 {Setează directorul cărților de deschidere}
menuText L OptionsTacticsBasesDir "Directorul bazelor" 0 {Setează directorul bazelor de tactici (antrenament).}
menuText L OptionsPhotosDir "Director de fotografii" 0 {Setează directorul bazelor de fotografii}
menuText L OptionsThemeDir "Fișierul temei(e)."  0 {Încărcați un fișier de pachet temă GUI}
translate L OptionsThemeOmarchy {Urmăriți tema Omarchy}
menuText L OptionsSave "Opțiuni de salvare" 0 "Save all settable options to the file $::optionsFile"
menuText L OptionsAutoSave "Opțiuni de salvare automată la ieșire" 0 \
  {Salvați automat toate opțiunile când ieșiți din Scid}

# Help menu:
menuText L Help "Ajutor" 0
menuText L HelpContents "Cuprins" 0 {Afișați pagina de conținut de ajutor}
menuText L HelpIndex "Index" 0 {Afișați pagina de index de ajutor}
menuText L HelpGuide "Ghid rapid" 0 {Afișați pagina de ajutor pentru ghidul rapid}
menuText L HelpHints "Sugestii" 0 {Afișați pagina de ajutor cu sugestii}
menuText L HelpContact "Informații de contact" 1 {Afișați pagina de ajutor cu informații de contact}
menuText L HelpTip "Sfatul zilei" 0 {Afișați un sfat util Scid}
menuText L HelpStartup "Fereastra de pornire" 0 {Afișați fereastra de pornire}
menuText L HelpAbout "Despre" 0 {Informații despre ScidCommunity}
menuText L UpdateCheck "Verificați actualizările" 0 {Verificați o nouă versiune a scidCommunity}
translate L UpdateChecking "Se verifică actualizări..."
translate L UpdateUpToDate "Rulați cea mai recentă versiune a scidCommunity (%s)."
translate L UpdateAvailable "O nouă versiune a scidCommunity este disponibilă: %s\n\nÎn prezent rulați %s."
translate L UpdateDownloadInstall "Descărcați și instalați"
translate L UpdateViewRelease "Vedeți notele de lansare"
translate L UpdateNotNow "Nu acum"
translate L UpdateCheckFailed "scidCommunity nu a putut verifica actualizările. Vă rugăm să vă verificați conexiunea la internet și să încercați din nou."
translate L UpdateInstallConfirm "scidCommunity %s va fi descărcată și instalată.\n\nscidCommunity se va închide când descărcarea se termină, apoi rulează programul de instalare."
translate L UpdateDownloading "Se descarcă scidCommunity %s..."
translate L UpdateDownloaded "Descărcat %s"
translate L UpdateDownloadFailed "Descărcarea actualizării a eșuat. Vă rugăm să încercați din nou mai târziu."

# Toolbar tooltips:
menuText L RotateBoard "Rotiți placa" 0 {Rotiți placa}

# Game info box popup menu:
menuText L GInfoHideNext "Ascunde următoarea mișcare" 0
menuText L GInfoMaterial "Afișați valorile materiale" 0
menuText L GInfoFEN "Arată FEN" 5
menuText L GInfoMarks "Afișați pătrate și săgeți colorate" 5
menuText L GInfoWrap "Înfășurați linii lungi" 0
menuText L GInfoFullComment "Afișează comentariul complet" 10
menuText L GInfoPhotos "Afișați fotografii" 5
menuText L GInfoTBNothing "Baze de tabel: Nimic" 12
menuText L GInfoTBResult "Baze de tabele: numai rezultate" 12
menuText L GInfoTBAll "Baze de tabele: rezultat și cele mai bune mișcări" 19
menuText L GInfoDelete "(Anulați) ștergeți acest joc" 4
menuText L GInfoMark "(Anulați) marcați acest joc" 4
menuText L GInfoInformant "Configurați valorile informatorilor" 0

# General buttons:
translate L QuickFindShortcutHint {Ctrl+K}
translate L QuickFindCatAll {Toate}
translate L QuickFindCatCmd {Comenzi}
translate L QuickFindCatWin {Windows}
translate L QuickFindCatDb {Baze de date}
translate L QuickFindCatChess {Jocuri și ECO}
translate L QuickFindCatPlay {Play & Motoare}
translate L QuickFindCatPref {Preferințe}
translate L QuickFindCatHelp {Ajutor}
translate L QuickFindSecCmd {Comenzi și meniuri}
translate L QuickFindSecWin {Ferestre și panouri}
translate L QuickFindSecDb {Baze de date, fișiere și marcaje}
translate L QuickFindSecChess {Jocuri, jucători și deschideri (ECO)}
translate L QuickFindSecPlay {Motoare, joc și antrenament}
translate L QuickFindSecPref {Preferințe}
translate L QuickFindSecHelp {Ajutor}
translate L QuickFindPrefixCmd {> Comenzi}
translate L QuickFindPrefixWin {câștig: Windows}
translate L QuickFindPrefixDb {db: Baze de date}
translate L QuickFindPrefixEco {eco: Deschideri}
translate L QuickFindPrefixPlayer {jucător: Jucători}
translate L QuickFindPrefixGame {joc: Jocuri}
translate L QuickFindPrefixEng {ing: Motoare}
translate L QuickFindPrefixPref {prefer: Preferințe}
translate L QuickFindPrefixHelp {? Ajutor}
translate L QuickFindViewList {Listă}
translate L QuickFindViewGrid {Grilă}
translate L QuickFindShowMore {Afișați mai multe (+%d)}
translate L QuickFindShowLess {Arată mai puțin}
translate L QuickFindSuggested {Sugerat}
translate L QuickFindScopedPrefixes {Prefixe definite}
translate L QuickFindRecentSearches {Căutări recente}
translate L QuickFindClearHistory {Clar}
translate L QuickFindNoHistory {Fără căutări recente}
translate L QuickFindNoResults {Nu există articole care se potrivesc}
translate L QuickFindCountAll {%d rezultate}
translate L QuickFindCountTop {Top %d de %d}
translate L QuickFindEmptyHint {Nu s-au găsit potriviri. Încercați alt cuvânt cheie sau schimbați categoria.}
translate L QuickFindFooterHint {↑↓ Navigați · Introduceți Deschidere · Filtru filă · Esc Închidere}
translate L QuickFindBadgeOpen {Deschide}
translate L QuickFindFocusWindow {Focalizează sau arată}
translate L QuickFindOpenWindow {Deschide fereastra}
translate L QuickFindActive {Activ}
translate L QuickFindSearchGamesFmt {Căutați jocuri în baza de date actuală: %s}
translate L QuickFindSearchGamesSub {Filtrați baza de date curentă și deschideți Lista de jocuri}
translate L QuickFindUciEngine {Motor UCI · Porniți analiza}
translate L QuickFindReasonPlayMode {Modul de redare}
translate L QuickFindReasonNotRunning {Nu alerga}
translate L QuickFindReasonClipbase {Clipbase}
translate L QuickFindReasonReadOnly {Numai citire}
translate L QuickFindReasonNoGame {Niciun joc încărcat}
translate L QuickFindReasonEmptyDb {Baza de date goală}
translate L QuickFindReasonUnavailable {Indisponibil}

translate L LichessOpenExplore {Lichess OpenExplore}
translate L LichessTitle {Lichess Opening Explorer}
translate L LichessApiTokenReq {Token API Lichess (obligatoriu):}
translate L LichessDatabase {Baza de date:}
translate L LichessMasters {Maestrii}
translate L LichessGames {Jocuri cu Lichess}
translate L LichessPlayer {Player}
translate L LichessNumMoves {Numar de miscari:}
translate L LichessTopGames {Top jocuri:}
translate L LichessRecentGames {Meciuri recente:}
translate L LichessSinceYear {Din anul:}
translate L LichessUntilYear {Pana la an:}
translate L LichessSinceMonth {De la (AAAA-LL):}
translate L LichessUntilMonth {Până la (AAAA-LL):}
translate L LichessTimeControls {Controale timpului}
translate L LichessRatingGroups {Grupuri de evaluare}
translate L LichessPlayerName {Nume utilizator jucător:}
translate L LichessPlayerColor {Culoare jucător:}
translate L LichessWhite {Alb}
translate L LichessBlack {Negru}
translate L LichessGameModes {Moduri de joc}
translate L LichessRated {Evaluat}
translate L LichessCasual {Casual}
translate L LichessTokenRequired {Este necesar un simbol API Lichess.\n\nÎncepând cu martie 2026, Lichess necesită un simbol API pentru a accesa Opening Explorer. Vă rugăm să introduceți simbolul în câmpul „Lichess API Token” de mai sus.\n\nPuteți crea un simbol la: https://lichess.org/account/oauth/token}
translate L LichessPlayerRequired {Vă rugăm să introduceți un nume de utilizator Lichess pentru baza de date Player.}
translate L LichessQuerying {Se interogă Lichess Opening Explorer...}
translate L LichessFailedQuery {Nu s-a putut interoga Lichess Opening Explorer:\n%s}
translate L LichessPositionNotFound {Poziția nu a fost găsită în baza de date %s.\n\nAPI-ul a returnat:\n%s}
translate L LichessResultsTitle {Lichess Opening Explorer - Baza de date %s}
translate L LichessSummaryInfo {Total: %s jocuri |  Albul câștigă: %s (%s%%) |  Extrageri: %s (%s%%) |  Câștigări negre: %s (%s%%)}
translate L LichessNoGamesFound {Nu s-au găsit jocuri pentru această poziție.}
translate L LichessMoves {Mișcări:}
translate L LichessColMove {Mişcare}
translate L LichessColWhite {Alb}
translate L LichessColDraws {Remiză}
translate L LichessColBlack {Negru}
translate L LichessColTotal {Total}
translate L LichessColWinPct {Câştiga%}
translate L LichessColAvgRating {Evaluare medie}
translate L LichessColECO {ECO}
translate L LichessColOpening {Deschidere}
translate L LichessTopGamesTitle {Top jocuri:}
translate L LichessRecentGamesTitle {Jocuri recente:}
translate L LichessColWinner {Câştigător}
translate L LichessColWhiteRating {Evaluare W}
translate L LichessColBlackRating {B.Evaluare}
translate L LichessColDate {Data}
translate L LichessLoadGameConfirm {Încărcați jocul %s vs %s (ID: %s) în baza de clipuri?}
translate L LichessLoadGameTitle {Încărcați jocul}
translate L LichessFetchGameFailed {Nu s-a putut prelua jocul %s:\n%s}
translate L LichessGameNotFound {Jocul %s nu a fost găsit pe Lichess.}
translate L LichessImportFailed {Nu s-a putut importa jocul:\n%s}
translate L LichessGameLoaded {Jocul a fost încărcat cu succes în clipbase.}

# Lichess Puzzles
translate L LichessPuzzlesTitle {Puzzle-uri Lichess}
translate L LichessPuzzlesDailyTitle {Puzzle zilnic}
translate L LichessPuzzlesQuerying {Se interoghează puzzle-urile Lichess...}
translate L LichessPuzzlesFailed {Nu s-a putut interoga puzzle-urile Lichess:\n%s}
translate L LichessPuzzlesParseError {Nu s-au putut analiza datele puzzle-ului}
translate L LichessPuzzlesLoadError {Poziția puzzle-ului a eșuat}
translate L LichessPuzzlesSolve {rândul tău! Găsiți cea mai bună mișcare.}
translate L LichessPuzzlesCorrect {Bună mișcare!}
translate L LichessPuzzlesWrong {Nu asta este mișcarea -- încearcă altceva.}
translate L LichessPuzzlesBestMove {Cea mai bună mișcare!  Continuă...}
translate L LichessPuzzlesSolved {Puzzle rezolvat! Felicitări!}
translate L LichessPuzzlesPlaying {Rezolvarea puzzle-ului...}
translate L LichessPuzzlesStop {Stop}
translate L LichessPuzzlesNew {Puzzle nou}
translate L LichessPuzzlesHint {Obțineți un indiciu}
translate L LichessPuzzlesViewSolution {Vizualizați soluția}
translate L LichessPuzzlesHintMsg {Uită-te la piesa de pe %s.}
translate L LichessPuzzlesSolutionMsg {Soluție:\n%s}
translate L LichessPuzzlesDifficulty {Dificultate:}
translate L LichessPuzzlesDiffEasiest {Cel mai ușor}
translate L LichessPuzzlesDiffEasier {Mai ușor}
translate L LichessPuzzlesDiffNormal {Normal}
translate L LichessPuzzlesDiffHarder {Mai greu}
translate L LichessPuzzlesDiffHardest {Cel mai greu}
translate L LichessPuzzlesColor {Joacă ca:}
translate L LichessPuzzlesNextColor {Următoarea culoare a puzzle-ului:}
translate L LichessPuzzlesSideToMove {Partea de mișcare}
translate L LichessPuzzlesSolvedTitle {Puzzle rezolvat!}
translate L LichessPuzzlesTheme {Temă:}
translate L LichessPuzzlesMix {Mix sănătos}
translate L LichessPuzzlesId {ID puzzle}
translate L LichessPuzzlesPlays {Încercări}
translate L LichessPuzzlesThemes {Teme}
translate L LichessPuzzlesPerf {Tip}
translate L LichessPuzzlesClock {Ceas}
translate L LichessPuzzlesRated {Evaluat}
translate L LichessPuzzlesGame {Joc}
translate L LichessPuzzlesNoNew {Nu s-au găsit puzzle-uri noi pentru aceste setări.\n\nÎncercați să schimbați tema, dificultatea sau culoarea puzzle-ului.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate L ObuilderTitle {Deschiderea constructorului}
translate L ObuilderIntro {Adaugă jocului deschis, din poziția tablei, liniile esențiale de studiat. O bază de date de jocuri oferă mișcările: ale tale sunt cele pe care le aleg jucătorii puternici, ale adversarului sunt cele pe care probabil că le vei întâlni. Evaluările motorului noului Lichess le verifică și judecă unde se termină fiecare linie. Mișcările deja în joc rămân.}
translate L ObuilderRepertoire {Repertoriu}
translate L ObuilderLevel {Acoperire}
translate L ObuilderLevelTip {Câte dintre răspunsurile adversarului acoperă dosarul. Nu îți alege mișcările: Elo și stilul mediu ale adversarilor tăi o fac. Pregătire rapidă: câteva rânduri la care să te uiți înainte de un joc. Club: răspunsurile s-au întâlnit cel mai des. Turneu: un fișier din care să studiați și să jucați. Enciclopedic: și rarele răspunsuri. Fiecare alegere completează câmpurile Avansate.}
translate L ObuilderLevelDesc_quick {Doar răspunsurile principale, pentru a examina înainte de un joc: până la %s linii, %s se mută adânc}
translate L ObuilderLevelDesc_club {Răspunsurile pe care le veți întâlni cel mai des: până la %s linii, %s se mută adânc}
translate L ObuilderLevelDesc_tournament {De asemenea, răspunsurile mai puțin obișnuite, astfel încât puțini adversari să te poată surprinde: până la %s linii, %s se mișcă adânc}
translate L ObuilderLevelDesc_encyclopedic {Aproape tot ce se joacă, răspunsuri rare și: până la %s linii, %s se mișcă adânc}
translate L ObuilderLevel_quick {Pregătire rapidă}
translate L ObuilderLevel_club {Club}
translate L ObuilderLevel_tournament {turneu}
translate L ObuilderLevel_encyclopedic {Enciclopedic}
translate L ObuilderCustom {Personalizat}
translate L ObuilderOppElo {Elo mediu al adversarilor tăi}
translate L ObuilderOppEloHelp {Veți întâlni și jucători mai puternici? Creșteți Acoperirea, nu Elo.}
translate L ObuilderOppEloTip {Evaluarea medie a adversarilor la care vă așteptați: pentru un eveniment, evenimentul respectiv; altfel cel al adversarilor din ultimul an. Ea decide ambele părți. Răspunsurile lor sunt cântărite pe jocurile recente ale adversarilor la 200 de puncte de aceasta; cu cât acestea sunt mai puține, cu atât întreaga bază de date contează mai mult. Mișcările tale sunt cele alese de jucătorii cu cel puțin acest rating (de la 2400 în sus: de cel puțin 2400, peste care jocurile sunt prea puține). Dosarul ține și împotriva adversarilor mai puternici: ei îl părăsesc mai rar decât cei obișnuiți. 0 = fiecare adversar.}
translate L ObuilderStyle {Stilul mișcărilor tale}
translate L ObuilderStyle_main {Liniile principale}
translate L ObuilderStyleDesc_main {Mișcările jucate cel mai mult de jucătorii puternici}
translate L ObuilderStyleTip_main {La fiecare dintre mișcările tale, cea jucată cel mai des în jocurile în care partea ta este evaluată cel puțin cu Elo-ul adversarilor tăi (Avansat: Elo minim pentru mișcările mele).}
translate L ObuilderStyle_trending {Trending}
translate L ObuilderStyleDesc_trending {Ce aleg jucătorii puternici cel mai mult în ultimii ani}
translate L ObuilderStyleTip_trending {Mișcarea cu cea mai mare pondere în rândul jocurilor de jucători puternici din ultimii ani (Avansat: ultimii ani).}
translate L ObuilderStyle_sidelines {Pe margine}
translate L ObuilderStyleDesc_sidelines {Mișcări mai puțin jucate, dar sunet: surprind adversarul}
translate L ObuilderStyleTip_sidelines {O mutare cu 2-15% din jocuri care este cel puțin la fel de bună ca mișcarea principală: prin evaluarea cloud (în limita a 0,3 din cele mai bune) când există una, altfel un verde sau ! / !? carte mutare, altfel un scor corectat pentru numărul de jocuri și o performanță la fel de mare.}
translate L ObuilderStyle_sharp {Ascuțit}
translate L ObuilderStyleDesc_sharp {Poziții complexe și rezultate decisive}
translate L ObuilderStyleTip_sharp {Puține remize și un scor de cel puțin 45 %; regii turnați pe aripi opuse contează în favoarea ei.}
translate L ObuilderStyle_gambits {Gambite}
translate L ObuilderStyleDesc_gambits {Material oferit pentru inițiativă și dezvoltare}
translate L ObuilderStyleTip_gambits {De-a lungul celei mai jucate continuare, partea ta este de cel puțin un pion în jos în câteva jumătăți de mișcări; trebuie să aibă în continuare cel puțin 42 % și, cu evaluarea cloud, să nu fie mai rău de aproximativ -0,7.}
translate L ObuilderStyle_solid {Solid}
translate L ObuilderStyleDesc_solid {Poziții liniștite, schimburi și risc redus}
translate L ObuilderStyleTip_solid {Multe remize, un scor de cel puțin 48 % și piesele schimbate în câteva jumătăți de mișcări.}
translate L ObuilderStyleFallback {În pozițiile %s stilul nu a găsit nicio mișcare: liniile principale au fost folosite acolo.}
translate L ObuilderSources {Surse}
translate L ObuilderDatabase {Baza de date de referință}
translate L ObuilderDatabaseTip {Jocurile din care provin statisticile. Mai întâi se alege baza de date a unei ferestre Arbore deschise.}
translate L ObuilderDatabaseHelp {Esențial: fiecare mișcare și procent provine din jocurile sale. Cu cât este mai mare și mai recent, cu atât mai bine.}
translate L ObuilderBook {Carte}
translate L ObuilderBookTip {O carte OpenBook Rich (.obr) judecă mișcările: roșu și? /?! nu se aleg niciodata, verzi si ! / !? cele contează ca sunet pentru Sidelines. Orice carte, Polyglot (.bin) de asemenea, oferă ultima ta mutare a unei linii în care baza de date nu are jocuri.}
translate L ObuilderNoBook {Nicio carte}
translate L ObuilderOtherBook {Alte...}
translate L ObuilderNoBookHint {Jocurile și evaluarea cloud decid singure. Cel mai bun este o carte ChessBase .ctg, care marchează mișcările bune și rele (Instrumente: Convert CTG în OBR); fără unul, Elo2400.bin vine cu programul.}
translate L ObuilderObrHint {Mișcările pe care le marchează ca fiind proaste nu sunt niciodată alese, cele pe care le marchează ca fiind la fel de bune contează ca marginile sonore.}
translate L ObuilderBinHint {Se termină o linie în care baza de date nu are jocuri: Elo2400.bin cu ceea ce au ales jucătorii peste 2400. Cel mai bun este o carte ChessBase .ctg, care marchează și mișcările bune și rele: Instrumente: Convert CTG în OBR.}
translate L ObuilderBookMove {carte}
translate L ObuilderCloudEval {Evaluare lichess cloud}
translate L ObuilderCloudEvalHelp {O opinie a unui motor despre liniile laterale, Gambits și sfârșitul fiecărei linii. Pozițiile (FEN) sunt trimise la lichess.org.}
translate L ObuilderCloudEvalTip {Gratuit și fără cont. Folosit pentru calitatea Sidelines și Gambits, un simbol de evaluare la sfârșitul fiecărei linii și ultima ta mutare în care baza de date nu are jocuri. Pozițiile profunde lipsesc adesea; fără o rețea fișierul este construit oricum.}
translate L ObuilderEvalDown {Lichess nu a răspuns: fișierul a fost construit fără evaluarea cloud.}
translate L ObuilderEvalMove {evaluarea norului}
translate L ObuilderReplyStats {Scrie cât de des este redat fiecare răspuns}
translate L ObuilderReplyStatsHelp {Doar în cazul în care adversarul are mai multe răspunsuri, de exemplu: 3.Bc4 {Nf6 52%, Bc5 43% (52919 games)}}
translate L ObuilderReplyStatsTip {Un comentariu înainte de răspunsuri vă spune dintr-o privire cât de des este redat fiecare. Numerele sunt cele ale întregii baze de date în ziua build-ului, ca în fereastra Tree; ordinea este cea a liniilor, mai întâi răspunsurile cel mai probabil astăzi de la adversarii tăi (vezi Elo-ul lor): una care a depășit o replică jucată mai mult în trecut spune „recent înaintea”. Dezactivați-l pentru o notație mai curată, de exemplu dacă fișierul va intra într-o mască.}
translate L ObuilderAdvanced {Avansat}
translate L ObuilderOpt_pCutoff {Pragul de probabilitate}
translate L ObuilderOptHelp_pCutoff {Răspunsul unui adversar este inclus doar dacă cel puțin această cotă a jocurilor din poziția de start ajunge la ea. Lower = fișier mai mare.}
translate L ObuilderOptTip_pCutoff {Cota contează doar alegerile adversarului: propriile tale mișcări nu o reduc. Valoarea pregătirii rapide oferă câteva rânduri scurte, Tournament este un fișier al jucătorului de turneu.}
translate L ObuilderOpt_minGames {Jocuri minime}
translate L ObuilderOptHelp_minGames {O replică jucată în mai puține jocuri nu intră: prea puține pentru a deosebi un obicei de întâmplare.}
translate L ObuilderOptTip_minGames {Numărate în întreaga bază de date de referință. Cea mai jucată răspuns este excepția: linia continuă cu ea până la jocurile minime pentru mișcările tale.}
translate L ObuilderOpt_minGamesMine {Jocuri minime pentru mișcările tale}
translate L ObuilderOptHelp_minGamesMine {Una dintre mișcările tale este candidată doar dacă jucătorii puternici au jucat-o de cel puțin atât de multe ori. Cu mai puține jocuri, o linie se oprește.}
translate L ObuilderOptTip_minGamesMine {Dacă nicio mișcare nu ajunge la el printre jocurile jucătorilor puternici, se folosesc toate jocurile din baza de date.}
translate L ObuilderOpt_maxPly {Adâncime maximă}
translate L ObuilderOptHelp_maxPly {Mișcări pe jumătate dincolo de poziția inițială.}
translate L ObuilderOptTip_maxPly {O linie care se oprește la rândul tău încă primește mișcarea ta la sfârșit.}
translate L ObuilderOpt_maxLines {Linii maxime}
translate L ObuilderOptHelp_maxLines {O limită la numărul de linii: cele mai probabile sunt păstrate.}
translate L ObuilderOptTip_maxLines {Liniile sunt crescute mai întâi din poziția cea mai probabilă, astfel încât capacul le taie pe cele mai rare oriunde s-ar afla.}
translate L ObuilderOpt_maxReplies {Răspunsuri pe poziție}
translate L ObuilderOptHelp_maxReplies {Câți răspunsuri adversarul cel mult pentru fiecare poziție.}
translate L ObuilderOptTip_maxReplies {Cele mai jucate răspunsuri vin pe primul loc.}
translate L ObuilderOpt_myAlternatives {Alternativele tale}
translate L ObuilderOptHelp_myAlternatives {Alte alegeri pentru partea ta, lângă mișcarea ta principală.}
translate L ObuilderOptTip_myAlternatives {0 = o singură mișcare. O alternativă începe cu probabilitatea înmulțită cu greutatea de mai jos, astfel încât liniile sale sunt mai scurte.}
translate L ObuilderOpt_altFactor {Greutatea alternativelor}
translate L ObuilderOptHelp_altFactor {Între 0 și 1: cu cât sunt mai mici, cu atât liniile celei de-a doua opțiuni sunt mai scurte.}
translate L ObuilderOptTip_altFactor {Probabilitatea unei alternative este probabilitatea poziției înmulțită cu această pondere.}
translate L ObuilderOpt_theoryElo {Elo minim pentru mișcările mele}
translate L ObuilderOptHelp_theoryElo {Mișcările tale sunt alese din jocurile jucătorilor evaluați cel puțin așa. 0 = Elo-ul adversarilor tăi.}
translate L ObuilderOptTip_theoryElo {Cu 0 urmează Elo-ul mediu al adversarilor tăi, până la 2400. Scrie un număr pentru a învăța de la jucători mai puternici decât cei pe care îi întâlnești.}
translate L ObuilderOpt_trendYears {Ultimii ani}
translate L ObuilderOptHelp_trendYears {Câți ani din ultimii contează ca actuali, pentru răspunsurile adversarului și pentru stilul Trending.}
translate L ObuilderOptTip_trendYears {Numărat înapoi din anul curent. Moda se schimbă: o replică obișnuită cu douăzeci de ani în urmă s-ar putea cu greu să fie îndeplinită astăzi.}
translate L ObuilderOpt_modelGames {Jocuri model}
translate L ObuilderOptHelp_modelGames {Încheie fiecare linie cu un joc din care să înveți, câștigat alături de tine (o remiză în care nicio victorie nu valorează prea mult).}
translate L ObuilderOptTip_modelGames {Preferați jucătorii puternici, mai ales de partea dumneavoastră și împotriva unui adversar nu mult mai slab, și ultimii ani. Un joc pierdut nu este afișat niciodată.}
translate L ObuilderOpt_extendMain {Continuați rândurile}
translate L ObuilderOptHelp_extendMain {Sub prag, o linie continuă cu cel mai ascultat răspuns, în loc să se oprească.}
translate L ObuilderOpt_extendFloor {Cât de departe continuă liniile}
translate L ObuilderOptHelp_extendFloor {O linie trece sub prag, în timp ce probabilitatea sa este cel puțin această cotă a pragului.}
translate L ObuilderOptTip_extendFloor {Liniile rare încep mai aproape de el și se termină mai devreme decât cele principale. Mai mare = linii mai scurte; 0 = până la adâncimea maximă.}
translate L ObuilderOptTip_extendMain {Pragul decide apoi unde se ramifică fișierul; liniile continuă o perioadă, cu atât sunt mai probabile.}
translate L ObuilderCriticals {Adăugați răspunsuri rare, dar periculoase}
translate L ObuilderCriticalsHelp {Capcane, mișcări răspunsul tău natural nu se descurcă, greșeli de pedepsit: o linie scurtă, marcată cu „Delnic” sau „Greșeală”}
translate L ObuilderCriticalsTip {O capcană (cine o joacă are scoruri peste ratingul lor), o replică în care răspunsul tău natural eșuează, un răspuns cu un singur răspuns bun sau o greșeală care merită pedepsită (o victorie rapidă, nu evidentă, sau o poziție clară). Ultimele două au nevoie de evaluarea cloud.}
translate L ObuilderCritTrap {Tricky: jucătorii săi punctează %s Elo peste ratingul lor}
translate L ObuilderCritNatural {Delicat: scorurile naturale %s %s%%, [%s %s%%}
translate L ObuilderCritOnly {Tricky: numai %s tine}
translate L ObuilderCritError {Greșeală: pedepsește-o (%s)}
translate L ObuilderRareLevel {Rare la nivelul tău: %s%% dintre jocurile recente de la %s-%s, %s%% din toate jocurile}
translate L ObuilderRareNow {Acum rar: %s%% a jocurilor recente, %s%% dintre toate jocurile}
translate L ObuilderStyled {Stil: %s}
translate L ObuilderRefMain {Liniile principale: %s%%, %s jocuri}
translate L ObuilderRefBest {Cel mai bun motor: %s, %s înaintea următoarei mișcări la adâncime %s}
translate L ObuilderRefOtb {Cel mai bun de pe tablă: scoruri %s%% mai mult decât prevăd evaluările jucătorilor, în comparație cu celelalte mișcări (%s jocuri)}
translate L ObuilderBuild {Construi}
translate L ObuilderSearching {Se caută în baza de date...}
translate L ObuilderProgress {Poziții: %s, linii: %s}
translate L ObuilderCancelled {Anulat: nu a fost adăugat nimic la joc}
translate L ObuilderMoved {Tabla s-a schimbat în timpul construcției: nu a fost adăugat nimic la joc}
translate L ObuilderSummary {Acum în joc: %s linii, %s miscari, %s pe jumătate se mișcă adânc}
translate L ObuilderFromStart {Din pozitia de start}
translate L ObuilderGames {%s jocuri}
translate L ObuilderAhead {recent înaintea %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate L WoodpeckerTitle {Metoda ciocănitoarei}
translate L WoodpeckerColName {Set}
translate L WoodpeckerColExercises {Exerciții}
translate L WoodpeckerColCycle {Ciclu}
translate L WoodpeckerColProgress {Acest ciclu}
translate L WoodpeckerColLast {Ultima sesiune}
translate L WoodpeckerColDays {Zile}
translate L WoodpeckerColTime {Rezolvarea timpului}
translate L WoodpeckerColResults {rezolvat/esuat}
translate L WoodpeckerColPct {Scor}
translate L WoodpeckerColDate {Data}
translate L WoodpeckerColDuration {Durată}
translate L WoodpeckerColPoints {Puncte}
translate L WoodpeckerNew {Set nou...}
translate L WoodpeckerOpenDatabase {Deschideți baza de date puzzle}
translate L WoodpeckerTrain {Tren}
translate L WoodpeckerEvaluate {Evalua...}
translate L WoodpeckerStats {Statistici}
translate L WoodpeckerDelete {Şterge}
translate L WoodpeckerContinue {Continuați (Enter)}
translate L WoodpeckerSessionOptions {Sesiune}
translate L WoodpeckerAutoPause {Pauza dupa fiecare exercitiu}
translate L WoodpeckerNoIdlePause {Nu face pauză când este inactiv (ceasul continuă să funcționeze)}
translate L WoodpeckerPausedAfter {Întrerupt după exercițiu. Treceți prin soluție, apoi apăsați Continuare (Enter).}
translate L WoodpeckerPause {Pauză}
translate L WoodpeckerResume {Relua}
translate L WoodpeckerEnd {Încheiați sesiunea}
translate L WoodpeckerNoSets {Nu este încă setată: apăsați Set nou pentru a începe cu puzzle-urile incluse în Scid, pentru a descărca mai multe de pe Lichess sau pentru a folosi o carte PGN.}
translate L WoodpeckerUnrated {%d de %d exercițiile nu au! / !! note: evaluați setul pentru a câștiga acele bonusuri (sesiunile anterioare sunt și ele remarcate).}
translate L WoodpeckerCycleOver {Ciclu %d este completă. Odihnește-te până %s, apoi începe următorul ciclu, cu jumătate de zile.}
translate L WoodpeckerCycleLine {Ciclu %d: %d/%d făcut, %d zile planificate, termen %s.}
translate L WoodpeckerQuotaLine {Astăzi: %d de %d exercitii.}
translate L WoodpeckerQuotaRaised {Sunteți puțin în urmă: ținta de astăzi este %d în loc de %d.}
translate L WoodpeckerDeadlineMoved {După pauză, termenul a trecut %d zile, la %s; obiectivul zilnic este %d.}
translate L WoodpeckerOverStretch {Ciclul a atins de două ori durata planificată: termenul limită rămâne la %s și obiectivul zilnic este %d.}
translate L WoodpeckerDeleteAsk {Ștergeți setul „%s” cu baza de date și statisticile sale?}
translate L WoodpeckerNewTitle {Set de ciocănitoare nou}
translate L WoodpeckerName {Nume}
translate L WoodpeckerFromLichess {Puzzle-uri de la Lichess}
translate L WoodpeckerFromPuzzles {Puzzle-uri incluse cu Scid (puzzle-uri clasificate Lichess)}
translate L WoodpeckerAdvanced {Avansat}
translate L WoodpeckerUseLichess {Obțineți puzzle-uri de la Lichess în loc de seturile incluse}
translate L WoodpeckerPicking {Alegerea puzzle-urilor...}
translate L WoodpeckerShortAsk {Numai %d al %d puzzle-urile cerute sunt lăsate la nivelul tău printre cele incluse în Scid.

Descărcați celălalt %d de la Lichess?

Nu: setul este creat cu puzzle-urile găsite.}
translate L WoodpeckerNoPuzzles {Nu a mai rămas niciun puzzle pentru acest nivel, temă și latură.}
translate L WoodpeckerCount {Exerciții}
translate L WoodpeckerDifficulty {Dificultate}
translate L WoodpeckerTheme {Temă}
translate L WoodpeckerThemeMix {Mixt (recomandat)}
translate L WoodpeckerColor {Latura}
translate L WoodpeckerColor_both {ambele}
translate L WoodpeckerColor_white {Alb}
translate L WoodpeckerColor_black {Negru}
translate L WoodpeckerToken {Jeton de lichess}
translate L WoodpeckerFromFile {Baza de date PGN sau Scid (de exemplu, o carte)}
translate L WoodpeckerFileHelp {Fiecare joc care începe dintr-o poziție de pregătire devine un exercițiu: linia sa principală este soluția, variațiile sunt ignorate. Al autorului! si!! sunt păstrate.}
translate L WoodpeckerDays1 {Primul ciclu (zile)}
translate L WoodpeckerRestDays {Odihnă între cicluri (zile)}
translate L WoodpeckerDaysHelp {Fiecare ciclu ulterior primește jumătate din zilele celui precedent: scopul este de a reduce la jumătate timpul de rezolvare pentru fiecare ciclu.}
translate L WoodpeckerLoad {Despre %d exercitii pe zi pt %d zile.}
translate L WoodpeckerLoadOneDay {Toate %d exerciții într-o singură zi.}
translate L WoodpeckerLoadLeft {Despre %d exerciții pe zi pentru %d zile rămase.}
translate L WoodpeckerCircle {Cercul interior...}
translate L WoodpeckerCircleTitle {Cercul interior}
translate L WoodpeckerCircleIntro {Nu este suficient timp pentru întregul set? Păstrează doar primele sale exerciții: ele devin ciclul tău, pe care să-l repeți de câte ori vrei, cu zilele și statisticile obișnuite de odihnă. Nu se șterge nimic: celelalte exerciții așteaptă până te decizi ce să faci cu ele.}
translate L WoodpeckerCircleSize {Exerciții în cerc}
translate L WoodpeckerCircleOf {de %d}
translate L WoodpeckerCircleDaysLeft {Zile rămase în ciclu %d}
translate L WoodpeckerCircleDaysNext {Zile pentru ciclu %d}
translate L WoodpeckerCircleRest {Celelalte %d exercitii:}
translate L WoodpeckerCircleKeep {Păstrați-i blocați în acest set}
translate L WoodpeckerCircleMove {Mutați-le într-un set nou acum}
translate L WoodpeckerCircleGive {Dă-le înapoi la puzzle-urile incluse}
translate L WoodpeckerCircleKeepHelp {Recomandat. Ei rămân în platou cu ei! si!! și sunt lăsate în afara ciclurilor. Deschide-le mai târziu cu Cercul interior...: vin apoi după cerc.}
translate L WoodpeckerCircleMoveHelp {Ei devin un set al lor, antrenat pe propriul program; acest set păstrează doar cercul.}
translate L WoodpeckerCircleGiveHelp {Ei părăsesc acest set definitiv, iar un nou set îi poate atrage din nou. Statisticile tale despre ele rămân.}
translate L WoodpeckerCircleOpenNow {Acest ciclu termină cercul, apoi continuă cu exercițiile deschise %d. Fiecare ciclu ulterior păstrează această ordine: mai întâi cercul, apoi ceilalți.}
translate L WoodpeckerCircleOpenNext {Din ciclul %d fiecare ciclu are toate exercițiile %d: mai întâi cercul, apoi cele deschise.}
translate L WoodpeckerCircleNewName {Numele noului set}
translate L WoodpeckerCircleStart {Începe cercul}
translate L WoodpeckerCircleState {Acest set antrenează un cerc interior: primul %d exercitii. Celelalte %d sunt blocate. Ce ar trebui să se întâmple cu ei?}
translate L WoodpeckerCircleOpenHere {Deschide-le în acest set, după cerc}
translate L WoodpeckerCircleOpenMove {Mutați-le într-un set nou}
translate L WoodpeckerCircleOpenGive {Dă-le înapoi la puzzle-urile incluse}
translate L WoodpeckerCircleOpen {Deschide}
translate L WoodpeckerCircleGiveAsk {Da %d exerciții înapoi la puzzle-urile incluse? Ei părăsesc acest set definitiv (statisticile dvs. rămân), iar un nou set îi poate atrage din nou.}
translate L WoodpeckerCirclePart {%s, partea 2}
translate L WoodpeckerCircleNote {Cercul interior: antrenezi primele %d exerciții; %d mai multe sunt blocate (cercul interior... pentru a le deschide).}
translate L WoodpeckerCircleNone {Acest ciclu are prea puține exerciții pentru un cerc interior.}
translate L WoodpeckerCircleMoved {%d exerciții mutate în noul set "%s".}
translate L WoodpeckerDanger {Zona de pericol}
translate L WoodpeckerReset {Resetează statisticile...}
translate L WoodpeckerResetTitle {Resetați statisticile}
translate L WoodpeckerResetAsk {Începe"%s" din nou din ciclul 1, parca ar fi nou?

Statisticile dvs. de până acum (%d exercițiile jucate) sunt arhivate în folderul setului, nu sunt șterse: „Restore statistics” le readuce. Exercițiile și lor! si!! stați așa cum sunt. Un cerc interior este eliminat, astfel încât ciclul este din nou întregul set.}
translate L WoodpeckerResetDo {Resetați}
translate L WoodpeckerRestore {Restabiliți statisticile pentru %s...}
translate L WoodpeckerRestoreAsk {Aduceți înapoi statisticile puse deoparte pe %s?}
translate L WoodpeckerRestoreSwap {Cele curente (%d exerciții jucate) sunt puse deoparte în locul lor, astfel încât să puteți comuta înapoi.}
translate L WoodpeckerCreate {Crea}
translate L WoodpeckerBadNumber {Nu este un număr valid: %s}
translate L WoodpeckerNoDifficulty {Alegeți cel puțin o dificultate și un număr de exerciții.}
translate L WoodpeckerDownloading {Se descarcă puzzle-uri de pe Lichess...}
translate L WoodpeckerBuilding {Construirea bazei de date a setului...}
translate L WoodpeckerCreateFailed {Setul nu a putut fi creat:
%s}
translate L WoodpeckerCreated {Setul creat: %d exercitii.}
translate L WoodpeckerFewer {Lichess a dat %d dintre %d puzzle-uri cerute.}
translate L WoodpeckerNoFile {Nu se poate citi %s}
translate L WoodpeckerSkipped {%d jocurile au fost omise (nicio poziție de configurare sau nicio mișcare).}
translate L WoodpeckerMarksIncluded {Cheia se mișcă! si!! sunt deja marcate, așa că puteți începe. Puteți evalua în continuare setul cu propriul motor din meniul său.}
translate L WoodpeckerEvalRecommended {Evaluați-l acum cu recenzia? Recomandat cu tărie: marchează mișcările cheie! și !!, care câștigă puncte bonus. Durează aproximativ o secundă per exercițiu și poate fi făcut și mai târziu.}
translate L WoodpeckerLevel_easiest {Cel mai usor}
translate L WoodpeckerLevel_easier {Mai uşor}
translate L WoodpeckerLevel_normal {Normal}
translate L WoodpeckerLevel_harder {Mai tare}
translate L WoodpeckerLevel_hardest {Cel mai greu}
translate L WoodpeckerEvalBusy {Se execută deja o evaluare.}
translate L WoodpeckerSomeAnnotated {Adnotările sunt deja prezente pe %d dintre exercițiile %d]. Completați-le pe celelalte cu recenzia sau suprascrieți totul cu recenzia?}
translate L WoodpeckerComplete {Completați cu recenzia}
translate L WoodpeckerOverwrite {Suprascrie cu recenzia}
translate L WoodpeckerAllAnnotated {Toate exercițiile %d sunt deja adnotate, deci revizuirea este opțională. Suprascrieți notele autorului cu cele ale recenziei?}
translate L WoodpeckerKeep {Păstrați adnotările}
translate L WoodpeckerEvaluating {Evaluarea setului...}
translate L WoodpeckerEvalPhase_deep {Revizuire: căutarea soluțiilor}
translate L WoodpeckerEvalPhase_shallow {Recenzie: care mișcări sunt evidente}
translate L WoodpeckerEvalPhase_write {Scrierea semnelor}
translate L WoodpeckerEvalDone {Evaluare facuta: %d exerciții; %d miscari marcate! şi %d marcat !!, din %d se mișcă pentru a găsi.}
translate L WoodpeckerNoEngine {Nu este configurat niciun motor UCI (Instrumente > Motoare).}
translate L WoodpeckerEvalAsk {Evaluați %d exerciții cu acest motor:}
translate L WoodpeckerOtherMode {Un alt antrenament sau joc este folosirea tablei.}
translate L WoodpeckerDatabaseBusy {Baza de date a setului nu poate fi citită în timp ce un alt joc sau antrenament utilizează tabla. Termină, apoi încearcă din nou.}
translate L WoodpeckerDatabaseUnsaved {Baza de date a setului are modificări nesalvate. Salvați-le sau aruncați-le înainte de a continua.}
translate L WoodpeckerNoSlot {Nu există slot gratuit pentru baze de date pentru sesiune: închideți o bază de date și încercați din nou.
(%s)}
translate L WoodpeckerRestAsk {Zilele de odihnă se termină %s. Începe ciclul %d oricum?}
translate L WoodpeckerUnratedShort {%d exercițiile nu sunt evaluate: acolo contează doar linia.}
translate L WoodpeckerRes1 {rezolvate}
translate L WoodpeckerRes2 {a eșuat}
translate L WoodpeckerPaceHead {Medie}
translate L WoodpeckerPacePer {pe exercițiu}
translate L WoodpeckerPaceTarget {ţintă %s s}
translate L WoodpeckerCardStreak {Streak}
translate L WoodpeckerCardPoints {Puncte}
translate L WoodpeckerCardDeadline {Termen limită}
translate L WoodpeckerStreakSub {curat la rand}
translate L WoodpeckerPointsSub {a posibilului}
translate L WoodpeckerDaysLeft {zile rămase}
translate L WoodpeckerExercise {Exercita %d de %d}
translate L WoodpeckerWhiteToMove {Alb să se miște}
translate L WoodpeckerBlackToMove {Negru să se miște}
translate L WoodpeckerYourMove {Mișcarea ta.}
translate L WoodpeckerSolved {Rezolvat!}
translate L WoodpeckerFailed {A eșuat.}
translate L WoodpeckerPoints {+%s / %s}
translate L WoodpeckerNoMarks {(neevaluat: nu ! / !! bonus încă)}
translate L WoodpeckerQuotaDone {Obiectivul de azi atins! Continuați sau terminați sesiunea.}
translate L WoodpeckerSolutionShown {Treceți prin soluția de pe tablă sau de pe card, apoi apăsați Enter.}
translate L WoodpeckerPaused {Întrerupt.}
translate L WoodpeckerAutoPaused {Întrerupt: fără mișcare timp de două minute. Timpul de plecare nu contează.}
translate L WoodpeckerSessionOver {Sesiune terminată}
translate L WoodpeckerCycleComplete {Ciclu %d complet!}
translate L WoodpeckerSumDate {Data}
translate L WoodpeckerSumDuration {Durată}
translate L WoodpeckerSumExercises {Exerciții finalizate}
translate L WoodpeckerSumPoints {%s de %s puncte}
translate L WoodpeckerSumAvg {Media pe exercițiu}
translate L WoodpeckerSumQuota {Ținta de azi}
translate L WoodpeckerSumCompare {Față de ciclul anterior: %d Mai repede, %d Mai lent, %d erori remediate, %d noi erori.}
translate L WoodpeckerSumReview {Pentru a revizui: exerciții %s}
translate L WoodpeckerCyclesTitle {Cicluri}
translate L WoodpeckerSessionsTitle {Sesiuni}
translate L WoodpeckerStatsNote {Punctele folosesc notele de evaluare %d. Sesiunile anterioare sunt renotate cu aceleași note, astfel încât ciclurile se compară în mod echitabil.}
translate L WoodpeckerNoData {Niciun ciclu încă}
translate L WoodpeckerChartLegend {bare: timp de rezolvare punctat: țintă (ciclul anterior înjumătățit)}
translate L WoodpeckerTagline {Rezolvați același set din nou și din nou, mai repede de fiecare dată.}
translate L WoodpeckerExit {Părăsiți sesiunea}
translate L WoodpeckerMore {Mai multe exerciții}
translate L WoodpeckerToday {Astăzi}
translate L WoodpeckerCycleShort {Ciclu %d}
translate L WoodpeckerDaysPlanned {%d zile planificate}
translate L WoodpeckerExercisesShort {exercitii}
translate L WoodpeckerDeadline {Termen limită %s}
translate L WoodpeckerHidden {Soluția va apărea aici.}
translate L WoodpeckerSumCycle {Ciclu}
translate L WoodpeckerTokenSave {Salvați și verificați}
translate L WoodpeckerTokenCreate {Creați un token (puzzle de domeniu: citiți)}
translate L WoodpeckerTokenOk {✓ Token funcționează: %s.}
translate L WoodpeckerTokenRating {Evaluare puzzle %s.}
translate L WoodpeckerTokenNoScope {Acest simbol nu are puzzle: citiți domeniul de aplicare: creați unul cu linkul de mai sus.}
translate L WoodpeckerTokenInvalid {Lichess nu cunoaște acest simbol.}
translate L WoodpeckerTokenUnchecked {Jetonul nu a putut fi verificat (nici o conexiune?). Va fi folosit așa cum este.}
translate L WoodpeckerTokenChecking {Se verifică jetonul...}
translate L WoodpeckerTokenMissing {Nici un simbol? Funcționează și, cu ratingul puzzle introdus mai sus (profil Lichess, Puzzles). Descărcarea este mai lentă și pot apărea puzzle-uri pe care le-ați rezolvat deja pe Lichess; cu un jeton este mai rapid.}
translate L WoodpeckerPreset_automatic {automat (mai usor)}
translate L WoodpeckerPreset_standard {Standard (recomandat)}
translate L WoodpeckerPreset_challenge {Provocator}
translate L WoodpeckerPreset_tough {Dur (mai ales peste nivelul tău)}
translate L WoodpeckerPreset_custom {Personalizat...}
translate L WoodpeckerPresetHelp_automatic {În mare parte tactici simple, pentru a le vedea deodată: primul scop al cărții.}
translate L WoodpeckerPresetHelp_standard {Cu un sfert mai ușor, cel mai mult în jurul nivelului dvs., câteva mai greu - proporția dintre secțiunile Ușoare și Intermediare ale cărții.}
translate L WoodpeckerPresetHelp_challenge {În jurul și peste nivelul tău, pentru jucători puternici (cum ar fi secțiunea Avansată a cărții).}
translate L WoodpeckerPresetHelp_tough {În mare parte mult peste nivelul tău, pentru jucătorii puternici care vor să se întindă.}
translate L WoodpeckerPresetHelp_custom {Alegeți singur cota fiecărui nivel de Lichess.}
translate L WoodpeckerPresetRating {Nivelurile sunt raportate la evaluarea puzzle-ului dvs. Lichess (%s).}
translate L WoodpeckerPresetNoRating {Nivelurile sunt relativ la evaluarea puzzle-ului dvs. Lichess.}
translate L WoodpeckerRatingAsk {Evaluarea puzzle-ului tău Lichess}
translate L WoodpeckerBadRating {Introduceți evaluarea puzzle-ului dvs. Lichess (400-3200): este în profilul dvs. Lichess, sub Puzzle-uri.}
translate L WoodpeckerPresetStated {Nivelurile sunt raportate la evaluarea pe care ați introdus-o (%s).}
translate L WoodpeckerDataDir {Dosarul de date Woodpecker Method (gol: al lui Scid)}
translate L WoodpeckerNoDataDir {Dosarul de date Woodpecker nu poate fi găsit:\n%s\n\nUnitatea este conectată? Dosarul este setat în Opțiuni > Resurse.}
translate L WoodpeckerDataDirMove {%d Seturile de ciocănitoare sunt în dosarul de date anterior:\n%s\n\nLe mutați în cel nou?\n%s\n\nNu: noul folder începe gol și seturile rămân acolo unde sunt.}
translate L WoodpeckerDataDirHasSets {Noul folder de date conține deja seturi %d (sincronizate de la alt computer?):\n%s\n\nScid le folosește. Seturile dosarului anterior rămân în:\n%s}

# Board screenshot
menuText L ToolsScreenshot "Captură de ecran de la bord" 0 \
  {Salvați poziția curentă a panoului ca imagine PNG}
translate L ScreenshotTitle {Captură de ecran de la bord}
translate L ScreenshotFileType {imagini PNG}
translate L ScreenshotOverwrite {Un fișier cu acest nume există deja. Îl suprascrieți?}
translate L ScreenshotError {Captura de ecran nu a putut fi salvată.}
translate L ScreenshotSaved {Captură de ecran pe tablă salvată:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText L ToolsPublishLichessStudy "Publicați jocul curent în Lichess Studiați..." 0 \
  {Publicați jocul curent ca un nou capitol al unuia dintre studiile dvs. Lichess.}
translate L LichessStudyTitle {Publicați în Lichess studiu}
translate L LichessStudyToPublish {Pentru a publica: %s (un capitol pe joc)}
translate L LichessStudyToken {Jeton de lichess:}
translate L LichessStudyCreateToken {Creați un simbol (domenii study:read și study:write)}
translate L LichessStudySearch {Studiu de căutare:}
translate L LichessStudyChapterSettings {Setările capitolului}
translate L LichessStudyOrientation {Orientare:}
translate L LichessStudyOrientationAuto {Automat}
translate L LichessStudyAnalysisMode {Modul de analiză:}
translate L LichessStudyModeNormal {Analiza normala}
translate L LichessStudyModeConceal {Ascunde următoarele mișcări}
translate L LichessStudyModePractice {Exersează cu computerul}
translate L LichessStudyModeGamebook {Lecție interactivă}
translate L LichessStudyCreateNew {Sau creați un nou studiu}
translate L LichessStudyName {Nume:}
translate L LichessStudyVisibility {Vizibilitate:}
translate L LichessStudyVisPrivate {Privat}
translate L LichessStudyVisUnlisted {Nelistate}
translate L LichessStudyVisPublic {Public}
translate L LichessStudyCreateAndPublish {Creați și publicați}
translate L LichessStudyAddByLink {Studiul la care contribuiți (link):}
translate L LichessStudyUnnamed {Studiu %s}
translate L LichessStudyAddButton {Adăuga}
translate L LichessStudyReload {Reîncărcați lista}
translate L LichessStudyPublishButton {Publica}
translate L LichessStudyPublishGames {Publicați în Lichess studiu (%s)...}
translate L LichessStudyAddedByLink {adăugat prin link}

translate L LichessStudyNeedToken {Lipiți indicativul Lichess și apăsați „Salvare”.}
translate L LichessStudyLoading {Se încarcă studiile...}
translate L LichessStudyAccountStatus {Cont %s: %s studii. Alegeți unul și apăsați „Publicare”.}
translate L LichessStudyTokenInvalid {Indicatorul conține caractere nevalide: copiați-l din nou de pe Lichess.}
translate L LichessStudySaveTokenFirst {Salvați mai întâi jetonul Lichess.}
translate L LichessStudyChecking {Studiu de verificare %s...}
translate L LichessStudyPickStudy {Alegeți mai întâi un studiu din listă.}
translate L LichessStudyAddLinkPrompt {Lipiți linkul unui studiu, de ex. https://lichess.org/study/AbCd1234}
translate L LichessStudyNameLength {Numele studiului trebuie să aibă între 2 și 100 de caractere.}
translate L LichessStudyCreating {Se creează studiul „%s”...}
translate L LichessStudyCreateFailed {Nu s-a putut crea studiul "%s": %s\n\nNu a fost publicat nimic.}
translate L LichessStudyDbClosed {Baza de date nu mai este deschisă.}
translate L LichessStudyTooManyGames {Ai ales %s jocuri, dar un studiu Lichess rezistă cel mult %s capitole.}
translate L LichessStudyNoGame {Nu există niciun joc pe tablă.\n\nPentru a publica jocuri dintr-o bază de date, selectați-le din Lista de jocuri și folosiți meniul de clic dreapta.}
translate L LichessStudyNoUsername {Nu se poate citi numele de utilizator din răspunsul Lichess.}
translate L LichessStudyCurlNotFound {curl nu a fost găsit: este necesar pentru a vorbi cu Lichess.}
translate L LichessStudyGameNotFound {Joc %s nu a fost găsit în baza de date.}
translate L LichessStudyCannotRead {Nu se poate citi jocul %s: %s}

translate L LichessStudyFull {studiul este plin: un studiu Lichess conține cel mult %s capitole.}
translate L LichessStudyNoAnswer {Niciun răspuns de la Lichess: verificați-vă conexiunea la internet.}
translate L LichessStudy401 {Indicativ nevalid sau expirat (401).}
translate L LichessStudy403 {Permisiune refuzată (403): simbolului îi lipsesc domeniul de aplicare study:read/study:write sau nu puteți scrie în acest studiu.}
translate L LichessStudy404 {Studiul nu a fost găsit (404) sau este privat și nu sunteți membru.}
translate L LichessStudy429 {Prea multe solicitări către Lichess (429): așteptați un minut și încercați din nou.}
translate L LichessStudyHttpError {Lichess (HTTP %s): %s}
translate L LichessStudyUnexpected {Răspuns neașteptat de la Lichess (HTTP %s). %s}
translate L LichessStudyNetworkError {Eroare de rețea: %s}

translate L LichessStudyOvfFree {„%s” are doar %s capitole gratuite din %s (limita Lichess), dar doriți să publicați jocuri %s.}
translate L LichessStudyOvfFull {„%s” este plin: un studiu Lichess conține cel mult %s capitole.}
translate L LichessStudyOvfQuestion {%s\n\nCe vrei să faci?}
translate L LichessStudyOvfFirst {Publicați aici doar primele %s jocuri (%s nu vor fi publicate)}
translate L LichessStudyOvfSplit {Publicați primele %s jocuri aici și celelalte %s într-un nou studiu}
translate L LichessStudyOvfAllNew {Publicați toate jocurile %s într-un studiu nou}
translate L LichessStudyOvfName {Nou nume de studiu:}

translate L LichessStudyCancelled {Publicare anulată: nu a fost publicat nimic.}
translate L LichessStudyCheckingFree {Se verifică capitolele gratuite din „%s”...}
translate L LichessStudyPublishing {Publicare %s joc(e) la "%s„...}
translate L LichessStudyGamesNotPublished {Jocuri nu au fost publicate deoarece studiul este plin: %s.}
translate L LichessStudyEmptyNew {Noul studiu „%s” a fost creat, dar nu conține niciunul dintre jocuri (%s).}
translate L LichessStudyNothingPublished {Nu a fost publicat nimic.%s}
translate L LichessStudyReport {Creat %s de %s capitole (%s).%s\n\nDeschideți studiul în browser?}
translate L LichessStudyReportItem {%s in "%s"}
translate L LichessStudyNoChapters {Nu a fost creat niciun capitol.%s}
translate L LichessStudyReports {Rapoarte Lichess: %s}

translate L About {Despre}
translate L AboutConfigDir {Directorul de configurare: %s}
translate L Back {Înapoi}
translate L Apply {Aplicați}
translate L Browse {Răsfoiește}
translate L Cancel {Anula}
translate L Continue {Continua}
translate L Clear {Șterge}
translate L Close {Închide}
translate L Contents {Cuprins}
translate L Defaults {Valori implicite}
translate L InvertSearch {Căutare inversă}
translate L Delete {Şterge}
translate L Graph {Grafic}
translate L Help {Ajutor}
translate L Hide {Ascunde}
translate L Import {Import}
translate L Index {Index}
translate L LoadGame {Încărcați jocul}
translate L PgnOpenInViewer {Deschideți în PGN Viewer}
translate L MergeGame {Merge Game}
translate L MergeVariation {Merge Variation}
translate L MergeVariationIn {Merge Variation in}
translate L MergeGames {Jocuri de îmbinare}
translate L MergeIncludeVars {Includeți variații și comentarii}
translate L MergeUpToMove {Până la mutare:}
translate L MergeUnsavedGame {jocul deschis, încă nesalvat}
translate L MergeChooseGame {Alegeți jocul în care să vă îmbinați în listă.}
translate L MergeNothingNew {Acest joc are deja toate aceste mișcări.}
translate L Preview {Previzualizare}
translate L Revert {Reveni}
translate L Rename {Redenumiți}
translate L Save {Salva}
translate L Presets {Presetări}
translate L SavePreset {Salvați presetarea de căutare}
translate L PresetName {Nume presetat:}
translate L Search {Căutare}
translate L Stop {Stop}
translate L Store {Salvează}
translate L Update {Actualizare}
translate L ChangeOrient {Schimbați orientarea ferestrei}
translate L ShowIcons {Afișați pictograme}
translate L None {Nici unul}
translate L First {Primul}
translate L Current {Actual}
translate L Last {Ultimul}

# General messages:
translate L game {joc}
translate L games {jocuri}
translate L move {mişcare}
translate L moves {miscari}
translate L all {toate}
translate L Yes {Da}
translate L No {Nu}
translate L AreYouSure {esti sigur?}
translate L Both {ambele}
translate L King {Rege}
translate L Queen {Regină}
translate L Rook {Turn}
translate L Bishop {Nebun}
translate L Knight {Cal}
translate L Pawn {Pion}
translate L White {Alb}
translate L Black {Negru}
translate L Player {Player}
translate L Rating {Evaluare}
translate L RatingDiff {Diferența de evaluare (alb - negru)}
translate L AverageRating {Evaluare medie}
translate L Event {Eveniment}
translate L Site {Loc}
translate L Country {Ţară}
translate L IgnoreColors {Ignora culorile}
translate L Date {Data}
translate L EventDate {Data evenimentului}
translate L Decade {Deceniu}
translate L Year {An}
translate L Month {Lună}
translate L Months {ianuarie februarie martie aprilie mai iunie iulie august septembrie octombrie noiembrie decembrie}
translate L Days {Dumi Luni Mar Mier Joi Vin Sam}
translate L YearToToday {-1Y}
translate L YearToTodayTooltip {Setați data de la 1 an până astăzi}
translate L Result {Rezultat}
translate L Round {Rundă}
translate L Length {Lungime}
translate L ECOCode {Cod ECO}
translate L ECO {ECO}
translate L Deleted {Șters}
translate L SearchResults {Rezultatele căutării}
translate L OpeningTheDatabase {Deschiderea bazei de date}
translate L Database {Baza de date}
translate L MenuDatabaseSlot {Baza %d: %s}
translate L MenuImportIntoSlot {în %d: %s}
translate L Filter {Filtra}
translate L noGames {fara jocuri}
translate L allGames {toate jocurile}
translate L empty {gol}
translate L clipbase {clipbase}
translate L score {Scor}
translate L StartPos {Poziția de pornire}
translate L Total {Total}
translate L readonly {numai pentru citire}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate L DbDlBusy {O colecție de jocuri este deja importată. Vă rugăm să așteptați să se termine.}
translate L DbDlTarget {Pune jocurile în:}
translate L DbDlNewBase {O nouă bază de date}
translate L DbDlNoDuplicates {Jocurile pe care o bază de date deschisă le are deja (aceiași jucători, dată, rezultat și mișcări) sunt omise, așa că importarea din nou mai târziu adaugă doar jocurile noi.}
translate L DbDlNewBaseTitle {Denumiți noua bază de date}
translate L DbDlBaseOpen {Baza de date %s este deschis. Închideți-l sau alegeți alt nume.}
translate L DbDlConfirm {%d fișiere, %s în total, vor fi descărcate și dezambalate. Dezambalate, jocurile au nevoie de mai multe ori mai mult spațiu liber pe disc în timp ce sunt importate. Continua?}
translate L DbDlDownloading {Descărcare %s: %s de %s}
translate L DbDlDownloadingNoSize {Descărcare %s: %s}
translate L DbDlUnpacking {Se despachetează %s...}
translate L DbDlFailed {%s nu a putut fi descărcat:
%s}
translate L DbDlUnreachable {Serverul nu a putut fi accesat sau nu mai are fișierul.}
translate L DbDlIncomplete {Descărcarea sa oprit înainte ca întregul fișier să fi sosit.}
translate L DbDlNoDownloader {Descărcarea necesită curl sau pachetul Tcl tls.}
translate L DbDlNo7z {Despachetarea unui fișier .7z necesită 7-Zip (7zz, 7z sau 7za) sau bsdtar. Instalați unul dintre ele sau despachetați singur fișierul și alegeți fișierul .pgn sau .si5 din interiorul acestuia.}
translate L DbDlUnpackFailed {%s nu a putut fi despachetat:
%s}
translate L DbDlNoGames {Nu a fost găsit niciun fișier PGN sau bază de date Scid în %s.}
translate L DbDlNeedPgn {Acest fișier este o bază de date Scid, care poate deveni doar o bază de date nouă. Pentru a adăuga jocuri la o bază de date deschisă, descărcați unul dintre fișierele PGN.}
translate L DbDlExists {%s există deja. Alegeți un alt nume pentru noua bază de date.}
translate L DbDlLumbraBrowser {Gigabase Lumbra poate fi descărcată doar de pe pagina sa web, care se va deschide acum în browserul dumneavoastră.}
translate L DbDlLumbraNew {Pentru o nouă bază de date, descărcați „Lumbra's Gigabase OTB, si5 - Scid 5.0” (sau „Online”) sau unul dintre fișierele PGN.}
translate L DbDlLumbraUpdate {Pentru a actualiza baza de date, descărcați un fișier PGN, cum ar fi „OTB parțial %d”. Jocurile pe care le are deja baza de date sunt omise.}
translate L DbDlLumbraThenChoose {Când descărcarea s-a terminat, veți alege fișierul descărcat.}
translate L DbDlLumbraWaiting {Faceți clic pe OK când descărcarea s-a terminat, apoi alegeți fișierul descărcat.}
translate L DbDlLumbraFiles {Fișierele Gigabase ale Lumbra}
translate L DbDlChooseFile {Alegeți fișierul Gigabase Lumbra descărcat}
translate L DbImportTwicLatest {Importați TWIC (cel mai recent)}
translate L DbImportTwicCurrentYear {Import TWIC (Anul curent)}
translate L DbImportTwicAll {Importați TWIC (toate problemele)}
translate L DbDlTwicChecking {Se verifică cea mai recentă problemă TWIC...}
translate L DbDlTwicProgress {Se descarcă TWIC #%d (%d din %d)...}
translate L DbDlTwicUnpacking {Se despachetează și se îmbină TWIC #%d (%d din %d)...}
translate L DbDlTwicMissing {%d de %d Problemele TWIC nu au putut fi descărcate:
%s

Importați problemele care au fost descărcate?}

# Import games (skip duplicates):
translate L ImportInto {Import în:}
translate L ImportStripComments {Eliminați comentariile din jocurile importate}
translate L Clipbase {Clipbase}
translate L NoWritableDatabases {Nu există baze de date inscriptibile deschise. Mai întâi deschideți sau creați o bază de date.}
translate L Imported {Importat}
translate L Updated {Actualizat}
translate L Into {în}
translate L Skipped {Sărit}
translate L DuplicateGame {joc duplicat}
translate L DuplicateGames {jocuri duplicate}
translate L PgnErrorsWarnings {Erori/avertismente PGN:}
translate L NoPgnErrorsWarnings {fără erori sau avertismente PGN.}
translate L NoPgnGameFound {Textul de lipit nu conține niciun joc PGN.}
translate L AddGamesConfirm {Adăuga %1$d jocuri la baza de date "%2$s"?}
translate L NoGameSelected {Niciun joc nu este selectat în listă}
translate L GameCopied {Jocul a fost copiat în clipboard}
translate L GamesCopied {%d jocuri copiate în clipboard}
translate L GamePasted {Jocul a fost lipit din clipboard}
translate L GamesPasted {%d jocuri lipite din clipboard}

# Standard error messages:
translate L ErrNotOpen {Aceasta nu este o bază de date deschisă.}
translate L ErrReadOnly {Această bază de date este doar pentru citire; nu poate fi alterat.}
translate L ErrSearchInterrupted {Căutarea a fost întreruptă; rezultatele sunt incomplete.}
translate L ErrNoClockComments {Nu au fost găsite comentarii la ceas [%clk] în acest joc.    Adăugați orele de ceas prin fereastra de comentarii (Ctrl+E) pentru a utiliza această funcție.}
translate L WebInterfaceMissing {Interfața web (scid-web) nu face parte din această instalare. Vine cu pachetele de lansare după versiunea 5.1.4.88.}
translate L WebInterfaceFailed {Interfața web nu a putut porni:}
translate L WebInterfaceOpenBases {Bazele de date deschise în scidCommunity se deschid doar în citire în interfața web. Pentru a salva jocuri din browser, închideți mai întâi baza de date aici.\n\nO bază de date deschisă în browser nu poate fi deschisă aici până când interfața web se oprește.}
translate L WebInterfaceOpenBasesWin {Bazele de date deschise în scidCommunity nu pot fi deschise în interfața web. Pentru a utiliza unul în browser, închideți-l mai întâi aici.\n\nO bază de date deschisă în browser nu poate fi deschisă aici până când interfața web se oprește.}
translate L ErrFileInUse {Eroare: fișierul este deja în uz. Vă rugăm să închideți orice altă aplicație care utilizează această bază de date.}

# Drag and drop
translate L DndCannotOpenUri {Nu se poate deschide URI}
translate L DndInvalidUri {URI nevalid}
translate L DndUriRejected {URI respins}
translate L DndUriRejectedDetail {Baze de date Scid (.si5, .si4, .si3) sau fișiere PGN/EPD.}
translate L DndEmptyUriList {Nu s-au găsit fișiere în lista de URI abandonată}
translate L DndOwnerDidntRespond {Eliminarea nu a reușit: proprietarul selecției nu a răspuns}




# Game information:
translate L twin {geamăn}
translate L deleted {șters}
translate L comment {comentariu}
translate L hidden {ascuns}
translate L LastMove {Ultima mutare}
translate L NextMove {Următorul}
translate L GameStart {Începutul jocului}
translate L LineStart {Începutul liniei}
translate L GameEnd {Sfârșitul jocului}
translate L LineEnd {Sfârșitul liniei}

# Player information:
translate L PInfoAll {Rezultate pentru <b>toate</b> jocurile}
translate L PInfoFilter {Rezultate pentru jocurile <b>filtrează</b>}
translate L PInfoAgainst {Rezultate contra}
translate L PInfoMostWhite {Cele mai comune deschideri ca Alb}
translate L PInfoMostBlack {Cele mai comune deschideri ca negru}
translate L PInfoRating {Istoricul evaluărilor}
translate L PInfoBio {Biografie}
translate L PInfoEditInfo {Editați informații}
translate L PInfoEloFile {Fişier}

# Tablebase information:
translate L Draw {Remiză}
translate L with {cu}
translate L only {numai}
translate L lose {pierde}
translate L loses {pierde}

# Tip of the day:
translate L Tip {Sfat}
translate L TipAtStartup {Sfat la pornire}
translate L TipConvertPGN {Puteți obține performanțe mai bune prin conversia fișierelor PGN}

# Tree window menus:
menuText L TreeFile "Fişier" 0
menuText L TreeFileFillWithBase "Umpleți memoria cache cu bază" 0 {Completați fișierul cache cu toate jocurile din baza curentă}
menuText L TreeFileFillWithGame "Umpleți memoria cache cu jocul" 0 {Completați fișierul cache cu jocul curent în baza curentă}
menuText L TreeFileSetCacheSize "Dimensiunea memoriei cache" 0 {Setați dimensiunea cache-ului}
menuText L TreeFileCacheInfo "Informații din cache" 0 {Obțineți informații despre utilizarea memoriei cache}
menuText L TreeFileSave "Salvați fișierul cache" 0 {Salvați fișierul cache arbore (.stc).}
menuText L TreeFileFill "Umpleți fișierul cache" 0 \
  {Umpleți fișierul cache cu poziții de deschidere comune}
menuText L TreeFileBest "Lista celor mai bune jocuri" 0 {Afișați cea mai bună listă de jocuri cu copaci}
menuText L TreeFileGraph "Fereastra grafic" 0 {Arată graficul pentru această ramură de copac}
menuText L TreeFileCopy "Copiați textul arborelui în Clipboard" 1 \
  {Copiați statisticile arborelui în clipboard}
menuText L TreeFileClose "Închideți fereastra arborelui" 0 {Închide fereastra copacului}
menuText L TreeMask "Masca" 0
menuText L TreeMaskNew "Nou" 0 {Mască nouă}
menuText L TreeMaskOpen "Deschide" 0 {Deschide masca}
menuText L TreeMaskOpenRecent "Deschide recent" 0 {Deschide masca recenta}
menuText L TreeMaskSave "Salva" 0 {Salvați masca}
menuText L TreeMaskClose "Aproape" 0 {Închideți masca}
menuText L TreeMaskFillWithGame "Umpleți cu joc" 0 {Umpleți masca cu joc}
menuText L TreeMaskFillWithBase "Umpleți cu bază" 0 {Umpleți masca cu toate jocurile din bază}
menuText L TreeMaskInfo "Info" 0 {Afișați statisticile pentru masca curentă}
menuText L TreeMaskDisplay "Afișează harta măști" 0 {Afișați datele masca într-o formă de arbore}
menuText L TreeMaskSearch "Căutare" 0 {Căutați în masca curentă}
menuText L TreeSort "Sorta" 0
menuText L TreeSortAlpha "Alfabetic" 0
menuText L TreeSortECO "Cod ECO" 0
menuText L TreeSortFreq "Frecvenţă" 0
menuText L TreeSortScore "Scor" 0
menuText L TreeOpt "Opțiuni" 0
menuText L TreeOptSlowmode "modul lent" 0 {Mod lent pentru actualizări (precizie ridicată)}
menuText L TreeOptFastmode "Mod rapid" 0 {Mod rapid pentru actualizări (fără transpunere de mișcare)}
menuText L TreeOptFastAndSlowmode "Mod rapid și lent" 0 {Modul rapid apoi modul lent pentru actualizări}
menuText L TreeOptStartStop "Reîmprospătare automată" 0 {Comută reîmprospătarea automată a ferestrei arborelui}
menuText L TreeOptLock "Blocare" 0 {Blocați/deblocați arborele în baza de date curentă}
menuText L TreeOptAutoLoadMask "Încărcați automat ultima mască" 0 \
  {Deschideți automat cea mai recentă mască folosită când se deschide o fereastră arborescentă}
menuText L TreeOptTraining "Antrenamentul" 0 {Activați/dezactivați modul de antrenament arbore}
menuText L TreeOptDepth "Mutați adâncimea" 0 {Numărul de jumătăți de mișcări de afișat în arbore (1-4)}
menuText L TreeOptAutosave "Salvare automată a fișierului cache" 0 \
  {Salvați automat fișierul cache când închideți fereastra arborelui}
menuText L TreeHelp "Ajutor" 0
menuText L TreeHelpTree "Tree Help" 0
menuText L TreeHelpIndex "Index de ajutor" 0
menuText L TreeFindGames "Găsește partide cu adnotare" 0 {Creează lista partidelor în care această mutare a fost jucată cu o adnotare}
translate L SaveCache {Salvați cache}
translate L Training {Antrenamentul}
translate L PlayFromHere {Joacă de aici}
translate L PlayFromHereHelp {Motorul răspunde când se atinge mai întâi limita de timp sau de adâncime. Zero înseamnă că nu există limită pentru acel câmp.}
translate L PlayFromHereLimit {Setați limita de timp și adâncime}
translate L PlayFromHereBusy {Terminați revizuirea curentă sau Terminați mai întâi jocul.}
translate L TreeTrainingEndOfLine {S-a ajuns la sfârșitul liniei.}
translate L TreeTrainingMoveNotInBase {Această mutare nu se află în baza de date.}
translate L LockTree {Blocare}
translate L TreeDepth {Adâncimea copacului (jumătate de mișcări):}
translate L TreeLocked {încuiat}
translate L TreeTimingSearch {căutare}
translate L TreeTimingStats {statistici}
translate L TreeBest {Cel mai bun}
translate L TreeBestGames {Cele mai bune jocuri cu copaci}
translate L TreeFindAnyAnn {orice adnotare}
translate L TreeFindStalePos {Poziția curentă nu se mai potrivește cu poziția adnotată din arbore.\nReveniți la ea și încercați din nou.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate L TreeTitleRow \
{Mutare Scor de frecvență      ECO AvElo Perf avLen AvYear % Draws      %Câştiga}
translate L TreeTotal {TOTAL}
translate L TreeWindowTitle {Copac}
translate L DoYouWantToSaveFirst {Doriți să salvați mai întâi}
translate L AddToMask {Adaugă la mască}
translate L RemoveFromMask {Scoateți din mască}
translate L AddThisMoveToMask {Adăugați această mișcare la Mask}
translate L SearchMask {Caută în mască}
translate L DisplayMask {Masca de afișare}
translate L Nag {Cod nag}
translate L Marker {Marker}
translate L Include {Include}
translate L Exclude {Exclude}
translate L MainLine {Linia principală}
translate L Bookmark {Marcaj}
translate L NewLine {Linie nouă}
translate L ToBeVerified {De verificat}
translate L ToTrain {Să se antreneze}
translate L Dubious {Dubios}
translate L ToRemove {Pentru a elimina}
translate L NoMarker {Fără marker}
translate L ColorMarker {Culoare}
translate L WhiteMark {Alb}
translate L GreenMark {Verde}
translate L YellowMark {Galben}
translate L BlueMark {Albastru}
translate L RedMark {Roşu}
translate L CommentMove {Comentează mutarea}
translate L CommentPosition {Poziția comentariului}
translate L AddMoveToMaskFirst {Adăugați mai întâi mișcare la mască}
translate L OpenAMaskFileFirst {Deschideți mai întâi un fișier de mască}
translate L Positions {Poziții}
translate L Moves {Mișcări}

# Finder window:
menuText L FinderFile "Fişier" 0
menuText L FinderFileSubdirs "Căutați în subdirectoare" 0
menuText L FinderFileClose "Închideți File Finder" 0
menuText L FinderSort "Sorta" 0
menuText L FinderSortType "Tip" 0
menuText L FinderSortSize "Dimensiune" 0
menuText L FinderSortMod "Modificat" 0
menuText L FinderSortName "Nume" 0
menuText L FinderSortPath "Cale" 0
menuText L FinderTypes "Tipuri" 0
menuText L FinderTypesScid "Baze de date Scid" 0
menuText L FinderTypesOld "Baze de date Scid în format vechi" 0
menuText L FinderTypesPGN "Fișiere PGN" 0
menuText L FinderTypesEPD "Fișiere EPD" 0
menuText L FinderTypesRep "Fișiere de repertoriu" 0
menuText L FinderHelp "Ajutor" 0
menuText L FinderHelpFinder "Ajutor pentru căutarea fișierelor" 0
menuText L FinderHelpIndex "Index de ajutor" 0
translate L FileFinder {Căutare de fișiere}
translate L FinderDir {Director}
translate L FinderDirs {Directoare}
translate L FinderFiles {Fișiere}
translate L FinderUpDir {Sus}
translate L FinderCtxOpen {Deschide}
translate L FinderCtxBackup {Backup}
translate L FinderCtxCopy {Copie}
translate L FinderCtxMove {Mişcare}
translate L FinderCtxDelete {Şterge}

# Player finder:
menuText L PListFile "Fişier" 0
menuText L PListFileUpdate "Actualizare" 0
menuText L PListFileClose "Închideți Player Finder" 0
menuText L PListSort "Sorta" 0
menuText L PListSortName "Nume" 0
menuText L PListSortElo "Elo" 0
menuText L PListSortGames "Jocuri" 0
menuText L PListSortOldest "Cel mai vechi" 0
menuText L PListSortNewest "Cel mai nou" 2

# Tournament finder:
menuText L TmtFile "Fişier" 0
menuText L TmtFileUpdate "Actualizare" 0
menuText L TmtFileClose "Închideți Găsitorul de turnee" 0
menuText L TmtSort "Sorta" 0
menuText L TmtSortDate "Data" 0
menuText L TmtSortPlayers "Jucători" 0
menuText L TmtSortGames "Jocuri" 0
menuText L TmtSortElo "Elo" 0
menuText L TmtSortSite "Site" 0
menuText L TmtSortEvent "Eveniment" 1
menuText L TmtSortWinner "Câştigător" 0
translate L TmtLimit "Limită listă"
translate L TmtMeanElo "Elo rău"
translate L TmtNone "Nu au fost găsite turnee potrivite."

# Graph windows:
menuText L GraphFile "Fişier" 0
menuText L GraphFileColor "Salvați ca Color PostScript..." 8
menuText L GraphFileGrey "Salvați ca PostScript în tonuri de gri..." 8
menuText L GraphFileClose "Închide fereastra" 6
menuText L GraphOptions "Opțiuni" 0
menuText L GraphOptionsWhite "Alb" 0
menuText L GraphOptionsBlack "Negru" 0
menuText L GraphOptionsBoth "ambele" 1
menuText L GraphOptionsPInfo "Player Info player" 0
menuText L GraphOptionsEloFile "Elo din fișierul de evaluare" 0
menuText L GraphOptionsEloDB "Elo din baza de date" 0
translate L GraphFilterTitle "Graficul filtrului: procentul de jocuri care ating poziția"
translate L GraphAbsFilterTitle "Filter Graph: frecvența jocurilor"
translate L GraphWinPctTitle "Grafic de filtru: % de câștig (1-0 și 0-1) la poziția curentă pe an"
translate L ConfigureFilter "Configurați axele X pentru an, evaluare și mișcări"
translate L FilterEstimate "Estima"
translate L TitleFilterGraph "scidCommunity: Filter Graph"
translate L WinPct "% de câștig"
translate L GraphLine "Diagramă cu linii"
translate L GraphBar "Diagramă cu bare"
translate L GraphPopup "Tablă pop-up"
translate L PgnVarClose {Închideți toate variantele}
translate L PgnVarOpen {Deschide toate variantele}
translate L PgnEvaluate {Evalua}
translate L PgnSaveEval {Salvați evaluarea}
translate L PgnOptShort "Antet scurt (3 linii)."
translate L PgnOptSymbols "Adnotări simbolice"
translate L PgnOptIndentC "Indentarea comentariilor"
translate L PgnOptIndentV "Variații de indentare"
translate L PgnOptColumn "Stil coloană (o mișcare pe linie)"
translate L PgnOptSpace "Spațiu după Mutare numere"
translate L PgnOptStripMarks "Scoateți codurile pătrate/săgeți colorate"
translate L PgnOptBoldMainLine "Folosiți textul aldine pentru mutarea liniei principale"
translate L PgnOptCenter "Centrare Mișcarea curentă"

# Analysis window:
translate L AddAllVariations {Adăugați toate variantele}
translate L AddMove {Adăugați Mutare}
translate L RemoveMove {Eliminați Mutare}
translate L Annotate {Adnota}
translate L FinishGame {Termină jocul}
translate L StartEngine {Porniți motorul}
translate L LockEngine {Blocați motorul în poziția curentă}
translate L AnalysisCommand {Comanda de analiză}
translate L PreviousChoices {Alegerile anterioare}
translate L AnnotateTime {Timp pe mișcare în sec.}
translate L AnnotateAll {Pentru mișcări de ambele părți}
translate L AnnotateWhite {Numai pentru mișcările albe}
translate L AnnotateBlack {Numai pentru mișcările negre}
translate L AnnotateBlundersOnlyScoreChange {Analiza raportează gafe, cu modificarea scorului de la/la:}
translate L LowPriority {Prioritate scăzută a procesorului}
translate L ConfigureInformant {Valorile informatorilor}
translate L Informant!? {Interesanta miscare}
translate L Informant? {Slabă mișcare}
translate L Informant?? {Gafă}
translate L Informant?! {Mișcare dubioasă}
translate L Informant+= {Albul are un mic avantaj}
translate L Informant+/- {Albul are un avantaj clar}
translate L Informant+- {Albul are un avantaj decisiv}
translate L Informant+-- {Albul are un avantaj zdrobitor}
translate L AnalysisAutoCommentTooltip {Generați comentarii AI pentru întregul joc}
translate L MoveLabelBest {Cea mai bună}
translate L MoveLabelExcellent {Excelentă}
translate L MoveLabelGood {Bună}
translate L MoveLabelInaccuracy {Imprecizie}
translate L MoveLabelMistake {Greșeală}
translate L MoveLabelBlunder {Gafă}
translate L MoveLabelBrilliant {Briliantă}
translate L MoveLabelGreat {Minunată}
translate L MoveLabelMiss {Ocazie ratată}
translate L MoveLabelForced {Forțată}
translate L MoveLabelBook {Teorie}
translate L GameComment {Comentariu joc}
translate L GameCommentTooltip {Scanează jocul pentru mișcări adnotate și generează un rezumat AI}
translate L ReviewGameButton {Analiza partidei}
translate L ReviewGameButtonTooltip {Analizează fiecare mutare a liniei curente și eticheteaz-o}
translate L ReviewMoveButton {Comentariu la mutare}
translate L ReviewMoveButtonTooltip {Etichetează mutarea jucată de aici și scrie-o}
translate L ReviewSettings {Setările analizei}
translate L ReviewSettingsTooltip {Configure the review settings}
translate L ToolsWhatThreat {Care este amenințarea?}
translate L ToolsWhatThreatTooltip {Întreabă motorul ce amenință partea care urmează la mutare}
translate L WhatThreatRunning {O analiză a amenințărilor este deja în curs.}
translate L WhatThreatNoEngine {Nu este configurat niciun motor. Alege unul din Instrumente -> Lista de motoare sau deschide mai întâi o fereastră de motor.}
translate L WhatThreatNoPosition {Nu există nicio poziție de privit.}
translate L WhatThreatNoMove {Aici nu există nicio mutare de comentat. Mergi mai întâi la o mutare din partidă.}
translate L WhatThreatFailed {Analiza amenințărilor nu a putut porni: %s}
translate L WhatThreatNothingForcing {%s nu are nimic forțat aici: nicio mutare nu câștigă material și nu dă șah.}
translate L ReviewVerifier {Motor de verificare}
translate L ReviewVerifierOff {Oprit (fără verificare)}
translate L ReviewVarLines {Variante de scris}
translate L ReviewVarCp {Marja variantelor (cp)}
translate L ReviewReplaceMarks {Înlocuiți notele și evaluările contradictorii}
translate L ReviewLabelsTab {Etichete}
translate L ReviewLabelsIntro {Acestea aleg ce cuvinte scrie recenzia în comentariile de mișcare ale jocului (Revizuire joc, adnotare în lot și Comentariu de mutare deopotrivă); [%eval …] este întotdeauna scris; semnele de tablă nu sunt modificate de aceste casete.}
translate L ReviewLabelDescBest {mișcarea de sus, prima alegere a motorului}
translate L ReviewLabelDescExcellent {un derapaj, mai puțin de 2% șanse de câștig pierdute}
translate L ReviewLabelDescGood {o alunecare, 2–5% șanse de câștig pierdute}
translate L ReviewLabelDescInaccuracy {o eroare, 5–10% șanse de câștig pierdute}
translate L ReviewLabelDescMistake {o eroare, 10–20% șanse de câștig pierdute}
translate L ReviewLabelDescBlunder {o eroare, 20% sau mai mult șanse de câștig pierdute}
translate L ReviewLabelDescBrilliant {un sacrificiu sănătos, mișcarea de top și nu deja câștigătoare}
translate L ReviewLabelDescGreat {singura mutare, păstrează jocul sau salvează o poziție pierdută}
translate L ReviewLabelDescMiss {un avantaj câștigător aruncat}
translate L ReviewLabelDescForced {singura mutare legală, nicio altă mișcare care poate fi jucată}
translate L ReviewLabelDescBook {o mutare de carte, urmează cartea de deschidere}
translate L ReviewMoveWait {Așteaptă adâncimea analizei}
translate L ReviewMovetime {Limită de timp (ms)}
translate L ReviewCloudAdopted {%s from the cloud}
translate L ReviewCloudEval {Cloud pre-pass}
translate L ReviewEstimatedRating {evaluare de performanță (din acest meci)}
translate L ReviewOpeningMoves {Mișcări de deschidere}
translate L ReviewFromPreset {%s (din profilul motorului)}
translate L ReviewProgress {Se analizează poziția %s din %s}
translate L ReviewWaitForDepth {Se așteaptă adâncimea %s}
translate L ReviewFailed {Analiza a eșuat: %s}
translate L ReviewCoach {Textul antrenorului}
translate L ReviewCoachProgress {adnotare %s din %s · text %s din %s}
translate L ReviewCoachStreamWaiting {Astept raspunsul...}
translate L ReviewWriting {Se scrie analiza...}
translate L ReviewCoachSettings {Setările antrenorului...}
translate L ReviewTab {Recenzie}
translate L ReviewCoachTab {Antrenor}
translate L CoachRequestCeilingLabel {Limită de timp totală (secunde):}
translate L CoachRequestCeilingHint {Întreaga cerere este oprită după atât de mult, chiar dacă încă răspunde. Nicio limită permite unui model lent să se termine oricât de mult are nevoie.}
translate L CoachCeilingNoLimit {Fără limită}
translate L CoachIdleTimeoutLabel {Renunțați după niciun răspuns timp de (minute):}
translate L CoachIdleTimeoutHint {Dacă nu sosesc date pentru atâtea minute, cererea este oprită și reîncercată (0 o dezactivează). Limita totală de timp de mai sus poate opri un răspuns care încă sosește.}
translate L CoachEffortLabel {Efort de raționament:}
translate L CoachEffortOllamaHint {Setarea de gândire a lui Ollama pentru acest model.}
translate L CoachEffortOllamaUnreadHint {Controalele de gândire ale modelului nu au putut fi citite; adevărat sau fals este trimis ca setare de gândire a lui Ollama.}
translate L CoachEffortOpenAIHint {Valori acceptate de acest punct final pentru acest model. O valoare pe care nu o acceptă poate eșua solicitarea.}
translate L CoachEffortOpenAIUnknownHint {Acest punct final nu își face publicitate nivelurilor de raționament; acestea sunt nume comune, nu o listă garantată.}
translate L CoachEffortPGSHint {Trimis ca rationing_effort. modelul implicit nu trimite nimic; niciunul nu oprește gândirea acolo unde modelul o susține, iar nivelurile superioare cer mai multă gândire.}
translate L CoachEffortPGSThinkOff {Documentat pentru acest model: nu se gândește implicit; alege high sau max pentru a activa gândirea.}
translate L CoachEffortPGSThinkOn {Documentat pentru acest model: se gândește implicit; nu alegeți niciunul pentru un răspuns rapid și direct.}
translate L CoachThinkingLevelLabel {Nivel de gândire:}
translate L CoachThinkingBudgetLabel {Gândirea bugetului:}
translate L CoachEffortGeminiLevelHint {Cât de mult poate gândi modelul înainte de a răspunde.}
translate L CoachEffortGeminiBudgetHint {Jetoane pe care modelul le poate cheltui gândindu-se sau 0 pentru a opri gândirea acolo unde modelul o permite.}
translate L CoachEffortDeepSeekHint {Efortul de raționament al DeepSeek pentru această solicitare.}
translate L CoachModelsLoading {Se încarcă modelele...}
translate L CoachModelsNeedKey {Introduceți mai întâi o cheie API pentru a încărca lista de modele.}
translate L CoachModelsNeedEndpoint {Introduceți mai întâi un punct final pentru a încărca lista de modele.}
translate L CoachModelsFailed {Nu s-a putut încărca lista de modele de la}
translate L CoachPresetLabel {Presetat:}
translate L CoachPresetSaveAs {Salvați ca...}
translate L CoachPresetUpdate {Actualizare}
translate L CoachPresetDelete {Şterge}
translate L CoachPresetName {Nume presetat:}
translate L CoachPresetSaveTitle {Salvați presetarea}
translate L ReviewCoachNoModel {Textul antrenorului este activat, dar nu este configurat niciun model. Deschideți setările analizei și alegeți fila Coach pentru a alege un furnizor și un model.}
translate L ReviewCoachKept {Analiză anulată: s-au păstrat %s din %s note ale antrenorului.}
translate L ReviewCoachFailed {Proza antrenorului: %s de %s răspunsurile au eșuat; %s a revenit cu proza. Primul eșec a fost: %s}
translate L ReviewCoachDiscarded {Analiza este completă, dar textul antrenorului a fost eliminat: s-a deschis o altă partidă în timp ce modelul scria.}
translate L ReviewCoachSummaryLabel {Rezumat}
translate L ReviewCoachLevelLabel {Nivel}
translate L ReviewCoachOpeningLabel {Deschidere}
translate L ReviewCoachOpeningPhase {Faza de deschidere}
translate L ReviewCoachMiddlegamePhase {Faza jocului de mijloc}
translate L ReviewCoachEndgamePhase {Faza finală a jocului}
translate L ReviewCoachPhase {se mișcă %d-%d - precizie W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate L ReviewReportMarker {Revizuirea jocului}
translate L ReviewReportSide {%s: precizie %s%%, ACPL %d}
translate L ReviewReportKeyMoments {Momente cheie: %s}
translate L ReviewReportPhases {Faze: %s}
translate L ReviewReportPhase {%s mută %d-%d (%s %.1f / %s %.1f)}
translate L ReviewReportOpening {deschidere}
translate L ReviewReportMiddlegame {jocul de mijloc}
translate L ReviewReportEndgame {finalul jocului}
translate L TimeMs {Timp (ms)}


# Book window
translate L Book {Carte}
translate L OtherBookMoves {Cartea adversarului}
translate L OtherBookMovesTooltip {Mișcări la care adversarul are răspuns}
translate L Alphabetical {Alfabetic}
translate L BookCount {Cărți}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate L ObrBookMove {Mişcare}
translate L ObrBookGames {Jocuri}
translate L ObrBookFrequency {Frecvenţă}
translate L ObrBookScore {Scor}
translate L ObrBookWDB {W/D/B%}
translate L ObrBookElo {Elo}
translate L ObrBookPerf {Perf}
translate L ObrBookNoStats {(fără statistici)}
translate L ObrBookDetail {%s  %d jocuri (frecvență %.1f%%): +%d =%d -%d scor (Alb/Remiză/Negru). %.1f%%  Elo %s  Perf %s  culoare %s  steaguri 0x%02X}
translate L ObrColourRed {roşu}
translate L ObrColourBlue {albastru}
translate L ObrColourGreen {verde}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate L CtgChooseSource {Alegeți cartea CTG (.ctg): fișierele sale .cto și .ctb trebuie să fie în același folder}
translate L CtgChooseDest {Alegeți unde să salvați cartea OBR (.obr)}
translate L CtgConverting {Conversia}
translate L CtgConvertDone {Carte salvată:}

# Configure Engines dialog:
translate L EngineList {Configurați motoarele}
translate L EngineName {Nume}
translate L EngineCmd {Comanda}
translate L EngineArgs {Parametrii}
translate L EngineLimits {Limite}
translate L EngineLimitsHint {Lăsați un câmp gol pentru nicio limită.}
translate L EngineLimitsInvalid {Adâncimea trebuie să fie 1-500 și limita de timp 1-3600000 ms; lăsați un câmp gol pentru nicio limită.}
translate L EngineDir {Director}
translate L EngineElo {Elo}
translate L EngineTime {Data}
translate L EngineNew {Nou}
translate L EngineEdit {Edita}
translate L EngineRequired {Câmpurile cu caractere aldine sunt obligatorii; altele sunt optionale}
translate L EngineNameInUse {Există deja un motor numit %s. Salvați acesta ca %s?}
translate L EngineProtocol {Protocol de comunicare}
translate L EngineNotation {Notarea mișcărilor}
translate L EngineFlipEvaluation {Flip perspectiva de evaluare}
translate L EngineShowLog {Afișează jurnalul de comunicare}
translate L EboardGuideReplay {E-board: reluare ghidată}
translate L EboardGuideReplayTip {Odată ce ați făcut mișcarea, luminile de bord, treceți la următoarea mișcare a jocului}
translate L EboardGuidePause {E-board: pauză înainte de următoarea mișcare (secunde)}
translate L EboardGuidePauseTip {E timpul să te gândești după ce faci o mișcare, înainte ca tabla să o aprindă pe următoarea}
translate L EboardGuidePauseAnnotated {E-board: opriți la mișcările adnotate}
translate L EboardGuidePauseAnnotatedTip {Când o mutare are un semn de comentariu sau de adnotare (!!, !, !?, ?!, ?, ??), așteptați Înainte înainte de a aprinde următoarea mișcare}
translate L EngineNetworkd {Acceptați conexiuni la distanță}
translate L EngineSelect {Selectați motorul curent}
translate L EngineAddLocal {Adăugați un motor local}
translate L EngineAddRemote {Adăugați un motor de la distanță}
translate L EngineReload {Reîncărcați motorul actual}
translate L EngineClone {Creați o copie a motorului curent}
translate L EngineDuplicate {Duplicare}
translate L EngineDelete {Ștergeți motorul actual}
translate L EngineOpenWindow {Deschideți fereastra motorului}
translate L EngineShortcut {Comandă rapidă}
translate L EngineShortcutNone {Nici unul}
translate L EngineShortcutWindow {Fereastră %s (%s)}
translate L EngineShortcutKeys {Tastele de comandă rapidă}
translate L EngineShortcutKeysHelp {Alegeți cheia care pornește fiecare fereastră de motor. Apăsați Modificare..., apoi combinația de taste dorită. O cheie deja folosită de o altă comandă este refuzată.}
translate L EngineShortcutChange {Schimba...}
translate L EngineShortcutReset {Resetați la F2 și F3}
translate L EngineShortcutPress {Apăsați noua combinație de taste pentru Fereastra Motor %s.\nEscape se anulează.}
translate L EngineShortcutInUse {Cheia %s este deja folosit de o altă comandă. Alege altul.}
translate L EngineShortcutUnsafe {Alegeți o tastă funcțională sau o combinație de taste care include Ctrl, Alt sau Command.}
translate L EngineShortcutReserved {Cheia respectivă este rezervată de sistemul de operare sau de editarea textului. Alege altul.}

# PGN window menus:
menuText L PgnFile "Fişier" 0
menuText L PgnFileCopy "Copiați jocul în Clipboard" 0
menuText L PgnFilePrint "Imprimați în fișier..." 0
menuText L PgnFileClose "Închideți fereastra PGN" 10
menuText L PgnOpt "Afişa" 0
menuText L PgnOptColor "Afișaj color" 0
menuText L PgnOptShort "Antet scurt (de 3 linii)." 0
menuText L PgnOptSymbols "Adnotări simbolice" 1
menuText L PgnOptIndentC "Indentarea comentariilor" 0
menuText L PgnOptIndentV "Variații de indentare" 7
menuText L PgnOptColumn "Stil coloană (o mișcare pe linie)" 1
menuText L PgnOptSpace "Spațiu după Mutare numere" 1
menuText L PgnOptStripMarks "Scoateți codurile pătrate/săgeți colorate" 1
menuText L PgnOptBoldMainLine "Folosiți textul aldine pentru mutarea liniei principale" 4
menuText L PgnOptCenter "Centrare Mișcarea curentă" 7
menuText L PgnColor "Culori" 0
menuText L PgnColorHeader "Antet..." 0
menuText L PgnColorAnno "Adnotări..." 0
menuText L PgnColorComments "Comentarii..." 0
menuText L PgnColorVars "Variante..." 0
menuText L PgnColorBackground "Fundal..." 0
menuText L PgnColorMain "Linia principala..." 0
menuText L PgnColorCurrent "Fundalul mișcării curente..." 1
menuText L PgnHelp "Ajutor" 0
menuText L PgnHelpPgn "Ajutor PGN" 0
menuText L PgnHelpIndex "Index" 0
translate L PgnWindowTitle {Notație - joc %u}

# Notation pane (PGN window) button tooltips:
translate L TBLookupTooltip {Căutare pe bază de tabele pe Lichess}
translate L LichessEvalTooltip {Evaluare lichess cloud pentru poziția curentă}
translate L LichessUploadTooltip {Încărcați jocul pe Lichess.org}
translate L ChessComTooltip {Deschideți jocul pe tabla de analiză Chess.com}
translate L ChessDBTooltip {Deschideți poziția curentă în ChessDB.cn}
translate L LichessOpenExTooltip {Lichess Opening Explorer pentru poziția curentă}
translate L LichessMonitorTooltip {Întrerupeți/Reluați actualizările live}

# Crosstable window menus:
menuText L CrosstabFile "Fişier" 0
menuText L CrosstabFileText "Imprimați în fișier text..." 9
menuText L CrosstabFileHtml "Imprimați în fișier HTML..." 9
menuText L CrosstabFileClose "Închideți fereastra Crosstable" 0
menuText L CrosstabEdit "Edita" 0
menuText L CrosstabEditEvent "Eveniment" 0
menuText L CrosstabEditSite "Site" 0
menuText L CrosstabEditDate "Data" 0
menuText L CrosstabOpt "Afişa" 0
menuText L CrosstabOptAll "Toate-joaca-toate" 0
menuText L CrosstabOptSwiss "elvețian" 0
menuText L CrosstabOptKnockout "Eliminatoriu" 0
menuText L CrosstabOptAuto "Auto" 1
menuText L CrosstabOptAges "Vârstele în ani" 8
menuText L CrosstabOptNats "Naționalități" 0
menuText L CrosstabOptRatings "Evaluări" 0
menuText L CrosstabOptTitles "Titluri" 0
menuText L CrosstabOptBreaks "Scoruri de departajare" 4
menuText L CrosstabOptDeleted "Includeți jocurile șterse" 8
menuText L CrosstabOptColors "Culori (numai masa elvețiană)" 0
menuText L CrosstabOptColumnNumbers "Coloane numerotate (numai tabelul All-play-all)" 2
menuText L CrosstabOptGroup "Scoruri de grup" 0
menuText L CrosstabSort "Sorta" 0
menuText L CrosstabSortName "Nume" 0
menuText L CrosstabSortRating "Evaluare" 0
menuText L CrosstabSortScore "Scor" 0
menuText L CrosstabColor "Culoare" 0
menuText L CrosstabColorPlain "Text simplu" 0
menuText L CrosstabColorHyper "Hipertext" 0
menuText L CrosstabHelp "Ajutor" 0
menuText L CrosstabHelpCross "Crosstable Help" 0
menuText L CrosstabHelpIndex "Index de ajutor" 0
translate L SetFilter {Setați filtrul}
translate L AddToFilter {Adăugați la Filtru}
translate L Swiss {elvețian}
translate L Category {Categorie}

# Opening report window menus:
menuText L OprepFile "Fişier" 0
menuText L OprepFileText "Imprimați în fișier text..." 9
menuText L OprepFileHtml "Imprimați în fișier HTML..." 9
menuText L OprepFileOptions "Opțiuni..." 0
menuText L OprepFileClose "Închideți fereastra de raportare" 0
menuText L OprepFavorites "Favorite" 1
menuText L OprepFavoritesAdd "Adăugați raport..." 0
menuText L OprepFavoritesEdit "Editați preferințele raportului..." 0
menuText L OprepFavoritesGenerate "Generați rapoarte..." 0
menuText L OprepHelp "Ajutor" 0
menuText L OprepHelpReport "Deschiderea Ajutor raport" 0
menuText L OprepHelpIndex "Index de ajutor" 0

# Header search:
translate L HeaderSearch {Căutare antet}
translate L EndSideToMove {Partea de mutat la sfârșitul jocului}
translate L GamesWithNoECO {Jocuri fără ECO?}
translate L GameLength {Durata jocului}
translate L FindGamesWith {Găsiți jocuri cu steaguri}
translate L StdStart {Pornire non-standard}
translate L Promotions {Promoții}
translate L Variations {Variante}
translate L Annotations {Adnotări}
translate L DeleteFlag {Ștergeți steag}
translate L WhiteOpFlag {Deschidere albă}
translate L BlackOpFlag {Deschidere neagră}
translate L MiddlegameFlag {Jocul de mijloc}
translate L EndgameFlag {Finalul jocului}
translate L NoveltyFlag {Noutate}
translate L PawnFlag {Structura pionului}
translate L TacticsFlag {Tactici}
translate L QsideFlag {Joc Queenside}
translate L KsideFlag {Joacă Kingside}
translate L BrilliancyFlag {Strălucire}
translate L BlunderFlag {Gafă}
translate L UserFlag {Utilizator}
translate L PgnContains {PGN conține text}
translate L PgnTag {Etichetă}
translate L TagContains {conţine}
translate L TagValuesTip {Listați toate valorile acestei etichete (de exemplu, toți adnotatorii) și numărul de jocuri ale fiecăruia}
translate L TagValuesNone {Niciun joc nu are eticheta „%s”.}
translate L TagValuesTotal {%1$s nume, %2$s jocuri}
translate L EcoCodesTotal {%1$s coduri, %2$s jocuri}
translate L TagValuesWritten {Cu text}
translate L TagValuesReplaceTip {Selectați unul sau mai multe nume din listă și înlocuiți-le cu acesta}
translate L TagValuesConfirm {Schimbați eticheta "%1$s" din %2$s jocuri pentru "%3$s"?}
translate L Variant {Variantă}
translate L Annotator {Adnotator}
translate L Cmnts {Doar jocuri adnotate}

# Game list window:
translate L GlistNumber {Număr}
translate L GlistWhite {Alb}
translate L GlistBlack {Negru}
translate L GlistWElo {W-Elo}
translate L GlistBElo {B-Elo}
translate L GlistEvent {Eveniment}
translate L GlistSite {Site}
translate L GlistRound {Rundă}
translate L GlistDate {Data}
translate L GlistYear {An}
translate L GlistEDate {EventDate}
translate L GlistResult {Rezultat}
translate L GlistLength {Lungime}
translate L GlistCountry {Ţară}
translate L GlistECO {ECO}
translate L GlistOpening {Deschidere}
translate L GlistEndMaterial {Material final}
translate L GlistDeleted {Șters}
translate L GlistFlags {Steaguri}
translate L GlistVars {Variante}
translate L GlistComments {Comentarii}
translate L GlistAnnos {Adnotări}
translate L GlistStart {Început}
translate L GlistGameNumber {Numărul jocului}
translate L GlistAverageElo {Elo mediu}
translate L GlistRating {Evaluare}
translate L GlistFindText {Găsiți text}
translate L GlistMoveField {Mişcare}
translate L GlistEditField {Configurați}
translate L GlistAddField {Adăuga}
translate L GlistDeleteField {Elimina}
translate L GlistWidth {Lăţime}
translate L GlistAlign {Alinia}
translate L GlistAlignL {Aliniere: stânga}
translate L GlistAlignR {Aliniere: dreapta}
translate L GlistAlignC {Aliniere: centru}
translate L GlistColor {Culoare}
translate L GlistSep {Separator}
translate L GlistCurrentSep {-- Curent --}
translate L GlistNewSort {Nou}
translate L GlistAddToSort {Adăuga}

# base sorting
translate L GsortSort {Sorta...}
translate L GsortDate {Data}
translate L GsortYear {An}
translate L GsortEvent {Eveniment}
translate L GsortSite {Site}
translate L GsortRound {Rundă}
translate L GsortWhiteName {Nume alb}
translate L GsortBlackName {Nume negru}
translate L GsortECO {ECO}
translate L GsortResult {Rezultat}
translate L GsortMoveCount {Contor de mutare}
translate L GsortAverageElo {Elo mediu}
translate L GsortCountry {Ţară}
translate L GsortDeleted {Șters}
translate L GsortEventDate {Data evenimentului}
translate L GsortWhiteElo {Elo alb}
translate L GsortBlackElo {Elo negru}
translate L GsortComments {Comentarii}
translate L GsortVariations {Variante}
translate L GsortNAGs {NAG-uri}
translate L GsortAscending {Ascendent}
translate L GsortDescending {Descendent}
translate L GsortAdd {Adăuga}
translate L GsortStore {Magazin}
translate L GsortLoad {Încărca}

# menu shown with right mouse button down on game list.
translate L GlistRemoveSelectedFromFilter {Eliminați jocurile selectate din filtru}
translate L GlistExportSelected {Exportați jocurile selectate...}
translate L GlistRemoveThisGameFromFilter  {Eliminați acest joc din Filtru}
translate L GlistRemoveGameAndAboveFromFilter  {Eliminați jocul (și toate de mai sus) din Filtru}
translate L GlistRemoveGameAndBelowFromFilter  {Eliminați jocul (și toate de sub el) din Filtru}
translate L GlistDeleteGame {(Un)Ștergeți acest joc}
translate L GlistDeleteAllGames {Șterge toate jocurile din filtru}
translate L GlistUndeleteAllGames {Anulați ștergerea tuturor jocurilor din filtru}
translate L GlistMergeGameInBase {Îmbina jocul în}

# Maintenance window:
translate L DatabaseName {Numele bazei de date:}
translate L TypeIcon {Pictograma tip:}
translate L NumOfGames {Jocuri:}
translate L NumDeletedGames {Jocuri șterse:}
translate L NumFilterGames {Jocuri în filtru:}
translate L YearRange {Interval de ani:}
translate L RatingRange {Interval de evaluare:}
translate L Description {Descriere}
translate L Flag {Pavilion}
translate L CustomFlags {Steaguri personalizate}
translate L DeleteCurrent {Șterge jocul curent}
translate L DeleteFilter {Ștergeți jocurile de filtrare}
translate L DeleteAll {Șterge toate jocurile}
translate L UndeleteCurrent {Anulați ștergerea jocului curent}
translate L UndeleteFilter {Anulați ștergerea filtrului de jocuri}
translate L UndeleteAll {Anulați ștergerea tuturor jocurilor}
translate L DeleteTwins {Șterge jocurile gemene}
translate L MarkCurrent {Marcați jocul curent}
translate L MarkFilter {Marcați jocurile cu filtre}
translate L MarkAll {Marcați toate jocurile}
translate L UnmarkCurrent {Demarcați jocul curent}
translate L UnmarkFilter {Demarcați jocurile cu filtre}
translate L UnmarkAll {Demarcați toate jocurile}
translate L Spellchecking {Verificarea ortografică}
translate L Players {Jucători}
translate L Events {Evenimente}
translate L Sites {Site-uri}
translate L Rounds {Runde}
translate L DatabaseOps {Operațiuni cu baze de date}
translate L ReclassifyGames {ECO-clasificare jocuri}
translate L CompactDatabase {Baza de date compacta}
translate L SortDatabase {Sortați baza de date}
translate L AddEloRatings {Adăugați evaluări Elo}
translate L AutoloadGame {Încărcați automat numărul jocului}
translate L StripTags {Eliminați etichetele PGN}
translate L StripTag {Eticheta bandă}
translate L Cleaner {Mai curat}
translate L CleanerHelp {Scid Cleaner va efectua toate acțiunile de întreținere pe care le selectați din lista de mai jos, pe baza de date curentă.
Setările curente din clasificarea ECO și casetele de dialog de ștergere dublă se vor aplica dacă selectați acele funcții.}
translate L CleanerConfirm {Odată ce întreținerea Cleaner este pornită, aceasta nu poate fi întreruptă!

Acest lucru poate dura mult timp pentru o bază de date mare, în funcție de funcțiile pe care le-ați selectat și de setările lor curente.

Sigur doriți să începeți funcțiile de întreținere pe care le-ați selectat?}
# Twinchecker
translate L TwinCheckUndelete {a răsturna; „u” le anulează pe ambele)}
translate L TwinCheckprevPair {Perechea anterioară}
translate L TwinChecknextPair {Următoarea pereche}
translate L TwinChecker {scidCommunity: Verificator de joc dublu}
translate L TwinCheckTournament {Jocuri din turneu:}
translate L TwinCheckNoTwin {Nici un geamăn}
translate L TwinCheckNoTwinfound {Nu a fost detectat niciun geamăn pentru acest joc.\nNu arătați gemeni folosind această fereastră, trebuie mai întâi să utilizați funcția „Ștergeți jocurile gemene...”.}
translate L TwinCheckTag {Distribuie etichete...}
translate L TwinCheckFound1 {Scid a găsit jocuri duble $result}
translate L TwinCheckFound2 {și setați steagurile lor de ștergere}
translate L TwinCheckNoDelete {Nu există jocuri de șters în această bază de date.}
translate L TwinCriteria1 {Este posibil ca setările dvs. pentru găsirea de jocuri gemene să provoace ca jocurile non-gemeni cu mișcări similare să fie marcate ca gemeni.}
translate L TwinCriteria2 {Se recomandă ca dacă selectați „Nu” pentru „aceleași mișcări”, să selectați „Da” pentru setările de culori, eveniment, site, rundă, an și lună.\nDoriți să continuați și să ștergeți gemeni oricum?}
translate L TwinCriteria3 {Este recomandat să specificați „Da” pentru cel puțin două dintre setările „același site”, „aceeași rundă” și „același an”.\nDoriți să continuați și să ștergeți gemeni oricum?}
translate L TwinCriteriaConfirm {scidCommunity: Confirmați setările duble}
translate L TwinChangeTag "Schimbați următoarele etichete de joc:\n\n"
translate L AllocRatingDescription "Această comandă va folosi fișierul de verificare ortografică curent pentru a adăuga evaluări Elo la jocurile din această bază de date. Oriunde un jucător nu are o evaluare curentă, dar ratingul său la momentul jocului este listat în fișierul de verificare ortografică, acel rating va fi adăugat."
translate L RatingOverride "Suprascrie evaluările existente diferite de zero"
translate L AddRatings "Adăugați evaluări la:"
translate L AddedRatings {Scid a adăugat $r evaluări Elo în $g jocuri.}

#Bookmark editor
translate L NewSubmenu "Submeniu nou"

# Comment editor:
translate L AnnotationSymbols  {Simboluri de adnotare:}
translate L NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate L Comment {Comentariu:}
translate L Format {Format}
translate L Bold {Îndrăzneţ}
translate L Italic {Cursiv}
translate L Underline {Subliniați}
translate L TextColor {Culoarea textului...}
translate L CommentDefaultColor {Culoarea implicită a comentariilor...}
translate L CommentFont {Font...}
translate L RemoveFormatting {Eliminați formatarea}
translate L Family {Familial}
translate L Size {Dimensiune}
translate L FontSizeWarning {Dimensiunea fontului trebuie să fie un număr întreg pozitiv.}
translate L Green {Verde}
translate L Blue {Albastru}
translate L Red {Roşu}
translate L Brown {Maro}
translate L CustomColor {Culoare personalizata...}
translate L InsertMark {Introduceți marcajul}
translate L InsertMarkHelp {Inserare/eliminare marcaj: Selectați culoarea, tipul, pătratul.
Introduceți/eliminați săgeata: faceți clic dreapta pe două pătrate.}

# Nag buttons in comment editor:
translate L GoodMove {Bună mișcare}
translate L PoorMove {Slabă mișcare}
translate L ExcellentMove {Excelenta miscare}
translate L Blunder {Gafă}
translate L InterestingMove {Interesanta miscare}
translate L DubiousMove {Mișcare dubioasă}
translate L WhiteDecisiveAdvantage {Albul are un avantaj decisiv}
translate L BlackDecisiveAdvantage {Negrul are un avantaj decisiv}
translate L WhiteClearAdvantage {Albul are un avantaj clar}
translate L BlackClearAdvantage {Negrul are un avantaj clar}
translate L WhiteSlightAdvantage {Albul are un mic avantaj}
translate L BlackSlightAdvantage {Negrul are un mic avantaj}
translate L WhiteCrushing {Albul are un avantaj zdrobitor}
translate L BlackCrushing {Negrul are un avantaj zdrobitor}
translate L Equality {Egalitatea}
translate L Unclear {Neclar}
translate L Diagram {Diagramă}
translate L OnlyMove {Doar muta}
translate L ActiveEquality {Șanse egale, poziție activă}
translate L WhiteInitiative {Albul are inițiativa}
translate L BlackInitiative {Negrul are inițiativa}
translate L WhiteAttack {Albul are atacul}
translate L BlackAttack {Negrul are atacul}
translate L BetterIs {Mai bine este}
translate L WorseMove {Mișcare mai proastă}
translate L EquivalentMove {Mișcare echivalentă}

# Board search:
translate L BoardSearch {Căutare de bord}
translate L FilterOperation {Funcționare pe filtrul curent:}
translate L SearchAllOpenDatabases {Toate bazele de date deschise}
translate L SearchAllSkipped {Căutarea s-a oprit după o eroare. %d baze de date deschise nu au fost căutate.}

# Choosing the databases a search runs on:
translate L SelectDatabases {Baze de date}
translate L DBSelectTitle {Baze de date de căutat}
translate L SelectDBPreset {Presetat:}
translate L DBColumnName {Nume}
translate L DBColumnStatus {Stare}
translate L DBColumnGames {Jocuri}
translate L DBColumnMemory {Memorie}
translate L DBColumnFile {Fişier}
translate L DBColumnFolder {Pliant}
translate L DBStatusOpen {Deschide #%s}
translate L DBStatusClosed {Nu este deschis}
translate L DBSelectNone {Nicio bază de date selectată}
translate L DBSelectOne {%s (Baza de date %s)}
translate L DBSelectOneClosed {%s (nu deschis)}
translate L DBSelectMany {%s baze de date - %s nu deschis}
translate L DBSelectPicked {%s selectat - %s nu deschis}
translate L DBSelectSearchMany {Căutând %s filtrele bazelor de date.}
translate L DBSelectFailedOpen {%s bazele de date nu au putut fi deschise și nu au fost căutate: %s}
translate L DBSelectSets {Vizualizări}
translate L DBSelectSetsHint {O vizualizare arată rezultatul unei căutări în mai multe baze de date. Căutați din nou în interiorul lui pentru a o rafina.}
translate L DBSelectSet {Vedere}
translate L DBSelectSetUse {Căutați această vizualizare}
translate L DBSelectSetClose {Vedere aproape}
translate L MergedListTitle {Lista de jocuri îmbinată}
translate L MergedViewTitle {Vedere %s}
translate L MergedPrev {Pagina anterioară}
translate L MergedNext {Pagina următoare}
translate L MergedStatus {%s baze de date, %s jocuri; arătând %s}
translate L Number {Număr}
translate L MergedCopyPgn {Copiați jocurile ca PGN}
translate L MergedOneList {O singură listă în mod implicit}
translate L MergedDatabases {Baze de date (%s)}
translate L MergedPagerAuto {Auto (%s rânduri)}
translate L MergedPagerAll {Toate jocurile}
translate L MergedPagerCustom {Personalizat... %s}
translate L MergedPagerCustomAsk {Personalizat...}
translate L MergedPagerRows {Jocuri pe pagina:}
translate L MergedPagerPage {Pagină %s de %s}
translate L MergedMembersTitle {Baze de date}
translate L MergedMembersAdd {Adaugati baza de date...}
translate L MergedMembersRemove {Elimina}
translate L MergedNoSet {Această vizualizare nu este rezultatul unei căutări, deci nu are baze de date de editat.}
translate L MergedChainGone {Căutările care au făcut această vizualizare nu mai sunt disponibile, așa că o bază de date nu poate fi adusă la același rezultat.}
translate L MergedReplay {Se aplică căutările la %s}
translate L MergedStaleDatabase {O bază de date din această listă a fost închisă. Căutați din nou pentru a reîmprospăta lista.}
translate L MergedFlagFailed {%s dintre %s jocuri nu au putut fi modificate: [%s}
translate L SearchSetName {Vedere %s · %s}
translate L DBPresetReplace {Există o presetare cu acest nume — Salvare o înlocuiește.}
translate L DBPresetHint {Precompletat din bazele de date selectate; editați numele pentru a salva oa doua presetare peste aceleași baze de date.}
translate L DBPresetDelete {Ștergeți presetarea „%s”?}
translate L SearchResultGone {Partida din care provine acest rezultat nu mai este în acea bază de date.}
translate L FilterAnd {ȘI (filtru de restricționare)}
translate L FilterOr {SAU (Adaugă la filtru)}
translate L FilterIgnore {IGNORE (Resetați filtrul)}
translate L FilterInvert {Inversa}
translate L SearchType {Tip de căutare:}
translate L SearchBoardExact {Poziția exactă (toate piesele pe aceleași pătrate)}
translate L SearchBoardPawns {Pioni (același material, toți pionii pe aceleași pătrate)}
translate L SearchBoardFiles {Fișiere (același material, toți pionii pe aceleași fișiere)}
translate L SearchBoardAny {Oricare (același material, pioni și piese oriunde)}
translate L SearchInRefDatabase {Căutați în baza de date de referință}
translate L LookInVars {Uită-te în variații}

# Moves search:
translate L MovesSearchHint {SAN se mișcă în ordine, de ex. e4 e5 Nf3. "?" se potrivește cu orice mișcare.}
translate L LastMoveIsMate {Ultima mutare este prietene}

# Material search:
translate L MaterialSearch {Căutarea materialelor}
translate L Material {Material}
translate L Patterns {Modele}
translate L Zero {Zero}
translate L Any {Orice}
translate L CurrentBoard {Consiliul actual}
translate L CommonEndings {Terminații comune}
translate L CommonPatterns {Modele comune}
translate L MaterialDiff {Diferența materială}
translate L squares {pătrate}
translate L SameColor {Aceeași culoare}
translate L OppColor {Culoare opusa}
translate L Either {Oricum}
translate L MoveNumberRange {Mutați intervalul de numere}
translate L MatchForAtLeast {Se potrivește cel puțin}
translate L HalfMoves {jumătăţi de mişcări}

# Common endings in material search:
translate L EndingPawns {Terminații de pion}
translate L EndingRookVsPawns {Rook vs. Pion(i)}
translate L EndingRookPawnVsRook {Rook și 1 pion vs. Rook}
translate L EndingRookPawnsVsRook {Rook și Pion(i) vs. Rook}
translate L EndingRooks {Finalele Rook vs. Rook}
translate L EndingRooksPassedA {Rook vs. Rook se termină cu un pion A trecut}
translate L EndingRooksDouble {Terminații Double Rook}
translate L EndingBishops {Desinerile Bishop vs. Bishop}
translate L EndingBishopVsKnight {Finaluri Bishop vs Knight}
translate L EndingKnights {Finaluri Knight vs. Knight}
translate L EndingQueens {Finaluri Queen vs. Queen}
translate L EndingQueenPawnVsQueen {Regină și 1 pion împotriva reginei}
translate L BishopPairVsKnightPair {Doi episcopi vs. doi cavaleri}

# Common patterns in material search:
translate L PatternWhiteIQP {IQP alb}
translate L PatternWhiteIQPBreakE6 {IQP alb: d4-d5 break vs. e6}
translate L PatternWhiteIQPBreakC6 {IQP alb: d4-d5 break vs. c6}
translate L PatternBlackIQP {IQP negru}
translate L PatternWhiteBlackIQP {IQP alb vs. IQP negru}
translate L PatternCoupleC3D4 {Alb c3+d4 Cuplu de pion izolat}
translate L PatternHangingC5D5 {Pioni negri agățați pe c5 și d5}
translate L PatternMaroczy {Maroczy Center (cu pioni pe c4 și e4)}
translate L PatternRookSacC3 {Rook Sacrifice pe c3}
translate L PatternKc1Kg8 {O-O-O vs. O-O (Kc1 vs. Kg8)}
translate L PatternKg1Kc8 {O-O vs. O-O-O (Kg1 vs. Kc8)}
translate L PatternLightFian {Fianchettos pătrați lumini (Bishop-g2 vs. Bishop-b7)}
translate L PatternDarkFian {Fianchettos din pătrat întunecat (Bishop-b2 vs. Bishop-g7)}
translate L PatternFourFian {Patru Fianchettos (Episcopi pe b2,g2,b7,g7)}

# Game saving:
translate L SaveExtraTagsHint {Etichete suplimentare: (exemplu format: Adnotator „Anand, V”)}
translate L Today {Astăzi}
translate L ClassifyGame {Clasifica jocul}

# Setup position:
translate L EmptyBoard {Tablă goală}
translate L InitialBoard {Tabla initiala}
translate L Chess960Position: {Poziția Chess960 (0-959):}
translate L SideToMove {Partea de mișcare}
translate L MoveNumber {Mută ​​numărul}
translate L Castling {Rocare}
translate L EnPassantFile {En Passant file}
translate L ClearFen {Ștergeți FEN}
translate L PasteFen {Lipiți FEN}

translate L SaveAndContinue {Salvați și continuați}
translate L DiscardChangesAndContinue {Renunțați la modificări și continuați}
translate L GoBack {Întoarce-te}

# Replace move dialog:
translate L ReplaceMove {Înlocuiește mutarea}
translate L AddNewVar {Adăugați o nouă variantă}
translate L NewMainLine {Noua linie principală}
translate L ReplaceMoveMessage {O mutare există deja aici.

Puteți să-l înlocuiți, renunțând toate mișcările după el sau să adăugați mutarea dvs. ca o nouă variație.

(Puteți evita să vedeți acest mesaj în viitor dezactivând opțiunea „Întrebați înainte de a înlocui mișcările” din meniul Opțiuni: Mutări.)}

# Make database read-only dialog:
translate L ReadOnlyDialog {Dacă faceți această bază de date doar în citire, nu vor fi permise modificări.
Niciun joc nu poate fi salvat sau înlocuit și nicio steaguri de ștergere nu pot fi modificate.
Orice rezultate de sortare sau ECO-clasificare vor fi temporare.

Puteți face cu ușurință din nou baza de date inscriptabilă, prin închiderea și redeschiderea acesteia.

Chiar doriți să faceți această bază de date doar în citire?}

# Clear game dialog:
translate L ClearGameDialog {Acest joc a fost modificat.

Chiar doriți să continuați și să renunțați la modificările aduse?}

# Exit dialog:
translate L ExitDialog {Chiar vrei să ieși din Scid?}
translate L ExitUnsaved {Următoarele baze de date au modificări de joc nesalvate. Dacă ieșiți acum, aceste modificări se vor pierde.}

# Import window:
translate L PasteCurrentGame {Lipiți jocul curent}
translate L ImportHelp1 {Introduceți sau inserați un joc în format PGN în cadrul de mai sus.}
translate L ImportHelp2 {Orice erori la importul jocului vor fi afișate aici.}
translate L OverwriteExistingMoves {Suprascrieți mișcările existente?}

# ECO Browser:
translate L ECOAllSections {toate secțiunile ECO}
translate L ECOSection {Sectiunea ECO}
translate L ECOSummary {Rezumat pentru}
translate L ECOFrequency {Frecvența subcodurilor pentru}

# Opening Report:
translate L OprepReportFor {Raport pentru}
translate L OprepTitle {Raport de deschidere}
translate L OprepReport {Raport}
translate L OprepGenerated {Generat de}
translate L OprepStatsHist {Statistică și istorie}
translate L OprepStats {Statistici}
translate L OprepStatAll {Toate jocurile de raportare}
translate L OprepStatBoth {Ambele evaluate}
translate L OprepStatSince {Din moment ce}
translate L OprepOldest {Cele mai vechi jocuri}
translate L OprepNewest {Cele mai noi jocuri}
translate L OprepPopular {Popularitatea actuală}
translate L OprepFreqAll {Frecvența în toți anii:}
translate L OprepFreq1   {În 1 an până astăzi:}
translate L OprepFreq5   {În 5 ani până astăzi:}
translate L OprepFreq10  {În 10 ani până astăzi:}
translate L OprepEvery {o dată la %u jocuri}
translate L OprepUp {în %u%s din toți anii}
translate L OprepDown {în scădere cu %u%s din toți anii}
translate L OprepSame {nicio schimbare din toți anii}
translate L OprepMostFrequent {Cei mai frecventi jucători}
translate L OprepMostFrequentOpponents {Cei mai frecventi adversari}
translate L OprepRatingsPerf {Evaluări și performanță}
translate L OprepAvgPerf {Evaluări și performanțe medii}
translate L OprepWRating {Evaluare albă}
translate L OprepBRating {Evaluare neagră}
translate L OprepWPerf {Performanță albă}
translate L OprepBPerf {Performanță neagră}
translate L OprepHighRating {Jocuri cu cel mai mare rating mediu}
translate L OprepTrends {Tendințe de rezultate}
translate L OprepResults {Lungimi și frecvențe rezultate}
translate L OprepLength {Durata jocului}
translate L OprepFrequency {Frecvenţă}
translate L OprepWWins {Albul câștigă:}
translate L OprepBWins {Negrul câștigă:}
translate L OprepDraws {Remiză:}
translate L OprepWholeDB {întreaga bază de date}
translate L OprepShortest {Cele mai scurte victorii}
translate L OprepMovesThemes {Mișcări și teme}
translate L OprepMoveOrders {Mutați comenzile care ajung în poziția raportului}
translate L OprepMoveOrdersOne \
  {A existat un singur ordin de mutare care a ajuns în această poziție:}
translate L OprepMoveOrdersAll \
  {Au fost %u comenzi de mutare care au ajuns în această poziție:}
translate L OprepMoveOrdersMany \
  {Au fost %u comenzi de mutare care au ajuns în această poziție. Primele %u sunt:}
translate L OprepMovesFrom {Se deplasează din poziția raportului}
translate L OprepMostFrequentEcoCodes {Cele mai frecvente coduri ECO}
translate L OprepThemes {Teme poziționale}
translate L OprepThemeDescription {Frecvența temelor în primele %u mișcări ale fiecărui joc}
translate L OprepThemeSameCastling {Roca pe aceeași parte}
translate L OprepThemeOppCastling {Vizavi de roca}
translate L OprepThemeNoCastling {Amândoi Regii dezrodați}
translate L OprepThemeKPawnStorm {Furtuna de pioni din partea regelui}
translate L OprepThemeQueenswap {S-au schimbat regine}
translate L OprepThemeWIQP {Pion alb al reginei izolat}
translate L OprepThemeBIQP {Pion Regina Izolat Negru}
translate L OprepThemeWP567 {Pion alb pe locul 5/6/7}
translate L OprepThemeBP234 {Pionul Negru pe locul 2/3/4}
translate L OprepThemeOpenCDE {Deschideți fișierul c/d/e}
translate L OprepTheme1BishopPair {Doar o parte are pereche Bishop}
translate L OprepEndgames {Endgames}
translate L OprepReportGames {Raportează jocuri}
translate L OprepAllGames    {Toate jocurile}
translate L OprepEndClass {Material la sfârșitul fiecărui joc}
translate L OprepTheoryTable {Tabel Teoretic}
translate L OprepTableComment {Generat din %u jocuri cu cele mai bune cote.}
translate L OprepExtraMoves {Mișcări suplimentare de note în tabelul teoretic}
translate L OprepMaxGames {Maxim de jocuri la masa teoretică}
translate L OprepMergeMoves {Limita de mutare pentru jocurile îmbinate}
translate L OprepMergeUnique {Îmbină doar jocuri unice}
translate L OprepViewHTML {Vizualizați HTML}

# Player Report:
translate L PReportTitle {Raportul jucătorului}
translate L PReportColorWhite {cu piesele Albe}
translate L PReportColorBlack {cu piesele negre}
translate L PReportMoves {după %s}
translate L PReportOpenings {Deschideri}
translate L PReportClipbase {Goliți baza de clipuri și copiați în ea jocurile potrivite}

# Piece Tracker window:
translate L TrackerSelectSingle {Butonul stâng al mouse-ului selectează această piesă.}
translate L TrackerSelectPair {Butonul stâng al mouse-ului selectează această piesă; butonul din dreapta își selectează și fratele.}
translate L TrackerSelectPawn {Butonul stâng al mouse-ului selectează acest pion; butonul din dreapta selectează toți cei 8 pioni.}
translate L TrackerStat {Statistică}
translate L TrackerGames {% jocuri cu mutare în pătrat}
translate L TrackerTime {% timp pe fiecare pătrat}
translate L TrackerMoves {Mișcări}
translate L TrackerMovesStart {Introduceți numărul de mișcare unde ar trebui să înceapă urmărirea.}
translate L TrackerMovesStop {Introduceți numărul de mișcare unde urmărirea ar trebui să se oprească.}

# Game selection dialogs:
translate L SelectAllGames {Toate jocurile din baza de date}
translate L SelectFilterGames {Doar jocuri în filtru}
translate L SelectTournamentGames {Doar jocurile din turneul actual}
translate L SelectOlderGames {Doar jocuri mai vechi}

# Delete Twins window:
translate L TwinsNote {Pentru a fi gemeni, două jocuri trebuie să aibă cel puțin aceiași doi jucători, iar criteriile pe care le puteți seta mai jos. Când se găsește o pereche de gemeni, jocul mai scurt este șters. Sugestie: cel mai bine este să verificați ortografic baza de date înainte de a șterge gemeni, deoarece îmbunătățește detectarea gemenilor.}
translate L TwinsCriteria {Criterii: Jocurile duble trebuie să aibă...}
translate L TwinsWhich {Examinați ce jocuri}
translate L TwinsColors {Aceleași culori ale jucătorilor}
translate L TwinsEvent {Același eveniment}
translate L TwinsSite {Același site}
translate L TwinsRound {Aceeași rundă}
translate L TwinsYear {Același an}
translate L TwinsMonth {Aceeași lună}
translate L TwinsDay {În aceeași zi}
translate L TwinsResult {Același rezultat}
translate L TwinsECO {Același cod ECO}
translate L TwinsMoves {Aceleași mișcări}
translate L TwinsPlayers {Compararea numelor jucătorilor}
translate L TwinsPlayersExact {Potrivire exactă}
translate L TwinsPlayersPrefix {Doar primele 4 litere}
translate L TwinsWhen {Când ștergeți jocurile gemene}
translate L TwinsSkipShort {Ignorați toate jocurile sub 5 mutări}
translate L TwinsUndelete {Mai întâi anulați ștergerea tuturor jocurilor}
translate L TwinsSetFilter {Setați filtrul pentru toate jocurile gemene șterse}
translate L TwinsComments {Păstrați întotdeauna jocurile cu comentarii}
translate L TwinsVars {Păstrați întotdeauna jocuri cu variații}
translate L TwinsDeleteWhich {Șterge jocul}
translate L TwinsDeleteShorter {Joc mai scurt}
translate L TwinsDeleteOlder {Număr de joc mai mic}
translate L TwinsDeleteNewer {Număr de joc mai mare}
translate L TwinsDelete {Șterge jocuri}

# Name editor window:
translate L NameEditType {Tip de nume de editat}
translate L NameEditSelect {Jocuri de editat}
translate L NameEditReplace {Înlocui}
translate L NameEditWith {cu}
translate L NameEditMatches {Potriviri: apăsați Ctrl+1 până la Ctrl+9 pentru a selecta}
translate L NameEditWildcard {Wildcard pentru nume: * = orice caracter (1* = începe cu 1, *Whelan = se termină cu Whelan)}

# Check games window:
translate L CheckGames {Verificați jocurile}
translate L CheckGamesWhich {Verificați jocurile}
translate L CheckAll {Toate jocurile}
translate L CheckSelectFilterGames {Doar jocuri în filtru}

# Classify window:
translate L Classify {Clasifica}
translate L ClassifyWhich {ECO-Clasificați ce jocuri}
translate L ClassifyAll {Toate jocurile (suprascrieți vechile coduri ECO)}
translate L ClassifyYear {Toate jocurile jucate în ultimul an}
translate L ClassifyMonth {Toate jocurile jucate în ultima lună}
translate L ClassifyNew {Doar jocuri fără cod ECO încă}
translate L ClassifyCodes {Coduri ECO de utilizat}
translate L ClassifyBasic {Numai coduri de bază ("B12", ...)}
translate L ClassifyExtended {Extensii Scid ("B12j", ...)}
translate L ClassifyResult {Clasificare ECO finalizată: joc(uri) $result actualizat.}

# Compaction:
translate L NameFile {Fișier cu nume}
translate L GameFile {Fișierul jocului}
translate L Names {Nume}
translate L Unused {Nefolosit}
translate L SizeKb {Dimensiune (kb)}
translate L CurrentState {Starea actuală}
translate L AfterCompaction {După compactare}
translate L CompactNames {Fișier cu nume compact}
translate L CompactGames {Fișier de joc compact}
translate L NoUnusedNames "Nu există nume neutilizate, așa că fișierul de nume este deja complet compactat."
translate L NoUnusedGames "Fișierul jocului este deja complet compactat."
translate L GameFileCompacted {Fișierul jocului pentru baza de date a fost compactat.}

# Sorting:
translate L SortCriteria {Criterii}
translate L AddCriteria {Adăugați criterii}
translate L CommonSorts {Soiuri comune}
translate L Sort {Sorta}

# Exporting:
translate L AddToExistingFile {Adăugați jocuri la un fișier existent}
translate L ExportComments {Exportați comentariile}
translate L ExportVariations {Exportați variații}
translate L IndentComments {Indentarea comentariilor}
translate L IndentVariations {Variații de indentare}
translate L ExportColumnStyle {Stil de coloană (o mișcare pe linie)}
translate L ExportSymbolStyle {Stilul de adnotare simbolică:}
translate L ExportStripMarks {Eliminați codurile pătrate/săgeți din comentarii}
translate L OptionsExportEol {Terminații de rând:}
translate L OptionsExportEolNative {Nativ}
translate L OptionsPGNExport {Export PGN}
translate L OptionsTagOrderIntro {Ordinea etichetelor PGN rămase când scrieți un joc. Lista cu șapte etichete este întotdeauna scrisă primul, conform standardului PGN.}
translate L OptionsTagOrderStr {Lista cu șapte etichete (fixată): eveniment, site, dată, rotundă, alb, negru, rezultat}
translate L OptionsTagOrderWhite {Evaluare albă}
translate L OptionsTagOrderBlack {Evaluare neagră}
translate L OptionsTagOrderOthers {Alte etichete}
translate L OptionsTagOrderSort {Sortați alte etichete în ordine alfabetică (în caz contrar, ordinea originală)}
translate L Up {Sus}
translate L Down {Jos}

# Goto game/move dialogs:
translate L LoadGameNumber {Introduceți numărul jocului de încărcat:}
translate L GotoMoveNumber {Treci la mutarea numărului:}

# Copy games dialog:
translate L CopyAllGames {Copiați toate jocurile în}
translate L CopyGames {Jocuri de copiere}
translate L CopyConfirm {Chiar vrei să copiezi
 jocurile filtrate [::utils::thousands $nGamesToCopy].
 în baza de date „$fromName”
 la baza de date „$targetName”?}
translate L CopyErr {Nu se pot copia jocuri}
translate L CopyErrSource {baza de date sursă}
translate L CopyErrTarget {baza de date țintă}
translate L CopyErrNoGames {nu are jocuri în filtrul său}
translate L CopyErrReadOnly {este doar pentru citire}
translate L CopyErrNotOpen {nu este deschis}

# Colors:
translate L LightSquares {Pătrate ușoare}
translate L DarkSquares {Pătrate întunecate}
translate L PickColorFromScreen {Alegeți culoarea de pe ecran}
translate L SaveCurrentColors {Salvați culorile curente}
translate L SaveCurrentColorsHint {Adăugați culorile tablei curente la lista presetată}
translate L RemoveSavedColor {Eliminați această presetare de culoare salvată}
translate L ColorPresetExists {Aceste culori sunt deja salvate ca %d presetat}
translate L SelectedSquares {Pătrate selectate}
translate L SuggestedSquares {Patratele de mutare sugerate}
translate L WhitePieces {Bucăți albe}
translate L BlackPieces {Piese negre}
translate L WhiteBorder {Chenar alb}
translate L BlackBorder {Chenar negru}

# Novelty window:
translate L FindNovelty {Găsiți noutate}
translate L Novelty {Noutate}
translate L NoveltyInterrupt {Căutare de noutate întreruptă}
translate L NoveltyNone {Nu s-a găsit nicio noutate pentru acest joc}
translate L NoveltyHelp {Scid va găsi prima mișcare a jocului curent care ajunge într-o poziție negăsită în baza de date selectată sau în cartea de deschideri ECO.}

# Sounds configuration:
translate L SoundsFolder {Folder cu fișiere de sunet}
translate L SoundsFolderHelp {Dosarul ar trebui să conțină fișierele King.wav, a.wav, 1.wav etc}
translate L SoundsTheme {Tema sonoră}
translate L SoundsThemeDefault {Implicit (Scid)}
translate L SoundsThemeHelp {Sunetele de mutare/eveniment provin din tema selectată. Pentru a adăuga o temă personalizată, copiați un folder cu propriile sunete în directorul de teme.}
translate L SoundsAnnounceOptions {Mutați opțiunile de anunț}
translate L SoundsAnnounceNew {Anunțați mișcări noi pe măsură ce sunt făcute}
translate L SoundsMoveSoundOnly {Mutați numai sunetul (dezactivați anunțurile)}
translate L SoundsAnnounceForward {Anunțați mișcări atunci când avansați cu o mișcare}
translate L SoundsAnnounceBack {Anunțați când vă retrageți sau vă întoarceți cu o mișcare}
translate L SoundsAnnotationCues {Indici sonori pentru adnotări (!!, !, !?, ?!, ?, ??) și comentarii atunci când mergi mai departe}
translate L SoundsSoundDisabled {Scid nu a putut găsi pachetul audio Snack la pornire;\nSunetul este dezactivat.}

# Upgrading databases:
translate L Upgrading {Actualizare}
translate L ConfirmOpenNew {Aceasta este o bază de date în format vechi (Scid 3) care nu poate fi deschisă în Scid 4, dar o versiune în format nou (Scid 4) a fost deja creată.

Doriți să deschideți versiunea în format nou a bazei de date?}
translate L ConfirmUpgrade {Aceasta este o bază de date în format vechi (Scid 3). O versiune de nou format a bazei de date trebuie creată înainte de a putea fi utilizată în Scid 4.

Actualizarea va crea o nouă versiune a bazei de date și după aceea va elimina fișierele originale.

Acest lucru poate dura ceva timp, dar trebuie făcut o singură dată. Puteți anula dacă durează prea mult.

Doriți să actualizați această bază de date acum?}

# Recent files options:
translate L RecentFilesMenu {Numărul de fișiere recente din meniul Fișier}
translate L RecentFilesExtra {Numărul de fișiere recente în submeniul suplimentar}

# My Player Names options:
translate L MyPlayerNamesDescription {Introduceți mai jos o listă cu numele jucătorilor preferați, câte un nume pe linie. Caracterele metalice (de exemplu, „?” pentru orice caracter unic, „*” pentru orice secvență de caractere) sunt permise.
De fiecare dată când se încarcă un joc cu un jucător în listă, tabla de șah din fereastra principală va fi rotită dacă este necesar pentru a afișa jocul din perspectiva jucătorului respectiv.}

# Computer Tournament:
translate L configComp {Configurați turneul}
translate L Tournament {turneu}
translate L Available {Disponibil}
translate L Selected {Selectat}
translate L RoundRobin {Round Robin}
translate L Gauntlet {Mănuşă}
translate L CompGameNext {Următorul joc:}
translate L TimeperGame {Timp per\Joc}
translate L TimeperMove {Timp per\Mutare}
translate L compStoreTime {Ora magazinului:}
translate L Clock {Ceas}
translate L compConcurrent {Jocuri concurente:}
translate L compShowBoards {Afișați panouri}
translate L compCarousel {Sistem de carusel}
translate L compSaveEval {Salvați evaluarea}
translate L compCanceledGames {Jocuri anulate sau expirate:}
translate L Replay {Reluare}
translate L compStart {Început}
translate L compSave {Economisiți după fiecare joc}
translate L compStop {Opriți după sfârșitul actului. joc}
translate L compRunning {Turneu în desfășurare}
translate L Restart {Repornire}
translate L compFinished {Turneul terminat}
translate L compStopped {Turneul s-a oprit}
translate L compForceDraw {Remiză forțată}
translate L compForceResign {Demisia forțată}
translate L compAfterMove {După mutare:}
translate L compNumMoves {Număr mișcări:}
translate L compScoreLess {Scor <:}
translate L compScoreGreater {Scor >:}
translate L compRepeatReverse {Repetați invers}

#Coach
translate L showblunderexists {arată că gafa există}
translate L showblundervalue {arata valoarea gafei}
translate L showscore {arată scorul}
translate L coachgame {joc antrenor}
translate L white {alb}
translate L black {negru}
translate L both {ambele}
translate L configurePlayEngine {Joacă împotriva motorului}
translate L UseChessClock {Folosește ceasul de șah}
translate L Play {Juca}
translate L Noblunder {Fără gafă}
translate L blunder {gafă}
translate L Noinfo {-- Fara informatii --}
translate L moveblunderthreshold {mutarea este o gafă dacă pierderea este mai mare decât}
translate L limitanalysis {limitează timpul de analiză a motorului}
translate L seconds {secunde}
translate L Abort {Avorta}
translate L Resume {Relua}
translate L OutOfOpening {Din deschidere}
translate L NotFollowedLine {Nu ai urmat linia}
translate L DoYouWantContinue {Vrei să continui?}
translate L CoachIsWatching {Antrenorul urmărește}
translate L Ponder {Gândire permanentă}
translate L LimitELO {Limitați puterea ELO}
translate L DubiousMovePlayedTakeBack {Mișcare dubioasă a fost jucată, vrei să o luăm înapoi?}
translate L WeakMovePlayedTakeBack {S-a jucat o mișcare slabă, vrei să o luăm înapoi?}
translate L BadMovePlayedTakeBack {Mișcare proastă a fost jucată, vrei să o luăm înapoi?}
translate L Iresign {demisionez}
translate L ResultSaved {Rezultat salvat}
translate L yourmoveisnotgood {miscarea ta nu este buna}
translate L EndOfVar {Sfârșitul variației}
translate L Openingtrainer {Antrenor de deschidere}
translate L DisplayCM {Afișați mișcările candidatului}
translate L DisplayCMValue {Afișează valoarea mișcărilor candidatului}
translate L DisplayOpeningStats {Afișează statistici}
translate L ShowReport {Afișează raportul}
translate L NumberOfGoodMovesPlayed {mișcări bune jucate}
translate L NumberOfDubiousMovesPlayed {mișcări dubioase jucate}
translate L NumberOfMovesPlayedNotInRepertoire {mișcări jucate nu în repertoriu}
translate L NumberOfTimesPositionEncountered {ori poziția întâlnită}
translate L PlayerBestMove  {Permiteți numai cele mai bune mișcări}
translate L OpponentBestMove {Adversarul joacă cele mai bune mișcări}
translate L OnlyFlaggedLines {Doar linii marcate}
translate L resetStats {Resetați statisticile}
translate L Repertoiretrainingconfiguration {Configurarea antrenamentului în repertoriu}
translate L Loadingrepertoire {Se încarcă repertoriu}
translate L Movesloaded {Mișcările încărcate}
translate L Repertoirenotfound {Repertoriul nu a fost găsit}
translate L Openfirstrepertoirewithtype {Deschideți mai întâi o bază de date de repertoriu cu pictograma/tipul setat în partea dreaptă}
translate L Movenotinrepertoire {Nu mutați în repertoriu}
translate L PositionsInRepertoire {Poziții în repertoriu}
translate L PositionsNotPlayed {Poziții nejucate}
translate L PositionsPlayed {Pozițiile jucate}
translate L Success {Succes}
translate L DubiousMoves {Mișcări dubioase}
translate L OutOfRepertoire {OutOfRepertoire}
translate L ConfigureTactics {Configurați tacticile}
translate L ResetScores {Resetează scorurile}
translate L LoadingBase {Baza de încărcare}
translate L Tactics {Tactici}
translate L ShowSolution {Arată soluția}
translate L NextExercise {Următorul exercițiu}
translate L PrevExercise {Exercițiul anterior}
translate L StopTraining {Opriți antrenamentul}
translate L Next {Următorul}
translate L ResettingScore {Resetarea scorului}
translate L LoadingGame {Se încarcă jocul}
translate L MateFound {Mate găsit}
translate L BestSolutionNotFound {Cea mai bună soluție NU a fost găsită!}
translate L MateNotFound {Mate nu a fost găsit}
translate L ShorterMateExists {Perechea mai scundă există}
translate L ScorePlayed {Scor jucat}
translate L Expected {aşteptat}
translate L ChooseTrainingBase {Alegeți baza de antrenament}
translate L Thinking {Gândire}
translate L AnalyzeDone {Analiza gata}
translate L WinWonGame {Câștigă jocul câștigat}
translate L TacticsEngineStartFail {Motorul de tactică nu a pornit: %s}
translate L TacticsEngineGone {Motorul de tactică s-a oprit: %s}
translate L TacticsNoAssessment {Motorul nu a returnat nicio evaluare pentru această poziție}
translate L Lines {Linii}
translate L ConfigureUCIengine {Configurați motorul UCI}
translate L SpecificOpening {Deschidere specifica}
translate L StartNewGame {Începeți un nou joc}
translate L Opening {Deschidere}
translate L StartFromCurrentPosition {Începeți de la poziția curentă}
translate L ShowDigitalClock {Show digital clock}
translate L ClockFromGame {Start from the time recorded in the game}
translate L ClocksContinued {Clocks continued from the game}
translate L ClocksRestarted {Clocks restarted}
translate L FixedDepth {Adâncime fixă}
translate L Nodes {Noduri}
translate L Depth {Adâncime}
translate L Time {Timp}
translate L SecondsPerMove {Secunde pe mișcare}
translate L Engine {Motor}
translate L TimeMode {Modul de timp}
translate L TimeBonus {Timp + bonus}
translate L TimeMin {min}
translate L TimeSec {sec}
translate L AllExercisesDone {Toate exercițiile făcute}
translate L FindOpeningErrors {Găsiți erori de deschidere}
translate L MarkTacticalExercises {Marcați exercițiile tactice}
translate L UseBook {Folosește cartea}
translate L MultiPV {Variații multiple}
translate L Hash {Memoria hash}
translate L OwnBook {Folosește cartea motorului}
translate L BookFile {Cartea de deschidere}
translate L AddScoreToShortAnnotations {Adăugați scor la adnotări}
translate L AddScoreToAllMoves {Adaugă scor la toate mișcările}
translate L Export {Export}
translate L BookPartiallyLoaded {Cartea încărcată parțial}
# Opening names used in tacgame.tcl
translate L Reti {Reti}
translate L English {engleză}
translate L d4Nf6Miscellaneous {1.d4 Nf6 Diverse}
translate L Trompowsky {Trompowsky}
translate L Budapest {Budapesta}
translate L OldIndian {vechi indian}
translate L BenkoGambit {Benko Gambit}
translate L ModernBenoni {Benoni modern}
translate L DutchDefence {Apărarea olandeză}
translate L Scandinavian {scandinav}
translate L AlekhineDefence {Apărarea Alekhine}
translate L Pirc {Pirc}
translate L CaroKann {Caro-Kann}
translate L CaroKannAdvance {Caro-Kann Advance}
translate L Sicilian {sicilian}
translate L SicilianAlapin {Alapin sicilian}
translate L SicilianClosed {Sicilian închis}
translate L SicilianRauzer {Rauzer sicilian}
translate L SicilianDragon {Dragonul sicilian}
translate L SicilianScheveningen {Scheveningen sicilian}
translate L SicilianNajdorf {Najdorf siciliană}
translate L OpenGame {Joc deschis}
translate L Vienna {Viena}
translate L KingsGambit {Gambitul Regelui}
translate L RussianGame {Joc rusesc}
translate L ItalianTwoKnights {Italian/Doi Cavaleri}
translate L Spanish {spaniolă}
translate L SpanishExchange {Schimb spaniol}
translate L SpanishOpen {Openul Spaniei}
translate L SpanishClosed {Spaniolă închis}
translate L FrenchDefence {Apărarea franceză}
translate L FrenchAdvance {Avansul francez}
translate L FrenchTarrasch {Tarrasch francez}
translate L FrenchWinawer {Winawer francez}
translate L FrenchExchange {Schimbul francez}
translate L QueensPawn {Pionul Reginei}
translate L Slav {Slav}
translate L QGA {QGA}
translate L QGD {QGD}
translate L QGDExchange {Schimb QGD}
translate L SemiSlav {Semislav}
translate L QGDwithBg5 {QGD cu Bg5}
translate L QGDOrthodox {QGD ortodox}
translate L Grunfeld {Grünfeld}
translate L GrunfeldExchange {Bursa Grünfeld}
translate L GrunfeldRussian {Grünfeld rus}
translate L Catalan {catalan}
translate L CatalanOpen {Catalan Open}
translate L CatalanClosed {Catalan Închis}
translate L QueensIndian {Indianul Reginei}
translate L NimzoIndian {Nimzo-indian}
translate L NimzoIndianClassical {Clasic nimzo-indian}
translate L NimzoIndianRubinstein {Rubinstein nimzo-indian}
translate L KingsIndian {Indianul Regelui}
translate L KingsIndianSamisch {Sämisch indian al regelui}
translate L KingsIndianMainLine {King's Indian Main Line}

# FICS
translate L ConfigureFics {Configurați FICS}
translate L FICSGuest {Conectați-vă ca invitat}
translate L FICSServerPort {Port server}
translate L FICSServerAddress {Adresa IP}
translate L FICSRefresh {Reîmprospăta}
translate L FICSTimesealPort {Port Timeseal}
translate L FICSSilence {Filtru de consolă}
translate L FICSOffers {Oferte}
translate L FICSConsole {Consolă}
translate L FICSGames {Jocuri}
translate L FICSUnobserve {Nu mai observa jocul}
translate L FICSProfile {Afișați istoricul și profilul dvs}
translate L FICSRelayedGames {Jocuri transmise}
translate L FICSFindOpponent {Găsiți un adversar}
translate L FICSTakeback {Reluare}
translate L FICSTakeback2 {Reluare 2}
translate L FICSInitTime {Timp inițial (min)}
translate L FICSIncrement {Creștere (sec)}
translate L FICSRatedGame {Joc evaluat}
translate L FICSAutoColour {automat}
translate L FICSManualConfirm {confirma manual}
translate L FICSFilterFormula {Filtrați cu formula}
translate L FICSIssueSeek {Căutarea problemei}
translate L FICSChallenge {Provocare}
translate L FICSAccept {Acceptați?}
translate L FICSDecline {declin}
translate L FICSColour {Culoare}
translate L FICSSend {trimite}
translate L FICSConnect {Conectați-vă}
translate L FICSdefaultuservars {Utilizați variabile implicite}
translate L FICSObserveconfirm {Vrei să observi jocul}
translate L FICSpremove {Activați premove}
translate L FICSObserve {Observați}
translate L FICSRatedGames {Jocuri evaluate}
translate L FICSUnratedGames {Jocuri neevaluate}
translate L FICSRated {Evaluat}
translate L FICSUnrated {Neevaluat}
translate L FICSRegisteredPlayer {Doar jucător înregistrat}
translate L FICSFreePlayer {Doar jucător gratuit}
translate L FICSNetError {Eroare de rețea\Nu se poate conecta la}
translate L OptionsFICS {FICS}
translate L FICSTerminalColor {Culoarea terminalului}
translate L FICSTextColor {Culoarea textului}

# Game review

# Correspondence Chess Dialogs:
translate L CCDlgCGeneraloptions {Opțiuni generale}
translate L CCDlgLoginName  {Nume de conectare:}
translate L CCDlgPassword   {Parolă:}
translate L CCDlgShowPassword {Afișați parola}

# Rotate the board (board context menu)
translate L IERotate  {Roti}

translate L Board {Bord}
translate L showGameInfo {Afișează informații despre joc}
translate L autoResizeBoard {Redimensionarea automată a plăcii}
translate L DockTop {Mutați sus}
translate L DockBottom {Mutați în jos}
translate L DockLeft {Deplasați la stânga}
translate L DockRight {Deplasați-vă la dreapta}
translate L Undock {Deconectați}
translate L Dock {Andocare}

# Switcher window
translate L AboutDatabase {Despre această bază de date}
translate L ChangeIcon {Alege pictograma baza de date...}
translate L NewGameListWindow {Noua fereastră de listă de jocuri}
translate L LoadatStartup {Încărcați la pornire}

# Gamelist window
translate L ShowHideDB {Afișați/Ascundeți bazele de date}
translate L ChangeFilter {Schimbați filtrul}
translate L ChangeLayout {Încărcați/Salvați/Modificați criteriile de sortare și aspectul coloanei}
translate L ShowHideStatistic {Afișați/Ascundeți statisticile}
translate L BoardFilter {Afișați numai jocurile care se potrivesc cu poziția curentă pe tablă}
translate L CopyGameTo {Copiați jocul în}
translate L FindBar {Găsiți Bar}
translate L FindCurrentGame {Găsiți jocul curent}
translate L DeleteGame {Șterge jocul}
translate L UndeleteGame {Anulați ștergerea jocului}
translate L ResetSort {Resetează sortarea}
translate L LayoutExists {Aspectul „%s” există deja.}
translate L ConfirmDeleteLayout {Sigur doriți să ștergeți aspectul „%s”?}
translate L NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate L ConfirmStripGames {Eliminați adnotările din %d jocuri selectate?}

translate L ConvertNullMove {Convertiți mișcările nule în comentarii}
translate L ExportNagComments {Scrieți simbolurile Lichess ignoră (mușcare mai bună, mișcare mai proastă...) ca comentarii}
translate L SetupBoard {Placă de configurare}
translate L Rotate {Roti}
translate L SwitchColors {Schimbați culorile}
translate L FlipBoard {Flip Board}
translate L Board3D {Placă 3D}
translate L Board3DReset {Resetați}
translate L Board3DResetTip {Resetați camera la vizualizarea implicită}
translate L Board3DZoomIn {Măriți}
translate L Board3DZoomOut {Micșorați}
translate L Board3DDragToRotate {Trageți pentru a roti}
translate L Board3DScrollToZoom {Derulați pentru a mări}
translate L ImportPGN {Importați jocul PGN}
translate L ImportingFiles {Importul fișierelor PGN în}
translate L ImportingFrom {Import de la}
translate L ImportingIn {Importă jocuri în}
translate L ChessBaseDatabases {baze de date ChessBase}
translate L ExportToChessBase {Exportați în ChessBase}
translate L ChessBaseExportNote {Creează o bază de date ChessBase în formatul 2CBH, care se deschide în ChessBase 17 (2022) și mai târziu.}
translate L ExportingTo {Se exportă către}
translate L Exported {Exportat}
translate L ExportLeftOut {Lăsat afară, ChessBase nu le poate stoca: etichete %d, %d NAG-uri suplimentare, %d pătrate sau săgeți care nu sunt verzi, galbene sau roșii.}
translate L ImportExportFolderTitle {Importă sau exportă baze de date}
translate L SourceFolder {Dosar sursă:}
translate L DestinationFolder {Dosarul de destinație:}
translate L KeepFolderStructure {Păstrați structura folderului}
translate L KeepFolderStructureHelp {Fiecare subfolder al sursei primește același subdosar în destinație.}
translate L AllInOneFolder {Toate într-un singur folder}
translate L AllInOneFolderHelp {Fiecare bază de date merge direct în folderul de destinație; numele repetate primesc _2, _3...}
translate L ConvertFolderNote {Fiecare fișier .pgn, .2cbh și .cbh, inclusiv subfolderele, devine o nouă bază de date Scid (.si5). Bazele de date aflate deja în destinație sunt lăsate neatinse.}
translate L FolderImport {Import: fișierele PGN și ChessBase devin baze de date Scid}
translate L FolderExport {Export: bazele de date Scid devin baze de date ChessBase (2CBH)}
translate L ExportFolderNote {Fiecare bază de date Scid (.si5), inclusiv subfolderele, devine o nouă bază de date ChessBase (.2cbh). Bazele de date aflate deja în destinație sunt lăsate neatinse.}
translate L Convert {Convertit}
translate L ChooseBothFolders {Alegeți un folder sursă existent și un folder de destinație existent.}
translate L AlreadyExistsSkipped {omis, există deja}
translate L CannotRemoveFile {Nu s-a putut elimina un fișier de bază de date parțial:}
translate L ConvertFolderDone {Baze de date create: %d, a omis: %d, a eșuat: %d.}
translate L PgnAndChessBase {Fișiere PGN și ChessBase}
translate L ImportErrorsWarnings {Erori/avertismente:}
translate L NoImportErrorsWarnings {fără erori sau avertismente.}
translate L UseLastTag {Folosiți etichetele ultimului\njoc}
translate L Random {Aleatoriu}
translate L BackToMainline {Reveniți la linia principală}
translate L LeaveVariant {Lasă varianta}
translate L Autoplay {Redare automată}
translate L ShowHideCoords {Afișare/Ascunde Coord.}
translate L ShowHideEvalBar {Afișați/Ascundeți bara de evaluare}
translate L ShowHideMaterial {Afișați/Ascundeți materialul}
translate L SelectMarker {Selectați Marker}
translate L FullScreen {Ecran complet}
translate L FilterStatistic {Filtru Statistici}
translate L MakeCorrections {Faceți corecții}
translate L Surnames {Nume de familie}
translate L Ambiguous {Ambiguu}

#Preferences Dialog
translate L OptionsToolbar "Bara de instrumente"
translate L OptionsBoard "Tablă de şah"
translate L OptionsAnalysis {Analiză}
translate L OptionsSearch {Căutare}
translate L OptionsSearchKeepAbove {Păstrați ferestrele de căutare deasupra ferestrei principale}
translate L OptionsSearchCloseAfter {Închideți o fereastră de căutare după o căutare}
translate L OptionsMisc {Diverse}
translate L OptionsQuickFindOwnRow {Plasați bara de căutare rapidă pe propriul rând}
translate L OptionsQuickFindOwnRowDesc {Afișați bara de căutare rapidă pe un rând separat de sub bara de meniu în loc de lângă Ajutor în bara de sus.}
translate L OptionsEvalBarRange {Gama bară de evaluare}
translate L OptionsBoardSize "Dimensiunea plăcii"
translate L OptionsBoardPieces "Stil Piesa"
translate L OptionsInternationalization "Internaționalizarea"
translate L OptionsTablebaseDir "Selectați până la 4 dosare de bază de tabel:"

# Evaluation bar
translate L BestMoveArrow "Cea mai bună săgeată de mișcare"
translate L NewLocalEngine "+ Motor nou..."

# Batch Annotate
translate L BatchAnnotate {Adnotare lot}
translate L BatchEngineSelection {Selectarea motorului}
translate L BatchChessEngine {Motor de șah:}
translate L BatchNumberOfInstances {Număr de instanțe:}
translate L BatchTimePerMove {Timp pe mișcare (sec):}
translate L BatchAnnotateBlunders {Adnotați numai gafele}
translate L BatchBlunderThreshold {Pragul de gafă:}
translate L BatchVariationLength {Lungimea variației (mușcări):}
translate L BatchOpeningBook {Cartea de deschidere}
translate L BatchUseBook {Folosește Cartea}
translate L BatchAnnotateVariations {Adnotați variațiile}
translate L BatchShortAnnotations {Adnotări scurte}
translate L BatchAddScoreToShort {Adăugați scor la adnotările scurte}
translate L BatchClearOld {Ștergeți comentariile și variantele vechi}
translate L BatchInitializingEngines {Se inițializează motoarele...}
translate L BatchAnalyzingGames {Se analizează jocurile...}
translate L BatchProgress {Adnotarea lotului de progres}
translate L BatchComplete {Adnotarea lotului finalizată!}
translate L BatchCancelled {Adnotarea lotului a fost anulată}
translate L BatchStart {Început}
translate L BatchCancel {Anula}
translate L BatchCompleted {completat}
translate L BatchGames {jocuri}
translate L BatchProcessed {prelucrate}
translate L BatchUnscoredPlies {semimutări fără verdict: %s}
translate L TablebaseWindow {Fereastra Tablebase}
translate L TBWinMoves {--- Mișcări câștigătoare ---}
translate L TBDrawMoves {--- Mișcări de desen ---}
translate L TBLossMoves {--- Mișcări pierdute ---}
translate L TBUnknownMoves {--- Mișcări necunoscute ---}
translate L TBNoMoves {Nu au fost găsite mișcări legale.}
translate L TBTooMany {Prea multe piese. Baza de masă Lichess acceptă până la 7 piese.}
translate L TBQuerying {Se interogează API-ul Lichess...}
translate L TBError {Eroare la lansarea curl pentru a interoga Lichess.}
translate L TBQueryError {Răspuns nevalid de la API-ul tablebase.}
translate L TBNotFound {Poziția nu a fost găsită în baza de tabele sau eroare API.}
translate L TBCategory {Categoria postului:}
translate L TBTrainingHidden {(Modul de antrenament; rezultatele sunt ascunse)}
translate L TBRefresh {Reîmprospăta}
translate L TBLookupTitle {Căutare la bază de tabel}
translate L TBResultTitle {Lichess Rezultatul bazei de masă de final de joc}
translate L TBPosition {Poziţie:}
translate L TBBestMove {Cea mai bună mișcare: %s}
translate L TBLookupFailed {Nu s-a putut interoga baza de tabel: %s}
translate L TBEmptyResponse {Baza de tabele a returnat un răspuns gol.\n\nAceasta înseamnă de obicei că solicitarea a fost blocată (proxy, firewall sau antivirus) sau conexiunea la rețea a eșuat. Vă rugăm să încercați din nou.}
translate L TBUnexpectedResponse {Răspuns neașteptat de la baza de tabele:}
translate L TBNoCategory {Nu s-a putut citi răspunsul bazei de tabel (fără câmp de categorie):}
translate L TBWin {Această poziție este **câștigătoare** pentru %s.}
translate L TBWinDTZ {Poziția poate fi câștigată în %s jumătăți de mișcare la următoarea captură sau mutare de pion.}
translate L TBWinMate {Asociere forțată în %s jumătăți de mișcări.}
translate L TBLoss {Această poziție este **pierde** pentru %s (câștigătoare pentru %s).}
translate L TBLossDTZ {%s poate câștiga în %s jumătăți de mișcare la următoarea captură sau mutare de pion.}
translate L TBLossMate {%s are un partener forțat în %s jumătăți de mișcări.}
translate L TBDraw {Această poziție este o **remiză** cu joc perfect.}
translate L TBCursedWin {Această poziție este un **câștig blestemat** pentru %s.}
translate L TBCursedWinWhy {În timp ce câștigi din punct de vedere tehnic, regula celor 50 de mișcări va fi atinsă înainte de conversie, cu excepția cazului în care adversarul face o greșeală.}
translate L TBBlessedLoss {Această poziție este o **pierdere binecuvântată** pentru %s.}
translate L TBBlessedLossWhy {În timp ce pierde din punct de vedere tehnic, %s poate forța o egalitate prin regula celor 50 de mișcări cu apărare perfectă.}
translate L TBMaybeWin {Această poziție este o **câștig probabil** pentru %s (analiza parțială a 8 persoane).}
translate L TBMaybeWinWhy {Analiza bazei de masă este incompletă pentru această poziție de 8 oameni, dar datele disponibile sugerează o poziție câștigătoare.}
translate L TBMaybeLoss {Această poziție este o **pierdere probabilă** pentru %s (analiza parțială a 8 persoane).}
translate L TBMaybeLossWhy {Analiza bazei de masă este incompletă pentru această poziție de 8 oameni, dar datele disponibile sugerează o poziție în pierdere.}
translate L TBDistanceToConversion {Distanța până la conversie: %s jumătăți de mișcări.}
translate L TBOutsideCoverage {Această poziție este în afara acoperirii bazei de masă.}
translate L TBSyzygyWin {Această poziție este **câștigătoare** pentru %s, dar regula celor 50 de mișcări poate permite o remiză.}
translate L TBSyzygyWinWhy {Distanța de la baza de masă până la următoarea captură sau mutarea pionului este rotunjită, astfel încât nu poate spune dacă câștigul sosește la timp.}
translate L TBSyzygyLoss {Această poziție este **în pierdere** pentru %s, dar regula celor 50 de mișcări poate permite o remiză.}
translate L TBSyzygyLossWhy {Distanța bazei de masă până la următoarea captură sau mutare a pionului este rotunjită, așa că nu poate spune dacă %s câștigă la timp.}

# ICCF (International Correspondence Chess Federation)
menuText L ToolsTrainICCF "Joacă pe ICCF" 0 {Joacă pe ICCF}
translate L ICCFTitle {Joacă pe ICCF}
translate L ICCFLogin {Nume de utilizator}
translate L ICCFPassword {Parolă}
translate L ICCFConnect {Conectați-vă}
translate L ICCFClose {Aproape}
translate L ICCFUpdateGames {Actualizați jocuri}
translate L ICCFSendMoves {Trimiteți mișcări}
translate L ICCFEvaluate {Evalua}
translate L ICCFEvaluating {Se evaluează jocul %s din %s...}
translate L ICCFEvaluated {Evaluat: %s mișcări adăugate, %s a omis, %s a eșuat}
translate L ICCFEvaluateNoEngine {Nu este disponibil niciun motor. Mai întâi, atribuiți un motor comenzii rapide F2 în Configurare motoare.}
translate L ICCFYourMessage {Mesajul dvs}
translate L ICCFGameID {Joc}
translate L ICCFOpponent {Adversar}
translate L ICCFEvent {Eveniment}
translate L ICCFLastMove {Ultima mutare}
translate L ICCFSent {Trimis}
translate L ICCFYourMove {Mișcarea ta}
translate L ICCFOfferDraw {Tragere la sorti}
translate L ICCFResign {Demisiona}
translate L ICCFWaiting {Aşteptare}
translate L ICCFYourTurn {Rândul tău}
translate L ICCFCredentialsNeeded {Vă rugăm să introduceți numele de utilizator și parola ICCF.}
translate L ICCFUpdating {Se preiau jocuri de pe serverul ICCF...}
translate L ICCFGamesUpdated {Jocuri: %s adăugat, %s mișcări actualizate, %s actualizat}
translate L ICCFSendingMoves {Se trimite mișcări către serverul ICCF...}
translate L ICCFMovesSent {Mișcări trimise: %s reușit, %s eșuat}
translate L ICCFNoGamesFound {Nu s-au găsit jocuri.}
translate L ICCFFilterError {Eroare de filtrare.}
translate L ICCFConnectionFailed {Nu s-a putut conecta la serverul ICCF. Verificați-vă rețeaua.}
translate L ICCFAuthFailed {Autentificarea eșuată. Verificați-vă numele de utilizator și parola.}
translate L ICCFNeedUpdate {Vă rugăm să apăsați mai întâi pe „Actualizați jocuri” pentru a prelua datele curente ale jocului de pe server.}
translate L ICCFNoDatabase {Nicio bază de date nu este deschisă în prezent. Vă rugăm să deschideți mai întâi o bază de date.}
translate L ICCFMyTime {Ceasul meu}
translate L ICCFOppTime {Ceas Opp}
translate L ICCFDrawOffered {Remiză oferită}
# LSS (Lechenicher SchachServer)
menuText L ToolsTrainLSS "Joacă pe LSS" 0 {Joacă pe Lechenicher SchachServer}
translate L LSSTitle {Joacă pe LSS - Lechenicher SchachServer}
translate L LSSConfigure {Configurați LSS}
translate L LSSServer {Server LSS}
translate L LSSLogin {Nume de utilizator}
translate L LSSPassword {Parolă}
translate L LSSConnect {Conectați-vă}
translate L LSSClose {Aproape}
translate L LSSUpdateGames {Actualizați jocuri}
translate L LSSSendMoves {Trimiteți mișcări}
translate L LSSEvaluate {Evalua}
translate L LSSEvaluating {Se evaluează jocul %s din %s...}
translate L LSSEvaluated {Evaluat: %s mișcări adăugate, %s a omis, %s a eșuat}
translate L LSSEvaluateNoEngine {Nu este disponibil niciun motor. Mai întâi, atribuiți un motor comenzii rapide F2 în Configurare motoare.}
translate L LSSGamesList {Lista de jocuri}
translate L LSSOpponentMessage {Mesajul adversarului}
translate L LSSYourMessage {Mesajul dvs}
translate L LSSGameID {Joc}
translate L LSSOpponent {Adversar}
translate L LSSTime {Timp}
translate L LSSWhiteElo {WElo}
translate L LSSBlackElo {BElo}
translate L LSSEvent {Eveniment}
translate L LSSLastMove {Ultima mutare}
translate L LSSSent {Trimis}
translate L LSSYourMove {Mișcarea ta}
translate L LSSOfferDraw {Tragere la sorti}
translate L LSSResign {Demisiona}
translate L LSSWaiting {Aşteptare}
translate L LSSYourTurn {Rândul tău}
translate L LSSCredentialsNeeded {Vă rugăm să introduceți numele de utilizator și parola LSS.}
translate L LSSUpdating {Se preiau jocuri de pe serverul LSS...}
translate L LSSGamesUpdated {Jocuri: %s adăugat, %s mișcări actualizate, %s actualizat}
translate L LSSSendingMoves {Se trimite mișcări către serverul LSS...}
translate L LSSMovesSent {Mișcări trimise: %s reușit, %s eșuat}
translate L LSSNoGamesFound {Nu s-au găsit jocuri.}
translate L LSSFilterError {Eroare de filtrare.}
translate L LSSConnectionFailed {Nu s-a putut conecta la serverul LSS. Verificați-vă rețeaua.}
translate L LSSAuthFailed {Autentificarea eșuată. Verificați-vă numele de utilizator și parola.}
translate L LSSNeedUpdate {Vă rugăm să apăsați mai întâi pe „Actualizare jocuri” pentru a prelua datele curente ale jocului de pe server.}
translate L LSSNoDatabase {Nicio bază de date nu este deschisă în prezent. Vă rugăm să deschideți mai întâi o bază de date.}
translate L LSSGameNumber {LSS}
translate L LSSMyTime {Timpul meu}
translate L LSSOppTime {Opp Time}
translate L LSSDrawOffered {Remiză oferită}

# RTF Export and Import
translate L RtfExportTitle {Exportați în fișierul RTF}
translate L RtfExportError {Eroare la exportul în RTF}
translate L RtfImportTitle {Importați fișierul RTF}
translate L RtfImportError {Eroare la importarea fișierului RTF}
translate L RtfNotScidFile {Acest fișier nu a fost exportat de scidCommunity cu formatarea comentariilor sau este corupt.}
translate L RtfImportSuccess {Jocul a fost importat cu succes în baza de date clipboard.}
translate L RtfImportSuccessMulti {%d jocuri importate în baza de date clipboard cu succes.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate L ReviewProgressTitle {Examinați progresul}
translate L ReviewProgressIdle {Nu rulează nicio recenzie}
translate L ReviewProgressGameOf {jocul %s din %s}
translate L ReviewProgressEngineWindow {Geamuri motor %s}
translate L ReviewProgressRapid {Adnotare rapidă}
translate L FinishGameGameChanged {jocul s-a schimbat în timp ce rula Finish Game; nu s-a scris nimic}
translate L FinishGameAtEnd {Finish Game începe de la sfârșitul liniei principale; mergi mai întâi la sfârșitul jocului}
# CQL search:
translate L CQLQuery {Interogare CQL}
translate L CQLQueryHint {Interogare CQL, de ex. cql() mate sau cql(:gamenumber 1 10) K. Ctrl+Enter caută.}
translate L CQLQueryEmpty {Introduceți o interogare CQL înainte de a căuta.}
translate L CQLSearchFailed {Căutarea CQL a eșuat:}
translate L CQLUnreadableGames {%d partide nu au putut fi citite}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate L NagLimitReached {This move already carries the maximum number of annotation symbols}

translate L StackTitle {Editați stiva}
translate L StackEdit {Editați stiva}
translate L StackChain {Lanţ}
translate L StackWholeChain {Se aplică întregului lanț}
translate L StackEvaluates {Evaluează ca}
translate L StackStep {Pas}
translate L StackOperator {Operator}
translate L StackGroup {Grup}
translate L StackUngroup {Degrupați}
translate L StackGroupNeeds {Grupul împachetează pașii care stau în aceeași listă; acestea sunt în interiorul diferitelor paranteze. Degrupați-i mai întâi.}
translate L StackMatchInverted {Meci inversat}
translate L StackNegate {Negați stiva}
translate L StackApply {Aplicați și reluați}
translate L StackInvert {Inversa}
translate L StackInvertHint {complement al rezultatului de mai sus}
translate L StackRemoved {%s jocurile eliminate}
translate L StackRemovedOne {1 joc}
translate L StackRemove {Elimina}
translate L StackNone {Nu se aplică nimic întregului lanț.}
translate L StackNothing {Nimic de reluat.}
translate L StackFreeTip {Nimic de reluat: pașii dinaintea pontului sunt deja acolo, în bazele de date %s.}
translate L StackRerun {Reluează %s din %s pași în %s baze de date.}
translate L StackReplaying {Reaplicarea stivei}
translate L StackReplayingBase {Reaplicarea stivei la %s}
translate L StackReapplying {Se aplică din nou pasul %s din %s: %s}
translate L StackEarlier {… %s mai devreme}
translate L StackInvertLine {inversează întregul rezultat}
translate L StackRemoveLine {apoi scoateți %s jocuri}
translate L StackRemoveLineOne {apoi eliminați 1 joc}
translate L StackHeader {Căutare antet}
translate L StackPosition {Poziţie}
translate L StackCQL {CQL}
translate L StackTags {Etichete}
translate L MergedRemoveFromFilter {Scoateți din filtru}

# Download Manager
translate L DmTabEngines {Motoare}
translate L DmTabDatabases {Baze de date}
translate L DmTabStudies {Studii}
translate L DmTabLocal {Local}
translate L DmTabCloud {Nor}
translate L DmTabOtherLucas {Altele (Lucas Chess)}
translate L DmTabEndgames {Endgames}
translate L DmTabOpenings {Deschideri}
translate L DmTabMiddlegames {Jocuri de mijloc}
translate L DmTabGameCollections {Colecții de jocuri}
translate L DmTabTournaments {Jocuri de turneu}
translate L DmDetails {Detalii}
translate L DmOpenWebsite {Deschide site-ul web}
translate L DmFilter {Filtra}
translate L DmShowAvailOnly {Emisiune disponibilă numai}
translate L DmLoadLocalEngine {Încărcați motorul local...}
translate L DmOpenLocalDb {Deschideți fișierul local...}
translate L DmOpenLocalPgn {Deschide PGN local...}
translate L DmCloudHint {Adăugați un serviciu de evaluare în cloud la Lista dvs. de motoare pentru a analiza pozițiile direct în fereastra motorului (F2 / F3).}
translate L DmCloudEngine {Cloud Engine}
translate L DmColName {Nume}
translate L DmColVersion {Versiune}
translate L DmColReleaseDate {Data de lansare}
translate L DmColOwner {Proprietar}
translate L DmColSize {Dimensiune}
translate L DmColSource {Sursă}
translate L DmColStatus {Stare}
translate L DmColLucasElo {Setări Lucas ELO}
translate L DmColProvider {Adresa URL a furnizorului}
translate L DmColType {Tip}
translate L DmColGames {Jocuri}
translate L DmColPlayers {Jucători}
translate L DmColMethod {Metodă}
translate L DmColTitle {Titlu}
translate L DmColAuthor {Autor}
translate L DmStatusInstalled {Instalat}
translate L DmStatusAdded {Adăugat}
translate L DmStatusAvailable {Disponibil}
translate L DmStatusUnavailable {Indisponibil}
translate L DmInstall {Instala}
translate L DmReinstall {Reinstala}
translate L DmRemove {Elimina}
translate L DmAdd {Adăuga}
translate L DmReady {Gata.}
translate L DmCancelling {Oprire...}
translate L DmSelectItemHint {Selectați un articol de mai sus pentru a vedea detaliile și pentru a instala.}
translate L DmBrowseLichess {Răsfoiți Lichess...}
translate L DmBrowseListudy {Răsfoiți Listudy...}
translate L DmDirectImport {Importați după URL/ID sau Lichess Nume de utilizator}
translate L DmStudyUrlLabel {Adresa URL/ID studiului:}
translate L DmImportUrl {Import}
translate L DmLichessUserLabel {Utilizator Lichess:}
translate L DmFetchUser {Preluare}
translate L DmCloudAdded {S-a adăugat motorul cloud „%s”.}
translate L DmCloudAddedMsg {Motorul cloud „%s” a fost adăugat la Lista dvs. de motoare.

Îl puteți deschide din Instrumente > Configurați motoare sau direct prin butonul „Deschideți fereastra motorului”.}
translate L DmEngineInstalledMsg {motor"%s" a fost instalat și adăugat la Lista dvs. de motoare.

Locație: %s}
translate L DmLocalEngineLoadedMsg {Motorul UCI local încărcat "%s" și l-a adăugat la Lista dvs. de motoare.

Locație: %s}
translate L DmRemoveConfirm {Eliminați „%s” din lista de motoare?}
translate L DmRemoveConfirmFiles {Eliminați "%s" din lista ta de motoare?

Faceți clic pe Da pentru a șterge și folderul motor descărcat de pe disc:
%s

Faceți clic pe Nu pentru a elimina numai presetarea Lista de motor sau pe Anulare pentru a o păstra.}
translate L DmRemoved {S-a eliminat „%s”.}
translate L DmRemovedFolderLeft {Eliminat "%s" din Lista dvs. de motoare, dar folderul acestuia nu a putut fi șters (motorul mai funcționează?). Puteți să îl ștergeți singur:
%s}
translate L DmInstallFailed {Nu s-a putut instala "%s":

%s}
translate L DmStudyUrlEmpty {Introduceți o adresă URL/ID de studiu Lichess (de exemplu, https://lichess.org/study/ZkCxh0nB) sau o adresă URL de studiu Listă.}
translate L DmStudyUrlInvalid {Link de studiu sau ID nerecunoscut. Lipiți o adresă URL/ID de studiu Lichess sau o adresă URL de studiu Listă (https://listudy.org/en/studies/...).}
translate L DmLichessUserEmpty {Introduceți un nume de utilizator Lichess pentru a lista studiile lor publice.}
translate L DmLichessUserNone {Nu au fost găsite studii publice pentru utilizatorul Lichess „%s”.}
translate L DmLichessUserFound {%d studii publice au fost încărcate de %s.}
translate L DmCancelCloseConfirm {O descărcare este în curs de desfășurare. Opriți-l și închideți Managerul de descărcări?}
}
# end of english.tcl


############################################################
#
# Romanian tip of the day
# Machine-translated scaffold - please review and correct.

set tips(L) {
  {
    scidCommunity are peste 40 <a Index>pagini de ajutor </a>, iar în majoritatea ferestrelor scidCommunity, apăsarea tastei <b>F1</b> va produce pagina de ajutor despre acea fereastră.
  }
  {
    Unele ferestre scidCommunity (de exemplu, zona de informații despre joc, baza de date <a Switcher>comutator</a>) au un meniu cu butonul dreapta al mouse-ului. Încercați să apăsați butonul din dreapta al mouse-ului în fiecare fereastră pentru a vedea dacă are una și ce funcții sunt disponibile.
  }
  {
    scidCommunity vă oferă mai mult de o modalitate de a introduce mișcări de șah, permițându-vă să alegeți care vi se potrivește cel mai bine. Puteți folosi mouse-ul (cu sau fără sugestie de mutare) sau tastatura (cu sau fără finalizarea mișcării). Citiți pagina de ajutor <a Moves> introducerea mutărilor de șah </a> pentru detalii.
  }
  {
    Dacă aveți câteva baze de date pe care le deschideți des, adăugați un <a Bookmarks>marcaj</a> pentru fiecare și apoi le veți putea deschide mai rapid folosind meniul de marcaje.
  }
  {
    Puteți urmări turneele majore de șah în timp real folosind funcția <b>Open Lichess Tournament </b> din meniul <b>File</b>. scidCommunity va monitoriza și actualiza automat jocurile live pentru tine.
  }
  {
    Puteți vedea toate mișcările jocului curent (cu orice variații și comentarii) folosind fereastra <a PGN>PGN </a>. În fereastra PGN, puteți merge la orice mișcare făcând clic pe butonul stâng al mouse-ului sau utilizați butonul din mijloc sau dreapta pentru a vedea o previzualizare a acelei poziții.
  }
  {
    Puteți copia jocuri dintr-o bază de date în alta folosind drag and drop cu butonul stâng al mouse-ului în fereastra <a Switcher>database switcher</a>.
  }
  {
    scidCommunity poate deschide fișiere PGN, chiar dacă sunt comprimate cu Gzip (cu un sufix de nume de fișier .gz). Fișierele PGN sunt deschise numai în citire, așa că, dacă doriți să editați un fișier PGN în scidCommunity, creați o nouă bază de date scidCommunity și copiați jocurile cu fișiere PGN în ea folosind <a Switcher>comutator de baze de date</a>.
  }
  {
    Dacă aveți o bază de date mare pe care o utilizați cu fereastra <a Tree>arborele</a> des, merită să selectați <b>Umpleți fișierul cache </b> din meniul Fișier din fereastra arborescentă. Acest lucru va aminti statisticile arborelui pentru multe poziții de deschidere comune, făcând accesul arborilor mai rapid pentru baza de date.
  }
  {
    The <a Tree>copac</a> fereastra vă poate afișa toate mișcările jucate din poziția curentă, dar dacă doriți să vedeți și toate ordinele de mutare care au ajuns în această poziție, le puteți găsi prin generarea unui <a OpReport>raport de deschidere</a>.
  }
  {
    Pentru a importa rapid propriile jocuri de pe site-uri online, utilizați <b>Import my Lichess</b> sau <b>Import my chess.com</b> din meniul <b>File</b>. Pur și simplu introduceți numele de utilizator și o dată de începere pentru a vă descărca jocurile cu metadate complete.
  }
  {
    În fereastra <a GameList>listă de jocuri </a>, apăsați butonul stânga sau dreapta al mouse-ului de pe antetul fiecărei coloane pentru a-i ajusta lățimea.
  }
  {
    Cu <a PInfo>informațiile jucătorului</a> fereastra (doar faceți clic pe numele fiecărui jucător în zona de informații despre joc de sub tabla de șah din fereastra principală pentru a o deschide), puteți seta cu ușurință <a Searches Filter>filtra</a> pentru a conține toate jocurile unui anumit jucător cu un anumit rezultat făcând clic pe orice valoare care este afișată <red>în text roșu</red>.
  }
  {
    Când studiezi o deschidere, poate fi foarte util să faci o <a Searches Board>căutare de tablă </a> cu opțiunea <b>Pioni</b> sau <b>Files</b> pe o poziție importantă de deschidere, deoarece aceasta poate dezvălui alte deschideri care ajung la aceeași structură de pion.
  }
  {
    În zona de informații despre joc (sub tabla de șah), puteți apăsa butonul din dreapta al mouse-ului pentru a crea un meniu pentru personalizarea acestuia. De exemplu, puteți face ca scidCommunity să ascundă următoarea mișcare, care este utilă pentru antrenament, jucând printr-un joc ghicind mișcările.
  }
  {
    Dacă faci adesea multe baze de date <a Maintenance>întreţinere</a> pe o bază de date mare, puteți face mai multe lucrări de întreținere simultan folosind <a Maintenance Cleaner>mai curat</a>.
  }
  {
    Fereastra <a PGN>PGN </a> include butoane de acces rapid pentru a încărca jocul curent pe <b>Lichess.org</b> sau <b>Chess.com</b>. Acest lucru vă permite să utilizați instantaneu funcțiile lor puternice de analiză și partajare a motorului bazat pe cloud.
  }
  {
    Dacă aveți o bază de date mare în care majoritatea jocurilor au un EventDate și doriți jocurile în ordinea datei, luați în considerare <a Sorting>sortarea </a> după EventDate apoi Eveniment în loc de Data apoi Eveniment, deoarece acest lucru va ajuta să păstrați jocurile în același turneu cu date diferite împreună (presupunând că toate au aceeași Data Eveniment, desigur).
  }
  {
    Înainte de <a Maintenance Twins> să ștergeți jocurile gemene </a>, este o idee bună să <a Maintenance Spellcheck>verificați ortografic</a> baza de date, deoarece acest lucru va permite scidCommunity să găsească mai mulți gemeni și să le marcheze pentru ștergere.
  }
  {
    <a Flags>Steaguri</a> sunt utile pentru marcarea jocurilor de baze de date cu caracteristici pe care poate doriți să le căutați mai târziu, cum ar fi structura pionilor, tactici etc. Puteți căuta după steaguri cu un <a Searches Header>căutarea antetului</a>.
  }
  {
    Pentru a găsi cele mai proeminente jocuri (cu adversarii cu cotații ridicate) care ajung într-o anumită poziție, deschideți fereastra <a Tree>arborele</a> și de acolo deschideți lista celor mai bune jocuri. Puteți chiar să restricționați lista de cele mai bune jocuri pentru a afișa numai jocurile cu un anumit rezultat.
  }
  {
    Utilizați butonul <b>Chessdb Engine Tree</b> din fereastra <a PGN>PGN</a> pentru a consulta baza de date cloud <b>ChessDB.cn</b>. Conține miliarde de poziții pre-analizate și evaluări computerizate pentru aproape orice deschidere.
  }
  {
    O modalitate excelentă de a studia o deschidere folosind o bază de date mare de jocuri este să activați modul de antrenament în fereastra <a Tree>arborele </a>, apoi să jucați împotriva bazei de date pentru a vedea ce linii apar des.
  }
  {
    Dacă aveți două baze de date deschise și doriți să vedeți statisticile <a Tree>arborele</a> ale primei baze de date în timp ce examinați un joc din a doua bază de date, trebuie doar să apăsați butonul <b>Lock</b> din fereastra arborelui pentru a o bloca în prima bază de date și apoi treceți la a doua bază.
  }
  {
    The <a Tmt>găsitor de turnee</a> nu este utilă numai pentru a găsi un anumit turneu, dar poate fi folosit și pentru a vedea în ce turnee a concurat recent un anumit jucător sau pentru a răsfoi cele mai bune turnee jucate într-o anumită țară.
  }
  {
    Există o serie de modele comune definite în fereastra de căutare <a Searches Material>Material/Pattern</a> pe care le puteți găsi utile pentru deschideri sau pentru studiul jocurilor de mijloc.
  }
  {
    Când căutați o anumită situație materială în fereastra de căutare <a Searches Material>Material/Pattern</a>, este adesea util să restricționați căutarea la jocurile care se potrivesc pentru cel puțin câteva jumătăți de mișcare pentru a elimina jocurile în care situația căutată a avut loc doar pentru scurt timp.
  }
  {
    Dacă ajungeți la un final de joc cu 7 sau mai puține piese, faceți clic pe butonul <b>Base de masă </b> din fereastra <a PGN>PGN </a> pentru a obține o analiză perfectă din bazele de masă Lichess.
  }
  {
    Dacă aveți o bază de date importantă pe care nu doriți să o modificați accidental, selectați <b>Numai citire...</b> din meniul <b>Fișier</b> după deschiderea acesteia sau modificați permisiunile pentru fișiere pentru a fi doar pentru citire.
  }
  {
    Dacă utilizați XBoard sau WinBoard (sau un alt program de șah care poate copia o poziție de șah în notație standard FEN în clipboard) și doriți să copiați poziția actuală de șah în scidCommunity, cel mai rapid și mai simplu mod este să selectați <b>Copiați poziția</b> din meniul Fișier din XBoard/WinBoard, apoi <b>Lipiți tabla de pornire</b> din meniul Editare din scidCommunity.
  }
  {
    Într-o <a Searches Header>căutarea antetului</a>, numele jucătorilor/evenimentelor/site-ului/rundei nu țin cont de majuscule și minuscule și se potrivesc oriunde într-un nume. În schimb, puteți alege să efectuați o căutare cu caractere joker care distinge majuscule și minuscule (unde „?” = orice caracter și „*” = zero sau mai multe caractere) introducând textul de căutare „între ghilimele”. De exemplu, tastați „*BEL” (cu ghilimele) în câmpul site-ului pentru a găsi toate jocurile jucate în Belgia, dar nu în Belgrad.
  }
  {
    Dacă doriți să corectați o mișcare într-un joc fără a pierde toate mișcările jucate după aceasta, deschideți fereastra <a Import>Import</a>, apăsați butonul <b>Lipiți jocul curent</b>, editați mișcarea incorectă și apoi apăsați <b>Import</b>.
  }
  {
    Dacă aveți încărcat un fișier de clasificare ECO, puteți merge la cea mai profundă poziție clasificată din jocul curent cu <b>Identify opening</b> în meniul <b>Game</b> (comandă rapidă: Ctrl+Shift+D).
  }
  {
    Fiți la curent cu cele mai recente jocuri din întreaga lume utilizând <b>Descărcați jocuri TWIC</b> din meniul <b>Tools</b>. Se descarcă automat și deschide cel mai recent PGN săptămânal de la <b>The Week In Chess </b>.
  }
  {
    Dacă doriți să verificați dimensiunea unui fișier sau data ultimei modificări înainte de a-l deschide, utilizați <a Finder>găsitor de fișiere</a> să-l deschidă.
  }
  {
    Un <a OpReport>raport de deschidere</a> este excelent pentru a afla mai multe despre o anumită poziție. Puteți vedea cât de bine marchează, dacă duce la extrageri scurte frecvente și teme poziționale comune.
  }
  {
    Puteți adăuga cele mai comune simboluri de adnotare (!, !?, +=, etc) la mișcarea sau poziția curentă cu comenzile rapide de la tastatură fără a fi nevoie să utilizați <a Comment>editorul de comentarii</a> -- de exemplu, tastați „!" apoi tasta Return pentru a adăuga un „!" simbol de adnotare. Consultați pagina de ajutor <a Moves>Introducerea mutărilor de șah </a> pentru detalii.
  }
  {
    Dacă răsfoiți deschideri într-o bază de date cu <a Tree>copac</a>, puteți vedea o imagine de ansamblu utilă a cât de bine a punctat deschiderea curentă recent și între jucătorii cu rating ridicat, deschizând fereastra Statistici (comandă rapidă: Ctrl+I).
  }
  {
    După o <a Searches>căutare</a>, puteți răsfoi cu ușurință prin toate jocurile potrivite ținând apăsat <b>Ctrl</b> și apăsând butonul <b>Sus</b> sau <b>Jos</b> tasta pentru a încărca precedentul sau următorul <a Searches Filter>filtra</a> joc.
  }
  {
    Windows poate fi andocat prin verificarea intrării relevante din meniul de opțiuni. Filele pot fi trase și plasate dintr-un blocnotes în altul și așezate făcând clic dreapta pe widgetul file.
  }
}
