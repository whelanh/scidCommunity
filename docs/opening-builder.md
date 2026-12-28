# Opening Builder

**Tools > Opening Builder** builds, from the board position, the skeleton of a
repertoire: the lines worth studying, added to the open game there.
It is modelled on ChessBase's *opening surveys*, and its presets are tuned on
real surveys.

Code: `tcl/tools/opening_builder_core.tcl` (pure Tcl: expansion, writing),
`tcl/tools/opening_builder.tcl` (the database provider),
`tcl/tools/opening_builder_ui.tcl` (the dialog). Tests:
`tests/tcl/opening_builder_core.tcl` (synthetic positions) and
`tests/tcl/opening_builder_app.tcl` (a generated database, in the app).

## The model

The **root** is the board position; its probability is 1.

- An opponent's reply multiplies the probability by its share among the
  replies: `p(child) = p × weight(reply)`, the reply's share among the current
  games of your opponents, corrected by all the games ("Which games count").
- My move keeps the probability (`p × 1`): I choose it.

So `p` is the share of games from the root that reach a position, counting
only the opponent's choices. A reply enters the skeleton when `p(child) ≥
pCutoff` and it has at least `minGames` games in the whole database: with
fewer, a habit cannot be told from chance. The most played reply of a
position is the exception: it is the line itself, and goes on down to
`minGamesMine` games.

**The threshold decides where the file branches, not how long a line is**
(`extendMain`, on by default). Where no reply passes the cutoff, the line
goes on with the most played reply, with its own lower `p`, while `p ≥
extendFloor × pCutoff`, until `maxPly` stops it or the reply has fewer than
`minGamesMine` games; it never branches there. As each
reply lowers `p`, a line that was rare to begin with reaches the floor
after a few moves and a main line much later, so the space a line takes
follows its probability; forced moves cost nothing. Without the floor the
lines run until the database has no more games: at Tournament on a
12.6-million-game base, 3...Be7 (2 % of the replies to 1.e4 e5 2.Nf3 Nc6
3.Bc4) went on for 24 plies, to a position with 5 games; with it, for 10.
No count of games or `p` tells where a single survey line ends
("Calibration"), but 105 of the 141 lines of the ChessBase Tournament and
Master surveys made for calibration end above half of their threshold.

My move is the one played most in the "theory" games, those where my side is
rated at least as high as the opponents I prepare for (`oppElo`). That
minimum is never set above `theoryMax` (2400), where too few games are left.
`theoryElo`, 0 by default, sets another minimum. When no move there has
`minGamesMine` games, all the games of the database decide. The minimum has no upper end: in 216
positions of the Italian and the French on a 12.6-million-game base, half
had fewer than 22 games of players rated 1600-1800, and 477 of players
rated 1600 and more. So a low `oppElo` changes my moves little: at 1600 in
18 of 214 positions against a minimum of 2300.

**Which games count.** The current games are those of the last `trendYears`
years whose opponent is rated within `oppSpan` (200) points of `oppElo`, the
"Your opponents' average Elo" of the dialog. A reply weighs its share among
them, drawn towards its share among all the games as if these were `bayesK`
(50) more games (`::obuilder::weights`):

    weight = (n + bayesK · share_all) / (N + bayesK)

with `n` of the `N` current games playing the reply. There is no step: with
thousands of current games they decide alone, so a move of the 1980s goes out
and one that is catching on comes in; with a few dozen the whole database
still has its say. A big database is half beginners'
and old games, and counting them alike lets in replies that these opponents
do not play (3...h6 after 1.e4 e5 2.Nf3 Nc6 3.Bc4: 2.5 % of all the games
of a 12.6-million-game base, 0.2 % of the current ones at 2200) or no longer
play (4...Qe7 after 3...Bc5 4.c3: 3.0 % and 0.9 %). Against weaker opponents
the same rule brings them in: 6...Bg4 in the Giuoco Pianissimo reaches `p`
0.2 % at 2200, 0.6 % at 2000 and 1.5 % at 1800. `minGames` still counts all
the games.

The weight decides which replies enter and in what order; the comment that
lists them gives their shares among all the games, which are the Tree
window's. After 1.e4 e5 2.Nf3 Nc6 3.Bc4 Nf6 4.c3 the same base has 764 games, 28
of them current at 2200: 4...Nxe4 weighs 49 %, because 20 of the 28 have it, and
the comment says 37 %. 4...b6, one of the 28, weighs 1.5 %: `minGames` keeps it
out, since it was played three times in all.

Who the file is for and how big it is are two questions: `oppElo`
does not depend on the coverage, which does not choose my moves either.

**Why the average and not the strongest.** Files for 2100, 2400 and 2800 were
walked with the replies of real opponents (2012-2026, my side following the
file), counting how often a reply was not in it within 10 half-moves:

| File | Met | for 2100 | for 2400 | for 2800 |
| --- | --- | --- | --- | --- |
| Italian, White, Tournament | 2000-2200 | 21 % | 22 % | |
| | 2350-2550 | 11 % | 10 % | |
| Italian, White, Club | 2000-2200 | 52 % | 55 % | 54 % |
| | 2350-2550 | 39 % | 40 % | 44 % |
| French, Black, Club | 2000-2200 | 41 % | 35 % | 43 % |
| | 2350-2550 | 39 % | 25 % | 33 % |

Stronger opponents leave a file less often than average ones, whatever it was
built for. In the two Italian files a higher `oppElo` gains about a point
at best. In the French the
files hold different variations (3...Nf6 or 3...Bb4 against 3.Nc3), so they
compare the openings too. The dialog asks for the average.

**Best-first.** Positions are expanded in order of `p`, so when the line cap
(`maxLines`) is reached the lines left out are the least probable ones,
wherever they are in the tree.

**Every line ends with my move.** A line that stops on my turn (depth,
cutoff, no more replies) gets the move my side plays most there. ChessBase
ends on the opponent's move and leaves the answer open.

**Transpositions.** A position is developed once, where a reader meets it
first (the main line before the variations); every other road to it stops
with a comment `-> 7.Bb2 Nc6 8.e3` (how it goes on), as ChessBase does: in
its surveys 30 positions of 30 with one developed road follow that rule.
While building, a position grows on the first road found, and the moves are
handed over at the end. A second road's `p` and games are added to the node
it joins: if that lets more replies pass the cutoff there, they are added.

**Counting.** A node's games are its parent's games AND a board search of
its position (`sc_filter search ... board ... -filter AND`), so each search
runs on a filter that shrinks down the line. Games that reach a position by
different roads are disjoint sets, so summing at a transposition is exact for
the games that stay inside the tree.

Measured on Lumbra's Gigabase OTB (13.25 M games, laptop) while planning:
a search from scratch takes 7-14 s per position; restricted to the parent's
filter, 1.5 s one move down and 0.04 s three to seven moves down; a whole
survey took 6-75 s (median ~35 s). Node filters hold a byte per game, so at
most `MAX_FILTERS` are kept and the others are rebuilt from an ancestor. The
core gives a node back (`forget`) as soon as nothing below it is left to
expand, and asks for a line's closing move and model game while its games are
still held: the Tournament file of the Italian takes 399 searches instead of
1477, and 20 s instead of 31 on 12.6 million games.

### Progress

The bar shows expanded / (expanded + left), where `left` adds up, over the
open lines, the plies each may still run: 1 + the smallest of ln(games /
minGamesMine), 4 ln(p / (extendFloor x pCutoff)) and the plies up to maxPly. The
progress window works out the expected time from it. On eight builds (three
openings from move 3-5, 1.e4 and the starting position; Club and Tournament,
8-53 s) the bar is on average 5 points of 100 away from the time really
spent; expanded / (expanded + queued), as it was, 24 points: it started near
40 % and stood at 99 % for the last quarter. From the first moves of a game
the bar lags at first, since those positions hold millions of games.

With the cloud evaluation the last 30 % of the bar (`evalPart`) is for the
evaluations of the lines' ends. They are asked for as soon as each line stops,
while others still grow, so that few are missing when the tree is complete.

## Styles

A style picks only my moves; the opponent's replies always follow the
probabilities. Every style keeps to the candidates with `minGamesMine`
games and a score of at least `minScore` (the mover's), and never takes a
move a book marks red or `?` / `?!`. Where no candidate passes both tests, the
score no longer counts; where the book marks every one of them as bad, neither
does the book, so that the line still has a move of mine. Where a style finds
no candidate, the node falls back to Main lines and the dialog says in how
many positions.

| Style | Card text | How it is computed |
| --- | --- | --- |
| Main lines | The moves strong players play most | the most played move in the theory games |
| Trending | What strong players choose most in recent years | the highest share among the theory games of the last `trendYears` years |
| Sidelines | Less played but sound moves | a share between `sideMin` and `sideMax` and a quality at least the main move's: cloud evaluation within ~0.3 of the best; else a green, `!` or `!?` book move; else a bayesian score (shrunk by `bayesK` games towards the node's average) and a performance as high |
| Sharp | Complex positions and decisive results | the fewest draws among the `styleCands` most played, with a score of at least `sharpScore`; kings on opposite wings after `lookPlies` half-moves add 0.1 |
| Gambits | Material given for initiative | the most played of the `styleCands` after which, along the most played continuation, my material balance drops by at least a pawn within `lookPlies` half-moves; a score of at least `gambitScore` and, with the cloud evaluation, not worse than about -0.7 |
| Solid | Quiet positions, exchanges, little risk | among the `styleCands` most played with a score of at least `solidScore`, the most draws, where at least 6 points of material, both sides together, left the board within `lookPlies` half-moves |

Without a book all styles still work: each has a proxy computed from the
tree (and from the cloud evaluation when it is on).

Where a style picks a move other than the Main lines one, the move gets the
comment `Style: Gambits`, and one-move variations follow it, unless they
are already in the file:

- the Main lines move (`Main lines: 54%, 1200 games`, its score and theory
  games);
- the best over the board: the candidate whose players beat their rating
  (`perf − avgElo`) by at least `otbMargin` (60) more than the other
  candidates' players with `otbGames` games, over at least `otbGames` (50)
  games
  (`Best over the board: scores 12% more than the players' ratings
  predict, compared with the other moves (120 games)`: the Elo margin as
  points from an even game, `100/(1+10^(−margin/400)) − 50`);
- with the cloud evaluation, the engine's best candidate, only when the
  evaluation is at least `refDepth` (30) deep and puts it `refGap` (40)
  centipawns ahead of the second line: a shallow or close opening
  evaluation misleads (`Engine's best: +0.4, 0.5 ahead of the next move at
  depth 38`, from White's view).

These references are not grown and do not count as lines.

## Book

- The dialog offers the OpenBook Rich (`.obr`) books, those open in the Book
  window first, then the others of the books folder; then `Elo2400.bin`, which
  comes with the program, and the folder's other Polyglot books. It starts from
  the first of them, so there is a book without having one of one's own.
- An OBR is the best choice: it judges the moves. A ChessBase CTG book can be
  converted with **Tools > Convert CTG to OBR** (`sc_book ctg2obr`).
- An OBR move's colour follows `docs/obr_format.md` section 9 (the Book
  window's `::book::obrColour`). A red move, or one with `?`, `??` or `?!`,
  is never chosen by any style. For Sidelines a book that has the position
  decides the quality: green, or `!`, `!!`, `!?`.
- A Polyglot `.bin` has no symbols or evaluations: its weights are how often
  its players choose a move, in `Elo2400.bin` those over 2400. It gives closing
  moves and does not judge the others. `Elo2400.bin` dates from 2008 or before: when a
  sideline had to be in it, two Club files (Italian, French for Black) lost six
  sound ones, among them 6.Bg5 after 3...Bc5 4.c3 Nf6 5.d3 d6, 845 games; Stockfish
  puts all six within 0.32 of the best move. When being in it was enough,
  half of the new sidelines were 0.4-0.8 worse than the best move.
- Where the database has no games for my closing move, the book gives it
  (green first, then by weight) and the move is commented "book".
- The builder opens its book in slot 6 (`BOOK_SLOT`), apart from the Book
  window's.
- No book is fine: every style has a proxy from the tree.

## Lichess cloud evaluation

On by default in every level: it is free and needs no account. The dialog
says that the positions (FEN) are sent to lichess.org.

- **Sidelines**: a move within `evalMargin` centipawns of the best line is
  sound (this comes before the book and the bayesian score).
- **Gambits**: refused when the move is worse than `gambitEval` for me.
- **End of line**: an evaluation NAG for the position the line ends in, on
  the thresholds of the annotation options (`::informant` +=, +/-, +-):
  `=` `⩲` `±` `+-` and their mirrors. A line that ends in a transposition has
  one too: the evaluation belongs to the position, whatever the moves to it.
- **Closing move** where neither the database nor the book has one: the best
  line's first move, commented "cloud evaluation".

Requests go one at a time with a pause (`EVAL_GAP_MS`) through
`::lichess_eval::cloudEvalAsync` (group `obuilder`), and positions the
build will need are queued early, so the network wait overlaps the database
searches. Answers are cached by position for the session; "no evaluation"
(404) is an answer and cached too. A transport failure, an error body (429)
or no answer within `EVAL_TIMEOUT_MS` stops the requests for the rest of the
build, which goes on without them and says so.

## Critical replies

With `criticals` on (the default, a checkbox beside the level),
replies that fall below the threshold can still enter, with a
short line and a comment naming why. Candidates are the `critCands`
replies with the largest share whose `p` is at least
`critFloor × pCutoff` and that have `minGames` games; at most
`critPerNode` per position and `maxCriticals` per file. The first test
that holds names the reply:

1. **Trap**: who plays it scores well above their rating:
   `perf − avgElo ≥ trapPerf` (150) over at least `critGames` (20) games.
   Comment `Tricky: its players score 180 Elo above their rating`; my answer
   is my best scoring move with `critGames` games.
2. **The natural answer fails**: my most played answer scores less than
   `naturalScore` (half) and another at least `naturalGap` (15 points of
   100) more, both with `critGames` games. Comment `Tricky: the natural c3 scores 43%, d4 63%`; the line gives
   the better answer. The low score alone is not enough: Black
   scores 45 % in most main lines, and that marked half the Winawer.
3. **Only move** (cloud evaluation): the best line leads the second by at
   least `onlyGap` (25) win% points, with Lichess' win% of a score,
   `50 + 50·(2/(1+e^(−0.00368208·cp)) − 1)`. Comment `Tricky: only Nf3 holds`.
4. **Mistake** (cloud evaluation), only when it is worth the space: the
   best line gives me at least `errorCp` (200) **and** either
   - the win is quick and not obvious: I am `quickGain` (2) points of
     material up within `quickPlies` (6) plies of the best line, or it
     mates within them, and the first move neither takes a piece left hanging
     (`::facts::hangingPieces`, tools/comment_facts.tcl) nor is already
     the answer played most with a score of 70% or more; or
   - the position stays sharp after the refutation: another only move two
     plies down the best line, or at most `sharpGames` (30) games with at
     least `sharpDecisive` (70%) decisive results.

   A quick win follows the best line up to the clear advantage, ending on my
   move; a sharp position shows the refutation alone. Comment `Mistake: punish it (+2.5)` (from White's view) and the
   NAG `$143` (worse move).

A trivial punishment (a hanging queen taken) stays out. Critical lines are
not grown further. The count of lines shown during the build leaves the marked
replies out, the one at the end has them.

## Common, but not among your opponents

A reply can be common in the whole database and hardly met by you: 4...Nxd4 in
the Scotch is 8 % of all games and 0.4 % of the recent ones at 2000-2400. Left
out in silence it looks like an oversight, so it is shown with my most played
answer, no further, and the comment `Rare at your level: 0.4% of recent games at
2000-2400, 8.0% of all games` (`Now rare: ...` when `oppElo` is 0). It must

- be at least `rareShare` (5 %) of all the games at the position (0 = none
  is shown);
- reach the threshold if all the games counted alike (`p × share ≥ pCutoff`);
- be played by these opponents today at most `rareRatio` (0.33) times as often;
- have at least `rareGames` (20) games expected among theirs, or its absence
  says nothing.

Without the last three, 60 to 115 replies per Tournament file would qualify.
It has no model game and is not in the comment on the replies.

## Replies strong players avoid

An opponent's reply above the threshold gets the NAG `$143` (worse move)
when the opponents of at least `strongElo` (2400) play it at most
`avoidRatio` (0.1) times as often as everybody does, and its usual share
would have given at least `avoidGames` (20) games of theirs. After 6.O-O in the Giuoco
Pianissimo 6...Bg4 has 7.6 % of all the games of a 12.6-million-game base
and 0.3 % of those: marked. On the 97 positions of six ChessBase surveys
the rule marks 6 of the 165 common replies, none of them in a survey; the
sidelines the surveys include start at a ratio of 0.18.

Not the score: 6...Bg4 scores 37 % because weaker players choose it, which
is what their rating predicts (performance and rating differ by 10 points).
Not the engine: it is only +0.4. The mark does not depend on `oppElo`: the
same move gets it whoever the file is for. Critical replies of the mistake
kind get `$143` too.

An only move that recaptures on the square the reply moved to is not a
critical reply: nobody needs told. The book is not asked: an
engine book's red or `?` marks the moves it will not play, main lines among
them (in Hiarcs 15, 5...d6 in the Giuoco Pianissimo is red).

## Parameters

The coverage (`level`) fills in the fields of Advanced; changing one shows "Custom".
"Your opponents' average Elo" (`oppElo`, default 2200, 0 = every opponent) is beside
it and does not follow it ("Which games count"); nor does
"Write how often each reply is played" (`replyStats`, see "Output") and
"Add rare but dangerous replies" (`criticals`, see "Critical replies").

| Field | Key | What it does |
| --- | --- | --- |
| Probability threshold | `pCutoff` | An opponent's reply is included only if at least this share of the games from the root reaches it. Lower = bigger file. |
| Minimum games | `minGames` | A reply played in fewer games does not enter, unless it is the most played one. |
| Minimum games for my moves | `minGamesMine` | One of my moves is a candidate only if strong players played it at least this many times. With fewer games a line stops. |
| Maximum depth | `maxPly` | Half-moves beyond the root. |
| Maximum lines | `maxLines` | A cap on the number of lines (leaves): the most probable ones stay. The short marked ones (critical replies, those rare among your opponents) come on top. |
| Replies per position | `maxReplies` | How many opponent replies at most for each position. |
| My alternatives | `myAlternatives` | Second choices for my side; each starts at `p × altFactor`, so its lines are shorter. |
| Weight of the alternatives | `altFactor` | See above. |
| Minimum Elo for my moves | `theoryElo` | My moves are picked from the games of players rated at least this; 0 = `oppElo`, up to 2400. |
| Recent years | `trendYears` | How many recent years count as current, for the opponent's replies and for the Trending style. |
| Model games | `modelGames` | Ends every line with a game to learn from, won by my side (a draw where no win is worth much). |
| Continue lines | `extendMain` | Below the threshold a line goes on with the most played reply instead of stopping. |
| How far lines continue | `extendFloor` | A line goes on below the threshold while its `p` is at least this share of the threshold; default 0.5. Higher = shorter lines, the rare ones first; 0 = up to the maximum depth. |

### Presets

| Coverage | `pCutoff` | `minGames` | `minGamesMine` | `maxPly` | `maxLines` | Basis |
| --- | --- | --- | --- | --- | --- | --- |
| Quick prep | 0.1 | 20 | 20 | 8 | 3 | tuned on ChessBase Easy surveys |
| Club | 0.025 | 10 | 10 | 16 | 15 | about the geometric mean of Quick prep and Tournament |
| Tournament | 0.008 | 10 | 3 | 30 | 60 | tuned on ChessBase's surveys and on real builds |
| Encyclopedic | 0.002 | 3 | 3 | 40 | 120 | extrapolated (a quarter of Tournament) |

The names say which replies the file takes in, not who it is for ("Which games count").
Club and Encyclopedic are provisional.

## Calibration

For each ChessBase survey the root was the first node of the trunk that
branches (the moves before it only lead there). On Lumbra's Gigabase OTB the
opponent-only `p` of every reply in the database was computed relative to
that root, and the threshold that best separates the replies the survey
**includes** from those the database has but the survey **leaves out** was
searched for.

| Survey (root) | Level | Lines | Depth after root | Best threshold | Errors |
| --- | --- | --- | --- | --- | --- |
| Italian, White | Easy | 4 | 10 | 0.080 | 3/144 |
| Sicilian, White | Easy | 3 | 8 | 0.082 | 3/107 |
| Scotch, Black | Easy | 4 | 14 | 0.095 | 4/151 |
| Italian, Black | Easy | 6 | 14 | 0.041 | 16/175 |
| Pirc Austrian, White | Tournament | 15 | 22 | 0.013 | 15/239 |
| Alekhine Four Pawns, Black | Tournament | 22 | 20 | 0.010 | 18/135 |
| Ponziani, Black | Tournament | 10 | 20 | 0.015 | 18/97 |
| Grünfeld 5.Bf4, Black | Tournament | 20 | 26 | 0.014 | 45/159 |
| Larsen, Black | Tournament | 69 | 19 | 0.011 | 32/153 |
| English 1...a6, Black (root of 184 games) | Master | 24 | 36 | 0.060 | 11/37 |

- On untouched surveys one threshold on the opponent-only `p` explains
  97-98 % of ChessBase's choices.
- Easy / Tournament ≈ 7× (0.08 against 0.012).
- My moves are almost always the most played (85-95 % of the nodes, also in
  the Fashion and Side Lines styles): the style matters mostly in the first
  choices.
- ChessBase goes on with very few games (median 0-40 games at the leaves), so
  the floor for a line to go on, `minGamesMine`, stays low.
- The Master survey's root is too small to constrain the threshold.

### Tuning the presets

A frozen dump of the reference base around each survey's root (the moves,
games, results, Elo and Elo bands of every node the survey or a low
threshold reaches) stands in for the database, so the builder runs on it
in a second and every preset can be scored. The targets were ChessBase's
Easy surveys for Quick prep and, for Tournament, five repertoire files
enriched by hand, about twice as deep as ChessBase's Tournament surveys,
which stay the lower bound. In the scored runs my moves follow the survey
where it has one, so that the score measures what a preset decides (which
replies, how deep, how many lines) apart from the style.

Two scores, on the nodes below the root:

- **node Jaccard** of the skeleton and the survey, without each line's
  closing move;
- **reply F1**: at the opponent's positions in both trees, the replies both
  include against those only one includes, whatever the length of the
  lines.

| Target | Preset | Node Jaccard | Bound | Reply F1 |
| --- | --- | --- | --- | --- |
| Easy surveys (4) | Quick prep | 0.51 | 0.80 | 0.82 |
| Enriched files (5) | Tournament | 0.16 | 0.43 | 0.68 |
| ChessBase Tournament surveys (9) | Tournament | 0.20 | 0.60 | 0.67 |

The old presets (0.08 / 16 plies / 8 lines and 0.012 / 30 / 30, lines
stopping at the threshold) scored 0.49 and 0.12 node Jaccard, 0.79 and 0.64
reply F1. "Bound" is the best node Jaccard any fixed
depth could reach with the survey's own branching: lines cut or grown to
one depth. The surveys' lines do not end at a depth, a `p` or a number of
games (no threshold on any of them separates the last move of a line from
the moves that go on), and one reply different from the survey's in a long
line costs every node below it. So the node Jaccard of 0.7 aimed for is out
of reach for the enriched files; the reply F1 is what the threshold
controls. The table was made with Tournament at 0.006.
At 0.008 the reply F1 is 0.01 higher on the enriched files, on ChessBase's
Tournament surveys and on those made for calibration, and four real builds
(Scotch, Trompowsky, Catalan, Benoni) are 18 % shorter (1586 moves for 1932).
`minGames` is not tuned beyond the values above: the values the dump
prefers (around 2000 for Quick prep) are counts on a 13-million-game base
and would stop every line on a smaller one. For Tournament 3 and 10 score alike
as the floor of the replies that branch off (reply F1 0.69 and 0.69 on the
enriched files, 0.68 and 0.71 on ChessBase's Tournament surveys, 0.68 and 0.68
on the ones made for calibration); 10 leaves out, in rare positions, moves
played a handful of times.

### Which games count

The same surveys at three levels (Italian for White, French for Black, made
for this purpose) against a 12.6-million-game base: which of the replies
with at least 3 games, the most played one aside, does ChessBase include?
F1 of the best threshold on `p`:

| Games counted | Club | Tournament | Master |
| --- | --- | --- | --- |
| all | 0.72 | 0.65 | 0.66 |
| opponent 1800+, any year | 0.79 | 0.69 | 0.69 |
| last 5 years, any opponent | 0.82 | 0.72 | 0.65 |
| last 5 years, opponent 1800+ | 0.87 | 0.73 | 0.68 |
| last 5 years, opponent about 2200 | 0.87 | 0.73 | 0.69 |
| last 5 years, opponent about 2000 | 0.86 | 0.69 | 0.67 |
| last 5 years, opponent about 1800 | 0.78 | 0.64 | 0.64 |

- The choice is not delicate: 3 to 10 years and 1600 to 2200 stay within 0.04
  of the 1800+ row.
- `bayesK` 50 is the best or level with it at the presets' thresholds (reply
  F1 0.60, 0.72 and 0.67 for Club, Tournament and Master at 2200, with
  `minGames`): from 25 to 100 the difference is below 0.03, at 500 Master is
  down to 0.62. A step (the current games alone where there are 100, all of them
  elsewhere) scores 0.59, 0.71 and 0.66; drawing the current games first
  towards those of any opponent in the same years gives no more.
- One window of 200 points on each side does as well as five Elo bands
  averaged with weights (0.86, 0.72, 0.69 at 2200), at one search per
  position instead of five. "About 2200" was measured on 2000 and more.
- A second threshold on a reply's share relative to the most played one,
  or on its share at the position, adds at most 0.02: it is not used.
- Nine other Tournament surveys, several of them retouched by hand, do not
  tell the first four rows apart (0.55 to 0.59).

### How far lines continue

The Italian for White at Tournament, Main lines style, 12.6-million-game
base: plies a line runs after the last position where it branched off
(median), by its `p` there. With the Solid style 0.5 takes the
file from 441 to 406 moves and leaves the medians as they are (7, 5 and 5).

| `extendFloor` | Moves | `p` 3 % and more | 1-3 % | below 1 % |
| --- | --- | --- | --- | --- |
| 0 or 0.1 | 469 | 9 | 7 | 5 |
| 0.25 | 449 | 9 | 7 | 5 |
| 0.5 | 411 | 9 | 6 | 3 |
| 1 | 347 | 9 | 3 | 3 |

## Output

The lines go into the open game at the board position, in its main line or in
a variation, as if they were entered by hand (`::obuilder::tree::writeGame`).
So a choice of the builder can be answered with another move and built again
from there, in another style, and the user promotes what they prefer.

- **The build does not look at the moves after the position.** The same
  position and options give the same lines in an empty game and in a full
  one; the game matters only when they are written.
- A move the game has is followed; at the end of a line the line goes on;
  anywhere else the move becomes a variation. Nothing is removed, moved or
  promoted. Comments go after those of the game, unless it has them already;
  symbols go only on moves without any.
- The whole build is one change for Undo. A cancelled one writes nothing. The
  position on the board does not change, and saving the game is the user's.
- Not `sc_game merge`: where a line transposes into a position the game has
  elsewhere, it may add the moves there instead of where the user is.
- A game without `White`, `Black` and `Event` gets `Event "White/Main
  lines/Tournament"` (colour / style / level), `White` the opening's name at
  the root (ECO book), `Black` the moves to the root, the `Date` and, if it has
  no tags beyond the standard ones (`sc_game tags get Extra` is empty),
  `Annotator "Opening Builder"`.
- The most probable reply is written first, then the others in order of their
  weight at the position.
- **Shares of the replies** (`replyStats`, on by default, a checkbox beside
  the level): where the opponent has more than one reply in the file, the
  comment after my move lists them, `4. c3 {Nxe4 37%, Bc5 30% (764 games)}`, in
  the order of the lines: their shares among all the games at the position, the
  Tree window's ("Which games count"). A reply listed before one with a higher
  share says why, `c5 40% (recently ahead of e5), e5 60%`. The
  Club file of the Italian has 10 such comments. They are a snapshot of the day
  of the build.
- **Model game** (`modelGames`, on by default) at the end of every line except
  those of rare replies and those that end in a pointer to a transposition, from
  the games of the line's last node ("Model games"). Written "Carlsen 2837 - So
  2745, 2025 1-0 (75)".
- The comments are plain text, like the user's own: a merge of games keeps
  them, unlike those of Game Review and its coach.

### Model games

The game to learn from is the one with the most points among the 100 strongest
wins of my side and the 100 strongest draws at the line's end
(`::obuilder::modelScore`), then the most recent. The points are Elo points:

| What | Points |
| --- | --- |
| The player on my side, and the average of the two | half of each |
| The year | 10 for each year: ten years are worth 100 Elo points |
| Fewer than 20 moves | -200 |
| A draw | -600: it is chosen only where no win is worth much |

- My side's Elo counts up to 200 points above the opponent's: a win against a
  much weaker player shows little.
- A player without a rating counts as 2000, as in the simultaneous displays of
  a world champion; a game without a year as one of 1980.
- Never a game my side lost.
- The time control does not count: databases seldom record it (none of 4000
  games taken at random from a 12.6-million-game base), and the event's name is
  no reliable sign of it.
