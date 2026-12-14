### helpPL.tcl: polskie (P) strony pomocy dla scidCommunity v5.1.4.90 by Szustan
### Ten plik używa kodowania UTF-8.
### Ładowany na żądanie przez setLanguage, gdy użytkownik wybierze język Polski.
### Wpisy używają kluczy z prefiksem językowym helpText(P,...) / helpTitle(P,...),
### dzięki czemu przeglądarka pomocy (htext.tcl) wyświetla je po polsku,a dla tematów, które nie zostały
### przetłumaczone, korzysta z angielskich stron.
#################################################

set helpTitle(P,Contents) "Spis treści"
set helpText(P,Contents) {<h1>Zawartość pomocy scidCommunity</h1>
  
  <h4>Rozpoczęcie pracy i pomoc ogólna</h4>
  <ul>
  <li><a Guide><b>Skrócony przewodnik</b> po scidCommunity</a> <red>(Przeczytaj to najpierw!)</red></li>
  <li><a Hints><b>Wskazówki</b>, jak lepiej wykorzystać scidCommunity</a></li>
  <li><a MainWindow><b>Główne okno</b> scidCommunity</a></li>
  <li><a Menus><b>Menu</b> scidCommunity</a></li>
  <li><a Moves>Wprowadzanie <b>posunięć szachowych</b></a></li>
  <li><a Searches><b>Wyszukiwanie</b> w scidCommunity</a></li>
  <li><a CQL><b>CQL-Język zapytań szachowych </b></a></li>
  <li><a Clipbase>Korzystanie z bazy danych <b>Clipbase-schowek</b></a></li>
  <li><a Annotating><b>Komentowanie partii</b></a> (własne komentarze)</li>
  </ul>
  
  <h4>Inne okna scidCommunity</h4>
  <ul>
  <li><a Engine><b>Okna silnika</b></a></li>
  <li><a Book><b>Okno książki debiutowej</b></a></li>
  <li><a Comment><b>Okno edytora komentarzy</b></a></li>
  <li><a Crosstable><b>Okno tabeli turniejowej</b></a></li>
  <li><a Switcher><b>Okno przełącznika baz danych</b></a></li>
  <li><a Finder><b>Okno wyszukiwarki plików</b></a></li>
  <li><a GameList><b>Okno listy partii</b></a></li>
  <li><a Import><b>Okno importu partii</b></a></li>
  <li><a OpeningTrainer><b>Okno trenera debiutów</b></a></li>
  <li><a Reports><b>Raporty</b></a></li>
  <li><a PGN><b>Okno PGN</b> (tekst partii)</a></li>
  <li><a PTracker><b>Śledzenie bierek</b></a></li>
  <li><a PList><b>Okno wyszukiwarki graczy</b></a></li>
  <li><a PInfo><b>Okno informacji o graczu</b></a></li>
  <li><a PlayVsEngine><b>Gra z silnikiem</b></a></li>
  <li><a Presentation>Okno <b>szachownicy prezentacyjnej</b></a></li>
  <li><a Tmt><b>Okno wyszukiwarki turniejów</b></a></li>
  <li><a Tree><b>Okno drzewa wariantów</b></a></li>
  <li><a Graphs><b>Okna wykresów</b></a></li>
  </ul>
  
  <h4>Inne narzędzia i informacje</h4>
  <ul>
  <li><a Bookmarks><b>Zakładki</b></a></li>
  <li><a Ctg2Obr>Konwersja książki CTG na <b>OBR</b></a></li>
  <li><a Cmdline>Opcje wiersza poleceń</a></li>
  <li><a Compact><b>Kompaktowanie</b> bazy danych</a></li>
  <li><a Maintenance>Narzędzia <b>bazy danych</b></a></li>
  <li><a ECO>Klasyfikacja debiutów <b>ECO</b></a></li>
  <li><a EPD>Pliki <b>EPD</b></a></li>
  <li><a Export><b>Eksportowanie</b> partii do plików tekstowych</a></li>
  <li><a Flags><b>Flagi</b> partii</a></li>
  <li><a Options><b>Opcje</b> i preferencje</a></li>
  <li><a Sorting><b>Sortowanie</b> bazy danych</a></li>
  <li><a PgnScid><b>PgnScid</b>: konwersja plików PGN</a></li>
  <li><a NAGs>Standardowe wartości adnotacji <b>NAG</b></a></li>
  <li><a Formats><b>Formaty plików</b> bazy danych scidCommunity</a></li>
  <li><a Author>Informacje kontaktowe</a></li>
  </ul>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

###############
### Topic Index

set helpTitle(P,Index) "Indeks tematów pomocy scidCommunity"
set helpText(P,Index) {<h1>Indeks tematów pomocy scidCommunity</h1>
  
  <h3>A</h3>
  <ul>
  <li><a Author>Autor, Informacje kontaktowe</a></li>
  <li><a ReviewGameButton><b>Analiza partii</b></a> (przycisk w oknie silnika)</li>
  <li><a ReviewSettings><b>Ustawienia analizy</b></a> (przycisk w oknie silnika)</li>
  </ul>
  
  <h3>B</h3>
  <ul>
  <li><a Compact>Kompaktowanie bazy danych</a></li>
  <li><a Maintenance>Okno narzędzi bazy danych</a></li>
  <li><a Maintenance Cleaner>Porządkowanie bazy danych</a></li>
  <li><a Metadata>Informacje o bazie danych (Metadane)</a></li>
  <li><a Menus Database>Menu <b>Baza danych</b></a></li>
  <li><a Sorting>Sortowanie bazy danych</a></li>
  <li><a Switcher><b>Okno przełącznika baz danych</b></a></li>
  <li><a Formats>Formaty plików bazy danych</a></li>
  </ul>
  
  <h3>C</h3>
  <ul>
  <li><a Options Fonts>Czcionki</a></li>
  <li><a PGNChessCom>Analiza Chess.com (przycisk w oknie PGN)</a></li>
  <li><a ImportChessCom>Importowanie partii z Chess.com</a></li>
  <li><a PGNChessDB>ChessDB Engine Tree (przycisk w oknie PGN)</a></li>
  <li><a Clipbase>Clipbase-Schowek</a></li>
  <li><a CQL>CQL-Język zapytań szachowych </a></li>
  </ul>
  
  <h3>D</h3>
  <ul>
  <li><a Book>Okno <b>książki debiutowej</b></a></li>
  <li><a BookTuning>Dostrajanie <b>książki debiutowej</b></a></li>
  <li><a Tree><b>Okno drzewa wariantów</b></a></li>
  <li><a ECO>Klasyfikacja debiutów ECO</a></li>
  <li><a TreeMasks>Maski dla drzewa wariantów</a></li>
  <li><a Reports Opening>Okno Raportu debiutowego</a></li>
  <li><a Maintenance Twins>Usuwanie duplikatów partii </a></li>
  <li><a Sounds>Dźwięki i sygnały przy symbolach komentarza</a></li>
  </ul>
  
  <h3>E</h3>
  <ul>
  <li><a ECO Browser><b>Okno przeglądarki ECO</b></a></li>
  <li><a ECO Codes>System kodów ECO </a></li>
  <li><a ECO>Klasyfikacja debiutów ECO</a></li>
  <li><a Menus Edit>Menu <b>Edycja</b></a></li>
  <li><a EPD>Pliki EPD</a></li>
  <li><a Export>Eksportowanie partii do plików tekstowych</a></li>
  </ul>
  
  <h3>F</h3>
  <ul>
  <li><a FICSLogin>Logowanie do FICS</a></li>
  <li><a FICSfindOpp>Znajdź przeciwnika na FICS</a></li>
  <li><a FICS Training>Trening: Wykłady FICS</a></li>
  <li><a FICS>Gra przez Internet (FICS)</a></li>
  <li><a Formats>Formaty plików bazy danych</a></li>
  <li><a Flags>Flagi partii</a></li>
  <li><a Searches Filter>Filtr</a></li>
  <li><a Graphs Filter>Wykres filtra</a></li>
  </ul>
  
  <h3>G</h3>
  <ul>
  <li><a Menus Play>Menu <b>Graj</b></a></li>
  <li><a PlayVsEngine><b>Gra z silnikiem</b></a></li>
  <li><a FICS>Gra przez Internet (FICS)</a></li>
  </ul>
  
  <h3>I</h3>
  <ul>
  <li><a Import><b>Okno importu</b></a></li>
  <li><a ImportChessCom>Importowanie partii z Chess.com</a></li>
  <li><a ImportLichess>Import partii z Lichess</a></li>
  </ul>
  
  <h3>K</h3>
  <ul>
  <li><a Comment>Edytor komentarzy</a></li>
  <li><a Ctg2Obr>Konwersja książki CTG na OBR</a></li>
  <li><a Annotating>Komentowanie partii</a> (własne komentarze)</li>
  <li><a ReviewMoveButton><b>Komentarz do posunięcia</b></a> (przycisk w oknie silnika)</li>
  <li><a BatchAnnotate>Komentarz do partii</a> (Wybór partii z <b>Lista partii</b>)</li>
  <li><a Searches CommentsSearch>Wyszukiwanie w komentarzach</a></li>
  </ul>
  
  <h3>L</h3>
  <ul>
  <li><a PGNLichess>Analiza Lichess (przycisk okna PGN)</a></li>
  <li><a ImportLichess>Import partii z Lichess</a></li>
  <li><a LichessTournament>Otwórz turniej Lichess</a></li>
  <li><a GameList>Okno lista partii</a></li>
  </ul>
  
  <h3>M</h3>
  <ul>
  <li><a TreeMasks>Maski dla drzewa wariantów</a></li>
  <li><a Searches Material>Wyszukiwanie materiał/wzorce</a></li>
  <li><a Menus Edit>Menu <b>Edycja</b></a></li>
  </ul>
  
  <h3>N</h3>
  <ul>
  <li><a Maintenance Editing>Edycja nazw</a></li>
  <li><a NAGs>Symbole adnotacji NAG</a></li>
  <li><a Searches Header>Wyszukiwanie wg nagłówka</a></li>
  <li><a Menus Tools>Menu <b>Narzędzia</b></a></li>
  </ul>
  
  <h3>O</h3>
  <ul> 
  <li><a MainWindow>Główne okno scidCommunity</a></li>
  <li><a PTracker><b>Okno śledzenia bierek</b></a></li>
  <li><a PInfo><b>Okno informacji o graczu</b></a></li>
  <li><a Tree Best>Okno <b>najlepszych partii</b></a></li> 
  <li><a Switcher><b>Okno przełącznika baz danych</b></a></li>
  <li><a Menus Windows>Menu <b>Okna</b></a></li>
  <li><a Options>Menu <b>Opcje</b></a></li>
  <li><a Tree><b>Okno drzewa wariantów</b></a></li>
  </ul> 
  
  <h3>P</h3>
  <ul>
  <li><a PGN>Okno PGN</a></li>
  <li><a PGNTablebase>Okno PGN: przycisk Table Base</a></li>
  <li><a PGNChessCom>Okno PGN: przycisk chess.com</a></li>
  <li><a PGNLichess>Okno PGN: przycisk lichess.org</a></li>
  <li><a PGNChessDB>Okno PGN: przycisk chessdb Engine Tree</a></li>
  <li><a PgnScid>PgnScid</a></li>
  <li><a GameList Browsing>Wczytywanie i łączenie partii</a></li>
  <li><a Flags>Flagi partii</a></li>
  <li><a Maintenance Twins>Usuwanie duplikatów partii </a></li>
  <li><a Maintenance Cleaner>Porządkowanie bazy danych</a></li>
  <li><a Export>Eksportowanie partii do plików tekstowych</a></li>
  <li><a Moves>Wprowadzanie posunięć szachowych</a></li>
  <li><a Searches Moves>Wyszukiwanie sekwencji posunięć</a></li>
  <li><a Menus File>Menu <b>Plik</b></a></li>
  <li><a Menus Game>Menu <b>Partia</b></a></li>
  <li><a Menus Help>Menu <b>Pomoc</b></a></li>
  <li><a Annotating Null>Posunięcia zerowe</a></li>
  <li><a Maintenance Spellcheck>Sprawdzanie pisowni nazw</a></li>
  <li><a FindBestMove>Trening: znajdowanie najlepszego posunięcia</a></li>
  </ul>
  
  <h3>R</h3>
  <ul>
  <li><a Reports Opening>Okno Raportu debiutowego</a></li>
  <li><a Reports Player>Okno raportu o graczu</a></li>
  <li><a Graphs Rating>Wykres rankingu</a></li>
  </ul>
  
  <h3>S</h3>
  <ul>
  <li><a Guide>Skrócony przewodnik po scidCommunity</a></li>
  <li><a MainWindow>Główne okno scidCommunity</a></li>
  <li><a Menus>Menu scidCommunity</a></li>
  <li><a Menus Search>Menu <b>Szukaj</b></a></li>
  <li><a Moves Informant>Symbole Informatora</a></li>
  <li><a Maintenance Spellcheck>Sprawdzanie pisowni nazw</a></li>
  <li><a Engine><b>Okno silnika</b></a></li>
  <li><a Engine Configure>Lista silników</a></li>
  <li><a Sorting>Sortowanie bazy danych</a></li>
  <li><a NAGs>Symbole adnotacji NAG</a></li>
  <li><a Searches StackStrip>Stos nad partiami z zestawu wyników</a></li>
  </ul>
  
  <h3>T</h3>
  <ul>
  <li><a Tmt>Wyszukiwarka turniejów</a></li>
  <li><a FICS Training>Trening: Wykłady FICS</a></li>
  <li><a LichessTournament>Otwórz turniej Lichess</a></li>
  <li><a DownloadTWIC>Pobierz partie TWIC (The Week In Chess)</a></li>
  <li><a FindBestMove>Trening: znajdowanie najlepszego posunięcia</a></li>
  <li><a OpeningTrainer>Trening: Debiuty</a></li>
  <li><a TacticsTrainer>Trening: Taktyka</a></li>
  <li><a Crosstable><b>Okno tabeli turnieju</b></a></li>
  </ul>
  
  <h3>U</h3>
  <ul> 
  <li><a Eboards>Urządzenia zewnętrzne (szachownice elektroniczne)</a></li>
  </ul>
  
  <h3>W</h3>
  <ul>
  <li><a Cmdline>Opcje wiersza poleceń</a></li>
  <li><a Graphs>Okna wykresów</a></li>
  <li><a Graphs Filter>Wykres filtra</a></li>
  <li><a Graphs Rating>Wykres rankingu</a></li> 
  <li><a Searches>Wyszukiwanie</a></li>
  <li><a Searches Material>Wyszukiwanie materiał/wzorce</a></li>
  <li><a Searches Header>Wyszukiwanie wg nagłówka</a></li>
  <li><a Searches Board>Wyszukiwanie wg pozycji</a></li>
  <li><a Searches Moves>Wyszukiwanie sekwencji posunięć</a></li>
  <li><a Searches CommentsSearch>Wyszukiwanie w komentarzach</a></li>
  <li><a PList><b>Okno wyszukiwarki graczy</b></a></li>
  <li><a Finder>Okno wyszukiwarki plików</a></li>
  <li><a Hints>Wskazówki</a></li>
  <li><a Annotating Vars>Warianty</a></li>
  </ul>

  <h3>Z</h3>
  <ul>
  <li><a ToolsWhatThreat><b>Jakie jest zagrożenie?</b></a> (przycisk w oknie silnika i menu Narzędzia)</li>
  <li><a Bookmarks><b>Zakładki</b></a></li>
  <li><a Searches StackStrip>Stos nad partiami z zestawu wyników</a></li>
  <li><a Contents>Spis treści</a></li>
  </ul>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}



####################
### Quick Guide help:

set helpTitle(P,Guide) "Skrócony przewodnik po scidCommunity"
set helpText(P,Guide) {<h1>Skrócony przewodnik po scidCommunity</h1>
  <p>
  scidCommunity to program do obsługi szachowych baz danych; można przeglądać
  bazy partii szachowych, edytować partie i <a Searches>wyszukiwać</a>
  partie wg różnych kryteriów.
  </p>
  <p>
  scidCommunity używa własnego, specjalnego trzyplikowego <a Formats>formatu
  bazy danych</a>,  który jest bardzo kompaktowy i szybki, potrafi konwertować do i z
  standardowego formatu PGN (Portable Game Notation).<a PGN>Okno PGN</a>
  w scidCommunity   wyświetla tekst bieżącej partii 
  w formacie PGN .
  </p>
  <p>
  Możesz używać scidCommunity do dodawania partii szachowych do bazy danych, wpisując
  posunięcia z klawiatury albo myszą. Zobacz stronę pomocy o <a Moves>wprowadzaniu posunięć szachowych</a>
   aby poznać więcej szczegółów.
  </p>
  <p>
  Możesz też używać scidCommunity jako przeglądarkę plików <a PGN>PGN</a>, wklejając 
  tekst <a PGN>PGN</a> do okna <b> Wklej tekst ze schowka...</b> w menu <b>Edycja</b>  albo  
  otwierając plik <a PGN>PGN</a> w scidCommunity.
  Jednak plików <a PGN>PGN</a>  nie można edytować w scidCommunity (otwiera się je tylko do odczytu) i
  zajmują więcej pamięci oraz ładują się wolniej, więc w przypadku dużych plików
  <a PGN>PGN</a> zaleca się najpierw utworzyć z nich bazę danych scidCommunity
  za pomocą narzędzia <a PgnScid>pgnScid</a>.
  </p>
  <p>
  Okna mogą być używane w trybie dokowania albo jako niezależne okna 
  (zobacz  opcję w menu <b>Opcje</b>). W trybie dokowania najważniejsze okna
  są osadzone  w głównym oknie. Okna można przestawiać, klikając prawym przyciskiem
  myszy kartę  (czyli miejsce z tytułem okna) oraz przeciągając karty
  z jednego panelu do drugiego. Menu dla każdego okna, które je posiada (oznaczoną trójkątem
  po lewej stronie karty),
  otwiera się lewym kliknięciem myszy.
  </p>
  <p>
  Główne okno <a MainWindow>scidCommunity</a>
  (z graficzną szachownicą) pokazuje szczegóły
  aktywnej partii i bazy danych. W dowolnym momencie można mieć otwartych
  do dziewięciu baz danych (w tym <a Clipbase>clipbase-schowek</a>),
  a każda ma własną aktywną partię.
  (Partia o numerze 0 oznacza partię roboczą, która nie jest częścią
  rzeczywistej bazy danych).
  Możesz przełączać się między otwartymi bazami danych za pomocą
  <a Menus Database>menu Baza danych</a>.
  </p>
  <p>
  Więcej informacji znajdziesz na pozostałych stronach pomocy wymienionych w
  <a Index>Indeksie pomocy</a>.
  </p>
  <p>
  Zobacz stronę z <a Author>informacjami kontaktowymi</a>, jeśli chcesz skontaktować się
  z autorem scidCommunity.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}


####################
### Strona z podpowiedziami:
set helpTitle(P,Hints) "Wskazówki scidCommunity"
set helpText(P,Hints) {<h1>Wskazówki scidCommunity</h1>
  <p>
  Ta strona zawiera przydatne wskazówki w formie pytań i odpowiedzi,
  które pomogą lepiej korzystać ze scidCommunity. Jeśli dopiero zaczynasz pracę ze scidCommunity, najpierw przeczytaj <a
  Guide>Skrócony przewodnik</a>. Większość informacji z tej strony
  jest opisana bardziej szczegółowo na innych stronach pomocy wymienionych w <a
  Index>indeksie</a>. Jeśli masz pomysł na przydatną wskazówkę do dodania,
  wyślij ją do <a Author>autora scidCommunity</a>.
  </p>
  
  <h4>Czy można sprawić, by scidCommunity wczytywał bazę danych przy starcie?</h4>
  <p>
  Tak, do wiersza poleceń można dodać bazy danych, pliki <a PGN>PGN</a> lub <a EPD>pliki EPD</a>.
  Na przykład:
  <ul>
  <li> <b>Scid  mybase  games.pgn.gz</b> </li>
  </ul>
  wczyta bazę scidCommunity <b>mybase</b> oraz wczyta również
  skompresowany Gzipem plik <a PGN>PGN</a> <b>games.pgn.gz</b>.
  </p>
  
  <h4>Czy jest łatwiejszy sposób zmiany rozmiaru szachownicy niż używanie
  menu opcji?</h4>
  <p>
  Tak, możesz użyć skrótów klawiszowych <b>Control+Shift+LeftArrow</b> oraz
  <b>Control+Shift+RightArrow</b>, aby zmniejszyć lub zwiększyć rozmiar szachownicy.
  </p>
  
  <h4>Trenuję, rozgrywając partię, więc nie chcę, aby scidCommunity
  wyświetlał następne posunięcie w oknie Informacji o partii pod szachownicą.
  Czy mogę to ukryć?</h4>
  <p>
    Możesz ukryć następne posunięcie, klikając <b>prawym</b> przyciskiem myszy
  w oknie informacji o partii i wybierając z menu opcję <b>Ukryj następne
  posunięcie</b>. Gdy opcja jest włączona, nie są wyświetlane ani następne
  posunięcie, ani warianty w bieżącej pozycji. Dzięki temu możesz ćwiczyć
  grę z tej pozycji, nie znając dalszego przebiegu partii. Aby zobaczyć
  możliwe posunięcia, otwórz okno <term>Warianty</term>. Wyświetla ono
  posunięcia do wyboru, ale nie pokazuje ich dalszego ciągu.
  </p>
  
  <h4>Jak mogę wyświetlić kod debiutowy ECO dla bieżącej pozycji?</h4>
  <p>
  Kod ECO jest wyświetlany w dolnym wierszu okna <b>Informacja o partii</b>,
  pod szachownicą w <a MainWindow>głównym oknie</a>, jeśli masz wczytany plik klasyfikacji ECO
  (<b>Scid.eco</b>). <br>
  Strona pomocy o <a ECO>kodach ECO</a> wyjaśnia, jak wczytać plik
  klasyfikacji ECO i zapisać opcje tak, aby był wczytywany przy każdym uruchomieniu scidCommunity.
  </p>
  
  <h4>Wprowadzam partię i jestem przy 30. posunięciu, ale właśnie zauważyłem, że
  10. posunięcie było błędne. Jak mogę to poprawić i zachować wszystkie dalsze posunięcia?</h4>
  <p>
  Możesz użyć okna  <b>Wklej tekst ze schowka...</b>  w menu <b>Edycja</b>  ; więcej informacji znajdziesz na
  stronie pomocy <a Moves Mistakes>Wprowadzanie posunięć szachowych</a>.
  </p>
  
  <h4>Jak kopiować partie z jednej bazy danych do drugiej?</h4>
  <p>
  Użyj <a Switcher> Przełącznik baz danych</a>:  przeciągnij z bazy
  źródłowej do bazy docelowej, aby skopiować wszystkie partie z filtra
  <a Searches Filter>tej bazy</a>.
  </p>
  
  <h4>Za każdym razem, gdy wpisuję posunięcie w miejscu, gdzie już istnieje inne,
  pojawia się okno dialogowe „Zastąpić posunięcie?”. Jak tego uniknąć?</h4>
  <p>
  Wyłącz to opcją <b>Pytaj przed zamianą</b> w menu
  <menu>Opcje / Preferencje / Posunięcia </menu>.
  Albo przyzwyczaj się do cofania posunięć prawym przyciskiem myszy,
  który faktycznie usuwa posunięcie z partii, jeśli znajdujesz się przy ostatnim posunięciu
  partii.
  </p>
  
  <h4>Jak zmienić szerokość kolumn w oknie <b>Lista partii?</b></h4>
  <p>
  Kliknij lewym lub prawym przyciskiem myszy na tytuł każdej kolumny.
  </p>
  
  <h4>Jak mogę używać okna drzewa wariantów na wybranym zestawie partii, a nie na całej
  bazie danych?</h4>
  <p>
  Użyj <a Clipbase>clipbase</a>. Ustaw filtr bazy tak, aby zawierał
  partie, które chcesz analizować w drzewie wariantów, a potem skopiuj je do clipbase
  za pomocą <a Switcher>przełącznika baz danych</a>. Następnie po prostu otwórz okno drzewa wariantów w
  clipbase.
  </p>
  
  <h4>Drzewo wariantów działa wolno dla dużych baz danych. Jak je przyspieszyć?</h4>
  <p>
  Zwiększ rozmiar pamięci podręcznej drzewa wariantów w <menu>Plik: Rozmiar pamięci podręcznej</menu> w oknie drzewa wariantów.
  Szczegóły znajdziesz w sekcji pamięci podręcznej pomocy <a Tree>Drzewa wariantów</a>.
 
  </p>
  
  <h4>Jak mogę bezpośrednio edytować bieżącą  partię w formacie <a PGN>PGN</a>?</h4>
  <p>
  Nie można używać  <a PGN>Okno PGN</a> do edycji  bieżącej partii w PGN, ale  można
  zapisać  <a PGN>PGN</a> za pomocą okna <b>Wklej tekst ze schowka...</b> w menu <b>Edycja</b>.
  Po prostu otwórz okno (skrót: <b>Control+Shift+I</b>), a następnie naciśnij
  przycisk <b>Wklej bieżącą partię</b>, potem edytuj partię i na koniec naciśnij  <b>Importuj</b>.
  </p>
  
  <h4>W mojej bazie danych niektóre nazwiska graczy mają kilka różnych pisowni.
  Jak poprawić je wszystkie?</h4>
  <p>
  Możesz edytować poszczególne nazwiska albo sprawdzić pisownię wszystkich w bazie
  za pomocą opcji  <menu>Narzędzia bazy danych</menu> w menu <b>Baza danych</b>.
  Zobacz stronę <a Maintenance Editing>Narzędzia bazy danych</a>.
  </p>
  
  <h4>Mam otwarte dwie bazy danych: jedną z moimi partiami i dużą bazę
  partii arcymistrzów. Jak porównać jedną z moich partii z partiami z tej dużej
  bazy?</h4>
  <p>
  Po prostu otwórz <a Tree>Okno drzewa wariantów</a> dla bazy referencyjnej i
  przełącz się z powrotem na partię, którą chcesz porównać, za pomocą <b>Przełącznika
  baz danych</b>. Alternatywnie bazę można otworzyć bezpośrednio jako drzewo wariantów przez
  menu <term>Plik</term>.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}


####################
### Main window help:

set helpTitle(P,MainWindow) "Główne okno scidCommunity"
set helpText(P,MainWindow) {<h1>Główne okno scidCommunity</h1>
  <p>
  Główne okno w scidCommunity wyświetla bieżącą pozycję na szachownicy
  aktywnej partii oraz informacje o bieżącej partii i bazie danych.
  Osobne strony pomocy opisują <a Menus>menu</a> oraz sposoby
  <a Moves>wprowadzania posunięć szachowych</a>.
  </p>
  
  <h3>okno Pokaż informacje o partii</h3>
  <p>
  Okno pod szachownicą, które pokazuje informacje o partii,
  nazywa się okno <term>Pokaż informacja o partii</term>. Wywołuje sie je z menu
  <b>Okna/Pokaż informacie o partii</b> .Pierwsze trzy
  wiersze pokazują informacje takie jak gracze, ich kraj, wynik,
  data i miejsce. Te informacje są pobierane z nagłówka PGN
  partii. Aby wyświetlać informacje o kraju, muszą być dostępne pola
  WhiteCountry/BlackCountry. Czwarty wiersz  wskazuje bieżącą pozycję w partii oraz jakie jest 
  następne posunięcie.
  </p>
  <p>
  Dodatkowo wyświetlane są flagi ustawione dla danej partii. W tym miejscu
  niestandardowe flagi są pokazywane tylko przez swój numer, natomiast
  standardowe flagi mają również opis tekstowy.
  </p>
  <p>
 Obok flag może pojawić się link <term>Bib</term>, jeśli nagłówek 
 PGN zawiera link 
 do literatury szachowej. Umieszcza się go w specjalnym polu nagłówka <term>Bib</term>,
 które łączy partię z bazą danych BibTeX zawierającą informacje bibliograficzne. Pole
 <term>Bib</term> zawiera najpierw klucz BibTeX. Dodatkowe informacje
 (np. numer strony lub partii)
 można dodać po przecinku, używając <b>, addinfo</b>. Kilka wpisów bibliograficznych
 można oddzielić 
 ciągiem <b> ; </b> (spacja, średnik, spacja).
Aby znaleźć dane bibliograficzne, scidCommunity najpierw szuka pliku .bib o nazwie 
takiej jak baza danych, w katalogu tej bazy. Jeśli go nie znajdzie, korzysta z pliku
 <b>Bookshelf.bib</b> w podkatalogu <b>data</b> katalogu użytkownika scidCommunity 
 (<b>~/.scidX.Y/data/</b> w systemie Linux, <b>~/Library/Application 
 Support/scidCommunity/data/</b> 
 w systemie macOS,
 <b>%APPDATA%\scidCommunity\data\</b> w systemie Windows).
  </p>
  <p>
  Piąty wiersz pokazuje kod <a ECO>ECO</a> (Encyclopedia of Chess
  Openings) dla bieżącej pozycji, jeśli pozycja występuje
  w używanym pliku ECO.
  </p>
  <p>
  Jeśli scidCommunity znajdzie odpowiedni plik ze zdjęciem (w katalogu użytkownika 
  lub katalogu współdzielonym scidCommunity, w katalogu photos), zdjęcia graczy
  pojawią się również w panelu informacyjnym. (Odpowiednie
  pliki zdjęć można pobrać ze strony <url
  http://Scid.sourceforge.net/>scidCommunity</url>; dokumentacja
  ich formatu jest zawarta w tych plikach.) Zdjęcia graczy
  mają jednak tendencję do zasłaniania części tekstu
  w oknie informacji.
  Dlatego można je tymczasowo zminimalizować, klikając na nie.
  </p>
  <p>
  Okno informacji o partii ma menu uruchamiane prawym przyciskiem myszy,
  z opcjami ukrycia następnego posunięcia (przydatne, jeśli trenujesz na podstawie partii
  i chcesz zgadywać każde posunięcie) oraz usunięcia lub przywrócenia bieżącej partii.
  Menu to można też uruchomić bez użycia myszy, naciskając klawisz funkcyjny
  <b>[F9]</b>.
  </p>
  <p>
  Po prawej stronie szachownicy można wyświetlić bilans materiału
  za pomocą małych symboli bierek. Np. jeśli białe zbiły
  gońca, a czarne skoczka, pojawią się biały goniec i czarny
  skoczek.
  </p>
  <h3>Pasek stanu</h3>
  <p>
  Pasek stanu pokazuje informacje o bieżącej bazie danych.
  Pierwsze pole wskazuje stan partii: <b>XX</b> oznacza, że została
  zmieniona i jeszcze nie zapisana, <b>--</b> oznacza, że nie została zmieniona,
  a <b>%%</b> oznacza, że baza danych jest tylko do odczytu (nie można jej zmieniać).
  </p>
  <p>
  Jeśli chcesz, aby baza danych była otwierana tylko do odczytu, wystarczy ustawić uprawnienia
  jej plików scidCommunity, a przynajmniej pliku indeksu, na przykład:
  <b>chmod a-w myfile.si3</b>
  jako polecenie powłoki, a scidCommunity otworzy ją tylko do odczytu.
  </p>
  <p>
  Pasek stanu pokazuje też, ile partii znajduje się obecnie w
  <a Searches Filter>filtrze</a>.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}


####################
### Menus help screen:

set helpTitle(P,Menus) "Menu"
set helpText(P,Menus) {<h1>Menu scidCommunity</h1>
  
  <h3><name File>Plik</name></h3>
  <ul>
  <li><menu>Nowy...</menu>: Tworzy nową, pustą bazę danych scidCommunity.</li>
  <li><menu>Otwórz...</menu>: Otwiera istniejącą bazę danych scidCommunity.</li>
  <li><menu>Wyszukiwarka plików</menu>: Otwiera <a Finder>okno wyszukiwarki plików</a>.</li>
  <li><menu>Zakładki</menu>: <a Bookmarks>Zakładki</a> i funkcje 
  zakładek.</li>
  <br>
  <li><menu>Otwórz bazę jako drzewo wariantów</menu>: Otwiera okno drzewa wariantów dla
  wybranej bazy danych.</li>
  <li><menu>Otwórz ostatnią bazę jako drzewo wariantów</menu>: Pokazuje listę ostatnio
  otwieranych baz, aby od razu otworzyć ich okno drzewa wariantów.</li>
  <br>
  <li><menu>Otwórz turniej Lichess</menu>: Pobiera i otwiera partie z transmisji turniejowych Lichess na żywo.</li>
  <li><menu>Importuj moje partie z Lichess</menu>: Importuje partie z Twojego konta Lichess.</li>
  <li><menu>Importuj moje partie z chess.com</menu>: Importuje partie z Twojego konta chess.com.</li>
  <br>
  <li>1/2/3/4/5/...</li> Oferuje listę ostatnio używanych baz danych do
  szybkiego ponownego otwarcia.
  <li><menu>Zakończ</menu>: Zamyka scidCommunity.</li>
  </ul>
  
  <h3><name Database>Baza danych</name></h3>
  <ul>
  <li><menu>Zamknij</menu>: Zamyka bieżącą bazę danych scidCommunity.</li>
  <li><menu>Wczytaj przy uruchomieniu</menu>: Przełącza, czy bieżąca baza ma być wczytywana przy uruchomieniu.</li>
  <br>
  <li><menu>Kopiuj wszystkie partie do</menu>: Podmenu do kopiowania wszystkich partii do innej bazy danych.</li>
  <ul>
  <li><menu>Nowy </menu>: Tworzy nową bazę danych i kopiuje wszystkie partie.</li>
  <li><menu>Inne bazy danych</menu>: Wyświetla dostępne bazy, do których można skopiować.</li>
  </ul>
  <li><menu>Eksportuj wszystkie partie z filtra</menu>: Eksportuje partie zgodne z bieżącym filtrem.</li>
  <ul>
  <li><menu>PGN</menu>: Eksportuje do pliku <a PGN>PGN</a>.</li>
  <li><menu>HTML</menu>: Eksportuje do pliku HTML.</li>
  <li><menu>HTML z JavaScriptem</menu>: Eksportuje do interaktywnego pliku HTML.</li>
  </ul>
  <li><menu>Importuj partie z pliku PGN</menu>: Podmenu do importu plików <a PGN>PGN</a> do baz danych.</li>
  <br>
  <li><menu>Pobierz partie TWIC</menu>: <a DownloadTWIC>Pobieranie</a> najnowszych partii z serwisu This Week In Chess.</li>
  <li><menu>Importuj Lumbra Gigabase</menu>, <menu>Importuj partie korespondencyjne Ajedrez</menu>,
  <menu>Importuj partie turniejowe Ajedrez OTB</menu>: dodaj jeden z tych dużych, bezpłatnych zbiorów partii
  do nowej lub otwartej bazy danych. Partie, które znajdują się już w otwartej bazie
  (ci sami gracze, data, wynik i posunięcia), są pomijane, więc ponowne  uruchomienie importu dodaje
  tylko nowe partie.  Pliki Ajedrez Data są pobierane  automatycznie. Bazę Lumbra Gigabase można pobrać
  tylko w przeglądarce internetowej: otworzy się strona pobierania, a następnie trzeba wybrać pobrany
  plik (plik .7z, plik PGN lub bazę danych Scid).
  Do rozpakowania pliku .7z potrzebny jest program 7-Zip lub bsdtar.</li>
  <br>
  <li><menu>Narzędzia bazy danych</menu>: Narzędzia <a Maintenance>porządkowania</a> bazy danych.</li>
  <ul>
  <li><menu>Okno narzędzi bazy danych</menu>: Otwiera/zamyka okno narzędzi.</li>
  <li><menu>Kompaktuj bazę danych... </menu>: <a Compact>Kompaktuje</a> bieżącą bazę danych.</li>
  <li><menu>Przypisz kody ECO</menu>: Klasyfikuje wszystkie partie wg <a ECO>kodów ECO</a>.</li>
  <li><menu>Edytor nazw</menu>: Otwiera/zamyka okno edytora nazw.</li>
  <li><menu>Usuń znaczniki PGN</menu>: Usuwa niechciane tagi z partii.</li>
  <li><menu>Usuń duplikaty partii</menu>: Oznacza partie <a Maintenance Twins>duplikaty</a> do usunięcia.</li>
  <li><menu>Okno wyszukiwania duplikatów</menu>: Pozwala sprawdzić  duplikaty.</li>
  <li><menu>Porządkowanie...</menu>: Otwiera okno <a Maintenance Cleaner>porządkowania</a> bazy danych. Pozwala wykonać od razu kilka operacji porządkowania bazy danych</li>
  </ul>
  <li><menu>Pisownia nazw</menu>: <a Maintenance Spellcheck>Sprawdzanie pisowni</a> nazw i dodawania rankingów ELO.</li>
  <ul>
  <li><menu>Nazwisk graczy</menu>: Sprawdza pisownię nazwisk graczy.</li>
  <li><menu>Nazw turniejów</menu>: Sprawdza pisownię nazw turniejów.</li>
  <li><menu>Nazw miejsc</menu>: Sprawdza pisownię nazw miejsc.</li>
  <li><menu>Nazw rund</menu>: Sprawdza pisownię nazw rund.</li>
  <li><menu>Dodaj rankingi Elo</menu>: Przydziela ranking Elo graczom.</li>
  </ul>
  <br>
  <li><menu>Baza 1/2/3/...</menu>: Te polecenia pozwalają przełączać się między
  dostępnymi  bazami danych oraz bazą <a Clipbase>clipbase</a>.</li>
  </ul>
  
  <h3><name Edit>Edycja</name></h3>
  <ul>
  <li><menu>Cofnij</menu>: Cofa ostatnią akcję.</li>
  <li><menu>Ponów</menu>: Ponawia wcześniej cofniętą akcję.</li>
  <br>
  <li><menu>Ustaw pozycję...</menu>: Ustawia pozycję  dla aktualnej partii.</li>
  <li><menu>Kopiuj pozycję jako FEN</menu>: Kopiuje aktualną pozycję na szachownicy jako
  <term>zapis FEN</term> do schowka systemowego.</li>
  <li><menu>Wklej pozycję jako FEN</menu>: Ustawia pozycję startową na podstawie aktualnie
  zaznaczonego tekstu (schowek). Zaznaczenie to musi być prawidłowym zapisem <term>FEN</term>.</li>
  <li><menu>Kopiuj partię do schowka</menu>: Kopiuje aktualną partię jako <a PGN>PGN</a> do schowka.</li>
  <li><menu>Wklej tekst ze schowka...</menu>: Wkleja partię ze schowka w formacie <a PGN>PGN</a>.</li>
  <li><menu>Posunięcie zerowe</menu>: Wstawia posunięcie zerowe, pomijając kolejkę strony będącej
  na posunięciu. Skrót: <b>Ctrl+Alt+0</b>.</li>
  <br>
  <li><menu>Usuń</menu>: Usuwa elementy z bieżącej partii.</li>
  <ul>
  <li><menu>Komentarze</menu>: Usuwa wszystkie komentarze z bieżącej partii.</li>
  <li><menu>Warianty</menu>: Usuwa wszystkie warianty z bieżącej partii.</li>
  <li><menu>Posunięcia od początku</menu>: Usuwa posunięcia od początku do bieżącej pozycji.</li>
  <li><menu>Posunięcia do końca</menu>: Usuwa posunięcia od bieżącej pozycji do końca.</li>
  </ul>
  <br>
  <li><menu>Usuń wszystkie partie ze schowka</menu>: Czyści <a Clipbase>clipbase</a>,
  tak aby nie zawierał żadnych partii.</li>
  <li><menu>Kopiuj partię do schowka</menu>: Kopiuje bieżącą partię
  do bazy <a Clipbase>clipbase</a>.</li>
  <li><menu>Wklej partię ze schowka</menu>: Wkleja aktywną partię z
  <a Clipbase>clipbase</a> jako aktywną partię bieżącej
  bazy danych.</li>
  </ul>
  
  <h3><name Game>Partia</name></h3>
  <ul>
  <li><menu>Nowa partia</menu>: Resetuje aktywną partię do pustego stanu,
  odrzucając wszelkie niezapisane zmiany.</li>
  <li><menu>Wczytaj partię ponownie</menu>: Wczytuje ponownie aktualną partię, odrzucając
  wprowadzone zmiany.</li>
  <br>
  <li><menu>Zapisz: zastąp partię...</menu>: Zapisuje aktualną partię, zastępując
  jej oryginalną wersję w bazie danych.</li>
  <li><menu>Zapisz: dodaj nową partię...</menu>: Zapisuje bieżącą partię jako nową
  partię, dopisując ją na końcu bazy danych.</li>
  <li><menu>Eksportuj bieżącą partię</menu>: Eksportuje bieżącą partię do różnych formatów.</li>
  <ul>
  <li><menu>PGN</menu>: Eksportuje do formatu <a PGN>PGN</a>.</li>
  <li><menu>HTML</menu>: Eksportuje do formatu HTML.</li>
  <li><menu>HTML z JavaScriptem</menu>: Eksportuje do interaktywnego formatu HTML.</li>
  </ul>
  <br>
  <li><menu>Wczytaj pierwszą partię</menu>: Wczytuje pierwszą partię z <a Searches Filter>filtra</a>.</li>
  <li><menu>Wczytaj poprzednią partię</menu>: Wczytuje poprzednią partię z filtra.</li>
  <li><menu>Wczytaj następną partię</menu>: Wczytuje następną partię z filtra.</li>
  <li><menu>Wczytaj ostatnią partię</menu>: Wczytuje ostatnią partię z filtra.</li>
  <li><menu>Wczytaj losową partię</menu>: Wczytuje losową partię z filtra.</li>
  <br>
  <li><menu>Rozpoznaj debiut</menu>: Znajduje najgłębszą
  pozycję w bieżącej partii, która występuje w pliku ECO.</li>
  <li><menu>Przejdź do posunięcia nr...</menu>: Przechodzi do podanego numeru posunięcia w
  bieżącej partii.</li>
  <li><menu>Znajdź nowinkę...</menu>: Znajduje pierwsze posunięcie bieżącej partii,
  które wcześniej nie było rozegrane w bieżącej bazie.</li>
  </ul>
  
  <h3><name Search>Szukaj</name></h3>
  <ul>
  <li><menu>Bieżąca pozycja...</menu>: Wyszukuje <a Searches Board>bieżącą pozycję
  na szachownicy</a>.</li>
  <li><menu>Nagłówek...</menu>: Wyszukuje wg informacji <a Searches Header>nagłówka</a>,
  takich jak nazwiska graczy. Ten filtr jest kumulatywny względem
  filtra ustawionego ewentualnie przez otwarte <a Tree>okno drzewa wariantów</a>.</li>
  <li><menu>Materiał/Wzorce...</menu>: Wyszukuje wg
  <a Searches Material>Materiał/wzorce</a> albo wzorców na szachownicy. Ten
  filtr jest kumulatywny względem filtra ustawionego ewentualnie przez otwarte <a
  Tree>okno drzewa wariantów</a>.</li>
  <li><menu>Posunięcia...</menu>: Wyszukuje
  <a Searches Moves>sekwencję posunięć</a> w głównej linii partii.</li>
  <li><menu>Szukaj w komentarzach...</menu>: Przeszukuje komentarze do pozycji w partiach bieżącego filtra.
  Kliknij dwukrotnie wynik, aby wyświetlić daną pozycję.</li>
  <br>
  <li><menu>Wyszukiwarka graczy</menu>: Otwiera/zamyka <a PList>okno wyszukiwania graczy</a>.</li>
  <li><menu>Wyszukiwarka turniejów</menu>: Otwiera/zamyka
  <a Tmt>okno wyszukiwania turniejów</a>.</li>
  <br>
  <li><menu>Użyj pliku wyszukiwania</menu>: Wyszukuje według <a Searches Settings>ustawień</a>
  zapisanych w pliku SearchOptions. Filtr ten łączy się z filtrem ustawionym 
  w otwartym oknie
  <a Tree>drzewa debiutów</a>.</li>
  </ul>
   
  <h3><name Windows>Okna</name></h3>
  <ul>
  <li><menu>Edytor komentarzy</menu>: Otwiera/zamyka
  <a Comment>okno edytora komentarzy</a>.</li>
  <li><menu>Okno PGN</menu>: Otwiera/zamyka
  <a PGN>okno PGN</a>.</li>
  <li><menu>Pokaż informacje o partii</menu>: Przełącza wyświetlanie panelu informacji o partii.</li>
  <br>
  <li><menu>Lista partii</menu>: Otwiera/zamyka
  <a GameList>okno listy partii</a>.</li>
  <li><menu>Przełącznik baz danych</menu>: Otwiera/zamyka
  <a Switcher>okno przełącznika baz danych</a>, które pozwala łatwo przełączać się na
  inną bazę danych albo kopiować partie między bazami.</li>
  <li><menu>Tabela turniejowa</menu>: Tworzy
  <a Crosstable>tabelę turniejową</a> dla bieżącej partii.</li>
  <li><menu>Przeglądarka ECO</menu>: Otwiera/zamyka
  <a ECO browser>okno przeglądarki ECO</a>.</li>
  <li><menu>Okno statystyk</menu>: Otwiera/zamyka
  <term>okno statystyk filtra</term>, które pokazuje podsumowanie
  wygranych/przegranych partii w <a Searches Filter>filtrze</a>.</li>
  <li><menu>Okno drzewa wariantów</menu>: Otwiera/zamyka <a Tree>okno drzewa wariantów</a>.</li>
  <li><menu>Okno książki debiutowej</menu>: Otwiera/zamyka <a Book>okno książki debiutowej</a>.</li>
  <li><menu>Interfejs WWW</menu>: Uruchamia interfejs WWW (scid-web) i otwiera go w przeglądarce internetowej.
  Ponowne wybranie tej opcji otwiera stronę ponownie. Interfejs wyświetla katalog baz danych oraz
  katalogi ostatnio używanych baz. Zostaje zatrzymany po zamknięciu scidCommunity. Baza danych otwarta tutaj
  jest dostępna w przeglądarce tylko do odczytu (w systemie Windows nie można jej tam otworzyć).
  Bazy otwartej w przeglądarce nie można otworzyć tutaj, dopóki interfejs WWW nie zostanie
  zatrzymany.</li>
  <li><menu>Zatrzymaj interfejs WWW</menu>: Zatrzymuje interfejs WWW.</li>
  <li><menu>Szachownica prezentacyjna</menu>: Otwiera lub zamyka <a Presentation>osobne okno
  z szachownicą, które śledzi główną szachownicę</a>. Przydatne przy projektorze 
  lub drugim ekranie.</li>
  <li><menu>Zatrzymaj/wznów szachownicę prezentacyjną</menu>: Zatrzymuje lub wznawia śledzenie 
  głównej szachownicy, aby można było przeglądać partię bez pokazywania kolejnych 
  posunięć publiczności.</li>
  <li><menu>Wykres analizy</menu>: Odświeża <a Graphs Score>wykres oceny</a>.</li>
  <li><menu>Okno EPD...</menu>: Otwiera okno edytora plików <a EPD>EPD</a> (pozycji).</li>
  </ul>
 
  <h3><name Play>Graj</name></h3>
  <ul>
  <li><menu>Gra z silnikiem</menu>: Konfiguruje i uruchamia okno <a PlayVsEngine>Graj przeciwko silnikowi
  szachowemu</a>z funkcjami trenera, kontrolą czasu, książkami debiutowymi i obsługą analizy podczas namysłu.</li> 
  <li><menu>Graj na FICS</menu>: Konfiguruje połączenie z <a FICS>Free Internet
  Chess Server</a> (FICS), aby grać przeciwko ludzkim przeciwnikom lub brać udział w sesjach treningowych.</li>
  <li><menu>Trening</menu>: Podmenu treningu.</li>
  <ul>
  <li><menu>Debiuty</menu>: Konfiguruje <a OpeningTrainer>trening debiutów</a>.</li>
  <li><menu>Taktyka</menu>: Konfiguruje <a TacticsTrainer>trening taktyki</a>.</li>
  </ul>
  </ul>
  
  <h3><name Tools>Narzędzia</name></h3>
  <ul>
  <li><menu>Konfiguruj silniki</menu>: Otwiera okno <a Engine Configure>konfiguracji silników</a>,
  w którym można skonfigurować silniki i otworzyć okno silnika dla wybranego zestawu ustawień.</li>
  <li><menu>Uruchom silnik 1</menu>: Otwiera pierwsze okno silnika.</li>
  <li><menu>Uruchom silnik 2</menu>: Otwiera drugie okno silnika.</li>
  <li><menu>Jakie jest zagrożenie?</menu>: Pyta silnik, jakie zagrożenie stwarza strona będąca na posunięciu — 
  zobacz <a ToolsWhatThreat>Jakie jest zagrożenie?</a>.</li>
   <li><menu>Zapisz obraz szachownicy</menu>: Zapisuje bieżącą pozycję z głównej
   szachownicy jako obraz PNG ze współrzędnymi. Gdy włączona jest opcja <menu>
   Pokaż kolorowe pola i strzałki</menu>, na obrazie są również widoczne strzałki
   i kolorowe pola zapisane w komentarzu do pozycji. Dodatkowo, jeśli w menu Preferencje ,
   Posunięcia włączono odpowiednie opcje, obraz zawiera strzałkę ostatniego posunięcia,
   symbole oceny (!, ?) i symbole oceny pozycji (+-, =, ...), a po zakończeniu partii także
   wynik obok królów. Nazwy plików są numerowane automatycznie
   (position-1.png, position-2.png, ...).</li>
  <br>
  <li><menu>Względny wykres filtra</menu>: Otwiera/zamyka okno <a Graphs Filter>wykresu filtra</a>.</li>
  <li><menu>Bezwzględny wykres filtra</menu>: Otwiera/zamyka okno bezwzględnego wykresu filtra.</li>
  <li><menu>Raport debiutowy</menu>: Generuje <a Reports Opening>raport debiutowy</a> 
  dla bieżącej pozycji.</li>
  <li><menu>Śledzenie bierek</menu>: Otwiera <a PTracker>okno śledzenia 
  bierek</a>.</li>
  <li><menu>Dostrajanie książki debiutowej</menu>: Otwiera <a BookTuning>okno dostrajania książki debiutowej</a>.</li>
  <li><menu>Konwertuj CTG na OBR...</menu>: <a Ctg2Obr>Konwertuje</a> książkę debiutową ChessBase z formatu
  CTG na format OpenBook Rich (.obr).</li>
 <li><menu>Podłącz urządzenie...</menu>: Wyjaśnia, jak używać
  <a Eboards>elektronicznej szachownicy</a> do wprowadzania posunięć.</li>
  <br>
  <li><menu>Informacje o graczu</menu>: Wyświetla <a PInfo>informacje o graczu</a>
  grającym białymi lub czarnymi z aktualnej partii.</li>
  <li><menu>Raport o graczu</menu>: Generuje <a Reports Player>raport o graczu</a>.</li>
  <li><menu>Wykres rankingu</menu>: Wyświetla <a Graphs Rating>wykres rankingu</a>.</li>
  </ul>
  
  <h3><name Options>Opcje</name></h3>
  <ul>
  <li><menu>Język</menu>: Podmenu wyboru języka interfejsu.</li>
  <li><menu>Motyw</menu>: Podmenu wyboru motywu GUI.</li>
  <li><menu>Preferencje...</menu>: Otwiera okno dialogowe <a Options>preferencji</a>.</li>
  <li><menu>Zasoby...</menu>: Otwiera okno dialogowe konfiguracji zasobów.</li>
  <li><menu>Eksport</menu>: Podmenu ustawień formatu <a Export>eksportu</a>.</li>
  <ul>
  <li><menu>Tekst pliku PGN</menu>: Ustawia opcje tekstu eksportu <a PGN>PGN</a>.</li>
  <li><menu>Tekst pliku HTML</menu>: Ustawia opcje tekstu eksportu HTML.</li>
  </ul>
  <br>
  <li><menu>Pełny ekran</menu>: Przełącza tryb pełnoekranowy.</li>
  <li><menu>Dokuj okna</menu>: Przełącza dokowanie okien.</li>
  <li><menu>Zapisz układ</menu>: Zapisuje bieżący układ okien.</li>
  <li><menu>Przywróć układ</menu>: Przywraca zapisany układ okien.</li>
  <li><menu>Resetuj układ okien</menu>: Usuwa zapisane położenia i rozmiary
  wszystkich okien oraz dopasowuje otwarte okna do ich zawartości. Użyj tej opcji, jeśli w oknie
  znajdują się elementy sterujące, do których nie można uzyskać dostępu. Rozmiary zapisane
  przez starszą wersję scidCommunity są i tak aktualizowane przy pierwszym użyciu okna.</li>
  <br>
  <li><menu>Zapisz opcje</menu>: Zapisuje bieżące opcje do pliku
  "<b>~/.Scid/config/options.dat</b>" (lub "<b>options.dat</b>" w
  podkatalogu "<b>config</b>" w katalogu programów wykonywalnych 
  scidCommunity dla
  użytkowników Windows); ten plik jest wczytywany przy każdym uruchomieniu
  scidCommunity.</li>
  <li><menu>Zapisz opcje przy zamykaniu</menu>: Przełącza automatyczne zapisywanie opcji przy zamykaniu programu.</li>
  </ul>
  
  <h3><name Help>Pomoc</name></h3>
  <ul>
  <li><menu>Spis treści</menu>: Otwiera stronę zawartości pomocy.</li>
  <li><menu>Indeks</menu>: Otwiera indeks pomocy.</li>
  <li><menu>Skrócony przewodnik</menu>: Otwiera skrócony przewodnik po scidCommunity.</li>
  <li><menu>Wskazówki</menu>: Otwiera stronę ze wskazówkami.</li>
  <li><menu>Dane kontaktowe</menu>: Otwiera stronę z informacjami kontaktowymi.</li>
  <li><menu>Porada dnia</menu>: Pokazuje okno porady dnia.</li>
  <li><menu>O programie</menu>: Wyświetla informacje o scidCommunity, w tym
  katalog konfiguracji, z którego program jest uruchomiony.</li>
  </ul>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}


####################
### Wprowadzanie posunięć:

set helpTitle(P,Moves) "Wprowadzanie posunięć"
set helpText(P,Moves) {<h1>Wprowadzanie posunięć szachowych</h1>
  <p>
  W scidCommunity możesz wprowadzać posunięcia do partii za pomocą
  myszy albo klawiatury. Gdy przesuwasz mysz nad polem,
  to pole i jeszcze jedno inne zmienią kolor, jeśli istnieje legalne
  posunięcie na to pole lub z tego pola. Jest to <term>sugerowane posunięcie</term>.
  Aby wykonać to posunięcie, wystarczy kliknąć <term>lewym</term> przyciskiem myszy.
  Sugerowanie posunięć można wyłączyć w menu <b>Opcje / Preferencje / Posunięcia</b>, jeśli Ci przeszkadza.
  </p>
  <p>
  Aby wykonać dowolne inne posunięcie niż sugerowane, możesz użyć
  <term>lewego</term> przycisku myszy: po prostu naciśnij przycisk nad jednym polem
  i zwolnij go nad drugim.
  </p>
  <p>
  Jeśli chcesz wprowadzić wariant bez pytania o
  potwierdzenie, użyj środkowego przycisku myszy, aby wprowadzić
  posunięcie.
  </p>
  <p>
  W zależności od opcji <menu>Opcje / Preferencje / Posunięcia / Podświetl ostatnie posunięcie</menu> i
  ustawień tam dokonanych scidCommunity oznaczy ostatnie posunięcie kolorową
  ramką wokół użytych pól.
  </p>
  
  <h4>Cofanie posunięć</h4>
  <p>
  Aby cofnąć posunięcie, naciśnij prawy przycisk myszy, Control + Delete
  albo Control + Backspace. Spowoduje to cofnięcie o jedno posunięcie.Jeśli jest to ostatnie
  posunięcie w partii lub wariancie, zostanie ono usunięte.
  </p>
  
  <h4>Zastępowanie wcześniejszych posunięć</h4>
  <p>
  Po wprowadzeniu posunięcia w miejscu, w którym istnieje już inne posunięcie,
  scidCommunity wyświetli okno dialogowe z pytaniem, czy zastąpić
  poprzednie posunięcie (poprzednie posunięcie i wszystkie następne zostaną utracone), czy
  dodać nowe posunięcie jako wariant. Niektórzy mogą uznać to okno za
  uciążliwe i zawsze chcieć zastępować stare posunięcia. Można je wyłączyć
  w menu <menu>Opcje: Posunięcia</menu>, odznaczając opcję
  "<i>Pytaj przed zastąpieniem posunięć</i>".
  </p>

  <h4>Oznaczanie pól i kierunków</h4>
  <p>
  Kolorowe pola i strzałki można dodawać bezpośrednio na szachownicy,
  bez użycia <a Comment>Edytora komentarzy</a>.
  Kliknij pole prawym przyciskiem myszy, aby je zaznaczyć, lub przytrzymaj
  prawy przycisk i przeciągnij od jednego pola do drugiego, aby narysować
  strzałkę. Kolor jest pobierany z palety oznaczeń. Można też przytrzymać klawisz modyfikujący podczas klikania:
  </p>
  <ul>
  <li>Prawy przycisk myszy:               kolor z palety (domyślnie zielony)</li>
  <li>Ctrl + prawy przycisk myszy:        czerwony</li>
  <li>Shift + prawy przycisk myszy:       żółty</li>
  <li>Alt + prawy przycisk myszy:         niebieski</li>
  <li>Ctrl + Alt + prawy przycisk myszy:  pomarańczowy</li>
  <li>Shift + Alt + prawy przycisk myszy: turkusowy</li>
  <li>Alt + lewy przycisk myszy:          zielony</li>
  <li>Ctrl + Alt + lewy przycisk myszy:   żółty</li>
  <li>Shift + Alt + lewy przycisk myszy:  czerwony</li>
  </ul>
  <p>
   Kombinacje prawego przycisku myszy z klawiszami Ctrl+Shift lub Ctrl+Shift+Alt celowo nie 
   są przypisane do żadnej funkcji.
  </p>
  
  
  <h3><name Mistakes>Poprawianie błędów</name></h3>
  <p>
  Jeśli wpisujesz partię i zauważysz niepoprawne posunięcie kilka
  posunięć wcześniej, można to poprawić bez utraty dodatkowych
  posunięć, które już dodałeś. Jedyny sposób to edycja partii <a PGN>PGN</a>
  : otwórz okno<b> Edycja/Wklej tekst ze schowka...</b> , wybierz „Wklej bieżącą
  partię”, popraw błędne posunięcie, a następnie wybierz „Importuj”.
  </p>
  
  <h3>Wprowadzanie posunięć z klawiatury</h3>
  <p>
  Aby wprowadzać posunięcia z klawiatury, po prostu naciskaj klawisze liter
  i cyfr. Zwróć uwagę, że akceptowane posunięcia powinny być w <term>notacji SAN</term>,
  <i>bez</i> znaku bicia (x) ani znaku promocji (=).
  Posunięcia są dopasowywane bez uwzględniania wielkości liter, więc możesz na przykład
  wpisać [n][f][3] zamiast Nf3 — ale zobacz uwagę poniżej
  o konfliktach z posunięciami pionów.
  </p>
  <p>
  Aby upewnić się, że żadne posunięcie nie jest prefiksem innego posunięcia, notacja
  roszady krótkiej i długiej to odpowiednio [O][K] oraz
  [O][Q], zamiast zwykłych O-O i O-O-O.
  </p>
  <p>
  Gdy wpisujesz posunięcie, pasek stanu pokaże listę pasujących posunięć.
  Możesz w dowolnym momencie nacisnąć klawisz [spacja], aby wybrać pierwsze
  pasujące posunięcie z listy i dodać go do partii.
  Aby usunąć znak, naciśnij [Backspace] albo [Delete].
  </p>
  <p>
  Jeśli nie jest aktualnie wpisywane żadne posunięcie, naciśnięcie klawisza
  [spacja] wykonuje najlepsze posunięcie silnika wyświetlanego na szachownicy:
  silnika powiązanego z głównym paskiem oceny lub, jeśli go nie ma, działającego
   w oknie silnika (jak w Lichess). Przy MultiPV wykonywane jest posunięcie
  z pierwszej linii. Ten sam skrót działa w oknach <a Engine>silnika</a>.
  </p>
  <p>
  <b>Uwaga</b>: mała litera dopasowuje się najpierw do pionka, więc
  [b] może oznaczać pionka albo gońca, ale jeśli wystąpi konflikt,
  trzeba użyć wielkiej litery [B] dla posunięcia gońcem.
  </p>
  
  <h4>Autouzupełnianie</h4>
  <p>
  W menu <b>Opcje / Preferencje  / Posunięcia</b> możesz włączyć lub wyłączyć <term>auto-uzupełnianie</term>
  posunięć.
  Przy auto-uzupełnianiu posunięcie zostanie wykonane, gdy tylko wpiszesz wystarczająco
  dużo znaków, aby odróżnić go od każdego innego legalnego posunięcia. Na przykład przy
  auto-uzupełnianiu wystarczy wpisać [n][f] zamiast
  [n][f][3] dla <b>Nf3</b> w pozycji początkowej.
  </p>
  
  <h3><name Null>Wprowadzanie posunięć zerowych</name></h3>
  <p>
  <a Annotating Null>Posunięcia zerowe</a> (puste) mogą być przydatne w wariantach, gdy
  chcesz pominąć posunięcie jednego z graczy. Posunięcie zerowe można wprowadzić myszą,
  zbijając króla drugim królem, wpisać z klawiatury „<b>--</b>” (naciskając
  dwukrotnie klawisz minusa) lub nacisnąć <b>Ctrl+Alt+0</b> (<menu>Edycja</menu> ,
  <menu>Posunięcie zerowe</menu>).
  </p>
  
  <h3><name Informant>Wprowadzanie popularnych symboli adnotacji</name></h3>
  <p>
  Możesz dodawać popularne <a NAGs>symbole adnotacji</a> z klawiatury
  w głównym oknie, bez używania okna <a Comment>edytora komentarzy</a>.
  Poniższa lista pokazuje, jakie symbole można dodać, oraz ich
  skróty klawiaturowe:
  <ul>
  <li> !  : [!][Return] </li>
  <li> ?  : [?][Return] </li>
  <li> !? : [!][?][Return] </li>
  <li> ?! : [?][!][Return] </li>
  <li> !! : [!][!][Return] </li>
  <li> ?? : [?][?][Return] </li>
  <li> </li>
  <li> +- : [+][-] </li>
  <li> +/-: [+][/] </li>
  <li> += : [+][=] </li>
  <li> =  : [=][Return] </li>
  <li> -+ : [-][+] </li>
  <li> -/+: [-][/] </li>
  <li> =+ : [=][+] </li>
  </ul>
  <b>Uwaga</b>: scidCommunity używa też niektórych z tych symboli do automatycznych
  adnotacji. W tym celu symbole te muszą być przypisane
  do określonej wartości pionka. Te wartości pionków można ustawić przez <b>Opcje / Preferencje / 
  Oceny Informatora</b>. Zauważ, że od czasu
  scidCommunity 4.0 wiele NAG-ów może być wyświetlanych symbolicznie, jeśli system
  poprawnie obsługuje UTF-8. Związek między liczbową wartością NAG
  a jej symbolicznym przedstawieniem w scidCommunity podany jest na stronie <a
  NAGs>Standardowe wartości NAG</a>, do której można przejść np. Ctrl-N
  z poziomu <a Comment>edytora komentarzy</a>
  </p>
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}


##########################
### Pomoc wyszukiwania:

set helpTitle(P,Searches) "Wyszukiwanie"
set helpText(P,Searches) {<h1>Wyszukiwanie w scidCommunity</h1>
  <p>
  scidCommunity może wykonywać wiele różnych typów wyszukiwania w bazie danych.
  Cztery główne typy wyszukiwania to:
  </p>
  <ul>
  <li><b>1)</b> wg bieżącej pozycji na szachownicy, </li>
  <li><b>2)</b> wg określonego materiału i wzorcach bierek, oraz </li>
  <li><b>3)</b> wg danych z nagłówka, takich jak gracze, wynik i data, oraz </li>
  <li><b>4)</b> wg tekstu w komentarzach do pozycji. </li>  </ul>
  <p>
  Piątym sposobem, pozwalającym wyszukiwać układy, których nie można opisać
  za pomocą czterech powyższych metod, jest <a CQL><b>CQL-język zapytań szachowych </b></a>.
  W oknie CQL (<b>Szukaj , CQL...</b>) możesz zbudować zapytanie z gotowych bloków
  lub wpisać szukaną pozycję albo posunięcie.
  </p>
  <p>
  Oprócz tego istnieje też automatyczny tryb wyszukiwania zwany
  <a Tree>oknem drzewa wariantów</a>, które jest opisane osobno.
  </p>
  
  <h3><name Filter>Filtr wyszukiwania</name></h3>
  <p>
  Wyszukiwanie w scidCommunity opiera się na koncepcji <term>filtra</term>.
  Filtr reprezentuje podzbiór bieżącej bazy danych; w każdej chwili
  każda partia jest albo włączona do filtra, albo z niego wykluczona.
  </p>
  <p>
  Przy każdym typie wyszukiwania możesz wybrać, czy chcesz ograniczyć
  istniejący filtr, dodać do niego wyniki, czy zignorować go i przeszukać całą bazę.
  Ten wybór pozwala budować złożone wyszukiwania krok po kroku.
  </p>
  <p>
  Każde okno wyszukiwania ma również pole <b>¬ Odwróć</b> obok tych trzech opcji.
  Powoduje ono, że wyszukiwanie zwraca partie, które nie spełniają jego kryteriów. Działa niezależnie od tego,
  którego przycisku wyszukiwania użyjesz. Pole jest automatycznie odznaczane w chwili rozpoczęcia
  wyszukiwania, aby nie odwrócić przypadkowo kolejnego wyszukiwania. W <a Searches StackStrip>zestawie wyników</a>
  wyszukiwania, które zachowujesz, oraz partie, które usuwasz z wyników, są wyświetlane razem
  nad listą partii.
  </p>
  <p>
  Możesz też skopiować wszystkie partie z filtra jednej bazy do innej,
  używając okna <a Switcher>przełącznika baz danych</a>.
  </p>
  <p>
  Przy wyszukiwaniu dokładnej pozycji, w oknie <a Tree>drzewa wariantów</a> lub 
  wg <b>materiał/wzorce</b>,
  zapamiętywany jest numer posunięcia pierwszej pasującej pozycji w każdej dopasowanej partii,
  więc po wczytaniu partii pasująca pozycja zostanie pokazana automatycznie.
  </p>
  <p>
  <b>Uwaga:</b> Większość wyszukiwań obejmuje tylko posunięcia w głównym wariancie partii, a nie w 
  wariantach pobocznych. Wyjątkiem jest wyszukiwanie <a Searches CommentsSearch>komentarzy</a>, które
  uwzględnia również komentarze w wariantach pobocznych.
  </p>
  
  <h3><name SearchSets>Zestawy wyników: wyszukiwanie w kilku bazach danych</name></h3>
  <p>
  Wyszukiwanie w jednej bazie danych zapisuje wynik w filtrze tej bazy. Każda baza danych ma własny filtr.
  Wyszukiwanie w kilku bazach nie ma jednego wspólnego filtra, dlatego jego wynik jest przechowywany jako <term>zestaw
  wyników</term>: zawiera on osobny filtr dla każdej bazy źródłowej, a także
  wybór partii, w którym przeprowadzono wyszukiwanie, oraz stos wyszukiwań,
  na podstawie których powstał. Karta <b>Zestawy wyników</b> w oknie
  dialogowym <b>Bazy danych...</b> wyświetla otwarte zestawy wyników, wraz
  z informacją o wyborze, z którego powstały, oraz o liczbie zawartych w nich partii.
  </p>
  <p>
  Wybranie zestawu wyników i naciśnięcie przycisku <b>Szukaj w tym zestawie wyników</b> powoduje, że następne
  wyszukiwanie w danym oknie zostanie przeprowadzone w jego obrębie. Wyszukiwanie rozpoczyna się od filtrów
  samego zestawu, więc zawęża jego wynik, a nie aktualną zawartość baz danych. Rezultatem jest nowy zestaw wyników,
  który zapamiętuje zestaw użyty do zawężenia. Naciśnięcie przycisku <b>Zamknij zestaw wyników</b> przywraca
  filtry zestawu. Partie pozostają w filtrach własnych baz danych, które
  również zostały wypełnione wynikami wyszukiwania.
  </p>
  <p>
  Zestawy wyników nigdy nie są zapisywane. Istnieją tylko do końca bieżącej sesji, a każdy z nich zajmuje
  jeden bajt na partię w każdej bazie źródłowej. Zamknięcie zestawu zwalnia tę pamięć. Wybór partii, na podstawie którego
  utworzono zestaw wyników, można zapisać jako ustawienie bazy danych i ponownie wybrać w innej sesji.
  Wyszukiwania zawarte w zestawie nie są  zapisywane, dlatego zestaw wyników otwarty później rozpoczyna działanie
  z pustym łańcuchem wyszukiwań.
  </p>
  <h3><name MergedGameList>Jedna lista dla każdego zestawu wyników</name></h3>
  <p>
  Opcja <b>Okna, Lista partii z wielu baz</b> otwiera listę obejmującą bazy danych użyte w ostatnim wyszukiwaniu.
  Każda baza zachowuje własny filtr, a lista przedstawia je w jednym uporządkowanym zestawieniu: przy każdym
  wierszu podana jest baza, z której pochodzi partia. Otwarcie partii wczytuje ją z tej bazy, niezależnie od tego,
  która baza jest aktualnie wybrana. Kliknięcie nagłówka kolumny umożliwiającej sortowanie (Baza danych, Białe,
  Czarne, jeden z rankingów, Wynik, Posunięcia, Data lub Turniej) porządkuje całą listę według tej kolumny,
  niezależnie od bazy. Kolumna Numer nie umożliwia sortowania, ponieważ numer partii ma znaczenie tylko w obrębie
  własnej bazy danych.
  </p>
  <p>
  Zestaw wyników to jedno okno dla jednego wyniku wyszukiwania: stos wyszukiwań zastosowany do baz danych objętych
  wyszukiwaniem. Dla każdego wyniku otwierane jest osobne okno. Drugie wyszukiwanie otwiera więc drugie okno,
  co pozwala porównywać dwa wyniki obok siebie. Jeśli wyszukiwanie zawęża zestaw wyników, którego okno jest już otwarte,
  okno to zostaje uaktywnione zamiast otwierania kolejnego. Tytuł okna zawiera jego własny numer,
  <i>Zestaw wyników 7</i> — zawężenie przenosi zestaw do nowszego wyniku, ale nie zmienia jego nazwy.
  Jeśli jest wystarczająco dużo miejsca, tytuł zawiera również nazwy baz, które obejmuje, np.
  <i>Zestaw wyników 7 · megabase +3</i>. Każde wyszukiwanie przedstawia swój wynik w ten sposób, niezależnie od okna,
  w którym zostało uruchomione. Dotyczy to również zapytań CQL, które zmieniają listę tak samo jak zwykłe
  zawężenie wyników.
  </p>
  <p>
  Opcja <b>Bazy danych</b> otwiera listę baz danych obejmowanych przez dany zestaw wyników. Jest to to samo
  okno dialogowe, którego wyszukiwanie używa do wyboru baz, ale bez karty Zestawy wyników; bazy należące
  do zestawu są już zaznaczone. Zaznaczenie bazy dodaje ją do zestawu, a usunięcie zaznaczenia — usuwa ją.
  W przypadku dodanej bazy wykonywane są wyszukiwania zapisane w zestawie, dzięki czemu dołącza ona
  z tym samym wynikiem, zamiast wnosić wszystkie swoje partie. Naciśnięcie przycisku <b>OK</b>
  zatwierdza zmiany zaznaczenia. Przycisk jest nieaktywny, dopóki zaznaczenie nie różni się od aktualnego
  składu zestawu. Zamknięcie bazy usuwa ją ze wszystkich zestawów wyników, które ją obejmowały.
  Pozostałe bazy nadal są na ich listach.
  Zamknięcie ostatniej bazy zamyka zestaw wyników i jego okno.
  </p>
  <p>
  Lista jest tworzona strona po stronie na podstawie posortowanych list poszczególnych baz danych, dlatego
  wyświetlenie strony pod koniec dużej bazy kosztuje tyle samo co na jej początku, a dane nie są kopiowane.
  Selektor stron obok przycisków Poprzednia i Następna pozwala wybrać liczbę partii na stronie:
  <b>Automatycznie</b> dopasowuje listę do aktualnego rozmiaru okna i reaguje na jego zmianę,
  <b>Wszystkie partie</b> umieszcza cały wynik na jednej stronie, a <b>Własne</b> pozwala podać liczbę.
  Wybrany tryb jest zapamiętywany osobno dla każdego okna i przy każdym uruchomieniu programu.
  Szerokość kolumn odpowiada najszerszej wartości na danej stronie i nigdy nie jest mniejsza
  niż szerokość nagłówka. Przeciągnięcie krawędzi kolumny ustawia jej szerokość aż  do następnego  wyszukiwania.
  </p>
  <p>
  Wynik wyszukiwania przeprowadzonego w kilku bazach jest wyświetlany tutaj, zamiast otwierania osobnej listy
  partii dla każdej z nich. Jest to ustawienie domyślne. Wyłączenie opcji <b>Okna, Domyślnie jedna lista
  </b> przywraca osobną listę partii dla każdej bazy. Kliknięcie wiersza prawym przyciskiem myszy wyświetla
  menu umożliwiające wczytanie partii, skopiowanie wybranych partii do schowka w formacie PGN, wyeksportowanie
  ich do pliku oraz usunięcie lub przywrócenie usuniętych partii. Każda z tych operacji jest wykonywana w bazie,
  z której pochodzi dany wiersz, a nie w aktualnie wybranej bazie.
  </p>
  
  <h3><name StackStrip>Stos nad listą partii zestawu wyników</name></h3>
  <p>
  Nad listą partii znajduje się jeden wiersz: przycisk <b>Bazy danych</b> zestawu wyników, łańcuch wyszukiwań,
  na podstawie którego powstał wynik, oraz przycisk <b>Edytuj stos...</b> po prawej stronie.
  </p>
  <p>
  <img help_stack-strip>
  </p>
  <p>
  Łańcuch jest przedstawiony jako wyszukiwania, które go utworzyły. Wyszukiwanie łączy się
  z poprzednimi za pomocą operatora <b>AND</b> — wynik obejmuje partie znalezione przez oba
  wyszukiwania — albo <b>OR</b> — wynik obejmuje partie znalezione przez którekolwiek z nich.
  Trzecia opcja w oknie wyszukiwania, <b>IGNORE</b>, pomija filtr, od którego rozpoczęto wyszukiwanie:
  rozpoczyna nowy filtr, a utworzony w ten sposób krok rozpoczyna nowy łańcuch. Grupy ujęte w nawiasy
  są przedstawiane z nawiasami.
  </p>
  <p>
  Każdy krok wyszukiwania ma po lewej stronie znak <b>¬</b>: wyszarzony,
  gdy wyszukiwanie znajduje szukane partie, i wyraźny, gdy krok jest
  odwrócony i obejmuje partie, których wyszukiwanie nie znalazło. Kliknięcie znaku odwraca ten krok,
  nie zmieniając pozostałych. Łańcuch jest ponownie wykonywany od tego miejsca, a zestaw wyników
  ponownie wyświetla cały łańcuch. Liczba obok wyszukiwania informuje, ile partii pozostało po jego wykonaniu.
  Pozostała część elementu stanowi panel sterowania łańcuchem: kliknięcie przenosi zestaw wyników
  do danego kroku, znak <b>×</b> usuwa go, a kliknięcie operatora zmienia
  operator następnego wyszukiwania z AND na OR lub odwrotnie.
  </p>
  <p>
  Każdy krok jest łączony z dotychczasowym wynikiem łańcucha za pomocą operatora znajdującego się przed nim.
  Pierwszy krok jest łączony bezpośrednio z bazami danych. Ten operator można ustawić w wierszu
  lub w oknie dialogowym, tak samo jak pozostałe. Operator <b>OR</b> przed pierwszym wyszukiwaniem dodaje
  do jego wyniku wszystkie partie z baz danych, więc zestaw wyników pokazuje każdą dostępną partię:
  wyszukiwanie niczego nie zawęziło. Tak właśnie działa w tym miejscu
  operator OR, co sygnalizuje również zestaw wyników. Jeśli zamierzasz
  zawęzić wynik, użyj operatora <b>AND</b>.
  </p>
  <p>
  Partie ręcznie usunięte z wyniku również tworzą krok łańcucha,
  przedstawiany jako <b>⊖ n partii</b>. Znak ten jest tylko oznaczeniem,
  a nie elementem sterującym — usunięcia nie można odwrócić. Wskazane partie pozostają usunięte.
  </p>
  <p>
  Jeśli łańcuch jest dłuższy niż wiersz, wyświetlane są tylko te wyszukiwania, które się w nim mieszczą,
  a przed nimi pojawia się informacja <b>… n wcześniejszych</b>. Kliknięcie tej informacji
  otwiera cały łańcuch, ponieważ pominięte wyszukiwania nie mają już dostępnych elementów sterujących.
  </p>
  <p>
  <img help_edit-stack>
  </p>
  <p>
  Okno dialogowe wyświetla łańcuch, a dwie kolumny obok wierszy zawierają osobne elementy sterujące:
  kliknięcie <b>AND/OR</b> zmienia operator, a kliknięcie <b>¬</b> odwraca dane wyszukiwanie.
  Wyszukiwanie wybiera się kliknięciem. Następnie opcja <b>Operator</b> przypisuje mu operator
  AND lub OR, <b>¬ Dopasuj odwrotnie</b> odwraca jego wynik, a opcja <b>Usuń</b> lub klawisz Delete usuwa je.
  Strzałki przesuwają je o jedną pozycję w górę lub w dół wśród wyszukiwań, z którymi jest
  połączone — taki sam efekt daje przeciągnięcie. Zaznacz dwa sąsiadujące
  wyszukiwania i naciśnij <b>Grupuj</b>, aby ująć je w nawiasy, albo <b>Rozdziel</b>,
  aby usunąć nawiasy. Pole <b>Daje wynik</b> pokazuje łańcuch jako jedno wyrażenie, a następnie wynik,
  jaki uzyskano by po  naciśnięciu przycisku <b>Zastosuj i uruchom ponownie</b>.
  Usunięcie ostatniego wyszukiwania nie wymaga ponownego przeszukiwania, natomiast
  każda inna zmiana powoduje ponowne wyszukiwanie od
  zmienionego miejsca.
  </p>
  <p>
  Opcja <b>Neguj stos</b>, znajdująca się pod wyrażeniem, odwraca cały łańcuch: każdy krok
  wyszukiwania zostaje odwrócony, a operatory zamienione miejscami. Dzięki temu łańcuch,
  który obejmował partie spełniające wszystkie warunki wyszukiwania, zaczyna obejmować partie,
  które nie spełniają przynajmniej jednego z nich — czyli te, które stos odrzucił. Zmiana obejmuje
  zarówno wyrażenia w nawiasach, jak i poza nimi. Wynik jest widoczny w wyrażeniu, zanim
  zostanie zastosowany. <b>Ręcznie usunięte partie pozostają usunięte</b>: zostały usunięte
  pojedynczo, a nie za pomocą wyszukiwania. Ponowne naciśnięcie <b>Neguj stos</b> przywraca pierwotną postać łańcucha.
  </p>
  <p>
  Okno wyszukiwania pozwala ustawić takie samo odwrócenie dla wyszukiwania, które ma zostać uruchomione.
  Pole <b>¬ Odwróć</b>, znajdujące się obok opcji <b>AND</b>, <b>OR</b> i <b>IGNORE</b>,
  odwraca wynik tego wyszukiwania, niezależnie od tego, który z dwóch przycisków wyszukiwania zostanie użyty.
  Pole jest automatycznie odznaczane po rozpoczęciu wyszukiwania, aby następne nie zostało
  odwrócone. Opis operatorów i tego pola znajduje się w sekcji
  <a Searches Filter>Filtr wyszukiwania</a>.
  </p>
 
  <h3><name AllDatabases>Wybór baz danych do przeszukania</name></h3>
  <p>
  W górnej części każdego okna wyszukiwania znajduje się przycisk <b>Bazy danych...</b> oraz informacja
  o tym, co zostanie przeszukane. Przycisk otwiera okno wyboru, które wyświetla wszystkie bazy danych
  z katalogu baz: Scid 4, Scid 5 i pliki PGN, zarówno otwarte, jak i zamknięte,
  a także już otwarte bazy oraz schowek. W kolumnie <b>Status</b> widnieje <b>Otwarta #%s</b> dla
  bazy znajdującej się w określonym miejscu na liście baz, np. 3. Numer ten jest używany w menu
  <b>Baza danych</b> i skrócie <b>Ctrl+3</b>. Dla zamkniętych baz wyświetlany jest status <b>Zamknięta</b>.
  Baza, która nie jest otwarta, zostanie otwarta po naciśnięciu przycisku
  <b>Szukaj</b>, a nie podczas przeglądania listy. Kolumna <b>Plik</b>
  określa format bazy. Dlatego kopie tej samej bazy w formatach Scid 4 i Scid 5 są wyświetlane
  w osobnych wierszach. Plik PGN jest traktowany jak każda inna baza, ale nie ma indeksu,
  który można odczytać przed jego otwarciem, więc liczba partii pozostaje niewidoczna do czasu
  otwarcia pliku podczas wyszukiwania. Kolumna <b>Katalog</b> wskazuje położenie pliku
  w katalogu baz danych. Okno wyboru otwiera się na oknie, z którego zostało wywołane.
  Po zamknięciu ponownie aktywne jest okno wywołujące.
  </p>
  <p>
  Zaznacz dowolną liczbę baz danych. Wyszukiwanie zostanie przeprowadzone w każdej z nich,
  z uwzględnieniem jej własnego filtra. Wybrana opcja <b>AND</b>, <b>OR</b> lub <b>IGNORE</b>
  jest stosowana osobno do każdej bazy, dzięki czemu partie z różnych baz nigdy nie są ze sobą mieszane.
  Opcja <b>Wszystkie otwarte bazy danych</b> zaznacza wszystkie aktualnie otwarte bazy, a <b>Wyczyść</b>
  usuwa wszystkie zaznaczenia. Przycisk OK jest nieaktywny, gdy nie zaznaczono żadnej bazy.
  Wyszukiwanie w kilku bazach nie ma jednej listy partii, do której mógłby trafić jego wynik,
  dlatego jest on przechowywany jako zestaw wyników z własną listą partii. Przycisk <b>Szukaj (nowy filtr)</b>
  tworzy taki zestaw i pozostawia filtry poszczególnych baz bez zmian. Zwykły przycisk wyszukiwania
  kopiuje natomiast wynik do filtra każdej bazy, dzięki czemu pojawia się
  on na jej liście partii.
  </p>
  <p>
  Wiersz <b>Zapisane wyszukiwanie</b> nad listą umożliwia zapisanie wyboru baz
  pod określoną nazwą i jego późniejsze przywrócenie. Domyślna nazwa składa się z nazw wybranych
  baz połączonych znakiem „ + ”. Zapisanie pod nazwą, która już istnieje, zastępuje poprzednie
  ustawienie. Przycisk <b>Usuń</b> usuwa zapisane ustawienie. Ostatni wybór zostanie przywrócony
  przy następnym otwarciu okna wyszukiwania, niezależnie od tego, czy obejmował jedną bazę, czy kilka.
  </p>
  <p>
  Wyniki wyszukiwania w danej bazie są udostępniane dopiero po zakończeniu
  wyszukiwania w tej bazie. Jeśli wyszukiwanie zakończy się błędem lub
  naciśniesz <b>Stop</b>, bazy już przeszukane zachowają nowe filtry, a pozostałe — dotychczasowe.
  Wiersz nad przyciskami informuje, która baza jest aktualnie przeszukiwana. W razie błędu wyszukiwania
  (ale nie po naciśnięciu <b>Stop</b>) lub problemów z otwarciem bazy wyświetlana jest
  informacja o liczbie baz, które nie zostały przeszukane.
  </p>
  <p>
  Okno wyboru baz i operacje na filtrach działają tak samo w oknach
  wyszukiwania pozycji na szachownicy, nagłówków, posunięć, <a CQL>CQL</a> i materiału. Okno
  <a Searches CommentsSearch>Szukaj w komentarzach</a> ma własny selektor, ale nie obsługuje operacji
  na filtrach, ponieważ wyszukiwanie w komentarzach wyświetla znalezione partie zamiast zmieniać filtr.
  Wyniki zachowują informację o bazie, w której zostały znalezione.
  Jeśli baza zmieniła później numerację partii, próba przejścia do takiego
  wyniku wyświetli odpowiedni komunikat zamiast otwierać inną partię.
  </p>

  <h3><name DatabaseMemory>Pamięć zajmowana przez otwarte bazy danych</name></h3>
  <p>
  Nie ma ograniczenia liczby otwartych baz danych. Okno <a Switcher>Przełącznik baz danych</a>
  (<b>Ctrl+D</b>) pokazuje, ile pamięci zajmuje każda z nich. Ta sama informacja jest wyświetlana obok
  każdej otwartej bazy w oknie wyboru. Otwarta baza przechowuje cały indeks
  w pamięci — około 56 bajtów na partię, czyli mniej więcej 170 MB dla trzech milionów partii,
  nie licząc nazw i filtrów. Każdy filtr zajmuje dodatkowy bajt na partię. Jeśli zaczyna brakować pamięci,
  zamknij bazy, nad którymi aktualnie nie pracujesz. Okno wyboru otworzy je ponownie,
  gdy będą potrzebne do wyszukiwania.
  </p>
  
  <h3><name Board>Wyszukiwanie: bieżąca pozycja na szachownicy</name></h3>
  <p>
  To wyszukiwanie znajduje partie zawierające aktualnie wyświetlaną pozycję,
  ignorując prawa do roszady i <i>bicie w przelocie</i>.
  </p>
  <p>
  Dostępne są cztery typy wyszukiwania wg bieżącej pozycji. Wszystkie cztery wymagają,
  aby pozycja miała dokładnie ten sam materiał i tę samą stronę na posunięciu.
  Typy to:
  <ul>
  <li> [1] Dokładna pozycja (wszystkie bierki na tych samych polach), </li>
  <li> [2] Piony (struktura pionów musi się zgadzać dokładnie, ale inne figury
  mogą być gdziekolwiek), </li>
  <li> [3] Kolumny (liczba białych i czarnych pionów na każdej kolumnie musi się zgadzać
  dokładnie, ale inne figury mogą być gdziekolwiek), oraz </li>
  <li> [4]Dowolna (ten sam materiał :piony i figury mogą być gdziekolwiek). </li>
  </ul>
  <p>
  Wyszukiwanie wg pionów jest przydatne do studiowania debiutów wg struktury pionów,
  a wyszukiwanie wg kolumn i materiału jest przydatne do znajdowania podobnych pozycji
  w końcówce.
  </p>
  <p>
  Aby wyszukać dowolną pozycję, można ją najpierw ustawić
  (z menu <menu>Edycja: Ustaw pozycję...</menu>), a następnie
  rozpocząć wyszukiwanie.
  </p>
  <p>
  Można również włączyć wyszukiwanie w wariantach
  (zamiast sprawdzać tylko
  rzeczywiste posunięcia w partii), zaznaczając pole <b>Szukaj w wariantach</b>, ale może to
  znacznie spowolnić wyszukiwanie, jeśli baza jest duża i ma wiele partii z wariantami.
  </p>
  
  <h3><name Moves>Wyszukiwanie: Posunięcia...</name></h3>
  <p>
  To wyszukiwanie znajduje partie, których główna linia zawiera określoną
  sekwencję posunięć w podanej kolejności. Wpisz posunięcia w notacji SAN,
  oddzielając je spacjami: <b>e4 e5 Nf3</b> znajdzie wszystkie partie rozpoczynające się od
  tych trzech posunięć. Możesz też wkleić zapis partii — numery posunięć są ignorowane,
  więc <b>1. e4 e5 2. Nf3</b> oznacza to samo wyszukiwanie.
</p>
<p>
  Sekwencja może zaczynać się w dowolnym miejscu partii, nie tylko od pierwszego posunięcia.
  Użyj <b>?</b>, aby oznaczyć dowolne posunięcie: <b>d4 ? c4</b> znajdzie partie, w których
  pierwsze trzy posunięcia to posunięcie pionem hetmańskim, dowolna odpowiedź i c4.
</p>
<p>
  Oznaczenia szacha i mata są opcjonalne, a wielkość liter nie ma znaczenia:
  <b>Qh4</b>, <b>qh4</b> i <b>Qh4+</b> pasują do posunięcia <b>Qh4#</b>.
  Zaznacz opcję <b>Ostatnie posunięcie daje mata</b>, aby znaleźć tylko
  partie, w których ostatnie posunięcie sekwencji kończy się matem.
</p>
<p>
  Opcja <b>Strona na posunięciu</b> określa, kto wykonuje pierwsze posunięcie sekwencji: białe,
  czarne lub dowolna strona. Znalezione partie są wyświetlane na liście partii, która otwiera
  się na pozycji, z której wykonywane jest pierwsze pasujące posunięcie.
</p>
  
  <h3><name Material>Wyszukiwanie: materiał/wzorce</name></h3>
  <p>
  To wyszukiwanie jest przydatne do znajdowania tematów końcówek lub środkowej gry.
  Możesz określić minimalną i maksymalną liczbę każdego typu materiału
  oraz znajdować wzorce takie jak goniec na f7 albo pion na linii f.
  </p>
  <p>
  Dostępnych jest wiele typowych ustawień materiałowych i wzorców, takich
  jak np. końcówki wieża kontra pion albo izolowane piony hetmańskie.
  </p>
  <p>
  <b>Wskazówki:</b><br>
  Szybkość wyszukiwania wzorców może się bardzo różnić. Możesz skrócić czas
  wyszukiwania, rozsądnie ustawiając ograniczenia. Na przykład, jeśli dla końcówki
  ustawisz minimalny numer posunięcia na 20, można pominąć wszystkie partie,
  które kończą się przed 20. posunięciem.
  </p>
 
 
  <h3><name CommentsSearch>Szukaj w komentarzach...</name></h3>
  <p>
  To wyszukiwanie znajduje partie, w których komentarz do pozycji zawiera
  wpisany tekst. Przeszukiwane są komentarze w partiach z filtra bazy danych
  wskazanej w tytule okna — jednej bazy lub wszystkich otwartych baz, wybranych
  za pomocą listy wyboru baz danych. Uwzględniane są również komentarze wewnątrz wariantów.
  </p>
  <p>
  Wyniki zawierają nazwę bazy danych, numer partii, nazwiska graczy,
  posunięcie i fragment komentarza. Dwukrotne kliknięcie wyniku przełącza
  na bazę, w której go znaleziono, jeśli to konieczne. Dwukrotnie kliknij
  wynik (lub zaznacz go i naciśnij Enter), aby wczytać partię i wyświetlić
  pozycję z pasującym komentarzem, gotową do porównania z obrazem lub diagramem.
  </p>
  <p>
  Przycisk <b>Copy </b> (lub standardowy skrót kopiowania) kopiuje
  kolumny <b>Partia</b>, <b>Białe</b>, <b>Czarne</b> i <b>Posunięcie</b>
  zaznaczonego wyniku jako tekst rozdzielony tabulatorami, gotowy do wklejenia
  do arkusza kalkulacyjnego lub innego programu.
  </p>
  <p>
  Wielkość liter ASCII nie ma znaczenia podczas wyszukiwania. Niemieckie znaki, takie jak ä, ö i ü, są
  porównywane dokładnie tak, jak zapisano je w bazie danych.
  </p>
  
  <h3><name Header>Wyszukiwanie: nagłówek</name></h3>
  <p>
  To wyszukiwanie można wykorzystać do znalezienia cech partii zapisanych
  w nagłówku (takich jak data, wynik, nazwiska, flagi i rankingi), więc
  nie wymaga odczytywania żadnych posunięć.
  </p>
  <p>
  Aby partia pasowała do wyszukiwania w nagłówku, <b>wszystkie</b> pola,
  które podasz, muszą się zgadzać.
  </p>
  <p>
  Pola nazw (Białe, Czarne, Turniej, Miejsce i Runda) dopasowują się do dowolnego tekstu
  wewnątrz nazwy, bez rozróżniania wielkości liter i ignorując spacje.
  </p>
  <p>
  Można przeprowadzić wyszukiwanie z rozróżnianiem wielkości liter i symbolami wieloznacznymi
  dla pól Białe, Czarne, Turniej, Miejsce i Runda (gdzie <b>?</b> oznacza jeden znak, a
  <b>*</b> oznacza zero lub więcej znaków), wpisując
  szukany tekst w podwójnych cudzysłowach. Na przykład wyszukanie miejsca <b>USA</b>
  znajdzie amerykańskie miasta, a także <b>Lausanne SUI</b>, co prawdopodobnie
  nie jest tym, czego chciałeś! Wyszukanie miejsca <b>"*USA"</b> (pamiętaj o
  użyciu podwójnych cudzysłowów) dopasuje tylko miasta w Stanach Zjednoczonych.
  </p>
  <p>
  Jeśli szukasz konkretnego gracza (lub pary przeciwników) jako Białego
  lub Czarnego i nie ma znaczenia, jakim kolorem grali, wybierz opcję
  <b>Ignoruj kolory</b>.
  </p>
  <p>
  Dodatkowo można wyszukiwać Komentatora bez rozróżniania wielkości liter. Zauważ,
  że ta funkcja wymaga, aby pole nagłówka <b>Komentator</b> było
  ustawione prawidłowo. Pole wyboru <menu>tylko partie z adnotacjami</menu> działa jako
  logiczny OR dla flag <b>Komentarze, Warianty,
  Adnotacje</b>, to znaczy może być użyte do wybrania tylko tych partii, które
  posiadają jakikolwiek rodzaj adnotacji.
  </p>
  <p>
  Na koniec, wyszukiwanie nagłówka może służyć do znajdowania dowolnego tekstu
  (z uwzględnieniem wielkości liter i bez symboli wieloznacznych)
  w formacie <a PGN>PGN</a>
  każdej partii. Możesz podać do trzech fraz tekstowych i wszystkie
  muszą wystąpić w partii, aby została dopasowana. To wyszukiwanie jest bardzo
  przydatne do szukania w komentarzach lub dodatkowych tagach partii (takich
  jak <b>lost on time</b> albo <b>Annotator</b>) albo w sekwencji posunięć,
  np. <b>Bxh7+</b> i <b>Kxh7</b> dla poświęcenia gońca na h7, które zostało
  przyjęte. Jednak tego typu wyszukiwanie może być <i>bardzo</i> wolne,
  ponieważ wszystkie partie spełniające inne kryteria muszą zostać przeszukane pod kątem tych fraz.
  Dlatego warto ograniczać takie wyszukiwania tak mocno, jak to możliwe.
  Oto kilka przykładów. Aby znaleźć partie z promocją na wieżę, wyszukaj <b>=R</b>
  i ustaw też flagę <b>Promotions</b> na Tak. Podczas wyszukiwania tekstu,
  który pojawia się w komentarzach, ustaw flagę <b>Comments</b> na Tak.
  Jeśli szukasz posunięć <b>Bxh7+</b> i <b>Kxh7</b>, możesz na przykład
  zawęzić wyszukiwanie do partii z wynikiem 1-0 i co najmniej 40 półposunięciami
  albo najpierw wykonać wyszukiwanie materiałowe/wzorcowe, aby znaleźć partie,
  w których biały goniec idzie na h7.
  </p>
  <p>
  <b>Uwaga</b>: jeśli wykonywane jest wyszukiwanie wg kodu <a ECO>ECO</a>,
  partie bez przypisanego kodu ECO są pomijane.
  </p>
  
  <h3><name Settings>Zapisywanie ustawień wyszukiwania</name></h3>
  <p>
  Okno wyszukiwania nagłówków zawiera przycisk <term>Zapisane wyszukiwania</term>,
  który pozwala zapisywać i wczytywać nazwane konfiguracje wyszukiwania. Kliknij
  <b>Zapisane wyszukiwania</b> i wybierz <b>Zapisz</b>, aby zapisać bieżące ustawienia wyszukiwania
  pod wybraną nazwą. Zapisane wyszukiwanie można wczytać lub usunąć z tego samego menu
  <b>Zapisane wyszukiwania</b>. Konfiguracje są przechowywane w ustawieniach scidCommunity
  i pozostają dostępne między sesjami. Wczytanie zapisanej konfiguracji zastępuje
  wszystkie pola wyszukiwania. Pola, których nie obejmuje dana konfiguracja, zostaną
  wyczyszczone, a nie pozostawione z poprzednimi wartościami.
</p>
  
  <h3>Czasy wyszukiwania i pomijane partie</h3>
  <p>
  Większość wyszukiwań wyświetla komunikat pokazujący czas wykonania i liczbę
  partii, które zostały <term>pominięte</term>. Pominięta partia to taka,
  którą można wykluczyć z wyszukiwania bez dekodowania żadnych jej posunięć,
  na podstawie informacji zapisanych w indeksie. Więcej informacji znajdziesz na
  stronie pomocy o <a Formats>formatach plików</a>.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}


#################
### Pomoc Clipbase:

set helpTitle(P,Clipbase) "Clipbase-schowek"
set helpText(P,Clipbase) {<h1>Baza danych Clipbase-schowek</h1>
  <p>
  Oprócz otwartych baz danych scidCommunity udostępnia
  bazę <term>clipbase-schowek</term>, która jest podobna do każdej innej bazy,
  z tą różnicą, że istnieje tylko w pamięci i nie ma plików do trwałego przechowywania.
  </p>
  <p>
  Clipbase jest przydatna jako baza tymczasowa do scalania
  wyników wyszukiwań z więcej niż jednej bazy lub do traktowania
  wyników wyszukiwania jako osobnej bazy danych.
  </p>
  <p>
  Na przykład załóżmy, że chcesz przygotować się do partii z przeciwnikiem i przeszukałeś
  bazę tak, że <a Searches Filter>filtr</a> zawiera tylko partie, w których
  przeciwnik grał białymi.
  Możesz skopiować te partie do clipbase (przeciągając z tej bazy
  do clipbase w oknie <a Switcher>przełącznika baz danych</a>),
  przełączyć się na bazę clipbase, a potem otworzyć
  <a Tree>okno drzewa wariantów</a>, aby przeanalizować repertuar tego gracza.
  </p>
  <p>
  Zauważ, że możesz skopiować partie z filtra jednej bazy bezpośrednio do innej
  otwartej bazy (bez używania clipbase jako pośredniego
  miejsca) za pomocą okna <a Switcher>przełącznika baz danych</a>.
  </p>
  <p>
  Zauważ, że clipbase <i>nie może</i> zostać zamknięta; wybranie
  polecenia <menu>Baza danych/Zamknij</menu> podczas pracy w clipbase jest równoważne
  z <menu>Edycja/Usuń wszystkie partie ze schowka</menu>, które czyści clipbase.
  </p>
  <p>
  Clipbase ma w dowolnym momencie limit 100 000 partii, ponieważ istnieje
  tylko w pamięci.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

#################################
### Warianty i komentarze:

set helpTitle(P,Annotating) "Komentowanie partii"
set helpText(P,Annotating) {<h1>Komentowanie partii</h1>
  <p>
  scidCommunity umożliwia dodawanie komentarzy do partii. Po każdym
  posunięciu można dodać trzy rodzaje adnotacji: symbole, komentarz i
  warianty. Ta sekcja opisuje dodawanie adnotacji ręcznie. Aby skorzystać
  z adnotacji wspomaganych przez silnik, użyj funkcji <a ReviewGameButton>Analiza partii</a>
  (jedna partia) lub <a BatchAnnotate>Adnotacja zbiorcza</a> (wybrane partie).
  Ich opcje znajdują się w <a ReviewSettings>Ustaw parametry analizy</a>.
  Dawne okno dialogowe adnotacji zostało wycofane.
  </p>
  
  <h3>Symbole i komentarze</h3>
  <p>
  Symbole służą do oznaczania oceny pozycji (takiej jak
  "+-" albo "=") lub wskazywania dobrych ("!") i złych ("?") posunięć, natomiast
  komentarze mogą zawierać dowolny tekst. Aby dodać symbole i komentarze do partii, użyj
  okna <a Comment>Edytora komentarzy</a>.
  Istnieje też strona pomocy z listą <a NAGs>standardowych wartości symboli NAG</a>.
  </p>
  <p>
  Zauważ, że każde posunięcie może mieć więcej niż jeden symbol adnotacji,
  ale tylko jeden komentarz. Komentarz przed pierwszym posunięciem partii jest wyświetlany jako tekst
  przed rozpoczęciem partii.
  </p>
  
  <h3><name Vars>Warianty</name></h3>
  <p>
  <term>Warianty</term> to alternatywna sekwencja
  posunięć w określonym miejscu partii. Warianty mogą zawierać
  komentarze, a nawet rekurencyjnie mieć podwarianty. Przyciski
  nad szachownicą z symbolem "<b>V</b>" oraz polecenia w
  menu <menu>Edycja</menu> mogą być używane do tworzenia, nawigacji i edycji
  wariantów.
  </p>
  
  <h4>Skróty klawiaturowe</h4>
  <p>
  Gdy posunięcie ma warianty, są one wyświetlane w oknie informacji o partii.
  Pierwszy jest oznaczony jako <b>v1</b>, drugi jako <b>v2</b> itd.
  Możesz kliknąć wariant, aby go wybrać, lub nacisnąć klawisz "<b>v</b>".
  W drugim przypadku otworzy się okno <term>Warianty</term>, w którym można
  wybrać wariant za pomocą klawiszy strzałek. Włączenie opcji
  Preferencje / Posunięcia / Pokaż okno wariantów powoduje automatyczne
  otwieranie tego okna za każdym razem, gdy podczas przeglądania partii
  za pomocą klawiszy strzałek napotkane zostanie posunięcie z wariantami.
  W oknie wariantów można wybrać wariant klawiszami strzałek w górę i w dół,
  a następnie nacisnąć Enter lub kliknąć go myszą. Każdy wiersz okna
  pokazuje posunięcie rozpoczynające dany wariant oraz kolejne posunięcia.
  Gdy w oknie informacji o partii włączona jest opcja
  <b>Ukryj następne posunięcie</b>, wyświetlane jest tylko pierwsze
  posunięcie. Dzięki temu wybór wariantu nie zdradza dalszego przebiegu.
  Pozwala to przeglądać partię wyłącznie za pomocą klawiszy strzałek.
  Aby opuścić wariant, naciśnij klawisz "<b>z</b>".
  Na początku wariantu można też użyć klawisza
  strzałki w górę.
  </p>
  <p>
  Zauważ, że jeśli partia ma warianty, można też wejść do wariantu, po prostu
  wykonując jego posunięcie. Aby jawnie dodać nowy wariant zaczynający się od tego
  samego posunięcia
  (np. w celu uproszczenia głęboko zagnieżdżonych drzew wariantów), naciśnij Ctrl-A,
  aby jawnie dodać wariant, i dopiero potem wykonaj posunięcia.
  </p>
  <p>
  Ustawienie <b>Opcje / Posunięcia / Pokaż strzałki wariantów </b> może służyć do
  wyświetlania istniejących wariantów na głównej szachownicy. Może to być
  szczególnie pomocne na komputerach z małymi ekranami (netbooki)
  i/lub w połączeniu z wyłączeniem zarówno okna PGN, jak i okna
  Informacji o partii <b>(Okna / Pokaż informacje o partii)</b>.
  </p>
  
  <h3><name Null>Posunięcia zerowe</name></h3>
  <p>
  Czasami przydatne może być pominięcie posunięcia jednej strony w wariancie.
  Na przykład możesz chcieć dodać posunięcie 14.Bd3 do
  wariantu i zaznaczyć, że grozi 15.Bxh7+ Kxh7 16.Ng5+ z
  atakiem. Możesz to zrobić, wstawiając <term>posunięcie zerowe</term>
  między 14.Bd3 a 15.Bxh7+ w powyższym przykładzie. Posunięcie zerowe
  jest wyświetlane jako "<b>--</b>" i można je wstawić myszą,
  wykonując nielegalne posunięcie zbicia jednego króla drugim, albo z
  klawiatury, wpisując "<b>--</b>" (dwa minusy).
  </p>
  <p>
  Zauważ, że posunięcia zerowe nie są częścią standardu <a PGN>PGN</a>, więc jeśli
  eksportujesz partie z posunięciami zerowymi do pliku <a PGN>PGN</a>, scidCommunity
  udostępni (między innymi opcjami eksportu) możliwość zachowania posunięć zerowych
  albo zamiany ich na komentarze dla zgodności z innym oprogramowaniem.
  Więcej informacji znajdziesz na stronie pomocy <a Export>Eksportowanie</a>.
  </p>
  <p>
  Zauważ też, że scidCommunity potrafi obsługiwać posunięcie <term>Z0</term>
  jako posunięcie zerowe — to oznaczenie jest popularne w niektórych komercyjnych
  aplikacjach szachowych.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

###############################
### Okno edytora komentarzy:

set helpTitle(P,Comment) "Okno edytora komentarzy"
set helpText(P,Comment) {<h1>Okno edytora komentarzy</h1>
  <p>
  Okno edytora komentarzy pozwala dodawać lub edytować komentarze i
  symbole adnotacji dla posunięć w aktywnej partii szachowej.
  </p>
  
  <h3>Symbole adnotacji</h3>
  <p>
  scidCommunity używa <aPGN>standardu PGN</a> do symboli adnotacji,
  akceptując wartości <a NAGs>NAG (numeric annotation glyph)</a>
  do adnotacji. Niektóre z najczęstszych symboli (takie jak "!" albo
  "+-") są wyświetlane jako symbole i mają przycisk w oknie
  edytora komentarzy do szybkiego wprowadzania. Dla innych symboli można wpisać
  odpowiednią numeryczną wartość NAG, czyli liczbę od 1 do 255. Na
  przykład wartość NAG 36 oznacza „Białe mają inicjatywę” i będzie wyświetlana jako "$36"
  w tekście <a PGN>PGN</a> partii. Jeśli Twój system
  poprawnie obsługuje UTF-8, wiele symboli NAG może być wyświetlanych
  jako ich <a NAGs>Symbole NAG</a>.
  </p>
  <p>
  Zobacz stronę pomocy o <a NAGs>wartościach NAG</a>, aby poznać wartości NAG zdefiniowane
  przez standard <a PGN>PGN</a>. Do tej strony można przejść z
  edytora komentarzy, naciskając Ctrl-N.
  </p>
  <p>
  <b>Wskazówka:</b> Możesz dodawać popularne symbole oceny posunięć (!, ?,
  !!, ??, !? i ?!) bezpośrednio w głównym oknie, bez używania
  okna edytora komentarzy, wpisując symbol i naciskając
  [Return]. Jest to szczególnie przydatne, jeśli <a
  Moves>wprowadzasz posunięcia szachowe</a> za pomocą klawiatury. Zauważ też, że
  menu kontekstowe <a PGN>okna PGN</a> oferuje wiele z najczęstszych
  symboli do bezpośredniej adnotacji.
  </p>
  
  <h3>Komentarze</h3>
  <p>
  Komentarze można edytować, wpisując tekst w udostępnionym oknie
  i używając przycisków Clear, Revert oraz Store. Nie trzeba naciskać
  przycisku Store, aby zaktualizować komentarz; jest on aktualizowany
  automatycznie, gdy tylko opuścisz okno edytora komentarzy, np. przechodząc
  do innego okna lub karty.
  </p>
  <p>
  Możesz poruszać się po posunięciach partii bezpośrednio z poziomu
  edytora komentarzy, naciskając Alt oraz lewą/prawą strzałkę. Aby
  przejść od wpisu NAG do pola swobodnego tekstu, można użyć Alt-N,
  co przyspiesza nawigację.
  </p>
  <p>
  Skrót <b>Ctrl+E</b> przechodzi do komentarza bieżącego posunięcia: otwiera
  Edytor komentarzy, jeśli jest zamknięty, wyświetla go, jeśli jest ukryty
  za inną kartą lub oknem, i ustawia kursor w polu tekstowym komentarza.
  Istniejący komentarz zostaje zaznaczony, więc wpisanie tekstu zastąpi go.
  Aby dopisać tekst do komentarza, naciśnij najpierw <b>Right</b>.
  Okno nie zostaje zamknięte — można je zamknąć za pomocą menu <menu>Okna</menu> lub przycisku zamykania okna.
  Naciśnij <b>Escape</b> w polu komentarza, aby go zapisać i wrócić do poprzedniego widoku.
  Klawisze strzałek znów będą wtedy służyć do poruszania się po partii,
  a okno pozostanie otwarte. Dwukrotne kliknięcie posunięcia w oknie PGN
  przenosi do tego posunięcia i jego komentarza, tak samo jak skrót <b>Ctrl+E</b>.
  </p>
  <p>
  <b>Wskazówka:</b> Aby dodać komentarz przed pierwszym posunięciem w wariancie,
  przejdź do pierwszego posunięcia, naciśnij jeden raz klawisz strzałki w lewo, a następnie wstaw
  komentarz. Zauważ również, że naciskając Ctrl-A można dodać wariant
  bezpośrednio z okna edytora komentarzy. To ułatwia tworzenie
  komentarza przed posunięciem dla pierwszego posunięcia wariantu.
  </p>
  
  <h3>Kolorowanie pól</h3>
  <p>
  Kolorowe znaczniki można dodawać na szachownicy, rysując je
  na małej pomocniczej planszy, którą można rozwinąć po lewej stronie okna
  komentarzy. Wyświetlanie tej planszy przełącza przycisk <button tb_coords>.
  scidCommunity zapamięta stan tej planszy, jeśli opcje zostaną zapisane.
  Gdy mała plansza pomocnicza zostanie rozwinięta, wybierz znacznik
  z przycisków pod planszą, a kolor z palety kolorów powyżej i po prostu kliknij pole,
  które chcesz oznaczyć.
  </p>
  <p>
  Pole można również pokolorować, używając specjalnej wbudowanej komendy,
  która może pojawić się w dowolnym miejscu komentarza. Format komendy to:
  </p>
  <ul>
  <li><b>[%draw znacznik,pole,kolor]</b></li>
  </ul>
  <p>
  gdzie <b>pole</b> to nazwa pola, np. d4, a <b>kolor</b> to dowolna
  rozpoznana nazwa koloru (taka jak red, blue4, darkGreen, lightSteelBlue itd.)
  lub kod RGB (znak <b>#</b> a po nim sześć cyfr szesnastkowych, np. #a0b0c8).
  Jeśli kolor zostanie pominięty, domyślnie ustawiany jest <red>czerwony</red>.
  <b>znacznik</b> może przyjmować wartości: full, square, circle, disk, x, +, -, ?, !, = lub cyfry
  1..9.
  </p>
  <p>
  Komentarz może zawierać dowolną liczbę komend kolorowania, ale każda musi mieć
  własny znacznik <b>[%draw...]</b>.
  Na przykład tekst komentarza</p>
  <p>
  Teraz d6 [%draw full,d6,red] jest słabe, a skoczek może je atakować
  z b5. [%draw circle,b5,#000070]
  </p>
  <p>
  pokoloruje d6 na <red>czerwono</red> oraz b5 na ciemnoniebiesko
  <darkblue>#000070</darkblue>.
  </p>
  
  <h3>Rysowanie strzałek</h3>
  <p>
  Możesz narysować strzałkę z jednego pola na drugie, używając specjalnej
  komendy komentarza podobnej do tej używanej do kolorowania pól.
  Format jest następujący:
  </p>
  <ul>
  <li><b>[%arrow poleZ poleDo kolor]</b></li>
  </ul>
  <p>
  gdzie <b>poleZ</b> i <b>poleDo</b> to nazwy pól, np. d4,
  a <b>kolor</b> to dowolna rozpoznana nazwa koloru (taka jak red, blue4 itd.)
  lub kod RGB (np. #a0b0c0).
  Jeśli kolor zostanie pominięty, domyślnie ustawiany jest <red>czerwony</red>.
  </p>
  <p>
  Na przykład tekst komentarza
  </p>
  <p>
  Skoczek c3 i goniec c4 kontrolują słabe pole d5.
  [%arrow c3 d5 red] [%arrow c4 d5 blue]
  </p>
  <p>
  narysuje czerwoną strzałkę z c3 do d5 oraz niebieską z c4 do d5.
  </p>

  <p>
  <b>Uwaga</b>
  Kolorowe pola i strzałki można dodawać bezpośrednio na szachownicy,
  bez użycia edytora komentarzy. Kliknij pole prawym przyciskiem myszy,
  aby je oznaczyć, lub kliknij prawym przyciskiem i przeciągnij od jednego
  pola do drugiego, aby narysować strzałkę. Kolor jest pobierany z palety
  oznaczeń. Można też przytrzymać klawisz modyfikujący podczas klikania:
  </p>
  <ul>
  <li>Prawy przycisk myszy: kolor z palety (domyślnie zielony)</li>
  <li>Ctrl + prawy przycisk myszy: czerwony</li>
  <li>Shift + prawy przycisk myszy: żółty</li>
  <li>Alt + prawy przycisk myszy: niebieski</li>
  <li>Ctrl + Alt + prawy przycisk myszy: pomarańczowy</li>
  <li>Shift + Alt + prawy przycisk myszy: cyjanowy</li>
  <li>Alt + lewy przycisk myszy: zielony</li>
  <li>Ctrl + Alt + lewy przycisk myszy: żółty</li>
  <li>Shift + Alt + lewy przycisk myszy: czerwony</li>
  </ul>
  <p>
  Kombinacje prawego przycisku myszy z klawiszami Ctrl+Shift lub
  Ctrl+Shift+Alt celowo nie są przypisane do żadnej funkcji.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Okno tabeli wyników:

set helpTitle(P,Crosstable) "Okno tabeli turniejowej"
set helpText(P,Crosstable) {<h1>Okno tabeli turniejowej</h1>
  <p>
  Okno tabeli turniejowej pokazuje tabelę turniejową dla
  aktualnej partii. Każdorazowo, gdy odświeżysz okno tabeli turniejowej (naciskając
  jej przycisk Aktualizuj, naciskając klawisz <b>Enter</b> w
  oknie tabeli turniejowej, lub wpisując <b>Control+Shift+X</b> w
  oknie <a MainWindow>głównym</a> lub <a GameList>Liście partii</a>), scidCommunity
  wyszukuje wszystkie partie z tego samego turnieju co bieżąca partia.
  </p>
  <p>
  Każda partia rozegrana do <b>dwanaście miesięcy przed lub po</b> bieżącej partii,
  z <b>dokładnie tymi samymi tagami Event i Site</b>, jest uznawana za część
  turnieju.
  </p>
  <p>
  Jedno kliknięcie lewym przyciskiem myszy na dowolnym wyniku w tabeli
  wczytuje odpowiadającą mu partię.
  Możesz dodać wszystkie partie z turnieju do
  <a Searches Filter>filtra</a>
  przyciskiem <b>Dodaj do filtra</b> w oknie tabeli turniejowej.
  </p>
  
  <h4>Menu okna tabeli turniejowej</h4>
  <p>
  Menu <menu>Plik</menu> pozwala zapisać bieżącą tabelę do pliku
  w formacie zwykłego tekstu albo tabeli HTML.
  </p>
  <p>
  Menu <menu>Wyświetlanie</menu> pozwala wybrać format tabeli:
  <b>kołowy</b>, <b>szwajcarski</b>, <b>pucharowy</b> lub <b>Automatyczny</b>.
  </p>
  <p>
  Format kołowy (dla turniejów typu każdy z każdym) ma limit 30
  zawodników, natomiast format szwajcarski (dla turniejów z dużą liczbą zawodników) może
  wyświetlić do 200 zawodników i do 20 rund. <b>Automatyczny</b>, który wybiera
  najlepszy format automatycznie dla każdego turnieju, jest ustawieniem domyślnym.
  </p>
  <p>
  Zauważ, że scidCommunity korzysta z tagu <b>Runda</b> każdej partii, aby utworzyć tabelę szwajcarską,
  więc nie zobaczysz żadnych partii w tabeli szwajcarskiej dla turnieju,
  jeśli jego partie nie mają numerycznych wartości rund: 1, 2, 3 itd.
  </p>
  <p>
  Menu Wyświetlanie pozwala również dostosować prezentowane dane, aby
  uwzględnić lub wykluczyć rankingi, kraje i tytuły graczy. Możesz również
  wybrać, czy w tabelach szwajcarskich wyświetlane są przydziały kolorów.
  </p>
  <p>
  Opcja <b>Grupuj wyniki</b> wpływa tylko na układ tabeli,
  gdy gracze są sortowani wg wyniku: powoduje wstawienie pustej linii
  między każdą grupą zawodników z tym samym wynikiem.
  </p>
  <p>
  Menu <menu>Sortuj</menu> pozwala sortować graczy wg nazwisk, rankingu
  lub wyniku; sortowanie wg wyniku jest ustawieniem domyślnym.
  </p>
  <p>
  Menu <menu>CrossTabtext</menu> pozwala włączyć lub wyłączyć wyświetlanie kolorów (hipertekstu).
  Ponieważ formatowanie i wyświetlanie dużych tabel turniejowych w
  hipertekście może zająć dużo czasu, wybranie <b>Zwykły tekst</b> dla dużych turniejów zaoszczędzi
  dużo czasu.
  Jednak w trybie tekstu zwykłego nie można klikać na graczy lub partie.
  </p>
  
  <h4>Duplikaty partii w tabelach turniejowych</h4>
  <p>
  Aby uzyskać prawidłowe wyniki w tabeli turniejowej, należy oznaczyć duplikaty
  do usunięcia, a nazwiska graczy, miejsc i wydarzeń powinny mieć
  spójną pisownię.
  Zobacz stronę <a Maintenance>Narzędzia bazy danych</a>, aby uzyskać pomoc w
  usuwaniu duplikatów partii oraz edycji (lub sprawdzaniu pisowni)
  nazw graczy/wydarzeń/miejsc.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}


####################
### Pomoc przełącznika baz danych:

set helpTitle(P,Switcher) "Przełącznik baz danych"
set helpText(P,Switcher) {<h1>Okno przełącznika baz danych</h1>
  <p>
  Okno przełącznika baz danych pokazuje widok, który ułatwia
  przełączanie się między bazami danych albo kopiowanie partii między bazami.
  Wyświetlane są nazwa, stan <a Searches Filter>filtra</a> oraz ikona typu
  graficznego każdej bazy danych, a aktywna baza jest wyróżniona
  żółtym tłem.
  </p>
  <p>
  Okno zawiera kartę każdej dostępnej bazy danych: najpierw baz otwartych,
  a następnie wszystkich plików baz danych znajdujących się w katalogu baz,
  które nie są jeszcze otwarte. Każda karta zawiera nazwę bazy danych,
  wyświetlaną tak, jak została zapisana w samej bazie, przypisaną jej ikonę
  oraz oznaczenie formatu przy prawej krawędzi — <b>SI4</b>, <b>SI5</b>
  lub <b>PGN</b>. Dzięki temu można odróżnić bazy o takich samych nazwach,
  nawet jeśli żadna z nich nie jest jeszcze otwarta. Zamiast liczby partii
  na karcie nieotwartej bazy widnieje napis <b>Nieotwarta</b>. Jedno kliknięcie
  takiej karty otwiera bazę i ustawia ją jako bieżącą, dzięki czemu nie trzeba
  korzystać z menu <menu>Plik</menu>. Otwarta baza nie jest ponownie wyświetlana jako karta katalogu.
  </p>
  <p>
  Okno przełącznika baz danych można otworzyć z menu <menu>Okna</menu>,
  lub za pomocą klawisza skrótu: <b>Control+D</b>.
  </p>
  <p>
  Aby skopiować wszystkie przefiltrowane partie z jednej bazy do innej, przeciągnij
  lewym przyciskiem myszy ze źródłowej bazy do docelowej. Pojawi się wtedy
  okno potwierdzenia (jeśli baza docelowa nie jest <a Clipbase>clipbase</a>),
  jeśli partie można skopiować, albo komunikat o błędzie,
  jeśli nie można ich skopiować (na przykład, jeśli wybrana baza nie jest
  otwarta).
  </p>
  <p>
  Kliknięcie prawym przyciskiem myszy nad bazą wyświetla menu kontekstowe dotyczące
  tej bazy, z którego można zmienić ikonę typu bazy albo
  zresetować jej <a Searches Filter>filtr</a>. Można też użyć tego menu, aby
  zmienić orientację okna (ustawić ikony baz pionowo albo poziomo), co jest
  przydatne na mniejszych ekranach.
  Na karcie nieotwartej bazy menu umożliwia jej otwarcie jako bazy danych lub
  bezpośrednio w <a Tree>oknie drzewa wariantów</a>.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}


####################
### Pomoc okna wyszukiwania plików:

set helpTitle(P,Finder) "Okno wyszukiwarki plików"
set helpText(P,Finder) {<h1>Okno wyszukiwarki plików</h1>
  <p>
  <term>Wyszukiwarka plików</term> pomaga znaleźć pliki dowolnego typu,
  których można użyć w scidCommunity: bazy danych, pliki <a PGN>PGN</a>, pliki <a EPD>EPD</a>,
  oraz pliki <a Reports Opening>Raportu debiutowego</a>.
  </p>
  <p>
  Wyszukiwarka plików pokazuje przydatne informacje o każdym pliku, takie jak jego rozmiar
  (zobacz niżej) i data ostatniej modyfikacji. Każdy pokazany plik można otworzyć,
  zaznaczając go jednym kliknięciem lewym przyciskiem myszy.
  </p>
  
  <h3>Przeszukiwanie podkatalogów</h3>
  <p>
  Gdy chcesz znaleźć wszystkie pliki we wszystkich podkatalogach aktualnego
  katalogu, włącz pole wyboru <b>Szukaj w podkatalogach</b>. To
  spowoduje, że scidCommunity rekurencyjnie przeszuka każdy podkatalog w poszukiwaniu plików,
  które można otworzyć w scidCommunity. Może to zająć dużo czasu, jeśli istnieje wiele
  podkatalogów, więc nie warto tego robić w przypadku katalogu znajdującego się w pobliżu
  katalogu głównego systemu plików. Można przerwać wyszukiwanie plików, naciskając
  przycisk <b>Zatrzymaj</b>.
  </p>
  
  <h3>Rozmiary plików</h3>
  <p>
  Znaczenie rozmiaru pliku wyświetlanego przez wyszukiwarkę zależy od typu
  pliku. Dla baz danych scidCommunity jest to liczba partii. Dla
  wszystkich innych plików jest to rozmiar w kilobajtach.
  </p>

  <p>
  Dla łatwej manipulacji bazami danych scidCommunity wyszukiwarka udostępnia menu
  kontekstowe. Z tego menu, dostępnego przez kliknięcie prawym przyciskiem myszy jak zwykle,
  można wykonać następujące funkcje
  <ul>
      <li><term>Otwórz</term> otworzy dany plik, jest to
      to samo, co kliknięcie na plik lewym przyciskiem
      myszy.</li>
      <li><term>Utwórz kopię zapasową</term> kopiuje plik pod jego oryginalną nazwą
      z dodaną aktualną datą i godziną.</li>
      <li><term>Kopiuj</term> kopiuje wybraną bazę danych do innej
      lokalizacji.</li>
      <li><term>Przenieś</term> przenosi wybraną bazę danych do innej
      lokalizacji.</li>
      <li><term>Usuń</term> usuwa wybraną bazę danych.</li>
   </ul>
   Te funkcje są szczególnie przydatne dla baz danych scidCommunity, ponieważ
   składają się one z kilku plików.
  </p>
}

####################
### Pomoc wyszukiwarki turniejów:

set helpTitle(P,Tmt) "Okno wyszukiwarki turniejów"
set helpText(P,Tmt) {<h1>Okno wyszukiwarki turniejów</h1>
  <p>
  <term>Wyszukiwarka turniejów</term> pozwala znajdować turnieje w
  bieżącej bazie danych. Przeszukuje wszystkie partie w bazie i zestawia
  dane o znalezionych turniejach. Zwróć uwagę, że dwie partie są uznawane
  za należące do tego samego turnieju, jeśli mają ten sam tag Event, ten sam tag Site
  i zostały rozegrane w odstępie nie większym niż trzy miesiące.
  </p>
  <p>
  Można ograniczyć listę turniejów wg liczby graczy i
  partii, daty, średniego rankingu Elo i kraju, edytując pola poniżej
  listy turniejów, a następnie naciskając przycisk <b>Szukaj</b>.
  </p>
  <p>
  Wyświetlaną listę można sortować wg daty, liczby graczy, liczby
  partii, średniego rankingu Elo, miejsca, turnieju lub nazwiska zwycięzcy.
  Wybierz kategorię z menu <menu>Sortuj</menu> lub kliknij na
  tytuł kolumny, aby zmienić pole sortowania.
  </p>
  <p>
  Aby wczytać pierwszą partię z dowolnego wyświetlonego turnieju, po prostu kliknij
  lewym przyciskiem myszy, gdy jego wiersz jest podświetlony. To również
  zaktualizuje okno <a Crosstable>tabeli turniejowej</a>, jeśli jest otwarte.
  Jeśli zamiast tego naciśniesz prawy przycisk myszy, partia zostanie wczytana,
  a okno tabeli turniejowej zostanie otwarte, nawet jeśli było zamknięte.
  </p>
  <p>
  Aby przyspieszyć proces wyszukiwania turniejów, dobrze jest
  ustawić dość mały zakres dat (na przykład maksymalnie kilka lat) lub wybrać
  konkretny kraj (za pomocą jego standardowego trzyliterowego kodu). Wykonanie
  tych czynności znacznie zmniejszy liczbę partii, które scidCommunity musi rozpatrzyć
  przy próbie utworzenia turniejów z partii w bazie danych.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Pomoc okna listy partii:

set helpTitle(P,GameList) "Okno listy partii"
set helpText(P,GameList) {<h1>Okno listy partii</h1>
  <p>
  Okno listy partii pokazuje jednowierszowe podsumowanie każdej partii
  zawartej w bieżącym <term>filtrze</term>.
  </p>
  
  <h3>Przeglądanie listy partii</h3>
  <p>
  Można przewijać listę partii za pomocą paska przewijania lub czterech
  przycisków pod listą.
  Można również użyć klawiszy [Home], [End],
  [Page Up], [Page Down] i klawiszy strzałek do przewijania
  za pomocą klawiatury.
  </p>
  <p>
  Można znaleźć następną partię na liście, która ma określony tekst w polu
  Białe, Czarne, Turniej lub Miejsce, używając pola <b>Szukaj</b>.
  </p>
  
  <h3>Operacje na partiach z listy</h3>
  <p>
  Aby wczytać partię z listy, kliknij ją dwukrotnie lewym 
  przyciskiem myszy.
  Kliknięcie środkowym przyciskiem myszy pokazuje początkowe posunięcia partii;
  może to być przydatne do sprawdzenia debiutu przed jej wczytaniem.
  </p>
  <p>
  Prawy przycisk myszy wyświetla menu dla wybranej partii, w którym
  można otworzyć (wczytać) ją w przeglądarce albo scalić partię
  (zobacz niżej), usunąć (lub przywrócić) partię albo wykluczyć ją z filtra.
  Zauważ, że usunięcie partii tylko ustawia jej flagę usunięcia; pozostanie ona
  w bazie danych, dopóki jej nie usuniesz w menu <b>Narzędzia bazy danych</b> i dalej <a Compact>Kompaktuj bazę danych...</a>.
  </p>
  
  <h3>Konfiguracja listy partii</h3>
  <p>
  Kliknij lewym lub prawym przyciskiem myszy na nagłówek kolumny, aby skonfigurować
  listę partii. Możesz zmieniać szerokości, dodawać lub usuwać kolumny
  oraz zmieniać kolor dla każdej kolumny.
  </p>
  <p>
  Jeśli chcesz zmienić tylko szerokość kolumny, istnieje skrót:
  przytrzymując klawisz <b>Control</b> (lub <b>Shift</b>), kliknięcie
  lewym przyciskiem myszy na nagłówek kolumny ją zwęzi,
  a kliknięcie prawym przyciskiem ją poszerzy.
  </p>
  
  <h3>Zmiana rozmiaru listy partii</h3>
  <p>
  Rozmiar okna listy partii jest zapisywany w pliku opcji
  za każdym razem, gdy zapisujesz opcje.
  Jeśli więc chcesz, aby lista partii domyślnie pokazywała 10 partii, po prostu
  zmień rozmiar okna listy partii, a następnie wybierz <menu>Zapisz opcje</menu>
  z menu <menu>Opcje</menu>.
  </p>
  
  <h3><name Browsing>Wczytywanie i scalanie partii</name></h3>
  <p>
  Prawy przycisk myszy w menu listy partii (i niektóre inne okna, takie jak
  okno <a Reports Opening>raportu debiutowego</a> oraz
  <a Tree Best>lista najlepszych partii</a> w oknie <a Tree>Drzewa wariantów</a>)
  dają możliwość wczytania albo scalenia partii.
  </p>
  <p>
  Funkcja <term>Scal partię</term> pozwala dodać wybraną partię jako wariant
  bieżącej partii. scidCommunity znajduje najdalsze posunięcie, w którym
  wybrana partia różni się od bieżącej  partii (uwzględniając transpozycje),
  i dodaje wariant
  dla wybranej partii w tym miejscu. Wybraną partię można też scalić
  z bieżącą partią innej otwartej bazy (ta baza nie może być ustawiona
  tylko do odczytu). Możesz określić, ile posunięć wybranej partii
  ma zostać pokazanych,  zależnie od tego, czy chcesz dodać całą partię,
  czy tylko jej fazę debiutową.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}


####################
### Pomoc okna importu:

set helpTitle(P,Import) "Okno importu partii"
set helpText(P,Import) {<h1>Okno importu</h1>
  <p>
  Okno importu scidCommunity zapewnia wygodny sposób wklejenia partii w <a PGN>formacie PGN</a> do scidCommunity 
  z innej aplikacji lub okna za pomocą menu <b>Edycja/Wklej tekst ze schowka jako partię PGN...</b>
  </p>
  <p>
  Duże białe pole w oknie służy do wpisywania lub wklejania
  tekstu partii w formacie <a PGN>PGN</a>, a szare pole poniżej
  pokazuje ewentualne błędy i ostrzeżenia.
  </p>
  
  <h3>Edycja bieżącej partii w oknie importu</h3>
  <p>
  Okno importu może też służyć jako wygodny sposób wprowadzenia zmian
  w bieżącej partii: możesz wkleić bieżącą partię do okna importu
  (przyciskiem <b>Wklej bieżącą partię</b>), edytować , poprawić ewentualne błędy w tekście partii 
  i gdy skończysz, kliknąć <b>Importuj</b>.
  </p>
  
  <h3>Tagi PGN w oknie importu</h3>
  <p>
  scidCommunity oczekuje nagłówkowych tagów <a PGN>PGN</a>, takich jak
  <ul>
  <li> <b>[Result "*"]</b> </li>
  </ul>
  przed jakimikolwiek posunięciami, ale możesz po prostu wkleić fragment partii, na przykład
  <ul>
  <li> <b>1.e4 e5 2.Bc4 Bc5 3.Qh5?! Nf6?? 4.Qxf7# 1-0</b> </li>
  </ul>
  bez żadnych tagów nagłówka, a scidCommunity ją zaimportuje.
  </p>
  
  <h3>Korzystanie z plików <a PGN>PGN</a> w scidCommunity</h3>
  <p>
  Jeśli chcesz używać pliku w formacie <a PGN>PGN</a> w scidCommunity, ale nie chcesz
  najpierw konwertować go za pomocą <a PgnScid>pgnScid</a>, istnieją dwa
  możliwe sposoby.
  </p>
  <p>
  Po pierwsze - możesz zaimportować partie z pliku PGN do istniejącej bazy danych za pomocą polecenia
  w menu <b>Baza danych</b>  albo  <b>Przełącznik baz danych</b>  klikając prawym przyciskiem myszy nad bazą za pomocą
  menu <menu> Importuj partie z pliku <a PGN>PGN</a></menu>. Partie, które już znajdują się w bazie, 
  są automatycznie pomijane: partia jest uznawana za duplikat, gdy nazwiska graczy białymi i 
  czarnymi, dokładna data, wynik oraz identyczny przebieg posunięć są takie same jak w istniejącej partii.
  </p>
  <p>
  Po drugie - możliwe jest otwarcie pliku <a PGN>PGN</a> bezpośrednio w scidCommunity. Jednak pliki
  PGN są otwierane tylko do odczytu i zużywają więcej pamięci niż
  porównywalna baza scidCommunity, więc jest to zalecane tylko dla względnie
  małych plików <a PGN>PGN</a>.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Pomoc eksportu:

set helpTitle(P,Export) "Eksportowanie partii"
set helpText(P,Export) {<h1>Eksportowanie partii</h1>
  <p>
  Możesz używać poleceń z menu <menu>Baza danych</menu> albo <menu>Partia</menu>, aby wyeksportować
  bieżącą partię lub wszystkie partie z bieżącego filtra do pliku tekstowego.
  </p>
  <p>
  Dostępne są cztery formaty plików tekstowych: <a PGN>PGN</a> (portable game
  notation), HTML (dla stron internetowych) oraz HTML z JavaScriptem (dla
  interaktywnych stron internetowych).
  </p>
  <p>
  Podczas eksportu możesz utworzyć nowy plik albo dołączyć
  partie do istniejącego pliku partii wyeksportowanych przez scidCommunity.
  </p>
  
  <h3>Diagramy</h3>
  <p>
  Podczas eksportu do formatu HTML scidCommunity automatycznie dodaje diagram w miejscu,
  w którym w partii występuje znacznik diagramu <a NAGs>nag</a> („D”) lub
  <a Comment>komentarz</a> 
  rozpoczynający się znakiem „#”.
  </p>
  
  <h3><name Null>Posunięcia zerowe w eksporcie <a PGN>PGN</a></name></h3>
  <p>
  scidCommunity pozwala przechowywać w partiach <a Annotating Null>posunięcia zerowe (puste)</a>,
  ponieważ mogą być przydatne przy komentowaniu partii z użyciem
  wariantów. Jednak standard <a PGN>PGN</a> nie zna pojęcia posunięcia zerowego. Jeśli więc
  wyeksportujesz partie scidCommunity z posunięciami zerowymi do pliku <a PGN>PGN</a>, inne
  programy czytające PGN nie będą mogły ich odczytać.
  </p>
  <p>
  Aby rozwiązać ten problem, scidCommunity udostępnia dodatkową opcję,
  <b>Zamień posunięcia zerowe na komentarze</b>, przy eksportowaniu partii w formacie <a PGN>PGN</a>.
  Jeśli chcesz utworzyć plik <a PGN>PGN</a>, który może być użyty przez inne oprogramowanie, włącz tę
  opcję, a warianty zawierające posunięcia zerowe zostaną przekonwertowane na
  komentarze. Jednak jeśli chcesz utworzyć plik <a PGN>PGN</a>, który będzie można później ponownie zaimportować
  do scidCommunity z zachowanymi posunięciami zerowymi, pozostaw tę opcję wyłączoną.
  </p>
  
  <h3>Eksport do HTML</h3>
  <p>
  scidCommunity może eksportować partie do pliku HTML. Aby diagramy były widoczne,
  trzeba umieścić obrazy diagramów (dostarczane z scidCommunity w katalogu
  "<b>bitmaps/</b>") w podkatalogu <b>bitmaps/</b> pod katalogiem,
  w którym znajduje się plik HTML.
  </p>

  <h3>Eksport do HTML z JavaScript</h3>
  <p>
  Podczas gdy eksport HTML tworzy statyczny plik, który może zawierać
  statyczne diagramy szachownicy, ten format oferuje dynamiczny HTML, który pozwala
  poruszać się po partii interaktywnie za pomocą myszy.
  </p>
  <p>
  Ten format składa się z kilku plików, które muszą być zapisane w
  określonej strukturze. Dlatego zaleca się najpierw utworzyć
  pusty katalog, który będzie zawierał te pliki. Nazwę głównego
  pliku można określić, a otrzyma on rozszerzenie html (np.
  mygame.html). Ten plik powinien być otwarty przez przeglądarkę internetową. Pozostałe
  pliki muszą znajdować się dokładnie w miejscach, w których umieszcza je filtr
  eksportu. Cały katalog można jednak łatwo przesłać na
  dowolny serwer WWW.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Pomoc otwarcia transmisji turniejowej Lichess:

set helpTitle(P,LichessTournament) "Otwórz turniej Lichess"
set helpText(P,LichessTournament) {<h1>Otwórz transmisję turniejową Lichess</h1>
  <p>
  Funkcja <b>Otwórz turniej Lichess</b> pozwala pobierać i monitorować
  partie na żywo z transmisji turniejów Lichess. Przydaje się do śledzenia
  na bieżąco przebiegu ważnych turniejów szachowych.
  </p>
  
  <h3>Jak używać</h3>
  <p>
  Wybierz z menu <menu>Plik: Otwórz turniej Lichess</menu>. scidCommunity:
  <ul>
  <li>pobierze listę aktualnie aktywnych transmisji turniejowych z Lichess.org</li>
  <li>wyświetli okno wyboru z dostępnymi turniejami</li>
  <li>pozwoli wybrać turniej i ustawić interwał odświeżania (domyślnie: 60 sekund)</li>
  <li>pobierze partie turniejowe i otworzy je w oknie listy partii</li>
  </ul>
  </p>
  
  <h3>Monitorowanie na żywo</h3>
  <p>
  Gdy otworzysz partię z transmisji turniejowej Lichess, scidCommunity będzie
  automatycznie monitorować tę partię pod kątem nowych posunięć. Partia będzie
  okresowo aktualizowana zgodnie z wybranym interwałem odświeżania. Nowe posunięcia są
  dodawane automatycznie, a pozycja na szachownicy będzie aktualizowana.
  </p>
  
  <h3>Wymagania</h3>
  <p>
  Ta funkcja wymaga połączenia z internetem oraz jednego z poniższych narzędzi:
  <ul>
  <li><b>curl</b> (zalecane, dostępne w większości systemów)</li>
  <li><b>wget</b> (alternatywne narzędzie pobierania)</li>
  <li><b>PowerShell</b> (rozwiązanie zastępcze dla systemu Windows)</li>
  <li>pakiet Tcl TLS (metoda zastępcza)</li>
  </ul>
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Pomoc importu z Lichess:

set helpTitle(P,ImportLichess) "Importuj moje partie z Lichess"
set helpText(P,ImportLichess) {<h1>Importuj moje partie z Lichess</h1>
  <p>
  Funkcja <b>Importuj moje partie z Lichess</b> pobiera wszystkie partie z Twojego konta
  Lichess.org w określonym zakresie dat i otwiera je do zaimportowania do scidCommunity.
  </p>
  
  <h3>Jak używać</h3>
  <p>
  Wybierz <menu>Plik: Importuj moje partie z Lichess</menu> z menu. Zostaniesz poproszony o podanie:
  <ul>
  <li><b>Nazwa użytkownika</b>: Twoja nazwa użytkownika na Lichess.org</li>
  <li><b>Rok początkowy</b>: Rok, od którego mają być pobierane partie (format RRRR)</li>
  <li><b>Miesiąc początkowy</b>: Miesiąc, od którego mają być pobierane partie (1-12)</li>
  </ul>
  </p>
  
  <p>
  scidCommunity pobierze wszystkie Twoje partie od podanej daty początkowej do
  aktualnej daty za pomocą API Lichess. Partie są pobierane w formacie <a PGN>PGN</a>
  z pełnymi adnotacjami, w tym:
  <ul>
  <li>nazwy debiutów i kody ECO</li>
  <li>oceny komputerowe, jeśli są dostępne</li>
  <li>czasy na zegarze dla każdego posunięcia</li>
  <li>wszystkie metadane partii (rankingi, tempa gry itd.)</li>
  </ul>
  </p>
  
  <h3>Po pobraniu</h3>
  <p>
  Po pobraniu należy wybrać bazę docelową (schowek lub dowolną otwartą bazę).
  Partie są importowane bezpośrednio do tej bazy, a partie już w niej obecne są
  automatycznie pomijane.
  Partia jest uznawana za duplikat, gdy nazwiska graczy białymi i czarnymi, dokładna data, wynik 
  oraz identyczny przebieg posunięć są takie same jak w istniejącej partii.
  </p>
  
  <h3>Wymagania</h3>
  <p>
  Ta funkcja wymaga połączenia z internetem oraz jednego z następujących narzędzi pobierania:
  curl, wget, PowerShell (Windows) lub obsługi Tcl TLS.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Pomoc importu z Chess.com:

set helpTitle(P,ImportChessCom) "Importuj moje partie z chess.com"
set helpText(P,ImportChessCom) {<h1>Importuj moje partie z chess.com</h1>
  <p>
  Funkcja <b>Importuj moje partie z chess.com</b> pobiera wszystkie partie z Twojego konta
  Chess.com w określonym zakresie dat i otwiera je do zaimportowania do scidCommunity.
  </p>
  
  <h3>Jak używać</h3>
  <p>
  Wybierz <menu>Plik: Importuj moje partie z chess.com</menu> z menu. Zostaniesz poproszony o podanie:
  <ul>
  <li><b>Nazwa użytkownika</b>: Twoja nazwa użytkownika na Chess.com</li>
  <li><b>Rok początkowy</b>: Rok, od którego mają być pobierane partie (format RRRR)</li>
  <li><b>Miesiąc początkowy</b>: Miesiąc, od którego mają być pobierane partie (1-12)</li>
  </ul>
  </p>
  
  <p>
  scidCommunity pobierze wszystkie Twoje partie miesiąc po miesiącu od podanej
  daty początkowej do aktualnego miesiąca za pomocą publicznego API Chess.com. Pasek
  postępu pokazuje stan pobierania w trakcie przetwarzania każdego miesiąca.
  </p>
  
  <h3>Pobrane dane partii</h3>
  <p>
  Partie są pobierane w formacie <a PGN>PGN</a> i zawierają:
  <ul>
  <li>wszystkie posunięcia i wyniki partii</li>
  <li>rankingi graczy i nazwy użytkowników</li>
  <li>tempy gry i typy partii</li>
  <li>informacje o debiucie</li>
  <li>adresy URL partii </li>
  </ul>
  </p>
  
  <h3>Po pobraniu</h3>
  <p>
  Po zakończeniu pobierania wszystkie partie są łączone w jeden plik <a PGN>PGN</a>,
  a użytkownik proszony jest o wybór bazy docelowej (bazy podręcznej/schowka lub dowolnej otwartej
  bazy danych). Partie są importowane bezpośrednio do tej bazy, a partie, które
  są już obecne (zgodne pod względem graczy Białych i Czarnych, Daty, Wyniku oraz dokładnej sekwencji
  posunięć), są automatycznie pomijane.
  </p>
  
  <h3>Wymagania</h3>
  <p>
  Ta funkcja wymaga połączenia z internetem oraz jednego z następujących narzędzi pobierania:
  curl, wget, PowerShell (Windows) lub obsługi Tcl TLS. API Chess.com jest publiczne
  i nie wymaga uwierzytelniania.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Pomoc pobierania TWIC:

set helpTitle(P,DownloadTWIC) "Pobierz partie TWIC"
set helpText(P,DownloadTWIC) {<h1>Pobierz partie TWIC</h1>
  <p>
  Funkcja <b>Pobierz partie TWIC</b> pobiera najnowsze partie z
  <b>The Week In Chess</b> (TWIC), popularnej cotygodniowej bazy partii szachowych
  publikowanej przez Marka Crowthera od 1994 roku.
  </p>
  
  <h3>O TWIC</h3>
  <p>
  The Week In Chess jest jednym z najdłużej działających i najobszerniejszych źródeł
  najnowszych partii szachowych. Co tydzień TWIC publikuje setki partii z
  turniejów z całego świata, w tym:
  <ul>
  <li>duże turnieje międzynarodowe</li>
  <li>mistrzostwa krajowe</li>
  <li>wydarzenia online</li>
  <li>szachy korespondencyjne</li>
  </ul>
  </p>
  
  <h3>Jak używać</h3>
  <p>
  Wybierz z menu <menu>Baza danych: Pobierz partie TWIC</menu>. scidCommunity:
  <ul>
  <li>otworzy stronę TWIC w Twojej domyślnej przeglądarce</li>
  <li>automatycznie ustali numer bieżącego wydania TWIC<</li>
  <li>pobierze najnowsze archiwum partii TWIC (format ZIP)</li>
  <li>wypakuje pliki <a PGN>PGN</a> z archiwum</li>
  <li>otworzy partie w oknie Listy partii</li>
  </ul>
  </p>
  
  <p>
  Pobrany plik <a PGN>PGN</a> jest zapisywany w katalogu domowym pod nazwą
  w rodzaju <b>twic_1234.pgn</b> (gdzie 1234 to numer tygodnia). Następnie możesz
  zaimportować te partie do swojej bazy, analizować je albo używać ich jako
  odniesienia dla debiutów i najnowszych trendów.
  </p>
  
  <h3>Wymagania</h3>
  <p>
  Ta funkcja wymaga:
  <ul>
  <li>połączenia z internetem</li>
  <li>narzędzia pobierającego: curl, wget lub PowerShell (Windows)</li>
  <li>narzędzia rozpakowującego: unzip, tar, PowerShell Expand-Archive albo obsługi Tcl zipfs</li>
  </ul>
  Większość współczesnych systemów ma te narzędzia zainstalowane domyślnie.
  </p>
  
  <h3>Aktualne partie</h3>
  <p>
  TWIC jest publikowane co tydzień, zwykle w poniedziałkowe wieczory. Możesz korzystać z tej
  funkcji regularnie, aby pobierać najnowsze partie i być na bieżąco z
  ostatnimi rozgrywkami turniejowymi i rozwojem teorii debiutów.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, grudzień 2026)</footer></p>
}

####################
### Pomoc okna PGN:

set helpTitle(P,PGN) "Okno PGN"
set helpText(P,PGN) {<h1><a PGN>Okno PGN</a></h1>
  <p>
  Okno <a PGN>PGN</a> w scidCommunity wyświetla zawartość bieżącej partii w
  standardowym zapisie <a PGN>PGN</a>. W tekście posunięć komentarze pojawiają się {w nawiasach klamrowych},
  a warianty (w nawiasach okrągłych).
  </p>
  
  <h3>Format PGN</h3>
  <p>
  <a PGN>PGN</a> (Portable Game Notation) to powszechny standard przesyłania
  partii szachowych między programami komputerowymi. Partia <a PGN>PGN</a> składa się z dwóch
  części. Pierwsza to nagłówek, który zawiera tagi takie jak
  <b>[White "Kasparov, Gary"]</b>
  oraz
  <b>[Result "1/2-1/2"]</b>.
  </p>
  <p>
  Druga część zawiera właściwe posunięcia partii w
  standardowej notacji algebraicznej (SAN) wraz z ewentualnymi wariantami,
  <a NAGs>symbolami adnotacji NAG</a> i <a Comment>komentarzami</a>.
  </p>
  
  <h3>Operacje w oknie <a PGN>PGN</a></h3>
  <p>
  Do przeglądania partii można używać okna <a PGN>PGN</a>: kliknięcie
  lewym przyciskiem myszy na posunięciu przenosi do tego miejsca partii.
  Kliknięcie lewym przyciskiem myszy na komentarzu umożliwia jego edycję.
  Klawisze strzałek oraz klawisze <b>v</b> i <b>z</b> (do wchodzenia
  do wariantów i ich opuszczania) działają tak samo jak w głównym oknie.
  Podobnie jak w głównym oknie, naciśnięcie klawisza <b>v</b> otwiera
  okno <term>Warianty</term>, w którym można wybrać wariant za pomocą
  klawiszy strzałek. Włączenie opcji Preferencje / Posunięcia / Pokaż
  okno wariantów powoduje automatyczne otwieranie tego okna za każdym
  razem, gdy podczas przeglądania partii za pomocą klawiszy strzałek
  napotkane zostanie posunięcie z wariantami. W oknie wariantów można
  wybrać wariant klawiszami strzałek w górę i w dół, a następnie
  nacisnąć Enter lub kliknąć go myszą. Każdy wiersz okna pokazuje
  posunięcie rozpoczynające dany wariant oraz kolejne posunięcia.
  Gdy w oknie informacji o partii włączona jest opcja <b>Ukryj następne posunięcie</b>,
  wyświetlane jest tylko pierwsze posunięcie. Dzięki temu wybór wariantu nie zdradza dalszego
  przebiegu. Pozwala to przeglądać partię wyłącznie za pomocą klawiszy strzałek.
  Kliknięcie posunięcia środkowym przyciskiem myszy wyświetla małą szachownicę. Kliknięcie prawym
  przyciskiem myszy otwiera menu kontekstowe.
  </p>
  <p>
  Z menu kontekstowego dostępne są następujące funkcje:
  <ul>
     <li><term>Usuń wariant:</term>
     Usuwa aktualny wariant
     </li>
     <li><term>Ustaw wariant jako pierwszy:</term>
     Przenosi aktualny wariant na pierwszą pozycję wśród wszystkich
     wariantów na tym poziomie
     </li>
     <li><term>Ustaw wariant jako główną linię</term>
     Promuje aktualny wariant jako linię główną i przesuwa
     aktualną linię główną jako wariant.
     </li>
     <li><term>Usuń: posunięcia od początku</term>
     </li>
     <li><term>Usuń: posunięcia do końca</term>
     </li>
     <li><term>Usuń: komentarze</term>
     Usuwa wszystkie komentarze
     </li>
     <li><term>Usuń: warianty</term>
     Usuwa wszystkie warianty
     </li>
  </ul>
  </p>

  <h3>Opcje wyświetlania PGN</h3>
  <p>
  Menu okna <a PGN>PGN</a> zawiera opcje wpływające na wyświetlanie okna <a PGN>PGN</a>.
  scidCommunity może wyświetlać partię w kolorze lub w postaci zwykłego tekstu -- zobacz
  menu <menu>Wyświetlanie</menu> w oknie <a PGN>PGN</a>.
  Wyświetlanie w kolorze jest łatwiejsze do odczytania i pozwala wybierać posunięcia oraz
  komentarze za pomocą myszy, ale jest znacznie wolniejsze przy aktualizacji. Dla bardzo długich
  partii warto wybrać wyświetlanie w postaci zwykłego tekstu.
  </p>
  <p>
  Można również zmienić format komentarzy i wariantów, wybierając
  ich wyświetlanie z wcięciem w osobnej linii dla lepszej widoczności.
  </p>
  <p>
  Opcja <menu>Diagram</menu> umieszcza w tekście <a PGN>PGN</a> diagram
  przedstawiający pozycję po posunięciu oznaczonym symbolem komentarza
  diagramu (<term>D</term>) lub po komentarzu rozpoczynającym się od znaku <b>#</b>.
  Diagramu nie można edytować, a jego orientacja jest taka sama jak na głównej szachownicy.
  Opcja jest domyślnie wyłączona. Gdy jest wyłączona, tekst posunięć jest wyświetlany jak dotychczas.
  </p>
  <p>
  Opcje wyświetlania <a PGN>PGN</a> oraz rozmiar okna <a PGN>PGN</a> są zapisywane do
  pliku opcji każdorazowo, gdy wybierzesz <b>Zapisz opcje</b> z menu <menu>Opcje</menu>
  w głównym oknie.
  </p>
  
  <h3>Przyciski okna PGN</h3>
  <p>
  U dołu okna <a PGN>PGN</a> znajduje się kilka przycisków zapewniających
  szybki dostęp do internetowych zasobów szachowych i narzędzi analizy:
  <ul>
  <li><a PGNTablebase>Table Base-baza końcówek Lichess</a>: Sprawdza aktualną pozycję w bazie końcówek Lichess (pozycje 7-8 bierek)</li>
  <li><a PGNChessCom>Chess.com</a>: Wgrywa aktualną partię do Chess.com w celu analizy</li>
  <li><a PGNLichess> Lichess.org</a>: Wgrywa aktualną partię do Lichess.org w celu analizy i udostępniania</li>
  <li><a PGNChessDB>ChessDB.cn</a>: Otwiera aktualną pozycję w chmurowej bazie danych ChessDB.cn</li>
  </ul>
  Te przyciski zapewniają natychmiastowy dostęp do zaawansowanych narzędzi online bez opuszczania scidCommunity.
  Więcej szczegółów znajdziesz w osobnych tematach pomocy dla każdego przycisku.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Pomoc przycisku Table Base okna PGN:

set helpTitle(P,PGNTablebase) "Przycisk Table Base - baza końcówek Lichess"
set helpText(P,PGNTablebase) {<h1>Okno PGN: przycisk Table Base</h1>
  <p>
  Przycisk <b>Przycisk Table Base - baza końcówek Lichess</b> w oknie <a PGN>PGN</a> zapewnia natychmiastowy dostęp
  do bazy końcówek Lichess, która zawiera analizę wszystkich pozycji
  z 7 lub mniejszą liczbą bierek (oraz częściową dla pozycji z 8 bierkami).
  </p>
  
  <h3>Co to jest baza końcówek (tablebase)?</h3>
  <p>
  Baza końcówek to baza danych zawierająca ocenę każdej możliwej
  pozycji z ograniczoną liczbą bierek. Dla każdej pozycji określa,
  czy jest to wygrana, przegrana czy remis przy idealnej grze, i może
  podać optymalne posunięcia prowadzące do tego wyniku.
  </p>
  
  <h3>Jak używać</h3>
  <p>
  Kliknij przycisk <b>Table Base - baza końcówek Lichess</b>, przeglądając jakąkolwiek pozycję
  z 7 lub mniejszą liczbą bierek. scidCommunity:
  <ul>
  <li>Wyśle zapytanie do API bazy końcówek Lichess z aktualną pozycją</li>
  <li>Wyświetli okno z oceną (wygrana/przegrana/remis)</li>
  <li>Pokaże liczbę posunięć do mata lub do uzyskania przewagi materialnej (jeśli dotyczy)</li>
  <li>Wyświetli najlepsze posunięcie dla danej pozycji</li>
  </ul>
  </p>
  
  <h3>Interpretacja wyników</h3>
  <p>
  Baza końcówek może wskazać jedną z następujących kategorii:
  <ul>
  <li><b>Wygrana</b>: Strona na posunięciu może wygrać przy doskonałej grze.</li>
  <li><b>Przegrana</b>: Strona na posunięciu przegra przy doskonałej obronie przeciwnika.</li>
  <li><b>Remis</b>: Doskonała gra obu stron prowadzi do remisu.</li>
  <li><b>Cursed win</b>: Wygrana niemożliwa do zrealizowania przed upływem 50 posunięć.</li>
  <li><b>Blessed loss</b>: Można wymusić remis dzięki regule 50 posunięć.</li>
  </ul>
  </p>
  
  <h3>Zakres ganych</h3>
  <p>
  Baza końcówek Lichess zapewnia:
  <ul>
  <li>pełne pokrycie wszystkich pozycji z 7 bierkami</li>
  <li>częściowe pokrycie niektórych pozycji z 8 bierkami</li>
  <li>wartości DTZ (Distance To Zeroing) pokazujące liczbę półposunięć do następnego bicia lub posunięcia pionem</li>
  <li>rekomendacje najlepszego posunięcia oparte na perfekcyjnej grze</li>
  </ul>
  </p>
  
  <h3>Wymagania</h3>
  <p>
  Ta funkcja wymaga połączenia z internetem oraz programu curl lub obsługi Tcl http.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Pomoc przycisku chess.com okna PGN:

set helpTitle(P,PGNChessCom) "Przycisk chess.com"
set helpText(P,PGNChessCom) {<h1>Okno PGN: przycisk chess.com</h1>
  <p>
  Przycisk <b>chess.com</b> w oknie <a PGN>PGN</a> pozwala natychmiast
  wysłać bieżącą partię na tablicę analityczną Chess.com do szczegółowej analizy
  komputerowej i dalszego badania.
  </p>
  
  <h3>Jak używać</h3>
  <p>
  Kliknij przycisk <b>chess.com</b> podczas przeglądania dowolnej partii. scidCommunity:
  <ul>
  <li>wyeksportuje bieżącą partię w formacie <a PGN>PGN</a></li>
  <li>zakoduje dane partii do URL</li>
  <li>otworzy tablicę analityczną Chess.com w domyślnej przeglądarce internetowej</li>
  <li>automatycznie wczyta partię do interfejsu analitycznego</li>
  </ul>
  </p>
  
  <h3>Co można robić na Chess.com</h3>
  <p>
  Gdy partia otworzy się na tablicy analitycznej Chess.com, możesz:
  <ul>
  <li>uruchomić analizę komputerową z wieloma silnikami</li>
  <li>otrzymywać oceny posunięcia po posunięciu oraz sugestie najlepszego posunięcia</li>
  <li>badać alternatywne linie i warianty</li>
  <li>udostępniać partię innym przez link Chess.com</li>
  <li>porównywać swoje posunięcia z rekomendacjami komputera</li>
  <li>wyświetlać nazwy debiutów i teorię</li>
  </ul>
  </p>
  
  <h3>Dane partii</h3>
  <p>
  Wysłana partia zawiera:
  <ul>
  <li>wszystkie posunięcia z bieżącej partii</li>
  <li>warianty i alternatywne linie</li>
  <li>komentarze i adnotacje</li>
  <li>informacje z nagłówka partii (gracze, data, wynik itd.)</li>
  </ul>
  </p>
  
  <h3>Wymagania</h3>
  <p>
  Ta funkcja wymaga:
  <ul>
  <li>połączenia z internetem</li>
  <li>przeglądarki internetowej</li>
  <li>pakietu Tcl http (standardowo dostępnego w większości instalacji Tcl)</li>
  </ul>
  Do korzystania z tablicy analitycznej nie jest wymagane konto Chess.com.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Pomoc przycisku lichess.org okna PGN:

set helpTitle(P,PGNLichess) "Przycisk lichess.org"
set helpText(P,PGNLichess) {<h1>Okno PGN: przycisk lichess.org</h1>
  <p>
  Przycisk <b>lichess.org</b> w oknie <a PGN>PGN</a> wysyła bieżącą
  partię do Lichess.org, gdzie można ją analizować za pomocą silnych silników
  komputerowych, udostępniać innym albo importować do swojego konta Lichess.
  </p>
  
  <h3>Jak używać</h3>
  <p>
  Kliknij przycisk <b>lichess.org</b> podczas oglądania dowolnej partii. scidCommunity:
  <ul>
  <li>wyeksportuje bieżącą partię w formacie <a PGN>PGN</a></li>
  <li>wyśle partię do Lichess przez API importu</li>
  <li>otworzy URL partii w domyślnej przeglądarce internetowej</li>
  <li>wyświetli partię w interfejsie analizy Lichess</li>
  </ul>
  </p>
  
  <h3>Funkcje analizy Lichess</h3>
  <p>
  Po wysłaniu partii do Lichess możesz:
  <ul>
  <li>analizować za pomocą Stockfisha (jednego z najsilniejszych silników szachowych na świecie)</li>
  <li>otrzymywać natychmiastowe oceny komputerowe dla każdej pozycji</li>
  <li>zamówić pełną analizę partii z komentarzem posunięcie po posunięciu</li>
  <li>badać teorię debiutów i bazy danych</li>
  <li>ćwiczyć pozycje przeciwko komputerowi</li>
  <li>udostępniać partię za pomocą stałego URL Lichess</li>
  <li>importować partię do swojego konta Lichess (jeśli jesteś zalogowany)</li>
  </ul>
  </p>
  
  <h3>Dane partii</h3>
  <p>
  Wysłana partia zawiera:
  <ul>
  <li>wszystkie posunięcia i warianty</li>
  <li>komentarze i adnotacje</li>
  <li>metadane partii (gracze, rankingi, data, wydarzenie itd.)</li>
  <li>informacje o debiucie</li>
  </ul>
  </p>
  
  <h3>Udostępnianie i prywatność</h3>
  <p>
  Partie wysłane do Lichess otrzymują unikalny URL, którym można się dzielić z innymi.
  Domyślnie partie są publicznie dostępne. Jeśli chcesz zachować partię jako prywatną,
  możesz po wysłaniu zaimportować ją do swojego konta Lichess i ustawić jako prywatną
  w ustawieniach Lichess.
  </p>
  
  <h3>Wymagania</h3>
  <p>
  Ta funkcja wymaga:
  <ul>
  <li>połączenia z internetem</li>
  <li>curl (zalecane) albo pakietu Tcl http</li>
  <li>przeglądarki internetowej</li>
  </ul>
  Do wysyłania i analizy partii nie jest wymagane konto Lichess, choć posiadanie
  konta zapewnia dostęp do dodatkowych funkcji.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Pomoc przycisku chessdb Engine Tree okna PGN:

set helpTitle(P,PGNChessDB) "Przycisk ChessDB Engine Tree"
set helpText(P,PGNChessDB) {<h1>Okno PGN: przycisk ChessDB Engine Tree</h1>
  <p>
  Przycisk <b>ChessDB Engine Tree</b> w oknie <a PGN>PGN</a> otwiera
  bieżącą pozycję w ChessDB.cn, ogromnej chmurowej bazie szachowej z
  miliardami przeanalizowanych pozycji i ocen komputerowych.
  </p>
  
  <h3>Czym jest ChessDB.cn?</h3>
  <p>
  ChessDB.cn to darmowa internetowa baza szachowa, która zapewnia:
  <ul>
  <li>analizę komputerową dowolnej pozycji w chmurze</li>
  <li>miliardy wcześniej przeanalizowanych pozycji z partii i analizy silnikowej</li>
  <li>oceny z wielu silników i sugestie najlepszego posunięcia</li>
  <li>statystyki debiutowe i teorię</li>
  <li>integrację z tablebase końcówek</li>
  </ul>
  </p>
  
  <h3>Jak używać</h3>
  <p>
  Kliknij przycisk <b>ChessDB Engine Tree</b> podczas przeglądania dowolnej pozycji.
  scidCommunity:
  <ul>
  <li>pobierze FEN (Forsyth-Edwards Notation) bieżącej pozycji</li>
  <li>otworzy ChessDB.cn w domyślnej przeglądarce internetowej</li>
  <li>automatycznie wczyta pozycję w interfejsie ChessDB</li>
  <li>wyświetli dostępną analizę i statystyki dla tej pozycji</li>
  </ul>
  </p>
  
  <h3>Co można zobaczyć w ChessDB</h3>
  <p>
  Dla każdej pozycji ChessDB.cn pokazuje:
  <ul>
  <li><b>Oceny silników</b>: analiza komputerowa z wielu silników</li>
  <li><b>Najlepsze posunięcia</b>: rekomendowane posunięcia wraz z ocenami</li>
  <li><b>Statystyki partii</b>: jak często dane posunięcie było grane i z jakim wynikiem</li>
  <li><b>Nazwy debiutów</b>: jeśli pozycja jest częścią znanej teorii debiutowej</li>
  <li><b>Partie historyczne</b>: partie z bazy danych, w których wystąpiła ta pozycja</li>
  <li><b>Wyniki bazy końcówek</b>: dokładna analiza końcówek dla pozycji z niewielką liczbą bierek</li>
  </ul>
  </p>
  
  <h3>Zastosowania</h3>
  <p>
  Przycisk ChessDB jest szczególnie przydatny do:
  <ul>
  <li>sprawdzania, czy pozycja była już wcześniej analizowana</li>
  <li>znajdowania rekomendowanego posunięcia komputera</li>
  <li>badania teorii debiutowej i statystyk</li>
  <li>weryfikacji pozycji końcówek</li>
  <li>badania alternatywnych posunięć i ich ocen</li>
  </ul>
  </p>
  
  <h3>Wymagania</h3>
  <p>
  Ta funkcja wymaga:
  <ul>
  <li>połączenia z internetem</li>
  <li>przeglądarki internetowej</li>
  </ul>
  Do korzystania z ChessDB.cn nie jest wymagane konto ani rejestracja.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Engine Window Game Review button help:

set helpTitle(P,ReviewGameButton) "Przycisk Analiza partii"
set helpText(P,ReviewGameButton) {<h1>Okno silnika: przycisk Analiza partii</h1>
  <p>
  Przycisk <b>Analiza partii</b> w oknie <a Engine>silnika</a> analizuje
  linię, w której znajduje się kursor: linię główną lub wariant,
  od początku partii aż do ostatniego posunięcia tego wariantu.
  Silnik analizuje kolejno każdą pozycję w tej linii, a wyniki analizy są
  zapisywane dla każdej z nich.
  </p>
  
  <h3>Jak to działa</h3>
  <p>
  Analiza korzysta z osobnego połączenia z silnikiem, więc nie zakłóca analizy, którą aktualnie
  obserwujesz. Szachownica również się nie zmienia: pozycje są pobierane z linii w takiej postaci,
  w jakiej znajdowała się ona w chwili naciśnięcia przycisku. Możesz więc kontynuować pracę podczas
  analizy. W przypadku linii głównej analizowana jest cała partia. Jeśli kursor znajduje się w wariancie,
  analizowana jest linia główna do miejsca rozpoczęcia wariantu, a następnie ten wariant — wraz z ewentualnymi wariantami podrzędnymi — aż do ostatniego posunięcia.
  Analizowana jest tylko ta jedna linia.
  </p>
  <p>
  Analiza wariantu zapisuje tylko posunięcia: słowną ocenę i znacznik
  <b>[%eval]</b> w komentarzu do każdego posunięcia, powiązane z nimi
  symbole NAG i ocenę pozycji, diagram oraz warianty alternatywne, które
  silnik zachowuje. Elementy dotyczące całej partii — <b>raport</b>,
  znaczniki partii i komentarz trenera — opisują partię, a nie pojedynczą
  linię. Dlatego są zapisywane tylko podczas analizy linii głównej.
  </p>
  <p>
  Każde ocenione posunięcie otrzymuje słowną ocenę i znacznik <b>[%eval]</b> w komentarzu,
  a także odpowiadający tej ocenie symbol NAG (<b>?!</b>, <b>?</b>, <b>??</b>, <b>!</b>, <b>!!</b>).
  Posunięcie oznaczone przez analizę otrzymuje również <b>ocenę pozycji</b> wynikającą z tej samej oceny
  : <b>=</b> dla pozycji równej, <b>+=</b>, <b>+/-</b>, <b>+-</b> i <b>+--</b> dla coraz
  większej przewagi białych oraz odpowiadające im symbole <b>=+</b>, <b>-/+</b>, <b>-+</b>
  i <b>--+</b> dla czarnych. Spokojne posunięcie, które nie otrzymuje oznaczenia, nie dostaje też
  oceny pozycji — każda wcześniejsza ocena zostaje usunięta. Dzięki temu oceny pozycji wskazują momenty warte uwagi
  i zawsze są zgodne z sąsiadującym znacznikiem <b>[%eval]</b>.
 </p>
  <p>
  Podczas analizy okno wyświetla komunikat <b>Analiza pozycji N z M</b>
  oraz znajdujący się obok przycisk <b>Anuluj</b>. Anulowanie przerywa analizę
  i nie zapisuje żadnych wyników. Przycisk jest aktywny, gdy partia jest otwarta
  i wybrano silnik. Podczas analizy oba przyciski analizy są nieaktywne, aby
  nie można było rozpocząć kolejnej analizy przed zakończeniem bieżącej.
  </p>
  
  <h3>Ustawienia</h3>
  <p>
  Głębokość analizy, liczbę zapisywanych wariantów oraz to, które z nich zostaną
  dodane do partii, określa się w oknie <a ReviewSettings><b>Ustaw parametry analizy</b></a>.
  Liczba wątków (Threads) i pamięć Hash używane przez silnik pochodzą z jego własnego profilu 
  ustawień i są tam wyświetlane bez możliwości zmiany. Analiza odbywa się na drugim, osobnym 
  silniku, który wykorzystuje z profilu ustawień najwyżej 8 wątków i 512 MB pamięci Hash.
  W przeciwnym razie silnik musiałby przydzielić pamięć ponownie, a dwa tak duże zadania analizy nie
  zmieściłyby się w pamięci.
  </p>
  
  <h3>Analiza jednego posunięcia zamiast całej partii</h3>
  <p>
  <a ReviewMoveButton><b>Komentarz do posunięcia</b></a> opisuje posunięcie,
  na którym aktualnie jesteś — podświetlone w partii, a nie następne.
  To prostszy sposób na uzyskanie objaśnienia jednego posunięcia.
  </p>
  
  <p><footer>(Updated: scidCommunity, October 2026)</footer></p>
  }
  
######################
### Engine Window Move Comment button help:
  
  set helpTitle(P,ReviewMoveButton) "Przycisk Komentarz do posunięcia"
  set helpText(P,ReviewMoveButton) {<h1>Okno silnika: przycisk Komentarz do posunięcia</h1>
  <p>
  Przycisk <b>Komentarz do posunięcia</b> w oknie <a Engine>Silnik</a> służy do komentowania jednego posunięcia
  — tego, na którym aktualnie jesteś, czyli posunięcia, które doprowadziło do pozycji widocznej na szachownicy,
  a nie następnego. Silnik analizuje pozycję przed posunięciem i po nim, ponieważ jego ocena wymaga porównania obu wyników
  — wartości pozycji przed posunięciem i tego, co przyniosło jego wykonanie. Ocena słowna i komentarz <b>[%eval]</b>
  są zapisywane po posunięciu, a diagram, jeśli posunięcie
  na niego zasługuje, pojawia się przed nim.
  </p>
  
  <h3>Kiedy przycisk jest aktywny</h3>
  <p>
  Funkcja <b>Komentarz do posunięcia</b> wymaga wczytanej partii, wybranego
  silnika i posunięcia na szachownicy. Na początku linii nie ma jeszcze
  posunięcia do skomentowania, natomiast można skomentować ostatnie posunięcie. Posunięcie
  wewnątrz wariantu traktowane jest tak samo jak każde inne: komentarz jest zapisywany w tym
  miejscu wariantu, a posunięcie linii głównej o tym samym numerze pozostaje bez zmian.
  </p>
  
  <h3>Oczekiwanie na głębokość analizy</h3>
  <p>
  Gdy opcja <b>Czekaj na osiągnięcie zadanej głębokości analizy</b> jest włączona — domyślnie,
  zgodnie z ustawieniem w oknie <a ReviewSettings>Ustaw parametry analizy</a> — komentarz musi 
  odpowiadać temu, który zostałby utworzony podczas pełnej analizy partii. Płytsza analiza nie wystarczy,
  dlatego silnik analizuje pozycję na ustawionej głębokości. Pasek stanu informuje, na jaką głębokość
  czeka. Po wyłączeniu tej opcji wykorzystywany jest wynik analizy z okna silnika, jeśli jest dostępny.
  Oznacza to komentowanie na podstawie tego, co silnik już przeanalizował, bez ponownego analizowania
  tej samej pozycji.
  </p>
  
  <p><footer>(Updated: scidCommunity, October 2026)</footer></p>
}

####################
### Engine Window Review Settings help:

set helpTitle(P,ReviewSettings) "Ustawienia analizy"
set helpText(P,ReviewSettings) {<h1>Okno silnika: Ustawienia analizy</h1>
  <p>
  <b>Ustaw parametry analizy</b> w oknie <a Engine>silnika</a> zawierają opcje
  używane podczas analizy:
  </p>
  <ul>
  <li><b>Warianty</b>: liczba wariantów silnika zapisywanych dla każdej pozycji
    (MultiPV), od 1 do 5.</li>
  <li><b>Głębokość</b>: głębokość analizy każdej pozycji. Jest to również
    głębokość, na którą czeka funkcja <a ReviewMoveButton>Komentarz do posunięcia</a>,
    gdy włączona jest opcja <b>Czekaj na osiągnięcie zadanej głębokości analizy</b>.</li>
  <li><b>Limit czasu (ms)</b>: maksymalny czas analizy każdej pozycji. Wartość zero oznacza brak własnego
	limitu — obowiązuje wtedy limit ustawiony w konfiguracji silnika.</li>
  <li><b>Liczba wariantów do zapisania</b>: liczba wariantów silnika dodawanych  przy każdym błędzie, poważnym  błędzie
    i przeoczonej wygranej. Dzięki temu widać, jakie posunięcie należało wykonać. Wartość zero oznacza, że żadne  warianty
	nie będą zapisywane. Liczba ta nie może być większa niż liczba wariantów silnika. Warianty są dodawane tylko przy
	posunięciach ocenionych jako błędy, poważne błędy lub przeoczone wygrane.Przy posunięciu najlepszym, znakomitym lub
	dobrym nie ma lepszego posunięcia do pokazania, a strata wynikająca z niedokładności jest na tyle mała,że można ją pominąć.</li>
  <li><b>Różnica ocen wariantów (cp)</b>: maksymalna różnica między oceną najlepszego wariantu
    a oceną kolejnego wariantu, przy której zostanie on zapisany. Warianty z większą różnicą są pomijane. 
    Wartość zero oznacza zapisywanie wszystkich wariantów — tylko wtedy warianty będą dodawane. Nawet niewielka różnica,
    np. 2 centypiony, spowoduje zapisanie tylko tych wariantów, których ocena jest oddalona od najlepszego o mniej niż
    2 centypiony. Alternatywne warianty silnika zwykle mają większą różnicę.</li>
  <li><b>Czekaj na osiągnięcie zadanej głębokości analizy</b>: określa, czy komentarz do posunięcia ma czekać na
    osiągnięcie głębokości ustawionej dla analizy partii, zamiast korzystać z wyniku analizy widocznego już
    w oknie — zobacz <a ReviewMoveButton>Komentarz do posunięcia</a>.</li>
  <li><b>Diagram</b>: wartość 1 dodaje znacznik diagramu (<b>D</b>) przy posunięciu poprzedzającym każdy
    błąd i poważny błąd. Dzięki temu w wydruku lub wersji HTML partii zostanie pokazana pozycja, w której popełniono błąd.
    Wartość 0 wyłącza tę funkcję.</li>
  <li><b>Wykrywaj błędy debiutowe</b>: gdy opcja jest włączona, podczas
    analizy do znacznika Annotator partii dodawany jest wpis <b>opBlunder <lt>move<gt> (<lt>side<gt>)</b>
	przy posunięciu, na którym kończy się książka debiutowa, jeśli mieści się ono w zakresie opcji
    <b>Posunięcia w debiucie</b>.</li>
  <li><b>Posunięcia w debiucie</b>: zakres posunięć, w którym wyszukiwane
    są błędy debiutowe, liczony od końca książki debiutowej; od 10 do 20 posunięć, domyślnie 12.</li>
  <li><b>Oznacz zadania taktyczne</b>: gdy opcja jest włączona, posunięcie
    oznaczone podczas analizy jako błąd lub poważny błąd może również
    oznaczyć partię flagą <b>T</b> i dodać komentarz
    <b>****D<lt>difficulty<gt> <lt>before<gt>-<gt><lt>after<gt></b>. Domyślnie wyłączone.</li>
  <li><b>Komentarz trenera</b>: prosi skonfigurowany model o jedno zdanie
    dotyczące każdego ocenionego posunięcia.</li>
  <li><b>Silnik weryfikujący</b>: wyłączony lub drugi profil silnika,
    który sprawdza oceny „Błyskotliwe” i „Świetne”.</li>
  </ul>
  
  <h3>Ustawienia spoza tego okna</h3>
  <p>
  Liczba wątków (Threads) i pamięć Hash należą do profilu silnika, a nie do ustawień analizy. Ustawia się je za
  pomocą elementów sterujących w oknie silnika i zapisuje razem z silnikiem. Okno pokazuje, jakie wartości
  zostaną wykorzystane podczas analizy — maksymalnie 8 wątków i 512 MB pamięci Hash — ponieważ analiza odbywa się
  na drugim silniku, działającym równolegle z silnikiem używanym w oknie.
  </p>
  
  <h3>Nieprawidłowa wartość</h3>
  <p>
  Wartość, której nie można zastosować — liczba spoza zakresu dostępnego dla danego pola lub liczba wariantów
  większa niż liczba analizowanych linii — zostaje odrzucona, a przyczyna jest wyświetlana pod polami.
  Okno pozostaje otwarte z zaznaczoną nieprawidłową wartością, dzięki czemu można ją poprawić
  bez utraty pozostałych zmian.
  </p>
  
  <p><footer>(Updated: scidCommunity, October 2026)</footer></p>
}
####################
### What's the Threat? -- the engine probe:

set helpTitle(P,ToolsWhatThreat) "Jakie jest zagrożenie?"
set helpText(P,ToolsWhatThreat) {<h1>Okno silnika: Jakie jest zagrożenie?</h1>
<p>
  Funkcja <b>Jakie jest zagrożenie?</b> pyta silnik, jakie zagrożenie stwarza
  strona będąca na posunięciu w aktualnej pozycji na szachownicy, a następnie
  zapisuje odpowiedź w komentarzu do bieżącego posunięcia. Jest dostępna pod
  przyciskiem <button tb_review_threat> w oknie <a Engine>silnika</a> oraz
  w menu <menu>Jakie jest zagrożenie?</menu> w menu <a Menus Tools>Narzędzia</a>.
</p>

<h3>Analiza</h3>
<p>
  Funkcja nawiązuje własne połączenie z silnikiem, prosi go o znalezienie najlepszego posunięcia
  przy ustawieniu <b>MultiPV 1</b> i zamyka połączenie zaraz po otrzymaniu odpowiedzi.
  Nie korzysta z silnika używanego w oknie silnika i nie zakłóca trwającej <a ReviewGameButton>analizy
  partii</a>. Wyszukiwanie jest krótkie: trwa do głębokości 14, z uwzględnieniem limitu
  czasu ustawionego w analizie. Profil, który nie korzysta z UCI, zostaje
  odrzucony, ponieważ silnik XBoard nie odpowiedziałby na uzgadnianie połączenia.
</p>

<h3>Odpowiedź</h3>
<p>
  Odpowiedź wynika z pozycji, a nie z modelu. Posunięcie silnika jest podane w notacji SAN i
  opisane słowami. Fakty, które je uzasadniają — szach, mat lub to, co posunięcie zdobywa
  albo atakuje — są tymi samymi informacjami, na których opiera się funkcja <a ReviewMoveButton>
  Komentarz do posunięcia</a>. Spokojne, najlepsze posunięcie nie jest przedstawiane jako zagrożenie:
  odpowiedź informuje, że strona na posunięciu nie stwarza bezpośredniego
  zagrożenia, i podaje zamiast tego najlepsze posunięcie.
</p>
<p>
  Odpowiedź jest zapisywana w komentarzu do bieżącego posunięcia jako jeden wiersz <b>[Coach]
  Threat: ...</b>. Ponowne naciśnięcie przycisku zastępuje ten wiersz, zamiast dodawać kolejny.
  Własny komentarz użytkownika oraz komentarz trenera w postaci <b>[Coach] ...</b> dotyczący tego samego
  posunięcia pozostają bez zmian.
</p>
<p>
  Jeśli skonfigurowano model, na podstawie tych informacji tworzony jest komentarz trenera w postaci
  jednego zdania i dodawany po nich. Same informacje są zachowywane niezależnie od tego. Jeśli model
  nie jest skonfigurowany, stanowią całą odpowiedź — brak dostawcy modelu jest obsługiwaną sytuacją, a nie błędem.
</p>

<h3>Czego ta funkcja nie robi</h3>
<p>
  Funkcja nie dodaje symboli NAG, wariantów, znacznika <b>[%eval]</b> ani
  oceny słownej posunięcia. Nie zmienia pozycji na szachownicy ani analizy
  silnika, którą aktualnie obserwujesz.
</p>
<p>
  Okno komunikatu pojawia się tylko wtedy, gdy funkcja nie może zostać uruchomiona: nie skonfigurowano
  silnika, nie ma pozycji lub posunięcia do skomentowania, wyszukiwanie już trwa, silnik nie działa
  lub rozłącza się, partia zmienia się podczas wyszukiwania albo szachownica odrzuca
  posunięcie zwrócone przez silnik. Odrzucone posunięcie jest zgłaszane jako
  błąd, zamiast tworzyć opis pozycji, której silnik nie miał na myśli.
</p>

<p><footer>(Updated: scidCommunity, November 2026)</footer></p>
}


####################
### Batch annotation help:
###
### The live path: the Game List's selection menu calls
### ::batch_annotate::config, and each finished game is written by
### ::reviewdriver::writeResults - the engine window's review writer - so this
### page describes Review Settings and has no checkboxes of its own. The
### script-only annotator this page used to document was retired in #437 §8.
  
set helpTitle(P,BatchAnnotate) "Adnotacja zbiorcza partii"
set helpText(P,BatchAnnotate) {<h1>Adnotacja zbiorcza partii</h1>
  <p>
  <term>Adnotacja zbiorcza</term> uruchamia jedną serię analiz silnika dla kilku partii i zapisuje
  w każdej z nich adnotacje tworzone przez funkcję analizy w oknie silnika. Jest to polecenie
  dostępne na Liście partii: zaznacz partie, otwórz menu zaznaczenia (kliknij prawym przyciskiem myszy
  lub naciśnij klawisz Menu) i wybierz <b>Adnotacja zbiorcza</b>.
  </p>
  <p>
  Okno dialogowe zawiera dwa ustawienia. Wybrany <b>silnik</b> analizuje każde posunięcie we
  wszystkich partiach. <b>Liczba instancji</b> określa, ile kopii silnika działa jednocześnie.
  Każda instancja analizuje jedną partię naraz, więc przy dwóch instancjach można analizować równolegle
  dwie partie, jeśli komputer ma wystarczającą liczbę rdzeni. Przycisk <b>Rozpocznij</b> rozpoczyna analizę.
  </p>
  
  <h3>Co zapisuje analiza</h3>
  <p>
  Każda zakończona partia jest wczytywana i zapisywana za pomocą tej samej funkcji, której używa
  <a ReviewGameButton>analiza</a> w oknie silnika. Dlatego zapisywane adnotacje zależą od ustawień w
  <a ReviewSettings>Ustaw parametry analizy</a>: oceny słownej posunięcia, znacznika <b>[%eval]</b>,
  symbolu NAG odpowiadającego ocenie, oceny pozycji przy oznaczonych posunięciach,
  znacznika diagramu <b>D</b> oraz wariantu pokazującego, jak można było zagrać lepiej.
  Oznaczenia błędów debiutowych i zadań taktycznych również zależą od odpowiednich opcji. Adnotacja
  zbiorcza nie ma własnych pól wyboru.
  </p>
  <p>
  Analiza nie korzysta z dostawcy AI: wyszukuje posunięcia za pomocą silnika
  i zapisuje wyniki analizy — nic więcej. Komentarze AI są dostępne w funkcji
  Analiza partii, w której trener generuje komentarze dla jednej partii naraz.
 </p>
  
  <h3>Podczas analizy</h3>
  <p>
  Plansza postępu pokazuje aktualnie analizowaną partię i jej miejsce w całej
  serii. Przycisk <b>Anuluj</b> zatrzymuje analizę zbiorczą: silniki zostają
  zamknięte, partie już zapisane pozostają bez zmian, a partie, których
  jeszcze nie zapisano, zachowują swój pierwotny stan.
</p>
<p>
  Jeśli analiza posunięcia zakończy się bez uzyskania choć jednej ocenionej linii — najczęściej
  z powodu limitu czasu — posunięcie zostanie zapisane bez oceny. Końcowy komunikat podaje
  liczbę takich posunięć obok liczby ukończonych partii, dzięki czemu niepełna analiza partii nie jest
  przedstawiana jako zakończona.
</p>
  
   <p><footer>(Updated: scidCommunity, November 2026)</footer></p>
}


####################
### Pomoc Piece Tracker:

set helpTitle(P,PTracker) "Śledzenie bierek "
set helpText(P,PTracker) {<h1>Okno śledzenia bierek (Piece Tracker)</h1>
  <p>
  <term>Okno śledzenia bierek</term> to narzędzie, które śledzi posunięcia
  wybranej bierki we wszystkich partiach z bieżącego filtra i
  tworzy „mapę aktywności” pokazującą, jak często bierka znajdowała się
  na poszczególnych polach.
  </p>
  <p>
  Aby użyć <b>Śledzenie bierek</b>, najpierw upewnij się, że filtr zawiera
  partie, które Cię interesują, na przykład partie dochodzące do
  określonej pozycji debiutowej albo wszystkie partie, w których
  dany gracz miał białe bierki. Następnie wybierz bierkę do śledzenia
  i ustaw pozostałe opcje śledzenia; opisano je poniżej. Potem naciśnij przycisk <b>Odśwież</b>.
  </p>
  <p>
  Informacje o posunięciach śledzonej bierki są wyświetlane na dwa sposoby: w postaci graficznej „mapy aktywności”
  oraz listy tekstowej zawierającej jeden wiersz danych dla każdego pola.
  </p>
  
  <h3>Wybór śledzonej bierki</h3>
  <p>
  Bierki szachowe są wyświetlane tak jak w standardowej pozycji początkowej szachów
  pod wykresem . Jedną bierkę (na przykład białego skoczka z b1
  albo czarnego pionka z d7) można wybrać lewym przyciskiem myszy,
  a wszystkie bierki tego samego typu i koloru (na przykład wszystkie
  białe piony albo obie czarne wieże) można wybrać prawym przyciskiem myszy.
  </p>
  
  <h3>Inne ustawienia okna Śledzenie bierek</h3>
  <p>
  Zakres numerów posunięć określa, kiedy śledzenie ma się rozpocząć
  i zakończyć w każdej partii. Domyślny zakres 1–20 (co oznacza, że
  śledzenie kończy się po 20. posunięciu czarnych) jest odpowiedni do badania
  motywów debiutowych, ale na przykład zakres 15–35 będzie lepszy przy
  analizie trendów w środkowej grze.
  </p>
  <p>
  Funkcja może generować dwa rodzaje statystyk:
  <ul>
  <li> <b>% partii z posunięciem na dane pole</b>: pokazuje, jaki procent partii
  z filtra zawiera posunięcie śledzonej bierki na dane pole. To jest
  ustawienie domyślne i zwykle najbardziej odpowiednia opcja.</li>
  <li> <b>% czasu spędzonego na każdym polu</b>: pokazuje, jaki procent czasu śledzona
  bierka spędziła na danym polu.</li>
  </ul>
  </p>
  
  <h3>Wskazówki</h3>
  <p>
  Są co najmniej trzy dobre zastosowania Śledzenie bierek: przygotowanie debiutowe,
  motywy środkowej gry i przygotowanie pod konkretnego gracza.
  </p>
  <p>
  Do przygotowania debiutowego użyj Śledzenia bierek razem z otwartym
  <a Tree>Drzewo wariantów</a>. Śledząc bierki, możesz zobaczyć tendencje w bieżącym debiucie,
  takie jak częste posunięcia pionów, pola skoczków oraz miejsca,
  na których najczęściej ustawiane są gońce. Może się przydać ustawienie zakresu
  posunięć tak, aby zaczynał się po bieżącym posunięciu w partii, dzięki czemu posunięcia
  potrzebne do dojścia do aktualnej pozycji nie będą wliczane do statystyk.
  </p>
  <p>
  W przypadku motywów środkowej gry funkcja może być przydatna, gdy filtr
  zawiera określony zakres ECO (używając <a Searches Header>Wyszukiwania wg
  nagłówka</a>)
  albo wzorzec, taki jak np. biały izolowany pionek (używając <a Searches Material>Wyszukiwania
  materiał/wzorce</a>). Ustaw zakres posunięć na odpowiedni, na przykład 20–40,
  i śledź bierki, aby zobaczyć na przykład posunięcia pionów w późnej środkowej grze 
  lub wczesnej końcówce.
  </p>
  <p>
  Przy przygotowaniu do gry z konkretnym przeciwnikiem użyj <a Searches Header>Wyszukiwania nagłówka</a>
  albo okna <a PInfo>Okno informacji o graczu</a>, aby znaleźć wszystkie partie danego
  gracza jednym z kolorów. Następnie funkcja Śledzenie bierek może pomóc ustalić,
  jak często gracz stosuje np. fianchetto gońców, roszuje na skrzydło hetmańskie
  albo ustawia klin pionowy na d5 lub e5.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Pomoc okna drzewa:

set helpTitle(P,Tree) "Okno Drzewo wariantów"
set helpText(P,Tree) {<h1>Okno drzewo wariantów</h1>
  <p>
  Okno <term>Drzewo wariantów</term> wyświetla informacje o wszystkich posunięciach
  wykonanych z aktualnej pozycji w partii w bazie danych. W trybie drzewa
  okno jest aktualizowane automatycznie przy każdej zmianie pozycji na
  głównej szachownicy. Dla dużych baz danych może to być wolne, dlatego
  można to wyłączyć przyciskiem <button tb_search_on>. Aby zobrazować,
  że drzewo nie jest automatycznie odświeżane, przycisk zmienia się na
  <button tb_search_off>.
  </p>
  <p>Aby otworzyć okno <term>Drzewa wariantów</term>, można najpierw otworzyć bazę
  danych, a następnie wybrać z menu <b>Okna / Drzewo wariantów (Ctrl-T)</b>, albo
  otworzyć bazę jako drzewo wariantów wprost z menu <b>Plik</b>.
  <p>
  Zauważ, że zawsze gdy okno drzewa wariantów zostanie zaktualizowane, <a Searches
  Filter>filtr</a> jest resetowany i będą w nim uwzględnione tylko partie zawierające
  bieżącą pozycję. Dotyczy to również sytuacji, gdy wykonano np. wyszukiwanie
  nagłówka: gdy tylko zostanie wykonane następne posunięcie, okno drzewa wariantów 
  się aktualizuje i filtr zostaje ustawiony na partie pasujące 
  do okna drzewa.
  </p>
  <p>
  Kliknięcie lewym przyciskiem myszy na posunięcie w oknie drzewa wariantów dodaje
  to posunięcie do partii.
  </p>
  <h3>Zawartość okna drzewa</h3>
  <p>
  Okno drzewa wariantów pokazuje <a ECO>kod ECO</a> (jeśli jest), częstotliwość
  (zarówno jako liczbę partii, jak i procent) oraz wynik każdego posunięcia.
  <term>Wynik</term> jest zawsze obliczany z perspektywy <b>białych</b>,
  więc 100% oznacza wszystkie wygrane białych, a 0% oznacza
  wszystkie wygrane czarnych (wygrane białych * 1 + remisy * 0.5) / łączna liczba partii.
  Wyniki są wyróżniane dla posunięć dających dobre (zielone) lub złe
  (czerwone) rezultaty. Średnio posunięcie powinno dawać 53,8% dla białych;
  wyróżnienie pojawia się, jeśli posunięcie daje wynik o więcej niż 3% lepszy
  lub gorszy od tej średniej i jeśli w bazie znajduje się co najmniej 15 partii.
  <term>ŚrElo</term> (średni Elo) odpowiada graczowi wykonującemu posunięcie,
  a <term>Perf</term> (wydajność) oznacza siłę przeciwnika.
  Dodatkowo <term>ŚrRok</term> pokazuje średni rok partii rozegranych w tym posunięciu,
  a <term>%Remisów</term> podaje procent remisów dla wyświetlanej linii.
  Wreszcie kolumna <term>%Wygr.</term> pokazuje procent wygranych dla strony na posunięciu:
  gdy na posunięciu są białe, pokazuje (Wygrane białych / łączna liczba partii) × 100%;
  gdy na posunięciu są czarne, pokazuje (Wygrane czarnych / łączna liczba partii) × 100%.
  To wyróżnia posunięcia z wysokim współczynnikiem wygranych dla strony 
  wykonującej posunięcie,
  nawet gdy ogólny wynik jest bliski 50%.
  Wszystkie te wartości są obliczane dla bazy danych wyświetlanej w drzewie i
  dlatego oczywiście zależą od partii w tej bazie.
  </p>
  <p>
  Dodatkowe informacje są wyświetlane, jeśli została otwarta <term>Maska</term>.
  Zobacz poniżej sposób użycia <term>Masek</term>.</p>
  <p>
  Posunięcia w oknie drzewa można sortować wg posunięcia (alfabetycznie),
  kodu ECO, częstotliwości lub wyniku. Metodę sortowania można zmienić
  w menu <menu>Sortuj</menu>.
  </p>

  <h3><name Best>Okno najlepszych partii </name></h3>
  <p>
  Okno drzewa wariantów ma polecenie menu <b>Plik</b> i przycisk do otwierania
  okna <term>Najlepsze partie</term>, które pokazuje listę
  najwyżej ocenianych partii w aktualnie wyświetlanej gałęzi drzewa.
  (Równoważnie można użyć przycisku <button tb_list>). Partie są
  wyświetlane wg średniej oceny i można ograniczyć listę, aby pokazywała
  partie z określonym wynikiem, a także ograniczyć liczbę
  partii w tej liście. Dodatkowo przy każdej partii na liście
  mogą być wyświetlane maksymalnie 4 flagi. Specjalna flaga
  <b>A</b> oznacza partię jako <b>Annotated</b>, czyli partie zawierające
  komentarze, warianty lub NAG-i (lub dowolną ich kombinację).
  Zauważ, że jeśli względem bazy zostało wykonane wyszukiwanie wg nagłówka,
  lista najlepszych partii jest ograniczona do wyników tego wyszukiwania.
  </p>
  
  <h3><name Graph>Okno wykresu drzewa wariantów</name></h3>
  <p>
  Przyciski okna drzewa zawierają przycisk oznaczony <term>Wykres</term>
  (<button tb_bargraph>), który tworzy graficzny widok względnej
  skuteczności każdego posunięcia z bieżącej pozycji. Pokazywane są wszystkie
  posunięcia, które były grane co najmniej 1% czasu i co najmniej 5 razy.
  Wyniki procentowe są zawsze liczone z perspektywy białych, nawet gdy 
  na posunięciu są czarne.
  Wykresy można zapisać w formacie PostScript za pomocą menu Plik.
  </p>
  <p>
  Na wykresie drzewa czerwona linia pokazuje średni wynik wszystkich
  partii rozpoczynających się od bieżącej pozycji. Obszar między 50%
  a 55% (gdzie zwykle mieszczą się wyniki w standardowych debiutach) jest zaznaczony na niebiesko,
  co ułatwia porównywanie posunięć. Pamiętaj, że w szachach na poziomie mistrzowskim białe zwykle
  osiągają wynik około 55%.
  </p>
  
  <h3><name Lock>Blokowanie okna drzewa</name></h3>
  <p>
  Każde okno drzewa wariantów jest powiązane z konkretną bazą, to znaczy jeśli
  kilka baz jest otwartych jednocześnie, może istnieć kilka okien drzewa.
  Jeśli przycisk <term>Zablokuj</term> w oknie drzewa jest
  włączony, zamknięcie okna drzewa spowoduje również zamknięcie bazy danych
  powiązanej z tym konkretnym drzewem. Dodatkowo zamknie to także
  powiązane okna wykresu lub najlepszych partii. Jeśli przycisk <term>Zablokuj</term>
  nie jest zaznaczony, zamknięcie drzewa pozostawi wszystkie te okna
  otwarte i zamknie tylko widok drzewa tej bazy.
  </p>
  <p>
  Uwaga: otwarcie bazy jako drzewo wariantów z menu <b>Plik</b> domyślnie automatycznie
  blokuje bazę danych.
  </p>
  
  <h3><name Training>Trening</name></h3>
  <p>
  Gdy pole wyboru <term>Trening</term> w oknie drzewa jest zaznaczone,
  scidCommunity będzie losowo wykonywać posunięcie za każdym razem, gdy dodasz posunięcie do partii.
  Posunięcie wybrane przez scidCommunity zależy od statystyk bazy, więc posunięcie grane
  w 80% partii z bazy będzie wybrane przez scidCommunity z prawdopodobieństwem 80%.
  Włączenie tej funkcji, a następnie ukrycie (lub zminimalizowanie) okna drzewa
  i granie debiutów przeciwko dużej bazie to świetny sposób na sprawdzenie
  znajomości repertuaru debiutowego. Inną opcją treningu debiutu jest
  <a OpeningTrainer>Trening / Debiuty</a>.
  </p>
  <p>
  Po dojściu do końca wariantu podczas treningu okno drzewa wyświetla
  komunikat <term>Koniec wariantu</term>, a jeśli partia ma zapisany wynik,
  również ten wynik. Posunięcie, którego nie ma w bazie danych, jest
  zgłaszane osobno, aby nie pomylić rozwiązania zadania z błędnym posunięciem.
  </p>
  
  
  <h3>Buforowanie dla szybszych wyników</h3>
  <p>
  scidCommunity przechowuje w pamięci podręcznej wyniki wyszukiwania drzewa dla pozycji z największą
  liczbą dopasowanych partii. Jeśli przesuwasz się w przód i w tył w partii w trybie drzewa,
  zobaczysz, że okno drzewa wariantów aktualizuje się niemal natychmiast, gdy wyszukiwana pozycja
  znajduje się w pamięci podręcznej.
  </p>
  <p>
  Maksymalną liczbę linii w pamięci podręcznej można skonfigurować w
  <b>Plik/Rozmiar pamięci podręcznej</b> w Menu drzewa. Domyślnie jest to do 1000 linii.
  </p>
   
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

set helpTitle(P,TreeMasks) "Maski dla drzewa wariantów"
set helpText(P,TreeMasks) {<h1>Maski dla drzewa wariantów</h1>
  <h3>Podstawy</h3>
  <p>
  Okno <term>Drzewa wariantów</term> wyświetla informacje o wszystkich posunięciach
  wykonanych z aktualnej pozycji w partiach z bazy danych. Więcej informacji można znaleźć w sekcji
  <a Tree>Okno Drzewa wariantów</a>.
  </p>
  <p>
  Aby dodać dodatkowe informacje poza danymi statystycznymi,
  można zdefiniować <term>Maskę</term>. Można wyobrazić sobie
  <term>Maskę</term> jako przezroczystą warstwę nad bieżącym drzewem,
  która przechowuje dodatkowe dane, np. komentarze do posunięć lub pozycji,
  własne oceny i własny repertuar debiutowy. <term>Maski</term> są
  zapisywane w pliku Mask (.stm), a więc są niezależne od
  baz danych, z którymi mają być używane. To znaczy, można zdefiniować
  <term>Maskę</term> raz i używać jej z różnymi bazami, po prostu
  ładując ją z menu okna <term>Drzewo wariantów</term>.
  </p>
  <p>
  Gdy tylko plik <term>Maski</term> zostanie otwarty, widok
  <term>Drzewo wariantów</term> zmienia się. Przede wszystkim wszystkie posunięcia z
  bieżącej pozycji, które występują w masce, zostają wyróżnione.
  Dodatkowo przed posunięciem mogą pojawić się symbole NAG i znaczniki, a komentarze
  dotyczące posunięcia mogą pojawić się na końcu jego linii. Wreszcie
  bieżąca pozycja może także zawierać komentarz.
  </p>
  <p>
  <b>Uwaga</b>: Niezależność <term>Masek</term> od bazy danych
  czyni je bardzo potężnym narzędziem do obsługi repertuarów debiutowych.
  W przeciwieństwie do tradycyjnego sposobu zapisu linii debiutowych,
  <term>Maski</term> mają tę zaletę, że obsługują transpozycje w sposób
  przezroczysty, po prostu dlatego, że opierają się na bieżących pozycjach,
  a nie na linii prowadzącej do nich.
  </p>
  <h3>Używanie maski</h3>
  <p>
  Ponieważ <term>Maski</term> działają na widoku drzewa danej bazy,
  najpierw trzeba otworzyć widok drzewa przez <menu>Okna /
  Drzewo wariantów</menu> albo skrót <b>ctrl-t</b>. Na początek warto
  otworzyć dużą bazę referencyjną, ponieważ ułatwia to dodawanie posunięć
  do <term>Maski</term>. Jednak Maski działają z każdą bazą,
  nawet z <term>Clipbase</term>, czyli można również zaimportować zbiór
  partii z pliku <a PGN>PGN</a> do Clipbase, aby 
  przygotować <term>Maskę</term>.
  </p>
  <p>
  Teraz trzeba utworzyć lub wczytać plik maski. Pliki te używają
  rozszerzenia .stm. Aby utworzyć nowy plik maski, wybierz <menu>Maska /
  Nowa</menu> z menu <b>Plik</b> okna <term>Drzewa wariantów</term>. 
  Podobnie istniejącą maskę
  można otworzyć za pomocą <menu>Maska / Otwórz</menu>. Wreszcie <menu>Maska /
  Otwórz ostatnią</menu> to skrót do ostatnio używanych plików <term>Maski</term>.
  </p>
  <p>
  Gdy plik Maski zostanie otwarty, można dodać nowy komentarz do tej
  konkretnej maski. Zauważ ponownie, że Maska jest niezależna od bazy
  użytej do jej utworzenia. Może być później zastosowana do dowolnej bazy.
  Dla repertuaru debiutowego może więc mieć sens wygenerowanie
  dwóch masek: jednej dla otwarć białymi i jednej dla 
  otwarć czarnymi.
  </p>
  <p>
  Aby dodać znaczniki lub komentarze do posunięć, najpierw dodaj posunięcie
  do maski, wybierając <term>Dodaj do maski</term> z menu kontekstowego
  dostępnego po kliknięciu w linię prawym przyciskiem myszy. Po dodaniu linii
  jest ona wyróżniona na <blue>niebiesko</blue> w oknie drzewa.
  Podobnie posunięcie można usunąć z maski przez <menu>Usuń z maski</menu>
  z menu kontekstowego.
  </p>
  <p>
  <b>Uwaga</b>: Jeśli posunięcie, które ma zostać dodane, nie jest wyświetlone
  w oknie drzewa, scidCommunity oferuje listę wszystkich możliwych posunięć
  za pomocą menu kontekstowego. Ponieważ może to być duża liczba posunięć,
  są one podzielone na kilka pozycji menu kontekstowego na końcu dostępnych
  opcji. Wszystkie są oznaczone <menu>Dodaj to posunięcie do maski</menu> i w razie
  potrzeby ponumerowane. Po prostu wybierz posunięcie z jednej z tych list,
  jeśli nie pojawia się ono w drzewie wariantów.</p>
  <p>
  Po dodaniu posunięcia do <term>Maski</term> można wybrać
  następujące znaczniki z menu kontekstowego. Znaczniki te pojawią się
  po lewej stronie odnotowanego posunięcia:
  <ul>
  <li><term>Symbole NAG</term> to najprostsze symbole anotacji. Menu
  wyświetla tylko te symbole NAG sensowne dla posunięcia (nie pozycji),
  co daje następujące możliwe symbole: <term>!!, !, !?, ?!,
  ?, ??, ~</term>
  </li>
  <li>Wybierając <menu>Znacznik 1</menu> i <menu>Znacznik 2</menu>,
  można do posunięcia dołączyć maksymalnie dwa dodatkowe znaczniki graficzne. 
  Służą one głównie do obsługi repertuarów debiutowych.
  Dostępne opcje to:
     <ul>
     <li> <img tb_tick> Uwzględnij wariant w repertuarze</li>
     <li> <img tb_cross> Wyklucz wariant z repertuaru</li>
     <li> <img tb_mainline> Wariant główny</li>
     <li> <img tb_bkm> Zakładka</li>
     <li> <img tb_white> Białe</li>
     <li> <img tb_black> Czarne</li>
     <li> <img tb_new> Nowy wariant</li>
     <li> <img tb_rfilter> Do sprawdzenia w dalszej analizie</li>
     <li> <img tb_msearch> Do treningu</li>
     <li> <img tb_help_small> Wątpliwy wariant</li>
     <li> <img tb_cut> Do usunięcia</li>
     </ul>
	  Aby usunąć znacznik, wystarczy wybrać pozycję <menu>Bez znacznika</menu>.
  </li>
  <li><term>Kolor</term> pozwala dodać mały kolorowy kwadrat przed posunięciem,
  aby wyróżnić go wizualnie. Aby go usunąć, wybierz ponownie <menu>
  Biały</menu></li>
  <li><term>Skomentuj posunięcie</term> pozwala dodać komentarz tekstowy do
  posunięcia. Komentarz ten wyświetla się po prawej stronie linii, której dotyczy. 
  Zwróć uwagę, że widoczna jest tylko część pierwszej linii, aby dać 
  wizualny sygnał, że istnieje komentarz. Cały komentarz pojawia się w
  podpowiedzi po najechaniu kursorem na
  daną linię.
  </li>
  <li><term>Skomentuj pozycję</term> można użyć do dodania komentarza do
  bieżącej pozycji. Komentarz ten wyświetla się u góry okna <term>Drzewo wariantów</term>,
  gdy zostanie osiągnięta skomentowana pozycja. Zwróć uwagę, że scidCommunity
  pokazuje tylko pierwszą linię komentarza, aby zaoszczędzić miejsce w oknie
  <term>Drzewo wariantów</term>. Jednak po najechaniu kursorem na tę linię cały komentarz
  pojawia się w podpowiedzi.
  </li>
  </ul>
  Nie zapomnij zapisać Maski! Zostaniesz o to poproszony,
  jeśli zamkniesz zmodyfikowaną Maskę albo jeśli zamknie się okno 
  <term>Drzewo wariantów</term>.
  </p>
  <p>
  Aby wyszukiwać komentarze, symbole itp., użyj <menu>Maska / Szukaj</menu>.
  Tutaj można zaznaczyć różne pola wyboru, które traktują wybraną opcję
  wyszukiwania jako kryterium. Po wybraniu <button>Szukaj</button> 
  wyświetlana jest lista wszystkich znalezionych pozycji w notacji 
  <term>FEN</term>, po której następuje dane posunięcie oraz 
  ewentualny komentarz.
  </p>
  <p>
  <menu>Wyświetl maskę</menu> wyświetli bieżącą Maskę w postaci liniowej.
  Począwszy od bieżącej pozycji wszystkie kolejne posunięcia są sortowane
  do drzewa, którego nie można rozwijać, aby dać przegląd bieżących linii gry
  podobny do tego, co można znaleźć w wielu książkach repertuarowych.
  Zwróć uwagę, że nie wszystkie informacje są wyświetlane
  (na przykład komentarze są skracane, aby zmieścić się na ekranie).
  Dodatkowo, ponieważ <term>Maski</term> działają na pozycjach, a nie na sekwencjach posunięć, 
  mogą zawierać pętle (czyli transpozycje), których nie da się idealnie rozwinąć
  w widoku liniowym. Oznacza to, że ten widok może zostać ucięty
  w pewnym miejscu.
  </p>
  <h3>Tworzenie masek na podstawie partii</h3>
  <p>
  Utworzenie Maski może być żmudnym zadaniem, szczególnie przy złożonych
  repertuarach debiutowych. Jednak jeśli taki repertuar jest dostępny jako
  baza danych scidCommunity albo zbioru partii <a PGN>PGN</a>, lub
  jako linie zapisane w zwykłych partiach szachowych, scidCommunity może
  użyć tych danych do automatycznego utworzenia odpowiednich <term>Masek</term>.
  </p>
  <p>
  Najpierw trzeba wczytać dane do bazy scidCommunity. Jeśli są już dostępne
  jako baza scidCommunity, wystarczy ją otworzyć. Jeśli używany jest 
  plik <a PGN>PGN</a>, należy go albo zaimportować do bazy scidCommunity,
  albo użyć <term>Clipbase</term>, aby zaimportować go tymczasowo.
  W takim przypadku należy upewnić się, że <term>Clipbase</term> 
  jest pusty przed importem.
  (<menu>Edycja / Usuń wszystkie partie ze schowka</menu>).
  </p>
  <p>
  Następnym krokiem jest otwarcie drzewa dla właśnie otwartej bazy scidCommunity.
  Potem należy utworzyć nową <term>Maskę</term> albo otworzyć istniejącą.
  <b>Uwaga</b>: ta funkcja może być użyta do połączenia kilku baz w jedną
  <term>Maska</term>.
  </p>
  <p>
  Teraz można automatycznie wypełnić <term>Maska</term> zawartością partii
  z bazy. W tym procesie komentarze z partii zostaną przekształcone
  w komentarze posunięć (i ewentualnie dopisane do już istniejących)
  w <term>Maska</term>. Zostaną też dodane symbole <term>NAG</term>.
  Aby uruchomić ten proces, można wybrać albo <menu>Maska / Wypełnij partią</menu>,
  aby wypełnić <term>Maska</term> zawartością pojedynczej partii,
  albo <menu>Wypełnij bazą</menu>, aby przetworzyć wszystkie partie
  w bazie.
  </p>
  <p>
  <b>Uwaga</b>: zwłaszcza wypełnianie <term>Maska</term> całą bazą może
  być dość czasochłonne.
  </p>
  <p>
  <b>Uwaga</b>: <term>Maska</term> jest wypełniana wszystkimi posunięciami aż
  do końca partii, łącznie ze wszystkimi wariantami w obrębie partii.
  Dlatego do tego procesu sensownie jest używać tylko takich baz, które
  kończą partie zaraz po osiągnięciu fazy gry środkowej.
  </p>

  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Kompaktowanie bazy danych:

set helpTitle(P,Compact) "Narzędzia bazy bazy danych"
set helpText(P,Compact) {<h1>Narzędzia bazy danych</h1>
  <p>
  <term>Kompaktowanie</term> bazy danych to specyficzny rodzaj
  <a Maintenance>Narzędzia bazy danych</a>, który utrzymuje bazę możliwie małą i
  wydajną.
  Kompaktowanie bazy oznacza usunięcie wszelkiej niewykorzystanej przestrzeni
  w jej plikach. Istnieją dwa typy: Kompaktowanie pliku nazw i pliku partii.
  </p>
  
  <h3>Kompaktowanie pliku nazw</h3>
  <p>
  Z czasem może się okazać, że baza zawiera wiele nazw graczy,
  turniejów, miejsc lub rund, które nie są już używane w żadnej partii.
  Często dzieje się tak po sprawdzeniu pisowni nazw. Nieużywane nazwy marnują
  miejsce w pliku nazw i mogą spowalniać wyszukiwanie nazw.
  Kompaktowanie pliku nazw usuwa wszystkie nazwy, które nie są używane w żadnej partii.
  </p>
  
  <h3>Kompaktowanie pliku partii</h3>
  <p>
  Za każdym razem, gdy partia zostaje zastąpiona lub usunięta, w pliku partii
  pozostaje niewykorzystana przestrzeń (w największym z trzech plików w bazie scidCommunity).
  Kompaktowanie pliku partii usuwa całą niewykorzystaną przestrzeń, nie pozostawiając
  w bazie żadnych usuniętych partii. Zauważ, że ta operacja jest nieodwracalna:
  po Kompaktowaniu usunięte partie znikają na zawsze!
  </p>
  <p>
  Kompaktowanie pliku partii jest też zalecane po <a Sorting>sortowaniu</a>
  bazy, aby zachować zgodność kolejności partii z posortowanym 
  plikiem indeksu.
  </p>
  
  <p>
  Baza danych otwarta z pliku PGN jest ponownie zapisywana w formacie PGN
  podczas porządkowania. Partie zachowują taki sam odstęp między numerami
  posunięć, kolejność znaczników i zakończenia wierszy jak przy <a Export>eksporcie do PGN</a>.
  Dzięki temu plik zachowuje układ ustawiony w preferencjach, a nie ten, który miał przed otwarciem.
  </p>
  
  <p><footer>(Updated: scidCommunity, November 2026)</footer></p>
}


####################
### Pomoc dla narzędzi obsługi technicznej bazy danych:

set helpTitle(P,Maintenance) "Okno narzędzi bazy danych"
set helpText(P,Maintenance) {<h1>Okno narzędzi bazy danych</h1>
  <p>
  scidCommunity udostępnia wiele narzędzi do utrzymania porządków w bazie danych,
  dostępnych z menu <a Menus Database>Baza danych</a> scidCommunity. Funkcje
  <a Compact>Kompaktowanie</a> i <a Sorting>sortowanie</a>
  bazy są opisane na osobnych stronach pomocy.
  </p>
  
  <h3>Okno narzędzi bazy danych</h3>
  <p>
  Większość porządkowania baz scidCommunity można wykonać w oknie <b>Narzędzia bazy danych</b>,
  które można otworzyć z menu <menu>Baza danych: Narzędzia bazy danych</menu>
  albo skrótem <b>Ctrl+M</b>.
  </p>
  <p>
  Możesz użyć tego okna do zarządzania <a Flags>Flagami partii</a>,
  sprawdzania pisowni nazw, <a Compact> Kompaktowania</a> albo <a Sorting>Sortowania</a>
  bazy danych. Zauważ, że wszystkie operacje niedostępne
  dla bieżącej bazy (na przykład dlatego, że jest tylko do odczytu
  albo jest plikiem <a PGN>PGN</a>) będą wyszarzone.
  </p>
  
  <h3><name Twins>Usuwanie duplikatów partii</name></h3>
  <p>
  Menu <menu>Baza danych: Narzędzia bazy danych</menu> zawiera polecenie
  <menu>Usuń duplikaty partii...</menu> służące do wykrywania dodatkowych kopii
  (duplikatów) partii w bazie.
  Polecenie to znajduje wszystkie duplikaty partii i dla każdej pary
  oznacza krótszą partię jako usuniętą, pozostawiając dłuższą nieusuniętą.
  Dwie partie uznaje się za duplikaty, jeśli ich gracze
  (i ewentualnie inne tagi, które można opcjonalnie określić) dokładnie się zgadzają.
  </p>
  <p>
  Jeśli zaznaczono opcję „takie same posunięcia”, każda para partii musi
  mieć identyczne posunięcia do długości krótszej partii (lub do 60.
  posunięcia, w zależności od tego, co nastąpi pierwsze), aby uznać je za duplikaty.
  </p>
  <p>
  Po usunięciu (oznaczeniu flagą Usunięta) duplikatów warto sprawdzić, czy każda usunięta partia
  rzeczywiście jest kopią innej partii. Można to łatwo zrobić, jeśli w
  oknie dialogowym usuwania duplikatów zaznaczono opcję „<b>Ustaw filtr na
  wszystkie usunięte duplikaty</b>”. Filtr będzie teraz zawierał wszystkie
  usunięte partie. Można je przeglądać (za pomocą klawiszy <b>p</b>
  i <b>n</b>) w oknie <term>sprawdzania duplikatów</term> (dostępnym z menu
  Narzędzia bazy danych  lub skrótem klawiszowym <b>Ctrl+Shift+T</b>), aby
  zweryfikować, ,że każda partia została usunięta, ponieważ rzeczywiście
  jest duplikatem innej partii.
  </p>
  
  <h3><name Editing>Edytowanie nazw graczy, turniejów, miejsc i rund</name></h3>
  <p>
  W swoich bazach danych można znaleźć błędnie zapisane nazwy i chcieć je
  poprawić. Można to zrobić w scidCommunity za pomocą okna <term>Edytora
  nazw</term> (skrót klawiszowy: <b>Control+Shift+N</b>), dostępnego z
  podmenu <menu>Baza danych: Narzędzia bazy danych</menu>.
  </p>
  <p>
  Każda unikalna nazwa jest przechowywana w pliku nazw tylko raz, więc
  zmiana nazwy w rzeczywistości zmienia wszystkie jej wystąpienia.
  </p>
  <p>
  Pole <b>Zamień</b> obsługuje również znak wieloznaczny <b>*</b>, dzięki czemu jedną operacją
  można zmienić wszystkie pasujące nazwy: <b>1*</b> oznacza każdą nazwę zaczynającą się od „1”,
  <b>*Whelan</b> — każdą nazwę kończącą się na „Whelan”, a <b>*</b> — dowolną nazwę.
  Znaki wieloznaczne działają w nazwach graczy, turniejów, miejsc rozgrywek i rund, a także
  w nazwisku gracza podczas edycji rankingów. Wyszukiwanie rozróżnia wielkość
  liter, tak samo jak przy dopasowaniu dokładnej nazwy.
</p>
  
  <h3><name Spellcheck>Sprawdzanie pisowni nazw</name></h3>
  <p>
  scidCommunity zawiera plik do sprawdzania pisowni o nazwie
  <b>spelling.ssp</b>, służący do poprawiania nazw graczy,
  turniejów, miejsc i rund.
  scidCommunity próbuje wczytać ten plik przy każdym uruchomieniu;  jeśli
  się nie wczyta, możesz otworzyć go z menu <menu>Opcje : Zasoby</menu>.
  </p>
  <p>
  Po wczytaniu pliku możesz używać go na
  bazie scidCommunity za pomocą poleceń  w menu
  <menu>Baza danych: Pisownia nazw</menu> albo z okna Narzędzia bazy danych.
  </p>
  <p>
  Gdy sprawdzasz pisownię nazw bazy, scidCommunity tworzy listę poprawek, którą
  możesz edytować przed faktycznym zastosowaniem zmian, więc możesz usunąć
  każdą poprawkę, której nie chcesz wprowadzać.
  </p>
  <p>
  Sprawdzanie pisowni nazw jest szczególnie przydatne do standaryzacji bazy
  danych, tak aby wszystkie wystąpienia danego gracza były zapisywane
  w ten sam sposób. Na przykład standardowy plik sprawdzania pisowni zmieni nazwy
  „Kramnik,V.”, „Vladimir Kramnik” i „V. Kramnik” na „Kramnik, Vladimir”.
  </p>
  <p>
  Plik sprawdzania pisowni ma jeszcze jedno dodatkowe zastosowanie:
  po wczytaniu jego dane o graczach są wykorzystywane
  do wzbogacenia okna <a PInfo>informacji o graczu</a> oraz okna
  <a Crosstable>Tabeli turniejowej</a>: dla każdego zawodnika 
  znajdującego się w pliku zobaczysz tytuł mistrzowski FIDE 
  (<b>gm</b> = arcymistrz międzynarodowy, <b>im</b> = mistrz międzynarodowy itd.)
  oraz informację o kraju. W dostarczanym z scidCommunity pliku
  <b>spelling.ssp</b> znajduje się ponad 6500 silnych graczy 
  z przeszłości i obecnych.
  </p>
  
  <h3><name Ratings>Dodawanie rankingów Elo do partii</name></h3>
  <p>
  Przycisk "Dodaj rankingi ELO " w oknie <b>Baza danych: Pisownia nazw</b> powoduje, że scidCommunity
  przeszukuje bieżącą bazę w poszukiwaniu partii, w których gracz nie ma
  rankingu, ale plik sprawdzania pisowni zawiera ranking Elo dla tego
  gracza na datę partii. scidCommunity automatycznie doda wszystkie takie rankingi.
  Jest to bardzo przydatne w bazie partii na poziomie mistrzowskim,
  która ma niewiele rankingów.
  </p>
  <p>
  Plik sprawdzania pisowni "spelling.ssp" dołączony do scidCommunity nie zawiera
  informacji o rankingach Elo potrzebnych dla tej funkcji, ale większa jego wersja
  o nazwie "ratings.ssp" jest dostępna na stronie internetowej
  <url http://scid.sourceforge.net/>scidCommunity website</url>.
  </p>
  
  <h3><name Cleaner>Porządkowanie...</name></h3>
  <p>
  Okno <term>Narzędzia bazy danych</term> programu scidCommunity (dostępne z Okna narzędzi bazy danych )
  to narzędzia do wykonywania porządkowania bazy danych za pomocą jednej operacji. 
  Można wybrać, jakie zadania chce się wykonać, a scidCommunity wykona je na aktualnej bazie danych bez
  konieczności interakcji użytkownika. Jest to szczególnie przydatne przy
  obsłudze dużych baz danych.
  </p>
  
  <h3>Ustawianie automatycznie wczytywanej partii bazy danych</h3>
  <p>
  Partia <term>autoload</term> bazy danych to partia automatycznie wczytywana
  przy każdym otwarciu tej bazy danych. Aby zmienić partię autoload bazy
  danych, użyj przycisku „Autoload game number...”. Jeśli zawsze chcesz, by
  otwierana była ostatnia partia bazy danych (niezależnie od faktycznej
  liczby partii w bazie), wystarczy ustawić bardzo dużą liczbę, np.
  9999999.
  </p>
 

 
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Sortowanie bazy danych:

set helpTitle(P,Sorting) "Sortowanie bazy danych"
set helpText(P,Sorting) {<h1>Sortowanie bazy danych</h1>
  <p>
  Funkcja <term>sortowania</term> sortuje wszystkie partie w bazie danych.
  Możesz wybrać kilka kryteriów sortowania.
  Gdy dwie partie są równe wg pierwszego kryterium, są sortowane
  wg drugiego i tak dalej.
  </p>
  
  <h3>Kryteria sortowania</h3>
  <p>
  Dostępne kryteria sortowania to:
  </p>
  <ul>
  <li> Data (najstarsze partie pierwsze)</li>
  <li> Rok (tak jak data, ale tylko rok)</li>
  <li> Nazwa turnieju</li>
  <li> Nazwa miejsca</li>
  <li> Kraj (ostatnie 3 litery nazwy miejsca)</li>
  <li> Nazwa rundy</li>
  <li> Nazwisko białych</li>
  <li> Ranking (średnia rankingów białych i czarnych, najwyższy pierwszy)</li>
  <li> Nazwisko czarnych</li>
  <li> Wynik (wygrane białych, potem remisy, potem wygrane czarnych)</li>
  <li> Długość (liczba pełnych posunięć w partii)</li>
  <li> ECO (kod <a ECO>Encyklopedii Debiutów Szachowych</a>)</li>
  </ul>
  
  <h3>Wyniki sortowania</h3>
  <p>
  Gdy sortujesz bazę scidCommunity, która nie jest otwarta tylko do odczytu, wyniki
  sortowania są zapisywane, więc kolejność partii w bazie zostaje
  trwale zmieniona. Jeśli chcesz, aby wyniki sortowania były
  tymczasowe, najpierw ustaw bazę jako tylko do odczytu poleceniem
  <b>File: Read-only</b>.
  </p>
  <p>
  Gdy sortujesz bazę tylko do odczytu albo plik PGN,
  wyników sortowania nie można zapisać, więc posortowana kolejność partii
  zostanie utracona po zamknięciu pliku.
  </p>
  <p>
  Zauważ, że sortowanie bazy resetuje <a Searches Filter>filtr wyszukiwania</a>,
  tak aby zawierał wszystkie partie.
  </p>
  
  <h3>Ważna uwaga o sortowaniu baz danych:</h3>
  <p>
  Gdy baza jest sortowana, plik indeksu jest zmieniany, ale plik partii
  nie jest zmieniany. Oznacza to, że sortowanie bazy pozostawi rekordy
  pliku partii w pomieszanej kolejności względem pliku indeksu. To naprawdę może
  <b>spowolnić</b> działanie <a Tree>drzewa wariantów</a> oraz wyszukiwania pozycji i wg materiał/wzorce,
  więc po sortowaniu należy ponownie kompaktować
  bazę przez <a Compact>Kompaktuj bazę danych...</a>, aby zachować
  dobrą wydajność wyszukiwania.
  </p>
  <p>
  Zauważ, że tylko baza posortowana wg kodów <a ECO>ECO</a> może używać szybkich
  trybów wyszukiwania drzewa. To jednak również wymaga
  kompaktowania bazy po procedurze sortowania!
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Flagi:

set helpTitle(P,Flags) "Flagi partii"
set helpText(P,Flags) {<h1>Flagi partii</h1>
  
  <p>
  <term>Flaga</term> jest wskaźnikiem pewnej cechy szachowej,
  który można włączać i wyłączać dla każdej partii w bazie danych.
  Istnieje 13 flag ustawianych przez użytkownika, które można
  bezpośrednio ustawić dla każdej partii. Spośród nich tylko flaga
  <b>Usunięta</b> ma szczególne znaczenie: partie z włączoną flagą 
  <b>Usunięta</b> są oznaczone do usunięcia i zostaną usunięte po
  poleceniu<a Compact>Kompaktuj bazę danych...</a> .
  </p>
  <p>
  Pozostałe 12 flag ustawianych przez użytkownika i ich symbole to:
  </p>
  
  <ul>
  <li>Debiut białych (W)</li>
  <li>Debiut czarnych (B)</li>
  <li>Środkowa faza gry (M)</li>
  <li>Końcówka (E)</li>
  <li>Nowinka (N)</li>
  <li>Struktura pionowa (P)</li>
  <li>Taktyka (T)</li>
  <li>Gra na skrzydle hetmańskim (Q)</li>
  <li>Gra na skrzydle królewskim (K)</li>
  <li>Błyskotliwa partia (!)</li>
  <li>Błąd (?)</li>
  <li>Zdefiniowana przez użytkownika (U)</li>
  </ul>

  <p>
  Od scidCommunity v.4.0 dostępnych jest dodatkowych 6 własnych flag dla
  indywidualnego użycia. Flagi te są specyficzne dla każdej bazy, a ich
  tekstowy opis można ustawić w oknie <a Maintenance>Okno narzędzi bazy danych</a>.
  W oknie Lista partii, oknie Informacji o partii itd. wyświetlają się
  jako liczby (1) .. (6). W przypadku <a Searches Header>wyszukiwań wg Nagłówka</a>
  działają dokładnie jak flagi zdefiniowane wyżej.
  </p>
  
  <p>
  Flagę można ustawić dla bieżącej partii, wszystkich partii w filtrze
  lub wszystkich partii bazy za pomocą okna <a Maintenance>Okno narzedzi bazy danych</a>.
  </p>
  <p>
  Możesz użyć <a Searches Header>wyszukiwania wg nagłówka</a>, aby znaleźć wszystkie
  partie w bazie, które mają włączoną lub wyłączoną określoną flagę,
  albo używać flag jako części bardziej złożonych wyszukiwań.
  </p>
  <p>
  Ponieważ wszystkie flagi ustawiane przez użytkownika (z wyjątkiem flagi Usunięta) nie mają 
  żadnego znaczenia dla scidCommunity, można ich używać do każdego celu odpowiadającego twoim potrzebom.
  Na przykład flagi Gra na skrzydle królewskim (K) można użyć do oznaczania natarć pionkowych na
  skrzydle królewskim lub ciężkich ataków figurowych na to skrzydło lub
  nawet do końcówek z wszystkimi pionkami na skrzydle królewskim.
  W zależności od zastosowania flaga niestandardowa może być bardziej odpowiednia.
  </p>
  <p>
  Zauważ, że sensowne używanie flag może znacznie przyspieszyć 
  wyszukiwanie!
  </p>
  <p>
  Następujące funkcje scidCommunity ustawiają lub wymagają flag:
  <ul>
     <li><a OpeningTrainer>Trener debiutów </a>: może oceniać flagi (B) i (W)</li>
     <li><a FindBestMove>Znajdź najlepsze posunięcie</a>: ocenia flagę (T).</li>
     <li><a ReviewSettings>Oznacz zadania taktyczne</a>: ustawia flagę (T).</li>
  </ul>
  </p>
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Okno analizy:

set helpTitle(P,Analysis) "Okno analizy (wycofane)"
set helpText(P,Analysis) {<h1>Okno analizy zostało wycofane</h1>
  <p>
  Okno analizy i jego okno dialogowe adnotacji zostały usunięte. Analiza
  silnikiem odbywa się teraz w <a Engine>oknach silnika</a>: <a ReviewGameButton>Analiza partii</a> i
  <a ReviewMoveButton>Komentarz do posunięcia</a> dodają adnotacje, a
  <a ReviewSettings>Ustaw parametry analizy</a> zawierają opcje tych funkcji.
  Do analizy wielu partii służy funkcja <a BatchAnnotate>Adnotacja zbiorcza</a>.
  </p>

  <p><footer>(Updated: scidCommunity, November 2026)</footer></p>
}

####################
### Okna silnika:

set helpTitle(P,Engine) "Okna silnika"
set helpText(P,Engine) {<h1>Okna silnika</h1>
  <p>
  Silniki w <a Engine>oknach silnika</a> zapewniają bieżącą analizę,
  wykresy ocen, zapisane oceny z chmury oraz panele konfiguracji silnika.
  To jedyne dostępne obecnie okna analizy silnikiem — dawne okno analizy
  zostało wycofane.
  </p>
  <p>
  Otwórz klawiszem <b>F2</b> (pierwsze okno) lub <b>F3</b> (drugie okno), albo przez
  <menu>Narzędzia → Konfiguruj silniki</menu>. Zamknij klawiszem <b>Escape</b>.
  </p>
  
  <h3><name Configure>Konfiguruj silniki</name></h3>
  <p>
  Lista silników zawiera dostępne w tej sesji profile silników. Wybierz profil silnika i kliknij
  <b>Otwórz okno silnika</b> (lub kliknij go dwukrotnie albo naciśnij Enter),
  aby otworzyć okno silnika dla tego profilu. Przyciski <b>Nowy</b>,
  <b>Edytuj</b>, <b>Powiel</b> i <b>Usuń</b> służą do zarządzania profilami silników.
  </p>
  <p>
  Kolumna <term>Skrót</term> pokazuje, który profil uruchamia <b>Okno silnika 1</b> lub <b>2</b>.
  Aby przypisać profil, zaznacz go, otwórz <b>Edytuj</b> i wybierz <b>Brak</b>, <b>Okno 1</b>
  lub <b>Okno 2</b>. Przypisanie jest zapamiętywane na podstawie nazwy profilu, dlatego edycja
  tego profilu, otwarcie innego profilu lub sortowanie listy nie zmienia tego, który silnik uruchamia
  dane okno. Profil może być przypisany tylko do jednego okna naraz;
  jego usunięcie kasuje również przypisanie.
  </p>
  <p>
  Same klawisze skrótów ustawia się w oknie Konfiguracja silników, wybierając
  <b>Klawisze skrótów...</b>. Domyślnie dla okna 1 przypisany jest
  klawisz <b>F2</b>, a dla okna 2 — <b>F3</b>. Przycisk <b>Zmień...</b> pozwala przypisać
  inną kombinację klawiszy. Akceptowany jest tylko klawisz funkcyjny lub kombinacja
  zawierająca <b>Ctrl</b>, <b>Alt</b> albo <b>Command</b>, dzięki czemu silnik nie uruchomi się podczas
  pisania. Klawisz używany już przez inne polecenie lub zarezerwowany przez system operacyjny
  zostanie odrzucony. Przycisk <b>Przywróć F2 i F3</b> przywraca  ustawienia domyślne.
  Dwie pozycje w menu <menu>Narzędzia</menu> podają nazwę uruchamianego silnika i przypisany klawisz.
  Jeśli klawiatura lub środowisko graficzne rezerwuje klawisz  <b>F2</b> (w niektórych systemach służy
  on np. do usypiania), wybierz inny klawisz lub użyj odpowiedniej pozycji menu. W laptopach Mac może
  być konieczne użycie klawisza <b>Fn</b>  razem z klawiszami funkcyjnymi, chyba że włączono standardowe
  klawisze funkcyjne. Dlatego w takim przypadku często wygodniej użyć kombinacji z klawiszem <b>Command</b>.
  </p>
  <p>
  Panel konfiguracji obok listy silników zawiera ustawienia limitów dla
  wybranego profilu: <term>Głębokość</term> i <term>Czas (ms)</term>.
  Są one przypisane do profilu, więc korzystają z nich wszystkie okna
  i automatyczne analizy uruchamiające dany silnik. Te same wartości są
  wyświetlane na pasku narzędzi okna silnika. Pozostaw puste pole, aby
  nie ustawiać limitu. Jeśli oba pola są puste, profil nie ma żadnych limitów.
  </p>
 
  <h3>Przyciski</h3>
  <ul>
  <li><b>Start/Stop</b> <button tb_eng_on>: Uruchamia lub zatrzymuje analizę.
    Przycisk pokazuje stan pracy zielonym wskaźnikiem.</li>
  <li><b>Zablokuj silnik</b> <button tb_eng_lock>: Blokuje silnik na bieżącej pozycji.
    Po zablokowaniu silnik analizuje tylko tę pozycję, nawet gdy przechodzisz
    do innych posunięć. Kliknij ponownie, aby odblokować i śledzić bieżącą pozycję.</li>
  <li><b>Dodaj posunięcie</b> <button tb_eng_addbestmove>: Dodaje do partii najlepsze
    posunięcie silnika. Można też nacisnąć klawisz <b>spacji</b>, aby wykonać najlepsze posunięcie silnika
    (przy włączonej funkcji MultiPV wykonywane jest posunięcie z pierwszego wariantu).</li>
  <li><b>Dodaj wszystkie linie</b> <button tb_eng_addlines>: Dodaje wszystkie
    linie MultiPV jako warianty. Przy pierwszym posunięciu każdej linii
    zapisywana jest nazwa silnika i jego ocena z punktu widzenia białych,
    wraz z głębokością analizy (np. <i>Stockfish [%eval +0.85,24]</i>). Ponowne dodanie tych samych linii
    w tej samej pozycji nie powoduje powielania wariantów — istniejące
    linie otrzymują nowe oceny. Na końcu partii pierwsza linia jest
    kontynuacją partii, a pozostałe stają się jej wariantami.</li>
  <li><b>Dokończ partię</b> <button tb_finish_off>: Rozgrywa pozostałą część partii silnikami wybranymi
    dla obu stron w oknie dialogowym. Każdy silnik ma własny limit czasu i głębokość analizy.
	Ten sam przycisk zatrzymuje rozgrywanie. Posunięcia są wykonywane bez komentarzy — do tego służy
    funkcja Analiza partii.</li>
  <li><b>Konfiguracja</b> <button tb_eng_config>: Pokazuje lub ukrywa panel
    konfiguracji silnika.</li>
  <li><a ReviewGameButton><b>Analiza partii</b></a>: analizuje linię, w której
    znajduje się kursor — główną lub wybrany wariant — aż do jej ostatniego
    posunięcia, sprawdzając każdą pozycję.</li>
  <li><a ReviewMoveButton><b>Komentarz do posunięcia</b></a>: Opisuje aktualnie
    wybrane posunięcie i nic więcej.</li>
  <li><a ReviewSettings><b>Ustaw parametry analizy</b></a>: Głębokość analizy,
    liczba wariantów oraz głębokość, na którą czeka komentarz do posunięcia.</li>
  <li><a ToolsWhatThreat><b>Jakie jest zagrożenie?</b></a>: pyta silnik o zagrożenie ze strony
    gracza na posunięciu. Krótkie wyszukiwanie na osobnym połączeniu z silnikiem; odpowiedź zapisuje
	w komentarzu do bieżącego posunięcia.</li>
  </ul>

  <h3>Sterowanie</h3>
  <ul>
  <li><b>Linie (MultiPV)</b>: Liczba wyświetlanych wariantów.
    Większa wartość pokazuje więcej możliwych posunięć. Dostępny zakres zależy od silnika.</li>
  <li><b>Głębokość</b>: Maksymalna głębokość analizy. Pozostaw puste, aby nie ustawiać limitu.</li>
  <li><b>Czas (ms)</b>: Czas analizy każdej pozycji w milisekundach.
    Pozostaw puste, aby nie ustawiać limitu.</li>
  <li><b>Autouruchamianie</b>: Po osiągnięciu ustawionych limitów automatycznie
    rozpoczyna analizę kolejnych pozycji w głównej linii, aby utworzyć pełną ocenę partii.</li>
  <li><b>CPUs</b>: Liczba wątków CPU dla silnika.</li>
  <li><b>Hash</b>: Rozmiar pamięci hash silnika w MB.</li>
  </ul>

  <h3>Panele wyświetlania</h3>
  <ul>
  <li><b>Oceny Lichess</b>: Pokazuje zapisane oceny z chmury Lichess
    (cloud eval) lub z wcześniejszej lokalnej analizy. Automatycznie
    odpytuje Lichess, gdy nie istnieje żadna lokalna ocena.</li>
  <li><b>Nagłówek</b>: Pokazuje czas, liczbę węzłów (kN/s), % Hash, trafienia w bazie końcówek.</li>
  <li><b>PV Linie</b>: Główne warianty z ocenami i głębokością. Kliknij
    na posunięcie, aby zobaczyć wyskakującą szachownicę z tą pozycją.</li>
  <li><b>Wykres</b>: Wykres oceny w trakcie całej partii. Pokazuje
    dokładność gracza na podstawie strat w centypionach względem optymalnych posunięć.</li>
  <li><b>Debug</b>: Surowy log komunikacji z silnikiem (można włączać i wyłączać).</li>
  </ul>

  <h3>Wykres ocen i dokładność gry</h3>
  <p>
  Wykres pokazuje oceny w trakcie partii. Kliknięcie w dowolnym miejscu
  wykresu przenosi do tej pozycji. Procent dokładności pokazuje,
  jak dobrze gracz podążał za rekomendacjami silnika, obliczany
  ze strat centypionowych na każdym posunięciu.
  </p>
  
  <h3>Adnotacje z wykresu analizy silnika</h3>
  <p>
  Podczas tworzenia wykresu oceny są przechowywane w pamięci dla bieżącej
  partii. Naciśnij <b>Ctrl+Shift+A</b>, aby zapisać je w partii:
  każda oceniona pozycja otrzyma komentarz <b>[%eval ...]</b>, a wynikające
  z ocen adnotacje (symbole NAG oceniające jakość posunięcia, komentarze
  z oceną i warianty z najlepszą linią) zostaną utworzone zgodnie
  z ustawieniami zapisanymi w Ustaw parametry analizy. Czas na posunięcie nie
  jest pobierany z tych ustawień. Wykorzystywane są oceny zebrane już
  podczas tworzenia wykresu, z czasem ustawionym w opcji Autorun okna silnika.
  </p>
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}



####################
### Pomoc plików EPD:

set helpTitle(P,EPD) "Pliki EPD"
set helpText(P,EPD) {<h1>Pliki EPD</h1>
  <p>
  Plik EPD (extended position description, rozszerzony opis pozycji) to zbiór
  pozycji, w którym każda pozycja ma przypisany pewien tekst. Podobnie jak
  <a PGN>PGN</a>, jest to powszechny standard informacji szachowych.
  </p>
  <p>
  Plik EPD zawiera wiele zdefiniowanych kodów operacji <term>opcode’ów</term> (pól),
  które w pliku są oddzielane średnikami (<b>;</b>), a w oknie EPD
  scidCommunity są pokazywane w osobnych wierszach, aby ułatwić edycję.
  Średnik wewnątrz pola EPD jest przez scidCommunity zapisywany jako
  "<b>\s</b>", aby odróżnić go od znacznika końca pola.
  Każda pozycja i odpowiadające jej opcode’y są zapisane w pliku EPD w jednym
  wierszu.
  </p>
  <p>
  Standardowe kody operacji EPD obejmują:
  <ul>
  <li><b>acd</b> — Głębokość analizy wyrażona w liczbie półposunięć (ply).</li>
  <li><b>acn</b> — Liczba przeanalizowanych węzłów.</li>
  <li><b>acs</b> — Czas analizy w sekundach.</li>
  <li><b>bm</b>  — Najlepsze posunięcie.</li>
  <li> <b>ce</b> Ocena w centypionach: ocena w setnych częściach pionka
  z perspektywy <b>strony na posunięciu</b>. Ocena <b>[%eval]</b> z analizy
  jest podawana w pionkach z perspektywy Białych. </li>
  <li><b>cX</b>  — Komentarz wyjaśniający zadanie.</li>
  <li><b>eco</b> - Kod debiutowy systemu <a ECO>ECO</a>.</li>
  <li><b>id</b>  - Unikalny identyfikator pozycji.</li>
  <li><b>nic</b> - Kod debiutowy systemu <i>New In Chess</i>.</li>
  <li><b>pm</b>  — Proponowane posunięcie.</li>
  <li><b>pv</b>  — Główny wariant analizy.</li>
  </ul>
  </p>
  <p>
  Pliki EPD mają wiele zastosowań: scidCommunity wykorzystuje plik EPD do
  klasyfikowania partii wg systemu <a ECO>Encyklopedii Debiutów
  Szachowych</a> (ECO), a użytkownik może utworzyć plik EPD dla swojego
  repertuaru debiutowego, dodając komentarze do pozycji, które często osiąga w partiach.
  </p>
  <p>
  Możesz otworzyć istniejący plik EPD za pomocą polecenia <menu>Plik / Otwórz</menu>
  w oknie głównym (lub przekazując go z poziomu wiersza poleceń), albo otworzyć/utworzyć plik
  z poziomu menu <menu>Okna / Okno EPD...</menu>. W oknie EPD jego
  własne menu <menu>Plik</menu> zawiera również polecenia <menu>Nowy</menu> oraz <menu>Otwórz</menu>.
  W dowolnym momencie mogą być otwarte maksymalnie cztery pliki EPD.
  </p>
  
  <h3>Okna EPD</h3>
  <p>
  Dla każdego otwartego pliku EPD zobaczysz okno przedstawiające kody operacji (opcody)
  dla bieżącej pozycji. Nie ma osobnego kroku „Zapisz” (Store) dla edytowanych kodów operacji:
  tekst jest zapisywany automatycznie za każdym razem, gdy przechodzisz do innej
  pozycji lub przesuwasz kursor myszy poza edytor tekstu. Użyj polecenia
  <menu>Plik / Zapisz</menu> w oknie EPD (lub <b>Ctrl+S</b>), aby zapisać plik na dysku.
  </p>
  
  <h3>Nawigacja po plikach EPD</h3>
  <p>
  Przeglądaj pozycje, klikając je na liście po lewej stronie, lub użyj skrótów
  <b>Ctrl+Dół</b> (następna pozycja) i <b>Ctrl+Góra</b> (poprzednia pozycja).
  Lista wyświetla ciąg FEN składający się z czterech pól dla każdej pozycji
  wraz z numerem wiersza. Wczytanie pozycji usuwa bieżącą partię i ustawia wczytaną
  pozycję jako początkową.
  </p>
  <p>
  Menu <menu>Narzędzia</menu> w oknie EPD zawiera również polecenia :
  <menu>Dodaj pozycję</menu> (wstawia aktualną pozycję z szachownicy), <menu>Znajdź pozycję w
  partii</menu> (przejście do najgłębszego półposunięcia pasującego do EPD) oraz
  <menu>Wklej analizę</menu> (skopiowanie kodów operacji z pracującego silnika do
  bieżącego tekstu EPD).
  </p>

  <h3>Analizowanie</h3>
  <p>
  Pliki EPD można automatycznie opisywać, wybierając
  <menu>Narzędzia / Analizuj pozycje...</menu>. W oknie dialogowym można
  ustawić czas analizy każdej pozycji, wybrać silnik <term>UCI</term>
  (z <a Engine Configure>listy skonfigurowanych silników</a>) oraz tryb:
  <b>Zlicz najlepsze posunięcia</b> (zlicza tylko, jak często silnik zgadza
  się z kodami <b>bm</b>/<b>am</b>, bez zmieniania pliku), <b>Dodaj adnotacje</b> (dodaje kody analizy
  do każdej pozycji) lub <b>Obie</b>. Następnie scidCommunity analizuje kolejno wszystkie pozycje
  i dodaje do nich kody EPD: acd, acn, ce, dm i pv.
  </p>
  <p>
  Analiza odbywa się w <em>oknie silnika</em>: zadanie otwiera okno wybranego silnika (lub uaktywnia
  już otwarte okno z tym silnikiem) i steruje nim, analizując pozycje kolejno, jedną po drugiej.
  Do analizy wykorzystywane są silnik, jego opcje i ustawienie MultiPV z tego okna,
  więc głębokość, ocena i wariant główny w raporcie odpowiadają temu, co można było obserwować w oknie.
  Ustawienie <b>Sekund na pozycję</b> określa czas przydzielony oknu na analizę każdej pozycji.
  Na czas zadania limity głębokości i czasu ustawione w oknie zostają pominięte (na pasku
  narzędzi wyświetlany jest przydzielony czas), a każda pozycja jest analizowana przez określoną
  liczbę sekund. Własne limity okna nie przerywają więc analizy przed czasem. Jeśli analiza pozycji
  zakończy się wcześniej, np. po znalezieniu wymuszonego mata, program przechodzi do następnej
  pozycji. Po zakończeniu zadania przywracane są zwykłe limity. Ustawienia profilu silnika
  nie są zmieniane. Funkcja Autoscan zostaje wyłączona na czas zadania i ponownie włączona po
  jego zakończeniu, ponieważ skanowanie powodowałoby analizowanie pozycji, których zadanie  nie zleciło.
  Nagłówek raportu zawiera nazwę silnika, okna oraz limity  wyszukiwania.
  Pełny wariant główny jest zapisywany w kodzie EPD <b>pv</b>,
  nawet jeśli w oknie silnika jest wyświetlany w skróconej postaci.
  Zapisany raport tekstowy zawiera tylko posunięcie, zgodność, czas, głębokość, ocenę i FEN.
  Przycisk <b>Zatrzymaj</b> w oknie EPD, zamknięcie tego okna lub zamknięcie okna
  silnika kończy analizę.
  </p>
  <p>
  Zaznacz opcję <b>Zapisz wyniki do pliku</b>, aby zapisać wyniki dla poszczególnych pozycji w pliku
  tekstowym. Każdy wiersz zawiera: numer pozycji, poszukiwane posunięcie z pliku EPD,
  posunięcie znalezione przez silnik, dopasowanie PRAWDA/FAŁSZ (TRUE/FALSE), głębokość, ocenę oraz
  ciąg FEN. Podsumowanie na końcu pliku (stopka) przedstawia łączną liczbę znalezionych najlepszych posunięć.
  </p>
  
  <h3>Usuwanie pól EPD</h3>
  <p>
  Pliki EPD znalezione w Internecie mogą zawierać pola, które Cię nie
  interesują, a które mogą zajmować dużo miejsca w pliku.
  Na przykład plik EPD z ocenami komputerowymi może zawierać pola ce, acd,
  acn, pm, pv i id, ale możesz potrzebować tylko pól ce i pv.
  </p>
  <p>
  Usuń kod operacji ze wszystkich pozycji, wybierając opcję
  <menu>Narzędzia / Usuń kody operacyjne...</menu> (lub <b>Ctrl+O</b>), a następnie wprowadź
  nazwę kodu operacji (bez spacji na końcu). Plik EPD nie zostanie zapisany na
  dysku, dopóki nie użyjesz polecenia <menu>Plik / Zapisz</menu>.
  </p>

  <h3>Pasek stanu okna EPD</h3>
  <p>
  Pasek stanu wyświetla:
  <ul>
 <li>nazwę pliku (na pasku tytułu okna);</li>
  <li>stan pliku: <b>zmieniony</b>, jeśli plik zawiera niezapisane zmiany, lub
  <b>tylko do odczytu</b>, jeśli nie można go zapisać;</li>
  <li>liczbę pozycji w pliku;</li>
  <li>listę dozwolonych posunięć z bieżącej pozycji, które prowadzą do innych
  pozycji w tym pliku EPD (jeśli istnieją).</li>
  </ul>
  Podczas analizy pasek stanu wyświetla zamiast tego nazwę silnika
  oraz czas analizy jednej pozycji.
  </p>
  <p><footer>(Zaktualizowano: scidCommunity, lipiec 2026)</footer></p>
}


####################
### Pomoc: Raporty:

set helpTitle(P,Reports) "Raporty"
set helpText(P,Reports) {<h1>Raporty</h1>
  <p>
  <term>Raport</term> w scidCommunity to dokument zawierający informacje o
  konkretnej pozycji i/lub graczu. scidCommunity może wygenerować dwa
  typy raportów: Raporty debiutowe i Raporty o graczu.
  </p>
  
  <h3><name Opening>Raport debiutowy</name></h3>
  <p>
  scidCommunity może przygotować <term>Raport debiutowy</term>, który pokazuje
  interesujące fakty o pozycji debiutowej. Aby wygenerować Raport debiutowy,
  najpierw upewnij się, że wyświetlana pozycja jest tą, dla której chcesz uzyskać raport,
  a następnie wybierz <b>Raport debiutowy</b> z menu <b>Narzędzia</b>.
  </p>
  <p>
  Okno <term>Raport debiutowy</term> wyświetla wyniki raportu wygenerowanego
  przez scidCommunity. Menu <b>Plik</b> zawiera polecenia do zapisania raportu
  do pliku w formacie zwykłego tekstu albo HTML.
  </p>
  <p>
  Pierwsze sekcje raportu przedstawiają informacje o partiach, w których osiągnięto daną pozycję,
  oraz o posunięciach wykonywanych z tej pozycji. Możesz zobaczyć, czy dany 
  debiut staje się coraz popularniejszy, czy występuje w nim wiele krótkich remisów oraz jakie kolejności posunięć
  (transpozycje) prowadzą do tej pozycji.
  </p>
  <p>
  Sekcja Motywów pozycyjnych (Posunięcia i motywy) podaje częstość występowania pewnych
  typowych motywów pozycyjnych w partiach raportu. W tym celu badanych
  jest pierwszych 20 posunięć każdej partii (czyli pierwsze 40 pozycji
  każdej partii po pozycji startowej). Aby zostać zaliczona jako zawierająca dany motyw,
  partia musi zawierać ten konkretny motyw w co najmniej 4 pozycjach z pierwszych 20 posunięć. 
  Pozwala to uniknąć zniekształcenia wyników przez krótkotrwałe wystąpienie motywu (np.
  izolowany pion hetmański, który jest szybko zbity).
  </p>
  <p>
  Ostatnią i największą częścią raportu jest Tabela teorii. Podczas zapisywania
  raportu do pliku można wybrać zapis samej tabeli teorii, skróconego raportu
  bez tabeli teorii albo całego raportu.
  </p>
  <p>
  Prawie wszystkie sekcje raportu można włączać lub wyłączać oraz odpowiednio
  regulować w opcjach raportu debiutowego, dzięki czemu można dostosować raport
  tak, by pokazywał tylko interesujące informacje.
  </p>
  <p>
  Większość informacji w oknie raportu, które są wyświetlane kolorami,
  uruchamia pewną akcję po kliknięciu lewym przyciskiem myszy. Na przykład
  można kliknąć odsyłacz do partii, aby ją wczytać, albo kliknąć motyw
  pozycyjny, aby ustawić filtr tak, by zawierał tylko partie raportu,
  w których ten motyw wystąpił.
  </p>
  <p>
  Wybranie <term>Scal tylko unikatowe partie</term> spowoduje połączenie partii z
  raportu debiutowego z aktualnie wyświetlaną partią. Spowoduje to
  dołączenie całych partii jako wariantów do bieżącej partii,
  wraz z pełnymi danymi partii.
  </p>
  
  <h4>Ulubione</h4>
  <p>
  Menu <menu>Ulubione</menu> w oknie raportu pozwala utrzymywać
  kolekcję ulubionych pozycji debiutowych i łatwo generować
  raporty debiutowe dla wszystkich tych pozycji. Wybranie opcji
  "Dodaj raport..." z menu Ulubione doda bieżącą pozycję jako ulubioną
  pozycję raportu; pojawi się prośba o podanie nazwy, która będzie używana
  jako nazwa pliku podczas generowania ulubionych raportów.
  </p>
  <p>
  Wybierz "Generuj raporty..." z menu Ulubione, aby wygenerować raport
  dla każdej zapisanej pozycji na podstawie bieżącej bazy danych.
  Pojawi się okno dialogowe pozwalające określić typ i format raportu
  oraz katalog, w którym pliki raportów zostaną zapisane. Do każdej nazwy
  pliku raportu zostanie dodany odpowiednie rozszerzenie dla wybranego formatu
  (np. ".html" dla formatu HTML).
  </p>
  
  <h3><name Player>Raport o graczu</name></h3>
  <p>
  <term>Raport o graczu</term> jest bardzo podobny do raportu debiutowego,
  ale zawiera informacje o partiach jednego gracza grającego białymi lub
  czarnymi. Można wygenerować raport o graczu z menu <b>Narzędzia</b> lub z okna
  <a PInfo>Informacje o graczu</a>.
  </p>
  <p>
  Raport można utworzyć dla wszystkich partii danego
  gracza rozegranych określonym kolorem lub tylko dla tych partii,
  w których osiągnięto pozycję aktualnie widoczną na szachownicy w oknie głównym.
  </p>
  
  <h3>Limity</h3>
  <p>
  Dla większości danych generowanych przez raporty obowiązuje limit 2000 partii,
  więc jeśli pozycja raportu występuje w ponad 2000 partiach, niektóre wyniki
  mogą być nieco niedokładne.
  </p>
  <p>
  Dodatkowo istnieje limit 500 partii dla Tabeli teorii. Jeśli pozycja raportu
  występuje w ponad 500 partiach, do wygenerowania tabeli teorii zostanie wykorzystanych tylko
  500 partii o najwyższym średnim rankingu Elo. Liczbę partii używanych do
  generowania Tabeli teorii można zmienić w opcjach raportu.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}


####################
### Pomoc Player Finder:

set helpTitle(P,PList) "Okno wyszukiwarki graczy"
set helpText(P,PList) {<h1>Okno wyszukiwarki graczy </h1>
  <p>
  Okno <term>Wyszukiwarki graczy</term> wyświetla listę nazwisk graczy w
  aktualnej bazie danych. Wybranie gracza otworzy okno <a PInfo>Okno 
  informacji o graczu</a>, pokazujące bardziej szczegółowe 
  informacje o tym graczu.
  </p>
  <p>
  Wyświetlanych jest pięć kolumn pokazujących nazwisko każdego gracza,
  najwyższy ranking Elo, liczbę rozegranych partii oraz rok jego najstarszej 
  i najnowszej partii.
  Kliknij na nagłówek dowolnej kolumny u góry listy, aby sortować listę 
  wg tej kolumny.
  </p>
  <p>
  Elementy sterujące pod listą pozwalają filtrować jej zawartość.
  Można zmienić maksymalną liczbę wyświetlanych graczy, wpisać
  początek nazwiska (bez rozróżniania wielkich i małych liter), np. „ada”, aby wyszukać „Adams”,
  oraz ograniczyć zakres rankingu Elo i liczby rozegranych partii.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Pomoc Player Info:

set helpTitle(P,PInfo) "Okno informacji o graczu"
set helpText(P,PInfo) {<h1>Okno informacji o graczu</h1>
  <p>
  
  Okno <term>Informacje o graczu</term> jest tworzone lub aktualizowane za 
  każdym razem, gdy klikniesz lewym przyciskiem myszy na nazwisko gracza
  w oknie Informacji o partii (pod szachownicą) lub w oknie <a Crosstable>Tabeli turniejowej</a>.
  </p>
  <p>
  Wyświetla ono przydatne informacje o graczu, w tym jego
  wyniki białymi i czarnymi, ulubione debiuty (wg <a ECO>kodu
  ECO</a>) oraz historię rankingu.<br>
  Dane historii Elo mogą być opcjonalnie pobierane z aktualnej bazy danych
  lub z pliku sprawdzania pisowni / pliku rankingowego. Jeśli używasz rzeczywistego pliku
  rankingów, można też wyświetlić okresy, dla których w bazie danych
  nie ma partii.<br> Plik rankingów z ponad 300 000 zarejestrowanych graczy FIDE wraz z
  ich rankingami ELO można pobrać z <url https://sourceforge.net/projects/Scid/files/Player Data/>
  https://sourceforge.net/projects/Scid/files/Player Data/</url>.
  </p>
  <p>
  Wszystkie wyświetlane wartości procentowe oznaczają oczekiwany wynik (wskaźnik
  skuteczności) z perspektywy gracza – więc wyższy procent jest zawsze
  lepszy dla gracza, niezależnie od tego, czy gra białymi czy czarnymi.
  </p>
  <p>
  Historię rankingu gracza można obejrzeć na wykresie, naciskając
  przycisk <a Graphs Rating>Wykres rankingu</a>.
  </p>
  <p>
  Każdą liczbę wyświetloną w kolorze czerwonym można kliknąć lewym
  przyciskiem myszy, aby ustawić <a Searches Filter>filtr</a> na partie, które ona reprezentuje.
  </p>
  <p>
  Jeśli aktualna wersja pliku rankingów (patrz <url
  http://Scid.sourceforge.net/>strona internetowa scidCommunity</url>) jest
  dostępna online, mogą być obecne odnośniki do dodatkowych zasobów,
  dostępne za pomocą przeglądarki internetowej, o ile jest dostęp do Internetu. 
  Do tych informacji można dotrzeć za pomocą następujących symboli w oknie Informacji o graczu (uwaga: nie
  wszystkie symbole muszą być obecne!):
  <ul>
  <li><button fidelnk> Przejdź do strony profilu FIDE gracza</li>
  <li><button iccflnk> Przejdź do strony profilu ICCF gracza</li>
  <li><button bcflnk> Przejdź do profilu gracza w British Chess
  Federation.</li>
  <li><button wikiplnk> Otwórz stronę profilu  na Wikipedii.
  scidCommunity będzie próbować użyć języka ustawionego dla samego
  scidCommunity. Jeśli strona nie jest dostępna, użyje niemieckiego (z czysto technicznych powodów).</li>
  <li><button dnblnk> Otwórz niemiecką bibliotekę narodową w poszukiwaniu
  książek napisanych przez gracza lub o nim.</li>
  <li><button viaflnk> Otwórz informacje o graczu w Virtual Authority
  File (VIAF). Można to wykorzystać do wyszukania książek tego gracza lub o nim w
   bibliotekach narodowych.</li>
  </ul>
  </p>
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Pomoc wykresów:

set helpTitle(P,Graphs) "Okna wykresów"
set helpText(P,Graphs) {<h1>Okna wykresów</h1>
  <p>
  scidCommunity udostępnia kilka okien, które wyświetlają informacje w formie graficznej.
  Zostały one opisane poniżej.
  </p>
  
  <h3><name FilterGraph>Względny i bezwzględny wykres filtra</name></h3>
  <p>
  Okno <term>Względnego wykresu filtra</term> pokazuje popularność aktualnej pozycji
  wg daty, rankingu Elo lub liczby posunięć. Jest szczególnie przydatne, gdy otwarte jest okno
  <a Tree>Drzewo wariantów</a>, ponieważ pokazuje, jak popularna była dana pozycja debiutowa w różnych
  latach lub dekadach lub czy jest szczególnie popularna wśród graczy o wyższym rankingu,
  np. arcymistrzowie. Każdy punkt na wykresie pokazuje procent partii rozegranych w danym roku
  (lub przedziale rankingu lub przedziale liczby posunięć) w których osiągnięto bieżącą pozycję.
  </p>
  <p>
  Gdy okno drzewa wariantów jest otwarte i opcja <b>„Wszystkie partie”</b> jest odznaczona (czyli widoczny jest
  filtrowany podzbiór, np. tylko partie ICCF), wykres oblicza wartości procentowe względem tego podzbioru.
  Na przykład, jeśli filtrujesz tylko partie ICCF, wykres pokazuje, jaki procent partii ICCF
  w każdym roku osiągnął daną pozycję.
  </p>
  <p>
  Drugim oknem wykresu filtra jest okno <term>Bezwględny wykres filtra</term>. Ten wykres pokazuje
  bezwzględną liczbę partii
  w filtrze wg wybranego kryterium. Można wybrać
  kryterium: Dekada, Rok, Ranking i Posunięcia.<br>
  Mały przycisk obok przycisku Zamknij otwiera okno dialogowe konfiguracji
  wykresu. Można wybrać zakres (od, do) oraz wielkość
  przedziału dla osi x. Kryterium „dekada” nie można skonfigurować,
  należy w tym celu użyć kryterium Rok. Jeśli wybrano „Szacunkowo”, brakujący ranking zostanie
  oszacowany w sposób opisany poniżej. W innym przypadku oszacowanie nie jest wykonywane
  i brakujące rankingi są liczone jako zero. Odpowiada to ocenie Min. Elo
  w oknie statystyk. Użyj przycisku „Aktualizuj”, aby rozpocząć nową
  ocenę z aktualną wartością bez zamykania okna dialogowego.
  </p>
  <p>
  Uwaga: obliczenia mogą zajmować pewien czas przy dużych zakresach i
  małych przedziałach, dodatkowo czytelność wykresu wtedy się zmniejsza.
  </p>
  <p>
  Podczas tworzenia wykresu filtra wg rankingu, scidCommunity używa średniego (przeciętnego)
  rankingu dla każdej partii. Szacunkowe rankingi (takie jak te w pliku sprawdzania pisowni)
  nie są używane. Jeśli jeden z graczy w partii ma ranking, a przeciwnik
  nie, przyjmuje się, że przeciwnik ma taki sam ranking, do limitu 2200.
  Na przykład, jeśli jeden gracz ma ranking 2500, a przeciwnik nie ma rankingu,
  średni ranking wynosi (2500+2200)/2=2350.
  </p>
  
  <h3><name Rating>Okno wykresu rankingu</name></h3>
  <p>
  Okno <term>Wykresu rankingu</term> pokazuje historię rankingu jednego
  gracza lub obu graczy z aktualnej partii.
  Wykres dla jednego gracza można wygenerować, klikając przycisk
  <b>Wykres rankingu</b> w oknie <a PInfo>Informacji o graczu</a>,
  lub wygenerować go dla obu graczy aktualnej partii,
  wybierając <b>Wykres rankingu</b> z menu <menu>Narzędzia</menu>.
  </p>
  
  <h3><name Score>Okno wykresu oceny (Score)</name></h3>
  <p>
  Okno <term>Wykresu oceny</term> przedstawia w formie wykresu liczbowe oceny
  zapisane w komentarzach aktualnej partii.
  Możesz kliknąć lewym przyciskiem myszy w dowolnym miejscu wykresu oceny, aby przejść do
  odpowiadającej mu pozycji w partii.
  </p>
  <p>
  Rozpoznawane są dwa rodzaje komentarzy z oceną: 
  <ul>
  Wszystkie komentarze zawierające liczbę ze znakiem, na przykład 
  <li><b>+1.23, -0.23</b></li>
  </ul>
  <ul>
  Znaczniki o nazwie [%eval .. ]
  <li><b>[%emt 0:00:19][%eval -6.64/23]</b></li>
  </ul>
  </p>
  <p>
    Niektóre oceny są przedstawiane tylko z perspektywy białych. Aby to skorygować, możesz odwrócić ocenę dla białych lub czarnych
    w menu opcji. Wybierz Białe i/lub Czarne.
  </p>
  <p>
    Na <term>wykresie czasu</term> można również wyświetlić czas zużyty na posunięcie lub czas pozostały na zegarze. Do oceny czasu komentarz musi zawierać znaczniki [%clk 0:01:19] i [%emt 0:00:19].
    Wartości są zawsze wyświetlane w minutach.
    Za pomocą menu można wybrać, która kombinacja wykresów ma być wyświetlana:
    <li><b>Oba:</b> Wyświetlana jest ocena partii oraz czas.</li>
    <li><b>Czas:</b> Wyświetlany jest tylko wykres czasu (opcja „Oba” musi być wyłączona!)</li>
    <li><b>Suma:</b> Na wykresie czasu wyświetlana jest suma zużytego czasu, jeśli czas jest dostępny jako [%emt 00:12].</li>
  </p>
  
  <h3><name Tree>Okno wykresu drzewa wariantów</name></h3>
  <p>
  Okno <term>Wykresu drzewa wariantów</term> jest dostępne z Okna drzewa wariantów.
  Pokazuje ono skuteczność najpopularniejszych posunięć z
  aktualnej pozycji. Więcej informacji znajduje się na stronie pomocy
  <a Tree Graph>Drzewo wariantów</a>.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Zakładki:

set helpTitle(P,Bookmarks) "Zakładki"
set helpText(P,Bookmarks) {<h1>Zakładki</h1>
  <p>
  scidCommunity pozwala <term>dodawać do zakładek</term> ważne partie, aby
  łatwo wracać do nich w przyszłości. Menu zakładek jest dostępne z menu
  <menu>Plik</menu>, z paska narzędzi albo skrótem klawiaturowym <b>Ctrl+B</b>.
  </p>
  <p>
  Gdy wybierzesz partię zapisaną w zakładkach z menu Zakładki, scidCommunity
  w razie potrzeby otworzy jej bazę, odnajdzie tę partię i przejdzie do
  pozycji partii, w której została dodana do zakładek.
  </p>
  <p>
  Tylko partie znajdujące się w bazie w formacie scidCommunity (nie w pliku
  <a PGN>PGN</a> ani w clipbase) mogą być dodawane do zakładek.
  </p>
  <p>
  Jeśli baza danych partii zapisanej w zakładkach zostanie posortowana lub
  skompaktowana, szczegóły zakładki mogą się zdezaktualizować. W takiej
  sytuacji scidCommunity przy wyborze zakładki wyszuka w bazie najlepiej
  pasującą partię (porównując nazwiska graczy, miejsce itd.), więc partia
  z zakładki nadal powinna się otworzyć. Jeśli jednak szczegóły tej partii
  uległy zmianie, może się zdarzyć, że lepiej dopasuje się inna partia i to
  ona zostanie otwarta. Dlatego warto ponownie dodać partię do zakładek,
  jeśli edytujesz jej graczy, miejsce, wynik, rundę lub rok.
  </p>
  
  <h3>Edycja zakładek</h3>
  <p>
  Za pomocą edytora zakładek możesz zmieniać tekst menu wyświetlany
  dla każdej zapisanej partii oraz dodawać katalogi do kategoryzowania zakładek.
  </p>
  
  <h3>Wskazówki</h3>
  <p>
  Możesz używać zakładek do szybkiego dostępu do baz, z których często
  korzystasz, dodając do zakładek jedną partię z każdej z nich. Innym
  dobrym zastosowaniem zakładek jest dodawanie ważnych partii znalezionych
  podczas studiowania konkretnego debiutu.
  </p>
  <p>
  Menu zakładek zawiera pozycję do sterowania wyświetlaniem katalogów:
  mogą być pokazywane jako podmenu (przydatne, gdy zakładek jest dużo)
  albo jako jedna lista.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Opcje wiersza poleceń:

set helpTitle(P,Cmdline) "Opcje wiersza poleceń"
set helpText(P,Cmdline) {<h1>Opcje wiersza poleceń</h1>
  <p>
  Gdy uruchamiasz scidCommunity z powłoki lub konsoli, możesz podać
  dodatkowe opcje wiersza poleceń. Można wskazać bazy danych w formacie
  scidCommunity (z rozszerzeniem pliku lub bez, np. ".si3") oraz pliki <a PGN>PGN</a>,
  które mają zostać otwarte; na przykład:
  <ul>
  <li><b>Scid mybase newgames.pgn</b></li>
  </ul>
  uruchomi scidCommunity i otworzy bazę scidCommunity o nazwie mybase
  oraz plik <a PGN>PGN</a> o nazwie newgames.pgn.
  </p>
  <p>
  Dostępne są też opcjonalne argumenty określające, których plików
  scidCommunity ma szukać i używać przy starcie. Możesz
  zablokować wczytywanie pliku klasyfikacji debiutów
  <a ECO>ECO openings classification</a> za pomocą <b>-xeco</b> lub <b>-xe</b>, oraz
  zablokować wczytywanie pliku <a Maintenance Spellcheck>spelling</a>
  za pomocą <b>-xspell</b> lub <b>-xs</b>. Dodatkowo opcja <b>-fast</b>
  albo <b>-f</b> wyłącza wszystkie trzy, więc <b>Scid -f</b> jest równoważne
  <b>Scid -xeco -xspell -xtb</b>.
  </p>

  <p>
  Aby ponownie użyć ustawień wyszukiwania w nagłówkach, otwórz okno
  wyszukiwania w nagłówkach i przed rozpoczęciem wyszukiwania kliknij
  przycisk <b>Zapisane wyszukiwania</b>, aby wczytać zapisane ustawienia.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### PgnScid:

set helpTitle(P,PgnScid) "PgnScid"
set helpText(P,PgnScid) {<h1>PgnScid</h1>
  <p>
  <term>PgnScid</term> to oddzielny program, którego trzeba użyć do
  konwertowania plików <a PGN>PGN</a> (portable game notation) do baz danych scidCommunity.
  </p>
  <p>
  Aby przekonwertować plik o nazwie <i>myfile.pgn</i>, wystarczy wpisać:
  <ul>
  <li> <b>pgnScid myfile.pgn</b> </li>
  </ul>
  a zostanie utworzona baza Scid składająca się z plików <i>myfile.si3</i>,
  <i>myfile.sg3</i> i <i>myfile.sn3</i>.
  Wszelkie błędy lub ostrzeżenia zostaną zapisane w pliku <i>myfile.err</i>.
  </p>
  <p>
  Jeśli chcesz, aby baza danych została utworzona w innym katalogu lub miała
  inną nazwę, możesz dodać nazwę bazy danych do wiersza poleceń,
  na przykład:
  <ul>
  <li> <b>pgnScid myfile.pgn mybase</b> </li>
  </ul>
  utworzy bazę danych składającą się z plików <i>mybase.si3</i>,
  <i>mybase.sg3</i> i <i>mybase.sn3</i>.
  </p>
  <p>
  Zauważ, że pgnScid (i Scid) może bezpośrednio odczytywać pliki <a PGN>PGN</a>
  spakowane Gzipem (np. <b>mybase.pgn.gz</b>),
  więc jeśli masz duży plik <a PGN>PGN</a> skompresowany Gzipem, aby oszczędzić
  miejsce na dysku, nie musisz najpierw go rozpakowywać.
  </p>
  
  <h3>Opcje</h3>
  <p>
  pgnScid akceptuje dwa opcjonalne argumenty przed nazwą pliku:
  <b>-f</b> i <b>-x</b>.
  </p>
  <p>
  Opcja <b>-f</b> wymusza nadpisanie istniejącej bazy; domyślnie
  pgnScid nie konwertuje do bazy, która już istnieje.
  </p>
  <p>
  Opcja <b>-x</b> powoduje, że pgnScid ignoruje cały tekst między partiami.
  Domyślnie tekst między partiami jest zapisywany jako komentarz przed
  kolejną partią. Opcja ta wpływa tylko na tekst między partiami; zwykłe
  komentarze wewnątrz partii są nadal konwertowane i zapisywane.
  </p>
  
  <h3>Formatowanie nazwisk graczy</h3>
  <p>
  Aby zmniejszyć liczbę różnych zapisów tej samej nazwy 
  odnoszących się do tego samego gracza, pgnScid wykonuje podstawowe
  formatowanie nazw graczy.Na przykład liczba spacji po przecinku jest
  ujednolicana do jednej, usuwane są spacje na początku i końcu nazwy
  oraz kropka na końcu nazwy. Holenderskie przedrostki, takie jak "van den" i
  "Van Der", są również normalizowane tak, aby miały
  wielką literę V i małe d.
  </p>
  <p>
  Możesz edytować (a nawet sprawdzać pisownię) nazw graczy, turniejów, miejsc i rund w scidCommunity; 
  szczegóły znajdziesz na stronie pomocy <a Maintenance Editing>Narzędzia bazy danych</a>.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}


####################
### Formaty plików:

set helpTitle(P,Formats) "Formaty plików"
set helpText(P,Formats) {<h1>Formaty plików scidCommunity</h1>
  <p>
  Bazy danych scidCommunity składają się z trzech podstawowych plików: pliku indeksu, pliku
  nazw oraz pliku partii. Wszystkie mają trzyliterowe rozszerzenie zaczynające się od "s":
  ".si3" dla pliku indeksu, ".sn3" dla pliku nazw oraz ".sg3" dla pliku partii.
  </p>
  
  <h3>Plik indeksu (.si3)</h3>
  <p>
  Plik ten zawiera opis bazy danych oraz mały, o stałym rozmiarze, wpis dla każdej
  partii. Obecny rozmiar to 41 bajtów na partię.
  Z tego około 28 bajtów to istotne informacje, takie jak wynik,
  data, numery identyfikacyjne nazw graczy/turnieju/miejsca rozgrywek (same nazwy
  znajdują się w pliku nazw) itd.
  </p>
  <p>
  Pozostałe 13 bajtów zawiera dodatkowe, lecz przydatne informacje o
  partii, które są wykorzystywane do przyspieszenia wyszukiwania pozycji, materiału i wzorców.
  Zobacz sekcję <a Formats Fast>Szybkie wyszukiwanie</a> poniżej, aby uzyskać więcej informacji.
  </p>
  
  <h3>Plik nazw (.sn3)</h3>
  <p>
  Plik ten zawiera wszystkie nazwy graczy, turniejów, miejsc rozgrywek i rund używane w
  bazie danych. Każda nazwa jest przechowywana tylko raz, nawet jeśli występuje w wielu partiach.
  Plik nazw jest zwykle najmniejszym z trzech podstawowych plików w
  bazie danych.
  </p>

  <h3>Plik partii (.sg3)</h3>
  <p>
  Plik ten zawiera rzeczywiste posunięcia, warianty i komentarze każdej partii.
  Format kodowania posunięć jest bardzo zwarty: większość posunięć zajmuje tylko jeden bajt
  pamięci.
  </p>
  <p>
  Gdy partia zostaje zastąpiona, jej nowa wersja jest zapisywana na <i>końcu</i>
  pliku partii, więc z czasem może gromadzić się niewykorzystane miejsce.
  Możesz przywrócić bazę do minimalnego rozmiaru poleceniem <a Compact>Kompaktuj bazę danych...</a> .
  </p>
  
  <h3>Inne pliki scidCommunity</h3>
  <p>
  Plik <a EPD>EPD</a> (rozszerzenie: ".epd")
  zawiera szereg pozycji szachowych, każda z komentarzem tekstowym.
  Format pliku EPD jest opisany w <a PGN>standardzie PGN</a>.
  </p>
  <p>
  Ustawienia wyszukiwania w nagłówkach można zapisywać i wczytywać za pomocą
  przycisku <b>Zapisane wyszukiwania</b> w oknie
  <a Searches Header>wyszukiwania wg nagłówka</a>. Zapisane ustawienia
  są przechowywane w pliku preferencji scidCommunity, a nie w osobnych plikach.
  </p>
  
  <h3><name Fast>Szybkie wyszukiwanie w scidCommunity</name></h3>
  <p>
  Jak wspomniano powyżej, plik indeksu przechowuje pewne dodatkowe, lecz przydatne
  informacje o każdej partii, aby przyspieszyć wyszukiwanie pozycji lub materiału.
  </p>
  <p>
  Na przykład zapisywany jest materiał z pozycji końcowej. Jeśli szukasz
  końcówek wieżowych i pionkowych, wszystkie partie kończące się pozycją
  z hetmanem, gońcem lub skoczkiem na planszy (i bez promocji pionów)
  zostaną szybko pominięte.
  </p>
  <p>
  Inną użyteczną informacją jest kolejność, w jakiej piony opuszczają swoje pola startowe (przez posunięcie
  albo przez zbicie). Jest to używane do przyspieszania wyszukiwania drzewa lub 
  dokładnej pozycji, zwłaszcza dla pozycji debiutowych. Na przykład przy wyszukiwaniu
  pozycji obrony francuskiej (1.e4 e6) każda partia zaczynająca się od 1.e4 c5
  albo 1.d4 itd. zostanie pominięta, ale partie zaczynające się od 1.e4 e5
  nadal będą musiały zostać przeszukane.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Pomoc: Opcje i czcionki:

set helpTitle(P,Options) "Opcje"
set helpText(P,Options) {<h1>Opcje i preferencje</h1>
  <p>
  Wiele opcji i preferencji scidCommunity, takich jak rozmiar szachownicy, kolory, czcionki
  i ustawienia domyślne, można zmieniać z menu <menu>Opcje</menu>.
  Wszystkie te ustawienia (i inne, na przykład ostatni katalog, z którego wczytano bazę danych,
  oraz rozmiary niektórych okien) są zapisywane do pliku opcji, gdy wybierzesz
  <b>Zapisz opcje</b> z menu Opcje.
  Plik opcji jest wczytywany przy każdym uruchomieniu scidCommunity.
  </p>
  <p>
  Katalog użytkownika scidCommunity to <b>~/.scidX.Y</b> w systemie Linux,
  <b>~/Library/Application Support/scidCommunity</b> w systemie macOS i
  <b>%APPDATA%\scidCommunity</b> w systemie Windows. Plik ustawień znajduje
  się w podkatalogu <b>config/options.dat</b>.
  </p>
  
  <h3><name MyPlayerNames>Ustawianie własnych nazwisk graczy</name></h3>
  <p>
  Może istnieć nazwisko gracza (lub kilka nazwisk), dla którego, przy każdym wczytaniu
  partii, chcesz, aby szachownica w oknie głównym była wyświetlana z
  perspektywy tego gracza. Listę takich nazwisk można skonfigurować
  za pomocą <b>Moje nazwiska graczy...</b> z menu <menu>Opcje </menu>.
  W wyświetlonym oknie dialogowym wprowadź jedno nazwisko w każdej linii.
  Można używać symboli wieloznacznych ("<b>?</b>" oznacza dokładnie jeden dowolny znak, a "<b>*</b>"
  oznacza dowolny ciąg znaków, również pusty.).
  </p>
  
  <h3><name Fonts>Ustawianie czcionek</name></h3>
  <p>
  scidCommunity używa trzech podstawowych czcionek w większości swoich okien, które można
  dostosować. Nazywane są <b>zwykłą</b>, <b>małą</b> oraz
  <b>o stałej szerokości</b>.
  </p>
  <p>
  Czcionka o stałej szerokości powinna być czcionką o stałej szerokości (nie proporcjonalną). Jest używana
  w oknach <a Tree>Drzewo wariantów</a> i <a Crosstable>Tabela turniejowa</a>.
  </p>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

####################
### Pomoc: Wartości NAG:

set helpTitle(P,NAGs) "Wartości NAG"
set helpText(P,NAGs) {<h1>Standardowe wartości NAG</h1>
  <p>
  Standardowe wartości NAG (Numeric Annotation Symbol), zdefiniowane w
  <a PGN>standardzie PGN</a>, to:
  </p>
  <cyan>
  <ul>
  <li>  1     Dobre posunięcie                                                : !       </li>
  <li>  2     Słabe posunięcie                                                : ?       </li>
  <li>  3     Doskonałe posunięcie                                            : !!      </li>
  <li>  4     Błąd                                                            : ??      </li>
  <li>  5     Interesujące posunięcie                                        : !?      </li>
  <li>  6     Wątpliwe posunięcie                                            : ?!      </li>
  <li>  7     Posunięcie wymuszone                                           : wymuszone </li>
  <li>  8     Jedyne posunięcie; brak rozsądnej alternatywy                  : □       </li>
  <li>  9     Najgorsze posunięcie                                           : najgorsze </li>
  <li> 10     Pozycja remisowa                                               : =       </li>
  <li> 11     Równe szanse, spokojna pozycja                                 : =, spokojna</li>
  <li> 12     Równe szanse, aktywna pozycja                                  : ↹       </li>
  <li> 13     Niejasna pozycja                                               : ~       </li>
  <li> 14     Białe mają niewielką przewagę                                  : +=      </li>
  <li> 15     Czarne mają niewielką przewagę                                 : =+      </li>
  <li> 16     Białe mają umiarkowaną przewagę                                : +/-     </li>
  <li> 17     Czarne mają umiarkowaną przewagę                               : -/+     </li>
  <li> 18     Białe mają decydującą przewagę                                 : +-      </li>
  <li> 19     Czarne mają decydującą przewagę                                : -+      </li>
  <li> 20     Białe mają miażdżącą przewagę                                  : +--     </li>
  <li> 21     Czarne mają miażdżącą przewagę                                 : --+     </li>
  <li> 22     Białe są w zugzwangu                                           :  ⊙      </li>
  <li> 23     Czarne są w zugzwangu                                          :  ⊙      </li>
  <li> 24     Białe mają niewielką przewagę przestrzenną                     :  ◯      </li>
  <li> 25     Czarne mają niewielką przewagę przestrzenną                    :  ◯      </li>
  <li> 26     Białe mają umiarkowaną przewagę przestrzenną                   :  ◯◯     </li>
  <li> 27     Czarne mają umiarkowaną przewagę przestrzenną                  :  ◯◯     </li>
  <li> 28     Białe mają decydującą przewagę przestrzenną                    :  ◯◯◯    </li>
  <li> 29     Czarne mają decydującą przewagę przestrzenną                   :  ◯◯◯    </li>
  <li> 30     Białe mają niewielką przewagę w tempie (rozwoju)                :  ↻      </li>
  <li> 31     Czarne mają niewielką przewagę w tempie (rozwoju)               :  ↺      </li>
  <li> 32     Białe mają umiarkowaną przewagę w tempie (rozwoju)              :  ↻↻     </li>
  <li> 33     Czarne mają umiarkowaną przewagę w tempie (rozwoju)             :  ↺↺     </li>
  <li> 34     Białe mają decydującą przewagę w tempie (rozwoju)               :  ↻↻↻    </li>
  <li> 35     Czarne mają decydującą przewagę w tempie (rozwoju)              :  ↺↺↺    </li>
  <li> 36     Białe mają inicjatywę                                          :  ↑      </li>
  <li> 37     Czarne mają inicjatywę                                         :  ↓      </li>
  <li> 38     Białe mają trwałą inicjatywę                                   :  ⇑      </li>
  <li> 39     Czarne mają trwałą inicjatywę                                  :  ⇓      </li>
  <li> 40     Białe mają atak                                                :  →      </li>
  <li> 41     Czarne mają atak                                               :  ←      </li>
  <li> 42     Białe nie mają wystarczającej rekompensaty za stratę materiału :  &/-    </li>
  <li> 43     Czarne nie mają wystarczającej rekompensaty za stratę materiału:  &/+    </li>
  <li> 44     Białe mają wystarczającą rekompensatę za stratę materiału     :  =/&    </li>
  <li> 45     Czarne mają wystarczającą rekompensatę za stratę materiału    :  =/&    </li>
  <li> 46     Białe mają więcej niż wystarczającą rekompensatę za stratę materiału :  +/&    </li>
  <li> 47     Czarne mają więcej niż wystarczającą rekompensatę za stratę materiału:  -/&    </li>
  <li> 48     Białe mają niewielką przewagę w kontroli centrum               :  ⊞      </li>
  <li> 49     Czarne mają niewielką przewagę w kontroli centrum              :  ⊞      </li>
  <li> 50     Białe mają umiarkowaną przewagę w kontroli centrum             :  ⊞⊞     </li>
  <li> 51     Czarne mają umiarkowaną przewagę w kontroli centrum            :  ⊞⊞     </li>
  <li> 52     Białe mają decydującą przewagę w kontroli centrum              :  ⊞⊞⊞    </li>
  <li> 53     Czarne mają decydującą przewagę w kontroli centrum             :  ⊞⊞⊞    </li>
  <li> 54     Białe mają niewielką przewagę kontroli skrzydła królewskiego   :  ⟩      </li>
  <li> 55     Czarne mają niewielką przewagę kontroli skrzydła królewskiego  :  ⟩      </li>
  <li> 56     Białe mają umiarkowaną przewagę kontroli skrzydła królewskiego :  ⟫      </li>
  <li> 57     Czarne mają umiarkowaną przewagę kontroli skrzydła królewskiego:  ⟫      </li>
  <li> 58     Białe mają decydującą przewagę kontroli skrzydła królewskiego  :  ⋙      </li>
  <li> 59     Czarne mają decydującą przewagę kontroli skrzydła królewskiego :  ⋙      </li>
  <li> 60     Białe mają niewielką przewagę kontroli skrzydła hetmańskiego   :  ⟨      </li>
  <li> 61     Czarne mają niewielką przewagę kontroli skrzydła hetmańskiego  :  ⟨      </li>
  <li> 62     Białe mają umiarkowaną przewagę kontroli skrzydła hetmańskiego :  ⟪      </li>
  <li> 63     Czarne mają umiarkowaną przewagę kontroli skrzydła hetmańskiego:  ⟪      </li>
  <li> 64     Białe mają decydującą przewagę kontroli skrzydła hetmańskiego  :  ⋘      </li>
  <li> 65     Czarne mają decydującą przewagę kontroli skrzydła hetmańskiego :  ⋘      </li>
  <li> 66     Białe mają osłabioną pierwszą linię                           :         </li>
  <li> 67     Czarne mają osłabioną pierwszą linię                          :         </li>
  <li> 68     Białe mają dobrze chronioną pierwszą linię                    :         </li>
  <li> 69     Czarne mają dobrze chronioną pierwszą linię                   :         </li>
  <li> 70     Białe mają słabo chronionego króla                            :         </li>
  <li> 71     Czarne mają słabo chronionego króla                           :         </li>
  <li> 72     Białe mają dobrze chronionego króla                           :         </li>
  <li> 73     Czarne mają dobrze chronionego króla                          :         </li>
  <li> 74     Białe mają źle ustawionego króla                              :         </li>
  <li> 75     Czarne mają źle ustawionego króla                             :         </li>
  <li> 76     Białe mają dobrze ustawionego króla                           :         </li>
  <li> 77     Czarne mają dobrze ustawionego króla                          :         </li>
  <li> 78     Białe mają bardzo słabą strukturę pionów                      :         </li>
  <li> 79     Czarne mają bardzo słabą strukturę pionów                     :         </li>
  <li> 80     Białe mają umiarkowanie słabą strukturę pionów                :         </li>
  <li> 81     Czarne mają umiarkowanie słabą strukturę pionów               :         </li>
  <li> 82     Białe mają umiarkowanie silną strukturę pionów                :         </li>
  <li> 83     Czarne mają umiarkowanie silną strukturę pionów               :         </li>
  <li> 84     Białe mają bardzo silną strukturę pionów                      :         </li>
  <li> 85     Czarne mają bardzo silną strukturę pionów                     :         </li>
  <li> 86     Białe mają źle ustawionego skoczka                            :         </li>
  <li> 87     Czarne mają źle ustawionego skoczka                           :         </li>
  <li> 88     Białe mają dobrze ustawionego skoczka                         :         </li>
  <li> 89     Czarne mają dobrze ustawionego skoczka                        :         </li>
  <li> 90     Białe mają źle ustawionego gońca                              :         </li>
  <li> 91     Czarne mają źle ustawionego gońca                             :         </li>
  <li> 92     Białe mają dobrze ustawionego gońca                           :  ↗      </li>
  <li> 93     Czarne mają dobrze ustawionego gońca                          :  ↖      </li>
  <li> 94     Białe mają źle ustawioną wieżę                                :         </li>
  <li> 95     Czarne mają źle ustawioną wieżę                               :         </li>
  <li> 96     Białe mają dobrze ustawioną wieżę                             :  ⇈      </li>
  <li> 97     Czarne mają dobrze ustawioną wieżę                            :  ⇊      </li>
  <li> 98     Białe mają źle ustawionego hetmana                            :         </li>
  <li> 99     Czarne mają źle ustawionego hetmana                           :         </li>
  <li>100     Białe mają dobrze ustawionego hetmana                         :         </li>
  <li>101     Czarne mają dobrze ustawionego hetmana                        :         </li>
  <li>102     Białe mają słabą koordynację figur                            :         </li>
  <li>103     Czarne mają słabą koordynację figur                           :         </li>
  <li>104     Białe mają dobrą koordynację figur                            :         </li>
  <li>105     Czarne mają dobrą koordynację figur                           :         </li>
  <li>106     Białe bardzo źle rozegrały debiut                             :         </li>
  <li>107     Czarne bardzo źle rozegrały debiut                            :         </li>
  <li>108     Białe źle rozegrały debiut                                    :         </li>
  <li>109     Czarne źle rozegrały debiut                                   :         </li>
  <li>110     Białe dobrze rozegrały debiut                                 :         </li>
  <li>111     Czarne dobrze rozegrały debiut                                :         </li>
  <li>112     Białe bardzo dobrze rozegrały debiut                          :         </li>
  <li>113     Czarne bardzo dobrze rozegrały debiut                         :         </li>
  <li>114     Białe bardzo źle rozegrały środkową fazę gry                  :         </li>
  <li>115     Czarne bardzo źle rozegrały środkową fazę gry                 :         </li>
  <li>116     Białe źle rozegrały środkową fazę gry                         :         </li>
  <li>117     Czarne źle rozegrały środkową fazę gry                        :         </li>
  <li>118     Białe dobrze rozegrały środkową fazę gry                      :         </li>
  <li>119     Czarne dobrze rozegrały środkową fazę gry                     :         </li>
  <li>120     Białe bardzo dobrze rozegrały środkową fazę gry               :         </li>
  <li>121     Czarne bardzo dobrze rozegrały środkową fazę gry              :         </li>
  <li>122     Białe bardzo źle rozegrały końcówkę                          :         </li>
  <li>123     Czarne bardzo źle rozegrały końcówkę                         :         </li>
  <li>124     Białe źle rozegrały końcówkę                                  :         </li>
  <li>125     Czarne źle rozegrały końcówkę                                 :         </li>
  <li>126     Białe dobrze rozegrały końcówkę                               :         </li>
  <li>127     Czarne dobrze rozegrały końcówkę                              :         </li>
  <li>128     Białe bardzo dobrze rozegrały końcówkę                        :         </li>
  <li>129     Czarne bardzo dobrze rozegrały końcówkę                       :         </li>
  <li>130     Białe mają niewielką kontrgrę                                 :  ⇄      </li>
  <li>131     Czarne mają niewielką kontrgrę                                :  ⇆      </li>
  <li>132     Białe mają umiarkowaną kontrgrę                               :  ⇄⇄     </li>
  <li>133     Czarne mają umiarkowaną kontrgrę                              :  ⇆⇆     </li>
  <li>134     Białe mają decydującą kontrgrę                                :  ⇄⇄⇄    </li>
  <li>135     Czarne mają decydującą kontrgrę                               :  ⇆⇆⇆    </li>
  <li>136     Białe mają umiarkowaną presję czasową                         :  ⊕      </li>
  <li>137     Czarne mają umiarkowaną presję czasową                        :  ⊖      </li>
  <li>138     Białe mają poważną presję czasową                             :  ⊕⊕     </li>
  <li>139     Czarne mają poważną presję czasową                            :  ⊖⊖     </li>
  </ul>
  </cyan>
  
  <p>
  Inne proponowane wartości NAG dla symboli publikacji Chess Informant to:
  </p>
  <cyan>
  <ul>
  <li>140     Z ideą ...                   : △  </li>
  <li>141     Wymierzone przeciwko ...     :    </li>
  <li>142     Lepsze posunięcie            : ⌓  </li>
  <li>143     Gorsze posunięcie            :    </li>
  <li>144     Posunięcie równoważne        : R  </li>
  <li>145     Uwaga redaktora              : RR </li>
  <li>146     Nowość                       : N  </li>
  <li>147     Słaby punkt                  : ×  </li>
  <li>148     Końcówka                     : ⊥  </li>
  <li>149     Linia                        : ⟺  </li>
  <li>150     Przekątna                    : ⇗  </li>
  <li>151     Białe mają parę gońców       : ◫  </li>
  <li>152     Czarne mają parę gońców      :    </li>
  <li>153     Gońce o przeciwnych kolorach : ◨  </li>
  <li>154     Gońce o tym samym kolorze    : ⊶  </li>
  </ul>
  </cyan>
  
  <p>
  Inne sugerowane wartości to:
  </p>
  <cyan>
  <ul>
  <li>190     Itd.               : ǁ </li>
  <li>191     Podwojone piony    : ⡁ </li>
  <li>192     Pion izolowany     : ⚯ </li>
  <li>193     Piony połączone    : ⚮ </li>
  <li>194     Piony wiszące      :   </li>
  <li>195     Pion cofnięty      :   </li>
  </ul>
  </cyan>
  
  <p>
  Symbole zdefiniowane przez scidCommunity do własnego użytku to:
  </p>
  <cyan>
  <ul>
  <li>201   Diagram          : D lub #</li>
  <li>210   patrz            : —     </li>
  <li>211   mat              : #     </li>
  <li>212   pion przechodni  : ⚨     </li>
  <li>213   więcej pionów    :       </li>
  <li>214   z                :  ⌊     </li>
  <li>215   bez              :  ⌋     </li>
  </ul>
  </cyan>
  
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}


set helpTitle(P,ECO) "Przewodnik ECO"
set helpText(P,ECO) {<h1>Klasyfikacja debiutów ECO</h1>
  <p>
  scidCommunity potrafi klasyfikować partie szachowe wg systemu <b>ECO</b>
  (Encyclopedia of Chess Openings, Encyklopedia Debiutów Szachowych).
  Standardowy kod ECO składa się z litery (A..E) i dwóch
  cyfr, dlatego istnieje 500 odrębnych standardowych kodów ECO.
  </p>
  
  <h3>Rozszerzenia scidCommunity dla systemu ECO</h3>
  <p>
  System ECO jest bardzo ograniczony i niewystarczający dla współczesnych partii:
  niektóre z 500 kodów są praktycznie już niespotykane, inne natomiast
  spotykane są bardzo często. Aby poprawić tę sytuację, scidCommunity pozwala na opcjonalne
  rozszerzenie podstawowych kodów ECO przy użyciu kodów opracowanych przez Scid: każdy kod może zostać rozszerzony o
  literę (a..z), z możliwością dalszego rozszerzenia (kolejnej cyfry, 1..4),
  które jednak nie jest jeszcze używane w standardowym pliku ECO scidCommunity. Tak więc
  rozszerzony kod ECO scidCommunity wygląda jak "<b>A41e</b>" lub "<b>E99b2</b>".
  Wiele najbardziej popularnych kodów ECO występujących we współczesnych partiach na poziomie mistrzowskim
  ma zdefiniowane rozszerzenia w pliku ECO scidCommunity.
  </p>
  
  <h3><name Browser>Okno Przeglądarki ECO</name></h3>
  <p>
  Okno <term>Przeglądarki ECO</term> pokazuje pozycje, które są
  używane do klasyfikowania każdego kodu ECO, a także częstość i skuteczność
  kodów ECO w bieżącej bazie danych.
  </p>
  <p>
  Górny panel pokazuje częstość każdego kodu ECO w bieżącej
  bazie danych. Słupki na wykresie mają trzy sekcje: najniższa
  (najjaśniejszy kolor) to liczba wygranych białych, środkowa to
  liczba remisów, a najwyższa (najciemniejsza) to liczba wygranych czarnych.
  Pozwala to od razu dostrzec charakterystykę debiutu: na przykład
  czy białe radzą sobie bardzo dobrze lub czy remisy są bardzo częste.
  </p>
  <p>
  Aby przejść do głębszego poziomu ECO, kliknij lewym przyciskiem myszy
  na słupek na wykresie (lub wpisz
  odpowiadającą mu literę lub cyfrę). Aby wrócić do wyższego poziomu,
  kliknij prawym przyciskiem myszy w dowolnym miejscu wykresu lub naciśnij klawisz
  strzałki w lewo (lub Delete bądź Backspace).
  </p>
  <p>
  Dolny panel pokazuje pozycje składające się na dany kod ECO,
  zgodnie z wczytanym plikiem ECO.
  </p>
  
  <h3>Wczytywanie pliku ECO scidCommunity</h3>
  <p>
  Plik ECO dołączony do scidCommunity nazywa się <b>Scid.eco</b>,
  a scidCommunity próbuje go wczytać przy uruchomieniu.
  Jeśli scidCommunity nie może go znaleźć, należy wykonać poniższe kroki, aby włączyć
  klasyfikację ECO:
  <ul>
  <li>(a) W scidCommunity użyj polecenia menu
  <menu>Opcje / Zasoby / Plik ECO</menu>
  i wybierz plik <b>Scid.eco</b>. </li>
  <li>(b) <b>Zapisz opcje</b> (z menu <menu>Opcje</menu>). </li>
  </ul>
  Po wykonaniu tej czynności plik ECO będzie wczytywany przy każdym uruchomieniu scidCommunity.
  </p>
  
  <h3><name Codes>System kodów ECO</name></h3>
  <p>
  Podstawowa struktura systemu ECO to:
  </p>
  <p>
  <b><blue><run ::windows::eco::Refresh A>A</run></blue></b>
  1.d4 Nf6 2...;  1.d4 ...;  1.c4;  1.różne
  <ul>
  <li>  <b>A0</b>  1.<i>różne</i>
  (<b>A02-A03</b> 1.f4: <i>Debiut Birda</i>,
  <b>A04-A09</b>  1.Nf3: <i>Reti, Atak Indyjski Króla</i>) </li>
  <li>  <b>A1</b>  1.c4 ...: <i>Angielska</i> </li>
  <li>  <b>A2</b>  1.c4 e5: <i>Angielska Królewska</i> </li>
  <li>  <b>A3</b>  1.c4 c5: <i>Angielska Symetryczna</i> </li>
  <li>  <b>A4</b>  1.d4 ...: <i>Pion Hetmański</i> </li>
  <li>  <b>A5</b>  1.d4 Nf6 2.c4 ..: <i>Obrona Indyjska</i> </li>
  <li>  <b>A6</b>  1.d4 Nf6 2.c4 c5 3.d5 e6: <i>Nowoczesna Benoni</i> </li>
  <li>  <b>A7</b>  A6 + 4.Nc3 exd5 5.cxd5 d6 6.e4 g6 7.Nf3 </li>
  <li>  <b>A8</b>  1.d4 f5: <i>Obrona Holenderska</i> </li>
  <li>  <b>A9</b>  1.d4 f5 2.c4 e6: <i>Obrona Holenderska</i> </li>
  </ul>
  </p>
  <p>
  <b><blue><run ::windows::eco::Refresh B>B</run></blue></b>
  1.e4 c5;  1.e4 c6;  1.e4 d6;  1.e4 <i>różne</i>
  <ul>
  <li>  <b>B0</b>  1.e4 ...
  (<b>B02-B05</b>  1.e4 Nf6: <i>Obrona Alechina</i>;
  <b>B07-B09</b>  1.e4 d6: <i>Obrona Pirca</i>) </li>
  <li>  <b>B1</b>  1.e4 c6: <i>Obrona Caro-Kann</i> </li>
  <li>  <b>B2</b>  1.e4 c5: <i>Obrona Sycylijska</i> </li>
  <li>  <b>B3</b>  1.e4 c5 2.Nf3 Nc6: <i>Sycylijska</i> </li>
  <li>  <b>B4</b>  1.e4 c5 2.Nf3 e6: <i>Sycylijska</i> </li>
  <li>  <b>B5</b>  1.e4 c5 2.Nf3 d6: <i>Sycylijska</i> </li>
  <li>  <b>B6</b>  B5 + 3.d4 cxd4 4.Nxd4 Nf6 5.Nc3 Nc6 </li>
  <li>  <b>B7</b>  B5 + 4.Nxd4 Nf6 5.Nc3 g6: <i>Sycylijska Smocza</i> </li>
  <li>  <b>B8</b>  B5 + 4.Nxd4 Nf6 5.Nc3 e6: <i>Sycylijska Scheveningen</i> </li>
  <li>  <b>B9</b>  B5 + 4.Nxd4 Nf6 5.Nc3 a6: <i>Sycylijska Najdorfa</i> </li>
  </ul>
  </p>
  <p>
  <b><blue><run ::windows::eco::Refresh C>C</run></blue></b>
  1.e4 e5;  1.e4 e6
  <ul>
  <li>  <b>C0</b>  1.e4 e6: <i>Obrona Francuska</i> </li>
  <li>  <b>C1</b>  1.e4 e6 2.d4 d5 3.Nc3: <i>Francuska, Winawer/Klasyczna</i> </li>
  <li>  <b>C2</b>  1.e4 e5: <i>Gra Otwarta</i> </li>
  <li>  <b>C3</b>  1.e4 e5 2.f4: <i>Gambit Królewski</i> </li>
  <li>  <b>C4</b>  1.e4 e5 2.Nf3: <i>Gra Otwarta</i> </li>
  <li>  <b>C5</b>  1.e4 e5 2.Nf3 Nc6 3.Bc4: <i>Włoska; Dwóch Skoczków</i> </li>
  <li>  <b>C6</b>  1.e4 e5 2.Nf3 Nc6 3.Bb5: <i>Hiszpańska (Ruy Lopez)</i> </li>
  <li>  <b>C7</b>  1.e4 e5 2.Nf3 Nc6 3.Bb5 a6 4.Ba4: <i>Hiszpańska</i> </li>
  <li>  <b>C8</b>  C7 + 4...Nf6 5.O-O: <i>Hiszpańska, Zamknięta i Otwarta</i>
  (<b>C80-C83</b>  5.O-O Nxe4: <i>Hiszpańska, System Otwarty</i>;
  <b>C84-C89</b>  5.O-O Be7: <i>Hiszpańska, System Zamknięty</i>) </li>
  <li>  <b>C9</b>  C8 + 5...Be7 6.Re1 b5 7.Bb3 d6: <i>Hiszpańska, Zamknięta</i> </li>
  </ul>
  </p>
  <p>
  <b><blue><run ::windows::eco::Refresh D>D</run></blue></b>
  1.d4 d5; 1.d4 Nf6 2.c4 g6 z 3...d5
  <ul>
  <li>  <b>D0</b>   1.d4 d5: <i>Pion Hetmański</i> </li>
  <li>  <b>D1</b>   1.d4 d5 2.c4 c6: <i>Obrona Słowiańska</i> </li>
  <li>  <b>D2</b>  1.d4 d5 2.c4 dxc4: <i>Gambit Hetmański Przyjęty (QGA)</i> </li>
  <li>  <b>D3</b>  1.d4 d5 2.c4 e6: <i>Gambit Hetmański Odrzucony (QGD)</i> </li>
  <li>  <b>D4</b>  D3 + 3.Nc3 Nf6 4.Nf3 c5/c6: <i>Półtarrasch; Słowiańska Częściowa</i> </li>
  <li>  <b>D5</b>  D3 + 3.Nc3 Nf6 4.Bg5: <i>QGD Klasyczny</i> </li>
  <li>  <b>D6</b>  D5 + 4...Be7 5.e3 O-O 6.Nf3 Nbd7: <i>QGD Ortodoksyjny</i> </li>
  <li>  <b>D7</b>  1.d4 Nf6 2.c4 g6 z 3...d5: <i>Grünfeld</i> </li>
  <li>  <b>D8</b>  1.d4 Nf6 2.c4 g6 3.Nc3 d5: <i>Grünfeld</i> </li>
  <li>  <b>D9</b>  1.d4 Nf6 2.c4 g6 3.Nc3 d5 4.Nf3: <i>Grünfeld</i> </li>
  </ul>
  </p>
  <p>
  <b><blue><run ::windows::eco::Refresh E>E</run></blue></b>
  1.d4 Nf6 2.c4 e6; 1.d4 Nf6 2.c4 g6
  <ul>
  <li>  <b>E0</b>  1.d4 Nf6 2.c4 e6: <i>Katalońska itd.</i> </li>
  <li>  <b>E1</b>  1.d4 Nf6 2.c4 e6 3.Nf3 (b6): <i>Indyjska Hetmańska itd.</i> </li>
  <li>  <b>E2</b>  1.d4 Nf6 2.c4 e6 3.Nc3 (Bb4): <i>Nimzoindyjska itd.</i> </li>
  <li>  <b>E3</b>  E2 + 4.Bg5 lub 4.Qc2: <i>Nimzoindyjska</i> </li>
  <li>  <b>E4</b>  E2 + 4.e3: <i>Nimzoindyjska, Rubinstein</i> </li>
  <li>  <b>E5</b>  E4 + 4...O-O 5.Nf3: <i>Nimzoindyjska, linia główna</i> </li>
  <li>  <b>E6</b>  1.d4 Nf6 2.c4 g6: <i>Indyjska Królewska</i> </li>
  <li>  <b>E7</b>  1.d4 Nf6 2.c4 g6 3.Nc3 Bg7 4.e4: <i>Indyjska Królewska</i> </li>
  <li>  <b>E8</b>  E7 + 4...d6 5.f3: <i>Indyjska Królewska, Sämisch</i> </li>
  <li>  <b>E9</b>  E7 + 4...d6 5.Nf3: <i>Indyjska Królewska, linie główne</i> </li>
  </ul>
  </p>
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}


set helpTitle(P,Author) "Informacje kontaktowe"
set helpText(P,Author) {<h1>Informacje kontaktowe</h1>
  <p>
  Strona scidCommunity na GitHubie znajduje się pod adresem: <br>
  <b><url https://github.com/whelanh/scidCommunity>https://github.com/whelanh/scidCommunity</url></b>
  </p>
  <p>
  Można tam pobrać najnowszą wersję scidCommunity.
  </p>
}

# Pomoc: okno książki
set helpTitle(P,Book) "Okno książki debiutowej"
set helpText(P,Book) {<h1>Okno książki debiutowej</h1>
  <p>
  Lista wszystkich plików książek debiutowych znajdujących się w katalogu <b>books</b> scidCommunity
  jest wyświetlana na rozwijanej liście u góry okna. Aby wskazać
  katalog, w którym scidCommunity ma szukać książek debiutowych, wybierz z menu <b>
  Opcje / Zasoby / Katalog książek debiutowych</b>. Z tej listy można łatwo wybrać
  aktywną książkę.
  </p>
  <p>
  Format książek jest taki sam jak w Polyglocie, a ich zwykłe rozszerzenie to .bin.
  Aby tworzyć nowe książek, trzeba użyć <term>polyglot</term> w wierszu poleceń.
  Informacje o tworzeniu książki znajdują się w dokumentacji Polyglota.
  </p>
  <p>
  Menu <i>Książki</i> pozwala wybrać liczbę widocznych paneli książek (maksymalnie trzy).
  Każdy widoczny panel ma własną listę rozwijaną oraz kolumnę z listą posunięć. Wyświetlenie
  dwóch lub trzech książek umożliwia ich łatwe porównanie obok siebie.
  Zaznaczenie opcji <i>Alfabetycznie</i> sortuje posunięcia alfabetycznie i wyrównuje identyczne
  posunięcia w tym samym wierszu we wszystkich książkach.
  </p>
  <p>
  Dla każdej pozycji okno książki debiutowej wyświetla wszystkie dostępne posunięcia,
  które zawiera, oraz ich względne wagi w procentach. Gdy zostanie wykonane posunięcie,
  okno książki debiutowej jest aktualizowane. Kliknięcie posunięcia w oknie książki
  powoduje jego wykonanie w bieżącej pozycji.
  </p>
  <p>
  U dołu okna książki przycisk <i>Książka przeciwnika</i> wyświetla posunięcia,
  których nie ma w książce, ale które są częścią linii obecnych w dalszej części książki.
  Pozwala to silnikowi grać najlepsze posunięcia, a jednocześnie mieć dostępne odpowiedzi 
  w książce, gdy przeciwnik wybiera posunięcia spoza książki. Wyświetlanie tych posunięć z <i>Książki przeciwnika</i>
  pokazuje, gdzie w książce występują luki.
  </p>
  <p>
  Używaną książkę można wybrać z rozwijanej listy 
  w oknie książki.
  </p>
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

# Convert CTG to OBR
set helpTitle(P,Ctg2Obr) "Konwertuj CTG na OBR"
set helpText(P,Ctg2Obr) {<h1>Konwersja książki debiutowej ChessBase z CTG na OBR</h1>
  <p>
  Polecenie <b>Konwertuj CTG na OBR...</b> konwertuje książkę debiutową
  ChessBase (plik <b>.ctg</b> wraz z plikami <b>.cto</b> i <b>.ctb</b>)
  na książkę OpenBook Rich (<b>.obr</b>). Utworzoną książkę można otworzyć
  i przeglądać w <a Book>oknie książki debiutowej</a>.
  </p>

<h3>Jak używać</h3>
  <p>
  Wybierz z menu <menu>Narzędzia: Konwertuj CTG na OBR...</menu>. scidCommunity wykona następujące czynności:
  <ul>
  <li>Poprosi o wskazanie pliku ChessBase <b>.ctg</b>. Pliki <b>.cto</b>
      i <b>.ctb</b> muszą znajdować się w tym samym katalogu.</li>
  <li>Poprosi o wskazanie miejsca zapisu nowej książki <b>.obr</b> (domyślnie w katalogu książek,
      dzięki czemu od razu pojawi się ona  w oknie książki debiutowej).</li>
  <li>Rozpocznie konwersję i wyświetli pasek postępu. W przypadku bardzo dużych książek może to potrwać
      dłuższy czas i wymagać dużo pamięci. Kliknij <b>Anuluj</b>, aby przerwać.</li>
  </ul>
  </p>
  
  <h3>Informacje o książkach OpenBook Rich</h3>
  <p>
  Książka <b>.obr</b> zawiera dla każdej pozycji liczbę partii, wygranych, remisów i przegranych,
  średnie rankingi i wyniki rankingowe, a także rekomendacje autora książki (zielona/niebieska/czerwona)
  oraz adnotacje dotyczące każdego posunięcia. W przeciwieństwie do książek Polyglot
  <b>.bin</b>, książki <b>.obr</b> są tylko do odczytu: można je przeglądać
  w oknie książki debiutowej, ale nie można zmieniać wag posunięć za pomocą
  funkcji <a BookTuning>dostrajania książki debiutowej</a>.
  </p>
  <p><footer>(Updated: scidCommunity, November 2026)</footer></p>
}

# Pomoc dla okna Graj z silnikiem
set helpTitle(P,PlayVsEngine) "Okno Graj z silnikiem"
set helpText(P,PlayVsEngine) {<h1>Okno Graj przeciwko Silnikowi</h1>
  <p>
  Graj przeciwko silnikowi szachowemu <term>UCI</term> z opcjonalną trenerską asystą,
  kontrolą czasu, książkami debiutowymi oraz obsługą namysłu podczas posunięcia przeciwnika (ponder).
  </p>
  <p>
  Drugi silnik, pełniący rolę „trenera” (coach), może pracować w tle, aby wykrywać poważne błędy (blunder)
  popełniane przez gracza i automatycznie dodawać do nich adnotacje.Trener może również obserwować 
  posunięcia gracza i oferować cofnięcie posunięcia (takeback),gdy wykryje słabe lub błędne posunięcie.
  </p>
  <p>
  Okno konfiguracji oferuje następujące opcje:
  <ul>
  <li><term>Silnik:</term> wybierz silnik z listy
  skonfigurowanych silników UCI. Przycisk <term>Konfiguruj silnik </term> otwiera
  okno dialogowe ustawień specyficznych dla silnika, w którym można ograniczyć siłę
  rankingową Elo silnika, dostosować rozmiar tablicy haszującej itp.</li>
  <li><term>Trener obserwuje (Coaching):</term> wybór drugiego silnika do analizy partii w
  tle. Opcjonalne funkcje obejmują: <term>Trener obserwuje</term> (oferuje
  cofnięcie posunięcia przy słabych posunięciach gracza), <term>Dodaj ocenę do adnotacji</term> oraz
  <term>ogranicz czas analizy silnika</term>, aby zmniejszyć obciążenie procesora.</li>
  <li><term>Tryb czasu:</term>
  <ul>
  <li><term>Użyj zegara szachowego:</term> gdy opcja jest zaznaczona, stosowane są standardowe
      ustawienia kontroli czasu (Czas+Dodatek, Stała głębokość, Węzły, Sekundy na posunięcie), a
      zegary odliczają czas w dół. Gdy opcja jest odznaczona, zegary liczą czas w górę bez
      presji czasu, a silnik używa stałego czasu na posunięcie.</li>
      <li><term>Czas + dodatek:</term> zegar Fischera z osobnymi ustawieniami czasu i
      przyrostu (dodatku) dla Białych i Czarnych.</li>
      <li><term>Stała głębokość:</term> silnik prowadzi przeszukiwanie do stałej głębokości (półposunięć).</li>
      <li><term>Węzły:</term> silnik przeszukuje stałą liczbę węzłów.</li>
      <li><term>Sekund na posunięcie:</term> silnik otrzymuje stały czas na posunięcie.</li>
   </ul></li>
  <li><term>Użyj książki:</term> silnik będzie wykonywał posunięcia z wybranej
  książki debiutowej Polyglot (.bin). </li>
  <li><term>Stałe myślenie:</term> silnik analizuje pozycję w czasie
  namysłu gracza.</li>
  <li><term>Rozpocznij od bieżącej pozycji:</term> rozpoczyna partię od
  aktualnej pozycji na planszy.</li>
  <li><term>Wybrany debiut :</term> silnik gra wg debiutu  wybranego
  z poniższej listy.</li>
  </ul>
  </p>
  <p>
  Okno gry wyświetla zegary (w trybie z użyciem zegara szachowego), panel
  wykrywania poważnych błędów (pokazujący, czy silnik popełnił poważny błąd,
  wartość błędu w pionach oraz bieżącą ocenę pozycji) oraz suwak progu błędu  do regulacji czułości.
  </p>
  <p>Wskazówka: Jeśli włączysz <a Graphs>Wykres analizy</a>, będziesz mógł obserwować
  wykorzystanie czasu oraz ocenę pozycji w trakcie partii.</p>
  <p><footer>(Zaktualizowano: scidCommunity, lipiec 2026)</footer></p>
}

# Pomoc: okno trenera debiutów
set helpTitle(P,OpeningTrainer) "Trener debiutów"
set helpText(P,OpeningTrainer) {<h1>Trener debiutów</h1>
  <p>
  Baza danych scidCommunity może służyć jako repertuar debiutowy,
  a każda partia reprezentuje jedną linię debiutową.
  Partie mogą zawierać warianty oraz wartości NAG, aby określać ocenę każdej linii,
  co pozwala oznaczać linie preferowane lub wątpliwe. 
  Aby baza była poprawna dla trenera debiutów, musi też mieć właściwy typ.
  To znaczy, jeśli mają być trenowane debiuty białych, baza musi mieć typ
  <term>Debiuty dla białych</term> (analogicznie dla czarnych
  i obu kolorów). Typ można ustawić w <a Maintenance>Narzędzia bazy danych/Okno narzędzi bazy danych</a>,
  wybierając ikonę albo z menu kontekstowego
  <b>Przełącznika bazy danych</b>.
  </p>
  <p>
  <h2>Tworzenie bazy repertuaru</h2>
  Przed uruchomieniem trenera debiutów pamiętaj, że cała baza repertuaru
  zostanie wczytana do trenera. Z tego powodu warto użyć mniejszej bazy.
  Dobrym pomysłem jest najpierw zebranie dużej bazy partii dobrej jakości,
  a potem przefiltrowanie jej pod konkretny debiut, na
  przykład partię hiszpańską.
  Tak przefiltrowane partie można następnie skopiować do nowej bazy przeznaczonej
  dla wybranego debiutu. Warto nadać jej sensowną nazwę, aby łatwo było
  rozpoznać, do jakiego debiutu służy. Zamiast bazy zawierającej 
  około 2 miliony partii masz wtedy znacznie mniejszą bazę repertuaru,
  która szybko załaduje się do 
  trenera debiutów.
  </p>
  <p>
  Możesz też kupić lub pobrać specjalne bazy danych obejmujące
  konkretne debiuty, chociaż nie możemy wskazać żadnych możliwych źródeł
  w tym pliku pomocy.
  </p>
  <p>
  Gdy masz już mniejszą bazę obejmującą tylko potrzebny debiut,
  ustaw jej typ, jak opisano wyżej.
  Aby używać trenera debiutów z tą nową bazą repertuaru, trzeba ponownie uruchomić
  scidCommunity.
  </p>
  <p>
  Jeśli chcesz, aby trener debiutów działał lepiej, możesz oznaczyć
  niektóre partie jako "Debiut białych" lub "Debiut czarnych". Dokładnym
  sposobem na zrobienie tego byłoby przejrzenie całej bazy danych "ręcznie"
  i przypisanie flag indywidualnie. Szybszym sposobem może być
  przefiltrowanie bazy danych pod kątem debiutów białych, a następnie ustawienie flagi dla
  wszystkich przefiltrowanych partii, i podobnie dla debiutów czarnych. Pamiętaj, że
  możesz mieć repertuar dla białych i czarnych w tej samej bazie danych.
  Flagi można ustawiać w ten sposób w <a Maintenance>Narzedzia bazy danych/Okno Narzedzi bazy danych</a>. 
  Sposób filtrowania partii do oznaczania flagami zależy
  całkowicie od użytkownika. Jednym z możliwych sposobów jest filtrowanie partii 1-0 dla
  debiutów białych i 0-1 dla debiutów czarnych. Ten sposób nie jest jednak najlepszy,
  a znalezienie systemu najwygodniejszego dla siebie pozostawia się 
  użytkownikowi.
  </p>
  <p>
  Wreszcie, aby działać najlepiej, Trener debiutów może wykorzystywać wartości NAG do określenia,
  jak należy ocenić posunięcie w debiucie. Więcej informacji znajdziesz w <a NAGs>pomocy
  dotyczącej adnotacji NAG</a>.
  </p>
  <p>
  <h2>Korzystanie z trenera debiutów</h2>
  Aby skorzystać z trenera debiutów, najpierw otwórz utworzoną przez siebie bazę repertuaru
  lub bazę odpowiedniego typu. Następnie wybierz <b>Graj / Trening / Debiuty</b>.
  Wyświetlone okno dialogowe oferuje kilka opcji dotyczących kolejnej
  sesji treningowej
  <ul>
      <li><term>białymi</term>/<term>czarnymi</term>/<term>obie strony</term> –
      pozwala wybrać stronę debiutu do trenowania
      </li>
      <li><term>Pozwalaj tylko na najlepsze posunięcia</term> - będzie traktować posunięcia o niższej ocenie
      jako błąd. Ocena linii jest określana przez wartości NAG.</li>
      <li><term>Przeciwnik gra najlepsze posunięcia</term> – scidCommunity zawsze zagra
      najlepszą kontynuację zgodnie z bazą repertuaru. Jeśli
      opcja jest odznaczona, scidCommunity może wybierać również kontynuacje o niższej
      ocenie. Jest to pomocne, aby nauczyć się również obalania danej linii.
      </li>
      <li><term>Tylko oznaczone linie</term> – scidCommunity będzie grać wyłącznie linie
      z partii oznaczonych jako <term>Debiut białych</term> lub
      <term>Debiut czarnych</term>.
      </li>
      <li><term>Wyzeruj statystyki</term> wyzeruje statystyki przed 
      rozpoczęciem treningu.</li>
  </ul>
  Naciśnij przycisk <term>Kontynuuj</term>, aby przejść do treningu.
  </p>
  <p>
  Pojawi się właściwe okno trenera debiutów. Można w nim wyświetlić
  możliwe posunięcia kandydujące (domyślnie ukryte), a także wyświetlić ich
  wartości, po prostu włączając te funkcje. Jeśli włączona jest opcja <term>Pokaż
  statystyki</term>, bieżące statystyki są pokazywane w kolorowo oznaczonych
  polach pod tym polem wyboru. W przeciwnym razie ogólne
  statystyki można uzyskać za pomocą przycisku <term>Pokaż raport</term>
  </p>
  <h3>Statystyki trenera debiutów</h3>
  <p>
  Wyświetlane są cztery liczby przedstawiające statystyki dla bieżącej pozycji:
  <ul>
  <li><term>Zielona</term> – liczba dobrych posunięć wykonanych przez 
  użytkownika</li>
  <li><term>Żółta</term> – liczba wątpliwych posunięć wykonanych, które
  znajdują się w repertuarze</li>
  <li><term>Czerwona</term> – liczba wykonanych posunięć, których nie ma w
  repertuarze</li>
  <li><term>Biała</term> – liczba przypadków, w których napotkano daną
  pozycję</li>
  </ul>
  </p>
  
  <h3>Raport</h3>
  <p>
  Raport pokazuje statystyki dla całego repertuaru i przedstawia
  informacje o wiedzy użytkownika:
  <ul>
  <li><term>Pozycje w repertuarze</term> – całkowita liczba
  pozycji w repertuarze (wszystkie linie w bazie danych)</li>
  <li><term>Pozycje niezagrane</term> – pozycje, które nigdy nie zostały
  napotkane</li>
  <li><term>Pozycje zagrane</term> – pozycje, które zostały zagrane, oraz
  suma liczby ich wystąpień. Należy zauważyć, że ta
  liczba przedstawia sumę wystąpień danej pozycji we wszystkich
  liniach debiutowych: liczba ta może szybko stać się duża dla pozycji
  bliskich pozycji startowej</li>
  <li><term>Sukces</term> – liczba dobrych posunięć wykonanych przez gracza</li>
  <li><term>Wątpliwe posunięcia</term> – liczba słabych posunięć wykonanych przez
  gracza</li>
  <li><term>Spoza repertuaru</term> – liczba posunięć wykonanych przez
  gracza, których nie ma w repertuarze</li>
  </ul>
  </p> 
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

# Now part of Play versus Engine (see above)

# Trener taktyki
set helpTitle(P,TacticsTrainer) "Trening: Taktyka"
set helpText(P,TacticsTrainer) {<h1>Trening: Taktyka</h1>
  <p>
  scidCommunity oferuje możliwość rozwiązywania zadań szachowych. Ta funkcja wymaga
  specjalnych baz danych zawierających zadania. Bazy te są wyszukiwane w
  katalogu <term>Bazy</term>, który można wskazać w menu <b>Opcje / Zasoby / Katalog baz </b>.
  W przeciwieństwie do innych baz, te bazy zwykle nie zawierają
  pełnych partii, a jedynie pozycję startową, znaną z typowych
  książek z zadaniami taktycznymi. W rzeczywistości każdą książkę z zadaniami 
  można łatwo przekształcić w taką bazę treningową, po prostu 
  ustawiając pozycje i zapisując je w katalogu <term>Bazy</term>.
  Dodatkowo trzeba ustawić typ bazy na <term>Taktyka</term>
  za pomocą okna <a
  Maintenance>Narzędzia bazy danych</a>.
  </p>
  <p>
  Po wybraniu Graj / Trening / Taktyka pojawia się okno dialogowe, które
  pozwala wybrać bazę treningową. Wyświetlana jest tam nazwa bazy, a po niej
  liczba rozwiązanych zadań oraz całkowita liczba zadań w bazie, podana w nawiasie.
  Oznacza to, że scidCommunity przechowuje informacje o zadaniach, które użytkownik już
  rozwiązał w danej bazie. Wybranie bazy i
  kliknięcie przycisku <term>Wyzeruj wyniki</term> wyzeruje te
  informacje, oznaczając wszystkie zadania jako nierozwiązane.
  </p>
  <p>
  <b>Uwaga</b>: zaleca się zamknięcie okna <a PGN>PGN</a> i zaznaczenie opcji
  <term>Ukryj następne posunięcie</term> w menu kontekstowym okna
  informacyjnego głównego okna scidCommunity. W przeciwnym razie oszukiwanie jest bardzo proste.
  </p>
  <p>
  Aby znaleźć rozwiązania zadań szachowych w bazie, pozycje są analizowane
  przez skonfigurowany silnik szachowy. scidCommunity uruchamia go tylko
  na potrzeby treningu i zamyka po zamknięciu okna treningowego.
  Dzięki temu trening nie przejmuje silnika używanego w otwartym
  oknie silnika. Silnik wybiera się z listy <term>Silnik</term>
  w oknie dialogowym. Lista zawiera skonfigurowane silniki UCI.
  Suwak <term>Sekundy na pos.</term> określa czas, jaki silnik ma na
  znalezienie rozwiązania. Zwykle wystarczy kilka sekund, ponieważ zadania
  taktyczne najczęściej zawierają wymuszony wariant, który większość
  silników znajduje bardzo szybko.
  </p>
  <p>
  Kliknięcie przycisku <term>Kontynuuj</term> rozpocznie ćwiczenie,
  wyświetlając pierwsze nierozwiązane zadanie. Oznacza to, że można
  kontynuować pracę nad bazą. Również jeśli jakieś zadanie zostało pominięte w
  pierwszej sesji lub pozostało nierozwiązane, zostanie ono wyświetlone ponownie. Pojawi się nowe okno
  zawierające zegar i kilka przycisków. Zegar
  służy jedynie użytkownikowi do sprawdzenia, jak długo zastanawiał się nad daną
  pozycją. Czas potrzebny na rozwiązanie zadania nie jest w żaden sposób oceniany.
  </p>
  <p>
  Niektóre zadania taktyczne nie kończą się matem, ale poprawne
  rozwiązanie daje wyraźną przewagę. Jeśli chcesz rozegrać te
  scenariusze i uznać zadanie za rozwiązane tylko w przypadku wygranej, po prostu
  zaznacz opcję <term>Wygraj wygraną partię</term>. (Opcja ta nie ma
  znaczenia w przypadku jednoznacznego rozwiązania matującego.)
  </p>
  <p>
  Jeśli zadania nie można rozwiązać, można zaznaczyć pole wyboru
  <term>Pokaż rozwiązanie</term>. Rozwiązanie zostanie wówczas wyświetlone
  poniżej, w ciemnoszarym polu.
  </p>
  <p>
  Kliknięcie przycisku <term>Następne</term> pozwala użytkownikowi pominąć
  zadanie i przejść dalej, przycisk <term>Przerwij</term> zakończy trening
  taktyczny i zamknie bazę danych. Oprócz przycisku <term>Następne</term>
  użytkownik może wybrać zadanie w dowolny sposób, w jaki można
  wybrać partię w bazie danych w scidCommunity, np. wybierając losową
  partię przez Ctrl-? lub przechodząc do zakładki, czy po prostu poprzez <a
  GameList>listę partii</a>.
  </p>
  <p><footer>(Updated: scidCommunity, November 2026)</footer></p>
}

# Znajdź najlepsze posunięcie 
set helpTitle(P,FindBestMove) "Trening: Znajdź najlepsze posunięcie"
set helpText(P,FindBestMove) {<h1>Trening: Znajdź najlepsze posunięcie</h1>
  <p>
  Podczas analizy partii silnikiem można wyszukiwać zadania
  taktyczne. W tym celu włącz opcję <term>Oznacz ćwiczenia
  taktyczne</term> w <a ReviewSettings>Ustawieniach analizy</a>.
  Jeśli silnik wykryje takie zadanie, scidCommunity
  oznaczy partię flagą <term>T</term> (taktyka)
  i doda specjalny komentarz opisujący znalezione
  zadanie.
  </p>
  <p>
  Aby skorzystać z tej metody treningowej, wymagana jest odpowiednio przygotowana
  baza danych. Można to osiągnąć poprzez wsadowe opatrywanie komentarzami zestawu partii lub
  po prostu pobrać je ze <url
  http://Scid.sourceforge.net/>strony internetowej scidCommunity</url>.
  Po otwarciu odpowiednio przygotowanej bazy danych wystarczy wybrać Graj /
  Trening / Znajdź najlepsze posunięcie. scidCommunity przejdzie wtedy do następnego miejsca
  z uderzeniem taktycznym, licząc od bieżącej pozycji partii. W razie potrzeby zostanie
  wczytana odpowiednia nowa partia, a scidCommunity wyświetli krytyczną
  pozycję. Użytkownik musi teraz znaleźć najlepszą kontynuację.
  Aby przejść do następnej pozycji taktycznej, wystarczy kliknąć prawym przyciskiem myszy
  przycisk przejścia do końca partii.
  </p>
  <p>
  Do tego ćwiczenia zaleca się zamknięcie okna <a PGN>PGN</a> oraz ustawienie
  opcji <term>Ukryj następne posunięcie</term> w menu kontekstowym okna stanu.
  </p>
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

# Logowanie do FICS
set helpTitle(P,FICSLogin) "Logowanie do FICS"
set helpText(P,FICSLogin) {<h1>Logowanie do FICS</h1>
  <p>
  Free Internet Chess Server (FICS) to dobre miejsce do gry w szachy
  online z ludźmi z całego świata o różnym poziomie gry. Jedną z dużych
  zalet jest możliwość gry z ludzkimi przeciwnikami. Dodatkowo FICS oferuje
  system rankingowy, który pozwala sprawdzać własną siłę gry i śledzić
  postępy. Ponadto FICS transmituje międzynarodowe turnieje, które można
  obserwować i omawiać na żywo na serwerze, a także oferuje
  kilka opcji treningowych.
  Szczegółowy opis usług oraz informacje o tym, jak zostać członkiem FICS,
  znajdują się na stronie głównej FICS pod adresem
  [http://www.freechess.org](http://www.freechess.org).
  </p>
  <p>
  Choć w zasadzie FICS można używać zwykłym programem telnetowym,
  granie z prawdziwym programem szachowym daje kilka zalet.
  Dlatego scidCommunity oferuje interfejs do tego serwera. Aby nawiązać
  połączenie z serwerem, trzeba się najpierw zalogować i
  podać kilka parametrów:
  <ul>
      <li><term>Login:</term> to twoja nazwa logowania na serwerze FICS.
      Jej wartość jest zapisywana w konfiguracji scidCommunity do późniejszego
      użycia.</li>
      <li><term>Password:</term> określa hasło do logowania.
      <b>Uwaga</b>: hasło jest widoczne podczas wpisywania, więc każdy może je przeczytać.
      Dodatkowo hasło jest przechowywane w postaci zwykłego tekstu w 
      konfiguracji scidCommunity.
      Jeśli korzystasz z publicznie dostępnego systemu, upewnij się, że katalog
      konfiguracji scidCommunity ma odpowiednie uprawnienia.
      </li>
      <li><term>Time seal</term> jeśli zaznaczone, wszystkie połączenia z serwerem FICS
      są prowadzone przez program <term>timeseal</term>. Celem <term>timeseal</term>
      jest radzenie sobie z opóźnieniami sieciowymi i utrzymywanie
      prawidłowej kolejności zegarów, co oznacza, że nie powinieneś przegrać
      partii na czas tylko dlatego,
      że masz bardzo wolne połączenie sieciowe. Odpowiedni program
      <term>timeseal</term> dla twojego systemu operacyjnego trzeba
      wybrać w następnym polu.
      Jest on dostępny bezpłatnie, ale trzeba go pobrać osobno ze strony
      [http://www.freechess.org](http://www.freechess.org).
      </li>
      <li><term>Server port</term> określa port na serwerze.
      Domyślnie jest to 5000 i powinno wystarczyć w większości przypadków.</li>
      <li><term>Timeseal port</term> określa port, na którym nasłuchuje program
      <term>timeseal</term>. Domyślnie jest to 5001 i powinno wystarczyć
      w większości przypadków.</li>
   </ul>
   Wszystkie te ustawienia są zapisywane w konfiguracji scidCommunity, więc
   trzeba je podać tylko raz.
   </p>
  <p>
  Po sprawdzeniu ustawień można połączyć się z serwerem FICS,
  klikając przycisk <term>Połącz</term>. Alternatywnie scidCommunity oferuje
  logowanie anonimowe poprzez wybranie opcji <term>Zaloguj jako gość</term>. W tym
  trybie można wypróbować wszystkie funkcje FICS, grając anonimowo, ale
  nie będzie można grać partii rankingowych ani uzyskać własnego
  rankingu. Różnice między kontem gościa a zwykłym kontem
  opisano w dokumentacji na stronie domowej FICS.
  </p>
  <p>
  <b>Uwaga</b>: oprócz standardowych szachów FICS oferuje też szereg
  wariantów szachowych, takich jak bughouse czy crazyhouse itd. scidCommunity nie obsługuje
  żadnego z tych wariantów, więc nie można w nie grać za pomocą scidCommunity. Jeśli
  chcesz grać w warianty, warto sprawdzić inne interfejsy.
  FICS oferuje na swojej stronie domowej szereg graficznych
  interfejsów do pobrania.
  </p>
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

# Znajdź przeciwnika w FICS
set helpTitle(P,FICSfindOpp) "Znajdź przeciwnika w FICS"
set helpText(P,FICSfindOpp) {<h1>Znajdź przeciwnika w FICS</h1>
  <p>
  To okno dialogowe oferuje wygodny sposób na wyzwanie innych graczy na
  partię, w terminologii FICS – na <term>złożenie wyzwania (seek)</term>. W tym celu trzeba
  ustawić kilka parametrów:
  <ul>
      <li><term>Czas początkowy (min)</term> ustawia początkowy czas na
      partię w minutach.</li>
      <li><term>Przyrost (sek)</term> ustawia przyrost czasu na posunięcie,
      co jest odpowiednikiem <term>zegara Fischera</term>. Ustawienie wartości
      0 spowoduje, że partia będzie trwać <term>Czas początkowy</term> minut.
      </li>
      <li><term>Partia rankingowa</term>: jeśli zaznaczone, partia będzie liczona do rankingu,
      odznacz, aby zagrać partię towarzyską.</li>
      <li><term>kolor</term>: jeśli ustawiony na automatyczny, to
      przeciwnik wybiera kolor, którym chce grać, a Ty zaakceptujesz
      jego wybór. Jeśli chcesz grać konkretnie czarnymi lub białymi,
      zaznacz odpowiedni wybór.
      </li>
      <li><term>Ogranicz ranking pomiędzy</term> pozwala zaoferować partię
      graczom w podanym przedziale rankingowym. Korzystanie z tej opcji może
      zapewnić grę z przeciwnikami w Twoim przedziale rankingowym i tym samym
      zapewnić dobrą partię.
      </li>
      <li><term>Potwierdzaj ręcznie</term> pozwala potwierdzić lub odrzucić
      partię, gdy inny gracz zaakceptuje Twoje wyzwanie.</li>
      <li><term>Filtruj za pomocą formuły</term>: na FICS każdy gracz może
      ustawić formułę, która opisuje, jakie wyzwania będą automatycznie
      odrzucane. Tę formułę można włączyć, zaznaczając to pole.
      </li>
   </ul>
   Kliknięcie przycisku <term>Wystaw wyzwanie</term> umieści Twoją
   ofertę na serwerze.
  </p>
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

# FICS
set helpTitle(P,FICS) "FICS: gra w internecie"
set helpText(P,FICS) {<h1>FICS: gra w internecie</h1>
  <p>
  Okno jest podzielone poziomo na dwie główne części. U góry wyświetlane jest
  okno konsoli. Tutaj pojawiają się wszystkie wiadomości wysyłane do serwera lub
  odbierane z serwera. Zwykłe wiadomości są wyświetlane na
  zielono, oferty partii od innych graczy pojawiają się na czerwono, polecenia wysyłane
  do serwera są poprzedzone znakiem zachęty.
  </p>
  <p>
  Interakcja z FICS odbywa się za pomocą poleceń. Dlatego poniżej
  okna konsoli znajduje się wiersz poleceń. Tutaj użytkownik może wprowadzać polecenia
  wysyłane do serwera, naciskając Enter lub przycisk
  <term>wyślij</term>. Opisanie wszystkich poleceń FICS wykracza poza zakres tego
  dokumentu, jednak FICS oferuje rozbudowany system pomocy online. Aby
  zobaczyć listę możliwych poleceń, można wpisać <term>help
  commands</term>. Aby zobaczyć szczegółową dokumentację konkretnego
  polecenia, wystarczy poprzedzić jego nazwę słowem <term>help</term>. Należy pamiętać, że
  polecenie może mieć kilka stron pomocy. Aby przewinąć w dół, wpisz polecenie
  <term>next</term>.
  </p>
  <p>
  Poniżej wiersza poleceń okno dialogowe jest podzielone na dwie części. Po
  lewej stronie znajdują się zegary, jeden dla białych i jeden dla czarnych.
  Kliknięcie w zegar zatrzyma go, wewnątrz zegarów analogowych
  pokazywana jest reprezentacja cyfrowa.
  </p>
  <p>
  Po prawej stronie zegarów znajdują się przyciski poleceń:
  <ul>
    <li><term>Cisza</term> przefiltruje większość wiadomości na
    FICS, które nie są skierowane bezpośrednio do użytkownika. Jest to
    równoważne wysłaniu poleceń FICS
    <ul>
    <li>set gin 0</li>
    <li>set seek 0</li>
    <li>set silence 0</li>
    <li>set chanoff 1</li>
    </ul>
    </li>
    <li><term>Oferty</term> pokaże graficzną prezentację
    bieżących ofert partii. Oś Y pokazuje ranking Elo
    przeciwnika (im wyższy jego poziom, tym wyżej pojawia się oferta),
    natomiast oś X wykresu pokazuje tempo partii (im
    dalej w prawo, tym wolniejsza partia). Pierwsza czerwona linia
    oznacza standardowe tempo <term>Blitz</term> (5 min., bez przyrostu),
    natomiast druga czerwona linia oznacza standardowe tempo
    <term>Rapid</term> (15 min., bez przyrostu). Dodatkowo oferty wykorzystują
    następujące kodowanie:
    <ul>
       <li><green>Zielony</green>: oferty od ludzkich przeciwników</li>
       <li><blue>Niebieski</blue>: oferty od przeciwników komputerowych</li>
       <li><red>Czerwony</red>: partie o łącznym czasie ponad 1 godziny</li>
       <li><gray>Szary</gray>: oferty anonimowe, czyli oferty od kont gościnnych</li>
       <li>Kwadraty: partie nierankingowe</li>
       <li>Koła: partie rankingowe</li>
    </ul>
    Najechanie myszą na konkretną ofertę pokazuje pełne szczegóły
    w formie tekstowej:
    <ul>
       <li>numer partii</li>
       <li>identyfikator logowania gracza</li>
       <li>ranking gracza w nawiasie</li>
       <li>czas początkowy / przyrost czasu</li>
       <li>słowo "rated" (rankingowa) lub "unrated" (nierankingowa) w zależności od oferty</li>
       <li>słowo "[white]" lub "[black]", jeśli przeciwnik chce
       grać wyłącznie wybranym kolorem</li>
    </ul>
    Aby zaakceptować ofertę, wystarczy kliknąć na symbol.
  <li><term>Znajdź przeciwnika</term> otwiera <a FICSfindOpp>okno dialogowe</a>
  pozwalające złożyć ofertę.</li>
  <li><term>Remis</term> oferuje remis w trwającej partii</li>
  <li><term>Przerwij</term> przerywa trwającą partię</li>
  <li>term>Poddaj się</term> poddaje trwającą partię</li>
  <li><term>Cofnij</term> cofa pół posunięcia, przydatne w
  analizie</li>
  <li><term>Cofnij 2</term> cofa całe posunięcie, przydatne w
  analizie</li>
  <li><term>Partie</term> podaje listę trwających partii na serwerze.
  Należy pamiętać, że konsola FICS jest traktowana jako mająca szerokość 80 znaków,
  dlatego, aby uzyskać czytelną tabelę, konieczne może być zmiana rozmiaru okna FICS.
  </li>
  
  <li><term>Zamknij</term> zamyka połączenie z FICS</li>
  </ul>
  </p>

  <h3><name Training>Wykłady FICS</name></h3>
  <p>
  FICS oferuje kilka opcji treningu szachowego. Jedne z bardziej
  znanych to boty wykładowe <term>LectureBot</term> i
  <term>WesBot</term>. Działają one cały czas na FICS i oferują różne
  sesje treningowe, w których można uczestniczyć za pomocą scidCommunity. Początek każdej
  sesji jest ogłaszany na <term>kanale 67</term> FICS. Dlatego,
  aby zobaczyć te ogłoszenia, należy najpierw dodać ten kanał do
  osobistej listy obserwowanych. Można to zrobić za pomocą polecenia <term>+channel
  67</term> (można go ponownie usunąć za pomocą <term>-channel 67</term>).
  Gdy np. LectureBot ogłosi sesję treningową, można wziąć w niej udział,
  wpisując <term>observe lecturebot</term>. Dodatkowe funkcje botów
  oraz informacje o innych dostępnych botach znajdują się 
  w dokumentacji online FICS.
  </p>

  <h3><name Observe>Obserwowanie partii na FICS</name></h3>
  <p>
  Od czasu do czasu FICS <term>retransmituje</term> ważne wydarzenia
  w międzynarodowych szachach. W takich przypadkach można obserwować partie na
  żywo na serwerze i omawiać je z innymi użytkownikami FICS. Aby dowiedzieć się,
  jakie partie są obecnie retransmitowane (jeśli w ogóle), można poprosić retransmisję o
  listę poleceniem <term>relay listgames</term>. Ponieważ FICS oczekuje terminala
  o szerokości 80 znaków, może być konieczna zmiana rozmiaru okna FICS w scidCommunity,
  aby uzyskać czytelną tabelę. Wpisy w tabeli to: najpierw
  numer partii, dwukropek, następnie przeciwnicy, wynik partii (gwiazdka *
  oznacza partię trwającą, jak zwykle) oraz <a ECO>kod ECO</a>
  debiutu. Aby obserwować konkretną partię, wystarczy wpisać <term>observe
  numerpartii</term>. scidCommunity wyświetli wtedy bieżącą pozycję na
  szachownicy, zegary będą pokazywać prawidłowe wartości przesyłane przez
  retransmisję, a wszystkie dotychczasowe posunięcia partii zostaną pobrane wraz z typowymi
  polami nagłówka <a PGN>PGN</a>. Jeśli gracz wykona posunięcie, jest ono wykonywane w scidCommunity
  jak zwykle. Aby omówić partię z innymi obserwatorami,
  można użyć poleceń <term>whisper</term> i <term>kibitz</term>. Więcej informacji o
  tych poleceniach znajduje się w pomocy online. Wszystkie te rozmowy
  można odczytać w konsoli.
  </p>
  <p>
  Należy zauważyć, że w scidCommunity można obserwować tylko jedną partię naraz.
  </p>

  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

# Dostrajanie książki
set helpTitle(P,BookTuning) "Dostrajanie książki debiutowej"
set helpText(P,BookTuning) {<h1>Dostrajanie książki</h1>
   <p>
   Dla każdego posunięcia z książki debiutowej podany jest procent określający
   prawdopodobieństwo, że scidCommunity użyje tego posunięcia. Za pomocą funkcji 
   <term>Dostrajanie książki debiutowej</term> można dostosować te wartości. Najpierw należy ustawić pozycję,
   w której mają zostać przyjęte linie. Po wybraniu <b>Narzędzia / Dostrajanie książki debiutowej</b>
   pojawia się małe okno przedstawiające posunięcia w książce i ich procentowy udział
   w polu obrotowym. Należy zauważyć, że wyświetlane są tylko liczby całkowite, dlatego
   może pojawić się wartość 0, oznaczająca, że dane posunięcie ma prawdopodobieństwo "mniejsze
   niż 1%". (Najprawdopodobniej zdarza się to w książkach generowanych automatycznie
   na podstawie zbiorów partii.) Oczywiście wszystkie liczby sumują się do 100%.
   </p>
   <p>
   Aby poruszać się po gałęziach książki, wystarczy kliknąć
   linię w oknie dostrajania książki lub poruszać się po partii w zwykły sposób
   w scidCommunity.
   </p>
   <p>
   Aby dostosować prawdopodobieństwo, np. zwiększyć prawdopodobieństwo danego
   wariantu, wystarczy zwiększyć jego wartość. Choć pozostałe wartości
   pozostają takie same, scidCommunity przeliczy je ponownie po naciśnięciu przycisku
   <term>Zapisz</term>.
   </p>
   <p>
   Wybranie opcji <term>Eksportuj</term> wyeksportuje gałąź książki od
   bieżącej pozycji w postaci pojedynczej partii. Kontynuacja
   o najwyższym prawdopodobieństwie utworzy linię główną, a wszystkie
   inne zostaną zapisane jako warianty. Pozwala to na
   częściowo ręczny wybór linii do uwzględnienia w nowo tworzonej książce. Należy zauważyć,
   że scidCommunity obsługuje 3000 posunięć w pojedynczej partii, dlatego najprawdopodobniej
   nie będzie możliwe (ani szczególnie sensowne), aby
   wyeksportować całą książkę debiutową do jednej partii. Należy też zauważyć, że eksport
   można wykonywać przyrostowo. Oznacza to, że nowe linie są dodawane do już
   istniejących. Pozwala to również na łączenie kilku ksiąg.
   </p>
  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

set helpTitle(P,Eboards) "Elektroniczne szachownice"
set helpText(P,Eboards) {<h1>Elektroniczne szachownice</h1>
  <p>
  scidCommunity obsługuje elektroniczne szachownice (e-board) za pomocą
  sterowników opracowanych przez Grahama O'Neilla. Można je bezpłatnie
  pobrać ze strony <url https://goneill.co.nz/chess>https://goneill.co.nz/chess</url>.
  Znajduje się tam lista szachownic obsługiwanych przez poszczególne
  sterowniki. Należą do nich m.in. Certabo, Chessnut, DGT, DGT Pegasus,
  HOS, iChessOne, Millennium, Novag, Saitek, Square Off i Tabutronic.
  </p>
  <p>
  Sterowniki Grahama są dostępne jako programy dla systemu Windows oraz silniki UCI dla systemu Linux.
  Na jego stronie podano, które szachownice działają w poszczególnych systemach oraz jakie składniki
  należy zainstalować w systemie Linux (bibliotekę Qt Pascal i regułę
  udev). Sterowniki dla systemu macOS nie są dostępne.
  </p>
  <p>
  W systemie Linux używaj scidCommunity pobranego w formacie <b>.deb</b>,
  <b>.rpm</b> lub <b>AppImage</b> (albo pakietów AUR lub Copr). Wersje
  <b>Flatpak</b> i <b>Snap</b> nie mogą uruchamiać sterowników, ponieważ
  silniki działają w ich odizolowanym środowisku, które nie ma dostępu
  do wymaganej przez sterowniki biblioteki Qt Pascal (ani do szachownicy
  podłączonej przez USB lub Bluetooth). Uruchomiony w ten sposób sterownik
  natychmiast się zatrzymuje, wyświetlając komunikat "The connection with the engine terminated unexpectedly".
  </p>
  
  <h3>Podłączanie szachownicy</h3>
  <ul>
  <li>1. Pobierz ze strony Grahama sterownik w wersji <b>silnika UCI</b>
  przeznaczony do Twojej szachownicy i zainstaluj go zgodnie z instrukcją.</li>
  <li>2. Dodaj sterownik do <a Engine Configure>listy silników</a>,
  tak samo jak każdy inny silnik, i ustaw pole <b>Katalog</b> na katalog,
  w którym znajduje się sterownik. Sterownik przechowuje tam swoje
  ustawienia, a niektóre sterowniki wczytują z tego samego katalogu bibliotekę.</li>
  <li>3. Otwórz <a Engine>okno silnika</a> z tym sterownikiem i uruchom go.
  Sterownik informuje scidCommunity, kto go opracował. Od tej chwili
  to okno służy do obsługi podłączonej szachownicy.</li>
  </ul>
  
  <h3>Działanie szachownicy</h3>
  <ul>
  <li>Posunięcie wykonane na szachownicy jest wprowadzane do partii
  tak samo jak posunięcie wykonane myszą. Jeśli jest to następne
  posunięcie partii (lub jednego z jej wariantów), scidCommunity
  przechodzi do niego. W przeciwnym razie dodaje je jako nowe posunięcie lub wariant.</li>
  <li>Za każdym razem, gdy zmienia się pozycja na ekranie, jest ona przesyłana do sterownika. Szachownica,
  która potrafi wyświetlać pozycje (za pomocą podświetlenia pól lub przesuwania bierek),
  odwzorowuje przebieg partii podczas przechodzenia przez kolejne posunięcia.</li>
  <li>Można więc odtwarzać partię na szachownicy: wykonuj na niej
  posunięcia z partii, a partia będzie za nimi podążać.</li>
  <li>Sterownik może również umożliwiać cofanie posunięć lub powrót
  do początku partii za pomocą szachownicy.</li>
  <li>Jeśli szachownica zgłosi posunięcie nielegalne w pozycji wyświetlanej na ekranie, zostanie
  odtworzony dźwięk ostrzegawczy, a posunięcie nie zostanie wprowadzone.</li>
  </ul>
  
  <h3>Uwagi</h3>
  <ul>
  <li>Okno silnika musi być uruchomione i śledzić przebieg partii.
  Wstrzymane lub zablokowane okno nie odbiera posunięć z szachownicy.</li>
  <li>Szachownicą steruje tylko okno silnika śledzące główną partię,
  a nie panel silnika w przeglądarce PGN.</li>
  <li>Aby rozegrać partię z silnikiem przy użyciu szachownicy, pozostaw otwarte okno silnika obsługującego
  szachownicę i użyj funkcji <a PlayVsEngine>Graj z silnikiem</a>, wybierając inny silnik jako
  przeciwnika. Funkcja Graj z silnikiem nie wybiera automatycznie szachownicy, która już działa jako przeciwnik
  lub trener.</li>
  <li>Jeśli połączenie z szachownicą zostanie przerwane (na przykład szachownica Bluetooth znajdzie się poza zasięgiem)
  , sterownik może tego  nie zgłosić — szachownica po prostu przestanie reagować. Zatrzymaj
  i ponownie uruchom okno silnika, aby nawiązać połączenie.</li>
  <li>W systemie Linux szachownica podłączona przez USB wymaga reguły udev,
  która umożliwia dostęp do urządzenia. Modele jednego producenta mogą
  mieć różne identyfikatory produktu USB (tak jest w przypadku Chessnut
  Air i Chessnut Pro), dlatego reguła uwzględniająca tylko identyfikator
  producenta obejmuje wszystkie modele. Na przykład dla Chessnut:<br> <tt>SUBSYSTEM=="usb", ATTRS{idVendor}=="2d80",
  TAG+="uaccess"</tt><br> <tt>KERNEL=="hidraw*", ATTRS{idVendor}=="2d80", TAG+="uaccess"</tt></li>
  <li>Twórcy scidCommunity nie mają elektronicznych szachownic do testowania.
  Użytkownicy testowali na Linuksie modele Chessnut Evo i Chessnut Pro
  (przez USB i Bluetooth). Prosimy zgłaszać, co działa, a co nie, na stronie
  <url https://github.com/whelanh/scidCommunity>https://github.com/whelanh/scidCommunity</url>.</li>
  </ul>
  <p>
  Wcześniejsze wersje miały własny sterownik do szachownicy Novag Citrine
  oraz konsolę „silnika wejściowego” DGT. Sterowniki Grahama zastępują oba te rozwiązania.
  </p>
  <p><footer>(Updated: scidCommunity, December 2026)</footer></p>
}

set helpTitle(P,Sounds) "Dźwięki"
set helpText(P,Sounds) {<h1>Dźwięki</h1>
  <p>
  Karta <term>Dźwięki</term> w oknie <menu>Opcje: Preferencje</menu> pozwala ustawić dźwięki
  odtwarzane podczas wykonywania posunięć i przechodzenia przez partię.
  </p>
  <ul>
  <li><term>Motyw dźwiękowy</term>: zestaw dźwięków posunięć. Motyw to
  katalog w <b>sounds/themes</b>; możesz dodać własny.</li>
  <li><term>Tylko dźwięk posunięcia</term>: jeden dźwięk dla każdego
  posunięcia (inny dla bicia, roszady, szacha i promocji) zamiast
  komunikatu głosowego.</li>
  <li><term>Zapowiadaj nowe posunięcia</term>, <term>Zapowiadaj posunięcia
  przy przechodzeniu do przodu</term> i <term>Zapowiadaj przy cofaniu</term>:
  określają, kiedy posunięcia są odczytywane na głos.</li>
  <li><term>Dźwięki przy symbolach komentarza i komentarzach</term>: szczegóły poniżej.</li>
  </ul>

  <h3>Dźwięki przy symbolach komentarza</h3>
  <p>
  Gdy ta opcja jest włączona, przejście do przodu na posunięcie powoduje odtworzenie dźwięku
  odpowiadającego jego symbolowi komentarza, po dźwięku samego posunięcia:
  </p>
  <ul>
  <li><b>!!</b> i <b>??</b>: długa wznosząca się i długa opadająca fraza (instrumenty smyczkowe)</li>
  <li><b>!</b> i <b>?</b>: krótka wznosząca się i krótka opadająca fraza (instrumenty smyczkowe)</li>
  <li><b>!?</b> i <b>?!</b>: łagodny wzrost i łagodny spadek (saksofon)</li>
  </ul>
  <p>
  Dobry symbol oznacza dźwięk wznoszący się, a odpowiadający mu zły — opadający. Po posunięciu z komentarzem
  odtwarzany jest dźwięk przypominający uderzenie w szklany kieliszek. Komentarze zawierające
  wyłącznie dane, takie jak czas na zegarze lub ocena silnika,  nie wywołują żadnego dźwięku.
  </p>
  <p>
  Dźwięki te współpracują z pozostałymi opcjami. Gdy posunięcie jest zapowiadane (dźwiękiem lub głosem),
  dźwięki komentarza są odtwarzane po nim. Gdy nie ma zapowiedzi, odtwarzane są tylko dźwięki komentarza.
  Ponieważ zapowiedzi głosowe trwają długo, podczas odtwarzania partii w tempie gry przy szachownicy opcja
  <term>Tylko dźwięk posunięcia</term> lub całkowite wyłączenie zapowiedzi pozwala zachować niewielki odstęp
  między posunięciem a dźwiękiem komentarza.
  </p>
  <p>
  Dźwięki te nie są słowami, więc mają takie samo znaczenie w każdym
  języku. Pozwalają odtwarzać partię bez patrzenia na ekran, na przykład
  przy użyciu szachownicy elektronicznej, i spoglądać na ekran tylko wtedy,
  gdy pojawia się coś do przeczytania.
  </p>
  <p>
  Dźwięki to pliki <b>cue_brilliant</b>, <b>cue_good</b>,
  <b>cue_interesting</b>, <b>cue_dubious</b>, <b>cue_mistake</b>,
  <b>cue_blunder</b> i <b>cue_comment</b> (.wav) w katalogu sounds.
  Motyw dźwiękowy może zawierać własne pliki o tych samych nazwach.
  </p>
  <p><footer>(Updated: scidCommunity, December 2026)</footer></p>
  }

set helpTitle(P,Metadata) "Metadane Dublin Core"
set helpText(P,Metadata) {<h1>Metadane Dublin Core</h1>
   <p>
   Element metadanych <url "http://dublincore.org">Dublin Core</a>
   definiuje standaryzowany i szeroko stosowany sposób wymiany
   informacji o zasobach elektronicznych (metadane, czyli dane o
   danych). Dublin Core został zdefiniowany w 2003 roku w normie ISO 15836 oraz
   normie NISO Z39.85-2007.
   </p>
   <p>
   Niektóre bazy danych używane ze scidCommunity mogą zawierać dodatkowe
   informacje metadanych. Informacje takie mogą dotyczyć licencji
   bazy danych, źródła bazy danych (w przypadku gdy jest ona opublikowana w
   sieci), daty utworzenia bazy danych itd.
   </p>
   <p>
   Informacje te można przeglądać lub dołączać do bazy danych,
   wybierając opcję <term>Informacje o bazie danych</term>. Otworzy się nowe okno
   pokazujące poszczególne elementy Dublin Core i pozwalające je
   edytować.
   </p>
   <p>
   Wewnętrznie metadane są przechowywane w plikach <term>sme</term>, które mogą
   towarzyszyć bazie danych. W przypadku gdy plik <term>sme</term> nie
   istnieje, otwarcie okna dialogowego <term>Informacje o bazie danych</term>
   ustawi wartości domyślne na podstawie bieżącej bazy danych. Jest to sygnalizowane
   etykietami wyświetlanymi na <blue>niebiesko</blue>.
   </p>
   <p>
   Po wybraniu opcji <term>OK</term> scidCommunity zapisuje metadane w
   pliku <term>sme</term> do użytku w scidCommunity. Dodatkowo generowany jest

   plik <term>XML</term> zawierający dokładnie te same
   metadane, ale w formacie XML, dla łatwiejszej wymiany danych.
   </p>
   <p>
   <b>Uwaga</b>: scidCommunity nie korzysta samodzielnie z pliku XML. Używa
   wyłącznie pliku <term>sme</term> w swoich wewnętrznych procedurach.
   Jednak inne aplikacje mogą preferować strukturę XML.
   </p>

  <p><footer>(Zaktualizowano: scidCommunity, kwiecień 2026)</footer></p>
}

set helpTitle(P,Presentation) "Szachownica prezentacyjna"
set helpText(P,Presentation) {<h1>Okno szachownicy prezentacyjnej</h1>
  <p>
  To osobne okno z samą szachownicą, które śledzi pozycję na głównej szachownicy.
  Służy do pokazywania partii publiczności, podczas gdy zapis partii, okno
  silnika i baza danych pozostają na ekranie prowadzącego. Otwórz je przez
  <menu>Okna</menu> , <menu>Szachownica prezentacyjna</menu> lub
  naciśnij <b>Ctrl+Shift+W</b>.
  </p>

  <h3>Wyświetlanie dla publiczności</h3>
  <p>
  Projektor lub drugi monitor wyświetla cały <term>ekran</term>, a nie tylko
  jedno okno, dlatego należy ustawić tryb <term>rozszerzenia</term>, a nie
  klonowania obrazu. Przenieś to okno na drugi ekran, kliknij szachownicę,
  aby uaktywnić okno, a następnie naciśnij <b>F11</b>, by wyświetlić je na
  pełnym ekranie. Na projektorze będzie widoczne tylko to okno, a na ekranie
  prowadzącego pozostanie zwykłe okno scidCommunity ze wszystkimi panelami.
  W trybie klonowania oba ekrany pokazują ten sam obraz, więc nie można
  ukryć przed publicznością pozostałych elementów.
  </p>
  <p>
  Po zamknięciu okno zapamiętuje swoje położenie i rozmiar, dzięki czemu
  można je ponownie otworzyć na drugim ekranie. Jeśli ten ekran nie jest już
  podłączony, okno zostanie przeniesione z powrotem na widoczny obszar.
  Menedżery okien kafelkowych, takie jak Hyprland, samodzielnie rozmieszczają
  okna. W takim przypadku okno otworzy się w miejscu wybranym przez menedżera,
  a reguła okna może przypisać je do ekranu prezentacyjnego.
  </p>
  
  <h3>"Zamrożenie" szachownicy prezentacyjnej</h3>
  <p>
  Naciśnij <b>Ctrl+Shift+F</b>, aby zatrzymać ("zamrozić")szachownicę prezentacyjną.
  Pozostanie na niej pokazywana pozycja, nawet gdy na głównej szachownicy przeglądasz partię.
  Dzięki temu prowadzący może przeanalizować wariant lub rozwiązanie zadania bez ujawniania go publiczności.
  Naciśnij ponownie <b>Ctrl+Shift+F</b> lub kliknij komunikat na głównej szachownicy, aby
  wznowić śledzenie. Informacja o zatrzymaniu jest widoczna tylko w oknie
  prowadzącego, nigdy na szachownicy prezentacyjnej.
  </p>

  <h3>Klawisze w oknie prezentacyjnym</h3>
  <ul>
  <li><b>f</b>: Obraca tylko szachownicę prezentacyjną, dla publiczności.
    Obrócenie głównej szachownicy obraca również prezentacyjną.</li>
  <li><b>F11</b>: Włącza lub wyłącza tryb pełnoekranowy.</li>
  <li><b>Esc</b>: Wyłącza tryb pełnoekranowy.</li>
  <li><b>Ctrl+Shift+F</b>: Zatrzymuje lub wznawia śledzenie.</li>
  <li><b>Ctrl+Shift+W</b>: Zamyka okno.</li>
  </ul>
  
  <p><footer>(Updated: scidCommunity, October 2026)</footer></p>
}

####################
### CQL help screen:

set helpTitle(P,CQL) "CQL-Język zapytań szachowych"
set helpText(P,CQL) {<h1>Język zapytań szachowych (CQL)</h1>
  <p>
  Język zapytań szachowych (CQL) pozwala opisać układ bierek na szachownicy lub posunięcie
  i wyszukać partie, w których występuje. W przeciwieństwie do innych wyszukiwań, które wymagają
  wypełnienia formularza, zapytanie CQL ma postać tekstu. Wybierz <b>Szukaj , CQL...</b>, utwórz zapytanie
  z gotowych bloków lub wpisz je w polu tekstowym, a następnie naciśnij <b>Ctrl+Enter</b>
  (lub kliknij <b>Szukaj</b>). Lista partii wyświetli partie spełniające warunki zapytania.
  </p>
  
  <p>
  Przycisk <b>Bazy danych...</b> określa, w których bazach danych zostanie
  wykonane zapytanie — zobacz <a Searches AllDatabases>wybór baz danych do przeszukania</a>.
  Wyniki wyszukiwania są zapisywane w filtrze każdej bazy, w której wykonano
  zapytanie. Opcje <b>I</b>, <b>LUB</b> i <b>IGNORUJ</b> określają sposób
  połączenia wyników z filtrem danej bazy, tak samo jak w innych oknach
  wyszukiwania. Wiersz pod zapytaniem informuje o wyniku wyszukiwania
  w każdej bazie, w tym o liczbie partii, których nie udało się odczytać.
  </p>
  
  <h3>Tworzenie zapytania z gotowych bloków</h3>
  <p>
  Nie musisz znać języka CQL, aby z niego korzystać. Nad polem zapytania
  znajdują się karty z gotowymi blokami, przeniesionymi ze Scid vs. PC:
  <b>Mates & tactics</b>, <b>Pawns</b>, <b>Pawn structures</b>,
  <b>Pieces</b>, <b>Endings & material</b> oraz <b>Game</b>.
  Zaznacz opcję <b>Smothered mate</b>, <b>Knight fork</b>,
  <b>Isolated pawn on file</b>, <b>Maroczy bind</b>, <b>Rook v pawns</b> lub
  <b>Material up by</b>, a zapytanie zostanie automatycznie wpisane w pole.
  Jeśli blok ma dodatkowe opcje, sąsiednie pole wyboru pozwala określić linię, rząd,
  bierkę, materiał lub ranking, którego dotyczy. Na przykład zaznaczenie opcji <b>Promotion</b>
  wpisuje zapytanie <term>cql() flipcolor { {move promote [QRBN]} }</term>, a poniżej bloków pojawia się
  tekst „Searching for: Promotion (Both colours)”. Liczba obok nazwy karty informuje,
  ile bloków na niej zaznaczono.
  </p>
  <p>
  Opcja <b>Both colours</b>, zaznaczona domyślnie po otwarciu okna, obejmuje bloki poleceniem
  <b>flipcolor</b>. Dzięki temu wyszukiwanie uwzględnia ten sam układ bierek po obróceniu
  szachownicy i zamianie  kolorów. W rezultacie <b>Back rank mate</b> znajduje mat na ostatniej
  linii zadany zarówno przez Czarne, jak i przez Białe. Odznacz tę opcję, aby wyszukiwać tylko wariant
  dla Białych. Opcja <b>Moves</b> z zakresem w dwóch sąsiednich polach ogranicza wyszukiwanie do podanych numerów
  posunięć i nie wymaga zaznaczania żadnego bloku. Jeśli jedno pole
  pozostawisz puste, zostanie przyjęty początek lub koniec partii.
  </p>
  <p>
  Zaznaczenie bloku zastępuje zawartość pola, ponieważ nie można połączyć wpisanego
  samodzielnie zapytania z zapytaniem tworzonym przez bloki. Informuje o tym
  tekst pod blokami. Naciśnięcie <b>Ctrl+Z</b> w polu przywraca poprzednie zapytanie.
  Samodzielne wpisanie tekstu w polu  zmienia ten komunikat na „Own CQL query”.
  Zaznaczenie kolejnego bloku zastąpi wpisane zapytanie. Opcja <b>Clear all</b> odznacza
  wszystkie bloki i usuwa zakres posunięć, ale pozostawia wpisane zapytanie. Opcja
  <b>Defaults</b> czyści bloki i pole zapytania oraz przywraca wszystkie ustawienia początkowe.
  Po ponownym otwarciu okno wygląda tak samo. Nazwy bloków pozostają angielskie
  we wszystkich wersjach językowych.
  </p>
  
  <h3>Budowa zapytania</h3>
  <p>
  Zapytanie składa się ze słowa <b>cql</b>, specyfikacji ujętej w nawiasy
  oraz jednego lub kilku filtrów. Specyfikacja zawiera opcje wyszukiwania,
  na przykład numery partii, które mają być przeszukane, ale może też być
  pusta. Filtry określają wymagany układ bierek na szachownicy. Partia zostaje uznana za pasującą,
  jeśli przynajmniej jedna jej pozycja spełnia jednocześnie wszystkie te warunki.
  </p>
  <ul>
  <li><term>cql() qh4</term> — czarny hetman na polu h4. Litery figur
  to wielkie litery <b>KQRBNP</b> dla Białych i te same litery małe
  dla Czarnych.</li>
  <li><term>cql(:gamenumber 1 2) qh4</term> — ten sam układ, ale
  wyszukiwanie ograniczone do partii nr 1 i 2.</li>
  </ul>
  
  <h3>Figury i pola</h3>
  <p>
  Litera figury, po której następuje nazwa pola, oznacza tę figurę na tym
  polu. Zestaw liter w nawiasach kwadratowych oznacza dowolną z wymienionych
  figur. <b>.</b> oznacza dowolną figurę, a <b>_</b> — puste pole.
  </p>
  <ul>
  <li><term>cql() [N]f3</term> — biały skoczek na polu f3.</li>
  <li><term>cql() [B]b5</term> — biały goniec na polu b5.</li>
  <li><term>cql() [RQ]a1</term> — biała wieża lub hetman na polu a1.</li>
  </ul>
  
  <h3>Szach, mat i strona na posunięciu</h3>
  <ul>
  <li><term>cql() :check</term> — strona na posunięciu jest szachowana.</li>
  <li><term>cql() :mate</term> — strona na posunięciu jest zamatowana.</li>
  <li><term>cql() :wtm :check</term> — Białe są na posunięciu i mają szacha.</li>
  </ul>
  <p>
  <b>:btm</b> oznacza, że na posunięciu są Czarne, <b>:stalemate</b> oznacza
  pat, a <b>:initial</b> — pozycję początkową.
  </p>
  
  <h3>Posunięcia</h3>
  <p>
  <b>move</b> wyszukuje posunięcie, a <b>from</b> i <b>to</b> określają
  figurę, pole lub oba te elementy. Dodatkowe parametry zawężają
  wyszukiwanie: <b>:promote</b> określa figurę, na którą następuje
  promocja, a <b>enpassant</b> ogranicza wyniki do bić w przelocie.
  </p>
  <ul>
  <li><term>cql() move from Ng1 to f3</term> — skoczek poruszający się
  z g1 na f3.</li>
  <li><term>cql() move from d1 to h5</term> — hetman poruszający się z d1 na h5.</li>
  <li><term>cql() move :promote R</term> — pion promujący na wieżę.</li>
  <li><term>cql() move enpassant</term> — bicie w przelocie.</li>
  </ul>
  
  <h3>Łączenie i negowanie filtrów</h3>
  <p>
  Filtry zapisane jeden po drugim muszą być spełnione jednocześnie w tej samej pozycji. Nawiasy klamrowe
  grupują filtry. <b>:not</b> odwraca warunek następującego po nim filtra.
  </p>
  <ul>
  <li><term>cql() { qh4 :check }</term> — czarny hetman na h4, a strona
  na posunięciu jest szachowana.</li>
  <li><term>cql() { [N]f3 :not [B]b5 }</term> — biały skoczek na f3
  i brak białego gońca na b5.</li>
  </ul>
  
  <h3>Porównywanie pozycji</h3>
  <p>
  <b>relation</b> porównuje pozycję z inną pozycją z tej samej partii.
  Część ujęta w nawiasy określa wzajemną kolejność tych pozycji:
  <b>(ancestor)</b> wymaga, aby druga pozycja występowała później w partii,
  <b>(descendant)</b> — aby występowała wcześniej, a <b>(tomove match)</b>
  — aby w obu pozycjach na posunięciu była ta sama strona.
  </p>
  <ul>
  <li><term>cql() relation qh4 (ancestor)</term> — czarny hetman na h4
  w pozycji, po której następuje inna pozycja.</li>
  <li><term>cql() relation [q]h4 (tomove match)</term> — w obu pozycjach
  na posunięciu jest ta sama strona.</li>
  </ul>
  
  <h3>Komentarze, nagłówki i numery posunięć</h3>
  <ul>
  <li><term>cql() hascomment "Ruy Lopez note"</term> — partia zawierająca
  taki tekst w jednym z komentarzy.</li>
  <li><term>cql() event "Ruy Lopez"</term> — znacznik Event.</li>
  <li><term>cql() player "Gamma"</term> — nazwisko gracza, niezależnie od koloru.</li>
  <li><term>cql() :movenumber 6 10</term> — pozycja między 6. a 10.
  posunięciem.</li>
  </ul>
  <p>
  <b>site</b>, <b>result</b> i <b>year</b> przyjmują taki sam tekst
  w cudzysłowie lub zakres wartości. Nie ma filtra wyszukującego symbole
  NAG (<b>$1</b>, <b>!?</b> itp.). Zamiast tego <b>hascomment</b>
  wyszukuje tekst komentarza.
  </p>
  
  <h3>Liczenie figur i ataków</h3>
  <ul>
  <li><term>cql() countsquares 2 2 [N]</term> — dokładnie dwa białe skoczki
  na szachownicy.</li>
  <li><term>cql() :attack (d1 d4)</term> — figura na d1 atakuje figurę
  na d4.</li>
  </ul>
  
  <h3>Typowe komunikaty o błędach</h3>
  <p>
  Jeśli silnik odrzuci zapytanie, w oknie CQL wyświetli się jego własny
  komunikat o błędzie, a filtr pozostanie bez zmian. Najczęstsze błędy to:
  </p>
  <ul>
  <li><i>"Expected 'cql' word to start :cql specification but got: "</i> —
  zapytanie musi zaczynać się od słowa <b>cql</b>.</li>
  <li><i>"Expected left paren following the 'cql' keyword"</i> —
  specyfikację należy ująć w nawiasy, nawet jeśli jest pusta.</li>
  <li><i>"Expected one or more filters following CQL specification, got
  none"</i> — po specyfikacji musi występować co najmniej jeden filtr.</li>
  <li><i>"Lexer: Unknown or not understood sequence of characters: ..."</i> —
  podane znaki nie należą do języka CQL. Symbole figur szachowych, strzałki
  i znak <b>~</b> nie są obsługiwane. Figury zapisuje się literami
  <b>KQRBNPkrqbnp</b>.</li>
  <li><i>"The 'any' keyword has been replaced by the '.' character since
  version 5.2. Use '_' instead of '.' to denote an empty square"</i> —
  użyj <b>.</b>, aby oznaczyć dowolną figurę, a <b>_</b>, aby oznaczyć puste pole.</li>
  </ul>
  
  <p><footer>(Updated: scidCommunity, November 2026)</footer></p>
}