# The engine window's review buttons

The engine window used to carry one **Game Comment** button that opened the
batch annotator. It now carries two review icons over one engine pass, a settings
icon, and a stop icon that appears only while a pass runs. The pass itself is
`::reviewdriver` (`tcl/tools/review_driver.tcl`),
the decisions behind the buttons are `::reviewui` (`tcl/tools/review_ui.tcl`),
and a review writes into the open game: `::reviewdriver::run` searches the
positions, turns the replies into verdicts and calls `::review::writeMove`, so the
moves come back labelled with `[%eval]` and variations.

```
[review]  [comment]  [settings]   Reviewing position 3 of 42   [stop while running]
```

The review controls are icon-only, like the rest of the engine toolbar; hovering
one shows its label. Both action buttons are disabled unless there is a game with
moves and an engine; Move Comment additionally needs a move under the cursor (the
start position has none, the last move does), and both are disabled while a pass
runs, which is what the stop icon is for.

## Game Review — the line the cursor is on

The Game List's **Batch annotate** uses this same writer over its parallel
engine pool, with these settings, so a batch of games gets what pressing Game
Review on each game's main line would have written. Its dialog only chooses the
engine and the number of instances; it does not follow a cursor or a variation. **Rapid annotate** (Ctrl+Shift+A) uses the writer too, from
the best line the score graph has already collected.

Press **Game Review** and the pass searches every position of the line the
cursor is on at the review's depth, showing `Reviewing position n of m` in the
button bar, and then writes the verdicts into the game: the label word the
Labels tab's boxes allow and a `[%eval]` on each judged move's comment, the move
mark the label implies (`??`, `?`,
`?!`, `!`, `!!`, or none for best/excellent/good/book), a position assessment
(`=`, `+=`, `+/-`, `+-`, `+--` and the Black half `=+`, `-/+`, `-+`, `--+`), a
`D` diagram marker on the move before each mistake and blunder when the Diagram
setting is on (a verdict on the first move has no move before it, so no
diagram), and at each mistake, blunder and missed win the engine's preferred
move as a variation, up to `var_lines` of them. When **Find opening errors** is
on, the pass also appends the `opBlunder <move> (<side>)` entry to the game's
Annotator tag at the move where the opening book ended, provided that move is
inside the **Opening moves** window. When **Mark tactical exercises** is on, it
writes the classic `T` game flag and the `****D<difficulty> <before>-><after>`
comment through `::reviewannotate::markExercise`. Both switches are off until
Review Settings saves them on. A best, excellent or good move gets no variation:
the only line left to show would be the second-best move, which is not an
improvement.

**The move mark and the diagram are unconditional.** The move mark is written
whenever the verdict carries one, whatever the Labels tab says; the boxes only
choose which word is written. A move that already carries a move mark is
replaced by the review's when **Replace conflicting marks and assessments** is
on (the default — a manual `?!` on a move the review calls a blunder becomes
`??`) and keeps its own when it is off; the same symbol already there is no
conflict, and a move with none is written either way.

**The position assessment is decoupled from the move mark and written on
change.** The pass starts from the equal band (`=`) as the last assessment; it
computes each scored move's band from the `[%eval]` the verdict carries and
writes the band only where it differs from the last one written. Nothing is
written while the band stays equal, so the first assessment appears at the move
that first tips the balance; afterwards a new assessment appears only at the
move where the band changes — including back to `=` when the game returns to
equal. A quiet move can carry an assessment, and a marked move may carry none.
An assessment already on a move is replaced by the band's symbol when
**Replace conflicting marks and assessments** is on and kept when it is off —
`~` and `~=` are position assessments too, so the option treats them alike.
Move Comment is the single-move case of the same rule: it writes the after-move
band iff it differs from the band of the position before the move, on the main
line and inside a variation alike. A line review applies the policy over the
line's scored moves. An assessment that cannot land — the diagram took the
move-before's last mark, the option kept an assessment already on the move, the
move was full, or the verdict comment refused — leaves the band pending, so the
next scored move writes it.

**No wholesale clearing.** A re-review writes only what the new pass has to
say: `writeMove` strips its comment tokens and writes the new word and
`[%eval]`, and nothing is removed from any move the pass writes nothing on — an
old mark, assessment or diagram stays. A move whose verdict flips to a
mark-less label keeps its old move mark unless the new verdict writes a
conflicting mark and the option is on. `hasVerdict` (a label word in the
comment) is unchanged. The user's prose and any mark the review does not
conflict with are left alone.

Game Review writes a move's marks in one order, most important first — the `D`
diagram, the move mark, the assessment, then the exercise flag — so a move that
arrives already full (Scid holds seven) loses the last mark it asked for rather
than the one the rest of the verdict was planned around. What did not fit is
reported as a warning beside the pass, never as a failed move: the label, the
`[%eval]` and the variations are in the game either way.
The board is back where the user left it when the pass ends.

**The Labels tab chooses the words.** Eleven checkboxes — Best, Excellent,
Good, Inaccuracy, Mistake, Blunder, Brilliant, Great, Missed chance, Forced,
Book — all on by default, govern the words written by `::review::commentText`:
Game Review, the batch annotator and the single-move **Move Comment** alike.
The review still computes the full ladder label; a box off hides only the word,
and the chain falls back: Brilliant, Great and Forced to Best; Missed chance to
its base ladder grade (Inaccuracy, Mistake or Blunder, whichever
`::movelabels::label` gave before `refine` returned `miss` — the base grade
travels in the verdict record); Book has no fallback. If none of the chain's
boxes is ticked no word is written. The `[%eval]` always stays, because
`::seed::score` reads the first one it finds and the evaluation graph depends on
it, and a move whose word and evaluation are both empty gets no text at all,
so the reader's prose and any coach line stay exactly as they were. A re-review
strips the old word in the current language and in English whatever the boxes
now say, so turning one off takes its word away and turning it back on replaces
the verdict rather than stacking a second; a verdict written under a language
this session never loaded is left alone rather than guessed at, as
`labelWords` says.

**The line the cursor is on.** On the main line the press is what it always was:
`::review::mainLineMap` of `sc_game UCI_mainLine`, the whole game, the report,
the Annotator tag, the opening marks and the coach as before. Inside a variation
it reviews that line instead — `::review::currentLineMap` walks the main line to
the branch, then the variation the cursor stands in, and any variation inside it,
to that line's last move, and the pass is one mini-batch over that one map: one
map, one pass, one progress job (`::reviewdriver::run -line <map>`). The judged
set is the line's unlabelled nodes, so a partly reviewed line is finished node by
node and a fully labelled one is reviewed again on the next press. A variation
line writes the moves only — comment, `[%eval]`, NAG, assessment, diagram and the
alternatives it keeps as variations. The report, the Annotator tag, the opening
mark, the tactical-exercise flag and the coach's prose are whole-game artifacts:
a review of a variation writes none of them, which is the `report 0` /
`coach 0` a line pass is started with.

The positions come from `::reviewdriver::planPositions` over the snapshot the map
takes of the line — `::review::mainLineMap` on the main line,
`::review::currentLineMap` inside a variation — so:

- the board is never moved to build a position, and the pass is unaffected by
  where the user has scrolled to;
- the reference position for each judged move is searched, plus the position
  after it, so a move can still be judged when it is not one of the engine's
  lines;
- a null move appears as a fresh `position … moves` header in that snapshot and
  does not shift the plies after it;
- a position the snapshot cannot name is dropped rather than sent as an empty
  `position`.

**The opening book.** Game Review reads book #1 — the book loaded in the Book
window's first slot, or the book configured as #1 when none is open — and asks
`::review::bookEnd` how many moves of the game followed it. Those moves are
written `[Book]`, with no `[%eval]` and no variation, because there was no search
behind either; the early book positions are not searched either. The move that
leaves the book and everything after it is judged normally.
`::review::skip_book` (default on) turns this off; it has no row in Review
Settings yet. A review of a variation line passes `bookEnd 0` and ignores
`-bookEnd` altogether: the book is a main-line concept, so every node of the
line is judged, and a prefix node already written `[Book]` counts as labelled.
Move Comment ignores the book: it judges the move it was asked
about, whichever opening it belongs to.

**Lines, depth and the time cap are the engine preset's.** They are not settings
of the review dialog: `::review::effective` reads them from the preset the pass
runs on — its `UCIoptions` `MultiPV` and its `Limits` — so the window's own
searches and every pass ask the same engine for the same numbers, and a number
the dialog shows cannot disagree with the number searched. `MultiPV` is floored
at 2 (a verdict without a second line cannot tell a mistake from the only move
available) and capped at 5, the widest the review's own controls go; a preset
that states no `MultiPV` at all is not asking for one line — the review's stored
Lines value (from before that setting moved to the preset) is used, and 2 only
when there is none; `Hash` is the preset's, capped at
`::review::MAX_PASS_HASH` because the pass is a second engine process beside the
window's own; `Threads` is one, whatever the preset states — and a preset that states none keeps stating none, the engine's own default. The Cloud pre-pass switch is the preset's too:
`::review::effective` hands the pass the config's own answer, or the built-in
default (on) for a config that says nothing.

**What a pass searches when the preset states nothing.** A preset with no
`Limits.depth` would be `go infinite`, so `::review::REVIEW_DEPTH` (18) is what
an unconfigured preset gets — one answer for every caller, and still not a
setting. A preset that states no `Limits.movetime` gets no time cap. The two
numbers reach the engine in one `go depth N movetime M` built by
`::enginelimits::goLimits`, the same helper the engine window's own search uses,
and `::review::passLimits` is the one place the pair is resolved.

**Under a time cap the depth is not a floor.** The engine stops at whichever
comes first, so a capped pass can finish shallower than the preset's depth, and a
verdict then rests on the shallower search. That is the trade the cap asks for.

**One owner, one surface.** Lines, depth and the time cap change where the preset
is: `MultiPV` in the engine window's own controls and the preset's `Limits` in
Configure Engines. Review Settings shows what the pass will use in one read-only
note under its fields — `Threads 1/8, Hash 256 MB, Lines 3, Depth 18 (from engine
preset)` — and has no row that could override it. Every pass (Game Review, Move
Comment, Batch annotate, rapid annotate) reads the same `::review::effective`.

**A bound never displaces a verdict.** A capped search can report a MultiPV slot
as `lowerbound`/`upperbound` at the depth it had reached and only then finish the
line. `::reviewdriver::collect` keeps one line per slot by ranking a `cp`/`mate`
score above a bound before depth, because `::reviewdriver::lineScore` refuses a
bound: the deepest-line rule would have let the bound hold the slot (the exact line
at the same depth is "not deeper") or overwrite an exact line already in hand, and
the ply would have been written with no verdict at all.

The pass runs on its own engine connection (id 20), so it never restarts the
search the user is watching in an engine window.

**Cancel** stops the pass: no further position is started, the engine is closed
and nothing is written.

## Move Comment — the move you are on

Press **Move Comment** to judge the move highlighted in the game: the one that
led to the position on the board, not the next move. The label and `[%eval]` are
written after that move; a diagram (`D`), when the move earns one, is placed
before it. It searches two positions, the one before the move and the one after
it, because a verdict needs both scores: what the move was worth, and what it
brought.

When it may start is `::review::moveCommentPlan`:

- with `move_comment_wait` on (the default) the comment has to be the one a
  review would have written, so a shallower analysis is not good enough: the pass
  searches at the review's depth instead. That depth is the *effective* one
  (`::review::effective`) — the engine preset's `Limits.depth`, or
  `::review::REVIEW_DEPTH` when the preset states none — so a review and a
  one-move comment of the same position cannot disagree at two depths;
- with `move_comment_wait` off, whatever the window's own analysis has already
  reached is good enough and is the depth searched — the depth shown in the bar's
  depth box is the depth used.

The analysis depth is read for the position before the move — ply `here - 1` in
the window's depth map, the one the Autorun pass fills in — because that is the
position the pass searches first. A position that has not been analysed yet has
no entry, and that is "nothing yet", not "depth 0".

The wait is **depth-based even when the pass is capped**: `movetime` bounds the
pass, not what a comment has to reach. A capped comment therefore writes the
verdict the capped search actually produced — shallower than the preset's depth if
the cap bit — instead of waiting for a depth the cap will never allow.

## What's the threat? — the position, asked of the engine

**What's the threat?** asks the engine what the side to move is threatening in
the position on the board and writes the answer into the comment of the move the
reader is on. It is the threat button
beside **Move Comment** in the engine window (the window's own preset is the one
it searches with), the **What's the threat?** entry in the **Tools** menu (that
one takes the first engine window's preset, or the first configured preset), and
the `<menu>What's the threat?</menu>` help page under **W**.

The answer comes from the position, not from a model:

- one short search on a connection of its own — `::engineNoWin` opens it, one
  `Go` asks for `position fen …` with `MultiPV 1`, depth 14 and the preset's time
  cap as the ceiling. The connection is given the review pass's thread and hash
  budget, not the preset's full reservation: it is a second engine process. A
  `NewGame` carries the game's variant before the `Go`, so a Chess960 position is
  not searched as orthodox. It does not borrow an engine window's engine and
  does not touch the review pass's connection: a probe and a review can be alive
  at the same time;
- the connection is **closed in the reply that delivered the move**, not one
  event turn later. That is the path #422 item 1 fixed (#423): `::engine::reply`
  captures its channel before it runs a callback and stops when the callback has
  closed it, so a one-shot connection can close where the answer arrives. A
  timer (30 s, or the preset's time cap plus 15 s when that is longer) and a
  disconnect close it the same way, and the job is cleared
  before the close, so exactly one close happens;
- the move is named in **SAN** (`sc_pos coordToSAN`, the same command
  `::facts::mateInOne` uses) and described in words from `::facts` — the
  vocabulary a move comment is written in. The clauses that reach the answer are
  the ones that describe a threat: `threatens …`, `wins …`, `attacks …`, check
  and mate. Escaping danger, protecting a piece and castling are about the
  mover's own position and are left out;
- a quiet best move is **not** called a threat: `::reviewthreat::forcing` decides,
  and the answer then says the side to move has no immediate threat and gives the
  strongest move instead. An engine that answers `0000` or `(none)` gets
  "nothing forcing here: no move wins material or gives check";
- the probe writes **one line into the comment of the move the reader is on** —
  `[Coach] Threat: <facts>`, the same one-line tagged shape the coach layer
  writes, so `::reviewcoach::strip` takes it whole. The reader's own note is kept
  where it was: the block is appended, and a re-press **replaces** the probe's
  line rather than stacking a second one. The marker is the probe's own, so the
  coach's `[Coach] …` note on the same move is never deleted. The press writes no
  NAG and no variation, and it does not move the board: the write is FEN-checked
  against the position the search was made on, the game number is checked too, and
  the cursor is put back with `::review::cursorRestore`. The comment and PGN
  windows are refreshed after the write;
- a refusal is what the message box is for: no engine configured, no position,
  a board at the start of the line (there is no move to comment on), and a probe
  that is already running. None of them writes anything, and neither does a game
  that changed while the search ran — that one is reported rather than written
  onto a move the answer was never about.

Prose is an enrichment over those facts and can be absent. One sentence is asked
of the review's own queue (`::reviewprose::run`), one item with no token cap
(the sentence's length is asked for in the prompt), keyed by
the move, so the press returns immediately and the sentence is added to the
facts line when it arrives. With no provider, a queue that is already busy, a
failed request or a cancelled run the facts line is exactly what was written and
nothing is shown. That is a supported state, not a degraded one: `tests/tcl/review_threat.tcl`
asserts the comment after each of those.

A move the board refuses (the engine named something illegal in this position)
is reported as a failure rather than turned into facts from a position the engine
did not mean.

## Review Settings

**Review Settings** is a window with three tabs: **Review** opens the review's
rows (the last is the verifier engine), **Labels** holds one checkbox per
verdict word, and **Coach** holds the coach's model configuration (see "The
coach's prose" below). Lines, depth and the time cap are not among the Review
rows: they are the engine preset's, and the note under the fields says which
numbers the pass will use. The window remembers where and at what size it was
left, clamped to the screen, and holds no grab. It is one window across every
engine window: opening Review Settings from another engine window raises the
existing dialog rather than building a second editor over the shared settings.

One OK/Cancel row serves all three tabs: OK checks the coach fields, applies the
review rows and the label boxes, and writes the options file, staying open with
the reason on its own line if anything is refused; Cancel closes and puts the
review and coach values back as they were when the window opened, so neither
tab's edit is kept.

| Row | Setting | Range |
| --- | --- | --- |
| Variations to write | `var_lines` | 0–5; never more than the preset's `MultiPV` (default 1) |
| Variation margin (cp) | `var_cp` | 0–500 |
| Replace conflicting marks and assessments | `replace_marks` | 0–1 (default 1) |
| Wait for the review depth | `move_comment_wait` | 0–1 |
| Diagram | `diagram` | 0–1 |
| Find opening errors | `opening_errors` | 0–1 |
| Opening moves | `opening_window` | 10–20 (default 12) |
| Mark tactical exercises | `tactical_exercises` | 0–1 |
| Coach prose | `coach` | 0–1 |
| Verifier engine | `verifier` | `Off (no verification)`, or the name of an engine preset |

The **Labels** tab holds one checkbox per word the review may write — in ladder
order **Best**, **Excellent**, **Good**, **Inaccuracy**, **Mistake**,
**Blunder**, **Brilliant**, **Great**, **Missed chance**, **Forced**, **Book**
(`write_best`, `write_excellent`, `write_good`, `write_inaccuracy`,
`write_mistake`, `write_blunder`, `write_brilliant`, `write_great`,
`write_miss`, `write_forced`, `write_book`), all on by default — each with a
muted one-line description beside it, and an intro line saying that the boxes
choose only the words in the move comments; `[%eval]` is always written and the
board marks are not changed. A label whose box is off falls back to the next
word in its chain (Brilliant/Great/Forced → Best, Missed chance → its base
grade) and writes no word when none is ticked; Book has no fallback. The two
group switches `good_labels` and `book_labels` were replaced by these eleven.

**Replace conflicting marks and assessments** (`replace_marks`, default on):
when the review is about to write a move mark or an assessment on a move that
already carries one of that kind, it replaces that symbol with the review's
when on, and leaves the existing symbol and writes nothing for that mark or
assessment when off. The same symbol already there is no conflict; a move with
none is written either way. The comment word and `[%eval]` are not governed by
the option: they are always rewritten as before. A re-review no longer clears
marks or assessments wholesale: a move the pass writes nothing on keeps what it
had.

The **Cloud pre-pass** switch is not here: it belongs to the engine configuration,
where a 100 ms browsing preset can leave it off and a depth-18 verdict preset can
keep it on. It is drawn in the engine options panel beside Threads and MultiPV
(`cloud_eval` in the config's option list; `::review::engineDefaults` reads it,
`::review::effective` resolves it config-over-default, and the built-in default is
on). An `engines.dat` that says nothing about it needs no migration; a global
`cloud_eval` saved by an older version is dropped, and the per-config default (on)
governs from then on.

What the pass will spend is shown on one read-only note under the fields, from
`::review::effective`: `Threads 1/8, Hash 256 MB, Lines 3, Depth 18 (from engine
preset)`. The figures are already the pass's share — one thread wherever the
preset states a Threads value, and Hash capped at `::review::MAX_PASS_HASH` — so
the note never promises a preset's full reservation to a second process; the depth is the preset's
`Limits.depth`, or `::review::REVIEW_DEPTH` when the preset states none. Change
any of them in the engine window's own controls (Lines) or in the preset's Limits
in Configure Engines, and the note follows the next time the dialog opens.

A variation is written only where the verdict says a better move existed —
`mistake`, `blunder` and `miss` — so the default of 1 gives a game a handful of
lines at exactly the moves the review complains about, not one after every move.
An inaccuracy is deliberately excluded: the gain is small and the lines would
outnumber the interesting ones. The variation is the engine's best line, so it
is the move that should have been played.

A variation already in the game is never removed by a later pass: it cannot be
told from one the user inserted, so the write phase dedupes by first move and
adds what its current verdict wants. A move that was a mistake last run and is
best now therefore keeps the line it had.

`var_cp` is a noise filter, not a quality floor: a line is written when it is
strictly less than `var_cp` centipawns behind the best line, and **0 means no
filter at all**. A margin of 2 therefore keeps only lines less than 2 cp behind
the best — usually none, because MultiPV's alternatives are further behind than
that. To see variations, leave the margin at 0 or set it well above the gap the
engine reports between its lines.

Every row is stored through `::review::setValue`, which owns the rules. A value
it refuses is reported in the dialog and the dialog stays open, so the rest of
the edit is not lost; nothing is clamped behind the user's back. `var_lines` is
capped by `mpv`, so its box follows `mpv` rather than offering a number the
setter would reject.

The rows are ordinary options (`::reviewopt(mpv)` and so on, registered
with `options.store`), so they are written to the options file with the rest of
the user's preferences and read back at the next start. A value in a hand-edited
options file is clamped to the same range before it is used: the file must not be
able to decide that a pass searches at depth 0, or never gets a search at all.
The verifier is the one row that is not a number: it stores an engine preset's
name, `""` or absent meaning Off. A hand-edited options file naming a preset that
`engines.dat` does not have reads as Off at the point of use rather than stopping
the session, and the dialog refuses to store such a name in the first place.

### Verifier engine — the second opinion on Brilliant and Great

`Verifier engine` names a **second** engine, not the one the pass searched with:
a label re-confirmed by the engine that produced it proves nothing. If the
selected preset is the same as the engine that produced the labels - including a
duplicate preset with the same executable and arguments - the run writes them
unverified rather than let that engine confirm itself. When it names a different
engine, every move the pass would label `brilliant` or `great` is re-searched on
that engine before anything is written, under the pass's own depth and its own
time cap — a capped review stays capped in its second opinion too. If the second
engine prefers a different move, or a Great move's measured gap to its own
second line is below the ladder's threshold, the move is written `best` instead:
the next label down, with no new vocabulary and no "unverified" state. Nothing else is re-searched, and a
correction can only ever move a label **down** — the verifier cannot promote a
move whatever it answers.

It is **Off** by default, and Off is exactly the behaviour before this row
existed. A verifier that cannot start, cannot be opened, or answers nothing
usable leaves every label exactly as the search produced it: a skipped second
opinion, never a failed review, and never an upgrade on absent evidence.

The search runs on the driver's own connection (engine id 20) through the pass's
per-position queue, never on an engine window's connection and never on the
caller's thread with a `vwait`. It happens after the pass has finished and
before the write, so **Cancel** during it still writes nothing and puts the
reader back where the pass found them. The verifier starts one event turn after
the pass's reply, once that pass's connection has been closed: reopening the same
engine id while the old reply is still on the stack would hand the old reader the
new connection's handshake. When two callers want that connection at
once — the batch annotator finishing a second game while the first game's second
opinion is still running — the later search waits its turn on it: it is neither
skipped (which would write a label nobody verified) nor allowed to take the
connection from the search in flight. Cancelling a batch drops its pending
verification: the search may still finish, but an answer that arrives late is not
written. Book still wins: a move
inside the opening is theory and is not re-searched (a ply the reader named for
Move Comment is, because they asked about that move).

Because the seam is `::reviewdriver::verified` — one shared transform each writer
calls immediately before it writes — the batch annotator and Rapid Annotate get
the same second opinion from the same Review Settings as a single game review
does; neither can bypass it.

**Threads and Hash are not in this dialog.** They are properties of the engine
preset — the whole point of the preset work in #382 — and are set from the
window's own controls. The dialog shows what the pass will take from them,
read-only, under the rows, as `Threads 1/8, Hash 256 MB (from engine preset)`.
A second place to set them is a second place to get them wrong, and the window's
own controls already write the preset.

The pass runs on one thread wherever the preset states a Threads value — a preset
that states none keeps the engine's own default — and it is capped at 2048 MB of
hash (`::review::MAX_PASS_HASH`), with a preset asking for a smaller table keeping
it. The reason is that the pass is a *second* engine process:
the preset's reservation is allocated a second time beside the window's own
engine. A preset of Threads 64 / Hash 110000 MB on a 128 GB machine therefore
means two ~107 GB searches, the kernel swaps for its life, and systemd-oomd kills
the whole application when the second engine's table fills in. A batch of
short, fixed-depth searches cannot use a table that size anyway.

## Where a review's evaluations come from

A position's evaluation is either the pass's own search or a **Lichess cloud
evaluation**, and which one is decided per position by `::reviewcloud`
(`tcl/tools/review_cloud.tcl`). The cloud is a *stored-evaluation lookup* — one
`GET /api/cloud-eval?fen=…&multiPv=…&variant=…`, answered from Lichess's cache
with a depth and a list of lines, or a 404 when it holds nothing for the FEN —
not an engine request. `::lichess_eval` is the transport, so the review and the
eval window use one client and one endpoint.

Let `D` be the effective depth bound and `T` the effective time bound, both from
`::review::passLimits`; `C` the cloud evaluation's depth and `L` the depth the
local search actually reached.

| Bounds | The cloud is adopted when | Otherwise |
| --- | --- | --- |
| `T = 0` | `C >= D` — the local search is not run at all | search locally to `D` |
| `T > 0` | `C > L` — the deeper evaluation wins, and the local search runs beside the query | local; a tie goes to the local engine |

The depth-only rule is a comparison against the depth the user asked for, so the
cloud can only ever *raise* the quality of a review. Under a time cap the local
depth is unknowable until the search ends, so the query runs concurrently and
the answer is held for the comparison; this is what makes `D > C > L` resolve to
the cloud — the time cap cut the local search below both.

**With `T > 0` and `D > 0`, a reply *deeper than* `D` stops the local search** — `D`
caps that search, so nothing it can reach is past the reply. A reply equal to `D`
does not: the search can still reach `D`, and the tie is the local engine's, so the
reply is held and compared when the search ends, exactly as one under the bound
is. Either way the outcome is the one the comparison at completion would reach,
which is the same evaluation, only sooner — and never depends on whether the reply
landed before or after the search ended.

**The run is never extended for the cloud.** A reply that has not landed when the
local search completes is not waited for, with no grace period: the local result
is adopted and the pass moves on.

What the cloud's answer is turned into before any comparison:

- **score**: the cloud is always White-relative, the pass's lines are the mover's
  (the side to move at the searched position), so a Black-to-move position's
  score is negated;
- **mate**: the cloud's mate distance is White's; it becomes the mover's and then
  the app's own mate encoding (`::movelabels::mateToCp`), exactly as a local
  engine line's is;
- **depth**: the reply's depth is the depth of the evaluation — the primary line's,
  never the deepest of the lines;
- **lines**: the reply must carry at least `::review::mpv` lines. `great` and
  `brilliant` are decided against the alternatives, so a MultiPV-1 reply is a
  different answer rather than a shortcut, and a short reply means "search
  locally".

The cache is keyed by the **evaluation-relevant FEN** — placement, side to move,
castling rights, en-passant square. The halfmove and fullmove counters cannot
change an evaluation, so they are dropped and two positions that differ only in
them share one entry. A FEN Lichess holds nothing for is cached too, so a repeated
position is not asked twice.

Cloud failure, no network, a malformed reply or too few lines all fall back to the
local search. A **transport failure** — no reply at all: a refused connection, an
unresolvable host, a timeout (curl's status `000`) — stops the pass asking rather
than paying the same wait at every position; it is not cached as "nothing stored",
because a position Lichess holds nothing for (a 404 answering with an error body)
*is* remembered and only that one is. It ends the cloud for the pass that saw it,
not for the session: the next cloud-enabled pass starts asking again
(`::reviewcloud::newPass`, called by `::reviewdriver::start`), so one rate limit or
one offline start does not disable the pre-pass for the rest of the session while
the setting still shows it on. The cache is kept across passes. A local failure —
the engine going away — falls back to a cloud evaluation if one is held, and the
position's source is published with the result it produced.

**A reply that never comes cannot hang the pass.** A depth-only pass waits for the
lookup before it searches anything, so a transport that reports nothing would
leave the review on its first position for ever — which is what a Windows Tcl does
when the program it was handed will not start (a channel, no error, no readable
event). `::reviewdriver::cloudDeadline` bounds that wait (15 s, longer than curl's
own 10 s cap); when it passes the position is searched locally, the cloud is done
with for the run (`::reviewcloud::giveUp`, counted in the status as
`cloudTimeouts`), and the pass moves on. The transport also resolves curl with
`auto_execok` before opening the pipe, so a machine without it takes the Tcl
`http` fallback instead of opening a pipe that can never answer.

The chosen **source and depth** are recorded per position in the run's status
(`::reviewdriver::status` → `sources`, ply → `{source cloud|local depth N}`), so a
report or a future UI can say where a verdict came from. Nothing else changes: the
results dict the writer reads is the same shape either way.

**The rule is the same for the main line and for a variation.** Adoption is a
property of the evaluation, not of the search path, and the decision sits where
every position's evaluation is decided (`::reviewdriver::next`), so a `-line` pass
gets it too.

**The verifier never re-uses a cloud value.** A pre-pass evaluation that beat the
configured depth was already adopted where it belonged; the verifier's whole
purpose is an independent second opinion, which a reused value is not. Its pass
therefore starts with the pre-pass off (`::reviewverify::begin` passes `cloud 0`
to `::reviewdriver::start`), searches its own positions on its own engine, and
only ever moves a label down.

The **Cloud pre-pass** switch on the engine configuration (the engine options
panel, `cloud_eval` in the preset's option list, on unless that preset says
otherwise) turns all of this off: with it off the pass asks Lichess nothing at all
and searches every position locally, exactly as before.

**What the engine window already asked is not asked again.** The window queries
the same endpoint for the same positions and keeps the answers in
`::stored_eval` (its Stored Evaluations pane), and the pre-pass reads that record
before it queries: `::reviewcloud::held` looks the position up through
`::stored_eval::find` and adopts it when the record carries the lines the pass
needs. Only a record that can serve the verdict is taken — a MultiPV-1 entry
cannot answer a pass that needs the alternatives, so that position is queried as
usual. A review of a game the window has looked at therefore costs no network
traffic for the positions the window answered.

ChessDB is **not** a second provider: there is no client for it in this tree, and a
second provider would double the normalisation and failure surface for no gain
over one stored evaluation. It is a possible follow-up, not a setting.

## How a review is written, and what Cancel does

`::reviewdriver::run` is plan → search → verdicts → **verify** → write, and the
write phase runs only after the whole search has finished: `::review::writeMove` is
called per move with the label, the `[%eval]` and the engine's lines, and the
game's own move is never inserted as a variation of itself. The verification step
is the pass described above, and it is the same step whether the caller is this
pass, the batch annotator or Rapid Annotate: each writer calls
`::reviewdriver::verified` immediately before it writes. When the second engine
answered, the label in the game is the label it agreed with; with verification
Off, unavailable, or answering nothing usable, the search's own label is written.
The status line is `::reviewdriver`'s own state read through
`::reviewui::statusText` — the window keeps no token of its own.

**Cancel** stops the pass before the write phase, so nothing is written at all —
including while the verifier is searching, which counts as part of the run.
That keeps the search and the write apart for the reason they always were:
writing mid-pass re-enters the engine window from an open engine, which makes the
main-line snapshot non-authoritative.

Every way a run ends — finished, failed, or cancelled at any of the three points
Cancel can land (the search, the verifier wait, the verification in flight) —
goes through `::reviewdriver::endRun`: the progress job is closed, the cursor
comes back when the game is still the pass's, the board is told the game changed,
and the caller's completion hook fires. That board notice is the app's one signal
into `::enginewin::reviewRefreshAll`, so it is also what hands the engine window
back when the pane's Cancel stops a review: the status line empties and the Cancel
button goes disabled in that same turn, and a new review can be started from the
window. A finished run announces exactly once — the write phase does not send a
notice of its own.

An engine variation carries the engine's name and the line's score as a plain
comment on its **first move** (`Stockfish 16 [%eval +0.85]`), so a variation the
reader adds later can be told from the engine's and the reader can see how much
better the line was than the move played. The score is White's view, the same as
the played move's `[%eval]`. A re-review that meets a variation it wrote before
(same first move, comment naming the engine or carrying an `[%eval]`) does not
insert it again but replaces its score; a reader's own variation with the same
first move is left alone. The engine window's **Add all lines** does the same for
every PV line it exports, with the depth in the token (`[%eval +0.85,24]`), and
does not add a line whose moves are already there. A whole-game review also appends that name to the game's
`Annotator` tag, with the limits the pass actually ran with
(`Stockfish 16 (depth 22 · movetime 5000 ms)`; a pass with no time ceiling
records none: `Stockfish 16 (depth 22)`), and when coach prose is on and a
provider is configured, the tag names the model too (`Stockfish 16 (depth 22);
glm-5.3`). The model alone, not the provider with it: the record says which model
wrote the prose, and how it was reached is the configuration's business, not the
game's. The limits are part of the record
because they are what makes a second run comparable — the same engine at
another depth has not measured the same game — and because a run that wants to
lean on the evaluations already in the game has to be able to tell the two
apart. The parts of one record are separated by ` · ` and not by a comma: an
`Annotator` value is a comma-separated list of annotators, so a comma inside a
record would cut it in two. A re-review of the same engine replaces that
engine's entry rather than appending a second one, whatever limits the two runs
used — one engine is one annotator. Move Comment writes no Annotator tag, and
the classic Annotate pass keeps its own annotator handling.

## The progress pane

A review runs on its own engine connection and never takes the board. The
progress pane is the surface onto that work (#422 item 3): the header names the
run's source and the engine it was started with, a read-only board shows the
position being searched, the lines the engine is considering are shown beside or
under it, a determinate bar shows how far the pass has got, and the button stops
it.

- **A docked pane, not a window.** It is registered with the app's docking layer
  (`::docking::create_window` in `tcl/utils/win.tcl`) and built into the frame
  the dock creates, the way `.commentWin` is; it appears in a notebook tab and
  joins the saved layouts. There is no `toplevel`, no `wm` call and no transient:
  the dock owns its visibility, its position and its lifetime.
- **Opened by Game Review, available to every run.** Windows → Review progress
  opens it, the review status line in the engine window's toolbar opens it, and
  a Game Review that starts successfully opens it if it is not already open — a
  long pass should not need the reader to hunt for a menu. The other runs
  publish into it without selecting the tab; the docked layout still belongs to
  the reader. With no run in flight the pane shows the current position of the
  game on the main board.
- **Fed a FEN and nothing else.** `::reviewprogress::positionToBoard` turns the
  engine's own FEN into the string `::board::update` draws, and
  `::reviewprogress::specToBoard` handles both spec shapes the driver queues:
  `position fen …` and the standard game's `position startpos moves …`. The
  board has no game, no cursor and no clock. A run therefore cannot move the reader's board
  or fight it for control, and a click on the progress board does nothing: the
  canvas carries no square bindings and is out of the focus order.
- **The header is a field.** Source, engine name and origin are composed once
  when the run starts and carried in the job, so a run that outlives its window's
  engine choice still says what it was asked to do.
- **Two bars, one source each.** The search bar is `::reviewui::passFraction` of
  the driver's own counts; an empty total is no fraction rather than zero. When
  the coach starts, `::reviewprogress::setProse` publishes its queue, and the
  second bar and its line (`annotating 31 of 31 · prose 3 of 9`) say that the
  model, not the search, is what is still running. The coach row is hidden for a
  run with no model behind it. Autoscan's rapid job ends with its last answer or
  its commit, not at the next game.
- **The reply shows while it is still arriving - the thinking first.** The
  model's own reasoning and the answer it writes both go to the live view, which
  is what the view is for: the progress command (`::auto_comment::queryAsync`)
  is called as `{*}$progress <answer> <thinking>`, two fields that are never
  mixed. The thinking comes from `delta.reasoning_content` (the field the Phoenix
  Grove docs document, and DeepSeek's convention), Ollama's `message.thinking`
  and Gemini's `thought:true` parts; the answer from `delta.content`,
  `message.content` and the non-thought parts. Neither field ever reaches the
  other: the answer written into the game is parsed from the answer alone, and
  the thinking only ever reaches the view. The view is a bounded, wrapped,
  read-only text area with a scrollbar, fed by
  `::reviewprogress::setProseText <token> <answer> <thinking>`, throttled to
  `::auto_comment::STREAM_TICK` or `STREAM_CHARS` of new text in either field,
  and it follows the end of the text. A request opens the view with both fields
  empty and the placeholder (`Waiting for the reply...`) until the first piece
  of thinking or answer arrives; the thinking is shown, then the answer below
  it. The finished reply is the view's last call (with the thinking it had); a
  failed request takes both off the view, and the next question's counts
  (`::reviewprogress::setProse`) or the end of the run take the view away
  altogether. The view is a field in the job like the counts, so a tab reopened
  mid-answer draws what has arrived. Both transports feed it: the curl pipe
  reads the body from the child's stdout as it arrives, and `sc_httpPost`'s
  worker reports each piece of the body it has read to a Tcl command on the
  interpreter's thread (never the worker thread) - the native route, used
  whenever that command is built. Both fields are read out of the body received
  so far, at most once per tick and never on a chunk that has not moved either.
  The parsing is incremental - each complete line is read once, when its newline
  arrives (`::auto_comment::streamLineText`), never the whole body again per
  tick - and the view shows only the newest `VIEW_CHARS` characters (6000) of
  each field separately, so a long answer never pushes the thinking out of the
  view: a reasoning model can write hundreds of thousands of
  characters of thinking, and a wrapped `text` widget rewritten at that length
  costs seconds per repaint on the Tk thread (measured: 24k chars ~1 s, 720k
  ~27 s), which froze the app mid-request. A complete line arriving from the
  native worker is reported at once rather than waiting for the next chunk.
- **The board is as big as the pane allows, and the lines (and the live reply)
  are beside or under it.** A canvas in an unselected tab has no measured width to ask for, so the
  board is *built* at an explicit `psize` (40); from the first `<Configure>` on,
  `::reviewprogress::ui::layout` measures the stage - the space left after the
  header, the counts, the bars and Cancel - and picks the largest piece size
  from `::boardSizes` whose board fits. The sizes are the piece set's own, so a
  board is never stretched between two steps. The engine's lines are reserved,
  not pushed off: a wide pane has height to spend and puts them beside the
  board, a tall narrow one puts them under it, and
  `::reviewprogress::stagePlan` decides which by asking which arrangement
  leaves the bigger board (a tie goes to the lines beside it). The pair is
  aligned to the edge the arrangement reads from - the stage's left when the
  lines are beside the board, its top when they are under it - with the slack on
  the far side of the pair, because a pane is read from its top left. A pane too
  small for any board keeps the one it has; resizing to nothing is not
  maximising. The live reply view sits in that same side column under the lines
  - the lines' own placement, inside the stage, never a row of the pane - so
  opening it never takes height from the stage and the board keeps its size; in
  the under-the-board arrangement the plan reserves its room with the lines'.
  Beside the board the column is the weighted one and takes all the width the
  board leaves (not a column sized from the engine lines or capped at half the
  pane), so the reply wraps in the whole remaining space; the column also spans
  the stage's full height, and the live reply view is its weighted row under the
  lines, so the view stretches down to the stage's bottom instead of stopping at
  its seven-line requested height (that height is only the minimum). The engine
  lines do not wrap: a PV wider than the column is clipped visually by it, and
  the line text itself is never shortened.
- **The lines are the search's own, published while it runs.** An engine reports
  one MultiPV set per ply, and the pane shows the set belonging to the position
  on its board: `::reviewdriver::publishLines` sends `{multipv depth score
  score_type pv}` entries in MultiPV order, at most once every
  `::reviewdriver::LINE_TICK` (200 ms) - an Info line is not a paint - and
  `::reviewdriver::clearLines` empties them when the pass moves on, because a
  line from the position the pass has left is a claim about a position that is
  no longer on the board. A line is drawn the way the engine window draws its
  own: the widget is the same `ttk_text` with the `header` tag, the score text
  and the UCI-to-SAN conversion are `::pvtext`'s (one rule for both surfaces),
  and only the numbering is the pane's own - a line here starts mid-game, so its
  first move carries the number and the side (`24.Nf3 d5 25.Nc3`).
  Moving to the next ply is a paint of the lines, not an arrangement of the
  pane: a position that has not answered yet keeps the lines area's height and
  the arrangement it had, so the board under it is not resized twice a ply. The
  pane re-lays out when the pass needs more rows than it has, and when a run
  ends.
- **Hidden is not paused.** The job is published whether or not the tab is
  selected, and `<Map>` redraws from the current position, so a reader who comes
  back sees where the run is now.
- **Closing cancels nothing; Cancel stops the run on screen.** The job carries
  its owner's stop command (`::reviewdriver::cancel` for review, Move Comment and
  annotate, `::batch_annotate::cancel`, `::enginewin::stop` for rapid annotate,
  `::finishgame::stop`), and the pane's button invokes that command — never the
  review driver for a batch or Finish Game. Closing the tab leaves the run
  alone; a run that outlives a closed pane keeps publishing, and reopening the
  pane reads the job and draws the run as it stands.
- **Every run publishes into it, not only the engine window's** (G5=b). Game
  Review and Move Comment begin the job in `::reviewui::runCall`; annotate
  composes its header in `::reviewannotate::headerFields`; rapid annotate owns a
  job of its own and leaves one another run holds alone; the batch starts one job
  for the whole run. A batch's header carries the game in flight
  (`· game 4 of 4`), recomposed from the fields the run began with as each game is
  assigned, so it is still a stored field rather than a lookup at draw time;
  `pipe_seq` counts the games actually handed to a pipe, so a skipped selection
  cannot shift the numbers, and a game requeued after an engine died keeps the
  number it already had. The
  board always shows the position the engine is searching — the driver's own
  `position` string replayed on a pure `::chessboard`, never the reader's game —
  so none of these runs can walk the main board. The board follows the line being
  searched, a variation line's own moves included, so the reader sees the
  position the pass is on even when the cursor sits elsewhere in the game.

Finish Game uses the same board. It collects the continuation on pure
`::chessboard` positions — each move from the previous one — and writes once at
the end, with the cursor saved and restored the way `::review::writeMove` does
it. `::addMoveUCI`, which follows the cursor and animates, is off the path, so the
reader's board stays where they left it for the whole pass. A cancel writes
nothing because the collect phase touched nothing. The engine window's Finish
Game runs this one pass (`::finishgame::start`); the old Analysis pane's
`::finishgame::startPane` path is retired with the window.

The pass also keeps the old Finish Game's rules. It counts repetitions on the
pure board, seeded from the game's own history, and stops when a position occurs
for the third time; the result is written as a draw after the commit. It starts
only at the end of the main line - a midgame cursor or a variation is refused,
because the commit appends there - and applies Chess960 castling on the pure
board. It records the game it started on — base, number and final position — and refuses to write
when the reader has opened or edited a different game meanwhile, rather than
appending the continuation to whatever is current. And the classic pane's toggle
is left Off when the pass ends, including a pass whose engines could not start,
so the next press starts rather than only clearing a stale flag.

## The review report

`tcl/tools/review_report.tcl` turns a finished pass into the figures a reader
wants first: accuracy per side, ACPL, the performance rating the moves suggest,
the label tally, the key moments, and the opening / middlegame / endgame split.
The tally and the key moments speak the written-word rule below (the word the
move's own comment carries); everything else here is the review's own figures.
The accuracy is the app's own figure — `::accuracy::calculate`, the same call the engine window's
chart and the PGN viewer's chart make — so one game has one accuracy in this
application instead of two. It is arithmetic over
the pass's own results — no second search and no model — and it writes one block
into the game's header comment, marked `[Game review]` so a second run replaces
the block instead of stacking another under it. It removes only its own lines —
the marker and the indented lines under it — so a note typed below the block
survives the next review. The default writer of a whole-game pass calls it once
the moves are in the game, so the header is part of a review rather than a
separate command; a Move Comment pass names its plies and writes no report, and
a review of a variation line writes none either: the figures describe the whole
game, so only a review of the main line produces them.

**The performance rating — one figure, and the whole of it.** The report prints
one line per side, and it is the **same estimate the coach's level band reads**:
`sideSummary` returns a single `rating`, the header prints it, and
`::reviewcoach::summaryFacts` names the level from it. That is the invariant; a
review that printed ≈2400 beside "club player" was reading two numbers for one
player.

It is the accuracy+ACPL estimate (`estimateElo`) for now. The calibrated table
in `tcl/tools/perf_rating.tcl` — expected-score loss per move, rows only, no
coefficients — is the study's result and is not what a reader is shown: its
corpus is 500 games with **both players rated 2001–2855**, so it has no measured
row below about 2100, and a club-level game extrapolates to that floor. Printing
it produced `≈2475` for a 1887 player in a game whose own level band said
"club player" for the other side. Recalibrating the table (a corpus that reaches
club level, or an honest tail instead of a clamp) is its own piece of work; until
it lands, the table answers nothing the header prints.

```
  White performance rating (from this game): ≈2048
```

Ratings are **not a runtime input**. The line is the same whether the PGN
carries neither rating, one, or both, because the estimate is a function of the
moves alone. The corpus, the folds and the held-out error of every candidate are
in [`performance-rating.md`](performance-rating.md).

**The header speaks the file's own vocabulary.** The tally counts the word
actually written on each move — the Labels-tab fallback chain above — not the
review's internal classification, and a key moment prints its label only when
that word is written. A Great move with its box off counts under Best and its
key moment reads `(Best)`; with Best off too the move is counted nowhere (there
is no "unlabelled" bucket) and the moment is printed with no parenthetical. A
missed chance with its box off counts under its base grade, and a book move
with its box off drops out. Every box ticked produces the same header, byte for
byte, as the classification always did. Accuracy, ACPL, the performance rating,
Phases and the coach's prose are not label words and are unchanged — the coach
may still name a hidden label word. The header is therefore a function of the
Labels-tab boxes as they stand when the report is written: a re-review under
different boxes writes the header its boxes now say.

**It reads in the window's language.** The marker, the side names, the figures,
the phase names and every move label in the tally and the key moments go through
`::tr`, so a Spanish window writes `[Revisión de la partida]` and
`5 Teoría, 2 Error grave` — the same words the scoresheet's own comments use.
The tally and the key moments count and name the **written** word the move's own
comment carries: both go through `::review::writtenLabel` (the Labels-tab chain
that `commentWord` also calls) and then `::movelabels::text`, the table the
annotations use, so the report and the moves cannot disagree. A language that
has not translated a key
falls back to the English text, and `stripHeader` matches the English marker as
well as the translated one, so a game reviewed before the language changed does
not stack two blocks.

**Where the opening ends.** Three signals, and the opening ends at the first one
to fire:

- **Smyrnov's test** — both sides have developed every minor piece (no bishop or
  knight left on c1/f1/b1/g1 or c8/f8/b8/g8; a captured one is not on its square,
  so it counts as developed) *and* both sides' rooks are connected. Connected
  means two rooks sharing a rank or a file with every square strictly between
  them empty, wherever they stand: the back rank is the usual case, not the
  definition. A side with fewer than two rooks has no pair to connect and passes
  that half — otherwise a rook-less game would sit in the opening for ever.
- **mixedness above 150** — how far the two armies have grown into each other
  (ported verbatim from David Crandall's game-review plugin, see
  [`third-party-notices.md`](third-party-notices.md)). It closes a sharp, tangled
  opening early, so a hypermodern line is not held to Smyrnov's strictness.
- **ten or fewer majors-and-minors** — four of the initial fourteen (`n b r q`
  across *both* sides, never per side) have left the board. This is the safety
  net for a game that trades material fast; it fires early, which is why it is
  not the primary signal.

The consequences are deliberate:

- openings now end **later** — typically around moves 12–20, when the back rank
  is resolved — instead of at a fixed ply;
- there is **no ply floor**: a line that is out of the opening on move 5 is out
  on move 4;
- a game that ends before any of the three fires has **no middlegame bucket** and
  gets no middlegame prose. The report does not invent a phase, and it does not
  lend the opening's figures to one that never happened.

The endgame is **one test: 26 points or fewer on the whole board**, and nothing
else. The count is the whole board with both sides summed and a pawn counted as
1 — Speelman's thirteen points a side is 26 total, and counting the pawns is
what makes "thirteen a side" mean material rather than pieces. Flear's "at most
one piece besides kings and pawns" (eight pawns and a minor is 11, plus a rook
13) and Minev's board count are the same figure, and because it is one total an
uneven endgame (20 points against 5) reads as an endgame instead of failing a
per-side test. There is **no queens-off test**: Fine's case — queens off, the
king activates — is the usual way to reach the total, not a condition on it, so
a queen endgame inside 26 points is an endgame. There is also **no six-piece
net**: lichess's `Divider.scala` ends the game on `majorsAndMinors <= 6`, and it
was considered and rejected here, because six majors-and-minors can hold **38
points** — two queens and four rooks, no pawns at all — and six minors with all
sixteen pawns still on the board is 34. The total calls both of those
middlegames, and the net called them endgames: a piece count that ignores
material must not override the count that does not. The piece count is still
what the **opening** uses (ten or fewer majors-and-minors, below, alongside
Smyrnov's test and mixedness). A bucket of fewer than four plies is still
suppressed — three plies of "phase" is a rounding artefact, not a phase.

## The coach's prompts — the facts, and nothing but

`tcl/tools/review_coach.tcl` also builds the requests a model would answer:
`gameMeta` reads the game's identifying facts, `buildPrompts` decides which
prompts a results set has, and `summaryPrompt`, `phasePrompt`, `movePrompt` and
`momentPrompt` write the text. Nothing here calls a model, opens a socket or
touches the board, so the whole layer is checked in tclsh.

**What a prompt is allowed to contain.** A prompt is a short task, the hard
rules, and the FACTS block last. The block is the subject's own facts and only
its own — the game-level facts for the summary, the phase facts for a phase, the
move facts for a move. Every move, square, number and phase boundary the model
may name is in that block, and the rules say so: a piece the block does not list
is not on the board, a punishment is named with what it did and never with the
moves that would have followed it, and the verdict words the scoresheet already
uses are named only to be forbidden.

**A move that was played is named by its annotation.** `9.b3`, `11...c5` — the
scoresheet's own entry, not "White's pawn moving from b2 to b3". `phaseMoveLine`
and `forMove` both go through `::facts::moveSan` (the SAN the pass stored, else
the move converted from its own position by `::facts::sanOf`) and number it from
the fullmove number and side of the FEN it is played from — `::facts::annotated`
follows the same rule as `numberedFor`, with the ply only the fallback for a FEN
that carries no fullmove. A game set up at Black's 30th move is therefore named
`30...e5`, not `1...e5`: the ply counts from the game's first move, and a
punishment reply's side marker comes from the position it is played in.
Describing the piece and its squares is what
happens only when no converter can name the move, because a fact that prints
`c4d3` names nothing a reader can find. This is not decoration: with the
narrative, a fact about `11...c5` still carried the square `c6` — the square the
pawn had just left — and a model duly wrote that White's d5 pawn could take
there.

**The annotation is the whole name, not a prefix in front of one.** A phase fact
opens with the move itself — `11...c5 (inaccuracy). Better was Nb6 (see [facts
error move 11, Black])` — because `11...c5` already carries the move number and
the side that plays it. The `move 11, Black:` prefix survives on the fallback
only, where the fact names the piece and the squares instead and nothing in that
description numbers the move.

**The model reasons freely; the block is what it may ASSERT.** The constraint is
grounding, not capability — nothing in the design asks the model to stop
analysing, and a larger model analyses better. What the prompt forbids is prose
that states a move, number, square or characterisation the block does not
support, and that is why a false sentence in a reply is treated as a facts
defect first: the model has no licence to disagree with a fact.

**Facts state measurements; the sentence is the model's.** Every fact is one
measurement on one line — `balance before: White somewhat better` — not a
sentence to reproduce, and the rules say so: the facts are not words to copy,
and a note may not repeat a fact's phrasing as a fixed construction. This is the
rule that removed the `was not played` clause, and `the balance went from X to
Y, where the better move would have kept it X` after it: a phrasing we wrote
came back in every bad move of the game, because a model repeats what it is
handed. A move question no longer asks to be written as `move 20, Black` either,
for the same reason — the label is the section the answer lands in, not the
note's opening.

**The game-level facts name the turns, not a single verdict.** `turnFacts` walks
the eval and lists, in order, the first decisive lead (`|cp| >= 800`), every
turn-back to level (`|cp| < 100`) or to the other side ahead, and the seal —
`the game's turns, in order: a decisive lead for White from move 8; level again
on move 12; sealed for Black with a decisive lead from move 20`. It is keyed on
the eval, not on material: a big material swing that leaves the score where it
was is not a turn. A turn-back names the ply where the eval returns, not the
move that caused it — attribution is the error list. The fact it replaced took
the first ply either side reached eight pawns and said the result was "no longer
in doubt", which is false in a game that swings back. The move number each turn
carries is the **scoresheet's**, read from the position the move was played from
(the record's `fen_before`), not a count from the game's first ply: a game set up
at White's 30th reports `from move 30`, the same number its annotation carries,
because the summary is told to use these numbers.

**The turning move is the first error of the collapse, not the last nail.**
`turningMove` finds the last position the loser was still in the game and names
the **first** error the loser made from it — the move that left that position, so
the scan starts one ply *after* that marker, not on it: a move that still left
the loser at 20% has not crossed the line, and neither marker may reach back past
the **first position of the loser's last decisive lead that was given back** —
that lead was still theirs to lose, and reaching behind it names the error that
gave it away instead of the one that gave it back. The lead is read from the same
turn list, so the window and the turns fact are one derivation.
The collapse starts at the earlier of the last position the loser was still at
20% win chance and the last position `balanceWord` still calls contestable
(`|cp| < 300`): the win-chance curve is compressive at the bottom, so a position
3.7 pawns down reads 20.3% and would otherwise hand the answer to the next error,
made in a game already gone. The scan stops at the seal — the decisive lead
(`|cp| >= 800`) that held to the end — because from there the game was decided
and an error after it cannot be the move that decided it. The seal is read from
the turn list `turnFacts` builds, so the summary's first sentence and the turns
line name the same move; a lead the game gave back is not a seal, and a game
that never sealed has no seal, so an earlier lead does not cut the window short
either. Significance (`winSwing x contestion`) selects the candidate only while
the game is contested: `contestion` is 0 at `|cp| >= 800`, so in an already-lost
position every candidate scores 0 and the scan used to fall through to the move
that crossed the 10% line — the last nail. The fallback now needs a win swing of
10 win-percentage points, so a move that swung the win chance by less than ten
points names nothing at all.
Measured on the owner's game (Hornet Open round 2): the old selection named
`27.Kg3`, the fix names `26.Ne3`, and the middlegame paragraph keeps naming
`24.g6` and `26.Ne3`.

**Whose error the turn line names comes from the evaluation.** The evaluation is
the evidence of who was winning; the result is the record of an event, and the
two can legitimately disagree — a player resigns or flags in a won position, and
a draw is agreed one move from mate. So `losingSide` reads the side in three
steps: the side behind at the **seal** (the decisive lead that held to the end,
read off the turn list `turnEvents` builds, so the summary's side and the turns
fact cannot disagree); else the sign of the final eval; else no side at all — a
level final eval (`|cp| < 100`, the line the turn list itself calls level) or no
eval. A resignation, a flag-fall or an agreed draw cannot distort any of it,
because the result is not consulted to pick the side.

**The result is not consulted at all.** The review is about the game, not the players: a winning
player who resigns, flags or agrees a draw made a player decision, not a chess one, and it does not
move the point at which the game turned. The line still names the move that threw the win, and it says
nothing about the player; that question belongs to player analysis, on the review's own surfaces, not
to a game's annotation.

Both readers use the helper — `turningMove` in place of its
own eval-only reading, and the summary's fallback (the costliest error at or
before the seal, used when the scan finds nothing), which also refuses to rank an
error the review could not score: with no eval there is no cost, so nothing there
is "the costliest error" and the game names no move at all. The fallback stops
where the scan's window stops, too: it may not reach back past **a decisive lead
the loser gave back**. An error made before that lead is an error he recovered
from — he was still winning after it — so the scan excludes it by construction,
and a fallback that reached behind the bound would restore exactly the error the
scan rejected. Both readers take the ply from `gaveBackPly`, which reads it off
the turn list, so the bound and the turns fact are one derivation; a lead that
held to the end is the seal and bounds nothing, which is what keeps the
resignation case (an error before a lead that never came back) naming its move.

**A punishment's cost is read where its exchange settles.** `settledMove` walks
forward from the turning move to the first ply that has stopped paying: neither
a capture nor a check (a recapture is a capture, a delaying check is a check),
no capture on the ply after it, and no quiet fork — a knight that forks the
queen and the rook without capturing or checking has won nothing yet, and
stopping on it read the pawn the blunder had taken as the whole cost. The walk
is bounded at twelve plies; when the window runs out with material still moving
there is no settled position, so the block states neither the material nor the
balance rather than the twelve-ply snapshot. The last ply walked is the answer
when nothing follows it: the game has ended there, and nothing can change the
count any more — the same answer the identical game ending one ply earlier
already gave. A fixed
window closed in the middle of an exchange and counted a piece that was about to
be taken back. The material is then worded as the net — the pieces both sides
lost are cancelled, so a rook traded for a rook drops out and the line reads
`Black won a knight`, while a trade that cancels to nothing is stated as `even
material exchange`. Material and balance are separate facts from the same
position pair: the block also gives `balance after the punishment: level ->
Black clearly better`, from the evals already in the records, so a quiet
punishment still has a consequence to explain. Both ends of that line are the
punishment's, so its right end is the eval at the settled position the material
is read at — never the turning move's own `eval_after_white`, which is the
position after the mistake and before the reply.

**The punishment is named, not narrated.** `punishmentLine` names the reply by
its annotation — after checking that the reply is a move the position can play,
because `describeMove` updates a board without asking — and states what it does
on the position it reaches — the piece it
attacks, what it leaves hanging, that it mates — through the same `motifLines`
vocabulary a move's own block uses. "Can play" is `legalMoves` plus the Chess960
encoding the engine actually sends: in that variant a castle arrives as the king
moving onto its own rook (`e8h8`), which `legalMoves` never lists and `makeMove`
plays as the castle it is, so a gate built on `legalMoves` alone dropped the
engine's castling reply and named no punishment at all. The encoding is accepted
only for our own king onto our own rook on our back rank, with a castling right
still held and no check left behind; a king onto a rook with the right gone is
not a move. Where the reply is a castle, the questions about the square the
moved piece now stands on — what it attacks from there, what can take it there —
read the square the king really occupies (the g or c file of its own rank), not
the rook's square the encoding names: that square is empty once the castle is
played, so a fact reading it found no piece and said nothing about the king. The
engine's continuation of it stays on the
record as `punish_pv` (the summary needs to know whether it ends in mate) and no
fact prints it: reciting it produced notes that walked through a game nobody
played. The summary's punishment fact keeps the mate claim and drops the moves
(`the punishment according to the engine ends in checkmate`).

**A gain has to survive the recapture, or it is a trade.** `gainsOf` reads what a
move achieves from `hangingPieces`, which asks whether a target is attacked and
undefended — never whether the piece that arrives is still there next move. A
bishop landing on f3 therefore "won" the queen on d1 and the pawn on g2 (each
undefended but for the king) and the prose called an even exchange "a fork of the
queen and the g2 pawn", when White simply takes the bishop back. The board
decides: `see` on the landing square says what the opponent wins there, and when
it is positive the arriving piece is lost, so no attack it makes is a threat (a
target counts only when another of our pieces attacks it too) and a capture taken
back is stated as the exchange it is — `makes an even exchange on f3`. The
exchange is not named piece for piece: zero net material says nothing about which
pieces cancelled (`Qxd5 Qxd5 Nxd5 Bxd5` leaves a bishop won for a knight, and
naming the capture and the arriving piece called it "trades the bishop on d5 for
the queen"), so the square is what the fact can prove. A target the filter
rejected is out of the threat list as well as the attack list: those squares are
recorded before the filter runs, or the hanging-piece difference re-reported the
queen on d1 and the pawn on g2 as "it now threatens …".
`forkLine` carries the same test, so the word fork appears only where the double
attack is real and the forking piece survives; `motifLines` — the vocabulary the
punishment fact reads — applies the same arriving-piece filter, so a bishop
taken back on f3 forks nothing there either, and `punishmentFacts`' attack line
drops an attacker the punished side can simply take. A safe double attack still
names both targets.

**A cost both moves share is not a cost of the move played.** `12.Qd2 allows
Black to castle` reads as a cost while the engine's own move allows it just the
same. So a gain the engine's move also achieves is never offered as its reason:
`phaseMoveLine` writes `Better was Nd2 (it lets Black castle next move, but the
move played does the same)` and `forMove` reports a shared gain under `the better
move would also achieve:`. Castling is the cheap case because the rights are in
the FEN; the rule is general because any feature that is a state of the position
rather than a consequence of the move behaves the same way. The punished square
is not one of those features, and `punishmentFacts` does not try to make it one:
it names the piece standing there and the attack on it (`the punishment attacks
the rook on d4`) and says nothing about what the engine's move would have left
there. A square is not a piece — the alternative may leave a knight where the
punished rook stood, or the same colour's other rook on the same square — so
only the piece the punishment actually attacks is reported, and whether a cost is
shared stays a question about the two moves, answered by `phaseMoveLine`. An
attack is named only when carrying it out wins material: the capture is valued
with `::facts::captureNet` (the position rebuilt with the attacker to move), so a
piece defended by a counter-stroke that wins more is not called attacked.

**A bad move's block states what it cost.** `costFacts` closes the verdict with
three facts — `balance before: White clearly better`, `balance after: Black
somewhat better`, `after the better move: White clearly better` — in the same
`balanceWord` vocabulary as the phase facts. The position's own score before the
move is the balance the engine's move would have kept, so the two ends are
measured, not asserted; the sentence that draws the consequence is the model's.
A move whose two ends land in the same balance word has no cost to state at that
resolution and gets no facts at all. The phase block's cross-reference is
qualified for the same reason: it promises the balance lines `where the balance
changed`, because a 0 to −70 centipawn drop is an inaccuracy whose two ends are
both `level`, and the error's own section then carries no balance fact to point
at.

**The level the prose names is this game's play, not the player.** The summary's
level statement starts from a FACTS line `the level this game's play showed:
White <word>, Black <word>`, and the prompt requires the statement to be about
the play (`White played like a grandmaster in this game`), never about the
player. Those
words are read off the **performance rating** —
`::reviewreport::sideSummary`'s `rating`, the same number the header prints — by
`::reviewcoach::levelBand`, never off the PGN's `WhiteElo`/`BlackElo`. Repeating
a player's own rating back at him describes nothing he does not already know;
what the review is for is what *this* game's moves suggest. Seven bands, and the
calibration study samples its corpus by these same bands so a table fitted on it
speaks about the population the words name:

| performance rating | words |
|---|---|
| below 800 | beginner |
| 800–1199 | improver |
| 1200–1599 | club player |
| 1600–1999 | advanced club player |
| 2000–2199 | expert |
| 2200–2400 | master |
| above 2400 | grandmaster |

The words are FACTS, like every other line of that block, and stay English while
the answer is written in the window's language.

**The answer's language.** The prose lands in a game comment beside the move
labels, so it is written in the language `Options → Language` shows. Each prompt
ends with one directive naming that language (`- Write the answer in Spanish.`)
and keeps SAN notation as FACTS writes it — a move is named the way the
scoresheet names it, with its own number (`7...Nf3`, `8.Bb5`), and the fifty-move clock is
stated in moves (`49 of 50`) — the summary prompt keeps the two
labels `SUMMARY:` and `OPENING:` because `parseSummary` reads them
back, and translates only their text; a `LEVEL:` line from an older reply is read
past and ignored. English adds no directive — the prompt is
already English — and a language with no name in the table gets none rather than
a wrong one. The banned label words are also named in the chosen language
(`::movelabels::text`), so a model is not told to avoid "mistake" and then free
to write "error".

Two places in the text name something outside the block, and both are
deliberate. The summary prompt carries two worked examples — "the game turned on
move 9, when Black's queen took the pawn on e4 and was won for a rook" — that
show the shape of the answer rather than making a claim about the game. And the
ban list names the labels the move is *not*: a blunder's prompt bans
"inaccuracy", "mistake" and "miss", never "blunder", which is the word it uses
itself. Both are instructions to the model, not text it should echo.

**What the answer must name follows the facts it is sent.** The summary's rules
and its question ask for the turning move and its cost only when FACTS carries
`the game turned here`: with the seal set by the winner's best move and the
loser's only error after it, the selector supplies no turn, and a rule demanding
one plus the facts-only rule could not both be obeyed. The turn-less wording asks
for an overview of what the facts do show instead. Both halves of the batched
question are built from the same document, so the rules and the ask cannot
disagree about whether there is a turn.

**A reply is read, not trusted.** `parseSummary` reads the model's answer back
into the two blocks the writer places — `summary` and `opening` — and nothing
else. A block the prompt never asked for is not invented as one (a `LEVEL:` line
from an older reply is read past and ignored); a block that is missing comes back
empty, so the writer writes no line for it; an unlabelled line after an
`OPENING:` block that already holds a name is prose the model added and is
ignored rather than folded into the name; `NONE` is the answer the prompt asks
for when there is no opening name. The reply is also cleaned before it is
stored (`::reviewprose::clean`): typographic dashes and quotes become ASCII,
because scid reads comments in the host codepage and a UTF-8 em dash arrives as
mojibake; square brackets are removed, so a model cannot close the block it is
writing in or open a token of its own; the text is trimmed, and the cleaner
never cuts an answer — there is no character cap on a review-prose answer,
because a cut would take a labelled line (`OPENING:`) with it. Only a reply the
transport reports as cut is trimmed, to its whole sentences. Its SAN case
correction is undone for the notation FACTS wrote: the cleaner upper-cases a
lower-case piece letter, and a b-file pawn capture is spelled exactly like a
lower-case bishop capture, so `9.bxc6` copied from FACTS was saved as `9.Bxc6`
— a different move from the one on the scoresheet. FACTS knows what it wrote, so
a pawn capture is put back where the game holds no move written the same way; a
game that also has a bishop capture on that square (`Bxc6`) leaves the answer
exactly as the model wrote it, because the capital may be naming that real move.
The move number and dots around the token are never touched.

**No token cap is sent.** A cap is on the whole completion, and a model that
reasons before it writes spends it on the reasoning: a budget sized for the
answer turns into a shorter answer, or when the thinking eats all of it into
none at all (an empty reply at `finish_reason: "length"`), which is how a phase
came out with its figures and no prose. So an item's `max` is 0, the answer's
length is asked for in the prompt instead (where the model can see it), and the
stored text is not cut by length, because a cut would drop the answer's own
labels. With a budget of 0 the request body carries no `max_tokens` key:
Phoenix Grove still sends its documented `max_tokens: 32768` ceiling, and Gemini
and DeepSeek take no budget at all. When the transport still reports a reply
ran out of room (`::auto_comment::noteCut`), the queue does not re-ask at a
larger budget, because with no cap sent the endpoint's own limit cut it and
asking again would buy the same cut: the reply keeps only its whole sentences,
and one that never reached a full stop is reported instead of written. The
budget-retry path (an item carrying its own `max` is re-asked once at twice the
budget) exists and is tested, but nothing this layer writes sets a per-item
budget.

There is no per-sentence check against the FACTS block. A reply that names a
move, a number or a phase outside its block is placed as written — the facts
were the model's to use, and the review has no way to tell a claim from a
paraphrase of one. What keeps the prose honest is the prompt, the ban list the
model is given, and the reader's own scoresheet beside it. A request that fails
is dropped: the move keeps its label, `[%eval]` and marks and simply has no
prose.

`buildPrompts` decides which prompts exist, in order: the summary first, then
one for each phase that has moves, then one for each mistake, miss or blunder,
in ply order and capped at ten. A key moment that is a good move gets no
prompt: the move prompt asks what the move failed to do, which is the wrong
question there, and tier 2 is mistakes only. The same results set gives the same
prompts byte for byte — nothing in the layer reads a clock or a random number.

## The coach's prose — where it lands, and what replaces it

`tcl/tools/review_prose.tcl` is the queue: one request at a time, in order,
cache-keyed by `{kind key prompt}`, with `run`, `next`, `reply`, `record`,
`finish`, `cancel`, `status` and `clearCache`. It sends through
`::auto_comment::queryAsync`, so the request never blocks the event loop, and a
model that answers out of turn, twice, or after its run was cancelled cannot
record an answer against the wrong question: every reply carries the run and the
item it was asked for.

`start`, `place`, `finish` and `clear` in `tcl/tools/review_coach.tcl` are the
orchestration. A **whole-game** review asks for prose when the coach is on — a
Move Comment pass over named moves is not a review and writes none. The labels,
the `[%eval]`s, the marks and the report are written **first**, the reader is put
back and the board is redrawn, and only then is the model asked. The run is not
over until every answer has landed or failed: its state stays `writing`,
`Cancel` is live, and the status line counts the answers
(`annotating 31 of 31 · prose 7 of 9`). Nothing is saved before the coach runs:
Game Review saves nothing at all, and the run ends through `proseDone` — after
the last answer has landed or failed. `Cancel` drops the queue and leaves the
prose already written in the game.

Placement, each block on a line of its own:

| Answer | Where it goes |
| --- | --- |
| `summary` | the two labelled lines at the start of the game's comment (ply 0): `Summary:` and `Opening:` — the labels are written in the window's language, English shown here. The `Summary:` line carries the whole game overview: the turning move and its cost, how each side played, and what most of the weaker side's errors had in common. A `Level:` line from an older review is stripped on re-review and no longer written |
| `phase` | a line at the phase's last move: `[Opening phase] moves 1-10 - accuracy W 84.0% B 79.1%, ACPL W 34 B 41.` and then the prose. The label follows the window's language like the figures after it - a Spanish window reads `[Fase de medio juego] jugadas 11-30 - precisión…` - and a block written before the label changed (`[Phase …]`) is still replaced on a re-review. The line is recognised by the label **and** by that catalogue's whole figures string — the conversions matched as numbers, so a catalogue whose figures open with them (Korean, Turkish) works the same way — so a reader's sentence that merely names a phase (`1. e4 e5 [Opening phase] my own analysis`) is left alone |
| `moment` | `[Coach] …` at the move the prompt was about, after the label and the score |

**Replacement, not stacking.** Before the writer runs, a whole-game review takes
the previous run's blocks off every planned move — with the coach off as well, so
turning the switch off removes the prose and nothing else. Placement then strips
each destination it writes to, once: a prompted move can also be the last ply of
a phase, so two answers land on one comment and the second write must not strip
the first answer away. A phase whose answer failed still gets its
figures and no sentence; a moment whose answer failed simply has no `[Coach]`
line. Because each block is one line, the strip takes the whole line and nothing
else: a note the reader wrote **under** a block survives, and so does one above
it. Text appended to the end of a coach line is that line's and goes with it. A
phase block is recognised only when its label and its figures are on the **same**
line (the gap between them is spaces and tabs, never a line break, and the legacy
`[Phase …]` label cannot span one either): a reader who writes `[Opening phase]`
and pastes the figures on the next line keeps both lines, where a `\s+` gap
deleted the second one — and a full review saves that deletion even with the
coach switched off.

The coach's endpoint and model are the Game Comment provider settings; the
**Coach** tab of Review Settings holds them. The window is a notebook: **Review**
holds the pass's rows above, **Coach** holds the model configuration. It keeps
no Tk grab, because there is no second dialog any more.

The **Coach** tab is the whole model configuration: a **Preset** row at the top
(a set of the fields below; a preset records which key field its provider uses,
never the key), then **LLM Provider**, then two time limits shared by
every provider and named for the two different questions they answer: **Total
time limit (seconds)** (1..3600, or *No limit* — the default) stops the whole
request however long it has been running, even while the model is still
answering; **Give up after no reply for (minutes)** (default 5, 0 turns it off)
only fires when nothing at all has arrived for that many minutes. Every coach
request — the whole-game batch, the per-question queue and a single-comment
annotation — carries the chosen total limit; the transport drops `--max-time`
(and sends WinHTTP / libcurl no total timeout) when it is *No limit*. The reply
timeout fails a request that receives no bytes for the chosen number of minutes
with "nothing arrived for N minutes", which the queue treats as transient and
retries. The bound is a gap between bytes, not an average throughput: libcurl's
progress callback counts the gap, the WinHTTP body loop checks the clock on
one-second slices, the Linux curl-pipe fallback polls its child, and the Tcl
curl fallback arms an event-loop timer that every read restarts. A trickle that
keeps arriving is never mistaken for silence.
A request that could not be sent (a connect or send timeout, a refused
connection, a name that did not resolve) never reached the endpoint: it is
retried even when the failed connection took longer than the quick-failure
cut-off. On Windows the WinHTTP resolve/connect bound is 15 s, matching curl's
`--connect-timeout 15`, also when the total ceiling is *No limit*; a timeout
before the idle bound elapsed is reported as a failed connection rather than
as the endpoint going silent. Cancel aborts the native request on the worker
through `sc_httpPostCancel`, so a cancelled stream does not keep the serial
worker busy for a request queued behind it. A redirect hop's 3xx body is never
forwarded to the live progress command.
Replies are streamed: OpenAI-compatible endpoints send `stream:true` and the
answer is reassembled from `delta.content` (reasoning deltas are ignored for the
answer but shown in the thinking view), Ollama from newline-delimited
`message.content` (thinking is ignored for the answer but shown), Gemini from
`streamGenerateContent?alt=sse` (thought parts are ignored for the answer but
shown) and DeepSeek from SSE `delta.content`. The live view shows complete lines
as they arrive; a partial line waits for its newline, which keeps the view's
parsing bounded. A stream that ends before its end marker is a failed request;
the partial text is discarded. Phoenix Grove requests carry `max_tokens: 32768`
(the endpoint's documented ceiling) whenever no caller cap is set: leaving the
field out lets a model's own small default output budget apply, and a thinking
model can spend the whole budget on reasoning and return `finish_reason:
"length"` with no answer at all. A reply that still ends at the limit is
continued automatically by the transport instead of being handed over cut: when
answer text arrived, a follow-up turn continues that assistant turn and the
pieces are stitched; when no answer arrived but the model's thinking did, the
thinking is handed back as the assistant turn and the model is asked for the
answer only (Phoenix Grove sends `reasoning_effort: none` for continuation turns:
its docs offer `none` where the model supports it, and the reasoning is already
in the conversation). Continuation repeats while the endpoint keeps reporting
the limit and each turn adds text; a set total time limit bounds the whole
chain, every continuation turn keeps the provider, endpoint, model and key
captured when the request started even if Review Settings is edited while it
runs, and the live reply view keeps the earlier turns in front of the
continuation. The continuation instruction asks the model for the boundary
(mid-word or inter-word space) and the segments are concatenated as written,
so a cut inside a word is not split by an inserted space. A cut with neither
text nor thinking still reports the empty-reply error. The reasoning stream (OpenAI-compatible
`delta.reasoning_content`, Ollama `message.thinking`, Gemini `thought:true`
parts) is parsed beside the answer and reaches only the review progress pane's
live reply view, which shows the thinking and then the answer as they arrive
from the request's progress command and ends on the finished reply, so a model
that is slow or thinking is visibly alive without the board waiting for it.

**Phoenix Grove** is its own provider beside the OpenAI-compatible endpoint
(`pgs`): fixed chat root `https://api.pgsgrove.com/v1/chat/completions`, its own
key field (`pgsKey`, stored in `options.dat` like the other channels) and model
(`pgsModel`, default `glm-5.3`), a docs link, and a model list fetched from the
API's Ollama-compatible `/api/tags` with the `:latest` tag stripped (only chat
models are offered; `/v1/models` also lists the speech and embedding ids). The
generic OpenAI-compatible channel carries no Phoenix Grove-specific knowledge.

Each provider section carries a **Reasoning effort** control that follows what
that endpoint and model actually support: Ollama's `think` (values discovered
from `/api/show`, hidden when the model has no thinking control, free text with
true/false when `/api/show` cannot be read); Phoenix Grove's own channel sends
the top-level `reasoning_effort` and offers its model reference's scale
`none minimal low medium high xhigh max`, with a hint that says what the field
does - sent as `reasoning_effort`, model default sends nothing, `none` turns
thinking off where the model supports it, higher levels ask for more thinking -
and a model-specific note for the models its reference names (the DeepSeek V4
Flash family and `deepseek-v4.1-flash-1017` do not think by default; choose high
or max; `deepseek-v4.1-flash-1214` and `hy4`/`hy4-flash` think by default: choose
`none` for a fast, direct answer); the generic OpenAI-compatible endpoints
(`openai`, `opencode`) take the unknown pair path - the top-level
`reasoning_effort` with a short list of common names (`openaiCommonEfforts`) as
suggestions and a hint saying the endpoint does not advertise its levels and the
names are no guarantee; Gemini's `thinkingConfig`
(per-model `thinkingLevel` for the Gemini 3 family — Pro takes LOW and HIGH, Flash takes
MINIMAL, LOW, MEDIUM and HIGH, an unnamed 3.x model the conservative pair —
`thinkingBudget` for Gemini 2.5, never both, hidden otherwise; `includeThoughts`
is set so thought parts stream as bytes) and DeepSeek's `reasoning_effort`.
*model default* is always the first choice and sends nothing. While an Ollama
model's thinking controls are still being read, the saved effort is left as the
user set it and a request sent in that window carries no `think`; once the
answer is known, a value the model does not offer is neither sent nor kept in
that model's effort field, and a Gemini level the model does not accept is
never sent.

The model list loads itself when the window opens and whenever the provider,
endpoint or key changes: "Loading models..." shows while it runs, one fetch per
endpoint is cached for the window's lifetime, and a failure (or an empty
endpoint/key) is one inline line under the model field — no Load Models button
and no modal box. Both that fetch and Ollama's `/api/show` lookup run off the
window's event loop, so a slow or unreachable endpoint leaves the window
responsive; the effort control appears when its answer lands.

### What a failure looks like

| Failure | What the user sees |
| --- | --- |
| no provider configured, coach on | one message when the review ends; the review itself is complete |
| a request fails (`ERROR: …`) | that move or phase has no prose; the labels, `[%eval]`s and marks are untouched. When every answer has landed, one message says how many questions failed and gives the first reason (`Coach prose: 3 of 12 answers failed…`) — a run that wrote no prose must not read as a coach with nothing to say |
| nothing answers (`request failed: …`, or the gateway's own 502/503/504) | the question never reached the model, so it is asked again after 2 s and then after 8 s, three attempts in all, and the run spends at most three retries in total. A retry is never forced on a model that was answering: a ceiling that expired while the reply was still arriving (or between redirect hops), a total timeout, any HTTP answer other than the gateway's own 502/503/504, a redirect the chain refuses to follow down to http, and any failure that arrives late are recorded and not repeated — a retry re-pays the whole generation. Both the whole-game request and the per-question queue ask again on that rule — the whole-game one is the coach's usual path, so a gateway that blinks for a second costs a retry rather than the review's prose. A failure that survives its attempts ends the run, with every question the request carried reported as failed. When the attempts are spent the reason is reported with the count (`… (asked 3 times)`) |
| the endpoint hangs | the give-up-after-no-reply timer (no bytes for N minutes) or the total time limit ends it; the same as a failed request, and a silent-connection timeout is retried as transient |
| Cancel while waiting | the queue is dropped, the prose already written stays, and one message says how many notes were kept |
| another game opened while the model wrote | the prose is discarded and one message says so; the review stays written |
| a second review, coach on | the previous prose is replaced, not stacked |
| a second review, coach off | the previous prose is removed; the review's own comments are untouched |

## Comment colours

The comments a review writes say where they came from by their colour. It is a
provenance colour, chosen by the writer and not by the shape of the text:

| Writer | Colour | What it writes |
| --- | --- | --- |
| `::review` | green `#008000` | the move verdicts (`[Best] [%eval …]`, `[Book]`) and the `[Game review]` report block |
| `::reviewcoach` | blue `#3B82F6` | the coach's `Summary:`/`Opening:` block (an older `Level:` line is stripped), `[Opening phase]` / `[Middlegame phase]` / `[Endgame phase]` lines and `[Coach] …` moments |
| the reader | `::pgnColor(Comment)` (default green `#008b00`) | text typed without a formatting span |

`tcl/tools/comment_colors.tcl` writes the colour as the comment editor's own
`<span style="color:…">` markup, so the comment window, the PGN window and the
RTF export render it, and plain PGN export strips it (`src/game.cpp`). Nothing
is written for text the reader typed, which is what lets the global comment
colour be theirs: the Format menu's **Default comment color…** and the PGN
window's Colors → Comment set the same `::pgnColor(Comment)`, and the comment
window paints unspanned text with it.

The blue is a compromise: no single blue reaches 4.5:1 against both white and
the dark themes' `#1e1e2e`, and `#3B82F6` gives 4.46:1 on the darkest bundled
background (the review's green is 3.67:1 there).

Because a generated block is one span around one line, the strips that replace a
previous run take the wrapper with the text, and `::commentcolors::stripEmpty`
clears a wrapper left behind when only its tokens were removed. A comment
written before the colours existed is still stripped: every strip keeps its
plain-text form.

## Files

| File | What is there |
| --- | --- |
| `tcl/tools/game_review.tcl` | `::review` settings, `passLimits`, `plan`, `searchPlies`, `mainLineMap`, `playedMove`, `moveCommentPlan`, `writeMove`, `selectLines`, `scoreToNag`, `variationWanted` |
| `tcl/tools/comment_colors.tcl` | the provenance spans: the review's green, the coach's blue, line wrapping, and the span-aware strip |
| `tcl/tools/review_driver.tcl` | `::reviewdriver` — the engine pass on connection 20, `run` (plan → verdicts → verify → write), the `-done` completion hook, the `-coach` override, coach-block ownership for the default writer only, `verified`/`verifyWrite` (the shared seam and the verifier's pass), `settle`/`cloudArrived` (where a position's evaluation is chosen), `status` (including each position's evaluation `sources`), `cancel` |
| `tcl/tools/review_cloud.tcl` | `::reviewcloud` — the Lichess cloud pre-pass: the comparison (`decide`, `reaches` for the depth-only rule, `deeper` for stopping a search under a time cap), the per-pass latch (`newPass`), the FEN replay a spec needs (`fenForSpec`, `key`), the reply's parsing and mover-relative normalisation (`parse`, `lines`), the FEN-keyed cache, and the asynchronous query through `::lichess_eval::cloudEvalAsync` |
| `tcl/tools/review_verify.tcl` | `::reviewverify` — the second opinion on Brilliant and Great: which positions are re-searched (`jobs`), what a disagreement means (`corrections`, only ever down to `best`), and the search on the driver's queue (`start`, `answer`, `stop`) |
| `tcl/tools/review_annotate.tcl` | `::reviewannotate` - the two marks the review writer asks for: `writeTactical` (the T flag and its difficulty comment) and `openingMark` (the Annotator tag's opening entry) |
| `tcl/tools/review_ui.tcl` | `::reviewui` — button state, the call a press makes, dialog values, the time cap's note, the status line |
| `tcl/tools/review_report.tcl` | the deterministic report: accuracy, ACPL, the performance rating, key moments, the written-word label tally (the Labels-tab chain through `::review::writtenLabel`), and the phase split with the three-signal opening boundary |
| `tcl/tools/perf_rating.tcl` | `::perfrating` — the calibration table (expected-score loss per move → rating), its lookup and clamping, and the expected-score arithmetic the fit is on |
| `tcl/tools/review_coach.tcl` | `::reviewcoach` — the facts a coach may use, the prompts built from them, and the prose layer: `start`, `place`, `finish`, `clear`, `strip`, `stripHeader`. No model, no network |
| `tcl/tools/review_prose.tcl` | `::reviewprose` — the queue: one request at a time through `::auto_comment::queryAsync`, cache-keyed, with progress, cancel and a failed request dropped. Two callers: the review's coach prompts and the threat probe's one sentence |
| `tcl/tools/review_threat.tcl` | `::reviewthreat` — "What's the threat?": `sideName`, `san`, `threatClauses`, `forcing`, `answer`, `factsBlock`, `prompt`, `search` (one shot, connection `reviewThreat`), `block`, `stripOwn`, `write` (the move comment, cursor restored), `prose`, `spoken`, `ready`, `ask`. Writes one line into the move's comment |
| `tcl/windows/engine.tcl` | the review icons, the status line, the settings dialog (guarded glue), and `::enginewin::threat` (the window's preset) |
| `tests/tcl/game_review.tcl` | 487 checks: the review's settings and their refusals (the eleven per-label word boxes and `replace_marks`: on by default, only 0 or 1 accepted, a saved value clamped like the other flags), the limits a pass searches under, where the pass starts, the positions it searches, the line map and the cursor, which verdicts carry a variation, the comment a move carries and which labels are written into the game file (the fallback chain per label, `writtenLabel` as the chain's chosen label or empty with `commentWord` agreeing, `[%eval]` always kept, nothing written for a quiet move, a re-review replacing the old word in both `mergeComment` and `writeMove`), the band-change assessment policy (`assessmentChanges`: no repeat while the band holds, the first non-equal at the tipping move, a return to equal writes `=`), the Replace option on/off for a mark and for an assessment, the ambiguous `~` and `~=` assessments kept with it off and replaced with it on, marks written with the word hidden, and `writeMove`/`writeNode` against the stub board |
| `tests/tcl/review_settings_dialog.tcl` | 206 checks: under Tk: the dialog builds through `::win::createDialog` with geometry memory (a remembered geometry is clamped to the screen, reopening restores the size and place it was left, and a docked engine window does not make the dialog under its name look docked), holds no grab, and is a notebook with Review, Labels and Coach tabs; the Labels tab has the intro line and eleven ticked checkboxes in ladder order with their descriptions, the Review tab has the Replace checkbox row 3 (the two retired group switches gone); the Review tab has OK/Cancel, stores what is typed, refuses a bad value, the variation box follows `mpv`, the read-only note under the fields carries the pass's threads, hash, lines, depth and cap from the preset — a preset reserving 64 threads and 110000 MB is shown as the pass's 1 / 2048 MB share — with no row for Lines, Depth or the time cap and no setting of those names in the dialog's list, a save made through the Limits writer is what the next open's note reads, the on/off rows are checkboxes (Replace among them, named for what it does and open ticked), the cloud pre-pass row is GONE (it belongs to the engine configuration now; neither `::review::defaults` nor the dialog's label map carries the key), the opening finder and exercise rows are saved and the opening window is refused outside 10–20; the Coach tab holds the preset row, provider selector, total time limit and give-up-after-no-reply fields with their own labels and hints, and the provider sections with their model and effort controls; OK saves the review, Labels and coach settings and writes the options file once, a refused coach value keeps the window open with its reason and writes nothing, Cancel puts the coach values back and saves nothing, a failed options write rolls the Review values back and keeps the dialog open, opening it from a second engine window raises the one dialog, an opening normalises a saved effort for display while Cancel restores its exact saved spelling, no separate coach window opens, `::auto_comment::openSettings` opens Review Settings, and the window is painted with the theme's background |
| `tests/tcl/engine_review_options_tk.tcl` | 68 checks: under Tk, the engine options panel: the review's row is drawn after the engine's own options with its translated label, a handshake carries a config's value across instead of wiping it, ticking the switch stores it in element 8 and sends the engine nothing, `::enginecfg::save` writes `{cloud_eval false}` into engines.dat and writes nothing for a switch left on, a reopen with a fresh handshake still shows it off, two configs keep two answers, "Reset Options" puts it back on without a SetOptions for it and repaints the row — turning the Reset button off when nothing is left away from its default — and a click on the switch itself settles that button and the label's changed-mark both ways |
| `tests/tcl/review_ui.tcl` | 322 checks: the call a press makes, the status line (including the coach's counts), the button states, the dialog round trip, the precedence table through the dialog, the preset's read-only note, the verifier row's Off word and refused preset name, which move a comment judges, the move-comment depth, the Review rows and the eleven Labels checkboxes (flag names, label words, descriptions, all on by default, Replace on by default), the key set every maintained language file carries |
| `tests/tcl/review_marks.tcl` | 54 checks: the two marks the review writer asks for - the T flag, the difficulty ladder and the "****D" comment on a puzzle's move, the Annotator tag's opening entry at the ply the book ended, the window Review Settings asks for, a quote escaping the tag, a re-run replacing rather than stacking, and a pass that never left the book writing nothing |
| `tests/tcl/review_toolbar.tcl` | 43 checks: the five review icons use `::icon::` names and exist in icons_light and icons_dark at 24×24, the whole engine toolbar uses `::icon::` images, the labels are tooltips rather than text, the stop icon is gridded only while a pass runs, a visible divider separates the review group from Config, the dark-theme cache matches `::icon::` names, and the threat button exists only when its command does and not in an embedded PGN viewer |
| `tests/tcl/review_driver.tcl` | 766 checks: the pass against a stub engine, the note Review Settings prints is `::review::effective`'s own numbers (a big preset shown as the pass's 1 / 2048 MB share, the source named) with no lines/depth/cap copy left in the review's defaults or the dialog's setting list and the threads and hash in the note being the ones `configure` sent, the line the cursor is on (its map, the pass over it, the node the verdict lands on, the whole-game layers staying off it, and Move Comment's index), the four Go shapes the precedence table produces, a capped run, two reviews of the same game in a row (no wholesale clearing: marks the second pass writes nothing on stay), the Replace option on and off over a user's move mark, the band-change assessment policy over a game (first non-equal at a quiet tipping move, nothing while the band holds, `=` on a return to equal), Move Comment's before/after-band rule (on the main line and inside a variation), a band change the diagram's last mark displaces or the Replace option keeps written at the next scored move, and an alternatives failure not holding the band back, and a blunder word hidden while its mark and assessment still land, the engine window's hand-off to it, the completion hook, the engine name on an exported variation and in the Annotator tag, the cloud pre-pass switch read from the engine configuration (`::review::engineDefaults` for a config that says nothing / off / on, both spellings, `::review::effective`'s config-over-default precedence, a saved global `cloud_eval 0` from the old options format dropped rather than honoured, and the switch the pass it starts actually runs with), and the coach: started after the write, the run held open until the answers land, not started for a single move or an annotate pass, an annotate pass leaving the coach blocks alone, not holding a run open when it cannot start, and Cancel while the model is writing |
| `tests/tcl/review_cloud.tcl` | 169 checks: the comparison table (depth-only, the tie, `D > C > L`, and the strictly-deeper rule that decides when a reply may stop a search), the FEN replay a spec needs, mover-relative score and mate normalisation, the reply the verdict cannot use, a depth-only position the cloud covers with no `go` at all, a capped position where the deeper evaluation wins either way, a reply at the bound that does not cancel the search (fresh and cached) and one past it that does, a reply that never lands, a transport failure that stops the pass asking (including the empty-body shape a real outage produces) and a transport that will not start at all, the latch ending with the pass rather than the session, the engine going away with a held evaluation still naming its source, a 404 for a position Lichess holds nothing for being remembered, the no-curl fallback to the Tcl http package, the FEN-keyed cache across move counters, the per-config pre-pass switch and the variant both leaving the pass local, and the verifier's own pass asking the cloud nothing |
| `tests/tcl/review_verify.tcl` | 66 checks: only Brilliant and Great are jobs, book skips them but a named ply does not, the second engine agreeing or disagreeing about the move and about a Great move's gap, a correction only ever moving down to Best, a miss never becoming a candidate, fail-closed answers (nothing, an empty result, no second line, a bound), a mate score, and the callers that decide to write — `runDone`, `finalize_game` and `commit` — each reaching the seam with its verifier and bounds and writing its answer, with an all-flat run changing nothing, a cancelled batch not writing, a Rapid Annotate commit refusing another database, the verifier start waiting for the old connection to close, Cancel before that idle start dropping the run, that cancellation finishing the progress job, and an answer from a previous batch writing nothing |
| `tests/tcl/review_verify_engine.tcl` | 56 checks: the verifier driven through the driver's own queue against a stub second engine at the pass's depth and cap, two lines asked for, the disagreement demoting both labels, the agreement correcting nothing, a silent answer correcting nothing, an engine lost mid-search writing as unverified, Cancel dropping the search, the engine closed after the reply rather than inside it, the seam handing the search the pass's own depth and cap, two callers taking turns on the one connection, the analysis engine refusing to verify itself, cancelling a queued token, and no `vwait` anywhere in the verifier path |
| `tests/tcl/review_report.tcl` | 160 checks: accuracy as the app's own figure and the parity a phase starting on Black's move needs, Elo, key moments (including the settled material ranking beside the centipawn loss, and an unmeasured settlement ranking as nothing), the endgame rule — one material total, with the six-piece net rejected at 38 points — the opening boundary — Smyrnov met and half met, rook-less and file/rank connectivity, mixedness at 150 and 161, the material net at ten and eleven, the first-firing signal at 17/21/25, no ply floor — the performance rating line (one per side, each side's own accuracy+ACPL estimate - the figure the coach's level band reads, so no band, no expected-score figure, a block that cannot see a rating in the PGN: neither rating, one, both) — the header speaking the written word (defaults unchanged; good/excellent off drop out; great off counts under best and its key moment reads `(Best)`; best off too counts nowhere and the key moment has no parenthetical; miss off counts under its base grade; book off drops out) — and the block removal, two writes deep, including a block whose marker is in a catalogue this session never loaded |
| `tests/tcl/perf_rating.tcl` | 23 checks: the table's shape, monotonicity and bin grid, the lookup's interpolation, clamping and rounding at both ends, the two games' ESL and accuracy arithmetic (95.60 for 0.40 given away, 80.39 for 0.89), the `0.05 → 0.03` case as 0.02 rather than a ratio, the ratio of sums against the mean of ratios on a set with a zero-`E_best` move, side attribution across holes and book plies, and a side with no judged move getting no estimate |
| `tests/tcl/comment_colors.tcl` | 14 checks: the two writer colours, the wrapper's escaping and per-line form, the empty-wrapper cleanup, and a strip that takes a wrapper with its line while a reader's note beside it stays |
| `tests/tcl/comment_default_color_tk.tcl` | 8 checks: under Tk: unspanned text takes `::pgnColor(Comment)`, the Format menu carries the entry, and choosing a colour saves it, repaints the editor and tells the PGN window |
| `tests/tcl/comment_infobar_tk.tcl` | 36 checks: under Tk: the palette follows the Lichess/ChessBase annotation format, the Format menu offers it as two columns of unlabelled squares with a custom-colour entry, the Info Bar prints a coloured comment rather than its span tags, an invalid span colour falls back to the comment colour, and unused colour tags are pruned |
| `tests/tcl/game_info_comment.tcl` | 12 checks: the Game Info panel keeps the comment's spans for htext, normalizes a bare span, keeps the words after a width cut, decodes entities, and leaves a literal angle bracket to htext |
| `tests/tcl/comment_facts.tcl` | 175 checks: the position core against the published perft counts, the exact block for a mating move, each rule line stated positively and negatively, the fifty-move clock stated in moves, a played move named by its annotation (`11.Bd3`, `11...c5`) with the description kept as the fallback when no converter can name it, a record's own SAN used as it stands, a set-up game at Black's 30th move named `30...e1=Q` with its punishment reply `31.Kf1`, a gain that survives the recapture (the owner's `7.h3 7...Bxf3`: the even exchange named by its square rather than piece for piece, nothing threatened, no fork) with a safe double attack still naming both targets, a target the survival filter rejected kept out of the threat list, a punishment piece taken back forking nothing, a Chess960 castling reply (the king onto its own rook) named as a punishment while the same encoding without the right names nothing, a Chess960 castle's landing square (`lands`: the king's own g or c file, with the castled king's attacks read from there rather than from the rook's square the encoding names), the engine's line as SAN numbered from the position's own fullmove — one conversion per line, a line that starts on Black, a mate score surviving it, the "no bare UCI" and "one number per move" invariants — that no fact recites a continuation of the engine's line or of the punishment, a punishment named by its annotation with what it does on the position it reaches, and a reply the position cannot play naming no punishment |
| `tests/tcl/review_coach.tcl` | 476 checks: the move facts, the game-level facts, the turning move — the owner's own game (Hornet Open round 2) answered as `26.Ne3` rather than the last error of a lost position, before the ply the decisive lead starts, with the middlegame facts still naming 24.g6 and 26.Ne3, a collapse holding a genuine blunder still answers that blunder, an error that still left the loser at 36% not named, a recovery before the collapse not naming an obsolete error, a swing whose loser held a lead and gave it back naming the error that gave it back rather than the one that gave it away, a sealed game whose later error is not the turning move (the window ends where the turns fact seals it), a game whose only errors come after the seal naming no turn at all, whose error the line may name — a winner's own error never named as the turn while the loser's own error is, an unspecified result leaving the side to the final eval, a decisive result that disagrees with the eval neither changing the side nor silencing the line, an error made before a decisive lead the loser gave back named by neither the scan nor the summary's fallback while one made before a lead that held to the end is still the turn, and a drawn game still naming the move that threw the win with neither side called a winner or a loser — the punishment read where the exchange settles (a fixed six-ply window's answer pinned against the settled one, the window's own edge kept when the game ends on its last ply, a quiet punishment's balance line, a quiet fork walked through to the material it wins), the game's turns as one ordered list with a set-up game numbered from its own FEN, the phase facts (the middlegame's boundary reason and the endgame's 26-point threshold, neither naming the move, the opening carrying no start-state line and no boundary, and an unknown boundary signal raising), the shared phase rules carrying the invariants only (no state rule, no boundary rule, no change-one-move-at-a-time rule, no sentence-count limit, the event ban kept), each phase's focus pinned apart (the opening's end-state ask and what it produced, the middlegame's phase description and boundary reason, the endgame's ending ask and boundary reason, each naming its own `[facts phase …]` section), every phase prompt carrying its own focus and the same shared rules block, and an unknown phase raising, a phase block labelled `[Opening phase]`/`[Middlegame phase]` with the old `[Phase …]` form still stripped, and a catalogue entry used the moment one exists, a reader's line that merely names a label left alone while the catalogue's own figures line goes, a label whose figures sit on the next line kept with them, that every language catalogue defines the three phase labels, the level band read from the report's own rating with each of its seven edges pinned, the prose markers, that the header block comes off without taking the report's header with it, what a prompt may name and what it may not, that the digits rule exempts a move's annotation, which prompts a results set has and in what order, that a brilliant key moment gets no prompt, that the same set gives the same prompts, the summary reply (the combined Summary line carrying the levels and the common-error theme, asked as two labelled lines with no LEVEL label and no sentence or word cap, an old three-line reply's Level line read past and ignored, a wrapped summary paragraph keeping its continuation line, an unlabelled line after OPENING: not joining the opening name while a name on the line after its label is read, an empty SUMMARY: line refused while a summary starting on the next line fits, and a re-review stripping an old Level line), a summary asked for no turning move when the facts carry none (and still asked for it when they do), the notation FACTS wrote surviving the reply cleaner's case correction (a pawn capture put back, a suffixed `Bxc6+`/`Bxc6#` left alone), the game's identifying facts, the punishment named by its annotation with no continuation printed, `11...c5` named as the scoresheet names it with no c6 square offered, a cost the better move shares reported as shared rather than as the error, a shared cost only for the same piece on the same square (a piece of the other colour, or another rook, is a different cost), a bad move's block stating the balance before, the balance after and the balance after the better move as three separate facts, and the prose layer: what a strip takes off and what a reader's own note keeps, where each answer lands with a note and a phase block sharing one move (and the phase block written above that note whatever the ask order), a second review replacing the first, a failed answer leaving no block, the coach off taking only its own prose, what a cancelled run reports, and the queue being wired to the prompts (including a queue that refuses to start) |
| `tests/tcl/review_prose.tcl` | 156 checks: one prompt at a time in order, each item's own token budget, a reply the transport reports as cut asked once more at twice the budget and then trimmed to whole sentences (or reported when it has none), the cache answering a second run, a failed request dropped without failing the run, a reply for a question that is no longer outstanding ignored, a cancelled run's answer never landing in the next run, a long answer kept whole with no character cap and its labelled lines preserved, the cleaning of what a model writes, and the status a caller asks for |
| `tests/tcl/review_threat.tcl` | 121 checks: the SAN and the words of a mating threat, a fork naming the piece it wins and not calling a defended piece hanging, a quiet move answered as "no immediate threat", the FACTS block and the prompt, the one short `Go` (depth 14, the review's cap, `MultiPV 1`) after a `NewGame` that carries the game's variant, the watchdog derived from that cap, the review's thread and hash budget on the probe's second process while the preset's non-resource options are kept, the connection closed exactly once in the reply and a late reply after it harmless, a non-UCI preset refused, the facts line landing in the move's comment with the reader's note and the cursor kept and a re-press replacing it, the comment window refreshed after a write, the coach's note on the same move surviving the strip, a late answer landing on the move it was asked about, a game that changed being refused, a different game at the same ply and FEN being refused, a terminal `(none)` reply, an illegal engine move and an unverifiable legal-move list each reported without a write, one sentence through the real prose queue appended to that line (and absent, failed, cancelled, busy and queue-less runs each leaving the facts line exactly as written), and the four refusals `ask` makes plus the whole press end to end |
| `tests/tcl/review_diagram_scid.tcl` | 22 checks: in the built app, the review's marks against the real `sc_pos` - the six move marks come back as symbols and the diagram as `$201`, `::review::nags` decodes it, a second review of the same game keeps exactly one `D` (and `hasDiagram` sees it), a mark the layer does not own survives a clear-and-rewrite, and `$44`/`$147` round-trip because the table's symbols are ones `game_parseNag` accepts |
| `tests/tcl/review_transport.tcl` | 36 checks: a stub `curl` on PATH sleeps for a second, `queryAsync` returns in under 500 ms and its callback then arrives with the text, no blocking query command exists, two requests in flight do not cross, a refused provider starts no process, a failed request is an `ERROR:` string, Cancel kills the child and drops its reply (with the Windows `taskkill` fallback pinned), and no request or reply file is left behind |

## Tests

`tclsh tests/tcl/review_ui.tcl` (also run by the Tcl Tests workflow) pins what a
widget would otherwise have to decide:

- **the call a press makes** — `::reviewdriver::run`, with `-bookEnd`, the one move
  and depth for Move Comment, and a refusal (not an engine opening) when there is
  no game, no engine or no driver;
- **the status line** the driver's own state maps to: a search's count, silence
  for the write phase, a finished run and a cancelled one, and the reason a run
  that failed or was partly refused gives;
- **button state** for every combination the window can be in — no game, no
  engine, last position, a pass running, and a state dict with a key missing;
- **the dialog round trip**: read, change, refuse one field, and check the four
  good fields still landed and the refused one kept its old value, with the
  spin-box ranges checked against what `::review::setValue` accepts;
- **the one-move depth**, from `moveCommentPlan`, for a deep analysis, a shallow
  one, nothing analysed, the wait turned off, and a preset that raises the depth
  the review would use;
- **the key set**: the thirty-seven review strings are present in all 29
  `tcl/lang/*.tcl` files, the file list is read from the tree so a new language
  file fails loudly, and the English text is the text the labels are asserted
  against.

`tclsh tests/tcl/review_cloud.tcl` pins the cloud pre-pass, with `::lichess_eval`
stubbed so no test touches the network — and so the stub itself is the assertion
that a request returns before its reply lands:

- **the comparison** — the depth-only rule at, above and below `D`, the tie going
  to the local engine, `D > C > L` resolving to the cloud, and the strictly-deeper
  rule that allows a reply to stop a search: past the bound, never at it;
- **the position** — the FEN replayed from an engine spec (and `""` for a spec
  that cannot be followed), and the cache key dropping the move counters while
  keeping the en-passant square;
- **normalisation** — the cloud's White-relative score negated for a Black-to-move
  position, its mate distance becoming the app's mate line, and a MultiPV-1 reply
  refusing to feed a three-line verdict;
- **the pass** — a depth-only position the cloud covers sends no `go` at all, a
  capped one searches beside the query and keeps whichever is deeper, a reply past
  the depth bound stops the search while one at the bound (fresh or cached) is
  compared when it ends, a reply that never lands does not extend the run, a
  transport failure (the empty body a real outage produces, as well as an explicit
  `ok 0`, and a transport that throws instead of starting) falls back to the search
  and stops asking for the rest of that pass only — the next pass asks again — so a
  404 for the position is remembered instead, the engine going away mid-position
  still publishes the source of the cloud evaluation it falls back to, the same
  position in a second set of counters hits the cache, and the toggle and a
  non-standard variant both leave the pass entirely local;
- **the transport** — with no curl on `PATH`, the real `::lichess_eval` answers
  through the Tcl http package against a loopback server: a 200 body is an answer,
  a 404 body reads as "nothing stored", and a 500 is the failure it is;
- **the verifier** — its pass through `::reviewverify::begin` sends the search and
  asks the cloud nothing, so a stored evaluation can never be the second opinion.

`tclsh tests/tcl/review_threat.tcl` pins the probe, which is the one part of the
review layer that answers a question about a single position:

- **the answer from the position** — a mating threat named in SAN and in words, a
  fork naming the piece it wins while a defended piece is not called hanging, and
  a quiet best move answered as "no immediate threat" with the strongest move,
  never as a threat;
- **the facts and the prompt** — the block carries the side to move, castling, en
  passant, the fifty-move clock and the strongest move, and never the engine's
  coordinates; the prompt names the side, carries the facts last, asks for one
  sentence and forbids coordinates;
- **one short search** — `::engineNoWin` opens the probe's own connection, the
  `Go` asks for `position fen`, `MultiPV 1`, depth 14 and the review's time cap,
  and the move comes back through `InfoBestMove`;
- **the close** — driven over a real channel through `::engine::reply`: the
  connection is closed exactly once, inside the reply, the connection is gone
  afterwards, a late reply is a no-op, and the job is empty;
- **the answer lands in the move comment** — the facts line is written where the
  reader is, the note already there is kept, the cursor does not move, no NAG and
  no variation are written, a second press replaces the probe's line instead of
  stacking it, and the coach's `[Coach] …` note on the same move survives the
  strip. An answer that arrives after the reader has moved on lands on the move
  it was asked about and the board goes back; a game that changed under the
  search is refused with a message and writes nothing;
- **one sentence, on the queue** — the real `::reviewprose` is driven over a stub
  provider: the facts are in the comment before the model is asked, exactly one
  question goes to the queue (one sentence asked for in the prompt, no token cap
  asked of the transport, keyed by the move),
  and the answer is added to that same line after the facts. No provider, a
  failed request, a cancelled run, a queue already busy and a build without the
  queue each leave the facts line exactly as written and show nothing;
- **the refusals** — a non-UCI preset, a missing preset, no engine configured, no
  position on the board, a board at the start of the line and a probe already
  running each say what is wrong instead of searching, and none of them writes;
- **the press end to end** — the menu entry to the engine stub to the comment,
  with the sentence following it and the board left where it was.

The Tk glue in `tcl/windows/engine.tcl` is guarded rather than tested for its
widgets: a missing widget, a missing engine or a driver that refuses to start is a
no-op with a message, never an exception in the middle of a game.

One part of it is not a widget and is tested: **who owns a run**. One pass exists
at a time, so a second engine window pressing Game Review while a review is
searching is refused by the driver, and that refusal must not disturb the window
that started the pass. `tests/tcl/review_driver.tcl` loads `engine.tcl` over its
fake board with the widget commands stubbed, presses from two windows, and checks
that the refused press leaves the first window's Cancel live and its status line
following the pass. A window claims a run only once `::reviewdriver::run` has
actually started it.

## Related

- `docs/move-labels.md` — the label ladder the comments are built on.
- `docs/engine-presets.md` — the presets that own Threads, Hash and the search
  limits.
- `docs/comment-facts.md` — the deterministic facts a comment may state.
