# Move labels

`tcl/tools/move_labels.tcl` turns the engine evaluations around a move into the
word a reader expects: **best**, **excellent**, **good**, **inaccuracy**,
**mistake**, **blunder**. It is the decision layer between a score and a
comment; nothing here searches or calls an engine, the caller supplies the
evaluations.

```
::movelabels::label   0 -300          -> blunder
::movelabels::game    {0 0 0 0 0 -300 -300}   -> excellent excellent excellent excellent blunder excellent
::movelabels::text    blunder          -> the translated word
```

## One measure: what the move cost the game

Losing two pawns in a level position and losing two pawns in an already won one
are different mistakes, and the same centipawn loss means different things at
different points on the curve. So the ladder is measured on the win-percentage
curve, and that curve is the one the rest of the tree already uses:
`::accuracy::winPercent` in `tcl/tools/accuracy.tcl`. The module loads that file
when it is not loaded yet (the engine window otherwise sources it on first use)
rather than keeping a second copy of the formula, so a label and the accuracy
number displayed beside it cannot disagree about the same move.

| Label | Win-percentage drop | At level, roughly |
| --- | --- | --- |
| best | the move the engine chose — short-circuits the ladder | |
| excellent | < 2 | under a fifth of a pawn |
| good | < 5 | about half a pawn |
| inaccuracy | < 10 | about one pawn (1.1) |
| mistake | < 20 | up to about two and a quarter pawns |
| blunder | 20 or more | about two and a quarter pawns and up |

One question is asked, and it is the one a reader cares about: how much of the
chance of winning the game did the move give up. Everything else follows from
it, including what the ladder deliberately does not flag — **a loss the curve
cannot see did not change the game**. In a decided position a piece can be given
away for nothing on the ladder and the move reads `excellent`: at +25.00 a rook
given back reads 0.00, because both ends sit above the ceiling and are read as
the same proved win. Below the ceiling the cost is real: at +9.00 a bishop given
back costs 8.15 and reads `inaccuracy`, a rook 15.1 and `mistake`. The move did
cost something either way, but it did not cost the game, and the review does not
rub it in. The board fact is still recorded and the report still names it (see
*Material, as a fact*), but it does not change the word.

Neither the pair nor the drop is ever negative, so a move that improves the
position cannot be demoted, and neither reads a pair whose halves are not the
same kind of number — a distance to mate, or a proved win — because subtracting
those is a unit error; see *Scores past the ceiling*.

```
::movelabels::label      0 -100   -> inaccuracy   (9.10 points: a pawn at level)
::movelabels::label      0 -300   -> blunder      (25.11 points)
::movelabels::label    127 -144   -> blunder      (24.44 points, the sign with it)
::movelabels::label   -489 -588   -> good         (3.89 points: 99cp, but that game was already lost)
::movelabels::label    735  681   -> excellent    (1.27 points, inside the engine's own spread)
::movelabels::label    900  550   -> inaccuracy   (8.15 points: a piece given away while winning)
```

## Refinements

The six labels read one score pair. Five more read what the move did to the
board and what the engine's other lines were, and are the vocabulary a reader
actually learns from:

| Label | Rule |
| --- | --- |
| forced | only one legal move — not a choice, whatever it costs |
| book | inside the opening (`ply <= 12` by default, `in_book` overrides) and not a mistake. The resolved status gates every later rule too — brilliant and great both use it — so an early novelty marked `in_book 0` is judged on its merits |
| brilliant | the engine's move, out of book, keeps the game (`cp_before <= 500`, `cp_after >= -50`, and its own drop under 5 winning-chance points - an inaccuracy or worse is never brilliant), gives up two points or more that the line does not simply trade back. Nothing is brilliant in a position that was already won (`cp_before >= 150`), unless the line reaches a mate |
| great | the best move beats the second-best by 200cp or more, still keeps the game (`cp_after >= -200`) and gives up no more than 20cp of its own — or a rescue from `-150` to `-50`; never for taking a piece the opponent left hanging, and never in a position that was already won (`cp_before >= 150`) unless the line reaches a mate. Both routes need `fen_before` **and** `played`: the exclusion is evidence, and a missing board cannot be read as "not a free capture", so it blocks the claim rather than passing it |
| miss | already an inaccuracy, mistake or blunder, and it gave up a win: `cp_before >= 150` and `cp_after < 50`, or a mate was there and is gone |

`great` and `brilliant` are withdrawn once the mover is already winning — 1.50
pawns, `::movelabels::WINNING_CP`, which is 63.5% on the win-percentage curve. A move that is the only one
that keeps a won game is not the only one that wins it, and a piece given back in
a won position was never given up for the win. A mate is a mate, so a line that
reaches one is exempt.

## Material, as a fact

The ladder does not read the board. A piece given away while the win is secured
costs a point or two of win percentage, and that is what the label says: the win
is the point, not the pawn count.

The measurement is still made, because it is a fact a reader wants named.
`::movelabels::materialHanded` walks the engine's line from the position the move
reached while that position is not quiet — a capture is available, or a check is
standing — and reports the net material the mover handed over once the exchanges
settle, in centipawns, positive when the mover gave it away. An even exchange of
any length settles at zero (a trade is not a loss), a piece left en prise counts
for exactly what the opponent takes, and a line that ends before quiet — too
short, looping back on itself, or unplayable — claims nothing and answers `""`.
It has no ply budget: the line is the bound.

The report's key moments read it on the moves they select — every move the ladder
called an error, a missed win or a find (`inaccuracy`, `mistake`, `blunder`,
`miss`, `brilliant`, `great`), ordered by the winning chances it swung — so
"gave away a rook" is named wherever such a move is one of them. A move the
ladder calls `best`, `excellent` or `good` is not a candidate, nor is a `book` or
`forced` move, and its material figure is not reported: a
rook given away with the win secured is a fact about the board, not a moment in
the game. What the measurement no longer does is overrule the ladder or rank the
moment.

`::movelabels::refine {label ctx}` takes the base label and a dict:

| Key | Meaning |
| --- | --- |
| `is_best` | the engine chose this move |
| `cp_before`, `cp_after` | evaluations from the mover's view, mate-encoded |
| `cp_loss`, `win_drop` | `::movelabels::cpLoss` / `winDrop` of the two |
| `ply`, `legal_moves`, `in_book` | position context |
| `candidates` | the engine's top evaluations from the mover's view, best first (MultiPV) |
| `played`, `fen_before`, `fen_after`, `pv_after_played` | the move and the board, for the sacrifice and free-capture tests. **Brilliant requires a line**: with no `pv_after_played` there is nothing to show the sacrificed piece is not simply taken, so the claim is not made |

The two board questions come from `::chessboard::hangingMaterial` (what the move
left en prise, net of what it took), `::movelabels::isFreeCapture` (a capture the
opponent handed over) and `::movelabels::isTrivialRecapture` (the line comes back to the
material it started with, within a pawn, in either direction — a line that wins
material is not a trade-back). A "free" capture means nearly the whole value of
the victim, and at least a point, so a recaptured pawn is not one; the victim is
read through `::movelabels::captureVictim`, which knows an en passant capture
takes the pawn beside the destination square rather than a piece on it. Only a
line that can actually be played from the position is evidence: every ply is
checked against the legal moves, and both helpers **fail closed** — an error in
the board work answers 1, so a question the position core could not answer
unlocks neither `great` nor `brilliant`.

## Mate, and the ceiling

A mate is encoded with `::movelabels::mateToCp` at ±100000 (minus 100 per move
of distance, with the distance clamped so every mate stays outside
`MATE_CP_THRESHOLD`), far outside any score a search can return — Stockfish
reports tablebase wins as centipawns in the thousands, so "a big number means
mate" would misread them. Distance 0 is UCI's `mate 0`, the side to move already
mated, and encodes as the largest loss for that side: the move that delivered the
mate is a win of 100% for the mover, and being mated is the largest drop there
is.

Which values are mates is `::movelabels::isMate`, and it is the only answer the
ladder and the token ask: `::seed::label` writes the `[%eval]` the review reads
back, so a second threshold there (it used to be 94000) printed a mate in 61 as
`+939.00` — a score no reader can believe, and not a `#` either. The two facts
modules that print a mate (`::facts::winPct`, the coach's score table) compare
against the same 90000 the encoding starts at.

### Scores past the ceiling

A "centipawn" past `::movelabels::DECISIVE_CP` (±20.00) is not a count of pawns.
It is how an engine reports a win it has proved but cannot yet call a mate:
Stockfish answers `9165` for a position it mates in 13, and the same position
answers `800` with a different hash in hand. Comparing two such numbers, or one of
them with an evaluation, invents a loss that no move made.

`::movelabels::capCp` is the one conversion both readers share — it leaves a mate
alone and reads every other score at the ceiling — and it is applied where an
engine line becomes a score the review reasons on
(`::reviewdriver::lineScore`), so the ladder's pair, the `[%eval]` token in the
comment, a variation's score and the coach's facts all read the same number. What
that leaves a pair is:

- **A mate the mover holds** is a distance to mate, so `cpLoss` does not subtract
  it: giving up a forced mate for a position that still wins is a loss of
  certainty, and the win band measures it (a mate given up for a *level* position
  is still a blunder, and so is walking into one).
- **Both ends in the same proved region** (at or above +20.00, or at or below
  -20.00) are one thing to `cpLoss`: it answers 0 and the curve decides, since two
  proved wins are two ways of saying one thing. A pair that crosses the ceiling is
  a real swing and reads 1000.

The symptom this exists for is a game where `43...Rxf4` read Blunder beside
`[%eval -82.29]`: the ladder was subtracting a mate from a proved win. The mate
half of that is fixed above; the other half is where the pair comes from at all.

### The pair is the pair the comment prints

`::reviewdriver::judge` measures a move as the difference between the position
before it and the position it reached: `before` is the best line's score at the
root, and `after` is the score of the search of the reached position
(`::reviewdriver::results` at `ply`) — the same figure the comment's `[%eval]`
carries, negated to the mover's side. The root's own score for the played move's
line answers instead only when there is no readable successor to use: the pass
never searched the reached position, or it searched it and the engine answered a
bound (`lowerbound`/`upperbound`) rather than a score — a search that never
finished, which is not a verdict. That fallback is the one place the label can
read a root figure, and it is a missing measurement rather than a preference.

The alternative was to prefer that root score whenever the engine had ranked the
move, and it is what produced `43...Rxf4` = Blunder beside `[%eval -82.29]`: the
root ranked `Rc4` first at `5085` and `Rxf4` lower, while the dedicated search of
the position after `Rxf4` answered `8229` for Black. The reader compared `5085`
with `8229` and saw an improvement; the ladder compared `5085` with the root's
ranked figure and saw a loss. One source for both makes that impossible, and it
is the invariant a move the engine's own successor search rates above its best
line has a loss of exactly zero.

## The evidence behind the ceiling

The ceiling is `DECISIVE_CP` (20.00), applied where a score is *read*, not where
it is produced: two engine scores in a decided position can differ by tens of
pawns because a deep search reports a proved win in the thousands, and a hash
state changes which number it reports (the same position answered 5085 warm and
7932 cold in one game).

Whether the score should instead be ceiled in front of the win-percentage curve —
Lichess's shape, whose `Eval.Cp.CEILING` is 1000 — was measured over a 141-game
band-stratified corpus (`scripts/score-cap-study/REPORT.md`). It should not be:
the curve is already flat past 1000 (`winPercent(2000)` is 99.9367, `(5000)` is
100.0000), so an 8200-to-5085 swing moves it 0.0000 points and changes no accuracy
figure; while a ceiling in front of the curve turns a real collapse from +8000 to
+1000 into a **perfect** move (100.00 accuracy at a 1000 ceiling against 89.54
uncapped). Exposure on that corpus is 1.0% of moves at 1000 and 0.03% at 2000, and
the three ceilings produce identical label tallies.

The instability the review *does* have is the search, not the ceiling: the same
position searched again on one thread changed none of 3 244 judged labels, and the
same pass on four threads changed one label in four (25.1%)
(`docs/review-threads.md`).

## Using it

| Proc | Purpose |
| --- | --- |
| `label {before after {isBest 0}}` | one move, both scores from the mover's point of view |
| `game {cps {bestPlies {}}}` | a whole game from one evaluation list (White's view, as `::accuracy::calculate` takes it), judging each ply from its own player's side |
| `forMover {cp mate stm mover}` | an engine score (side to move's view) as the mover sees it |
| `winDrop`, `cpLoss` | the two measurements the ladder is built on |
| `mateToCp`, `isMate`, `capCp` | the mate encoding, and the one score conversion (a mate as a mate, everything else at `DECISIVE_CP`) |
| `refine {label ctx}` | the refined label, from what the move did and the engine's other lines |
| `captureVictim {pos uci}` | the piece a move takes, en passant included |
| `isFreeCapture {fen uci}` | takes a piece standing there for free |
| `isTrivialRecapture {side fen pv fenAfter}` | the line simply trades back |
| `materialHanded {fenBefore fenAfter side pv}` | net material handed over once the exchanges settle, in centipawns; `""` when the line cannot show it |
| `isWinning {cp}`, `praiseClosed {before after}` | already winning (150cp, 63.5% on the curve), and whether praise is withdrawn there |
| `severity {label}` | how bad a label is, on the six ladder words |
| `text {label}` | the translated word for display |

## Translation

The labels returned by `label` are identifiers: what a PGN, a report or a test
stores, and they do not change with the UI language. The words a reader sees
come from `::movelabels::text`, which looks up `MoveLabel<Label>` in
`tcl/lang/*.tcl` — eleven keys, from `MoveLabelBest` to `MoveLabelBook`. A language file
that has not been updated yet still shows the English word through `tr()`'s
fallback to the English table.

## Tests

`tclsh tests/tcl/move_labels.tcl` (also run by the Tcl Tests workflow). The
table pins every break of the ladder from both sides together with the drop it
computes (1.93 points still excellent, 2.02 not; 4.50 good, 5.05 inaccuracy; 9.99
inaccuracy, 10.08 mistake; 19.99 mistake, 20.07 blunder), a property check asserts
that a bigger loss never earns a better label, and the mate transitions are covered
separately. The cases the ladder was argued over are pinned as themselves: 18.a5's
-4.89 to -5.88 is a `good`, 11...c5 is a `blunder`, 40...Nc5 at +7.35 is an
`excellent`, a pawn at level is an `inaccuracy` and three pawns a `blunder`, praise
is withdrawn at +1.50 but not at +1.40, and a forced mate in a won position is
still `great`. The material walk is checked on real boards (a rook given away in a
lost position and in a won one, a piece for a pawn that needs two plies to settle,
an even trade that nets zero, a line too short to settle, an unplayable line) and
the refinement path is checked to leave the label alone in every one of them; 192
checks in all. The mate-and-ceiling rows pin the pair the review actually receives
from a won endgame — a mate before the move, a proved-win score after it — and
assert that no move between two won positions is ever a loss.

## Related

- `docs/comment-facts.md` — the deterministic facts a comment is allowed to
  state, from `tcl/tools/comment_facts.tcl`.
- `docs/review-ui.md` — the engine window's Game Review and Move Comment
  buttons, which is what turns these labels into a game's comments.
- `docs/review-threads.md` — what the pass's thread count costs in
  reproducibility and wall time, and when a re-measurement is owed.
