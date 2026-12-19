# SCID Web UI (`scid-web`)

An optional, additive **native C++20 HTTP/SSE server** (`web_server/`) and **React + TypeScript + Chessground workbench** (`web/`) built directly on SCID's Tcl-free C++ core (`scidBaseT`, `SortCache`, `SearchIndex`, `PBook`, `polyglot`).

It leaves the classic Tcl/Tk `scid` binary completely untouched and is opt-in via `-DBUILD_WEB_UI=ON`.

---

## Features

- **Native SCID Database Engine:** Opens SCID5 (`.si5`), SCID4 (`.si4`), and PGN databases directly in C++ — automatically opening writable `.si5`/`.si4` databases read-write while transparently falling back to `FMODE_ReadOnly` on `0444` reference databases (or globally with `--read-only`). Fast startup and sub-second Opening Tree queries even on 13M+ game mega-databases.
- **Virtualized Game List:** Sortable, filterable game list supporting 10M+ games via windowed `@tanstack/react-virtual` pagination, with 23 customizable columns, built-in presets, and drag-and-drop column reordering.
- **Header, Position & Material Search:** Full SCID index header search (`search_index`), board/position search (Exact, Pawn Structure, Pawn Files, Exact Material; variations & flipped colors), and Material & Piece Pattern search (`MaterialMatch` with quick endgame/structure presets), composable with `RESET` / `AND` / `OR` filter operations.
- **Opening Tree, Reference DB & Polyglot `.bin` Books:** Live W/D/L summary & move bars, average/performance Elo, ECO classification (`scid.eco`), independent Reference DB switcher, clickable Top Games list (jumps straight to the matching ply), and Polyglot opening book browser.
- **Streaming UCI Engine Analysis:** Server-Sent Events (SSE) MultiPV analysis with evaluation bar, best-move & tree-move arrows, and multi-move PV click-through.
- **Interactive Board, Editing & Saving to `.si5`:** Chessground board with pawn promotion picker, Paste FEN / Paste PGN loader, inline move comments & NAG chips, variation promotion/deletion/truncation, game header editor, and direct Save / Save as New persistence back to writable `.si5`/`.si4` databases.
- **Annotation & Comment Sound Cues:** Optional desktop-parity sound cues (`v5.1.4.88` CC0 cue set) when stepping forward onto a move marked `!!`, `!`, `!?`, `?!`, `?`, `??` or carrying a human comment (ignoring data-only `[%clk]`/`[%eval]` tags), working with keyboard/mouse navigation as well as e-boards.
- **Electronic Chess Boards, Guided OTB Replay & Quiz Mode:** Driver-free browser support for **Chessnut Pro / Air / Air+ / Go** (USB WebHID & Bluetooth LE) and **Chessnut Evo** (direct WebSocket with RGB LEDs), with square-by-square piece sync, Guided OTB Replay, and Quiz mode with a physical king-lift hint gesture.
- **Resizable & Tabbed Workbench + Single-Pane Layout:** Drag any pane border to resize, drag `⋮⋮` pane headers (or tabs) to split panes along edges or stack them into tabbed groups, pick a 2-column tabbed preset (**Board + Tabs** for iPad / small laptops, or **SCID Tabs** with tabbed tools above Games), or switch to the responsive Single-Pane layout with bottom tab bar for phones and the Chessnut Evo screen.

---

## Requirements

- **Backend (`scid-web`):** Linux, macOS or Windows 10 (version 1903) and later, CMake ≥ 3.15, C++20 compiler (GCC, Clang or MSVC). Engines run as child processes through `engine_process.cpp` (POSIX `fork`/`exec`, Windows `CreateProcess`). Uses system `cpp-httplib` and `nlohmann_json` via `find_package()` when installed, falling back to CMake `FetchContent`.
- **Frontend (`web/`):** Node.js ≥ 20 and `npm` (only needed to build the static bundle; `scid-web` serves the prebuilt `web/dist/` directory with zero Node runtime at deploy time).

---

## Building

### 1. Build the C++20 server (and optional GoogleTest suite)

```bash
cmake -S . -B build-web -DCMAKE_BUILD_TYPE=Release -DBUILD_WEB_UI=ON -DGTEST=ON
cmake --build build-web --target scid-web scid_web_tests -j
./build-web/scid_web_tests
```

### 2. Build the React static bundle

```bash
cd web
npm ci
npm run build
```

---

## Running `scid-web`

### From a package

The Linux packages, the macOS app and the Windows installer on the [Releases](https://github.com/whelanh/scidCommunity/releases) page include `scid-web` and its web page, so nothing has to be built. In scidCommunity, **Windows ▸ Web Interface** starts it and opens the page (see `tcl/windows/webserver.tcl`). To run it on its own, name the folder that holds your databases and open http://127.0.0.1:8780 in a browser:

```bash
scid-web ~/chess                                    # DEB or RPM
./scidCommunity-<version>-x86_64.AppImage --web ~/chess   # AppImage
scidcommunity.web ~/chess                           # Snap
/Applications/ScidCommunity.app/Contents/MacOS/scidCommunity --web ~/chess   # macOS
```

On Windows, in a Command Prompt (a per-user install is in `%LOCALAPPDATA%\Programs\scidCommunity`):

```bat
"%ProgramFiles%\scidCommunity\bin\scid-web.exe" "%USERPROFILE%\chess"
```

Press Ctrl+C to stop it. Engines it started end with it, however it stops.

Without `--engines-config`, `scid-web` offers Stockfish when it finds it on `PATH`, or in the `engines` folder beside `bin` (where the Windows installer puts the one it ships).

The web page, `scid.eco` and the bundled books are found next to the program, so their options are only needed to use others. A source build finds them the same way when its build directory is inside the source tree (as `build-web/` is below).

### From a source build

```bash
./build-web/scid-web \
  --host 127.0.0.1 \
  --port 8780 \
  --db-dir /path/to/scid/databases \
  --book-dir /path/to/scid/books \
  --eco-file ./scid.eco \
  --engines-config /path/to/engines.json \
  --static-dir ./web/dist \
  --autoload "my_games,reference/bigbase"
```

### CLI Options

| Flag | Default | Description |
|---|---|---|
| `--host <addr>` | `127.0.0.1` | Bind address (keep loopback behind a reverse proxy / Tailscale Serve) |
| `--port <port>` | `8780` | HTTP listen port |
| `--db-dir <dir>` | *(none)* | Root directory scanned for `.si5`, `.si4`, and `.pgn` databases (repeatable; a folder named without the flag counts too) |
| `--book-dir <dir>` | bundled `books/` | Root directory scanned for Polyglot `.bin` books (repeatable) |
| `--eco-file <path>` | bundled `scid.eco` | Path to `scid.eco` for ECO code & opening name classification |
| `--engines-config <path>` | *(none)* | JSON file declaring available UCI engines (see below) |
| `--static-dir <dir>` | bundled page | Directory containing the built `web/dist/` static assets |
| `--autoload <ids>` | *(none)* | Comma-separated relative catalog IDs to open at startup |
| `--tree-cache <n>` | `1000` | `TreeCache` position slots per open database |
| `--read-only` | *(off)* | Force all databases to open read-only (disable `/games/save`) |
| `--stop-with-stdin` | *(off)* | Stop when standard input closes; scidCommunity starts scid-web on a pipe with it, so the server ends with the app |
| `--auth-token <token>` | *(random)* | Session token required on `/api/v1/*` requests (also reads `SCID_WEB_TOKEN`) |
| `--allowed-host <host>` | *(loopback)* | Additional allowed `Host` header (repeatable, for reverse proxies) |
| `--allowed-origin <orig>` | *(same-origin)* | Additional allowed `Origin` header (repeatable, e.g. dev/proxy origin) |

### `engines.json` Format

```json
{
  "engines": [
    {
      "id": "stockfish",
      "name": "Stockfish 19",
      "command": "/usr/bin/stockfish",
      "args": [],
      "workdir": "",
      "options": {
        "Threads": 6,
        "Hash": 1024
      }
    }
  ]
}
```

`command` is searched on `PATH` when it has no folder in it; on Windows give the full name, `C:\\Engines\\stockfish.exe` (backslashes doubled in JSON). `workdir`, when set, is the folder the engine starts in.

---

## Electronic Chess Boards, Guided Replay & Quiz Mode

`scid-web` connects directly from your browser to supported electronic chess boards — no external driver binary is required. Click **Board** in the top bar to connect and configure options.

### Supported Boards & Connection Setup

#### Chessnut Pro, Air, Air+, Go — USB (WebHID) & Bluetooth LE (Web Bluetooth)

- **Browser requirement:** Requires a Chromium-based browser (Chrome, Brave, Edge, Vivaldi) loaded over `http://127.0.0.1` / `localhost` or `https://`.
- **USB:** Plug the board in with a USB-C cable and click **Board ▸ Connect USB**.
- **Bluetooth LE:** Turn the board on (blue LED slow-blinking) and click **Board ▸ Connect Bluetooth**.
  - **Leave the board unpaired** in your operating system's Bluetooth settings — Web Bluetooth connects directly to the board's GATT service and can fail if the OS holds a classic/paired link.
  - **Linux Chromium users:** Web Bluetooth is gated behind an experimental flag on Linux. Enable `chrome://flags/#enable-experimental-web-platform-features` and relaunch the browser to enable **Connect Bluetooth**.

#### Chessnut Evo — Direct WebSocket (`Chessnut Socket`, port `8888`)

- **Browser requirement:** Works in **any** modern browser (Chrome, Brave, Firefox, Safari, Edge) — no WebHID or Web Bluetooth needed.
- **Setup:**
  1. On the Chessnut Evo, swipe right from the home screen and open **Chessnut Socket** (this starts the board's WebSocket server on port `8888` and displays its IP address, e.g. `ws://192.168.1.50:8888/`).
  2. **Keep the Chessnut Socket screen visible on the Evo** — the Evo stops its `:8888` server if the app is backgrounded.
  3. On your computer or tablet browser, open `scid-web`, click **Board**, enter the Evo's IP address (e.g. `192.168.1.50` or a Tailscale IP), and click **Connect Evo**.
- **HTTPS Mixed Content note:** Browsers block insecure `ws://` connections to a remote IP when the page itself is loaded over `https://`. To connect to an Evo over LAN or Tailscale, open `scid-web` over `http://127.0.0.1:8780` (local `scid-web`) or terminate TLS (`wss://`) in front of the Evo.
- **Standalone on the Evo touchscreen:** If you browse `scid-web` directly on the Evo's built-in portrait display (no separate computer), `scid-web` automatically switches to **Single-Pane** mode (`Board / Moves / Tree / Engine / Games` bottom tabs) and works with the Evo's built-in **ChessVision** overlay.

### Piece Sync, Moves & LEDs

- **Initial sync safety:** On connect, `scid-web` waits until the physical pieces match the on-screen position before accepting moves or takebacks, so an old position left on the board never enters bogus moves. Every out-of-sync square lights up and clears one-by-one as you place each piece.
- **Playing & navigating:** Moving a piece on the board updates the game (or starts a variation when diverging from the mainline). Castling works king-first or rook-first, and taking back the last move physically steps the game back one ply.
- **Board orientation (`White` / `Black` / `Auto`):** Choose **Physical board bottom** inside the **Board** popover — fixed **White**, fixed **Black**, or **Auto** (follows the on-screen board orientation, which is handy for mixed White/Black Quiz positions).
- **Sleep detection & auto-reconnect (Evo):** An idle heartbeat detects when a Chessnut Evo goes to sleep or drops Wi-Fi, alerts you with a one-click **Reconnect Evo** action, and automatically reconnects across browser reloads (`Ctrl+R`) while a session is active.
- **LED color meanings (Chessnut Evo RGB):**
  - **Warm orange:** Out-of-sync / misplaced piece(s) to fix.
  - **Sky blue → emerald green:** Guided move (`from` square in sky blue, `to` square in emerald green; in staged `From → To delay` mode, sky blue lights first to hint which piece moves).
  - **Annotation alert pulses (optional):** **Violet** for comment-only notes, **cyan/teal** for `!`/`!!`, **gold** for `!?`/`?!`, and **crimson** for `?`/`??`.
  - **Quiz guess confirmation (Evo):** Brief **emerald green** destination pulse on an unhinted mainline hit, or **warm amber** on a sideline / off-mainline guess.
  - *(Chessnut Pro / Air / Air+ / Go use their built-in single-color LEDs for sync diffs, guided moves, and double-blink annotation alerts.)*

### Guided OTB Replay & Quiz Mode

- **Guided OTB Replay:** Enable **Guide next game move (OTB replay)** in the **Board** popover to step through a loaded game on your physical board without constantly reading the move list — the board automatically lights the next mainline move as soon as each move lands.
  - **Paced study delays (optional):** Configure **Move pause** (`Instant`, `1s`, `2s`, `3s`, `5s`) to give yourself thinking time before the next move lights up, and **From → To delay** (`Off`, `1s`, `2s`, `3s`, `5s`) to reveal which piece moves first before lighting its destination. Playing a move on the board ahead of the timer cancels the wait immediately.
  - **Board LED annotation alerts (optional):** Set **Annotation LED alert** to **Corners (`a1/h1/a8/h8`)** or **Destination square** to pulse the board LEDs whenever you step forward onto a move with a human comment or move-quality mark (`!!`, `!`, `!?`, `?!`, `?`, `??`), so you know when to look up at the screen.
- **Quiz Mode ("Guess the Move"):** Click **Quiz** in the top bar to hide arrows and notation, switch the Explorer to Polyglot Book, and orient the board to the side to move.
  - **Live feedback & session scoring:** A compact Quiz strip above the board transport bar tracks first-attempt accuracy per position across the Quiz session (`hits/attempts`, percentage, plus hinted and sideline counts — reset with `↺` or by toggling Quiz off), flashes a non-spoiling status pill (**Mainline**, **Hinted**, **Sideline**, or **Off-mainline** with a one-click **Back** retry button — allowing free variation branching), lets you switch the side to guess (**White / Black**), and provides a **Move 1** toggle that automatically plays move 1 on game load to highlight the opponent's prior move (skipped for 1-move drills).
  - **Prev / Next / Random game stepping:** Use the `« N/M »` and die buttons in the board transport bar (or `PageUp` / `PageDown` / `r`, or the inline **Next »** button when finishing a drill) to step sequentially or shuffle randomly through the active database in its current filter and sort order without leaving the Board view.
  - With **Guide next game move** enabled in Quiz mode, `scid-web` keeps LEDs **off on your turn** (even if you flip the on-screen board with `F`) while automatically lighting the **opponent's replies** so you can play through a master game over the board. On a Chessnut Evo, each unhinted guess also briefly pulses the destination square green (mainline hit) or amber (sideline / off-mainline).
  - **Need a hint ("I give up!"):** On an e-board, **lift your own king and hold it off the board for 1 second** — after a soft chime, the board lights up the next game move (and draws a yellow hint arrow on screen), then stays lit when you set the king back down so you can play the move. You can also click the **Hint** button in the board toolbar (works with or without an e-board).
- **Annotation & Comment Sound Cues:** Toggle the speaker button in the top bar (or **Annotation Cues** in the compact `☰` menu / **Board** popover) to hear desktop `scidCommunity`'s musical cues when stepping forward onto annotated moves (`!!`, `!`, `!?`, `?!`, `?`, `??`) or human comments — handy for replaying annotated games over the board without constantly looking up at the screen.

---

## Security & Safety Model

- **Filesystem-respecting write safety:** Writable `.si5`/`.si4` databases open read-write for `/api/v1/bases/:id/games/save`, while read-only files (`0444`, e.g. reference mega-databases) and PGN files transparently open `FMODE_ReadOnly` and refuse writes with HTTP `403`. Pass `--read-only` to enforce global read-only mode.
- **Canonical path allowlisting:** Database and book catalog lookups reject path traversal (`..` or paths outside configured `--db-dir` / `--book-dir`).
- **Loopback default & browser CSRF/DNS-rebinding protection:** Binds to `127.0.0.1` by default and validates `Host` (loopback or `--allowed-host`), `Origin` / `Sec-Fetch-Site` (same-origin or `--allowed-origin`), and a per-session `X-Scid-Token` / `Bearer` token (`--auth-token` / `SCID_WEB_TOKEN`, or a random 256-bit token injected into served `index.html`). External web pages cannot invoke `/api/v1/*` endpoints through the browser. For remote/LAN/tablet access, front it with an authenticated reverse proxy or private mesh VPN (e.g. Tailscale Serve) and pass `--allowed-host` / `--allowed-origin` if the proxy rewrites those headers.
