# spanish.tcl:
# Spanish translations for Scid.
# Contributed by Jordi González Boada.
# Updated by Enrique Lopez.
# Updated by Benigno Hernández Bacallado.
# Updated by Pedro Reina.
# Untranslated messages are marked with a "***" comment.

proc setLanguage_S {} {

# File menu:
menuText S File "Archivo" 0
menuText S FileNew "Nuevo..." 0 {Crea una nueva base de datos Scid vacía}
menuText S FileOpen "Abrir..." 1 {Abre una base de datos Scid ya existente}
menuText S FileClose "Cerrar" 0 {Cierra la base de datos Scid activa}
menuText S FileFinder "Visor..." 0 {Abre la ventana del visor de archivos}
menuText S FileBookmarks "Partidas favoritas" 0 {Seleccionar partidas favoritas (Ctrl+B)}
menuText S FileBookmarksAdd "Añadir" 0 \
  {Señala la partida y posición actual de la base de datos}
menuText S FileBookmarksFile "Archivar" 8 \
  {Archiva un marcador para la partida y posición actual}
menuText S FileBookmarksEdit "Editar partidas favoritas..." 0 \
  {Edita los menús de las partidas favoritas}
menuText S FileBookmarksList "Mostrar partidas favoritas" 0 \
  {Muestra las carpetas de favoritas en una sola lista, sin submenús}
menuText S FileBookmarksSub "Mostrar partidas marcadas con submenús" 0 \
  {Muestra las carpetas de favoritas como submenús, no una sola lista}
menuText S FileMaint "Mantenimiento" 0 \
  {Herramientas de mantenimiento de la base de datos Scid}
menuText S FileMaintWin "Ventana de mantenimiento" 0 \
  {Abre/cierra la ventana de mantenimiento de la base de datos Scid}
menuText S FileMaintCompact "Compactar base de datos..." 0 \
  {Compacta los archivos de la base de datos, quitando partidas borradas y nombres no usados}
menuText S FileMaintClass "Clasificar partidas por ECO..." 24 \
  {Recalcula el código ECO de todas las partidas}
menuText S FileMaintSort "Ordenar base de datos..." 0 \
  {Ordena todas las partidas de la base de datos}
menuText S FileMaintDelete "Borrar partidas dobles..." 0 \
  {Encuentra partidas dobles y las coloca para ser borradas}
menuText S FileMaintTwin "Ventana de inspección de dobles" 11 \
  {Abre/actualiza la ventana de inspección de dobles}
menuText S FileMaintName "Ortografía de nombres" 0 {Herramientas de ortografía y edición de nombres}
menuText S FileMaintNameEditor "Ventana de edición de nombres" 22 \
  {Abre/cierra la ventana de edición de nombres}
menuText S FileMaintNamePlayer "Comprobación ortográfica de nombres de jugadores..." 39 \
  {Comprobación ortográfica de jugadores usando archivo de comprobación ortográfica}
menuText S FileMaintNameEvent "Comprobación ortográfica de nombres de eventos..." 39 \
  {Comprobación ortográfica de eventos usando el archivo de comprobación ortográfica}
menuText S FileMaintNameSite "Comprobación ortográfica de nombres de lugares..." 39 \
  {Comprobación ortográfica de lugares usando el archivo de comprobación ortográfica}
menuText S FileMaintNameRound "Comprobación ortográfica de rondas..." 28 \
  {Comprobación ortográfica de rondas usando el archivo de comprobación ortográfica}
menuText S FileReadOnly "Sólo lectura..." 5 \
  {Trata la actual base de datos como de sólo lectura, previniendo cambios}
menuText S FileSwitch "Cambiar de base de datos" 0 \
  {Cambia a una base de datos abierta diferente}
menuText S FileOpenLichessTournament "Abrir Torneo de Lichess" 0 {Descargar y abrir partidas de transmisión de torneos en vivo de Lichess}
menuText S FileImportLichess "Importar mis partidas de Lichess" 0 {Importar partidas de tu cuenta de Lichess}
menuText S FileImportChessCom "Importar mis partidas de Chess.com" 0 {Importar partidas de tu cuenta de Chess.com}
menuText S FileExit "Salir" 0 {Salir de Scid}
menuText S FileMaintFixBase "Arreglar base corrupta" 0 {Intenta arreglar una base corrupta}

# Edit menu:
menuText S Edit "Editar" 0
menuText S EditAdd "Añadir variación" 0 \
  {Añade una variación a este movimiento en la partida}
menuText S EditDelete "Borrar variación" 0 {Borra variación para este movimiento}
menuText S EditFirst "Convertir en primera variación" 0 \
  {Hace que una variación sea la primera en la lista}
menuText S EditMain "Variación a línea principal" 0 \
   {Promover una variación para que sea la línea principal}
menuText S EditStrip "Eliminar" 2 \
  {Elimina comentarios o variaciones de esta partida}
menuText S EditUndo "Deshacer" 0 {Deshace el último cambio en la partida}
menuText S EditRedo "Rehacer" 0 {Rehacer el último cambio de juego}
menuText S EditStripComments "Comentarios" 0 \
  {Quita todos los comentarios y variaciones de esta partida}
menuText S EditStripCommentsNotAnnos "Comentarios, no anotaciones" 0 \
  {Quita los comentarios, pero conserva las anotaciones (NAGs) de esta partida}
menuText S EditStripVars "Variaciones" 0 {Quita todas las variaciones de esta partida}
menuText S EditStripAll "Comentarios y variaciones" 0 \
  {Elimina todos los comentarios, anotaciones y variaciones de este juego.}
menuText S EditStripBegin "Movimientos desde el principio" 1 \
  {Quita los movimientos desde el principio de la partida}
menuText S EditStripEnd "Movimientos hasta el final" 0 \
  {Quita los movimientos hasta el final de la partida}
menuText S EditReset "Poner a cero la base de trabajo" 0 \
  {Pone a cero la base de trabajo (clipbase) para que esté completamente vacía}
menuText S EditCopy "Copiar esta partida a la base de trabajo" 1 \
  {Copia esta partida a la base de trabajo (clipbase)}
menuText S EditPaste "Pegar la última partida de la base de trabajo" 2 \
  {Pega en la base actual la partida activa en la base de trabajo (clipbase)}
menuText S EditPastePGN "Pegar el texto del portapapeles como partida PGN..." 10 \
  {Interpreta el texto de la base de trabajo (clipbase) como una partida en notación PGN y la pega aquí}
menuText S EditNullMove "Movimiento nulo" 0 {Insertar un movimiento nulo (omitir un movimiento)}
menuText S EditSetup "Iniciar tablero de posición..." 26 \
  {Inicia el tablero de posición con la posición de la partida}
menuText S EditCopyBoard "Copiar posición" 8 \
  {Copia el tablero actual en notación FEN al portapapeles}
menuText S EditPasteBoard "Pegar tablero inicial" 6 \
  {Coloca el tablero inicial en el portapapeles}
menuText S ConfigureScid "Preferencias..." 0 {Configurar todas las opciones para SCID}

# Game menu:
menuText S Game "Partida" 0
menuText S GameNew "Partida nueva" 0 \
  {Partida nueva, descarta cambios de la partida actual}
menuText S GameFirst "Cargar primera partida" 7 {Carga la primera partida filtrada}
menuText S GamePrev "Cargar partida anterior" 16 {Carga la anterior partida filtrada}
menuText S GameReload "Recargar partida actual" 0 \
  {Vuelve a cargar esta partida, descartando cualquier cambio hecho}
menuText S GameNext "Cargar siguiente partida" 7 {Carga la siguiente partida filtrada}
menuText S GameLast "Cargar última partida" 9 {Carga la última partida filtrada}
menuText S GameRandom "Cargar partida aleatoria" 16 {Carga aleatoriamente una partida filtrada}
menuText S GameNumber "Cargar partida número..." 3 \
  {Carga una partida poniendo su número}
menuText S GameReplace "Guardar: reemplazar partida..." 10 \
  {Guarda esta partida, reemplazando la antigua versión}
menuText S GameAdd "Guardar: añadir nueva partida..." 9 \
  {Guarda esta partida como una nueva partida en la base de datos}
menuText S GameDelete "Eliminar partida" 0 {Alternar la bandera de eliminación de la partida actual}
menuText S GameDeepest "Identificar apertura" 1 \
  {Va a la posición más avanzada de la partida según el libro ECO}
menuText S GameGotoMove "Ir al movimiento número..." 6 \
  {Ir al número de movimiento especificado en la partida actual}
menuText S GameNovelty "Encontrar novedad..." 12 \
  {Encuentra el primer movimiento de esta partida que no se ha jugado antes}
menuText S PlayTournament "Jugar Torneo..." 0 \
    {Juega un torneo de motores}

# Search Menu:
menuText S Search "Buscar" 0
menuText S SearchQuickFind "Búsqueda rápida..." 0 {Comandos de búsqueda, ventanas, bases de datos, aperturas, motores, preferencias y ayuda}
menuText S SearchReset "Poner a cero el filtro" 0 \
  {Pone a cero el filtro para que todas la partidas estén incluidas}
menuText S SearchResetAll "Restablecer filtros en todas las bases de datos abiertas" 0 {Incluir todos los juegos en el filtro de cada base de datos abierta.}
menuText S SearchNegate "Invertir filtro" 0 \
  {Invierte el filtro para sólo incluir las partidas excluidas}
menuText S SearchCurrent "Tablero actual..." 0 \
  {Busca por la posición actual del tablero}
menuText S SearchHeader "Encabezamiento..." 0 \
  {Busca por información de encabezamiento (jugador, evento, etc.)}
menuText S SearchMaterial "Material/Patrón..." 0 \
  {Busca por material o patrón del tablero}
menuText S SearchMoves "Se mueve..." 0 {Buscar una secuencia de movimientos en la línea principal.}
menuText S SearchCQL "CQL..." 0 {Buscar con una consulta de Chess Query Language}
menuText S SearchComments "Buscar comentarios..." 0 {Busca los comentarios de los juegos en el filtro actual.}
menuText S SearchUsing "Usar archivo de búsqueda..." 0 \
  {Busca usando un archivo de opciones de búsqueda}

# Windows menu:
menuText S Windows "Ventanas" 0
menuText S WindowsComment "Editor de comentarios" 0 \
  {Abre/cierra el editor de comentarios}
menuText S WindowsGList "Listado de partidas" 0 \
  {Abre/cierra la  ventana de listado de partidas}
menuText S WindowsPGN "Ventana PGN" 8 \
  {Abre/cierra la ventana de PGN (notación de partida)}
menuText S WindowsPList "Buscador de jugadores" 2 {Abre/cierra el buscador de jugadores}
menuText S WindowsTmt "Visor de torneos" 9 {Abre/cierra el visor de torneos}
menuText S WindowsSwitcher "Bases de datos" 0 \
  {Abre/cierra la ventana de bases de datos}
menuText S WindowsMaint "Ventana de mantenimiento" 11 \
  {Abre/cierra la ventana de mantenimiento}
menuText S WindowsECO "Buscador ECO" 0 {Abre/cierra la ventana del buscador ECO}
menuText S WindowsStats "Ventana de estadísticas" 12 \
  {Abre/cierra la ventana de estadísticas del filtro}
menuText S WindowsTree "Ventana de árbol de aperturas" 6 {Abre/cierra la ventana de árbol de aperturas (Book)}
menuText S WindowsBook "Ventana de libros de aperturas (Book)" 0 {Abrir/Cerrar la ventana de libros de aperturas (Book)}
menuText S WindowsCorrChess "Ventana de Correo" 0 {Abrir/Cerrar la ventra de Correo}
menuText S WindowsGraph "Gráfico de análisis" 0 {Abra la ventana de Gráfico con tiempos y evaluaciones de movimientos.}
menuText S WindowsWebInterface "Interfaz Web" 0 {Inicie la interfaz web y ábrala en su navegador web (sirve su carpeta de bases y las bases de datos utilizadas recientemente)}
menuText S WindowsWebStop "Detener interfaz web" 1 {Detener la interfaz web}
menuText S WindowsPresentationBoard "Tablero de presentación" 0 {Abrir/cerrar una ventana de solo tablero que sigue al tablero principal, para un proyector o una segunda pantalla}
menuText S WindowsPresentationFreeze "Congelar tablero de presentación" 0 {Detener/reanudar el tablero de presentación, para que se pueda navegar por el juego sin que el público lo vea.}
translate S PresentationFrozen {Frozen: el tablero de presentación no sigue}

menuText S WindowsEPD "Ventana EPD..." 0 {Abrir una ventana del editor de EPD (archivo de posición)}

# EPD window:
translate S EpdPasteAnal {Análisis de pasta}
translate S EpdSortOpcodes {Ordenar códigos de operación}
translate S EpdAddPosition {Agregar posición}
translate S EpdFindPos {Encuentra posición en el juego}
translate S EpdAnalPosition {Analizar Posiciones...}
translate S EpdStripOpcodes {Quitar códigos de operación...}
translate S EpdAnnotateTime {Segundos por posición}
translate S EpdCountBestMoves {Cuente los mejores movimientos}
translate S EpdSaveLog {Guardar resultados en un archivo}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate S EpdAnalysisTitle {Análisis DEP}
translate S EpdAnalysisRunning {Ya se está ejecutando otro análisis de la DEP.}
translate S EpdAnalysisMinTime {El tiempo de análisis debe ser de al menos 1 segundo.}
translate S EpdAnalysisStartFailed {No se pudo iniciar el motor de análisis: %s}
translate S EpdAnalysisError {Error de análisis de DEP: %s}
translate S EpdAnalysisStopped {El análisis se detuvo.}
translate S EpdAnalysisStopping {Parada...}
translate S EpdEngineNotStarted {el motor no inició la búsqueda}
translate S EpdEngineNoResult {el motor no arrojó ningún resultado}
translate S EpdSearchAlreadyRunning {ya se está realizando una búsqueda}
translate S EpdNoEngineConfigured {no hay motor configurado}
translate S EpdOnlyUci {Sólo se admiten motores UCI}
translate S EpdEngineDisconnected {el motor desconectado}
translate S EpdEngineNoAnswer {el motor no respondió}
translate S EpdDontSave {No guardar}
translate S EpdReadOnly {solo lectura}
translate S EpdAltered {alterado}
translate S EpdNoMoves {sin movimientos}
translate S positions {posiciones}
translate S EpdDeleteRow {Eliminar fila}
translate S EpdCloseWarning {Este archivo EPD ha sido modificado.\n¿Desea guardarlo?}
translate S EpdDeletePosition {Eliminar posición}
translate S EpdCopyRecord {Copiar registro}
translate S EpdPasteRecord {Pegar registro}

# Tools menu:
menuText S Tools "Herramientas" 0
menuText S ToolsConfigureEngines "Configurar motores" 10 {Administrar la configuración de los motores}
menuText S ToolsEngineWindow "Ventana del motor..." 0 {Abrir una ventana del motor de ajedrez}
menuText S ToolsCross "Tabla cruzada" 0 {Muestra la tabla cruzada para esta partida}
menuText S ToolsFilterGraph "Filtro gráfico" 7 \
  {Abre/cierra la ventana del filtro gráfico}
menuText S ToolsAbsFilterGraph "Filtro gráfico Abs." 7 {Abrir/Cerrar la ventana de filtro gráfico para valores absolutos}
menuText S ToolsOpReport "Informe de la apertura" 1 \
  {Crea un informe de la apertura para la posición actual}
menuText S ToolsOpenBaseAsTree "Abrir base como árbol" 0   {Abrir una base y usarla en la ventana de árbol (Tree)}
menuText S ToolsOpenRecentBaseAsTree "Abrir base reciente como árbol" 0   {Abre una base reciente y la usa en ventana de árbol (Tree)} 
menuText S ToolsTracker "Rastreador de piezas"  14 {Abre la ventana del rastreador de piezas}
menuText S ToolsTraining "Entrenamiento"  0 {Entrenamiento (táctica, aperturas,...)}
menuText S ToolsPlayVsEngine "Juego versus motor"  0 {Juega una partida contra un motor de ajedrez}
menuText S ToolsTrainOpenings "Entrenamiento de aperturas"  0 {Entrenamiento con un repertorio}
menuText S ToolsTrainTactics "Táctica (problemas)"  0 {Resuelve problemas de táctica}
menuText S ToolsTrainFindBestMove "Encontrar la mejor jugada"  0 {Busca el movimiento mejor}
menuText S ToolsTrainFics "Jugar en internet..."  0 {Conecta a freechess.org}
menuText S ToolsEngineTournament "Torneo de motores"  0 {Iniciar un torneo entre motores de ajedrez}
menuText S ToolsTimeAnalysis "Análisis de tiempo" 0 {Mostrar gráfico de tiempo del reloj del juego actual}
menuText S ToolsBookTuning "Sintonizar libro de aperturas" 0 {Sintoniza el libro (Book)}
menuText S ToolsCtgConvert "Convertir CTG a OBR..." 0 {Convierta un libro ChessBase CTG en un libro OpenBook Rich (.obr)}
menuText S ToolsOpeningBuilder "Constructor de apertura..." 0 {Añadir al juego abierto, desde la posición del tablero, las líneas del repertorio a estudiar}
menuText S ToolsRapidAnnotate "Anotar desde el gráfico de puntuación" 0 {Escribe las evaluaciones y anotaciones del gráfico de puntuación del motor en el juego actual (Ctrl+Shift+A)}
menuText S ToolsDownloadTWIC "Descargar juegos TWIC" 0 {Descargar los últimos juegos The Week In Chess (TWIC)}
menuText S ToolsConnectHardware "Conectar hardware" 0 {Conecta hardware externo"}

menuText S ToolsPInfo "Información del jugador" 16 \
  {Abre/actualiza la ventana de información del jugador}
menuText S ToolsPlayerReport "Informe del jugador..." 3 \
  {Crea un informe sobre un jugador}
menuText S ToolsRating "Gráfico del Elo..." 0 \
  {Gráfico de la historia del Elo de los jugadores de la actual partida}
menuText S ToolsExpCurrent "Exportar la partida actual..." 0 \
  {Escribe la partida actual en un archivo de texto}
menuText S ToolsExpCurrentPGN "Exportar la partida a un archivo PGN..." 33 \
  {Escribe la partida actual en un archivo PGN}
menuText S ToolsExpCurrentHTML "Exportar la partida a un archivo HTML..." 33 \
  {Escribe la partida actual en un archivo HTML}
menuText S ToolsExpCurrentHTMLJS "Exportar la partida a un archivo HTML y JavaScript..." 15 \
  {Escribe la partida actual a un fichero HTML y JavaScript} 
menuText S ToolsExpCurrentRTF "Exportar juego a archivo RTF..." 15 \
  {Escribe el juego actual en un archivo RTF conservando el formato de los comentarios.}
menuText S ToolsExpFilter "Exportar todas las partidas filtradas..." 1 \
  {Escribe todas las partidas filtradas en un archivo de texto}
menuText S ToolsExpFilterPGN "Exportar filtro a un archivo PGN..." 29 \
  {Escribe todas las partidas filtradas en un archivo PGN}
menuText S ToolsExpFilterHTML "Exportar filtro a un archivo HTML..." 29 \
  {Escribe todas las partidas filtradas en un archivo HTML}
menuText S ToolsExpFilterHTMLJS "Exportar filtro a un archivo HTML y JavaScript..." 17 \
  {Escribe todas las partidas filtradas a ficheros HTML y JavaScript}  
menuText S ToolsExpFilterRTF "Exportar filtro a archivo RTF..." 17 \
  {Escriba todos los juegos filtrados en un archivo RTF conservando el formato de los comentarios.}
menuText S ToolsExpFilterCB "Exportar filtro a ChessBase..." 17 \
  {Escribe todas las partidas filtradas en una nueva base de datos de ChessBase.}
menuText S ToolsImportOne "Importar una partida PGN..." 0 \
  {Importa una partida de un texto PGN}
menuText S ToolsImportFile "Importar un archivo de partidas PGN..." 2 \
  {Importa partidas de un archivo PGN}
menuText S ToolsImportExportFolder "Importar/Exportar una Carpeta de Bases de Datos..." 0 \
  {Convierta cada archivo PGN y ChessBase de una carpeta en una base de datos Scid, o cada base de datos Scid en una base de ChessBase}
menuText S DbImportLumbra "Importar Lumbra Gigabase" 7 {Importe Gigabase de Lumbra a una base de datos nueva o abierta, omitiendo los juegos que ya tiene}
menuText S DbImportAjedrezCorr "Importar Correspondencia Ajedrez" 8 {Descargue los juegos por correspondencia de Ajedrez Data en una base de datos nueva o abierta, omitiendo los juegos que ya tiene}
menuText S DbImportAjedrezOTB "Importación Ajedrez OTB" 16 {Descargue los juegos sobre el tablero de Ajedrez Data en una base de datos nueva o abierta, omitiendo los juegos que ya tiene}
menuText S DbImportMillionBase "Importar MillionBase" 7 {Descargue MillionBase 3.45 en una base de datos nueva o abierta, omitiendo los juegos que ya tiene}
menuText S ToolsDownloadManager "Administrador de descargas..." 0 {Motores de descarga, motores en la nube, bases de datos y estudios}
menuText S FileImportRTF "Importar juego RTF..." 0 \
  {Importar un juego desde un archivo RTF creado por scidCommunity}
menuText S ToolsStartEngine1 "Empezar motor 1" 0  {Empieza el motor 1}
menuText S ToolsStartEngine2 "Empezar motor 2" 0  {Empieza el motor 2}
menuText S ToolsCaptureBoard "Capturar Tablero Actual..." 0  {Guardar el tablero actual como imagen.}

# Play menu
menuText S Play "Jugar" 0
menuText S LichessPuzzles "Rompecabezas de Liches" 0 {Resuelve rompecabezas de Lichess de forma interactiva}
menuText S Woodpecker "Método del pájaro carpintero" 0 {Entrena tácticas en ciclos: la misma serie, cada vez más rápido}

# --- Correspondence Chess
menuText S CCResign "Abandonar" 0 {Abandona}
menuText S CCClaimDraw "Reclamar tablas" 0 \
  {Envia un movimiento y reclama tablas}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText S Options "Opciones" 0
menuText S OptionsBoardGraphics "Escaques..." 0 {Elige texturas para escaques}
translate S OptionsBGW {Elegir textura para escaques}
translate S OptionsBoardGraphicsText {Elegir fichero gráfico para escaques blancos y negros}
menuText S OptionsBoardNames "Nombres de jugador..." 0 {Edita lista de nombres de jugador}
menuText S OptionsExport "Exportación" 0 {Cambia las opciones de exportación de texto}
menuText S OptionsExportPGNText "Texto del archivo PGN" 0
menuText S OptionsExportHTMLText "texto del archivo HTML" 0
menuText S OptionsFonts "Fuentes" 0 {Cambia las fuentes}
menuText S OptionsFontsRegular "Habitual" 0 {Cambia la fuente habitual}
menuText S OptionsFontsMenu "Menú" 0 {Cambia la fuente del menú}
menuText S OptionsFontsSmall "Pequeña" 0 {Cambia la fuente pequeña}
menuText S OptionsFontsTiny "Tiny" 0 {Cambia la fuente diminuta}
menuText S OptionsFontsFixed "Ancho fijo" 0 {Cambia la fuente de ancho fijo}
menuText S OptionsGInfo "Información de la partida" 0 {Información de la partida}
menuText S OptionsLanguage "Idioma" 0 {Selecciona el idioma del programa}
menuText S OptionsMovesTranslatePieces "Traducir piezas" 0 \
  {Traduce la primera letra de las piezas}
menuText S OptionsMovesHighlightLastMove "Iluminar última jugada" 0 \
  {Ilumina la última jugada}
menuText S OptionsMovesHighlightLastMoveDisplay "Mostrar Escaques" 0 \
  {Muestra la última jugada iluminada}
menuText S OptionsMovesHighlightLastMoveWidth "Ancho" 0 {Espesor de la línea}
menuText S OptionsMovesHighlightLastMoveColor "Color" 0 {Color de línea}
menuText S OptionsMovesHighlightLastMoveArrow "Mostrar Flechas" 0 {Show Arrow with Highlight}
menuText S OptionsMovesHighlightLastMoveNag "Mostrar símbolos de anotación" 0
menuText S OptionsMovesHighlightLastMoveEval "Mostrar símbolos de evaluación" 0
menuText S OptionsMoves "Movimientos" 0 {Opciones de la entrada de movimientos}
menuText S OptionsGamelist "lista de juegos" 0 {Opciones de lista de juegos}
menuText S OptionsMovesAnimate "Velocidad de la animación" 1 \
  {Pone el tiempo usado para animar las jugadas}
menuText S OptionsMovesDelay "Demora del automovimiento..." 0 \
  {Pone el tiempo de demora para el modo de automovimiento}
menuText S OptionsMovesCoord "Entrada de movimientos coordinada" 0 \
  {Acepta entrada de movimientos en sistema "coordinado" ("g1f3")}
menuText S OptionsMovesSuggest "Mostrar movimientos sugeridos" 20 \
  {Activa/desactiva la sugerencia de movimientos}
menuText S OptionsShowVarPopup "Mostrar ventana de variaciones" 0 \
  {Activa/desactiva la ventana de variaciones}
menuText S OptionsRepetitionAlert "Alertas de repetición" 0 {Cómo anunciar una posición repetida}
menuText S OptionsRepetitionOff "Apagado" 0 {No anunciar repeticiones.}
menuText S OptionsRepetitionBanner "Bandera" 0 {Mostrar un banner sin bloqueo que se desvanece solo}
menuText S OptionsRepetitionDialog "Diálogo emergente" 0 {Mostrar un diálogo modal que debe descartarse}
translate S RepetitionTwice {repetición doble}
translate S RepetitionThreefold {Dibujar - Repetición de 3 pliegues}
menuText S OptionsMovesSpace "Añadir espacios detrás del número de movimiento" 0 \
  {Añade espacios detrás del número de movimiento}
menuText S OptionsMovesEngineMoveNumbers "Mover números en la ventana del motor" 0 {Mostrar números de movimiento en las líneas de la ventana del motor}
menuText S OptionsMovesLichess "Formato Lichess/ChessBase para Anotaciones" 0 {Usar formato Lichess/ChessBase para marcadores de casillas y flechas}
menuText S OptionsMovesKey "Teclado inteligente" 0 \
  {Activa/desactiva la función de autocompletado inteligente de movimientos con teclado}
menuText S OptionsMovesShowVarArrows "Mostrar flechas para las variaciones" 0 \
  {Activa/desactiva mostrar flechas para las variaciones}
menuText S OptionsMovesShowEngineVariationArrows "Mostrar Flechas para Variantes del Motor" 0 {Activar/desactivar flechas que muestran líneas de variación del motor en modo multiPV}
menuText S OptionsMovesGlossOfDanger "Brillo de peligro codificado por colores" 0 {Activar/desactivar el brillo de peligro codificado por colores}
translate S OptionsGlistWheelRows {Filas por muesca de rueda}
translate S OptionsMovesTreeDepth {Profundidad de movimiento de ventana de árbol predeterminada}
translate S OptionsMovesEnginePvLength {Longitud de visualización del PV del motor}
translate S OptionsMovesEngineHistory {Mostrar el historial de búsqueda del motor}
menuText S OptionsNumbers "Formato de números" 11 \
  {Selecciona el formato de números}
menuText S OptionsTheme "Tema" 0 {Cambia el aspecto del interfaz}
menuText S OptionsWindows "Ventanas" 0 {Opciones de ventana}
menuText S OptionsSounds "Sonidos" 2 \
  {Configura el sonido del anuncio de las jugadas}
menuText S OptionsResources "Recursos..." 0 {Elija archivos y carpetas de recursos}
menuText S OptionsWindowsDock "Ventanas en dique" 0 {Ventanas en dique}
menuText S OptionsQuickFindBar "Mostrar barra de búsqueda rápida" 5 {Mostrar u ocultar la barra de búsqueda de Búsqueda rápida en la parte superior de la ventana principal}
menuText S OptionsWindowsSaveLayout "Salvar disposición" 0 {Salva la disposición}
menuText S OptionsWindowsRestoreLayout "Restaurar disposición" 0 \
  {Restaura la disposición}
menuText S OptionsResetGeometry "Restablecer la geometría de la ventana" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText S OptionsLayoutDefault "1 (predeterminado)" 0
menuText S OptionsWindowsShowGameInfo "Mostrar información de la partida" 0 \
  {Muestrar información de la partida}
menuText S OptionsWindowsAutoLoadLayout "Auto cargar primera disposición" 0 \
  {Autocarga la primera disposición al iniciar}
menuText S OptionsECO "Cargar archivo ECO" 7 \
  {Cargar el archivo de clasificación ECO}
menuText S OptionsSpell "Cargar archivo de comprobación ortográfica" 2 \
  {Carga el archivo de comprobación ortográfica Scid}
menuText S OptionsTable "Directorio de las tablas de finales (TB)" 19 \
  {Selecciona el directorio de tablas finales; todas las TB de ese directorio serán usadas}
menuText S OptionsRecent "Archivos recientes..." 9 \
  {Cambia el número de archivos recientes mostrados en el menú Archivo}
menuText S OptionsBooksDir "Carpeta de libros de aperturas" 0 \
  {Fija la carpeta de los libros de aperturas (Books)}
menuText S OptionsTacticsBasesDir "Carpeta de bases de datos" 0 \
  {Fija la carpeta de la base de entrenamiento táctico}
menuText S OptionsPhotosDir "Directorio de fotos" 0 {Establece el directorio de bases de fotos.}
menuText S OptionsThemeDir "Archivo de tema(s):"  0 {Cargue un archivo de paquete de tema GUI}
translate S OptionsThemeOmarchy {Sigue el tema de Omarquia}
menuText S OptionsSave "Guardar opciones" 0 \
  "Guarda todas las opciones en el fichero $::optionsFile"
menuText S OptionsAutoSave "Autoguardar opciones al salir" 0 \
  {Guarda automáticamente todas las opciones cuando se sale de Scid}

# Help menu:
menuText S Help "Ayuda" 1
menuText S HelpContents "Contenidos" 0 {Show the help contents page}
menuText S HelpIndex "Índice" 0 {Muestra la página índice de la ayuda}
menuText S HelpGuide "Guía rápida" 0 {Muestra la página de la ayuda guía rápida}
menuText S HelpHints "Sugerencias" 1 {Muestra la página de la ayuda sugerencias}
menuText S HelpContact "Información de contacto" 15 \
  {Muestra la página de la ayuda de la información de contacto}
menuText S HelpTip "Sugerencia del día" 0 {Muestra una útil sugerencia para Scid}
menuText S HelpStartup "Ventana de inicio" 0 {Muestra la ventana de inicio}
menuText S HelpAbout "Acerca de scidCommunity" 10 {Información acerca de scidCommunity}
menuText S UpdateCheck "Buscar actualizaciones" 0 {Busque una nueva versión de scidCommunity}
translate S UpdateChecking "Buscando actualizaciones..."
translate S UpdateUpToDate "Está ejecutando la última versión de scidCommunity (%s)."
translate S UpdateAvailable "Hay disponible una nueva versión de scidCommunity: %s\n\nActualmente estás ejecutando %s."
translate S UpdateDownloadInstall "Descargar e instalar"
translate S UpdateViewRelease "Ver notas de la versión"
translate S UpdateNotNow "Ahora no"
translate S UpdateCheckFailed "scidCommunity no pudo buscar actualizaciones. Por favor verifique su conexión a Internet e inténtelo nuevamente."
translate S UpdateInstallConfirm "scidCommunity %s se descargará e instalará.\n\nscidCommunity se cerrará cuando finalice la descarga y luego ejecutará el instalador."
translate S UpdateDownloading "Descargando scidCommunity %s..."
translate S UpdateDownloaded "Descargado %s"
translate S UpdateDownloadFailed "Error al descargar la actualización. Inténtelo de nuevo más tarde."

# Toolbar tooltips:
menuText S RotateBoard "rotar tablero" 0 {rotar tablero}

# Game info box popup menu:
menuText S GInfoHideNext "Ocultar siguiente movimiento" 0
menuText S GInfoMaterial "Mostrar valor del material" 0
menuText S GInfoFEN "Mostrar FEN" 8
menuText S GInfoMarks "Mostrar casillas y flechas coloreadas" 29
menuText S GInfoWrap "Dividir líneas largas" 0
menuText S GInfoFullComment "Mostrar comentarios completos" 8
menuText S GInfoPhotos "Mostrar fotos" 5
menuText S GInfoTBNothing "TBs: nada" 5
menuText S GInfoTBResult  "TBs: sólo resultado" 10
menuText S GInfoTBAll "TBs: resultado y mejor movimiento" 23
menuText S GInfoDelete "(No)Borrar esta partida" 4
menuText S GInfoMark "(No)Marcar esta partida" 4
menuText S GInfoInformant "Configurar valores de información" 0

# General buttons:
translate S QuickFindShortcutHint {Ctrl+K}
translate S QuickFindCatAll {Todo}
translate S QuickFindCatCmd {Comandos}
translate S QuickFindCatWin {ventanas}
translate S QuickFindCatDb {Bases de datos}
translate S QuickFindCatChess {Juegos y ecología}
translate S QuickFindCatPlay {Juego y motores}
translate S QuickFindCatPref {Preferencias}
translate S QuickFindCatHelp {Ayuda}
translate S QuickFindSecCmd {Comandos y menús}
translate S QuickFindSecWin {Ventanas y paneles}
translate S QuickFindSecDb {Bases de datos, archivos y marcadores}
translate S QuickFindSecChess {Juegos, Jugadores y Aperturas (ECO)}
translate S QuickFindSecPlay {Motores, juego y entrenamiento}
translate S QuickFindSecPref {Preferencias}
translate S QuickFindSecHelp {Ayuda}
translate S QuickFindPrefixCmd {> Comandos}
translate S QuickFindPrefixWin {ganar: ventanas}
translate S QuickFindPrefixDb {base de datos: bases de datos}
translate S QuickFindPrefixEco {eco: Aberturas}
translate S QuickFindPrefixPlayer {jugador: jugadores}
translate S QuickFindPrefixGame {juego: juegos}
translate S QuickFindPrefixEng {spa: motores}
translate S QuickFindPrefixPref {pref: Preferencias}
translate S QuickFindPrefixHelp {? Ayuda}
translate S QuickFindViewList {Lista}
translate S QuickFindViewGrid {Red}
translate S QuickFindShowMore {Mostrar más (+%d)}
translate S QuickFindShowLess {Mostrar menos}
translate S QuickFindSuggested {sugerido}
translate S QuickFindScopedPrefixes {Prefijos con alcance}
translate S QuickFindRecentSearches {Búsquedas recientes}
translate S QuickFindClearHistory {Claro}
translate S QuickFindNoHistory {No hay búsquedas recientes}
translate S QuickFindNoResults {No hay elementos coincidentes}
translate S QuickFindCountAll {%d resultados}
translate S QuickFindCountTop {Arriba %d de %d}
translate S QuickFindEmptyHint {No se encontraron coincidencias. Pruebe con otra palabra clave o cambie de categoría.}
translate S QuickFindFooterHint {↑↓ Navegar · Ingresar Abrir · Filtro de pestañas · Esc Cerrar}
translate S QuickFindBadgeOpen {Abierto}
translate S QuickFindFocusWindow {Enfocar o mostrar}
translate S QuickFindOpenWindow {ventana abierta}
translate S QuickFindActive {Activo}
translate S QuickFindSearchGamesFmt {Buscar juegos en la base de datos actual: %s}
translate S QuickFindSearchGamesSub {Filtrar la base de datos actual y abrir la lista de juegos}
translate S QuickFindUciEngine {Motor UCI · Análisis de inicio}
translate S QuickFindReasonPlayMode {Modo de juego}
translate S QuickFindReasonNotRunning {no corriendo}
translate S QuickFindReasonClipbase {Base de clips}
translate S QuickFindReasonReadOnly {Sólo lectura}
translate S QuickFindReasonNoGame {No hay juego cargado}
translate S QuickFindReasonEmptyDb {Base de datos vacía}
translate S QuickFindReasonUnavailable {Indisponible}

translate S LichessOpenExplore {Lichess — Explorar}
translate S LichessTitle {Explorador de aperturas de Lichess}
translate S LichessApiTokenReq {Token API de Lichess (obligatorio):}
translate S LichessDatabase {Base de datos:}
translate S LichessMasters {Maestros}
translate S LichessGames {Juegos de Lichess}
translate S LichessPlayer {Jugador}
translate S LichessNumMoves {Número de movimientos:}
translate S LichessTopGames {Juegos destacados:}
translate S LichessRecentGames {Juegos recientes:}
translate S LichessSinceYear {Desde el año:}
translate S LichessUntilYear {Hasta el año:}
translate S LichessSinceMonth {Desde (AAAA-MM):}
translate S LichessUntilMonth {Hasta (AAAA-MM):}
translate S LichessTimeControls {Controles de tiempo}
translate S LichessRatingGroups {Grupos de calificación}
translate S LichessPlayerName {Nombre de usuario del jugador:}
translate S LichessPlayerColor {Color del jugador:}
translate S LichessWhite {Blanco}
translate S LichessBlack {Negro}
translate S LichessGameModes {Modos de juego}
translate S LichessRated {Clasificado}
translate S LichessCasual {Casual}
translate S LichessTokenRequired {Se requiere un token API de Lichess.\n\nA partir de marzo de 2026, Lichess requiere un token API para acceder al Explorador de apertura. Ingrese su token en el campo "Token API de Lichess" arriba.\n\nPuede crear un token en: https://lichess.org/account/oauth/token}
translate S LichessPlayerRequired {Ingrese un nombre de usuario de Lichess para la base de datos del jugador.}
translate S LichessQuerying {Consultando el Explorador de aperturas de Lichess...}
translate S LichessFailedQuery {No se pudo consultar el Explorador de aperturas de Lichess:\n%s}
translate S LichessPositionNotFound {Posición no encontrada en la base de datos %s.\n\nLa API devolvió:\n%s}
translate S LichessResultsTitle {Explorador de aperturas de Lichess - Base de datos %s}
translate S LichessSummaryInfo {Total: %s juegos |  Las blancas ganan: %s (%s%%) |  Sorteos: %s (%s%%) |  Las negras ganan: %s (%s%%)}
translate S LichessNoGamesFound {No se encontraron juegos para esta posición.}
translate S LichessMoves {Movimientos:}
translate S LichessColMove {Movimiento}
translate S LichessColWhite {Blanco}
translate S LichessColDraws {Sorteos}
translate S LichessColBlack {Negro}
translate S LichessColTotal {Total}
translate S LichessColWinPct {Porcentaje de victorias (%)}
translate S LichessColAvgRating {Calificación promedio}
translate S LichessColECO {ECO}
translate S LichessColOpening {Apertura}
translate S LichessTopGamesTitle {Juegos principales:}
translate S LichessRecentGamesTitle {Juegos recientes:}
translate S LichessColWinner {Ganador}
translate S LichessColWhiteRating {Clasificación W.}
translate S LichessColBlackRating {B. Calificación}
translate S LichessColDate {Fecha}
translate S LichessLoadGameConfirm {¿Cargar el juego %s vs %s (ID: %s) en la base de clips?}
translate S LichessLoadGameTitle {Cargar juego}
translate S LichessFetchGameFailed {No se pudo recuperar el juego %s:\n%s}
translate S LichessGameNotFound {Juego %s no encontrado en Lichess.}
translate S LichessImportFailed {No se pudo importar el juego:\n%s}
translate S LichessGameLoaded {El juego se cargó correctamente en Clipbase.}

# Lichess Puzzles
translate S LichessPuzzlesTitle {Rompecabezas de Liches}
translate S LichessPuzzlesDailyTitle {Rompecabezas diario}
translate S LichessPuzzlesQuerying {Consultando rompecabezas de Lichess...}
translate S LichessPuzzlesFailed {No se pudieron consultar los rompecabezas de Lichess:\n%s}
translate S LichessPuzzlesParseError {No se pudieron analizar los datos del rompecabezas}
translate S LichessPuzzlesLoadError {No se pudo cargar la posición del rompecabezas}
translate S LichessPuzzlesSolve {¡Tu turno! Encuentra el mejor movimiento.}
translate S LichessPuzzlesCorrect {¡Buen movimiento!}
translate S LichessPuzzlesWrong {Ese no es el movimiento; prueba con otra cosa.}
translate S LichessPuzzlesBestMove {¡Mejor movimiento!  Sigue adelante...}
translate S LichessPuzzlesSolved {¡Rompecabezas resuelto! ¡Felicidades!}
translate S LichessPuzzlesPlaying {Resolviendo rompecabezas...}
translate S LichessPuzzlesStop {Detener}
translate S LichessPuzzlesNew {Nuevo rompecabezas}
translate S LichessPuzzlesHint {Obtenga una pista}
translate S LichessPuzzlesViewSolution {Ver solución}
translate S LichessPuzzlesHintMsg {Mira la pieza de %s.}
translate S LichessPuzzlesSolutionMsg {Solución:\n%s}
translate S LichessPuzzlesDifficulty {Dificultad:}
translate S LichessPuzzlesDiffEasiest {El más fácil}
translate S LichessPuzzlesDiffEasier {Más fácil}
translate S LichessPuzzlesDiffNormal {Normal}
translate S LichessPuzzlesDiffHarder {Más difícil}
translate S LichessPuzzlesDiffHardest {El más difícil}
translate S LichessPuzzlesColor {Juega como:}
translate S LichessPuzzlesNextColor {Siguiente color del rompecabezas:}
translate S LichessPuzzlesSideToMove {Lado para moverse}
translate S LichessPuzzlesSolvedTitle {¡Rompecabezas resuelto!}
translate S LichessPuzzlesTheme {Tema:}
translate S LichessPuzzlesMix {Mezcla saludable}
translate S LichessPuzzlesId {ID de rompecabezas}
translate S LichessPuzzlesPlays {juega}
translate S LichessPuzzlesThemes {Temas}
translate S LichessPuzzlesPerf {Tipo}
translate S LichessPuzzlesClock {Reloj}
translate S LichessPuzzlesRated {Clasificado}
translate S LichessPuzzlesGame {Juego}
translate S LichessPuzzlesNoNew {No se encontraron nuevos rompecabezas para esta configuración.\n\nIntenta cambiar el tema, la dificultad o el color del rompecabezas.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate S ObuilderTitle {Constructor de aperturas}
translate S ObuilderIntro {Añade al juego abierto, desde la posición del tablero, las líneas imprescindibles a estudiar. Una base de datos de juegos proporciona los movimientos: los tuyos son los que eligen los jugadores fuertes, los del oponente los que probablemente te encontrarás. Las evaluaciones del motor de la nube Lichess las verifican y juzgan dónde termina cada línea. Los movimientos que ya están en el juego permanecen.}
translate S ObuilderRepertoire {Repertorio}
translate S ObuilderLevel {Cobertura}
translate S ObuilderLevelTip {Cuántas de las respuestas del oponente cubre el archivo. No elige tus movimientos: el Elo promedio y el estilo de tus oponentes sí lo hacen. Preparación rápida: algunas líneas para repasar antes de un partido. Club: las respuestas se encontraron con mayor frecuencia. Torneo: un archivo para estudiar y jugar. Enciclopédico: las raras respuestas también. Cada opción completa los campos avanzados.}
translate S ObuilderLevelDesc_quick {Sólo las respuestas principales, para repasar antes de un juego: hasta %s líneas, %s se mueve profundamente}
translate S ObuilderLevelDesc_club {Las respuestas que encontrarás con más frecuencia: hasta %s líneas, %s profundiza}
translate S ObuilderLevelDesc_tournament {También las respuestas menos comunes, para que pocos oponentes puedan sorprenderte: hasta %s líneas, %s se mueve profundo}
translate S ObuilderLevelDesc_encyclopedic {Casi todo lo que se reproduce, respuestas raras también: hasta %s líneas, %s se mueve profundamente}
translate S ObuilderLevel_quick {preparación rápida}
translate S ObuilderLevel_club {Club}
translate S ObuilderLevel_tournament {Torneo}
translate S ObuilderLevel_encyclopedic {Enciclopédico}
translate S ObuilderCustom {Costumbre}
translate S ObuilderOppElo {Elo promedio de tus oponentes}
translate S ObuilderOppEloHelp {¿También conocerás a jugadores más fuertes? Sube la Cobertura, no el Elo.}
translate S ObuilderOppEloTip {La calificación promedio de los oponentes que esperas: para un evento, la de ese evento; de lo contrario el de los oponentes de su último año. Decide ambas partes. Sus respuestas pesan sobre los juegos recientes de oponentes a 200 puntos de distancia; cuantos menos sean, más cuenta toda la base de datos. Tus movimientos son los elegidos por jugadores de al menos este rating (de 2400 en adelante: de al menos 2400, por encima de eso las partidas son muy pocas). El archivo también resiste contra oponentes más fuertes: lo abandonan con menos frecuencia que los promedio. 0 = cada oponente.}
translate S ObuilderStyle {Estilo de tus movimientos}
translate S ObuilderStyle_main {Líneas principales}
translate S ObuilderStyleDesc_main {Los movimientos que más practican los jugadores fuertes}
translate S ObuilderStyleTip_main {En cada uno de tus movimientos, el que se juega con más frecuencia en los juegos donde tu lado tiene al menos el Elo de tus oponentes (Avanzado: Elo mínimo para mis movimientos).}
translate S ObuilderStyle_trending {Tendencia}
translate S ObuilderStyleDesc_trending {Qué eligen más los jugadores fuertes en los últimos años}
translate S ObuilderStyleTip_trending {El movimiento con mayor participación entre los juegos de jugadores fuertes de los últimos años (Avanzado: Años recientes).}
translate S ObuilderStyle_sidelines {Banquillo}
translate S ObuilderStyleDesc_sidelines {Movimientos menos jugados pero sólidos: sorprenden al oponente}
translate S ObuilderStyleTip_sidelines {Un movimiento con 2-15 % de los juegos que es al menos tan bueno como el movimiento principal: según la evaluación de la nube (dentro del 0,3 del mejor) cuando hay uno, sino un verde o ! / !? movimiento del libro, de lo contrario una puntuación corregida por el número de juegos y un rendimiento tan alto.}
translate S ObuilderStyle_sharp {Afilado}
translate S ObuilderStyleDesc_sharp {Posiciones complejas y resultados decisivos}
translate S ObuilderStyleTip_sharp {Pocos empates y una puntuación de al menos el 45 %; los reyes enrocados en alas opuestas cuentan a su favor.}
translate S ObuilderStyle_gambits {Gambitos}
translate S ObuilderStyleDesc_gambits {Material entregado para la iniciativa y el desarrollo.}
translate S ObuilderStyleTip_gambits {En la continuación más jugada, tu bando tiene al menos un peón menos en unas pocas medias jugadas; Aún así debe alcanzar al menos un 42 % y, según la evaluación de la nube, no debe ser inferior a aproximadamente -0,7.}
translate S ObuilderStyle_solid {Sólido}
translate S ObuilderStyleDesc_solid {Posiciones tranquilas, intercambios y poco riesgo.}
translate S ObuilderStyleTip_solid {Muchos empates, una puntuación de al menos el 48 % y piezas intercambiadas en unos pocos medios movimientos.}
translate S ObuilderStyleFallback {En las posiciones %s el estilo no encontró movimiento: allí se utilizaron líneas principales.}
translate S ObuilderSources {Fuentes}
translate S ObuilderDatabase {Base de datos de referencia}
translate S ObuilderDatabaseTip {Los juegos de donde provienen las estadísticas. Primero se elige la base de datos de una ventana de árbol abierta.}
translate S ObuilderDatabaseHelp {Esencial: cada movimiento y porcentaje proviene de sus juegos. Cuanto más grande y más reciente, mejor.}
translate S ObuilderBook {Libro}
translate S ObuilderBookTip {Un libro OpenBook Rich (.obr) juzga los movimientos: rojo y ? / ?! los que nunca se eligen, verdes y ! / !? unos cuentan como sonido para Sidelines. Cualquier libro, Polyglot (.bin) también, proporciona el último movimiento de una línea donde la base de datos no tiene juegos.}
translate S ObuilderNoBook {ningún libro}
translate S ObuilderOtherBook {Otro...}
translate S ObuilderNoBookHint {Los juegos y la evaluación de la nube deciden solos. Lo mejor es un libro .ctg de ChessBase, que marca buenas y malas jugadas (Herramientas: Convertir CTG a OBR); sin uno, Elo2400.bin viene con el programa.}
translate S ObuilderObrHint {Los movimientos que califica como malos nunca son elegidos, aquellos que califica como buenos cuentan como buenas líneas laterales.}
translate S ObuilderBinHint {Termina una línea donde la base de datos no tiene juegos: Elo2400.bin con lo que eligieron los jugadores mayores de 2400. Lo mejor es un libro .ctg de ChessBase, que también marca buenas y malas jugadas: Herramientas: Convertir CTG a OBR.}
translate S ObuilderBookMove {libro}
translate S ObuilderCloudEval {Lichess evaluación de la nube}
translate S ObuilderCloudEvalHelp {La opinión de un motor sobre líneas laterales, gambitos y el final de cada línea. Las posiciones (FEN) se envían a lichess.org.}
translate S ObuilderCloudEvalTip {Gratis y sin cuenta. Se utiliza para la calidad de las líneas laterales y los gambitos, un símbolo de evaluación al final de cada línea y su último movimiento cuando la base de datos no tiene juegos. A menudo faltan posiciones profundas; sin una red, el archivo se construye de todos modos.}
translate S ObuilderEvalDown {Lichess no respondió: el archivo se creó sin la evaluación de la nube.}
translate S ObuilderEvalMove {evaluación de la nube}
translate S ObuilderReplyStats {Escribe con qué frecuencia se reproduce cada respuesta.}
translate S ObuilderReplyStatsHelp {Sólo cuando el oponente tiene más de una respuesta, por ejemplo: 3.Ac4 {Cf6 52%, Ac5 43% (52919 partidas)}}
translate S ObuilderReplyStatsTip {Un comentario antes de las respuestas le indica de un vistazo con qué frecuencia se reproduce cada una. Los números son los de toda la base de datos el día de la construcción, como en la ventana Árbol; el orden es el de las líneas, primero las respuestas más probables de tus oponentes hoy (ver su Elo): una que ha superado una respuesta jugada más en el pasado dice "recientemente por delante". Desactívelo para obtener una notación más limpia, por ejemplo, si el archivo entrará en una máscara.}
translate S ObuilderAdvanced {Avanzado}
translate S ObuilderOpt_pCutoff {Umbral de probabilidad}
translate S ObuilderOptHelp_pCutoff {La respuesta de un oponente se incluye sólo si al menos esta parte de las partidas desde la posición inicial la alcanza. Inferior = archivo más grande.}
translate S ObuilderOptTip_pCutoff {La parte sólo cuenta las elecciones del oponente: tus propios movimientos no la reducen. El valor de la preparación rápida ofrece algunas líneas breves, el torneo es el archivo de un jugador de torneo.}
translate S ObuilderOpt_minGames {Juegos minimos}
translate S ObuilderOptHelp_minGames {Una respuesta jugada en menos partidos no entra: demasiado pocos para distinguir un hábito del azar.}
translate S ObuilderOptTip_minGames {Contado en toda la base de datos de referencia. La respuesta más jugada es la excepción: la línea continúa hasta los juegos mínimos para tus movimientos.}
translate S ObuilderOpt_minGamesMine {Juegos mínimos para tus movimientos.}
translate S ObuilderOptHelp_minGamesMine {Uno de tus movimientos es candidato sólo si los jugadores fuertes lo han realizado al menos tantas veces. Con menos juegos se detiene una línea.}
translate S ObuilderOptTip_minGamesMine {Si no se logra ningún movimiento entre las partidas de los jugadores fuertes, se utilizan todas las partidas de la base de datos.}
translate S ObuilderOpt_maxPly {Profundidad máxima}
translate S ObuilderOptHelp_maxPly {Medios movimientos más allá de la posición inicial.}
translate S ObuilderOptTip_maxPly {Una línea que se detiene en tu turno aún obtiene tu movimiento al final.}
translate S ObuilderOpt_maxLines {Líneas máximas}
translate S ObuilderOptHelp_maxLines {Un límite en el número de líneas: se mantienen las más probables.}
translate S ObuilderOptTip_maxLines {Las líneas crecen primero desde la posición más probable, por lo que la tapa corta las más raras dondequiera que estén.}
translate S ObuilderOpt_maxReplies {Respuestas por posición}
translate S ObuilderOptHelp_maxReplies {Cuántos oponentes responden como máximo para cada posición.}
translate S ObuilderOptTip_maxReplies {Las respuestas más reproducidas vienen primero.}
translate S ObuilderOpt_myAlternatives {Tus alternativas}
translate S ObuilderOptHelp_myAlternatives {Segundas opciones para tu bando, junto a tu movimiento principal.}
translate S ObuilderOptTip_myAlternatives {0 = un solo movimiento. Una alternativa comienza con su probabilidad multiplicada por el peso siguiente, por lo que sus líneas son más cortas.}
translate S ObuilderOpt_altFactor {Peso de las alternativas}
translate S ObuilderOptHelp_altFactor {Entre 0 y 1: cuanto más bajas, más cortas serán las líneas de tus segundas opciones.}
translate S ObuilderOptTip_altFactor {La probabilidad de una alternativa es la probabilidad de la posición multiplicada por este peso.}
translate S ObuilderOpt_theoryElo {Elo mínimo para mis movimientos.}
translate S ObuilderOptHelp_theoryElo {Tus movimientos se eligen entre las partidas de jugadores con una calificación mínima de este nivel. 0 = Elo de tus oponentes.}
translate S ObuilderOptTip_theoryElo {Con 0 sigue el Elo promedio de tus oponentes, hasta 2400. Escribe un número para aprender de jugadores más fuertes que los que conoces.}
translate S ObuilderOpt_trendYears {años recientes}
translate S ObuilderOptHelp_trendYears {Cuántos años recientes cuentan como actuales, por las respuestas del oponente y por el estilo Trending.}
translate S ObuilderOptTip_trendYears {Contado hacia atrás desde el año en curso. Las modas cambian: una respuesta común hace veinte años difícilmente pueda encontrarse hoy.}
translate S ObuilderOpt_modelGames {Juegos modelo}
translate S ObuilderOptHelp_modelGames {Termina cada línea con un juego del que aprender, ganado por tu lado (un empate donde ninguna victoria vale mucho).}
translate S ObuilderOptTip_modelGames {Se prefieren jugadores fuertes, sobre todo de tu lado y contra un rival no mucho más débil, y de los últimos años. Nunca se muestra un juego perdido.}
translate S ObuilderOpt_extendMain {Continuar líneas}
translate S ObuilderOptHelp_extendMain {Por debajo del umbral, en lugar de detenerse, continúa una línea con la respuesta más reproducida.}
translate S ObuilderOpt_extendFloor {¿Hasta dónde continúan las líneas?}
translate S ObuilderOptHelp_extendFloor {Una línea continúa por debajo del umbral mientras su probabilidad sea al menos esta parte del umbral.}
translate S ObuilderOptTip_extendFloor {Las líneas raras comienzan más cerca y terminan antes que las principales. Superior = líneas más cortas; 0 = hasta la profundidad máxima.}
translate S ObuilderOptTip_extendMain {El umbral decide entonces dónde se bifurca el archivo; Las líneas continúan por un tiempo, cuanto más probables son.}
translate S ObuilderCriticals {Agregue respuestas raras pero peligrosas}
translate S ObuilderCriticalsHelp {Trampas, movimientos que tu respuesta natural no maneja, errores que castigar: una línea corta, marcada como "Difícil" o "Error".}
translate S ObuilderCriticalsTip {Una trampa (quien la juega obtiene una puntuación superior a su calificación), una respuesta en la que su respuesta natural falla, una respuesta con solo una buena respuesta o un error que vale la pena castigar (una victoria rápida, no obvia, o una posición aguda). Los dos últimos necesitan la evaluación de la nube.}
translate S ObuilderCritTrap {Difícil: sus jugadores obtienen %s Elo por encima de su calificación}
translate S ObuilderCritNatural {Difícil: el %s natural puntúa %s%%, %s %s%%}
translate S ObuilderCritOnly {Complicado: sólo se mantiene %s}
translate S ObuilderCritError {Error: castigarlo (%s)}
translate S ObuilderRareLevel {Raro en tu nivel: %s%% de juegos recientes en %s-%s, %s%% de todos los juegos}
translate S ObuilderRareNow {Ahora raro: %s%% de juegos recientes, %s%% de todos los juegos}
translate S ObuilderStyled {Estilo: %s}
translate S ObuilderRefMain {Líneas principales: %s%%, %s juegos}
translate S ObuilderRefBest {Lo mejor del motor: %s, %s antes del siguiente movimiento en profundidad %s}
translate S ObuilderRefOtb {Mejor en el tablero: anota %s%% más de lo que predicen las calificaciones de los jugadores, en comparación con los otros movimientos (%s juegos)}
translate S ObuilderBuild {Construir}
translate S ObuilderSearching {Buscando en la base de datos...}
translate S ObuilderProgress {Posiciones: %s, líneas: %s}
translate S ObuilderCancelled {Cancelado: no se agregó nada al juego.}
translate S ObuilderMoved {El tablero cambió durante la construcción: no se agregó nada al juego.}
translate S ObuilderSummary {Ahora en el juego: %s líneas, %s movimientos, %s medios movimientos profundos}
translate S ObuilderFromStart {Desde la posición inicial}
translate S ObuilderGames {%s juegos}
translate S ObuilderAhead {recientemente por delante de %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate S WoodpeckerTitle {Método del pájaro carpintero}
translate S WoodpeckerColName {Colocar}
translate S WoodpeckerColExercises {Ceremonias}
translate S WoodpeckerColCycle {Ciclo}
translate S WoodpeckerColProgress {este ciclo}
translate S WoodpeckerColLast {Última sesión}
translate S WoodpeckerColDays {Días}
translate S WoodpeckerColTime {tiempo de resolución}
translate S WoodpeckerColResults {resuelto/fallido}
translate S WoodpeckerColPct {Puntaje}
translate S WoodpeckerColDate {Fecha}
translate S WoodpeckerColDuration {Duración}
translate S WoodpeckerColPoints {Agujas}
translate S WoodpeckerNew {Nuevo conjunto...}
translate S WoodpeckerOpenDatabase {Abrir base de datos de rompecabezas}
translate S WoodpeckerTrain {Tren}
translate S WoodpeckerEvaluate {Evaluar...}
translate S WoodpeckerStats {Estadística}
translate S WoodpeckerDelete {Borrar}
translate S WoodpeckerContinue {Continuar (Entrar)}
translate S WoodpeckerSessionOptions {Sesión}
translate S WoodpeckerAutoPause {Pausa después de cada ejercicio.}
translate S WoodpeckerNoIdlePause {No pausar cuando esté inactivo (el reloj sigue funcionando)}
translate S WoodpeckerPausedAfter {En pausa después del ejercicio. Avance por la solución y luego presione Continuar (Entrar).}
translate S WoodpeckerPause {Pausa}
translate S WoodpeckerResume {Reanudar}
translate S WoodpeckerEnd {Finalizar sesión}
translate S WoodpeckerNoSets {Aún no hay conjunto: presione Nuevo conjunto para comenzar con los acertijos incluidos con Scid, para descargar más de Lichess o para usar un libro PGN.}
translate S WoodpeckerUnrated {%d de %d ejercicios no tienen ! / !! marks: evaluate the set to earn those bonuses (earlier sessions are rescored too).}
translate S WoodpeckerCycleOver {El ciclo %d está completo. Descansa hasta %s, luego comienza el siguiente ciclo, con la mitad de los días.}
translate S WoodpeckerCycleLine {Ciclo %d: %d/%d realizado, %d días previstos, fecha límite %s.}
translate S WoodpeckerQuotaLine {Hoy: %d de %d ejercicios.}
translate S WoodpeckerQuotaRaised {Estás un poco atrasado: el objetivo de hoy es %d en lugar de %d.}
translate S WoodpeckerDeadlineMoved {Después del receso el plazo se movió por %d días, a %s; el objetivo diario es %d.}
translate S WoodpeckerOverStretch {El ciclo ha alcanzado el doble de su duración prevista: el plazo se mantiene en %s y el objetivo diario en %d.}
translate S WoodpeckerDeleteAsk {¿Eliminar el conjunto "%s" con su base de datos y estadísticas?}
translate S WoodpeckerNewTitle {Nuevo conjunto de pájaro carpintero}
translate S WoodpeckerName {Nombre}
translate S WoodpeckerFromLichess {Rompecabezas de Lichess}
translate S WoodpeckerFromPuzzles {Rompecabezas incluidos con Scid (rompecabezas Lichess calificados)}
translate S WoodpeckerAdvanced {Avanzado}
translate S WoodpeckerUseLichess {Obtenga rompecabezas de Lichess en lugar de los conjuntos incluidos}
translate S WoodpeckerPicking {Eligiendo los rompecabezas...}
translate S WoodpeckerShortAsk {Solo %d de los %d rompecabezas solicitados quedan a tu nivel entre los incluidos con Scid.

¿Descargar el otro %d de Lichess?

No: el set se crea con los puzzles encontrados.}
translate S WoodpeckerNoPuzzles {No queda ningún rompecabezas para este nivel, tema y lado.}
translate S WoodpeckerCount {Ceremonias}
translate S WoodpeckerDifficulty {Dificultad}
translate S WoodpeckerTheme {Tema}
translate S WoodpeckerThemeMix {Mixto (recomendado)}
translate S WoodpeckerColor {Lado}
translate S WoodpeckerColor_both {Ambos}
translate S WoodpeckerColor_white {Blanco}
translate S WoodpeckerColor_black {Negro}
translate S WoodpeckerToken {Lichess token}
translate S WoodpeckerFromFile {Base de datos PGN o Scid (por ejemplo, un libro)}
translate S WoodpeckerFileHelp {Cada juego que parte de una posición de preparación se convierte en un ejercicio: su línea principal es la solución, las variaciones se ignoran. ¡El autor! y !! se mantienen.}
translate S WoodpeckerDays1 {Primer ciclo (días)}
translate S WoodpeckerRestDays {Descanso entre ciclos (días)}
translate S WoodpeckerDaysHelp {Cada ciclo posterior tiene la mitad de días que el anterior: el objetivo es reducir a la mitad el tiempo de resolución en cada ciclo.}
translate S WoodpeckerLoad {Aproximadamente %d ejercicios al día durante %d días.}
translate S WoodpeckerLoadOneDay {Todos los ejercicios %d en un día.}
translate S WoodpeckerLoadLeft {Aproximadamente %d ejercicios al día durante los %d días restantes.}
translate S WoodpeckerCircle {Círculo interior...}
translate S WoodpeckerCircleTitle {círculo interior}
translate S WoodpeckerCircleIntro {¿No tienes tiempo suficiente para todo el set? Conserva sólo sus primeros ejercicios: se convierten en tu ciclo, para repetir tantas veces como quieras, con los días de descanso y estadísticas habituales. No se borra nada: los demás ejercicios esperan hasta que decidas qué hacer con ellos.}
translate S WoodpeckerCircleSize {Ejercicios en el círculo.}
translate S WoodpeckerCircleOf {de %d}
translate S WoodpeckerCircleDaysLeft {Días restantes en el ciclo %d}
translate S WoodpeckerCircleDaysNext {Días por ciclo %d}
translate S WoodpeckerCircleRest {Los otros %d ejercicios:}
translate S WoodpeckerCircleKeep {Manténgalos encerrados en este conjunto}
translate S WoodpeckerCircleMove {Muévelos a un nuevo conjunto ahora}
translate S WoodpeckerCircleGive {Devuélvelos a los rompecabezas incluidos.}
translate S WoodpeckerCircleKeepHelp {Recomendado. ¡Permanecen en el set con su! y !! y quedan fuera de los ciclos. Ábrelos más tarde con Círculo interior...: luego vienen después del círculo.}
translate S WoodpeckerCircleMoveHelp {Se convierten en un conjunto propio, entrenado según su propio horario; este conjunto mantiene sólo el círculo.}
translate S WoodpeckerCircleGiveHelp {Dejan este conjunto para siempre y un nuevo conjunto puede atraerlos nuevamente. Tus estadísticas sobre ellos se mantienen.}
translate S WoodpeckerCircleOpenNow {Este ciclo finaliza el círculo, luego continúa con los ejercicios abiertos %d. Cada ciclo posterior mantiene ese orden: primero el círculo, luego los demás.}
translate S WoodpeckerCircleOpenNext {Del ciclo %d cada ciclo tiene todos los ejercicios %d: primero el círculo, luego los abiertos.}
translate S WoodpeckerCircleNewName {Nombre del nuevo conjunto}
translate S WoodpeckerCircleStart {empezar el circulo}
translate S WoodpeckerCircleState {Este conjunto entrena un círculo interno: los primeros %d ejercicios. Los otros %d están bloqueados. ¿Qué debería pasar con ellos?}
translate S WoodpeckerCircleOpenHere {Ábrelos en este conjunto, después del círculo.}
translate S WoodpeckerCircleOpenMove {Muévelos a un nuevo conjunto}
translate S WoodpeckerCircleOpenGive {Devuélvelos a los rompecabezas incluidos.}
translate S WoodpeckerCircleOpen {Abierto}
translate S WoodpeckerCircleGiveAsk {¿Devolver %d ejercicios a los acertijos incluidos? Dejan este conjunto para siempre (sus estadísticas permanecen) y un nuevo conjunto puede atraerlos nuevamente.}
translate S WoodpeckerCirclePart {%s, parte 2}
translate S WoodpeckerCircleNote {Círculo interior: entrenas los primeros %d ejercicios; %d más están bloqueados (círculo interior... para abrirlos).}
translate S WoodpeckerCircleNone {Este ciclo tiene muy pocos ejercicios para un círculo interno.}
translate S WoodpeckerCircleMoved {Los ejercicios de %d se trasladaron al nuevo conjunto "%s".}
translate S WoodpeckerDanger {Zona de peligro}
translate S WoodpeckerReset {Restablecer estadísticas...}
translate S WoodpeckerResetTitle {Restablecer estadísticas}
translate S WoodpeckerResetAsk {¿Iniciar "%s" nuevamente desde el ciclo 1, como si fuera nuevo?

Tus estadísticas hasta el momento (%d ejercicios jugados) se archivan en la carpeta del conjunto, no se eliminan: "Restaurar estadísticas" las recupera. Los ejercicios y sus ! y !! quédense como están. Se elimina un círculo interior, por lo que el ciclo vuelve a ser el conjunto completo.}
translate S WoodpeckerResetDo {Reiniciar}
translate S WoodpeckerRestore {Restaurar estadísticas de %s...}
translate S WoodpeckerRestoreAsk {¿Recuperar las estadísticas guardadas en %s?}
translate S WoodpeckerRestoreSwap {Los actuales (%d ejercicios jugados) se dejan a un lado en su lugar, para que puedas volver atrás.}
translate S WoodpeckerCreate {Crear}
translate S WoodpeckerBadNumber {Número no válido: %s}
translate S WoodpeckerNoDifficulty {Elija al menos una dificultad y una serie de ejercicios.}
translate S WoodpeckerDownloading {Descargando rompecabezas de Lichess...}
translate S WoodpeckerBuilding {Construyendo la base de datos del conjunto...}
translate S WoodpeckerCreateFailed {No se pudo crear el conjunto:
%s}
translate S WoodpeckerCreated {Conjunto creado: %d ejercicios.}
translate S WoodpeckerFewer {Lichess entregó %d de los %d acertijos solicitados.}
translate S WoodpeckerNoFile {No se puede leer %s}
translate S WoodpeckerSkipped {Se omitieron %d partidas (sin posición de preparación o sin movimientos).}
translate S WoodpeckerMarksIncluded {¡La llave se mueve! y !! Ya están marcados, así que puedes empezar. Aún puedes evaluar el conjunto con tu propio motor desde su menú.}
translate S WoodpeckerEvalRecommended {¿Evaluarlo ahora con la revisión? Muy recomendable: ¡marca los movimientos clave! y !!, que ganan puntos de bonificación. Se tarda aproximadamente un segundo por ejercicio y también se puede realizar más tarde.}
translate S WoodpeckerLevel_easiest {mas facil}
translate S WoodpeckerLevel_easier {Más fácil}
translate S WoodpeckerLevel_normal {Normal}
translate S WoodpeckerLevel_harder {Más difícil}
translate S WoodpeckerLevel_hardest {mas dificil}
translate S WoodpeckerEvalBusy {Ya se está realizando una evaluación.}
translate S WoodpeckerSomeAnnotated {Las anotaciones ya están presentes en %d de %d ejercicios. ¿Completar los demás con la reseña o sobrescribir todo con la reseña?}
translate S WoodpeckerComplete {Completa con la reseña.}
translate S WoodpeckerOverwrite {Sobrescribir con la reseña}
translate S WoodpeckerAllAnnotated {Todos los ejercicios %d ya están anotados, por lo que la revisión es opcional. ¿Sobrescribir las notas del autor con las de la reseña?}
translate S WoodpeckerKeep {Mantener las anotaciones}
translate S WoodpeckerEvaluating {Evaluando el conjunto...}
translate S WoodpeckerEvalPhase_deep {Revisión: buscando las soluciones}
translate S WoodpeckerEvalPhase_shallow {Revisión: qué movimientos son obvios}
translate S WoodpeckerEvalPhase_write {Escribiendo las marcas}
translate S WoodpeckerEvalDone {Evaluación realizada: %d ejercicios; %d movimientos marcados! y %d marcado!!, fuera de %d se mueve para encontrar.}
translate S WoodpeckerNoEngine {No hay ningún motor UCI configurado (Herramientas > Motores).}
translate S WoodpeckerEvalAsk {Evalúa %d ejercicios con este motor:}
translate S WoodpeckerOtherMode {Otro entrenamiento o juego es utilizar el tablero.}
translate S WoodpeckerDatabaseBusy {La base de datos del conjunto no se puede leer mientras otro juego o entrenamiento esté usando el tablero. Termínalo y vuelve a intentarlo.}
translate S WoodpeckerDatabaseUnsaved {La base de datos del conjunto tiene cambios no guardados. Guárdalos o deséchalos antes de continuar.}
translate S WoodpeckerNoSlot {No hay espacio libre en la base de datos para la sesión: cierre una base de datos e inténtelo de nuevo.
(%s)}
translate S WoodpeckerRestAsk {Los días de descanso finalizan el %s. ¿Iniciar el ciclo %d de todos modos?}
translate S WoodpeckerUnratedShort {%d ejercicios no se evalúan: ahí solo cuenta la línea.}
translate S WoodpeckerRes1 {resuelto}
translate S WoodpeckerRes2 {fallido}
translate S WoodpeckerPaceHead {Promedio}
translate S WoodpeckerPacePer {por ejercicio}
translate S WoodpeckerPaceTarget {objetivo %s s}
translate S WoodpeckerCardStreak {Racha}
translate S WoodpeckerCardPoints {Agujas}
translate S WoodpeckerCardDeadline {Fecha límite}
translate S WoodpeckerStreakSub {limpiar en una fila}
translate S WoodpeckerPointsSub {de lo posible}
translate S WoodpeckerDaysLeft {quedan días}
translate S WoodpeckerExercise {Ejercicio %d de %d}
translate S WoodpeckerWhiteToMove {Blanco para moverse}
translate S WoodpeckerBlackToMove {negro para moverse}
translate S WoodpeckerYourMove {Tu movimiento.}
translate S WoodpeckerSolved {¡Resuelto!}
translate S WoodpeckerFailed {Fallido.}
translate S WoodpeckerPoints {+%s / %s}
translate S WoodpeckerNoMarks {(no evaluado: no ! / !! bonificación todavía)}
translate S WoodpeckerQuotaDone {¡El objetivo de hoy alcanzado! Continúe o finalice la sesión.}
translate S WoodpeckerSolutionShown {Recorra la solución en el tablero o en la tarjeta, luego presione Entrar.}
translate S WoodpeckerPaused {En pausa.}
translate S WoodpeckerAutoPaused {En pausa: sin movimiento durante dos minutos. El tiempo fuera no cuenta.}
translate S WoodpeckerSessionOver {Sesión terminada}
translate S WoodpeckerCycleComplete {¡Ciclo %d completo!}
translate S WoodpeckerSumDate {Fecha}
translate S WoodpeckerSumDuration {Duración}
translate S WoodpeckerSumExercises {Ejercicios completados}
translate S WoodpeckerSumPoints {%s de %s puntos}
translate S WoodpeckerSumAvg {Promedio por ejercicio}
translate S WoodpeckerSumQuota {El objetivo de hoy}
translate S WoodpeckerSumCompare {Contra el ciclo anterior: %d más rápido, %d más lento, %d errores corregidos, %d nuevos errores.}
translate S WoodpeckerSumReview {Para repasar: ejercicios %s}
translate S WoodpeckerCyclesTitle {Ciclos}
translate S WoodpeckerSessionsTitle {Sesiones}
translate S WoodpeckerStatsNote {Los puntos utilizan las notas de evaluación %d. Las sesiones anteriores se vuelven a calificar con las mismas calificaciones, por lo que los ciclos se comparan de manera justa.}
translate S WoodpeckerNoData {Aún no hay ciclo}
translate S WoodpeckerChartLegend {barras: tiempo de resolución discontinuo: objetivo (ciclo anterior reducido a la mitad)}
translate S WoodpeckerTagline {Resuelve el mismo conjunto una y otra vez, cada vez más rápido.}
translate S WoodpeckerExit {abandonar la sesión}
translate S WoodpeckerMore {Más ejercicios}
translate S WoodpeckerToday {Hoy}
translate S WoodpeckerCycleShort {Ciclo %d}
translate S WoodpeckerDaysPlanned {%d días planificados}
translate S WoodpeckerExercisesShort {ceremonias}
translate S WoodpeckerDeadline {fecha límite %s}
translate S WoodpeckerHidden {La solución aparecerá aquí.}
translate S WoodpeckerSumCycle {Ciclo}
translate S WoodpeckerTokenSave {Guardar y comprobar}
translate S WoodpeckerTokenCreate {Crear un token (rompecabezas de alcance: leer)}
translate S WoodpeckerTokenOk {✓ Token funciona: %s.}
translate S WoodpeckerTokenRating {Clasificación de rompecabezas %s.}
translate S WoodpeckerTokenNoScope {Este token carece del alcance del rompecabezas: leer: crear uno con el enlace de arriba.}
translate S WoodpeckerTokenInvalid {Lichess no conoce este token.}
translate S WoodpeckerTokenUnchecked {No se pudo verificar el token (¿no hay conexión?). Se utilizará tal como está.}
translate S WoodpeckerTokenChecking {Comprobando la ficha...}
translate S WoodpeckerTokenMissing {¿Ninguna ficha? También funciona, con la clasificación de rompecabezas ingresada arriba (Lichess perfil, Rompecabezas). La descarga es más lenta y es posible que aparezcan acertijos que ya resolviste en Lichess; con una ficha es más rápido.}
translate S WoodpeckerPreset_automatic {Automático (más fácil)}
translate S WoodpeckerPreset_standard {Estándar (recomendado)}
translate S WoodpeckerPreset_challenge {Desafiante}
translate S WoodpeckerPreset_tough {Difícil (principalmente por encima de tu nivel)}
translate S WoodpeckerPreset_custom {Costumbre...}
translate S WoodpeckerPresetHelp_automatic {Tácticas en su mayoría simples, para verlas de inmediato: el primer objetivo del libro.}
translate S WoodpeckerPresetHelp_standard {Un cuarto más fácil, la mayoría de tu nivel, algunos más difíciles: la proporción de las secciones Fácil e Intermedia del libro.}
translate S WoodpeckerPresetHelp_challenge {Alrededor y por encima de tu nivel, para jugadores fuertes (como la sección Avanzado del libro).}
translate S WoodpeckerPresetHelp_tough {Principalmente muy por encima de tu nivel, para jugadores fuertes que quieren estirarse.}
translate S WoodpeckerPresetHelp_custom {Elija usted mismo la proporción de cada nivel Lichess.}
translate S WoodpeckerPresetRating {Los niveles son relativos a tu calificación de rompecabezas Lichess (%s).}
translate S WoodpeckerPresetNoRating {Los niveles son relativos a tu calificación de rompecabezas Lichess.}
translate S WoodpeckerRatingAsk {Tu calificación de rompecabezas Lichess}
translate S WoodpeckerBadRating {Ingresa tu calificación de rompecabezas Lichess (400-3200): está en tu perfil Lichess, en Rompecabezas.}
translate S WoodpeckerPresetStated {Los niveles son relativos a la calificación que ingresó (%s).}
translate S WoodpeckerDataDir {Carpeta de datos del Método Woodpecker (vacía: propia de Scid)}
translate S WoodpeckerNoDataDir {No se puede encontrar la carpeta de datos de Woodpecker:\n%s\n\n¿Está conectada la unidad? La carpeta está configurada en Opciones > Recursos.}
translate S WoodpeckerDataDirMove {%d Los conjuntos de Woodpecker están en la carpeta de datos anterior:\n%s\n\n¿Moverlos a la nueva?\n%s\n\nNo: la nueva carpeta comienza vacía y los conjuntos permanecen donde están.}
translate S WoodpeckerDataDirHasSets {La nueva carpeta de datos ya contiene conjuntos de %d (¿sincronizados desde otra computadora?):\n%s\n\nScid los usa. Los conjuntos de la carpeta anterior quedan en:\n%s}

# Board screenshot
menuText S ToolsScreenshot "Captura de pantalla del tablero" 0 \
  {Guarde la posición actual del tablero como una imagen PNG}
translate S ScreenshotTitle {Captura de pantalla del tablero}
translate S ScreenshotFileType {Imágenes PNG}
translate S ScreenshotOverwrite {Ya existe un archivo con ese nombre. ¿Sobrescribirlo?}
translate S ScreenshotError {No se pudo guardar la captura de pantalla.}
translate S ScreenshotSaved {Captura de pantalla del tablero guardada:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText S ToolsPublishLichessStudy "Publicar el juego actual en Lichess Estudio..." 0 \
  {Publica el juego actual como un nuevo capítulo de uno de tus estudios Lichess.}
translate S LichessStudyTitle {Publicar en el estudio Lichess}
translate S LichessStudyToPublish {Para publicar: %s (un capítulo por juego)}
translate S LichessStudyToken {Lichess token:}
translate S LichessStudyCreateToken {Crear un token (ámbitos study:read y study:write)}
translate S LichessStudySearch {Estudio de búsqueda:}
translate S LichessStudyChapterSettings {Configuración del capítulo}
translate S LichessStudyOrientation {Orientación:}
translate S LichessStudyOrientationAuto {Automático}
translate S LichessStudyAnalysisMode {Modo de análisis:}
translate S LichessStudyModeNormal {análisis normal}
translate S LichessStudyModeConceal {Ocultar próximos movimientos}
translate S LichessStudyModePractice {Practica con la computadora}
translate S LichessStudyModeGamebook {Lección interactiva}
translate S LichessStudyCreateNew {O crear un nuevo estudio}
translate S LichessStudyName {Nombre:}
translate S LichessStudyVisibility {Visibilidad:}
translate S LichessStudyVisPrivate {Privado}
translate S LichessStudyVisUnlisted {No estante en la lista}
translate S LichessStudyVisPublic {Público}
translate S LichessStudyCreateAndPublish {Crear y publicar}
translate S LichessStudyAddByLink {Estudio al que contribuye (enlace):}
translate S LichessStudyUnnamed {Estudio %s}
translate S LichessStudyAddButton {Agregar}
translate S LichessStudyReload {recargar lista}
translate S LichessStudyPublishButton {Publicar}
translate S LichessStudyPublishGames {Publicar en el estudio Lichess (%s)...}
translate S LichessStudyAddedByLink {añadido por enlace}

translate S LichessStudyNeedToken {Pega tu token Lichess y presiona "Guardar".}
translate S LichessStudyLoading {Cargando tus estudios...}
translate S LichessStudyAccountStatus {Cuenta %s: %s estudios. Elija uno y presione "Publicar".}
translate S LichessStudyTokenInvalid {El token contiene caracteres no válidos: cópielo nuevamente desde Lichess.}
translate S LichessStudySaveTokenFirst {Guarde su token Lichess primero.}
translate S LichessStudyChecking {Comprobando estudio %s...}
translate S LichessStudyPickStudy {Elija primero un estudio de la lista.}
translate S LichessStudyAddLinkPrompt {Pegue el enlace de un estudio, p.e. https://lichess.org/study/AbCd1234}
translate S LichessStudyNameLength {El nombre del estudio debe tener entre 2 y 100 caracteres.}
translate S LichessStudyCreating {Creando estudio "%s"...}
translate S LichessStudyCreateFailed {No se pudo crear el estudio "%s": %s\n\nNo se publicó nada.}
translate S LichessStudyDbClosed {La base de datos ya no está abierta.}
translate S LichessStudyTooManyGames {Seleccionaste %s juegos, pero un estudio Lichess contiene como máximo %s capítulos.}
translate S LichessStudyNoGame {No hay ningún juego en el tablero.\n\nPara publicar juegos desde una base de datos, selecciónelos en la Lista de juegos y use el menú contextual.}
translate S LichessStudyNoUsername {No se puede leer el nombre de usuario de la respuesta Lichess.}
translate S LichessStudyCurlNotFound {curl no encontrado: es necesario hablar con Lichess.}
translate S LichessStudyGameNotFound {Juego %s no encontrado en la base de datos.}
translate S LichessStudyCannotRead {No se puede leer el juego %s: %s}

translate S LichessStudyFull {el estudio está completo: un estudio Lichess contiene como máximo %s capítulos.}
translate S LichessStudyNoAnswer {No hay respuesta de Lichess: verifica tu conexión a Internet.}
translate S LichessStudy401 {Token no válido o caducado (401).}
translate S LichessStudy403 {Permiso denegado (403): el token carece de los alcances study:read/study:write o no puede escribir en este estudio.}
translate S LichessStudy404 {Estudio no encontrado (404), o es privado y no eres miembro.}
translate S LichessStudy429 {Demasiadas solicitudes a Lichess (429): espera un minuto y vuelve a intentarlo.}
translate S LichessStudyHttpError {Lichess (HTTP %s): %s}
translate S LichessStudyUnexpected {Respuesta inesperada de Lichess (HTTP %s). %s}
translate S LichessStudyNetworkError {Error de red: %s}

translate S LichessStudyOvfFree {"%s" solo tiene %s capítulos gratuitos de %s (el límite Lichess), pero quieres publicar juegos %s.}
translate S LichessStudyOvfFull {"%s" está completo: un estudio Lichess contiene como máximo %s capítulos.}
translate S LichessStudyOvfQuestion {%s\n\n¿Qué quieres hacer?}
translate S LichessStudyOvfFirst {Publica aquí solo los primeros juegos %s (%s no se publicará)}
translate S LichessStudyOvfSplit {Publica los primeros juegos %s aquí y los otros %s en un nuevo estudio}
translate S LichessStudyOvfAllNew {Publicar todos los juegos %s en un nuevo estudio}
translate S LichessStudyOvfName {Nuevo nombre del estudio:}

translate S LichessStudyCancelled {Publicación cancelada: no se publicó nada.}
translate S LichessStudyCheckingFree {Comprobando capítulos gratuitos en "%s"...}
translate S LichessStudyPublishing {Publicando juegos de %s en "%s"...}
translate S LichessStudyGamesNotPublished {Juegos no publicados porque el estudio está completo: %s.}
translate S LichessStudyEmptyNew {El nuevo estudio "%s" fue creado pero no contiene ninguno de los juegos (%s).}
translate S LichessStudyNothingPublished {No se publicó nada.%s}
translate S LichessStudyReport {Creó %s de %s capítulos (%s).%s\n\n¿Abrir el estudio en su navegador?}
translate S LichessStudyReportItem {%s en "%s"}
translate S LichessStudyNoChapters {No se creó ningún capítulo.%s}
translate S LichessStudyReports {Lichess informa: %s}

translate S About {Acerca de}
translate S AboutConfigDir {Directorio de configuración: %s}
translate S Back {Atrás}
translate S Apply {Aplicar}
translate S Browse {Hojear}
translate S Cancel {Cancelar}
translate S Continue {Continuar}
translate S Clear {Limpiar}
translate S Close {Cerrar}
translate S Contents {Contenidos}
translate S Defaults {Por defecto}
translate S InvertSearch {Invertir búsqueda}
translate S Delete {Borrar}
translate S Graph {Gráfico}
translate S Help {Ayuda}
translate S Hide {Esconder}
translate S Import {Importar}
translate S Index {Índice}
translate S LoadGame {Cargar partida}
translate S PgnOpenInViewer {Abrir en Visor PGN}
translate S MergeGame {Incorporar partida}
translate S MergeVariation {Fusionar variación}
translate S MergeVariationIn {Fusionar variación en}
translate S MergeGames {Mezclar o fusionar partidas}
translate S MergeIncludeVars {Incluir variaciones y comentarios.}
translate S MergeUpToMove {Hasta moverse:}
translate S MergeUnsavedGame {el juego abierto, aún no guardado}
translate S MergeChooseGame {Elija el juego al que desea fusionarse en la lista.}
translate S MergeNothingNew {Este juego ya tiene todos estos movimientos.}
translate S Preview {Vista previa}
translate S Revert {Retroceder}
translate S Rename {Rebautizar}
translate S Save {Guardar}
translate S Presets {Preajustes}
translate S SavePreset {Guardar búsqueda preestablecida}
translate S PresetName {Nombre preestablecido:}
translate S Search {Buscar}
translate S Stop {Parar}
translate S Store {Almacenar}
translate S Update {Actualizar}
translate S ChangeOrient {Cambiar orientación de la ventana}
translate S ShowIcons {Mostrar iconos}
translate S None {Ninguno}
translate S First {Primera}
translate S Current {Actual}
translate S Last {Última}

# General messages:
translate S game {partida}
translate S games {partidas}
translate S move {movimiento}
translate S moves {movimientos}
translate S all {todo}
translate S Yes {Sí}
translate S No {No}
translate S AreYouSure {¿Está seguro?}
translate S Both {Ambos}
translate S King {Rey}
translate S Queen {Dama}
translate S Rook {Torre}
translate S Bishop {Alfil}
translate S Knight {Caballo}
translate S Pawn {Peón}
translate S White {Blancas}
translate S Black {Negras}
translate S Player {Jugador}
translate S Rating {Elo}
translate S RatingDiff {Diferencia de Elo (Blancas - Negras)}
translate S AverageRating {Elo promedio}
translate S Event {Evento}
translate S Site {Lugar}
translate S Country {País}
translate S IgnoreColors {Ignorar colores}
translate S Date {Fecha}
translate S EventDate {Evento fecha}
translate S Decade {Década}
translate S Year {Año}
translate S Month {Mes}
translate S Months {enero febrero marzo abril mayo junio julio agosto septiembre octubre noviembre diciembre}
translate S Days {dom lun mar mié jue vie sáb}
translate S YearToToday {Último año hasta hoy}
translate S YearToTodayTooltip {Establecer fecha desde hace 1 año hasta hoy}
translate S Result {Resultado}
translate S Round {Ronda}
translate S Length {Longitud}
translate S ECOCode {Código ECO}
translate S ECO {ECO}
translate S Deleted {Borrar}
translate S SearchResults {Buscar resultados}
translate S OpeningTheDatabase {Abriendo base de datos}
translate S Database {Base de datos}
translate S MenuDatabaseSlot {Base %d: %s}
translate S MenuImportIntoSlot {en %d: %s}
translate S Filter {Filtro}
translate S noGames {no hay partidas}
translate S allGames {todas las partidas}
translate S empty {vacía}
translate S clipbase {clipbase}
translate S score {puntuación}
translate S StartPos {Posición inicial}
translate S Total {Total}
translate S readonly {sólo lectura}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate S DbDlBusy {Ya se está importando una colección de juegos. Espere a que termine.}
translate S DbDlTarget {Pon los juegos en:}
translate S DbDlNewBase {Una nueva base de datos}
translate S DbDlNoDuplicates {Los juegos que ya tiene una base de datos abierta (mismos jugadores, fecha, resultado y movimientos) se omiten, por lo que al volver a importarlos más tarde solo se agregan los juegos nuevos.}
translate S DbDlNewBaseTitle {Nombra la nueva base de datos}
translate S DbDlBaseOpen {La base de datos %s está abierta. Ciérrelo o elija otro nombre.}
translate S DbDlConfirm {Los archivos %d, %s en total, se descargarán y descomprimirán. Desempaquetados, los juegos necesitan varias veces más espacio libre en el disco mientras se importan. ¿Continuar?}
translate S DbDlDownloading {Descargando %s: %s de %s}
translate S DbDlDownloadingNoSize {Descargando %s: %s}
translate S DbDlUnpacking {Desembalando %s...}
translate S DbDlFailed {%s no se pudo descargar:
%s}
translate S DbDlUnreachable {No se pudo acceder al servidor o ya no tiene el archivo.}
translate S DbDlIncomplete {La descarga se detuvo antes de que llegara el archivo completo.}
translate S DbDlNoDownloader {La descarga necesita curl o el paquete Tcl tls.}
translate S DbDlNo7z {Para descomprimir un archivo .7z se necesita 7-Zip (7zz, 7z o 7za) o bsdtar. Instale uno de ellos o descomprima el archivo usted mismo y elija el archivo .pgn o .si5 que contiene.}
translate S DbDlUnpackFailed {%s no se pudo descomprimir:
%s}
translate S DbDlNoGames {No se encontró ningún archivo PGN ni base de datos Scid en %s.}
translate S DbDlNeedPgn {Este archivo es una base de datos Scid, que solo puede convertirse en una base de datos nueva. Para agregar juegos a una base de datos abierta, descargue uno de los archivos PGN.}
translate S DbDlExists {%s ya existe. Elija otro nombre para la nueva base de datos.}
translate S DbDlLumbraBrowser {Gigabase de Lumbra sólo se puede descargar desde su página web, que ahora se abrirá en su navegador.}
translate S DbDlLumbraNew {Para obtener una nueva base de datos, descargue "Lumbra's Gigabase OTB, si5 - Scid 5.0" (o "Online"), o uno de los archivos PGN.}
translate S DbDlLumbraUpdate {Para actualizar la base de datos, descargue un archivo PGN como "OTB parcial %d". Se omiten los juegos que ya tiene la base de datos.}
translate S DbDlLumbraThenChoose {Cuando la descarga haya finalizado, elegirás el archivo descargado.}
translate S DbDlLumbraWaiting {Haga clic en Aceptar cuando la descarga haya finalizado y luego elija el archivo descargado.}
translate S DbDlLumbraFiles {Archivos Gigabase de Lumbra}
translate S DbDlChooseFile {Elija el archivo Gigabase de Lumbra descargado}
translate S DbImportTwicLatest {Importar TWIC (Último)}
translate S DbImportTwicCurrentYear {Importar TWIC (año en curso)}
translate S DbImportTwicAll {Importar TWIC (Todos los números)}
translate S DbDlTwicChecking {Comprobando el último número de TWIC...}
translate S DbDlTwicProgress {Descargando TWIC #%d (%d de %d)...}
translate S DbDlTwicUnpacking {Desempaquetando y fusionando TWIC #%d (%d de %d)...}
translate S DbDlTwicMissing {%d de %d problemas de TWIC no se pudieron descargar:
%s

¿Importar los números que se descargaron?}

# Import games (skip duplicates):
translate S ImportInto {Importar a:}
translate S ImportStripComments {Eliminar comentarios de juegos importados}
translate S Clipbase {Base de clips}
translate S NoWritableDatabases {No hay bases de datos grabables abiertas. Primero abra o cree una base de datos.}
translate S Imported {Importado}
translate S Updated {Actualizado}
translate S Into {en}
translate S Skipped {Saltado}
translate S DuplicateGame {juego duplicado}
translate S DuplicateGames {juegos duplicados}
translate S PgnErrorsWarnings {Errores/advertencias de PGN:}
translate S NoPgnErrorsWarnings {sin errores ni advertencias de PGN.}
translate S NoPgnGameFound {El texto a pegar no contiene ningún juego PGN.}
translate S AddGamesConfirm {¿Agregar juegos %1$d a la base de datos "%2$s"?}
translate S NoGameSelected {No hay ningún juego seleccionado en la lista.}
translate S GameCopied {Juego copiado al portapapeles.}
translate S GamesCopied {%d juegos copiados al portapapeles}
translate S GamePasted {Juego pegado desde el portapapeles.}
translate S GamesPasted {%d juegos pegados desde el portapapeles}

# Standard error messages:
translate S ErrNotOpen {Esta base de datos no está abierta.}
translate S ErrReadOnly {Esta base de datos es de sólo lectura; no puede ser cambiada.}
translate S ErrSearchInterrupted {La busqueda se interrumpió; los resultados son incompletos.}
translate S ErrNoClockComments {No se encontraron comentarios de reloj [%clk] en este juego.    Agregue tiempos de reloj a través de la ventana de comentarios (Ctrl+E) para usar esta función.}
translate S WebInterfaceMissing {La interfaz web (scid-web) no forma parte de esta instalación. Viene con los paquetes de lanzamiento posteriores a la versión 5.1.4.88.}
translate S WebInterfaceFailed {La interfaz web no pudo iniciarse:}
translate S WebInterfaceOpenBases {Las bases de datos abiertas en scidCommunity se abren en modo de solo lectura en la interfaz web. Para guardar juegos desde el navegador, primero cierre la base de datos aquí.\n\nUna base de datos abierta en el navegador no se puede abrir aquí hasta que se detenga la interfaz web.}
translate S WebInterfaceOpenBasesWin {Las bases de datos abiertas en scidCommunity no se pueden abrir en la interfaz web. Para usar una en el navegador, ciérrela aquí primero.\n\nUna base de datos abierta en el navegador no se puede abrir aquí hasta que se detenga la interfaz web.}
translate S ErrFileInUse {Error: el archivo ya está en uso. Cierre cualquier otra aplicación que utilice esta base de datos.}

# Drag and drop
translate S DndCannotOpenUri {No se puede abrir la URI}
translate S DndInvalidUri {URI no válida}
translate S DndUriRejected {URI rechazada}
translate S DndUriRejectedDetail {Bases de datos Scid (.si5, .si4, .si3) o archivos PGN/EPD.}
translate S DndEmptyUriList {No se encontraron archivos en la lista de URI soltada}
translate S DndOwnerDidntRespond {Error al soltar: el propietario de la selección no respondió}




# Game information:
translate S twin {doble}
translate S deleted {borradas}
translate S comment {comentario}
translate S hidden {oculto}
translate S LastMove {Último movimiento}
translate S NextMove {Siguiente}
translate S GameStart {Inicio de partida}
translate S LineStart {Inicio de línea}
translate S GameEnd {Fin de partida}
translate S LineEnd {Fin de línea}

# Player information:
translate S PInfoAll {Resultados para <b>todas</b> las partidas}
translate S PInfoFilter {Resultados para las partidas <b>filtradas</b>}
translate S PInfoAgainst {Resultados contra}
translate S PInfoMostWhite {Aperturas más comunes con blancas}
translate S PInfoMostBlack {Aperturas más comunes con negras}
translate S PInfoRating {Historial de clasificación}
translate S PInfoBio {Biografía}
translate S PInfoEditInfo {Editar información}
translate S PInfoEloFile {Archivo}

# Tablebase information:
translate S Draw {Tablas}
translate S with {con}
translate S only {sólo}
translate S lose {formas de perder}
translate S loses {hace perder}

# Tip of the day:
translate S Tip {Sugerencia}
translate S TipAtStartup {Sugerencia al iniciar}
translate S TipConvertPGN {Puede obtener un mejor rendimiento al convertir archivos PGN}

# Tree window menus:
menuText S TreeFile "Archivo" 0
menuText S TreeFileFillWithBase "Rellenar caché con base" 0 \
  {Rellena el archivo caché con todas las partidas de la base actual}
menuText S TreeFileFillWithGame "Rellenar caché con partida" 0 \
  {Rellena el fichero caché con movimientos de la partida actual en la base actual}
menuText S TreeFileSetCacheSize "Tamaño de caché" 0 {Fija el tamaño del caché}
menuText S TreeFileCacheInfo "Información de caché" 0 \
  {Información y uso del caché}
menuText S TreeFileSave "Guardar archivo caché" 0 \
  {Guarda el archivo caché del árbol (.stc)}
menuText S TreeFileFill "Construir archivo caché" 2 \
  {Construye archivo caché con posiciones de apertura comunes}
menuText S TreeFileBest "Lista de mejores partidas" 9 \
  {Muestra la lista del árbol de mejores partidas}
menuText S TreeFileGraph "Ventana del gráfico" 0 \
  {Muestra el gráfico para esta rama del árbol}
menuText S TreeFileCopy "Copiar texto del árbol al portapapeles" 1 \
  {Copia texto del árbol al portapapeles}
menuText S TreeFileClose "Cerrar ventana del árbol" 0 \
  {Cerra ventana del árbol}
menuText S TreeMask "Máscara" 0
menuText S TreeMaskNew "Nuevo" 0 {Nueva máscara}
menuText S TreeMaskOpen "Abrir" 0 {Abre máscara}
menuText S TreeMaskOpenRecent "Abrir reciente" 0 {Abre máscara reciente}
menuText S TreeMaskSave "Salvar" 0 {Salva máscara}
menuText S TreeMaskClose "Cerrar" 0 {Cierra máscara}
menuText S TreeMaskFillWithGame "Llenar con partida" 0 \
  {Llena máscara con partida}
menuText S TreeMaskFillWithBase "Llenar con base" 0 \
  {Llena máscara con todas las partidas de la base}
menuText S TreeMaskInfo "Info" 0 {Muestra estadísticas para la máscara actual}
menuText S TreeMaskDisplay "Mostrar mapa de la máscara" 0 \
  {Muestra máscara en forma de árbol}
menuText S TreeMaskSearch "Buscar" 0 {Busca en máscara actual}
menuText S TreeSort "Ordenar" 0
menuText S TreeSortAlpha "Alfabéticamente" 0
menuText S TreeSortECO "Por código ECO" 11
menuText S TreeSortFreq "Por frecuencia" 4
menuText S TreeSortScore "Por puntuación" 4
menuText S TreeOpt "Opciones" 1
menuText S TreeOptSlowmode "Modo Lento" 0 \
  {Movimiento lento para actualizaciones (alta calidad)}
menuText S TreeOptFastmode "Modo Rápido" 0 \
  {Movimiento rápido para actualizaciones (no transpone movimientos)}
menuText S TreeOptFastAndSlowmode "Modo rápido y lento" 0 \
  {Movimiento rápido y modo lento para actualizaciones}
menuText S TreeOptStartStop "Auto actualizado" 0 \
  {Actualizado automático de la ventana del árbol}
menuText S TreeOptLock "Bloquear" 1 \
  {Bloquea/desbloquea el árbol de la base de datos actual}
menuText S TreeOptAutoLoadMask "Cargar automáticamente la última máscara" 0 \
  {Abra automáticamente la máscara utilizada más recientemente cuando se abra una ventana de árbol}
menuText S TreeOptTraining "Entrenamiento" 2 \
  {Activa/desactiva el modo de entrenamiento de árbol}
menuText S TreeOptDepth "Mover profundidad" 0 {Número de medios movimientos para mostrar en el árbol (1-4)}
menuText S TreeOptAutosave "Autoguardar archivo caché" 0 \
  {Guarda automáticamente el archivo caché cuando se cierra la ventana de árbol}
menuText S TreeHelp "Ayuda" 1
menuText S TreeHelpTree "Ayuda del árbol" 4
menuText S TreeHelpIndex "Índice de la ayuda" 0
menuText S TreeFindGames "Buscar partidas con anotación" 0 {Crear la lista de partidas donde este movimiento se jugó con una anotación}
translate S SaveCache {Guardar caché}
translate S Training {Entrenamiento}
translate S PlayFromHere {Juega desde aquí}
translate S PlayFromHereHelp {El motor responde cuando se alcanza primero el límite de tiempo o de profundidad. Cero significa que no hay límite para ese campo.}
translate S PlayFromHereLimit {Establecer límite de tiempo y profundidad}
translate S PlayFromHereBusy {Termina la revisión actual o termina el juego primero.}
translate S TreeTrainingEndOfLine {Se alcanzó el final de la línea.}
translate S TreeTrainingMoveNotInBase {Este movimiento no está en la base de datos.}
translate S LockTree {Bloquear}
translate S TreeDepth {Profundidad del árbol (medios movimientos):}
translate S TreeLocked {Bloqueado}
translate S TreeTimingSearch {buscar}
translate S TreeTimingStats {estadísticas}
translate S TreeBest {Mejor}
translate S TreeBestGames {Mejores partidas del árbol}
translate S TreeFindAnyAnn {cualquier anotación}
translate S TreeFindStalePos {La posición actual ya no coincide con la posición anotada del árbol.\nVuelva a ella e inténtelo de nuevo.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate S TreeTitleRow \
{Movim.                        ECO       Frecuencia   Puntu. AvElo Perf avLen AvAño %Tablas   %Ganar}
translate S TreeTotal {TOTAL}
translate S TreeWindowTitle {Árbol}
translate S DoYouWantToSaveFirst {¿Quieres salvar primero?}
translate S AddToMask {Añadir a máscara}
translate S RemoveFromMask {Eliminar desde la máscara}
translate S AddThisMoveToMask {Añadir este movimiento a la Máscara}
translate S SearchMask {Buscar en máscara}
translate S DisplayMask {Mostrar máscara}
translate S Nag {Código de regaño}
translate S Marker {Marcador}
translate S Include {Incluir}
translate S Exclude {Excluir}
translate S MainLine {Línea principal}
translate S Bookmark {Marcador}
translate S NewLine {Línea nueva}
translate S ToBeVerified {Para ser verificado}
translate S ToTrain {Para entrenar}
translate S Dubious {Dudoso}
translate S ToRemove {Para quitar}
translate S NoMarker {Sin marcador}
translate S ColorMarker {Color}
translate S WhiteMark {Blanco}
translate S GreenMark {Verde}
translate S YellowMark {Amarillo}
translate S BlueMark {Azul}
translate S RedMark {Rojo}
translate S CommentMove {Comentar movimiento}
translate S CommentPosition {Comentar posición}
translate S AddMoveToMaskFirst {Añadir primero el movimiento a la máscara}
translate S OpenAMaskFileFirst {Abrir primero un fichero de máscara}
translate S Positions {Posiciones}
translate S Moves {Jugadas}

# Finder window:
menuText S FinderFile "Archivo" 0
menuText S FinderFileSubdirs "Mirar en subdirectorios" 0
menuText S FinderFileClose "Cierra visor de archivos" 0
menuText S FinderSort "Ordenar" 0
menuText S FinderSortType "Tipo" 0
menuText S FinderSortSize "Tamaño" 0
menuText S FinderSortMod "Modificado" 0
menuText S FinderSortName "Nombre" 0
menuText S FinderSortPath "Camino" 0
menuText S FinderTypes "Tipos" 0
menuText S FinderTypesScid "Bases de datos Scid" 0
menuText S FinderTypesOld "Bases de datos Scid en formato antiguo" 12
menuText S FinderTypesPGN "Archivos PGN" 9
menuText S FinderTypesEPD "Archivos EPD (libro)" 0
menuText S FinderTypesRep "Archivos de repertorio" 12
menuText S FinderHelp "Ayuda" 1
menuText S FinderHelpFinder "Ayuda del visor de archivos" 0
menuText S FinderHelpIndex "Índice de la ayuda" 0
translate S FileFinder {Visor de archivos}
translate S FinderDir {Directorio}
translate S FinderDirs {Directorios}
translate S FinderFiles {Archivos}
translate S FinderUpDir {Arriba}
translate S FinderCtxOpen {Abrir}
translate S FinderCtxBackup {Copia de seguridad (Backup)}
translate S FinderCtxCopy {Copia}
translate S FinderCtxMove {Jugada}
translate S FinderCtxDelete {Borrar}

# Player finder:
menuText S PListFile "Archivo" 0
menuText S PListFileUpdate "Actualizar" 0
menuText S PListFileClose "Cierra el buscador de jugadores" 0
menuText S PListSort "Ordenar" 0
menuText S PListSortName "Nombre" 0
menuText S PListSortElo "Elo" 0
menuText S PListSortGames "Partidas" 0
menuText S PListSortOldest "Más antiguo" 10
menuText S PListSortNewest "Más nuevo" 4

# Tournament finder:
menuText S TmtFile "Archivo" 0
menuText S TmtFileUpdate "Actualizar" 0
menuText S TmtFileClose "Cierra el visor de torneos" 0
menuText S TmtSort "Ordenar" 0
menuText S TmtSortDate "Fecha" 0
menuText S TmtSortPlayers "Jugadores" 0
menuText S TmtSortGames "Partidas" 0
menuText S TmtSortElo "Elo" 0
menuText S TmtSortSite "Lugar" 0
menuText S TmtSortEvent "Evento" 1
menuText S TmtSortWinner "Ganador" 0
translate S TmtLimit "Límite de lista"
translate S TmtMeanElo "Media de Elo inferior"
translate S TmtNone "No se han encontrado torneos concordantes."

# Graph windows:
menuText S GraphFile "Archivo" 0
menuText S GraphFileColor "Guardar como Postscript en color..." 24
menuText S GraphFileGrey "Guardar como Postscript en escala de grises..." 34
menuText S GraphFileClose "Cerrar ventana" 7
menuText S GraphOptions "Opciones" 0
menuText S GraphOptionsWhite "Blancas" 0
menuText S GraphOptionsBlack "Negras" 0
menuText S GraphOptionsBoth "Ambos" 0
menuText S GraphOptionsPInfo "Jugador Información jugador" 0
menuText S GraphOptionsEloFile "Elo del archivo de calificación" 0
menuText S GraphOptionsEloDB "Elo de la base de datos" 0
translate S GraphFilterTitle "Gráfico de filtro: porcentaje de juegos que alcanzan la posición"
translate S GraphAbsFilterTitle "Filtro gráfico: frecuencia de las partidas"
translate S GraphWinPctTitle "Gráfico de filtro: % de victorias (1-0 y 0-1) en la posición actual por año"
translate S ConfigureFilter {Configurar Eje-X para Año, Rating y Movimientos}
translate S FilterEstimate "Estimar"
translate S TitleFilterGraph "scidCommunity: Filtro Gráfico"
translate S WinPct "Ganar %"
translate S GraphLine "Gráfico de líneas"
translate S GraphBar "Gráfico de barras"
translate S GraphPopup "Tablero emergente"
translate S PgnVarClose {Cerrar todas las variantes}
translate S PgnVarOpen {Abrir todas las variantes}
translate S PgnEvaluate {Evaluar}
translate S PgnSaveEval {Guardar evaluación}
translate S PgnOptShort "Encabezado corto (de 3 líneas)"
translate S PgnOptSymbols "Anotaciones simbólicas"
translate S PgnOptIndentC "Comentarios de sangría"
translate S PgnOptIndentV "Variaciones de sangría"
translate S PgnOptColumn "Estilo de columna (un movimiento por línea)"
translate S PgnOptSpace "Espacio después de mover números"
translate S PgnOptStripMarks "Elimina los códigos de cuadrados/flechas de colores"
translate S PgnOptBoldMainLine "Utilice texto en negrita para los movimientos de la línea principal"
translate S PgnOptCenter "Centrar movimiento actual"

# Analysis window:
translate S AddAllVariations {Añadir todas las variaciones}
translate S AddMove {Añadir movimiento}
translate S RemoveMove {Quitar Mover}
translate S Annotate {Anotar}
translate S FinishGame {Finalizar partida}
translate S StartEngine {Empezar motor}
translate S LockEngine {Bloquea motor en posición actual}
translate S AnalysisCommand {Dirección de análisis}
translate S PreviousChoices {Elección previa}
translate S AnnotateTime {Poner el tiempo entre movimientos en segundos}
translate S AnnotateAll {Para movimientos de ambos lados}
translate S AnnotateWhite {Sólo para movimientos de las blancas}
translate S AnnotateBlack {Sólo para movimientos de las negras}
translate S AnnotateBlundersOnlyScoreChange {Análisis reporta errores, con cambio de puntuación desde: }
translate S LowPriority {Baja prioridad del procesador}
translate S ConfigureInformant {Informaciones}
translate S Informant!? {Movimiento interesante}
translate S Informant? {Movimiento malo}
translate S Informant?? {Desastroso}
translate S Informant?! {Movimiento dudoso}
translate S Informant+= {Blancas tienen una ligera ventaja}
translate S Informant+/- {Blancas tienen ventaja}
translate S Informant+- {Blancas tienen una ventaja decisiva}
translate S Informant+-- {La partida es considerada ganada}
translate S AnalysisAutoCommentTooltip {Genera comentarios de IA para todo el juego.}
translate S MoveLabelBest {Mejor}
translate S MoveLabelExcellent {Excelente}
translate S MoveLabelGood {Buena}
translate S MoveLabelInaccuracy {Imprecisión}
translate S MoveLabelMistake {Error}
translate S MoveLabelBlunder {Error grave}
translate S MoveLabelBrilliant {Brillante}
translate S MoveLabelGreat {Muy buena}
translate S MoveLabelMiss {Ocasión perdida}
translate S MoveLabelForced {Forzada}
translate S MoveLabelBook {Teoría}
translate S GameComment {Comentario del juego}
translate S GameCommentTooltip {Escanee el juego en busca de movimientos anotados y genere un resumen de IA}
translate S ReviewGameButton {Revisión de la partida}
translate S ReviewGameButtonTooltip {Revisa cada jugada de la línea actual y etiquétala}
translate S ReviewMoveButton {Comentario de la jugada}
translate S ReviewMoveButtonTooltip {Etiqueta la jugada realizada desde aquí y escríbela}
translate S ReviewSettings {Ajustes de la revisión}
translate S ReviewSettingsTooltip {Configure the review settings}
translate S ToolsWhatThreat {¿Cuál es la amenaza?}
translate S ToolsWhatThreatTooltip {Pregunta al motor qué amenaza el bando que mueve}
translate S WhatThreatRunning {Ya hay un análisis de amenazas en curso.}
translate S WhatThreatNoEngine {No hay ningún motor configurado. Elige uno en Herramientas -> Configurar motores, o abre antes una ventana de motor.}
translate S WhatThreatNoPosition {No hay ninguna posición que mirar.}
translate S WhatThreatNoMove {Aquí no hay ninguna jugada que comentar. Ve primero a una jugada de la partida.}
translate S WhatThreatFailed {El análisis de amenazas no pudo ejecutarse: %s}
translate S WhatThreatNothingForcing {%s no tiene nada forzado aquí: ninguna jugada gana material ni da jaque.}
translate S ReviewVerifier {Motor de verificación}
translate S ReviewVerifierOff {Desactivado (sin verificación)}
translate S ReviewVarLines {Variantes que escribir}
translate S ReviewVarCp {Margen de variantes (cp)}
translate S ReviewReplaceMarks {Reemplazar calificaciones y evaluaciones conflictivas}
translate S ReviewLabelsTab {Etiquetas}
translate S ReviewLabelsIntro {Estos eligen qué palabras escribe la reseña en los comentarios de movimiento del juego (Reseña del juego, anotación por lotes y comentario de movimiento por igual); [%eval…] siempre se escribe; Estas casillas no modifican las marcas del tablero.}
translate S ReviewLabelDescBest {El movimiento superior, la primera opción del motor.}
translate S ReviewLabelDescExcellent {un desliz, menos del 2% de posibilidades de ganar perdidas}
translate S ReviewLabelDescGood {un desliz, se pierde entre un 2% y un 5% de posibilidades de ganar}
translate S ReviewLabelDescInaccuracy {un error, se pierde entre un 5% y un 10% de posibilidades de ganar}
translate S ReviewLabelDescMistake {un error, se pierde entre un 10% y un 20% de posibilidades de ganar}
translate S ReviewLabelDescBlunder {un error, se pierde el 20% o más de posibilidades de ganar}
translate S ReviewLabelDescBrilliant {un buen sacrificio, el mejor movimiento y aún no ganar}
translate S ReviewLabelDescGreat {el único movimiento, mantiene el juego o salva una posición perdida}
translate S ReviewLabelDescMiss {una ventaja ganadora desperdiciada}
translate S ReviewLabelDescForced {el único movimiento legal, ningún otro movimiento jugable}
translate S ReviewLabelDescBook {un movimiento de libro, sigue el libro de apertura}
translate S ReviewMoveWait {Esperar la profundidad de la revisión}
translate S ReviewMovetime {Límite de tiempo (ms)}
translate S ReviewCloudAdopted {%s from the cloud}
translate S ReviewCloudEval {Cloud pre-pass}
translate S ReviewEstimatedRating {valoración de rendimiento (de esta partida)}
translate S ReviewOpeningMoves {Movimientos de apertura}
translate S ReviewFromPreset {%s (del perfil del motor)}
translate S ReviewProgress {Revisando la posición %s de %s}
translate S ReviewWaitForDepth {Esperando la profundidad %s}
translate S ReviewFailed {La revisión falló: %s}
translate S ReviewCoach {Texto del entrenador}
translate S ReviewCoachProgress {anotando %s de %s · texto %s de %s}
translate S ReviewCoachStreamWaiting {Esperando la respuesta...}
translate S ReviewWriting {Escribiendo el análisis...}
translate S ReviewCoachSettings {Ajustes del entrenador...}
translate S ReviewTab {Revisar}
translate S ReviewCoachTab {Entrenador}
translate S CoachRequestCeilingLabel {Límite de tiempo total (segundos):}
translate S CoachRequestCeilingHint {Toda la solicitud se detiene después de este tiempo, incluso mientras todavía está respondiendo. Ningún límite permite que un modelo lento termine el tiempo que necesite.}
translate S CoachCeilingNoLimit {Sin límite}
translate S CoachIdleTimeoutLabel {Darse por vencido después de no recibir respuesta durante (minutos):}
translate S CoachIdleTimeoutHint {Si no llegan datos durante tantos minutos, la solicitud se detiene y se vuelve a intentar (0 la desactiva). El límite de tiempo total anterior aún puede detener una respuesta que aún está llegando.}
translate S CoachEffortLabel {Esfuerzo de razonamiento:}
translate S CoachEffortOllamaHint {El entorno de pensamiento de Ollama para este modelo.}
translate S CoachEffortOllamaUnreadHint {Los controles de pensamiento del modelo no se podían leer; verdadero o falso se envía como configuración de pensamiento de Ollama.}
translate S CoachEffortOpenAIHint {Valores que este punto final acepta para este modelo. Un valor que no acepta puede fallar la solicitud.}
translate S CoachEffortOpenAIUnknownHint {Este punto final no anuncia sus niveles de razonamiento; Estos son nombres comunes, no una lista garantizada.}
translate S CoachEffortPGSHint {Enviado como razonamiento_esfuerzo. el modelo predeterminado no envía nada; Ninguno desvía el pensamiento de lo que el modelo lo respalda, y los niveles superiores exigen más pensamiento.}
translate S CoachEffortPGSThinkOff {Documentado para este modelo: no piensa por defecto; elija alto o máximo para activar el pensamiento.}
translate S CoachEffortPGSThinkOn {Documentado para este modelo: piensa por defecto; No elija ninguno para obtener una respuesta rápida y directa.}
translate S CoachThinkingLevelLabel {Nivel de pensamiento:}
translate S CoachThinkingBudgetLabel {Pensando en el presupuesto:}
translate S CoachEffortGeminiLevelHint {Cuánto puede pensar el modelo antes de responder.}
translate S CoachEffortGeminiBudgetHint {Fichas que el modelo puede gastar pensando, o 0 para desactivar el pensamiento cuando el modelo lo permita.}
translate S CoachEffortDeepSeekHint {Esfuerzo de razonamiento de DeepSeek para esta solicitud.}
translate S CoachModelsLoading {Cargando modelos...}
translate S CoachModelsNeedKey {Primero ingrese una clave API para cargar la lista de modelos.}
translate S CoachModelsNeedEndpoint {Primero ingrese un punto final para cargar la lista de modelos.}
translate S CoachModelsFailed {No se pudo cargar la lista de modelos desde}
translate S CoachPresetLabel {Programar:}
translate S CoachPresetSaveAs {Guardar como...}
translate S CoachPresetUpdate {Actualizar}
translate S CoachPresetDelete {Borrar}
translate S CoachPresetName {Nombre preestablecido:}
translate S CoachPresetSaveTitle {Guardar preestablecido}
translate S ReviewCoachNoModel {El texto del entrenador está activado, pero no hay ningún modelo configurado. Abra los ajustes del análisis y elija la pestaña Coach para elegir un proveedor y un modelo.}
translate S ReviewCoachKept {Análisis cancelado: se conservaron %s de %s notas del entrenador.}
translate S ReviewCoachFailed {Prosa del entrenador: %s de %s respuestas fallidas; %s regresó con prosa. El primer fracaso fue: %s}
translate S ReviewCoachDiscarded {El análisis está completo, pero el texto del entrenador se descartó: se abrió otra partida mientras el modelo escribía.}
translate S ReviewCoachSummaryLabel {Resumen}
translate S ReviewCoachLevelLabel {Nivel}
translate S ReviewCoachOpeningLabel {Apertura}
translate S ReviewCoachOpeningPhase {Fase de apertura}
translate S ReviewCoachMiddlegamePhase {Fase de medio juego}
translate S ReviewCoachEndgamePhase {Fase de final}
translate S ReviewCoachPhase {jugadas %d-%d - precisión B %.1f%% N %.1f%%, ACPL B %d N %d.}
translate S ReviewReportMarker {Revisión de la partida}
translate S ReviewReportSide {%s: %s%% de precisión, ACPL %d}
translate S ReviewReportKeyMoments {Momentos clave: %s}
translate S ReviewReportPhases {Fases: %s}
translate S ReviewReportPhase {%s: jugadas %d-%d (%s %.1f / %s %.1f)}
translate S ReviewReportOpening {apertura}
translate S ReviewReportMiddlegame {medio juego}
translate S ReviewReportEndgame {final}
translate S TimeMs {Tiempo (ms)}


# Book window
translate S Book {Libro}
translate S OtherBookMoves {Otros movimientos del libro}
translate S OtherBookMovesTooltip {Movimientos para los que el oponente tiene una respuesta}
translate S Alphabetical {Alfabético}
translate S BookCount {Libros}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate S ObrBookMove {Mover}
translate S ObrBookGames {Juegos}
translate S ObrBookFrequency {Frecuencia}
translate S ObrBookScore {Puntaje}
translate S ObrBookWDB {W/D/B%}
translate S ObrBookElo {elo}
translate S ObrBookPerf {rendimiento}
translate S ObrBookNoStats {(sin estadísticas)}
translate S ObrBookDetail {%s %d juegos (frecuencia %.1f%%): +%d =%d -%d (Blanco/Draw/Negro) puntuación %.1f%% Elo %s Perf %s color %s banderas 0x%02X}
translate S ObrColourRed {rojo}
translate S ObrColourBlue {azul}
translate S ObrColourGreen {verde}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate S CtgChooseSource {Elija el libro CTG (.ctg): sus archivos .cto y .ctb deben estar en la misma carpeta}
translate S CtgChooseDest {Elija dónde guardar el libro OBR (.obr)}
translate S CtgConverting {Convirtiendo}
translate S CtgConvertDone {Libro guardado:}

# Configure Engines dialog:
translate S EngineList {Configurar motores}
translate S EngineName {Nombre}
translate S EngineCmd {Orden}
translate S EngineArgs {Parámetros}
translate S EngineLimits {Límites}
translate S EngineLimitsHint {Deje un campo vacío para no limitar.}
translate S EngineLimitsInvalid {La profundidad debe ser 1-500 y el límite de tiempo 1-3600000 ms; deje un campo vacío para no limitar.}
translate S EngineDir {Directorio}
translate S EngineElo {Elo}
translate S EngineTime {Fecha}
translate S EngineNew {Nuevo}
translate S EngineEdit {Editar}
translate S EngineRequired {Los campos en negrita son obligatorios; los demás opcionales}
translate S EngineNameInUse {Ya existe un motor llamado %s. ¿Guardar este como %s?}
translate S EngineProtocol {Protocolo de comunicación}
translate S EngineNotation {Notación de los movimientos.}
translate S EngineFlipEvaluation {Voltear la perspectiva de evaluación}
translate S EngineShowLog {Mostrar registro de comunicación}
translate S EboardGuideReplay {Tablero electrónico: repetición guiada}
translate S EboardGuideReplayTip {Una vez que hayas realizado el movimiento, el tablero se ilumina, continúa con el siguiente movimiento del juego.}
translate S EboardGuidePause {Tablero electrónico: pausa antes del siguiente movimiento (segundos)}
translate S EboardGuidePauseTip {Es hora de pensar después de hacer un movimiento, antes de que el tablero ilumine el siguiente.}
translate S EboardGuidePauseAnnotated {Tablero electrónico: parada en movimientos anotados}
translate S EboardGuidePauseAnnotatedTip {Cuando un movimiento tiene un comentario o una marca de anotación (!!, !, !?, ?!, ?, ??), espere Adelante antes de encender el siguiente movimiento.}
translate S EngineNetworkd {Aceptar conexiones remotas}
translate S EngineSelect {Seleccione el motor actual}
translate S EngineAddLocal {Agregar un motor local}
translate S EngineAddRemote {Agregar un motor remoto}
translate S EngineReload {Recargar el motor actual}
translate S EngineClone {Crear una copia del motor actual.}
translate S EngineDuplicate {Duplicar}
translate S EngineDelete {Eliminar el motor actual}
translate S EngineOpenWindow {Abrir ventana del motor}
translate S EngineShortcut {Atajo}
translate S EngineShortcutNone {Ninguno}
translate S EngineShortcutWindow {Ventana %s (%s)}
translate S EngineShortcutKeys {Teclas de acceso directo}
translate S EngineShortcutKeysHelp {Elija la tecla que inicia cada ventana del motor. Presione Cambiar..., luego la combinación de teclas que desee. Se rechaza una clave ya utilizada por otro comando.}
translate S EngineShortcutChange {Cambiar...}
translate S EngineShortcutReset {Restablecer a F2 y F3}
translate S EngineShortcutPress {Presione la nueva combinación de teclas para la ventana del motor %s.\nEscape se cancela.}
translate S EngineShortcutInUse {La clave %s ya está siendo utilizada por otro comando. Elige otro.}
translate S EngineShortcutUnsafe {Elija una tecla de función o una combinación de teclas que incluya Ctrl, Alt o Comando.}
translate S EngineShortcutReserved {Esa clave está reservada por el sistema operativo o por edición de texto. Elige otro.}

# PGN window menus:
menuText S PgnFile "Archivo" 0
menuText S PgnFileCopy "Copiar partida al portapapeles" 0
menuText S PgnFilePrint "Imprimir en archivo..." 0
menuText S PgnFileClose "Cerrar ventana PGN" 0
menuText S PgnOpt "Presentación" 0
menuText S PgnOptColor "Color de la presentación" 0
menuText S PgnOptShort "Encabezado pequeño (3 líneas)" 13
menuText S PgnOptSymbols "Anotaciones simbólicas" 0
menuText S PgnOptIndentC "Sangría en comentarios" 0
menuText S PgnOptIndentV "Sangría en variaciones" 11
menuText S PgnOptColumn "Estilo de columna (un movimiento por línea)" 1
menuText S PgnOptSpace "Espacio después del número del movimiento" 0
menuText S PgnOptStripMarks "Quitar códigos de color en casilla/flecha" 3
menuText S PgnOptBoldMainLine "Usar texto en negrita para las jugadas principales" 4
menuText S PgnOptCenter "Centrar movimiento actual" 7
menuText S PgnColor "Colores" 1
menuText S PgnColorHeader "Encabezamiento..." 0
menuText S PgnColorAnno "Anotaciones..." 0
menuText S PgnColorComments "Comentarios..." 0
menuText S PgnColorVars "Variaciones..." 0
menuText S PgnColorBackground "Fondo..." 0
menuText S PgnColorMain "Línea principal..." 0
menuText S PgnColorCurrent "Color de fondo del último movimiento..." 1
menuText S PgnHelp "Ayuda" 1
menuText S PgnHelpPgn "Ayuda de PGN" 9
menuText S PgnHelpIndex "Índice de la ayuda" 0
translate S PgnWindowTitle {Planilla - partida %u}

# Notation pane (PGN window) button tooltips:
translate S TBLookupTooltip {Búsqueda de bases de datos en Lichess}
translate S LichessEvalTooltip {Evaluación de la nube de Lichess para la posición actual}
translate S LichessUploadTooltip {Sube el juego a Lichess.org}
translate S ChessComTooltip {Abrir partida en el tablero de análisis de Chess.com}
translate S ChessDBTooltip {Abrir posición actual en ChessDB.cn}
translate S LichessOpenExTooltip {Explorador de aperturas de Lichess para la posición actual}
translate S LichessMonitorTooltip {Pausar/reanudar actualizaciones en vivo}

# Crosstable window menus:
menuText S CrosstabFile "Archivo" 0
menuText S CrosstabFileText "Imprimir en archivo texto..." 20
menuText S CrosstabFileHtml "Imprimir en archivo HTML..." 20
menuText S CrosstabFileClose "Cerrar ventana de tabla cruzada" 0
menuText S CrosstabEdit "Editar" 0
menuText S CrosstabEditEvent "Evento" 0
menuText S CrosstabEditSite "Lugar" 0
menuText S CrosstabEditDate "Fecha" 0
menuText S CrosstabOpt "Presentación" 0
menuText S CrosstabOptAll "Todos contra todos" 0
menuText S CrosstabOptSwiss "Suizo" 0
menuText S CrosstabOptKnockout "Eliminatoria directa" 0
menuText S CrosstabOptAuto "Auto" 0
menuText S CrosstabOptAges "Edad en años" 1
menuText S CrosstabOptNats "Nacionalidades" 0
menuText S CrosstabOptRatings "Elo" 0
menuText S CrosstabOptTitles "Títulos" 0
menuText S CrosstabOptBreaks "Puntuaciones de desempate" 0
menuText S CrosstabOptDeleted "Incluir partidas borradas" 17
menuText S CrosstabOptColors "Colores (sólo en tabla de suizos)" 0
menuText S CrosstabOptColumnNumbers "Columnas numeradas (Sólo en tabla todos contra todos)" 11
menuText S CrosstabOptGroup "Grupos de clasificación" 0
menuText S CrosstabSort "Ordenar" 0
menuText S CrosstabSortName "Por nombre" 4
menuText S CrosstabSortRating "Por Elo" 4
menuText S CrosstabSortScore "Por puntuación" 4
menuText S CrosstabColor "Color" 2
menuText S CrosstabColorPlain "Texto simple" 0
menuText S CrosstabColorHyper "Hipertexto" 0
menuText S CrosstabHelp "Ayuda" 1
menuText S CrosstabHelpCross "Ayuda de tabla cruzada" 9
menuText S CrosstabHelpIndex "Índice de la ayuda" 0
translate S SetFilter {Poner filtro}
translate S AddToFilter {Añadir al filtro}
translate S Swiss {Suizo}
translate S Category {Categoría}

# Opening report window menus:
menuText S OprepFile "Archivo" 0
menuText S OprepFileText "Imprimir en archivo texto..." 20
menuText S OprepFileHtml "Imprimir en archivo HTML..." 20
menuText S OprepFileOptions "Opciones..." 0
menuText S OprepFileClose "Cerrar ventana del informe de la apertura" 0
menuText S OprepFavorites "Favoritos" 1
menuText S OprepFavoritesAdd "Añadir informe..." 0
menuText S OprepFavoritesEdit "Editar informe favorito..." 0
menuText S OprepFavoritesGenerate "Generar informe..." 0
menuText S OprepHelp "Ayuda" 1
menuText S OprepHelpReport "Ayuda del informe de la apertura" 11
menuText S OprepHelpIndex "Índice de la ayuda" 0

# Header search:
translate S HeaderSearch {Búsqueda por encabezamiento}
translate S EndSideToMove {Bando a mover al final de la partida}
translate S GamesWithNoECO {¿Partidas sin ECO?}
translate S GameLength {Duración:}
translate S FindGamesWith {Encontrar partidas con}
translate S StdStart {Inicio estándar}
translate S Promotions {Promociones}
translate S Variations {Variaciones}
translate S Annotations {Anotaciones}
translate S DeleteFlag {Señal de borrado}
translate S WhiteOpFlag {Apertura de las blancas}
translate S BlackOpFlag {Apertura de las negras}
translate S MiddlegameFlag {Mediojuego}
translate S EndgameFlag {Finales}
translate S NoveltyFlag {Novedad}
translate S PawnFlag {Estructura de peones}
translate S TacticsFlag {Tácticas}
translate S QsideFlag {Juego del lado de dama}
translate S KsideFlag {Juego del lado de rey}
translate S BrilliancyFlag {Genialidad}
translate S BlunderFlag {Error}
translate S UserFlag {Usuario}
translate S PgnContains {PGN contiene texto}
translate S PgnTag {Etiqueta}
translate S TagContains {contiene}
translate S TagValuesTip {Enumere todos los valores de esta etiqueta (por ejemplo, todos los anotadores) y el número de juegos de cada uno.}
translate S TagValuesNone {Ningún juego tiene la etiqueta "%s".}
translate S TagValuesTotal {%1$s nombres, %2$s juegos}
translate S EcoCodesTotal {%1$s códigos, %2$s juegos}
translate S TagValuesWritten {Con texto}
translate S TagValuesReplaceTip {Seleccione uno o más nombres de la lista y reemplácelos por este}
translate S TagValuesConfirm {¿Cambiar la etiqueta "%1$s" de los juegos %2$s a "%3$s"?}
translate S Variant {Variante}
translate S Annotator {Comentarista}
translate S Cmnts {Sólo partidas comentadas}

# Game list window:
translate S GlistNumber {Número}
translate S GlistWhite {Blancas}
translate S GlistBlack {Negras}
translate S GlistWElo {B-Elo}
translate S GlistBElo {N-Elo}
translate S GlistEvent {Evento}
translate S GlistSite {Lugar}
translate S GlistRound {Ronda}
translate S GlistDate {Fecha}
translate S GlistYear {Año}
translate S GlistEDate {Evento-Fecha}
translate S GlistResult {Resultado}
translate S GlistLength {Longitud}
translate S GlistCountry {País}
translate S GlistECO {ECO}
translate S GlistOpening {Apertura}
translate S GlistEndMaterial {Material final}
translate S GlistDeleted {Borrado}
translate S GlistFlags {Señal}
translate S GlistVars {Variaciones}
translate S GlistComments {Comentarios}
translate S GlistAnnos {Anotaciones}
translate S GlistStart {Inicio}
translate S GlistGameNumber {Número de partida}
translate S GlistAverageElo {Elo promedio}
translate S GlistRating {Clasificación}
translate S GlistFindText {Encontrar texto}
translate S GlistMoveField {Movimiento}
translate S GlistEditField {Configurar}
translate S GlistAddField {Añadir}
translate S GlistDeleteField {Quitar}
translate S GlistWidth {Anchura}
translate S GlistAlign {Alinear}
translate S GlistAlignL {Alinear: izquierda}
translate S GlistAlignR {Alinear: derecha}
translate S GlistAlignC {Alinear: centro}
translate S GlistColor {Color}
translate S GlistSep {Separador}
translate S GlistCurrentSep {-- Actual --}
translate S GlistNewSort {Nuevo}
translate S GlistAddToSort {Agregar}

# base sorting
translate S GsortSort {Clasificar...}
translate S GsortDate {Fecha}
translate S GsortYear {Año}
translate S GsortEvent {Evento}
translate S GsortSite {Sitio}
translate S GsortRound {Redondo}
translate S GsortWhiteName {Nombre blanco}
translate S GsortBlackName {Nombre negro}
translate S GsortECO {ECO}
translate S GsortResult {Resultado}
translate S GsortMoveCount {Conteo de movimientos}
translate S GsortAverageElo {Elo promedio}
translate S GsortCountry {País}
translate S GsortDeleted {Eliminado}
translate S GsortEventDate {Fecha del evento}
translate S GsortWhiteElo {Elo Blanco}
translate S GsortBlackElo {Elo Negro}
translate S GsortComments {Comentarios}
translate S GsortVariations {Variaciones}
translate S GsortNAGs {NAG}
translate S GsortAscending {Ascendente}
translate S GsortDescending {Descendente}
translate S GsortAdd {Agregar}
translate S GsortStore {Almacenar}
translate S GsortLoad {Carga}

# menu shown with right mouse button down on game list.
translate S GlistRemoveSelectedFromFilter {Eliminar juegos seleccionados del filtro}
translate S GlistExportSelected {Exportar juegos seleccionados...}
translate S GlistRemoveThisGameFromFilter  {Quita esta partida del filtro}
translate S GlistRemoveGameAndAboveFromFilter  {Quita esta partida y todas las de arriba del filtro}
translate S GlistRemoveGameAndBelowFromFilter  {Quita esta partida y todas las de abajo del filtro}
translate S GlistDeleteGame {Elimina/recupera esta partida de la base}
translate S GlistDeleteAllGames {Elimina todas las partidas de la base que aparecen en el filtro}
translate S GlistUndeleteAllGames {Recupera todas las partidas borradas de la base que aparecen en el filtro}
translate S GlistMergeGameInBase {Fusionar la partida en otra base} 

# Maintenance window:
translate S DatabaseName {Nombre de la base:}
translate S TypeIcon {Tipo de icono:}
translate S NumOfGames {Partidas:}
translate S NumDeletedGames {Partidas borradas:}
translate S NumFilterGames {Partidas en el filtro:}
translate S YearRange {Rango de años:}
translate S RatingRange {Rango de Elo:}
translate S Description {Descripción}
translate S Flag {Señal}
translate S CustomFlags {Señales personalizadas}
translate S DeleteCurrent {Borrar partida actual}
translate S DeleteFilter {Borrar partidas filtradas}
translate S DeleteAll {Borrar todas las partidas}
translate S UndeleteCurrent {No borrar partida actual}
translate S UndeleteFilter {No borrar partidas filtradas}
translate S UndeleteAll {No borrar todas las partidas}
translate S DeleteTwins {Borrar partidas dobles}
translate S MarkCurrent {Marcar partida actual}
translate S MarkFilter {Marcar partidas filtradas}
translate S MarkAll {Marcar todas las partidas}
translate S UnmarkCurrent {No marcar partida actual}
translate S UnmarkFilter {No marcar partidas filtradas}
translate S UnmarkAll {No marcar todas las partidas}
translate S Spellchecking {Revisión ortográfica}
translate S Players {Jugadores}
translate S Events {Eventos}
translate S Sites {Lugares}
translate S Rounds {Rondas}
translate S DatabaseOps {Operaciones con la base de datos}
translate S ReclassifyGames {Reclasificar partidas por ECO...}
translate S CompactDatabase {Compactar base de datos}
translate S SortDatabase {Ordenar base de datos}
translate S AddEloRatings {Añadir clasificación Elo}
translate S AutoloadGame {Autocargar número de partida}
translate S StripTags {Quitar etiquetas PGN}
translate S StripTag {Quitar etiquetas}
translate S Cleaner {MultiHerramienta}
translate S CleanerHelp {
Scid ejecutará, en la actual base de datos, todas las acciones de mantenimiento
que selecciones de la siguiente lista.

Se aplicará el estado actual en la clasificación ECO y el diálogo de borrado de
dobles si seleccionas esas funciones.
}
translate S CleanerConfirm {
¡Una vez que la MultiHerramienta de mantenimiento se inicia no puede ser interrumpida!

Esto puede tomar mucho tiempo en una base de datos grande, dependiendo de las funciones que hallas seleccionado y su estado actual.

¿Estás seguro de querer comenzar las funciones de mantenimiento que has seleccionado?
}
# Twinchecker
translate S TwinCheckUndelete {Pulsar "u" para no borrar ninguna (undelete)}
translate S TwinCheckprevPair {Pareja anterior}
translate S TwinChecknextPair {Pareja siguiente}
translate S TwinChecker {scidCommunity: Verificar partidas dobles}
translate S TwinCheckTournament {Partidas en torneo:}
translate S TwinCheckNoTwin {No doble  }
translate S TwinCheckNoTwinfound {No fueron detectados dobles para esta partida.\nPara mostrar dobles usando esta ventana debes usar la función Borrar partidas dobles..." }
translate S TwinCheckTag {Compartir etiquetas...}
translate S TwinCheckFound1 {Scid encontró $result partidas dobles}
translate S TwinCheckFound2 {y pone pone sus banderas de borrado}
translate S TwinCheckNoDelete {No hay partidas en esta base para borrar.}
translate S TwinCriteria1 {Tus parámetros para encontrar partidas dobles potencialmente pueden causar partidas no-dobles con movimientos similares a ser marcadas como dobles.}
translate S TwinCriteria2 {Es recomendable que si elijes "No" para "algunos movimientos", elijas "Sí" para los parámetros colores, eventos, lugar, ronda, año y mes.\n¿Quieres continuar y borrar partidas dobles en cualquier caso?}
translate S TwinCriteria3 {Es recomendable que especifiques "Sí" para al menos dos parámetros de "mismo lugar", "misma ronda" y "mismo año".\n¿Quieres continuar y borrar dobles en todo caso?}
translate S TwinCriteriaConfirm {scidCommunity: Confirmar parámetros para partidas dobles}
translate S TwinChangeTag "Cambiar las siguientes etiquetas de las:\n\n partidas"
translate S AllocRatingDescription "Este comando usará el actual fichero SpellCheck para añadir  puntuaciones ELO y partidas en esta base. Donde quiera que un jugador no tenga puntuación pero su puntuación en el listado del  fichero  spellcheck , su puntuación será añadida."
translate S RatingOverride "¿Sobreescribir puntuaciones existentes no nulas?"
translate S AddRatings "Añadir puntuaciones a:"
translate S AddedRatings {Scid añadió $r puntuaciones Elo en $g partidas.}

#Bookmark editor
translate S NewSubmenu "Nuevo submenu"

# Comment editor:
translate S AnnotationSymbols  {Símbolos de anotación:}
translate S NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate S Comment {Comentario:}
translate S Format {Formato}
translate S Bold {Atrevido}
translate S Italic {Itálico}
translate S Underline {Subrayar}
translate S TextColor {Color del texto...}
translate S CommentDefaultColor {Color de comentario predeterminado...}
translate S CommentFont {Fuente...}
translate S RemoveFormatting {Quitar formato}
translate S Family {Familia}
translate S Size {Tamaño}
translate S FontSizeWarning {El tamaño de fuente debe ser un número entero positivo.}
translate S Green {Verde}
translate S Blue {Azul}
translate S Red {Rojo}
translate S Brown {Marrón}
translate S CustomColor {Color personalizado...}
translate S InsertMark {Insertar marca}
translate S InsertMarkHelp {
Insertar/quitar marca: Selecciona color, tipo, casilla.
Insertar/quitar flecha: Botón derecho sobre dos casillas.
}

# Nag buttons in comment editor:
translate S GoodMove {Buena jugada}
translate S PoorMove {Mala jugada}
translate S ExcellentMove {Jugada excelente}
translate S Blunder {Error}
translate S InterestingMove {Jugada interesante}
translate S DubiousMove {Jugada dudosa}
translate S WhiteDecisiveAdvantage {Las blancas tienen decisiva ventaja}
translate S BlackDecisiveAdvantage {Las negras tienen decisiva ventaja}
translate S WhiteClearAdvantage {Las blancas tienen clara ventaja}
translate S BlackClearAdvantage {Las negras tienen clara ventaja}
translate S WhiteSlightAdvantage {Las blancas tienen ligera ventaja}
translate S BlackSlightAdvantage {Las negras tienen ligera ventaja}
translate S WhiteCrushing {Las blancas tienen una ventaja aplastante}
translate S BlackCrushing {Las negras tienen una ventaja aplastante}
translate S Equality {Igualdad}
translate S Unclear {Incierto}
translate S Diagram {Diagrama}
translate S OnlyMove {solo muévete}
translate S ActiveEquality {Igualdad de oportunidades, posición activa}
translate S WhiteInitiative {Las blancas tienen la iniciativa.}
translate S BlackInitiative {Las negras tienen la iniciativa.}
translate S WhiteAttack {Las blancas tienen el ataque.}
translate S BlackAttack {Las negras tienen el ataque.}
translate S BetterIs {mejor es}
translate S WorseMove {Peor movimiento}
translate S EquivalentMove {movimiento equivalente}

# Board search:
translate S BoardSearch {Tablero de búsqueda}
translate S FilterOperation {Operación en filtro actual:}
translate S SearchAllOpenDatabases {Todas las bases de datos abiertas}
translate S SearchAllSkipped {La búsqueda se detuvo después de un error. No se realizaron búsquedas en %d bases de datos abiertas.}

# Choosing the databases a search runs on:
translate S SelectDatabases {Bases de datos}
translate S DBSelectTitle {Bases de datos para buscar}
translate S SelectDBPreset {Programar:}
translate S DBColumnName {Nombre}
translate S DBColumnStatus {Estado}
translate S DBColumnGames {Juegos}
translate S DBColumnMemory {Memoria}
translate S DBColumnFile {Archivo}
translate S DBColumnFolder {Carpeta}
translate S DBStatusOpen {Abrir #%s}
translate S DBStatusClosed {No abierto}
translate S DBSelectNone {Ninguna base de datos seleccionada}
translate S DBSelectOne {%s (Base de datos %s)}
translate S DBSelectOneClosed {%s (no abierto)}
translate S DBSelectMany {%s bases de datos — %s no abiertas}
translate S DBSelectPicked {%s seleccionado — %s no abierto}
translate S DBSelectSearchMany {Buscando filtros de bases de datos %s.}
translate S DBSelectFailedOpen {%s bases de datos no se pudieron abrir y no se buscaron: %s}
translate S DBSelectSets {Vistas}
translate S DBSelectSetsHint {Una vista muestra el resultado de una búsqueda en varias bases de datos. Busque nuevamente en su interior para refinarlo.}
translate S DBSelectSet {Vista}
translate S DBSelectSetUse {Buscar esta vista}
translate S DBSelectSetClose {cerrar vista}
translate S MergedListTitle {Lista de juegos fusionados}
translate S MergedViewTitle {Ver %s}
translate S MergedPrev {página anterior}
translate S MergedNext {Página siguiente}
translate S MergedStatus {%s bases de datos, %s juegos; mostrando %s}
translate S Number {Número}
translate S MergedCopyPgn {Copiar juegos como PGN}
translate S MergedOneList {Una lista por defecto}
translate S MergedDatabases {Bases de datos (%s)}
translate S MergedPagerAuto {Auto (%s filas)}
translate S MergedPagerAll {Todos los juegos}
translate S MergedPagerCustom {Personalizado… %s}
translate S MergedPagerCustomAsk {Costumbr…}
translate S MergedPagerRows {Juegos por página:}
translate S MergedPagerPage {Página %s de %s}
translate S MergedMembersTitle {bases de datos}
translate S MergedMembersAdd {Agregar base de datos…}
translate S MergedMembersRemove {Eliminar}
translate S MergedNoSet {Esta vista no es el resultado de una búsqueda, por lo que no tiene bases de datos para editar.}
translate S MergedChainGone {Las búsquedas que realizaron esta vista ya no están disponibles, por lo que una base de datos no puede obtener el mismo resultado.}
translate S MergedReplay {Aplicando las búsquedas a %s}
translate S MergedStaleDatabase {Se cerró una base de datos en esta lista. Busque nuevamente para actualizar la lista.}
translate S MergedFlagFailed {%s de %s juegos no se pudo cambiar: %s}
translate S SearchSetName {Versión %s · %s}
translate S DBPresetReplace {Existe un ajuste preestablecido con este nombre; Guardar lo reemplaza.}
translate S DBPresetHint {Precargado de las bases de datos seleccionadas; edite el nombre para guardar un segundo ajuste preestablecido en las mismas bases de datos.}
translate S DBPresetDelete {¿Eliminar el preajuste "%s"?}
translate S SearchResultGone {La partida de la que procede este resultado ya no está en esa base de datos.}
translate S FilterAnd {Y (Restringir filtro)}
translate S FilterOr {O (Añadir al filtro)}
translate S FilterIgnore {IGNORAR (Poner a cero el filtro)}
translate S FilterInvert {Invertir}
translate S SearchType {Tipo de búsqueda:}
translate S SearchBoardExact {Posición exacta (todas las piezas en las mismas casillas)}
translate S SearchBoardPawns {Peones (igual material, todos los peones en las mismas casillas)}
translate S SearchBoardFiles {Columnas (igual material, todos los peones en las mismas columnas)}
translate S SearchBoardAny {Cualquiera (igual material, peones y piezas en cualquier parte)}
translate S SearchInRefDatabase {Búsqueda en la base de referencia}
translate S LookInVars {Mirar en variaciones}

# Moves search:
translate S MovesSearchHint {SAN se mueve en orden, p.e. e4 e5 Cf3. "?" coincide con cualquier movimiento.}
translate S LastMoveIsMate {El último movimiento es amigo.}

# Material search:
translate S MaterialSearch {Búsqueda de material}
translate S Material {Material}
translate S Patterns {Patrones}
translate S Zero {Cero}
translate S Any {Cualquiera}
translate S CurrentBoard {Tablero actual}
translate S CommonEndings {Finales comunes}
translate S CommonPatterns {Patrones comunes}
translate S MaterialDiff {Diferencia de material}
translate S squares {casillas}
translate S SameColor {Igual color}
translate S OppColor {Color opuesto}
translate S Either {Cualquiera}
translate S MoveNumberRange {Rango de número de movimientos}
translate S MatchForAtLeast {Encuentro de al menos}
translate S HalfMoves {medios movimientos}

# Common endings in material search:
translate S EndingPawns {Finales de peones}
translate S EndingRookVsPawns {Torre vs. peon(es)}
translate S EndingRookPawnVsRook {Torre y un peón vs. torre}
translate S EndingRookPawnsVsRook {Torre y peon(es) vs. torre}
translate S EndingRooks {Finales de torre vs. torre}
translate S EndingRooksPassedA {Finales de torre vs. torre con peón pasado}
translate S EndingRooksDouble {Finales de dos torres}
translate S EndingBishops {Finales de alfil vs. alfil}
translate S EndingBishopVsKnight {Finales de alfil vs. caballo}
translate S EndingKnights {Finales de caballo vs. caballo}
translate S EndingQueens {Finales de dama vs. dama}
translate S EndingQueenPawnVsQueen {Dama y un peón vs. dama}
translate S BishopPairVsKnightPair {Medio juego de dos alfiles vs. dos caballos}

# Common patterns in material search:
translate S PatternWhiteIQP {PDA blanco}
translate S PatternWhiteIQPBreakE6 {PDA blanco: d4-d5 ruptura vs. e6}
translate S PatternWhiteIQPBreakC6 {PDA blanco: d4-d5 ruptura vs. c6}
translate S PatternBlackIQP {PDA negro}
translate S PatternWhiteBlackIQP {PDA blanco vs. PDA negro}
translate S PatternCoupleC3D4 {Pareja de peones aislados blancos c3+d4}
translate S PatternHangingC5D5 {Peones colgantes negros en c5 y d5}
translate S PatternMaroczy {Centro Maroczy (con peones en c4 y e4)}
translate S PatternRookSacC3 {Sacrificio de torre en c3}
translate S PatternKc1Kg8 {O-O-O vs. O-O (Rc1 vs. Rg8)}
translate S PatternKg1Kc8 {O-O vs. O-O-O (Rg1 vs. Rc8)}
translate S PatternLightFian {Fianchettos de casillas claras (Alfil-g2 vs. Alfil-b7)}
translate S PatternDarkFian {Fianchettos de casillas oscuras (Alfil-b2 vs. Alfil-g7)}
translate S PatternFourFian {Cuatro Fianchettos (Alfiles en b2,g2,b7,g7)}

# Game saving:
translate S SaveExtraTagsHint {Etiquetas adicionales: (formato de ejemplo: anotador "Anand, V")}
translate S Today {Hoy}
translate S ClassifyGame {Clasificar partida}

# Setup position:
translate S EmptyBoard {Tablero vacío}
translate S InitialBoard {Tablero inicial}
translate S Chess960Position: {Posición Ajedrez960 (0-959):}
translate S SideToMove {Lado que mueve}
translate S MoveNumber {Movimiento número}
translate S Castling {Enroque}
translate S EnPassantFile {Columna al paso}
translate S ClearFen {Quitar FEN}
translate S PasteFen {Pegar FEN}

translate S SaveAndContinue {Salvar (grabar) y continuar}
translate S DiscardChangesAndContinue {Descartar \n cambios y continuar}
translate S GoBack {Volver atrás}

# Replace move dialog:
translate S ReplaceMove {Reemplazar movimiento}
translate S AddNewVar {Añadir nueva variación}
translate S NewMainLine {Nueva línea principal}
translate S ReplaceMoveMessage {Ya existe un movimiento.

Puedes reemplazarlo, descartando todos los movimientos posteriores, o añadirlo como una nueva variación.

(Puedes evitar seguir viendo este mensaje en el futuro desactivando la opción "Preguntar antes de reemplazar movimientos" en el menú Opciones: Movimientos.)}

# Make database read-only dialog:
translate S ReadOnlyDialog {Si haces que esta base de datos sea de sólo lectura no se permitirán hacer cambios. No se podrán guardar o reemplazar partidas y no se podrán alterar las señales de borrada. Cualquier ordenación o clasificación por ECO será temporal.

Puedes hacer fácilmente escribible la base de datos otra vez cerrándola y abriéndola.

¿Realmente quieres hacer que esta base de datos sea de sólo lectura?}

# Clear game dialog:
translate S ClearGameDialog {Esta partida ha sido cambiada.

¿Realmente quieres continuar y eliminar los cambios hechos en ella?
}

# Exit dialog:
translate S ExitDialog {¿Realmente quieres salir de Scid?}
translate S ExitUnsaved {La siguiente base de datos tiene cambios en partidas no guardados. Si sales ahora se perderán estos cambios.}

# Import window:
translate S PasteCurrentGame {Pegar partida actual}
translate S ImportHelp1 \
  {Introducir o pegar una partida en formato PGN en el marco superior.}
translate S ImportHelp2 \
  {Cualquier error importando la partida será mostrado aquí.}
translate S OverwriteExistingMoves {¿Sobreescribir movimientos existentes?}

# ECO Browser:
translate S ECOAllSections {todas las divisiones ECO}
translate S ECOSection {división ECO}
translate S ECOSummary {Resumen de}
translate S ECOFrequency {Frecuencia de los subcódigos para}

# Opening Report:
translate S OprepReportFor {Informe para}
translate S OprepTitle {Informe de la apertura}
translate S OprepReport {Informe}
translate S OprepGenerated {Generado por}
translate S OprepStatsHist {Estadísticas e historia}
translate S OprepStats {Estadísticas}
translate S OprepStatAll {Todas las partidas referidas}
translate S OprepStatBoth {Ambos con Elo}
translate S OprepStatSince {Desde}
translate S OprepOldest {Partidas más antiguas}
translate S OprepNewest {Partidas más nuevas}
translate S OprepPopular {Popularidad actual}
translate S OprepFreqAll {Frecuencia durante todos los años: }
translate S OprepFreq1   {Desde el último año hasta hoy:     }
translate S OprepFreq5   {En los últimos 5 años hasta hoy:   }
translate S OprepFreq10  {En los últimos 10 años hasta hoy:  }
translate S OprepEvery {una vez cada %u partidas}
translate S OprepUp {sube un %u%s respecto al total de años}
translate S OprepDown {baja un %u%s respecto al total de años}
translate S OprepSame {no hay cambios respecto al total de años}
translate S OprepMostFrequent {Jugadores más frecuentes}
translate S OprepMostFrequentOpponents {Rivales más frecuentes}
translate S OprepRatingsPerf {Elo y rendimiento}
translate S OprepAvgPerf {Promedio de Elo y rendimiento}
translate S OprepWRating {Elo de las blancas}
translate S OprepBRating {Elo de las negras}
translate S OprepWPerf {Rendimiento de las blancas}
translate S OprepBPerf {Rendimiento de las negras}
translate S OprepHighRating {Partida con el mayor promedio de Elo}
translate S OprepTrends {Tendencias de resultados}
translate S OprepResults {Resultado de duraciones y frecuencias}
translate S OprepLength {Duración de la partida}
translate S OprepFrequency {Frecuencia}
translate S OprepWWins {Blancas ganan: }
translate S OprepBWins {Negras ganan:  }
translate S OprepDraws {Tablas:        }
translate S OprepWholeDB {en el conjunto de la base de datos}
translate S OprepShortest {Triunfos más cortos}
translate S OprepMovesThemes {Movimientos y temas}
translate S OprepMoveOrders {Líneas de movimientos que alcanzan la posición del informe}
translate S OprepMoveOrdersOne \
  {Sólo hay una línea de movimientos que alcanza esta posición:}
translate S OprepMoveOrdersAll \
  {Hay %u líneas de movimiento que alcanzan esta posición:}
translate S OprepMoveOrdersMany \
  {Hay %u líneas de movimiento que alcanzan esta posición. Las %u más comunes son:}
translate S OprepMovesFrom {Movimientos desde la posición del informe}
translate S OprepMostFrequentEcoCodes {Aperturas más frecuentes}
translate S OprepThemes {Temas posicionales}
translate S OprepThemeDescription {Frecuencia de los temas en las primeras %u jugadas de cada partida}
translate S OprepThemeSameCastling {Enroque al mismo lado}
translate S OprepThemeOppCastling {Enroque en lados opuestos}
translate S OprepThemeNoCastling {Ambos reyes no enrocados}
translate S OprepThemeKPawnStorm {Avanzada de los peones del rey}
translate S OprepThemeQueenswap {Damas intercambiadas}
translate S OprepThemeWIQP {Peón de dama aislado de las blancas}
translate S OprepThemeBIQP {Peón de dama aislado de las negras}
translate S OprepThemeWP567 {Peones blancos en 5/6/7ª fila}
translate S OprepThemeBP234 {Peones negros en 2/3/4ª fila}
translate S OprepThemeOpenCDE {Columnas c/d/e abiertas}
translate S OprepTheme1BishopPair {Un lado tiene los dos alfiles}
translate S OprepEndgames {Finales}
translate S OprepReportGames {Informe de partidas}
translate S OprepAllGames {Todas las partidas}
translate S OprepEndClass {Tipos de finales según la última posición de las partidas}
translate S OprepTheoryTable {Tabla teórica}
translate S OprepTableComment {Generado a partir de las %u partidas con mejor Elo.}
translate S OprepExtraMoves {Anotación extra de movimientos en la tabla teórica}
translate S OprepMaxGames {Máximas partidas en la tabla teórica}
translate S OprepMergeMoves {Límite de movimiento para juegos fusionados}
translate S OprepMergeUnique {Fusionar solo juegos únicos}
translate S OprepViewHTML {Ver HTML}

# Player Report:
translate S PReportTitle {Informe del jugador}
translate S PReportColorWhite {con las piezas blancas}
translate S PReportColorBlack {con las piezas negras}
translate S PReportMoves {%s después}
translate S PReportOpenings {Aperturas}
translate S PReportClipbase {Vaciar portapapeles y copiar las partidas}

# Piece Tracker window:
translate S TrackerSelectSingle {El botón izquierdo selecciona esta pieza.}
translate S TrackerSelectPair {El botón izquierdo selecciona esta pieza; el botón derecho también selecciona su hermana.}
translate S TrackerSelectPawn {El botón izquierdo selecciona este peón; el botón derecho selecciona los ocho peones.}
translate S TrackerStat {Estadística}
translate S TrackerGames {% de partidas con movimiento a esta casilla}
translate S TrackerTime {% de tiempo en esta casilla}
translate S TrackerMoves {Movimientos}
translate S TrackerMovesStart {Escribe el número del movimiento desde donde debe empezar el rastreo.}
translate S TrackerMovesStop {Escribe el número del movimiento donde debe parar el rastreo.}

# Game selection dialogs:
translate S SelectAllGames {Todas las partidas de la base de datos}
translate S SelectFilterGames {Sólo las partidas filtradas}
translate S SelectTournamentGames {Sólo las partidas del actual torneo}
translate S SelectOlderGames {Sólo partidas antiguas}

# Delete Twins window:
translate S TwinsNote {Para ser dobles, dos partidas deben de tener al menos los mismos dos jugadores y los criterios que fijes debajo. Cuando un par de dobles es encontrado, la partida más corta es borrada. Sugerencia: es mejor hacer la corrección ortográfica de la base de datos antes de iniciar el borrado de dobles, porque esto mejora su detección.}
translate S TwinsCriteria {Criterios: Las partidas dobles deben tener...}
translate S TwinsWhich {Partidas a examinar}
translate S TwinsColors {¿Jugadores con igual color?}
translate S TwinsEvent {¿Mismo evento?}
translate S TwinsSite {¿Mismo sitio?}
translate S TwinsRound {¿Misma ronda?}
translate S TwinsYear {¿Mismo año?}
translate S TwinsMonth {¿Mismo mes?}
translate S TwinsDay {¿Mismo día?}
translate S TwinsResult {¿Mismo resultado?}
translate S TwinsECO {¿Mismo código ECO?}
translate S TwinsMoves {¿Mismos movimientos?}
translate S TwinsPlayers {Comparando nombres de jugadores:}
translate S TwinsPlayersExact {Encuentro exacto}
translate S TwinsPlayersPrefix {Sólo las primeras 4 letras}
translate S TwinsWhen {Cuando se borren partidas dobles}
translate S TwinsSkipShort {¿Ignorar todas las partidas con menos de cinco movimientos?}
translate S TwinsUndelete {¿Quitar marcas de borrado primero?}
translate S TwinsSetFilter {¿Poner filtro a todas las partidas borradas?}
translate S TwinsComments {¿Saltar siempre partidas con comentarios?}
translate S TwinsVars {¿Saltar siempre partidas con variaciones?}
translate S TwinsDeleteWhich {Qué partida borrar:}
translate S TwinsDeleteShorter {Partida más corta}
translate S TwinsDeleteOlder {Número de partida menor}
translate S TwinsDeleteNewer {Número de partida mayor}
translate S TwinsDelete {Borrar partidas}

# Name editor window:
translate S NameEditType {Tipo de dato a editar}
translate S NameEditSelect {Partidas a editar}
translate S NameEditReplace {Reemplazar}
translate S NameEditWith {con}
translate S NameEditMatches {Encuentros: Presionar Ctrl+1 a Ctrl+9 para seleccionarlo}
translate S NameEditWildcard {Comodín para nombres: * = cualquier carácter (1* = comienza con 1, *Whelan = termina con Whelan)}

# Check games window:
translate S CheckGames {Revisar partidas}
translate S CheckGamesWhich {Revisar partidas}
translate S CheckAll {Todas las partidas}
translate S CheckSelectFilterGames {Sólo las partidas del filtro}

# Classify window:
translate S Classify {Clasificar}
translate S ClassifyWhich {Clasificar por códigos ECO}
translate S ClassifyAll {Todas las partidas (sobreescribir código ECO)}
translate S ClassifyYear {Todas las partidas jugadas en el último año}
translate S ClassifyMonth {Todas las partidas jugadas en el último mes}
translate S ClassifyNew {Sólo las partidas todavía sin código ECO}
translate S ClassifyCodes {Código ECO a usar}
translate S ClassifyBasic {Sólo código básico ("B12", ...)}
translate S ClassifyExtended {Extensiones Scid ("B12j", ...)}
translate S ClassifyResult {Clasificación ECO completa: $resultado(s) del(los) juego(s) actualizado(s).}

# Compaction:
translate S NameFile {Archivo de nombres}
translate S GameFile {Archivo de partidas}
translate S Names {Nombres}
translate S Unused {No usado}
translate S SizeKb {Tamaño (kb)}
translate S CurrentState {Estado actual}
translate S AfterCompaction {Después de la compactación}
translate S CompactNames {Compactar archivo de nombres}
translate S CompactGames {Compactar archivo de partidas}
translate S NoUnusedNames "No hay nombres sin usar, por tanto el nombre del fichero está ya totalmente compactado."
translate S NoUnusedGames "El fichero ya está totalmente compactado."
translate S GameFileCompacted {El fichero de partidas para la base de datos fue compactado.}

# Sorting:
translate S SortCriteria {Criterio}
translate S AddCriteria {Añadir criterio}
translate S CommonSorts {Ordenaciones comunes}
translate S Sort {Ordenar}

# Exporting:
translate S AddToExistingFile {¿Añadir partidas a un archivo existente?}
translate S ExportComments {¿Exportar comentarios?}
translate S ExportVariations {¿Exportar variaciones?}
translate S IndentComments {¿Sangrar comentarios?}
translate S IndentVariations {¿Sangrar variaciones?}
translate S ExportColumnStyle {¿Estilo de columna (un movimiento por línea)?}
translate S ExportSymbolStyle {Estilo de anotación simbólico:}
translate S ExportStripMarks {¿Quitar marca de códigos de casilla/flecha de los comentarios?}
translate S OptionsExportEol {Finales de línea:}
translate S OptionsExportEolNative {Nativo}
translate S OptionsPGNExport {Exportación PGN}
translate S OptionsTagOrderIntro {Orden de las etiquetas PGN restantes al escribir un juego. La lista de siete etiquetas siempre se escribe primero, según el estándar PGN.}
translate S OptionsTagOrderStr {Lista de siete etiquetas (fija): evento, sitio, fecha, ronda, blanco, negro, resultado}
translate S OptionsTagOrderWhite {Calificación blanca}
translate S OptionsTagOrderBlack {Calificación negra}
translate S OptionsTagOrderOthers {Otras etiquetas}
translate S OptionsTagOrderSort {Ordene otras etiquetas alfabéticamente (de lo contrario, orden original)}
translate S Up {Arriba}
translate S Down {Abajo}

# Goto game/move dialogs:
translate S LoadGameNumber {Escribe el número de la partida a cargar:}
translate S GotoMoveNumber {Ir al movimiento número:}

# Copy games dialog:
translate S CopyAllGames {Copiar todos los juegos a}
translate S CopyGames {Copiar partidas}
translate S CopyConfirm {
 Realmente deseas copiar las [::utils::thousands $nGamesToCopy] partidas fitradas
 de la base de datos "$fromName"
 a la base de datos "$targetName"?
}
translate S CopyErr {No se pueden copiar las partidas}
translate S CopyErrSource {la base de datos fuente}
translate S CopyErrTarget {la base de datos de destino}
translate S CopyErrNoGames {no tiene partidas en su filtro}
translate S CopyErrReadOnly {es sólo de lectura}
translate S CopyErrNotOpen {no está abierta}

# Colors:
translate S LightSquares {Casillas claras}
translate S DarkSquares {Casillas oscuras}
translate S PickColorFromScreen {Elige el color de la pantalla}
translate S SaveCurrentColors {Guardar colores actuales}
translate S SaveCurrentColorsHint {Agregue los colores del tablero actual a la lista preestablecida}
translate S RemoveSavedColor {Eliminar este ajuste preestablecido de color guardado}
translate S ColorPresetExists {Esos colores ya están guardados como preestablecidos %d}
translate S SelectedSquares {Casillas seleccionadas}
translate S SuggestedSquares {Casillas de movimiento sugerido}
translate S WhitePieces {Piezas blancas}
translate S BlackPieces {Piezas negras}
translate S WhiteBorder {Borde blancas}
translate S BlackBorder {Borde negras}

# Novelty window:
translate S FindNovelty {Encontrar novedad}
translate S Novelty {Novedad}
translate S NoveltyInterrupt {Busqueda de novedades interrumpida}
translate S NoveltyNone {Ninguna novedad encontrada para esta partida}
translate S NoveltyHelp {
Scid encontrará el primer movimiento de la actual partida que alcanza una posición no encontrada en la base de datos seleccionada o en el libro de aperturas ECO.
}

# Sounds configuration:
translate S SoundsFolder {Directorio de los archivos de sonido}
translate S SoundsFolderHelp {El directorio debe contener los archivos King.wav, a.wav, 1.wav, etc.}
translate S SoundsTheme {tema sonoro}
translate S SoundsThemeDefault {Predeterminado (Scid)}
translate S SoundsThemeHelp {Los sonidos de movimiento/evento provienen del tema seleccionado. Para agregar un tema personalizado, copie una carpeta de sus propios sonidos en el directorio de temas.}
translate S SoundsAnnounceOptions {Opciones de anunciamiento de movimientos}
translate S SoundsAnnounceNew {Anunciar nuevos movimientos cuando sean hechos}
translate S SoundsMoveSoundOnly {Mover solo sonido (desactivar anuncios)}
translate S SoundsAnnounceForward {Anunciar movimientos cuando avancemos un movimiento}
translate S SoundsAnnounceBack {Anunciar movimiento cuando rectifiquemos o retrocedamos una jugada}
translate S SoundsAnnotationCues {Señales sonoras para anotaciones (!!, !, !?, ?!, ?, ??) y comentarios al avanzar}
translate S SoundsSoundDisabled {Scid no pudo encontrar el paquete de audio de Snack al inicio.\nEl sonido está desactivado.}

# Upgrading databases:
translate S Upgrading {Actualización}
translate S ConfirmOpenNew {
Este es un formato de base de datos antiguo (Scid 3) que no puede ser abierto con Scid 4, pero ya se ha creado una versión de formato nuevo (Scid 4).

¿Quieres abrir la versión de formato nuevo de la base de datos?
}
translate S ConfirmUpgrade {
Esta es una base de datos en un formato antiguo (Scid 3). Se debe crear una versión de formato nuevo de base de datos antes de poder ser usada en Scid 4.

La actualización creará una nueva versión de la base de datos.

Esto puede tomar un tiempo, pero sólo es necesario hacerlo una vez. Puedes cancelar si toma demasiado tiempo.

¿Quieres actualizar esta base de datos ahora?
}

# Recent files options:
translate S RecentFilesMenu {Número de archivos recientes en el menú Archivo}
translate S RecentFilesExtra {Número de archivos recientes en submenú extra}

# My Player Names options:
translate S MyPlayerNamesDescription {Escriba una lista de nombres de jugadores preferidos, un nombre por cada línea. Están permitidos los comodines (por ejemplo "?" para un sólo caracter, "*" para varios caracteres).
Cada vez que carge una partida con un jugador de la lista se girará el tablero, si fuese necesario, para ver la partida desde la perspectiva del jugador.
}

# Computer Tournament:
translate S configComp {Configurar torneo}
translate S Tournament {Torneo}
translate S Available {Disponible}
translate S Selected {Seleccionado}
translate S RoundRobin {Ronda Robin}
translate S Gauntlet {Guantelete}
translate S CompGameNext {Próximo partido:}
translate S TimeperGame {Tiempo por\Juego}
translate S TimeperMove {Tiempo por movimiento}
translate S compStoreTime {Hora de tienda:}
translate S Clock {Reloj}
translate S compConcurrent {Juegos simultáneos:}
translate S compShowBoards {Mostrar tableros}
translate S compCarousel {Sistema carrusel}
translate S compSaveEval {Guardar evaluación}
translate S compCanceledGames {Juegos cancelados o agotados:}
translate S Replay {Repetición}
translate S compStart {Comenzar}
translate S compSave {Guardar después de cada juego}
translate S compStop {Deténgase después del final del acto. juego}
translate S compRunning {Torneo en curso}
translate S Restart {Reanudar}
translate S compFinished {Torneo terminado}
translate S compStopped {Torneo detenido}
translate S compForceDraw {Forzar tablas}
translate S compForceResign {Forzar abandono}
translate S compAfterMove {Después del movimiento:}
translate S compNumMoves {Número de movimientos:}
translate S compScoreLess {Puntuación <:}
translate S compScoreGreater {Puntuación >:}
translate S compRepeatReverse {Repetir al revés}

#Coach
translate S showblunderexists {Mostrar metedura de pata}
translate S showblundervalue {Mostrar valor de la metedura de pata}
translate S showscore {Mostrar marcador}
translate S coachgame {Entrenador}
translate S white {blancas}
translate S black {negras}
translate S both {ambos}
translate S configurePlayEngine {Juego versus motor}
translate S UseChessClock {Usa el reloj de ajedrez}
translate S Play {Jugar}
translate S Noblunder {Sin errores}
translate S blunder {Meteduras de pata}
translate S Noinfo {-- Sin información --}
translate S moveblunderthreshold {El movimiento es una metedura de pata si la pérdida de puntuación es mayor que }
translate S limitanalysis {Tiempo límite para análisis del motor}
translate S seconds {segundos}
translate S Abort {Abortar}
translate S Resume {Reanudar}
translate S OutOfOpening {Fuera de apertura}
translate S NotFollowedLine {Tú no sigues la línea}
translate S DoYouWantContinue {¿Quieres continuar?}
translate S CoachIsWatching {Entrenador}
translate S Ponder {Pensar siempre (el motor)}
translate S LimitELO {Limitar fuerza Elo}
translate S DubiousMovePlayedTakeBack {Movimiento dudoso, ¿quieres rectificar?}
translate S WeakMovePlayedTakeBack {Movimiento flojo, ¿quieres rectificar ?}
translate S BadMovePlayedTakeBack {Movimiento malo, ¿quieres rectificar ?}
translate S Iresign {Yo abandono}
translate S ResultSaved {Resultado guardado}
translate S yourmoveisnotgood {tu movimiento no es bueno}
translate S EndOfVar {Fin de la variante}
translate S Openingtrainer {Entrenador de aperturas}
translate S DisplayCM {Muestra posibles movimientos}
translate S DisplayCMValue {Muestra valor de posibles movimientos}
translate S DisplayOpeningStats {Muestra estadísticas}
translate S ShowReport {Muestra informe}
translate S NumberOfGoodMovesPlayed {buenos movimientos jugados}
translate S NumberOfDubiousMovesPlayed {dudosos momientos jugados}
translate S NumberOfMovesPlayedNotInRepertoire {movimientos jugados fuera de repertorio}
translate S NumberOfTimesPositionEncountered {veces encontrada la posición}
translate S PlayerBestMove  {Permite únicamente movimientos mejores}
translate S OpponentBestMove {Oponente juega mejores movimientos}
translate S OnlyFlaggedLines {Sólo líneas marcadas}
translate S resetStats {Reinicia estadísticas}
translate S Repertoiretrainingconfiguration {Configuración del repertorio de entrenamiento}
translate S Loadingrepertoire {Cargando repertorio}
translate S Movesloaded {Movimientos cargados}
translate S Repertoirenotfound {Repertorio no encontrado}
translate S Openfirstrepertoirewithtype {Abrir primero una base con icono/tipo de repertorio colocado en el lado derecho}
translate S Movenotinrepertoire {Movimiento no está en el repertorio}
translate S PositionsInRepertoire {Posiciones en repertorio}
translate S PositionsNotPlayed {Posiciones no jugadas}
translate S PositionsPlayed {Posiciones jugadas}
translate S Success {Éxitos}
translate S DubiousMoves {Movimientos dudosos}
translate S OutOfRepertoire {Fuera de repertorio}
translate S ConfigureTactics {Configurar táctica}
translate S ResetScores {Reiniciar marcadores (puntuaciones)}
translate S LoadingBase {Cargando base}
translate S Tactics {Tácticas}
translate S ShowSolution {Mostrar solución}
translate S NextExercise {Ejercicio siguiente}
translate S PrevExercise {Ejercicio anterior}
translate S StopTraining {Parar entrenamiento}
translate S Next {Siguiente}
translate S ResettingScore {Reiniciando marcador}
translate S LoadingGame {Cargando partida}
translate S MateFound {Mate encontrado}
translate S BestSolutionNotFound {¡No fue encontrada la mejor solución!}
translate S MateNotFound {Mate no encontrado}
translate S ShorterMateExists {Esiste un mate más corto}
translate S ScorePlayed {Marcador jugado}
translate S Expected {Esperado}
translate S ChooseTrainingBase {Elegir base de entrenamiento}
translate S Thinking {Pensando}
translate S AnalyzeDone {Análisis hecho}
translate S WinWonGame {Gana la partida ganada}
translate S TacticsEngineStartFail {No se pudo iniciar el motor de táctica: %s}
translate S TacticsEngineGone {El motor de táctica se ha detenido: %s}
translate S TacticsNoAssessment {El motor no dio ninguna evaluación para esta posición}
translate S Lines {Líneas}
translate S ConfigureUCIengine {Configurar motor UCI}
translate S SpecificOpening {Apertura específica}
translate S StartNewGame {Empezar partida nueva}
translate S Opening {Abriendo}
translate S StartFromCurrentPosition {Empezar desde la posición actual}
translate S ShowDigitalClock {Show digital clock}
translate S ClockFromGame {Start from the time recorded in the game}
translate S ClocksContinued {Clocks continued from the game}
translate S ClocksRestarted {Clocks restarted}
translate S FixedDepth {Profundidad fija}
translate S Nodes {Nodos} 
translate S Depth {Profundidad}
translate S Time {Tiempo} 
translate S SecondsPerMove {Segundos por movimiento}
translate S Engine {Motor}
translate S TimeMode {Modo de tiempo}
translate S TimeBonus {Tiempo + bonus}
translate S TimeMin {min}
translate S TimeSec {seg}
translate S AllExercisesDone {Todos los ejercicios hechos}
translate S FindOpeningErrors {Encontrar errores en los primeros }
translate S MarkTacticalExercises {Marca ejercicios tácticos}
translate S UseBook {Usar libro de aperturas (Book)}
translate S MultiPV {Variantes múltiples}
translate S Hash {Memoria Hash}
translate S OwnBook {Usar libro (book) del motor}
translate S BookFile {Libro de aperturas}
translate S AddScoreToShortAnnotations {Añadir puntuación para anotaciones cortas}
translate S AddScoreToAllMoves {Añade puntuación a todos los movimientos.}
translate S Export {Exportar}
translate S BookPartiallyLoaded {Libro parcialmente cargado}
# Opening names used in tacgame.tcl
translate S Reti {Apertura Reti}
translate S English {Apertura inglesa}
translate S d4Nf6Miscellaneous {1.d4 Cf6 variadas}
translate S Trompowsky {Apertura Trompowsky}
translate S Budapest {Gambito Budapest}
translate S OldIndian {Defensa india antigua}
translate S BenkoGambit {Gambito Benko}
translate S ModernBenoni {Defensa Benoni moderna}
translate S DutchDefence {Defensa holandesa}
translate S Scandinavian {Defensa escandinava}
translate S AlekhineDefence {Defensa Alekhine}
translate S Pirc {Defensa Pirc}
translate S CaroKann {Defensa Caro-Kann}
translate S CaroKannAdvance {Defensa Caro-Kann, variante del avance}
translate S Sicilian {Defensa Siciliana}
translate S SicilianAlapin {Defensa Siciliana, variante Alapin}
translate S SicilianClosed {Defensa Siciliana, variante cerrada}
translate S SicilianRauzer {Defensa Siciliana, variante Rauzer}
translate S SicilianDragon {Defensa Siciliana, variante del dragon}
translate S SicilianScheveningen {Defensa Siciliana, variante Scheveningen}
translate S SicilianNajdorf {Defensa Siciliana, Variante Najdorf}
translate S OpenGame {Apertura abierta}
translate S Vienna {Apertura Vienesa}
translate S KingsGambit {Gambito de rey}
translate S RussianGame {Partida rusa}
translate S ItalianTwoKnights {Apertura italiana, variante de los dos caballos}
translate S Spanish {Apertura española}
translate S SpanishExchange {Apertura española, variante del cambio}
translate S SpanishOpen {Apertura española}
translate S SpanishClosed {Apertura española, variante cerrada}
translate S FrenchDefence {Defensa francesa}
translate S FrenchAdvance {Defensa francesa, variante del avance}
translate S FrenchTarrasch {Defensa francesa, variante Tarrasch}
translate S FrenchWinawer {Defensa francesa, variante Winawer}
translate S FrenchExchange {Defensa francesa, variante del cambio}
translate S QueensPawn {Apertura de peón de dama}
translate S Slav {Defensa eslava}
translate S QGA {Gambito de dama aceptado}
translate S QGD {Gambito de dama declinado}
translate S QGDExchange {Gambito de dama declinado, variante del cambio}
translate S SemiSlav {Defensa semieslava del gambito de dama declinado}
translate S QGDwithBg5 {Gambito de dama declinado con Ag5}
translate S QGDOrthodox {Gambito de dama declinado, defensa ortodoxa}
translate S Grunfeld {Defensa Grünfeld}
translate S GrunfeldExchange {Variante del cambio de la defensa Grünfeld }
translate S GrunfeldRussian {Variante rusa de la defensa Grünfeld}
translate S Catalan {Catalana}
translate S CatalanOpen {Apertura catalana}
translate S CatalanClosed {Apertura catalana, variante cerrada}
translate S QueensIndian {Defensa india de dama}
translate S NimzoIndian {Apertura Nimzo-India}
translate S NimzoIndianClassical {Apertura Nimzo-India clásica}
translate S NimzoIndianRubinstein {Variante Rubinstein de la Nimzo-India}
translate S KingsIndian {India de rey}
translate S KingsIndianSamisch {Ataque Sämish de la india de rey}
translate S KingsIndianMainLine {Línea principal india de rey}

# FICS
translate S ConfigureFics {Configurar FICS}
translate S FICSGuest {Autentificación como invitado}
translate S FICSServerPort {Puerto del servidor}
translate S FICSServerAddress {Dirección IP}
translate S FICSRefresh {Refrescar}
translate S FICSTimesealPort {Puerto Timeseal}
translate S FICSSilence {Silencio}
translate S FICSOffers {Ofertas}
translate S FICSConsole {Consola}
translate S FICSGames {Partidas}
translate S FICSUnobserve {Parar vistazo de partida}
translate S FICSProfile {Muestra tu historia y perfil}
translate S FICSRelayedGames {Partidas retransmitidas}
translate S FICSFindOpponent {Buscar oponente}
translate S FICSTakeback {Retrocede}
translate S FICSTakeback2 {Retrocede 2}
translate S FICSInitTime {Tiempo inicial (min)}
translate S FICSIncrement {Incremento (seg)}
translate S FICSRatedGame {Partida valorada}
translate S FICSAutoColour {automático}
translate S FICSManualConfirm {confirma manualmente}
translate S FICSFilterFormula {Filtrar con fórmula}
translate S FICSIssueSeek {Panel de retos}
translate S FICSChallenge {Retar}
translate S FICSAccept {aceptar}
translate S FICSDecline {rechazar}
translate S FICSColour {Color}
translate S FICSSend {enviar}
translate S FICSConnect {Conectar}
translate S FICSdefaultuservars {Usa valores por defecto}
translate S FICSObserveconfirm {Quieres observar la partida}
translate S FICSpremove {Habilitar premovimiento}
translate S FICSObserve {Observar}
translate S FICSRatedGames {Juegos clasificados}
translate S FICSUnratedGames {Juegos sin clasificar}
translate S FICSRated {Clasificado}
translate S FICSUnrated {Sin clasificar}
translate S FICSRegisteredPlayer {Solo jugador registrado}
translate S FICSFreePlayer {Solo jugador gratuito}
translate S FICSNetError {Error de red\No se puede conectar}
translate S OptionsFICS {FICS}
translate S FICSTerminalColor {Color de terminal}
translate S FICSTextColor {Color del texto}

# Game review

# Correspondence Chess Dialogs:
translate S CCDlgCGeneraloptions {Opciones generales}
translate S CCDlgLoginName  {Nombre de registro:}
translate S CCDlgPassword   {Contraseña:}
translate S CCDlgShowPassword {Mostrar contraseña}

# Rotate the board (board context menu)
translate S IERotate  {Rotar}

translate S Board {Tablero}
translate S showGameInfo {Mostrar información de la partida}
translate S autoResizeBoard {Tamaño automático del tablero}
translate S DockTop {Mover arriba}
translate S DockBottom {Mover abajo}
translate S DockLeft {Mover a la izquierda}
translate S DockRight {Mover a la derecha}
translate S Undock {Ventana flotante}
translate S Dock {Acoplar}

# Switcher window
translate S AboutDatabase {Acerca de esta base de datos}
translate S ChangeIcon {Cambiar icono...}
translate S NewGameListWindow {Nueva ventana de lista de juegos}
translate S LoadatStartup {Cargar al inicio}

# Gamelist window
translate S ShowHideDB {Mostrar/Ocultar bases de datos}
translate S ChangeFilter {Cambiar filtro}
translate S ChangeLayout {Cargar/Guardar/Cambiar criterios de clasificación y diseño de columnas}
translate S ShowHideStatistic {Mostrar/Ocultar estadísticas}
translate S BoardFilter {Mostrar solo juegos que coincidan con la posición actual del tablero}
translate S CopyGameTo {Copiar juego a}
translate S FindBar {Buscar barra}
translate S FindCurrentGame {Encuentra el juego actual}
translate S DeleteGame {eliminar juego}
translate S UndeleteGame {Recuperar juego}
translate S ResetSort {Restablecer clasificación}
translate S LayoutExists {El diseño '%s' ya existe.}
translate S ConfirmDeleteLayout {¿Está seguro de que desea eliminar el diseño '%s'?}
translate S NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate S ConfirmStripGames {¿Quitar anotaciones de %d partidas seleccionadas?}

translate S ConvertNullMove {Convertir movimientos nulos en comentarios}
translate S ExportNagComments {Escribir símbolos que Lichess ignora (mejor movimiento, peor movimiento...) como comentarios}
translate S SetupBoard {Tablero de configuración}
translate S Rotate {Girar}
translate S SwitchColors {Cambiar colores}
translate S FlipBoard {Tablero giratorio}
translate S Board3D {Tablero 3D}
translate S Board3DReset {Reiniciar}
translate S Board3DResetTip {Restablecer la cámara a la vista predeterminada}
translate S Board3DZoomIn {Dar un golpe de zoom}
translate S Board3DZoomOut {Alejar}
translate S Board3DDragToRotate {Arrastrar para rotar}
translate S Board3DScrollToZoom {Desplácese para ampliar}
translate S ImportPGN {Importar juego PGN}
translate S ImportingFiles {Importar archivos PGN en}
translate S ImportingFrom {Importando desde}
translate S ImportingIn {Importar juegos en}
translate S ChessBaseDatabases {Bases de datos de ChessBase}
translate S ExportToChessBase {Exportar a ChessBase}
translate S ChessBaseExportNote {Crea una base de datos de ChessBase en formato 2CBH, que se abre en ChessBase 17 (2022) y versiones posteriores.}
translate S ExportingTo {Exportando a}
translate S Exported {Exportado}
translate S ExportLeftOut {Si se excluyen, ChessBase no puede almacenarlos: %d etiquetas, %d NAG adicionales, %d cuadrados o flechas que no sean verdes, amarillas o rojas.}
translate S ImportExportFolderTitle {Importar o exportar bases de datos}
translate S SourceFolder {Carpeta de origen:}
translate S DestinationFolder {Carpeta de destino:}
translate S KeepFolderStructure {Mantenga la estructura de carpetas}
translate S KeepFolderStructureHelp {Cada subcarpeta del origen obtiene la misma subcarpeta en el destino.}
translate S AllInOneFolder {Todo en una carpeta}
translate S AllInOneFolderHelp {Cada base de datos va directamente a la carpeta de destino; los nombres repetidos obtienen _2, _3...}
translate S ConvertFolderNote {Cada archivo .pgn, .2cbh y .cbh, incluidas las subcarpetas, se convierte en una nueva base de datos Scid (.si5). Las bases de datos que ya se encuentran en el destino no se modifican.}
translate S FolderImport {Importar: los archivos PGN y ChessBase se convierten en bases de datos Scid}
translate S FolderExport {Exportar: las bases de datos Scid se convierten en bases de datos ChessBase (2CBH)}
translate S ExportFolderNote {Cada base de datos Scid (.si5), incluidas las subcarpetas, se convierte en una nueva base de datos ChessBase (.2cbh). Las bases de datos que ya se encuentran en el destino no se modifican.}
translate S Convert {Convertir}
translate S ChooseBothFolders {Elija una carpeta de origen existente y una carpeta de destino existente.}
translate S AlreadyExistsSkipped {omitido, ya existe}
translate S CannotRemoveFile {No se pudo eliminar un archivo de base de datos parcial:}
translate S ConvertFolderDone {Bases de datos creadas: %d, omitidas: %d, fallidas: %d.}
translate S PgnAndChessBase {Archivos PGN y ChessBase}
translate S ImportErrorsWarnings {Errores/advertencias:}
translate S NoImportErrorsWarnings {sin errores ni advertencias.}
translate S UseLastTag {Usar las etiquetas del último\njuego}
translate S Random {Aleatorio}
translate S BackToMainline {Volver a la línea principal}
translate S LeaveVariant {Dejar variante}
translate S Autoplay {Reproducción automática}
translate S ShowHideCoords {Mostrar/Ocultar Coord.}
translate S ShowHideEvalBar {Mostrar/Ocultar barra de evaluación}
translate S ShowHideMaterial {Mostrar/Ocultar material}
translate S SelectMarker {Seleccionar marcador}
translate S FullScreen {Pantalla completa}
translate S FilterStatistic {Filtrar estadísticas}
translate S MakeCorrections {hacer correcciones}
translate S Surnames {Apellidos}
translate S Ambiguous {Ambiguo}

#Preferences Dialog
translate S OptionsToolbar "Barra de herramientas ventana principal"
translate S OptionsBoard "Tablero"
translate S OptionsAnalysis {Análisis}
translate S OptionsSearch {Buscar}
translate S OptionsSearchKeepAbove {Mantenga las ventanas de búsqueda encima de la ventana principal}
translate S OptionsSearchCloseAfter {Cerrar una ventana de búsqueda después de una búsqueda}
translate S OptionsMisc {Varios.}
translate S OptionsQuickFindOwnRow {Coloque la barra de búsqueda rápida en su propia fila}
translate S OptionsQuickFindOwnRowDesc {Muestre la barra de búsqueda de Búsqueda rápida en una fila separada debajo de la barra de menú en lugar de al lado de Ayuda en la barra superior.}
translate S OptionsEvalBarRange {Rango de barra de evaluación}
translate S OptionsBoardSize "Tamaño del tablero"
translate S OptionsBoardPieces "Estilo de piezas"
translate S OptionsInternationalization "Internacionalización"
translate S OptionsTablebaseDir "Seleccione hasta 4 carpetas de la tablas de finales:"

# Evaluation bar
translate S BestMoveArrow "Mejor flecha de movimiento"
translate S NewLocalEngine "+ Motor nuevo..."

# Batch Annotate
translate S BatchAnnotate {Anotar por lotes}
translate S BatchEngineSelection {Selección de motor}
translate S BatchChessEngine {Motor de ajedrez:}
translate S BatchNumberOfInstances {Número de instancias:}
translate S BatchTimePerMove {Tiempo por movimiento (seg):}
translate S BatchAnnotateBlunders {Anotar sólo errores}
translate S BatchBlunderThreshold {Umbral de error:}
translate S BatchVariationLength {Longitud de variación (movimientos):}
translate S BatchOpeningBook {Libro de apertura}
translate S BatchUseBook {Usar libro}
translate S BatchAnnotateVariations {Anotar variaciones}
translate S BatchShortAnnotations {Anotaciones cortas}
translate S BatchAddScoreToShort {Agregar puntuación a anotaciones breves}
translate S BatchClearOld {Borrar comentarios y variaciones antiguos.}
translate S BatchInitializingEngines {Inicializando motores...}
translate S BatchAnalyzingGames {Analizando juegos...}
translate S BatchProgress {Progreso de anotación por lotes}
translate S BatchComplete {¡Anotación por lotes completada!}
translate S BatchCancelled {Anotación de lote cancelada}
translate S BatchStart {Comenzar}
translate S BatchCancel {Cancelar}
translate S BatchCompleted {terminado}
translate S BatchGames {juegos}
translate S BatchProcessed {procesado}
translate S BatchUnscoredPlies {medias jugadas sin veredicto: %s}
translate S TablebaseWindow {Ventana de base de tabla}
translate S TBWinMoves {--- Movimientos ganadores ---}
translate S TBDrawMoves {--- Movimientos de dibujo ---}
translate S TBLossMoves {--- Movimientos perdedores ---}
translate S TBUnknownMoves {--- Movimientos desconocidos ---}
translate S TBNoMoves {No se encontraron movimientos legales.}
translate S TBTooMany {Demasiadas piezas. La base de mesa Lichess admite hasta 7 piezas.}
translate S TBQuerying {Consultando la API de Lichess...}
translate S TBError {Error al iniciar curl para consultar Lichess.}
translate S TBQueryError {Respuesta no válida de la API de base de tabla.}
translate S TBNotFound {Posición no encontrada en la base de tabla o error de API.}
translate S TBCategory {Categoría de puesto:}
translate S TBTrainingHidden {(Modo de entrenamiento; los resultados están ocultos)}
translate S TBRefresh {Refrescar}
translate S TBLookupTitle {Búsqueda de base de tabla}
translate S TBResultTitle {Lichess Resultado de la base de datos del final del juego}
translate S TBPosition {Posición:}
translate S TBBestMove {Mejor movimiento: %s}
translate S TBLookupFailed {No se pudo consultar la base de tablas: %s}
translate S TBEmptyResponse {La base de tabla devolvió una respuesta vacía.\n\nEsto generalmente significa que la solicitud fue bloqueada (proxy, firewall o antivirus) o que la conexión de red falló. Por favor inténtalo de nuevo.}
translate S TBUnexpectedResponse {Respuesta inesperada de la base de tabla:}
translate S TBNoCategory {No se pudo leer la respuesta de la base de tabla (sin campo de categoría):}
translate S TBWin {Esta posición es **ganadora** para %s.}
translate S TBWinDTZ {La posición se puede ganar en %s medios movimientos hasta la siguiente captura o movimiento de peón.}
translate S TBWinMate {Mate forzado en %s medios movimientos.}
translate S TBLoss {Esta posición es **perdedora** para %s (ganadora para %s).}
translate S TBLossDTZ {%s puede ganar en %s medios movimientos hasta la siguiente captura o movimiento de peón.}
translate S TBLossMate {%s tiene un mate forzado en %s medios movimientos.}
translate S TBDraw {Esta posición es un **empate** con juego perfecto.}
translate S TBCursedWin {Esta posición es una **victoria maldita** para %s.}
translate S TBCursedWinWhy {Aunque técnicamente se gana, la regla de los 50 movimientos se alcanzará antes de la conversión, a menos que el oponente cometa un error.}
translate S TBBlessedLoss {Esta posición es una **bendita pérdida** para %s.}
translate S TBBlessedLossWhy {Aunque técnicamente pierde, %s puede forzar un empate según la regla de los 50 movimientos con una defensa perfecta.}
translate S TBMaybeWin {Esta posición es una **victoria probable** para %s (análisis parcial de 8 hombres).}
translate S TBMaybeWinWhy {El análisis de la tabla está incompleto para esta posición de 8 hombres, pero los datos disponibles sugieren una posición ganadora.}
translate S TBMaybeLoss {Esta posición es una **pérdida probable** para %s (análisis parcial de 8 hombres).}
translate S TBMaybeLossWhy {El análisis de la tabla está incompleto para esta posición de 8 hombres, pero los datos disponibles sugieren una posición perdedora.}
translate S TBDistanceToConversion {Distancia a la conversión: %s medios movimientos.}
translate S TBOutsideCoverage {Esta posición está fuera de la cobertura de la tabla.}
translate S TBSyzygyWin {Esta posición es **ganadora** para %s, pero la regla de los 50 movimientos puede permitir un empate.}
translate S TBSyzygyWinWhy {La distancia de la tabla hasta la siguiente captura o movimiento de peón está redondeada, por lo que no puede determinar si la victoria llega a tiempo.}
translate S TBSyzygyLoss {Esta posición es **perdedora** para %s, pero la regla de los 50 movimientos puede permitir un empate.}
translate S TBSyzygyLossWhy {La distancia de la tabla hasta la siguiente captura o movimiento de peón está redondeada, por lo que no puede determinar si %s gana a tiempo.}

# ICCF (International Correspondence Chess Federation)
menuText S ToolsTrainICCF "Jugar en ICCF" 0 {Jugar en ICCF}
translate S ICCFTitle {Jugar en ICCF}
translate S ICCFLogin {Nombre de usuario}
translate S ICCFPassword {Contraseña}
translate S ICCFConnect {Conectar}
translate S ICCFClose {Cerrar}
translate S ICCFUpdateGames {Actualizar juegos}
translate S ICCFSendMoves {Enviar movimientos}
translate S ICCFEvaluate {Evaluar}
translate S ICCFEvaluating {Evaluando el juego %s de %s...}
translate S ICCFEvaluated {Evaluado: %s movimientos agregados, %s omitidos, %s fallidos}
translate S ICCFEvaluateNoEngine {No hay motor disponible. Primero asigne un motor al acceso directo F2 en Configurar motores.}
translate S ICCFYourMessage {Tu mensaje}
translate S ICCFGameID {Juego}
translate S ICCFOpponent {Adversario}
translate S ICCFEvent {Evento}
translate S ICCFLastMove {Último movimiento}
translate S ICCFSent {Enviado}
translate S ICCFYourMove {Tu movimiento}
translate S ICCFOfferDraw {Ofrecer tablas}
translate S ICCFResign {Renunciar}
translate S ICCFWaiting {Espera}
translate S ICCFYourTurn {Tu turno}
translate S ICCFCredentialsNeeded {Por favor ingrese su nombre de usuario y contraseña de ICCF.}
translate S ICCFUpdating {Obteniendo juegos del servidor ICCF...}
translate S ICCFGamesUpdated {Juegos: %s agregados, %s movimientos actualizados, %s al día}
translate S ICCFSendingMoves {Enviando movimientos al servidor ICCF...}
translate S ICCFMovesSent {Movimientos enviados: %s exitosos, %s fallidos}
translate S ICCFNoGamesFound {No se encontraron juegos.}
translate S ICCFFilterError {Error de filtro.}
translate S ICCFConnectionFailed {No se pudo conectar al servidor ICCF. Comprueba tu red.}
translate S ICCFAuthFailed {La autenticación falló. Verifique su nombre de usuario y contraseña.}
translate S ICCFNeedUpdate {Primero presione "Actualizar juegos" para obtener los datos del juego actual del servidor.}
translate S ICCFNoDatabase {Actualmente no hay ninguna base de datos abierta. Primero abra una base de datos.}
translate S ICCFMyTime {Mi reloj}
translate S ICCFOppTime {Reloj del oponente}
translate S ICCFDrawOffered {Tablas ofrecidas}
# LSS (Lechenicher SchachServer)
menuText S ToolsTrainLSS "Jugar en LSS" 0 {Jugar en Lechenicher SchachServer}
translate S LSSTitle {Jugar en LSS - Lechenicher SchachServer}
translate S LSSConfigure {Configurar LSS}
translate S LSSServer {Servidor LSS}
translate S LSSLogin {Nombre de usuario}
translate S LSSPassword {Contraseña}
translate S LSSConnect {Conectar}
translate S LSSClose {Cerca}
translate S LSSUpdateGames {Actualizar juegos}
translate S LSSSendMoves {Enviar movimientos}
translate S LSSEvaluate {Evaluar}
translate S LSSEvaluating {Evaluando el juego %s de %s...}
translate S LSSEvaluated {Evaluado: %s movimientos agregados, %s omitidos, %s fallidos}
translate S LSSEvaluateNoEngine {No hay motor disponible. Primero asigne un motor al acceso directo F2 en Configurar motores.}
translate S LSSGamesList {Lista de juegos}
translate S LSSOpponentMessage {Mensaje del oponente}
translate S LSSYourMessage {Tu mensaje}
translate S LSSGameID {Juego}
translate S LSSOpponent {Adversario}
translate S LSSTime {Tiempo}
translate S LSSWhiteElo {WElo}
translate S LSSBlackElo {BElo}
translate S LSSEvent {Evento}
translate S LSSLastMove {Último movimiento}
translate S LSSSent {Enviado}
translate S LSSYourMove {Tu movimiento}
translate S LSSOfferDraw {Sorteo de oferta}
translate S LSSResign {Renunciar}
translate S LSSWaiting {Espera}
translate S LSSYourTurn {Tu turno}
translate S LSSCredentialsNeeded {Por favor ingrese su nombre de usuario y contraseña de LSS.}
translate S LSSUpdating {Obteniendo juegos del servidor LSS...}
translate S LSSGamesUpdated {Juegos: %s agregados, %s movimientos actualizados, %s actualizados}
translate S LSSSendingMoves {Enviando movimientos al servidor LSS...}
translate S LSSMovesSent {Movimientos enviados: %s exitosos, %s fallidos}
translate S LSSNoGamesFound {No se encontraron juegos.}
translate S LSSFilterError {Error de filtro.}
translate S LSSConnectionFailed {No se pudo conectar al servidor LSS. Comprueba tu red.}
translate S LSSAuthFailed {La autenticación falló. Verifique su nombre de usuario y contraseña.}
translate S LSSNeedUpdate {Primero presione "Actualizar juegos" para obtener los datos del juego actual del servidor.}
translate S LSSNoDatabase {Actualmente no hay ninguna base de datos abierta. Primero abra una base de datos.}
translate S LSSGameNumber {LSS}
translate S LSSMyTime {mi tiempo}
translate S LSSOppTime {Tiempo de oportunidad}
translate S LSSDrawOffered {Sorteo ofrecido}

# RTF Export and Import
translate S RtfExportTitle {Exportar a archivo RTF}
translate S RtfExportError {Error al exportar a RTF}
translate S RtfImportTitle {Importar archivo RTF}
translate S RtfImportError {Error al importar el archivo RTF}
translate S RtfNotScidFile {Este archivo no fue exportado por scidCommunity con formato de comentario o está dañado.}
translate S RtfImportSuccess {El juego se importó correctamente a la base de datos del portapapeles.}
translate S RtfImportSuccessMulti {%d juegos importados correctamente a la base de datos del portapapeles.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate S ReviewProgressTitle {Revisar el progreso}
translate S ReviewProgressIdle {No se está ejecutando ninguna revisión}
translate S ReviewProgressGameOf {juego %s de %s}
translate S ReviewProgressEngineWindow {Ventanas del motor %s}
translate S ReviewProgressRapid {Anotación rápida}
translate S FinishGameGameChanged {el juego cambió mientras se ejecutaba Finalizar juego; no se escribió nada}
translate S FinishGameAtEnd {Finalizar el juego comienza desde el final de la línea principal; ve primero al final del juego}
# CQL search:
translate S CQLQuery {Consulta CQL}
translate S CQLQueryHint {Consulta CQL, p. ej. cql() mate o cql(:gamenumber 1 10) K. Ctrl+Intro busca.}
translate S CQLQueryEmpty {Introduzca una consulta CQL antes de buscar.}
translate S CQLSearchFailed {La búsqueda CQL ha fallado:}
translate S CQLUnreadableGames {%d partida(s) no se pudieron leer}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate S NagLimitReached {This move already carries the maximum number of annotation symbols}

translate S StackTitle {Editar pila}
translate S StackEdit {Editar pila}
translate S StackChain {Cadena}
translate S StackWholeChain {Aplicado a toda la cadena.}
translate S StackEvaluates {Se evalúa como}
translate S StackStep {Paso}
translate S StackOperator {Operador}
translate S StackGroup {Grupo}
translate S StackUngroup {Desagrupar}
translate S StackGroupNeeds {El grupo envuelve los pasos que se encuentran en la misma lista; estos están dentro de diferentes corchetes. Desagrúpalos primero.}
translate S StackMatchInverted {Partido invertido}
translate S StackNegate {Negar pila}
translate S StackApply {Aplicar y volver a ejecutar}
translate S StackInvert {Invertir}
translate S StackInvertHint {complemento del resultado anterior}
translate S StackRemoved {%s juegos eliminados}
translate S StackRemovedOne {1 juego}
translate S StackRemove {Eliminar}
translate S StackNone {No se aplica nada a toda la cadena.}
translate S StackNothing {Nada que volver a ejecutar.}
translate S StackFreeTip {Nada que volver a ejecutar: los pasos anteriores al consejo ya están ahí, en las bases de datos %s.}
translate S StackRerun {Vuelve a ejecutar %s de %s pasos en %s bases de datos.}
translate S StackReplaying {Reaplicando la pila}
translate S StackReplayingBase {Reaplicando la pila a %s}
translate S StackReapplying {Reaplicando el paso %s de %s: %s}
translate S StackEarlier {… %s antes}
translate S StackInvertLine {invertir todo ese resultado}
translate S StackRemoveLine {luego elimina los juegos %s}
translate S StackRemoveLineOne {luego elimina 1 juego}
translate S StackHeader {búsqueda de encabezado}
translate S StackPosition {Posición}
translate S StackCQL {CQL}
translate S StackTags {Etiquetas}
translate S MergedRemoveFromFilter {Quitar del filtro}

# Download Manager
translate S DmTabEngines {motores}
translate S DmTabDatabases {Bases de datos}
translate S DmTabStudies {Estudios}
translate S DmTabLocal {Local}
translate S DmTabCloud {Nube}
translate S DmTabOtherLucas {Otro (Ajedrez Lucas)}
translate S DmTabEndgames {finales}
translate S DmTabOpenings {Aperturas}
translate S DmTabMiddlegames {Mediojuegos}
translate S DmTabGameCollections {Colecciones de juegos}
translate S DmTabTournaments {Juegos de torneo}
translate S DmDetails {Detalles}
translate S DmOpenWebsite {Abrir sitio web}
translate S DmFilter {Filtrar}
translate S DmShowAvailOnly {Mostrar solo disponible}
translate S DmLoadLocalEngine {Cargar motor local...}
translate S DmOpenLocalDb {Abrir archivo local...}
translate S DmOpenLocalPgn {Abrir PGN local...}
translate S DmCloudHint {Agregue un servicio de evaluación en la nube a su lista de motores para analizar posiciones directamente dentro de la ventana del motor (F2/F3).}
translate S DmCloudEngine {Motor de nube}
translate S DmColName {Nombre}
translate S DmColVersion {Versión}
translate S DmColReleaseDate {Fecha de lanzamiento}
translate S DmColOwner {Dueño}
translate S DmColSize {Tamaño}
translate S DmColSource {Fuente}
translate S DmColStatus {Estado}
translate S DmColLucasElo {Configuración de Lucas ELO}
translate S DmColProvider {URL del proveedor}
translate S DmColType {Tipo}
translate S DmColGames {Juegos}
translate S DmColPlayers {Jugadores}
translate S DmColMethod {Método}
translate S DmColTitle {Título}
translate S DmColAuthor {Autor}
translate S DmStatusInstalled {Instalado}
translate S DmStatusAdded {Agregado}
translate S DmStatusAvailable {Disponible}
translate S DmStatusUnavailable {Indisponible}
translate S DmInstall {Instalar}
translate S DmReinstall {Reinstalar}
translate S DmRemove {Eliminar}
translate S DmAdd {Agregar}
translate S DmReady {Listo.}
translate S DmCancelling {Parada...}
translate S DmSelectItemHint {Seleccione un elemento de arriba para ver los detalles e instalarlo.}
translate S DmBrowseLichess {Explorar Lichess...}
translate S DmBrowseListudy {Explorar listaestudiar...}
translate S DmDirectImport {Importar por URL/ID o Lichess Nombre de usuario}
translate S DmStudyUrlLabel {URL/ID del estudio:}
translate S DmImportUrl {Importar}
translate S DmLichessUserLabel {Lichess Usuario:}
translate S DmFetchUser {Buscar}
translate S DmCloudAdded {Se agregó el motor de nube "%s".}
translate S DmCloudAddedMsg {El motor de nube "%s" se ha agregado a su lista de motores.

Puede abrirlo desde Herramientas > Configurar motores o directamente mediante el botón "Abrir ventana del motor".}
translate S DmEngineInstalledMsg {El motor "%s" ha sido instalado y agregado a su lista de motores.

Ubicación: %s}
translate S DmLocalEngineLoadedMsg {Cargó el motor UCI local "%s" y lo agregó a su lista de motores.

Ubicación: %s}
translate S DmRemoveConfirm {¿Eliminar "%s" de su lista de motores?}
translate S DmRemoveConfirmFiles {¿Eliminar "%s" de su lista de motores?

Haga clic en Sí para eliminar también la carpeta del motor descargado en el disco:
%s

Haga clic en No para eliminar solo el ajuste preestablecido de la lista de motores o en Cancelar para conservarlo.}
translate S DmRemoved {Se eliminó "%s".}
translate S DmRemovedFolderLeft {Se eliminó "%s" de su lista de motores, pero su carpeta no se pudo eliminar (¿el motor sigue funcionando?). Puedes eliminarlo tú mismo:
%s}
translate S DmInstallFailed {No se pudo instalar "%s":

%s}
translate S DmStudyUrlEmpty {Ingrese una URL/ID de estudio Lichess (por ejemplo, https://lichess.org/study/ZkCxh0nB) o una URL de estudio de Listudy.}
translate S DmStudyUrlInvalid {Enlace o identificación del estudio no reconocido. Pegue una URL/ID de estudio Lichess o una URL de estudio de Listudy (https://listudy.org/en/studies/...).}
translate S DmLichessUserEmpty {Ingrese un nombre de usuario Lichess para enumerar sus estudios públicos.}
translate S DmLichessUserNone {No se encontraron estudios públicos para el usuario Lichess "%s".}
translate S DmLichessUserFound {Cargado de %d estudios públicos por %s.}
translate S DmCancelCloseConfirm {Actualmente hay una descarga en curso. ¿Detenerlo y cerrar el Administrador de descargas?}
}
# end of english.tcl


############################################################
#
# Spanish tip of the day
# Machine-translated scaffold - please review and correct.

set tips(S) {
  {
    scidCommunity tiene más de 40 <a Index> páginas de ayuda </a>, y en la mayoría de las ventanas de scidCommunity, al presionar la tecla <b>F1</b> se generará la página de ayuda sobre esa ventana.
  }
  {
    Algunas ventanas de scidCommunity (por ejemplo, el área de información del juego, la base de datos <a Switcher>conmutador</a>) tienen un menú con el botón derecho del mouse. Intente presionar el botón derecho del mouse en cada ventana para ver si tiene una y qué funciones están disponibles.
  }
  {
    scidCommunity te ofrece más de una forma de ingresar movimientos de ajedrez, permitiéndote elegir la que más te convenga. Puede utilizar el mouse (con o sin sugerencia de movimiento) o el teclado (con o sin finalización de movimiento). Lea la página de ayuda <a Moves>ingresar movimientos de ajedrez</a> para obtener más detalles.
  }
  {
    Si tiene algunas bases de datos que abre con frecuencia, agregue una <a Bookmarks>marcador</a> para cada uno, y luego podrás abrirlos más rápido usando el menú de marcadores.
  }
  {
    Puede seguir los principales torneos de ajedrez en tiempo real utilizando la función <b>Open Lichess Tournament</b> en el menú <b>Archivo</b>. scidCommunity monitoreará y actualizará automáticamente los juegos en vivo por usted.
  }
  {
    Puedes ver todos los movimientos del juego actual (con variaciones y comentarios) usando la ventana <a PGN>PGN</a>. En la ventana PGN, puede ir a cualquier movimiento haciendo clic con el botón izquierdo del mouse sobre él, o usar el botón central o derecho del mouse para ver una vista previa de esa posición.
  }
  {
    Puedes copiar juegos de una base de datos a otra arrastrando y soltando con el botón izquierdo del ratón en el <a Switcher>conmutador de base de datos</a> ventana.
  }
  {
    scidCommunity puede abrir archivos PGN, incluso si están comprimidos con Gzip (con un sufijo de nombre de archivo .gz). Los archivos PGN se abren como solo lectura, por lo que si desea editar un archivo PGN en scidCommunity, cree una nueva base de datos scidCommunity y copie los juegos de archivos PGN usando el <a Switcher>conmutador de base de datos</a>.
  }
  {
    Si tiene una base de datos grande que utiliza con frecuencia con la ventana <a Tree>árbol</a>, vale la pena seleccionar <b>Rellenar archivo de caché </b> en el menú Archivo de la ventana del árbol. Esto recordará las estadísticas del árbol para muchas posiciones de apertura comunes, lo que hará que el acceso al árbol sea más rápido para la base de datos.
  }
  {
    El <a Tree>árbol</a> La ventana puede mostrarle todos los movimientos realizados desde la posición actual, pero si también desea ver todas las órdenes de movimiento que alcanzaron esta posición, puede encontrarlas generando una <a OpReport>informe de apertura</a>.
  }
  {
    Para importar rápidamente sus propios juegos desde sitios en línea, use <b>Importar mi Lichess</b> o <b>Importar mi chess.com</b> desde el menú <b>Archivo</b>. Simplemente ingrese su nombre de usuario y una fecha de inicio para descargar sus juegos con metadatos completos.
  }
  {
    En la ventana <a GameList>lista de juegos</a>, presione el botón izquierdo o derecho del mouse en el encabezado de cada columna para ajustar su ancho.
  }
  {
    Con el <a PInfo>información del jugador</a> ventana (simplemente haga clic en el nombre de cualquier jugador en el área de información del juego debajo del tablero de ajedrez de la ventana principal para abrirlo), puede configurar fácilmente el <a Searches Filter>filtrar</a> contener todos los juegos de un determinado jugador con un determinado resultado haciendo clic en cualquier valor que se muestra <red>en texto rojo</red>.
  }
  {
    A la hora de estudiar una apertura, puede resultar muy útil hacer un <a Searches Board>búsqueda de tablero</a> con el <b>peones</b> o <b>Archivos</b> opción en una posición de apertura importante, ya que esto puede revelar otras aperturas que alcanzan la misma estructura de peones.
  }
  {
    En el área de información del juego (debajo del tablero de ajedrez), puedes presionar el botón derecho del mouse para generar un menú para personalizarlo. Por ejemplo, puedes hacer que scidCommunity oculte el siguiente movimiento, lo cual es útil para entrenar jugando un juego de adivinar los movimientos.
  }
  {
    Si a menudo haces mucha base de datos <a Maintenance>mantenimiento</a> En una base de datos grande, puede realizar varios trabajos de mantenimiento a la vez utilizando el <a Maintenance Cleaner>limpiador</a>.
  }
  {
    La ventana <a PGN>PGN</a> presenta botones de acceso rápido para cargar su juego actual en <b>Lichess.org</b> o <b>Chess.com</b>. Esto le permite utilizar instantáneamente sus potentes funciones de análisis y uso compartido de motores basados ​​en la nube.
  }
  {
    Si tiene una base de datos grande donde la mayoría de los juegos tienen una Fecha de evento y desea que los juegos estén ordenados por fecha, considere <a Sorting> ordenarlos </a> por Fecha de evento, luego Evento en lugar de Fecha y luego Evento, ya que esto ayudará a mantener los juegos en el mismo torneo con diferentes fechas juntas (suponiendo que todos tengan la misma Fecha de evento, por supuesto).
  }
  {
    Antes de <a Maintenance Twins> eliminar juegos gemelos </a>, es una buena idea <a Maintenance Spellcheck> revisar la ortografía </a> su base de datos, ya que esto permitirá a scidCommunity encontrar más gemelos y marcarlos para su eliminación.
  }
  {
    <a Flags>Banderas</a> son útiles para marcar juegos en la base de datos con características que quizás quieras buscar más adelante, como estructura de peones, tácticas, etc. Puedes buscar por banderas con un <a Searches Header>búsqueda de encabezado</a>.
  }
  {
    Para encontrar los juegos más destacados (con oponentes de alto rating) que alcanzan una posición particular, abra el <a Tree>árbol</a> ventana y desde allí, abre la lista de mejores juegos. Incluso puedes restringir la lista de mejores juegos para mostrar solo juegos con un resultado particular.
  }
  {
    Utilice el botón <b>chessdb Engine Tree</b> en la ventana <a PGN>PGN</a> para consultar la base de datos en la nube <b>ChessDB.cn</b>. Contiene miles de millones de puestos preanalizados y evaluaciones informáticas para casi cualquier vacante.
  }
  {
    Una excelente manera de estudiar una apertura utilizando una gran base de datos de juegos es activar el modo de entrenamiento en la ventana <a Tree>árbol</a> y luego jugar contra la base de datos para ver qué líneas ocurren con frecuencia.
  }
  {
    Si tiene dos bases de datos abiertas y desea ver <a Tree>árbol</a> estadísticas de la primera base de datos mientras examina un juego de la segunda base de datos, simplemente presione el <b>Cerrar</b> en la ventana del árbol para bloquearlo en la primera base de datos y luego cambiar a la segunda base.
  }
  {
    El <a Tmt>buscador de torneos</a> no sólo es útil para encontrar un torneo en particular, sino que también puede usarse para ver en qué torneos ha competido un determinado jugador recientemente o explorar los mejores torneos jugados en un país en particular.
  }
  {
    Hay una serie de patrones comunes definidos en la ventana de búsqueda <a Searches Material>Material/Patrón</a> que pueden resultarle útiles para el estudio de aperturas o del medio juego.
  }
  {
    Al buscar una situación material particular en la ventana de búsqueda <a Searches Material>Material/Patrón</a>, a menudo es útil restringir la búsqueda a juegos que coincidan durante al menos algunos medios movimientos para eliminar juegos donde la situación buscada solo ocurrió brevemente.
  }
  {
    Si llega a un final con 7 piezas o menos, haga clic en el botón <b>Table Base</b> en la ventana <a PGN>PGN</a> para obtener un análisis perfecto de las tablas de finales de Lichess.
  }
  {
    Si tiene una base de datos importante que no desea alterar accidentalmente, seleccione <b>Solo lectura...</b> en el menú <b>Archivo</b> después de abrirla, o cambie sus permisos de archivo para que sean de solo lectura.
  }
  {
    Si usa XBoard o WinBoard (o algún otro programa de ajedrez que pueda copiar una posición de ajedrez en notación FEN estándar al portapapeles) y desea copiar su posición de ajedrez actual a scidCommunity, la forma más rápida y sencilla es seleccionar <b> Copiar posición </b> en el menú Archivo en XBoard/WinBoard, luego <b> Pegar tablero de inicio </b> en el menú Editar en scidCommunity.
  }
  {
    en un <a Searches Header>búsqueda de encabezado</a>, los nombres de jugador/evento/sitio/ronda no distinguen entre mayúsculas y minúsculas y coinciden en cualquier parte de un nombre. En su lugar, puede optar por realizar una búsqueda con comodines que distinga entre mayúsculas y minúsculas (donde "?" = cualquier carácter y "*" = cero o más caracteres) ingresando el texto de búsqueda "entre comillas". Por ejemplo, escriba "*BEL" (con las comillas) en el campo del sitio para buscar todos los partidos jugados en Bélgica pero no en Belgrado.
  }
  {
    Si desea corregir un movimiento en un juego sin perder todos los movimientos realizados después, abra la ventana <a Import>Importar</a>, presione el botón <b>Pegar juego actual</b>, edite el movimiento incorrecto y luego presione <b>Importar</b>.
  }
  {
    Si tiene un archivo de clasificación ECO cargado, puede ir a la posición clasificada más profunda en el juego actual con <b>Identificar apertura</b> en el menú <b>Juego</b> (atajo: Ctrl+Shift+D).
  }
  {
    Manténgase actualizado con los últimos juegos de todo el mundo usando <b> Descargar juegos TWIC </b> en el menú <b> Herramientas </b>. Descarga y abre automáticamente el último PGN semanal de <b> The Week In Chess </b>.
  }
  {
    Si desea comprobar el tamaño de un archivo o su fecha de última modificación antes de abrirlo, utilice el <a Finder>buscador de archivos</a> para abrirlo.
  }
  {
    Un <a OpReport>informe de apertura</a> Es excelente para aprender más sobre una posición en particular. Puedes ver qué tan bien puntúa, si conduce a empates cortos frecuentes y temas posicionales comunes.
  }
  {
    Puede agregar los símbolos de anotación más comunes (!, !?, +=, etc.) al movimiento o posición actual con atajos de teclado sin necesidad de usar el <a Comment>editor de comentarios</a>; por ejemplo, escriba "!" luego la tecla Retorno para agregar un "!" símbolo de anotación. Consulte la página de ayuda <a Moves>Introducción de movimientos de ajedrez </a> para obtener más detalles.
  }
  {
    Si está explorando vacantes en una base de datos con el <a Tree>árbol</a>, puedes ver una descripción general útil de qué tan bien está puntuando la apertura actual recientemente y entre los jugadores mejor calificados abriendo la ventana Estadísticas (atajo: Ctrl+I).
  }
  {
    Después de un <a Searches>buscar</a>, puedes navegar fácilmente a través de todos los juegos coincidentes manteniendo presionado <b>Control</b> y presionando el <b>Arriba</b> o <b>Abajo</b> tecla para cargar el anterior o el siguiente <a Searches Filter>filtrar</a> juego.
  }
  {
    Windows se puede acoplar marcando la entrada correspondiente en el menú de opciones. Las pestañas se pueden arrastrar y soltar de un cuaderno a otro y diseñar haciendo clic derecho en el widget de pestaña.
  }
}
