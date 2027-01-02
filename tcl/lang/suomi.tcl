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

proc setLanguage_U {} {

# File menu:
menuText U File "Tiedosto" 0
menuText U FileNew "Uusi..." 0 {Luo uusi Scid-tietokanta}
menuText U FileOpen "Avaa..." 0 {Avaa olemassaoleva Scid-tietokanta}
menuText U FileClose "Sulje" 0 {Sulje Scid-tietokanta}
menuText U FileFinder "Etsi" 0 {Avaa tiedostonhakuikkuna}
menuText U FileBookmarks "Kirjanmerkit" 0 {Kirjanmerkit-valikko (pikanäppäin: Ctrl+K)}
menuText U FileBookmarksAdd "Lisää kirjanmerkki" 7 \
  {Lisää kirjanmerkki nykyiseen peliin ja asemaan tietokannassa}
menuText U FileBookmarksFile "Tallenna kirjanmerkki" 5 \
  {Tallenna kirjanmerkki nykyisestä pelistä ja asemasta}
menuText U FileBookmarksEdit "Muokkaa kirjanmerkkejä..." 0 \
  {Muokkaa kirjanmerkkivalikkoja}
menuText U FileBookmarksList "Näytä kansiot yhdessä listassa" 0 \
  {Näytä kirjanmerkit yhdessä listassa, ei alivalikoissa}
menuText U FileBookmarksSub "Näytä kansiot alivalikoina" 0 \
  {Näytä kirjanmerkkikansiot alivalikkoina, ei yhdessä listassa}
menuText U FileMaint "Ylläpito" 0 {Ylläpitotyökalut Scid-tietokannoille}
menuText U FileMaintWin "Ylläpitoikkuna" 0 \
  {Avaa/sulje ylläpitoikkuna}
menuText U FileMaintCompact "Tiivistä tietokanta..." 0 \
  {Tiivistää tietokannan, tuhoaa poistetuksi merkityt pelit ja käyttämättömät nimet}
menuText U FileMaintClass "ECO-luokittelu..." 2 \
  {Tarkista kaikkien pelien ECO-koodi}
menuText U FileMaintSort "Lajittele tietokanta..." 0 \
  {Lajittele tietokannan pelit}
menuText U FileMaintDelete "Poista kaksoiskappaleet..." 0 \
  {Etsii pelien kaksoiskappaleet ja merkitsee ne poistettaviksi}
menuText U FileMaintTwin "Kaksoiskappaleet" 0 \
  {Avaa/päivitä kaksoiskappaleet-ikkuna}
menuText U FileMaintName "Nimet ja oikeinkirjoitus" 0 {Nimien muokkaus- ja oikeinkirjoitustyökalut}
menuText U FileMaintNameEditor "Nimet" 0 \
  {Avaa/sulje nimien muokkausikkuna}
menuText U FileMaintNamePlayer "Pelaajien nimet..." 0 \
  {Tarkista pelaajien nimien oikeinkirjoitus}
menuText U FileMaintNameEvent "Tapahtumien nimet..." 0 \
  {Tarkista tapahtumien nimien oikeinkirjoitus}
menuText U FileMaintNameSite "Paikannimet..." 1 \
  {Tarkista paikannimien oikeinkirjoitus}
menuText U FileMaintNameRound "Kierrosten nimet..." 0 \
  {Tarkista kierrosten nimien oikeinkirjoitus}
menuText U FileReadOnly "Vain luku..." 0 \
  {Estä muutokset nykyiseen tietokantaan}
menuText U FileSwitch "Vaihda tietokanta" 3 \
  {Vaihda toiseen avattuun tietokantaan}
menuText U FileOpenLichessTournament "Avaa Lichess-turnaus" 0 {Lataa ja avaa live-Lichess-turnauslähetyspelejä}
menuText U FileImportLichess "Tuo Lichessini" 0 {Tuo pelejä Lichess-tililtäsi}
menuText U FileImportChessCom "Tuo minun chess.com" 0 {Tuo pelejä chess.com-tililtäsi}
menuText U FileExit "Lopeta" 0 {Lopeta ja sulje Scid}
menuText U FileMaintFixBase "Korjaa tietokanta" 0 {Yritä korjata vaurioitunut tietokanta}

# Edit menu:
menuText U Edit "Muokkaa" 0
menuText U EditAdd "Lisää muunnelma" 0 {Lisää muunnelma tämän siirron kohdalle}
menuText U EditDelete "Poista muunnelma" 0 {Poista tämän siirron kohdalla oleva muunnelma}
menuText U EditFirst "Ensimmäiseksi" 0 \
  {Ylennä muunnelma ensimmäiseksi sivumuunnelmaksi}
menuText U EditMain "Päälinjaksi" 1 \
  {Ylennä muuunnelma päälinjaksi}
menuText U EditStrip "Poista" 2 {Poista siirtoja, kommentteja tai muunnelmia}
menuText U EditUndo "Kumoa" 1 {Peruuta viimeisin muutos}
menuText U EditRedo "Tee uudelleen" 0 {Tee uudelleen viimeisin muutos}
menuText U EditStripComments "Kommentit" 1 \
  {Poista kaikki kommentit ja arvioinnit pelistä}
menuText U EditStripCommentsNotAnnos "Kommentit, ei arviointeja" 0 \
  {Poista kommentit, mutta säilytä arvioinnit (NAG:t) pelissä}
menuText U EditStripVars "Muunnelmat" 3 {Poista kaikki muunnelmat pelistä}
menuText U EditStripAll "Kommentteja ja muunnelmia" 0 \
  {Poista kaikki kommentit, huomautukset ja muunnelmat tästä pelistä}
menuText U EditStripBegin "Siirtoja alusta" 1 \
  {Poista siirtoja pelin alusta}
menuText U EditStripEnd "Siirtoja lopusta" 3 \
  {Poista siirtoja lopusta}
menuText U EditReset "Tyhjennä leikekanta" 0 \
  {Poista kaikki pelit leiketietokannasta}
menuText U EditCopy "Kopioi peli leikekantaan" 0 \
  {Kopioi nykyinen peli leiketietokantaan}
menuText U EditPaste "Liitä leikekannasta" 0 \
  {Liitä leiketietokannan aktiivinen peli tähän}
menuText U EditPastePGN "Liitä leikepöydän teksti PGN-pelinä..." 12 \
  {Tulkitse leikepöydällä oleva teksti PGN-muotoiseksi peliksi ja liitä tähän}
menuText U EditNullMove "Null Move" 0 {Lisää tyhjä siirto (ohita liike)}
menuText U EditSetup "Uusi asema..." 0 \
  {Luo uusi alkuasema pelille}
menuText U EditCopyBoard "Kopioi asema" 0 \
  {Kopioi nykyinen asema leikepöydälle FEN-muodossa}
menuText U EditPasteBoard "Liitä asema" 0 \
  {Liitä leikepöydällä oleva FEN-teksti alkuasemaksi}
menuText U ConfigureScid "Asetukset..." 0 {Määritä kaikki SCID-asetukset}

# Game menu:
menuText U Game "Peli" 0
menuText U GameNew "Uusi peli" 0 \
  {Aloita uusi peli, poista kaikki vanhat siirrot}
menuText U GameFirst "Lataa ensimmäinen" 6 {Lataa ensimmäinen suodatetuista peleistä}
menuText U GamePrev "Lataa edellinen" 7 {Lataa edellinen peli suodatetuista}
menuText U GameReload "Lataa uudelleen" 1 \
  {Lataa nykyinen peli uudelleen, poista tehdyt muutokset}
menuText U GameNext "Lataa seuraava" 6 {Lataa seuraava peli suodatetuista}
menuText U GameLast "Lataa viimeinen" 6 {Lataa viimeinen suodatetuista peleistä}
menuText U GameRandom "Lataa satunnainen" 2 {Lataa sattumanvaraisesti valittu peli suodatetuista}
menuText U GameNumber "Lataa numero..." 8 \
  {Lataa peli, jonka numeron annat avautuvassa ikkunassa}
menuText U GameReplace "Tallenna: Korvaa..." 8 \
  {Tallenna nykyinen peli korvaten vanha versio uusilla tiedoilla}
menuText U GameAdd "Tallenna: Lisää uusi..." 13 \
  {Tallenna nykyinen peli tietokantaan uudeksi peliksi}
menuText U GameDelete "Poista peli" 0 {Poista nykyisen pelin lippu päälle/pois}
menuText U GameDeepest "Tunnista avaus" 0 \
  {Tunnista avauksen ECO-koodi avauskirjaa käyttäen}
menuText U GameGotoMove "Siirry siirtoon..." 5 \
  {Siirry määritetyn siirron kohdalle nykyisessä pelissä}
menuText U GameNovelty "Etsi uutuus..." 0 \
  {Etsi pelin ensimmäinen ennen pelaamaton siirto}
menuText U PlayTournament "Pelaa turnausta..." 0 \
    {Pelaa moottoriturnausta}

# Search Menu:
menuText U Search "Etsi" 0
menuText U SearchQuickFind "Pikahaku..." 0 {Hae komennot, ikkunat, tietokannat, aukot, moottorit, asetukset ja ohje}
menuText U SearchReset "Alusta suodatin" 0 {Näytä kaikki pelit, nollaa suodatin}
menuText U SearchResetAll "Palauta kaikkien avoimien tietokantojen suodattimet" 0 {Sisällytä jokainen peli jokaisen avoimen tietokannan suodattimeen}
menuText U SearchNegate "Käänteinen suodatin" 0 {Suodatin näyttää aiemmin poissuodatetut pelit}
menuText U SearchCurrent "Nykyinen asema..." 0 {Etsi nykyistä asemaa tietokannasta}
menuText U SearchHeader "Otsikko..." 0 {Etsi otsikkotiedon perusteella (pelaaja, tapahtuma jne.)}
menuText U SearchMaterial "Materiaali/asema..." 0 {Etsi materiaalin tai aseman tunnusmerkkien perusteella}
menuText U SearchMoves "Liikkuu..." 0 {Etsi siirtosarja päärivillä}
menuText U SearchCQL "CQL..." 0 {Hae Chess Query Language -kyselyllä}
menuText U SearchComments "Hae kommentteja..." 0 {Hae pelien kommentteja nykyisestä suodattimesta}
menuText U SearchUsing "Haku tiedostolla..." 0 {Etsi käyttäen apuna erillistä hakutiedostoa}

# Windows menu:
menuText U Windows "Ikkunat" 0
menuText U WindowsComment "Kommentit" 0 {Avaa/sulje kommenttimuokkain}
menuText U WindowsGList "Peliluettelo" 0 {Avaa/sulje peliluettelo}
menuText U WindowsPGN "PGN-listaus" 1 \
  {Avaa/sulje  PGN-listaus (pelinotaatio)}
menuText U WindowsPList "Pelaajahaku" 1 {Avaa/sulje pelaajahaku}
menuText U WindowsTmt "Turnaushaku" 1 {Avaa/sulje turnaushaku}
menuText U WindowsSwitcher "Tietokannan vaihto" 0 \
  {Avaa/sulje Tietokannan vaihtoikkuna}
menuText U WindowsMaint "Ylläpito" 0 \
  {Avaa/sulje ylläpitoikkuna}
menuText U WindowsECO "ECO-selain" 1 {Avaa/sulje ECO-avauskirjaston selain}
menuText U WindowsStats "Tilastot" 6 \
  {Avaa/sulje tilastoikkuna}
menuText U WindowsTree "Puunäkymä" 3 {Avaa/sulje puunäkymä}
menuText U WindowsBook "Avauskirja" 8 {Avaa/sulje avauskirja}
menuText U WindowsCorrChess "Kirjeshakki" 6 {Avaa/sulje kirjeshakki-ikkuna}
menuText U WindowsGraph "Analyysikaavio" 0 {Avaa Graafi-ikkuna, jossa on siirtoajat ja arvioinnit}
menuText U WindowsWebInterface "Web-käyttöliittymä" 0 {Käynnistä verkkokäyttöliittymä ja avaa se selaimessasi (se palvelee peruskansiotasi ja äskettäin käytettyjä tietokantoja)}
menuText U WindowsWebStop "Pysäytä verkkokäyttöliittymä" 1 {Pysäytä verkkokäyttöliittymä}
menuText U WindowsPresentationBoard "Esittelylautakunta" 0 {Avaa/sulje vain taululle tarkoitettu ikkuna, joka seuraa emolevyä projektoria tai toista näyttöä varten}
menuText U WindowsPresentationFreeze "Freeze-esitystaulu" 0 {Pysäytä / jatka esitystaulua, jotta peliä voidaan navigoida ilman, että yleisö näkee sitä}
translate U PresentationFrozen {Jäätynyt - esitystaulu ei seuraa}

menuText U WindowsEPD "EPD-ikkuna..." 0 {Avaa EPD (sijaintitiedosto) -editori-ikkuna}

# EPD window:
translate U EpdPasteAnal {Liitä analyysi}
translate U EpdSortOpcodes {Lajittele Opcodes}
translate U EpdAddPosition {Lisää sijainti}
translate U EpdFindPos {Etsi pelipaikka}
translate U EpdAnalPosition {Analysoi positiot...}
translate U EpdStripOpcodes {Poista käyttökoodit...}
translate U EpdAnnotateTime {Sekuntia per paikka}
translate U EpdCountBestMoves {Laske parhaat liikkeet}
translate U EpdSaveLog {Tallenna tulokset tiedostoon}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate U EpdAnalysisTitle {EPD-analyysi}
translate U EpdAnalysisRunning {Toinen EPD-analyysi on jo käynnissä.}
translate U EpdAnalysisMinTime {Analyysiajan on oltava vähintään 1 sekunti.}
translate U EpdAnalysisStartFailed {Analyysimoottorin käynnistäminen epäonnistui: %s}
translate U EpdAnalysisError {EPD-analyysivirhe: %s}
translate U EpdAnalysisStopped {Analyysi pysähtyi.}
translate U EpdAnalysisStopping {Lopetetaan...}
translate U EpdEngineNotStarted {kone ei käynnistänyt hakua}
translate U EpdEngineNoResult {moottori ei tuottanut tulosta}
translate U EpdSearchAlreadyRunning {haku on jo käynnissä}
translate U EpdNoEngineConfigured {moottoria ei ole määritetty}
translate U EpdOnlyUci {Vain UCI-moottoreita tuetaan}
translate U EpdEngineDisconnected {moottori irti}
translate U EpdEngineNoAnswer {moottori ei vastannut}
translate U EpdDontSave {Älä Tallenna}
translate U EpdReadOnly {vain luku -tilassa}
translate U EpdAltered {muutettu}
translate U EpdNoMoves {ei liikkeitä}
translate U positions {asemat}
translate U EpdDeleteRow {Poista rivi}
translate U EpdCloseWarning {Tätä EPD-tiedostoa on muutettu.\nHaluatko tallentaa sen?}
translate U EpdDeletePosition {Poista sijainti}
translate U EpdCopyRecord {Kopioi tietue}
translate U EpdPasteRecord {Liitä tietue}

# Tools menu:
menuText U Tools "Työkalut" 1
menuText U ToolsConfigureEngines "Konfiguroi moottorit" 10 {Hallitse moottoreiden kokoonpanoa}
menuText U ToolsEngineWindow "Moottorin ikkuna..." 0 {Avaa shakkimoottorin ikkuna}
menuText U ToolsCross "Ristitaulukko" 0 {Näytä turnauksen ristitaulukko tälle pelille}
menuText U ToolsFilterGraph "Suhteellinen graafi" 13 {Avaa/sulje suodatingraafi suhteellisilla arvoilla}
menuText U ToolsAbsFilterGraph "Absoluuttinen graafi" 17 {Avaa/sulje suodatingraafi absoluuttisilla arvoilla}
menuText U ToolsOpReport "Avausraportti" 0 {Luo nykyisestä asemasta avausraportti}
menuText U ToolsOpenBaseAsTree "Avaa kanta puuna..." 0   {Avaa tietokanta ja käsittele sitä puurakenteena}
menuText U ToolsOpenRecentBaseAsTree "Avaa viimeaikainen kanta puuna" 1   {Avaa viimeaikainen tietokanta ja käsittele sitä puurakenteena}
menuText U ToolsTracker "Nappuloiden liikkuminen"  0 {Avaa ikkuna, jossa seuraat napppuloiden sijaintia ja liikkumista laudalla}
menuText U ToolsTraining "Valmennus"  2 {Työkaluja valmennukseen (taktiikka, avaukset...) }
menuText U ToolsPlayVsEngine "Pelaa versus Engine"  0 {Pelaa peliä shakkimoottoria vastaan}
menuText U ToolsTrainOpenings "Avaukset"  5 {Harjoittele repertuaariasi}
menuText U ToolsTrainTactics "Taktiikkaharjoitukset"  9 {Ratko taktiikoita}
menuText U ToolsTrainFindBestMove "Etsi paras siirto"  5 {Etsi aseman paras siirto}
menuText U ToolsTrainFics "FICS"  0 {Pelaa palvelimella freechess.org}
menuText U ToolsEngineTournament "Shakkimoottoriturnaus"  0 {Turnaus shakkimoottorien kesken}
menuText U ToolsTimeAnalysis "Aika-analyysi" 0 {Näytä nykyisen pelin kelloaikakaavio}
menuText U ToolsBookTuning "Viritä avaukset" 0 {Muokkaa avauskirjastoasi}
menuText U ToolsCtgConvert "Muunna CTG OBR:ksi..." 0 {Muunna ChessBase CTG -kirja OpenBook Rich (.obr) -kirjaksi}
menuText U ToolsOpeningBuilder "Avataan Builder..." 0 {Lisää avoimeen peliin pöydän asennosta opiskelulinjat}
menuText U ToolsRapidAnnotate "Merkitse tuloskaaviosta" 0 {Kirjoita moottorin tuloskaavion arviot ja huomautukset nykyiseen peliin (Ctrl+Shift+A)}
menuText U ToolsDownloadTWIC "Lataa TWIC-pelejä" 0 {Lataa uusimmat The Week In Chess (TWIC) -pelit}
menuText U ToolsConnectHardware "Liitä syöttölaite" 8 {Liitä ulkoinen syöttölaite (elektroninen lauta tms.)}

menuText U ToolsPInfo "Pelaajatiedot"  0 \
  {Avaa/päivitä pelaajatiedot-ikkuna}
menuText U ToolsPlayerReport "Pelaajaraportti..." 1 \
  {Luo pelaajaraportti}
menuText U ToolsRating "Vahvuusluvut" 0 \
  {Kaavio pelaajien vahvuuslukuhistoriasta}
menuText U ToolsExpCurrent "Vie tekstitiedostoon" 1 \
  {Kirjoita nykyinen peli tekstitiedostoon}
menuText U ToolsExpCurrentPGN "Vie PGN-tiedostoon" 6 \
  {Kirjoita nykyinen peli PGN-tiedostoon}
menuText U ToolsExpCurrentHTML "Vie HTML-tiedostoon" 4 \
  {Kirjoita nykyinen peli HTML-tiedostoon}
menuText U ToolsExpCurrentHTMLJS "Vie HTML- ja JavaScript-tiedostoihin" 6 {Kirjoita nykyinen peli HTML- ja JavaScript-tiedostoihin}  
menuText U ToolsExpCurrentRTF "Vie peli RTF-tiedostoon..." 15 \
  {Kirjoita nykyinen peli RTF-tiedostoon säilyttäen kommenttien muotoilun}
menuText U ToolsExpFilter "Vie suodatetut pelit tekstitiedostoon" 0 \
  {Kirjoita kaikki suodatetut pelit tekstitiedostoon}
menuText U ToolsExpFilterPGN "Vie suodatetut pelit PGN-tiedostoon" 0 \
  {Kirjoita kaikki suodatetut pelit PGN-tiedostoon}
menuText U ToolsExpFilterHTML "Vie suodatetut pelit HTML-tiedostoon" 0 \
  {Kirjoita kaikki suodatetut pelit HTML-tiedostoon}
menuText U ToolsExpFilterHTMLJS "Vie suodatetut pelit HTML- ja JavaScript-tiedostoihin" 0 {Kirjoita kaikki suodatetut pelit HTML- ja JavaScript-tiedostoihin}  
menuText U ToolsExpFilterRTF "Vie suodatin RTF-tiedostoon..." 17 \
  {Kirjoita kaikki suodatetut pelit RTF-tiedostoon säilyttäen kommenttien muotoilun}
menuText U ToolsExpFilterCB "Vie suodatin ChessBaseen..." 17 \
  {Kirjoita kaikki suodatetut pelit uuteen ChessBase-tietokantaan}
menuText U ToolsImportOne "Tuo yksi PGN-peli" 0 \
  {Tuo yksittäinen peli PGN-tekstistä}
menuText U ToolsImportFile "Tuo PGN pelitiedosto" 0 {Tuo yksi tai useampia pelejä sisältävä PGN-tiedosto}
menuText U ToolsImportExportFolder "Tuo/vie tietokantakansio..." 0 \
  {Muuta jokainen kansiossa oleva PGN- ja ChessBase-tiedosto Scid-tietokannaksi tai jokainen Scid-tietokanta ChessBase-tiedostoksi}
menuText U DbImportLumbra "Tuo Lumbra Gigabase" 7 {Tuo Lumbran Gigabase uuteen tai avoimeen tietokantaan ohittaen sillä jo olemassa olevat pelit}
menuText U DbImportAjedrezCorr "Tuo Ajedrezin kirjeenvaihto" 8 {Lataa Ajedrez Data -kirjeenvaihtopelit uuteen tai avoimeen tietokantaan ohittaen jo olemassa olevat pelit}
menuText U DbImportAjedrezOTB "Tuo Ajedrez OTB" 16 {Lataa Ajedrez Data over-the-board -pelit uuteen tai avoimeen tietokantaan ohittaen jo olemassa olevat pelit}
menuText U DbImportMillionBase "Tuo MillionBase" 7 {Lataa MillionBase 3.45 uuteen tai avoimeen tietokantaan ohittaen sillä jo olemassa olevat pelit}
menuText U ToolsDownloadManager "Download Manager..." 0 {Lataa moottoreita, pilvimoottoreita, tietokantoja ja tutkimuksia}
menuText U FileImportRTF "Tuo RTF-peli..." 0 \
  {Tuo peli scidCommunityn luomasta RTF-tiedostosta}
menuText U ToolsStartEngine1 "Käynnistä moottori 1" 19  {Käynnistä moottori 1}
menuText U ToolsStartEngine2 "Käynnistä moottori 2" 19  {Käynnistä moottori 2}
menuText U ToolsCaptureBoard "Kuvakaappaus asemasta..." 1  {Tallenna asema kuvana.}

# Play menu
menuText U Play "Pelaa" 0
menuText U LichessPuzzles "Lichess palapelit" 0 {Ratkaise Lichess-pulmia interaktiivisesti}
menuText U Woodpecker "Tikka-menetelmä" 0 {Harjoittele taktiikkaa sykleissä: sama sarja, joka kerta nopeampi}

# --- Correspondence Chess
menuText U CCResign "Luovuta" 0 {Luovuta (ei sähköposti)}
menuText U CCClaimDraw "Vaadi tasapeliä" 0 {Lähetä siirto ja vaadi tasapeliä (ei sähköposti)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText U Options "Asetukset" 0
menuText U OptionsBoardGraphics "Ruudut" 0 {Valitse ruuduissa käytettävä tekstuuri}
translate U OptionsBGW {Valitse ruuduissa käytettävä tekstuuri}
translate U OptionsBoardGraphicsText {Valitse ruuduissa käytettävä grafiikkatiedosto:}
menuText U OptionsBoardNames "Omat nimet" 0 {Lisää ja muokkaa käyttämiäsi pelaajanimiä}
menuText U OptionsExport "Vientiasetukset" 0 {Muuta eri tekstimuotojen vientiin liittyviä asetuksia}
menuText U OptionsExportPGNText "PGN-tiedoston teksti" 0
menuText U OptionsExportHTMLText "HTML-tiedoston teksti" 0
menuText U OptionsFonts "Fontit" 0 {Muuta fontteja}
menuText U OptionsFontsRegular "Oletusfontti" 0 {Vaihda oletusfontti}
menuText U OptionsFontsMenu "Valikko" 0 {Vaihda valikoissa käytetty fontti}
menuText U OptionsFontsSmall "Pieni" 0 {Vaihda pieni fontti}
menuText U OptionsFontsTiny "Hyvin pieni" 0 {CVaihda hyvin pieni fontti}
menuText U OptionsFontsFixed "Tasalevyinen" 0 {Vaihda tasalevyinen fontti}
menuText U OptionsGInfo "Pelitiedot" 0 {Pelitietoihin liittyvät asetukset}
menuText U OptionsLanguage "Kieli" 0 {Valitse valikoissa käytettävä kieli}
menuText U OptionsMovesTranslatePieces "Käännökset" 0 {Käännä nappuloiden ensimmäiset kirjaimet}
menuText U OptionsMovesHighlightLastMove "Korosta viimeisin siirto" 0 {Korosta viimeisin siirto}
menuText U OptionsMovesHighlightLastMoveDisplay "Näytä" 0 {Näytä viimeisin siirto korostettuna}
menuText U OptionsMovesHighlightLastMoveWidth "Viiva" 0 {Laudalla näytettävän viivan paksuus}
menuText U OptionsMovesHighlightLastMoveColor "Väri" 0 {Laudalla näytettävän viivan väri}
menuText U OptionsMovesHighlightLastMoveArrow "Sis. nuoli" 0 {Korostettuun siirtoon sisällytetään nuoli}
menuText U OptionsMovesHighlightLastMoveNag "Näytä annotaatiosymbolit" 0
menuText U OptionsMovesHighlightLastMoveEval "Näytä arviointisymbolit" 0
menuText U OptionsMoves "Siirrot" 0 {Siirtojen syöttämiseen liittyvät asetukset}
menuText U OptionsGamelist "Pelilista" 0 {Peliluettelovaihtoehdot}
menuText U OptionsMovesAnimate "Animaation nopeus" 1 \
  {Siirtojen animoinnin nopeus}
menuText U OptionsMovesDelay "Toiston siirtonopeus" 1 \
  {Automaattisesti toistetun pelin siirtonopeus}
menuText U OptionsMovesCoord "Siirrot koordinaatteina" 0 \
  {Hyväksy näppäimistöltä annetut siirtokoordinaatit (esim "g1f3")}
menuText U OptionsMovesSuggest "Näytä suositetut siirrot" 0 \
  {Siirtosuositukset päälle/päältä}
menuText U OptionsShowVarPopup "Näytä muunnelmaikkuna" 0 {Näytä/sulje muunnelmaikkuna}  
menuText U OptionsRepetitionAlert "Toistohälytykset" 0 {Kuinka ilmoittaa toistuva asema}
menuText U OptionsRepetitionOff "Pois" 0 {Älä ilmoita toistoista}
menuText U OptionsRepetitionBanner "Banneri" 0 {Näytä estämätön banneri, joka haalistuu itsestään}
menuText U OptionsRepetitionDialog "Ponnahdusikkuna" 0 {Näytä modaalinen valintaikkuna, joka on hylättävä}
translate U RepetitionTwice {2-kertainen toisto}
translate U RepetitionThreefold {Piirrä - 3-kertainen toisto}
menuText U OptionsMovesSpace "Välilyönti siirtoihin" 0 {Lisää välilyönti siirron numeron perään}  
menuText U OptionsMovesEngineMoveNumbers "Siirrä numeroita moottoriikkunassa" 0 {Näytä siirtonumerot moottorin ikkunan riveillä}
menuText U OptionsMovesLichess "Lichess/ChessBase-muoto huomautuksia varten" 0 {Käytä Lichess/ChessBase-muotoa neliömerkit ja nuolet}
menuText U OptionsMovesKey "Automaattinen täydennys" 0 \
  {Kytek siirtojen automaattinen täydennys päälle/päältä}
menuText U OptionsMovesShowVarArrows "Muunnelmat nuolin" 0 {Näytä/älä näytä muunnelmia nuolilla laudalla}
menuText U OptionsMovesShowEngineVariationArrows "Näytä nuolet moottorin muunnelmia varten" 0 {Kytke päälle/pois nuolet, jotka näyttävät moottorin vaihteluviivoja moniPV-tilassa}
menuText U OptionsMovesGlossOfDanger "Värikoodattu Gloss of Danger" 0 {Kytke päälle/pois päältä värikoodattu vaaran kiilto}
translate U OptionsGlistWheelRows {Rivit per pyörän lovi}
translate U OptionsMovesTreeDepth {Oletuspuuikkunan siirtosyvyys}
translate U OptionsMovesEnginePvLength {Moottorin PV näytön pituus}
translate U OptionsMovesEngineHistory {Näytä moottorin hakuhistoria}
menuText U OptionsNumbers "Numerointi" 0 {Numeroformaatit, 1-3 desimaalipisteellä, 4-6 -pilkulla}
menuText U OptionsTheme "Teema" 0 {Valitse käyttöliittymän teema}
menuText U OptionsWindows "Ikkunat" 0 {Ikkunoiden asetukset}
menuText U OptionsSounds "Äänet" 0 {Muokaa siirtoilmoitusääniä}
menuText U OptionsResources "Resurssit..." 0 {Valitse resurssitiedostot ja kansiot}
menuText U OptionsWindowsDock "Telakoi ikkunat" 0 {Telakoi irti olevat ikkunat (vaatii uudelleenkäynnistyksen)}
menuText U OptionsQuickFindBar "Näytä pikahakupalkki" 5 {Näytä tai piilota pikahakupalkki pääikkunan yläosassa}
menuText U OptionsWindowsSaveLayout "Tallenna layout" 0 {Tallenna nimelle ikkunoiden ja työkalupalkkien sijainti}
menuText U OptionsWindowsRestoreLayout "Palauta layout" 0 {Palauta tallennettu layout}
menuText U OptionsResetGeometry "Nollaa ikkunan geometria" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText U OptionsLayoutDefault "1 (oletus)" 0
menuText U OptionsWindowsShowGameInfo "Pelin tiedot" 0 {Näytä/piilota pelin tiedot (pelaajanimet, turnaus...)}
menuText U OptionsWindowsAutoLoadLayout "Ensimmäinen layout automaattisesti" 0 {Lataa ensimmäinen tallennettu layout automaattisesti}
menuText U OptionsECO "Lataa ECO-tiedosto" 7 {Lataa ECO avausluokittelu tiedostosta}
menuText U OptionsSpell "Lataa oikeinkirjoitustiedosto" 0 \
  {Lataa Scidin oikeinkirjoitustiedosto}
menuText U OptionsTable "Loppupelitietokannat" 0 \
  {Valitse hakemisto, jossa kannat sijaitsevat. Kaikki kannat otetaan käyttöön}
menuText U OptionsRecent "Viimeaikaiset tiedostot" 0 {Kuinka monta tiedostoa näytetään Tiedosto-valikon viimeaikaisten listassa}
menuText U OptionsBooksDir "Avauskirjat" 0 {Hakemisto, jossa avauskirjat sijaitsevat}
menuText U OptionsTacticsBasesDir "Taktiikkakannat" 0 {Hakemisto, jossa taktiikka (harjoitus) tietokannat sijaitsevat}
menuText U OptionsPhotosDir "Valokuvahakemisto" 0 {Asettaa valokuvien perushakemiston}
menuText U OptionsThemeDir "Teema(t) Tiedosto:"  0 {Lataa GUI-teeman pakettitiedosto}
translate U OptionsThemeOmarchy {Seuraa Omarchy-teemaa}
menuText U OptionsSave "Tallenna asetukset" 0 "Tallenna kaikki asetukset tiedostoon $::optionsFile"
menuText U OptionsAutoSave "Automaattinen asetusten tallennus" 0 \
  {Tallenna asetukset automaattisesti ohjelmasta poistuttaessa}

# Help menu:
menuText U Help "Ohje" 0
menuText U HelpContents "Sisällysluettelo" 0 {Näytä ohjeen sisällysluettelo}
menuText U HelpIndex "Hakemisto" 0 {Näytä ohjeen aakkosellinen luettelo}
menuText U HelpGuide "Pikaopas" 0 {Näytä Scidin pikaopas}
menuText U HelpHints "Vinkit" 0 {Näytä sivu, jolla Scidin käyttöä helpottavia vihjeitä}
menuText U HelpContact "Yhteystietoja" 0 {Näytä yhteystiedot}
menuText U HelpTip "Päivän vinkki" 1 {Näytä vihje}
menuText U HelpStartup "Käynnistys-popup" 2 {Näytä ohjelman käynnistys-popup}
menuText U HelpAbout "Tietoja scidCommunitysta" 8 {Tietoja ohjelmasta}
menuText U UpdateCheck "Tarkista päivitykset" 0 {Tarkista scidCommunityn uusi versio}
translate U UpdateChecking "Tarkistetaan päivityksiä..."
translate U UpdateUpToDate "Käytät scidCommunityn uusinta versiota (%s)."
translate U UpdateAvailable "ScidCommunityn uusi versio on saatavilla: %s\n\nKäytät tällä hetkellä %s."
translate U UpdateDownloadInstall "Lataa ja asenna"
translate U UpdateViewRelease "Näytä julkaisutiedot"
translate U UpdateNotNow "Ei nyt"
translate U UpdateCheckFailed "scidCommunity ei voinut tarkistaa päivityksiä. Tarkista internetyhteytesi ja yritä uudelleen."
translate U UpdateInstallConfirm "scidCommunity %s ladataan ja asennetaan.\n\nscidCommunity sulkeutuu, kun lataus on valmis, ja käynnistä sitten asennusohjelma."
translate U UpdateDownloading "Ladataan scidCommunitya %s..."
translate U UpdateDownloaded "Ladattu %s"
translate U UpdateDownloadFailed "Päivityksen lataaminen epäonnistui. Yritä myöhemmin uudelleen."

# Toolbar tooltips:
menuText U RotateBoard "Pyöritä lautaa" 0 {Pyöritä lautaa}

# Game info box popup menu:
menuText U GInfoHideNext "Piilota seuraava siirto" 0
menuText U GInfoMaterial "Näytä materiaaliarvot" 0
menuText U GInfoFEN "Näytä FEN" 6
menuText U GInfoMarks "Näytä väriruudut ja nuolet" 6
menuText U GInfoWrap "Rivitä automaattisesti" 0
menuText U GInfoFullComment "Näytä koko kommentti" 6
menuText U GInfoPhotos "Näytä valokuvat" 7
menuText U GInfoTBNothing "Loppupelikannat: ei mitään" 0
menuText U GInfoTBResult "Loppupelikannat: vain tulos" 1
menuText U GInfoTBAll "Loppupelikannat: tulos ja parhaat siirrot" 4
menuText U GInfoDelete "Poista peli (kumoa)" 3
menuText U GInfoMark "Merkitse peli (kumoa)" 3
menuText U GInfoInformant "Informant-asetukset" 5

# General buttons:
translate U QuickFindShortcutHint {Ctrl+K}
translate U QuickFindCatAll {Kaikki}
translate U QuickFindCatCmd {komennot}
translate U QuickFindCatWin {Windows}
translate U QuickFindCatDb {Tietokannat}
translate U QuickFindCatChess {Pelit & ECO}
translate U QuickFindCatPlay {Play & Engines}
translate U QuickFindCatPref {Asetukset}
translate U QuickFindCatHelp {Auttaa}
translate U QuickFindSecCmd {Komennot ja valikot}
translate U QuickFindSecWin {Ikkunat ja ikkunat}
translate U QuickFindSecDb {Tietokannat, tiedostot ja kirjanmerkit}
translate U QuickFindSecChess {Pelit, pelaajat ja avaukset (ECO)}
translate U QuickFindSecPlay {Moottorit, leikki ja harjoittelu}
translate U QuickFindSecPref {Asetukset}
translate U QuickFindSecHelp {Auttaa}
translate U QuickFindPrefixCmd {> komennot}
translate U QuickFindPrefixWin {voitto: Windows}
translate U QuickFindPrefixDb {db: Tietokannat}
translate U QuickFindPrefixEco {eko: Avoimet}
translate U QuickFindPrefixPlayer {pelaaja: Pelaajat}
translate U QuickFindPrefixGame {peli: Pelit}
translate U QuickFindPrefixEng {eng: Moottorit}
translate U QuickFindPrefixPref {pref: Asetukset}
translate U QuickFindPrefixHelp {? Auttaa}
translate U QuickFindViewList {Lista}
translate U QuickFindViewGrid {Ruudukko}
translate U QuickFindShowMore {Näytä lisää (+%d)}
translate U QuickFindShowLess {Näytä vähemmän}
translate U QuickFindSuggested {Ehdotettu}
translate U QuickFindScopedPrefixes {Rajatut etuliitteet}
translate U QuickFindRecentSearches {Viimeaikaiset haut}
translate U QuickFindClearHistory {Selkeä}
translate U QuickFindNoHistory {Ei viimeaikaisia ​​hakuja}
translate U QuickFindNoResults {Ei vastaavia kohteita}
translate U QuickFindCountAll {%d tuloksia}
translate U QuickFindCountTop {Ylös %d / %d}
translate U QuickFindEmptyHint {Ei osumia. Kokeile toista avainsanaa tai vaihda luokkaa.}
translate U QuickFindFooterHint {↑↓ Navigoi · Enter Avaa · Välilehtisuodatin · Esc Sulje}
translate U QuickFindBadgeOpen {Avata}
translate U QuickFindFocusWindow {Keskity tai näytä}
translate U QuickFindOpenWindow {Avaa ikkuna}
translate U QuickFindActive {Aktiivinen}
translate U QuickFindSearchGamesFmt {Hae pelejä nykyisestä tietokannasta: %s}
translate U QuickFindSearchGamesSub {Suodata nykyinen tietokanta ja avaa peliluettelo}
translate U QuickFindUciEngine {UCI-moottori · Aloita analyysi}
translate U QuickFindReasonPlayMode {Toistotila}
translate U QuickFindReasonNotRunning {Ei juosta}
translate U QuickFindReasonClipbase {Clipbase}
translate U QuickFindReasonReadOnly {Vain luku}
translate U QuickFindReasonNoGame {Peliä ei ladattu}
translate U QuickFindReasonEmptyDb {Tyhjä tietokanta}
translate U QuickFindReasonUnavailable {Ei saatavilla}

translate U LichessOpenExplore {Lichess OpenExplore}
translate U LichessTitle {Lichess Opening Explorer}
translate U LichessApiTokenReq {Lichess API Token (pakollinen):}
translate U LichessDatabase {Tietokanta:}
translate U LichessMasters {Mestarit}
translate U LichessGames {Lichess pelit}
translate U LichessPlayer {Pelaaja}
translate U LichessNumMoves {Liikkeiden määrä:}
translate U LichessTopGames {Parhaat pelit:}
translate U LichessRecentGames {Viimeaikaiset pelit:}
translate U LichessSinceYear {Vuodesta lähtien:}
translate U LichessUntilYear {Vuoteen asti:}
translate U LichessSinceMonth {Alkaen (VVVV-KK):}
translate U LichessUntilMonth {asti (VVVV-KK):}
translate U LichessTimeControls {Aikasäätimet}
translate U LichessRatingGroups {Luokitusryhmät}
translate U LichessPlayerName {Pelaajan käyttäjätunnus:}
translate U LichessPlayerColor {Pelaajan väri:}
translate U LichessWhite {Valkoinen}
translate U LichessBlack {Musta}
translate U LichessGameModes {Pelitilat}
translate U LichessRated {Arvioitu}
translate U LichessCasual {Rento}
translate U LichessTokenRequired {Lichess API -tunnus vaaditaan.\n\nMaaliskuusta 2026 alkaen Lichess vaatii API-tunnuksen päästäkseen Opening Exploreriin. Kirjoita tunnuksesi yllä olevaan "Lichess API Token" -kenttään.\n\nVoit luoda tunnuksen osoitteessa: https://lichess.org/account/oauth/token}
translate U LichessPlayerRequired {Anna Lichess-käyttäjänimi Player-tietokantaan.}
translate U LichessQuerying {Kysellään Lichess Avaa Explorer...}
translate U LichessFailedQuery {Lichess Opening Explorerin kysely epäonnistui:\n%s}
translate U LichessPositionNotFound {Sijaintia ei löydy %s-tietokannasta.\n\nAPI palautti:\n%s}
translate U LichessResultsTitle {Lichess Opening Explorer - %s-tietokanta}
translate U LichessSummaryInfo {Yhteensä: %s peliä |  Valkoiset voitot: %s (%s%%) |  Tasapelit: %s (%s%%) |  Mustat voitot: %s (%s%%)}
translate U LichessNoGamesFound {Tähän paikkaan ei löytynyt pelejä.}
translate U LichessMoves {Siirtoja:}
translate U LichessColMove {Siirto}
translate U LichessColWhite {Valkoinen}
translate U LichessColDraws {Tasapeli}
translate U LichessColBlack {Musta}
translate U LichessColTotal {Kokonais}
translate U LichessColWinPct {Voittaa%}
translate U LichessColAvgRating {Keskimääräinen luokitus}
translate U LichessColECO {ECO}
translate U LichessColOpening {Avaaminen}
translate U LichessTopGamesTitle {Parhaat pelit:}
translate U LichessRecentGamesTitle {Viimeaikaiset pelit:}
translate U LichessColWinner {Voittaja}
translate U LichessColWhiteRating {W. Rating}
translate U LichessColBlackRating {B. Luokitus}
translate U LichessColDate {Päivämäärä}
translate U LichessLoadGameConfirm {Ladataanko peli %s vs %s (ID: %s) leikepohjaan?}
translate U LichessLoadGameTitle {Lataa peli}
translate U LichessFetchGameFailed {Pelin %s nouto epäonnistui:\n%s}
translate U LichessGameNotFound {Peliä %s ei löydy Lichessistä.}
translate U LichessImportFailed {Pelin tuonti epäonnistui:\n%s}
translate U LichessGameLoaded {Peli ladattiin leikekantaan onnistuneesti.}

# Lichess Puzzles
translate U LichessPuzzlesTitle {Lichess palapelit}
translate U LichessPuzzlesDailyTitle {Päivittäinen palapeli}
translate U LichessPuzzlesQuerying {Kysellään Lichess-pulmia...}
translate U LichessPuzzlesFailed {Lichess-pulmien kysely epäonnistui:\n%s}
translate U LichessPuzzlesParseError {Pulmatietojen jäsentäminen epäonnistui}
translate U LichessPuzzlesLoadError {Palapelin sijainnin lataaminen epäonnistui}
translate U LichessPuzzlesSolve {Sinun vuorosi! Löydä paras liike.}
translate U LichessPuzzlesCorrect {Hyvä liike!}
translate U LichessPuzzlesWrong {Se ei ole oikea liike - kokeile jotain muuta.}
translate U LichessPuzzlesBestMove {Paras liike!  Jatka...}
translate U LichessPuzzlesSolved {Palapeli ratkaistu! Onnittelut!}
translate U LichessPuzzlesPlaying {Ratkaistaan ​​arvoitusta...}
translate U LichessPuzzlesStop {Pysäytä}
translate U LichessPuzzlesNew {Uusi palapeli}
translate U LichessPuzzlesHint {Hanki vihje}
translate U LichessPuzzlesViewSolution {Näytä ratkaisu}
translate U LichessPuzzlesHintMsg {Katso kappaletta %s.}
translate U LichessPuzzlesSolutionMsg {Ratkaisu:\n%s}
translate U LichessPuzzlesDifficulty {Vaikeusaste:}
translate U LichessPuzzlesDiffEasiest {Helpoin}
translate U LichessPuzzlesDiffEasier {Helpompi}
translate U LichessPuzzlesDiffNormal {Keskitaso}
translate U LichessPuzzlesDiffHarder {Vaikeampi}
translate U LichessPuzzlesDiffHardest {Vaikein}
translate U LichessPuzzlesColor {Pelaa nimellä:}
translate U LichessPuzzlesNextColor {Seuraava palapelin väri:}
translate U LichessPuzzlesSideToMove {Sivu liikkumaan}
translate U LichessPuzzlesSolvedTitle {Palapeli ratkaistu!}
translate U LichessPuzzlesTheme {Teema:}
translate U LichessPuzzlesMix {Terve sekoitus}
translate U LichessPuzzlesId {Palapelin tunnus}
translate U LichessPuzzlesPlays {Toistetaan}
translate U LichessPuzzlesThemes {Teemat}
translate U LichessPuzzlesPerf {Tyyppi}
translate U LichessPuzzlesClock {Kello}
translate U LichessPuzzlesRated {Arvioitu}
translate U LichessPuzzlesGame {Peli}
translate U LichessPuzzlesNoNew {Näille asetuksille ei löytynyt uusia pulmia.\n\nKokeile vaihtaa teemaa, vaikeusastetta tai pulman väriä.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate U ObuilderTitle {Builderin avaaminen}
translate U ObuilderIntro {Lisää avoimeen peliin pöydän asennosta tärkeimmät opiskelulinjat. Pelitietokanta antaa liikkeet: omasi ovat ne, jotka vahvat pelaajat valitsevat, vastustajasi ne, jotka todennäköisesti tapaat. Lichess-pilven moottoriarvioinnit tarkistavat ne ja arvioivat, mihin kukin rivi päättyy. Pelissä jo olevat liikkeet pysyvät.}
translate U ObuilderRepertoire {Repertuaari}
translate U ObuilderLevel {Kattavuus}
translate U ObuilderLevelTip {Kuinka monta vastustajan vastausta tiedosto kattaa. Se ei valitse liikkeitäsi: vastustajasi keskimääräinen Elo ja tyyli valitsevat. Pikavalmistelut: muutama rivi katsottavaksi ennen peliä. Klubi: vastaukset tapasivat useimmiten. Turnaus: tiedosto opiskeluun ja pelaamiseen. Tietosanakirja: myös harvinaiset vastaukset. Jokainen vaihtoehto täyttää Lisäasetukset-kentät.}
translate U ObuilderLevelDesc_quick {Vain tärkeimmät vastaukset, katso ennen peliä: %s riviin asti, %s siirtyy syvälle}
translate U ObuilderLevelDesc_club {Vastaukset, joita tapaat useimmin: jopa %s riviä, %s siirtyy syvälle}
translate U ObuilderLevelDesc_tournament {Myös harvinaisemmat vastaukset, jotta harvat vastustajat voivat yllättää sinut: %s riviin asti, %s siirtyy syvälle}
translate U ObuilderLevelDesc_encyclopedic {Melkein kaikki mitä soitetaan, myös harvat vastaukset: %s riviin asti, %s siirtyy syvälle}
translate U ObuilderLevel_quick {Nopea valmistautuminen}
translate U ObuilderLevel_club {Club}
translate U ObuilderLevel_tournament {Turnaus}
translate U ObuilderLevel_encyclopedic {Tietosanakirja}
translate U ObuilderCustom {Mukautettu}
translate U ObuilderOppElo {Vastustajasi keskimääräinen Elo}
translate U ObuilderOppEloHelp {Tapaatko myös vahvempia pelaajia? Nosta kattavuutta, älä Eloa.}
translate U ObuilderOppEloTip {Odotettujen vastustajien keskimääräinen luokitus: yhden tapahtuman osalta kyseisen tapahtuman; muuten viime vuoden vastustajillasi. Se ratkaisee molemmat osapuolet. Heidän vastauksensa painotetaan vastustajien viimeaikaisiin peleihin 200 pisteen sisällä; mitä vähemmän niitä on, sitä enemmän koko tietokanta laskee. Vähintään tämän luokituksen omaavat pelaajat valitsevat siirtosi (2400:sta ylöspäin: vähintään 2400:sta, sen yläpuolella pelejä on liian vähän). Tiedosto kestää myös vahvempia vastustajia vastaan: he jättävät sen harvemmin kuin keskimääräiset. 0 = jokainen vastustaja.}
translate U ObuilderStyle {Liikkeiden tyyli}
translate U ObuilderStyle_main {Päälinjat}
translate U ObuilderStyleDesc_main {Liikkeet vahvat pelaajat pelaavat eniten}
translate U ObuilderStyleTip_main {Jokaisella siirrollasi se, jota pelattiin useimmin niissä peleissä, joissa puolesi on arvostettu vähintään vastustajasi Elo-luokitukseen (Advanced: Minimum Elo for my motions).}
translate U ObuilderStyle_trending {Trendaavat}
translate U ObuilderStyleDesc_trending {Mitkä vahvat pelaajat valitsevat eniten viime vuosina}
translate U ObuilderStyleTip_trending {Siirto, jolla on suurin osuus vahvojen pelaajien peleistä viime vuosina (Advanced: Recent years).}
translate U ObuilderStyle_sidelines {Sivulinjat}
translate U ObuilderStyleDesc_sidelines {Vähemmän pelatut mutta äänekkäät liikkeet: ne yllättävät vastustajan}
translate U ObuilderStyleTip_sidelines {2-15 % peleistä siirto, joka on vähintään yhtä hyvä kuin pääsiirto: pilviarvioinnilla (0,3 sisällä parhaasta) kun sellainen on, muuten vihreä tai ! /!? kirjasiirto, muuten pelien lukumäärän mukaan korjattu pistemäärä ja yhtä korkea suorituskyky.}
translate U ObuilderStyle_sharp {Terävä}
translate U ObuilderStyleDesc_sharp {Monimutkaiset asennot ja ratkaisevat tulokset}
translate U ObuilderStyleTip_sharp {Harvat tasapelit ja vähintään 45 % pisteet; vastakkaisille siipeille linnoitetut kuninkaat katsovat sen hyväksi.}
translate U ObuilderStyle_gambits {Gambitit}
translate U ObuilderStyleDesc_gambits {Aineistoa aloitteellisuuteen ja kehittämiseen}
translate U ObuilderStyleTip_gambits {Pelatuimmalla jatkolla puolellasi on vähintään pelinappula muutaman puoliliikkeen sisällä; sen on silti oltava vähintään 42 % ja pilviarvioinnin mukaan se ei saa olla huonompi kuin noin -0,7.}
translate U ObuilderStyle_solid {Kiinteä}
translate U ObuilderStyleDesc_solid {Hiljaiset positiot, vaihdot ja pieni riski}
translate U ObuilderStyleTip_solid {Monet tasapelit, vähintään 48 % pisteet ja nappulat vaihdettu muutaman puoliliikkeen sisällä.}
translate U ObuilderStyleFallback {Asemissa %s tyyli ei löytänyt liikettä: siellä käytettiin päärivejä.}
translate U ObuilderSources {Lähteet}
translate U ObuilderDatabase {Viitetietokanta}
translate U ObuilderDatabaseTip {Pelit, joista tilastot tulevat. Ensimmäiseksi valitaan avoimen Tree-ikkunan tietokanta.}
translate U ObuilderDatabaseHelp {Olennaista: jokainen liike ja prosenttiosuus tulee sen peleistä. Mitä isompi ja uudempi, sen parempi.}
translate U ObuilderBook {Kirja}
translate U ObuilderBookTip {OpenBook Rich (.obr) -kirja arvioi liikkeet: punainen ja ? / ?! niitä ei koskaan valita, vihreä ja ! /!? ne lasketaan Sidelinesin ääniksi. Mikä tahansa kirja, myös Polyglot (.bin), antaa viimeisen siirtosi riville, jossa tietokannassa ei ole pelejä.}
translate U ObuilderNoBook {Ei kirjaa}
translate U ObuilderOtherBook {Muut...}
translate U ObuilderNoBookHint {Pelit ja pilviarviointi ratkaisevat yksin. Best on ChessBase .ctg -kirja, joka merkitsee hyvät ja huonot liikkeet (Työkalut: Muunna CTG OBR:ksi); ilman sitä Elo2400.bin tulee ohjelman mukana.}
translate U ObuilderObrHint {Liikkeet, jotka se merkitsee huonoiksi, ei koskaan valita, ne, jotka se merkitsee hyviksi, lasketaan terveiksi sivulinjoiksi.}
translate U ObuilderBinHint {Lopettaa rivin, jossa tietokannassa ei ole pelejä: Elo2400.bin yli 2400 pelaajan valituksella. Best on ChessBase .ctg -kirja, joka merkitsee myös hyvät ja huonot liikkeet: Työkalut: Muunna CTG OBR:ksi.}
translate U ObuilderBookMove {kirja}
translate U ObuilderCloudEval {Lichess pilviarviointi}
translate U ObuilderCloudEvalHelp {Moottorin mielipide Sidelinesista, Gambiteista ja jokaisen rivin lopusta. Asemat (FEN) lähetetään osoitteeseen lichess.org.}
translate U ObuilderCloudEvalTip {Ilmainen ja ilman tiliä. Käytetään Sidelinesin ja Gambitsin laatuun, arviointisymboli jokaisen rivin lopussa ja viimeinen siirtosi, jossa tietokannassa ei ole pelejä. Syvät asennot puuttuvat usein; ilman verkkoa tiedosto rakennetaan joka tapauksessa.}
translate U ObuilderEvalDown {Lichess ei vastannut: tiedosto luotiin ilman pilviarviointia.}
translate U ObuilderEvalMove {pilviarviointi}
translate U ObuilderReplyStats {Kirjoita, kuinka usein kukin vastaus toistetaan}
translate U ObuilderReplyStatsHelp {Vain silloin, kun vastustajalla on useampi kuin yksi vastaus, esimerkiksi: 3.Bc4 {Nf6 52%, Bc5 43% (52919 peliä)}}
translate U ObuilderReplyStatsTip {Kommentti ennen vastauksia kertoo yhdellä silmäyksellä, kuinka usein kutakin toistetaan. Numerot ovat koko tietokannan luvut rakennuspäivänä, kuten Puu-ikkunassa; järjestys on rivien järjestys, ensin vastaukset todennäköisimmin tänään vastustajiltasi (katso heidän Elonsa): se, joka on ohittanut aiemmin pelatun vastauksen, sanoo "äskettäin ennen". Kytke se pois päältä saadaksesi selkeämmän merkinnän, esimerkiksi jos tiedosto menee maskiin.}
translate U ObuilderAdvanced {Edistynyt}
translate U ObuilderOpt_pCutoff {Todennäköisyyskynnys}
translate U ObuilderOptHelp_pCutoff {Vastustajan vastaus otetaan mukaan vain, jos vähintään tämä osuus peleistä lähtöpaikasta saavuttaa sen. Alempi = suurempi tiedosto.}
translate U ObuilderOptTip_pCutoff {Osuus laskee vain vastustajan valinnat: omat liikkeesi eivät vähennä sitä. Quick prep arvo antaa muutaman lyhyen rivin, Turnaus on turnauspelaajan tiedosto.}
translate U ObuilderOpt_minGames {Minimi pelit}
translate U ObuilderOptHelp_minGames {Harvemmissa peleissä pelattu vastaus ei tule sisään: liian harva erottaakseen tapansa sattumasta.}
translate U ObuilderOptTip_minGames {Laskettu koko viitetietokantaan. Eniten pelattu vastaus on poikkeus: linja jatkuu sen kanssa siirtojesi vähimmäispeleihin asti.}
translate U ObuilderOpt_minGamesMine {Minimipelit liikkeihisi}
translate U ObuilderOptHelp_minGamesMine {Yksi siirroistasi on ehdokas vain, jos vahvat pelaajat ovat pelanneet sen vähintään näin monta kertaa. Jos pelejä on vähemmän, rivi pysähtyy.}
translate U ObuilderOptTip_minGamesMine {Jos vahvojen pelaajien pelien joukossa mikään liike ei saavuta sitä, käytetään kaikkia tietokannan pelejä.}
translate U ObuilderOpt_maxPly {Suurin syvyys}
translate U ObuilderOptHelp_maxPly {Puoliliikkeitä lähtöasennon yli.}
translate U ObuilderOptTip_maxPly {Linja, joka pysähtyy vuorollasi, saa silti liikkeesi lopussa.}
translate U ObuilderOpt_maxLines {Maksimi rivit}
translate U ObuilderOptHelp_maxLines {Rivien lukumäärän yläraja: todennäköisimmät säilytetään.}
translate U ObuilderOptTip_maxLines {Siimat kasvatetaan ensin todennäköisimmästä paikasta, joten korkki leikkaa harvinaisimmat missä ne ovatkin.}
translate U ObuilderOpt_maxReplies {Vastaukset paikkakohtaisesti}
translate U ObuilderOptHelp_maxReplies {Kuinka monta vastustajaa vastaa korkeintaan kustakin paikasta.}
translate U ObuilderOptTip_maxReplies {Eniten pelatut vastaukset tulevat ensin.}
translate U ObuilderOpt_myAlternatives {Sinun vaihtoehtosi}
translate U ObuilderOptHelp_myAlternatives {Toinen vaihtoehto puolellesi pääliikkeesi vieressä.}
translate U ObuilderOptTip_myAlternatives {0 = vain yksi liike. Vaihtoehto alkaa kertomalla sen todennäköisyys alla olevalla painolla, joten sen rivit ovat lyhyempiä.}
translate U ObuilderOpt_altFactor {Vaihtoehtojen paino}
translate U ObuilderOptHelp_altFactor {Välillä 0 ja 1: mitä alempi, sitä lyhyemmät rivit toisessa valinnassasi ovat.}
translate U ObuilderOptTip_altFactor {Vaihtoehtoinen todennäköisyys on aseman todennäköisyys kertaa tämä paino.}
translate U ObuilderOpt_theoryElo {Minimi Elo liikkeilleni}
translate U ObuilderOptHelp_theoryElo {Liikkesi poimitaan vähintään tämän arvosanan saaneiden pelaajien peleistä. 0 = vastustajasi Elo.}
translate U ObuilderOptTip_theoryElo {0:lla se seuraa vastustajasi keskimääräistä Eloa 2400 asti. Kirjoita luku oppiaksesi vahvemmilta pelaajilta kuin tapaamasi pelaajat.}
translate U ObuilderOpt_trendYears {Viime vuodet}
translate U ObuilderOptHelp_trendYears {Kuinka monta viime vuotta lasketaan ajankohtaiseksi, vastustajan vastauksille ja Trendit-tyylille.}
translate U ObuilderOptTip_trendYears {Kuluvasta vuodesta taaksepäin laskettu. Muoti muuttuu: kaksikymmentä vuotta sitten yleistä vastausta tuskin kohdataan nykyään.}
translate U ObuilderOpt_modelGames {Malli pelejä}
translate U ObuilderOptHelp_modelGames {Päättää jokaisen rivin peliin, josta voi oppia ja jonka voitat puolellasi (tasapeli, jossa voitto ei ole paljoakaan arvoinen).}
translate U ObuilderOptTip_modelGames {Ensisijaisia ​​ovat vahvoja pelaajia, ennen kaikkea sinun puolellasi ja vastustajaa vastaan, joka ei ole paljon heikompi, ja viime vuodet. Menetettyä peliä ei koskaan näytetä.}
translate U ObuilderOpt_extendMain {Jatka rivejä}
translate U ObuilderOptHelp_extendMain {Kynnyksen alapuolella rivi jatkuu eniten toistetulla vastauksella pysähtymisen sijaan.}
translate U ObuilderOpt_extendFloor {Kuinka pitkälle linjat jatkuvat}
translate U ObuilderOptHelp_extendFloor {Viiva jatkuu kynnyksen alapuolella, kun sen todennäköisyys on vähintään tämä osuus kynnysarvosta.}
translate U ObuilderOptTip_extendFloor {Harvinaiset rivit alkavat lähempänä sitä ja päättyvät aikaisemmin kuin päälinjat. Korkeampi = lyhyemmät viivat; 0 = enimmäissyvyyteen asti.}
translate U ObuilderOptTip_extendMain {Kynnys määrittää sitten, mihin tiedosto haarautuu; linjat jatkuvat jonkin aikaa, sitä todennäköisempiä ne ovat.}
translate U ObuilderCriticals {Lisää harvinaisia ​​mutta vaarallisia vastauksia}
translate U ObuilderCriticalsHelp {Vangitsee, liikuttaa luonnollista vastaustasi, jota ei käsittele, virheistä rangaista: lyhyt viiva, jossa on merkintä "Tricky" tai "Mistake"}
translate U ObuilderCriticalsTip {Loukku (joka pelaa sitä saa yli pistemäärän), vastaus, jossa luonnollinen vastauksesi epäonnistuu, vastaus, jossa on vain yksi hyvä vastaus, tai rankaisemisen arvoinen virhe (nopea, ei ilmeinen voitto tai terävä asema). Kaksi viimeistä tarvitsevat pilviarvioinnin.}
translate U ObuilderCritTrap {Hankala: sen pelaajat tekevät %s Elon arvosanansa korkeammat}
translate U ObuilderCritNatural {Hankala: luonnollinen %s saa %s%%, %s %s%%}
translate U ObuilderCritOnly {Hankala: vain %s pätee}
translate U ObuilderCritError {Virhe: rankaise siitä (%s)}
translate U ObuilderRareLevel {Harvinainen tasollasi: %s%% viimeaikaisista peleistä %s-%s, %s%% kaikista peleistä}
translate U ObuilderRareNow {Nyt harvinaista: %s%% viimeaikaisista peleistä, %s%% kaikista peleistä}
translate U ObuilderStyled {Tyyli: %s}
translate U ObuilderRefMain {Päälinjat: %s%%, %s pelit}
translate U ObuilderRefBest {Moottorin paras: %s, %s ennen seuraavaa siirtoa syvyydessä %s}
translate U ObuilderRefOtb {Paras yli laudan: pisteitä %s%% enemmän kuin pelaajien arviot ennustavat verrattuna muihin liikkeisiin (%s pelit)}
translate U ObuilderBuild {Rakentaa}
translate U ObuilderSearching {Haetaan tietokannasta...}
translate U ObuilderProgress {Asemat: %s, rivit: %s}
translate U ObuilderCancelled {Peruutettu: peliin ei lisätty mitään}
translate U ObuilderMoved {Lauta vaihtui rakentamisen aikana: peliin ei lisätty mitään}
translate U ObuilderSummary {Nyt pelissä: %s riviä, %s siirtoa, %s puoliliikettä syvälle}
translate U ObuilderFromStart {Lähtöasennosta}
translate U ObuilderGames {%s pelit}
translate U ObuilderAhead {äskettäin ennen %s}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate U WoodpeckerTitle {Tikka-menetelmä}
translate U WoodpeckerColName {Sarja}
translate U WoodpeckerColExercises {Harjoitukset}
translate U WoodpeckerColCycle {Kierrä}
translate U WoodpeckerColProgress {Tämä sykli}
translate U WoodpeckerColLast {Viimeinen istunto}
translate U WoodpeckerColDays {päivää}
translate U WoodpeckerColTime {Ratkaisuaika}
translate U WoodpeckerColResults {ratkaistu/epäonnistunut}
translate U WoodpeckerColPct {Pisteet}
translate U WoodpeckerColDate {Päivämäärä}
translate U WoodpeckerColDuration {Kesto}
translate U WoodpeckerColPoints {Pisteet}
translate U WoodpeckerNew {Uusi setti...}
translate U WoodpeckerOpenDatabase {Avaa Puzzle-tietokanta}
translate U WoodpeckerTrain {Kouluttaa}
translate U WoodpeckerEvaluate {Arvioida...}
translate U WoodpeckerStats {Tilastot}
translate U WoodpeckerDelete {Poistaa}
translate U WoodpeckerContinue {Jatka (Enter)}
translate U WoodpeckerSessionOptions {Istunto}
translate U WoodpeckerAutoPause {Tauko jokaisen harjoituksen jälkeen}
translate U WoodpeckerNoIdlePause {Älä pidä taukoa tyhjäkäynnillä (kello käy jatkuvasti)}
translate U WoodpeckerPausedAfter {Tauko harjoituksen jälkeen. Siirry ratkaisun läpi ja paina sitten Jatka (Enter).}
translate U WoodpeckerPause {Tauko}
translate U WoodpeckerResume {Jatkaa}
translate U WoodpeckerEnd {Lopeta istunto}
translate U WoodpeckerNoSets {Ei vielä asetettuja: paina Uusi sarja aloittaaksesi Scidin mukana tulevilla pulmilla, ladataksesi lisää Lichess:sta tai käyttääksesi PGN-kirjaa.}
translate U WoodpeckerUnrated {%d / %d harjoituksista ei ole ! / !! pisteet: arvioi sarja ansaitaksesi nämä bonukset (myös aikaisemmat istunnot pisteytetään uudelleen).}
translate U WoodpeckerCycleOver {Jakso %d on valmis. Lepää %s asti, sitten alkaa seuraava sykli puolet päivistä.}
translate U WoodpeckerCycleLine {Jakso %d: %d/%d valmis, %d päivää suunniteltu, määräaika %s.}
translate U WoodpeckerQuotaLine {Tänään: %d / %d harjoitukset.}
translate U WoodpeckerQuotaRaised {Olet hieman jäljessä: tämän päivän tavoite on %d %d sijaan.}
translate U WoodpeckerDeadlineMoved {Tauon jälkeen määräaika siirtyi %d päivällä %s:iin; päivittäinen tavoite on %d.}
translate U WoodpeckerOverStretch {Jakso on saavuttanut kaksinkertaisen pituuden: määräaika on %s ja päivätavoite on %d.}
translate U WoodpeckerDeleteAsk {Poistetaanko joukko "%s" tietokantansa ja tilastoineen?}
translate U WoodpeckerNewTitle {Uusi Woodpecker setti}
translate U WoodpeckerName {Nimi}
translate U WoodpeckerFromLichess {Palapelit käyttäjältä Lichess}
translate U WoodpeckerFromPuzzles {Scidin mukana tulevat palapelit (arvostetut Lichess-pulmat)}
translate U WoodpeckerAdvanced {Edistynyt}
translate U WoodpeckerUseLichess {Hanki pulmia Lichess:sta mukana tulevien sarjojen sijaan}
translate U WoodpeckerPicking {Palapelien valinta...}
translate U WoodpeckerShortAsk {Vain %d -lta %d pyydetyt palapelit jätetään tasollesi Scidiin sisältyvien joukossa.

Lataa toinen %d Lichessiltä?

Ei: sarja luodaan löydetyistä arvoimista.}
translate U WoodpeckerNoPuzzles {Tälle tasolle, teemalle ja puolelle ei jää palapeliä.}
translate U WoodpeckerCount {Harjoitukset}
translate U WoodpeckerDifficulty {Vaikeus}
translate U WoodpeckerTheme {Teema}
translate U WoodpeckerThemeMix {Sekoitettu (suositus)}
translate U WoodpeckerColor {Sivu}
translate U WoodpeckerColor_both {Molemmat}
translate U WoodpeckerColor_white {Valkoinen}
translate U WoodpeckerColor_black {Musta}
translate U WoodpeckerToken {Lichess merkki}
translate U WoodpeckerFromFile {PGN- tai Scid-tietokanta (esim. kirja)}
translate U WoodpeckerFileHelp {Jokaisesta asetuspaikalta alkavasta pelistä tulee harjoitus: sen päälinja on ratkaisu, muunnelmat jätetään huomiotta. kirjoittajan! ja!! pidetään.}
translate U WoodpeckerDays1 {Ensimmäinen sykli (päiviä)}
translate U WoodpeckerRestDays {Lepo syklien välillä (päiviä)}
translate U WoodpeckerDaysHelp {Jokainen myöhempi sykli saa puolet edellisen päivän päivistä: tavoitteena on puolittaa jokaisen syklin ratkaisuaika.}
translate U WoodpeckerLoad {Noin %d harjoitusta päivässä %d päivän ajan.}
translate U WoodpeckerLoadOneDay {Kaikki %d harjoitukset yhdessä päivässä.}
translate U WoodpeckerLoadLeft {Noin %d harjoituksia päivässä %d päivää jäljellä.}
translate U WoodpeckerCircle {Sisäpiiri...}
translate U WoodpeckerCircleTitle {Sisäpiiri}
translate U WoodpeckerCircleIntro {Eikö aika riitä koko setille? Säilytä vain sen ensimmäiset harjoitukset: niistä tulee kiertosi, ja voit toistaa niin usein kuin haluat tavallisten lepopäivien ja tilastojen mukaan. Mitään ei poisteta: muut harjoitukset odottavat, kunnes päätät, mitä niillä tehdään.}
translate U WoodpeckerCircleSize {Harjoituksia ympyrässä}
translate U WoodpeckerCircleOf {/ %d}
translate U WoodpeckerCircleDaysLeft {Päiviä jäljellä syklistä %d}
translate U WoodpeckerCircleDaysNext {Päivät syklille %d}
translate U WoodpeckerCircleRest {Muut %d harjoitukset:}
translate U WoodpeckerCircleKeep {Pidä ne lukittuna tähän sarjaan}
translate U WoodpeckerCircleMove {Siirrä ne uuteen joukkoon nyt}
translate U WoodpeckerCircleGive {Anna ne takaisin mukana toimitettujen pulmien pariin}
translate U WoodpeckerCircleKeepHelp {Suositeltava. He pysyvät setissä heidän kanssaan! ja!! ja jäävät syklien ulkopuolelle. Avaa ne myöhemmin Inner circle...:lla: ne tulevat sitten ympyrän jälkeen.}
translate U WoodpeckerCircleMoveHelp {Heistä tulee oma sarja, joka koulutetaan oman aikataulunsa mukaisesti; tämä sarja säilyttää vain ympyrän.}
translate U WoodpeckerCircleGiveHelp {He jättävät tämän sarjan lopullisesti, ja uusi sarja voi piirtää heidät uudelleen. Niitä koskevat tilastosi pysyvät.}
translate U WoodpeckerCircleOpenNow {Tämä sykli päättää ympyrän ja jatkaa sitten %d avatuilla harjoituksilla. Jokainen myöhempi sykli säilyttää tämän järjestyksen: ympyrä ensin, sitten muut.}
translate U WoodpeckerCircleOpenNext {Syklistä %d jokaisessa syklissä on kaikki %d harjoitukset: ensin ympyrä, sitten avatut.}
translate U WoodpeckerCircleNewName {Uuden sarjan nimi}
translate U WoodpeckerCircleStart {Aloita ympyrä}
translate U WoodpeckerCircleState {Tämä sarja harjoittelee sisäympyrää: ensimmäiset %d harjoitukset. Muut %d on lukittu. Mitä heille pitäisi tapahtua?}
translate U WoodpeckerCircleOpenHere {Avaa ne tässä sarjassa ympyrän jälkeen}
translate U WoodpeckerCircleOpenMove {Siirrä ne uuteen joukkoon}
translate U WoodpeckerCircleOpenGive {Anna ne takaisin mukana toimitettujen pulmien pariin}
translate U WoodpeckerCircleOpen {Avata}
translate U WoodpeckerCircleGiveAsk {Antaa %d harjoitukset takaisin mukana oleviin pulmiin? He jättävät tämän sarjan lopullisesti (tilastot pysyvät), ja uusi joukko voi piirtää heidät uudelleen.}
translate U WoodpeckerCirclePart {%s, osa 2}
translate U WoodpeckerCircleNote {Sisäpiiri: harjoittelet ensimmäiset %d harjoitukset; %d lisää on lukittu (Sisäpiiri... avataksesi ne).}
translate U WoodpeckerCircleNone {Tässä syklissä on liian vähän harjoituksia sisäympyrään.}
translate U WoodpeckerCircleMoved {%d harjoitukset siirretty uuteen sarjaan "%s".}
translate U WoodpeckerDanger {Vaaravyöhyke}
translate U WoodpeckerReset {Nollaa tilastot...}
translate U WoodpeckerResetTitle {Nollaa tilastot}
translate U WoodpeckerResetAsk {Aloita"%s" jälleen syklistä 1, ikään kuin se olisi uusi?

Tilastot tähän mennessä (%d pelatut harjoitukset) arkistoidaan sarjan kansioon, ei poisteta: "Palauta tilastot" tuo ne takaisin. Harjoitukset ja niiden ! ja!! pysy sellaisina kuin ovat. Sisäympyrä poistetaan, joten sykli on taas koko sarja.}
translate U WoodpeckerResetDo {Nollaa}
translate U WoodpeckerRestore {Palauta %s tilastot...}
translate U WoodpeckerRestoreAsk {Tuodaanko %s sivuun jätetyt tilastot?}
translate U WoodpeckerRestoreSwap {Nykyiset (%d pelatut harjoitukset) laitetaan syrjään paikoilleen, jotta voit vaihtaa takaisin.}
translate U WoodpeckerCreate {Luoda}
translate U WoodpeckerBadNumber {Ei kelvollinen numero: %s}
translate U WoodpeckerNoDifficulty {Valitse vähintään yksi vaikeusaste ja useita harjoituksia.}
translate U WoodpeckerDownloading {Ladataan pulmia osoitteesta Lichess...}
translate U WoodpeckerBuilding {Sarjan tietokannan rakentaminen...}
translate U WoodpeckerCreateFailed {Joukkoa ei voitu luoda:
%s}
translate U WoodpeckerCreated {Sarja luotu: %d harjoituksia.}
translate U WoodpeckerFewer {Lichess antoi %d pyydetyistä %d arvoimista.}
translate U WoodpeckerNoFile {Ei voi lukea %s}
translate U WoodpeckerSkipped {%d pelit ohitettiin (ei asetusasentoa tai ei liikkeitä).}
translate U WoodpeckerMarksIncluded {Avain liikkuu! ja!! on jo merkitty, joten voit aloittaa. Voit silti arvioida sarjaa omalla moottorillasi sen valikosta.}
translate U WoodpeckerEvalRecommended {Arvioi se nyt arvostelun avulla? Vahva suositus: se merkitsee avaimen liikkeet ! ja !!, jotka ansaitsevat bonuspisteitä. Se kestää noin sekunnin per harjoitus ja voidaan tehdä myös myöhemmin.}
translate U WoodpeckerLevel_easiest {Helpoin}
translate U WoodpeckerLevel_easier {Helpompi}
translate U WoodpeckerLevel_normal {Normaali}
translate U WoodpeckerLevel_harder {Kovempi}
translate U WoodpeckerLevel_hardest {Vaikein}
translate U WoodpeckerEvalBusy {Arviointi on jo käynnissä.}
translate U WoodpeckerSomeAnnotated {Huomautukset ovat jo olemassa %d / %d harjoitukset. Täydennetäänkö muut arvostelulla vai korvataanko kaikki arvostelulla?}
translate U WoodpeckerComplete {Täydennä arvostelu}
translate U WoodpeckerOverwrite {Korvaa arvostelu}
translate U WoodpeckerAllAnnotated {Kaikki %d harjoitukset on jo merkitty, joten tarkistus on valinnainen. Korvaako kirjoittajan merkit arvostelun arvoilla?}
translate U WoodpeckerKeep {Säilytä merkinnät}
translate U WoodpeckerEvaluating {Arvioidaan sarjaa...}
translate U WoodpeckerEvalPhase_deep {Arvio: ratkaisujen etsiminen}
translate U WoodpeckerEvalPhase_shallow {Tarkista: mitkä liikkeet ovat ilmeisiä}
translate U WoodpeckerEvalPhase_write {Merkkien kirjoittaminen}
translate U WoodpeckerEvalDone {Arviointi tehty: %d harjoitukset; %d liikkeet merkitty! ja %d merkitty!!, ulos %d liikkuu löytääkseen.}
translate U WoodpeckerNoEngine {UCI-moottoria ei ole määritetty (Työkalut > Moottorit).}
translate U WoodpeckerEvalAsk {Arvioida %d harjoitukset tällä moottorilla:}
translate U WoodpeckerOtherMode {Toinen harjoitus tai peli on laudan käyttö.}
translate U WoodpeckerDatabaseBusy {Sarjan tietokantaa ei voi lukea, kun toinen peli tai harjoitus käyttää lautaa. Viimeistele ja yritä sitten uudelleen.}
translate U WoodpeckerDatabaseUnsaved {Sarjan tietokannassa on tallentamattomia muutoksia. Tallenna tai hävitä ne ennen kuin jatkat.}
translate U WoodpeckerNoSlot {Ei vapaata tietokantapaikkaa istunnolle: sulje tietokanta ja yritä uudelleen.
(%s)}
translate U WoodpeckerRestAsk {Lepopäivät päättyvät %s. Aloitetaanko sykli %d kuitenkin?}
translate U WoodpeckerUnratedShort {%d harjoituksia ei arvioida: siellä vain rivi laskee.}
translate U WoodpeckerRes1 {ratkaistu}
translate U WoodpeckerRes2 {epäonnistunut}
translate U WoodpeckerPaceHead {Keskimäärin}
translate U WoodpeckerPacePer {harjoitusta kohti}
translate U WoodpeckerPaceTarget {kohde %s s}
translate U WoodpeckerCardStreak {Viiva}
translate U WoodpeckerCardPoints {Pisteet}
translate U WoodpeckerCardDeadline {Määräaika}
translate U WoodpeckerStreakSub {puhdistaa peräkkäin}
translate U WoodpeckerPointsSub {mahdollisista}
translate U WoodpeckerDaysLeft {päivää jäljellä}
translate U WoodpeckerExercise {Käyttää %d / %d}
translate U WoodpeckerWhiteToMove {Valkoinen liikkua}
translate U WoodpeckerBlackToMove {Musta liikkua}
translate U WoodpeckerYourMove {Sinun siirtosi.}
translate U WoodpeckerSolved {Ratkaistu!}
translate U WoodpeckerFailed {Epäonnistui.}
translate U WoodpeckerPoints {+%s / %s}
translate U WoodpeckerNoMarks {(ei arvioitu: ei ! / !! bonus vielä)}
translate U WoodpeckerQuotaDone {Tämän päivän tavoite saavutettu! Jatka tai lopeta istunto.}
translate U WoodpeckerSolutionShown {Selaa ratkaisun läpi taululla tai kortilla ja paina sitten Enter.}
translate U WoodpeckerPaused {Keskeytetty.}
translate U WoodpeckerAutoPaused {Keskeytetty: ei liikettä kahteen minuuttiin. Poissaoloaikaa ei lasketa.}
translate U WoodpeckerSessionOver {Istunto ohi}
translate U WoodpeckerCycleComplete {Kierros %d valmis!}
translate U WoodpeckerSumDate {Päivämäärä}
translate U WoodpeckerSumDuration {Kesto}
translate U WoodpeckerSumExercises {Harjoitukset suoritettu}
translate U WoodpeckerSumPoints {%s / %s pisteitä}
translate U WoodpeckerSumAvg {Keskiarvo per harjoitus}
translate U WoodpeckerSumQuota {Tämän päivän tavoite}
translate U WoodpeckerSumCompare {Edelliseen sykliin verrattuna: %d nopeampi, %d hitaampi, %d virheet korjattu, %d uusia virheitä.}
translate U WoodpeckerSumReview {Tarkasteltavaksi: harjoitukset %s}
translate U WoodpeckerCyclesTitle {Pyörät}
translate U WoodpeckerSessionsTitle {Istunnot}
translate U WoodpeckerStatsNote {Pisteet käyttävät arviointipisteitä %d. Aiemmat istunnot pisteytetään uudelleen samoilla pisteillä, joten jaksot vertautuvat reilusti.}
translate U WoodpeckerNoData {Ei kiertoa vielä}
translate U WoodpeckerChartLegend {palkit: ratkaisuaika katkoviivalla: tavoite (edellinen jakso puolitettu)}
translate U WoodpeckerTagline {Ratkaise sama sarja uudestaan ​​ja uudestaan, joka kerta nopeammin.}
translate U WoodpeckerExit {Poistu istunnosta}
translate U WoodpeckerMore {Lisää harjoituksia}
translate U WoodpeckerToday {Tänään}
translate U WoodpeckerCycleShort {Kierrä %d}
translate U WoodpeckerDaysPlanned {%d päivää suunniteltu}
translate U WoodpeckerExercisesShort {harjoitukset}
translate U WoodpeckerDeadline {määräaika %s}
translate U WoodpeckerHidden {Ratkaisu näkyy täällä.}
translate U WoodpeckerSumCycle {Kierrä}
translate U WoodpeckerTokenSave {Tallenna ja tarkista}
translate U WoodpeckerTokenCreate {Luo tunnus (laajuuspalapeli: lue)}
translate U WoodpeckerTokenOk {✓ Token toimii: %s.}
translate U WoodpeckerTokenRating {Palapelin arvosana %s.}
translate U WoodpeckerTokenNoScope {Tästä tunnuksesta puuttuu arvoitus: lue laajuus: luo sellainen yllä olevan linkin avulla.}
translate U WoodpeckerTokenInvalid {Lichess ei tunne tätä merkkiä.}
translate U WoodpeckerTokenUnchecked {Tunnusta ei voitu tarkistaa (ei yhteyttä?). Sitä käytetään sellaisenaan.}
translate U WoodpeckerTokenChecking {Tarkistetaan merkkiä...}
translate U WoodpeckerTokenMissing {Ei merkkiä? Se toimii myös yllä annetulla arvoitusarvolla (Lichess profiili, Palapelit). Lataus on hitaampaa ja Lichess:lla ratkaistut pulmat saattavat ilmaantua; tokenilla se on nopeampi.}
translate U WoodpeckerPreset_automatic {Automaattinen (helppo)}
translate U WoodpeckerPreset_standard {Vakio (suositus)}
translate U WoodpeckerPreset_challenge {Haastava}
translate U WoodpeckerPreset_tough {Kova (enimmäkseen tasosi yläpuolella)}
translate U WoodpeckerPreset_custom {Mukautettu...}
translate U WoodpeckerPresetHelp_automatic {Enimmäkseen yksinkertaisia ​​taktiikoita, nähdä ne kerralla: kirjan ensimmäinen tavoite.}
translate U WoodpeckerPresetHelp_standard {Neljänneksen helpompaa, suurin osa tasostasi, muutama vaikeampi – kirjan Helppo- ja Keskitason osien osuus.}
translate U WoodpeckerPresetHelp_challenge {Tasosi ympärillä ja sen yläpuolella vahvoille pelaajille (kuten kirjan Advanced-osio).}
translate U WoodpeckerPresetHelp_tough {Useimmiten selvästi tasosi yläpuolella vahvoille pelaajille, jotka haluavat venytellä.}
translate U WoodpeckerPresetHelp_custom {Valitse itse kunkin Lichess-tason osuus.}
translate U WoodpeckerPresetRating {Tasot ovat suhteessa Lichess arvoitukseen (%s).}
translate U WoodpeckerPresetNoRating {Tasot ovat suhteessa Lichess arvoitukseen.}
translate U WoodpeckerRatingAsk {Arvosanasi Lichess}
translate U WoodpeckerBadRating {Anna Lichess-arvosanasi (400-3200): se on Lichess-profiilissasi Palapelit-kohdassa.}
translate U WoodpeckerPresetStated {Tasot ovat suhteessa antamaasi arvosanaan (%s).}
translate U WoodpeckerDataDir {Woodpecker Method -tietokansio (tyhjä: Scidin oma)}
translate U WoodpeckerNoDataDir {Woodpecker-tietokansiota ei löydy:\n%s\n\nOnko asema kytketty? Kansio asetetaan kohdassa Asetukset > Resurssit.}
translate U WoodpeckerDataDirMove {%d Tikkajoukot ovat edellisessä tietokansiossa:\n%s\n\nSiirretäänkö ne uuteen?\n%s\n\nEi: uusi kansio alkaa tyhjänä ja sarjat pysyvät paikoillaan.}
translate U WoodpeckerDataDirHasSets {Uudessa tietokansiossa on jo %d sarjaa (synkronoitu toisesta tietokoneesta?):\n%s\n\nScid käyttää niitä. Edellisen kansion joukot pysyvät:\n%s}

# Board screenshot
menuText U ToolsScreenshot "Board Screenshot" 0 \
  {Tallenna nykyinen taulun sijainti PNG-kuvana}
translate U ScreenshotTitle {Board Screenshot}
translate U ScreenshotFileType {PNG-kuvat}
translate U ScreenshotOverwrite {Samanniminen tiedosto on jo olemassa. Korvaako se?}
translate U ScreenshotError {Kuvakaappausta ei voitu tallentaa.}
translate U ScreenshotSaved {Taustakuva tallennettu:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText U ToolsPublishLichessStudy "Julkaise nykyinen peli Lichess-tutkimukselle..." 0 \
  {Julkaise nykyinen peli uutena lukuna Lichess-tutkimuksessasi}
translate U LichessStudyTitle {Julkaise Lichess-tutkimuksessa}
translate U LichessStudyToPublish {Julkaistaan: %s (yksi luku per peli)}
translate U LichessStudyToken {Lichess tunnus:}
translate U LichessStudyCreateToken {Luo tunnus (laajuudet study:read ja study:write)}
translate U LichessStudySearch {Hae tutkimusta:}
translate U LichessStudyChapterSettings {Kappaleen asetukset}
translate U LichessStudyOrientation {Suunta:}
translate U LichessStudyOrientationAuto {Automaattinen}
translate U LichessStudyAnalysisMode {Analyysitila:}
translate U LichessStudyModeNormal {Normaali analyysi}
translate U LichessStudyModeConceal {Piilota seuraavat liikkeet}
translate U LichessStudyModePractice {Harjoittele tietokoneen kanssa}
translate U LichessStudyModeGamebook {Interaktiivinen oppitunti}
translate U LichessStudyCreateNew {Tai luo uusi tutkimus}
translate U LichessStudyName {Nimi:}
translate U LichessStudyVisibility {Näkyvyys:}
translate U LichessStudyVisPrivate {Yksityinen}
translate U LichessStudyVisUnlisted {Piilotettu}
translate U LichessStudyVisPublic {Julkinen}
translate U LichessStudyCreateAndPublish {Luo ja julkaise}
translate U LichessStudyAddByLink {Tutkimus, johon osallistut (linkki):}
translate U LichessStudyUnnamed {Tutkimus %s}
translate U LichessStudyAddButton {Lisätä}
translate U LichessStudyReload {Lataa luettelo uudelleen}
translate U LichessStudyPublishButton {Julkaista}
translate U LichessStudyPublishGames {Julkaise Lichess-tutkimuksessa (%s)...}
translate U LichessStudyAddedByLink {lisätty linkin kautta}

translate U LichessStudyNeedToken {Liitä Lichess-tunnus ja paina "Tallenna".}
translate U LichessStudyLoading {Ladataan opintojasi...}
translate U LichessStudyAccountStatus {Tili %s: %s tutkimukset. Valitse yksi ja paina "Julkaise".}
translate U LichessStudyTokenInvalid {Tunnus sisältää virheellisiä merkkejä: kopioi se uudelleen osoitteesta Lichess.}
translate U LichessStudySaveTokenFirst {Tallenna ensin Lichess-tunnus.}
translate U LichessStudyChecking {Tarkistetaan tutkimusta %s...}
translate U LichessStudyPickStudy {Valitse ensin tutkimus luettelosta.}
translate U LichessStudyAddLinkPrompt {Liitä linkki tutkimukseen, esim. https://lichess.org/study/AbCd1234}
translate U LichessStudyNameLength {Tutkimuksen nimen tulee olla 2–100 merkkiä pitkä.}
translate U LichessStudyCreating {Luodaan tutkimusta "%s"...}
translate U LichessStudyCreateFailed {Tutkimusta "%s" ei voitu luoda: %s\n\nMitään ei julkaistu.}
translate U LichessStudyDbClosed {Tietokanta ei ole enää auki.}
translate U LichessStudyTooManyGames {Sinä valitsit %s pelejä, mutta Lichess-tutkimus pätee korkeintaan %s lukuja.}
translate U LichessStudyNoGame {Pöydällä ei ole peliä.\n\nJulkaise pelejä tietokannasta valitsemalla ne peliluettelosta ja napsauttamalla hiiren kakkospainikkeella valikkoa.}
translate U LichessStudyNoUsername {Käyttäjätunnusta ei voi lukea Lichess vastauksesta.}
translate U LichessStudyCurlNotFound {curl ei löydy: sitä tarvitaan puhuaksesi Lichess:lle.}
translate U LichessStudyGameNotFound {Peliä %s ei löydy tietokannasta.}
translate U LichessStudyCannotRead {Peliä ei voi lukea %s: %s}

translate U LichessStudyFull {tutkimus on täynnä: Lichess-tutkimuksessa on enintään %s lukua.}
translate U LichessStudyNoAnswer {Ei vastausta käyttäjältä Lichess: tarkista internetyhteytesi.}
translate U LichessStudy401 {Virheellinen tai vanhentunut tunnus (401).}
translate U LichessStudy403 {Lupa estetty (403): tunnukselta puuttuu study:read/study:write laajuus tai et voi kirjoittaa tähän tutkimukseen.}
translate U LichessStudy404 {Tutkimusta ei löydy (404), tai se on yksityinen etkä ole jäsen.}
translate U LichessStudy429 {Liian monta pyyntöä Lichess:lle (429): odota hetki ja yritä uudelleen.}
translate U LichessStudyHttpError {Lichess (HTTP %s): %s}
translate U LichessStudyUnexpected {Odottamaton vastaus käyttäjältä Lichess (HTTP %s). %s}
translate U LichessStudyNetworkError {Verkkovirhe: %s}

translate U LichessStudyOvfFree {"%s"on vain %s ilmaisia ​​lukuja %s (Lichess-raja), mutta haluat julkaista %s pelejä.}
translate U LichessStudyOvfFull {"%s" on täynnä: Lichess-tutkimus kestää korkeintaan %s lukuja.}
translate U LichessStudyOvfQuestion {%s\n\nMitä haluat tehdä?}
translate U LichessStudyOvfFirst {Julkaise vain ensimmäiset %s pelit täällä (%s ei julkaista)}
translate U LichessStudyOvfSplit {Julkaise ensimmäiset %s pelit täällä ja muut %s uudessa tutkimuksessa}
translate U LichessStudyOvfAllNew {Julkaise kaikki %s pelit uudessa tutkimuksessa}
translate U LichessStudyOvfName {Uusi tutkimuksen nimi:}

translate U LichessStudyCancelled {Julkaisu peruutettu: mitään ei julkaistu.}
translate U LichessStudyCheckingFree {Tarkistetaan "%s" ilmaisia ​​lukuja...}
translate U LichessStudyPublishing {Julkaiseminen %s peli(t) kohteeseen "%s"...}
translate U LichessStudyGamesNotPublished {Pelejä ei julkaistu, koska tutkimus on täynnä: %s.}
translate U LichessStudyEmptyNew {Uusi tutkimus "%s" luotiin, mutta se ei sisällä yhtään peleistä (%s).}
translate U LichessStudyNothingPublished {Mitään ei julkaistu.%s}
translate U LichessStudyReport {Luotu %s / %s luvut (%s).%s\n\nAvaa tutkimus selaimessasi?}
translate U LichessStudyReportItem {%s albumissa %s}
translate U LichessStudyNoChapters {Lukua ei luotu.%s}
translate U LichessStudyReports {Lichess raportoi: %s}

translate U About {Noin}
translate U AboutConfigDir {Asetushakemisto: %s}
translate U Back {Palaa}
translate U Apply {Käytä}
translate U Browse {Selaa}
translate U Cancel {Peruuta}
translate U Continue {Jatka}
translate U Clear {Tyhjennä}
translate U Close {Sulje}
translate U Contents {Sisällys}
translate U Defaults {Oletukset}
translate U InvertSearch {Käänteinen haku}
translate U Delete {Poista}
translate U Graph {Graafi}
translate U Help {Ohje}
translate U Hide {Piilota}
translate U Import {Tuo}
translate U Index {Hakemisto}
translate U LoadGame {Lataa peli}
translate U PgnOpenInViewer {Avaa PGN Viewerissa}
translate U MergeGame {Yhdistä peli}
translate U MergeVariation {Yhdistä muunnelma}
translate U MergeVariationIn {Yhdistä variaatio}
translate U MergeGames {Yhdistä pelit}
translate U MergeIncludeVars {Sisällytä muunnelmia ja kommentteja}
translate U MergeUpToMove {Liikkumaan asti:}
translate U MergeUnsavedGame {avoin peli, ei vielä tallennettu}
translate U MergeChooseGame {Valitse luettelosta peli, johon yhdistetään.}
translate U MergeNothingNew {Tässä pelissä on jo kaikki nämä liikkeet.}
translate U Preview {Esikatselu}
translate U Revert {Palauta}
translate U Rename {Nimeä uudelleen}
translate U Save {Tallenna}
translate U Presets {Esiasetukset}
translate U SavePreset {Tallenna haun esiasetus}
translate U PresetName {Esiasetettu nimi:}
translate U Search {Etsi}
translate U Stop {Pysäytä}
translate U Store {Talleta}
translate U Update {Päivitä}
translate U ChangeOrient {Muuta ikkunan muotoa}
translate U ShowIcons {Näytä kuvakkeet}
translate U None {Tyhjä}
translate U First {Ensimmäinen}
translate U Current {Nykyinen}
translate U Last {Viimeinen}

# General messages:
translate U game {peli}
translate U games {pelit}
translate U move {siirto}
translate U moves {siirrot}
translate U all {kaikki}
translate U Yes {Kyllä}
translate U No {Ei}
translate U AreYouSure {Oletko varma?}
translate U Both {Molemmat}
translate U King {Kuningas}
translate U Queen {Kuningatar}
translate U Rook {Torni}
translate U Bishop {Lähetti}
translate U Knight {Ratsu}
translate U Pawn {Sotilas}
translate U White {Valkea}
translate U Black {Musta}
translate U Player {Pelaaja}
translate U Rating {Vahvuusluku}
translate U RatingDiff {Vahvuuksien ero (Valkea - Musta)}
translate U AverageRating {Keskivahvuus}
translate U Event {Tapahtuma}
translate U Site {Paikka}
translate U Country {Maa}
translate U IgnoreColors {Älä huomioi värejä}
translate U Date {Pvm.}
translate U EventDate {Tapahtuman pvm.}
translate U Decade {Vuosikymmen}
translate U Year {Vuosi}
translate U Month {Kuukausi}
translate U Months {Tammikuu Helmikuu Maaliskuu Huhtikuu Toukokuu Kesäkuu Heinäkuu Elokuu Syyskuu Lokakuu Marraskuu Joulukuu}
translate U Days {Su Ma Ti Ke To Pe La}
translate U YearToToday {Vuoden alusta}
translate U YearToTodayTooltip {Aseta päivämäärä 1 vuoden takaa tähän päivään}
translate U Result {Tulos}
translate U Round {Kierros}
translate U Length {Pituus}
translate U ECOCode {ECO-koodi}
translate U ECO {ECO}
translate U Deleted {Poistettu}
translate U SearchResults {Haun tulokset}
translate U OpeningTheDatabase {Avaustietokanta}
translate U Database {Tietokanta}
translate U MenuDatabaseSlot {Perus %d: %s}
translate U MenuImportIntoSlot {kohteeseen %d: %s}
translate U Filter {Suodatin}
translate U noGames {ei pelejä}
translate U allGames {kaikki pelit}
translate U empty {tyhjä}
translate U clipbase {leikekanta}
translate U score {tulos}
translate U StartPos {Alkuasema}
translate U Total {Yhteensä}
translate U readonly {vain luku}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate U DbDlBusy {Pelikokoelmaa tuodaan jo. Odota sen päättymistä.}
translate U DbDlTarget {Laita pelit:}
translate U DbDlNewBase {Uusi tietokanta}
translate U DbDlNoDuplicates {Pelit, jotka ovat jo avoimessa tietokannassa (samat pelaajat, päivämäärä, tulos ja siirrot), ohitetaan, joten tuonti myöhemmin uudelleen lisää vain uudet pelit.}
translate U DbDlNewBaseTitle {Nimeä uusi tietokanta}
translate U DbDlBaseOpen {Tietokanta %s on auki. Sulje se tai valitse toinen nimi.}
translate U DbDlConfirm {%d tiedostoa, yhteensä %s ladataan ja puretaan. Purettuina pelit tarvitsevat monta kertaa enemmän vapaata levytilaa, kun ne tuodaan. Jatkaa?}
translate U DbDlDownloading {Ladataan %s: %s / %s}
translate U DbDlDownloadingNoSize {Ladataan %s: %s}
translate U DbDlUnpacking {Puretaan %s...}
translate U DbDlFailed {%s ei voitu ladata:
%s}
translate U DbDlUnreachable {Palvelimeen ei saada yhteyttä, tai sillä ei ole enää tiedostoa.}
translate U DbDlIncomplete {Lataus pysähtyi ennen kuin koko tiedosto oli saapunut.}
translate U DbDlNoDownloader {Lataus vaatii curl tai Tcl tls -paketin.}
translate U DbDlNo7z {.7z-tiedoston purkamiseen tarvitaan 7-Zip (7zz, 7z tai 7za) tai bsdtar. Asenna jokin niistä tai pura tiedosto itse ja valitse sen sisältä .pgn- tai .si5-tiedosto.}
translate U DbDlUnpackFailed {%s ei voitu purkaa:
%s}
translate U DbDlNoGames {PGN-tiedostoa tai Scid-tietokantaa ei löytynyt kohteesta %s.}
translate U DbDlNeedPgn {Tämä tiedosto on Scid-tietokanta, josta voi tulla vain uusi tietokanta. Jos haluat lisätä pelejä avoimeen tietokantaan, lataa sen sijaan jokin PGN-tiedostoista.}
translate U DbDlExists {%s on jo olemassa. Valitse uudelle tietokannalle toinen nimi.}
translate U DbDlLumbraBrowser {Lumbran Gigabase voidaan ladata vain sen verkkosivulta, joka avautuu nyt selaimessasi.}
translate U DbDlLumbraNew {Lataa uusi tietokanta "Lumbra's Gigabase OTB, si5 - Scid 5.0" (tai "Online") tai jokin PGN-tiedostoista.}
translate U DbDlLumbraUpdate {Päivitä tietokanta lataamalla PGN-tiedosto, kuten "OTB partial %d". Tietokannassa jo olevat pelit ohitetaan.}
translate U DbDlLumbraThenChoose {Kun lataus on valmis, valitset ladatun tiedoston.}
translate U DbDlLumbraWaiting {Napsauta OK, kun lataus on valmis, ja valitse sitten ladattu tiedosto.}
translate U DbDlLumbraFiles {Lumbran Gigabase-tiedostot}
translate U DbDlChooseFile {Valitse ladattu Lumbran Gigabase-tiedosto}
translate U DbImportTwicLatest {Tuo TWIC (uusin)}
translate U DbImportTwicCurrentYear {Tuo TWIC (nykyinen vuosi)}
translate U DbImportTwicAll {Tuo TWIC (kaikki ongelmat)}
translate U DbDlTwicChecking {Tarkistetaan viimeisintä TWIC-ongelmaa...}
translate U DbDlTwicProgress {Ladataan TWIC #%d (%d / %d)...}
translate U DbDlTwicUnpacking {Puretaan ja yhdistetään TWIC #%d (%d / %d)...}
translate U DbDlTwicMissing {%d / %d TWIC-ongelmia ei voitu ladata:
%s

Tuodaanko ladatut ongelmat?}

# Import games (skip duplicates):
translate U ImportInto {Tuo kohteeseen:}
translate U ImportStripComments {Poista kommentit tuoduista peleistä}
translate U Clipbase {Clipbase}
translate U NoWritableDatabases {Kirjoitettavia tietokantoja ei ole auki. Avaa tai luo ensin tietokanta.}
translate U Imported {Tuotu}
translate U Updated {Päivitetty}
translate U Into {sisään}
translate U Skipped {Ohitettu}
translate U DuplicateGame {kaksoispeli}
translate U DuplicateGames {päällekkäisiä pelejä}
translate U PgnErrorsWarnings {PGN-virheet/varoitukset:}
translate U NoPgnErrorsWarnings {ilman PGN-virheitä tai varoituksia.}
translate U NoPgnGameFound {Liitettävä teksti ei sisällä PGN-peliä.}
translate U AddGamesConfirm {Lisätä %1$d pelit tietokantaan"%2$s"?}
translate U NoGameSelected {Yhtään peliä ei ole valittu luettelosta}
translate U GameCopied {Peli kopioitu leikepöydälle}
translate U GamesCopied {%d pelit kopioitu leikepöydälle}
translate U GamePasted {Peli liitetty leikepöydältä}
translate U GamesPasted {%d pelit liitetty leikepöydältä}

# Standard error messages:
translate U ErrNotOpen {Tämä ei ole avoin tietokanta.}
translate U ErrReadOnly {Tämä tietokanta on vain luku -moodissa; sitä ei voi muokata.}
translate U ErrSearchInterrupted {Haku keskeytyi; tulokset ovat vaillinaiset.}
translate U ErrNoClockComments {Tästä pelistä ei löytynyt [%clk] kellon kommentteja.    Lisää kelloajat kommenttiikkunan kautta (Ctrl+E) käyttääksesi tätä ominaisuutta.}
translate U WebInterfaceMissing {Verkkokäyttöliittymä (scid-web) ei ole osa tätä asennusta. Se toimitetaan version 5.1.4.88 jälkeisten julkaisupakettien mukana.}
translate U WebInterfaceFailed {Verkkokäyttöliittymä ei voinut käynnistyä:}
translate U WebInterfaceOpenBases {ScidCommunityssa avautuvat tietokannat ovat vain luku -tilassa verkkoliittymässä. Tallentaaksesi pelejä selaimesta, sulje tietokanta ensin tästä.\n\nSelaimessa avattua tietokantaa ei voi avata täällä ennen kuin verkkokäyttöliittymä pysähtyy.}
translate U WebInterfaceOpenBasesWin {ScidCommunityssa avattuja tietokantoja ei voi avata verkkoliittymässä. Jos haluat käyttää sellaista selaimessa, sulje se ensin tästä.\n\nSelaimessa avattua tietokantaa ei voi avata täällä ennen kuin verkkokäyttöliittymä pysähtyy.}
translate U ErrFileInUse {Virhe: tiedosto on jo käytössä. Sulje kaikki muut tätä tietokantaa käyttävät sovellukset.}

# Drag and drop
translate U DndCannotOpenUri {URI-osoitetta ei voi avata}
translate U DndInvalidUri {Virheellinen URI}
translate U DndUriRejected {URI hylätty}
translate U DndUriRejectedDetail {Scid-tietokannat (.si5, .si4, .si3) tai PGN/EPD-tiedostot.}
translate U DndEmptyUriList {Pudotetusta URI-luettelosta ei löytynyt tiedostoja}
translate U DndOwnerDidntRespond {Pudotus epäonnistui: valinnan omistaja ei vastannut}




# Game information:
translate U twin {tupla}
translate U deleted {poistettu}
translate U comment {kommentti}
translate U hidden {piilotettu}
translate U LastMove {Viimeinen siirto}
translate U NextMove {Seuraava}
translate U GameStart {Pelin alku}
translate U LineStart {Rivin alku}
translate U GameEnd {Pelin loppu}
translate U LineEnd {Rivin loppu}

# Player information:
translate U PInfoAll {<b>Kaikki</b> tulokset}
translate U PInfoFilter {<b>Suodatetut</b> tulokset}
translate U PInfoAgainst {Tulokset vastaan}
translate U PInfoMostWhite {Yleisimmät avaukset: Valkea}
translate U PInfoMostBlack {Yleisimmät avaukset: Musta}
translate U PInfoRating {Vahvuuslukuhistoria}
translate U PInfoBio {Biografia}
translate U PInfoEditInfo {Muokkaa tietoja}
translate U PInfoEloFile {Tiedosto}

# Tablebase information:
translate U Draw {Tasapeli}
translate U with {kanssa}
translate U only {vain}
translate U lose {häviää}
translate U loses {häviää}

# Tip of the day:
translate U Tip {Vihje}
translate U TipAtStartup {Käynnistysvihje}
translate U TipConvertPGN {Saat paremman suorituskyvyn muuntamalla PGN-tiedostoja}

# Tree window menus:
menuText U TreeFile "Tiedosto" 0
menuText U TreeFileFillWithBase "Kanta välimuistiin" 0 {Täytä välimuisti nykyisen tietokannan peleillä}
menuText U TreeFileFillWithGame "Peli välimuistiin" 0 {Siirrä nykyisen kannan aktiivinen peli välimuistiin}
menuText U TreeFileSetCacheSize "Välimuistin koko" 0 {Aseta välimuistin koko}
menuText U TreeFileCacheInfo "Tietoja välimuistista" 1 {Näytä tiedot välimuistista ja sen käytöstä}
menuText U TreeFileSave "Tallenna välimuisti" 2 {Tallenna välimuisti (.stc) tiedostoksi}
menuText U TreeFileFill "Täytä välimuisti" 1 \
  {Täytä välimuisti yleisillä asemilla}
menuText U TreeFileBest "Parhaat pelit" 2 {Näytä parhaat pelit}
menuText U TreeFileGraph "Graafi-ikkuna" 0 {Näytä puun haara graafina}
menuText U TreeFileCopy "Puu leikepöydälle" 1 \
  {Kopioi puun tilastot leikepöydälle}
menuText U TreeFileClose "Sulje puu" 2 {Sulje ikkuna}
menuText U TreeMask "Maski" 0
menuText U TreeMaskNew "Uusi" 2 {Uusi maski}
menuText U TreeMaskOpen "Avaa" 0 {Avaa maski}
menuText U TreeMaskOpenRecent "Avaa viimeaikainen" 0 {Avaa viimeaikainen maski}
menuText U TreeMaskSave "Tallenna" 0 {Tallenna maski}
menuText U TreeMaskClose "Close" 0 {Sulje maski}
menuText U TreeMaskFillWithGame "Täytä pelillä" 0 {Täytä maski pelillä}
menuText U TreeMaskFillWithBase "Täytä kannalla" 0 {Täytä maski kannan kaikilla peleillä}
menuText U TreeMaskInfo "Tiedot" 0 {Näytä nykyisen maskin tilastot}
menuText U TreeMaskDisplay "Näytä maski" 0 {Näytä maski puumuodossa}
menuText U TreeMaskSearch "Etsi" 0 {Etsi nykyisestä maskista}
menuText U TreeSort "Lajittele" 0
menuText U TreeSortAlpha "Aakkosta" 0
menuText U TreeSortECO "ECO-koodi" 0
menuText U TreeSortFreq "Yleisyys" 0
menuText U TreeSortScore "Tulos" 0
menuText U TreeOpt "Asetukset" 0
menuText U TreeOptSlowmode "Hidas moodi" 0 {Päivitä asemat hitaasti (suurempi tarkkuus)}
menuText U TreeOptFastmode "Nopea moodi" 0 {Päivitä nopeati (Ei löydä siirtovaihtoja)}
menuText U TreeOptFastAndSlowmode "Hidas ja nopea" 0 {Päivitä ensin nopeasti, sitten tarkasti}
menuText U TreeOptStartStop "Automaattinen päivitys" 0 {Ikkunan automaattinen päivitys päälle/päältä}
menuText U TreeOptLock "Lukitse" 0 {Lukitse/vapauta puu nykyiseen tietokantaan}
menuText U TreeOptAutoLoadMask "Lataa viimeinen maski automaattisesti" 0 \
  {Avaa viimeksi käytetty maski automaattisesti, kun puuikkuna avautuu}
menuText U TreeOptTraining "Valmennus" 0 {Puun valmennusmoodii päälle/päältä}
menuText U TreeOptDepth "Siirrä syvyyttä" 0 {Puolikkaan liikkeiden määrä puussa näytettäväksi (1-4)}
menuText U TreeOptAutosave "Tallenna välimuisti automaattisesti" 0 \
  {Tallenna välimuisti tiedostoon automaattisesti, kun puu-ikkuna suljetaan}
menuText U TreeHelp "Ohje" 0
menuText U TreeHelpTree "Puun ohje" 0
menuText U TreeHelpIndex "Aakkosellinen ohje" 0
menuText U TreeFindGames "Etsi kommentoidut pelit" 0 {Muodosta luettelo peleistä, joissa tämä siirto pelattiin kommentoituna}
translate U SaveCache {Tallenna välimuisti}
translate U Training {Valmennus}
translate U PlayFromHere {Pelaa täältä}
translate U PlayFromHereHelp {Moottori vastaa, kun joko aika- tai syvyysraja saavutetaan ensin. Nolla tarkoittaa, että tälle alalle ei ole rajaa.}
translate U PlayFromHereLimit {Aseta aika- ja syvyysraja}
translate U PlayFromHereBusy {Viimeistele nykyinen tarkistus tai Lopeta peli ensin.}
translate U TreeTrainingEndOfLine {Linjan loppu saavutettu.}
translate U TreeTrainingMoveNotInBase {Tämä siirto ei ole tietokannassa.}
translate U LockTree {Lukitse}
translate U TreeDepth {Puun syvyys (puolet liikkeet):}
translate U TreeLocked {lukittu}
translate U TreeTimingSearch {haku}
translate U TreeTimingStats {tilastot}
translate U TreeBest {Paras}
translate U TreeBestGames {Parhaat pelit}
translate U TreeFindAnyAnn {mikä tahansa kommentti}
translate U TreeFindStalePos {Nykyinen asema ei enää vastaa puun kommentoitua asemaa.\nPalaa siihen ja yritä uudelleen.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate U TreeTitleRow \
{Siirto                        ECO       Yleisyys     Tulos  AvElo Perf avLen AvYear %Draws     %Voittaa}
translate U TreeTotal {TOTAL}
translate U TreeWindowTitle {Puu}
translate U DoYouWantToSaveFirst {Haluatko tallentaa ensin}
translate U AddToMask {Lisää maskiin}
translate U RemoveFromMask {Poista maskista}
translate U AddThisMoveToMask {Lisää siirto maskiin}
translate U SearchMask {Etsi maskista}
translate U DisplayMask {Näytä maski}
translate U Nag {Nag-koodi}
translate U Marker {Merkki}
translate U Include {Sisällytä}
translate U Exclude {Älä sisällytä}
translate U MainLine {Päämuunnelma}
translate U Bookmark {Kirjanmerkki}
translate U NewLine {Uusi rivi}
translate U ToBeVerified {Varmennetaan}
translate U ToTrain {Harjoiteltavaksi}
translate U Dubious {Arveluttava}
translate U ToRemove {Poistettavaksi}
translate U NoMarker {Ei merkkiä}
translate U ColorMarker {Väri}
translate U WhiteMark {Valkea}
translate U GreenMark {Vihreä}
translate U YellowMark {Keltainen}
translate U BlueMark {Sininen}
translate U RedMark {Punainen}
translate U CommentMove {Kommentoi siirto}
translate U CommentPosition {Komentoi asema}
translate U AddMoveToMaskFirst {Lisää siirto ensin maskiin}
translate U OpenAMaskFileFirst {Avaa maski-tiedosto ensin}
translate U Positions {Asemat}
translate U Moves {Siirrot}

# Finder window:
menuText U FinderFile "Tiedosto" 0
menuText U FinderFileSubdirs "Etsi alihakemistoista" 0
menuText U FinderFileClose "Sulje haku" 0
menuText U FinderSort "Lajittele" 0
menuText U FinderSortType "Tyyppi" 0
menuText U FinderSortSize "Koko" 0
menuText U FinderSortMod "Muokattu" 0
menuText U FinderSortName "Nimi" 0
menuText U FinderSortPath "Polku" 0
menuText U FinderTypes "Tyypit" 0
menuText U FinderTypesScid "Scid-tietokannat" 0
menuText U FinderTypesOld "Vanhat Scid-kannat" 0
menuText U FinderTypesPGN "PGN-tiedostot" 0
menuText U FinderTypesEPD "EPD-tiedostot" 0
menuText U FinderTypesRep "Repertuaari-tiedostot" 0
menuText U FinderHelp "Ohje" 0
menuText U FinderHelpFinder "Tiedostohaun ohje" 0
menuText U FinderHelpIndex "Aakkosellinen ohje" 0
translate U FileFinder {Tiedostohaku}
translate U FinderDir {Hakemisto}
translate U FinderDirs {Hakemistot}
translate U FinderFiles {Tiedostot}
translate U FinderUpDir {ylös}
translate U FinderCtxOpen {Avaa}
translate U FinderCtxBackup {Varmista}
translate U FinderCtxCopy {Kopioi}
translate U FinderCtxMove {Siirrä}
translate U FinderCtxDelete {Poista}

# Player finder:
menuText U PListFile "Tiedosto" 0
menuText U PListFileUpdate "Päivitä" 0
menuText U PListFileClose "Sulje pelaajahaku" 0
menuText U PListSort "Lajittele" 0
menuText U PListSortName "Nimi" 0
menuText U PListSortElo "Elo" 0
menuText U PListSortGames "Pelit" 3
menuText U PListSortOldest "Vanhin" 0
menuText U PListSortNewest "Uusin" 0

# Tournament finder:
menuText U TmtFile "Tiedosto" 0
menuText U TmtFileUpdate "Päivitä" 0
menuText U TmtFileClose "Sulje kilpailuhaku" 0
menuText U TmtSort "Lajittele" 0
menuText U TmtSortDate "Päivämäärä" 1
menuText U TmtSortPlayers "Pelaajar" 1
menuText U TmtSortGames "Pelit" 2
menuText U TmtSortElo "Elo" 2
menuText U TmtSortSite "Paikka" 3
menuText U TmtSortEvent "Tapahtuma" 4
menuText U TmtSortWinner "Voittaja" 0
translate U TmtLimit "Luettelon raja"
translate U TmtMeanElo "Keski-Elo"
translate U TmtNone "Turnauksia ei löytynyt."

# Graph windows:
menuText U GraphFile "Tiedosto" 0
menuText U GraphFileColor "Tallenna Color PostScript..." 9
menuText U GraphFileGrey "Tallenna Greyscale PostScript..." 9
menuText U GraphFileClose "Sulje ikkuna" 0
menuText U GraphOptions "Asetukset" 0
menuText U GraphOptionsWhite "Valkea" 0
menuText U GraphOptionsBlack "Musta" 0
menuText U GraphOptionsBoth "Molemmat" 1
menuText U GraphOptionsPInfo "Pelaaja Info pelaaja" 0
menuText U GraphOptionsEloFile "Elo luokitustiedostosta" 0
menuText U GraphOptionsEloDB "Elo tietokannasta" 0
translate U GraphFilterTitle "Graafi: yleisyys per 1000 peliä"
translate U GraphAbsFilterTitle "graafi: pelien yleisyys"
translate U GraphWinPctTitle "Suodatuskaavio: Voittoprosentti (1-0 ja 0-1) nykyisessä sijainnissa vuosittain"
translate U ConfigureFilter "Muokkaa X-akseli; vuosi, vahvuus, siirrot"
translate U FilterEstimate "Arvioi"
translate U TitleFilterGraph "scidCommunity: graafi"
translate U WinPct "voitto %"
translate U GraphLine "Viivakaavio"
translate U GraphBar "Pylväsdiagrammi"
translate U GraphPopup "Ponnahduslauta"
translate U PgnVarClose {Sulje kaikki versiot}
translate U PgnVarOpen {Avaa kaikki versiot}
translate U PgnEvaluate {Arvioida}
translate U PgnSaveEval {Tallenna arviointi}
translate U PgnOptShort "Lyhyt (3-rivinen) otsikko"
translate U PgnOptSymbols "Symboliset huomautukset"
translate U PgnOptIndentC "Sisennä kommentit"
translate U PgnOptIndentV "Sisennyksen muunnelmat"
translate U PgnOptColumn "Sarakkeen tyyli (yksi liike riviä kohden)"
translate U PgnOptSpace "Välilyönti numeroiden siirron jälkeen"
translate U PgnOptStripMarks "Poista värilliset neliö-/nuolikoodit"
translate U PgnOptBoldMainLine "Käytä lihavoitua tekstiä päärivin liikkeisiin"
translate U PgnOptCenter "Keskitä nykyinen liike"

# Analysis window:
translate U AddAllVariations {Lisää kaikki muunnelmat}
translate U AddMove {Lisää siirto}
translate U RemoveMove {Poista Siirrä}
translate U Annotate {Kommentoi}
translate U FinishGame {Lopeta peli}
translate U StartEngine {Käynnistä moottori}
translate U LockEngine {Lukitse moottori nykyiseen asemaan}
translate U AnalysisCommand {Analyysi-komento}
translate U PreviousChoices {Aikaisemmat vaihtoehdot}
translate U AnnotateTime {Siirtojen välinen aika sekunteina}
translate U AnnotateAll {molemmille osapuolille}
translate U AnnotateWhite {Vain valkealle}
translate U AnnotateBlack {Vain mustalle}
translate U AnnotateBlundersOnlyScoreChange {Analyysi raportoi virheet, muuuttaen pisteytyksen: }
translate U LowPriority {Matala CPUn käyttöaste}
translate U ConfigureInformant {Informant-asetukset}
translate U Informant!? {Mielenkiintoinen siirto}
translate U Informant? {Heikko siirto}
translate U Informant?? {Virhe}
translate U Informant?! {Epäilyttävä siirto}
translate U Informant+= {Valkean pieni etu}
translate U Informant+/- {Valkean etu}
translate U Informant+- {Valkean ratkaiseva etu}
translate U Informant+-- {Voittoasema}
translate U AnalysisAutoCommentTooltip {Luo tekoälykommentteja koko pelille}
translate U MoveLabelBest {Paras}
translate U MoveLabelExcellent {Erinomainen}
translate U MoveLabelGood {Hyvä}
translate U MoveLabelInaccuracy {Epätarkkuus}
translate U MoveLabelMistake {Virhe}
translate U MoveLabelBlunder {Raskas virhe}
translate U MoveLabelBrilliant {Loistava}
translate U MoveLabelGreat {Hieno}
translate U MoveLabelMiss {Menetetty tilaisuus}
translate U MoveLabelForced {Pakotettu}
translate U MoveLabelBook {Teoria}
translate U GameComment {Pelin kommentti}
translate U GameCommentTooltip {Etsi pelistä selostettuja liikkeitä ja luo tekoälyn yhteenveto}
translate U ReviewGameButton {Pelin tarkastus}
translate U ReviewGameButtonTooltip {Tarkasta nykyisen linjan jokainen siirto ja merkitse se}
translate U ReviewMoveButton {Siirron kommentti}
translate U ReviewMoveButtonTooltip {Merkitse tästä pelattu siirto ja kirjoita se}
translate U ReviewSettings {Tarkastuksen asetukset}
translate U ReviewSettingsTooltip {Configure the review settings}
translate U ToolsWhatThreat {Mikä uhkaa?}
translate U ToolsWhatThreatTooltip {Kysy moottorilta, mitä siirtovuorossa oleva puoli uhkaa}
translate U WhatThreatRunning {Uhkien analyysi on jo käynnissä.}
translate U WhatThreatNoEngine {Moottoria ei ole määritetty. Valitse se kohdasta Työkalut -> Moottoriluettelo tai avaa ensin moottori-ikkuna.}
translate U WhatThreatNoPosition {Katsottavaa asemaa ei ole.}
translate U WhatThreatNoMove {Tässä ei ole siirtoa kommentoitavaksi. Siirry ensin johonkin pelin siirtoon.}
translate U WhatThreatFailed {Uhka-analyysia ei voitu suorittaa: %s}
translate U WhatThreatNothingForcing {%s:llä ei ole tässä mitään pakottavaa: mikään siirto ei voita materiaalia eikä anna shakkia.}
translate U ReviewVerifier {Vahvistusmoottori}
translate U ReviewVerifierOff {Pois (ei vahvistusta)}
translate U ReviewVarLines {Kirjoitettavat muunnelmat}
translate U ReviewVarCp {Muunnelman raja (cp)}
translate U ReviewReplaceMarks {Korvaa ristiriitaiset arvosanat ja arvioinnit}
translate U ReviewLabelsTab {Tarrat}
translate U ReviewLabelsIntro {Nämä valitsevat, mitkä sanat arvostelu kirjoittaa pelin siirtokommentteihin (Game Review, Erämerkintä ja Siirrä kommentti). %eval …] kirjoitetaan aina; nämä laatikot eivät muuta taulun merkkejä.}
translate U ReviewLabelDescBest {ylin liike, moottorin ensimmäinen valinta}
translate U ReviewLabelDescExcellent {lipsahdus, alle 2 % menetetty voittomahdollisuus}
translate U ReviewLabelDescGood {lipsahdus, menetetty 2–5 % voittomahdollisuus}
translate U ReviewLabelDescInaccuracy {virhe, 5–10 % voittomahdollisuus menetetty}
translate U ReviewLabelDescMistake {virhe, 10–20 % voittomahdollisuus menetetty}
translate U ReviewLabelDescBlunder {virhe, 20 % tai enemmän voittomahdollisuus menetetty}
translate U ReviewLabelDescBrilliant {hyvä uhraus, huippusiirto, eikä vielä voittanut}
translate U ReviewLabelDescGreat {ainoa siirto, pitää pelin tai pelastaa menetetyn paikan}
translate U ReviewLabelDescMiss {voittoetu heitettiin pois}
translate U ReviewLabelDescForced {ainoa laillinen siirto, muuta siirtoa ei voi pelata}
translate U ReviewLabelDescBook {kirjan liike, seuraa avauskirjaa}
translate U ReviewMoveWait {Odota tarkastuksen syvyyttä}
translate U ReviewMovetime {Aikaraja (ms)}
translate U ReviewCloudAdopted {%s from the cloud}
translate U ReviewCloudEval {Cloud pre-pass}
translate U ReviewEstimatedRating {suoritustaso (tästä pelistä)}
translate U ReviewOpeningMoves {Avausliikkeet}
translate U ReviewFromPreset {%s (moottorin asetuksista)}
translate U ReviewProgress {Tarkastetaan asemaa %s / %s}
translate U ReviewWaitForDepth {Odotetaan syvyyttä %s}
translate U ReviewFailed {Tarkastus epäonnistui: %s}
translate U ReviewCoach {Valmentajan teksti}
translate U ReviewCoachProgress {merkintä %s / %s · teksti %s / %s}
translate U ReviewCoachStreamWaiting {Vastausta odotellessa...}
translate U ReviewWriting {Kirjoitetaan analyysia...}
translate U ReviewCoachSettings {Valmentajan asetukset...}
translate U ReviewTab {Arvostelu}
translate U ReviewCoachTab {Valmentaja}
translate U CoachRequestCeilingLabel {Kokonaisaikaraja (sekunteina):}
translate U CoachRequestCeilingHint {Koko pyyntö lopetetaan tämän pitkän ajan kuluttua, vaikka se vielä vastaa. Rajoittamaton antaa hitaan mallin valmistua niin kauan kuin se tarvitsee.}
translate U CoachCeilingNoLimit {Ei rajaa}
translate U CoachIdleTimeoutLabel {Luovu, kun et ole vastannut (minuutin ajan):}
translate U CoachIdleTimeoutHint {Jos tietoja ei tule näin moneen minuuttiin, pyyntö pysäytetään ja yritetään uudelleen (0 sammuttaa sen). Yllä oleva kokonaisaikaraja voi silti pysäyttää vielä saapuvan vastauksen.}
translate U CoachEffortLabel {Perustelua:}
translate U CoachEffortOllamaHint {Ollaman ajattelutapa tälle mallille.}
translate U CoachEffortOllamaUnreadHint {Mallin ajattelusäätimiä ei voitu lukea; tosi tai epätosi lähetetään Ollaman ajattelutapana.}
translate U CoachEffortOpenAIHint {Arvot, jotka tämä päätepiste hyväksyy tälle mallille. Arvo, jota se ei hyväksy, voi epäonnistua pyynnössä.}
translate U CoachEffortOpenAIUnknownHint {Tämä päätepiste ei mainosta sen päättelytasoja; nämä ovat yleisiä nimiä, ei taattu luettelo.}
translate U CoachEffortPGSHint {Lähetetty perusteluna. malli oletusarvo ei lähetä mitään; kukaan ei sammuta ajattelua siellä, missä malli tukee sitä, ja korkeammat tasot vaativat enemmän ajattelua.}
translate U CoachEffortPGSThinkOff {Dokumentoitu tälle mallille: se ei ajattele oletuksena; valitse korkea tai max käynnistääksesi ajattelun.}
translate U CoachEffortPGSThinkOn {Dokumentoitu tälle mallille: se ajattelee oletuksena; Älä valitse mitään saadaksesi nopean ja suoran vastauksen.}
translate U CoachThinkingLevelLabel {Ajattelun taso:}
translate U CoachThinkingBudgetLabel {Miettivä budjetti:}
translate U CoachEffortGeminiLevelHint {Kuinka paljon malli saattaa ajatella ennen kuin vastaa.}
translate U CoachEffortGeminiBudgetHint {Tokenit, joita malli voi käyttää ajatteluun, tai 0 ajattelun sammuttamiseen siellä, missä malli sen sallii.}
translate U CoachEffortDeepSeekHint {DeepSeekin perustelut tälle pyynnölle.}
translate U CoachModelsLoading {Ladataan malleja...}
translate U CoachModelsNeedKey {Anna ensin API-avain ladataksesi malliluettelon.}
translate U CoachModelsNeedEndpoint {Kirjoita ensin päätepiste malliluettelon lataamiseksi.}
translate U CoachModelsFailed {Malliluetteloa ei voitu ladata kohteesta}
translate U CoachPresetLabel {Esiasetus:}
translate U CoachPresetSaveAs {Tallenna nimellä...}
translate U CoachPresetUpdate {Päivittää}
translate U CoachPresetDelete {Poistaa}
translate U CoachPresetName {Esiasetettu nimi:}
translate U CoachPresetSaveTitle {Tallenna esiasetus}
translate U ReviewCoachNoModel {Valmentajan teksti on päällä, mutta mallia ei ole määritetty. Avaa analyysin asetukset ja valitse Coach-välilehti valitaksesi palveluntarjoajan ja mallin.}
translate U ReviewCoachKept {Analyysi peruutettu: %s / %s valmentajan merkintää säilytettiin.}
translate U ReviewCoachFailed {Valmentajan proosaa: %s / %s vastaukset epäonnistuivat; %s palasi proosan kanssa. Ensimmäinen epäonnistuminen oli: %s}
translate U ReviewCoachDiscarded {Analyysi on valmis, mutta valmentajan teksti hylättiin: toinen peli avattiin mallin kirjoittaessa.}
translate U ReviewCoachSummaryLabel {Yhteenveto}
translate U ReviewCoachLevelLabel {Taso}
translate U ReviewCoachOpeningLabel {Avaus}
translate U ReviewCoachOpeningPhase {Avausvaihe}
translate U ReviewCoachMiddlegamePhase {Keskipelin vaihe}
translate U ReviewCoachEndgamePhase {Loppupelivaihe}
translate U ReviewCoachPhase {siirrot %d-%d - tarkkuus W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate U ReviewReportMarker {Pelin tarkastus}
translate U ReviewReportSide {%s: tarkkuus %s%%, ACPL %d}
translate U ReviewReportKeyMoments {Tärkeimmät hetket: %s}
translate U ReviewReportPhases {Vaiheet: %s}
translate U ReviewReportPhase {%s: siirrot %d-%d (%s %.1f / %s %.1f)}
translate U ReviewReportOpening {avaus}
translate U ReviewReportMiddlegame {keskipeli}
translate U ReviewReportEndgame {loppupeli}
translate U TimeMs {Aika (ms)}


# Book window
translate U Book {Kirja}
translate U OtherBookMoves {Vastustajan kirja}
translate U OtherBookMovesTooltip {Siirrot, joihin vastustajalla on vastaus}
translate U Alphabetical {Aakkosellinen}
translate U BookCount {Kirjat}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate U ObrBookMove {Liikkua}
translate U ObrBookGames {Pelit}
translate U ObrBookFrequency {Taajuus}
translate U ObrBookScore {Pisteet}
translate U ObrBookWDB {L/D/B %}
translate U ObrBookElo {Elo}
translate U ObrBookPerf {Perf}
translate U ObrBookNoStats {(ei tilastoja)}
translate U ObrBookDetail {%s  %d pelit (taajuus %.1f%%): +%d =%d -%d (valkoinen/tasapeli/musta) pisteet %.1f%%  Elo %s  Perf %s  väri %s  liput 0x%02X}
translate U ObrColourRed {punainen}
translate U ObrColourBlue {sininen}
translate U ObrColourGreen {vihreä}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate U CtgChooseSource {Valitse CTG-kirja (.ctg): sen .cto- ja .ctb-tiedostojen on oltava samassa kansiossa}
translate U CtgChooseDest {Valitse, minne haluat tallentaa OBR-kirjan (.obr)}
translate U CtgConverting {Muunnetaan}
translate U CtgConvertDone {Kirja tallennettu:}

# Configure Engines dialog:
translate U EngineList {Konfiguroi moottorit}
translate U EngineName {Nimi}
translate U EngineCmd {Komento}
translate U EngineArgs {Parametrit}
translate U EngineLimits {Rajat}
translate U EngineLimitsHint {Tyhjä kenttä tarkoittaa ei rajaa.}
translate U EngineLimitsInvalid {Syvyyden on oltava 1-500 ja aikarajan 1-3600000 ms; tyhjä kenttä tarkoittaa ei rajaa.}
translate U EngineDir {Hakemisto}
translate U EngineElo {Elo}
translate U EngineTime {Pvm}
translate U EngineNew {Uusi}
translate U EngineEdit {Muokkaa}
translate U EngineRequired {Lihavoidut kentät ovat pakollisia}
translate U EngineNameInUse {Nimellä %s on jo moottori. Tallennetaanko tämä nimellä %s?}
translate U EngineProtocol {Viestintäprotokolla}
translate U EngineNotation {Merkintä liikkeistä}
translate U EngineFlipEvaluation {Käännä arvioinnin näkökulma}
translate U EngineShowLog {Näytä viestintäloki}
translate U EboardGuideReplay {E-board: ohjattu toisto}
translate U EboardGuideReplayTip {Kun olet tehnyt liikkeen, laudalla syttyvät valot, siirry pelin seuraavaan siirtoon}
translate U EboardGuidePause {E-board: tauko ennen seuraavaa siirtoa (sekuntia)}
translate U EboardGuidePauseTip {Aika ajatella liikkeen jälkeen, ennen kuin taulu sytyttää seuraavan}
translate U EboardGuidePauseAnnotated {E-board: Pysäytä selostetuilla liikkeillä}
translate U EboardGuidePauseAnnotatedTip {Kun liikkeessä on kommentti- tai huomautusmerkki (!!, !, !?, ?!, ?, ??), odota eteenpäin ennen seuraavan liikkeen sytyttämistä}
translate U EngineNetworkd {Hyväksy etäyhteydet}
translate U EngineSelect {Valitse nykyinen moottori}
translate U EngineAddLocal {Lisää paikallinen moottori}
translate U EngineAddRemote {Lisää etämoottori}
translate U EngineReload {Lataa nykyinen moottori uudelleen}
translate U EngineClone {Luo kopio nykyisestä moottorista}
translate U EngineDuplicate {Monista}
translate U EngineDelete {Poista nykyinen moottori}
translate U EngineOpenWindow {Avaa moottorin ikkuna}
translate U EngineShortcut {Pikakuvake}
translate U EngineShortcutNone {Ei mitään}
translate U EngineShortcutWindow {Ikkuna %s (%s)}
translate U EngineShortcutKeys {Pikanäppäimet}
translate U EngineShortcutKeysHelp {Valitse avain, joka käynnistää jokaisen moottoriikkunan. Paina Muuta... ja sitten haluamaasi näppäinyhdistelmää. Toisen komennon jo käyttämä avain hylätään.}
translate U EngineShortcutChange {Muuttaa...}
translate U EngineShortcutReset {Palauta F2 ja F3}
translate U EngineShortcutPress {Paina moottoriikkunan uutta näppäinyhdistelmää %s.\nEscape peruuttaa.}
translate U EngineShortcutInUse {Avain %s on jo toisen komennon käytössä. Valitse toinen.}
translate U EngineShortcutUnsafe {Valitse toimintonäppäin tai näppäinyhdistelmä, joka sisältää Ctrl, Alt tai Command.}
translate U EngineShortcutReserved {Tämä avain on varattu käyttöjärjestelmällä tai tekstinmuokkauksella. Valitse toinen.}

# PGN window menus:
menuText U PgnFile "Tiedosto" 0
menuText U PgnFileCopy "Kopioi peli leikepöydälle" 0
menuText U PgnFilePrint "Tulosta tiedostoon..." 1
menuText U PgnFileClose "Sulje PGN-ikkuna" 6
menuText U PgnOpt "Näyttö" 0
menuText U PgnOptColor "Värit" 0
menuText U PgnOptShort "Lyhyet otsikkotiedot (3-rivinen)" 0
menuText U PgnOptSymbols "Merkinnät symboleina" 1
menuText U PgnOptIndentC "Sisennä kommentit" 0
menuText U PgnOptIndentV "Sisennä muunnelmat" 1
menuText U PgnOptColumn "Sarakkeina (siirto per rivi)" 1
menuText U PgnOptSpace "Välilyönti siirtonumeron jälkeen" 1
menuText U PgnOptStripMarks "Poista väri-/nuolikoodit" 1
menuText U PgnOptBoldMainLine "Lihavoi päämuunnelma" 2
menuText U PgnOptCenter "Keskitä nykyinen liike" 7
menuText U PgnColor "Värit" 2
menuText U PgnColorHeader "Otsikko..." 0
menuText U PgnColorAnno "Merkinnät..." 0
menuText U PgnColorComments "Kommentit..." 0
menuText U PgnColorVars "Muunnelmat..." 0
menuText U PgnColorBackground "Tausta..." 0
menuText U PgnColorMain "Päämuunnelma..." 0
menuText U PgnColorCurrent "Nykyisen siirron tausta..." 0
menuText U PgnHelp "Ohje" 0
menuText U PgnHelpPgn "PGN-ohje" 0
menuText U PgnHelpIndex "Aakkosellinen" 0
translate U PgnWindowTitle {Siirrot - peli %u}

# Notation pane (PGN window) button tooltips:
translate U TBLookupTooltip {Tablebase-haku Lichessissä}
translate U LichessEvalTooltip {Lichess-pilviarvio nykyiselle asemalle}
translate U LichessUploadTooltip {Lataa peli Lichess.org-sivustolle}
translate U ChessComTooltip {Avaa peli Chess.com-analyysitaululla}
translate U ChessDBTooltip {Avaa nykyinen sijainti ChessDB.cn:ssä}
translate U LichessOpenExTooltip {Lichess Avaus Explorer nykyiselle sijainnille}
translate U LichessMonitorTooltip {Keskeytä/Jatka live-päivitykset}

# Crosstable window menus:
menuText U CrosstabFile "Tiedosto" 0
menuText U CrosstabFileText "Tulosta tekstitiedostoon..." 9
menuText U CrosstabFileHtml "Tulosta HTML-tiedostoon..." 8
menuText U CrosstabFileClose "Sulje ristitaulukko" 0
menuText U CrosstabEdit "Muokkaa" 0
menuText U CrosstabEditEvent "Tapahtuma" 0
menuText U CrosstabEditSite "Paikka" 0
menuText U CrosstabEditDate "Pvm" 0
menuText U CrosstabOpt "Näyttö" 0
menuText U CrosstabOptAll "Täyskierroskilpailu" 0
menuText U CrosstabOptSwiss "Swiss" 0
menuText U CrosstabOptKnockout "Cup-kilpailu" 0
menuText U CrosstabOptAuto "Auto" 0
menuText U CrosstabOptAges "Ikä" 0
menuText U CrosstabOptNats "Kansallisuudet" 0
menuText U CrosstabOptRatings "Vahvuusluvuut" 0
menuText U CrosstabOptTitles "Tittelit" 0
menuText U CrosstabOptBreaks "Tie-Break" 4
menuText U CrosstabOptDeleted "Huomioi poistetut pelit" 0
menuText U CrosstabOptColors "Värit (vain Swiss)" 0
menuText U CrosstabOptColumnNumbers "Numeroidut sarakkeet (vain täyskierroskilpailu)" 0
menuText U CrosstabOptGroup "Ryhmätulokset" 0
menuText U CrosstabSort "Lajittele" 0
menuText U CrosstabSortName "Nimi" 0
menuText U CrosstabSortRating "Vahvuusluku" 0
menuText U CrosstabSortScore "Tulos" 0
menuText U CrosstabColor "Väri" 0
menuText U CrosstabColorPlain "Teksti" 0
menuText U CrosstabColorHyper "Hyperteksti" 0
menuText U CrosstabHelp "Ohje" 0
menuText U CrosstabHelpCross "Ristitaulukon ohje" 0
menuText U CrosstabHelpIndex "Aakkosellinen ohje" 0
translate U SetFilter {Aseta suodatin}
translate U AddToFilter {Lisää suodattimeen}
translate U Swiss {Swiss}
translate U Category {Kategoria}

# Opening report window menus:
menuText U OprepFile "Tiedosto" 0
menuText U OprepFileText "Tulosta tekstitiedostoon..." 1
menuText U OprepFileHtml "Tulosta HTML-tiedostoon..." 8
menuText U OprepFileOptions "Asetukset..." 0
menuText U OprepFileClose "Sulje raportti-ikkuna" 0
menuText U OprepFavorites "Suosikit" 2
menuText U OprepFavoritesAdd "Lisää raportti..." 3
menuText U OprepFavoritesEdit "Muokkaa raportin suosikkeja..." 0
menuText U OprepFavoritesGenerate "Luo raportteja..." 4
menuText U OprepHelp "Ohje" 2
menuText U OprepHelpReport "Avausraportin ohje" 0
menuText U OprepHelpIndex "Aakkosellinen ohje" 0

# Header search:
translate U HeaderSearch {Haku otsikkotiedoista}
translate U EndSideToMove {Siirtovuoro pelin lopussa}
translate U GamesWithNoECO {Ei ECO-koodia}
translate U GameLength {Pelin pituus}
translate U FindGamesWith {Merkityt pelit}
translate U StdStart {Ei-standardi alku}
translate U Promotions {Korotukset}
translate U Variations {Muunnelmat}
translate U Annotations {Annotaatiot}
translate U DeleteFlag {Poistomerkki}
translate U WhiteOpFlag {Valkean avaus}
translate U BlackOpFlag {Mustan avaus}
translate U MiddlegameFlag {Keskipeli}
translate U EndgameFlag {Loppupeli}
translate U NoveltyFlag {Uutuus}
translate U PawnFlag {Sotilasasema}
translate U TacticsFlag {Taktiikka}
translate U QsideFlag {Kuningatarsivustan peli}
translate U KsideFlag {Kuningassivustan peli}
translate U BrilliancyFlag {Loistosiirto}
translate U BlunderFlag {Virhe (Blunder)}
translate U UserFlag {Käyttäjä}
translate U PgnContains {PGN sisältää tekstiä}
translate U PgnTag {Tag}
translate U TagContains {sisältää}
translate U TagValuesTip {Luettele kaikki tämän tagin arvot (esimerkiksi kaikki merkinnät) ja kunkin pelien määrä}
translate U TagValuesNone {Pelissä ei ole tunnistetta %s.}
translate U TagValuesTotal {%1$s nimet, %2$s pelit}
translate U EcoCodesTotal {%1$s koodit, %2$s pelit}
translate U TagValuesWritten {Tekstin kanssa}
translate U TagValuesReplaceTip {Valitse luettelosta yksi tai useampi nimi ja korvaa ne tällä}
translate U TagValuesConfirm {Vaihda tunniste "%1$s"/ %2$s pelit "%3$s"?}
translate U Variant {Variantti}
translate U Annotator {Annotoija}
translate U Cmnts {Vain annotoidut pelit}

# Game list window:
translate U GlistNumber {Numero}
translate U GlistWhite {Valkea}
translate U GlistBlack {Musta}
translate U GlistWElo {V-Elo}
translate U GlistBElo {M-Elo}
translate U GlistEvent {Tapahtuma}
translate U GlistSite {Paikka}
translate U GlistRound {Kierros}
translate U GlistDate {Pvm}
translate U GlistYear {Vuosi}
translate U GlistEDate {Tapahtuman pvm}
translate U GlistResult {Tulos}
translate U GlistLength {Pituus}
translate U GlistCountry {Maa}
translate U GlistECO {ECO}
translate U GlistOpening {Avaus}
translate U GlistEndMaterial {Loppumateriaali}
translate U GlistDeleted {Poistettu}
translate U GlistFlags {Merkit}
translate U GlistVars {Muunnelmat}
translate U GlistComments {Kommentit}
translate U GlistAnnos {Annotaatiot}
translate U GlistStart {Alk}
translate U GlistGameNumber {Peli nro}
translate U GlistAverageElo {Keskim. Elo}
translate U GlistRating {Vahvuusluku}
translate U GlistFindText {Etsi teksti}
translate U GlistMoveField {Siirto}
translate U GlistEditField {Asetukset}
translate U GlistAddField {Lisää}
translate U GlistDeleteField {Poista}
translate U GlistWidth {Leveys}
translate U GlistAlign {Tasaus}
translate U GlistAlignL {Tasaa vasen}
translate U GlistAlignR {Tasaa oikea}
translate U GlistAlignC {Keskitä}
translate U GlistColor {Väri}
translate U GlistSep {Erotin}
translate U GlistCurrentSep {-- Nykyinen --}
translate U GlistNewSort {Uusi}
translate U GlistAddToSort {Lisää}

# base sorting
translate U GsortSort {Lajittele...}
translate U GsortDate {Pvm.}
translate U GsortYear {Vuosi}
translate U GsortEvent {Tapahtuma}
translate U GsortSite {Paikka}
translate U GsortRound {Kierros}
translate U GsortWhiteName {Valkea nimi}
translate U GsortBlackName {Musta nimi}
translate U GsortECO {ECO}
translate U GsortResult {Tulos}
translate U GsortMoveCount {Siirtolkm.}
translate U GsortAverageElo {Keskim. Elo}
translate U GsortCountry {Maa}
translate U GsortDeleted {Poistettu}
translate U GsortEventDate {Tapahtuman pvm.}
translate U GsortWhiteElo {Valkea Elo}
translate U GsortBlackElo {Musta Elo}
translate U GsortComments {Kommentit}
translate U GsortVariations {Muunnelmat}
translate U GsortNAGs {NAG}
translate U GsortAscending {Nouseva}
translate U GsortDescending {Laskeva}
translate U GsortAdd {Lisää}
translate U GsortStore {Varastoi}
translate U GsortLoad {Lataa}

# menu shown with right mouse button down on game list.
translate U GlistRemoveSelectedFromFilter {Poista valitut pelit suodattimesta}
translate U GlistExportSelected {Vie valitut pelit...}
translate U GlistRemoveThisGameFromFilter  {Tämä peli pois suodattimesta}
translate U GlistRemoveGameAndAboveFromFilter  {Tämä ja kaikki edeltävät pois suodattimesta}
translate U GlistRemoveGameAndBelowFromFilter  {Tämä ja kaikki seuraavat pois suodattimesta}
translate U GlistDeleteGame {Poista tämä peli (kumoa)} 
translate U GlistDeleteAllGames {Poista kaikki suodatetut pelit} 
translate U GlistUndeleteAllGames {Kumoa kaikkien suodatettujen pelien poisto}  
translate U GlistMergeGameInBase {Yhdistä peli toiseen kantaan}

# Maintenance window:
translate U DatabaseName {Tietokannan nimi:}
translate U TypeIcon {Tyyppi:}
translate U NumOfGames {Pelit:}
translate U NumDeletedGames {Poistetut pelit:}
translate U NumFilterGames {Suodatetut pelit:}
translate U YearRange {Vuodet:}
translate U RatingRange {Vahvuusluvut:}
translate U Description {Kuvaus}
translate U Flag {Merkit}
translate U CustomFlags {Omat merkit}
translate U DeleteCurrent {Poista nykyinen peli}
translate U DeleteFilter {Poista suodatetut pelit}
translate U DeleteAll {Poista kaikki pelit}
translate U UndeleteCurrent {Kumoa nykyisen poisto}
translate U UndeleteFilter {Kumoa suodatettujen poisto}
translate U UndeleteAll {Kumoa kaikkien poisto}
translate U DeleteTwins {Poista tuplat}
translate U MarkCurrent {Merkitse nykyinen peli}
translate U MarkFilter {Merkitse suodatetut pelit}
translate U MarkAll {Merkite kaikki pelit}
translate U UnmarkCurrent {Poista merkintä nykyisestä}
translate U UnmarkFilter {Poista merkintä suodatetuista}
translate U UnmarkAll {Poista merkintä kaikista}
translate U Spellchecking {Oikeinkirjoitus}
translate U Players {Pelaajat}
translate U Events {Tapahtumat}
translate U Sites {Paikat}
translate U Rounds {Kierrokset}
translate U DatabaseOps {Tietokantaoperaatiot}
translate U ReclassifyGames {ECO-luokittele pelit}
translate U CompactDatabase {Tiivistä kanta}
translate U SortDatabase {Lajittele kanta}
translate U AddEloRatings {Lisää Elo-luvut}
translate U AutoloadGame {Lataa automaattisesti peli nro}
translate U StripTags {Poista PGN-merkinnät}
translate U StripTag {Poista merkintä}
translate U Cleaner {Puhdistaja}
translate U CleanerHelp {
Scidin Puhdistaja tekee nykyiselle tietokannalle alla olevasta listasta valitsemasi ylläpitotoimet.

Voit valita käytettäviksi myös nykyiset ECO- ja tuplien poistoasetukset.
}
translate U CleanerConfirm {
Puhdistajaa ei voi pysäyttää!

Suurilla tietokannoilla puhdistusajo voi kestää todella kauan, riippuen valitsemistasi asetuksista.

Oletko varma, että haluat ajaa puhdistusajon?
}
# Twinchecker
translate U TwinCheckUndelete {Vaihda valinta; "u" peruu poiston}
translate U TwinCheckprevPair {Edellinen pari}
translate U TwinChecknextPair {Seuraava pari}
translate U TwinChecker {scidCommunity: Tuplien poisto}
translate U TwinCheckTournament {Pelit turnauksessa:}
translate U TwinCheckNoTwin {Ei tupla}
translate U TwinCheckNoTwinfound {Pelille ei löytynyt tuplaa.\nNähdäksesi tuplat tässä ikkunassa valitse "Poista tuplat..." -toiminto.}
translate U TwinCheckTag {Yhteiset merkinnät...}
translate U TwinCheckFound1 {Scid löysi $result tuplaa}
translate U TwinCheckFound2 { ja asetti niille poistomerkinnän}
translate U TwinCheckNoDelete {Ei poistettavia pelejä tietokannassa.}
translate U TwinCriteria1 { Asetuksillasi löytyy todennäköisesti valetuplia,\neli pelejä joissa on samat siirrot, mutta jotka eivät ole tuplia.}
translate U TwinCriteria2 {Mikäli valitset "Ei" samoille siirroille, sinun pitäisi valita "Kyllä" väreille, tapahtumalle, kierrokselle, vuodelle ja kuukaudelle.\nHaluatko silti jatkaa? }
translate U TwinCriteria3 {Kannattaa valita "Kyllä" ainakin kahdelle seuraavista "sama paikka", "sama kierros" ja "sama vuosi".\nHaluatko silti jatkaa?}
translate U TwinCriteriaConfirm {scidCommunity: Vahvista tupla-asetukset}
translate U TwinChangeTag "Muuta seuraavat merkinnät:\n\n"
translate U AllocRatingDescription "Tämä komento käyttää oikeinkirjoitustiedostoa määrittääkseen Elo-luvut tietokannan peleille. Mikäli pelaajalla ei ole voimassa olevaa lukua, käytetään oikeinkirjoitustiedostossa olevaa lukua peliajankohtana - mikäli sellainen on olemassa."
translate U RatingOverride "Kirjoita yli olemassaolevat luvut?"
translate U AddRatings "Lisää vahvuusluvut:"
translate U AddedRatings {Scid lisäsi $r Elo-lukua $g peliin.}

#Bookmark editor
translate U NewSubmenu "Uusi alivalikko"

# Comment editor:
translate U AnnotationSymbols  {Annotaatiosymbolit:}
translate U NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate U Comment {Kommentti:}
translate U Format {Muoto}
translate U Bold {Lihavoitu}
translate U Italic {Kursiivi}
translate U Underline {Korostaa}
translate U TextColor {Tekstin väri...}
translate U CommentDefaultColor {Kommentin oletusväri...}
translate U CommentFont {Fontti...}
translate U RemoveFormatting {Poista muotoilu}
translate U Family {Perhe}
translate U Size {Koko}
translate U FontSizeWarning {Fonttikoon on oltava positiivinen kokonaisluku.}
translate U Green {Vihreä}
translate U Blue {Sininen}
translate U Red {Punainen}
translate U Brown {Ruskea}
translate U CustomColor {Mukautettu väri...}
translate U InsertMark {Lisää merkintä}
translate U InsertMarkHelp {
Lisää/poista merkintä: Valitse väri, tyyppi, ruutu.
Lisää/poista nuoli: Hiiren kakkosnapilla kaksi ruutua.
}

# Nag buttons in comment editor:
translate U GoodMove {Hyvä siirto}
translate U PoorMove {Huono siirto}
translate U ExcellentMove {Erinomainen siirto}
translate U Blunder {Virhe (Blunder)}
translate U InterestingMove {Mielenkiintoinen siirto}
translate U DubiousMove {Epäilyttävä siirto}
translate U WhiteDecisiveAdvantage {Valkealla on ratkaiseva etu}
translate U BlackDecisiveAdvantage {Mustalla on ratkaiseva etu}
translate U WhiteClearAdvantage {Valkealla on selvä etu}
translate U BlackClearAdvantage {Mustalla on selvä etu}
translate U WhiteSlightAdvantage {Valkealla on hieman etua}
translate U BlackSlightAdvantage {Mustalla on hieman etua}
translate U WhiteCrushing {Valkoisella on murskausetu}
translate U BlackCrushing {Mustalla on murskaava etu}
translate U Equality {Tasa-asema}
translate U Unclear {Epäselvä}
translate U Diagram {Kaavio}
translate U OnlyMove {Vain liikkua}
translate U ActiveEquality {Samat mahdollisuudet, aktiivinen asema}
translate U WhiteInitiative {Valkoisella on aloite}
translate U BlackInitiative {Mustalla on aloite}
translate U WhiteAttack {Valkoinen hyökkää}
translate U BlackAttack {Musta hyökkää}
translate U BetterIs {Parempi on}
translate U WorseMove {Huonompi liike}
translate U EquivalentMove {Vastaava liike}

# Board search:
translate U BoardSearch {Asemahaku}
translate U FilterOperation {Operaatio nykyiselle suodattimelle:}
translate U SearchAllOpenDatabases {Kaikki avoimet tietokannat}
translate U SearchAllSkipped {Haku lopetettiin virheen jälkeen. %d avointa tietokantaa ei haettu.}

# Choosing the databases a search runs on:
translate U SelectDatabases {Tietokannat}
translate U DBSelectTitle {Haettavat tietokannat}
translate U SelectDBPreset {Esiasetus:}
translate U DBColumnName {Nimi}
translate U DBColumnStatus {Status}
translate U DBColumnGames {Pelit}
translate U DBColumnMemory {Muisti}
translate U DBColumnFile {Tiedosto}
translate U DBColumnFolder {Kansio}
translate U DBStatusOpen {Avaa #%s}
translate U DBStatusClosed {Ei auki}
translate U DBSelectNone {Tietokantaa ei ole valittu}
translate U DBSelectOne {%s (Tietokanta %s)}
translate U DBSelectOneClosed {%s (ei auki)}
translate U DBSelectMany {%s tietokannat - %s ei auki}
translate U DBSelectPicked {%s valittu - %s ei auki}
translate U DBSelectSearchMany {Haetaan %s tietokantojen suodattimia.}
translate U DBSelectFailedOpen {%s tietokantaa ei voitu avata eikä niistä haettu: %s}
translate U DBSelectSets {Näkymät}
translate U DBSelectSetsHint {Näkymä näyttää yhden haun tulokset useista tietokannoista. Tarkenna sitä etsimällä sen sisältä uudelleen.}
translate U DBSelectSet {Näytä}
translate U DBSelectSetUse {Hae tästä näkymästä}
translate U DBSelectSetClose {Sulje näkymä}
translate U MergedListTitle {Yhdistetty pelilista}
translate U MergedViewTitle {Näytä %s}
translate U MergedPrev {Edellinen sivu}
translate U MergedNext {Seuraava sivu}
translate U MergedStatus {%s tietokannat, %s pelit; mieli %s}
translate U Number {määrätä}
translate U MergedCopyPgn {Kopioi pelejä PGN-muodossa}
translate U MergedOneList {Yksi lista oletuksena}
translate U MergedDatabases {Tietokannat (%s)}
translate U MergedPagerAuto {Automaattinen (%s riviä)}
translate U MergedPagerAll {Kaikki pelit}
translate U MergedPagerCustom {Mukautettu… %s}
translate U MergedPagerCustomAsk {Mukautettu…}
translate U MergedPagerRows {Pelit per sivu:}
translate U MergedPagerPage {Sivu %s / %s}
translate U MergedMembersTitle {Tietokannat}
translate U MergedMembersAdd {Lisää tietokanta…}
translate U MergedMembersRemove {Poistaa}
translate U MergedNoSet {Tämä näkymä ei ole haun tulos, joten sillä ei ole muokattavaa tietokantaa.}
translate U MergedChainGone {Tämän näkymän luoneet haut ovat käytettävissä, joten tietokantaa ei voida tuoda samaan tulokseen.}
translate U MergedReplay {Sovelletaan hakuja kohteelle %s}
translate U MergedStaleDatabase {Tämän luettelon tietokanta suljettiin. Hae uudelleenäksesi luettelon.}
translate U MergedFlagFailed {%s / %s pelejä ei voitu muuttaa: %s}
translate U SearchSetName {Näytä %s · %s}
translate U DBPresetReplace {Tämänniminen esiasetus on olemassa – Tallenna korvaa sen.}
translate U DBPresetHint {Esitäytetty valituista tietokannoista; muokkaa nimeä ja tallenna toinen esiasetus samoihin tietokantoihin.}
translate U DBPresetDelete {Poistetaanko esiasetus "%s"?}
translate U SearchResultGone {Peli, josta tämä tulos on peräisin, ei ole enää tässä tietokannassa.}
translate U FilterAnd {AND (rajoita suodatinta)}
translate U FilterOr {OR (Lisää suodattimeen)}
translate U FilterIgnore {IGNORE (Alusta suodatin)}
translate U FilterInvert {Käänteinen}
translate U SearchType {Hakutapa:}
translate U SearchBoardExact {Täsmällinen (kaikki nappulat samoissa ruuduissa)}
translate U SearchBoardPawns {Sotilaat (sama materiaali, sotilaat samoissa ruuduissa)}
translate U SearchBoardFiles {Rivit (sama materiaali, sotilaat samoilla riveillä)}
translate U SearchBoardAny {Kaikki (sama materiaali, sotilaat ja upseerit missä tahansa)}
translate U SearchInRefDatabase { Etsi referenssikannasta }
translate U LookInVars {Etsi myös muunnelmista}

# Moves search:
translate U MovesSearchHint {SAN liikkuu järjestyksessä, mm. e4 e5 nf3. "?" sopii mihin tahansa liikkeeseen.}
translate U LastMoveIsMate {Viimeinen siirto on kaveri}

# Material search:
translate U MaterialSearch {Materiaalhaku}
translate U Material {Materiaali}
translate U Patterns {Tunnusmerkit}
translate U Zero {Nolla}
translate U Any {Kaikki}
translate U CurrentBoard {Nykyinen lauta}
translate U CommonEndings {Yleiset loppupelit}
translate U CommonPatterns {Yleiset tunnusmerkit}
translate U MaterialDiff {Materiaaliero}
translate U squares {ruudut}
translate U SameColor {Sama väri}
translate U OppColor {Vastaväri}
translate U Either {Molemmat}
translate U MoveNumberRange {Siirtonumerot}
translate U MatchForAtLeast {Yhteisenä vähintään}
translate U HalfMoves {puolisiirtoa}

# Common endings in material search:
translate U EndingPawns {Sotilasloppupelit}
translate U EndingRookVsPawns {Torni vs. sotilas(-aat)}
translate U EndingRookPawnVsRook {Torni ja 1 sotilas vs. torni}
translate U EndingRookPawnsVsRook {Torni ja sotilaita vs. torni}
translate U EndingRooks {Torni vs. torni}
translate U EndingRooksPassedA {Torni vs. torni ja a-vapaasotilas}
translate U EndingRooksDouble {Nelitorniloppupelit}
translate U EndingBishops {Lähetti vs. lähetti}
translate U EndingBishopVsKnight {Lähetti vs. ratsu}
translate U EndingKnights {Ratsu vs. ratsu}
translate U EndingQueens {Kuningatar vs. kuningatar}
translate U EndingQueenPawnVsQueen {Kuningatar ja 1 sotilas vs. kuningatar}
translate U BishopPairVsKnightPair {Kaksi lähettiä vs. kaksi ratsua keskipelissä}

# Common patterns in material search:
translate U PatternWhiteIQP {Valkea IQP}
translate U PatternWhiteIQPBreakE6 {Valkea IQP: d4-d5 murto vs. e6}
translate U PatternWhiteIQPBreakC6 {Valkea IQP: d4-d5 murto vs. c6}
translate U PatternBlackIQP {Musta IQP}
translate U PatternWhiteBlackIQP {Valkea IQP vs. musta IQP}
translate U PatternCoupleC3D4 {Valkea c3+d4 eristetty sotilaspari}
translate U PatternHangingC5D5 {Musta riippuvat sotilaat c5 ja d5}
translate U PatternMaroczy {Maroczy-keskusta (sotilaat c4 ja e4)}
translate U PatternRookSacC3 {Tornin uhraus c3:een}
translate U PatternKc1Kg8 {O-O-O vs. O-O (Kc1 vs. Kg8)}
translate U PatternKg1Kc8 {O-O vs. O-O-O (Kg1 vs. Kc8)}
translate U PatternLightFian {Vaalearuutuiset sivustoinnit (lähetti g2 vs. lähetti b7)}
translate U PatternDarkFian {Tummaruutuiset sivustoinnit (lähetti b2 vs. lähetti g7)}
translate U PatternFourFian {Neljä sivustointia (Lähetit b2,g2,b7,g7)}

# Game saving:
translate U SaveExtraTagsHint {Lisätunnisteet: (esimerkkimuoto: Annotaattori "Anand, V")}
translate U Today {Tänään}
translate U ClassifyGame {Luokittele peli}

# Setup position:
translate U EmptyBoard {Tyhjä lauta}
translate U InitialBoard {Alkuasema}
translate U Chess960Position: {Shakki960 paikka (0-959):}
translate U SideToMove {Siirtovuorossa}
translate U MoveNumber {Siirto nro}
translate U Castling {Linnoitus}
translate U EnPassantFile {Ohestalyönti}
translate U ClearFen {Tyhjennä FEN}
translate U PasteFen {Liitä FEN}

translate U SaveAndContinue {Tallenna ja jatka}
translate U DiscardChangesAndContinue {Hylkää mutokset\nja jatka}
translate U GoBack {Takaisin}

# Replace move dialog:
translate U ReplaceMove {Korvaa siirto}
translate U AddNewVar {Lisää uusi muunnelma}
translate U NewMainLine {Uusi päämuunnelma}
translate U ReplaceMoveMessage {Siirto on jo olemassa.

Voit korvata sen ja poistaa samalla kaiki seuraavat siirrot tai lisätä siirtosi uutena muunnelmana.

(Jos et halua nähdä tätä varoitusta jatkossa, muuta toiminto "Kysy ennen korvaamista" valikosta.)}

# Make database read-only dialog:
translate U ReadOnlyDialog {Jos muutat tämän kannan vain luku -moodiin, mitään muutoksia ei sallita.
Pelejä ei voi tallentaa tai korvata, eikä poistomerkintöjä muuttaa.
Kaikki tekemäsi ECO-luokitukset ja lajittelut ovat tilapäisiä.

Voit helposti muuttaa kannan takaisin kirjoitusmoodiin sulkemalla ja avaamalla sen uudestaan.

Haluatko varmasti muuttaa kannan vain luku -moodiin?}

# Clear game dialog:
translate U ClearGameDialog {Tätä peliä on muutettu.

Haluatko jatkaa ja hylätä kaikki tehdyt muutokset?
}

# Exit dialog:
translate U ExitDialog {Haluatko todella sulkea Scidin?}
translate U ExitUnsaved {Seuraavissa kannoissa on tallentamattomia muutoksia. Jos lopetat, muutokset menetetään.}

# Import window:
translate U PasteCurrentGame {Liitä nykyinen peli}
translate U ImportHelp1 {Syötä tai liitä peli ylläolevaan kehykseen PGN-muodossa.}
translate U ImportHelp2 {Pelin tuonnissa ilmenneet virheet näytetään tässä.}
translate U OverwriteExistingMoves {Kirjoitetaanko vanhojen siirtojen päälle?}

# ECO Browser:
translate U ECOAllSections {Kaikki ECO-osiot}
translate U ECOSection {ECO-osio}
translate U ECOSummary {Yhteenveto:}
translate U ECOFrequency {Alikoodien yleisyys:}

# Opening Report:
translate U OprepReportFor {Raportti kohteelle}
translate U OprepTitle {Avausraportti}
translate U OprepReport {Raportti}
translate U OprepGenerated {Luonut:}
translate U OprepStatsHist {Tilastot ja historia}
translate U OprepStats {Tilastot}
translate U OprepStatAll {Kaikki raportin pelit}
translate U OprepStatBoth {Molemmilla vahvuusluku}
translate U OprepStatSince {alkaen}
translate U OprepOldest {Vanhimmat pelit}
translate U OprepNewest {Uusimmat pelit}
translate U OprepPopular {Nykyinen suosio}
translate U OprepFreqAll {Yleisyys kaikkina vuosina:   }
translate U OprepFreq1   {Viimeisimpänä vuotena: }
translate U OprepFreq5   {Viimeisimpinä 5 vuotena tähän päivään: }
translate U OprepFreq10  {Viimeisimpinä 10 vuotena tähän päivään: }
translate U OprepEvery {kerran joka %u pelissä}
translate U OprepUp {ylös %u%s kaikista vuosista}
translate U OprepDown {alas %u%s kaikista vuosista}
translate U OprepSame {ei muutosta kaikista vuosista}
translate U OprepMostFrequent {Yleisimmät pelaajat}
translate U OprepMostFrequentOpponents {Yleisimmät vastustajat}
translate U OprepRatingsPerf {Vahvuusluvut ja suoritusluvut}
translate U OprepAvgPerf {Keskivahvuudet ja -suoritusluvut}
translate U OprepWRating {Valkean vahvuusluku}
translate U OprepBRating {Mustan vahvuusluku}
translate U OprepWPerf {Valkean suoritusluku}
translate U OprepBPerf {Mustan suoritusluku}
translate U OprepHighRating {Pelit, joilla korkein keskivahvuus}
translate U OprepTrends {Tulostrendit}
translate U OprepResults {Tulosten pituudet ja yleisyys}
translate U OprepLength {Pelin pituus}
translate U OprepFrequency {Yleisyys}
translate U OprepWWins {Valkea voittaa: }
translate U OprepBWins {Musta voittaa: }
translate U OprepDraws {Tasapeli:      }
translate U OprepWholeDB {koko tietokanta}
translate U OprepShortest {Lyhimmät voitot}
translate U OprepMovesThemes {Siirrot ja teemat}
translate U OprepMoveOrders {Siirtojärjestykset raportin asemaan}
translate U OprepMoveOrdersOne \
  {Vain yksi siirtojärjestys, jolla tähän asemaan on päädytty:}
translate U OprepMoveOrdersAll \
  { %u siirtojärjestystä johti tähän asemaan:}
translate U OprepMoveOrdersMany \
  {%u siirtojärjestystä johti tähän asemaan. Yleisimmät %u ovat:}
translate U OprepMovesFrom {Siirrot raportin asemasta}
translate U OprepMostFrequentEcoCodes {Yleisimmät ECO-koodit}
translate U OprepThemes {Asemalliset teemat}
translate U OprepThemeDescription {Teemojen yleisyys ensimmäisissä %u siirrossa}
translate U OprepThemeSameCastling {Linnoitukset samalle puolelle}
translate U OprepThemeOppCastling {Linnoitukset vastakkaisille puolille}
translate U OprepThemeNoCastling {Kumpikaan ei linnoita}
translate U OprepThemeKPawnStorm {Kuningassivustan sotilasvyöry}
translate U OprepThemeQueenswap {Kuningatarten vaihto}
translate U OprepThemeWIQP {Valkean eristetty kuningatarsotilas}
translate U OprepThemeBIQP {Mustan eristetty kuningatarsotilas}
translate U OprepThemeWP567 {Valkean sotilas 5./6./7. rivillä}
translate U OprepThemeBP234 {Mustan sotilas 2./3./4. rivillä}
translate U OprepThemeOpenCDE {Avoin c/d/e-linja}
translate U OprepTheme1BishopPair {Lähettipari vain toisella}
translate U OprepEndgames {Loppupelit}
translate U OprepReportGames {Raportin pelit}
translate U OprepAllGames    {Kaikki pelit}
translate U OprepEndClass {Materiaali pelin lopussa}
translate U OprepTheoryTable {Teoriataulukko}
translate U OprepTableComment {Luotu %u korkeimmalle rankatusta pelistä.}
translate U OprepExtraMoves {Erikoisesti huomioitavat siirrot teoriataulukossa}
translate U OprepMaxGames {Maksimimäärä pelejä teoriataulukossa}
translate U OprepMergeMoves {Yhdistettyjen pelien siirtoraja}
translate U OprepMergeUnique {Yhdistä vain ainutlaatuisia pelejä}
translate U OprepViewHTML {Näytä HTML}

# Player Report:
translate U PReportTitle {Pelaajaraportti}
translate U PReportColorWhite {valkeilla}
translate U PReportColorBlack {mustilla}
translate U PReportMoves { %s jälkeen}
translate U PReportOpenings {Avaukset}
translate U PReportClipbase {Tyhjennä leikekanta ja kopioi suodatetut pelit siihen}

# Piece Tracker window:
translate U TrackerSelectSingle {Hiiren ykkösnappi valitsee tämän nappulan.}
translate U TrackerSelectPair {Hiiren ykkösnappi valitsee tämän nappulan; kakkosnappi valitsee myös toisen samanlaisen.}
translate U TrackerSelectPawn {Hiiren ykkösnappi valitsee tämän sotilaan; kakkosnappi valitsee kaikki 8 sotilasta.}
translate U TrackerStat {Tilastot}
translate U TrackerGames {% peleistä, joissa siirto ruutuun}
translate U TrackerTime {% ajasta kussakin ruudussa}
translate U TrackerMoves {Siirrot}
translate U TrackerMovesStart {Seuranta alkaa siirrosta:}
translate U TrackerMovesStop {Seuranta loppuu siirtoon:}

# Game selection dialogs:
translate U SelectAllGames {Kaikki tietokannan pelit}
translate U SelectFilterGames {Vain suodatetut pelit}
translate U SelectTournamentGames {Vain nykyisen turnauksen pelit}
translate U SelectOlderGames {Vain vanhemmat pelit}

# Delete Twins window:
translate U TwinsNote {Peli on tupla jonkin toisen pelin kanssa: Peleillä on samat pelaajat ja lisäksi alla määritetyt kriteerit täyttyvät. Kun tuplapari löytyy, lyhyempi peleistä poistetaan. Vihje: Kannattaa tarkistaa kannan oikeinkirjoitus ennen tuplien poistoa, koska monien pelaajien nimistä on useita kirjoitustapoja. }
translate U TwinsCriteria {Kriteerit: Tuplissa täytyy olla...}
translate U TwinsWhich {Mitä pelejä tarkastellaan}
translate U TwinsColors {Samat pelaajien värit?}
translate U TwinsEvent {Sama tapahtuma (turnaus)?}
translate U TwinsSite {Sama paikka?}
translate U TwinsRound {Sama kierros?}
translate U TwinsYear {Sama vuosi?}
translate U TwinsMonth {Sama kuukausi?}
translate U TwinsDay {Sama päivä?}
translate U TwinsResult {Sama tulos?}
translate U TwinsECO {Sama ECO-koodi?}
translate U TwinsMoves {Samat siirrot?}
translate U TwinsPlayers {Verrataan pelaajien nimiä:}
translate U TwinsPlayersExact {Täsmälleen samat}
translate U TwinsPlayersPrefix {Ensimmäiset 4 kirjainta}
translate U TwinsWhen {Tuplia poistettaessa:}
translate U TwinsSkipShort {Ohita kaikki alle 5 siirron pelit?}
translate U TwinsUndelete {Ensin kumoa kaikkien pelien poisto?}
translate U TwinsSetFilter {Aseta suodatin näyttämään kaikki poistetut tuplat?}
translate U TwinsComments {Säilytä aina pelit, joissa on kommentteja?}
translate U TwinsVars {Säilytä aina pelit, joissa on muunnelmia?}
translate U TwinsDeleteWhich {Mikä peli poistetaan:}
translate U TwinsDeleteShorter {Lyhyempi}
translate U TwinsDeleteOlder {Pienempi numero pelilistauksessa}
translate U TwinsDeleteNewer {Suurempi numero pelilistauksessa}
translate U TwinsDelete {Poista pelit}

# Name editor window:
translate U NameEditType {Muokattavan nimen tyyppi}
translate U NameEditSelect {Muokattavat pelit}
translate U NameEditReplace {Korvaa}
translate U NameEditWith {kanssa}
translate U NameEditMatches {Osumat: Tee valinta painamalla Ctrl+1 - Ctrl+9}
translate U NameEditWildcard {Jokerimerkki nimille: * = mitkä tahansa merkit (1* = alkaa 1:llä, *Whelan = päättyy Whelan)}

# Check games window:
translate U CheckGames {Tarkista pelit}
translate U CheckGamesWhich {Tarkista pelit}
translate U CheckAll {Kaikki pelit}
translate U CheckSelectFilterGames {Vain suodattimen pelit}

# Classify window:
translate U Classify {Luokittele}
translate U ClassifyWhich {Mitkä pelit ECO-luokitellaan}
translate U ClassifyAll {Kaikki pelit (kirjoita yli vanhat ECO-koodit)}
translate U ClassifyYear {Viimeisimmän vuoden aikana pelatut}
translate U ClassifyMonth {Viimeisimmän kuukauden aikana pelatut}
translate U ClassifyNew {Vain pelit, joilla ei ole ECO-koodia entuudestaan}
translate U ClassifyCodes {Käytettävät ECO-koodit}
translate U ClassifyBasic {Vain standardit ECO-koodit ("B12", ...)}
translate U ClassifyExtended {Scid-laajennukset ("B12j", ...)}
translate U ClassifyResult {ECO-luokitus valmis: $result game(s) päivitetty.}

# Compaction:
translate U NameFile {Nimitiedosto}
translate U GameFile {Pelitiedosto}
translate U Names {Nimet}
translate U Unused {Käyttämätön}
translate U SizeKb {Koko (kb)}
translate U CurrentState {Nykyinen status}
translate U AfterCompaction {Tiivistämisen jälkeen}
translate U CompactNames {Tiivistä nimitiedosto}
translate U CompactGames {Tiivistä pelitiedosto}
translate U NoUnusedNames "Ei käyttämättömiä nimiä, nimitiedosto on valmiiksi täysin tiivistetty."
translate U NoUnusedGames "Pelitiedosto on valmiiksi täysin tiivistetty."
translate U GameFileCompacted {Pelitiedosto tietokannalle on tiivistetty.}

# Sorting:
translate U SortCriteria {Kriteerit}
translate U AddCriteria {Lisää kriteeri}
translate U CommonSorts {Yleiset lajittelut}
translate U Sort {Lajittele}

# Exporting:
translate U AddToExistingFile {Lisää pelit olemassaolevaan tiedostoon?}
translate U ExportComments {Vie kommentit?}
translate U ExportVariations {Vie muunnelmat?}
translate U IndentComments {Sisennä kommentit?}
translate U IndentVariations {Sisennä muunnelmat?}
translate U ExportColumnStyle {Saraketyyli (siirto per rivi)?}
translate U ExportSymbolStyle {Symboolit annotaatioissa:}
translate U ExportStripMarks {Poista ruutu-/nuolimerkit kommenteista?}
translate U OptionsExportEol {Rivien päätteet:}
translate U OptionsExportEolNative {Alkuperäinen}
translate U OptionsPGNExport {PGN-vienti}
translate U OptionsTagOrderIntro {Jäljellä olevien PGN-tunnisteiden järjestys peliä kirjoitettaessa. Seven Tag Roster kirjoitetaan aina ensin PGN-standardin mukaisesti.}
translate U OptionsTagOrderStr {Seitsemän tunnisteen luettelo (kiinteä): Tapahtuma, sivusto, päivämäärä, kierros, valkoinen, musta, tulos}
translate U OptionsTagOrderWhite {Valkoinen arvosana}
translate U OptionsTagOrderBlack {Musta arvosana}
translate U OptionsTagOrderOthers {Muut tunnisteet}
translate U OptionsTagOrderSort {Lajittele muut tunnisteet aakkosjärjestykseen (muuten alkuperäinen järjestys)}
translate U Up {Ylös}
translate U Down {Alas}

# Goto game/move dialogs:
translate U LoadGameNumber {Ladattavan pelin numero:}
translate U GotoMoveNumber {Siirry siirtoon nro:}

# Copy games dialog:
translate U CopyAllGames {Kopioi kaikki pelit kohteeseen}
translate U CopyGames {Kopioi pelit}
translate U CopyConfirm {
 Haluatko varmasti kopioida suodattimen [::utils::thousands $nGamesToCopy] pelit
 tietokannasta "$fromName"
 tietokantaan "$targetName"?
}
translate U CopyErr {Ei voi kopioida}
translate U CopyErrSource {lähdekanta}
translate U CopyErrTarget {kohdekanta}
translate U CopyErrNoGames {ei sisällä pelejä suodattimessa}
translate U CopyErrReadOnly {on vain-luku}
translate U CopyErrNotOpen {ei ole auki}

# Colors:
translate U LightSquares {Vaaleat ruudut}
translate U DarkSquares {Tummat ruudut}
translate U PickColorFromScreen {Valitse väri näytöltä}
translate U SaveCurrentColors {Tallenna nykyiset värit}
translate U SaveCurrentColorsHint {Lisää nykyiset taulun värit esiasetusluetteloon}
translate U RemoveSavedColor {Poista tämä tallennettu värien esiasetus}
translate U ColorPresetExists {Nämä värit on jo tallennettu esiasetuksina %d}
translate U SelectedSquares {Valitut ruudut}
translate U SuggestedSquares {Siirtoehdotusten ruudut}
translate U WhitePieces {Valkeat nappulat}
translate U BlackPieces {Mustat nappulat}
translate U WhiteBorder {Valkea reuna}
translate U BlackBorder {Musta reuna}

# Novelty window:
translate U FindNovelty {Etsi uutuus}
translate U Novelty {Uutuus}
translate U NoveltyInterrupt {Uutuuksien etsintä keskeytetty}
translate U NoveltyNone {Ei uutuuksia}
translate U NoveltyHelp {
Scid löytää pelin ensimmäisen siirron, joka johtaa sellaiseen asemaan, jota ei löydy valitusta tietokannasta tai ECO-avauskirjasta.
}

# Sounds configuration:
translate U SoundsFolder {Äänitiedostojen hakemisto}
translate U SoundsFolderHelp {Hakemistosta pitää löytyä tiedostot King.wav, a.wav, 1.wav, jne}
translate U SoundsTheme {Ääniteema}
translate U SoundsThemeDefault {Oletus (Scid)}
translate U SoundsThemeHelp {Siirto-/tapahtumaäänet tulevat valitusta teemasta. Voit lisätä mukautetun teeman kopioimalla omia ääniäsi sisältävän kansion teemahakemistoon.}
translate U SoundsAnnounceOptions {Siirtoilmoitusasetukset}
translate U SoundsAnnounceNew {Ilmoita uudet siirrot}
translate U SoundsMoveSoundOnly {Vain siirtoääni (poista ilmoitukset käytöstä)}
translate U SoundsAnnounceForward {Ilmoita, kun siirrytään eteenpäin yksi siirto}
translate U SoundsAnnounceBack {Ilmoita, kun siirrytään taaksepäin yksi siirto}
translate U SoundsAnnotationCues {Äänimerkkejä huomautuksille (!!, !, !?, ?!, ?, ??) ja kommenteille eteenpäin siirryttäessä}
translate U SoundsSoundDisabled {Scid ei löytänyt Snack-äänipakettia käynnistyksen yhteydessä;\nÄäni on poistettu käytöstä.}

# Upgrading databases:
translate U Upgrading {Päivitys}
translate U ConfirmOpenNew {
Tämä on vanhaa muotoa (Scid 3) oleva tietokanta, jota ei voi avata Scid 4:ssä. Uusi (Scid 4) versio on jo luotu, haluatko avata sen?
}
translate U ConfirmUpgrade {
Tämä on vanhaa muotoa (Scid 3) oleva tietokanta. Uuden muotoinen kanta täytyy luoda ennen kuin voit käyttää sitä Scid 4:ssä.

Päivitys luo uuden version tietokannasta ja poistaa sen jälkeen alkuperäisen.

Päivitys voi kestää jonkin aikaa, mutta se täytyy tehdä vain kerran. Mikäli päivitys kestää liian pitkään, voit keskeyttää sen.

Haluatko päivittää tämän tietokannan nyt?
}

# Recent files options:
translate U RecentFilesMenu {Viimeaikaisten tiedostojen lkm Tiedosto-valikossa}
translate U RecentFilesExtra {Viimeaikaisten tiedostojen lkm extra-alivalikossa}

# My Player Names options:
translate U MyPlayerNamesDescription {Lisää alle käyttämäsi pelaajanimet, yksi nimi per rivi. Voit käyttää villikortteja (esim. "?" korvaa yksittäisen merkin, "*" korvaa kuinka monta peräkkäistä merkkiä hyvänsä).
Aina kun Scid lataa pelin, jossa on käyttämäsi pelaajanimi, peli näytetään pelaajan näkökulmasta. Tarvittaessa lauta käännetään niin, että musta pelaa alhaalta ylös.
}

# Computer Tournament:
translate U configComp {Määritä turnaus}
translate U Tournament {Turnaus}
translate U Available {Saatavilla}
translate U Selected {Valittu}
translate U RoundRobin {Round Robin}
translate U Gauntlet {Gauntlet}
translate U CompGameNext {Seuraava peli:}
translate U TimeperGame {Aika per peli}
translate U TimeperMove {Aika per siirto}
translate U compStoreTime {Varastoaika:}
translate U Clock {Kello}
translate U compConcurrent {Samanaikaiset pelit:}
translate U compShowBoards {Näytä taulut}
translate U compCarousel {Karusellijärjestelmä}
translate U compSaveEval {Tallenna arviointi}
translate U compCanceledGames {Peruutetut tai aikakatkaistut pelit:}
translate U Replay {Uusinta}
translate U compStart {Aloita}
translate U compSave {Tallenna jokaisen pelin jälkeen}
translate U compStop {Pysäytä pelin päätyttyä}
translate U compRunning {Turnaus käynnissä}
translate U Restart {Käynnistä uudelleen}
translate U compFinished {Turnaus päättynyt}
translate U compStopped {Turnaus pysähtyi}
translate U compForceDraw {Pakotettu tasapeli}
translate U compForceResign {Pakota eroamaan}
translate U compAfterMove {Siirron jälkeen:}
translate U compNumMoves {Liikkeiden määrä:}
translate U compScoreLess {Pisteet <:}
translate U compScoreGreater {Pisteet >:}
translate U compRepeatReverse {Toista taaksepäin}

#Coach
translate U showblunderexists {näytä virheet}
translate U showblundervalue {näytä virheen pistearvo}
translate U showscore {näytä tulos}
translate U coachgame {valmennus}
translate U white {valeilla}
translate U black {mustilla}
translate U both {molemmilla}
translate U configurePlayEngine {Pelaa versus Engine}
translate U UseChessClock {Käytä shakkikelloa}
translate U Play {Pelaa}
translate U Noblunder {Ei virhe}
translate U blunder {virhe}
translate U Noinfo {-- Ei info --}
translate U moveblunderthreshold {sirto on virhe, jos tappio on enemmän kuin}
translate U limitanalysis {rajoita koneanalyysin aikaa}
translate U seconds {sekuntia}
translate U Abort {Keskeytä}
translate U Resume {Jatka}
translate U OutOfOpening {Ei avauskirjastossa}
translate U NotFollowedLine {Et seurannut avauslinjaa}
translate U DoYouWantContinue {Haluatko jatkaa?}
translate U CoachIsWatching {Valmentaja seuraa}
translate U Ponder {Jatkuva analyysi}
translate U LimitELO {Rajoita ELO-vahvuus}
translate U DubiousMovePlayedTakeBack {Epäilyttävä siirto, haluatko peruuttaa sen?}
translate U WeakMovePlayedTakeBack {Heikko siirto, haluatko peruuttaa sen?}
translate U BadMovePlayedTakeBack {Huono siirto, haluatko peruuttaa sen?}
translate U Iresign {Luovutan}
translate U ResultSaved {Tulos tallennettu}
translate U yourmoveisnotgood {siirtosi ei ole hyvä}
translate U EndOfVar {Muunnelman loppu}
translate U Openingtrainer {Avausvalmentaja}
translate U DisplayCM {Näytä ehdokassiirrot}
translate U DisplayCMValue {Näytä ehdokassiirtojen arvot}
translate U DisplayOpeningStats {Näytä tilastot}
translate U ShowReport {Näytä raportti}
translate U NumberOfGoodMovesPlayed {hyviä siirtoja}
translate U NumberOfDubiousMovesPlayed {epäilyttäviä siirtoja}
translate U NumberOfMovesPlayedNotInRepertoire {siirtoja, jotka eivät ole repertuaarissa}
translate U NumberOfTimesPositionEncountered {kerta asemassa}
translate U PlayerBestMove  {Salli vain parhaat siirrot}
translate U OpponentBestMove {Vastustaja pelaa parhaita siirtoja}
translate U OnlyFlaggedLines {Vain merkityt muunnelmat}
translate U resetStats {Nollaa tilastot}
translate U Repertoiretrainingconfiguration {Repertuaarivalmennuksen asetukset}
translate U Loadingrepertoire {Lataa repertuaari}
translate U Movesloaded {Siirrot ladattu}
translate U Repertoirenotfound {Repertuaaria ei löydy}
translate U Openfirstrepertoirewithtype {Avaa ensimmäinen repertuaari, jonka kuvake/tyyppi on oikealla}
translate U Movenotinrepertoire {Siirtoa ei löydy repertuaarista}
translate U PositionsInRepertoire {Asemat repertuaarissa}
translate U PositionsNotPlayed {Asemat, joita ei pelattu}
translate U PositionsPlayed {Pelatut asemat}
translate U Success {Onnistuminen}
translate U DubiousMoves {Epäilyttävät siirrot}
translate U OutOfRepertoire {Ei repertuaarissa}
translate U ConfigureTactics {Taktiikka-asetukset}
translate U ResetScores {Nollaa tulokset}
translate U LoadingBase {Ladataan kantaa}
translate U Tactics {Taktiikat}
translate U ShowSolution {Näytä ratkaisu}
translate U NextExercise {Seuraava harjoitus}
translate U PrevExercise {Edellinen harjoitus}
translate U StopTraining {Lopeta harjoittelu}
translate U Next {Seuraava}
translate U ResettingScore {Nollataan tulokset}
translate U LoadingGame {Ladataan peli}
translate U MateFound {Matti löytyi}
translate U BestSolutionNotFound {Paras ratkaisu ei löytynyt!}
translate U MateNotFound {Matti ei löytynyt}
translate U ShorterMateExists {On lyhyempikin matti}
translate U ScorePlayed {Tulos}
translate U Expected {odotustulos}
translate U ChooseTrainingBase {Valitse harjoituskanta}
translate U Thinking {Thinking}
translate U AnalyzeDone {Analyysi valmis}
translate U WinWonGame {Voita voittoasema}
translate U TacticsEngineStartFail {Taktisen moottorin käynnistys epäonnistui: %s}
translate U TacticsEngineGone {Taktinen moottori pysähtyi: %s}
translate U TacticsNoAssessment {Moottori ei antanut arviota tästä asemasta}
translate U Lines {Muunnelmat}
translate U ConfigureUCIengine {UCI-moottorin asetukset}
translate U SpecificOpening {Tietty avaus}
translate U StartNewGame {Aloita uusi peli}
translate U Opening {Avaus}
translate U StartFromCurrentPosition {Aloita tämänhetkisestä asemasta}
translate U ShowDigitalClock {Show digital clock}
translate U ClockFromGame {Start from the time recorded in the game}
translate U ClocksContinued {Clocks continued from the game}
translate U ClocksRestarted {Clocks restarted}
translate U FixedDepth {Kiinteä syvyys}
translate U Nodes {Noodit}
translate U Depth {Syvyys}
translate U Time {Aika} 
translate U SecondsPerMove {sekuntia per siirto}
translate U Engine {Moottori}
translate U TimeMode {Aikamoodi}
translate U TimeBonus {Aika + bonus}
translate U TimeMin {min}
translate U TimeSec {s}
translate U AllExercisesDone {Kaikki harjoitukset tehty}
translate U FindOpeningErrors {Etsi avausvirheet}
translate U MarkTacticalExercises {Merkitse taktiset harjoitukset}
translate U UseBook {Käytä avauskirjaa}
translate U MultiPV {Monia muunnelmia}
translate U Hash {Välimuisti}
translate U OwnBook {Käytä moottorin avauskirjaa}
translate U BookFile {Avauskirja}
translate U AddScoreToShortAnnotations {Lisää tulos annotaatioihin}
translate U AddScoreToAllMoves {Lisää pisteet kaikkiin liikkeisiin}
translate U Export {Vie}
translate U BookPartiallyLoaded {Kirja osittain ladattu}
# Opening names used in tacgame.tcl
translate U Reti {Reti}
translate U English {English}
translate U d4Nf6Miscellaneous {1.d4 Nf6 Miscellaneous}
translate U Trompowsky {Trompowsky}
translate U Budapest {Budapest}
translate U OldIndian {Old Indian}
translate U BenkoGambit {Benko Gambit}
translate U ModernBenoni {Modern Benoni}
translate U DutchDefence {Dutch Defence}
translate U Scandinavian {Scandinavian}
translate U AlekhineDefence {Alekhine Defence}
translate U Pirc {Pirc}
translate U CaroKann {Caro-Kann}
translate U CaroKannAdvance {Caro-Kann Advance}
translate U Sicilian {Sicilian}
translate U SicilianAlapin {Sicilian Alapin}
translate U SicilianClosed {Sicilian Closed}
translate U SicilianRauzer {Sicilian Rauzer}
translate U SicilianDragon {Sicilian Dragon}
translate U SicilianScheveningen {Sicilian Scheveningen}
translate U SicilianNajdorf {Sicilian Najdorf}
translate U OpenGame {Open Game}
translate U Vienna {Vienna}
translate U KingsGambit {King's Gambit}
translate U RussianGame {Russian Game}
translate U ItalianTwoKnights {Italian/Two Knights}
translate U Spanish {Spanish}
translate U SpanishExchange {Spanish Exchange}
translate U SpanishOpen {Spanish Open}
translate U SpanishClosed {Spanish Closed}
translate U FrenchDefence {French Defence}
translate U FrenchAdvance {French Advance}
translate U FrenchTarrasch {French Tarrasch}
translate U FrenchWinawer {French Winawer}
translate U FrenchExchange {French Exchange}
translate U QueensPawn {Queen's Pawn}
translate U Slav {Slav}
translate U QGA {QGA}
translate U QGD {QGD}
translate U QGDExchange {QGD Exchange}
translate U SemiSlav {Semi-Slav}
translate U QGDwithBg5 {QGD with Bg5}
translate U QGDOrthodox {QGD Orthodox}
translate U Grunfeld {Grünfeld}
translate U GrunfeldExchange {Grünfeld Exchange}
translate U GrunfeldRussian {Grünfeld Russian}
translate U Catalan {Catalan}
translate U CatalanOpen {Catalan Open}
translate U CatalanClosed {Catalan Closed}
translate U QueensIndian {Queen's Indian}
translate U NimzoIndian {Nimzo-Indian}
translate U NimzoIndianClassical {Nimzo-Indian Classical}
translate U NimzoIndianRubinstein {Nimzo-Indian Rubinstein}
translate U KingsIndian {King's Indian}
translate U KingsIndianSamisch {King's Indian Sämisch}
translate U KingsIndianMainLine {King's Indian Main Line}

# FICS
translate U ConfigureFics {FICS-asetukset}
translate U FICSGuest {Kirjaudu vierailijana (Guest)}
translate U FICSServerPort {Serveriportti}
translate U FICSServerAddress {IP-osoite}
translate U FICSRefresh {Päivitä}
translate U FICSTimesealPort {Timeseal portti}
translate U FICSSilence {Konsolisuodatin}
translate U FICSOffers {Tarjoukset}
translate U FICSConsole {Konsoli}
translate U FICSGames {Pelit}
translate U FICSUnobserve {Lopeta seuraaminen}
translate U FICSProfile {Näytä historia ja profiili}
translate U FICSRelayedGames {Seurattavat pelit (Relay)}
translate U FICSFindOpponent {Etsi vastustaja}
translate U FICSTakeback {Peruuta siirto}
translate U FICSTakeback2 {Peruuta 2}
translate U FICSInitTime {Alkuaika (min)}
translate U FICSIncrement {lisä per siirto (s)}
translate U FICSRatedGame {Vahvuuslaskentaan}
translate U FICSAutoColour {automaattisesti}
translate U FICSManualConfirm {vahvista}
translate U FICSFilterFormula {Suodatin kaavalla}
translate U FICSIssueSeek {Tee haku}
translate U FICSChallenge {Haasta}
translate U FICSAccept {hyväksy}
translate U FICSDecline {hylkää}
translate U FICSColour {Väri}
translate U FICSSend {lähetä}
translate U FICSConnect {yhdistä}
translate U FICSdefaultuservars {Käytä oletusmuuttujia}
translate U FICSObserveconfirm {Haluatko seurata peliä}
translate U FICSpremove {Ennakkosiirto päälle}
translate U FICSObserve {Tarkkailla}
translate U FICSRatedGames {Arvioidut pelit}
translate U FICSUnratedGames {Luokittelemattomat pelit}
translate U FICSRated {Arvioitu}
translate U FICSUnrated {Luokittelematon}
translate U FICSRegisteredPlayer {Vain rekisteröitynyt pelaaja}
translate U FICSFreePlayer {Vain ilmainen pelaaja}
translate U FICSNetError {Verkkovirhe\Ei voi muodostaa yhteyttä}
translate U OptionsFICS {FICS}
translate U FICSTerminalColor {Päätteen väri}
translate U FICSTextColor {Tekstin väri}

# Game review

# Correspondence Chess Dialogs:
translate U CCDlgCGeneraloptions {Yleiset}
translate U CCDlgLoginName  {Käyttäjätunnus:}
translate U CCDlgPassword   {Salasana:}
translate U CCDlgShowPassword {Näytä salasana}

# Rotate the board (board context menu)
translate U IERotate  {Käännä}

translate U Board {Lauta}
translate U showGameInfo {Näytä pelin tiedot}
translate U autoResizeBoard {Säädä laudan koko automaattisesti}
translate U DockTop {Siirrä ylimmäksi}
translate U DockBottom {Siirrä alimmaksi}
translate U DockLeft {Siirrä vasemmalle}
translate U DockRight {Siirrä oikealle}
translate U Undock {Vapauta lukitus}
translate U Dock {Telakoi}

# Switcher window
translate U AboutDatabase {Tietoja tästä tietokannasta}
translate U ChangeIcon {Vaihda kuvake...}
translate U NewGameListWindow {Uusi peliluettelo-ikkuna}
translate U LoadatStartup {Lataa käynnistyksen yhteydessä}

# Gamelist window
translate U ShowHideDB {Näytä/piilota tietokannat}
translate U ChangeFilter {Vaihda suodatin}
translate U ChangeLayout {Lataa/Tallenna/Muuta lajitteluehtoja ja sarakkeiden asettelua}
translate U ShowHideStatistic {Näytä/piilota tilastot}
translate U BoardFilter {Näytä vain pelit, jotka vastaavat nykyistä laudan sijaintia}
translate U CopyGameTo {Kopioi peli kohteeseen}
translate U FindBar {Etsi Baari}
translate U FindCurrentGame {Etsi nykyinen peli}
translate U DeleteGame {Poista peli}
translate U UndeleteGame {Peru pelin poisto}
translate U ResetSort {Nollaa lajittelu}
translate U LayoutExists {Asettelu '%s' on jo olemassa.}
translate U ConfirmDeleteLayout {Haluatko varmasti poistaa asettelun '%s'?}
translate U NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate U ConfirmStripGames {Poistetaanko huomautukset %d valitusta pelistä?}

translate U ConvertNullMove {Muunna nollasiirrot kommenteiksi}
translate U ExportNagComments {Kirjoita symbolit Lichess huomioimatta (parempi liike, huonompi liike...) kommentteina}
translate U SetupBoard {Asennustaulu}
translate U Rotate {Kiertää}
translate U SwitchColors {Vaihda värejä}
translate U FlipBoard {Flip Board}
translate U Board3D {3D-taulu}
translate U Board3DReset {Nollaa}
translate U Board3DResetTip {Palauta kamera oletusnäkymään}
translate U Board3DZoomIn {Lähennä}
translate U Board3DZoomOut {Loitonna}
translate U Board3DDragToRotate {Vedä kiertääksesi}
translate U Board3DScrollToZoom {Vieritä zoomaukseen}
translate U ImportPGN {Tuo PGN-peli}
translate U ImportingFiles {PGN-tiedostojen tuonti sisään}
translate U ImportingFrom {Tuodaan kohteesta}
translate U ImportingIn {Tuo pelit sisään}
translate U ChessBaseDatabases {ChessBase-tietokannat}
translate U ExportToChessBase {Vie ChessBaseen}
translate U ChessBaseExportNote {Luo ChessBase-tietokannan 2CBH-muodossa, joka avautuu ChessBase 17:ssä (2022) ja uudemmissa.}
translate U ExportingTo {Vienti kohteeseen}
translate U Exported {Vietiin}
translate U ExportLeftOut {ChessBase ei voi tallentaa niitä: %d tunnisteita, %d ylimääräisiä NAG:ita, %d neliöitä tai nuolia, jotka eivät ole vihreitä, keltaisia ​​tai punaisia.}
translate U ImportExportFolderTitle {Tuo tai vie tietokannat}
translate U SourceFolder {Lähdekansio:}
translate U DestinationFolder {Kohdekansio:}
translate U KeepFolderStructure {Säilytä kansiorakenne}
translate U KeepFolderStructureHelp {Jokainen lähteen alikansio saa määränpäässä saman alikansion.}
translate U AllInOneFolder {Kaikki yhdessä kansiossa}
translate U AllInOneFolderHelp {Jokainen tietokanta menee suoraan kohdekansioon; toistuvat nimet saavat _2, _3...}
translate U ConvertFolderNote {Jokaisesta .pgn-, .2cbh- ja .cbh-tiedostosta, mukaan lukien alikansiot, tulee uusi Scid-tietokanta (.si5). Kohteessa jo olevat tietokannat jätetään koskemattomiksi.}
translate U FolderImport {Tuo: PGN- ja ChessBase-tiedostoista tulee Scid-tietokantoja}
translate U FolderExport {Vienti: Scid-tietokannoista tulee ChessBase-tietokantoja (2CBH)}
translate U ExportFolderNote {Jokaisesta Scid-tietokannasta (.si5), alikansiot mukaan lukien, tulee uusi ChessBase-tietokanta (.2cbh). Kohteessa jo olevat tietokannat jätetään koskemattomiksi.}
translate U Convert {Muuntaa}
translate U ChooseBothFolders {Valitse olemassa oleva lähdekansio ja olemassa oleva kohdekansio.}
translate U AlreadyExistsSkipped {ohitettu, on jo olemassa}
translate U CannotRemoveFile {Osittaista tietokantatiedostoa ei voitu poistaa:}
translate U ConvertFolderDone {Luodut tietokannat: %d, ohitettu: %d, epäonnistuneet: %d.}
translate U PgnAndChessBase {PGN- ja ChessBase-tiedostot}
translate U ImportErrorsWarnings {Virheet/varoitukset:}
translate U NoImportErrorsWarnings {ilman virheitä tai varoituksia.}
translate U UseLastTag {Käytä viimeisen pelin tunnisteita}
translate U Random {Satunnainen}
translate U BackToMainline {Palaa päälinjaan}
translate U LeaveVariant {Jätä variantti}
translate U Autoplay {Automaattinen toisto}
translate U ShowHideCoords {Näytä/piilota Coord.}
translate U ShowHideEvalBar {Näytä/piilota arviointipalkki}
translate U ShowHideMaterial {Näytä/piilota materiaali}
translate U SelectMarker {Valitse Merkki}
translate U FullScreen {Koko näyttö}
translate U FilterStatistic {Suodata tilastot}
translate U MakeCorrections {Tee korjauksia}
translate U Surnames {Sukunimet}
translate U Ambiguous {Epäselvä}

#Preferences Dialog
translate U OptionsToolbar "Työkalupalkki"
translate U OptionsBoard "Shakkilauta"
translate U OptionsAnalysis {Analyysi}
translate U OptionsSearch {Haku}
translate U OptionsSearchKeepAbove {Pidä hakuikkunat pääikkunan yläpuolella}
translate U OptionsSearchCloseAfter {Sulje hakuikkuna haun jälkeen}
translate U OptionsMisc {Muut}
translate U OptionsQuickFindOwnRow {Aseta pikahakupalkki omalle rivilleen}
translate U OptionsQuickFindOwnRowDesc {Näytä Pikahaku-hakupalkki erillisellä rivillä valikkopalkin alapuolella yläpalkin Ohje-kohdan sijaan.}
translate U OptionsEvalBarRange {Arviointipalkin alue}
translate U OptionsBoardSize "Koko"
translate U OptionsBoardPieces "Nappulat"
translate U OptionsInternationalization "Kansainvälistyminen"
translate U OptionsTablebaseDir "Valitse enintään 4 taulukkokantakansiota:"

# Evaluation bar
translate U BestMoveArrow "Paras liikkuva nuoli"
translate U NewLocalEngine "+ Uusi moottori..."

# Batch Annotate
translate U BatchAnnotate {Erämerkintä}
translate U BatchEngineSelection {Moottorin valinta}
translate U BatchChessEngine {Shakkimoottori:}
translate U BatchNumberOfInstances {Tapausten määrä:}
translate U BatchTimePerMove {Aika per liike (s):}
translate U BatchAnnotateBlunders {Merkitse vain virheitä}
translate U BatchBlunderThreshold {Virheen kynnys:}
translate U BatchVariationLength {Vaihtelun pituus (liikkeet):}
translate U BatchOpeningBook {Avauskirja}
translate U BatchUseBook {Käytä kirjaa}
translate U BatchAnnotateVariations {Merkitse muunnelmia}
translate U BatchShortAnnotations {Lyhyet huomautukset}
translate U BatchAddScoreToShort {Lisää pisteitä lyhyisiin huomautuksiin}
translate U BatchClearOld {Poista vanhat kommentit ja muunnelmat}
translate U BatchInitializingEngines {Moottoreita alustetaan...}
translate U BatchAnalyzingGames {Analysoidaan pelejä...}
translate U BatchProgress {Erämerkinnän edistyminen}
translate U BatchComplete {Erämerkintä valmis!}
translate U BatchCancelled {Erän huomautus peruutettu}
translate U BatchStart {Aloita}
translate U BatchCancel {Peruuta}
translate U BatchCompleted {valmiiksi}
translate U BatchGames {pelejä}
translate U BatchProcessed {käsitelty}
translate U BatchUnscoredPlies {puolisiirrot ilman arviota: %s}
translate U TablebaseWindow {Taulukkopohja-ikkuna}
translate U TBWinMoves {--- Voittoliikkeet ---}
translate U TBDrawMoves {--- Piirustusliikkeet ---}
translate U TBLossMoves {--- Liikkeiden häviäminen ---}
translate U TBUnknownMoves {--- Tuntemattomat liikkeet ---}
translate U TBNoMoves {Laillisia siirtoja ei löytynyt.}
translate U TBTooMany {Liian monta kappaletta. Lichess-pöytäjalusta tukee jopa 7 osaa.}
translate U TBQuerying {Kysellään Lichess-sovellusliittymää...}
translate U TBError {Virhe käynnistettäessä curl-kyselyä Lichessille.}
translate U TBQueryError {Virheellinen vastaus tablebase API:lta.}
translate U TBNotFound {Sijaintia ei löydy taulukkokannasta tai API-virhe.}
translate U TBCategory {Aseman luokka:}
translate U TBTrainingHidden {(Harjoitustila; tulokset piilotetaan)}
translate U TBRefresh {Päivitä}
translate U TBLookupTitle {Taulukkopohjan haku}
translate U TBResultTitle {Lichess Loppupelin taulukkopohjan tulos}
translate U TBPosition {Asema:}
translate U TBBestMove {Paras liike: %s}
translate U TBLookupFailed {Taulukkokannan kysely epäonnistui: %s}
translate U TBEmptyResponse {Taulukkokanta palautti tyhjän vastauksen.\n\nTämä tarkoittaa yleensä, että pyyntö estettiin (välityspalvelin, palomuuri tai virustorjunta) tai verkkoyhteys epäonnistui. Yritä uudelleen.}
translate U TBUnexpectedResponse {Odottamaton vastaus taulukkopohjasta:}
translate U TBNoCategory {Taulukkopohjan vastausta ei voitu lukea (ei luokkakenttää):}
translate U TBWin {Tämä sijoitus on **voittava** %s:lle.}
translate U TBWinDTZ {Asema voidaan voittaa %s puoliliikkeessä seuraavaan sieppaus- tai sotilassiirtoon.}
translate U TBWinMate {Pakotettu perämies %s puoliliikkeessä.}
translate U TBLoss {Tämä sijoitus on **häviö** %s:lle (voitto %s:lle).}
translate U TBLossDTZ {%s voi voittaa %s puoliliikettä seuraavaan sieppaus- tai pelinappulaan.}
translate U TBLossMate {%s:lla on pakotettu perämies %s puoliliikkeessä.}
translate U TBDraw {Tämä asema on **tasapeli** täydellisellä pelillä.}
translate U TBCursedWin {Tämä asema on **kirottu voitto** %s:lle.}
translate U TBCursedWinWhy {Vaikka teknisesti voittaa, 50 liikkeen sääntö saavutetaan ennen muuntamista, ellei vastustaja tee virhettä.}
translate U TBBlessedLoss {Tämä asema on **siunattu tappio** %s:lle.}
translate U TBBlessedLossWhy {Vaikka teknisesti häviää, %s voi pakottaa tasapelin 50 liikkeen säännöllä täydellisellä puolustuksella.}
translate U TBMaybeWin {Tämä sijoitus on **todennäköinen voitto** %s:lle (osittainen 8 miehen analyysi).}
translate U TBMaybeWinWhy {Taulukkopohja-analyysi on epätäydellinen tälle 8 miehen paikalle, mutta saatavilla olevat tiedot viittaavat voittajapaikkaan.}
translate U TBMaybeLoss {Tämä asema on **todennäköinen tappio** %s:lle (osittainen 8 miehen analyysi).}
translate U TBMaybeLossWhy {Taulukkopohja-analyysi on epätäydellinen tälle 8 miehen asemalle, mutta saatavilla olevat tiedot viittaavat menetykseen.}
translate U TBDistanceToConversion {Etäisyys muunnokseen: %s puoliliikettä.}
translate U TBOutsideCoverage {Tämä sijainti on taulukkopohjan kattavuuden ulkopuolella.}
translate U TBSyzygyWin {Tämä sijoitus on **voittava** %s:lle, mutta 50 liikkeen sääntö voi sallia tasapelin.}
translate U TBSyzygyWinWhy {Taulukkopohjan etäisyys seuraavaan sieppaus- tai sotilassiirtoon on pyöristetty, joten se ei voi kertoa, saapuuko voitto ajoissa.}
translate U TBSyzygyLoss {Tämä sijoitus on **häviö** %s:lle, mutta 50 liikkeen sääntö voi sallia tasapelin.}
translate U TBSyzygyLossWhy {Taulukkopohjan etäisyys seuraavaan sieppaus- tai sotilaan siirtoon on pyöristetty, joten se ei voi kertoa, voittaako %s ajoissa.}

# ICCF (International Correspondence Chess Federation)
menuText U ToolsTrainICCF "Pelaa ICCF:llä" 0 {Pelaa ICCF:llä}
translate U ICCFTitle {Pelaa ICCF:llä}
translate U ICCFLogin {Käyttäjätunnus}
translate U ICCFPassword {Salasana}
translate U ICCFConnect {Yhdistä}
translate U ICCFClose {Sulje}
translate U ICCFUpdateGames {Päivitä pelit}
translate U ICCFSendMoves {Lähetä liikkeet}
translate U ICCFEvaluate {Arvioida}
translate U ICCFEvaluating {Pelin arviointi %s / %s...}
translate U ICCFEvaluated {Arvioitu: %s siirtoa lisätty, %s ohitettu, %s epäonnistui}
translate U ICCFEvaluateNoEngine {Moottoria ei ole saatavilla. Määritä ensin moottori Konfiguroi moottorit -kohdan F2-pikakuvakkeelle.}
translate U ICCFYourMessage {Viestisi}
translate U ICCFGameID {Peli}
translate U ICCFOpponent {Vastustaja}
translate U ICCFEvent {Tapahtuma}
translate U ICCFLastMove {Viimeinen siirto}
translate U ICCFSent {Lähetetty}
translate U ICCFYourMove {Sinun siirtosi}
translate U ICCFOfferDraw {Tarjoa tasapeli}
translate U ICCFResign {Eroa}
translate U ICCFWaiting {Odottaa}
translate U ICCFYourTurn {Sinun vuorosi}
translate U ICCFCredentialsNeeded {Anna ICCF-käyttäjätunnuksesi ja salasanasi.}
translate U ICCFUpdating {Haetaan pelejä ICCF-palvelimelta...}
translate U ICCFGamesUpdated {Pelit: %s lisätty, %s siirtoa päivitetty, %s ajan tasalla}
translate U ICCFSendingMoves {Lähetetään siirtoja ICCF-palvelimelle...}
translate U ICCFMovesSent {Siirrot lähetetty: %s onnistui, %s epäonnistui}
translate U ICCFNoGamesFound {Pelejä ei löytynyt.}
translate U ICCFFilterError {Suodatinvirhe.}
translate U ICCFConnectionFailed {Yhteyden muodostaminen ICCF-palvelimeen epäonnistui. Tarkista verkkosi.}
translate U ICCFAuthFailed {Todennus epäonnistui. Tarkista käyttäjätunnuksesi ja salasanasi.}
translate U ICCFNeedUpdate {Paina ensin "Päivitä pelit" hakeaksesi nykyiset pelitiedot palvelimelta.}
translate U ICCFNoDatabase {Mikään tietokanta ei ole tällä hetkellä avoinna. Avaa ensin tietokanta.}
translate U ICCFMyTime {Minun Kelloni}
translate U ICCFOppTime {Opp Kello}
translate U ICCFDrawOffered {Arvonta tarjotaan}
# LSS (Lechenicher SchachServer)
menuText U ToolsTrainLSS "Pelaa LSS:llä" 0 {Pelaa Lechenicher SchachServerissä}
translate U LSSTitle {Pelaa LSS - Lechenicher SchachServerissä}
translate U LSSConfigure {Määritä LSS}
translate U LSSServer {LSS-palvelin}
translate U LSSLogin {Käyttäjätunnus}
translate U LSSPassword {Salasana}
translate U LSSConnect {Yhdistä}
translate U LSSClose {Lähellä}
translate U LSSUpdateGames {Päivitä pelit}
translate U LSSSendMoves {Lähetä liikkeet}
translate U LSSEvaluate {Arvioida}
translate U LSSEvaluating {Pelin arviointi %s / %s...}
translate U LSSEvaluated {Arvioitu: %s siirtoa lisätty, %s ohitettu, %s epäonnistui}
translate U LSSEvaluateNoEngine {Moottoria ei ole saatavilla. Määritä ensin moottori Konfiguroi moottorit -kohdan F2-pikakuvakkeelle.}
translate U LSSGamesList {Peliluettelo}
translate U LSSOpponentMessage {Vastustajan viesti}
translate U LSSYourMessage {Viestisi}
translate U LSSGameID {Peli}
translate U LSSOpponent {Vastustaja}
translate U LSSTime {Aika}
translate U LSSWhiteElo {WElo}
translate U LSSBlackElo {BElo}
translate U LSSEvent {Tapahtuma}
translate U LSSLastMove {Viimeinen siirto}
translate U LSSSent {Lähetetty}
translate U LSSYourMove {Sinun siirtosi}
translate U LSSOfferDraw {Tarjous arvonta}
translate U LSSResign {Eroa}
translate U LSSWaiting {Odottaa}
translate U LSSYourTurn {Sinun vuorosi}
translate U LSSCredentialsNeeded {Anna LSS-käyttäjätunnuksesi ja salasanasi.}
translate U LSSUpdating {Haetaan pelejä LSS-palvelimelta...}
translate U LSSGamesUpdated {Pelit: %s lisätty, %s siirtoa päivitetty, %s ajan tasalla}
translate U LSSSendingMoves {Lähetetään siirtoja LSS-palvelimelle...}
translate U LSSMovesSent {Siirrot lähetetty: %s onnistui, %s epäonnistui}
translate U LSSNoGamesFound {Pelejä ei löytynyt.}
translate U LSSFilterError {Suodatinvirhe.}
translate U LSSConnectionFailed {Yhteyden muodostaminen LSS-palvelimeen epäonnistui. Tarkista verkkosi.}
translate U LSSAuthFailed {Todennus epäonnistui. Tarkista käyttäjätunnuksesi ja salasanasi.}
translate U LSSNeedUpdate {Paina ensin "Päivitä pelit" hakeaksesi nykyiset pelitiedot palvelimelta.}
translate U LSSNoDatabase {Mikään tietokanta ei ole tällä hetkellä avoinna. Avaa ensin tietokanta.}
translate U LSSGameNumber {LSS}
translate U LSSMyTime {Minun Aikani}
translate U LSSOppTime {Opp aika}
translate U LSSDrawOffered {Arvonta tarjotaan}

# RTF Export and Import
translate U RtfExportTitle {Vie RTF-tiedostoon}
translate U RtfExportError {Virhe vietäessä RTF:ään}
translate U RtfImportTitle {Tuo RTF-tiedosto}
translate U RtfImportError {Virhe RTF-tiedoston tuonnissa}
translate U RtfNotScidFile {ScidCommunity ei ole vienyt tätä tiedostoa kommentin muotoilulla tai se on vioittunut.}
translate U RtfImportSuccess {Peli tuotu leikepöydän tietokantaan onnistuneesti.}
translate U RtfImportSuccessMulti {%d peliä tuotu leikepöydälle onnistuneesti.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate U ReviewProgressTitle {Tarkista edistyminen}
translate U ReviewProgressIdle {Mikään tarkistus ei ole käynnissä}
translate U ReviewProgressGameOf {peli %s / %s}
translate U ReviewProgressEngineWindow {Moottorin ikkunat %s}
translate U ReviewProgressRapid {Nopea huomautus}
translate U FinishGameGameChanged {peli muuttui Finish Gamen ollessa käynnissä; mitään ei kirjoitettu}
translate U FinishGameAtEnd {Finish Peli alkaa päälinjan lopusta; mene ensin pelin loppuun}
# CQL search:
translate U CQLQuery {CQL-kysely}
translate U CQLQueryHint {CQL-kysely, esim. cql() mate tai cql(:gamenumber 1 10) K. Ctrl+Enter hakee.}
translate U CQLQueryEmpty {Anna CQL-kysely ennen hakua.}
translate U CQLSearchFailed {CQL-haku epäonnistui:}
translate U CQLUnreadableGames {%d peliä ei voitu lukea}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate U NagLimitReached {This move already carries the maximum number of annotation symbols}

translate U StackTitle {Muokkaa pinoa}
translate U StackEdit {Muokkaa pinoa}
translate U StackChain {Ketju}
translate U StackWholeChain {Koskee koko ketjua}
translate U StackEvaluates {Arvioi as}
translate U StackStep {Vaihe}
translate U StackOperator {Operaattori}
translate U StackGroup {ryhmä}
translate U StackUngroup {Pura ryhmittely}
translate U StackGroupNeeds {Ryhmä rivittää vaiheet, jotka ovat samassa luettelossa; nämä ovat eri suluissa. Pura ne ensin.}
translate U StackMatchInverted {Ottelu käännettynä}
translate U StackNegate {Negata pino}
translate U StackApply {Käytä ja suorita uudelleen}
translate U StackInvert {Käänteinen}
translate U StackInvertHint {täydentää yllä olevaa tulosta}
translate U StackRemoved {%s peliä poistettu}
translate U StackRemovedOne {1 peli}
translate U StackRemove {Poistaa}
translate U StackNone {Mitään ei sovelleta koko ketjuun.}
translate U StackNothing {Ei mitään uudelleen ajamista.}
translate U StackFreeTip {Ei mitään suoritettavaa uudelleen: vihjettä edeltävät vaiheet ovat jo olemassa %s-tietokannassa.}
translate U StackRerun {Suorittaa uudelleen %s / %s astuu sisään %s tietokannat.}
translate U StackReplaying {Pinon käyttäminen uudelleen}
translate U StackReplayingBase {Pinoa käytetään uudelleen %s}
translate U StackReapplying {Uudelleenasennusvaihe %s / %s: %s}
translate U StackEarlier {… %s aikaisemmin}
translate U StackInvertLine {kääntää koko tuloksen}
translate U StackRemoveLine {poista sitten %s pelit}
translate U StackRemoveLineOne {poista sitten 1 peli}
translate U StackHeader {Otsikkohaku}
translate U StackPosition {asema}
translate U StackCQL {CQL}
translate U StackTags {Tunnisteet}
translate U MergedRemoveFromFilter {Poista suodattimesta}

# Download Manager
translate U DmTabEngines {Moottorit}
translate U DmTabDatabases {Tietokannat}
translate U DmTabStudies {Opinnot}
translate U DmTabLocal {Paikallinen}
translate U DmTabCloud {Pilvi}
translate U DmTabOtherLucas {Muut (Lucas Chess)}
translate U DmTabEndgames {Loppupelit}
translate U DmTabOpenings {Aukiot}
translate U DmTabMiddlegames {Keskipelit}
translate U DmTabGameCollections {Pelikokoelmat}
translate U DmTabTournaments {Turnauspelit}
translate U DmDetails {Yksityiskohdat}
translate U DmOpenWebsite {Avaa Verkkosivusto}
translate U DmFilter {Suodattaa}
translate U DmShowAvailOnly {Näytä saatavilla vain}
translate U DmLoadLocalEngine {Lataa paikallinen moottori...}
translate U DmOpenLocalDb {Avaa paikallinen tiedosto...}
translate U DmOpenLocalPgn {Avaa paikallinen PGN...}
translate U DmCloudHint {Lisää pilviarviointipalvelu moottoriluetteloosi analysoidaksesi paikkoja suoraan moottoriikkunan sisällä (F2 / F3).}
translate U DmCloudEngine {Pilvikone}
translate U DmColName {Nimi}
translate U DmColVersion {Versio}
translate U DmColReleaseDate {Julkaisupäivä}
translate U DmColOwner {Omistaja}
translate U DmColSize {Koko}
translate U DmColSource {Lähde}
translate U DmColStatus {Status}
translate U DmColLucasElo {Lucas ELO -asetukset}
translate U DmColProvider {Palveluntarjoajan URL-osoite}
translate U DmColType {Tyyppi}
translate U DmColGames {Pelit}
translate U DmColPlayers {Pelaajat}
translate U DmColMethod {Menetelmä}
translate U DmColTitle {Otsikko}
translate U DmColAuthor {Tekijä}
translate U DmStatusInstalled {Asennettu}
translate U DmStatusAdded {Lisätty}
translate U DmStatusAvailable {Saatavilla}
translate U DmStatusUnavailable {Ei saatavilla}
translate U DmInstall {Asentaa}
translate U DmReinstall {Asenna uudelleen}
translate U DmRemove {Poistaa}
translate U DmAdd {Lisätä}
translate U DmReady {Valmis.}
translate U DmCancelling {Lopetetaan...}
translate U DmSelectItemHint {Valitse kohde yllä nähdäksesi tiedot ja asentaaksesi.}
translate U DmBrowseLichess {Selaa Lichess...}
translate U DmBrowseListudy {Selaa listaa...}
translate U DmDirectImport {Tuo URL-osoitteen/tunnuksen tai Lichess käyttäjänimen mukaan}
translate U DmStudyUrlLabel {Tutkimuksen URL/ID:}
translate U DmImportUrl {Tuoda}
translate U DmLichessUserLabel {Lichess Käyttäjä:}
translate U DmFetchUser {Hae}
translate U DmCloudAdded {Lisätty pilvimoottori "%s".}
translate U DmCloudAddedMsg {Pilvimoottori "%s" on lisätty moottoriluetteloosi.

Voit avata sen kohdasta Työkalut > Konfiguroi moottorit tai suoraan "Avaa moottorin ikkuna" -painikkeen kautta.}
translate U DmEngineInstalledMsg {Moottori "%s" on asennettu ja lisätty moottoriluetteloosi.

Sijainti: %s}
translate U DmLocalEngineLoadedMsg {Ladattiin paikallinen UCI-moottori "%s" ja lisättiin se moottoriluetteloosi.

Sijainti: %s}
translate U DmRemoveConfirm {Poistetaanko %s moottoriluettelostasi?}
translate U DmRemoveConfirmFiles {Poistetaanko %s moottoriluettelostasi?

Napsauta Kyllä poistaaksesi myös ladatun moottorikansion levyltä:
%s

Napsauta Ei, jos haluat poistaa vain moottoriluettelon esiasetuksen, tai Peruuta, jos haluat säilyttää sen.}
translate U DmRemoved {Poistettu "%s".}
translate U DmRemovedFolderLeft {Poistettiin "%s" moottoriluettelostasi, mutta sen kansiota ei voitu poistaa (onko moottori edelleen käynnissä?). Voit poistaa sen itse:
%s}
translate U DmInstallFailed {"%s":n asennus epäonnistui:

%s}
translate U DmStudyUrlEmpty {Anna Lichess tutkimuksen URL-osoite/tunnus (esim. https://lichess.org/study/ZkCxh0nB) tai Listudyn tutkimuksen URL-osoite.}
translate U DmStudyUrlInvalid {Tuntematon tutkimuslinkki tai -tunnus. Liitä Lichess tutkimuksen URL/ID tai Listudyn tutkimuksen URL-osoite (https://listudy.org/en/studies/...).}
translate U DmLichessUserEmpty {Kirjoita Lichess-käyttäjänimi listataksesi heidän julkiset tutkimuksensa.}
translate U DmLichessUserNone {Julkisia tutkimuksia ei löytynyt Lichess-käyttäjälle "%s".}
translate U DmLichessUserFound {Ladattu %d julkista tutkimusta %s.}
translate U DmCancelCloseConfirm {Lataus on parhaillaan käynnissä. Lopetetaanko se ja suljetaan Download Manager?}
}
# end of english.tcl


############################################################
#
# Finnish tip of the day
# Machine-translated scaffold - please review and correct.

set tips(U) {
  {
    scidCommunityssa on yli 40 <a Index> ohjesivua </a>, ja useimmissa scidCommunity-ikkunoissa <b>F1</b> -näppäimen painaminen tuottaa ohjesivun kyseisestä ikkunasta.
  }
  {
    Joissakin scidCommunity-ikkunoissa (esim. pelin tietoalue, tietokanta <a Switcher>-kytkin </a>) on hiiren kakkospainikkeen valikko. Kokeile painaa hiiren oikeaa painiketta jokaisessa ikkunassa nähdäksesi, onko siinä sellainen ja mitä toimintoja on saatavilla.
  }
  {
    scidCommunity tarjoaa sinulle useamman kuin yhden tavan kirjoittaa shakkiliikkeitä, jolloin voit valita sinulle parhaiten sopivan. Voit käyttää hiirtä (siirtoehdotuksen kanssa tai ilman) tai näppäimistöä (siirron kanssa tai ilman). Lue lisätietoja <a Moves>shakkiliikkeiden syöttämisen </a> ohjesivulta.
  }
  {
    Jos sinulla on muutama tietokanta, joita avaat usein, lisää <a Bookmarks>kirjanmerkki</a> jokaiselle, niin voit avata ne nopeammin kirjanmerkkivalikon avulla.
  }
  {
    Voit seurata suuria shakkiturnauksia reaaliajassa käyttämällä <b>Open Lichess Tournament</b> -ominaisuutta <b>File</b> -valikossa. scidCommunity valvoo ja päivittää livepelejä automaattisesti puolestasi.
  }
  {
    Voit nähdä kaikki nykyisen pelin liikkeet (kaikki muunnelmat ja kommentit) käyttämällä <a PGN>PGN-ikkunaa </a>. PGN-ikkunassa voit siirtyä mihin tahansa siirtoon napsauttamalla sitä hiiren vasenta painiketta tai käyttää hiiren keski- tai oikeaa painiketta nähdäksesi esikatselun kyseisestä sijainnista.
  }
  {
    Voit kopioida pelejä tietokannasta toiseen vetämällä ja pudottamalla hiiren vasemmalla painikkeella <a Switcher> tietokannan vaihtaja </a> -ikkunassa.
  }
  {
    scidCommunity voi avata PGN-tiedostoja, vaikka ne olisi pakattu Gzipillä (.gz-tiedostonimen päätteellä). PGN-tiedostot avataan vain luku -tilassa, joten jos haluat muokata PGN-tiedostoa scidCommunityssa, luo uusi scidCommunity-tietokanta ja kopioi PGN-tiedostopelit siihen käyttämällä <a Switcher>-tietokannan vaihtajaa </a>.
  }
  {
    Jos sinulla on suuri tietokanta, jota käytät usein <a Tree>tree</a> -ikkunan kanssa, kannattaa valita puuikkunan Tiedosto-valikosta <b>Täytä välimuistitiedosto </b>. Tämä muistaa monien yleisten avautumisasemien puutilastot, mikä nopeuttaa tietokannan käyttöä.
  }
  {
    <a Tree>puu </a> -ikkuna voi näyttää kaikki siirrot, jotka on pelattu nykyisestä sijainnista, mutta jos haluat nähdä myös kaikki siirtomääräykset, jotka ovat saavuttaneet tämän sijainnin, löydät ne luomalla <a OpReport>avaamisraportin</a>.
  }
  {
    Voit tuoda omat pelisi nopeasti online-sivustoilta käyttämällä <b>Import my Lichess</b> tai <b>Import my chess.com</b> <b>File</b>-valikosta. Syötä vain käyttäjätunnuksesi ja aloituspäivä ladataksesi pelisi täydellisine metatiedoin.
  }
  {
    Paina <a GameList>peliluettelo </a> -ikkunassa kunkin sarakkeen otsikon vasenta tai oikeaa painiketta säätääksesi sen leveyttä.
  }
  {
    <a PInfo>pelaajatiedot </a> -ikkunassa (napsauta jompaakumpaa pelaajan nimeä pelin tietoalueella pääikkunan shakkilaudan alapuolella avataksesi sen), voit helposti asettaa <a Searches Filter>-suodattimen </a> sisältämään kaikki tietyn pelaajan pelit tietyllä tuloksella napsauttamalla mitä tahansa arvoa, joka näkyy <red> punaisella tekstillä </red>.
  }
  {
    Kun tutkitaan aukkoa, voi olla erittäin hyödyllistä tehdä <a Searches Board> lautahaku </a> <b> Pawns</b> tai <b>Files</b> -vaihtoehdolla tärkeässä avausasennossa, koska tämä voi paljastaa muita aukkoja, jotka saavuttavat saman sotilasrakenteen.
  }
  {
    Pelin tietoalueella (shakkilaudan alla) voit painaa hiiren oikeaa painiketta tuottaaksesi valikon sen mukauttamiseen. Voit esimerkiksi saada scidCommunityn piilottamaan seuraavan liikkeen, joka on hyödyllinen harjoittelussa pelaamalla peliä arvaamalla liikkeet.
  }
  {
    Jos teet usein paljon tietokannan <a Maintenance> ylläpitoa </a> suuressa tietokannassa, voit suorittaa useita ylläpitotöitä kerralla käyttämällä <a Maintenance Cleaner> Cleaner</a> -toimintoa.
  }
  {
    <a PGN>PGN-ikkunassa </a> on pikapainikkeet, joilla voit ladata nykyisen pelisi osoitteeseen <b>Lichess.org</b> tai <b>Chess.com</b>. Tämän avulla voit käyttää välittömästi heidän tehokkaita pilvipohjaisia ​​moottorianalyysi- ja jakamisominaisuuksia.
  }
  {
    Jos sinulla on suuri tietokanta, jossa useimmilla peleillä on EventDate ja haluat pelit päivämääräjärjestyksessä, harkitse <a Sorting>lajittelua </a> sen mukaan Tapahtumapäivämäärä ja sitten Tapahtuma päivämäärän ja tapahtuman sijaan, koska tämä auttaa pitämään saman turnauksen pelit eri päivämäärillä yhdessä (olettaen tietysti, että niillä kaikilla on sama EventDate).
  }
  {
    Ennen <a Maintenance Twins> kaksoispelien </a> poistamista on hyvä idea <a Maintenance Spellcheck> tarkistaa </a> tietokantasi oikeinkirjoitus, koska näin scidCommunity löytää lisää kaksosia ja merkitsee ne poistettavaksi.
  }
  {
    <a Flags>Liput </a> ovat hyödyllisiä tietokantapelien merkitsemiseen ominaisuuksilla, joita saatat haluta etsiä myöhemmin, kuten pelinappulan rakennetta, taktiikoita jne. Voit etsiä lippujen perusteella <a Searches Header> otsikkohaulla </a>.
  }
  {
    Löytääksesi näkyvimmät pelit (joissa on korkealuokkaisia ​​vastustajia), jotka saavuttavat tietyn paikan, avaa <a Tree>tree</a> -ikkuna ja sieltä parhaiden pelien luettelo. Voit jopa rajoittaa parhaiden pelien luetteloa näyttämään vain tietyn tuloksen saaneet pelit.
  }
  {
    Käytä <b>chessdb Engine Tree</b> -painiketta <a PGN>PGN-ikkunassa </a> tarkastellaksesi <b>ChessDB.cn</b> -pilvitietokantaa. Se sisältää miljardeja esianalysoituja paikkoja ja tietokonearvioita lähes jokaiselle avaukselle.
  }
  {
    Loistava tapa tutkia aukkoa suuren pelitietokannan avulla on ottaa harjoitustila käyttöön <a Tree>tree</a> -ikkunassa ja pelata tietokantaa vastaan ​​nähdäksesi, mitkä rivit esiintyvät usein.
  }
  {
    Jos sinulla on kaksi tietokantaa auki ja haluat nähdä <a Tree>tree</a> -tilastot ensimmäisestä tietokannasta tutkiessasi peliä toisesta tietokannasta, paina puuikkunan <b>Lock</b> -painiketta lukitaksesi sen ensimmäiseen tietokantaan ja vaihda sitten toiseen kantaan.
  }
  {
    <a Tmt>turnaushaku </a> ei ole hyödyllinen vain tietyn turnauksen etsimisessä, vaan sitä voidaan käyttää myös katsomaan, mihin turnauksiin tietty pelaaja on osallistunut viime aikoina, tai selaamaan tietyn maan huipputurnauksia.
  }
  {
    <a Searches Material>Material/Pattern</a> -hakuikkunassa on määritelty useita yleisiä kuvioita, joista voi olla hyötyä avauksissa tai keskipelissä.
  }
  {
    Kun etsit tiettyä materiaalitilannetta <a Searches Material>Material/Pattern</a> -hakuikkunassa, on usein hyödyllistä rajoittaa haku peleihin, jotka vastaavat vähintään muutaman puoliliikkeen osalta, jotta vältetään pelit, joissa etsitty tilanne esiintyi vain hetken.
  }
  {
    Jos saavutat loppupelin, jossa on 7 tai vähemmän nappulaa, napsauta <b>Table Base</b> -painiketta <a PGN>PGN-ikkunassa </a> saadaksesi täydellisen analyysin Lichessin päätepelien taulukoista.
  }
  {
    Jos sinulla on tärkeä tietokanta, jota et halua vahingossa muuttaa, valitse <b>Read-only...</b> <b>File</b>-valikosta sen avaamisen jälkeen tai muuta sen tiedostooikeudet vain luku -käyttöön.
  }
  {
    Jos käytät XBoardia tai WinBoardia (tai jotain muuta shakkiohjelmaa, joka voi kopioida shakkipaikan tavallisella FEN-merkinnällä leikepöydälle) ja haluat kopioida sen nykyisen shakkipaikan scidCommunityyn, nopein ja helpoin tapa on valita <b>Kopioi sijainti</b> XBoardin/WinBoardin Tiedosto-valikosta <b>Liitä aloitustaulu</b> scidCommunityn Muokkaa-valikosta.
  }
  {
    <a Searches Header>otsikkohaussa </a> pelaajien/tapahtuman/paikan/kierroksen nimet eivät erota kirjainkoosta ja vastaavat missä tahansa nimessä. Voit tehdä sen sijaan kirjainkoolla olevan yleismerkkihaun (jossa "?" = mikä tahansa yksittäinen merkki ja "*" = nolla tai useampi merkki) kirjoittamalla hakuteksti "lainausmerkeissä". Kirjoita esimerkiksi "*BEL" (lainausmerkit) sivustokenttään löytääksesi kaikki Belgiassa pelatut pelit, mutta ei Belgradissa.
  }
  {
    Jos haluat korjata pelin liikkeen menettämättä kaikkia sen jälkeen pelattuja liikkeitä, avaa <a Import>Import</a>-ikkuna, paina <b>Liitä nykyinen peli</b> -painiketta, muokkaa väärää siirtoa ja paina sitten <b>Import</b>.
  }
  {
    Jos sinulla on ladattu ECO-luokitustiedosto, voit siirtyä nykyisen pelin syvimpään luokiteltuun kohtaan <b>Identify opening </b> -painikkeella <b>Game</b> -valikossa (pikanäppäin: Ctrl+Shift+D).
  }
  {
    Pysy ajan tasalla uusimmista peleistä ympäri maailmaa käyttämällä <b>Lataa TWIC Games</b> <b>Tools</b> -valikossa. Se lataa ja avaa automaattisesti uusimman viikoittaisen PGN:n <b>The Week In Chess </b> -julkaisusta.
  }
  {
    Jos haluat tarkistaa tiedoston koon tai sen viimeisimmän muokkauksen päivämäärän ennen sen avaamista, käytä <a Finder>tiedostohakua </a> sen avaamiseen.
  }
  {
    <a OpReport>aloitusraportti </a> on loistava tapa oppia lisää tietystä asemasta. Näet, kuinka hyvin se saa pisteet, johtaako se usein lyhyisiin arvontoihin ja yleisiä sijaintiteemoja.
  }
  {
    Voit lisätä yleisimmät huomautussymbolit (!, !?, += jne.) nykyiseen siirtoon tai sijaintiin pikanäppäimillä ilman, että sinun tarvitsee käyttää <a Comment>kommenttieditoria</a> – esimerkiksi kirjoita "!" sitten Return-näppäintä lisätäksesi "!" huomautussymboli. Katso lisätietoja <a Moves>Shakkiliikkeiden syöttämisen </a> ohjesivulta.
  }
  {
    Jos selaat tietokannan aukkoja <a Tree>-puulla </a>, voit nähdä hyödyllisen yleiskatsauksen nykyisen avauksen pisteytyksen viime aikoina ja korkealuokkaisten pelaajien välillä avaamalla Tilastot-ikkunan (pikanäppäin: Ctrl+I).
  }
  {
    <a Searches>haun</a> jälkeen voit helposti selata kaikkia vastaavia pelejä pitämällä <b>Ctrl</b> painettuna ja painamalla <b>Up</b>- tai <b>Down</b>-näppäintä ladataksesi edellisen tai seuraavan <a Searches Filter>-suodattimen</a>.
  }
  {
    Windows voidaan telakoida tarkistamalla vastaava merkintä asetusvalikosta. Välilehtiä voidaan vetää ja pudottaa yhdestä muistikirjasta toiseen ja asetella napsauttamalla hiiren kakkospainikkeella välilehtiwidgetiä.
  }
}
