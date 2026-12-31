# scidCommunity Privacy Policy

**Last updated: 31 December 2026**

scidCommunity is a free, open-source chess database and analysis application
(GPL-3.0-or-later), published at
<https://github.com/whelanh/scidCommunity>. This policy explains what
scidCommunity stores on your computer, what it sends when you use a feature
that needs the internet, and the choices you have over both.

## Summary

- scidCommunity is a desktop application that runs on your own computer. The
  scidCommunity project does not operate any account system or application
  server, and receives no data from the application.
- scidCommunity contains no telemetry, analytics, advertising, crash-reporting
  or usage-tracking code. It does not sell or share personal information, and
  there are no advertising identifiers or tracking cookies.
- Your databases, games, annotations, settings and credentials stay in files on
  your computer. Data leaves it only when a feature contacts a service: the
  integrations you choose, the once-a-day update check that carries no account
  information, and default-on Lichess cloud evaluation lookups (Engine window
  stored evaluations, Game Review's Cloud pre-pass, Opening Builder) described
  below.
- Network features are used only when you open the feature that needs them.
  Opening an Engine window, running Game Review, or using Opening Builder
  contacts Lichess cloud evaluation by default (the review's Cloud pre-pass can
  be switched off); the AI coach is disabled by default.

## Personal information

The scidCommunity project itself does not collect, receive or retain personal
information. "Personal information" here means information that identifies or
can be used to identify a person, such as an account name, username, email
address, IP address, or the contents of a game containing player names.

When you use a network feature, the third-party service you chose receives the
data described in [Network features and third-party
services](#network-features-and-third-party-services). That includes the
technical data any internet request carries (your IP address and standard HTTP
headers) as well as the game, account or credential data listed for that
feature. Those services process the data under their own privacy policies;
scidCommunity does not use them as processors acting on its behalf, and has no
control over what they retain.

## Network features and third-party services

### Lichess (lichess.org, explorer.lichess.ovh, tablebase.lichess.ovh)

Lichess features use personal API tokens that you create on your Lichess
account. scidCommunity never asks for or stores your Lichess password. You
choose which scopes a token has when you create it; the dialogs link to
Lichess's token page, and study publishing asks for `study:read` and
`study:write` while Woodpecker asks for `puzzle:read`.

- **Import My Lichess Games** sends the Lichess username you type and, if you
  entered one, the API token, to `lichess.org/api/games/user/…`. The games come
  back as a PGN file that you choose where to save and import. The token you
  enter in this dialog is saved in your settings file.
- **Lichess studies (download and publish)** sends the API token, the account
  name and study identifiers to `lichess.org/api/…`. Opening Explorer and study
  download requests may send the token if you have configured one. Publishing
  sends the selected games as PGN: headers (including player names, event,
  date and result), moves, variations and comments, along with the chapter
  orientation/mode you select. Publishing creates or adds chapters to a study
  on your Lichess account, and may create a new study.
- **Opening Explorer** requires a Lichess API token. It sends the current
  position (FEN), the variant, your database/filter selections (time controls,
  ratings, modes, date range) and, for the Player database, the player name and
  colour you enter, to `explorer.lichess.ovh`. Lichess returns move statistics
  and games for that position.
- **Lichess Puzzles and Woodpecker** send puzzle requests (difficulty, theme,
  batch or daily), and optionally the API token, to `lichess.org/api/…`.
  Woodpecker may check a token with `/api/token/test` and `/api/account`.
  Puzzle data and your puzzle rating are returned; your own games are not
  uploaded.
- **Cloud evaluation, tablebase and broadcasts** send positions (FEN and, where
  applicable, variant/multi-PV settings) to `lichess.org/api/cloud-eval` and
  `tablebase.lichess.ovh`, and request public broadcast lists, rounds and study
  files from Lichess. Evaluation data, tablebases and public broadcasts are
  returned. Cloud evaluation and tablebase lookups need no account. Game Review
  uses the cloud evaluation endpoint for its **Cloud pre-pass** by default,
  independently of the AI coach: for uncached standard positions it sends the
  reviewed positions (FEN) to Lichess before searching locally. Turn off
  **Cloud pre-pass** in the Engine window's **Config** panel (the **Config**
  button beside the engine controls) to keep reviews local. Two other features
  query Lichess cloud evaluation by default: opening an **Engine window**
  requests an evaluation for the current position whenever the **Stored
  Evaluations** pane has none stored locally (the result is kept in memory for
  that window), and **Opening Builder** sends positions (FEN) to Lichess unless
  you clear its **Lichess cloud evaluation** checkbox.
- **PGN Window upload buttons** send the current game to Lichess when you
  press the Lichess button: a short game opens the Lichess analysis page in
  your browser with the PGN in the URL, and a longer one is posted to
  `lichess.org/api/import`. The uploaded PGN carries headers, moves and
  variations, with comments and annotations stripped. The resulting game is
  public on Lichess. No API token is used for this upload.

### Chess.com (api.chess.com, chess.com)

- **Import my Chess.com games** sends the username you type to the public
  Chess.com API (`api.chess.com/pub/player/…/games/…`) and saves the returned
  PGN where you choose. No Chess.com credentials are requested or stored.
- The **chess.com** button in the PGN Window opens `chess.com/analysis` in
  your browser with the current game (headers, moves and variations, without
  comments or annotations) encoded in the URL. Your browser then sends that
  game to Chess.com.

### ICCF (iccf.com) and LSS (chess-server.net)

The Play menu's correspondence features connect to the ICCF server at
`www.iccf.com` and the Lechenicher SchachServer at `www.chess-server.net`
using their SOAP web services over HTTPS. They send your username and password
with each request, together with the moves, results, draw/resign actions and
messages you send for your correspondence games. Games, opponent messages and
account details from those servers are downloaded to your computer. If you
connect, your username and password are saved in your settings file so the
next connection can reuse them.

### FICS (freechess.org)

The Free Internet Chess Server feature connects directly to `freechess.org`
(TCP port 5000 by default, or 5001 through the optional timeseal helper) and
sends your FICS username and password, your moves, and any chat or game
commands you enter. It receives game state, opponent moves and chat. This
connection uses the chess server's plain TCP protocol rather than HTTPS, and
the password may be saved in your settings file. Use a password you do not use
elsewhere.

### AI coach and LLM providers (optional)

The Game Review coach can generate written commentary through a large language
model. It is **off by default** (provider `none`); no request is made until you
choose a provider in the coach settings. The available channels are:

| Provider | Destination |
| --- | --- |
| Local (Ollama-style) | the URL you configure, default `http://localhost:11434` |
| Ollama Cloud | `https://ollama.com/api` |
| OpenAI-compatible endpoint | the URL you configure, default `https://api.deepseek.com` |
| OpenCode Console | `https://opencode.ai` |
| Phoenix Grove | `https://api.pgsgrove.com` |
| Google Gemini | `https://generativelanguage.googleapis.com` |
| DeepSeek | `https://api.deepseek.com` |

When you run a review with a provider configured, scidCommunity sends that
provider the API key for that channel and the prompts for the game being
reviewed. The prompts contain facts derived from the current game: the result,
opening name, measured playing-level band, moves with engine evaluations, win
chances and classifications, board positions and tactical facts, plus the
coach's question. They do not upload your database files, your Lichess
token or other games. The provider returns prose, which is written into the
reviewed game's comments on your computer if you keep it. A local provider
keeps the request on the machine or network endpoint you configured; the other
providers receive it directly from your installation and handle it under their
own privacy policies. scidCommunity does not proxy model requests through any
project server. API keys are stored in your settings file; saved coach presets
record which key field to use but never the key itself.

### Software updates, downloads and cloud engines

- **Update check.** The desktop builds check GitHub once per day at startup for
  a newer release (`api.github.com/repos/whelanh/scidCommunity/releases/latest`),
  and the Help menu's **Check for Updates** command does the same on demand.
  Snap and Flatpak builds skip the automatic check because their store updates
  them. The request carries no account information, only the normal IP address
  and HTTP headers, and the answer is used to show the release notes/version.
  The last-check time and last-notified version are stored locally in
  `update.dat`. On Windows, downloading and running an installer happens only
  after you confirm the update dialog.
- **Download Manager** fetches public engines, books, game collections and
  studies: engine builds and the Lucas Chess catalog from GitHub, databases
  from Ajedrez Data, TWIC and the MillionBase archive, and studies from Lichess
  and Listudy. Lumbra's Gigabase download page is opened in your browser.
  These requests send the usual IP address and HTTP headers (and a
  scidCommunity user agent in some paths), with no account credentials. If you
  have configured a Lichess study token, study downloads from Lichess use it.
- **Cloud engines** send the current position (FEN) to Lichess Cloud
  (`lichess.org/api/cloud-eval`) or ChessDB (`www.chessdb.cn/cdb.php`) and
  display the returned evaluation. No account is involved.
- **External links** in menus and dialogs (player information sites such as
  FIDE, ICCF, VIAF, 365chess, ChessBase, and help or project links) are opened
  in your browser only when you click them. The browser then contacts that
  site; those requests do not pass through scidCommunity.

## What scidCommunity stores on your computer

Everything scidCommunity knows about you lives in your own files. The
configuration directory is shown in **Help → About**. Its usual locations are:

- Windows: `%APPDATA%\scidCommunity`
- macOS: `~/Library/Application Support/scidCommunity`
- Linux: `~/.scid<version>` (for example `~/.scid5.1`)

Older installations may also have the legacy layout: on Windows the `config`,
`data`, `log` and `engines` folders next to the executable (for example
`C:\Program Files\scidCommunity\bin`, or `%LOCALAPPDATA%\Programs\scidCommunity\bin`
for a per-user install), and on macOS `~/.scid<version>`. Startup copies those
folders into the current location when it is missing and leaves the legacy
folders in place, so old settings and credentials can return on the next launch
unless you delete both locations.

Inside it:

- `config\options.dat` — application settings and, when you have entered them,
  your stored credentials: Lichess API tokens for game import, Opening Explorer
  and Puzzles; API keys for the AI coach providers; and FICS, ICCF and LSS
  usernames and passwords. Other files in `config\` hold engine definitions,
  recent files, search history, bookmarks, report layouts and similar
  preferences.
- `lichess_study\token.txt` — the Lichess token used to publish/download
  studies (and `extra.txt`, studies you added by link).
- `woodpecker\token.txt` — the Lichess token used by the Woodpecker trainer.
  Woodpecker set folders hold your downloaded exercises and results.
- `log\` — temporary HTML report previews (player/opening reports) and the
  CSS/bitmaps copied next to them.
- `update.dat` — the last update-check time and last-notified version.
- `data\`, `engines\`, downloaded books, databases and studies — saved where
  the application or you put them. The databases and PGN files you open remain
  exactly where you keep them.

Temporary files created while downloading or importing (for example a Lichess
game download or a study upload) are removed after use where the application
can, or remain in your system temporary folder until the operating system
cleans it. The application keeps no separate diagnostic or usage log.

The optional **scid-web** browser interface stores interface preferences
(theme, layout, game-list columns, electronic-board settings) in your browser's
`localStorage` for its local address, and temporary session state (including
an electronic-board address you enter) in `sessionStorage`. Its per-session
authentication token exists only in the served page. The web interface has no
analytics or external tracking.

## Retention and deletion

scidCommunity has no online account to close and keeps no copy of your data on
a server. Local data is retained until you delete it; nothing expires
automatically.

- **Credentials:** close scidCommunity first. With **Options → Auto-Save Options
  on Exit** enabled (the default), the application rewrites `options.dat` from
  memory when it exits. Then clear the token or API key in the dialog where you
  entered it and save, or delete `config\options.dat` **and** both
  `lichess_study\token.txt` and `woodpecker\token.txt` (deleting only
  `options.dat` leaves the two token files; deleting only one token file leaves
  the others), or delete the whole configuration directory. On Windows the
  uninstaller removes the program files but leaves `%APPDATA%\scidCommunity`
  (your settings, engines and data) in place — delete that folder yourself if
  you want the local data gone. On other platforms, remove the configuration
  directory listed above. If the legacy folders listed above exist, remove them
  too, or startup can copy their settings and credentials back on the next
  launch.
- **Databases and games:** delete the files you no longer want; scidCommunity
  only changes the files you open and save.
- **Revoking access:** delete the token in the Lichess account settings, or
  delete the API key in your model provider's settings. Deleting the local copy
  is not enough to invalidate a credential the service still accepts.
- **Web interface:** clear the site data for `http://127.0.0.1:8780` in your
  browser to remove its `localStorage` preferences.
- **Third-party services:** data you sent them (games published to Lichess,
  study content, LLM prompts, correspondence moves, download requests) is
  retained by those services under their own policies; delete or manage it
  through your account settings with them.

## Your choices and controls

- scidCommunity works offline for local database, engine and analysis
  features. Nothing is sent to a third party unless you use a network feature;
  the daily update check is automatic, and Lichess cloud evaluation is contacted
  by default by the Engine window's Stored Evaluations pane (when the position
  is not stored), by Game Review's Cloud pre-pass, and by Opening Builder's
  cloud evaluation option.
- **Cloud pre-pass:** Game Review sends reviewed positions to Lichess cloud
  evaluation by default. Turn off **Cloud pre-pass** in the Engine window's
  **Config** panel (the **Config** button beside the engine controls) to keep a
  review local; this is separate from the AI coach setting.
- **Cloud evaluation lookups:** the Engine window's Stored Evaluations pane has
  no separate switch — close the Engine window (or block the application's
  network access) to stop those requests. Opening Builder's **Lichess cloud
  evaluation** checkbox can be cleared to build without cloud evaluations.
- You decide whether to enter a Lichess token, FICS/ICCF/LSS credentials or an
  LLM API key. You can clear any of them in its dialog or by deleting the local
  files, and you can revoke tokens at Lichess or your model provider at any
  time. Public features (Chess.com import, tablebase, Lichess cloud evaluation,
  broadcasts, chess.com/Lichess analysis upload) work without any account.
- AI commentary is off until you choose a provider. You may choose a local
  provider to keep prompts on your machine, and you can cancel a request while
  it is running.
- The update check can be avoided by blocking the application's network access;
  all local features continue to work.

## Security

- Requests to fixed internet services use HTTPS/TLS through the bundled or
  system curl, Tcl's TLS support or Windows PowerShell, so data in transit is
  encrypted between your computer and the service. There are deliberate
  exceptions: the FICS connection uses the chess server's plain TCP protocol
  (the optional timeseal helper is a timing protocol, not transport encryption);
  a model endpoint on loopback (`localhost`/`127.0.0.1`) may use plain HTTP; and
  a user-configured model endpoint that is not HTTPS is contacted without
  encryption unless an API key would be sent: the app refuses to send an API
  key over plain HTTP to a non-loopback host. A keyless OpenAI-compatible
  endpoint or a local Ollama-style endpoint set to a non-loopback `http://` URL
  can therefore receive prompts unencrypted. Use HTTPS or loopback for any
  model endpoint you do not trust, and do not reuse an important password on
  FICS.
- Credentials are sent only to the service they belong to: Lichess tokens to
  Lichess hosts, model keys to the selected model provider, and FICS/ICCF/LSS
  passwords to their chess servers. They are not written to application logs
  and are masked in password/token fields in the interface.
- Locally, credentials are stored in ordinary user-profile files as described
  above. On Unix-like systems the application requests owner-only (`0600`)
  permissions where the platform supports them; on Windows the files inherit
  the access protection of your user profile. The application does not add a
  separate encryption layer to these files, so protect your OS account and
  treat a backup, synced profile or copy of that folder as containing your
  credentials. Use tokens with only the scopes you need, and revoke any token
  you think was exposed.
- The **scid-web** interface listens on `127.0.0.1` by default, checks the
  `Host`/`Origin` headers and requires a per-session token for its API, so
  other web pages cannot drive it and other machines cannot reach it unless you
  expose it. If you deliberately serve it beyond loopback (for example to a
  tablet or over Tailscale), put it behind an authenticated HTTPS reverse proxy
  and keep access restricted to your network. Browser connections to an
  electronic chess board go only to the board address you enter.
- Report a security concern or a mistake in this policy through the project's
  issue tracker.

## Changes to this policy

This policy is part of the scidCommunity repository. When the application's
data practices change, this file will be updated with a new date; the repository
history shows every revision. The published policy is the current
[PRIVACY.md](https://github.com/whelanh/scidCommunity/blob/github/PRIVACY.md).

## Contact

Questions about this policy can be raised at
<https://github.com/whelanh/scidCommunity/issues>.
