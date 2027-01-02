# czech.tcl: Czech menus and help for Scid.
# Contributed by Pavel Hank, Vlastimil Babula and Milan Zamazal.
# Untranslated messages are marked with a "***" comment.

proc setLanguage_C {} {

# File menu:
menuText C File "Soubor" 0
menuText C FileNew "Nov..." 0 {Vytvoit novou Scid databzi}
menuText C FileOpen "Otevt..." 0 {Otevt existujc Scid databzi}
menuText C FileClose "Zavt" 0 {Zavt aktivn Scid databzi}
menuText C FileFinder "Vyhledva" 2 {Otevt okno vyhledvae soubor}
menuText C FileBookmarks "Zloky" 2 {Menu zloek (klvesa: Ctrl+B)}
menuText C FileBookmarksAdd "Pidat zloku" 0 \
  {Zloka aktuln pozice a partie z databze}
menuText C FileBookmarksFile "Zaadit zloku" 0 \
  {Zaadit zloku pro aktuln partii a pozici}
menuText C FileBookmarksEdit "Editovat zloky..." 0 \
  {Editovat menu zloek}
menuText C FileBookmarksList "Zobrazit sloky jako jedin seznam" 0 \
  {Zobrazit sloky se zlokami jako jedin seznam, bez podnabdek}
menuText C FileBookmarksSub "Zobrazit sloky jako podnabdky" 9 \
  {Zobrazit zlokov sloky jako podnabdky, ne jako jedin seznam}
menuText C FileMaint "drba" 2 {Nstroje pro drbu databze Scidu}
menuText C FileMaintWin "Okno drby" 0 \
  {Otevt/zavt okno pro drbu Scid databze}
menuText C FileMaintCompact "Zhutnn databze..." 13 \
  {Zhutnn databzovch soubor, odstrann vymazanch parti a nepouvanch jmen}
menuText C FileMaintClass "ECO klasifikace parti..." 0 \
  {Pepotn ECO kd vech parti}
menuText C FileMaintSort "Setdit databzi..." 0 \
  {Setdit vechny partie v databzi}
menuText C FileMaintDelete "Vymazn zdvojench parti..." 0 \
  {Hledat zdvojen partie a oznait je pro vymazn}
menuText C FileMaintTwin "Kontrola zdvojench parti" 0 \
  {Otevt/aktualizovat okno pro kontrolu zdvojench parti}
menuText C FileMaintName "Jmna" 0 {Editace jmen a kontrola pravopisu}
menuText C FileMaintNameEditor "Editor jmen" 0 \
  {Otevt/zavt editor jmen}
menuText C FileMaintNamePlayer "Kontrola pravopisu hr..." 19 \
  {Kontrola pravopisu jmen hr s vyuitm souboru pro kontrolu pravopisu}
menuText C FileMaintNameEvent "Kontrola pravopisu turnaj..." 19 \
  {Kontrola pravopisu nzv turnaj s vyuitm souboru pro kontrolu pravopisu}
menuText C FileMaintNameSite "Kontrola pravopisu mst..." 19 \
  {Kontrola pravopisu mst turnaj s vyuitm souboru pro kontrolu pravopisu}
menuText C FileMaintNameRound "Kontrola pravopisu kol..." 19 \
  {Kontrola pravopisu kol s vyuitm souboru pro kontrolu pravopisu}
menuText C FileReadOnly "Pouze pro ten..." 0 \
  {Nastavit aktuln databzi jako jen ke ten, a zabrnit tak zmnm}
menuText C FileSwitch "Pepnout se do databze" 15 \
  {Pepnout se do jin oteven databze}
menuText C FileOpenLichessTournament "Oteven lichessov turnaj" 0 {Sthnte si a otevete iv vyslan hry turnaje Lichess}
menuText C FileImportLichess "Importujte mj Lichess" 0 {Importujte hry ze svho tu Lichess}
menuText C FileImportChessCom "Importovat mj chess.com" 0 {Importujte hry ze svho tu chess.com}
menuText C FileExit "Ukonit" 0 {Ukonit Scid}
menuText C FileMaintFixBase "Opravit pokozenou databzi" 0 {Pokusit se opravit pokozenou databzi}

# Edit menu:
menuText C Edit "Editace" 0
menuText C EditAdd "Pidat variantu" 0 {Pidat variantu k tomuto tahu v partii}
menuText C EditDelete "Vymazat variantu" 0 {Vymazat variantu k tomuto tahu}
menuText C EditFirst "Zaadit jako prvn variantu" 0 \
  {Zaadit variantu na prvn msto v seznamu variant}
menuText C EditMain "Povit stvajc variantu na hlavn" 30 \
  {Povit stvajc variantu na hlavn variantu}
menuText C EditStrip "Odstranit" 0 {Odstranit komente nebo varianty z tto partie}
menuText C EditUndo "Vzt zpt" 0 {Vzt zpt posledn zmnu v partii}
menuText C EditRedo "Pedlat" 0 {Opakujte posledn zmnu hry}
menuText C EditStripComments "Komente" 0 \
  {Odstranit vechny poznmky a anotace z tto partie}
menuText C EditStripCommentsNotAnnos "Komentáře, ne anotace" 0 \
  {Odstranit komentáře, ale ponechat anotace (NAG) v této partii}
menuText C EditStripVars "Varianty" 0 {Odstranit vechny varianty z tto partie}
menuText C EditStripAll "Komentáře a variace" 0 \
  {Odstraňte z této hry všechny komentáře, anotace a variace}
menuText C EditStripBegin "Tahy ze zatku" 5 \
  {Odstranit tahy ze zatku partie}
menuText C EditStripEnd "Tahy do konce" 5 \
  {Odstranit tahy do konce partie}
menuText C EditReset "Vyprzdnit schrnku" 11 \
  {Kompletn vyprzdnn databze schrnka}
menuText C EditCopy "Zkoprovat tuto partii do schrnky" 23 \
  {Zkoprovat tuto parti do databze schrnka}
menuText C EditPaste "Vloit posledn partii ze schrnky" 24 \
  {Vloit aktivn partii z databze schrnka}
menuText C EditPastePGN "Vloit text ze schrnky jako PGN..." 10 \
  {Interpretovat text schrnky jako partii v PGN notaci a vloit ji sem}
menuText C EditNullMove "Null Move" 0 {Vložit nulový tah (přeskočit tah)}
menuText C EditSetup "Nastavit vchoz pozici..." 0 \
  {Nastavit vchoz pozici pro tuto partii}
menuText C EditCopyBoard "Koprovat pozici" 4 \
  {Koprovat aktuln pozici ve FEN notaci do textovho vbru (do clipboardu)}
menuText C EditPasteBoard "Vloit poten pozici" 1 \
  {Nastavit poten pozici z aktulnho textovho vbru (z clipboardu)}
menuText C ConfigureScid "Pedvolby..." 0 {Nakonfigurujte vechny monosti pro SCID}

# Game menu:
menuText C Game "Partie" 0
menuText C GameNew "Nov partie" 0 \
  {Nastavit novou partii, vechny proveden zmny budou ztraceny}
menuText C GameFirst "Nathnout prvn partii" 10 {Nathnout prvn partii z filtrovanch parti}
menuText C GamePrev "Nathnout pedchoz partii" 13 {Nathnout pedchoz partii z filtrovanch parti}
menuText C GameReload "Znovunathnout aktuln partii" 0 \
  {Znovunataen aktuln partie, vechny doposud proveden zmny budou ztraceny}
menuText C GameNext "Nathnout nsledujc partii" 14 {Nathnout nsledujc partii z filtrovanch parti}
menuText C GameLast "Nathnout posledn partii" 11 {Nathnout posledn partii z filtrovanch parti}
menuText C GameRandom "Nathnout partii nhodn" 1 {Nathnout nhodn vybranou partii z filtru}
menuText C GameNumber "Nathnout partii slo..." 19 \
  {Nathnout partii slo...}
menuText C GameReplace "Uloit: pepsn partie..." 0 \
  {Uloit tuto partii - pepe pvodn verzi}
menuText C GameAdd "Uloit: pidn nov partie..." 1 \
  {Uloit tuto partii jako novou partii v databzi}
menuText C GameDelete "Smazat hru" 0 {Přepnout příznak smazání aktuální hry}
menuText C GameDeepest "Identifikace zahjen" 0 \
  {Pejt na koncovou pozici z ECO knihovny, kter odpovd zvolenmu zahjen}
menuText C GameGotoMove "Pejt na tah slo..." 10 \
  {Pejt v aktuln partii do pozice udan slem tahu}
menuText C GameNovelty "Hledat novinku..." 0 \
  {Hledat prvn tah tto partie, kter doposud nebyl hrn}
menuText C PlayTournament "Hrát turnaj..." 0 \
    {Zahrajte si motorový turnaj}

# Search Menu:
menuText C Search "Hledat" 0
menuText C SearchQuickFind "Rychlé hledání..." 0 {Hledat příkazy, okna, databáze, otvory, motory, předvolby a nápovědu}
menuText C SearchReset "Vyistit filtr" 0 {Vyistit filtr - vybrny budou vechny partie}
menuText C SearchResetAll "Resetovat filtry ve všech otevřených databázích" 0 {Zahrňte každou hru do filtru každé otevřené databáze}
menuText C SearchNegate "Negace filtru" 0 {Negace filtru -  vybrny budou pouze partie vyat pedchzejcm filtrem}
menuText C SearchCurrent "Aktuln pozice..." 0 {Hledat aktuln pozici}
menuText C SearchHeader "Hlavika..." 0 {Hledat podle hlaviky partie (hr, turnaj apod.)}
menuText C SearchMaterial "Materil/Vzor..." 0 {Hledat podle materilu nebo podle vzoru}
menuText C SearchMoves "Pohyby..." 0 {Vyhledejte sekvenci tahů v hlavní linii}
menuText C SearchCQL "CQL..." 0 {Hledat pomocí dotazu Chess Query Language}
menuText C SearchComments "Hledat komentáře..." 0 {Hledejte komentáře her v aktuálním filtru}
menuText C SearchUsing "Hledat pomoc souboru voleb..." 14 {Hledat s pouitm voleb zapsanch v souboru}

# Windows menu:
menuText C Windows "Okna" 0
menuText C WindowsComment "Editor koment" 0 {Otevt/zavt editor koment}
menuText C WindowsGList "Seznam parti" 2 {Otevt/zavt okno se seznamem parti}
menuText C WindowsPGN "Okno PGN" 5 {Otevt/zavt okno PGN}
menuText C WindowsPList "Vyhledva hr" 11 {Otevt/zavt okno vyhledvae hr}
menuText C WindowsTmt "Vyhledva turnaj" 11 {Otevt/zavt okno vyhledvae turnaj}
menuText C WindowsSwitcher "Vbr databze" 0 {Otevt/zavt okno pro vbr databz}
menuText C WindowsMaint "Okno drby" 6 {Otevt/zavt okno drby}
menuText C WindowsECO "ECO prohle" 1 {Otevt/zavt okno ECO prohlee}
menuText C WindowsStats "Statistick okno" 0 {Otevt/zavt statistick okno filtru}
menuText C WindowsTree "Stromov okno" 4 {Otevt/zavt stromov okno}
menuText C WindowsBook "Okno knihovny zahjen" 0 {Otevt/zavt okno knihovny zahjen}
menuText C WindowsCorrChess "Korespondenn okno" 0 {Otevt/zavt okno knihovny zahjen}
menuText C WindowsGraph "Analza Graf" 0 {Otevete okno Graf s asy tah a vyhodnocenm}
menuText C WindowsWebInterface "webové rozhraní" 0 {Spusťte webové rozhraní a otevřete jej ve svém webovém prohlížeči (obslouží vaši základní složku a nedávno použité databáze)}
menuText C WindowsWebStop "Zastavit webové rozhraní" 1 {Zastavte webové rozhraní}
menuText C WindowsPresentationBoard "Prezentační deska" 0 {Otevřete/zavřete okno pouze pro desku, které následuje po hlavní desce, pro projektor nebo druhou obrazovku}
menuText C WindowsPresentationFreeze "Freeze Presentation Board" 0 {Zastavte/obnovte prezentační tabuli, aby bylo možné hru procházet, aniž by ji diváci viděli}
translate C PresentationFrozen {Frozen - prezentační tabule nenásleduje}

menuText C WindowsEPD "EPD okno..." 0 {Otevřete okno editoru EPD (soubor pozic).}

# EPD window:
translate C EpdPasteAnal {Analýza pasty}
translate C EpdSortOpcodes {Třídit operační kódy}
translate C EpdAddPosition {Přidat pozici}
translate C EpdFindPos {Najděte pozici ve hře}
translate C EpdAnalPosition {Analyzovat pozice...}
translate C EpdStripOpcodes {Odstraňte operační kódy...}
translate C EpdAnnotateTime {Sekundy na pozici}
translate C EpdCountBestMoves {Počítejte nejlepší tahy}
translate C EpdSaveLog {Uložit výsledky do souboru}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate C EpdAnalysisTitle {EPD analýza}
translate C EpdAnalysisRunning {Další analýza EPD již běží.}
translate C EpdAnalysisMinTime {Doba analýzy musí být alespoň 1 sekunda.}
translate C EpdAnalysisStartFailed {Nepodařilo se spustit analytický modul: %s}
translate C EpdAnalysisError {Chyba analýzy EPD: %s}
translate C EpdAnalysisStopped {Analýza se zastavila.}
translate C EpdAnalysisStopping {Zastavení...}
translate C EpdEngineNotStarted {motor nespustil vyhledávání}
translate C EpdEngineNoResult {motor nevrátil žádný výsledek}
translate C EpdSearchAlreadyRunning {vyhledávání již běží}
translate C EpdNoEngineConfigured {není nakonfigurován žádný motor}
translate C EpdOnlyUci {Podporovány jsou pouze motory UCI}
translate C EpdEngineDisconnected {motor odpojený}
translate C EpdEngineNoAnswer {motor neodpovídal}
translate C EpdDontSave {Neukládat}
translate C EpdReadOnly {pouze pro čtení}
translate C EpdAltered {změněno}
translate C EpdNoMoves {žádné pohyby}
translate C positions {pozice}
translate C EpdDeleteRow {Smazat řádek}
translate C EpdCloseWarning {Tento soubor EPD byl změněn.\nPřejete si jej uložit?}
translate C EpdDeletePosition {Smazat pozici}
translate C EpdCopyRecord {Kopírovat záznam}
translate C EpdPasteRecord {Vložit záznam}

# Tools menu:
menuText C Tools "Nstroje" 3
menuText C ToolsConfigureEngines "Konfigurace motor" 10 {Sprva konfigurace motor}
menuText C ToolsEngineWindow "Okno motoru..." 0 {Otevřete okno šachového motoru}
menuText C ToolsCross "Turnajov tabulka" 0 {Ukzat turnajovou tabulku pro tuto partii}
menuText C ToolsFilterGraph "Graf filtru" 0 \
  {Otevt/zavt okno grafu filtru}
menuText C ToolsAbsFilterGraph "Abs. graf filtru" 7 {Otevt/zavt okno grafu filtru s absolutnmi hodnotami}
menuText C ToolsOpReport "Profil zahjen" 7 \
  {Generovat profil zahjen pro aktuln pozic}
menuText C ToolsOpenBaseAsTree "Otevt databzi jako strom" 0   {Otevt databzi a pout ji ve stromovm okn}
menuText C ToolsOpenRecentBaseAsTree "Otevt nedvnou databzi jako strom" 0   {Otevt nedvnou databzi a pout ji ve stromovm okn}
menuText C ToolsTracker "Stopa figur"  0 {Otevt okno stopae figur}
menuText C ToolsTraining "Trnink"  0 {Trninkov nstroje (taktika, zahjen,...) }
menuText C ToolsPlayVsEngine "Play versus Engine"  0 {Zahrajte si hru proti šachovému motoru}
menuText C ToolsTrainOpenings "Zahjen"  0 {Trnovat s repertorem zahjen}
menuText C ToolsTrainTactics "Taktika"  0 {eit taktick koly}
menuText C ToolsTrainFindBestMove "Nalzt nejlep tah"  0 {Nalzt nejlep tah}
menuText C ToolsTrainFics "Hrt na internetu"  0 {Hrt na freechess.org}
menuText C ToolsEngineTournament "Motorov turnaj"  0 {Zante turnaj mezi achovmi motory}
menuText C ToolsTimeAnalysis "asov analza" 0 {Zobrazit graf hodin pro aktuln hru}
menuText C ToolsBookTuning "Ladn knihovny zahjen" 0 {Ladn knihovny zahjen}
menuText C ToolsCtgConvert "Převést CTG na OBR..." 0 {Převeďte knihu ChessBase CTG na knihu OpenBook Rich (.obr).}
menuText C ToolsOpeningBuilder "Otevírá se Builder..." 0 {Přidejte do otevřené hry z pozice desky repertoárové řady ke studiu}
menuText C ToolsRapidAnnotate "Anotace z grafu skóre" 0 {Zapište hodnocení a anotace grafu skóre motoru do aktuální hry (Ctrl+Shift+A)}
menuText C ToolsDownloadTWIC "Sthnte si hry TWIC" 0 {Sthnte si nejnovj hry The Week In Chess (TWIC).}
menuText C ToolsConnectHardware "Pipojit hardware" 0 {Pipojit extern hardware}

menuText C ToolsPInfo "Informace o hrch"  0 \
  {Otevt/aktualizovat okno s informacemi o hrch}
menuText C ToolsPlayerReport "Profil hre..." 7 \
  {Generovat profil hre}
menuText C ToolsRating "Graf ratingu" 5 \
  {Zobrazit graf vvoje ratingu hr aktuln partie}
menuText C ToolsExpCurrent "Export aktuln partie" 7 \
  {Zapsat aktuln partii do textovho souboru}
menuText C ToolsExpCurrentPGN "Export partie do PGN souboru..." 17 \
  {Zapsat aktuln partii do PGN souboru}
menuText C ToolsExpCurrentHTML "Export partie do HTML souboru..." 17 \
  {Zapsat aktuln partii do HTML souboru}
menuText C ToolsExpCurrentHTMLJS "Exportovat partii do souboru HTML s JavaScriptem..." 15 {Uloit aktuln partii do souboru s HTML a JavaScriptem}  
menuText C ToolsExpCurrentRTF "Exportovat hru do souboru RTF..." 15 \
  {Zapište aktuální hru do souboru RTF se zachováním formátování komentářů}
menuText C ToolsExpFilter "Export filtrovanch parti" 7 \
  {Zapsat vechny filtrovan partie do textovho souboru}
menuText C ToolsExpFilterPGN "Export filtrovanch parti do PGN souboru..." 30 \
  {Zapsat vechny filtrovan partie do PGN souboru}
menuText C ToolsExpFilterHTML "Export filtrovanch parti do HTML souboru..." 30 \
  {Zapsat vechny filtrovan partie do HTML souboru}
menuText C ToolsExpFilterHTMLJS "Exportovat filtr do souboru HTML s JavaScriptem..." 17 {Uloit vechny vyfiltrovan partie do souboru HTML s JavaScriptem}  
menuText C ToolsExpFilterRTF "Exportovat filtr do souboru RTF..." 17 \
  {Zapište všechny filtrované hry do souboru RTF se zachováním formátování komentářů}
menuText C ToolsExpFilterCB "Exportovat filtr do ChessBase..." 17 \
  {Zapište všechny filtrované hry do nové databáze ChessBase}
menuText C ToolsImportOne "Import jedn PGN partie..." 7 \
  {Importovat partii z PGN zpisu}
menuText C ToolsImportFile "Import souboru PGN parti..." 10 \
  {Importovat partie z PGN souboru}
menuText C ToolsImportExportFolder "Importovat/exportovat složku databází..." 0 \
  {Proměňte každý soubor PGN a ChessBase ve složce na databázi Scid nebo každou databázi Scid na ChessBase}
menuText C DbImportLumbra "Import Lumbra Gigabase" 7 {Importujte Gigabase společnosti Lumbra do nové nebo otevřené databáze a vynechejte hry, které již má}
menuText C DbImportAjedrezCorr "Import korespondence Ajedrez" 8 {Stáhněte si korespondenční hry Ajedrez Data do nové nebo otevřené databáze a vynechejte hry, které již má}
menuText C DbImportAjedrezOTB "Import Ajedrez OTB" 16 {Stáhněte si deskové hry Ajedrez Data do nové nebo otevřené databáze a vynechejte hry, které již existují}
menuText C DbImportMillionBase "Importovat MillionBase" 7 {Stáhněte si MillionBase 3.45 do nové nebo otevřené databáze a vynechejte hry, které již má}
menuText C ToolsDownloadManager "Správce stahování..." 0 {Stáhněte si motory, cloudové motory, databáze a studie}
menuText C FileImportRTF "Importovat hru RTF..." 0 \
  {Importujte hru ze souboru RTF vytvořeného společností scidCommunity}
menuText C ToolsStartEngine1 "Spustit hern program 1" 0  {Spustit hern program 1}
menuText C ToolsStartEngine2 "Spustit hern program 2" 0  {Spustit hern program 2}
menuText C ToolsCaptureBoard "Uloit aktuln achovnici..." 0  {Uloit aktuln achovnici jako obrzek.}

# Play menu
menuText C Play "Hra" 0
menuText C LichessPuzzles "Lichess hádanky" 0 {Interaktivně řešte hádanky Lichess}
menuText C Woodpecker "Metoda datel" 0 {Trénujte taktiku v cyklech: stejná sada, pokaždé rychlejší}

# --- Correspondence Chess
menuText C CCResign "Vzdt" 0 {Vzdt (nikoliv prostednictvm e-mailu)}
menuText C CCClaimDraw "Reklamovat remzu" 0 {Poslat tah a reklamovat remzu (nikoliv prostednictvm e-mailu)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText C Options "Volby" 0
menuText C OptionsBoardGraphics "Pole..." 0 {Vybrat vzorek pro pole}
translate C OptionsBGW {Vybrat vzorek pro pole}
translate C OptionsBoardGraphicsText {Vybrat grafick soubory pro bl a ern pole:}
menuText C OptionsBoardNames "Jmna mch hr..." 0 {Editovat jmna mch hr}
menuText C OptionsExport "Volby exportu" 7 {Zmnit volby pro textov export}
menuText C OptionsExportPGNText "Text souboru PGN" 0
menuText C OptionsExportHTMLText "text souboru HTML" 0
menuText C OptionsFonts "Fonty" 2 {Zmnit fonty}
menuText C OptionsFontsRegular "Zkladn" 0 {Zmnit zkladn font}
menuText C OptionsFontsMenu "Menu" 1 {Zmnit font pro menu}
menuText C OptionsFontsSmall "Mal" 0 {Zmnit mal font}
menuText C OptionsFontsTiny "Malik" 0 {Zmte mal psmo}
menuText C OptionsFontsFixed "Fixn" 0 {Zmnit font fixn ky}
menuText C OptionsGInfo "Informace o partii" 0 {Volby pro informace o partii}
menuText C OptionsLanguage "Jazyk" 0 {Vybrat jazyk menu}
menuText C OptionsMovesTranslatePieces "Pekldat figury" 0 {Pekldat prvn psmena figur}
menuText C OptionsMovesHighlightLastMove "Zvrazovat posledn tah" 0 {Zvrazovat posledn tah}
menuText C OptionsMovesHighlightLastMoveDisplay "Ukzat" 0 {Zobrazit zvraznn posledn tah}
menuText C OptionsMovesHighlightLastMoveWidth "ka" 0 {Tlouka ry}
menuText C OptionsMovesHighlightLastMoveColor "Barva" 0 {Barva ry}
menuText C OptionsMovesHighlightLastMoveArrow "vetn Arrow" 0 {Zahrnout ipku se zvraznnm}
menuText C OptionsMovesHighlightLastMoveNag "Zobrazit symboly komentářů" 0
menuText C OptionsMovesHighlightLastMoveEval "Zobrazit symboly hodnocen" 0
menuText C OptionsMoves "Tahy" 0 {Volby pro zadvn tah}
menuText C OptionsGamelist "Seznam her" 0 {Možnosti seznamu her}
menuText C OptionsMovesAnimate "as animace" 4 \
  {Nastavit as pouit na animaci tah}
menuText C OptionsMovesDelay "Prodleva pi automatickm pehrvn..." 1 \
  {Nastavit asovou prodlevu pi automatickm pehrvn}
menuText C OptionsMovesCoord "Souadnicov zadvn tah" 0 \
  {Povolit zadvn tah pomoc souadnic (nap. "g1f3")}
menuText C OptionsMovesSuggest "Ukzat navrhovan tahy" 0 \
  {Zapnout/vypnout zobrazovn navrhovanch tah}
menuText C OptionsShowVarPopup "Zobrazit okno variant" 0 {Zapnout/vypnout zobrazen okna variant}  
menuText C OptionsRepetitionAlert "Upozornění na opakování" 0 {Jak oznámit opakovanou pozici}
menuText C OptionsRepetitionOff "Vypnuto" 0 {Neoznamujte opakování}
menuText C OptionsRepetitionBanner "Prapor" 0 {Ukažte neblokující banner, který sám zmizí}
menuText C OptionsRepetitionDialog "Pop-up dialog" 0 {Zobrazit modální dialog, který je třeba zavřít}
translate C RepetitionTwice {2-násobné opakování}
translate C RepetitionThreefold {Draw - 3 Fold Opakování}
menuText C OptionsMovesSpace "Pidat mezeru za slo tahu" 0 {Pidat mezeru za slo tahu}  
menuText C OptionsMovesEngineMoveNumbers "Přesun čísel v okně motoru" 0 {Zobrazit čísla tahů na řádcích okna Engine}
menuText C OptionsMovesLichess "Formt Lichess/ChessBase pro poznmky" 0 {Pro tvercov znaky a ipky pouijte formt Lichess/ChessBase}
menuText C OptionsMovesKey "Klvesnicov doplovn" 13 \
  {Zapnout/vypnout automatick doplovn tah zadvanch klvesnic}
menuText C OptionsMovesShowVarArrows "Zobrazit ipky pro varianty" 0 {Zapnout/vypnout zobrazovn ipek ukazujcch tahy variant}
menuText C OptionsMovesShowEngineVariationArrows "Zobrazit ipky pro varianty motoru" 0 {Zapnte/vypnte ipky ukazujc ry variace motoru v reimu multiPV}
menuText C OptionsMovesGlossOfDanger "Barevn kdovan lesk nebezpe" 0 {Zapnout/vypnout barevn oznaen lesk nebezpe}
translate C OptionsGlistWheelRows {Řady na zářez kola}
translate C OptionsMovesTreeDepth {Vchoz Hloubka pohybu okna stromu}
translate C OptionsMovesEnginePvLength {Délka zobrazení PV motoru}
translate C OptionsMovesEngineHistory {Zobrazit historii vyhledávání vyhledávače}
menuText C OptionsNumbers "Formt sel" 0 {Zvolit formt sel}
menuText C OptionsTheme "Tma" 0 {Zmnit vzhled uivatelskho rozhran}
menuText C OptionsWindows "Okna" 0 {Volby oken}
menuText C OptionsSounds "Zvuky" 2 {Konfigurovat zvuky oznamujc tah}
menuText C OptionsResources "Zdroje..." 0 {Vyberte zdrojov soubory a sloky}
menuText C OptionsWindowsDock "Zaparkovat okna" 0 {Zaparkovat okna}
menuText C OptionsQuickFindBar "Zobrazit panel rychlého hledání" 5 {Zobrazit nebo skrýt vyhledávací panel Rychlé hledání v horní části hlavního okna}
menuText C OptionsWindowsSaveLayout "Uloit rozloen" 0 {Uloit rozloen}
menuText C OptionsWindowsRestoreLayout "Obnovit rozloen" 0 {Obnovit rozloen}
menuText C OptionsResetGeometry "Obnovit geometrii okna" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText C OptionsLayoutDefault "1 (výchozí)" 0
menuText C OptionsWindowsShowGameInfo "Ukzat informace o partii" 0 {Ukzat informace o partii}
menuText C OptionsWindowsAutoLoadLayout "Automaticky nathnout prvn rozloen" 0 {Automaticky na zatku nathnout prvn rozloen}
menuText C OptionsECO "Nathnout ECO soubor" 10 {Nathnout soubor s klasifikac ECO}
menuText C OptionsSpell "Nathnout soubor pro kontrolu pravopisu" 21 \
  {Nathnout soubor Scidu pro kontrolu pravopisu}
menuText C OptionsTable "Adres pro tabulky koncovek" 14 \
  {Vybrat soubor s tabulkami koncovek; vechny tabulky koncovek v jeho adresi budou pouity}
menuText C OptionsRecent "Nedvn soubory..." 0 \
  {Zmnit poet nedvnch soubor zobrazovanch v menu Soubor}
menuText C OptionsBooksDir "Adres knihoven zahjen" 0 {Nastaven adrese knihoven zahjen}
menuText C OptionsTacticsBasesDir "Adres databz" 0 {Nastaven adres taktickch (trninkovch) databz}
menuText C OptionsPhotosDir "Adres fotografi" 0 {Nastav adres fotografi}
menuText C OptionsThemeDir "Soubor motiv:"  0 {Natte soubor balku motivu GUI}
translate C OptionsThemeOmarchy {Sledujte téma Omarchy}
menuText C OptionsSave "Uloit volby" 0 \
  "Uloit vechny nastaviteln volby do souboru $::optionsFile"
menuText C OptionsAutoSave "Automaticky ukldat volby pi ukonen" 20 \
  {Automaticky ukldat vechny volby pi ukonen Scidu}

# Help menu:
menuText C Help "Npovda" 0
menuText C HelpContents "Obsah" 0 {Zobrazit strnku npovdy s obsahem}
menuText C HelpIndex "Index" 0 {Zobrazit strnku npovdy s indexem}
menuText C HelpGuide "Rychl prvodce" 7 {Zobrazit strnku npovdy s rychlm prvodcem}
menuText C HelpHints "Rady" 0 {Zobrazit strnku npovdy s radami}
menuText C HelpContact "Kontakt" 0 {Zobrazit strnku npovdy s kontaktnmi informacemi}
menuText C HelpTip "Tip dne" 4 {Zobrazit uiten tip Scidu}
menuText C HelpStartup "Startovac okno" 0 {Zobrazit startovac okno}
menuText C HelpAbout "O aplikaci scidCommunity" 2 {Informace o aplikaci scidCommunity}
menuText C UpdateCheck "Zkontrolujte aktualizace" 0 {Vyhledejte novou verzi scidCommunity}
translate C UpdateChecking "Kontrola aktualizací..."
translate C UpdateUpToDate "Používáte nejnovější verzi scidCommunity (%s)."
translate C UpdateAvailable "K dispozici je nová verze scidCommunity: %s\n\nMomentálně používáte %s."
translate C UpdateDownloadInstall "Stáhnout a nainstalovat"
translate C UpdateViewRelease "Zobrazit poznámky k vydání"
translate C UpdateNotNow "Teď ne"
translate C UpdateCheckFailed "scidCommunity nemohl zkontrolovat aktualizace. Zkontrolujte prosím připojení k internetu a zkuste to znovu."
translate C UpdateInstallConfirm "scidCommunity %s bude stažen a nainstalován.\n\nscidCommunity se po dokončení stahování zavře a poté spusťte instalační program."
translate C UpdateDownloading "Stahování scidCommunity %s..."
translate C UpdateDownloaded "Staženo %s"
translate C UpdateDownloadFailed "Stažení aktualizace se nezdařilo. Zkuste to znovu později."

# Toolbar tooltips:
menuText C RotateBoard "Otote desku" 0 {Otote desku}

# Game info box popup menu:
menuText C GInfoHideNext "Skrt nsledujc tah" 0
menuText C GInfoMaterial "Ukzat hodnoty materilu" 15
menuText C GInfoFEN "Ukzat FEN" 7
menuText C GInfoMarks "Zobrazovat barevn pole a ipky" 11
menuText C GInfoWrap "Zalamovat dlouh dky" 0
menuText C GInfoFullComment "Zobrazit pln koment" 15
menuText C GInfoPhotos "Zobrazit fotky" 10
menuText C GInfoTBNothing "Tabulky koncovek: nic" 19
menuText C GInfoTBResult "Tabulky koncovek: jen vsledek" 23
menuText C GInfoTBAll "Tabulky koncovek: vsledek a nejlep tahy" 39
menuText C GInfoDelete "Vymazat/Nemazat tuto partii" 0
menuText C GInfoMark "Oznait/Odznait tuto partii" 0
menuText C GInfoInformant "Konfigurovat informtorov hodnoty" 0

# General buttons:
translate C QuickFindShortcutHint {Ctrl+K}
translate C QuickFindCatAll {Vše}
translate C QuickFindCatCmd {Příkazy}
translate C QuickFindCatWin {Windows}
translate C QuickFindCatDb {Databáze}
translate C QuickFindCatChess {Hry a EKO}
translate C QuickFindCatPlay {Play & Engines}
translate C QuickFindCatPref {Předvolby}
translate C QuickFindCatHelp {Pomoc}
translate C QuickFindSecCmd {Příkazy a nabídky}
translate C QuickFindSecWin {Okna a panely}
translate C QuickFindSecDb {Databáze, soubory a záložky}
translate C QuickFindSecChess {Hry, hráči a zahájení (ECO)}
translate C QuickFindSecPlay {Motory, hry a školení}
translate C QuickFindSecPref {Předvolby}
translate C QuickFindSecHelp {Pomoc}
translate C QuickFindPrefixCmd {> Příkazy}
translate C QuickFindPrefixWin {výhra: Windows}
translate C QuickFindPrefixDb {db: Databáze}
translate C QuickFindPrefixEco {eco: Otvory}
translate C QuickFindPrefixPlayer {hráč: Hráči}
translate C QuickFindPrefixGame {hra: Hry}
translate C QuickFindPrefixEng {eng: Motory}
translate C QuickFindPrefixPref {pref: Předvolby}
translate C QuickFindPrefixHelp {? Pomoc}
translate C QuickFindViewList {Seznam}
translate C QuickFindViewGrid {Mřížka}
translate C QuickFindShowMore {Zobrazit více (+%d)}
translate C QuickFindShowLess {Ukažte méně}
translate C QuickFindSuggested {Doporučeno}
translate C QuickFindScopedPrefixes {Předpony s rozsahem}
translate C QuickFindRecentSearches {Nedávná vyhledávání}
translate C QuickFindClearHistory {Jasný}
translate C QuickFindNoHistory {Žádné nedávné vyhledávání}
translate C QuickFindNoResults {Žádné odpovídající položky}
translate C QuickFindCountAll {%d výsledky}
translate C QuickFindCountTop {Prvních %d z %d}
translate C QuickFindEmptyHint {Nebyly nalezeny žádné shody. Zkuste jiné klíčové slovo nebo změňte kategorii.}
translate C QuickFindFooterHint {↑↓ Navigace · Enter Otevřít · Filtr záložek · Esc Zavřít}
translate C QuickFindBadgeOpen {OTEVŘENO}
translate C QuickFindFocusWindow {Zaměřte se nebo ukažte}
translate C QuickFindOpenWindow {Otevřete okno}
translate C QuickFindActive {Aktivní}
translate C QuickFindSearchGamesFmt {Hledat hry v aktuální databázi: %s}
translate C QuickFindSearchGamesSub {Filtrujte aktuální databázi a otevřete seznam her}
translate C QuickFindUciEngine {UCI Engine · Start analýzy}
translate C QuickFindReasonPlayMode {Režim přehrávání}
translate C QuickFindReasonNotRunning {Neběží}
translate C QuickFindReasonClipbase {Clipbase}
translate C QuickFindReasonReadOnly {Pouze pro čtení}
translate C QuickFindReasonNoGame {Žádná hra načtena}
translate C QuickFindReasonEmptyDb {Prázdná databáze}
translate C QuickFindReasonUnavailable {Není k dispozici}

translate C LichessOpenExplore {Lichess OpenExplore}
translate C LichessTitle {Lichess Otevření Průzkumníka}
translate C LichessApiTokenReq {Lichess API Token (vyžadováno):}
translate C LichessDatabase {Databáze:}
translate C LichessMasters {Mistři}
translate C LichessGames {Lichess hry}
translate C LichessPlayer {Hráč}
translate C LichessNumMoves {Počet tahů:}
translate C LichessTopGames {Nejlepší hry:}
translate C LichessRecentGames {Nedávné hry:}
translate C LichessSinceYear {Od roku:}
translate C LichessUntilYear {Do roku:}
translate C LichessSinceMonth {Od (RRRR-MM):}
translate C LichessUntilMonth {Do (RRRR-MM):}
translate C LichessTimeControls {Ovládání času}
translate C LichessRatingGroups {Hodnotící skupiny}
translate C LichessPlayerName {Uživatelské jméno hráče:}
translate C LichessPlayerColor {Barva hráče:}
translate C LichessWhite {Bílý}
translate C LichessBlack {Černý}
translate C LichessGameModes {Herní režimy}
translate C LichessRated {Hodnoceno}
translate C LichessCasual {Neformální}
translate C LichessTokenRequired {Je vyžadován token rozhraní Lichess API.\n\nOd března 2026 vyžaduje Lichess token rozhraní API pro přístup k Průzkumníku otevírání. Zadejte svůj token do pole „Lichess API Token“ výše.\n\nToken můžete vytvořit na: https://lichess.org/account/oauth/token}
translate C LichessPlayerRequired {Zadejte prosím uživatelské jméno Lichess pro databázi Player.}
translate C LichessQuerying {Dotazování Lichess Otevírání Průzkumníka...}
translate C LichessFailedQuery {Selhal dotaz na Lichess Opening Explorer:\n%s}
translate C LichessPositionNotFound {Pozice nebyla nalezena v databázi %s.\n\nRozhraní API vrátilo:\n%s}
translate C LichessResultsTitle {Průzkumník otevírání Lichess – databáze %s}
translate C LichessSummaryInfo {Celkem: %s her |  Bílý vyhraje: %s (%s%%) |  Losy: %s (%s%%) |  Černý vyhrává: %s (%s%%)}
translate C LichessNoGamesFound {Pro tuto pozici nebyly nalezeny žádné hry.}
translate C LichessMoves {Pohyby:}
translate C LichessColMove {Pohyb}
translate C LichessColWhite {Bílý}
translate C LichessColDraws {Kreslí}
translate C LichessColBlack {Černý}
translate C LichessColTotal {Celkový}
translate C LichessColWinPct {Vyhrát%}
translate C LichessColAvgRating {Prům. hodnocení}
translate C LichessColECO {EKO}
translate C LichessColOpening {Otevírací}
translate C LichessTopGamesTitle {Nejlepší hry:}
translate C LichessRecentGamesTitle {Nedávné hry:}
translate C LichessColWinner {Vítěz}
translate C LichessColWhiteRating {W.Rating}
translate C LichessColBlackRating {B.Hodnocení}
translate C LichessColDate {Datum}
translate C LichessLoadGameConfirm {Načíst hru %s vs %s (ID: %s) do schránky?}
translate C LichessLoadGameTitle {Načíst hru}
translate C LichessFetchGameFailed {Nepodařilo se načíst hru %s:\n%s}
translate C LichessGameNotFound {Hra %s nebyla na Lichess nalezena.}
translate C LichessImportFailed {Import hry:\n%s se nezdařil}
translate C LichessGameLoaded {Hra byla úspěšně načtena do schránky.}

# Lichess Puzzles
translate C LichessPuzzlesTitle {Lichess hádanky}
translate C LichessPuzzlesDailyTitle {Denní hádanka}
translate C LichessPuzzlesQuerying {Dotazování na hádanky Lichess...}
translate C LichessPuzzlesFailed {Selhal dotaz na hádanky Lichess:\n%s}
translate C LichessPuzzlesParseError {Analýza dat puzzle se nezdařila}
translate C LichessPuzzlesLoadError {Pozici skládačky se nepodařilo načíst}
translate C LichessPuzzlesSolve {Jste na řadě! Najděte nejlepší tah.}
translate C LichessPuzzlesCorrect {Dobrý tah!}
translate C LichessPuzzlesWrong {To není ten správný krok – zkuste něco jiného.}
translate C LichessPuzzlesBestMove {Nejlepší tah!  Pokračuj...}
translate C LichessPuzzlesSolved {Hádanka vyřešena! Gratuluji!}
translate C LichessPuzzlesPlaying {Řešení hádanky...}
translate C LichessPuzzlesStop {Zastávka}
translate C LichessPuzzlesNew {Nové Puzzle}
translate C LichessPuzzlesHint {Získejte nápovědu}
translate C LichessPuzzlesViewSolution {Zobrazit řešení}
translate C LichessPuzzlesHintMsg {Podívejte se na figuru na %s.}
translate C LichessPuzzlesSolutionMsg {Řešení:\n%s}
translate C LichessPuzzlesDifficulty {Obtížnost:}
translate C LichessPuzzlesDiffEasiest {Nejjednodušší}
translate C LichessPuzzlesDiffEasier {Snadné}
translate C LichessPuzzlesDiffNormal {Střední}
translate C LichessPuzzlesDiffHarder {Těžší}
translate C LichessPuzzlesDiffHardest {Nejtěžší}
translate C LichessPuzzlesColor {Hrajte jako:}
translate C LichessPuzzlesNextColor {Další barva puzzle:}
translate C LichessPuzzlesSideToMove {Strana k pohybu}
translate C LichessPuzzlesSolvedTitle {Hádanka vyřešena!}
translate C LichessPuzzlesTheme {Téma:}
translate C LichessPuzzlesMix {Zdravá směs}
translate C LichessPuzzlesId {ID hádanky}
translate C LichessPuzzlesPlays {Hraje}
translate C LichessPuzzlesThemes {Témata}
translate C LichessPuzzlesPerf {Typ}
translate C LichessPuzzlesClock {Hodiny}
translate C LichessPuzzlesRated {Hodnoceno}
translate C LichessPuzzlesGame {Hra}
translate C LichessPuzzlesNoNew {Pro tato nastavení nebyly nalezeny žádné nové hádanky.\n\nZkuste změnit téma, obtížnost nebo barvu hádanky.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate C ObuilderTitle {Otevření Builderu}
translate C ObuilderIntro {Přidává do otevřené hry, z pozice na desce, základní linie ke studiu. Databáze her poskytuje tahy: vaše jsou ty, které si vybírají silní hráči, soupeřovy ty, které pravděpodobně potkáte. Vyhodnocení enginu cloudu Lichess je zkontroluje a posoudí, kde každý řádek končí. Tahy již ve hře zůstávají.}
translate C ObuilderRepertoire {Repertoár}
translate C ObuilderLevel {Krytí}
translate C ObuilderLevelTip {Kolik oponentových odpovědí soubor pokrývá. Nevybírá si vaše tahy: Průměrné Elo a styl vašich soupeřů ano. Rychlá příprava: pár řádků, které si před zápasem prohlédnete. Klub: odpovědi se setkaly nejčastěji. Turnaj: soubor ke studiu a hraní. Encyklopedie: také vzácné odpovědi. Každá volba vyplní pole Upřesnit.}
translate C ObuilderLevelDesc_quick {Pouze hlavní odpovědi, které je třeba si před hrou prohlédnout: až %s řádků, %s se pohybuje hluboko}
translate C ObuilderLevelDesc_club {Odpovědi, se kterými se setkáte nejčastěji: až %s řádků, %s se pohybuje hluboko}
translate C ObuilderLevelDesc_tournament {Také méně obvyklé odpovědi, takže vás může překvapit jen málo soupeřů: až %s řádků, %s se pohybuje hluboko}
translate C ObuilderLevelDesc_encyclopedic {Téměř vše, co se hraje, také vzácné odpovědi: až %s řádků, %s se pohybuje hluboko}
translate C ObuilderLevel_quick {Rychlá příprava}
translate C ObuilderLevel_club {Klub}
translate C ObuilderLevel_tournament {Turnaj}
translate C ObuilderLevel_encyclopedic {Encyklopedický}
translate C ObuilderCustom {Zvyk}
translate C ObuilderOppElo {Průměrné Elo vašich soupeřů}
translate C ObuilderOppEloHelp {Potkáte i silnější hráče? Zvyšte pokrytí, ne Elo.}
translate C ObuilderOppEloTip {Průměrné hodnocení oponentů, které očekáváte: pro jednu událost, tato událost; jinak to od soupeřů z vašeho loňského roku. Rozhoduje obě strany. Jejich odpovědi jsou váženy na nedávné hry soupeřů v rozmezí 200 bodů; čím méně jich je, tím více se počítá celá databáze. Vaše tahy jsou ty, které volí hráči alespoň s tímto hodnocením (od 2400 výše: alespoň 2400, nad tím je her příliš málo). Soubor obstojí i proti silnějším protivníkům: opouštějí jej méně často než průměrní. 0 = každý soupeř.}
translate C ObuilderStyle {Styl vašich pohybů}
translate C ObuilderStyle_main {Hlavní linie}
translate C ObuilderStyleDesc_main {Nejvíce hrají tahy silní hráči}
translate C ObuilderStyleTip_main {V každém z vašich tahů se hraje nejčastěji ve hrách, kde je vaše strana hodnocena alespoň Elo vašich soupeřů (Advanced: Minimum Elo for my moves).}
translate C ObuilderStyle_trending {Trendy}
translate C ObuilderStyleDesc_trending {Co si silní hráči v posledních letech nejvíce vybírají}
translate C ObuilderStyleTip_trending {Krok s nejvyšším podílem mezi hrami silných hráčů posledních let (Advanced: Recent years).}
translate C ObuilderStyle_sidelines {Sidelines}
translate C ObuilderStyleDesc_sidelines {Méně hrané, ale zdravé pohyby: překvapí soupeře}
translate C ObuilderStyleTip_sidelines {Tah s 2-15 % her, který je alespoň tak dobrý jako hlavní tah: podle cloudového hodnocení (v rozmezí 0,3 od nejlepších), když je jeden, jinak zelená nebo ! / !? knižní tah, jinak skóre opravené na počet her a stejně vysoký výkon.}
translate C ObuilderStyle_sharp {Ostrý}
translate C ObuilderStyleDesc_sharp {Složité pozice a rozhodující výsledky}
translate C ObuilderStyleTip_sharp {Málo remíz a skóre alespoň 45 %; králové na protilehlých křídlech počítají v její prospěch.}
translate C ObuilderStyle_gambits {Gambity}
translate C ObuilderStyleDesc_gambits {Materiál daný pro iniciativu a rozvoj}
translate C ObuilderStyleTip_gambits {V nejhranějším pokračování je vaše strana alespoň o pěšce dolů během několika půltahů; stále musí dosáhnout alespoň 42 % a při hodnocení cloudu nesmí být horší než asi -0,7.}
translate C ObuilderStyle_solid {Solidní}
translate C ObuilderStyleDesc_solid {Klidné pozice, výměny a malé riziko}
translate C ObuilderStyleTip_solid {Mnoho tahů, skóre alespoň 48 % a figurky vyměněné během několika půltahů.}
translate C ObuilderStyleFallback {V pozicích %s styl nenašel žádný pohyb: byly tam použity hlavní čáry.}
translate C ObuilderSources {Zdroje}
translate C ObuilderDatabase {Referenční databáze}
translate C ObuilderDatabaseTip {Hry, ze kterých pocházejí statistiky. Jako první je vybrána databáze otevřeného stromového okna.}
translate C ObuilderDatabaseHelp {Zásadní: každý pohyb a procento pochází z jeho her. Čím větší a novější, tím lepší.}
translate C ObuilderBook {Rezervovat}
translate C ObuilderBookTip {Kniha OpenBook Rich (.obr) hodnotí tahy: červená a ? / ?! ty se nikdy nevybírají, zelené a ! / !? ty se počítají jako zvuk pro Sidelines. Jakákoli kniha, také Polyglot (.bin), poskytuje váš poslední tah řádku, kde databáze neobsahuje žádné hry.}
translate C ObuilderNoBook {Žádná kniha}
translate C ObuilderOtherBook {Ostatní...}
translate C ObuilderNoBookHint {Hry a cloudové hodnocení rozhodují samy. Nejlepší je ChessBase .ctg kniha, která označuje dobré a špatné tahy (Nástroje: Převést CTG na OBR); bez jednoho je Elo2400.bin dodáván s programem.}
translate C ObuilderObrHint {Pohyby, které označí jako špatné, se nikdy nevyberou, ty, které označí jako dobré, se počítají jako zvukové vedlejší linie.}
translate C ObuilderBinHint {Ukončuje řádek, kde databáze neobsahuje žádné hry: Elo2400.bin s tím, co si vybrali hráči nad 2400. Nejlepší je kniha ChessBase .ctg, která také označuje dobré a špatné tahy: Nástroje: Převést CTG na OBR.}
translate C ObuilderBookMove {rezervovat}
translate C ObuilderCloudEval {Lichess hodnocení cloudu}
translate C ObuilderCloudEvalHelp {Názor motoru na Sidelines, Gambits a konec každého řádku. Pozice (FEN) se zasílají na lichess.org.}
translate C ObuilderCloudEvalTip {Zdarma a bez účtu. Používá se pro kvalitu Sidelines a Gambits, symbol hodnocení na konci každého řádku a váš poslední tah, kde databáze neobsahuje žádné hry. Často chybí hluboké polohy; bez sítě je soubor stejně vytvořen.}
translate C ObuilderEvalDown {Lichess neodpověděl: soubor byl vytvořen bez vyhodnocení cloudu.}
translate C ObuilderEvalMove {cloudové hodnocení}
translate C ObuilderReplyStats {Napište, jak často se jednotlivé odpovědi přehrávají}
translate C ObuilderReplyStatsHelp {Pouze pokud má soupeř více než jednu odpověď, například: 3.Bc4 {Nf6 52 %, Bc5 43 % (52919 her)}}
translate C ObuilderReplyStatsTip {Komentář před odpověďmi vám na první pohled sdělí, jak často se každá hraje. Čísla jsou čísla celé databáze v den sestavení, jako v okně Strom; pořadí je pořadí řádků, první odpovědi s největší pravděpodobností dnes od vašich soupeřů (viz jejich Elo): ten, který předběhl odpověď, která se hrála více v minulosti, říká „nedávno před“ tím. Vypněte jej pro čistší zápis, například pokud soubor přejde do masky.}
translate C ObuilderAdvanced {Moderní}
translate C ObuilderOpt_pCutoff {Práh pravděpodobnosti}
translate C ObuilderOptHelp_pCutoff {Soupeřova odpověď je zahrnuta pouze v případě, že jí dosáhne alespoň tento podíl her ze startovní pozice. Nižší = větší soubor.}
translate C ObuilderOptTip_pCutoff {Podíl započítává pouze soupeřovy volby: vaše vlastní tahy jej nesnižují. Hodnota Quick prep poskytuje několik krátkých řádků, turnaj je soubor turnajového hráče.}
translate C ObuilderOpt_minGames {Minimální počet her}
translate C ObuilderOptHelp_minGames {Odpověď odehraná v menším počtu her nevstoupí: příliš málo na to, aby rozeznalo zvyk od náhody.}
translate C ObuilderOptTip_minGames {Započítáno v celé referenční databázi. Nejhranější odpovědí je výjimka: řada s ní pokračuje až na minimum her pro vaše tahy.}
translate C ObuilderOpt_minGamesMine {Minimální počet her pro vaše pohyby}
translate C ObuilderOptHelp_minGamesMine {Jeden z vašich tahů je kandidátem pouze tehdy, pokud jej silní hráči hráli alespoň tolikrát. S menším počtem her se linka zastaví.}
translate C ObuilderOptTip_minGamesMine {Pokud mezi hrami silných hráčů nedosáhne žádný tah, jsou použity všechny hry z databáze.}
translate C ObuilderOpt_maxPly {Maximální hloubka}
translate C ObuilderOptHelp_maxPly {Poloviční pohyby za výchozí pozici.}
translate C ObuilderOptTip_maxPly {Linka, která se zastaví ve vašem tahu, vás na konci stále dostane.}
translate C ObuilderOpt_maxLines {Maximum linek}
translate C ObuilderOptHelp_maxLines {Omezení počtu řádků: ponechány ty nejpravděpodobnější.}
translate C ObuilderOptTip_maxLines {Čáry se pěstují z nejpravděpodobnější pozice jako první, takže čepice řeže ty nejvzácnější, ať jsou kdekoli.}
translate C ObuilderOpt_maxReplies {Odpovědi na pozici}
translate C ObuilderOptHelp_maxReplies {Kolik soupeřů odpoví maximálně na každou pozici.}
translate C ObuilderOptTip_maxReplies {Nejhranější odpovědi jsou na prvním místě.}
translate C ObuilderOpt_myAlternatives {Vaše alternativy}
translate C ObuilderOptHelp_myAlternatives {Druhá volba pro vaši stranu, vedle vašeho hlavního tahu.}
translate C ObuilderOptTip_myAlternatives {0 = pouze jeden tah. Alternativa začíná svou pravděpodobností vynásobenou váhou níže, takže její čáry jsou kratší.}
translate C ObuilderOpt_altFactor {Váha alternativ}
translate C ObuilderOptHelp_altFactor {Mezi 0 a 1: čím nižší, tím kratší jsou řádky druhé volby.}
translate C ObuilderOptTip_altFactor {Pravděpodobnost alternativy je pravděpodobnost pozice krát tato váha.}
translate C ObuilderOpt_theoryElo {Minimální Elo pro mé pohyby}
translate C ObuilderOptHelp_theoryElo {Vaše pohyby jsou vybírány z her hráčů, kteří mají alespoň toto hodnocení. 0 = Elo vašich protivníků.}
translate C ObuilderOptTip_theoryElo {S 0 sleduje průměrné Elo vašich soupeřů až do 2400. Napište číslo, které se budete učit od silnějších hráčů, než jsou ti, které potkáte.}
translate C ObuilderOpt_trendYears {Poslední roky}
translate C ObuilderOptHelp_trendYears {Kolik posledních let se počítá jako aktuální, pro odpovědi soupeře a pro styl Trending.}
translate C ObuilderOptTip_trendYears {Počítáno zpětně od aktuálního roku. Móda se mění: odpověď běžná před dvaceti lety se dnes stěží setká.}
translate C ObuilderOpt_modelGames {Modelové hry}
translate C ObuilderOptHelp_modelGames {Zakončí každou linii hrou, ze které se můžete poučit, vyhranou na vaší straně (remíza, kde žádná výhra nestojí za mnoho).}
translate C ObuilderOptTip_modelGames {Preferováni jsou silní hráči, především na vaší straně a proti soupeři ne o moc slabšímu a poslední roky. Prohraná hra se nikdy neukáže.}
translate C ObuilderOpt_extendMain {Pokračujte v řádcích}
translate C ObuilderOptHelp_extendMain {Pod prahem pokračuje řádek s nejhranější odpovědí místo zastavení.}
translate C ObuilderOpt_extendFloor {Jak daleko linky pokračují}
translate C ObuilderOptHelp_extendFloor {Čára pokračuje pod prahovou hodnotou, přičemž její pravděpodobnost je alespoň tento podíl prahové hodnoty.}
translate C ObuilderOptTip_extendFloor {Vzácné linie začínají blíže k němu a končí dříve než ty hlavní. Vyšší = kratší řádky; 0 = až do maximální hloubky.}
translate C ObuilderOptTip_extendMain {Práh pak rozhoduje o tom, kde se soubor větví; řádky ještě chvíli pokračují, čím více, tím jsou pravděpodobnější.}
translate C ObuilderCriticals {Přidejte vzácné, ale nebezpečné odpovědi}
translate C ObuilderCriticalsHelp {Pasti, pohyby, vaše přirozená odpověď nezvládá, chyby k potrestání: krátká čára, označená jako „Tricky“ nebo „Chyba“}
translate C ObuilderCriticalsTip {Past (kdo ji hraje, má vyšší skóre než své hodnocení), odpověď, kde vaše přirozená odpověď selže, odpověď s jedinou dobrou odpovědí nebo chyba hodná potrestání (rychlá, neviditelná výhra nebo ostrá pozice). Poslední dva potřebují cloudové vyhodnocení.}
translate C ObuilderCritTrap {Tricky: jeho hráči mají skóre %s Elo nad svým hodnocením}
translate C ObuilderCritNatural {Záludné: přirozené %s skóre %s%%, %s %s%%}
translate C ObuilderCritOnly {Záludné: drží pouze %s}
translate C ObuilderCritError {Chyba: potrestat to (%s)}
translate C ObuilderRareLevel {Vzácné na vaší úrovni: %s%% posledních her na %s-%s, %s%% všech her}
translate C ObuilderRareNow {Nyní vzácné: %s%% z posledních her, %s%% ze všech her}
translate C ObuilderStyled {Styl: %s}
translate C ObuilderRefMain {Hlavní linie: %s%%, %s hry}
translate C ObuilderRefBest {Nejlepší motor: %s, %s před dalším pohybem v hloubce %s}
translate C ObuilderRefOtb {Nejlepší ze všech: skóre %s%% více, než předpovídají hodnocení hráčů, ve srovnání s ostatními tahy (%s hry)}
translate C ObuilderBuild {Vytvořit}
translate C ObuilderSearching {Prohledávání databáze...}
translate C ObuilderProgress {Pozice: %s, řádky: %s}
translate C ObuilderCancelled {Zrušeno: do hry nebylo nic přidáno}
translate C ObuilderMoved {Deska se během sestavení změnila: do hry nebylo nic přidáno}
translate C ObuilderSummary {Nyní ve hře: %s řádky, %s tahy, %s půltahy hluboko}
translate C ObuilderFromStart {Z výchozí pozice}
translate C ObuilderGames {%s hry}
translate C ObuilderAhead {nedávno před %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate C WoodpeckerTitle {Metoda datel}
translate C WoodpeckerColName {Soubor}
translate C WoodpeckerColExercises {Cvičení}
translate C WoodpeckerColCycle {Cyklus}
translate C WoodpeckerColProgress {Tento cyklus}
translate C WoodpeckerColLast {Poslední sezení}
translate C WoodpeckerColDays {Dny}
translate C WoodpeckerColTime {Doba řešení}
translate C WoodpeckerColResults {vyřešeno/nepovedlo se}
translate C WoodpeckerColPct {Skóre}
translate C WoodpeckerColDate {Datum}
translate C WoodpeckerColDuration {Trvání}
translate C WoodpeckerColPoints {Body}
translate C WoodpeckerNew {Nová sada...}
translate C WoodpeckerOpenDatabase {Otevřete databázi hádanek}
translate C WoodpeckerTrain {Vlak}
translate C WoodpeckerEvaluate {Vyhodnotit...}
translate C WoodpeckerStats {Statistika}
translate C WoodpeckerDelete {Vymazat}
translate C WoodpeckerContinue {Pokračovat (Enter)}
translate C WoodpeckerSessionOptions {Zasedání}
translate C WoodpeckerAutoPause {Po každém cvičení pauza}
translate C WoodpeckerNoIdlePause {Nepřestávejte při nečinnosti (hodiny běží dál)}
translate C WoodpeckerPausedAfter {Po cvičení pauza. Projděte řešením a poté stiskněte Pokračovat (Enter).}
translate C WoodpeckerPause {Pauza}
translate C WoodpeckerResume {Resumé}
translate C WoodpeckerEnd {Ukončete relaci}
translate C WoodpeckerNoSets {Zatím žádná sada: stiskněte Nová sada, chcete-li začít s hádankami obsaženými ve Scid, stáhnout si další z Lichess nebo použít knihu PGN.}
translate C WoodpeckerUnrated {%d z %d cvičení nemají žádné ! /!! známky: vyhodnoťte sadu, abyste získali tyto bonusy (dřívější relace jsou také hodnoceny).}
translate C WoodpeckerCycleOver {Cyklus %d je dokončen. Odpočívejte do %s, pak začne další cyklus s polovinou dnů.}
translate C WoodpeckerCycleLine {Cyklus %d: %d/%d hotovo, %d dny plánované, termín %s.}
translate C WoodpeckerQuotaLine {Dnes: %d z %d cvičení.}
translate C WoodpeckerQuotaRaised {Jste trochu pozadu: dnešní cíl je %d místo %d.}
translate C WoodpeckerDeadlineMoved {Po přestávce se termín posunul o %d dnů na %s; denní cíl je %d.}
translate C WoodpeckerOverStretch {Cyklus dosáhl dvojnásobku své plánované délky: konečný termín zůstává na %s a denní cíl je %d.}
translate C WoodpeckerDeleteAsk {Smazat sadu "%s" s její databází a statistikami?}
translate C WoodpeckerNewTitle {Nová sada Datel}
translate C WoodpeckerName {Jméno}
translate C WoodpeckerFromLichess {Hádanky z Lichess}
translate C WoodpeckerFromPuzzles {Hádanky, které jsou součástí Scid (hádanky s klasifikací Lichess)}
translate C WoodpeckerAdvanced {Moderní}
translate C WoodpeckerUseLichess {Získejte hádanky z Lichess místo přiložených sad}
translate C WoodpeckerPicking {Výběr hádanek...}
translate C WoodpeckerShortAsk {Pouze %d z %d hádanek, které jste požadovali, jsou ponechány na vaší úrovni mezi těmi, které jsou součástí Scid.

Stáhnout další %d z Lichess?

Ne: sada je vytvořena z nalezených hádanek.}
translate C WoodpeckerNoPuzzles {Pro tuto úroveň, téma a stranu nezbývá žádná hádanka.}
translate C WoodpeckerCount {Cvičení}
translate C WoodpeckerDifficulty {Obtížnost}
translate C WoodpeckerTheme {Téma}
translate C WoodpeckerThemeMix {Smíšené (doporučeno)}
translate C WoodpeckerColor {Strana}
translate C WoodpeckerColor_both {Obě}
translate C WoodpeckerColor_white {Bílý}
translate C WoodpeckerColor_black {Černý}
translate C WoodpeckerToken {Lichess token}
translate C WoodpeckerFromFile {Databáze PGN nebo Scid (např. kniha)}
translate C WoodpeckerFileHelp {Každá hra, která začíná z nastavené pozice, se stává cvičením: její hlavní linií je řešení, variace jsou ignorovány. Autorův! a !! jsou zachovány.}
translate C WoodpeckerDays1 {První cyklus (dny)}
translate C WoodpeckerRestDays {Odpočinek mezi cykly (dny)}
translate C WoodpeckerDaysHelp {Každý další cyklus má polovinu dní předchozího: cílem je snížit čas řešení každého cyklu na polovinu.}
translate C WoodpeckerLoad {Přibližně %d cvičení denně po dobu %d dnů.}
translate C WoodpeckerLoadOneDay {Všechna %d cvičení za jeden den.}
translate C WoodpeckerLoadLeft {O %d cvičení denně pro %d zbývající dny.}
translate C WoodpeckerCircle {Vnitřní kruh...}
translate C WoodpeckerCircleTitle {Vnitřní kruh}
translate C WoodpeckerCircleIntro {Nemáte dostatek času na celou sadu? Nechte si pouze jeho první cvičení: stanou se vaším cyklem, který budete opakovat tak často, jak budete chtít, s obvyklými dny odpočinku a statistikami. Nic se nesmaže: ostatní cvičení počkejte, dokud se nerozhodnete, co s nimi uděláte.}
translate C WoodpeckerCircleSize {Cvičení v kruhu}
translate C WoodpeckerCircleOf {z %d}
translate C WoodpeckerCircleDaysLeft {Zbývající dny v cyklu %d}
translate C WoodpeckerCircleDaysNext {Dny cyklu %d}
translate C WoodpeckerCircleRest {Další %d cvičení:}
translate C WoodpeckerCircleKeep {Nechte je zamčené v této sadě}
translate C WoodpeckerCircleMove {Nyní je přesuňte do nové sady}
translate C WoodpeckerCircleGive {Vraťte je do přiložených hádanek}
translate C WoodpeckerCircleKeepHelp {Doporučeno. Zůstávají v souboru se svými ! a !! a jsou vynechány z cyklů. Otevřete je později pomocí Vnitřního kruhu...: poté následují po kruhu.}
translate C WoodpeckerCircleMoveHelp {Stávají se souborem svých vlastních, trénovaných podle vlastního rozvrhu; tato sada zachovává pouze kruh.}
translate C WoodpeckerCircleGiveHelp {Nadobro opustí tuto sadu a nová sada je může znovu nakreslit. Vaše statistiky o nich zůstanou.}
translate C WoodpeckerCircleOpenNow {Tento cyklus dokončí kruh a poté pokračuje s %d otevřenými cvičeními. Každý další cyklus zachovává toto pořadí: nejprve kruh, potom ostatní.}
translate C WoodpeckerCircleOpenNext {Od cyklu %d má každý cyklus všechna %d cvičení: nejprve kruh, potom otevřená.}
translate C WoodpeckerCircleNewName {Název nové sady}
translate C WoodpeckerCircleStart {Začněte kruh}
translate C WoodpeckerCircleState {Tato sestava trénuje vnitřní kruh: první %d cvičení. Ostatní %d jsou uzamčeny. Co by se s nimi mělo stát?}
translate C WoodpeckerCircleOpenHere {Otevřete je v této sadě po kruhu}
translate C WoodpeckerCircleOpenMove {Přesuňte je do nové sady}
translate C WoodpeckerCircleOpenGive {Vraťte je do přiložených hádanek}
translate C WoodpeckerCircleOpen {OTEVŘENO}
translate C WoodpeckerCircleGiveAsk {Vrátit %d cvičení k přiloženým hádankám? Tuto množinu nadobro opustí (vaše statistiky zůstanou) a nová množina je může vylosovat znovu.}
translate C WoodpeckerCirclePart {%s, část 2}
translate C WoodpeckerCircleNote {Vnitřní kruh: trénujete první %d cvičení; %d další jsou uzamčeny (otevřete je vnitřním kruhem...).}
translate C WoodpeckerCircleNone {Tento cyklus má příliš málo cvičení pro vnitřní kruh.}
translate C WoodpeckerCircleMoved {%d cvičení přesunuta do nové sady "%s".}
translate C WoodpeckerDanger {Nebezpečná zóna}
translate C WoodpeckerReset {Resetovat statistiky...}
translate C WoodpeckerResetTitle {Resetovat statistiky}
translate C WoodpeckerResetAsk {Spustit "%s" znovu od cyklu 1, jako by to bylo nové?

Vaše dosavadní statistiky (%d odehraná cvičení) jsou archivovány ve složce sady, nejsou smazány: "Obnovit statistiky" je vrátí zpět. Cvičení a jejich! a !! zůstat takoví, jací jsou. Vnitřní kruh je odstraněn, takže cyklus je znovu celá sada.}
translate C WoodpeckerResetDo {Resetovat}
translate C WoodpeckerRestore {Obnovit statistiku %s...}
translate C WoodpeckerRestoreAsk {Vrátit statistiky odložené na %s?}
translate C WoodpeckerRestoreSwap {Aktuální (%d odehraná cvičení) jsou odložena na jejich místo, takže můžete přepnout zpět.}
translate C WoodpeckerCreate {Vytvořit}
translate C WoodpeckerBadNumber {Neplatné číslo: %s}
translate C WoodpeckerNoDifficulty {Vyberte si alespoň jednu obtížnost a množství cviků.}
translate C WoodpeckerDownloading {Stahování hádanek z Lichess...}
translate C WoodpeckerBuilding {Budování databáze sady...}
translate C WoodpeckerCreateFailed {Sadu nelze vytvořit:
%s}
translate C WoodpeckerCreated {Sada vytvořena: %d cvičení.}
translate C WoodpeckerFewer {Lichess dal %d z %d hádanek, o které požádal.}
translate C WoodpeckerNoFile {Nelze číst %s}
translate C WoodpeckerSkipped {%d hry byly přeskočeny (žádné nastavení pozice nebo žádné tahy).}
translate C WoodpeckerMarksIncluded {Klíč se pohybuje! a !! jsou již označeny, takže můžete začít. Sadu s vlastním motorem můžete stále hodnotit z její nabídky.}
translate C WoodpeckerEvalRecommended {Vyhodnotit to nyní pomocí recenze? Důrazně doporučujeme: označuje pohyby klíčů! a !!, které získávají bonusové body. Trvá to asi sekundu na cvičení a lze to provést i později.}
translate C WoodpeckerLevel_easiest {Nejjednodušší}
translate C WoodpeckerLevel_easier {Jednodušší}
translate C WoodpeckerLevel_normal {Normální}
translate C WoodpeckerLevel_harder {Těžší}
translate C WoodpeckerLevel_hardest {Nejtěžší}
translate C WoodpeckerEvalBusy {Vyhodnocení již probíhá.}
translate C WoodpeckerSomeAnnotated {Anotace již existují u %d z %d cvičení. Doplnit ostatní recenzí, nebo recenzi přepsat vše?}
translate C WoodpeckerComplete {Kompletní s recenzí}
translate C WoodpeckerOverwrite {Přepište recenzí}
translate C WoodpeckerAllAnnotated {Všechna %d cvičení jsou již opatřena poznámkami, takže kontrola je nepovinná. Přepsat značky autora značkami recenze?}
translate C WoodpeckerKeep {Ponechte si anotace}
translate C WoodpeckerEvaluating {Hodnocení sady...}
translate C WoodpeckerEvalPhase_deep {Recenze: hledání řešení}
translate C WoodpeckerEvalPhase_shallow {Recenze: které pohyby jsou zřejmé}
translate C WoodpeckerEvalPhase_write {Psaní značek}
translate C WoodpeckerEvalDone {Provedené hodnocení: %d cvičení; %d pohyby označené ! a %d označené !!, z %d tahů k nalezení.}
translate C WoodpeckerNoEngine {Není nakonfigurován žádný UCI engine (Nástroje > Motory).}
translate C WoodpeckerEvalAsk {Vyhodnoťte %d cvičení s tímto motorem:}
translate C WoodpeckerOtherMode {Dalším tréninkem nebo hrou je použití desky.}
translate C WoodpeckerDatabaseBusy {Databázi sady nelze číst, když hrací desku používá jiná hra nebo trénink. Dokončete to a zkuste to znovu.}
translate C WoodpeckerDatabaseUnsaved {Databáze sady obsahuje neuložené změny. Před pokračováním je uložte nebo zlikvidujte.}
translate C WoodpeckerNoSlot {Žádný volný databázový slot pro relaci: zavřete databázi a zkuste to znovu.
(%s)}
translate C WoodpeckerRestAsk {Ostatní dny končí %s. Přesto spustit cyklus %d?}
translate C WoodpeckerUnratedShort {%d cvičení se nevyhodnocují: počítá se pouze řádek.}
translate C WoodpeckerRes1 {vyřešeno}
translate C WoodpeckerRes2 {nepodařilo}
translate C WoodpeckerPaceHead {Průměrný}
translate C WoodpeckerPacePer {za cvičení}
translate C WoodpeckerPaceTarget {cíl %s s}
translate C WoodpeckerCardStreak {Pruh}
translate C WoodpeckerCardPoints {Body}
translate C WoodpeckerCardDeadline {Lhůta}
translate C WoodpeckerStreakSub {čisté v řadě}
translate C WoodpeckerPointsSub {z možných}
translate C WoodpeckerDaysLeft {zbývající dny}
translate C WoodpeckerExercise {Cvičení %d z %d}
translate C WoodpeckerWhiteToMove {Bílá k pohybu}
translate C WoodpeckerBlackToMove {Černá k pohybu}
translate C WoodpeckerYourMove {Váš pohyb.}
translate C WoodpeckerSolved {Vyřešeno!}
translate C WoodpeckerFailed {Nepodařilo se.}
translate C WoodpeckerPoints {+%s / %s}
translate C WoodpeckerNoMarks {(nevyhodnoceno: ne ! / !! bonus zatím)}
translate C WoodpeckerQuotaDone {Dnešní cíl splněn! Pokračujte nebo relaci ukončete.}
translate C WoodpeckerSolutionShown {Projděte si řešení na desce nebo na kartě a stiskněte Enter.}
translate C WoodpeckerPaused {Pozastaveno.}
translate C WoodpeckerAutoPaused {Pozastaveno: bez pohybu po dobu dvou minut. Čas pryč se nepočítá.}
translate C WoodpeckerSessionOver {Relace skončila}
translate C WoodpeckerCycleComplete {Cyklus %d dokončen!}
translate C WoodpeckerSumDate {Datum}
translate C WoodpeckerSumDuration {Trvání}
translate C WoodpeckerSumExercises {Cvičení dokončena}
translate C WoodpeckerSumPoints {%s z %s bodů}
translate C WoodpeckerSumAvg {Průměr na cvičení}
translate C WoodpeckerSumQuota {Dnešní cíl}
translate C WoodpeckerSumCompare {Oproti předchozímu cyklu: %d rychleji, %d pomaleji, %d chyby opraveny, %d nové chyby.}
translate C WoodpeckerSumReview {Ke kontrole: cvičení %s}
translate C WoodpeckerCyclesTitle {Cykly}
translate C WoodpeckerSessionsTitle {Relace}
translate C WoodpeckerStatsNote {Body používají známky hodnocení %d. Dřívější relace jsou hodnoceny stejnými známkami, takže cykly se spravedlivě porovnávají.}
translate C WoodpeckerNoData {Zatím žádný cyklus}
translate C WoodpeckerChartLegend {pruhy: doba řešení přerušovaná: cíl (předchozí cyklus poloviční)}
translate C WoodpeckerTagline {Řešte stejnou sadu znovu a znovu, pokaždé rychleji.}
translate C WoodpeckerExit {Opustit relaci}
translate C WoodpeckerMore {Více cvičení}
translate C WoodpeckerToday {Dnes}
translate C WoodpeckerCycleShort {Cyklus %d}
translate C WoodpeckerDaysPlanned {Naplánováno %d dnů}
translate C WoodpeckerExercisesShort {cvičení}
translate C WoodpeckerDeadline {termín %s}
translate C WoodpeckerHidden {Řešení se objeví zde.}
translate C WoodpeckerSumCycle {Cyklus}
translate C WoodpeckerTokenSave {Uložit a zkontrolovat}
translate C WoodpeckerTokenCreate {Vytvořte token (skládačka rozsahu: čtení)}
translate C WoodpeckerTokenOk {✓ Token funguje: %s.}
translate C WoodpeckerTokenRating {Hodnocení hádanky %s.}
translate C WoodpeckerTokenNoScope {Tento token postrádá rozsah puzzle:read: vytvořte si jej pomocí výše uvedeného odkazu.}
translate C WoodpeckerTokenInvalid {Lichess tento token nezná.}
translate C WoodpeckerTokenUnchecked {Token nelze zkontrolovat (žádné připojení?). Bude se používat tak, jak je.}
translate C WoodpeckerTokenChecking {Kontrola tokenu...}
translate C WoodpeckerTokenMissing {Žádný token? Funguje to také s hodnocením hádanky zadaným výše (profil Lichess, hádanky). Stahování je pomalejší a mohou se objevit hádanky, které jste již vyřešili na Lichess; s tokenem je to rychlejší.}
translate C WoodpeckerPreset_automatic {Automaticky (jednodušší)}
translate C WoodpeckerPreset_standard {Standardní (doporučeno)}
translate C WoodpeckerPreset_challenge {Náročný}
translate C WoodpeckerPreset_tough {Tvrdý (většinou nad vaší úrovní)}
translate C WoodpeckerPreset_custom {Zvyk...}
translate C WoodpeckerPresetHelp_automatic {Většinou jednoduché taktiky, vidět je najednou: první cíl knihy.}
translate C WoodpeckerPresetHelp_standard {O čtvrtinu snazší, většina kolem vaší úrovně, o několik těžších – poměr částí knihy pro snadné a středně pokročilé.}
translate C WoodpeckerPresetHelp_challenge {Kolem a nad vaší úrovní, pro silné hráče (jako část knihy pro pokročilé).}
translate C WoodpeckerPresetHelp_tough {Většinou hodně nad vaší úrovní, pro silné hráče, kteří se chtějí protáhnout.}
translate C WoodpeckerPresetHelp_custom {Sami si vyberte podíl každé úrovně Lichess.}
translate C WoodpeckerPresetRating {Úrovně se vztahují k vašemu Lichess hodnocení puzzle (%s).}
translate C WoodpeckerPresetNoRating {Úrovně jsou relativní k vašemu Lichess hodnocení puzzle.}
translate C WoodpeckerRatingAsk {Vaše Lichess hodnocení hádanky}
translate C WoodpeckerBadRating {Zadejte své Lichess hodnocení hádanek (400-3200): je na vašem profilu Lichess v části Hádanky.}
translate C WoodpeckerPresetStated {Úrovně se vztahují k vámi zadanému hodnocení (%s).}
translate C WoodpeckerDataDir {Složka dat metody datel (prázdná: vlastní Scid)}
translate C WoodpeckerNoDataDir {Složku dat datel nelze nalézt:\n%s\n\nJe disk připojen? Složka se nastavuje v Možnosti > Prostředky.}
translate C WoodpeckerDataDirMove {%d Sady datelů jsou v předchozí složce dat:\n%s\n\nPřesunout je do nové?\n%s\n\nNe: nová složka začne prázdná a sady zůstanou tam, kde jsou.}
translate C WoodpeckerDataDirHasSets {Nová datová složka již obsahuje sady %d (synchronizované z jiného počítače?):\n%s\n\nScid je používá. Sady předchozí složky zůstávají v:\n%s}

# Board screenshot
menuText C ToolsScreenshot "Snímek obrazovky desky" 0 \
  {Uložte aktuální pozici desky jako obrázek PNG}
translate C ScreenshotTitle {Snímek obrazovky desky}
translate C ScreenshotFileType {obrázky PNG}
translate C ScreenshotOverwrite {Soubor s tímto názvem již existuje. Přepsat to?}
translate C ScreenshotError {Snímek obrazovky se nepodařilo uložit.}
translate C ScreenshotSaved {Snímek obrazovky desky uložen:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText C ToolsPublishLichessStudy "Publikovat aktuální hru ke studiu Lichess..." 0 \
  {Publikujte aktuální hru jako novou kapitolu jedné z vašich studií Lichess}
translate C LichessStudyTitle {Publikovat do studie Lichess}
translate C LichessStudyToPublish {Publikování: %s (jedna kapitola na hru)}
translate C LichessStudyToken {Lichess token:}
translate C LichessStudyCreateToken {Vytvořte token (rozsah studie:čtení a studium:zápis)}
translate C LichessStudySearch {Vyhledávací studie:}
translate C LichessStudyChapterSettings {Nastavení kapitoly}
translate C LichessStudyOrientation {Orientace:}
translate C LichessStudyOrientationAuto {Automatický}
translate C LichessStudyAnalysisMode {Režim analýzy:}
translate C LichessStudyModeNormal {Normální analýza}
translate C LichessStudyModeConceal {Skrýt další tahy}
translate C LichessStudyModePractice {Cvičte s počítačem}
translate C LichessStudyModeGamebook {Interaktivní lekce}
translate C LichessStudyCreateNew {Nebo vytvořte novou studii}
translate C LichessStudyName {Jméno:}
translate C LichessStudyVisibility {Viditelnost:}
translate C LichessStudyVisPrivate {Soukromé}
translate C LichessStudyVisUnlisted {Neuvedeno}
translate C LichessStudyVisPublic {Veřejnost}
translate C LichessStudyCreateAndPublish {Vytvářejte a publikujte}
translate C LichessStudyAddByLink {Studie, do které přispíváte (odkaz):}
translate C LichessStudyUnnamed {Studie %s}
translate C LichessStudyAddButton {Přidat}
translate C LichessStudyReload {Znovu načíst seznam}
translate C LichessStudyPublishButton {Publikovat}
translate C LichessStudyPublishGames {Publikovat do studie Lichess (%s)...}
translate C LichessStudyAddedByLink {přidáno odkazem}

translate C LichessStudyNeedToken {Vložte svůj žeton Lichess a stiskněte "Uložit".}
translate C LichessStudyLoading {Načítání studií...}
translate C LichessStudyAccountStatus {Účet %s: %s studie. Vyberte jeden a stiskněte "Publikovat".}
translate C LichessStudyTokenInvalid {Token obsahuje neplatné znaky: zkopírujte jej znovu z Lichess.}
translate C LichessStudySaveTokenFirst {Nejprve si uložte svůj žeton Lichess.}
translate C LichessStudyChecking {Kontrola studie %s...}
translate C LichessStudyPickStudy {Nejprve vyberte studii ze seznamu.}
translate C LichessStudyAddLinkPrompt {Vložte odkaz na studii, např. https://lichess.org/study/AbCd1234}
translate C LichessStudyNameLength {Název studie musí mít 2 až 100 znaků.}
translate C LichessStudyCreating {Vytváření studie „%s“...}
translate C LichessStudyCreateFailed {Nelze vytvořit studii „%s“: %s\n\nNic nebylo publikováno.}
translate C LichessStudyDbClosed {Databáze již není otevřená.}
translate C LichessStudyTooManyGames {Vybrali jste %s hry, ale studie Lichess obsahuje maximálně %s kapitol.}
translate C LichessStudyNoGame {Na herním plánu není žádná hra.\n\nChcete-li publikovat hry z databáze, vyberte je v seznamu her a použijte nabídku po kliknutí pravým tlačítkem.}
translate C LichessStudyNoUsername {Nelze přečíst uživatelské jméno z odpovědi Lichess.}
translate C LichessStudyCurlNotFound {curl nenalezen: je potřeba si promluvit s Lichessem.}
translate C LichessStudyGameNotFound {Hra %s nebyla v databázi nalezena.}
translate C LichessStudyCannotRead {Nelze číst hru %s: %s}

translate C LichessStudyFull {studie je plná: studie Lichess obsahuje maximálně %s kapitol.}
translate C LichessStudyNoAnswer {Žádná odpověď od Lichess: zkontrolujte připojení k internetu.}
translate C LichessStudy401 {Neplatný nebo vypršelý token (401).}
translate C LichessStudy403 {Povolení odepřeno (403): token postrádá rozsahy studie: čtení/studie: zápis nebo do této studie nemůžete zapisovat.}
translate C LichessStudy404 {Studie nenalezena (404) nebo je soukromá a nejste členem.}
translate C LichessStudy429 {Příliš mnoho požadavků na Lichess (429): počkejte minutu a zkuste to znovu.}
translate C LichessStudyHttpError {Lichess (HTTP %s): %s}
translate C LichessStudyUnexpected {Neočekávaná odpověď od Lichess (HTTP %s). %s}
translate C LichessStudyNetworkError {Chyba sítě: %s}

translate C LichessStudyOvfFree {„%s“ má pouze %s volné kapitoly z %s (limit Lichess), ale chcete publikovat %s hry.}
translate C LichessStudyOvfFull {"%s" je plné: studie Lichess obsahuje maximálně %s kapitol.}
translate C LichessStudyOvfQuestion {%s\n\nCo chcete dělat?}
translate C LichessStudyOvfFirst {Zde publikujte pouze první %s hry (%s nebudou publikovány)}
translate C LichessStudyOvfSplit {Zveřejněte první %s hry zde a další %s v nové studii}
translate C LichessStudyOvfAllNew {Publikovat všechny %s hry v nové studii}
translate C LichessStudyOvfName {Nový název studie:}

translate C LichessStudyCancelled {Zveřejnění zrušeno: nic nebylo zveřejněno.}
translate C LichessStudyCheckingFree {Kontrola volných kapitol v „%s“...}
translate C LichessStudyPublishing {Publikování %s her do „%s“...}
translate C LichessStudyGamesNotPublished {Hry nebyly publikovány, protože studie je plná: %s.}
translate C LichessStudyEmptyNew {Byla vytvořena nová studie „%s“, ale neobsahuje žádnou z her (%s).}
translate C LichessStudyNothingPublished {Nic nebylo zveřejněno.%s}
translate C LichessStudyReport {Vytvořeno %s z %s kapitol (%s).%s\n\nOtevřít studii ve vašem prohlížeči?}
translate C LichessStudyReportItem {%s v „%s“}
translate C LichessStudyNoChapters {Nebyla vytvořena žádná kapitola.%s}
translate C LichessStudyReports {Zprávy Lichess: %s}

translate C About {O}
translate C AboutConfigDir {Konfigurační adresář: %s}
translate C Back {Zpt}
translate C Apply {Použít}
translate C Browse {Prohlet}
translate C Cancel {Zruit}
translate C Continue {Pokraovat}
translate C Clear {Vyistit}
translate C Close {Zavt}
translate C Contents {Obsah}
translate C Defaults {Pedvolen}
translate C InvertSearch {Invertovat vyhledvn}
translate C Delete {Vymazat}
translate C Graph {Graf}
translate C Help {Npovda}
translate C Hide {Skrt}
translate C Import {Import}
translate C Index {Index}
translate C LoadGame {Nathnout partii}
translate C PgnOpenInViewer {Otevřít v prohlížeči PGN}
translate C MergeGame {Pipojit partii}
translate C MergeVariation {Sloučit variace}
translate C MergeVariationIn {Sloučit variaci v}
translate C MergeGames {Pipojit partie}
translate C MergeIncludeVars {Zahrňte variace a komentáře}
translate C MergeUpToMove {Nahoru k pohybu:}
translate C MergeUnsavedGame {otevřená hra, dosud neuložená}
translate C MergeChooseGame {V seznamu vyberte hru, do které se chcete sloučit.}
translate C MergeNothingNew {Tato hra již obsahuje všechny tyto pohyby.}
translate C Preview {Nhled}
translate C Revert {Vrtit se}
translate C Rename {Přejmenovat}
translate C Save {Uloit}
translate C Presets {Předvolby}
translate C SavePreset {Uložit předvolbu vyhledávání}
translate C PresetName {Název předvolby:}
translate C Search {Hledat}
translate C Stop {Stop}
translate C Store {Uschovat}
translate C Update {Aktualizovat}
translate C ChangeOrient {Zmnit orientaci okna}
translate C ShowIcons {Zobrazit ikony}
translate C None {Nic}
translate C First {Prvn}
translate C Current {Aktuln}
translate C Last {Posledn}

# General messages:
translate C game {partie}
translate C games {partie}
translate C move {tah}
translate C moves {tahy}
translate C all {ve}
translate C Yes {Ano}
translate C No {Ne}
translate C AreYouSure {jsi si jistý?}
translate C Both {Oba}
translate C King {Krl}
translate C Queen {Dma}
translate C Rook {V}
translate C Bishop {Stelec}
translate C Knight {Jezdec}
translate C Pawn {Pec}
translate C White {Bl}
translate C Black {ern}
translate C Player {Hr}
translate C Rating {Rating}
translate C RatingDiff {Rozdl v ratingu (Bl - ern)}
translate C AverageRating {Prmrn rating}
translate C Event {Turnaj}
translate C Site {Msto}
translate C Country {Zem}
translate C IgnoreColors {Ignorovat barvy}
translate C Date {Datum}
translate C EventDate {Datum turnaje}
translate C Decade {Dekda}
translate C Year {Rok}
translate C Month {Msc}
translate C Months {Leden nor Bezen Duben Kvten erven ervenec Srpen Z jen Listopad Prosinec}
translate C Days {Ned Pon te St tv Pt Sob}
translate C YearToToday {Rok zpt}
translate C YearToTodayTooltip {Nastavte datum od 1 roku zpt do dneka}
translate C Result {Vsledek}
translate C Round {Kolo}
translate C Length {Dlka}
translate C ECOCode {ECO kd}
translate C ECO {ECO}
translate C Deleted {Vymazn(a)}
translate C SearchResults {Hledat vsledky}
translate C OpeningTheDatabase {Databze zahjen}
translate C Database {Databze}
translate C MenuDatabaseSlot {Základ %d: %s}
translate C MenuImportIntoSlot {do %d: %s}
translate C Filter {Filtr}
translate C noGames {dn partie}
translate C allGames {vechny partie}
translate C empty {przdn}
translate C clipbase {schrnka}
translate C score {skre}
translate C StartPos {Poten pozice}
translate C Total {Celkem}
translate C readonly {jen ke ten}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate C DbDlBusy {Sbírka her se již importuje. Počkejte prosím na dokončení.}
translate C DbDlTarget {Vložte hry:}
translate C DbDlNewBase {Nová databáze}
translate C DbDlNoDuplicates {Hry, které již otevřená databáze obsahuje (stejní hráči, datum, výsledek a tahy), jsou přeskočeny, takže pozdější import znovu přidá pouze nové hry.}
translate C DbDlNewBaseTitle {Pojmenujte novou databázi}
translate C DbDlBaseOpen {Databáze %s je otevřená. Zavřete jej nebo zvolte jiný název.}
translate C DbDlConfirm {Soubory %d, celkem %s, budou staženy a rozbaleny. Rozbalené hry potřebují při importu několikrát tolik volného místa na disku. Pokračovat?}
translate C DbDlDownloading {Stahování %s: %s z %s}
translate C DbDlDownloadingNoSize {Stahování %s: %s}
translate C DbDlUnpacking {Rozbalování %s...}
translate C DbDlFailed {%s nelze stáhnout:
%s}
translate C DbDlUnreachable {Server nebyl dostupný nebo již nemá soubor.}
translate C DbDlIncomplete {Stahování se zastavilo dříve, než dorazil celý soubor.}
translate C DbDlNoDownloader {Stažení vyžaduje curl nebo balíček Tcl tls.}
translate C DbDlNo7z {Rozbalení souboru .7z vyžaduje 7-Zip (7zz, 7z nebo 7za) nebo bsdtar. Nainstalujte jeden z nich nebo soubor rozbalte sami a vyberte soubor .pgn nebo .si5 v něm.}
translate C DbDlUnpackFailed {%s nelze rozbalit:
%s}
translate C DbDlNoGames {V %s nebyl nalezen žádný soubor PGN ani databáze Scid.}
translate C DbDlNeedPgn {Tento soubor je databází Scid, která se může stát pouze novou databází. Chcete-li přidat hry do otevřené databáze, stáhněte si místo toho jeden ze souborů PGN.}
translate C DbDlExists {%s již existuje. Zvolte jiný název pro novou databázi.}
translate C DbDlLumbraBrowser {Gigabase společnosti Lumbra lze stáhnout pouze z její webové stránky, která se nyní otevře ve vašem prohlížeči.}
translate C DbDlLumbraNew {Pro novou databázi si stáhněte "Lumbra's Gigabase OTB, si5 - Scid 5.0" (nebo "Online") nebo jeden ze souborů PGN.}
translate C DbDlLumbraUpdate {Chcete-li databázi aktualizovat, stáhněte si soubor PGN, například "OTB částečné %d". Hry, které již databáze obsahuje, jsou přeskočeny.}
translate C DbDlLumbraThenChoose {Po dokončení stahování vyberete stažený soubor.}
translate C DbDlLumbraWaiting {Po dokončení stahování klikněte na OK a vyberte stažený soubor.}
translate C DbDlLumbraFiles {Soubory Gigabase společnosti Lumbra}
translate C DbDlChooseFile {Vyberte stažený soubor Gigabase společnosti Lumbra}
translate C DbImportTwicLatest {Importovat TWIC (nejnovější)}
translate C DbImportTwicCurrentYear {Importovat TWIC (aktuální rok)}
translate C DbImportTwicAll {Importovat TWIC (všechny problémy)}
translate C DbDlTwicChecking {Kontrola nejnovějšího problému TWIC...}
translate C DbDlTwicProgress {Stahování TWIC #%d (%d z %d)...}
translate C DbDlTwicUnpacking {Rozbalení a sloučení TWIC #%d (%d z %d)...}
translate C DbDlTwicMissing {%d z %d TWIC problémů se nepodařilo stáhnout:
%s

Importovat problémy, které byly staženy?}

# Import games (skip duplicates):
translate C ImportInto {Importovat do:}
translate C ImportStripComments {Odstraňte komentáře z importovaných her}
translate C Clipbase {Clipbase}
translate C NoWritableDatabases {Nejsou otevřené žádné zapisovatelné databáze. Nejprve prosím otevřete nebo vytvořte databázi.}
translate C Imported {Importováno}
translate C Updated {Aktualizováno}
translate C Into {do}
translate C Skipped {Přeskočeno}
translate C DuplicateGame {duplicitní hra}
translate C DuplicateGames {duplicitní hry}
translate C PgnErrorsWarnings {Chyby/varování PGN:}
translate C NoPgnErrorsWarnings {bez chyb nebo varování PGN.}
translate C NoPgnGameFound {Text ke vložení neobsahuje žádnou hru PGN.}
translate C AddGamesConfirm {Přidat %1$d hry do databáze „%2$s“?}
translate C NoGameSelected {V seznamu není vybrána žádná hra}
translate C GameCopied {Hra byla zkopírována do schránky}
translate C GamesCopied {%d hry zkopírovány do schránky}
translate C GamePasted {Hra vložená ze schránky}
translate C GamesPasted {%d hry vložené ze schránky}

# Standard error messages:
translate C ErrNotOpen {To nen oteven databze.}
translate C ErrReadOnly {Tato databze je jen ke ten; neme bt zmnna.}
translate C ErrSearchInterrupted {Hledn bylo perueno; vsledky nejsou kompletn.}
translate C ErrNoClockComments {V tto he nebyly nalezeny dn komente hodin [%clk].    Chcete-li pout tuto funkci, pidejte hodiny prostednictvm okna Komente (Ctrl+E).}
translate C WebInterfaceMissing {Webové rozhraní (scid-web) není součástí této instalace. Dodává se s vydanými balíčky po verzi 5.1.4.88.}
translate C WebInterfaceFailed {Webové rozhraní nelze spustit:}
translate C WebInterfaceOpenBases {Databáze otevřené ve scidCommunity se otevírají pouze pro čtení ve webovém rozhraní. Chcete-li uložit hry z prohlížeče, nejprve zde zavřete databázi.\n\nDatabázi otevřenou v prohlížeči zde nelze otevřít, dokud se webové rozhraní nezastaví.}
translate C WebInterfaceOpenBasesWin {Databáze otevřené ve scidCommunity nelze otevřít ve webovém rozhraní. Chcete-li jej použít v prohlížeči, nejprve jej zde zavřete.\n\nDatabázi otevřenou v prohlížeči zde nelze otevřít, dokud se webové rozhraní nezastaví.}
translate C ErrFileInUse {Chyba: soubor se již používá. Zavřete všechny ostatní aplikace používající tuto databázi.}

# Drag and drop
translate C DndCannotOpenUri {Nelze otevřít URI}
translate C DndInvalidUri {Neplatný identifikátor URI}
translate C DndUriRejected {URI zamítnuto}
translate C DndUriRejectedDetail {Databáze Scid (.si5, .si4, .si3) nebo soubory PGN/EPD.}
translate C DndEmptyUriList {Ve přetaženém seznamu URI nebyly nalezeny žádné soubory}
translate C DndOwnerDidntRespond {Přetažení se nezdařilo: vlastník výběru neodpověděl}




# Game information:
translate C twin {zdvojen}
translate C deleted {vymazan}
translate C comment {koment}
translate C hidden {skryt}
translate C LastMove {Posledn tah}
translate C NextMove {Nsledujc tah}
translate C GameStart {Zatek partie}
translate C LineStart {Zatek srie tah}
translate C GameEnd {Konec partie}
translate C LineEnd {Konec srie tah}

# Player information:
translate C PInfoAll {Vsledky <b>vech</b> parti}
translate C PInfoFilter {Vsledky <b>filtrovanch</b> parti}
translate C PInfoAgainst {Vsledky proti}
translate C PInfoMostWhite {Nejastj zahjen za bl}
translate C PInfoMostBlack {Nejastj zahjen za ern}
translate C PInfoRating {Historie ratingu}
translate C PInfoBio {Biografie}
translate C PInfoEditInfo {Upravit informace}
translate C PInfoEloFile {Soubor}

# Tablebase information:
translate C Draw {Remza}
translate C with {s}
translate C only {jen}
translate C lose {prohrt}
translate C loses {prohrv}

# Tip of the day:
translate C Tip {Tip}
translate C TipAtStartup {Tip pi sputn}
translate C TipConvertPGN {Lep vkon mete doshnout pevodem soubor PGN}

# Tree window menus:
menuText C TreeFile "Soubor" 0
menuText C TreeFileFillWithBase "Naplnit cache z databze" 0 {Naplnit cachovac soubor vemi partiemi z aktuln databze}
menuText C TreeFileFillWithGame "Naplnit cache parti" 0 {Naplnit cachovac soubor aktuln parti z aktuln databze}
menuText C TreeFileSetCacheSize "Velikost cache" 0 {Nastavit velikost cache}
menuText C TreeFileCacheInfo "Informace o cache" 0 {Zskat informaci o vyuit cache}
menuText C TreeFileSave "Uloit cache soubor" 0 \
  {Uloit stromov cache (.stc) soubor}
menuText C TreeFileFill "Naplnit cache soubor" 0 \
  {Naplnit cache soubor nejbnjmi pozicemi zahjen}
menuText C TreeFileBest "Seznam nejlepch parti" 0 {Zobrazit seznam nejlepch parti  stromu}
menuText C TreeFileGraph "Okno grafu" 0 {Zobrazit graf pro tuto vtev stromu}
menuText C TreeFileCopy "Koprovat text stromu do clipboardu" 0 \
  {Koprovat stromov statistiky do textovho vbru}
menuText C TreeFileClose "Zavt stromov okno" 0 {Zavt stromov okno}
menuText C TreeMask "Maska" 0
menuText C TreeMaskNew "Nov" 0 {Nov maska}
menuText C TreeMaskOpen "Otevt" 0 {Otevt masku}
menuText C TreeMaskOpenRecent "Otevt nedvnou" 0 {Otevt nedvnou masku}
menuText C TreeMaskSave "Uloit" 0 {Uloit masku}
menuText C TreeMaskClose "Zavt" 0 {Uzavt masku}
menuText C TreeMaskFillWithGame "Naplnit parti" 0 {Naplnit masku parti}
menuText C TreeMaskFillWithBase "Naplnit databz" 0 {Naplnit masku vemi partiemi z databze}
menuText C TreeMaskInfo "Informace" 0 {Ukzat statistiku aktuln masky}
menuText C TreeMaskDisplay "Ukzat mapu masky" 0 {Ukzat data masky ve form stromu}
menuText C TreeMaskSearch "Hledat" 0 {Hledat v aktuln masce}
menuText C TreeSort "adit" 2
menuText C TreeSortAlpha "Abecedn" 0
menuText C TreeSortECO "ECO kd" 0
menuText C TreeSortFreq "Frekvence" 0
menuText C TreeSortScore "Skre" 0
menuText C TreeOpt "Volby" 0
menuText C TreeOptSlowmode "Pomal reim" 0 {Pomal reim aktualizace (vysok pesnost)}
menuText C TreeOptFastmode "Rychl reim" 0 {Rychl reim aktualizace (beze zmny poad tah)}
menuText C TreeOptFastAndSlowmode "Rychl a pomal reim" 0 {Rychl reim a potom pomal reim aktualizace}
menuText C TreeOptStartStop "Automatick aktualizace" 0 {Pepnout automatick aktualizace stromovho okna}
menuText C TreeOptLock "Zamknout" 0 {Zamknout/Odemknout strom k aktuln databzi}
menuText C TreeOptAutoLoadMask "Automaticky načíst poslední masku" 0 \
  {Automaticky otevřít naposledy použitou masku, když se otevře stromové okno}
menuText C TreeOptTraining "Trnink" 0 {Zapnout/Vypnout stromov trninkov md}
menuText C TreeOptDepth "Hloubka pohybu" 0 {Poet polovinch tah k zobrazen ve stromu (1-4)}
menuText C TreeOptAutosave "Automatick ukldn cache souboru" 0 \
  {Automatick ukldn cache souboru pi uzaven stromovho okna}
menuText C TreeHelp "Npovda" 0
menuText C TreeHelpTree "Npovda - Strom" 11
menuText C TreeHelpIndex "Index npovdy" 0
menuText C TreeFindGames "Najít partie s anotací" 0 {Vytvořit seznam partií, kde byl tento tah hrán s anotací}
translate C SaveCache {Uloit cache}
translate C Training {Trnink}
translate C PlayFromHere {Hrát odtud}
translate C PlayFromHereHelp {Motor odpoví, když je nejdříve dosaženo buď časového nebo hloubkového limitu. Nula znamená žádný limit pro toto pole.}
translate C PlayFromHereLimit {Nastavte časový a hloubkový limit}
translate C PlayFromHereBusy {Nejprve dokončete aktuální recenzi nebo Dokončete hru.}
translate C TreeTrainingEndOfLine {Dosažen konec řádku.}
translate C TreeTrainingMoveNotInBase {Tento přesun není v databázi.}
translate C LockTree {Zamknout}
translate C TreeDepth {Hloubka stromu (pl tahu):}
translate C TreeLocked {Zamknuto}
translate C TreeTimingSearch {vyhledávání}
translate C TreeTimingStats {statistiky}
translate C TreeBest {Nejlep}
translate C TreeBestGames {Nejlep partie stromu}
translate C TreeFindAnyAnn {jakákoli anotace}
translate C TreeFindStalePos {Aktuální pozice již neodpovídá anotované pozici stromu.\nVraťte se k ní a zkuste to znovu.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate C TreeTitleRow \
{Tah                           ECO       Frekvence    Skre  PrElo Perf avLen  PrRok %remz   %Vyhrt}
translate C TreeTotal {CELKEM}
translate C TreeWindowTitle {Strom}
translate C DoYouWantToSaveFirst {Chcete nejprve uloit}
translate C AddToMask {Pidat do masky}
translate C RemoveFromMask {Odstranit z masky}
translate C AddThisMoveToMask {Pidat tento tah do masky}
translate C SearchMask {Hledat v masce}
translate C DisplayMask {Zobrazit masku}
translate C Nag {Nag kd}
translate C Marker {Znaka}
translate C Include {Zahrnout}
translate C Exclude {Vylouit}
translate C MainLine {Hlavn varianta}
translate C Bookmark {Zloka}
translate C NewLine {Nov varianta}
translate C ToBeVerified {K proven}
translate C ToTrain {Trnovat}
translate C Dubious {Pochybn}
translate C ToRemove {Odstranit}
translate C NoMarker {dn znaka}
translate C ColorMarker {Barva}
translate C WhiteMark {Bl}
translate C GreenMark {Zelen}
translate C YellowMark {lut}
translate C BlueMark {Modr}
translate C RedMark {erven}
translate C CommentMove {Okomentovat tah}
translate C CommentPosition {Okomentovat pozici}
translate C AddMoveToMaskFirst {Nejprve pidejte tah do masky}
translate C OpenAMaskFileFirst {Nejprve otevete soubor masky}
translate C Positions {Pozice}
translate C Moves {Tahy}

# Finder window:
menuText C FinderFile "Soubor" 0
menuText C FinderFileSubdirs "Hledat v podadresch" 0
menuText C FinderFileClose "Zavt vyhledva soubor" 0
menuText C FinderSort "adit" 2
menuText C FinderSortType "Typ" 0
menuText C FinderSortSize "Velikost" 0
menuText C FinderSortMod "Zmnno" 0
menuText C FinderSortName "Jmno" 0
menuText C FinderSortPath "Cesta" 0
menuText C FinderTypes "Typy" 0
menuText C FinderTypesScid "Databze Scidu" 0
menuText C FinderTypesOld "Databze Scidu starho formtu" 15
menuText C FinderTypesPGN "PGN soubory" 0
menuText C FinderTypesEPD "EPD soubory" 0
menuText C FinderTypesRep "Repertorov soubory" 0
menuText C FinderHelp "Npovda" 0
menuText C FinderHelpFinder "Npovda - Vyhledva soubor" 11
menuText C FinderHelpIndex "Index npovdy" 0
translate C FileFinder {Vyhledva soubor}
translate C FinderDir {Adres}
translate C FinderDirs {Adrese}
translate C FinderFiles {Soubory}
translate C FinderUpDir {nahoru}
translate C FinderCtxOpen {Otevt}
translate C FinderCtxBackup {Zlohovat}
translate C FinderCtxCopy {Koprovat}
translate C FinderCtxMove {Pesunout}
translate C FinderCtxDelete {Smazat}

# Player finder:
menuText C PListFile "Soubor" 0
menuText C PListFileUpdate "Aktualizovat" 0
menuText C PListFileClose "Zavt vyhledva hr" 0
menuText C PListSort "adit" 2
menuText C PListSortName "Jmno" 0
menuText C PListSortElo "ELO" 0
menuText C PListSortGames "Partie" 0
menuText C PListSortOldest "Nejstar" 3
menuText C PListSortNewest "Nejnovj" 3

# Tournament finder:
menuText C TmtFile "Soubor" 0
menuText C TmtFileUpdate "Aktualizovat" 0
menuText C TmtFileClose "Zavt vyhledva soubor" 0
menuText C TmtSort "adit" 2
menuText C TmtSortDate "Datum" 0
menuText C TmtSortPlayers "Hri" 0
menuText C TmtSortGames "Partie" 0
menuText C TmtSortElo "ELO" 0
menuText C TmtSortSite "Msto" 0
menuText C TmtSortEvent "Turnaj" 0
menuText C TmtSortWinner "Vtz" 0
translate C TmtLimit "Limit seznamu"
translate C TmtMeanElo "Prmrn ELO"
translate C TmtNone "dn odpovdajc turnaje nebyly nalezeny."

# Graph windows:
menuText C GraphFile "Soubor" 0
menuText C GraphFileColor "Uloit jako barevn Postscript..." 12
menuText C GraphFileGrey "Uloit jako ernobl Postscript..." 13
menuText C GraphFileClose "Zavt okno" 0
menuText C GraphOptions "Volby" 0
menuText C GraphOptionsWhite "Bl" 0
menuText C GraphOptionsBlack "ern" 1
menuText C GraphOptionsBoth "Oba" 0
menuText C GraphOptionsPInfo "Informace o hri" 0
menuText C GraphOptionsEloFile "Elo ze souboru hodnocen" 0
menuText C GraphOptionsEloDB "Elo z databze" 0
translate C GraphFilterTitle "Graf filtru: procento her, kter doshly pozice"
translate C GraphAbsFilterTitle "Graf filtru: etnost parti"
translate C GraphWinPctTitle "Graf filtru: % výhry (1-0 a 0-1) na aktuální pozici podle roku"
translate C ConfigureFilter {Konfigurovat x-souadnici pro rok, rating a tahy}
translate C FilterEstimate "Odhadnout"
translate C TitleFilterGraph "scidCommunity: Graf filtru"
translate C WinPct "% výhry"
translate C GraphLine "Spojnicový graf"
translate C GraphBar "Sloupcový graf"
translate C GraphPopup "Popup Board"
translate C PgnVarClose {Zavřete všechny varianty}
translate C PgnVarOpen {Otevřete všechny varianty}
translate C PgnEvaluate {Vyhodnoťte}
translate C PgnSaveEval {Uložit hodnocení}
translate C PgnOptShort "Krátké (3 řádkové) záhlaví"
translate C PgnOptSymbols "Symbolické poznámky"
translate C PgnOptIndentC "Odsadit komentáře"
translate C PgnOptIndentV "Variace odsazení"
translate C PgnOptColumn "Styl sloupce (jeden tah na řádek)"
translate C PgnOptSpace "Mezera za čísly přesunu"
translate C PgnOptStripMarks "Odstraňte barevné kódy čtverců/šipek"
translate C PgnOptBoldMainLine "Pro pohyby hlavní čáry použijte tučný text"
translate C PgnOptCenter "Střed aktuálního pohybu"

# Analysis window:
translate C AddAllVariations {Pidat vechny varianty}
translate C AddMove {Pidat tah}
translate C RemoveMove {Odebrat Přesunout}
translate C Annotate {Anotace}
translate C FinishGame {Ukonit partii}
translate C StartEngine {Spustit hern program}
translate C LockEngine {Uzamt hern program v aktuln pozici}
translate C AnalysisCommand {Program pro analzu}
translate C PreviousChoices {Pedchoz vybran programy}
translate C AnnotateTime {Nastavit as mezi tahy v sekundch}
translate C AnnotateAll {Pro tahy obou stran}
translate C AnnotateWhite {Pouze pro tahy blho}
translate C AnnotateBlack {Pouze pro tahy ernho}
translate C AnnotateBlundersOnlyScoreChange {Analza ukazuje hrubou chybu, jestlie se skre zmn z/na: }
translate C LowPriority {Nzk priorita procesoru}
translate C ConfigureInformant {Informtor}
translate C Informant!? {Zajmav tah}
translate C Informant? {Slab tah}
translate C Informant?? {Hrub chyba}
translate C Informant?! {Pochybn tah}
translate C Informant+= {Bl m malou vhodu}
translate C Informant+/- {Bl m stedn vhodu}
translate C Informant+- {Bl m rozhodujc vhodu}
translate C Informant+-- {Partie je povaovna za vyhranou}
translate C AnalysisAutoCommentTooltip {Generujte AI koment pro celou hru}
translate C MoveLabelBest {Nejlepší}
translate C MoveLabelExcellent {Výborný}
translate C MoveLabelGood {Dobrý}
translate C MoveLabelInaccuracy {Nepřesnost}
translate C MoveLabelMistake {Chyba}
translate C MoveLabelBlunder {Hrubá chyba}
translate C MoveLabelBrilliant {Brilantní}
translate C MoveLabelGreat {Skvělý}
translate C MoveLabelMiss {Promarněná šance}
translate C MoveLabelForced {Vynucený}
translate C MoveLabelBook {Teorie}
translate C GameComment {Koment ke he}
translate C GameCommentTooltip {Naskenujte hru pro anotovan pohyby a vygenerujte souhrn AI}
translate C ReviewGameButton {Prohlídka partie}
translate C ReviewGameButtonTooltip {Projdi všechny tahy aktuální varianty a ohodnoť je}
translate C ReviewMoveButton {Komentář k tahu}
translate C ReviewMoveButtonTooltip {Ohodnoť zahraný tah odsud a zapiš ho}
translate C ReviewSettings {Nastavení prohlídky}
translate C ReviewSettingsTooltip {Configure the review settings}
translate C ToolsWhatThreat {Co hrozí?}
translate C ToolsWhatThreatTooltip {Zeptej se enginu, čím hrozí strana na tahu}
translate C WhatThreatRunning {Analýza hrozeb už běží.}
translate C WhatThreatNoEngine {Není nastaven žádný engine. Vyberte jej v Nástroje -> Seznam enginů, nebo nejprve otevřete okno enginu.}
translate C WhatThreatNoPosition {Není žádná pozice k prohlédnutí.}
translate C WhatThreatNoMove {Není zde žádný tah k okomentování. Přejdi nejprve na tah v partii.}
translate C WhatThreatFailed {Analýzu hrozeb se nepodařilo spustit: %s}
translate C WhatThreatNothingForcing {%s zde nemá nic vynucujícího: žádný tah nezíská materiál ani nedá šach.}
translate C ReviewVerifier {Ověřovací engine}
translate C ReviewVerifierOff {Vypnuto (bez ověření)}
translate C ReviewVarLines {Varianty k zápisu}
translate C ReviewVarCp {Mez variant (cp)}
translate C ReviewReplaceMarks {Nahraďte konfliktní známky a hodnocení}
translate C ReviewLabelsTab {Štítky}
translate C ReviewLabelsIntro {Ty vybírají, která slova recenze zapíše do komentářů k pohybu hry (Herní recenze, dávková anotace a komentář k pohybu). [%eval …] se zapisuje vždy; značky desky se těmito boxy nemění.}
translate C ReviewLabelDescBest {horní tah, první volba motoru}
translate C ReviewLabelDescExcellent {skluz, ztráta méně než 2% šance na výhru}
translate C ReviewLabelDescGood {skluz, ztráta 2–5% šance na výhru}
translate C ReviewLabelDescInaccuracy {chyba, ztráta šance na výhru 5–10 %.}
translate C ReviewLabelDescMistake {chyba, 10–20% ztracená šance na výhru}
translate C ReviewLabelDescBlunder {chyba, ztráta 20% nebo více výherní šance}
translate C ReviewLabelDescBrilliant {zvuková oběť, nejvyšší tah a ještě ne vítězství}
translate C ReviewLabelDescGreat {jediný tah, udrží hru nebo uloží ztracenou pozici}
translate C ReviewLabelDescMiss {zahozená vítězná výhoda}
translate C ReviewLabelDescForced {jediný legální tah, žádný jiný tah nelze hrát}
translate C ReviewLabelDescBook {knižní tah, následuje po úvodní knize}
translate C ReviewMoveWait {Čekat na hloubku prohlídky}
translate C ReviewMovetime {Časový limit (ms)}
translate C ReviewCloudAdopted {%s from the cloud}
translate C ReviewCloudEval {Cloud pre-pass}
translate C ReviewEstimatedRating {výkonnostní hodnocení (z této partie)}
translate C ReviewOpeningMoves {Otevírací pohyby}
translate C ReviewFromPreset {%s (z předvolby motoru)}
translate C ReviewProgress {Prohlíží se pozice %s z %s}
translate C ReviewWaitForDepth {Čeká se na hloubku %s}
translate C ReviewFailed {Prohlídka selhala: %s}
translate C ReviewCoach {Text trenéra}
translate C ReviewCoachProgress {anotace %s z %s · text %s z %s}
translate C ReviewCoachStreamWaiting {Čekání na odpověď...}
translate C ReviewWriting {Zapisuji přehled...}
translate C ReviewCoachSettings {Nastavení trenéra...}
translate C ReviewTab {Recenze}
translate C ReviewCoachTab {Trenér}
translate C CoachRequestCeilingLabel {Celkový časový limit (v sekundách):}
translate C CoachRequestCeilingHint {Celý požadavek je po uplynutí této doby zastaven, i když stále odpovídá. Bez omezení umožňuje pomalému modelu dokončit, jak dlouho potřebuje.}
translate C CoachCeilingNoLimit {Bez omezení}
translate C CoachIdleTimeoutLabel {Vzdát se poté, co po dobu (minut) nikdo neodpověděl:}
translate C CoachIdleTimeoutHint {Pokud po tolik minut nedorazí žádná data, požadavek se zastaví a pokus se zopakuje (0 jej vypne). Výše uvedený celkový časový limit může stále zastavit odpověď, která stále přichází.}
translate C CoachEffortLabel {Rozumné úsilí:}
translate C CoachEffortOllamaHint {Ollamovo myšlení pro tento model.}
translate C CoachEffortOllamaUnreadHint {Ovládání myšlení modelu nebylo možné přečíst; true nebo false je odeslána podle Ollamova myšlení.}
translate C CoachEffortOpenAIHint {Hodnoty, které tento koncový bod přijímá pro tento model. Hodnota, kterou nepřijme, může požadavek selhat.}
translate C CoachEffortOpenAIUnknownHint {Tento koncový bod nepropaguje své úrovně uvažování; toto jsou běžná jména, nikoli zaručený seznam.}
translate C CoachEffortPGSHint {Odesláno jako logické_snažení. výchozí model neodesílá nic; žádný nevypíná myšlení tam, kde ho model podporuje, a vyšší úrovně vyžadují více přemýšlení.}
translate C CoachEffortPGSThinkOff {Zdokumentováno pro tento model: standardně nemyslí; zvolte vysokou nebo maximální pro zapnutí myšlení.}
translate C CoachEffortPGSThinkOn {Zdokumentováno pro tento model: standardně myslí; pro rychlou a přímou odpověď nevybírejte žádné.}
translate C CoachThinkingLevelLabel {Úroveň myšlení:}
translate C CoachThinkingBudgetLabel {Přemýšlený rozpočet:}
translate C CoachEffortGeminiLevelHint {Kolik může model přemýšlet, než odpoví.}
translate C CoachEffortGeminiBudgetHint {Žetony, které model může strávit přemýšlením, nebo 0 pro vypnutí myšlení tam, kde to model umožňuje.}
translate C CoachEffortDeepSeekHint {Úsilí DeepSeek o zdůvodnění tohoto požadavku.}
translate C CoachModelsLoading {Načítání modelů...}
translate C CoachModelsNeedKey {Nejprve zadejte klíč API pro načtení seznamu modelů.}
translate C CoachModelsNeedEndpoint {Chcete-li načíst seznam modelů, zadejte nejprve koncový bod.}
translate C CoachModelsFailed {Nelze načíst seznam modelů z}
translate C CoachPresetLabel {Přednastaveno:}
translate C CoachPresetSaveAs {Uložit jako...}
translate C CoachPresetUpdate {Aktualizovat}
translate C CoachPresetDelete {Vymazat}
translate C CoachPresetName {Název předvolby:}
translate C CoachPresetSaveTitle {Uložit předvolbu}
translate C ReviewCoachNoModel {Text trenéra je zapnutý, ale není nastaven žádný model. V nastavení přehledu otevřete kartu Coach a vyberte poskytovatele a model.}
translate C ReviewCoachKept {Přehled zrušen: zachováno %s z %s poznámek trenéra.}
translate C ReviewCoachFailed {Kouč próza: %s z %s odpovědí selhalo; %s se vrátil s prózou. První selhání bylo: %s}
translate C ReviewCoachDiscarded {Přehled je hotový, ale text trenéra byl zahozen: během psaní modelu byla otevřena jiná partie.}
translate C ReviewCoachSummaryLabel {Shrnutí}
translate C ReviewCoachLevelLabel {Úroveň}
translate C ReviewCoachOpeningLabel {Otevírací}
translate C ReviewCoachOpeningPhase {Fáze otevírání}
translate C ReviewCoachMiddlegamePhase {Fáze střední hry}
translate C ReviewCoachEndgamePhase {Závěrečná fáze}
translate C ReviewCoachPhase {pohyby %d-%d - přesnost W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate C ReviewReportMarker {Recenze hry}
translate C ReviewReportSide {%s: %s%% přesnost, ACPL %d}
translate C ReviewReportKeyMoments {Klíčové momenty: %s}
translate C ReviewReportPhases {Fáze: %s}
translate C ReviewReportPhase {%s pohyby %d-%d (%s %.1f / %s %.1f)}
translate C ReviewReportOpening {otevírací}
translate C ReviewReportMiddlegame {střední hra}
translate C ReviewReportEndgame {koncovka}
translate C TimeMs {as (ms)}


# Book window
translate C Book {Knihovna zahjen}
translate C OtherBookMoves {Soupeova knihovna zahjen}
translate C OtherBookMovesTooltip {Tahy, na kter m soupe odpov}
translate C Alphabetical {Abecední}
translate C BookCount {knihy}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate C ObrBookMove {Pohyb}
translate C ObrBookGames {Hry}
translate C ObrBookFrequency {Frekvence}
translate C ObrBookScore {Skóre}
translate C ObrBookWDB {W/D/B %}
translate C ObrBookElo {Elo}
translate C ObrBookPerf {Perf}
translate C ObrBookNoStats {(žádná statistika)}
translate C ObrBookDetail {%s  %d hry (frekvence %.1f%%): +%d =%d -%d (Bílý/Remíza/Černý) skóre %.1f%%  Elo %s  Perf %s  barva %s  příznaky 0x%02X}
translate C ObrColourRed {červený}
translate C ObrColourBlue {modrý}
translate C ObrColourGreen {zelený}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate C CtgChooseSource {Vyberte knihu CTG (.ctg): její soubory .cto a .ctb musí být ve stejné složce}
translate C CtgChooseDest {Vyberte, kam uložit knihu OBR (.obr)}
translate C CtgConverting {Konverze}
translate C CtgConvertDone {Kniha uložena:}

# Configure Engines dialog:
translate C EngineList {Konfigurace motor}
translate C EngineName {Jmno}
translate C EngineCmd {Pkaz}
translate C EngineArgs {Parametry}
translate C EngineLimits {Limity}
translate C EngineLimitsHint {Prázdné pole znamená bez omezení.}
translate C EngineLimitsInvalid {Hloubka musí být 1-500 a časový limit 1-3600000 ms; prázdné pole znamená bez omezení.}
translate C EngineDir {Adres}
translate C EngineElo {ELO}
translate C EngineTime {Datum}
translate C EngineNew {Nov}
translate C EngineEdit {Editace}
translate C EngineRequired {Tun vyznaen poloky jsou povinn; ostatn jsou voliteln}
translate C EngineNameInUse {Engine s nazvem %s jiz existuje. Ulozit tento jako %s?}
translate C EngineProtocol {Komunikan protokol}
translate C EngineNotation {Zpis tah}
translate C EngineFlipEvaluation {Flip hodnocen perspektivy}
translate C EngineShowLog {Zobrazit protokol komunikace}
translate C EboardGuideReplay {E-board: řízené přehrávání}
translate C EboardGuideReplayTip {Jakmile provedete tah, deska se rozsvítí, přejděte k dalšímu tahu hry}
translate C EboardGuidePause {E-board: pauza před dalším tahem (sekundy)}
translate C EboardGuidePauseTip {Čas na přemýšlení po provedení tahu, než se na tabuli rozsvítí další}
translate C EboardGuidePauseAnnotated {E-board: zastavení na anotovaných tazích}
translate C EboardGuidePauseAnnotatedTip {Když má tah komentář nebo značku anotace (!!, !, !?, ?!, ?, ??), počkejte na Vpřed, než rozsvítí další tah}
translate C EngineNetworkd {Pijmte vzdlen pipojen}
translate C EngineSelect {Vyberte aktuln motor}
translate C EngineAddLocal {Pidejte mstn motor}
translate C EngineAddRemote {Pidejte vzdlen motor}
translate C EngineReload {Znovu natte aktuln motor}
translate C EngineClone {Vytvote kopii aktulnho motoru}
translate C EngineDuplicate {Duplikovat}
translate C EngineDelete {Smazat aktuln motor}
translate C EngineOpenWindow {Otevřete okno motoru}
translate C EngineShortcut {Zkratka}
translate C EngineShortcutNone {Žádný}
translate C EngineShortcutWindow {Okno %s (%s)}
translate C EngineShortcutKeys {Klávesové zkratky}
translate C EngineShortcutKeysHelp {Vyberte klíč, který spustí každé okno motoru. Stiskněte Změnit... a poté požadovanou kombinaci kláves. Klávesa již použitá jiným příkazem je odmítnuta.}
translate C EngineShortcutChange {Přeměna...}
translate C EngineShortcutReset {Resetujte na F2 a F3}
translate C EngineShortcutPress {Stiskněte novou kombinaci kláves pro okno Engine %s.\nEscape se zruší.}
translate C EngineShortcutInUse {Klávesa %s je již používána jiným příkazem. Vyberte jiný.}
translate C EngineShortcutUnsafe {Vyberte funkční klávesu nebo kombinaci kláves, která zahrnuje Ctrl, Alt nebo Command.}
translate C EngineShortcutReserved {Tento klíč je vyhrazen operačním systémem nebo úpravou textu. Vyberte jiný.}

# PGN window menus:
menuText C PgnFile "Soubor" 0
menuText C PgnFileCopy "Koprovat partii do clipboardu" 0
menuText C PgnFilePrint "Vytisknout do souboru..." 0
menuText C PgnFileClose "Zavt okno PGN" 0
menuText C PgnOpt "Zobrazit" 0
menuText C PgnOptColor "Barevn zobrazen" 0
menuText C PgnOptShort "Krtk (tdkov) hlavika" 20
menuText C PgnOptSymbols "Symbolick anotace" 0
menuText C PgnOptIndentC "Odsazovat komente" 10
menuText C PgnOptIndentV "Odsazovat varianty" 10
menuText C PgnOptColumn "Sloupcov styl (jeden tah na dek)" 1
menuText C PgnOptSpace "Mezera za slem tahu" 0
menuText C PgnOptStripMarks "Odstranit kdy barevnch pol a ipek" 0
menuText C PgnOptBoldMainLine "Pout tun text pro tahy hlavn varianty" 4
menuText C PgnOptCenter "Střed aktuálního pohybu" 7
menuText C PgnColor "Barvy" 0
menuText C PgnColorHeader "Hlavika..." 0
menuText C PgnColorAnno "Anotace..." 0
menuText C PgnColorComments "Komente..." 0
menuText C PgnColorVars "Varianty..." 0
menuText C PgnColorBackground "Pozad..." 0
menuText C PgnColorMain "Hlavn varianta..." 0
menuText C PgnColorCurrent "Pozad aktulnho tahu..." 1
menuText C PgnHelp "Npovda" 0
menuText C PgnHelpPgn "Npovda - Okno PGN " 16
menuText C PgnHelpIndex "Index npovdy" 0
translate C PgnWindowTitle {Zpis partie - partie %u}

# Notation pane (PGN window) button tooltips:
translate C TBLookupTooltip {Tablebase Lookup na Lichess}
translate C LichessEvalTooltip {Vyhodnocení lichess cloud pro aktuální pozici}
translate C LichessUploadTooltip {Nahrajte hru na Lichess.org}
translate C ChessComTooltip {Otevřete hru v analytickém panelu Chess.com}
translate C ChessDBTooltip {Otevřete aktuální pozici v ChessDB.cn}
translate C LichessOpenExTooltip {Lichess Otevření Průzkumníka pro aktuální pozici}
translate C LichessMonitorTooltip {Pozastavit/obnovit živé aktualizace}

# Crosstable window menus:
menuText C CrosstabFile "Soubor" 0
menuText C CrosstabFileText "Vytisknout do textovho souboru..." 14
menuText C CrosstabFileHtml "Vytisknout do HTML souboru..." 14
menuText C CrosstabFileClose "Zavt okno turnajov tabulky" 0
menuText C CrosstabEdit "Editovat" 0
menuText C CrosstabEditEvent "Turnaj" 0
menuText C CrosstabEditSite "Msto" 0
menuText C CrosstabEditDate "Datum" 0
menuText C CrosstabOpt "Zobrazit" 0
menuText C CrosstabOptAll "Kad s kadm" 0
menuText C CrosstabOptSwiss "vcarsk systm" 3
menuText C CrosstabOptKnockout "Vyazovac" 4
menuText C CrosstabOptAuto "Auto" 0
menuText C CrosstabOptAges "Vk" 0
menuText C CrosstabOptNats "Nrodnost" 0
menuText C CrosstabOptRatings "Rating" 0
menuText C CrosstabOptTitles "Titul" 0
menuText C CrosstabOptBreaks "Vsledky tie-breaku" 10
menuText C CrosstabOptDeleted "Vetn vymazanch parti" 9
menuText C CrosstabOptColors "Barvy (jen pro vcarsk systm)" 0
menuText C CrosstabOptColumnNumbers "slovan sloupce (jen v tabulkch 'kad s kadm')" 3
menuText C CrosstabOptGroup "Skupiny podle skre" 0
menuText C CrosstabSort "adit" 2
menuText C CrosstabSortName "Jmno" 0
menuText C CrosstabSortRating "Rating" 0
menuText C CrosstabSortScore "Skre" 0
menuText C CrosstabColor "Barvy" 0
menuText C CrosstabColorPlain "Prost text" 0
menuText C CrosstabColorHyper "Hypertext" 0
menuText C CrosstabHelp "Npovda" 0
menuText C CrosstabHelpCross "Npovda - Turnajovou tabulku" 11
menuText C CrosstabHelpIndex "Index npovdy" 0
translate C SetFilter {Nastavit filtr}
translate C AddToFilter {Pidat do filtru}
translate C Swiss {vcarsk systm}
translate C Category {Kategorie}

# Opening report window menus:
menuText C OprepFile "Soubor" 0
menuText C OprepFileText "Vytisknout do textovho souboru..." 14
menuText C OprepFileHtml "Vytisknout do HTML souboru..." 14
menuText C OprepFileOptions "Volby" 0
menuText C OprepFileClose "Zavt okno s profilem" 0
menuText C OprepFavorites "Oblben" 0
menuText C OprepFavoritesAdd "Pidat profil..." 0
menuText C OprepFavoritesEdit "Editovat oblben profily..." 0
menuText C OprepFavoritesGenerate "Generovat profil..." 0
menuText C OprepHelp "Npovda" 0
menuText C OprepHelpReport "Npovda - Profil zahjen" 11
menuText C OprepHelpIndex "Index npovdy" 11

# Header search:
translate C HeaderSearch {Hledat podle hlaviky}
translate C EndSideToMove {Strana na tahu na konci hry}
translate C GamesWithNoECO {Partie bez ECO?}
translate C GameLength {Dlka Partie}
translate C FindGamesWith {Najt partie s pznaky}
translate C StdStart {Nestandardn start}
translate C Promotions {Promny}
translate C Variations {Varianty}
translate C Annotations {Anotace}
translate C DeleteFlag {Mazac pznak}
translate C WhiteOpFlag {Zahjen blho}
translate C BlackOpFlag {Zahjen ernho}
translate C MiddlegameFlag {Stedn hra}
translate C EndgameFlag {Koncovka}
translate C NoveltyFlag {Novinka}
translate C PawnFlag {Pcov struktura}
translate C TacticsFlag {Taktika}
translate C QsideFlag {Hra na dmskm kdle}
translate C KsideFlag {Hra na krlovskm kdle}
translate C BrilliancyFlag {Velmi siln tah}
translate C BlunderFlag {Hrub chyba}
translate C UserFlag {Uivatel}
translate C PgnContains {PGN obsahuje text}
translate C PgnTag {ttek}
translate C TagContains {obsahuje}
translate C TagValuesTip {Uveďte všechny hodnoty této značky (například všechny anotátory) a počet her každé z nich}
translate C TagValuesNone {Žádná hra nemá štítek „%s“.}
translate C TagValuesTotal {%1$s jména, %2$s hry}
translate C EcoCodesTotal {%1$s kódy, %2$s hry}
translate C TagValuesWritten {S textem}
translate C TagValuesReplaceTip {Vyberte jedno nebo více jmen v seznamu a nahraďte je tímto}
translate C TagValuesConfirm {Změnit štítek „%1$s“ her %2$s na „%3$s“?}
translate C Variant {Varianta}
translate C Annotator {Anottor}
translate C Cmnts {Pouze komentovan hry}

# Game list window:
translate C GlistNumber {slo}
translate C GlistWhite {Bl}
translate C GlistBlack {ern}
translate C GlistWElo {B-ELO}
translate C GlistBElo {-ELO}
translate C GlistEvent {Turnaj}
translate C GlistSite {Msto}
translate C GlistRound {Kolo}
translate C GlistDate {Datum}
translate C GlistYear {Rok}
translate C GlistEDate {Datum turnaje}
translate C GlistResult {Vsledek}
translate C GlistLength {Dlka}
translate C GlistCountry {Zem}
translate C GlistECO {ECO}
translate C GlistOpening {Zahjen}
translate C GlistEndMaterial {Materil na konci}
translate C GlistDeleted {Vymazn(a)}
translate C GlistFlags {Pznak}
translate C GlistVars {Varianty}
translate C GlistComments {Komente}
translate C GlistAnnos {Anotace}
translate C GlistStart {Poten pozice}
translate C GlistGameNumber {slo partie}
translate C GlistAverageElo {Prmrn Elo}
translate C GlistRating {Hodnocen}
translate C GlistFindText {Hledat text}
translate C GlistMoveField {Pesunout}
translate C GlistEditField {Konfigurovat}
translate C GlistAddField {Pidat}
translate C GlistDeleteField {Odebrat}
translate C GlistWidth {ka}
translate C GlistAlign {Zarovnat}
translate C GlistAlignL {Zarovnat: vlevo}
translate C GlistAlignR {Zarovnat: vpravo}
translate C GlistAlignC {Zarovnat: na sted}
translate C GlistColor {Barva}
translate C GlistSep {Oddlova}
translate C GlistCurrentSep {-- Aktuln --}
translate C GlistNewSort {Nov}
translate C GlistAddToSort {Pidat}

# base sorting
translate C GsortSort {Seadit...}
translate C GsortDate {Datum}
translate C GsortYear {Rok}
translate C GsortEvent {Udlost}
translate C GsortSite {msto}
translate C GsortRound {Kolo}
translate C GsortWhiteName {Bl jmno}
translate C GsortBlackName {ern jmno}
translate C GsortECO {EKO}
translate C GsortResult {Vsledek}
translate C GsortMoveCount {Pesunout poet}
translate C GsortAverageElo {Prmrn Elo}
translate C GsortCountry {Zem}
translate C GsortDeleted {Smazno}
translate C GsortEventDate {Datum udlosti}
translate C GsortWhiteElo {Bl Elo}
translate C GsortBlackElo {ern Elo}
translate C GsortComments {Komente}
translate C GsortVariations {Variace}
translate C GsortNAGs {NAGs}
translate C GsortAscending {Vzestupn}
translate C GsortDescending {Klesajc}
translate C GsortAdd {Pidat}
translate C GsortStore {Obchod}
translate C GsortLoad {Zaten}

# menu shown with right mouse button down on game list.
translate C GlistRemoveSelectedFromFilter {Odebrat vybrané hry z filtru}
translate C GlistExportSelected {Exportovat vybrané hry...}
translate C GlistRemoveThisGameFromFilter  {Odstranit tuto partii z filtru}
translate C GlistRemoveGameAndAboveFromFilter  {Odstranit partii (a vechny nad n) z filtru}
translate C GlistRemoveGameAndBelowFromFilter  {Odstranit partii (a vechny pod n) z filtru}
translate C GlistDeleteGame {Smazat/obnovit tuto partii} 
translate C GlistDeleteAllGames {Smazat vechny partii obsaen ve filtru} 
translate C GlistUndeleteAllGames {Obnovit vechny smazan partie obsaen ve filtru} 
translate C GlistMergeGameInBase {Pipojit partii z jin databze} 

# Maintenance window:
translate C DatabaseName {Jmno databze:}
translate C TypeIcon {Symbol:}
translate C NumOfGames {Partie:}
translate C NumDeletedGames {Vymazan partie:}
translate C NumFilterGames {Partie ve filtru:}
translate C YearRange {Rozsah rok:}
translate C RatingRange {Rozsah ratingu:}
translate C Description {Popis}
translate C Flag {Pznak}
translate C CustomFlags {Uivatelsk pznaky}
translate C DeleteCurrent {Vymazat aktuln partii}
translate C DeleteFilter {Vymazat filtrovan partie}
translate C DeleteAll {Vymazat vechny partie}
translate C UndeleteCurrent {Obnovit aktuln partie po vymazn}
translate C UndeleteFilter {Obnovit filtrovan partie po vymazn}
translate C UndeleteAll {Obnovit vechny partie po vymazn}
translate C DeleteTwins {Vymazat zdvojen partie}
translate C MarkCurrent {Oznait aktivn partii}
translate C MarkFilter {Oznait filtrovan partie}
translate C MarkAll {Oznait vechny partie}
translate C UnmarkCurrent {Odznait aktuln partii}
translate C UnmarkFilter {Odznait filtrovan partie}
translate C UnmarkAll {Odznait vechny partie}
translate C Spellchecking {Kontrola pravopisu}
translate C Players {Hri}
translate C Events {Turnaje}
translate C Sites {Msta}
translate C Rounds {Kola}
translate C DatabaseOps {Databzov operace}
translate C ReclassifyGames {ECO klasifikace parti}
translate C CompactDatabase {Zhutnit databzi}
translate C SortDatabase {adit databzi}
translate C AddEloRatings {Pidat ELO rating}
translate C AutoloadGame {Automaticky otevrat partii .}
translate C StripTags {Odstranit PGN znaky}
translate C StripTag {Odstranit znaku}
translate C Cleaner {itn databze}
translate C CleanerHelp {
    itnm databze Scid provede u aktuln databze vechny drbsk akce, kter zvolte v seznamu.

    Pokud zvolte ECO klasifikaci a mazn zdvojench parti pouij se aktuln nastaven z pslunch dialog.
}
translate C CleanerConfirm {
Jakmile je itn jednou sputno, neme ji bt perueno!

Tato akce me pro velk databze trvat dlouhou dobu v zvislosti na funkcch, kter jste zvolili, a v zvislosti na jejich stvajcm nastaven.

Jste si jisti, e chcete zat s drbskmi funkcemi, kter jste zvolili?
}
# Twinchecker
translate C TwinCheckUndelete {pevrtit; "u" obnov ob)}
translate C TwinCheckprevPair {Pedchoz dvojice}
translate C TwinChecknextPair {Nsledujc dvojice}
translate C TwinChecker {scidCommunity: Kontrola zdvojench parti}
translate C TwinCheckTournament {Partie turnaje:}
translate C TwinCheckNoTwin {dn duplicita  }
translate C TwinCheckNoTwinfound {Pro tuto partii nebyla nalezena dn zdvojen partie.\nPro zobrazen zdvojench parti v tomto okn muste nejprve pout funkci "Smazat zdvojen partie...". }
translate C TwinCheckTag {Sdlet znaky...}
translate C TwinCheckFound1 {Scid nael $result zdvojench parti}
translate C TwinCheckFound2 { a nastavil jim pznak smazn}
translate C TwinCheckNoDelete {V tto databzi nejsou dn partie ke smazn.}
translate C TwinCriteria1 { Vae nastaven pro hledn zdvojench parti mohou zpsobit oznaen\nnezdvojench parti s podobnmi tahy jako zdvojen partie.}
translate C TwinCriteria2 {Pokud pro "stejn tahy" uvedete "Ne", doporuuje se uvst "Ano" pro barvu, udlost, msto, kolo, rok a msc.\Chcete pesto pokraovat a smazat zdvojen partie? }
translate C TwinCriteria3 {Doporuuje se uvst "Ano" pro alespo dv z nastaven "stejn msto", "stejn kolo" a "stejn rok".\nChcete pesto pokraovat a smazat zdvojen partie?}
translate C TwinCriteriaConfirm {scidCommunity: Potvrdit nastaven dvojic}
translate C TwinChangeTag "Zmnit nsledujc tagy partie:\n\n"
translate C AllocRatingDescription "Tento pkaz pouije aktuln soubor kontroly peklep pro pidn Elo rating do parti v tto databzi. Pokud njak hr nem aktuln rating, ale jeho rating z doby sehrn partie je uveden v souboru kontroly peklep, bude tento jeho rating pidn."
translate C RatingOverride "Pepsat stvajc nenulov ratingy?"
translate C AddRatings "Pidat ratingy do:"
translate C AddedRatings {Scid pidal $r Elo rating v $g partich.}

#Bookmark editor
translate C NewSubmenu "Nov podmenu"

# Comment editor:
translate C AnnotationSymbols  {Anotan symboly:}
translate C NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate C Comment {Koment:}
translate C Format {Formát}
translate C Bold {Tučné}
translate C Italic {kurzíva}
translate C Underline {Zdůraznit}
translate C TextColor {Barva textu...}
translate C CommentDefaultColor {Výchozí barva komentáře...}
translate C CommentFont {Písmo...}
translate C RemoveFormatting {Odstraňte formátování}
translate C Family {Rodina}
translate C Size {Velikost}
translate C FontSizeWarning {Velikost písma musí být kladné celé číslo.}
translate C Green {Zelený}
translate C Blue {Modrý}
translate C Red {Červený}
translate C Brown {Hnědý}
translate C CustomColor {Vlastní barva...}
translate C InsertMark {Vloit znaku}
translate C InsertMarkHelp {
Vloit/odstranit znaky: Vyberte barvu, typ, pole.
Vloit/odstranit ipku: Kliknte pravm tlatkem na dv pole.
}

# Nag buttons in comment editor:
translate C GoodMove {Dobr tah}
translate C PoorMove {Slab tah}
translate C ExcellentMove {Vborn tah}
translate C Blunder {Hrub chyba}
translate C InterestingMove {Zajmav tah}
translate C DubiousMove {Pochybn tah}
translate C WhiteDecisiveAdvantage {Bl m rozhodujc vhodu}
translate C BlackDecisiveAdvantage {ern m rozhodujc vhodu}
translate C WhiteClearAdvantage {Bl m jasnou vhodu}
translate C BlackClearAdvantage {ern m jasnou vhodu}
translate C WhiteSlightAdvantage {Bl m malou vhodu}
translate C BlackSlightAdvantage {ern m malou vhodu}
translate C WhiteCrushing {Bl m drtivou vhodu}
translate C BlackCrushing {ern m drtivou vhodu}
translate C Equality {Rovn ance}
translate C Unclear {Nejasn pozice}
translate C Diagram {Diagram}
translate C OnlyMove {Pouze se hýbejte}
translate C ActiveEquality {Rovné šance, aktivní postavení}
translate C WhiteInitiative {Bílý má iniciativu}
translate C BlackInitiative {Černý má iniciativu}
translate C WhiteAttack {Bílý má útok}
translate C BlackAttack {Černý má útok}
translate C BetterIs {Lepší je}
translate C WorseMove {Horší tah}
translate C EquivalentMove {Ekvivalentní pohyb}

# Board search:
translate C BoardSearch {Hledat pozici}
translate C FilterOperation {Operace s aktulnm filtrem:}
translate C SearchAllOpenDatabases {Všechny otevřené databáze}
translate C SearchAllSkipped {Hledání se po chybě zastavilo. %d otevřené databáze nebyly prohledány.}

# Choosing the databases a search runs on:
translate C SelectDatabases {Databáze}
translate C DBSelectTitle {Databáze k vyhledávání}
translate C SelectDBPreset {Přednastaveno:}
translate C DBColumnName {Jméno}
translate C DBColumnStatus {Postavení}
translate C DBColumnGames {Hry}
translate C DBColumnMemory {Paměť}
translate C DBColumnFile {Soubor}
translate C DBColumnFolder {Složka}
translate C DBStatusOpen {Otevřít #%s}
translate C DBStatusClosed {Neotevřeno}
translate C DBSelectNone {Není vybrána žádná databáze}
translate C DBSelectOne {%s (Databáze %s)}
translate C DBSelectOneClosed {%s (neotevřeno)}
translate C DBSelectMany {Databáze %s — %s neotevřené}
translate C DBSelectPicked {%s vybráno — %s není otevřeno}
translate C DBSelectSearchMany {Prohledávání filtrů %s databází.}
translate C DBSelectFailedOpen {%s databáze nelze otevřít a nebyly prohledány: %s}
translate C DBSelectSets {Pohledy}
translate C DBSelectSetsHint {Pohled ukazuje jeden výsledek hledání v několika databázích. Prohledejte jej znovu a upřesněte jej.}
translate C DBSelectSet {Pohled}
translate C DBSelectSetUse {Prohledejte tento pohled}
translate C DBSelectSetClose {Zavřít pohled}
translate C MergedListTitle {Sloučený seznam her}
translate C MergedViewTitle {Zobrazit %s}
translate C MergedPrev {Předchozí stránka}
translate C MergedNext {Další stránka}
translate C MergedStatus {%s databáze, %s hry; zobrazeno %s}
translate C Number {Číslo}
translate C MergedCopyPgn {Kopírovat hry jako PGN}
translate C MergedOneList {Ve výchozím nastavení jeden seznam}
translate C MergedDatabases {Databáze (%s)}
translate C MergedPagerAuto {Automaticky (%s řádků)}
translate C MergedPagerAll {Všechny hry}
translate C MergedPagerCustom {Vlastní… %s}
translate C MergedPagerCustomAsk {Zvyk…}
translate C MergedPagerRows {Hry na stránku:}
translate C MergedPagerPage {Strana %s z %s}
translate C MergedMembersTitle {Databáze}
translate C MergedMembersAdd {Přidat databázi…}
translate C MergedMembersRemove {Odstranit}
translate C MergedNoSet {Toto zobrazení není výsledkem vyhledávání, takže nemá žádnou databázi k úpravě.}
translate C MergedChainGone {Vyhledávání, která vytvořila tato zobrazení, již nejsou dostupná, takže databázi nelze přivést ke stejnému výsledku.}
translate C MergedReplay {Použití vyhledávání na %s}
translate C MergedStaleDatabase {Databáze v tomto seznamu byla uzavřena. Pro obnovení seznamu znovu nalezen.}
translate C MergedFlagFailed {%s z %s her nelze změnit: %s}
translate C SearchSetName {Zobrazit %s · %s}
translate C DBPresetReplace {Předvolba s tímto názvem existuje – Uložit ji nahradí.}
translate C DBPresetHint {Předvyplněno z vybraných databází; upravte název a uložte druhou předvolbu do stejných databází.}
translate C DBPresetDelete {Smazat předvolbu „%s“?}
translate C SearchResultGone {Partie, ze které tento výsledek pochází, už v této databázi není.}
translate C FilterAnd {A (Omezit filtr)}
translate C FilterOr {NEBO (Pidat k filtru)}
translate C FilterIgnore {IGNOROVAT (Ignoruj filtr)}
translate C FilterInvert {Invertovat}
translate C SearchType {Typ hledn:}
translate C SearchBoardExact {Pesn pozice (vechny figury na stejnch polch)}
translate C SearchBoardPawns {Pci (tent materil, vichni pci na stejnch polch)}
translate C SearchBoardFiles {Sloupce (tent materil, vichni pci na stejnch sloupcch)}
translate C SearchBoardAny {Jakkoliv (tent materil, pci a figury kdekoliv)}
translate C SearchInRefDatabase { Hledat v databzi }
translate C LookInVars {Dvat se do variant}

# Moves search:
translate C MovesSearchHint {SAN se pohybuje v pořadí, např. e4 e5 Nf3. "?" odpovídá každému jednotlivému tahu.}
translate C LastMoveIsMate {Poslední tah je kamaráde}

# Material search:
translate C MaterialSearch {Hledat materil}
translate C Material {Materil}
translate C Patterns {Vzory}
translate C Zero {Nic}
translate C Any {Cokoliv}
translate C CurrentBoard {Aktuln pozice}
translate C CommonEndings {Typick koncovky}
translate C CommonPatterns {Typick vzory}
translate C MaterialDiff {Rozdl v materilu}
translate C squares {pole}
translate C SameColor {Stejnobarevn}
translate C OppColor {Nestejnobarevn}
translate C Either {Oboj}
translate C MoveNumberRange {Rozsah tah}
translate C MatchForAtLeast {Shoda pro minimln}
translate C HalfMoves {pltah}

# Common endings in material search:
translate C EndingPawns {Pcov koncovky}
translate C EndingRookVsPawns {V proti pcm}
translate C EndingRookPawnVsRook {V a 1 pec proti vi}
translate C EndingRookPawnsVsRook {V a pci proti vi}
translate C EndingRooks {Vov koncovky}
translate C EndingRooksPassedA {Vov koncovky s volnm a-pcem}
translate C EndingRooksDouble {tyvov koncovky}
translate C EndingBishops {Stelcov koncovky}
translate C EndingBishopVsKnight {Koncovky stelce proti jezdci}
translate C EndingKnights {Jezdcov koncovky}
translate C EndingQueens {Dmsk koncovky}
translate C EndingQueenPawnVsQueen {Dma a 1 pec proti dm}
translate C BishopPairVsKnightPair {Dvojice stelc proti dvojici jezdc ve stedn he}

# Common patterns in material search:
translate C PatternWhiteIQP {Bl dmsk izolovan pec}
translate C PatternWhiteIQPBreakE6 {Bl dmsk izolovan pec: prlom d4-d5 proti e6}
translate C PatternWhiteIQPBreakC6 {Bl dmsk izolovan pec: prlom d4-d5 proti c6}
translate C PatternBlackIQP {ern dmsk izolovan pec}
translate C PatternWhiteBlackIQP {Bl dmsk izolovan pec proti ernmu dmskmu izolovanmu pci}
translate C PatternCoupleC3D4 {Pr blch izolovanch pc c3+d4}
translate C PatternHangingC5D5 {ern visc pci na c5 a d5}
translate C PatternMaroczy {Maroczyho centrum (s pci na c4 a e4)}
translate C PatternRookSacC3 {Ob ve na c3}
translate C PatternKc1Kg8 {O-O-O proti O-O (Kc1 proti Kg8)}
translate C PatternKg1Kc8 {O-O proti O-O-O (Kg1 proti Kc8)}
translate C PatternLightFian {Fianchetta na blch polch (stelec g2 proti stelci b7)}
translate C PatternDarkFian {Fianchetta na ernch polch (stelec b2 proti stelci g7)}
translate C PatternFourFian {tyi fianchetta (stelci na b2,g2,b7,g7)}

# Game saving:
translate C SaveExtraTagsHint {Extra značky: (příklad formátu: anotátor "Anand, V")}
translate C Today {Dnes}
translate C ClassifyGame {Klasifikovat partii}

# Setup position:
translate C EmptyBoard {Vyprzdnit achovnici}
translate C InitialBoard {Vchoz pozice}
translate C Chess960Position: {Pozice v šachu 960 (0-959):}
translate C SideToMove {Na tahu je}
translate C MoveNumber {slo tahu}
translate C Castling {Roda}
translate C EnPassantFile {En Passant sloupec}
translate C ClearFen {Vyistit FEN}
translate C PasteFen {Vloit FEN}

translate C SaveAndContinue {Uloit a pokraovat}
translate C DiscardChangesAndContinue {Zruit zmny\na pokraovat}
translate C GoBack {Jt zpt}

# Replace move dialog:
translate C ReplaceMove {Nahradit tah}
translate C AddNewVar {Pidat novou variantu}
translate C NewMainLine {Nov hlavn varianta}
translate C ReplaceMoveMessage {Zde ji existuje tah.

Mete ho nahradit, a zruit tak i vechny nsledujc tahy, nebo mete v tah pidat jako novou variantu.

(Zobrazen tto zprvy mete v budoucnu potlait pepnutm volby "Ptt se ped nahrazenm tah" v menu Volby:Tahy.)}

# Make database read-only dialog:
translate C ReadOnlyDialog {Pokud databzi nastavte jako jen ke ten, nebudou povoleny dn zmny.
dn partie nebude mono uloit ani pepsat a dn mazac pznak nebude mono zmnit.
Vechny vsledky operace azen i ECO klasifikace budou pouze doasn.

Databzi mete uinit opt zapisovatelnou pomoc jejho zaven a optovnho oteven.

Pejete si skuten nastavit tuto databzi jako jen ke ten?}

# Clear game dialog:
translate C ClearGameDialog {Tato partie byla zmnna.

Skuten chcete pokraovat a zruit zmny, kter jste v n uinili?
}

# Exit dialog:
translate C ExitDialog {Opravdu si pejete ukonit Scid?}
translate C ExitUnsaved {Nsledujc databze obsahuj partie s neuloenmi zmnami. Pokud nyn skonte, budou tyto zmny ztraceny.}

# Import window:
translate C PasteCurrentGame {Vloit aktuln partii}
translate C ImportHelp1 {Zapsat nebo vloit partii ve formtu PGN do rmce nahoe.}
translate C ImportHelp2 {Jakkoli chyby pi importu partie budou zobrazeny zde.}
translate C OverwriteExistingMoves {Pepsat stvajc tahy?}

# ECO Browser:
translate C ECOAllSections {vechny ECO sekce}
translate C ECOSection {ECO sekce}
translate C ECOSummary {Souhrn pro}
translate C ECOFrequency {Frekvence subkd pro}

# Opening Report:
translate C OprepReportFor {Zprva pro}
translate C OprepTitle {Profil zahjen}
translate C OprepReport {Profil}
translate C OprepGenerated {Generovn}
translate C OprepStatsHist {Statistika a historie}
translate C OprepStats {Statistika}
translate C OprepStatAll {Vechny partie profilu}
translate C OprepStatBoth {Oba ratingovan}
translate C OprepStatSince {Od}
translate C OprepOldest {Nejstar partie}
translate C OprepNewest {Nejnovj partie}
translate C OprepPopular {Stvajc popularita}
translate C OprepFreqAll {Frekvence za vechny roky: }
translate C OprepFreq1   {Bhem poslednho roku:     }
translate C OprepFreq5   {Bhem poslednch 5 let:    }
translate C OprepFreq10  {Bhem poslednch 10 let:   }
translate C OprepEvery {jednou z %u parti}
translate C OprepUp {vce o %u%s v porovnn se vemi roky}
translate C OprepDown {mn o %u%s v porovnn se vemi roky}
translate C OprepSame {dn zmna pi porovnn se vemi roky}
translate C OprepMostFrequent {Nejastj hri}
translate C OprepMostFrequentOpponents {Nejastj soupei}
translate C OprepRatingsPerf {Ratingy a performance}
translate C OprepAvgPerf {Prmrn ratingy a performance}
translate C OprepWRating {Rating bl}
translate C OprepBRating {Rating ern}
translate C OprepWPerf {Performance bl}
translate C OprepBPerf {Performance ern}
translate C OprepHighRating {Partie s nejvym prmrnm ratingem}
translate C OprepTrends {Vsledkov trend}
translate C OprepResults {Dlka parti a frekvence}
translate C OprepLength {Dlka parti}
translate C OprepFrequency {Frekvence}
translate C OprepWWins {Vhry bl: }
translate C OprepBWins {Vhry ern: }
translate C OprepDraws {Remzy:      }
translate C OprepWholeDB {cel databze}
translate C OprepShortest {Nejkrat vhry}
translate C OprepMovesThemes {Tahy a tmata}
translate C OprepMoveOrders {Posloupnosti tah vedouc k profilovan pozici}
translate C OprepMoveOrdersOne \
  {Nalezena pouze jedna posloupnost tah vedoucch k tto pozici:}
translate C OprepMoveOrdersAll \
  {Nalezeno %u posloupnost tah vedoucch k tto pozici:}
translate C OprepMoveOrdersMany \
  {Nalezeno %u posloupnost tah vedoucch k tto pozici. Prvnch %u jsou:}
translate C OprepMovesFrom {Tahy z profilovan pozice}
translate C OprepMostFrequentEcoCodes {Nejastj ECO kdy}
translate C OprepThemes {Pozin tmata}
translate C OprepThemeDescription {Frekvence tmat v prvnch %u tazch kad partie}
translate C OprepThemeSameCastling {Rody na stejnou stranu}
translate C OprepThemeOppCastling {Rody na rzn strany}
translate C OprepThemeNoCastling {Ob strany bez rody}
translate C OprepThemeKPawnStorm {Pcov tok na krlovskm kdle}
translate C OprepThemeQueenswap {Vymnn dmy}
translate C OprepThemeWIQP {Bl izolovan dmsk pec}
translate C OprepThemeBIQP {ern izolovan dmsk pec}
translate C OprepThemeWP567 {Bl pec na 5., 6. nebo 7. ad}
translate C OprepThemeBP234 {ern pec na 2., 3. nebo 4. ad}
translate C OprepThemeOpenCDE {Oteven sloupec C, D nebo E}
translate C OprepTheme1BishopPair {Jedna strana m dvojici stelc}
translate C OprepEndgames {Koncovky}
translate C OprepReportGames {Profilovan partie}
translate C OprepAllGames {Vechny partie}
translate C OprepEndClass {Materilu na konci kad partie}
translate C OprepTheoryTable {Tabulka teorie}
translate C OprepTableComment {Generovno z %u parti s nejvym prmrnm ratingem.}
translate C OprepExtraMoves {Extra poznmkov tahy v tabulce teorie}
translate C OprepMaxGames {Maximum tah v tabulce teorie}
translate C OprepMergeMoves {Pesunout limit pro slouen hry}
translate C OprepMergeUnique {Sluujte pouze jedinen hry}
translate C OprepViewHTML {Zobrazit HTML}

# Player Report:
translate C PReportTitle {Profil hre}
translate C PReportColorWhite {blmi figurami}
translate C PReportColorBlack {ernmi figurami}
translate C PReportMoves {po %s}
translate C PReportOpenings {Zahjen}
translate C PReportClipbase {Vyprzdnit schrnku a zkoprovat do n odpovdajc partie}

# Piece Tracker window:
translate C TrackerSelectSingle {Levm tlatkem myi se tato figura vybere.}
translate C TrackerSelectPair {Levm tlatkem se tato figura vybere; pravm se vyberou ob stejn figury.}
translate C TrackerSelectPawn {Levm tlatkem se vybere tento pec; pravm se vybere vech 8 pc.}
translate C TrackerStat {Statistika}
translate C TrackerGames {% parti s tahem na pole}
translate C TrackerTime {% asu na kadm poli}
translate C TrackerMoves {Tahy}
translate C TrackerMovesStart {Vlote slo tahu, kterm m stopovn zat.}
translate C TrackerMovesStop {Vlote slo tahu, kterm m stopovn skonit.}

# Game selection dialogs:
translate C SelectAllGames {Vechny partie v databzi}
translate C SelectFilterGames {Jen filtrovan partie}
translate C SelectTournamentGames {Jen partie z aktulnho turnaje}
translate C SelectOlderGames {Jen star partie}

# Delete Twins window:
translate C TwinsNote {Aby byly dv partie vyhodnoceny jako zdvojen, mus bt hrny tmi dvma hri a dle mus splovat kritria, kter nastavte ne. Pokud jsou nalezeny zdvojen partie, pak je krat z nich vymazna. Rada: je vhodn provst ped vymaznm zdvojench parti kontrolu pravopisu, nebo to zdokonal detekci zdvojench parti.}
translate C TwinsCriteria {Kritria: Zdvojen partie mus mt...}
translate C TwinsWhich {Jak partie prozkoumat}
translate C TwinsColors {Tyt barvy u hr?}
translate C TwinsEvent {Tent turnaj?}
translate C TwinsSite {Tot msto?}
translate C TwinsRound {Tot kolo?}
translate C TwinsYear {Tent rok?}
translate C TwinsMonth {Tent msc?}
translate C TwinsDay {Tent den?}
translate C TwinsResult {Tent vsledek?}
translate C TwinsECO {Tent ECO kd?}
translate C TwinsMoves {Tyt tahy?}
translate C TwinsPlayers {Porovnn jmen:}
translate C TwinsPlayersExact {Pesn shoda}
translate C TwinsPlayersPrefix {Jen prvn 4 znaky}
translate C TwinsWhen {Pokud se budou mazat zdvojen partie}
translate C TwinsSkipShort {Ignorovat vechny partie krat ne 5 tah?}
translate C TwinsUndelete {Obnovit nejprve vechny partie?}
translate C TwinsSetFilter {Nastavit filtr na vechny vymazan zdvojen partie?}
translate C TwinsComments {Vdy zachovat partie s komenti?}
translate C TwinsVars {Vdy zachovat partie s variantami?}
translate C TwinsDeleteWhich {Kterou partii vymazat:}
translate C TwinsDeleteShorter {Krat partii}
translate C TwinsDeleteOlder {Partii s nim slem}
translate C TwinsDeleteNewer {Partii s vym slem}
translate C TwinsDelete {Vymazat partie}

# Name editor window:
translate C NameEditType {Typ jmna pro editaci}
translate C NameEditSelect {Partie k editaci}
translate C NameEditReplace {Nahradit}
translate C NameEditWith {}
translate C NameEditMatches {Shoduje se: Stiskni Ctrl+1 a Ctrl+9 pro vbr}
translate C NameEditWildcard {Zástupný znak pro jména: * = libovolné znaky (1* = začíná 1, *Whelan = končí Whelan)}

# Check games window:
translate C CheckGames {Zkontrolujte hry}
translate C CheckGamesWhich {Zkontrolujte hry}
translate C CheckAll {Vechny hry}
translate C CheckSelectFilterGames {Pouze hry ve filtru}

# Classify window:
translate C Classify {Klasifikace}
translate C ClassifyWhich {ECO klasifikace kterch parti}
translate C ClassifyAll {Vechny partie (pepsat star ECO kdy)}
translate C ClassifyYear {Vechny partie hran za posledn rok}
translate C ClassifyMonth {Vechny partie hran za posledn msc}
translate C ClassifyNew {Jen partie, kter jsou zatm bez ECO kdu}
translate C ClassifyCodes {Pout tyto ECO kdy}
translate C ClassifyBasic {Jen zkladn kdy ("B12", ...)}
translate C ClassifyExtended {Rozen Scidu  ("B12j", ...)}
translate C ClassifyResult {ECO klasifikace dokonena: $result game(y) aktualizovny.}

# Compaction:
translate C NameFile {Jmenn soubor}
translate C GameFile {Partiov soubor}
translate C Names {Jmna}
translate C Unused {Nepouito}
translate C SizeKb {Velikost (kb)}
translate C CurrentState {Aktuln stav}
translate C AfterCompaction {Po zhutn}
translate C CompactNames {Zhustit jmenn soubor}
translate C CompactGames {Zhustit partiov soubor}
translate C NoUnusedNames "Nejsou dn nevyuit jmna, take jmenn soubor je ji pln zhutn."
translate C NoUnusedGames "Partiov soubor je ji pln zhutn."
translate C GameFileCompacted {Partiov soubor pro databzi byl zhutn.}

# Sorting:
translate C SortCriteria {Kritria}
translate C AddCriteria {Pidat kritria}
translate C CommonSorts {Bn azen}
translate C Sort {Setdit}

# Exporting:
translate C AddToExistingFile {Pidat partie do existujcho souboru?}
translate C ExportComments {Exportovat komente?}
translate C ExportVariations {Exportovat varianty?}
translate C IndentComments {Odsazovat komente?}
translate C IndentVariations {Odsazovat varianty?}
translate C ExportColumnStyle {Sloupcov styl (jeden tah na dek)?}
translate C ExportSymbolStyle {Styl pro symbolick anotace:}
translate C ExportStripMarks {Odstranit kdov znaky pol/ipek z koment?}
translate C OptionsExportEol {Konce řádků:}
translate C OptionsExportEolNative {Rodák}
translate C OptionsPGNExport {Export PGN}
translate C OptionsTagOrderIntro {Pořadí zbývajících značek PGN při psaní hry. Seven Tag Roster je vždy napsán jako první podle standardu PGN.}
translate C OptionsTagOrderStr {Seznam sedmi značek (pevný): Událost, Místo, Datum, Kolo, Bílá, Černá, Výsledek}
translate C OptionsTagOrderWhite {Bílé hodnocení}
translate C OptionsTagOrderBlack {Černé hodnocení}
translate C OptionsTagOrderOthers {Další značky}
translate C OptionsTagOrderSort {Seřadit ostatní štítky podle abecedy (jinak původní pořadí)}
translate C Up {Nahoru}
translate C Down {Dolů}

# Goto game/move dialogs:
translate C LoadGameNumber {Vlote slo partie:}
translate C GotoMoveNumber {Pejt na tah slo:}

# Copy games dialog:
translate C CopyAllGames {Zkoprujte vechny hry do}
translate C CopyGames {Koprovat partie}
translate C CopyConfirm {
 Skuten chcete koprovat
 [::utils::thousands $nGamesToCopy] filtrovanch parti
 z databze "$fromName"
 do databze "$targetName"?
}
translate C CopyErr {Nelze zkoprovat partie}
translate C CopyErrSource {zdrojov databze}
translate C CopyErrTarget {clov databze}
translate C CopyErrNoGames {nem dn partie ve filtru}
translate C CopyErrReadOnly {je pouze ke ten}
translate C CopyErrNotOpen {nen otevena}

# Colors:
translate C LightSquares {Bl pole}
translate C DarkSquares {ern pole}
translate C PickColorFromScreen {Vyberte barvu z obrazovky}
translate C SaveCurrentColors {Uložit aktuální barvy}
translate C SaveCurrentColorsHint {Přidejte aktuální barvy desky do seznamu předvoleb}
translate C RemoveSavedColor {Odeberte toto uložené přednastavení barev}
translate C ColorPresetExists {Tyto barvy jsou již uloženy jako přednastavené %d}
translate C SelectedSquares {Vybran pole}
translate C SuggestedSquares {Pole navrhovanch tah}
translate C WhitePieces {Bl figury}
translate C BlackPieces {ern figury}
translate C WhiteBorder {Obrys blch figur}
translate C BlackBorder {Obrys ernch figur}

# Novelty window:
translate C FindNovelty {Hledat novinku}
translate C Novelty {Novinka}
translate C NoveltyInterrupt {Hledn novinky perueno}
translate C NoveltyNone {V tto partii nebyla nalezena dn novinka}
translate C NoveltyHelp {
Scid bude hledat prvn tah aktuln partie, kter doshne pozice, kter se nevyskytla ve vybran databzi ani v knihovn zahjen ECO.
}

# Sounds configuration:
translate C SoundsFolder {Adres se zvukovmi soubory}
translate C SoundsFolderHelp {Adres by ml obsahovat soubory King.wav, a.wav, 1.wav, atd.}
translate C SoundsTheme {Zvukové téma}
translate C SoundsThemeDefault {Výchozí (Scid)}
translate C SoundsThemeHelp {Zvuky pohybu/událostí vycházejí z vybraného tématu. Chcete-li přidat vlastní motiv, zkopírujte složku vlastních zvuků do adresáře témat.}
translate C SoundsAnnounceOptions {Volby oznamovn tahu}
translate C SoundsAnnounceNew {Oznamovat tahy pi jejich proveden}
translate C SoundsMoveSoundOnly {Pouze zvuk pesunout (vypnout oznmen)}
translate C SoundsAnnounceForward {Oznamovat tahy pi posunu o tah vped}
translate C SoundsAnnounceBack {Oznamovat pi vzet tahu zpt nebo posunu o tah zpt}
translate C SoundsAnnotationCues {Zvukové podněty pro anotace (!!, !, !?, ?!, ?, ??) a komentáře při pohybu vpřed}
translate C SoundsSoundDisabled {Scid nemohl najt zvukov balek Snack pi sputn;\nZvuk je vypnut.}

# Upgrading databases:
translate C Upgrading {Upgrade}
translate C ConfirmOpenNew {
Toto je star formt (Scid 3) databze, jen nen mono otevt ve Scidu 4. Verze s novm formtem (Scid 4) pitom ji byla vytvoena.

Chcete otevt verzi s novm formtem datbze?
}
translate C ConfirmUpgrade {
Toto je star formt (Scid 3) databze. K oteven ve Scidu 4 je nutno databzi nejprve zkonvertovat do novho formtu.

Upgrade vytvo novou verzi databze.

Tento kon me zabrat trochu asu, ale je teba jej provst pouze jednou. Mete ho peruit, pokud bude trvat pli dlouho.

Chcete tuto databzi upgradovat nyn?
}

# Recent files options:
translate C RecentFilesMenu {Poet nedvnch soubor v menu Soubor}
translate C RecentFilesExtra {Poet nedvnch soubor v extra podmenu}

# My Player Names options:
translate C MyPlayerNamesDescription {Oteve seznam se jmny preferovanch hr, kad jmno na jeden dek. Zstupn znaky (tj. "?" pro jakkoliv jeden znak, "*" pro jakoukoliv sekvenci znak) jsou povoleny.
Vdy, kdy se nathne partie hre uvedenho v seznamu, achovnice v hlavnm okn se oto, jestlie je to nutn k zobrazen partie z perspektivy tohoto hre.
}

# Computer Tournament:
translate C configComp {Konfigurace turnaje}
translate C Tournament {Turnaj}
translate C Available {K dispozici}
translate C Selected {Vybraný}
translate C RoundRobin {Round Robin}
translate C Gauntlet {Rukavice}
translate C CompGameNext {Další hra:}
translate C TimeperGame {Čas na\hru}
translate C TimeperMove {Čas za\tah}
translate C compStoreTime {Čas uložení:}
translate C Clock {Hodiny}
translate C compConcurrent {Souběžné hry:}
translate C compShowBoards {Zobrazit nástěnky}
translate C compCarousel {Karuselový systém}
translate C compSaveEval {Uložit hodnocení}
translate C compCanceledGames {Zrušené nebo vypršel časový limit:}
translate C Replay {Přehrát znovu}
translate C compStart {Start}
translate C compSave {Uložte po každé hře}
translate C compStop {Zastavte se po skončení akce. hra}
translate C compRunning {Turnaj probíhá}
translate C Restart {Restartujte}
translate C compFinished {Turnaj ukončen}
translate C compStopped {Turnaj zastaven}
translate C compForceDraw {Vynutit remízu}
translate C compForceResign {Vynutit si rezignaci}
translate C compAfterMove {Po přesunu:}
translate C compNumMoves {Počet pohybů:}
translate C compScoreLess {Skóre <:}
translate C compScoreGreater {Skóre >:}
translate C compRepeatReverse {Opakujte obráceně}

#Coach
translate C showblunderexists {ukzat ptomnost hrub chyby}
translate C showblundervalue {ukzat hodnotu hrub chyby}
translate C showscore {ukzat skre}
translate C coachgame {kouovac partie}
translate C white {bl}
translate C black {ern}
translate C both {oba}
translate C configurePlayEngine {Play versus Engine}
translate C UseChessClock {Použijte šachové hodiny}
translate C Play {Hrt}
translate C Noblunder {dn hrub chyba}
translate C blunder {hrub chyba}
translate C Noinfo {-- dn informace --}
translate C moveblunderthreshold {chyba je hrub, jestlie ztrta je vt ne}
translate C limitanalysis {omezit as analzy hernho programu}
translate C seconds {sekund}
translate C Abort {Peruit}
translate C Resume {Pokraovat}
translate C OutOfOpening {Mimo oteven}
translate C NotFollowedLine {Nensledoval jste variantu}
translate C DoYouWantContinue {Chcete pokraovat?}
translate C CoachIsWatching {Kou sleduje}
translate C Ponder {Neustl pemlen}
translate C LimitELO {Omezit slu ELO}
translate C DubiousMovePlayedTakeBack {Byl zahrn pochybn tah, chcete ho vrtit?}
translate C WeakMovePlayedTakeBack {Byl zahrn slab tah, chcete ho vrtit?}
translate C BadMovePlayedTakeBack {Byl zahrn patn tah, chcete ho vrtit?}
translate C Iresign {Vzdvm}
translate C ResultSaved {Výsledek uložen}
translate C yourmoveisnotgood {v tah nen dobr}
translate C EndOfVar {Konec varianty}
translate C Openingtrainer {Trenr zahjen}
translate C DisplayCM {Zobrazit mon vhodn tahy}
translate C DisplayCMValue {Zobrazit hodnut monch vhodnch tah}
translate C DisplayOpeningStats {Ukzat statistiku}
translate C ShowReport {Ukzat report}
translate C NumberOfGoodMovesPlayed {dobrch odehranch tah}
translate C NumberOfDubiousMovesPlayed {pochybnch odehranch tah}
translate C NumberOfMovesPlayedNotInRepertoire {odehranch tah, kter nejsou v repertoru}
translate C NumberOfTimesPositionEncountered {vskyt pozice}
translate C PlayerBestMove  {Dovolit pouze nejlep tahy}
translate C OpponentBestMove {Soupe hraje nejlep tahy}
translate C OnlyFlaggedLines {Pouze oznaen varianty}
translate C resetStats {Smazat statistiku}
translate C Repertoiretrainingconfiguration {Konfigurace trninku repertoru}
translate C Loadingrepertoire {Natahuji repertor}
translate C Movesloaded {Tahy nataeny}
translate C Repertoirenotfound {Repertor nenalezen}
translate C Openfirstrepertoirewithtype {Otevt prvn databzi repertoru s ikonou/typem nastavenou pro sprvnou stranu}
translate C Movenotinrepertoire {Tah nen v repertoru}
translate C PositionsInRepertoire {Pozice v repertoru}
translate C PositionsNotPlayed {Nehran pozice}
translate C PositionsPlayed {Hran pozice}
translate C Success {spch}
translate C DubiousMoves {Pochybn tahy}
translate C OutOfRepertoire {Mimo repertor}
translate C ConfigureTactics {Konfigurovat taktiku}
translate C ResetScores {Smazat skre}
translate C LoadingBase {Natahuji databzi}
translate C Tactics {Taktika}
translate C ShowSolution {Ukzat een}
translate C NextExercise {Dal cvien}
translate C PrevExercise {pedchoz cvien}
translate C StopTraining {Ukonit trnink}
translate C Next {Dal}
translate C ResettingScore {Mau skre}
translate C LoadingGame {Natahuji partii}
translate C MateFound {Mat nalezen}
translate C BestSolutionNotFound {Nejlep een nenalezeno!}
translate C MateNotFound {Mat nenalezen}
translate C ShorterMateExists {Existuje rychlej mat}
translate C ScorePlayed {Odehran skre}
translate C Expected {oekvan}
translate C ChooseTrainingBase {Vybrat trninkovou databzi}
translate C Thinking {Pemlm}
translate C AnalyzeDone {Analza hotova}
translate C WinWonGame {Vyhrt vyhranou partii}
translate C TacticsEngineStartFail {Nepodařilo se spustit taktický motor: %s}
translate C TacticsEngineGone {Taktický motor se zastavil: %s}
translate C TacticsNoAssessment {Engine nevrátil žádné hodnocení pro tuto pozici}
translate C Lines {Varianty}
translate C ConfigureUCIengine {Konfigurovat nstroj UCI}
translate C SpecificOpening {Vybran zahjen}
translate C StartNewGame {Zat novou hru}
translate C Opening {Zahjen}
translate C StartFromCurrentPosition {Zat z aktuln pozice}
translate C ShowDigitalClock {Show digital clock}
translate C ClockFromGame {Start from the time recorded in the game}
translate C ClocksContinued {Clocks continued from the game}
translate C ClocksRestarted {Clocks restarted}
translate C FixedDepth {Pevn hloubka}
translate C Nodes {Uzly} 
translate C Depth {Hloubka}
translate C Time {as} 
translate C SecondsPerMove {Sekund na tah}
translate C Engine {Hern program}
translate C TimeMode {Reim asu}
translate C TimeBonus {as + bonus}
translate C TimeMin {min}
translate C TimeSec {s}
translate C AllExercisesDone {Vechna cvien hotova}
translate C FindOpeningErrors {Najt chyby v zahjen}
translate C MarkTacticalExercises {Oznait taktick cvien}
translate C UseBook {Pouvat knihovnu zahjen}
translate C MultiPV {Nkolik variant}
translate C Hash {Hashovac pam}
translate C OwnBook {Pout knihovnu zahjen hernho programu}
translate C BookFile {Knihovna zahjen}
translate C AddScoreToShortAnnotations {Pidat skre ke krtkm anotacm}
translate C AddScoreToAllMoves {Přidejte skóre ke všem tahům}
translate C Export {Export}
translate C BookPartiallyLoaded {Knihovna zahjen sten nataena}
# Opening names used in tacgame.tcl
translate C Reti {Rtiho}
translate C English {Anglick}
translate C d4Nf6Miscellaneous {1.d4 Nf6 rzn}
translate C Trompowsky {Opoenskho hra}
translate C Budapest {Budapesk gambit}
translate C OldIndian {Staroindick}
translate C BenkoGambit {Volsk gambit}
translate C ModernBenoni {Modern Benoni}
translate C DutchDefence {Holandsk}
translate C Scandinavian {Skandinvsk}
translate C AlekhineDefence {Aljechinova}
translate C Pirc {Pircova}
translate C CaroKann {Caro-Kann}
translate C CaroKannAdvance {Caro-Kann, zaven systm}
translate C Sicilian {Sicilsk}
translate C SicilianAlapin {Sicilsk, Alapinova varianta}
translate C SicilianClosed {Zaven sicilsk}
translate C SicilianRauzer {Sicilsk, Rauzerv tok}
translate C SicilianDragon {Sicilsk, dra varianta}
translate C SicilianScheveningen {Sicilsk, scheveningsk varianta}
translate C SicilianNajdorf {Sicilsk, Najdorfova varianta}
translate C OpenGame {Oteven hra}
translate C Vienna {Vdesk}
translate C KingsGambit {Krlovsk gambit}
translate C RussianGame {Rusk}
translate C ItalianTwoKnights {Italsk/Hra dvou jezdc v obran}
translate C Spanish {panlsk}
translate C SpanishExchange {Vmnn panlsk}
translate C SpanishOpen {Oteven panlsk}
translate C SpanishClosed {Zaven panlsk}
translate C FrenchDefence {Francouzsk}
translate C FrenchAdvance {Francouzsk, Steinitzv systm}
translate C FrenchTarrasch {Francouzsk, Tarraschv systm}
translate C FrenchWinawer {Francouzsk, Nimcoviv systm}
translate C FrenchExchange {Francouzsk, vmnn varianta}
translate C QueensPawn {Dmskm pcem}
translate C Slav {Slovansk}
translate C QGA {Pijat dmsk gambit}
translate C QGD {Odmtnut dmsk gambit}
translate C QGDExchange {Vmnn dmsk gambit}
translate C SemiSlav {Poloslovansk}
translate C QGDwithBg5 {Dmsk gambit se Sg5}
translate C QGDOrthodox {Ortodoxn dmsk gambit}
translate C Grunfeld {Grnfeldova indick}
translate C GrunfeldExchange {Grnfeldova burza}
translate C GrunfeldRussian {Grnfeld Rus}
translate C Catalan {Katalnsk}
translate C CatalanOpen {Catalan Open}
translate C CatalanClosed {Katalntina zaveno}
translate C QueensIndian {Dmsk indick}
translate C NimzoIndian {Nimcoviova indick}
translate C NimzoIndianClassical {Nimcoviova indick, klasick systm}
translate C NimzoIndianRubinstein {Nimcoviova indick, Rubinsteinv systm}
translate C KingsIndian {Krlovsk indick}
translate C KingsIndianSamisch {Krlovsk indick, Smischv tok}
translate C KingsIndianMainLine {Krlovsk indick, hlavn varianta}

# FICS
translate C ConfigureFics {Konfigurovat FICS}
translate C FICSGuest {Pihlsit jako host}
translate C FICSServerPort {Port serveru}
translate C FICSServerAddress {IP adresa}
translate C FICSRefresh {Obnovit}
translate C FICSTimesealPort {Port timesealu}
translate C FICSSilence {Ticho}
translate C FICSOffers {Nabdky}
translate C FICSConsole {Konzola}
translate C FICSGames {Hry}
translate C FICSUnobserve {Ukonit sledovn partie}
translate C FICSProfile {Zobrazit vai historii a profil}
translate C FICSRelayedGames {tafetov hry}
translate C FICSFindOpponent {Najt soupee}
translate C FICSTakeback {Vrtit tah}
translate C FICSTakeback2 {Vrtit tah 2}
translate C FICSInitTime {Poten as (min)}
translate C FICSIncrement {Inkrement (s)}
translate C FICSRatedGame {Partie zapotan do ratingu}
translate C FICSAutoColour {automatick}
translate C FICSManualConfirm {potvrdit run}
translate C FICSFilterFormula {Filtrovat formul}
translate C FICSIssueSeek {Hledn problmu}
translate C FICSChallenge {Vzva}
translate C FICSAccept {pijmout}
translate C FICSDecline {pokles}
translate C FICSColour {Barva}
translate C FICSSend {poslat}
translate C FICSConnect {Pipojit}
translate C FICSdefaultuservars {Pout vchoz promnn}
translate C FICSObserveconfirm {Chcete sledovat partii}
translate C FICSpremove {Povolit pedbn pesunut}
translate C FICSObserve {Pozorovat}
translate C FICSRatedGames {Ohodnocen hry}
translate C FICSUnratedGames {Nehodnocen hry}
translate C FICSRated {Ohodnoceno}
translate C FICSUnrated {Nehodnoceno}
translate C FICSRegisteredPlayer {Pouze registrovan hr}
translate C FICSFreePlayer {Pouze bezplatn hr}
translate C FICSNetError {Chyba st\Nelze se pipojit}
translate C OptionsFICS {FICS}
translate C FICSTerminalColor {Barva terminálu}
translate C FICSTextColor {Barva textu}

# Game review

# Correspondence Chess Dialogs:
translate C CCDlgCGeneraloptions {Obecn nastaven}
translate C CCDlgLoginName  {Pihlaovac jmno:}
translate C CCDlgPassword   {Heslo:}
translate C CCDlgShowPassword {Zobrazit heslo}

# Rotate the board (board context menu)
translate C IERotate  {Otoit}

translate C Board {achovnice}
translate C showGameInfo {Ukzat informace o partii}
translate C autoResizeBoard {Automatick zmna velikosti achovnice}
translate C DockTop {Pesunout nahoru}
translate C DockBottom {Pesunout dol}
translate C DockLeft {Pesunout doleva}
translate C DockRight {Pesunout doprava}
translate C Undock {Odpojit}
translate C Dock {Ukotvit}

# Switcher window
translate C AboutDatabase {O tto databzi}
translate C ChangeIcon {Zmnit ikonu...}
translate C NewGameListWindow {Nov okno se seznamem her}
translate C LoadatStartup {Nast pi sputn}

# Gamelist window
translate C ShowHideDB {Zobrazit/skrt databze}
translate C ChangeFilter {Vymte filtr}
translate C ChangeLayout {Nast/Uloit/Zmnit kritria azen a rozloen sloupc}
translate C ShowHideStatistic {Zobrazit/Skrt statistiky}
translate C BoardFilter {Zobrazit pouze hry, kter odpovdaj aktuln pozici na desce}
translate C CopyGameTo {Koprovat hru do}
translate C FindBar {Najt Bar}
translate C FindCurrentGame {Najt aktuln hru}
translate C DeleteGame {Smazat hru}
translate C UndeleteGame {Obnovit hru}
translate C ResetSort {Obnovit azen}
translate C LayoutExists {Rozložení '%s' již existuje.}
translate C ConfirmDeleteLayout {Opravdu chcete smazat rozvržení '%s'?}
translate C NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate C ConfirmStripGames {Odebrat anotace z %d vybraných her?}

translate C ConvertNullMove {Pevst nulov pohyby na komente}
translate C ExportNagComments {Pište symboly Lichess ignorované (lepší tah, horší tah...) jako komentáře}
translate C SetupBoard {Instalan deska}
translate C Rotate {Stdat}
translate C SwitchColors {Pepnout barvy}
translate C FlipBoard {Flip Board}
translate C Board3D {3D deska}
translate C Board3DReset {Resetovat}
translate C Board3DResetTip {Obnovte výchozí zobrazení fotoaparátu}
translate C Board3DZoomIn {Přiblížit}
translate C Board3DZoomOut {Oddálit}
translate C Board3DDragToRotate {Přetažením otočte}
translate C Board3DScrollToZoom {Přejděte k přiblížení}
translate C ImportPGN {Importujte hru PGN}
translate C ImportingFiles {Import soubor PGN do}
translate C ImportingFrom {Import z}
translate C ImportingIn {Importovat hry do}
translate C ChessBaseDatabases {databáze ChessBase}
translate C ExportToChessBase {Export do ChessBase}
translate C ChessBaseExportNote {Vytvoří databázi ChessBase ve formátu 2CBH, která se otevře v ChessBase 17 (2022) a novějších.}
translate C ExportingTo {Export do}
translate C Exported {Exportováno}
translate C ExportLeftOut {Vynechané, ChessBase je nemůže uložit: %d tagy, %d extra NAG, %d čtverce nebo šipky, které nejsou zelené, žluté nebo červené.}
translate C ImportExportFolderTitle {Import nebo export databází}
translate C SourceFolder {Zdrojová složka:}
translate C DestinationFolder {Cílová složka:}
translate C KeepFolderStructure {Udržujte strukturu složek}
translate C KeepFolderStructureHelp {Každá podsložka zdroje dostane stejnou podsložku v cíli.}
translate C AllInOneFolder {Vše v jedné složce}
translate C AllInOneFolderHelp {Každá databáze jde přímo do cílové složky; opakovaná jména získávají _2, _3...}
translate C ConvertFolderNote {Každý soubor .pgn, .2cbh a .cbh, včetně podsložek, se stává novou databází Scid (.si5). Databáze již v cíli zůstanou nedotčeny.}
translate C FolderImport {Import: Soubory PGN a ChessBase se stanou databázemi Scid}
translate C FolderExport {Export: Databáze Scid se stanou databázemi ChessBase (2CBH)}
translate C ExportFolderNote {Každá databáze Scid (.si5), včetně podsložek, se stává novou databází ChessBase (.2cbh). Databáze již v cíli zůstanou nedotčeny.}
translate C Convert {Konvertovat}
translate C ChooseBothFolders {Vyberte existující zdrojovou složku a existující cílovou složku.}
translate C AlreadyExistsSkipped {přeskočeno, již existuje}
translate C CannotRemoveFile {Nelze odstranit částečný soubor databáze:}
translate C ConvertFolderDone {Databáze vytvořeny: %d, přeskočeno: %d, neúspěšné: %d.}
translate C PgnAndChessBase {Soubory PGN a ChessBase}
translate C ImportErrorsWarnings {Chyby/varování:}
translate C NoImportErrorsWarnings {bez chyb a varování.}
translate C UseLastTag {Pouijte ttky z posledn hry}
translate C Random {Nhodn}
translate C BackToMainline {Vrate se na hlavn adu}
translate C LeaveVariant {Ponechat variantu}
translate C Autoplay {Automatick pehrvn}
translate C ShowHideCoords {Zobrazit/skrt Coord.}
translate C ShowHideEvalBar {Zobrazit/skrt panel hodnocen}
translate C ShowHideMaterial {Zobrazit/skrt materil}
translate C SelectMarker {Vyberte Marker}
translate C FullScreen {Cel obrazovka}
translate C FilterStatistic {Filtrovat statistiky}
translate C MakeCorrections {Provete opravy}
translate C Surnames {Pjmen}
translate C Ambiguous {Dvojznan}

#Preferences Dialog
translate C OptionsToolbar "Nstrojov lita"
translate C OptionsBoard "achovnice"
translate C OptionsAnalysis {Analýza}
translate C OptionsSearch {Vyhledávání}
translate C OptionsSearchKeepAbove {Ponechejte okna vyhledávání nad hlavním oknem}
translate C OptionsSearchCloseAfter {Po vyhledávání zavřete vyhledávací okno}
translate C OptionsMisc {Různé}
translate C OptionsQuickFindOwnRow {Umístěte panel Rychlé hledání na vlastní řádek}
translate C OptionsQuickFindOwnRowDesc {Zobrazit vyhledávací lištu Rychlé hledání na samostatném řádku pod lištou nabídky místo vedle nápovědy v horní liště.}
translate C OptionsEvalBarRange {Rozsah hodnoticích sloupců}
translate C OptionsBoardSize "Velikost achovnice"
translate C OptionsBoardPieces "Styl figur"
translate C OptionsInternationalization "Internacionalizace"
translate C OptionsTablebaseDir "Vyberte a 4 zkladn sloky tabulky:"

# Evaluation bar
translate C BestMoveArrow "Nejlep pohybov ipka"
translate C NewLocalEngine "+ nov motor..."

# Batch Annotate
translate C BatchAnnotate {Dávková poznámka}
translate C BatchEngineSelection {Výbìr motoru}
translate C BatchChessEngine {©achový motor:}
translate C BatchNumberOfInstances {Poèet instancí:}
translate C BatchTimePerMove {Èas na tah (s):}
translate C BatchAnnotateBlunders {Anotujte pouze chyby}
translate C BatchBlunderThreshold {Práh chyby:}
translate C BatchVariationLength {Délka variace (tahy):}
translate C BatchOpeningBook {Otevírání knihy}
translate C BatchUseBook {Pou¾ijte knihu}
translate C BatchAnnotateVariations {Varianty komentovat}
translate C BatchShortAnnotations {Krátké anotace}
translate C BatchAddScoreToShort {Pøidejte skóre ke krátkým anotacím}
translate C BatchClearOld {Vyma¾te staré komentáøe a variace}
translate C BatchInitializingEngines {Inicializace motorù...}
translate C BatchAnalyzingGames {Analýza her...}
translate C BatchProgress {Dávkové anotování prùbìhu}
translate C BatchComplete {Dávková anotace dokonèena!}
translate C BatchCancelled {Dávková anotace zru¹ena}
translate C BatchStart {Start}
translate C BatchCancel {Zru¹it}
translate C BatchCompleted {dokonèeno}
translate C BatchGames {hry}
translate C BatchProcessed {zpracováno}
translate C BatchUnscoredPlies {poltahy bez verdiktu: %s}
translate C TablebaseWindow {Okno tabulky}
translate C TBWinMoves {--- Vítězné tahy ---}
translate C TBDrawMoves {--- Kreslící pohyby ---}
translate C TBLossMoves {--- Ztráta tahů ---}
translate C TBUnknownMoves {--- Neznámé pohyby ---}
translate C TBNoMoves {Nebyly nalezeny žádné legální kroky.}
translate C TBTooMany {Příliš mnoho kusů. Stolová podnož Lichess podporuje až 7 kusů.}
translate C TBQuerying {Dotazování Lichess API...}
translate C TBError {Chyba při spouštění curl pro dotaz Lichess.}
translate C TBQueryError {Neplatná odpověď z rozhraní API tabulky.}
translate C TBNotFound {Pozice nebyla nalezena v tabulce nebo chyba API.}
translate C TBCategory {Kategorie pozice:}
translate C TBTrainingHidden {(Tréninkový režim; výsledky jsou skryté)}
translate C TBRefresh {Obnovit}
translate C TBLookupTitle {Tablebase Lookup}
translate C TBResultTitle {Lichess Endgame Tablebase Result}
translate C TBPosition {Pozice:}
translate C TBBestMove {Nejlepší tah: %s}
translate C TBLookupFailed {Selhal dotaz na tabulku: %s}
translate C TBEmptyResponse {Tabulka vrátila prázdnou odpověď.\n\nTo obvykle znamená, že požadavek byl zablokován (proxy, firewall nebo antivirus) nebo se nezdařilo síťové připojení. Zkuste to prosím znovu.}
translate C TBUnexpectedResponse {Neočekávaná odpověď z tabulky:}
translate C TBNoCategory {Nelze přečíst odpověď tabulky (žádné pole kategorie):}
translate C TBWin {Tato pozice je **vítězná** pro %s.}
translate C TBWinDTZ {Pozici lze vyhrát v %s půltahech k dalšímu zajetí nebo tahu pěšcem.}
translate C TBWinMate {Nucený kolega v %s polovičních tahech.}
translate C TBLoss {Tato pozice **prohrává** pro %s (vyhrává pro %s).}
translate C TBLossDTZ {%s může vyhrát za %s půltahy k dalšímu tahu zajetí nebo pěšce.}
translate C TBLossMate {%s má vynuceného partnera v %s polovičních tahech.}
translate C TBDraw {Tato pozice je **remíza** s perfektní hrou.}
translate C TBCursedWin {Tato pozice je **prokletá výhra** pro %s.}
translate C TBCursedWinWhy {Při technické výhře bude pravidlo 50 tahů dosaženo před konverzí, pokud soupeř neudělá chybu.}
translate C TBBlessedLoss {Tato pozice je **požehnaná ztráta** pro %s.}
translate C TBBlessedLossWhy {Zatímco technicky prohrává, může %s vynutit remízu podle pravidla 50 tahů s dokonalou obranou.}
translate C TBMaybeWin {Tato pozice je **pravděpodobná výhra** pro %s (částečná 8členná analýza).}
translate C TBMaybeWinWhy {Tabulková analýza je pro tuto pozici 8 mužů neúplná, ale dostupná data naznačují vítěznou pozici.}
translate C TBMaybeLoss {Tato pozice je **pravděpodobná ztráta** pro %s (částečná 8členná analýza).}
translate C TBMaybeLossWhy {Tabulková analýza je pro tuto 8člennou pozici neúplná, ale dostupná data naznačují ztrátovou pozici.}
translate C TBDistanceToConversion {Vzdálenost k převodu: %s poloviční tah.}
translate C TBOutsideCoverage {Tato pozice je mimo pokrytí stolu.}
translate C TBSyzygyWin {Tato pozice je **vítězná** pro %s, ale pravidlo 50 tahů může umožnit remízu.}
translate C TBSyzygyWinWhy {Vzdálenost základny stolu k dalšímu zajetí nebo tahu pěšcem je zaokrouhlena, takže nemůže říct, zda výhra dorazí včas.}
translate C TBSyzygyLoss {Tato pozice je **prohrává** pro %s, ale pravidlo 50 tahů může umožnit remízu.}
translate C TBSyzygyLossWhy {Vzdálenost základny stolu k dalšímu zajetí nebo tahu pěšcem je zaokrouhlena, takže nelze včas určit, zda %s vyhraje.}

# ICCF (International Correspondence Chess Federation)
menuText C ToolsTrainICCF "Hrajte na ICCF" 0 {Hrajte na ICCF}
translate C ICCFTitle {Hrajte na ICCF}
translate C ICCFLogin {Uživatelské jméno}
translate C ICCFPassword {Heslo}
translate C ICCFConnect {Připojit}
translate C ICCFClose {Zavt}
translate C ICCFUpdateGames {Aktualizovat hry}
translate C ICCFSendMoves {Odeslat pohyby}
translate C ICCFEvaluate {Vyhodnoťte}
translate C ICCFEvaluating {Hodnocení hry %s z %s...}
translate C ICCFEvaluated {Vyhodnoceno: %s tahy přidány, %s přeskočeny, %s neúspěšné}
translate C ICCFEvaluateNoEngine {Není k dispozici žádný motor. Nejprve přiřaďte stroj zkratce F2 v Configure Engines.}
translate C ICCFYourMessage {Vaše zpráva}
translate C ICCFGameID {Hra}
translate C ICCFOpponent {Oponent}
translate C ICCFEvent {Událost}
translate C ICCFLastMove {Poslední pohyb}
translate C ICCFSent {Odesláno}
translate C ICCFYourMove {Váš pohyb}
translate C ICCFOfferDraw {Nabídka Draw}
translate C ICCFResign {Odstoupit}
translate C ICCFWaiting {Čekání}
translate C ICCFYourTurn {Jste na řadě}
translate C ICCFCredentialsNeeded {Zadejte své uživatelské jméno a heslo ICCF.}
translate C ICCFUpdating {Načítání her ze serveru ICCF...}
translate C ICCFGamesUpdated {Hry: %s přidáno, %s tahů aktualizováno, %s aktuální}
translate C ICCFSendingMoves {Odesílání přesunů na server ICCF...}
translate C ICCFMovesSent {Odeslané pohyby: %s úspěšné, %s se nezdařilo}
translate C ICCFNoGamesFound {Nebyly nalezeny žádné hry.}
translate C ICCFFilterError {Chyba filtru.}
translate C ICCFConnectionFailed {Připojení k serveru ICCF se nezdařilo. Zkontrolujte svou síť.}
translate C ICCFAuthFailed {Ověření se nezdařilo. Zkontrolujte své uživatelské jméno a heslo.}
translate C ICCFNeedUpdate {Nejprve prosím stiskněte "Aktualizovat hry" pro načtení aktuálních herních dat ze serveru.}
translate C ICCFNoDatabase {Momentálně není otevřena žádná databáze. Nejprve prosím otevřete databázi.}
translate C ICCFMyTime {Moje hodiny}
translate C ICCFOppTime {Opp hodiny}
translate C ICCFDrawOffered {Nabídka remízy}
# LSS (Lechenicher SchachServer)
menuText C ToolsTrainLSS "Hrajte na LSS" 0 {Hrajte na Lechenicher SchachServer}
translate C LSSTitle {Hrajte na LSS - Lechenicher SchachServer}
translate C LSSConfigure {Nakonfigurujte LSS}
translate C LSSServer {Server LSS}
translate C LSSLogin {Uživatelské jméno}
translate C LSSPassword {Heslo}
translate C LSSConnect {Připojit}
translate C LSSClose {Blízko}
translate C LSSUpdateGames {Aktualizovat hry}
translate C LSSSendMoves {Odeslat pohyby}
translate C LSSEvaluate {Vyhodnoťte}
translate C LSSEvaluating {Hodnocení hry %s z %s...}
translate C LSSEvaluated {Vyhodnoceno: %s tahy přidány, %s přeskočeny, %s neúspěšné}
translate C LSSEvaluateNoEngine {Není k dispozici žádný motor. Nejprve přiřaďte stroj zkratce F2 v Configure Engines.}
translate C LSSGamesList {Seznam her}
translate C LSSOpponentMessage {Zpráva oponenta}
translate C LSSYourMessage {Vaše zpráva}
translate C LSSGameID {Hra}
translate C LSSOpponent {Oponent}
translate C LSSTime {Čas}
translate C LSSWhiteElo {WElo}
translate C LSSBlackElo {BElo}
translate C LSSEvent {Událost}
translate C LSSLastMove {Poslední pohyb}
translate C LSSSent {Odesláno}
translate C LSSYourMove {Your Move}
translate C LSSOfferDraw {Nabídka Draw}
translate C LSSResign {Odstoupit}
translate C LSSWaiting {Čekání}
translate C LSSYourTurn {Jste na řadě}
translate C LSSCredentialsNeeded {Zadejte své uživatelské jméno a heslo LSS.}
translate C LSSUpdating {Načítání her ze serveru LSS...}
translate C LSSGamesUpdated {Hry: %s přidáno, %s tahů aktualizováno, %s aktuální}
translate C LSSSendingMoves {Odesílání přesunů na server LSS...}
translate C LSSMovesSent {Odeslané pohyby: %s úspěšné, %s se nezdařilo}
translate C LSSNoGamesFound {Nebyly nalezeny žádné hry.}
translate C LSSFilterError {Chyba filtru.}
translate C LSSConnectionFailed {Připojení k serveru LSS se nezdařilo. Zkontrolujte svou síť.}
translate C LSSAuthFailed {Ověření se nezdařilo. Zkontrolujte své uživatelské jméno a heslo.}
translate C LSSNeedUpdate {Nejprve prosím stiskněte "Aktualizovat hry", abyste načetli aktuální herní data ze serveru.}
translate C LSSNoDatabase {Momentálně není otevřena žádná databáze. Nejprve prosím otevřete databázi.}
translate C LSSGameNumber {LSS}
translate C LSSMyTime {Můj čas}
translate C LSSOppTime {Opp Time}
translate C LSSDrawOffered {Nabídka remízy}

# RTF Export and Import
translate C RtfExportTitle {Export do souboru RTF}
translate C RtfExportError {Při exportu do formátu RTF došlo k chybě}
translate C RtfImportTitle {Importujte soubor RTF}
translate C RtfImportError {Chyba při importu souboru RTF}
translate C RtfNotScidFile {Tento soubor nebyl exportován scidCommunity s formátováním komentáře nebo je poškozen.}
translate C RtfImportSuccess {Hra byla úspěšně importována do databáze schránky.}
translate C RtfImportSuccessMulti {%d her bylo úspěšně importováno do databáze schránky.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate C ReviewProgressTitle {Zkontrolujte pokrok}
translate C ReviewProgressIdle {Neprobíhá žádná recenze}
translate C ReviewProgressGameOf {hra %s z %s}
translate C ReviewProgressEngineWindow {Okna motoru %s}
translate C ReviewProgressRapid {Rychlá poznámka}
translate C FinishGameGameChanged {během běhu Finish Game se hra změnila; nic nebylo napsáno}
translate C FinishGameAtEnd {Finish Game začíná od konce hlavní řady; jděte nejprve na konec hry}
# CQL search:
translate C CQLQuery {Dotaz CQL}
translate C CQLQueryHint {Dotaz CQL, např. cql() mate nebo cql(:gamenumber 1 10) K. Ctrl+Enter spustí hledání.}
translate C CQLQueryEmpty {Před hledáním zadejte dotaz CQL.}
translate C CQLSearchFailed {Hledání CQL selhalo:}
translate C CQLUnreadableGames {%d partií nešlo načíst}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate C NagLimitReached {This move already carries the maximum number of annotation symbols}

translate C StackTitle {Upravit zásobník}
translate C StackEdit {Upravit zásobník}
translate C StackChain {Řetěz}
translate C StackWholeChain {Aplikováno na celý řetězec}
translate C StackEvaluates {Hodnotí jako}
translate C StackStep {Krok}
translate C StackOperator {Operátor}
translate C StackGroup {Skupina}
translate C StackUngroup {Zrušit seskupení}
translate C StackGroupNeeds {Skupina zalomí kroky, které jsou ve stejném seznamu; tyto jsou v různých závorkách. Nejprve je seskupte.}
translate C StackMatchInverted {Zápas obrácený}
translate C StackNegate {Negovat zásobník}
translate C StackApply {Použít a znovu spustit}
translate C StackInvert {Invertovat}
translate C StackInvertHint {doplnění výše uvedeného výsledku}
translate C StackRemoved {%s hry odstraněny}
translate C StackRemovedOne {1 hra}
translate C StackRemove {Odstranit}
translate C StackNone {Nic není aplikováno na celý řetězec.}
translate C StackNothing {Nic k opětovnému spuštění.}
translate C StackFreeTip {Není co opakovat: kroky před tipem již existují v %s databázích.}
translate C StackRerun {Znovu spustí %s z %s kroků v %s databázích.}
translate C StackReplaying {Opětovné nanesení zásobníku}
translate C StackReplayingBase {Opětovné použití zásobníku na %s}
translate C StackReapplying {Opětovné použití kroku %s z %s: %s}
translate C StackEarlier {… %s dříve}
translate C StackInvertLine {převrátit celý výsledek}
translate C StackRemoveLine {poté odeberte %s hry}
translate C StackRemoveLineOne {poté odeberte 1 hru}
translate C StackHeader {Hledání záhlaví}
translate C StackPosition {Pozice}
translate C StackCQL {CQL}
translate C StackTags {Tagy}
translate C MergedRemoveFromFilter {Vyjměte z filtru}

# Download Manager
translate C DmTabEngines {Motory}
translate C DmTabDatabases {Databáze}
translate C DmTabStudies {Studie}
translate C DmTabLocal {Místní}
translate C DmTabCloud {Mrak}
translate C DmTabOtherLucas {Jiné (Lucas Chess)}
translate C DmTabEndgames {Koncové hry}
translate C DmTabOpenings {Otvory}
translate C DmTabMiddlegames {Střední hry}
translate C DmTabGameCollections {Sbírky her}
translate C DmTabTournaments {Turnajové hry}
translate C DmDetails {Podrobnosti}
translate C DmOpenWebsite {Otevřete web}
translate C DmFilter {Filtr}
translate C DmShowAvailOnly {Zobrazit pouze k dispozici}
translate C DmLoadLocalEngine {Načíst místní vyhledávač...}
translate C DmOpenLocalDb {Otevřít místní soubor...}
translate C DmOpenLocalPgn {Otevřít místní PGN...}
translate C DmCloudHint {Přidejte cloudovou vyhodnocovací službu do svého seznamu motorů a analyzujte pozice přímo v okně motoru (F2 / F3).}
translate C DmCloudEngine {Cloud Engine}
translate C DmColName {Jméno}
translate C DmColVersion {Verze}
translate C DmColReleaseDate {Datum vydání}
translate C DmColOwner {Majitel}
translate C DmColSize {Velikost}
translate C DmColSource {Zdroj}
translate C DmColStatus {Postavení}
translate C DmColLucasElo {Nastavení Lucas ELO}
translate C DmColProvider {Adresa URL poskytovatele}
translate C DmColType {Typ}
translate C DmColGames {Hry}
translate C DmColPlayers {Hráči}
translate C DmColMethod {Metoda}
translate C DmColTitle {Titul}
translate C DmColAuthor {Autor}
translate C DmStatusInstalled {Instalováno}
translate C DmStatusAdded {Přidáno}
translate C DmStatusAvailable {K dispozici}
translate C DmStatusUnavailable {Není k dispozici}
translate C DmInstall {Instalovat}
translate C DmReinstall {Přeinstalujte}
translate C DmRemove {Odstranit}
translate C DmAdd {Přidat}
translate C DmReady {Připraveno.}
translate C DmCancelling {Zastavení...}
translate C DmSelectItemHint {Chcete-li zobrazit podrobnosti a nainstalovat, vyberte položku výše.}
translate C DmBrowseLichess {Procházet Lichess...}
translate C DmBrowseListudy {Procházet seznam...}
translate C DmDirectImport {Importovat podle URL / ID nebo Lichess uživatelského jména}
translate C DmStudyUrlLabel {Adresa URL / ID studie:}
translate C DmImportUrl {Importovat}
translate C DmLichessUserLabel {Lichess Uživatel:}
translate C DmFetchUser {Vynést}
translate C DmCloudAdded {Přidán cloudový stroj „%s“.}
translate C DmCloudAddedMsg {Cloudový stroj „%s“ byl přidán do vašeho seznamu motorů.

Můžete jej otevřít z Tools > Configure Engines nebo přímo přes tlačítko "Open Engine Window".}
translate C DmEngineInstalledMsg {Engine „%s“ byl nainstalován a přidán do vašeho seznamu motorů.

Místo: %s}
translate C DmLocalEngineLoadedMsg {Nahráno místní UCI engine "%s" a přidáno do vašeho seznamu motorů.

Místo: %s}
translate C DmRemoveConfirm {Odebrat „%s“ ze seznamu motorů?}
translate C DmRemoveConfirmFiles {Odebrat „%s“ ze seznamu motorů?

Kliknutím na Ano odstraníte také staženou složku motoru na disku:
%s

Klikněte na Ne, chcete-li odebrat pouze předvolbu Engine List, nebo na Cancel, chcete-li ji zachovat.}
translate C DmRemoved {Odstraněno „%s“.}
translate C DmRemovedFolderLeft {Odebráno „%s“ z vašeho seznamu motorů, ale jeho složku nelze smazat (běží stroj stále?). Můžete to smazat sami:
%s}
translate C DmInstallFailed {Instalace „%s“ se nezdařila:

%s}
translate C DmStudyUrlEmpty {Zadejte Lichess adresu URL/ID studie (např. https://lichess.org/study/ZkCxh0nB) nebo adresu URL studie Listudy.}
translate C DmStudyUrlInvalid {Nerozpoznaný odkaz nebo ID studie. Vložte Lichess adresu URL/ID studie nebo adresu URL studie Listudy (https://listudy.org/en/studies/...).}
translate C DmLichessUserEmpty {Zadejte Lichess uživatelské jméno pro seznam jejich veřejných studií.}
translate C DmLichessUserNone {Nebyly nalezeny žádné veřejné studie pro Lichess uživatele "%s".}
translate C DmLichessUserFound {Načteno %d veřejné studie od %s.}
translate C DmCancelCloseConfirm {Právě probíhá stahování. Zastavit a zavřít Správce stahování?}
}
# end of english.tcl


############################################################
#
# Czech tip of the day
# Machine-translated scaffold - please review and correct.

set tips(C) {
  {
    scidCommunity má přes 40 <a Index> stránek nápovědy </a> a ve většině oken scidCommunity stisknutím klávesy <b>F1</b> vytvoříte stránku nápovědy o tomto okně.
  }
  {
    Některá okna scidCommunity (např. oblast s informacemi o hře, databáze <a Switcher>přepínač</a>) mají nabídku pravého tlačítka myši. Zkuste stisknout pravé tlačítko myši v každém okně, abyste zjistili, zda je má a jaké funkce jsou k dispozici.
  }
  {
    scidCommunity vám nabízí více než jeden způsob zadávání šachových tahů a umožňuje vám vybrat si ten, který vám nejlépe vyhovuje. Můžete použít myš (s návrhem pohybu nebo bez něj) nebo klávesnici (s dokončením pohybu nebo bez něj). Podrobnosti najdete na stránce nápovědy <a Moves> zadávání šachových tahů </a>.
  }
  {
    Pokud máte několik databází, které často otevíráte, přidejte <a Bookmarks>záložku </a> pro každou z nich a pak je budete moci rychleji otevřít pomocí nabídky záložek.
  }
  {
    Velké šachové turnaje můžete sledovat v reálném čase pomocí funkce <b>Open Lichess Tournament</b> v nabídce <b>File</b>. scidCommunity bude automaticky sledovat a aktualizovat živé hry za vás.
  }
  {
    Všechny tahy aktuální hry (s jakýmikoli variacemi a komentáři) můžete vidět pomocí okna <a PGN>PGN </a>. V okně PGN můžete přejít na jakýkoli pohyb kliknutím levým tlačítkem myši na něj nebo pomocí prostředního nebo pravého tlačítka myši zobrazit náhled této pozice.
  }
  {
    Hry můžete kopírovat z jedné databáze do druhé pomocí přetažení levým tlačítkem myši v okně <a Switcher>database switcher</a>.
  }
  {
    scidCommunity může otevírat soubory PGN, i když jsou komprimovány pomocí Gzip (s příponou souboru .gz). Soubory PGN se otevírají pouze pro čtení, takže pokud chcete upravit soubor PGN v scidCommunity, vytvořte novou databázi scidCommunity a zkopírujte do ní hry se soubory PGN pomocí přepínače <a Switcher> databáze </a>.
  }
  {
    Pokud máte velkou databázi, kterou často používáte s oknem <a Tree>tree</a>, vyplatí se vybrat <b>Fill cache file</b> ze stromového okna File menu. To si zapamatuje statistiku stromu pro mnoho běžných pozic otevření, což zrychlí přístup ke stromu pro databázi.
  }
  {
    Okno <a Tree>strom</a> vám může ukázat všechny tahy hrané z aktuální pozice, ale pokud chcete také vidět všechny příkazy k tahu, které dosáhly této pozice, můžete je najít vygenerováním <a OpReport>zahajovací zprávy </a>.
  }
  {
    Chcete-li rychle importovat své vlastní hry z online stránek, použijte <b>Import my Lichess</b> nebo <b>Import my chess.com</b> z nabídky <b>File</b>. Jednoduše zadejte své uživatelské jméno a datum zahájení a stáhněte si hry s úplnými metadaty.
  }
  {
    V okně <a GameList>seznam her </a> stiskněte levé nebo pravé tlačítko myši na záhlaví každého sloupce a upravte jeho šířku.
  }
  {
    S oknem <a PInfo>informace o hráči </a> (stačí kliknout na jméno kteréhokoli hráče v oblasti informací o hře pod šachovnicí hlavního okna pro jeho otevření) můžete snadno nastavit <a Searches Filter>filtr </a> tak, aby obsahoval všechny hry určitého hráče s určitým výsledkem kliknutím na jakoukoli hodnotu, která je zobrazena <red> červeně </red>.
  }
  {
    Při studiu otevření může být velmi užitečné provést <a Searches Board>hledání hrací desky </a> s možností <b>Pawns</b> nebo <b>Files</b> na důležité pozici otevření, protože to může odhalit další otvory, které dosahují stejné struktury pěšce.
  }
  {
    V oblasti informací o hře (pod šachovnicí) můžete stisknutím pravého tlačítka myši vytvořit nabídku pro přizpůsobení. Například můžete scidCommunity přimět skrýt další tah, což je užitečné pro trénink tím, že budete hrát hru s hádáním tahů.
  }
  {
    Pokud často děláte hodně databáze <a Maintenance>údržba</a> na velké databázi můžete provádět několik úloh údržby najednou pomocí <a Maintenance Cleaner>čistič</a>.
  }
  {
    Okno <a PGN>PGN</a> obsahuje tlačítka rychlého přístupu pro nahrání vaší aktuální hry na <b>Lichess.org</b> nebo <b>Chess.com</b>. To vám umožní okamžitě používat jejich výkonnou cloudovou analýzu a funkce sdílení.
  }
  {
    Pokud máte velkou databázi, kde většina her má EventDate a chcete hry v pořadí podle data, zvažte <a Sorting> seřazení </a> podle EventDate potom Event namísto Date potom Event, protože to pomůže udržet hry ve stejném turnaji s různými daty pohromadě (samozřejmě za předpokladu, že všechny mají stejné EventDate).
  }
  {
    Před <a Maintenance Twins> smazáním dvojčat </a> je dobré <a Maintenance Spellcheck> zkontrolovat </a> vaši databázi, protože to umožní scidCommunity najít další dvojčata a označit je pro smazání.
  }
  {
    <a Flags>Flags</a> jsou užitečné pro označování databázových her charakteristikami, které budete chtít později vyhledat, jako je struktura pěšce, taktika atd. Můžete vyhledávat podle vlajek pomocí <a Searches Header>header search </a>.
  }
  {
    Chcete-li najít nejprominentnější hry (s vysoce hodnocenými protivníky), které dosahují konkrétní pozice, otevřete okno <a Tree>tree</a> a odtud otevřete seznam nejlepších her. Můžete dokonce omezit seznam nejlepších her tak, aby se zobrazovaly pouze hry s konkrétním výsledkem.
  }
  {
    Pomocí tlačítka <b>chessdb Engine Tree</b> v okně <a PGN>PGN</a> můžete nahlédnout do cloudové databáze <b>ChessDB.cn</b>. Obsahuje miliardy předem analyzovaných pozic a počítačová hodnocení pro téměř každé otevření.
  }
  {
    Skvělý způsob, jak studovat otevření pomocí velké databáze her, je zapnout tréninkový režim v okně <a Tree>tree</a> a poté hrát proti databázi, abyste viděli, které řádky se často vyskytují.
  }
  {
    Pokud máte otevřené dvě databáze a chcete vidět <a Tree>tree</a> statistiku první databáze při zkoumání hry z druhé databáze, stačí stisknout tlačítko <b>Lock</b> v okně stromu, abyste ji uzamkli do první databáze a poté přepněte na druhou základnu.
  }
  {
    The <a Tmt>vyhledávač turnajů</a> je nejen užitečný pro vyhledání konkrétního turnaje, ale může být také použit k zobrazení turnajů, na kterých určitý hráč v poslední době soutěžil, nebo k procházení nejlepších turnajů hraných v konkrétní zemi.
  }
  {
    V okně pro vyhledávání <a Searches Material>Material/Pattern</a> je definována řada společných vzorů, které můžete považovat za užitečné pro otevření nebo studium středních her.
  }
  {
    Při hledání konkrétní materiální situace v okně pro vyhledávání <a Searches Material>Material/Pattern</a> je často užitečné omezit vyhledávání na hry, které se shodují alespoň na několik polovičních tahů, aby se eliminovaly hry, kde se hledaná situace vyskytla jen krátce.
  }
  {
    Pokud dosáhnete koncové hry se 7 nebo méně figurkami, klikněte na tlačítko <b>Table Base</b> v okně <a PGN>PGN</a> a získejte dokonalou analýzu stolních základen koncové hry Lichess.
  }
  {
    Pokud máte důležitou databázi, kterou nechcete náhodně měnit, vyberte po jejím otevření <b>Jen pro čtení...</b> z nabídky <b>File</b> nebo změňte její oprávnění k souboru tak, aby byla pouze pro čtení.
  }
  {
    Pokud používáte XBoard nebo WinBoard (nebo nějaký jiný šachový program, který dokáže zkopírovat šachovou pozici ve standardní notaci FEN do schránky) a chcete zkopírovat její aktuální šachovou pozici do scidCommunity, nejrychlejší a nejjednodušší způsob je vybrat <b>Pozice kopírování</b> z nabídky Soubor v XBoard/WinBoard, poté <b>Vložte startovací desku</b> z nabídky Upravit v scidCommunity.
  }
  {
    V a <a Searches Header>hledání hlavičky</a>, názvy hráčů/událostí/míst/kol nerozlišují malá a velká písmena a shodují se kdekoli v názvu. Místo toho můžete zvolit vyhledávání se zástupnými znaky rozlišujícími velká a malá písmena (kde "?" = libovolný jednotlivý znak a "*" = nula nebo více znaků) zadáním hledaného textu "v uvozovkách". Například zadejte „*BEL“ (s uvozovkami) do pole webu, abyste našli všechny hry hrané v Belgii, ale ne v Bělehradě.
  }
  {
    Pokud chcete opravit tah ve hře, aniž byste ztratili všechny tahy odehrané po něm, otevřete okno <a Import>Import</a>, stiskněte tlačítko <b>Vložit aktuální hru</b>, upravte nesprávný tah a poté stiskněte <b>Import</b>.
  }
  {
    Pokud máte načtený soubor klasifikace ECO, můžete přejít na nejhlubší klasifikaci v aktuální hře pomocí <b>Identify opening</b> v nabídce <b>Game</b> (zkratka: Ctrl+Shift+D).
  }
  {
    Zůstaňte v obraze s nejnovějšími hrami z celého světa pomocí <b>Stáhněte si TWIC Games</b> v nabídce <b>Tools</b>. Automaticky stáhne a otevře nejnovější týdenní PGN z <b>The Week In Chess </b>.
  }
  {
    Chcete-li před otevřením zkontrolovat velikost souboru nebo datum jeho poslední úpravy, otevřete jej pomocí <a Finder>file finder</a>.
  }
  {
    An <a OpReport>úvodní zpráva</a> je skvělé pro získání více informací o konkrétní pozici. Můžete vidět, jak dobře boduje, zda vede k častým krátkým tahům a společným pozičním tématům.
  }
  {
    K aktuálnímu pohybu nebo pozici můžete přidat nejběžnější anotační symboly (!, !?, += atd.) pomocí klávesových zkratek, aniž byste museli používat <a Comment>editor komentářů</a> – například napište "!" poté klávesou Return přidejte znak "!" symbol anotace. Podrobnosti najdete na stránce nápovědy <a Moves>Zadávání šachových tahů</a>.
  }
  {
    Pokud prohlížíte otvory v databázi pomocí <a Tree>strom</a>, můžete zobrazit užitečný přehled o tom, jak dobře se daří aktuálnímu otevření v poslední době a mezi vysoce hodnocenými hráči, otevřením okna Statistiky (zkratka: Ctrl+I).
  }
  {
    Po a <a Searches>vyhledávání</a>, můžete snadno procházet všechny odpovídající hry přidržením <b>Ctrl</b> a stisknutím tlačítka <b>Nahoru</b> nebo <b>Dolů</b> tlačítko pro načtení předchozího nebo dalšího <a Searches Filter>filtr</a> hra.
  }
  {
    Windows lze ukotvit zaškrtnutím příslušné položky v nabídce možností. Karty lze přetahovat a pouštět z jednoho poznámkového bloku do druhého a rozkládat kliknutím pravým tlačítkem na widget karet.
  }
}
