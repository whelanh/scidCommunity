# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# move_labels.tcl -- the label ladder, in tclsh.
#
#   tclsh tests/tcl/move_labels.tcl
#
# The ladder is a threshold table, so the tests are a table too: one row per
# boundary that decides a label, plus the mate transitions that no centipawn
# table can express. A property check pins the one thing a table cannot: a
# bigger loss never earns a better label.

set fails 0
set checks 0
proc check {label cond {detail ""}} {
    incr ::checks
    if {$cond} {
        puts "  ok   $label"
    } else {
        incr ::fails
        if {$detail eq ""} { puts "  FAIL $label" } else { puts "  FAIL $label -- $detail" }
    }
}
proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "got '$got' want '$want'"
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl tools accuracy.tcl]
source [file join $root tcl tools move_labels.tcl]

puts "labels"

# The best move is best whatever the score did: the label says the move was the
# engine's choice, not that the position stayed good.
checkEq "the engine's own move is best" [::movelabels::label -900 -900 1] best

# Table: {before after expected drop expected}, both from the mover's point of
# view. The drop is pinned with the label so a threshold cannot drift silently:
# each pair sits just inside or just outside a boundary of the ladder. The ladder
# is the worse of two bands, so a pair can be decided by the centipawn band while
# the win-percentage drop is small - `20 -> -30` is exactly that case, half a pawn
# in a level position.
set table {
    {20   18    excellent  0.18}
    {20   0     excellent  1.84}
    {20   -10   good       2.76}
    {20   -30   inaccuracy 4.60}
    {20   -50   inaccuracy 6.43}
    {0    -49   good       4.50}
    {0    -99   inaccuracy 9.01}
    {0    -110  inaccuracy 9.99}
    {0    -111  mistake   10.08}
    {0    -230  mistake   19.99}
    {0    -240  blunder   20.76}
    {900  880   excellent  0.26}
    {900  850   good       0.68}
    {-900 -950   good       0.57}
}
foreach row $table {
    lassign $row b a want wantDrop
    checkEq "label $b -> $a" [::movelabels::label $b $a] $want
    set drop [::movelabels::winDrop $b $a]
    check "drop $b -> $a is $wantDrop" \
        [expr {abs($drop - $wantDrop) < 0.02}] "got [format %.2f $drop]"
}

# A won position reads the centipawn band at a wider spacing (cpScale), because
# the engine's own answer moves by ~85 cp at +5 to +10 between two hash states,
# against ~18 cp at even (the study's two arms, 11 665 positions). Half a pawn in
# a won position is inside that spread; twenty centipawns is not even the band.
# At level the same losses keep the settled answers, which is the contrast the
# next block pins.
check "a won position reads half a pawn as good, not inaccuracy" \
    [expr {[::movelabels::label 900 850] eq "good"}]
check "the same drop with a 20cp loss is excellent" \
    [expr {[::movelabels::label 900 880] eq "excellent"}]
check "and a level position keeps half a pawn at inaccuracy" \
    [expr {[::movelabels::label 0 -50] eq "inaccuracy"}]

# The boundaries themselves, in both directions, at a level position - where the
# two bands meet, a 4.50 point drop being a 49 centipawn loss.
check "a 1.93 point drop is still excellent" \
    [expr {[::movelabels::winDrop 0 -21] < 2 && [::movelabels::label 0 -21] eq "excellent"}]
check "a 2.02 point drop is not" \
    [expr {[::movelabels::winDrop 0 -22] >= 2 && [::movelabels::label 0 -22] eq "good"}]
check "a 4.50 point drop with a 49cp loss is still good" \
    [expr {[::movelabels::label 0 -49] eq "good"}]
check "the same drop past half a pawn is an inaccuracy" \
    [expr {[::movelabels::label 0 -50] eq "inaccuracy"}]
check "a 5.05 point drop is an inaccuracy" \
    [expr {[::movelabels::label 0 -55] eq "inaccuracy"}]

# (a) The reported symptom: 18.a5 in the 2026-12-05 game gives up 99 centipawns,
# -4.89 to -5.88, and the saturated curve moves 3.89 points for it. The win band
# says good; the centipawn band says inaccuracy; the worse band is the label, so
# the position's score can no longer buy a better word for the move.
check "the saturated curve no longer buys a better word" \
    [expr {[::movelabels::winDrop -489 -588] < 5 \
        && [::movelabels::label -489 -588] eq "inaccuracy"}]

# The owner's other confirmed answer, kept as itself: 11...c5 swings 271cp (Black
# +1.27 to -1.44) and 24.4 points of winning chances. Both bands call it a
# blunder, and the pass hands it exactly this pair.
check "11...c5 stays a blunder" \
    [expr {[::movelabels::cpLoss 127 -144] == 271 \
        && [::movelabels::label 127 -144] eq "blunder"}]

# (b) The same three losses at +5.00 and at +9.00, where the curve is nearly
# flat. The centipawn band there is read at 1.38x and 1.81x (cpScale), so a 30cp
# loss is inside the band's own excellent spacing rather than a label about a
# position that is already decided - and the 99cp loss is still an inaccuracy,
# which is the point the ladder keeps: the band widens, it does not close.
foreach {base after want} {
    500  470  excellent
    500  440  good
    500  401  inaccuracy
    900  870  excellent
    900  840  good
    900  801  inaccuracy
} {
    checkEq "at $base, $after is $want" [::movelabels::label $base $after] $want
}

# (d) The regression guard for the band change: a level position has to answer
# exactly what it answered before, because the win band is the stricter one
# there. `oldLabel` is the ladder as it stood (the win band alone, the centipawn
# loss guarding the two best words), and the grid walks every centipawn of the
# two bases. The one row the change deliberately moves is a loss between half a
# pawn and a pawn that used to ride in on a small win-percentage drop; anywhere
# else a difference is a regression, and it is printed.
proc oldLabel {before after} {
    set drop [::movelabels::winDrop $before $after]
    set loss [::movelabels::cpLoss $before $after]
    if {$drop < 2 && $loss < 50} { return excellent }
    if {$drop < 5 && $loss < 100} { return good }
    if {$drop < 10} { return inaccuracy }
    if {$drop < 20} { return mistake }
    return blunder
}
set floored {}
foreach base {0 150} {
    set unchanged 1
    for {set after $base} {$after >= [expr {$base - 500}]} {incr after -1} {
        set old [oldLabel $base $after]
        set new [::movelabels::label $base $after]
        if {$old eq $new} { continue }
        set loss [::movelabels::cpLoss $base $after]
        set drop [::movelabels::winDrop $base $after]
        if {$old eq "good" && $new eq "inaccuracy" && $loss >= 50 && $loss < 100 && $drop < 5} {
            lappend floored [list $base $after $loss]
            continue
        }
        set unchanged 0
        puts "    ($base -> $after was $old, is now $new)"
    }
    check "every boundary at $base is unchanged except the centipawn floor" $unchanged
}
# The floor has to be exactly the half-pawn-to-a-pawn window: every row it moves
# is a loss between 50 and 99 centipawns, and it moves at least one.
set insideWindow 1
foreach row $floored {
    lassign $row b a loss
    if {$loss < 50 || $loss >= 100} { set insideWindow 0 ; puts "    (floored $b -> $a at $loss)" }
}
check "the centipawn floor is a half pawn to a pawn" \
    [expr {[llength $floored] > 0 && $insideWindow}] "moved [llength $floored] rows"

# The same two bases as an explicit table, so a reader can see what "unchanged"
# means without running the grid: every boundary of both bands, at 0.00 and at
# +1.50, on both sides.
set boundaries {
    {0     0     excellent}
    {0     -21   excellent}
    {0     -22   good}
    {0     -49   good}
    {0     -50   inaccuracy}
    {0     -110  inaccuracy}
    {0     -111  mistake}
    {0     -230  mistake}
    {0     -231  blunder}
    {150   150   excellent}
    {150   127   excellent}
    {150   126   good}
    {150   101   good}
    {150   100   inaccuracy}
    {150   38    inaccuracy}
    {150   37    mistake}
    {150   -71   mistake}
    {150   -72   blunder}
}
foreach row $boundaries {
    lassign $row b a want
    checkEq "boundary $b -> $a" [::movelabels::label $b $a] $want
    set old [oldLabel $b $a]
    if {$old ne $want} {
        # The row the floor deliberately moves: exactly half a pawn, which used to
        # ride in on a small win-percentage drop.
        checkEq "$b -> $a is floored, not regressed" [list $old $want] {good inaccuracy}
        continue
    }
    checkEq "$b -> $a unchanged from the old ladder" $old $want
}

# The scale widens the two small bands only. A 350cp loss is a blunder at level and
# a blunder at the ceiling: 85cp of hash noise cannot flip a seven-pawn swing, so
# the mistake/blunder edge stays absolute and the inaccuracy band never crosses it.
checkEq "350cp at level is a blunder" [::movelabels::label 0 -350] blunder
checkEq "and 350cp just under the ceiling is still a blunder" \
    [::movelabels::label 1900 1550] blunder
checkEq "299cp there is the widest inaccuracy" [::movelabels::label 1900 1601] inaccuracy
checkEq "and 300cp there is a blunder, so no mistake band is left" \
    [::movelabels::label 1900 1600] blunder
# A score at or past the ceiling is a proved win, not a pawn count, so the pair
# carries no centipawn loss at all: the band abstains and the win band answers.
checkEq "a pair past the ceiling has no centipawn loss" [::movelabels::cpLoss 2000 1650] 0

# The scale itself: 1.0 through the winning window and exactly that through zero,
# rising to 3.0 at the ceiling and flat beyond it (a mate encoding included), and
# monotone in between - a band read at a narrower spacing as the position gets
# decided would be worse than a fixed one.
foreach {cp want} {0 1.0 150 1.0 -150 1.0 2000 3.0 5000 3.0 98700 3.0} {
    check "cpScale $cp is $want" \
        [expr {abs([::movelabels::cpScale $cp] - $want) < 0.0001}] "[::movelabels::cpScale $cp]"
}
check "cpScale rises between +1.50 and the ceiling" \
    [expr {[::movelabels::cpScale 500] > [::movelabels::cpScale 300] \
        && [::movelabels::cpScale 900] > [::movelabels::cpScale 500]}]
checkEq "and it is symmetric" \
    [list [::movelabels::cpScale -900] [::movelabels::cpScale 900]] \
    [list [::movelabels::cpScale 900] [::movelabels::cpScale 900]]

# A mate is worth 100%, so losing one is the biggest drop there is; keeping the
# same mate is no loss at all.
set m3 [::movelabels::mateToCp 3]
set m2 [::movelabels::mateToCp 2]
set mNeg [::movelabels::mateToCp -3]
checkEq "delivering a mate stays excellent" [::movelabels::label $m3 $m2] excellent
checkEq "walking into a mate is a blunder" [::movelabels::label 0 $mNeg] blunder
checkEq "losing a won mate is a blunder" [::movelabels::label $m3 0] blunder
check "a mate score is recognised as a mate" [::movelabels::isMate $m3]
check "a tablebase centipawn score is not a mate" \
    [expr {![::movelabels::isMate 9165]}]

# UCI's `mate 0` is the side to move already mated, so it is the largest loss
# for that side - and the largest win for the mover who delivered it. Read as a
# win for the side to move, it made the move that delivered the mate a blunder.
set m0 [::movelabels::mateToCp 0]
check "mate 0 is a loss for the side to move" \
    [expr {$m0 == -100000}] "got $m0"
checkEq "mate 0 from the mover's own side is a loss" \
    [::movelabels::forMover {} 0 w w] -100000
checkEq "mate 0 delivered to the opponent is a win for the mover" \
    [::movelabels::forMover {} 0 b w] 100000
checkEq "the move that delivers mate is not blamed for it" \
    [::movelabels::label $m3 [::movelabels::forMover {} 0 b w]] excellent
checkEq "being mated by the opponent's move is a blunder" \
    [::movelabels::label 0 [::movelabels::forMover {} 0 w w]] blunder

# Opposite signs are the mover going from being mated to mating. A legal move
# cannot produce that pair - a mover already mated has no move to play - but
# cpLoss and winDrop are public and are documented as the amount given up, so an
# improvement must not read as the maximum loss. The reverse direction, throwing
# a mate away, still does.
set mLost [::movelabels::mateToCp -3]
set mWon [::movelabels::mateToCp 3]
checkEq "an improvement between mate scores loses nothing" \
    [::movelabels::cpLoss $mLost $mWon] 0
checkEq "an improvement between mate scores is no drop" \
    [::movelabels::winDrop $mLost $mWon] 0.0
checkEq "and is not labelled a blunder" \
    [::movelabels::label $mLost $mWon] excellent
checkEq "losing a mate in a mate-to-mate pair is still a blunder" \
    [::movelabels::label $mWon $mLost] blunder

# The pair the owner's game supplied, and the reason the bands read units: the
# engine searched the position before the move as a mate, and the position after
# it as a number in its proved-win region. Subtracting a distance to mate from an
# evaluation made a move that kept the mate a thousand-centipawn blunder, and the
# commentary built from the same verdict invented a collapse.
set m17 [::movelabels::mateToCp 17]
set m13 [::movelabels::mateToCp 13]
checkEq "giving up a forced mate for a proved win is no loss" \
    [::movelabels::cpLoss $m17 8229] 0
checkEq "and is not what the ladder calls it" \
    [::movelabels::label $m17 8229] excellent
checkEq "a mate kept for a longer mate is no loss" \
    [::movelabels::label [::movelabels::mateToCp 12] 9165] excellent
# ... while a mate given up for a level position is still the largest drop there
# is, and walking into a mate is still a blunder, in either order of the pair.
checkEq "a mate given up for a level position is a blunder" \
    [::movelabels::label $m13 0] blunder
checkEq "walking into a mate from a lost position is a blunder" \
    [::movelabels::label -796 [::movelabels::mateToCp -12]] blunder

# The engine's proved-win region: 9165 is not 91.65 pawns, and the same position
# answers 800 with a different hash in hand. Two scores past the ceiling are two
# ways of saying "won", so the pair cannot be a forty-pawn loss - and the ceiling
# is where the ladder and the [%eval] token both read a score.
check "a proved win reads at the ceiling" \
    [expr {[::movelabels::capCp 9165] == $::movelabels::DECISIVE_CP}]
check "a mate is not capped" [expr {[::movelabels::capCp $m17] == $m17}]
check "an ordinary score is untouched" [expr {[::movelabels::capCp -489] == -489}]
checkEq "won before, won now is no loss" [::movelabels::cpLoss 5085 8229] 0
checkEq "and reads excellent" [::movelabels::label 5085 8229] excellent
check "a proved win traded for +7.96 is not a mistake or a blunder" \
    [expr {[::movelabels::severity [::movelabels::label 8186 796]] <= 3}]

# The property the ceiling exists to keep: two scores past it are two ways of
# saying "won", so a move between them is never a loss at all.
set noFalseLoss 1
foreach before {2001 5000 9165 20000} {
    foreach after {2000 5000 8229 20000} {
        set l [::movelabels::label $before $after]
        if {$l ne "excellent"} {
            set noFalseLoss 0
            puts "    ($before -> $after read $l)"
        }
    }
}
check "no move between two proved wins is a loss" $noFalseLoss

# Every mate, however far off, has to stay outside MATE_CP_THRESHOLD: a mate in
# 101 used to encode to 89900 and be scored on the centipawn curve as if it were
# an ordinary evaluation.
set farMates 1
foreach d {1 2 3 50 99 100 101 102 200 1000 -100 -101 -1000} {
    set cp [::movelabels::mateToCp $d]
    if {![::movelabels::isMate $cp]} {
        set farMates 0
        puts "    (mate $d encodes to $cp, under the threshold)"
    }
}
check "every mate distance encodes past the mate threshold" $farMates
set m101 [::movelabels::mateToCp 101]
check "a mate in 101 is still a mate" [::movelabels::isMate $m101]
check "a mate in 101 keeps the sign of the mate" \
    [expr {$m101 > 0 && [::movelabels::mateToCp -101] < 0}]
checkEq "delivering a mate in 101 is still excellent" \
    [::movelabels::label [::movelabels::mateToCp 102] $m101] excellent
checkEq "walking into a mate in 101 is still a blunder" \
    [::movelabels::label 0 [::movelabels::mateToCp -101]] blunder

# The reported symptom, end to end: the last move of a game delivers mate. The
# evaluations are White's view, so the position after it is a win of 100% for
# White - the side to move, Black, is mated, which is UCI's `mate 0` from
# Black's side of the board.
set mateGame [list 0 0 0 0 0 0 [::movelabels::mateToCp 2] \
                  [expr {-[::movelabels::mateToCp 0]}]]
set mateLabels [::movelabels::game $mateGame]
checkEq "the move that delivers mate is not blamed" [lindex $mateLabels 6] excellent
checkEq "the mating move is best when the engine chose it" \
    [lindex [::movelabels::game $mateGame {6}] 6] best

# UCI scores are from the side to move; the ladder wants the mover's view.
checkEq "black's move takes the negated score" \
    [::movelabels::forMover 120 {} b b] 120
checkEq "white's score is negated for a black mover" \
    [::movelabels::forMover 120 {} w b] -120
checkEq "mate scores are negated too" \
    [::movelabels::forMover {} 3 w b] [expr {-1 * [::movelabels::mateToCp 3]}]

# Monotonicity: for one starting score, a bigger drop never earns a better
# label. This is the property the threshold table exists to keep.
set order {best excellent good inaccuracy mistake blunder}
set prev -1
set monotone 1
foreach after {0 -20 -49 -50 -80 -99 -100 -200 -300 -500 -900} {
    set l [::movelabels::label 50 $after]
    set idx [lsearch -exact $order $l]
    if {$idx < $prev} { set monotone 0 }
    set prev $idx
}
check "a bigger loss never earns a better label" $monotone

# A whole game: White's evaluations in, one label per move out. Black's plies
# are judged from Black's side, so the same centipawn sequence reads differently
# for the two players.
set cps {0 0 0 0 0 -300 -300}
set labels [::movelabels::game $cps]
checkEq "one label per move" [llength $labels] 6
checkEq "white's quiet move is excellent" [lindex $labels 0] excellent
checkEq "black's quiet reply is excellent" [lindex $labels 1] excellent
checkEq "white blunders the eval" [lindex $labels 4] blunder
checkEq "black's reply is not blamed for it" [lindex $labels 5] excellent

# The engine's chosen plies are labelled best.
set chosen [::movelabels::game $cps {1 4}]
checkEq "a chosen ply is best" [lindex $chosen 1] best
checkEq "and the other plies are not" [lindex $chosen 0] excellent

# ---- refinements ---------------------------------------------------------
puts "refinements"

proc rctx {args} {
    set d [dict create is_best 0 cp_before 0 cp_after 0 cp_loss 0 win_drop 0.0 \
        ply 20 legal_moves 30 candidates {} played "" fen_before "" fen_after "" \
        pv_after_played {}]
    dict for {k v} $args { dict set d $k $v }
    return $d
}

# The board a claim has to be tested on. `great` and `brilliant` both exclude a
# move that simply takes what was left hanging, and that exclusion is a question
# about the position before the move: without the board the question is
# unanswerable, and an unanswerable question is not a pass. a1a2 is quiet, so it
# is not a free capture - the board below is the evidence, not the move.
set quietFen {4k3/8/8/8/8/8/8/R3K3 w - - 0 1}
check "the great board's move is not a free capture" \
    [expr {![::movelabels::isFreeCapture $quietFen a1a2]}]

# One legal move is not a choice.
checkEq "a forced move is forced, whatever it costs" \
    [::movelabels::refine blunder [rctx legal_moves 1 cp_loss 900]] forced

# Opening moves are book, not judgement - but a blunder in the opening is still
# a blunder, and the caller can say a position is out of book.
checkEq "an opening move is book" [::movelabels::refine excellent [rctx ply 5]] book
checkEq "a blunder in the opening stays a blunder" \
    [::movelabels::refine blunder [rctx ply 5]] blunder
checkEq "the caller can override the book boundary" \
    [::movelabels::refine excellent [rctx ply 5 in_book 0]] excellent
# ... and the override reaches the refinements: an early move the caller has
# taken out of book can still be great, which the raw ply check prevented.
checkEq "an early move taken out of book can be great" \
    [::movelabels::refine good [rctx ply 5 in_book 0 is_best 1 cp_before 0 cp_after -10 \
        candidates {300 50} played a1a2 fen_before $quietFen]] great

# The only move that keeps the game: a wide MultiPV gap.
checkEq "the only move that holds is great" \
    [::movelabels::refine good [rctx is_best 1 cp_before 0 cp_after -10 candidates {300 50} \
        played a1a2 fen_before $quietFen]] great
checkEq "a wide gap in a lost position is a forced retreat, not great" \
    [::movelabels::refine good [rctx is_best 1 cp_before -400 cp_after -350 candidates {300 -350} \
        played a1a2 fen_before $quietFen]] good
checkEq "a rescue from a lost position is great" \
    [::movelabels::refine good [rctx is_best 1 cp_before -200 cp_after -50 \
        played a1a2 fen_before $quietFen]] great

# A missing board is not evidence that the move did not simply take what was
# left hanging, so it cannot stand as a pass: both routes to great fail closed,
# and an unprovable claim falls through to the ladder rather than being made.
# The rescue needs no candidates at all, which is why the caller's round-2 gate
# (withhold `candidates` when the replay failed) left this one open.
checkEq "a rescue with no board is best, not great" \
    [::movelabels::refine best [rctx is_best 1 cp_before -400 cp_after -20 \
        played e1e2]] best
checkEq "the same rescue beside a board it did not take on is great" \
    [::movelabels::refine best [rctx is_best 1 cp_before -400 cp_after -20 \
        played a1a2 fen_before $quietFen]] great

# ... but not when it simply takes what the opponent left hanging.
set freeFen {4k2r/8/8/8/8/8/8/R3K2R w - - 0 1}
checkEq "taking a piece left hanging is not great" \
    [::movelabels::refine good [rctx is_best 1 cp_before 0 cp_after -50 \
        candidates {300 50} fen_before $freeFen played h1h8]] good
check "a free rook capture is recognised" [::movelabels::isFreeCapture $freeFen h1h8]

# The board loss is the fact that does not move when the two scales disagree.
checkEq "a three-pawn loss is a blunder even if the curve rounds under" \
    [::movelabels::refine mistake [rctx cp_loss 350 win_drop 15.0 cp_before 100]] blunder
checkEq "the same loss in a decided game is not" \
    [::movelabels::refine mistake [rctx cp_loss 350 win_drop 15.0 cp_before 900 cp_after 850]] mistake

# A miss gave up a win, not just a better position.
checkEq "throwing away a winning advantage is a miss" \
    [::movelabels::refine mistake [rctx cp_before 200 cp_after 20]] miss
checkEq "throwing away a mate is a miss" \
    [::movelabels::refine blunder [rctx cp_before [::movelabels::mateToCp 3] cp_after 0]] miss
checkEq "a small concession is not a miss" \
    [::movelabels::refine mistake [rctx cp_before 100 cp_after 40]] mistake

# A sound sacrifice is brilliant: the piece given up is worth two or more after
# the move, the engine likes it, and the line does not simply trade back.
set sacFen {r1bqk2r/pppp1ppp/2n2n2/2b1p3/2B1P3/2N2N2/PPPP1PPP/R1BQK2R w KQkq - 6 5}
set sacAfter {r1bqk2r/pppp1ppp/2n2n2/2b1N3/2B1P3/2N5/PPPP1PPP/R1BQK2R b KQkq - 0 5}
check "the sacrifice costs two" \
    [expr {[::chessboard::hangingMaterial $sacFen $sacAfter w] == 2}]
checkEq "a sound sacrifice is brilliant" \
    [::movelabels::refine good [rctx is_best 1 cp_before 20 cp_after 10 ply 14 \
        fen_before $sacFen fen_after $sacAfter played f3e5 pv_after_played {c6e5}]] brilliant
checkEq "without the board it cannot be called brilliant" \
    [::movelabels::refine good [rctx is_best 1 cp_before 20 cp_after 10 ply 14]] good
# Brilliant is the label that most needs evidence: the rule is that the line
# does not simply trade the piece back, and with no line there is nothing to
# check. An absent PV used to read as "not a trade-back" and was promoted.
checkEq "a sacrifice with no line is not called brilliant" \
    [::movelabels::refine good [rctx is_best 1 cp_before 20 cp_after 10 ply 14 \
        fen_before $sacFen fen_after $sacAfter played f3e5]] good
# ... and a line that cannot be replayed is a failed check, not a pass. Nxe5 in
# SAN instead of UCI made makeMove throw, and the empty catch handler read 0 as
# "not a trade-back".
checkEq "a line that cannot be replayed is not proof either" \
    [::movelabels::refine good [rctx is_best 1 cp_before 20 cp_after 10 ply 14 \
        fen_before $sacFen fen_after $sacAfter played f3e5 pv_after_played {Nxe5}]] good
# ... and "replayable" means legal here, not merely parseable: a2a3 lands on an
# empty square and, with Black to move, moves the wrong side's pawn, so it used
# to stand as proof that the sacrifice is not traded back.
checkEq "a line that is not legal there is not proof" \
    [::movelabels::refine good [rctx is_best 1 cp_before 20 cp_after 10 ply 14 \
        fen_before $sacFen fen_after $sacAfter played f3e5 pv_after_played {a2a3}]] good
# The same override applies to brilliant: "out of book" is the caller's
# judgement (in_book), not the ply number.
checkEq "an early sacrifice taken out of book can be brilliant" \
    [::movelabels::refine good [rctx ply 5 in_book 0 is_best 1 cp_before 20 cp_after 10 \
        fen_before $sacFen fen_after $sacAfter played f3e5 pv_after_played {c6e5}]] brilliant
# A legal quiet reply is a different matter: the piece is not being taken back,
# which is what the rule asks about.
checkEq "a legal quiet reply leaves the sacrifice sound" \
    [::movelabels::refine good [rctx is_best 1 cp_before 20 cp_after 10 ply 14 \
        fen_before $sacFen fen_after $sacAfter played f3e5 pv_after_played {a7a6}]] brilliant

# A line that trades straight back is not a sacrifice.
set tradeFen {rnbqkbnr/ppp2ppp/8/3pp3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 0 4}
set tradeAfter {rnbqkbnr/ppp2ppp/8/3pN3/4P3/8/PPPP1PPP/RNBQKB1R b KQkq - 0 4}
check "a recapture that restores the material is trivial" \
    [::movelabels::isTrivialRecapture w $tradeFen {d5e4} $tradeAfter]
check "a recapture that leaves material behind is not" \
    [expr {![::movelabels::isTrivialRecapture w $sacFen {c6e5} $sacAfter]}]

# The free-capture exclusion applies to BOTH routes to great, not just the
# MultiPV gap: a rescue that only grabs a piece the opponent left hanging is
# still the obvious move.
checkEq "a rescue that just takes a hanging piece is not great" \
    [::movelabels::refine good [rctx is_best 1 cp_before -200 cp_after -50 \
        fen_before $freeFen played h1h8]] good
checkEq "the same rescue without the free capture is great" \
    [::movelabels::refine good [rctx is_best 1 cp_before -200 cp_after -50 \
        played a1a2 fen_before $quietFen]] great

# (e) Praise is withdrawn in a position that was already won. `great` claims the
# move was the only one that kept the game, and at +1.50 most moves win it; the
# constant is the same one the material rule guards with, and +1.50 is in it.
checkEq "a wide gap in a won position is not great" \
    [::movelabels::refine good [rctx is_best 1 cp_before 400 cp_after 390 \
        candidates {400 100} played a1a2 fen_before $quietFen]] good
checkEq "the same gap at +1.40 is still great" \
    [::movelabels::refine good [rctx is_best 1 cp_before 140 cp_after 130 \
        candidates {400 100} played a1a2 fen_before $quietFen]] great
check "the praise boundary is +1.50" \
    [expr {[::movelabels::isWinning 150] && ![::movelabels::isWinning 149]}]
# ... and a brilliant sacrifice in a won position is a piece given away while
# winning, not a piece given up for the win.
checkEq "a sacrifice in a won position is not brilliant" \
    [::movelabels::refine good [rctx is_best 1 cp_before 300 cp_after 290 ply 14 \
        fen_before $sacFen fen_after $sacAfter played f3e5 pv_after_played {c6e5}]] good
checkEq "the same sacrifice at a level score is brilliant" \
    [::movelabels::refine good [rctx is_best 1 cp_before 20 cp_after 10 ply 14 \
        fen_before $sacFen fen_after $sacAfter played f3e5 pv_after_played {c6e5}]] brilliant
# A forced mate is a mate: the only move that mates is still the only move that
# mates, however won the position already was.
set mateSoon [::movelabels::mateToCp 3]
set mateNext [::movelabels::mateToCp 2]
checkEq "a forced mate in a won position is still great" \
    [::movelabels::refine good [rctx is_best 1 cp_before $mateSoon cp_after $mateNext \
        candidates [list $mateSoon 900] played a1a2 fen_before $quietFen]] great
# A mate in the pair is what the exemption is about, in either score: a winning
# score that turns into a mate is still a sacrifice worth praising.
checkEq "a winning move that mates can still be brilliant" \
    [::movelabels::refine good [rctx is_best 1 cp_before 400 cp_after $mateNext ply 14 \
        fen_before $sacFen fen_after $sacAfter played f3e5 pv_after_played {c6e5}]] brilliant

# ---- material handed over ------------------------------------------------
# The third measure reads the board, in the one region where the scores cannot:
# |cp_before| >= 500. The walk starts at the position the move reached and keeps
# going while that position is not quiet - a capture available or a check
# standing - and the figure is the change in material balance at the first quiet
# position.
puts "material"

# A rook given away for nothing. White's Ra1 comes to d1, where the black queen
# takes it and the white king is too far off to take back: 500 centipawns of
# board, whatever the score pair says.
set rookBefore {3qk3/8/8/8/8/8/7K/R7 w - - 0 1}
set rookAfter {3qk3/8/8/8/8/8/7K/3R4 b - -}
checkEq "a rook left to be taken is 500" \
    [::movelabels::materialHanded $rookBefore $rookAfter w {d8d1}] 500
checkEq "and reads blunder in a lost position" \
    [::movelabels::refine inaccuracy [rctx cp_before -900 cp_after -800 cp_loss 100 \
        win_drop 0.4 played a1d1 fen_before $rookBefore fen_after $rookAfter \
        pv_after_played {d8d1}]] blunder

# A piece for a pawn settles at 200: the bishop goes to a6xb5 and the pawn takes
# back, so the walk needs both plies to see where the exchange ends.
set pieceBefore {4k3/8/p7/1B6/2P5/8/8/7K w - - 0 1}
set pieceAfter {4k3/8/p7/1B6/2P5/8/8/6K1 b - -}
checkEq "a piece for a pawn is 200" \
    [::movelabels::materialHanded $pieceBefore $pieceAfter w {a6b5 c4b5}] 200
checkEq "and lifts an inaccuracy to a mistake" \
    [::movelabels::refine inaccuracy [rctx cp_before -900 cp_after -820 cp_loss 80 \
        win_drop 0.9 played h1g1 fen_before $pieceBefore fen_after $pieceAfter \
        pv_after_played {a6b5 c4b5}]] mistake
# The engine's veto: the same board, but the score barely moved, so the
# compensation is real and the engine has already priced it.
checkEq "a sacrifice the engine approves of is not an error" \
    [::movelabels::refine good [rctx cp_before -900 cp_after -870 cp_loss 30 \
        win_drop 0.2 played h1g1 fen_before $pieceBefore fen_after $pieceAfter \
        pv_after_played {a6b5 c4b5}]] good

# An even exchange of the same value settles at zero: no claim, however long the
# exchange. White's Rd1 is taken by the rook on d8 and the king takes back.
set evenBefore {3rk3/8/8/8/8/8/8/R3K3 w - - 0 1}
set evenAfter {3rk3/8/8/8/8/8/8/3RK3 b - -}
checkEq "an even trade settles at zero" \
    [::movelabels::materialHanded $evenBefore $evenAfter w {d8d1 e1d1}] 0
# ... and a line that wins material is a negative figure, not a claim: Rxd8 Kxd8
# trades a rook for a queen.
set gainBefore {3qk3/8/8/8/8/8/8/3RK3 w - - 0 1}
set gainAfter {3Rk3/8/8/8/8/8/8/4K3 b - -}
checkEq "a trade that wins material hands nothing over" \
    [::movelabels::materialHanded $gainBefore $gainAfter w {e8d8}] -400

# (c) A piece given away in a decided position, from both ends of the board. At
# -9.00 the board figure is what lifts it; at +9.00 the score pair is already a
# blunder on its own, and the label must not be better than that either.
checkEq "giving a rook away at -9.00 is a blunder" \
    [::movelabels::refine inaccuracy [rctx cp_before -900 cp_after -550 cp_loss 350 \
        win_drop 1.2 played a1d1 fen_before $rookBefore fen_after $rookAfter \
        pv_after_played {d8d1}]] blunder
set wonBefore $rookBefore
set wonAfter $rookAfter
checkEq "giving a rook away at +9.00 is a blunder" \
    [::movelabels::refine inaccuracy [rctx cp_before 900 cp_after 550 cp_loss 350 \
        win_drop 1.2 played a1d1 fen_before $wonBefore fen_after $wonAfter \
        pv_after_played {d8d1}]] blunder
# The same board with the score almost flat: the board is what decides, and a
# rook is a rook whether the game was won or lost.
checkEq "a rook given away at +9.00 with a small loss is a blunder too" \
    [::movelabels::refine good [rctx cp_before 900 cp_after 840 cp_loss 60 \
        win_drop 0.3 played a1d1 fen_before $wonBefore fen_after $wonAfter \
        pv_after_played {d8d1}]] blunder

# (f) A level position is the engine's to price: a bishop given for a pawn with a
# steady evaluation makes no material claim at all, however clear the board is.
checkEq "a bishop for a pawn at a level score is left alone" \
    [::movelabels::refine good [rctx cp_before 20 cp_after 10 cp_loss 10 \
        played h1g1 fen_before $pieceBefore fen_after $pieceAfter \
        pv_after_played {a6b5 c4b5}]] good
checkEq "and a rook at a moderate score is left alone too" \
    [::movelabels::refine inaccuracy [rctx cp_before -400 cp_after -320 cp_loss 80 \
        played a1d1 fen_before $rookBefore fen_after $rookAfter \
        pv_after_played {d8d1}]] inaccuracy

# (b) The veto reads the UNCAPPED pair. Past DECISIVE_CP the centipawn band
# abstains and `capCp` flattens both scores to the ceiling, so the clamps cancel:
# a rook given away in a position the engine had already written off measured no
# cost at all and the board floor never fired in the region it exists for.
# The ladder needs the raw pair to answer "did the engine see this cost
# something", and it still needs the board to answer "was it material".
checkEq "the clamped pair measures no cost past the ceiling" \
    [list [::movelabels::cpLoss -2500 -3200] \
        [expr {[::movelabels::capCp -2500] - [::movelabels::capCp -3200]}]] {0 0}
checkEq "the raw pair measures it" [::movelabels::vetoLoss -2500 -3200] 700
checkEq "a cost under SOUND_LOSS is no veto at all" \
    [::movelabels::vetoLoss -2500 -2510] 10
checkEq "and a mate keeps the mate-aware answer" \
    [::movelabels::vetoLoss 99700 300] 0

# (ii) A rook hung past the ceiling: the ladder itself says `excellent` (a proved
# win before, a proved win after), and the board says the rook is gone.
checkEq "a rook given away in a proved-win position is a blunder" \
    [::movelabels::refine excellent [rctx cp_before -2500 cp_after -2000 \
        cp_before_raw -2500 cp_after_raw -3200 cp_loss 0 win_drop 0.0 \
        played a1d1 fen_before $rookBefore fen_after $rookAfter \
        pv_after_played {d8d1}]] blunder
# The other shape the card named: -12.00, where the score pair also moves very
# little and only the board can see the piece.
checkEq "a rook given away at -12.00 is at least a mistake" \
    [::movelabels::refine excellent [rctx cp_before -1200 cp_after -2000 \
        cp_before_raw -1200 cp_after_raw -2100 cp_loss 0 win_drop 0.0 \
        played a1d1 fen_before $rookBefore fen_after $rookAfter \
        pv_after_played {d8d1}]] blunder
# And the veto is still a veto: the same board with a raw loss under SOUND_LOSS
# is compensation the engine has already priced, so the label stands.
checkEq "a sac the engine priced past the ceiling is left alone" \
    [::movelabels::refine excellent [rctx cp_before 2500 cp_after 2000 \
        cp_before_raw 2500 cp_after_raw 2510 cp_loss 0 win_drop 0.0 \
        played a1d1 fen_before $rookBefore fen_after $rookAfter \
        pv_after_played {d8d1}]] excellent

# (iii) Two candidate lines both past the ceiling give a gap of zero, so no
# `great` is claimed from a gap nobody measured.
checkEq "two proved wins do not earn great" \
    [::movelabels::refine best [rctx is_best 1 cp_before 2500 cp_after 2500 \
        cp_before_raw 2500 cp_after_raw 2500 candidates {2000 2000} \
        played h1g1 fen_before {4k3/8/8/8/8/8/8/4K2R w - - 0 1} \
        fen_after {4k3/8/8/8/8/8/8/4K3 b - -}]] best

# (g) A walk that stops before the exchange is over claims nothing: the ladder
# label stands. Both shapes: no line at all, and a line that ends mid-trade.
checkEq "no line, no claim" \
    [::movelabels::refine inaccuracy [rctx cp_before -900 cp_after -800 cp_loss 100 \
        played a1d1 fen_before $rookBefore fen_after $rookAfter]] inaccuracy
checkEq "a line too short to settle claims nothing" \
    [::movelabels::refine inaccuracy [rctx cp_before -900 cp_after -820 cp_loss 80 \
        played h1g1 fen_before $pieceBefore fen_after $pieceAfter \
        pv_after_played {a6b5}]] inaccuracy
check "the short walk really is unsettled" \
    [expr {[::movelabels::materialHanded $pieceBefore $pieceAfter w {a6b5}] eq ""}]
# A line that cannot be replayed is not evidence either.
checkEq "an unplayable line claims nothing" \
    [::movelabels::refine inaccuracy [rctx cp_before -900 cp_after -800 cp_loss 100 \
        played a1d1 fen_before $rookBefore fen_after $rookAfter \
        pv_after_played {e8e4}]] inaccuracy
# The board question has to be answerable in both helpers: a position the core
# rejects used to leave the answer at 0 ("not a free capture") and let a wide
# gap stand as great.
checkEq "an unreadable position does not make a move great" \
    [::movelabels::refine good [rctx is_best 1 cp_before 0 cp_after -10 \
        candidates {300 50} fen_before {not/a/fen w} played e2e4]] good

# A defended pawn is not a free capture; an undefended one is.
check "a defended pawn is not free" \
    [expr {![::movelabels::isFreeCapture {4k3/8/2p5/3p4/4P3/8/8/4K3 w - - 0 1} e4d5]}]
check "an undefended pawn is free" \
    [::movelabels::isFreeCapture {4k3/8/8/3p4/4P3/8/8/4K3 w - - 0 1} e4d5]
# An en-passant capture lands on an empty square: the pawn is taken beside the
# destination, and that is the victim the exchange is priced from.
check "an undefended en passant capture is free" \
    [::movelabels::isFreeCapture {4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1} e5d6]
check "a recaptured en passant capture is not" \
    [expr {![::movelabels::isFreeCapture {4k3/2p5/8/3pP3/8/8/8/4K3 w - d6 0 1} e5d6]}]
checkEq "an en passant capture of a hanging pawn is not great" \
    [::movelabels::refine good [rctx is_best 1 cp_before 0 cp_after -10 \
        candidates {300 50} played e5d6 \
        fen_before {4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1}]] good

# "Trades back" is two-sided: a line that wins a rook on the way is not a
# trade, and must not be read as one.
# The opponent takes a pawn, the mover then takes a rook: the line is +4 for
# the mover, so it is not a trade-back however the difference is signed.
set winFen {4k2r/8/8/3p4/2P1P3/8/8/4K2R w - - 0 1}
set winAfter {4k2r/8/8/3p4/2P1P3/8/8/4K2R b - - 0 1}
check "a line that wins material is not a trade-back" \
    [expr {![::movelabels::isTrivialRecapture w $winFen {d5e4 h1h8} $winAfter]}]

# Precedence: giving up a win is a miss, not a blunder, even though the board
# loss also trips the blunder upgrade.
checkEq "a move from +3 to 0 is a miss, not a blunder" \
    [::movelabels::refine mistake [rctx cp_before 300 cp_after 0 cp_loss 300 win_drop 20.0]] miss
# The book override has to reach every guard, not just the labels: an early
# novelty marked out of book is judged, and one still in book is not.
checkEq "a big loss in an early novelty is a blunder" \
    [::movelabels::refine mistake [rctx ply 5 in_book 0 cp_before 100 cp_after -200 cp_loss 300 win_drop 20.0]] blunder
checkEq "the same loss in book is not upgraded" \
    [::movelabels::refine mistake [rctx ply 5 cp_before 100 cp_after -200 cp_loss 300 win_drop 20.0]] mistake
checkEq "a big loss in a level position is still a blunder" \
    [::movelabels::refine mistake [rctx cp_before 100 cp_after -200 cp_loss 300 win_drop 20.0]] blunder

# An ordinary move is left alone.
checkEq "nothing to refine" [::movelabels::refine good [rctx]] good

# The label tokens are identifiers; the words a reader sees come from the
# translation table, and every label must have an entry there.
checkEq "without a translation table the token is returned" \
    [::movelabels::text blunder] blunder
proc tr {tag} { return "T<$tag>" }
checkEq "the display text comes from the translation table" \
    [::movelabels::text blunder] {T<MoveLabelBlunder>}
checkEq "the key is the label in title case" \
    [::movelabels::text inaccuracy] {T<MoveLabelInaccuracy>}
rename tr {}

# Translation completeness. A missing key falls back to English through tr(),
# which is correct behaviour but would silently ship an untranslated label, so
# every language file is checked for all eleven. The language tables are procs
# (setLanguage_<code>) that read application globals, so the keys are read from
# the files rather than by executing them.
set langDir [file join $root tcl lang]
source [file join $root tests tcl lang_registry.tcl]
set langFiles {}
foreach pair [languageCatalogues $root] {
    lassign $pair code file
    lappend langFiles $code $file
}
proc langText {file} {
    set fh [open $file r]
    fconfigure $fh -encoding utf-8
    set text [read $fh]
    close $fh
    return $text
}
set missingAll {}
foreach {code file} $langFiles {
    set text [langText [file join $langDir $file]]
    set missing {}
    foreach l {Best Excellent Good Inaccuracy Mistake Blunder \
               Brilliant Great Miss Forced Book} {
        if {![regexp "translate $code MoveLabel$l \{(.+?)\}" $text -> word]
            || [string trim $word] eq ""} {
            lappend missing $l
        }
    }
    check "$file defines all eleven label keys" [expr {![llength $missing]}] "missing: $missing"
    if {[llength $missing]} { lappend missingAll $file }
}
check "no language file is missing a label key" [expr {![llength $missingAll]}] "files: $missingAll"

# Spot checks that the entries are translations and not the English word left
# behind by a propagation run.
regexp {translate D MoveLabelBlunder \{(.+?)\}} [langText [file join $langDir deutsch.tcl]] -> de
checkEq "german blunder" $de {Grober Fehler}
regexp {translate F MoveLabelMistake \{(.+?)\}} [langText [file join $langDir francais.tcl]] -> fr
checkEq "french mistake" $fr {Erreur}
regexp {translate M MoveLabelBlunder \{(.+?)\}} [langText [file join $langDir chinese.tcl]] -> zh
checkEq "chinese blunder" $zh {严重失误}

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
