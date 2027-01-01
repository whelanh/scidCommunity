# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_report.tcl -- the deterministic report's pure calculations.
#
#   tclsh tests/tcl/review_report.tcl
#
# Accuracy, Elo, key moments and the phase split are what the report says about
# a game; this keeps the numbers and the boundaries honest without a board, an
# engine or a database.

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
proc near {a b {tol 0.05}} { expr {abs($a - $b) <= $tol} }
# One decimal, or empty when the number is not there yet.
proc r1 {x} { if {$x eq ""} { return "" } ; return [expr {round($x * 10) / 10.0}] }

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl tools accuracy.tcl]
source [file join $root tcl utils chessboard.tcl]
source [file join $root tcl tools comment_colors.tcl]
source [file join $root tcl tools review_report.tcl]

checkEq "the driver's w is white" [::reviewreport::sideWord w] white
checkEq "its b is black" [::reviewreport::sideWord b] black

puts "\naccuracy"

# The report's figure is the app's own: ::accuracy::calculate, the number the
# engine window's chart and the PGN viewer's chart show for the same game. It
# used to be a CAPS-style blend of its own, which put two accuracy numbers on
# one game and borrowed a name for an algorithm nobody has published.

# A run of White-perspective scores, one before each move and one after the
# last - the series a chart holds. Blunder-heavy, where the two methods are
# furthest apart.
set cps {30 25 20 -40 -60 -55 -120 -180 -150 -160 -300 -280 -260 -220 -210 \
         -250 -190 -170 -150 -140 -130}
proc curveMoves {cps {firstPly 1}} {
    set out {}
    set ply [expr {$firstPly - 1}]
    foreach cp [lrange $cps 0 end-1] {
        incr ply
        lappend out [dict create ply $ply side [expr {$ply % 2 ? "white" : "black"}] \
            fen_after "" classification good cp_loss 0 eval_before_white $cp \
            eval_after_white [lindex $cps [expr {$ply - $firstPly + 1}]]]
    }
    return $out
}
set curve [curveMoves $cps]

set gotW ""
set gotB ""
catch {
    set accs [::reviewreport::accuracyOf $curve]
    set gotW [dict get $accs white]
    set gotB [dict get $accs black]
}
check "the report's figure is the app's accuracy" \
    [expr {$gotW ne "" && $gotW eq [lindex [::accuracy::calculate $cps] 0] \
        && $gotB eq [lindex [::accuracy::calculate $cps] 1]}] \
    "got '$gotW' / '$gotB', want '[lindex [::accuracy::calculate $cps] 0]' / '[lindex [::accuracy::calculate $cps] 1]'"

set shown ""
catch { set shown [dict get [::reviewreport::sideSummary $curve white] accuracy] }
checkEq "the header prints that number to one decimal" $shown \
    [expr {round([lindex [::accuracy::calculate $cps] 0] * 10) / 10.0}]

check "the CAPS-style variant is gone" \
    [expr {[llength [info commands ::reviewreport::gameAccuracy]] == 0 \
        && [llength [info commands ::reviewreport::stdev]] == 0}]

puts "\nparity"

# ::accuracy::calculate reads index 0 as the position before White's move, so a
# phase that opens on Black's move would be scored with the sides swapped.
# calculateFrom takes the side that moved first; calculate delegates to it.
set series {0 50 100 60 40 -20 -40 -80 -60 -30 10 20 40 60 80 70 50 30 10 -10 -30}
set delegated ""
catch { set delegated [::accuracy::calculateFrom $series white] }
checkEq "calculate is calculateFrom with White first" \
    $delegated [::accuracy::calculate $series]

set swapped ""
catch { set swapped [::accuracy::calculateFrom $series black] }
# One side plays perfectly, the other loses material on every move. Read from
# Black's move, the flawless number is Black's; calculate() on the same list
# hands it to White, which is the swap calculateFrom exists to prevent.
set lopsided {0 0 -250 -250 -500 -500 -800 -800 -1000 -1000 -1000}
set lopsidedFrom [::accuracy::calculateFrom $lopsided black]
set lopsidedNaive [::accuracy::calculate $lopsided]
check "read from Black's move, the flawless side is Black" \
    [expr {[lindex $lopsidedFrom 1] > 99 && [lindex $lopsidedFrom 0] < [lindex $lopsidedFrom 1] - 10}] \
    "got '$lopsidedFrom'"
check "and a naive call hands it to White" \
    [expr {[lindex $lopsidedNaive 0] > 99 && [lindex $lopsidedNaive 0] != [lindex $lopsidedFrom 0]}] \
    "got '$lopsidedNaive'"
# The mirror: White flawless, Black losing on every move. Black's loss is
# measured from Black's side, so its number must fall too.
set blackLoses [::accuracy::calculate {0 0 250 250 500 500 800 800 1000 1000 1000}]
check "a Black that loses on every move scores below a flawless White" \
    [expr {[lindex $blackLoses 0] > 99 && [lindex $blackLoses 1] < [lindex $blackLoses 0] - 10}] \
    "got '$blackLoses'"

# A phase that begins on Black's move: plies 2..20 of the same game.
set ph ""
catch { set ph [::reviewreport::phaseStats $curve 2 20] }
set sliceCps [lrange $cps 1 end]
set sliceW ""
set sliceB ""
catch { lassign [::accuracy::calculateFrom $sliceCps black] sliceW sliceB }
set phW ""
set phB ""
catch {
    set phW [dict get $ph accW]
    set phB [dict get $ph accB]
}
checkEq "a phase that starts on Black's move is not reversed" \
    [list $phW $phB] [list [r1 $sliceW] [r1 $sliceB]]

lassign [::accuracy::calculate $sliceCps] naiveW naiveB
check "a naive call would have swapped the sides" \
    [expr {$sliceW ne "" && $naiveW ne $sliceW && abs($naiveW - $sliceW) > 0.5}] \
    "naive White $naiveW, sliced White '$sliceW'"

# Padded to White-first with one position in front, the slice is a series
# calculate() can read: at twenty moves the window is two either way, so every
# weight lands on the same move and Black - the side that opened the phase -
# scores exactly the same.
set padded [linsert $sliceCps 0 [lindex $sliceCps 0]]
set padB ""
set sliceBB ""
catch { set sliceBB [lindex [::accuracy::calculateFrom $sliceCps black] 1] }
catch { set padB [lindex [::accuracy::calculate $padded] 1] }
checkEq "padded to White-first, the first mover keeps its number" \
    $padB $sliceBB

puts "\ngaps"

# The collected list can have holes: a book ply carries no evaluation, and a
# ply the pass has no verdict for is not collected at all. The side of a move
# belongs to the move, not to its position in the series, so a hole must not
# hand the moves after it to the other side - and the gap's own score change is
# not a move, so it is scored for nobody.

# White opens the balance and then gives up 500cp twice; Black only maintains.
# Ply 2 - Black's first - goes unjudged. Read by position, the first pair after
# the hole spans the gap and White's blunders land on Black, where a score that
# rises is a move that gained: both sides read 100.
set holeCps {0 0 0 -500 -500 -1000 -1000}
proc holeMoves {hole} {
    set out {}
    for {set ply 1} {$ply <= 6} {incr ply} {
        set before [lindex $::holeCps [expr {$ply - 1}]]
        set after [lindex $::holeCps $ply]
        set eb $before
        set ea $after
        if {$hole && $ply == 2} { set eb "" ; set ea "" }
        lappend out [dict create ply $ply side [expr {$ply % 2 ? "white" : "black"}] \
            classification good eval_before_white $eb eval_after_white $ea \
            cp_loss 0 san "m$ply"]
    }
    return $out
}

# The series carries the side, so a hole cannot shift it.
checkEq "the series says who made each move" \
    [::reviewreport::evalSeries [holeMoves 1]] \
    {{white 0 0} {white 0 -500} {black -500 -500} {white -500 -1000} {black -1000 -1000}}

set holed [holeMoves 1]
set holedAcc [::reviewreport::accuracyOf $holed]
check "White's blunders are still White's" \
    [expr {[dict get $holedAcc white] < 90}] \
    "white '[dict get $holedAcc white]'"
check "and the side that only maintained is untouched" \
    [near [dict get $holedAcc black] 100.0 0.001] \
    "black '[dict get $holedAcc black]'"

# The gap's own jump is not a move: a ply that was never collected and a
# collected ply with no evaluation have to score the same.
set absent {}
foreach m $holed { if {[dict get $m ply] != 2} { lappend absent $m } }
set absentAcc [::reviewreport::accuracyOf $absent]
check "a hole scores as the ply that is not there" \
    [expr {abs([dict get $holedAcc white] - [dict get $absentAcc white]) < 1e-9 \
        && abs([dict get $holedAcc black] - [dict get $absentAcc black]) < 1e-9}] \
    "holed '[list [dict get $holedAcc white] [dict get $holedAcc black]]' \
        absent '[list [dict get $absentAcc white] [dict get $absentAcc black]]'"

# A phase holds one side's moves only sometimes; a slice that opens on Black's
# move still scores the same way it always did.
set slice2 [::reviewreport::evalSeries [lrange [holeMoves 0] 1 4]]
checkEq "a contiguous run is the same side-by-side it always was" \
    [::accuracy::calculatePairs $slice2] \
    [::accuracy::calculateFrom {0 0 -500 -500 -1000} black]

puts "\nElo"

checkEq "0 ACPL is the top of the fit" [::reviewreport::eloFromAcpl 0] 2900
checkEq "8 ACPL still 2700" [::reviewreport::eloFromAcpl 8] 2700
checkEq "100 ACPL is 900" [::reviewreport::eloFromAcpl 100] 900
checkEq "150 ACPL is 600" [::reviewreport::eloFromAcpl 150] 600
checkEq "250 ACPL is 400" [::reviewreport::eloFromAcpl 250] 400
checkEq "an average game is anchored by ACPL" [::reviewreport::estimateElo 75 8] 2700
set high [::reviewreport::estimateElo 90 8]
check "a high accuracy nudges it up" [expr {$high > 2700}] "got $high"

puts "\nkey moments"

proc mv {ply side cls before after loss san} {
    return [dict create ply $ply side $side classification $cls \
        eval_before_white $before eval_after_white $after cp_loss $loss san $san]
}
set moves [list \
    [mv 2 white good 20 10 10 e4] \
    [mv 10 white blunder 100 -300 400 Qh5] \
    [mv 20 black mistake 50 -100 150 Nf6] \
    [mv 22 black inaccuracy 0 -20 20 a6]]
set keys [::reviewreport::keyMoments $moves 5]
checkEq "the blunder and the mistake are both kept" [llength $keys] 2
checkEq "in order of play" [list [dict get [lindex $keys 0] ply] [dict get [lindex $keys 1] ply]] \
    {10 20}
checkEq "the move number of a Black ply" [::reviewreport::moveNumber 20] {10...}
checkEq "and of a White ply" [::reviewreport::moveNumber 9] {5.}

# Material travels with a moment but does not rank one: the swing does. Two
# candidates from the same won position: 900 -> 600 costs 6.4 points (an
# inaccuracy) and 900 -> 400 costs 15.1 (a mistake), so the bigger swing is
# kept, and the figure the material walk measured rides along with it.
proc mvMoney {ply side cls before after loss san money} {
    return [dict create ply $ply side $side classification $cls \
        eval_before_white $before eval_after_white $after cp_loss $loss san $san \
        material_handed $money]
}
set moneyMoves [list \
    [mvMoney 2  white inaccuracy 900 600 300 e4e5 500] \
    [mvMoney 20 white mistake 900 400 500 e4d5 500]]
set moneyKeys [::reviewreport::keyMoments $moneyMoves 5]
checkEq "both labelled moves are candidates, whatever they handed over" \
    [llength $moneyKeys] 2
set moneyOne [::reviewreport::keyMoments $moneyMoves 1]
checkEq "and the bigger swing is the one kept" \
    [dict get [lindex $moneyOne 0] ply] 20
checkEq "with the material figure travelling beside it" \
    [dict get [lindex [::reviewreport::keyMoments $moneyMoves 5] 1] material_handed] 500
checkEq "a move with no material figure at all is ranked the same way" \
    [dict get [lindex $keys 0] material_handed] ""

# The ranking reads the one measure: a proved win that fell to +8.00 (4.99
# points on the curve with the raw score; the verdict pass would hand it the
# capped 4.93) must not outrank a level blunder.
set collapseMoves [list \
    [mv 10 white inaccuracy 9165 800 1000 Qh5] \
    [mv 20 black blunder 0 -300 400 Nf6]]
# keyMoments returns the chosen moments in game order, so the ranking is read
# through `max 1`: which one is kept when only one can be.
set collapseKeys [::reviewreport::keyMoments $collapseMoves 1]
checkEq "a proved win fallen to +8.00 does not outrank a level blunder" \
    [dict get [lindex $collapseKeys 0] ply] 20
# Both are candidates - each label says the move deviated - but the one that
# moved the game by 25 points is kept ahead of the one that moved it by 5.
checkEq "both deviating moves are candidates" \
    [llength [::reviewreport::keyMoments $collapseMoves 2]] 2
# The same swing with different centipawn figures ranks the same: the term that
# used to separate them is gone, because it was the same severity twice.
set twinMoves [list \
    [mv 10 white mistake 0 -200 200 a3] \
    [mv 20 white mistake 0 -200 900 a6]]
set twinScores {}
foreach k [::reviewreport::keyMoments $twinMoves 5] { lappend twinScores [dict get $k score] }
checkEq "two moments of the same size score the same" \
    [expr {[lindex $twinScores 0] == [lindex $twinScores 1]}] 1

puts "\nphases"

# The opening boundary is three signals, whichever fires first: Smyrnov's test
# (both sides have developed every minor piece and connected their rooks),
# mixedness above 150, and the majors-and-minors count down to ten. The
# back-rank count is not one of them, and there is no ply floor: a line that
# finishes developing on move 5 is out of the opening on move 4.
set openingFen "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
set endFen     "8/8/8/4k3/8/8/8/4K2Q w - - 0 1"
# Both sides have every minor off its original square and both pairs of rooks
# connected; both kings are castled and both queens are off the first rank. The
# armies have barely met, so mixedness is 139 and the count is still 12: this
# position is over on Smyrnov alone.
set smyrnovFen "r3r1k1/pp2ppbp/1qn2np1/8/3P4/2NBPN2/PP1Q1PPP/R3R1K1 w - - 0 12"
# The same, except Black's queenside knight never left b8.
set halfMetFen "rn2r1k1/pp2ppbp/1q3np1/8/3P4/2NBPN2/PP1Q1PPP/R3R1K1 w - - 0 12"
# White has one rook: that side's rook condition is satisfied by there being no
# pair to connect, and the rest is still required.
set rookLessFen    "r3r1k1/pp2ppbp/1qn2np1/8/3P4/2NBPN2/PP1Q1PPP/R5K1 w - - 0 12"
set rookLessHalfFen "rn2r1k1/pp2ppbp/1q3np1/8/3P4/2NBPN2/PP1Q1PPP/R5K1 w - - 0 12"
# Rooks connected on the second rank, and on the a-file: neither needs the back
# rank.
set rankFen "r3r1k1/pp2ppbp/1qn2np1/8/3P4/2NBPN2/2R2R2/6K1 w - - 0 12"
set fileFen "r3r1k1/pp2ppbp/1qn2np1/8/R2B4/2N3P1/5P1P/6K1 w - - 0 12"
# Every minor developed, but the king still stands between the rooks.
set unconnectedFen "r3r1k1/pp2ppbp/1qn2np1/8/3P4/2NBPN2/PP1Q1PPP/R3K2R w KQ - 0 12"
# A sharp closed centre: pieces still on their original squares (so not Smyrnov)
# and the material count is 13, but mixedness is 161.
set sharpFen "r2q1rk1/pp3pbp/3p1np1/2pPn3/2P1P3/2N1BNP1/PP2BP1P/R2Q1RK1 w - - 0 13"
# The same shape scoring exactly 150: the threshold is strict, so this is not
# over.
set mixed150Fen "r2q1rk1/pp2ppbp/2n2np1/2pp4/2PPP3/2N1BN2/PP2BPPP/R2QK2R w KQ - 0 10"
# Four of the initial fourteen majors-and-minors gone (ten left), both back
# ranks still occupied, and neither development signal met: the early-exchange
# net. Eleven is below the net.
set tenFen    "r2qkbnr/pppppppp/8/8/8/8/PPPPPPPP/R2QKBNR w KQkq - 0 1"
set elevenFen "r2qkbnr/pppppppp/8/8/8/8/PPPPPPPP/R1BQKBNR w KQkq - 0 1"

check "the back-rank count is not a trigger any more" \
    [expr {[llength [info commands ::reviewreport::backrankSparse]] == 0}]
check "a queen and king is an endgame" [::reviewreport::endgameNow $endFen]
check "the opening material is not" [expr {![::reviewreport::endgameNow $openingFen]}]

# The endgame boundary is the whole board, both sides summed, with a pawn
# counted as 1. This position has 25 points of pieces and sixteen pawns: 41
# points on the board and seven majors-and-minors, so the six-piece safety net
# does not fire either. It is a middlegame, and the pawn-blind count that made
# it an endgame is gone with the queens-off gate.
set pawnyEndFen "rnb1k3/pppppppp/8/8/8/8/PPPPPPPP/RNBNK3 w - - 0 1"
set got ""
catch { set got [::reviewreport::pointsOnBoard $pawnyEndFen] }
checkEq "the board total is 41 points" $got 41
checkEq "and seven majors-and-minors" [::reviewreport::majorsMinors $pawnyEndFen] 7
check "so sixteen pawns keep it a middlegame" \
    [expr {![::reviewreport::endgameNow $pawnyEndFen]}]
check "the pawn-blind count is gone" \
    [expr {[llength [info commands ::reviewreport::pointsWithoutPawns]] == 0}]
check "and the queens-off gate with it" \
    [expr {[llength [info commands ::reviewreport::queensOff]] == 0}]

# Speelman's boundary, both directions: thirteen points a side is 26 on the
# board. Both positions carry seven majors-and-minors, so the safety net does
# not fire and the total alone decides.
set twentySixFen   "2nbk3/8/5nb1/8/8/8/PPP5/RNB1K3 w - - 0 1"
set twentySevenFen "2nbk3/8/5nb1/8/8/8/PPPP4/RNB1K3 w - - 0 1"
set got ""
catch { set got [::reviewreport::pointsOnBoard $twentySixFen] }
checkEq "thirteen a side is 26 on the board" $got 26
set got ""
catch { set got [::reviewreport::pointsOnBoard $twentySevenFen] }
checkEq "one more pawn makes 27" $got 27
checkEq "and the net is seven pieces away at 26" \
    [::reviewreport::majorsMinors $twentySixFen] 7
checkEq "and at 27" [::reviewreport::majorsMinors $twentySevenFen] 7
check "26 is inside the boundary" [::reviewreport::endgameNow $twentySixFen]
check "27 is outside it" [expr {![::reviewreport::endgameNow $twentySevenFen]}]

# A queen endgame is not excluded: both queens on and 24 points in total. (With
# a queen on the board, seven majors-and-minors is already 27 points, so the old
# gate never bit on this branch; the rule no longer asks the question at all.)
set queenEndFen "1n1qk3/8/8/8/8/8/8/1N1QK3 w - - 0 1"
set got ""
catch { set got [::reviewreport::pointsOnBoard $queenEndFen] }
checkEq "queen, knight and king a side is 24" $got 24
check "so both queens on is still an endgame" \
    [::reviewreport::endgameNow $queenEndFen]

# The count is the board, not a side: 20 points of White's against Black's 5 is
# 25 in total, and a per-side test (Speelman's thirteen) would fail White's half
# of it.
set unevenFen "r3k3/8/8/8/8/N6B/P6P/1NB1KBN1 w - - 0 1"
set got ""
catch { set got [::reviewreport::pointsOnBoard $unevenFen] }
checkEq "twenty points against five is 25 on the board" $got 25
checkEq "with seven majors-and-minors" [::reviewreport::majorsMinors $unevenFen] 7
check "and the uneven endgame is an endgame" \
    [::reviewreport::endgameNow $unevenFen]

# The six-majors net is deleted, not kept. Six majors-and-minors can hold far
# more than 26 points -- 38 here, with all sixteen pawns still on the board --
# so the net fired in exactly the positions the material rule calls a
# middlegame, and a count that ignores material must not override the one that
# counts it. lichess's Divider.scala used majorsAndMinors <= 6 *instead of*
# material; we count material, so the cruder test is gone from the endgame rule.
# The helper stays: the opening still uses the piece count (openingOver, and the
# ten- and eleven-majors checks below).
set sixPiecesFen "rnb1k3/pppppppp/8/8/8/8/PPPPPPPP/RNB1K3 w - - 0 1"
set got ""
catch { set got [::reviewreport::pointsOnBoard $sixPiecesFen] }
checkEq "six pieces and sixteen pawns is 38 points" $got 38
checkEq "and six majors-and-minors" [::reviewreport::majorsMinors $sixPiecesFen] 6
check "so the net no longer fires" \
    [expr {![::reviewreport::endgameNow $sixPiecesFen]}]

# Two queens and four rooks is the heaviest six-piece position there is: 38
# points on the board, no pawns at all, and a queen-and-two-rooks-each
# middlegame by every material count. The net called it an endgame.
set sixHeavyFen "qr2k1r1/8/8/8/8/8/8/KQR4R w - - 0 1"
set got ""
catch { set got [::reviewreport::pointsOnBoard $sixHeavyFen] }
checkEq "two queens and four rooks is 38 points" $got 38
checkEq "on six majors-and-minors" [::reviewreport::majorsMinors $sixHeavyFen] 6
check "so it is not an endgame" [expr {![::reviewreport::endgameNow $sixHeavyFen]}]

# Six minors is the lightest six-piece position: 18 points, and 34 with all
# sixteen pawns still on the board. That is the same pawn-blindness the points
# rule was just cured of -- the net kept it alive in the second alternative.
set sixMinorsFen "1nb1k1n1/pppppppp/8/8/8/8/PPPPPPPP/1NB1K1N1 w - - 0 1"
set got ""
catch { set got [::reviewreport::pointsOnBoard $sixMinorsFen] }
checkEq "six minors and sixteen pawns is 34 points" $got 34
checkEq "on six majors-and-minors" [::reviewreport::majorsMinors $sixMinorsFen] 6
check "so it is not an endgame either" \
    [expr {![::reviewreport::endgameNow $sixMinorsFen]}]

# The initial position is an opening on every count.
checkEq "the initial position has fourteen majors-and-minors" \
    [::reviewreport::majorsMinors $openingFen] 14
checkEq "and no mixedness" [::reviewreport::mixedness $openingFen] 0
check "it is not over on Smyrnov" [expr {![::reviewreport::smyrnovOver $openingFen]}]
check "so the initial position is still the opening" \
    [expr {![::reviewreport::openingOver $openingFen]}]
set got ""
catch { set got [::reviewreport::pointsOnBoard $openingFen] }
checkEq "and 78 points on the board" $got 78
check "the initial position is not an endgame" \
    [expr {![::reviewreport::endgameNow $openingFen]}]

# Smyrnov's test, side by side.
check "both sides developed and connected is over" \
    [::reviewreport::smyrnovOver $smyrnovFen]
check "and the opening has ended" [::reviewreport::openingOver $smyrnovFen]
check "one knight still at home and it is not over" \
    [expr {![::reviewreport::smyrnovOver $halfMetFen]}]
check "so the opening continues" [expr {![::reviewreport::openingOver $halfMetFen]}]
check "a side with one rook needs no connection" \
    [::reviewreport::smyrnovOver $rookLessFen]
check "but its other conditions still hold" \
    [expr {![::reviewreport::smyrnovOver $rookLessHalfFen]}]
check "rooks on the second rank are connected" \
    [::reviewreport::smyrnovOver $rankFen]
check "and rooks on a file are connected" [::reviewreport::smyrnovOver $fileFen]
check "a king between them is not" \
    [expr {![::reviewreport::smyrnovOver $unconnectedFen]}]

# mixedness, ported from the plugin, closes a tangle early.
check "mixedness sees the sharp centre" \
    [expr {[::reviewreport::mixedness $sharpFen] > 150}] \
    "got [::reviewreport::mixedness $sharpFen]"
check "and that position is not over on Smyrnov" \
    [expr {![::reviewreport::smyrnovOver $sharpFen]}]
check "so mixedness closes the opening on its own" \
    [::reviewreport::openingOver $sharpFen]
checkEq "exactly 150 is not above the threshold" \
    [::reviewreport::mixedness $mixed150Fen] 150
check "so it does not close the opening" \
    [expr {![::reviewreport::openingOver $mixed150Fen]}]

# The material net. Both back ranks are still occupied and neither development
# signal fires; ten majors-and-minors is four gone from fourteen.
check "ten majors-and-minors is over" [::reviewreport::openingOver $tenFen]
checkEq "and eleven is the count" [::reviewreport::majorsMinors $elevenFen] 11
check "eleven is not" [expr {![::reviewreport::openingOver $elevenFen]}]

# Which signal ended the opening, and the number that crossed: the coach's FACTS
# names it, so a reader can check the boundary against the board instead of
# taking a move number on trust. The order is the one the test has always
# applied, and "" is "still an opening".
checkEq "a position still in the opening names no signal" \
    [::reviewreport::openingBoundary $openingFen] ""
checkEq "the material signal carries the count it fell to" \
    [::reviewreport::openingBoundary $tenFen] {signal pieces value 10}
checkEq "Smyrnov's test is its own signal" \
    [dict get [::reviewreport::openingBoundary $smyrnovFen] signal] smyrnov
checkEq "and mixedness carries the score that crossed 150" \
    [dict get [::reviewreport::openingBoundary $sharpFen] signal] mixedness
check "its value is above the threshold, not the threshold itself" \
    [expr {[dict get [::reviewreport::openingBoundary $sharpFen] value] > 150}] \
    [::reviewreport::openingBoundary $sharpFen]
checkEq "at exactly 150 there is no boundary" \
    [::reviewreport::openingBoundary $mixed150Fen] ""

# The boundary the report writes: the first ply whose position is over, less
# one. `openingTo` is the ply the opening phase ends on.
proc phaseMoves {default total overrides} {
    set out {}
    for {set ply 1} {$ply <= $total} {incr ply} {
        set fen $default
        foreach o $overrides {
            lassign $o from f
            if {$ply >= $from} { set fen $f }
        }
        lappend out [dict create ply $ply side [expr {$ply % 2 ? "white" : "black"}] \
            fen_after $fen classification good eval_before_white 0 \
            eval_after_white 0 cp_loss 0]
    }
    return $out
}

set ph [::reviewreport::phaseSplit [phaseMoves $openingFen 30 \
    [list [list 18 $sharpFen] [list 26 $smyrnovFen]]]]
checkEq "mixedness at 18 closes the opening at 17" [dict get $ph opening to] 17
set ph [::reviewreport::phaseSplit [phaseMoves $openingFen 30 \
    [list [list 18 $smyrnovFen] [list 26 $sharpFen]]]]
checkEq "Smyrnov at 18 closes it at 17 as well" [dict get $ph opening to] 17
set ph [::reviewreport::phaseSplit [phaseMoves $openingFen 30 \
    [list [list 26 $sharpFen]]]]
checkEq "a mixedness that first fires at 26 closes it at 25" [dict get $ph opening to] 25
set ph [::reviewreport::phaseSplit [phaseMoves $openingFen 30 \
    [list [list 22 $tenFen]]]]
checkEq "the material net firing at 22 closes it at 21" [dict get $ph opening to] 21
set ph [::reviewreport::phaseSplit [phaseMoves $openingFen 20 \
    [list [list 9 $smyrnovFen]]]]
checkEq "no floor: Smyrnov met at 9 closes it at 8" [dict get $ph opening to] 8

set moves [phaseMoves $openingFen 20 [list [list 13 $endFen]]]
set moves [lmap m $moves {
    if {[dict get $m ply] == 10} {
        dict merge $m {classification blunder eval_after_white -200 cp_loss 200}
    } else { set m }
}]
set ph [::reviewreport::phaseSplit $moves]
checkEq "the endgame starts where it is reached" [dict get $ph endgame from] 13
check "the opening has both sides' accuracy" \
    [expr {[dict exists [dict get $ph opening] accW] && [dict exists [dict get $ph opening] accB]}]

# The same boundary end to end, on the material total alone. The position is 25
# points of pieces and sixteen pawns (41 on the board, seven majors-and-minors)
# from ply 15 and drops to 26 at ply 22: the endgame starts at 22, not at 15,
# because the board total is what crosses. Nothing here asks for the queens off.
set boundaryMoves [phaseMoves $openingFen 30 \
    [list [list 15 $pawnyEndFen] [list 22 $twentySixFen]]]
set phb [::reviewreport::phaseSplit $boundaryMoves]
set midTo ""
catch { set midTo [dict get $phb middlegame to] }
set endFrom ""
catch { set endFrom [dict get $phb endgame from] }
checkEq "the opening ends where the material net fires" \
    [dict get $phb opening to] 14
checkEq "the middlegame runs to the ply before the total crosses" $midTo 21
checkEq "and the endgame starts where the board total crosses 26" $endFrom 22

# A phase that is all book has no measured move. It must not be reported as
# 0.0% accuracy, nor chosen as the weakest phase.
set bookMoves {}
for {set ply 1} {$ply <= 6} {incr ply} {
    lappend bookMoves [dict create ply $ply side [expr {$ply % 2 ? "white" : "black"}] \
        classification book eval_before_white "" eval_after_white "" cp_loss 0 \
        fen_after $openingFen]
}
set ph [::reviewreport::phaseSplit $bookMoves]
check "an all-book phase has no figures" \
    [expr {[dict get $ph opening] eq ""}]

# A collected list can have holes. ::reviewreport::collect drops a ply it cannot
# judge (no sc_move target, no verdict, or judge returns ""), so a 20-ply game
# reaches the split as 19 entries whose last ply is still 20. The phase
# boundaries therefore have to be plies, not a count of the list: taking
# [llength $moves] as the last ply leaves the tail outside every range, and the
# report's phase figures then describe less than the game.
set holed [phaseMoves $openingFen 20 [list [list 15 $endFen]]]
set holed [lmap m $holed {
    if {[dict get $m ply] == 11} { continue } else { set m }
}]
checkEq "the synthetic list has the hole" [llength $holed] 19
checkEq "and still ends on ply 20" [dict get [lindex $holed end] ply] 20

set ph [::reviewreport::phaseSplit $holed]
set ranges {}
foreach phase {opening middlegame endgame} {
    set d [dict get $ph $phase]
    if {$d ne ""} { lappend ranges [list $phase [dict get $d from] [dict get $d to]] }
}
set loose {}
foreach m $holed {
    set ply [dict get $m ply]
    set hits 0
    foreach r $ranges {
        lassign $r name from to
        if {$ply >= $from && $ply <= $to} { incr hits }
    }
    if {$hits != 1} { lappend loose "$ply in $hits" }
}
check "every collected ply is in exactly one phase" \
    [expr {[llength $loose] == 0}] "off: [join $loose {, }] -- ranges: $ranges"
checkEq "the last phase reaches the last collected ply" \
    [lindex [lindex $ranges end] 2] 20

puts "\nthe header"

set text [::reviewreport::headerText $moves]
check "it carries the marker" [expr {[string first {[Game review]} $text] == 0}]
check "both sides are reported" [expr {[string first "White:" $text] >= 0 && [string first "Black:" $text] >= 0}]
check "the key moments" [expr {[string first "Key moments:" $text] >= 0}]
check "and the phases" [expr {[string first "Phases:" $text] >= 0}]
# A scoresheet counts moves, not plies: the header must read "moves 1-13", not
# "1-26", or the reader is given a number no PGN uses.
check "the phase boundaries are in moves" \
    [expr {[string first "opening moves 1-" $text] >= 0}]
check "the figure is called accuracy, and no vendor's name" \
    [expr {[string first "% accuracy" $text] >= 0 && [string first "CAPS" $text] < 0}]
checkEq "a second run strips the old block" \
    [::reviewreport::stripHeader "A note.\n$text"] "A note."
# The block is written on a line of its own; a sentence that mentions the
# marker in passing is the reader's and stays whole.
checkEq "a passing mention is not a block" \
    [::reviewreport::stripHeader "See \[Game review\] notes below."] \
    "See \[Game review\] notes below."

puts "\nthe performance rating"

# One rating per side, and it replaces the accuracy+ACPL estimate instead of
# joining it: two ratings for one player is the same mistake as two accuracies.
check "a rating line for each side" \
    [expr {[regexp -all {performance rating \(from this game\): ≈[0-9]+} $text] == 2}] \
    [regexp -all -inline {performance rating[^\n]*} $text]
check "the accuracy+ACPL estimate is gone, not beside it" \
    [expr {[string first "estimated Elo" $text] < 0}]
# One figure for one player: the number the header prints is that side's own
# accuracy+ACPL estimate, which is what the coach's level band reads. A report
# that printed the calibration table's number beside a level named from the
# curve showed "≈2400" and "club player" for the same player in one review.
set wsum [::reviewreport::sideSummary $moves white]
set bsum [::reviewreport::sideSummary $moves black]
set printed [lmap {_ r} [regexp -all -inline {≈([0-9]+)} $text] { string trim $r }]
checkEq "the header prints the estimate for each side's own figures" \
    $printed [list [dict get $wsum rating] [dict get $bsum rating]]
checkEq "and that is that side's accuracy+ACPL estimate, not a table row" \
    [dict get $wsum rating] \
    [::reviewreport::estimateElo [dict get $wsum accuracy] [dict get $wsum acpl]]
check "the block carries no band" [expr {[string first "±" $text] < 0}]

# Nothing derived from the internal statistic reaches the reader: no loss
# figure, no kept percentage, no estimate-minus-actual.
check "no expected-score figure and no kept percentage" \
    [expr {[string first "kept" $text] < 0 && [string first "expected score" $text] < 0}]

# Ratings are not a runtime input. The report never sees the header, and a move
# list whose entries carry ratings must produce the very same block, byte for
# byte: the test that the estimate cannot be reading one. Neither rating, one
# rating, both - the line is the moves' own.
set noRating {}
set whiteOnly {}
set both {}
foreach m $moves {
    lappend noRating [dict merge $m {white_elo "" black_elo ""}]
    lappend whiteOnly [dict merge $m {white_elo 2710 black_elo ""}]
    lappend both [dict merge $m {elo 2710 opp_elo 2480 white_elo 2710 black_elo 2480}]
}
checkEq "the block is identical when neither game carries a rating" \
    [::reviewreport::headerText $noRating] $text
checkEq "the block is identical when one game carries a rating" \
    [::reviewreport::headerText $whiteOnly] $text
checkEq "the block is identical when both games carry a rating" \
    [::reviewreport::headerText $both] $text

puts "\nthe header speaks the written word"

# The Labels-tab boxes choose which word a move's comment carries. The header
# speaks the same vocabulary: the tally counts the word actually written, and a
# key moment names its label only when that word is written. The moves are built
# first without the review layer (every word written), then the layer is loaded:
# with every box on its header must be the same block byte for byte.
proc wmv {ply side cls before after loss san {base ""}} {
    return [dict create ply $ply side $side classification $cls \
        fen_before "" fen_after "" \
        eval_before_white $before eval_after_white $after cp_loss $loss \
        san $san base $base]
}
set wm [list \
    [wmv 1  white great 100 100 0 e4 best] \
    [wmv 2  black good 100 100 0 e5] \
    [wmv 9  white good 20 20 0 Nf3] \
    [wmv 10 black good 50 50 0 Nf6] \
    [wmv 21 white miss 100 -300 400 Qh5 mistake] \
    [wmv 22 black book "" "" 0 a6] \
    [wmv 31 white excellent 0 0 0 d4] \
    [wmv 32 black inaccuracy 0 -20 20 a5] \
    [wmv 41 white book "" "" 0 a3] \
    [wmv 42 black mistake 50 -100 150 Nf6]]
set wplain [::reviewreport::headerText $wm]
source [file join $root tcl tools move_labels.tcl]
source [file join $root tcl tools score_seed.tcl]
source [file join $root tcl tools engine_limits.tcl]
source [file join $root tcl tools game_review.tcl]
::review::reset
set wtext [::reviewreport::headerText $wm]
checkEq "with every box on the header is byte-identical to the classification's" \
    $wtext $wplain
checkEq "with every box on the tally is the classification's" \
    [regexp -inline -line {White moves: [^\n]*} $wtext] \
    {{White moves: 1 great, 1 excellent, 1 good, 1 book, 1 miss}}
checkEq "and Black's the same" \
    [regexp -inline -line {Black moves: [^\n]*} $wtext] \
    {{Black moves: 2 good, 1 book, 1 inaccuracy, 1 mistake}}
checkEq "the key moments name the classification's word" \
    [regexp -inline -line {Key moments: [^\n]*} $wtext] \
    {{Key moments: 1.e4 (great); 11.Qh5 (miss); 16...a5 (inaccuracy); 21...Nf6 (mistake)}}

# A box turned off removes its word from the tally.
::review::setValue write_good 0
checkEq "with good off its moves drop out of the tally" \
    [regexp -inline -line {White moves: [^\n]*} [::reviewreport::headerText $wm]] \
    {{White moves: 1 great, 1 excellent, 1 book, 1 miss}}
checkEq "for Black too" \
    [regexp -inline -line {Black moves: [^\n]*} [::reviewreport::headerText $wm]] \
    {{Black moves: 1 book, 1 inaccuracy, 1 mistake}}
::review::setValue write_excellent 0
checkEq "with excellent off too its moves drop out" \
    [regexp -inline -line {White moves: [^\n]*} [::reviewreport::headerText $wm]] \
    {{White moves: 1 great, 1 book, 1 miss}}
::review::reset

# A label with a fallback counts under the word it falls back to.
::review::setValue write_great 0
checkEq "with great off a great move counts under best" \
    [regexp -inline -line {White moves: [^\n]*} [::reviewreport::headerText $wm]] \
    {{White moves: 1 best, 1 excellent, 1 good, 1 book, 1 miss}}
checkEq "and its key moment reads (best)" \
    [regexp -inline -line {Key moments: [^\n]*} [::reviewreport::headerText $wm]] \
    {{Key moments: 1.e4 (best); 11.Qh5 (miss); 16...a5 (inaccuracy); 21...Nf6 (mistake)}}
::review::setValue write_best 0
checkEq "with best off too it is counted nowhere" \
    [regexp -inline -line {White moves: [^\n]*} [::reviewreport::headerText $wm]] \
    {{White moves: 1 excellent, 1 good, 1 book, 1 miss}}
checkEq "and its key moment has no parenthetical" \
    [regexp -inline -line {Key moments: [^\n]*} [::reviewreport::headerText $wm]] \
    {{Key moments: 1.e4; 11.Qh5 (miss); 16...a5 (inaccuracy); 21...Nf6 (mistake)}}
::review::reset

::review::setValue write_miss 0
checkEq "with miss off a missed chance counts under its base grade" \
    [regexp -inline -line {White moves: [^\n]*} [::reviewreport::headerText $wm]] \
    {{White moves: 1 great, 1 excellent, 1 good, 1 book, 1 mistake}}
checkEq "and its key moment names the base grade" \
    [regexp -inline -line {Key moments: [^\n]*} [::reviewreport::headerText $wm]] \
    {{Key moments: 1.e4 (great); 11.Qh5 (mistake); 16...a5 (inaccuracy); 21...Nf6 (mistake)}}
::review::reset

::review::setValue write_book 0
checkEq "with book off book moves drop out of the tally" \
    [regexp -inline -line {White moves: [^\n]*} [::reviewreport::headerText $wm]] \
    {{White moves: 1 great, 1 excellent, 1 good, 1 miss}}
checkEq "for Black too" \
    [regexp -inline -line {Black moves: [^\n]*} [::reviewreport::headerText $wm]] \
    {{Black moves: 2 good, 1 inaccuracy, 1 mistake}}
# Restore the defaults so nothing leaks into the sections below (setValue saves
# into ::reviewopt as it goes, and reset only restores the working copy).
::review::reset
array unset ::reviewopt

puts "\nthe block removal"

# The block is the marker line and the indented lines under it, and nothing
# else. It used to be "the marker to the next [ or the end of the comment",
# which ate whatever the player had typed below the block - and the writer
# appends the block last, so a note typed under it sat behind the marker.
checkEq "a note above the block survives" \
    [::reviewreport::stripHeader "My note.\n$text"] "My note."
checkEq "a note below the block survives" \
    [::reviewreport::stripHeader "$text\nA note typed below."] "A note typed below."

# Two writes through the writer itself, with the pass's own collection stubbed
# out: the note under the block has to be there after the second review.
set ::loc 0
set ::comments [dict create]
proc sc_move {what {n 0}} {
    if {$what eq "ply"} { set ::loc $n }
    return ""
}
proc sc_pos {what args} {
    switch -- $what {
        location { return $::loc }
        getComment { return [expr {[dict exists $::comments $::loc] ? [dict get $::comments $::loc] : ""}] }
        setComment { dict set ::comments $::loc [lindex $args 0] ; return "" }
    }
    return ""
}
namespace eval ::review {}
proc ::review::cursorSave {} { return [list $::loc 0] }
proc ::review::cursorRestore {c} { set ::loc [lindex $c 0] ; return 1 }
set ::stubMoves $moves
proc ::reviewreport::collect {p results} { return $::stubMoves }
set ::pass [dict create report 1]
dict set ::comments 0 "Opening idea: Nf3 first.\n\n$text\nRemember to check c5."
::reviewreport::write $::pass {}
::reviewreport::write $::pass {}
set comment [dict get $::comments 0]
check "a note below the block survives the next review" \
    [expr {[string first "Remember to check c5." $comment] >= 0}] \
    "got [string map {\n {\\n}} $comment]"
check "and the note above it" \
    [expr {[string first "Opening idea: Nf3 first." $comment] >= 0}]
checkEq "the block is written once" [regexp -all {\[Game review\]} $comment] 1
check "the block carries the review's green" \
    [expr {[string first $::commentcolors::reviewColor $comment] >= 0}]
set wrapped [::commentcolors::wrapReviewLines $text]
checkEq "a wrapped block is stripped with its spans" \
    [::reviewreport::stripHeader "A note.\n$wrapped"] "A note."
checkEq "a note below a wrapped block survives" \
    [::reviewreport::stripHeader "$wrapped\nA note typed below."] "A note typed below."
# Each non-empty line is one span; two writes must leave the block, not stack
# a second set of wrappers.
set blockLines 0
foreach line [split $text "\n"] { if {$line ne ""} { incr blockLines } }
checkEq "two writes leave one span per block line" \
    [regexp -all {<span style="color:#008000">} $comment] $blockLines

puts "\nthe window's language"

# The block is written into the game, so its words are the reader's words. The
# English text above is the default; here a language file is simulated, the way
# the Spanish one carries these keys.
namespace eval ::movelabels {}
proc ::movelabels::text {label} { return [::tr "MoveLabel[string totitle $label]"] }
proc ::tr {tag} {
    switch -- $tag {
        White                  { return "Blancas" }
        Black                  { return "Negras" }
        ReviewReportMarker     { return "Revisión de la partida" }
        ReviewReportSide       { return "%s: %s%% de precisión, ACPL %d" }
        ReviewEstimatedRating  { return "valoración de rendimiento (de esta partida)" }
        moves                  { return "jugadas" }
        ReviewReportKeyMoments { return "Momentos clave: %s" }
        ReviewReportPhases     { return "Fases: %s" }
        ReviewReportPhase      { return "%s: jugadas %d-%d (%s %.1f / %s %.1f)" }
        ReviewReportOpening    { return "apertura" }
        ReviewReportMiddlegame { return "medio juego" }
        ReviewReportEndgame    { return "final" }
        MoveLabelGood          { return "Buena" }
        MoveLabelBlunder       { return "Error grave" }
    }
    return $tag
}
set spanish [::reviewreport::headerText $moves]
check "the marker follows the language" \
    [expr {[string first "\[Revisión de la partida\]" $spanish] == 0}]
check "the tally uses the label words the scoresheet uses" \
    [expr {[string first "Buena" $spanish] >= 0 \
        && [string first "Error grave" $spanish] >= 0}]
# The line counts what was played, so it says so in the catalogue's own word for
# moves - not a review-only "labels" that has to be translated a second time.
check "the tally is of moves, in the reader's word for them" \
    [expr {[string first "Blancas jugadas:" $spanish] >= 0}] $spanish
check "and the key moments and phases are translated" \
    [expr {[string first "Momentos clave" $spanish] >= 0 \
        && [string first "apertura: jugadas" $spanish] >= 0}]
checkEq "a block written before the language changed is still stripped" \
    [::reviewreport::stripHeader "A note.\n$text"] "A note."
checkEq "and one written in the new language" \
    [::reviewreport::stripHeader "A note.\n$spanish"] "A note."

puts "\nthe catalogues this session never loaded"

# ::translations holds English and the window's own language and nothing else,
# so after a restart in another language an earlier block's marker is spelled in
# a catalogue the table no longer carries. A language still in ::langSourceFile
# has never been sourced: its marker is read from its own file.
set ::scidTclDir [file join $root tcl]
set ::languages {E D}
array set ::langSourceFile {E english.tcl D deutsch.tcl}
array set ::langEncoding {E utf-8 D utf-8}
check "a catalogue this session never sourced contributes its marker" \
    [expr {"Spielrezension" in [::reviewreport::markers]}]
checkEq "and a block written with it is stripped, not left beside the new one" \
    [::reviewreport::stripHeader "Mein Kommentar.\n\[Spielrezension\]\n  White: 90% accuracy"] \
    "Mein Kommentar."
# A strip must never fail over one odd key: a key no catalogue defines answers
# empty rather than an error or the key itself.
checkEq "a key no catalogue defines is empty, not an error" \
    [::reviewreport::catalogueWord D NoSuchReviewKey] ""

# English is loaded in every session, so it answers from the table and never
# pays for a read - even with its file out of reach.
set ::translations(E,ReviewReportMarker) "Loaded English marker"
unset ::langSourceFile(E)
checkEq "a loaded language answers from the table, not the file" \
    [::reviewreport::catalogueWord E ReviewReportMarker] "Loaded English marker"
# The file read is a session cost, not a review cost: the cached word is still
# answered after the catalogue stops being reachable, and only a key not asked
# for before falls back to empty.
unset ::langSourceFile(D)
checkEq "a word already read is answered from the cache" \
    [::reviewreport::catalogueWord D ReviewReportMarker] "Spielrezension"
checkEq "and a key it had not read falls back to empty" \
    [::reviewreport::catalogueWord D ReviewCoachEndgamePhase] ""

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
