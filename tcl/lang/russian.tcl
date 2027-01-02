### russian.tcl:
#  Russian language support for Scid.
#  Contributed by Alex Sedykh.
#  Contributed by Sergey Nikolaevich Koyankin (koyankin(at)yandex.ru).
#  Contributed by Stepan Kashuba (ihaterabbids(at)gmail.com).
#  Untranslated messages are marked with a "***" comment.
#  Untranslated help page sections are in <NEW>...</NEW> tags.

proc setLanguage_R {} {

# File menu:
menuText R File "Файл" 0
menuText R FileNew "Новый..." 0 {Создать новую базу данных Scid}
menuText R FileOpen "Открыть..." 0 {Открыть базу данных Scid}
menuText R FileClose "Закрыть" 0 {Закрыть активную базу данных Scid}
menuText R FileFinder "Поиск" 0 {Открыть окно поиска файла}
menuText R FileBookmarks "Закладки" 2 {Меню закладок (комбинация: Ctrl+B)}
menuText R FileBookmarksAdd "Добавить закладку" 0 \
  {Отметить партию или позицию в текущей базе данных}
menuText R FileBookmarksFile "Архивировать закладку" 0 \
  {Архивировать закладку для текущей партии или позиции}
menuText R FileBookmarksEdit "Редактировать закладки..." 0 \
  {Редактировать меню закладок}
menuText R FileBookmarksList "Показать папки как простой список" 0 \
  {Показать папки закладок, как обычный список, а не подменю}
menuText R FileBookmarksSub "Показать папки как подменю" 1 \
  {Показать папки закладок как подменю, а не простой список}
menuText R FileMaint "Обслуживание" 2 {Инструменты обслуживания базы данных Scid}
menuText R FileMaintWin "Окно обслуживания" 0 \
  {Открыть/закрыть окно обслуживания базы данных Scid}
menuText R FileMaintCompact "Сжать базу данных..." 0 \
  {Сжать файлы базы данных, выкинуть удалённые партии и неиспользуемые имена}
menuText R FileMaintClass "ECO-классификация партии..." 0 \
  {Пересчитать коды ECO для всех партий}
menuText R FileMaintSort "Сортировать базу данных..." 2 \
  {Сортировать все партии в базе данных}
menuText R FileMaintDelete "Удалить партии-двойники..." 0 \
  {Найти партии-двойники и пометить их для удаления}
menuText R FileMaintTwin "Окно проверки двойников" 14 \
  {Открыть/обновить окно проверки двойников}
menuText R FileMaintName "Правописание имён" 0 {Редактирование имён и инструменты правописания}
menuText R FileMaintNameEditor "Редактор имён" 0 \
  {Открыть/закрыть окно редактора имён}
menuText R FileMaintNamePlayer "Проверка имён игроков..." 9 \
  {Проверка имён игроков с помощью файла правописания}
menuText R FileMaintNameEvent "Проверка названий турниров..." 18 \
  {Проверка названий турниров с помощью файла правописания}
menuText R FileMaintNameSite "Проверка названий мест..." 18 \
  {Проверка названий мест с помощью файла правописания}
menuText R FileMaintNameRound "Проверка названий раундов..." 20 \
  {Проверка названий раундов с помощью файла правописания}
menuText R FileReadOnly "Только для чтения..." 0 \
  {Трактовать текущую базу данных как "только для чтения", предотвращая изменения}
menuText R FileSwitch "Переключить базу данных" 6 \
  {Переключить на другую открытую базу данных}
menuText R FileOpenLichessTournament "Открытый турнир по шахматам" 0 {Добавим и проведем прямую трансляцию игры турнира Lichess.}
menuText R FileImportLichess "Импортировать мой Lichess" 0 {Импортируйте игры из своей учетной записи Lichess.}
menuText R FileImportChessCom "Импортировать мой сайт Chess.com" 0 {Импортируйте участников из своей учетной записи на Chess.com.}
menuText R FileExit "Выход" 0 {Выход из Scid}
menuText R FileMaintFixBase "Исправить повреждённую базу" 0 {Попытаться исправить повреждённую базу}

# Edit menu:
menuText R Edit "Правка" 0
menuText R EditAdd "Добавить вариант" 0 {Добавить вариант к этому ходу партии}
menuText R EditDelete "Удалить вариант" 0 {Удалить вариант для этого хода}
menuText R EditFirst "Сделать вариант первым" 0 \
  {Продвинуть вариант на первое место в списке}
menuText R EditMain "Заменить главный план вариантом" 0 \
  {Сделать вариант основным планом партии}
menuText R EditStrip "Убрать" 1 {Убрать комментарии или варианты из партии}
menuText R EditUndo "Отменить" 0 {Отменить изменения в последней партии}
menuText R EditRedo "Вернуть" 0 {Вернуть изменения в последней партии}
menuText R EditStripComments "Комментарии" 0 \
  {Убрать все комментарии и аннотации из этой партии}
menuText R EditStripCommentsNotAnnos "Комментарии, без аннотаций" 0 \
  {Убрать комментарии, но сохранить аннотации (NAG) в этой партии}
menuText R EditStripVars "Варианты" 0 {Убрать все варианты из этой партии}
menuText R EditStripAll "Комментарии и вариации" 0 \
  {Удалить все комментарии, аннотации и варианты из этой игры.}
menuText R EditStripBegin "Двигаться от начала" 1 \
  {Вырезает ходы от начала партии}
menuText R EditStripEnd "Двигаться к концу" 0 \
  {Вырезает ходы к концу партии}
menuText R EditReset "Очистить " 0 \
  {Полностью очистить буферную базу}
menuText R EditCopy "Скопировать эту партию в буферную базу" 1 \
  {Скопировать эту партию в буферную базу}
menuText R EditPaste "Вставить последнюю партию из буферной базы" 0 \
  {Вставить активную партию из буферной базы здесь}
menuText R EditPastePGN "Вставить текст из буфера обмена как PGN партию..." 18 \
  {Интерпетировать текст в буфере обмена как партию в PGN нотации и вставить сюда}
menuText R EditNullMove "Нулевой ход" 0 {Вставить нулевой ход (пропустить ход)}
menuText R EditSetup "Установить начальную позицию..." 2 \
  {Установить стартовую позицию для этой партии}
menuText R EditCopyBoard "Копировать позицию" 4 \
  {Копировать текущую позицию в нотации FEN в выбранный текст (буфер обмена)}
menuText R EditPasteBoard "Вставить начальную позицию" 3 \
  {Вставить начальную позицию из текущего выбранного текста (буфера обмена)}
menuText R ConfigureScid "Настройки..." 0 {Настроить все опции SCID}

# Game menu:
menuText R Game "Партия" 0
menuText R GameNew "Новая партия" 0 \
  {Установить партию в начальное положение, отбросив все изменения}
menuText R GameFirst "Загрузить первую партию" 0 {Загрузить первую фильтрованную партию}
menuText R GamePrev "Загрузить предыдущую партию" 1 {Загрузить предыдущую фильтрованную партию}
menuText R GameReload "Перезагрузить текущую партию" 1 \
  {Перезагрузить эту партию, сбросив все сделанные изменения}
menuText R GameNext "Загрузить следующую партию" 2 {Загрузить следующую фильтрованную партию}
menuText R GameLast "Загрузить последнюю партию" 3 {Загрузить последнюю фильтрованную партию}
menuText R GameRandom "Загрузить случайную партию" 4 {Загрузить случайную фильтрованную партию}
menuText R GameNumber "Загрузить партию номер..." 6 \
  {Загрузить партию, введя её номер}
menuText R GameReplace "Сохранить: заменить партию..." 0 \
  {Сохранить эту партию, заменив старую версию}
menuText R GameAdd "Сохранить: добавить новую партию..." 2 \
  {Сохранить эту партию в базу данных, как новую}
menuText R GameDelete "Удалить игру" 0 {Переключить флаг удаления текущей игры}
menuText R GameDeepest "Определить дебют" 0 \
  {Найти самую позднюю позицию партии, имеющуюся в книге ECO}
menuText R GameGotoMove "Перейти к ходу номер..." 5 \
  {Перейти к определённому ходу текущей партии}
menuText R GameNovelty "Найти новинку..." 2 \
  {Найти первый ход в этой партии, который раньше не применялся}
menuText R PlayTournament "Играть в турнир..." 0 \
    {Сыграть турнир по двигателям}

# Search Menu:
menuText R Search "Поиск" 1
menuText R SearchQuickFind "Быстрый поиск..." 0 {Команды поиска, окна, базы данных, проемы, механизмы, настройки и помощь}
menuText R SearchReset "Сбросить фильтр" 0 {Сбросить фильтр, теперь все партии включены}
menuText R SearchResetAll "Сбросить фильтры во всех открытых базах данных" 0 {Включить каждую игру в фильтр каждой открытой базы данных.}
menuText R SearchNegate "Инвертировать фильтр" 0 {Обратить фильтр, включить только исключённые партии}
menuText R SearchCurrent "Текущая позиция..." 0 {Поиск текущей позиции}
menuText R SearchHeader "Заголовок..." 0 {Поиск по заголовку (игрок, турнир, и т. д.)}
menuText R SearchMaterial "Материал/позиция..." 0 {Поиск по материалу или образцам позиции}
menuText R SearchMoves "Движется..." 0 {Поиск последовательности ходов в основной линии}
menuText R SearchCQL "CQL..." 0 {Поиск с помощью запроса Chess Query Language}
menuText R SearchComments "Поиск комментариев..." 0 {Поиск комментариев к играм в текущем фильтре}
menuText R SearchUsing "Использовать файл поиска..." 0 {Поиск с использованием файла с установками поиска}

# Windows menu:
menuText R Windows "Окна" 0
menuText R WindowsComment "Редактор комментариев" 0 {Открыть/закрыть редактор комментариев}
menuText R WindowsGList "Список партий" 0 {Открыть/закрыть окно списка партий}
menuText R WindowsPGN "Окно PGN" 0 \
  {Открыть/закрыть окно PGN (нотации партии)}
menuText R WindowsPList "Поиск игрока" 2 {Открыть/закрыть окно поиска игрока}
menuText R WindowsTmt "Поиск турнира" 0 {Открыть/закрыть окно поиска турниров}
menuText R WindowsSwitcher "Выбор базы данных" 1 \
  {Открыть/закрыть окно переключателя баз данных}
menuText R WindowsMaint "Окно обслуживания" 1 \
  {Открыть/закрыть окно обслуживания}
menuText R WindowsECO "Просмотрщик ECO" 4 {Открыть/закрыть окно просмотра ECO}
menuText R WindowsStats "Окно статистики" 2 \
  {Открыть/закрыть окно фильтрованной статистики}
menuText R WindowsTree "Окно дерева" 10 {Открыть/закрыть окно дерева}
menuText R WindowsBook "Окно книги" 0 {Открыть/закрыть окно книги}
menuText R WindowsCorrChess "Окно переписки" 0 {Открыть/закрыть окно переписки}
menuText R WindowsGraph "График анализа" 0 {Откройте окно графики со временем ходов и дополнительных возможностей.}
menuText R WindowsWebInterface "Веб-интерфейс" 0 {Запустите веб-интерфейс и откройте его в веб-браузере (он обслуживает папку ваших баз и недавно использованные базы данных)}
menuText R WindowsWebStop "Остановить веб-интерфейс" 1 {Остановить веб-интерфейс}
menuText R WindowsPresentationBoard "Презентационная доска" 0 {Открыть/закрыть окно только для доски, которое следует за основной платой, для проектора или второго экрана.}
menuText R WindowsPresentationFreeze "Доска для заморозки презентаций" 0 {Остановите/возобновите доску презентации, чтобы можно было перемещаться по игре так, чтобы зрители ее не видели.}
translate R PresentationFrozen {Заморожено — доска презентаций не отслеживается.}

menuText R WindowsEPD "Окно ЭПД..." 0 {Откройте окно редактора EPD (файла позиции).}

# EPD window:
translate R EpdPasteAnal {Вставить анализ}
translate R EpdSortOpcodes {Сортировка кодов операций}
translate R EpdAddPosition {Добавить позицию}
translate R EpdFindPos {Найти позицию в игре}
translate R EpdAnalPosition {Анализ позиций...}
translate R EpdStripOpcodes {Удалить коды операций...}
translate R EpdAnnotateTime {Секунды на позицию}
translate R EpdCountBestMoves {Подсчитайте лучшие ходы}
translate R EpdSaveLog {Сохранить результаты в файл}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate R EpdAnalysisTitle {ЭПД-анализ}
translate R EpdAnalysisRunning {Другой анализ EPD уже запущен.}
translate R EpdAnalysisMinTime {Время анализа должно составлять не менее 1 секунды.}
translate R EpdAnalysisStartFailed {Не удалось запустить механизм анализа: %s}
translate R EpdAnalysisError {Ошибка анализа EPD: %s}
translate R EpdAnalysisStopped {Анализ остановился.}
translate R EpdAnalysisStopping {Остановка...}
translate R EpdEngineNotStarted {движок не запустил поиск}
translate R EpdEngineNoResult {двигатель не дал результата}
translate R EpdSearchAlreadyRunning {поиск уже запущен}
translate R EpdNoEngineConfigured {ни один двигатель не настроен}
translate R EpdOnlyUci {Поддерживаются только двигатели UCI.}
translate R EpdEngineDisconnected {двигатель отключился}
translate R EpdEngineNoAnswer {двигатель не ответил}
translate R EpdDontSave {Не сохранять}
translate R EpdReadOnly {только для чтения}
translate R EpdAltered {измененный}
translate R EpdNoMoves {никаких движений}
translate R positions {позиции}
translate R EpdDeleteRow {Удалить строку}
translate R EpdCloseWarning {Этот файл EPD был изменен.\nХотите сохранить его?}
translate R EpdDeletePosition {Удалить позицию}
translate R EpdCopyRecord {Копировать запись}
translate R EpdPasteRecord {Вставить запись}

# Tools menu:
menuText R Tools "Инструменты" 2
menuText R ToolsConfigureEngines "Настройка движков" 10 {Управление конфигурацией двигателей}
menuText R ToolsEngineWindow "Окно двигателя..." 0 {Откройте окно шахматного движка}
menuText R ToolsCross "Турнирная таблица" 0 {Показать турнирную таблицу для этой партии}
menuText R ToolsFilterGraph "Диаграмма фильтра" 0 {Открыть/закрыть окно фильтрованной диаграммы}
menuText R ToolsAbsFilterGraph "Диаграмма фильтра абсолютных значений" 7 {Открыть/закрыть окно диаграммы фильтра абсолютных значений}
menuText R ToolsOpReport "Дебютный отчёт" 0 {Генерировать дебютный отчёт для текущей позиции}
menuText R ToolsOpenBaseAsTree "Открыть базу в виде дерева" 0 {Открывает базу и использует её в древовидном окне}
menuText R ToolsOpenRecentBaseAsTree "Открыть последнюю базу как дерево" 0   {Открывает последнюю базу и использует её в древовидном окне}
menuText R ToolsTracker "Положение фигуры"  4 {Открыть окно положения фигуры}
menuText R ToolsTraining "Обучение"  0 {Обучающие инструменты (тактика, дебюты, ...)}
menuText R ToolsPlayVsEngine "Игра против движка"  0 {Сыграйте в игру против шахматного движка}
menuText R ToolsTrainOpenings "Дебюты"  0 {Тренировки с репертуаром}
menuText R ToolsTrainTactics "Тактика"  0 {Решать тактические задачи}
menuText R ToolsTrainFindBestMove "Поиск лучшего хода"  0 {Искать лучший ход}
menuText R ToolsTrainFics "Играть на FICS"  0 {Игра на сервере freechess.org}
menuText R ToolsEngineTournament "Турнир движков"  0 {Начать турнир между шахматными движками}
menuText R ToolsTimeAnalysis "Временной анализ" 0 {Показать график времени для текущей игры}
menuText R ToolsBookTuning "Настройка книги" 0 {Настройка книги}
menuText R ToolsCtgConvert "Конвертировать CTG в OBR..." 0 {Преобразование книги ChessBase CTG в книгу OpenBook Rich (.obr)}
menuText R ToolsOpeningBuilder "Открытие Строителя..." 0 {Добавьте в открытую игру, с позиции на доске, репертуарные линии для изучения.}
menuText R ToolsRapidAnnotate "Аннотация к графику оценок" 0 {Записать оценки и аннотации графика оценки движка в текущую игру (Ctrl+Shift+A).}
menuText R ToolsDownloadTWIC "Загрузить партии TWIC" 0 {Загрузить последние партии The Week In Chess (TWIC)}
menuText R ToolsConnectHardware "Подключение к оборудованию" 0 {Подключение к внешнему оборудованию}

menuText R ToolsPInfo "Информация об игроке"  1 \
  {Открыть/обновить окно информации об игроке}
menuText R ToolsPlayerReport "Отчёт об игроке..." 3 \
  {Generate a player report}
menuText R ToolsRating "Диаграмма рейтинга" 1 \
  {Диаграмма истории рейтинга для игроков текущей партии}
menuText R ToolsExpCurrent "Экспорт текущей партии" 0 \
  {Записать текущую партию в текстовый файл}
menuText R ToolsExpCurrentPGN "Экспорт партии в файл PGN..." 0 \
  {Записать текущую партию в файл PGN}
menuText R ToolsExpCurrentHTML "Экспорт партии в файл HTML..." 0 \
  {Записать текущую партию в файл HTML}
menuText R ToolsExpCurrentHTMLJS "Экспорт партии в HTML и JavaScript файл..." 0 {Записать текущую партию HTML и JavaScript файл}
menuText R ToolsExpCurrentRTF "Экспортировать игру в файл RTF..." 15 \
  {Записать текущую игру в файл RTF, сохраняя формат комментариев.}
menuText R ToolsExpFilter "Экспорт всех фильтрованных партий" 11 \
  {Записать все фильтрованные партии в текстовый файл}
menuText R ToolsExpFilterPGN "Экспорт фильтрованных партий в файл PGN..." 0 \
  {Записать все фильтрованные партии в файл PGN}
menuText R ToolsExpFilterHTML "Экспорт фильтрованных партий в файл HTML..." 0 \
  {Записать все фильтрованные партии в файл HTML}
menuText R ToolsExpFilterHTMLJS "Экспорт фильтрованных партий в HTML и JavaScript файл..." 17 {Записывает все фильтрованные партии в HTML и JavaScript файл}
menuText R ToolsExpFilterRTF "Экспортировать фильтр в файл RTF..." 17 \
  {Запишите все отфильтрованные игры в файл RTF, сохраняя формат комментариев.}
menuText R ToolsExpFilterCB "Экспортировать фильтр в ChessBase..." 17 \
  {Запишите все отфильтрованные игры в новую базу данных ChessBase.}
menuText R ToolsImportOne "Импорт одной партии PGN..." 0 \
  {Импорт партии из текстового файла PGN}
menuText R ToolsImportFile "Импорт файла партий PGN..." 9 {Импорт партий из файла PGN}
menuText R ToolsImportExportFolder "Импортировать/экспортировать папку баз данных..." 0 \
  {Превратите каждый файл PGN и ChessBase в папке в базу данных Scid или каждую базу данных Scid в базу данных ChessBase.}
menuText R DbImportLumbra "Импорт Lumbra Gigabase" 7 {Импортируйте Gigabase Lumbra в новую или открытую базу данных, пропуская уже имеющиеся игры.}
menuText R DbImportAjedrezCorr "Импорт корреспонденции Ахедреса" 8 {Загрузите игры по переписке Ajedrez Data в новую или открытую базу данных, пропуская уже имеющиеся игры.}
menuText R DbImportAjedrezOTB "Импортировать Ахедрес OTB" 16 {Загрузите дополнительные игры Ajedrez Data в новую или открытую базу данных, пропуская уже имеющиеся игры.}
menuText R DbImportMillionBase "Импортировать миллионную базу" 7 {Загрузите MillionBase 3.45 в новую или открытую базу данных, пропуская уже имеющиеся игры.}
menuText R ToolsDownloadManager "Менеджер загрузок..." 0 {Механизмы загрузки, облачные движки, базы данных и исследования}
menuText R FileImportRTF "Импортировать игру в формате RTF..." 0 \
  {Импортируйте игру из файла RTF, созданного scidCommunity.}
menuText R ToolsStartEngine1 "Запустить движок 1" 0  {Запускает движок 1}
menuText R ToolsStartEngine2 "Запустить движок 2" 0  {Запускает движок 2}
menuText R ToolsCaptureBoard "Фиксировать текущую позицию..." 0  {Сохранить текущую позицию как изображение.}

# Play menu
menuText R Play "Играть" 1
menuText R LichessPuzzles "Lichess Шахматные задачи" 0 {Решайте головоломки Lichess в интерактивном режиме}
menuText R Woodpecker "Метод дятла" 0 {Тренируйте тактику циклами: один и тот же набор, каждый раз быстрее}

# --- Correspondence Chess
menuText R CCResign "Сдаться" 0 {Сдаться (не через электронную почту)}
menuText R CCClaimDraw "Требовать ничью" 0 {Послать ход и потребовать ничью (не через электронную почту)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText R Options "Настройки" 0
menuText R OptionsBoardGraphics "Поле..." 0 {Выбор текстур для полей}
translate R OptionsBGW {Выбор текстур для полей}
translate R OptionsBoardGraphicsText {Выбор графических файлов для белых и чёрных полей:}
menuText R OptionsBoardNames "Имя моего игрока..." 0 {Редактировать имя моего игрока}
menuText R OptionsExport "Экспорт" 0 {Изменить установки экспорта}
menuText R OptionsExportPGNText "Текст файла PGN" 0
menuText R OptionsExportHTMLText "Текст HTML-файла" 0
menuText R OptionsFonts "Шрифты" 0 {Изменить шрифты}
menuText R OptionsFontsRegular "Обычные" 0 {Изменить обычные шрифты}
menuText R OptionsFontsMenu "Меню" 0 {Изменить шрифты меню}
menuText R OptionsFontsSmall "Малые" 1 {Изменить малые шрифты}
menuText R OptionsFontsTiny "Крошечные" 0 {Изменить крошечные шрифты}
menuText R OptionsFontsFixed "Моноширинные" 0 {Изменить моноширинные шрифты}
menuText R OptionsGInfo "Информация о партии" 0 {Настройки информации о партии}
menuText R OptionsLanguage "Язык" 0 {Меню выбора языка}
menuText R OptionsMovesTranslatePieces "Перевод фигур" 0 {Перевести первый символ фигуры}
menuText R OptionsMovesHighlightLastMove "Подсветить последний ход" 0 {Подсветить последний ход}
menuText R OptionsMovesHighlightLastMoveDisplay "Показать Поле" 0 {Показать  последние подсвеченные ходы}
menuText R OptionsMovesHighlightLastMoveWidth "Толщина" 0 {Толщина линии}
menuText R OptionsMovesHighlightLastMoveColor "Цвет" 0 {Цвет линии}
menuText R OptionsMovesHighlightLastMoveArrow "Показать стрелку" 0 {Включить стрелки с подсветкой}
menuText R OptionsMovesHighlightLastMoveNag "Показать символы аннотаций" 0
menuText R OptionsMovesHighlightLastMoveEval "Показать символы оценки" 0
menuText R OptionsMoves "Ходы" 0 {Установки для ходов}
menuText R OptionsGamelist "Список игр" 0 {Параметры списка игр}
menuText R OptionsMovesAnimate "Время анимации" 1 \
  {Установить количество времени, используемое для анимации ходов}
menuText R OptionsMovesDelay "Временная задержка автоигры..." 0 \
  {Установить время задержки для режима автоигры}
menuText R OptionsMovesCoord "Координаты ходов" 1 \
  {Принять стиль записи ходов с координатами ("g1f3")}
menuText R OptionsMovesSuggest "Показать рекомендуемые ходы" 0 \
  {Включить/выключить советуемые ходы}
menuText R OptionsShowVarPopup "Показать окно вариантов" 0 {Включает/выключает отображение окна вариантов}
menuText R OptionsRepetitionAlert "Оповещения о повторении" 0 {Как объявить повторную позицию}
menuText R OptionsRepetitionOff "Выключенный" 0 {Не объявляйте повторы}
menuText R OptionsRepetitionBanner "Баннер" 0 {Покажите неблокирующий баннер, который исчезает сам по себе.}
menuText R OptionsRepetitionDialog "Всплывающее диалоговое окно" 0 {Показать модальный диалог, который необходимо закрыть}
translate R RepetitionTwice {2-кратное повторение}
translate R RepetitionThreefold {Жеребьевка – 3-кратное повторение}
menuText R OptionsMovesSpace "Добавлять пробелы после номера хода" 0 {Добавлять пробелы после номера хода}
menuText R OptionsMovesEngineMoveNumbers "Перемещение чисел в окне Engine" 0 {Показывать номера ходов в строках окна движка.}
menuText R OptionsMovesLichess "Формат Lichess/ChessBase для аннотаций" 0 {Используйте форму Lichess/ChessBase для квадратных маркеров и стрел.}
menuText R OptionsMovesKey "Клавиатурное завершение" 0 \
  {Включить/выключить автозавершение клавиатурных ходов}
menuText R OptionsMovesShowVarArrows "Показывать стрелки в вариантах" 0 {Включить/выключить отображение стрелок ходов в вариантах}
menuText R OptionsMovesShowEngineVariationArrows "Показывать направление для вариантов двигателя" 0 {Стрелки включения/выключения, показывающие линии изменения двигателя в режиме multiPV}
menuText R OptionsMovesGlossOfDanger "Подсветка угроз" 0 {Вкл./выкл. подсветку угроз}
translate R OptionsGlistWheelRows {Рядов на выемку колеса}
translate R OptionsMovesTreeDepth {Глубина перемещения окна дерева по умолчанию}
translate R OptionsMovesEnginePvLength {Длина дисплея PV двигателя}
translate R OptionsMovesEngineHistory {Показать историю поиска в системе}
menuText R OptionsNumbers "Числовой формат" 0 {Выбрать числовой формат}
menuText R OptionsTheme "Темы" 0 {Смена внешнего вида интерфейса}
menuText R OptionsWindows "Окна" 0 {Установки окон}
menuText R OptionsSounds "Звуки" 2 {Настройки звука оповещения о ходе}
menuText R OptionsResources "Ресурсы..." 0 {Выбрать ресурсные каталоги и файлы}
menuText R OptionsWindowsDock "Закрепить окна" 0 {Закрепить окна}
menuText R OptionsQuickFindBar "Показать панель быстрого поиска" 5 {Показать или скрыть панель быстрого поиска в верхней части главного окна.}
menuText R OptionsWindowsSaveLayout "Сохранить расположение" 0 {Сохранить расположение}
menuText R OptionsWindowsRestoreLayout "Восстановить расположение" 0 {Восстановить расположение}
menuText R OptionsResetGeometry "Сбросить геометрию окна" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText R OptionsLayoutDefault "1 (по умолчанию)" 0
menuText R OptionsWindowsShowGameInfo "Показать информацию о партии" 0 {Показать информацию о партии}
menuText R OptionsWindowsAutoLoadLayout "Автозагрузка первого расположения" 0 {Автозагрузка первого расположения на старте}
menuText R OptionsECO "Загрузить файл ECO" 2 {Загрузить файл классификации ECO}
menuText R OptionsSpell "Загрузить файл проверки правописания" 4 {Загрузить в Scid файл проверки правописания}
menuText R OptionsTable "Директория таблиц" 15 \
  {Выбрать файл таблицы; все таблицы в этой директории будут использованы}
menuText R OptionsRecent "Недавно используемые файлы..." 2 \
  {Изменить количество недавно используемых файлов в меню "Файл"}
menuText R OptionsBooksDir "Директория книг" 0 {Установить директорию книг дебютов}
menuText R OptionsTacticsBasesDir "Директория баз" 0 {Установить директорию баз тактик (тренировок)}
menuText R OptionsPhotosDir "Директория фото" 0 {Установить директорию фото}
menuText R OptionsThemeDir "Файл/ы тем:"  0 { Загрузить файл темы интерфейса }
translate R OptionsThemeOmarchy {Следуйте теме Омархии}
menuText R OptionsSave "Сохранить установки" 0 "Сохранить все установки в файл $::optionsFile"
menuText R OptionsAutoSave "Автосохранение установок при выходе" 0 \
  {Автосохранение всех установок при выходе из программы}

# Help menu:
menuText R Help "Помощь" 2
menuText R HelpContents "Содержание" 0 {Показать страницу контекстной помощи}
menuText R HelpIndex "Указатель" 0 {Показать содержание помощи}
menuText R HelpGuide "Быстрая справка" 0 {Показать страницу быстрой справки}
menuText R HelpHints "Советы" 1 {Показать страницу советов}
menuText R HelpContact "Контактная информация" 0 {Показать контактную информацию}
menuText R HelpTip "Подсказка дня" 0 {Показать полезную подсказку}
menuText R HelpStartup "Окно запуска" 2 {Показать окно запуска}
menuText R HelpAbout "О scidCommunity" 2 {Информация о scidCommunity}
menuText R UpdateCheck "Проверьте наличие обновлений" 0 {Проверьте наличие новой версии scidCommunity.}
translate R UpdateChecking "Проверяем наличие обновлений..."
translate R UpdateUpToDate "Вы используете последнюю версию scidCommunity (%s)."
translate R UpdateAvailable "Доступна новая версия scidCommunity: %s\n\nВ настоящее время вы используете %s."
translate R UpdateDownloadInstall "Скачать и установить"
translate R UpdateViewRelease "Посмотреть примечания к выпуску"
translate R UpdateNotNow "Не сейчас"
translate R UpdateCheckFailed "scidCommunity не удалось проверить наличие обновлений. Пожалуйста, проверьте подключение к Интернету и повторите попытку."
translate R UpdateInstallConfirm "scidCommunity %s будет загружен и установлен.\n\nscidCommunity закроется после завершения загрузки, а затем запустите программу установки."
translate R UpdateDownloading "Загрузка scidCommunity %s..."
translate R UpdateDownloaded "Скачано %s"
translate R UpdateDownloadFailed "Загрузить обновление не удалось. Пожалуйста, повторите попытку позже."

# Toolbar tooltips:
menuText R RotateBoard "Поворот доски" 0 {Поворот доски}

# Game info box popup menu:
menuText R GInfoHideNext "Спрятать следующий ход" 0
menuText R GInfoMaterial "Показать оценку материала" 0
menuText R GInfoFEN "Показать FEN" 1
menuText R GInfoMarks "Показать цветом поля и стрелки" 2
menuText R GInfoWrap "Завернуть длинные строки" 0
menuText R GInfoFullComment "Показать полные комментарии" 3
menuText R GInfoPhotos "Показать фото" 4
menuText R GInfoTBNothing "Табличные базы: ничего" 0
menuText R GInfoTBResult "Табличные базы: только результат" 3
menuText R GInfoTBAll "Табличные базы: результат и лучшие ходы" 4
menuText R GInfoDelete "(Восстановить) удалить эту партию" 1
menuText R GInfoMark "(Снять отметку) отметить эту партию" 1
menuText R GInfoInformant "Настройка значений подсказчика" 0

# General buttons:
translate R QuickFindShortcutHint {Ctrl+К}
translate R QuickFindCatAll {Все}
translate R QuickFindCatCmd {Команды}
translate R QuickFindCatWin {Окна}
translate R QuickFindCatDb {Базы данных}
translate R QuickFindCatChess {Игры и ЭКО}
translate R QuickFindCatPlay {Игра и движки}
translate R QuickFindCatPref {Предпочтения}
translate R QuickFindCatHelp {Помощь}
translate R QuickFindSecCmd {Команды и меню}
translate R QuickFindSecWin {Окна и панели}
translate R QuickFindSecDb {Базы данных, файлы и закладки}
translate R QuickFindSecChess {Игры, игроки и дебюты (ECO)}
translate R QuickFindSecPlay {Двигатели, игра и обучение}
translate R QuickFindSecPref {Предпочтения}
translate R QuickFindSecHelp {Помощь}
translate R QuickFindPrefixCmd {> Команды}
translate R QuickFindPrefixWin {победа: Windows}
translate R QuickFindPrefixDb {БД: Базы данных}
translate R QuickFindPrefixEco {эко: Открытия}
translate R QuickFindPrefixPlayer {игрок: Игроки}
translate R QuickFindPrefixGame {игра: Игры}
translate R QuickFindPrefixEng {рус: Двигатели}
translate R QuickFindPrefixPref {преф: Настройки}
translate R QuickFindPrefixHelp {? Помощь}
translate R QuickFindViewList {Список}
translate R QuickFindViewGrid {Сетка}
translate R QuickFindShowMore {Показать больше (+%d)}
translate R QuickFindShowLess {Показать меньше}
translate R QuickFindSuggested {Предложенный}
translate R QuickFindScopedPrefixes {Префиксы с ограниченной областью действия}
translate R QuickFindRecentSearches {Недавние поиски}
translate R QuickFindClearHistory {Прозрачный}
translate R QuickFindNoHistory {Нет недавних поисков}
translate R QuickFindNoResults {Нет подходящих товаров}
translate R QuickFindCountAll {%d результаты}
translate R QuickFindCountTop {Лучшие %d из %d}
translate R QuickFindEmptyHint {Совпадений не найдено. Попробуйте другое ключевое слово или смените категорию.}
translate R QuickFindFooterHint {↑↓ Навигация · Ввод Открыть · Фильтр вкладок · Esc Закрыть}
translate R QuickFindBadgeOpen {Открыть}
translate R QuickFindFocusWindow {Сосредоточьтесь или покажите}
translate R QuickFindOpenWindow {Открыть окно}
translate R QuickFindActive {Активный}
translate R QuickFindSearchGamesFmt {Поиск игр в текущей базе данных: %s}
translate R QuickFindSearchGamesSub {Отфильтровать текущую базу данных и открыть список игр}
translate R QuickFindUciEngine {UCI Engine · Начать анализ}
translate R QuickFindReasonPlayMode {Режим игры}
translate R QuickFindReasonNotRunning {Не работает}
translate R QuickFindReasonClipbase {База клипов}
translate R QuickFindReasonReadOnly {Только чтение}
translate R QuickFindReasonNoGame {Игра не загружена}
translate R QuickFindReasonEmptyDb {Пустая база данных}
translate R QuickFindReasonUnavailable {Недоступно}

translate R LichessOpenExplore {Личесс OpenExplore}
translate R LichessTitle {Обозреватель дебютов Lichess}
translate R LichessApiTokenReq {Токен Lichess API (обязательно):}
translate R LichessDatabase {База данных:}
translate R LichessMasters {Мастера}
translate R LichessGames {Игры Lichess}
translate R LichessPlayer {Игрок}
translate R LichessNumMoves {Количество ходов:}
translate R LichessTopGames {Лучшие игры:}
translate R LichessRecentGames {Последние игры:}
translate R LichessSinceYear {С года:}
translate R LichessUntilYear {До года:}
translate R LichessSinceMonth {С (ГГГГ-ММ):}
translate R LichessUntilMonth {До (ГГГГ-ММ):}
translate R LichessTimeControls {Контроль времени}
translate R LichessRatingGroups {Рейтинговые группы}
translate R LichessPlayerName {Имя пользователя игрока:}
translate R LichessPlayerColor {Цвет игрока:}
translate R LichessWhite {Белый}
translate R LichessBlack {Черный}
translate R LichessGameModes {Режимы игры}
translate R LichessRated {Рейтинг}
translate R LichessCasual {Повседневный}
translate R LichessTokenRequired {Требуется токен API Lichess.\n\nС марта 2026 года Lichess требуется токен API для доступа к Opening Explorer. Введите свой токен в поле «Токен API Lichess» выше.\n\nВы можете создать токен по адресу: https://lichess.org/account/oauth/token.}
translate R LichessPlayerRequired {Пожалуйста, введите имя пользователя Lichess для базы данных игроков.}
translate R LichessQuerying {Запрос к Lichess Opening Explorer...}
translate R LichessFailedQuery {Не удалось запросить Lichess Opening Explorer:\n%s}
translate R LichessPositionNotFound {Позиция не найдена в базе данных %s.\n\nAPI вернул:\n%s}
translate R LichessResultsTitle {Обозреватель дебютов Lichess - База данных %s}
translate R LichessSummaryInfo {Итого: %s игр |  Белые побеждают: %s (%s%%) |  Ничья: %s (%s%%) |  Победа черных: %s (%s%%)}
translate R LichessNoGamesFound {Для этой позиции игр не найдено.}
translate R LichessMoves {Ходы:}
translate R LichessColMove {Ход}
translate R LichessColWhite {Белый}
translate R LichessColDraws {Ничьи}
translate R LichessColBlack {Черный}
translate R LichessColTotal {Общий}
translate R LichessColWinPct {Процент побед}
translate R LichessColAvgRating {Средний рейтинг}
translate R LichessColECO {ЭКО}
translate R LichessColOpening {Открытие}
translate R LichessTopGamesTitle {Лучшие игры:}
translate R LichessRecentGamesTitle {Последние игры:}
translate R LichessColWinner {Победитель}
translate R LichessColWhiteRating {W.Рейтинг}
translate R LichessColBlackRating {Б.Рейтинг}
translate R LichessColDate {Дата}
translate R LichessLoadGameConfirm {Загрузить игру %s vs %s (ID: %s) в базу клипов?}
translate R LichessLoadGameTitle {Загрузить игру}
translate R LichessFetchGameFailed {Не удалось загрузить игру %s:\n%s.}
translate R LichessGameNotFound {Игра %s не найдена на Lichess.}
translate R LichessImportFailed {Не удалось импортировать игру:\n%s}
translate R LichessGameLoaded {Игра успешно загружена в базу клипов.}

# Lichess Puzzles
translate R LichessPuzzlesTitle {Пазлы с лишаями}
translate R LichessPuzzlesDailyTitle {Ежедневная головоломка}
translate R LichessPuzzlesQuerying {Запрос головоломок Lichess...}
translate R LichessPuzzlesFailed {Не удалось запросить головоломки Lichess:\n%s}
translate R LichessPuzzlesParseError {Не удалось проанализировать данные головоломки.}
translate R LichessPuzzlesLoadError {Не удалось загрузить позицию головоломки.}
translate R LichessPuzzlesSolve {Ваша очередь! Найдите лучший ход.}
translate R LichessPuzzlesCorrect {Хороший ход!}
translate R LichessPuzzlesWrong {Это не тот ход — попробуйте что-нибудь другое.}
translate R LichessPuzzlesBestMove {Лучший ход!  Продолжать идти...}
translate R LichessPuzzlesSolved {Головоломка решена! Поздравляем!}
translate R LichessPuzzlesPlaying {Решение головоломки...}
translate R LichessPuzzlesStop {Останавливаться}
translate R LichessPuzzlesNew {Новая головоломка}
translate R LichessPuzzlesHint {Получить подсказку}
translate R LichessPuzzlesViewSolution {Посмотреть решение}
translate R LichessPuzzlesHintMsg {Посмотрите на фрагмент на %s.}
translate R LichessPuzzlesSolutionMsg {Решение:\n%s}
translate R LichessPuzzlesDifficulty {Сложность:}
translate R LichessPuzzlesDiffEasiest {Легчайший}
translate R LichessPuzzlesDiffEasier {Лёгкий}
translate R LichessPuzzlesDiffNormal {Средний}
translate R LichessPuzzlesDiffHarder {Сложный}
translate R LichessPuzzlesDiffHardest {Сложнейший}
translate R LichessPuzzlesColor {Играть как:}
translate R LichessPuzzlesNextColor {Следующий цвет головоломки:}
translate R LichessPuzzlesSideToMove {Сторона для перемещения}
translate R LichessPuzzlesSolvedTitle {Головоломка решена!}
translate R LichessPuzzlesTheme {Тема:}
translate R LichessPuzzlesMix {Здоровая смесь}
translate R LichessPuzzlesId {Идентификатор головоломки}
translate R LichessPuzzlesPlays {Пьесы}
translate R LichessPuzzlesThemes {Темы}
translate R LichessPuzzlesPerf {Тип}
translate R LichessPuzzlesClock {Часы}
translate R LichessPuzzlesRated {Рейтинг}
translate R LichessPuzzlesGame {Игра}
translate R LichessPuzzlesNoNew {Для этих настроек новых головоломок не найдено.\n\nПопробуйте изменить тему, сложность или цвет головоломки.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate R ObuilderTitle {Открытие Строителя}
translate R ObuilderIntro {Добавляет в открытую игру с позиции на доске основные линии для изучения. База данных игр дает ходы: ваши — те, которые выбирают сильные игроки, а оппонента — те, с которыми вы, скорее всего, встретитесь. Оценки движка облака Lichess проверяют их и определяют, где заканчивается каждая строка. Ходы, уже имеющиеся в игре, остаются.}
translate R ObuilderRepertoire {Репертуар}
translate R ObuilderLevel {Покрытие}
translate R ObuilderLevelTip {Сколько ответов оппонента охватывает файл. Он не выбирает ваши ходы: среднее Эло и стиль ваших оппонентов делают это. Быстрая подготовка: несколько строк, которые стоит просмотреть перед игрой. Клуб: ответы встречались чаще всего. Tournament: файл для изучения и игры. Энциклопедично: и редкие ответы. Каждый выбор заполняет поля «Дополнительно».}
translate R ObuilderLevelDesc_quick {Только основные ответы, для просмотра перед игрой: до %s строк, %s движется вглубь}
translate R ObuilderLevelDesc_club {Ответы, которые вы встретите чаще всего: до %s строк, %s перемещается вглубь.}
translate R ObuilderLevelDesc_tournament {Также менее распространенные ответы, чтобы немногие противники могли вас удивить: до %s строк, %s перемещается вглубь.}
translate R ObuilderLevelDesc_encyclopedic {Практически все, что проигрывается, в том числе и редкие ответы: до %s строк, %s перемещается вглубь}
translate R ObuilderLevel_quick {Быстрая подготовка}
translate R ObuilderLevel_club {Клуб}
translate R ObuilderLevel_tournament {Турнир}
translate R ObuilderLevel_encyclopedic {Энциклопедический}
translate R ObuilderCustom {Обычай}
translate R ObuilderOppElo {Среднее Эло ваших оппонентов}
translate R ObuilderOppEloHelp {Встречаетесь ли вы с более сильными игроками? Поднимите охват, а не Эло.}
translate R ObuilderOppEloTip {Средний рейтинг ожидаемых противников: для одного события, этого события; в противном случае это противники вашего прошлого года. Это решают обе стороны. Их ответы взвешиваются по недавним играм соперников в пределах 200 очков от него; чем их меньше, тем больше учитывается вся база данных. Ваши ходы выбирают игроки не ниже этого рейтинга (от 2400 и выше: минимум 2400, выше этого игр слишком мало). Выдерживает линия и против более сильных соперников: они покидают ее реже, чем средние. 0 = каждый противник.}
translate R ObuilderStyle {Стиль ваших движений}
translate R ObuilderStyle_main {Основные линии}
translate R ObuilderStyleDesc_main {Ходы, которые сильные игроки делают чаще всего}
translate R ObuilderStyleTip_main {На каждом из ваших ходов, который выполняется чаще всего в играх, где рейтинг вашей стороны не ниже Эло ваших оппонентов (Дополнительно: Минимальное Эло для моих ходов).}
translate R ObuilderStyle_trending {Тенденции}
translate R ObuilderStyleDesc_trending {Что сильные игроки выбирают больше всего в последние годы}
translate R ObuilderStyleTip_trending {Ход с наибольшей долей среди игр сильных игроков последних лет (Дополнительно: Последние годы).}
translate R ObuilderStyle_sidelines {Побочные линии}
translate R ObuilderStyleDesc_sidelines {Менее сыгранные, но точные ходы: они удивляют противника}
translate R ObuilderStyleTip_sidelines {Ход с 2-15 % игр, который не хуже основного хода: по оценке облака (в пределах 0,3 от лучшего), когда он есть, иначе зеленый или ! / !? книжный ход, в противном случае счет корректируется с учетом количества игр и высокой производительности.}
translate R ObuilderStyle_sharp {Острый}
translate R ObuilderStyleDesc_sharp {Сложные позиции и решающие результаты}
translate R ObuilderStyleTip_sharp {Мало ничьих и результат не ниже 45 %; короли, заключённые на противоположных флангах, считаются в его пользу.}
translate R ObuilderStyle_gambits {Гамбиты}
translate R ObuilderStyleDesc_gambits {Материал предоставлен для инициативы и развития}
translate R ObuilderStyleTip_gambits {В наиболее часто разыгрываемом продолжении ваша сторона в течение нескольких полуходов теряет как минимум пешку; он все равно должен набрать не менее 42 % и, с учетом оценки облака, быть не хуже примерно -0,7.}
translate R ObuilderStyle_solid {Твердый}
translate R ObuilderStyleDesc_solid {Спокойные позиции, размены и небольшой риск}
translate R ObuilderStyleTip_solid {Много ничьих, счет не менее 48 % и размен фигур в течение нескольких полуходов.}
translate R ObuilderStyleFallback {В позициях %s стиль не нашел хода: там использовались основные линии.}
translate R ObuilderSources {Источники}
translate R ObuilderDatabase {Справочная база данных}
translate R ObuilderDatabaseTip {Игры, из которых взята статистика. База данных открытого окна Дерева выбирается первой.}
translate R ObuilderDatabaseHelp {Важно: каждый ход и процент исходят из игр. Чем крупнее и новее, тем лучше.}
translate R ObuilderBook {Книга}
translate R ObuilderBookTip {Книга OpenBook Rich (.obr) оценивает ходы: красный и ? / ?! никогда не выбираются, зеленые и ! / !? одни считаются правильными для Sidelines. Любая книга, Полиглот (.bin) тоже, выдает последний ход строки, где в базе данных нет игр.}
translate R ObuilderNoBook {Нет книги}
translate R ObuilderOtherBook {Другой...}
translate R ObuilderNoBookHint {Игры и оценка облака решают самостоятельно. Best — это книга ChessBase .ctg, в которой отмечаются хорошие и плохие ходы (Инструменты: конвертировать CTG в OBR); без него Elo2400.bin поставляется с программой.}
translate R ObuilderObrHint {Ходы, которые он отмечает как плохие, никогда не выбираются, те, которые он отмечает как хорошие, считаются правильными побочными действиями.}
translate R ObuilderBinHint {Заканчивается строка, где в базе данных нет игр: Elo2400.bin тем, что выбрали игроки старше 2400. Лучше всего — это книга ChessBase .ctg, в которой также отмечаются хорошие и плохие ходы: Инструменты: конвертировать CTG в OBR.}
translate R ObuilderBookMove {книга}
translate R ObuilderCloudEval {Lichess оценка облака}
translate R ObuilderCloudEvalHelp {Мнение движка о боковых линиях, гамбитах и ​​конце каждой линии. Позиции (FEN) отправляются на lichess.org.}
translate R ObuilderCloudEvalTip {Бесплатно и без аккаунта. Используется для качества боковых линий и гамбитов, символа оценки в конце каждой строки и вашего последнего хода, когда в базе данных нет игр. Глубокие позиции часто отсутствуют; без сети файл все равно создается.}
translate R ObuilderEvalDown {Lichess не ответил: файл был собран без облачной оценки.}
translate R ObuilderEvalMove {облачная оценка}
translate R ObuilderReplyStats {Напишите, как часто воспроизводится каждый ответ}
translate R ObuilderReplyStatsHelp {Только если у противника более одного ответа, например: 3.Bc4 {Nf6 52%, Bc5 43% (52919 партий)}}
translate R ObuilderReplyStatsTip {Комментарий перед ответами сразу скажет вам, как часто воспроизводится каждый из них. Числа — это номера всей базы данных на день сборки, как в окне «Дерево»; порядок такой же, как и в строках, сначала ответы, наиболее вероятные сегодня от ваших оппонентов (см. их Эло): тот, который обогнал ответ, сыгранный больше в прошлом, говорит «недавно впереди». Отключите его для более четкой записи, например, если файл будет помещен в маску.}
translate R ObuilderAdvanced {Передовой}
translate R ObuilderOpt_pCutoff {Порог вероятности}
translate R ObuilderOptHelp_pCutoff {Ответ соперника засчитывается только в том случае, если до него дошла хотя бы эта доля геймов из исходной позиции. Ниже = файл большего размера.}
translate R ObuilderOptTip_pCutoff {Доля учитывает только выбор противника: ваши собственные ходы ее не уменьшают. Значение Quick Prep дает несколько коротких строк, Tournament — файл турнирного игрока.}
translate R ObuilderOpt_minGames {Минимум игр}
translate R ObuilderOptHelp_minGames {Ответ, сыгранный в меньшем количестве игр, не учитывается: слишком мало, чтобы отличить привычку от случайности.}
translate R ObuilderOptTip_minGames {Учитывается во всей справочной базе данных. Исключением является самый играемый ответ: с ним линия продолжается до минимального количества игр для ваших ходов.}
translate R ObuilderOpt_minGamesMine {Минимум игр для ваших ходов}
translate R ObuilderOptHelp_minGamesMine {Один из ваших ходов является кандидатом только в том случае, если сильные игроки сделали его хотя бы столько раз. При меньшем количестве игр очередь останавливается.}
translate R ObuilderOptTip_minGamesMine {Если среди игр сильных игроков до него не доходит ни один ход, используются все игры базы данных.}
translate R ObuilderOpt_maxPly {Максимальная глубина}
translate R ObuilderOptHelp_maxPly {Полудвижения за пределы исходного положения.}
translate R ObuilderOptTip_maxPly {Линия, которая останавливается в ваш ход, все равно получает ваш ход в конце.}
translate R ObuilderOpt_maxLines {Максимальное количество строк}
translate R ObuilderOptHelp_maxLines {Ограничение на количество строк: сохраняются наиболее вероятные.}
translate R ObuilderOptTip_maxLines {Линии отращиваются сначала из наиболее вероятного положения, поэтому шапка срезает самые редкие, где бы они ни находились.}
translate R ObuilderOpt_maxReplies {Ответы на позицию}
translate R ObuilderOptHelp_maxReplies {Максимальное количество ответов оппонента по каждой позиции.}
translate R ObuilderOptTip_maxReplies {Самые популярные ответы идут первыми.}
translate R ObuilderOpt_myAlternatives {Ваши альтернативы}
translate R ObuilderOptHelp_myAlternatives {Второй выбор для вашей стороны, рядом с вашим основным ходом.}
translate R ObuilderOptTip_myAlternatives {0 = только один ход. Альтернатива начинается с ее вероятности, умноженной на вес, указанный ниже, поэтому ее строки короче.}
translate R ObuilderOpt_altFactor {Вес альтернатив}
translate R ObuilderOptHelp_altFactor {Между 0 и 1: чем ниже, тем короче линии второго варианта выбора.}
translate R ObuilderOptTip_altFactor {Вероятность альтернативы равна произведению вероятности позиции на этот вес.}
translate R ObuilderOpt_theoryElo {Минимальное Эло для моих ходов}
translate R ObuilderOptHelp_theoryElo {Ваши ходы выбираются из игр игроков с рейтингом не ниже этого. 0 = Эло ваших оппонентов.}
translate R ObuilderOptTip_theoryElo {При значении 0 оно соответствует среднему Эло ваших оппонентов, вплоть до 2400. Напишите число, чтобы учиться у более сильных игроков, чем те, которых вы встречаете.}
translate R ObuilderOpt_trendYears {Последние годы}
translate R ObuilderOptHelp_trendYears {Сколько последних лет считается текущим для ответов оппонента и для стиля «Тенденции».}
translate R ObuilderOptTip_trendYears {Отсчет ведется с текущего года. Мода меняется: ответ, распространенный двадцать лет назад, вряд ли можно встретить сегодня.}
translate R ObuilderOpt_modelGames {Модельные игры}
translate R ObuilderOptHelp_modelGames {Заканчивает каждую линию игрой, из которой можно поучиться, выигранной вашей стороной (ничья, в которой никакая победа не имеет большого значения).}
translate R ObuilderOptTip_modelGames {Предпочтительны сильные игроки, прежде всего на своей стороне и против соперника не намного слабее, причем последних лет. Проигранная игра никогда не отображается.}
translate R ObuilderOpt_extendMain {Продолжить строки}
translate R ObuilderOptHelp_extendMain {Ниже порога строка продолжается с наиболее воспроизводимым ответом, а не останавливается.}
translate R ObuilderOpt_extendFloor {Как далеко продолжаются линии}
translate R ObuilderOptHelp_extendFloor {Линия продолжается ниже порога, пока ее вероятность составляет хотя бы эту долю порога.}
translate R ObuilderOptTip_extendFloor {Редкие линии начинаются ближе к нему и заканчиваются раньше, чем основные. Выше = короче строки; 0 = до максимальной глубины.}
translate R ObuilderOptTip_extendMain {Затем порог определяет, где разветвляется файл; линии продолжаются какое-то время, и чем больше, тем они более вероятны.}
translate R ObuilderCriticals {Добавляйте редкие, но опасные ответы}
translate R ObuilderCriticalsHelp {Ловушки, ходы, с которыми ваш естественный ответ не справляется, ошибки для наказания: короткая линия с пометкой «Хитрый» или «Ошибка».}
translate R ObuilderCriticalsTip {Ловушка (тот, кто играет в нее, получает балл выше своего рейтинга), ответ, в котором ваш естественный ответ не удался, ответ только с одним хорошим ответом или ошибка, заслуживающая наказания (быстрая, неочевидная победа или острая позиция). Последние два требуют оценки облака.}
translate R ObuilderCritTrap {Хитрость: игроки набирают %s Эло выше своего рейтинга.}
translate R ObuilderCritNatural {Хитрость: естественные баллы %s %s%%, %s %s%%}
translate R ObuilderCritOnly {Хитрость: верно только %s}
translate R ObuilderCritError {Ошибка: наказать (%s)}
translate R ObuilderRareLevel {Редко на вашем уровне: %s%% последних игр на %s-%s, %s%% всех игр}
translate R ObuilderRareNow {Теперь редкие: %s%% из последних игр, %s%% из всех игр.}
translate R ObuilderStyled {Стиль: %s}
translate R ObuilderRefMain {Основные направления: %s%%, %s игры}
translate R ObuilderRefBest {Лучшее движка: %s, %s перед следующим ходом на глубине %s}
translate R ObuilderRefOtb {Лучший за доской: набирает %s%% больше, чем прогнозируют рейтинги игроков, по сравнению с другими ходами (%s игры)}
translate R ObuilderBuild {Строить}
translate R ObuilderSearching {Ищем в базе...}
translate R ObuilderProgress {Позиции: %s, строки: %s}
translate R ObuilderCancelled {Отменено: в игру ничего не было добавлено.}
translate R ObuilderMoved {Доска менялась во время сборки: в игру ничего не добавлялось}
translate R ObuilderSummary {Сейчас в игре: %s линий, %s ходов, %s полуходов в глубину.}
translate R ObuilderFromStart {Из исходной позиции}
translate R ObuilderGames {%s игры}
translate R ObuilderAhead {недавно впереди %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate R WoodpeckerTitle {Метод дятла}
translate R WoodpeckerColName {Набор}
translate R WoodpeckerColExercises {Упражнения}
translate R WoodpeckerColCycle {Цикл}
translate R WoodpeckerColProgress {Этот цикл}
translate R WoodpeckerColLast {Последняя сессия}
translate R WoodpeckerColDays {Дни}
translate R WoodpeckerColTime {Время решения}
translate R WoodpeckerColResults {решено/не удалось}
translate R WoodpeckerColPct {Счет}
translate R WoodpeckerColDate {Дата}
translate R WoodpeckerColDuration {Продолжительность}
translate R WoodpeckerColPoints {Очки}
translate R WoodpeckerNew {Новый набор...}
translate R WoodpeckerOpenDatabase {Открыть базу данных головоломок}
translate R WoodpeckerTrain {Тренироваться}
translate R WoodpeckerEvaluate {Оценивать...}
translate R WoodpeckerStats {Статистика}
translate R WoodpeckerDelete {Удалить}
translate R WoodpeckerContinue {Продолжить (Ввод)}
translate R WoodpeckerSessionOptions {Сессия}
translate R WoodpeckerAutoPause {Делайте паузу после каждого упражнения.}
translate R WoodpeckerNoIdlePause {Не делать паузу во время простоя (часы продолжают идти)}
translate R WoodpeckerPausedAfter {Пауза после упражнения. Пройдитесь по решению, затем нажмите «Продолжить» (Enter).}
translate R WoodpeckerPause {Пауза}
translate R WoodpeckerResume {Резюме}
translate R WoodpeckerEnd {Завершить сеанс}
translate R WoodpeckerNoSets {Набора еще нет: нажмите «Новый набор», чтобы начать с головоломок, включенных в Scid, чтобы загрузить больше из Lichess или использовать книгу PGN.}
translate R WoodpeckerUnrated {В %d из %d упражнений нет ! / !! оценки: оцените набор, чтобы заработать эти бонусы (более ранние сеансы также пересчитываются).}
translate R WoodpeckerCycleOver {Цикл %d завершен. Отдыхайте до %s, затем начинается следующий цикл, продолжительностью в половину дней.}
translate R WoodpeckerCycleLine {Цикл %d: %d/%d выполнено, запланировано %d дней, крайний срок %s.}
translate R WoodpeckerQuotaLine {Сегодня: %d из %d упражнений.}
translate R WoodpeckerQuotaRaised {Вы немного отстаете: сегодняшняя цель — %d вместо %d.}
translate R WoodpeckerDeadlineMoved {После перерыва срок сдвинулся на %d дней, до %s; дневная цель — %d.}
translate R WoodpeckerOverStretch {Цикл превысил запланированную продолжительность вдвое: крайний срок остается на уровне %s, а дневная цель — %d.}
translate R WoodpeckerDeleteAsk {Удалить набор "%s" с его базой данных и статистикой?}
translate R WoodpeckerNewTitle {Новый набор Дятел.}
translate R WoodpeckerName {Имя}
translate R WoodpeckerFromLichess {Пазлы из Lichess}
translate R WoodpeckerFromPuzzles {Головоломки, включенные в комплект Scid (головоломки с рейтингом Lichess)}
translate R WoodpeckerAdvanced {Передовой}
translate R WoodpeckerUseLichess {Получите головоломки из Lichess вместо входящих в комплект наборов.}
translate R WoodpeckerPicking {Выбор загадок...}
translate R WoodpeckerShortAsk {Только %d из запрошенных головоломок %d остались на вашем уровне среди тех, которые включены в Scid.

Загрузить другой %d из Lichess?

Нет: набор создан из найденных пазлов.}
translate R WoodpeckerNoPuzzles {Для этого уровня, темы и стороны не осталось ни одной головоломки.}
translate R WoodpeckerCount {Упражнения}
translate R WoodpeckerDifficulty {Сложность}
translate R WoodpeckerTheme {Тема}
translate R WoodpeckerThemeMix {Смешанный (рекомендуется)}
translate R WoodpeckerColor {Сторона}
translate R WoodpeckerColor_both {Оба}
translate R WoodpeckerColor_white {Белый}
translate R WoodpeckerColor_black {Черный}
translate R WoodpeckerToken {Lichess токен}
translate R WoodpeckerFromFile {База данных PGN или Scid (например, книга)}
translate R WoodpeckerFileHelp {Каждая партия, начинающаяся с расстановочной позиции, становится упражнением: ее основная линия — решение, варианты игнорируются. Авторский! и !! сохраняются.}
translate R WoodpeckerDays1 {Первый цикл (дни)}
translate R WoodpeckerRestDays {Отдых между циклами (дни)}
translate R WoodpeckerDaysHelp {Каждый последующий цикл получает половину дней предыдущего: цель состоит в том, чтобы вдвое сократить время решения в каждом цикле.}
translate R WoodpeckerLoad {Около %d упражнений в день в течение %d дней.}
translate R WoodpeckerLoadOneDay {Все упражнения %d за один день.}
translate R WoodpeckerLoadLeft {Около %d тренировок в день из оставшихся %d дней.}
translate R WoodpeckerCircle {Внутренний круг...}
translate R WoodpeckerCircleTitle {Внутренний круг}
translate R WoodpeckerCircleIntro {Не хватает времени на весь комплект? Оставьте только первые упражнения: они станут вашим циклом, который можно повторять так часто, как вам хочется, с обычными днями отдыха и статистикой. Ничего не удаляется: остальные упражнения ждут, пока вы не решите, что с ними делать.}
translate R WoodpeckerCircleSize {Упражнения в кругу}
translate R WoodpeckerCircleOf {из %d}
translate R WoodpeckerCircleDaysLeft {Осталось дней в цикле %d}
translate R WoodpeckerCircleDaysNext {Дни цикла %d}
translate R WoodpeckerCircleRest {Другие упражнения %d:}
translate R WoodpeckerCircleKeep {Держите их запертыми в этом наборе}
translate R WoodpeckerCircleMove {Переместите их в новый набор прямо сейчас}
translate R WoodpeckerCircleGive {Верните их в прилагаемые головоломки.}
translate R WoodpeckerCircleKeepHelp {Рекомендуется. Они остаются в наборе со своими ! и !! и остаются вне циклов. Откройте их позже с помощью Внутреннего круга...: они появятся после круга.}
translate R WoodpeckerCircleMoveHelp {Они становятся своим набором, тренирующимся по собственному графику; этот набор сохраняет только круг.}
translate R WoodpeckerCircleGiveHelp {Они покидают этот набор навсегда, и новый набор может привлечь их снова. Ваша статистика на них останется.}
translate R WoodpeckerCircleOpenNow {Этот цикл завершает круг, затем продолжается открытыми упражнениями %d. Каждый последующий цикл сохраняет этот порядок: сначала круг, затем остальные.}
translate R WoodpeckerCircleOpenNext {Начиная с цикла %d в каждом цикле есть все упражнения %d: сначала круг, затем раскрытые.}
translate R WoodpeckerCircleNewName {Название нового набора}
translate R WoodpeckerCircleStart {Начать круг}
translate R WoodpeckerCircleState {Этот набор тренирует внутренний круг: первые упражнения %d. Остальные %d заблокированы. Что с ними должно произойти?}
translate R WoodpeckerCircleOpenHere {Откройте их в этом наборе, после круга}
translate R WoodpeckerCircleOpenMove {Переместите их в новый набор}
translate R WoodpeckerCircleOpenGive {Верните их в прилагаемые головоломки.}
translate R WoodpeckerCircleOpen {Открыть}
translate R WoodpeckerCircleGiveAsk {Верните %d упражнения к включенным головоломкам? Они покидают этот набор навсегда (ваша статистика остается), и новый набор может привлечь их снова.}
translate R WoodpeckerCirclePart {%s, часть 2}
translate R WoodpeckerCircleNote {Внутренний круг: вы тренируете первые упражнения %d; Еще %d заблокированы (Внутренний круг... чтобы открыть их).}
translate R WoodpeckerCircleNone {В этом цикле слишком мало упражнений для узкого круга.}
translate R WoodpeckerCircleMoved {%d упражнения перенесены в новый набор «%s».}
translate R WoodpeckerDanger {Опасная зона}
translate R WoodpeckerReset {Сбросить статистику...}
translate R WoodpeckerResetTitle {Сбросить статистику}
translate R WoodpeckerResetAsk {Запустить «%s» снова с цикла 1, как если бы он был новым?

Ваша статистика на данный момент (%d выполненных упражнений) архивируется в папке набора, а не удаляется: «Восстановить статистику» возвращает ее. Упражнения и их! и !! оставайтесь такими, какие они есть. Внутренний круг удаляется, поэтому цикл снова представляет собой весь набор.}
translate R WoodpeckerResetDo {Перезагрузить}
translate R WoodpeckerRestore {Восстановить статистику %s...}
translate R WoodpeckerRestoreAsk {Вернуть статистику, отложенную на %s?}
translate R WoodpeckerRestoreSwap {Текущие (%d выполненные упражнения) откладываются на свое место, поэтому вы можете переключиться обратно.}
translate R WoodpeckerCreate {Создавать}
translate R WoodpeckerBadNumber {Недопустимый номер: %s}
translate R WoodpeckerNoDifficulty {Выберите хотя бы одну сложность и несколько упражнений.}
translate R WoodpeckerDownloading {Скачивание пазлов из Lichess...}
translate R WoodpeckerBuilding {Создание базы данных набора...}
translate R WoodpeckerCreateFailed {Не удалось создать набор:
%s}
translate R WoodpeckerCreated {Создан набор: %d упражнений.}
translate R WoodpeckerFewer {Lichess дал %d из запрошенных головоломок %d.}
translate R WoodpeckerNoFile {Не могу прочитать %s}
translate R WoodpeckerSkipped {%d игры были пропущены (нет расстановки или ходов).}
translate R WoodpeckerMarksIncluded {Ключ движется! и !! уже отмечены, так что можно начинать. Вы по-прежнему можете оценить набор со своим движком из его меню.}
translate R WoodpeckerEvalRecommended {Оцените это сейчас с обзором? Настоятельно рекомендуется: он отмечает ключевые ходы! и !!, которые приносят бонусные баллы. Это занимает около секунды на каждое упражнение, и его также можно выполнить позже.}
translate R WoodpeckerLevel_easiest {Самый простой}
translate R WoodpeckerLevel_easier {Полегче}
translate R WoodpeckerLevel_normal {Нормальный}
translate R WoodpeckerLevel_harder {Сильнее}
translate R WoodpeckerLevel_hardest {Самый трудный}
translate R WoodpeckerEvalBusy {Оценка уже проводится.}
translate R WoodpeckerSomeAnnotated {Аннотации уже присутствуют в %d из %d упражнений. Дополнить отзыв остальными или перезаписать отзывом все?}
translate R WoodpeckerComplete {В комплекте с обзором}
translate R WoodpeckerOverwrite {Заменить обзором}
translate R WoodpeckerAllAnnotated {Все упражнения %d уже аннотированы, поэтому просмотр не является обязательным. Затирать оценки автора оценками рецензии?}
translate R WoodpeckerKeep {Сохраняйте аннотации}
translate R WoodpeckerEvaluating {Оцениваю комплект...}
translate R WoodpeckerEvalPhase_deep {Обзор: поиск решений}
translate R WoodpeckerEvalPhase_shallow {Обзор: какие ходы очевидны}
translate R WoodpeckerEvalPhase_write {Написание оценок}
translate R WoodpeckerEvalDone {Проведенная оценка: %d упражнений; %d ходы отмечены ! и %d отмечен !!, из %d перемещается для поиска.}
translate R WoodpeckerNoEngine {Механизм UCI не настроен (Инструменты > Механизмы).}
translate R WoodpeckerEvalAsk {Оцените упражнения %d с помощью этого движка:}
translate R WoodpeckerOtherMode {Еще одно обучение или игра — с использованием доски.}
translate R WoodpeckerDatabaseBusy {Базу данных набора нельзя прочитать, пока доска используется в другой игре или тренировке. Закончите, затем попробуйте еще раз.}
translate R WoodpeckerDatabaseUnsaved {В базе данных набора есть несохраненные изменения. Сохраните или удалите их, прежде чем продолжить.}
translate R WoodpeckerNoSlot {Нет свободного места для базы данных для сеанса: закройте базу данных и повторите попытку.
(%s)}
translate R WoodpeckerRestAsk {Остальные дни заканчиваются %s. Все равно начать цикл %d?}
translate R WoodpeckerUnratedShort {Упражнения %d не оцениваются: учитываются только строки.}
translate R WoodpeckerRes1 {решено}
translate R WoodpeckerRes2 {неуспешный}
translate R WoodpeckerPaceHead {Средний}
translate R WoodpeckerPacePer {за упражнение}
translate R WoodpeckerPaceTarget {цель %s с}
translate R WoodpeckerCardStreak {Полоса}
translate R WoodpeckerCardPoints {Очки}
translate R WoodpeckerCardDeadline {Крайний срок}
translate R WoodpeckerStreakSub {убирать подряд}
translate R WoodpeckerPointsSub {из возможных}
translate R WoodpeckerDaysLeft {осталось дней}
translate R WoodpeckerExercise {Упражнение %d из %d}
translate R WoodpeckerWhiteToMove {Белые для хода}
translate R WoodpeckerBlackToMove {Черный, чтобы двигаться}
translate R WoodpeckerYourMove {Ваш ход.}
translate R WoodpeckerSolved {Решено!}
translate R WoodpeckerFailed {Неуспешный.}
translate R WoodpeckerPoints {+%s / %s}
translate R WoodpeckerNoMarks {(не оценено: пока нет !/!! бонуса)}
translate R WoodpeckerQuotaDone {Сегодняшняя цель достигнута! Продолжайте или завершите сеанс.}
translate R WoodpeckerSolutionShown {Пройдите решение на доске или на карточке, затем нажмите Enter.}
translate R WoodpeckerPaused {Пауза.}
translate R WoodpeckerAutoPaused {Пауза: никаких движений в течение двух минут. Время отсутствия не в счет.}
translate R WoodpeckerSessionOver {Сессия окончена}
translate R WoodpeckerCycleComplete {Цикл %d завершен!}
translate R WoodpeckerSumDate {Дата}
translate R WoodpeckerSumDuration {Продолжительность}
translate R WoodpeckerSumExercises {Упражнения завершены}
translate R WoodpeckerSumPoints {%s из %s баллов}
translate R WoodpeckerSumAvg {В среднем за упражнение}
translate R WoodpeckerSumQuota {Сегодняшняя цель}
translate R WoodpeckerSumCompare {По сравнению с предыдущим циклом: %d быстрее, %d медленнее, %d ошибок исправлено, %d новых ошибок.}
translate R WoodpeckerSumReview {Для ознакомления: упражнения %s}
translate R WoodpeckerCyclesTitle {Циклы}
translate R WoodpeckerSessionsTitle {Сессии}
translate R WoodpeckerStatsNote {Баллы используют оценки оценки %d. Более ранние сессии оцениваются с одинаковыми оценками, поэтому циклы справедливо сравниваются.}
translate R WoodpeckerNoData {Цикла еще нет}
translate R WoodpeckerChartLegend {полоски: время решения пунктирное: цель (предыдущий цикл уменьшен вдвое)}
translate R WoodpeckerTagline {Решайте один и тот же набор снова и снова, каждый раз быстрее.}
translate R WoodpeckerExit {Покинуть сеанс}
translate R WoodpeckerMore {Больше упражнений}
translate R WoodpeckerToday {Сегодня}
translate R WoodpeckerCycleShort {Цикл %d}
translate R WoodpeckerDaysPlanned {Запланировано %d дней}
translate R WoodpeckerExercisesShort {упражнения}
translate R WoodpeckerDeadline {срок %s}
translate R WoodpeckerHidden {Решение появится здесь.}
translate R WoodpeckerSumCycle {Цикл}
translate R WoodpeckerTokenSave {Сохраните и проверьте}
translate R WoodpeckerTokenCreate {Создайте токен (загадка области действия: прочитайте)}
translate R WoodpeckerTokenOk {✓ Токен работает: %s.}
translate R WoodpeckerTokenRating {Рейтинг головоломок %s.}
translate R WoodpeckerTokenNoScope {В этом токене отсутствует головоломка: область чтения: создайте ее по ссылке выше.}
translate R WoodpeckerTokenInvalid {Lichess не знает этого токена.}
translate R WoodpeckerTokenUnchecked {Токен не удалось проверить (нет соединения?). Он будет использоваться как есть.}
translate R WoodpeckerTokenChecking {Проверка токена...}
translate R WoodpeckerTokenMissing {Нет жетона? Это тоже работает с рейтингом головоломок, указанным выше (профиль Lichess, Пазлы). Загрузка происходит медленнее, и могут возникнуть головоломки, которые вы уже решили на Lichess; с жетоном это быстрее.}
translate R WoodpeckerPreset_automatic {Автоматический (проще)}
translate R WoodpeckerPreset_standard {Стандартный (рекомендуется)}
translate R WoodpeckerPreset_challenge {Испытывающий}
translate R WoodpeckerPreset_tough {Жесткий (в основном выше вашего уровня)}
translate R WoodpeckerPreset_custom {Обычай...}
translate R WoodpeckerPresetHelp_automatic {В основном простая тактика, чтобы увидеть их сразу: первая цель книги.}
translate R WoodpeckerPresetHelp_standard {На четверть проще, большинство соответствует вашему уровню, несколько сложнее — пропорционально разделам книги «Легкий» и «Средний».}
translate R WoodpeckerPresetHelp_challenge {Примерно вашего уровня и выше, для сильных игроков (например, раздел «Продвинутый уровень» книги).}
translate R WoodpeckerPresetHelp_tough {В основном намного выше вашего уровня, для сильных игроков, которые хотят потренироваться.}
translate R WoodpeckerPresetHelp_custom {Выбирайте долю каждого уровня Lichess самостоятельно.}
translate R WoodpeckerPresetRating {Уровни зависят от вашего рейтинга головоломок Lichess (%s).}
translate R WoodpeckerPresetNoRating {Уровни зависят от вашего рейтинга головоломок Lichess.}
translate R WoodpeckerRatingAsk {Ваш рейтинг загадок Lichess}
translate R WoodpeckerBadRating {Введите свой рейтинг головоломки Lichess (400-3200): он указан в вашем профиле Lichess в разделе «Пазлы».}
translate R WoodpeckerPresetStated {Уровни указаны относительно введенного вами рейтинга (%s).}
translate R WoodpeckerDataDir {Папка данных метода Woodpecker (пустая: собственная Scid)}
translate R WoodpeckerNoDataDir {Невозможно найти папку с данными Woodpecker:\n%s\n\nПодключен ли диск? Папка устанавливается в меню «Параметры» > «Ресурсы».}
translate R WoodpeckerDataDirMove {%d Наборы дятлов находятся в предыдущей папке данных:\n%s\n\nПереместить их в новую?\n%s\n\nНет: новая папка начинается пустой, а наборы остаются там, где они есть.}
translate R WoodpeckerDataDirHasSets {В новой папке данных уже содержатся наборы %d (синхронизированы с другого компьютера?):\n%s\n\nScid использует их. Наборы из предыдущей папки остаются в:\n%s}

# Board screenshot
menuText R ToolsScreenshot "Скриншот доски" 0 \
  {Сохраните текущее положение доски в виде PNG-изображения.}
translate R ScreenshotTitle {Скриншот доски}
translate R ScreenshotFileType {PNG изображения}
translate R ScreenshotOverwrite {Файл с таким именем уже существует. Перезаписать?}
translate R ScreenshotError {Скриншот не удалось сохранить.}
translate R ScreenshotSaved {Скриншот платы сохранен:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText R ToolsPublishLichessStudy "Опубликовать текущую игру в Lichess Study..." 0 \
  {Опубликуйте текущую игру как новую главу одного из ваших исследований Lichess}
translate R LichessStudyTitle {Опубликовать в исследовании Lichess}
translate R LichessStudyToPublish {Для публикации: %s (по одной главе на игру)}
translate R LichessStudyToken {Токен Lichess:}
translate R LichessStudyCreateToken {Создайте токен (области study:read и study:write)}
translate R LichessStudySearch {Поисковое исследование:}
translate R LichessStudyChapterSettings {Настройки главы}
translate R LichessStudyOrientation {Ориентация:}
translate R LichessStudyOrientationAuto {Автоматический}
translate R LichessStudyAnalysisMode {Режим анализа:}
translate R LichessStudyModeNormal {Нормальный анализ}
translate R LichessStudyModeConceal {Скрыть следующие ходы}
translate R LichessStudyModePractice {Практика с компьютером}
translate R LichessStudyModeGamebook {Интерактивный урок}
translate R LichessStudyCreateNew {Или создайте новое исследование}
translate R LichessStudyName {Имя:}
translate R LichessStudyVisibility {Видимость:}
translate R LichessStudyVisPrivate {Частный}
translate R LichessStudyVisUnlisted {Частный}
translate R LichessStudyVisPublic {Общественный}
translate R LichessStudyCreateAndPublish {Создать и опубликовать}
translate R LichessStudyAddByLink {Исследование, в котором вы участвуете (ссылка):}
translate R LichessStudyUnnamed {Исследование %s}
translate R LichessStudyAddButton {Добавлять}
translate R LichessStudyReload {Обновить список}
translate R LichessStudyPublishButton {Публиковать}
translate R LichessStudyPublishGames {Опубликовать в исследовании Lichess (%s)...}
translate R LichessStudyAddedByLink {добавлено по ссылке}

translate R LichessStudyNeedToken {Вставьте свой токен Lichess и нажмите «Сохранить».}
translate R LichessStudyLoading {Загрузка учебы...}
translate R LichessStudyAccountStatus {Аккаунт %s: исследования %s. Выберите один и нажмите «Опубликовать».}
translate R LichessStudyTokenInvalid {Токен содержит недопустимые символы: скопируйте его еще раз из Lichess.}
translate R LichessStudySaveTokenFirst {Сначала сохраните свой токен Lichess.}
translate R LichessStudyChecking {Проверяем исследование %s...}
translate R LichessStudyPickStudy {Сначала выберите исследование из списка.}
translate R LichessStudyAddLinkPrompt {Вставьте ссылку на исследование, например. https://lichess.org/study/AbCd1234}
translate R LichessStudyNameLength {Название исследования должно содержать от 2 до 100 символов.}
translate R LichessStudyCreating {Создание исследования "%s"...}
translate R LichessStudyCreateFailed {Не удалось создать исследование "%s": %s\n\nНичего не опубликовано.}
translate R LichessStudyDbClosed {База данных больше не открыта.}
translate R LichessStudyTooManyGames {Вы выбрали %s игр, но исследование Lichess содержит не более %s глав.}
translate R LichessStudyNoGame {На доске нет игры.\n\nЧтобы опубликовать игры из базы данных, выберите их в Списке игр и воспользуйтесь контекстным меню.}
translate R LichessStudyNoUsername {Невозможно прочитать имя пользователя из ответа Lichess.}
translate R LichessStudyCurlNotFound {curl не найден: необходимо поговорить с Lichess.}
translate R LichessStudyGameNotFound {Игра %s не найдена в базе данных.}
translate R LichessStudyCannotRead {Не могу прочитать игру %s: %s}

translate R LichessStudyFull {исследование заполнено: исследование Lichess содержит не более %s глав.}
translate R LichessStudyNoAnswer {Нет ответа от Lichess: проверьте подключение к Интернету.}
translate R LichessStudy401 {Недействительный или просроченный токен (401).}
translate R LichessStudy403 {Разрешение отклонено (403): токену не хватает областей study:read/study:write или вы не можете писать в это исследование.}
translate R LichessStudy404 {Исследование не найдено (404), или оно является частным, и вы не являетесь его участником.}
translate R LichessStudy429 {Слишком много запросов к Lichess (429): подождите минуту и ​​повторите попытку.}
translate R LichessStudyHttpError {Lichess (HTTP %s): %s}
translate R LichessStudyUnexpected {Неожиданный ответ от Lichess (HTTP %s). %s}
translate R LichessStudyNetworkError {Ошибка сети: %s}

translate R LichessStudyOvfFree {«%s» имеет только %s бесплатных глав из %s (лимит Lichess), но вы хотите публиковать %s игр.}
translate R LichessStudyOvfFull {«%s» заполнено: исследование Lichess содержит не более %s глав.}
translate R LichessStudyOvfQuestion {%s\n\nЧто ты хочешь сделать?}
translate R LichessStudyOvfFirst {Публикуйте здесь только первые %s игры (%s публиковаться не будет)}
translate R LichessStudyOvfSplit {Опубликуйте первые %s игры здесь, а остальные %s в новом исследовании.}
translate R LichessStudyOvfAllNew {Опубликуйте все игры %s в новом исследовании.}
translate R LichessStudyOvfName {Новое название исследования:}

translate R LichessStudyCancelled {Публикация отменена: ничего не было опубликовано.}
translate R LichessStudyCheckingFree {Проверка бесплатных глав в "%s"...}
translate R LichessStudyPublishing {Публикация %s игр на "%s"...}
translate R LichessStudyGamesNotPublished {Игры не опубликованы, поскольку исследование заполнено: %s.}
translate R LichessStudyEmptyNew {Новое исследование "%s" было создано, но не содержит ни одной игры (%s).}
translate R LichessStudyNothingPublished {Ничего не было опубликовано.%s}
translate R LichessStudyReport {Создано %s из %s глав (%s).%s\n\nОткрыть исследование в браузере?}
translate R LichessStudyReportItem {%s в "%s"}
translate R LichessStudyNoChapters {Глава не была создана.%s}
translate R LichessStudyReports {Lichess сообщает: %s}

translate R About {О}
translate R AboutConfigDir {Каталог конфигурации: %s}
translate R Back {Назад}
translate R Apply {Применять}
translate R Browse {Просмотр}
translate R Cancel {Отмена}
translate R Continue {Продолжить}
translate R Clear {Очистить}
translate R Close {Закрыть}
translate R Contents {Содержание}
translate R Defaults {По-умолчанию}
translate R InvertSearch {Инвертировать поиск}
translate R Delete {Удалить}
translate R Graph {График}
translate R Help {Помощь}
translate R Hide {закрытие}
translate R Import {Импорт}
translate R Index {Индекс}
translate R LoadGame {Загрузка партии}
translate R PgnOpenInViewer {Открыть в программе просмотра PGN}
translate R MergeGame {Объединение партий}
translate R MergeVariation {Объединить вариант}
translate R MergeVariationIn {Объединить вариацию в}
translate R MergeGames {Объединение партий}
translate R MergeIncludeVars {Включите варианты и комментарии}
translate R MergeUpToMove {Готов двигаться:}
translate R MergeUnsavedGame {открытая игра, еще не сохраненная}
translate R MergeChooseGame {Выберите игру, в которую хотите объединиться, из списка.}
translate R MergeNothingNew {В этой игре уже есть все эти ходы.}
translate R Preview {Предварительный просмотр}
translate R Revert {Возвратиться}
translate R Rename {Переименовать}
translate R Save {Сохранить}
translate R Presets {Пресеты}
translate R SavePreset {Сохранить настройки поиска}
translate R PresetName {Имя предустановки:}
translate R Search {Поиск}
translate R Stop {Стоп}
translate R Store {Сохранить}
translate R Update {Обновить}
translate R ChangeOrient {Изменить ориентацию окна}
translate R ShowIcons {Показать иконки}
translate R None {Никакой}
translate R First {Первый}
translate R Current {Текущий}
translate R Last {Последний}

# General messages:
translate R game {партия}
translate R games {партии}
translate R move {ход}
translate R moves {ходы}
translate R all {всё}
translate R Yes {Да}
translate R No {Нет}
translate R AreYouSure {Вы уверены?}
translate R Both {Оба}
translate R King {Король}
translate R Queen {Ферзь}
translate R Rook {Ладья}
translate R Bishop {Слон}
translate R Knight {Конь}
translate R Pawn {Пешка}
translate R White {Белые}
translate R Black {Чёрные}
translate R Player {Игрок}
translate R Rating {Рейтинг}
translate R RatingDiff {Разница рейтингов (Белые - Чёрные)}
translate R AverageRating {Средний рейтинг}
translate R Event {Событие}
translate R Site {Место}
translate R Country {Страна}
translate R IgnoreColors {Игнорировать цвета}
translate R Date {Дата}
translate R EventDate {Дата турнира}
translate R Decade {Декада}
translate R Year {Год}
translate R Month {Месяц}
translate R Months {Январь Февраль Март Апрель Май Июнь Июль Август Сентябрь Октябрь Ноябрь Декабрь}
translate R Days {Вс Пн Вт Ср Чт Пт Сб}
translate R YearToToday {Текущий год}
translate R YearToTodayTooltip {Установить дату за прошедший год}
translate R Result {Результат}
translate R Round {Раунд}
translate R Length {Длина}
translate R ECOCode {Код ECO}
translate R ECO {ECO}
translate R Deleted {Удалена}
translate R SearchResults {Поиск результатов}
translate R OpeningTheDatabase {Открытие базы данных}
translate R Database {База данных}
translate R MenuDatabaseSlot {База %d: %s}
translate R MenuImportIntoSlot {в %d: %s}
translate R Filter {Фильтр}
translate R noGames {Нет партий}
translate R allGames {Все партии}
translate R empty {пусто}
translate R clipbase {буферная база}
translate R score {счёт}
translate R StartPos {Стартовая позиция}
translate R Total {Всего}
translate R readonly {Только для чтения}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate R DbDlBusy {Коллекция игр уже импортируется. Пожалуйста, подождите, пока он закончится.}
translate R DbDlTarget {Ставим игры:}
translate R DbDlNewBase {Новая база данных}
translate R DbDlNoDuplicates {Игры, которые уже есть в открытой базе данных (те же игроки, дата, результат и ходы), пропускаются, поэтому при повторном импорте позже добавляются только новые игры.}
translate R DbDlNewBaseTitle {Назовите новую базу данных}
translate R DbDlBaseOpen {База данных %s открыта. Закройте его или выберите другое имя.}
translate R DbDlConfirm {Файлы %d, всего %s будут загружены и распакованы. В распакованном виде играм требуется в несколько раз больше свободного места на диске при импорте. Продолжать?}
translate R DbDlDownloading {Загрузка %s: %s из %s}
translate R DbDlDownloadingNoSize {Загрузка %s: %s}
translate R DbDlUnpacking {Распаковка %s...}
translate R DbDlFailed {%s не удалось загрузить:
%s}
translate R DbDlUnreachable {Не удалось связаться с сервером, или на нем больше нет файла.}
translate R DbDlIncomplete {Загрузка остановилась до того, как был доставлен весь файл.}
translate R DbDlNoDownloader {Для загрузки требуется curl или пакет Tcl tls.}
translate R DbDlNo7z {Для распаковки файла .7z требуется 7-Zip (7zz, 7z или 7za) или bsdtar. Установите один из них или распакуйте файл самостоятельно и выберите внутри него файл .pgn или .si5.}
translate R DbDlUnpackFailed {%s не удалось распаковать:
%s}
translate R DbDlNoGames {В %s не найден ни один файл PGN или база данных Scid.}
translate R DbDlNeedPgn {Этот файл представляет собой базу данных Scid, которая может стать только новой базой данных. Чтобы добавить игры в открытую базу данных, вместо этого загрузите один из файлов PGN.}
translate R DbDlExists {%s уже существует. Выберите другое имя для новой базы данных.}
translate R DbDlLumbraBrowser {Gigabase от Lumbra можно загрузить только с ее веб-страницы, которая теперь откроется в вашем браузере.}
translate R DbDlLumbraNew {Для новой базы данных загрузите «Lumbra's Gigabase OTB, si5 - Scid 5.0» (или «Online») или один из файлов PGN.}
translate R DbDlLumbraUpdate {Чтобы обновить базу данных, загрузите файл PGN, например «OTB частично %d». Игры, которые уже есть в базе данных, пропускаются.}
translate R DbDlLumbraThenChoose {Когда загрузка завершится, вы выберете загруженный файл.}
translate R DbDlLumbraWaiting {Нажмите «ОК», когда загрузка завершится, затем выберите загруженный файл.}
translate R DbDlLumbraFiles {Файлы Gigabase от Lumbra}
translate R DbDlChooseFile {Выберите загруженный файл Lumbra's Gigabase.}
translate R DbImportTwicLatest {Импортировать TWIC (последний)}
translate R DbImportTwicCurrentYear {Импорт TWIC (текущий год)}
translate R DbImportTwicAll {Импорт TWIC (все выпуски)}
translate R DbDlTwicChecking {Проверяем последний выпуск TWIC...}
translate R DbDlTwicProgress {Загрузка TWIC #%d (%d из %d)...}
translate R DbDlTwicUnpacking {Распаковка и объединение TWIC #%d (%d из %d)...}
translate R DbDlTwicMissing {Не удалось загрузить %d из %d выпусков TWIC:
%s

Импортировать загруженные выпуски?}

# Import games (skip duplicates):
translate R ImportInto {Импортировать в:}
translate R ImportStripComments {Удаление комментариев из импортированных игр}
translate R Clipbase {База клипов}
translate R NoWritableDatabases {Нет открытых доступных для записи баз данных. Пожалуйста, сначала откройте или создайте базу данных.}
translate R Imported {Импортировано}
translate R Updated {Обновлено}
translate R Into {в}
translate R Skipped {Пропущено}
translate R DuplicateGame {дубликат игры}
translate R DuplicateGames {дубликаты игр}
translate R PgnErrorsWarnings {Ошибки/предупреждения PGN:}
translate R NoPgnErrorsWarnings {без ошибок или предупреждений PGN.}
translate R NoPgnGameFound {Текст для вставки не содержит игры PGN.}
translate R AddGamesConfirm {Добавить %1$d игры в базу данных "%2$s"?}
translate R NoGameSelected {В списке не выбрана ни одна игра}
translate R GameCopied {Игра скопирована в буфер обмена}
translate R GamesCopied {%d игры скопированы в буфер обмена}
translate R GamePasted {Игра вставлена ​​из буфера обмена}
translate R GamesPasted {%d игры, вставленные из буфера обмена}

# Standard error messages:
translate R ErrNotOpen {Эта база данных не открыта.}
translate R ErrReadOnly {Эта база данных только для чтения; она не может быть изменена.}
translate R ErrSearchInterrupted {Поиск был прерван; результаты неполные.}
translate R ErrNoClockComments {В этой игре не обнаружено комментариев к часам [%clk].    Чтобы использовать эту функцию, добавьте время на часах через окно комментариев (Ctrl+E).}
translate R WebInterfaceMissing {Веб-интерфейс (scid-web) не является частью этой установки. Он поставляется с пакетами выпуска после версии 5.1.4.88.}
translate R WebInterfaceFailed {Веб-интерфейс не смог запуститься:}
translate R WebInterfaceOpenBases {Базы данных, открытые в scidCommunity, доступны только для чтения в веб-интерфейсе. Чтобы сохранить игры из браузера, сначала закройте базу данных здесь.\n\nБазу данных, открытую в браузере, нельзя открыть здесь, пока не остановится веб-интерфейс.}
translate R WebInterfaceOpenBasesWin {Базы данных, открытые в scidCommunity, невозможно открыть в веб-интерфейсе. Чтобы использовать его в браузере, сначала закройте его здесь.\n\nБаза данных, открытая в браузере, не может быть открыта здесь, пока не остановится веб-интерфейс.}
translate R ErrFileInUse {Ошибка: файл уже используется. Пожалуйста, закройте любое другое приложение, использующее эту базу данных.}

# Drag and drop
translate R DndCannotOpenUri {Невозможно открыть URI}
translate R DndInvalidUri {Неверный URI}
translate R DndUriRejected {URI отклонен}
translate R DndUriRejectedDetail {Базы данных Scid (.si5, .si4, .si3) или файлы PGN/EPD.}
translate R DndEmptyUriList {В отброшенном списке URI файлы не найдены}
translate R DndOwnerDidntRespond {Не удалось удалить: владелец выбора не ответил}




# Game information:
translate R twin {двойник}
translate R deleted {удалена}
translate R comment {комментарий}
translate R hidden {скрытый}
translate R LastMove {Последний ход}
translate R NextMove {Следующий ход}
translate R GameStart {Начало партии}
translate R LineStart {Начало плана}
translate R GameEnd {Конец партии}
translate R LineEnd {Конец плана}

# Player information:
translate R PInfoAll {Результаты <b>всех</b> партий}
translate R PInfoFilter {Результаты <b>фильтрованных</b> партий}
translate R PInfoAgainst {Результаты против}
translate R PInfoMostWhite {Наиболее частые дебюты за белых}
translate R PInfoMostBlack {Наиболее частые дебюты за чёрных}
translate R PInfoRating {История рейтинга}
translate R PInfoBio {Биография}
translate R PInfoEditInfo {Редактировать информацию}
translate R PInfoEloFile {Файл}

# Tablebase information:
translate R Draw {Ничья}
translate R with {с}
translate R only {только}
translate R lose {проиграно}
translate R loses {проиграли}

# Tip of the day:
translate R Tip {Совет}
translate R TipAtStartup {Совет при загрузке}
translate R TipConvertPGN {Вы можете повысить производительность, конвертируя файлы PGN.}

# Tree window menus:
menuText R TreeFile "Файл" 0
menuText R TreeFileFillWithBase "Заполнить кеш базой" 0 {Заполнить файл кеша всеми партиями из текущей базы}
menuText R TreeFileFillWithGame "Заполнить кеш партией" 0 {Заполнить файл кеша текущей партией из текущей базы}
menuText R TreeFileSetCacheSize "Размер кеша" 0 {Устанавливает размер кеша}
menuText R TreeFileCacheInfo "Информация о кеше" 0 {Получает информацию об используемом кеше}
menuText R TreeFileSave "Сохранить файл кеша" 0 {Сохранить файл кеша дерева (.stc)}
menuText R TreeFileFill "Заполнить файл кеша" 0 \
  {Заполнить файл кеша общими дебютными позициями}
menuText R TreeFileBest "Список лучших партий" 1 {Показать дерево списка лучших партий}
menuText R TreeFileGraph "Окно диаграммы" 0 {Показать диаграмму для ветви этого дерева}
menuText R TreeFileCopy "Скопировать текст дерева в буфер" 1 \
  {Скопировать статистику дерева в буфер}
menuText R TreeFileClose "Закрыть окно дерева" 4 {Закрыть окно дерева}
menuText R TreeMask "Маска" 0
menuText R TreeMaskNew "Новая" 0 {Новая маска}
menuText R TreeMaskOpen "Открыть" 0 {Открыть маску}
menuText R TreeMaskOpenRecent "Открыть последнюю" 0 {Открыть последнюю маску}
menuText R TreeMaskSave "Сохранить" 0 {Сохранить маску}
menuText R TreeMaskClose "Закрыть" 0 {Закрыть маску}
menuText R TreeMaskFillWithGame "Наполнить партией" 0 {Наполняет маску партией}
menuText R TreeMaskFillWithBase "Наполнить базой" 0 {Наполняет маску всеми партиями из базы}
menuText R TreeMaskInfo "Информация" 0 {Показать статистику текущей маски}
menuText R TreeMaskDisplay "Показать карту маски" 0 {Показывает данные маски в древовидной форме}
menuText R TreeMaskSearch "Поиск" 0 {Поиск в текущей маске}
menuText R TreeSort "Сортировка" 0
menuText R TreeSortAlpha "Алфавитная" 0
menuText R TreeSortECO "По коду ECO" 3
menuText R TreeSortFreq "По частоте" 3
menuText R TreeSortScore "По результату" 3
menuText R TreeOpt "Установки" 0
menuText R TreeOptSlowmode "Медленный режим" 0 {Медленный режим обновлений (большая точность)}
menuText R TreeOptFastmode "Быстрый режим" 0 {Быстрый режим обновлений (без перестановки ходов)}
menuText R TreeOptFastAndSlowmode "Быстрый и медленный режим" 0 {Быстрый, а потом медленный режим обновлений}
menuText R TreeOptStartStop "Автообновление" 0 {Переключает автообновление в окне дерева}
menuText R TreeOptLock "Блокировать" 0 {(Раз)блокировать дерево для текущей базы}
menuText R TreeOptAutoLoadMask "Автозагрузка последней маски" 0 \
  {Автоматически открывать последнюю использованную маску при открытии окна дерева}
menuText R TreeOptTraining "Тренировка" 0 {Включить/выключить режим тренировки}
menuText R TreeOptDepth "Глубина перемещения" 0 {Количество полуходов для отображения в дереве (1-4)}
menuText R TreeOptAutosave "Автосохранение файла кеша" 0 \
  {Автосохранение файла кеша, когда закрывается окно дерева}
menuText R TreeHelp "Помощь" 0
menuText R TreeHelpTree "Помощь по дереву" 0
menuText R TreeHelpIndex "Индекс помощи" 0
menuText R TreeFindGames "Найти партии с аннотацией" 0 {Составить список партий, где этот ход был сыгран с аннотацией}
translate R SaveCache {Сохранить кеш}
translate R Training {Тренировка}
translate R PlayFromHere {Играй отсюда}
translate R PlayFromHereHelp {Двигатель отвечает, когда сначала достигается предел времени или глубины. Ноль означает отсутствие ограничений для этого поля.}
translate R PlayFromHereLimit {Установите ограничение по времени и глубине}
translate R PlayFromHereBusy {Завершите текущий обзор или сначала завершите игру.}
translate R TreeTrainingEndOfLine {Достигнут конец строки.}
translate R TreeTrainingMoveNotInBase {Этого хода нет в базе данных.}
translate R LockTree {Блокировка}
translate R TreeDepth {Глубина дерева (половина хода):}
translate R TreeLocked {Заблокировано}
translate R TreeTimingSearch {поиск}
translate R TreeTimingStats {статистика}
translate R TreeBest {Лучший}
translate R TreeBestGames {Дерево лучших партий}
translate R TreeFindAnyAnn {любая аннотация}
translate R TreeFindStalePos {Текущая позиция больше не соответствует аннотированной позиции дерева.\nВернитесь к ней и попробуйте снова.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate R TreeTitleRow \
{Ход                           ECO       Частота     Счёт   СрЭло Прзв avLen СрГод  %ничьих  %Победить}
translate R TreeTotal {ИТОГ}
translate R TreeWindowTitle {Дерево}
translate R DoYouWantToSaveFirst {Вы хотите сохранить первым}
translate R AddToMask {Добавить в маску}
translate R RemoveFromMask {Удалить из маски}
translate R AddThisMoveToMask {Добавить этот ход в маску}
translate R SearchMask {Поиск в маске}
translate R DisplayMask {Показать маску}
translate R Nag {Nag код}
translate R Marker {Метка}
translate R Include {Включать}
translate R Exclude {Исключать}
translate R MainLine {Главный план}
translate R Bookmark {Закладка}
translate R NewLine {Новая строка}
translate R ToBeVerified {Проверять}
translate R ToTrain {Для тренировки}
translate R Dubious {Сомнительные}
translate R ToRemove {Для удаления}
translate R NoMarker {Без маркеров}
translate R ColorMarker {Цвет}
translate R WhiteMark {Белый}
translate R GreenMark {Зелёный}
translate R YellowMark {Жёлтый}
translate R BlueMark {Голубой}
translate R RedMark {Красный}
translate R CommentMove {Комментировать ход}
translate R CommentPosition {Комментировать позицию}
translate R AddMoveToMaskFirst {Добавить ход в маску первым}
translate R OpenAMaskFileFirst {Открыть первый файл маски}
translate R Positions {Позиции}
translate R Moves {Ходы}

# Finder window:
menuText R FinderFile "Файл" 0
menuText R FinderFileSubdirs "Смотреть в поддиректориях" 0
menuText R FinderFileClose "Закрыть поиск файлов" 0
menuText R FinderSort "Сортировка" 0
menuText R FinderSortType "Тип" 0
menuText R FinderSortSize "Размер" 0
menuText R FinderSortMod "Модифицировано" 0
menuText R FinderSortName "Имя" 0
menuText R FinderSortPath "Путь" 0
menuText R FinderTypes "Типы" 0
menuText R FinderTypesScid "База данных Scid" 0
menuText R FinderTypesOld "Старый формат базы данных Scid" 0
menuText R FinderTypesPGN "Файлы PGN" 0
menuText R FinderTypesEPD "Файлы EPD" 1
menuText R FinderTypesRep "Файлы репертуара" 6
menuText R FinderHelp "Помощь" 0
menuText R FinderHelpFinder "Помощь по поиску файлов" 0
menuText R FinderHelpIndex "Индекс помощи" 0
translate R FileFinder {Поиск файлов}
translate R FinderDir {Директория}
translate R FinderDirs {Директории}
translate R FinderFiles {Файлы}
translate R FinderUpDir {вверх}
translate R FinderCtxOpen {Открыть}
translate R FinderCtxBackup {Дублировать}
translate R FinderCtxCopy {Копировать}
translate R FinderCtxMove {Передвинуть}
translate R FinderCtxDelete {Удалить}

# Player finder:
menuText R PListFile "Файл" 0
menuText R PListFileUpdate "Обновить" 0
menuText R PListFileClose "Закрыть поиск игрока" 0
menuText R PListSort "Сортировка" 0
menuText R PListSortName "Имя" 0
menuText R PListSortElo "Рейтинг Эло" 0
menuText R PListSortGames "Партии" 0
menuText R PListSortOldest "Старейшая" 1
menuText R PListSortNewest "Новейшая" 0

# Tournament finder:
menuText R TmtFile "Файл" 0
menuText R TmtFileUpdate "Обновить" 0
menuText R TmtFileClose "Закрыть поиск турнира" 0
menuText R TmtSort "Сортировка" 0
menuText R TmtSortDate "Дата" 0
menuText R TmtSortPlayers "Игроки" 0
menuText R TmtSortGames "Партии" 0
menuText R TmtSortElo "Рейтинг Эло" 0
menuText R TmtSortSite "Место" 0
menuText R TmtSortEvent "Турнир" 0
menuText R TmtSortWinner "Победитель" 2
translate R TmtLimit "Границы списка"
translate R TmtMeanElo "Наименьшее значение рейтинга Эло"
translate R TmtNone "Ни одного турнира не найдено."

# Graph windows:
menuText R GraphFile "Файл" 0
menuText R GraphFileColor "Сохранить как цветной PostScript..." 14
menuText R GraphFileGrey "Сохранить как чёрно-белый PostScript..." 14
menuText R GraphFileClose "Закрыть окно" 6
menuText R GraphOptions "Параметры" 0
menuText R GraphOptionsWhite "Белые" 0
menuText R GraphOptionsBlack "Чёрные" 0
menuText R GraphOptionsBoth "Оба" 0
menuText R GraphOptionsPInfo "Игрок - информация об игроке" 0
menuText R GraphOptionsEloFile "ЭЛО из файла рейтинга" 0
menuText R GraphOptionsEloDB "ЭЛО из базы партий" 0
translate R GraphFilterTitle "График фильтров: процент игр, достигших позиции"
translate R GraphAbsFilterTitle "Диаграмма фильтра: частота на все партии"
translate R GraphWinPctTitle "График фильтров: процент побед (1-0 и 0-1) в текущей позиции по годам"
translate R ConfigureFilter {Настройка оси Х по годам, рейтингу и ходам}
translate R FilterEstimate "Оценка"
translate R TitleFilterGraph "scidCommunity: Диаграмма фильтра"
translate R WinPct "Победить %"
translate R GraphLine "Линейный график"
translate R GraphBar "Гистограмма"
translate R GraphPopup "Всплывающая доска"
translate R PgnVarClose {Закрыть все варианты}
translate R PgnVarOpen {Открыть все варианты}
translate R PgnEvaluate {Оценивать}
translate R PgnSaveEval {Сохранить оценку}
translate R PgnOptShort "Короткий (3-строчный) заголовок"
translate R PgnOptSymbols "Символические аннотации"
translate R PgnOptIndentC "Отступ комментариев"
translate R PgnOptIndentV "Варианты отступов"
translate R PgnOptColumn "Стиль столбца (один ход на строку)"
translate R PgnOptSpace "Пробел после номера хода"
translate R PgnOptStripMarks "Удалите коды цветных квадратов/стрелок"
translate R PgnOptBoldMainLine "Используйте жирный текст для перемещения по основной строке"
translate R PgnOptCenter "Центр текущего перемещения"

# Analysis window:
translate R AddAllVariations {Добавить все варианты}
translate R AddMove {Добавить ход}
translate R RemoveMove {Удалить перемещение}
translate R Annotate {Аннотация}
translate R FinishGame {Завершить партию}
translate R StartEngine {Запустить движок}
translate R LockEngine {Закрепить движок в этой позиции}
translate R AnalysisCommand {Команда анализа}
translate R PreviousChoices {Предыдущие выборы}
translate R AnnotateTime {Установить время между ходами в секундах}
translate R AnnotateAll {Для ходов обоих сторон}
translate R AnnotateWhite {Только для ходов белых}
translate R AnnotateBlack {Только для ходов чёрных}
translate R AnnotateBlundersOnlyScoreChange {Анализ отчёта ошибок, которые изменяли счёт от/до:}
translate R LowPriority {Низкий приоритет CPU}
translate R ConfigureInformant {Подсказчика}
translate R Informant!? {Ход подсказчика}
translate R Informant? {Плохой ход}
translate R Informant?? {Грубая ошибка}
translate R Informant?! {Сомнительный ход}
translate R Informant+= {У белых небольшое преимущество}
translate R Informant+/- {У белых умеренное преимущество}
translate R Informant+- {У белых решающее преимущество}
translate R Informant+-- {Партия считается выигранной}
translate R AnalysisAutoCommentTooltip {Создавайте комментарии ИИ для всей игры.}
translate R MoveLabelBest {Лучший}
translate R MoveLabelExcellent {Отличный}
translate R MoveLabelGood {Хороший}
translate R MoveLabelInaccuracy {Неточность}
translate R MoveLabelMistake {Ошибка}
translate R MoveLabelBlunder {Грубая ошибка}
translate R MoveLabelBrilliant {Блестящий}
translate R MoveLabelGreat {Превосходный}
translate R MoveLabelMiss {Упущенная возможность}
translate R MoveLabelForced {Вынужденный}
translate R MoveLabelBook {Теория}
translate R GameComment {Комментарий к игре}
translate R GameCommentTooltip {Сканируйте игру на предмет аннотированных ходов и сгенерируйте сводку AI.}
translate R ReviewGameButton {Разбор партии}
translate R ReviewGameButtonTooltip {Разбери каждый ход текущего варианта и оцени его}
translate R ReviewMoveButton {Комментарий к ходу}
translate R ReviewMoveButtonTooltip {Оцени сделанный ход и запиши его}
translate R ReviewSettings {Настройки разбора}
translate R ReviewSettingsTooltip {Configure the review settings}
translate R ToolsWhatThreat {В чём угроза?}
translate R ToolsWhatThreatTooltip {Спросить движок, чем угрожает сторона, которая делает ход}
translate R WhatThreatRunning {Анализ угроз уже идёт.}
translate R WhatThreatNoEngine {Движок не настроен. Выберите его в Инструменты -> Список движков или сначала откройте окно движка.}
translate R WhatThreatNoPosition {Нет позиции для просмотра.}
translate R WhatThreatNoMove {Здесь нет хода для комментария. Сначала перейдите к ходу в партии.}
translate R WhatThreatFailed {Не удалось запустить анализ угроз: %s}
translate R WhatThreatNothingForcing {У %s нет ничего форсирующего: ни один ход не выигрывает материал и не даёт шах.}
translate R ReviewVerifier {Проверяющий движок}
translate R ReviewVerifierOff {Выключено (без проверки)}
translate R ReviewVarLines {Варианты для записи}
translate R ReviewVarCp {Порог вариантов (cp)}
translate R ReviewReplaceMarks {Заменить противоречивые отметки и оценки}
translate R ReviewLabelsTab {Этикетки}
translate R ReviewLabelsIntro {Они выбирают, какие слова обзор записывает в комментарии к ходу игры (обзор игры, пакетные аннотации и комментарии к ходу); [%eval …] всегда пишется; отметки на доске не изменяются этими квадратами.}
translate R ReviewLabelDescBest {лучший ход, первый выбор двигателя}
translate R ReviewLabelDescExcellent {промах, потеряно менее 2% шансов на победу}
translate R ReviewLabelDescGood {промах, потеря 2–5% шансов на победу}
translate R ReviewLabelDescInaccuracy {ошибка, потерян шанс на выигрыш 5–10%}
translate R ReviewLabelDescMistake {ошибка, шанс на победу потерян 10–20%}
translate R ReviewLabelDescBlunder {ошибка, 20% или более шансов на выигрыш утеряны}
translate R ReviewLabelDescBrilliant {разумная жертва, верхний ход и еще не победа}
translate R ReviewLabelDescGreat {единственный ход, сохраняет игру или сохраняет проигранную позицию}
translate R ReviewLabelDescMiss {выигрышное преимущество выброшено}
translate R ReviewLabelDescForced {единственный допустимый ход, другой ход невозможен}
translate R ReviewLabelDescBook {ход книги, следует за первой книгой}
translate R ReviewMoveWait {Ждать глубину разбора}
translate R ReviewMovetime {Ограничение времени (ms)}
translate R ReviewCloudAdopted {%s from the cloud}
translate R ReviewCloudEval {Cloud pre-pass}
translate R ReviewEstimatedRating {оценка уровня игры (по этой партии)}
translate R ReviewOpeningMoves {Первые ходы}
translate R ReviewFromPreset {%s (из профиля движка)}
translate R ReviewProgress {Разбор позиции %s из %s}
translate R ReviewWaitForDepth {Ожидание глубины %s}
translate R ReviewFailed {Разбор не удался: %s}
translate R ReviewCoach {Текст тренера}
translate R ReviewCoachProgress {разметка %s из %s · текст %s из %s}
translate R ReviewCoachStreamWaiting {Жду ответа...}
translate R ReviewWriting {Запись обзора...}
translate R ReviewCoachSettings {Настройки тренера...}
translate R ReviewTab {Обзор}
translate R ReviewCoachTab {Тренер}
translate R CoachRequestCeilingLabel {Общий лимит времени (секунды):}
translate R CoachRequestCeilingHint {По истечении этого времени весь запрос останавливается, даже если он все еще отвечает. Отсутствие ограничений позволяет медленной модели завершать работу столько, сколько потребуется.}
translate R CoachCeilingNoLimit {Без ограничений}
translate R CoachIdleTimeoutLabel {Отказаться после отсутствия ответа в течение (минут):}
translate R CoachIdleTimeoutHint {Если в течение этого количества минут данные не поступают, запрос останавливается и повторяется (0 отключает его). Общий лимит времени, указанный выше, все еще может остановить ответ, который все еще поступает.}
translate R CoachEffortLabel {Рассуждающее усилие:}
translate R CoachEffortOllamaHint {Идеи Олламы для этой модели.}
translate R CoachEffortOllamaUnreadHint {Элементы управления мышлением модели невозможно было прочитать; true или false отправляется в качестве настройки мышления Олламы.}
translate R CoachEffortOpenAIHint {Значения, которые эта конечная точка принимает для этой модели. Значение, которое он не принимает, может привести к сбою запроса.}
translate R CoachEffortOpenAIUnknownHint {Эта конечная точка не объявляет свои уровни рассуждения; это общие имена, а не гарантированный список.}
translate R CoachEffortPGSHint {Отправляется как Reasoning_effort. модель по умолчанию ничего не отправляет; никто не отключает мышление там, где его поддерживает модель, а более высокие уровни требуют большего мышления.}
translate R CoachEffortPGSThinkOff {Задокументировано для этой модели: она не думает по умолчанию; выберите высокий или максимальный, чтобы включить мышление.}
translate R CoachEffortPGSThinkOn {Задокументировано для этой модели: думает по умолчанию; выберите «Нет», чтобы получить быстрый и прямой ответ.}
translate R CoachThinkingLevelLabel {Уровень мышления:}
translate R CoachThinkingBudgetLabel {Продуманный бюджет:}
translate R CoachEffortGeminiLevelHint {Сколько модель может подумать, прежде чем ответить.}
translate R CoachEffortGeminiBudgetHint {Токены, которые модель может потратить на размышления, или 0, чтобы отключить мышление, если модель это позволяет.}
translate R CoachEffortDeepSeekHint {Обоснование этого запроса со стороны DeepSeek.}
translate R CoachModelsLoading {Загрузка моделей...}
translate R CoachModelsNeedKey {Сначала введите ключ API, чтобы загрузить список моделей.}
translate R CoachModelsNeedEndpoint {Сначала введите конечную точку, чтобы загрузить список моделей.}
translate R CoachModelsFailed {Не удалось загрузить список моделей из}
translate R CoachPresetLabel {Предустановка:}
translate R CoachPresetSaveAs {Сохранить как...}
translate R CoachPresetUpdate {Обновлять}
translate R CoachPresetDelete {Удалить}
translate R CoachPresetName {Имя предустановки:}
translate R CoachPresetSaveTitle {Сохранить пресет}
translate R ReviewCoachNoModel {Текст тренера включён, но модель не настроена. Откройте настройки обзора и выберите вкладку Coach, чтобы выбрать провайдера и модель.}
translate R ReviewCoachKept {Обзор отменён: сохранено %s из %s заметок тренера.}
translate R ReviewCoachFailed {Проза тренера: %s из %s ответов не удалось; %s вернулся с прозой. Первая ошибка была: %s}
translate R ReviewCoachDiscarded {Обзор завершён, но текст тренера отброшен: во время работы модели была открыта другая партия.}
translate R ReviewCoachSummaryLabel {Краткое содержание}
translate R ReviewCoachLevelLabel {Уровень}
translate R ReviewCoachOpeningLabel {Открытие}
translate R ReviewCoachOpeningPhase {Фаза открытия}
translate R ReviewCoachMiddlegamePhase {Фаза миттельшпиля}
translate R ReviewCoachEndgamePhase {Фаза эндшпиля}
translate R ReviewCoachPhase {ходы %d-%d - точность W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate R ReviewReportMarker {Обзор игры}
translate R ReviewReportSide {%s: точность %s%%, ACPL %d}
translate R ReviewReportKeyMoments {Ключевые моменты: %s}
translate R ReviewReportPhases {Фазы: %s}
translate R ReviewReportPhase {%s перемещает %d-%d (%s %.1f / %s %.1f)}
translate R ReviewReportOpening {открытие}
translate R ReviewReportMiddlegame {миттельшпиль}
translate R ReviewReportEndgame {эндшпиль}
translate R TimeMs {Время (мс)}


# Book window
translate R Book {Книга}
translate R OtherBookMoves {Книга соперника}
translate R OtherBookMovesTooltip {Ходы, к которым противник имеет ответ}
translate R Alphabetical {Алфавитный}
translate R BookCount {Книги}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate R ObrBookMove {Двигаться}
translate R ObrBookGames {Игры}
translate R ObrBookFrequency {Частота}
translate R ObrBookScore {Счет}
translate R ObrBookWDB {Вт/Д/Б%}
translate R ObrBookElo {Эло}
translate R ObrBookPerf {Перф}
translate R ObrBookNoStats {(нет статистики)}
translate R ObrBookDetail {%s %d игры (частота %.1f%%): +%d =%d -%d (Белый/Ничья/Черный) оценка %.1f%% Эло %s Перф %s цвет %s флаги 0x%02X}
translate R ObrColourRed {красный}
translate R ObrColourBlue {синий}
translate R ObrColourGreen {зеленый}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate R CtgChooseSource {Выберите книгу CTG (.ctg): ее файлы .cto и .ctb должны находиться в одной папке.}
translate R CtgChooseDest {Выберите, где сохранить книгу ОБР (.obr)}
translate R CtgConverting {Преобразование}
translate R CtgConvertDone {Книга сохранена:}

# Configure Engines dialog:
translate R EngineList {Настройка движков}
translate R EngineName {Название}
translate R EngineCmd {Команда}
translate R EngineArgs {Параметры}
translate R EngineLimits {Ограничения}
translate R EngineLimitsHint {Пустое поле — без ограничения.}
translate R EngineLimitsInvalid {Глубина должна быть 1-500, а ограничение времени 1-3600000 мс; пустое поле — без ограничения.}
translate R EngineDir {Директория}
translate R EngineElo {Эло}
translate R EngineTime {Дата}
translate R EngineNew {Новый}
translate R EngineEdit {Редактор}
translate R EngineRequired {Поля, отмеченные жирным шрифтом, заполнять обязательно, остальные - по желанию}
translate R EngineNameInUse {Движок с именем %s уже существует. Сохранить этот как %s?}
translate R EngineProtocol {Протокол связи}
translate R EngineNotation {Обозначения ходов}
translate R EngineFlipEvaluation {Перевернуть оценку роста}
translate R EngineShowLog {Показать журнал связи}
translate R EboardGuideReplay {Электронная доска: управляемый повтор}
translate R EboardGuideReplayTip {Как только вы сделаете ход, загорится доска и перейдите к следующему ходу игры.}
translate R EboardGuidePause {Электронная доска: пауза перед следующим ходом (секунды)}
translate R EboardGuidePauseTip {Время подумать после того, как вы сделаете ход, прежде чем доска зажжет следующий ход.}
translate R EboardGuidePauseAnnotated {Электронная доска: останавливайтесь на аннотированных ходах}
translate R EboardGuidePauseAnnotatedTip {Если ход имеет комментарий или знак аннотации (!!, !, !?, ?!, ?, ??), дождитесь нажатия кнопки «Вперед», прежде чем загораться следующий ход.}
translate R EngineNetworkd {Принимать удаленные подключения}
translate R EngineSelect {Выберите настоящий движок}
translate R EngineAddLocal {Добавить локальный движок}
translate R EngineAddRemote {Добавить удаленный двигатель}
translate R EngineReload {Перезагрузить текущий движок}
translate R EngineClone {Создать действующую движку}
translate R EngineDuplicate {Дублировать}
translate R EngineDelete {Удалить текущий движок}
translate R EngineOpenWindow {Открыть окно двигателя}
translate R EngineShortcut {Ярлык}
translate R EngineShortcutNone {Никто}
translate R EngineShortcutWindow {Окно %s (%s)}
translate R EngineShortcutKeys {Сочетания клавиш}
translate R EngineShortcutKeysHelp {Выберите ключ, который запускает каждое окно двигателя. Нажмите «Изменить...», затем нужную комбинацию клавиш. Ключ, уже используемый другой командой, отклоняется.}
translate R EngineShortcutChange {Изменять...}
translate R EngineShortcutReset {Сброс на F2 и F3.}
translate R EngineShortcutPress {Нажмите новую комбинацию клавиш для окна Engine %s.\nEscape отменяет.}
translate R EngineShortcutInUse {Ключ %s уже используется другой командой. Выберите другой.}
translate R EngineShortcutUnsafe {Выберите функциональную клавишу или комбинацию клавиш, включающую Ctrl, Alt или Command.}
translate R EngineShortcutReserved {Этот ключ зарезервирован операционной системой или редактированием текста. Выберите другой.}

# PGN window menus:
menuText R PgnFile "Файл" 0
menuText R PgnFileCopy "Скопировать игру в буфер обмена" 0
menuText R PgnFilePrint "Печатать в файл..." 0
menuText R PgnFileClose "Закрыть окно PGN" 0
menuText R PgnOpt "Отображение" 0
menuText R PgnOptColor "Цветное отображение" 0
menuText R PgnOptShort "Короткий (трёхстрочный) заголовок" 0
menuText R PgnOptSymbols "Символьная аннотация" 0
menuText R PgnOptIndentC "Комментарии с отступом" 2
menuText R PgnOptIndentV "Варианты с отступом" 0
menuText R PgnOptColumn "В колонку (один ход на строку)" 4
menuText R PgnOptSpace "Пробел после номера хода" 0
menuText R PgnOptStripMarks "Удалить коды цветных полей/стрелок" 0
menuText R PgnOptBoldMainLine "Использовать жирный шрифт для ходов главного плана" 4
menuText R PgnOptCenter "Центр текущего перемещения" 7
menuText R PgnColor "Цвета" 0
menuText R PgnColorHeader "Заголовок..." 0
menuText R PgnColorAnno "Аннотация..." 0
menuText R PgnColorComments "Комментарии..." 0
menuText R PgnColorVars "Варианты..." 0
menuText R PgnColorBackground "Фон..." 0
menuText R PgnColorMain "Главный план..." 0
menuText R PgnColorCurrent "Фон текущего хода..." 1
menuText R PgnHelp "Помощь" 0
menuText R PgnHelpPgn "Помощь по PGN" 0
menuText R PgnHelpIndex "Индекс" 0
translate R PgnWindowTitle {Нотация - партия %u}

# Notation pane (PGN window) button tooltips:
translate R TBLookupTooltip {Поиск в базе таблиц на Lichess}
translate R LichessEvalTooltip {Оценка облака Lichess для текущей позиции}
translate R LichessUploadTooltip {Загрузите игру на Lichess.org.}
translate R ChessComTooltip {Открытая партия на доске анализа Chess.com}
translate R ChessDBTooltip {Открыть текущую позицию в ChessDB.cn}
translate R LichessOpenExTooltip {Lichess Opening Explorer для текущей позиции}
translate R LichessMonitorTooltip {Пауза/возобновление текущих обновлений}

# Crosstable window menus:
menuText R CrosstabFile "Файл" 0
menuText R CrosstabFileText "Печатать в текстовый файл..." 11
menuText R CrosstabFileHtml "Печатать в HTML файл..." 11
menuText R CrosstabFileClose "Закрыть окно турнирной таблицы" 0
menuText R CrosstabEdit "Редактор" 0
menuText R CrosstabEditEvent "Турнир" 0
menuText R CrosstabEditSite "Место" 0
menuText R CrosstabEditDate "Дата" 0
menuText R CrosstabOpt "Отображение" 0
menuText R CrosstabOptAll "Все против всех" 0
menuText R CrosstabOptSwiss "Швейцарская система" 0
menuText R CrosstabOptKnockout "На вылет" 0
menuText R CrosstabOptAuto "Авто" 0
menuText R CrosstabOptAges "Возраст в годах" 2
menuText R CrosstabOptNats "Национальность" 2
menuText R CrosstabOptRatings "Рейтинг" 0
menuText R CrosstabOptTitles "Титул" 0
menuText R CrosstabOptBreaks "Счёт тай-брейков" 0
menuText R CrosstabOptDeleted "Включить удалённые партии" 1
menuText R CrosstabOptColors "Цвета (только для швейцарской системы)" 0
menuText R CrosstabOptColumnNumbers "Цифровые колонки (только для всех против всех)" 2
menuText R CrosstabOptGroup "Групповой счёт" 0
menuText R CrosstabSort "Сортировка" 0
menuText R CrosstabSortName "Имя" 0
menuText R CrosstabSortRating "Рейтинг" 0
menuText R CrosstabSortScore "Счёт" 0
menuText R CrosstabColor "Цвет" 0
menuText R CrosstabColorPlain "Обычный текст" 0
menuText R CrosstabColorHyper "Гипертекст" 0
menuText R CrosstabHelp "Помощь" 0
menuText R CrosstabHelpCross "Помощь по турнирной таблице" 0
menuText R CrosstabHelpIndex "Индекс помощи" 0
translate R SetFilter {Установить фильтр}
translate R AddToFilter {Добавить к фильтру}
translate R Swiss {Швейцарская система}
translate R Category {Категория}

# Opening report window menus:
menuText R OprepFile "Файл" 0
menuText R OprepFileText "Печатать в текстовый файл..." 11
menuText R OprepFileHtml "Печатать в HTML файл..." 11
menuText R OprepFileOptions "Установки..." 0
menuText R OprepFileClose "Закрыть окно дебютов" 0
menuText R OprepFavorites "Избранные" 1
menuText R OprepFavoritesAdd "Добавить отчёт..." 0
menuText R OprepFavoritesEdit "Редактировать отчёт по избранным..." 0
menuText R OprepFavoritesGenerate "Создать отчёты..." 0
menuText R OprepHelp "Помощь" 0
menuText R OprepHelpReport "Помощь по дебютным отчётам" 0
menuText R OprepHelpIndex "Индекс помощи" 0

# Header search:
translate R HeaderSearch {Поиск по заголовку}
translate R EndSideToMove {Перебраться на ту сторону в конце игры}
translate R GamesWithNoECO {Партии без ECO?}
translate R GameLength {Длина партии}
translate R FindGamesWith {Найти партии с флагами}
translate R StdStart {Нестандартный дебют}
translate R Promotions {Продвижения}
translate R Variations {Вариации}
translate R Annotations {Аннотации}
translate R DeleteFlag {Удалить флаг}
translate R WhiteOpFlag {Дебют белых}
translate R BlackOpFlag {Дебют чёрных}
translate R MiddlegameFlag {Миттельшпиль}
translate R EndgameFlag {Эндшпиль}
translate R NoveltyFlag {Новинка}
translate R PawnFlag {Пешечная структура}
translate R TacticsFlag {Тактика}
translate R QsideFlag {Игра на ферзевом фланге}
translate R KsideFlag {Игра на королевском фланге}
translate R BrilliancyFlag {Великолепно}
translate R BlunderFlag {Ошибка}
translate R UserFlag {Пользователь}
translate R PgnContains {Текст PGN}
translate R PgnTag {Ярлык}
translate R TagContains {содержит}
translate R TagValuesTip {Перечислите все значения этого тега (например, всех аннотаторов) и количество игр каждого из них.}
translate R TagValuesNone {Ни одна игра не имеет тега «%s».}
translate R TagValuesTotal {%1$s имена, %2$s игры}
translate R EcoCodesTotal {%1$s коды, %2$s игры}
translate R TagValuesWritten {С текстом}
translate R TagValuesReplaceTip {Выберите одно или несколько имен в списке и замените их этим.}
translate R TagValuesConfirm {Изменить тег «%1$s» игр %2$s на «%3$s»?}
translate R Variant {Вариант}
translate R Annotator {Комментатор}
translate R Cmnts {Только комментированные партии}

# Game list window:
translate R GlistNumber {Номер}
translate R GlistWhite {Белые}
translate R GlistBlack {Чёрные}
translate R GlistWElo {Б-Эло}
translate R GlistBElo {Ч-Эло}
translate R GlistEvent {Турнир}
translate R GlistSite {Место}
translate R GlistRound {Раунд}
translate R GlistDate {Дата}
translate R GlistYear {Год}
translate R GlistEDate {Дата турнира}
translate R GlistResult {Результат}
translate R GlistLength {Длина}
translate R GlistCountry {Страна}
translate R GlistECO {ECO}
translate R GlistOpening {Дебют}
translate R GlistEndMaterial {Конечный материал}
translate R GlistDeleted {Удалённые}
translate R GlistFlags {Флаги}
translate R GlistVars {Варианты}
translate R GlistComments {Комментарии}
translate R GlistAnnos {Аннотации}
translate R GlistStart {Старт}
translate R GlistGameNumber {Номер партии}
translate R GlistAverageElo {Средний рейтинг Эло}
translate R GlistRating {Рейтинг}
translate R GlistFindText {Найти текст}
translate R GlistMoveField {Ходы}
translate R GlistEditField {Конфигурация}
translate R GlistAddField {Добавить}
translate R GlistDeleteField {Удалить}
translate R GlistWidth {Ширина}
translate R GlistAlign {Выравнивание}
translate R GlistAlignL {Выравнивание: слева}
translate R GlistAlignR {Выравнивание: справа}
translate R GlistAlignC {Выравнивание: по центру}
translate R GlistColor {Цвет}
translate R GlistSep {Разделитель}
translate R GlistCurrentSep {-- Текущий --}
translate R GlistNewSort {Новый}
translate R GlistAddToSort {Добавить}

# base sorting
translate R GsortSort {Сортировка...}
translate R GsortDate {Дата}
translate R GsortYear {Год}
translate R GsortEvent {Событие}
translate R GsortSite {Местоположение}
translate R GsortRound {Раунд}
translate R GsortWhiteName {Имя белого игрока}
translate R GsortBlackName {Имя чёрного игрока}
translate R GsortECO {ECO}
translate R GsortResult {Результат}
translate R GsortMoveCount {Число ходов}
translate R GsortAverageElo {Средний рейтинг Эло}
translate R GsortCountry {Страна}
translate R GsortDeleted {Удалённые}
translate R GsortEventDate {Дата турнира}
translate R GsortWhiteElo {Рейтинг белого игрока}
translate R GsortBlackElo {Рейтинг чёрного игрока}
translate R GsortComments {Комментарии}
translate R GsortVariations {Варианты}
translate R GsortNAGs {NAG'и}
translate R GsortAscending {Восходящие}
translate R GsortDescending {Нисходящие}
translate R GsortAdd {Добавить}
translate R GsortStore {Сохранить}
translate R GsortLoad {Загрузить}

# menu shown with right mouse button down on game list.
translate R GlistRemoveSelectedFromFilter {Удалить выбранные игры из фильтра}
translate R GlistExportSelected {Экспортировать выбранные игры...}
translate R GlistRemoveThisGameFromFilter  {Удалить эту партию из фильтра}
translate R GlistRemoveGameAndAboveFromFilter  {Удалить партию (и все другие выше неё) из фильтра}
translate R GlistRemoveGameAndBelowFromFilter  {Удалить партию (и все другие ниже неё) из фильтра}
translate R GlistDeleteGame {(Восстановить) удалить эту партию}
translate R GlistDeleteAllGames {Удалить все партии из фильтра}
translate R GlistUndeleteAllGames {Восстановить все партии в фильтре}
translate R GlistMergeGameInBase {Объединить партию из другой базы}

# Maintenance window:
translate R DatabaseName {Название базы данных:}
translate R TypeIcon {Тип иконки:}
translate R NumOfGames {Партии:}
translate R NumDeletedGames {Удаленные партии:}
translate R NumFilterGames {Партии в фильтре:}
translate R YearRange {Диапазон годов:}
translate R RatingRange {Диапазон рейтинга:}
translate R Description {Описание}
translate R Flag {Флаг}
translate R CustomFlags {Нестандартные флаги}
translate R DeleteCurrent {Удалить текущую партию}
translate R DeleteFilter {Удалить фильтрованные партии}
translate R DeleteAll {Удалить все партии}
translate R UndeleteCurrent {Восстановить текущую партию}
translate R UndeleteFilter {Восстановить фильтрованные партии}
translate R UndeleteAll {Восстановить все партии}
translate R DeleteTwins {Удалить двойные партии}
translate R MarkCurrent {Отметить текущую партию}
translate R MarkFilter {Отметить фильтрованные партии}
translate R MarkAll {Отметить все партии}
translate R UnmarkCurrent {Снять отметку с текущей партии}
translate R UnmarkFilter {Снять отметку с фильтрованных партий}
translate R UnmarkAll {Снять отметку со всех партий}
translate R Spellchecking {Проверка правописания}
translate R Players {Игроки}
translate R Events {Турниры}
translate R Sites {Место}
translate R Rounds {Раунды}
translate R DatabaseOps {Операции с базой данных}
translate R ReclassifyGames {Партии с классифицированным ECO}
translate R CompactDatabase {Сжать базу данных}
translate R SortDatabase {Сортировать базу данных}
translate R AddEloRatings {Добавить рейтинги Эло}
translate R AutoloadGame {Автозагрузка номера партии}
translate R StripTags {Удалить теги PGN}
translate R StripTag {Удалить теги}
translate R Cleaner {Чистильщик}
translate R CleanerHelp {
Чистильщик Scid произведёт над текущей базой данных все обслуживающие действия, которые вы выбрали в списке ниже.

Текущие установки классификации ECO и двойные диалоги удаления будут применены, если вы выберите эти функции.
}
translate R CleanerConfirm {
Если режим чистильщика стартовал, он не может быть прерван!

Это может занять много времени на большой базе данных, в зависимости от функций, которые вы выбрали, и их текущих установок.

Вы уверены, что хотите начать обслуживание функций, которые вы выбрали?
}
# Twinchecker
translate R TwinCheckUndelete {сбросить; "u" восстанавливает оба)}
translate R TwinCheckprevPair {Предыдущая пара}
translate R TwinChecknextPair {Следующая пара}
translate R TwinChecker {scidCommunity: Контролёр партий-дубликатов}
translate R TwinCheckTournament {Партий в турнире:}
translate R TwinCheckNoTwin {Нет дубликатов}
translate R TwinCheckNoTwinfound {Для этой партии не найдено дубликатов.\nДля показа дубликатов с использованием этого окна, вы должны вначале использовать функцию "Удалить партии-дубликаты...".}
translate R TwinCheckTag {Распределённые признаки...}
translate R TwinCheckFound1 {Scid нашёл $result партий-дубликатов}
translate R TwinCheckFound2 { и установил для них флаги для удаления}
translate R TwinCheckNoDelete {В этой базе данных нет партий для удаления.}
translate R TwinCriteria1 { Ваши настройки для поиска дубликатов могут потенциально привести\nк тому, что разные партии с похожими ходами могут быть помечены, как дубликаты.}
translate R TwinCriteria2 {Рекомендуется в том случае, когда вы выбираете "Нет" для "одинаковых ходов", вы должны выбрать "Да" для настроек цветов, турниров, местоположений, раундов, годов и месяцев.\nХотите ли вы продолжить и удалить дубликаты в любом случае?}
translate R TwinCriteria3 {Рекомендуется в том случае, когда вы выбираете "Да" минимум для двух настроек "тоже местоположение", "тот же раунд" и "тот же год".\nХотите ли вы продолжить и удалить дубликаты в любом случае?}
translate R TwinCriteriaConfirm {scidCommunity: Подтвердить настройки партий-дубликатов}
translate R TwinChangeTag "Изменение тегов следующих партий:\n\n"
translate R AllocRatingDescription "Эта команда использует текущий файл коррекции для добавления рейтинга Эло к партиям в этой базе данных. Везде, где игрок не имел текущий рейтинг хотя его/её рейтинг в той партии описан в файле коррекции, рейтинг будет добавлен."
translate R RatingOverride "Перезаписать существующие ненулевые рейтинги?"
translate R AddRatings "Добавить рейтинг в:"
translate R AddedRatings {Scid добавил $r рейтингов Эло в $g партий.}

#Bookmark editor
translate R NewSubmenu "Новое вложенное меню"

# Comment editor:
translate R AnnotationSymbols  {Символы аннотации:}
translate R NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate R Comment {Комментарии:}
translate R Format {Формат}
translate R Bold {Смелый}
translate R Italic {Курсив}
translate R Underline {Подчеркнуть}
translate R TextColor {Цвет текста...}
translate R CommentDefaultColor {Цвет комментариев по умолчанию...}
translate R CommentFont {Шрифт...}
translate R RemoveFormatting {Удалить форматирование}
translate R Family {Семья}
translate R Size {Размер}
translate R FontSizeWarning {Размер шрифта должен быть положительным целым числом.}
translate R Green {Зеленый}
translate R Blue {Синий}
translate R Red {Красный}
translate R Brown {Коричневый}
translate R CustomColor {Пользовательский цвет...}
translate R InsertMark {Вставить закладку}
translate R InsertMarkHelp {
Вставить/удалить метку: Выбор цвета, типа, поля.
Вставить/удалить указатель: Правый клик по двум полям.
}

# Nag buttons in comment editor:
translate R GoodMove {Хороший ход}
translate R PoorMove {Плохой ход}
translate R ExcellentMove {Отличный ход}
translate R Blunder {Грубая ошибка}
translate R InterestingMove {Интересный ход}
translate R DubiousMove {Сомнительный ход}
translate R WhiteDecisiveAdvantage {Белые имеют решающее преимущество}
translate R BlackDecisiveAdvantage {Чёрные имеют решающее преимущество}
translate R WhiteClearAdvantage {Белые имеют чистое преимущество}
translate R BlackClearAdvantage {Чёрное имеют чистое преимущество}
translate R WhiteSlightAdvantage {Белые имеют малое преимущество}
translate R BlackSlightAdvantage {Чёрные имеют малое преимущество}
translate R WhiteCrushing {У белого сокрушительное преимущество}
translate R BlackCrushing {У черных сокрушительное преимущество}
translate R Equality {Равенство}
translate R Unclear {Непонятно}
translate R Diagram {Диаграмма}
translate R OnlyMove {Только двигаться}
translate R ActiveEquality {Равные шансы, активная позиция}
translate R WhiteInitiative {У белых инициатива}
translate R BlackInitiative {черные имеют инициативу}
translate R WhiteAttack {У белых есть атака}
translate R BlackAttack {У черных есть атака}
translate R BetterIs {Лучше}
translate R WorseMove {Худший ход}
translate R EquivalentMove {Эквивалентный ход}

# Board search:
translate R BoardSearch {Поиск позиции}
translate R FilterOperation {Действия над текущим фильтром:}
translate R SearchAllOpenDatabases {Все открытые базы данных}
translate R SearchAllSkipped {Поиск остановился после ошибки. %d открытые базы данных не были найдены.}

# Choosing the databases a search runs on:
translate R SelectDatabases {Базы данных}
translate R DBSelectTitle {Базы данных для поиска}
translate R SelectDBPreset {Предустановка:}
translate R DBColumnName {Имя}
translate R DBColumnStatus {Статус}
translate R DBColumnGames {Игры}
translate R DBColumnMemory {Память}
translate R DBColumnFile {Файл}
translate R DBColumnFolder {Папка}
translate R DBStatusOpen {Открыть #%s}
translate R DBStatusClosed {Не открыто}
translate R DBSelectNone {База данных не выбрана}
translate R DBSelectOne {%s (База данных %s)}
translate R DBSelectOneClosed {%s (не открыто)}
translate R DBSelectMany {Базы данных %s — %s не открыт}
translate R DBSelectPicked {%s выбран — %s не открыт}
translate R DBSelectSearchMany {Поиск по фильтрам баз данных %s.}
translate R DBSelectFailedOpen {%s база данных не может быть открыта и не выполняется поиск: %s}
translate R DBSelectSets {Просмотры}
translate R DBSelectSetsHint {Представление результатов одного поиска по стандартным базам данных. Снова выполните поиск внутри него, чтобы уточнить его.}
translate R DBSelectSet {Вид}
translate R DBSelectSetUse {Искать это представление}
translate R DBSelectSetClose {Закрыть вид}
translate R MergedListTitle {Единый список игр}
translate R MergedViewTitle {Посмотреть %s}
translate R MergedPrev {Предыдущая страница}
translate R MergedNext {Следующая страница}
translate R MergedStatus {%s базы данных, %s игры; показываю %s}
translate R Number {Число}
translate R MergedCopyPgn {Копирование игр в формате PGN}
translate R MergedOneList {Один список по умолчанию}
translate R MergedDatabases {Базы данных (%s)}
translate R MergedPagerAuto {Авто (%s строка)}
translate R MergedPagerAll {Все игры}
translate R MergedPagerCustom {Пользовательский… %s}
translate R MergedPagerCustomAsk {Обычай…}
translate R MergedPagerRows {Игра на странице:}
translate R MergedPagerPage {Страница %s из %s}
translate R MergedMembersTitle {Базы данных}
translate R MergedMembersAdd {Добавить исходные данные…}
translate R MergedMembersRemove {Удалять}
translate R MergedNoSet {Данное представление не является результатом поиска, поэтому в нем нет базы данных для редактирования.}
translate R MergedChainGone {Поиски, создавшие это представление, недоступны, поэтому ресурсы данных невозможны и приводят к такому же результату.}
translate R MergedReplay {Применение определения к %s}
translate R MergedStaleDatabase {База данных в этом списке была закрыта. Выполните поиск еще раз, чтобы обновить список.}
translate R MergedFlagFailed {Не удалось изменить %s из %s игры: %s}
translate R SearchSetName {Посмотреть %s · %s}
translate R DBPresetReplace {Пресет с таким названием существует — его заменит сохранение.}
translate R DBPresetHint {Предварительно заполнено из выбранных баз данных; отредактируйте имя, чтобы сохранить второй пресет в той же базе данных.}
translate R DBPresetDelete {Удалить пресет "%s"?}
translate R SearchResultGone {Партия, из которой получен этот результат, больше не находится в этой базе.}
translate R FilterAnd {И (ограничивающий фильтр)}
translate R FilterOr {ИЛИ (добавить к фильтру)}
translate R FilterIgnore {ИГНОРИРОВАТЬ (сбросить фильтр)}
translate R FilterInvert {Инвертировать}
translate R SearchType {Тип поиска:}
translate R SearchBoardExact {Точная позиция (все фигуры на тех же полях)}
translate R SearchBoardPawns {Пешки (тот же материал, все пешки на тех же полях)}
translate R SearchBoardFiles {Ряды (тот же материал, все пешки на тех же рядах)}
translate R SearchBoardAny {Любая (тот же материал, пешки и фигуры в любом месте)}
translate R SearchInRefDatabase { Поиск в базе }
translate R LookInVars {Посмотреть в вариантах}

# Moves search:
translate R MovesSearchHint {SAN перемещается по порядку, например. e4 e5 Кf3. "?" соответствует любому отдельному ходу.}
translate R LastMoveIsMate {Последний ход - приятель}

# Material search:
translate R MaterialSearch {Поиск материала}
translate R Material {Материал}
translate R Patterns {Образцы}
translate R Zero {Ноль}
translate R Any {Любой}
translate R CurrentBoard {Текущая позиция}
translate R CommonEndings {Простые эндшпили}
translate R CommonPatterns {Простые образцы}
translate R MaterialDiff {Материальная разница}
translate R squares {поля}
translate R SameColor {Тот же цвет}
translate R OppColor {Противоположный цвет}
translate R Either {Или}
translate R MoveNumberRange {Диапазон номеров ходов}
translate R MatchForAtLeast {Совпадает по крайней мере}
translate R HalfMoves {полуходов}

# Common endings in material search:
translate R EndingPawns {Пешечные эндшпили}
translate R EndingRookVsPawns {Ладья против пешки}
translate R EndingRookPawnVsRook {Ладья и одна пешка против ладьи}
translate R EndingRookPawnsVsRook {Ладья и пешки против ладьи}
translate R EndingRooks {Ладейные эндшпили}
translate R EndingRooksPassedA {Эндшпили "Ладья против ладьи с проходной пешкой"}
translate R EndingRooksDouble {Эндшпили с двумя ладьями}
translate R EndingBishops {Эндшпили "Слон против слона"}
translate R EndingBishopVsKnight {Эндшпили "Слон против коня"}
translate R EndingKnights {Эндшпили "Конь против коня"}
translate R EndingQueens {Ферзёвые эндшпили}
translate R EndingQueenPawnVsQueen {Ферзь и одна пешка против ферзя}
translate R BishopPairVsKnightPair {Миттельшпиль "Два слона против двух коней"}

# Common patterns in material search:
translate R PatternWhiteIQP {Белые IQP}
translate R PatternWhiteIQPBreakE6 {Белые IQP: d4-d5 прорыв против e6}
translate R PatternWhiteIQPBreakC6 {Белые IQP: d4-d5 прорыв против c6}
translate R PatternBlackIQP {Чёрные IQP}
translate R PatternWhiteBlackIQP {Белые IQP против чёрных IQP}
translate R PatternCoupleC3D4 {Белые c3+d4 удерживают несколько пешек}
translate R PatternHangingC5D5 {Чёрные подвешивают пешки на c5 и d5}
translate R PatternMaroczy {Центр Мароци (с пешками на c4 и e4)}
translate R PatternRookSacC3 {Жертва ладьи на c3}
translate R PatternKc1Kg8 {Рокировка O-O-O против O-O (Kc1 против Kg8)}
translate R PatternKg1Kc8 {Рокировка O-O против O-O-O (Kg1 против Kc8)}
translate R PatternLightFian {Фианкеттирование на белых полях (слон g2 против слона b7)}
translate R PatternDarkFian {Фианкеттирование на чёрных полях (слон b2 против слона g7)}
translate R PatternFourFian {Четыре фианкеттирования (слоны на b2, g2, b7, g7)}

# Game saving:
translate R SaveExtraTagsHint {Дополнительные теги: (пример формата: Аннотатор «Ананд, В»)}
translate R Today {Сегодня}
translate R ClassifyGame {Классификационная игра}

# Setup position:
translate R EmptyBoard {Пустая доска}
translate R InitialBoard {Начальная позиция}
translate R Chess960Position: {Позиция Chess960 (0-959):}
translate R SideToMove {Очередь хода}
translate R MoveNumber {Номер хода}
translate R Castling {Рокировка}
translate R EnPassantFile {Файл проходов}
translate R ClearFen {Очистить FEN}
translate R PasteFen {Вставить FEN}

translate R SaveAndContinue {Сохранить и продолжить}
translate R DiscardChangesAndContinue {Отказаться от изменений\nи продолжить}
translate R GoBack {Отказаться от хода}

# Replace move dialog:
translate R ReplaceMove {Заменить ход}
translate R AddNewVar {Добавить новый вариант}
translate R NewMainLine {Новый главный план}
translate R ReplaceMoveMessage {Здесь уже есть ход.

Вы можете заменить его, уничтожив все ходы после него, или добавить ваш ход, как новый вариант.

(Вы можете избежать появления этого сообщения в будущем, выключив установку "Спросить перед заменой ходов" в меню "Настройки: Меню ходов".)}

# Make database read-only dialog:
translate R ReadOnlyDialog {Если вы сделаете эту базу данных только для чтения, то не будет позволено никаких изменений.
Партии не могут быть изменены или заменены, удалённые флаги не могут быть изменены.
Результаты любой сортировки и классификации ECO будут временными.

Вы можете легко сделать базу данных модифицируемой с помощью закрытия и перезагрузки.

Вы действительно желаете сделать эту базу данных только для чтения?}

# Clear game dialog:
translate R ClearGameDialog {Эта партия была изменена.

Вы действительно желаете продолжить, отменив все сделанные изменения?
}

# Exit dialog:
translate R ExitDialog {Вы действительно хотите выйти из Scid?}
translate R ExitUnsaved {Следующая база данных имеет не сохраненные изменённые партии. Если вы выйдите сейчас, изменения будут утеряны.}

# Import window:
translate R PasteCurrentGame {Вставить текущую партию}
translate R ImportHelp1 {Ввести или вставить партию в формате PGN в область выше.}
translate R ImportHelp2 {Все ошибки импортирования партии будут показаны здесь.}
translate R OverwriteExistingMoves {Перезаписать существующий ход?}

# ECO Browser:
translate R ECOAllSections {всех секций ECO}
translate R ECOSection {Секция ECO}
translate R ECOSummary {Суммарно для}
translate R ECOFrequency {Частота суб-кодов для}

# Opening Report:
translate R OprepReportFor {Отчет за}
translate R OprepTitle {Открыть отчёт}
translate R OprepReport {Отчёт}
translate R OprepGenerated {Генерированный}
translate R OprepStatsHist {Статистика и история}
translate R OprepStats {Статистика}
translate R OprepStatAll {Все отчётные партии}
translate R OprepStatBoth {Оба с рейтингом}
translate R OprepStatSince {С}
translate R OprepOldest {Старейшие партии}
translate R OprepNewest {Новейшие партии}
translate R OprepPopular {Текущие популярные}
translate R OprepFreqAll {Частота за все года: }
translate R OprepFreq1   {В последний год: }
translate R OprepFreq5   {В последние пять лет: }
translate R OprepFreq10  {В последние десять лет: }
translate R OprepEvery {один раз каждые %u партий}
translate R OprepUp {выше - %u%s из всех лет}
translate R OprepDown {ниже - %u%s из всех лет}
translate R OprepSame {нет изменений за все года}
translate R OprepMostFrequent {Наиболее частые игроки}
translate R OprepMostFrequentOpponents {Наиболее частые соперники}
translate R OprepRatingsPerf {Рейтинги и производительность}
translate R OprepAvgPerf {Средние рейтинги и производительность}
translate R OprepWRating {Рейтинг белых}
translate R OprepBRating {Рейтинг чёрных}
translate R OprepWPerf {Производительность белых}
translate R OprepBPerf {Производительность чёрных}
translate R OprepHighRating {Партии с наибольшим среднем рейтингом}
translate R OprepTrends {Результирующие тенденции}
translate R OprepResults {Результирующие длины и частоты}
translate R OprepLength {Длина партии}
translate R OprepFrequency {Частота}
translate R OprepWWins {Белые выиграли: }
translate R OprepBWins {Чёрные выиграли: }
translate R OprepDraws {Ничьи:      }
translate R OprepWholeDB {Вся база данных}
translate R OprepShortest {Самые короткие победы}
translate R OprepMovesThemes {Ходы и темы}
translate R OprepMoveOrders {Порядок ходов для достижения отчётной позиции}
translate R OprepMoveOrdersOne \
  {Найден только один порядок ходов для достижения отчётной позиции:}
translate R OprepMoveOrdersAll \
  {Найдено %u порядков ходов для достижения отчётной позиции:}
translate R OprepMoveOrdersMany \
  {Найдено %u порядков ходов для достижения отчётной позиции. Верхние %u:}
translate R OprepMovesFrom {Ходы из отчётной позиции}
translate R OprepMostFrequentEcoCodes {Наиболее частые ECO коды}
translate R OprepThemes {Позиционные темы}
translate R OprepThemeDescription {Частота темы в первых %u ходах каждой партии}
translate R OprepThemeSameCastling {Односторонняя рокировка}
translate R OprepThemeOppCastling {Противоположная рокировка}
translate R OprepThemeNoCastling {Оба короля не рокированы}
translate R OprepThemeKPawnStorm {Штурм королевскими пешками}
translate R OprepThemeQueenswap {Ферзевой размен}
translate R OprepThemeWIQP {Белые изолированны королевской пешкой}
translate R OprepThemeBIQP {Чёрные изолированны королевской пешкой}
translate R OprepThemeWP567 {Белые пешки на 5/6/7 горизонтали}
translate R OprepThemeBP234 {Чёрные пешки на 2/3/4 горизонтали}
translate R OprepThemeOpenCDE {Открыты c/d/e вертикали}
translate R OprepTheme1BishopPair {Только одна сторона имеет слоновую пару}
translate R OprepEndgames {Эндшпили}
translate R OprepReportGames {Отчётные партии}
translate R OprepAllGames    {Все партии}
translate R OprepEndClass {Материал в конце каждой партии}
translate R OprepTheoryTable {Теоретическая таблица}
translate R OprepTableComment {Генерировано из %u высокорейтинговых партий.}
translate R OprepExtraMoves {Внешние заметки к ходам в теоретической таблице}
translate R OprepMaxGames {Максимум партий в теоретической таблице}
translate R OprepMergeMoves {Ограничение перемещения для объединенных игр}
translate R OprepMergeUnique {Объединяйте только уникальные игры}
translate R OprepViewHTML {Просмотр HTML}

# Player Report:
translate R PReportTitle {Отчёт по игроку}
translate R PReportColorWhite {с Белыми фигурами}
translate R PReportColorBlack {с Чёрными фигурами}
translate R PReportMoves {после %s}
translate R PReportOpenings {Дебюты}
translate R PReportClipbase {Отчистить буферную базу и скопировать в неё игры матча}

# Piece Tracker window:
translate R TrackerSelectSingle {Левая кнопка мышки выбирает эту фигуру.}
translate R TrackerSelectPair {Левая кнопка мышки выбирает эту фигуру; правая выбирает все одинаковые фигуры.}
translate R TrackerSelectPawn {Левая кнопка мышки выбирает эту фигуру; правая выбирает все 8 пешек.}
translate R TrackerStat {Статистика}
translate R TrackerGames {% партий с ходами на этом поле}
translate R TrackerTime {% времени на каждом поле}
translate R TrackerMoves {Ходы}
translate R TrackerMovesStart {Введите номер хода, с которого начинается трассировка.}
translate R TrackerMovesStop {Введите номер хода, которым заканчивается трассировка.}

# Game selection dialogs:
translate R SelectAllGames {Все партии в базе данных}
translate R SelectFilterGames {Только фильтрованные партии}
translate R SelectTournamentGames {Только партии текущего турнира}
translate R SelectOlderGames {Только партии старше}

# Delete Twins window:
translate R TwinsNote {Чтобы быть дубликатами, две партии должны как минимум иметь тех же игроков, и критерии, которые вы установите ниже. Когда пара дубликатов найдена, более короткая партия удаляется. Подсказка: перед поиском дубликатов лучше проверить правописание, это облегчит поиск.}
translate R TwinsCriteria {Критерий: дубликаты должны иметь...}
translate R TwinsWhich {Проверка какие партии}
translate R TwinsColors {Игрок играет тем же цветом?}
translate R TwinsEvent {Тот же турнир?}
translate R TwinsSite {То же место?}
translate R TwinsRound {Тот же раунд?}
translate R TwinsYear {Тот же год?}
translate R TwinsMonth {Тот же месяц?}
translate R TwinsDay {Тот же день?}
translate R TwinsResult {Тот же результат?}
translate R TwinsECO {Тот же код ECO?}
translate R TwinsMoves {Те же ходы?}
translate R TwinsPlayers {Сравнить имена игроков:}
translate R TwinsPlayersExact {Полное совпадение}
translate R TwinsPlayersPrefix {Только первые 4 буквы}
translate R TwinsWhen {Когда удалены двойные партии}
translate R TwinsSkipShort {Игнорировать все партии, где меньше 5 ходов?}
translate R TwinsUndelete {Восстановить все партии сначала?}
translate R TwinsSetFilter {Установить фильтр для всех удалённых дубликатов?}
translate R TwinsComments {Всегда держать партии с комментариями?}
translate R TwinsVars {Всегда держать партии с вариантами?}
translate R TwinsDeleteWhich {Удалить какую партию:}
translate R TwinsDeleteShorter {Более короткая партия}
translate R TwinsDeleteOlder {Меньший номер партии}
translate R TwinsDeleteNewer {Больший номер партии}
translate R TwinsDelete {Удалить партии}

# Name editor window:
translate R NameEditType {Тип имени для редактирования}
translate R NameEditSelect {Партии для редактирования}
translate R NameEditReplace {Заменить}
translate R NameEditWith {с}
translate R NameEditMatches {Совпадения: нажмите Ctrl+1 - Ctrl+9 для выбора}
translate R NameEditWildcard {Подстановочный знак для имен: * = любые символы (1* = начинается с 1, *Whelan = заканчивается на Whelan)}

# Check games window:
translate R CheckGames {Проверенные партии}
translate R CheckGamesWhich {Проверенные партии}
translate R CheckAll {Все партии}
translate R CheckSelectFilterGames {Только фильтрованные партии}

# Classify window:
translate R Classify {Классифицировать}
translate R ClassifyWhich {Партии с классифицированными ECO}
translate R ClassifyAll {Все партии (переписать старые ECO)}
translate R ClassifyYear {Все партии, сыгранные за последний год}
translate R ClassifyMonth {Все партии, сыгранные за последний месяц}
translate R ClassifyNew {Только партии без кода ECO}
translate R ClassifyCodes {Коды ECO для использования}
translate R ClassifyBasic {Только основные коды ("B12", ...)}
translate R ClassifyExtended {Расширения Scid ("B12j", ...)}
translate R ClassifyResult {Классификация ECO завершена: $result игр обновлено.}

# Compaction:
translate R NameFile {Файл имён}
translate R GameFile {Файл партий}
translate R Names {Имена}
translate R Unused {Не использовано}
translate R SizeKb {Размер (КиБ)}
translate R CurrentState {Текущее состояние}
translate R AfterCompaction {После сжатия}
translate R CompactNames {Сжатый файл имён}
translate R CompactGames {Сжатый файл партий}
translate R NoUnusedNames "Нет неиспользуемых имён, поэтому имя файла уже сжато полностью."
translate R NoUnusedGames "Файл партии уже полностью сжат."
translate R GameFileCompacted {Имя партии для базы данных было сжато.}

# Sorting:
translate R SortCriteria {Критерий}
translate R AddCriteria {Добавить критерий}
translate R CommonSorts {Общие сортировки}
translate R Sort {Сортировка}

# Exporting:
translate R AddToExistingFile {Добавить партии в существующий файл?}
translate R ExportComments {Экспортировать комментарии?}
translate R ExportVariations {Экспортировать варианты?}
translate R IndentComments {Комментарии с отступом?}
translate R IndentVariations {Варианты с отступом?}
translate R ExportColumnStyle {В колонку (один ход на строку)?}
translate R ExportSymbolStyle {Стиль символьной аннотации:}
translate R ExportStripMarks {Удалить маркированные коды полей/стрелок из комментариев?}
translate R OptionsExportEol {Окончания строк:}
translate R OptionsExportEolNative {Родной}
translate R OptionsPGNExport {Экспорт PGN}
translate R OptionsTagOrderIntro {Порядок остальных тегов PGN при написании игры. Список семи тегов всегда пишется первым в соответствии со стандартом PGN.}
translate R OptionsTagOrderStr {Список из семи тегов (фиксированный): событие, место, дата, раунд, белый, черный, результат.}
translate R OptionsTagOrderWhite {Белый рейтинг}
translate R OptionsTagOrderBlack {Черный рейтинг}
translate R OptionsTagOrderOthers {Другие теги}
translate R OptionsTagOrderSort {Сортировать другие теги по алфавиту (в противном случае исходный порядок)}
translate R Up {Вверх}
translate R Down {Вниз}

# Goto game/move dialogs:
translate R LoadGameNumber {Введите номер партии для загрузки:}
translate R GotoMoveNumber {Перейти к ходу номер:}

# Copy games dialog:
translate R CopyAllGames {Скопируйте все игры в}
translate R CopyGames {Скопировать партии}
translate R CopyConfirm {
 Вы действительно желаете скопировать
 [::utils::thousands $nGamesToCopy] фильтрованных партий
 из базы данных "$fromName"
 в базу данных "$targetName"?
}
translate R CopyErr {Не могу скопировать партии}
translate R CopyErrSource {исходная база данных}
translate R CopyErrTarget {целевая база данных}
translate R CopyErrNoGames {нет партий при таком фильтре}
translate R CopyErrReadOnly {только для чтения}
translate R CopyErrNotOpen {не открыта}

# Colors:
translate R LightSquares {Светлые поля}
translate R DarkSquares {Тёмные поля}
translate R PickColorFromScreen {Выбрать цвет с экрана}
translate R SaveCurrentColors {Сохранить текущие цвета}
translate R SaveCurrentColorsHint {Добавить текущие цвета доски в список предустановок}
translate R RemoveSavedColor {Удалить этот сохраненный набор цветов}
translate R ColorPresetExists {Эти цвета уже сохранены как пресет %d.}
translate R SelectedSquares {Выбранные поля}
translate R SuggestedSquares {Поля подсказанных ходов}
translate R WhitePieces {Белые фигуры}
translate R BlackPieces {Чёрные фигуры}
translate R WhiteBorder {Белые границы}
translate R BlackBorder {Чёрные границы}

# Novelty window:
translate R FindNovelty {Найти новинку}
translate R Novelty {Новинка}
translate R NoveltyInterrupt {Поиск новинки прерван}
translate R NoveltyNone {В этой партии новинок не найдено}
translate R NoveltyHelp {
Scid найдёт первый ход в текущей партии, который приведёт к позиции, отсутствующей в текущей базе данных и дебютной книге.
}

# Sounds configuration:
translate R SoundsFolder {Директория звуковых файлов}
translate R SoundsFolderHelp {Каталог должен содержать файлы King.wav, a.wav, 1.wav и т. п.}
translate R SoundsTheme {Звуковая тема}
translate R SoundsThemeDefault {По умолчанию (Scid)}
translate R SoundsThemeHelp {Звуки движения/события исходят из выбранной темы. Чтобы добавить собственную тему, скопируйте папку со своими звуками в каталог тем.}
translate R SoundsAnnounceOptions {Опции уведомления о ходе}
translate R SoundsAnnounceNew {Уведомлять о новых ходах, когда они сделаны}
translate R SoundsMoveSoundOnly {Перемещать только звук (отключить объявления)}
translate R SoundsAnnounceForward {Уведомлять о ходе, когда сделан один ход вперёд}
translate R SoundsAnnounceBack {Уведомлять о сокращении или отмене одного хода}
translate R SoundsAnnotationCues {Звуковые сигналы для аннотаций (!!, !, !?, ?!, ?, ??) и комментариев при движении вперед}
translate R SoundsSoundDisabled {Scid не смог найти аудио пакет Snack при запуске; \nSound отключен.}

# Upgrading databases:
translate R Upgrading {Модернизация}
translate R ConfirmOpenNew {
Это старый формат (Scid 3) базы данных, который не может быть открыт в Scid 4, но версия в новом формате (Scid 4) уже создана.

Вы желаете открыть версию нового формата базы данных?
}
translate R ConfirmUpgrade {
Это старый формат (Scid 3) базы данных. Новый формат базы данных должен быть создан перед тем, как использовать его в Scid 4.

Обновление создаст новый формат базы данных; это не изменит и не удалит оригинальные файлы.

Это может занять время, но это делается только один раз. Вы можете отказаться, если это занимает слишком много времени.

Вы желаете обновить базу данных сейчас?
}

# Recent files options:
translate R RecentFilesMenu {Число недавно загруженных файлов в файловом меню}
translate R RecentFilesExtra {Число недавно загруженных файлов во внешнем подменю}

# My Player Names options:
translate R MyPlayerNamesDescription {Ввести список привилегированных имён игроков ниже, по одному имени на строку. Маски разрешены (например, "?" для любого единичного символа, "*" для любой последовательности символов)
Каждый раз, когда партия с игроком в списке загружена, главное окно шахматной доски будет при необходимости поворачивается, чтобы показать партию от перспективы игрока.
}

# Computer Tournament:
translate R configComp {Настроить турнир}
translate R Tournament {Турнир}
translate R Available {Доступный}
translate R Selected {Выбрано}
translate R RoundRobin {Круговая система}
translate R Gauntlet {Рукавица}
translate R CompGameNext {Следующая игра:}
translate R TimeperGame {Время за\nИгру}
translate R TimeperMove {Время за\nход}
translate R compStoreTime {Время хранения:}
translate R Clock {Часы}
translate R compConcurrent {Параллельные игры:}
translate R compShowBoards {Показать доски}
translate R compCarousel {Карусельная система}
translate R compSaveEval {Сохранить оценку}
translate R compCanceledGames {Отмененные или истекшие игры:}
translate R Replay {Повтор}
translate R compStart {Начинать}
translate R compSave {Сохраняйтесь после каждой игры}
translate R compStop {Остановиться после окончания действия. игра}
translate R compRunning {Турнир в разгаре}
translate R Restart {Перезапуск}
translate R compFinished {Турнир завершен}
translate R compStopped {Турнир остановлен}
translate R compForceDraw {Принудительная ничья}
translate R compForceResign {Принудительная отставка}
translate R compAfterMove {После переезда:}
translate R compNumMoves {Количество ходов:}
translate R compScoreLess {Оценка <:}
translate R compScoreGreater {Оценка >:}
translate R compRepeatReverse {Повторить в обратном порядке}

#Coach
translate R showblunderexists {показать существующие ошибки}
translate R showblundervalue {показать вес ошибок}
translate R showscore {показать счёт}
translate R coachgame {тренировочная партия}
translate R white {белые}
translate R black {чёрные}
translate R both {оба}
translate R configurePlayEngine {Игра против движка}
translate R UseChessClock {Используйте шахматные часы}
translate R Play {Играть}
translate R Noblunder {Без ошибок}
translate R blunder {ошибка}
translate R Noinfo {-- Нет информации --}
translate R moveblunderthreshold {ход ошибочен, если потеряно более чем}
translate R limitanalysis {предельное время анализа движка}
translate R seconds {секунд}
translate R Abort {Прервать}
translate R Resume {Продолжить}
translate R OutOfOpening {Выход из дебюта}
translate R NotFollowedLine {Вы не следуете заданному плану}
translate R DoYouWantContinue {Вы хотите продолжить?}
translate R CoachIsWatching {Тренер наблюдает}
translate R Ponder {Постоянное размышление}
translate R LimitELO {Предел рейтинга Эло}
translate R DubiousMovePlayedTakeBack {Сделан сомнительный ход, вы хотите его отменить?}
translate R WeakMovePlayedTakeBack {Сделан слабый ход, вы хотите его отменить?}
translate R BadMovePlayedTakeBack {Сыгран плохой ход, вы хотите его отменить?}
translate R Iresign {Я сдаюсь}
translate R ResultSaved {Результат сохранен}
translate R yourmoveisnotgood {ваш ход не хороший}
translate R EndOfVar {Конец вариантов}
translate R Openingtrainer {Тренер дебюта}
translate R DisplayCM {Показать возможный ход}
translate R DisplayCMValue {Показать вес возможного хода}
translate R DisplayOpeningStats {Показать статистику}
translate R ShowReport {Показать отчёт}
translate R NumberOfGoodMovesPlayed {сделаны хорошие ходы}
translate R NumberOfDubiousMovesPlayed {сделаны сомнительные ходы}
translate R NumberOfMovesPlayedNotInRepertoire {сделанные ходы не из репертуара}
translate R NumberOfTimesPositionEncountered {раз позиция встречается}
translate R PlayerBestMove  {Позволять только лучшие ходы}
translate R OpponentBestMove {Противник играет только лучшие ходы}
translate R OnlyFlaggedLines {Только помеченные строки}
translate R resetStats {Сбросить статистику}
translate R Repertoiretrainingconfiguration {Конфигурация тренировочного репертуара}
translate R Loadingrepertoire {Загрузка репертуара}
translate R Movesloaded {Ходы загружены}
translate R Repertoirenotfound {Репертуар не найден}
translate R Openfirstrepertoirewithtype {Открыть первую базу данных репертуара с иконкой/набором классов на правой панели}
translate R Movenotinrepertoire {Ход не из репертуара}
translate R PositionsInRepertoire {Позиция в репертуаре}
translate R PositionsNotPlayed {Позиция не игралась}
translate R PositionsPlayed {Позиция игралась}
translate R Success {Успех}
translate R DubiousMoves {Сомнительные ходы}
translate R OutOfRepertoire {Выход из репертуара}
translate R ConfigureTactics {Настройка тактики}
translate R ResetScores {Сброс счёта}
translate R LoadingBase {Загрузка базы}
translate R Tactics {Тактика}
translate R ShowSolution {Показать решение}
translate R NextExercise {Следующее упражнение}
translate R PrevExercise {Предыдущее упражнение}
translate R StopTraining {Остановить тренировку}
translate R Next {Следующий}
translate R ResettingScore {Сбросить счёт}
translate R LoadingGame {Загрузка партии}
translate R MateFound {Поиск мата}
translate R BestSolutionNotFound {Лучшее решение НЕ найдено!}
translate R MateNotFound {Мат не найден}
translate R ShorterMateExists {Кротчайший мат существует}
translate R ScorePlayed {Упражнение сыграно}
translate R Expected {ожидаемый}
translate R ChooseTrainingBase {Выбор тренировочной базы}
translate R Thinking {Размышление}
translate R AnalyzeDone {Анализ закончен}
translate R WinWonGame {Победа в выигрышной партии}
translate R TacticsEngineStartFail {Не удалось запустить движок тактики: %s}
translate R TacticsEngineGone {Движок тактики остановился: %s}
translate R TacticsNoAssessment {Движок не вернул оценку для этой позиции}
translate R Lines {Планы}
translate R ConfigureUCIengine {Настройка UCI движка}
translate R SpecificOpening {Особый дебют}
translate R StartNewGame {Начать новую партию}
translate R Opening {Дебют}
translate R StartFromCurrentPosition {Начать с текущей позиции}
translate R ShowDigitalClock {Show digital clock}
translate R ClockFromGame {Start from the time recorded in the game}
translate R ClocksContinued {Clocks continued from the game}
translate R ClocksRestarted {Clocks restarted}
translate R FixedDepth {Фиксированная глубина}
translate R Nodes {Узлы}
translate R Depth {Глубина}
translate R Time {Время}
translate R SecondsPerMove {Секунд на ход}
translate R Engine {Движок}
translate R TimeMode {Режим времени}
translate R TimeBonus {Время + премия}
translate R TimeMin {Мин}
translate R TimeSec {с}
translate R AllExercisesDone {Все задания выполнены}
translate R FindOpeningErrors {Поиск ошибок дебюта}
translate R MarkTacticalExercises {Пометить тактические задания}
translate R UseBook {Использовать книгу}
translate R MultiPV {Множество вариантов}
translate R Hash {Хешировать память}
translate R OwnBook {Использовать книгу движка}
translate R BookFile {Открытые книги}
translate R AddScoreToShortAnnotations {Добавить счёт в короткие аннотации}
translate R AddScoreToAllMoves {Добавляйте очки ко всем ходам}
translate R Export {Экспорт}
translate R BookPartiallyLoaded {Книга частично загружена}
# Opening names used in tacgame.tcl
translate R Reti {Дебют Рети}
translate R English {Английское начало}
translate R d4Nf6Miscellaneous {Различные 1.d4 Nf6}
translate R Trompowsky {Атака Тромповского}
translate R Budapest {Будапештский гамбит}
translate R OldIndian {Староиндийская защита}
translate R BenkoGambit {Гамбит Бенко}
translate R ModernBenoni {Защита Модерн-Бенони}
translate R DutchDefence {Голландская защита}
translate R Scandinavian {Скандинавская защита}
translate R AlekhineDefence {Защита Алёхина}
translate R Pirc {Защита Пирца-Уфимцева}
translate R CaroKann {Защита Каро-Канн}
translate R CaroKannAdvance {Расширенная защита Каро-Канн}
translate R Sicilian {Сицилианская защита}
translate R SicilianAlapin {Сицилианская защита, Вариант Алапина}
translate R SicilianClosed {Сицилианская защита, Закрытый вариант}
translate R SicilianRauzer {Сицилианская защита, Атака Раузера}
translate R SicilianDragon {Сицилианская защита, Вариант дракона}
translate R SicilianScheveningen {Сицилианская защита, Шевенингенский вариант}
translate R SicilianNajdorf {Сицилианская защита, Вариант Найдорфа}
translate R OpenGame {Открытая партия}
translate R Vienna {Венская партия}
translate R KingsGambit {Королевский гамбит}
translate R RussianGame {Русская партия}
translate R ItalianTwoKnights {Итальянская партия/Два коня}
translate R Spanish {Испанская партии}
translate R SpanishExchange {Испанская партия, Разменный вариант}
translate R SpanishOpen {Испанская партия, Открытый вариант}
translate R SpanishClosed {Испанская партия, Закрытый вариант}
translate R FrenchDefence {Французская защита}
translate R FrenchAdvance {Французская защита, Продвинутый вариант}
translate R FrenchTarrasch {Французская защита, Система Тарраша}
translate R FrenchWinawer {Французская защита, Вариант Винавера}
translate R FrenchExchange {Французская защита, Разменный вариант}
translate R QueensPawn {Дебют ферзевых пешек}
translate R Slav {Славянская защита}
translate R QGA {Принятый ферзевый гамбит}
translate R QGD {Отказанный ферзевый гамбит}
translate R QGDExchange {Отказанный ферзевый гамбит, Разменная система}
translate R SemiSlav {Отказанный ферзевый гамбит, Славянская защита}
translate R QGDwithBg5 {Отказанный ферзевый гамбит с Bg5}
translate R QGDOrthodox {Отказанный ферзевый гамбит, Ортодоксальная защита}
translate R Grunfeld {Грюнфельд}
translate R GrunfeldExchange {Размен Грюнфельда}
translate R GrunfeldRussian {Вариант Грюнфельда русской партии}
translate R Catalan {Каталонское начало}
translate R CatalanOpen {Каталонское начало, Открытый вариант}
translate R CatalanClosed {Каталонское начало, Открытый вариант}
translate R QueensIndian {Новоиндийская защита}
translate R NimzoIndian {Новоиндийская защита, Вариант Нимцовича}
translate R NimzoIndianClassical {Новоиндийская защита, Классический вариант Нимцовича}
translate R NimzoIndianRubinstein {Новоиндийская защита, Система Рубинштейна}
translate R KingsIndian {Староиндийская защита}
translate R KingsIndianSamisch {Староиндийская защита, Система Земиша}
translate R KingsIndianMainLine {Староиндийская защита, Штыковой удар}

# FICS
translate R ConfigureFics {Настройки FICS}
translate R FICSGuest {Гостевой вход}
translate R FICSServerPort {Порт сервера}
translate R FICSServerAddress {IP адрес}
translate R FICSRefresh {Обновить}
translate R FICSTimesealPort {Порт Timeseal}
translate R FICSSilence {Фильтр консоли}
translate R FICSOffers {Предложения}
translate R FICSConsole {Консоль}
translate R FICSGames {Партии}
translate R FICSUnobserve {Остановить просмотр партии}
translate R FICSProfile {Просмотреть вашу историю и параметры пользователя}
translate R FICSRelayedGames {Переданные партии}
translate R FICSFindOpponent {Поиск соперника}
translate R FICSTakeback {Отменить 1 ход}
translate R FICSTakeback2 {Отменить 2 хода}
translate R FICSInitTime {Начальное время (мин)}
translate R FICSIncrement {Приращение (с)}
translate R FICSRatedGame {Рейтинговая партия}
translate R FICSAutoColour {автоматически}
translate R FICSManualConfirm {подтверждение вручную}
translate R FICSFilterFormula {Фильтровать по формуле}
translate R FICSIssueSeek {Выдать поиск}
translate R FICSChallenge {Вызов}
translate R FICSAccept {принять}
translate R FICSDecline {отклонить}
translate R FICSColour {Цвета}
translate R FICSSend {послать}
translate R FICSConnect {Соединение}
translate R FICSdefaultuservars {Использовать переменные по-умолчанию}
translate R FICSObserveconfirm {Вы хотите наблюдать за партией?}
translate R FICSpremove {Разрешить предварительный ход}
translate R FICSObserve {Наблюдать}
translate R FICSRatedGames {Рейтинговые игры}
translate R FICSUnratedGames {Игры без рейтинга}
translate R FICSRated {Рейтинг}
translate R FICSUnrated {Без рейтинга}
translate R FICSRegisteredPlayer {Только зарегистрированный игрок}
translate R FICSFreePlayer {Только бесплатный игрок}
translate R FICSNetError {Ошибка сети\nНевозможно подключиться к}
translate R OptionsFICS {ФИКС}
translate R FICSTerminalColor {Цвет терминала}
translate R FICSTextColor {Цвет текста}

# Game review

# Correspondence Chess Dialogs:
translate R CCDlgCGeneraloptions {Основные настройки}
translate R CCDlgLoginName  {Логин:}
translate R CCDlgPassword   {Пароль:}
translate R CCDlgShowPassword {Показать пароль}

# Rotate the board (board context menu)
translate R IERotate  {Вращать}

translate R Board {Доска}
translate R showGameInfo {Показать информацию о партии}
translate R autoResizeBoard {Автоматически изменять размер доски}
translate R DockTop {Двигаться вверх}
translate R DockBottom {Двигаться вниз}
translate R DockLeft {Двигаться влево}
translate R DockRight {Двигаться вправо}
translate R Undock {Расстыковать}
translate R Dock {Док}

# Switcher window
translate R AboutDatabase {Об этой базе данных}
translate R ChangeIcon {Сменить иконку...}
translate R NewGameListWindow {Новое окно списка партий}
translate R LoadatStartup {Загружать при запуске программы}

# Gamelist window
translate R ShowHideDB {Показать базы партий}
translate R ChangeFilter {Изменить фильтр}
translate R ChangeLayout {Загрузить/Сохранить/Изменить сортировку и расположение столбцов}
translate R ShowHideStatistic {Показать статистику}
translate R BoardFilter {Показать игры с текущей позицией на доске}
translate R CopyGameTo {Копировать игру в}
translate R FindBar {Строка поиска}
translate R FindCurrentGame {Найти текущую игру}
translate R DeleteGame {Удалить игру}
translate R UndeleteGame {Отменить удаление игры}
translate R ResetSort {Сбросить сортировку}
translate R LayoutExists {Макет «%s» уже существует.}
translate R ConfirmDeleteLayout {Вы уверены, что хотите удалить макет «%s»?}
translate R NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate R ConfirmStripGames {Удалить аннотации из %d выбранных игр?}

translate R ConvertNullMove {Преобразовать пустые ходы в комментарии}
translate R ExportNagComments {Напишите символы Lichess игнорирует (лучший ход, худший ход...) в качестве комментариев.}
translate R SetupBoard {Настроить доску}
translate R Rotate {Повернуть}
translate R SwitchColors {Переключить цвета}
translate R FlipBoard {Повернуть доску}
translate R Board3D {3D доска}
translate R Board3DReset {Перезагрузить}
translate R Board3DResetTip {Сбросить камеру к виду по умолчанию}
translate R Board3DZoomIn {Увеличить масштаб}
translate R Board3DZoomOut {Уменьшить масштаб}
translate R Board3DDragToRotate {Перетащите, чтобы повернуть}
translate R Board3DScrollToZoom {Прокрутите, чтобы увеличить}
translate R ImportPGN {Импортировать файл PGN}
translate R ImportingFiles {Импортировать файлы PGN в}
translate R ImportingFrom {Импортировать из}
translate R ImportingIn {Импортировать игры в}
translate R ChessBaseDatabases {Базы данных ChessBase}
translate R ExportToChessBase {Экспорт в ChessBase}
translate R ChessBaseExportNote {Создает базу данных ChessBase в формате 2CBH, которая открывается в ChessBase 17 (2022) и более поздних версиях.}
translate R ExportingTo {Экспорт в}
translate R Exported {Экспортировано}
translate R ExportLeftOut {Если их не учитывать, ChessBase не сможет их сохранить: теги %d, %d дополнительные NAG, %d квадраты или стрелки не зеленого, желтого или красного цвета.}
translate R ImportExportFolderTitle {Импорт или экспорт баз данных}
translate R SourceFolder {Исходная папка:}
translate R DestinationFolder {Папка назначения:}
translate R KeepFolderStructure {Сохраняйте структуру папок}
translate R KeepFolderStructureHelp {Каждая подпапка источника получает ту же подпапку в месте назначения.}
translate R AllInOneFolder {Все в одной папке}
translate R AllInOneFolderHelp {Каждая база данных попадает прямо в папку назначения; повторяющиеся имена получают _2, _3...}
translate R ConvertFolderNote {Каждый файл .pgn, .2cbh и .cbh, включая подпапки, становится новой базой данных Scid (.si5). Базы данных, уже находящиеся в месте назначения, остаются нетронутыми.}
translate R FolderImport {Импорт: файлы PGN и ChessBase становятся базами данных Scid.}
translate R FolderExport {Экспорт: базы данных Scid становятся базами данных ChessBase (2CBH).}
translate R ExportFolderNote {Каждая база данных Scid (.si5), включая подпапки, становится новой базой данных ChessBase (.2cbh). Базы данных, уже находящиеся в месте назначения, остаются нетронутыми.}
translate R Convert {Конвертировать}
translate R ChooseBothFolders {Выберите существующую исходную папку и существующую папку назначения.}
translate R AlreadyExistsSkipped {пропущено, уже существует}
translate R CannotRemoveFile {Не удалось удалить часть файла базы данных:}
translate R ConvertFolderDone {Базы данных созданы: %d, пропущены: %d, ошибка: %d.}
translate R PgnAndChessBase {Файлы PGN и ChessBase}
translate R ImportErrorsWarnings {Ошибки/предупреждения:}
translate R NoImportErrorsWarnings {без ошибок и предупреждений.}
translate R UseLastTag {Использовать теги\nпоследней игры}
translate R Random {Случайный}
translate R BackToMainline {Вернуться к основной линии}
translate R LeaveVariant {Покинуть вариант}
translate R Autoplay {Автоходы}
translate R ShowHideCoords {Показать координаты}
translate R ShowHideEvalBar {Показать/скрыть панель оценок}
translate R ShowHideMaterial {Показать материал}
translate R SelectMarker {Выберите маркер}
translate R FullScreen {На весь экран}
translate R FilterStatistic {Статистика фильтра}
translate R MakeCorrections {Внести исправления}
translate R Surnames {Отчества}
translate R Ambiguous {Неясный}

#Preferences Dialog
translate R OptionsToolbar "Инструментальная панель"
translate R OptionsBoard "Шахматная доска"
translate R OptionsAnalysis {Анализ}
translate R OptionsSearch {Поиск}
translate R OptionsSearchKeepAbove {Держите окна поиска над главным окном.}
translate R OptionsSearchCloseAfter {Закрыть окно поиска после поиска}
translate R OptionsMisc {Разное.}
translate R OptionsQuickFindOwnRow {Разместить панель быстрого поиска в отдельной строке}
translate R OptionsQuickFindOwnRowDesc {Показывать панель быстрого поиска в отдельной строке под строкой меню, а не рядом со справкой на верхней панели.}
translate R OptionsEvalBarRange {Диапазон оценочной шкалы}
translate R OptionsBoardSize "Размер доски"
translate R OptionsBoardPieces "Стиль фигур"
translate R OptionsInternationalization "Локализация"
translate R OptionsTablebaseDir "Выберите до 4 директорий с базами таблиц:"

# Evaluation bar
translate R BestMoveArrow "Лучший ход стрелка"
translate R NewLocalEngine "+ Новый двигатель..."

# Batch Annotate
translate R BatchAnnotate {Пакетное аннотирование}
translate R BatchEngineSelection {Выбор двигателя}
translate R BatchChessEngine {Шахматный движок:}
translate R BatchNumberOfInstances {Количество экземпляров:}
translate R BatchTimePerMove {Время на ход (сек):}
translate R BatchAnnotateBlunders {Комментируйте только ошибки}
translate R BatchBlunderThreshold {Порог ошибки:}
translate R BatchVariationLength {Длина вариации (ходы):}
translate R BatchOpeningBook {Открытие книги}
translate R BatchUseBook {Используйте книгу}
translate R BatchAnnotateVariations {Аннотировать варианты}
translate R BatchShortAnnotations {Краткие аннотации}
translate R BatchAddScoreToShort {Добавляйте баллы к коротким аннотациям}
translate R BatchClearOld {Удалить старые комментарии и варианты}
translate R BatchInitializingEngines {Инициализация двигателей...}
translate R BatchAnalyzingGames {Анализ игр...}
translate R BatchProgress {Прогресс пакетного аннотирования}
translate R BatchComplete {Пакетная аннотация завершена!}
translate R BatchCancelled {Пакетная аннотация отменена}
translate R BatchStart {Начинать}
translate R BatchCancel {Отмена}
translate R BatchCompleted {завершенный}
translate R BatchGames {игры}
translate R BatchProcessed {обработано}
translate R BatchUnscoredPlies {полуходы без оценки: %s}
translate R TablebaseWindow {Окно таблицы}
translate R TBWinMoves {--- Выигрышные ходы ---}
translate R TBDrawMoves {--- Рисование движений ---}
translate R TBLossMoves {--- Проигрышные ходы ---}
translate R TBUnknownMoves {--- Неизвестные ходы ---}
translate R TBNoMoves {Законных ходов не обнаружено.}
translate R TBTooMany {Слишком много кусочков. Основание стола Lichess поддерживает до 7 штук.}
translate R TBQuerying {Запрос API Lichess...}
translate R TBError {Ошибка при запуске Curl для запроса Lichess.}
translate R TBQueryError {Ошибка при разборе ответа API Lichess.}
translate R TBNotFound {Позиция не найдена в базе таблиц или ошибка API.}
translate R TBCategory {Категория позиции:}
translate R TBTrainingHidden {(Режим обучения; результаты скрыты)}
translate R TBRefresh {Обновить}
translate R TBLookupTitle {Поиск по таблице}
translate R TBResultTitle {Lichess Базовый результат таблицы эндшпиля}
translate R TBPosition {Позиция:}
translate R TBBestMove {Лучший прием: %s}
translate R TBLookupFailed {Не удалось запросить базу таблиц: %s}
translate R TBEmptyResponse {База таблиц вернула пустой ответ.\n\nОбычно это означает, что запрос был заблокирован (прокси, брандмауэром или антивирусом) или произошел сбой сетевого подключения. Пожалуйста, попробуйте еще раз.}
translate R TBUnexpectedResponse {Неожиданный ответ от tablebase:}
translate R TBNoCategory {Не удалось прочитать ответ табличной базы (нет поля категории):}
translate R TBWin {Эта позиция **выигрышная** для %s.}
translate R TBWinDTZ {Позицию можно выиграть за %s полуходов до следующего взятия или хода пешки.}
translate R TBWinMate {Вынужденный мат в %s полуходах.}
translate R TBLoss {Эта позиция **проигрышная** для %s (выигрышная для %s).}
translate R TBLossDTZ {%s может выиграть за %s полуходов до следующего взятия или хода пешки.}
translate R TBLossMate {%s имеет вынужденный мат в %s полуходах.}
translate R TBDraw {Эта позиция представляет собой **ничью** при идеальной игре.}
translate R TBCursedWin {Эта позиция — **проклятая победа** для %s.}
translate R TBCursedWinWhy {Несмотря на техническую победу, правило 50 ходов будет достигнуто до реализации, если противник не допустит ошибки.}
translate R TBBlessedLoss {Эта позиция является **благословенной потерей** для %s.}
translate R TBBlessedLossWhy {Технически проигрывая, %s может добиться ничьей по правилу 50 ходов с идеальной защитой.}
translate R TBMaybeWin {Эта позиция является **вероятной победой** для %s (частичный анализ из 8 человек).}
translate R TBMaybeWinWhy {Табличный анализ для этой позиции из 8 человек неполный, но имеющиеся данные позволяют предположить выигрышную позицию.}
translate R TBMaybeLoss {Эта позиция является **вероятной потерей** для %s (частичный анализ из 8 человек).}
translate R TBMaybeLossWhy {Табличный анализ для этой позиции из 8 человек неполный, но имеющиеся данные указывают на проигрышную позицию.}
translate R TBDistanceToConversion {Расстояние до преобразования: %s полуходов.}
translate R TBOutsideCoverage {Эта позиция находится за пределами покрытия tablebase.}
translate R TBSyzygyWin {Эта позиция **выигрышная** для %s, но правило 50 ходов может допускать ничью.}
translate R TBSyzygyWinWhy {Расстояние в базе таблицы до следующего взятия или хода пешки округляется, поэтому она не может определить, наступит ли выигрыш вовремя.}
translate R TBSyzygyLoss {Эта позиция **проигрышная** для %s, но правило 50 ходов может допускать ничью.}
translate R TBSyzygyLossWhy {Расстояние в базе таблицы до следующего взятия или хода пешки округляется, поэтому она не может определить, выиграет ли %s вовремя.}

# ICCF (International Correspondence Chess Federation)
menuText R ToolsTrainICCF "Играйте на ICCF" 0 {Играйте на ICCF}
translate R ICCFTitle {Играйте на ICCF}
translate R ICCFLogin {Имя пользователя}
translate R ICCFPassword {Пароль}
translate R ICCFConnect {Соединять}
translate R ICCFClose {Закрывать}
translate R ICCFUpdateGames {Обновить игры}
translate R ICCFSendMoves {Отправить ходы}
translate R ICCFEvaluate {Оценивать}
translate R ICCFEvaluating {Оцениваем игру %s из %s...}
translate R ICCFEvaluated {Оценено: %s добавлено ходов, %s пропущено, %s не выполнено.}
translate R ICCFEvaluateNoEngine {Двигатель отсутствует. Сначала назначьте механизм ярлыку F2 в разделе «Настроить механизмы».}
translate R ICCFYourMessage {Ваше сообщение}
translate R ICCFGameID {Игра}
translate R ICCFOpponent {Противник}
translate R ICCFEvent {Событие}
translate R ICCFLastMove {Последний ход}
translate R ICCFSent {Отправил}
translate R ICCFYourMove {Ваш ход}
translate R ICCFOfferDraw {Предложение Розыгрыш}
translate R ICCFResign {Подать в отставку}
translate R ICCFWaiting {Ожидающий}
translate R ICCFYourTurn {Ваша очередь}
translate R ICCFCredentialsNeeded {Пожалуйста, введите имя пользователя и пароль ICCF.}
translate R ICCFUpdating {Загрузка игр с сервера ICCF...}
translate R ICCFGamesUpdated {Игры: добавлено %s, обновлено ходов %s, обновлено %s}
translate R ICCFSendingMoves {Отправка ходов на сервер ICCF...}
translate R ICCFMovesSent {Ходы отправлены: %s успешно, %s не удалось.}
translate R ICCFNoGamesFound {Игры не найдены.}
translate R ICCFFilterError {Ошибка фильтра.}
translate R ICCFConnectionFailed {Не удалось подключиться к серверу ICCF. Проверьте свою сеть.}
translate R ICCFAuthFailed {Аутентификация не удалась. Проверьте свое имя пользователя и пароль.}
translate R ICCFNeedUpdate {Пожалуйста, сначала нажмите «Обновить игры», чтобы получить текущие игровые данные с сервера.}
translate R ICCFNoDatabase {Ни одна база данных в настоящее время не открыта. Пожалуйста, сначала откройте базу данных.}
translate R ICCFMyTime {Мои часы}
translate R ICCFOppTime {Опп Часы}
translate R ICCFDrawOffered {Предлагается ничья}
# LSS (Lechenicher SchachServer)
menuText R ToolsTrainLSS "Играй на ЛСС" 0 {Играйте на сервере Lechenicher SchachServer}
translate R LSSTitle {Играйте на LSS - Lechenicher SchachServer}
translate R LSSConfigure {Настроить ЛСС}
translate R LSSServer {ЛСС-сервер}
translate R LSSLogin {Имя пользователя}
translate R LSSPassword {Пароль}
translate R LSSConnect {Соединять}
translate R LSSClose {Закрывать}
translate R LSSUpdateGames {Обновить игры}
translate R LSSSendMoves {Отправить ходы}
translate R LSSEvaluate {Оценивать}
translate R LSSEvaluating {Оцениваем игру %s из %s...}
translate R LSSEvaluated {Оценено: %s добавлено ходов, %s пропущено, %s не выполнено.}
translate R LSSEvaluateNoEngine {Двигатель отсутствует. Сначала назначьте механизм ярлыку F2 в разделе «Настроить механизмы».}
translate R LSSGamesList {Список игр}
translate R LSSOpponentMessage {Сообщение оппонента}
translate R LSSYourMessage {Ваше сообщение}
translate R LSSGameID {Игра}
translate R LSSOpponent {Противник}
translate R LSSTime {Время}
translate R LSSWhiteElo {Вело}
translate R LSSBlackElo {БЕЛо}
translate R LSSEvent {Событие}
translate R LSSLastMove {Последний ход}
translate R LSSSent {Отправил}
translate R LSSYourMove {Ваш ход}
translate R LSSOfferDraw {Предложение Розыгрыш}
translate R LSSResign {Подать в отставку}
translate R LSSWaiting {Ожидающий}
translate R LSSYourTurn {Ваша очередь}
translate R LSSCredentialsNeeded {Пожалуйста, введите имя пользователя и пароль LSS.}
translate R LSSUpdating {Загрузка игр с сервера LSS...}
translate R LSSGamesUpdated {Игры: добавлено %s, обновлено ходов %s, обновлено %s}
translate R LSSSendingMoves {Отправка ходов на сервер LSS...}
translate R LSSMovesSent {Ходы отправлены: %s успешно, %s не удалось.}
translate R LSSNoGamesFound {Игры не найдены.}
translate R LSSFilterError {Ошибка фильтра.}
translate R LSSConnectionFailed {Не удалось подключиться к серверу LSS. Проверьте свою сеть.}
translate R LSSAuthFailed {Аутентификация не удалась. Проверьте свое имя пользователя и пароль.}
translate R LSSNeedUpdate {Пожалуйста, сначала нажмите «Обновить игры», чтобы получить текущие игровые данные с сервера.}
translate R LSSNoDatabase {Ни одна база данных в настоящее время не открыта. Пожалуйста, сначала откройте базу данных.}
translate R LSSGameNumber {СЖО}
translate R LSSMyTime {Мое время}
translate R LSSOppTime {Время приема}
translate R LSSDrawOffered {Предлагается ничья}

# RTF Export and Import
translate R RtfExportTitle {Экспорт в файл RTF}
translate R RtfExportError {Ошибка экспорта в RTF.}
translate R RtfImportTitle {Импортировать файл RTF}
translate R RtfImportError {Ошибка импорта файла RTF.}
translate R RtfNotScidFile {Этот файл не был экспортирован scidCommunity с форматированием комментариев или поврежден.}
translate R RtfImportSuccess {Игра успешно импортирована в базу данных буфера обмена.}
translate R RtfImportSuccessMulti {%d игр успешно импортированы в базу данных буфера обмена.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate R ReviewProgressTitle {Обзор прогресса}
translate R ReviewProgressIdle {Ни одна проверка не активна}
translate R ReviewProgressGameOf {игра %s из %s}
translate R ReviewProgressEngineWindow {Окна двигателя %s}
translate R ReviewProgressRapid {Быстрое аннотирование}
translate R FinishGameGameChanged {игра менялась во время работы «Завершить игру»; ничего не было написано}
translate R FinishGameAtEnd {Финиш Игра начинается с конца основной линии; сначала зайди в конец игры}
# CQL search:
translate R CQLQuery {Запрос CQL}
translate R CQLQueryHint {Запрос CQL, например cql() mate или cql(:gamenumber 1 10) K. Ctrl+Enter запускает поиск.}
translate R CQLQueryEmpty {Введите запрос CQL перед поиском.}
translate R CQLSearchFailed {Поиск CQL не удался:}
translate R CQLUnreadableGames {%d партий не удалось прочитать}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate R NagLimitReached {This move already carries the maximum number of annotation symbols}

translate R StackTitle {Редактировать стек}
translate R StackEdit {Редактировать стек}
translate R StackChain {Цепь}
translate R StackWholeChain {Применяется ко всей цепочке}
translate R StackEvaluates {Оценивается как}
translate R StackStep {Шаг}
translate R StackOperator {Оператор}
translate R StackGroup {Группа}
translate R StackUngroup {Разгруппировать}
translate R StackGroupNeeds {Группа переносит шаги, находящиеся в одном списке; они находятся в разных скобках. Сначала разгруппируйте их.}
translate R StackMatchInverted {Матч перевернут}
translate R StackNegate {Отрицать стек}
translate R StackApply {Применить и повторить запуск}
translate R StackInvert {Инвертировать}
translate R StackInvertHint {дополнение результата выше}
translate R StackRemoved {%s игры удалены}
translate R StackRemovedOne {1 игра}
translate R StackRemove {Удалять}
translate R StackNone {Ничто не применяется ко всей цепочке.}
translate R StackNothing {Нечего перезапускать.}
translate R StackFreeTip {Повторно запускать нечего: шаги перед подсказкой уже есть в базах данных %s.}
translate R StackRerun {Повторно запускает %s из шагов %s в базах данных %s.}
translate R StackReplaying {Повторное применение стека}
translate R StackReplayingBase {Повторное применение стека к %s}
translate R StackReapplying {Повторное применение шага %s из %s: %s}
translate R StackEarlier {… %s ранее}
translate R StackInvertLine {инвертировать весь результат}
translate R StackRemoveLine {затем удалите %s игры}
translate R StackRemoveLineOne {тогда удали 1 игру}
translate R StackHeader {Поиск по заголовку}
translate R StackPosition {Позиция}
translate R StackCQL {ККЛ}
translate R StackTags {Теги}
translate R MergedRemoveFromFilter {Удалить из фильтра}

# Download Manager
translate R DmTabEngines {Двигатели}
translate R DmTabDatabases {Базы данных}
translate R DmTabStudies {Исследования}
translate R DmTabLocal {Местный}
translate R DmTabCloud {Облако}
translate R DmTabOtherLucas {Другое (Лукас Чесс)}
translate R DmTabEndgames {Эндшпиль}
translate R DmTabOpenings {Открытия}
translate R DmTabMiddlegames {Мидтлшпили}
translate R DmTabGameCollections {Коллекции игр}
translate R DmTabTournaments {Турнирные игры}
translate R DmDetails {Подробности}
translate R DmOpenWebsite {Открыть сайт}
translate R DmFilter {Фильтр}
translate R DmShowAvailOnly {Показать только доступные}
translate R DmLoadLocalEngine {Загрузить локальный движок...}
translate R DmOpenLocalDb {Открыть локальный файл...}
translate R DmOpenLocalPgn {Открыть локальный PGN...}
translate R DmCloudHint {Добавьте службу облачной оценки в свой список движков, чтобы анализировать позиции непосредственно в окне движка (F2/F3).}
translate R DmCloudEngine {Облачный движок}
translate R DmColName {Имя}
translate R DmColVersion {Версия}
translate R DmColReleaseDate {Дата выпуска}
translate R DmColOwner {Владелец}
translate R DmColSize {Размер}
translate R DmColSource {Источник}
translate R DmColStatus {Статус}
translate R DmColLucasElo {Настройки Лукаса ЭЛО}
translate R DmColProvider {URL-адрес поставщика}
translate R DmColType {Тип}
translate R DmColGames {Игры}
translate R DmColPlayers {Игроки}
translate R DmColMethod {Метод}
translate R DmColTitle {Заголовок}
translate R DmColAuthor {Автор}
translate R DmStatusInstalled {Установлено}
translate R DmStatusAdded {Добавлен}
translate R DmStatusAvailable {Доступный}
translate R DmStatusUnavailable {Недоступно}
translate R DmInstall {Установить}
translate R DmReinstall {Переустановить}
translate R DmRemove {Удалять}
translate R DmAdd {Добавлять}
translate R DmReady {Готовый.}
translate R DmCancelling {Остановка...}
translate R DmSelectItemHint {Выберите элемент выше, чтобы просмотреть подробную информацию и установить.}
translate R DmBrowseLichess {Просмотрите Lichess...}
translate R DmBrowseListudy {Просмотрите список исследований...}
translate R DmDirectImport {Импорт по URL/ID или Lichess имени пользователя}
translate R DmStudyUrlLabel {URL/идентификатор исследования:}
translate R DmImportUrl {Импорт}
translate R DmLichessUserLabel {Lichess Пользователь:}
translate R DmFetchUser {Принести}
translate R DmCloudAdded {Добавлен облачный движок "%s".}
translate R DmCloudAddedMsg {Облачный движок «%s» добавлен в ваш список движков.

Вы можете открыть его из «Инструменты» > «Настроить движки» или напрямую с помощью кнопки «Открыть окно движка».}
translate R DmEngineInstalledMsg {Двигатель «%s» установлен и добавлен в ваш список двигателей.

Местоположение: %s}
translate R DmLocalEngineLoadedMsg {Загрузил локальный движок UCI "%s" и добавил его в свой список движков.

Местоположение: %s}
translate R DmRemoveConfirm {Удалить «%s» из списка двигателей?}
translate R DmRemoveConfirmFiles {Удалить «%s» из списка двигателей?

Нажмите «Да», чтобы также удалить загруженную папку движка на диске:
%s

Нажмите «Нет», чтобы удалить только предустановку «Список двигателей», или «Отмена», чтобы сохранить ее.}
translate R DmRemoved {Удален "%s".}
translate R DmRemovedFolderLeft {Удален «%s» из вашего списка движков, но его папку невозможно удалить (движок все еще работает?). Вы можете удалить его самостоятельно:
%s}
translate R DmInstallFailed {Не удалось установить «%s»:

%s}
translate R DmStudyUrlEmpty {Введите URL/идентификатор исследования Lichess (например, https://lichess.org/study/ZkCxh0nB) или URL-адрес исследования Listudy.}
translate R DmStudyUrlInvalid {Неизвестная ссылка или идентификатор исследования. Вставьте URL/идентификатор исследования Lichess или URL-адрес исследования Listudy (https://listudy.org/en/studies/...).}
translate R DmLichessUserEmpty {Введите имя пользователя Lichess для отображения их общественных исследований.}
translate R DmLichessUserNone {Для пользователя Lichess «%s» публичных исследований обнаружено не было.}
translate R DmLichessUserFound {Загружено %d общедоступное исследование %s.}
translate R DmCancelCloseConfirm {В настоящее время идет загрузка. Остановить и закрыть диспетчер загрузок?}
}
# end of english.tcl


############################################################
#
# Russian tip of the day
# Machine-translated scaffold - please review and correct.

set tips(R) {
  {
    scidCommunity имеет более 40 <a Index> страниц справки </a>, и в большинстве окон scidCommunity нажатие клавиши <b>F1</b> открывает страницу справки об этом окне.
  }
  {
    Некоторые окна scidCommunity (например, область информации об игре, база данных <a Switcher>переключатель</a>) имеют меню, вызываемое правой кнопкой мыши. Попробуйте нажать правую кнопку мыши в каждом окне, чтобы увидеть, есть ли оно и какие функции доступны.
  }
  {
    scidCommunity предлагает вам несколько способов ввода шахматных ходов, позволяя вам выбрать тот, который подходит вам лучше всего. Вы можете использовать мышь (с предложением перемещения или без него) или клавиатуру (с завершением перемещения или без него). Подробности читайте на странице помощи <a Moves>ввод шахматных ходов</a>.
  }
  {
    Если у вас есть несколько баз данных, которые вы часто открываете, добавьте <a Bookmarks>закладку</a> для каждой, и тогда вы сможете открывать их быстрее с помощью меню закладок.
  }
  {
    Вы можете следить за крупными шахматными турнирами в режиме реального времени, используя функцию <b>Open Lichess Tournament</b> в меню <b>Файл</b>. scidCommunity будет автоматически отслеживать и обновлять для вас живые игры.
  }
  {
    Посмотреть все ходы текущей игры (с любыми вариациями и комментариями) можно с помощью окна <a PGN>PGN</a>. В окне PGN вы можете перейти к любому ходу, щелкнув по нему левую кнопку мыши, или использовать среднюю или правую кнопку мыши, чтобы просмотреть предварительный просмотр этой позиции.
  }
  {
    Вы можете копировать игры из одной базы данных в другую, перетаскивая левую кнопку мыши в окне <a Switcher>переключателя базы данных </a>.
  }
  {
    scidCommunity может открывать файлы PGN, даже если они сжаты с помощью Gzip (с суффиксом имени файла .gz). Файлы PGN открываются только для чтения, поэтому, если вы хотите отредактировать файл PGN в scidCommunity, создайте новую базу данных scidCommunity и скопируйте в нее файлы PGN games, используя команду <a Switcher>переключатель базы данных</a>.
  }
  {
    Если у вас большая база данных, которую вы часто используете с окном <a Tree>дерево</a>, стоит выбрать <b>Заполнить файл кэша</b> в меню Файл древовидного окна. Это позволит запомнить статистику дерева для многих распространенных открываемых позиций, что ускорит доступ к дереву базы данных.
  }
  {
    Окно <a Tree>дерева</a> может показать вам все ходы, сыгранные с текущей позиции, но если вы также хотите увидеть все приказы на ход, достигшие этой позиции, вы можете найти их, создав <a OpReport>отчет об открытии </a>.
  }
  {
    Чтобы быстро импортировать свои собственные игры с онлайн-сайтов, используйте <b>Импортировать мой Lichess</b> или <b>Импортировать мой шахматный сайт</b> из меню <b>Файл</b>. Просто введите свое имя пользователя и дату начала, чтобы загрузить игры с полными метаданными.
  }
  {
    В <a GameList>список игр</a> окне нажмите левую или правую кнопку мыши на заголовке каждого столбца, чтобы отрегулировать его ширину.
  }
  {
    С <a PInfo>информация об игроке</a> (просто щелкните имя любого игрока в области информации об игре под шахматной доской главного окна, чтобы открыть его), вы можете легко установить <a Searches Filter>фильтр</a> чтобы включить все игры определенного игрока с определенным результатом, щелкнув любое отображаемое значение <red>красным текстом</red>.
  }
  {
    При изучении дебюта может быть очень полезно сделать <a Searches Board>поиск доски</a> с <b>Пешки</b> или <b>Файлы</b> опцион на важную дебютную позицию, так как это может выявить другие дебюты, которые достигают той же пешечной структуры.
  }
  {
    В области информации об игре (под шахматной доской) вы можете нажать правую кнопку мыши, чтобы вызвать меню для ее настройки. Например, вы можете заставить scidCommunity скрывать следующий ход, что полезно для тренировки, играя в игру с угадыванием ходов.
  }
  {
    Если вы часто работаете с большим количеством баз данных <a Maintenance>обслуживание</a> в большой базе данных вы можете выполнять несколько задач по обслуживанию одновременно, используя команду <a Maintenance Cleaner>чище</a>.
  }
  {
    Окно <a PGN>PGN</a> содержит кнопки быстрого доступа для загрузки текущей игры на <b>Lichess.org</b> или <b>Chess.com</b>. Это позволяет вам мгновенно использовать их мощный облачный движок для анализа и обмена данными.
  }
  {
    Если у вас большая база данных, в которой большинство игр имеют EventDate, и вы хотите, чтобы игры располагались в порядке дат, рассмотрите возможность <a Sorting>сортировка</a> это по EventDate, затем Event вместо Date, then Event, поскольку это поможет сохранить вместе игры в одном турнире с разными датами (конечно, при условии, что все они имеют одинаковую EventDate).
  }
  {
    Прежде чем <a Maintenance Twins>удалять игры-близнецы</a>, рекомендуется <a Maintenance Spellcheck>проверить орфографию</a> в вашей базе данных, так как это позволит scidCommunity найти больше близнецов и пометить их для удаления.
  }
  {
    <a Flags>Флаги</a> полезны для маркировки игр базы данных с характеристиками, которые вы, возможно, захотите найти позже, например пешечная структура, тактика и т. д. Вы можете осуществлять поиск по флагам с помощью <a Searches Header>поиска по заголовку</a>.
  }
  {
    Чтобы найти наиболее известные игры (с противниками с высоким рейтингом), достигшие определенной позиции, откройте окно <a Tree>дерева</a> и оттуда откройте список лучших игр. Вы даже можете ограничить список лучших игр, чтобы показывать только игры с определенным результатом.
  }
  {
    Используйте кнопку <b>chessdb Engine Tree</b> в окне <a PGN>PGN</a>, чтобы просмотреть облачную базу данных <b>ChessDB.cn</b>. Он содержит миллиарды предварительно проанализированных позиций и компьютерных оценок практически для любого открытия.
  }
  {
    Отличный способ изучить дебют, используя большую базу данных игр, — включить режим обучения в окне <a Tree>дерева</a>, а затем сыграть против базы данных, чтобы увидеть, какие варианты встречаются чаще.
  }
  {
    Если у вас открыты две базы данных и вы хотите видеть статистику <a Tree>tree</a> первой базы данных при просмотре игры из второй базы данных, просто нажмите кнопку <b>Lock</b> в окне дерева, чтобы привязать ее к первой базе данных, а затем переключитесь на вторую базу.
  }
  {
    <a Tmt>поиск турниров</a> не только полезен для поиска конкретного турнира, но также может использоваться для просмотра турниров, в которых недавно участвовал определенный игрок, или просмотра лучших турниров, сыгранных в определенной стране.
  }
  {
    В окне поиска <a Searches Material>Материал/Шаблон</a> определено несколько общих шаблонов, которые могут оказаться полезными для изучения дебютов или миттельшпиля.
  }
  {
    При поиске конкретной материальной ситуации в окне поиска <a Searches Material>Материал/Шаблон</a> часто бывает полезно ограничить поиск играми, совпадающими хотя бы по нескольким полуходам, чтобы исключить игры, в которых искомая ситуация возникала лишь кратковременно.
  }
  {
    Если вы достигли эндшпиля с 7 или менее фигурами, нажмите кнопку <b>Table Base</b> в окне <a PGN>PGN</a>, чтобы получить точный анализ баз таблиц эндшпиля Lichess.
  }
  {
    Если у вас есть важная база данных, которую вы не хотите случайно изменить, выберите <b>Только чтение...</b> в меню <b>Файл</b> после ее открытия или измените права доступа к ее файлу так, чтобы она была доступна только для чтения.
  }
  {
    Если вы используете XBoard или WinBoard (или какую-либо другую шахматную программу, которая может копировать шахматную позицию в стандартной нотации FEN в буфер обмена) и хотите скопировать ее текущую шахматную позицию в scidCommunity, самый быстрый и простой способ — выбрать <b>Копировать позицию</b> из меню «Файл» в XBoard/WinBoard, а затем <b>Вставить стартовую доску </b> из меню «Правка» в scidCommunity.
  }
  {
    В <a Searches Header>поиск по заголовку</a>, имена игроков/событий/мест/раундов не чувствительны к регистру и совпадают в любом месте имени. Вместо этого вы можете выполнить поиск по подстановочным знакам с учетом регистра (где «?» = любой одиночный символ, а «*» = ноль или более символов), введя текст поиска «в кавычках». Например, введите «*BEL» (с кавычками) в поле сайта, чтобы найти все игры, сыгранные в Бельгии, но не в Белграде.
  }
  {
    Если вы хотите исправить ход в игре, не теряя при этом всех ходов, сыгранных после него, откройте окно <a Import>Импорт</a>, нажмите кнопку <b>Вставить текущую игру</b>, отредактируйте неправильный ход и затем нажмите <b>Импорт</b>.
  }
  {
    Если у вас загружен файл классификации ECO, вы можете перейти к самой глубокой засекреченной позиции в текущей игре с помощью <b>Определить открытие </b> в меню <b>Игра</b> (сочетание клавиш: Ctrl+Shift+D).
  }
  {
    Будьте в курсе последних игр со всего мира, используя <b>Загрузить TWIC Games</b> в меню <b>Инструменты</b>. Он автоматически загружает и открывает последний еженедельный PGN из <b> The Week In Chess </b>.
  }
  {
    Если вы хотите проверить размер файла или дату его последнего изменения перед его открытием, используйте команду <a Finder>поиск файлов</a> чтобы открыть его.
  }
  {
    Ан <a OpReport>вступительный отчет</a> отлично подходит для получения дополнительной информации о конкретной позиции. Вы можете увидеть, насколько хорошо он набирает очки, приводит ли он к частым коротким ничьим и общим позиционным темам.
  }
  {
    Вы можете добавить наиболее распространенные символы аннотации (!, !?, += и т. д.) к текущему перемещению или позиции с помощью сочетаний клавиш без необходимости использования <a Comment>редактора комментариев</a> — например, введите "!" затем клавишу Return, чтобы добавить "!" символ аннотации. Подробности смотрите на странице справки <a Moves>Ввод шахматных ходов</a>.
  }
  {
    Если вы просматриваете вакансии в базе данных с помощью <a Tree>дерево</a>, вы можете увидеть полезный обзор того, насколько хорошо текущий дебют забивается в последнее время и между игроками с высоким рейтингом, открыв окно статистики (сочетание клавиш: Ctrl+I).
  }
  {
    После <a Searches>поиск</a>, вы можете легко просмотреть все подходящие игры, удерживая нажатой кнопку <b>Ctrl</b> и нажав кнопку <b>Вверх</b> или <b>Вниз</b> клавиша для загрузки предыдущего или следующего <a Searches Filter>фильтр</a> игра.
  }
  {
    Windows можно закрепить, отметив соответствующий пункт в меню параметров. Вкладки можно перетаскивать из одного блокнота в другой и размещать их, щелкнув правой кнопкой мыши виджет вкладок.
  }
}
