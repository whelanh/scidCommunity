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

## Two bands, and the worse one

Losing two pawns in a level position and losing two pawns in an already won one
are different mistakes, and the same centipawn loss means different things at
different points on the curve. So the ladder is measured on the win-percentage
curve, and that curve is the one the rest of the tree already uses:
`::accuracy::winPercent` in `tcl/tools/accuracy.tcl`. The module loads that file
when it is not loaded yet (the engine window otherwise sources it on first use)
rather than keeping a second copy of the formula, so a label and the accuracy
number displayed beside it cannot disagree about the same move.

The curve alone is not enough, though, because it saturates. Past about four
points, 99 centipawns move it under four points: a decided position can lose a
piece and still fall inside the "good" window. So the ladder is the **worse** of
two bands — the win-percentage band above, and the same ladder read off the
centipawns — and the position's score can no longer buy a better word for the
move.

| Label | Win-percentage band | Centipawn band |
| --- | --- | --- |
| best | the move the engine chose — short-circuits both bands | |
| excellent | drop < 2 | loss < 25 × s |
| good | drop < 5 | loss < 50 × s |
| inaccuracy | drop < 10 | loss < 200 × s, never past 300 |
| mistake | drop < 20 | loss < 300 |
| blunder | anything larger | anything larger |

The centipawn band is read at a spacing `s` that widens with the position. `s` is
exactly 1.0 up to ±1.50, then rises linearly to 3.0 at the 20.00 ceiling and stays
there. The reason is measured rather than aesthetic: asked the same position twice
from different hash states, the engine answers within 18 centipawns at even (p90)
and 85 around +5 to +10 — a 4.7× spread — so a threshold fixed in centipawns is a
threshold in noise units that silently tightens as the game gets decided. Widening
the band there is what stops a 30-centipawn shrug in a won position being scored as
a decision. It is deliberately set below the measured 4.7× (3.0 at the ceiling), and
every position that is not yet won reads exactly the ladder it read before.

Only the two small bands move. The mistake/blunder edge stays at an absolute 300
centipawns, because ~85 centipawns of hash noise cannot flip a seven-pawn swing
anywhere: there is nothing there for a scale to answer, and a blunder stays a blunder
in a won position. The inaccuracy band stretches with `s` but is clamped below that
edge, so the ordering cannot invert — which is the answer to "is 200 too generous":
at level it never decides (the win band is stricter and calls 200 centipawns a
mistake), and where it did decide — decided positions — it now stretches to 300 and
stops.

Both bands are loss functions and neither is ever negative, so a move that
improves the position cannot be demoted by the pair. Neither reads a pair whose
halves are not the same kind of number — a distance to mate, or an engine's
proved-win score — because subtracting those is a unit error; see *Scores past the
ceiling*. A level position is decided
by the win-percentage band exactly as before, because that band is the stricter
one there; the centipawn band is the stricter one where the curve has flattened
(a 60 centipawn loss is `good` at +5.00 and `inaccuracy` at level), and the
widening above +1.50 keeps it from inventing decisions inside the engine's own
spread.

```
::movelabels::label   -489 -588   -> inaccuracy   (99cp lost, the curve moves 3.89)
::movelabels::label    735  681   -> good         (54cp lost at +7.35, inside the band's spacing there)
::movelabels::label    500  440   -> good         (60cp lost, s = 1.38, so the good band ends at 69)
::movelabels::label      0  -50   -> inaccuracy   (s = 1.0: not yet won, so the settled ladder)
::movelabels::label      0  -49   -> good         (both bands agree)
```

## Refinements

The six labels read one score pair. Five more read what the move did to the
board and what the engine's other lines were, and are the vocabulary a reader
actually learns from:

| Label | Rule |
| --- | --- |
| forced | only one legal move — not a choice, whatever it costs |
| book | inside the opening (`ply <= 12` by default, `in_book` overrides) and not a mistake. The resolved status gates every later rule too — brilliant, great, the material rule and the blunder upgrade all use it, so an early novelty marked `in_book 0` is judged on its merits |
| brilliant | the engine's move, out of book, keeps the game (`cp_before <= 500`, `cp_after >= -50`, `cp_loss <= 20`), gives up two points or more that the line does not simply trade back. Nothing is brilliant in a position that was already won (`cp_before >= 150`), unless the line reaches a mate |
| great | the best move beats the second-best by 200cp or more and the position is still playable — or a rescue from `-150` to `-50`; never for taking a piece the opponent left hanging, and never in a position that was already won (`cp_before >= 150`) unless the line reaches a mate. Both routes need `fen_before` **and** `played`: the exclusion is evidence, and a missing board cannot be read as "not a free capture", so it blocks the claim rather than passing it |
| miss | already an inaccuracy, mistake or blunder, and it gave up a win: `cp_before >= 150` and `cp_after < 50`, or a mate was there and is gone |

`great` and `brilliant` are withdrawn once the mover is already winning — +1.50 on
the win-percentage curve, `::movelabels::WINNING_CP`. A move that is the only one
that keeps a won game is not the only one that wins it, and a piece given back in
a won position was never given up for the win. A mate is a mate, so a line that
reaches one is exempt.

### Material handed over

A board loss of 300cp or more with a win-chance drop of 12 or more is a blunder
even when the curve rounds under the line: near the ends of the curve the two
scales disagree, and the board loss is the fact that does not move. **Precedence:**
a move that gave up a win is decided first and reported as `miss` — +3.00 to 0.00
is a missed win, not a blunder — so the blunder upgrade only sees what is left.

The upgrade is a score difference, so in a decided position it cannot see
material at all: the curve has flattened, and 300 centipawns of a 900-point lead
is a small drop. So there is a third measure, and it reads the board:

| Handed over | Floor |
| --- | --- |
| 200 centipawns of net material (a piece for a pawn) | mistake |
| 500 centipawns (a rook or more) | blunder |

Three conditions keep it honest, and each one fails closed:

- **The saturated region only**: `abs(cp_before) >= 500`. A level or moderately
  imbalanced position is left to the engine's own price, which is authoritative
  there — a piece given for a pawn with a steady evaluation is not an error.
- **The engine's veto**: no claim when the evaluated loss is under 50 centipawns
  (`SOUND_LOSS`). The compensation is real and the engine has already priced it,
  so a sacrifice it approves of stays `good`. The veto reads an **uncapped** pair
  (`::movelabels::vetoLoss`): `cpLoss` is the ladder's measure and abstains past
  `DECISIVE_CP`, where a proved win is not a pawn count, but a pair clamped to the
  ceiling cancels itself out — two proved wins answer "no cost" however far the
  hung piece moved the score, which is the one region the board rule exists for.
  A pair with a mate on either side keeps `cpLoss`'s mate-aware answer.
- **A shown settlement**: `::movelabels::materialHanded` walks the engine's line
  from the position the move reached, and compares the material balance with the
  position before the move. The walk continues while the position is not quiet —
  a capture is available, or a check is standing — and stops at the first quiet
  position. It has no ply budget: the line is the bound, and an arbitrary depth is
  the defect an earlier punishment walk had. If the line ends before quiet, is
  too short to show the settlement, loops back to a position it has already
  visited, or contains a move the board refuses, the answer is "no claim" and the
  ladder label stands.

That is what makes an even exchange of any length settle at zero (a trade is not
a loss) and a piece left en prise count for exactly what the opponent takes. The
figure is the settled material, in centipawns, positive when the mover gave it
away — the same measurement ranks key moments, so there is one walker and one
scale, not two.

`::movelabels::refine {label ctx}` takes the base label and a dict:

| Key | Meaning |
| --- | --- |
| `is_best` | the engine chose this move |
| `cp_before`, `cp_after` | evaluations from the mover's view, mate-encoded |
| `cp_before_raw`, `cp_after_raw` | the same pair before the ceiling, for the material rule's veto; they default to the clamped pair |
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
that leaves the ladder is:

- **A mate the mover holds** is a distance to mate, so `cpLoss` does not subtract
  it: giving up a forced mate for a position that still wins is a loss of
  certainty, and the win band measures it (a mate given up for a *level* position
  is still a blunder, and so is walking into one).
- **Either side at the ceiling** means "won", so the cp band abstains there too
  and the win band decides. The board rule still speaks, on its own measured loss
  (`SOUND_LOSS`), which is how a piece hung in a +25.00 position stays a mistake.
  That veto is the one reader of an uncapped pair: a difference of clamped scores
  cancels itself out, so `::movelabels::vetoLoss` reads the raw pair to answer
  "did the engine see this cost something" (`::reviewdriver::lineRawScore`).

The symptom this exists for is a game where `43...Rxf4` read Blunder beside
`[%eval -82.29]`: the ladder was subtracting a mate from a proved win. The mate
half of that is fixed above; the other half is where the pair comes from at all.

### The pair is the pair the comment prints

`::reviewdriver::judge` measures a move as the difference between the position
before it and the position it reached: `before` is the best line's score at the
root, and `after` is the score of the search of the reached position
(`::reviewdriver::results` at `ply`) — the same figure the comment's `[%eval]`
carries, negated to the mover's side. Only when the pass never searched the
reached position does the root's own score for the played move's line answer
instead.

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

The instability the review *does* have is the search, not the ceiling: one thread
repeats byte-identically while four threads change one move's label in four
between runs (`docs/review-threads.md`, `scripts/score-cap-study/threads.md`).

## Using it

| Proc | Purpose |
| --- | --- |
| `label {before after {isBest 0}}` | one move, both scores from the mover's point of view |
| `game {cps {bestPlies {}}}` | a whole game from one evaluation list (White's view, as `::accuracy::calculate` takes it), judging each ply from its own player's side |
| `forMover {cp mate stm mover}` | an engine score (side to move's view) as the mover sees it |
| `winDrop`, `cpLoss` | the two measurements the ladder is built on |
| `vetoLoss` | the material rule's veto loss, on an uncapped pair |
| `mateToCp`, `isMate`, `capCp` | the mate encoding, and the one score conversion (a mate as a mate, everything else at `DECISIVE_CP`) |
| `refine {label ctx}` | the refined label, from what the move did and the engine's other lines |
| `captureVictim {pos uci}` | the piece a move takes, en passant included |
| `isFreeCapture {fen uci}` | takes a piece standing there for free |
| `isTrivialRecapture {side fen pv fenAfter}` | the line simply trades back |
| `materialHanded {fenBefore fenAfter side pv}` | net material handed over once the exchanges settle, in centipawns; `""` when the line cannot show it |
| `isWinning {cp}`, `praiseClosed {before after}` | already winning (+1.50), and whether praise is withdrawn there |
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
table pins every boundary of both bands from both sides together with the drop it
computes (1.93 points still excellent, 2.02 not; 4.50 with a 49cp loss good and
the same drop past half a pawn an inaccuracy; 9.99 inaccuracy, 10.08 mistake;
19.99 mistake, 20.76 blunder), a property check asserts that a bigger loss never
earns a better label, `cpScale` is pinned at 1.0 through +1.50, at 3.0 from the
ceiling out, symmetric and monotone between, and the mate transitions are covered
separately. A
regression grid walks every centipawn of a level position and of +1.50 and
compares the answers with the ladder as it stood before the two bands, so the one
window the change deliberately moves — a loss between half a pawn and a pawn that
used to ride in on a small drop — is the only one that differs. The symptoms the
change exists for are pinned as themselves: 18.a5's -4.89 to -5.88 is an
inaccuracy, a 60cp loss is an inaccuracy at +5.00 as well as at +9.00, praise is
withdrawn at +1.50 but not at +1.40, and a forced mate in a won position is still
`great`. The material walk is checked on real boards (a rook given away in a lost
position and in a won one, a piece for a pawn that needs two plies to settle, an
even trade that nets zero, a line too short to settle, an unplayable line) as
well as on fixed contexts; 237 checks in all. The veto's own rows pin the dead
zone it had: a clamped pair past the ceiling measures no cost while the raw pair
measures 700, so a rook hung in a proved-win position is a `blunder` again while
a raw loss under `SOUND_LOSS` still leaves the label alone. The mate-and-ceiling
rows pin the pair the review actually receives from a won endgame — a mate before
the move, a proved-win score after it — and assert that no move between two won
positions is ever a loss.

## Related

- `docs/comment-facts.md` — the deterministic facts a comment is allowed to
  state, from `tcl/tools/comment_facts.tcl`.
- `docs/review-ui.md` — the engine window's Game Review and Move Comment
  buttons, which is what turns these labels into a game's comments.
- `docs/review-threads.md` — what the pass's thread count costs in
  reproducibility and wall time, and when a re-measurement is owed.
