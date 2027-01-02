# catalan.tcl:
# Catalan translation for Scid
# Contributed by Natalia Pares Vives (natalia%paresvives.net)
# Date: 2009-04-07
# Version: 1

proc setLanguage_K {} {

# File menu:
menuText K File "Arxiu" 0
menuText K FileNew "Nova base..." 0 {Crea una nova base de dades Scid buida}
menuText K FileOpen "Obrir base..." 1 {Obre una base de dades Scid existent}
menuText K FileClose "Tancar base" 0 {Tanca la base de dades Scid activa}
menuText K FileFinder "Visor de fitxers" 0 {Obre la finestra del visor de fitxers}
menuText K FileBookmarks "Partides preferides" 0 {Seleccionar partides preferides (Ctrl+B)}
menuText K FileBookmarksAdd "Afegir" 0 \
  {Marca la partida i posició actual de la base de dades}
menuText K FileBookmarksFile "Arxivar" 8 \
  {Arxiva un marcador de la partida i posició actuals}
menuText K FileBookmarksEdit "Editar partides preferides..." 0 \
  {Edita els menús de les partides preferides}
menuText K FileBookmarksList "Mostrar partides preferides" 0 \
  {Mostra les carpetes preferides a una sola llista, sense submenús}
menuText K FileBookmarksSub "Mostrar partides marcades amb submenús" 0 \
  {Mostrar les carpetes preferides com submenús, no a una sola llista}
menuText K FileMaint "Manteniment" 0 \
  {Eines de manteniment de bases de dades Scid}
menuText K FileMaintWin "Finestra de manteniment" 0 \
  {Obre/tanca la finestra de manteniment de bases de dades Scid}
menuText K FileMaintCompact "Compactar base de dades..." 0 \
  {Compacta els arxius de la base de dades, treient-hi partides esborrades i noms sense utilitzar}
menuText K FileMaintClass "Classificar partides per ECO..." 24 \
  {Recalcula el codi ECO de totes les partides}
menuText K FileMaintSort "Ordenar base de dades..." 0 \
  {Ordena totes les partides de la base de dades}
menuText K FileMaintDelete "Esborrar partides duplicades..." 0 \
  {Cerca partides duplicades i les marca per ser esborrades}
menuText K FileMaintTwin "Finestra d'inspecció de duplicades" 11 \
  {Obre/actualiza la finestra d'inspecció de duplicades}
menuText K FileMaintName "Ortografia de noms" 0 {Eines d'ortografia i edició de noms}
menuText K FileMaintNameEditor "Finestra d'edició de noms" 22 \
  {Obre/tanca la finestra d'edició de noms}
menuText K FileMaintNamePlayer "Comprovació ortogràfica de noms de jugadors..." 39 \
  {Comprovació ortogràfica de jugadors fent servir un arxiu de comprovació ortogràfica}
menuText K FileMaintNameEvent "Comprovació ortogràfica de noms de torneigs..." 39 \
  {Comprovació ortogràfica de torneigs fent servir l'arxiu de comprovació ortogràfica}
menuText K FileMaintNameSite "Comprovació ortogràfica de noms de llocs..." 39 \
  {Comprovació ortogràfica de llocs fent servir l'arxiu de comprovació ortogràfica}
menuText K FileMaintNameRound "Comprovació ortogràfica de rondes..." 28 \
  {Comprovació ortogràfica de rondes fent servir l'arxiu de comprovació ortogràfica}
menuText K FileReadOnly "Només de lectura..." 5 \
  {Tracta la actual base de dades com només de lectura, prevenint canvis}
menuText K FileSwitch "Canviar de base de dades" 0 \
  {Canvia a una base de dades oberta diferent}
menuText K FileOpenLichessTournament "Torneig obert de Lichess" 0 {Baixeu i obriu jocs de transmissió del torneig Lichess en directe}
menuText K FileImportLichess "Importa la meva Lichess" 0 {Importa jocs des del teu compte de Lichess}
menuText K FileImportChessCom "Importa el meu chess.com" 0 {Importa jocs des del teu compte de chess.com}
menuText K FileExit "Sortir" 0 {Sortir de Scid}
menuText K FileMaintFixBase "Arreglar base corrupta" 0 {Intenta arreglar una base corrupta}

# Edit menu:
menuText K Edit "Editar" 0
menuText K EditAdd "Afegir variant" 0 \
  {Afegeix una variant amb aquesta jugada a la partida}
menuText K EditDelete "Esborrar variant" 0 {Esborra la variant d'aquesta jugada}
menuText K EditFirst "Convertir a primera variant" 0 \
  {Fa que una variant sigui la primera a la llista}
menuText K EditMain "Variant a línia principal" 0 \
   {Promou una variant per a que sigui la línia principal}
menuText K EditStrip "Eliminar" 2 \
  {Eliminar comentaris o variants d'aquesta partida}
menuText K EditUndo "Desfés" 0 {Desfés l'últim canvi de la partida}
menuText K EditRedo "Refés" 0 {Refés l'últim canvi de la partida}
menuText K EditStripComments "Comentaris" 0 \
  {Esborra tots els comentaris i variants d'aquesta partida}
menuText K EditStripCommentsNotAnnos "Comentaris, no anotacions" 0 \
  {Esborra els comentaris, però conserva les anotacions (NAGs) d'aquesta partida}
menuText K EditStripVars "Variants" 0 {Esborra totes les variants d'aquesta partida}
menuText K EditStripAll "Comentaris i variacions" 0 \
  {Elimina tots els comentaris, anotacions i variacions d'aquest joc}
menuText K EditStripBegin "Jugades des del començament" 1 \
  {Treu els moviments des del començament de la partida}
menuText K EditStripEnd "Jugades fins el final" 0 \
  {Treu els moviments fins al final de la partida}
menuText K EditReset "Neteja la base de treball" 0 \
  {Neteja la base de treball (clipbase) per deixar-la completament buida}
menuText K EditCopy "Copiar aquesta partida a la base de treball" 1 \
  {Copia aquesta partida a la base de treball (clipbase)}
menuText K EditPaste "Enganxar l'última partida de la base de treball" 2 \
  {Enganxa al final de la base actual la partida activa de la base de treball (clipbase)}
menuText K EditPastePGN "Enganxa el text del Clipboard com una partida PGN..." 10 \
  {Interpreta el text de la base de treball (clipbase) com una partida en notació PGN i l'enganxa}
menuText K EditNullMove "Moviment nul" 0 {Insereix un moviment nul (omet un moviment)}
menuText K EditSetup "Establir posició inicial..." 26 \
  {Inicia una posició a l'escaquer amb la posició de la partida}
menuText K EditCopyBoard "Copiar posició" 8 \
  {Copia la posició actual en notació FEN a la selecció de text (clipboard)}
menuText K EditPasteBoard "Enganxar posició inicial" 6 \
  {Posa la posició inicial des de la selecció de text actual (clipboard)}
menuText K ConfigureScid "Preferències..." 0 {Configura totes les opcions de l'SCID}

# Game menu:
menuText K Game "Partida" 0
menuText K GameNew "Nova partida" 0 \
  {Nova partida, descarta canvis de la partida actual}
menuText K GameFirst "Carregar primera partida" 7 {Carrega la primera partida filtrada}
menuText K GamePrev "Carregar partida anterior" 16 {Carrega la anterior partida filtrada}
menuText K GameReload "Recargar partida actual" 0 \
  {Torna a carregar aquesta partida, descartant qualsevol canvi introduït}
menuText K GameNext "Carregar propera partida " 7 {Carrega la propera partida filtrada}
menuText K GameLast "Carregar última partida" 9 {Carrega l'última partida filtrada}
menuText K GameRandom "Carregar partida aleatoria" 16 {Carrega aleatòriament una partida filtrada}
menuText K GameNumber "Carregar partida número..." 3 \
  {Carrega una partida posant el seu número}
menuText K GameReplace "Desar: Reemplaça la partida..." 10 \
  {Desa aquesta partida, reemplaçant-ne la versió anterior}
menuText K GameAdd "Desar: Afegir nova partida..." 9 \
  {Enregistra aquesta partida com una nova entrada a la base de dades}
menuText K GameDelete "Suprimeix el joc" 0 {Commuta la supressió de la bandera del joc actual}
menuText K GameDeepest "Identificar obertura" 1 \
  {Ves a la posició més avançada de la partida d'acord amb el llibre ECO}
menuText K GameGotoMove "Anar a la jugada número..." 6 \
  {Ves al número de jugada especificat dins la partida actual}
menuText K GameNovelty "Trobar Novetat..." 12 \
  {Cerca la primera jugada d'aquesta partida que no s'ha jugat abans}
menuText K PlayTournament "Juga al torneig..." 0 \
    {Juga un torneig de motors}

# Search Menu:
menuText K Search "Cercar" 0
menuText K SearchQuickFind "Cerca ràpida..." 0 {Cerca ordres, finestres, bases de dades, obertures, motors, preferències i ajuda}
menuText K SearchReset "Netejar el filtre" 0 \
  {Retorna el filtre a l'estat per defecte per a incloure-hi totes les partides}
menuText K SearchResetAll "Restableix els filtres a totes les bases de dades obertes" 0 {Inclou tots els jocs al filtre de cada base de dades oberta}
menuText K SearchNegate "Invertir filtre" 0 \
  {Inverteix el filtre per incloure només les partides prèviament excloses}
menuText K SearchCurrent "Posició actual..." 0 \
  {Cerca per la posició actual de l'escaquer}
menuText K SearchHeader "Metadades..." 0 \
  {Cerca per les metadades de la capçalera (jugador, torneig, etc)}
menuText K SearchMaterial "Material/Patró..." 0 \
  {Cerca posició per material o patró}
menuText K SearchMoves "Es mou..." 0 {Cerca una seqüència de moviments a la línia principal}
menuText K SearchCQL "CQL..." 0 {Cerca amb una consulta Chess Query Language}
menuText K SearchComments "Cerca comentaris..." 0 {Cerca els comentaris dels jocs al filtre actual}
menuText K SearchUsing "Fer servir arxiu de recerca..." 0 \
  {Cerca fent servir un arxiu d'opcions de recerca}

# Windows menu:
menuText K Windows "Finestres" 0
menuText K WindowsComment "Editor de comentaris" 0 \
  {Obre/tanca l'editor de comentaris}
menuText K WindowsGList "Llistat de partides" 0 \
  {Obre/tanca la  finestra de llistat de partides}
menuText K WindowsPGN "Finestra PGN" 8 \
  {Obre/tanca la finestra PGN (notació de partida)}
menuText K WindowsPList "Cercador de jugadors" 2 {Obre/tanca el cercador de jugadors}
menuText K WindowsTmt "Visor de torneigs" 9 {Obre/tanca el visor de torneigs}
menuText K WindowsSwitcher "Bescanviador de bases de dades" 0 \
  {Obre/tanca la finestra del bescanviador de bases de dades}
menuText K WindowsMaint "Finestra de manteniment" 11 \
  {Obre/tanca la finestra de manteniment}
menuText K WindowsECO "Cercador ECO" 0 {Obre/tanca la finestra del cercador ECO}
menuText K WindowsStats "Finestra d'estadístiques" 12 \
  {Obre/tanca la finestra d'estadístiques del filtre}
menuText K WindowsTree "Finestra de l'Arbre d'Obertures" 6 {Obre/tanca la finestra de l'Arbre d'Obertures (Book)}
menuText K WindowsBook "Finestra de Llibres d'Obertures" 0 {Obrir/Tancar la finestra de Llibres d'Obertures (Book)}
menuText K WindowsCorrChess "Finestra d'Escacs Postal" 0 {Obrir/Tancar la Finestra d'Escacs Postal}
menuText K WindowsGraph "Gràfic d'anàlisi" 0 {Obriu la finestra Gràfic amb els temps i les avaluacions dels moviments}
menuText K WindowsWebInterface "Interfície web" 0 {Inicieu la interfície web i obriu-la al vostre navegador web (són la vostra carpeta de bases i bases de dades utilitzades recentment)}
menuText K WindowsWebStop "Atura la interfície web" 1 {Atureu la interfície web}
menuText K WindowsPresentationBoard "Tauler de presentació" 0 {Obre/tanca una finestra només de pissarra que segueix la placa principal, per a un projector o una segona pantalla}
menuText K WindowsPresentationFreeze "Tauler de presentació de congelació" 0 {Atura/reprèn el tauler de presentació, de manera que es pugui navegar pel joc sense que el públic el vegi}
translate K PresentationFrozen {Congelat: el tauler de presentació no segueix}

menuText K WindowsEPD "Finestra EPD..." 0 {Obriu una finestra de l'editor d'EPD (fitxer de posició).}

# EPD window:
translate K EpdPasteAnal {Anàlisi de pasta}
translate K EpdSortOpcodes {Ordena els codis operatius}
translate K EpdAddPosition {Afegeix una posició}
translate K EpdFindPos {Troba la posició al joc}
translate K EpdAnalPosition {Analitza les posicions...}
translate K EpdStripOpcodes {Elimina els codis operatius...}
translate K EpdAnnotateTime {Segons per posició}
translate K EpdCountBestMoves {Compteu els millors moviments}
translate K EpdSaveLog {Desa els resultats al fitxer}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate K EpdAnalysisTitle {Anàlisi EPD}
translate K EpdAnalysisRunning {Una altra anàlisi EPD ja s'està executant.}
translate K EpdAnalysisMinTime {El temps d'anàlisi ha de ser com a mínim d'1 segon.}
translate K EpdAnalysisStartFailed {No s'ha pogut iniciar el motor d'anàlisi: %s}
translate K EpdAnalysisError {Error d'anàlisi EPD: %s}
translate K EpdAnalysisStopped {L'anàlisi es va aturar.}
translate K EpdAnalysisStopping {Aturant...}
translate K EpdEngineNotStarted {el motor no va iniciar la cerca}
translate K EpdEngineNoResult {el motor no va donar cap resultat}
translate K EpdSearchAlreadyRunning {una cerca ja s'està executant}
translate K EpdNoEngineConfigured {no hi ha cap motor configurat}
translate K EpdOnlyUci {Només s'admeten motors UCI}
translate K EpdEngineDisconnected {el motor desconnectat}
translate K EpdEngineNoAnswer {el motor no va respondre}
translate K EpdDontSave {No deseu}
translate K EpdReadOnly {només de lectura}
translate K EpdAltered {alterat}
translate K EpdNoMoves {sense moviments}
translate K positions {posicions}
translate K EpdDeleteRow {Suprimeix la fila}
translate K EpdCloseWarning {Aquest fitxer EPD s'ha alterat.\nEl voleu desar?}
translate K EpdDeletePosition {Suprimeix la posició}
translate K EpdCopyRecord {Copia el registre}
translate K EpdPasteRecord {Enganxa el registre}

# Tools menu:
menuText K Tools "Eines" 0
menuText K ToolsConfigureEngines "Configura motors" 10 {Canvia paràmetres dels diferents motors}
menuText K ToolsEngineWindow "Finestra del motor..." 0 {Obre una finestra de motor d'escacs}
menuText K ToolsCross "Quadre" 0 {Mostra el Quadre del torneig per aquesta partida}
menuText K ToolsFilterGraph "Filtre Gràfic Rel." 7 \
  {Obre/tanca la finestra del filtre gràfic per valors relatius}
menuText K ToolsAbsFilterGraph "Filtre gràfic Abs." 7 {Obrir/Tancar la finestra de filtre gràfic per valors absoluts}
menuText K ToolsOpReport "Informe d'obertura" 1 \
  {Crea un informe de l'obertura per la posició actual}
menuText K ToolsOpenBaseAsTree "Obrir base com a arbre" 0   {Obrir una base i utilitzar-la a la Finestre Arbre (Tree)}
menuText K ToolsOpenRecentBaseAsTree "Obrir base recent com a arbre" 0   {Obre una base recent i utilitzar-la a la Finestra Arbre (Tree)} 
menuText K ToolsTracker "Rastrejador de peces"  14 {Obre la finestra del rastrejador de peces}
menuText K ToolsTraining "Entrenament"  0 {Entrenament (tàctica, obertures,...}
menuText K ToolsPlayVsEngine "Juga contra el motor"  0 {Juga una partida contra un motor d'escacs}
menuText K ToolsTrainOpenings "Obertures"  0 {Entrenament amb un repertori}
menuText K ToolsTrainTactics "Tàctica"  0 {Resoldre problemes de tàctica}
menuText K ToolsTrainFindBestMove "Trobar la millor jugada"  0 {Cerca la millor jugada}
menuText K ToolsTrainFics "Jugar a Internet"  0 {Jugar a freechess.org}
menuText K ToolsEngineTournament "Torneig de motors"  0 {Comença un torneig entre motors}
menuText K ToolsTimeAnalysis "Anàlisi del temps" 0 {Mostra el gràfic del temps del rellotge per al joc actual}
menuText K ToolsBookTuning "Ajustar Llibre d'obertures" 0 {Ajustar Llibre (Book)}
menuText K ToolsCtgConvert "Convertir CTG a OBR..." 0 {Converteix un llibre ChessBase CTG en un llibre OpenBook Rich (.obr).}
menuText K ToolsOpeningBuilder "S'obre el constructor..." 0 {Afegiu al joc obert, des de la posició del tauler, les línies de repertori a estudiar}
menuText K ToolsRapidAnnotate "Anotar a partir del gràfic de puntuació" 0 {Escriu les avaluacions i anotacions del gràfic de puntuació del motor al joc actual (Ctrl+Maj+A)}
menuText K ToolsDownloadTWIC "Descarrega partides TWIC" 0 {Descarrega les partides més recents The Week In Chess (TWIC)}
menuText K ToolsConnectHardware "Connectar maquinari" 0 {Connectar maquinari extern}

menuText K ToolsPInfo "Informació del Jugador" 16 \
  {Obrir/actualitzar la finestra d'Informació del Jugador}
menuText K ToolsPlayerReport "Informe del jugador..." 3 \
  {Crea un informe sobre un jugador}
menuText K ToolsRating "Gràfic de l'Elo" 0 \
  {Gráfic del historial Elo dels jugadors de la partida actual}
menuText K ToolsExpCurrent "Exportar la partida actual" 0 \
  {Escriu la partida actual a un arxiu de text}
menuText K ToolsExpCurrentPGN "Exportar la partida a un arxiu PGN..." 33 \
  {Escriu la partida actual a un arxiu PGN}
menuText K ToolsExpCurrentHTML "Exportar la partida a un arxiu HTML..." 33 \
  {Escriu la partida actual a un arxiu HTML}
menuText K ToolsExpCurrentHTMLJS "Exportar la partida a un arxiu HTML i JavaScript..." 15 {Escriu la partida actual a un arxiu HTML i JavaScript} 
menuText K ToolsExpCurrentRTF "Exporta el joc a un fitxer RTF..." 15 \
  {Escriu el joc actual en un fitxer RTF conservant el format dels comentaris}
menuText K ToolsExpFilter "Exportar totes les partides filtrades" 1 \
  {Escriu totes les partides filtrades a un arxiu de text}
menuText K ToolsExpFilterPGN "Exportar filtre a un arxiu PGN..." 29 \
  {Escriu totes les partides filtrades a un arxiu PGN}
menuText K ToolsExpFilterHTML "Exportar filtre a un arxiu HTML..." 29 \
  {Escriu totes les partides filtrades a un arxiu HTML}
menuText K ToolsExpFilterHTMLJS "Exportar filtre a un arxiu HTML i JavaScript..." 17 {Escriu totes les partides filtrades a un arxiu HTML i JavaScript}  
menuText K ToolsExpFilterRTF "Exporta el filtre a un fitxer RTF..." 17 \
  {Escriu tots els jocs filtrats en un fitxer RTF conservant el format dels comentaris}
menuText K ToolsExpFilterCB "Exporta el filtre a ChessBase..." 17 \
  {Escriu tots els jocs filtrats en una nova base de dades de ChessBase}
menuText K ToolsImportOne "Importar una partida PGN..." 0 \
  {Importa una partida de un text PGN}
menuText K ToolsImportFile "Importar un arxiu de partides PGN..." 2 \
  {Importa partides de un arxiu PGN}
menuText K ToolsImportExportFolder "Importa/exporta una carpeta de bases de dades..." 0 \
  {Converteix cada fitxer PGN i ChessBase d'una carpeta en una base de dades Scid, o cada base de dades Scid en una de ChessBase}
menuText K DbImportLumbra "Importa Lumbra Gigabase" 7 {Importeu la Gigabase de Lumbra a una base de dades nova o oberta, saltant els jocs que ja té}
menuText K DbImportAjedrezCorr "Import Ajedrez Correspondència" 8 {Baixeu els jocs de correspondència de dades d'Ajedrez a una base de dades nova o oberta, saltant-vos els jocs que ja té}
menuText K DbImportAjedrezOTB "Importa Ajedrez OTB" 16 {Baixeu els jocs de taula d'Ajedrez Data en una base de dades nova o oberta, saltant els jocs que ja té}
menuText K DbImportMillionBase "Importa MillionBase" 7 {Baixeu MillionBase 3.45 en una base de dades nova o oberta, saltant els jocs que ja té}
menuText K ToolsDownloadManager "Gestor de descàrregues..." 0 {Motors de descàrrega, motors en núvol, bases de dades i estudis}
menuText K FileImportRTF "Importa el joc RTF..." 0 \
  {Importa un joc des d'un fitxer RTF creat per scidCommunity}
menuText K ToolsStartEngine1 "Iniciar motor 1" 0  {Iniciar motor 1}
menuText K ToolsStartEngine2 "Iniciar motor 2" 0  {Iniciar Motor 2}
menuText K ToolsCaptureBoard "Desa posició actual" 0  {Desa la posició del tauler actual com a imatge.}

# Play menu
menuText K Play "Jugar" 0
menuText K LichessPuzzles "Trencaclosques de Lichess" 0 {Resoldre trencaclosques de Lichess de manera interactiva}
menuText K Woodpecker "Mètode del picot" 0 {Tàctiques d'entrenament en cicles: el mateix conjunt, cada vegada més ràpid}

# --- Correspondence Chess
menuText K CCResign "Abandonar" 0 {Abandonar}
menuText K CCClaimDraw "Reclamar taules" 0 {Enviar un jugada i reclamar taules}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText K Options "Opcions" 0
menuText K OptionsBoardGraphics "Caselles..." 0 {Escollir textures per les caselles}
translate K OptionsBGW {Escollir textura per les caselles}
translate K OptionsBoardGraphicsText {Escollir arxiu gràfic per a les caselles blanques i negres}
menuText K OptionsBoardNames "Els meus noms..." 0 {Edita els noms amb els que pot aparèixer un jugador}
menuText K OptionsExport "Exportació" 0 {Canvia les opcions d'exportació de text}
menuText K OptionsExportPGNText "Text del fitxer PGN" 0
menuText K OptionsExportHTMLText "Text del fitxer HTML" 0
menuText K OptionsFonts "Fonts" 0 {Canvia les fonts}
menuText K OptionsFontsRegular "Habitual" 0 {Canvia la font habitual}
menuText K OptionsFontsMenu "Menú" 0 {Canvia la font del menú}
menuText K OptionsFontsSmall "Petita" 0 {Canvia a mida de font petita}
menuText K OptionsFontsTiny "Diminuta" 0 {Canvia a mida de font diminuta}
menuText K OptionsFontsFixed "Fixa" 0 {Canvia la amplada de la font a fixa}
menuText K OptionsGInfo "Informació de la partida" 0 {Informació de la partida}
menuText K OptionsLanguage "Llenguatge" 0 {Selecciona el llenguatge del programa}
menuText K OptionsMovesTranslatePieces "Tradueix nom de les peces" 0 {Tradueix la primera lletra del nom de les peces al tauler de notació}
menuText K OptionsMovesHighlightLastMove "Mostra última jugada" 0 {Ressalta l'última jugada'}
menuText K OptionsMovesHighlightLastMoveDisplay "Mostra casella" 0 {Ressalta la casella de l'última jugada}
menuText K OptionsMovesHighlightLastMoveWidth "Gruix" 0 {Gruix de línia}
menuText K OptionsMovesHighlightLastMoveColor "Color" 0 {Color de línia}
menuText K OptionsMovesHighlightLastMoveArrow "Mostra fletxa" 0 {Inclou fletxa amb ressaltat}
menuText K OptionsMovesHighlightLastMoveNag "Mostra símbols d'anotació" 0
menuText K OptionsMovesHighlightLastMoveEval "Mostra símbols d'avaluació" 0
menuText K OptionsMoves "Jugades" 0 {Opcions d'entrada de jugades}
menuText K OptionsGamelist "Llista de jocs" 0 {Opcions de llista de jocs}
menuText K OptionsMovesAnimate "Velocitat d'animació" 1 \
  {Posa el temps d'animació entre jugades}
menuText K OptionsMovesDelay "Retard de la jugada automàtica..." 0 \
  {Posa el temps de retard per la modalitat de autojugada}
menuText K OptionsMovesCoord "Entrada de jugades per coordenades" 0 \
  {Accepta entrada de jugades pel sistema de "coordenades" ("g1f3")}
menuText K OptionsMovesSuggest "Mostrar suggeriments" 20 \
  {Activa/desactiva el suggeriment de jugades}
menuText K OptionsShowVarPopup "Mostrar finestra de variants" 0 {Activar/Desactivar la finestra de variants}
menuText K OptionsRepetitionAlert "Alertes de repetició" 0 {Com anunciar una posició repetida}
menuText K OptionsRepetitionOff "Apagat" 0 {No anuncieu repeticions}
menuText K OptionsRepetitionBanner "Bandera" 0 {Mostra un bàner sense bloqueig que s'esvaeix per si sol}
menuText K OptionsRepetitionDialog "Diàleg emergent" 0 {Mostra un diàleg modal que s'ha de descartar}
translate K RepetitionTwice {Repetició doble}
translate K RepetitionThreefold {Sorteig - Repetició de 3 plecs}
menuText K OptionsMovesSpace "Afegir espai després del número de jugada" 0 {Afegir espai després del número de jugada}  
menuText K OptionsMovesEngineMoveNumbers "Mou els números a la finestra del motor" 0 {Mostra els números de moviment a les línies de la finestra del motor}
menuText K OptionsMovesLichess "Format Lichess/ChessBase per a anotacions" 0 {Utilitzeu el format Lichess/ChessBase per als marcadors quadrats i les fletxes}
menuText K OptionsMovesKey "Teclat Intel·ligent" 0 \
{Activa/desactiva la funció d'autocompletat intel·ligent de jugades amb teclat}
menuText K OptionsMovesShowVarArrows "Mostra fletxes per a les variants" 0 {Activa o desactiva la mostra de fletxes per a les variants sobre el tauler}
menuText K OptionsMovesShowEngineVariationArrows "Mostra les fletxes per a les variacions del motor" 0 {Activar/desactivar les fletxes que mostren les línies de variació del motor en mode multiPV}
menuText K OptionsMovesGlossOfDanger "Marques de perill de colors" 0 {Activa o desactiva les marques de perill de colors}
translate K OptionsGlistWheelRows {Files per ranura de roda}
translate K OptionsMovesTreeDepth {Profunditat de moviment de la finestra de l'arbre per defecte}
translate K OptionsMovesEnginePvLength {Longitud de visualització del motor PV}
translate K OptionsMovesEngineHistory {Mostra l'historial de cerca del motor}
menuText K OptionsNumbers "Format de números" 11 {Selecciona el format de números}
menuText K OptionsTheme "Tema" 0 {Canviar l'aspecte del programari}
menuText K OptionsWindows "Finestres" 0 {Opcions de finestra}
menuText K OptionsSounds "Sons" 2 {Configura el so d'anunci de les jugades}
menuText K OptionsResources "Recursos..." 0 {Tria carpetes i fitxers de recursos}
menuText K OptionsWindowsDock "Bloqueja finestres" 0 {Bloqueja i agrupa finestres}
menuText K OptionsQuickFindBar "Mostra la barra de cerca ràpida" 5 {Mostra o amaga la barra de cerca de cerca ràpida a la part superior de la finestra principal}
menuText K OptionsWindowsSaveLayout "Desar disposició" 0 {Desar disposició}
menuText K OptionsWindowsRestoreLayout "Restaurar disposició" 0 {Restaurar disposició}
menuText K OptionsResetGeometry "Restableix la geometria de la finestra" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText K OptionsLayoutDefault "1 (per defecte)" 0
menuText K OptionsWindowsShowGameInfo "Mostrar informació de la partida" 0 {Mostrar informació de la partida}
menuText K OptionsWindowsAutoLoadLayout "Auto carregar primera disposició" 0 {Autocarregar primera disposició en començar}
menuText K OptionsECO "Cargar arxiu ECO..." 7 \
  {Cargar l'arxiu de clasificació ECO}
menuText K OptionsSpell "Cargar arxiu de comprovació ortogràfica..." 2 \
  {Carga l'arxiu de comprovació ortogràfica Scid}
menuText K OptionsTable "Directori de les TB...(Taules de finals)" 19 \
  {Selecciona el directori de finals; s'utilitzaran totes les TB d'aquest directori}
menuText K OptionsRecent "Arxius recents..." 9 \
  {Canvia el nombre d'arxius recentes que es mostren al menú Arxiu}
menuText K OptionsBooksDir "Carpeta de llibres d'obertures..." 0 {Fixa la carpeta d'els llibres d'obertures (Books)}
menuText K OptionsTacticsBasesDir "Carpeta de bases de dades..." 0 {Fixa la carpeta de la base d'entrenament tàctic}
menuText K OptionsPhotosDir "Directori d'imatges..." 0 {Configura el directori base per a imatges}
menuText K OptionsThemeDir "Fitxer(s) d'aspecte:"  0 { Carrega un fitxer d'aspecte de la interfície }
translate K OptionsThemeOmarchy {Seguiu el tema Omarchy}
menuText K OptionsSave "Desar opcions" 0 \
  {Desa totes les opcions a l'arxiu $::optionsFile}
menuText K OptionsAutoSave "Autoguardar opcions en sortir" 0 \
  {Guarda automàticament totes les opcions quan es surt de Scid}

# Help menu:
menuText K Help "Ajuda" 1
menuText K HelpContents "Continguts" 0 {Mostra la pàgina de continguts del fitxer d'ajuda}
menuText K HelpIndex "Índex" 0 {Mostra la pàgina d'índex del fitxer d'ajuda}
menuText K HelpGuide "Guia ràpida" 0 {Mostra la pàgina de guia ràpida del fitxer d'ajuda}
menuText K HelpHints "Suggeriments" 1 {Mostra la pàgina de suggeriments del fitxer d'ajuda}
menuText K HelpContact "Informació de contacte" 15 \
  {Mostra la pàgina d'informació de contacte del fitxer d'ajuda}
menuText K HelpTip "Suggeriment del dia" 0 {Mostra un pràctic suggerimentent de Scid}
menuText K HelpStartup "Finestra d'inici" 0 {Mostra la finestra d'inici}
menuText K HelpAbout "Sobre l'scidCommunity" 8 {Informació al voltant de scidCommunity}
menuText K UpdateCheck "Comproveu si hi ha actualitzacions" 0 {Comproveu si hi ha una nova versió de scidCommunity}
translate K UpdateChecking "S'estan buscant actualitzacions..."
translate K UpdateUpToDate "Esteu executant la darrera versió de scidCommunity (%s)."
translate K UpdateAvailable "Hi ha disponible una nova versió de scidCommunity: %s\n\nEstàs executant %s."
translate K UpdateDownloadInstall "Descarrega i instal·la"
translate K UpdateViewRelease "Veure notes de la versió"
translate K UpdateNotNow "Ara no"
translate K UpdateCheckFailed "scidCommunity no ha pogut comprovar si hi ha actualitzacions. Comprova la teva connexió a Internet i torna-ho a provar."
translate K UpdateInstallConfirm "scidCommunity %s es baixarà i s'instal·larà.\n\nscidCommunity es tancarà quan finalitzi la descàrrega i, a continuació, executeu l'instal·lador."
translate K UpdateDownloading "S'està baixant scidCommunity %s..."
translate K UpdateDownloaded "Descarregat %s"
translate K UpdateDownloadFailed "No s'ha pogut descarregar l'actualització. Si us plau, torna-ho a provar més tard."

# Toolbar tooltips:
menuText K RotateBoard "Gira el tauler" 0 {Gira el tauler}

# Game info box popup menu:
menuText K GInfoHideNext "Ocultar següent jugada" 0
menuText K GInfoMaterial "Mostrar valor del material" 0
menuText K GInfoFEN "Mostrar FEN" 8
menuText K GInfoMarks "Mostrar caselles i fletxes de colors" 29
menuText K GInfoWrap "Dividir línies llargues" 0
menuText K GInfoFullComment "Mostrar comentaris complets" 8
menuText K GInfoPhotos "Mostrar fotografies" 5
menuText K GInfoTBNothing "TBs: res" 5
menuText K GInfoTBResult  "TBs: només resultat" 10
menuText K GInfoTBAll "TBs: resultat i millor jugada" 23
menuText K GInfoDelete "(No)Esborrar aquesta partida" 4
menuText K GInfoMark "(No)Marcar aquesta partida" 4
menuText K GInfoInformant "Configurar valors d'informació" 0

# General buttons:
translate K QuickFindShortcutHint {Ctrl+K}
translate K QuickFindCatAll {Tots}
translate K QuickFindCatCmd {Ordres}
translate K QuickFindCatWin {Windows}
translate K QuickFindCatDb {Bases de dades}
translate K QuickFindCatChess {Jocs i ECO}
translate K QuickFindCatPlay {Play & Motors}
translate K QuickFindCatPref {Preferències}
translate K QuickFindCatHelp {Ajuda}
translate K QuickFindSecCmd {Ordres i menús}
translate K QuickFindSecWin {Finestres i panells}
translate K QuickFindSecDb {Bases de dades, fitxers i adreces d'interès}
translate K QuickFindSecChess {Jocs, jugadors i obertures (ECO)}
translate K QuickFindSecPlay {Motors, joc i entrenament}
translate K QuickFindSecPref {Preferències}
translate K QuickFindSecHelp {Ajuda}
translate K QuickFindPrefixCmd {> Ordres}
translate K QuickFindPrefixWin {guanyar: Windows}
translate K QuickFindPrefixDb {db: bases de dades}
translate K QuickFindPrefixEco {eco: Obertures}
translate K QuickFindPrefixPlayer {jugador: jugadors}
translate K QuickFindPrefixGame {Joc: Jocs}
translate K QuickFindPrefixEng {eng: motors}
translate K QuickFindPrefixPref {pref: Preferències}
translate K QuickFindPrefixHelp {? Ajuda}
translate K QuickFindViewList {Llista}
translate K QuickFindViewGrid {Quadrícula}
translate K QuickFindShowMore {Mostra més (+%d)}
translate K QuickFindShowLess {Mostra menys}
translate K QuickFindSuggested {Suggerit}
translate K QuickFindScopedPrefixes {Prefixos d'abast}
translate K QuickFindRecentSearches {Cerques recents}
translate K QuickFindClearHistory {Clar}
translate K QuickFindNoHistory {No hi ha cerques recents}
translate K QuickFindNoResults {No hi ha elements coincidents}
translate K QuickFindCountAll {%d resultats}
translate K QuickFindCountTop {%d superior de %d}
translate K QuickFindEmptyHint {No s'han trobat coincidències. Proveu una altra paraula clau o canvieu de categoria.}
translate K QuickFindFooterHint {↑↓ Navega · Introdueix Obre · Filtre de pestanyes · Esc Tanca}
translate K QuickFindBadgeOpen {Obert}
translate K QuickFindFocusWindow {Focus o espectacle}
translate K QuickFindOpenWindow {Obre la finestra}
translate K QuickFindActive {Actius}
translate K QuickFindSearchGamesFmt {Cerca jocs a la base de dades actual: %s}
translate K QuickFindSearchGamesSub {Filtra la base de dades actual i obriu la llista de jocs}
translate K QuickFindUciEngine {Motor UCI · Anàlisi d'inici}
translate K QuickFindReasonPlayMode {Mode de reproducció}
translate K QuickFindReasonNotRunning {No corrent}
translate K QuickFindReasonClipbase {Clipbase}
translate K QuickFindReasonReadOnly {Només lectura}
translate K QuickFindReasonNoGame {No s'ha carregat cap joc}
translate K QuickFindReasonEmptyDb {Base de dades buida}
translate K QuickFindReasonUnavailable {No disponible}

translate K LichessOpenExplore {Lichess OpenExplore}
translate K LichessTitle {Lichess Opening Explorer}
translate K LichessApiTokenReq {Token de l'API Lichess (obligatori):}
translate K LichessDatabase {Base de dades:}
translate K LichessMasters {Mestres}
translate K LichessGames {Jocs de Lichess}
translate K LichessPlayer {Jugador}
translate K LichessNumMoves {Nombre de moviments:}
translate K LichessTopGames {Jocs principals:}
translate K LichessRecentGames {Partits recents:}
translate K LichessSinceYear {Des de l'any:}
translate K LichessUntilYear {Fins a l'any:}
translate K LichessSinceMonth {Des de (AAAA-MM):}
translate K LichessUntilMonth {Fins (AAAA-MM):}
translate K LichessTimeControls {Controls de temps}
translate K LichessRatingGroups {Grups de valoració}
translate K LichessPlayerName {Nom d'usuari del jugador:}
translate K LichessPlayerColor {Color del jugador:}
translate K LichessWhite {Blanc}
translate K LichessBlack {Negre}
translate K LichessGameModes {Modes de joc}
translate K LichessRated {Valorat}
translate K LichessCasual {Casual}
translate K LichessTokenRequired {Cal un testimoni d'API de Lichess.\n\nA partir del març de 2026, Lichess requereix un testimoni d'API per accedir a l'Opening Explorer. Introduïu el vostre testimoni al camp "Lichess API Token" de dalt.\n\nPodeu crear un testimoni a: https://lichess.org/account/oauth/token}
translate K LichessPlayerRequired {Introduïu un nom d'usuari de Lichess per a la base de dades del jugador.}
translate K LichessQuerying {Consultant l'explorador d'obertura de Lichess...}
translate K LichessFailedQuery {No s'ha pogut consultar l'explorador d'obertura de Lichess:\n%s}
translate K LichessPositionNotFound {No s'ha trobat la posició a la base de dades %s.\n\nL'API ha retornat:\n%s}
translate K LichessResultsTitle {Explorador d'obertura de Lichess - Base de dades %s}
translate K LichessSummaryInfo {Total: %s jocs |  Guanyes blanques: %s (%s%%) |  Sorteig: %s (%s%%) |  Guanyes negres: %s (%s%%)}
translate K LichessNoGamesFound {No s'han trobat jocs per a aquesta posició.}
translate K LichessMoves {Moviments:}
translate K LichessColMove {Mou-te}
translate K LichessColWhite {Blanc}
translate K LichessColDraws {Empates}
translate K LichessColBlack {Negre}
translate K LichessColTotal {Total}
translate K LichessColWinPct {Guanyador%}
translate K LichessColAvgRating {Valoració mitjana}
translate K LichessColECO {ECO}
translate K LichessColOpening {Obertura}
translate K LichessTopGamesTitle {Jocs principals:}
translate K LichessRecentGamesTitle {Jocs recents:}
translate K LichessColWinner {Guanyador}
translate K LichessColWhiteRating {Valoració W}
translate K LichessColBlackRating {B.Valoració}
translate K LichessColDate {Data}
translate K LichessLoadGameConfirm {Carregar el joc %s vs %s (ID: %s) al clipbase?}
translate K LichessLoadGameTitle {Carrega el joc}
translate K LichessFetchGameFailed {No s'ha pogut recuperar el joc %s:\n%s}
translate K LichessGameNotFound {El joc %s no s'ha trobat a Lichess.}
translate K LichessImportFailed {No s'ha pogut importar el joc:\n%s}
translate K LichessGameLoaded {El joc s'ha carregat correctament al clipbase.}

# Lichess Puzzles
translate K LichessPuzzlesTitle {Trencaclosques de Lichess}
translate K LichessPuzzlesDailyTitle {Trencaclosques diaris}
translate K LichessPuzzlesQuerying {Consultant trencaclosques de Lichess...}
translate K LichessPuzzlesFailed {No s'han pogut consultar els trencaclosques de Lichess:\n%s}
translate K LichessPuzzlesParseError {No s'han pogut analitzar les dades del trencaclosques}
translate K LichessPuzzlesLoadError {No s'ha pogut carregar la posició del trencaclosques}
translate K LichessPuzzlesSolve {El teu torn! Troba el millor moviment.}
translate K LichessPuzzlesCorrect {Bona jugada!}
translate K LichessPuzzlesWrong {Aquest no és el moviment, prova una altra cosa.}
translate K LichessPuzzlesBestMove {La millor jugada!  Segueix així...}
translate K LichessPuzzlesSolved {Trencaclosques resolt! Felicitats!}
translate K LichessPuzzlesPlaying {Resolvant trencaclosques...}
translate K LichessPuzzlesStop {Atureu-vos}
translate K LichessPuzzlesNew {Nou trencaclosques}
translate K LichessPuzzlesHint {Obteniu una pista}
translate K LichessPuzzlesViewSolution {Veure la solució}
translate K LichessPuzzlesHintMsg {Mireu la peça a %s.}
translate K LichessPuzzlesSolutionMsg {Solució:\n%s}
translate K LichessPuzzlesDifficulty {Dificultat:}
translate K LichessPuzzlesDiffEasiest {El més fàcil}
translate K LichessPuzzlesDiffEasier {Més fàcil}
translate K LichessPuzzlesDiffNormal {Normal}
translate K LichessPuzzlesDiffHarder {Més difícil}
translate K LichessPuzzlesDiffHardest {El més difícil}
translate K LichessPuzzlesColor {Juga com:}
translate K LichessPuzzlesNextColor {Color del trencaclosques següent:}
translate K LichessPuzzlesSideToMove {Lateral per moure's}
translate K LichessPuzzlesSolvedTitle {Trencaclosques resolt!}
translate K LichessPuzzlesTheme {Tema:}
translate K LichessPuzzlesMix {Barreja saludable}
translate K LichessPuzzlesId {ID del trencaclosques}
translate K LichessPuzzlesPlays {Reproduccions}
translate K LichessPuzzlesThemes {Temes}
translate K LichessPuzzlesPerf {Tipus}
translate K LichessPuzzlesClock {Rellotge}
translate K LichessPuzzlesRated {Valorat}
translate K LichessPuzzlesGame {Joc}
translate K LichessPuzzlesNoNew {No s'han trobat trencaclosques nous per a aquesta configuració.\n\nProva de canviar el tema, la dificultat o el color del trencaclosques.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate K ObuilderTitle {Constructor d'obertura}
translate K ObuilderIntro {Afegeix al joc obert, des de la posició del tauler, les línies imprescindibles per estudiar. Una base de dades de jocs ofereix els moviments: els vostres són els que trien els jugadors forts, l'oponent és el que probablement trobareu. Les avaluacions del motor del núvol Lichess les revisen i jutgen on acaba cada línia. Els moviments que ja estan en joc es mantenen.}
translate K ObuilderRepertoire {Repertori}
translate K ObuilderLevel {Cobertura}
translate K ObuilderLevelTip {Quantes de les respostes de l'oponent cobreix l'arxiu. No tria els teus moviments: l'Elo mitjà i l'estil dels teus oponents sí. Preparació ràpida: unes poques línies per mirar abans d'un partit. Club: les respostes es van trobar més sovint. Torneig: un fitxer per estudiar i jugar. Enciclopèdic: les rares respostes també. Cada opció omple els camps Avançat.}
translate K ObuilderLevelDesc_quick {Només les respostes principals, per mirar abans d'un joc: fins a %s línies, %s es mou en profunditat}
translate K ObuilderLevelDesc_club {Les respostes que trobareu més sovint: fins a %s línies, %s es mou a fons}
translate K ObuilderLevelDesc_tournament {També les respostes menys habituals, perquè pocs oponents et puguin sorprendre: fins a %s línies, %s es mou profundament}
translate K ObuilderLevelDesc_encyclopedic {Gairebé tot el que es reprodueix, les respostes rares també: fins a %s línies, %s es mou a fons}
translate K ObuilderLevel_quick {Preparació ràpida}
translate K ObuilderLevel_club {Club}
translate K ObuilderLevel_tournament {Torneig}
translate K ObuilderLevel_encyclopedic {Enciclopèdic}
translate K ObuilderCustom {Personalitzat}
translate K ObuilderOppElo {Elo mitjà dels teus oponents}
translate K ObuilderOppEloHelp {També coneixeràs jugadors més forts? Augmenta la cobertura, no l'Elo.}
translate K ObuilderOppEloTip {La valoració mitjana dels oponents que espereu: per a un esdeveniment, aquest esdeveniment és; en cas contrari el dels oponents del teu darrer any. Decideix ambdues parts. Les seves respostes es pesen en els últims jocs dels oponents a menys de 200 punts; com menys siguin, més comptarà tota la base de dades. Els teus moviments són els escollits pels jugadors d'almenys aquesta qualificació (a partir de 2400: d'almenys 2400, per sobre els jocs són massa pocs). El fitxer també s'oposa a oponents més forts: el deixen amb menys freqüència que els mitjans. 0 = cada oponent.}
translate K ObuilderStyle {Estil dels teus moviments}
translate K ObuilderStyle_main {Línies principals}
translate K ObuilderStyleDesc_main {Els moviments que més juguen els jugadors forts}
translate K ObuilderStyleTip_main {A cada un dels teus moviments, el jugat amb més freqüència en els jocs en què el teu equip està classificat com a mínim amb l'Elo del teu oponent (Avançat: Elo mínim per als meus moviments).}
translate K ObuilderStyle_trending {Tendència}
translate K ObuilderStyleDesc_trending {Quins jugadors forts trien més en els últims anys}
translate K ObuilderStyleTip_trending {El moviment amb la quota més alta entre els jocs de jugadors forts dels últims anys (Avançat: Darrers anys).}
translate K ObuilderStyle_sidelines {Línies laterals}
translate K ObuilderStyleDesc_sidelines {Moviments menys jugats però sòlids: sorprenen al rival}
translate K ObuilderStyleTip_sidelines {Un moviment amb un 2-15% dels jocs que és almenys tan bo com el moviment principal: per l'avaluació del núvol (dins d'un 0,3 del millor) quan n'hi ha un, en cas contrari un verd o ! /!? moviment de llibre, sinó una puntuació corregida pel nombre de jocs i un rendiment tan alt.}
translate K ObuilderStyle_sharp {Afilat}
translate K ObuilderStyleDesc_sharp {Posicions complexes i resultats decisius}
translate K ObuilderStyleTip_sharp {Pocs empats i una puntuació d'almenys el 45 %; els reis enrocats en ales oposades compten al seu favor.}
translate K ObuilderStyle_gambits {Gàmbits}
translate K ObuilderStyleDesc_gambits {Material donat per a la iniciativa i el desenvolupament}
translate K ObuilderStyleTip_gambits {Al llarg de la continuació més jugada, el teu costat és com a mínim un peó cap avall en uns quants mitges moviments; encara ha de puntuar almenys un 42 % i, amb l'avaluació del núvol, no ser pitjor que un -0,7.}
translate K ObuilderStyle_solid {Sòlid}
translate K ObuilderStyleDesc_solid {Posicions tranquil·les, intercanvis i poc risc}
translate K ObuilderStyleTip_solid {Molts empats, una puntuació d'almenys un 48 % i peces intercanviades en poques mitges jugades.}
translate K ObuilderStyleFallback {A les posicions %s l'estil no va trobar cap moviment: les línies principals s'hi van utilitzar.}
translate K ObuilderSources {Fonts}
translate K ObuilderDatabase {Base de dades de referència}
translate K ObuilderDatabaseTip {Els jocs dels quals provenen les estadístiques. Primer s'escull la base de dades d'una finestra d'arbre oberta.}
translate K ObuilderDatabaseHelp {Essencial: cada moviment i percentatge prové dels seus jocs. Com més gran i més recent, millor.}
translate K ObuilderBook {Llibre}
translate K ObuilderBookTip {Un llibre OpenBook Rich (.obr) jutja els moviments: vermell i ? /?! mai es trien els, verds i ! /!? compten com a so per a Sidelines. Qualsevol llibre, també Polyglot (.bin), ofereix el vostre últim moviment d'una línia on la base de dades no té jocs.}
translate K ObuilderNoBook {Cap llibre}
translate K ObuilderOtherBook {Altres...}
translate K ObuilderNoBookHint {Els jocs i l'avaluació del núvol decideixen sols. El millor és un llibre ChessBase .ctg, que marca els moviments bons i dolents (Eines: Convertir CTG a OBR); sense cap, Elo2400.bin ve amb el programa.}
translate K ObuilderObrHint {Els moviments que marca com a dolents mai s'escullen, els que marca com a bons compten com a línies laterals sonores.}
translate K ObuilderBinHint {Acaba una línia on la base de dades no té jocs: Elo2400.bin amb el que van triar els jugadors de més de 2400. El millor és un llibre ChessBase .ctg, que també marca els moviments bons i dolents: Eines: Converteix CTG a OBR.}
translate K ObuilderBookMove {llibre}
translate K ObuilderCloudEval {Avaluació del núvol Lichess}
translate K ObuilderCloudEvalHelp {L'opinió d'un motor sobre les línies laterals, els gambitos i el final de cada línia. Les posicions (FEN) s'envien a lichess.org.}
translate K ObuilderCloudEvalTip {Gratuït i sense compte. S'utilitza per a la qualitat de Sidelines and Gambits, un símbol d'avaluació al final de cada línia i el teu darrer moviment on la base de dades no té jocs. Sovint falten les posicions profundes; sense xarxa, el fitxer es crea de totes maneres.}
translate K ObuilderEvalDown {Lichess no va respondre: el fitxer es va crear sense l'avaluació del núvol.}
translate K ObuilderEvalMove {avaluació del núvol}
translate K ObuilderReplyStats {Escriu amb quina freqüència es reprodueix cada resposta}
translate K ObuilderReplyStatsHelp {Només quan l'oponent té més d'una resposta, per exemple: 3.Bc4 {Cf6 52%, Bc5 43% (52919 jocs)}}
translate K ObuilderReplyStatsTip {Un comentari abans de les respostes us indica d'un cop d'ull amb quina freqüència es reprodueix cadascuna. Els números són els de tota la base de dades el dia de la compilació, com a la finestra Arbre; l'ordre és el de les línies, primer les respostes més probables avui dels teus oponents (vegeu el seu Elo): una que ha superat una resposta jugada més en el passat diu "recentment per davant". Desactiveu-lo per obtenir una notació més neta, per exemple, si el fitxer anirà a una màscara.}
translate K ObuilderAdvanced {Avançat}
translate K ObuilderOpt_pCutoff {Llindar de probabilitat}
translate K ObuilderOptHelp_pCutoff {La resposta d'un oponent només s'inclou si almenys aquesta part dels jocs des de la posició inicial arriba a aquesta. Baix = fitxer més gran.}
translate K ObuilderOptTip_pCutoff {La quota només compta amb les eleccions de l'oponent: els teus propis moviments no la redueixen. El valor de la preparació ràpida ofereix unes quantes línies curtes, el torneig és un fitxer del jugador del torneig.}
translate K ObuilderOpt_minGames {Jocs mínims}
translate K ObuilderOptHelp_minGames {No entra una resposta jugada en menys partides: massa poques per diferenciar un hàbit de l'atzar.}
translate K ObuilderOptTip_minGames {Comptada a tota la base de dades de referència. La resposta més jugada és l'excepció: la línia continua amb ella fins als jocs mínims per als teus moviments.}
translate K ObuilderOpt_minGamesMine {Jocs mínims per als teus moviments}
translate K ObuilderOptHelp_minGamesMine {Un dels teus moviments és candidat només si jugadors forts l'han jugat almenys tantes vegades. Amb menys jocs una línia s'atura.}
translate K ObuilderOptTip_minGamesMine {Si no hi arriba cap moviment entre les partides dels jugadors forts, s'utilitzen totes les partides de la base de dades.}
translate K ObuilderOpt_maxPly {Màxima profunditat}
translate K ObuilderOptHelp_maxPly {Mitges moviments més enllà de la posició inicial.}
translate K ObuilderOptTip_maxPly {Una línia que s'atura en el teu torn encara rep el teu moviment al final.}
translate K ObuilderOpt_maxLines {Línies màximes}
translate K ObuilderOptHelp_maxLines {Un límit al nombre de línies: es mantenen les més probables.}
translate K ObuilderOptTip_maxLines {Les línies es creixen primer des de la posició més probable, de manera que la tapa talla les més rares allà on estiguin.}
translate K ObuilderOpt_maxReplies {Respostes per posició}
translate K ObuilderOptHelp_maxReplies {Quants oponents respon com a màxim per a cada posició.}
translate K ObuilderOptTip_maxReplies {Les respostes més jugades són les primeres.}
translate K ObuilderOpt_myAlternatives {Les teves alternatives}
translate K ObuilderOptHelp_myAlternatives {Segones opcions per al teu costat, al costat del teu moviment principal.}
translate K ObuilderOptTip_myAlternatives {0 = només un moviment. Una alternativa comença amb la seva probabilitat multiplicada pel pes de sota, de manera que les seves línies són més curtes.}
translate K ObuilderOpt_altFactor {Pes de les alternatives}
translate K ObuilderOptHelp_altFactor {Entre 0 i 1: com més baix, més curtes són les línies de les vostres segones opcions.}
translate K ObuilderOptTip_altFactor {La probabilitat d'una alternativa és la probabilitat de la posició multiplicada per aquest pes.}
translate K ObuilderOpt_theoryElo {Elo mínim per als meus moviments}
translate K ObuilderOptHelp_theoryElo {Els teus moviments s'escullen entre els jocs dels jugadors que tinguin almenys aquesta puntuació. 0 = Elo dels teus oponents.}
translate K ObuilderOptTip_theoryElo {Amb 0 segueix l'Elo mitjà dels teus oponents, fins a 2400. Escriu un número per aprendre dels jugadors més forts que els que coneixes.}
translate K ObuilderOpt_trendYears {Darrers anys}
translate K ObuilderOptHelp_trendYears {Quants anys recents compten com a actuals, per a les respostes de l'oponent i per a l'estil Trending.}
translate K ObuilderOptTip_trendYears {Comptat enrere des de l'any en curs. Les modes canvien: una resposta habitual de fa vint anys potser difícilment es compleix avui.}
translate K ObuilderOpt_modelGames {Jocs de maquetes}
translate K ObuilderOptHelp_modelGames {Acaba cada línia amb un joc del qual aprendre, guanyat pel teu costat (un empat on cap victòria val molt).}
translate K ObuilderOptTip_modelGames {Es prefereixen jugadors forts, sobretot al teu costat i davant un rival no molt més feble, i els últims anys. Un partit perdut mai es mostra.}
translate K ObuilderOpt_extendMain {Continuar línies}
translate K ObuilderOptHelp_extendMain {Per sota del llindar, una línia continua amb la resposta més reproduïda en lloc d'aturar-se.}
translate K ObuilderOpt_extendFloor {Fins on continuen les línies}
translate K ObuilderOptHelp_extendFloor {Una línia passa per sota del llindar mentre que la seva probabilitat és almenys aquesta part del llindar.}
translate K ObuilderOptTip_extendFloor {Les línies rares comencen més a prop i acaben abans que les principals. Major = línies més curtes; 0 = fins a la profunditat màxima.}
translate K ObuilderOptTip_extendMain {Aleshores, el llindar decideix on es ramifica el fitxer; les línies continuen una estona, com més probables són.}
translate K ObuilderCriticals {Afegeix respostes rares però perilloses}
translate K ObuilderCriticalsHelp {Paranys, moviments que la teva resposta natural no gestiona, errors a castigar: una línia curta, marcada "Tricky" o "Mistake"}
translate K ObuilderCriticalsTip {Una trampa (qui la juga puntua per sobre de la seva puntuació), una resposta on la teva resposta natural falla, una resposta amb només una bona resposta o un error que val la pena castigar (una victòria ràpida i no òbvia o una posició clara). Els dos últims necessiten l'avaluació del núvol.}
translate K ObuilderCritTrap {Tricky: els seus jugadors puntuen %s Elo per sobre de la seva puntuació}
translate K ObuilderCritNatural {Tricky: el natural %s puntuacions %s%%, %s %s%%}
translate K ObuilderCritOnly {Tricky: només %s aguanta}
translate K ObuilderCritError {Error: castigar-lo (%s)}
translate K ObuilderRareLevel {Rares al teu nivell: %s%% dels jocs recents a %s-%s, %s%% de tots els jocs}
translate K ObuilderRareNow {Ara rar: %s%% dels últims partits, %s%% de tots els jocs}
translate K ObuilderStyled {Estil: %s}
translate K ObuilderRefMain {Línies principals: %s%%, %s jocs}
translate K ObuilderRefBest {El millor motor: %s, %s abans del següent moviment en profunditat %s}
translate K ObuilderRefOtb {El millor del tauler: puntua %s%% més del que prediuen les puntuacions dels jugadors, en comparació amb els altres moviments (%s jocs)}
translate K ObuilderBuild {Construir}
translate K ObuilderSearching {S'està cercant a la base de dades...}
translate K ObuilderProgress {Posicions: %s, línies: %s}
translate K ObuilderCancelled {Cancel·lat: no s'ha afegit res al joc}
translate K ObuilderMoved {El tauler va canviar durant la construcció: no es va afegir res al joc}
translate K ObuilderSummary {Ara al joc: %s línies, %s es mou, %s mig moviments profunds}
translate K ObuilderFromStart {Des de la posició inicial}
translate K ObuilderGames {%s jocs}
translate K ObuilderAhead {recentment per davant %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate K WoodpeckerTitle {Mètode del picot}
translate K WoodpeckerColName {Set}
translate K WoodpeckerColExercises {Exercicis}
translate K WoodpeckerColCycle {Cicle}
translate K WoodpeckerColProgress {Aquest cicle}
translate K WoodpeckerColLast {Última sessió}
translate K WoodpeckerColDays {Dies}
translate K WoodpeckerColTime {Temps de resolució}
translate K WoodpeckerColResults {resolt/fallit}
translate K WoodpeckerColPct {Puntuació}
translate K WoodpeckerColDate {Data}
translate K WoodpeckerColDuration {Durada}
translate K WoodpeckerColPoints {Punts}
translate K WoodpeckerNew {Nou conjunt...}
translate K WoodpeckerOpenDatabase {Obre la base de dades de trencaclosques}
translate K WoodpeckerTrain {Tren}
translate K WoodpeckerEvaluate {Avaluar...}
translate K WoodpeckerStats {Estadístiques}
translate K WoodpeckerDelete {Suprimeix}
translate K WoodpeckerContinue {Continuar (Entrar)}
translate K WoodpeckerSessionOptions {Sessió}
translate K WoodpeckerAutoPause {Pausa després de cada exercici}
translate K WoodpeckerNoIdlePause {No facis una pausa quan estiguis inactiu (el rellotge continua funcionant)}
translate K WoodpeckerPausedAfter {Pausa després de l'exercici. Passeu per la solució i, a continuació, premeu Continuar (Enter).}
translate K WoodpeckerPause {Pausa}
translate K WoodpeckerResume {Currículum}
translate K WoodpeckerEnd {Finalització de la sessió}
translate K WoodpeckerNoSets {Encara no està definit: premeu Conjunt nou per començar amb els trencaclosques inclosos amb Scid, per baixar-ne més de Lichess o per utilitzar un llibre PGN.}
translate K WoodpeckerUnrated {%d de %d els exercicis no tenen! /!! notes: avalueu el conjunt per guanyar aquestes bonificacions (les sessions anteriors també es tornen a puntuar).}
translate K WoodpeckerCycleOver {Cicle %d està completa. Descansa fins %s, llavors comença el següent cicle, amb la meitat dels dies.}
translate K WoodpeckerCycleLine {Cicle %d: %d/%d fet, %d dies prevists, data límit %s.}
translate K WoodpeckerQuotaLine {Avui: %d de %d exercicis.}
translate K WoodpeckerQuotaRaised {Esteu una mica endarrerits: l'objectiu d'avui és %d en comptes de %d.}
translate K WoodpeckerDeadlineMoved {Després del descans el termini es va avançar %d dies, a %s; l'objectiu diari és %d.}
translate K WoodpeckerOverStretch {El cicle ha assolit el doble de la durada prevista: la data límit es manté a %s i l'objectiu diari és %d.}
translate K WoodpeckerDeleteAsk {Vols suprimir el conjunt "%s" amb la seva base de dades i les seves estadístiques?}
translate K WoodpeckerNewTitle {Nou joc de picot}
translate K WoodpeckerName {Nom}
translate K WoodpeckerFromLichess {Trencaclosques de Lichess}
translate K WoodpeckerFromPuzzles {Trencaclosques inclosos amb Scid (puzles classificats Lichess)}
translate K WoodpeckerAdvanced {Avançat}
translate K WoodpeckerUseLichess {Obteniu trencaclosques de Lichess en comptes dels conjunts inclosos}
translate K WoodpeckerPicking {Triant els trencaclosques...}
translate K WoodpeckerShortAsk {Només %d de la %d els trencaclosques sol·licitats es deixen al vostre nivell entre els inclosos amb Scid.

Descarrega l'altre %d de Lichess?

No: el conjunt es crea amb els trencaclosques trobats.}
translate K WoodpeckerNoPuzzles {No queda cap trencaclosques per a aquest nivell, tema i costat.}
translate K WoodpeckerCount {Exercicis}
translate K WoodpeckerDifficulty {Dificultat}
translate K WoodpeckerTheme {Tema}
translate K WoodpeckerThemeMix {Mixt (recomanat)}
translate K WoodpeckerColor {lateral}
translate K WoodpeckerColor_both {Tots dos}
translate K WoodpeckerColor_white {Blanc}
translate K WoodpeckerColor_black {Negre}
translate K WoodpeckerToken {Fitxa de lichess}
translate K WoodpeckerFromFile {Base de dades PGN o Scid (p. ex., un llibre)}
translate K WoodpeckerFileHelp {Cada joc que parteix d'una posició de preparació es converteix en un exercici: la seva línia principal és la solució, les variacions s'ignoren. De l'autor! i!! es guarden.}
translate K WoodpeckerDays1 {Primer cicle (dies)}
translate K WoodpeckerRestDays {Descans entre cicles (dies)}
translate K WoodpeckerDaysHelp {Cada cicle posterior aconsegueix la meitat dels dies de l'anterior: l'objectiu és reduir a la meitat el temps de resolució de cada cicle.}
translate K WoodpeckerLoad {Sobre %d exercicis al dia per %d dies.}
translate K WoodpeckerLoadOneDay {Tots %d exercicis en un dia.}
translate K WoodpeckerLoadLeft {Sobre %d exercicis al dia per al %d queden dies.}
translate K WoodpeckerCircle {Cercle interior...}
translate K WoodpeckerCircleTitle {Cercle interior}
translate K WoodpeckerCircleIntro {No hi ha prou temps per a tot el conjunt? Conserva només els seus primers exercicis: es converteixen en el teu cicle, per repetir tantes vegades com vulguis, amb els dies de descans i estadístiques habituals. No s'esborra res: els altres exercicis esperen fins que decideixis què fer amb ells.}
translate K WoodpeckerCircleSize {Exercicis al cercle}
translate K WoodpeckerCircleOf {de %d}
translate K WoodpeckerCircleDaysLeft {Queden dies de cicle %d}
translate K WoodpeckerCircleDaysNext {Dies del cicle %d}
translate K WoodpeckerCircleRest {L'altre %d exercicis:}
translate K WoodpeckerCircleKeep {Mantingueu-los tancats en aquest conjunt}
translate K WoodpeckerCircleMove {Mou-los a un conjunt nou ara}
translate K WoodpeckerCircleGive {Torneu-los als trencaclosques inclosos}
translate K WoodpeckerCircleKeepHelp {Recomanat. Es queden al plató amb els seus! i!! i queden fora dels cicles. Obriu-los més tard amb Cercle interior...: després vénen després del cercle.}
translate K WoodpeckerCircleMoveHelp {Es converteixen en un conjunt propi, entrenat en el seu propi horari; aquest conjunt només manté el cercle.}
translate K WoodpeckerCircleGiveHelp {Deixen definitivament aquest conjunt i un nou conjunt els pot tornar a dibuixar. Les teves estadístiques sobre ells es mantenen.}
translate K WoodpeckerCircleOpenNow {Aquest cicle acaba el cercle, després continua amb els %d exercicis oberts. Cada cicle posterior manté aquest ordre: primer el cercle, després els altres.}
translate K WoodpeckerCircleOpenNext {Del cicle %d cada cicle té tots els exercicis %d: primer el cercle, després els oberts.}
translate K WoodpeckerCircleNewName {Nom del nou conjunt}
translate K WoodpeckerCircleStart {Comença el cercle}
translate K WoodpeckerCircleState {Aquest conjunt forma un cercle interior: el primer %d exercicis. L'altre %d estan bloquejats. Què els hauria de passar?}
translate K WoodpeckerCircleOpenHere {Obriu-los en aquest conjunt, després del cercle}
translate K WoodpeckerCircleOpenMove {Mou-los a un conjunt nou}
translate K WoodpeckerCircleOpenGive {Torneu-los als trencaclosques inclosos}
translate K WoodpeckerCircleOpen {Obert}
translate K WoodpeckerCircleGiveAsk {Donar %d exercicis de tornada als trencaclosques inclosos? Deixen definitivament aquest conjunt (les vostres estadístiques es mantenen) i un nou conjunt els pot tornar a dibuixar.}
translate K WoodpeckerCirclePart {%s, part 2}
translate K WoodpeckerCircleNote {Cercle interior: entrenes el primer %d exercicis; %d més estan bloquejats (Cercle interior... per obrir-los).}
translate K WoodpeckerCircleNone {Aquest cicle té massa pocs exercicis per a un cercle intern.}
translate K WoodpeckerCircleMoved {%d exercicis traslladats al nou conjunt "%s".}
translate K WoodpeckerDanger {Zona de perill}
translate K WoodpeckerReset {Restableix les estadístiques...}
translate K WoodpeckerResetTitle {Restableix les estadístiques}
translate K WoodpeckerResetAsk {Comença"%s" de nou del cicle 1, com si fos nou?

Les teves estadístiques fins ara (%d exercicis jugats) s'arxiven a la carpeta del conjunt, no s'esborren: "Restaurar estadístiques" les torna. Els exercicis i els seus! i!! romandre com són. S'elimina un cercle interior, de manera que el cicle torna a ser tot el conjunt.}
translate K WoodpeckerResetDo {Restableix}
translate K WoodpeckerRestore {Restaura les estadístiques de %s...}
translate K WoodpeckerRestoreAsk {Voleu recuperar les estadístiques deixades de banda a %s?}
translate K WoodpeckerRestoreSwap {Els actuals (%d exercicis jugats) es deixen de banda al seu lloc, perquè pugueu tornar enrere.}
translate K WoodpeckerCreate {Crear}
translate K WoodpeckerBadNumber {No és un número vàlid: %s}
translate K WoodpeckerNoDifficulty {Trieu almenys una dificultat i una sèrie d'exercicis.}
translate K WoodpeckerDownloading {S'estan baixant trencaclosques de Lichess...}
translate K WoodpeckerBuilding {Construint la base de dades del conjunt...}
translate K WoodpeckerCreateFailed {No s'ha pogut crear el conjunt:
%s}
translate K WoodpeckerCreated {Conjunt creat: %d exercicis.}
translate K WoodpeckerFewer {Lichess va donar %d dels %d trencaclosques demanats.}
translate K WoodpeckerNoFile {No es pot llegir %s}
translate K WoodpeckerSkipped {%d s'han omès jocs (sense posició de configuració o cap moviment).}
translate K WoodpeckerMarksIncluded {La clau es mou! i!! ja estan marcats, així que podeu començar. Encara podeu avaluar el conjunt amb el vostre propi motor des del seu menú.}
translate K WoodpeckerEvalRecommended {Ho avalueu ara amb la revisió? Molt recomanable: marca els moviments clau! i !!, que guanyen punts de bonificació. Es triga aproximadament un segon per exercici i també es pot fer més tard.}
translate K WoodpeckerLevel_easiest {El més fàcil}
translate K WoodpeckerLevel_easier {Més fàcil}
translate K WoodpeckerLevel_normal {Normal}
translate K WoodpeckerLevel_harder {Més difícil}
translate K WoodpeckerLevel_hardest {El més difícil}
translate K WoodpeckerEvalBusy {Ja està en marxa una avaluació.}
translate K WoodpeckerSomeAnnotated {Ja hi ha anotacions a %d dels %d exercicis. Completar els altres amb la revisió o sobreescriure-ho tot?}
translate K WoodpeckerComplete {Completa amb la revisió}
translate K WoodpeckerOverwrite {Sobreescriu amb la ressenya}
translate K WoodpeckerAllAnnotated {Tots els exercicis %d ja estan anotats, de manera que la revisió és opcional. Sobreescriu les notes de l'autor amb les de la ressenya?}
translate K WoodpeckerKeep {Conserveu les anotacions}
translate K WoodpeckerEvaluating {Avaluant el conjunt...}
translate K WoodpeckerEvalPhase_deep {Revisió: cerca de solucions}
translate K WoodpeckerEvalPhase_shallow {Revisió: quins moviments són evidents}
translate K WoodpeckerEvalPhase_write {Escriure les marques}
translate K WoodpeckerEvalDone {Avaluació feta: %d exercicis; %d moviments marcats! i %d marcat!!, fora de %d es mou per trobar.}
translate K WoodpeckerNoEngine {No s'ha configurat cap motor UCI (Eines > Motors).}
translate K WoodpeckerEvalAsk {Avaluar %d exercicis amb aquest motor:}
translate K WoodpeckerOtherMode {Un altre entrenament o joc és utilitzar el tauler.}
translate K WoodpeckerDatabaseBusy {La base de dades del conjunt no es pot llegir mentre un altre joc o entrenament està utilitzant el tauler. Acabeu-ho i torneu-ho a provar.}
translate K WoodpeckerDatabaseUnsaved {La base de dades del conjunt té canvis no desats. Deseu-los o descarteu-los abans de continuar.}
translate K WoodpeckerNoSlot {No hi ha espai de base de dades lliure per a la sessió: tanqueu una base de dades i torneu-ho a provar.
(%s)}
translate K WoodpeckerRestAsk {Els dies de descans s'acaben %s. Inici cicle %d de totes maneres?}
translate K WoodpeckerUnratedShort {%d els exercicis no s'avaluen: allà només compta la línia.}
translate K WoodpeckerRes1 {resolt}
translate K WoodpeckerRes2 {fracassat}
translate K WoodpeckerPaceHead {Mitjana}
translate K WoodpeckerPacePer {per exercici}
translate K WoodpeckerPaceTarget {objectiu %s s}
translate K WoodpeckerCardStreak {Ratxa}
translate K WoodpeckerCardPoints {Punts}
translate K WoodpeckerCardDeadline {Data límit}
translate K WoodpeckerStreakSub {netejar en fila}
translate K WoodpeckerPointsSub {del possible}
translate K WoodpeckerDaysLeft {queden dies}
translate K WoodpeckerExercise {Exercici %d de %d}
translate K WoodpeckerWhiteToMove {Blanc per moure's}
translate K WoodpeckerBlackToMove {Negre per moure's}
translate K WoodpeckerYourMove {El teu moviment.}
translate K WoodpeckerSolved {Solucionat!}
translate K WoodpeckerFailed {Ha fallat.}
translate K WoodpeckerPoints {+%s / %s}
translate K WoodpeckerNoMarks {(no avaluat: no! /!! bonificació encara)}
translate K WoodpeckerQuotaDone {L'objectiu d'avui assolit! Continua o acaba la sessió.}
translate K WoodpeckerSolutionShown {Passeu per la solució al tauler o a la targeta i, a continuació, premeu Intro.}
translate K WoodpeckerPaused {En pausa.}
translate K WoodpeckerAutoPaused {Pausa: sense moviment durant dos minuts. El temps fora no compta.}
translate K WoodpeckerSessionOver {Sessió acabada}
translate K WoodpeckerCycleComplete {Cicle %d completa!}
translate K WoodpeckerSumDate {Data}
translate K WoodpeckerSumDuration {Durada}
translate K WoodpeckerSumExercises {Exercicis realitzats}
translate K WoodpeckerSumPoints {%s de %s punts}
translate K WoodpeckerSumAvg {Mitjana per exercici}
translate K WoodpeckerSumQuota {L'objectiu d'avui}
translate K WoodpeckerSumCompare {Contra el cicle anterior: %d més ràpid, %d més lent, %d errors corregits, %d errors nous.}
translate K WoodpeckerSumReview {Per revisar: exercicis %s}
translate K WoodpeckerCyclesTitle {Cicles}
translate K WoodpeckerSessionsTitle {Sessions}
translate K WoodpeckerStatsNote {Els punts utilitzen les notes d'avaluació %d. Les sessions anteriors es tornen a puntuar amb les mateixes notes, de manera que els cicles es comparen de manera justa.}
translate K WoodpeckerNoData {Encara no hi ha cicle}
translate K WoodpeckerChartLegend {barres: temps de resolució puntejat: objectiu (cicle anterior reduït a la meitat)}
translate K WoodpeckerTagline {Resol el mateix conjunt una i altra vegada, cada vegada més ràpidament.}
translate K WoodpeckerExit {Abandonar la sessió}
translate K WoodpeckerMore {Més exercicis}
translate K WoodpeckerToday {Avui}
translate K WoodpeckerCycleShort {Cicle %d}
translate K WoodpeckerDaysPlanned {%d dies previstos}
translate K WoodpeckerExercisesShort {exercicis}
translate K WoodpeckerDeadline {termini %s}
translate K WoodpeckerHidden {La solució apareixerà aquí.}
translate K WoodpeckerSumCycle {Cicle}
translate K WoodpeckerTokenSave {Guardar i comprovar}
translate K WoodpeckerTokenCreate {Crear un testimoni (enigma d'abast: llegir)}
translate K WoodpeckerTokenOk {✓ Obres de testimoni: %s.}
translate K WoodpeckerTokenRating {Valoració del trencaclosques %s.}
translate K WoodpeckerTokenNoScope {Aquest testimoni no té el trencaclosques: llegiu l'abast: creeu-ne un amb l'enllaç anterior.}
translate K WoodpeckerTokenInvalid {Lichess no coneix aquest testimoni.}
translate K WoodpeckerTokenUnchecked {No s'ha pogut comprovar el testimoni (no hi ha connexió?). S'utilitzarà tal com està.}
translate K WoodpeckerTokenChecking {S'està comprovant el testimoni...}
translate K WoodpeckerTokenMissing {Sense testimoni? També funciona, amb la qualificació del trencaclosques introduïda més amunt (Lichess perfil, Trencaclosques). La descàrrega és més lenta i poden sorgir trencaclosques que ja heu resolt a Lichess; amb un testimoni és més ràpid.}
translate K WoodpeckerPreset_automatic {Automàtic (més fàcil)}
translate K WoodpeckerPreset_standard {Estàndard (recomanat)}
translate K WoodpeckerPreset_challenge {Desafiant}
translate K WoodpeckerPreset_tough {Dur (sobretot per sobre del vostre nivell)}
translate K WoodpeckerPreset_custom {Personalitzat...}
translate K WoodpeckerPresetHelp_automatic {Tàctiques majoritàriament senzilles, per veure-les alhora: el primer objectiu del llibre.}
translate K WoodpeckerPresetHelp_standard {Una quarta part més fàcil, la majoria al voltant del vostre nivell, uns quants més difícils: la proporció de les seccions Fàcil i Intermedi del llibre.}
translate K WoodpeckerPresetHelp_challenge {Al voltant i per sobre del vostre nivell, per a jugadors forts (com la secció Avançada del llibre).}
translate K WoodpeckerPresetHelp_tough {Majoritàriament molt per sobre del teu nivell, per a jugadors forts que volen estirar-se.}
translate K WoodpeckerPresetHelp_custom {Tria tu mateix la quota de cada Lichess nivell.}
translate K WoodpeckerPresetRating {Els nivells són relatius a la teva puntuació del trencaclosques Lichess (%s).}
translate K WoodpeckerPresetNoRating {Els nivells són relatius a la teva puntuació de trencaclosques Lichess.}
translate K WoodpeckerRatingAsk {La teva puntuació de trencaclosques de Lichess}
translate K WoodpeckerBadRating {Introduïu la vostra puntuació de trencaclosques Lichess (400-3200): es troba al vostre perfil Lichess, a Puzles.}
translate K WoodpeckerPresetStated {Els nivells són relatius a la puntuació que heu introduït (%s).}
translate K WoodpeckerDataDir {Carpeta de dades del mètode Woodpecker (buida: pròpia de Scid)}
translate K WoodpeckerNoDataDir {No es pot trobar la carpeta de dades de Woodpecker:\n%s\n\nLa unitat està connectada? La carpeta està configurada a Opcions > Recursos.}
translate K WoodpeckerDataDirMove {%d Els conjunts de picot es troben a la carpeta de dades anterior:\n%s\n\nEls moure a la nova?\n%s\n\nNo: la carpeta nova comença buida i els conjunts es queden on són.}
translate K WoodpeckerDataDirHasSets {La nova carpeta de dades ja conté conjunts %d (sincronitzats des d'un altre ordinador?):\n%s\n\nScid els fa servir. Els conjunts de la carpeta anterior es mantenen a:\n%s}

# Board screenshot
menuText K ToolsScreenshot "Captura de pantalla del tauler" 0 \
  {Deseu la posició actual del tauler com a imatge PNG}
translate K ScreenshotTitle {Captura de pantalla del tauler}
translate K ScreenshotFileType {Imatges PNG}
translate K ScreenshotOverwrite {Ja existeix un fitxer amb aquest nom. Sobreescriure-ho?}
translate K ScreenshotError {No s'ha pogut desar la captura de pantalla.}
translate K ScreenshotSaved {S'ha desat la captura de pantalla del tauler:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText K ToolsPublishLichessStudy "Publica el joc actual a l'estudi Lichess..." 0 \
  {Publica el joc actual com un nou capítol d'un dels teus estudis de Lichess}
translate K LichessStudyTitle {Publicar a l'estudi Lichess}
translate K LichessStudyToPublish {Per publicar: %s (un capítol per joc)}
translate K LichessStudyToken {Fitxa de Lichess:}
translate K LichessStudyCreateToken {Crear un testimoni (estudi d'àmbits: llegir i estudiar: escriure)}
translate K LichessStudySearch {Cerca estudi:}
translate K LichessStudyChapterSettings {Configuració del capítol}
translate K LichessStudyOrientation {Orientació:}
translate K LichessStudyOrientationAuto {Automàtic}
translate K LichessStudyAnalysisMode {Mode d'anàlisi:}
translate K LichessStudyModeNormal {Anàlisi normal}
translate K LichessStudyModeConceal {Amaga els propers moviments}
translate K LichessStudyModePractice {Pràctica amb ordinador}
translate K LichessStudyModeGamebook {Lliçó interactiva}
translate K LichessStudyCreateNew {O crear un nou estudi}
translate K LichessStudyName {Nom:}
translate K LichessStudyVisibility {Visibilitat:}
translate K LichessStudyVisPrivate {Privat}
translate K LichessStudyVisUnlisted {No cotitzat}
translate K LichessStudyVisPublic {Públic}
translate K LichessStudyCreateAndPublish {Crear i publicar}
translate K LichessStudyAddByLink {Estudi al qual contribuïu (enllaç):}
translate K LichessStudyUnnamed {Estudiar %s}
translate K LichessStudyAddButton {Afegeix}
translate K LichessStudyReload {Torna a carregar la llista}
translate K LichessStudyPublishButton {Publicar}
translate K LichessStudyPublishGames {Publica a l'estudi Lichess (%s)...}
translate K LichessStudyAddedByLink {afegit per enllaç}

translate K LichessStudyNeedToken {Enganxeu el vostre testimoni Lichess i premeu "Desa".}
translate K LichessStudyLoading {Carregant els teus estudis...}
translate K LichessStudyAccountStatus {Compte %s: %s estudis. Trieu-ne un i premeu "Publicar".}
translate K LichessStudyTokenInvalid {El testimoni conté caràcters no vàlids: torna a copiar-lo des de Lichess.}
translate K LichessStudySaveTokenFirst {Deseu primer el vostre testimoni Lichess.}
translate K LichessStudyChecking {Estudi de comprovació %s...}
translate K LichessStudyPickStudy {Trieu primer un estudi de la llista.}
translate K LichessStudyAddLinkPrompt {Enganxeu l'enllaç d'un estudi, p. https://lichess.org/study/AbCd1234}
translate K LichessStudyNameLength {El nom de l'estudi ha de tenir entre 2 i 100 caràcters.}
translate K LichessStudyCreating {S'està creant l'estudi "%s"...}
translate K LichessStudyCreateFailed {No s'ha pogut crear l'estudi "%s": %s\n\nNo s'ha publicat res.}
translate K LichessStudyDbClosed {La base de dades ja no està oberta.}
translate K LichessStudyTooManyGames {Tu has seleccionat %s jocs, però un estudi de Lichess aguanta com a molt %s capítols.}
translate K LichessStudyNoGame {No hi ha cap joc al tauler.\n\nPer publicar jocs d'una base de dades, seleccioneu-los a la Llista de jocs i feu servir el menú del botó dret.}
translate K LichessStudyNoUsername {No es pot llegir el nom d'usuari de la resposta de Lichess.}
translate K LichessStudyCurlNotFound {curl no trobat: cal parlar amb Lichess.}
translate K LichessStudyGameNotFound {Joc %s no trobat a la base de dades.}
translate K LichessStudyCannotRead {No es pot llegir el joc %s: %s}

translate K LichessStudyFull {l'estudi és ple: un estudi de Lichess conté com a màxim %s capítols.}
translate K LichessStudyNoAnswer {Sense resposta de Lichess: comproveu la vostra connexió a Internet.}
translate K LichessStudy401 {El testimoni no vàlid o ha caducat (401).}
translate K LichessStudy403 {Permís denegat (403): el testimoni no té els àmbits study:read/study:write o no podeu escriure en aquest estudi.}
translate K LichessStudy404 {No s'ha trobat l'estudi (404) o és privat i no en sou membre.}
translate K LichessStudy429 {Hi ha massa sol·licituds a Lichess (429): espereu un minut i torneu-ho a provar.}
translate K LichessStudyHttpError {Lichess (HTTP %s): %s}
translate K LichessStudyUnexpected {Resposta inesperada de Lichess (HTTP %s). %s}
translate K LichessStudyNetworkError {Error de xarxa: %s}

translate K LichessStudyOvfFree {"%s" només té %s capítols gratuïts de %s (el límit de Lichess), però vols publicar jocs de %s.}
translate K LichessStudyOvfFull {"%s" està ple: un estudi de Lichess conté com a màxim %s capítols.}
translate K LichessStudyOvfQuestion {%s\n\nQuè vols fer?}
translate K LichessStudyOvfFirst {Publica aquí només els primers %s jocs (%s no es publicaran)}
translate K LichessStudyOvfSplit {Publica els primers jocs %s aquí i els altres %s en un nou estudi}
translate K LichessStudyOvfAllNew {Publica tots els jocs %s en un estudi nou}
translate K LichessStudyOvfName {Nom de l'estudi nou:}

translate K LichessStudyCancelled {Publicació cancel·lada: no s'ha publicat res.}
translate K LichessStudyCheckingFree {S'estan comprovant els capítols gratuïts a "%s"...}
translate K LichessStudyPublishing {Publicació %s jocs) a "%s"...}
translate K LichessStudyGamesNotPublished {Jocs no publicats perquè l'estudi està ple: %s.}
translate K LichessStudyEmptyNew {El nou estudi "%s" es va crear però no inclou cap dels jocs (%s).}
translate K LichessStudyNothingPublished {No s'ha publicat res.%s}
translate K LichessStudyReport {Creat %s de %s capítols (%s).%s\n\nObriu l'estudi al vostre navegador?}
translate K LichessStudyReportItem {%s en "%s"}
translate K LichessStudyNoChapters {No s'ha creat cap capítol.%s}
translate K LichessStudyReports {Informes de Lichess: %s}

translate K About {Sobre}
translate K AboutConfigDir {Directori de configuració: %s}
translate K Back {Enrera}
translate K Apply {Aplicar}
translate K Browse {Mirar}
translate K Cancel {Cancel·lar}
translate K Continue {Continuar}
translate K Clear {Netejar}
translate K Close {Tancar}
translate K Contents {Continguts}
translate K Defaults {Per defecte}
translate K InvertSearch {Inverteix la cerca}
translate K Delete {Esborrar}
translate K Graph {Gràfic}
translate K Help {Ajut}
translate K Hide {Amaga}
translate K Import {Importar}
translate K Index {Ïndex}
translate K LoadGame {Cargar partida}
translate K PgnOpenInViewer {Obre al PGN Viewer}
translate K MergeGame {Incorporar partida}
translate K MergeVariation {Variació de combinació}
translate K MergeVariationIn {Combina la variació a}
translate K MergeGames {Barrejar o fusionar partides}
translate K MergeIncludeVars {Incloeu variacions i comentaris}
translate K MergeUpToMove {Fins a moure's:}
translate K MergeUnsavedGame {el joc obert, encara no desat}
translate K MergeChooseGame {Trieu el joc amb el qual voleu combinar-vos a la llista.}
translate K MergeNothingNew {Aquest joc ja té tots aquests moviments.}
translate K Preview {Vista prèvia}
translate K Revert {Retrocedir}
translate K Rename {Canvia el nom}
translate K Save {Desar}
translate K Presets {Presets}
translate K SavePreset {Desa el valor predefinit de cerca}
translate K PresetName {Nom predefinit:}
translate K Search {Cercar}
translate K Stop {Aturar}
translate K Store {Enregistrar}
translate K Update {Actualitzar}
translate K ChangeOrient {Canviar l'orientació de la finestra}
translate K ShowIcons {Mostra Icones} 
translate K None {Cap}
translate K First {Primera}
translate K Current {Actual}
translate K Last {Última}

# General messages:
translate K game {partida}
translate K games {partides}
translate K move {jugada}
translate K moves {jugades}
translate K all {tod}
translate K Yes {Sí}
translate K No {No}
translate K AreYouSure {N'estàs segur?}
translate K Both {Ambdos}
translate K King {Rei}
translate K Queen {Dama}
translate K Rook {Torre}
translate K Bishop {Alfil}
translate K Knight {Cavall}
translate K Pawn {Peó}
translate K White {Blanques}
translate K Black {Negres}
translate K Player {Jugador}
translate K Rating {Elo}
translate K RatingDiff {Diferència d'Elo (Blanques - Negres)}
translate K AverageRating {Elo promig}
translate K Event {Torneig}
translate K Site {Lloc}
translate K Country {Pais}
translate K IgnoreColors {Ignorar colors}
translate K Date {Data}
translate K EventDate {Data del torneig}
translate K Decade {Dècada}
translate K Year {Any}
translate K Month {Mes}
translate K Months {gener febrer març abril maig juny juliol agost setembre octubre novembre desembre}
translate K Days {diu dil dim dic dij div dis}
translate K YearToToday {Any fins avui}
translate K YearToTodayTooltip {Estableix la data a la d'un any abans d'avui}
translate K Result {Resultat}
translate K Round {Ronda}
translate K Length {Longitut}
translate K ECOCode {Codi ECO}
translate K ECO {ECO}
translate K Deleted {Esborrar}
translate K SearchResults {Cercar resultats}
translate K OpeningTheDatabase {Obrint base de dades}
translate K Database {Base de dades}
translate K MenuDatabaseSlot {Base %d: %s}
translate K MenuImportIntoSlot {a %d: %s}
translate K Filter {Filtre}
translate K noGames {no hi ha partides}
translate K allGames {totes les partides}
translate K empty {buida}
translate K clipbase {clipbase}
translate K score {puntuació}
translate K StartPos {Posició inicial}
translate K Total {Total}
translate K readonly {només de lectura}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate K DbDlBusy {Ja s'està important una col·lecció de jocs. Si us plau, espereu que acabi.}
translate K DbDlTarget {Posa els jocs a:}
translate K DbDlNewBase {Una nova base de dades}
translate K DbDlNoDuplicates {Els jocs que ja té una base de dades oberta (els mateixos jugadors, la data, el resultat i els moviments) s'ometen, de manera que tornar a importar més tard només afegeixen els jocs nous.}
translate K DbDlNewBaseTitle {Anomena la nova base de dades}
translate K DbDlBaseOpen {La base de dades %s està obert. Tanqueu-lo o trieu un altre nom.}
translate K DbDlConfirm {%d fitxers, %s en total, es baixaran i es descomprimiran. Desempaquetats, els jocs necessiten diverses vegades més espai lliure en disc mentre s'importen. Continuar?}
translate K DbDlDownloading {Descàrrega %s: %s de %s}
translate K DbDlDownloadingNoSize {Descàrrega %s: %s}
translate K DbDlUnpacking {Desembalatge %s...}
translate K DbDlFailed {%s no s'ha pogut descarregar:
%s}
translate K DbDlUnreachable {No s'ha pogut accedir al servidor o ja no té el fitxer.}
translate K DbDlIncomplete {La descàrrega es va aturar abans que arribés tot el fitxer.}
translate K DbDlNoDownloader {La descàrrega necessita curl o el paquet Tcl tls.}
translate K DbDlNo7z {Per desempaquetar un fitxer .7z cal 7-Zip (7zz, 7z o 7za) o bsdtar. Instal·leu-ne un o desempaqueteu el fitxer vosaltres mateixos i trieu el fitxer .pgn o .si5 que hi ha dins.}
translate K DbDlUnpackFailed {%s no s'ha pogut desempaquetar:
%s}
translate K DbDlNoGames {No s'ha trobat cap fitxer PGN ni base de dades Scid a %s.}
translate K DbDlNeedPgn {Aquest fitxer és una base de dades Scid, que només es pot convertir en una base de dades nova. Per afegir jocs a una base de dades oberta, baixa un dels fitxers PGN.}
translate K DbDlExists {%s ja existeix. Trieu un altre nom per a la nova base de dades.}
translate K DbDlLumbraBrowser {La Gigabase de Lumbra només es pot descarregar des de la seva pàgina web, que ara s'obrirà al vostre navegador.}
translate K DbDlLumbraNew {Per obtenir una base de dades nova, descarregueu "Lumbra's Gigabase OTB, si5 - Scid 5.0" (o "Online"), o un dels fitxers PGN.}
translate K DbDlLumbraUpdate {Per actualitzar la base de dades, descarregueu un fitxer PGN com ara "OTB parcial %d". Els jocs que ja té la base de dades es salten.}
translate K DbDlLumbraThenChoose {Quan hagi acabat la descàrrega, triareu el fitxer descarregat.}
translate K DbDlLumbraWaiting {Feu clic a D'acord quan s'hagi acabat la descàrrega i, a continuació, trieu el fitxer descarregat.}
translate K DbDlLumbraFiles {Fitxers Gigabase de Lumbra}
translate K DbDlChooseFile {Trieu el fitxer Gigabase de Lumbra descarregat}
translate K DbImportTwicLatest {Importa TWIC (última)}
translate K DbImportTwicCurrentYear {Importa TWIC (any actual)}
translate K DbImportTwicAll {Importa TWIC (tots els problemes)}
translate K DbDlTwicChecking {S'està comprovant l'últim problema de TWIC...}
translate K DbDlTwicProgress {S'està baixant TWIC núm.%d (%d de %d)...}
translate K DbDlTwicUnpacking {S'està desempaquetant i fusionant TWIC #%d (%d de %d)...}
translate K DbDlTwicMissing {%d de %d Els problemes de TWIC no s'han pogut baixar:
%s

Voleu importar els problemes que s'han baixat?}

# Import games (skip duplicates):
translate K ImportInto {Importa a:}
translate K ImportStripComments {Elimina els comentaris dels jocs importats}
translate K Clipbase {Clipbase}
translate K NoWritableDatabases {No hi ha bases de dades escrites obertes. Obriu o creeu una base de dades primer.}
translate K Imported {Importat}
translate K Updated {Actualitzat}
translate K Into {a}
translate K Skipped {Saltat}
translate K DuplicateGame {joc duplicat}
translate K DuplicateGames {jocs duplicats}
translate K PgnErrorsWarnings {Errors/avisos PGN:}
translate K NoPgnErrorsWarnings {sense errors ni avisos PGN.}
translate K NoPgnGameFound {El text per enganxar no conté cap joc PGN.}
translate K AddGamesConfirm {Afegeix %1$d jocs a la base de dades"%2$s"?}
translate K NoGameSelected {No hi ha cap joc seleccionat a la llista}
translate K GameCopied {El joc s'ha copiat al porta-retalls}
translate K GamesCopied {%d jocs copiats al porta-retalls}
translate K GamePasted {Joc enganxat del porta-retalls}
translate K GamesPasted {%d jocs enganxats del porta-retalls}

# Standard error messages:
translate K ErrNotOpen {La base de dades no está oberta.}
translate K ErrReadOnly {Aquesta base de dades es només de lectura; no pot ser modificada.}
translate K ErrSearchInterrupted {Recerca aturada; els resultats den ser incomplets.}
translate K ErrNoClockComments {No s'han trobat comentaris de rellotge [%clk] en aquest joc.    Afegiu hores de rellotge mitjançant la finestra de comentaris (Ctrl+E) per utilitzar aquesta funció.}
translate K WebInterfaceMissing {La interfície web (scid-web) no forma part d'aquesta instal·lació. Ve amb els paquets de llançament posteriors a la versió 5.1.4.88.}
translate K WebInterfaceFailed {La interfície web no s'ha pogut iniciar:}
translate K WebInterfaceOpenBases {Les bases de dades obertes a scidCommunity s'obren només de lectura a la interfície web. Per desar jocs des del navegador, tanqueu primer la base de dades aquí.\n\nUna base de dades oberta al navegador no es pot obrir aquí fins que la interfície web s'aturi.}
translate K WebInterfaceOpenBasesWin {Les bases de dades obertes a scidCommunity no es poden obrir a la interfície web. Per utilitzar-ne un al navegador, tanqueu-lo aquí primer.\n\nLa base de dades oberta al navegador no es pot obrir aquí fins que la interfície web s'aturi.}
translate K ErrFileInUse {Error: el fitxer ja està en ús. Tanqueu qualsevol altra aplicació que utilitzi aquesta base de dades.}

# Drag and drop
translate K DndCannotOpenUri {No es pot obrir l'URI}
translate K DndInvalidUri {URI no vàlid}
translate K DndUriRejected {URI rebutjat}
translate K DndUriRejectedDetail {Bases de dades Scid (.si5, .si4, .si3) o fitxers PGN/EPD.}
translate K DndEmptyUriList {No s'han trobat fitxers a la llista d'URI abandonada}
translate K DndOwnerDidntRespond {S'ha produït un error: el propietari de la selecció no ha respost}




# Game information:
translate K twin {doble}
translate K deleted {esborrades}
translate K comment {comentari}
translate K hidden {ocult}
translate K LastMove {Última jugada}
translate K NextMove {Seguent}
translate K GameStart {Inici de partida}
translate K LineStart {Inici de línia}
translate K GameEnd {Final de partida}
translate K LineEnd {Final de línia}

# Player information:
translate K PInfoAll {Resultats per <b>totes</b> les partides}
translate K PInfoFilter {Resultats per les partides <b>filtrades</b>}
translate K PInfoAgainst {Resultats en contra}
translate K PInfoMostWhite {Obertures més comuns amb Blanques}
translate K PInfoMostBlack {Obertures més comuns amb Negres}
translate K PInfoRating {Historial de classificació}
translate K PInfoBio {Biografia}
translate K PInfoEditInfo {Edita la informació}
translate K PInfoEloFile {Fitxer}

# Tablebase information:
translate K Draw {Taules}
translate K with {amb}
translate K only {només}
translate K lose {maneres de perdre}
translate K loses {fa perdre}

# Tip of the day:
translate K Tip {Suggeriment}
translate K TipAtStartup {Suggeriment en començar}
translate K TipConvertPGN {Pots obtenir un millor rendiment convertint fitxers PGN}

# Tree window menus:
menuText K TreeFile "Arxiu" 0
menuText K TreeFileFillWithBase "Omplir memòria cau amb base" 0 {Omplir la memòria cau amb totes les partides de la base actual}
menuText K TreeFileFillWithGame "Omplir memòria cau amb partida" 0 {Omple la memòria cau amb la partida actual de la base actual}
menuText K TreeFileSetCacheSize "Tamany de memòria cau" 0 {Estableix el tamany del memòria cau}
menuText K TreeFileCacheInfo "Informació de memòria cau" 0 {Informació i ús de la memòria cau}
menuText K TreeFileSave "Desar arxiu memòria cau" 0 \
  {Desa l'arxiu memòria cau de l'arbre (.stc)}
menuText K TreeFileFill "Construir arbre a la memòria cau" 2 \
  {Construir arxiu memòria cau amb posiciones d'obertura comunes}
menuText K TreeFileBest "Llista de millors partides" 9 {Mostra la llista de l'arbre amb les millors partides}
menuText K TreeFileGraph "Finestra gràfica de l'arbre" 0 \
  {Mostra un gràfic per aquesta branca de l'arbre}
menuText K TreeFileCopy "Copiar text de l'arbre al clipboard" 1 \
  {Copiar text de l'arbre al clipboard}
menuText K TreeFileClose "Tancar finestra de l'arbre" 0 \
  {Tancar finestra de l'arbre}
menuText K TreeMask "Màscara" 0
menuText K TreeMaskNew "Nova" 0 {Nova màscara}
menuText K TreeMaskOpen "Obrir" 0 {Obrir màscara}
menuText K TreeMaskOpenRecent "Obre recent" 0 {Obre màscara recent}
menuText K TreeMaskSave "Desar" 0 {Desar màscara}
menuText K TreeMaskClose "Tancar" 0 {Tancar màscara}
menuText K TreeMaskFillWithGame "Omplir amb partida" 0 {Omple la màscara amb la partida}
menuText K TreeMaskFillWithBase "Omplir amb base" 0 {Omple la màscara amb totes les partides de la base}
menuText K TreeMaskInfo "Info" 0 {Mostra estadístiques per la màscara actual}
menuText K TreeMaskDisplay "Mostra el mapa de màscares" 0 {Mostra les dades de la màscara en forma d'arbre}
menuText K TreeMaskSearch "Cerca" 0 {Cerca dins de la màscara actual}
menuText K TreeSort "Ordenar" 0
menuText K TreeSortAlpha "Alfabéticament" 0
menuText K TreeSortECO "Per codi ECO" 11
menuText K TreeSortFreq "Per freqüencia" 4
menuText K TreeSortScore "Per puntuació" 4
menuText K TreeOpt "Opcions" 1
menuText K TreeOptSlowmode "Mode Lent" 0 {Jugada lenta per actualitzacions (Alta qualitat)}
menuText K TreeOptFastmode "Mode Ràpid" 0 {Jugada ràpida per actualitzacions (no trasllada jugades)}
menuText K TreeOptFastAndSlowmode "Mode Ràpid i Lent" 0 {Jugada ràpida i mode lent per actualitzacions}
menuText K TreeOptStartStop "Auto actualitzat" 0 {Actualizat automàtic de la finestra de l'arbre}
menuText K TreeOptLock "Bloquejar" 1 {Bloqueja/desbloqueja l'arbre de la base de dades actual}
menuText K TreeOptAutoLoadMask "Carrega automàticament l'última màscara" 0 \
  {Obriu automàticament la màscara utilitzada més recentment quan s'obre una finestra d'arbre}
menuText K TreeOptTraining "Entrenament" 2 {Activa/desactiva el mode d'entrenament de l'arbre}
menuText K TreeOptDepth "Moure la profunditat" 0 {Nombre de mig moviments per mostrar a l'arbre (1-4)}
menuText K TreeOptAutosave "Autoguardar arxiu memòria cau" 0 \
  {Desar automàticament l'arxiu memòria cau quan es tanca la finestra de l'arbre}
menuText K TreeHelp "Ajut" 1
menuText K TreeHelpTree "Ajut de l'arbre" 4
menuText K TreeHelpIndex "Índex del fitxer d'ajuda" 0
menuText K TreeFindGames "Cercar partides amb anotació" 0 {Crear la llista de partides on aquest moviment s'ha jugat amb una anotació}
translate K SaveCache {Desar memòria cau}
translate K Training {Entrenament}
translate K PlayFromHere {Juga des d'aquí}
translate K PlayFromHereHelp {El motor respon quan s'arriba primer al límit de temps o de profunditat. Zero significa cap límit per a aquest camp.}
translate K PlayFromHereLimit {Estableix el límit de temps i profunditat}
translate K PlayFromHereBusy {Finalitza la revisió actual o acaba el joc primer.}
translate K TreeTrainingEndOfLine {S'ha arribat al final de la línia.}
translate K TreeTrainingMoveNotInBase {Aquest moviment no es troba a la base de dades.}
translate K LockTree {Bloquejar}
translate K TreeDepth {Profunditat de l'arbre (meitat de moviments):}
translate K TreeLocked {Bloquejat}
translate K TreeTimingSearch {cerca}
translate K TreeTimingStats {estadístiques}
translate K TreeBest {Millor}
translate K TreeBestGames {Millors partides de l'arbre}
translate K TreeFindAnyAnn {qualsevol anotació}
translate K TreeFindStalePos {La posició actual ja no coincideix amb la posició anotada de l\x27arbre.\nTorneu-hi i torneu-ho a provar.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate K TreeTitleRow \
{Movim.                        ECO       Freqüencia   Puntu. EloPm Perf avLen AnyPm %Taules      %Guanyar}
translate K TreeTotal {TOTAL}
translate K TreeWindowTitle {Arbre}
translate K DoYouWantToSaveFirst {Vols desar-ho abans}
translate K AddToMask {Afegir a màscara}
translate K RemoveFromMask {Elimina des de la màscara}
translate K AddThisMoveToMask {Afegir aquesta jugada a la Màscara}
translate K SearchMask {Cerca a la màscara}
translate K DisplayMask {Mostra màscara}
translate K Nag {Codi Nag}
translate K Marker {Marcador}
translate K Include {Incloure}
translate K Exclude {Excloure}
translate K MainLine {Línia principal}
translate K Bookmark {Preferida}
translate K NewLine {Línia nova}
translate K ToBeVerified {Per a verificar}
translate K ToTrain {Per a entrenar}
translate K Dubious {Dubtós}
translate K ToRemove {Per a treure}
translate K NoMarker {Sense marcador}
translate K ColorMarker {Color}
translate K WhiteMark {Blanc}
translate K GreenMark {Verd}
translate K YellowMark {Groc}
translate K BlueMark {Blau}
translate K RedMark {Vermell}
translate K CommentMove {Comentar jugada}
translate K CommentPosition {Comentar posició}
translate K AddMoveToMaskFirst {Afegir primer la jugada a la màscara}
translate K OpenAMaskFileFirst {Obrir primer un arxiu de màscara}
translate K Positions {Posicions}
translate K Moves {Jugades}

# Finder window:
menuText K FinderFile "Arxiu" 0
menuText K FinderFileSubdirs "Mirar als subdirectoris" 0
menuText K FinderFileClose "Tanca el visor d'Arxius" 0
menuText K FinderSort "Ordenar" 0
menuText K FinderSortType "Tipus" 0
menuText K FinderSortSize "Tamany" 0
menuText K FinderSortMod "Modificat" 0
menuText K FinderSortName "Nom" 0
menuText K FinderSortPath "Camí" 0
menuText K FinderTypes "Tipus" 0
menuText K FinderTypesScid "Bases de dades Scid" 0
menuText K FinderTypesOld "Bases de dades Scid en format antic" 12
menuText K FinderTypesPGN "Arxius PGN" 9
menuText K FinderTypesEPD "Arxius EPD (llibre)" 0
menuText K FinderTypesRep "Arxius de Repertori" 12
menuText K FinderHelp "Ajut" 1
menuText K FinderHelpFinder "Ajut del visor d'Arxius" 0
menuText K FinderHelpIndex "Índex de l'ajut" 0
translate K FileFinder {Visor d'Arxius}
translate K FinderDir {Directori}
translate K FinderDirs {Directoris}
translate K FinderFiles {Arxius}
translate K FinderUpDir {amunt}
translate K FinderCtxOpen {Obrir}
translate K FinderCtxBackup {Còpia de seguretat (Backup)}
translate K FinderCtxCopy {Còpia}
translate K FinderCtxMove {Jugada}
translate K FinderCtxDelete {Esborrar}

# Player finder:
menuText K PListFile "Arxiu" 0
menuText K PListFileUpdate "Actualitzar" 0
menuText K PListFileClose "Tanca el Cercador de Jugadors" 0
menuText K PListSort "Ordenar" 0
menuText K PListSortName "Nom" 0
menuText K PListSortElo "Elo" 0
menuText K PListSortGames "Partides" 0
menuText K PListSortOldest "Més antiga" 10
menuText K PListSortNewest "Més nova" 4

# Tournament finder:
menuText K TmtFile "Arxiu" 0
menuText K TmtFileUpdate "Actualitzar" 0
menuText K TmtFileClose "Tanca el visor de torneigs" 0
menuText K TmtSort "Ordenar" 0
menuText K TmtSortDate "Data" 0
menuText K TmtSortPlayers "Jugadors" 0
menuText K TmtSortGames "Partides" 0
menuText K TmtSortElo "Elo" 0
menuText K TmtSortSite "Lloc" 0
menuText K TmtSortEvent "Torneig" 1
menuText K TmtSortWinner "Guanyador" 0
translate K TmtLimit "Límit de llista"
translate K TmtMeanElo "Promig d'Elo inferior"
translate K TmtNone "No s'han trovat torneig que coincideixin."

# Graph windows:
menuText K GraphFile "Arxiu" 0
menuText K GraphFileColor "Guardar com Postscript Color..." 24
menuText K GraphFileGrey "Guardar com Postscript escala de grisos..." 34
menuText K GraphFileClose "Tancar finestra" 7
menuText K GraphOptions "Opcions" 0
menuText K GraphOptionsWhite "Blanques" 0
menuText K GraphOptionsBlack "Negres" 0
menuText K GraphOptionsBoth "Ambdos" 0
menuText K GraphOptionsPInfo "Opcions informació jugador" 0
menuText K GraphOptionsEloFile "Elo des de fitxer de qualificació" 0
menuText K GraphOptionsEloDB "Elo des de la base de dades" 0
translate K GraphFilterTitle "Filtre gràfic: freqüencia per 1000 partides"
translate K GraphAbsFilterTitle "Filtre gràfic: freqüencia de les partides"
translate K GraphWinPctTitle "Gràfic de filtre: % de victòria (1-0 i 0-1) a la posició actual per any"
translate K ConfigureFilter {Configurar Eix-X per Any, Rating i Jugades}
translate K FilterEstimate "Estimar"
translate K TitleFilterGraph "scidCommunity: Filtre Gràfic"
translate K WinPct "% de victòria"
translate K GraphLine "Gràfic de línies"
translate K GraphBar "Gràfic de barres"
translate K GraphPopup "Tauler emergent"
translate K PgnVarClose {Tanca totes les variants}
translate K PgnVarOpen {Obre totes les variants}
translate K PgnEvaluate {Avaluar}
translate K PgnSaveEval {Guardar l'avaluació}
translate K PgnOptShort "Capçalera curta (3 línies)."
translate K PgnOptSymbols "Anotacions simbòliques"
translate K PgnOptIndentC "Sagnat de comentaris"
translate K PgnOptIndentV "Variacions de sagnat"
translate K PgnOptColumn "Estil de columna (un moviment per línia)"
translate K PgnOptSpace "Espai després de Moure números"
translate K PgnOptStripMarks "Elimina els codis quadrats/fletxes de colors"
translate K PgnOptBoldMainLine "Utilitzeu text en negreta per als moviments de línia principal"
translate K PgnOptCenter "Centre Moviment actual"

# Analysis window:
translate K AddAllVariations {Afegir totes les variants}
translate K AddMove {Afegir jugada}
translate K RemoveMove {Elimina el moviment}
translate K Annotate {Anotar}
translate K FinishGame {Finalitzar partida}
translate K StartEngine {Iniciar motor}
translate K LockEngine {Bloqueja motor en la posició actual}
translate K AnalysisCommand {Direcció d'anàlisi}
translate K PreviousChoices {Eleccions prèvies}
translate K AnnotateTime {Posar el temps entre jugades a segons}
translate K AnnotateAll {Per a jugades dels dos bàndols}
translate K AnnotateWhite {Només per jugades de les Blanques}
translate K AnnotateBlack {Només per jugades de les Negres}
translate K AnnotateBlundersOnlyScoreChange {Anàlisi informant d'errors, amb canvi de puntuació des de: }
translate K LowPriority {Baixa prioritat del processador}
translate K ConfigureInformant {Anotacions}
translate K Informant!? {Jugada interesant}
translate K Informant? {Jugada dolenta}
translate K Informant?? {Jugada desastrosa}
translate K Informant?! {Jugada dubtosa}
translate K Informant+= {Les Blanques tenen un lleuger avantatge}
translate K Informant+/- {Les Blanques tenen avantatge}
translate K Informant+- {Les Blanques tenen un avantatge decisiu}
translate K Informant+-- {La partida es considerada com guanyada}
translate K AnalysisAutoCommentTooltip {Genera comentaris d'IA per a tot el joc}
translate K MoveLabelBest {Millor}
translate K MoveLabelExcellent {Excel·lent}
translate K MoveLabelGood {Bona}
translate K MoveLabelInaccuracy {Imprecisió}
translate K MoveLabelMistake {Error}
translate K MoveLabelBlunder {Error greu}
translate K MoveLabelBrilliant {Brillant}
translate K MoveLabelGreat {Molt bona}
translate K MoveLabelMiss {Ocasió perduda}
translate K MoveLabelForced {Forçada}
translate K MoveLabelBook {Teoria}
translate K GameComment {Comentari del joc}
translate K GameCommentTooltip {Escaneja el joc per trobar moviments anotats i genera un resum de l'IA}
translate K ReviewGameButton {Revisió de la partida}
translate K ReviewGameButtonTooltip {Revisa cada jugada de la línia actual i etiqueta-la}
translate K ReviewMoveButton {Comentari de la jugada}
translate K ReviewMoveButtonTooltip {Etiqueta la jugada feta des d'aquí i escriu-la}
translate K ReviewSettings {Configuració de la revisió}
translate K ReviewSettingsTooltip {Configure the review settings}
translate K ToolsWhatThreat {Quina amenaça hi ha?}
translate K ToolsWhatThreatTooltip {Pregunta al motor què amenaça el bàndol que ha de jugar}
translate K WhatThreatRunning {Ja hi ha una anàlisi d'amenaces en curs.}
translate K WhatThreatNoEngine {No hi ha cap motor configurat. Tria'n un a Eines -> Llista de motors, o obre primer una finestra de motor.}
translate K WhatThreatNoPosition {No hi ha cap posició per mirar.}
translate K WhatThreatNoMove {Aquí no hi ha cap jugada per comentar. Ves primer a una jugada de la partida.}
translate K WhatThreatFailed {L'anàlisi d'amenaces no s'ha pogut executar: %s}
translate K WhatThreatNothingForcing {%s no té res de forçat aquí: cap jugada no guanya material ni fa escac.}
translate K ReviewVerifier {Motor de verificació}
translate K ReviewVerifierOff {Desactivat (sense verificació)}
translate K ReviewVarLines {Variants a escriure}
translate K ReviewVarCp {Marge de variants (cp)}
translate K ReviewReplaceMarks {Substituir notes i avaluacions contradictòries}
translate K ReviewLabelsTab {Etiquetes}
translate K ReviewLabelsIntro {Aquests trien quines paraules escriu la ressenya als comentaris de moviment del joc (Revisió del joc, anotació per lots i comentari de moviment per igual); [%eval …] sempre s'escriu; les marques del tauler no es modifiquen per aquestes caselles.}
translate K ReviewLabelDescBest {el moviment superior, la primera opció del motor}
translate K ReviewLabelDescExcellent {un lliscament, menys del 2% de possibilitats de guanyar perdudes}
translate K ReviewLabelDescGood {un lliscament, 2-5% de possibilitats de guanyar perdudes}
translate K ReviewLabelDescInaccuracy {un error, 5-10% de possibilitats de guanyar perdudes}
translate K ReviewLabelDescMistake {un error, 10-20% de possibilitats de guanyar perdudes}
translate K ReviewLabelDescBlunder {un error, 20% o més possibilitats de guanyar perdudes}
translate K ReviewLabelDescBrilliant {un sacrifici sòlid, el moviment superior i encara no guanyar}
translate K ReviewLabelDescGreat {l'únic moviment, manté el joc o salva una posició perduda}
translate K ReviewLabelDescMiss {un avantatge guanyador rebutjat}
translate K ReviewLabelDescForced {l'únic moviment legal, cap altre moviment jugable}
translate K ReviewLabelDescBook {un moviment de llibre, segueix el llibre inicial}
translate K ReviewMoveWait {Espera la profunditat de la revisió}
translate K ReviewMovetime {Límit de temps (ms)}
translate K ReviewCloudAdopted {%s from the cloud}
translate K ReviewCloudEval {Cloud pre-pass}
translate K ReviewEstimatedRating {valoració de rendiment (d'aquesta partida)}
translate K ReviewOpeningMoves {Moviments d'obertura}
translate K ReviewFromPreset {%s (del perfil del motor)}
translate K ReviewProgress {S'està revisant la posició %s de %s}
translate K ReviewWaitForDepth {S'està esperant la profunditat %s}
translate K ReviewFailed {La revisió ha fallat: %s}
translate K ReviewCoach {Text de l'entrenador}
translate K ReviewCoachProgress {anotació %s de %s · text %s de %s}
translate K ReviewCoachStreamWaiting {Esperant la resposta...}
translate K ReviewWriting {S'està escrivint l'anàlisi...}
translate K ReviewCoachSettings {Configuració de l'entrenador...}
translate K ReviewTab {Revisió}
translate K ReviewCoachTab {Entrenador}
translate K CoachRequestCeilingLabel {Límit de temps total (segons):}
translate K CoachRequestCeilingHint {Tota la sol·licitud s'atura després d'aquest temps, fins i tot mentre encara està responent. Cap límit permet que un model lent acabi pel temps que necessiti.}
translate K CoachCeilingNoLimit {Sense límit}
translate K CoachIdleTimeoutLabel {Renuncieu després de no respondre durant (minuts):}
translate K CoachIdleTimeoutHint {Si no arriben dades durant tants minuts, la sol·licitud s'atura i es torna a intentar (0 la desactiva). El límit de temps total anterior encara pot aturar una resposta que encara està arribant.}
translate K CoachEffortLabel {Esforç de raonament:}
translate K CoachEffortOllamaHint {L'entorn de pensament d'Ollama per a aquest model.}
translate K CoachEffortOllamaUnreadHint {Els controls de pensament del model no es podien llegir; true o false s'envia com a entorn de pensament d'Ollama.}
translate K CoachEffortOpenAIHint {Valors que aquest punt final accepta per a aquest model. Un valor que no accepta pot fallar la sol·licitud.}
translate K CoachEffortOpenAIUnknownHint {Aquest punt final no anuncia els seus nivells de raonament; aquests són noms comuns, no una llista garantida.}
translate K CoachEffortPGSHint {Enviat com a raonament_esforç. el model predeterminat no envia res; cap desactiva el pensament on el model ho admet, i els nivells superiors demanen més pensament.}
translate K CoachEffortPGSThinkOff {Documentat per a aquest model: no pensa per defecte; tria alt o màxim per activar el pensament.}
translate K CoachEffortPGSThinkOn {Documentat per a aquest model: pensa per defecte; Trieu cap per a una resposta ràpida i directa.}
translate K CoachThinkingLevelLabel {Nivell de pensament:}
translate K CoachThinkingBudgetLabel {Pressupost pensant:}
translate K CoachEffortGeminiLevelHint {Quant pot pensar el model abans de respondre.}
translate K CoachEffortGeminiBudgetHint {Fitxes que el model pot gastar pensant, o 0 per desactivar el pensament on el model ho permet.}
translate K CoachEffortDeepSeekHint {L'esforç de raonament de DeepSeek per a aquesta sol·licitud.}
translate K CoachModelsLoading {S'estan carregant models...}
translate K CoachModelsNeedKey {Introduïu primer una clau API per carregar la llista de models.}
translate K CoachModelsNeedEndpoint {Introduïu primer un punt final per carregar la llista de models.}
translate K CoachModelsFailed {No s'ha pogut carregar la llista de models des}
translate K CoachPresetLabel {Preestablert:}
translate K CoachPresetSaveAs {Desa com a...}
translate K CoachPresetUpdate {Actualització}
translate K CoachPresetDelete {Suprimeix}
translate K CoachPresetName {Nom predefinit:}
translate K CoachPresetSaveTitle {Desa el valor predefinit}
translate K ReviewCoachNoModel {El text de l'entrenador està activat, però no hi ha cap model configurat. Obriu la configuració de l'anàlisi i trieu la pestanya Coach per triar un proveïdor i un model.}
translate K ReviewCoachKept {Anàlisi cancel·lada: s'han conservat %s de %s notes de l'entrenador.}
translate K ReviewCoachFailed {Prosa de l'entrenador: %s de %s les respostes van fallar; %s va tornar amb prosa. El primer fracàs va ser: %s}
translate K ReviewCoachDiscarded {L'anàlisi està completa, però el text de l'entrenador s'ha descartat: s'ha obert una altra partida mentre el model escrivia.}
translate K ReviewCoachSummaryLabel {Resum}
translate K ReviewCoachLevelLabel {Nivell}
translate K ReviewCoachOpeningLabel {Obertura}
translate K ReviewCoachOpeningPhase {Fase d'obertura}
translate K ReviewCoachMiddlegamePhase {Fase del mig joc}
translate K ReviewCoachEndgamePhase {Fase final del joc}
translate K ReviewCoachPhase {moviments %d-%d - precisió W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate K ReviewReportMarker {Revisió del joc}
translate K ReviewReportSide {%s: %s%% de precisió, ACPL %d}
translate K ReviewReportKeyMoments {Moments clau: %s}
translate K ReviewReportPhases {Fases: %s}
translate K ReviewReportPhase {%s mou %d-%d (%s %.1f / %s %.1f)}
translate K ReviewReportOpening {obertura}
translate K ReviewReportMiddlegame {joc mitjà}
translate K ReviewReportEndgame {final del joc}
translate K TimeMs {Temps (ms)}


# Book window
translate K Book {Llibre}
translate K OtherBookMoves {Altres jugades del llibre}
translate K OtherBookMovesTooltip {Jugades a les que el contrari te una respuesta}
translate K Alphabetical {Alfabètic}
translate K BookCount {Llibres}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate K ObrBookMove {Mou-te}
translate K ObrBookGames {Jocs}
translate K ObrBookFrequency {Freqüència}
translate K ObrBookScore {Puntuació}
translate K ObrBookWDB {W/D/B%}
translate K ObrBookElo {Elo}
translate K ObrBookPerf {Perf}
translate K ObrBookNoStats {(sense estadístiques)}
translate K ObrBookDetail {%s  %d jocs (freqüència %.1f%%): +%d =%d -%d (Blanc/Empat/Negre) puntuació %.1f%%  Elo %s  Perf %s  color %s  banderes 0x%02X}
translate K ObrColourRed {vermell}
translate K ObrColourBlue {blau}
translate K ObrColourGreen {verd}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate K CtgChooseSource {Trieu el llibre CTG (.ctg): els seus fitxers .cto i .ctb han d'estar a la mateixa carpeta}
translate K CtgChooseDest {Trieu on desar el llibre OBR (.obr)}
translate K CtgConverting {Convertint}
translate K CtgConvertDone {Llibre desat:}

# Configure Engines dialog:
translate K EngineList {Configura motors}
translate K EngineName {Nom}
translate K EngineCmd {Ordre}
translate K EngineArgs {Paràmetres}
translate K EngineLimits {Límits}
translate K EngineLimitsHint {Deixeu un camp buit per no limitar.}
translate K EngineLimitsInvalid {La profunditat ha de ser 1-500 i el límit de temps 1-3600000 ms; deixeu un camp buit per no limitar.}
translate K EngineDir {Directori}
translate K EngineElo {Elo}
translate K EngineTime {Data}
translate K EngineNew {Nova}
translate K EngineEdit {Editar}
translate K EngineRequired {Els camps en negreta son obligatoris; la resta opcionals}
translate K EngineNameInUse {Ja existeix un motor anomenat %s. Voleu desar aquest com a %s?}
translate K EngineProtocol {Protocol de comunicació}
translate K EngineNotation {Anotació de les jugades}
translate K EngineFlipEvaluation {Inverteix perspectiva d'avaluació}
translate K EngineShowLog {Mostra històric de comunicacions}
translate K EboardGuideReplay {E-board: reproducció guiada}
translate K EboardGuideReplayTip {Un cop hagis fet el moviment, el tauler s'il·lumina, passa al següent moviment del joc}
translate K EboardGuidePause {E-board: pausa abans del següent moviment (segons)}
translate K EboardGuidePauseTip {És hora de pensar després de fer un moviment, abans que el tauler il·lumini el següent}
translate K EboardGuidePauseAnnotated {E-board: aturar-se en moviments anotats}
translate K EboardGuidePauseAnnotatedTip {Quan un moviment té una marca de comentari o d'anotació (!!, !, !?, ?!, ?, ??), espereu Endavant abans d'encendre el següent moviment}
translate K EngineNetworkd {Accepta connexions remotes}
translate K EngineSelect {Selecciona el motor actual}
translate K EngineAddLocal {Afegeix motor local}
translate K EngineAddRemote {Afegeix motor en remot}
translate K EngineReload {Recarrega motor actual}
translate K EngineClone {Crea una còpia del motor actual}
translate K EngineDuplicate {Duplica}
translate K EngineDelete {Esborra el motor actual}
translate K EngineOpenWindow {Obre la finestra del motor}
translate K EngineShortcut {Drecera}
translate K EngineShortcutNone {Cap}
translate K EngineShortcutWindow {Finestra %s (%s)}
translate K EngineShortcutKeys {Tecles de drecera}
translate K EngineShortcutKeysHelp {Trieu la clau que engega cada finestra del motor. Premeu Canvia... i després la combinació de tecles que vulgueu. Es rebutja una clau ja utilitzada per una altra ordre.}
translate K EngineShortcutChange {Canvia...}
translate K EngineShortcutReset {Restableix a F2 i F3}
translate K EngineShortcutPress {Premeu la nova combinació de tecles per a la finestra del motor %s.\nEscape es cancel·la.}
translate K EngineShortcutInUse {La clau %s ja l'utilitza una altra ordre. Trieu-ne un altre.}
translate K EngineShortcutUnsafe {Trieu una tecla de funció o una combinació de tecles que inclogui Ctrl, Alt o Command.}
translate K EngineShortcutReserved {Aquesta clau la reserva el sistema operatiu o l'edició de text. Trieu-ne un altre.}

# PGN window menus:
menuText K PgnFile "Arxiu" 0
menuText K PgnFileCopy "Copiar partida al portapapers" 0
menuText K PgnFilePrint "Imprimir a arxiu..." 0
menuText K PgnFileClose "Tancar finestra PGN" 0
menuText K PgnOpt "Presentació" 0
menuText K PgnOptColor "Color de la presentació" 0
menuText K PgnOptShort "Encapçalament petit (3 línies)" 13
menuText K PgnOptSymbols "Anotacions simbóliques" 0
menuText K PgnOptIndentC "Sangria a comentaris" 0
menuText K PgnOptIndentV "Sangria a variants" 11
menuText K PgnOptColumn "Estil de columna (un jugada per línia)" 1
menuText K PgnOptSpace "Espai després del número del jugada" 0
menuText K PgnOptStripMarks "Treure codis de color a cassella/fletxa" 3
menuText K PgnOptBoldMainLine "Utilitzar text en negreta per les jugades principals" 4
menuText K PgnOptCenter "Centre Moviment actual" 7
menuText K PgnColor "Colors" 1
menuText K PgnColorHeader "Encapçalament..." 0
menuText K PgnColorAnno "Anotacions..." 0
menuText K PgnColorComments "Comentaris..." 0
menuText K PgnColorVars "Variants..." 0
menuText K PgnColorBackground "Fons..." 0
menuText K PgnColorMain "Línia principal..." 0
menuText K PgnColorCurrent "Color de fons de l'última jugada..." 1
menuText K PgnHelp "Ajut" 1
menuText K PgnHelpPgn "Ajut de PGN" 9
menuText K PgnHelpIndex "Índex de l'ajut" 0
translate K PgnWindowTitle {Planilla - partida %u}

# Notation pane (PGN window) button tooltips:
translate K TBLookupTooltip {Cerca de base de taula a Lichess}
translate K LichessEvalTooltip {Avaluació del núvol Lichess per a la posició actual}
translate K LichessUploadTooltip {Carregueu el joc a Lichess.org}
translate K ChessComTooltip {Joc obert al tauler d'anàlisi de Chess.com}
translate K ChessDBTooltip {Obre la posició actual a ChessDB.cn}
translate K LichessOpenExTooltip {Lichess Opening Explorer per a la posició actual}
translate K LichessMonitorTooltip {Posa en pausa/reprèn les actualitzacions en directe}

# Crosstable window menus:
menuText K CrosstabFile "Arxiu" 0
menuText K CrosstabFileText "Imprimir a arxiu text..." 20
menuText K CrosstabFileHtml "Imprimir a arxiu HTML..." 20
menuText K CrosstabFileClose "Tancar finestra de graella" 0
menuText K CrosstabEdit "Editar" 0
menuText K CrosstabEditEvent "Torneig" 0
menuText K CrosstabEditSite "Lloc" 0
menuText K CrosstabEditDate "Data" 0
menuText K CrosstabOpt "Presentació" 0
menuText K CrosstabOptAll "Tots contra tots" 0
menuText K CrosstabOptSwiss "Suís" 0
menuText K CrosstabOptKnockout "Eliminatòria directa" 0
menuText K CrosstabOptAuto "Auto" 0
menuText K CrosstabOptAges "Edat en anys" 1
menuText K CrosstabOptNats "Nacionalitats" 0
menuText K CrosstabOptRatings "Elo" 0
menuText K CrosstabOptTitles "Títols" 0
menuText K CrosstabOptBreaks "Puntuacions de desempat" 0
menuText K CrosstabOptDeleted "Incluore partides esborrades" 17
menuText K CrosstabOptColors "Colors (només a la taula d'un Suís)" 0
menuText K CrosstabOptColumnNumbers "Columnes numerades (Només en la taula tots contra tots)" 11
menuText K CrosstabOptGroup "Grups de classificació" 0
menuText K CrosstabSort "Ordenar" 0
menuText K CrosstabSortName "Per nom" 4
menuText K CrosstabSortRating "Per Elo" 4
menuText K CrosstabSortScore "Per puntuació" 4
menuText K CrosstabColor "Color" 2
menuText K CrosstabColorPlain "Text simple" 0
menuText K CrosstabColorHyper "Hipertext" 0
menuText K CrosstabHelp "Ajut" 1
menuText K CrosstabHelpCross "Ajut de Classificació" 9
menuText K CrosstabHelpIndex "Ïndex de l'ajut" 0
translate K SetFilter {Posar filtre}
translate K AddToFilter {Afegir al filtre}
translate K Swiss {Suís}
translate K Category {Categoría}

# Opening report window menus:
menuText K OprepFile "Arxiu" 0
menuText K OprepFileText "Imprimir a arxiu text..." 20
menuText K OprepFileHtml "Imprimir a arxiu HTML..." 20
menuText K OprepFileOptions "Opcions..." 0
menuText K OprepFileClose "Tancar finestra de l'informe d'obertura" 0
menuText K OprepFavorites "Preferits" 1
menuText K OprepFavoritesAdd "Afegir informe..." 0
menuText K OprepFavoritesEdit "Editar informe preferit..." 0
menuText K OprepFavoritesGenerate "Generar informe..." 0
menuText K OprepHelp "Ajut" 1
menuText K OprepHelpReport "Ajut de l'informe de l'obertura" 11
menuText K OprepHelpIndex "Índex de l'ajut" 0

# Header search:
translate K HeaderSearch {Cerca per metadades}
translate K EndSideToMove {Bàndol a moure ver al final de la partida}
translate K GamesWithNoECO {Partides sense ECO?}
translate K GameLength {Duració:}
translate K FindGamesWith {Trobar partides amb}
translate K StdStart {Inici estandar}
translate K Promotions {Promocions}
translate K Variations {Variants}
translate K Annotations {Anotacions}
translate K DeleteFlag {Marques d'esborrat}
translate K WhiteOpFlag {Obertura de les blanques}
translate K BlackOpFlag {Obertura de les negres}
translate K MiddlegameFlag {Mig joc}
translate K EndgameFlag {Finals}
translate K NoveltyFlag {Novetat}
translate K PawnFlag {Estructura de peons}
translate K TacticsFlag {Tàctiques}
translate K QsideFlag {Joc de flanc de dama}
translate K KsideFlag {Joc de flanc de rei}
translate K BrilliancyFlag {Genialitat}
translate K BlunderFlag {Error}
translate K UserFlag {Usuari}
translate K PgnContains {PGN conté text}
translate K PgnTag {Etiqueta}
translate K TagContains {conté}
translate K TagValuesTip {Enumereu tots els valors d'aquesta etiqueta (per exemple, tots els anotadors) i el nombre de jocs de cadascun}
translate K TagValuesNone {Cap joc té l'etiqueta "%s".}
translate K TagValuesTotal {%1$s noms, %2$s jocs}
translate K EcoCodesTotal {%1$s codis, %2$s jocs}
translate K TagValuesWritten {Amb text}
translate K TagValuesReplaceTip {Seleccioneu un o més noms a la llista i substituïu-los per aquest}
translate K TagValuesConfirm {Voleu canviar l'etiqueta "%1$s" dels jocs de %2$s a "%3$s"?}
translate K Variant {Variant}
translate K Annotator {Comentarista}
translate K Cmnts {Només partides comentades}

# Game list window:
translate K GlistNumber {Número}
translate K GlistWhite {Blanques}
translate K GlistBlack {Negres}
translate K GlistWElo {Elo-B}
translate K GlistBElo {Elo-N}
translate K GlistEvent {Torneig}
translate K GlistSite {Lloc}
translate K GlistRound {Ronda}
translate K GlistDate {Data}
translate K GlistYear {Any}
translate K GlistEDate {Torneig-Data}
translate K GlistResult {Resultat}
translate K GlistLength {Longitud}
translate K GlistCountry {Pais}
translate K GlistECO {ECO}
translate K GlistOpening {Obertura}
translate K GlistEndMaterial {Material final}
translate K GlistDeleted {Esborrat}
translate K GlistFlags {Senyal}
translate K GlistVars {Variants}
translate K GlistComments {Comentaris}
translate K GlistAnnos {Anotacions}
translate K GlistStart {Inici}
translate K GlistGameNumber {Número de partida}
translate K GlistAverageElo {Elo Mitjà}
translate K GlistRating {Qualificació}
translate K GlistFindText {Trobar text}
translate K GlistMoveField {Jugades}
translate K GlistEditField {Configurar}
translate K GlistAddField {Afegir}
translate K GlistDeleteField {Treure}
translate K GlistWidth {Amplada}
translate K GlistAlign {Alinear}
translate K GlistAlignL {Alinea: esquerra}
translate K GlistAlignR {Alinea: dreta}
translate K GlistAlignC {Alinea: centre}
translate K GlistColor {Color}
translate K GlistSep {Separador}
translate K GlistCurrentSep {-- Actual --}
translate K GlistNewSort {Nova}
translate K GlistAddToSort {Afegir}

# base sorting
translate K GsortSort {Ordena...}
translate K GsortDate {Data}
translate K GsortYear {Any}
translate K GsortEvent {Esdeveniment}
translate K GsortSite {Lloc}
translate K GsortRound {Ronda}
translate K GsortWhiteName {Nom Blanques}
translate K GsortBlackName {Nom Negres}
translate K GsortECO {ECO}
translate K GsortResult {Resultat}
translate K GsortMoveCount {Nombre de jugades}
translate K GsortAverageElo {Elo Mitjà}
translate K GsortCountry {Pais}
translate K GsortDeleted {Esborrada}
translate K GsortEventDate {Data Esdeveniment}
translate K GsortWhiteElo {Elo Blanques}
translate K GsortBlackElo {Elo Negres}
translate K GsortComments {Comentaris}
translate K GsortVariations {Variants}
translate K GsortNAGs {NAGs}
translate K GsortAscending {Ascendent}
translate K GsortDescending {Descendent}
translate K GsortAdd {Afegeix}
translate K GsortStore {Emmagatzema}
translate K GsortLoad {Carrega}

# menu shown with right mouse button down on game list.
translate K GlistRemoveSelectedFromFilter {Elimina els jocs seleccionats del filtre}
translate K GlistExportSelected {Exporta els jocs seleccionats...}
translate K GlistRemoveThisGameFromFilter  {Treu aquesta partida del Filtre}
translate K GlistRemoveGameAndAboveFromFilter  {Treu aquesta partida i totes les de sobre del Filtre}
translate K GlistRemoveGameAndBelowFromFilter  {Treu aquesta partida i totes les de sota del Filtre}
translate K GlistDeleteGame {Elimina/Recupera aquesta partida de la base} 
translate K GlistDeleteAllGames {Elimina totes les partides de la base que hi son al Filtre} 
translate K GlistUndeleteAllGames {Recupera totes les partides esborrades de la base que hi son al filtre} 
translate K GlistMergeGameInBase {Barreja la partida a una altra base} 

# Maintenance window:
translate K DatabaseName {Nom de la base:}
translate K TypeIcon {Tipus d'icona:}
translate K NumOfGames {Partides:}
translate K NumDeletedGames {Partides esborrades:}
translate K NumFilterGames {Partides al filtre:}
translate K YearRange {Rang d'anys:}
translate K RatingRange {Rang d'Elo:}
translate K Description {Descripció}
translate K Flag {Marca}
translate K CustomFlags {Etiquetes personalitzades}
translate K DeleteCurrent {Esborrar partida actual}
translate K DeleteFilter {Esborrar partides filtrades}
translate K DeleteAll {Esborrar totes les partides}
translate K UndeleteCurrent {No esborrar partida actual}
translate K UndeleteFilter {No esborrar partides filtrades}
translate K UndeleteAll {No esborrar totes les partides}
translate K DeleteTwins {Esborrar partides duplicades}
translate K MarkCurrent {Marcar partida actual}
translate K MarkFilter {Marcar partides filtrades}
translate K MarkAll {Marcar totes les partides}
translate K UnmarkCurrent {No marcar partida actual}
translate K UnmarkFilter {No marcar partides filtrades}
translate K UnmarkAll {No marcar totes les partides}
translate K Spellchecking {Revisió ortogràfica}
translate K Players {Jugadors}
translate K Events {Torneigs}
translate K Sites {Llocs}
translate K Rounds {Rondes}
translate K DatabaseOps {Operacions amb la base de dades}
translate K ReclassifyGames {Reclassificar partides per ECO...}
translate K CompactDatabase {Compactar base de dades}
translate K SortDatabase {Ordenar base de dades}
translate K AddEloRatings {Afegir classificació Elo}
translate K AutoloadGame {Autocargar número de partida}
translate K StripTags {Treure etiquetes PGN}
translate K StripTag {Treure etiquetes}
translate K Cleaner {MultiEines}
translate K CleanerHelp {
L'Scid executarà, a l'actual base de dades, totes les accions de manteniment
que seleccionis de la llista següent.

S'aplicará l'estat actual a la classificació ECO i al diàleg d'esborrat de
duplicades si selecciones aquestes funcions.
}
translate K CleanerConfirm {
Un cop la MultiEina de manteniment comença no pot ser aturada!

En una base de dades gran pot trigar molt de temps, depenent de les funcions que s'hagi seleccionat i el seu estat actual.

N'estàs segur/a de voler començar les funcions de manteniment que has escollit?
}
# Twinchecker
translate K TwinCheckUndelete {Prem "u" per no esborrar-ne cap (undelete)}
translate K TwinCheckprevPair {Parella previa}
translate K TwinChecknextPair {Pròxima Parella}
translate K TwinChecker {scidCommunity: Verificar partides duplicades}
translate K TwinCheckTournament {Partides d'un torneig:}
translate K TwinCheckNoTwin {No duplicada  }
translate K TwinCheckNoTwinfound {No s'han trovat duplicades per aquesta partida.\nper mostrar duplicades amb aquesta finestra fes servir la funció "Esborrar partides duplicades..." }
translate K TwinCheckTag {Compartir etiquetes...}
translate K TwinCheckFound1 {Scid ha trobat $result partides duplicades}
translate K TwinCheckFound2 {i les marca com esborrades}
translate K TwinCheckNoDelete {No hi ha partides en aquesta base per esborrar.}
translate K TwinCriteria1 {Els teus paràmetres per cercar duplicades potencialment poden fer que partides diferents amb jugades similars siguin marcades com a duplicades.}
translate K TwinCriteria2 {Es recomenable que escolleixis "No" per "algunes jugades", hauries d'escollir "Sí"  pels paràmetres colors, torneigs, lloc, ronda, any i mes.\nVols continuar, malgrat això, i esborrar les partides duplicades?}
translate K TwinCriteria3 {Es recomenable que especifiquis "Sí" per al menys dos paràmetres de "mateix lloc", "mateixa ronda" i "mateix any".\nVols continuar, malgrat això, i esborrar duplicades?}
translate K TwinCriteriaConfirm {scidCommunity: Confirmar paràmetres per partides duplicades}
translate K TwinChangeTag "Canviar les sigüents etiquetes de les:\n\n partides"
translate K AllocRatingDescription "Aquesta ordre farà servir l'arxiu actual SpellCheck per afegir puntuacions ELO i partides a la base. On un jugador no tingui Elo però si el tingui al llistat d'Spellcheck, se li afegirà l'Elo."
translate K RatingOverride "Sobre-escriure Elos existents no buits?"
translate K AddRatings "Afegir Elos a:"
translate K AddedRatings {Scid ha afegit $r ratings Elo a $g partides.}

#Bookmark editor
translate K NewSubmenu "Nou submenú"

# Comment editor:
translate K AnnotationSymbols  {Símbols d'annotació:}
translate K NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate K Comment {Comentari:}
translate K Format {Format}
translate K Bold {Atrevit}
translate K Italic {Cursiva}
translate K Underline {Subratlla}
translate K TextColor {Color del text...}
translate K CommentDefaultColor {Color de comentari predeterminat...}
translate K CommentFont {Font...}
translate K RemoveFormatting {Elimina el format}
translate K Family {Família}
translate K Size {Mida}
translate K FontSizeWarning {La mida de la lletra ha de ser un nombre enter positiu.}
translate K Green {Verd}
translate K Blue {Blau}
translate K Red {Vermell}
translate K Brown {marró}
translate K CustomColor {Color personalitzat...}
translate K InsertMark {Insertar marca}
translate K InsertMarkHelp {
Insertar/treure marca: Selecciona color, tipus, cassella.
Insertar/treure fletxa: Botó dret sobre dos caselles.
}

# Nag buttons in comment editor:
translate K GoodMove {Bona jugada}
translate K PoorMove {Mala jugada}
translate K ExcellentMove {Jugada excelent}
translate K Blunder {Error}
translate K InterestingMove {Jugada interessant}
translate K DubiousMove {Jugada dubtosa}
translate K WhiteDecisiveAdvantage {Les blanque tenen avantatge decisiu}
translate K BlackDecisiveAdvantage {Les negres tenen avantatge decisiu}
translate K WhiteClearAdvantage {Les blanques tenen clar avantatge}
translate K BlackClearAdvantage {Les negres tenen clar avantatge}
translate K WhiteSlightAdvantage {Les blanques tenen lleuger avantatge}
translate K BlackSlightAdvantage {Les negres tenen lleuger avantatge}
translate K WhiteCrushing {Les blanques tenen un avantatge aclaparador}
translate K BlackCrushing {Les negres tenen un avantatge aclaparador}
translate K Equality {Igualtat}
translate K Unclear {Poc clar}
translate K Diagram {Diagrama}
translate K OnlyMove {Només moure's}
translate K ActiveEquality {Igualtat d'oportunitats, posició activa}
translate K WhiteInitiative {Les blanques tenen la iniciativa}
translate K BlackInitiative {Les negres tenen la iniciativa}
translate K WhiteAttack {Les blanques tenen l'atac}
translate K BlackAttack {Les negres tenen l'atac}
translate K BetterIs {Millor és}
translate K WorseMove {Pitjor moviment}
translate K EquivalentMove {Moviment equivalent}

# Board search:
translate K BoardSearch {Escaquer de recerca}
translate K FilterOperation {Operació al filtre actual:}
translate K SearchAllOpenDatabases {Totes les bases de dades obertes}
translate K SearchAllSkipped {La cerca es va aturar després d'un error. %d No s'han cercat bases de dades obertes.}

# Choosing the databases a search runs on:
translate K SelectDatabases {Bases de dades}
translate K DBSelectTitle {Bases de dades per buscar}
translate K SelectDBPreset {Preestablert:}
translate K DBColumnName {Nom}
translate K DBColumnStatus {Estat}
translate K DBColumnGames {Jocs}
translate K DBColumnMemory {Memòria}
translate K DBColumnFile {Fitxer}
translate K DBColumnFolder {Carpeta}
translate K DBStatusOpen {Obre #%s}
translate K DBStatusClosed {No obert}
translate K DBSelectNone {No s'ha seleccionat cap base de dades}
translate K DBSelectOne {%s (base de dades %s)}
translate K DBSelectOneClosed {%s (no obert)}
translate K DBSelectMany {%s bases de dades - %s no obert}
translate K DBSelectPicked {%s seleccionat - %s no obert}
translate K DBSelectSearchMany {Buscant %s filtres de bases de dades.}
translate K DBSelectFailedOpen {%s no s'han pogut obrir les bases de dades i no s'han cercat: %s}
translate K DBSelectSets {Vistes}
translate K DBSelectSetsHint {Una vista mostra el resultat d'una cerca en diverses bases de dades. Torneu a buscar-hi dins per refinar-lo.}
translate K DBSelectSet {Veure}
translate K DBSelectSetUse {Cerca en aquesta vista}
translate K DBSelectSetClose {Vista tancada}
translate K MergedListTitle {Llista de jocs combinada}
translate K MergedViewTitle {Veure %s}
translate K MergedPrev {Pàgina anterior}
translate K MergedNext {Pàgina següent}
translate K MergedStatus {%s bases de dades, %s jocs; mostrant %s}
translate K Number {Número}
translate K MergedCopyPgn {Copia els jocs com a PGN}
translate K MergedOneList {Una llista per defecte}
translate K MergedDatabases {Bases de dades (%s)}
translate K MergedPagerAuto {Automàtic (%s fitxers)}
translate K MergedPagerAll {Tots els jocs}
translate K MergedPagerCustom {Personalitzat… %s}
translate K MergedPagerCustomAsk {Personalitzat…}
translate K MergedPagerRows {Jocs per pàgina:}
translate K MergedPagerPage {Pàgina %s de %s}
translate K MergedMembersTitle {Bases de dades}
translate K MergedMembersAdd {Afegeix una base de dades...}
translate K MergedMembersRemove {Eliminar}
translate K MergedNoSet {Aquesta vista no és el resultat d'una cerca, de manera que no té bases de dades per editar.}
translate K MergedChainGone {Les cerques que van fer aquesta vista ja no estan disponibles, de manera que no es pot portar una base de dades al mateix resultat.}
translate K MergedReplay {Aplicant les cerques a %s}
translate K MergedStaleDatabase {Es va tancar una base de dades d'aquesta llista. Torneu a cercar per actualitzar la llista.}
translate K MergedFlagFailed {%s dels %s jocs no s'han pogut canviar: %s}
translate K SearchSetName {Veure %s · %s}
translate K DBPresetReplace {Existeix un valor predefinit amb aquest nom — Desa el substitueix.}
translate K DBPresetHint {Preemplenat de les bases de dades seleccionades; editeu el nom per desar un segon valor predefinit a les mateixes bases de dades.}
translate K DBPresetDelete {Vols suprimir el valor predefinit "%s"?}
translate K SearchResultGone {La partida d'on prové aquest resultat ja no és en aquesta base de dades.}
translate K FilterAnd {Y (Restringir filtre)}
translate K FilterOr {O (Afegir al filtre)}
translate K FilterIgnore {IGNORAR (Posar a zero el filtre)}
translate K FilterInvert {Invertir}
translate K SearchType {Tipus de recerca:}
translate K SearchBoardExact {Posició exacta (totes les peces a les mateixes caselles)}
translate K SearchBoardPawns {Peons (igual material, tots els peons a les mateixes caselles)}
translate K SearchBoardFiles {Columnes (igual material, tots els peons a les mateixes columnes)}
translate K SearchBoardAny {Qualsevol (igual material, peons i peces a qualsevol lloc)}
translate K SearchInRefDatabase { Cerca a la base }
translate K LookInVars {Mirar a les variants}

# Moves search:
translate K MovesSearchHint {SAN es mou en ordre, p. e4 e5 Nf3. "?" coincideix amb qualsevol moviment.}
translate K LastMoveIsMate {L'últim moviment és company}

# Material search:
translate K MaterialSearch {Cerca per Material}
translate K Material {Material}
translate K Patterns {Patrons}
translate K Zero {Zero}
translate K Any {Qualsevol}
translate K CurrentBoard {Escaquer Actual}
translate K CommonEndings {Finals comuns}
translate K CommonPatterns {Patrons comuns}
translate K MaterialDiff {Diferencia de material}
translate K squares {caselles}
translate K SameColor {Igual color}
translate K OppColor {Color contrari}
translate K Either {Qualsevol}
translate K MoveNumberRange {Rang de nombre de jugades}
translate K MatchForAtLeast {Coincideix quan menys}
translate K HalfMoves {mitges jugades}

# Common endings in material search:
translate K EndingPawns {Finals de peons}
translate K EndingRookVsPawns {Torre vs. peó(ns)}
translate K EndingRookPawnVsRook {Torre i 1 peó vs. torre}
translate K EndingRookPawnsVsRook {Torre i peó(ns) vs. torre}
translate K EndingRooks {Finals de torre vs. torre}
translate K EndingRooksPassedA {Finals de torre vs. torre amb peó passat}
translate K EndingRooksDouble {Finals de dues torres}
translate K EndingBishops {Finals d'alfil vs. alfil}
translate K EndingBishopVsKnight {Finals d'alfil vs. cavall}
translate K EndingKnights {Finals de cavall vs. cavall}
translate K EndingQueens {Finals de dama vs. dama}
translate K EndingQueenPawnVsQueen {Dama i 1 peó vs. dama}
translate K BishopPairVsKnightPair {Mig joc de dos alfils vs. dos cavalls}

# Common patterns in material search:
translate K PatternWhiteIQP {PDA blanc}
translate K PatternWhiteIQPBreakE6 {PDA blanc: d4-d5 ruptura vs. e6}
translate K PatternWhiteIQPBreakC6 {PDA blanc: d4-d5 ruptura vs. c6}
translate K PatternBlackIQP {PDA negre}
translate K PatternWhiteBlackIQP {PDA blanc vs. PDA negre}
translate K PatternCoupleC3D4 {Parella de peons aïllats blancs c3+d4}
translate K PatternHangingC5D5 {Peons penjants negres a c5 i d5}
translate K PatternMaroczy {Anell de Maroczy (amb peons a c4 i e4)}
translate K PatternRookSacC3 {Sacrifici de torre a c3}
translate K PatternKc1Kg8 {O-O-O vs. O-O (Rc1 vs. Rg8)}
translate K PatternKg1Kc8 {O-O vs. O-O-O (Rg1 vs. Rc8)}
translate K PatternLightFian {Fianchettos de caselles blanques (Alfil-g2 vs. Alfil-b7)}
translate K PatternDarkFian {Fianchettos de caselles negres (Alfil-b2 vs. Alfil-g7)}
translate K PatternFourFian {Quatre Fianchettos (Alfils a b2,g2,b7,g7)}

# Game saving:
translate K SaveExtraTagsHint {Etiquetes addicionals: (format d'exemple: Anotador "Anand, V")}
translate K Today {Avui}
translate K ClassifyGame {Classificar partida}

# Setup position:
translate K EmptyBoard {Escaquer buit}
translate K InitialBoard {Escaquer inicial}
translate K Chess960Position: {Posició Chess960 (0-959):}
translate K SideToMove {Bàndol que mou}
translate K MoveNumber {Jugada número}
translate K Castling {Enroc}
translate K EnPassantFile {Columna al pas}
translate K ClearFen {Treure FEN}
translate K PasteFen {Enganxar FEN}

translate K SaveAndContinue {Desar (enregistrar) i continuar}
translate K DiscardChangesAndContinue {Descartar \n canvis i continuar}
translate K GoBack {Tornar enrera}

# Replace move dialog:
translate K ReplaceMove {Substituir jugada}
translate K AddNewVar {Afegir nova variant}
translate K NewMainLine {Nova Línia Principal}
translate K ReplaceMoveMessage {Ja existeix una jugada.

Pots substituir-la, descartant totes les jugades posteriors, o afegir-la com una nova variant.

(Pots evitar seguir veient aquest missatge en el futur desactivant l'opció "Preguntar abans de substituir moviments" al menú Opcions: Jugades.)}

# Make database read-only dialog:
translate K ReadOnlyDialog {Si fas que aquesta base de dades sigui només de lectura no es permetran fer canvis. No es podran desar o substituir partides, i no es podran alterar les senyals d'esborrat. Qualsevol ordenació o classificació per ECO serà temporal.

Pots recuperar fàcilment el mode d'escriptura tancant-la i obrint-la de nou.

Realment vols fer que aquesta base de dades sigui només de lectura?}

# Clear game dialog:
translate K ClearGameDialog {Aquesta partida ha estat modificada.

Realment vols continuar i eliminar els canvis fets?
}

# Exit dialog:
translate K ExitDialog {Vols sortir de l'Scid?}
translate K ExitUnsaved {La següent base de dades té canvis a partides no desades. Si surts ara es perdran aquests canvis.}

# Import window:
translate K PasteCurrentGame {Enganxar partida actual}
translate K ImportHelp1 \
  {Introduir o enganxar una partida en format PGN al marc superior.}
translate K ImportHelp2 \
  {Qualsevol error important la partida es mostrarà aquí.}
translate K OverwriteExistingMoves {Sobreescriure jugades existents?}

# ECO Browser:
translate K ECOAllSections {totes les divisions ECO}
translate K ECOSection {divisió ECO}
translate K ECOSummary {Resum de}
translate K ECOFrequency {Freqüencia dels subcodis per}

# Opening Report:
translate K OprepReportFor {Informe per}
translate K OprepTitle {Informe de l'obertura}
translate K OprepReport {Informe}
translate K OprepGenerated {Generat per}
translate K OprepStatsHist {Estadístiques e Historia}
translate K OprepStats {Estadístiques}
translate K OprepStatAll {Totes les partides referides}
translate K OprepStatBoth {Ambdues amb Elo}
translate K OprepStatSince {Des de}
translate K OprepOldest {Partides més antigues}
translate K OprepNewest {Partides més noves}
translate K OprepPopular {Popularitat actual}
translate K OprepFreqAll {Freqüencia a tots els anys: }
translate K OprepFreq1   {Des de l'últim any fins avui:     }
translate K OprepFreq5   {En els últims 5 anys fins avui:   }
translate K OprepFreq10  {En els últimos 10 anys fins avui:  }
translate K OprepEvery {un cop cada %u partides}
translate K OprepUp {puja un %u%s respecte al total d'anys}
translate K OprepDown {baixa un %u%s respecte al total d'anys}
translate K OprepSame {no hi han canvis respecte al total d'anys}
translate K OprepMostFrequent {Jugadors més freqüents}
translate K OprepMostFrequentOpponents {Rivals més freqüentes}
translate K OprepRatingsPerf {Elo i Rendiment}
translate K OprepAvgPerf {Promig Elo i rendiment}
translate K OprepWRating {Elo de les blanques}
translate K OprepBRating {Elo de les negres}
translate K OprepWPerf {Rendiment de les blanques}
translate K OprepBPerf {Rendiment de les negres}
translate K OprepHighRating {Partida amb el promig d'Elo més gran}
translate K OprepTrends {Tendencies de Resultats}
translate K OprepResults {Resultat de duracions i freqüencies}
translate K OprepLength {Duració de la partida}
translate K OprepFrequency {Freqüencia}
translate K OprepWWins {Blanques guanyen: }
translate K OprepBWins {Negres guanyen:  }
translate K OprepDraws {Taules:        }
translate K OprepWholeDB {al conjunt de la base de dades}
translate K OprepShortest {Victòries més curtes}
translate K OprepMovesThemes {Jugades i temes}
translate K OprepMoveOrders {Línies de jugades que arriben a la posició de l'informe}
translate K OprepMoveOrdersOne \
  {Només hi ha una línia de jugades que arriba fins aquesta posició:}
translate K OprepMoveOrdersAll \
  {Hi han %u línies que arriben a aquesta posició:}
translate K OprepMoveOrdersMany \
  {Hi han %u línies que arriben a aquesta posició. Les %u més comuns son:}
translate K OprepMovesFrom {Jugades des de la posició de l'informe}
translate K OprepMostFrequentEcoCodes {Obertures més freqüents}
translate K OprepThemes {Temes Posicionals}
translate K OprepThemeDescription {Freqüencia dels temes a les primeres %u jugades de cada partida}
translate K OprepThemeSameCastling {Enroc al mateix flanc}
translate K OprepThemeOppCastling {Enrocs a flancs diferents}
translate K OprepThemeNoCastling {El dos Reis sense enrocar}
translate K OprepThemeKPawnStorm {Avalantxa dels peons del Rei}
translate K OprepThemeQueenswap {Canvi de Dames}
translate K OprepThemeWIQP {Peó de dama aïllat de les blanques}
translate K OprepThemeBIQP {Peón de dama aïllat de les negres}
translate K OprepThemeWP567 {Peons blancs a 5/6/7ª fila}
translate K OprepThemeBP234 {Peons negres a 2/3/4ª fila}
translate K OprepThemeOpenCDE {Columnes c/d/e obertes}
translate K OprepTheme1BishopPair {Un bàndol te parella d'alfils}
translate K OprepEndgames {Finals}
translate K OprepReportGames {Informe de partides}
translate K OprepAllGames {Totes les partides}
translate K OprepEndClass {Tipus de finales d'acord a l'última posició de les partides}
translate K OprepTheoryTable {Taula de Teoria}
translate K OprepTableComment {Generada a partir de les %u partides amb millor Elo.}
translate K OprepExtraMoves {Annotació extra de moviments a la taula de teoria}
translate K OprepMaxGames {Màxim de partides a la taula de teoria}
translate K OprepMergeMoves {Límit de moviment per a jocs combinats}
translate K OprepMergeUnique {Combina només jocs únics}
translate K OprepViewHTML {Veure HTML}

# Player Report:
translate K PReportTitle {Informe del jugador}
translate K PReportColorWhite {amb les peces blanques}
translate K PReportColorBlack {amb les peces negres}
translate K PReportMoves {%s després}
translate K PReportOpenings {Obertures}
translate K PReportClipbase {Buidar el portapapers i copiar les partides}

# Piece Tracker window:
translate K TrackerSelectSingle {El botó esquerra selecciona la peça.}
translate K TrackerSelectPair {El botó esquerra selecciona la peça; el botón dret també selecciona la germana.}
translate K TrackerSelectPawn {El botó esquerra selecciona el peó; el botó dret selecciona els 8 peons.}
translate K TrackerStat {Estadística}
translate K TrackerGames {% de partides amb jugada a aquesta cassella}
translate K TrackerTime {% de temps cap aquesta cassella}
translate K TrackerMoves {Jugades}
translate K TrackerMovesStart {Escriu el número de la jugada des d'on començar la recerca.}
translate K TrackerMovesStop {Escriu el número de la jugada on s'ha d'aturar la recerca.}

# Game selection dialogs:
translate K SelectAllGames {Totes les partides de la base de dades}
translate K SelectFilterGames {Només les partides filtrades}
translate K SelectTournamentGames {Només les partides de l'actual torneig}
translate K SelectOlderGames {Només partides antigues}

# Delete Twins window:
translate K TwinsNote {Per a ser duplicades, dos partides han de tenir quan menys els mateixos dos jugadors i els criteris que fixis a sota. Quan es troba un parell de duplicades, es borra la partida més curta. Suggeriment: es millor fer la correcció ortogràfica de la base de dades abans d'iniciar l'esborrat de duplicades, per que millora la seva detecció.}
translate K TwinsCriteria {Criteris: Les partides duplicades han de tenir...}
translate K TwinsWhich {Partides a examinar}
translate K TwinsColors {Jugadors amb igual color?}
translate K TwinsEvent {Mateix torneig?}
translate K TwinsSite {Mateix lloc?}
translate K TwinsRound {Mateixa ronda?}
translate K TwinsYear {Mateix any?}
translate K TwinsMonth {Mateix mes?}
translate K TwinsDay {Mateix día?}
translate K TwinsResult {Mateix resultat?}
translate K TwinsECO {Mateix codi ECO?}
translate K TwinsMoves {Mateixes jugades?}
translate K TwinsPlayers {Comparant noms de jugadors:}
translate K TwinsPlayersExact {Trobo exactes}
translate K TwinsPlayersPrefix {Només les primeres 4 lletres}
translate K TwinsWhen {Quan es borren partides duplicades}
translate K TwinsSkipShort {Ignorar totes les partides amb menys de 5 jugades?}
translate K TwinsUndelete {Treure en primer lloc marques d'esborrat?}
translate K TwinsSetFilter {Posar al filtre totes les partides esborrades?}
translate K TwinsComments {Saltar sempre partides amb comentaris?}
translate K TwinsVars {Saltar sempre partides amb variants?}
translate K TwinsDeleteWhich {Quina partida esborrar:}
translate K TwinsDeleteShorter {Partida més curta}
translate K TwinsDeleteOlder {Número de partida més petit}
translate K TwinsDeleteNewer {Número de partida més gran}
translate K TwinsDelete {Esborrar partides}

# Name editor window:
translate K NameEditType {Tipus de dada a editar}
translate K NameEditSelect {Partides a editar}
translate K NameEditReplace {Reemplaçar}
translate K NameEditWith {amb}
translate K NameEditMatches {Ja hi son: Presionar Ctrl+1 a Ctrl+9 per seleccionar-ne}
translate K NameEditWildcard {Comodí per als noms: * = qualsevol caràcter (1* = comença amb 1, *Whelan = acaba amb Whelan)}

# Check games window:
translate K CheckGames {Veure partides}
translate K CheckGamesWhich {Veure partides}
translate K CheckAll {Totes les partides}
translate K CheckSelectFilterGames {Només partides al filtre}

# Classify window:
translate K Classify {Classificar}
translate K ClassifyWhich {Classificar per codi ECO}
translate K ClassifyAll {Totes les partides (sobreescriure codi ECO)}
translate K ClassifyYear {Totes les partides jugades a l'últim any}
translate K ClassifyMonth {Totes les partides jugades a l'últim mes}
translate K ClassifyNew {Només les partides sense codi ECO}
translate K ClassifyCodes {Codi ECO a utilitzar}
translate K ClassifyBasic {Només codi bàsic ("B12", ...)}
translate K ClassifyExtended {Extensions Scid ("B12j", ...)}
translate K ClassifyResult {Classificació ECO completa: joc(s) de $resultat actualitzat.}

# Compaction:
translate K NameFile {Arxiu de noms}
translate K GameFile {Arxiu de partides}
translate K Names {Noms}
translate K Unused {No utilitzat}
translate K SizeKb {Tamany (kb)}
translate K CurrentState {Estat actual}
translate K AfterCompaction {Després de la compactació}
translate K CompactNames {Compactar arxiu de noms}
translate K CompactGames {Compactar arxiu de partides}
translate K NoUnusedNames "No hi han noms sense utilitzar, per tant l'arxiu de noms ja està compactat."
translate K NoUnusedGames "L'arxiu ja està totalment compactat."
translate K GameFileCompacted {L'arxiu de partides de la base de dades ha estat compactada.}

# Sorting:
translate K SortCriteria {Criteri}
translate K AddCriteria {Afegir criteri}
translate K CommonSorts {Ordenacions habituals}
translate K Sort {Ordenar}

# Exporting:
translate K AddToExistingFile {Afegir partides a un arxiu existent?}
translate K ExportComments {Exportar comentaris?}
translate K ExportVariations {Exportar variants?}
translate K IndentComments {Sangrar comentaris?}
translate K IndentVariations {Sangrar variants?}
translate K ExportColumnStyle {Estil de columna (una jugada per línia)?}
translate K ExportSymbolStyle {Estil d'anotació simbólica:}
translate K ExportStripMarks {Treure marca de codis de cassella/fletxa dels comentaris?}
translate K OptionsExportEol {Finals de línia:}
translate K OptionsExportEolNative {Nadiu}
translate K OptionsPGNExport {Exportació PGN}
translate K OptionsTagOrderIntro {Ordre de les etiquetes PGN restants en escriure un joc. La llista de set etiquetes sempre s'escriu primer, segons l'estàndard PGN.}
translate K OptionsTagOrderStr {Llista de set etiquetes (fixada): Esdeveniment, Lloc, Data, Ronda, Blanc, Negre, Resultat}
translate K OptionsTagOrderWhite {Classificació blanca}
translate K OptionsTagOrderBlack {Classificació negra}
translate K OptionsTagOrderOthers {Altres etiquetes}
translate K OptionsTagOrderSort {Ordena altres etiquetes alfabèticament (en cas contrari, ordre original)}
translate K Up {Amunt}
translate K Down {Avall}

# Goto game/move dialogs:
translate K LoadGameNumber {Entra el número de la partida a carregar:}
translate K GotoMoveNumber {Anar a la jugada número:}

# Copy games dialog:
translate K CopyAllGames {Copia totes les jugades a}
translate K CopyGames {Copiar partides}
translate K CopyConfirm {
 Realment vols copiar les [::utils::thousands $nGamesToCopy] partides fitrades
 de la base de dades "$fromName"
 a la base de dades "$targetName"?
}
translate K CopyErr {No es poden copiar les partides}
translate K CopyErrSource {la base de dades font}
translate K CopyErrTarget {la base de dades de desti}
translate K CopyErrNoGames {no te partides al filtre}
translate K CopyErrReadOnly {es de només lectura}
translate K CopyErrNotOpen {no està oberta}

# Colors:
translate K LightSquares {Caselles blanques}
translate K DarkSquares {Caselles negres}
translate K PickColorFromScreen {Trieu el color de la pantalla}
translate K SaveCurrentColors {Desa els colors actuals}
translate K SaveCurrentColorsHint {Afegiu els colors actuals del tauler a la llista predefinida}
translate K RemoveSavedColor {Elimina aquest valor predefinit de color desat}
translate K ColorPresetExists {Aquests colors ja estan desats com a %d predefinit}
translate K SelectedSquares {Caselles seleccionades}
translate K SuggestedSquares {Caselles de jugada suggerida}
translate K WhitePieces {Peces blanques}
translate K BlackPieces {Peces negres}
translate K WhiteBorder {Vora blanques}
translate K BlackBorder {Vora negres}

# Novelty window:
translate K FindNovelty {Trobar Novetat}
translate K Novelty {Novetat}
translate K NoveltyInterrupt {Recerca de novetat interrompuda}
translate K NoveltyNone {Cap novetat trobada en aquesta partida}
translate K NoveltyHelp {
L'Scid trobarà la primera jugada de l'actual partida que representi una posició no existent a la base de dades seleccionada o al llibre d'obertures ECO.
}

# Sounds configuration:
translate K SoundsFolder {Directori d'arxius de so}
translate K SoundsFolderHelp {El directori ha de tenir els arxius King.wav, a.wav, 1.wav, etc}
translate K SoundsTheme {Tema sonor}
translate K SoundsThemeDefault {Per defecte (Scid)}
translate K SoundsThemeHelp {Els sons de moviment/esdeveniment provenen del tema seleccionat. Per afegir un tema personalitzat, copieu una carpeta dels vostres propis sons al directori de temes.}
translate K SoundsAnnounceOptions {Opcions d'anunci de jugades}
translate K SoundsAnnounceNew {Anunciar noves jugades quan estiguin fetes}
translate K SoundsMoveSoundOnly {Mou només el so (desactiva els anuncis)}
translate K SoundsAnnounceForward {Anunciar jugades quan avancem una jugada}
translate K SoundsAnnounceBack {Anunciar jugada quan rectifiquem o retrocedim una jugada}
translate K SoundsAnnotationCues {Indicis sonors per a anotacions (!!, !, !?, ?!, ?, ??) i comentaris en avançar}
translate K SoundsSoundDisabled {L'Scid no ha pogut trobar el paquet d'àudio Snack al inicialitzar;\nEl so està desactivat.}

# Upgrading databases:
translate K Upgrading {Actualització}
translate K ConfirmOpenNew {
Aquest es un format de base de dades antico (Scid 3) que no es pot obrir amb Scid 4, pero ja s'ha creat una versión en el format nou (Scid 4).

Vols abrir la versió de format nou de la base de dades?
}
translate K ConfirmUpgrade {
Aquesta es una base de dades en un format antic (Scid 3). S'ha de crear una versió amb el nou format abans de poder utilitzar-la a Scid 4.

L'actualització crearà una nova versió de la base de dades.

Pot trigar temps, pero només cal fer-ho un cop. Pots cancelar si triga massa temps.

Vols actualitzar aquesta base de dades ara?
}

# Recent files options:
translate K RecentFilesMenu {Nombre d'arxius recents al menú Arxiu}
translate K RecentFilesExtra {Nombre d'arxius recents al submenú extra}

# My Player Names options:
translate K MyPlayerNamesDescription {Escriu una llista de noms alternatius per jugador, un nom per cada línia. Es permeten comodins (per exemple "?" per un caracter, "*" per varis caracters).
Cada cop que es carregui una partida amb un jugador de la llista es girarà l'escaquer, si fos necessari, per veure la partida des de la perspectiva del jugador.
}

# Computer Tournament:
translate K configComp {Configura el torneig}
translate K Tournament {Torneig}
translate K Available {Disponible}
translate K Selected {Seleccionat}
translate K RoundRobin {Round Robin}
translate K Gauntlet {Guantlet}
translate K CompGameNext {Següent joc:}
translate K TimeperGame {Temps per\Joc}
translate K TimeperMove {Temps per\Moviment}
translate K compStoreTime {Hora de la botiga:}
translate K Clock {Rellotge}
translate K compConcurrent {Jocs simultanis:}
translate K compShowBoards {Mostra els taulers}
translate K compCarousel {Sistema de carrusel}
translate K compSaveEval {Guardar l'avaluació}
translate K compCanceledGames {Partits cancel·lats o esgotats:}
translate K Replay {Repetició}
translate K compStart {Comença}
translate K compSave {Estalvia després de cada joc}
translate K compStop {Atura després del final\de l'acte. joc}
translate K compRunning {Torneig en curs}
translate K Restart {Reinicieu}
translate K compFinished {Torneig acabat}
translate K compStopped {Torneig aturat}
translate K compForceDraw {Forçar empat}
translate K compForceResign {Forçar la rendició}
translate K compAfterMove {Després del moviment:}
translate K compNumMoves {Núm. de moviments:}
translate K compScoreLess {Puntuació inferior a:}
translate K compScoreGreater {Puntuació superior a:}
translate K compRepeatReverse {Repetir en sentit invers}

#Coach
translate K showblunderexists {Mostrar ficada de pota}
translate K showblundervalue {Mostrar valor de la ficada de pota}
translate K showscore {Mostrar marcador}
translate K coachgame {Entrenador}
translate K white {blanques}
translate K black {negres}
translate K both {ambdos}
translate K configurePlayEngine {Juga contra el motor}
translate K UseChessClock {Utilitza el rellotge d'escacs}
translate K Play {Jugar}
translate K Noblunder {Sense errors}
translate K blunder {Ficades de pota}
translate K Noinfo {-- Sense informació --}
translate K moveblunderthreshold {La jugada es un error si la pèrdua de puntuació es més gran que }
translate K limitanalysis {Temps límit per l'anàlisi del motor}
translate K seconds {segons}
translate K Abort {Abortar}
translate K Resume {Reanudar}
translate K OutOfOpening {Fora de l'obertura}
translate K NotFollowedLine {No segueixes la línia}
translate K DoYouWantContinue {Vols continuar?}
translate K CoachIsWatching {Entrenador}
translate K Ponder {Pensar sempre (motor)}
translate K LimitELO {Limitar força ELO}
translate K DubiousMovePlayedTakeBack {Jugada dubtosa, vols rectificar?}
translate K WeakMovePlayedTakeBack {Jugada fluixa, vols rectificar?}
translate K BadMovePlayedTakeBack {Jugada dolenta, vols rectificar?}
translate K Iresign {Abandono}
translate K ResultSaved {Resultat guardat}
translate K yourmoveisnotgood {la teva jugada es dolenta}
translate K EndOfVar {Fi de la variant}
translate K Openingtrainer {Entrenador d'obertures}
translate K DisplayCM {Mostra jugades possibles}
translate K DisplayCMValue {Mostra valor de les jugades possibles}
translate K DisplayOpeningStats {Mostra estadístiques}
translate K ShowReport {Mostra informe}
translate K NumberOfGoodMovesPlayed {jugades bones fetes}
translate K NumberOfDubiousMovesPlayed {jugades dubtoses fetes}
translate K NumberOfMovesPlayedNotInRepertoire {jugades fetes fora del repertori}
translate K NumberOfTimesPositionEncountered {vegades trobada la posició}
translate K PlayerBestMove  {Permet únicament les millors jugades}
translate K OpponentBestMove {El contrari juga les millors jugades}
translate K OnlyFlaggedLines {Només línies marcades}
translate K resetStats {Reinicia estadístiques}
translate K Repertoiretrainingconfiguration {Configuració del repertori d'entrenament}
translate K Loadingrepertoire {Carregant repertori}
translate K Movesloaded {Jugades carregades}
translate K Repertoirenotfound {Repertori no trobat}
translate K Openfirstrepertoirewithtype {Obrir primer una base amb una icona/tipus de repertori al costat dret}
translate K Movenotinrepertoire {La jugada no està al repertori}
translate K PositionsInRepertoire {Posicions al repertori}
translate K PositionsNotPlayed {Posicions no jugades}
translate K PositionsPlayed {Posicions jugades}
translate K Success {Exits}
translate K DubiousMoves {Jugades dubtoses}
translate K OutOfRepertoire {Fora de repertori}
translate K ConfigureTactics {Configurar tàctica}
translate K ResetScores {Reiniciar marcadors (puntuacions)}
translate K LoadingBase {Cargant base}
translate K Tactics {Tàctica}
translate K ShowSolution {Mostrar resposta}
translate K NextExercise {Proper exercici}
translate K PrevExercise {Exercici anterior}
translate K StopTraining {Atura l'entrenament}
translate K Next {Següent}
translate K ResettingScore {Reiniciant marcador}
translate K LoadingGame {Cargant partida}
translate K MateFound {Trobat mat}
translate K BestSolutionNotFound { NO s'ha trobat la millor resposta!}
translate K MateNotFound {Mat no trobat}
translate K ShorterMateExists {Existeix un mat més curt}
translate K ScorePlayed {Marcador jugat}
translate K Expected {Esperat}
translate K ChooseTrainingBase {Escollir base d'entrenament}
translate K Thinking {Pensant}
translate K AnalyzeDone {Anàlisi fet}
translate K WinWonGame {Guanya la partida guanyada}
translate K TacticsEngineStartFail {No s'ha pogut iniciar el motor de tàctica: %s}
translate K TacticsEngineGone {El motor de tàctica s'ha aturat: %s}
translate K TacticsNoAssessment {El motor no ha retornat cap avaluació per a aquesta posició}
translate K Lines {Línies}
translate K ConfigureUCIengine {Configurar motor UCI}
translate K SpecificOpening {Obertura específica}
translate K StartNewGame {Iniciar nova partida}
translate K Opening {Obrint}
translate K StartFromCurrentPosition {Iniciar des de la posició actual}
translate K ShowDigitalClock {Show digital clock}
translate K ClockFromGame {Start from the time recorded in the game}
translate K ClocksContinued {Clocks continued from the game}
translate K ClocksRestarted {Clocks restarted}
translate K FixedDepth {Profunditat fixe}
translate K Nodes {Nodes} 
translate K Depth {Profunditat}
translate K Time {Temps} 
translate K SecondsPerMove {Segons per jugada}
translate K Engine {Motor}
translate K TimeMode {Mode de temps}
translate K TimeBonus {Temps + bonus}
translate K TimeMin {min}
translate K TimeSec {seg}
translate K AllExercisesDone {Tots els exercicis fets}
translate K FindOpeningErrors {Trobar errors als primers }
translate K MarkTacticalExercises {Marca exercicis tàctics}
translate K UseBook {Utilitzar llibre d'obertures}
translate K MultiPV {Múltiples Variants}
translate K Hash {Memòria Hash}
translate K OwnBook {Utilitzar el llibre del motor}
translate K BookFile {Llibre d'obertures}
translate K AddScoreToShortAnnotations {Afegir puntuació per anotaciones curtes}
translate K AddScoreToAllMoves {Afegiu puntuació a tots els moviments}
translate K Export {Exportar}
translate K BookPartiallyLoaded {Llibre carregat parcialment}
# Opening names used in tacgame.tcl
translate K Reti {Obertura Reti}
translate K English {Obertura Anglesa}
translate K d4Nf6Miscellaneous {1.d4 Cf6 altres}
translate K Trompowsky {Obertura Trompowsky}
translate K Budapest {Gambit Budapest}
translate K OldIndian {Defensa India Antiga}
translate K BenkoGambit {Gambit Benko}
translate K ModernBenoni {Defensa Benoni Moderna}
translate K DutchDefence {Defensa Holandesa}
translate K Scandinavian {Defensa Escandinava}
translate K AlekhineDefence {Defensa Alekhine}
translate K Pirc {Defensa Pirc}
translate K CaroKann {Defensa Caro-Kann}
translate K CaroKannAdvance {Defensa Caro-Kann, Variant de l'avançament}
translate K Sicilian {Defensa Siciliana}
translate K SicilianAlapin {Defensa Siciliana, Variant Alapin}
translate K SicilianClosed {Defensa Siciliana, Variant Tancada}
translate K SicilianRauzer {Defensa Siciliana, Variant Rauzer}
translate K SicilianDragon {Defensa Siciliana, Variant del Drac}
translate K SicilianScheveningen {Defensa Siciliana, Variant Scheveningen}
translate K SicilianNajdorf {Defensa Siciliana, Variant Najdorf}
translate K OpenGame {Obertura Oberta}
translate K Vienna {Obertura Vienesa}
translate K KingsGambit {Gambit de Rei}
translate K RussianGame {Partida Rusa}
translate K ItalianTwoKnights {Obertura Italiana, Variant dels Dos Cavalls}
translate K Spanish {Obertura Espanyola}
translate K SpanishExchange {Obertura Espanyola, Variant del Canvi}
translate K SpanishOpen {Obertura Espanyola}
translate K SpanishClosed {Obertura Espanyola, Variant Tancada}
translate K FrenchDefence {Defensa Francesa}
translate K FrenchAdvance {Defensa Francesa, Variant de l'Avançament}
translate K FrenchTarrasch {Defensa Francesa, Variant Tarrasch}
translate K FrenchWinawer {Defensa Francesa, Variant Winawer}
translate K FrenchExchange {Defensa Francesa, Variant del canvi}
translate K QueensPawn {Obertura de Peó de Dama}
translate K Slav {Defensa Eslava}
translate K QGA {Gambit de Dama Acceptat}
translate K QGD {Gambit de Dama Declinat}
translate K QGDExchange {Gambit de Dama Declinat, Variant del Canvi}
translate K SemiSlav {Defensa Semi-Eslava del Gambit de Dama Declinat}
translate K QGDwithBg5 {Gambit de Dama Declinat amb Ag5}
translate K QGDOrthodox {Gambit de Dama Declinat,  Defensa Ortodoxa}
translate K Grunfeld {Defensa Grünfeld}
translate K GrunfeldExchange {Defensa Grünfeld, Variant del canvi}
translate K GrunfeldRussian {Defensa Grünfeld, Variant Russa}
translate K Catalan {Catalana}
translate K CatalanOpen {Obertura Catalana}
translate K CatalanClosed {Obertura Catalana, Variant Tancada}
translate K QueensIndian {Defensa India de Dama}
translate K NimzoIndian {Obertura Nimzo-India}
translate K NimzoIndianClassical {Obertura Nimzo-India Clàssica}
translate K NimzoIndianRubinstein {Defensa Nimzo-India, Variant Rubinstein}
translate K KingsIndian {India de Rei}
translate K KingsIndianSamisch {Defensa India de Rei, Variant Sämisch}
translate K KingsIndianMainLine {India de Rei, Linia Principal}

# FICS
translate K ConfigureFics {Configurar FICS}
translate K FICSGuest {Autentificació com convidat}
translate K FICSServerPort {Port del servidor}
translate K FICSServerAddress {Adreça IP}
translate K FICSRefresh {Refresca}
translate K FICSTimesealPort {Port Timeseal}
translate K FICSSilence {Silenci}
translate K FICSOffers {Ofertes}
translate K FICSConsole {Consola}
translate K FICSGames {Partides}
translate K FICSUnobserve {Atura l'observació d'una partida}
translate K FICSProfile {Mostra la teva història i perfil}
translate K FICSRelayedGames {Partides ajornades}
translate K FICSFindOpponent {Cercar contrari}
translate K FICSTakeback {Retrocedeix}
translate K FICSTakeback2 {Retrocedeix 2}
translate K FICSInitTime {Temps inicial (min)}
translate K FICSIncrement {Increment (seg)}
translate K FICSRatedGame {Partida amb rating}
translate K FICSAutoColour {automàtic}
translate K FICSManualConfirm {confirma manualment}
translate K FICSFilterFormula {Filtrar amb fórmula}
translate K FICSIssueSeek {Panell de desafiaments}
translate K FICSChallenge {Desafiar}
translate K FICSAccept {acceptar}
translate K FICSDecline {refusar}
translate K FICSColour {Color}
translate K FICSSend {enviar}
translate K FICSConnect {Connectar}
translate K FICSdefaultuservars {Utilitza valors per defecte}
translate K FICSObserveconfirm {Vols observar la partida}
translate K FICSpremove {Activa pre-moviment}
translate K FICSObserve {Observa}
translate K FICSRatedGames {Partides avaluades}
translate K FICSUnratedGames {Partides no avaluades}
translate K FICSRated {Avaluada}
translate K FICSUnrated {No Avaluada}
translate K FICSRegisteredPlayer {Només perfils registrats}
translate K FICSFreePlayer {Només perfils gratuïts}
translate K FICSNetError {Error de xarxa\nNo es pot connectar amb }
translate K OptionsFICS {FICS}
translate K FICSTerminalColor {Color terminal}
translate K FICSTextColor {Color del text}

# Game review

# Correspondence Chess Dialogs:
translate K CCDlgCGeneraloptions {Opcions Generals}
translate K CCDlgLoginName  {Nom del perfil:}
translate K CCDlgPassword   {Contrasenya:}
translate K CCDlgShowPassword {Mostra contrasenya}

# Rotate the board (board context menu)
translate K IERotate  {Rotar}

translate K Board {Escaquer}
translate K showGameInfo {Mostrar informació de la partida}
translate K autoResizeBoard {Tamany automàtic de l'escaquer}
translate K DockTop {Moure amunt}
translate K DockBottom {Moure abaix}
translate K DockLeft {Moure a l'esquerra}
translate K DockRight {Moure a la dreta}
translate K Undock {Finestra flotant}
translate K Dock {Acobla}

# Switcher window
translate K AboutDatabase {Sobre aquesta base de dades}
translate K ChangeIcon {Canvia d'icona...}
translate K NewGameListWindow {Finestra de llista de noves partides}
translate K LoadatStartup {Carrega al engegar}

# Gamelist window
translate K ShowHideDB {Mostra/amaga bases de dades}
translate K ChangeFilter {Canvia filtre}
translate K ChangeLayout {Carrega/Desa/canvia criteris d'ordenació i disposició de columnes}
translate K ShowHideStatistic {Mostra/amaga estadístiques}
translate K BoardFilter {Mostra només partides que continguin aquesta mateixa posició}
translate K CopyGameTo {Copia partida a...}
translate K FindBar {Barra de cerca}
translate K FindCurrentGame {Troba partida actual}
translate K DeleteGame {Esborra partida}
translate K UndeleteGame {Desfés esborrar partida}
translate K ResetSort {Neteja criteri d'ordre}
translate K LayoutExists {El disseny '%s' ja existeix.}
translate K ConfirmDeleteLayout {Esteu segur que voleu suprimir el disseny '%s'?}
translate K NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate K ConfirmStripGames {Eliminar les anotacions de %d jocs seleccionats?}

translate K ConvertNullMove {Converteix jugades nul·les en comentaris}
translate K ExportNagComments {Escriu els símbols Lichess ignorats (millor moviment, pitjor moviment...) com a comentaris}
translate K SetupBoard {Configura posició}
translate K Rotate {Gira}
translate K SwitchColors {Canvia colors}
translate K FlipBoard {Gira tauler}
translate K Board3D {Tauler 3D}
translate K Board3DReset {Restableix}
translate K Board3DResetTip {Restableix la càmera a la vista predeterminada}
translate K Board3DZoomIn {Apropa}
translate K Board3DZoomOut {Allunya el zoom}
translate K Board3DDragToRotate {Arrossegueu per girar}
translate K Board3DScrollToZoom {Desplaceu-vos per fer zoom}
translate K ImportPGN {Importa partida en PGN}
translate K ImportingFiles {Important fitxers PGN a}
translate K ImportingFrom {Important des de}
translate K ImportingIn {Importa partides a}
translate K ChessBaseDatabases {Bases de dades de ChessBase}
translate K ExportToChessBase {Exporta a ChessBase}
translate K ChessBaseExportNote {Crea una base de dades ChessBase en el format 2CBH, que s'obre a ChessBase 17 (2022) i posteriors.}
translate K ExportingTo {S'està exportant a}
translate K Exported {Exportat}
translate K ExportLeftOut {Deixats de banda, ChessBase no els pot emmagatzemar: etiquetes %d, %d NAG addicionals, %d quadrats o fletxes no verdes, grogues o vermelles.}
translate K ImportExportFolderTitle {Importa o exporta bases de dades}
translate K SourceFolder {Carpeta d'origen:}
translate K DestinationFolder {Carpeta de destinació:}
translate K KeepFolderStructure {Manteniu l'estructura de carpetes}
translate K KeepFolderStructureHelp {Cada subcarpeta de la font obté la mateixa subcarpeta a la destinació.}
translate K AllInOneFolder {Tot en una carpeta}
translate K AllInOneFolderHelp {Cada base de dades va directament a la carpeta de destinació; els noms repetits obtenen _2, _3...}
translate K ConvertFolderNote {Cada fitxer .pgn, .2cbh i .cbh, subcarpetes incloses, es converteix en una nova base de dades Scid (.si5). Les bases de dades que ja estan a la destinació no es toquen.}
translate K FolderImport {Importació: els fitxers PGN i ChessBase es converteixen en bases de dades Scid}
translate K FolderExport {Exportació: les bases de dades Scid es converteixen en bases de dades ChessBase (2CBH)}
translate K ExportFolderNote {Cada base de dades Scid (.si5), subcarpetes incloses, es converteix en una nova base de dades ChessBase (.2cbh). Les bases de dades que ja estan a la destinació no es toquen.}
translate K Convert {Converteix}
translate K ChooseBothFolders {Trieu una carpeta d'origen existent i una carpeta de destinació existent.}
translate K AlreadyExistsSkipped {saltat, ja existeix}
translate K CannotRemoveFile {No s'ha pogut eliminar un fitxer de base de dades parcial:}
translate K ConvertFolderDone {Bases de dades creades: %d, saltat: %d, ha fallat: %d.}
translate K PgnAndChessBase {Fitxers PGN i ChessBase}
translate K ImportErrorsWarnings {Errors/avisos:}
translate K NoImportErrorsWarnings {sense errors ni advertències.}
translate K UseLastTag {Fes servir etiquetes\nde la partida anterior}
translate K Random {Aleatori}
translate K BackToMainline {Ves a la línia principal}
translate K LeaveVariant {Surt de la variant}
translate K Autoplay {Juga automàticament}
translate K ShowHideCoords {Mostra/amaga coordenades}
translate K ShowHideEvalBar {Mostra/amaga la barra d'avaluació}
translate K ShowHideMaterial {Mostra/amaga material}
translate K SelectMarker {Seleccioneu Marcador}
translate K FullScreen {Pantalla completa}
translate K FilterStatistic {Filtra estadístiques}
translate K MakeCorrections {Fes correccions}
translate K Surnames {Cognoms}
translate K Ambiguous {Ambigu}

#Preferences Dialog
translate K OptionsToolbar "Barra d'eines de la finestra principal"
translate K OptionsBoard "Escaquer"
translate K OptionsAnalysis {Anàlisi}
translate K OptionsSearch {Cerca}
translate K OptionsSearchKeepAbove {Manteniu les finestres de cerca a sobre de la finestra principal}
translate K OptionsSearchCloseAfter {Tanqueu una finestra de cerca després d'una cerca}
translate K OptionsMisc {Misc.}
translate K OptionsQuickFindOwnRow {Col·loqueu la barra de cerca ràpida a la seva pròpia fila}
translate K OptionsQuickFindOwnRowDesc {Mostra la barra de cerca de cerca ràpida en una fila separada a sota de la barra de menús en comptes d'ajudar a la barra superior.}
translate K OptionsEvalBarRange {Interval de la barra d'avaluació}
translate K OptionsBoardSize "Tamany de l'escaquer"
translate K OptionsBoardPieces "Estil de peces"
translate K OptionsInternationalization "Localització"
translate K OptionsTablebaseDir "Selecciona fins a 4 fitxers de base de taules:"

# Evaluation bar
translate K BestMoveArrow "Fletxa de la millor jugada"
translate K NewLocalEngine "+ Nou Motor ..."

# Batch Annotate
translate K BatchAnnotate {Anotació per lots}
translate K BatchEngineSelection {Selecció del motor}
translate K BatchChessEngine {Motor d'escacs:}
translate K BatchNumberOfInstances {Nombre d'instàncies:}
translate K BatchTimePerMove {Temps per moviment (s):}
translate K BatchAnnotateBlunders {Anoteu només errors}
translate K BatchBlunderThreshold {Llindar d'error:}
translate K BatchVariationLength {Durada de la variació (moviments):}
translate K BatchOpeningBook {Llibre d'obertura}
translate K BatchUseBook {Utilitza el llibre}
translate K BatchAnnotateVariations {Anotar variacions}
translate K BatchShortAnnotations {Anotacions breus}
translate K BatchAddScoreToShort {Afegiu puntuació a anotacions curtes}
translate K BatchClearOld {Esborra els comentaris i les variacions antigues}
translate K BatchInitializingEngines {Inicialitzant motors...}
translate K BatchAnalyzingGames {S'estan analitzant els jocs...}
translate K BatchProgress {Progrés d'anotacions per lots}
translate K BatchComplete {Anotació per lots completada!}
translate K BatchCancelled {S'ha cancel·lat l'anotació del lot}
translate K BatchStart {Comença}
translate K BatchCancel {Cancel·la}
translate K BatchCompleted {completat}
translate K BatchGames {jocs}
translate K BatchProcessed {processats}
translate K BatchUnscoredPlies {migs moviments sense veredicte: %s}
translate K TablebaseWindow {Finestra Tablebase}
translate K TBWinMoves {--- Moviments guanyadors ---}
translate K TBDrawMoves {--- Dibuix moviments ---}
translate K TBLossMoves {--- Moviments perduts ---}
translate K TBUnknownMoves {--- Moviments desconeguts ---}
translate K TBNoMoves {No s'han trobat moviments legals.}
translate K TBTooMany {Massa peces. La base de taula Lichess admet fins a 7 peces.}
translate K TBQuerying {Consultant l'API de Lichess...}
translate K TBError {S'ha produït un error en iniciar curl per consultar Lichess.}
translate K TBQueryError {Resposta no vàlida de l'API tablebase.}
translate K TBNotFound {No s'ha trobat la posició a la base de taules o error de l'API.}
translate K TBCategory {Categoria de la posició:}
translate K TBTrainingHidden {(Mode d'entrenament; els resultats estan ocults)}
translate K TBRefresh {Actualitza}
translate K TBLookupTitle {Cerca a la base de taules}
translate K TBResultTitle {Lichess Resultat de la base de taula final del joc}
translate K TBPosition {Posició:}
translate K TBBestMove {Millor moviment: %s}
translate K TBLookupFailed {No s'ha pogut consultar la base de taules: %s}
translate K TBEmptyResponse {La base de taules ha retornat una resposta buida.\n\nAixò normalment significa que la sol·licitud s'ha bloquejat (proxy, tallafoc o antivirus) o que la connexió de xarxa ha fallat. Si us plau, torna-ho a provar.}
translate K TBUnexpectedResponse {Resposta inesperada de la base de taules:}
translate K TBNoCategory {No s'ha pogut llegir la resposta de la base de taules (sense camp de categoria):}
translate K TBWin {Aquesta posició és **guanyadora** per a %s.}
translate K TBWinDTZ {La posició es pot guanyar en %s mitges moviments fins al següent moviment de captura o peó.}
translate K TBWinMate {Compatibilitat forçada en %s mitges moviments.}
translate K TBLoss {Aquesta posició està **perdent** per a %s (guanyant per a %s).}
translate K TBLossDTZ {%s pot guanyar en %s mitges moviments fins al següent moviment de captura o peó.}
translate K TBLossMate {%s té una parella forçada en %s mitges moviments.}
translate K TBDraw {Aquesta posició és un **empat** amb un joc perfecte.}
translate K TBCursedWin {Aquesta posició és una **victòria maleïda** per a %s.}
translate K TBCursedWinWhy {Mentre guanyi tècnicament, s'aconseguirà la regla dels 50 moviments abans de la conversió, tret que l'oponent cometi un error.}
translate K TBBlessedLoss {Aquesta posició és una **beneguda pèrdua** per a %s.}
translate K TBBlessedLossWhy {Mentre perd tècnicament, %s pot forçar un empat per la regla dels 50 moviments amb una defensa perfecta.}
translate K TBMaybeWin {Aquesta posició és una **probable victòria** per a %s (anàlisi parcial de 8 persones).}
translate K TBMaybeWinWhy {L'anàlisi de la base de taula és incompleta per a aquesta posició de 8 persones, però les dades disponibles suggereixen una posició guanyadora.}
translate K TBMaybeLoss {Aquesta posició és una **pèrdua probable** per a %s (anàlisi parcial de 8 persones).}
translate K TBMaybeLossWhy {L'anàlisi de la base de taula és incompleta per a aquesta posició de 8 persones, però les dades disponibles suggereixen una posició perduda.}
translate K TBDistanceToConversion {Distància fins a la conversió: %s mig moviments.}
translate K TBOutsideCoverage {Aquesta posició està fora de la cobertura de la base de taula.}
translate K TBSyzygyWin {Aquesta posició és **guanyadora** per a %s, però la regla dels 50 moviments pot permetre un empat.}
translate K TBSyzygyWinWhy {La distància de la base de la taula fins al següent moviment de captura o peó s'arrodoneix, de manera que no es pot saber si la victòria arriba a temps.}
translate K TBSyzygyLoss {Aquesta posició està **perdent** per a %s, però la regla dels 50 moviments pot permetre un empat.}
translate K TBSyzygyLossWhy {La distància de la base de la taula fins al següent moviment de captura o peó s'arrodoneix, de manera que no pot saber si %s guanya a temps.}

# ICCF (International Correspondence Chess Federation)
menuText K ToolsTrainICCF "Juga a ICCF" 0 {Juga a ICCF}
translate K ICCFTitle {Juga a ICCF}
translate K ICCFLogin {Nom d'usuari}
translate K ICCFPassword {Contrasenya}
translate K ICCFConnect {Connecta't}
translate K ICCFClose {Tancar}
translate K ICCFUpdateGames {Actualitzar jocs}
translate K ICCFSendMoves {Envia moviments}
translate K ICCFEvaluate {Avaluar}
translate K ICCFEvaluating {S'està avaluant el joc %s de %s...}
translate K ICCFEvaluated {Avaluat: %s moviments afegits, %s saltat, %s fracassat}
translate K ICCFEvaluateNoEngine {No hi ha cap motor disponible. Assigneu primer un motor a la drecera F2 a Configura motors.}
translate K ICCFYourMessage {El teu missatge}
translate K ICCFGameID {Joc}
translate K ICCFOpponent {Oponent}
translate K ICCFEvent {Esdeveniment}
translate K ICCFLastMove {Últim moviment}
translate K ICCFSent {Enviat}
translate K ICCFYourMove {El teu moviment}
translate K ICCFOfferDraw {Sorteig de l'oferta}
translate K ICCFResign {Dimitir}
translate K ICCFWaiting {Esperant}
translate K ICCFYourTurn {El teu torn}
translate K ICCFCredentialsNeeded {Introduïu el vostre nom d'usuari i contrasenya ICCF.}
translate K ICCFUpdating {S'estan obtenint jocs del servidor ICCF...}
translate K ICCFGamesUpdated {Jocs: %s afegit, %s moviments actualitzats, %s actualitzat}
translate K ICCFSendingMoves {S'estan enviant moviments al servidor ICCF...}
translate K ICCFMovesSent {Moviments enviats: %s amb èxit, %s fallat}
translate K ICCFNoGamesFound {No s'han trobat jocs.}
translate K ICCFFilterError {Error de filtre.}
translate K ICCFConnectionFailed {No s'ha pogut connectar al servidor ICCF. Comproveu la vostra xarxa.}
translate K ICCFAuthFailed {L'autenticació ha fallat. Comproveu el vostre nom d'usuari i contrasenya.}
translate K ICCFNeedUpdate {Premeu "Actualitza jocs" primer per obtenir les dades actuals del joc del servidor.}
translate K ICCFNoDatabase {No hi ha cap base de dades oberta actualment. Obriu primer una base de dades.}
translate K ICCFMyTime {El meu rellotge}
translate K ICCFOppTime {Rellotge Opp}
translate K ICCFDrawOffered {Sorteig ofert}
# LSS (Lechenicher SchachServer)
menuText K ToolsTrainLSS "Juga a LSS" 0 {Juga a Lechenicher SchachServer}
translate K LSSTitle {Juga a LSS - Lechenicher SchachServer}
translate K LSSConfigure {Configurar LSS}
translate K LSSServer {Servidor LSS}
translate K LSSLogin {Nom d'usuari}
translate K LSSPassword {Contrasenya}
translate K LSSConnect {Connecta't}
translate K LSSClose {Tancar}
translate K LSSUpdateGames {Actualitzar jocs}
translate K LSSSendMoves {Envia moviments}
translate K LSSEvaluate {Avaluar}
translate K LSSEvaluating {S'està avaluant el joc %s de %s...}
translate K LSSEvaluated {Avaluat: %s moviments afegits, %s saltat, %s fracassat}
translate K LSSEvaluateNoEngine {No hi ha cap motor disponible. Assigneu primer un motor a la drecera F2 a Configura motors.}
translate K LSSGamesList {Llista de jocs}
translate K LSSOpponentMessage {Missatge de l'oponent}
translate K LSSYourMessage {El teu missatge}
translate K LSSGameID {Joc}
translate K LSSOpponent {Oponent}
translate K LSSTime {Temps}
translate K LSSWhiteElo {WElo}
translate K LSSBlackElo {BElo}
translate K LSSEvent {Esdeveniment}
translate K LSSLastMove {Últim moviment}
translate K LSSSent {Enviat}
translate K LSSYourMove {El teu moviment}
translate K LSSOfferDraw {Sorteig de l'oferta}
translate K LSSResign {Dimitir}
translate K LSSWaiting {Esperant}
translate K LSSYourTurn {El teu torn}
translate K LSSCredentialsNeeded {Introduïu el vostre nom d'usuari i contrasenya de LSS.}
translate K LSSUpdating {S'estan obtenint jocs del servidor LSS...}
translate K LSSGamesUpdated {Jocs: %s afegit, %s moviments actualitzats, %s actualitzat}
translate K LSSSendingMoves {S'estan enviant moviments al servidor LSS...}
translate K LSSMovesSent {Moviments enviats: %s amb èxit, %s fallat}
translate K LSSNoGamesFound {No s'han trobat jocs.}
translate K LSSFilterError {Error de filtre.}
translate K LSSConnectionFailed {No s'ha pogut connectar al servidor LSS. Comproveu la vostra xarxa.}
translate K LSSAuthFailed {L'autenticació ha fallat. Comproveu el vostre nom d'usuari i contrasenya.}
translate K LSSNeedUpdate {Premeu "Actualitza jocs" primer per obtenir les dades actuals del joc del servidor.}
translate K LSSNoDatabase {No hi ha cap base de dades oberta actualment. Obriu primer una base de dades.}
translate K LSSGameNumber {LSS}
translate K LSSMyTime {El meu temps}
translate K LSSOppTime {Temps d'Opp}
translate K LSSDrawOffered {Sorteig ofert}

# RTF Export and Import
translate K RtfExportTitle {Exporta a un fitxer RTF}
translate K RtfExportError {S'ha produït un error en exportar a RTF}
translate K RtfImportTitle {Importa un fitxer RTF}
translate K RtfImportError {S'ha produït un error en importar el fitxer RTF}
translate K RtfNotScidFile {ScidCommunity no ha exportat aquest fitxer amb format de comentari o està malmès.}
translate K RtfImportSuccess {El joc s'ha importat correctament a la base de dades del porta-retalls.}
translate K RtfImportSuccessMulti {%d jocs importats a la base de dades del porta-retalls correctament.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate K ReviewProgressTitle {Revisa el progrés}
translate K ReviewProgressIdle {No s'està executant cap revisió}
translate K ReviewProgressGameOf {joc %s de %s}
translate K ReviewProgressEngineWindow {Finestres del motor %s}
translate K ReviewProgressRapid {Anotació ràpida}
translate K FinishGameGameChanged {el joc va canviar mentre s'executava Finalitzar el joc; no s'havia escrit res}
translate K FinishGameAtEnd {Finalitzar el joc comença des del final de la línia principal; anar primer al final del joc}
# CQL search:
translate K CQLQuery {Consulta CQL}
translate K CQLQueryHint {Consulta CQL, p. ex. cql() mate o cql(:gamenumber 1 10) K. Ctrl+Retorn cerca.}
translate K CQLQueryEmpty {Introduïu una consulta CQL abans de cercar.}
translate K CQLSearchFailed {La cerca CQL ha fallat:}
translate K CQLUnreadableGames {%d partida/es no s'han pogut llegir}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate K NagLimitReached {This move already carries the maximum number of annotation symbols}

translate K StackTitle {Edita la pila}
translate K StackEdit {Edita la pila}
translate K StackChain {Cadena}
translate K StackWholeChain {Aplicat a tota la cadena}
translate K StackEvaluates {S'avalua com}
translate K StackStep {Pas}
translate K StackOperator {Operador}
translate K StackGroup {Grup}
translate K StackUngroup {Desagrupar}
translate K StackGroupNeeds {El grup embolcalla els passos que es troben a la mateixa llista; aquests estan dins de diferents claudàtors. Desagrupeu-los primer.}
translate K StackMatchInverted {Partit invertit}
translate K StackNegate {Nega la pila}
translate K StackApply {Aplicar i tornar a executar}
translate K StackInvert {Invertir}
translate K StackInvertHint {complement del resultat anterior}
translate K StackRemoved {%s jocs eliminats}
translate K StackRemovedOne {1 joc}
translate K StackRemove {Eliminar}
translate K StackNone {No s'aplica res a tota la cadena.}
translate K StackNothing {Res per tornar a executar.}
translate K StackFreeTip {Res per tornar a executar: els passos abans de la punta ja hi són, a les bases de dades %s.}
translate K StackRerun {Torna a executar %s dels %s passos a les bases de dades %s.}
translate K StackReplaying {Tornant a aplicar la pila}
translate K StackReplayingBase {Tornant a aplicar la pila a %s}
translate K StackReapplying {Tornant a aplicar el pas %s de %s: %s}
translate K StackEarlier {… %s abans}
translate K StackInvertLine {invertir tot aquest resultat}
translate K StackRemoveLine {després treure %s jocs}
translate K StackRemoveLineOne {després elimina 1 joc}
translate K StackHeader {Cerca de capçaleres}
translate K StackPosition {Posició}
translate K StackCQL {CQL}
translate K StackTags {Etiquetes}
translate K MergedRemoveFromFilter {Eliminar del filtre}

# Download Manager
translate K DmTabEngines {Motors}
translate K DmTabDatabases {Bases de dades}
translate K DmTabStudies {Estudis}
translate K DmTabLocal {Local}
translate K DmTabCloud {Núvol}
translate K DmTabOtherLucas {Altres (Lucas Chess)}
translate K DmTabEndgames {Jocs finals}
translate K DmTabOpenings {Obertures}
translate K DmTabMiddlegames {Jocs mitjans}
translate K DmTabGameCollections {Col·leccions de jocs}
translate K DmTabTournaments {Jocs de Torneig}
translate K DmDetails {Detalls}
translate K DmOpenWebsite {Lloc web obert}
translate K DmFilter {Filtre}
translate K DmShowAvailOnly {Mostra només disponible}
translate K DmLoadLocalEngine {Carrega el motor local...}
translate K DmOpenLocalDb {Obre el fitxer local...}
translate K DmOpenLocalPgn {Obre PGN local...}
translate K DmCloudHint {Afegiu un servei d'avaluació al núvol a la vostra llista de motors per analitzar les posicions directament dins de la finestra del motor (F2 / F3).}
translate K DmCloudEngine {Cloud Engine}
translate K DmColName {Nom}
translate K DmColVersion {Versió}
translate K DmColReleaseDate {Data de llançament}
translate K DmColOwner {Propietari}
translate K DmColSize {Mida}
translate K DmColSource {Font}
translate K DmColStatus {Estat}
translate K DmColLucasElo {Configuració de Lucas ELO}
translate K DmColProvider {URL del proveïdor}
translate K DmColType {Tipus}
translate K DmColGames {Jocs}
translate K DmColPlayers {Jugadors}
translate K DmColMethod {Mètode}
translate K DmColTitle {Títol}
translate K DmColAuthor {Autor}
translate K DmStatusInstalled {Instal·lat}
translate K DmStatusAdded {Afegit}
translate K DmStatusAvailable {Disponible}
translate K DmStatusUnavailable {No disponible}
translate K DmInstall {Instal·lar}
translate K DmReinstall {Torneu a instal·lar}
translate K DmRemove {Eliminar}
translate K DmAdd {Afegeix}
translate K DmReady {A punt.}
translate K DmCancelling {Aturant...}
translate K DmSelectItemHint {Seleccioneu un element a dalt per veure'n els detalls i instal·lar-lo.}
translate K DmBrowseLichess {Navega per Lichess...}
translate K DmBrowseListudy {Navega per Liststudy...}
translate K DmDirectImport {Importa per URL/ID o Lichess Nom d'usuari}
translate K DmStudyUrlLabel {URL/ID de l'estudi:}
translate K DmImportUrl {Importar}
translate K DmLichessUserLabel {Usuari de Lichess:}
translate K DmFetchUser {Recupera}
translate K DmCloudAdded {S'ha afegit el motor de núvol "%s".}
translate K DmCloudAddedMsg {El motor de núvol "%s" s'ha afegit a la vostra llista de motors.

Podeu obrir-lo des d'Eines > Configura motors o directament mitjançant el botó "Obre la finestra del motor".}
translate K DmEngineInstalledMsg {motor"%s" s'ha instal·lat i afegit a la vostra llista de motors.

Ubicació: %s}
translate K DmLocalEngineLoadedMsg {S'ha carregat el motor UCI local "%s" i l'ha afegit a la vostra llista de motors.

Ubicació: %s}
translate K DmRemoveConfirm {Vols suprimir "%s" de la teva llista de motors?}
translate K DmRemoveConfirmFiles {Elimina"%s" de la vostra llista de motors?

Feu clic a Sí per suprimir també la carpeta del motor baixada del disc:
%s

Feu clic a No per eliminar només el valor predefinit de la llista de motors o a Cancel·la per mantenir-lo.}
translate K DmRemoved {S'ha eliminat "%s".}
translate K DmRemovedFolderLeft {Eliminat"%s" de la vostra llista de motors, però la seva carpeta no s'ha pogut suprimir (el motor encara funciona?). Podeu suprimir-la vosaltres mateixos:
%s}
translate K DmInstallFailed {No s'ha pogut instal·lar "%s":

%s}
translate K DmStudyUrlEmpty {Introduïu un Lichess URL/ID d'estudi (p. ex., https://lichess.org/study/ZkCxh0nB) o un URL d'estudi de List.}
translate K DmStudyUrlInvalid {Enllaç o identificació de l'estudi no reconegut. Enganxeu un Lichess URL/ID d'estudi o un URL d'estudi Listudy (https://listudy.org/en/studies/...).}
translate K DmLichessUserEmpty {Introduïu un nom d'usuari Lichess per llistar els seus estudis públics.}
translate K DmLichessUserNone {No s'han trobat estudis públics per a l'usuari Lichess "%s".}
translate K DmLichessUserFound {%d estudis públics carregats per %s.}
translate K DmCancelCloseConfirm {Actualment hi ha una baixada en curs. Atureu-lo i tanqueu el Gestor de descàrregues?}
}
# end of english.tcl


############################################################
#
# Catalan tip of the day
# Machine-translated scaffold - please review and correct.

set tips(K) {
  {
    scidCommunity té més de 40 <a Index>pàgines d'ajuda </a> i a la majoria de finestres de scidCommunity, prement la tecla <b>F1</b> es generarà la pàgina d'ajuda sobre aquesta finestra.
  }
  {
    Algunes finestres de scidCommunity (per exemple, l'àrea d'informació del joc, la base de dades <a Switcher>commutador</a>) tenen un menú amb el botó dret del ratolí. Proveu de prémer el botó dret del ratolí a cada finestra per veure si en té una i quines funcions hi ha disponibles.
  }
  {
    scidCommunity t'ofereix més d'una manera d'introduir moviments d'escacs, permetent-te triar la que més t'agradi. Podeu utilitzar el ratolí (amb o sense suggeriment de moviment) o el teclat (amb o sense completar el moviment). Llegiu la pàgina d'ajuda <a Moves> introduint moviments d'escacs </a> per obtenir més informació.
  }
  {
    Si teniu unes quantes bases de dades que obriu sovint, afegiu una <a Bookmarks>adreces d'interès </a> per a cadascuna i, a continuació, les podreu obrir més ràpidament mitjançant el menú d'adreces d'interès.
  }
  {
    Podeu seguir els principals tornejos d'escacs en temps real mitjançant la funció <b>Open Lichess Tournament </b> al menú <b>File </b>. scidCommunity supervisarà i actualitzarà automàticament els jocs en directe.
  }
  {
    Pots veure tots els moviments del joc actual (amb qualsevol variació i comentari) mitjançant la finestra <a PGN>PGN </a>. A la finestra PGN, podeu anar a qualsevol moviment fent-hi clic amb el botó esquerre del ratolí o utilitzar el botó mitjà o dret del ratolí per veure una vista prèvia d'aquesta posició.
  }
  {
    Podeu copiar jocs d'una base de dades a una altra fent servir arrossegar i deixar anar amb el botó esquerre del ratolí <a Switcher>commutador de bases de dades</a> finestra.
  }
  {
    scidCommunity pot obrir fitxers PGN, encara que estiguin comprimits amb Gzip (amb un sufix de nom de fitxer .gz). Els fitxers PGN s'obren només de lectura, de manera que si voleu editar un fitxer PGN a scidCommunity, creeu una nova base de dades scidCommunity i copieu-hi els jocs de fitxers PGN mitjançant el <a Switcher>commutador de bases de dades</a>.
  }
  {
    Si teniu una base de dades gran que utilitzeu amb el <a Tree>arbre</a> finestra sovint, val la pena seleccionar-la <b>Ompliu el fitxer de memòria cau</b> des del menú Fitxer de la finestra de l'arbre. Això recordarà les estadístiques de l'arbre per a moltes posicions d'obertura comunes, fent que l'accés a l'arbre sigui més ràpid per a la base de dades.
  }
  {
    El <a Tree>arbre</a> La finestra us pot mostrar tots els moviments jugats des de la posició actual, però si també voleu veure totes les ordres de moviment que han arribat a aquesta posició, podeu trobar-los generant un <a OpReport>informe d'obertura</a>.
  }
  {
    Per importar ràpidament els vostres propis jocs des de llocs en línia, feu servir <b>Import my Lichess</b> o <b>Import my chess.com</b> des del menú <b>File</b>. Simplement introduïu el vostre nom d'usuari i una data d'inici per descarregar els vostres jocs amb metadades completes.
  }
  {
    En el <a GameList>llista de jocs</a> finestra, premeu el botó esquerre o dret del ratolí a l'encapçalament de cada columna per ajustar-ne l'amplada.
  }
  {
    Amb el <a PInfo>informació del jugador</a> finestra (només feu clic al nom del jugador a l'àrea d'informació del joc a sota del tauler d'escacs de la finestra principal per obrir-lo), podeu configurar fàcilment el <a Searches Filter>filtre</a> per contenir totes les partides d'un determinat jugador amb un resultat determinat fent clic a qualsevol valor que es mostri <red>en text vermell</red>.
  }
  {
    Quan s'estudia una obertura, pot ser molt útil fer a <a Searches Board>cerca del tauler</a> amb el <b>Peons</b> o <b>Fitxers</b> opció en una posició d'obertura important, ja que això pot revelar altres obertures que arribin a la mateixa estructura de peons.
  }
  {
    A l'àrea d'informació del joc (a sota del tauler d'escacs), podeu prémer el botó dret del ratolí per crear un menú per personalitzar-lo. Per exemple, podeu fer que scidCommunity amagui el següent moviment que és útil per entrenar jugant a un joc endevinant els moviments.
  }
  {
    Si sovint feu molta base de dades <a Maintenance>manteniment</a> en una gran base de dades, podeu fer diverses tasques de manteniment alhora utilitzant el <a Maintenance Cleaner>més netejador</a>.
  }
  {
    La finestra <a PGN>PGN </a> inclou botons d'accés ràpid per penjar el vostre joc actual a <b>Lichess.org</b> o <b>Chess.com</b>. Això us permet utilitzar a l'instant les seves potents funcions d'anàlisi i compartició de motors basats en núvol.
  }
  {
    Si teniu una gran base de dades on la majoria dels jocs tenen una data d'esdeveniment i voleu que els jocs estiguin en ordre de data, considereu <a Sorting>ordenar </a> per Data de l'esdeveniment i després per Esdeveniment en lloc de Data i esdeveniment, ja que això ajudarà a mantenir els jocs al mateix torneig amb dates diferents juntes (suposant que tots tinguin la mateixa data d'esdeveniment, és clar).
  }
  {
    Abans de <a Maintenance Twins>suprimir jocs bessons </a>, és una bona idea <a Maintenance Spellcheck>verificar l'ortografia </a> la vostra base de dades, ja que això permetrà que scidCommunity trobi més bessons i els marqueu per esborrar-los.
  }
  {
    <a Flags>Banderes</a> són útils per marcar jocs de base de dades amb característiques que potser voldreu cercar més endavant, com ara l'estructura de peons, tàctiques, etc. Podeu cercar per banderes amb un <a Searches Header>cerca de capçalera</a>.
  }
  {
    Per trobar els jocs més destacats (amb oponents ben valorats) que arriben a una posició determinada, obriu el <a Tree>arbre</a> finestra i des d'allà, obriu la llista de millors jocs. Fins i tot podeu restringir la llista de millors jocs per mostrar només els jocs amb un resultat determinat.
  }
  {
    Utilitzeu el botó <b>Chessdb Engine Tree </b> a la finestra <a PGN>PGN </a> per consultar la base de dades del núvol <b>ChessDB.cn</b>. Conté milers de milions de posicions analitzades prèviament i avaluacions informàtiques per a gairebé qualsevol obertura.
  }
  {
    Una bona manera d'estudiar una obertura mitjançant una gran base de dades de jocs és activar el mode d'entrenament al <a Tree>arbre</a> finestra i, a continuació, jugueu contra la base de dades per veure quines línies es produeixen sovint.
  }
  {
    Si teniu dues bases de dades obertes i voleu veure-les <a Tree>arbre</a> estadístiques de la primera base de dades mentre examineu un joc de la segona base de dades, només heu de prémer el botó <b>Bloqueig</b> botó a la finestra de l'arbre per bloquejar-lo a la primera base de dades i després canviar a la segona base.
  }
  {
    El <a Tmt>cercador de tornejos</a> No només és útil per trobar un torneig en concret, sinó que també es pot utilitzar per veure en quins tornejos ha competit un determinat jugador recentment o navegar pels principals tornejos jugats en un país determinat.
  }
  {
    Hi ha una sèrie de patrons comuns definits a la finestra de cerca <a Searches Material>Material/Pattern</a> que us poden resultar útils per a les obertures o l'estudi del joc mitjà.
  }
  {
    Quan cerqueu una situació material concreta a la finestra de cerca <a Searches Material>Material/Patró </a>, sovint és útil restringir la cerca a jocs que coincideixin almenys durant uns quants mitges moviments per eliminar els jocs en què la situació cercada només es va produir breument.
  }
  {
    Si arribeu a un final de joc amb 7 peces o menys, feu clic al botó <b>Base de taula </b> a la finestra <a PGN>PGN </a> per obtenir una anàlisi perfecta de les bases de taula de final de Lichess.
  }
  {
    Si teniu una base de dades important que no voleu alterar accidentalment, seleccioneu <b>Només lectura...</b> al menú <b>Fitxer</b> després d'obrir-la, o canvieu els seus permisos de fitxer perquè siguin només de lectura.
  }
  {
    Si utilitzeu XBoard o WinBoard (o algun altre programa d'escacs que pugui copiar una posició d'escacs en notació FEN estàndard al porta-retalls) i voleu copiar la seva posició actual d'escacs a scidCommunity, la manera més ràpida i senzilla és seleccionar <b>Copia la posició</b> des del menú Fitxer a XBoard/WinBoard, llavors <b>Enganxeu el tauler d'inici</b> des del menú Edita a scidCommunity.
  }
  {
    En a <a Searches Header>cerca de capçalera</a>, els noms dels jugadors/esdeveniments/llocs/rondes no distingeixen entre majúscules i minúscules i coincideixen a qualsevol part d'un nom. Podeu optar per fer una cerca amb comodins que distingeix entre majúscules i minúscules (on "?" = qualsevol caràcter i "*" = zero o més caràcters) introduint el text de cerca "entre cometes". Per exemple, escriviu "*BEL" (amb les cometes) al camp del lloc per trobar tots els jocs jugats a Bèlgica però no a Belgrad.
  }
  {
    Si voleu corregir un moviment en un joc sense perdre tots els moviments jugats després, obriu la finestra <a Import>Importa </a>, premeu el botó <b>Enganxa el joc actual </b>, editeu el moviment incorrecte i premeu <b>Importa </b>.
  }
  {
    Si tens un fitxer de classificació ECO carregat, pots anar a la posició classificada més profunda del joc actual amb <b>Identifica l'obertura </b> al menú <b>Joc </b> (drecera: Ctrl+Maj+D).
  }
  {
    Estigueu al dia dels jocs més recents d'arreu del món mitjançant <b>Descarregueu Jocs TWIC </b> al menú <b>Eines </b>. Es baixa automàticament i obre l'últim PGN setmanal de <b>The Week In Chess </b>.
  }
  {
    Si voleu comprovar la mida d'un fitxer o la seva data de darrera modificació abans d'obrir-lo, utilitzeu el <a Finder>cercador de fitxers</a> per obrir-lo.
  }
  {
    An <a OpReport>informe d'obertura</a> és ideal per aprendre més sobre una posició concreta. Podeu veure com de bé puntua, si condueix a sorteigs curts freqüents i temes posicionals comuns.
  }
  {
    Podeu afegir els símbols d'anotació més habituals (!, !?, +=, etc.) al moviment o posició actual amb tecles de drecera sense necessitat d'utilitzar <a Comment>l'editor de comentaris</a>, per exemple, escriviu "!" després la tecla Retorn per afegir un "!" símbol d'anotació. Consulteu la pàgina d'ajuda <a Moves>Entrar moviments d'escacs </a> per obtenir més informació.
  }
  {
    Si esteu navegant per les obertures en una base de dades amb el <a Tree>arbre</a>, podeu veure una visió general útil de la puntuació de l'obertura actual recentment i entre jugadors ben valorats obrint la finestra Estadístiques (drecera: Ctrl+I).
  }
  {
    Després d'a <a Searches>cerca</a>, podeu navegar fàcilment per tots els jocs coincidents mantenint premut <b>Ctrl</b> i prement el <b>Amunt</b> o <b>Avall</b> tecla per carregar l'anterior o el següent <a Searches Filter>filtre</a> joc.
  }
  {
    Windows es pot acoblar marcant l'entrada corresponent al menú d'opcions. Les pestanyes es poden arrossegar i deixar anar d'un quadern a un altre i disposar-les fent clic amb el botó dret al giny de la pestanya.
  }
}
