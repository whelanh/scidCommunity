# portbr.tcl:
# Scid in Brazilian Portuguese.

proc setLanguage_B {} {

# File menu:
menuText B File "Arquivo" 0
menuText B FileNew "Novo..." 0 {Cria uma nova base de dados Scid}
menuText B FileOpen "Abrir..." 0 {Abre uma base de dados Scid existente}
menuText B FileClose "Fechar" 0 {Fecha a base de dados Scid ativa}
menuText B FileFinder "Buscador" 0 {Abre a janela do Buscador de Arquivos}
menuText B FileBookmarks "Favoritos" 0 {Menu de Favoritos (atalho: Ctrl+B)}
menuText B FileBookmarksAdd "Adicionar a Favoritos" 0 \
  {Adiciona a posição do jogo ao banco de dados atual}
menuText B FileBookmarksFile "Arquivar Favorito" 0 \
  {Arquiva um Favorito para a posição do jogo atual}
menuText B FileBookmarksEdit "Editar favoritos..." 0 \
  {Editar o menu de favoritos}
menuText B FileBookmarksList "Mostrar pastas como lista" 0 \
  {Mostra as pastas de favoritos em lista única}
menuText B FileBookmarksSub "Mostrar pastas como submenus" 0 \
  {Mostra as pastas de favoritos como submenus}
menuText B FileMaint "Manutenção" 0 {Ferramentas de manutenção de bases de dados Scid}
menuText B FileMaintWin "Janela de Manutenção" 0 \
  {Abre/Fecha a janela de manutenção de bases de dados Scid}
menuText B FileMaintCompact "Compactar base de dados..." 0 \
  {Compacta arquivos de bases de dados, removendo jogos deletados e nomes não utilizados}
menuText B FileMaintClass "Classificar jogos por ECO..." 2 \
  {Recalcula o código ECO de todos os jogos}
menuText B FileMaintSort "Ordenar base de dados..." 0 \
  {Ordena todos os jogos da base de dados}
menuText B FileMaintDelete "Apagar jogos duplicados..." 13 \
  {Encontra jogos duplicados e os marca para exclusão}
menuText B FileMaintTwin "Janela de verificação de duplicados" 10 \
  {Abre/atualiza a janela de verificação de duplicadas}
menuText B FileMaintName "Ortografia de nomes" 14 {Ferramentas de edição e correção ortográfica de nomes}
menuText B FileMaintNameEditor "Editor de Nomes" 0 \
  {Abre/fecha a janela do editor de nomes}
menuText B FileMaintNamePlayer "Verificação Ortográfica de Nomes de Jogadores..." 11 \
  {Verifica a correção dos nomes dos jogadores de acordo com o arquivo de correção ortográfica}
menuText B FileMaintNameEvent "Verificação Ortográfica de Nomes de Eventos..." 11 \
  {Verifica a correção dos nomes de eventos de acordo com o arquivo de verificação ortográfica}
menuText B FileMaintNameSite "Verificação Ortográfica de Lugares..." 11 \
  {Verifica a correção dos nomes de lugares usando o arquivo de correção ortográfica}
menuText B FileMaintNameRound "Verificação Ortográfica de Rodadas..." 11 \
  {Verificação dos nomes de rodadas usando o arquivo de correção ortográfica}
menuText B FileReadOnly "Apenas Leitura..." 7 \
  {Trata a base de dados corrente como arquivo de leitura, impedindo mudanças}
menuText B FileSwitch "Mudar a base de dados" 0 \
  {Muda para uma base de dados diferente, já aberta} 
menuText B FileOpenLichessTournament "Abrir Torneio do Lichess" 0 {Baixe e abra jogos de transmissão do torneio Lichess ao vivo}
menuText B FileImportLichess "Importe meu Lichess" 0 {Importe jogos da sua conta Lichess}
menuText B FileImportChessCom "Importe meu Chess.com" 0 {Importe jogos da sua conta chess.com}
menuText B FileExit "Sair" 0 {Encerrar o Scid}
menuText B FileMaintFixBase "Corrigir base corrompida" 0 {Tenta corrigir uma base corrompida}

# Edit menu:
menuText B Edit "Editar" 0
menuText B EditAdd "Adiciona variante" 0 {Adiciona variante do movimento}
menuText B EditDelete "Apaga Variante" 0 {Exclui variante do movimento}
menuText B EditFirst "Converte para Primeira Variante" 14 \
  {Faz com que uma variante seja a primeira da lista}
menuText B EditMain "Converte variante para Linha Principal" 24 \
  {Faz com que uma variante se torne a Linha Principal}
menuText B EditStrip "Limpar Comentários e Variantes" 2 \
  {Limpa comentários e variantes no jogo atual}
menuText B EditUndo "Desfazer" 0 {Desfaz última mudança no jogo}
menuText B EditRedo "Repetir" 0 {Repete última mudança no jogo}
menuText B EditStripComments "Limpar Comentários" 0 \
  {Limpa comentários e anotações no jogo atual}
menuText B EditStripCommentsNotAnnos "Comentários, não anotações" 0 \
  {Limpa os comentários, mas mantém as anotações (NAGs) no jogo atual}
menuText B EditStripVars "Limpar Variantes" 0 \
  {Limpa todas as variantes no jogo atual}
menuText B EditStripAll "Comentários e Variantes" 0 \
  {Retire todos os comentários, anotações e variações deste jogo}
menuText B EditStripBegin "Movimentos a partir do início" 1 \
  {Remove movimentos a partir do início do jogo} 
menuText B EditStripEnd "Movimentos até o final do jogo" 0 \
  {Remove movimentos até o final do jogo} 
menuText B EditReset "Limpar a base de trabalho" 0 \
  {Limpa completamente a base de trabalho}
menuText B EditCopy "Copiar jogo para a base de trabalho" 0 \
  {Copia o jogo corrente para a base de trabalho}
menuText B EditPaste "Colar jogo da base de trabalho" 1 \
  {Cola o jogo ativo da base de trabalho}
menuText B EditPastePGN "Colar como jogo em PGN..." 10 \
  {Interpreta o texto na área de transferência como um jogo em notação PGN e cola na posição corrente} 
menuText B EditNullMove "Movimento Nulo" 0 {Inserir um movimento nulo (pular um movimento)}
menuText B EditSetup "Configura posição inicial..." 12 \
  {Configura a posição inicial para o jogo}
menuText B EditCopyBoard "Copiar posição" 6 \
  {Copia o tabuleiro corrente em notação FEN para a área de transferência} 
menuText B EditPasteBoard "Colar Posição" 12 \
  {Configura a posição inicial a partir da área de transferência}
menuText B ConfigureScid "Preferências..." 0 {Configurar todas as opções para o SCID}

# Game menu:
menuText B Game "Jogo" 0
menuText B GameNew "Novo Jogo" 0 \
  {Limpa o jogo corrente, descartando qualquer alteração}
menuText B GameFirst "Primeiro Jogo" 5 {Carrega o primeiro jogo filtrado}
menuText B GamePrev "Jogo Anterior" 5 {Carrega o jogo anterior}
menuText B GameReload "Recarrega o Jogo atual" 3 \
  {Recarrega o jogo, descartando qualquer alteração}
menuText B GameNext "Próximo Jogo" 5 {Carrega o próximo jogo}
menuText B GameLast "Último Jogo" 8 {Carrega o Último jogo}
menuText B GameRandom "Carrega jogo aleatório" 8 {Carrega um jogo filtrado aleatoriamente} 
menuText B GameNumber "Carrega Jogo número..." 5 \
  {Carrega um jogo pelo seu número}
menuText B GameReplace "Salvar: Substituir Jogo..." 8 \
  {Salva o jogo e substitui a versão antiga}
menuText B GameAdd "Salvar: Adicionar Jogo..." 9 \
  {Salva este jogo como um novo jogo na base de dados}
menuText B GameDelete "Excluir jogo" 0 {Alternar exclusão do sinalizador do jogo atual}
menuText B GameDeepest "Identificar Abertura" 0 \
  {Vai para a posição mais avançada da partida, de acordo com o código ECO}
menuText B GameGotoMove "Ir para o movimento número..." 5 \
  {Avança o jogo até o movimento desejado}
menuText B GameNovelty "Pesquisa Novidade..." 7 \
  {Procura o primeiro movimento deste jogo que não tenha sido jogado antes}
menuText B PlayTournament "Jogar torneio..." 0 \
    {Jogue um torneio de motores}

# Search Menu:
menuText B Search "Pesquisa" 0
menuText B SearchQuickFind "Localização rápida..." 0 {Comandos de pesquisa, janelas, bases de dados, aberturas, motores, preferências e ajuda}
menuText B SearchReset "Limpar Filtragem" 0 {Limpa o critério de pesquisa para incluir todos os jogos}
menuText B SearchResetAll "Redefinir filtros em todos os bancos de dados abertos" 0 {Incluir todos os jogos no filtro de cada banco de dados aberto}
menuText B SearchNegate "Inverter Filtragem" 0 {Inverte o critério de pesquisa para incluir apenas os jogos que não atendem o critério}
menuText B SearchCurrent "Posição Atual..." 0 {Pesquisa a posição atual do tabuleiro}
menuText B SearchHeader "Cabeçalho..." 0 {Pesquisa por cabeçalho (jogador, evento, etc)}
menuText B SearchMaterial "Material/Padrão..." 0 {Pesquisa por material ou padrão de posição}
menuText B SearchMoves "Movimentos..." 0 {Procure uma sequência de movimentos na linha principal}
menuText B SearchCQL "CQL..." 0 {Pesquisar com uma consulta Chess Query Language}
menuText B SearchComments "Pesquisar comentários..." 0 {Pesquise os comentários dos jogos no filtro atual}
menuText B SearchUsing "Usar arquivo de opções de filtro..." 0 {Pesquisa usando arquivo com opções de filtro}

# Windows menu:
menuText B Windows "Janelas" 0
menuText B WindowsComment "Editor de Comentários" 0 {Abre/fecha o editor de comentários}
menuText B WindowsGList "Lista de Jogos" 0 {Abre/fecha a janela com a lista de jogos}
menuText B WindowsPGN "Notação PGN" 0 \
  {Abre/fecha a janela com a notação PGN do jogo}
menuText B WindowsPList "Procurar Jogador" 2 {Abre/Fecha o buscador de jogadores} 
menuText B WindowsTmt "Procurar Torneio" 2 {Abre/Fecha o buscador de torneio}
menuText B WindowsSwitcher "Intercâmbio de bases de dados" 0 \
  {Abre/fecha a janela de intercâmbio de bases de dados}
menuText B WindowsMaint "Manutenção" 0 \
  {Abre/fecha a janela de manutenção}
menuText B WindowsECO "Listagem ECO" 0 {Abre/fecha a janela de listagem de código ECO}
menuText B WindowsStats "Estatísticas" 0 \
  {Abre/fecha a janela de estatísticas}
menuText B WindowsTree "Árvore" 0 {Abre/fecha a janela da árvore de pesquisa}
menuText B WindowsBook "Janela do Livro de Aberturas" 0 {Abre/Fecha  a janela do livro de aberturas}
menuText B WindowsCorrChess "Janela de Correspondência" 0 {Abre/Fecha a janela de correspondência}
menuText B WindowsGraph "Gráfico de análise" 0 {Abra a janela Gráfico com tempos e avaliações dos movimentos}
menuText B WindowsWebInterface "Interface Web" 0 {Inicie a interface web e abra-a em seu navegador (ele atende sua pasta de bases e bancos de dados usados ​​recentemente)}
menuText B WindowsWebStop "Parar interface web" 1 {Pare a interface da web}
menuText B WindowsPresentationBoard "Quadro de apresentação" 0 {Abrir/fechar uma janela somente de placa que segue a placa principal, para um projetor ou uma segunda tela}
menuText B WindowsPresentationFreeze "Congelar quadro de apresentação" 0 {Pare/retome o quadro de apresentação, para que o jogo possa ser navegado sem que o público veja}
translate B PresentationFrozen {Congelado - o quadro de apresentação não está seguindo}

menuText B WindowsEPD "Janela EPD..." 0 {Abra uma janela do editor EPD (arquivo de posição)}

# EPD window:
translate B EpdPasteAnal {Colar Análise}
translate B EpdSortOpcodes {Classificar códigos de operação}
translate B EpdAddPosition {Adicionar posição}
translate B EpdFindPos {Encontre a posição no jogo}
translate B EpdAnalPosition {Analisar Posições...}
translate B EpdStripOpcodes {Tirar códigos de operação...}
translate B EpdAnnotateTime {Segundos por posição}
translate B EpdCountBestMoves {Conte os melhores movimentos}
translate B EpdSaveLog {Salvar resultados em arquivo}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate B EpdAnalysisTitle {Análise de EPD}
translate B EpdAnalysisRunning {Outra análise de EPD já está em execução.}
translate B EpdAnalysisMinTime {O tempo de análise deve ser de pelo menos 1 segundo.}
translate B EpdAnalysisStartFailed {Falha ao iniciar o motor de análise: %s}
translate B EpdAnalysisError {Erro de análise de EPD: %s}
translate B EpdAnalysisStopped {A análise parou.}
translate B EpdAnalysisStopping {Parando...}
translate B EpdEngineNotStarted {o motor não iniciou a pesquisa}
translate B EpdEngineNoResult {o motor não retornou nenhum resultado}
translate B EpdSearchAlreadyRunning {uma pesquisa já está em execução}
translate B EpdNoEngineConfigured {nenhum motor está configurado}
translate B EpdOnlyUci {Apenas motores UCI suportados}
translate B EpdEngineDisconnected {o motor está desligado}
translate B EpdEngineNoAnswer {o motor não respondeu}
translate B EpdDontSave {Não guarde}
translate B EpdReadOnly {somente leitura}
translate B EpdAltered {alterado}
translate B EpdNoMoves {sem movimentos}
translate B positions {posições}
translate B EpdDeleteRow {Excluir linha}
translate B EpdCloseWarning {Este arquivo EPD foi alterado.\nDeseja salvá-lo?}
translate B EpdDeletePosition {Excluir posição}
translate B EpdCopyRecord {Copiar registro}
translate B EpdPasteRecord {Colar registro}

# Tools menu:
menuText B Tools "Ferramentas" 0
menuText B ToolsConfigureEngines "Configurar Motores (engines)" 10 {Gerencia configuração dos motores}
menuText B ToolsEngineWindow "Janela do Motor..." 0 {Abra uma janela do motor de xadrez}
menuText B ToolsCross "Tabela de Cruzamento" 0 {Mostra a tabela de cruzamentos do torneio para o jogo corrente}
menuText B ToolsFilterGraph "Gráfico de Filtro Relativo" 7 \
  {Abre/Fecha a janela do gráfico de filtro} 
menuText B ToolsAbsFilterGraph "Gráfico de Filtro Absoluto" 7 {Abre/Fecha a janela do gráfico de filtro por valor absoluto}
menuText B ToolsOpReport "Relatório de Abertura" 0 \
  {Gera um relatório de abertura para a posição corrente}
menuText B ToolsOpenBaseAsTree "Abre base como árvore" 0   {Abre uma base e a utiliza numa janela de árvore}
menuText B ToolsOpenRecentBaseAsTree "Abre base recente como árvore" 0   {Abre uma base recente e a utiliza numa janela de árvore}
menuText B ToolsTracker "Acompanha Peça"  0 {Abre a janela de acompanhamento de peças} 
menuText B ToolsTraining "Treinamento"  0 {Ferramentas de Treinamento (táticas, aberturas,...) }
menuText B ToolsPlayVsEngine "Jogue contra o motor"  0 {Jogue contra um motor de xadrez}
menuText B ToolsTrainOpenings "Aberturas"  0 {Treinamento com um repertório}
menuText B ToolsTrainTactics "Táticas"  0 {Exercícios de tática}
menuText B ToolsTrainFindBestMove "Procurar melhor movimento"  0 {Procura o melhor movimento}
menuText B ToolsTrainFics "Jogar na internet"  0 {Jogar em  freechess.org}
menuText B ToolsEngineTournament "Torneio de Motores de Xadrez"  0 {Inicia um torneio entre engines de Xadrez}
menuText B ToolsTimeAnalysis "Análise de Tempo" 0 {Mostrar gráfico de tempo do relógio para o jogo atual}
menuText B ToolsBookTuning "Sintonizar Livro" 0 {Sintonizar livro de aberturas}
menuText B ToolsCtgConvert "Converter CTG em OBR..." 0 {Converter um livro ChessBase CTG em um livro OpenBook Rich (.obr)}
menuText B ToolsOpeningBuilder "Abrindo o Construtor..." 0 {Adicione ao jogo aberto, a partir da posição do tabuleiro, as falas do repertório para estudar}
menuText B ToolsRapidAnnotate "Escrever no jogo as pontuações do gráfico" 0 {Escreva as avaliações e anotações do gráfico de pontuação do motor no jogo atual (Ctrl+Shift+A)}
menuText B ToolsDownloadTWIC "Baixar Partidas TWIC" 0 {Baixar as partidas mais recentes The Week In Chess (TWIC)}
menuText B ToolsConnectHardware "Conectar Hardware" 0 {Conectar hardware externo}

menuText B ToolsPInfo "Informação do Jogador"  0 \
  {Abre/atualiza a janela de informação do jogador}
menuText B ToolsPlayerReport "Relatório de jogador..." 3 \
  {Gera um relatório de jogador} 
menuText B ToolsRating "Gráfico de Rating" 0 \
  {Mostra, em um grafico, a evolução do rating de um jogador}
menuText B ToolsExpCurrent "Exporta jogo corrente" 8 \
  {Grava o jogo corrente em um arquivo texto}
menuText B ToolsExpCurrentPGN "Exporta para PGN..." 15 \
  {Grava o jogo corrente em um arquivo PGN}
menuText B ToolsExpCurrentHTML "Exporta para HTML..." 15 \
  {Grava o jogo corrente em um arquivo HTML}
menuText B ToolsExpCurrentHTMLJS "Exportar jogo para arquivo HTML e JavaScript..." 15 {Escreve o jogo corrente em um arquivo HTML e JavaScript}  
menuText B ToolsExpCurrentRTF "Exportar jogo para arquivo RTF..." 15 \
  {Grava o jogo atual em um arquivo RTF preservando a formatação dos comentários}
menuText B ToolsExpFilter "Exporta jogos filtrados" 1 \
  {Exporta todos os jogos filtrados para um arquivo texto}
menuText B ToolsExpFilterPGN "Exporta jogos filtrados - PGN..." 17 \
  {Exporta todos os jogos filtrados para um arquivo PGN}
menuText B ToolsExpFilterHTML "Exporta jogos filtrados - HTML..." 17 \
  {Exporta todos os jogos filtrados para um arquivo HTML}
menuText B ToolsExpFilterHTMLJS "Exporta filtro para arquivo HTML e JavaScript..." 17 {Escreve todos os jogos filtrados para um arquivo HTML e JavaScript}  
menuText B ToolsExpFilterRTF "Exportar filtro para arquivo RTF..." 17 \
  {Grave todos os jogos filtrados em um arquivo RTF preservando a formatação dos comentários}
menuText B ToolsExpFilterCB "Exportar filtro para ChessBase..." 17 \
  {Grave todos os jogos filtrados em um novo banco de dados ChessBase}
menuText B ToolsImportOne "Importa PGN texto..." 0 \
  {Importa jogo de um texto em PGN}
menuText B ToolsImportFile "Importa arquivo de jogos PGN..." 7 \
  {Importa jogos de um arquivo PGN}
menuText B ToolsImportExportFolder "Importar/Exportar uma pasta de bancos de dados..." 0 \
  {Transforme cada arquivo PGN e ChessBase em uma pasta em um banco de dados Scid, ou cada banco de dados Scid em um ChessBase}
menuText B DbImportLumbra "Importar Lumbra Gigabase" 7 {Importe o Gigabase do Lumbra para um banco de dados novo ou aberto, ignorando os jogos que ele já possui}
menuText B DbImportAjedrezCorr "Importar correspondência de Ajedrez" 8 {Baixe os jogos de correspondência da Ajedrez Data em um banco de dados novo ou aberto, ignorando os jogos que já possui}
menuText B DbImportAjedrezOTB "Importar Ajedrez OTB" 16 {Baixe os jogos over-the-board do Ajedrez Data em um banco de dados novo ou aberto, ignorando os jogos que ele já possui}
menuText B DbImportMillionBase "Importar MillionBase" 7 {Baixe o MillionBase 3.45 em um banco de dados novo ou aberto, ignorando os jogos que ele já possui}
menuText B ToolsDownloadManager "Gerenciador de downloads..." 0 {Motores de download, motores de nuvem, bancos de dados e estudos}
menuText B FileImportRTF "Importar jogo RTF..." 0 \
  {Importe um jogo de um arquivo RTF criado por scidCommunity}
menuText B ToolsStartEngine1 "Iniciar motor 1" 0  {Inicia engine 1}
menuText B ToolsStartEngine2 "Iniciar motor 2" 0  {Inicia engine 2}
menuText B ToolsCaptureBoard "Capturar posição atual..." 5  {Salva uma imagem da posio atual.}

# Play menu
menuText B Play "Jogar" 0
menuText B LichessPuzzles "Posições de treino do Lichess" 0 {Resolva quebra-cabeças Lichess interativamente}
menuText B Woodpecker "Método do pica-pau" 0 {Treine táticas em ciclos: o mesmo conjunto, cada vez mais rápido}

# --- Correspondence Chess
menuText B CCResign "Abandonar" 0 {Aceita a derrota (no via eMail)}
menuText B CCClaimDraw "Declarar empate" 0 {Envia o movimento e declara empate (no via eMail)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText B Options "Opções" 0
menuText B OptionsBoardGraphics "Casas..." 0 {Seleciona texturas para as casas}
translate B OptionsBGW {Seleciona texturas para as casas}
translate B OptionsBoardGraphicsText {Seleciona arquivos gráficos para as casas brancas e pretas:}
menuText B OptionsBoardNames "Meus nomes de jogadores..." 0 {Edita meus nomes de jogadores} 
menuText B OptionsExport "Exportação" 0 {Muda as opções de exportação de texto}
menuText B OptionsExportPGNText "Texto do arquivo PGN" 0
menuText B OptionsExportHTMLText "Texto do arquivo HTML" 0
menuText B OptionsFonts "Fontes" 0 {Muda os fontes}
menuText B OptionsFontsRegular "Normal" 0 {Fonte Normal}
menuText B OptionsFontsMenu "Menu" 0 {Alterar fontes no menu} 
menuText B OptionsFontsSmall "Pequeno" 0 {Fonte pequena}
menuText B OptionsFontsTiny "Pequeno" 0 {Muda a fonte pequena}
menuText B OptionsFontsFixed "Fixo" 0 {Fonte de largura fixa}
menuText B OptionsGInfo "Informações do Jogo" 0 {Opções de informação do jogo}
menuText B OptionsLanguage "Linguagem" 0 {Menu de seleção de linguagem}
menuText B OptionsMovesTranslatePieces "Traduzir Peças" 0 {Traduz a primeira letra do nome das peças}
menuText B OptionsMovesHighlightLastMove "Destacar último movimento" 0 {Destaca o último movimento}
menuText B OptionsMovesHighlightLastMoveDisplay "Mostrar Casas" 0 {Mostra o destaque do último movimento}
menuText B OptionsMovesHighlightLastMoveWidth "Espessura" 0 {Espessura da linha}
menuText B OptionsMovesHighlightLastMoveColor "Cor" 0 {Cor da linha}
menuText B OptionsMovesHighlightLastMoveArrow "Mostrar Seta" 0 {Seta de Inclusão Destacada}
menuText B OptionsMovesHighlightLastMoveNag "Mostrar símbolos de anotação" 0
menuText B OptionsMovesHighlightLastMoveEval "Mostrar símbolos de avaliação" 0
menuText B OptionsMoves "Movimentos" 0 {Opções para entrada dos movimentos}
menuText B OptionsGamelist "Lista de jogos" 0 {Opções de lista de jogos}
menuText B OptionsMovesAnimate "Tempo de animação" 1 \
  {Define a quantidade de tempo usada para animar os movimentos} 
menuText B OptionsMovesDelay "Tempo de atraso p/ Jogo automático..." 1 \
  {Define o tempo de espera antes de entrar no modo de jogo automático}
menuText B OptionsMovesCoord "Entrada de movimentos por coordenadas" 0 \
  {Aceita o estilo de entrada de movimentos por coordenadas ("g1f3")}
menuText B OptionsMovesSuggest "Mostrar movimentos sugeridos" 0 \
  {Liga/desliga sugesto de movimentos}
menuText B OptionsShowVarPopup "Mostrar janela de variantes" 0 {Liga/Desliga a janela de variantes}  
menuText B OptionsRepetitionAlert "Alertas de repetição" 0 {Como anunciar uma posição repetida}
menuText B OptionsRepetitionOff "Desligado" 0 {Não anuncie repetições}
menuText B OptionsRepetitionBanner "Bandeira" 0 {Mostrar um banner sem bloqueio que desaparece sozinho}
menuText B OptionsRepetitionDialog "Caixa de diálogo pop-up" 0 {Mostrar uma caixa de diálogo modal que deve ser descartada}
translate B RepetitionTwice {Repetição de 2 vezes}
translate B RepetitionThreefold {Empate - Repetição de 3 Dobras}
menuText B OptionsMovesSpace "Adicionar espaços após o número do movimento" 0 {Adiciona espaços após o número do movimento}  
menuText B OptionsMovesEngineMoveNumbers "Mover números na janela do motor" 0 {Mostrar números de movimentos nas linhas da janela do motor}
menuText B OptionsMovesLichess "Formato Lichess/ChessBase para anotações" 0 {Use o formato Lichess/ChessBase para marcadores quadrados e setas}
menuText B OptionsMovesKey "Autocompletar" 0 \
  {Liga/desliga auto completar a partir do que for digitado}
menuText B OptionsMovesShowVarArrows "Mostrar Setas para variantes" 0 {Liga/Desliga as setas que mostram movimentos em variantes}
menuText B OptionsMovesShowEngineVariationArrows "Mostrar setas para variantes do motor" 0 {Setas liga/desliga mostrando linhas de variação do motor no modo multiPV}
menuText B OptionsMovesGlossOfDanger "Códigos de Cor para Perigo" 0 {Liga/Desliga os códigos de cor para perigo}
translate B OptionsGlistWheelRows {Linhas por entalhe de roda}
translate B OptionsMovesTreeDepth {Profundidade de movimentação da janela de árvore padrão}
translate B OptionsMovesEnginePvLength {Comprimento do display PV do motor}
translate B OptionsMovesEngineHistory {Mostrar histórico de pesquisa do motor}
menuText B OptionsNumbers "Formato de Números" 0 {Selecione o formato usado para números}
menuText B OptionsTheme "Tema" 0 {Muda a aparência da interface}
menuText B OptionsWindows "Janelas" 0 {Opções para Janelas}
menuText B OptionsSounds "Sons" 2 {Configura sons para anunciar os movimentos} 
menuText B OptionsResources "Recursos..." 0 {Escolher pastas e arquivos de recursos}
menuText B OptionsWindowsDock "Estacionar janelas" 0 {Estaciona as janelas}
menuText B OptionsQuickFindBar "Mostrar barra de localização rápida" 5 {Mostrar ou ocultar a barra de pesquisa da Localização rápida na parte superior da janela principal}
menuText B OptionsWindowsSaveLayout "Salvar layout" 0 {Salva o layout das janelas}
menuText B OptionsWindowsRestoreLayout "Restaurar layout" 0 {Restaura layout}
menuText B OptionsResetGeometry "Redefinir geometria da janela" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText B OptionsLayoutDefault "1 (padrão)" 0
menuText B OptionsWindowsShowGameInfo "Mostrar Informações do Jogo" 0 {Mostra informações do jogo}
menuText B OptionsWindowsAutoLoadLayout "Carregar primeiro layout na entrada" 0 {Carrega automaticamente o primeiro layout ao entrar na aplicação}
menuText B OptionsECO "Carregar arquivo ECO" 7 {Carrega o arquivo com a classificação ECO}
menuText B OptionsSpell "Carregar arquivo de verificação ortográfica" 6 \
  {Carrega o arquivo de verificação ortográfica do Scid}
menuText B OptionsTable "Diretório de tabelas de base" 0 \
  {Selecione um arquivo de tabela de base; todas as tabelas nesse diretório serão usadas}
menuText B OptionsRecent "Arquivos recentes..." 0 \
  {Muda o número de arquivos recentes no menu Arquivo} 
menuText B OptionsBooksDir "Diretório de Livros" 0 {Define o diretório para os livros de aberturas}
menuText B OptionsTacticsBasesDir "Diretório de bases" 0 {Define o diretório para as bases de treinamento de táticas}
menuText B OptionsPhotosDir "Diretório de Fotos" 0 {Define o diretório base de fotos}
menuText B OptionsThemeDir "Carregar Tema(s)"  0 {Carrega arquivo de tema para a tela}
translate B OptionsThemeOmarchy {Siga o tema Omarchy}
menuText B OptionsSave "Salvar Configuração" 0 \
  "Salva a configuração no arquivo $::optionsFile"
menuText B OptionsAutoSave "Salva Opções ao sair" 0 \
  {Salva automaticamente todas as opções quando sair do Scid}

# Help menu:
menuText B Help "Ajuda" 0
menuText B HelpContents "Conteúdo" 0 {Mostra a página de conteúdo da ajuda}
menuText B HelpIndex "Índice" 0 {Índice da Ajuda}
menuText B HelpGuide "Consulta Rápida" 0 {Mostra a página de consulta rápida}
menuText B HelpHints "Dicas" 0 {Mostra a página de dicas}
menuText B HelpContact "Informações para contato" 0 {Mostra a página com informações para contato}
menuText B HelpTip "Dica do dia" 0 {Mostra uma dica útil do Scid}
menuText B HelpStartup "Janela de Inicialização" 0 {Mostra a janela de inicialização}
menuText B HelpAbout "Sobre scidCommunity" 0 {Informações sobre o scidCommunity}
menuText B UpdateCheck "Verifique se há atualizações" 0 {Verifique se há uma nova versão do scidCommunity}
translate B UpdateChecking "Verificando atualizações..."
translate B UpdateUpToDate "Você está executando a versão mais recente do scidCommunity (%s)."
translate B UpdateAvailable "Uma nova versão do scidCommunity está disponível: %s\n\nVocê está executando o %s."
translate B UpdateDownloadInstall "Baixe e instale"
translate B UpdateViewRelease "Ver notas de versão"
translate B UpdateNotNow "Agora não"
translate B UpdateCheckFailed "scidCommunity não pôde verificar atualizações. Verifique sua conexão com a Internet e tente novamente."
translate B UpdateInstallConfirm "O scidCommunity %s será baixado e instalado.\n\nscidCommunity será fechado quando o download terminar e, em seguida, execute o instalador."
translate B UpdateDownloading "Baixando scidCommunity %s..."
translate B UpdateDownloaded "Baixado %s"
translate B UpdateDownloadFailed "O download da atualização falhou. Por favor, tente novamente mais tarde."

# Toolbar tooltips:
menuText B RotateBoard "Girar tabuleiro" 0 {Girar tabuleiro}

# Game info box popup menu:
menuText B GInfoHideNext "Ocultar próximo movimento" 0
menuText B GInfoMaterial "Mostrar valor de material" 0
menuText B GInfoFEN "Mostrar Diagrama FEN" 16
menuText B GInfoMarks "Mostrar setas e casas coloridas" 7
menuText B GInfoWrap "Quebra de linhas longas" 0
menuText B GInfoFullComment "Mostrar comentário completo" 8
menuText B GInfoPhotos "Mostrar Fotos" 5 
menuText B GInfoTBNothing "Tabelas de Base: nada" 12
menuText B GInfoTBResult "Tabelas de Base: apenas resultado" 12
menuText B GInfoTBAll "Tabelas de Base: resultado e melhores movimentos" 19
menuText B GInfoDelete "Recuperar este jogo" 0
menuText B GInfoMark "Desmarcar este jogo" 0
menuText B GInfoInformant "Configurar valores do informante" 0

# General buttons:
translate B QuickFindShortcutHint {Ctrl+K}
translate B QuickFindCatAll {Todos}
translate B QuickFindCatCmd {Comandos}
translate B QuickFindCatWin {Windows}
translate B QuickFindCatDb {Bancos de dados}
translate B QuickFindCatChess {Jogos e Ecologia}
translate B QuickFindCatPlay {Jogo e motores}
translate B QuickFindCatPref {Preferências}
translate B QuickFindCatHelp {Ajuda}
translate B QuickFindSecCmd {Comandos e menus}
translate B QuickFindSecWin {Janelas e painéis}
translate B QuickFindSecDb {Bancos de dados, arquivos e marcadores}
translate B QuickFindSecChess {Jogos, Jogadores e Aberturas (ECO)}
translate B QuickFindSecPlay {Motores, jogo e treinamento}
translate B QuickFindSecPref {Preferências}
translate B QuickFindSecHelp {Ajuda}
translate B QuickFindPrefixCmd {> Comandos}
translate B QuickFindPrefixWin {vencer: janelas}
translate B QuickFindPrefixDb {banco de dados: bancos de dados}
translate B QuickFindPrefixEco {eco: Aberturas}
translate B QuickFindPrefixPlayer {jogador: Jogadores}
translate B QuickFindPrefixGame {jogo: Jogos}
translate B QuickFindPrefixEng {pt: Motores}
translate B QuickFindPrefixPref {preferência: Preferências}
translate B QuickFindPrefixHelp {? Ajuda}
translate B QuickFindViewList {Lista}
translate B QuickFindViewGrid {Grade}
translate B QuickFindShowMore {Mostrar mais (+%d)}
translate B QuickFindShowLess {Mostrar menos}
translate B QuickFindSuggested {Sugerido}
translate B QuickFindScopedPrefixes {Prefixos com escopo}
translate B QuickFindRecentSearches {Pesquisas recentes}
translate B QuickFindClearHistory {Claro}
translate B QuickFindNoHistory {Nenhuma pesquisa recente}
translate B QuickFindNoResults {Nenhum item correspondente}
translate B QuickFindCountAll {%d resultados}
translate B QuickFindCountTop {Principais %d de %d}
translate B QuickFindEmptyHint {Nenhuma correspondência encontrada. Tente outra palavra-chave ou mude de categoria.}
translate B QuickFindFooterHint {↑↓ Navegar · Entrar Abrir · Filtro de abas · Esc Fechar}
translate B QuickFindBadgeOpen {Abrir}
translate B QuickFindFocusWindow {Concentre-se ou mostre}
translate B QuickFindOpenWindow {Abrir janela}
translate B QuickFindActive {Ativo}
translate B QuickFindSearchGamesFmt {Pesquisar jogos no banco de dados atual: %s}
translate B QuickFindSearchGamesSub {Filtre o banco de dados atual e abra a lista de jogos}
translate B QuickFindUciEngine {Motor UCI · Iniciar análise}
translate B QuickFindReasonPlayMode {Modo de jogo}
translate B QuickFindReasonNotRunning {Não está em execução}
translate B QuickFindReasonClipbase {Base de clipe}
translate B QuickFindReasonReadOnly {Somente leitura}
translate B QuickFindReasonNoGame {Nenhum jogo carregado}
translate B QuickFindReasonEmptyDb {Banco de dados vazio}
translate B QuickFindReasonUnavailable {Indisponível}

translate B LichessOpenExplore {Lichess OpenExplore}
translate B LichessTitle {Explorador de abertura do Lichess}
translate B LichessApiTokenReq {Token da API Lichess (obrigatório):}
translate B LichessDatabase {Banco de dados:}
translate B LichessMasters {Mestres}
translate B LichessGames {Jogos de Lichess}
translate B LichessPlayer {Jogador}
translate B LichessNumMoves {Número de movimentos:}
translate B LichessTopGames {Principais jogos:}
translate B LichessRecentGames {Jogos recentes:}
translate B LichessSinceYear {Desde o ano:}
translate B LichessUntilYear {Até ano:}
translate B LichessSinceMonth {Desde (AAAA-MM):}
translate B LichessUntilMonth {Até (AAAA-MM):}
translate B LichessTimeControls {Controles de tempo}
translate B LichessRatingGroups {Grupos de classificação}
translate B LichessPlayerName {Nome de usuário do jogador:}
translate B LichessPlayerColor {Cor do jogador:}
translate B LichessWhite {Branco}
translate B LichessBlack {Preto}
translate B LichessGameModes {Modos de jogo}
translate B LichessRated {Avaliado}
translate B LichessCasual {Casual}
translate B LichessTokenRequired {É necessário um token de API do Lichess.\n\nDesde março de 2026, o Lichess exige um token de API para acessar o Opening Explorer. Insira seu token no campo "Token da API Lichess" acima.\n\nVocê pode criar um token em: https://lichess.org/account/oauth/token}
translate B LichessPlayerRequired {Por favor, insira um nome de usuário Lichess para o banco de dados do Player.}
translate B LichessQuerying {Consultando o Lichess abrindo o Explorer...}
translate B LichessFailedQuery {Falha ao consultar o Explorador de Abertura do Lichess:\n%s}
translate B LichessPositionNotFound {Posição não encontrada no banco de dados %s.\n\nA API retornou:\n%s}
translate B LichessResultsTitle {Explorador de Abertura do Lichess - Banco de Dados %s}
translate B LichessSummaryInfo {Total: %s jogos |  As brancas vencem: %s (%s%%) |  Sorteios: %s (%s%%) |  As pretas vencem: %s (%s%%)}
translate B LichessNoGamesFound {Nenhum jogo encontrado para esta posição.}
translate B LichessMoves {Movimentos:}
translate B LichessColMove {Mover}
translate B LichessColWhite {Branco}
translate B LichessColDraws {Empates}
translate B LichessColBlack {Preto}
translate B LichessColTotal {Total}
translate B LichessColWinPct {Ganhar%}
translate B LichessColAvgRating {Avaliação média}
translate B LichessColECO {ECO}
translate B LichessColOpening {Abertura}
translate B LichessTopGamesTitle {Principais jogos:}
translate B LichessRecentGamesTitle {Jogos recentes:}
translate B LichessColWinner {Vencedor}
translate B LichessColWhiteRating {Classificação W.}
translate B LichessColBlackRating {B. Classificação}
translate B LichessColDate {Data}
translate B LichessLoadGameConfirm {Carregar o jogo %s vs %s (ID: %s) na base de clipe?}
translate B LichessLoadGameTitle {Carregar jogo}
translate B LichessFetchGameFailed {Falha ao buscar o jogo %s:\n%s}
translate B LichessGameNotFound {Jogo %s não encontrado no Lichess.}
translate B LichessImportFailed {Falha ao importar o jogo:\n%s}
translate B LichessGameLoaded {Jogo carregado no clipbase com sucesso.}

# Lichess Puzzles
translate B LichessPuzzlesTitle {Quebra-cabeças de Lichess}
translate B LichessPuzzlesDailyTitle {Quebra-cabeça diário}
translate B LichessPuzzlesQuerying {Consultando quebra-cabeças do Lichess...}
translate B LichessPuzzlesFailed {Falha ao consultar os quebra-cabeças do Lichess:\n%s}
translate B LichessPuzzlesParseError {Falha ao analisar os dados do quebra-cabeça}
translate B LichessPuzzlesLoadError {Falha ao carregar a posição do quebra-cabeça}
translate B LichessPuzzlesSolve {Sua vez! Encontre a melhor jogada.}
translate B LichessPuzzlesCorrect {Boa jogada!}
translate B LichessPuzzlesWrong {Essa não é a decisão – tente outra coisa.}
translate B LichessPuzzlesBestMove {Melhor jogada!  Continue...}
translate B LichessPuzzlesSolved {Quebra-cabeça resolvido! Parabéns!}
translate B LichessPuzzlesPlaying {Resolvendo quebra-cabeça...}
translate B LichessPuzzlesStop {Parar}
translate B LichessPuzzlesNew {Novo quebra-cabeça}
translate B LichessPuzzlesHint {Obtenha uma dica}
translate B LichessPuzzlesViewSolution {Ver solução}
translate B LichessPuzzlesHintMsg {Veja a peça em %s.}
translate B LichessPuzzlesSolutionMsg {Solução:\n%s}
translate B LichessPuzzlesDifficulty {Dificuldade:}
translate B LichessPuzzlesDiffEasiest {Muito fácil}
translate B LichessPuzzlesDiffEasier {Fácil}
translate B LichessPuzzlesDiffNormal {Normal}
translate B LichessPuzzlesDiffHarder {Difícil}
translate B LichessPuzzlesDiffHardest {Muito difícil}
translate B LichessPuzzlesColor {Jogue como:}
translate B LichessPuzzlesNextColor {Próxima cor do quebra-cabeça:}
translate B LichessPuzzlesSideToMove {Lado para mover}
translate B LichessPuzzlesSolvedTitle {Quebra-cabeça resolvido!}
translate B LichessPuzzlesTheme {Tema:}
translate B LichessPuzzlesMix {Mistura saudável}
translate B LichessPuzzlesId {ID do quebra-cabeça}
translate B LichessPuzzlesPlays {Jogadas}
translate B LichessPuzzlesThemes {Temas}
translate B LichessPuzzlesPerf {Tipo}
translate B LichessPuzzlesClock {Relógio}
translate B LichessPuzzlesRated {Avaliado}
translate B LichessPuzzlesGame {Jogo}
translate B LichessPuzzlesNoNew {Não foram encontrados novos quebra-cabeças para essas configurações.\n\nTente alterar o tema, a dificuldade ou a cor do quebra-cabeça.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate B ObuilderTitle {Abrindo o Construtor}
translate B ObuilderIntro {Acrescenta ao jogo aberto, a partir da posição do tabuleiro, as linhas essenciais para estudar. Um banco de dados de jogos fornece os movimentos: os seus são os que os jogadores fortes escolhem, os do oponente são os que você provavelmente encontrará. As avaliações do motor da nuvem Lichess verificam-nas e julgam onde cada linha termina. Os movimentos já presentes no jogo permanecem.}
translate B ObuilderRepertoire {Repertório}
translate B ObuilderLevel {Cobertura}
translate B ObuilderLevelTip {Quantas respostas do oponente o arquivo cobre. Ele não escolhe seus movimentos: o Elo médio e o estilo de seus oponentes sim. Preparação rápida: algumas linhas para examinar antes do jogo. Clube: as respostas foram encontradas com mais frequência. Torneio: um arquivo para estudar e jogar. Enciclopédico: as raras respostas também. Cada escolha preenche os campos Avançados.}
translate B ObuilderLevelDesc_quick {Apenas as respostas principais, para ver antes do jogo: até %s linhas, %s movimentos profundos}
translate B ObuilderLevelDesc_club {As respostas que você encontrará com mais frequência: até %s linhas, %s se move profundamente}
translate B ObuilderLevelDesc_tournament {Também as respostas menos comuns, para que poucos oponentes possam surpreendê-lo: até %s linhas, %s movimentos profundos}
translate B ObuilderLevelDesc_encyclopedic {Quase tudo que é tocado, respostas raras também: até %s linhas, %s se move profundamente}
translate B ObuilderLevel_quick {Preparação rápida}
translate B ObuilderLevel_club {Clube}
translate B ObuilderLevel_tournament {Torneio}
translate B ObuilderLevel_encyclopedic {Enciclopédico}
translate B ObuilderCustom {Personalizado}
translate B ObuilderOppElo {O Elo médio dos seus oponentes}
translate B ObuilderOppEloHelp {Você também conhecerá jogadores mais fortes? Aumente a cobertura, não o Elo.}
translate B ObuilderOppEloTip {A classificação média dos adversários que você espera: para um evento, aquele evento; caso contrário, o dos adversários do seu último ano. Ele decide ambos os lados. Suas respostas são avaliadas nos jogos recentes dos adversários dentro de 200 pontos; quanto menos forem, mais todo o banco de dados conta. Seus movimentos são aqueles escolhidos por jogadores com pelo menos esta classificação (de 2.400 para cima: de pelo menos 2.400, acima disso os jogos são muito poucos). O arquivo também vale contra oponentes mais fortes: eles o abandonam com menos frequência do que os oponentes comuns. 0 = todos os oponentes.}
translate B ObuilderStyle {Estilo de seus movimentos}
translate B ObuilderStyle_main {Linhas principais}
translate B ObuilderStyleDesc_main {Os movimentos que os jogadores fortes mais jogam}
translate B ObuilderStyleTip_main {Em cada uma de suas jogadas, aquela jogada com mais frequência nas partidas em que seu lado tem pelo menos a classificação Elo do oponente (Avançado: Elo mínimo para minhas jogadas).}
translate B ObuilderStyle_trending {Tendências}
translate B ObuilderStyleDesc_trending {O que os jogadores fortes mais escolheram nos últimos anos}
translate B ObuilderStyleTip_trending {A jogada com maior participação entre os jogos de jogadores fortes dos últimos anos (Avançado: Anos recentes).}
translate B ObuilderStyle_sidelines {Margens}
translate B ObuilderStyleDesc_sidelines {Menos jogadas, mas jogadas acertadas: surpreendem o adversário}
translate B ObuilderStyleTip_sidelines {Uma jogada com 2-15% dos jogos que é pelo menos tão boa quanto a jogada principal: pela avaliação da nuvem (dentro de 0,3 do melhor) quando há uma, senão um verde ou ! /!? movimento do livro, caso contrário, uma pontuação corrigida pelo número de jogos e um desempenho tão alto.}
translate B ObuilderStyle_sharp {Afiado}
translate B ObuilderStyleDesc_sharp {Posições complexas e resultados decisivos}
translate B ObuilderStyleTip_sharp {Poucos empates e pontuação de pelo menos 45%; reis roqueados em alas opostas contam a seu favor.}
translate B ObuilderStyle_gambits {Gambitos}
translate B ObuilderStyleDesc_gambits {Material fornecido para iniciativa e desenvolvimento}
translate B ObuilderStyleTip_gambits {Ao longo da continuação mais jogada, seu lado está pelo menos um peão a menos em alguns meios-movimentos; ainda deve pontuar pelo menos 42% e, com a avaliação da nuvem, não ser pior do que cerca de -0,7.}
translate B ObuilderStyle_solid {Sólido}
translate B ObuilderStyleDesc_solid {Posições tranquilas, exchanges e pouco risco}
translate B ObuilderStyleTip_solid {Muitos empates, pontuação de pelo menos 48% e peças trocadas em poucos meios movimentos.}
translate B ObuilderStyleFallback {Nas posições %s o estilo não encontrou movimento: Linhas principais foram usadas lá.}
translate B ObuilderSources {Fontes}
translate B ObuilderDatabase {Banco de dados de referência}
translate B ObuilderDatabaseTip {Os jogos de onde vêm as estatísticas. O banco de dados de uma janela Árvore aberta é escolhido primeiro.}
translate B ObuilderDatabaseHelp {Essencial: cada movimento e porcentagem vem de seus jogos. Quanto maior e mais recente, melhor.}
translate B ObuilderBook {Livro}
translate B ObuilderBookTip {Um livro OpenBook Rich (.obr) avalia os movimentos: vermelho e? /?! aqueles nunca são escolhidos, verdes e! /!? aqueles contam como som para Sidelines. Qualquer livro, Poliglota (.bin) também, dá o seu último movimento de uma linha onde o banco de dados não possui jogos.}
translate B ObuilderNoBook {Nenhum livro}
translate B ObuilderOtherBook {Outro...}
translate B ObuilderNoBookHint {Os jogos e a avaliação da nuvem decidem sozinhos. Best é um livro ChessBase .ctg, que marca movimentos bons e ruins (Ferramentas: Converter CTG em OBR); sem ele, o Elo2400.bin vem com o programa.}
translate B ObuilderObrHint {Os movimentos que ele marca como ruins nunca são escolhidos; aqueles que ele marca como bons contam como laterais sólidas.}
translate B ObuilderBinHint {Termina uma linha onde o banco de dados não possui jogos: Elo2400.bin com o que os jogadores acima de 2400 escolheram. Best é um livro ChessBase .ctg, que também marca movimentos bons e ruins: Ferramentas: Converter CTG em OBR.}
translate B ObuilderBookMove {livro}
translate B ObuilderCloudEval {Lichess avaliação de nuvem}
translate B ObuilderCloudEvalHelp {A opinião de um motor sobre Sidelines, Gambits e o final de cada linha. As vagas (FEN) são enviadas para lichess.org.}
translate B ObuilderCloudEvalTip {Gratuito e sem conta. Usado para a qualidade de Sidelines e Gambits, um símbolo de avaliação no final de cada linha e sua última jogada onde o banco de dados não possui jogos. Muitas vezes faltam posições profundas; sem rede, o arquivo é construído de qualquer maneira.}
translate B ObuilderEvalDown {Lichess não respondeu: o arquivo foi construído sem a avaliação da nuvem.}
translate B ObuilderEvalMove {avaliação de nuvem}
translate B ObuilderReplyStats {Escreva com que frequência cada resposta é reproduzida}
translate B ObuilderReplyStatsHelp {Somente quando o oponente tiver mais de uma resposta, por exemplo: 3.Bc4 {Cf6 52%, Bc5 43% (52919 jogos)}}
translate B ObuilderReplyStatsTip {Um comentário antes das respostas informa rapidamente com que frequência cada uma é reproduzida. Os números são os de todo o banco de dados no dia da construção, como na janela Árvore; a ordem é a das linhas, primeiro as respostas mais prováveis ​​hoje dos seus oponentes (veja o Elo deles): aquela que ultrapassou uma resposta jogada mais no passado diz "recentemente à frente dela". Desligue-o para obter uma notação mais limpa, por exemplo, se o arquivo for para uma máscara.}
translate B ObuilderAdvanced {Avançado}
translate B ObuilderOpt_pCutoff {Limite de probabilidade}
translate B ObuilderOptHelp_pCutoff {A resposta de um adversário é incluída apenas se pelo menos esta parcela dos jogos da posição inicial a atingir. Inferior = arquivo maior.}
translate B ObuilderOptTip_pCutoff {A parcela conta apenas as escolhas do oponente: seus próprios movimentos não a reduzem. O valor da preparação rápida fornece algumas linhas curtas. Torneio é o arquivo de um jogador de torneio.}
translate B ObuilderOpt_minGames {Jogos mínimos}
translate B ObuilderOptHelp_minGames {Uma resposta jogada em menos jogos não entra: poucos para distinguir um hábito do acaso.}
translate B ObuilderOptTip_minGames {Contado em todo o banco de dados de referência. A resposta mais jogada é a exceção: a linha continua até os jogos mínimos para suas jogadas.}
translate B ObuilderOpt_minGamesMine {Jogos mínimos para suas jogadas}
translate B ObuilderOptHelp_minGamesMine {Um de seus movimentos só é candidato se jogadores fortes o tiverem jogado pelo menos esse número de vezes. Com menos jogos uma fila para.}
translate B ObuilderOptTip_minGamesMine {Se nenhuma jogada chegar até ele entre os jogos dos jogadores fortes, todos os jogos do banco de dados serão utilizados.}
translate B ObuilderOpt_maxPly {Profundidade máxima}
translate B ObuilderOptHelp_maxPly {Meio movimento além da posição inicial.}
translate B ObuilderOptTip_maxPly {Uma linha que pára na sua vez ainda recebe a sua jogada no final.}
translate B ObuilderOpt_maxLines {Máximo de linhas}
translate B ObuilderOptHelp_maxLines {Limite no número de linhas: as mais prováveis ​​são mantidas.}
translate B ObuilderOptTip_maxLines {As linhas crescem primeiro a partir da posição mais provável, então a tampa corta as mais raras onde quer que estejam.}
translate B ObuilderOpt_maxReplies {Respostas por posição}
translate B ObuilderOptHelp_maxReplies {Quantos oponentes respondem no máximo para cada posição.}
translate B ObuilderOptTip_maxReplies {As respostas mais reproduzidas vêm primeiro.}
translate B ObuilderOpt_myAlternatives {Suas alternativas}
translate B ObuilderOptHelp_myAlternatives {Segundas escolhas para o seu lado, ao lado do seu movimento principal.}
translate B ObuilderOptTip_myAlternatives {0 = apenas um movimento. Uma alternativa começa com sua probabilidade multiplicada pelo peso abaixo, portanto suas linhas são mais curtas.}
translate B ObuilderOpt_altFactor {Peso das alternativas}
translate B ObuilderOptHelp_altFactor {Entre 0 e 1: quanto mais baixo, mais curtas serão as linhas das suas segundas escolhas.}
translate B ObuilderOptTip_altFactor {A probabilidade de uma alternativa é a probabilidade da posição vezes esse peso.}
translate B ObuilderOpt_theoryElo {Elo mínimo para meus movimentos}
translate B ObuilderOptHelp_theoryElo {Seus movimentos são escolhidos em jogos de jogadores com classificação pelo menos assim. 0 = Elo do seu oponente.}
translate B ObuilderOptTip_theoryElo {Com 0 segue o Elo médio dos seus oponentes, até 2400. Escreva um número para aprender com jogadores mais fortes do que aqueles que você conhece.}
translate B ObuilderOpt_trendYears {Últimos anos}
translate B ObuilderOptHelp_trendYears {Quantos anos recentes contam como atuais, para as respostas do adversário e para o estilo Trending.}
translate B ObuilderOptTip_trendYears {Contagem regressiva a partir do ano atual. A moda muda: uma resposta comum há vinte anos dificilmente pode ser encontrada hoje.}
translate B ObuilderOpt_modelGames {Jogos de modelo}
translate B ObuilderOptHelp_modelGames {Termina cada linha com um jogo para aprender, vencido ao seu lado (um empate onde nenhuma vitória vale muito).}
translate B ObuilderOptTip_modelGames {Os preferidos são jogadores fortes, sobretudo do seu lado e contra um adversário não muito mais fraco, e dos últimos anos. Um jogo perdido nunca é mostrado.}
translate B ObuilderOpt_extendMain {Continuar linhas}
translate B ObuilderOptHelp_extendMain {Abaixo do limite, uma linha continua com a resposta mais reproduzida em vez de parar.}
translate B ObuilderOpt_extendFloor {Até que ponto as linhas continuam}
translate B ObuilderOptHelp_extendFloor {Uma linha continua abaixo do limite enquanto sua probabilidade é pelo menos esta parcela do limite.}
translate B ObuilderOptTip_extendFloor {As linhas raras começam mais perto e terminam mais cedo que as principais. Maior = linhas mais curtas; 0 = até a profundidade máxima.}
translate B ObuilderOptTip_extendMain {O limite então decide onde o arquivo se ramifica; as linhas continuam por um tempo, quanto mais, mais prováveis ​​elas são.}
translate B ObuilderCriticals {Adicione respostas raras, mas perigosas}
translate B ObuilderCriticalsHelp {Armadilhas, movimentos que sua resposta natural não controla, erros para punir: uma linha curta, marcada como "Complicado" ou "Erro"}
translate B ObuilderCriticalsTip {Uma armadilha (quem joga com pontuação acima de sua classificação), uma resposta onde sua resposta natural falha, uma resposta com apenas uma resposta boa ou um erro que vale a pena punir (uma vitória rápida e não óbvia ou uma posição acertada). Os dois últimos precisam da avaliação da nuvem.}
translate B ObuilderCritTrap {Complicado: seus jogadores pontuam %s Elo acima de sua classificação}
translate B ObuilderCritNatural {Complicado: as pontuações naturais %s %s%%, %s %s%%}
translate B ObuilderCritOnly {Complicado: apenas %s contém}
translate B ObuilderCritError {Erro: punir (%s)}
translate B ObuilderRareLevel {Raro no seu nível: %s%% de jogos recentes em %s-%s, %s%% de todos os jogos}
translate B ObuilderRareNow {Agora raro: %s%% de jogos recentes, %s%% de todos os jogos}
translate B ObuilderStyled {Estilo: %s}
translate B ObuilderRefMain {Linhas principais: %s%%, %s jogos}
translate B ObuilderRefBest {Melhor motor: %s, %s à frente do próximo movimento em profundidade %s}
translate B ObuilderRefOtb {Melhor no tabuleiro: pontua %s%% mais do que as classificações dos jogadores prevêem, em comparação com os outros movimentos (%s jogos)}
translate B ObuilderBuild {Construir}
translate B ObuilderSearching {Pesquisando no banco de dados...}
translate B ObuilderProgress {Posições: %s, linhas: %s}
translate B ObuilderCancelled {Cancelado: nada foi adicionado ao jogo}
translate B ObuilderMoved {O tabuleiro mudou durante a construção: nada foi adicionado ao jogo}
translate B ObuilderSummary {Agora no jogo: %s linhas, %s movimentos, %s meios movimentos profundos}
translate B ObuilderFromStart {Da posição inicial}
translate B ObuilderGames {%s jogos}
translate B ObuilderAhead {recentemente à frente de %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate B WoodpeckerTitle {Método do pica-pau}
translate B WoodpeckerColName {Definir}
translate B WoodpeckerColExercises {Exercícios}
translate B WoodpeckerColCycle {Ciclo}
translate B WoodpeckerColProgress {Este ciclo}
translate B WoodpeckerColLast {Última sessão}
translate B WoodpeckerColDays {Dias}
translate B WoodpeckerColTime {Tempo de resolução}
translate B WoodpeckerColResults {resolvido/falhou}
translate B WoodpeckerColPct {Pontuação}
translate B WoodpeckerColDate {Data}
translate B WoodpeckerColDuration {Duração}
translate B WoodpeckerColPoints {Pontos}
translate B WoodpeckerNew {Novo conjunto...}
translate B WoodpeckerOpenDatabase {Banco de dados de quebra-cabeças aberto}
translate B WoodpeckerTrain {Trem}
translate B WoodpeckerEvaluate {Avaliar...}
translate B WoodpeckerStats {Estatísticas}
translate B WoodpeckerDelete {Excluir}
translate B WoodpeckerContinue {Continuar (Entrar)}
translate B WoodpeckerSessionOptions {Sessão}
translate B WoodpeckerAutoPause {Pausa após cada exercício}
translate B WoodpeckerNoIdlePause {Não faça pausa quando estiver ocioso (o relógio continua funcionando)}
translate B WoodpeckerPausedAfter {Pausa após o exercício. Percorra a solução e pressione Continuar (Enter).}
translate B WoodpeckerPause {Pausa}
translate B WoodpeckerResume {Retomar}
translate B WoodpeckerEnd {Encerrar sessão}
translate B WoodpeckerNoSets {Ainda sem conjunto: pressione Novo conjunto para começar com os quebra-cabeças incluídos no Scid, para baixar mais de Lichess, ou para usar um livro PGN.}
translate B WoodpeckerUnrated {%d de %d exercícios não têm ! / !! notas: avalie o conjunto para ganhar esses bônus (as sessões anteriores também são reavaliadas).}
translate B WoodpeckerCycleOver {O ciclo %d está completo. Descanse até %s, depois começa o próximo ciclo, com metade dos dias.}
translate B WoodpeckerCycleLine {Ciclo %d: %d/%d concluído, %d dias planejados, prazo %s.}
translate B WoodpeckerQuotaLine {Hoje: %d de %d exercícios.}
translate B WoodpeckerQuotaRaised {Você está um pouco atrasado: a meta de hoje é %d em vez de %d.}
translate B WoodpeckerDeadlineMoved {Após o intervalo o prazo passou de %d dias, para %s; a meta diária é %d.}
translate B WoodpeckerOverStretch {O ciclo atingiu o dobro da duração planejada: o prazo permanece em %s e a meta diária é %d.}
translate B WoodpeckerDeleteAsk {Excluir o conjunto "%s" com seu banco de dados e estatísticas?}
translate B WoodpeckerNewTitle {Novo conjunto de pica-pau}
translate B WoodpeckerName {Nome}
translate B WoodpeckerFromLichess {Quebra-cabeças de Lichess}
translate B WoodpeckerFromPuzzles {Quebra-cabeças incluídos no Scid (quebra-cabeças classificados Lichess)}
translate B WoodpeckerAdvanced {Avançado}
translate B WoodpeckerUseLichess {Obtenha quebra-cabeças de Lichess em vez dos conjuntos incluídos}
translate B WoodpeckerPicking {Escolhendo os quebra-cabeças...}
translate B WoodpeckerShortAsk {Apenas %d dos %d quebra-cabeças solicitados permanecem no seu nível entre aqueles incluídos no Scid.

Baixe o outro %d de Lichess?

Não: o conjunto é criado com os quebra-cabeças encontrados.}
translate B WoodpeckerNoPuzzles {Nenhum quebra-cabeça resta para este nível, tema e lado.}
translate B WoodpeckerCount {Exercícios}
translate B WoodpeckerDifficulty {Dificuldade}
translate B WoodpeckerTheme {Tema}
translate B WoodpeckerThemeMix {Misto (recomendado)}
translate B WoodpeckerColor {Lado}
translate B WoodpeckerColor_both {Ambos}
translate B WoodpeckerColor_white {Branco}
translate B WoodpeckerColor_black {Preto}
translate B WoodpeckerToken {Token Lichess}
translate B WoodpeckerFromFile {Banco de dados PGN ou Scid (por exemplo, um livro)}
translate B WoodpeckerFileHelp {Cada jogo que parte de uma posição preparada torna-se um exercício: sua linha principal é a solução, as variações são ignoradas. Do autor! e !! são mantidos.}
translate B WoodpeckerDays1 {Primeiro ciclo (dias)}
translate B WoodpeckerRestDays {Descanse entre os ciclos (dias)}
translate B WoodpeckerDaysHelp {Cada ciclo posterior ocupa metade dos dias do anterior: o objetivo é reduzir pela metade o tempo de resolução de cada ciclo.}
translate B WoodpeckerLoad {Cerca de %d exercícios por dia durante %d dias.}
translate B WoodpeckerLoadOneDay {Todos os %d exercícios em um dia.}
translate B WoodpeckerLoadLeft {Cerca de %d exercícios por dia durante os %d dias restantes.}
translate B WoodpeckerCircle {Círculo interno...}
translate B WoodpeckerCircleTitle {Círculo interno}
translate B WoodpeckerCircleIntro {Não há tempo suficiente para todo o conjunto? Guarde apenas os primeiros exercícios: eles passam a ser o seu ciclo, para repetir quantas vezes quiser, com os habituais dias de descanso e estatísticas. Nada é apagado: os outros exercícios esperam até você decidir o que fazer com eles.}
translate B WoodpeckerCircleSize {Exercícios no círculo}
translate B WoodpeckerCircleOf {de %d}
translate B WoodpeckerCircleDaysLeft {Dias restantes no ciclo %d}
translate B WoodpeckerCircleDaysNext {Dias para o ciclo %d}
translate B WoodpeckerCircleRest {Os outros exercícios %d:}
translate B WoodpeckerCircleKeep {Mantenha-os trancados neste conjunto}
translate B WoodpeckerCircleMove {Mova-os para um novo conjunto agora}
translate B WoodpeckerCircleGive {Devolva-os aos quebra-cabeças incluídos}
translate B WoodpeckerCircleKeepHelp {Recomendado. Eles ficam no set com seus ! e !! e ficam de fora dos ciclos. Abra-os mais tarde com Círculo interno...: eles vêm depois do círculo.}
translate B WoodpeckerCircleMoveHelp {Eles se tornam um conjunto próprio, treinados de acordo com seu próprio horário; este conjunto mantém apenas o círculo.}
translate B WoodpeckerCircleGiveHelp {Eles abandonam este conjunto para sempre e um novo conjunto pode atraí-los novamente. Suas estatísticas sobre eles permanecem.}
translate B WoodpeckerCircleOpenNow {Este ciclo termina o círculo e continua com os exercícios abertos %d. Cada ciclo posterior mantém essa ordem: primeiro o círculo, depois os outros.}
translate B WoodpeckerCircleOpenNext {Do ciclo %d todo ciclo tem todos os exercícios %d: primeiro o círculo, depois os abertos.}
translate B WoodpeckerCircleNewName {Nome do novo conjunto}
translate B WoodpeckerCircleStart {Comece o círculo}
translate B WoodpeckerCircleState {Este conjunto treina um círculo interno: os primeiros %d exercícios. Os outros %d estão bloqueados. O que deveria acontecer com eles?}
translate B WoodpeckerCircleOpenHere {Abra-os neste conjunto, após o círculo}
translate B WoodpeckerCircleOpenMove {Mova-os para um novo conjunto}
translate B WoodpeckerCircleOpenGive {Devolva-os aos quebra-cabeças incluídos}
translate B WoodpeckerCircleOpen {Abrir}
translate B WoodpeckerCircleGiveAsk {Devolva os exercícios %d aos quebra-cabeças incluídos? Eles saem deste conjunto para sempre (suas estatísticas permanecem), e um novo conjunto pode atraí-los novamente.}
translate B WoodpeckerCirclePart {%s, parte 2}
translate B WoodpeckerCircleNote {Círculo interno: você treina os primeiros exercícios %d; %d mais estão bloqueados (círculo interno... para abri-los).}
translate B WoodpeckerCircleNone {Este ciclo tem poucos exercícios para um círculo interno.}
translate B WoodpeckerCircleMoved {%d exercícios movidos para o novo conjunto "%s".}
translate B WoodpeckerDanger {Zona de perigo}
translate B WoodpeckerReset {Redefinir estatísticas...}
translate B WoodpeckerResetTitle {Redefinir estatísticas}
translate B WoodpeckerResetAsk {Iniciar "%s" novamente a partir do ciclo 1, como se fosse novo?

Suas estatísticas até o momento (%d exercícios reproduzidos) são arquivadas na pasta do conjunto, não excluídas: "Restaurar estatísticas" as traz de volta. Os exercícios e seus ! e !! fiquem como estão. Um círculo interno é removido, então o ciclo é todo o conjunto novamente.}
translate B WoodpeckerResetDo {Reiniciar}
translate B WoodpeckerRestore {Restaurar estatísticas de %s...}
translate B WoodpeckerRestoreAsk {Trazer de volta as estatísticas deixadas de lado em %s?}
translate B WoodpeckerRestoreSwap {Os atuais (%d exercícios executados) são colocados de lado em seus lugares, para que você possa voltar.}
translate B WoodpeckerCreate {Criar}
translate B WoodpeckerBadNumber {Número inválido: %s}
translate B WoodpeckerNoDifficulty {Escolha pelo menos uma dificuldade e vários exercícios.}
translate B WoodpeckerDownloading {Baixando quebra-cabeças de Lichess...}
translate B WoodpeckerBuilding {Construindo o banco de dados do conjunto...}
translate B WoodpeckerCreateFailed {Não foi possível criar o conjunto:
%s}
translate B WoodpeckerCreated {Conjunto criado: %d exercícios.}
translate B WoodpeckerFewer {Lichess deu %d dos %d quebra-cabeças solicitados.}
translate B WoodpeckerNoFile {Não consigo ler %s}
translate B WoodpeckerSkipped {%d jogos foram pulados (sem posição de preparação ou sem movimentos).}
translate B WoodpeckerMarksIncluded {A chave se move! e !! já estão marcados, então você pode começar. Você ainda pode avaliar o conjunto com seu próprio motor em seu menu.}
translate B WoodpeckerEvalRecommended {Avaliar agora com a revisão? Fortemente recomendado: marca os movimentos principais! e !!, que ganham pontos de bônus. Demora cerca de um segundo por exercício e também pode ser feito mais tarde.}
translate B WoodpeckerLevel_easiest {Mais fácil}
translate B WoodpeckerLevel_easier {Mais fácil}
translate B WoodpeckerLevel_normal {Normal}
translate B WoodpeckerLevel_harder {Mais difícil}
translate B WoodpeckerLevel_hardest {Mais difícil}
translate B WoodpeckerEvalBusy {Uma avaliação já está em execução.}
translate B WoodpeckerSomeAnnotated {As anotações já estão presentes em %d dos exercícios %d. Completar os outros com a revisão ou substituir tudo pela revisão?}
translate B WoodpeckerComplete {Conclua com a revisão}
translate B WoodpeckerOverwrite {Substituir com a revisão}
translate B WoodpeckerAllAnnotated {Todos os exercícios %d já estão anotados, portanto a revisão é opcional. Substituir as notas do autor pelas da crítica?}
translate B WoodpeckerKeep {Mantenha as anotações}
translate B WoodpeckerEvaluating {Avaliando o conjunto...}
translate B WoodpeckerEvalPhase_deep {Revisão: buscando as soluções}
translate B WoodpeckerEvalPhase_shallow {Revisão: quais movimentos são óbvios}
translate B WoodpeckerEvalPhase_write {Escrevendo as marcas}
translate B WoodpeckerEvalDone {Avaliação realizada: exercícios %d; %d movimentos marcados! e %d marcado !!, de %d movimentos para encontrar.}
translate B WoodpeckerNoEngine {Nenhum motor UCI está configurado (Ferramentas > Motores).}
translate B WoodpeckerEvalAsk {Avalie exercícios %d com este motor:}
translate B WoodpeckerOtherMode {Outro treino ou jogo é usar o tabuleiro.}
translate B WoodpeckerDatabaseBusy {O banco de dados do conjunto não pode ser lido enquanto outro jogo ou treino estiver utilizando o tabuleiro. Termine e tente novamente.}
translate B WoodpeckerDatabaseUnsaved {O banco de dados do conjunto possui alterações não salvas. Salve ou descarte-os antes de continuar.}
translate B WoodpeckerNoSlot {Nenhum slot de banco de dados livre para a sessão: feche um banco de dados e tente novamente.
(%s)}
translate B WoodpeckerRestAsk {Os dias de descanso terminam em %s. Iniciar ciclo %d mesmo assim?}
translate B WoodpeckerUnratedShort {Os exercícios %d não são avaliados: ali apenas a linha conta.}
translate B WoodpeckerRes1 {resolvido}
translate B WoodpeckerRes2 {fracassado}
translate B WoodpeckerPaceHead {Média}
translate B WoodpeckerPacePer {por exercício}
translate B WoodpeckerPaceTarget {alvo %s s}
translate B WoodpeckerCardStreak {Onda}
translate B WoodpeckerCardPoints {Pontos}
translate B WoodpeckerCardDeadline {Prazo final}
translate B WoodpeckerStreakSub {limpar em uma fileira}
translate B WoodpeckerPointsSub {do possível}
translate B WoodpeckerDaysLeft {dias restantes}
translate B WoodpeckerExercise {Exercício %d de %d}
translate B WoodpeckerWhiteToMove {Branco para mover}
translate B WoodpeckerBlackToMove {Preto para mover}
translate B WoodpeckerYourMove {Sua jogada.}
translate B WoodpeckerSolved {Resolvido!}
translate B WoodpeckerFailed {Fracassado.}
translate B WoodpeckerPoints {+%s / %s}
translate B WoodpeckerNoMarks {(não avaliado: não ! / !! bônus ainda)}
translate B WoodpeckerQuotaDone {Meta de hoje alcançada! Continue ou encerre a sessão.}
translate B WoodpeckerSolutionShown {Percorra a solução no quadro ou no cartão e pressione Enter.}
translate B WoodpeckerPaused {Pausado.}
translate B WoodpeckerAutoPaused {Pausa: nenhum movimento por dois minutos. O tempo afastado não conta.}
translate B WoodpeckerSessionOver {Sessão encerrada}
translate B WoodpeckerCycleComplete {Ciclo %d concluído!}
translate B WoodpeckerSumDate {Data}
translate B WoodpeckerSumDuration {Duração}
translate B WoodpeckerSumExercises {Exercícios concluídos}
translate B WoodpeckerSumPoints {%s de %s pontos}
translate B WoodpeckerSumAvg {Média por exercício}
translate B WoodpeckerSumQuota {A meta de hoje}
translate B WoodpeckerSumCompare {Em relação ao ciclo anterior: %d mais rápido, %d mais lento, %d erros corrigidos, %d novos erros.}
translate B WoodpeckerSumReview {Para revisar: exercícios %s}
translate B WoodpeckerCyclesTitle {Ciclos}
translate B WoodpeckerSessionsTitle {Sessões}
translate B WoodpeckerStatsNote {Os pontos utilizam as notas de avaliação %d. As sessões anteriores são reavaliadas com as mesmas notas, de modo que os ciclos são comparados de forma justa.}
translate B WoodpeckerNoData {Ainda não há ciclo}
translate B WoodpeckerChartLegend {barras: tempo de resolução tracejado: meta (ciclo anterior reduzido pela metade)}
translate B WoodpeckerTagline {Resolva o mesmo conjunto repetidamente, cada vez mais rápido.}
translate B WoodpeckerExit {Sair da sessão}
translate B WoodpeckerMore {Mais exercícios}
translate B WoodpeckerToday {Hoje}
translate B WoodpeckerCycleShort {Ciclo %d}
translate B WoodpeckerDaysPlanned {%d dias planejados}
translate B WoodpeckerExercisesShort {exercícios}
translate B WoodpeckerDeadline {prazo %s}
translate B WoodpeckerHidden {A solução aparecerá aqui.}
translate B WoodpeckerSumCycle {Ciclo}
translate B WoodpeckerTokenSave {Salve e verifique}
translate B WoodpeckerTokenCreate {Crie um token (quebra-cabeça de escopo: leia)}
translate B WoodpeckerTokenOk {✓ O token funciona: %s.}
translate B WoodpeckerTokenRating {Classificação do quebra-cabeça %s.}
translate B WoodpeckerTokenNoScope {Este token não possui o escopo puzzle:read: crie um com o link acima.}
translate B WoodpeckerTokenInvalid {Lichess não conhece este token.}
translate B WoodpeckerTokenUnchecked {O token não pôde ser verificado (sem conexão?). Ele será usado como está.}
translate B WoodpeckerTokenChecking {Verificando o token...}
translate B WoodpeckerTokenMissing {Nenhum token? Também funciona, com a classificação do quebra-cabeça inserida acima (perfil Lichess, Quebra-cabeças). O download é mais lento e podem surgir quebra-cabeças que você já resolveu em Lichess; com um token é mais rápido.}
translate B WoodpeckerPreset_automatic {Automático (mais fácil)}
translate B WoodpeckerPreset_standard {Padrão (recomendado)}
translate B WoodpeckerPreset_challenge {Desafiante}
translate B WoodpeckerPreset_tough {Difícil (principalmente acima do seu nível)}
translate B WoodpeckerPreset_custom {Personalizado...}
translate B WoodpeckerPresetHelp_automatic {Táticas principalmente simples, para vê-las de uma vez: o primeiro objetivo do livro.}
translate B WoodpeckerPresetHelp_standard {Um quarto mais fácil, a maioria em torno do seu nível, um pouco mais difícil - a proporção das seções Fácil e Intermediária do livro.}
translate B WoodpeckerPresetHelp_challenge {Perto e acima do seu nível, para jogadores fortes (como a seção Avançado do livro).}
translate B WoodpeckerPresetHelp_tough {Principalmente bem acima do seu nível, para jogadores fortes que querem se expandir.}
translate B WoodpeckerPresetHelp_custom {Escolha você mesmo a participação de cada nível Lichess.}
translate B WoodpeckerPresetRating {Os níveis são relativos à sua classificação do quebra-cabeça Lichess (%s).}
translate B WoodpeckerPresetNoRating {Os níveis são relativos à sua classificação do quebra-cabeça Lichess.}
translate B WoodpeckerRatingAsk {Sua classificação do quebra-cabeça Lichess}
translate B WoodpeckerBadRating {Insira sua classificação de quebra-cabeça Lichess (400-3200): ela está em seu perfil Lichess, em Quebra-cabeças.}
translate B WoodpeckerPresetStated {Os níveis são relativos à classificação que você inseriu (%s).}
translate B WoodpeckerDataDir {Pasta de dados do Método Pica-Pau (vazia: do próprio Scid)}
translate B WoodpeckerNoDataDir {A pasta de dados do Pica-Pau não foi encontrada:\n%s\n\nA unidade está conectada? A pasta é definida em Opções > Recursos.}
translate B WoodpeckerDataDirMove {%d Os conjuntos do Pica-Pau estão na pasta de dados anterior:\n%s\n\nMova-os para a nova?\n%s\n\nNão: a nova pasta começa vazia e os conjuntos permanecem onde estão.}
translate B WoodpeckerDataDirHasSets {A nova pasta de dados já contém conjuntos %d (sincronizados de outro computador?):\n%s\n\nScid os usa. Os conjuntos da pasta anterior ficam em:\n%s}

# Board screenshot
menuText B ToolsScreenshot "Guardar tabuleiro como imagem" 0 \
  {Salve a posição atual do tabuleiro como uma imagem PNG}
translate B ScreenshotTitle {Captura de tela do tabuleiro}
translate B ScreenshotFileType {Imagens PNG}
translate B ScreenshotOverwrite {Já existe um arquivo com esse nome. Substituir?}
translate B ScreenshotError {A captura de tela não pôde ser salva.}
translate B ScreenshotSaved {Captura de tela do tabuleiro salva:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText B ToolsPublishLichessStudy "Publicar o jogo atual para Lichess Estudar..." 0 \
  {Publique o jogo atual como um novo capítulo de um de seus estudos Lichess}
translate B LichessStudyTitle {Publicar no estudo Lichess}
translate B LichessStudyToPublish {Para publicar: %s (um capítulo por jogo)}
translate B LichessStudyToken {Token Lichess:}
translate B LichessStudyCreateToken {Crie um token (escopos study:read e study:write)}
translate B LichessStudySearch {Estudo de pesquisa:}
translate B LichessStudyChapterSettings {Configurações do capítulo}
translate B LichessStudyOrientation {Orientação:}
translate B LichessStudyOrientationAuto {Automático}
translate B LichessStudyAnalysisMode {Modo de análise:}
translate B LichessStudyModeNormal {Análise normal}
translate B LichessStudyModeConceal {Ocultar próximos movimentos}
translate B LichessStudyModePractice {Pratique com computador}
translate B LichessStudyModeGamebook {Lição interativa}
translate B LichessStudyCreateNew {Ou crie um novo estudo}
translate B LichessStudyName {Nome:}
translate B LichessStudyVisibility {Visibilidade:}
translate B LichessStudyVisPrivate {Privado}
translate B LichessStudyVisUnlisted {Não listado}
translate B LichessStudyVisPublic {Público}
translate B LichessStudyCreateAndPublish {Criar e publicar}
translate B LichessStudyAddByLink {Estudo para o qual você contribui (link):}
translate B LichessStudyUnnamed {Estude %s}
translate B LichessStudyAddButton {Adicionar}
translate B LichessStudyReload {Recarregar lista}
translate B LichessStudyPublishButton {Publicar}
translate B LichessStudyPublishGames {Publicar no estudo Lichess (%s)...}
translate B LichessStudyAddedByLink {adicionado por link}

translate B LichessStudyNeedToken {Cole seu token Lichess e pressione "Salvar".}
translate B LichessStudyLoading {Carregando seus estudos...}
translate B LichessStudyAccountStatus {Conta %s: %s estudos. Escolha um e pressione “Publicar”.}
translate B LichessStudyTokenInvalid {O token contém caracteres inválidos: copie-o novamente de Lichess.}
translate B LichessStudySaveTokenFirst {Salve seu token Lichess primeiro.}
translate B LichessStudyChecking {Verificando estudo %s...}
translate B LichessStudyPickStudy {Escolha primeiro um estudo da lista.}
translate B LichessStudyAddLinkPrompt {Cole o link de um estudo, por ex. https://lichess.org/study/AbCd1234}
translate B LichessStudyNameLength {O nome do estudo deve ter de 2 a 100 caracteres.}
translate B LichessStudyCreating {Criando estudo "%s"...}
translate B LichessStudyCreateFailed {Não foi possível criar o estudo "%s": %s\n\nNada foi publicado.}
translate B LichessStudyDbClosed {O banco de dados não está mais aberto.}
translate B LichessStudyTooManyGames {Você selecionou %s jogos, mas um estudo Lichess contém no máximo %s capítulos.}
translate B LichessStudyNoGame {Não há jogo no tabuleiro.\n\nPara publicar jogos de um banco de dados, selecione-os na Lista de Jogos e use o menu do botão direito.}
translate B LichessStudyNoUsername {Não é possível ler o nome de usuário da resposta Lichess.}
translate B LichessStudyCurlNotFound {curl não encontrado: é necessário falar com Lichess.}
translate B LichessStudyGameNotFound {Jogo %s não encontrado no banco de dados.}
translate B LichessStudyCannotRead {Não é possível ler o jogo %s: %s}

translate B LichessStudyFull {o estudo está completo: um estudo Lichess contém no máximo %s capítulos.}
translate B LichessStudyNoAnswer {Nenhuma resposta de Lichess: verifique sua conexão com a internet.}
translate B LichessStudy401 {Token inválido ou expirado (401).}
translate B LichessStudy403 {Permissão negada (403): o token não possui os escopos study:read/study:write ou você não pode gravar neste estudo.}
translate B LichessStudy404 {Estudo não encontrado (404), ou é privado e você não é membro.}
translate B LichessStudy429 {Muitas solicitações para Lichess (429): espere um minuto e tente novamente.}
translate B LichessStudyHttpError {Lichess (HTTP %s): %s}
translate B LichessStudyUnexpected {Resposta inesperada de Lichess (HTTP %s). %s}
translate B LichessStudyNetworkError {Erro de rede: %s}

translate B LichessStudyOvfFree {"%s" tem apenas %s capítulos gratuitos de %s (o limite Lichess), mas você deseja publicar jogos %s.}
translate B LichessStudyOvfFull {"%s" está cheio: um estudo Lichess contém no máximo %s capítulos.}
translate B LichessStudyOvfQuestion {%s\n\nO que você quer fazer?}
translate B LichessStudyOvfFirst {Publique apenas os primeiros %s jogos aqui (%s não serão publicados)}
translate B LichessStudyOvfSplit {Publique os primeiros jogos %s aqui e os outros %s em um novo estudo}
translate B LichessStudyOvfAllNew {Publique todos os jogos %s em um novo estudo}
translate B LichessStudyOvfName {Novo nome do estudo:}

translate B LichessStudyCancelled {Publicação cancelada: nada foi publicado.}
translate B LichessStudyCheckingFree {Verificando capítulos gratuitos em "%s"...}
translate B LichessStudyPublishing {Publicando jogo(s) %s em "%s"...}
translate B LichessStudyGamesNotPublished {Jogos não publicados porque o estudo está completo: %s.}
translate B LichessStudyEmptyNew {O novo estudo "%s" foi criado, mas não contém nenhum dos jogos (%s).}
translate B LichessStudyNothingPublished {Nada foi publicado.%s}
translate B LichessStudyReport {Criado %s de %s capítulos (%s).%s\n\nAbrir o estudo no seu navegador?}
translate B LichessStudyReportItem {%s em "%s"}
translate B LichessStudyNoChapters {Nenhum capítulo foi criado.%s}
translate B LichessStudyReports {Lichess relatórios: %s}

translate B About {Sobre}
translate B AboutConfigDir {Diretório de configuração: %s}
translate B Back {Voltar}
translate B Apply {Aplicar}
translate B Browse {Navegar} 
translate B Cancel {Cancelar}
translate B Continue {Continuar}
translate B Clear {Limpar}
translate B Close {Fechar}
translate B Contents {Conteúdo} 
translate B Defaults {Defaults}
translate B InvertSearch {Inverter pesquisa}
translate B Delete {Apagar}
translate B Graph {Gráfico}
translate B Help {Ajuda}
translate B Hide {Ocultar}
translate B Import {Importar}
translate B Index {Índice}
translate B LoadGame {Carrega jogo}
translate B PgnOpenInViewer {Abrir no visualizador PGN}
translate B MergeGame {Fazer fusão do jogo}
translate B MergeVariation {Mesclar Variação}
translate B MergeVariationIn {Mesclar variação em}
translate B MergeGames {Fusão dos jogos}
translate B MergeIncludeVars {Incluir variações e comentários}
translate B MergeUpToMove {Até mover:}
translate B MergeUnsavedGame {o jogo aberto, ainda não salvo}
translate B MergeChooseGame {Escolha o jogo ao qual deseja se fundir na lista.}
translate B MergeNothingNew {Este jogo já tem todos esses movimentos.}
translate B Preview {Visualização}
translate B Revert {Reverter}
translate B Rename {Renomear}
translate B Save {Salvar}
translate B Presets {Predefinições}
translate B SavePreset {Salvar predefinição de pesquisa}
translate B PresetName {Nome predefinido:}
translate B Search {Pesquisar}
translate B Stop {Parar}
translate B Store {Guardar}
translate B Update {Atualizar}
translate B ChangeOrient {Muda orientação da janela}
translate B ShowIcons {Mostrar cones} 
translate B None {Nenhum}
translate B First {Primeiro}
translate B Current {Atual}
translate B Last {Último}

# General messages:
translate B game {jogo}
translate B games {jogos}
translate B move {movimento}
translate B moves {movimentos}
translate B all {tudo}
translate B Yes {Sim}
translate B No {Não}
translate B AreYouSure {Tem certeza?}
translate B Both {Ambos}
translate B King {Rei}
translate B Queen {Dama}
translate B Rook {Torre}
translate B Bishop {Bispo}
translate B Knight {Cavalo}
translate B Pawn {Peão}
translate B White {Brancas}
translate B Black {Pretas}
translate B Player {Jogador}
translate B Rating {Rating}
translate B RatingDiff {Diferença de Rating (Brancas - Pretas)}
translate B AverageRating {Rating Médio} 
translate B Event {Evento}
translate B Site {Lugar}
translate B Country {País}
translate B IgnoreColors {Ignorar cores}
translate B Date {Data}
translate B EventDate {Evento data}
translate B Decade {Década} 
translate B Year {Ano}
translate B Month {Mês}
translate B Months {Janeiro Fevereiro Março Abril Maio Junho Julho Agosto Setembro Outubro Novembro Dezembro}
translate B Days {Dom Seg Ter Qua Qui Sex Sáb}
translate B YearToToday {Anos até hoje}
translate B YearToTodayTooltip {Define a data para 1 ano atrás}
translate B Result {Resultado}
translate B Round {Rodada}
translate B Length {Tamanho}
translate B ECOCode {ECO}
translate B ECO {ECO}
translate B Deleted {Apagado}
translate B SearchResults {Resultados da Pesquisa}
translate B OpeningTheDatabase {Abrindo a Base de Dados}
translate B Database {Base de dados}
translate B MenuDatabaseSlot {Base %d: %s}
translate B MenuImportIntoSlot {em %d: %s}
translate B Filter {Filtro}
translate B noGames {nenhum jogo}
translate B allGames {todos os jogos}
translate B empty {vazio}
translate B clipbase {base de trabalho}
translate B score {Pontuação}
translate B StartPos {Posição Inicial}
translate B Total {Total}
translate B readonly {apenas leitura}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate B DbDlBusy {Uma coleção de jogos já está sendo importada. Por favor, espere que termine.}
translate B DbDlTarget {Coloque os jogos em:}
translate B DbDlNewBase {Um novo banco de dados}
translate B DbDlNoDuplicates {Os jogos que um banco de dados aberto já possui (mesmos jogadores, data, resultado e jogadas) são ignorados, portanto, importar novamente posteriormente adiciona apenas os novos jogos.}
translate B DbDlNewBaseTitle {Nomeie o novo banco de dados}
translate B DbDlBaseOpen {O banco de dados %s está aberto. Feche-o ou escolha outro nome.}
translate B DbDlConfirm {Os arquivos %d, %s ao todo, serão baixados e descompactados. Descompactados, os jogos precisam de muito mais espaço livre em disco enquanto são importados. Continuar?}
translate B DbDlDownloading {Baixando %s: %s de %s}
translate B DbDlDownloadingNoSize {Baixando %s: %s}
translate B DbDlUnpacking {Descompactando %s...}
translate B DbDlFailed {%s não pôde ser baixado:
%s}
translate B DbDlUnreachable {Não foi possível acessar o servidor ou ele não possui mais o arquivo.}
translate B DbDlIncomplete {O download foi interrompido antes que todo o arquivo chegasse.}
translate B DbDlNoDownloader {O download precisa de curl, ou do pacote Tcl tls.}
translate B DbDlNo7z {Para descompactar um arquivo .7z é necessário 7-Zip (7zz, 7z ou 7za) ou bsdtar. Instale um deles ou descompacte o arquivo você mesmo e escolha o arquivo .pgn ou .si5 dentro dele.}
translate B DbDlUnpackFailed {%s não pôde ser descompactado:
%s}
translate B DbDlNoGames {Nenhum arquivo PGN ou banco de dados Scid foi encontrado em %s.}
translate B DbDlNeedPgn {Este arquivo é um banco de dados Scid, que só pode se tornar um novo banco de dados. Para adicionar jogos a um banco de dados aberto, baixe um dos arquivos PGN.}
translate B DbDlExists {%s já existe. Escolha outro nome para o novo banco de dados.}
translate B DbDlLumbraBrowser {O Gigabase da Lumbra só pode ser baixado de sua página web, que agora será aberta em seu navegador.}
translate B DbDlLumbraNew {Para um novo banco de dados, baixe "Lumbra's Gigabase OTB, si5 - Scid 5.0" (ou "Online") ou um dos arquivos PGN.}
translate B DbDlLumbraUpdate {Para atualizar o banco de dados, baixe um arquivo PGN como "OTB parcial %d". Os jogos que o banco de dados já possui são ignorados.}
translate B DbDlLumbraThenChoose {Quando o download terminar, você escolherá o arquivo baixado.}
translate B DbDlLumbraWaiting {Clique em OK quando o download terminar e escolha o arquivo baixado.}
translate B DbDlLumbraFiles {Arquivos Gigabase de Lumbra}
translate B DbDlChooseFile {Escolha o arquivo Gigabase do Lumbra baixado}
translate B DbImportTwicLatest {Importar TWIC (mais recente)}
translate B DbImportTwicCurrentYear {Importar TWIC (ano atual)}
translate B DbImportTwicAll {Importar TWIC (todas as edições)}
translate B DbDlTwicChecking {Verificando a última edição do TWIC...}
translate B DbDlTwicProgress {Baixando TWIC #%d (%d de %d)...}
translate B DbDlTwicUnpacking {Descompactando e mesclando TWIC #%d (%d de %d)...}
translate B DbDlTwicMissing {%d de %d problemas do TWIC não puderam ser baixados:
%s

Importar os problemas que foram baixados?}

# Import games (skip duplicates):
translate B ImportInto {Importar para:}
translate B ImportStripComments {Retirar comentários de jogos importados}
translate B Clipbase {Base de clipe}
translate B NoWritableDatabases {Não há bancos de dados graváveis ​​abertos. Abra ou crie um banco de dados primeiro.}
translate B Imported {Importado}
translate B Updated {Atualizado}
translate B Into {em}
translate B Skipped {Ignorado}
translate B DuplicateGame {jogo duplicado}
translate B DuplicateGames {jogos duplicados}
translate B PgnErrorsWarnings {Erros/avisos de PGN:}
translate B NoPgnErrorsWarnings {sem erros ou avisos de PGN.}
translate B NoPgnGameFound {O texto a ser colado não contém nenhum jogo PGN.}
translate B AddGamesConfirm {Adicionar jogos %1$d ao banco de dados "%2$s"?}
translate B NoGameSelected {Nenhum jogo está selecionado na lista}
translate B GameCopied {Jogo copiado para a área de transferência}
translate B GamesCopied {%d jogos copiados para a área de transferência}
translate B GamePasted {Jogo colado da área de transferência}
translate B GamesPasted {%d jogos colados da área de transferência}

# Standard error messages:
translate B ErrNotOpen {Esta base não está aberta.} 
translate B ErrReadOnly {Esta base serve apenas para leitura; não pode ser alterada.} 
translate B ErrSearchInterrupted {Pesquisa interrompida; os resultados estão incompletos.} 
translate B ErrNoClockComments {Nenhum comentário de relógio [%clk] foi encontrado neste jogo. Adicione horários de relógio através da janela de comentários (Ctrl+E) para usar este recurso.}
translate B WebInterfaceMissing {A interface web (scid-web) não faz parte desta instalação. Ele vem com os pacotes de lançamento posteriores à versão 5.1.4.88.}
translate B WebInterfaceFailed {A interface da web não pôde ser iniciada:}
translate B WebInterfaceOpenBases {Os bancos de dados abertos no scidCommunity são somente leitura na interface da web. Para salvar jogos do navegador, feche o banco de dados aqui primeiro.\n\nUm banco de dados aberto no navegador não pode ser aberto aqui até que a interface da web pare.}
translate B WebInterfaceOpenBasesWin {Os bancos de dados abertos no scidCommunity não podem ser abertos na interface web. Para usar um no navegador, feche-o aqui primeiro.\n\nUm banco de dados aberto no navegador não pode ser aberto aqui até que a interface da web pare.}
translate B ErrFileInUse {Erro: o arquivo já está em uso. Feche qualquer outro aplicativo que use este banco de dados.}

# Drag and drop
translate B DndCannotOpenUri {Não é possível abrir o URI}
translate B DndInvalidUri {URI inválido}
translate B DndUriRejected {URI rejeitado}
translate B DndUriRejectedDetail {Bancos de dados Scid (.si5, .si4, .si3) ou arquivos PGN/EPD.}
translate B DndEmptyUriList {Nenhum arquivo encontrado na lista de URIs eliminados}
translate B DndOwnerDidntRespond {Falha ao descartar: o proprietário da seleção não respondeu}




# Game information:
translate B twin {duplicado}
translate B deleted {apagado}
translate B comment {comentário}
translate B hidden {oculto}
translate B LastMove {último movimento}
translate B NextMove {Próximo movimento}
translate B GameStart {Início do jogo}
translate B LineStart {Início da linha}
translate B GameEnd {Fim do jogo}
translate B LineEnd {Fim da linha}

# Player information:
translate B PInfoAll {Resultados para <b>todos</b> os jogos}
translate B PInfoFilter {Resultados para os jogos <b>filtrados</b>}
translate B PInfoAgainst {Resultados contra}
translate B PInfoMostWhite {Aberturas mais comuns com as Brancas}
translate B PInfoMostBlack {Aberturas mais comuns com as Pretas}
translate B PInfoRating {Histórico de Rating}
translate B PInfoBio {Biografia}
translate B PInfoEditInfo {Editar informações}
translate B PInfoEloFile {Arquivo}

# Tablebase information:
translate B Draw {Empate}
translate B with {com}
translate B only {apenas}
translate B lose {derrota}
translate B loses {derrotas}

# Tip of the day:
translate B Tip {Dica}
translate B TipAtStartup {Dica ao iniciar}
translate B TipConvertPGN {Você pode obter melhor desempenho convertendo seus arquivos PGN}

# Tree window menus:
menuText B TreeFile "Arquivo" 0
menuText B TreeFileFillWithBase "Carregar Cache com base" 0 {Carrega todos os jogos da base corrente no Cache}
menuText B TreeFileFillWithGame "Carregar Cache com jogo" 0 {Carrega o jogo corrente da base corrente no Cache}
menuText B TreeFileSetCacheSize "Tamanho do Cache" 0 {Define o tamanho do cache}
menuText B TreeFileCacheInfo "Informação do Cache" 0 {Informações sobre a utilização do cache}
menuText B TreeFileSave "Salvar arquivo de cache" 0 \
  {Salvar o arquivo de cache da árvore (.stc)}
menuText B TreeFileFill "Criar arquivo de cache" 0 \
  {Enche o arquivo de cache com as posições comuns na abertura}
menuText B TreeFileBest "Lista dos melhores jogos" 0 \
  {Mostra a lista dos melhores jogos da árvore}
menuText B TreeFileGraph "Janela de Gráfico" 0 \
  {Mostra o gráfico para este galho da árvore}
menuText B TreeFileCopy "Copiar texto da árvore para a área de transferência" \
  1 {Copiar texto da árvore para a área de transferência}
menuText B TreeFileClose "Fechar janela de árvore" 0 {Fechar janela de rvore}
menuText B TreeMask "Máscara" 0
menuText B TreeMaskNew "Nova" 0 {Nova máscara}
menuText B TreeMaskOpen "Abrir" 0 {Abrir máscara}
menuText B TreeMaskOpenRecent "Abrir recente" 0 {Abre máscara recente}
menuText B TreeMaskSave "Salvar" 0 {Salva máscara}
menuText B TreeMaskClose "Fechar" 0 {Fecha máscara}
menuText B TreeMaskFillWithGame "Preencher com jogo" 0 {Preenche máscara com jogo}
menuText B TreeMaskFillWithBase "Preencher com base" 0 {Preenche a máscara com todos os jogos da base}
menuText B TreeMaskInfo "Info" 0 {Mostrar estatísticas para a máscara corrente}
menuText B TreeMaskDisplay "Mostrar mapa da máscara" 0 {Mostra os dados da máscara em forma de árvore}
menuText B TreeMaskSearch "Pesquisar" 0 {Pesquisa na máscara corrente}
menuText B TreeSort "Ordenar" 0
menuText B TreeSortAlpha "Alfabética" 0
menuText B TreeSortECO "ECO" 0
menuText B TreeSortFreq "Frequência" 0
menuText B TreeSortScore "Pontuação" 0
menuText B TreeOpt "Opções" 0
menuText B TreeOptSlowmode "Modo Lento" 0 {Modo lento para atualizações (mais acurado)}
menuText B TreeOptFastmode "Modo Rápido" 0 {Modo rápido para atualizações (sem transsposições de movimentos)}
menuText B TreeOptFastAndSlowmode "Modo rápido e lento" 0 {Modo rápido e lento para atualizações}
menuText B TreeOptStartStop "Atualização automática" 0 {Liga/Desliga a atualização automática da janela de árvore}
menuText B TreeOptLock "Travar" 0 {Trava/Destrava a árvore para o banco corrente}
menuText B TreeOptAutoLoadMask "Carregar automaticamente a última máscara" 0 \
  {Abra automaticamente a máscara usada mais recentemente quando uma janela em árvore for aberta}
menuText B TreeOptTraining "Treinamento" 0 \
  {Liga/Desliga o modo treinamento na árvore}
menuText B TreeOptDepth "Mover profundidade" 0 {Número de meias jogadas a serem exibidas na árvore (1-4)}
menuText B TreeOptAutosave "Salvar automaticamente arquivo de cache" 0 \
  {Salvar automaticamente o arquivo de cache quando fechar a janela de árvore}
menuText B TreeHelp "Ajuda" 0
menuText B TreeHelpTree "Ajuda para árvore" 0
menuText B TreeHelpIndex "Índice da Ajuda" 0
menuText B TreeFindGames "Encontrar partidas com anotação" 0 {Criar a lista de partidas onde este lance foi jogado com uma anotação}
translate B SaveCache {Salvar Cache}
translate B Training {Treinamento}
translate B PlayFromHere {Jogue daqui}
translate B PlayFromHereHelp {O motor responde quando o limite de tempo ou de profundidade é atingido primeiro. Zero significa que não há limite para esse campo.}
translate B PlayFromHereLimit {Definir limite de tempo e profundidade}
translate B PlayFromHereBusy {Termine a revisão atual ou termine o jogo primeiro.}
translate B TreeTrainingEndOfLine {Fim da linha alcançado.}
translate B TreeTrainingMoveNotInBase {Esta movimentação não está no banco de dados.}
translate B LockTree {Travamento}
translate B TreeDepth {Profundidade da árvore (meio movimento):}
translate B TreeLocked {Travada} 
translate B TreeTimingSearch {procurar}
translate B TreeTimingStats {estatísticas}
translate B TreeBest {Melhor}
translate B TreeBestGames {Melhores jogos da árvore}
translate B TreeFindAnyAnn {qualquer anotação}
translate B TreeFindStalePos {A posição atual não coincide mais com a posição anotada da árvore.\nVolte para ela e tente novamente.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate B TreeTitleRow \
{Mov.                          ECO       Frequência   Score  AvElo Perf avLen AvAno %Empat   %Vitória}
translate B TreeTotal {TOTAL}
translate B TreeWindowTitle {Árvore}
translate B DoYouWantToSaveFirst {Quer salvar primeiro?}
translate B AddToMask {Adicionar  máscara}
translate B RemoveFromMask {Remover da máscara}
translate B AddThisMoveToMask {Adicionar este movimento à màscara}
translate B SearchMask {Pesquisar na máscara}
translate B DisplayMask {Mostrar máscara}
translate B Nag {Código Nag}
translate B Marker {Marcador}
translate B Include {Incluir}
translate B Exclude {Excluir}
translate B MainLine {Linha Principal}
translate B Bookmark {Marcador}
translate B NewLine {Nova Linha}
translate B ToBeVerified {Verificar}
translate B ToTrain {Para treinar}
translate B Dubious {Duvidoso}
translate B ToRemove {Para remover}
translate B NoMarker {Sem marcador}
translate B ColorMarker {Cor}
translate B WhiteMark {Branca}
translate B GreenMark {Verde}
translate B YellowMark {Amarela}
translate B BlueMark {Azul}
translate B RedMark {Vermelha}
translate B CommentMove {Comentar movimento}
translate B CommentPosition {Comentar posição}
translate B AddMoveToMaskFirst {Adicionar movimento à máscara primeiro}
translate B OpenAMaskFileFirst {Abrir uma máscara primeiro}
translate B Positions {Posições}
translate B Moves {Movimentos}

# Finder window:
menuText B FinderFile "Arquivo" 0
menuText B FinderFileSubdirs "Buscar nos subdiretorios" 0
menuText B FinderFileClose "Fecha buscador de arquivos" 0
menuText B FinderSort "Ordenar" 0
menuText B FinderSortType "Tipo" 0
menuText B FinderSortSize "Tamanho" 0
menuText B FinderSortMod "Modificado" 0
menuText B FinderSortName "Nome" 0
menuText B FinderSortPath "Caminho" 0
menuText B FinderTypes "Tipos" 0
menuText B FinderTypesScid "Bases Scid" 0
menuText B FinderTypesOld "Bases Scid antigas" 0
menuText B FinderTypesPGN "Arquivos PGN" 0
menuText B FinderTypesEPD "Arquivos EPD (book)" 0
menuText B FinderTypesRep "Arquivos de Repertório" 0
menuText B FinderHelp "Ajuda" 0
menuText B FinderHelpFinder "Ajuda do Buscador" 0
menuText B FinderHelpIndex "Índice da Ajuda" 0
translate B FileFinder {Buscador de Arquivos}
translate B FinderDir {Diretório}
translate B FinderDirs {Diretórios}
translate B FinderFiles {Arquivos}
translate B FinderUpDir {Acima}
translate B FinderCtxOpen {Abrir}
translate B FinderCtxBackup {Backup}
translate B FinderCtxCopy {Copiar}
translate B FinderCtxMove {Mover}
translate B FinderCtxDelete {Apagar}

# Player finder:
menuText B PListFile "Arquivo" 0
menuText B PListFileUpdate "Atualizar" 0
menuText B PListFileClose "Fecha Buscador de jogador" 0 
menuText B PListSort "Ordenar" 0
menuText B PListSortName "Nome" 0 
menuText B PListSortElo "Elo" 0
menuText B PListSortGames "Jogos" 0
menuText B PListSortOldest "Mais antigo" 0 
menuText B PListSortNewest "Mais novo" 0 

# Tournament finder:
menuText B TmtFile "Arquivo" 0
menuText B TmtFileUpdate "Atualizar" 0
menuText B TmtFileClose "Fecha Buscador de Torneio" 0
menuText B TmtSort "Ordenar" 0
menuText B TmtSortDate "Data" 0
menuText B TmtSortPlayers "Jogadores" 0
menuText B TmtSortGames "Jogos" 0
menuText B TmtSortElo "Elo" 0
menuText B TmtSortSite "Lugar" 0
menuText B TmtSortEvent "Evento" 1
menuText B TmtSortWinner "Vencedor" 0
translate B TmtLimit "Limite de Lista"
translate B TmtMeanElo "Menor Elo"
translate B TmtNone "Nenhum torneio encontrado."

# Graph windows:
menuText B GraphFile "Arquivo" 0
menuText B GraphFileColor "Salvar como Postscript Colorido..." 12
menuText B GraphFileGrey "Salvar como Postscript Cinza..." 23
menuText B GraphFileClose "Fecha janela" 6
menuText B GraphOptions "Opções" 0
menuText B GraphOptionsWhite "Brancas" 0
menuText B GraphOptionsBlack "Pretas" 0
menuText B GraphOptionsBoth "Ambos" 0
menuText B GraphOptionsPInfo "Informação do Jogador" 0
menuText B GraphOptionsEloFile "Elo do arquivo de rating" 0
menuText B GraphOptionsEloDB "Elo da base de dados" 0
translate B GraphFilterTitle "Gráfico de filtro: porcentagem de jogos alcançando posição"
translate B GraphAbsFilterTitle "Gráfico de filtro: frequência dos jogos"
translate B GraphWinPctTitle "Gráfico de filtro: % de ganhos (1-0 e 0-1) na posição atual por ano"
translate B ConfigureFilter {Configurar Eixos X para Ano, Rating e Movimentos}
translate B FilterEstimate "Estimar"
translate B TitleFilterGraph "scidCommunity: Gráfico de Filtro"
translate B WinPct "Vitória %"
translate B GraphLine "Gráfico de linhas"
translate B GraphBar "Gráfico de barras"
translate B GraphPopup "Quadro pop-up"
translate B PgnVarClose {Fechar todas as variantes}
translate B PgnVarOpen {Abrir todas as variantes}
translate B PgnEvaluate {Avaliar}
translate B PgnSaveEval {Salvar avaliação}
translate B PgnOptShort "Cabeçalho curto (3 linhas)"
translate B PgnOptSymbols "Anotações Simbólicas"
translate B PgnOptIndentC "Comentários de recuo"
translate B PgnOptIndentV "Variações de recuo"
translate B PgnOptColumn "Estilo de coluna (um movimento por linha)"
translate B PgnOptSpace "Espaço após mover números"
translate B PgnOptStripMarks "Retire os códigos de quadrados/setas coloridos"
translate B PgnOptBoldMainLine "Use texto em negrito para movimentos de linha principal"
translate B PgnOptCenter "Centro do movimento atual"

# Analysis window:
translate B AddAllVariations {Adicionar todas as Variantes}
translate B AddMove {Adicionar movimento}
translate B RemoveMove {Remover movimento}
translate B Annotate {Anotar}
translate B FinishGame {Encerrar jogo}
translate B StartEngine {Iniciar motor}
translate B LockEngine {Travar motor na posição corrente}
translate B AnalysisCommand {Comando de Análise}
translate B PreviousChoices {Escolhas Anteriores}
translate B AnnotateTime {Define o tempo entre movimentos em segundos}
translate B AnnotateAll {Parar movimentos de ambos os lados}
translate B AnnotateWhite {Apenas para movimentos das Brancas}
translate B AnnotateBlack {Apenas para movimentos das Pretas}
translate B AnnotateBlundersOnlyScoreChange {As análises indicam um erro crasso, com mudança de score de/para: }
translate B LowPriority {Baixa prioridade da CPU} 
translate B ConfigureInformant {Informante}
translate B Informant!? {Movimento interessante}
translate B Informant? {Movimento pobre}
translate B Informant?? {Erro crasso}
translate B Informant?! {Movimento duvidoso}
translate B Informant+= {Brancas têm alguma vantagem}
translate B Informant+/- {Brancas têm vantagem moderada}
translate B Informant+- {Brancas têm vantagem decisiva}
translate B Informant+-- {O jogo é considerado como ganho}
translate B AnalysisAutoCommentTooltip {Gere comentários de IA para todo o jogo}
translate B MoveLabelBest {Melhor}
translate B MoveLabelExcellent {Excelente}
translate B MoveLabelGood {Bom}
translate B MoveLabelInaccuracy {Imprecisão}
translate B MoveLabelMistake {Erro}
translate B MoveLabelBlunder {Erro grave}
translate B MoveLabelBrilliant {Brilhante}
translate B MoveLabelGreat {Muito bom}
translate B MoveLabelMiss {Oportunidade perdida}
translate B MoveLabelForced {Forçada}
translate B MoveLabelBook {Teoria}
translate B GameComment {Comentário do jogo}
translate B GameCommentTooltip {Analisa o jogo em busca de movimentos anotados e gere um resumo de IA}
translate B ReviewGameButton {Análise da partida}
translate B ReviewGameButtonTooltip {Analise cada lance da linha atual e classifique-o}
translate B ReviewMoveButton {Comentário do lance}
translate B ReviewMoveButtonTooltip {Classifique o lance jogado daqui e escreva-o}
translate B ReviewSettings {Configurações da análise}
translate B ReviewSettingsTooltip {Configurar ajustes de análise}
translate B ToolsWhatThreat {Qual é a ameaça?}
translate B ToolsWhatThreatTooltip {Pergunte ao motor o que ameaça o lado a jogar}
translate B WhatThreatRunning {Já há uma análise de ameaças em andamento.}
translate B WhatThreatNoEngine {Nenhum motor está configurado. Escolha um em Ferramentas -> Lista de motores, ou abra antes uma janela de motor.}
translate B WhatThreatNoPosition {Não há posição para olhar.}
translate B WhatThreatNoMove {Não há nenhum lance para comentar aqui. Vá primeiro para um lance da partida.}
translate B WhatThreatFailed {A análise de ameaças não pôde ser executada: %s}
translate B WhatThreatNothingForcing {%s não tem nada forçado aqui: nenhum lance ganha material nem dá xeque.}
translate B ReviewVerifier {Motor de verificação}
translate B ReviewVerifierOff {Desativado (sem verificação)}
translate B ReviewVarLines {Variantes a escrever}
translate B ReviewVarCp {Margem das variantes (cp)}
translate B ReviewReplaceMarks {Substitua marcas e avaliações conflitantes}
translate B ReviewLabelsTab {Etiquetas}
translate B ReviewLabelsIntro {Eles escolhem quais palavras a revisão escreve nos comentários de movimento do jogo (revisão do jogo, anotação em lote e comentário de movimento); [%eval…] é sempre escrito; as marcas do quadro não são alteradas por essas caixas.}
translate B ReviewLabelDescBest {o movimento superior, a primeira escolha do motor}
translate B ReviewLabelDescExcellent {um deslize, menos de 2% de chance de vitória perdida}
translate B ReviewLabelDescGood {um deslize, 2–5% de chance de vitória perdida}
translate B ReviewLabelDescInaccuracy {um erro, 5–10% de chance de vitória perdida}
translate B ReviewLabelDescMistake {um erro, 10–20% de chance de vitória perdida}
translate B ReviewLabelDescBlunder {um erro, 20% ou mais de chance de vitória perdida}
translate B ReviewLabelDescBrilliant {um sacrifício sólido, a jogada principal e ainda não vencendo}
translate B ReviewLabelDescGreat {o único movimento, mantém o jogo ou salva uma posição perdida}
translate B ReviewLabelDescMiss {uma vantagem vencedora jogada fora}
translate B ReviewLabelDescForced {o único movimento legal, nenhum outro movimento jogável}
translate B ReviewLabelDescBook {um movimento de livro, segue o livro de abertura}
translate B ReviewMoveWait {Aguardar a profundidade da análise}
translate B ReviewMovetime {Limite de tempo (ms)}
translate B ReviewCloudAdopted {%s from the cloud}
translate B ReviewCloudEval {Avaliador online}
translate B ReviewEstimatedRating {avaliação de desempenho (desta partida)}
translate B ReviewOpeningMoves {Movimentos de abertura}
translate B ReviewFromPreset {%s (do perfil do motor)}
translate B ReviewProgress {Analisando posição %s de %s}
translate B ReviewWaitForDepth {Aguardando profundidade %s}
translate B ReviewFailed {A análise falhou: %s}
translate B ReviewCoach {Texto do treinador}
translate B ReviewCoachProgress {anotando %s de %s · texto %s de %s}
translate B ReviewCoachStreamWaiting {Aguardando a resposta...}
translate B ReviewWriting {Escrevendo a análise...}
translate B ReviewCoachSettings {Configurações do treinador...}
translate B ReviewTab {Análise}
translate B ReviewCoachTab {Treinador}
translate B CoachRequestCeilingLabel {Limite de tempo total (segundos):}
translate B CoachRequestCeilingHint {Toda a solicitação é interrompida depois de tanto tempo, mesmo enquanto ainda está respondendo. Sem limite permite que um modelo lento termine o tempo que for necessário.}
translate B CoachCeilingNoLimit {Sem limite}
translate B CoachIdleTimeoutLabel {Desistir após nenhuma resposta por (minutos):}
translate B CoachIdleTimeoutHint {Se nenhum dado chegar durante esses minutos, a solicitação será interrompida e repetida (0 a desativa). O limite de tempo total acima ainda pode impedir uma resposta que ainda esteja chegando.}
translate B CoachEffortLabel {Esforço de raciocínio:}
translate B CoachEffortOllamaHint {A configuração de pensamento de Ollama para este modelo.}
translate B CoachEffortOllamaUnreadHint {Os controles de pensamento do modelo não podiam ser lidos; verdadeiro ou falso é enviado como configuração de pensamento de Ollama.}
translate B CoachEffortOpenAIHint {Valores que este ponto final aceita para este modelo. Um valor que ele não aceita pode falhar na solicitação.}
translate B CoachEffortOpenAIUnknownHint {Este endpoint não anuncia seus níveis de raciocínio; estes são nomes comuns, não uma lista garantida.}
translate B CoachEffortPGSHint {Enviado como reasoning_effort. o padrão do modelo não envia nada; ninguém desvia o pensamento de onde o modelo o apoia, e os níveis mais elevados exigem mais reflexão.}
translate B CoachEffortPGSThinkOff {Documentado para este modelo: ele não pensa por padrão; escolha alto ou máximo para ativar o pensamento.}
translate B CoachEffortPGSThinkOn {Documentado para este modelo: ele pensa por padrão; escolha nenhum para uma resposta rápida e direta.}
translate B CoachThinkingLevelLabel {Nível de pensamento:}
translate B CoachThinkingBudgetLabel {Orçamento pensando:}
translate B CoachEffortGeminiLevelHint {Quanto o modelo pode pensar antes de responder.}
translate B CoachEffortGeminiBudgetHint {Tokens que o modelo pode gastar pensando ou 0 para desligar o pensamento onde o modelo permitir.}
translate B CoachEffortDeepSeekHint {O esforço de raciocínio da DeepSeek para esta solicitação.}
translate B CoachModelsLoading {Carregando modelos...}
translate B CoachModelsNeedKey {Insira uma chave de API primeiro para carregar a lista de modelos.}
translate B CoachModelsNeedEndpoint {Insira um endpoint primeiro para carregar a lista de modelos.}
translate B CoachModelsFailed {Não foi possível carregar a lista de modelos de}
translate B CoachPresetLabel {Predefinição:}
translate B CoachPresetSaveAs {Salvar como...}
translate B CoachPresetUpdate {Atualizar}
translate B CoachPresetDelete {Excluir}
translate B CoachPresetName {Nome predefinido:}
translate B CoachPresetSaveTitle {Salvar predefinição}
translate B ReviewCoachNoModel {O texto do treinador está ativo, mas nenhum modelo está configurado. Abra as configurações da análise e escolha a aba Coach para escolher um provedor e um modelo.}
translate B ReviewCoachKept {Análise cancelada: %s de %s notas do treinador foram mantidas.}
translate B ReviewCoachFailed {Prosa do treinador: %s de %s respostas falharam; %s voltou com prosa. A primeira falha foi: %s}
translate B ReviewCoachDiscarded {A análise está completa, mas o texto do treinador foi descartado: outra partida foi aberta enquanto o modelo escrevia.}
translate B ReviewCoachSummaryLabel {Resumo}
translate B ReviewCoachLevelLabel {Nível}
translate B ReviewCoachOpeningLabel {Abertura}
translate B ReviewCoachOpeningPhase {Fase de abertura}
translate B ReviewCoachMiddlegamePhase {Fase do meio-jogo}
translate B ReviewCoachEndgamePhase {Fase final}
translate B ReviewCoachPhase {move %d-%d - precisão W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate B ReviewReportMarker {Revisão do jogo}
translate B ReviewReportSide {%s: %s%% precisão, ACPL %d}
translate B ReviewReportKeyMoments {Momentos-chave: %s}
translate B ReviewReportPhases {Fases: %s}
translate B ReviewReportPhase {%s move %d-%d (%s %.1f / %s %.1f)}
translate B ReviewReportOpening {abertura}
translate B ReviewReportMiddlegame {meio-jogo}
translate B ReviewReportEndgame {fim do jogo}
translate B TimeMs {Tempo (ms)}


# Book window
translate B Book {Livro}
translate B OtherBookMoves {Livro do oponente}
translate B OtherBookMovesTooltip {Movimentos para os quais o oponente tem resposta}
translate B Alphabetical {Alfabético}
translate B BookCount {Livros}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate B ObrBookMove {Mover}
translate B ObrBookGames {Jogos}
translate B ObrBookFrequency {Freqüência}
translate B ObrBookScore {Pontuação}
translate B ObrBookWDB {W/D/B%}
translate B ObrBookElo {Elo}
translate B ObrBookPerf {Desempenho}
translate B ObrBookNoStats {(sem estatísticas)}
translate B ObrBookDetail {%s %d jogos (frequência %.1f%%): +%d =%d -%d (Brancas/Empate/Pretas) pontuação %.1f%% Elo %s Perf %s cor %s sinaliza 0x%02X}
translate B ObrColourRed {vermelho}
translate B ObrColourBlue {azul}
translate B ObrColourGreen {verde}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate B CtgChooseSource {Escolha o livro CTG (.ctg): seus arquivos .cto e .ctb devem estar na mesma pasta}
translate B CtgChooseDest {Escolha onde guardar o livro OBR (.obr)}
translate B CtgConverting {Convertendo}
translate B CtgConvertDone {Livro guardado:}

# Configure Engines dialog:
translate B EngineList {Configurar Motores}
translate B EngineName {Nome}
translate B EngineCmd {Comando}
translate B EngineArgs {Parâmetros}
translate B EngineLimits {Limites}
translate B EngineLimitsHint {Deixe um campo vazio para não limitar.}
translate B EngineLimitsInvalid {A profundidade deve ser 1-500 e o limite de tempo 1-3600000 ms; deixe um campo vazio para não limitar.}
translate B EngineDir {Diretório}
translate B EngineElo {Elo}
translate B EngineTime {Data}
translate B EngineNew {Novo}
translate B EngineEdit {Editar}
translate B EngineRequired {Campos em negrito são obrigatórios; os demais são opcionais}
translate B EngineNameInUse {Já existe um motor chamado %s. Guardar este como %s?}
translate B EngineProtocol {Protocolo de comunicação}
translate B EngineNotation {Notação dos movimentos}
translate B EngineFlipEvaluation {Perspectiva de avaliação invertida}
translate B EngineShowLog {Mostrar registro de comunicação}
translate B EboardGuideReplay {E-board: repetição guiada}
translate B EboardGuideReplayTip {Depois de fazer o movimento, as luzes do tabuleiro passam para o próximo movimento do jogo}
translate B EboardGuidePause {E-board: pausa antes do próximo movimento (segundos)}
translate B EboardGuidePauseTip {Hora de pensar depois de fazer um movimento, antes que o tabuleiro acenda o próximo}
translate B EboardGuidePauseAnnotated {E-board: pare em movimentos anotados}
translate B EboardGuidePauseAnnotatedTip {Quando um movimento tiver um comentário ou marca de anotação (!!, !, !?, ?!, ?, ??), aguarde Avançar antes de iluminar o próximo movimento}
translate B EngineNetworkd {Aceitar conexões remotas}
translate B EngineSelect {Selecione o motor atual}
translate B EngineAddLocal {Adicione um motor local}
translate B EngineAddRemote {Adicionar um motor remoto}
translate B EngineReload {Recarregue o motor atual}
translate B EngineClone {Crie uma cópia do motor atual}
translate B EngineDuplicate {Duplicar}
translate B EngineDelete {Exclua o motor atual}
translate B EngineOpenWindow {Abrir janela do motor}
translate B EngineShortcut {Atalho}
translate B EngineShortcutNone {Nenhum}
translate B EngineShortcutWindow {Janela %s (%s)}
translate B EngineShortcutKeys {Teclas de atalho}
translate B EngineShortcutKeysHelp {Escolha a chave que inicia cada janela do motor. Pressione Alterar... e depois a combinação de teclas desejada. Uma chave já utilizada por outro comando é recusada.}
translate B EngineShortcutChange {Mudar...}
translate B EngineShortcutReset {Redefinir para F2 e F3}
translate B EngineShortcutPress {Pressione a nova combinação de teclas para Janela do motor %s.\nO escape é cancelado.}
translate B EngineShortcutInUse {A chave %s já é usada por outro comando. Escolha outro.}
translate B EngineShortcutUnsafe {Escolha uma tecla de função ou uma combinação de teclas que inclua Ctrl, Alt ou Command.}
translate B EngineShortcutReserved {Essa chave é reservada pelo sistema operacional ou pela edição de texto. Escolha outro.}

# PGN window menus:
menuText B PgnFile "Arquivo" 0
menuText B PgnFileCopy "Copiar o jogo para a área de transferência" 0 
menuText B PgnFilePrint "Guardar como ficheiro PGN..." 0
menuText B PgnFileClose "Fechar janela PGN" 0
menuText B PgnOpt "Monitor" 0
menuText B PgnOptColor "Monitor Colorido" 0
menuText B PgnOptShort "Cabeçalho curto (3 linhas)" 0
menuText B PgnOptSymbols "Anotações simbólicas" 0
menuText B PgnOptIndentC "Identar comentários" 0
menuText B PgnOptIndentV "Identar variantes" 7
menuText B PgnOptColumn "Estilo Coluna (um movimento por linha)" 0
menuText B PgnOptSpace "Espaço após o número do movimento" 0
menuText B PgnOptStripMarks "Remover os códigos coloridos das casas/setas" 1 
menuText B PgnOptBoldMainLine "Usar negrito para movimentos da linha principal" 4 
menuText B PgnOptCenter "Centrar o movimento atual" 7
menuText B PgnColor "Cores" 0
menuText B PgnColorHeader "Cabeçalho..." 0
menuText B PgnColorAnno "Anotações..." 0
menuText B PgnColorComments "Comentários..." 0
menuText B PgnColorVars "Variantes..." 0
menuText B PgnColorBackground "Cor de fundo..." 0
menuText B PgnColorMain "Linha principal..." 0
menuText B PgnColorCurrent "Cor de fundo do movimento atual..." 1
menuText B PgnHelp "Ajuda" 0
menuText B PgnHelpPgn "Ajuda PGN" 0
menuText B PgnHelpIndex "Índice" 0
translate B PgnWindowTitle {Notação do Jogo - jogo %u} 

# Notation pane (PGN window) button tooltips:
translate B TBLookupTooltip {Pesquisa de base de tabela no Lichess}
translate B LichessEvalTooltip {Avaliação da nuvem Lichess para a posição atual}
translate B LichessUploadTooltip {Carregar jogo para Lichess.org}
translate B ChessComTooltip {Jogo aberto no tabuleiro de análise do Chess.com}
translate B ChessDBTooltip {Abra a posição atual no ChessDB.cn}
translate B LichessOpenExTooltip {Lichess Opening Explorer para a posição atual}
translate B LichessMonitorTooltip {Pausar/retomar atualizações ao vivo}

# Crosstable window menus:
menuText B CrosstabFile "Arquivo" 0
menuText B CrosstabFileText "Guarda como ficheiro de texto..." 9
menuText B CrosstabFileHtml "Guarda como ficheiro HTML..." 9
menuText B CrosstabFileClose "Fechar tabela de cruzamentos" 0
menuText B CrosstabEdit "Editar" 0
menuText B CrosstabEditEvent "Evento" 0
menuText B CrosstabEditSite "Lugar" 0
menuText B CrosstabEditDate "Data" 0
menuText B CrosstabOpt "Monitor" 0
menuText B CrosstabOptAll "Todos contra todos" 0
menuText B CrosstabOptSwiss "Suiço" 0
menuText B CrosstabOptKnockout "Knockout" 0
menuText B CrosstabOptAuto "Automático" 0
menuText B CrosstabOptAges "Idade em anos" 0
menuText B CrosstabOptNats "Nacionalidades" 0
menuText B CrosstabOptRatings "Ratings" 0
menuText B CrosstabOptTitles "Títulos" 0
menuText B CrosstabOptBreaks "Scores de desempate" 0
menuText B CrosstabOptDeleted "Incluir jogos apagados" 8 
menuText B CrosstabOptColors "Cores (apenas para tabela Swiss)" 0
menuText B CrosstabOptColumnNumbers "Colunas numeradas (apenas tabelas Todos-contra-Todos)" 2 
menuText B CrosstabOptGroup "Pontuação do Grupo" 0
menuText B CrosstabSort "Ordenar" 0
menuText B CrosstabSortName "Nome" 0
menuText B CrosstabSortRating "Rating" 0
menuText B CrosstabSortScore "Pontuação" 0
menuText B CrosstabColor "Cor" 0
menuText B CrosstabColorPlain "Texto puro" 0
menuText B CrosstabColorHyper "Hipertexto" 0
menuText B CrosstabHelp "Ajuda" 0
menuText B CrosstabHelpCross "Ajuda para tabela de cruzamentos" 0
menuText B CrosstabHelpIndex "Índice da Ajuda" 0
translate B SetFilter {Definir filtro}
translate B AddToFilter {Adicionar ao filtro}
translate B Swiss {Suiço}
translate B Category {Categoria} 

# Opening report window menus:
menuText B OprepFile "Arquivo" 0
menuText B OprepFileText "Imprimir para arquivo de texto..." 9
menuText B OprepFileHtml "Imprimir para arquivo HTML..." 9
menuText B OprepFileOptions "Opções..." 0
menuText B OprepFileClose "Fechar janela de relatório" 0
menuText B OprepFavorites "Favoritos" 1 
menuText B OprepFavoritesAdd "Adicionar Relatório..." 0 
menuText B OprepFavoritesEdit "Editar Relatório de Favoritos..." 0 
menuText B OprepFavoritesGenerate "Gerar Relatórios..." 0 
menuText B OprepHelp "Ajuda" 0
menuText B OprepHelpReport "Ajuda para Relatório de abertura" 0
menuText B OprepHelpIndex "Índice da Ajuda" 0

# Header search:
translate B HeaderSearch {Busca por cabeçalho}
translate B EndSideToMove {Lado que tem o movimento ao final do jogo} 
translate B GamesWithNoECO {Jogos sem ECO?}
translate B GameLength {Tamanho do jogo}
translate B FindGamesWith {Encontrar jogos com}
translate B StdStart {Início padrão}
translate B Promotions {Promoções}
translate B Variations {Variantes}
translate B Annotations {Anotações}
translate B DeleteFlag {Apagar Etiqueta}
translate B WhiteOpFlag {Abertura Brancas}
translate B BlackOpFlag {Abertura Pretas}
translate B MiddlegameFlag {Meio-jogo}
translate B EndgameFlag {Final}
translate B NoveltyFlag {Novidade}
translate B PawnFlag {Estrutura de Peões}
translate B TacticsFlag {Tática}
translate B QsideFlag {Jogo na ala da Dama}
translate B KsideFlag {Jogo na ala do Rei}
translate B BrilliancyFlag {Brilhantismo}
translate B BlunderFlag {Erro!!!}
translate B UserFlag {Usuário}
translate B PgnContains {PGN contém texto}
translate B PgnTag {Marcação}
translate B TagContains {contém}
translate B TagValuesTip {Liste todos os valores desta tag (por exemplo, todos os anotadores) e a quantidade de jogos de cada um}
translate B TagValuesNone {Nenhum jogo possui a tag "%s".}
translate B TagValuesTotal {%1$s nomes, %2$s jogos}
translate B EcoCodesTotal {%1$s códigos, %2$s jogos}
translate B TagValuesWritten {Com texto}
translate B TagValuesReplaceTip {Selecione um ou mais nomes na lista e substitua-os por este}
translate B TagValuesConfirm {Alterar a tag "%1$s" dos jogos %2$s para "%3$s"?}
translate B Variant {Variante}
translate B Annotator {Anotador}
translate B Cmnts {Apenas jogos anotados}

# Game list window:
translate B GlistNumber {Número}
translate B GlistWhite {Brancas}
translate B GlistBlack {Pretas}
translate B GlistWElo {B-Elo}
translate B GlistBElo {P-Elo}
translate B GlistEvent {Evento}
translate B GlistSite {Lugar}
translate B GlistRound {Rodada}
translate B GlistDate {Data}
translate B GlistYear {Ano}
translate B GlistEDate {Evento-Data}
translate B GlistResult {Resultado}
translate B GlistLength {Tamanho}
translate B GlistCountry {País}
translate B GlistECO {ECO}
translate B GlistOpening {Abertura}
translate B GlistEndMaterial {Material-Final}
translate B GlistDeleted {Apagado}
translate B GlistFlags {Sinalizador}
translate B GlistVars {Variantes}
translate B GlistComments {Comentários}
translate B GlistAnnos {Anotações}
translate B GlistStart {Iniciar}
translate B GlistGameNumber {Número do Jogo}
translate B GlistAverageElo {Elo Médio}
translate B GlistRating {Rating}
translate B GlistFindText {Encontrar texto}
translate B GlistMoveField {Movimentos}
translate B GlistEditField {Configurar}
translate B GlistAddField {Adicionar}
translate B GlistDeleteField {Remover}
translate B GlistWidth {Largura}
translate B GlistAlign {Alinhar}
translate B GlistAlignL {Alinhar: esquerda}
translate B GlistAlignR {Alinhar: direita}
translate B GlistAlignC {Alinhar: centro}
translate B GlistColor {Cor}
translate B GlistSep {Separador}
translate B GlistCurrentSep {--  Atual  --}
translate B GlistNewSort {Novo}
translate B GlistAddToSort {Adicionar}

# base sorting
translate B GsortSort {Classificar...}
translate B GsortDate {Data}
translate B GsortYear {Ano}
translate B GsortEvent {Evento}
translate B GsortSite {Local}
translate B GsortRound {Rodada}
translate B GsortWhiteName {Nome Brancas}
translate B GsortBlackName {Nome Pretas}
translate B GsortECO {ECO}
translate B GsortResult {Resultado}
translate B GsortMoveCount {Movimentos}
translate B GsortAverageElo {Elo médio}
translate B GsortCountry {País}
translate B GsortDeleted {Apagado}
translate B GsortEventDate {Data Evento}
translate B GsortWhiteElo {Elo Brancas}
translate B GsortBlackElo {Elo Pretas}
translate B GsortComments {Comentários}
translate B GsortVariations {Variantes}
translate B GsortNAGs {NAGs}
translate B GsortAscending {Ascendente}
translate B GsortDescending {Descendente}
translate B GsortAdd {Adicionar}
translate B GsortStore {Salvar}
translate B GsortLoad {Carregar}

# menu shown with right mouse button down on game list.
translate B GlistRemoveSelectedFromFilter {Remover jogos selecionados do filtro}
translate B GlistExportSelected {Exportar jogos selecionados...}
translate B GlistRemoveThisGameFromFilter  {Remover este jogo do filtro}
translate B GlistRemoveGameAndAboveFromFilter  {Remover jogo (e todos antes dele) do filtro}
translate B GlistRemoveGameAndBelowFromFilter  {Remover jogo (e todos depois dele) do filtro}
translate B GlistDeleteGame {Recuperar este jogo} 
translate B GlistDeleteAllGames {Apagar todos os jogos no filtro} 
translate B GlistUndeleteAllGames {Recuperar todos os jogos no filtro} 
translate B GlistMergeGameInBase {Incorporar jogo em outra base} 

# Maintenance window:
translate B DatabaseName {Nome da base de dados:}
translate B TypeIcon {Ícone de Tipo:}
translate B NumOfGames {Jogos:}
translate B NumDeletedGames {Jogos apagados:}
translate B NumFilterGames {Jogos no filtro:}
translate B YearRange {Faixa de Anos:}
translate B RatingRange {Faixa de Rating:}
translate B Description {Descrição} 
translate B Flag {Sinalizador}
translate B CustomFlags {Etiquetas customizadas}
translate B DeleteCurrent {Apagar jogo corrente}
translate B DeleteFilter {Apagar jogos filtrados}
translate B DeleteAll {Apagar todos os jogos}
translate B UndeleteCurrent {Recuperar jogo corrente}
translate B UndeleteFilter {Recuperar jogos filtrados}
translate B UndeleteAll {Recuperar todos os jogos}
translate B DeleteTwins {Apagar duplicadas}
translate B MarkCurrent {Marcar jogo corrente}
translate B MarkFilter {Marcar jogos filtrados}
translate B MarkAll {Marcar todos os jogos}
translate B UnmarkCurrent {Desmarcar jogo corrente}
translate B UnmarkFilter {Desmarcar jogos filtrados}
translate B UnmarkAll {Desmarcar todos os jogos}
translate B Spellchecking {Verificacao Ortográfica}
translate B Players {Jogadores}
translate B Events {Eventos}
translate B Sites {Lugares}
translate B Rounds {Rodadas}
translate B DatabaseOps {Operações na base de dados}
translate B ReclassifyGames {Jogos classificados por ECO}
translate B CompactDatabase {Compactar base de dados}
translate B SortDatabase {Ordenar base de dados}
translate B AddEloRatings {Adicionar ratings}
translate B AutoloadGame {Carregar autom. o jogo número}
translate B StripTags {Remover etiquetas PGN} 
translate B StripTag {Remover etiquetas} 
translate B Cleaner {Limpador}
translate B CleanerHelp {
O Limpador do Scid executará todas as ações de manutenção selecionadas da lista abaixo, no banco corrente.

As configurações atuais na classificação por ECO e diálogos de exclusão de duplicadas serão aplicadas se você escolher estas funções.
}
translate B CleanerConfirm {
Uma vez iniciado, o Limpador não pode ser interrompido!

Esta operação pode levar muito tempo para ser executada em uma grande base de dados, dependendo das funções selecionadas e das configurações atuais.

Você está certo de que quer iniciar as ações de manutenção selecionadas?
}
# Twinchecker
translate B TwinCheckUndelete {para virar; "u" recupera ambos)}
translate B TwinCheckprevPair {Par anterior}
translate B TwinChecknextPair {Próximo par}
translate B TwinChecker {scidCommunity: Verificador de duplicadas}
translate B TwinCheckTournament {Jogos no torneio:}
translate B TwinCheckNoTwin {Nenhuma duplicada  }
translate B TwinCheckNoTwinfound {Nenhuma duplicada foi detectada para este jogo.\nPara mostrar duplicadas nesta janela, você deve usar primeiro a funçãoo "Apagar Duplicadas...". }
translate B TwinCheckTag {Compartilhar tags...}
translate B TwinCheckFound1 {Scid encontrou $result duplicadas}
translate B TwinCheckFound2 { e definiu suas etiquetas de exclusão}
translate B TwinCheckNoDelete {No há jogos para excluir nesta base.}
translate B TwinCriteria1 { Suas configurações para encontrar duplicadas podem \nfazer com que não duplicadas com movimentos similares sejam marcadas como se fossem.}
translate B TwinCriteria2 { recomendado que, se você selecionar "Não" para "mesmos movimentos", você selecione "Sim" para as cores, evento, local, rodada, ano e mês.\nVocê quer continuar e excluir as duplicatas mesmo assim? }
translate B TwinCriteria3 { recomendado que você especifique "Sim" para pelo menos duas das configurações de "mesmo local", "mesma rodada" e "mesmo ano".\nVocê quer continuar e excluir as duplicatas mesmo assim?}
translate B TwinCriteriaConfirm {scidCommunity: Confirme as configurações de duplicadas}
translate B TwinChangeTag "Alterar as seguintes etiquetas:\n\n"
translate B AllocRatingDescription "Este comando utiliza o arquivo corrente de verificação ortográfica para adicionar ratings Elo aos jogos nesta base. Sempre que um jogador não tiver um rating corrente, mas seu rating no momento do jogo estiver listado no arquivo de verifição, esse rating será adicionado."
translate B RatingOverride "Sobrescrever ratings existentes diferentes de zero?"
translate B AddRatings "Adicionar ratings a:"
translate B AddedRatings {Scid adicionou $r ratings Elo em $g jogos.}

#Bookmark editor
translate B NewSubmenu "Novo Submenu"

# Comment editor:
translate B AnnotationSymbols  {Símbolos de Anotação:}
translate B NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate B Comment {Comentário:}
translate B Format {Formatar}
translate B Bold {Audacioso}
translate B Italic {itálico}
translate B Underline {Sublinhado}
translate B TextColor {Cor do texto...}
translate B CommentDefaultColor {Cor padrão do comentário...}
translate B CommentFont {Fonte...}
translate B RemoveFormatting {Remover formatação}
translate B Family {Família}
translate B Size {Tamanho}
translate B FontSizeWarning {O tamanho da fonte deve ser um número inteiro positivo.}
translate B Green {Verde}
translate B Blue {Azul}
translate B Red {Vermelho}
translate B Brown {Marrom}
translate B CustomColor {Cor personalizada...}
translate B InsertMark {Inserir marca} 
translate B InsertMarkHelp {
Insere/remove marca: Seleciona cor, tipo, casa.
Insere/remove seta: Clique com o botão direito em duas casas.
} 

# Nag buttons in comment editor:
translate B GoodMove {Bom Movimento} 
translate B PoorMove {Movimento Pobre} 
translate B ExcellentMove {Movimento Excelente} 
translate B Blunder {Erro!!!} 
translate B InterestingMove {Movimento Interessante} 
translate B DubiousMove {Movimento Duvidoso} 
translate B WhiteDecisiveAdvantage {Brancas têm vantagem decisiva} 
translate B BlackDecisiveAdvantage {Pretas têm vantagem decisiva} 
translate B WhiteClearAdvantage {Brancas têm clara vantagem} 
translate B BlackClearAdvantage {Pretas têm clara vantagem} 
translate B WhiteSlightAdvantage {Brancas têm alguma vantagem} 
translate B BlackSlightAdvantage {Pretas têm alguma vantagem} 
translate B WhiteCrushing {Brancas têm enorme vantagem}
translate B BlackCrushing {Pretas têm enorme vantagem}
translate B Equality {Igualdade} 
translate B Unclear {Não claro} 
translate B Diagram {Diagrama} 
translate B OnlyMove {Apenas mova}
translate B ActiveEquality {Chances iguais, posição ativa}
translate B WhiteInitiative {Branco tem a iniciativa}
translate B BlackInitiative {As pretas têm a iniciativa}
translate B WhiteAttack {As brancas têm o ataque}
translate B BlackAttack {As pretas têm o ataque}
translate B BetterIs {Melhor é}
translate B WorseMove {Pior movimento}
translate B EquivalentMove {Movimento equivalente}

# Board search:
translate B BoardSearch {Pesquisa Tabuleiro}
translate B FilterOperation {Operação no filtro corrente:}
translate B SearchAllOpenDatabases {Todos os bancos de dados abertos}
translate B SearchAllSkipped {A pesquisa foi interrompida após um erro. %d bases de dados abertas não foram pesquisadas.}

# Choosing the databases a search runs on:
translate B SelectDatabases {Bancos de dados}
translate B DBSelectTitle {Bancos de dados para pesquisar}
translate B SelectDBPreset {Predefinição:}
translate B DBColumnName {Nome}
translate B DBColumnStatus {Status}
translate B DBColumnGames {Jogos}
translate B DBColumnMemory {Memória}
translate B DBColumnFile {Arquivo}
translate B DBColumnFolder {Pasta}
translate B DBStatusOpen {Abra #%s}
translate B DBStatusClosed {Não aberto}
translate B DBSelectNone {Nenhum banco de dados selecionado}
translate B DBSelectOne {%s (Banco de dados %s)}
translate B DBSelectOneClosed {%s (não aberto)}
translate B DBSelectMany {Bancos de dados %s — %s não abertos}
translate B DBSelectPicked {%s selecionado — %s não aberto}
translate B DBSelectSearchMany {Pesquisando filtros de bancos de dados %s.}
translate B DBSelectFailedOpen {%s banco(s) de dados não puderam ser abertos e não foram pesquisados: %s}
translate B DBSelectSets {Visualizações}
translate B DBSelectSetsHint {Uma visualização mostra o resultado de uma pesquisa em vários bancos de dados. Execute novamente dentro dele para refiná-lo.}
translate B DBSelectSet {Visualizar}
translate B DBSelectSetUse {Pesquisar esta visualização}
translate B DBSelectSetClose {Fechar visualização}
translate B MergedListTitle {Lista de jogos mesclada}
translate B MergedViewTitle {Ver %s}
translate B MergedPrev {Página anterior}
translate B MergedNext {Próxima página}
translate B MergedStatus {%s bancos de dados, %s jogos; mostrando %s}
translate B Number {Número}
translate B MergedCopyPgn {Copiar jogos como PGN}
translate B MergedOneList {Uma lista por padrão}
translate B MergedDatabases {Bancos de dados (%s)}
translate B MergedPagerAuto {Automático (%s linhas)}
translate B MergedPagerAll {Todos os jogos}
translate B MergedPagerCustom {Personalizado… %s}
translate B MergedPagerCustomAsk {Personalizado…}
translate B MergedPagerRows {Jogos por página:}
translate B MergedPagerPage {Página %s de %s}
translate B MergedMembersTitle {Bancos de dados}
translate B MergedMembersAdd {Adicionar banco de dados…}
translate B MergedMembersRemove {Removedor}
translate B MergedNoSet {Esta visualização não é o resultado de uma pesquisa, portanto não possui bancos de dados para editar.}
translate B MergedChainGone {As pesquisas que geraram essa visualização não estão mais disponíveis, portanto, um banco de dados não pode chegar ao mesmo resultado.}
translate B MergedReplay {Aplicando as pesquisas a %s}
translate B MergedStaleDatabase {Um banco de dados nesta lista foi fechado. Encontre novamente para atualizar a lista.}
translate B MergedFlagFailed {%s de %s jogos não poderão ser alterados: %s}
translate B SearchSetName {Versão %s · %s}
translate B DBPresetReplace {Existe uma predefinição com este nome — Salvar a substitui.}
translate B DBPresetHint {Pré-preenchido a partir dos bancos de dados selecionados; edite o nome para salvar uma segunda predefinição nos mesmos bancos de dados.}
translate B DBPresetDelete {Excluir a predefinição "%s"?}
translate B SearchResultGone {A partida de onde veio este resultado não está mais nesse banco de dados.}
translate B FilterAnd {E (Filtro restrito)}
translate B FilterOr {OU (Adicionar ao filtro)}
translate B FilterIgnore {IGNORAR (Limpar filtro)}
translate B FilterInvert {Invertido}
translate B SearchType {Tipo de pesquisa:}
translate B SearchBoardExact {Posição exata (todas as peças nas mesmas casas)}
translate B SearchBoardPawns {Peões (mesmo material, todos os peões nas mesmas casas)}
translate B SearchBoardFiles {Colunas (mesmo material, todos os peões na mesma coluna)}
translate B SearchBoardAny {Qualquer (mesmo material, peões e peças em qualquer posição)}
translate B SearchInRefDatabase { Pesquisa na base }
translate B LookInVars {Olhar nas variantes}

# Moves search:
translate B MovesSearchHint {Colocar movimentos em sequência, por ex. e4 e5 Cf3. "?" corresponde a qualquer movimento único.}
translate B LastMoveIsMate {O último movimento é xeque-mate}

# Material search:
translate B MaterialSearch {Pesquisa Material}
translate B Material {Material}
translate B Patterns {Padrões}
translate B Zero {Zero}
translate B Any {Qualquer}
translate B CurrentBoard {Tabuleiro corrente}
translate B CommonEndings {Finais comuns}
translate B CommonPatterns {Padrões comuns}
translate B MaterialDiff {Diferença de Material}
translate B squares {casas}
translate B SameColor {Mesma cor}
translate B OppColor {Cor oposta}
translate B Either {Qualquer}
translate B MoveNumberRange {Faixa do número de movimentos}
translate B MatchForAtLeast {Conferem por pelo menos}
translate B HalfMoves {meios movimentos}

# Common endings in material search:
translate B EndingPawns {Finais com Peões} 
translate B EndingRookVsPawns {Torre contra Peões} 
translate B EndingRookPawnVsRook {Torre e 1 Peão contra Torre} 
translate B EndingRookPawnsVsRook {Torre e Peões contra Torre} 
translate B EndingRooks {Finais Torre contra Torre} 
translate B EndingRooksPassedA {Finais Torre contra Torre com Peão passado na coluna a} 
translate B EndingRooksDouble {Finais com Torres dobradas} 
translate B EndingBishops {Finais Bispo contra Bispo} 
translate B EndingBishopVsKnight {Finais Bispo contra Cavalo} 
translate B EndingKnights {Finais Cavalo contra Cavalo} 
translate B EndingQueens {Finais Dama contra Dama} 
translate B EndingQueenPawnVsQueen {Dama e 1 Peão contra Dama} 
translate B BishopPairVsKnightPair {Meio-jogo com 2 Bispos contra 2 Cavalos} 

# Common patterns in material search:
translate B PatternWhiteIQP {Peão de Dama branco isolado} 
translate B PatternWhiteIQPBreakE6 {Peão de Dama branco isolado: avanço d4-d5 contra e6} 
translate B PatternWhiteIQPBreakC6 {Peão de Dama branco isolado: avanço d4-d5 contra c6} 
translate B PatternBlackIQP {Peão de Dama preto isolado} 
translate B PatternWhiteBlackIQP {Peão de Dama branco isolado vs. Peão de Dama preto isolado} 
translate B PatternCoupleC3D4 {Peões brancos suspensos em c3 e d4} 
translate B PatternHangingC5D5 {Peões pretos suspensos em c5 e d5} 
translate B PatternMaroczy {Centro Maroczy (com Peões em c4 e e4)} 
translate B PatternRookSacC3 {Sacrifício de Torre em c3} 
translate B PatternKc1Kg8 {O-O-O vs. O-O (Rc1 vs. Rg8)} 
translate B PatternKg1Kc8 {O-O vs. O-O-O (Rg1 vs. Rc8)} 
translate B PatternLightFian {Fianchettos nas casas brancas (Bispo-g2 vs. Bispo-b7)} 
translate B PatternDarkFian {Fianchettos nas casas pretas (Bispo-b2 vs. Bispo-g7)} 
translate B PatternFourFian {Quatro Fianchettos (Bispos em b2,g2,b7,g7)} 

# Game saving:
translate B SaveExtraTagsHint {Etiquetas extras: (formato de exemplo: Anotador "Anand, V")}
translate B Today {Hoje}
translate B ClassifyGame {Classificar Jogo}

# Setup position:
translate B EmptyBoard {Tabuleiro vazio}
translate B InitialBoard {Tabuleiro Inicial}
translate B Chess960Position: {Posição Xadrez960 (0-959):}
translate B SideToMove {Lado que move}
translate B MoveNumber {N.º do Movimento}
translate B Castling {Roque}
translate B EnPassantFile {coluna En Passant}
translate B ClearFen {Limpar FEN}
translate B PasteFen {Colar FEN}

translate B SaveAndContinue {Salvar e continuar}
translate B DiscardChangesAndContinue {Descartar alterações\ne continuar}
translate B GoBack {Voltar}

# Replace move dialog:
translate B ReplaceMove {Substituir movimento}
translate B AddNewVar {Adicionar nova variante}
translate B NewMainLine {Nova linha principal}
translate B ReplaceMoveMessage {Um movimento já existe nesta posição.

Você pode substituí-lo, descartar todos os movimentos que o seguem, ou adicionar seu movimento como uma nova variante.

(Você pode evitar que esta mensagem apareça no futuro desligando a opção "Perguntar antes de substituir movimentos" no menu Opções:Movimentos.)}

# Make database read-only dialog:
translate B ReadOnlyDialog {Se você tornar esta base de dados apenas para leitura, nenhuma alteração será permitida.
Nenhum jogo poderá ser salvo ou substituído, e nenhuma etiqueta de exclusão poderá ser alterada.
Qualquer ordenação ou resultados de classificação por ECO serão temporários.

Para poder tornar a base de dados atualizável novamente, feche-a e abra-a novamente.

Você realmente quer que esta base de dados seja apenas de leitura?}

# Clear game dialog:
translate B ClearGameDialog {Este jogo foi alterado.

Você realmente quer continuar e descartar as mudanças feitas?
}

# Exit dialog:
translate B ExitDialog {Você quer realmente sair do Scid?}
translate B ExitUnsaved {As bases a seguir tem mudanças nos jogos que não foram salvas. Se você sair agora, essas mudanças serão perdidas.} 

# Import window:
translate B PasteCurrentGame {Colar jogo corrente}
translate B ImportHelp1 {Introduzir ou colar um jogo em formato PGN no quadro acima.}
translate B ImportHelp2 {Quaisquer erros ao importar o jogo serão mostrados aqui.}
translate B OverwriteExistingMoves {Sobrescrever movimentos existentes ?}

# ECO Browser:
translate B ECOAllSections {todas as secções ECO}
translate B ECOSection {secção ECO}
translate B ECOSummary {Resumo para}
translate B ECOFrequency {Frequência de subcodigos para}

# Opening Report:
translate B OprepReportFor {Relatório para}
translate B OprepTitle {Relatório de Abertura}
translate B OprepReport {Relatório}
translate B OprepGenerated {Gerado por}
translate B OprepStatsHist {Estatísticas e Histórico}
translate B OprepStats {Estatísticas}
translate B OprepStatAll {Todas as partidas do relatório}
translate B OprepStatBoth {Ambos com rating}
translate B OprepStatSince {Desde}
translate B OprepOldest {Jogos mais antigos}
translate B OprepNewest {Jogos mais recentes}
translate B OprepPopular {Popularidade Atual}
translate B OprepFreqAll {Frequência em todos os anos:   }
translate B OprepFreq1   {No último ano: }
translate B OprepFreq5   {Nos últimos 5 anos: }
translate B OprepFreq10  {Nos últimos 10 anos: }
translate B OprepEvery {uma vez em cada %u jogos}
translate B OprepUp {até %u%s de todos os anos}
translate B OprepDown {menos que %u%s de todos os anos}
translate B OprepSame {nenhuma mudança em todos os anos}
translate B OprepMostFrequent {Jogadores mais frequentes}
translate B OprepMostFrequentOpponents {Oponentes mais frequentes} 
translate B OprepRatingsPerf {Ratings e Desempenho}
translate B OprepAvgPerf {Ratings e desempenho médios}
translate B OprepWRating {Rating Brancas}
translate B OprepBRating {Rating Pretas}
translate B OprepWPerf {Desempenho Brancas}
translate B OprepBPerf {Desempenho Pretas}
translate B OprepHighRating {Jogos com o maior rating médio}
translate B OprepTrends {Tendências de Resultados}
translate B OprepResults {Qtd. e frequência de resultados}
translate B OprepLength {Tamanho do jogo}
translate B OprepFrequency {Frequência}
translate B OprepWWins {Brancas vencem: }
translate B OprepBWins {Pretas vencem:  }
translate B OprepDraws {Empates:        }
translate B OprepWholeDB {toda a base de dados}
translate B OprepShortest {Vitórias mais rápidas}
translate B OprepMovesThemes {Movimentos e Temas}
translate B OprepMoveOrders {Ordem dos movimentos para atingir a posição do relatório}
translate B OprepMoveOrdersOne \
  {Houve apenas uma ordem de movimentos que atinge esta posição: }
translate B OprepMoveOrdersAll \
  {Houve apenas %u ordens de movimentos que atingem esta posição:}
translate B OprepMoveOrdersMany \
  {Houve %u ordens de movimentos que atingem esta posição. As %u primeiras são:}
translate B OprepMovesFrom {Movimentos da posição do relatório}
translate B OprepMostFrequentEcoCodes {Códigos ECO mais frequentes} 
translate B OprepThemes {Temas Posicionais}
translate B OprepThemeDescription {Frequência dos temas nos primeiros  %u movimentos de cada jogo} 
translate B OprepThemeSameCastling {Roque do mesmo lado}
translate B OprepThemeOppCastling {Roques opostos}
translate B OprepThemeNoCastling {Ninguém efetuou o roque}
translate B OprepThemeKPawnStorm {Tempestade de Peões no lado do Rei}
translate B OprepThemeQueenswap {Damas já trocadas}
translate B OprepThemeWIQP {Peão branco da Dama isolado} 
translate B OprepThemeBIQP {Peão preto da Dama isolado} 
translate B OprepThemeWP567 {Peão Branco na 5/6/7a fila}
translate B OprepThemeBP234 {Peão Preto na 2/3/4a fila}
translate B OprepThemeOpenCDE {Colunas c/d/e abertas}
translate B OprepTheme1BishopPair {Um lado tem o par de Bispos}
translate B OprepEndgames {Finais}
translate B OprepReportGames {Jogos no Relatório}
translate B OprepAllGames {Todos os jogos}
translate B OprepEndClass {Material ao fim de cada jogo}
translate B OprepTheoryTable {Tabela de Teoria}
translate B OprepTableComment {Gerada a partir dos %u jogos com rating mais alto.}
translate B OprepExtraMoves {Movimentos com nota extra na Tabela de Teoria}
translate B OprepMaxGames {Qtde. Máxima de jogos na tabela de teoria}
translate B OprepMergeMoves {Limite de movimentação para jogos mesclados}
translate B OprepMergeUnique {Mesclar apenas jogos únicos}
translate B OprepViewHTML {Visualizar HTML} 

# Player Report:
translate B PReportTitle {Relatório do Jogador} 
translate B PReportColorWhite {com as Brancas} 
translate B PReportColorBlack {com as Pretas} 
translate B PReportMoves {aps %s} 
translate B PReportOpenings {Aberturas} 
translate B PReportClipbase {Limpa base de cópia e copia os jogos encontrados para ela} 

# Piece Tracker window:
translate B TrackerSelectSingle {Use o botão esquerdo do mouse para selecionar esta peça.} 
translate B TrackerSelectPair {Botão esquerdo seleciona esta peça; botão direito seleciona sua parceira.}
translate B TrackerSelectPawn {Botão esquerdo seleciona este Peão; botão direito seleciona os 8 Peões}
translate B TrackerStat {Estatísticas}
translate B TrackerGames {% jogos com movimentos para a casa}
translate B TrackerTime {% tempo em cada casa}
translate B TrackerMoves {Movimentos}
translate B TrackerMovesStart {Entre o numero do movimento a partir do qual o acompanhamento deve ser feito.}
translate B TrackerMovesStop {Entre o número do movimento onde deve parar o acompanhamento.}

# Game selection dialogs:
translate B SelectAllGames {Todos os jogos na base de dados}
translate B SelectFilterGames {Apenas jogos no filtro}
translate B SelectTournamentGames {Somente jogos no torneio atual}
translate B SelectOlderGames {Somente jogos antigos}

# Delete Twins window:
translate B TwinsNote {Para serem duplicados, dois jogos devem ter pelo menos os mesmos dois jogadores, além de critérios que você pode definir abaixo. Quando um par de duplicados é encontrado, o jogo menor é apagado. Dica: é melhor fazer a verificação ortográfica da base de dados antes de remover duplicados, pois isso melhora o processo de deteção de duplicados. }
translate B TwinsCriteria {Critério: Duplicadas devem ter...}
translate B TwinsWhich {Jogos a examinar}
translate B TwinsColors {Jogadores com a mesma cor?}
translate B TwinsEvent {Mesmo evento?}
translate B TwinsSite {Mesmo lugar?}
translate B TwinsRound {Mesma rodada?}
translate B TwinsYear {Mesmo ano?}
translate B TwinsMonth {Mesmo mês?}
translate B TwinsDay {Mesmo dia?}
translate B TwinsResult {Mesmo resultado?}
translate B TwinsECO {Mesmo código ECO?}
translate B TwinsMoves {Mesmos movimentos?}
translate B TwinsPlayers {Comparação dos nomes dos jogadores:}
translate B TwinsPlayersExact {Comparação exata}
translate B TwinsPlayersPrefix {Primeiras 4 letras apenas}
translate B TwinsWhen {Quando apagar duplicadas}
translate B TwinsSkipShort {Ignorar todos os jogos com menos de 5 movimentos?}
translate B TwinsUndelete {Recuperar todos os jogos antes?}
translate B TwinsSetFilter {Definir filtro para todas as duplicadas apagadas?}
translate B TwinsComments {Manter sempre os jogos com comentários?}
translate B TwinsVars {Manter sempre os jogos com variantes?}
translate B TwinsDeleteWhich {Excluir qual jogo:} 
translate B TwinsDeleteShorter {Menor jogo} 
translate B TwinsDeleteOlder {Menor número de jogo} 
translate B TwinsDeleteNewer {Maior número de jogo} 
translate B TwinsDelete {Apagar jogos}

# Name editor window:
translate B NameEditType {Tipo de nome para editar}
translate B NameEditSelect {Jogos para editar}
translate B NameEditReplace {Substituir}
translate B NameEditWith {com}
translate B NameEditMatches {Confere: Pressione Ctrl+1 a Ctrl+9 para selecionar}
translate B NameEditWildcard {Curinga para nomes: * = quaisquer caracteres (1* = começa com 1, *Whelan = termina com Whelan)}

# Check games window:
translate B CheckGames {Marcar jogos}
translate B CheckGamesWhich {Marcar jogos}
translate B CheckAll {Todos os jogos}
translate B CheckSelectFilterGames {Somente jogos filtrados}

# Classify window:
translate B Classify {Classificar}
translate B ClassifyWhich {Que jogos devem ser classificados por ECO}
translate B ClassifyAll {Todos os Jogos (substituir códigos ECO antigos)}
translate B ClassifyYear {Todos os jogos do último ano}
translate B ClassifyMonth {Todos os jogos do último mês}
translate B ClassifyNew {Somente jogos ainda sem código ECO}
translate B ClassifyCodes {Códigos ECO a serem usados}
translate B ClassifyBasic {Códigos Básicos apenas ("B12", ...)}
translate B ClassifyExtended {Extensões Scid ("B12j", ...)}
translate B ClassifyResult {Classificação ECO concluída: $resultado(s) jogo(s) atualizado(s).}

# Compaction:
translate B NameFile {Arquivo de nomes}
translate B GameFile {Arquivo de jogos}
translate B Names {Nomes}
translate B Unused {Não usado}
translate B SizeKb {Tamanho (kb)}
translate B CurrentState {Estado Atual}
translate B AfterCompaction {Após compactação}
translate B CompactNames {Compactar arquivo de nomes}
translate B CompactGames {Compactar arquivo de nomes}
translate B NoUnusedNames "Não há nomes não utilizados, então o arquivo já está totalmente compactado."
translate B NoUnusedGames "O arquivo de jogo já está totalmente compactado."
translate B GameFileCompacted {O arquivo de jogos para a base está compactado.}

# Sorting:
translate B SortCriteria {Critério}
translate B AddCriteria {Adicionar critério}
translate B CommonSorts {Ordenações comuns}
translate B Sort {Ordenar}

# Exporting:
translate B AddToExistingFile {Adicionar jogos a um arquivo existente?}
translate B ExportComments {Exportar comentários?}
translate B ExportVariations {Exportar variantes?}
translate B IndentComments {Identar Comentários?}
translate B IndentVariations {Identar Variantes?}
translate B ExportColumnStyle {Estilo Coluna (um movimento por linha)?}
translate B ExportSymbolStyle {Estilo de anotação simbólica:}
translate B ExportStripMarks {Remover códigos de marca de casa/seta dos comentários?} 
translate B OptionsExportEol {Finais de linha:}
translate B OptionsExportEolNative {Nativo}
translate B OptionsPGNExport {Exportação PGN}
translate B OptionsTagOrderIntro {Ordem das etiquetas PGN restantes ao escrever um jogo. O Seven Tag Roster é sempre escrito primeiro, de acordo com o padrão PGN.}
translate B OptionsTagOrderStr {Lista de sete tags (fixa): Evento, Local, Data, Rodada, Branco, Preto, Resultado}
translate B OptionsTagOrderWhite {Classificação branca}
translate B OptionsTagOrderBlack {Classificação negra}
translate B OptionsTagOrderOthers {Outras etiquetas}
translate B OptionsTagOrderSort {Classifique outras etiquetas em ordem alfabética (caso contrário, ordem original)}
translate B Up {Acima}
translate B Down {Abaixo}

# Goto game/move dialogs:
translate B LoadGameNumber {Entre o número do jogo a ser carregado:}
translate B GotoMoveNumber {Ir p/ o lance n.º:}

# Copy games dialog:
translate B CopyAllGames {Copiar todos os jogos}
translate B CopyGames {Copiar jogos}
translate B CopyConfirm {
 Você realmente quer copiar
 os [::utils::thousands $nGamesToCopy] jogos filtrados
 da base de dados "$fromName"
 para a base de dados "$targetName"?
}
translate B CopyErr {Cópia não permitida}
translate B CopyErrSource {a base de dados origem}
translate B CopyErrTarget {a base de dados destino}
translate B CopyErrNoGames {não tem jogos que atendam o filtro}
translate B CopyErrReadOnly { apenas de leitura}
translate B CopyErrNotOpen {não está aberta}

# Colors:
translate B LightSquares {Casas Brancas}
translate B DarkSquares {Casas Pretas}
translate B PickColorFromScreen {Escolha a cor da tela}
translate B SaveCurrentColors {Salvar cores atuais}
translate B SaveCurrentColorsHint {Adicione as cores atuais do quadro à lista predefinida}
translate B RemoveSavedColor {Remover esta predefinição de cor salva}
translate B ColorPresetExists {Essas cores já estão salvas como predefinidas %d}
translate B SelectedSquares {Casas selecionadas}
translate B SuggestedSquares {Casas Sugeridas}
translate B WhitePieces {Peças Brancas}
translate B BlackPieces {Peças Pretas}
translate B WhiteBorder {Borda Branca}
translate B BlackBorder {Borda Preta}

# Novelty window:
translate B FindNovelty {Buscar Novidade}
translate B Novelty {Novidade}
translate B NoveltyInterrupt {Busca interrompida}
translate B NoveltyNone {Nenhuma novidade encontrada}
translate B NoveltyHelp {
Scid buscará o primeiro movimento do jogo atual que alcança uma posição não encontrada na base selecionada ou no arquivo ECO.
}

# Sounds configuration:
translate B SoundsFolder {Pasta de arquivos de som} 
translate B SoundsFolderHelp {A pasta deve conter os arquivos King.wav, a.wav, 1.wav, etc} 
translate B SoundsTheme {Tema de som}
translate B SoundsThemeDefault {Padrão (Scid)}
translate B SoundsThemeHelp {Os sons de movimento/evento vêm do tema selecionado. Para adicionar um tema personalizado, copie uma pasta com seus próprios sons no diretório de temas.}
translate B SoundsAnnounceOptions {Opções de anúncio de movimentos} 
translate B SoundsAnnounceNew {Anuncia novos movimentos quando eles são feitos} 
translate B SoundsMoveSoundOnly {Mover apenas som (desativar anúncios)}
translate B SoundsAnnounceForward {Anuncia movimentos quando avançar um movimento} 
translate B SoundsAnnounceBack {Anuncia movimentos quando retroceder um movimento} 
translate B SoundsAnnotationCues {Dicas sonoras para anotações (!!, !, !?, ?!, ?, ??) e comentários ao avançar}
translate B SoundsSoundDisabled {O Scid não conseguiu encontrar o pacote de áudio Snack na inicialização;\nSound está desativado.}

# Upgrading databases:
translate B Upgrading {Atualizando}
translate B ConfirmOpenNew {
Esta é uma base em formato antigo (Scid 3) que não pode ser aberta pelo Scid 4, mas uma versão no novo formato (Scid 4) já foi criada.

Você quer abrir a nova versão da base Scid 4?
}
translate B ConfirmUpgrade {
Esta é uma base em formato antigo (Scid 3). Uma versão da base no novo formato deve ser criada antes de poder ser usada no Scid 4.

A atualização pode criar uma nova versão da base; isto não altera nem remove os registros originais.

Este processo pode levar algum tempo, mas só precisa ser feito uma vez e pode ser cancelado se estiver demorando muito.

Você quer atualizar esta base agora?
}

# Recent files options:
translate B RecentFilesMenu {Número de arquivos recentes no menu Arquivo} 
translate B RecentFilesExtra {Número de arquivos recentes no submenu extra} 

# My Player Names options:
translate B MyPlayerNamesDescription {Entre com uma lista dos nomes de jogadores preferidos, abaixo, um nome por linha. Substitutos (ex. "?" para qualquer caracter único, "*" para qualquer sequência de caracteres) são permitidas.
Cada vez que um jogo com um jogador da lista é carregado, o tabuleiro da janela principal sofrerá rotação, se necessário, para mostrar o jogo da perspectiva desse jogador..
} 

# Computer Tournament:
translate B configComp {Configurar torneio}
translate B Tournament {Torneio}
translate B Available {Disponível}
translate B Selected {Selecionado}
translate B RoundRobin {Rodada Robin}
translate B Gauntlet {Manopla}
translate B CompGameNext {Próximo jogo:}
translate B TimeperGame {Tempo por\Jogo}
translate B TimeperMove {Tempo por\movimento}
translate B compStoreTime {Tempo de armazenamento:}
translate B Clock {Relógio}
translate B compConcurrent {Jogos simultâneos:}
translate B compShowBoards {Mostrar painéis}
translate B compCarousel {Sistema carrossel}
translate B compSaveEval {Salvar avaliação}
translate B compCanceledGames {Jogos cancelados ou expirados:}
translate B Replay {Repetir}
translate B compStart {Começar}
translate B compSave {Salve depois de cada jogo}
translate B compStop {Pause após o fim do jogo}
translate B compRunning {Torneio em andamento}
translate B Restart {Reiniciar}
translate B compFinished {Torneio terminado}
translate B compStopped {Torneio interrompido}
translate B compForceDraw {Forçar empate}
translate B compForceResign {Forçar desistência}
translate B compAfterMove {Após o movimento:}
translate B compNumMoves {Número de movimentos:}
translate B compScoreLess {Pontuação <:}
translate B compScoreGreater {Pontuação >:}
translate B compRepeatReverse {Repetir jogada inversa}

#Coach
translate B showblunderexists {mostra que existe um erro crasso}
translate B showblundervalue {mostra o valor do erro crasso}
translate B showscore {mostra o score}
translate B coachgame {auxílio ao jogo}
translate B white {brancas}
translate B black {pretas}
translate B both {ambas}
translate B configurePlayEngine {Jogue contra o motor}
translate B UseChessClock {Use o relógio de xadrez}
translate B Play {Jogar}
translate B Noblunder {Nenhum erro crasso}
translate B blunder {erro crasso}
translate B Noinfo {-- Sem informações --}
translate B moveblunderthreshold {movimento é um erro crasso se a perda  maior que}
translate B limitanalysis {limita tempo de análise do motor}
translate B seconds {segundos}
translate B Abort {Terminar}
translate B Resume {Continuar}
translate B OutOfOpening {Fora da abertura}
translate B NotFollowedLine {Você não seguiu a linha}
translate B DoYouWantContinue {Você quer continuar ?}
translate B CoachIsWatching {Auxílio está observando}
translate B Ponder {Pensando permanentemente}
translate B LimitELO {Limite da força ELO}
translate B DubiousMovePlayedTakeBack {Movimento duvidoso, quer voltar ?}
translate B WeakMovePlayedTakeBack {Movimento fraco, quer voltar ?}
translate B BadMovePlayedTakeBack {Movimento ruim, quer voltar ?}
translate B Iresign {Eu desisto}
translate B ResultSaved {Resultado salvo}
translate B yourmoveisnotgood {seu movimento não é bom}
translate B EndOfVar {Fim da variante}
translate B Openingtrainer {Treinador de aberturas}
translate B DisplayCM {Mostrar movimentos candidatos}
translate B DisplayCMValue {Mostrar valor dos movimentos candidatos}
translate B DisplayOpeningStats {Mostrar estatísticas}
translate B ShowReport {Mostrar relatório}
translate B NumberOfGoodMovesPlayed {bom movimentos jogados}
translate B NumberOfDubiousMovesPlayed {movimentos duvidosos jogados}
translate B NumberOfMovesPlayedNotInRepertoire {movimentos jogados não existem no repertório}
translate B NumberOfTimesPositionEncountered {vezes a posição foi encontrada}
translate B PlayerBestMove  {Permitir somente os melhores movimentos}
translate B OpponentBestMove {Oponente joga os melhores movimentos}
translate B OnlyFlaggedLines {Somente linhas marcadas}
translate B resetStats {Reiniciar estatísticas}
translate B Repertoiretrainingconfiguration {Configuração do repertório de treinamento}
translate B Loadingrepertoire {Carregando repertório}
translate B Movesloaded {Movimentos carregados}
translate B Repertoirenotfound {Repertório não encontrado}
translate B Openfirstrepertoirewithtype {Abra primeiro uma base de repertório com o cone/tipo definido do lado direito}
translate B Movenotinrepertoire {Movimento não existe no repertório}
translate B PositionsInRepertoire {Posições no repertório}
translate B PositionsNotPlayed {Posições não jogadas}
translate B PositionsPlayed {Posições jogadas}
translate B Success {Successo}
translate B DubiousMoves {Movimentos duvidosos}
translate B OutOfRepertoire {Fora do Repertório}
translate B ConfigureTactics {Configurar táticas}
translate B ResetScores {Reiniciar scores}
translate B LoadingBase {Carregando base}
translate B Tactics {Táticas}
translate B ShowSolution {Mostrar solução}
translate B NextExercise {Próximo exercício}
translate B PrevExercise {exercício anterior}
translate B StopTraining {Parar treinamento}
translate B Next {Próximo}
translate B ResettingScore {Reinicializando score}
translate B LoadingGame {Carregando jogo}
translate B MateFound {Mate encontrado}
translate B BestSolutionNotFound {Melhor solução NÃO encontrada !}
translate B MateNotFound {Mate não encontrado}
translate B ShorterMateExists {Existe mate mais curto}
translate B ScorePlayed {Score obtido}
translate B Expected {esperado}
translate B ChooseTrainingBase {Escolher base de treinamento}
translate B Thinking {Pensando}
translate B AnalyzeDone {Análise completa}
translate B WinWonGame {Win venceu o jogo}
translate B TacticsEngineStartFail {Não foi possível iniciar o motor de tática: %s}
translate B TacticsEngineGone {O motor de tática parou: %s}
translate B TacticsNoAssessment {O motor não retornou nenhuma avaliação para esta posição}
translate B Lines {Linhas}
translate B ConfigureUCIengine {Configurar engine UCI}
translate B SpecificOpening {Abertura específica}
translate B StartNewGame {Iniciar novo jogo}
translate B Opening {Abertura}
translate B StartFromCurrentPosition {Iniciar a partir da posição corrente}
translate B ShowDigitalClock {Mostra o relógio digital}
translate B ClockFromGame {Start from the time recorded in the game}
translate B ClocksContinued {Clocks continued from the game}
translate B ClocksRestarted {Clocks restarted}
translate B FixedDepth {Profundidade fixa}
translate B Nodes {Ns} 
translate B Depth {Profundidade}
translate B Time {Tempo} 
translate B SecondsPerMove {Segundos por movimento}
translate B Engine {Motor}
translate B TimeMode {Modo de tempo}
translate B TimeBonus {Bonus de tempo}
translate B TimeMin {min}
translate B TimeSec {seg}
translate B AllExercisesDone {Todos os exercícios completos}
translate B FindOpeningErrors {Encontrar erros na abertura}
translate B MarkTacticalExercises {Marcar exercícios táticos}
translate B UseBook {Usar livro}
translate B MultiPV {Variantes múltiplas}
translate B Hash {Varrer memória}
translate B OwnBook {Usar livro do motor}
translate B BookFile {Livro de aberturas}
translate B AddScoreToShortAnnotations {Adicionar o score às anotações curtas}
translate B AddScoreToAllMoves {Adicione pontuação a todos os movimentos}
translate B Export {Exportar}
translate B BookPartiallyLoaded {Livro parcialmente carregado}
# Opening names used in tacgame.tcl
translate B Reti {Reti}
translate B English {Inglesa}
translate B d4Nf6Miscellaneous {1.d4 Nf6 Diversas}
translate B Trompowsky {Trompowsky}
translate B Budapest {Budapest}
translate B OldIndian {Índia antiga}
translate B BenkoGambit {Gambito Benko}
translate B ModernBenoni {Moderna Benoni}
translate B DutchDefence {Defesa Holandesa}
translate B Scandinavian {Escandinava}
translate B AlekhineDefence {Defesa Alekhine}
translate B Pirc {Pirc}
translate B CaroKann {Caro-Kann}
translate B CaroKannAdvance {Caro-Kann do Avanço}
translate B Sicilian {Siciliana}
translate B SicilianAlapin {Siciliana Alapin}
translate B SicilianClosed {Siciliana Fechada}
translate B SicilianRauzer {Siciliana Rauzer}
translate B SicilianDragon {Siciliana Dragão}
translate B SicilianScheveningen {Siciliana Scheveningen}
translate B SicilianNajdorf {Siciliana Najdorf}
translate B OpenGame {Jogo aberto}
translate B Vienna {Vienense}
translate B KingsGambit {Gambito do Rei}
translate B RussianGame {Russa}
translate B ItalianTwoKnights {Italiana/Dois Cavalos}
translate B Spanish {Espanhola}
translate B SpanishExchange {Espanhola Trocas}
translate B SpanishOpen {Espanhola Aberta}
translate B SpanishClosed {Espanhola Fechada}
translate B FrenchDefence {Defesa Francesa}
translate B FrenchAdvance {Francesa do Avanço}
translate B FrenchTarrasch {Francesa Tarrasch}
translate B FrenchWinawer {Francesa Winawer}
translate B FrenchExchange {Francesa Trocas}
translate B QueensPawn {Peão da Dama}
translate B Slav {Eslava}
translate B QGA {Gambito de Dama Aceite}
translate B QGD {Gambito de Dama Recusado}
translate B QGDExchange {Gambito de Dama das Trocas}
translate B SemiSlav {Semi-Eslava}
translate B QGDwithBg5 {Gambito de Dama com Bg5}
translate B QGDOrthodox {Gambito de Dama Ortodoxa}
translate B Grunfeld {Grunfeld}
translate B GrunfeldExchange {Grunfeld Trocas}
translate B GrunfeldRussian {Grunfeld Russa}
translate B Catalan {Catalã}
translate B CatalanOpen {Catalã Aberta}
translate B CatalanClosed {Catalã Fechada}
translate B QueensIndian {Índia da Dama}
translate B NimzoIndian {Nimzo-Índia}
translate B NimzoIndianClassical {Nimzo-Índia Clássica}
translate B NimzoIndianRubinstein {Nimzo-Índia Rubinstein}
translate B KingsIndian {Índia de Rei}
translate B KingsIndianSamisch {Índia de Rei Saemisch}
translate B KingsIndianMainLine {Índia de Rei Linha Principal}

# FICS
translate B ConfigureFics {Configurar FICS}
translate B FICSGuest {Login como convidado}
translate B FICSServerPort {Porta do Servidor}
translate B FICSServerAddress {Endereço IP}
translate B FICSRefresh {Atualizar}
translate B FICSTimesealPort {Porta Timeseal}
translate B FICSSilence {Silêncio}
translate B FICSOffers {Ofertas}
translate B FICSConsole {Console}
translate B FICSGames {Jogos}
translate B FICSUnobserve {Parar de observar jogo}
translate B FICSProfile {Exibir seu perfil e histórico}
translate B FICSRelayedGames {Jogos conectados}
translate B FICSFindOpponent {Encontrar Oponente}
translate B FICSTakeback {Voltar}
translate B FICSTakeback2 {Voltar 2}
translate B FICSInitTime {Tempo inicial (min)}
translate B FICSIncrement {Incremento (seg)}
translate B FICSRatedGame {Jogo com rate}
translate B FICSAutoColour {automático}
translate B FICSManualConfirm {confirmar manualmente}
translate B FICSFilterFormula {Filtro com fórmula}
translate B FICSIssueSeek {Busca item}
translate B FICSChallenge {Desafiar}
translate B FICSAccept {aceitar}
translate B FICSDecline {recusar}
translate B FICSColour {Cor}
translate B FICSSend {enviar}
translate B FICSConnect {Conectar}
translate B FICSdefaultuservars {Usar variáveis padrão}
translate B FICSObserveconfirm {Você quer observar o jogo}
translate B FICSpremove {Habilita Pré-movimento}
translate B FICSObserve {Observar}
translate B FICSRatedGames {Jogos com rating}
translate B FICSUnratedGames {Jogos sem rating}
translate B FICSRated {Com rating}
translate B FICSUnrated {Sem rating}
translate B FICSRegisteredPlayer {Apenas jogador registrado}
translate B FICSFreePlayer {Apenas jogador não registado}
translate B FICSNetError {Erro de rede\nNao pode conectar }
translate B OptionsFICS {FICS}
translate B FICSTerminalColor {Cor dos terminais}
translate B FICSTextColor {Cor do texto}

# Game review

# Correspondence Chess Dialogs:
translate B CCDlgCGeneraloptions {Opções Gerais}
translate B CCDlgLoginName  {Login Name:}
translate B CCDlgPassword   {Senha:}
translate B CCDlgShowPassword {Mostra a Senha}

# Rotate the board (board context menu)
translate B IERotate  {Girar}

translate B Board {Tabuleiro}
translate B showGameInfo {Mostrar informações do jogo}
translate B autoResizeBoard {Tamanho automático do tabuleiro}
translate B DockTop {Mover para cima}
translate B DockBottom {Mover para o final}
translate B DockLeft {Mover para a esquerda}
translate B DockRight {Mover para a direita}
translate B Undock {Desacoplar}
translate B Dock {Acoplar}

# Switcher window
translate B AboutDatabase {Sobre este banco de dados}
translate B ChangeIcon {Alterar ícone...}
translate B NewGameListWindow {Lista de Novos Jogos}
translate B LoadatStartup {Carregar ao inicializar}

# Gamelist window
translate B ShowHideDB {Exibe/Oculta base de dados}
translate B ChangeFilter {Altera filtro}
translate B ChangeLayout {Carrega/Salva/Altera critério de ordenação e layout das colunas}
translate B ShowHideStatistic {Exibe/Oculta Estatísticas}
translate B BoardFilter {Mostra apenas jogos que atendam à posição atual no tabuleiro}
translate B CopyGameTo {Copiar jogo para}
translate B FindBar {Barra de Pesquisa}
translate B FindCurrentGame {Pesquisar jogo atual}
translate B DeleteGame {Excluir jogo}
translate B UndeleteGame {Recuperar jogo deletado}
translate B ResetSort {Reiniciar ordenação}
translate B LayoutExists {O layout '%s' já existe.}
translate B ConfirmDeleteLayout {Tem certeza de que deseja excluir o layout '%s'?}
translate B NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate B ConfirmStripGames {Remover anotações de %d jogos selecionados?}

translate B ConvertNullMove {Converter movimentos nulos para comentários}
translate B ExportNagComments {Escreva símbolos Lichess ignora (melhor movimento, pior movimento...) como comentários}
translate B SetupBoard {Definir tabuleiro}
translate B Rotate {Rodar}
translate B SwitchColors {Trocar cores}
translate B FlipBoard {Virar o tabuleiro}
translate B Board3D {Quadro 3D}
translate B Board3DReset {Reiniciar}
translate B Board3DResetTip {Redefinir a câmera para visualização padrão}
translate B Board3DZoomIn {Ampliar}
translate B Board3DZoomOut {Diminuir zoom}
translate B Board3DDragToRotate {Arraste para girar}
translate B Board3DScrollToZoom {Role para ampliar}
translate B ImportPGN {Importar jogo em PGN}
translate B ImportingFiles {Importar arquivos PGN para}
translate B ImportingFrom {Importando de}
translate B ImportingIn {Importar jogos para}
translate B ChessBaseDatabases {Bancos de dados ChessBase}
translate B ExportToChessBase {Exportar para ChessBase}
translate B ChessBaseExportNote {Cria um banco de dados ChessBase no formato 2CBH, que abre no ChessBase 17 (2022) e posterior.}
translate B ExportingTo {Exportando para}
translate B Exported {Exportado}
translate B ExportLeftOut {Deixados de fora, o ChessBase não pode armazená-los: tags %d, %d NAGs extras, %d quadrados ou setas que não sejam verdes, amarelas ou vermelhas.}
translate B ImportExportFolderTitle {Importar ou exportar bancos de dados}
translate B SourceFolder {Pasta de origem:}
translate B DestinationFolder {Pasta de destino:}
translate B KeepFolderStructure {Mantenha a estrutura de pastas}
translate B KeepFolderStructureHelp {Cada subpasta da origem obtém a mesma subpasta no destino.}
translate B AllInOneFolder {Tudo em uma pasta}
translate B AllInOneFolderHelp {Cada banco de dados vai direto para a pasta de destino; nomes repetidos recebem _2, _3...}
translate B ConvertFolderNote {Cada arquivo .pgn, .2cbh e .cbh, incluindo subpastas, torna-se um novo banco de dados Scid (.si5). Os bancos de dados já no destino permanecem intactos.}
translate B FolderImport {Importação: arquivos PGN e ChessBase tornam-se bancos de dados Scid}
translate B FolderExport {Exportação: bancos de dados Scid tornam-se bancos de dados ChessBase (2CBH)}
translate B ExportFolderNote {Cada banco de dados Scid (.si5), incluindo subpastas, torna-se um novo banco de dados ChessBase (.2cbh). Os bancos de dados já no destino permanecem intactos.}
translate B Convert {Converter}
translate B ChooseBothFolders {Escolha uma pasta de origem existente e uma pasta de destino existente.}
translate B AlreadyExistsSkipped {ignorado, já existe}
translate B CannotRemoveFile {Não foi possível remover um arquivo de banco de dados parcial:}
translate B ConvertFolderDone {Bancos de dados criados: %d, ignorados: %d, falharam: %d.}
translate B PgnAndChessBase {Arquivos PGN e ChessBase}
translate B ImportErrorsWarnings {Erros/avisos:}
translate B NoImportErrorsWarnings {sem erros ou avisos.}
translate B UseLastTag {Usar últimas\ntags do jogo}
translate B Random {Aleatório}
translate B BackToMainline {Voltar para linha principal}
translate B LeaveVariant {Deixar variante}
translate B Autoplay {Jogo automático}
translate B ShowHideCoords {Exibir/Ocultar Coord.}
translate B ShowHideEvalBar {Mostrar/ocultar barra de avaliação}
translate B ShowHideMaterial {Exibir/Ocultar Material}
translate B SelectMarker {Selecione o marcador}
translate B FullScreen {Tela Cheia}
translate B FilterStatistic {Estatísticas de Filtro}
translate B MakeCorrections {Fazer Correções}
translate B Surnames {Sobrenomes}
translate B Ambiguous {Ambíguo}

#Preferences Dialog
translate B OptionsToolbar "Barra de Ferramentas da Janela Principal"
translate B OptionsBoard "Tabuleiro"
translate B OptionsAnalysis {Análise}
translate B OptionsSearch {Procurar}
translate B OptionsSearchKeepAbove {Mantenha as janelas de pesquisa acima da janela principal}
translate B OptionsSearchCloseAfter {Fechar uma janela de pesquisa após uma pesquisa}
translate B OptionsMisc {Diversos.}
translate B OptionsQuickFindOwnRow {Coloque a barra de localização rápida em sua própria linha}
translate B OptionsQuickFindOwnRowDesc {Mostre a barra de pesquisa da Localização rápida em uma linha separada abaixo da barra de menu, em vez de ao lado da Ajuda na barra superior.}
translate B OptionsEvalBarRange {Faixa de barras de avaliação}
translate B OptionsBoardSize "Tamanho do Tabuleiro"
translate B OptionsBoardPieces "Estilo de Peças no Tabuleiro"
translate B OptionsInternationalization "Internacionalização"
translate B OptionsTablebaseDir "Selecione até 4 pastas tabela base de finais:"

# Evaluation bar
translate B BestMoveArrow "Seta de melhor movimento"
translate B NewLocalEngine "+ Novo motor ..."

# Batch Annotate
translate B BatchAnnotate {Anotar em lote}
translate B BatchEngineSelection {Selecionar motor}
translate B BatchChessEngine {Motor de xadrez:}
translate B BatchNumberOfInstances {Número de instâncias:}
translate B BatchTimePerMove {Tempo por movimento (seg):}
translate B BatchAnnotateBlunders {Anote apenas erros}
translate B BatchBlunderThreshold {Limite de erro:}
translate B BatchVariationLength {Comprimento da variante (movimentos):}
translate B BatchOpeningBook {Livro de Abertura}
translate B BatchUseBook {Usar livro}
translate B BatchAnnotateVariations {Anotar variantes}
translate B BatchShortAnnotations {Anotações curtas}
translate B BatchAddScoreToShort {Adicionar pontuação a anotações curtas}
translate B BatchClearOld {Limpar comentários e variantes antigas}
translate B BatchInitializingEngines {Inicializando motores...}
translate B BatchAnalyzingGames {Analisando Jogos...}
translate B BatchProgress {Progresso da anotação em lote}
translate B BatchComplete {Anotação de lote concluída!}
translate B BatchCancelled {Anotação de lote cancelada}
translate B BatchStart {Começar}
translate B BatchCancel {Cancelar}
translate B BatchCompleted {concluído}
translate B BatchGames {jogos}
translate B BatchProcessed {processado}
translate B BatchUnscoredPlies {meios-lances sem veredito: %s}
translate B TablebaseWindow {Janela Base de Tabela}
translate B TBWinMoves {--- Movimentos vencedores ---}
translate B TBDrawMoves {--- Movimentos de desenho ---}
translate B TBLossMoves {--- Movimentos perdidos ---}
translate B TBUnknownMoves {--- Movimentos desconhecidos ---}
translate B TBNoMoves {Nenhum movimento legal encontrado.}
translate B TBTooMany {Muitas peças. A base de mesa Lichess suporta até 7 peças.}
translate B TBQuerying {Consultando API Lichess...}
translate B TBError {Erro ao iniciar o curl para consultar o Lichess.}
translate B TBQueryError {Resposta inválida da API tablebase.}
translate B TBNotFound {Posição não encontrada na base de tabela ou erro de API.}
translate B TBCategory {Categoria de posição:}
translate B TBTrainingHidden {(Modo de treinamento; os resultados estão ocultos)}
translate B TBRefresh {Atualizar}
translate B TBLookupTitle {Pesquisa de base de tabela}
translate B TBResultTitle {Lichess Resultado da base de tabela do final do jogo}
translate B TBPosition {Posição:}
translate B TBBestMove {Melhor jogada: %s}
translate B TBLookupFailed {Falha ao consultar a base da tabela: %s}
translate B TBEmptyResponse {A base da tabela retornou uma resposta vazia.\n\nIsso geralmente significa que a solicitação foi bloqueada (proxy, firewall ou antivírus) ou a conexão de rede falhou. Por favor, tente novamente.}
translate B TBUnexpectedResponse {Resposta inesperada da base de tabela:}
translate B TBNoCategory {Não foi possível ler a resposta da base de tabela (nenhum campo de categoria):}
translate B TBWin {Esta posição é **ganhadora** para %s.}
translate B TBWinDTZ {A posição pode ser conquistada em %s meios movimentos para a próxima captura ou movimento de peão.}
translate B TBWinMate {Mate forçado em %s halfmoves.}
translate B TBLoss {Esta posição está **perdendo** para %s (vencendo para %s).}
translate B TBLossDTZ {%s pode vencer em %s meio movimento para a próxima captura ou movimento de peão.}
translate B TBLossMate {%s tem um mate forçado em %s halfmoves.}
translate B TBDraw {Esta posição é um **empate** com jogo perfeito.}
translate B TBCursedWin {Esta posição é uma **vitória amaldiçoada** para %s.}
translate B TBCursedWinWhy {Embora tecnicamente vença, a regra dos 50 movimentos será alcançada antes da conversão, a menos que o oponente cometa um erro.}
translate B TBBlessedLoss {Esta posição é uma **perda abençoada** para %s.}
translate B TBBlessedLossWhy {Embora tecnicamente perca, %s pode forçar um empate pela regra dos 50 lances com defesa perfeita.}
translate B TBMaybeWin {Esta posição é uma **vitória provável** para %s (análise parcial de 8 jogadores).}
translate B TBMaybeWinWhy {A análise da base de dados está incompleta para esta posição de 8 jogadores, mas os dados disponíveis sugerem uma posição vencedora.}
translate B TBMaybeLoss {Esta posição é uma **perda provável** para %s (análise parcial de 8 homens).}
translate B TBMaybeLossWhy {A análise da base de dados está incompleta para esta posição de 8 jogadores, mas os dados disponíveis sugerem uma posição perdedora.}
translate B TBDistanceToConversion {Distância até a conversão: %s meio movimento.}
translate B TBOutsideCoverage {Esta posição está fora da cobertura da base de tabela.}
translate B TBSyzygyWin {Esta posição é **ganhadora** para %s, mas a regra dos 50 lances pode permitir um empate.}
translate B TBSyzygyWinWhy {A distância da base da mesa até a próxima captura ou movimento de peão é arredondada, portanto não é possível dizer se a vitória chega a tempo.}
translate B TBSyzygyLoss {Esta posição está **perdendo** para %s, mas a regra dos 50 lances pode permitir um empate.}
translate B TBSyzygyLossWhy {A distância da base da tabela até a próxima captura ou movimento de peão é arredondada, portanto não é possível dizer se %s vence a tempo.}

# ICCF (International Correspondence Chess Federation)
menuText B ToolsTrainICCF "Jogue no ICCF" 0 {Jogue no ICCF}
translate B ICCFTitle {Jogue no ICCF}
translate B ICCFLogin {Nome de usuário}
translate B ICCFPassword {Senha}
translate B ICCFConnect {Conectar}
translate B ICCFClose {Fechar}
translate B ICCFUpdateGames {Atualizar jogos}
translate B ICCFSendMoves {Enviar movimentos}
translate B ICCFEvaluate {Avaliar}
translate B ICCFEvaluating {Avaliando o jogo %s de %s...}
translate B ICCFEvaluated {Avaliado: %s movimentos adicionados, %s ignorados, %s falhados}
translate B ICCFEvaluateNoEngine {Nenhum motor está disponível. Atribua primeiro um motor ao atalho F2 em Configurar motores.}
translate B ICCFYourMessage {Sua mensagem}
translate B ICCFGameID {Jogo}
translate B ICCFOpponent {Adversário}
translate B ICCFEvent {Evento}
translate B ICCFLastMove {Último movimento}
translate B ICCFSent {Enviado}
translate B ICCFYourMove {Sua jogada}
translate B ICCFOfferDraw {Sorteio de ofertas}
translate B ICCFResign {Renunciar}
translate B ICCFWaiting {Esperando}
translate B ICCFYourTurn {Sua vez}
translate B ICCFCredentialsNeeded {Por favor, digite seu nome de usuário e senha do ICCF.}
translate B ICCFUpdating {Buscando jogos do servidor ICCF...}
translate B ICCFGamesUpdated {Jogos: %s adicionados, %s movimentos atualizados, %s atualizados}
translate B ICCFSendingMoves {Enviando movimentos para o servidor ICCF...}
translate B ICCFMovesSent {Movimentos enviados: %s bem sucedidos, %s falhados}
translate B ICCFNoGamesFound {Nenhum jogo encontrado.}
translate B ICCFFilterError {Erro de filtro.}
translate B ICCFConnectionFailed {Falha ao conectar ao servidor ICCF. Verifique sua rede.}
translate B ICCFAuthFailed {Falha na autenticação. Verifique seu nome de usuário e senha.}
translate B ICCFNeedUpdate {Por favor, pressione "Atualizar Jogos" primeiro para buscar os dados atuais do jogo no servidor.}
translate B ICCFNoDatabase {Nenhum banco de dados está aberto no momento. Por favor, abra um banco de dados primeiro.}
translate B ICCFMyTime {Meu relógio}
translate B ICCFOppTime {Relógio operacional}
translate B ICCFDrawOffered {Sorteio oferecido}
# LSS (Lechenicher SchachServer)
menuText B ToolsTrainLSS "Jogue no LSS" 0 {Jogue no Lechenicher SchachServer}
translate B LSSTitle {Jogue no LSS - Lechenicher SchachServer}
translate B LSSConfigure {Configurar LSS}
translate B LSSServer {Servidor LSS}
translate B LSSLogin {Nome de usuário}
translate B LSSPassword {Senha}
translate B LSSConnect {Conectar}
translate B LSSClose {Fechar}
translate B LSSUpdateGames {Atualizar jogos}
translate B LSSSendMoves {Enviar movimentos}
translate B LSSEvaluate {Avaliar}
translate B LSSEvaluating {Avaliando o jogo %s de %s...}
translate B LSSEvaluated {Avaliado: %s movimentos adicionados, %s ignorados, %s falhados}
translate B LSSEvaluateNoEngine {Nenhum motor está disponível. Atribua primeiro um motor ao atalho F2 em Configurar motores.}
translate B LSSGamesList {Lista de jogos}
translate B LSSOpponentMessage {Mensagem do oponente}
translate B LSSYourMessage {Sua mensagem}
translate B LSSGameID {Jogo}
translate B LSSOpponent {Adversário}
translate B LSSTime {Tempo}
translate B LSSWhiteElo {WElo}
translate B LSSBlackElo {BElo}
translate B LSSEvent {Evento}
translate B LSSLastMove {Último movimento}
translate B LSSSent {Enviado}
translate B LSSYourMove {Sua jogada}
translate B LSSOfferDraw {Sorteio de ofertas}
translate B LSSResign {Renunciar}
translate B LSSWaiting {Esperando}
translate B LSSYourTurn {Sua vez}
translate B LSSCredentialsNeeded {Por favor, digite seu nome de usuário e senha do LSS.}
translate B LSSUpdating {Buscando jogos do servidor LSS...}
translate B LSSGamesUpdated {Jogos: %s adicionados, %s movimentos atualizados, %s atualizados}
translate B LSSSendingMoves {Enviando movimentos para o servidor LSS...}
translate B LSSMovesSent {Movimentos enviados: %s bem sucedidos, %s falhados}
translate B LSSNoGamesFound {Nenhum jogo encontrado.}
translate B LSSFilterError {Erro de filtro.}
translate B LSSConnectionFailed {Falha ao conectar ao servidor LSS. Verifique sua rede.}
translate B LSSAuthFailed {Falha na autenticação. Verifique seu nome de usuário e senha.}
translate B LSSNeedUpdate {Por favor, pressione "Atualizar Jogos" primeiro para buscar os dados atuais do jogo no servidor.}
translate B LSSNoDatabase {Nenhum banco de dados está aberto no momento. Por favor, abra um banco de dados primeiro.}
translate B LSSGameNumber {LSS}
translate B LSSMyTime {Meu tempo}
translate B LSSOppTime {Tempo de operação}
translate B LSSDrawOffered {Sorteio oferecido}

# RTF Export and Import
translate B RtfExportTitle {Exportar para arquivo RTF}
translate B RtfExportError {Erro ao exportar para RTF}
translate B RtfImportTitle {Importar arquivo RTF}
translate B RtfImportError {Erro ao importar arquivo RTF}
translate B RtfNotScidFile {Este arquivo não foi exportado pelo scidCommunity com formatação de comentários ou está corrompido.}
translate B RtfImportSuccess {Jogo importado para o banco de dados da área de transferência com sucesso.}
translate B RtfImportSuccessMulti {%d jogos importados para o banco de dados da área de transferência com sucesso.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate B ReviewProgressTitle {Revise o progresso}
translate B ReviewProgressIdle {Nenhuma revisão está sendo executada}
translate B ReviewProgressGameOf {jogo %s de %s}
translate B ReviewProgressEngineWindow {Janelas do motor %s}
translate B ReviewProgressRapid {Anotação rápida}
translate B FinishGameGameChanged {o jogo mudou enquanto o Finish Game estava rodando; nada foi escrito}
translate B FinishGameAtEnd {Terminar O jogo começa no final da linha principal; vá primeiro para o final do jogo}
# CQL search:
translate B CQLQuery {Consulta CQL}
translate B CQLQueryHint {Consulta CQL, por ex. cql() mate ou cql(:gamenumber 1 10) K. Ctrl+Enter pesquisa.}
translate B CQLQueryEmpty {Digite uma consulta CQL antes de pesquisar.}
translate B CQLSearchFailed {A pesquisa CQL falhou:}
translate B CQLUnreadableGames {%d partida(s) não puderam ser lidas}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate B NagLimitReached {This move already carries the maximum number of annotation symbols}

translate B StackTitle {Editar pilha}
translate B StackEdit {Editar pilha}
translate B StackChain {Corrente}
translate B StackWholeChain {Aplicado a toda a cadeia}
translate B StackEvaluates {Avalia como}
translate B StackStep {Etapa}
translate B StackOperator {Operador}
translate B StackGroup {Grupo}
translate B StackUngroup {Desagrupar}
translate B StackGroupNeeds {O grupo agrupa etapas que estão na mesma lista; estes estão entre colchetes diferentes. Desagrupe-os primeiro.}
translate B StackMatchInverted {Partida invertida}
translate B StackNegate {Negar pilha}
translate B StackApply {Aplicar e executar novamente}
translate B StackInvert {Invertido}
translate B StackInvertHint {complemento do resultado acima}
translate B StackRemoved {%s jogos removidos}
translate B StackRemovedOne {1 jogo}
translate B StackRemove {Remover}
translate B StackNone {Nada é aplicado a toda a cadeia.}
translate B StackNothing {Nada para executar novamente.}
translate B StackFreeTip {Nada para executar novamente: os passos anteriores à dica já estão lá, nos bancos de dados %s.}
translate B StackRerun {Executa novamente %s de %s etapas em bancos de dados %s.}
translate B StackReplaying {Reaplicando a pilha}
translate B StackReplayingBase {Reaplicando a pilha em %s}
translate B StackReapplying {Reaplicando a etapa %s de %s: %s}
translate B StackEarlier {… %s antes}
translate B StackInvertLine {inverter todo esse resultado}
translate B StackRemoveLine {em seguida, remova os jogos %s}
translate B StackRemoveLineOne {então remova 1 jogo}
translate B StackHeader {Pesquisa de cabeçalho}
translate B StackPosition {Posição}
translate B StackCQL {CQL}
translate B StackTags {Etiquetas}
translate B MergedRemoveFromFilter {Remover do filtro}

# Download Manager
translate B DmTabEngines {Motores}
translate B DmTabDatabases {Bancos de dados}
translate B DmTabStudies {Estudos}
translate B DmTabLocal {Local}
translate B DmTabCloud {Nuvem}
translate B DmTabOtherLucas {Outro (Lucas Xadrez)}
translate B DmTabEndgames {Jogos finais}
translate B DmTabOpenings {Aberturas}
translate B DmTabMiddlegames {Meio-jogo}
translate B DmTabGameCollections {Coleções de jogos}
translate B DmTabTournaments {Jogos de Torneio}
translate B DmDetails {Detalhes}
translate B DmOpenWebsite {Abrir site}
translate B DmFilter {Filtro}
translate B DmShowAvailOnly {Mostrar disponível apenas}
translate B DmLoadLocalEngine {Carregar motor local...}
translate B DmOpenLocalDb {Abra o arquivo local...}
translate B DmOpenLocalPgn {Abra o PGN local...}
translate B DmCloudHint {Adicione um serviço de avaliação em nuvem à sua lista de motores para analisar posições diretamente dentro da janela do motor (F2/F3).}
translate B DmCloudEngine {Motor de nuvem}
translate B DmColName {Nome}
translate B DmColVersion {Versão}
translate B DmColReleaseDate {Data de lançamento}
translate B DmColOwner {Proprietário}
translate B DmColSize {Tamanho}
translate B DmColSource {Fonte}
translate B DmColStatus {Status}
translate B DmColLucasElo {Configurações de Lucas ELO}
translate B DmColProvider {URL do provedor}
translate B DmColType {Tipo}
translate B DmColGames {Jogos}
translate B DmColPlayers {Jogadores}
translate B DmColMethod {Método}
translate B DmColTitle {Título}
translate B DmColAuthor {Autor}
translate B DmStatusInstalled {Instalado}
translate B DmStatusAdded {Adicionado}
translate B DmStatusAvailable {Disponível}
translate B DmStatusUnavailable {Indisponível}
translate B DmInstall {Instalar}
translate B DmReinstall {Reinstale}
translate B DmRemove {Remover}
translate B DmAdd {Adicionar}
translate B DmReady {Preparar.}
translate B DmCancelling {Parando...}
translate B DmSelectItemHint {Selecione um item acima para visualizar detalhes e instalar.}
translate B DmBrowseLichess {Navegue por Lichess...}
translate B DmBrowseListudy {Navegar na lista de estudos...}
translate B DmDirectImport {Importar por URL/ID ou Lichess Nome de usuário}
translate B DmStudyUrlLabel {URL/ID do estudo:}
translate B DmImportUrl {Importar}
translate B DmLichessUserLabel {Lichess Usuário:}
translate B DmFetchUser {Buscar}
translate B DmCloudAdded {Adicionado motor de nuvem "%s".}
translate B DmCloudAddedMsg {O motor de nuvem "%s" foi adicionado à sua lista de motores.

Você pode abri-lo em Ferramentas > Configurar motores ou diretamente através do botão "Abrir janela do motor".}
translate B DmEngineInstalledMsg {O motor "%s" foi instalado e adicionado à sua lista de motores.

Localização: %s}
translate B DmLocalEngineLoadedMsg {Carregou o mtor UCI local "%s" e adicionou-o à sua lista de motores.

Localização: %s}
translate B DmRemoveConfirm {Remover "%s" da sua lista de motores?}
translate B DmRemoveConfirmFiles {Remover "%s" da sua lista de motores?

Clique em Sim para excluir também a pasta do motor baixado no disco:
%s

Clique em Não para remover apenas a predefinição da lista de motores ou em Cancelar para mantê-la.}
translate B DmRemoved {Removido "%s".}
translate B DmRemovedFolderLeft {"%s" foi removido da sua lista de motores, mas sua pasta não pôde ser excluída (o motor ainda está funcionando?). Você mesmo pode excluí-lo:
%s}
translate B DmInstallFailed {Falha ao instalar "%s":

%s}
translate B DmStudyUrlEmpty {Insira um URL/ID de estudo Lichess (por exemplo, https://lichess.org/study/ZkCxh0nB) ou um URL de estudo Listudy.}
translate B DmStudyUrlInvalid {Link ou ID do estudo não reconhecido. Cole um URL/ID de estudo Lichess ou um URL de estudo Listudy (https://listudy.org/en/studies/...).}
translate B DmLichessUserEmpty {Digite um nome de usuário Lichess para listar seus estudos públicos.}
translate B DmLichessUserNone {Nenhum estudo público foi encontrado para o usuário Lichess "%s".}
translate B DmLichessUserFound {Carregado %d estudos públicos de %s.}
translate B DmCancelCloseConfirm {Um download está em andamento. Pare e feche o Gerenciador de Download?}
}
# end of english.tcl


############################################################
#
# Portuguese tip of the day
# Machine-translated scaffold - please review and correct.

set tips(B) {
  {
    O scidCommunity tem mais de 40 <a Index>páginas de ajuda </a> e, na maioria das janelas do scidCommunity, pressionar a tecla <b>F1</b> produzirá a página de ajuda sobre essa janela.
  }
  {
    Algumas janelas do scidCommunity (por exemplo, a área de informações do jogo, banco de dados <a Switcher>switcher</a>) possuem um menu com o botão direito do mouse. Experimente pressionar o botão direito do mouse em cada janela para ver se ela possui uma e quais funções estão disponíveis.
  }
  {
    scidCommunity oferece mais de uma maneira de inserir movimentos de xadrez, permitindo que você escolha a que melhor lhe convier. Você pode usar o mouse (com ou sem sugestão de movimento) ou o teclado (com ou sem conclusão de movimento). Leia a página de ajuda <a Moves>inserindo movimentos de xadrez </a> para obter detalhes.
  }
  {
    Se você tiver alguns bancos de dados que abre com frequência, adicione um <a Bookmarks>marcador</a> para cada um, e então você poderá abri-los mais rapidamente usando o menu de favoritos.
  }
  {
    Você pode acompanhar os principais torneios de xadrez em tempo real usando o recurso <b>Open Lichess Tournament</b> no menu <b>File</b>. O scidCommunity monitorará e atualizará automaticamente os jogos ao vivo para você.
  }
  {
    Você pode ver todos os movimentos do jogo atual (com quaisquer variações e comentários) usando a janela <a PGN>PGN </a>. Na janela PGN, você pode ir para qualquer movimento clicando com o botão esquerdo do mouse sobre ele, ou usar o botão do meio ou direito do mouse para ver uma prévia dessa posição.
  }
  {
    Você pode copiar jogos de um banco de dados para outro arrastando e soltando com o botão esquerdo do mouse na <a Switcher>alternador de banco de dados</a> janela.
  }
  {
    scidCommunity pode abrir arquivos PGN, mesmo se eles estiverem compactados com Gzip (com um sufixo de nome de arquivo .gz). Os arquivos PGN são abertos somente leitura, portanto, se você deseja editar um arquivo PGN no scidCommunity, crie um novo banco de dados scidCommunity e copie os jogos do arquivo PGN para ele usando o <a Switcher>comutador de banco de dados </a>.
  }
  {
    Se você tiver um banco de dados grande que usa frequentemente com a janela <a Tree>árvore</a>, vale a pena selecionar <b>Preencher arquivo de cache</b> no menu Arquivo da janela em árvore. Isso lembrará as estatísticas da árvore para muitas posições de abertura comuns, tornando o acesso à árvore mais rápido para o banco de dados.
  }
  {
    A janela <a Tree>árvore</a> pode mostrar todos os movimentos executados a partir da posição atual, mas se você também quiser ver todas as ordens de movimento que alcançaram esta posição, você pode encontrá-las gerando um <a OpReport>relatório de abertura </a>.
  }
  {
    Para importar rapidamente seus próprios jogos de sites online, use <b>Import my Lichess</b> ou <b>Import my chess.com</b> no menu <b>Arquivo</b>. Basta inserir seu nome de usuário e uma data de início para baixar seus jogos com metadados completos.
  }
  {
    Na janela <a GameList>lista de jogos </a>, pressione o botão esquerdo ou direito do mouse no cabeçalho de cada coluna para ajustar sua largura.
  }
  {
    Com o <a PInfo>informações do jogador</a> janela (basta clicar no nome de qualquer jogador na área de informações do jogo abaixo do tabuleiro de xadrez da janela principal para abri-lo), você pode facilmente definir o <a Searches Filter>filtro</a> conter todos os jogos de um determinado jogador com um determinado resultado clicando em qualquer valor exibido <red>em texto vermelho</red>.
  }
  {
    Ao estudar uma variante, pode ser muito útil fazer uma <a Searches Board>pesquisa de quadro</a> com o <b>Peões</b> ou <b>Arquivos</b> opção em uma posição de abertura importante, pois isso pode revelar outras aberturas que atingem a mesma estrutura de peões.
  }
  {
    Na área de informações do jogo (abaixo do tabuleiro de xadrez), você pode pressionar o botão direito do mouse para produzir um menu para personalizá-lo. Por exemplo, você pode fazer com que o scidCommunity oculte o próximo movimento, o que é útil para o treinamento, jogando um jogo de adivinhação dos movimentos.
  }
  {
    Se você costuma fazer muitos bancos de dados <a Maintenance>manutenção</a> em um banco de dados grande, você pode realizar vários trabalhos de manutenção ao mesmo tempo usando o <a Maintenance Cleaner>limpador</a>.
  }
  {
    A janela <a PGN>PGN </a> possui botões de acesso rápido para enviar seu jogo atual para <b>Lichess.org</b> ou <b>Chess.com</b>. Isso permite que você use instantaneamente seus poderosos recursos de análise e compartilhamento de motores baseados em nuvem.
  }
  {
    Se você tiver um banco de dados grande onde a maioria dos jogos tem um EventDate e quiser os jogos em ordem de data, considere <a Sorting>classificá-lo </a> por EventDate e depois Event em vez de Date e Event, pois isso ajudará a manter os jogos no mesmo torneio com datas diferentes juntos (assumindo que todos tenham o mesmo EventDate, é claro).
  }
  {
    Antes de <a Maintenance Twins> excluir jogos gêmeos </a>, é uma boa ideia <a Maintenance Spellcheck> verificar a ortografia </a> em seu banco de dados, pois isso permitirá que o scidCommunity encontre mais gêmeos e marque-os para exclusão.
  }
  {
    <a Flags>Etiquetas</a> são úteis para marcar jogos de banco de dados com características que você pode querer pesquisar posteriormente, como estrutura de peões, táticas, etc. Você pode pesquisar por etiquetas com uma <a Searches Header>pesquisa de cabeçalho </a>.
  }
  {
    Para encontrar os jogos mais proeminentes (com adversários de alto nível) alcançando uma determinada posição, abra a janela <a Tree>árvore</a> e a partir daí, abra a lista dos melhores jogos. Você pode até restringir a lista dos melhores jogos para mostrar apenas jogos com um determinado resultado.
  }
  {
    Use o botão <b>chessdb Engine Tree</b> na janela <a PGN>PGN</a> para consultar o banco de dados em nuvem <b>ChessDB.cn</b>. Ele contém bilhões de posições pré-analisadas e avaliações computadorizadas para quase todas as variantes.
  }
  {
    Uma ótima maneira de estudar uma abertura usando um grande banco de dados de jogos é ativar o modo de treinamento na janela <a Tree>árvore</a> e, em seguida, jogar contra o banco de dados para ver quais linhas ocorrem com frequência.
  }
  {
    Se você tiver dois bancos de dados abertos e quiser ver <a Tree>árvore</a> estatísticas do primeiro banco de dados enquanto examina um jogo do segundo banco de dados, basta pressionar o botão <b>Trancar</b> na janela da árvore para bloqueá-lo no primeiro banco de dados e depois mudar para a segunda base.
  }
  {
    O <a Tmt>localizador de torneios </a> não é útil apenas para encontrar um torneio específico, mas também pode ser usado para ver em quais torneios um determinado jogador competiu recentemente ou navegar pelos principais torneios disputados em um determinado país.
  }
  {
    Há uma série de padrões comuns definidos na janela de pesquisa <a Searches Material>Material/Padrão</a> que podem ser úteis para aberturas ou estudo de meio-jogo.
  }
  {
    Ao pesquisar uma situação material específica na janela de pesquisa de <a Searches Material>Material/Padrão</a>, geralmente é útil restringir a pesquisa a jogos que correspondam a pelo menos alguns meios-movimentos para eliminar jogos em que a situação pesquisada ocorreu apenas brevemente.
  }
  {
    Se você chegar a um final de jogo com 7 ou menos peças, clique no botão <b>Base da tabela </b> na janela <a PGN>PGN </a> para obter uma análise perfeita das bases de mesa do final do jogo Lichess.
  }
  {
    Se você tiver um banco de dados importante que não deseja alterar acidentalmente, selecione <b>Somente leitura...</b> no menu <b>Arquivo</b> após abri-lo ou altere suas permissões de arquivo para somente leitura.
  }
  {
    Se você usa XBoard ou WinBoard (ou algum outro programa de xadrez que pode copiar uma posição de xadrez na notação FEN padrão para a área de transferência) e deseja copiar sua posição atual de xadrez para scidCommunity, a maneira mais rápida e fácil é selecionar <b>Copiar Posição</b> no menu Arquivo no XBoard/WinBoard, então <b>Colar placa inicial</b> no menu Editar em comunidade scid.
  }
  {
    Em um <a Searches Header>pesquisa de cabeçalho</a>, os nomes dos jogadores/evento/site/rodada não diferenciam maiúsculas de minúsculas e correspondem a qualquer lugar do nome. Você pode optar por fazer uma pesquisa curinga com distinção entre maiúsculas e minúsculas (onde "?" = qualquer caractere único e "*" = zero ou mais caracteres) inserindo o texto de pesquisa "entre aspas". Por exemplo, digite "*BEL" (com aspas) no campo do site para encontrar todos os jogos disputados na Bélgica, mas não em Belgrado.
  }
  {
    Se você deseja corrigir um movimento em um jogo sem perder todos os movimentos executados depois dele, abra a janela <a Import>Importar</a>, pressione o botão <b>Colar jogo atual</b>, edite o movimento incorreto e pressione <b>Importar</b>.
  }
  {
    Se você tiver um arquivo de classificação ECO carregado, você pode ir para a posição classificada mais profunda no jogo atual com <b>Identificar abertura </b> no menu <b>Jogo </b> (atalho: Ctrl+Shift+D).
  }
  {
    Mantenha-se atualizado com os jogos mais recentes de todo o mundo usando <b> Baixar TWIC Games </b> no menu <b> Ferramentas </b>. Ele baixa e abre automaticamente o PGN semanal mais recente de <b>The Week In Chess</b>.
  }
  {
    Se você quiser verificar o tamanho de um arquivo ou a data da última modificação antes de abri-lo, use o <a Finder>localizador de arquivos </a> para abri-lo.
  }
  {
    Um <a OpReport>relatório de abertura</a> é ótimo para aprender mais sobre uma posição específica. Você pode ver quão bem ele pontua, se leva a empates curtos frequentes e temas posicionais comuns.
  }
  {
    Você pode adicionar os símbolos de anotação mais comuns (!, !?, +=, etc) ao movimento ou posição atual com atalhos de teclado sem precisar usar o <a Comment>editor de comentários</a> - por exemplo, digite "!" em seguida, a tecla Return para adicionar um "!" símbolo de anotação. Consulte a página de ajuda <a Moves>Inserindo movimentos de xadrez </a> para obter detalhes.
  }
  {
    Se você estiver navegando por variantes em um banco de dados com o <a Tree>árvore</a>, você pode ter uma visão geral útil de quão bem a abertura atual está pontuando recentemente e entre jogadores de alto rating abrindo a janela Estatísticas (atalho: Ctrl+I).
  }
  {
    Depois de um <a Searches>procurar</a>, você pode navegar facilmente por todos os jogos correspondentes mantendo pressionado <b>Ctrl</b> e pressionando o <b>Acima</b> ou <b>Abaixo</b> tecla para carregar o anterior ou o próximo <a Searches Filter>filtro</a> jogo.
  }
  {
    O Windows pode ser encaixado marcando a entrada relevante no menu de opções. As guias podem ser arrastadas e soltas de um bloco de notas para outro e dispostas clicando com o botão direito no widget da guia.
  }
}
