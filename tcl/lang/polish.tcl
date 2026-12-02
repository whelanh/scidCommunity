
### Polskie menu i komunikaty dla ScidCommunity.

# Contributed by Michal Rudolf and Adam Umiastowski.(Scid)
# Aktualizacja ScidCommunity v5.1.4.52  by Szustan 

# addLanguage P Polish 0 utf-8
# Tekst nazw menu i komunikatów pomocy na pasku stanu w języku polskim.
# Część programu Scid (Shane's Chess Information Database).
# Instrukcje dotyczące dodawania nowego języka:
# (1) Wybierz kod literowy dla języka. Obecnie przypisane kody to:
#      E=angielski, D=niemiecki, F=francuski, S=hiszpański, B=portugalski brazylijski,
#      P=polski, N=holenderski, W=szwedzki, O=norweski, C=czeski, H=węgierski,
#      Y=serbski.
# (2) Edytuj poniższy kod zawierający wiersze „addLanguage ...” i dodaj swój
#     nowy język. Ostatnia cyfra w każdym wierszu to indeks
#     litery, którą należy podkreślić w menu, licząc od 0 jako pierwszej litery.
#
# (3) Skopiuj poniższą sekcję zawierającą szczegóły angielskiego menu i komunikatów pomocy (wszystkie
#     polecenia zaczynające się od „menuText E ...”, „helpMsg E ...” lub
#     „translate E ...”) i zamień wszystkie litery „E” na literę, którą
#     przypisałeś nowemu językowi.
#
# (4) Napisz tłumaczenia. Wymaga to zmiany wszystkiego, co znajduje się „w cudzysłowie”
#     lub {w nawiasach klamrowych} w poleceniach menuText, helpMsg i translate.
#     Polecenie menu ma format:
#         menuText L tag „Nazwa...” podkreślenie {Komunikat pomocy...}
#
#     Komunikat pomocy na pasku stanu dla przycisku ma format:
#         helpMsg L tag {Komunikat pomocy...}
#
#     Ogólne tłumaczenie słowa lub komunikatu ma format:
#         translate L tag {komunikat...}
#     gdzie „L” to litera języka, „tag” to nazwa pozycji menu
#     lub nazwa widżetu przycisku, a „podkreślenie” to indeks litery,
#     którą należy podkreślić, licząc od zera jako pierwszej litery. Dwie pozycje menu
#     pojawiające się w tym samym menu powinny mieć różne litery z podkreśleniem.
#     W razie wątpliwości wystarczy ustawić je wszystkie na „0”, a ja przypiszę sensowne litery z podkreśleniem,
#     gdy wasze tłumaczenia zostaną włączone do Scid.
#
# Uzupełnienia, poprawki? E-mail: sgh@users.sourceforge.net

proc setLanguage_P {} {

# File menu:
menuText P File "Plik" 0
menuText P FileNew "Nowy..." 0 {Utwórz nową bazę danych Scid}
menuText P FileOpen "Otwórz..." 0 {Otwórz istniejącą bazę danych Scid}
menuText P FileClose "Zamknij" 0 {Zamknij aktywną bazę danych Scid}
menuText P FileFinder "Wyszukiwarka plików" 0 {Otwórz okno wyszukiwarki plików}
menuText P FileBookmarks "Zakładki" 0 {Menu zakładek}
menuText P FileBookmarksAdd "Dodaj zakładkę" 0 \
  {Dodaj zakładkę do bieżącej partii i pozycji w bazie danych}
menuText P FileBookmarksFile "Zapisz zakładkę" 0 \
  {Zapisz zakładkę dla bieżącej partii i pozycji}
menuText P FileBookmarksEdit "Edytuj zakładki..." 0 \
  {Edytuj menu zakładek}
menuText P FileBookmarksList "Wyświetl foldery jako jedną listę" 0 \
  {Wyświetlaj foldery zakładek jako pojedynczą listę, a nie podmenu}
menuText P FileBookmarksSub "Wyświetl foldery jako podmenu" 0 \
  {Wyświetlaj foldery zakładek jako podmenu, a nie pojedynczą listę}
menuText P FileMaint "Obsługa" 0 {Narzędzia obsługi bazy danych Scid}
menuText P FileMaintWin "Okno obsługi" 0 \
  {Otwórz/zamknij okno obsługi bazy danych Scid}
menuText P FileMaintCompact "Porządkuj bazę danych..." 0 \
  {Porządkuj pliki bazy danych, usuwając oznaczone do usunięcia partie i nieużywane nazwy}
menuText P FileMaintClass "Klasyfikuj partie wg ECO..." 2 \
  {Przelicz ponownie kod ECO wszystkich partii}
menuText P FileMaintSort "Sortuj bazę danych..." 0 \
  {Sortuj wszystkie partie w bazie danych}
menuText P FileMaintDelete "Usuń duplikaty partii..." 0 \
  {Znajdź duplikaty partii i oznacz je do usunięcia}
menuText P FileMaintTwin "Okno sprawdzania duplikatów" 0 \
  {Otwórz/zaktualizuj okno sprawdzania duplikatów partii }
menuText P FileMaintName "Pisownia nazw" 0 {Narzędzia edycji i pisowni nazw}
menuText P FileMaintNameEditor "Edytor nazw" 0 \
  {Otwórz/zamknij okno edytora nazw}
menuText P FileMaintNamePlayer "Sprawdź pisownię nazwisk zawodników..." 11 \
  {Sprawdź pisownię nazwisk zawodników za pomocą pliku sprawdzania pisowni}
menuText P FileMaintNameEvent "Sprawdź pisownię nazw turniejów..." 11 \
  {Sprawdź pisownię nazw turniejów za pomocą pliku sprawdzania pisowni}
menuText P FileMaintNameSite "Sprawdź pisownię nazw miejsc..." 11 \
  {Sprawdź pisownię nazw miejsc za pomocą pliku sprawdzania pisowni}
menuText P FileMaintNameRound "Sprawdź pisownię rund..." 11 \
  {Sprawdź pisownię nr rund za pomocą pliku sprawdzania pisowni}
menuText P FileReadOnly "Tylko do odczytu..." 0 \
  {Traktuj bieżącą bazę danych jako tylko do odczytu, blokując zmiany}
menuText P FileSwitch "Przełącz bazę danych" 0 \
  {Przełącz na inną otwartą bazę danych}
menuText P FileOpenLichessTournament "Otwórz turnieje Lichess" 0 {Pobierz i otwórz transmitowane na żywo partie turnieju Lichess}
menuText P FileImportLichess "Importuj moje partie z Lichess" 0 {Importuj partie z konta Lichess}
menuText P FileImportChessCom "Importuj moje partie z chess.com" 0 {Importuj partie z konta chess.com}
menuText P FileExit "Zakończ" 1 {Zakończ pracę ze Scid}
menuText P FileMaintFixBase "Napraw bazę danych" 0 {Spróbuj naprawić uszkodzoną bazę danych}

# Edit menu:
menuText P Edit "Edycja" 0
menuText P EditAdd "Dodaj wariant" 0 {Dodaj wariant w tym posunięciu partii}
menuText P EditDelete "Usuń wariant" 0 {Usuń wariant dla tego posunięcia}
menuText P EditFirst "Ustaw wariant jako pierwszy" 5 \
  {Ustaw ten wariant pierwszym na liście}
menuText P EditMain "Promuj wariant do linii głównej" 21 \
  {Ustaw ten wariant jako linia główna}
menuText P EditTrial "Tryb próbny" 0 \
  {Uruchom/zatrzymaj tryb próbny, do sprawdzania pomysłów na szachownicy}
menuText P EditStrip "Usuń " 3 {Usuń komentarze lub warianty z tej partii}
menuText P EditUndo "Cofnij" 0 {Cofnij ostatnią zmianę w partii}
menuText P EditRedo "Ponów" 0 {Ponów ostatnią cofniętą zmianę}
menuText P EditStripComments "Komentarze" 0 \
  {Usuń wszystkie komentarze i adnotacje z tej partii}
menuText P EditStripCommentsNotAnnos "Komentarze, bez adnotacji NAG" 14 \
  {Usuń komentarze, zachowując adnotacje (NAG) tej partii}
menuText P EditStripVars "Warianty" 0 {Usuń wszystkie warianty z tej partii}
menuText P EditStripAll "Komentarze i warianty" 0 \
  {Usuń wszystkie komentarze, adnotacje i warianty z tej partii}
menuText P EditStripBegin "Posunięcia od początku" 1 \
  {Usuń posunięcia od początku partii}
menuText P EditStripEnd "Posunięcia do końca" 0 \
  {Usuń posunięcia do końca partii}
menuText P EditReset "Opróżnij schowek" 0 \
  {Wyczyść całkowicie bazę schowka (clipbase)}
menuText P EditCopy "Kopiuj tę partię do schowka" 0 \
  {Skopiuj tę partię do bazy danych schowka (clipbase)}
menuText P EditPaste "Wklej ostatnią partię ze schowka" 0 \
  {Wklej tutaj aktywną partię ze schowka}
menuText P EditPastePGN "Wklej tekst ze schowka jako partię PGN..." 18 \
  {Zinterpretuj tekst ze schowka jako partię w notacji PGN i wklej ją tutaj}
menuText P EditNullMove "Posunięcie zerowe" 0 {Wstawia posunięcie zerowe}  
menuText P EditSetup "Ustaw pozycję ..." 0 \
  {Ustaw pozycję początkową dla tej partii}
menuText P EditCopyBoard "Kopiuj pozycję jako FEN" 6 \
  {Skopiuj bieżącą pozycję w notacji FEN do schowka}
menuText P EditPasteBoard "Wklej pozycję jako FEN" 12 \
  {Ustaw pozycję początkową z bieżącej zawartości schowka}
menuText P ConfigureScid "Preferencje..." 0 {Skonfiguruj wszystkie opcje programu Scid}

# Game menu:
menuText P Game "Partia" 0
menuText P GameNew "Nowa partia" 0 {Zresetuj do pustej partii}
menuText P GameFirst "Wczytaj pierwszą partię" 5 {Wczytaj pierwszą partię z filtra}
menuText P GamePrev "Wczytaj poprzednią partię" 5 {Wczytaj poprzednią partię z filtra}
menuText P GameReload "Wczytaj partię ponownie" 3 \
  {Wczytaj ponownie tę partię, odrzucając wprowadzone zmiany}
menuText P GameNext "Wczytaj następną partię" 7 {Wczytaj następną partię z filtra}
menuText P GameLast "Wczytaj ostatnią partię" 8 {Wczytaj ostatnią partię z filtra}
menuText P GameRandom "Wczytaj losową partię" 8 {Wczytaj losową partię z filtra}
menuText P GameNumber "Wczytaj partię nr..." 5 \
  {Wczytaj partię, podając jej numer}
menuText P GameReplace "Zapisz: zastąp partię..." 6 \
  {Zapisz tę partię, zastępując poprzednią wersję}
menuText P GameAdd "Zapisz: dodaj nową partię..." 6 \
  {Zapisz tę partię jako nową w bazie danych}
menuText P GameDelete "Usuń partię" 0 {Przełącz flagę usunięcia bieżącej partii}
menuText P GameDeepest "Rozpoznaj debiut" 0 \
  {Przejdź do najgłębszej pozycji partii znalezionej w książce ECO}
menuText P GameGotoMove "Przejdź do posunięcia nr..." 5 \
  {Przejdź do podanego nr posunięcia w bieżącej partii}
menuText P GameNovelty "Znajdź nowinkę..." 7 \
  {Znajdź pierwsze posunięcie tej partii, które wcześniej nie było grane}
menuText P PlayTournament "Rozegraj turniej silników" 0 \
    {Rozegraj turniej silników szachowych}

# Search Menu:
menuText P Search "Szukaj" 0
menuText P SearchReset "Resetuj filtr" 0 {Wyczyść filtr, tak aby uwzględniał wszystkie partie}
menuText P SearchNegate "Odwróć filtr" 0 {Odwróć filtr, aby uwzględniał tylko partie wykluczone}
menuText P SearchCurrent "Bieżąca pozycja..." 0 {Szukaj wg bieżącej pozycji na szachownicy}
menuText P SearchHeader "Nagłówek..." 0 {Szukaj wg nagłówka (zawodnik, turniej itd.)}
menuText P SearchMaterial "Materiał/wzorzec..." 0 {Szukaj wg materiału lub wzorca na szachownicy}
menuText P SearchComments "Szukaj w komentarzach..." 0 {Przeszukuje komentarze w partiach bieżącego filtra}
menuText P SearchUsing "Użyj pliku wyszukiwania..." 0 {Szukaj za pomocą pliku opcji wyszukiwania}

# Windows menu:
menuText P Windows "Okna" 0
menuText P WindowsComment "Edytor komentarzy" 0 {Otwórz/zamknij edytor komentarzy}
menuText P WindowsGList "Lista partii" 0 {Otwórz/zamknij okno listy partii}
menuText P WindowsPGN "Okno PGN" 0 \
  {Otwórz/zamknij okno PGN (notacji partii)}
menuText P WindowsPList "Wyszukiwarka zawodników" 2 {Otwórz/zamknij wyszukiwarkę zawodników}
menuText P WindowsTmt "Wyszukiwarka turniejów" 2 {Otwórz/zamknij wyszukiwarkę turniejów}
menuText P WindowsSwitcher "Przełącznik baz danych" 0 \
  {Otwórz/zamknij okno przełącznika baz danych}
menuText P WindowsMaint "Okno obsługi" 0 \
  {Otwórz/zamknij okno obsługi}
menuText P WindowsECO "Przeglądarka ECO" 0 {Otwórz/zamknij okno przeglądarki ECO}
menuText P WindowsStats "Okno statystyk" 0 \
  {Otwórz/zamknij okno statystyk filtra}
menuText P WindowsTree "Drzewo wariantów" 0 {Otwórz/zamknij okno drzewa wariantów}
menuText P WindowsBook "Okno księgi debiutowej" 0 {Otwórz/zamknij okno księgi debiutowej}
menuText P WindowsCorrChess "Okno gry korespondencyjnej" 0 {Otwórz/zamknij okno partii korespondencyjnych}
menuText P WindowsGraph "Wykres analizy" 0 {Otwórz okno wykresu czasu posunięć i ocen}
menuText P WindowsPresentationBoard "Szachownica prezentacyjna" 0 {Otwiera lub zamyka osobne okno z samą szachownicą, które śledzi główną szachownicę. Przydatne przy projektorze lub drugim ekranie}
menuText P WindowsPresentationFreeze "Zatrzymaj szachownicę prezentacyjną" 0 {Zatrzymuje lub wznawia aktualizację szachownicy prezentacyjnej, aby można było przeglądać partię bez pokazywania tego publiczności}
translate P PresentationFrozen {Zatrzymana — szachownica prezentacyjna nie jest aktualizowana}

menuText P WindowsEPD "Okno EPD..." 0 {Otwórz edytor okna EPD (pliku pozycji)}

# EPD window:
translate P EpdPasteAnal {Wklej analizę}
translate P EpdSortOpcodes {Sortuj kody operacji}
translate P EpdAddPosition {Dodaj pozycję}
translate P EpdFindPos {Znajdź pozycję w partii}
translate P EpdAnalPosition {Analizuj pozycje...}
translate P EpdStripOpcodes {Usuń kody operacji...}
translate P EpdAnnotateTime {Sekund na pozycję}
translate P EpdCountBestMoves {Zlicz najlepsze posunięcia}
translate P EpdSaveLog {Zapisz wyniki do pliku}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate P EpdAnalysisTitle {Analiza EPD}
translate P EpdAnalysisRunning {Trwa już kolejna analiza EPD.}
translate P EpdAnalysisMinTime {Czas analizy musi wynosić co najmniej 1 sekundę.}
translate P EpdAnalysisStartFailed {Nie udało się uruchomić silnika analitycznego: %s}
translate P EpdAnalysisError {Błąd analizy EPD: %s}
translate P EpdAnalysisStopped {Analiza zatrzymana.}
translate P EpdAnalysisStopping {Zatrzymanie...}
translate P EpdEngineNotStarted {silnik nie rozpoczął wyszukiwania}
translate P EpdEngineNoResult {silnik nie zwrócił żadnego wyniku}
translate P EpdSearchAlreadyRunning {wyszukiwanie już trwa}
translate P EpdNoEngineConfigured {nie skonfigurowano żadnego silnika}
translate P EpdOnlyUci {Obsługiwane są tylko silniki UCI}
translate P EpdEngineDisconnected {silnik odłączony}
translate P EpdEngineNoAnswer {silnik nie odpowiedział}
translate P EpdDontSave {Nie zapisuj}
translate P EpdReadOnly {tylko do odczytu}
translate P EpdAltered {zmieniony}
translate P EpdNoMoves {brak posunięć}
translate P positions {pozycje}
translate P EpdDeleteRow {Usuń rekord}
translate P EpdCloseWarning {Ten plik EPD został zmieniony.\nCzy chcesz go zapisać?}
translate P EpdDeletePosition {Usuń pozycję}
translate P EpdCopyRecord {Kopiuj rekord}
translate P EpdPasteRecord {Wklej rekord}

# Tools menu:
menuText P Tools "Narzędzia" 0
menuText P ToolsConfigureEngines "Konfiguruj silniki" 10 {Zarządzaj konfiguracją silników}
menuText P ToolsEngineWindow "Okno silnika..." 0 {Otwórz okno silnika szachowego}
menuText P ToolsCross "Tabela turniejowa" 0 {Pokaż tabelę turniejową dla tej partii}
menuText P ToolsFilterGraph "Wykres filtra (wzgl.) " 12 {Otwórz/zamknij okno wykresu dla wartości względnych}
menuText P ToolsAbsFilterGraph "Wykres filtra (bezwzgl.)" 7 {Otwórz/zamknij okno wykresu dla wartości bezwzględnych}
menuText P ToolsOpReport "Raport debiutowy" 0 {Wygeneruj raport debiutowy dla bieżącej pozycji}
menuText P ToolsOpenBaseAsTree "Otwórz bazę jako drzewo wariantów..." 0   {Otwórz bazę w oknie drzewa wariantów}
menuText P ToolsOpenRecentBaseAsTree "Otwórz ostatnią bazę jako drzewo wariantów" 0   {Otwórz ostatnią bazę w oknie drzewa wariantów}
menuText P ToolsTracker "Śledzenie figur"  6 {Otwórz okno śledzenia bierek}
menuText P ToolsTraining "Trening"  0 {Narzędzia treningowe (taktyka, debiuty...) }
menuText P ToolsPlayVsEngine "Graj z silnikiem"  0 {Rozegraj partię z silnikiem szachowym}
menuText P ToolsTrainOpenings "Debiuty"  0 {Trenuj z repertuarem}
menuText P ToolsTrainReviewGame "Przegląd partii"  0 {Zgaduj posunięcia zagrane w partii}
menuText P ToolsTrainTactics "Taktyka"  0 {Rozwiązuj zadania taktyczne}
menuText P ToolsTrainCalvar "Obliczanie wariantów"  0 {Trening obliczania wariantów}
menuText P ToolsTrainFindBestMove "Znajdź najlepsze posunięcie"  0 {Znajdź najlepsze posunięcie}
menuText P ToolsTrainFics "Graj na FICS"  0 {Graj na freechess.org}
menuText P ToolsEngineTournament "Turniej silników"  0 {Rozpocznij turniej między silnikami szachowymi}
menuText P ToolsTimeAnalysis "Analiza czasu" 0 {Pokaż wykres czasu na zegarze dla bieżącej partii}
menuText P ToolsBookTuning "Dostrajanie księgi debiutowej" 0 {Dostrajanie księgi debiutowej}
menuText P ToolsRapidAnnotate "Adnotacje z wykresu analizy silnika" 0 {Zapisuje oceny i adnotacje z wykresu analizy silnika w bieżącej partii (Ctrl+Shift+A)}
menuText P ToolsDownloadTWIC "Pobierz partie TWIC" 0 {Pobierz najnowsze partie The Week In Chess (TWIC)}
menuText P ToolsConnectHardware "Podłącz urządzenia" 8 {Podłącz zewnętrzny sprzęt}
menuText P ToolsConnectHardwareConfigure "Konfiguruj..." 0 {Skonfiguruj zewnętrzny sprzęt i połączenie}
menuText P ToolsConnectHardwareNovagCitrineConnect "Podłącz Novag Citrine" 8 {Podłącz Novag Citrine do Scid}
menuText P ToolsConnectHardwareInputEngineConnect "Podłącz silnik wejściowy" 8 {Podłącz Input Engine (np. szachownicę DGT) do Scid}

menuText P ToolsPInfo "Informacje o zawodniku"  0 \
  {Otwórz/zaktualizuj okno informacji o zawodniku}
menuText P ToolsPlayerReport "Raport o zawodniku..." 3 \
  {Wygeneruj raport zawodnika}
menuText P ToolsRating "Wykres rankingu" 0 \
  {Wykres historii rankingu zawodników bieżącej partii}
menuText P ToolsExpCurrent "Eksportuj bieżącą partię" 8 \
  {Zapisz bieżącą partię do pliku tekstowego}
menuText P ToolsExpCurrentPGN "Eksportuj partię do pliku PGN..." 15 \
  {Zapisz bieżącą partię do pliku PGN}
menuText P ToolsExpCurrentHTML "Eksportuj partię do pliku HTML..." 15 \
  {Zapisz bieżącą partię do pliku HTML}
menuText P ToolsExpCurrentHTMLJS "Eksportuj partię do pliku HTML i JavaScript..." 15 {Zapisz bieżącą partię do pliku HTML i JavaScript}
menuText P ToolsExpCurrentRTF "Eksportuj partię do pliku RTF..." 15 \
  {Zapisz bieżącą partię do pliku RTF z zachowaniem formatowania komentarzy}
menuText P ToolsExpFilter "Eksportuj wszystkie partie z filtra" 1 \
  {Zapisz wszystkie przefiltrowane partie do pliku tekstowego}
menuText P ToolsExpFilterPGN "Eksportuj filtr do pliku PGN..." 17 \
  {Zapisz wszystkie przefiltrowane partie do pliku PGN}
menuText P ToolsExpFilterHTML "Eksportuj filtr do pliku HTML..." 17 \
  {Zapisz wszystkie przefiltrowane partie do pliku HTML}
menuText P ToolsExpFilterHTMLJS "Eksportuj filtr do pliku HTML i JavaScript..." 17 {Zapisz wszystkie przefiltrowane partie do pliku HTML i JavaScript}
menuText P ToolsExpFilterRTF "Eksportuj filtr do pliku RTF..." 17 \
  {Zapisz wszystkie przefiltrowane partie do pliku w formacie RTF, zachowując formatowanie komentarzy.}
menuText P ToolsImportOne "Importuj jedną partię PGN..." 0 \
  {Importuj partię z tekstu PGN}
menuText P ToolsImportFile "Importuj partie z pliku PGN..." 7 {Importuj partie z plików PGN}
menuText P FileImportRTF "Importuj partię z pliku RTF..." 0 \
  {Importuj partię z pliku RTF utworzonego przez program ScidCommunity.}
menuText P ToolsStartEngine1 "Uruchom silnik 1" 13  {Uruchom silnik 1}
menuText P ToolsStartEngine2 "Uruchom silnik 2" 13  {Uruchom silnik 2}
menuText P ToolsCaptureBoard "Zapisz aktualną planszę jako obraz..." 5  {Zapisz aktualny układ figur na szachownicy jako plik graficzny.}

# Play menu
menuText P Play {Graj} 0
menuText P LichessPuzzles {Zadania Lichess} 0 {Rozwiązuj interaktywne zadania Lichess}

# --- Correspondence Chess
menuText P CCResign "Poddaj partię" 1 {Poddaj partię (nie przez e-mail)}
menuText P CCClaimDraw "Zaproponuj remis" 6 {Wyślij posunięcie i zażądaj remisu (nie przez e-mail)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText P Options "Opcje" 0
menuText P OptionsBoardGraphics "Pola..." 0 {Wybierz tekstury dla pól}
translate P OptionsBGW {Wybierz teksturę dla pól}
translate P OptionsBoardGraphicsText {Wybierz pliki graficzne dla białych i czarnych pól:}
menuText P OptionsBoardNames "Moje nazwiska zawodników..." 0 {Edytuj moje nazwiska zawodnika}
menuText P OptionsExport "Eksport" 0 {Zmień opcje eksportu tekstu}
menuText P OptionsFonts "Czcionki" 0 {Zmień czcionki}
menuText P OptionsFontsRegular "Zwykła" 0 {Zmień zwykłą czcionkę}
menuText P OptionsFontsMenu "Menu" 0 {Zmień czcionkę menu}
menuText P OptionsFontsSmall "Mała" 0 {Zmień małą czcionkę}
menuText P OptionsFontsTiny "Bardzo mała" 0 {Zmień bardzo małą czcionkę}
menuText P OptionsFontsFixed "Stała" 0 {Zmień czcionkę o stałej szerokości}
menuText P OptionsGInfo "Informacje o partii" 0 {Opcje informacji o partii}
menuText P OptionsLanguage "Język" 0 {Wybierz język menu}
menuText P OptionsMovesTranslatePieces "Tłumacz figury" 0 {Tłumacz pierwszą literę nazw bierek}
menuText P OptionsMovesHighlightLastMove "Podświetl ostatnie posunięcie" 0 {Podświetl ostatnie posunięcie}
menuText P OptionsMovesHighlightLastMoveDisplay "Pokaż pole" 0 {Pokaż podświetlenie ostatniego posunięcia}
menuText P OptionsMovesHighlightLastMoveWidth "Szerokość" 0 {Grubość linii}
menuText P OptionsMovesHighlightLastMoveColor "Kolor" 0 {Kolor linii}
menuText P OptionsMovesHighlightLastMoveArrow "Pokaż strzałkę" 0 {Pokaż strzałkę z podświetleniem}
menuText P OptionsMovesHighlightLastMoveNag "Pokaż symbole adnotacji" 0
menuText P OptionsMovesHighlightLastMoveEval "Pokaż symbole oceny" 0
menuText P OptionsMoves "Posunięcia" 0 {Opcje wprowadzania posunięć}
menuText P OptionsGamelist "Lista partii" 0 {Opcje listy partii}
menuText P OptionsMovesAnimate "Czas animacji" 1 \
  {Ustaw czas trwania animacji posunięć}
menuText P OptionsMovesDelay "Opóźnienie automatycznego odtwarzania..." 1 \
  {Ustaw opóźnienie czasowe dla trybu automatycznego odtwarzania}
menuText P OptionsMovesCoord "Wprowadzanie posunięć wg współrzędnych (np.g1f3)" 0 \
  {Akceptuj wprowadzanie posunięć w formacie współrzędnych (np. "g1f3")}
menuText P OptionsMovesSuggest "Pokaż sugerowane posunięcia" 0 \
  {Włącz/wyłącz sugerowanie posunięć}
menuText P OptionsShowVarPopup "Pokaż drzewo wariantów" 0 {Włącz/wyłącz wyświetlanie okna wariantów}
menuText P OptionsRepetitionAlert "Powtarzające się alerty" 0 {Jak ogłosić powtarzające się stanowisko}
menuText P OptionsRepetitionOff "Wyłączony" 0 {Nie ogłaszaj powtórzeń}
menuText P OptionsRepetitionBanner "Transparent" 0 {Pokaż nieblokujący baner, który sam zanika}
menuText P OptionsRepetitionDialog "Wyskakujące okno dialogowe" 0 {Pokaż modalne okno dialogowe, które należy zamknąć}
translate P RepetitionTwice {2-krotne powtórzenie}
translate P RepetitionThreefold {Losowanie - 3-krotne powtórzenie}
menuText P OptionsMovesSpace "Dodaj spacje po nr posunięcia" 0 {Dodaj spacje po numerze posunięcia}
menuText P OptionsMovesLichess "Format adnotacji Lichess/ChessBase" 0 {Użyj formatu Lichess/ChessBase dla znaczników pól i strzałek}
menuText P OptionsMovesKey "Uzupełnianie z klawiatury" 0 \
  {Włącz/wyłącz automatyczne uzupełnianie posunięć z klawiatury}
menuText P OptionsMovesShowVarArrows "Pokaż strzałki dla wariantów" 0 {Włącz/wyłącz strzałki pokazujące posunięcia w wariantach}
menuText P OptionsMovesShowEngineVariationArrows "Pokaż strzałki dla wariantów silnika" 0 {Włącz/wyłącz strzałki linii PV silnika w trybie multiPV}
menuText P OptionsMovesGlossOfDanger "Kolorowe oznaczenie zagrożeń" 0 {Włącz/wyłącz kolorowe oznaczenie stopnia zagrożenia}
translate P OptionsGlistWheelRows {Liczba wierszy przewijanych kółkiem myszy}
translate P OptionsMovesTreeDepth {Domyślna liczba półposunięć w oknie drzewa wariantów}
translate P OptionsMovesEnginePvLength {Długość wyświetlanych linii PV silnika}
menuText P OptionsNumbers "Format liczb" 0 {Wybierz format liczb}
menuText P OptionsTheme "Motyw" 0 {Zmień wygląd interfejsu}
menuText P OptionsWindows "Okna" 0 {Opcje okien}
menuText P OptionsSounds "Dźwięki" 2 {Skonfiguruj dźwięki zapowiadania posunięć}
menuText P OptionsResources "Zasoby..." 0 {Wybierz pliki i foldery zasobów}
menuText P OptionsWindowsDock "Dokuj okna" 0 {Dokuj okna (wymaga ponownego uruchomienia)}
menuText P OptionsWindowsSaveLayout "Zapisz układ" 0 {Zapisz układ}
menuText P OptionsWindowsRestoreLayout "Przywróć układ" 0 {Przywróć układ}
menuText P OptionsWindowsShowGameInfo "Pokaż informacje o partii" 0 {Pokaż informacje o partii}
menuText P OptionsWindowsAutoLoadLayout "Automatycznie wczytaj pierwszy układ" 0 {Automatycznie wczytaj pierwszy układ przy starcie}
menuText P OptionsECO "Plik ECO" 7 {Wczytaj plik klasyfikacji ECO}
menuText P OptionsSpell "Plik sprawdzania pisowni" 11 \
  {Wczytaj plik pisowni Scid}
menuText P OptionsTable "Katalog tablic końcówek" 10 \
  {Wybierz plik tablicy końcówek; użyte zostaną wszystkie tablice w tym katalogu}
menuText P OptionsRecent "Ostatnie pliki" 0 {Zmień liczbę ostatnich plików wyświetlanych w menu Plik}
menuText P OptionsBooksDir "Katalog ksiąg debiutowych" 0 {Ustaw katalog ksiąg debiutowych}
menuText P OptionsTacticsBasesDir "Katalog baz" 0 {Ustaw katalog baz taktycznych (treningowych)}
menuText P OptionsPhotosDir "Katalog zdjęć" 0 {Ustaw katalog baz zdjęć}
menuText P OptionsThemeDir "Plik motywu (motywów)"  0 { Wczytaj plik pakietu motywu interfejsu }
translate P OptionsThemeOmarchy {Podążaj za motywem Omarchy}
menuText P OptionsSave "Zapisz opcje" 0 "Zapisz wszystkie ustawialne opcje do pliku $::optionsFile"
menuText P OptionsAutoSave "Automatycznie zapisuj opcje przy wyjściu" 0 \
  {Automatycznie zapisuj wszystkie opcje przy zamykaniu Scid}

# Help menu:
menuText P Help "Pomoc" 0
menuText P HelpContents "Zawatość" 0 {Pokaż spis treści pomocy}
menuText P HelpIndex "Indeks" 0 {Pokaż indeks pomocy}
menuText P HelpGuide "Skrócony przewodnik" 0 {Pokaż skrócony przewodnik pomocy}
menuText P HelpHints "Wskazówki" 0 {Pokaż stronę pomocy ze wskazówkami}
menuText P HelpContact "Dane kontaktowe" 1 {Pokaż stronę pomocy z informacjami kontaktowymi}
menuText P HelpTip "Porada dnia" 0 {Pokaż przydatną poradę Scid}
menuText P HelpStartup "Okno startowe" 0 {Pokaż okno startowe}
menuText P HelpAbout "O programie" 0 {Informacje o ScidCommunity}
menuText P UpdateCheck "Sprawdź aktualizacje" 0 {Sprawdź dostępność nowej wersji scidCommunity}
translate P UpdateChecking "Sprawdzam dostępność aktualizacji..."
translate P UpdateUpToDate "Używasz najnowszej wersji scidCommunity (%s)."
translate P UpdateAvailable "Dostępna jest nowa wersja scidCommunity: %s\n\nObecnie używasz %s."
translate P UpdateDownloadInstall "Pobierz i zainstaluj"
translate P UpdateViewRelease "Zobacz Informacje o wersji"
translate P UpdateNotNow "Nie teraz"
translate P UpdateCheckFailed "scidCommunity nie może sprawdzić dostępności aktualizacji. Sprawdź swoje połączenie internetowe i spróbuj ponownie."
translate P UpdateInstallConfirm "scidCommunity %s zostanie pobrany i zainstalowany.\n\nscidCommunity zostanie zamknięty po zakończeniu pobierania, a następnie uruchomi instalator."
translate P UpdateDownloading "Pobieranie scidCommunity %s..."
translate P UpdateDownloaded "Pobrano %s"
translate P UpdateDownloadFailed "Pobieranie aktualizacji nie powiodło się. Spróbuj ponownie później."

# Toolbar tooltips:
menuText P RotateBoard "Obróć szachownicę" 0 {Obróć szachownicę}

# Game info box popup menu:
menuText P GInfoHideNext "Ukryj następne posunięcie" 0
menuText P GInfoMaterial "Pokaż wartości materiału" 0
menuText P GInfoFEN "Pokaż pozycję FEN" 5
menuText P GInfoMarks "Pokaż kolorowe pola i strzałki" 5
menuText P GInfoWrap "Zawijaj długie wiersze" 0
menuText P GInfoFullComment "Pokaż pełny komentarz" 10
menuText P GInfoPhotos "Pokaż zdjęcia" 5
menuText P GInfoTBNothing "Tablice końcówek: nic" 12
menuText P GInfoTBResult "Tablice końcówek: tylko wynik" 12
menuText P GInfoTBAll "Tablice końcówek: wynik i najlepsze posunięcia" 19
menuText P GInfoDelete "(Od)znacz partię do usunięcia" 4
menuText P GInfoMark "(Od)znacz tę partię" 4
menuText P GInfoInformant "Skonfiguruj wartości informatora" 0

# General buttons:
translate P LichessOpenExplore {Eksplorator debiutów Lichess}
translate P LichessTitle {Eksplorator debiutów Lichess}
translate P LichessApiTokenReq {Token API Lichess (wymagany):}
translate P LichessDatabase {Baza danych:}
translate P LichessMasters {Mistrzowie}
translate P LichessGames {Partie Lichess}
translate P LichessPlayer {Zawodnik}
translate P LichessNumMoves {Liczba posunięć:}
translate P LichessTopGames {Najlepsze partie:}
translate P LichessRecentGames {Najnowsze partie:}
translate P LichessSinceYear {Od roku:}
translate P LichessUntilYear {Do roku:}
translate P LichessSinceMonth {Od (RRRR-MM):}
translate P LichessUntilMonth {Do (RRRR-MM):}
translate P LichessTimeControls {Kontrola czasu}
translate P LichessRatingGroups {Grupy rankingowe}
translate P LichessPlayerName {Nazwa użytkownika:}
translate P LichessPlayerColor {Kolor zawodnika:}
translate P LichessWhite {Białe}
translate P LichessBlack {Czarne}
translate P LichessGameModes {Tryby gry}
translate P LichessRated {Rankingowa}
translate P LichessCasual {Towarzyska}
translate P LichessTokenRequired {Wymagany jest token API Lichess.\n\nOd marca 2026 Lichess wymaga tokenu API do korzystania z Eksploratora debiutów. Wprowadź swój token w polu "Token API Lichess" powyżej.\n\nToken możesz utworzyć na stronie: https://lichess.org/account/oauth/token}
translate P LichessPlayerRequired {Wprowadź nazwę użytkownika Lichess dla bazy danych zawodnika.}
translate P LichessQuerying {Wysyłanie zapytania do Eksploratora debiutów Lichess...}
translate P LichessFailedQuery {Nie udało się odpytać Eksploratora debiutów Lichess:\n%s}
translate P LichessPositionNotFound {Nie znaleziono pozycji w bazie danych %s.\n\nAPI zwróciło:\n%s}
translate P LichessResultsTitle {Eksplorator debiutów Lichess - baza danych %s}
translate P LichessSummaryInfo {Razem: %s partii  |  Wygrane białych: %s (%s%%)  |  Remisy: %s (%s%%)  |  Wygrane czarnych: %s (%s%%)}
translate P LichessNoGamesFound {Nie znaleziono partii dla tej pozycji.}
translate P LichessMoves {Posunięcia:}
translate P LichessColMove {Posunięcie}
translate P LichessColWhite {Białe}
translate P LichessColDraws {Remisy}
translate P LichessColBlack {Czarne}
translate P LichessColTotal {Razem}
translate P LichessColWinPct {% wygranych}
translate P LichessColAvgRating {Śr. ranking}
translate P LichessColECO {ECO}
translate P LichessColOpening {Debiut}
translate P LichessTopGamesTitle {Najlepsze partie:}
translate P LichessRecentGamesTitle {Najnowsze partie:}
translate P LichessColWinner {Zwycięzca}
translate P LichessColWhiteRating {Ranking Białe}
translate P LichessColBlackRating {Ranking Czarne}
translate P LichessColDate {Data}
translate P LichessLoadGameConfirm {Wczytać partię %s vs %s (ID: %s) do schowka?}
translate P LichessLoadGameTitle {Wczytaj partię}
translate P LichessFetchGameFailed {Nie udało się pobrać partii %s:\n%s}
translate P LichessGameNotFound {Nie znaleziono partii %s na Lichess.}
translate P LichessImportFailed {Nie udało się zaimportować partii:\n%s}
translate P LichessGameLoaded {Partia wczytana do schowka pomyślnie.}

# Lichess Puzzles
translate P LichessPuzzlesTitle {Zadania Lichess}
translate P LichessPuzzlesDailyTitle {Zadanie dnia}
translate P LichessPuzzlesQuerying {Pobieranie zadań z Lichess...}
translate P LichessPuzzlesFailed {Nie udało się pobrać zadań Lichess:\n%s}
translate P LichessPuzzlesParseError {Nie udało się odczytać danych zadania}
translate P LichessPuzzlesLoadError {Nie udało się wczytać pozycji zadania}
translate P LichessPuzzlesSolve {Twój ruch! Znajdź najlepsze posunięcie.}
translate P LichessPuzzlesCorrect {Dobre posunięcie!}
translate P LichessPuzzlesWrong {To nie jest właściwe posunięcie - spróbuj innego.}
translate P LichessPuzzlesBestMove {Najlepsze posunięcie!  Kontynuuj...}
translate P LichessPuzzlesSolved {Zadanie rozwiązane! Gratulacje!}
translate P LichessPuzzlesPlaying {Rozwiązywanie zadania...}
translate P LichessPuzzlesStop {Stop}
translate P LichessPuzzlesNew {Nowe zadanie}
translate P LichessPuzzlesHint {Podpowiedź}
translate P LichessPuzzlesViewSolution {Pokaż rozwiązanie}
translate P LichessPuzzlesHintMsg {Spójrz na figurę na polu %s.}
translate P LichessPuzzlesSolutionMsg {Rozwiązanie:\n%s}
translate P LichessPuzzlesDifficulty {Poziom trudności:}
translate P LichessPuzzlesDiffEasiest {Najłatwiejsze}
translate P LichessPuzzlesDiffEasiestThenNormal {Najłatwiejsze, potem normalne}
translate P LichessPuzzlesDiffNormal {Normalne}
translate P LichessPuzzlesDiffNormalThenHardest {Normalne, potem najtrudniejsze}
translate P LichessPuzzlesDiffHardest {Najtrudniejsze}
translate P LichessPuzzlesColor {Graj jako:}
translate P LichessPuzzlesNextColor {Kolor w następnym zadaniu:}
translate P LichessPuzzlesSideToMove {Strona na posunięciu}
translate P LichessPuzzlesSolvedTitle {Zadanie rozwiązane!}
translate P LichessPuzzlesTheme {Motyw:}
translate P LichessPuzzlesMix {Zróżnicowany zestaw}
translate P LichessPuzzlesId {ID zadania}
translate P LichessPuzzlesPlays {Rozgrywki}
translate P LichessPuzzlesThemes {Motywy}
translate P LichessPuzzlesPerf {Typ}
translate P LichessPuzzlesClock {Zegar}
translate P LichessPuzzlesRated {Rankingowa}
translate P LichessPuzzlesGame {Partia}
translate P LichessPuzzlesNoNew {Nie znaleziono nowych zadań dla tych ustawień.\n\nSpróbuj zmienić motyw, poziom trudności albo kolor zadania.}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText P ToolsPublishLichessStudy "Opublikuj bieżącą grę w Lichess Studiuj..." 0 \
  {Opublikuj bieżącą grę jako nowy rozdział jednego ze swoich Lichess studiów}
translate P LichessStudyTitle {Opublikuj w badaniu Lichess.}
translate P LichessStudyToPublish {Aby opublikować: %s (jeden rozdział na grę)}
translate P LichessStudyToken {Token Lichess:}
translate P LichessStudyCreateToken {Utwórz token (zakresy study:read i study:write)}
translate P LichessStudySearch {Wyszukaj badanie:}
translate P LichessStudyChapterSettings {Ustawienia rozdziału}
translate P LichessStudyOrientation {Orientacja:}
translate P LichessStudyOrientationAuto {Automatyczny}
translate P LichessStudyAnalysisMode {Tryb analizy:}
translate P LichessStudyModeNormal {Normalna analiza}
translate P LichessStudyModeConceal {Ukryj kolejne ruchy}
translate P LichessStudyModePractice {Ćwicz z komputerem}
translate P LichessStudyModeGamebook {Interaktywna lekcja}
translate P LichessStudyCreateNew {Lub utwórz nowe badanie}
translate P LichessStudyName {Nazwa:}
translate P LichessStudyVisibility {Widoczność:}
translate P LichessStudyVisPrivate {Prywatny}
translate P LichessStudyVisUnlisted {Nie katalogowany}
translate P LichessStudyVisPublic {Publiczny}
translate P LichessStudyCreateAndPublish {Twórz i publikuj}
translate P LichessStudyAddByLink {Badanie, w którym uczestniczysz (link):}
translate P LichessStudyUnnamed {Badanie %s}
translate P LichessStudyAddButton {Dodać}
translate P LichessStudyReload {Załaduj ponownie listę}
translate P LichessStudyPublishButton {Publikować}
translate P LichessStudyPublishGames {Opublikuj w badaniu Lichess (%s)...}
translate P LichessStudyAddedByLink {dodane poprzez link}

translate P LichessStudyNeedToken {Wklej swój token Lichess i naciśnij „Zapisz”.}
translate P LichessStudyLoading {Ładowanie studiów...}
translate P LichessStudyAccountStatus {Konto %s: %s studia. Wybierz jeden i naciśnij „Opublikuj”.}
translate P LichessStudyTokenInvalid {Token zawiera nieprawidłowe znaki: skopiuj go ponownie z Lichess.}
translate P LichessStudySaveTokenFirst {Najpierw zapisz swój token Lichess.}
translate P LichessStudyChecking {Sprawdzanie badania %s...}
translate P LichessStudyPickStudy {Najpierw wybierz badanie z listy.}
translate P LichessStudyAddLinkPrompt {Wklej link do badania, np. https://lichess.org/study/AbCd1234}
translate P LichessStudyNameLength {Nazwa badania musi mieć od 2 do 100 znaków.}
translate P LichessStudyCreating {Tworzenie badania”%s„...}
translate P LichessStudyCreateFailed {Nie można utworzyć badania”%s": %s\n\nNic nie zostało opublikowane.}
translate P LichessStudyDbClosed {Baza danych nie jest już otwarta.}
translate P LichessStudyTooManyGames {Wybrałeś %s gry, ale Lichess badanie zawiera co najwyżej %s rozdziałów.}
translate P LichessStudyNoGame {Na planszy nie ma żadnej gry.\n\nAby opublikować gry z bazy danych, wybierz je na Liście gier i użyj menu podręcznego.}
translate P LichessStudyNoUsername {Nie można odczytać nazwy użytkownika z odpowiedzi Lichess.}
translate P LichessStudyCurlNotFound {curl nie znaleziono: trzeba porozmawiać z Lichess.}
translate P LichessStudyGameNotFound {Gra %s nie została znaleziona w bazie danych.}
translate P LichessStudyCannotRead {Nie można odczytać gry %s: %s}

translate P LichessStudyFull {studium jest pełne: studium Lichess zawiera co najwyżej %s rozdziałów.}
translate P LichessStudyNoAnswer {Brak odpowiedzi od Lichess: sprawdź swoje połączenie internetowe.}
translate P LichessStudy401 {Nieprawidłowy lub wygasły token (401).}
translate P LichessStudy403 {Odmowa pozwolenia (403): w tokenie brakuje zakresów study:read/study:write lub nie można pisać do tego badania.}
translate P LichessStudy404 {Nie znaleziono badania (404) lub jest ono prywatne i nie jesteś członkiem.}
translate P LichessStudy429 {Zbyt wiele żądań do Lichess (429): poczekaj minutę i spróbuj ponownie.}
translate P LichessStudyHttpError {Lichess (HTTP %s): %s}
translate P LichessStudyUnexpected {Nieoczekiwana odpowiedź od Lichess (HTTP %s). %s}
translate P LichessStudyNetworkError {Błąd sieci: %s}

translate P LichessStudyOvfFree {„%s” ma tylko %s darmowe rozdziały z %s (limit Lichess), ale chcesz publikować %s gry.}
translate P LichessStudyOvfFull {„%s” jest pełne: studium Lichess zawiera co najwyżej %s rozdziałów.}
translate P LichessStudyOvfQuestion {%s\n\nCo chcesz zrobić?}
translate P LichessStudyOvfFirst {Publikuj tylko pierwszą %s gry tutaj (%s nie zostaną opublikowane)}
translate P LichessStudyOvfSplit {Opublikuj pierwsze %s gry tutaj, a pozostałe %s w ramach nowego badania}
translate P LichessStudyOvfAllNew {Opublikuj wszystkie %s gry w ramach nowego badania}
translate P LichessStudyOvfName {Nowa nazwa badania:}

translate P LichessStudyCancelled {Publikacja anulowana: nic nie zostało opublikowane.}
translate P LichessStudyCheckingFree {Sprawdzanie bezpłatnych rozdziałów w „%s„...}
translate P LichessStudyPublishing {Wydawniczy %s gra(-y) do „%s„...}
translate P LichessStudyGamesNotPublished {Gry nieopublikowane ze względu na zapełnienie opracowania: %s.}
translate P LichessStudyEmptyNew {Nowe badanie”%s" został utworzony, ale nie zawiera żadnej z gier (%s).}
translate P LichessStudyNothingPublished {Nic nie zostało opublikowane.%s}
translate P LichessStudyReport {Utworzono %s z %s rozdziałów (%s).%s\n\nOtworzyć badanie w przeglądarce?}
translate P LichessStudyReportItem {%s W "%s"}
translate P LichessStudyNoChapters {Nie utworzono żadnego rozdziału.%s}
translate P LichessStudyReports {Lichess raporty: %s}

translate P About {O programie}
translate P Back {Wstecz}
translate P Apply {Zastosuj}
translate P Browse {Przeglądaj}
translate P Cancel {Anuluj}
translate P Continue {Kontynuuj}
translate P Clear {Wyczyść}
translate P Close {Zamknij}
translate P Contents {Zawartość}
translate P Defaults {Domyślne}
translate P InvertSearch {Odwróć wyszukiwanie}
translate P Delete {Usuń}
translate P Graph {Wykres}
translate P Help {Pomoc}
translate P Hide {Ukryj}
translate P Import {Importuj}
translate P Index {Indeks}
translate P LoadGame {Wczytaj partię}
translate P PgnOpenInViewer {Otwórz w przeglądarce PGN}
translate P MergeGame {Scal partię}
translate P MergeGames {Scal partie}
translate P Preview {Podgląd}
translate P Revert {Cofnij zmiany}
translate P Rename {Zmień nazwę}
translate P Save {Zapisz}
translate P Search {Szukaj}
translate P Stop {Stop}
translate P Store {Zapisz}
translate P Update {Odśwież}
translate P ChangeOrient {Zmień położenie okna}
translate P ShowIcons {Pokaż ikony}
translate P None {Brak}
translate P First {Pierwsza}
translate P Current {Bieżąca}
translate P Last {Ostatnia}

# General messages:
translate P game {partia}
translate P games {partie}
translate P move {posunięcie}
translate P moves {posunięcia}
translate P all {wszystkie}
translate P Yes {Tak}
translate P No {Nie}
translate P Both {Oba}
translate P King {Król}
translate P Queen {Hetman}
translate P Rook {Wieża}
translate P Bishop {Goniec}
translate P Knight {Skoczek}
translate P Pawn {Pion}
translate P White {Białe}
translate P Black {Czarne}
translate P Player {Zawodnik}
translate P Rating {Ranking}
translate P RatingDiff {Różnica rankingów (białe - czarne)}
translate P AverageRating {Średni ranking}
translate P Event {Turniej}
translate P Site {Miejsce}
translate P Country {Kraj}
translate P IgnoreColors {Ignoruj kolory}
translate P Date {Data}
translate P EventDate {Data turnieju}
translate P Decade {Dekada}
translate P Year {Rok}
translate P Month {Miesiąc}
translate P Months {styczeń luty marzec kwiecień maj czerwiec lipiec sierpień wrzesień październik listopad grudzień}
translate P Days {Nd Pn Wt Śr Cz Pt So}
translate P YearToToday {Ostatni rok}
translate P YearToTodayTooltip {Ustaw datę od roku wstecz do dziś}
translate P Result {Wynik}
translate P Round {Runda}
translate P Length {Długość}
translate P ECOCode {Kod ECO}
translate P ECO {ECO}
translate P Deleted {Usunięta}
translate P SearchResults {Wyniki wyszukiwania}
translate P OpeningTheDatabase {Otwieranie bazy danych}
translate P Database {Baza danych}
translate P Filter {Filtr}
translate P noGames {brak partii}
translate P allGames {wszystkie partie}
translate P empty {pusta}
translate P clipbase {schowek}
translate P score {ocena}
translate P StartPos {Pozycja początkowa}
translate P Total {Razem}
translate P readonly {tylko do odczytu}

# Import games (skip duplicates):
translate P ImportInto {Importuj do:}
translate P ImportStripComments {Usuń komentarze z importowanych gier}
translate P Clipbase {Schowek}
translate P NoWritableDatabases {Nie otwarto żadnej bazy do zapisu. Najpierw otwórz lub utwórz bazę danych.}
translate P Imported {Zaimportowano}
translate P Into {do}
translate P Skipped {Pominięto}
translate P DuplicateGame {zduplikowana partia}
translate P DuplicateGames {zduplikowane partie}
translate P PgnErrorsWarnings {Błędy/ostrzeżenia w pliku PGN:}
translate P NoPgnErrorsWarnings {bez błędów i ostrzeżeń w pliku PGN.}

# Standard error messages:
translate P ErrNotOpen {To nie jest otwarta baza.}
translate P ErrReadOnly {Ta baza jest tylko do odczytu; nie można jej zmienić.}
translate P ErrSearchInterrupted {Wyszukiwanie przerwano; wyniki są niepełne.}
translate P ErrNoClockComments {W tej partii nie znaleziono komentarzy zegara [%clk]. Aby użyć tej funkcji, dodaj czasy zegara w oknie komentarzy (Ctrl+E).}
translate P ErrFileInUse {Błąd: plik jest już używany. Zamknij inne aplikacje korzystające z tej bazy danych.}

# Drag and drop
translate P DndCannotOpenUri {Nie można otworzyć adresu URI}
translate P DndInvalidUri {Nieprawidłowy adres URI}
translate P DndUriRejected {Adres URI odrzucony}
translate P DndUriRejectedDetail {Bazy danych Scid (.si5, .si4, .si3) lub pliki PGN/EPD.}
translate P DndEmptyUriList {Nie znaleziono plików na usuniętej liście URI}
translate P DndOwnerDidntRespond {Upuszczenie nie powiodło się: właściciel wyboru nie odpowiedział}




# Game information:
translate P twin {duplikat}
translate P deleted {usunięta}
translate P comment {komentarz}
translate P hidden {ukryta}
translate P LastMove {Ostatnie posunięcie}
translate P NextMove {Następne}
translate P GameStart {Początek partii}
translate P LineStart {Początek wariantu}
translate P GameEnd {Koniec partii}
translate P LineEnd {Koniec wariantu}

# Player information:
translate P PInfoAll {Wyniki dla <b>wszystkich</b> partii}
translate P PInfoFilter {Wyniki dla partii z <b>filtra</b>}
translate P PInfoAgainst {Wyniki przeciwko}
translate P PInfoMostWhite {Najczęstsze debiuty białymi}
translate P PInfoMostBlack {Najczęstsze debiuty czarnymi}
translate P PInfoRating {Historia rankingu}
translate P PInfoBio {Biografia}
translate P PInfoEditRatings {Edytuj rankingi}
translate P PInfoEloFile {Plik}

# Tablebase information:
translate P Draw {Remis}
translate P with {z}
translate P only {tylko}
translate P lose {przegrywają}
translate P loses {przegrywa}

# Tip of the day:
translate P Tip {Porada}
translate P TipAtStartup {Porada przy starcie}
translate P TipConvertPGN {Możesz uzyskać lepszą wydajność, konwertując pliki PGN}

# Tree window menus:
menuText P TreeFile "Plik" 0
menuText P TreeFileFillWithBase "Wypełnij pamięć podręczną bazą" 0 {Wypełnij plik pamięci podręcznej wszystkimi partiami z bieżącej bazy}
menuText P TreeFileFillWithGame "Wypełnij pamięć podręczną partią" 0 {Wypełnij plik pamięci podręcznej bieżącą partią z bieżącej bazy}
menuText P TreeFileSetCacheSize "Rozmiar pamięci podręcznej" 0 {Ustaw rozmiar pamięci podręcznej}
menuText P TreeFileCacheInfo "Informacje o pamięci podręcznej" 0 {Pokaż informacje o wykorzystaniu pamięci podręcznej}
menuText P TreeFileSave "Zapisz plik pamięci podręcznej" 0 {Zapisz plik pamięci podręcznej drzewa wariantów (.stc)}
menuText P TreeFileFill "Wypełnij plik pamięci podręcznej" 0 \
  {Wypełnij plik pamięci podręcznej typopwymi pozycjami debiutowymi}
menuText P TreeFileBest "Lista najlepszych partii" 0 {Pokaż listę najlepszych partii drzewa wariantów}
menuText P TreeFileGraph "Okno wykresu" 0 {Pokaż wykres dla tej gałęzi drzewa wariantów}
menuText P TreeFileCopy "Kopiuj tekst drzewa do schowka" 1 \
  {Skopiuj statystyki drzewa do schowka}
menuText P TreeFileClose "Zamknij drzewo wariantów" 0 {Zamknij okno drzewa}
menuText P TreeMask "Maska" 0
menuText P TreeMaskNew "Nowa" 0 {Nowa maska}
menuText P TreeMaskOpen "Otwórz" 0 {Otwórz maskę}
menuText P TreeMaskOpenRecent "Otwórz ostatnią" 0 {Otwórz ostatnią maskę}
menuText P TreeMaskSave "Zapisz" 0 {Zapisz maskę}
menuText P TreeMaskClose "Zamknij" 0 {Zamknij maskę}
menuText P TreeMaskFillWithGame "Wypełnij partią" 0 {Wypełnij maskę partią}
menuText P TreeMaskFillWithBase "Wypełnij bazą" 0 {Wypełnij maskę wszystkimi partiami z bazy}
menuText P TreeMaskInfo "Informacje" 0 {Pokaż statystyki dla bieżącej maski}
menuText P TreeMaskDisplay "Pokaż mapę maski" 0 {Pokaż dane maski w formie drzewa}
menuText P TreeMaskSearch "Szukaj" 0 {Szukaj w bieżącej masce}
menuText P TreeSort "Sortuj" 0
menuText P TreeSortAlpha "Alfabetycznie" 0
menuText P TreeSortECO "Kod ECO" 0
menuText P TreeSortFreq "Częstość" 0
menuText P TreeSortScore "Wynik" 0
menuText P TreeOpt "Opcje" 0
menuText P TreeOptSlowmode "tryb wolny" 0 {Tryb wolny dla aktualizacji (wysoka dokładność)}
menuText P TreeOptFastmode "Tryb szybki" 0 {Tryb szybki dla aktualizacji (bez transpozycji posunięć)}
menuText P TreeOptFastAndSlowmode "Tryb szybki i wolny" 0 {Tryb szybki, a następnie wolny dla aktualizacji}
menuText P TreeOptStartStop "Automatyczne odświeżanie" 0 {Przełącza automatyczne odświeżanie okna drzewa wariantów}
menuText P TreeOptLock "Zablokuj" 0 {Zablokuj/odblokuj drzewo do bieżącej bazy danych}
menuText P TreeOptTraining "Trening" 0 {Włącz/wyłącz tryb treningu drzewa}
menuText P TreeOptDepth "Półposunięcia" 0 {Liczba półposunięć wyświetlanych w drzewie (1-4)}
menuText P TreeOptAutosave "Automatyczny zapis pliku pamięci podręcznej" 0 \
  {Automatycznie zapisuj plik pamięci podręcznej przy zamykaniu okna drzewa}
menuText P TreeHelp "Pomoc" 0
menuText P TreeHelpTree "Pomoc drzewa" 0
menuText P TreeHelpIndex "Indeks pomocy" 0
menuText P TreeFindGames "Znajdź partie z adnotacją NAG" 0 {Utwórz listę partii, w których to posunięcie ma symbol adnotacji.}
translate P SaveCache {Zapisz pamięć podręczną}
translate P Training {Trening}
translate P PlayFromHere {Zagraj stąd}
translate P PlayFromHereHelp {Silnik odpowiada, gdy jako pierwszy zostanie osiągnięty limit czasu lub głębokości. Zero oznacza brak limitu dla tego pola.}
translate P PlayFromHereLimit {Ustaw limit czasu i głębokości}
translate P PlayFromHereBusy {Zakończ bieżącą recenzję lub najpierw Zakończ grę.}
translate P TreeTrainingEndOfLine {Koniec wariantu.}
translate P TreeTrainingMoveNotInBase {Tego posunięcia brak w bazie danych.}
translate P LockTree {Zablokuj}
translate P TreeDepth {Półposunięcia:}
translate P TreeLocked {zablokowane}
translate P TreeBest {Najlepsze}
translate P TreeBestGames {Najlepsze partie z drzewa wariantów}
translate P TreeFindAnyAnn {dowolna adnotacja}
translate P TreeFindStalePos {Bieżąca pozycja nie odpowiada pozycji w drzewie wariantów.\nWróć do tej pozycji i spróbuj ponownie.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate P TreeTitleRow \
  {    Posunięcia                ECO       Częstość     Wynik ŚrElo  Perf  śrDł ŚrRok  %Remisów  %Wygr.}
translate P TreeTotal {RAZEM}
translate P DoYouWantToSaveFirst {Czy najpierw chcesz zapisać?}
translate P AddToMask {Dodaj do maski}
translate P RemoveFromMask {Usuń z maski}
translate P AddThisMoveToMask {Dodaj to posunięcie do maski}
translate P SearchMask {Szukaj w masce}
translate P DisplayMask {Pokaż maskę}
translate P Nag {Kod NAG}
translate P Marker {Znacznik}
translate P Include {Uwzględnij}
translate P Exclude {Wyklucz}
translate P MainLine {Linia główna}
translate P Bookmark {Zakładka}
translate P NewLine {Nowy wariant}
translate P ToBeVerified {Do sprawdzenia}
translate P ToTrain {Do treningu}
translate P Dubious {Wątpliwe}
translate P ToRemove {Do usunięcia}
translate P NoMarker {Brak znacznika}
translate P ColorMarker {Kolor}
translate P WhiteMark {Biały}
translate P GreenMark {Zielony}
translate P YellowMark {Żółty}
translate P BlueMark {Niebieski}
translate P RedMark {Czerwony}
translate P CommentMove {Komentarz do posunięcia}
translate P CommentPosition {Komentarz do pozycji}
translate P AddMoveToMaskFirst {Najpierw dodaj posunięcie do maski}
translate P OpenAMaskFileFirst {Najpierw otwórz plik maski}
translate P Positions {Pozycje}
translate P Moves {Posunięcia}

# Finder window:
menuText P FinderFile "Plik" 0
menuText P FinderFileSubdirs "Przeszukaj podkatalogi" 0
menuText P FinderFileClose "Zamknij wyszukiwarkę plików" 0
menuText P FinderSort "Sortuj" 0
menuText P FinderSortType "Typ" 0
menuText P FinderSortSize "Rozmiar" 0
menuText P FinderSortMod "Zmodyfikowano" 0
menuText P FinderSortName "Nazwa" 0
menuText P FinderSortPath "Ścieżka" 0
menuText P FinderTypes "Typy" 0
menuText P FinderTypesScid "Bazy danych Scid" 0
menuText P FinderTypesOld "Bazy danych Scid w starym formacie" 0
menuText P FinderTypesPGN "Pliki PGN" 0
menuText P FinderTypesEPD "Pliki EPD" 0
menuText P FinderTypesRep "Pliki repertuaru debiutowego" 0
menuText P FinderHelp "Pomoc" 0
menuText P FinderHelpFinder "Pomoc wyszukiwarki plików" 0
menuText P FinderHelpIndex "Indeks pomocy" 0
translate P FileFinder {Wyszukiwarka plików}
translate P FinderDir {Katalog}
translate P FinderDirs {Katalogi}
translate P FinderFiles {Pliki}
translate P FinderUpDir {w górę}
translate P FinderCtxOpen {Otwórz}
translate P FinderCtxBackup {Kopia zapasowa}
translate P FinderCtxCopy {Kopiuj}
translate P FinderCtxMove {Przenieś}
translate P FinderCtxDelete {Usuń}

# Player finder:
menuText P PListFile "Plik" 0
menuText P PListFileUpdate "Aktualizuj" 0
menuText P PListFileClose "Zamknij wyszukiwarkę zawodników" 0
menuText P PListSort "Sortuj" 0
menuText P PListSortName "Nazwa" 0
menuText P PListSortElo "Elo" 0
menuText P PListSortGames "Partie" 0
menuText P PListSortOldest "Najstarsze" 0
menuText P PListSortNewest "Najnowsze" 2

# Tournament finder:
menuText P TmtFile "Plik" 0
menuText P TmtFileUpdate "Aktualizuj" 0
menuText P TmtFileClose "Zamknij wyszukiwarkę turniejów" 0
menuText P TmtSort "Sortuj" 0
menuText P TmtSortDate "Data" 0
menuText P TmtSortPlayers "Zawodnicy" 0
menuText P TmtSortGames "Partie" 0
menuText P TmtSortElo "Elo" 0
menuText P TmtSortSite "Miejsce" 0
menuText P TmtSortEvent "Turniej" 1
menuText P TmtSortWinner "Zwycięzca" 0
translate P TmtLimit "Limit listy"
translate P TmtMeanElo "Średnie Elo"
translate P TmtNone "Nie znaleziono pasujących turniejów."

# Graph windows:
menuText P GraphFile "Plik" 0
menuText P GraphFileColor "Zapisz jako kolorowy PostScript..." 8
menuText P GraphFileGrey "Zapisz jako PostScript w odcieniach szarości..." 8
menuText P GraphFileClose "Zamknij okno" 6
menuText P GraphOptions "Opcje" 0
menuText P GraphOptionsWhite "Białe" 0
menuText P GraphOptionsBlack "Czarne" 0
menuText P GraphOptionsBoth "Oba" 1
menuText P GraphOptionsPInfo "Zawodnik z informacji o zawodniku" 0
menuText P GraphOptionsEloFile "Elo z pliku rankingu" 0
menuText P GraphOptionsEloDB "Elo z bazy danych" 0
translate P GraphFilterTitle "Wykres filtra: procent partii osiągających pozycję"
translate P GraphAbsFilterTitle "Wykres filtra: częstość partii"
translate P GraphWinPctTitle "Wykres filtra: % wygranych (1-0 i 0-1) w bieżącej pozycji wg roku"
translate P ConfigureFilter "Skonfiguruj osie X dla roku, rankingu i posunięć"
translate P FilterEstimate "Szacuj"
translate P TitleFilterGraph "ScidCommunity: Wykres filtra"
translate P WinPct "% wygranych"
translate P GraphLine "Wykres liniowy"
translate P GraphBar "Wykres słupkowy"
translate P GraphPopup "Szachownica w oknie podręcznym"
translate P PgnVarClose {Zamknij wszystkie warianty}
translate P PgnVarOpen {Otwórz wszystkie warianty}
translate P PgnEvaluate {Oceń}
translate P PgnSaveEval {Zapisz ocenę}
translate P PgnOptShort "Krótki nagłówek (3-liniowy)"
translate P PgnOptSymbols "Symbole komentarzy"
translate P PgnOptIndentC "Wcinaj komentarze"
translate P PgnOptIndentV "Wcinaj warianty"
translate P PgnOptColumn "Układ kolumnowy (jedno posunięcie w wierszu)"
translate P PgnOptSpace "Spacja po nr posunięcia"
translate P PgnOptStripMarks "Usuń kody kolorowych pól/strzałek"
translate P PgnOptBoldMainLine "Pogrubiaj posunięcia linii głównej"

# Analysis window:
translate P AddVariation {Dodaj wariant}
translate P AddAllVariations {Dodaj wszystkie warianty}
translate P AddMove {Dodaj posunięcie}
translate P Annotate {Dodaj adnotacje}
translate P ShowAnalysisBoard {Pokaż szachownicę analizy}
translate P ShowInfo {Pokaż informacje silnika}
translate P FinishGame {Dokończ partię}
translate P FinishGameSlot2Warning {Slot silnika 2 jest już używany przez otwarte okno analizy.\n\nDokończenie partii używa slotów silników 1 i 2 i może przejąć kontrolę nad tym silnikiem. Kontynuować?}
translate P StopEngine {Zatrzymaj silnik}
translate P StartEngine {Start/Stop}
translate P LockEngine {Zablokuj silnik}
translate P AnalysisCommand {Polecenie analizy}
translate P PreviousChoices {Poprzednie wybory}
translate P AnnotateTime {Czas na posunięcie w s.}
translate P AnnotateWhich {Dodaj warianty}
translate P AnnotateAll {Dla posunięć obu stron}
translate P AnnotateAllMoves {Dodaj adnotacje dla wszystkich posunięć}
translate P AnnotateWhite {Tylko dla posunięć białych}
translate P AnnotateBlack {Tylko dla posunięć czarnych}
translate P AnnotateBlundersOnly {Gdy posunięcie w partii jest poważnym błędem}
translate P AnnotateBlundersOnlyScoreChange {Analiza zgłasza poważny błąd przy zmianie oceny od/do: }
translate P BlundersThreshold {Próg błędu}
translate P ScoreAllMoves {Oceń wszystkie posunięcia}
translate P LowPriority {Niski priorytet CPU}
translate P ClickHereToSeeMoves {Kliknij tutaj, aby zobaczyć posunięcia}
translate P ConfigureInformant {Wartości Informatora}
translate P Informant!? {Interesujące posunięcie}
translate P Informant? {Słabe posunięcie}
translate P Informant?? {Poważny błąd}
translate P Informant?! {Wątpliwe posunięcie}
translate P Informant+= {Białe mają niewielką przewagę}
translate P Informant+/- {Białe mają wyraźną przewagę}
translate P Informant+- {Białe mają decydującą przewagę}
translate P Informant+-- {Białe mają miażdżącą przewagę}
translate P AutoComment {Automatyczny komentarz}
translate P AutoCommentTooltip {Wygeneruj komentarz AI dla bieżącej pozycji}
translate P AnalysisAutoCommentTooltip {Wygeneruj komentarz AI dla całej partii}
translate P MoveLabelBest {Najlepsze}
translate P MoveLabelExcellent {Znakomite}
translate P MoveLabelGood {Dobre}
translate P MoveLabelInaccuracy {Niedokładność}
translate P MoveLabelMistake {Błąd}
translate P MoveLabelBlunder {Poważny błąd}
translate P MoveLabelBrilliant {Błyskotliwe}
translate P MoveLabelGreat {Świetne}
translate P MoveLabelMiss {Przeoczona szansa}
translate P MoveLabelForced {Wymuszone}
translate P MoveLabelBook {Teoria debiutowa}
translate P GameComment {Komentarz do partii - AI}
translate P GameCommentTooltip {Przeskanuj partię pod kątem opisanych posunięć i wygeneruj podsumowanie AI}
translate P ReviewGameButton {Analiza partii}
translate P ReviewGameButtonTooltip {Przeanalizuj każde posunięcie w bieżącym wariancie i oceń je}
translate P ReviewMoveButton {Komentarz do posunięcia}
translate P ReviewMoveButtonTooltip {Oceń podświetlone posunięcie i zapisz w partii}
translate P ReviewSettings {Ustawienia analizy}
translate P ReviewSettingsTooltip {Ustaw parametry analizy}
translate P ToolsWhatThreat {Co grozi?}
translate P ToolsWhatThreatTooltip {Zapytaj silnik, czym grozi strona na posunięciu}
translate P WhatThreatRunning {Analiza zagrożeń już trwa.}
translate P WhatThreatNoEngine {Nie skonfigurowano silnika. Wybierz go w Narzędzia -> Konfiguruj silniki albo najpierw otwórz okno silnika.}
translate P WhatThreatNoPosition {Nie ma pozycji do obejrzenia.}
translate P WhatThreatNoMove {Nie ma tu ruchu do skomentowania. Przejdź najpierw do ruchu w partii.}
translate P WhatThreatFailed {Nie udało się uruchomić analizy zagrożeń: %s}
translate P WhatThreatNothingForcing {%s nie ma tu nic forsującego: żaden ruch nie zdobywa materiału ani nie daje szacha.}
translate P ReviewVerifier {Silnik weryfikujący}
translate P ReviewVerifierOff {Wyłączony (bez weryfikacji)}
translate P ReviewVarLines {Liczba wariantów do zapisania}
translate P ReviewVarCp {Różnica ocen wariantów (cp)}
translate P ReviewMoveWait {Czekaj na osiągnięcie zadanej głębokości analizy}
translate P ReviewMovetime {Limit czasu (ms)}
translate P ReviewOpeningMoves {Ruchy otwierające}
translate P StopNow {Zatrzymaj teraz}
translate P StopAfterThisGame {Zatrzymaj po tej partii}
translate P ReviewFromPreset {%s (z ustawień silnika)}
translate P ReviewProgress {Analiza pozycji %s z %s}
translate P ReviewWaitForDepth {Oczekiwanie na głębokość analizy %s}
translate P ReviewFailed {Analiza nie powiodła się: %s}
translate P ReviewCoach {Tekst trenera}
translate P ReviewCoachProgress {adnotacja %s z %s · tekst %s z %s}
translate P ReviewWriting {Zapisywanie przeglądu...}
translate P ReviewCoachSettings {Ustawienia trenera...}
translate P ReviewCoachNoModel {Tekst trenera jest włączony, ale nie wybrano modelu. Otwórz ustawienia przeglądu i naciśnij Ustawienia trenera..., aby wybrać dostawcę i model.}
translate P ReviewCoachKept {Przegląd anulowany: zachowano %s z %s notatek trenera.}
translate P ReviewCoachDiscarded {Przegląd jest gotowy, ale tekst trenera został odrzucony: podczas pisania modelu otwarto inną partię.}
translate P ReviewCoachSummaryLabel {Streszczenie}
translate P ReviewCoachLevelLabel {Poziom}
translate P ReviewCoachOpeningLabel {Debiut}
translate P ReviewCoachPhase {ruchy %d-%d - celność W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate P ReviewReportMarker {Recenzja gry}
translate P ReviewReportSide {%s: dokładność %s%%, ACPL %d, szacunkowe Elo %d}
translate P ReviewReportLabels {%s: %s}
translate P ReviewReportKeyMoments {Kluczowe momenty: %s}
translate P ReviewReportPhases {Fazy: %s}
translate P ReviewReportPhase {%s: ruchy %d-%d (%s %.1f / %s %.1f)}
translate P ReviewReportOpening {debiut}
translate P ReviewReportMiddlegame {gra środkowa}
translate P ReviewReportEndgame {etap końcowy}
translate P TimeMs {Czas (ms)}


# Book window
translate P Book {Księga debiutowa}
translate P OtherBookMoves {Księga przeciwnika}
translate P OtherBookMovesTooltip {Posunięcia, na które przeciwnik ma odpowiedź}
translate P Alphabetical {Alfabetycznie}
translate P BookCount {Książki}

# Configure Engines dialog:
translate P EngineList {Konfiguruj silniki}
translate P EngineName {Nazwa}
translate P EngineCmd {Polecenie}
translate P EngineArgs {Parametry}
translate P EngineDir {Katalog}
translate P EngineElo {Elo}
translate P EngineTime {Data}
translate P EngineNew {Nowy}
translate P EngineEdit {Edytuj}
translate P EngineRequired {Pola pogrubione są wymagane; pozostałe są opcjonalne}
translate P EngineNameInUse {Silnik o nazwie %s już istnieje. Czy zapisać ten silnik pod nazwą %s?}
translate P EngineProtocol {Protokół komunikacji}
translate P EngineNotation {Notacja posunięć}
translate P EngineFlipEvaluation {Odwróć perspektywę oceny}
translate P EngineShowLog {Pokaż dziennik komunikacji}
translate P EngineNetworkd {Akceptuj połączenia zdalne}
translate P EngineSelect {Wybierz bieżący silnik}
translate P EngineAddLocal {Dodaj silnik lokalny}
translate P EngineAddRemote {Dodaj silnik zdalny}
translate P EngineReload {Wczytaj ponownie bieżący silnik}
translate P EngineClone {Utwórz kopię bieżącego silnika}
translate P EngineDuplicate {Duplikuj}
translate P EngineDelete {Usuń bieżący silnik}
translate P EngineOpenWindow {Otwórz okno silnika}

# PGN window menus:
menuText P PgnFile "Plik" 0
menuText P PgnFileCopy "Kopiuj partię do schowka" 0
menuText P PgnFilePrint "Zapisz do pliku..." 0
menuText P PgnFileClose "Zamknij okno PGN" 10
menuText P PgnOpt "Wyświetlanie" 0
menuText P PgnOptColor "Kolorowe wyświetlanie" 0
menuText P PgnOptShort "Krótki nagłówek (3-liniowy)" 0
menuText P PgnOptSymbols "Symbole komentarzy" 1
menuText P PgnOptIndentC "Wcinaj komentarze" 0
menuText P PgnOptIndentV "Wcinaj warianty" 7
menuText P PgnOptColumn "Układ kolumnowy (jedno posunięcie w wierszu)" 1
menuText P PgnOptSpace "Spacja po nr posunięcia" 1
menuText P PgnOptStripMarks "Usuń kody kolorowych pól/strzałek" 1
menuText P PgnOptBoldMainLine "Pogrubiaj posunięcia linii głównej" 4
menuText P PgnColor "Kolory" 0
menuText P PgnColorHeader "Nagłówek..." 0
menuText P PgnColorAnno "Adnotacje..." 0
menuText P PgnColorComments "Komentarze..." 0
menuText P PgnColorVars "Warianty..." 0
menuText P PgnColorBackground "Tło..." 0
menuText P PgnColorMain "Linia główna..." 0
menuText P PgnColorCurrent "Tło bieżącego posunięcia..." 1
menuText P PgnHelp "Pomoc" 0
menuText P PgnHelpPgn "Pomoc PGN" 0
menuText P PgnHelpIndex "Indeks" 0
translate P PgnWindowTitle {Okno PGN - partia %u}

# Notation pane (PGN window) button tooltips:
translate P TBLookupTooltip {Baza końcówek na Lichess}
translate P LichessEvalTooltip {Ocena bieżącej pozycji w chmurze Lichess}
translate P LichessUploadTooltip {Prześlij partię do Lichess.org}
translate P ChessComTooltip {Otwórz partię na szachownicy analitycznej Chess.com}
translate P ChessDBTooltip {Otwórz bieżącą pozycję w ChessDB.cn}
translate P LichessOpenExTooltip {Eksplorator debiutów Lichess dla bieżącej pozycji}
translate P LichessMonitorTooltip {Wstrzymaj/wznów aktualizacje na żywo}
translate P LucasChessNoMacOS {Silniki Lucas Chess nie są dostępne w systemie macOS}

# Crosstable window menus:
menuText P CrosstabFile "Plik" 0
menuText P CrosstabFileText "Zapisz do pliku tekstowego..." 9
menuText P CrosstabFileHtml "Zapisz do pliku HTML..." 9
menuText P CrosstabFileClose "Zamknij okno tabeli turniejowej" 0
menuText P CrosstabEdit "Edycja" 0
menuText P CrosstabEditEvent "Turniej" 0
menuText P CrosstabEditSite "Miejsce" 0
menuText P CrosstabEditDate "Data" 0
menuText P CrosstabOpt "Wyświetlanie" 0
menuText P CrosstabOptAll "Każdy z każdym" 0
menuText P CrosstabOptSwiss "System szwajcarski" 0
menuText P CrosstabOptKnockout "Pucharowy" 0
menuText P CrosstabOptAuto "Automatycznie" 1
menuText P CrosstabOptAges "Wiek" 8
menuText P CrosstabOptNats "Narodowość" 0
menuText P CrosstabOptRatings "Rankingi" 0
menuText P CrosstabOptTitles "Tytuły" 0
menuText P CrosstabOptBreaks "Punktacja dodatkowa" 4
menuText P CrosstabOptDeleted "Uwzględnij usunięte partie" 8
menuText P CrosstabOptColors "Kolory (tylko turniej szwajcarski)" 0
menuText P CrosstabOptColumnNumbers "Numerowane kolumny (tylko każdy z każdym)" 2
menuText P CrosstabOptGroup "Grupuj wyniki" 0
menuText P CrosstabSort "Sortuj" 0
menuText P CrosstabSortName "Nazwa" 0
menuText P CrosstabSortRating "Ranking" 0
menuText P CrosstabSortScore "Wynik" 0
menuText P CrosstabColor "Kolor" 0
menuText P CrosstabColorPlain "Zwykły tekst" 0
menuText P CrosstabColorHyper "Hipertekst" 0
menuText P CrosstabHelp "Pomoc" 0
menuText P CrosstabHelpCross "Pomoc tabeli turniejowej" 0
menuText P CrosstabHelpIndex "Indeks pomocy" 0
translate P SetFilter {Ustaw filtr}
translate P AddToFilter {Dodaj do filtra}
translate P Swiss {System szwajcarski}
translate P Category {Kategoria}

# Opening report window menus:
menuText P OprepFile "Plik" 0
menuText P OprepFileText "Zapisz do pliku tekstowego..." 9
menuText P OprepFileHtml "Zapisz do pliku HTML..." 9
menuText P OprepFileOptions "Opcje..." 0
menuText P OprepFileClose "Zamknij okno raportu" 0
menuText P OprepFavorites "Ulubione" 1
menuText P OprepFavoritesAdd "Dodaj raport..." 0
menuText P OprepFavoritesEdit "Edytuj ulubione raporty..." 0
menuText P OprepFavoritesGenerate "Generuj raporty..." 0
menuText P OprepHelp "Pomoc" 0
menuText P OprepHelpReport "Pomoc raportu debiutowego" 0
menuText P OprepHelpIndex "Indeks pomocy" 0

# Header search:
translate P HeaderSearch {Wyszukiwanie wg nagłówka}
translate P EndSideToMove {Strona na posunięciu na końcu partii}
translate P GamesWithNoECO {Partie bez kodu ECO?}
translate P GameLength {Długość partii}
translate P FindGamesWith {Znajdź partie z flagami}
translate P StdStart {Niestandardowa pozycja początkowa}
translate P Promotions {Promocje}
translate P Comments {Komentarze}
translate P Variations {Warianty}
translate P Annotations {Adnotacje}
translate P DeleteFlag {Flaga usunięcia}
translate P WhiteOpFlag {Debiut białych}
translate P BlackOpFlag {Debiut czarnych}
translate P MiddlegameFlag {Gra środkowa}
translate P EndgameFlag {Końcówka}
translate P NoveltyFlag {Nowinka}
translate P PawnFlag {Struktura pionowa}
translate P TacticsFlag {Taktyka}
translate P QsideFlag {Gra na skrzydle hetmańskim}
translate P KsideFlag {Gra na skrzydle królewskim}
translate P BrilliancyFlag {Efektowna kombinacja}
translate P BlunderFlag {Poważny błąd}
translate P UserFlag {Użytkownik}
translate P PgnContains {PGN zawiera tekst}
translate P PgnTag {Znacznik}
translate P TagContains {zawiera}
translate P Variant {Wariant}
translate P Annotator {Komentator}
translate P Cmnts {Tylko partie z komentarzami}

# Game list window:
translate P GlistNumber {Numer}
translate P GlistWhite {Białe}
translate P GlistBlack {Czarne}
translate P GlistWElo {Elo białych}
translate P GlistBElo {Elo czarnych}
translate P GlistEvent {Turniej}
translate P GlistSite {Miejsce}
translate P GlistRound {Runda}
translate P GlistDate {Data}
translate P GlistYear {Rok}
translate P GlistEDate {Data turnieju}
translate P GlistResult {Wynik}
translate P GlistLength {Długość}
translate P GlistCountry {Kraj}
translate P GlistECO {ECO}
translate P GlistOpening {Debiut}
translate P GlistEndMaterial {Materiał końcowy}
translate P GlistDeleted {Usunięta}
translate P GlistFlags {Flagi}
translate P GlistVars {Warianty}
translate P GlistComments {Komentarze}
translate P GlistAnnos {NAG}
translate P GlistStart {Start}
translate P GlistGameNumber {Nr partii}
translate P GlistAverageElo {Średnie Elo}
translate P GlistRating {Ranking}
translate P GlistFindText {Znajdź tekst}
translate P GlistMoveField {Posunięcia}
translate P GlistEditField {Konfiguruj}
translate P GlistAddField {Dodaj}
translate P GlistDeleteField {Usuń}
translate P GlistWidth {Szerokość}
translate P GlistAlign {Wyrównanie}
translate P GlistAlignL {Wyrównanie: do lewej}
translate P GlistAlignR {Wyrównanie: do prawej}
translate P GlistAlignC {Wyrównanie: do środka}
translate P GlistColor {Kolor}
translate P GlistSep {Separator}
translate P GlistCurrentSep {-- Bieżące --}
translate P GlistNewSort {Nowy}
translate P GlistAddToSort {Dodaj}

# base sorting
translate P GsortSort {Sortuj...}
translate P GsortDate {Data}
translate P GsortYear {Rok}
translate P GsortEvent {Turniej}
translate P GsortSite {Miejsce}
translate P GsortRound {Runda}
translate P GsortWhiteName {Nazwisko białych}
translate P GsortBlackName {Nazwisko czarnych}
translate P GsortECO {ECO}
translate P GsortResult {Wynik}
translate P GsortMoveCount {Liczba posunięć}
translate P GsortAverageElo {Średnie Elo}
translate P GsortCountry {Kraj}
translate P GsortDeleted {Usunięta}
translate P GsortEventDate {Data turnieju}
translate P GsortWhiteElo {Białe Elo}
translate P GsortBlackElo {Czarne Elo}
translate P GsortComments {Komentarze}
translate P GsortVariations {Warianty}
translate P GsortNAGs {NAGs}
translate P GsortAscending {Rosnąco}
translate P GsortDescending {Malejąco}
translate P GsortAdd {Dodaj}
translate P GsortStore {Zapisz}
translate P GsortLoad {Wczytaj}

# menu shown with right mouse button down on game list.
translate P GlistRemoveThisGameFromFilter {Usuń tę partię z filtra}
translate P GlistRemoveGameAndAboveFromFilter {Usuń tę partię i wszystkie powyżej z filtra}
translate P GlistRemoveGameAndBelowFromFilter {Usuń tę partię i wszystkie poniżej z filtra}
translate P GlistDeleteGame {Usuń/przywróć tę partię}
translate P GlistDeleteAllGames {Usuń wszystkie partie w filtrze}
translate P GlistUndeleteAllGames {Przywróć wszystkie partie w filtrze}
translate P GlistMergeGameInBase {Scal partię z bazą}

# Maintenance window:
translate P DatabaseName {Nazwa bazy danych:}
translate P TypeIcon {Ikona typu:}
translate P NumOfGames {Partie:}
translate P NumDeletedGames {Usunięte partie:}
translate P NumFilterGames {Partie w filtrze:}
translate P YearRange {Zakres lat:}
translate P RatingRange {Zakres rankingów:}
translate P Description {Opis}
translate P Flag {Flaga}
translate P CustomFlags {Własne flagi}
translate P DeleteCurrent {Usuń bieżącą partię}
translate P DeleteFilter {Usuń partie z filtra}
translate P DeleteAll {Usuń wszystkie partie}
translate P UndeleteCurrent {Przywróć bieżącą partię}
translate P UndeleteFilter {Przywróć partie z filtra}
translate P UndeleteAll {Przywróć wszystkie partie}
translate P DeleteTwins {Usuń duplikaty partii}
translate P MarkCurrent {Zaznacz bieżącą partię}
translate P MarkFilter {Zaznacz partie z filtra}
translate P MarkAll {Zaznacz wszystkie partie}
translate P UnmarkCurrent {Odznacz bieżącą partię}
translate P UnmarkFilter {Odznacz partie z filtra}
translate P UnmarkAll {Odznacz wszystkie partie}
translate P Spellchecking {Sprawdzanie pisowni}
translate P Players {Zawodnicy}
translate P Events {Turnieje}
translate P Sites {Miejsca}
translate P Rounds {Rundy}
translate P DatabaseOps {Operacje na bazie}
translate P ReclassifyGames {Klasyfikuj partie według ECO}
translate P CompactDatabase {Porządkuj bazę danych...}
translate P SortDatabase {Sortuj bazę danych}
translate P AddEloRatings {Dodaj rankingi Elo}
translate P AutoloadGame {Automatycznie wczytaj partię nr}
translate P StripTags {Usuń znaczniki PGN}
translate P StripTag {Usuń znacznik}
translate P Cleaner {Zestaw zadań}
translate P CleanerHelp {
Zestaw zadań pozwala wykonać od razu kilka operacji porządkowania bazy. Operacje wybrane z listy zostaną wykonane na aktualnej bazie.
Do klasyfikacji debiutowej i usuwania duplikatów partii użyte zostaną aktualne ustawienia.
}
translate P CleanerConfirm {
Po rozpoczęciu porządkowania nie będzie można go przerwać!

W dużej bazie może to potrwać długo, zależnie od wybranych funkcji i ich bieżących ustawień.

Czy na pewno chcesz rozpocząć wybrane zadania?
}
# Twinchecker
translate P TwinCheckUndelete {aby przełączyć; "u" przywraca obie)}
translate P TwinCheckprevPair {Poprzednia para}
translate P TwinChecknextPair {Następna para}
translate P TwinChecker {ScidCommunity: sprawdzanie duplikatów partii}
translate P TwinCheckTournament {Partie w turnieju:}
translate P TwinCheckNoTwin {Brak duplikatów  }
translate P TwinCheckNoTwinfound {Nie wykryto duplikatów tej partii.\nAby pokazać duplikaty w tym oknie, najpierw użyj funkcji "Usuń duplikaty partii...". }
translate P TwinCheckTag {Wspólne znaczniki...}
translate P TwinCheckFound1 {Scid znalazł $result duplikatów partii}
translate P TwinCheckFound2 { i ustawił ich flagi usunięcia}
translate P TwinCheckNoDelete {W tej bazie nie ma partii do usunięcia.}
translate P TwinCriteria1 { Twoje ustawienia wyszukiwania duplikatów mogą sprawić, że\npartie niebędące duplikatami, ale z podobnymi posunięciami, zostaną oznaczone jako duplikaty.}
translate P TwinCriteria2 {Jeśli wybierzesz "Nie" dla "te same posunięcia", zaleca się wybranie "Tak" dla ustawień kolorów, turnieju, miejsca, rundy, roku i miesiąca.\nCzy mimo to kontynuować i usunąć duplikaty? }
translate P TwinCriteria3 {Zaleca się wybranie "Tak" dla co najmniej    dwóch ustawień: "to samo miejsce", "ta sama runda" i "ten sam rok".\nCzy mimo to kontynuować i usunąć duplikaty?}
translate P TwinCriteriaConfirm {ScidCommunity: potwierdź ustawienia wyszukiwania duplikatów}
translate P TwinChangeTag "Zmień następujące znaczniki partii:\n\n"
translate P AllocRatingDescription "To polecenie użyje bieżącego pliku sprawdzania pisowni do dodania rankingów Elo do partii w tej bazie. Jeżeli zawodnik nie ma bieżącego rankingu, ale jego ranking z czasu partii jest podany w pliku sprawdzania pisowni, ten ranking zostanie dodany."
translate P RatingOverride "Nadpisz istniejące niezerowe rankingi"
translate P AddRatings "Dodaj rankingi do:"
translate P AddedRatings {Scid dodał $r rankingów Elo w $g partiach.}

#Bookmark editor
translate P NewSubmenu "Nowe podmenu"

# Comment editor:
translate P AnnotationSymbols {Symbole komentarzy:}
translate P NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate P Comment {Komentarz:}
translate P Format {Format}
translate P Bold {Pogrubienie}
translate P Italic {Kursywa}
translate P Underline {Podkreślenie}
translate P TextColor {Kolor tekstu...}
translate P CommentDefaultColor {Domyślny kolor komentarza...}
translate P CommentFont {Czcionka...}
translate P RemoveFormatting {Usuń formatowanie}
translate P Family {Nazwa }
translate P Size {Rozmiar }
translate P FontSizeWarning {Rozmiar czcionki musi być dodatnią liczbą całkowitą.}
translate P Green {Zielony}
translate P Blue {Niebieski}
translate P Red {Czerwony}
translate P Brown {Brązowy}
translate P CustomColor {Kolor niestandardowy...}
translate P InsertMark {Wstaw znacznik}
translate P InsertMarkHelp {
Wstaw/usuń znacznik: wybierz kolor, typ i pole.
Wstaw/usuń strzałkę: kliknij prawym przyciskiem dwa pola.
}

# Nag buttons in comment editor:
translate P GoodMove {Dobre posunięcie}
translate P PoorMove {Słabe posunięcie}
translate P ExcellentMove {Znakomite posunięcie}
translate P Blunder {Poważny błąd}
translate P InterestingMove {Interesujące posunięcie}
translate P DubiousMove {Wątpliwe posunięcie}
translate P WhiteDecisiveAdvantage {Białe mają decydującą przewagę}
translate P BlackDecisiveAdvantage {Czarne mają decydującą przewagę}
translate P WhiteClearAdvantage {Białe mają wyraźną przewagę}
translate P BlackClearAdvantage {Czarne mają wyraźną przewagę}
translate P WhiteSlightAdvantage {Białe mają niewielką przewagę}
translate P BlackSlightAdvantage {Czarne mają niewielką przewagę}
translate P WhiteCrushing {Białe mają miażdżącą przewagę}
translate P BlackCrushing {Czarne mają miażdżącą przewagę}
translate P Equality {Równowaga}
translate P Unclear {Niejasne}
translate P Diagram {Diagram}

# Board search:
translate P BoardSearch {Wyszukiwanie wg pozycji}
translate P FilterOperation {Operacja na bieżącym filtrze:}
translate P FilterAnd {I (ogranicz filtr)}
translate P FilterOr {LUB (dodaj do filtra)}
translate P FilterIgnore {IGNORUJ (resetuj filtr)}
translate P SearchType {Typ wyszukiwania:}
translate P SearchBoardExact {Identyczna pozycja (wszystkie figury na tych samych polach)}
translate P SearchBoardPawns {Piony (ten sam materiał, wszystkie piony na tych samych polach)}
translate P SearchBoardFiles {Kolumny (ten sam materiał, wszystkie piony na tych samych kolumnach)}
translate P SearchBoardAny {Dowolnie (ten sam materiał, piony i figury gdziekolwiek)}
translate P SearchInRefDatabase { Szukaj w bazie referencyjnej }
translate P LookInVars {Szukaj w wariantach}

# Material search:
translate P MaterialSearch {Wyszukiwanie wg materiału}
translate P Material {Materiał}
translate P Patterns {Wzorce}
translate P Zero {Brak}
translate P Any {Dowolne}
translate P CurrentBoard {Bieżąca pozycja}
translate P CommonEndings {Typowe końcówki}
translate P CommonPatterns {Typowe wzorce}
translate P MaterialDiff {Różnica materiału}
translate P squares {pola}
translate P SameColor {Ten sam kolor}
translate P OppColor {Przeciwny kolor}
translate P Either {Dowolnie}
translate P MoveNumberRange {Zakres nr posunięć}
translate P MatchForAtLeast {Dopasuj przez co najmniej}
translate P HalfMoves {półposunięć}

# Common endings in material search:
translate P EndingPawns {Końcówki pionowe}
translate P EndingRookVsPawns {Wieża przeciwko pionom}
translate P EndingRookPawnVsRook {Wieża i 1 pion przeciwko wieży}
translate P EndingRookPawnsVsRook {Wieża i piony przeciwko wieży}
translate P EndingRooks {Końcówki wieżowe}
translate P EndingRooksPassedA {Końcówki wieżowe z wolnym pionem a}
translate P EndingRooksDouble {Końcówki z dwiema wieżami}
translate P EndingBishops {Końcówki gońcowe}
translate P EndingBishopVsKnight {Końcówki goniec przeciwko skoczkowi}
translate P EndingKnights {Końcówki skoczkowe}
translate P EndingQueens {Końcówki hetmańskie}
translate P EndingQueenPawnVsQueen {Hetman i 1 pion przeciwko hetmanowi}
translate P BishopPairVsKnightPair {Para gońców przeciwko parze skoczków w grze środkowej}

# Common patterns in material search:
translate P PatternWhiteIQP {Izolowany pion hetmański białych}
translate P PatternWhiteIQPBreakE6 {Izolowany pion hetmański białych: przełom d4-d5 przeciwko e6}
translate P PatternWhiteIQPBreakC6 {Izolowany pion hetmański białych: przełom d4-d5 przeciwko c6}
translate P PatternBlackIQP {Izolowany pion hetmański czarnych}
translate P PatternWhiteBlackIQP {Izolowany pion hetmański białych przeciwko izolowanemu pionowi hetmańskiemu czarnych}
translate P PatternCoupleC3D4 {Białe izolowane piony c3+d4}
translate P PatternHangingC5D5 {Czarne wiszące piony na c5 i d5}
translate P PatternMaroczy {Centrum Maroczego (piony na c4 i e4)}
translate P PatternRookSacC3 {Ofiara wieży na c3}
translate P PatternKc1Kg8 {O-O-O przeciwko O-O (Kc1 przeciwko Kg8)}
translate P PatternKg1Kc8 {O-O przeciwko O-O-O (Kg1 przeciwko Kc8)}
translate P PatternLightFian {Fianchetta po białych polach (goniec g2 przeciwko gońcowi b7)}
translate P PatternDarkFian {Fianchetta po czarnych polach (goniec b2 przeciwko gońcowi g7)}
translate P PatternFourFian {Cztery fianchetta (gońce na b2, g2, b7, g7)}

# Game saving:
translate P Today {Dzisiaj}
translate P ClassifyGame {Klasyfikuj partię}

# Setup position:
translate P EmptyBoard {Pusta szachownica}
translate P InitialBoard {Pozycja początkowa}
translate P SideToMove {Strona na posunięciu}
translate P MoveNumber {Posunięcie nr}
translate P Castling {Roszada}
translate P EnPassantFile {Bicie w przelocie}
translate P ClearFen {Wyczyść FEN}
translate P PasteFen {Wklej FEN}

translate P SaveAndContinue {Zapisz i kontynuuj}
translate P DiscardChangesAndContinue {Odrzuć zmiany i kontynuuj}
translate P GoBack {Wróć}

# Replace move dialog:
translate P ReplaceMove {Zastąp posunięcie}
translate P AddNewVar {Dodaj nowy wariant}
translate P NewMainLine {Nowa linia główna}
translate P ReplaceMoveMessage {Posunięcie już istnieje.

Możesz je zastąpić, usuwając dalszy ciąg partii lub dodać nowy wariant.

(Można wyłączyć to ostrzeżenie, wyłączając opcję  "Zapytaj przed zastąpieniem posunięć" w menu Opcje:Posunięcia)}

# Make database read-only dialog:
translate P ReadOnlyDialog {Jeśli ustawisz tę bazę jako tylko do odczytu, żadne zmiany nie będą dozwolone.
Nie będzie można zapisywać ani zastępować partii, ani zmieniać flag usunięcia.
Wyniki sortowania i klasyfikacji ECO będą tymczasowe.

Możesz łatwo przywrócić możliwość zapisu, zamykając i ponownie otwierając bazę.

Czy na pewno chcesz ustawić tę bazę jako tylko do odczytu?}

# Clear game dialog:
translate P ClearGameDialog {Ta partia została zmieniona.

Czy na pewno chcesz kontynuować i odrzucić wprowadzone zmiany?
}

# Exit dialog:
translate P ExitDialog {Czy na pewno chcesz zakończyć Scid?}
translate P ExitUnsaved {W następujących bazach są niezapisane zmiany partii. Jeśli teraz      zakończysz program, zmiany zostaną utracone.}

# Import window:
translate P PasteCurrentGame {Wklej bieżącą partię}
translate P ImportHelp1 {Wprowadź lub wklej partię w formacie PGN w ramce powyżej.}
translate P ImportHelp2 {Wszelkie błędy podczas importowania partii zostaną tu wyświetlone.}
translate P OverwriteExistingMoves {Zastąpić istniejące posunięcia?}

# ECO Browser:
translate P ECOAllSections {wszystkie kody ECO}
translate P ECOSection {część ECO}
translate P ECOSummary {Podsumowanie dla}
translate P ECOFrequency {Częstość kodów dla}

# Opening Report:
translate P OprepReportFor {Raport dla}
translate P OprepTitle {Raport debiutowy}
translate P OprepReport {Raport}
translate P OprepGenerated {Wygenerowany przez}
translate P OprepStatsHist {Statystyki i historia}
translate P OprepStats {Statystyki}
translate P OprepStatAll {Wszystkie partie raportu}
translate P OprepStatBoth {Obie strony z rankingiem}
translate P OprepStatSince {Od}
translate P OprepOldest {Najstarsze partie}
translate P OprepNewest {Najnowsze partie}
translate P OprepPopular {Bieżąca popularność}
translate P OprepFreqAll {Częstość w całej bazie:        }
translate P OprepFreq1   {W ostatnim roku:               }
translate P OprepFreq5   {W ostatnich pięciu latach:     }
translate P OprepFreq10  {W ostatnich dziesięciu latach: }
translate P OprepEvery {raz na %u partii}
translate P OprepUp {wzrost o %u%s względem wszystkich lat}
translate P OprepDown {spadek o %u%s względem wszystkich lat}
translate P OprepSame {bez zmian względem wszystkich lat}
translate P OprepMostFrequent {Gracze najczęściej stosujący wariant}
translate P OprepMostFrequentOpponents {Przeciwnicy}
translate P OprepRatingsPerf {Rankingi i wyniki rankingowe}
translate P OprepAvgPerf {Średnie rankingi i wyniki rankingowe}
translate P OprepWRating { Ranking białych}
translate P OprepBRating {Ranking czarnych}
translate P OprepWPerf {Wynik rankingowy białych}
translate P OprepBPerf {Wynik rankingowy czarnych}
translate P OprepHighRating {Partie z najwyższym średnim rankingiem}
translate P OprepTrends {Trendy wyników}
translate P OprepResults {Długości i częstości wyników}
translate P OprepLength {Długość partii}
translate P OprepFrequency {Częstość}
translate P OprepWWins {Wygrane białych:  }
translate P OprepBWins {Wygrane czarnych: }
translate P OprepDraws {Remisy:           }
translate P OprepWholeDB {cała baza}
translate P OprepShortest {Najkrótsze wygrane}
translate P OprepMovesThemes {Posunięcia i motywy}
translate P OprepMoveOrders {Kolejności posunięć prowadzące do pozycji raportu}
translate P OprepMoveOrdersOne \
 {Do tej pozycji prowadziła tylko jedna kolejność posunięć:}
translate P OprepMoveOrdersAll \
 {Do tej pozycji prowadziło %u kolejności posunięć:}
translate P OprepMoveOrdersMany \
 {Do tej pozycji prowadziło %u kolejności posunięć. Najważniejsze %u to:}
translate P OprepMovesFrom {Posunięcia z pozycji raportu}
translate P OprepMostFrequentEcoCodes {Najczęstsze kody ECO}
translate P OprepThemes {Motywy pozycyjne}
translate P OprepThemeDescription {Częstość motywów w pierwszych %u posunięciach każdej partii}
translate P OprepThemeSameCastling {Roszada -ta sama strona}
translate P OprepThemeOppCastling {Roszada na przeciwne strony}
translate P OprepThemeNoCastling {Bez roszady}
translate P OprepThemeKPawnStorm {Atak piona na skrzydle królewskim}
translate P OprepThemeQueenswap {Wymienione hetmany}
translate P OprepThemeWIQP {Izolowany pion hetmański białych}
translate P OprepThemeBIQP {Izolowany pion hetmański czarnych}
translate P OprepThemeWP567 {Biały pion na 5./6./7. linii}
translate P OprepThemeBP234 {Czarny pion na 2./3./4. linii}
translate P OprepThemeOpenCDE {Otwarta linia c/d/e}
translate P OprepTheme1BishopPair {Tylko jedna strona ma parę gońców}
translate P OprepEndgames {Końcówki}
translate P OprepReportGames {Partie raportu}
translate P OprepAllGames    {Wszystkie partie}
translate P OprepEndClass {Materiał na końcu każdej partii}
translate P OprepTheoryTable {Tabela teorii}
translate P OprepTableComment {Wygenerowano z %u partii o najwyższym rankingu.}
translate P OprepExtraMoves {Dodatkowe posunięcia-komentarze w tabeli teorii}
translate P OprepMaxGames {Maksymalna liczba partii w tabeli teorii}
translate P OprepMergeMoves {Limit posunięć dla scalonych partii}
translate P OprepMergeUnique {Scalaj tylko unikalne partie}
translate P OprepViewHTML {Pokaż HTML}

# Player Report:
translate P PReportTitle {Raport o zawodniku}
translate P PReportColorWhite {białymi bierkami}
translate P PReportColorBlack {czarnymi bierkami}
translate P PReportMoves {po %s}
translate P PReportOpenings {Debiuty}
translate P PReportClipbase {Opróżnij schowek i skopiuj do niego pasujące partie}

# Piece Tracker window:
translate P TrackerSelectSingle {Lewy przycisk myszy wybiera tę bierkę.}
translate P TrackerSelectPair {Lewy przycisk myszy wybiera tę bierkę; prawy przycisk wybiera również jej odpowiednik.}
translate P TrackerSelectPawn {Lewy przycisk myszy wybiera tego piona; prawy przycisk wybiera wszystkie 8 pionów.}
translate P TrackerStat {Statystyka}
translate P TrackerGames {% partii z posunięciem na polu}
translate P TrackerTime {% czasu na każdym polu}
translate P TrackerMoves {Posunięcia}
translate P TrackerMovesStart {Wprowadź nr posunięcia, od którego ma się rozpocząć śledzenie.}
translate P TrackerMovesStop {Wprowadź nr posunięcia, przy którym śledzenie ma się zakończyć.}

# Game selection dialogs:
translate P SelectAllGames {Wszystkie partie w bazie}
translate P SelectFilterGames {Tylko partie w filtrze}
translate P SelectTournamentGames {Tylko partie z bieżącego turnieju}
translate P SelectOlderGames {Tylko starsze partie}

# Delete Twins window:
translate P TwinsNote {Aby dwie partie były uznane za duplikaty, muszą mieć co najmniej tych samych dwóch zawodników oraz spełniać kryteria ustawiane poniżej. Po znalezieniu pary duplikatów usuwana jest krótsza partia. Wskazówka: przed usuwaniem duplikatów najlepiej sprawdzić pisownię w bazie, ponieważ poprawia to ich wykrywanie. }
translate P TwinsCriteria {Kryteria: duplikaty partii muszą mieć...}
translate P TwinsWhich {Sprawdź które partie}
translate P TwinsColors {Te same kolory zawodników}
translate P TwinsEvent {Ten sam turniej}
translate P TwinsSite {To samo miejsce}
translate P TwinsRound {Ta sama runda}
translate P TwinsYear {Ten sam rok}
translate P TwinsMonth {Ten sam miesiąc}
translate P TwinsDay {Ten sam dzień}
translate P TwinsResult {Ten sam wynik}
translate P TwinsECO {Ten sam kod ECO}
translate P TwinsMoves {Te same posunięcia}
translate P TwinsPlayers {Porównywanie nazwisk zawodników}
translate P TwinsPlayersExact {Dokładne dopasowanie}
translate P TwinsPlayersPrefix {Tylko pierwsze 4 litery}
translate P TwinsWhen {Podczas usuwania duplikatów}
translate P TwinsSkipShort {Ignoruj wszystkie partie krótsze niż 5 posunięć}
translate P TwinsUndelete {Najpierw przywróć wszystkie partie}
translate P TwinsSetFilter {Ustaw filtr na wszystkie usunięte duplikaty}
translate P TwinsComments {Zawsze zachowuj partie z komentarzami}
translate P TwinsVars {Zawsze zachowuj partie z wariantami}
translate P TwinsDeleteWhich {Usuń partię}
translate P TwinsDeleteShorter {Krótszą partię}
translate P TwinsDeleteOlder {Partię o mniejszym numerze}
translate P TwinsDeleteNewer {Partię o większym numerze}
translate P TwinsDelete {Usuń partie}

# Name editor window:
translate P NameEditType {Typ nazwy do edycji}
translate P NameEditSelect {Partie do edycji}
translate P NameEditReplace {Zastąp}
translate P NameEditWith {z}
translate P NameEditMatches {Dopasowania: naciśnij Ctrl+1 do Ctrl+9, aby wybrać}

# Check games window:
translate P CheckGames {Sprawdź partie}
translate P CheckGamesWhich {Które partie sprawdzić}
translate P CheckAll {Wszystkie partie}
translate P CheckSelectFilterGames {Tylko partie w filtrze}

# Classify window:
translate P Classify {Klasyfikuj}
translate P ClassifyWhich {Które partie klasyfikować wg ECO}
translate P ClassifyAll {Wszystkie partie (zastąp stare kody ECO)}
translate P ClassifyYear {Wszystkie partie rozegrane w ostatnim roku}
translate P ClassifyMonth {Wszystkie partie rozegrane w ostatnim miesiącu}
translate P ClassifyNew {Tylko partie bez kodu ECO}
translate P ClassifyCodes {Kody ECO do użycia}
translate P ClassifyBasic {Tylko kody podstawowe ("B12", ...)}
translate P ClassifyExtended {Rozszerzenia Scid ("B12j", ...)}
translate P ClassifyResult {Klasyfikacja ECO zakończona: zaktualizowano $result partii.}

# Compaction:
translate P NameFile {Plik nazw}
translate P GameFile {Plik partii}
translate P Names {Nazwy}
translate P Unused {Nieużywane}
translate P SizeKb {Rozmiar (kB)}
translate P CurrentState {Bieżący stan}
translate P AfterCompaction {Po uporządkowaniu}
translate P CompactNames {Porządkuj plik nazw}
translate P CompactGames {Porządkuj plik partii}
translate P NoUnusedNames {Nie ma nieużywanych nazw, więc plik nazw jest już w pełni uporządkowany.}
translate P NoUnusedGames {Plik partii jest już w pełni uporządkowany.}
translate P GameFileCompacted {Plik partii bazy został uporządkowany.}

# Sorting:
translate P SortCriteria {Kryteria}
translate P AddCriteria {Dodaj kryterium}
translate P CommonSorts {Typowe sortowania}
translate P Sort {Sortuj}

# Exporting:
translate P AddToExistingFile {Dodaj partie do istniejącego pliku}
translate P ExportComments {Eksportuj komentarze}
translate P ExportVariations {Eksportuj warianty}
translate P IndentComments {Wcinaj komentarze}
translate P IndentVariations {Wcinaj warianty}
translate P ExportColumnStyle {Układ kolumnowy (jedno posunięcie w wierszu)}
translate P ExportSymbolStyle {Styl symboli komentarzy:}
translate P ExportStripMarks {Usuń z komentarzy kody znaczników\npól/strzałek}

# Goto game/move dialogs:
translate P LoadGameNumber {Podaj nr partii do wczytania:}
translate P GotoMoveNumber {Przejdź do posunięcia nr:}

# Copy games dialog:
translate P CopyAllGames {Kopiuj wszystkie partie do}
translate P CopyGames {Kopiuj partie}
translate P CopyConfirm {
 Czy na pewno chcesz skopiować
 [::utils::thousands $nGamesToCopy] przefiltrowanych partii
 z bazy danych "$fromName"
 do bazy danych "$targetName"?
}
translate P CopyErr {Nie można skopiować partii}
translate P CopyErrSource {źródłowa baza}
translate P CopyErrTarget {docelowa baza}
translate P CopyErrNoGames {nie ma partii w filtrze}
translate P CopyErrReadOnly {jest tylko do odczytu}
translate P CopyErrNotOpen {nie jest otwarta}

# Colors:
translate P LightSquares {Jasne pola}
translate P DarkSquares {Ciemne pola}
translate P PickColorFromScreen {Wybierz kolor z ekranu}
translate P SaveCurrentColors {Zapisz bieżące kolory}
translate P SaveCurrentColorsHint {Dodaj bieżące kolory szachownicy do listy zapisanych zestawów}
translate P RemoveSavedColor {Usuń ten zapisany zestaw kolorów}
translate P ColorPresetExists {Te kolory są już zapisane jako zestaw %d}
translate P SelectedSquares {Zaznaczone pola}
translate P SuggestedSquares {Pola sugerowanych posunięć}
translate P WhitePieces {Białe bierki}
translate P BlackPieces {Czarne bierki}
translate P WhiteBorder {Biała ramka}
translate P BlackBorder {Czarna ramka}

# Novelty window:
translate P FindNovelty {Znajdź nowinkę}
translate P Novelty {Nowinka}
translate P NoveltyInterrupt {Wyszukiwanie nowinki przerwane}
translate P NoveltyNone {Nie znaleziono nowinki w tej partii}
translate P NoveltyHelp {Scid znajdzie pierwsze posunięcie bieżącej partii prowadzące do pozycji, której nie ma w wybranej bazie ani w księdze debiutów ECO.}

# Sounds configuration:
translate P SoundsFolder {Folder plików dźwiękowych}
translate P SoundsFolderHelp {Folder powinien zawierać pliki King.wav, a.wav, 1.wav itd.}
translate P SoundsTheme {Motyw dźwiękowy}
translate P SoundsThemeDefault {Domyślny (Scid)}
translate P SoundsThemeHelp {Dźwięki ruchu/wydarzeń pochodzą z wybranego motywu. Aby dodać niestandardowy motyw, skopiuj folder z własnymi dźwiękami do katalogu motywów.}
translate P SoundsAnnounceOptions {Opcje zapowiadania posunięć}
translate P SoundsAnnounceNew {Zapowiadaj nowe posunięcia podczas ich wykonywania}
translate P SoundsMoveSoundOnly {Tylko dźwięk posunięcia (wyłącz zapowiedzi)}
translate P SoundsAnnounceForward {Zapowiadaj posunięcia przy przejściu o jedno posunięcie naprzód}
translate P SoundsAnnounceBack {Zapowiadaj przy cofaniu lub przejściu o jedno posunięcie wstecz}
translate P SoundsSoundDisabled {Scid nie znalazł pakietu audio Snack przy starcie;\ndźwięk jest wyłączony.}

# Upgrading databases:
translate P Upgrading {Aktualizowanie}
translate P ConfirmOpenNew {
To jest baza danych w starym formacie (Scid 3), której nie można otworzyć w Scid 4, ale wersja w nowym formacie (Scid 4) została już utworzona.

Czy chcesz otworzyć wersję bazy danych w nowym formacie?
}
translate P ConfirmUpgrade {
To baza w starym formacie (Scid 3). Przed użyciem w Scid 4 trzeba utworzyć wersję bazy w nowym formacie.

Aktualizacja utworzy nową wersję bazy, a następnie usunie oryginalne pliki.

Może to potrwać, ale trzeba zrobić to tylko raz. Możesz anulować, jeśli potrwa zbyt długo.

Czy chcesz teraz zaktualizować tę bazę?
}

# Recent files options:
translate P RecentFilesMenu {Liczba ostatnich plików w menu Plik}
translate P RecentFilesExtra {Liczba ostatnich plików w dodatkowym podmenu}

# My Player Names options:
translate P MyPlayerNamesDescription {Wprowadź poniżej listę preferowanych nazwisk zawodników, po jednym w wierszu. Dozwolone są symbole wieloznaczne (np. "?" dla dowolnego pojedynczego znaku, "*" dla dowolnego ciągu znaków).
Za każdym razem, gdy zostanie wczytana partia zawodnika z listy, szachownica w głównym oknie zostanie w razie potrzeby obrócona tak, aby pokazywać partię z perspektywy tego zawodnika.
}

# Computer Tournament:
translate P configComp {Konfiguruj turniej}
translate P Tournament {Turniej}
translate P Available {Dostępne}
translate P Selected {Wybrane}
translate P RoundRobin {Każdy z każdym}
translate P Gauntlet {Turniej pretendenta (Gauntlet)}
translate P CompGameNext {Następna partia:}
translate P TimeperGame {Czas na\npartię}
translate P TimeperMove {Czas na\nposunięcie}
translate P compStoreTime {Zapisuj czas: }
translate P Clock {Zegar}
translate P compConcurrent {Równoczesne partie: }
translate P compShowBoards {Pokaż szachownice}
translate P compCarousel {System karuzelowy}
translate P compSaveEval {Zapisz ocenę}
translate P compCanceledGames {Anulowane lub przerwane partie:}
translate P Replay {Odtwórz}
translate P compStart {Start}
translate P compSave {Zapisuj po każdej partii}
translate P compStop {Zatrzymaj po zakończeniu\nbieżącej partii}
translate P compRunning {Turniej w toku}
translate P Restart {Uruchom ponownie}
translate P compFinished {Turniej zakończony}
translate P compStopped {Turniej zatrzymany}
translate P compForceDraw {Wymuś remis}
translate P compForceResign {Wymuś poddanie}
translate P compAfterMove {Po posunięciu:}
translate P compNumMoves {Liczba posunięć:}
translate P compScoreLess {Ocena <:}
translate P compScoreGreater {Ocena >:}
translate P compRepeatReverse {Powtórz z odwróconymi kolorami}

#Coach
translate P showblunderexists {pokaż, że istnieje poważny błąd}
translate P showblundervalue {pokaż wartość poważnego błędu}
translate P showscore {pokaż ocenę}
translate P coachgame {partia z trenerem}
translate P white {białymi}
translate P black {czarnymi}
translate P both {obie strony}
translate P configurePlayEngine {Graj przeciwko silnikowi}
translate P UseChessClock {Użyj zegara szachowego}
translate P Play {Graj}
translate P Noblunder {Brak poważnego błędu}
translate P blunder {poważny błąd}
translate P Noinfo {-- Brak informacji --}
translate P moveblunderthreshold {posunięcie jest poważnym błędem, jeśli strata jest większa niż}
translate P limitanalysis {ogranicz czas analizy silnika}
translate P seconds {sekundy}
translate P Abort {Przerwij}
translate P Resume {Wznów}
translate P OutOfOpening {Poza teorią debiutów}
translate P NotFollowedLine {Nie podążałeś linią główną}
translate P DoYouWantContinue {Czy chcesz kontynuować?}
translate P CoachIsWatching {Trener obserwuje}
translate P Ponder {Stałe myślenie}
translate P LimitELO {Ogranicz siłę Elo}
translate P DubiousMovePlayedTakeBack {Zagrano wątpliwe posunięcie, czy chcesz je cofnąć?}
translate P WeakMovePlayedTakeBack {Zagrano słabe posunięcie, czy chcesz je cofnąć?}
translate P BadMovePlayedTakeBack {Zagrano złe posunięcie, czy chcesz je cofnąć?}
translate P Iresign {Poddaję się}
translate P ResultSaved {Wynik zapisany}
translate P yourmoveisnotgood {twoje posunięcie nie jest dobre}
translate P EndOfVar {Koniec wariantu}
translate P Openingtrainer {Trener debiutów}
translate P DisplayCM {Pokaż kandydujące posunięcia}
translate P DisplayCMValue {Pokaż wartości kandydujących posunięć}
translate P DisplayOpeningStats {Pokaż statystyki}
translate P ShowReport {Pokaż raport}
translate P NumberOfGoodMovesPlayed {liczba dobrych posunięć }
translate P NumberOfDubiousMovesPlayed {liczba wątpliwych posunięć }
translate P NumberOfMovesPlayedNotInRepertoire {liczba posunięć spoza repertuaru}
translate P NumberOfTimesPositionEncountered {liczba napotkanych pozycji}
translate P PlayerBestMove {Pozwalaj tylko na najlepsze posunięcia}
translate P OpponentBestMove {Przeciwnik gra najlepsze posunięcia}
translate P OnlyFlaggedLines {Tylko oznaczone linie}
translate P resetStats {Zresetuj statystyki}
translate P Repertoiretrainingconfiguration {Konfiguracja treningu repertuaru}
translate P Loadingrepertoire {Wczytywanie repertuaru}
translate P Movesloaded {Wczytane posunięcia}
translate P Repertoirenotfound {Nie znaleziono repertuaru}
translate P Openfirstrepertoirewithtype {Najpierw otwórz bazę repertuaru z ustawioną odpowiednią ikoną/typem}
translate P Movenotinrepertoire {Posunięcie spoza repertuaru}
translate P PositionsInRepertoire {Pozycje w repertuarze}
translate P PositionsNotPlayed {Pozycje niezagrane}
translate P PositionsPlayed {Pozycje zagrane}
translate P Success {Sukces}
translate P DubiousMoves {Wątpliwe posunięcia}
translate P OutOfRepertoire {Spoza repertuaru}
translate P ConfigureTactics {Konfiguruj taktykę}
translate P ResetScores {Resetuj wyniki}
translate P LoadingBase {Wczytywanie bazy}
translate P Tactics {Taktyka}
translate P ShowSolution {Pokaż rozwiązanie}
translate P NextExercise {Następne zadanie}
translate P PrevExercise {Poprzednie zadanie}
translate P StopTraining {Zatrzymaj trening}
translate P Next {Następne}
translate P ResettingScore {Resetowanie wyniku}
translate P LoadingGame {Wczytywanie partii}
translate P MateFound {Znaleziono mata}
translate P BestSolutionNotFound {NIE znaleziono najlepszego rozwiązania!}
translate P MateNotFound {Nie znaleziono mata}
translate P ShorterMateExists {Istnieje krótszy mat}
translate P ScorePlayed {Ocena zagranego posunięcia}
translate P Expected {oczekiwana}
translate P ChooseTrainingBase {Wybierz bazę treningową}
translate P Thinking {Myślenie}
translate P AnalyzeDone {Analiza zakończona}
translate P WinWonGame {Wygraj wygraną partię}
translate P Lines {Warianty}
translate P ConfigureUCIengine {Konfiguruj silnik UCI}
translate P SpecificOpening {Konkretny debiut}
translate P StartNewGame {Rozpocznij nową partię}
translate P Opening {Debiut}
translate P StartFromCurrentPosition {Zacznij od bieżącej pozycji}
translate P FixedDepth {Stała głębokość}
translate P Nodes {Węzły}
translate P Depth {Głębokość}
translate P Time {Czas}
translate P SecondsPerMove {Sekund na posunięcie}
translate P Engine {Silnik}
translate P TimeMode {Tryb czasu}
translate P TimeBonus {Czas + premia}
translate P TimeMin {min}
translate P TimeSec {s}
translate P AllExercisesDone {Wykonano wszystkie zadania}
translate P MoveOutOfBook {Posunięcie poza księgą}
translate P LastBookMove {Ostatnie posunięcie z księgi}
translate P AnnotateSeveralGames {Od bieżącej partii do partii:}
translate P FindOpeningErrors {Znajdź błędy debiutowe}
translate P MarkTacticalExercises {Oznacz zadania taktyczne}
translate P UseBook {Użyj księgi}
translate P MultiPV {Wiele wariantów}
translate P Hash {Pamięć hash}
translate P OwnBook {Użyj księgi silnika}
translate P BookFile {Księga debiutowa}
translate P AnnotateVariations {Komentuj warianty}
translate P AnnotateVariationsMainLineOnly {Warianty: tylko wariant główny (tryb analizy)}
translate P ShortAnnotations {Krótkie adnotacje}
translate P addAnnotatorTag {Dodaj znacznik komentatora}
translate P AddScoreToShortAnnotations {Dodaj ocenę do adnotacji}
translate P AddScoreToAllMoves {Dodaj wynik do wszystkich posunięć}
translate P Export {Eksportuj}
translate P BookPartiallyLoaded {Księga wczytana częściowo}
translate P Calvar {Obliczanie wariantów}
translate P ConfigureCalvar {Konfiguracja}
# Opening names used in tacgame.tcl
translate P Reti {Réti}
translate P English {Partia angielska}
translate P d4Nf6Miscellaneous {1.d4 Sf6 - różne}
translate P Trompowsky {Atak Trompowskiego}
translate P Budapest {Gambit budapeszteński}
translate P OldIndian {Obrona staroindyjska}
translate P BenkoGambit {Gambit Benko}
translate P ModernBenoni {Nowoczesne Benoni}
translate P DutchDefence {Obrona holenderska}
translate P Scandinavian {Obrona skandynawska}
translate P AlekhineDefence {Obrona Alechina}
translate P Pirc {Obrona Pirca}
translate P CaroKann {Obrona Caro-Kann}
translate P CaroKannAdvance {Caro-Kann, wariant zamknięty}
translate P Sicilian {Sycylijska}
translate P SicilianAlapin {Sycylijska, wariant Alapina}
translate P SicilianClosed {Sycylijska, wariant zamknięty}
translate P SicilianRauzer {Sycylijska, wariant Rauzera}
translate P SicilianDragon {Sycylijska, Smok}
translate P SicilianScheveningen {Sycylijska, Scheveningen}
translate P SicilianNajdorf {Sycylijska, Najdorf}
translate P OpenGame {Debiuty otwarte}
translate P Vienna {Partia wiedeńska}
translate P KingsGambit {Gambit królewski}
translate P RussianGame {Partia rosyjska}
translate P ItalianTwoKnights {Włoska/obrona dwóch skoczków}
translate P Spanish {Hiszpańska}
translate P SpanishExchange {Hiszpańska, wariant wymienny}
translate P SpanishOpen {Hiszpańska, wariant otwarty}
translate P SpanishClosed {Hiszpańska, wariant zamknięty}
translate P FrenchDefence {Obrona francuska}
translate P FrenchAdvance {Francuska, wariant zamknięty}
translate P FrenchTarrasch {Francuska, wariant Tarrascha}
translate P FrenchWinawer {Francuska, wariant Winawera}
translate P FrenchExchange {Francuska, wariant wymienny}
translate P QueensPawn {Debiuty pionem hetmańskim}
translate P Slav {Obrona słowiańska}
translate P QGA {Przyjęty gambit hetmański}
translate P QGD {Nieprzyjęty gambit hetmański}
translate P QGDExchange {Nieprzyjęty gambit hetmański, wariant wymienny}
translate P SemiSlav {Półsłowiańska}
translate P QGDwithBg5 {Nieprzyjęty gambit hetmański z Gg5}
translate P QGDOrthodox {Nieprzyjęty gambit hetmański, wariant ortodoksyjny}
translate P Grunfeld {Obrona Grünfelda}
translate P GrunfeldExchange {Obrona Grünfelda, wariant wymienny}
translate P GrunfeldRussian {Obrona Grünfelda, wariant rosyjski}
translate P Catalan {Katalońska}
translate P CatalanOpen {Katalońska, wariant otwarty}
translate P CatalanClosed {Katalońska, wariant zamknięty}
translate P QueensIndian {Obrona hetmańsko-indyjska}
translate P NimzoIndian {Obrona Nimzowitscha}
translate P NimzoIndianClassical {Nimzowitsch, wariant klasyczny}
translate P NimzoIndianRubinstein {Nimzowitsch, wariant Rubinsteina}
translate P KingsIndian {Obrona królewsko-indyjska}
translate P KingsIndianSamisch {Królewsko-indyjska, wariant Sämischa}
translate P KingsIndianMainLine {Królewsko-indyjska, wariant główny}

# FICS
translate P ConfigureFics {Konfiguruj FICS}
translate P FICSGuest {Zaloguj się jako gość}
translate P FICSServerPort {Port serwera}
translate P FICSServerAddress {Adres IP}
translate P FICSRefresh {Odśwież}
translate P FICSTimesealPort {Port Timeseal}
translate P FICSSilence {Filtr konsoli}
translate P FICSOffers {Propozycje}
translate P FICSConsole {Konsola}
translate P FICSGames {Partie}
translate P FICSUnobserve {Przestań obserwować partię}
translate P FICSProfile {Pokaż swoją historię i profil}
translate P FICSRelayedGames {Partie transmitowane}
translate P FICSFindOpponent {Znajdź przeciwnika}
translate P FICSTakeback {Cofnij posunięcie}
translate P FICSTakeback2 {Cofnij 2 posunięcia}
translate P FICSInitTime {Czas początkowy (min)}
translate P FICSIncrement {Doliczany czas (s)}
translate P FICSRatedGame {Partia rankingowa}
translate P FICSAutoColour {automatycznie}
translate P FICSManualConfirm {potwierdź ręcznie}
translate P FICSFilterFormula {Filtruj wg formuły}
translate P FICSIssueSeek {Wystaw ofertę gry}
translate P FICSChallenge {Wyzwanie}
translate P FICSAccept {Czy akceptujesz?}
translate P FICSDecline {odrzuć}
translate P FICSColour {Kolor}
translate P FICSSend {wyślij}
translate P FICSConnect {Połącz}
translate P FICSdefaultuservars {Użyj domyślnych zmiennych}
translate P FICSObserveconfirm {Czy chcesz obserwować partię?}
translate P FICSpremove {Włącz premove (posunięcie wyprzedzające)}
translate P FICSObserve {Obserwuj}
translate P FICSRatedGames {Partie rankingowe}
translate P FICSUnratedGames {Partie bez rankingu}
translate P FICSRated {Rankingowa}
translate P FICSUnrated {Bez rankingu}
translate P FICSRegisteredPlayer {Tylko zarejestrowany zawodnik}
translate P FICSFreePlayer {Tylko niezajerestrowany zawodnik}
translate P FICSNetError {Błąd sieci\nNie można połączyć się z }
translate P OptionsFICS {FICS}
translate P FICSTerminalColor {Kolor terminala}
translate P FICSTextColor {Kolor tekstu}

# Game review
translate P GameReview {Przegląd partii}
translate P GameReviewTimeExtended {Czas przedłużony}
translate P GameReviewMargin {Margines błędu}
translate P GameReviewAutoContinue {Kontynuuj automatycznie, gdy posunięcie jest poprawne}
translate P GameReviewReCalculate {Użyj przedłużonego czasu}
translate P GameReviewAnalyzingMovePlayedDuringTheGame {Analizowanie posunięcia zagranego w partii}
translate P GameReviewAnalyzingThePosition {Analizowanie pozycji}
translate P GameReviewEnterYourMove {Wprowadź swoje posunięcie}
translate P GameReviewCheckingYourMove {Sprawdzanie twojego posunięcia}
translate P GameReviewYourMoveWasAnalyzed {Twoje posunięcie zostało przeanalizowane}
translate P GameReviewYouPlayedSameMove {Zagrałeś to samo posunięcie co w partii}
translate P GameReviewScoreOfYourMove {Ocena twojego posunięcia}
translate P GameReviewGameMoveScore {Ocena posunięcia z partii}
translate P GameReviewEngineScore {Ocena silnika}
translate P GameReviewYouPlayedLikeTheEngine {Zagrałeś tak dobrze jak silnik}
translate P GameReviewNotEngineMoveButGoodMove {To nie posunięcie silnika, ale również dobre}
translate P GameReviewMoveNotGood {To posunięcie nie jest dobre, ocena wynosi}
translate P GameReviewMovesPlayedLike {Posunięcia zagrane jak}
translate P GameReviewMovesPlayedEngine {Posunięcia zagrane jak silnik}

# Correspondence Chess Dialogs:
translate P CCDlgCGeneraloptions {Opcje ogólne}
translate P CCDlgLoginName  {Login:}
translate P CCDlgPassword   {Hasło:}
translate P CCDlgShowPassword {Pokaż hasło}

# Connect Hardware dialogs
translate P ExtHWConfigConnection {Konfiguruj urządzenie zewnętrzne}
translate P ExtHWPort {Port}
translate P ExtHWEngineCmd {Polecenie silnika}
translate P ExtHWEngineParam {Parametr silnika}
translate P ExtHWShowButton {Pokaż przycisk}
translate P ExtHWHardware {Urządzenie}
translate P ExtHWNovag {Novag Citrine}
translate P ExtHWInputEngine {Silnik wejściowy}
translate P ExtHWNoBoard {Brak szachownicy}
translate P NovagReferee {Sędzia}

# Input Engine dialogs
translate P IEConsole {Konsola silnika wejściowego}
translate P IESending {Posunięcia wysłane dla}
translate P IESynchronise {Synchronizuj}
translate P IERotate {Obróć}
translate P IEUnableToStart {Nie można uruchomić silnika wejściowego:}

# Calculation of Variations
translate P DoneWithPosition {Koniec pracy z pozycją}

translate P Board {Szachownica}
translate P showGameInfo {Pokaż informacje o partii}
translate P autoResizeBoard {Automatyczna zmiana rozmiaru szachownicy}
translate P DockTop {Przenieś na górę}
translate P DockBottom {Przenieś na dół}
translate P DockLeft {Przenieś w lewo}
translate P DockRight {Przenieś w prawo}
translate P Undock {Oddokuj}
translate P Dock {Dokuj}

# Switcher window
translate P AboutDatabase {O tej bazie danych}
translate P ChangeIcon {Wybierz ikonę bazy danych...}
translate P NewGameListWindow {Nowe okno listy partii}
translate P LoadatStartup {Wczytaj przy starcie}

# Gamelist window
translate P ShowHideDB {Pokaż/ukryj bazy danych}
translate P ChangeFilter {Zmień filtr}
translate P ChangeLayout {Wczytaj/zapisz/zmień kryteria sortowania i układ kolumn}
translate P ShowHideStatistic {Pokaż/ukryj statystyki}
translate P BoardFilter {Pokaż tylko partie pasujące do bieżącej pozycji}
translate P CopyGameTo {Kopiuj partię do}
translate P FindBar {Pasek wyszukiwania}
translate P FindCurrentGame {Znajdź bieżącą partię}
translate P DeleteGame {Usuń partię}
translate P UndeleteGame {Odznacz usunięcie partii}
translate P ResetSort {Zresetuj sortowanie}
translate P LayoutExists {Układ '%s' już istnieje.}
translate P ConfirmDeleteLayout {Czy na pewno chcesz usunąć układ '%s'?}
translate P ConfirmStripGames {Usunąć komentarze z %d wybranych partii?}

translate P ConvertNullMove {Zamień posunięcia zerowe na komentarze}
translate P SetupBoard {Ustaw szachownicę}
translate P Rotate {Obróć}
translate P SwitchColors {Zamień kolory}
translate P FlipBoard {Odwróć szachownicę}
translate P Board3D {Szachownica 3D}
translate P Board3DReset {Resetuj}
translate P Board3DResetTip {Przywróć domyślny widok kamery}
translate P Board3DZoomIn {Powiększ}
translate P Board3DZoomOut {Pomniejsz}
translate P Board3DDragToRotate {Przeciągnij, aby obrócić}
translate P Board3DScrollToZoom {Przewiń, aby powiększyć}
translate P ImportPGN {Importuj partię PGN}
translate P ImportingFiles {Importowanie plików PGN do}
translate P ImportingFrom {Importowanie z}
translate P ImportingIn {Importuj partie do}
translate P UseLastTag {Użyj znaczników\nostatniej partii}
translate P Random {Losowo}
translate P BackToMainline {Wróć do linii głównej}
translate P LeaveVariant {Opuść wariant}
translate P Autoplay {Autoodtwarzanie}
translate P ShowHideCoords {Pokaż/ukryj współrzędne}
translate P ShowHideEvalBar {Pokaż/ukryj pasek oceny}
translate P ShowHideMaterial {Pokaż/ukryj materiał}
translate P SelectMarker {Wybierz znacznik}
translate P FullScreen {Pełny ekran}
translate P FilterStatistic {Statystyki filtra}
translate P MakeCorrections {Wprowadź poprawki}
translate P Surnames {Nazwiska}
translate P Ambiguous {Niejednoznaczne}

#Preferences Dialog
translate P OptionsToolbar "Pasek narzędzi"
translate P OptionsBoard "Szachownica"
translate P OptionsBoardSize "Rozmiar szachownicy"
translate P OptionsBoardPieces "Styl bierek"
translate P OptionsInternationalization "Ustawienia językowe"
translate P OptionsTablebaseDir "Wybierz do 4 folderów tablic końcówek:"

# Evaluation bar
translate P BestMoveArrow "Strzałka najlepszego posunięcia"
translate P NewLocalEngine "+ Nowy silnik..."

# Batch Annotate
translate P BatchAnnotate {Adnotacja zbiorcza}
translate P BatchEngineSelection {Wybór silnika}
translate P BatchChessEngine {Silnik szachowy:}
translate P BatchNumberOfInstances {Liczba procesów:}
translate P BatchGameReview {Przegląd partii}
translate P BatchTimePerMove {Czas na posunięcie (s):}
translate P BatchAnnotateBlunders {Komentuj tylko poważne błędy}
translate P BatchBlunderThreshold {Próg poważnego błędu:}
translate P BatchVariationLength {Długość wariantu (posunięcia):}
translate P BatchOpeningBook {Księga debiutowa}
translate P BatchUseBook {Użyj księgi}
translate P BatchAnnotateVariations {Komentuj warianty}
translate P BatchShortAnnotations {Krótkie adnotacje}
translate P BatchAddScoreToShort {Dodaj ocenę do krótkich adnotacji}
translate P BatchClearOld {Wyczyść stare komentarze i warianty}
translate P BatchInitializingEngines {Inicjowanie silników...}
translate P BatchAnalyzingGames {Analizowanie partii...}
translate P BatchProgress {Postęp adnotacji zbiorczej}
translate P BatchComplete {Adnotacja zbiorcza zakończona!}
translate P BatchCancelled {Adnotacja zbiorcza anulowana}
translate P BatchStart {Start}
translate P BatchCancel {Anuluj}
translate P BatchCompleted {zakończono}
translate P BatchGames {partii}
translate P BatchProcessed {przetworzono}
translate P BatchUnscoredPlies {półposunięcia bez oceny: %s}
translate P TablebaseWindow {Okno tablic końcówek}
translate P TBWinMoves {--- Posunięcia wygrywające ---}
translate P TBDrawMoves {--- Posunięcia remisujące ---}
translate P TBLossMoves {--- Posunięcia przegrywające ---}
translate P TBNoMoves {Nie znaleziono legalnych posunięć.}
translate P TBTooMany {Za dużo bierek. Tablice końcówek Lichess obsługują do 7 bierek.}
translate P TBQuerying {Wysyłanie zapytania do API Lichess...}
translate P TBError {Błąd uruchamiania curl do zapytania Lichess.}
translate P TBQueryError {Nieprawidłowa odpowiedź API w tablicy końcówek.}
translate P TBNotFound {Nie znaleziono pozycji w tablicy końcówek albo wystąpił błąd API.}
translate P TBCategory {Kategoria pozycji:}
translate P TBTrainingHidden {(Tryb treningu; wyniki są ukryte)}

# ICCF (International Correspondence Chess Federation)
menuText P ToolsTrainICCF "Graj na ICCF" 0 {Zagraj w ICCF}
translate P ICCFTitle {Graj na ICCF}
translate P ICCFLogin {Nazwa użytkownika}
translate P ICCFPassword {Hasło}
translate P ICCFConnect {Połącz}
translate P ICCFClose {Zamknij}
translate P ICCFUpdateGames {Aktualizuj partie}
translate P ICCFSendMoves {Wyślij posunięcia}
translate P ICCFYourMessage {Twoja wiadomość}
translate P ICCFGameID {Partia}
translate P ICCFOpponent {Przeciwnik}
translate P ICCFEvent {Turniej}
translate P ICCFLastMove {Ostatnie posunięcie}
translate P ICCFSent {Wysłano}
translate P ICCFYourMove {Twoje posunięcie}
translate P ICCFOfferDraw {Zaproponuj remis}
translate P ICCFResign {Poddaj partię}
translate P ICCFWaiting {Oczekiwanie}
translate P ICCFYourTurn {Twoja kolej}
translate P ICCFCredentialsNeeded {Wprowadź nazwę użytkownika i hasło ICCF.}
translate P ICCFUpdating {Pobieranie partii z serwera ICCF...}
translate P ICCFGamesUpdated {Partie: %s dodano, %s posunięć zaktualizowano, %s aktualne}
translate P ICCFSendingMoves {Wysyłanie posunięć do serwera ICCF...}
translate P ICCFMovesSent {Wysłano posunięcia: %s pomyślnie, %s nie powiodło się}
translate P ICCFNoGamesFound {Nie znaleziono partii.}
translate P ICCFFilterError {Błąd filtra.}
translate P ICCFConnectionFailed {Nie udało się połączyć z serwerem ICCF. Sprawdź połączenie sieciowe.}
translate P ICCFAuthFailed {Uwierzytelnienie nie powiodło się. Sprawdź nazwę użytkownika i hasło.}
translate P ICCFNeedUpdate {Najpierw naciśnij „Aktualizuj partie”, aby pobrać aktualne partie z serwera.}
translate P ICCFNoDatabase {Żadna baza danych nie jest obecnie otwarta. Najpierw otwórz bazę danych.}
translate P ICCFMyTime {Mój zegar}
translate P ICCFOppTime {Zegar przeciwnika}
translate P ICCFDrawOffered {Zaproponowano remis}
# LSS (Lechenicher SchachServer)
menuText P ToolsTrainLSS "Graj na LSS" 0 {Graj na Lechenicher SchachServer}
translate P LSSTitle {Graj na LSS - Lechenicher SchachServer}
translate P LSSConfigure {Konfiguruj LSS}
translate P LSSServer {Serwer LSS}
translate P LSSLogin {Nazwa użytkownika}
translate P LSSPassword {Hasło}
translate P LSSConnect {Połącz}
translate P LSSClose {Zamknij}
translate P LSSUpdateGames {Aktualizuj partie}
translate P LSSSendMoves {Wyślij posunięcia}
translate P LSSGamesList {Lista partii}
translate P LSSOpponentMessage {Wiadomość przeciwnika}
translate P LSSYourMessage {Twoja wiadomość}
translate P LSSGameID {Partia}
translate P LSSOpponent {Przeciwnik}
translate P LSSTime {Czas}
translate P LSSWhiteElo {Elo białych}
translate P LSSBlackElo {Elo czarnych}
translate P LSSEvent {Turniej}
translate P LSSLastMove {Ostatnie posunięcie}
translate P LSSSent {Wysłano}
translate P LSSYourMove {Twoje posunięcie}
translate P LSSOfferDraw {Zaproponuj remis}
translate P LSSResign {Poddaj partię}
translate P LSSWaiting {Oczekiwanie}
translate P LSSYourTurn {Twoja kolej}
translate P LSSCredentialsNeeded {Wprowadź nazwę użytkownika i hasło LSS.}
translate P LSSUpdating {Pobieranie partii z serwera LSS...}
translate P LSSGamesUpdated {Partie: %s dodano, %s posunięć zaktualizowano, %s aktualne}
translate P LSSSendingMoves {Wysyłanie posunięć do serwera LSS...}
translate P LSSMovesSent {Wysłano posunięcia: %s pomyślnie, %s nie powiodło się}
translate P LSSNoGamesFound {Nie znaleziono partii.}
translate P LSSFilterError {Błąd filtra.}
translate P LSSConnectionFailed {Nie udało się połączyć z serwerem LSS. Sprawdź połączenie sieciowe.}
translate P LSSAuthFailed {Uwierzytelnienie nie powiodło się. Sprawdź nazwę użytkownika i hasło.}
translate P LSSNeedUpdate {Najpierw naciśnij „Aktualizuj partie”, aby pobrać aktualne partie z serwera.}
translate P LSSNoDatabase {Żadna baza danych nie jest obecnie otwarta. Najpierw otwórz bazę danych.}
translate P LSSGameNumber {LSS}
translate P LSSMyTime {Mój zegar}
translate P LSSOppTime {Zegar przeciwnika}
translate P LSSDrawOffered {Zaproponowano remis}

# RTF Export and Import
translate P RtfExportTitle {Eksportuj do pliku RTF}
translate P RtfExportError {Błąd podczas eksportu do RTF}
translate P RtfImportTitle {Importuj plik RTF}
translate P RtfImportError {Błąd podczas importu pliku RTF}
translate P RtfNotScidFile {Ten plik nie został wyeksportowany przez ScidCommunity z zachowaniem formatowania komentarzy lub jest uszkodzony.}
translate P RtfImportSuccess {Partia została pomyślnie zaimportowana do bazy schowka.}
translate P RtfImportSuccessMulti {%d partii zostało pomyślnie zaimportowanych do bazy schowka.}
}
# end of english.tcl

# Review progress pane (#422 item 3).
translate P ReviewProgressTitle {Przejrzyj postęp}
translate P ReviewProgressIdle {Nie trwa żadna recenzja}
translate P ReviewProgressGameOf {gra %s z %s}
translate P ReviewProgressEngineWindow {Szyby silnika %s}
translate P ReviewProgressAnalysisPane {Panele analityczne %s}
translate P ReviewProgressRapid {Szybka adnotacja}
translate P FinishGameGameChanged {gra uległa zmianie, gdy gra Finish Game była uruchomiona; nic nie zostało napisane}
translate P FinishGameAtEnd {Zakończenie Gra rozpoczyna się od końca głównej linii; najpierw dojdź do końca gry}


############################################################
#
# Polish tip of the day
# Aktualizacja tip of the day ScidCommunity v.5.1.4.48  by Szustan 

set tips(P) {
  {
    ScidCommunity posiada ponad 40 <a Index>stron pomocy</a>, a w większości okien
    naciśnięcie klawisza <b>F1</b> wyświetli stronę pomocy dotyczącą
    danego okna.
  }
  {
  Niektóre okna ScidCommunity (np. okno <b>Informacja o partii</b>, <a Switcher>Przełącznik baz danych</a> itp. 
    ) mają menu kontekstowe prawego przycisku myszy. Wypróbuj
    prawy przycisk myszy w każdym oknie, aby sprawdzić, czy jest dostępne
    i jakie funkcje oferuje.
  }
  {
    ScidCommunity oferuje kilka sposobów wprowadzania posunięć szachowych, pozwalając
    wybrać ten, który najbardziej odpowiada. Możesz używać myszy
    (z podpowiedziami posunięć lub bez) albo klawiatury
    (z uzupełnianiem posunięć lub bez). Więcej szczegółów znajdziesz na stronie
    pomocy <a Moves>Wprowadzanie posunięć szachowych</a>.
  }
  {
    Jeśli często otwierasz te same bazy danych, dodaj dla każdej z nich
    <a Bookmarks>Zakładkę</a> — dzięki temu będziesz mógł
    otwierać je szybciej z menu zakładek.
  }
  {
    Możesz śledzić najważniejsze turnieje szachowe na żywo, korzystając z funkcji <b>Otwórz turnieje  Lichess</b> w menu <b>Plik</b>. ScidCommunity będzie automatycznie monitorować i aktualizować trwające partie na żywo.
  }
  {
    Wszystkie posunięcia bieżącej partii (wraz z wariantami i komentarzami) możesz
    przeglądać w <a PGN>Oknie PGN</a>.
    W oknie PGN możesz przejść do dowolnego posunięcia klikając na nie
    lewym przyciskiem myszy, lub użyć środkowego bądź prawego przycisku myszy,
    aby zobaczyć podgląd danej pozycji.
  }
  {
    Możesz kopiować partie z jednej bazy danych do drugiej metodą przeciągnij i upuść
    lewym przyciskiem myszy w oknie <a Switcher>Przełącznik baz danych</a>.
  }
  {
    ScidCommunity obsługuje pliki PGN, nawet skompresowane programem Gzip
    (z rozszerzeniem .gz). Pliki PGN otwierane są tylko do odczytu, więc
    jeśli chcesz edytować plik PGN w ScidCommunity, utwórz nową bazę danych
    i skopiuj do niej partie z pliku PGN za pomocą
    <a Switcher>Przełącznika baz danych</a>.
  }
  {
    Okno <a Tree>Drzewo wariantów</a> pokazuje wszystkie posunięcia wykonane z bieżącej pozycji,
    ale jeśli chcesz zobaczyć wszystkie kolejności posunięć, którymi osiągnięto tę pozycję, 
    możesz je znaleźć,  generując
    <a Reports Opening>Raport debiutowy</a>.
  }
  {
    Aby szybko zaimportować własne partie z serwisów internetowych, użyj funkcji <b>Importuj moje partie z Lichess</b> albo <b>Importuj moje partie z chess.com</b> w menu <b>Plik</b>. Wystarczy podać nazwę użytkownika i datę początkową, aby pobrać partie wraz z pełnymi metadanymi.
  }
  {
    W oknie <a GameList>Lista partii</a> naciśnij lewy lub prawy przycisk myszy
    na nagłówku każdej kolumny, aby dostosować jej szerokość.
  }
  {
    W oknie <a PInfo>Informacja o zawodniku</a> (otwieranym przez kliknięcie na
    nazwisko zawodnika w obszarze <b>Informacja o partii </b> pod szachownicą głównego okna)
    możesz łatwo ustawić <a Searches Filter>Filtr</a>, aby wyświetlić wszystkie partie
    danego zawodnika z określonym wynikiem — wystarczy kliknąć na wartość wyświetloną
    <red>czerwonym tekstem</red>.
  }
  {
    Podczas analizy debiutu warto wykonać <a Searches Board>Wyszukiwanie
    wg pozycji </a>, korzystając z opcji <b>Piony</b> lub <b>Kolumny</b> 
    dla ważnej pozycji debiutowej. Pozwala to znaleźć inne debiuty
    prowadzące do tej samej struktury pionowej.
  }
  {
    W oknie <b>Informacja o partii </b> (pod szachownicą) możesz kliknąć prawym
    przyciskiem myszy, aby wyświetlić menu dostosowywania. Na przykład możesz
    ukryć w ScidCommunity następne posunięcie, co jest przydatne podczas treningu polegającego
    na odgadywaniu posunięć w trakcie przeglądania partii.
  }
  {
    Jeśli często wykonujesz różne zadania związane z <a Maintenance>Obsługa</a>
    dużej bazy danych, możesz przeprowadzić kilka z nich jednocześnie za pomocą
    <a Maintenance Cleaner>Zestaw zadań</a> w oknie <b> Obsługa </b>
  }
  {
    <a PGN>Okno PGN</a> zawiera przyciski szybkiego dostępu umożliwiające przesłanie bieżącej partii do serwisu <b>Lichess.org</b> lub <b>Chess.com</b>. Pozwala to natychmiast skorzystać z ich zaawansowanej analizy silnikiem w chmurze oraz funkcji udostępniania.
  }
  {
    Jeśli posiadasz dużą bazę danych, w której większość partii ma podaną datę turnieju
    i chcesz ułożyć partie w kolejności chronologicznej, rozważ <a Sorting>Sortowanie</a>
    według daty turnieju, a następnie nazwy turnieju — zamiast według daty partii i nazwy
    turnieju. Pozwoli to grupować razem partie z tego samego turnieju, rozgrywanego
    w różnych dniach (pod warunkiem, że mają tę samą datę turnieju).
  }
  {
    Przed <a Maintenance Twins>Usuwaniem duplikatów partii</a> warto
    <a Maintenance Spellcheck>Sprawdzić pisownię nazw</a> w bazie danych, ponieważ
    pozwoli to ScidCommunity wykryć więcej duplikatów i oznaczyć je do usunięcia.
  }
  {
    <a Flags>Flagi</a> są przydatne do oznaczania partii w bazie danych cechami,
    których możesz później szukać — np. struktura pionowa, taktyka itp.
    Możesz przeszukiwać bazę wg flag za pomocą <a Searches 
    Header>Wyszukiwania nagłówków</a>.
  }
  {
    Aby znaleźć najważniejsze partie (z wysoko ocenianymi przeciwnikami)
    osiągające daną pozycję, otwórz okno <a Tree>Drzewo wariantów</a>
    i stamtąd otwórz listę najlepszych partii. Możesz nawet ograniczyć
    listę najlepszych partii do partii z określonym wynikiem.
  }
  {
    Użyj przycisku <b>chessdb Engine Tree</b> w <a PGN>Okno PGN</a>, aby skorzystać z bazy danych  <b>ChessDB.cn</b>. Zawiera ona miliardy przeanalizowanych pozycji i ocen komputerowych dla niemal każdego debiutu.
  }
  {
    Świetnym sposobem na naukę debiutu z wykorzystaniem dużej bazy danych jest
    włączenie trybu treningowego w oknie <a Tree>Drzewo wariantów</a> i rozgrywanie partii na podstawie bazy,
    aby sprawdzić, które warianty występują najczęściej.
  }
  {
    Jeśli masz otwarte dwie bazy danych i chcesz przeglądać statystyki
    <a Tree>Drzewa wariantów</a> pierwszej bazy, analizując jednocześnie
    partie z drugiej, naciśnij przycisk <b>Zablokuj</b> w oknie
    <b>Drzewo wariantów </b>, aby zablokować je na  pierwszej bazie,
    a następnie przełącz się na drugą bazę.
  }
  {
    <a Tmt>Wyszukiwarka turniejów</a> przydaje się nie tylko do znajdowania
    konkretnego turnieju, ale też do sprawdzenia, w jakich turniejach
    ostatnio brał udział dany zawodnik lub do przeglądania najważniejszych
    turniejów rozegranych w danym kraju.
  }
  {
    W oknie wyszukiwania <a Searches Material>Materiał/wzorzec</a> zdefiniowanych
    jest wiele typowych wzorców, które mogą być przydatne podczas nauki
    debiutów lub gry środkowej.
  }
  {
    Podczas wyszukiwania konkretnej pozycji w oknie
    <a Searches Material>Materiał/wzorzec</a> często warto ograniczyć
    wyszukiwanie do partii, w których dana sytuacja utrzymywała się przez
    co najmniej kilka półposunięć — pozwala to wyeliminować partie, w których
    szukana sytuacja wystąpiła tylko chwilowo.
  }
  {
    Jeśli osiągniesz końcówkę z 7 lub mniej figurami, kliknij przycisk <b>Table Base</b> w <a PGN>Okno PGN</a>, aby uzyskać perfekcyjną analizę z baz tabel końcowych Lichess.
  }
  {
    Jeśli posiadasz ważną bazę danych, której nie chcesz przypadkowo zmienić,
    wybierz <b>Tylko do odczytu...</b> z menu <b>Plik</b> po jej otwarciu
    lub zmień uprawnienia pliku na tylko do odczytu.
  }
  {
    Jeśli używasz programu XBoard lub WinBoard (lub innego programu szachowego,
    który potrafi skopiować pozycję szachową w notacji FEN do schowka)
    i chcesz przenieść bieżącą pozycję do ScidCommunity, najszybszym i
    najwygodniejszym  sposobem jest wybranie <b>Kopiuj pozycję</b> z menu
    Plik w XBoard/WinBoard (lub innym programie) , a następnie <b>Wklej pozycję jako FEN</b> z menu
    <b>Edycja</b> w ScidCommunity.
  }
  {
    W <a Searches Header>Wyszukiwaniu wg nagłówka</a> nazwy zawodników, turniejów,
    miejsc i rund są wyszukiwane bez rozróżniania wielkości liter i mogą pasować
    w dowolnym miejscu nazwy. Możesz wybrać wyszukiwanie z użyciem symboli wieloznacznych
    z rozróżnianiem wielkości liter (gdzie "?" = dowolny pojedynczy znak, a "*" = zero lub
    więcej znaków)l wpisując tekst wyszukiwania "w cudzysłowie". Na przykład wpisz "*BEL"
    (wraz ze znakami cudzysłowu) w polu miejsca, aby znaleźć wszystkie partie
    rozegrane w Belgii, ale nie w Belgradzie.
  }
  {
    Jeśli chcesz poprawić posunięcie w partii bez utraty kolejnych posunięć,
    otwórz okno <b>Wklej tekst ze schowka...</b> w menu <b>Edycja</b>, naciśnij przycisk
    <b>Wklej bieżącą partię</b>, teraz popraw błędne posunięcie, a następnie
    naciśnij <a Import>Importuj</a>.
  }
  {
    Jeśli masz załadowany plik klasyfikacji ECO, możesz przejść do
    najgłębiej sklasyfikowanej pozycji w bieżącej partii za pomocą
    opcji <b>Rozpoznaj debiut</b> w menu <b>Partia</b>
    (skrót: Ctrl+Shift+D).
  }
  {
    Bądź na bieżąco z najnowszymi partiami z całego świata dzięki funkcji <b>Pobierz partie TWIC</b> w menu <b>Narzędzia</b>. Automatycznie pobiera i otwiera najnowszy tygodniowy plik PGN z serwisu <b>The Week In Chess</b>.
  }
  {
    Jeśli przed otwarciem pliku chcesz sprawdzić jego rozmiar lub datę ostatniej
    modyfikacji, użyj <a Finder>Wyszukiwarka plików</a>, aby go otworzyć.
  }
  {
    <a Reports Opening>Raport debiutowy</a> jest doskonałym narzędziem do pogłębionej
    nauki danej pozycji. Możesz zobaczyć, jak dobrze jest ona oceniana, czy
    prowadzi do częstych krótkich remisów oraz jakie są typowe motywy pozycyjne.
  }
  {
    Najczęstsze symbole adnotacji (!, !?, +=, itp.) możesz dodać do
    bieżącego posunięcia lub pozycji za pomocą skrótów klawiszowych, bez konieczności
    korzystania z <a Comment>Edytora komentarzy</a> — na przykład wpisz "!", a następnie
    naciśnij klawisz Enter, aby dodać symbol adnotacji "!". Szczegóły znajdziesz na stronie
    pomocy <a Moves>Wprowadzanie posunięć szachowych</a>.
  }
  {
    Jeśli przeglądasz debiuty w bazie danych za pomocą <a Tree>Drzewo wariantów</a>,
    możesz uzyskać przydatny przegląd ostatnich wyników bieżącego debiutu
    oraz statystyki wśród wysoko ocenianych zawodników, otwierając
    <b>Okno statystyk </b> (skrót: Ctrl+I).
  }
  {
    Po wykonaniu <a Searches>Wyszukiwania</a> możesz łatwo przeglądać wszystkie
    pasujące partie przytrzymując <b>Ctrl</b> i naciskając klawisz strzałki
    <b>W górę</b> lub <b>W dół</b>, aby załadować poprzednią lub następną
    partię z <a Searches Filter>filtra</a>.
  }
  {
    Okna mogą być zadokowane przez zaznaczenie odpowiedniej opcji w menu <b>Opcje</b>.
    Zakładki można przeciągać i upuszczać między panelami oraz układać
    klikając prawym przyciskiem myszy na widżecie zakładek.
  }
}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate P NagLimitReached {This move already carries the maximum number of annotation symbols}
