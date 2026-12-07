# Live Lichess Tournament Monitor Implementation

## Overview
A complete feature to monitor and display live tournament games from Lichess broadcasts within scidCommunity.

## Files Modified/Created

### New Files
- **tcl/tools/lichess_tournament.tcl**
  - Core module implementing all tournament monitoring functionality

### Modified Files
- **tcl/menus.tcl** - Added "Open Lichess Tournament" menu item in File menu
- **tcl/lang/english.tcl** - Added language strings for the new feature
- **tcl/start.tcl** - Added sourcing of lichess_tournament.tcl module
- **tcl/windows/pgn.tcl** - Added hooks to trigger polling when games are opened and stop on close

## Architecture

### Main Components

#### 1. Tournament Selection Workflow
- `openTournament()` - Entry point from File menu
- `fetchBroadcastsList()` - Downloads `https://lichess.org/api/broadcast/top`
- `parseBroadcasts()` - Reads the JSON reply: active rounds as `{title roundUrl}`
- `showTournamentSelector()` - Displays a dialog listbox for user selection
- `selectTournament()` - Handles selection and initiates download

#### 2. Games List Display
- `downloadTournamentGames()` - Downloads full tournament PGN by appending ".pgn" to broadcast URL
- Opens PGN in Games List window with `tournamentModeActive` flag set
- Enables menu item disable/enable for UX consistency

#### 3. Live Game Polling (one cycle per refresh interval)
- `onGameOpened()` - Hook called from pgn.tcl::Refresh when game opens in PGN window
  - Checks if game is from Lichess tournament mode
  - Verifies game has `[Result "*"]` (ongoing)
  - Initiates polling for that specific game
  
- `startGamePolling()` - Sets up monitoring for a single game
  - Parses the chapter URL in `[GameURL]`:
    `/broadcast/<tour>/<round>/<roundId>/<chapterId>`
  - Constructs the round PGN export:
    `https://lichess.org/broadcast/<tour>/<round>/<roundId>.pgn`
  - Schedules the first poll (`refreshInterval`, 60 seconds by default)
  - Stores the round PGN URL, the chapter URL and the move count in
    `gamePollingData`

- `pollGameUpdates()` - Core polling logic (one cycle per `refreshInterval`)
  - Downloads the round PGN export
  - Picks the open game out of it by its `[GameURL]` (`extractGameFromPgn()`)
  - Parses that game's moves using `extractMovesFromPgnText()`
  - Compares with current game's move count
  - Appends new moves using `sc_move addSan` to preserve user annotations
  - Checks game result; stops if finished
  - Reschedules next poll via `scheduleNextPoll()`
  - A chapter the export does not hold yet is a failed lookup, handled like a
    download failure; a matched game with no moves is a real game of zero
    moves. The baseline is kept when nothing is added, and lowered when a
    demotion puts the game back on the server's line. Read as an empty game,
    the open game would be appended from ply 0 forever, or demoted whole on
    resume

#### 4. Polling Control
- `scheduleNextPoll()` - Reschedules the next poll
- `stopGamePolling()` - Cancels active timer (called when:
  - PGN window closes (via pgn.tcl menu hook)
  - User switches to different game from non-tournament source
  - Game result changes from `*` to finished)

#### 5. Utility Functions
- `downloadUrl()` - One download path, first tool found: curl, else wget, else
  PowerShell on Windows, else the Tcl http client
- `downloadWithHTTP()` - The Tcl http package + TLS fallback itself
- `getTempDir()` - Reuses from ::lichess namespace (cross-platform temp directory)
- `extractGameFromPgn()` - Picks one game out of a round export by `[GameURL]`
- `extractMovesFromPgnText()` - Regex-based move list extraction from a game

## Key Design Decisions

1. **Reuse of Existing Infrastructure**
   - Leverages `::lichess::getTempDir()` for temp files
   - Uses same download patterns (curl/wget/PowerShell) as TWIC/Lichess import
   - Integrates with existing PGN window architecture

2. **Non-Intrusive Integration**
   - PGN window hook uses `catch{}` to gracefully handle missing module
   - Polling only active for games from tournament mode
   - No menu item state changes outside of actual download activity

3. **Move Appending vs. Replacement**
   - Uses `sc_move addSan` instead of replacing game to preserve user comments/variations
   - Compares move counts to detect new moves
   - Graceful degradation if move parsing fails (continues polling)

4. **Error Handling**
   - Network failures silently retry on next poll cycle (non-blocking)
   - Download errors shown to user with appropriate messaging
   - All file operations wrapped in `catch{}` blocks

5. **Memory Management**
   - Temp files cleaned up after download
   - Timers explicitly cancelled on close
   - Polling data cleared when polling stops

## Usage Flow

1. **User initiates:**
   - File → "Open Lichess Tournament"
   
2. **Tournament selection:**
   - System fetches the round list from `lichess.org/api/broadcast/top`
   - User selects from available tournaments
   - PGN downloaded and Games List opened
   
3. **Game monitoring:**
   - User opens a game from tournament list in PGN window
   - System detects live game (Result = "*")
   - Polling starts immediately, then once per refresh interval
   - New moves automatically appended as they're played
   
4. **Monitoring stops when:**
   - User closes PGN window
   - User switches to non-tournament game
   - Game result is no longer "*"
   - User switches database

## Technical Specifications

- **Polling Interval:** `refreshInterval`, 60 seconds by default, chosen in the
  selector dialog (minimum 10)
- **Move Detection:** Regex-based parsing; handles algebraic notation
- **URL Parsing:** Extracts tournament, round and chapter IDs from the
  `/broadcast/<tour>/<round>/<roundId>/<chapterId>` path
- **Listing:** `GET /api/broadcast/top` (JSON), not the broadcasts web page
- **Download Methods:** the first tool found (curl, else wget, else PowerShell on
  Windows, else the Tcl http client); there is no failover between them

## Why the Web Pages Are Not Used

The first version of this module scraped `lichess.org/broadcast` for round
links, and polled each game at
`lichess.org/study/<roundId>/<chapterId>.pgn`. Lichess now answers both of
those routes with an anti-bot challenge ("Just a moment...", HTTP 403) to
clients that are not browsers, whatever User-Agent they send. The symptom is
the "No active broadcasts found" box even though broadcasts are live.

Two routes stay open to a plain HTTP client and are the ones used now:

- `https://lichess.org/api/broadcast/top` - JSON list of rounds.
- `https://lichess.org/broadcast/<tour>/<round>/<roundId>.pgn` - the round's
  games in one PGN, each with its own `[GameURL]`.

Do not go back to fetching the HTML pages; they are behind the challenge.

## Testing Recommendations

1. **Happy Path:**
   - Select active tournament
   - Open live game
   - Verify moves append after one refresh interval (60 seconds by default)
   - Verify annotation preservation

2. **Edge Cases:**
   - No broadcasts available (show message)
   - Network timeout during download (graceful error)
   - Game finishes during monitoring (polling stops)
   - User opens finished game (polling not started)
   - Switch between live and finished games (timers properly managed)

3. **Integration:**
   - Menu item enable/disable during downloads
   - PGN window closure halts polling
   - Game list from other sources don't trigger polling
   - Multiple tournaments in sequence work correctly

## Future Enhancements

- Configurable polling interval
- Visual indicator of polling status in PGN window title
- Persistent tournament history in recent menu
- Richer metadata from the API (players, round dates, live board links)
- Move annotations from Lichess broadcast analysis
