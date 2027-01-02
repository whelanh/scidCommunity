# Changelog

scidCommunity is a free chess database and analysis program. This page records every published release, newest first, in plain language for players rather than programmers.

A scidCommunity version has three numbers and a build number, for example **5.1.4.68**. Every build is published with its own Windows, macOS and Linux downloads, so this list is long: most releases are small, and a release that changed nothing you can see still gets an entry so that the record is complete.

- **Who made it.** The names at the end of a line are the people whose pull requests delivered that change; the linked numbers are the pull requests themselves.
- **Where to read more.** A new feature links to its help page or document where one already exists.
- **Where work came from.** When code, pieces or themes were ported or adapted from another free-software project, that project is named and linked.
- **What is covered.** This page starts with the first scidCommunity release. The program's ancestry — Scid itself, up to version 5.1.0 — is not repeated here.

The latest downloads are on the [Releases page](https://github.com/whelanh/scidCommunity/releases).

---
## 5.1.5.03 - 2 January 2027
- **Quick Find: search the whole program from one box.** Press Ctrl+K or Ctrl+Space, or type in the new search field at the top of the main window, to find commands, windows, databases, games, players, openings, engines, preferences and help pages, and open them from the keyboard. Results can be limited to one category and shown as a list or a grid. **Show Quick Find Bar** in the **Options** menu hides the field. — thanks to @GAC-Machine ([#815](https://github.com/whelanh/scidCommunity/pull/815)).
- **Choose the words Game Review writes.** **Review Settings** has a **Labels** tab with a checkbox for each word, such as Best, Good or Book; move marks and evaluations are written as before. — thanks to @Triquetra ([#817](https://github.com/whelanh/scidCommunity/pull/817); see [docs/review-ui.md](docs/review-ui.md)).
- **Fewer position symbols in a review.** An assessment such as `+=` is now written only where the balance of the game changes. The new **Replace conflicting marks and assessments** option, on by default, decides whether the review's symbols replace yours on the same move; the others are no longer removed. — thanks to @Triquetra ([#817](https://github.com/whelanh/scidCommunity/pull/817)).
- **Ratings up to 4095.** Imports and searches stopped at 4000, and the game list's search box at 3999. Games imported earlier with a higher rating must be imported again to show it. — thanks to @whelanh ([#820](https://github.com/whelanh/scidCommunity/pull/820); see [Discussion #818](https://github.com/whelanh/scidCommunity/discussions/818)).
- **Import my Lichess and Import my chess.com remember what you entered**, also after a restart. — thanks to @whelanh ([#822](https://github.com/whelanh/scidCommunity/pull/822); see [Discussion #819](https://github.com/whelanh/scidCommunity/discussions/819)).
- **The PGN Viewer keeps the size you give it** on Windows, instead of jumping to another one. — thanks to @whelanh ([#821](https://github.com/whelanh/scidCommunity/pull/821); see [issue #805](https://github.com/whelanh/scidCommunity/issues/805)).
- **Privacy policy.** [PRIVACY.md](PRIVACY.md) says what the program stores on your computer and what each online feature sends. — thanks to @Triquetra ([#812](https://github.com/whelanh/scidCommunity/pull/812)).
- Updated translations.
- Behind the scenes: updated Copr and Flatpak package data.

---
## 5.1.5.02 - 31 December 2026
- **Windows open faster.** The Tree, Book and Preferences windows appear at once and fill in afterwards, and opening a window no longer makes the whole program redraw first, which could take seconds on Windows. — thanks to @Triquetra ([#807](https://github.com/whelanh/scidCommunity/pull/807)).
- **A Game List window closes with its database** instead of switching to another one, unless it is docked and the only one open; it then shows the clipbase. Opening a database as a tree no longer opens an extra Game List window. — thanks to @Triquetra ([#807](https://github.com/whelanh/scidCommunity/pull/807); see the *Game List* help page).
- **Review progress goes idle** when you close the engine window, or stop or replace its engine, during a **Rapid annotate** run. — thanks to @Triquetra ([#807](https://github.com/whelanh/scidCommunity/pull/807)).
- **Graphs follow the theme.** The rating, filter, time, score, ECO and tree graphs are now readable on dark themes. — thanks to @ukscid ([#809](https://github.com/whelanh/scidCommunity/pull/809)) and @whelanh ([#811](https://github.com/whelanh/scidCommunity/pull/811)).
- **The web interface shows more of a game.** Arrows and coloured squares saved in comments appear on the board, and a graph of the evaluations and clock times takes you to the move you click. — thanks to @aacero ([#808](https://github.com/whelanh/scidCommunity/pull/808)).
- **Undo, redo and reload in the web interface.** Ctrl+Z and Ctrl+Y undo and redo your edits, **Reload** discards them, and refreshing the page returns to the same database, game and move. — thanks to @aacero ([#808](https://github.com/whelanh/scidCommunity/pull/808)).
- **Threats and other good moves in the web interface.** A **Threat** button shows what your opponent threatens as a red arrow, and in Quiz mode the new **Alts** switch has the engine give credit for strong moves other than the game's. — thanks to @aacero ([#810](https://github.com/whelanh/scidCommunity/pull/810)).
- Updated Polish translation — thanks to @Szustan.
- Behind the scenes: updated Copr and Flatpak package data.

---
## 5.1.5.01 - 30 December 2026
- **A list of annotators in Header Search.** The **...** button beside the **Tag** fields lists every annotator with their number of games, and how many of those have written comments. Click a number to find those games, or select several spellings of a name and press **Replace** to correct them throughout the database (this has no undo). It works for other extra tags too. — thanks to @whelanh ([#802](https://github.com/whelanh/scidCommunity/pull/802), [#806](https://github.com/whelanh/scidCommunity/pull/806); see the *Searches* help page and [Discussion #801](https://github.com/whelanh/scidCommunity/discussions/801)).
- **ECO codes with their number of games.** The **...** button beside the ECO fields in Header Search now opens a table of the codes, openings and game counts, in place of the fixed list of ranges. Click a number to find its games, or select several codes for a range. — thanks to @whelanh ([#806](https://github.com/whelanh/scidCommunity/pull/806)).
- **No more duplicate games when importing on Windows.** An import that added more than a few new games stopped recognising those already in the database and added them again. — thanks to @whelanh ([#803](https://github.com/whelanh/scidCommunity/pull/803); see [issue #649](https://github.com/whelanh/scidCommunity/issues/649)).
- **Finished games leave the Your Turn and Waiting lists** in **Play on LSS** and **Play on ICCF**; their results are still saved. — thanks to @whelanh ([#799](https://github.com/whelanh/scidCommunity/pull/799)).
- **Menus close when you switch to another program** on Linux, instead of staying on top of it. — thanks to @whelanh ([#800](https://github.com/whelanh/scidCommunity/pull/800); fixes [#798](https://github.com/whelanh/scidCommunity/issues/798)).
- Updated translations.
- Behind the scenes: updated Copr and Flatpak package data.

---
## 5.1.5.00 - 28 December 2026
- **Opening Builder: an opening file from the position on the board.** **Tools > Opening Builder** adds to the open game the lines worth studying: one move for your side, the replies you are likely to meet, and comments that say why a move is there. Choose your colour, how much to cover, your opponents' average Elo and a style (Main lines, Trending, Sidelines, Sharp, Gambits or Solid); the moves come from a reference database, with an optional opening book and Lichess cloud evaluations. One Undo takes the whole build back. — thanks to @TBergh98 ([#795](https://github.com/whelanh/scidCommunity/pull/795); see [docs/opening-builder.md](docs/opening-builder.md) and the *Opening Builder* help page).
- **Merge Game in lets you choose the game.** After you pick the database, a window lists its games, with a search field and a preview of the result; nothing changes until **OK**. You can also merge two games of the same database. — thanks to @TBergh98 ([#784](https://github.com/whelanh/scidCommunity/pull/784)).
- **Merge a single variation.** **Merge Variation in**, in the PGN window's right-click menu, adds just the variation you clicked to a game you choose. — thanks to @TBergh98 ([#786](https://github.com/whelanh/scidCommunity/pull/786)).
- **Merging adds only what is new.** Moves the game already has, also in a variation, are no longer written twice, and comments on shared moves are joined. Text written by Game Review is left out. — thanks to @TBergh98 ([#783](https://github.com/whelanh/scidCommunity/pull/783)).
- **A right click in the PGN window acts on what you clicked.** Deleting a variation from a comment's menu could delete a different one. A right click now only opens the menu; the board moves when you choose an entry. — thanks to @TBergh98 ([#782](https://github.com/whelanh/scidCommunity/pull/782)).
- **Woodpecker: try your own moves** once the solution is shown, with or without an engine; the puzzle set is not changed. The panel also shows the time of the current exercise. — thanks to @TBergh98 ([#796](https://github.com/whelanh/scidCommunity/pull/796)).
- **The mouse wheel over the Book window only scrolls the moves**; on Linux it also stepped through the game. — thanks to @TBergh98 ([#793](https://github.com/whelanh/scidCommunity/pull/793)).
- **The PGN window no longer jumps** when you press an arrow key at the end of a variation or game. — thanks to @TBergh98 ([#792](https://github.com/whelanh/scidCommunity/pull/792)).
- **Help and translations.** The help on entering moves no longer describes options that are gone — thanks to @whelanh ([#791](https://github.com/whelanh/scidCommunity/pull/791)); its French version is updated — thanks to @IttacusFc ([#788](https://github.com/whelanh/scidCommunity/pull/788)); the German translation is updated — thanks to @ukscid ([#787](https://github.com/whelanh/scidCommunity/pull/787)); and other translations are updated.
- Behind the scenes: clearer instructions for running the tests — thanks to @whelanh ([#785](https://github.com/whelanh/scidCommunity/pull/785)); and updated Copr and Flatpak package data.

---
## 5.1.4.99 - 26 December 2026
- **Ctrl+C and Ctrl+V copy and paste whole games** as PGN (Cmd on macOS), so games move between scidCommunity, Lichess and ChessBase. On the board they act on the current game, in a game list on the selected games, and a text with several games can be added all at once. **Edit > Paste Game from Clipboard** now pastes directly; the import window is still at Ctrl+Shift+I. — thanks to @TBergh98 ([#781](https://github.com/whelanh/scidCommunity/pull/781)) and @whelanh.
- **The game list's search box finds events and sites too**, not only players. Type `player Carlsen` to search the names alone. — thanks to @TBergh98 ([#780](https://github.com/whelanh/scidCommunity/pull/780)).
- **Woodpecker sessions no longer leave databases open.** In-memory databases can now be closed. — thanks to @TBergh98 ([#779](https://github.com/whelanh/scidCommunity/pull/779)).
- Updated translations.
- Behind the scenes: updated Copr and Flatpak package data.

---
## 5.1.4.98 - 25 December 2026
- **Games are saved into the right database.** Closing a database other than the current one and choosing **Save** wrote the changed game over the game with the same number in the current database; it now goes into the database being closed, which the dialog names. An engine tournament that saves a game also no longer changes the current database, so a later save cannot overwrite the wrong game. — thanks to @TBergh98 ([#774](https://github.com/whelanh/scidCommunity/pull/774), [#775](https://github.com/whelanh/scidCommunity/pull/775)).
- **Game Review's coach writes clearer overviews.** Each phase paragraph says why the phase began and describes how it went instead of retelling the move notes, and the game's summary is one paragraph that includes the level of play, without a separate **Level** line. Long answers are no longer cut short. — thanks to @Triquetra ([#770](https://github.com/whelanh/scidCommunity/pull/770); see [docs/review-ui.md](docs/review-ui.md)).
- **Game Review follows the opening book past variations.** Book moves after a move with variations are now marked as book instead of being judged by the engine. — thanks to @TBergh98 ([#777](https://github.com/whelanh/scidCommunity/pull/777)).
- **No more error when Game Review cannot start**, for example with an engine that is not UCI; the status line alone says why. — thanks to @TBergh98 ([#778](https://github.com/whelanh/scidCommunity/pull/778)).
- Behind the scenes: a stricter comment editor test — thanks to @TBergh98 ([#776](https://github.com/whelanh/scidCommunity/pull/776)); and updated Copr and Flatpak package data.

---
## 5.1.4.97 - 24 December 2026
- **Stepping through a game no longer waits.** With a large database and an engine running, the board, notation and comment editor now follow each step at once, and the Tree, Book and position-filtered game lists catch up when you pause. — thanks to @TBergh98 ([#768](https://github.com/whelanh/scidCommunity/pull/768)).
- **Merge Game can include variations and comments**, through a new checkbox that is on by default. A merged game also no longer saves wrong moves, or becomes unreadable, after a transposition. — thanks to @TBergh98 ([#761](https://github.com/whelanh/scidCommunity/pull/761), [#764](https://github.com/whelanh/scidCommunity/pull/764)).
- **Tree masks keep your symbols.** The **Annotations** option only displays the database's symbols and no longer overwrites the mask's, the symbol column shows every move symbol, and `O-O` is no longer confused with `O-O-O`. — thanks to @TBergh98 ([#762](https://github.com/whelanh/scidCommunity/pull/762), [#763](https://github.com/whelanh/scidCommunity/pull/763)) and @whelanh ([#767](https://github.com/whelanh/scidCommunity/pull/767)).
- **Tablebase results are right.** Wins and losses were swapped, other verdicts are now named from the mover's side, and the best move stays first. — thanks to @ukscid ([#757](https://github.com/whelanh/scidCommunity/pull/757), [#759](https://github.com/whelanh/scidCommunity/pull/759)) and @whelanh ([#758](https://github.com/whelanh/scidCommunity/pull/758)).
- **Dock from the menubar.** An undocked window has a **⬓** entry in its menubar (a **Dock** menu on macOS) in place of the old docking popup. — thanks to @ukscid ([#771](https://github.com/whelanh/scidCommunity/pull/771)) and @whelanh ([#772](https://github.com/whelanh/scidCommunity/pull/772)).
- **The Book window's settings are behind a gear**, leaving more room for the moves. — thanks to @TBergh98 ([#760](https://github.com/whelanh/scidCommunity/pull/760)).
- **The PGN window keeps the current move in the middle** by default; turn off **Center Current Move** in its Display menu if you prefer the old way. — thanks to @TBergh98 ([#765](https://github.com/whelanh/scidCommunity/pull/765)).
- **A dragged piece stays where you drop it** when the move is already in the game. — thanks to @TBergh98 ([#766](https://github.com/whelanh/scidCommunity/pull/766)).
- **Dialogs on Hyprland** open over the main window instead of across two monitors. — thanks to @TBergh98 ([#769](https://github.com/whelanh/scidCommunity/pull/769)).
- Updated translations.
- Behind the scenes: updated Copr and Flatpak package data.

---
## 5.1.4.96 - 23 December 2026
- **Game Review's coach: settings in one place, and replies you can watch.** **Review Settings** now has a **Coach** tab with the provider, model, reasoning effort, saved presets and two time limits, and Phoenix Grove joins the providers. The model's thinking and answer appear beside the board as they arrive, and a reply cut off at the model's output limit is continued automatically. — thanks to @Triquetra ([#750](https://github.com/whelanh/scidCommunity/pull/750); see [docs/review-ui.md](docs/review-ui.md)).
- **The variation window stays where you put it.** Once moved, it opens in the same place, also after a restart. On Linux it no longer closes when the pointer or focus leaves it. — thanks to @TBergh98 ([#752](https://github.com/whelanh/scidCommunity/pull/752)).
- **A click in the Book window always plays the move.** Clicking the game's next move no longer opens the variation window instead when the position has variations. — thanks to @TBergh98 ([#753](https://github.com/whelanh/scidCommunity/pull/753)).
- **Captured pieces are shown with every piece set.** Sets without small images showed none and could cause an error; the missing images are added, and a set that lacks them borrows the default set's. — thanks to @ukscid ([#755](https://github.com/whelanh/scidCommunity/pull/755)) and @whelanh ([#756](https://github.com/whelanh/scidCommunity/pull/756)).
- **Resigning asks first.** **Play on LSS** and **Play on ICCF** ask for confirmation before marking a game as resigned, and in the LSS window a click below the last game no longer acts on the selected one. — thanks to @whelanh ([#751](https://github.com/whelanh/scidCommunity/pull/751)).
- **No more white borders** in the Lichess evaluation, puzzle and tournament windows on dark themes. — thanks to @ukscid ([#748](https://github.com/whelanh/scidCommunity/pull/748)).
- **Help and translations.** The *Searches* help page is corrected and its French version brought up to date — thanks to @IttacusFc ([#745](https://github.com/whelanh/scidCommunity/pull/745), [#749](https://github.com/whelanh/scidCommunity/pull/749)); German wording is corrected — thanks to @ukscid ([#747](https://github.com/whelanh/scidCommunity/pull/747)); and other translations are updated.
- Behind the scenes: updated Copr and Flatpak package data.

---
## 5.1.4.95 - 22 December 2026
- **The Snap keeps your settings across updates.** In the Snap version, your user folder (settings, engine list and the paths the Download Manager saves) now lives in a folder snapd does not delete, so engines and directories no longer stop working a few updates later. The first start copies your existing settings across, and paths into an old revision folder are rewritten; if the copy fails, the next start tries again. Other versions are unchanged. — thanks to @whelanh ([#738](https://github.com/whelanh/scidCommunity/pull/738); see [issue #737](https://github.com/whelanh/scidCommunity/issues/737)).
- **Next page stops at the last page.** In a view of several databases, pressing **Next page** on the last page no longer shows an empty page that needed one extra **Previous page** press to leave for each press; the last page stays on screen. — thanks to @whelanh ([#744](https://github.com/whelanh/scidCommunity/pull/744); see [issue #743](https://github.com/whelanh/scidCommunity/issues/743)).
- **The Moves help page is correct.** The in-program help for entering moves no longer says right-click takes back a move or lists annotation key sequences removed long ago; it describes Ctrl+Z or the Left arrow, and the comment editor or the PGN window's right-click menu for annotation symbols. — thanks to @whelanh ([#739](https://github.com/whelanh/scidCommunity/pull/739); see [Discussion #728](https://github.com/whelanh/scidCommunity/discussions/728)).
- **French help.** The French help pages are improved. — thanks to @IttacusFc ([#741](https://github.com/whelanh/scidCommunity/pull/741); see [issue #740](https://github.com/whelanh/scidCommunity/issues/740)).
- Behind the scenes: unused code, images and obsolete build files are removed, and the copyright notices are updated — thanks to @whelanh ([#742](https://github.com/whelanh/scidCommunity/pull/742)); and updated Copr and Flatpak package data.

---
## 5.1.4.94 - 20 December 2026
- **Guided replay stops on annotated moves.** When an electronic board guides you through a game, it now waits on a move that has a comment or a move-quality mark (`!!`, `!`, `!?`, `?!`, `?`, `??`) until you press Forward. Clock and evaluation tags alone do not stop it. A new switch, **E-board: stop on annotated moves**, below the pause setting, turns this off (it is on by default). With the switch off, the game waits up to five seconds for an annotation's sound cue to finish before it moves on, so the cue is not cut off. — thanks to @aacero ([#736](https://github.com/whelanh/scidCommunity/pull/736); see [Discussion #658](https://github.com/whelanh/scidCommunity/discussions/658) and the *Electronic Chess Boards* help page).
- **Search windows stay in front, and you choose whether they close.** A new **Search** page in **Options > Preferences** has two settings. **Keep search windows above the main window** is on by default; turn it off to make search windows normal windows again, which suits tiling window managers. **Close a search window after a search** is off by default, so you can make the next AND, OR or ignore search from the same window, whether it searched one database, several or a view. A failed or cancelled search keeps its window open, and so does a CQL search, so you can read its statistics. — thanks to @Triquetra ([#734](https://github.com/whelanh/scidCommunity/pull/734); see the *Searches* help page).
- **The Edit stack dialog is quicker and easier to use.** It opens at once, also on Windows and with a large database, and the step counts fill in one at a time. A group no longer repeats its operator on its first step, and the first row no longer shows its implied AND. A dragged row and the place it will land are now shown. When you reorder steps in a way that cannot change the result, Apply keeps the result and its count without running the searches again. — thanks to @Triquetra ([#734](https://github.com/whelanh/scidCommunity/pull/734)).
- **Re-importing chess.com games no longer makes twins.** chess.com's PGN downloads now give every game a new kind of Link. Before this fix, a game you had imported earlier under its old numeric Link was added a second time. The two Links are now recognised as one game when the game's UTC time matches, and its UTC date too where both copies have one. A daily game that has finished since you first imported it gets its result updated. — thanks to @whelanh ([#735](https://github.com/whelanh/scidCommunity/pull/735); fixes [#649](https://github.com/whelanh/scidCommunity/issues/649)).
- Updated translations.

---
## 5.1.4.93 - 19 December 2026
- **Merging collections skips more of the games you already have.** Importing without duplicates — as the Download Manager does when it adds TWIC to Lumbra's Gigabase — now recognises a game under another spelling of the players' names: `Carlsen,M` and `Carlsen, Magnus`, accents and apostrophes, and a name written in full or with initials, while `Polgar,J` and `Polgar,Z` stay apart. For a game of ten half-moves or more, the same year and month and one move list that continues the other are enough, whatever the day or the result; a shorter or equal copy is skipped, and a longer copy replaces an unannotated shorter one in place, keeping its flags, extra tags and your annotations, its fuller player names and its more precise date, and a Lichess address in the Site tag. Copies with the same online Link (chess.com or Lichess) are matched first, and different Links stay separate. To keep two games of one match apart, a prefix match also needs the same round, date or Link, and repertoire or study lines with unnamed players or unknown years are all kept. It also works inside one import of several TWIC issues. — thanks to @GAC-Machine ([#732](https://github.com/whelanh/scidCommunity/pull/732), [#733](https://github.com/whelanh/scidCommunity/pull/733)) and @whelanh.
- **PGN files from TWIC and ChessBase read more cleanly.** The forfeit results `+/-`, `-/+`, `-/-` and `0-0` and the typos `1-O` and `O-1` no longer cause castling or missing-result errors, while `0-0` castling and `+/-` evaluations inside games still work; a date with stray trailing characters such as `2021.05.09\`` is read, and a day written with three or more digits is treated as unknown instead of being cut short; and the byte-order mark at the start of each downloaded TWIC issue is removed when issues are joined. — thanks to @GAC-Machine ([#732](https://github.com/whelanh/scidCommunity/pull/732), [#733](https://github.com/whelanh/scidCommunity/pull/733)) and @whelanh.
- **Keyboard move entry works on the board again.** Typing a move while the board has the focus plays it, as it did before the mouse-wheel fix, and deleting what you typed no longer lets Auto-expand play the only legal move. Text in Game Info can be selected and copied, and the *Moves* help page and the Tips of the Day describe what the program does today. — thanks to @whelanh ([#729](https://github.com/whelanh/scidCommunity/pull/729); see [Discussion #728](https://github.com/whelanh/scidCommunity/discussions/728)).
- **Electronic boards: annotation sounds in German, and a pause in guided replay.** With German chosen, the annotation sound cues were silent; they are now played from the shipped sounds, while spoken moves still come from the language's own folder. A new setting, **E-board: pause before the next move (seconds)**, below the guided replay switch, waits that long before the board lights the next move, so a game is not rushed through (default 0, as before). — thanks to @whelanh ([#730](https://github.com/whelanh/scidCommunity/pull/730); see [Discussion #658](https://github.com/whelanh/scidCommunity/discussions/658)).
- **A random game in the web interface.** The board's game navigation has a die button, and the **r** key, that load a random game from the list; stepping back returns through the games you visited. — thanks to @aacero ([#725](https://github.com/whelanh/scidCommunity/pull/725); see [web_server/README.md](web_server/README.md)).
- **French help and translations.** New features and corrections in the French translation. — thanks to @IttacusFc ([#727](https://github.com/whelanh/scidCommunity/pull/727)).
- **Portuguese.** The Portuguese translation is updated. — thanks to @daSilva65.
- Updated translations.

---
## 5.1.4.92 - 18 December 2026
- **A Download Manager.** **Tools > Download Manager...** (also on the **Database** menu and as a button in **Configure Engines**) gathers in one window what scidCommunity can download for you. **Engines**: twelve free UCI engines — Stockfish, Reckless, PlentyChess, pawnocchio, Obsidian, Gaia, Viridithas, Caissa, Berserk, Fairy-Stockfish, Leela Chess Zero and Maia — download from their latest releases, picking the build that suits your processor, are checked to start, and are added to your engine list; the **Other (Lucas Chess)** tab installs the Lucas Chess collection, its depth-limited sparring versions now keeping their depth, and **Load Local Engine...** adds an engine you already have. **Lichess Cloud** and **ChessDB** can be added as cloud engines that show their stored lines, scores and win/draw/loss figures in the Engine Window; they are not offered to tools that need an engine of their own, such as Game Review, tournaments or Finish Game. **Databases**: Lumbra's Gigabase, Ajedrez Data, MillionBase and TWIC — the latest issue, the current year or every issue — go into a new database or an open one. **Studies**: curated Lichess and Listudy studies of endgames, openings, middlegames, game collections and tournaments, or any study by its address or a Lichess user's name, import into a database. The Database menu's separate import entries and the Configure Engines **Lucas Chess** button are replaced by the Download Manager. — thanks to @GAC-Machine ([#720](https://github.com/whelanh/scidCommunity/pull/720)) and @whelanh ([#721](https://github.com/whelanh/scidCommunity/pull/721)).
- **Guided replay on an electronic board.** When an e-board driver lights the game's next move and you make it on the board, the game steps on to the next move by itself, so a game can be played through on the board without touching the screen. It works with each of Graham O'Neill's board drivers once he releases the version that reports a completed move (newer than his October 2026 releases); until then the game steps on with the Forward button as before. It can be switched off in the engine window's configuration. — thanks to @whelanh ([#703](https://github.com/whelanh/scidCommunity/pull/703), [#705](https://github.com/whelanh/scidCommunity/pull/705); see [Discussion #658](https://github.com/whelanh/scidCommunity/discussions/658) and the *Electronic Chess Boards* help page).
- **The board window's material and evaluation bar.** The toolbar's material button and Game Info's **Show Material Values** are one switch; each player's name bar takes its side's colour with the pieces it has captured drawn on it; hovering the evaluation bar shows the score as a number; and a new **Analysis** page in **Options > Preferences** sets how many pawns the bar spans. — thanks to @Triquetra ([#712](https://github.com/whelanh/scidCommunity/pull/712)).
- **Menu help beside the menu.** Hovering a menu item shows its help in a small popup next to the menu instead of replacing the move's comment in the board's information bar, and that popup, the tooltips and the file list in Linux's Open dialog follow **Options > Fonts**. — thanks to @Triquetra ([#716](https://github.com/whelanh/scidCommunity/pull/716)) and @whelanh ([#717](https://github.com/whelanh/scidCommunity/pull/717)).
- **Game Review's labels and commentary.** A move's label now says only how much of the winning chance it gave up, from the same score its comment prints, so a piece given away when the win was already certain is no longer called a blunder; the written commentary names the moves the game played and claims only what the facts show. — thanks to @Triquetra ([#700](https://github.com/whelanh/scidCommunity/pull/700); see [docs/review-ui.md](docs/review-ui.md)).
- **Stored Lichess lines into the game.** The Lichess Cloud Eval window opened from the notation window has **Add Move** and **Add All Variations** buttons, like the Engine Window's, each line marked with its Lichess score. — thanks to @whelanh ([#711](https://github.com/whelanh/scidCommunity/pull/711)).
- **The Engine Window shows move numbers again** in its lines, with an **Engine Move Numbers** preference to turn them off. — thanks to @whelanh ([#708](https://github.com/whelanh/scidCommunity/pull/708)).
- **The Database Switcher keeps your place.** Clicking an open database's card returns to the game you had loaded in it instead of game 1. — thanks to @whelanh ([#701](https://github.com/whelanh/scidCommunity/pull/701); see [Discussion #699](https://github.com/whelanh/scidCommunity/discussions/699)).
- **A search in one database keeps its window open**, so a result can be built up with OR and AND one search at a time; a search over several databases still closes it and shows the merged view. — thanks to @whelanh ([#702](https://github.com/whelanh/scidCommunity/pull/702)).
- **Web interface.** `scid-web` gains tabbed pane groups and two-column layouts for tablets and small laptops, larger touch targets with a **UI Size** setting, and the desktop's sound cues for annotations and comments. With an electronic board it can pause before lighting the next move, reveal the move's start and end squares one after the other, and light the board's corners or the destination square for an annotated move; a Chessnut Evo that goes to sleep or loses its network is noticed, announced with a chime and offered a one-click reconnect, and the board's orientation can be White, Black or Auto. An engine left running by a closed or reloaded browser tab is stopped. — thanks to @aacero ([#698](https://github.com/whelanh/scidCommunity/pull/698), [#706](https://github.com/whelanh/scidCommunity/pull/706), [#707](https://github.com/whelanh/scidCommunity/pull/707), [#709](https://github.com/whelanh/scidCommunity/pull/709), [#710](https://github.com/whelanh/scidCommunity/pull/710), [#713](https://github.com/whelanh/scidCommunity/pull/713), [#714](https://github.com/whelanh/scidCommunity/pull/714); see [web_server/README.md](web_server/README.md)).
- **Quiz mode in the web interface.** Quiz mode keeps a first-attempt score that lasts across games until reset, shows whether each guess was mainline, hinted, a sideline or off-mainline with a **Back** retry button, and can switch the side to guess and auto-play move 1. Prev/Next buttons and PageUp/PageDown step through the current game list, and a Chessnut Evo flashes green or amber for a hit or miss and lights castling destinations correctly. — thanks to @aacero ([#722](https://github.com/whelanh/scidCommunity/pull/722)).
- Behind the scenes: small fixes to the web interface's install script — thanks to @whelanh ([#718](https://github.com/whelanh/scidCommunity/pull/718)); a *tcl-comments* skill sets four short rules for comments in the Tcl code — thanks to @TBergh98 ([#719](https://github.com/whelanh/scidCommunity/pull/719)); and updated Copr and Flatpak package data.
- **French help.** The French help pages are revised and corrected throughout. — thanks to @IttacusFc ([#723](https://github.com/whelanh/scidCommunity/pull/723)).
- Updated translations.

---
## 5.1.4.91 - 14 December 2026
- **Electronic chess boards in the web interface.** `scid-web` can now connect directly from the browser to Chessnut Pro, Air, Air+ and Go boards over USB or Bluetooth, and to a Chessnut Evo over its Chessnut Socket WebSocket, with no driver to install. On connecting, the board must match the position on screen before moves are accepted, and misplaced squares light up until each piece is placed; moving a piece plays the game, castling works king-first or rook-first, taking back the last move steps the game back, and **Physical board rotated** turns the board for Black at the bottom. With **Guide next game move** on, the board lights the next move for play over the physical board; in **Quiz** mode with it on, the board stays dark on your turn and lights only the opponent's replies, and lifting your own king for a second — or the **Hint** button on screen — shows the next move with a yellow arrow. A **Board** panel in the top bar connects the board, shows its battery and sync state, and sets LEDs, guidance, rotation and sound cues. USB and Bluetooth need a Chromium browser over localhost or HTTPS; the Evo's WebSocket works in any modern browser and on its own touchscreen. — thanks to @aacero ([#692](https://github.com/whelanh/scidCommunity/pull/692), [#695](https://github.com/whelanh/scidCommunity/pull/695), [#697](https://github.com/whelanh/scidCommunity/pull/697); see [web_server/README.md](web_server/README.md)).
- **A single-pane web interface for phones and the Chessnut Evo screen.** On a narrow or short screen `scid-web` now shows one pane at a time, with **Board**, **Moves**, **Tree**, **Engine** and **Games** tabs along the bottom, a compact move strip and engine line under the board, and a compact menu for databases, search and layout. It can be switched on by hand under **Workbench Layout**, and loading a game brings the Board tab forward. The interface also shows its release version. — thanks to @aacero ([#694](https://github.com/whelanh/scidCommunity/pull/694)).
- **Formatted comments and annotation symbols in the web interface.** Comments formatted in the desktop editor — bold, italic, underline, fonts, sizes and colours — now appear formatted in the notation pane instead of as raw markup, and annotation symbols such as evaluation marks and the diagram symbol **D** appear as glyphs instead of `$N` codes. Multiple move marks are separated by a space. — thanks to @whelanh ([#696](https://github.com/whelanh/scidCommunity/pull/696)).
- **Game Review keeps its symbols straight.** A review now reads back the diagram and assessment symbols it writes, so reviewing a game again keeps one diagram and replaces an assessment instead of adding another, and a mark the review does not own survives the rewrite. — thanks to @Triquetra ([#693](https://github.com/whelanh/scidCommunity/pull/693)).
- **Game Review's written commentary is more careful.** Moves are named as the scoresheet names them, with the game's own move numbers even when it was set up mid-game. The turning point is the first error of the collapse, and its side comes from the evaluation rather than the result, so a resignation, flag-fall or agreed draw cannot move it; a lead the loser gave back is respected, and a game with no turning move is asked for an overview instead. A mistake's punishment is read after the exchange settles and its cost is stated from there — **Black won a knight**, or an even exchange named by its square — while a piece that can be taken back is not called a threat or a fork, and a cost the engine's better move shares is not blamed on the move played. Chess960 castling is read from the king's landing square, and a phase heading is written above the move note on the same move. — thanks to @Triquetra ([#693](https://github.com/whelanh/scidCommunity/pull/693); see [docs/review-ui.md](docs/review-ui.md)).
- **Polish help.** The Polish help pages are updated. — thanks to @Szustan.
- Behind the scenes: new macOS and Linux scripts build and install the browser interface with the program, `make uninstall` removes `scid-web` too, and the web server takes its version from the release build. — thanks to @whelanh.

---
## 5.1.4.90 - 13 December 2026
- **The web interface's game list is yours to arrange.** A new **Columns** button chooses which columns the game list shows and in what order; drag a heading, or use the arrows in the picker, and start from the **Default**, **Compact**, **Openings** or **Full** preset. The choice is kept in the browser. A sortable **Round** column joins the list, a game with one unrated player no longer shows an average Elo, and the table's headings and rows are announced correctly by a screen reader. The page names scidCommunity in its top bar and tab title, a link from another site to the interface's home page opens it instead of being refused, and the interface cannot be shown inside another site's frame. — thanks to @aacero ([#684](https://github.com/whelanh/scidCommunity/pull/684), [#687](https://github.com/whelanh/scidCommunity/pull/687), [#688](https://github.com/whelanh/scidCommunity/pull/688)) and @whelanh ([#678](https://github.com/whelanh/scidCommunity/pull/678), [#690](https://github.com/whelanh/scidCommunity/pull/690)).
- **Electronic chess boards, refined.** A board no longer asks **NEW GAME** each time a game is loaded or an engine window opens, and it starts at the position shown on the screen. Set the driver's **Directory** to the folder it is in, because the driver keeps its settings there. **Play vs. Engine** no longer preselects a board that is already in use as the opponent or coach, and a driver saved as UCI is not sent xboard's commands when it is slow to answer. If a Bluetooth board stops responding, stop and start its engine window to reconnect, and a USB board on Linux needs a udev rule: both are described on the *Electronic Chess Boards* help page. The Flatpak and Snap versions cannot run these drivers — use the deb, rpm or AppImage for a board. — thanks to @whelanh ([#685](https://github.com/whelanh/scidCommunity/pull/685), [#686](https://github.com/whelanh/scidCommunity/pull/686), [#691](https://github.com/whelanh/scidCommunity/pull/691); see [Discussion #658](https://github.com/whelanh/scidCommunity/discussions/658) and the *Electronic Chess Boards* help page).
- **Game Review's written commentary survives a dropped connection.** A request to the model that never reached the endpoint is asked again after 2 and then 8 seconds, as is a gateway's own 502, 503 or 504, while a run spends at most three retries. A failure now says what the transport reported — a refused connection, a name that does not resolve, a TLS failure or a timeout — instead of "no response from the endpoint", and a timeout, a refused key or any other HTTP answer is reported without being retried. A pending retry stops with the review. — thanks to @Triquetra ([#683](https://github.com/whelanh/scidCommunity/pull/683)).
- **ICCF and LSS keep names and messages in any alphabet.** A non-ASCII username, password or message is sent intact instead of being written in the computer's own encoding. — thanks to @TBergh98 ([#674](https://github.com/whelanh/scidCommunity/pull/674)).
- **A TWIC download that gets an HTTP error now fails and says why**, such as `The requested URL returned error: 404`, instead of saving the error page as an archive that no extractor can open. — thanks to @TBergh98 ([#677](https://github.com/whelanh/scidCommunity/pull/677)).
- **The Windows updater starts the installer from a temporary folder whose path contains accented or other non-ASCII characters.** — thanks to @TBergh98 ([#675](https://github.com/whelanh/scidCommunity/pull/675)).
- **Stockfish installed with Homebrew is found on Apple silicon Macs.** A first start with no saved engine list now looks in `/opt/homebrew/bin` as well as `/usr/local/bin`. — thanks to @marginsystems ([#682](https://github.com/whelanh/scidCommunity/pull/682)).
- Behind the scenes: a build made from a clone without release tags takes the fallback version and starts, instead of exiting silently with no window — thanks to @marginsystems ([#680](https://github.com/whelanh/scidCommunity/pull/680)); the unused email package and the help's references to its `.sem` file are gone — thanks to @TBergh98 ([#676](https://github.com/whelanh/scidCommunity/pull/676)); and the web interface's session identifier is no longer guessable when it is opened from a plain http address — thanks to @whelanh.
- Updated Polish translations — thanks to @Szustan ([#689](https://github.com/whelanh/scidCommunity/pull/689)).

---
## 5.1.4.89 - 12 December 2026
- **A web interface.** scidCommunity now comes with `scid-web`, a browser interface served from your own computer: the game list with header, position and material searches, the opening tree, opening books, engine analysis, and game editing that saves back to your Scid databases. Pick **Windows > Web Interface** and it opens in your default browser, showing your bases folder and the databases you used recently; **Windows > Stop Web Interface** stops it, and it stops on its own when scidCommunity closes. A database open in scidCommunity opens read-only in the browser (on Windows, not at all), so close it here to edit its games there. The deb, rpm, AppImage, Snap, macOS and Windows downloads all include it, with nothing else to install, and it can also run on its own: `scid-web ~/chess`, then open http://127.0.0.1:8780. It listens only on your own computer, and pages from other sites cannot reach it. — thanks to @aacero ([#660](https://github.com/whelanh/scidCommunity/pull/660); see [benini/scid issue #236](https://github.com/benini/scid/issues/236)), and to @whelanh for the packages, the Windows version and the menu entry ([#663](https://github.com/whelanh/scidCommunity/pull/663), [#665](https://github.com/whelanh/scidCommunity/pull/665), [#668](https://github.com/whelanh/scidCommunity/pull/668), [#669](https://github.com/whelanh/scidCommunity/pull/669), [#671](https://github.com/whelanh/scidCommunity/pull/671); see the *Web interface* section of the README).
- **Opening books list every move.** A position with a great many book moves no longer has its list cut short in the Book window. Saving a game edited in the web interface keeps its flags, such as Deleted and the user flags. — thanks to @whelanh ([#662](https://github.com/whelanh/scidCommunity/pull/662)).
- **French.** Improved French translations and more of the help in French, with a cleaned-up French help index. — thanks to @IttacusFc ([#661](https://github.com/whelanh/scidCommunity/pull/661)).
- Updated translations.

---
## 5.1.4.88 - 11 December 2026
- **A search result's history is a chain you can see and edit.** The searches that built a view are drawn above its games, oldest first, joined by **AND** or **OR**; **IGNORE** starts a new chain. Click a step to see the result as far as that step, its **¬** to invert that search alone, an operator to turn it from AND to OR, or **×** to remove it, and a count beside each says how many games it left. **Edit stack…** opens the whole chain to reorder, bracket (**Group** and **Ungroup**), invert or remove steps, and **Negate stack** turns the chain around to show the games it left out; **Evaluates as** previews the expression and **Apply and re-run** searches it again. Every search window has a **¬ Invert** box beside AND, OR and IGNORE that clears itself as the search starts, and a replayed step searches the position it was made on rather than whatever the board shows by then. Games removed by hand are a step of the chain too, and a database added to a view has the view's chain run on it so it joins at the same result. — thanks to @Triquetra ([#641](https://github.com/whelanh/scidCommunity/pull/641); see the *Searches* and *The stack above a view's games* help pages).
- **Electronic chess boards.** scidCommunity now uses the free e-board drivers written by [Graham O'Neill](https://goneill.co.nz/chess) as UCI engines, so boards from Certabo, Chessnut, DGT, DGT Pegasus, HOS, iChessOne, Millennium, Novag, Saitek, Square Off, Tabutronic and others can enter moves, follow the game as you step through it, and replay a game from the board, as *Scid vs. PC* does. A move the board reports that is illegal in the position plays the alert sound and is not entered, and the driver can also step back or return to the start. Add the driver as an engine, open it in an Engine Window, and see **Tools > Connect Hardware...** for the details.  — thanks to @whelanh ([#652](https://github.com/whelanh/scidCommunity/pull/652); see [Discussion #651](https://github.com/whelanh/scidCommunity/discussions/651) and the *Electronic Chess Boards* help page).
- **Sound cues for annotations and comments.** A new **Sound cues for annotations and comments** switch in **Options > Preferences > Sounds**, off by default, plays a cue when you step forward onto a move marked !!, !, !?, ?!, ? or ??, and a ding when the move has a comment; a comment that is only clock or evaluation data has no cue. The cues are Kenney's CC0 sounds, and a sound theme may replace them. A move played with the mouse or on an e-board that follows the game is now announced once, with its cues, rather than twice. — thanks to @whelanh ([#654](https://github.com/whelanh/scidCommunity/pull/654); see the *Sounds* help page).
- **PGN viewer steps.** A step that stays at the end of a variation no longer announces a move the board never made, and a step onto a variation after the game's last move is announced. — thanks to @whelanh ([#654](https://github.com/whelanh/scidCommunity/pull/654)).

- **Snap and removable media.** The Snap package now declares the removable-media plug, so files on a USB drive or another partition under `/media`, `/run/media` or `/mnt` can be opened after `sudo snap connect scidcommunity:removable-media`. — thanks to @whelanh ([#655](https://github.com/whelanh/scidCommunity/pull/655); fixes #653).
- **Windows whose saved size is too small** now grow to fit their controls, and **Options > Reset Window Geometry** forgets every saved position and size and puts the open windows back to the size their contents need. — thanks to @Triquetra ([#641](https://github.com/whelanh/scidCommunity/pull/641)).
- Behind the scenes: a stopped or failed search now leaves the databases' filters as it found them, a search window that has closed no longer raises an error on the next search, and a progress window waits to be shown before taking the mouse, so a chain step starts on Hyprland. — thanks to @Triquetra ([#641](https://github.com/whelanh/scidCommunity/pull/641)).
- **Game Review's phase headings are translated.** "Opening phase", "Middlegame phase" and "Endgame phase" now read in the window's language — *Eröffnungsphase*, *Phase d'ouverture*, *Fase de medio juego* — instead of staying English beside figures that were already translated. German, French and Spanish have their own words; another language shows the English heading until its catalogue carries the translation. — thanks to @Triquetra.
- Updated translations.

---
## 5.1.4.87 - 10 December 2026
- **Import the big free game collections.** The Database menu has new entries to import **Lumbra's Gigabase**, **Ajedrez Data Correspondence** and **Ajedrez Data OTB**, and **Download TWIC Games** has moved there from Tools. Each import goes into a new database or an open one; games the database already has are skipped, so running an import again later adds only the new games, such as Lumbra's monthly update. The Ajedrez imports find, download, unpack and import every update on their own. Lumbra's files can only be downloaded from a web browser, so its page opens in the browser and you pick the downloaded file. A PGN file that starts with a byte order mark no longer gets an empty first game, and importing millions of games uses far less memory. — thanks to @whelanh ([#645](https://github.com/whelanh/scidCommunity/pull/645); see [Discussion #634](https://github.com/whelanh/scidCommunity/discussions/634)).
- **Game Review writes commentary.** A model can now write a three-line summary, a paragraph for each phase of the game and a sentence for each annotated move, using only facts the review has worked out from the board and the engine. The report gives one performance rating per side, and the player level the coach names matches it. The request no longer freezes the window while the model thinks. The review's depth and time limits are shared with the Engine Window, the engine lines are shown beside the progress board, every score is from White's side, and the game's Annotator tag records the engine, its limits and the model. — thanks to @Triquetra ([#640](https://github.com/whelanh/scidCommunity/pull/640)).
- **Engine lines carry their score.** Game Review writes each variation's score on its first move, and the Engine Window's **Add all lines** writes it with the depth, both as a White-view `[%eval]`. Adding a line that is already in the game updates its score instead of adding a copy, and a re-review refreshes the scores of variations it wrote earlier. — thanks to @whelanh ([#633](https://github.com/whelanh/scidCommunity/pull/633); see [Discussion #632](https://github.com/whelanh/scidCommunity/discussions/632) and [docs/review-ui.md](docs/review-ui.md)).
- **Engine lines into the comment.** A right-click in the Engine Window's lines adds them to the current move's comment, one line each with its depth and score, after any comment already there. Nothing is copied if the board has moved away from the position the lines are for, and the copy can be undone. — thanks to @whelanh ([#635](https://github.com/whelanh/scidCommunity/pull/635)).
- **Symbols Lichess ignores become comments.** Lichess drops the "aimed against", "better move", "worse move", "equivalent move" and "editor's remark" symbols. **Publish to Lichess study** now writes them as comments, such as `{Worse move}`, and the PGN export dialog has a checkbox to do the same, off by default because Scid and ChessBase read the symbols. — thanks to @TBergh98 ([#646](https://github.com/whelanh/scidCommunity/pull/646)).
- **Window tabs.** A docked window's tab with a menu now shows a close X, like every other tab, followed by a small gear for the menu. The Tree's Close button is gone, "Tree Window 1" is now "Tree 1", and closing the Tree while it is still computing no longer leaves an error. — thanks to @TBergh98 ([#644](https://github.com/whelanh/scidCommunity/pull/644)).
- **Tree masks on dark themes.** A mask no longer draws white boxes in the Tree window on a theme whose background is not white. — thanks to @TBergh98 ([#639](https://github.com/whelanh/scidCommunity/pull/639)).
- **Correspondence Evaluate** comments a move that repeats a position for the third time with "threefold repetition", so you can look again before sending it. — thanks to @TBergh98 ([#637](https://github.com/whelanh/scidCommunity/pull/637)).
- **Game Review** no longer puts the next engine line inside the previous variation after an error while refreshing one. — thanks to @TBergh98 ([#638](https://github.com/whelanh/scidCommunity/pull/638)).
- **The board rescales when Game Info is shown or hidden**, with auto-resize on, and the panel is no longer clipped when shown again. — thanks to @whelanh ([#643](https://github.com/whelanh/scidCommunity/pull/643); fixes #642).
- **Windows updater.** The helper console window closes once the installer has started. — thanks to @whelanh (see [Discussion #631](https://github.com/whelanh/scidCommunity/discussions/631)).
- Updated translations.

---
## 5.1.4.86 - 08 December 2026
- **Open Lichess Tournament works again.** Lichess now blocks the broadcast web pages that scidCommunity read, so the list reported no broadcasts and live games could not be followed. The list now comes from the Lichess API, with one entry per round titled "Tournament - Round", and a live game is followed through its round's PGN. A page that is not a PGN, or a Lichess challenge page, is reported as such instead of being read as moves, and a game missing from the round is no longer mistaken for another one. Opening another game, or a finished one, stops the monitoring. — thanks to @whelanh ([#629](https://github.com/whelanh/scidCommunity/pull/629); fixes #628).
- **Faster start with many large databases.** The Database Switcher draws a database that is not open at once from its file name and fills in its name, game count and icon in the background, and reading a Scid 5 database's description is about 400 times faster on a large one. — thanks to @whelanh ([#619](https://github.com/whelanh/scidCommunity/pull/619)).
- **Set Up Startboard** also adds the Chess960 tags to the game. — thanks to @whelanh.
- Behind the scenes: new checks for the accuracy report, the xfcc evaluation, the Woodpecker trainer and the Chess960 set-up — thanks to @TBergh98 ([#623](https://github.com/whelanh/scidCommunity/pull/623), [#626](https://github.com/whelanh/scidCommunity/pull/626), [#627](https://github.com/whelanh/scidCommunity/pull/627)) and @Triquetra ([#620](https://github.com/whelanh/scidCommunity/pull/620)). An opt-in, non-blocking mutation check runs the tests against small changes to the Tcl lines a pull request adds, and a *mutant-triage* skill helps decide which survivors need a test — thanks to @TBergh98 ([#624](https://github.com/whelanh/scidCommunity/pull/624), [#625](https://github.com/whelanh/scidCommunity/pull/625)).

---
## 5.1.4.85 - 07 December 2026
- **Search views.** A multi-database search result is now a numbered *view*, replacing the "set" wording. Only **Search (new filter)** opens a second view, a view's databases are edited in the picker, a refinement shows in the view that made it, and the merged list names each row's database. — thanks to @Triquetra ([#616](https://github.com/whelanh/scidCommunity/pull/616)).
- **Tree and opening book.** The Tree's move column is only as wide as the longest move (compact for 1000 rows or more), long move strings are still coloured and graphed, and the Tree button bar and Book side panel scroll in a small window with a thin scrollbar. — thanks to @TBergh98 ([#617](https://github.com/whelanh/scidCommunity/pull/617), [#618](https://github.com/whelanh/scidCommunity/pull/618)).
- **Chess960 in ChessBase export.** Chess960 games are written from their numbered start positions. — thanks to @whelanh ([#614](https://github.com/whelanh/scidCommunity/pull/614)).
- Improved French translations and help — thanks to @IttacusFc ([#615](https://github.com/whelanh/scidCommunity/pull/615)).
- **Set Up Startboard** shows the Chess960 number as a FEN. — thanks to @whelanh.
- Windows remember their default size correctly, and the scroll wheel works in pop-down lists inside scrolled panels. — thanks to @whelanh.
- Updated Polish translations — thanks to @Szustan — and other translations.

---
## 5.1.4.84 - 05 December 2026
- **Export to ChessBase.** A Scid database can now be written as a ChessBase `.2cbh` database: the games in the current filter, or the current game alone. The folder conversion also works in this direction, converting a folder of Scid databases to ChessBase and keeping or flattening the subfolder structure. The export window shows an "Exporting to" line, names the ChessBase that opens the result, and closing the import/export log window stops the work. Games the ChessBase reader would refuse are skipped and reported. — thanks to @TBergh98 ([#602](https://github.com/whelanh/scidCommunity/pull/602); the format code is described in [docs/third-party-notices.md](docs/third-party-notices.md)).
- **ChessBase import fixes.** Figurines in comments are imported as piece letters, ChessBase analyses are imported as games with their title as the Event, and a quotation with a long black first name keeps the annotations that follow it. The import report now says what was left out and why. — thanks to @TBergh98 ([#612](https://github.com/whelanh/scidCommunity/pull/612); fixes #609).
- **More annotation symbols in the Comment Editor.** The symbol buttons are grouped in three rows of kind (9, 9 and 7 buttons) in the order annotators reach for them, and take less width. New buttons mark the only move, an equal but active position, the initiative and the attack (one for each side), "better is", "various moves" and a worse move; the buttons for +-- and --+ are gone. The worse-move mark shows as "<" in the game notation, and the Italian tooltips were corrected. — thanks to @TBergh98 ([#611](https://github.com/whelanh/scidCommunity/pull/611)).
- **Keyboard route to the comment.** **Ctrl+E** goes to the comment of the current move with the old text selected, so typing replaces it, and **Esc** returns to the game window even if it was already showing. Double-clicking a move in the PGN window goes to its comment, and a refresh no longer loses the selection. — thanks to @TBergh98 ([#610](https://github.com/whelanh/scidCommunity/pull/610)).
- **Variation window and game viewer.** The variation window opens once and closes when a line is chosen, and rolling the mouse wheel back closes it or cancels one that is still queued. The game viewer opens at the position chosen in the game list. — thanks to @TBergh98 ([#605](https://github.com/whelanh/scidCommunity/pull/605)).
- **Very long words in exported text.** A word of any length, such as a long link in a comment, no longer breaks the text export. — thanks to @whelanh ([#608](https://github.com/whelanh/scidCommunity/pull/608)).
- Behind the scenes: the automated tests now run from a checked manifest in every build job, the macOS build is more robust, and a scheduled macOS build catches up on missed releases. — thanks to @Triquetra ([#603](https://github.com/whelanh/scidCommunity/pull/603)).
- Updated translations.

---
## 5.1.4.83 - 04 December 2026
- **One list over several databases.** **Windows > Merged game list** (Ctrl+Shift+L) shows the games of the databases your last search used as a single list that you can order together, across databases, by clicking a heading. Every action on a row (load, copy as PGN, export, delete, undelete) happens in the database the row came from, not the current one, and a search that runs on several databases now shows its result here instead of opening a game list for each. Turn off **Windows > One list by default** to get the old behaviour back. — thanks to @Triquetra ([#598](https://github.com/whelanh/scidCommunity/pull/598); see the *One list over several databases* help page).
- **Sets: keep the result of a search over several databases.** A search on several databases used to be replaced by the next one. Its result is now kept as a *set*, listed in a new **Sets** tab of the **Databases…** dialog with its game count; **Search this set** refines inside it and **Close set** gives it up. Sets last for the session and are never saved. — thanks to @Triquetra ([#599](https://github.com/whelanh/scidCommunity/pull/599); see the *Sets* help page).
- **The Database Switcher shows every database, open or not.** Each database is a card with its icon, its own name and a faint **SI4**, **SI5** or **PGN** mark; the databases in your bases folder that are not open yet say *Not open*, and one click opens one. The current database takes the theme's selection colour, and the cards follow a theme change. — thanks to @Triquetra ([#597](https://github.com/whelanh/scidCommunity/pull/597)).
- **Dark themes no longer show white panes.** Text and list panes, such as the stored evaluation in the Engine Window, followed Tk's white default instead of the theme. They now follow the theme, including themes generated from your desktop's palette. — thanks to @Triquetra ([#591](https://github.com/whelanh/scidCommunity/pull/591)).
- **Help > About names the configuration directory.** The About window now says which configuration directory scidCommunity is running from, and you can select and copy it; a long path wraps instead of stretching the window. — thanks to @Triquetra ([#593](https://github.com/whelanh/scidCommunity/pull/593)).
- **A first layout is remembered.** If you had never used **Options > Save layout**, scidCommunity reopened with whatever the last session closed with. It now keeps the arrangement of your first normal exit as layout 1 and says so once, at the next start. A layout you saved yourself is never touched. — thanks to @Triquetra ([#594](https://github.com/whelanh/scidCommunity/pull/594)).
- **Stepping through a game with the arrow keys is faster.** The comment editor's symbol buttons and a docked window's tab were redrawn on every move even though nothing had changed, costing about 200 ms per move. — thanks to @Triquetra ([#590](https://github.com/whelanh/scidCommunity/pull/590)).
- **Game review no longer waits forever for Lichess.** A review that asks Lichess for stored evaluations gives up on a position after 15 seconds and searches it with your engine, and does so for the rest of the review, instead of sitting on its first position. A reply that cannot be read is treated as no reply. — thanks to @Triquetra ([#595](https://github.com/whelanh/scidCommunity/pull/595)).
- **Ctrl+1 to Ctrl+9 switch databases on any keyboard layout.** The shortcuts follow the physical number-row key, so they work on AZERTY keyboards where the unshifted "1" key gives `&`. — thanks to @IttacusFc for the report and @whelanh ([#589](https://github.com/whelanh/scidCommunity/pull/589); fixes #588).
- **Help pages.** The *Pgnscid* contents entry no longer has a link inside a link, and the dead *Xfcc support* entry is gone from the help index — thanks to @IttacusFc for the reports (fixes #586 and #587).
- Behind the scenes: the list of automated test programs now lives in one file, and a check fails when a test program is added without being wired in. — thanks to @Triquetra ([#596](https://github.com/whelanh/scidCommunity/pull/596)).

---
## 5.1.4.82 - 03 December 2026
- **Search databases from a list, with saved presets.** The search windows now have a **Databases…** button in place of the open-databases dropdown. It lists every Scid 4, Scid 5 and PGN database in your bases folder, with its description and game count, together with the databases you already have open and the Clipbase. Tick any number of them: a database that is not open is opened when you press Search, and each is searched against its own filter. A selection can be saved as a named preset, and the last selection is remembered between searches and restarts. You are no longer limited to eight open databases, and the Database Switcher and the selector show how much memory each open database uses. — thanks to @Triquetra ([#584](https://github.com/whelanh/scidCommunity/pull/584)).
- **Game review is more forgiving and more consistent.** A symbol a move has no room for is now a warning, no longer "Review failed", and the review keeps the diagram symbol (D) rather than the assessment on a full move. Editing the annotation field in the Comment Editor changes only the symbols you changed. A cancelled review now hands the Engine Window back properly. — thanks to @Triquetra ([#585](https://github.com/whelanh/scidCommunity/pull/585)).
- **Diagrams in plain PGN.** The PGN export dialog and the PGN window have a new **Diagram** option that draws a board, inside a comment so the file still re-imports, for each D symbol. HTML export is unchanged, and Export to RTF is not affected. — thanks to @Triquetra ([#585](https://github.com/whelanh/scidCommunity/pull/585); see [docs/pgn-diagrams.md](docs/pgn-diagrams.md)).
- **Review depth and time now live in the engine preset.** **Tools > Configure Engines** has new **Depth** and **Time (ms)** fields, and a review uses the preset's Threads, Hash, Lines, Depth and Time instead of keeping a second copy in the review dialog, which now shows them read-only. A review may use up to 2 GB of hash. — thanks to @Triquetra ([#585](https://github.com/whelanh/scidCommunity/pull/585); see [docs/engine-presets.md](docs/engine-presets.md)).

## 5.1.4.81 - 02 December 2026
- The CQL, Material and Comments searches can now search all open databases too, with a database selector, progress and Stop. Each database's result goes into its own filter, and Comments results show which database each hit came from and jump to it. — thanks to @Triquetra ([#580](https://github.com/whelanh/scidCommunity/pull/580)).
- **PGN export** with the column style now follows the PGN standard: single spaces between moves and no leading space on lines. — thanks to @whelanh ([#581](https://github.com/whelanh/scidCommunity/pull/581)).
- In **Player Information**, the *Edit Ratings* button is now *Edit Info* and opens the Name Editor on the Player tab. — thanks to @whelanh ([#578](https://github.com/whelanh/scidCommunity/pull/578)).
- Improved French translations — thanks to @IttacusFc ([#576](https://github.com/whelanh/scidCommunity/pull/576)).

## 5.1.4.80 - 30 November 2026
- *Choose database icon* in the **Database Switcher** window can now be used to assign icons to PGN files. If the user invokes *Options/Save Options*, those icon choices will persist. - thanks to a user request and @whelanh ([#575](https://github.com/whelanh/scidCommunity/pull/575))
- **Search** can now search across all open databases from the Header, Board and Moves search windows, with progress and cancellation. **Search > Reset Search** clears search filters across all open databases. — thanks to @eborgbjerg ([#571](https://github.com/whelanh/scidCommunity/pull/571)).
- The ICCF and LSS **Evaluate** buttons evaluate eligible **Your Turn** games with an available engine, submit the best move and report completed, skipped and failed games. Evaluation can be cancelled and stops if the game window closes. — thanks to @whelanh ([#572](https://github.com/whelanh/scidCommunity/pull/572)).
- The Woodpecker **New Set** dialog keeps Create and Cancel at the bottom while its options scroll, with mouse-wheel support and a scrollbar that is disabled when everything fits. — thanks to @whelanh ([#569](https://github.com/whelanh/scidCommunity/pull/569)).
- **Database > Import Games from PGN/ChessBase Files...** now accepts `.2cbh` and classic `.cbh` ChessBase databases as well as PGN, preserving variations and supported annotations. The import window lists PGN and ChessBase files together, reads each game separately, and reports skipped or shortened games. **Database > Convert a Folder to Scid Databases...** converts matching PGN and ChessBase files in a folder and its subfolders, keeping the subfolder structure or combining everything into one folder; existing databases are left untouched. The format support is based on [oschess-cb-bridge](docs/third-party-notices.md). — thanks to @TBergh98 ([#570](https://github.com/whelanh/scidCommunity/pull/570)).

## 5.1.4.79 - 28 November 2026
- Woodpecker gains an **Inner Circle** for repeatedly training selected exercises, with a danger zone to reset or restore set statistics, a daily-load estimate in the new-set dialog, and faster grading across several engines. Moves can also be made while an opponent reply is animating, and sessions no longer raise an error when left mid-exercise. — thanks to @TBergh98 ([#560](https://github.com/whelanh/scidCommunity/pull/560); see [Discussion #552](https://github.com/whelanh/scidCommunity/discussions/552)).
- The **What's the threat?** help page now displays completely instead of stopping at its toolbar button. — thanks to @whelanh ([#564](https://github.com/whelanh/scidCommunity/pull/564)).
- Links in comment-editor tips now end correctly in 16 translations. — thanks to @whelanh ([#562](https://github.com/whelanh/scidCommunity/pull/562)).
- Improved French translations — thanks to @IttacusFc ([#561](https://github.com/whelanh/scidCommunity/pull/561)).

## 5.1.4.78 - 27 November 2026
- Searches through the headless API can find games by position, given as a FEN, with exact, pawns, files or material matching and color reversal ([documentation](docs/HEADLESS_API_SPEC.md)).
- Board searches with **Look in vars** now find a position reached by the last move of a variation.

## 5.1.4.77 - 26 November 2026
- Keyboard moves and shortcuts keep working during a Woodpecker session, on every exercise and after the layout changes. — thanks to @whelanh ([#557](https://github.com/whelanh/scidCommunity/pull/557))

## 5.1.4.76 - 25 November 2026
- **Open Puzzle Database** on the Woodpecker sets page opens the set's database in Scid, and the next session uses the changes you make to the puzzles. — thanks to @whelanh ([#554](https://github.com/whelanh/scidCommunity/pull/554))
- Woodpecker's Session options gain **Pause after each exercise**, which steps through the solution and waits for Continue, and **Don't pause when idle**, which keeps the clock running while you think. — thanks to @whelanh ([#555](https://github.com/whelanh/scidCommunity/pull/555), [#556](https://github.com/whelanh/scidCommunity/pull/556))
- The training board no longer shows the player names of a game you have open. — thanks to @whelanh ([#553](https://github.com/whelanh/scidCommunity/pull/553))
- Four more color themes are included: light-blue, light-sand, paper and green-tones.
- Translation updates.

## 5.1.4.75 - 24 November 2026
- Portuguese, French, and Polish translations thanks to daSilva65, IttacusFc, and Szustan.
- Preferences for spaces in PGN now honored when compacting PGN files - thanks to @whelanh ([#546](https://github.com/whelanh/scidCommunity/pull/546))
- More color choices for Comment text; choices match choices available for arrows and square highlights - thanks to @whelanh ([#547](https://github.com/whelanh/scidCommunity/pull/547))
- New instructions for users who wish to improve their local language translations now [available](https://github.com/whelanh/scidCommunity/blob/github/tcl/lang/LANGTOOL.md). Also see the related [Discussion](https://github.com/whelanh/scidCommunity/discussions/533). 

## 5.1.4.74 - 22 November 2026
 - Danish language option added -- thanks to @eborgbjerg ([#538](https://github.com/whelanh/scidCommunity/pull/538))
 - Explicit assignment of engines to Engine Windows 1 and 2 in the Engine Configure window; F2 and F3 hotkeys can be customized -- thanks to related code from Scid vs. PC and @whelanh ([#536](https://github.com/whelanh/scidCommunity/pull/536))

## 5.1.4.73 - 21 November 2026

- The "Woodpecker" chess training method is now available under the **Play** menu. See [Discussions](https://github.com/whelanh/scidCommunity/discussions/528) for details on this new feature. - thanks to @TBergh98 ([#529](https://github.com/whelanh/scidCommunity/pull/529)).

## 5.1.4.72 - 19 November 2026

- Opening a large database is faster. A 4.4-million-game database a full game-list sort drops from about 4 seconds of processor time to about 1.4, and a date-only sort is about five times faster. Sorting a list after a game is edited or added still produces exactly the same order as building it from scratch. A large spelling file is now parsed once and cached. A FIDE rating list of 250 MB, which is re-read at every start and takes over a second to parse, is written next to the file as `<name>.ssp.sspc`; later starts load it in about a third of the time. The cache is rebuilt whenever the spelling file changes, is ignored if its folder is read-only and can be deleted at any time. Small spelling files that contain no ratings are not cached, because parsing them is already quick. - thanks to @whelanh ([#526](https://github.com/whelanh/scidCommunity/pull/526)).
- **Search > CQL...** gains the tabbed query builder from [Scid vs. PC](https://sourceforge.net/projects/scidvspc/): over a hundred ready-made blocks on six tabs — Mates & tactics, Pawns, Pawn structures, Pieces, Endings & material and Game. Tick a block and the query is written into the box for you. A query you typed yourself is replaced when a block is ticked, and Control-Z brings it back.The blocks are ported from *Scid vs. PC*. The window's help page explains the blocks and the rest of the options. — thanks to @whelanh ([#522](https://github.com/whelanh/scidCommunity/pull/522)).
- The Lichess Puzzles Difficulty menu offers the five levels Lichess has (Easiest, Easier, Normal, Harder, Hardest), and each one now fetches puzzles of its own strength: "Easiest, then normal" and "Normal, then hardest" used to fetch Normal puzzles, and a saved choice of either becomes Easier or Harder. New puzzles are always of the colour you picked, and the window identifies itself to Lichess as the Lichess API asks.

## 5.1.4.71 - 18 November 2026

- **Hide Next Move** invoked in the Game Information window now not only hides the next move in that window, it won't show the next move in the **Variations Window** pop up window (visibility of that window is a preference in *Options/Preferences/Moves*). Before the **Variations Window** did show it which defeated the training purpose of *Hide Next Move*. - thanks to @whelanh ([#521](https://github.com/whelanh/scidCommunity/pull/521)).

## 5.1.4.70 — 18 November 2026

- **Tools > Board Screenshot** now draws what the board shows. The arrows, circles, disks, coloured squares and letters saved in the position's comment are included while Show Colored Squares and Arrows is on, and the annotation symbol, evaluation symbol and end-of-game result badges are included when those are checked in Preferences > Moves, as the last-move arrow already was. It still draws everything from the board's own pieces and squares, so no extra image package is needed. — thanks to @whelanh ([#518](https://github.com/whelanh/scidCommunity/pull/518)).
- A CQL search no longer stops at a game whose variation holds only a comment. — thanks to @whelanh ([#515](https://github.com/whelanh/scidCommunity/pull/515)).

## 5.1.4.69 — 17 November 2026

- **Tools > Board Screenshot** saves the position on the board as a PNG file with coordinates and, when Show Arrow is enabled in Preferences > Moves, the last-move arrow. It names the file position-1.png, position-2.png and so on. It draws from the board's own pieces and squares, so it needs no extra image package and works on Windows, macOS and Linux. — thanks to @whelanh ([#512](https://github.com/whelanh/scidCommunity/pull/512)).
- CQL searches are several times faster on large databases, and a game whose record cannot be read is counted and skipped instead of ending the search. — thanks to @whelanh ([#513](https://github.com/whelanh/scidCommunity/pull/513)) and @Triquetra ([#508](https://github.com/whelanh/scidCommunity/pull/508)).
- Search > CQL... finds games by a query language: type a query such as `cql() [N]f3` — a white knight on f3 — and the game list is filtered to the games that contain it, with filters for check and mate, the side to move, moves and promotions, comments and headers, and piece counts, all explained on the help page beside the window. The query engine comes from [Scid vs. PC](https://sourceforge.net/projects/scidvspc/) and keeps its GPL-2.0 licence. — thanks to @Triquetra ([#502](https://github.com/whelanh/scidCommunity/pull/502)).
- **Game Review** uses Lichess's stored evaluation where it is at least as deep as the search you asked for, so a review finishes sooner without getting weaker, and the Cloud pre-pass switch has moved from Review Settings into each engine configuration. — thanks to @Triquetra ([#498](https://github.com/whelanh/scidCommunity/pull/498), [#506](https://github.com/whelanh/scidCommunity/pull/506)).
- **Game Review** now also says **Forced**, **Book**, **Brilliant**, **Great** and **Missed chance**, where before every move was one of six verdicts. — thanks to @Triquetra ([#505](https://github.com/whelanh/scidCommunity/pull/505)).
- Computer tournaments write a standard `TimeControl`, count threefold repetition from the whole position and forfeit a move that takes far longer than its time. — thanks to @Triquetra ([#499](https://github.com/whelanh/scidCommunity/pull/499)).
- The **PGN Window**'s Display menu gains **Center Current Move**, a draw or resign dialog no longer opens over a half-drawn board, the **Engine Window** comes to the front on Wayland when auto-raise is enabled, and **Book Tuning**'s Remove Move takes a move out of the list. — thanks to @Triquetra ([#499](https://github.com/whelanh/scidCommunity/pull/499)).
- **Options > Chessboard > My Player Names** no longer hides its buttons when the display is scaled up. — thanks to @Triquetra ([#507](https://github.com/whelanh/scidCommunity/pull/507)).

## 5.1.4.68 — 16 November 2026

- Search > Moves finds games by a sequence of moves: type the moves in order, paste a line of notation, put ? where you do not care which move was played, and filter on the side to move or on a last move that mates. — thanks to @Triquetra ([#497](https://github.com/whelanh/scidCommunity/pull/497)).
- The review report gives a performance rating fitted on what the moves cost, instead of a rating estimated from accuracy and average centipawn loss. — thanks to @Triquetra ([#496](https://github.com/whelanh/scidCommunity/pull/496)).
- The unused batch Game Comment dialog has been removed; Game Review covers one game and the **Game List**'s batch annotation covers a selection. — thanks to @Triquetra ([#495](https://github.com/whelanh/scidCommunity/pull/495)).

## 5.1.4.67 — 15 November 2026

- The **Header Search**'s saved searches are called Presets everywhere, and the Save button that never worked has gone from the other search windows ([documentation](docs/header_search_layouts.md)). — thanks to @Triquetra ([#492](https://github.com/whelanh/scidCommunity/pull/492)).
- The Name Editor's Replace field accepts `*` as a wildcard, so one operation renames every matching name. — thanks to @whelanh ([#485](https://github.com/whelanh/scidCommunity/pull/485)).
- The **Tree Window**'s move statistics run in parallel, show a progress bar and can be cancelled, and a new Tree option reopens the last mask you used. — thanks to @whelanh ([#483](https://github.com/whelanh/scidCommunity/pull/483), [#484](https://github.com/whelanh/scidCommunity/pull/484), [#487](https://github.com/whelanh/scidCommunity/pull/487)).
- Analyze Positions reports on the **Engine Window**'s own search, so the report says what you watched on screen rather than what a second hidden engine found. — thanks to @whelanh ([#493](https://github.com/whelanh/scidCommunity/pull/493)).
- The Twin Checker's equal-length choice is back to its earlier behaviour, so the dialog reports the deletions it makes again. — thanks to @whelanh ([#481](https://github.com/whelanh/scidCommunity/pull/481)).

## 5.1.4.66 — 14 November 2026

- Re-importing a Chess.com or Lichess game whose moves or result have changed updates the copy already in the database instead of adding a second one. — thanks to @whelanh ([#478](https://github.com/whelanh/scidCommunity/pull/478)).
- The Twin Checker keeps the fuller game of a duplicated pair, and the newer one when both are the same length. — thanks to @whelanh ([#478](https://github.com/whelanh/scidCommunity/pull/478)).
- The **Engine Window** shows the live analysis at the top with earlier iterations below it, newest first, and a preference can hide that history. — thanks to @whelanh ([#477](https://github.com/whelanh/scidCommunity/pull/477)).
- A Play versus Engine game started after an engine crash now gets its engine on the first Play, and a second game in the same session opens its own window. — thanks to @Triquetra ([#476](https://github.com/whelanh/scidCommunity/pull/476)).
- Update checks work when the bundled download tool sits in a path containing spaces, so downloading an update no longer stalls. — thanks to @Hekkta ([#474](https://github.com/whelanh/scidCommunity/pull/474)).

## 5.1.4.65 — 13 November 2026

- ChessBase CTG opening books can be converted to OpenBook Rich from the Tools menu, with progress and a Cancel, and the converted book appears in the book selectors. — thanks to @whelanh ([#473](https://github.com/whelanh/scidCommunity/pull/473)).
- The engine options dialog is sized correctly on Hyprland, the engine list dialog has simpler buttons, and selecting text no longer tints the book panel.

## 5.1.4.64 — 12 November 2026

- The **Book Window** opens OpenBook Rich books, showing how often each move was played, its score, a win/draw/loss bar and ChessBase's move colors, with the columns sortable. — thanks to @whelanh ([#467](https://github.com/whelanh/scidCommunity/pull/467)).
- **Export as PGN** offers a line-ending choice, and a new **Preferences** page sets the order of the exported tags. — thanks to @whelanh ([#471](https://github.com/whelanh/scidCommunity/pull/471)).
- Review game and Calvar have left the Play > Training menu. — thanks to @Triquetra ([#466](https://github.com/whelanh/scidCommunity/pull/466)).
- The **Engine Window** keeps these multi-move blocks in order and at full length, and an EPD report keeps the deepest result even when a shallower line arrives later. — thanks to @whelanh ([#468](https://github.com/whelanh/scidCommunity/pull/468), [#469](https://github.com/whelanh/scidCommunity/pull/469)).

## 5.1.4.63 — 12 November 2026

- **Game Review** inside a variation now reviews the line the cursor is on — the main-line prefix and then that variation — instead of quietly reviewing the main line. — thanks to @Triquetra ([#459](https://github.com/whelanh/scidCommunity/pull/459)).
- Analyze Positions opens an **Engine Window** again so the search can be watched, and the report compares and writes plain moves, so a move the engine found is no longer reported as not found. — thanks to @whelanh ([#462](https://github.com/whelanh/scidCommunity/pull/462), [#464](https://github.com/whelanh/scidCommunity/pull/464)).
- When the engine shows several candidate moves, the output is again displayed as one block per depth, with the best line of each block picked out in color. — thanks to @whelanh ([#463](https://github.com/whelanh/scidCommunity/pull/463)).

## 5.1.4.62 — 11 November 2026

- Games can be published to a Lichess study — from the **Game List** or the current game — one chapter per game, with a choice of study and chapter options and a report of what was published. — thanks to @whelanh ([#456](https://github.com/whelanh/scidCommunity/pull/456)).
- **What's the Threat?** in the **Engine Window** works out what the opponent is threatening and writes the answer into the move comment, one sentence behind the reader's own ([documentation](docs/review-ui.md)). — thanks to @Triquetra ([#447](https://github.com/whelanh/scidCommunity/pull/447)).
- Brilliant and Great labels are confirmed by a second engine before they are written, so a sacrifice is not called brilliant on the strength of one search. — thanks to @Triquetra ([#448](https://github.com/whelanh/scidCommunity/pull/448)).
- Opening errors and tactical exercises are now options in Review Settings, with the length of the opening window, and all three settings are saved. — thanks to @whelanh ([#451](https://github.com/whelanh/scidCommunity/pull/451)).
- The **Analysis Window** has been retired: its menu entries are gone, and the engine chooser opens an **Engine Window** instead. — thanks to @whelanh ([#452](https://github.com/whelanh/scidCommunity/pull/452), [#453](https://github.com/whelanh/scidCommunity/pull/453)).

## 5.1.4.61 — 9 November 2026

- A further fix makes the Windows updater work for the users who still could not update.

## 5.1.4.60 — 9 November 2026

- Comments keep their color formatting when you edit the notation directly and save the game.

## 5.1.4.59 — 8 November 2026

- The Windows updater works again.

## 5.1.4.58 — 8 November 2026

- **Preferences** has a sound theme selector, with the Lichess sounds, a wooden set and a steel-drum set, and the choice is kept between sessions. — thanks to @whelanh ([#443](https://github.com/whelanh/scidCommunity/pull/443)).
- Choosing a theme can turn on move sounds only, and each sound now plays for its full length instead of being cut off by the next one. — thanks to @whelanh ([#443](https://github.com/whelanh/scidCommunity/pull/443)).

## 5.1.4.57 — 7 November 2026

- Repetition alerts are a banner that fades after a few seconds instead of a dialog that stops you, and **Preferences** offers Off, Banner or Pop-up dialog. — thanks to @whelanh ([#440](https://github.com/whelanh/scidCommunity/pull/440)).
- With Color Display switched off, the **PGN Window** still highlights and navigates moves, and comment line breaks are kept in the colored output. — thanks to @whelanh ([#439](https://github.com/whelanh/scidCommunity/pull/439)).
- Windows update downloads show their progress and file size, and no longer hang. — thanks to @whelanh ([#439](https://github.com/whelanh/scidCommunity/pull/439)).

## 5.1.4.56 — 6 November 2026

- The **Engine Window** has a **Play from here** button that plays the current position out against the engine already open in that window, with its own time and depth limits. — thanks to @whelanh ([#435](https://github.com/whelanh/scidCommunity/pull/435)).
- Tree training picks its replies from the move statistics alone, so it no longer needs an Analysis window open beside the tree. — thanks to @whelanh ([#435](https://github.com/whelanh/scidCommunity/pull/435)).
- Engine variations now name the engine that produced them, and a whole-game review records the engine in the Annotator tag. — thanks to @whelanh ([#434](https://github.com/whelanh/scidCommunity/pull/434)).

## 5.1.4.55 — 5 November 2026

- Comments are colored by what wrote them: green for the review's verdicts, blue for the coach's text, and your own comment color for anything you type. — thanks to @whelanh ([#432](https://github.com/whelanh/scidCommunity/pull/432)).
- The program checks once a day for a newer version, Help > Check for Updates asks on demand, and on Windows the update can be downloaded and installed from the dialog. — thanks to @whelanh ([#431](https://github.com/whelanh/scidCommunity/pull/431)).
- Games imported from Chess.com and Lichess can have their comments and variations stripped as they arrive; the option is off by default. — thanks to @whelanh ([#430](https://github.com/whelanh/scidCommunity/pull/430)).
- A review's progress appears in a docked pane with a read-only board, so you can follow a long review without it moving the board you are working on. — thanks to @hermes-david ([#424](https://github.com/whelanh/scidCommunity/pull/424)).
- The move comments written for a review name moves as a scoresheet does and give the fifty-move clock in moves. — thanks to @Triquetra ([#425](https://github.com/whelanh/scidCommunity/pull/425)).

## 5.1.4.54 — 4 November 2026

- Stray background errors no longer appear when a one-off engine request, such as a game summary or a threat check, closes its engine as the answer arrives. — thanks to @Triquetra ([#423](https://github.com/whelanh/scidCommunity/pull/423)).
- Game summaries and the coach's comments are translated into the supported languages. — thanks to @whelanh ([#421](https://github.com/whelanh/scidCommunity/pull/421)).

## 5.1.4.53 — 3 November 2026

- Game Review can add a written summary and a sentence of coaching beside the moves worth explaining, using the model chosen for Game Comment; the labels and evaluations are written first and never wait for the model ([documentation](docs/review-ui.md)). — thanks to @Triquetra ([#414](https://github.com/whelanh/scidCommunity/pull/414), [#417](https://github.com/whelanh/scidCommunity/pull/417)).
- The **Engine Window**'s review buttons are now icons in the toolbar's own style, with variants for the dark theme. — thanks to @whelanh ([#416](https://github.com/whelanh/scidCommunity/pull/416)).
- The endgame now begins at 26 points of material on the whole board, pawns included, so pawn-heavy positions are no longer called endings. — thanks to @Triquetra ([#413](https://github.com/whelanh/scidCommunity/pull/413)).
- Ctrl+1 to Ctrl+9 work on French keyboards. — thanks to @whelanh ([#419](https://github.com/whelanh/scidCommunity/pull/419)).

## 5.1.4.52 — 1 November 2026

- **Move Comment** explains the move you have selected — the one shown on the board — instead of the move after it, and it works on the last move of a game too. — thanks to @whelanh ([#411](https://github.com/whelanh/scidCommunity/pull/411)).
- The snap package accepts accented and other diacritical characters typed from a local keyboard.

## 5.1.4.51 — 31 October 2026

- A fresh installation no longer fails to start: the default window layout now loads correctly. — thanks to @whelanh ([#408](https://github.com/whelanh/scidCommunity/pull/408)).
- The Annotate dialog runs the same review pass as Game Review, on the engine of the pane it was opened from, and can annotate one game or a range as a batch ([documentation](docs/annotate-review-mode.md)). — thanks to @Triquetra ([#406](https://github.com/whelanh/scidCommunity/pull/406)).
- A game review ends with a report giving accuracy, average centipawn loss, a rating estimate, a tally of labels, the key moments and the split into opening, middlegame and endgame ([documentation](docs/review-ui.md)). — thanks to @Triquetra ([#405](https://github.com/whelanh/scidCommunity/pull/405)).

## 5.1.4.50 — 31 October 2026

- The **Engine Window** now carries **Game Review** and **Move Comment** buttons over one engine pass: Game Review searches the whole main line, showing its progress with a Cancel beside it, and Move Comment explains the single move played from the current position ([documentation](docs/review-ui.md)). — thanks to @Triquetra ([#383](https://github.com/whelanh/scidCommunity/pull/383), [#384](https://github.com/whelanh/scidCommunity/pull/384), [#388](https://github.com/whelanh/scidCommunity/pull/388), [#393](https://github.com/whelanh/scidCommunity/pull/393)) and @whelanh ([#385](https://github.com/whelanh/scidCommunity/pull/385), [#386](https://github.com/whelanh/scidCommunity/pull/386)).
- A review writes its verdict into the game with the mark the label implies (??, ?, ?!, !, !!) and an assessment symbol for the position, puts a diagram at mistakes and blunders, and adds the engine's better move as a variation where one existed. — thanks to @whelanh ([#396](https://github.com/whelanh/scidCommunity/pull/396), [#398](https://github.com/whelanh/scidCommunity/pull/398), [#399](https://github.com/whelanh/scidCommunity/pull/399), [#400](https://github.com/whelanh/scidCommunity/pull/400)).
- Opening moves are labelled Book rather than judged, and a finished review refreshes the game text so the new comments appear at once. — thanks to @whelanh ([#394](https://github.com/whelanh/scidCommunity/pull/394), [#395](https://github.com/whelanh/scidCommunity/pull/395)).
- Review Settings sets how many lines, how deep and how many variations a review writes, and engine presets can be duplicated and carry their own depth and time limits ([documentation](docs/engine-presets.md)). — thanks to @Triquetra ([#382](https://github.com/whelanh/scidCommunity/pull/382), [#387](https://github.com/whelanh/scidCommunity/pull/387)) and @hermes-david ([#390](https://github.com/whelanh/scidCommunity/pull/390)).
- Finish Game is available in the **Engine Window**, with no annotation options, and every review pass respects a time cap on top of the preset's own limits. — thanks to @whelanh ([#401](https://github.com/whelanh/scidCommunity/pull/401)) and @Triquetra ([#403](https://github.com/whelanh/scidCommunity/pull/403)).

## 5.1.4.49 — 27 October 2026

- Game Comment can use a model on your own machine: its settings offer a local server and any OpenAI-compatible endpoint beside Gemini and DeepSeek, and nothing leaves the machine until a model is chosen. — thanks to @Triquetra ([#369](https://github.com/whelanh/scidCommunity/pull/369)).
- Engine evaluations are turned into plain labels — best, excellent, good, inaccuracy, mistake, blunder — shown in the interface language. — thanks to @Triquetra ([#375](https://github.com/whelanh/scidCommunity/pull/375)).
- A database left locked when the program crashed opens normally again, instead of asking you to delete a leftover file by hand. — thanks to @Triquetra ([#372](https://github.com/whelanh/scidCommunity/pull/372)).
- Right-clicking a move in the notation pane offers Copy Position and Copy FEN, putting the current diagram or its standard notation on the clipboard. — thanks to @Triquetra ([#368](https://github.com/whelanh/scidCommunity/pull/368)).
- The Lichess Fresca piece set can now be chosen for the board.
- The **Game List** scrolls three rows per wheel notch, at a speed you can set from 1 to 10 in the preferences. — thanks to @Triquetra ([#367](https://github.com/whelanh/scidCommunity/pull/367)).

## 5.1.4.48 — 25 October 2026

- Translation updates only.

## 5.1.4.47 — 24 October 2026

- Custom board colors can be saved as named schemes and applied again later, and the built-in schemes now apply to the board straight away. — thanks to @whelanh ([#365](https://github.com/whelanh/scidCommunity/pull/365)).
- Tree training tells the end of a line apart from a move the database does not contain, and can show the recorded result of the game. — thanks to @whelanh ([#366](https://github.com/whelanh/scidCommunity/pull/366)).

## 5.1.4.46 — 23 October 2026

- The press-and-hold lift from the previous release has been removed; the Ctrl+Alt+0 null-move shortcut is unaffected.
- Re-importing a game that is already in the database but marked deleted restores that copy instead of adding a duplicate. — thanks to @whelanh ([#362](https://github.com/whelanh/scidCommunity/pull/362)).
- The Search Comments result list has a Copy button that copies the game number, players and move as tab-separated text for a spreadsheet. — thanks to @whelanh ([#359](https://github.com/whelanh/scidCommunity/pull/359)).

## 5.1.4.45 — 22 October 2026

- Search > Search Comments finds a word in the comments of the games in the current filter, including comments inside variations, and lists each hit with its game number, players, move and a snippet; double-clicking a hit loads the game and jumps to the position. — thanks to @whelanh ([#356](https://github.com/whelanh/scidCommunity/pull/356)).
- Comment searches run faster because games with no comments are skipped. — thanks to @whelanh ([#357](https://github.com/whelanh/scidCommunity/pull/357)).

## 5.1.4.44 — 21 October 2026

- Press-and-hold on a piece lifts it, and the lifted piece is mirrored on the **Presentation Board** so an audience can follow a piece being moved. — thanks to @whelanh ([#353](https://github.com/whelanh/scidCommunity/pull/353)).
- Ctrl+Alt+0, or Edit > Null Move, inserts a null move as it does in ChessBase. — thanks to @whelanh ([#352](https://github.com/whelanh/scidCommunity/pull/352)).
- Tree training now answers with a move in every problem, instead of only in problems where the side to move matched the one it started with. — thanks to @whelanh ([#351](https://github.com/whelanh/scidCommunity/pull/351)).

## 5.1.4.43 — 21 October 2026

- A new **Presentation Board** window shows only the board, for a projector or a second screen, and follows the main board, including its orientation and last-move highlight. — thanks to @whelanh ([#349](https://github.com/whelanh/scidCommunity/pull/349)).
- Ctrl+Shift+W opens and closes the **Presentation Board**, and Ctrl+Shift+F freezes it on the position you want the audience to keep looking at ([documentation](docs/presentation-board.md)). — thanks to @whelanh ([#349](https://github.com/whelanh/scidCommunity/pull/349)).

## 5.1.4.42 — 21 October 2026

- **Rapid Annotate** in the Tools menu, also on Ctrl+Shift+A, writes the evaluations and annotations collected from the engine's score graph into the current game. — thanks to @whelanh ([#346](https://github.com/whelanh/scidCommunity/pull/346)).
- An **Engine Window** whose remembered engine is no longer configured now opens with a configured engine instead of an empty window. — thanks to @whelanh ([#345](https://github.com/whelanh/scidCommunity/pull/345)).

## 5.1.4.41 — 20 October 2026

- Uploading a game to Lichess works for longer games again, and the variations are kept whenever the game fits Lichess's limit. — thanks to @whelanh ([#343](https://github.com/whelanh/scidCommunity/pull/343)).
- Comments and annotations are dropped from the copy sent to Lichess, which was making some uploads fail; the game in your database keeps them. — thanks to @whelanh ([#343](https://github.com/whelanh/scidCommunity/pull/343)).

## 5.1.4.40 — 18 October 2026

- Shift+clicking an empty square hides the arrows and square marks on the board without changing the game's comments; shift+clicking again brings them back. — thanks to @whelanh ([#341](https://github.com/whelanh/scidCommunity/pull/341)).
- The Lichess Opening Explorer results window can be made much narrower, remembers its size between lookups, scrolls its tables sideways and can be minimised. — thanks to @whelanh ([#340](https://github.com/whelanh/scidCommunity/pull/340)).

## 5.1.4.39 — 17 October 2026

- Arrow keys now navigate the game while the **Analysis Window** has focus. — thanks to @whelanh ([#338](https://github.com/whelanh/scidCommunity/pull/338)).
- Table Base lookups work on Windows when the program is installed in a folder whose path contains spaces. — thanks to @whelanh ([#337](https://github.com/whelanh/scidCommunity/pull/337)).

## 5.1.4.38 — 17 October 2026

- Picking a screen color no longer hides scidCommunity, so the eyedropper can sample colors from your own board. — thanks to @whelanh ([#336](https://github.com/whelanh/scidCommunity/pull/336)).
- Ctrl+Q quits the program again, after a review of every keyboard shortcut. — thanks to @whelanh ([#335](https://github.com/whelanh/scidCommunity/pull/335)).

## 5.1.4.37 — 16 October 2026

- The marker palette color and type are remembered across restarts instead of resetting to green squares. — thanks to @whelanh ([#334](https://github.com/whelanh/scidCommunity/pull/334)).
- The arrow keys and the spacebar now work while the focus is in a read-only pane such as the engine output or the **PGN Window**, so the game moves without clicking the moves list first. — thanks to @whelanh ([#334](https://github.com/whelanh/scidCommunity/pull/334)).
- Ctrl+X no longer reports an error when the focus is not in an editable field. — thanks to @whelanh ([#334](https://github.com/whelanh/scidCommunity/pull/334)).

## 5.1.4.36 — 13 October 2026

- Users can add features of their own with plugin files kept in a plugins folder beside their settings; a plugin that fails to load is skipped and a warning is shown once the app has started. — thanks to @kayvee42 ([#333](https://github.com/whelanh/scidCommunity/pull/333)).
- On macOS, tooltips stay on screen instead of taking the keyboard focus and vanishing. — thanks to @kayvee42 ([#332](https://github.com/whelanh/scidCommunity/pull/332)).
- The Lucas Chess button is disabled on macOS, where those engines have no macOS builds, and its tooltip says why. — thanks to @kayvee42 ([#329](https://github.com/whelanh/scidCommunity/pull/329)) and @whelanh ([#330](https://github.com/whelanh/scidCommunity/pull/330)).

## 5.1.4.35 — 13 October 2026

- The Header Search window has a vertical scroll bar, so every field stays reachable on a short screen.
- The buttons under the notation pane are now small icons instead of wide text labels, so none of them is cut off when the pane is narrow. — thanks to @kayvee42 ([#327](https://github.com/whelanh/scidCommunity/pull/327)).
- Tooltips grow to fit their text, so a longer message is no longer clipped.
- On macOS, **Preferences** opens completely instead of stopping after the Internationalization page. — thanks to @kayvee42 ([#325](https://github.com/whelanh/scidCommunity/pull/325)).

## 5.1.4.34 — 12 October 2026

- Right-click menus work again on macOS builds that use the newer toolkit. — thanks to @kayvee42 ([#323](https://github.com/whelanh/scidCommunity/pull/323)).
- A Table Base lookup that gets an unexpected answer now shows what came back, instead of the misleading "Unable to evaluate this position". — thanks to @whelanh ([#324](https://github.com/whelanh/scidCommunity/pull/324)).
- The game clock in Play versus Engine was fixed.

## 5.1.4.33 — 11 October 2026

- On macOS, settings, engines and data now live in a scidCommunity folder of their own instead of the folder shared with Scid, and existing files are copied across on first launch. — thanks to @kayvee42 ([#321](https://github.com/whelanh/scidCommunity/pull/321)).
- Languages whose help pages had names differing only in capitalisation no longer lose one set on macOS and Windows, so the right language's help opens. — thanks to @kayvee42 ([#322](https://github.com/whelanh/scidCommunity/pull/322)).
- An engine is no longer lost from the engine list while the settings are moved to the new macOS folder.

## 5.1.4.32 — 11 October 2026

- Table Base lookups no longer fail with an unsupported-address error when the download tool is missing, and each fallback reports what actually went wrong. — thanks to @whelanh ([#317](https://github.com/whelanh/scidCommunity/pull/317)).

## 5.1.4.31 — 10 October 2026

- A new Moves preference sets how many moves of each engine line are shown; the limit applies to live engine output, stored evaluations and the **Analysis Window**. — thanks to @whelanh ([#315](https://github.com/whelanh/scidCommunity/pull/315)).
- Pressing the spacebar plays the engine's best move on the main board and in the **Engine Window** and **Analysis Window**, using the first line when several are shown. — thanks to @whelanh ([#314](https://github.com/whelanh/scidCommunity/pull/314)).

## 5.1.4.30 — 9 October 2026

- Right-clicking the board marks a square or draws an arrow, and modifier keys choose among red, yellow, blue, cyan and orange, while a plain right-click uses the color in the marker palette ([documentation](docs/board-color-shortcuts.md)). — thanks to @whelanh ([#311](https://github.com/whelanh/scidCommunity/pull/311)).
- Holding the right button and dragging draws the arrow to the square you release over, so a line can be aimed before it is drawn. — thanks to @whelanh ([#311](https://github.com/whelanh/scidCommunity/pull/311)).

## 5.1.4.29 — 8 October 2026

- Annotated squares can now be drawn as colored square outlines, including the square markers in games imported from ChessBase, and they also appear on the 3D board. — thanks to @whelanh ([#309](https://github.com/whelanh/scidCommunity/pull/309)).
- Square markers are now the default marker style, and the Lichess-style marker choices offer squares in place of circles. — thanks to @whelanh ([#309](https://github.com/whelanh/scidCommunity/pull/309)).

## 5.1.4.28 — 2 October 2026

- Downloading games from Lichess works again.

## 5.1.4.27 — 1 October 2026

- The color picker for the board colors works on KDE and other Linux desktops again.

## 5.1.4.26 — 27 September 2026

- The color picker now works on Windows.

## 5.1.4.25 — 27 September 2026

- The light and dark square colors can be picked straight off the screen with an eyedropper, and a message appears if the pick fails. — thanks to @whelanh ([#299](https://github.com/whelanh/scidCommunity/pull/299)).

## 5.1.4.24 — 25 September 2026

- Engine variation arrows can now be shown separately from the last-move arrow, and further suggested moves use progressively lighter gray arrows, with the first two standing out. — thanks to @whelanh ([#297](https://github.com/whelanh/scidCommunity/pull/297)).
- The move-highlighting settings in **Preferences** are grouped more clearly. — thanks to @whelanh ([#297](https://github.com/whelanh/scidCommunity/pull/297)).

## 5.1.4.23 — 24 September 2026

- RTF exports can include a board diagram for positions marked with a diagram annotation, and imported RTF files skip embedded pictures instead of reading them as moves. — thanks to @whelanh ([#295](https://github.com/whelanh/scidCommunity/pull/295)).
- Opening a Lichess tournament works again.

## 5.1.4.22 — 24 September 2026

- Chess.com downloads identify themselves like a browser request and reject error pages, so a failed download no longer adds junk to your games. — thanks to @whelanh ([#294](https://github.com/whelanh/scidCommunity/pull/294)).
- Dock tabs appear correctly in windows that use a grid layout, and are not added when the window they belong to is unavailable. — thanks to @whelanh ([#294](https://github.com/whelanh/scidCommunity/pull/294)).

## 5.1.4.21 — 23 September 2026

- HTML exports now embed the board and piece images they use, so an exported file can be opened on its own. — thanks to @whelanh ([#293](https://github.com/whelanh/scidCommunity/pull/293)).
- Batch commentary lets you choose a model for the provider you picked, reports how many commentaries were written, and ends its summary with accuracy percentages. — thanks to @whelanh ([#293](https://github.com/whelanh/scidCommunity/pull/293)).
- Commentary now names the player who made the annotated move, and a failed run stops and says what went wrong. — thanks to @whelanh ([#293](https://github.com/whelanh/scidCommunity/pull/293)).

## 5.1.4.20 — 23 September 2026

- Comments in the **Comment Editor** can be formatted with bold, italic, underline, fonts, sizes and colors, and the formatting is kept when the game is shown again. — thanks to @whelanh ([#290](https://github.com/whelanh/scidCommunity/pull/290)).
- Exported HTML keeps that comment formatting ([help page](help/Export.html)). — thanks to @whelanh ([#290](https://github.com/whelanh/scidCommunity/pull/290)).
- Games can be exported to RTF, one game or all filtered games, and imported back from an RTF file, with comment formatting preserved. — thanks to @whelanh ([#291](https://github.com/whelanh/scidCommunity/pull/291)).

## 5.1.4.19 — 22 September 2026

- Training in the **Tree Window** now keeps your own moves apart from the ones played for you, so you can go back to an earlier position and carry on. — thanks to @whelanh ([#289](https://github.com/whelanh/scidCommunity/pull/289)).

## 5.1.4.18 — 22 September 2026

- Training works again in the **Tree Window**, picking the opponent's moves from database statistics and applying them in correct notation, so you can practice your openings against a large database ([help page](help/Tree.html#Training)). — thanks to @whelanh ([#288](https://github.com/whelanh/scidCommunity/pull/288)).

## 5.1.4.17 — 19 September 2026

- Under **Options**, the player-name setup adopted from [Scid vs. PC](https://scidvspc.sourceforge.net/) lets you list your names, with wildcards, so the board turns to your side whenever a game with one of those names is loaded or imported ([help page](help/Options.html#MyPlayerNames)). — thanks to @whelanh ([#284](https://github.com/whelanh/scidCommunity/pull/284)).

## 5.1.4.16 — 10 September 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.4.15 — 10 September 2026

- A "Comments, not annotations" choice removes the written comments from a game while keeping its annotation symbols. — thanks to @whelanh ([#275](https://github.com/whelanh/scidCommunity/pull/275)).

## 5.1.4.14 — 9 September 2026

- Importing PGN files, Lichess games or Chess.com games now skips games already in the database, including duplicates inside the same file, and reports how many were imported and how many skipped. — thanks to @whelanh ([#274](https://github.com/whelanh/scidCommunity/pull/274)).
- Lichess and Chess.com imports can be sent to the database you choose, including the clipbase. — thanks to @whelanh ([#274](https://github.com/whelanh/scidCommunity/pull/274)).
- The **Auto Comment** button is gone from the **Engine Window**, and **Game Comment** verdicts now handle signed scores, checkmates and mate scores from the side to move. — thanks to @whelanh ([#271](https://github.com/whelanh/scidCommunity/pull/271)).

## 5.1.4.13 — 9 September 2026

- The AI settings for game commentary now offer the models each provider actually publishes, instead of asking you to type a name. — thanks to @whelanh ([#270](https://github.com/whelanh/scidCommunity/pull/270)).
- Commentary judges positions from the side to move, with stricter verdicts. — thanks to @whelanh ([#270](https://github.com/whelanh/scidCommunity/pull/270)).

## 5.1.4.12 — 8 September 2026

- The **Game List** right-click menu can strip comments, variations or both from all selected games at once, after asking for confirmation ([help page](help/Menus.html#Edit)). — thanks to @whelanh ([#268](https://github.com/whelanh/scidCommunity/pull/268)).
- The **Edit** menu can likewise remove all comments, annotations and variations from the current game in one step. — thanks to @whelanh ([#268](https://github.com/whelanh/scidCommunity/pull/268)).

## 5.1.4.11 — 7 September 2026

- Batch annotating a set of games with an engine now works on Windows. — thanks to @whelanh ([#266](https://github.com/whelanh/scidCommunity/pull/266)).
- The current move is readable again in the **PGN Window** when a light theme is used.

## 5.1.4.10 — 6 September 2026

- The **Book Window** can compare up to three opening books side by side, each chosen separately, with moves sorted alphabetically and identical moves lined up across books. — thanks to @whelanh ([#263](https://github.com/whelanh/scidCommunity/pull/263)).
- Moves that appear only in the opposing book can be shown as well. — thanks to @whelanh ([#263](https://github.com/whelanh/scidCommunity/pull/263)).

## 5.1.4.09 — 4 September 2026

- The time analysis graph can now plot engine evaluations alongside your remaining clock time, and it refreshes when the game text changes. — thanks to @whelanh ([#260](https://github.com/whelanh/scidCommunity/pull/260)).

## 5.1.4.08 — 2 September 2026

- Loading a saved mask, and loading a game from the database, work again. — thanks to @whelanh ([#255](https://github.com/whelanh/scidCommunity/pull/255)).

## 5.1.4.07 — 2 September 2026

- Importing your games from Lichess and Chess.com works again.

## 5.1.4.06 — 29 August 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.4.05 — 28 August 2026

- 3D piece sets and board textures from [Uwe Klimmek's scid tree](https://codeberg.org/scid/scid) are now included, drawn at the right scale for each board size. — thanks to @whelanh ([#251](https://github.com/whelanh/scidCommunity/pull/251)).

## 5.1.4.04 — 27 August 2026

- On Omarchy Quattro desktops, scidCommunity can follow the desktop theme automatically, with a toggle in the **Options** menu; choosing a theme by hand turns the automatic following off, and your choice is remembered between sessions. — thanks to @whelanh ([#249](https://github.com/whelanh/scidCommunity/pull/249)).

## 5.1.4.03 — 27 August 2026

- Choosing an annotation in the **Tree Window** now fills a new **Game List** with the games that carry a symbol at that move.
- Playing against an engine now shows the live score and best line only while coaching is switched on. — thanks to @whelanh ([#248](https://github.com/whelanh/scidCommunity/pull/248)).

## 5.1.4.02 — 24 August 2026

- Right-clicking a move in the **Tree Window** can now find the games in which that move was played with a chosen evaluation symbol, with an "any annotation" choice, and you are warned if the position has changed since the tree was built. — thanks to @whelanh ([#245](https://github.com/whelanh/scidCommunity/pull/245)).

## 5.1.4.01 — 24 August 2026

- On Windows, your settings, data, logs and engines now live in the standard application data folder, and existing files are moved there automatically when needed. — thanks to @whelanh ([#243](https://github.com/whelanh/scidCommunity/pull/243)).
- Text in alerts and formatted messages stays readable in dark themes, and the colors follow when you change theme. — thanks to @whelanh ([#244](https://github.com/whelanh/scidCommunity/pull/244)).

## 5.1.4.00 — 23 August 2026

- The report that analyzes the positions in an EPD file now has a **Time(s)** column showing how long the engine took to find the reported best move, and positions that were never solved are marked. — thanks to @whelanh ([#240](https://github.com/whelanh/scidCommunity/pull/240)).
- On macOS, the drag-and-drop error is gone. — thanks to @whelanh ([#239](https://github.com/whelanh/scidCommunity/pull/239)).
- The **Lichess Eval** button in the **PGN Window** has moved to a new position.

## 5.1.3.99 — 17 August 2026

- Engine output in the **Analysis Window** is grouped into depth blocks, with a dashed line where the depth increases, and the current block updates in place as new lines arrive. — thanks to @whelanh ([#238](https://github.com/whelanh/scidCommunity/pull/238)).

## 5.1.3.98 — 15 August 2026

- Games fetched from ICCF and LSS now carry up-to-date PGN header information.

## 5.1.3.97 — 13 August 2026

- Refreshing the ICCF or LSS game list clears the marks on moves you already sent, so you can see what is still waiting.

## 5.1.3.96 — 12 August 2026

- The ICCF and LSS game lists can be sorted by clicking a column heading, and they start out ordered by the time you have left to move. — thanks to @whelanh ([#233](https://github.com/whelanh/scidCommunity/pull/233)).
- Games with less than ten days left show in orange and games with less than two days in red, so urgent games stand out. — thanks to @whelanh ([#233](https://github.com/whelanh/scidCommunity/pull/233)).

## 5.1.3.95 — 11 August 2026

- Correspondence chess on the ICCF server is supported in the same way, with its own **Play** menu entry, saved connection settings, game lists, move sending, draw offers, resignations and messages. — thanks to @whelanh ([#232](https://github.com/whelanh/scidCommunity/pull/232)).
- Loading one of your online games now jumps straight to the latest move, and international characters in game data are handled correctly.

## 5.1.3.94 — 11 August 2026

- Games on the Lechenicher SchachServer can now be played from scidCommunity: sign in from the **Play** menu, bring your games into a database, send moves and messages, offer or accept draws and resign. — thanks to @whelanh ([#230](https://github.com/whelanh/scidCommunity/pull/230)).

## 5.1.3.93 — 3 August 2026

- Clicking a line in the **Lichess Eval** results plays that move on the board, and an open results window refreshes itself when the position changes. — thanks to @whelanh ([#228](https://github.com/whelanh/scidCommunity/pull/228)).

## 5.1.3.92 — 2 August 2026

- An **Annotations** option in the **Tree Window** reads the evaluation symbols from the games in the current filter, shows how often each one appears at a move, and can fill them in automatically. — thanks to @whelanh ([#226](https://github.com/whelanh/scidCommunity/pull/226)).

## 5.1.3.91 — 1 August 2026

- The **Tree Window** statistics now show the average game length in moves, for each move and in the totals row. — thanks to @whelanh ([#223](https://github.com/whelanh/scidCommunity/pull/223)).

## 5.1.3.90 — 30 July 2026

- On Windows, clicking a variation in the variations popup now selects and opens it, and the popup closes only when focus really leaves it. — thanks to @whelanh ([#222](https://github.com/whelanh/scidCommunity/pull/222)).

## 5.1.3.89 — 30 July 2026

- The **Windows** menu no longer offers to open or hide the main board, and the entry is gone from every language. — thanks to @whelanh ([#220](https://github.com/whelanh/scidCommunity/pull/220)).
- The variations popup no longer closes itself when focus shifts inside it, so choosing a variation with the keyboard stops breaking off. — thanks to @whelanh ([#221](https://github.com/whelanh/scidCommunity/pull/221)).

## 5.1.3.88 — 29 July 2026

- The variations window stays visible, appears in the right place and can no longer be resized, and picking a variation with the mouse or keyboard works reliably. — thanks to @whelanh ([#219](https://github.com/whelanh/scidCommunity/pull/219)).
- The German menu label for the board window now reads "Schachbrett" instead of "Planke".

## 5.1.3.87 — 28 July 2026

- Search windows open as ordinary, independent windows, so tiling window managers can place them properly. — thanks to @whelanh ([#218](https://github.com/whelanh/scidCommunity/pull/218)).

## 5.1.3.86 — 27 July 2026

- The stored evaluations pane in the **Engine Window** keeps the height you drag it to.
- Installing an engine now finishes even when its optional companion configuration and support files cannot be downloaded. — thanks to @whelanh ([#217](https://github.com/whelanh/scidCommunity/pull/217)).

## 5.1.3.85 — 24 July 2026

- Repeating positions are still detected as draws when moves are added automatically rather than by hand.

## 5.1.3.84 — 23 July 2026

- Undocked windows now carry a tab that docks them again, and right-clicking that tab offers **Dock** and **Close**. — thanks to @whelanh ([#215](https://github.com/whelanh/scidCommunity/pull/215)).
- The main window can now be undocked like the other windows. — thanks to @whelanh ([#214](https://github.com/whelanh/scidCommunity/pull/214)).
- A game is now ended as a draw when the same position occurs three times during analysis or autoplay. — thanks to @whelanh ([#214](https://github.com/whelanh/scidCommunity/pull/214)).

## 5.1.3.83 — 21 July 2026

- The main board now has its own menu entries, so its commands can be reached from the menu bar. — thanks to @whelanh ([#212](https://github.com/whelanh/scidCommunity/pull/212)).

## 5.1.3.82 — 19 July 2026

- A 3D piece set from [Uwe Klimmek's scid project](https://codeberg.org/scid/scid) is now included for the 3D board. — thanks to @whelanh ([#210](https://github.com/whelanh/scidCommunity/pull/210)).
- An undocked board is now kept when the current layout is saved as the default.

## 5.1.3.81 — 19 July 2026

- Databases, PGN files and position files can be dragged from the file manager onto the board or the **PGN Window** to open them. — thanks to @whelanh ([#207](https://github.com/whelanh/scidCommunity/pull/207)).
- Opening an EPD file now closes the current game first, so the game and the position file no longer interfere.

## 5.1.3.80 — 18 July 2026

- Starting a new game against an engine now sets the correct side to move and board orientation. — thanks to @whelanh ([#206](https://github.com/whelanh/scidCommunity/pull/206)).
- The coach bases its blunder comments on the analysis made during your turn, so the warnings match the move you played. — thanks to @whelanh ([#206](https://github.com/whelanh/scidCommunity/pull/206)).
- The message shown when a resigned game is saved is now translated.

## 5.1.3.79 — 17 July 2026

- Menu text is now legible on Windows, and the engine's own blunders are reported when you play against it. — thanks to @whelanh ([#205](https://github.com/whelanh/scidCommunity/pull/205)).

## 5.1.3.78 — 17 July 2026

- A whole EPD record, position and fields together, can now be copied and pasted, so positions can be moved between files. — thanks to @whelanh ([#204](https://github.com/whelanh/scidCommunity/pull/204)).

## 5.1.3.77 — 17 July 2026

- Records can be deleted from an EPD file, and a position added from the board now carries its best move and evaluation when an engine is available. — thanks to @whelanh ([#203](https://github.com/whelanh/scidCommunity/pull/203)).
- In **Play versus Engine**, blunder checks no longer carry over from one game to the next, and the **Add score to all moves** option now follows the chosen language. — thanks to @whelanh ([#202](https://github.com/whelanh/scidCommunity/pull/202)).

## 5.1.3.76 — 16 July 2026

- The program now starts faster, becoming usable while databases, spell-check data and player photos load in the background. — thanks to @whelanh ([#201](https://github.com/whelanh/scidCommunity/pull/201)).

## 5.1.3.75 — 16 July 2026

- Problems with the EPD window on Windows have been fixed.

## 5.1.3.74 — 16 July 2026

- Playing against an engine has been refined following user testing.
- Several engine names have been corrected, a problem seen on Windows has been fixed, and the Alouette engine no longer appears in the engine list.

## 5.1.3.73 — 15 July 2026

- Files whose names contain accented or non-Latin characters can now be opened correctly. — thanks to @whelanh ([#199](https://github.com/whelanh/scidCommunity/pull/199)).
- The Lucas Chess installer now finds engine programs on Windows and downloads engine files that are kept in subfolders. — thanks to @whelanh ([#198](https://github.com/whelanh/scidCommunity/pull/198)).

## 5.1.3.72 — 15 July 2026

- You can now let the program choose your color at random when setting up a game against an engine, and coaching can add a score to every move. — thanks to @whelanh ([#197](https://github.com/whelanh/scidCommunity/pull/197)).
- Coaching feedback on blunders and on taking moves back has been improved. — thanks to @whelanh ([#197](https://github.com/whelanh/scidCommunity/pull/197)).
- Installing engines from the Lucas Chess collection now works on Windows.

## 5.1.3.71 — 14 July 2026

- **Tactical Game** and **Serious Game** are replaced by a single **Play versus Engine** entry, with engine choice, coaching, clocks and opening books set up in one place. — thanks to @whelanh ([#196](https://github.com/whelanh/scidCommunity/pull/196)).
- The engines offered by the [Lucas Chess collection](https://github.com/lukasmonk/lucaschessR6) can be browsed and installed from the engine list, with the engine files downloaded for you. — thanks to @whelanh ([#195](https://github.com/whelanh/scidCommunity/pull/195)).
- The coach now judges your blunders correctly and keeps its analysis panel up to date while you play. — thanks to @whelanh ([#196](https://github.com/whelanh/scidCommunity/pull/196)).

## 5.1.3.70 — 12 July 2026

- A further problem with the text report produced from an EPD file has been fixed.

## 5.1.3.69 — 11 July 2026

- Analysis in the EPD window now reads the best-move and avoid-move instructions of each position, so results no longer reflect moves left over from an earlier position; comma- and space-separated move lists are both understood. — thanks to @whelanh ([#193](https://github.com/whelanh/scidCommunity/pull/193)).

## 5.1.3.68 — 11 July 2026

- The translated Tip of the Day text has been restored. — thanks to @whelanh ([#191](https://github.com/whelanh/scidCommunity/pull/191)).

## 5.1.3.67 — 10 July 2026

- Automatic analysis of the positions in an EPD file has been improved.

## 5.1.3.66 — 10 July 2026

- A dedicated **EPD Window** opens position files for browsing, editing and saving, with movement between positions, random selection of a position, and stripping or sorting of the fields in each one ([help page](help/EPD.html)). — thanks to @whelanh ([#189](https://github.com/whelanh/scidCommunity/pull/189)).
- The positions in an EPD file can be analyzed by an engine, with the results written back into the file and summarized as best-move statistics. — thanks to @whelanh ([#189](https://github.com/whelanh/scidCommunity/pull/189)).

## 5.1.3.65 — 9 July 2026

- Translated help pages are now included for more languages. — thanks to @whelanh ([#187](https://github.com/whelanh/scidCommunity/pull/187)).

## 5.1.3.64 — 8 July 2026

- Polish help pages are now loaded automatically when Polish is chosen as the language, so translated help appears as soon as it is needed. — thanks to @whelanh ([#186](https://github.com/whelanh/scidCommunity/pull/186)).
- Many Polish labels, menu entries, dialog buttons and tooltips have been reworded for clarity. — thanks to @whelanh ([#186](https://github.com/whelanh/scidCommunity/pull/186)).

## 5.1.3.63 — 6 July 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.3.62 — 6 July 2026

- Best-move arrows are drawn correctly when the engine is started from the evaluation bar, and several arrows appear when the engine reports several main lines. — thanks to @whelanh ([#184](https://github.com/whelanh/scidCommunity/pull/184)).

## 5.1.3.61 — 5 July 2026

- A further error in the numerical values the engine reports has been fixed.

## 5.1.3.60 — 5 July 2026

- A problem with the results reported by the engine has been fixed.

## 5.1.3.59 — 28 June 2026

- The Tip of the Day is now translated into many more languages. — thanks to @whelanh ([#181](https://github.com/whelanh/scidCommunity/pull/181)).

## 5.1.3.58 — 26 June 2026

- Translation updates only.

## 5.1.3.57 — 23 June 2026

- Several analysis sessions can now be open at once, each in its own **Analysis Window** with its own engine, and a warning appears when finishing a game would take over the second engine. — thanks to @whelanh ([#177](https://github.com/whelanh/scidCommunity/pull/177)).
- Isometric piece sets are now drawn larger, so the pieces are easier to tell apart. — thanks to @whelanh ([#173](https://github.com/whelanh/scidCommunity/pull/173)).
- New isometric plastic, wood and ModernWood Staunton piece sets are included.

## 5.1.3.56 — 16 June 2026

- Small problems with the new 3D board have been fixed.

## 5.1.3.55 — 16 June 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.3.54 — 16 June 2026

- A 3D board view can be opened from the menu or with Ctrl+3: drag to turn the view, use the wheel to zoom, reset or flip the board, and move pieces by dragging them. — thanks to @whelanh ([#170](https://github.com/whelanh/scidCommunity/pull/170)).

## 5.1.3.53 — 13 June 2026

- Engine settings chosen for a serious game are now saved with the engine you picked, instead of being lost when the dialogs close. — thanks to @whelanh ([#169](https://github.com/whelanh/scidCommunity/pull/169)).

## 5.1.3.52 — 13 June 2026

- Lichess puzzles can be solved from a new **Play** menu entry, with the daily puzzle, a choice of difficulty, theme and color, hints, full solutions and feedback on each attempt. — thanks to @whelanh ([#165](https://github.com/whelanh/scidCommunity/pull/165)).

## 5.1.3.51 — 11 June 2026

- Local evaluations are cached again in the **Engine Window**, so returning to a position reuses earlier results instead of asking the engine to search it again. — thanks to @whelanh ([#164](https://github.com/whelanh/scidCommunity/pull/164)).

## 5.1.3.50 — 11 June 2026

- Engine tournaments can now be played with reversed colors, and games end automatically by draw or resignation under configurable rules. — thanks to @whelanh ([#163](https://github.com/whelanh/scidCommunity/pull/163)).

## 5.1.3.49 — 10 June 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.3.48 — 9 June 2026

- A new **PGN Viewer** shows the game on an interactive board with variation navigation, autoplay and an engine score graph, and **Open in PGN Viewer** in the **Game List** opens it. — thanks to @whelanh ([#155](https://github.com/whelanh/scidCommunity/pull/155)).
- The separate game browser window has been removed, and right-clicking a game now offers just **Load Game** and **Merge Game**. — thanks to @whelanh ([#156](https://github.com/whelanh/scidCommunity/pull/156)).
- Scrolling the mouse wheel in the **PGN Viewer** now moves through the game, and its move display has been corrected. — thanks to @whelanh ([#158](https://github.com/whelanh/scidCommunity/pull/158), [#159](https://github.com/whelanh/scidCommunity/pull/159)).
- Engines are now managed in a configuration dialog where they can be added, edited and deleted, sorted by name, rating or last use, and installed engines are found automatically. — thanks to @whelanh ([#153](https://github.com/whelanh/scidCommunity/pull/153)).

## 5.1.3.47 — 8 June 2026

- The main toolbar now works correctly on Windows.

## 5.1.3.46 — 8 June 2026

- More Windows-specific problems have been fixed.

## 5.1.3.45 — 7 June 2026

- A problem that only affected Windows users has been fixed.

## 5.1.3.44 — 7 June 2026

- Engines can now play tournaments against each other, several games at a time, with opening books, configurable time controls and settings that are saved and reloaded; the **Play Tournament** command runs them without opening a separate window for every engine. — thanks to @whelanh ([#151](https://github.com/whelanh/scidCommunity/pull/151)).
- A new **Tablebase Window** shows Lichess endgame tablebase results for the current position, listing winning, drawing and losing moves that can be clicked, and it follows the board as you step through a game, including Chess960 positions. — thanks to @whelanh ([#150](https://github.com/whelanh/scidCommunity/pull/150)).
- Switching between interface themes is faster.

## 5.1.3.43 — 6 June 2026

- The light and dark interface themes now load their shared buttons, scroll bars and entry fields again, so both themes can be selected ([Uwe Klimmek's theme collection](https://codeberg.org/scid/ttk-themes)).

## 5.1.3.42 — 6 June 2026

- The Neo-Wood piece set is now included.
- Several problems with the recently imported board display features were fixed. — thanks to @whelanh ([#145](https://github.com/whelanh/scidCommunity/pull/145)).

## 5.1.3.41 — 5 June 2026

- Thirteen color themes, six dark and seven light, and a matching set of dark toolbar icons from [Uwe Klimmek's theme collection](https://codeberg.org/scid/ttk-themes) are now bundled. — thanks to @whelanh ([#143](https://github.com/whelanh/scidCommunity/pull/143)).

## 5.1.3.40 — 5 June 2026

- Board display work from [Uwe Klimmek's scid tree](https://codeberg.org/scid/scid) is now included, with the material difference shown in the player name bars instead of a side panel. — thanks to @whelanh ([#142](https://github.com/whelanh/scidCommunity/pull/142)).
- A compact toolbar below the board toggles flipping the board, material, the evaluation bar, coordinates, markers, autoplay, player information, and game navigation. — thanks to @whelanh ([#142](https://github.com/whelanh/scidCommunity/pull/142)).
- The main toolbar commands are now icons in the menu bar, and the result next to the kings marks how the game ended. — thanks to @whelanh ([#142](https://github.com/whelanh/scidCommunity/pull/142)).

## 5.1.3.39 — 3 June 2026

- The mouse wheel now scrolls correctly in the Windows version. — thanks to @tyson-mc ([#141](https://github.com/whelanh/scidCommunity/pull/141)).

## 5.1.3.38 — 26 May 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.3.37 — 26 May 2026

- Move sounds now follow the interface language where a matching sound set exists, with a set of German sounds included and the default sounds used when a language has none. — thanks to @whelanh ([#139](https://github.com/whelanh/scidCommunity/pull/139)).

## 5.1.3.36 — 22 May 2026

- The move depth setting for the **Tree Window** now uses plies, and your choice of it is saved correctly.

## 5.1.3.35 — 21 May 2026

- The menu option for annotation symbols is now worded more clearly in 17 languages, so it no longer reads as if it referred to engine evaluations. — thanks to @whelanh ([#137](https://github.com/whelanh/scidCommunity/pull/137)).

## 5.1.3.34 — 18 May 2026

- A Delete Game menu command now turns the delete flag on or off for the current game, and is unavailable when no game is loaded or the database is read-only. — thanks to @whelanh ([#134](https://github.com/whelanh/scidCommunity/pull/134)).

## 5.1.3.33 — 17 May 2026

- Ctrl+X now deletes the games selected in the **Game List** without going through a menu. — thanks to @whelanh ([#133](https://github.com/whelanh/scidCommunity/pull/133)).
- The games you have selected stay selected when the **Game List** is refreshed or reloaded. — thanks to @whelanh ([#133](https://github.com/whelanh/scidCommunity/pull/133)).

## 5.1.3.32 — 13 May 2026

- Pressing Ctrl+S to save a game now places the Save/Replace dialog where it is visible and usable. — thanks to @whelanh ([#130](https://github.com/whelanh/scidCommunity/pull/130)).

## 5.1.3.31 — 12 May 2026

- The Top Games and Recent Games tables in the Opening Explorer can be sorted by clicking a column heading, with ratings compared as numbers. — thanks to @whelanh ([#127](https://github.com/whelanh/scidCommunity/pull/127)).
- Repeated Opening Explorer lookups reuse one clipbase window instead of opening a new one each time. — thanks to @whelanh ([#128](https://github.com/whelanh/scidCommunity/pull/128)).

## 5.1.3.30 — 12 May 2026

- Double-clicking a move in the Opening Explorer plays it on the board and refreshes the explorer for the new position. — thanks to @whelanh ([#126](https://github.com/whelanh/scidCommunity/pull/126)).
- Games imported from Lichess are saved and loaded again automatically, with the **Game List** opened for them. — thanks to @whelanh ([#126](https://github.com/whelanh/scidCommunity/pull/126)).
- The Opening Explorer detects Chess960 games in Lichess and player databases.

## 5.1.3.29 — 11 May 2026

- The Opening Explorer now asks for a Lichess API token before contacting Lichess, explains why one is needed, and no longer describes the token as optional.

## 5.1.3.28 — 11 May 2026

- The Lichess Opening Explorer can now be opened from the main menu and from the **PGN Window**. — thanks to @whelanh ([#124](https://github.com/whelanh/scidCommunity/pull/124)).

## 5.1.3.27 — 9 May 2026

- A new Berlin piece set is available.
- The piece and board style lists are now sorted alphabetically.

## 5.1.3.26 — 8 May 2026

- Bulgarian can now be selected as the interface language. — thanks to @whelanh ([#121](https://github.com/whelanh/scidCommunity/pull/121)).

## 5.1.3.25 — 7 May 2026

- Translation updates only.

## 5.1.3.24 — 7 May 2026

- The background and main text colors of the FICS console can now be chosen in **Preferences**. — thanks to @whelanh ([#119](https://github.com/whelanh/scidCommunity/pull/119)).

## 5.1.3.23 — 6 May 2026

- Custom **Game List** layouts can now be saved, renamed, and deleted, with your own layouts listed in a submenu alongside the default ones. — thanks to @whelanh ([#117](https://github.com/whelanh/scidCommunity/pull/117)).

## 5.1.3.22 — 1 May 2026

- Translation updates only.

## 5.1.3.21 — 1 May 2026

- Long text in the comment information bar is no longer clipped. — thanks to @medwatt ([#115](https://github.com/whelanh/scidCommunity/pull/115)).
- Translation corrections and text encoding fixes were applied across several languages.

## 5.1.3.20 — 30 April 2026

- Translation updates only.

## 5.1.3.19 — 30 April 2026

- The Relative Filter Graph can now show a win percentage graph. — thanks to @whelanh ([#112](https://github.com/whelanh/scidCommunity/pull/112)).

## 5.1.3.18 — 29 April 2026

- Batch annotation now offers the same options and produces the same kind of output as annotating from the **Analysis Window**. — thanks to @whelanh ([#111](https://github.com/whelanh/scidCommunity/pull/111)).
- Selecting several games at once in the **Game List** is easier to do accurately. — thanks to @whelanh ([#110](https://github.com/whelanh/scidCommunity/pull/110)).

## 5.1.3.17 — 28 April 2026

- Batch annotation now shows simpler progress and completion messages, and reports problems rather than continuing silently. — thanks to @whelanh ([#107](https://github.com/whelanh/scidCommunity/pull/107)).
- The choices you make for a batch annotation run can now be saved and reused. — thanks to @whelanh ([#106](https://github.com/whelanh/scidCommunity/pull/106)).

## 5.1.3.16 — 27 April 2026

- Further refinements were made to batch annotation.

## 5.1.3.15 — 27 April 2026

- Annotations can now be added to a whole set of games in one batch instead of one game at a time. — thanks to @whelanh ([#104](https://github.com/whelanh/scidCommunity/pull/104)).
- Several small display problems in dark themes were corrected. — thanks to @whelanh ([#104](https://github.com/whelanh/scidCommunity/pull/104)).

## 5.1.3.14 — 25 April 2026

- The evaluation bar now displays correctly while the **Engine Window** is open. — thanks to @whelanh ([#102](https://github.com/whelanh/scidCommunity/pull/102)).

## 5.1.3.13 — 23 April 2026

- Links in an Opening Report now work when a different database was chosen as the reference. — thanks to @whelanh ([#99](https://github.com/whelanh/scidCommunity/pull/99)).
- Report pop-up windows now stay with the window that opened them. — thanks to @whelanh ([#99](https://github.com/whelanh/scidCommunity/pull/99)).

## 5.1.3.12 — 23 April 2026

- Opening Reports can be generated against a reference database that you choose, and the report states when that reference differs from the current database. — thanks to @whelanh ([#98](https://github.com/whelanh/scidCommunity/pull/98)).
- Annotation settings such as using the analysis book, which side to annotate, and variation length are now saved between sessions. — thanks to @whelanh ([#98](https://github.com/whelanh/scidCommunity/pull/98)).

## 5.1.3.11 — 22 April 2026

- Hindi, Ukrainian, and Bengali can now be selected as interface languages. — thanks to @whelanh ([#95](https://github.com/whelanh/scidCommunity/pull/95)).
- Untranslated text now falls back to the default language instead of producing an error. — thanks to @whelanh ([#95](https://github.com/whelanh/scidCommunity/pull/95)).

## 5.1.3.10 — 22 April 2026

- The rating columns in the FICS Players tab now carry the correct labels. — thanks to @whelanh ([#94](https://github.com/whelanh/scidCommunity/pull/94)).

## 5.1.3.09 — 21 April 2026

- When opening a game from disk, double-clicking a folder and using the up arrow now navigate as expected. — thanks to @whelanh ([#92](https://github.com/whelanh/scidCommunity/pull/92)).
- The best move reported by the Lichess tablebase lookup in the **Engine Window** is now given in ordinary chess notation. — thanks to @whelanh ([#92](https://github.com/whelanh/scidCommunity/pull/92)).

## 5.1.3.08 — 19 April 2026

- Swahili can now be selected as the interface language. — thanks to @whelanh ([#91](https://github.com/whelanh/scidCommunity/pull/91)).

## 5.1.3.07 — 17 April 2026

- The program no longer crashes when no database is open.

## 5.1.3.06 — 17 April 2026

- Load Next Game in the **Game List** now follows the sort order you have applied rather than the order of games in the database.

## 5.1.3.05 — 16 April 2026

- The Relative Filter Graph now reports values with an extra digit of precision.
- Portuguese translations were improved.

## 5.1.3.04 — 11 April 2026

- The Relative Filter Graph was revised and its labels were corrected in translation.

## 5.1.3.03 — 10 April 2026

- The Relative Filter Graph now draws correctly, and several interface strings were corrected in translation.

## 5.1.3.02 — 10 April 2026

- Translation updates only.

## 5.1.3.01 — 10 April 2026

- Translation updates only.

## 5.1.2.99 — 10 April 2026

- Menus display correctly in Arabic and Hebrew.

## 5.1.2.98 — 10 April 2026

- Arabic and Hebrew are now available as interface languages ([help page](help/Menus.html#Options)).
- Piece letters are translated correctly in languages whose piece letters are ordinary letters, such as French, where the king is R.

## 5.1.2.97 — 9 April 2026

- The **Game List** keeps the order you chose when a database is loaded again.
- The **Game List** displays correctly when a database holds only a few games.

## 5.1.2.96 — 8 April 2026

- Entering clock times for a game is now quick from the keyboard: Return submits a time, the editor moves to the next move and leaves the cursor in the minutes field.

## 5.1.2.95 — 7 April 2026

- Mouse wheel scrolling works again in the windows where it had stopped.

## 5.1.2.94 — 7 April 2026

- Dark themes no longer crash the program.
- The **Material Search** window no longer refers to a save button that is not there. — thanks to @AtharvShirgurkar ([#85](https://github.com/whelanh/scidCommunity/pull/85)).

## 5.1.2.93 — 7 April 2026

- Theme files are now evaluated in a restricted interpreter, so an untrusted theme cannot run commands of its own.

## 5.1.2.92 — 6 April 2026

- Double-clicking a game no longer scrolls the **Game List**, so the list stays where you left it.
- Classifying games by ECO code is fast enough now that the progress bar has been removed.

## 5.1.2.91 — 6 April 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.90 — 6 April 2026

- Building the **Tree Window**, finding twin games and applying filters are faster on large databases.
- Selecting games in the **Game List** was corrected.

## 5.1.2.89 — 5 April 2026

- Selecting several games in the **Game List** works reliably again.

## 5.1.2.88 — 4 April 2026

- A Ctrl + click or Shift + click selection in the **Game List** now stays selected while you work elsewhere in the list.
- Progress windows carry the scidCommunity name instead of Scid.

## 5.1.2.87 — 4 April 2026

- In the **Game List**, Ctrl + click and Shift + click select single games and ranges, so you can export or delete a chosen set of games.
- Buttons in the **Engine Window** are easier to see.

## 5.1.2.86 — 3 April 2026

- The time comments the program writes for serious games now follow the Lichess format, so the clock times are understood when the game is shared there.
- The axis labels in the **Time Analysis** graphs are now correct.

## 5.1.2.85 — 31 March 2026

- Looking up an informant value now returns the right symbol.

## 5.1.2.84 — 30 March 2026

- The **Preferences** list of informant values now shows each value's default score beside the symbol.
- A new **Sand Evening** theme is available ([help page](help/Menus.html#Options)).
- Spanish text no longer shows garbled characters, and several other translations were updated.

## 5.1.2.83 — 28 March 2026

- A star cannot appear in a file name on Windows, so parentheses in a photo file name now act as the wildcard instead.

## 5.1.2.82 — 28 March 2026

- Photo file names may now contain wildcards, so a single image can stand in for many players, such as every game against one engine.

## 5.1.2.81 — 28 March 2026

- Player photos are matched to names more reliably, so differences in spacing, capitals and accents no longer stop a photo from being found.
- A helper for creating your own player photo file is included.

## 5.1.2.80 — 26 March 2026

- The **Opening Report** was updated and improved.

## 5.1.2.79 — 26 March 2026

- Move evaluation symbols can now be shown on the board at the last move, separately from the annotation symbols.
- The **Opening Report** gives correct results again.

## 5.1.2.78 — 25 March 2026

- The **Header Search** window has a new **Invert Search** button that returns the games which do not match the criteria you entered.

## 5.1.2.77 — 25 March 2026

- Further corrections to reading older mask files and to their dash-prefixed comments.

## 5.1.2.76 — 25 March 2026

- Older mask files are read more reliably, and comment lines in a mask file may now begin with a dash.

## 5.1.2.75 — 24 March 2026

- Mask files stored in a folder whose path contains spaces now load correctly.

## 5.1.2.74 — 24 March 2026

- Loading of mask files was corrected.

## 5.1.2.73 — 24 March 2026

- On Linux, large database files are now held in memory in a way that makes reading them faster.
- Loading a mask file that is damaged no longer risks a crash.

## 5.1.2.72 — 23 March 2026

- Memory handling was hardened, so crashes caused by memory errors are less likely.

## 5.1.2.71 — 23 March 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.70 — 23 March 2026

- Security-related updates were applied.

## 5.1.2.69 — 23 March 2026

- Loading a game now takes the **Game List** to that game and highlights it.

## 5.1.2.68 — 21 March 2026

- **Time Analysis** now works for games whose clock times are written as clock comments in the game text.
- The warning shown when a database is already in use has been expanded, and it is translated.

## 5.1.2.67 — 20 March 2026

- A left mouse click in the **Database Switcher** now selects the database under the cursor as expected.

## 5.1.2.66 — 20 March 2026

- The new time analysis and database compression messages now appear in your chosen language.

## 5.1.2.65 — 19 March 2026

- Theme files you add are now picked up automatically at startup, and two sample themes, Catppuccin Mocha and Dracula, are included. — thanks to @AtharvShirgurkar ([#57](https://github.com/whelanh/scidCommunity/pull/57)).

## 5.1.2.64 — 19 March 2026

- Minor refinements to the **Time Analysis** window.

## 5.1.2.63 — 18 March 2026

- A new **Tools/Time Analysis** window graphs the time left on the clock and the time spent on each move for games that record clock times.
- The **Comment Editor** has a new time entry panel: type hours, minutes and seconds, or a total number of minutes, and insert the clock time into the comment.
- Compacting a database now warns you when damage to it is found, instead of carrying on silently.

## 5.1.2.62 — 15 March 2026

- **Tactical Game** now lets you play as White, Black, or a random side, and the opponent strength slider reaches down to 700 Elo instead of stopping at 1200 ([help page](help/Menus.html#Play)).
- Phalanx is no longer included in the Windows version.

## 5.1.2.61 — 14 March 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.60 — 14 March 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.59 — 14 March 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.58 — 14 March 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.57 — 14 March 2026

- One more Windows fix went into the Phalanx engine.

## 5.1.2.56 — 14 March 2026

- A further Windows fix went into the Phalanx engine.

## 5.1.2.55 — 14 March 2026

- Windows fixes for the Phalanx engine continued.

## 5.1.2.54 — 14 March 2026

- Another Windows fix went into the built-in Phalanx engine.

## 5.1.2.53 — 14 March 2026

- The built-in Phalanx engine now runs in the Windows version.
- The Portuguese translation was updated.

## 5.1.2.52 — 13 March 2026

- The board navigation buttons step through the game correctly again.

## 5.1.2.51 — 12 March 2026

- The Auto Comment and Game Comment buttons now live in the **Engine Window** rather than the **PGN Window** and the **Analysis Window**.
- The instructions sent for Auto Comment now include a checklist the model is asked to check its comment against.
- Portuguese piece letters are now recognized.

## 5.1.2.50 — 12 March 2026

- Engine results in the **Engine Window** are held in memory again, so a position you revisit shows its lines without a fresh search.

## 5.1.2.49 — 11 March 2026

- The engine score chart redraws when you choose a different game in the **Game List**.

## 5.1.2.48 — 11 March 2026

- The engine score chart in the **Engine Window** now shows each side's game accuracy, calculated the way Lichess does it.

## 5.1.2.47 — 10 March 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.46 — 10 March 2026

- Move sounds on the Windows version were reworked.

## 5.1.2.45 — 10 March 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.44 — 9 March 2026

- Clicking a point on the engine score chart moves the board to that position in the game.

## 5.1.2.43 — 9 March 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.42 — 9 March 2026

- The **Engine Window** score graph was fixed for the Windows version.

## 5.1.2.41 — 9 March 2026

- The **Engine Window** now has a score graph of the current game.
- Sound choices are kept when you save your options.

## 5.1.2.40 — 8 March 2026

- If you switch the engine arrows off, they now stay off.
- More move sounds are available to choose from.

## 5.1.2.39 — 7 March 2026

- Auto Comment now uses the **Tree Window** statistics for the position when it writes a comment.
- Position setup and switching between databases were brought in line with the latest [Scid](https://scid.sourceforge.net/) release.

## 5.1.2.38 — 5 March 2026

- Auto Comment writes in the language the program is set to.

## 5.1.2.37 — 5 March 2026

- Auto Comment now sends the game's moves with its request, so a comment can take the whole game into account.

## 5.1.2.36 — 4 March 2026

- Auto Comment's instructions to the AI model were revised to produce more useful comments.

## 5.1.2.35 — 3 March 2026

- A new Auto Comment button in the **PGN Window** asks an AI model to write a comment for the move you are on.
- The Auto Comment dialog explains its choices and offers more of them, including the thresholds used for annotations.

## 5.1.2.34 — 28 February 2026

- Stored engine evaluations now load in the Windows version.

## 5.1.2.33 — 27 February 2026

- A new panel in the **Engine Window** lists the positions you have stored.

## 5.1.2.32 — 26 February 2026

- A new Lichess Eval button fetches the evaluations Lichess has stored for the current position.

## 5.1.2.31 — 24 February 2026

- Move sounds work in the Snap and Flatpak versions.

## 5.1.2.30 — 22 February 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.29 — 22 February 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.28 — 22 February 2026

- A leftover sound debugging window no longer appears while move sounds play.

## 5.1.2.27 — 22 February 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.26 — 22 February 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.25 — 22 February 2026

- Translation updates only.

## 5.1.2.24 — 21 February 2026

- Move sounds and spoken move announcements play again.
- Buttons in the engine configuration dialog now carry their correct labels.

## 5.1.2.23 — 17 February 2026

- Tips of the Day call the program scidCommunity, and a tip that no longer applied was removed.
- Searches through the headless API return up to 10,000 games and can ask for games that carry particular tags, such as ICCF ([documentation](docs/HEADLESS_API_SPEC.md)).

## 5.1.2.22 — 11 February 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.21 — 11 February 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.20 — 9 February 2026

- A headless API lets other programs open a Scid database, search it including by tag, read games and add new ones ([documentation](docs/HEADLESS_API_SPEC.md)).
- A database opened through the API is locked while it is in use, so two programs cannot damage the same file at once.

## 5.1.2.19 — 8 February 2026

- Lichess table base lookups now describe partial 8-piece coverage more accurately.

## 5.1.2.18 — 5 February 2026

- The **Tree Window** has a %Win column again, showing each move's win rate for the side to move, and its color coding is back ([help page](help/Tree.html)).
- Column headers in the **Tree Window** no longer run into each other in translated versions of the program.

## 5.1.2.17 — 4 February 2026

- Translation updates only.

## 5.1.2.16 — 4 February 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.15 — 4 February 2026

- The **Tree Window** now shows up to four half-move sequences, with the depth available in **Options/Preferences/Moves**.

## 5.1.2.14 — 3 February 2026

- The **Tree Window** can now show more than one move sequence at a time.

## 5.1.2.13 — 3 February 2026

- HTML exports now open automatically in your web browser, for a single game as well as for a whole filtered list.
- Diagrams now appear in HTML exports as they should, and the chessboard squares keep their colors when you print the export or save it as PDF ([help page](help/Export.html)).

## 5.1.2.12 — 3 February 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.11 — 3 February 2026

- Games dated before the year 1000 can now be imported, and PGN dates with one to four digit years are accepted.

## 5.1.2.10 — 2 February 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.2.09 — 1 February 2026

- Game export options were simplified and the outdated LaTeX export was removed, leaving HTML export and its diagrams ([help page](help/Export.html)).
- Databases whose names contain accented or non-Latin characters are now handled correctly, including in the list of recently opened databases.

## 5.1.2.08 — 27 January 2026

- The **Options/Language** list now shows each language under its own name.

## 5.1.2.07 — 26 January 2026

- Japanese and Romanian translations are now available.

## 5.1.2.06 — 25 January 2026

- Turkish and Serbian (Cyrillic) translations are now available, along with updates to the existing language files.

## 5.1.2.05 — 24 January 2026

- Translation updates only.

## 5.1.2.04 — 23 January 2026

- A machine-generated Chinese translation is now available.

## 5.1.2.03 — 22 January 2026

- Translation updates only.

## 5.1.2.02 — 22 January 2026

- Square highlighting now displays correctly in the Sand and Cobalt2 themes.

## 5.1.2.01 — 18 January 2026

- Resuming a paused Lichess tournament game no longer leaves it frozen. Moves you added while paused are kept as a comment and monitoring carries on from the real game.

## 5.1.2.0 — 17 January 2026

- Moves you play yourself in a live Lichess tournament game are now kept as a comment when the real moves arrive with the next update.

## 5.1.1.99 — 16 January 2026

- Arrow-key movement between moves and variations in the **PGN Window** was adjusted.
- The date shown in **Help/About** was corrected for the Flatpak edition.

## 5.1.1.98 — 16 January 2026

- The version number and date shown in **Help/About** now display correctly.
- Arrow-key navigation in the **PGN Window** was fixed.

## 5.1.1.97 — 15 January 2026

- The engine variation arrows can now be turned off in **Options/Preferences/Moves**.

## 5.1.1.96 — 15 January 2026

- Translation updates only.

## 5.1.1.95 — 14 January 2026

- Arrow-key navigation in the **PGN Window** was refined for games that contain more than one variation.

## 5.1.1.94 — 14 January 2026

- In the **PGN Window** the down arrow now enters a variation, the right arrow continues along the line you are in, and the up arrow returns to the main line ([help page](help/PGN.html)).

## 5.1.1.93 — 14 January 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.1.92 — 14 January 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.1.91 — 14 January 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.1.90 — 14 January 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.1.89 — 14 January 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.1.88 — 14 January 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.1.87 — 14 January 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.1.86 — 14 January 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.1.85 — 14 January 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.1.84 — 14 January 2026

- Build and packaging changes only; no user-visible changes.

## 5.1.1.83 — 14 January 2026

- Annotation symbols now use the Lichess/ChessBase style by default, with the older Scid style still available in **Options/Preferences/Moves**.

## 5.1.1.82 — 14 January 2026

- Engine analysis now shows up to three colored arrows on the board, green for the best move, yellow for the second and red for the third and later moves, in the **Engine Window** and the **Analysis Window**.

## 5.1.1.81 — 12 January 2026

- Repetition detection in the **PGN Window** now also updates as you add moves on the board.

## 5.1.1.80 — 12 January 2026

- **Tools/Download TWIC Games** now opens the TWIC web page automatically ([help page](help/Menus.html)).

## 5.1.1.79 — 12 January 2026

- The **PGN Window** now detects and reports two-fold and three-fold repetitions.

## 5.1.1.78 — 9 January 2026

- **Play/Tactical Game** can now use any engine you have set up, so the old Phalanx and Toga engines are no longer needed ([help page](help/Menus.html)).

## 5.1.1.77 — 4 January 2026

- The **Best Games** button in the **Tree Window** now honors the all-games checkbox, so the list matches the games you asked to see.

## 5.1.1.76 — 2 January 2026

- The **Player Information** window now includes a pie chart of the player's results.

## 5.1.1.75 — 30 December 2025

- Lichess tournament monitoring in the **PGN Window** can now be paused and resumed with a pause button.

## 5.1.1.74 — 26 December 2025

- The hover pop-up that shows variations in the **Engine Window** now follows the board perspective you are using.

## 5.1.1.73 — 25 December 2025

- Lichess tournament games stay live in the **PGN Window** and on the board, with no checkbox left to tick ([help page](help/Menus.html)).
- Opening a game in a live tournament now moves the game and the board straight to the last move played.

## 5.1.1.72 — 24 December 2025

- The Lichess tournament monitor has been refined in response to user requests.

## 5.1.1.71 — 22 December 2025

- The **PGN Window** has a **chessdb Engine Tree** button that opens the current position in chessdb.cn's tree of engine evaluations.

## 5.1.1.7 — 20 December 2025

- Build and packaging changes only; no user-visible changes.

## 5.1.1.69 — 20 December 2025

- Build and packaging changes only; no user-visible changes.

## 5.1.1.68 — 18 December 2025

- **Finish Game** in the **Analysis Window** now accepts a time limit and a depth limit at the same time.

## 5.1.1.67 — 18 December 2025

- The Lichess tournament monitor has been improved.

## 5.1.1.66 — 17 December 2025

- **Finish Game** in the **Analysis Window** consults the Lichess table base, so automatic play stops once the game is decided.
- Lichess tournament games open from the **File** menu and refresh every minute while play continues.

## 5.1.1.65 — 17 December 2025

- Live Lichess broadcast tournaments can be opened and followed, with the games updated while they are being played ([help page](help/Menus.html)).
- Auto-annotation can now be set to add no variations at all.

## 5.1.1.64 — 16 December 2025

- The length of the variations written by automatic annotation can now be set.

## 5.1.1.63 — 15 December 2025

- Automatic annotation in the **Analysis Window** writes shorter variations, up to eight moves.

## 5.1.1.62 — 15 December 2025

- The Lichess and Chess.com import dialogs let you choose a month, and the Chess.com import shows a progress bar.

## 5.1.1.61 — 15 December 2025

- Your own games can now be imported from Lichess and from Chess.com ([help page](help/Menus.html)).

## 5.1.1.6 — 14 December 2025

- The Windows version now uses the new application icon.

## 5.1.1.59 — 14 December 2025

- Build and packaging changes only; no user-visible changes.

## 5.1.1.57 — 14 December 2025

- The application icon has been revised.

## 5.1.1.56 — 14 December 2025

- The application has a new icon, and the window manager now shows a sharper PNG version of it.

## 5.1.1.55 — 14 December 2025

- The **Game Info** window is taller, and long comments now show up to three lines.

## 5.1.1.54 — 12 December 2025

- The **Engine Window** and **Analysis Window** use light-colored buttons when the dark or Cobalt2 theme is selected.

## 5.1.1.53 — 11 December 2025

- The **Cobalt2** theme has been improved, and the dark theme along with it.

## 5.1.1.52 — 8 December 2025

- The message shown after downloading TWIC games has been improved.

## 5.1.1.51 — 8 December 2025

- Build and packaging changes only; no user-visible changes.

## 5.1.1.5 — 7 December 2025

- Build and packaging changes only; no user-visible changes.

## 5.1.1.499 — 7 December 2025

- The name scidCommunity is now used consistently throughout the interface.

## 5.1.1.498 — 6 December 2025

- The TWIC download on Windows is repaired again.

## 5.1.1.497 — 6 December 2025

- A further Windows fix for the TWIC download is included.

## 5.1.1.496 — 6 December 2025

- Downloading TWIC games no longer fails on Windows.

## 5.1.1.41 — 6 December 2025

- Downloading TWIC games and the chess.com upload button now work on Windows.

## 5.1.1.4 — 6 December 2025

- The **PGN Window** has a **Table Base** button that looks up the current position in the Lichess seven-piece table base and reports the result, the best move and the distance to mate.
- The current game can be uploaded to Lichess from the **PGN Window**, and the uploaded game keeps its line breaks.

## 5.1.1.34 — 4 December 2025

- Build and packaging changes only; no user-visible changes.

## 5.1.1.33 — 4 December 2025

- Build and packaging changes only; no user-visible changes.

## 5.1.1.32 — 4 December 2025

- The **alt** and **clam** themes have been removed because they looked too similar to the classic theme.

## 5.1.1.31 — 4 December 2025

- A new **Cobalt2** dark theme is available.
- Menu colors now update as soon as you switch theme.

## 5.1.1.3 — 4 December 2025

- **Tools** now offers **Download TWIC**, which fetches the latest games from The Week in Chess and opens them in the import dialog so you can filter them or merge them into your database ([help page](help/Menus.html)).

## 5.1.1.22 — 3 December 2025

- The optional **Sand** theme has been reworked, with its colors adjusted.

## 5.1.1.2 — 3 December 2025

- Build and packaging changes only; no user-visible changes.

## 5.1.1.13 — 2 December 2025

- Build and packaging changes only; no user-visible changes.

## 5.1.1.12 — 2 December 2025

- Build and packaging changes only; no user-visible changes.

## 5.1.1.11 — 2 December 2025

- Build and packaging changes only; no user-visible changes.

## 5.1.1.10 — 2 December 2025

- Build and packaging changes only; no user-visible changes.

## 5.1.1.1 — 2 December 2025

- Build and packaging changes only; no user-visible changes.

## 5.1.1 — 2 December 2025

- The **Header Search** dialog has a new **Layouts** button for naming, saving and reloading sets of search parameters you use often ([documentation](docs/header_search_layouts.md)).

## 5.1.04 — 1 December 2025

- The **Header Search** dialog now starts a search with the keyboard shortcut Alt + S.
- More than one saved set of Header Search parameters can now be stored, and fields such as Site show the values a saved set contains.

## 5.1.01 — 28 November 2025

- Build and packaging changes only; no user-visible changes.

---

## Credits and origins

scidCommunity is built on other people's work as much as its own. These are the projects whose code, assets or methods appear in the releases above:

- [Scid](https://scid.sourceforge.net/), Shane Hudson's original chess information database, from which scidCommunity descends.
- [Scid vs. PC](https://scidvspc.sourceforge.net/), the long-running usability fork that several features were adopted from.
- [Uwe Klimmek's scid tree](https://codeberg.org/scid/scid), the source of the 3D piece sets and board textures.
- [Uwe Klimmek's theme collection](https://codeberg.org/scid/ttk-themes), the bundled interface themes.
- [Lucas Chess](https://github.com/lukasmonk/lucaschessR6), whose engine collection can be installed from inside scidCommunity.
- [Patzer](https://github.com/SikamikanikoBG/patzer), whose move classification, accuracy method and coaching facts inform Game Review.
- [Lichess](https://lichess.org), source of the accuracy formula, the opening explorer data, the puzzles, the sound themes and the study publishing feature.
- [Chess.com](https://www.chess.com), whose game import and upload features are integrated.
- [Stockfish](https://stockfishchess.org), the engine used by many analysis features and bundled engine workflows.

Licensing details for adapted code are recorded in [Third-party notices](docs/third-party-notices.md).
