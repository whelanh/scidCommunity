# scidCommunity [![GitHub license](https://img.shields.io/badge/license-GPL-blue.svg)](https://github.com/whelanh/scidCommunity/blob/github/COPYING) [![Build Status](https://github.com/whelanh/scidCommunity/actions/workflows/release.yml/badge.svg)](https://github.com/whelanh/scidCommunity/actions/workflows/release.yml) [![CodeQL](https://github.com/whelanh/scidCommunity/actions/workflows/dynamic/github-code-scanning/codeql/badge.svg)](https://github.com/whelanh/scidCommunity/actions/workflows/dynamic/github-code-scanning/codeql) [![codecov](https://codecov.io/gh/whelanh/scidCommunity/branch/github/graph/badge.svg)](https://codecov.io/gh/whelanh/scidCommunity) [![Flathub](https://img.shields.io/flathub/v/io.github.whelanh.scidCommunity)](https://flathub.org/apps/io.github.whelanh.scidCommunity)

<p align="center">
<img width="256" height="256" alt="io github whelanh scidCommunity" src="https://github.com/user-attachments/assets/26277294-00cb-4660-964d-f88f4364e9c8" />
</p>

**scidCommunity** is a powerful chess analysis and database program. Originally derived from `Scid` (Shane's Chess Information Database), it has evolved into a distinct tool with numerous enhancements and a growing community of users around the world.

While it maintains compatibility with the original Scid database formats, **scidCommunity** focuses on modern features like integrations with Lichess and Chess.com, user-requested improvements, and a streamlined experience for analysis and database management. **scidCommunity** is free software and is released under the GPL licence.

scidCommunity runs on your own computer and does not collect usage data. [PRIVACY.md](PRIVACY.md) explains what it stores locally, what each online feature sends to third-party services, and how to delete local data and credentials.

### Key Enhancements & Features

*Most recent changes:*

- Thanks to [Giuseppe Cino](https://github.com/GAC-Machine), scidCommunity has **Quick Find**, one search box for the whole program: press **Ctrl+K** or **Ctrl+Space**, or type in the new field at the top of the main window, to find commands, windows, databases, games, players, openings, engines, preferences and help pages, and press Enter to open one. Searching for "annotate", for example, also finds the setting that shows annotation symbols and takes you to it. Results can be limited to one category and shown as a list or a grid. **Options ▸ Show Quick Find Bar** hides the field. ([PR #815](https://github.com/whelanh/scidCommunity/pull/815))
- Thanks to [Tommaso Bergamasco](https://github.com/TBergh98), scidCommunity has an **Opening Builder** (**Tools ▸ Opening Builder...**), inspired by ChessBase's Opening Survey: from the position on the board it adds to the open game the lines worth studying, with one move for your side, the replies you are likely to meet, and comments that say why a move is there. Choose your colour, the coverage (from Quick prep to Encyclopedic), your opponents' average Elo and a style (Main lines, Trending, Sidelines, Sharp, Gambits or Solid); the moves come from your reference database, with an optional opening book and Lichess cloud evaluations. See [docs/opening-builder.md](docs/opening-builder.md) for the details. ([PR #795](https://github.com/whelanh/scidCommunity/pull/795))
- Thanks to [Giuseppe Cino](https://github.com/GAC-Machine), scidCommunity has a **Download Manager** (**Tools ▸ Download Manager...**, also on the **Database** menu and in **Configure Engines**): install free engines such as Stockfish, Leela Chess Zero, Maia and the Lucas Chess collection with one click, add **Lichess Cloud** and **ChessDB** as cloud engines in the Engine Window, import Lumbra's Gigabase, Ajedrez Data, MillionBase and TWIC, and bring curated Lichess and Listudy studies (endgames, openings, middlegames, game collections and tournaments) into a database. ([PR #720](https://github.com/whelanh/scidCommunity/pull/720))
- Thanks to [Tony Acero](https://github.com/aacero), the web interface can now connect directly from the browser to Chessnut electronic boards — Pro, Air, Air+ and Go over USB or Bluetooth, and the Chessnut Evo over WebSocket — with no driver to install, and it has a mobile-friendly single-pane layout for phones and the Chessnut Evo screen. ([PR #692](https://github.com/whelanh/scidCommunity/pull/692), [PR #694](https://github.com/whelanh/scidCommunity/pull/694), [PR #695](https://github.com/whelanh/scidCommunity/pull/695), [PR #697](https://github.com/whelanh/scidCommunity/pull/697))
- Thanks to [Tony Acero](https://github.com/aacero), scidCommunity has a [web interface](https://github.com/whelanh/scidCommunity/discussions/673), `scid-web`: the game list and searches, the opening tree, opening books, engine analysis and game editing in your browser, served from your own computer. Pick **Windows ▸ Web Interface** and it opens in your default browser; every release download includes it. See [Web interface](#-web-interface-optional) below. ([PR #660](https://github.com/whelanh/scidCommunity/pull/660))
- Thanks to [David Crandall](https://github.com/Triquetra), the searches that build a multi-database result are now a chain you can see and edit above its games: each search joins the ones before it with **AND** or **OR**, any step can be inverted, removed or walked to, and the new **Edit stack...** dialog can reorder, bracket, invert or negate the whole chain to show what it left out. Search windows also gain a **¬ Invert** box, and a replayed step searches the position it was made on. He also added **Options > Reset Window Geometry** for a window whose saved size is hiding its controls. ([PR #641](https://github.com/whelanh/scidCommunity/pull/641))



<details>
<summary><b>Show more (older changes) — click to expand</b></summary>

<br>

- Thanks to the drivers written by [Graham O'Neill](https://goneill.co.nz/chess), scidCommunity now works with electronic chess boards (e-boards) — Certabo, Chessnut, DGT, DGT Pegasus, HOS, iChessOne, Millennium, Novag, Saitek, Square Off, Tabutronic and more — the same way *Scid vs. PC* does. Install Graham's UCI driver for your board, add it as an engine and open it in an engine window: moves made on the board go into the game, the board follows the game as you step through it, and making a game's next move on the board replays it. See **Tools/Connect Hardware...** for the details. On Linux the drivers need the deb, rpm or AppImage version of scidCommunity: the Flatpak and Snap versions cannot run them. With the new **Sound cues for annotations and comments** in **Options > Preferences > Sounds**, stepping onto a move plays a cue for its !!, !, !?, ?!, ? or ??, and a ding for its comment — useful when replaying a game on an e-board. ([PR #652](https://github.com/whelanh/scidCommunity/pull/652), [PR #654](https://github.com/whelanh/scidCommunity/pull/654), [Discussion #651](https://github.com/whelanh/scidCommunity/discussions/651))
- Thanks to [David Crandall](https://github.com/Triquetra), searches across several databases got much more useful: the **Databases…** button in search windows lists every database in your bases folder to tick and save as a preset ([PR #584](https://github.com/whelanh/scidCommunity/pull/584)); **Windows > Merged game list** shows the results as one list ([PR #598](https://github.com/whelanh/scidCommunity/pull/598)); a new **Sets** tab keeps a multi-database result to search again inside it ([PR #599](https://github.com/whelanh/scidCommunity/pull/599)); and the Database Switcher shows a card for every database, open or not ([PR #597](https://github.com/whelanh/scidCommunity/pull/597)). He also fixed white panes under dark themes, made arrow-key stepping faster, and **Help > About** now names the configuration directory.
- Thanks to [David Crandall](https://github.com/Triquetra), game review is more forgiving (a symbol a move has no room for is a warning, not a failure), plain-PGN export can draw a board for each **D** symbol, and **Tools/Configure Engines** gains **Depth** and **Time** fields that a review now uses. ([PR #585](https://github.com/whelanh/scidCommunity/pull/585))
- Thanks to [Tommaso Bergamasco](https://github.com/TBergh98), scidCommunity can now import `.2cbh` and classic `.cbh` ChessBase databases and convert folders of PGN or ChessBase files into Scid databases. ([PR #570](https://github.com/whelanh/scidCommunity/pull/570))  He also added an ability for users to now also export .scid databases to `.2cbh` databases.
- Thanks to [Erik Borgbjerg](https://github.com/eborgbjerg), Header, Board and Moves searches can now run across all open databases, with progress and cancellation. ([PR #571](https://github.com/whelanh/scidCommunity/pull/571)) Thanks to [David Crandall](https://github.com/Triquetra), CQL, Material and Comments searches can now do the same, and Comments hits jump to the database they were found in. ([PR #580](https://github.com/whelanh/scidCommunity/pull/580))
- Thanks to [Hugh Whelan](https://github.com/whelanh), the ICCF and LSS game windows now include an **Evaluate** action that generates engine-selected moves for eligible **Your Turn** games. ([PR #572](https://github.com/whelanh/scidCommunity/pull/572))
- Thanks to [Tommaso Bergamasco](https://github.com/TBergh98), scidCommunity now makes the "Woodpecker" chess training method available under the **Play** menu. See [Discussions](https://github.com/whelanh/scidCommunity/discussions/528) for details on this new feature. 
- Thanks to [David Crandall](https://github.com/Triquetra), scidCommunity has adopted the CQL (Chess Query Language) for database searches starting with code from *Scid Vs. PC*. That includes *Scid Vs. PC*'s excellent interface with tabs for building CQL queries with checkboxes. The code has been modernized and significanlty sped up using parallel CPUs when available. [See Discussions](https://github.com/whelanh/scidCommunity/discussions/527)
- Thanks to [Tommaso Bergamasco](https://github.com/TBergh98), scidCommunity can now publish games straight to a Lichess study (one chapter per game). Select one or more games in the **Game List**, right-click and choose *Publish to Lichess study*, or use **Tools/Publish Current Game to Lichess Study**. [See Discussions](https://github.com/whelanh/scidCommunity/discussions/454)
- Thanks to [Tommaso Bergamasco](https://github.com/TBergh98), scidCommunity can now read ChessBase-style opening books. Load a CTG book converted to the open OpenBook Rich (`.obr`) format and the **Book Window** shows games, frequency, score, ratings, performance and the author's coloured moves for every move, as ChessBase does. [See Discussions](https://github.com/whelanh/scidCommunity/discussions/465) For users who would like to convert a CTG book file to an `.obr` file, there is a new item in the *Tools* menu called *Convert CTG to OBR...* authored by TBergh98 that will do this for you. HIARCS offers some [free CTG opening books](https://www.hiarcs.com/chess-opening-book-free.html) if you want to experiment with this.
- Based on a [user request](https://github.com/whelanh/scidCommunity/discussions/441), users have more choices for move sounds. Sounds include those provided by Lichess.
- Thanks to the significant original work done by [David Crandall](https://github.com/Triquetra), scidCommunity has a new *Game Review* feature in the **Engine Window**.  The annotation and review it provides is a major improvement over the old cp-drop based approach.  Users should read the [Discussion](https://github.com/whelanh/scidCommunity/discussions/442) for detailed information.
- A user requested the ability to search for a specific word in any game comments in a database (including comments in variations). This has now been implemented and is available under the **Search** menu. [See Discussions](https://github.com/whelanh/scidCommunity/discussions/358)
- Ctrl + Shift + A from an **Engine Window** instantly adds all the scores and annotations that were already generated from the score graph to the PGN.  Ctrl + Z undoes the same action. [See Discussions](https://github.com/whelanh/scidCommunity/discussions/357)
- The **marker palette** colour and type are now remembered across restarts instead of reverting to green.
- Lichess-style hot keys have been implemented that allow users to quickly change arrow colors and square marker colors on the chessboard. This was an excellent user suggestion. [See Discussions](https://github.com/whelanh/scidCommunity/discussions/312) In the same spirit, pressing the **spacebar** now plays the engine's best move (the first line when MultiPV is active) in the **Engine** and **Analysis** windows, and on the main board when an engine is running.
- "Color picker" buttons have been added to **Options/Preferences/Chessboard** Light and Dark Squares so users can easily replicate chessboard colors they find on-line or in other programs. This user-requested feature is described in  [Discussions/Announcements](https://github.com/whelanh/scidCommunity/discussions/304)
- A [user requested](https://github.com/whelanh/scidCommunity/discussions/283) the ability to change comment colors, font, size etc. This is now possible with a new *Format* button in the **Comment Editor** window. Along with that, users can now export formatted PGNs to .rtf files (and import them as well).
- Based on a [user requst](https://github.com/whelanh/scidCommunity/discussions/282), the **Player Name** setup from Scid vs. PC has been adopted and is available under the **Options** menu.
- Thanks to a [user request](https://github.com/whelanh/scidCommunity/discussions/264), you can now choose to view multiple opening books (up to 3) in the Book Window.
- New [feature](https://github.com/whelanh/scidCommunity/discussions/231)  added under the Play menu that integrates playing on the Lechenicher SchachServer (LSS) and on the ICCF server.
- Based on a [user request](https://github.com/whelanh/scidCommunity/discussions/225), NAG annotations present in your database can be shown in the Tree View if you click the "Annotations" check box. If you right-click a move in the Tree View with an annotation symbol, you can populate a new Game List with just games with a NAG symbol for that move.
- Drag and drop of database, PGN, and .epd files is [now available](https://github.com/whelanh/scidCommunity/discussions/209). Drag files to either the Board display window or the PGN Window.
- A long list of chess engines provided by [Lucas Chess](https://github.com/lukasmonk/lucaschessR6) can now be installed with a button click in the **Tools/Configure Engines** window by pressing the new "Lucas Chess" button. (They are now in the **Download Manager**'s *Other (Lucas Chess)* tab.)
- Based on a [user request](https://github.com/whelanh/scidCommunity/discussions/188), a dedicated **.epd analysis window** is now [available](https://github.com/whelanh/scidCommunity/discussions/192) (and opens automatically when you open an .epd file).
- Based on a [user request](https://github.com/whelanh/scidCommunity/discussions/176), it is now possible to open an arbitrarily large number of **Analysis Windows** by double clicking the engines in the **Configure Engines** or **Analysis Window..** pop up dialogs.
- Daily chess puzzle and more puzzles from Lichess with the new [**Lichess Puzzles**](https://github.com/whelanh/scidCommunity/discussions/167) feature under the **Play** menu.
- New [engine vs. engine tournament feature](https://github.com/whelanh/scidCommunity/discussions/162) and [PGN Viewer](https://github.com/whelanh/scidCommunity/discussions/161) adopted from [Uwe Klimmek](https://codeberg.org/scid/scid) 
- Thanks to a [user suggestion](https://github.com/whelanh/scidCommunity/discussions/123), a new **Lichess OpenExplorer** button has been added to the **PGN Window** that provides access to the Lichess Opening Explorer data from the Masters, Lichess, and Player databases.
- For games with `[%clk ]` time comments, a new **Tools/Time Analysis** [feature](https://github.com/whelanh/scidCommunity/discussions/59) charts clock time remaining and time used per move.
- Lichess-based calculation of White and Black's "Game Accuracy" [included](https://github.com/whelanh/scidCommunity/discussions/49) in the upper left of the engine score graph in the **Engine Window**.
- Thanks to a well thought out and detailed [user proposal](https://github.com/whelanh/scidCommunity/discussions/32), developers can now access Scid databases directly in their code using scidCommunity's new headless API.  More documentation can be found in the /docs folder.
- Users can now see up to 4 half-move sequences in the **Tree Window**   The user's preferred Tree Window move depth can be saved under **Options/Preferences/Moves**
- Updated language translations in **Options/Language** and added Chinese, Turkish, Serbian Cyrillic, Japanese and Romanian translation files.
- Based on [user request](https://github.com/whelanh/scidCommunity/discussions/26), now down-arrow enters a variation in the PGN Window, up-arrow returns to main line.  Right-arrow moves forward in both main line and variation.
- Based on user request, adopted Lichess/ChessBase format for arrows and symbols as the default. User can revert to old Scid format in Options/Preferences/Moves if they want.
- Add multi-colored arrows for engine analysis in Engine and Analysis windows. Top 3+ engine moves with color-coded arrows: green (Best), yellow (2nd), red (3rd+)
- Add 2 fold and 3 fold repetition detection to the PGN Window (including when new moves are added).
- Eliminated the dependence on the old Phalanx/Toga engines formerly needed to use the "Play/Tactical Game" feature.
- Improved "Best Games" button in the Tree View to honor the state of the all_games checkbox
- Connected the new Lichess 7-man table base lookup to the **Finish Game** feature in the **Analysis Engine** window so auto-play doesn't go on longer than necessary. Also **Finish Game** now allows simultaneous time and depth limits on the engines used.
- Implemented [user request](https://github.com/whelanh/scidCommunity/discussions/9) to allow opening Lichess broadcast tournament games.  If a game is ongoing, it will be updated every minute.
- Based on [user request](https://github.com/whelanh/scidCommunity/discussions/12), user can now limit the length of variations in the Analysis Engine annotation function.
- Implemented [user request](https://github.com/whelanh/scidCommunity/discussions/13) to allow users to easily import their Lichess and chess.com games.
- Implemented [user request](https://github.com/whelanh/scidCommunity/discussions/10) for better handling of long comments in the Game Info window.
- New light colored buttons added for use in the Engine and Analysis windows when using "dark" and "cobalt2" themes. 
- New (optional) "Sand" and "cobalt2" themes. Additionally, 13 polished TTK themes (6 dark, 7 light) with custom widget styling by [Uwe Klimmek](https://codeberg.org/scid/ttk-themes) are bundled, along with matching dark toolbar icons.
- New buttons in the **PGN Window**:
      - *Table Base* looks up current position in the Lichess endgame table base
      - *chess.com* uploads the current game to Chess.com
      - *lichess.org* uploads the current game to Lichess.org
      - *chessdb Engine Tree* opens the current position in chessdb.cn's tree of engine evaluaitons
      - *Lichess Eval* gets any engine evaluations stored on Lichess for the current position (see the Lichess API for more detail)
      - *Lichess OpenExplore* retrieves data from Lichess's Opening Explorer for the current position  
- A new **`Download TWIC Games`** option under the **`Tools`** menu that downloads' the most recent weekly games from [TWIC](https://theweekinchess.com/twic) and brings them into scidCommunity for filtering, merging with your database etc.
- The **Engine** windows have been enhanced:
      - New depth and move time input windows for limiting an engine's calculations. If users choose to use Scid's **Save Options**, the inputs will be saved as the defaults for future use.
      - Thanks to a [user suggestion](https://github.com/whelanh/scidCommunity/discussions/38), the Engine Window upper panel now pre-populates with stored evaluations from Lichess if they are available and it caches local engine results if they get to a deeper level than the pre-populated PVs.
- The **Header Search** dialogue has been improved with the addition of a new "Layouts" button at the lower left. This button replaces a "Save" button that has been disabled for years. The new button allows users to name, save and load sets of search parameters they use frequently.
      - The hotkey Alt + s has been added to invoke the Search button.
      - An "Invert Search" button has been added that allows you to filter OUT all games that DO meet the criteria entered (see more [here](https://github.com/whelanh/scidCommunity/discussions/67)).

</details>

*Users with suggestions for further enhancements are welcome to write something in the Discussion section or submit a pull request.  Enjoy!*

### 📸 scidCommunity in Action

| New "Layouts" Button | Engine Depth/Time Inputs |
| :---: | :---: |
| <img width="400" alt="Layouts button" src="https://github.com/user-attachments/assets/fdf27a66-5ae4-40de-8a86-28db86b29f22" /> | <img width="400" alt="Engine inputs" src="https://github.com/user-attachments/assets/0563010d-b20b-4771-8ef4-7470b8ebc9fb" /> |
| **TWIC PGN Import** | **Lichess & Chess.com Buttons** |
| <img width="400" alt="TWIC import" src="https://github.com/user-attachments/assets/16b9879a-1a68-4cd8-84a3-ff822310359b" /> | <img width="400" alt="Service buttons" src="https://github.com/user-attachments/assets/64a3c452-4ffb-4ff9-a39a-eac82b066118" /> |
| **Table Base Lookup** | **Direct Game Download** |
| <img width="400" alt="Table base" src="https://github.com/user-attachments/assets/b8becb46-a146-46cd-a8e5-1be7233151fd" /> | <img width="400" alt="Direct download" src="https://github.com/user-attachments/assets/1139c2ff-cfd1-4245-84de-fe0d6a3e30c6" /> |
| **Lichess Broadcasts** |  **Move Sequences In Tree Window** |
| <img width="400" alt="Broadcasts" src="https://github.com/user-attachments/assets/4505355c-6247-45bb-af21-b0f64270fb24" /> | <img width="994" height="451" alt="Screenshot_20260203_170414" src="https://github.com/user-attachments/assets/9e16b955-5660-47dc-8cdd-a4684e1979b6" />
 |



## 💽 Releases
Check latest **[Releases](https://github.com/whelanh/scidCommunity/releases)** for a deb, rpm, a Windows exe, a MacOS and AppImage installable package.  The deb has been tested against Ubuntu 24, the rpm against Fedora Rawhide, the AppImage against Fedora Kinoite (Rawhide) and the exe file against a Windows 11 virtual machine. The Mac version appears to be blocked by Apple's security protocols.  However if you build it yourself on a Mac (see below), you can run it by invoking it from the terminal. 

Every release is described in plain language, together with the changes it brought and the contributors behind them, in the [Changelog](Changelog.md).

Linux users can install scidCommunity from [Flathub](https://flathub.org/en/apps/io.github.whelanh.scidCommunity), however the Flathub update process is slower. The Flatpak is installed with limited access to your file system.  You will probably want to grant it access to your home directories for storing preferences and accessing your stored database.  You can do that with the **Flatseal** flatpak, or with the terminal command `flatpak override --user io.github.whelanh.scidCommunity --filesystem=home` or `flatpak override --user io.github.whelanh.scidcommunity --filesystem=/path/to/directory`. The Flatpak cannot run the drivers for [electronic chess boards](https://goneill.co.nz/chess): its sandbox lacks the Qt Pascal library they need. Use the deb, rpm or AppImage for an e-board.

For the most recent developments, see the **[Releases](https://github.com/whelanh/scidCommunity/releases)** section or:
* For rpm based Linux systems, ScidCommunity is also available through the [Fedora Copr Repo](https://copr.fedorainfracloud.org/coprs/whelanh/scidcommunity/)
* For Arch-based systems, it is available on the [AUR](https://aur.archlinux.org/packages/scidcommunity) 
* **scidCommunity** is also available from the [Snap Store](https://snapcraft.io/scidcommunity).  See the section below if you are an Ubuntu or Kubuntu user.

**Windows Users** are advised to use the "setup.exe" in the **Releases** section.  You may need to use a browser other than Edge (e.g., Chrome or Firefox) to succesfully download the .exe file.

**Ubuntu/Kubuntu Users**  If you try and install the .deb pacakage from **Releases** using the Kubuntu App Center (Discover) or Ubuntu App Center, recent Ubuntu/Kubuntu versions frequently intercepts local .deb files, searches its store, and installs the sandboxed Snap version instead.  The Snap version is sandboxed with limited permissions.  scidCommunity's file chooser in the Snap version, for example, can't see your home directory unless you run `sudo snap connect scidcommunity:home` in a terminal. To open files on a USB drive or another partition mounted under `/media`, `/run/media` or `/mnt`, also run `sudo snap connect scidcommunity:removable-media`. Like the Flatpak, the Snap cannot run the drivers for electronic chess boards. To actually install the .deb file from **Releases**, open a terminal and run `sudo snap remove scidcommunity --purge` (if you used the App Center before) and then run `sudo apt install ./scidcommunity-5.1.3.97-Linux.deb` (using the correct version number) from the directory where you downloaded the .deb file (most likely `~/Downloads`). 

### 🌐 Web interface (optional)
scidCommunity also has a browser interface, `scid-web`, contributed by Tony Acero: a game list, opening tree, books, engine analysis and game editing, served from your own computer. Releases after 5.1.4.88 include it in the deb, rpm, AppImage, Snap, macOS app and Windows installer. The easiest way to start it is **Windows ▸ Web Interface** in scidCommunity: it opens the page in your browser, shows your bases folder and recently used databases, and stops when scidCommunity closes. A database open in scidCommunity opens read-only in the browser (on Windows, not at all), so close it in scidCommunity to edit games in the browser. To run it on its own, name the folder that holds your databases, then open http://127.0.0.1:8780:

```bash
scid-web ~/chess                                          # deb or rpm
./scidCommunity-<version>-x86_64.AppImage --web ~/chess   # AppImage
scidcommunity.web ~/chess                                 # Snap
/Applications/ScidCommunity.app/Contents/MacOS/scidCommunity --web ~/chess   # macOS
```

On Windows, in a Command Prompt (`%LOCALAPPDATA%\Programs\scidCommunity` instead of `%ProgramFiles%\scidCommunity` for a per-user install):

```bat
"%ProgramFiles%\scidCommunity\bin\scid-web.exe" "%USERPROFILE%\chess"
```

The Windows build finds the Stockfish it ships with. See [web_server/README.md](web_server/README.md) for the options and for building it from source.

## Building from Source

### macOS
The `ScidCommunity.app` bundle in **Releases** contains the app and it can be moved to `/Applications`. You can also create a symbolic link to the executable `ScidCommunity.app/Contents/scid/scid`.  **However Apple security protocols may prevent this or make it difficult to do.**

You are probably going to have better luck if you build it from source using these commands:
```bash
git clone https://github.com/whelanh/scidCommunity.git
cd scidCommunity
./build_app.sh
make install
```

You can then invoke it from the scidCommunity folder using the terminal command `./scidCommunity`   You may need to run `./build_app.sh` several times for Apple to download the needed tcl/tk libraries.

To include the `scid-web` browser interface in the bundle, use `build_app_web.sh` instead. It runs the same steps, then builds the React page and `scid-web`, installs both into `ScidCommunity.app/Contents/scid`, adds the `--web` launcher, signs the bundle and checks that the server answers. `--clean` starts from nothing, `--zip` also writes `scidCommunity-macos.zip`, and `-h` lists the other options. It needs CMake and Node.js 20 or newer in addition to the Xcode command line tools; `scid-web` starts from **Windows ▸ Web Interface** in the app, or from `ScidCommunity.app/Contents/MacOS/scidCommunity --web <database folder>`.

### Linux
Requires: `tcl8.6-dev`, `tk8.6-dev` (or equivalent for your distribution). It will now compile against tk and tcl 9.0 libraries (e.g. Fedora Rawhide `tcl-devel` and `tk-devel`).

**Sound Support**: scidCommunity uses a multi-backend audio system that attempts to find the best available player on your system.
- **Linux**: Works with `pw-play` (PipeWire), `paplay` (PulseAudio), `aplay` (ALSA), or the `tcl-snack` package.
- **Windows**: Uses `powershell` or the included `scidsnd.exe`.
- **macOS**: Uses `afplay`.

```sh
git clone https://github.com/whelanh/scidCommunity.git
cd scidCommunity
./configure
make
sudo make install
```

To install the `scid-web` browser interface as well, run `./install_web.sh` instead. It runs the same `make clean`, `./configure`, `make` and `sudo make install` steps, then builds the web page and `scid-web` and installs them beside `scidCommunity` (`SHAREDIR`, default `/usr/local/share/scidCommunity`) with a `scid-web` symlink in `BINDIR`. It needs CMake and Node.js 20 or newer in addition to the Tcl/Tk development packages; `./install_web.sh -h` lists the options.

#### CMake Build
```sh
git clone https://github.com/whelanh/scidCommunity.git
cd scidCommunity
mkdir build && cd build
cmake -DCMAKE_BUILD_TYPE=Release ..
make -j$(nproc)
sudo make install
```

#### Profile-guided build (`make` only)
```sh
./configure
make pgo
```
`make pgo` builds the binary with instrumentation, runs the headless CQL
benchmark to record which paths a search actually takes, and rebuilds with that
profile. The result is a normal `-O3` binary; the profile only improves inlining
and code layout. `PGO_TRAIN` overrides the training run, for example
`make pgo PGO_TRAIN="./scidCommunity tests/cql/bench.tcl tests/tcl/search_moves.pgn 100000 1000"`.
The training run opens no window but the binary initialises Tk, so a machine
with no X server should wrap it: `PGO_TRAIN="xvfb-run -a ./scidCommunity ..."`.

## Tests

Adding or running a test harness, and what CI needs for a new one, is described in [docs/TESTING.md](docs/TESTING.md).

## Contributors

- **[Hugh Whelan](https://github.com/whelanh)** — maintainer
- **[Venkat Krishnamurthy](https://github.com/kayvee42)** — focuses on the macOS version (build, packaging and platform fixes) and redesigned the PGN Window buttons
- **[David Crandall](https://github.com/Triquetra)** — AI provider channels for Game Comment (local, OpenAI-compatible and OpenCode models) and the game review feature.  He has also added other new features like CQL search, and he has taken the lead on simplifying scidCommunity to use one engine mode protocol. He extended all-open-databases search to CQL, Material and Comments. He added database presets for searches and refined game review, plain-PGN diagrams and engine-preset limits. He recently made multi-database searches an editable chain of steps, and gave the game review coach its own settings and live replies. Along the way he has cleaned up a significant amount of obsolete and/or inconsistent code.
- **[Tommaso Bergamasco](https://github.com/TBergh98)** — designed the Lichess study publishing feature, the OpenBook Rich (.obr) opening-book reader, and the CTG to .obr converter. He is also the creator of the "Woodpecker" training module under the **Play** menu and has contributed to Tree View loading speedups. He recently created the import capability for .2cbh and classic .cbh ChessBase databases and folder conversion of PGN or ChessBase files into Scid databases. He authored the new .scid database to .2cbh export capability. He created the Opening Builder, which builds an annotated opening file from the position on the board. He has also strengthened the testing framework, and recently refined the variation, Book and Tree windows.
- **[Tony Acero](https://github.com/aacero)** — created `scid-web`, the browser interface: a C++20 HTTP server over the Scid database code and a React web page with the game list, searches, opening tree, books, engine analysis, extensive e-board (driverless!) integrations, and game editing.
- **[Giuseppe Cino](https://github.com/GAC-Machine)** — created the Download Manager: one-click installs of free local engines and the Lucas Chess collection, the Lichess Cloud and ChessDB cloud engines, downloads of large game collections and TWIC, and imports of Lichess and Listudy studies. He also created Quick Find, the search box that finds commands, windows, databases, games, players, openings, engines, preferences and help pages.
- **[Szustan](https://github.com/Szustan)** - Has faithfully maintained the Polish language translation file throughout the many changes in scidCommunity.
- **[Ejner Borgbjerg](https://github.com/eborgbjerg)** — Danish interface translation, and searching all open databases from the Header, Board and Moves searches.
- **[daSilva65](https://github.com/daSilva65)** - Portuguese translations.
- **[IttacusFc](https://github.com/IttacusFc)** - French translations and a much needed review and updating of scidCommunity's help content.
- **[ukscid](https://github.com/ukscid)** - German translation corrections, small images for the captured pieces in every piece set, and theme fixes for the Lichess windows.

### Translations

The interface is translated in `tcl/lang/`, one catalogue per language, and the
language is added to the **Options → Language** menu by `addLanguage` in
`tcl/language.tcl`. A catalogue does not have to be complete: any key it leaves
out falls back to English, so a language can grow over time. If you would like
to add a language or keep an existing one in step, see
[docs/ADDING_A_LANGUAGE.md](docs/ADDING_A_LANGUAGE.md) for the files to change,
the maintenance tools and the checks to run. Native speakers can review their
catalogue in one spreadsheet instead of editing Tcl: see
[tcl/lang/LANGTOOL.md](tcl/lang/LANGTOOL.md).


### Acknowledgements

Thanks to [Uwe Klimmek](https://codeberg.org/scid/scid) for the [scid](https://codeberg.org/scid/scid) source code from his fork which is responsible for the enhanced look of the buttons below the Chessboard, the engine settings dialog, and PGN Viewer.  Thanks also to [@steveannus](https://github.com/steveannus) and the *Scid vs. PC* codebase for features adopted like *My Player Names*, the ability to view multiple books in the **Book Window** and the CQL search code.

Electronic chess board support relies on the free e-board drivers developed by [Graham O'Neill](https://goneill.co.nz) ([https://goneill.co.nz/chess](https://goneill.co.nz/chess)). The drivers are Graham's own work, are not part of scidCommunity and are downloaded from his site.




