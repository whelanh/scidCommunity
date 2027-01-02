

# Text for menu names and status bar help messages in English.
# Part of Scid (Shane's Chess Information Database).
#
# Instructions for adding a new language:
#
# (1) Choose a letter code for the language. Currently assigned codes are:
#      E=English, D=Deutsch, F=Francais, S=Spanish, B=Brasil Portuguese,
#      P=Polish, N=Nederlands, W=Swedish, O=Norsk, C=Czech, H=Hungarian,
#      Y=Serbian.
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

proc setLanguage_E {} {

# File menu:
menuText E File "File" 0
menuText E FileNew "New..." 0 {Create a new Scid database}
menuText E FileOpen "Open..." 0 {Open an existing Scid database}
menuText E FileClose "Close" 0 {Close the active Scid database}
menuText E FileFinder "Finder" 0 {Open the File Finder window}
menuText E FileBookmarks "Bookmarks" 0 {Bookmarks menu}
menuText E FileBookmarksAdd "Add Bookmark" 0 \
  {Bookmark the current database game and position}
menuText E FileBookmarksFile "File Bookmark" 0 \
  {File a bookmark for the current game and position}
menuText E FileBookmarksEdit "Edit Bookmarks..." 0 \
  {Edit the bookmarks menus}
menuText E FileBookmarksList "Display Folders as Single List" 0 \
  {Display bookmark folders as a single list, not submenus}
menuText E FileBookmarksSub "Display Folders as Submenus" 0 \
  {Display bookmark folders as submenus, not a single list}
menuText E FileMaint "Maintenance" 0 {Scid database maintenance tools}
menuText E FileMaintWin "Maintenance Window" 0 \
  {Open/close the Scid database maintenance window}
menuText E FileMaintCompact "Compact Database..." 0 \
  {Compact database files, removing deleted games and unused names}
menuText E FileMaintClass "ECO-Classify Games..." 2 \
  {Recompute the ECO code of all games}
menuText E FileMaintSort "Sort Database..." 0 \
  {Sort all games in the database}
menuText E FileMaintDelete "Delete Twin Games..." 0 \
  {Find twin games and set them to be deleted}
menuText E FileMaintTwin "Twin Checker Window" 0 \
  {Open/update the Twin checker window}
menuText E FileMaintName "Name Spelling" 0 {Name editing and spelling tools}
menuText E FileMaintNameEditor "Name Editor" 0 \
  {Open/close the name editor window}
menuText E FileMaintNamePlayer "Spellcheck Player Names..." 11 \
  {Spellcheck player names using the spellcheck file}
menuText E FileMaintNameEvent "Spellcheck Event Names..." 11 \
  {Spellcheck event names using the spellcheck file}
menuText E FileMaintNameSite "Spellcheck Site Names..." 11 \
  {Spellcheck site names using the spellcheck file}
menuText E FileMaintNameRound "Spellcheck Round Names..." 11 \
  {Spellcheck round names using the spellcheck file}
menuText E FileReadOnly "Read-only..." 0 \
  {Treat the current database as read-only, preventing changes}
menuText E FileSwitch "Switch to Database" 0 \
  {Switch to a different opened database}
menuText E FileOpenLichessTournament "Open Lichess Tournament" 0 {Download and open live Lichess tournament broadcast games}
menuText E FileImportLichess "Import my Lichess" 0 {Import games from your Lichess account}
menuText E FileImportChessCom "Import my chess.com" 0 {Import games from your chess.com account}
menuText E FileExit "Exit" 1 {Exit Scid}
menuText E FileMaintFixBase "Repair base" 0 {Try to repair a corrupted base}

# Edit menu:
menuText E Edit "Edit" 0
menuText E EditAdd "Add Variation" 0 {Add a variation at this move in the game}
menuText E EditDelete "Delete Variation" 0 {Delete a variation for this move}
menuText E EditFirst "Make First Variation" 5 \
  {Promote a variation to be first in the list}
menuText E EditMain "Promote Variation to Main Line" 21 \
  {Promote a variation to be the main line}
menuText E EditStrip "Strip" 3 {Strip comments or variations from this game}
menuText E EditUndo "Undo" 0 {Undo last game change}
menuText E EditRedo "Redo" 0 {Redo last game change}
menuText E EditStripComments "Comments" 0 \
  {Strip all comments and annotations from this game}
menuText E EditStripCommentsNotAnnos "Comments, not annotations" 14 \
  {Strip comments but keep annotations (NAGs) from this game}
menuText E EditStripVars "Variations" 0 {Strip all variations from this game}
menuText E EditStripAll "Comments and Variations" 0 \
  {Strip all comments, annotations and variations from this game}
menuText E EditStripBegin "Moves from the beginning" 1 \
  {Strip moves from the beginning of the game}
menuText E EditStripEnd "Moves to the end" 0 \
  {Strip moves to the end of the game}
menuText E EditReset "Empty Clipbase" 0 \
  {Reset the clipbase to be completely empty}
menuText E EditCopy "Copy This Game to Clipbase" 0 \
  {Copy this game to the Clipbase database}
menuText E EditPaste "Paste Last Clipbase Game" 0 \
  {Paste the active Clipbase game here}
menuText E EditPastePGN "Paste Clipboard text as PGN game..." 18 \
  {Interpret the clipboard text as a game in PGN notation and paste it here}
menuText E EditNullMove "Null Move" 0 {Insert a null move (skip a move)}
menuText E EditSetup "Set Up Start Board..." 0 \
  {Set the start position for this game}
menuText E EditCopyBoard "Copy Position" 6 \
  {Copy the current board in FEN notation to the text selection (clipboard)}
menuText E EditPasteBoard "Paste Start Board" 12 \
  {Set the start board from the current text selection (clipboard)}
menuText E ConfigureScid "Preferences..." 0 {Configure all options for SCID}

# Game menu:
menuText E Game "Game" 0
menuText E GameNew "New Game" 0 {Reset to an empty game}
menuText E GameFirst "Load First Game" 5 {Load the first filtered game}
menuText E GamePrev "Load Previous Game" 5 {Load the previous filtered game}
menuText E GameReload "Re-Load Current Game" 3 \
  {Reload this game, discarding any changes made}
menuText E GameNext "Load Next Game" 7 {Load the next filtered game}
menuText E GameLast "Load Last Game" 8 {Load the last filtered game}
menuText E GameRandom "Load Random Game" 8 {Load a random filtered game}
menuText E GameNumber "Load Game Number..." 5 \
  {Load a game by entering its number}
menuText E GameReplace "Save: Replace game..." 6 \
  {Save this game, replacing the old version}
menuText E GameAdd "Save: Add New Game..." 6 \
  {Save this game as a new game in the database}
menuText E GameDelete "Delete Game" 0 {Toggle delete flag of the current game}
menuText E GameDeepest "Identify Opening" 0 \
  {Goto the deepest game position listed in the ECO book}
menuText E GameGotoMove "Goto Move Number..." 5 \
  {Go to a specified move number in the current game}
menuText E GameNovelty "Find Novelty..." 7 \
  {Find the first move of this game that has not played before}
menuText E PlayTournament "Play Tournament..." 0 \
    {Play an engine tournament}

# Search Menu:
menuText E Search "Search" 0
menuText E SearchQuickFind "Quick Find..." 0 {Search commands, windows, databases, openings, engines, preferences and help}
menuText E SearchReset "Reset Filter" 0 {Reset the filter so all games are included}
menuText E SearchResetAll "Reset Filters in All Open Databases" 0 {Include every game in each open database's filter}
menuText E SearchNegate "Negate Filter" 0 {Negate the filter to only include excluded games}
menuText E SearchCurrent "Current Board..." 0 {Search for the current board position}
menuText E SearchHeader "Header..." 0 {Search by Header (player, event, etc) information}
menuText E SearchMaterial "Material/Pattern..." 0 {Search for material or board patterns}
menuText E SearchMoves "Moves..." 0 {Search for a sequence of moves in the main line}
menuText E SearchCQL "CQL..." 0 {Search with a Chess Query Language query}
menuText E SearchComments "Search Comments..." 0 {Search the comments of the games in the current filter}
menuText E SearchUsing "Using Search File..." 0 {Search using a SearchOptions file}

# Windows menu:
menuText E Windows "Windows" 0
menuText E WindowsComment "Comment Editor" 0 {Open/close the comment editor}
menuText E WindowsGList "Game List" 0 {Open/close the game list window}
menuText E WindowsPGN "PGN Window" 0 \
  {Open/close the PGN (game notation) window}
menuText E WindowsPList "Player Finder" 2 {Open/close the player finder}
menuText E WindowsTmt "Tournament Finder" 2 {Open/close the tournament finder}
menuText E WindowsSwitcher "Database switcher" 0 \
  {Open/close the Database Switcher window}
menuText E WindowsMaint "Maintenance Window" 0 \
  {Open/close the Maintenance window}
menuText E WindowsECO "ECO Browser" 0 {Open/close the ECO Browser window}
menuText E WindowsStats "Statistics Window" 0 \
  {Open/close the filter statistics window}
menuText E WindowsTree "Tree Window" 0 {Open/close the Tree window}
menuText E WindowsBook "Book Window" 0 {Open/close the Book window}
menuText E WindowsCorrChess "Correspondence Window" 0 {Open/close the Correspondence window}
menuText E WindowsGraph "Analysis Graph" 0 {Open the Graph window with moves' times and evaluations}
menuText E WindowsWebInterface "Web Interface" 0 {Start the web interface and open it in your web browser (it serves your bases folder and recently used databases)}
menuText E WindowsWebStop "Stop Web Interface" 1 {Stop the web interface}
menuText E WindowsPresentationBoard "Presentation Board" 0 {Open/close a board-only window that follows the main board, for a projector or a second screen}
menuText E WindowsPresentationFreeze "Freeze Presentation Board" 0 {Stop/resume the presentation board, so the game can be navigated without the audience seeing it}
translate E PresentationFrozen {Frozen - the presentation board is not following}

menuText E WindowsEPD "EPD Window..." 0 {Open an EPD (position file) editor window}

# EPD window:
translate E EpdPasteAnal {Paste Analysis}
translate E EpdSortOpcodes {Sort Opcodes}
translate E EpdAddPosition {Add Position}
translate E EpdFindPos {Find Position in Game}
translate E EpdAnalPosition {Analyze Positions...}
translate E EpdStripOpcodes {Strip Opcodes...}
translate E EpdAnnotateTime {Seconds per position}
translate E EpdCountBestMoves {Count best moves}
translate E EpdSaveLog {Save results to file}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate E EpdAnalysisTitle {EPD analysis}
translate E EpdAnalysisRunning {Another EPD analysis is already running.}
translate E EpdAnalysisMinTime {The analysis time must be at least 1 second.}
translate E EpdAnalysisStartFailed {Failed to start analysis engine: %s}
translate E EpdAnalysisError {EPD analysis error: %s}
translate E EpdAnalysisStopped {Analysis stopped.}
translate E EpdAnalysisStopping {Stopping...}
translate E EpdEngineNotStarted {the engine did not start the search}
translate E EpdEngineNoResult {the engine returned no result}
translate E EpdSearchAlreadyRunning {a search is already running}
translate E EpdNoEngineConfigured {no engine is configured}
translate E EpdOnlyUci {Only UCI engines supported}
translate E EpdEngineDisconnected {the engine disconnected}
translate E EpdEngineNoAnswer {the engine did not answer}
translate E EpdDontSave {Don't Save}
translate E EpdReadOnly {read-only}
translate E EpdAltered {altered}
translate E EpdNoMoves {no moves}
translate E positions {positions}
translate E EpdDeleteRow {Delete row}
translate E EpdCloseWarning {This EPD file has been altered.\nDo you wish to save it?}
translate E EpdDeletePosition {Delete Position}
translate E EpdCopyRecord {Copy Record}
translate E EpdPasteRecord {Paste Record}

# Tools menu:
menuText E Tools "Tools" 0
menuText E ToolsConfigureEngines "Configure Engines" 10 {Manage engines' configuration}
menuText E ToolsEngineWindow "Engine Window..." 0 {Open a chess engine window}
menuText E ToolsCross "Crosstable" 0 {Show tournament crosstable for this game}
menuText E ToolsFilterGraph "Rel. Filter Graph" 12 {Open/close the filter graph window for relative values}
menuText E ToolsAbsFilterGraph "Abs. Filter Graph" 7 {Open/close the filter graph window for absolute values}
menuText E ToolsOpReport "Opening Report" 0 {Generate an opening report for the current position}
menuText E ToolsOpenBaseAsTree "Open base as tree..." 0   {Open a base and use it in Tree window}
menuText E ToolsOpenRecentBaseAsTree "Open recent base as tree" 0   {Open a recent base and use it in Tree window}
menuText E ToolsTracker "Piece Tracker"  6 {Open the Piece Tracker window}
menuText E ToolsTraining "Training"  0 {Training tools (tactics, openings,...) }
menuText E ToolsPlayVsEngine "Play versus Engine"  0 {Play a game against a chess engine}
menuText E ToolsTrainOpenings "Openings"  0 {Train with a repertoire}
menuText E ToolsTrainTactics "Tactics"  0 {Solve tactics}
menuText E ToolsTrainFindBestMove "Find best move"  0 {Find best move}
menuText E ToolsTrainFics "Play on FICS"  0 {Play on freechess.org}
menuText E ToolsEngineTournament "Engine tournament"  0 {Start a tournament between chess engines}
menuText E ToolsTimeAnalysis "Time Analysis" 0 {Show clock time graph for the current game}
menuText E ToolsBookTuning "Book tuning" 0 {Book tuning}
menuText E ToolsCtgConvert "Convert CTG to OBR..." 0 {Convert a ChessBase CTG book to an OpenBook Rich (.obr) book}
menuText E ToolsOpeningBuilder "Opening Builder..." 0 {Add to the open game, from the board position, the repertoire lines to study}
menuText E ToolsRapidAnnotate "Annotate from score graph" 0 {Write the engine score graph's evaluations and annotations into the current game (Ctrl+Shift+A)}
menuText E ToolsDownloadTWIC "Download TWIC Games" 0 {Download the latest The Week In Chess (TWIC) games}
menuText E ToolsConnectHardware "Connect Hardware..." 8 {How to connect an electronic chess board (e-board)}

menuText E ToolsPInfo "Player Information"  0 \
  {Open/update the Player Information window}
menuText E ToolsPlayerReport "Player Report..." 3 \
  {Generate a player report}
menuText E ToolsRating "Rating Graph" 0 \
  {Graph the rating history of the current game players}
menuText E ToolsExpCurrent "Export Current Game" 8 \
  {Write current game to a text file}
menuText E ToolsExpCurrentPGN "Export Game to PGN File..." 15 \
  {Write current game to a PGN file}
menuText E ToolsExpCurrentHTML "Export Game to HTML File..." 15 \
  {Write current game to a HTML file}
menuText E ToolsExpCurrentHTMLJS "Export Game to HTML and JavaScript File..." 15 {Write current game to a HTML and JavaScript file}
menuText E ToolsExpCurrentRTF "Export Game to RTF File..." 15 \
  {Write current game to an RTF file preserving comment formatting}
menuText E ToolsExpFilter "Export All Filter Games" 1 \
  {Write all filtered games to a text file}
menuText E ToolsExpFilterPGN "Export Filter to PGN File..." 17 \
  {Write all filtered games to a PGN file}
menuText E ToolsExpFilterHTML "Export Filter to HTML File..." 17 \
  {Write all filtered games to a HTML file}
menuText E ToolsExpFilterHTMLJS "Export Filter to HTML and JavaScript File..." 17 {Write all filtered games to a HTML and JavaScript file}
menuText E ToolsExpFilterRTF "Export Filter to RTF File..." 17 \
  {Write all filtered games to an RTF file preserving comment formatting}
menuText E ToolsExpFilterCB "Export Filter to ChessBase..." 17 \
  {Write all filtered games to a new ChessBase database}
menuText E ToolsImportOne "Import One PGN Game..." 0 \
  {Import a game from PGN text}
menuText E ToolsImportFile "Import Games from PGN/ChessBase Files..." 7 {Import games from PGN files or ChessBase databases}
menuText E ToolsImportExportFolder "Import/Export a Folder of Databases..." 0 \
  {Turn each PGN and ChessBase file in a folder into a Scid database, or each Scid database into a ChessBase one}
menuText E DbImportLumbra "Import Lumbra Gigabase" 7 {Import Lumbra's Gigabase into a new or an open database, skipping games it already has}
menuText E DbImportAjedrezCorr "Import Ajedrez Correspondence" 8 {Download the Ajedrez Data correspondence games into a new or an open database, skipping games it already has}
menuText E DbImportAjedrezOTB "Import Ajedrez OTB" 16 {Download the Ajedrez Data over-the-board games into a new or an open database, skipping games it already has}
menuText E DbImportMillionBase "Import MillionBase" 7 {Download MillionBase 3.45 into a new or an open database, skipping games it already has}
menuText E ToolsDownloadManager "Download Manager..." 0 {Download engines, cloud engines, databases, and studies}
menuText E FileImportRTF "Import RTF Game..." 0 \
  {Import a game from an RTF file created by scidCommunity}
menuText E ToolsStartEngine1 "Start engine 1" 13  {Start engine 1}
menuText E ToolsStartEngine2 "Start engine 2" 13  {Start engine 2}
menuText E ToolsCaptureBoard "Capture Current Board..." 5  {Save the current board as an image.}

# Play menu
menuText E Play "Play" 0
menuText E LichessPuzzles "Lichess Puzzles" 0 {Solve Lichess puzzles interactively}
menuText E Woodpecker "Woodpecker Method" 0 {Train tactics in cycles: the same set, faster each time}

# --- Correspondence Chess
menuText E CCResign "Resign" 1 {Resign (not via eMail)}
menuText E CCClaimDraw "Claim Draw" 6 {Send move and claim a draw (not via eMail)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText E Options "Options" 0
menuText E OptionsBoardGraphics "Squares..." 0 {Select textures for squares}
translate E OptionsBGW {Select texture for squares}
translate E OptionsBoardGraphicsText {Select graphic files for white and black squares:}
menuText E OptionsBoardNames "My Player Names..." 0 {Edit my player names}
menuText E OptionsExport "Exporting" 0 {Change text export options}
menuText E OptionsExportPGNText "PGN file text" 0
menuText E OptionsExportHTMLText "HTML file text" 0
menuText E OptionsFonts "Fonts" 0 {Change fonts}
menuText E OptionsFontsRegular "Regular" 0 {Change the regular font}
menuText E OptionsFontsMenu "Menu" 0 {Change the menu font}
menuText E OptionsFontsSmall "Small" 0 {Change the small font}
menuText E OptionsFontsTiny "Tiny" 0 {Change the tiny font}
menuText E OptionsFontsFixed "Fixed" 0 {Change the fixed-width font}
menuText E OptionsGInfo "Game Information" 0 {Game information options}
menuText E OptionsLanguage "Language" 0 {Select menu language}
menuText E OptionsMovesTranslatePieces "Translate pieces" 0 {Translate first letter of pieces}
menuText E OptionsMovesHighlightLastMove "Highlight last move" 0 {Highlight last move}
menuText E OptionsMovesHighlightLastMoveDisplay "Show Square" 0 {Display last move Highlight}
menuText E OptionsMovesHighlightLastMoveWidth "Width" 0 {Thickness of line}
menuText E OptionsMovesHighlightLastMoveColor "Color" 0 {Color of line}
menuText E OptionsMovesHighlightLastMoveArrow "Show Arrow" 0 {Show a Arrow with Highlight}
menuText E OptionsMovesHighlightLastMoveNag "Show annotation symbols" 0
menuText E OptionsMovesHighlightLastMoveEval "Show evaluation symbols" 0
menuText E OptionsMoves "Moves" 0 {Move entry options}
menuText E OptionsGamelist "Game list" 0 {Game list options}
menuText E OptionsMovesAnimate "Animation Time" 1 \
  {Set the amount of time used to animate moves}
menuText E OptionsMovesDelay "Autoplay Time Delay..." 1 \
  {Set the time delay for autoplay mode}
menuText E OptionsMovesCoord "Coordinate Move Entry" 0 \
  {Accept coordinate-style move entry (e.g. "g1f3")}
menuText E OptionsMovesSuggest "Show Suggested Move Squares" 0 \
   {Turn on/off highlighted squares when hovering over a piece}
menuText E OptionsShowVarPopup "Show variations window" 0 {Turn on/off the display of a variations window}
menuText E OptionsRepetitionAlert "Repetition alerts" 0 {How to announce a repeated position}
menuText E OptionsRepetitionOff "Off" 0 {Do not announce repetitions}
menuText E OptionsRepetitionBanner "Banner" 0 {Show a non-blocking banner that fades by itself}
menuText E OptionsRepetitionDialog "Pop-up dialog" 0 {Show a modal dialog that must be dismissed}
translate E RepetitionTwice {2-fold repetition}
translate E RepetitionThreefold {Draw - 3 Fold Repetition}
menuText E OptionsMovesSpace "Add spaces after move number" 0 {Add spaces after move number}
menuText E OptionsMovesEngineMoveNumbers "Move numbers in Engine Window" 0 {Show move numbers on the Engine Window's lines}
menuText E OptionsMovesLichess "Lichess/ChessBase Format For Annotations" 0 {Use Lichess/ChessBase format for square markers and arrows}
menuText E OptionsMovesKey "Keyboard Completion" 0 \
  {Turn on/off keyboard move auto-completion}
menuText E OptionsMovesShowVarArrows "Show Arrows for Game Variations" 0 {Turn on/off arrows showing moves in variations}
menuText E OptionsMovesShowEngineVariationArrows "Show multi-PV Engine Arrows" 0 {Turn on/off arrows showing engine PV lines in multiPV mode}
menuText E OptionsMovesGlossOfDanger "Color Coded Gloss of Danger" 0 {Turn on/off color coded gloss of danger}
translate E OptionsGlistWheelRows {Rows per wheel notch}
translate E OptionsMovesTreeDepth {Default Tree Window Plies}
translate E OptionsMovesEnginePvLength {Engine PV display length}
translate E OptionsMovesEngineHistory {Show engine search history}
menuText E OptionsNumbers "Number Format" 0 {Select the number format}
menuText E OptionsTheme "Theme" 0 {Change look of interface}
menuText E OptionsWindows "Windows" 0 {Window options}
menuText E OptionsSounds "Sounds" 2 {Configure move announcement sounds}
menuText E OptionsResources "Resources..." 0 {Choose resource files and folders}
menuText E OptionsWindowsDock "Dock windows" 0 {Dock windows (needs restart)}
menuText E OptionsQuickFindBar "Show Quick Find Bar" 5 {Show or hide the Quick Find search bar at the top of the main window}
menuText E OptionsWindowsSaveLayout "Save layout" 0 {Save layout}
menuText E OptionsWindowsRestoreLayout "Restore layout" 0 {Restore layout}
menuText E OptionsResetGeometry "Reset Window Geometry" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText E OptionsLayoutDefault "1 (default)" 0
menuText E OptionsWindowsShowGameInfo "Show game info" 0 {Show game info}
menuText E OptionsWindowsAutoLoadLayout "Auto load first layout" 0 {Auto load first layout at startup}
menuText E OptionsECO "ECO File" 7 {Load the ECO classification file}
menuText E OptionsSpell "Spellcheck File" 11 \
  {Load the Scid spellcheck file}
menuText E OptionsTable "Tablebase Directory" 10 \
  {Select a tablebase file; all tablebases in its directory will be used}
menuText E OptionsRecent "Recent Files" 0 {Change the number of recent files displayed in the File menu}
menuText E OptionsBooksDir "Books directory" 0 {Sets the opening books directory}
menuText E OptionsTacticsBasesDir "Bases directory" 0 {Sets the tactics (training) bases directory}
menuText E OptionsPhotosDir "Photos directory" 0 {Sets the photos bases directory}
menuText E OptionsThemeDir "Theme(s) File"  0 { Load a GUI theme package file }
translate E OptionsThemeOmarchy {Follow Omarchy theme}
menuText E OptionsSave "Save Options" 0 "Save all settable options to the file $::optionsFile"
menuText E OptionsAutoSave "Auto-Save Options on Exit" 0 \
  {Auto-save all options when exiting Scid}

# Help menu:
menuText E Help "Help" 0
menuText E HelpContents "Contents" 0 {Show the help contents page}
menuText E HelpIndex "Index" 0 {Show the help index page}
menuText E HelpGuide "Quick Guide" 0 {Show the quick guide help page}
menuText E HelpHints "Hints" 0 {Show the hints help page}
menuText E HelpContact "Contact Info" 1 {Show the contact information help page}
menuText E HelpTip "Tip of the Day" 0 {Show a useful Scid tip}
menuText E HelpStartup "Startup Window" 0 {Show the startup window}
menuText E HelpAbout "About" 0 {Information about ScidCommunity}
menuText E UpdateCheck "Check for Updates" 0 {Check for a new version of scidCommunity}
translate E UpdateChecking "Checking for updates..."
translate E UpdateUpToDate "You are running the latest version of scidCommunity (%s)."
translate E UpdateAvailable "A new version of scidCommunity is available: %s\n\nYou are currently running %s."
translate E UpdateDownloadInstall "Download & Install"
translate E UpdateViewRelease "View Release Notes"
translate E UpdateNotNow "Not Now"
translate E UpdateCheckFailed "scidCommunity could not check for updates. Please check your internet connection and try again."
translate E UpdateInstallConfirm "scidCommunity %s will be downloaded and installed.\n\nscidCommunity will close when the download finishes, then run the installer."
translate E UpdateDownloading "Downloading scidCommunity %s..."
translate E UpdateDownloaded "Downloaded %s"
translate E UpdateDownloadFailed "Downloading the update failed. Please try again later."

# Toolbar tooltips:
menuText E RotateBoard "Rotate board" 0 {Rotate board}

# Game info box popup menu:
menuText E GInfoHideNext "Hide Next Move" 0
menuText E GInfoMaterial "Show Material Values" 0
menuText E GInfoFEN "Show FEN" 5
menuText E GInfoMarks "Show Colored Squares and Arrows" 5
menuText E GInfoWrap "Wrap Long Lines" 0
menuText E GInfoFullComment "Show Full Comment" 10
menuText E GInfoPhotos "Show Photos" 5
menuText E GInfoTBNothing "Tablebases: Nothing" 12
menuText E GInfoTBResult "Tablebases: Result Only" 12
menuText E GInfoTBAll "Tablebases: Result and Best Moves" 19
menuText E GInfoDelete "(Un)Delete This Game" 4
menuText E GInfoMark "(Un)Mark This Game" 4
menuText E GInfoInformant "Configure informant values" 0

# General buttons:
translate E QuickFindShortcutHint {Ctrl+K}
translate E QuickFindCatAll {All}
translate E QuickFindCatCmd {Commands}
translate E QuickFindCatWin {Windows}
translate E QuickFindCatDb {Databases}
translate E QuickFindCatChess {Games & ECO}
translate E QuickFindCatPlay {Play & Engines}
translate E QuickFindCatPref {Preferences}
translate E QuickFindCatHelp {Help}
translate E QuickFindSecCmd {Commands & Menus}
translate E QuickFindSecWin {Windows & Panes}
translate E QuickFindSecDb {Databases, Files & Bookmarks}
translate E QuickFindSecChess {Games, Players & Openings (ECO)}
translate E QuickFindSecPlay {Engines, Play & Training}
translate E QuickFindSecPref {Preferences}
translate E QuickFindSecHelp {Help}
translate E QuickFindPrefixCmd {> Commands}
translate E QuickFindPrefixWin {win: Windows}
translate E QuickFindPrefixDb {db: Databases}
translate E QuickFindPrefixEco {eco: Openings}
translate E QuickFindPrefixPlayer {player: Players}
translate E QuickFindPrefixGame {game: Games}
translate E QuickFindPrefixEng {eng: Engines}
translate E QuickFindPrefixPref {pref: Preferences}
translate E QuickFindPrefixHelp {? Help}
translate E QuickFindViewList {List}
translate E QuickFindViewGrid {Grid}
translate E QuickFindShowMore {Show more (+%d)}
translate E QuickFindShowLess {Show less}
translate E QuickFindSuggested {Suggested}
translate E QuickFindScopedPrefixes {Scoped Prefixes}
translate E QuickFindRecentSearches {Recent Searches}
translate E QuickFindClearHistory {Clear}
translate E QuickFindNoHistory {No recent searches}
translate E QuickFindNoResults {No matching items}
translate E QuickFindCountAll {%d results}
translate E QuickFindCountTop {Top %d of %d}
translate E QuickFindEmptyHint {No matches found. Try another keyword or switch category.}
translate E QuickFindFooterHint {↑↓ Navigate · Enter Open · Tab Filter · Esc Close}
translate E QuickFindBadgeOpen {Open}
translate E QuickFindFocusWindow {Focus or show}
translate E QuickFindOpenWindow {Open window}
translate E QuickFindActive {Active}
translate E QuickFindSearchGamesFmt {Search Games in Current Database: %s}
translate E QuickFindSearchGamesSub {Filter current database & open Game List}
translate E QuickFindUciEngine {UCI Engine · Start analysis}
translate E QuickFindReasonPlayMode {Play mode}
translate E QuickFindReasonNotRunning {Not running}
translate E QuickFindReasonClipbase {Clipbase}
translate E QuickFindReasonReadOnly {Read-only}
translate E QuickFindReasonNoGame {No game loaded}
translate E QuickFindReasonEmptyDb {Empty database}
translate E QuickFindReasonUnavailable {Unavailable}

translate E LichessOpenExplore {Lichess OpenExplore}
translate E LichessTitle {Lichess Opening Explorer}
translate E LichessApiTokenReq {Lichess API Token (required):}
translate E LichessDatabase {Database:}
translate E LichessMasters {Masters}
translate E LichessGames {Lichess Games}
translate E LichessPlayer {Player}
translate E LichessNumMoves {Number of moves:}
translate E LichessTopGames {Top games:}
translate E LichessRecentGames {Recent games:}
translate E LichessSinceYear {Since year:}
translate E LichessUntilYear {Until year:}
translate E LichessSinceMonth {Since (YYYY-MM):}
translate E LichessUntilMonth {Until (YYYY-MM):}
translate E LichessTimeControls {Time Controls}
translate E LichessRatingGroups {Rating Groups}
translate E LichessPlayerName {Player username:}
translate E LichessPlayerColor {Player color:}
translate E LichessWhite {White}
translate E LichessBlack {Black}
translate E LichessGameModes {Game Modes}
translate E LichessRated {Rated}
translate E LichessCasual {Casual}
translate E LichessTokenRequired {A Lichess API token is required.\n\nAs of March 2026, Lichess requires an API token to access the Opening Explorer. Please enter your token in the "Lichess API Token" field above.\n\nYou can create a token at: https://lichess.org/account/oauth/token}
translate E LichessPlayerRequired {Please enter a Lichess username for the Player database.}
translate E LichessQuerying {Querying Lichess Opening Explorer...}
translate E LichessFailedQuery {Failed to query Lichess Opening Explorer:\n%s}
translate E LichessPositionNotFound {Position not found in the %s database.\n\nThe API returned:\n%s}
translate E LichessResultsTitle {Lichess Opening Explorer - %s Database}
translate E LichessSummaryInfo {Total: %s games  |  White wins: %s (%s%%)  |  Draws: %s (%s%%)  |  Black wins: %s (%s%%)}
translate E LichessNoGamesFound {No games found for this position.}
translate E LichessMoves {Moves:}
translate E LichessColMove {Move}
translate E LichessColWhite {White}
translate E LichessColDraws {Draws}
translate E LichessColBlack {Black}
translate E LichessColTotal {Total}
translate E LichessColWinPct {Win%}
translate E LichessColAvgRating {Avg Rating}
translate E LichessColECO {ECO}
translate E LichessColOpening {Opening}
translate E LichessTopGamesTitle {Top Games:}
translate E LichessRecentGamesTitle {Recent Games:}
translate E LichessColWinner {Winner}
translate E LichessColWhiteRating {W.Rating}
translate E LichessColBlackRating {B.Rating}
translate E LichessColDate {Date}
translate E LichessLoadGameConfirm {Load game %s vs %s (ID: %s) into the clipbase?}
translate E LichessLoadGameTitle {Load Game}
translate E LichessFetchGameFailed {Failed to fetch game %s:\n%s}
translate E LichessGameNotFound {Game %s not found on Lichess.}
translate E LichessImportFailed {Failed to import game:\n%s}
translate E LichessGameLoaded {Game loaded into clipbase successfully.}

# Lichess Puzzles
translate E LichessPuzzlesTitle {Lichess Puzzles}
translate E LichessPuzzlesDailyTitle {Daily Puzzle}
translate E LichessPuzzlesQuerying {Querying Lichess puzzles...}
translate E LichessPuzzlesFailed {Failed to query Lichess puzzles:\n%s}
translate E LichessPuzzlesParseError {Failed to parse puzzle data}
translate E LichessPuzzlesLoadError {Failed to load puzzle position}
translate E LichessPuzzlesSolve {Your turn! Find the best move.}
translate E LichessPuzzlesCorrect {Good move!}
translate E LichessPuzzlesWrong {That's not the move -- try something else.}
translate E LichessPuzzlesBestMove {Best move!  Keep going...}
translate E LichessPuzzlesSolved {Puzzle solved! Congratulations!}
translate E LichessPuzzlesPlaying {Solving puzzle...}
translate E LichessPuzzlesStop {Stop}
translate E LichessPuzzlesNew {New Puzzle}
translate E LichessPuzzlesHint {Get a Hint}
translate E LichessPuzzlesViewSolution {View Solution}
translate E LichessPuzzlesHintMsg {Look at the piece on %s.}
translate E LichessPuzzlesSolutionMsg {Solution:\n%s}
translate E LichessPuzzlesDifficulty {Difficulty:}
translate E LichessPuzzlesDiffEasiest {Easiest}
translate E LichessPuzzlesDiffEasier {Easier}
translate E LichessPuzzlesDiffNormal {Normal}
translate E LichessPuzzlesDiffHarder {Harder}
translate E LichessPuzzlesDiffHardest {Hardest}
translate E LichessPuzzlesColor {Play as:}
translate E LichessPuzzlesNextColor {Next puzzle color:}
translate E LichessPuzzlesSideToMove {Side to move}
translate E LichessPuzzlesSolvedTitle {Puzzle Solved!}
translate E LichessPuzzlesTheme {Theme:}
translate E LichessPuzzlesMix {Healthy mix}
translate E LichessPuzzlesId {Puzzle ID}
translate E LichessPuzzlesPlays {Plays}
translate E LichessPuzzlesThemes {Themes}
translate E LichessPuzzlesPerf {Type}
translate E LichessPuzzlesClock {Clock}
translate E LichessPuzzlesRated {Rated}
translate E LichessPuzzlesGame {Game}
translate E LichessPuzzlesNoNew {No new puzzles found for these settings.\n\nTry changing the theme, difficulty, or puzzle color.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate E ObuilderTitle {Opening Builder}
translate E ObuilderIntro {Adds to the open game, from the board position, the essential lines to study. A database of games gives the moves: yours are the ones strong players choose, the opponent's the ones you are likely to meet. The engine evaluations of the Lichess cloud check them and judge where each line ends. The moves already in the game stay.}
translate E ObuilderRepertoire {Repertoire}
translate E ObuilderLevel {Coverage}
translate E ObuilderLevelTip {How many of the opponent's replies the file covers. It does not choose your moves: Your opponents' average Elo and the style do. Quick prep: a few lines to look over before a game. Club: the replies met most often. Tournament: a file to study and play from. Encyclopedic: the rare replies too. Each choice fills in the Advanced fields.}
translate E ObuilderLevelDesc_quick {Only the main replies, to look over before a game: up to %s lines, %s moves deep}
translate E ObuilderLevelDesc_club {The replies you will meet most often: up to %s lines, %s moves deep}
translate E ObuilderLevelDesc_tournament {Also the less common replies, so that few opponents can surprise you: up to %s lines, %s moves deep}
translate E ObuilderLevelDesc_encyclopedic {Nearly everything that is played, rare replies too: up to %s lines, %s moves deep}
translate E ObuilderLevel_quick {Quick prep}
translate E ObuilderLevel_club {Club}
translate E ObuilderLevel_tournament {Tournament}
translate E ObuilderLevel_encyclopedic {Encyclopedic}
translate E ObuilderCustom {Custom}
translate E ObuilderOppElo {Your opponents' average Elo}
translate E ObuilderOppEloHelp {Will you meet stronger players too? Raise the Coverage, not the Elo.}
translate E ObuilderOppEloTip {The average rating of the opponents you expect: for one event, that event's; otherwise that of the opponents of your last year. It decides both sides. Their replies are weighed on the recent games of opponents within 200 points of it; the fewer these are, the more the whole database counts. Your moves are the ones chosen by players of at least this rating (from 2400 up: of at least 2400, above that the games are too few). The file holds against stronger opponents too: they leave it less often than average ones. 0 = every opponent.}
translate E ObuilderStyle {Style of your moves}
translate E ObuilderStyle_main {Main lines}
translate E ObuilderStyleDesc_main {The moves strong players play most}
translate E ObuilderStyleTip_main {At each of your moves, the one played most often in the games where your side is rated at least your opponents' Elo (Advanced: Minimum Elo for my moves).}
translate E ObuilderStyle_trending {Trending}
translate E ObuilderStyleDesc_trending {What strong players choose most in recent years}
translate E ObuilderStyleTip_trending {The move with the highest share among the strong players' games of the last years (Advanced: Recent years).}
translate E ObuilderStyle_sidelines {Sidelines}
translate E ObuilderStyleDesc_sidelines {Less played but sound moves: they surprise the opponent}
translate E ObuilderStyleTip_sidelines {A move with 2-15 % of the games that is at least as good as the main move: by the cloud evaluation (within 0.3 of the best) when there is one, else a green or ! / !? book move, else a score corrected for the number of games and a performance as high.}
translate E ObuilderStyle_sharp {Sharp}
translate E ObuilderStyleDesc_sharp {Complex positions and decisive results}
translate E ObuilderStyleTip_sharp {Few draws and a score of at least 45 %; kings castled on opposite wings count in its favour.}
translate E ObuilderStyle_gambits {Gambits}
translate E ObuilderStyleDesc_gambits {Material given for initiative and development}
translate E ObuilderStyleTip_gambits {Along the most played continuation your side is at least a pawn down within a few half-moves; it must still score at least 42 % and, with the cloud evaluation, not be worse than about -0.7.}
translate E ObuilderStyle_solid {Solid}
translate E ObuilderStyleDesc_solid {Quiet positions, exchanges and little risk}
translate E ObuilderStyleTip_solid {Many draws, a score of at least 48 % and pieces exchanged within a few half-moves.}
translate E ObuilderStyleFallback {In %s positions the style found no move: Main lines was used there.}
translate E ObuilderSources {Sources}
translate E ObuilderDatabase {Reference database}
translate E ObuilderDatabaseTip {The games the statistics come from. The database of an open Tree window is chosen first.}
translate E ObuilderDatabaseHelp {Essential: every move and percentage comes from its games. The bigger and more recent, the better.}
translate E ObuilderBook {Book}
translate E ObuilderBookTip {An OpenBook Rich (.obr) book judges the moves: red and ? / ?! ones are never chosen, green and ! / !? ones count as sound for Sidelines. Any book, Polyglot (.bin) too, gives your last move of a line where the database has no games.}
translate E ObuilderNoBook {No book}
translate E ObuilderOtherBook {Other...}
translate E ObuilderNoBookHint {The games and the cloud evaluation decide alone. Best is a ChessBase .ctg book, which marks good and bad moves (Tools: Convert CTG to OBR); without one, Elo2400.bin comes with the program.}
translate E ObuilderObrHint {The moves it marks as bad are never chosen, those it marks as good count as sound sidelines.}
translate E ObuilderBinHint {Ends a line where the database has no games: Elo2400.bin with what players over 2400 chose. Best is a ChessBase .ctg book, which also marks good and bad moves: Tools: Convert CTG to OBR.}
translate E ObuilderBookMove {book}
translate E ObuilderCloudEval {Lichess cloud evaluation}
translate E ObuilderCloudEvalHelp {An engine's opinion on Sidelines, Gambits and the end of each line. The positions (FEN) are sent to lichess.org.}
translate E ObuilderCloudEvalTip {Free and without an account. Used for the quality of Sidelines and Gambits, an evaluation symbol at the end of each line, and your last move where the database has no games. Deep positions are often missing; without a network the file is built anyway.}
translate E ObuilderEvalDown {Lichess did not answer: the file was built without the cloud evaluation.}
translate E ObuilderEvalMove {cloud evaluation}
translate E ObuilderReplyStats {Write how often each reply is played}
translate E ObuilderReplyStatsHelp {Only where the opponent has more than one reply, for example: 3.Bc4 {Nf6 52%, Bc5 43% (52919 games)}}
translate E ObuilderReplyStatsTip {A comment before the replies tells you at a glance how often each is played. The numbers are those of the whole database on the day of the build, as in the Tree window; the order is that of the lines, first the replies most likely today from your opponents (see their Elo): one that has overtaken a reply played more in the past says "recently ahead of" it. Turn it off for a cleaner notation, for example if the file will go into a mask.}
translate E ObuilderAdvanced {Advanced}
translate E ObuilderOpt_pCutoff {Probability threshold}
translate E ObuilderOptHelp_pCutoff {An opponent's reply is included only if at least this share of the games from the starting position reaches it. Lower = bigger file.}
translate E ObuilderOptTip_pCutoff {The share counts only the opponent's choices: your own moves do not reduce it. Quick prep's value gives a few short lines, Tournament's a tournament player's file.}
translate E ObuilderOpt_minGames {Minimum games}
translate E ObuilderOptHelp_minGames {A reply played in fewer games does not enter: too few to tell a habit from chance.}
translate E ObuilderOptTip_minGames {Counted in the whole reference database. The most played reply is the exception: the line goes on with it down to the minimum games for your moves.}
translate E ObuilderOpt_minGamesMine {Minimum games for your moves}
translate E ObuilderOptHelp_minGamesMine {One of your moves is a candidate only if strong players have played it at least this many times. With fewer games a line stops.}
translate E ObuilderOptTip_minGamesMine {If no move reaches it among the strong players' games, all the games of the database are used.}
translate E ObuilderOpt_maxPly {Maximum depth}
translate E ObuilderOptHelp_maxPly {Half-moves beyond the starting position.}
translate E ObuilderOptTip_maxPly {A line that stops on your turn still gets your move at the end.}
translate E ObuilderOpt_maxLines {Maximum lines}
translate E ObuilderOptHelp_maxLines {A cap on the number of lines: the most probable ones are kept.}
translate E ObuilderOptTip_maxLines {The lines are grown from the most probable position first, so the cap cuts the rarest ones wherever they are.}
translate E ObuilderOpt_maxReplies {Replies per position}
translate E ObuilderOptHelp_maxReplies {How many opponent replies at most for each position.}
translate E ObuilderOptTip_maxReplies {The most played replies come first.}
translate E ObuilderOpt_myAlternatives {Your alternatives}
translate E ObuilderOptHelp_myAlternatives {Second choices for your side, next to your main move.}
translate E ObuilderOptTip_myAlternatives {0 = one move only. An alternative starts with its probability multiplied by the weight below, so its lines are shorter.}
translate E ObuilderOpt_altFactor {Weight of the alternatives}
translate E ObuilderOptHelp_altFactor {Between 0 and 1: the lower, the shorter the lines of your second choices.}
translate E ObuilderOptTip_altFactor {An alternative's probability is the position's probability times this weight.}
translate E ObuilderOpt_theoryElo {Minimum Elo for my moves}
translate E ObuilderOptHelp_theoryElo {Your moves are picked from the games of players rated at least this. 0 = your opponents' Elo.}
translate E ObuilderOptTip_theoryElo {With 0 it follows Your opponents' average Elo, up to 2400. Write a number to learn from stronger players than the ones you meet.}
translate E ObuilderOpt_trendYears {Recent years}
translate E ObuilderOptHelp_trendYears {How many recent years count as current, for the opponent's replies and for the Trending style.}
translate E ObuilderOptTip_trendYears {Counted back from the current year. Fashions change: a reply common twenty years ago may hardly be met today.}
translate E ObuilderOpt_modelGames {Model games}
translate E ObuilderOptHelp_modelGames {Ends every line with a game to learn from, won by your side (a draw where no win is worth much).}
translate E ObuilderOptTip_modelGames {Preferred are strong players, above all on your side and against an opponent not much weaker, and recent years. A lost game is never shown.}
translate E ObuilderOpt_extendMain {Continue lines}
translate E ObuilderOptHelp_extendMain {Below the threshold a line goes on with the most played reply instead of stopping.}
translate E ObuilderOpt_extendFloor {How far lines continue}
translate E ObuilderOptHelp_extendFloor {A line goes on below the threshold while its probability is at least this share of the threshold.}
translate E ObuilderOptTip_extendFloor {Rare lines start closer to it and end sooner than the main ones. Higher = shorter lines; 0 = up to the maximum depth.}
translate E ObuilderOptTip_extendMain {The threshold then decides where the file branches; the lines go on for a while, the more the more probable they are.}
translate E ObuilderCriticals {Add rare but dangerous replies}
translate E ObuilderCriticalsHelp {Traps, moves your natural answer does not handle, mistakes to punish: a short line, marked "Tricky" or "Mistake"}
translate E ObuilderCriticalsTip {A trap (who plays it scores above their rating), a reply where your natural answer fails, a reply with only one good answer, or a mistake worth punishing (a quick, not obvious win, or a sharp position). The last two need the cloud evaluation.}
translate E ObuilderCritTrap {Tricky: its players score %s Elo above their rating}
translate E ObuilderCritNatural {Tricky: the natural %s scores %s%%, %s %s%%}
translate E ObuilderCritOnly {Tricky: only %s holds}
translate E ObuilderCritError {Mistake: punish it (%s)}
translate E ObuilderRareLevel {Rare at your level: %s%% of recent games at %s-%s, %s%% of all games}
translate E ObuilderRareNow {Now rare: %s%% of recent games, %s%% of all games}
translate E ObuilderStyled {Style: %s}
translate E ObuilderRefMain {Main lines: %s%%, %s games}
translate E ObuilderRefBest {Engine's best: %s, %s ahead of the next move at depth %s}
translate E ObuilderRefOtb {Best over the board: scores %s%% more than the players' ratings predict, compared with the other moves (%s games)}
translate E ObuilderBuild {Build}
translate E ObuilderSearching {Searching the database...}
translate E ObuilderProgress {Positions: %s, lines: %s}
translate E ObuilderCancelled {Cancelled: nothing was added to the game}
translate E ObuilderMoved {The board changed during the build: nothing was added to the game}
translate E ObuilderSummary {Now in the game: %s lines, %s moves, %s half-moves deep}
translate E ObuilderFromStart {From the starting position}
translate E ObuilderGames {%s games}
translate E ObuilderAhead {recently ahead of %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate E WoodpeckerTitle {Woodpecker Method}
translate E WoodpeckerColName {Set}
translate E WoodpeckerColExercises {Exercises}
translate E WoodpeckerColCycle {Cycle}
translate E WoodpeckerColProgress {This cycle}
translate E WoodpeckerColLast {Last session}
translate E WoodpeckerColDays {Days}
translate E WoodpeckerColTime {Solving time}
translate E WoodpeckerColResults {solved/failed}
translate E WoodpeckerColPct {Score}
translate E WoodpeckerColDate {Date}
translate E WoodpeckerColDuration {Duration}
translate E WoodpeckerColPoints {Points}
translate E WoodpeckerNew {New set...}
translate E WoodpeckerOpenDatabase {Open Puzzle Database}
translate E WoodpeckerTrain {Train}
translate E WoodpeckerEvaluate {Evaluate...}
translate E WoodpeckerStats {Statistics}
translate E WoodpeckerDelete {Delete}
translate E WoodpeckerContinue {Continue (Enter)}
translate E WoodpeckerSessionOptions {Session}
translate E WoodpeckerAutoPause {Pause after each exercise}
translate E WoodpeckerNoIdlePause {Don't pause when idle (the clock keeps running)}
translate E WoodpeckerPausedAfter {Paused after the exercise. Step through the solution, then press Continue (Enter).}
translate E WoodpeckerPause {Pause}
translate E WoodpeckerResume {Resume}
translate E WoodpeckerEnd {End session}
translate E WoodpeckerNoSets {No set yet: press New set to start with the puzzles included with Scid, to download more from Lichess, or to use a PGN book.}
translate E WoodpeckerUnrated {%d of %d exercises have no ! / !! marks: evaluate the set to earn those bonuses (earlier sessions are rescored too).}
translate E WoodpeckerCycleOver {Cycle %d is complete. Rest until %s, then the next cycle starts, with half the days.}
translate E WoodpeckerCycleLine {Cycle %d: %d/%d done, %d days planned, deadline %s.}
translate E WoodpeckerQuotaLine {Today: %d of %d exercises.}
translate E WoodpeckerQuotaRaised {You are a little behind: today's target is %d instead of %d.}
translate E WoodpeckerDeadlineMoved {After the break the deadline moved by %d days, to %s; the daily target is %d.}
translate E WoodpeckerOverStretch {The cycle has reached twice its planned length: the deadline stays at %s and the daily target is %d.}
translate E WoodpeckerDeleteAsk {Delete the set "%s" with its database and statistics?}
translate E WoodpeckerNewTitle {New Woodpecker set}
translate E WoodpeckerName {Name}
translate E WoodpeckerFromLichess {Puzzles from Lichess}
translate E WoodpeckerFromPuzzles {Puzzles included with Scid (graded Lichess puzzles)}
translate E WoodpeckerAdvanced {Advanced}
translate E WoodpeckerUseLichess {Get puzzles from Lichess instead of the included sets}
translate E WoodpeckerPicking {Choosing the puzzles...}
translate E WoodpeckerShortAsk {Only %d of the %d puzzles asked for are left at your level among those included with Scid.

Download the other %d from Lichess?

No: the set is created with the puzzles found.}
translate E WoodpeckerNoPuzzles {No puzzle is left for this level, theme and side.}
translate E WoodpeckerCount {Exercises}
translate E WoodpeckerDifficulty {Difficulty}
translate E WoodpeckerTheme {Theme}
translate E WoodpeckerThemeMix {Mixed (recommended)}
translate E WoodpeckerColor {Side}
translate E WoodpeckerColor_both {Both}
translate E WoodpeckerColor_white {White}
translate E WoodpeckerColor_black {Black}
translate E WoodpeckerToken {Lichess token}
translate E WoodpeckerFromFile {PGN or Scid database (e.g. a book)}
translate E WoodpeckerFileHelp {Each game that starts from a set-up position becomes an exercise: its main line is the solution, variations are ignored. The author's ! and !! are kept.}
translate E WoodpeckerDays1 {First cycle (days)}
translate E WoodpeckerRestDays {Rest between cycles (days)}
translate E WoodpeckerDaysHelp {Each later cycle gets half the days of the previous one: the aim is to halve the solving time every cycle.}
translate E WoodpeckerLoad {About %d exercises a day for %d days.}
translate E WoodpeckerLoadOneDay {All %d exercises in one day.}
translate E WoodpeckerLoadLeft {About %d exercises a day for the %d days left.}
translate E WoodpeckerCircle {Inner circle...}
translate E WoodpeckerCircleTitle {Inner circle}
translate E WoodpeckerCircleIntro {Not enough time for the whole set? Keep only its first exercises: they become your cycle, to repeat as often as you like, with the usual rest days and statistics. Nothing is deleted: the other exercises wait until you decide what to do with them.}
translate E WoodpeckerCircleSize {Exercises in the circle}
translate E WoodpeckerCircleOf {of %d}
translate E WoodpeckerCircleDaysLeft {Days left in cycle %d}
translate E WoodpeckerCircleDaysNext {Days for cycle %d}
translate E WoodpeckerCircleRest {The other %d exercises:}
translate E WoodpeckerCircleKeep {Keep them locked in this set}
translate E WoodpeckerCircleMove {Move them to a new set now}
translate E WoodpeckerCircleGive {Give them back to the included puzzles}
translate E WoodpeckerCircleKeepHelp {Recommended. They stay in the set with their ! and !! and are left out of the cycles. Open them later with Inner circle...: they then come after the circle.}
translate E WoodpeckerCircleMoveHelp {They become a set of their own, trained on its own schedule; this set keeps only the circle.}
translate E WoodpeckerCircleGiveHelp {They leave this set for good, and a new set can draw them again. Your statistics on them stay.}
translate E WoodpeckerCircleOpenNow {This cycle finishes the circle, then goes on with the %d opened exercises. Every later cycle keeps that order: the circle first, then the others.}
translate E WoodpeckerCircleOpenNext {From cycle %d every cycle has all %d exercises: the circle first, then the opened ones.}
translate E WoodpeckerCircleNewName {Name of the new set}
translate E WoodpeckerCircleStart {Start the circle}
translate E WoodpeckerCircleState {This set trains an inner circle: the first %d exercises. The other %d are locked. What should happen to them?}
translate E WoodpeckerCircleOpenHere {Open them in this set, after the circle}
translate E WoodpeckerCircleOpenMove {Move them to a new set}
translate E WoodpeckerCircleOpenGive {Give them back to the included puzzles}
translate E WoodpeckerCircleOpen {Open}
translate E WoodpeckerCircleGiveAsk {Give %d exercises back to the included puzzles? They leave this set for good (your statistics stay), and a new set can draw them again.}
translate E WoodpeckerCirclePart {%s, part 2}
translate E WoodpeckerCircleNote {Inner circle: you train the first %d exercises; %d more are locked (Inner circle... to open them).}
translate E WoodpeckerCircleNone {This cycle has too few exercises for an inner circle.}
translate E WoodpeckerCircleMoved {%d exercises moved to the new set "%s".}
translate E WoodpeckerDanger {Danger zone}
translate E WoodpeckerReset {Reset statistics...}
translate E WoodpeckerResetTitle {Reset statistics}
translate E WoodpeckerResetAsk {Start "%s" again from cycle 1, as if it were new?

Your statistics so far (%d exercises played) are archived in the set's folder, not deleted: "Restore statistics" brings them back. The exercises and their ! and !! stay as they are. An inner circle is removed, so the cycle is the whole set again.}
translate E WoodpeckerResetDo {Reset}
translate E WoodpeckerRestore {Restore statistics of %s...}
translate E WoodpeckerRestoreAsk {Bring back the statistics put aside on %s?}
translate E WoodpeckerRestoreSwap {The current ones (%d exercises played) are put aside in their place, so you can switch back.}
translate E WoodpeckerCreate {Create}
translate E WoodpeckerBadNumber {Not a valid number: %s}
translate E WoodpeckerNoDifficulty {Choose at least one difficulty and a number of exercises.}
translate E WoodpeckerDownloading {Downloading puzzles from Lichess...}
translate E WoodpeckerBuilding {Building the set's database...}
translate E WoodpeckerCreateFailed {The set could not be created:
%s}
translate E WoodpeckerCreated {Set created: %d exercises.}
translate E WoodpeckerFewer {Lichess gave %d of the %d puzzles asked for.}
translate E WoodpeckerNoFile {Cannot read %s}
translate E WoodpeckerSkipped {%d games were skipped (no set-up position, or no moves).}
translate E WoodpeckerMarksIncluded {The key moves ! and !! are already marked, so you can start. You can still evaluate the set with your own engine from its menu.}
translate E WoodpeckerEvalRecommended {Evaluate it now with the review? Strongly recommended: it marks the key moves ! and !!, which earn bonus points. It takes about a second per exercise and can also be done later.}
translate E WoodpeckerLevel_easiest {Easiest}
translate E WoodpeckerLevel_easier {Easier}
translate E WoodpeckerLevel_normal {Normal}
translate E WoodpeckerLevel_harder {Harder}
translate E WoodpeckerLevel_hardest {Hardest}
translate E WoodpeckerEvalBusy {An evaluation is already running.}
translate E WoodpeckerSomeAnnotated {Annotations are already present on %d of %d exercises. Complete the others with the review, or overwrite everything with the review?}
translate E WoodpeckerComplete {Complete with the review}
translate E WoodpeckerOverwrite {Overwrite with the review}
translate E WoodpeckerAllAnnotated {All %d exercises are already annotated, so the review is optional. Overwrite the author's marks with the review's?}
translate E WoodpeckerKeep {Keep the annotations}
translate E WoodpeckerEvaluating {Evaluating the set...}
translate E WoodpeckerEvalPhase_deep {Review: searching the solutions}
translate E WoodpeckerEvalPhase_shallow {Review: which moves are obvious}
translate E WoodpeckerEvalPhase_write {Writing the marks}
translate E WoodpeckerEvalDone {Evaluation done: %d exercises; %d moves marked ! and %d marked !!, out of %d moves to find.}
translate E WoodpeckerNoEngine {No UCI engine is configured (Tools > Engines).}
translate E WoodpeckerEvalAsk {Evaluate %d exercises with this engine:}
translate E WoodpeckerOtherMode {Another training or game is using the board.}
translate E WoodpeckerDatabaseBusy {The set's database cannot be read while another game or training is using the board. Finish it, then try again.}
translate E WoodpeckerDatabaseUnsaved {The set's database has unsaved changes. Save or discard them before continuing.}
translate E WoodpeckerNoSlot {No free database slot for the session: close a database and try again.
(%s)}
translate E WoodpeckerRestAsk {The rest days end on %s. Start cycle %d anyway?}
translate E WoodpeckerUnratedShort {%d exercises are not evaluated: there only the line counts.}
translate E WoodpeckerRes1 {solved}
translate E WoodpeckerRes2 {failed}
translate E WoodpeckerPaceHead {Average}
translate E WoodpeckerPacePer {per exercise}
translate E WoodpeckerPaceTarget {target %s s}
translate E WoodpeckerCardStreak {Streak}
translate E WoodpeckerCardPoints {Points}
translate E WoodpeckerCardDeadline {Deadline}
translate E WoodpeckerStreakSub {clean in a row}
translate E WoodpeckerPointsSub {of the possible}
translate E WoodpeckerDaysLeft {days left}
translate E WoodpeckerExercise {Exercise %d of %d}
translate E WoodpeckerWhiteToMove {White to move}
translate E WoodpeckerBlackToMove {Black to move}
translate E WoodpeckerYourMove {Your move.}
translate E WoodpeckerSolved {Solved!}
translate E WoodpeckerFailed {Failed.}
translate E WoodpeckerPoints {+%s / %s}
translate E WoodpeckerNoMarks {(not evaluated: no ! / !! bonus yet)}
translate E WoodpeckerQuotaDone {Today's target reached! Go on, or end the session.}
translate E WoodpeckerSolutionShown {Step through the solution on the board or on the card, then press Enter.}
translate E WoodpeckerPaused {Paused.}
translate E WoodpeckerAutoPaused {Paused: no move for two minutes. The time away does not count.}
translate E WoodpeckerSessionOver {Session over}
translate E WoodpeckerCycleComplete {Cycle %d complete!}
translate E WoodpeckerSumDate {Date}
translate E WoodpeckerSumDuration {Duration}
translate E WoodpeckerSumExercises {Exercises completed}
translate E WoodpeckerSumPoints {%s of %s points}
translate E WoodpeckerSumAvg {Average per exercise}
translate E WoodpeckerSumQuota {Today's target}
translate E WoodpeckerSumCompare {Against the previous cycle: %d faster, %d slower, %d errors fixed, %d new errors.}
translate E WoodpeckerSumReview {To review: exercises %s}
translate E WoodpeckerCyclesTitle {Cycles}
translate E WoodpeckerSessionsTitle {Sessions}
translate E WoodpeckerStatsNote {Points use the marks of evaluation %d. Earlier sessions are rescored with the same marks, so cycles compare fairly.}
translate E WoodpeckerNoData {No cycle yet}
translate E WoodpeckerChartLegend {bars: solving time   dashed: target (previous cycle halved)}
translate E WoodpeckerTagline {Solve the same set again and again, faster each time.}
translate E WoodpeckerExit {Leave the session}
translate E WoodpeckerMore {More exercises}
translate E WoodpeckerToday {Today}
translate E WoodpeckerCycleShort {Cycle %d}
translate E WoodpeckerDaysPlanned {%d days planned}
translate E WoodpeckerExercisesShort {exercises}
translate E WoodpeckerDeadline {deadline %s}
translate E WoodpeckerHidden {The solution will appear here.}
translate E WoodpeckerSumCycle {Cycle}
translate E WoodpeckerTokenSave {Save and check}
translate E WoodpeckerTokenCreate {Create a token (scope puzzle:read)}
translate E WoodpeckerTokenOk {✓ Token works: %s.}
translate E WoodpeckerTokenRating {Puzzle rating %s.}
translate E WoodpeckerTokenNoScope {This token lacks the puzzle:read scope: create one with the link above.}
translate E WoodpeckerTokenInvalid {Lichess does not know this token.}
translate E WoodpeckerTokenUnchecked {The token could not be checked (no connection?). It will be used as it is.}
translate E WoodpeckerTokenChecking {Checking the token...}
translate E WoodpeckerTokenMissing {No token? It works too, with the puzzle rating entered above (Lichess profile, Puzzles). The download is slower and puzzles you already solved on Lichess may come up; with a token it is faster.}
translate E WoodpeckerPreset_automatic {Automatic (easier)}
translate E WoodpeckerPreset_standard {Standard (recommended)}
translate E WoodpeckerPreset_challenge {Challenging}
translate E WoodpeckerPreset_tough {Tough (mostly above your level)}
translate E WoodpeckerPreset_custom {Custom...}
translate E WoodpeckerPresetHelp_automatic {Mostly simple tactics, to see them at once: the book's first aim.}
translate E WoodpeckerPresetHelp_standard {A quarter easier, most around your level, a few harder - the proportion of the book's Easy and Intermediate sections.}
translate E WoodpeckerPresetHelp_challenge {Around and above your level, for strong players (like the book's Advanced section).}
translate E WoodpeckerPresetHelp_tough {Mostly well above your level, for strong players who want to stretch.}
translate E WoodpeckerPresetHelp_custom {Choose the share of each Lichess level yourself.}
translate E WoodpeckerPresetRating {Levels are relative to your Lichess puzzle rating (%s).}
translate E WoodpeckerPresetNoRating {Levels are relative to your Lichess puzzle rating.}
translate E WoodpeckerRatingAsk {Your Lichess puzzle rating}
translate E WoodpeckerBadRating {Enter your Lichess puzzle rating (400-3200): it is on your Lichess profile, under Puzzles.}
translate E WoodpeckerPresetStated {Levels are relative to the rating you entered (%s).}
translate E WoodpeckerDataDir {Woodpecker Method data folder (empty: Scid's own)}
translate E WoodpeckerNoDataDir {The Woodpecker data folder cannot be found:\n%s\n\nIs the drive connected? The folder is set in Options > Resources.}
translate E WoodpeckerDataDirMove {%d Woodpecker sets are in the previous data folder:\n%s\n\nMove them into the new one?\n%s\n\nNo: the new folder starts empty and the sets stay where they are.}
translate E WoodpeckerDataDirHasSets {The new data folder already holds %d sets (synchronised from another computer?):\n%s\n\nScid uses those. The sets of the previous folder stay in:\n%s}

# Board screenshot
menuText E ToolsScreenshot "Board Screenshot" 0 \
  {Save the current board position as a PNG image}
translate E ScreenshotTitle {Board Screenshot}
translate E ScreenshotFileType {PNG images}
translate E ScreenshotOverwrite {A file with that name already exists. Overwrite it?}
translate E ScreenshotError {The screenshot could not be saved.}
translate E ScreenshotSaved {Board screenshot saved:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText E ToolsPublishLichessStudy "Publish Current Game to Lichess Study..." 0 \
  {Publish the current game as a new chapter of one of your Lichess studies}
translate E LichessStudyTitle {Publish to Lichess study}
translate E LichessStudyToPublish {To publish: %s (one chapter per game)}
translate E LichessStudyToken {Lichess token:}
translate E LichessStudyCreateToken {Create a token (scopes study:read and study:write)}
translate E LichessStudySearch {Search study:}
translate E LichessStudyChapterSettings {Chapter settings}
translate E LichessStudyOrientation {Orientation:}
translate E LichessStudyOrientationAuto {Automatic}
translate E LichessStudyAnalysisMode {Analysis mode:}
translate E LichessStudyModeNormal {Normal analysis}
translate E LichessStudyModeConceal {Hide next moves}
translate E LichessStudyModePractice {Practice with computer}
translate E LichessStudyModeGamebook {Interactive lesson}
translate E LichessStudyCreateNew {Or create a new study}
translate E LichessStudyName {Name:}
translate E LichessStudyVisibility {Visibility:}
translate E LichessStudyVisPrivate {Private}
translate E LichessStudyVisUnlisted {Unlisted}
translate E LichessStudyVisPublic {Public}
translate E LichessStudyCreateAndPublish {Create and publish}
translate E LichessStudyAddByLink {Study you contribute to (link):}
translate E LichessStudyUnnamed {Study %s}
translate E LichessStudyAddButton {Add}
translate E LichessStudyReload {Reload list}
translate E LichessStudyPublishButton {Publish}
translate E LichessStudyPublishGames {Publish to Lichess study (%s)...}
translate E LichessStudyAddedByLink {added by link}

translate E LichessStudyNeedToken {Paste your Lichess token and press "Save".}
translate E LichessStudyLoading {Loading your studies...}
translate E LichessStudyAccountStatus {Account %s: %s studies. Pick one and press "Publish".}
translate E LichessStudyTokenInvalid {The token contains invalid characters: copy it again from Lichess.}
translate E LichessStudySaveTokenFirst {Save your Lichess token first.}
translate E LichessStudyChecking {Checking study %s...}
translate E LichessStudyPickStudy {Pick a study from the list first.}
translate E LichessStudyAddLinkPrompt {Paste the link of a study, e.g. https://lichess.org/study/AbCd1234}
translate E LichessStudyNameLength {The study name must be 2 to 100 characters long.}
translate E LichessStudyCreating {Creating study "%s"...}
translate E LichessStudyCreateFailed {Could not create the study "%s": %s\n\nNothing was published.}
translate E LichessStudyDbClosed {The database is no longer open.}
translate E LichessStudyTooManyGames {You selected %s games, but a Lichess study holds at most %s chapters.}
translate E LichessStudyNoGame {There is no game on the board.\n\nTo publish games from a database, select them in the Game List and use the right-click menu.}
translate E LichessStudyNoUsername {Cannot read the username from the Lichess answer.}
translate E LichessStudyCurlNotFound {curl not found: it is needed to talk to Lichess.}
translate E LichessStudyGameNotFound {Game %s not found in the database.}
translate E LichessStudyCannotRead {Cannot read game %s: %s}

translate E LichessStudyFull {the study is full: a Lichess study holds at most %s chapters.}
translate E LichessStudyNoAnswer {No answer from Lichess: check your internet connection.}
translate E LichessStudy401 {Invalid or expired token (401).}
translate E LichessStudy403 {Permission denied (403): the token lacks the study:read/study:write scopes, or you cannot write to this study.}
translate E LichessStudy404 {Study not found (404), or it is private and you are not a member.}
translate E LichessStudy429 {Too many requests to Lichess (429): wait a minute and try again.}
translate E LichessStudyHttpError {Lichess (HTTP %s): %s}
translate E LichessStudyUnexpected {Unexpected answer from Lichess (HTTP %s). %s}
translate E LichessStudyNetworkError {Network error: %s}

translate E LichessStudyOvfFree {"%s" has only %s free chapters out of %s (the Lichess limit), but you want to publish %s games.}
translate E LichessStudyOvfFull {"%s" is full: a Lichess study holds at most %s chapters.}
translate E LichessStudyOvfQuestion {%s\n\nWhat do you want to do?}
translate E LichessStudyOvfFirst {Publish only the first %s games here (%s will not be published)}
translate E LichessStudyOvfSplit {Publish the first %s games here and the other %s in a new study}
translate E LichessStudyOvfAllNew {Publish all %s games in a new study}
translate E LichessStudyOvfName {New study name:}

translate E LichessStudyCancelled {Publish cancelled: nothing was published.}
translate E LichessStudyCheckingFree {Checking free chapters in "%s"...}
translate E LichessStudyPublishing {Publishing %s game(s) to "%s"...}
translate E LichessStudyGamesNotPublished {Games not published because the study is full: %s.}
translate E LichessStudyEmptyNew {The new study "%s" was created but holds none of the games (%s).}
translate E LichessStudyNothingPublished {Nothing was published.%s}
translate E LichessStudyReport {Created %s of %s chapters (%s).%s\n\nOpen the study in your browser?}
translate E LichessStudyReportItem {%s in "%s"}
translate E LichessStudyNoChapters {No chapter was created.%s}
translate E LichessStudyReports {Lichess reports: %s}

translate E About {About}
translate E AboutConfigDir {Configuration directory: %s}
translate E Back {Back}
translate E Apply {Apply}
translate E Browse {Browse}
translate E Cancel {Cancel}
translate E Continue {Continue}
translate E Clear {Clear}
translate E Close {Close}
translate E Contents {Contents}
translate E Defaults {Defaults}
translate E InvertSearch {Invert Search}
translate E Delete {Delete}
translate E Graph {Graph}
translate E Help {Help}
translate E Hide {Hide}
translate E Import {Import}
translate E Index {Index}
translate E LoadGame {Load Game}
translate E PgnOpenInViewer {Open in PGN Viewer}
translate E MergeGame {Merge Game}
translate E MergeVariation {Merge Variation}
translate E MergeVariationIn {Merge Variation in}
translate E MergeGames {Merge Games}
translate E MergeIncludeVars {Include variations and comments}
translate E MergeUpToMove {Up to move:}
translate E MergeUnsavedGame {the open game, not saved yet}
translate E MergeChooseGame {Choose the game to merge into in the list.}
translate E MergeNothingNew {This game already has all these moves.}
translate E Preview {Preview}
translate E Revert {Revert}
translate E Rename {Rename}
translate E Save {Save}
translate E Presets {Presets}
translate E SavePreset {Save search preset}
translate E PresetName {Preset name:}
translate E Search {Search}
translate E Stop {Stop}
translate E Store {Store}
translate E Update {Update}
translate E ChangeOrient {Change window orientation}
translate E ShowIcons {Show Icons}
translate E None {None}
translate E First {First}
translate E Current {Current}
translate E Last {Last}

# General messages:
translate E game {game}
translate E games {games}
translate E move {move}
translate E moves {moves}
translate E all {all}
translate E Yes {Yes}
translate E No {No}
translate E AreYouSure {Are you sure?}
translate E Both {Both}
translate E King {King}
translate E Queen {Queen}
translate E Rook {Rook}
translate E Bishop {Bishop}
translate E Knight {Knight}
translate E Pawn {Pawn}
translate E White {White}
translate E Black {Black}
translate E Player {Player}
translate E Rating {Rating}
translate E RatingDiff {Rating difference (White - Black)}
translate E AverageRating {Average Rating}
translate E Event {Event}
translate E Site {Site}
translate E Country {Country}
translate E IgnoreColors {Ignore colors}
translate E Date {Date}
translate E EventDate {Event date}
translate E Decade {Decade}
translate E Year {Year}
translate E Month {Month}
translate E Months {January February March April May June July August September October November December}
translate E Days {Sun Mon Tue Wed Thu Fri Sat}
translate E YearToToday {-1Y}
translate E YearToTodayTooltip {Set date from 1 year back to today}
translate E Result {Result}
translate E Round {Round}
translate E Length {Length}
translate E ECOCode {ECO code}
translate E ECO {ECO}
translate E Deleted {Deleted}
translate E SearchResults {Search Results}
translate E OpeningTheDatabase {Opening database}
translate E Database {Database}
translate E MenuDatabaseSlot {Base %d: %s}
translate E MenuImportIntoSlot {into %d: %s}
translate E Filter {Filter}
translate E noGames {no games}
translate E allGames {all games}
translate E empty {empty}
translate E clipbase {clipbase}
translate E score {score}
translate E StartPos {Start position}
translate E Total {Total}
translate E readonly {read-only}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate E DbDlBusy {A game collection is already being imported. Please wait for it to finish.}
translate E DbDlTarget {Put the games in:}
translate E DbDlNewBase {A new database}
translate E DbDlNoDuplicates {Games that an open database already has (same players, date, result and moves) are skipped, so importing again later adds only the new games.}
translate E DbDlNewBaseTitle {Name the new database}
translate E DbDlBaseOpen {The database %s is open. Close it, or choose another name.}
translate E DbDlConfirm {%d files, %s in all, will be downloaded and unpacked. Unpacked, the games need several times that much free disk space while they are imported. Continue?}
translate E DbDlDownloading {Downloading %s: %s of %s}
translate E DbDlDownloadingNoSize {Downloading %s: %s}
translate E DbDlUnpacking {Unpacking %s...}
translate E DbDlFailed {%s could not be downloaded:
%s}
translate E DbDlUnreachable {The server could not be reached, or it no longer has the file.}
translate E DbDlIncomplete {The download stopped before the whole file had arrived.}
translate E DbDlNoDownloader {Downloading needs curl, or the Tcl tls package.}
translate E DbDlNo7z {Unpacking a .7z file needs 7-Zip (7zz, 7z or 7za) or bsdtar. Install one of them, or unpack the file yourself and choose the .pgn or .si5 file inside it.}
translate E DbDlUnpackFailed {%s could not be unpacked:
%s}
translate E DbDlNoGames {No PGN file or Scid database was found in %s.}
translate E DbDlNeedPgn {This file is a Scid database, which can only become a new database. To add games to an open database, download one of the PGN files instead.}
translate E DbDlExists {%s already exists. Choose another name for the new database.}
translate E DbDlLumbraBrowser {Lumbra's Gigabase can only be downloaded from its web page, which will now open in your browser.}
translate E DbDlLumbraNew {For a new database, download "Lumbra's Gigabase OTB, si5 - Scid 5.0" (or "Online"), or one of the PGN files.}
translate E DbDlLumbraUpdate {To bring the database up to date, download a PGN file such as "OTB partial %d". Games the database already has are skipped.}
translate E DbDlLumbraThenChoose {When the download has finished, you will choose the downloaded file.}
translate E DbDlLumbraWaiting {Click OK when the download has finished, then choose the downloaded file.}
translate E DbDlLumbraFiles {Lumbra's Gigabase files}
translate E DbDlChooseFile {Choose the downloaded Lumbra's Gigabase file}
translate E DbImportTwicLatest {Import TWIC (Latest)}
translate E DbImportTwicCurrentYear {Import TWIC (Current Year)}
translate E DbImportTwicAll {Import TWIC (All Issues)}
translate E DbDlTwicChecking {Checking latest TWIC issue...}
translate E DbDlTwicProgress {Downloading TWIC #%d (%d of %d)...}
translate E DbDlTwicUnpacking {Unpacking and merging TWIC #%d (%d of %d)...}
translate E DbDlTwicMissing {%d of %d TWIC issues could not be downloaded:
%s

Import the issues that were downloaded?}

# Import games (skip duplicates):
translate E ImportInto {Import into:}
translate E ImportStripComments {Strip comments from imported games}
translate E Clipbase {Clipbase}
translate E NoWritableDatabases {There are no writable databases open. Please open or create a database first.}
translate E Imported {Imported}
translate E Updated {Updated}
translate E Into {into}
translate E Skipped {Skipped}
translate E DuplicateGame {duplicate game}
translate E DuplicateGames {duplicate games}
translate E PgnErrorsWarnings {PGN errors/warnings:}
translate E NoPgnErrorsWarnings {with no PGN errors or warnings.}
translate E NoPgnGameFound {The text to paste contains no PGN game.}
translate E AddGamesConfirm {Add %1$d games to the database "%2$s"?}
translate E NoGameSelected {No game is selected in the list}
translate E GameCopied {Game copied to the clipboard}
translate E GamesCopied {%d games copied to the clipboard}
translate E GamePasted {Game pasted from the clipboard}
translate E GamesPasted {%d games pasted from the clipboard}

# Standard error messages:
translate E ErrNotOpen {This is not an open database.}
translate E ErrReadOnly {This database is read-only; it cannot be altered.}
translate E ErrSearchInterrupted {Search was interrupted; results are incomplete.}
translate E ErrNoClockComments {No [%clk] clock comments were found in this game.  Add clock times via the Comments Window (Ctrl+E) to use this feature.}
translate E WebInterfaceMissing {The web interface (scid-web) is not part of this installation. It comes with the release packages after version 5.1.4.88.}
translate E WebInterfaceFailed {The web interface could not start:}
translate E WebInterfaceOpenBases {Databases open in scidCommunity open read-only in the web interface. To save games from the browser, close the database here first.\n\nA database opened in the browser cannot be opened here until the web interface stops.}
translate E WebInterfaceOpenBasesWin {Databases open in scidCommunity cannot be opened in the web interface. To use one in the browser, close it here first.\n\nA database opened in the browser cannot be opened here until the web interface stops.}
translate E ErrFileInUse {Error: the file is already in use. Please close any other application using this database.}

# Drag and drop
translate E DndCannotOpenUri {Cannot open URI}
translate E DndInvalidUri {Invalid URI}
translate E DndUriRejected {URI rejected}
translate E DndUriRejectedDetail {Scid databases (.si5, .si4, .si3), or PGN/EPD files.}
translate E DndEmptyUriList {No files found in dropped URI list}
translate E DndOwnerDidntRespond {Drop failed: selection owner didn't respond}




# Game information:
translate E twin {twin}
translate E deleted {deleted}
translate E comment {comment}
translate E hidden {hidden}
translate E LastMove {Last move}
translate E NextMove {Next}
translate E GameStart {Start of game}
translate E LineStart {Start of line}
translate E GameEnd {End of game}
translate E LineEnd {End of line}

# Player information:
translate E PInfoAll {Results for <b>all</b> games}
translate E PInfoFilter {Results for <b>filter</b> games}
translate E PInfoAgainst {Results against}
translate E PInfoMostWhite {Most common openings as White}
translate E PInfoMostBlack {Most common openings as Black}
translate E PInfoRating {Rating history}
translate E PInfoBio {Biography}
translate E PInfoEditInfo {Edit Info}
translate E PInfoEloFile {File}

# Tablebase information:
translate E Draw {Draw}
translate E with {with}
translate E only {only}
translate E lose {lose}
translate E loses {loses}

# Tip of the day:
translate E Tip {Tip}
translate E TipAtStartup {Tip at startup}
translate E TipConvertPGN {You can get better performance by converting PGN files}

# Tree window menus:
menuText E TreeFile "File" 0
menuText E TreeFileFillWithBase "Fill Cache with base" 0 {Fill the cache file with all games in current base}
menuText E TreeFileFillWithGame "Fill Cache with game" 0 {Fill the cache file with current game in current base}
menuText E TreeFileSetCacheSize "Cache size" 0 {Set the cache size}
menuText E TreeFileCacheInfo "Cache info" 0 {Get info on cache usage}
menuText E TreeFileSave "Save Cache File" 0 {Save the tree cache (.stc) file}
menuText E TreeFileFill "Fill Cache File" 0 \
  {Fill the cache file with common opening positions}
menuText E TreeFileBest "Best Games List" 0 {Show the best tree games list}
menuText E TreeFileGraph "Graph Window" 0 {Show the graph for this tree branch}
menuText E TreeFileCopy "Copy Tree Text to Clipboard" 1 \
  {Copy the tree statisctics to the clipboard}
menuText E TreeFileClose "Close Tree Window" 0 {Close the tree window}
menuText E TreeMask "Mask" 0
menuText E TreeMaskNew "New" 0 {New mask}
menuText E TreeMaskOpen "Open" 0 {Open mask}
menuText E TreeMaskOpenRecent "Open recent" 0 {Open recent mask}
menuText E TreeMaskSave "Save" 0 {Save mask}
menuText E TreeMaskClose "Close" 0 {Close mask}
menuText E TreeMaskFillWithGame "Fill with game" 0 {Fill mask with game}
menuText E TreeMaskFillWithBase "Fill with base" 0 {Fill mask with all games in base}
menuText E TreeMaskInfo "Info" 0 {Show statistics for current mask}
menuText E TreeMaskDisplay "Display mask map" 0 {Show mask data in a tree form}
menuText E TreeMaskSearch "Search" 0 {Search in current mask}
menuText E TreeSort "Sort" 0
menuText E TreeSortAlpha "Alphabetical" 0
menuText E TreeSortECO "ECO Code" 0
menuText E TreeSortFreq "Frequency" 0
menuText E TreeSortScore "Score" 0
menuText E TreeOpt "Options" 0
menuText E TreeOptSlowmode "slow mode" 0 {Slow mode for updates (high accuracy)}
menuText E TreeOptFastmode "Fast mode" 0 {Fast mode for updates (no move transposition)}
menuText E TreeOptFastAndSlowmode "Fast and slow mode" 0 {Fast mode then slow mode for updates}
menuText E TreeOptStartStop "Auto refreshing" 0 {Toggles automatic refreshing of the tree window}
menuText E TreeOptLock "Lock" 0 {Lock/unlock the tree to the current database}
menuText E TreeOptAutoLoadMask "Auto-load last mask" 0 \
  {Open the most recently used mask automatically when a tree window opens}
menuText E TreeOptTraining "Training" 0 {Turn on/off tree training mode}
menuText E TreeOptDepth "Plies" 0 {Number of plies (half moves) to display in tree (1-4)}
menuText E TreeOptAutosave "Auto-Save Cache File" 0 \
  {Auto-save the cache file when closing the tree window}
menuText E TreeHelp "Help" 0
menuText E TreeHelpTree "Tree Help" 0
menuText E TreeHelpIndex "Help Index" 0
menuText E TreeFindGames "Find games with annotation" 0 {Build the list of the games where this move was played with an annotation}
translate E SaveCache {Save Cache}
translate E Training {Training}
translate E PlayFromHere {Play from here}
translate E PlayFromHereHelp {The engine replies when either the time or depth limit is reached first. Zero means no limit for that field.}
translate E PlayFromHereLimit {Set time and depth limit}
translate E PlayFromHereBusy {Finish the current review or Finish Game first.}
translate E TreeTrainingEndOfLine {End of line reached.}
translate E TreeTrainingMoveNotInBase {This move is not in the database.}
translate E LockTree {Lock}
translate E TreeDepth {Plies:}
translate E TreeLocked {locked}
translate E TreeTimingSearch {search}
translate E TreeTimingStats {stats}
translate E TreeBest {Best}
translate E TreeBestGames {Best Tree Games}
translate E TreeFindAnyAnn {any annotation}
translate E TreeFindStalePos {The current position no longer matches the annotated tree position.\nGo back to it and try again.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate E TreeTitleRow \
  {    Move                      ECO       Frequency    Score  AvElo Perf avLen AvYear %Draws     %Win}
translate E TreeTotal {TOTAL}
translate E TreeWindowTitle {Tree}
translate E DoYouWantToSaveFirst {Do you want to save first}
translate E AddToMask {Add to Mask}
translate E RemoveFromMask {Remove from Mask}
translate E AddThisMoveToMask {Add this move to Mask}
translate E SearchMask {Search in Mask}
translate E DisplayMask {Display Mask}
translate E Nag {Nag code}
translate E Marker {Marker}
translate E Include {Include}
translate E Exclude {Exclude}
translate E MainLine {Main line}
translate E Bookmark {Bookmark}
translate E NewLine {New line}
translate E ToBeVerified {To be verified}
translate E ToTrain {To train}
translate E Dubious {Dubious}
translate E ToRemove {To remove}
translate E NoMarker {No marker}
translate E ColorMarker {Color}
translate E WhiteMark {White}
translate E GreenMark {Green}
translate E YellowMark {Yellow}
translate E BlueMark {Blue}
translate E RedMark {Red}
translate E CommentMove {Comment move}
translate E CommentPosition {Comment position}
translate E AddMoveToMaskFirst {Add move to mask first}
translate E OpenAMaskFileFirst {Open a mask file first}
translate E Positions {Positions}
translate E Moves {Moves}

# Finder window:
menuText E FinderFile "File" 0
menuText E FinderFileSubdirs "Look in Subdirectories" 0
menuText E FinderFileClose "Close File Finder" 0
menuText E FinderSort "Sort" 0
menuText E FinderSortType "Type" 0
menuText E FinderSortSize "Size" 0
menuText E FinderSortMod "Modified" 0
menuText E FinderSortName "Name" 0
menuText E FinderSortPath "Path" 0
menuText E FinderTypes "Types" 0
menuText E FinderTypesScid "Scid Databases" 0
menuText E FinderTypesOld "Old-Format Scid Databases" 0
menuText E FinderTypesPGN "PGN Files" 0
menuText E FinderTypesEPD "EPD Files" 0
menuText E FinderTypesRep "Repertoire Files" 0
menuText E FinderHelp "Help" 0
menuText E FinderHelpFinder "File Finder Help" 0
menuText E FinderHelpIndex "Help Index" 0
translate E FileFinder {File Finder}
translate E FinderDir {Directory}
translate E FinderDirs {Directories}
translate E FinderFiles {Files}
translate E FinderUpDir {up}
translate E FinderCtxOpen {Open}
translate E FinderCtxBackup {Backup}
translate E FinderCtxCopy {Copy}
translate E FinderCtxMove {Move}
translate E FinderCtxDelete {Delete}

# Player finder:
menuText E PListFile "File" 0
menuText E PListFileUpdate "Update" 0
menuText E PListFileClose "Close Player Finder" 0
menuText E PListSort "Sort" 0
menuText E PListSortName "Name" 0
menuText E PListSortElo "Elo" 0
menuText E PListSortGames "Games" 0
menuText E PListSortOldest "Oldest" 0
menuText E PListSortNewest "Newest" 2

# Tournament finder:
menuText E TmtFile "File" 0
menuText E TmtFileUpdate "Update" 0
menuText E TmtFileClose "Close Tournament Finder" 0
menuText E TmtSort "Sort" 0
menuText E TmtSortDate "Date" 0
menuText E TmtSortPlayers "Players" 0
menuText E TmtSortGames "Games" 0
menuText E TmtSortElo "Elo" 0
menuText E TmtSortSite "Site" 0
menuText E TmtSortEvent "Event" 1
menuText E TmtSortWinner "Winner" 0
translate E TmtLimit "List Limit"
translate E TmtMeanElo "Mean Elo"
translate E TmtNone "No matching tournaments were found."

# Graph windows:
menuText E GraphFile "File" 0
menuText E GraphFileColor "Save as Color PostScript..." 8
menuText E GraphFileGrey "Save as Greyscale PostScript..." 8
menuText E GraphFileClose "Close Window" 6
menuText E GraphOptions "Options" 0
menuText E GraphOptionsWhite "White" 0
menuText E GraphOptionsBlack "Black" 0
menuText E GraphOptionsBoth "Both" 1
menuText E GraphOptionsPInfo "Player Info player" 0
menuText E GraphOptionsEloFile "Elo from rating file" 0
menuText E GraphOptionsEloDB "Elo from database" 0
translate E GraphFilterTitle "Filter Graph: percentage of games reaching position"
translate E GraphAbsFilterTitle "Filter Graph: frequency of the games"
translate E GraphWinPctTitle "Filter Graph: win % (1-0 and 0-1) at current position by year"
translate E ConfigureFilter "Configure X-Axes for Year, Rating and Moves"
translate E FilterEstimate "Estimate"
translate E TitleFilterGraph "scidCommunity: Filter Graph"
translate E WinPct "Win %"
translate E GraphLine "Line Chart"
translate E GraphBar "Bar Chart"
translate E GraphPopup "Popup Board"
translate E PgnVarClose {Close all variants}
translate E PgnVarOpen {Open all variants}
translate E PgnEvaluate {Evaluate}
translate E PgnSaveEval {Save Evaluation}
translate E PgnOptShort "Short (3-line) Header"
translate E PgnOptSymbols "Symbolic Annotations"
translate E PgnOptIndentC "Indent Comments"
translate E PgnOptIndentV "Indent Variations"
translate E PgnOptColumn "Column Style (one move per line)"
translate E PgnOptSpace "Space after Move Numbers"
translate E PgnOptStripMarks "Strip out Colored Square/Arrow Codes"
translate E PgnOptBoldMainLine "Use Bold Text for Main Line Moves"
translate E PgnOptCenter "Center Current Move"

# Analysis window:
translate E AddAllVariations {Add All Variations}
translate E AddMove {Add Move}
translate E RemoveMove {Remove Move}
translate E Annotate {Annotate}
translate E FinishGame {Finish game}
translate E StartEngine {Start engine}
translate E LockEngine {Lock engine to current position}
translate E AnalysisCommand {Analysis Command}
translate E PreviousChoices {Previous Choices}
translate E AnnotateTime {Time per move in sec.}
translate E AnnotateAll {For moves by both sides}
translate E AnnotateWhite {For White moves only}
translate E AnnotateBlack {For Black moves only}
translate E AnnotateBlundersOnlyScoreChange {Analysis reports blunder, with score change from/to: }
translate E LowPriority {Low CPU Priority}
translate E ConfigureInformant {Informant values}
translate E Informant!? {Interesting move}
translate E Informant? {Poor move}
translate E Informant?? {Blunder}
translate E Informant?! {Dubious move}
translate E Informant+= {White has a slight advantage}
translate E Informant+/- {White has a clear advantage}
translate E Informant+- {White has a decisive advantage}
translate E Informant+-- {White has a crushing advantage}
translate E AnalysisAutoCommentTooltip {Generate AI commentary for the entire game}
translate E MoveLabelBest {Best}
translate E MoveLabelExcellent {Excellent}
translate E MoveLabelGood {Good}
translate E MoveLabelInaccuracy {Inaccuracy}
translate E MoveLabelMistake {Mistake}
translate E MoveLabelBlunder {Blunder}
translate E MoveLabelBrilliant {Brilliant}
translate E MoveLabelGreat {Great}
translate E MoveLabelMiss {Missed chance}
translate E MoveLabelForced {Forced}
translate E MoveLabelBook {Book}
translate E GameComment {Game Comment}
translate E GameCommentTooltip {Scan game for annotated moves and generate AI summary}
translate E ReviewGameButton {Game Review}
translate E ReviewGameButtonTooltip {Review and label every move of the current line}
translate E ReviewMoveButton {Move Comment}
translate E ReviewMoveButtonTooltip {Label the highlighted move and write it in}
translate E ReviewSettings {Review Settings}
translate E ReviewSettingsTooltip {Configure the review settings}
translate E ToolsWhatThreat {What's the threat?}
translate E ToolsWhatThreatTooltip {Ask the engine what the side to move is threatening}
translate E WhatThreatRunning {A threat probe is already running.}
translate E WhatThreatNoEngine {No engine is configured. Choose one in Tools -> Configure Engines, or open an engine window first.}
translate E WhatThreatNoPosition {There is no position to look at.}
translate E WhatThreatNoMove {There is no move here to comment on. Go to a move in the game first.}
translate E WhatThreatFailed {The threat probe could not run: %s}
translate E WhatThreatNothingForcing {%s has nothing forcing here: no move wins material or gives check.}
translate E ReviewVerifier {Verifier engine}
translate E ReviewVerifierOff {Off (no verification)}
translate E ReviewVarLines {Variations to write}
translate E ReviewVarCp {Variation margin (cp)}
translate E ReviewReplaceMarks {Replace conflicting marks and assessments}
translate E ReviewLabelsTab {Labels}
translate E ReviewLabelsIntro {These choose which words the review writes into the game's move comments (Game Review, batch annotate and Move Comment alike); [%eval …] is always written; the board marks are not changed by these boxes.}
translate E ReviewLabelDescBest {the top move, the engine's first choice}
translate E ReviewLabelDescExcellent {a slip, less than 2% winning chance lost}
translate E ReviewLabelDescGood {a slip, 2–5% winning chance lost}
translate E ReviewLabelDescInaccuracy {an error, 5–10% winning chance lost}
translate E ReviewLabelDescMistake {an error, 10–20% winning chance lost}
translate E ReviewLabelDescBlunder {an error, 20% or more winning chance lost}
translate E ReviewLabelDescBrilliant {a sound sacrifice, the top move and not already winning}
translate E ReviewLabelDescGreat {the only move, keeps the game or saves a lost position}
translate E ReviewLabelDescMiss {a winning advantage thrown away}
translate E ReviewLabelDescForced {the only legal move, no other move playable}
translate E ReviewLabelDescBook {a book move, follows the opening book}
translate E ReviewMoveWait {Wait for the review depth}
translate E ReviewMovetime {Time cap (ms)}
translate E ReviewCloudAdopted {%s from the cloud}
translate E ReviewCloudEval {Cloud pre-pass}
translate E ReviewEstimatedRating {performance rating (from this game)}
translate E ReviewOpeningMoves {Opening moves}
translate E ReviewFromPreset {%s (from engine preset)}
translate E ReviewProgress {Reviewing position %s of %s}
translate E ReviewWaitForDepth {Waiting for depth %s}
translate E ReviewFailed {Review failed: %s}
translate E ReviewCoach {Coach prose}
translate E ReviewCoachProgress {annotating %s of %s · prose %s of %s}
translate E ReviewCoachStreamWaiting {Waiting for the reply...}
translate E ReviewWriting {Writing the review...}
translate E ReviewCoachSettings {Coach settings...}
translate E ReviewTab {Review}
translate E ReviewCoachTab {Coach}
translate E CoachRequestCeilingLabel {Total time limit (seconds):}
translate E CoachRequestCeilingHint {The whole request is stopped after this long, even while it is still answering. No limit lets a slow model finish however long it needs.}
translate E CoachCeilingNoLimit {No limit}
translate E CoachIdleTimeoutLabel {Give up after no reply for (minutes):}
translate E CoachIdleTimeoutHint {If no data arrives for this many minutes the request is stopped and retried (0 turns it off). The total time limit above can still stop a reply that is still arriving.}
translate E CoachEffortLabel {Reasoning effort:}
translate E CoachEffortOllamaHint {Ollama's think setting for this model.}
translate E CoachEffortOllamaUnreadHint {The model's thinking controls could not be read; true or false is sent as Ollama's think setting.}
translate E CoachEffortOpenAIHint {Values this endpoint accepts for this model. A value it does not accept can fail the request.}
translate E CoachEffortOpenAIUnknownHint {This endpoint does not advertise its reasoning levels; these are common names, not a guaranteed list.}
translate E CoachEffortPGSHint {Sent as reasoning_effort. model default sends nothing; none turns thinking off where the model supports it, and higher levels ask for more thinking.}
translate E CoachEffortPGSThinkOff {Documented for this model: it does not think by default; choose high or max to turn thinking on.}
translate E CoachEffortPGSThinkOn {Documented for this model: it thinks by default; choose none for a fast, direct answer.}
translate E CoachThinkingLevelLabel {Thinking level:}
translate E CoachThinkingBudgetLabel {Thinking budget:}
translate E CoachEffortGeminiLevelHint {How much the model may think before it answers.}
translate E CoachEffortGeminiBudgetHint {Tokens the model may spend thinking, or 0 to turn thinking off where the model allows it.}
translate E CoachEffortDeepSeekHint {DeepSeek's reasoning effort for this request.}
translate E CoachModelsLoading {Loading models...}
translate E CoachModelsNeedKey {Enter an API key first to load the model list.}
translate E CoachModelsNeedEndpoint {Enter an endpoint first to load the model list.}
translate E CoachModelsFailed {Could not load the model list from}
translate E CoachPresetLabel {Preset:}
translate E CoachPresetSaveAs {Save as...}
translate E CoachPresetUpdate {Update}
translate E CoachPresetDelete {Delete}
translate E CoachPresetName {Preset name:}
translate E CoachPresetSaveTitle {Save preset}
translate E ReviewCoachNoModel {Coach prose is on, but no model is configured. Choose a provider and model on the Coach tab of Review Settings.}
translate E ReviewCoachKept {Review cancelled: %s of %s coach notes were kept.}
translate E ReviewCoachFailed {Coach prose: %s of %s answers failed; %s came back with prose. The first failure was: %s}
translate E ReviewCoachDiscarded {The review is complete, but the coach prose was discarded: another game was opened while the model was writing.}
translate E ReviewCoachSummaryLabel {Summary}
translate E ReviewCoachLevelLabel {Level}
translate E ReviewCoachOpeningLabel {Opening}
translate E ReviewCoachOpeningPhase {Opening phase}
translate E ReviewCoachMiddlegamePhase {Middlegame phase}
translate E ReviewCoachEndgamePhase {Endgame phase}
translate E ReviewCoachPhase {moves %d-%d - accuracy W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate E ReviewReportMarker {Game review}
translate E ReviewReportSide {%s: %s%% accuracy, ACPL %d}
translate E ReviewReportKeyMoments {Key moments: %s}
translate E ReviewReportPhases {Phases: %s}
translate E ReviewReportPhase {%s moves %d-%d (%s %.1f / %s %.1f)}
translate E ReviewReportOpening {opening}
translate E ReviewReportMiddlegame {middlegame}
translate E ReviewReportEndgame {endgame}
translate E TimeMs {Time(ms)}


# Book window
translate E Book {Book}
translate E OtherBookMoves {Opponent's book}
translate E OtherBookMovesTooltip {Moves to which the opponent has a reply}
translate E Alphabetical {Alphabetical}
translate E BookCount {Books}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate E ObrBookMove {Move}
translate E ObrBookGames {Games}
translate E ObrBookFrequency {Frequency}
translate E ObrBookScore {Score}
translate E ObrBookWDB {W/D/B%}
translate E ObrBookElo {Elo}
translate E ObrBookPerf {Perf}
translate E ObrBookNoStats {(no statistics)}
translate E ObrBookDetail {%s  %d games (frequency %.1f%%): +%d =%d -%d (White/Draw/Black)  score %.1f%%  Elo %s  Perf %s  colour %s  flags 0x%02X}
translate E ObrColourRed {red}
translate E ObrColourBlue {blue}
translate E ObrColourGreen {green}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate E CtgChooseSource {Choose the CTG book (.ctg): its .cto and .ctb files must be in the same folder}
translate E CtgChooseDest {Choose where to save the OBR book (.obr)}
translate E CtgConverting {Converting}
translate E CtgConvertDone {Book saved:}

# Configure Engines dialog:
translate E EngineList {Configure Engines}
translate E EngineName {Name}
translate E EngineCmd {Command}
translate E EngineArgs {Parameters}
translate E EngineLimits {Limits}
translate E EngineLimitsHint {Leave a field empty for no limit.}
translate E EngineLimitsInvalid {Depth must be 1-500 and the time cap 1-3600000 ms; leave a field empty for no limit.}
translate E EngineDir {Directory}
translate E EngineElo {Elo}
translate E EngineTime {Date}
translate E EngineNew {New}
translate E EngineEdit {Edit}
translate E EngineRequired {Fields in bold are required; others are optional}
translate E EngineNameInUse {An engine named %s already exists. Save this one as %s instead?}
translate E EngineProtocol {Communication protocol}
translate E EngineNotation {Notation of the moves}
translate E EngineFlipEvaluation {Flip evaluation perspective}
translate E EngineShowLog {Show communication log}
translate E EboardGuideReplay {E-board: guided replay}
translate E EboardGuideReplayTip {Once you have made the move the board lights, go on to the game's next move}
translate E EboardGuidePause {E-board: pause before the next move (seconds)}
translate E EboardGuidePauseTip {Time to think after you make a move, before the board lights the next one}
translate E EboardGuidePauseAnnotated {E-board: stop on annotated moves}
translate E EboardGuidePauseAnnotatedTip {When a move has a comment or annotation mark (!!, !, !?, ?!, ?, ??), wait for Forward before lighting the next move}
translate E EngineNetworkd {Accept remote connections}
translate E EngineSelect {Select the current engine}
translate E EngineAddLocal {Add a local engine}
translate E EngineAddRemote {Add a remote engine}
translate E EngineReload {Reload the current engine}
translate E EngineClone {Create a copy of the current engine}
translate E EngineDuplicate {Duplicate}
translate E EngineDelete {Delete the current engine}
translate E EngineOpenWindow {Open Engine Window}
translate E EngineShortcut {Shortcut}
translate E EngineShortcutNone {None}
translate E EngineShortcutWindow {Window %s (%s)}
translate E EngineShortcutKeys {Shortcut Keys}
translate E EngineShortcutKeysHelp {Choose the key that starts each engine window. Press Change..., then the key combination you want. A key already used by another command is refused.}
translate E EngineShortcutChange {Change...}
translate E EngineShortcutReset {Reset to F2 and F3}
translate E EngineShortcutPress {Press the new key combination for Engine Window %s.\nEscape cancels.}
translate E EngineShortcutInUse {The key %s is already used by another command. Choose another.}
translate E EngineShortcutUnsafe {Choose a function key, or a key combination that includes Ctrl, Alt or Command.}
translate E EngineShortcutReserved {That key is reserved by the operating system or by text editing. Choose another.}

# PGN window menus:
menuText E PgnFile "File" 0
menuText E PgnFileCopy "Copy Game to Clipboard" 0
menuText E PgnFilePrint "Print to File..." 0
menuText E PgnFileClose "Close PGN Window" 10
menuText E PgnOpt "Display" 0
menuText E PgnOptColor "Color Display" 0
menuText E PgnOptShort "Short (3-line) Header" 0
menuText E PgnOptSymbols "Symbolic Annotations" 1
menuText E PgnOptIndentC "Indent Comments" 0
menuText E PgnOptIndentV "Indent Variations" 7
menuText E PgnOptColumn "Column Style (one move per line)" 1
menuText E PgnOptSpace "Space after Move Numbers" 1
menuText E PgnOptStripMarks "Strip out Colored Square/Arrow Codes" 1
menuText E PgnOptBoldMainLine "Use Bold Text for Main Line Moves" 4
menuText E PgnOptCenter "Center Current Move" 7
menuText E PgnColor "Colors" 0
menuText E PgnColorHeader "Header..." 0
menuText E PgnColorAnno "Annotations..." 0
menuText E PgnColorComments "Comments..." 0
menuText E PgnColorVars "Variations..." 0
menuText E PgnColorBackground "Background..." 0
menuText E PgnColorMain "Main line..." 0
menuText E PgnColorCurrent "Current move background..." 1
menuText E PgnHelp "Help" 0
menuText E PgnHelpPgn "PGN Help" 0
menuText E PgnHelpIndex "Index" 0
translate E PgnWindowTitle {Notation - game %u}

# Notation pane (PGN window) button tooltips:
translate E TBLookupTooltip {Tablebase Lookup on Lichess}
translate E LichessEvalTooltip {Lichess cloud evaluation for current position}
translate E LichessUploadTooltip {Upload game to Lichess.org}
translate E ChessComTooltip {Open game in Chess.com analysis board}
translate E ChessDBTooltip {Open current position in ChessDB.cn}
translate E LichessOpenExTooltip {Lichess Opening Explorer for current position}
translate E LichessMonitorTooltip {Pause/Resume live updates}

# Crosstable window menus:
menuText E CrosstabFile "File" 0
menuText E CrosstabFileText "Print to Text File..." 9
menuText E CrosstabFileHtml "Print to HTML File..." 9
menuText E CrosstabFileClose "Close Crosstable Window" 0
menuText E CrosstabEdit "Edit" 0
menuText E CrosstabEditEvent "Event" 0
menuText E CrosstabEditSite "Site" 0
menuText E CrosstabEditDate "Date" 0
menuText E CrosstabOpt "Display" 0
menuText E CrosstabOptAll "All-play-all" 0
menuText E CrosstabOptSwiss "Swiss" 0
menuText E CrosstabOptKnockout "Knockout" 0
menuText E CrosstabOptAuto "Auto" 1
menuText E CrosstabOptAges "Ages in Years" 8
menuText E CrosstabOptNats "Nationalities" 0
menuText E CrosstabOptRatings "Ratings" 0
menuText E CrosstabOptTitles "Titles" 0
menuText E CrosstabOptBreaks "Tie-Break Scores" 4
menuText E CrosstabOptDeleted "Include Deleted Games" 8
menuText E CrosstabOptColors "Colors (Swiss table only)" 0
menuText E CrosstabOptColumnNumbers "Numbered Columns (All-play-all table only)" 2
menuText E CrosstabOptGroup "Group Scores" 0
menuText E CrosstabSort "Sort" 0
menuText E CrosstabSortName "Name" 0
menuText E CrosstabSortRating "Rating" 0
menuText E CrosstabSortScore "Score" 0
menuText E CrosstabColor "Color" 0
menuText E CrosstabColorPlain "Plain Text" 0
menuText E CrosstabColorHyper "Hypertext" 0
menuText E CrosstabHelp "Help" 0
menuText E CrosstabHelpCross "Crosstable Help" 0
menuText E CrosstabHelpIndex "Help Index" 0
translate E SetFilter {Set Filter}
translate E AddToFilter {Add to Filter}
translate E Swiss {Swiss}
translate E Category {Category}

# Opening report window menus:
menuText E OprepFile "File" 0
menuText E OprepFileText "Print to Text File..." 9
menuText E OprepFileHtml "Print to HTML File..." 9
menuText E OprepFileOptions "Options..." 0
menuText E OprepFileClose "Close Report Window" 0
menuText E OprepFavorites "Favorites" 1
menuText E OprepFavoritesAdd "Add Report..." 0
menuText E OprepFavoritesEdit "Edit Report Favorites..." 0
menuText E OprepFavoritesGenerate "Generate Reports..." 0
menuText E OprepHelp "Help" 0
menuText E OprepHelpReport "Opening Report Help" 0
menuText E OprepHelpIndex "Help Index" 0

# Header search:
translate E HeaderSearch {Header Search}
translate E EndSideToMove {Side to move at end of game}
translate E GamesWithNoECO {Games with no ECO?}
translate E GameLength {Game length}
translate E FindGamesWith {Find games with flags}
translate E StdStart {Non-standard start}
translate E Promotions {Promotions}
translate E Variations {Variations}
translate E Annotations {Annotations}
translate E DeleteFlag {Delete flag}
translate E WhiteOpFlag {White opening}
translate E BlackOpFlag {Black opening}
translate E MiddlegameFlag {Middlegame}
translate E EndgameFlag {Endgame}
translate E NoveltyFlag {Novelty}
translate E PawnFlag {Pawn structure}
translate E TacticsFlag {Tactics}
translate E QsideFlag {Queenside play}
translate E KsideFlag {Kingside play}
translate E BrilliancyFlag {Brilliancy}
translate E BlunderFlag {Blunder}
translate E UserFlag {User}
translate E PgnContains {PGN contains text}
translate E PgnTag {Tag}
translate E TagContains {contains}
translate E TagValuesTip {List all the values of this tag (for example, all the annotators) and the number of games of each one}
translate E TagValuesNone {No game has the tag "%s".}
translate E TagValuesTotal {%1$s names, %2$s games}
translate E EcoCodesTotal {%1$s codes, %2$s games}
translate E TagValuesWritten {With text}
translate E TagValuesReplaceTip {Select one or more names in the list and replace them with this one}
translate E TagValuesConfirm {Change the tag "%1$s" of %2$s games to "%3$s"?}
translate E Variant {Variant}
translate E Annotator {Annotator}
translate E Cmnts {Annotated games only}

# Game list window:
translate E GlistNumber {Number}
translate E GlistWhite {White}
translate E GlistBlack {Black}
translate E GlistWElo {W-Elo}
translate E GlistBElo {B-Elo}
translate E GlistEvent {Event}
translate E GlistSite {Site}
translate E GlistRound {Round}
translate E GlistDate {Date}
translate E GlistYear {Year}
translate E GlistEDate {EventDate}
translate E GlistResult {Result}
translate E GlistLength {Length}
translate E GlistCountry {Country}
translate E GlistECO {ECO}
translate E GlistOpening {Opening}
translate E GlistEndMaterial {End-Material}
translate E GlistDeleted {Deleted}
translate E GlistFlags {Flags}
translate E GlistVars {Variations}
translate E GlistComments {Comments}
translate E GlistAnnos {Annotations}
translate E GlistStart {Start}
translate E GlistGameNumber {Game number}
translate E GlistAverageElo {Average Elo}
translate E GlistRating {Rating}
translate E GlistFindText {Find text}
translate E GlistMoveField {Move}
translate E GlistEditField {Configure}
translate E GlistAddField {Add}
translate E GlistDeleteField {Remove}
translate E GlistWidth {Width}
translate E GlistAlign {Align}
translate E GlistAlignL {Align: left}
translate E GlistAlignR {Align: right}
translate E GlistAlignC {Align: center}
translate E GlistColor {Color}
translate E GlistSep {Separator}
translate E GlistCurrentSep {-- Current --}
translate E GlistNewSort {New}
translate E GlistAddToSort {Add}

# base sorting
translate E GsortSort {Sort...}
translate E GsortDate {Date}
translate E GsortYear {Year}
translate E GsortEvent {Event}
translate E GsortSite {Site}
translate E GsortRound {Round}
translate E GsortWhiteName {White Name}
translate E GsortBlackName {Black Name}
translate E GsortECO {ECO}
translate E GsortResult {Result}
translate E GsortMoveCount {Move Count}
translate E GsortAverageElo {Average Elo}
translate E GsortCountry {Country}
translate E GsortDeleted {Deleted}
translate E GsortEventDate {Event Date}
translate E GsortWhiteElo {White Elo}
translate E GsortBlackElo {Black Elo}
translate E GsortComments {Comments}
translate E GsortVariations {Variations}
translate E GsortNAGs {NAGs}
translate E GsortAscending {Ascending}
translate E GsortDescending {Descending}
translate E GsortAdd {Add}
translate E GsortStore {Store}
translate E GsortLoad {Load}

# menu shown with right mouse button down on game list.
translate E GlistRemoveSelectedFromFilter {Remove Selected Games From Filter}
translate E GlistExportSelected {Export Selected Games...}
translate E GlistRemoveThisGameFromFilter  {Remove this game from Filter}
translate E GlistRemoveGameAndAboveFromFilter  {Remove game (and all above it) from Filter}
translate E GlistRemoveGameAndBelowFromFilter  {Remove game (and all below it) from Filter}
translate E GlistDeleteGame {(Un)Delete this game}
translate E GlistDeleteAllGames {Delete all games in filter}
translate E GlistUndeleteAllGames {Undelete all games in filter}
translate E GlistMergeGameInBase {Merge Game in}

# Maintenance window:
translate E DatabaseName {Database Name:}
translate E TypeIcon {Type Icon:}
translate E NumOfGames {Games:}
translate E NumDeletedGames {Deleted games:}
translate E NumFilterGames {Games in filter:}
translate E YearRange {Year range:}
translate E RatingRange {Rating range:}
translate E Description {Description}
translate E Flag {Flag}
translate E CustomFlags {Custom flags}
translate E DeleteCurrent {Delete current game}
translate E DeleteFilter {Delete filter games}
translate E DeleteAll {Delete all games}
translate E UndeleteCurrent {Undelete current game}
translate E UndeleteFilter {Undelete filter games}
translate E UndeleteAll {Undelete all games}
translate E DeleteTwins {Delete twin games}
translate E MarkCurrent {Mark current game}
translate E MarkFilter {Mark filter games}
translate E MarkAll {Mark all games}
translate E UnmarkCurrent {Unmark current game}
translate E UnmarkFilter {Unmark filter games}
translate E UnmarkAll {Unmark all games}
translate E Spellchecking {Spell-checking}
translate E Players {Players}
translate E Events {Events}
translate E Sites {Sites}
translate E Rounds {Rounds}
translate E DatabaseOps {Database operations}
translate E ReclassifyGames {ECO-classify games}
translate E CompactDatabase {Compact database}
translate E SortDatabase {Sort database}
translate E AddEloRatings {Add Elo ratings}
translate E AutoloadGame {Autoload game number}
translate E StripTags {Strip PGN tags}
translate E StripTag {Strip tag}
translate E Cleaner {Cleaner}
translate E CleanerHelp {
The Scid Cleaner will perform all the maintenance actions you select from the list below, on the current database.
Current settings in the ECO classification and twin deletion dialogs will apply if you select those functions.
}
translate E CleanerConfirm {
Once Cleaner maintenance is started, it cannot be interrupted!

This may take a long time on a large database, depending on the functions you have selected and their current settings.

Are you sure you want to commence the maintenance functions you selected?
}
# Twinchecker
translate E TwinCheckUndelete {to flip; "u" undeletes both)}
translate E TwinCheckprevPair {Previous pair}
translate E TwinChecknextPair {Next pair}
translate E TwinChecker {scidCommunity: Twin game checker}
translate E TwinCheckTournament {Games in tournament:}
translate E TwinCheckNoTwin {No twin  }
translate E TwinCheckNoTwinfound {No twin was detected for this game.\nTo show twins using this window, you must first use the "Delete twin games..." function. }
translate E TwinCheckTag {Share tags...}
translate E TwinCheckFound1 {Scid found $result twin games}
translate E TwinCheckFound2 { and set their delete flags}
translate E TwinCheckNoDelete {There are no games in this database to delete.}
translate E TwinCriteria1 { Your settings for finding twin games are potentially likely to\ncause non-twin games with similar moves to be marked as twins.}
translate E TwinCriteria2 {It is recommended that if you select "No" for "same moves", you should select "Yes" for the colors, event, site, round, year and month settings.\nDo you want to continue and delete twins anyway? }
translate E TwinCriteria3 {It is recommended that you specify "Yes" for at least two of the "same site", "same round" and "same year" settings.\nDo you want to continue and delete twins anyway?}
translate E TwinCriteriaConfirm {scidCommunity: Confirm twin settings}
translate E TwinChangeTag "Change the following game tags:\n\n"
translate E AllocRatingDescription "This command will use the current spellcheck file to add Elo ratings to games in this database. Wherever a player has no current rating but his/her rating at the time of the game is listed in the spellcheck file, that rating will be added."
translate E RatingOverride "Overwrite existing non-zero ratings"
translate E AddRatings "Add ratings to:"
translate E AddedRatings {Scid added $r Elo ratings in $g games.}

#Bookmark editor
translate E NewSubmenu "New submenu"

# Comment editor:
translate E AnnotationSymbols  {Annotation Symbols:}
translate E NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate E Comment {Comment:}
translate E Format {Format}
translate E Bold {Bold}
translate E Italic {Italic}
translate E Underline {Underline}
translate E TextColor {Text color...}
translate E CommentDefaultColor {Default comment color...}
translate E CommentFont {Font...}
translate E RemoveFormatting {Remove formatting}
translate E Family {Family}
translate E Size {Size}
translate E FontSizeWarning {Font size must be a positive integer.}
translate E Green {Green}
translate E Blue {Blue}
translate E Red {Red}
translate E Brown {Brown}
translate E CustomColor {Custom color...}
translate E InsertMark {Insert mark}
translate E InsertMarkHelp {
Insert/remove mark: Select color, type, square.
Insert/remove arrow: Right-click two squares.
}

# Nag buttons in comment editor:
translate E GoodMove {Good move}
translate E PoorMove {Poor move}
translate E ExcellentMove {Excellent move}
translate E Blunder {Blunder}
translate E InterestingMove {Interesting move}
translate E DubiousMove {Dubious move}
translate E WhiteDecisiveAdvantage {White has a decisive advantage}
translate E BlackDecisiveAdvantage {Black has a decisive advantage}
translate E WhiteClearAdvantage {White has a clear advantage}
translate E BlackClearAdvantage {Black has a clear advantage}
translate E WhiteSlightAdvantage {White has a slight advantage}
translate E BlackSlightAdvantage {Black has a slight advantage}
translate E WhiteCrushing {White has a crushing advantage}
translate E BlackCrushing {Black has a crushing advantage}
translate E Equality {Equality}
translate E Unclear {Unclear}
translate E Diagram {Diagram}
translate E OnlyMove {Only move}
translate E ActiveEquality {Equal chances, active position}
translate E WhiteInitiative {White has the initiative}
translate E BlackInitiative {Black has the initiative}
translate E WhiteAttack {White has the attack}
translate E BlackAttack {Black has the attack}
translate E BetterIs {Better is}
translate E WorseMove {Worse move}
translate E EquivalentMove {Equivalent move}

# Board search:
translate E BoardSearch {Board Search}
translate E FilterOperation {Operation on current filter:}
translate E SearchAllOpenDatabases {All open databases}
translate E SearchAllSkipped {The search stopped after an error. %d open database(s) were not searched.}

# Choosing the databases a search runs on:
translate E SelectDatabases {Databases}
translate E DBSelectTitle {Databases to search}
translate E SelectDBPreset {Preset:}
translate E DBColumnName {Name}
translate E DBColumnStatus {Status}
translate E DBColumnGames {Games}
translate E DBColumnMemory {Memory}
translate E DBColumnFile {File}
translate E DBColumnFolder {Folder}
translate E DBStatusOpen {Open #%s}
translate E DBStatusClosed {Not open}
translate E DBSelectNone {No database selected}
translate E DBSelectOne {%s (Database %s)}
translate E DBSelectOneClosed {%s (not open)}
translate E DBSelectMany {%s databases — %s not open}
translate E DBSelectPicked {%s selected — %s not open}
translate E DBSelectSearchMany {Searching %s databases' filters.}
translate E DBSelectFailedOpen {%s database(s) could not be opened and were not searched: %s}
translate E DBSelectSets {Views}
translate E DBSelectSetsHint {A view shows one search's result over several databases. Search again inside it to refine it.}
translate E DBSelectSet {View}
translate E DBSelectSetUse {Search this view}
translate E DBSelectSetClose {Close view}
translate E MergedListTitle {Merged game list}
translate E MergedViewTitle {View %s}
translate E MergedPrev {Previous page}
translate E MergedNext {Next page}
translate E MergedStatus {%s databases, %s games; showing %s}
translate E Number {Number}
translate E MergedCopyPgn {Copy games as PGN}
translate E MergedOneList {One list by default}
translate E MergedDatabases {Databases (%s)}
translate E MergedPagerAuto {Auto (%s rows)}
translate E MergedPagerAll {All games}
translate E MergedPagerCustom {Custom… %s}
translate E MergedPagerCustomAsk {Custom…}
translate E MergedPagerRows {Games per page:}
translate E MergedPagerPage {Page %s of %s}
translate E MergedMembersTitle {Databases}
translate E MergedMembersAdd {Add database…}
translate E MergedMembersRemove {Remove}
translate E MergedNoSet {This view is not the result of a search, so it has no databases to edit.}
translate E MergedChainGone {The searches that made this view are no longer available, so a database cannot be brought to the same result.}
translate E MergedReplay {Applying the searches to %s}
translate E MergedStaleDatabase {A database in this list was closed. Search again to refresh the list.}
translate E MergedFlagFailed {%s of %s games could not be changed: %s}
translate E SearchSetName {View %s · %s}
translate E DBPresetReplace {A preset with this name exists — Save replaces it.}
translate E DBPresetHint {Prefilled from the selected databases; edit the name to save a second preset over the same databases.}
translate E DBPresetDelete {Delete the preset "%s"?}
translate E SearchResultGone {The game this result came from is no longer in that database.}
translate E FilterAnd {AND (Restrict filter)}
translate E FilterOr {OR (Add to filter)}
translate E FilterIgnore {IGNORE (Reset filter)}
translate E FilterInvert {Invert}
translate E SearchType {Search type:}
translate E SearchBoardExact {Exact position (all pieces on same squares)}
translate E SearchBoardPawns {Pawns (same material, all pawns on same squares)}
translate E SearchBoardFiles {Files (same material, all pawns on same files)}
translate E SearchBoardAny {Any (same material, pawns and pieces anywhere)}
translate E SearchInRefDatabase { Search in reference database }
translate E LookInVars {Look in variations}

# Moves search:
translate E MovesSearchHint {SAN moves in order, e.g. e4 e5 Nf3. "?" matches any single move.}
translate E LastMoveIsMate {Last move is mate}

# Material search:
translate E MaterialSearch {Material Search}
translate E Material {Material}
translate E Patterns {Patterns}
translate E Zero {Zero}
translate E Any {Any}
translate E CurrentBoard {Current Board}
translate E CommonEndings {Common Endings}
translate E CommonPatterns {Common Patterns}
translate E MaterialDiff {Material difference}
translate E squares {squares}
translate E SameColor {Same color}
translate E OppColor {Opposite color}
translate E Either {Either}
translate E MoveNumberRange {Move number range}
translate E MatchForAtLeast {Match for at least}
translate E HalfMoves {half-moves}

# Common endings in material search:
translate E EndingPawns {Pawn endings}
translate E EndingRookVsPawns {Rook vs. Pawn(s)}
translate E EndingRookPawnVsRook {Rook and 1 Pawn vs. Rook}
translate E EndingRookPawnsVsRook {Rook and Pawn(s) vs. Rook}
translate E EndingRooks {Rook vs. Rook endings}
translate E EndingRooksPassedA {Rook vs. Rook endings with a passed a-pawn}
translate E EndingRooksDouble {Double Rook endings}
translate E EndingBishops {Bishop vs. Bishop endings}
translate E EndingBishopVsKnight {Bishop vs. Knight endings}
translate E EndingKnights {Knight vs. Knight endings}
translate E EndingQueens {Queen vs. Queen endings}
translate E EndingQueenPawnVsQueen {Queen and 1 Pawn vs. Queen}
translate E BishopPairVsKnightPair {Two Bishops vs. Two Knights middlegame}

# Common patterns in material search:
translate E PatternWhiteIQP {White IQP}
translate E PatternWhiteIQPBreakE6 {White IQP: d4-d5 break vs. e6}
translate E PatternWhiteIQPBreakC6 {White IQP: d4-d5 break vs. c6}
translate E PatternBlackIQP {Black IQP}
translate E PatternWhiteBlackIQP {White IQP vs. Black IQP}
translate E PatternCoupleC3D4 {White c3+d4 Isolated Pawn Couple}
translate E PatternHangingC5D5 {Black Hanging Pawns on c5 and d5}
translate E PatternMaroczy {Maroczy Center (with Pawns on c4 and e4)}
translate E PatternRookSacC3 {Rook Sacrifice on c3}
translate E PatternKc1Kg8 {O-O-O vs. O-O (Kc1 vs. Kg8)}
translate E PatternKg1Kc8 {O-O vs. O-O-O (Kg1 vs. Kc8)}
translate E PatternLightFian {Light-Square Fianchettos (Bishop-g2 vs. Bishop-b7)}
translate E PatternDarkFian {Dark-Square Fianchettos (Bishop-b2 vs. Bishop-g7)}
translate E PatternFourFian {Four Fianchettos (Bishops on b2,g2,b7,g7)}

# Game saving:
translate E SaveExtraTagsHint {Extra Tags: (example format: Annotator "Anand, V")}
translate E Today {Today}
translate E ClassifyGame {Classify game}

# Setup position:
translate E EmptyBoard {Empty board}
translate E InitialBoard {Initial board}
translate E Chess960Position: {Chess960 position (0-959):}
translate E SideToMove {Side to move}
translate E MoveNumber {Move number}
translate E Castling {Castling}
translate E EnPassantFile {En Passant file}
translate E ClearFen {Clear FEN}
translate E PasteFen {Paste FEN}

translate E SaveAndContinue {Save and continue}
translate E DiscardChangesAndContinue {Discard changes and continue}
translate E GoBack {Go back}

# Replace move dialog:
translate E ReplaceMove {Replace move}
translate E AddNewVar {Add new variation}
translate E NewMainLine {New Main Line}
translate E ReplaceMoveMessage {A move already exists here.

You can replace it, discarding all moves after it, or add your move as a new variation.

(You can avoid seeing this message in future by turning off the "Ask before replacing moves" option in the Options:Moves menu.)}

# Make database read-only dialog:
translate E ReadOnlyDialog {If you make this database read-only, no changes will be permitted.
No games can be saved or replaced, and no delete flags can be altered.
Any sorting or ECO-classification results will be temporary.

You can easily make the database writable again, by closing and reopening it.

Do you really want to make this database read-only?}

# Clear game dialog:
translate E ClearGameDialog {This game has been altered.

Do you really want to continue and discard the changes made to it?
}

# Exit dialog:
translate E ExitDialog {Do you really want to exit Scid?}
translate E ExitUnsaved {The following databases have unsaved game changes. If you exit now, these changes will be lost.}

# Import window:
translate E PasteCurrentGame {Paste current game}
translate E ImportHelp1 {Enter or paste a PGN-format game in the frame above.}
translate E ImportHelp2 {Any errors importing the game will be displayed here.}
translate E OverwriteExistingMoves {Overwrite existing moves ?}

# ECO Browser:
translate E ECOAllSections {all ECO sections}
translate E ECOSection {ECO section}
translate E ECOSummary {Summary for}
translate E ECOFrequency {Frequency of subcodes for}

# Opening Report:
translate E OprepReportFor {Report for}
translate E OprepTitle {Opening Report}
translate E OprepReport {Report}
translate E OprepGenerated {Generated by}
translate E OprepStatsHist {Statistics and History}
translate E OprepStats {Statistics}
translate E OprepStatAll {All report games}
translate E OprepStatBoth {Both rated}
translate E OprepStatSince {Since}
translate E OprepOldest {Oldest games}
translate E OprepNewest {Newest games}
translate E OprepPopular {Current popularity}
translate E OprepFreqAll {Frequency in all years:   }
translate E OprepFreq1   {In the  1 year  to today: }
translate E OprepFreq5   {In the  5 years to today: }
translate E OprepFreq10  {In the 10 years to today: }
translate E OprepEvery {once every %u games}
translate E OprepUp {up %u%s from all years}
translate E OprepDown {down %u%s from all years}
translate E OprepSame {no change from all years}
translate E OprepMostFrequent {Most frequent players}
translate E OprepMostFrequentOpponents {Most frequent opponents}
translate E OprepRatingsPerf {Ratings and Performance}
translate E OprepAvgPerf {Average ratings and performance}
translate E OprepWRating {White rating}
translate E OprepBRating {Black rating}
translate E OprepWPerf {White performance}
translate E OprepBPerf {Black performance}
translate E OprepHighRating {Games with highest average rating}
translate E OprepTrends {Result Trends}
translate E OprepResults {Result lengths and frequencies}
translate E OprepLength {Game length}
translate E OprepFrequency {Frequency}
translate E OprepWWins {White wins: }
translate E OprepBWins {Black wins: }
translate E OprepDraws {Draws:      }
translate E OprepWholeDB {whole database}
translate E OprepShortest {Shortest wins}
translate E OprepMovesThemes {Moves and Themes}
translate E OprepMoveOrders {Move orders reaching the report position}
translate E OprepMoveOrdersOne \
  {There was only one move order reaching this position:}
translate E OprepMoveOrdersAll \
  {There were %u move orders reaching this position:}
translate E OprepMoveOrdersMany \
  {There were %u move orders reaching this position. The top %u are:}
translate E OprepMovesFrom {Moves from the report position}
translate E OprepMostFrequentEcoCodes {Most frequent ECO codes}
translate E OprepThemes {Positional Themes}
translate E OprepThemeDescription {Frequency of themes in the first %u moves of each game}
translate E OprepThemeSameCastling {Same-side castling}
translate E OprepThemeOppCastling {Opposite castling}
translate E OprepThemeNoCastling {Both Kings uncastled}
translate E OprepThemeKPawnStorm {Kingside pawn storm}
translate E OprepThemeQueenswap {Queens exchanged}
translate E OprepThemeWIQP {White Isolated Queen Pawn}
translate E OprepThemeBIQP {Black Isolated Queen Pawn}
translate E OprepThemeWP567 {White Pawn on 5/6/7th rank}
translate E OprepThemeBP234 {Black Pawn on 2/3/4th rank}
translate E OprepThemeOpenCDE {Open c/d/e file}
translate E OprepTheme1BishopPair {Only one side has Bishop pair}
translate E OprepEndgames {Endgames}
translate E OprepReportGames {Report games}
translate E OprepAllGames    {All games}
translate E OprepEndClass {Material at the end of each game}
translate E OprepTheoryTable {Theory Table}
translate E OprepTableComment {Generated from the %u highest-rated games.}
translate E OprepExtraMoves {Extra note moves in theory table}
translate E OprepMaxGames {Maximum games in theory table}
translate E OprepMergeMoves {Move limit for merged games}
translate E OprepMergeUnique {Merge only unique games}
translate E OprepViewHTML {View HTML}

# Player Report:
translate E PReportTitle {Player Report}
translate E PReportColorWhite {with the White pieces}
translate E PReportColorBlack {with the Black pieces}
translate E PReportMoves {after %s}
translate E PReportOpenings {Openings}
translate E PReportClipbase {Empty clipbase and copy matching games to it}

# Piece Tracker window:
translate E TrackerSelectSingle {Left mouse button selects this piece.}
translate E TrackerSelectPair {Left mouse button selects this piece; right button also selects its sibling.}
translate E TrackerSelectPawn {Left mouse button selects this pawn; right button selects all 8 pawns.}
translate E TrackerStat {Statistic}
translate E TrackerGames {% games with move to square}
translate E TrackerTime {% time on each square}
translate E TrackerMoves {Moves}
translate E TrackerMovesStart {Enter the move number where tracking should begin.}
translate E TrackerMovesStop {Enter the move number where tracking should stop.}

# Game selection dialogs:
translate E SelectAllGames {All games in the database}
translate E SelectFilterGames {Only games in the filter}
translate E SelectTournamentGames {Only games in the current tournament}
translate E SelectOlderGames {Only older games}

# Delete Twins window:
translate E TwinsNote {To be twins, two games must at least have the same two players, and criteria you can set below. When a pair of twins is found, the shorter game is deleted. Hint: it is best to spellcheck the database before deleting twins, since it improves twin detection. }
translate E TwinsCriteria {Criteria: Twin games must have...}
translate E TwinsWhich {Examine which games}
translate E TwinsColors {Same player colors}
translate E TwinsEvent {Same event}
translate E TwinsSite {Same site}
translate E TwinsRound {Same round}
translate E TwinsYear {Same year}
translate E TwinsMonth {Same month}
translate E TwinsDay {Same day}
translate E TwinsResult {Same result}
translate E TwinsECO {Same ECO code}
translate E TwinsMoves {Same moves}
translate E TwinsPlayers {Comparing player names}
translate E TwinsPlayersExact {Exact match}
translate E TwinsPlayersPrefix {First 4 letters only}
translate E TwinsWhen {When deleting twin games}
translate E TwinsSkipShort {Ignore all games under 5 moves long}
translate E TwinsUndelete {Undelete all games first}
translate E TwinsSetFilter {Set filter to all deleted twin games}
translate E TwinsComments {Always keep games with comments}
translate E TwinsVars {Always keep games with variations}
translate E TwinsDeleteWhich {Delete game}
translate E TwinsDeleteShorter {Shorter game}
translate E TwinsDeleteOlder {Smaller game number}
translate E TwinsDeleteNewer {Larger game number}
translate E TwinsDelete {Delete games}

# Name editor window:
translate E NameEditType {Type of name to edit}
translate E NameEditSelect {Games to edit}
translate E NameEditReplace {Replace}
translate E NameEditWith {with}
translate E NameEditMatches {Matches: Press Ctrl+1 to Ctrl+9 to select}
translate E NameEditWildcard {Wildcard for names: * = any characters (1* = starts with 1, *Whelan = ends with Whelan)}

# Check games window:
translate E CheckGames {Check games}
translate E CheckGamesWhich {Check games}
translate E CheckAll {All games}
translate E CheckSelectFilterGames {Only games in filter}

# Classify window:
translate E Classify {Classify}
translate E ClassifyWhich {ECO-Classify which games}
translate E ClassifyAll {All games (overwrite old ECO codes)}
translate E ClassifyYear {All games played in the last year}
translate E ClassifyMonth {All games played in the last month}
translate E ClassifyNew {Only games with no ECO code yet}
translate E ClassifyCodes {ECO Codes to use}
translate E ClassifyBasic {Basic codes only ("B12", ...)}
translate E ClassifyExtended {Scid extensions ("B12j", ...)}
translate E ClassifyResult {ECO classification complete: $result game(s) updated.}

# Compaction:
translate E NameFile {Name file}
translate E GameFile {Game file}
translate E Names {Names}
translate E Unused {Unused}
translate E SizeKb {Size (kb)}
translate E CurrentState {Current State}
translate E AfterCompaction {After compaction}
translate E CompactNames {Compact name file}
translate E CompactGames {Compact game file}
translate E NoUnusedNames "There are no unused names, so the name file is already fully compacted."
translate E NoUnusedGames "The game file is already fully compacted."
translate E GameFileCompacted {The game file for the database was compacted.}

# Sorting:
translate E SortCriteria {Criteria}
translate E AddCriteria {Add criteria}
translate E CommonSorts {Common sorts}
translate E Sort {Sort}

# Exporting:
translate E AddToExistingFile {Add games to an existing file}
translate E ExportComments {Export comments}
translate E ExportVariations {Export variations}
translate E IndentComments {Indent comments}
translate E IndentVariations {Indent variations}
translate E ExportColumnStyle {Column style (one move per line)}
translate E ExportSymbolStyle {Symbolic annotation style:}
translate E ExportStripMarks {Strip square/arrow mark\ncodes from comments}
translate E OptionsExportEol {Line endings:}
translate E OptionsExportEolNative {Native}
translate E OptionsPGNExport {PGN Export}
translate E OptionsTagOrderIntro {Order of the remaining PGN tags when writing a game. The Seven Tag Roster is always written first, per the PGN standard.}
translate E OptionsTagOrderStr {Seven Tag Roster (fixed): Event, Site, Date, Round, White, Black, Result}
translate E OptionsTagOrderWhite {White rating}
translate E OptionsTagOrderBlack {Black rating}
translate E OptionsTagOrderOthers {Other tags}
translate E OptionsTagOrderSort {Sort other tags alphabetically (otherwise original order)}
translate E Up {Up}
translate E Down {Down}

# Goto game/move dialogs:
translate E LoadGameNumber {Enter the game number to load:}
translate E GotoMoveNumber {Goto move number:}

# Copy games dialog:
translate E CopyAllGames {Copy all games to}
translate E CopyGames {Copy games}
translate E CopyConfirm {
 Do you really want to copy
 the [::utils::thousands $nGamesToCopy] filtered games
 in the database "$fromName"
 to the database "$targetName"?
}
translate E CopyErr {Cannot copy games}
translate E CopyErrSource {the source database}
translate E CopyErrTarget {the target database}
translate E CopyErrNoGames {has no games in its filter}
translate E CopyErrReadOnly {is read-only}
translate E CopyErrNotOpen {is not open}

# Colors:
translate E LightSquares {Light squares}
translate E DarkSquares {Dark squares}
translate E PickColorFromScreen {Pick color from screen}
translate E SaveCurrentColors {Save current colors}
translate E SaveCurrentColorsHint {Add the current board colors to the preset list}
translate E RemoveSavedColor {Remove this saved color preset}
translate E ColorPresetExists {Those colors are already saved as preset %d}
translate E SelectedSquares {Selected squares}
translate E SuggestedSquares {Suggested move squares}
translate E WhitePieces {White pieces}
translate E BlackPieces {Black pieces}
translate E WhiteBorder {White border}
translate E BlackBorder {Black border}

# Novelty window:
translate E FindNovelty {Find Novelty}
translate E Novelty {Novelty}
translate E NoveltyInterrupt {Novelty search interrupted}
translate E NoveltyNone {No novelty was found for this game}
translate E NoveltyHelp {Scid will find the first move of the current game that reaches a position not found in the selected database or in the ECO openings book.}

# Sounds configuration:
translate E SoundsFolder {Sound Files Folder}
translate E SoundsFolderHelp {The folder should contain the files King.wav, a.wav, 1.wav, etc}
translate E SoundsTheme {Sound theme}
translate E SoundsThemeDefault {Default (Scid)}
translate E SoundsThemeHelp {Move/event sounds come from the selected theme. To add a custom theme, copy a folder of your own sounds into the themes directory.}
translate E SoundsAnnounceOptions {Move Announcement Options}
translate E SoundsAnnounceNew {Announce new moves as they are made}
translate E SoundsMoveSoundOnly {Move sound only (disable announcements)}
translate E SoundsAnnounceForward {Announce moves when moving forward one move}
translate E SoundsAnnounceBack {Announce when retracting or moving back one move}
translate E SoundsAnnotationCues {Sound cues for annotations (!!, !, !?, ?!, ?, ??) and comments when moving forward}
translate E SoundsSoundDisabled {Scid could not find the Snack audio package at startup;\nSound is disabled.}

# Upgrading databases:
translate E Upgrading {Upgrading}
translate E ConfirmOpenNew {
This is an old-format (Scid 3) database that cannot be opened in Scid 4, but a new-format (Scid 4) version has already been created.

Do you want to open the new-format version of the database?
}
translate E ConfirmUpgrade {
This is an old-format (Scid 3) database. A new-format version of the database must be created before it can be used in Scid 4.

Upgrading will create a new version of the database and after that remove the original files.

This may take a while, but it only needs to be done one time. You can cancel if it takes too long.

Do you want to upgrade this database now?
}

# Recent files options:
translate E RecentFilesMenu {Number of recent files in File menu}
translate E RecentFilesExtra {Number of recent files in extra submenu}

# My Player Names options:
translate E MyPlayerNamesDescription {Enter a list of preferred player names below, one name per line. Wildcards (e.g. "?" for any single character, "*" for any sequence of characters) are permitted.
Every time a game with a player in the list is loaded, the main window chessboard will be rotated if necessary to show the game from that players perspective.
}

# Computer Tournament:
translate E configComp {Configure Tournament}
translate E Tournament {Tournament}
translate E Available {Available}
translate E Selected {Selected}
translate E RoundRobin {Round Robin}
translate E Gauntlet {Gauntlet}
translate E CompGameNext {Next game:}
translate E TimeperGame {Time per\nGame}
translate E TimeperMove {Time per\nMove}
translate E compStoreTime {Store Time: }
translate E Clock {Clock}
translate E compConcurrent {Concurrent games: }
translate E compShowBoards {Show Boards}
translate E compCarousel {Carousel system}
translate E compSaveEval {Save evaluation}
translate E compCanceledGames {Canceled or timed out games:}
translate E Replay {Replay}
translate E compStart {Start}
translate E compSave {Save after every game}
translate E compStop {Stop after end\nof act. game}
translate E compRunning {Tournament in progress}
translate E Restart {Restart}
translate E compFinished {Tournament finished}
translate E compStopped {Tournament stopped}
translate E compForceDraw {Force Draw}
translate E compForceResign {Force Resign}
translate E compAfterMove {After move:}
translate E compNumMoves {Num Moves:}
translate E compScoreLess {Score <:}
translate E compScoreGreater {Score >:}
translate E compRepeatReverse {Repeat reverse}

#Coach
translate E showblunderexists {show blunder exists}
translate E showblundervalue {show blunder value}
translate E showscore {show score}
translate E coachgame {coach game}
translate E white {white}
translate E black {black}
translate E both {both}
translate E configurePlayEngine {Play versus Engine}
translate E UseChessClock {Use chess clock}
translate E Play {Play}
translate E Noblunder {No blunder}
translate E blunder {blunder}
translate E Noinfo {-- No info --}
translate E moveblunderthreshold {move is a blunder if loss is greater than}
translate E limitanalysis {limit engine analysis time}
translate E seconds {seconds}
translate E Abort {Abort}
translate E Resume {Resume}
translate E OutOfOpening {Out of opening}
translate E NotFollowedLine {You did not follow the line}
translate E DoYouWantContinue {Do you want yo continue ?}
translate E CoachIsWatching {Coach is watching}
translate E Ponder {Permanent thinking}
translate E LimitELO {Limit ELO strength}
translate E DubiousMovePlayedTakeBack {Dubious move played, do you want to take back ?}
translate E WeakMovePlayedTakeBack {Weak move played, do you want to take back ?}
translate E BadMovePlayedTakeBack {Bad move played, do you want to take back ?}
translate E Iresign {I resign}
translate E ResultSaved {Result saved}
translate E yourmoveisnotgood {your move is not good}
translate E EndOfVar {End of variation}
translate E Openingtrainer {Opening trainer}
translate E DisplayCM {Display candidate moves}
translate E DisplayCMValue {Display candidate moves value}
translate E DisplayOpeningStats {Show statistics}
translate E ShowReport {Show report}
translate E NumberOfGoodMovesPlayed {good moves played}
translate E NumberOfDubiousMovesPlayed {dubious moves played}
translate E NumberOfMovesPlayedNotInRepertoire {moves played not in repertoire}
translate E NumberOfTimesPositionEncountered {times position encountered}
translate E PlayerBestMove  {Allow only best moves}
translate E OpponentBestMove {Opponent plays best moves}
translate E OnlyFlaggedLines {Only flagged lines}
translate E resetStats {Reset statistics}
translate E Repertoiretrainingconfiguration {Repertoire training configuration}
translate E Loadingrepertoire {Loading repertoire}
translate E Movesloaded {Moves loaded}
translate E Repertoirenotfound {Repertoire not found}
translate E Openfirstrepertoirewithtype {Open first a repertoire database with icon/type set to the right side}
translate E Movenotinrepertoire {Move not in repertoire}
translate E PositionsInRepertoire {Positions in repertoire}
translate E PositionsNotPlayed {Positions not played}
translate E PositionsPlayed {Positions played}
translate E Success {Success}
translate E DubiousMoves {Dubious moves}
translate E OutOfRepertoire {OutOfRepertoire}
translate E ConfigureTactics {Configure tactics}
translate E ResetScores {Reset scores}
translate E LoadingBase {Loading base}
translate E Tactics {Tactics}
translate E ShowSolution {Show solution}
translate E NextExercise {Next exercise}
translate E PrevExercise {Previous exercise}
translate E StopTraining {Stop training}
translate E Next {Next}
translate E ResettingScore {Resetting score}
translate E LoadingGame {Loading game}
translate E MateFound {Mate found}
translate E BestSolutionNotFound {Best solution NOT found !}
translate E MateNotFound {Mate not found}
translate E ShorterMateExists {Shorter mate exists}
translate E ScorePlayed {Score played}
translate E Expected {expected}
translate E ChooseTrainingBase {Choose training base}
translate E Thinking {Thinking}
translate E AnalyzeDone {Analyze done}
translate E WinWonGame {Win won game}
translate E TacticsEngineStartFail {Could not start the tactics engine: %s}
translate E TacticsEngineGone {The tactics engine stopped: %s}
translate E TacticsNoAssessment {The engine returned no assessment for this position}
translate E Lines {Lines}
translate E ConfigureUCIengine {Configure UCI engine}
translate E SpecificOpening {Specific opening}
translate E StartNewGame {Start new game}
translate E Opening {Opening}
translate E StartFromCurrentPosition {Start from current position}
translate E ShowDigitalClock {Show digital clock}
translate E ClockFromGame {Start from the time recorded in the game}
translate E ClocksContinued {Clocks continued from the game}
translate E ClocksRestarted {Clocks restarted}
translate E FixedDepth {Fixed depth}
translate E Nodes {Nodes}
translate E Depth {Depth}
translate E Time {Time}
translate E SecondsPerMove {Seconds per move}
translate E Engine {Engine}
translate E TimeMode {Time mode}
translate E TimeBonus {Time + bonus}
translate E TimeMin {min}
translate E TimeSec {sec}
translate E AllExercisesDone {All exercises done}
translate E FindOpeningErrors {Find opening errors}
translate E MarkTacticalExercises {Mark tactical exercises}
translate E UseBook {Use book}
translate E MultiPV {Multiple variations}
translate E Hash {Hash memory}
translate E OwnBook {Use engine book}
translate E BookFile {Opening book}
translate E AddScoreToShortAnnotations {Add score to annotations}
translate E AddScoreToAllMoves {Add score to all moves}
translate E Export {Export}
translate E BookPartiallyLoaded {Book partially loaded}
# Opening names used in tacgame.tcl
translate E Reti {Reti}
translate E English {English}
translate E d4Nf6Miscellaneous {1.d4 Nf6 Miscellaneous}
translate E Trompowsky {Trompowsky}
translate E Budapest {Budapest}
translate E OldIndian {Old Indian}
translate E BenkoGambit {Benko Gambit}
translate E ModernBenoni {Modern Benoni}
translate E DutchDefence {Dutch Defence}
translate E Scandinavian {Scandinavian}
translate E AlekhineDefence {Alekhine Defence}
translate E Pirc {Pirc}
translate E CaroKann {Caro-Kann}
translate E CaroKannAdvance {Caro-Kann Advance}
translate E Sicilian {Sicilian}
translate E SicilianAlapin {Sicilian Alapin}
translate E SicilianClosed {Sicilian Closed}
translate E SicilianRauzer {Sicilian Rauzer}
translate E SicilianDragon {Sicilian Dragon}
translate E SicilianScheveningen {Sicilian Scheveningen}
translate E SicilianNajdorf {Sicilian Najdorf}
translate E OpenGame {Open Game}
translate E Vienna {Vienna}
translate E KingsGambit {King's Gambit}
translate E RussianGame {Russian Game}
translate E ItalianTwoKnights {Italian/Two Knights}
translate E Spanish {Spanish}
translate E SpanishExchange {Spanish Exchange}
translate E SpanishOpen {Spanish Open}
translate E SpanishClosed {Spanish Closed}
translate E FrenchDefence {French Defence}
translate E FrenchAdvance {French Advance}
translate E FrenchTarrasch {French Tarrasch}
translate E FrenchWinawer {French Winawer}
translate E FrenchExchange {French Exchange}
translate E QueensPawn {Queen's Pawn}
translate E Slav {Slav}
translate E QGA {QGA}
translate E QGD {QGD}
translate E QGDExchange {QGD Exchange}
translate E SemiSlav {Semi-Slav}
translate E QGDwithBg5 {QGD with Bg5}
translate E QGDOrthodox {QGD Orthodox}
translate E Grunfeld {Grünfeld}
translate E GrunfeldExchange {Grünfeld Exchange}
translate E GrunfeldRussian {Grünfeld Russian}
translate E Catalan {Catalan}
translate E CatalanOpen {Catalan Open}
translate E CatalanClosed {Catalan Closed}
translate E QueensIndian {Queen's Indian}
translate E NimzoIndian {Nimzo-Indian}
translate E NimzoIndianClassical {Nimzo-Indian Classical}
translate E NimzoIndianRubinstein {Nimzo-Indian Rubinstein}
translate E KingsIndian {King's Indian}
translate E KingsIndianSamisch {King's Indian Sämisch}
translate E KingsIndianMainLine {King's Indian Main Line}

# FICS
translate E ConfigureFics {Configure FICS}
translate E FICSGuest {Login as Guest}
translate E FICSServerPort {Server port}
translate E FICSServerAddress {IP Address}
translate E FICSRefresh {Refresh}
translate E FICSTimesealPort {Timeseal port}
translate E FICSSilence {Console filter}
translate E FICSOffers {Offers}
translate E FICSConsole {Console}
translate E FICSGames {Games}
translate E FICSUnobserve {Stop observing game}
translate E FICSProfile {Display your history and profile}
translate E FICSRelayedGames {Relayed games}
translate E FICSFindOpponent {Find opponent}
translate E FICSTakeback {Takeback}
translate E FICSTakeback2 {Takeback 2}
translate E FICSInitTime {Initial time (min)}
translate E FICSIncrement {Increment (sec)}
translate E FICSRatedGame {Rated Game}
translate E FICSAutoColour {automatic}
translate E FICSManualConfirm {confirm manually}
translate E FICSFilterFormula {Filter with formula}
translate E FICSIssueSeek {Issue seek}
translate E FICSChallenge {Challenge}
translate E FICSAccept {Do you accept ?}
translate E FICSDecline {decline}
translate E FICSColour {Colour}
translate E FICSSend {send}
translate E FICSConnect {Connect}
translate E FICSdefaultuservars {Use default variables}
translate E FICSObserveconfirm {Do you want to observe game}
translate E FICSpremove {Enable premove}
translate E FICSObserve {Observe}
translate E FICSRatedGames {Rated Games}
translate E FICSUnratedGames {Unrated Games}
translate E FICSRated {Rated}
translate E FICSUnrated {Unrated}
translate E FICSRegisteredPlayer {Registered player only}
translate E FICSFreePlayer {Free player only}
translate E FICSNetError {Network error\nCan't connect to }
translate E OptionsFICS {FICS}
translate E FICSTerminalColor {Terminal color}
translate E FICSTextColor {Text color}

# Game review

# Correspondence Chess Dialogs:
translate E CCDlgCGeneraloptions {General Options}
translate E CCDlgLoginName  {Login Name:}
translate E CCDlgPassword   {Password:}
translate E CCDlgShowPassword {Show password}

# Rotate the board (board context menu)
translate E IERotate  {Rotate}

translate E Board {Board}
translate E showGameInfo {Show game info}
translate E autoResizeBoard {Automatic resize of board}
translate E DockTop {Move to top}
translate E DockBottom {Move to bottom}
translate E DockLeft {Move to left}
translate E DockRight {Move to right}
translate E Undock {Undock}
translate E Dock {Dock}

# Switcher window
translate E AboutDatabase {About This Database}
translate E ChangeIcon {Choose database icon...}
translate E NewGameListWindow {New Game List Window}
translate E LoadatStartup {Load at startup}

# Gamelist window
translate E ShowHideDB {Show/Hide databases}
translate E ChangeFilter {Change filter}
translate E ChangeLayout {Load/Save/Change sorting criteria and column layout}
translate E ShowHideStatistic {Show/Hide statistics}
translate E BoardFilter {Show only games that matches the current board position}
translate E CopyGameTo {Copy Game to}
translate E FindBar {Find Bar}
translate E FindCurrentGame {Find current game}
translate E DeleteGame {Delete game}
translate E UndeleteGame {Undelete game}
translate E ResetSort {Reset sort}
translate E LayoutExists {Layout '%s' already exists.}
translate E ConfirmDeleteLayout {Are you sure you want to delete the layout '%s'?}
translate E NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate E ConfirmStripGames {Strip annotations from %d selected game(s)?}

translate E ConvertNullMove {Convert null moves to comments}
translate E ExportNagComments {Write symbols Lichess ignores (better move, worse move...) as comments}
translate E SetupBoard {Setup Board}
translate E Rotate {Rotate}
translate E SwitchColors {Switch colors}
translate E FlipBoard {Flip Board}
translate E Board3D {3D Board}
translate E Board3DReset {Reset}
translate E Board3DResetTip {Reset camera to default view}
translate E Board3DZoomIn {Zoom In}
translate E Board3DZoomOut {Zoom Out}
translate E Board3DDragToRotate {Drag to rotate}
translate E Board3DScrollToZoom {Scroll to zoom}
translate E ImportPGN {Import PGN game}
translate E ImportingFiles {Importing PGN files in}
translate E ImportingFrom {Importing from}
translate E ImportingIn {Import games in}
translate E ChessBaseDatabases {ChessBase databases}
translate E ExportToChessBase {Export to ChessBase}
translate E ChessBaseExportNote {Creates a ChessBase database in the 2CBH format, which opens in ChessBase 17 (2022) and later.}
translate E ExportingTo {Exporting to}
translate E Exported {Exported}
translate E ExportLeftOut {Left out, ChessBase cannot store them: %d tags, %d extra NAGs, %d squares or arrows not green, yellow or red.}
translate E ImportExportFolderTitle {Import or Export Databases}
translate E SourceFolder {Source folder:}
translate E DestinationFolder {Destination folder:}
translate E KeepFolderStructure {Keep the folder structure}
translate E KeepFolderStructureHelp {Each subfolder of the source gets the same subfolder in the destination.}
translate E AllInOneFolder {All in one folder}
translate E AllInOneFolderHelp {Every database goes straight into the destination folder; repeated names get _2, _3...}
translate E ConvertFolderNote {Every .pgn, .2cbh and .cbh file, subfolders included, becomes a new Scid database (.si5). Databases already in the destination are left untouched.}
translate E FolderImport {Import: PGN and ChessBase files become Scid databases}
translate E FolderExport {Export: Scid databases become ChessBase databases (2CBH)}
translate E ExportFolderNote {Every Scid database (.si5), subfolders included, becomes a new ChessBase database (.2cbh). Databases already in the destination are left untouched.}
translate E Convert {Convert}
translate E ChooseBothFolders {Choose an existing source folder and an existing destination folder.}
translate E AlreadyExistsSkipped {skipped, already exists}
translate E CannotRemoveFile {Could not remove a partial database file:}
translate E ConvertFolderDone {Databases created: %d, skipped: %d, failed: %d.}
translate E PgnAndChessBase {PGN and ChessBase files}
translate E ImportErrorsWarnings {Errors/warnings:}
translate E NoImportErrorsWarnings {with no errors or warnings.}
translate E UseLastTag {Use last\ngame's tags}
translate E Random {Random}
translate E BackToMainline {Go back to mainline}
translate E LeaveVariant {Leave variant}
translate E Autoplay {Autoplay}
translate E ShowHideCoords {Show/Hide Coord.}
translate E ShowHideEvalBar {Show/Hide Evaluation Bar}
translate E ShowHideMaterial {Show/Hide Material}
translate E SelectMarker {Select Marker}
translate E FullScreen {Full Screen}
translate E FilterStatistic {Filter Statistics}
translate E MakeCorrections {Make Corrections}
translate E Surnames {Surnames}
translate E Ambiguous {Ambiguous}

#Preferences Dialog
translate E OptionsToolbar "Toolbar"
translate E OptionsBoard "Chessboard"
translate E OptionsAnalysis {Analysis}
translate E OptionsSearch {Search}
translate E OptionsSearchKeepAbove {Keep search windows above the main window}
translate E OptionsSearchCloseAfter {Close a search window after a search}
translate E OptionsMisc {Misc.}
translate E OptionsQuickFindOwnRow {Place Quick Find bar on its own row}
translate E OptionsQuickFindOwnRowDesc {Show the Quick Find search bar on a separate row below the menu bar instead of beside Help in the top bar.}
translate E OptionsEvalBarRange {Evaluation Bar Range}
translate E OptionsBoardSize "Board size"
translate E OptionsBoardPieces "Piece Style"
translate E OptionsInternationalization "Internationalization"
translate E OptionsTablebaseDir "Select up to 4 table base folders:"

# Evaluation bar
translate E BestMoveArrow "Best move arrow"
translate E NewLocalEngine "+ New engine ..."

# Batch Annotate
translate E BatchAnnotate {Batch Annotate}
translate E BatchEngineSelection {Engine Selection}
translate E BatchChessEngine {Chess Engine:}
translate E BatchNumberOfInstances {Number of Instances:}
translate E BatchTimePerMove {Time per move (sec):}
translate E BatchAnnotateBlunders {Annotate blunders only}
translate E BatchBlunderThreshold {Blunder threshold:}
translate E BatchVariationLength {Variation length (moves):}
translate E BatchOpeningBook {Opening Book}
translate E BatchUseBook {Use Book}
translate E BatchAnnotateVariations {Annotate variations}
translate E BatchShortAnnotations {Short annotations}
translate E BatchAddScoreToShort {Add score to short annotations}
translate E BatchClearOld {Clear old comments and variations}
translate E BatchInitializingEngines {Initializing engines...}
translate E BatchAnalyzingGames {Analyzing Games...}
translate E BatchProgress {Batch Annotate Progress}
translate E BatchComplete {Batch Annotation Complete!}
translate E BatchCancelled {Batch Annotation Cancelled}
translate E BatchStart {Start}
translate E BatchCancel {Cancel}
translate E BatchCompleted {completed}
translate E BatchGames {games}
translate E BatchProcessed {processed}
translate E BatchUnscoredPlies {plies with no verdict: %s}
translate E TablebaseWindow {Tablebase Window}
translate E TBWinMoves {--- Winning Moves ---}
translate E TBDrawMoves {--- Drawing Moves ---}
translate E TBLossMoves {--- Losing Moves ---}
translate E TBUnknownMoves {--- Unknown Moves ---}
translate E TBNoMoves {No legal moves found.}
translate E TBTooMany {Too many pieces. Lichess tablebase supports up to 7 pieces.}
translate E TBQuerying {Querying Lichess API...}
translate E TBError {Error launching curl to query Lichess.}
translate E TBQueryError {Invalid response from tablebase API.}
translate E TBNotFound {Position not found in tablebase or API error.}
translate E TBCategory {Position Category:}
translate E TBTrainingHidden {(Training mode; results are hidden)}
translate E TBRefresh {Refresh}
translate E TBLookupTitle {Tablebase Lookup}
translate E TBResultTitle {Lichess Endgame Tablebase Result}
translate E TBPosition {Position:}
translate E TBBestMove {Best Move: %s}
translate E TBLookupFailed {Failed to query tablebase: %s}
translate E TBEmptyResponse {The tablebase returned an empty response.\n\nThis usually means the request was blocked (proxy, firewall or antivirus) or the network connection failed. Please try again.}
translate E TBUnexpectedResponse {Unexpected response from the tablebase:}
translate E TBNoCategory {Could not read the tablebase response (no category field):}
translate E TBWin {This position is **winning** for %s.}
translate E TBWinDTZ {The position can be won in %s halfmoves to the next capture or pawn move.}
translate E TBWinMate {Forced mate in %s halfmoves.}
translate E TBLoss {This position is **losing** for %s (winning for %s).}
translate E TBLossDTZ {%s can win in %s halfmoves to the next capture or pawn move.}
translate E TBLossMate {%s has a forced mate in %s halfmoves.}
translate E TBDraw {This position is a **draw** with perfect play.}
translate E TBCursedWin {This position is a **cursed win** for %s.}
translate E TBCursedWinWhy {While technically winning, the 50-move rule will be reached before conversion unless the opponent makes a mistake.}
translate E TBBlessedLoss {This position is a **blessed loss** for %s.}
translate E TBBlessedLossWhy {While technically losing, %s can force a draw by the 50-move rule with perfect defense.}
translate E TBMaybeWin {This position is a **likely win** for %s (partial 8-man analysis).}
translate E TBMaybeWinWhy {The tablebase analysis is incomplete for this 8-man position, but the available data suggests a winning position.}
translate E TBMaybeLoss {This position is a **likely loss** for %s (partial 8-man analysis).}
translate E TBMaybeLossWhy {The tablebase analysis is incomplete for this 8-man position, but the available data suggests a losing position.}
translate E TBDistanceToConversion {Distance to conversion: %s halfmoves.}
translate E TBOutsideCoverage {This position is outside the tablebase coverage.}
translate E TBSyzygyWin {This position is **winning** for %s, but the 50-move rule may allow a draw.}
translate E TBSyzygyWinWhy {The tablebase's distance to the next capture or pawn move is rounded, so it cannot tell whether the win arrives in time.}
translate E TBSyzygyLoss {This position is **losing** for %s, but the 50-move rule may allow a draw.}
translate E TBSyzygyLossWhy {The tablebase's distance to the next capture or pawn move is rounded, so it cannot tell whether %s wins in time.}

# ICCF (International Correspondence Chess Federation)
menuText E ToolsTrainICCF "Play on ICCF" 0 {Play on ICCF}
translate E ICCFTitle {Play on ICCF}
translate E ICCFLogin {Username}
translate E ICCFPassword {Password}
translate E ICCFConnect {Connect}
translate E ICCFClose {Close}
translate E ICCFUpdateGames {Update Games}
translate E ICCFSendMoves {Send Moves}
translate E ICCFEvaluate {Evaluate}
translate E ICCFEvaluating {Evaluating game %s of %s...}
translate E ICCFEvaluated {Evaluated: %s moves added, %s skipped, %s failed}
translate E ICCFEvaluateNoEngine {No engine is available. Assign an engine to the F2 shortcut in Configure Engines first.}
translate E ICCFYourMessage {Your Message}
translate E ICCFGameID {Game}
translate E ICCFOpponent {Opponent}
translate E ICCFEvent {Event}
translate E ICCFLastMove {Last Move}
translate E ICCFSent {Sent}
translate E ICCFYourMove {Your Move}
translate E ICCFOfferDraw {Offer Draw}
translate E ICCFResign {Resign}
translate E ICCFWaiting {Waiting}
translate E ICCFYourTurn {Your Turn}
translate E ICCFCredentialsNeeded {Please enter your ICCF username and password.}
translate E ICCFUpdating {Fetching games from ICCF server...}
translate E ICCFGamesUpdated {Games: %s added, %s moves updated, %s up to date}
translate E ICCFSendingMoves {Sending moves to ICCF server...}
translate E ICCFMovesSent {Moves sent: %s successful, %s failed}
translate E ICCFNoGamesFound {No games found.}
translate E ICCFFilterError {Filter error.}
translate E ICCFConnectionFailed {Failed to connect to ICCF server. Check your network.}
translate E ICCFAuthFailed {Authentication failed. Check your username and password.}
translate E ICCFNeedUpdate {Please press "Update Games" first to fetch current game data from the server.}
translate E ICCFNoDatabase {No database is currently open. Please open a database first.}
translate E ICCFMyTime {My Clock}
translate E ICCFOppTime {Opp Clock}
translate E ICCFDrawOffered {Draw Offered}
# LSS (Lechenicher SchachServer)
menuText E ToolsTrainLSS "Play on LSS" 0 {Play on Lechenicher SchachServer}
translate E LSSTitle {Play on LSS - Lechenicher SchachServer}
translate E LSSConfigure {Configure LSS}
translate E LSSServer {LSS Server}
translate E LSSLogin {Username}
translate E LSSPassword {Password}
translate E LSSConnect {Connect}
translate E LSSClose {Close}
translate E LSSUpdateGames {Update Games}
translate E LSSSendMoves {Send Moves}
translate E LSSEvaluate {Evaluate}
translate E LSSEvaluating {Evaluating game %s of %s...}
translate E LSSEvaluated {Evaluated: %s moves added, %s skipped, %s failed}
translate E LSSEvaluateNoEngine {No engine is available. Assign an engine to the F2 shortcut in Configure Engines first.}
translate E LSSGamesList {Games List}
translate E LSSOpponentMessage {Opponent's Message}
translate E LSSYourMessage {Your Message}
translate E LSSGameID {Game}
translate E LSSOpponent {Opponent}
translate E LSSTime {Time}
translate E LSSWhiteElo {WElo}
translate E LSSBlackElo {BElo}
translate E LSSEvent {Event}
translate E LSSLastMove {Last Move}
translate E LSSSent {Sent}
translate E LSSYourMove {Your Move}
translate E LSSOfferDraw {Offer Draw}
translate E LSSResign {Resign}
translate E LSSWaiting {Waiting}
translate E LSSYourTurn {Your Turn}
translate E LSSCredentialsNeeded {Please enter your LSS username and password.}
translate E LSSUpdating {Fetching games from LSS server...}
translate E LSSGamesUpdated {Games: %s added, %s moves updated, %s up to date}
translate E LSSSendingMoves {Sending moves to LSS server...}
translate E LSSMovesSent {Moves sent: %s successful, %s failed}
translate E LSSNoGamesFound {No games found.}
translate E LSSFilterError {Filter error.}
translate E LSSConnectionFailed {Failed to connect to LSS server. Check your network.}
translate E LSSAuthFailed {Authentication failed. Check your username and password.}
translate E LSSNeedUpdate {Please press "Update Games" first to fetch current game data from the server.}
translate E LSSNoDatabase {No database is currently open. Please open a database first.}
translate E LSSGameNumber {LSS}
translate E LSSMyTime {My Clock}
translate E LSSOppTime {Opp Clock}
translate E LSSDrawOffered {Draw Offered}

# RTF Export and Import
translate E RtfExportTitle {Export to RTF File}
translate E RtfExportError {Error exporting to RTF}
translate E RtfImportTitle {Import RTF File}
translate E RtfImportError {Error importing RTF file}
translate E RtfNotScidFile {This file was not exported by scidCommunity with comment formatting, or is corrupted.}
translate E RtfImportSuccess {Game imported into clipboard database successfully.}
translate E RtfImportSuccessMulti {%d games imported into clipboard database successfully.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate E ReviewProgressTitle {Review progress}
translate E ReviewProgressIdle {No review is running}
translate E ReviewProgressGameOf {game %s of %s}
translate E ReviewProgressEngineWindow {Engine window %s}
translate E ReviewProgressRapid {Rapid annotate}
translate E FinishGameGameChanged {the game changed while Finish Game was running; nothing was written}
translate E FinishGameAtEnd {Finish Game starts from the end of the main line; go to the end of the game first}
# CQL search:
translate E CQLQuery {CQL Query}
translate E CQLQueryHint {CQL query, e.g. cql() mate or cql(:gamenumber 1 10) K. Ctrl+Enter searches.}
translate E CQLQueryEmpty {Enter a CQL query before searching.}
translate E CQLSearchFailed {The CQL search failed:}
translate E CQLUnreadableGames {%d game(s) could not be read}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate E NagLimitReached {This move already carries the maximum number of annotation symbols}

translate E StackTitle {Edit stack}
translate E StackEdit {Edit stack}
translate E StackChain {Chain}
translate E StackWholeChain {Applied to the whole chain}
translate E StackEvaluates {Evaluates as}
translate E StackStep {Step}
translate E StackOperator {Operator}
translate E StackGroup {Group}
translate E StackUngroup {Ungroup}
translate E StackGroupNeeds {Group wraps steps that stand in the same list; these are inside different brackets. Ungroup them first.}
translate E StackMatchInverted {Match inverted}
translate E StackNegate {Negate stack}
translate E StackApply {Apply and re-run}
translate E StackInvert {Invert}
translate E StackInvertHint {complement of the result above}
translate E StackRemoved {%s games removed}
translate E StackRemovedOne {1 game removed}
translate E StackRemove {Remove}
translate E StackNone {Nothing is applied to the whole chain.}
translate E StackNothing {Nothing to re-run.}
translate E StackFreeTip {Nothing to re-run: the steps before the tip are already there, in %s databases.}
translate E StackRerun {Re-runs %s of %s steps in %s databases.}
translate E StackReplaying {Re-applying the stack}
translate E StackReplayingBase {Re-applying the stack to %s}
translate E StackReapplying {Re-applying step %s of %s: %s}
translate E StackEarlier {… %s earlier}
translate E StackInvertLine {invert that whole result}
translate E StackRemoveLine {then remove %s games}
translate E StackRemoveLineOne {then remove 1 game}
translate E StackHeader {Header search}
translate E StackPosition {Position}
translate E StackCQL {CQL}
translate E StackTags {Tags}
translate E MergedRemoveFromFilter {Remove from filter}

# Download Manager
translate E DmTabEngines {Engines}
translate E DmTabDatabases {Databases}
translate E DmTabStudies {Studies}
translate E DmTabLocal {Local}
translate E DmTabCloud {Cloud}
translate E DmTabOtherLucas {Other (Lucas Chess)}
translate E DmTabEndgames {Endgames}
translate E DmTabOpenings {Openings}
translate E DmTabMiddlegames {Middlegames}
translate E DmTabGameCollections {Game Collections}
translate E DmTabTournaments {Tournament Games}
translate E DmDetails {Details}
translate E DmOpenWebsite {Open Website}
translate E DmFilter {Filter}
translate E DmShowAvailOnly {Show available only}
translate E DmLoadLocalEngine {Load Local Engine...}
translate E DmOpenLocalDb {Open Local File...}
translate E DmOpenLocalPgn {Open Local PGN...}
translate E DmCloudHint {Add a cloud evaluation service to your Engine List to analyze positions directly inside the Engine Window (F2 / F3).}
translate E DmCloudEngine {Cloud Engine}
translate E DmColName {Name}
translate E DmColVersion {Version}
translate E DmColReleaseDate {Release Date}
translate E DmColOwner {Owner}
translate E DmColSize {Size}
translate E DmColSource {Source}
translate E DmColStatus {Status}
translate E DmColLucasElo {Lucas ELO settings}
translate E DmColProvider {Provider URL}
translate E DmColType {Type}
translate E DmColGames {Games}
translate E DmColPlayers {Players}
translate E DmColMethod {Method}
translate E DmColTitle {Title}
translate E DmColAuthor {Author}
translate E DmStatusInstalled {Installed}
translate E DmStatusAdded {Added}
translate E DmStatusAvailable {Available}
translate E DmStatusUnavailable {Unavailable}
translate E DmInstall {Install}
translate E DmReinstall {Reinstall}
translate E DmRemove {Remove}
translate E DmAdd {Add}
translate E DmReady {Ready.}
translate E DmCancelling {Stopping...}
translate E DmSelectItemHint {Select an item above to view details and install.}
translate E DmBrowseLichess {Browse Lichess...}
translate E DmBrowseListudy {Browse Listudy...}
translate E DmDirectImport {Import by URL / ID or Lichess Username}
translate E DmStudyUrlLabel {Study URL / ID:}
translate E DmImportUrl {Import}
translate E DmLichessUserLabel {Lichess User:}
translate E DmFetchUser {Fetch}
translate E DmCloudAdded {Added cloud engine "%s".}
translate E DmCloudAddedMsg {Cloud engine "%s" has been added to your Engine List.

You can open it from Tools > Configure Engines or directly via the "Open Engine Window" button.}
translate E DmEngineInstalledMsg {Engine "%s" has been installed and added to your Engine List.

Location: %s}
translate E DmLocalEngineLoadedMsg {Loaded local UCI engine "%s" and added it to your Engine List.

Location: %s}
translate E DmRemoveConfirm {Remove "%s" from your Engine List?}
translate E DmRemoveConfirmFiles {Remove "%s" from your Engine List?

Click Yes to also delete the downloaded engine folder on disk:
%s

Click No to remove only the Engine List preset, or Cancel to keep it.}
translate E DmRemoved {Removed "%s".}
translate E DmRemovedFolderLeft {Removed "%s" from your Engine List, but its folder could not be deleted (is the engine still running?). You can delete it yourself:
%s}
translate E DmInstallFailed {Failed to install "%s":

%s}
translate E DmStudyUrlEmpty {Enter a Lichess study URL/ID (e.g. https://lichess.org/study/ZkCxh0nB) or a Listudy study URL.}
translate E DmStudyUrlInvalid {Unrecognized study link or ID. Paste a Lichess study URL/ID or a Listudy study URL (https://listudy.org/en/studies/...).}
translate E DmLichessUserEmpty {Enter a Lichess username to list their public studies.}
translate E DmLichessUserNone {No public studies were found for Lichess user "%s".}
translate E DmLichessUserFound {Loaded %d public studies by %s.}
translate E DmCancelCloseConfirm {A download is currently in progress. Stop it and close the Download Manager?}
}
# end of english.tcl
