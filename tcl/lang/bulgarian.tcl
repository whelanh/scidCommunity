# Copyright (C) 2025-2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later

# Text for menu names and status bar help messages in Japanese.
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
# 

proc setLanguage_g {} {

# File menu:
menuText g File "Файл" 0
menuText g FileNew "Нов..." 0 {Създайте нова база данни Scid}
menuText g FileOpen "отворен..." 0 {Отворете съществуваща база данни Scid}
menuText g FileClose "затвори" 0 {Затворете активната база данни Scid}
menuText g FileFinder "Търсач" 0 {Отворете прозореца File Finder}
menuText g FileBookmarks "Отметки" 0 {Меню с отметки}
menuText g FileBookmarksAdd "Добавяне на отметка" 0 \
  {Маркирайте текущата игра и позиция в базата данни}
menuText g FileBookmarksFile "Файлова отметка" 0 \
  {Запишете отметка за текущата игра и позиция}
menuText g FileBookmarksEdit "Редактиране на отметки..." 0 \
  {Редактирайте менютата с отметки}
menuText g FileBookmarksList "Показване на папки като единичен списък" 0 \
  {Показвайте папките с отметки като единичен списък, а не подменюта}
menuText g FileBookmarksSub "Показване на папки като подменюта" 0 \
  {Показвайте папките с отметки като подменюта, а не единичен списък}
menuText g FileMaint "Поддръжка" 0 {Scid инструменти за поддръжка на бази данни}
menuText g FileMaintWin "Прозорец за поддръжка" 0 \
  {Отворете/затворете прозореца за поддръжка на база данни Scid}
menuText g FileMaintCompact "Компактна база данни..." 0 \
  {Компактни файлове с бази данни, премахване на изтрити игри и неизползвани имена}
menuText g FileMaintClass "ECO-Classify Games..." 2 \
  {Преизчислете ECO кода на всички игри}
menuText g FileMaintSort "Сортиране на база данни..." 0 \
  {Сортирайте всички игри в базата данни}
menuText g FileMaintDelete "Изтриване на Twin Games..." 0 \
  {Намерете игри близнаци и ги настройте да бъдат изтрити}
menuText g FileMaintTwin "Прозорец за двойна проверка" 0 \
  {Отворете/актуализирайте прозореца Twin checker}
menuText g FileMaintName "Правопис на име" 0 {Инструменти за редактиране и изписване на имена}
menuText g FileMaintNameEditor "Редактор на имена" 0 \
  {Отворете/затворете прозореца на редактора на имена}
menuText g FileMaintNamePlayer "Проверка на правописа на имената на играчите..." 11 \
  {Проверка на правописа на имената на играчите с помощта на файла за проверка на правописа}
menuText g FileMaintNameEvent "Имена на събития за проверка на правописа..." 11 \
  {Проверете имената на събитията с помощта на файла за проверка на правописа}
menuText g FileMaintNameSite "Имена на сайтове за проверка на правописа..." 11 \
  {Проверка на правописа на имената на сайтове с помощта на файла за проверка на правописа}
menuText g FileMaintNameRound "Проверка на правописа на кръгли имена..." 11 \
  {Правописна проверка на имената с помощта на файла за проверка на правописа}
menuText g FileReadOnly "Само за четене..." 0 \
  {Третирайте текущата база данни като само за четене, предотвратявайки промени}
menuText g FileSwitch "Превключете към база данни" 0 \
  {Превключете към друга отворена база данни}
menuText g FileOpenLichessTournament "Открит турнир по шах" 0 {Изтеглете и отворете предавания на турнири Lichess на живо}
menuText g FileImportLichess "Импортирайте моя Lichess" 0 {Импортирайте игри от вашия Lichess акаунт}
menuText g FileImportChessCom "Импортирайте моя chess.com" 0 {Импортирайте игри от вашия акаунт в chess.com}
menuText g FileExit "Изход" 1 {Излез от Scid}
menuText g FileMaintFixBase "Ремонтна база" 0 {Опитайте се да поправите повредена база}

# Edit menu:
menuText g Edit "Редактиране" 0
menuText g EditAdd "Добавете вариация" 0 {Добавете вариант на този ход в играта}
menuText g EditDelete "Изтриване на вариант" 0 {Изтрийте вариант за този ход}
menuText g EditFirst "Направете първа вариация" 5 \
  {Популяризирайте вариант, за да бъдете първи в списъка}
menuText g EditMain "Насърчаване на вариацията към основната линия" 21 \
  {Популяризирайте вариант, за да бъде основната линия}
menuText g EditStrip "Съблечете се" 3 {Отстранете коментари или варианти от тази игра}
menuText g EditUndo "Отмяна" 0 {Отмяна на последната промяна в играта}
menuText g EditRedo "Повторете" 0 {Повторете последната промяна в играта}
menuText g EditStripComments "Коментари" 0 \
  {Премахнете всички коментари и анотации от тази игра}
menuText g EditStripCommentsNotAnnos "Коментари, без анотации" 0 \
  {Премахнете коментарите, но запазете анотациите (NAGs) от тази игра}
menuText g EditStripVars "Вариации" 0 {Отстранете всички варианти от тази игра}
menuText g EditStripAll "Коментари и вариации" 0 \
  {Премахнете всички коментари, анотации и вариации от тази игра}
menuText g EditStripBegin "Движи се от самото начало" 1 \
  {Стрип се движи от началото на играта}
menuText g EditStripEnd "Придвижва се до края" 0 \
  {Strip се придвижва до края на играта}
menuText g EditReset "Празна база клипове" 0 \
  {Нулирайте базата клипове, за да бъде напълно празна}
menuText g EditCopy "Копирайте тази игра в Clipbase" 0 \
  {Копирайте тази игра в базата данни Clipbase}
menuText g EditPaste "Поставете последната игра на Clipbase" 0 \
  {Поставете активната игра Clipbase тук}
menuText g EditPastePGN "Поставяне на текст от клипборда като PGN игра..." 18 \
  {Интерпретирайте текста на клипборда като игра в PGN нотация и го поставете тук}
menuText g EditNullMove "Нулево движение" 0 {Вмъкване на нулев ход (пропускане на ход)}
menuText g EditSetup "Настройване на начална дъска..." 0 \
  {Задайте началната позиция за тази игра}
menuText g EditCopyBoard "Копиране на позиция" 6 \
  {Копирайте текущата дъска в нотация FEN в избрания текст (клипборд)}
menuText g EditPasteBoard "Поставете начална дъска" 12 \
  {Задайте началната дъска от текущия избор на текст (клипборд)}
menuText g ConfigureScid "Предпочитания..." 0 {Конфигурирайте всички опции за SCID}

# Game menu:
menuText g Game "Игра" 0
menuText g GameNew "Нова игра" 0 {Нулирайте до празна игра}
menuText g GameFirst "Заредете първата игра" 5 {Заредете първата филтрирана игра}
menuText g GamePrev "Зареждане на предишна игра" 5 {Заредете предишната филтрирана игра}
menuText g GameReload "Повторно зареждане на текущата игра" 3 \
  {Презаредете тази игра, като отхвърлите всички направени промени}
menuText g GameNext "Зареждане на следващата игра" 7 {Заредете следващата филтрирана игра}
menuText g GameLast "Зареждане на последната игра" 8 {Заредете последната филтрирана игра}
menuText g GameRandom "Заредете произволна игра" 8 {Заредете произволна филтрирана игра}
menuText g GameNumber "Зареждане на номер на игра..." 5 \
  {Заредете игра, като въведете нейния номер}
menuText g GameReplace "Запазване: Замяна на играта..." 6 \
  {Запазете тази игра, като замените старата версия}
menuText g GameAdd "Запазване: Добавяне на нова игра..." 6 \
  {Запазете тази игра като нова игра в базата данни}
menuText g GameDelete "Изтриване на играта" 0 {Превключване на флага за изтриване на текущата игра}
menuText g GameDeepest "Идентифицирайте отваряне" 0 \
  {Отидете до най-дълбоката игрова позиция, посочена в книгата ECO}
menuText g GameGotoMove "Към номера на преместване..." 5 \
  {Отидете до определен номер на ход в текущата игра}
menuText g GameNovelty "Намерете новост..." 7 \
  {Намерете първия ход на тази игра, който не е игран преди}
menuText g PlayTournament "Играйте турнир..." 0 \
    {Играйте турнир по двигатели}

# Search Menu:
menuText g Search "Търсене" 0
menuText g SearchQuickFind "Бързо намиране..." 0 {Команди за търсене, прозорци, бази данни, отвори, машини, предпочитания и помощ}
menuText g SearchReset "Нулиране на филтъра" 0 {Нулирайте филтъра, така че всички игри да бъдат включени}
menuText g SearchResetAll "Нулиране на филтри във всички отворени бази данни" 0 {Включете всяка игра във филтъра на всяка отворена база данни}
menuText g SearchNegate "Филтър за отхвърляне" 0 {Отхвърлете филтъра, за да включите само изключени игри}
menuText g SearchCurrent "Настоящ борд..." 0 {Търсете текущата позиция на борда}
menuText g SearchHeader "Заглавка..." 0 {Търсене по информация за заглавка (играч, събитие и т.н.).}
menuText g SearchMaterial "Материал/модел..." 0 {Търсене на материали или шаблони на дъски}
menuText g SearchMoves "движи се..." 0 {Търсете последователност от ходове в основната линия}
menuText g SearchCQL "CQL..." 0 {Търсене със заявка Chess Query Language}
menuText g SearchComments "Търсене на коментари..." 0 {Търсете коментарите на игрите в текущия филтър}
menuText g SearchUsing "Използване на файл за търсене..." 0 {Търсете с помощта на SearchOptions файл}

# Windows menu:
menuText g Windows "Windows" 0
menuText g WindowsComment "Редактор на коментари" 0 {Отворете/затворете редактора на коментари}
menuText g WindowsGList "Списък с игри" 0 {Отваряне/затваряне на прозореца със списък с игри}
menuText g WindowsPGN "PGN прозорец" 0 \
  {Отворете/затворете прозореца PGN (нотация на играта).}
menuText g WindowsPList "Търсач на играчи" 2 {Отворете/затворете инструмента за търсене на играчи}
menuText g WindowsTmt "Търсене на турнири" 2 {Отворете/затворете инструмента за търсене на турнири}
menuText g WindowsSwitcher "Превключвател на бази данни" 0 \
  {Отворете/затворете прозореца на Database Switcher}
menuText g WindowsMaint "Прозорец за поддръжка" 0 \
  {Отворете/затворете прозореца за поддръжка}
menuText g WindowsECO "ЕКО браузър" 0 {Отворете/затворете прозореца на ECO Browser}
menuText g WindowsStats "Прозорец за статистика" 0 \
  {Отваряне/затваряне на прозореца със статистика на филтъра}
menuText g WindowsTree "Прозорец на дърво" 0 {Отворете/затворете прозореца на дървото}
menuText g WindowsBook "Прозорец на книгата" 0 {Отворете/затворете прозореца на книгата}
menuText g WindowsCorrChess "Прозорец за кореспонденция" 0 {Отворете/затворете прозореца за кореспонденция}
menuText g WindowsGraph "Графика за анализ" 0 {Отворете прозореца Графика с времена на ходове и оценки}
menuText g WindowsWebInterface "Уеб интерфейс" 0 {Стартирайте уеб интерфейса и го отворете във вашия уеб браузър (той обслужва вашата папка с бази и наскоро използвани бази данни)}
menuText g WindowsWebStop "Спрете уеб интерфейса" 1 {Спрете уеб интерфейса}
menuText g WindowsPresentationBoard "Табло за представяне" 0 {Отваряне/затваряне на прозорец само за платка, който следва основната платка, за проектор или втори екран}
menuText g WindowsPresentationFreeze "Замразяване на таблото за представяне" 0 {Спрете/възобновете презентационната дъска, така че играта да може да се навигира, без публиката да я вижда}
translate g PresentationFrozen {Frozen - таблото за презентации не следва}

menuText g WindowsEPD "EPD прозорец..." 0 {Отворете прозорец на редактор на EPD (файл с позиция).}

# EPD window:
translate g EpdPasteAnal {Анализ на паста}
translate g EpdSortOpcodes {Сортиране на кодовете за операции}
translate g EpdAddPosition {Добавяне на позиция}
translate g EpdFindPos {Намерете позиция в играта}
translate g EpdAnalPosition {Анализ на позициите...}
translate g EpdStripOpcodes {Изтриване на кодове за операции...}
translate g EpdAnnotateTime {Секунди на позиция}
translate g EpdCountBestMoves {Пребройте най-добрите ходове}
translate g EpdSaveLog {Запазете резултатите във файл}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate g EpdAnalysisTitle {EPD анализ}
translate g EpdAnalysisRunning {Друг EPD анализ вече се изпълнява.}
translate g EpdAnalysisMinTime {Времето за анализ трябва да бъде поне 1 секунда.}
translate g EpdAnalysisStartFailed {Неуспешно стартиране на машината за анализ: %s}
translate g EpdAnalysisError {Грешка в анализа на EPD: %s}
translate g EpdAnalysisStopped {Анализът е спрян.}
translate g EpdAnalysisStopping {Спиране...}
translate g EpdEngineNotStarted {двигателят не стартира търсенето}
translate g EpdEngineNoResult {двигателят не даде резултат}
translate g EpdSearchAlreadyRunning {вече тече търсене}
translate g EpdNoEngineConfigured {не е конфигуриран двигател}
translate g EpdOnlyUci {Поддържат се само UCI двигатели}
translate g EpdEngineDisconnected {двигателят се разкачи}
translate g EpdEngineNoAnswer {двигателят не отговори}
translate g EpdDontSave {Не спестявайте}
translate g EpdReadOnly {само за четене}
translate g EpdAltered {променен}
translate g EpdNoMoves {никакви движения}
translate g positions {позиции}
translate g EpdDeleteRow {Изтриване на ред}
translate g EpdCloseWarning {Този EPD файл е променен.\nИскате ли да го запазите?}
translate g EpdDeletePosition {Изтриване на позиция}
translate g EpdCopyRecord {Копиране на запис}
translate g EpdPasteRecord {Поставяне на запис}

# Tools menu:
menuText g Tools "Инструменти" 0
menuText g ToolsConfigureEngines "Конфигуриране на двигатели" 10 {Управлявайте конфигурацията на двигателите}
menuText g ToolsEngineWindow "Прозорец на двигателя..." 0 {Отворете прозорец на шах машина}
menuText g ToolsCross "Кръстосана маса" 0 {Показване на турнирна таблица за тази игра}
menuText g ToolsFilterGraph "отн. Филтърна графика" 12 {Отваряне/затваряне на прозореца на графиката на филтъра за относителни стойности}
menuText g ToolsAbsFilterGraph "Абс. Филтърна графика" 7 {Отворете/затворете прозореца на филтърната графика за абсолютни стойности}
menuText g ToolsOpReport "Доклад за отваряне" 0 {Генериране на начален отчет за текущата позиция}
menuText g ToolsOpenBaseAsTree "Отворена основа като дърво..." 0   {Отворете база и я използвайте в дървовидния прозорец}
menuText g ToolsOpenRecentBaseAsTree "Отворете скорошната база като дърво" 0   {Отворете скорошна база и я използвайте в дървовидния прозорец}
menuText g ToolsTracker "Проследяване на парчета"  6 {Отворете прозореца на Piece Tracker}
menuText g ToolsTraining "обучение"  0 {Инструменти за обучение (тактики, отваряния,...)}
menuText g ToolsPlayVsEngine "Играйте срещу двигател"  0 {Играйте игра срещу шах двигател}
menuText g ToolsTrainOpenings "Отвори"  0 {Тренирайте с репертоар}
menuText g ToolsTrainTactics "Тактика"  0 {Решете тактика}
menuText g ToolsTrainFindBestMove "Намерете най-добрия ход"  0 {Намерете най-добрия ход}
menuText g ToolsTrainFics "Играйте на FICS"  0 {Играйте на freechess.org}
menuText g ToolsEngineTournament "Турнир по двигателя"  0 {Стартирайте турнир между шахматни машини}
menuText g ToolsTimeAnalysis "Анализ на времето" 0 {Показване на времева графика на часовника за текущата игра}
menuText g ToolsBookTuning "Резервирайте тунинг" 0 {Резервирайте тунинг}
menuText g ToolsCtgConvert "Преобразувайте CTG в OBR..." 0 {Конвертирайте книга ChessBase CTG в книга OpenBook Rich (.obr).}
menuText g ToolsOpeningBuilder "Builder се отваря..." 0 {Добавете към отворената игра, от позицията на дъската, репертоарните линии за изучаване}
menuText g ToolsRapidAnnotate "Анотирайте от графиката на резултатите" 0 {Напишете оценките и анотациите на графиката на резултатите на двигателя в текущата игра (Ctrl+Shift+A)}
menuText g ToolsDownloadTWIC "Изтеглете TWIC игри" 0 {Изтеглете най-новите игри The Week In Chess (TWIC).}
menuText g ToolsConnectHardware "Свързване на хардуер" 8 {Свържете външен хардуер}

menuText g ToolsPInfo "Информация за играча"  0 \
  {Отворете/актуализирайте прозореца с информация за играча}
menuText g ToolsPlayerReport "Доклад на играч..." 3 \
  {Генерирайте отчет за играч}
menuText g ToolsRating "Рейтингова графика" 0 \
  {Направете графика на историята на рейтингите на играчите в текущата игра}
menuText g ToolsExpCurrent "Експортиране на текущата игра" 8 \
  {Запишете текущата игра в текстов файл}
menuText g ToolsExpCurrentPGN "Експортиране на играта в PGN файл..." 15 \
  {Запишете текущата игра в PGN файл}
menuText g ToolsExpCurrentHTML "Експортиране на играта в HTML файл..." 15 \
  {Запишете текущата игра в HTML файл}
menuText g ToolsExpCurrentHTMLJS "Експортирайте играта в HTML и JavaScript файл..." 15 {Напишете текущата игра в HTML и JavaScript файл}
menuText g ToolsExpCurrentRTF "Експортиране на играта в RTF файл..." 15 \
  {Запишете текущата игра в RTF файл, запазвайки форматирането на коментара}
menuText g ToolsExpFilter "Експортиране на всички филтрирани игри" 1 \
  {Запишете всички филтрирани игри в текстов файл}
menuText g ToolsExpFilterPGN "Експортиране на филтър към PGN файл..." 17 \
  {Запишете всички филтрирани игри в PGN файл}
menuText g ToolsExpFilterHTML "Експортиране на филтър в HTML файл..." 17 \
  {Запишете всички филтрирани игри в HTML файл}
menuText g ToolsExpFilterHTMLJS "Експортиране на филтър в HTML и JavaScript файл..." 17 {Запишете всички филтрирани игри в HTML и JavaScript файл}
menuText g ToolsExpFilterRTF "Експортиране на филтър към RTF файл..." 17 \
  {Запишете всички филтрирани игри в RTF файл, запазвайки форматирането на коментарите}
menuText g ToolsExpFilterCB "Експортиране на филтър към ChessBase..." 17 \
  {Запишете всички филтрирани игри в нова база данни на ChessBase}
menuText g ToolsImportOne "Импортиране на една PGN игра..." 0 \
  {Импортирайте игра от PGN текст}
menuText g ToolsImportFile "Импортиране на игри от PGN файлове..." 7 {Импортиране на игри от PGN файл(ове)}
menuText g ToolsImportExportFolder "Импортиране/експортиране на папка с бази данни..." 0 \
  {Превърнете всеки PGN и ChessBase файл в папка в Scid база данни или всяка Scid база данни в ChessBase}
menuText g DbImportLumbra "Импортирайте Lumbra Gigabase" 7 {Импортирайте Gigabase на Lumbra в нова или отворена база данни, като пропускате игрите, които вече има}
menuText g DbImportAjedrezCorr "Импортирайте кореспонденция в Ajedrez" 8 {Изтеглете игрите за кореспонденция на Ajedrez Data в нова или отворена база данни, като пропускате игрите, които вече има}
menuText g DbImportAjedrezOTB "Внос Ajedrez OTB" 16 {Изтеглете игрите на борда на Ajedrez Data в нова или отворена база данни, като пропускате игрите, които вече има}
menuText g DbImportMillionBase "Импортирайте MillionBase" 7 {Изтеглете MillionBase 3.45 в нова или отворена база данни, като пропускате игрите, които вече има}
menuText g ToolsDownloadManager "Мениджър на изтегляния..." 0 {Изтеглете двигатели, облачни двигатели, бази данни и проучвания}
menuText g FileImportRTF "Импортиране на RTF игра..." 0 \
  {Импортирайте игра от RTF файл, създаден от scidCommunity}
menuText g ToolsStartEngine1 "Стартирайте двигател 1" 13  {Стартирайте двигател 1}
menuText g ToolsStartEngine2 "Стартирайте двигател 2" 13  {Стартирайте двигател 2}
menuText g ToolsCaptureBoard "Заснемане на текущата дъска..." 5  {Запазете текущата дъска като изображение.}

# Play menu
menuText g Play "Играйте" 0
menuText g LichessPuzzles "Пъзели за шах" 0 {Решавайте пъзелите Lichess интерактивно}
menuText g Woodpecker "Метод на кълвача" 0 {Тренирайте тактики на цикли: един и същ набор, всеки път по-бързо}

# --- Correspondence Chess
menuText g CCResign "Подай си оставката" 1 {Подайте оставка (не чрез имейл)}
menuText g CCClaimDraw "Теглене на искове" 6 {Изпратете ход и заявете равенство (не чрез имейл)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText g Options "Опции" 0
menuText g OptionsBoardGraphics "Квадрати..." 0 {Изберете текстури за квадрати}
translate g OptionsBGW {Изберете текстура за квадрати}
translate g OptionsBoardGraphicsText {Изберете графични файлове за бели и черни квадрати:}
menuText g OptionsBoardNames "Моите имена на играчи..." 0 {Редактиране на имената на играчите ми}
menuText g OptionsExport "Експортиране" 0 {Променете опциите за експортиране на текст}
menuText g OptionsExportPGNText "PGN текст на файла" 0
menuText g OptionsExportHTMLText "Текст на HTML файл" 0
menuText g OptionsFonts "Шрифтове" 0 {Смяна на шрифтове}
menuText g OptionsFontsRegular "Редовен" 0 {Променете обикновения шрифт}
menuText g OptionsFontsMenu "Меню" 0 {Променете шрифта на менюто}
menuText g OptionsFontsSmall "малък" 0 {Променете малкия шрифт}
menuText g OptionsFontsTiny "Малък" 0 {Променете малкия шрифт}
menuText g OptionsFontsFixed "Фиксиран" 0 {Променете шрифта с фиксирана ширина}
menuText g OptionsGInfo "Информация за играта" 0 {Опции за информация за играта}
menuText g OptionsLanguage "език" 0 {Изберете език на менюто}
menuText g OptionsMovesTranslatePieces "Превеждайте парчета" 0 {Преведете първата буква на частите}
menuText g OptionsMovesHighlightLastMove "Маркирайте последния ход" 0 {Маркирайте последния ход}
menuText g OptionsMovesHighlightLastMoveDisplay "Покажи площад" 0 {Показване на последния ход Маркиране}
menuText g OptionsMovesHighlightLastMoveWidth "ширина" 0 {Дебелина на линията}
menuText g OptionsMovesHighlightLastMoveColor "Цвят" 0 {Цвят на линията}
menuText g OptionsMovesHighlightLastMoveArrow "Показване на стрелка" 0 {Показване на стрелка с подчертаване}
menuText g OptionsMovesHighlightLastMoveNag "Показване на символи за пояснения" 0
menuText g OptionsMovesHighlightLastMoveEval "Показване на символи за оценка" 0
menuText g OptionsMoves "се движи" 0 {Опции за преместване на вход}
menuText g OptionsGamelist "Списък с игри" 0 {Опции за списък с игри}
menuText g OptionsMovesAnimate "Време за анимация" 1 \
  {Задайте времето, използвано за анимиране на движенията}
menuText g OptionsMovesDelay "Закъснение във времето за автоматично пускане..." 1 \
  {Задайте времето за забавяне за режим на автоматично възпроизвеждане}
menuText g OptionsMovesCoord "Въвеждане на координатно преместване" 0 \
  {Приемане на запис за преместване в стил на координати (напр. "g1f3")}
menuText g OptionsMovesSuggest "Показване на предложените ходове" 0 \
  {Включване/изключване на предложение за движение}
menuText g OptionsShowVarPopup "Показване на прозореца с варианти" 0 {Включете/изключете показването на прозорец с вариации}
menuText g OptionsRepetitionAlert "Сигнали за повторение" 0 {Как да обявим повторна позиция}
menuText g OptionsRepetitionOff "Изкл" 0 {Не обявявайте повторения}
menuText g OptionsRepetitionBanner "Банер" 0 {Показване на неблокиращ банер, който избледнява сам}
menuText g OptionsRepetitionDialog "Изскачащ диалогов прозорец" 0 {Показване на модален диалогов прозорец, който трябва да бъде отхвърлен}
translate g RepetitionTwice {2-кратно повторение}
translate g RepetitionThreefold {Теглене - 3-кратно повторение}
menuText g OptionsMovesSpace "Добавете интервали след номера на хода" 0 {Добавете интервали след номера на хода}
menuText g OptionsMovesEngineMoveNumbers "Преместване на числа в прозореца на двигателя" 0 {Показване на номерата на ходовете на редовете на прозореца на двигателя}
menuText g OptionsMovesLichess "Lichess/ChessBase формат за анотации" 0 {Използвайте формат Lichess/ChessBase за квадратни маркери и стрелки}
menuText g OptionsMovesKey "Завършване на клавиатурата" 0 \
  {Включете/изключете автоматичното завършване при движение на клавиатурата}
menuText g OptionsMovesShowVarArrows "Показване на стрелки за вариации" 0 {Включете/изключете стрелките, показващи ходове във варианти}
menuText g OptionsMovesShowEngineVariationArrows "Показване на стрелки за вариации на двигателя" 0 {Включете/изключете стрелките, показващи линии за вариация на двигателя в режим multiPV}
menuText g OptionsMovesGlossOfDanger "Цветно кодиран блясък на опасност" 0 {Включете/изключете цветно кодирания блясък на опасност}
translate g OptionsGlistWheelRows {Редове на прорез на колело}
translate g OptionsMovesTreeDepth {Дълбочина на движение на прозореца на дървото по подразбиране}
translate g OptionsMovesEnginePvLength {Дължина на PV дисплея на двигателя}
translate g OptionsMovesEngineHistory {Показване на хронологията на търсенето в двигателя}
menuText g OptionsNumbers "Числов формат" 0 {Изберете числовия формат}
menuText g OptionsTheme "Тема" 0 {Промяна на външния вид на интерфейса}
menuText g OptionsWindows "Windows" 0 {Опции за прозорци}
menuText g OptionsSounds "Звуци" 2 {Конфигуриране на звуци за известяване на движение}
menuText g OptionsResources "ресурси..." 0 {Изберете файлове и папки с ресурси}
menuText g OptionsWindowsDock "Докинг прозорци" 0 {Док прозорци (необходимо е рестартиране)}
menuText g OptionsQuickFindBar "Показване на лентата за бързо намиране" 5 {Показване или скриване на лентата за търсене за бързо намиране в горната част на главния прозорец}
menuText g OptionsWindowsSaveLayout "Запазване на оформлението" 0 {Запазване на оформлението}
menuText g OptionsWindowsRestoreLayout "Възстановяване на оформлението" 0 {Възстановяване на оформлението}
menuText g OptionsResetGeometry "Нулиране на геометрията на прозореца" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText g OptionsLayoutDefault "1 (по подразбиране)" 0
menuText g OptionsWindowsShowGameInfo "Показване на информация за играта" 0 {Показване на информация за играта}
menuText g OptionsWindowsAutoLoadLayout "Автоматично зареждане на първото оформление" 0 {Автоматично зареждане на първото оформление при стартиране}
menuText g OptionsECO "ECO файл" 7 {Заредете файла с ECO класификация}
menuText g OptionsSpell "Файл за проверка на правописа" 11 \
  {Заредете файла за правописна проверка на Scid}
menuText g OptionsTable "Директория на таблична база" 10 \
  {Изберете файл с таблична база; всички таблични бази в неговата директория ще бъдат използвани}
menuText g OptionsRecent "Последни файлове" 0 {Променете броя на последните файлове, показани в менюто Файл}
menuText g OptionsBooksDir "Указател с книги" 0 {Задава директорията за отваряне на книги}
menuText g OptionsTacticsBasesDir "Бази директория" 0 {Задава директорията на тактическите (тренировъчни) бази}
menuText g OptionsPhotosDir "Директория със снимки" 0 {Задава директорията с бази за снимки}
menuText g OptionsThemeDir "Файл с тема(и)."  0 {Заредете пакетен файл с GUI тема}
translate g OptionsThemeOmarchy {Следвайте темата Omarchy}
menuText g OptionsSave "Опции за запазване" 0 "Save all settable options to the file $::optionsFile"
menuText g OptionsAutoSave "Опции за автоматично запазване при излизане" 0 \
  {Автоматично запазване на всички опции при излизане от Scid}

# Help menu:
menuText g Help "Помощ" 0
menuText g HelpContents "Съдържание" 0 {Показване на страницата с помощно съдържание}
menuText g HelpIndex "Индекс" 0 {Показване на индексната страница за помощ}
menuText g HelpGuide "Кратко ръководство" 0 {Показване на помощната страница за бързо ръководство}
menuText g HelpHints "Съвети" 0 {Показване на помощната страница за съвети}
menuText g HelpContact "Информация за контакт" 1 {Показване на помощната страница с информация за контакт}
menuText g HelpTip "Съвет на деня" 0 {Покажете полезен съвет на Scid}
menuText g HelpStartup "Стартов прозорец" 0 {Покажете прозореца за стартиране}
menuText g HelpAbout "За" 0 {Информация за ScidCommunity}
menuText g UpdateCheck "Проверете за актуализации" 0 {Проверете за нова версия на scidCommunity}
translate g UpdateChecking "Проверка за актуализации..."
translate g UpdateUpToDate "Вие използвате най-новата версия на scidCommunity (%s)."
translate g UpdateAvailable "Налична е нова версия на scidCommunity: %s\n\nВ момента изпълнявате %s."
translate g UpdateDownloadInstall "Изтеглете и инсталирайте"
translate g UpdateViewRelease "Преглед на бележките по изданието"
translate g UpdateNotNow "Не сега"
translate g UpdateCheckFailed "scidCommunity не можа да провери за актуализации. Моля, проверете вашата интернет връзка и опитайте отново."
translate g UpdateInstallConfirm "scidCommunity %s ще бъде изтеглен и инсталиран.\n\nscidCommunity ще се затвори, когато изтеглянето приключи, след което стартирайте инсталатора."
translate g UpdateDownloading "Изтегля се scidCommunity %s..."
translate g UpdateDownloaded "Изтеглено %s"
translate g UpdateDownloadFailed "Изтеглянето на актуализацията не бе успешно. Моля, опитайте отново по-късно."

# Toolbar tooltips:
menuText g RotateBoard "Завъртете дъската" 0 {Завъртете дъската}

# Game info box popup menu:
menuText g GInfoHideNext "Скриване на следващия ход" 0
menuText g GInfoMaterial "Показване на материални стойности" 0
menuText g GInfoFEN "Покажи FEN" 5
menuText g GInfoMarks "Покажете цветни квадратчета и стрелки" 5
menuText g GInfoWrap "Опаковайте дълги линии" 0
menuText g GInfoFullComment "Покажи пълния коментар" 10
menuText g GInfoPhotos "Показване на снимки" 5
menuText g GInfoTBNothing "Таблични бази: нищо" 12
menuText g GInfoTBResult "Таблични бази: само резултат" 12
menuText g GInfoTBAll "Таблични бази: резултат и най-добри ходове" 19
menuText g GInfoDelete "(От)Изтриване на тази игра" 4
menuText g GInfoMark "(От)маркиране на тази игра" 4
menuText g GInfoInformant "Конфигурирайте стойностите на информатора" 0

# General buttons:
translate g QuickFindShortcutHint {Ctrl+K}
translate g QuickFindCatAll {Всички}
translate g QuickFindCatCmd {Команди}
translate g QuickFindCatWin {Windows}
translate g QuickFindCatDb {Бази данни}
translate g QuickFindCatChess {Игри и ЕКО}
translate g QuickFindCatPlay {Игра и двигатели}
translate g QuickFindCatPref {Предпочитания}
translate g QuickFindCatHelp {Помощ}
translate g QuickFindSecCmd {Команди и менюта}
translate g QuickFindSecWin {Прозорци и панели}
translate g QuickFindSecDb {Бази данни, файлове и отметки}
translate g QuickFindSecChess {Игри, играчи и откривания (ECO)}
translate g QuickFindSecPlay {Двигатели, игра и обучение}
translate g QuickFindSecPref {Предпочитания}
translate g QuickFindSecHelp {Помощ}
translate g QuickFindPrefixCmd {> Команди}
translate g QuickFindPrefixWin {победа: Windows}
translate g QuickFindPrefixDb {db: Бази данни}
translate g QuickFindPrefixEco {еко: Отвори}
translate g QuickFindPrefixPlayer {играч: Играчи}
translate g QuickFindPrefixGame {игра: Игри}
translate g QuickFindPrefixEng {англ. Двигатели}
translate g QuickFindPrefixPref {pref: Предпочитания}
translate g QuickFindPrefixHelp {? Помощ}
translate g QuickFindViewList {списък}
translate g QuickFindViewGrid {Решетка}
translate g QuickFindShowMore {Покажи още (+%d)}
translate g QuickFindShowLess {Покажи по-малко}
translate g QuickFindSuggested {Предложено}
translate g QuickFindScopedPrefixes {Префикси с обхват}
translate g QuickFindRecentSearches {Последни търсения}
translate g QuickFindClearHistory {ясно}
translate g QuickFindNoHistory {Няма скорошни търсения}
translate g QuickFindNoResults {Няма съответстващи елементи}
translate g QuickFindCountAll {%d резултати}
translate g QuickFindCountTop {Най-горе %d от %d}
translate g QuickFindEmptyHint {Няма намерени съвпадения. Опитайте друга ключова дума или сменете категорията.}
translate g QuickFindFooterHint {↑↓ Навигиране · Въведете Отваряне · Филтър на раздели · Esc Затваряне}
translate g QuickFindBadgeOpen {Отворете}
translate g QuickFindFocusWindow {Фокус или шоу}
translate g QuickFindOpenWindow {отворен прозорец}
translate g QuickFindActive {Активен}
translate g QuickFindSearchGamesFmt {Търсете игри в текущата база данни: %s}
translate g QuickFindSearchGamesSub {Филтрирайте текущата база данни и отворете списъка с игри}
translate g QuickFindUciEngine {UCI Engine · Стартиране на анализ}
translate g QuickFindReasonPlayMode {Режим на игра}
translate g QuickFindReasonNotRunning {Не работи}
translate g QuickFindReasonClipbase {Clipbase}
translate g QuickFindReasonReadOnly {Само за четене}
translate g QuickFindReasonNoGame {Няма заредена игра}
translate g QuickFindReasonEmptyDb {Празна база данни}
translate g QuickFindReasonUnavailable {Недостъпен}

translate g LichessOpenExplore {Lichess OpenExplore}
translate g LichessTitle {Lichess Opening Explorer}
translate g LichessApiTokenReq {Lichess API Token (задължително):}
translate g LichessDatabase {База данни:}
translate g LichessMasters {майстори}
translate g LichessGames {Игри с шах}
translate g LichessPlayer {Играч}
translate g LichessNumMoves {Брой ходове:}
translate g LichessTopGames {Топ игри:}
translate g LichessRecentGames {Скорошни игри:}
translate g LichessSinceYear {От годината:}
translate g LichessUntilYear {До година:}
translate g LichessSinceMonth {От (ГГГГ-ММ):}
translate g LichessUntilMonth {До (ГГГГ-ММ):}
translate g LichessTimeControls {Контрол на времето}
translate g LichessRatingGroups {Рейтингови групи}
translate g LichessPlayerName {Потребителско име на играча:}
translate g LichessPlayerColor {Цвят на играча:}
translate g LichessWhite {Бяло}
translate g LichessBlack {черен}
translate g LichessGameModes {Режими на игра}
translate g LichessRated {Оценен}
translate g LichessCasual {Небрежен}
translate g LichessTokenRequired {Изисква се API токен на Lichess.\n\nОт март 2026 г. Lichess изисква API токен за достъп до Opening Explorer. Моля, въведете своя токен в полето „Lichess API Token“ по-горе.\n\nМожете да създадете токен на: https://lichess.org/account/oauth/token}
translate g LichessPlayerRequired {Моля, въведете потребителско име на Lichess за базата данни на играча.}
translate g LichessQuerying {Запитване за Lichess Отваряне на Explorer...}
translate g LichessFailedQuery {Неуспешно запитване на Lichess Opening Explorer:\n%s}
translate g LichessPositionNotFound {Позицията не е намерена в базата данни %s.\n\nAPI върна:\n%s}
translate g LichessResultsTitle {Lichess Opening Explorer - %s база данни}
translate g LichessSummaryInfo {Общо: %s игри |  Белите печелят: %s (%s%%) |  Равенства: %s (%s%%) |  Черните печелят: %s (%s%%)}
translate g LichessNoGamesFound {Няма намерени игри за тази позиция.}
translate g LichessMoves {Ходове:}
translate g LichessColMove {Движи се}
translate g LichessColWhite {Бяло}
translate g LichessColDraws {равенства}
translate g LichessColBlack {черен}
translate g LichessColTotal {Общо}
translate g LichessColWinPct {печалба%}
translate g LichessColAvgRating {Средна оценка}
translate g LichessColECO {ЕКО}
translate g LichessColOpening {Отваряне}
translate g LichessTopGamesTitle {Топ игри:}
translate g LichessRecentGamesTitle {Скорошни игри:}
translate g LichessColWinner {Победител}
translate g LichessColWhiteRating {W. Рейтинг}
translate g LichessColBlackRating {B. Рейтинг}
translate g LichessColDate {Дата}
translate g LichessLoadGameConfirm {Да се ​​зареди ли играта %s срещу %s (ID: %s) в базата клипове?}
translate g LichessLoadGameTitle {Зареждане на играта}
translate g LichessFetchGameFailed {Неуспешно извличане на играта %s:\n%s}
translate g LichessGameNotFound {Играта %s не е намерена в Lichess.}
translate g LichessImportFailed {Неуспешно импортиране на игра:\n%s}
translate g LichessGameLoaded {Играта се зареди успешно в базата клипове.}

# Lichess Puzzles
translate g LichessPuzzlesTitle {Пъзели за шах}
translate g LichessPuzzlesDailyTitle {Ежедневен пъзел}
translate g LichessPuzzlesQuerying {Запитване за пъзели Lichess...}
translate g LichessPuzzlesFailed {Неуспешно запитване за пъзели Lichess:\n%s}
translate g LichessPuzzlesParseError {Неуспешно анализиране на данните за пъзел}
translate g LichessPuzzlesLoadError {Неуспешно зареждане на позицията на пъзела}
translate g LichessPuzzlesSolve {Твой ред! Намерете най-добрия ход.}
translate g LichessPuzzlesCorrect {Добър ход!}
translate g LichessPuzzlesWrong {Това не е ходът - опитайте нещо друго.}
translate g LichessPuzzlesBestMove {Най-добрият ход!  продължавай...}
translate g LichessPuzzlesSolved {Пъзелът е решен! честито!}
translate g LichessPuzzlesPlaying {Решаване на пъзел...}
translate g LichessPuzzlesStop {Спрете}
translate g LichessPuzzlesNew {Нов пъзел}
translate g LichessPuzzlesHint {Получете подсказка}
translate g LichessPuzzlesViewSolution {Вижте решение}
translate g LichessPuzzlesHintMsg {Вижте частта на %s.}
translate g LichessPuzzlesSolutionMsg {Решение:\n%s}
translate g LichessPuzzlesDifficulty {Трудност:}
translate g LichessPuzzlesDiffEasiest {Най-лесно}
translate g LichessPuzzlesDiffEasier {По-лесно}
translate g LichessPuzzlesDiffNormal {Средно}
translate g LichessPuzzlesDiffHarder {По-трудно}
translate g LichessPuzzlesDiffHardest {Най-трудно}
translate g LichessPuzzlesColor {Играйте като:}
translate g LichessPuzzlesNextColor {Следващ цвят на пъзела:}
translate g LichessPuzzlesSideToMove {Страна за движение}
translate g LichessPuzzlesSolvedTitle {Пъзелът е решен!}
translate g LichessPuzzlesTheme {Тема:}
translate g LichessPuzzlesMix {Здравословен микс}
translate g LichessPuzzlesId {ID на пъзела}
translate g LichessPuzzlesPlays {Пиеси}
translate g LichessPuzzlesThemes {Теми}
translate g LichessPuzzlesPerf {Тип}
translate g LichessPuzzlesClock {Часовник}
translate g LichessPuzzlesRated {Оценен}
translate g LichessPuzzlesGame {Игра}
translate g LichessPuzzlesNoNew {Няма намерени нови пъзели за тези настройки.\n\nОпитайте да промените темата, трудността или цвета на пъзела.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate g ObuilderTitle {Отваряне на Builder}
translate g ObuilderIntro {Добавя към отворената игра, от позицията на дъската, основните линии за изучаване. База данни от игри дава ходовете: вашите са тези, които силните играчи избират, тези на противника са тези, които е вероятно да срещнете. Оценките на двигателя на облака Lichess ги проверяват и преценяват къде завършва всеки ред. Ходовете, които вече са в играта, остават.}
translate g ObuilderRepertoire {Репертоар}
translate g ObuilderLevel {Покритие}
translate g ObuilderLevelTip {Колко от отговорите на противника покрива файлът. Той не избира вашите ходове: средното Ело на опонентите ви и стилът. Бърза подготовка: няколко реда за преглед преди игра. Клуб: най-често срещаните отговори. Турнир: файл за изучаване и игра. Енциклопедичен: редките отговори също. Всеки избор попълва полетата Разширени.}
translate g ObuilderLevelDesc_quick {Само главните отговори, за преглед преди игра: до %s линии, %s се движи дълбоко}
translate g ObuilderLevelDesc_club {Отговорите, които ще срещате най-често: до %s реда, %s се премества дълбоко}
translate g ObuilderLevelDesc_tournament {Също така по-рядко срещаните отговори, така че малко опоненти могат да ви изненадат: до %s линии, %s се движи дълбоко}
translate g ObuilderLevelDesc_encyclopedic {Почти всичко, което се играе, редки отговори също: до %s реда, %s се движи дълбоко}
translate g ObuilderLevel_quick {Бърза подготовка}
translate g ObuilderLevel_club {Клуб}
translate g ObuilderLevel_tournament {Турнир}
translate g ObuilderLevel_encyclopedic {Енциклопедичен}
translate g ObuilderCustom {По поръчка}
translate g ObuilderOppElo {Средното Ело на вашите опоненти}
translate g ObuilderOppEloHelp {Ще срещнете ли и по-силни играчи? Повишете покритието, а не ело.}
translate g ObuilderOppEloTip {Средният рейтинг на опонентите, които очаквате: за едно събитие, това събитие; иначе това на опонентите ви от миналата година. То решава и двете страни. Отговорите им се претеглят спрямо последните игри на опоненти в рамките на 200 точки от него; колкото по-малко са те, толкова повече се брои цялата база данни. Вашите ходове са тези, избрани от играчи с поне този рейтинг (от 2400 нагоре: от поне 2400, над това игрите са твърде малко). Файлът се държи и срещу по-силни противници: те го напускат по-рядко от средните. 0 = всеки противник.}
translate g ObuilderStyle {Стилът на вашите движения}
translate g ObuilderStyle_main {Основни линии}
translate g ObuilderStyleDesc_main {Ходовете, които силните играчи играят най-много}
translate g ObuilderStyleTip_main {При всеки ваш ход, този, който се играе най-често в игрите, където вашата страна е оценена най-малко с Ело на опонентите ви (Разширено: Минимално Ело за моите ходове).}
translate g ObuilderStyle_trending {Тенденция}
translate g ObuilderStyleDesc_trending {Какво избират силните играчи най-много през последните години}
translate g ObuilderStyleTip_trending {Ходът с най-висок дял сред силните игри на играчи през последните години (Напреднали: Последни години).}
translate g ObuilderStyle_sidelines {Страничните линии}
translate g ObuilderStyleDesc_sidelines {По-малко играни, но здрави ходове: те изненадват противника}
translate g ObuilderStyleTip_sidelines {Ход с 2-15% от игрите, който е поне толкова добър, колкото основния ход: според оценката на облака (в рамките на 0,3 от най-доброто), когато има такъв, в противен случай зелено или ! / !? ход на книга, в противен случай резултат, коригиран за броя на игрите и представянето също толкова високо.}
translate g ObuilderStyle_sharp {Остър}
translate g ObuilderStyleDesc_sharp {Сложни положения и решителни резултати}
translate g ObuilderStyleTip_sharp {Малко равенства и резултат от поне 45 %; кралете, разположени на противоположни крила, се зачитат в негова полза.}
translate g ObuilderStyle_gambits {гамбити}
translate g ObuilderStyleDesc_gambits {Материал, даден за инициатива и развитие}
translate g ObuilderStyleTip_gambits {По протежение на най-играното продължение вашата страна е поне една пешка надолу в рамките на няколко полухода; все още трябва да има резултат от поне 42 % и, с оценката на облака, да не е по-лош от около -0,7.}
translate g ObuilderStyle_solid {Твърди}
translate g ObuilderStyleDesc_solid {Тихи позиции, борси и малък риск}
translate g ObuilderStyleTip_solid {Много равенства, резултат от най-малко 48% и фигури, разменени в рамките на няколко полухода.}
translate g ObuilderStyleFallback {В %s позиции стилът не намери движение: там бяха използвани главни линии.}
translate g ObuilderSources {Източници}
translate g ObuilderDatabase {Справочна база данни}
translate g ObuilderDatabaseTip {Игрите, от които идва статистиката. Първо се избира базата данни на отворен Дървовиден прозорец.}
translate g ObuilderDatabaseHelp {Essential: every move and percentage comes from its games. Колкото по-големи и по-нови, толкова по-добре.}
translate g ObuilderBook {книга}
translate g ObuilderBookTip {Книга OpenBook Rich (.obr) оценява ходовете: червено и ? /?! никога не се избират, зелени и ! / !? тези се броят за звук за страничните линии. Всяка книга, Polyglot (.bin) също, дава последния ви ход на ред, където базата данни няма игри.}
translate g ObuilderNoBook {Няма книга}
translate g ObuilderOtherBook {други...}
translate g ObuilderNoBookHint {Игрите и облачната оценка решават сами. Best е ChessBase .ctg книга, която маркира добри и лоши ходове (Инструменти: Конвертиране на CTG в OBR); без такъв, Elo2400.bin идва с програмата.}
translate g ObuilderObrHint {Ходовете, които маркира като лоши, никога не се избират, тези, които маркира като добри, се броят за здрави странични линии.}
translate g ObuilderBinHint {Завършва ред, където базата данни няма игри: Elo2400.bin с това, което са избрали играчи над 2400. Best е ChessBase .ctg книга, която също отбелязва добри и лоши ходове: Инструменти: Преобразувайте CTG в OBR.}
translate g ObuilderBookMove {книга}
translate g ObuilderCloudEval {Lichess облачна оценка}
translate g ObuilderCloudEvalHelp {Становището на двигателя относно страничните линии, гамбитите и края на всеки ред. Позициите (FEN) се изпращат на lichess.org.}
translate g ObuilderCloudEvalTip {Безплатно и без акаунт. Използва се за качеството на страничните линии и гамбитите, символ за оценка в края на всяка линия и последния ви ход, когато базата данни няма игри. Дълбоките позиции често липсват; без мрежа файлът така или иначе се изгражда.}
translate g ObuilderEvalDown {Lichess не отговори: файлът е създаден без оценка на облака.}
translate g ObuilderEvalMove {облачна оценка}
translate g ObuilderReplyStats {Напишете колко често се възпроизвежда всеки отговор}
translate g ObuilderReplyStatsHelp {Само когато опонентът има повече от един отговор, например: 3.Bc4 {Nf6 52%, Bc5 43% (52919 игри)}}
translate g ObuilderReplyStatsTip {Коментар преди отговорите ви казва с един поглед колко често се играе всеки. Числата са тези на цялата база данни в деня на изграждането, както в прозореца Tree; редът е този на редовете, първо отговорите, които са най-вероятни днес от вашите опоненти (вижте тяхното Ело): този, който е изпреварил отговор, игран повече в миналото, казва "наскоро преди" него. Изключете го за по-чиста нотация, например ако файлът ще влезе в маска.}
translate g ObuilderAdvanced {Разширено}
translate g ObuilderOpt_pCutoff {Вероятностен праг}
translate g ObuilderOptHelp_pCutoff {Отговор на противника се включва само ако поне този дял от партиите от началната позиция го достигне. По-ниско = по-голям файл.}
translate g ObuilderOptTip_pCutoff {Делът отчита само изборите на противника: вашите собствени ходове не го намаляват. Стойността на Quick prep дава няколко кратки реда, Tournament е файл на турнирен играч.}
translate g ObuilderOpt_minGames {Минимум игри}
translate g ObuilderOptHelp_minGames {Отговор, изигран в по-малко игри, не влиза: твърде малко, за да се различи навик от случайност.}
translate g ObuilderOptTip_minGames {Отчита се в цялата референтна база данни. Най-играният отговор е изключение: линията продължава с него до минималните игри за вашите ходове.}
translate g ObuilderOpt_minGamesMine {Минимум игри за вашите ходове}
translate g ObuilderOptHelp_minGamesMine {Един от вашите ходове е кандидат само ако силни играчи са го изиграли поне толкова пъти. При по-малко игри линията спира.}
translate g ObuilderOptTip_minGamesMine {Ако нито един ход не го достигне сред игрите на силните играчи, се използват всички игри от базата данни.}
translate g ObuilderOpt_maxPly {Максимална дълбочина}
translate g ObuilderOptHelp_maxPly {Полудвижения извън началната позиция.}
translate g ObuilderOptTip_maxPly {Линия, която спира на ваш ход, все още получава вашия ход в края.}
translate g ObuilderOpt_maxLines {Максимум редове}
translate g ObuilderOptHelp_maxLines {Ограничение на броя на редовете: запазват се най-вероятните.}
translate g ObuilderOptTip_maxLines {Линиите се отглеждат първо от най-вероятната позиция, така че капачката отрязва най-редките, където и да са.}
translate g ObuilderOpt_maxReplies {Отговори на позиция}
translate g ObuilderOptHelp_maxReplies {Колко опоненти отговарят най-много за всяка позиция.}
translate g ObuilderOptTip_maxReplies {Най-пусканите отговори са първи.}
translate g ObuilderOpt_myAlternatives {Вашите алтернативи}
translate g ObuilderOptHelp_myAlternatives {Втори избор за вашата страна, до основния ви ход.}
translate g ObuilderOptTip_myAlternatives {0 = само един ход. Една алтернатива започва с нейната вероятност, умножена по тежестта по-долу, така че нейните линии са по-къси.}
translate g ObuilderOpt_altFactor {Тежест на алтернативите}
translate g ObuilderOptHelp_altFactor {Между 0 и 1: колкото по-ниско, толкова по-къси са линиите на втория ви избор.}
translate g ObuilderOptTip_altFactor {Вероятността на алтернатива е вероятността на позицията, умножена по това тегло.}
translate g ObuilderOpt_theoryElo {Минимално Ело за моите ходове}
translate g ObuilderOptHelp_theoryElo {Вашите ходове са избрани от игрите на играчи с поне този рейтинг. 0 = Ело на вашите опоненти.}
translate g ObuilderOptTip_theoryElo {С 0 следва средното Ело на опонентите ви, до 2400. Напишете число, за да се учите от по-силни играчи от тези, които срещате.}
translate g ObuilderOpt_trendYears {Последните години}
translate g ObuilderOptHelp_trendYears {Колко последни години се считат за текущи, за отговорите на опонента и за стила Trending.}
translate g ObuilderOptTip_trendYears {Отброено назад от текущата година. Модата се променя: отговор, често срещан преди двадесет години, едва ли може да се срещне днес.}
translate g ObuilderOpt_modelGames {Игри с модели}
translate g ObuilderOptHelp_modelGames {Завършва всяка линия с игра, от която да се поучите, спечелена от ваша страна (равенство, при което липсата на победа струва много).}
translate g ObuilderOptTip_modelGames {Предпочитани са силни играчи, преди всичко на ваша страна и срещу противник не много по-слаб и то от последните години. Загубена игра никога не се показва.}
translate g ObuilderOpt_extendMain {Продължете редовете}
translate g ObuilderOptHelp_extendMain {Под прага ред продължава с най-пускания отговор, вместо да спира.}
translate g ObuilderOpt_extendFloor {Колко далеч продължават линиите}
translate g ObuilderOptHelp_extendFloor {Една линия продължава под прага, докато вероятността за него е поне тази част от прага.}
translate g ObuilderOptTip_extendFloor {Редките линии започват по-близо до него и свършват по-рано от основните. По-високо = по-къси линии; 0 = до максималната дълбочина.}
translate g ObuilderOptTip_extendMain {След това прагът решава къде се разклонява файлът; линиите продължават известно време, колкото повече, толкова по-вероятни са те.}
translate g ObuilderCriticals {Добавете редки, но опасни отговори}
translate g ObuilderCriticalsHelp {Капани, ходове, с които вашият естествен отговор не се справя, грешки за наказване: кратък ред, отбелязан с „Трики“ или „Грешка“}
translate g ObuilderCriticalsTip {Капан (който го играе, получава точки над своя рейтинг), отговор, при който естественият ви отговор е неуспешен, отговор само с един добър отговор или грешка, която си струва да бъде наказана (бърза, неочевидна победа или остра позиция). Последните две се нуждаят от облачна оценка.}
translate g ObuilderCritTrap {Трудно: неговите играчи отбелязват %s Elo над своя рейтинг}
translate g ObuilderCritNatural {Трудно: естествените %s резултати %s%%, %s %s%%}
translate g ObuilderCritOnly {Трудно: важи само %s.}
translate g ObuilderCritError {Грешка: накажете го (%s)}
translate g ObuilderRareLevel {Редки на вашето ниво: %s%% от скорошните игри на %s-%s, %s%% от всички игри}
translate g ObuilderRareNow {Сега рядко: %s%% от скорошните игри, %s%% от всички игри}
translate g ObuilderStyled {Стил: %s}
translate g ObuilderRefMain {Основни линии: %s%%, %s игри}
translate g ObuilderRefBest {Най-добрият двигател: %s, %s преди следващия ход на дълбочина %s}
translate g ObuilderRefOtb {Най-добър на борда: отбелязва %s%% повече от прогнозираните оценки на играчите, в сравнение с другите ходове (%s игри)}
translate g ObuilderBuild {Изграждане}
translate g ObuilderSearching {Търсене в базата данни...}
translate g ObuilderProgress {Позиции: %s, линии: %s}
translate g ObuilderCancelled {Отменено: нищо не е добавено към играта}
translate g ObuilderMoved {Дъската се промени по време на изграждането: нищо не беше добавено към играта}
translate g ObuilderSummary {Сега в играта: %s линии, %s ходове, %s полуходове дълбоко}
translate g ObuilderFromStart {От изходна позиция}
translate g ObuilderGames {%s игри}
translate g ObuilderAhead {наскоро пред %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate g WoodpeckerTitle {Метод на кълвача}
translate g WoodpeckerColName {Комплект}
translate g WoodpeckerColExercises {Упражнения}
translate g WoodpeckerColCycle {Цикъл}
translate g WoodpeckerColProgress {Този цикъл}
translate g WoodpeckerColLast {Последна сесия}
translate g WoodpeckerColDays {Дни}
translate g WoodpeckerColTime {Време за решаване}
translate g WoodpeckerColResults {решен/неуспешен}
translate g WoodpeckerColPct {резултат}
translate g WoodpeckerColDate {Дата}
translate g WoodpeckerColDuration {Продължителност}
translate g WoodpeckerColPoints {Точки}
translate g WoodpeckerNew {Нов комплект...}
translate g WoodpeckerOpenDatabase {Отворете базата данни за пъзели}
translate g WoodpeckerTrain {влак}
translate g WoodpeckerEvaluate {Оценете...}
translate g WoodpeckerStats {Статистика}
translate g WoodpeckerDelete {Изтриване}
translate g WoodpeckerContinue {Продължи (Въведете)}
translate g WoodpeckerSessionOptions {Сесия}
translate g WoodpeckerAutoPause {Правете пауза след всяко упражнение}
translate g WoodpeckerNoIdlePause {Не поставяйте на пауза при неактивност (часовникът продължава да работи)}
translate g WoodpeckerPausedAfter {Пауза след упражнението. Преминете през решението, след което натиснете Продължи (Enter).}
translate g WoodpeckerPause {Пауза}
translate g WoodpeckerResume {Резюме}
translate g WoodpeckerEnd {Край на сесията}
translate g WoodpeckerNoSets {Все още няма набор: натиснете Нов набор, за да започнете с пъзелите, включени в Scid, за да изтеглите още от Lichess или да използвате PGN книга.}
translate g WoodpeckerUnrated {%d от %d упражнения нямат ! / !! точки: оценете набора, за да спечелите тези бонуси (по-ранните сесии също се оценяват отново).}
translate g WoodpeckerCycleOver {Цикъл %d е завършен. Починете до %s, след което започва следващият цикъл с половината дни.}
translate g WoodpeckerCycleLine {Цикъл %d: %d/%d готов, %d дни планирани, краен срок %s.}
translate g WoodpeckerQuotaLine {Днес: %d от %d упражнения.}
translate g WoodpeckerQuotaRaised {Малко изоставате: днешната цел е %d вместо %d.}
translate g WoodpeckerDeadlineMoved {След прекъсването крайният срок се премести с %d дни до %s; дневната цел е %d.}
translate g WoodpeckerOverStretch {Цикълът е достигнал два пъти планираната дължина: крайният срок остава %s, а дневната цел е %d.}
translate g WoodpeckerDeleteAsk {Изтриване на набора "%s" с неговата база данни и статистика?}
translate g WoodpeckerNewTitle {Нов комплект Кълвач}
translate g WoodpeckerName {Име}
translate g WoodpeckerFromLichess {Пъзели от Lichess}
translate g WoodpeckerFromPuzzles {Пъзели, включени в Scid (степенни Lichess пъзели)}
translate g WoodpeckerAdvanced {Разширено}
translate g WoodpeckerUseLichess {Вземете пъзели от Lichess вместо включените комплекти}
translate g WoodpeckerPicking {Избор на пъзели...}
translate g WoodpeckerShortAsk {Само %d от поисканите %d пъзели са останали на вашето ниво сред включените в Scid.

Изтегляне на другия %d от Lichess?

Не: комплектът е създаден с намерените пъзели.}
translate g WoodpeckerNoPuzzles {За това ниво, тема и страна не е останал пъзел.}
translate g WoodpeckerCount {Упражнения}
translate g WoodpeckerDifficulty {Трудност}
translate g WoodpeckerTheme {Тема}
translate g WoodpeckerThemeMix {Смесени (препоръчително)}
translate g WoodpeckerColor {отстрани}
translate g WoodpeckerColor_both {И двете}
translate g WoodpeckerColor_white {Бяло}
translate g WoodpeckerColor_black {черен}
translate g WoodpeckerToken {Lichess токен}
translate g WoodpeckerFromFile {PGN или Scid база данни (напр. книга)}
translate g WoodpeckerFileHelp {Всяка игра, която започва от позиция за настройка, се превръща в упражнение: нейната основна линия е решението, вариантите се игнорират. На автора! и !! се пазят.}
translate g WoodpeckerDays1 {Първи цикъл (дни)}
translate g WoodpeckerRestDays {Почивка между циклите (дни)}
translate g WoodpeckerDaysHelp {Всеки следващ цикъл получава половината дни от предишния: целта е да се намали наполовина времето за решаване на всеки цикъл.}
translate g WoodpeckerLoad {Около %d упражнения на ден за %d дни.}
translate g WoodpeckerLoadOneDay {Всички %d упражнения за един ден.}
translate g WoodpeckerLoadLeft {Около %d упражнения на ден за оставащите %d дни.}
translate g WoodpeckerCircle {Вътрешен кръг...}
translate g WoodpeckerCircleTitle {Вътрешен кръг}
translate g WoodpeckerCircleIntro {Нямате достатъчно време за целия комплект? Запазете само първите му упражнения: те стават вашият цикъл, който да повтаряте толкова често, колкото желаете, с обичайните почивни дни и статистика. Нищо не се изтрива: другите упражнения изчакват, докато решите какво да правите с тях.}
translate g WoodpeckerCircleSize {Упражнения в кръга}
translate g WoodpeckerCircleOf {от %d}
translate g WoodpeckerCircleDaysLeft {Оставащи дни от цикъла %d}
translate g WoodpeckerCircleDaysNext {Дни за цикъл %d}
translate g WoodpeckerCircleRest {Другите %d упражнения:}
translate g WoodpeckerCircleKeep {Дръжте ги заключени в този комплект}
translate g WoodpeckerCircleMove {Преместете ги в нов комплект сега}
translate g WoodpeckerCircleGive {Върнете ги към включените пъзели}
translate g WoodpeckerCircleKeepHelp {Препоръчва се. Те остават в комплекта със своите ! и !! и са оставени извън циклите. Отворете ги по-късно с Вътрешен кръг...: тогава те идват след кръга.}
translate g WoodpeckerCircleMoveHelp {Те се превръщат в собствен набор, обучени по свой собствен график; този набор запазва само кръга.}
translate g WoodpeckerCircleGiveHelp {Те напускат този набор завинаги и нов набор може да ги привлече отново. Статистиката ви за тях остава.}
translate g WoodpeckerCircleOpenNow {Този цикъл завършва кръга, след което продължава с отворените %d упражнения. Всеки следващ цикъл запазва този ред: първо кръгът, след това останалите.}
translate g WoodpeckerCircleOpenNext {От цикъл %d всеки цикъл има всички %d упражнения: първо кръгът, след това отворените.}
translate g WoodpeckerCircleNewName {Име на новия набор}
translate g WoodpeckerCircleStart {Започнете кръга}
translate g WoodpeckerCircleState {Този комплект тренира вътрешен кръг: първите %d упражнения. Другите %d са заключени. Какво трябва да се случи с тях?}
translate g WoodpeckerCircleOpenHere {Отворете ги в този набор, след кръга}
translate g WoodpeckerCircleOpenMove {Преместете ги в нов комплект}
translate g WoodpeckerCircleOpenGive {Върнете ги към включените пъзели}
translate g WoodpeckerCircleOpen {Отворете}
translate g WoodpeckerCircleGiveAsk {Да се ​​върнат %d упражнения към включените пъзели? Те напускат този набор завинаги (статистиката ви остава), а нов набор може да ги привлече отново.}
translate g WoodpeckerCirclePart {%s, част 2}
translate g WoodpeckerCircleNote {Вътрешен кръг: тренирате първите %d упражнения; Още %d са заключени (Вътрешен кръг... за да ги отворите).}
translate g WoodpeckerCircleNone {Този цикъл има твърде малко упражнения за вътрешен кръг.}
translate g WoodpeckerCircleMoved {%d упражнения са преместени в новия комплект „%s“.}
translate g WoodpeckerDanger {Опасна зона}
translate g WoodpeckerReset {Нулиране на статистиката...}
translate g WoodpeckerResetTitle {Нулиране на статистиката}
translate g WoodpeckerResetAsk {Стартирайте "%s" отново от цикъл 1, сякаш е нов?

Вашите статистически данни досега (%d изиграни упражнения) се архивират в папката на комплекта, не се изтриват: „Възстановяване на статистика“ ги връща обратно. Упражненията и техните ! и !! останат такива каквито са. Премахва се вътрешен кръг, така че цикълът отново е целият комплект.}
translate g WoodpeckerResetDo {Нулиране}
translate g WoodpeckerRestore {Възстановяване на статистиката на %s...}
translate g WoodpeckerRestoreAsk {Да върна ли статистическите данни, оставени настрана за %s?}
translate g WoodpeckerRestoreSwap {Текущите (изиграни %d упражнения) се оставят настрана на мястото им, така че можете да превключите обратно.}
translate g WoodpeckerCreate {Създавайте}
translate g WoodpeckerBadNumber {Невалиден номер: %s}
translate g WoodpeckerNoDifficulty {Изберете поне една трудност и брой упражнения.}
translate g WoodpeckerDownloading {Изтегляне на пъзели от Lichess...}
translate g WoodpeckerBuilding {Изграждане на базата данни на комплекта...}
translate g WoodpeckerCreateFailed {Комплектът не може да бъде създаден:
%s}
translate g WoodpeckerCreated {Създаден комплект: %d упражнения.}
translate g WoodpeckerFewer {Lichess даде %d от поисканите %d пъзели.}
translate g WoodpeckerNoFile {Не може да се прочете %s}
translate g WoodpeckerSkipped {%d игри бяха пропуснати (без позиция за настройка или без ходове).}
translate g WoodpeckerMarksIncluded {Ключът се движи! и !! вече са маркирани, така че можете да започнете. Все още можете да оцените комплекта с вашия собствен двигател от неговото меню.}
translate g WoodpeckerEvalRecommended {Оценете го сега с прегледа? Силно препоръчително: маркира ключовите ходове! и !!, които печелят бонус точки. Отнема около секунда на упражнение и може да се направи и по-късно.}
translate g WoodpeckerLevel_easiest {Най-лесно}
translate g WoodpeckerLevel_easier {по-лесно}
translate g WoodpeckerLevel_normal {нормално}
translate g WoodpeckerLevel_harder {по-трудно}
translate g WoodpeckerLevel_hardest {Най-трудно}
translate g WoodpeckerEvalBusy {Вече тече оценка.}
translate g WoodpeckerSomeAnnotated {Анотациите вече присъстват в %d от %d упражнения. Да довърша ли останалите с рецензията или да презапиша всичко с рецензията?}
translate g WoodpeckerComplete {В комплект с прегледа}
translate g WoodpeckerOverwrite {Презапишете с прегледа}
translate g WoodpeckerAllAnnotated {Всички %d упражнения вече са анотирани, така че прегледът не е задължителен. Да се ​​заменят ли оценките на автора с тези на рецензията?}
translate g WoodpeckerKeep {Запазете анотациите}
translate g WoodpeckerEvaluating {Оценяване на комплекта...}
translate g WoodpeckerEvalPhase_deep {Преглед: търсене на решения}
translate g WoodpeckerEvalPhase_shallow {Преглед: кои ходове са очевидни}
translate g WoodpeckerEvalPhase_write {Писане на знаците}
translate g WoodpeckerEvalDone {Извършена оценка: %d упражнения; %d ходове са маркирани ! и %d маркирани !!, от %d се движат за намиране.}
translate g WoodpeckerNoEngine {Не е конфигуриран UCI двигател (Инструменти > Двигатели).}
translate g WoodpeckerEvalAsk {Оценете %d упражнения с тази машина:}
translate g WoodpeckerOtherMode {Друго обучение или игра е използването на дъската.}
translate g WoodpeckerDatabaseBusy {Базата данни на комплекта не може да бъде прочетена, докато друга игра или тренировка използва дъската. Завършете го и опитайте отново.}
translate g WoodpeckerDatabaseUnsaved {Базата данни на комплекта има незапазени промени. Запазете ги или ги изхвърлете, преди да продължите.}
translate g WoodpeckerNoSlot {Няма свободен слот за база данни за сесията: затворете база данни и опитайте отново.
(%s)}
translate g WoodpeckerRestAsk {Останалите дни приключват на %s. Стартиране на цикъл %d въпреки това?}
translate g WoodpeckerUnratedShort {%d упражнения не се оценяват: там се брои само линията.}
translate g WoodpeckerRes1 {решен}
translate g WoodpeckerRes2 {неуспешно}
translate g WoodpeckerPaceHead {Средно}
translate g WoodpeckerPacePer {на упражнение}
translate g WoodpeckerPaceTarget {цел %s s}
translate g WoodpeckerCardStreak {Ивица}
translate g WoodpeckerCardPoints {Точки}
translate g WoodpeckerCardDeadline {Краен срок}
translate g WoodpeckerStreakSub {чисти подред}
translate g WoodpeckerPointsSub {от възможното}
translate g WoodpeckerDaysLeft {остават дни}
translate g WoodpeckerExercise {Упражнение %d от %d}
translate g WoodpeckerWhiteToMove {Бяло за движение}
translate g WoodpeckerBlackToMove {Черно за движение}
translate g WoodpeckerYourMove {Вашият ход.}
translate g WoodpeckerSolved {Решено!}
translate g WoodpeckerFailed {Неуспешно.}
translate g WoodpeckerPoints {+%s / %s}
translate g WoodpeckerNoMarks {(не е оценен: все още не ! / !! бонус)}
translate g WoodpeckerQuotaDone {Днешната цел е постигната! Продължете или прекратете сесията.}
translate g WoodpeckerSolutionShown {Преминете през решението на дъската или на картата, след което натиснете Enter.}
translate g WoodpeckerPaused {На пауза.}
translate g WoodpeckerAutoPaused {Пауза: без движение в продължение на две минути. Времето далеч не се брои.}
translate g WoodpeckerSessionOver {Сесията приключи}
translate g WoodpeckerCycleComplete {Цикъл %d завършен!}
translate g WoodpeckerSumDate {Дата}
translate g WoodpeckerSumDuration {Продължителност}
translate g WoodpeckerSumExercises {Завършени упражнения}
translate g WoodpeckerSumPoints {%s от %s точки}
translate g WoodpeckerSumAvg {Средно на упражнение}
translate g WoodpeckerSumQuota {Днешната цел}
translate g WoodpeckerSumCompare {Спрямо предишния цикъл: %d по-бързо, %d по-бавно, %d грешки коригирани, %d нови грешки.}
translate g WoodpeckerSumReview {За преглед: упражнения %s}
translate g WoodpeckerCyclesTitle {Цикли}
translate g WoodpeckerSessionsTitle {Сесии}
translate g WoodpeckerStatsNote {Точките използват оценките за оценка %d. По-ранните сесии се оценяват със същите оценки, така че циклите се сравняват справедливо.}
translate g WoodpeckerNoData {Все още няма цикъл}
translate g WoodpeckerChartLegend {ленти: време за решаване пунктирано: цел (предишен цикъл намален наполовина)}
translate g WoodpeckerTagline {Решете един и същи набор отново и отново, по-бързо всеки път.}
translate g WoodpeckerExit {Напуснете сесията}
translate g WoodpeckerMore {Още упражнения}
translate g WoodpeckerToday {Днес}
translate g WoodpeckerCycleShort {Цикъл %d}
translate g WoodpeckerDaysPlanned {%d планирани дни}
translate g WoodpeckerExercisesShort {упражнения}
translate g WoodpeckerDeadline {краен срок %s}
translate g WoodpeckerHidden {Решението ще се появи тук.}
translate g WoodpeckerSumCycle {Цикъл}
translate g WoodpeckerTokenSave {Запазете и проверете}
translate g WoodpeckerTokenCreate {Създайте токен (обхват пъзел:четете)}
translate g WoodpeckerTokenOk {✓ Токенът работи: %s.}
translate g WoodpeckerTokenRating {Рейтинг на пъзела %s.}
translate g WoodpeckerTokenNoScope {На този токен липсва пъзелът:четете обхват: създайте такъв с връзката по-горе.}
translate g WoodpeckerTokenInvalid {Lichess не познава този токен.}
translate g WoodpeckerTokenUnchecked {Токенът не можа да бъде проверен (няма връзка?). Ще се използва такъв, какъвто е.}
translate g WoodpeckerTokenChecking {Проверка на токена...}
translate g WoodpeckerTokenMissing {Няма жетон? Работи и с въведената по-горе оценка на пъзела (Lichess профил, Пъзели). Изтеглянето е по-бавно и може да се появят пъзели, които вече сте решили на Lichess; с жетон е по-бързо.}
translate g WoodpeckerPreset_automatic {Автоматично (по-лесно)}
translate g WoodpeckerPreset_standard {Стандартен (препоръчително)}
translate g WoodpeckerPreset_challenge {Предизвикателство}
translate g WoodpeckerPreset_tough {Трудно (предимно над вашето ниво)}
translate g WoodpeckerPreset_custom {Персонализирано...}
translate g WoodpeckerPresetHelp_automatic {Предимно прости тактики, за да ги видите веднага: първата цел на книгата.}
translate g WoodpeckerPresetHelp_standard {Една четвърт по-лесни, повечето около вашето ниво, няколко по-трудни - съотношението на лесните и средно напредналите секции на книгата.}
translate g WoodpeckerPresetHelp_challenge {Около и над вашето ниво, за силни играчи (като раздела за напреднали в книгата).}
translate g WoodpeckerPresetHelp_tough {Предимно доста над вашето ниво, за силни играчи, които искат да се разтягат.}
translate g WoodpeckerPresetHelp_custom {Изберете сами дела на всяко Lichess ниво.}
translate g WoodpeckerPresetRating {Нивата са относителни към вашия Lichess рейтинг на пъзел (%s).}
translate g WoodpeckerPresetNoRating {Нивата са относителни към вашия Lichess рейтинг на пъзела.}
translate g WoodpeckerRatingAsk {Вашият Lichess рейтинг на пъзел}
translate g WoodpeckerBadRating {Въведете вашия Lichess рейтинг на пъзела (400-3200): той е във вашия Lichess профил, под Пъзели.}
translate g WoodpeckerPresetStated {Нивата са относителни към оценката, която сте въвели (%s).}
translate g WoodpeckerDataDir {Папка с данни на метода Woodpecker (празна: собствена на Scid)}
translate g WoodpeckerNoDataDir {Папката с данни на Woodpecker не може да бъде намерена:\n%s\n\nУстройството свързано ли е? Папката е зададена в Опции > Ресурси.}
translate g WoodpeckerDataDirMove {Комплектите %d Woodpecker са в предишната папка с данни:\n%s\n\nДа ги преместите ли в новата?\n%s\n\nНе: новата папка започва празна и комплектите остават там, където са.}
translate g WoodpeckerDataDirHasSets {Новата папка с данни вече съдържа %d набори (синхронизирани от друг компютър?):\n%s\n\nScid ги използва. Наборите от предишната папка остават в:\n%s}

# Board screenshot
menuText g ToolsScreenshot "Екранна снимка на борда" 0 \
  {Запазете текущата позиция на дъската като PNG изображение}
translate g ScreenshotTitle {Екранна снимка на борда}
translate g ScreenshotFileType {PNG изображения}
translate g ScreenshotOverwrite {Файл с това име вече съществува. Да го презапиша?}
translate g ScreenshotError {Екранната снимка не можа да бъде запазена.}
translate g ScreenshotSaved {Екранната снимка на дъската е запазена:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText g ToolsPublishLichessStudy "Публикувайте текущата игра в Lichess Study..." 0 \
  {Публикувайте текущата игра като нова глава от някое от вашите проучвания Lichess}
translate g LichessStudyTitle {Публикувайте в Lichess проучване}
translate g LichessStudyToPublish {За публикуване: %s (по една глава на игра)}
translate g LichessStudyToken {Знак за шах:}
translate g LichessStudyCreateToken {Създайте токен (обхвати study:read и study:write)}
translate g LichessStudySearch {Проучване за търсене:}
translate g LichessStudyChapterSettings {Настройки на глава}
translate g LichessStudyOrientation {Ориентация:}
translate g LichessStudyOrientationAuto {Автоматичен}
translate g LichessStudyAnalysisMode {Режим на анализ:}
translate g LichessStudyModeNormal {Нормален анализ}
translate g LichessStudyModeConceal {Скриване на следващите ходове}
translate g LichessStudyModePractice {Упражнявайте се с компютър}
translate g LichessStudyModeGamebook {Интерактивен урок}
translate g LichessStudyCreateNew {Или създайте ново проучване}
translate g LichessStudyName {Име:}
translate g LichessStudyVisibility {Видимост:}
translate g LichessStudyVisPrivate {Частно}
translate g LichessStudyVisUnlisted {Скрит}
translate g LichessStudyVisPublic {Обществен}
translate g LichessStudyCreateAndPublish {Създавайте и публикувайте}
translate g LichessStudyAddByLink {Проучване, за което допринасяте (връзка):}
translate g LichessStudyUnnamed {Проучване %s}
translate g LichessStudyAddButton {Добавете}
translate g LichessStudyReload {Презареди списъка}
translate g LichessStudyPublishButton {Публикувайте}
translate g LichessStudyPublishGames {Публикуване в Lichess проучване (%s)...}
translate g LichessStudyAddedByLink {добавен чрез връзка}

translate g LichessStudyNeedToken {Поставете вашия Lichess токен и натиснете „Запазване“.}
translate g LichessStudyLoading {Вашите проучвания се зареждат...}
translate g LichessStudyAccountStatus {Акаунт %s: %s проучвания. Изберете един и натиснете „Публикуване“.}
translate g LichessStudyTokenInvalid {Токенът съдържа невалидни знаци: копирайте го отново от Lichess.}
translate g LichessStudySaveTokenFirst {Първо запазете своя жетон Lichess.}
translate g LichessStudyChecking {Проверка на проучването %s...}
translate g LichessStudyPickStudy {Първо изберете изследване от списъка.}
translate g LichessStudyAddLinkPrompt {Поставете връзката на проучване, напр. https://lichess.org/study/AbCd1234}
translate g LichessStudyNameLength {Името на изследването трябва да е дълго от 2 до 100 знака.}
translate g LichessStudyCreating {Създава се проучване „%s“...}
translate g LichessStudyCreateFailed {Не можа да се създаде изследването „%s“: %s\n\nНищо не беше публикувано.}
translate g LichessStudyDbClosed {Базата данни вече не е отворена.}
translate g LichessStudyTooManyGames {Избрахте %s игри, но проучване Lichess съдържа най-много %s глави.}
translate g LichessStudyNoGame {Няма игра на дъската.\n\nЗа да публикувате игри от база данни, изберете ги в списъка с игри и използвайте менюто с десен бутон.}
translate g LichessStudyNoUsername {Не може да се прочете потребителското име от отговора на Lichess.}
translate g LichessStudyCurlNotFound {curl не е намерен: необходим е, за да говорите с Lichess.}
translate g LichessStudyGameNotFound {Играта %s не е намерена в базата данни.}
translate g LichessStudyCannotRead {Не може да се прочете играта %s: %s}

translate g LichessStudyFull {проучването е пълно: едно изследване на Lichess съдържа най-много %s глави.}
translate g LichessStudyNoAnswer {Няма отговор от Lichess: проверете вашата интернет връзка.}
translate g LichessStudy401 {Невалиден или изтекъл токен (401).}
translate g LichessStudy403 {Разрешението е отказано (403): токенът няма обхвати за проучване:четене/проучване:запис или не можете да пишете в това проучване.}
translate g LichessStudy404 {Проучването не е намерено (404) или е частно и вие не сте член.}
translate g LichessStudy429 {Твърде много заявки към Lichess (429): изчакайте малко и опитайте отново.}
translate g LichessStudyHttpError {Lichess (HTTP %s): %s}
translate g LichessStudyUnexpected {Неочакван отговор от Lichess (HTTP %s). %s}
translate g LichessStudyNetworkError {Мрежова грешка: %s}

translate g LichessStudyOvfFree {„%s“ има само %s безплатни глави от %s (ограничението на Lichess), но вие искате да публикувате %s игри.}
translate g LichessStudyOvfFull {„%s“ е пълен: едно проучване на Lichess съдържа най-много %s глави.}
translate g LichessStudyOvfQuestion {%s\n\nКакво искате да направите?}
translate g LichessStudyOvfFirst {Публикувайте само първите %s игри тук (%s няма да бъдат публикувани)}
translate g LichessStudyOvfSplit {Публикувайте първите %s игри тук и другите %s в ново проучване}
translate g LichessStudyOvfAllNew {Публикувайте всички %s игри в ново проучване}
translate g LichessStudyOvfName {Име на ново изследване:}

translate g LichessStudyCancelled {Публикуването е отменено: нищо не е публикувано.}
translate g LichessStudyCheckingFree {Проверяват се безплатни глави в „%s“...}
translate g LichessStudyPublishing {Публикуване на %s игра(и) в „%s“...}
translate g LichessStudyGamesNotPublished {Игрите не са публикувани, защото проучването е пълно: %s.}
translate g LichessStudyEmptyNew {Новото проучване „%s“ беше създадено, но не съдържа нито една от игрите (%s).}
translate g LichessStudyNothingPublished {Нищо не е публикувано.%s}
translate g LichessStudyReport {Създадени са %s от %s глави (%s).%s\n\nОтваряне на изследването в браузъра ви?}
translate g LichessStudyReportItem {%s в „%s“}
translate g LichessStudyNoChapters {Не е създадена глава.%s}
translate g LichessStudyReports {Доклади за Lichess: %s}

translate g About {За}
translate g AboutConfigDir {Конфигурационна директория: %s}
translate g Back {Назад}
translate g Apply {Приложи}
translate g Browse {Прегледайте}
translate g Cancel {Отказ}
translate g Continue {Продължи}
translate g Clear {Изчисти}
translate g Close {Затвори}
translate g Contents {Съдържание}
translate g Defaults {По подразбиране}
translate g InvertSearch {Инвертиране на търсенето}
translate g Delete {Изтриване}
translate g Graph {Графика}
translate g Help {Помощ}
translate g Hide {Скрий се}
translate g Import {Импортиране}
translate g Index {Индекс}
translate g LoadGame {Зареждане на играта}
translate g PgnOpenInViewer {Отворете в PGN Viewer}
translate g MergeGame {Игра за сливане}
translate g MergeVariation {Вариация на сливане}
translate g MergeVariationIn {Сливане на вариация в}
translate g MergeGames {Обединяване на игри}
translate g MergeIncludeVars {Включете варианти и коментари}
translate g MergeUpToMove {До преместване:}
translate g MergeUnsavedGame {отворената игра, все още не е запазена}
translate g MergeChooseGame {Изберете играта, в която да се слеете от списъка.}
translate g MergeNothingNew {Тази игра вече има всички тези движения.}
translate g Preview {Преглед}
translate g Revert {Връщане}
translate g Rename {Преименуване}
translate g Save {Запазване}
translate g Presets {Предварителни настройки}
translate g SavePreset {Запазване на предварително зададеното търсене}
translate g PresetName {Предварително зададено име:}
translate g Search {Търсене}
translate g Stop {Спрете}
translate g Store {Магазин}
translate g Update {Актуализация}
translate g ChangeOrient {Промяна на ориентацията на прозореца}
translate g ShowIcons {Показване на икони}
translate g None {Няма}
translate g First {Първо}
translate g Current {Текущ}
translate g Last {последно}

# General messages:
translate g game {игра}
translate g games {игри}
translate g move {движи се}
translate g moves {се движи}
translate g all {всички}
translate g Yes {да}
translate g No {не}
translate g AreYouSure {сигурен ли си}
translate g Both {И двете}
translate g King {Крал}
translate g Queen {Кралица}
translate g Rook {Топ}
translate g Bishop {Офицер}
translate g Knight {Кон}
translate g Pawn {Пешка}
translate g White {Бяло}
translate g Black {черен}
translate g Player {Играч}
translate g Rating {Рейтинг}
translate g RatingDiff {Разлика в рейтинга (бяло - черно)}
translate g AverageRating {Средна оценка}
translate g Event {Събитие}
translate g Site {сайт}
translate g Country {държава}
translate g IgnoreColors {Игнорирайте цветовете}
translate g Date {Дата}
translate g EventDate {Дата на събитието}
translate g Decade {Десетилетие}
translate g Year {година}
translate g Month {месец}
translate g Months {януари февруари март април май юни юли август септември октомври ноември декември}
translate g Days {Нед Пон Вт Ср Чет Пет Сб}
translate g YearToToday {-1Г}
translate g YearToTodayTooltip {Задайте дата от 1 година назад до днес}
translate g Result {Резултат}
translate g Round {Кръгъл}
translate g Length {Дължина}
translate g ECOCode {ЕКО код}
translate g ECO {ЕКО}
translate g Deleted {Изтрито}
translate g SearchResults {Резултати от търсенето}
translate g OpeningTheDatabase {Отваряне на база данни}
translate g Database {База данни}
translate g MenuDatabaseSlot {База %d: %s}
translate g MenuImportIntoSlot {в %d: %s}
translate g Filter {Филтър}
translate g noGames {без игри}
translate g allGames {всички игри}
translate g empty {празен}
translate g clipbase {клипбаза}
translate g score {резултат}
translate g StartPos {Стартова позиция}
translate g Total {Общо}
translate g readonly {само за четене}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate g DbDlBusy {Вече се импортира колекция от игри. Моля, изчакайте да приключи.}
translate g DbDlTarget {Поставете игрите в:}
translate g DbDlNewBase {Нова база данни}
translate g DbDlNoDuplicates {Игрите, които вече има отворена база данни (същите играчи, дата, резултат и ходове), се пропускат, така че повторното импортиране по-късно добавя само новите игри.}
translate g DbDlNewBaseTitle {Дайте име на новата база данни}
translate g DbDlBaseOpen {Базата данни %s е отворена. Затворете го или изберете друго име.}
translate g DbDlConfirm {%d файлове, общо %s, ще бъдат изтеглени и разопаковани. Разопаковани, игрите се нуждаят от няколко пъти повече свободно дисково пространство, докато се импортират. Продължаване?}
translate g DbDlDownloading {Изтегля се %s: %s от %s}
translate g DbDlDownloadingNoSize {Изтегля се %s: %s}
translate g DbDlUnpacking {Разопаковане на %s...}
translate g DbDlFailed {%s не можа да бъде изтеглен:
%s}
translate g DbDlUnreachable {Сървърът не може да бъде достигнат или вече не съдържа файла.}
translate g DbDlIncomplete {Изтеглянето спря преди да пристигне целият файл.}
translate g DbDlNoDownloader {Изтеглянето изисква curl или пакета Tcl tls.}
translate g DbDlNo7z {Разопаковането на .7z файл се нуждае от 7-Zip (7zz, 7z или 7za) или bsdtar. Инсталирайте един от тях или разопаковайте файла сами и изберете файла .pgn или .si5 вътре в него.}
translate g DbDlUnpackFailed {%s не може да бъде разопаковано:
%s}
translate g DbDlNoGames {Не е намерен PGN файл или Scid база данни в %s.}
translate g DbDlNeedPgn {Този файл е база данни на Scid, която може да стане само нова база данни. За да добавите игри към отворена база данни, вместо това изтеглете един от PGN файловете.}
translate g DbDlExists {%s вече съществува. Изберете друго име за новата база данни.}
translate g DbDlLumbraBrowser {Gigabase на Lumbra може да бъде изтеглен само от неговата уеб страница, която сега ще се отвори във вашия браузър.}
translate g DbDlLumbraNew {За нова база данни изтеглете „Lumbra's Gigabase OTB, si5 – Scid 5.0“ (или „Онлайн“) или един от PGN файловете.}
translate g DbDlLumbraUpdate {За да актуализирате базата данни, изтеглете PGN файл като „OTB partial %d“. Игрите, които базата данни вече има, се пропускат.}
translate g DbDlLumbraThenChoose {Когато изтеглянето приключи, ще изберете изтегления файл.}
translate g DbDlLumbraWaiting {Щракнете върху OK, когато изтеглянето приключи, след което изберете изтегления файл.}
translate g DbDlLumbraFiles {Gigabase файлове на Lumbra}
translate g DbDlChooseFile {Изберете изтегления Gigabase файл на Lumbra}
translate g DbImportTwicLatest {Импортиране на TWIC (последно)}
translate g DbImportTwicCurrentYear {Импортиране на TWIC (текуща година)}
translate g DbImportTwicAll {Импортиране на TWIC (всички проблеми)}
translate g DbDlTwicChecking {Проверява се последният проблем с TWIC...}
translate g DbDlTwicProgress {Изтегля се TWIC #%d (%d от %d)...}
translate g DbDlTwicUnpacking {Разопаковане и сливане на TWIC #%d (%d от %d)...}
translate g DbDlTwicMissing {%d от %d TWIC проблеми не можаха да бъдат изтеглени:
%s

Импортиране на проблемите, които бяха изтеглени?}

# Import games (skip duplicates):
translate g ImportInto {Импортиране в:}
translate g ImportStripComments {Премахване на коментари от импортирани игри}
translate g Clipbase {Clipbase}
translate g NoWritableDatabases {Няма отворени бази данни с възможност за запис. Моля, първо отворете или създайте база данни.}
translate g Imported {Внесени}
translate g Updated {Актуализиран}
translate g Into {в}
translate g Skipped {Пропуснато}
translate g DuplicateGame {дублирана игра}
translate g DuplicateGames {дублирани игри}
translate g PgnErrorsWarnings {PGN грешки/предупреждения:}
translate g NoPgnErrorsWarnings {без PGN грешки или предупреждения.}
translate g NoPgnGameFound {Текстът за поставяне не съдържа PGN игра.}
translate g AddGamesConfirm {Добавяне на %1$d игри към базата данни „%2$s“?}
translate g NoGameSelected {Няма избрана игра в списъка}
translate g GameCopied {Играта е копирана в клипборда}
translate g GamesCopied {%d игри са копирани в клипборда}
translate g GamePasted {Играта е поставена от клипборда}
translate g GamesPasted {%d игри, поставени от клипборда}

# Standard error messages:
translate g ErrNotOpen {Това не е отворена база данни.}
translate g ErrReadOnly {Тази база данни е само за четене; не може да бъде променено.}
translate g ErrSearchInterrupted {Търсенето беше прекъснато; резултатите са непълни.}
translate g ErrNoClockComments {В тази игра не бяха намерени [%clk] коментари за часовник.  Добавете времена на часовника чрез прозореца за коментари (Ctrl+E), за да използвате тази функция.}
translate g WebInterfaceMissing {Уеб интерфейсът (scid-web) не е част от тази инсталация. Той идва с пакетите за освобождаване след версия 5.1.4.88.}
translate g WebInterfaceFailed {Уеб интерфейсът не може да стартира:}
translate g WebInterfaceOpenBases {Базите данни, отворени в scidCommunity, отворени само за четене в уеб интерфейса. За да запазите игри от браузъра, първо затворете базата данни тук.\n\nОтворена в браузъра база данни не може да бъде отворена тук, докато уеб интерфейсът не спре.}
translate g WebInterfaceOpenBasesWin {Базите данни, отворени в scidCommunity, не могат да бъдат отворени в уеб интерфейса. За да използвате такава в браузъра, първо я затворете тук.\n\nОтворена в браузъра база данни не може да бъде отворена тук, докато уеб интерфейсът не спре.}
translate g ErrFileInUse {Грешка: файлът вече се използва. Моля, затворете всяко друго приложение, използващо тази база данни.}

# Drag and drop
translate g DndCannotOpenUri {Не може да се отвори URI}
translate g DndInvalidUri {Невалиден URI}
translate g DndUriRejected {URI адресът е отхвърлен}
translate g DndUriRejectedDetail {Scid бази данни (.si5, .si4, .si3) или PGN/EPD файлове.}
translate g DndEmptyUriList {Няма намерени файлове в изпуснатия URI списък}
translate g DndOwnerDidntRespond {Пускането не бе успешно: собственикът на селекцията не отговори}




# Game information:
translate g twin {близнак}
translate g deleted {изтрити}
translate g comment {коментар}
translate g hidden {скрит}
translate g LastMove {Последен ход}
translate g NextMove {Следваща}
translate g GameStart {Начало на играта}
translate g LineStart {Начало на реда}
translate g GameEnd {Край на играта}
translate g LineEnd {Край на реда}

# Player information:
translate g PInfoAll {Резултати за <b>всички</b> игри}
translate g PInfoFilter {Резултати за <b>филтриращи</b> игри}
translate g PInfoAgainst {Резултати срещу}
translate g PInfoMostWhite {Най-често срещаните отваряния като бяло}
translate g PInfoMostBlack {Най-често срещаните отваряния като черно}
translate g PInfoRating {История на рейтингите}
translate g PInfoBio {Биография}
translate g PInfoEditInfo {Редактиране на информация}
translate g PInfoEloFile {Файл}

# Tablebase information:
translate g Draw {Реми}
translate g with {с}
translate g only {само}
translate g lose {Загуба}
translate g loses {губи}

# Tip of the day:
translate g Tip {Съвет}
translate g TipAtStartup {Съвет при стартиране}
translate g TipConvertPGN {Можете да получите по-добра производителност, като конвертирате PGN файлове}

# Tree window menus:
menuText g TreeFile "Файл" 0
menuText g TreeFileFillWithBase "Напълнете кеша с основа" 0 {Попълнете кеша с всички игри в текущата база}
menuText g TreeFileFillWithGame "Попълнете кеша с игра" 0 {Попълнете кеша с текущата игра в текущата база}
menuText g TreeFileSetCacheSize "Размер на кеша" 0 {Задайте размера на кеша}
menuText g TreeFileCacheInfo "Информация за кеша" 0 {Получете информация за използването на кеша}
menuText g TreeFileSave "Запазване на кеш файла" 0 {Запазете файла на дървовидния кеш (.stc).}
menuText g TreeFileFill "Попълване на кеш файл" 0 \
  {Попълнете кеш файла с обичайни начални позиции}
menuText g TreeFileBest "Списък с най-добрите игри" 0 {Покажете списък с най-добрите игри с дърво}
menuText g TreeFileGraph "Графичен прозорец" 0 {Покажете графиката за този клон на дървото}
menuText g TreeFileCopy "Копиране на дървовиден текст в клипборда" 1 \
  {Копирайте дървовидната статистика в клипборда}
menuText g TreeFileClose "Затворете прозореца на дървото" 0 {Затворете прозореца на дървото}
menuText g TreeMask "Маска" 0
menuText g TreeMaskNew "Нов" 0 {Нова маска}
menuText g TreeMaskOpen "Отворете" 0 {Отворена маска}
menuText g TreeMaskOpenRecent "Отворете последните" 0 {Отворете скорошната маска}
menuText g TreeMaskSave "Запазване" 0 {Запазете маската}
menuText g TreeMaskClose "затвори" 0 {Затворете маската}
menuText g TreeMaskFillWithGame "Напълнете с дивеч" 0 {Напълнете маската с дивеч}
menuText g TreeMaskFillWithBase "Напълнете с основа" 0 {Попълнете маската с всички игри в базата}
menuText g TreeMaskInfo "Информация" 0 {Показване на статистика за текущата маска}
menuText g TreeMaskDisplay "Показване на карта на маската" 0 {Показване на данни за маска в дървовидна форма}
menuText g TreeMaskSearch "Търсене" 0 {Търсене в текущата маска}
menuText g TreeSort "Сортиране" 0
menuText g TreeSortAlpha "Азбучен ред" 0
menuText g TreeSortECO "ЕКО код" 0
menuText g TreeSortFreq "Честота" 0
menuText g TreeSortScore "резултат" 0
menuText g TreeOpt "Опции" 0
menuText g TreeOptSlowmode "бавен режим" 0 {Бавен режим за актуализации (висока точност)}
menuText g TreeOptFastmode "Бърз режим" 0 {Бърз режим за актуализации (без транспониране на движение)}
menuText g TreeOptFastAndSlowmode "Бърз и бавен режим" 0 {Бърз режим, след това бавен режим за актуализации}
menuText g TreeOptStartStop "Автоматично опресняване" 0 {Превключва автоматичното опресняване на дървовидния прозорец}
menuText g TreeOptLock "Заключване" 0 {Заключване/отключване на дървото към текущата база данни}
menuText g TreeOptAutoLoadMask "Автоматично зареждане на последната маска" 0 \
  {Отваряне на последно използваната маска автоматично, когато се отвори дървовиден прозорец}
menuText g TreeOptTraining "обучение" 0 {Включете/изключете режима за обучение на дърво}
menuText g TreeOptDepth "Преместете дълбочината" 0 {Брой половин ходове за показване в дърво (1-4)}
menuText g TreeOptAutosave "Автоматично запазване на кеш файл" 0 \
  {Автоматично запазване на кеш файла при затваряне на дървовидния прозорец}
menuText g TreeHelp "Помощ" 0
menuText g TreeHelpTree "Помощ за дърво" 0
menuText g TreeHelpIndex "Помощен индекс" 0
menuText g TreeFindGames "Намери партии с анотация" 0 {Създаване на списък с партиите, в които този ход е изигран с анотация}
translate g SaveCache {Запазване на кеша}
translate g Training {обучение}
translate g PlayFromHere {Играйте от тук}
translate g PlayFromHereHelp {Двигателят отговаря, когато първо се достигне ограничението за време или дълбочина. Нула означава липса на ограничение за това поле.}
translate g PlayFromHereLimit {Задайте ограничение за време и дълбочина}
translate g PlayFromHereBusy {Първо завършете текущия преглед или Завършете играта.}
translate g TreeTrainingEndOfLine {Краят на реда е достигнат.}
translate g TreeTrainingMoveNotInBase {Този ход не е в базата данни.}
translate g LockTree {Заключване}
translate g TreeDepth {Дълбочина на дървото (половина ходове):}
translate g TreeLocked {заключено}
translate g TreeTimingSearch {търсене}
translate g TreeTimingStats {статистика}
translate g TreeBest {Най-доброто}
translate g TreeBestGames {Най-добрите игри с дървета}
translate g TreeFindAnyAnn {всяка анотация}
translate g TreeFindStalePos {Текущата позиция вече не съвпада с анотираната позиция в дървото.\nВърнете се към нея и опитайте отново.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate g TreeTitleRow \
  {    Ход                       ECO       Честота      Рез.   AvElo Perf avLen AvYear %Равенства %Победа}
translate g TreeTotal {ОБЩО}
translate g TreeWindowTitle {Дърво}
translate g DoYouWantToSaveFirst {Искате ли първо да спестите}
translate g AddToMask {Добавете към маската}
translate g RemoveFromMask {Премахване от маската}
translate g AddThisMoveToMask {Добавете този ход към маската}
translate g SearchMask {Търсене в Маска}
translate g DisplayMask {Дисплейна маска}
translate g Nag {Наг код}
translate g Marker {Маркер}
translate g Include {Включете}
translate g Exclude {Изключете}
translate g MainLine {Основна линия}
translate g Bookmark {Отметка}
translate g NewLine {Нова линия}
translate g ToBeVerified {Подлежи на проверка}
translate g ToTrain {Да тренирам}
translate g Dubious {Съмнително}
translate g ToRemove {За премахване}
translate g NoMarker {Без маркер}
translate g ColorMarker {Цвят}
translate g WhiteMark {Бяло}
translate g GreenMark {Зелено}
translate g YellowMark {Жълто}
translate g BlueMark {Синьо}
translate g RedMark {червено}
translate g CommentMove {Преместване на коментара}
translate g CommentPosition {Позиция за коментар}
translate g AddMoveToMaskFirst {Първо добавете движение към маската}
translate g OpenAMaskFileFirst {Първо отворете файл с маска}
translate g Positions {Позиции}
translate g Moves {се движи}

# Finder window:
menuText g FinderFile "Файл" 0
menuText g FinderFileSubdirs "Погледнете в поддиректории" 0
menuText g FinderFileClose "Затворете File Finder" 0
menuText g FinderSort "Сортиране" 0
menuText g FinderSortType "Тип" 0
menuText g FinderSortSize "Размер" 0
menuText g FinderSortMod "Променен" 0
menuText g FinderSortName "Име" 0
menuText g FinderSortPath "Пътека" 0
menuText g FinderTypes "Видове" 0
menuText g FinderTypesScid "Бази данни на Scid" 0
menuText g FinderTypesOld "Scid бази данни в стар формат" 0
menuText g FinderTypesPGN "PGN файлове" 0
menuText g FinderTypesEPD "EPD файлове" 0
menuText g FinderTypesRep "Репертоарни файлове" 0
menuText g FinderHelp "Помощ" 0
menuText g FinderHelpFinder "Помощ за File Finder" 0
menuText g FinderHelpIndex "Помощен индекс" 0
translate g FileFinder {Търсач на файлове}
translate g FinderDir {Справочник}
translate g FinderDirs {Справочници}
translate g FinderFiles {файлове}
translate g FinderUpDir {нагоре}
translate g FinderCtxOpen {Отворете}
translate g FinderCtxBackup {Архивиране}
translate g FinderCtxCopy {копие}
translate g FinderCtxMove {Движи се}
translate g FinderCtxDelete {Изтриване}

# Player finder:
menuText g PListFile "Файл" 0
menuText g PListFileUpdate "Актуализация" 0
menuText g PListFileClose "Затворете Player Finder" 0
menuText g PListSort "Сортиране" 0
menuText g PListSortName "Име" 0
menuText g PListSortElo "Ело" 0
menuText g PListSortGames "игри" 0
menuText g PListSortOldest "Най-старият" 0
menuText g PListSortNewest "Най-новите" 2

# Tournament finder:
menuText g TmtFile "Файл" 0
menuText g TmtFileUpdate "Актуализация" 0
menuText g TmtFileClose "Затворете Търсачката на турнири" 0
menuText g TmtSort "Сортиране" 0
menuText g TmtSortDate "Дата" 0
menuText g TmtSortPlayers "Играчи" 0
menuText g TmtSortGames "игри" 0
menuText g TmtSortElo "Ело" 0
menuText g TmtSortSite "сайт" 0
menuText g TmtSortEvent "Събитие" 1
menuText g TmtSortWinner "Победител" 0
translate g TmtLimit "Ограничение на списъка"
translate g TmtMeanElo "Средно Ело"
translate g TmtNone "Няма намерени съответстващи турнири."

# Graph windows:
menuText g GraphFile "Файл" 0
menuText g GraphFileColor "Запазване като цветен PostScript..." 8
menuText g GraphFileGrey "Запазване като PostScript в скала на сивото..." 8
menuText g GraphFileClose "Затваряне на прозореца" 6
menuText g GraphOptions "Опции" 0
menuText g GraphOptionsWhite "Бяло" 0
menuText g GraphOptionsBlack "черен" 0
menuText g GraphOptionsBoth "И двете" 1
menuText g GraphOptionsPInfo "Играч с информация за играча" 0
menuText g GraphOptionsEloFile "Elo от рейтинг файл" 0
menuText g GraphOptionsEloDB "Elo от база данни" 0
translate g GraphFilterTitle "Филтърна графика: процент игри, достигащи позиция"
translate g GraphAbsFilterTitle "Графика на филтъра: честота на игрите"
translate g GraphWinPctTitle "Филтърна графика: % победи (1-0 и 0-1) на текущата позиция по години"
translate g ConfigureFilter "Конфигурирайте X-оси за година, рейтинг и ходове"
translate g FilterEstimate "Оценка"
translate g TitleFilterGraph "scidCommunity: Филтърна графика"
translate g WinPct "печалба %"
translate g GraphLine "Линейна диаграма"
translate g GraphBar "Стълбовидна диаграма"
translate g GraphPopup "Изскачаща дъска"
translate g PgnVarClose {Затворете всички варианти}
translate g PgnVarOpen {Отворете всички варианти}
translate g PgnEvaluate {Оценете}
translate g PgnSaveEval {Запазване на оценката}
translate g PgnOptShort "Кратко (3-редово) заглавие"
translate g PgnOptSymbols "Символни анотации"
translate g PgnOptIndentC "Отстъп на коментарите"
translate g PgnOptIndentV "Вариации на отстъпа"
translate g PgnOptColumn "Стил на колона (едно движение на ред)"
translate g PgnOptSpace "Интервал след числата за преместване"
translate g PgnOptStripMarks "Отстранете кодовете на цветни квадратчета/стрелки"
translate g PgnOptBoldMainLine "Използвайте получер текст за ходове на основната линия"
translate g PgnOptCenter "Централно текущо движение"

# Analysis window:
translate g AddAllVariations {Добавяне на всички варианти}
translate g AddMove {Добавяне на движение}
translate g RemoveMove {Премахване на Преместване}
translate g Annotate {Анотирайте}
translate g FinishGame {Завършете играта}
translate g StartEngine {Стартирайте двигателя}
translate g LockEngine {Заключете двигателя до текущата позиция}
translate g AnalysisCommand {Команда за анализ}
translate g PreviousChoices {Предишни избори}
translate g AnnotateTime {Време на движение в сек.}
translate g AnnotateAll {За движения от двете страни}
translate g AnnotateWhite {Само за ходовете на белите}
translate g AnnotateBlack {Само за ходове на черните}
translate g AnnotateBlundersOnlyScoreChange {Анализът отчита грешка с промяна на резултата от/на:}
translate g LowPriority {Нисък приоритет на процесора}
translate g ConfigureInformant {Стойности на информатора}
translate g Informant!? {Интересен ход}
translate g Informant? {Лош ход}
translate g Informant?? {Гаф}
translate g Informant?! {Съмнителен ход}
translate g Informant+= {Белите имат леко предимство}
translate g Informant+/- {Бялото има ясно предимство}
translate g Informant+- {Белите имат решаващо предимство}
translate g Informant+-- {Бялото има смазващо предимство}
translate g AnalysisAutoCommentTooltip {Генерирайте AI коментар за цялата игра}
translate g MoveLabelBest {Най-добър}
translate g MoveLabelExcellent {Отличен}
translate g MoveLabelGood {Добър}
translate g MoveLabelInaccuracy {неточност}
translate g MoveLabelMistake {Грешка}
translate g MoveLabelBlunder {Груба грешка}
translate g MoveLabelBrilliant {Блестящ}
translate g MoveLabelGreat {Отличен ход}
translate g MoveLabelMiss {Пропусната възможност}
translate g MoveLabelForced {Принуден}
translate g MoveLabelBook {Теория}
translate g GameComment {Коментар на играта}
translate g GameCommentTooltip {Сканирайте играта за анотирани ходове и генерирайте резюме на AI}
translate g ReviewGameButton {Преглед на партията}
translate g ReviewGameButtonTooltip {Прегледай всеки ход от текущия вариант и му дай оценка}
translate g ReviewMoveButton {Коментар на хода}
translate g ReviewMoveButtonTooltip {Оцени изиграния ход и го запиши}
translate g ReviewSettings {Настройки на прегледа}
translate g ReviewSettingsTooltip {Configure the review settings}
translate g ToolsWhatThreat {Каква е заплахата?}
translate g ToolsWhatThreatTooltip {Попитай двигателя какво заплашва страната на ход}
translate g WhatThreatRunning {Анализ на заплахите вече тече.}
translate g WhatThreatNoEngine {Няма настроен двигател. Изберете такъв в Инструменти -> Списък с двигатели или първо отворете прозорец на двигател.}
translate g WhatThreatNoPosition {Няма позиция за разглеждане.}
translate g WhatThreatNoMove {Тук няма ход за коментиране. Първо отидете на ход в партията.}
translate g WhatThreatFailed {Анализът на заплахите не можа да стартира: %s}
translate g WhatThreatNothingForcing {%s няма нищо форсиращо тук: нито един ход не печели материал и не дава шах.}
translate g ReviewVerifier {Проверяващ двигател}
translate g ReviewVerifierOff {Изключено (без проверка)}
translate g ReviewVarLines {Варианти за запис}
translate g ReviewVarCp {Граница на вариантите (cp)}
translate g ReviewReplaceMarks {Заменете противоречивите оценки и оценки}
translate g ReviewLabelsTab {Етикети}
translate g ReviewLabelsIntro {Те избират кои думи рецензията записва в коментарите за движение на играта (преглед на играта, партидно анотиране и коментар за движение по същия начин); [%eval …] винаги се записва; маркировките на дъската не се променят от тези полета.}
translate g ReviewLabelDescBest {най-горният ход, първият избор на двигателя}
translate g ReviewLabelDescExcellent {пропуск, по-малко от 2% загубен шанс за печалба}
translate g ReviewLabelDescGood {пропуск, 2–5% загубен шанс за печалба}
translate g ReviewLabelDescInaccuracy {грешка, 5–10% загубен шанс за печалба}
translate g ReviewLabelDescMistake {грешка, загубени 10–20% шанс за печалба}
translate g ReviewLabelDescBlunder {грешка, 20% или повече шанс за печалба}
translate g ReviewLabelDescBrilliant {разумна жертва, най-добрият ход и все още не печели}
translate g ReviewLabelDescGreat {единственият ход, запазва играта или спасява загубена позиция}
translate g ReviewLabelDescMiss {изхвърлено печелившо предимство}
translate g ReviewLabelDescForced {единственият законен ход, няма друг ход, който може да се играе}
translate g ReviewLabelDescBook {движение на книга, следва първата книга}
translate g ReviewMoveWait {Изчакай дълбочината на прегледа}
translate g ReviewMovetime {Ограничение на времето (ms)}
translate g ReviewCloudAdopted {%s from the cloud}
translate g ReviewCloudEval {Cloud pre-pass}
translate g ReviewEstimatedRating {оценка на представянето (от тази партия)}
translate g ReviewOpeningMoves {Начални ходове}
translate g ReviewFromPreset {%s (от профила на машината)}
translate g ReviewProgress {Преглед на позиция %s от %s}
translate g ReviewWaitForDepth {Изчакване на дълбочина %s}
translate g ReviewFailed {Прегледът е неуспешен: %s}
translate g ReviewCoach {Текст на треньора}
translate g ReviewCoachProgress {отбелязване %s от %s · текст %s от %s}
translate g ReviewCoachStreamWaiting {В очакване на отговора...}
translate g ReviewWriting {Записване на прегледа...}
translate g ReviewCoachSettings {Настройки на треньора...}
translate g ReviewTab {Преглед}
translate g ReviewCoachTab {Треньор}
translate g CoachRequestCeilingLabel {Общо времево ограничение (секунди):}
translate g CoachRequestCeilingHint {Цялата заявка се спира след това време, дори докато все още отговаря. Без ограничение позволява на бавен модел да завърши, колкото и дълго да е необходимо.}
translate g CoachCeilingNoLimit {Без ограничение}
translate g CoachIdleTimeoutLabel {Откажете се след липса на отговор за (минути):}
translate g CoachIdleTimeoutHint {Ако не пристигнат данни за толкова минути, заявката се спира и се опитва отново (0 я изключва). Общото времево ограничение по-горе все още може да спре отговор, който все още пристига.}
translate g CoachEffortLabel {Усилие за разсъждение:}
translate g CoachEffortOllamaHint {Настройката на Олама за този модел.}
translate g CoachEffortOllamaUnreadHint {Контролите за мислене на модела не могат да бъдат разчетени; true или false се изпраща като настройка на мисленето на Ollama.}
translate g CoachEffortOpenAIHint {Стойности, които тази крайна точка приема за този модел. Стойност, която не приема, може да провали заявката.}
translate g CoachEffortOpenAIUnknownHint {Тази крайна точка не рекламира своите нива на разсъждение; това са често срещани имена, а не гарантиран списък.}
translate g CoachEffortPGSHint {Изпратено като reasoning_effort. моделът по подразбиране не изпраща нищо; никой не изключва мисленето там, където моделът го поддържа, а по-високите нива изискват повече мислене.}
translate g CoachEffortPGSThinkOff {Документирано за този модел: не мисли по подразбиране; изберете високо или максимално, за да включите мисленето.}
translate g CoachEffortPGSThinkOn {Документирано за този модел: мисли по подразбиране; не изберете нито един за бърз, директен отговор.}
translate g CoachThinkingLevelLabel {Ниво на мислене:}
translate g CoachThinkingBudgetLabel {Мислен бюджет:}
translate g CoachEffortGeminiLevelHint {Колко моделът може да мисли, преди да отговори.}
translate g CoachEffortGeminiBudgetHint {Токени, които моделът може да изразходва за мислене, или 0, за да изключите мисленето, когато моделът го позволява.}
translate g CoachEffortDeepSeekHint {Усилието на DeepSeek да обоснове това искане.}
translate g CoachModelsLoading {Моделите се зареждат...}
translate g CoachModelsNeedKey {Първо въведете API ключ, за да заредите списъка с модели.}
translate g CoachModelsNeedEndpoint {Първо въведете крайна точка, за да заредите списъка с модели.}
translate g CoachModelsFailed {Неуспешно зареждане на списъка с модели от}
translate g CoachPresetLabel {Предварителна настройка:}
translate g CoachPresetSaveAs {Запиши като...}
translate g CoachPresetUpdate {Актуализация}
translate g CoachPresetDelete {Изтриване}
translate g CoachPresetName {Предварително зададено име:}
translate g CoachPresetSaveTitle {Запазване на предварителна настройка}
translate g ReviewCoachNoModel {Текстът на треньора е включен, но няма настроен модел. Отворете настройките на прегледа и отворете раздела Coach, за да изберете доставчик и модел.}
translate g ReviewCoachKept {Прегледът е отменен: запазени са %s от %s бележки на треньора.}
translate g ReviewCoachFailed {Треньорска проза: %s от %s отговори са неуспешни; %s се върна с проза. Първият отказ беше: %s}
translate g ReviewCoachDiscarded {Прегледът е готов, но текстът на треньора бе изхвърлен: друга партия бе отворена, докато моделът пишеше.}
translate g ReviewCoachSummaryLabel {Резюме}
translate g ReviewCoachLevelLabel {Ниво}
translate g ReviewCoachOpeningLabel {Отваряне}
translate g ReviewCoachOpeningPhase {Фаза на отваряне}
translate g ReviewCoachMiddlegamePhase {Мидългейм фаза}
translate g ReviewCoachEndgamePhase {Ендшпил фаза}
translate g ReviewCoachPhase {движи %d-%d - точност W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate g ReviewReportMarker {Преглед на играта}
translate g ReviewReportSide {%s: %s%% точност, ACPL %d}
translate g ReviewReportKeyMoments {Ключови моменти: %s}
translate g ReviewReportPhases {Фази: %s}
translate g ReviewReportPhase {%s ходове %d-%d (%s %.1f / %s %.1f)}
translate g ReviewReportOpening {отваряне}
translate g ReviewReportMiddlegame {мителшпил}
translate g ReviewReportEndgame {край на играта}
translate g TimeMs {Време (ms)}


# Book window
translate g Book {книга}
translate g OtherBookMoves {Книга на противника}
translate g OtherBookMovesTooltip {Ходове, на които противникът има отговор}
translate g Alphabetical {Азбучен ред}
translate g BookCount {Книги}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate g ObrBookMove {Движи се}
translate g ObrBookGames {игри}
translate g ObrBookFrequency {Честота}
translate g ObrBookScore {резултат}
translate g ObrBookWDB {W/D/B%}
translate g ObrBookElo {Ело}
translate g ObrBookPerf {Perf}
translate g ObrBookNoStats {(няма статистика)}
translate g ObrBookDetail {%s %d игри (честота %.1f%%): +%d =%d -%d (Бяло/Равенство/Черно) резултат %.1f%% Elo %s Perf %s цвят %s флагове 0x%02X}
translate g ObrColourRed {червено}
translate g ObrColourBlue {синьо}
translate g ObrColourGreen {зелено}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate g CtgChooseSource {Изберете книгата CTG (.ctg): нейните .cto и .ctb файлове трябва да са в една и съща папка}
translate g CtgChooseDest {Изберете къде да запазите OBR книгата (.obr)}
translate g CtgConverting {Преобразуване}
translate g CtgConvertDone {Книгата е запазена:}

# Configure Engines dialog:
translate g EngineList {Конфигуриране на двигатели}
translate g EngineName {Име}
translate g EngineCmd {командване}
translate g EngineArgs {Параметри}
translate g EngineLimits {Ограничения}
translate g EngineLimitsHint {Празно поле — без ограничение.}
translate g EngineLimitsInvalid {Дълбочината трябва да е 1-500, а ограничението по време 1-3600000 мс; празно поле — без ограничение.}
translate g EngineDir {Справочник}
translate g EngineElo {Ело}
translate g EngineTime {Дата}
translate g EngineNew {Нов}
translate g EngineEdit {Редактиране}
translate g EngineRequired {Полетата с удебелен шрифт са задължителни; други не са задължителни}
translate g EngineNameInUse {Вече има двигател с име %s. Да се запази този като %s?}
translate g EngineProtocol {Комуникационен протокол}
translate g EngineNotation {Нотиране на ходовете}
translate g EngineFlipEvaluation {Обърнете перспективата за оценка}
translate g EngineShowLog {Показване на регистъра на комуникацията}
translate g EboardGuideReplay {Електронна дъска: насочвано повторение}
translate g EboardGuideReplayTip {След като направите хода, дъската светва, преминете към следващия ход на играта}
translate g EboardGuidePause {E-board: пауза преди следващия ход (секунди)}
translate g EboardGuidePauseTip {Време е да помислите, след като направите ход, преди дъската да освети следващия}
translate g EboardGuidePauseAnnotated {Електронна дъска: спиране на анотирани ходове}
translate g EboardGuidePauseAnnotatedTip {Когато даден ход има знак за коментар или анотация (!!, !, !?, ?!, ?, ??), изчакайте Напред, преди да осветите следващия ход}
translate g EngineNetworkd {Приемайте отдалечени връзки}
translate g EngineSelect {Изберете текущия двигател}
translate g EngineAddLocal {Добавете локален двигател}
translate g EngineAddRemote {Добавете дистанционен двигател}
translate g EngineReload {Презаредете текущия двигател}
translate g EngineClone {Създайте копие на текущия двигател}
translate g EngineDuplicate {Дублирай}
translate g EngineDelete {Изтрийте текущия двигател}
translate g EngineOpenWindow {Отворете прозореца на двигателя}
translate g EngineShortcut {Пряк път}
translate g EngineShortcutNone {Няма}
translate g EngineShortcutWindow {Прозорец %s (%s)}
translate g EngineShortcutKeys {Клавиши за бърз достъп}
translate g EngineShortcutKeysHelp {Изберете ключа, който стартира всеки прозорец на двигателя. Натиснете Промяна..., след това клавишната комбинация, която желаете. Ключ, който вече е използван от друга команда, се отказва.}
translate g EngineShortcutChange {промяна...}
translate g EngineShortcutReset {Нулирайте до F2 и F3}
translate g EngineShortcutPress {Натиснете новата клавишна комбинация за прозореца на двигателя %s.\nEscape се отменя.}
translate g EngineShortcutInUse {Ключът %s вече се използва от друга команда. Изберете друг.}
translate g EngineShortcutUnsafe {Изберете функционален клавиш или клавишна комбинация, която включва Ctrl, Alt или Command.}
translate g EngineShortcutReserved {Този ключ е запазен от операционната система или чрез редактиране на текст. Изберете друг.}

# PGN window menus:
menuText g PgnFile "Файл" 0
menuText g PgnFileCopy "Копиране на играта в клипборда" 0
menuText g PgnFilePrint "Печат във файл..." 0
menuText g PgnFileClose "Затворете PGN прозореца" 10
menuText g PgnOpt "Дисплей" 0
menuText g PgnOptColor "Цветен дисплей" 0
menuText g PgnOptShort "Кратко (3-редово) заглавие" 0
menuText g PgnOptSymbols "Символни анотации" 1
menuText g PgnOptIndentC "Отстъп на коментарите" 0
menuText g PgnOptIndentV "Вариации на отстъпа" 7
menuText g PgnOptColumn "Стил на колона (едно движение на ред)" 1
menuText g PgnOptSpace "Интервал след числата за преместване" 1
menuText g PgnOptStripMarks "Отстранете кодовете на цветни квадратчета/стрелки" 1
menuText g PgnOptBoldMainLine "Използвайте получер текст за ходове на основната линия" 4
menuText g PgnOptCenter "Централно текущо движение" 7
menuText g PgnColor "Цветове" 0
menuText g PgnColorHeader "Заглавка..." 0
menuText g PgnColorAnno "анотации..." 0
menuText g PgnColorComments "коментари..." 0
menuText g PgnColorVars "Вариации..." 0
menuText g PgnColorBackground "фон..." 0
menuText g PgnColorMain "Главна линия..." 0
menuText g PgnColorCurrent "Текущ фон на движение..." 1
menuText g PgnHelp "Помощ" 0
menuText g PgnHelpPgn "Помощ за PGN" 0
menuText g PgnHelpIndex "Индекс" 0
translate g PgnWindowTitle {Нотация - игра %u}

# Notation pane (PGN window) button tooltips:
translate g TBLookupTooltip {Търсене в таблична база на Lichess}
translate g LichessEvalTooltip {Lichess облачна оценка за текущата позиция}
translate g LichessUploadTooltip {Качете играта на Lichess.org}
translate g ChessComTooltip {Отворете играта в таблото за анализ на Chess.com}
translate g ChessDBTooltip {Отворете текущата позиция в ChessDB.cn}
translate g LichessOpenExTooltip {Lichess Opening Explorer за текущата позиция}
translate g LichessMonitorTooltip {Поставяне на пауза/възобновяване на актуализациите на живо}

# Crosstable window menus:
menuText g CrosstabFile "Файл" 0
menuText g CrosstabFileText "Печат в текстов файл..." 9
menuText g CrosstabFileHtml "Печат в HTML файл..." 9
menuText g CrosstabFileClose "Затворете прозореца Crosstable" 0
menuText g CrosstabEdit "Редактиране" 0
menuText g CrosstabEditEvent "Събитие" 0
menuText g CrosstabEditSite "сайт" 0
menuText g CrosstabEditDate "Дата" 0
menuText g CrosstabOpt "Дисплей" 0
menuText g CrosstabOptAll "Всичко-игра-всички" 0
menuText g CrosstabOptSwiss "швейцарски" 0
menuText g CrosstabOptKnockout "Нокаут" 0
menuText g CrosstabOptAuto "Авто" 1
menuText g CrosstabOptAges "Възрасти в години" 8
menuText g CrosstabOptNats "Националности" 0
menuText g CrosstabOptRatings "Оценки" 0
menuText g CrosstabOptTitles "Заглавия" 0
menuText g CrosstabOptBreaks "Резултати за тайбрек" 4
menuText g CrosstabOptDeleted "Включете изтритите игри" 8
menuText g CrosstabOptColors "Цветове (само швейцарска маса)" 0
menuText g CrosstabOptColumnNumbers "Номерирани колони (само таблица All-play-all)" 2
menuText g CrosstabOptGroup "Групови резултати" 0
menuText g CrosstabSort "Сортиране" 0
menuText g CrosstabSortName "Име" 0
menuText g CrosstabSortRating "Рейтинг" 0
menuText g CrosstabSortScore "резултат" 0
menuText g CrosstabColor "Цвят" 0
menuText g CrosstabColorPlain "Обикновен текст" 0
menuText g CrosstabColorHyper "Хипертекст" 0
menuText g CrosstabHelp "Помощ" 0
menuText g CrosstabHelpCross "Помощ за Crosstable" 0
menuText g CrosstabHelpIndex "Помощен индекс" 0
translate g SetFilter {Задаване на филтър}
translate g AddToFilter {Добавяне към филтъра}
translate g Swiss {швейцарски}
translate g Category {Категория}

# Opening report window menus:
menuText g OprepFile "Файл" 0
menuText g OprepFileText "Печат в текстов файл..." 9
menuText g OprepFileHtml "Печат в HTML файл..." 9
menuText g OprepFileOptions "Опции..." 0
menuText g OprepFileClose "Затворете прозореца за отчет" 0
menuText g OprepFavorites "Любими" 1
menuText g OprepFavoritesAdd "Добавяне на отчет..." 0
menuText g OprepFavoritesEdit "Редактиране на предпочитаните отчети..." 0
menuText g OprepFavoritesGenerate "Генериране на отчети..." 0
menuText g OprepHelp "Помощ" 0
menuText g OprepHelpReport "Отваряне на помощ за отчет" 0
menuText g OprepHelpIndex "Помощен индекс" 0

# Header search:
translate g HeaderSearch {Търсене в заглавието}
translate g EndSideToMove {Страна за преместване в края на играта}
translate g GamesWithNoECO {Игри без ECO?}
translate g GameLength {Дължина на играта}
translate g FindGamesWith {Намерете игри с флагове}
translate g StdStart {Нестандартно начало}
translate g Promotions {Промоции}
translate g Variations {Вариации}
translate g Annotations {анотации}
translate g DeleteFlag {Изтриване на флаг}
translate g WhiteOpFlag {Бял отвор}
translate g BlackOpFlag {Черен отвор}
translate g MiddlegameFlag {Мидългейм}
translate g EndgameFlag {Край на играта}
translate g NoveltyFlag {Новост}
translate g PawnFlag {Пешка структура}
translate g TacticsFlag {Тактика}
translate g QsideFlag {Игра на Queenside}
translate g KsideFlag {Кралска игра}
translate g BrilliancyFlag {Блясък}
translate g BlunderFlag {Гаф}
translate g UserFlag {Потребител}
translate g PgnContains {PGN съдържа текст}
translate g PgnTag {Етикет}
translate g TagContains {съдържа}
translate g TagValuesTip {Избройте всички стойности на този таг (например всички анотатори) и броя на игрите за всеки един}
translate g TagValuesNone {Нито една игра няма етикет "%s".}
translate g TagValuesTotal {%1$s имена, %2$s игри}
translate g EcoCodesTotal {%1$s кодове, %2$s игри}
translate g TagValuesWritten {С текст}
translate g TagValuesReplaceTip {Изберете едно или повече имена в списъка и ги заменете с това}
translate g TagValuesConfirm {Промяна на етикета „%1$s“ на %2$s игри на „%3$s“?}
translate g Variant {Вариант}
translate g Annotator {Анотатор}
translate g Cmnts {Само анотирани игри}

# Game list window:
translate g GlistNumber {Номер}
translate g GlistWhite {Бяло}
translate g GlistBlack {черен}
translate g GlistWElo {W-Elo}
translate g GlistBElo {Б-Ело}
translate g GlistEvent {Събитие}
translate g GlistSite {сайт}
translate g GlistRound {Кръгъл}
translate g GlistDate {Дата}
translate g GlistYear {година}
translate g GlistEDate {Дата на събитието}
translate g GlistResult {Резултат}
translate g GlistLength {Дължина}
translate g GlistCountry {държава}
translate g GlistECO {ЕКО}
translate g GlistOpening {Отваряне}
translate g GlistEndMaterial {Краен материал}
translate g GlistDeleted {Изтрито}
translate g GlistFlags {Знамена}
translate g GlistVars {Вариации}
translate g GlistComments {Коментари}
translate g GlistAnnos {анотации}
translate g GlistStart {Започнете}
translate g GlistGameNumber {Номер на играта}
translate g GlistAverageElo {Средно Ело}
translate g GlistRating {Рейтинг}
translate g GlistFindText {Намерете текст}
translate g GlistMoveField {Движи се}
translate g GlistEditField {Конфигуриране}
translate g GlistAddField {Добавете}
translate g GlistDeleteField {Премахнете}
translate g GlistWidth {ширина}
translate g GlistAlign {Подравнете}
translate g GlistAlignL {Подравняване: ляво}
translate g GlistAlignR {Подравняване: надясно}
translate g GlistAlignC {Подравняване: център}
translate g GlistColor {Цвят}
translate g GlistSep {Разделител}
translate g GlistCurrentSep {-- Актуално --}
translate g GlistNewSort {Нов}
translate g GlistAddToSort {Добавете}

# base sorting
translate g GsortSort {Сортиране...}
translate g GsortDate {Дата}
translate g GsortYear {година}
translate g GsortEvent {Събитие}
translate g GsortSite {сайт}
translate g GsortRound {Кръгъл}
translate g GsortWhiteName {Бяло име}
translate g GsortBlackName {Черно име}
translate g GsortECO {ЕКО}
translate g GsortResult {Резултат}
translate g GsortMoveCount {Брой ходове}
translate g GsortAverageElo {Средно Ело}
translate g GsortCountry {държава}
translate g GsortDeleted {Изтрито}
translate g GsortEventDate {Дата на събитието}
translate g GsortWhiteElo {Бяло Ело}
translate g GsortBlackElo {Черно Ело}
translate g GsortComments {Коментари}
translate g GsortVariations {Вариации}
translate g GsortNAGs {NAGs}
translate g GsortAscending {Възходящо}
translate g GsortDescending {Спускане}
translate g GsortAdd {Добавете}
translate g GsortStore {Магазин}
translate g GsortLoad {Заредете}

# menu shown with right mouse button down on game list.
translate g GlistRemoveSelectedFromFilter {Премахване на избраните игри от филтъра}
translate g GlistExportSelected {Експортиране на избрани игри...}
translate g GlistRemoveThisGameFromFilter  {Премахнете тази игра от филтъра}
translate g GlistRemoveGameAndAboveFromFilter  {Премахнете играта (и всичко над нея) от филтъра}
translate g GlistRemoveGameAndBelowFromFilter  {Премахнете играта (и всички под нея) от филтъра}
translate g GlistDeleteGame {(От)Изтриване на тази игра}
translate g GlistDeleteAllGames {Изтриване на всички игри във филтъра}
translate g GlistUndeleteAllGames {Възстановяване на всички игри във филтъра}
translate g GlistMergeGameInBase {Обединяване на играта}

# Maintenance window:
translate g DatabaseName {Име на базата данни:}
translate g TypeIcon {Тип икона:}
translate g NumOfGames {игри:}
translate g NumDeletedGames {Изтрити игри:}
translate g NumFilterGames {Игри във филтъра:}
translate g YearRange {Годишен диапазон:}
translate g RatingRange {Диапазон на оценка:}
translate g Description {Описание}
translate g Flag {Флаг}
translate g CustomFlags {Персонализирани знамена}
translate g DeleteCurrent {Изтриване на текущата игра}
translate g DeleteFilter {Изтриване на филтър игри}
translate g DeleteAll {Изтрийте всички игри}
translate g UndeleteCurrent {Възстановяване на текущата игра}
translate g UndeleteFilter {Възстановяване на филтърни игри}
translate g UndeleteAll {Възстановяване на всички игри}
translate g DeleteTwins {Изтриване на игри близнаци}
translate g MarkCurrent {Маркирайте текущата игра}
translate g MarkFilter {Маркирайте филтърни игри}
translate g MarkAll {Маркирайте всички игри}
translate g UnmarkCurrent {Демаркирайте текущата игра}
translate g UnmarkFilter {Демаркиране на филтърни игри}
translate g UnmarkAll {Демаркирайте всички игри}
translate g Spellchecking {Проверка на правописа}
translate g Players {Играчи}
translate g Events {събития}
translate g Sites {сайтове}
translate g Rounds {кръгове}
translate g DatabaseOps {Операции с бази данни}
translate g ReclassifyGames {ЕКО-класифицирани игри}
translate g CompactDatabase {Компактна база данни}
translate g SortDatabase {Сортиране на база данни}
translate g AddEloRatings {Добавете Elo оценки}
translate g AutoloadGame {Автоматично зареждане на номера на играта}
translate g StripTags {Отстранете PGN таговете}
translate g StripTag {Етикет за лента}
translate g Cleaner {Чистачка}
translate g CleanerHelp {Scid Cleaner ще извърши всички действия по поддръжката, които изберете от списъка по-долу, върху текущата база данни.
Текущите настройки в диалоговите прозорци за ECO класификация и изтриване на близнаци ще се прилагат, ако изберете тези функции.}
translate g CleanerConfirm {Веднъж започнала поддръжката на Cleaner, тя не може да бъде прекъсвана!

Това може да отнеме много време при голяма база данни в зависимост от функциите, които сте избрали, и текущите им настройки.

Сигурни ли сте, че искате да започнете функциите за поддръжка, които сте избрали?}
# Twinchecker
translate g TwinCheckUndelete {обръщам; "u" отменя и двете)}
translate g TwinCheckprevPair {Предишен чифт}
translate g TwinChecknextPair {Следваща двойка}
translate g TwinChecker {scidCommunity: Двойна игра за проверка}
translate g TwinCheckTournament {Игри в турнира:}
translate g TwinCheckNoTwin {Няма близнак}
translate g TwinCheckNoTwinfound {Не беше открит близнак за тази игра.\nЗа да не показвате близнаци чрез този прозорец, първо трябва да използвате функцията „Изтриване на игри с близнаци...“.}
translate g TwinCheckTag {Споделяне на етикети...}
translate g TwinCheckFound1 {Scid намери $result двойни игри}
translate g TwinCheckFound2 {и задайте техните флагове за изтриване}
translate g TwinCheckNoDelete {В тази база данни няма игри за изтриване.}
translate g TwinCriteria1 {Вашите настройки за намиране на игри с близнаци е потенциално вероятно\nда накарат игрите без близнаци с подобни ходове да бъдат маркирани като близнаци.}
translate g TwinCriteria2 {Препоръчително е, ако изберете „Не“ за „едни и същи ходове“, да изберете „Да“ за настройките за цветове, събитие, сайт, кръг, година и месец.\nИскате ли да продължите и да изтриете близнаците въпреки това?}
translate g TwinCriteria3 {Препоръчително е да посочите „Да“ за поне две от настройките „същият сайт“, „същият кръг“ и „същата година“.\nИскате ли въпреки това да продължите и да изтриете близнаци?}
translate g TwinCriteriaConfirm {scidCommunity: Потвърдете настройките за близнаци}
translate g TwinChangeTag "Променете следните тагове на играта:\n\n"
translate g AllocRatingDescription "Тази команда ще използва текущия файл за проверка на правописа, за да добави Elo оценки към игрите в тази база данни. Когато даден играч няма текуща оценка, но неговата/нейната оценка по време на играта е посочена във файла за проверка на правописа, тази оценка ще бъде добавена."
translate g RatingOverride "Презаписване на съществуващи ненулеви оценки"
translate g AddRatings "Добавете оценки към:"
translate g AddedRatings {Scid добави $r Elo оценки в $g игри.}

#Bookmark editor
translate g NewSubmenu "Ново подменю"

# Comment editor:
translate g AnnotationSymbols  {Символи за анотации:}
translate g NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate g Comment {коментар:}
translate g Format {Форматиране}
translate g Bold {Удебелен}
translate g Italic {Курсив}
translate g Underline {Подчертайте}
translate g TextColor {Цвят на текста...}
translate g CommentDefaultColor {Цвят на коментара по подразбиране...}
translate g CommentFont {Шрифт...}
translate g RemoveFormatting {Премахнете форматирането}
translate g Family {семейство}
translate g Size {Размер}
translate g FontSizeWarning {Размерът на шрифта трябва да е положително цяло число.}
translate g Green {Зелено}
translate g Blue {Синьо}
translate g Red {червено}
translate g Brown {кафяво}
translate g CustomColor {Персонализиран цвят...}
translate g InsertMark {Поставете знак}
translate g InsertMarkHelp {Вмъкване/премахване на знак: Изберете цвят, тип, квадрат.
Вмъкване/премахване на стрелка: Щракнете с десния бутон върху два квадрата.}

# Nag buttons in comment editor:
translate g GoodMove {Добър ход}
translate g PoorMove {Лош ход}
translate g ExcellentMove {Отличен ход}
translate g Blunder {Гаф}
translate g InterestingMove {Интересен ход}
translate g DubiousMove {Съмнителен ход}
translate g WhiteDecisiveAdvantage {Белите имат решаващо предимство}
translate g BlackDecisiveAdvantage {Черните имат решаващо предимство}
translate g WhiteClearAdvantage {Бялото има ясно предимство}
translate g BlackClearAdvantage {Черното има ясно предимство}
translate g WhiteSlightAdvantage {Белите имат леко предимство}
translate g BlackSlightAdvantage {Черното има леко предимство}
translate g WhiteCrushing {Бялото има смазващо предимство}
translate g BlackCrushing {Черните имат смазващо предимство}
translate g Equality {Равенство}
translate g Unclear {Неясно}
translate g Diagram {Диаграма}
translate g OnlyMove {Само се движи}
translate g ActiveEquality {Равни шансове, активна позиция}
translate g WhiteInitiative {Белите имат инициативата}
translate g BlackInitiative {Черните имат инициативата}
translate g WhiteAttack {Уайт има атаката}
translate g BlackAttack {Черните имат атаката}
translate g BetterIs {По-добре е}
translate g WorseMove {По-лош ход}
translate g EquivalentMove {Еквивалентен ход}

# Board search:
translate g BoardSearch {Търсене на борда}
translate g FilterOperation {Операция на текущия филтър:}
translate g SearchAllOpenDatabases {Всички отворени бази данни}
translate g SearchAllSkipped {Търсенето спря след грешка. %d отворени бази данни не бяха търсени.}

# Choosing the databases a search runs on:
translate g SelectDatabases {Бази данни}
translate g DBSelectTitle {Бази данни за търсене}
translate g SelectDBPreset {Предварителна настройка:}
translate g DBColumnName {Име}
translate g DBColumnStatus {Статус}
translate g DBColumnGames {игри}
translate g DBColumnMemory {памет}
translate g DBColumnFile {Файл}
translate g DBColumnFolder {Папка}
translate g DBStatusOpen {Отворете #%s}
translate g DBStatusClosed {Не е отворено}
translate g DBSelectNone {Няма избрана база данни}
translate g DBSelectOne {%s (База данни %s)}
translate g DBSelectOneClosed {%s (не е отворен)}
translate g DBSelectMany {%s бази данни — %s не са отворени}
translate g DBSelectPicked {%s избран — %s не е отворен}
translate g DBSelectSearchMany {Търсене във филтрите на %s бази данни.}
translate g DBSelectFailedOpen {%s база данни не можаха да бъдат отворени и не бяха търсени: %s}
translate g DBSelectSets {Изгледи}
translate g DBSelectSetsHint {Един изглед показва резултат от едно търсене в няколко бази данни. Потърсете отново в него, за да го прецизирате.}
translate g DBSelectSet {Преглед}
translate g DBSelectSetUse {Търсене в този изглед}
translate g DBSelectSetClose {Изглед отблизо}
translate g MergedListTitle {Обединен списък с игри}
translate g MergedViewTitle {Преглед на %s}
translate g MergedPrev {Предишна страница}
translate g MergedNext {Следваща страница}
translate g MergedStatus {%s бази данни, %s игри; показва %s}
translate g Number {Номер}
translate g MergedCopyPgn {Копирайте игри като PGN}
translate g MergedOneList {Един списък по подразбиране}
translate g MergedDatabases {Бази данни (%s)}
translate g MergedPagerAuto {Автоматично (%s редове)}
translate g MergedPagerAll {Всички игри}
translate g MergedPagerCustom {По избор… %s}
translate g MergedPagerCustomAsk {Персонализирано...}
translate g MergedPagerRows {Игри на страницата:}
translate g MergedPagerPage {Страница %s от %s}
translate g MergedMembersTitle {Бази данни}
translate g MergedMembersAdd {Добавяне на база данни...}
translate g MergedMembersRemove {Премахнете}
translate g MergedNoSet {Този изглед не е резултат от търсенето, тъй като няма база данни за редактиране.}
translate g MergedChainGone {Търсенията, които направиха този изглед, вече не са налични, така че базата данни не може да бъде доведена до същия резултат.}
translate g MergedReplay {Приложение на търсенето към %s}
translate g MergedStaleDatabase {Базата данни в този списък беше затворена. Потърсете отново, за да опресните списъка.}
translate g MergedFlagFailed {%s от %s игри не можеха да бъдат променени: %s}
translate g SearchSetName {Преглед на %s · %s}
translate g DBPresetReplace {Предварителна настройка с това име съществува — Запазването я замества.}
translate g DBPresetHint {Предварително попълнени от избраните бази данни; редактирайте името, за да запазите втора предварителна настройка върху същите бази данни.}
translate g DBPresetDelete {Изтриване на предварително зададеното „%s“?}
translate g SearchResultGone {Партията, от която идва този резултат, вече не е в тази база данни.}
translate g FilterAnd {И (ограничен филтър)}
translate g FilterOr {ИЛИ (Добавяне към филтъра)}
translate g FilterIgnore {ИГНОРИРАНЕ (Нулиране на филтъра)}
translate g FilterInvert {Обърнете}
translate g SearchType {Тип търсене:}
translate g SearchBoardExact {Точна позиция (всички фигури на едни и същи квадратчета)}
translate g SearchBoardPawns {Пешки (еднакъв материал, всички пешки на едни и същи полета)}
translate g SearchBoardFiles {Файлове (еднакъв материал, всички пионки на едни и същи файлове)}
translate g SearchBoardAny {Всякакви (еднакъв материал, пешки и фигури навсякъде)}
translate g SearchInRefDatabase {Търсене в справочна база данни}
translate g LookInVars {Вижте във варианти}

# Moves search:
translate g MovesSearchHint {SAN се движи по ред, напр. e4 e5 Nf3. "?" съответства на всеки отделен ход.}
translate g LastMoveIsMate {Последният ход е приятел}

# Material search:
translate g MaterialSearch {Търсене на материали}
translate g Material {Материал}
translate g Patterns {Шарки}
translate g Zero {Нула}
translate g Any {Всякакви}
translate g CurrentBoard {Текущ съвет}
translate g CommonEndings {Често срещани окончания}
translate g CommonPatterns {Често срещани модели}
translate g MaterialDiff {Материална разлика}
translate g squares {квадрати}
translate g SameColor {Същият цвят}
translate g OppColor {Противоположен цвят}
translate g Either {Или}
translate g MoveNumberRange {Преместване на числов диапазон}
translate g MatchForAtLeast {Съвпадение за поне}
translate g HalfMoves {полуходове}

# Common endings in material search:
translate g EndingPawns {Пешки окончания}
translate g EndingRookVsPawns {Топ срещу пешка(и)}
translate g EndingRookPawnVsRook {Топ и 1 пешка срещу топ}
translate g EndingRookPawnsVsRook {Топ и пешка(и) срещу топ}
translate g EndingRooks {Краища на топ срещу топ}
translate g EndingRooksPassedA {Топ срещу топ завършвания с подадена а-пешка}
translate g EndingRooksDouble {Краища на двоен топ}
translate g EndingBishops {Епископ срещу епископ}
translate g EndingBishopVsKnight {Краища на епископ срещу рицар}
translate g EndingKnights {Краища на Рицар срещу Рицар}
translate g EndingQueens {Кралица срещу кралица}
translate g EndingQueenPawnVsQueen {Дама и 1 пешка срещу дама}
translate g BishopPairVsKnightPair {Два епископа срещу два коня мителшпил}

# Common patterns in material search:
translate g PatternWhiteIQP {Бял IQP}
translate g PatternWhiteIQPBreakE6 {Бял IQP: d4-d5 прекъсване срещу e6}
translate g PatternWhiteIQPBreakC6 {Бял IQP: d4-d5 прекъсване срещу c6}
translate g PatternBlackIQP {Черен IQP}
translate g PatternWhiteBlackIQP {Бял IQP срещу черен IQP}
translate g PatternCoupleC3D4 {Бяла c3+d4 изолирана двойка пешки}
translate g PatternHangingC5D5 {Черни висящи пешки на c5 и d5}
translate g PatternMaroczy {Център Maroczy (с пешки на c4 и e4)}
translate g PatternRookSacC3 {Rook Sacrifice на c3}
translate g PatternKc1Kg8 {O-O-O срещу O-O (Kc1 срещу Kg8)}
translate g PatternKg1Kc8 {O-O срещу O-O-O (Kg1 срещу Kc8)}
translate g PatternLightFian {Fianchettos със светъл квадрат (Офис-g2 срещу Офис-b7)}
translate g PatternDarkFian {Fianchettos с тъмен квадрат (Bishop-b2 срещу Bishop-g7)}
translate g PatternFourFian {Четири Fianchettos (Епископи на b2,g2,b7,g7)}

# Game saving:
translate g SaveExtraTagsHint {Допълнителни тагове: (примерен формат: Анотатор „Ананд, V“)}
translate g Today {Днес}
translate g ClassifyGame {Игра за класифициране}

# Setup position:
translate g EmptyBoard {Празна дъска}
translate g InitialBoard {Първоначална дъска}
translate g Chess960Position: {Позиция Chess960 (0-959):}
translate g SideToMove {Страна за движение}
translate g MoveNumber {Преместване на номер}
translate g Castling {Рокада}
translate g EnPassantFile {En Passant файл}
translate g ClearFen {Изчистете FEN}
translate g PasteFen {Залепете FEN}

translate g SaveAndContinue {Запазете и продължете}
translate g DiscardChangesAndContinue {Отхвърлете промените и продължете}
translate g GoBack {Върни се назад}

# Replace move dialog:
translate g ReplaceMove {Сменете ход}
translate g AddNewVar {Добавете нова вариация}
translate g NewMainLine {Нова главна линия}
translate g ReplaceMoveMessage {Тук вече съществува ход.

Можете да го замените, като отхвърлите всички ходове след него, или да добавите своя ход като нов вариант.

(Можете да избегнете това съобщение в бъдеще, като изключите опцията „Попитай преди замяна на ходове“ в менюто Опции: Ходове.)}

# Make database read-only dialog:
translate g ReadOnlyDialog {Ако направите тази база данни само за четене, няма да бъдат разрешени промени.
Никакви игри не могат да бъдат записвани или заменени, нито флагове за изтриване не могат да бъдат променяни.
Всякакви резултати от сортиране или ECO-класификация ще бъдат временни.

Можете лесно да направите базата данни отново годна за запис, като я затворите и отворите отново.

Наистина ли искате да направите тази база данни само за четене?}

# Clear game dialog:
translate g ClearGameDialog {Тази игра е променена.

Наистина ли искате да продължите и да отхвърлите промените, направени в него?}

# Exit dialog:
translate g ExitDialog {Наистина ли искате да излезете от Scid?}
translate g ExitUnsaved {Следните бази данни имат незапазени промени в играта. Ако излезете сега, тези промени ще бъдат загубени.}

# Import window:
translate g PasteCurrentGame {Поставете текущата игра}
translate g ImportHelp1 {Въведете или поставете игра във формат PGN в горната рамка.}
translate g ImportHelp2 {Всички грешки при импортирането на играта ще бъдат показани тук.}
translate g OverwriteExistingMoves {Презаписване на съществуващи ходове?}

# ECO Browser:
translate g ECOAllSections {всички ЕКО раздели}
translate g ECOSection {ЕКО секция}
translate g ECOSummary {Резюме за}
translate g ECOFrequency {Честота на подкодовете за}

# Opening Report:
translate g OprepReportFor {Докладвайте за}
translate g OprepTitle {Доклад за отваряне}
translate g OprepReport {Докладвай}
translate g OprepGenerated {Генерирано от}
translate g OprepStatsHist {Статистика и история}
translate g OprepStats {Статистика}
translate g OprepStatAll {Всички отчетни игри}
translate g OprepStatBoth {И двете оценени}
translate g OprepStatSince {Тъй като}
translate g OprepOldest {Най-старите игри}
translate g OprepNewest {Най-новите игри}
translate g OprepPopular {Текуща популярност}
translate g OprepFreqAll {Честота през всички години:}
translate g OprepFreq1   {През 1 година до днес:}
translate g OprepFreq5   {През 5-те години до днес:}
translate g OprepFreq10  {През 10-те години до днес:}
translate g OprepEvery {веднъж на всеки %u игри}
translate g OprepUp {до %u%s от всички години}
translate g OprepDown {спад от %u%s спрямо всички години}
translate g OprepSame {без промяна от всички години}
translate g OprepMostFrequent {Най-чести играчи}
translate g OprepMostFrequentOpponents {Най-чести противници}
translate g OprepRatingsPerf {Оценки и ефективност}
translate g OprepAvgPerf {Средни оценки и ефективност}
translate g OprepWRating {Бял рейтинг}
translate g OprepBRating {Черен рейтинг}
translate g OprepWPerf {Бяло изпълнение}
translate g OprepBPerf {Черно изпълнение}
translate g OprepHighRating {Игри с най-висок среден рейтинг}
translate g OprepTrends {Тенденции в резултатите}
translate g OprepResults {Дължини и честоти на резултатите}
translate g OprepLength {Дължина на играта}
translate g OprepFrequency {Честота}
translate g OprepWWins {Белите печелят:}
translate g OprepBWins {Черните печелят:}
translate g OprepDraws {равенства:}
translate g OprepWholeDB {цялата база данни}
translate g OprepShortest {Най-кратките победи}
translate g OprepMovesThemes {Движения и теми}
translate g OprepMoveOrders {Преместване на поръчки, достигащи позицията на отчета}
translate g OprepMoveOrdersOne \
  {Имаше само една поръчка за движение, достигаща тази позиция:}
translate g OprepMoveOrdersAll \
  {Имаше %u поръчки за преместване, достигащи тази позиция:}
translate g OprepMoveOrdersMany \
  {Имаше %u поръчки за преместване, достигащи тази позиция. Топ %u са:}
translate g OprepMovesFrom {Премества се от позицията на доклада}
translate g OprepMostFrequentEcoCodes {Най-често срещаните ECO кодове}
translate g OprepThemes {Позиционни теми}
translate g OprepThemeDescription {Честота на темите в първите %u хода на всяка игра}
translate g OprepThemeSameCastling {Рокада от същата страна}
translate g OprepThemeOppCastling {Срещу рокада}
translate g OprepThemeNoCastling {И двамата крале са отменени}
translate g OprepThemeKPawnStorm {Пешка буря от кралския край}
translate g OprepThemeQueenswap {Разменени кралици}
translate g OprepThemeWIQP {Бяла изолирана дама пешка}
translate g OprepThemeBIQP {Черна изолирана дама пешка}
translate g OprepThemeWP567 {Бяла пешка на 5/6/7 ранг}
translate g OprepThemeBP234 {Черна пешка на 2/3/4-ти ранг}
translate g OprepThemeOpenCDE {Отворете c/d/e файл}
translate g OprepTheme1BishopPair {Само едната страна има чифт офицери}
translate g OprepEndgames {Крайни игри}
translate g OprepReportGames {Докладвай игри}
translate g OprepAllGames    {Всички игри}
translate g OprepEndClass {Материал в края на всяка игра}
translate g OprepTheoryTable {Теоретична таблица}
translate g OprepTableComment {Генерирано от %u игри с най-висок рейтинг.}
translate g OprepExtraMoves {Допълнителна бележка се движи в теоретичната таблица}
translate g OprepMaxGames {Максимален брой игри в теоретичната таблица}
translate g OprepMergeMoves {Ограничение за движение за обединени игри}
translate g OprepMergeUnique {Обединете само уникални игри}
translate g OprepViewHTML {Преглед на HTML}

# Player Report:
translate g PReportTitle {Доклад на играча}
translate g PReportColorWhite {с белите фигури}
translate g PReportColorBlack {с черните фигури}
translate g PReportMoves {след %s}
translate g PReportOpenings {Отвори}
translate g PReportClipbase {Изпразнете базата клипове и копирайте съвпадащите игри в нея}

# Piece Tracker window:
translate g TrackerSelectSingle {Левият бутон на мишката избира това парче.}
translate g TrackerSelectPair {Левият бутон на мишката избира това парче; десният бутон също избира свой брат.}
translate g TrackerSelectPawn {Левият бутон на мишката избира тази пешка; десен бутон избира всичките 8 пешки.}
translate g TrackerStat {статистика}
translate g TrackerGames {% игри с преместване на квадрат}
translate g TrackerTime {% време на всеки квадрат}
translate g TrackerMoves {се движи}
translate g TrackerMovesStart {Въведете номера на хода, където трябва да започне проследяването.}
translate g TrackerMovesStop {Въведете номера на хода, където проследяването трябва да спре.}

# Game selection dialogs:
translate g SelectAllGames {Всички игри в базата данни}
translate g SelectFilterGames {Само игри във филтъра}
translate g SelectTournamentGames {Само игри в текущия турнир}
translate g SelectOlderGames {Само по-стари игри}

# Delete Twins window:
translate g TwinsNote {За да бъдат близнаци, две игри трябва да имат поне едни и същи двама играчи и критерии, които можете да зададете по-долу. Когато бъде намерена двойка близнаци, по-късата игра се изтрива. Съвет: най-добре е да проверите правописа в базата данни, преди да изтриете близнаци, тъй като това подобрява откриването на близнаци.}
translate g TwinsCriteria {Критерии: Игрите с близнаци трябва да имат...}
translate g TwinsWhich {Разгледайте кои игри}
translate g TwinsColors {Същите цветове на играчите}
translate g TwinsEvent {Същото събитие}
translate g TwinsSite {Същият сайт}
translate g TwinsRound {Същият кръг}
translate g TwinsYear {Същата година}
translate g TwinsMonth {Същия месец}
translate g TwinsDay {Същия ден}
translate g TwinsResult {Същият резултат}
translate g TwinsECO {Същият ЕКО код}
translate g TwinsMoves {Същите движения}
translate g TwinsPlayers {Сравняване на имена на играчи}
translate g TwinsPlayersExact {Точно съвпадение}
translate g TwinsPlayersPrefix {Само първите 4 букви}
translate g TwinsWhen {При изтриване на игри близнаци}
translate g TwinsSkipShort {Игнорирайте всички игри с дължина под 5 хода}
translate g TwinsUndelete {Първо отменете всички игри}
translate g TwinsSetFilter {Задайте филтър за всички изтрити игри близнаци}
translate g TwinsComments {Винаги поддържайте игри с коментари}
translate g TwinsVars {Винаги поддържайте игри с вариации}
translate g TwinsDeleteWhich {Изтриване на играта}
translate g TwinsDeleteShorter {По-кратка игра}
translate g TwinsDeleteOlder {По-малък номер на играта}
translate g TwinsDeleteNewer {По-голям номер на игра}
translate g TwinsDelete {Изтриване на игри}

# Name editor window:
translate g NameEditType {Тип име за редактиране}
translate g NameEditSelect {Игри за редактиране}
translate g NameEditReplace {Сменете}
translate g NameEditWith {с}
translate g NameEditMatches {Съвпадения: Натиснете Ctrl+1 до Ctrl+9, за да изберете}
translate g NameEditWildcard {Заместващ знак за имена: * = всякакви знаци (1* = започва с 1, *Whelan = завършва с Whelan)}

# Check games window:
translate g CheckGames {Проверете игрите}
translate g CheckGamesWhich {Проверете игрите}
translate g CheckAll {Всички игри}
translate g CheckSelectFilterGames {Само игри във филтъра}

# Classify window:
translate g Classify {Класифицирайте}
translate g ClassifyWhich {ЕКО-Класифицирайте кои игри}
translate g ClassifyAll {Всички игри (заменете старите ECO кодове)}
translate g ClassifyYear {Всички игри, играни през последната година}
translate g ClassifyMonth {Всички игри, изиграни през последния месец}
translate g ClassifyNew {Само игри без ECO код все още}
translate g ClassifyCodes {ЕКО кодове за използване}
translate g ClassifyBasic {Само основни кодове ("B12", ...)}
translate g ClassifyExtended {Scid разширения ("B12j", ...)}
translate g ClassifyResult {ECO класификацията е завършена: $резултатите са актуализирани.}

# Compaction:
translate g NameFile {Име на файла}
translate g GameFile {Файл на играта}
translate g Names {имена}
translate g Unused {Неизползван}
translate g SizeKb {Размер (kb)}
translate g CurrentState {Текущо състояние}
translate g AfterCompaction {След уплътняване}
translate g CompactNames {Компактен файл с имена}
translate g CompactGames {Компактен файл на играта}
translate g NoUnusedNames "Няма неизползвани имена, така че файлът с имена вече е напълно компактен."
translate g NoUnusedGames "Файлът на играта вече е напълно компактен."
translate g GameFileCompacted {Файлът на играта за базата данни беше компактен.}

# Sorting:
translate g SortCriteria {Критерии}
translate g AddCriteria {Добавете критерии}
translate g CommonSorts {Общи сортове}
translate g Sort {Сортиране}

# Exporting:
translate g AddToExistingFile {Добавете игри към съществуващ файл}
translate g ExportComments {Експортиране на коментари}
translate g ExportVariations {Експортни вариации}
translate g IndentComments {Отстъп на коментарите}
translate g IndentVariations {Вариации на отстъпа}
translate g ExportColumnStyle {Стил на колона (едно движение на ред)}
translate g ExportSymbolStyle {Стил на символични пояснения:}
translate g ExportStripMarks {Премахване на \nкодовете на квадрат/стрелка от коментарите}
translate g OptionsExportEol {Краища на редове:}
translate g OptionsExportEolNative {Роден}
translate g OptionsPGNExport {Експортиране на PGN}
translate g OptionsTagOrderIntro {Ред на останалите PGN тагове при писане на игра. Списъкът със седем етикета винаги се записва първи, според стандарта PGN.}
translate g OptionsTagOrderStr {Списък със седем маркера (фиксиран): събитие, сайт, дата, кръг, бяло, черно, резултат}
translate g OptionsTagOrderWhite {Бял рейтинг}
translate g OptionsTagOrderBlack {Черен рейтинг}
translate g OptionsTagOrderOthers {Други тагове}
translate g OptionsTagOrderSort {Сортирайте другите тагове по азбучен ред (в противен случай оригиналният ред)}
translate g Up {нагоре}
translate g Down {Надолу}

# Goto game/move dialogs:
translate g LoadGameNumber {Въведете номера на играта за зареждане:}
translate g GotoMoveNumber {Преместване на номер:}

# Copy games dialog:
translate g CopyAllGames {Копирайте всички игри в}
translate g CopyGames {Копиране на игри}
translate g CopyConfirm {Наистина ли искате да копирате
 [::utils::thousands $nGamesToCopy] филтрирани игри
 в базата данни "$fromName"
 към базата данни "$targetName"?}
translate g CopyErr {Не може да копира игри}
translate g CopyErrSource {изходната база данни}
translate g CopyErrTarget {целевата база данни}
translate g CopyErrNoGames {няма игри във филтъра си}
translate g CopyErrReadOnly {е само за четене}
translate g CopyErrNotOpen {не е отворено}

# Colors:
translate g LightSquares {Светли квадратчета}
translate g DarkSquares {Тъмни квадратчета}
translate g PickColorFromScreen {Изберете цвят от екрана}
translate g SaveCurrentColors {Запазване на текущите цветове}
translate g SaveCurrentColorsHint {Добавете текущите цветове на дъската към предварително зададения списък}
translate g RemoveSavedColor {Премахнете тази запазена предварително зададена цветова настройка}
translate g ColorPresetExists {Тези цветове вече са запазени като предварително зададени %d}
translate g SelectedSquares {Избрани квадратчета}
translate g SuggestedSquares {Предложени квадратчета за преместване}
translate g WhitePieces {Бели парчета}
translate g BlackPieces {Черни фигури}
translate g WhiteBorder {Бяла граница}
translate g BlackBorder {Черна граница}

# Novelty window:
translate g FindNovelty {Намерете новост}
translate g Novelty {Новост}
translate g NoveltyInterrupt {Търсенето на новост е прекъснато}
translate g NoveltyNone {Не е намерена новост за тази игра}
translate g NoveltyHelp {Scid ще намери първия ход от текущата игра, който достига позиция, която не е намерена в избраната база данни или в книгата за отваряне на ECO.}

# Sounds configuration:
translate g SoundsFolder {Папка със звукови файлове}
translate g SoundsFolderHelp {Папката трябва да съдържа файловете King.wav, a.wav, 1.wav и др}
translate g SoundsTheme {Звукова тема}
translate g SoundsThemeDefault {По подразбиране (Scid)}
translate g SoundsThemeHelp {Звуците на движение/събитие идват от избраната тема. За да добавите персонализирана тема, копирайте папка с вашите собствени звуци в директорията с теми.}
translate g SoundsAnnounceOptions {Опции за преместване на съобщения}
translate g SoundsAnnounceNew {Обявете нови ходове, докато се правят}
translate g SoundsMoveSoundOnly {Преместване само на звук (деактивиране на съобщения)}
translate g SoundsAnnounceForward {Обявявайте ходове, когато се придвижвате с един ход напред}
translate g SoundsAnnounceBack {Съобщаване при прибиране или придвижване назад с един ход}
translate g SoundsAnnotationCues {Звукови знаци за анотации (!!, !, !?, ?!, ?, ??) и коментари при движение напред}
translate g SoundsSoundDisabled {Scid не можа да намери аудио пакета Snack при стартиране;\nЗвукът е деактивиран.}

# Upgrading databases:
translate g Upgrading {Надграждане}
translate g ConfirmOpenNew {Това е база данни в стар формат (Scid 3), която не може да бъде отворена в Scid 4, но вече е създадена версия в нов формат (Scid 4).

Искате ли да отворите версията на базата данни в нов формат?}
translate g ConfirmUpgrade {Това е база данни в стар формат (Scid 3). Трябва да се създаде версия на базата данни с нов формат, преди да може да се използва в Scid 4.

Надстройката ще създаде нова версия на базата данни и след това ще премахне оригиналните файлове.

Това може да отнеме известно време, но трябва да се направи само веднъж. Можете да отмените, ако отнема много време.

Искате ли да надстроите тази база данни сега?}

# Recent files options:
translate g RecentFilesMenu {Брой скорошни файлове в менюто Файл}
translate g RecentFilesExtra {Брой скорошни файлове в допълнително подменю}

# My Player Names options:
translate g MyPlayerNamesDescription {Въведете списък с предпочитани имена на играчи по-долу, по едно име на ред. Заместващи символи (напр. „?“ за всеки отделен знак, „*“ за всяка последователност от знаци) са разрешени.
Всеки път, когато се зареди игра с играч в списъка, шахматната дъска на главния прозорец ще се завърти, ако е необходимо, за да се покаже играта от гледна точка на този играч.}

# Computer Tournament:
translate g configComp {Конфигуриране на турнира}
translate g Tournament {Турнир}
translate g Available {Наличен}
translate g Selected {Избрано}
translate g RoundRobin {Round Robin}
translate g Gauntlet {Ръкавица}
translate g CompGameNext {Следваща игра:}
translate g TimeperGame {Време за\nигра}
translate g TimeperMove {Време на ход}
translate g compStoreTime {Време за съхранение:}
translate g Clock {Часовник}
translate g compConcurrent {Едновременни игри:}
translate g compShowBoards {Показване на табла}
translate g compCarousel {Каруселна система}
translate g compSaveEval {Запазване на оценката}
translate g compCanceledGames {Отменени или изтекли игри:}
translate g Replay {Повторение}
translate g compStart {Започнете}
translate g compSave {Запазване след всяка игра}
translate g compStop {Спрете след края\nна акта. игра}
translate g compRunning {Турнирът е в ход}
translate g Restart {Рестартирайте}
translate g compFinished {Турнирът приключи}
translate g compStopped {Турнирът спря}
translate g compForceDraw {Принудително равенство}
translate g compForceResign {Принуди оставката}
translate g compAfterMove {След преместване:}
translate g compNumMoves {Брой ходове:}
translate g compScoreLess {Резултат <:}
translate g compScoreGreater {Резултат >:}
translate g compRepeatReverse {Повторете обратно}

#Coach
translate g showblunderexists {покажете, че гафът съществува}
translate g showblundervalue {покажете стойност на грешка}
translate g showscore {покажи резултат}
translate g coachgame {треньорска игра}
translate g white {бяло}
translate g black {черен}
translate g both {и двете}
translate g configurePlayEngine {Играйте срещу двигател}
translate g UseChessClock {Use chess clock}
translate g Play {Играйте}
translate g Noblunder {Без гаф}
translate g blunder {гаф}
translate g Noinfo {-- Няма информация --}
translate g moveblunderthreshold {ходът е грешка, ако загубата е по-голяма от}
translate g limitanalysis {ограничаване на времето за анализ на двигателя}
translate g seconds {секунди}
translate g Abort {Прекъсване}
translate g Resume {Резюме}
translate g OutOfOpening {Извън отваряне}
translate g NotFollowedLine {Не последвахте линията}
translate g DoYouWantContinue {Искате ли да продължите?}
translate g CoachIsWatching {Треньорът гледа}
translate g Ponder {Постоянно мислене}
translate g LimitELO {Ограничете силата на ELO}
translate g DubiousMovePlayedTakeBack {Изигран съмнителен ход, искате ли да вземете обратно?}
translate g WeakMovePlayedTakeBack {Изигран слаб ход, искаш ли да върнеш?}
translate g BadMovePlayedTakeBack {Изигран лош ход, искаш ли да вземеш обратно?}
translate g Iresign {подавам оставка}
translate g ResultSaved {Резултатът е запазен}
translate g yourmoveisnotgood {ходът ти не е добър}
translate g EndOfVar {Край на варианта}
translate g Openingtrainer {Откриващ треньор}
translate g DisplayCM {Показване на кандидат ходове}
translate g DisplayCMValue {Показване на стойността на ходовете на кандидата}
translate g DisplayOpeningStats {Показване на статистика}
translate g ShowReport {Показване на отчета}
translate g NumberOfGoodMovesPlayed {изиграни добри ходове}
translate g NumberOfDubiousMovesPlayed {изиграни съмнителни ходове}
translate g NumberOfMovesPlayedNotInRepertoire {ходове, изиграни извън репертоара}
translate g NumberOfTimesPositionEncountered {пъти срещната позиция}
translate g PlayerBestMove  {Позволете само най-добрите ходове}
translate g OpponentBestMove {Противникът играе най-добрите ходове}
translate g OnlyFlaggedLines {Само маркирани линии}
translate g resetStats {Нулиране на статистиката}
translate g Repertoiretrainingconfiguration {Конфигурация на обучение по репертоар}
translate g Loadingrepertoire {Зареждане на репертоар}
translate g Movesloaded {Ходи заредени}
translate g Repertoirenotfound {Репертоарът не е намерен}
translate g Openfirstrepertoirewithtype {Отворете първо база данни с репертоар с икона/тип, зададени от дясната страна}
translate g Movenotinrepertoire {Не се движи в репертоара}
translate g PositionsInRepertoire {Позиции в репертоара}
translate g PositionsNotPlayed {Неизиграни позиции}
translate g PositionsPlayed {Изиграни позиции}
translate g Success {Успех}
translate g DubiousMoves {Съмнителни ходове}
translate g OutOfRepertoire {OutOfRepertoire}
translate g ConfigureTactics {Конфигурирайте тактика}
translate g ResetScores {Нулиране на резултатите}
translate g LoadingBase {Зареждаща база}
translate g Tactics {Тактика}
translate g ShowSolution {Покажи решение}
translate g NextExercise {Следващото упражнение}
translate g PrevExercise {Предишно упражнение}
translate g StopTraining {Спрете да тренирате}
translate g Next {Следваща}
translate g ResettingScore {Резултатът се нулира}
translate g LoadingGame {Играта се зарежда}
translate g MateFound {Мате намерен}
translate g BestSolutionNotFound {Най-доброто решение НЕ е намерено!}
translate g MateNotFound {Партньорът не е намерен}
translate g ShorterMateExists {Съществува по-кратък приятел}
translate g ScorePlayed {Игран резултат}
translate g Expected {очаквано}
translate g ChooseTrainingBase {Изберете база за обучение}
translate g Thinking {Мислене}
translate g AnalyzeDone {Анализирайте готово}
translate g WinWonGame {Печелете спечелена игра}
translate g TacticsEngineStartFail {Тактическият двигател не можа да се стартира: %s}
translate g TacticsEngineGone {Тактическият двигател спря: %s}
translate g TacticsNoAssessment {Движокът не върна оценка за тази позиция}
translate g Lines {линии}
translate g ConfigureUCIengine {Конфигурирайте UCI двигателя}
translate g SpecificOpening {Специфичен отвор}
translate g StartNewGame {Започнете нова игра}
translate g Opening {Отваряне}
translate g StartFromCurrentPosition {Започнете от текущата позиция}
translate g ShowDigitalClock {Show digital clock}
translate g ClockFromGame {Start from the time recorded in the game}
translate g ClocksContinued {Clocks continued from the game}
translate g ClocksRestarted {Clocks restarted}
translate g FixedDepth {Фиксирана дълбочина}
translate g Nodes {Възли}
translate g Depth {Дълбочина}
translate g Time {време}
translate g SecondsPerMove {Секунди на движение}
translate g Engine {Двигател}
translate g TimeMode {Времеви режим}
translate g TimeBonus {Време + бонус}
translate g TimeMin {мин}
translate g TimeSec {сек}
translate g AllExercisesDone {Всички упражнения са направени}
translate g FindOpeningErrors {Намерете грешки при отваряне}
translate g MarkTacticalExercises {Маркирайте тактически упражнения}
translate g UseBook {Използвайте книгата}
translate g MultiPV {Множество вариации}
translate g Hash {Хеш памет}
translate g OwnBook {Използвайте книгата на двигателя}
translate g BookFile {Отваряща се книга}
translate g AddScoreToShortAnnotations {Добавете резултат към анотациите}
translate g AddScoreToAllMoves {Добавете резултат към всички ходове}
translate g Export {Експортиране}
translate g BookPartiallyLoaded {Книгата е частично заредена}
# Opening names used in tacgame.tcl
translate g Reti {Рети}
translate g English {английски}
translate g d4Nf6Miscellaneous {1.d4 Nf6 Разни}
translate g Trompowsky {Тромповски}
translate g Budapest {Будапеща}
translate g OldIndian {Стари индийски}
translate g BenkoGambit {Бенко Гамбит}
translate g ModernBenoni {Модерен Бенони}
translate g DutchDefence {Холандска отбрана}
translate g Scandinavian {скандинавски}
translate g AlekhineDefence {Защита на Алехин}
translate g Pirc {Pirc}
translate g CaroKann {Каро-Кан}
translate g CaroKannAdvance {Caro-Kann Advance}
translate g Sicilian {сицилиански}
translate g SicilianAlapin {Сицилиански Алапин}
translate g SicilianClosed {Сицилиански Затворен}
translate g SicilianRauzer {Сицилиански Раузер}
translate g SicilianDragon {Сицилиански дракон}
translate g SicilianScheveningen {Сицилиански Шевенинген}
translate g SicilianNajdorf {Сицилиански Найдорф}
translate g OpenGame {Отворете играта}
translate g Vienna {Виена}
translate g KingsGambit {Кралски гамбит}
translate g RussianGame {руска игра}
translate g ItalianTwoKnights {Италиански/Двама рицари}
translate g Spanish {испански}
translate g SpanishExchange {Испанска борса}
translate g SpanishOpen {Открито първенство на Испания}
translate g SpanishClosed {Испански Затворен}
translate g FrenchDefence {Френска отбрана}
translate g FrenchAdvance {Френски аванс}
translate g FrenchTarrasch {Френски Тараш}
translate g FrenchWinawer {френски Winawer}
translate g FrenchExchange {Френска борса}
translate g QueensPawn {Пешка на кралицата}
translate g Slav {Славян}
translate g QGA {QGA}
translate g QGD {QGD}
translate g QGDExchange {QGD обмен}
translate g SemiSlav {Полуславян}
translate g QGDwithBg5 {QGD с Bg5}
translate g QGDOrthodox {QGD православен}
translate g Grunfeld {Грюнфелд}
translate g GrunfeldExchange {Борса Грюнфелд}
translate g GrunfeldRussian {Грюнфелд руски}
translate g Catalan {каталонски}
translate g CatalanOpen {Catalan Open}
translate g CatalanClosed {Каталонски Затворено}
translate g QueensIndian {Индианецът на кралицата}
translate g NimzoIndian {Нимзо-индиец}
translate g NimzoIndianClassical {Нимзо-индийска класика}
translate g NimzoIndianRubinstein {Нимзо-индиански Рубинщайн}
translate g KingsIndian {Кралски индианец}
translate g KingsIndianSamisch {King's Indian Sämisch}
translate g KingsIndianMainLine {Кралска индийска главна линия}

# FICS
translate g ConfigureFics {Конфигурирайте FICS}
translate g FICSGuest {Влезте като гост}
translate g FICSServerPort {Сървърен порт}
translate g FICSServerAddress {IP адрес}
translate g FICSRefresh {Опресняване}
translate g FICSTimesealPort {Пристанище Timeseal}
translate g FICSSilence {Филтър на конзолата}
translate g FICSOffers {Оферти}
translate g FICSConsole {Конзола}
translate g FICSGames {игри}
translate g FICSUnobserve {Спрете да наблюдавате играта}
translate g FICSProfile {Показване на вашата история и профил}
translate g FICSRelayedGames {Щафетни игри}
translate g FICSFindOpponent {Намерете противник}
translate g FICSTakeback {Връщане}
translate g FICSTakeback2 {Връщане 2}
translate g FICSInitTime {Първоначално време (мин.)}
translate g FICSIncrement {Увеличение (сек)}
translate g FICSRatedGame {Оценена игра}
translate g FICSAutoColour {автоматичен}
translate g FICSManualConfirm {потвърдете ръчно}
translate g FICSFilterFormula {Филтрирайте с формула}
translate g FICSIssueSeek {Търсене на проблем}
translate g FICSChallenge {Предизвикателство}
translate g FICSAccept {приемаш ли}
translate g FICSDecline {упадък}
translate g FICSColour {Цвят}
translate g FICSSend {изпрати}
translate g FICSConnect {Свържете се}
translate g FICSdefaultuservars {Използвайте променливи по подразбиране}
translate g FICSObserveconfirm {Искате ли да наблюдавате играта}
translate g FICSpremove {Активиране на преместване}
translate g FICSObserve {Наблюдавайте}
translate g FICSRatedGames {Игри с оценка}
translate g FICSUnratedGames {Игри без оценка}
translate g FICSRated {Оценен}
translate g FICSUnrated {Без оценка}
translate g FICSRegisteredPlayer {Само регистриран играч}
translate g FICSFreePlayer {Само безплатен играч}
translate g FICSNetError {Мрежова грешка\nНе може да се свърже с}
translate g OptionsFICS {FICS}
translate g FICSTerminalColor {Цвят на терминала}
translate g FICSTextColor {Цвят на текста}

# Game review

# Correspondence Chess Dialogs:
translate g CCDlgCGeneraloptions {Общи опции}
translate g CCDlgLoginName  {Име за вход:}
translate g CCDlgPassword   {Парола:}
translate g CCDlgShowPassword {Покажи парола}

# Rotate the board (board context menu)
translate g IERotate  {Завъртете}

translate g Board {дъска}
translate g showGameInfo {Показване на информация за играта}
translate g autoResizeBoard {Автоматично преоразмеряване на дъската}
translate g DockTop {Преместване нагоре}
translate g DockBottom {Преместване надолу}
translate g DockLeft {Преместете се наляво}
translate g DockRight {Преместете се надясно}
translate g Undock {Откачване}
translate g Dock {Док}

# Switcher window
translate g AboutDatabase {Относно тази база данни}
translate g ChangeIcon {Изберете икона на база данни...}
translate g NewGameListWindow {Нов прозорец със списък с игри}
translate g LoadatStartup {Зареждане при стартиране}

# Gamelist window
translate g ShowHideDB {Показване/скриване на бази данни}
translate g ChangeFilter {Сменете филтъра}
translate g ChangeLayout {Зареждане/Запазване/Промяна на критерии за сортиране и оформление на колони}
translate g ShowHideStatistic {Показване/скриване на статистика}
translate g BoardFilter {Показване само на игри, които съответстват на текущата позиция на дъската}
translate g CopyGameTo {Копирайте играта в}
translate g FindBar {Намерете лентата}
translate g FindCurrentGame {Намерете текущата игра}
translate g DeleteGame {Изтриване на играта}
translate g UndeleteGame {Отмяна на изтритата игра}
translate g ResetSort {Нулиране на сортирането}
translate g LayoutExists {Оформлението „%s“ вече съществува.}
translate g ConfirmDeleteLayout {Сигурни ли сте, че искате да изтриете оформлението „%s“?}
translate g NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate g ConfirmStripGames {Премахване на анотации от %d избрани игри?}

translate g ConvertNullMove {Преобразуване на нулеви ходове в коментари}
translate g ExportNagComments {Писане на символи Lichess игнорира (по-добър ход, по-лош ход...) като коментари}
translate g SetupBoard {Табло за настройка}
translate g Rotate {Завъртете}
translate g SwitchColors {Превключете цветовете}
translate g FlipBoard {Flip Board}
translate g Board3D {3D дъска}
translate g Board3DReset {Нулиране}
translate g Board3DResetTip {Нулирайте камерата към изгледа по подразбиране}
translate g Board3DZoomIn {Увеличете}
translate g Board3DZoomOut {Намаляване}
translate g Board3DDragToRotate {Плъзнете, за да завъртите}
translate g Board3DScrollToZoom {Превъртете, за да увеличите}
translate g ImportPGN {Импортирайте PGN игра}
translate g ImportingFiles {Импортиране на PGN файлове}
translate g ImportingFrom {Импортиране от}
translate g ImportingIn {Импортиране на игри в}
translate g ChessBaseDatabases {Бази данни на ChessBase}
translate g ExportToChessBase {Експортиране към ChessBase}
translate g ChessBaseExportNote {Създава база данни на ChessBase във формат 2CBH, която се отваря в ChessBase 17 (2022) и по-нови версии.}
translate g ExportingTo {Експортиране към}
translate g Exported {Изнесени}
translate g ExportLeftOut {Изоставени, ChessBase не може да ги съхранява: %d етикети, %d допълнителни NAG, %d квадратчета или стрелки, които не са зелени, жълти или червени.}
translate g ImportExportFolderTitle {Импортиране или експортиране на бази данни}
translate g SourceFolder {Папка източник:}
translate g DestinationFolder {Целева папка:}
translate g KeepFolderStructure {Запазете структурата на папките}
translate g KeepFolderStructureHelp {Всяка подпапка на източника получава същата подпапка в местоназначението.}
translate g AllInOneFolder {Всичко в една папка}
translate g AllInOneFolderHelp {Всяка база данни отива направо в целевата папка; повтарящите се имена получават _2, _3...}
translate g ConvertFolderNote {Всеки файл .pgn, .2cbh и .cbh, включително подпапки, се превръща в нова база данни Scid (.si5). Базите данни, които вече са в дестинацията, остават недокоснати.}
translate g FolderImport {Импортиране: PGN и ChessBase файловете стават Scid бази данни}
translate g FolderExport {Експортиране: базите данни Scid стават бази данни ChessBase (2CBH)}
translate g ExportFolderNote {Всяка база данни на Scid (.si5), включително подпапки, се превръща в нова база данни на ChessBase (.2cbh). Базите данни, които вече са в дестинацията, остават недокоснати.}
translate g Convert {Преобразуване}
translate g ChooseBothFolders {Изберете съществуваща изходна папка и съществуваща целева папка.}
translate g AlreadyExistsSkipped {пропуснато, вече съществува}
translate g CannotRemoveFile {Не може да се премахне частичен файл с база данни:}
translate g ConvertFolderDone {Създадени бази данни: %d, пропуснати: %d, неуспешни: %d.}
translate g PgnAndChessBase {PGN и ChessBase файлове}
translate g ImportErrorsWarnings {Грешки/предупреждения:}
translate g NoImportErrorsWarnings {без грешки или предупреждения.}
translate g UseLastTag {Използвайте таговете от последната\nигра}
translate g Random {Случаен}
translate g BackToMainline {Върнете се към основната линия}
translate g LeaveVariant {Оставете вариант}
translate g Autoplay {Автоматично пускане}
translate g ShowHideCoords {Показване/скриване на коорд.}
translate g ShowHideEvalBar {Показване/скриване на лентата за оценка}
translate g ShowHideMaterial {Показване/скриване на материала}
translate g SelectMarker {Изберете Маркер}
translate g FullScreen {Цял екран}
translate g FilterStatistic {Филтриране на статистики}
translate g MakeCorrections {Направете корекции}
translate g Surnames {Фамилни имена}
translate g Ambiguous {Двусмислен}

#Preferences Dialog
translate g OptionsToolbar "Лента с инструменти"
translate g OptionsBoard "Шахматна дъска"
translate g OptionsAnalysis {Анализ}
translate g OptionsSearch {Търсене}
translate g OptionsSearchKeepAbove {Дръжте прозорците за търсене над главния прозорец}
translate g OptionsSearchCloseAfter {Затворете прозорец за търсене след търсене}
translate g OptionsMisc {Разни}
translate g OptionsQuickFindOwnRow {Поставете лентата за бързо намиране на отделен ред}
translate g OptionsQuickFindOwnRowDesc {Показване на лентата за търсене за бързо намиране на отделен ред под лентата с менюта вместо до Помощ в горната лента.}
translate g OptionsEvalBarRange {Диапазон на лентата за оценка}
translate g OptionsBoardSize "Размер на дъската"
translate g OptionsBoardPieces "Стил на парчета"
translate g OptionsInternationalization "Интернационализация"
translate g OptionsTablebaseDir "Изберете до 4 основни папки на таблицата:"

# Evaluation bar
translate g BestMoveArrow "Стрелка за най-добър ход"
translate g NewLocalEngine "+ нов двигател..."

# Batch Annotate
translate g BatchAnnotate {Партидно анотиране}
translate g BatchEngineSelection {Избор на двигател}
translate g BatchChessEngine {Шах двигател:}
translate g BatchNumberOfInstances {Брой инстанции:}
translate g BatchTimePerMove {Време на движение (сек):}
translate g BatchAnnotateBlunders {Коментирайте само гафове}
translate g BatchBlunderThreshold {Праг на грешка:}
translate g BatchVariationLength {Дължина на вариация (ходове):}
translate g BatchOpeningBook {Книга за отваряне}
translate g BatchUseBook {Използвайте Книга}
translate g BatchAnnotateVariations {Анотирайте вариации}
translate g BatchShortAnnotations {Кратки анотации}
translate g BatchAddScoreToShort {Добавете оценка към кратки анотации}
translate g BatchClearOld {Изчистване на стари коментари и варианти}
translate g BatchInitializingEngines {Инициализиране на двигатели...}
translate g BatchAnalyzingGames {Игрите се анализират...}
translate g BatchProgress {Напредък на партидното анотиране}
translate g BatchComplete {Анотацията на партидата е завършена!}
translate g BatchCancelled {Пакетната анотация е анулирана}
translate g BatchStart {Започнете}
translate g BatchCancel {Отказ}
translate g BatchCompleted {завършен}
translate g BatchGames {игри}
translate g BatchProcessed {обработени}
translate g BatchUnscoredPlies {полуходове без присъда: %s}
translate g TablebaseWindow {Прозорец на таблична база}
translate g TBWinMoves {--- Печеливши движения ---}
translate g TBDrawMoves {--- Движения за рисуване ---}
translate g TBLossMoves {--- Губещи ходове ---}
translate g TBUnknownMoves {--- Неизвестни ходове ---}
translate g TBNoMoves {Няма открити законни ходове.}
translate g TBTooMany {Твърде много парчета. Базата за маса Lichess поддържа до 7 части.}
translate g TBQuerying {Извършва се заявка за API на Lichess...}
translate g TBError {Грешка при стартиране на curl за заявка на Lichess.}
translate g TBQueryError {Невалиден отговор от API на табличната база.}
translate g TBNotFound {Позицията не е намерена в табличната база или грешка в API.}
translate g TBCategory {Категория на позицията:}
translate g TBTrainingHidden {(Режим на обучение; резултатите са скрити)}
translate g TBRefresh {Опресняване}
translate g TBLookupTitle {Търсене в таблична база}
translate g TBResultTitle {Lichess Резултат от таблична база за края на играта}
translate g TBPosition {Позиция:}
translate g TBBestMove {Най-добър ход: %s}
translate g TBLookupFailed {Неуспешно запитване към таблична база: %s}
translate g TBEmptyResponse {Табличната база върна празен отговор.\n\nТова обикновено означава, че заявката е била блокирана (прокси, защитна стена или антивирусна програма) или мрежовата връзка е неуспешна. Моля, опитайте отново.}
translate g TBUnexpectedResponse {Неочакван отговор от табличната база:}
translate g TBNoCategory {Не може да се прочете отговорът на табличната база (няма поле за категория):}
translate g TBWin {Тази позиция е **печеливша** за %s.}
translate g TBWinDTZ {Позицията може да бъде спечелена за %s полуходове до следващия ход на улавяне или пешка.}
translate g TBWinMate {Принуден мат в %s полуходове.}
translate g TBLoss {Тази позиция е **губеща** за %s (печеливша за %s).}
translate g TBLossDTZ {%s може да спечели в %s полуходове до следващия ход на улавяне или пешка.}
translate g TBLossMate {%s има принуден мат в %s полуходове.}
translate g TBDraw {Тази позиция е **равно** с перфектна игра.}
translate g TBCursedWin {Тази позиция е **прокълната победа** за %s.}
translate g TBCursedWinWhy {Докато технически печелите, правилото за 50 хода ще бъде достигнато преди преобразуването, освен ако опонентът не направи грешка.}
translate g TBBlessedLoss {Тази позиция е **благословена загуба** за %s.}
translate g TBBlessedLossWhy {Докато технически губи, %s може да форсира равенство по правилото за 50 хода с перфектна защита.}
translate g TBMaybeWin {Тази позиция е **вероятна победа** за %s (частичен анализ на 8 човека).}
translate g TBMaybeWinWhy {Анализът на базата от таблици е непълен за тази позиция от 8 човека, но наличните данни предполагат печеливша позиция.}
translate g TBMaybeLoss {Тази позиция е **вероятна загуба** за %s (частичен анализ на 8 човека).}
translate g TBMaybeLossWhy {Анализът на табличната база е непълен за тази позиция от 8 човека, но наличните данни предполагат губеща позиция.}
translate g TBDistanceToConversion {Разстояние до преобразуване: %s полудвижения.}
translate g TBOutsideCoverage {Тази позиция е извън покритието на табличната база.}
translate g TBSyzygyWin {Тази позиция е **печеливша** за %s, но правилото за 50 хода може да позволи равенство.}
translate g TBSyzygyWinWhy {Разстоянието на масата до следващото улавяне или движение на пешката е закръглено, така че не може да се каже дали печалбата пристига навреме.}
translate g TBSyzygyLoss {Тази позиция е **губеща** за %s, но правилото за 50 хода може да позволи равенство.}
translate g TBSyzygyLossWhy {Разстоянието на базата на таблицата до следващото улавяне или движение на пешката е закръглено, така че не може да разбере дали %s печели навреме.}

# ICCF (International Correspondence Chess Federation)
menuText g ToolsTrainICCF "Играйте на ICCF" 0 {Играйте на ICCF}
translate g ICCFTitle {Играйте на ICCF}
translate g ICCFLogin {Потребителско име}
translate g ICCFPassword {Парола}
translate g ICCFConnect {Свържете се}
translate g ICCFClose {затвори}
translate g ICCFUpdateGames {Актуализиране на игри}
translate g ICCFSendMoves {Изпращане на ходове}
translate g ICCFEvaluate {Оценете}
translate g ICCFEvaluating {Оценява се играта %s от %s...}
translate g ICCFEvaluated {Оценено: %s добавени ходове, %s пропуснати, %s неуспешни}
translate g ICCFEvaluateNoEngine {Няма двигател. Първо задайте двигател към прекия път F2 в Конфигуриране на двигатели.}
translate g ICCFYourMessage {Вашето съобщение}
translate g ICCFGameID {Игра}
translate g ICCFOpponent {противник}
translate g ICCFEvent {Събитие}
translate g ICCFLastMove {Последен ход}
translate g ICCFSent {Изпратено}
translate g ICCFYourMove {Вашият ход}
translate g ICCFOfferDraw {Теглене на оферта}
translate g ICCFResign {Подай си оставката}
translate g ICCFWaiting {Чакане}
translate g ICCFYourTurn {Твой ред}
translate g ICCFCredentialsNeeded {Моля, въведете вашето потребителско име и парола за ICCF.}
translate g ICCFUpdating {Извличане на игри от сървъра на ICCF...}
translate g ICCFGamesUpdated {Игри: %s добавени, %s ходове актуализирани, %s актуални}
translate g ICCFSendingMoves {Изпращане на ходове към сървъра на ICCF...}
translate g ICCFMovesSent {Изпратени ходове: %s успешни, %s неуспешни}
translate g ICCFNoGamesFound {Няма намерени игри.}
translate g ICCFFilterError {Грешка във филтъра.}
translate g ICCFConnectionFailed {Неуспешно свързване към ICCF сървъра. Проверете вашата мрежа.}
translate g ICCFAuthFailed {Неуспешно удостоверяване. Проверете вашето потребителско име и парола.}
translate g ICCFNeedUpdate {Моля, първо натиснете „Актуализиране на игри“, за да изтеглите текущите данни за играта от сървъра.}
translate g ICCFNoDatabase {В момента няма отворена база данни. Моля, първо отворете база данни.}
translate g ICCFMyTime {Моят часовник}
translate g ICCFOppTime {Opp часовник}
translate g ICCFDrawOffered {Предлага се равенство}
# LSS (Lechenicher SchachServer)
menuText g ToolsTrainLSS "Играйте на LSS" 0 {Играйте на Lechenicher SchachServer}
translate g LSSTitle {Играйте на LSS - Lechenicher SchachServer}
translate g LSSConfigure {Конфигурирайте LSS}
translate g LSSServer {LSS сървър}
translate g LSSLogin {Потребителско име}
translate g LSSPassword {Парола}
translate g LSSConnect {Свържете се}
translate g LSSClose {затвори}
translate g LSSUpdateGames {Актуализиране на игри}
translate g LSSSendMoves {Изпращане на ходове}
translate g LSSEvaluate {Оценете}
translate g LSSEvaluating {Оценява се играта %s от %s...}
translate g LSSEvaluated {Оценено: %s добавени ходове, %s пропуснати, %s неуспешни}
translate g LSSEvaluateNoEngine {Няма двигател. Първо задайте двигател към прекия път F2 в Конфигуриране на двигатели.}
translate g LSSGamesList {Списък с игри}
translate g LSSOpponentMessage {Съобщение на противника}
translate g LSSYourMessage {Вашето съобщение}
translate g LSSGameID {Игра}
translate g LSSOpponent {Противник}
translate g LSSTime {време}
translate g LSSWhiteElo {WElo}
translate g LSSBlackElo {БЕЛо}
translate g LSSEvent {Събитие}
translate g LSSLastMove {Последен ход}
translate g LSSSent {Изпратено}
translate g LSSYourMove {Вашият ход}
translate g LSSOfferDraw {Теглене на оферта}
translate g LSSResign {Подай си оставката}
translate g LSSWaiting {Чакане}
translate g LSSYourTurn {Твой ред}
translate g LSSCredentialsNeeded {Моля, въведете вашето LSS потребителско име и парола.}
translate g LSSUpdating {Извличане на игри от LSS сървър...}
translate g LSSGamesUpdated {Игри: %s добавени, %s ходове актуализирани, %s актуални}
translate g LSSSendingMoves {Изпращане на ходове към LSS сървър...}
translate g LSSMovesSent {Изпратени ходове: %s успешни, %s неуспешни}
translate g LSSNoGamesFound {Няма намерени игри.}
translate g LSSFilterError {Грешка във филтъра.}
translate g LSSConnectionFailed {Неуспешно свързване към LSS сървър. Проверете вашата мрежа.}
translate g LSSAuthFailed {Неуспешно удостоверяване. Проверете вашето потребителско име и парола.}
translate g LSSNeedUpdate {Моля, първо натиснете „Актуализиране на игри“, за да изтеглите текущите данни за играта от сървъра.}
translate g LSSNoDatabase {В момента няма отворена база данни. Моля, първо отворете база данни.}
translate g LSSGameNumber {LSS}
translate g LSSMyTime {Моето време}
translate g LSSOppTime {Opp Time}
translate g LSSDrawOffered {Предлага се равенство}

# RTF Export and Import
translate g RtfExportTitle {Експортиране в RTF файл}
translate g RtfExportError {Грешка при експортиране в RTF}
translate g RtfImportTitle {Импортиране на RTF файл}
translate g RtfImportError {Грешка при импортирането на RTF файл}
translate g RtfNotScidFile {Този файл не е експортиран от scidCommunity с форматиране на коментари или е повреден.}
translate g RtfImportSuccess {Играта е импортирана успешно в базата данни на клипборда.}
translate g RtfImportSuccessMulti {%d игри са импортирани успешно в базата данни на клипборда.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate g ReviewProgressTitle {Преглед на напредъка}
translate g ReviewProgressIdle {Не се провежда преглед}
translate g ReviewProgressGameOf {игра %s от %s}
translate g ReviewProgressEngineWindow {Стъкла на двигателя %s}
translate g ReviewProgressRapid {Бързо анотиране}
translate g FinishGameGameChanged {играта се промени, докато завърши играта; нищо не беше написано}
translate g FinishGameAtEnd {Играта Finish започва от края на основната линия; първо отидете до края на играта}
# CQL search:
translate g CQLQuery {Заявка CQL}
translate g CQLQueryHint {Заявка CQL, напр. cql() mate или cql(:gamenumber 1 10) K. Ctrl+Enter търси.}
translate g CQLQueryEmpty {Въведете заявка CQL преди търсенето.}
translate g CQLSearchFailed {Търсенето с CQL се провали:}
translate g CQLUnreadableGames {%d партии не можаха да бъдат прочетени}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate g NagLimitReached {This move already carries the maximum number of annotation symbols}

translate g StackTitle {Редактиране на стека}
translate g StackEdit {Редактиране на стека}
translate g StackChain {Верига}
translate g StackWholeChain {Прилага се към цялата верига}
translate g StackEvaluates {Оценява като}
translate g StackStep {стъпка}
translate g StackOperator {Оператор}
translate g StackGroup {Група}
translate g StackUngroup {Разгрупиране}
translate g StackGroupNeeds {Групирането обгръща стъпките, които стоят в същия списък; те са в различни скоби. Първо ги разгрупирайте.}
translate g StackMatchInverted {Съвпадението е обърнато}
translate g StackNegate {Отхвърляне на стека}
translate g StackApply {Приложете и стартирайте отново}
translate g StackInvert {Обърнете}
translate g StackInvertHint {допълнение на резултата по-горе}
translate g StackRemoved {%s игри премахнати}
translate g StackRemovedOne {1 игра}
translate g StackRemove {Премахнете}
translate g StackNone {Нищо не се прилага към цялата верига.}
translate g StackNothing {Нищо за повторно изпълнение.}
translate g StackFreeTip {Няма нищо за повторно изпълнение: стъпките преди съвета вече са там, в %s бази данни.}
translate g StackRerun {Изпълнява повторно %s от %s стъпки в %s бази данни.}
translate g StackReplaying {Повторно прилагане на стека}
translate g StackReplayingBase {Повторно прилагане на стека към %s}
translate g StackReapplying {Повторно прилагане на стъпка %s от %s: %s}
translate g StackEarlier {… %s по-рано}
translate g StackInvertLine {обърнете целия резултат}
translate g StackRemoveLine {след това премахнете %s игри}
translate g StackRemoveLineOne {след това премахнете 1 игра}
translate g StackHeader {Търсене в заглавката}
translate g StackPosition {Позиция}
translate g StackCQL {CQL}
translate g StackTags {Етикети}
translate g MergedRemoveFromFilter {Извадете от филтъра}

# Download Manager
translate g DmTabEngines {Двигатели}
translate g DmTabDatabases {Бази данни}
translate g DmTabStudies {Проучвания}
translate g DmTabLocal {Местен}
translate g DmTabCloud {Облак}
translate g DmTabOtherLucas {Друго (Лукас Шах)}
translate g DmTabEndgames {Крайни игри}
translate g DmTabOpenings {Отвори}
translate g DmTabMiddlegames {Мидългейм}
translate g DmTabGameCollections {Колекции от игри}
translate g DmTabTournaments {Турнирни игри}
translate g DmDetails {Подробности}
translate g DmOpenWebsite {Отворете уебсайта}
translate g DmFilter {Филтър}
translate g DmShowAvailOnly {Показване само на разположение}
translate g DmLoadLocalEngine {Зареждане на локалния двигател...}
translate g DmOpenLocalDb {Отваряне на локален файл...}
translate g DmOpenLocalPgn {Отворете локалния PGN...}
translate g DmCloudHint {Добавете услуга за оценка в облака към вашия списък с двигатели, за да анализирате позиции директно в прозореца на двигателя (F2 / F3).}
translate g DmCloudEngine {Облачен двигател}
translate g DmColName {Име}
translate g DmColVersion {Версия}
translate g DmColReleaseDate {Дата на издаване}
translate g DmColOwner {Собственик}
translate g DmColSize {Размер}
translate g DmColSource {Източник}
translate g DmColStatus {Статус}
translate g DmColLucasElo {Lucas ELO настройки}
translate g DmColProvider {URL адрес на доставчика}
translate g DmColType {Тип}
translate g DmColGames {игри}
translate g DmColPlayers {Играчи}
translate g DmColMethod {Метод}
translate g DmColTitle {Заглавие}
translate g DmColAuthor {Автор}
translate g DmStatusInstalled {Инсталиран}
translate g DmStatusAdded {Добавено}
translate g DmStatusAvailable {Наличен}
translate g DmStatusUnavailable {Недостъпен}
translate g DmInstall {Инсталирайте}
translate g DmReinstall {Преинсталирайте}
translate g DmRemove {Премахнете}
translate g DmAdd {Добавете}
translate g DmReady {Готови.}
translate g DmCancelling {Спиране...}
translate g DmSelectItemHint {Изберете елемент по-горе, за да видите подробности и да инсталирате.}
translate g DmBrowseLichess {Преглед на Lichess...}
translate g DmBrowseListudy {Преглед на Listudy...}
translate g DmDirectImport {Импортиране чрез URL / ID или Lichess потребителско име}
translate g DmStudyUrlLabel {URL/ID на изследването:}
translate g DmImportUrl {Импортиране}
translate g DmLichessUserLabel {Lichess Потребител:}
translate g DmFetchUser {Извличане}
translate g DmCloudAdded {Добавен облачен двигател „%s“.}
translate g DmCloudAddedMsg {Облачната машина „%s“ е добавена към вашия списък с машини.

Можете да го отворите от Tools > Configure Engines или директно чрез бутона "Open Engine Window".}
translate g DmEngineInstalledMsg {Машината „%s“ е инсталирана и добавена към вашия списък с машини.

Местоположение: %s}
translate g DmLocalEngineLoadedMsg {Заредихте локалния UCI двигател "%s" и го добавихте към вашия списък с двигатели.

Местоположение: %s}
translate g DmRemoveConfirm {Да се ​​премахне ли „%s“ от вашия списък с двигатели?}
translate g DmRemoveConfirmFiles {Да се ​​премахне ли „%s“ от вашия списък с двигатели?

Щракнете върху Да, за да изтриете и изтеглената папка на двигателя на диска:
%s

Щракнете върху Не, за да премахнете само предварително зададения списък на двигателя, или Отказ, за да го запазите.}
translate g DmRemoved {Премахнато е „%s“.}
translate g DmRemovedFolderLeft {Премахнато е „%s“ от вашия списък с машини, но папката му не може да бъде изтрита (двигателят все още работи ли?). Можете да го изтриете сами:
%s}
translate g DmInstallFailed {Неуспешно инсталиране на „%s“:

%s}
translate g DmStudyUrlEmpty {Въведете Lichess URL/ИД на проучване (напр. https://lichess.org/study/ZkCxh0nB) или URL адрес на проучване Listudy.}
translate g DmStudyUrlInvalid {Неразпозната връзка или ID на изследването. Поставете Lichess URL/ИД на проучване или URL адрес на проучване Listudy (https://listudy.org/en/studies/...).}
translate g DmLichessUserEmpty {Въведете Lichess потребителско име, за да изброите техните публични проучвания.}
translate g DmLichessUserNone {Не са намерени публични проучвания за Lichess потребител „%s“.}
translate g DmLichessUserFound {Заредени са %d публични изследвания от %s.}
translate g DmCancelCloseConfirm {В момента тече изтегляне. Да го спрете и да затворите Download Manager?}
}
# end of english.tcl


############################################################
#
# Bulgarian tip of the day
# Machine-translated scaffold - please review and correct.

set tips(g) {
  {
    scidCommunity има над 40 <a Index>помощни страници</a> и в повечето прозорци на scidCommunity натискането на клавиша <b>F1</b> ще създаде помощната страница за този прозорец.
  }
  {
    Някои прозорци на scidCommunity (напр. областта с информация за играта, базата данни <a Switcher> превключвател </a>) имат меню с десен бутон на мишката. Опитайте да натиснете десния бутон на мишката във всеки прозорец, за да видите дали има такъв и какви функции са налични.
  }
  {
    scidCommunity ви предлага повече от един начин за въвеждане на шахматни ходове, позволявайки ви да изберете кой ви подхожда най-добре. Можете да използвате мишката (със или без предложение за движение) или клавиатурата (със или без завършване на движение). Прочетете помощната страница <a Moves> за въвеждане на шахматни ходове </a> за подробности.
  }
  {
    Ако имате няколко бази данни, които отваряте често, добавете <a Bookmarks>отметка</a> за всяка от тях и тогава ще можете да ги отваряте по-бързо с помощта на менюто с отметки.
  }
  {
    Можете да следите големи турнири по шах в реално време, като използвате функцията <b>Open Lichess Tournament</b> в менюто <b>File</b>. scidCommunity автоматично ще наблюдава и актуализира игрите на живо вместо вас.
  }
  {
    Можете да видите всички ходове на текущата игра (с всякакви вариации и коментари), като използвате <a PGN>PGN прозореца </a>. В PGN прозореца можете да отидете на всеки ход, като щракнете върху него с левия бутон на мишката или използвайте средния или десния бутон на мишката, за да видите визуализация на тази позиция.
  }
  {
    Можете да копирате игри от една база данни в друга, като използвате плъзгане и пускане с левия бутон на мишката в прозореца <a Switcher>превключвател на база данни</a>.
  }
  {
    scidCommunity може да отваря PGN файлове, дори ако са компресирани с Gzip (със суфикс на името на файла .gz). PGN файловете се отварят само за четене, така че ако искате да редактирате PGN файл в scidCommunity, създайте нова база данни на scidCommunity и копирайте PGN файловите игри в нея с помощта на <a Switcher>превключвателя на база данни</a>.
  }
  {
    Ако имате голяма база данни, която често използвате с <a Tree>дървовидния прозорец</a>, струва си да изберете <b>Попълване на кеш файл</b> от дървовидния прозорец меню Файл. Това ще запомни дървовидни статистики за много обичайни отварящи позиции, което прави достъпа до дървото по-бърз за базата данни.
  }
  {
    Прозорецът <a Tree>дърво </a> може да ви покаже всички изиграни ходове от текущата позиция, но ако искате да видите и всички поръчки за ход, които са достигнали тази позиция, можете да ги намерите, като генерирате <a OpReport>доклад за отваряне </a>.
  }
  {
    За да импортирате бързо собствените си игри от онлайн сайтове, използвайте <b>Импортиране на моя Lichess</b> или <b>Импортиране на моя chess.com</b> от менюто <b>Файл</b>. Просто въведете вашето потребителско име и начална дата, за да изтеглите вашите игри с пълни метаданни.
  }
  {
    В прозореца <a GameList>списък с игри </a> натиснете левия или десния бутон на мишката върху заглавието на всяка колона, за да регулирате нейната ширина.
  }
  {
    С прозореца <a PInfo> информация за играча </a> (просто щракнете върху името на играча в областта с информация за играта под шахматната дъска на главния прозорец, за да го отворите), можете лесно да настроите <a Searches Filter> филтъра </a> да съдържа всички игри от определен играч с определен резултат, като щракнете върху която и да е стойност, която се показва <red> в червен текст </red>.
  }
  {
    Когато изучавате отваряне, може да бъде много полезно да направите <a Searches Board>търсене на борда</a> с опцията <b>Пиони</b> или <b>Досиета</b> на важна начална позиция, тъй като това може да разкрие други отвори, които достигат до същата структура на пешките.
  }
  {
    В областта с информация за играта (под шахматната дъска) можете да натиснете десния бутон на мишката, за да създадете меню за персонализиране. Например, можете да накарате scidCommunity да скрие следващия ход, което е полезно за тренировка, като играете през игра с отгатване на ходовете.
  }
  {
    Ако често правите много <a Maintenance>поддръжка</a> на голяма база данни, можете да извършвате няколко задачи по поддръжка наведнъж, като използвате <a Maintenance Cleaner>чистител</a>.
  }
  {
    Прозорецът <a PGN>PGN</a> включва бутони за бърз достъп за качване на текущата ви игра в <b>Lichess.org</b> или <b>Chess.com</b>. Това ви позволява незабавно да използвате техния мощен облачен двигател за анализ и функции за споделяне.
  }
  {
    Ако имате голяма база данни, в която повечето игри имат EventDate и искате игрите да бъдат подредени по дата, помислете за <a Sorting> сортиране</a> по EventDate, след това по Event вместо по Date и след това по Event, тъй като това ще помогне да запазите игрите в един и същ турнир с различни дати заедно (ако приемем, че всички имат една и съща EventDate, разбира се).
  }
  {
    Преди <a Maintenance Twins>да изтриете игри близнаци</a>, добра идея е да <a Maintenance Spellcheck>проверите правописа</a> вашата база данни, тъй като това ще позволи на scidCommunity да намери повече близнаци и да ги маркира за изтриване.
  }
  {
    <a Flags>Флаговете</a> са полезни за маркиране на игри в база данни с характеристики, които може да поискате да търсите по-късно, като структура на пешките, тактика и т.н. Можете да търсите по флагове с <a Searches Header>търсене в заглавка</a>.
  }
  {
    За да намерите най-известните игри (с опоненти с висок рейтинг), достигащи определена позиция, отворете прозореца <a Tree>tree</a> и оттам отворете списъка с най-добрите игри. Можете дори да ограничите списъка с най-добрите игри, за да показва само игри с определен резултат.
  }
  {
    Използвайте бутона <b>chessdb Engine Tree</b> в прозореца <a PGN>PGN</a>, за да направите справка с облачната база данни <b>ChessDB.cn</b>. Той съдържа милиарди предварително анализирани позиции и компютърни оценки за почти всяко отваряне.
  }
  {
    Чудесен начин да проучите отваряне с помощта на голяма база данни от игри е да включите тренировъчния режим в прозореца <a Tree>tree</a>, след това да играете срещу базата данни, за да видите кои линии се появяват често.
  }
  {
    Ако имате отворени две бази данни и искате да видите статистика <a Tree>дърво</a> на първата база данни, докато разглеждате игра от втората база данни, просто натиснете бутона <b>Заключване</b> в прозореца на дървото, за да я заключите към първата база данни и след това превключете към втората база.
  }
  {
    <a Tmt>Търсачът на турнири </a> не е полезен само за намиране на определен турнир, но може да се използва и за да видите в какви турнири се е състезавал даден играч наскоро или да прегледате най-добрите турнири, играни в определена държава.
  }
  {
    Има редица често срещани модели, дефинирани в прозореца за търсене <a Searches Material>Материал/Модел</a>, които може да намерите за полезни за отваряне или проучване на мидългейм.
  }
  {
    Когато търсите конкретна материална ситуация в прозореца за търсене <a Searches Material>Material/Pattern</a>, често е полезно да ограничите търсенето до игри, които съвпадат за поне няколко полухода, за да елиминирате игри, в които търсената ситуация се е появила само за кратко.
  }
  {
    Ако стигнете до ендшпил със 7 или по-малко фигури, щракнете върху бутона <b>Table Base</b> в прозореца <a PGN>PGN</a>, за да получите перфектен анализ от базите на ендшпила на Lichess.
  }
  {
    Ако имате важна база данни, която не искате случайно да промените, изберете <b>Само за четене...</b> от менюто <b>Файл</b>, след като я отворите, или променете нейните разрешения за файлове, за да бъдат само за четене.
  }
  {
    Ако използвате XBoard или WinBoard (или друга шахматна програма, която може да копира шахматна позиция в стандартна FEN нотация в клипборда) и искате да копирате текущата шахматна позиция в scidCommunity, най-бързият и лесен начин е да изберете <b>Копиране на позиция</b> от менюто Файл в XBoard/WinBoard, след което <b>Поставяне board</b> от менюто Редактиране в scidCommunity.
  }
  {
    При <a Searches Header>търсене в заглавка </a> имената на играч/събитие/сайт/кръг са нечувствителни към главни и малки букви и съответстват навсякъде в името. Можете вместо това да изберете да направите търсене със заместващи знаци, чувствително към главни и малки букви (където „?“ = произволен единичен знак и „*“ = нула или повече знаци), като въведете текста за търсене „в кавички“. Например, въведете "*BEL" (със символите в кавички) в полето на сайта, за да намерите всички игри, играни в Белгия, но не и в Белград.
  }
  {
    Ако искате да коригирате ход в игра, без да загубите всички изиграни ходове след него, отворете прозореца <a Import>Импортиране</a>, натиснете бутона <b>Поставяне на текущата игра</b>, редактирайте неправилния ход и след това натиснете <b>Импортиране</b>.
  }
  {
    Ако имате зареден файл с ECO класификация, можете да отидете до най-дълбоката класифицирана позиция в текущата игра с <b>Идентифицирай отваряне</b> в менюто <b>Игра</b> (пряк път: Ctrl+Shift+D).
  }
  {
    Бъдете в крак с най-новите игри от цял ​​свят, като използвате <b>Изтегляне на TWIC игри</b> в менюто <b>Инструменти</b>. Той автоматично изтегля и отваря най-новия седмичен PGN от <b> The Week In Chess </b>.
  }
  {
    Ако искате да проверите размера на файл или датата на последната му модификация, преди да го отворите, използвайте <a Finder>търсача на файлове </a>, за да го отворите.
  }
  {
    <a OpReport>докладът за отваряне </a> е чудесен за научаване на повече за конкретна позиция. Можете да видите колко добри са резултатите, дали води до чести къси равенства и общи позиционни теми.
  }
  {
    Можете да добавите най-често срещаните символи за анотации (!, !?, += и т.н.) към текущия ход или позиция с клавишни комбинации, без да е необходимо да използвате <a Comment>редактора на коментари</a> -- например, въведете "!" след това клавиша Return, за да добавите "!" символ за анотация. Вижте помощната страница <a Moves>Въвеждане на ходове в шах </a> за подробности.
  }
  {
    Ако преглеждате отвори в база данни с <a Tree>дървото</a>, можете да видите полезен преглед на това колко добри са резултатите на текущото отваряне наскоро и между играчи с висок рейтинг, като отворите прозореца Статистика (пряк път: Ctrl+I).
  }
  {
    След <a Searches>търсене</a>, можете лесно да разглеждате всички съвпадащи игри, като задържите <b>Ctrl</b> и натиснете клавиша <b>Нагоре</b> или <b>Надолу</b>, за да заредите предишната или следващата <a Searches Filter>филтър</a> игра.
  }
  {
    Windows може да бъде закачен чрез отметка на съответния запис в менюто с опции. Разделите могат да се плъзгат и пускат от един бележник в друг и да се оформят чрез щракване с десен бутон върху приспособлението за раздели.
  }
}
