# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# score_seed.tcl -- reading stored evaluations back into the score graph.
#
#   tclsh tests/tcl/score_seed.tcl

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
source [file join $root tcl tools score_seed.tcl]

puts "seed"

# The plain forms every exporter writes.
checkEq "a score" [::seed::score {[%eval 0.34]}] 34
checkEq "a negative score" [::seed::score {[%eval -1.20]}] -120
checkEq "zero" [::seed::score {[%eval 0.00]}] 0
checkEq "a mate" [::seed::score {[%eval #3]}] 99700
checkEq "a mate against" [::seed::score {[%eval #-3]}] -99700
checkEq "a mate already delivered" [::seed::score {[%eval #0]}] 100000

# Depth suffixes: Lichess writes score,depth and some exporters write score/depth.
checkEq "a score with a depth" [::seed::score {[%eval 0.34,18]}] 34
checkEq "a decimal comma with a depth" [::seed::score {[%eval -6,64/23]}] -664

# Surrounding text and other comments are ignored.
checkEq "embedded in a comment" [::seed::score {A good move. [%eval 1.05] Indeed.}] 105
checkEq "no evaluation" [::seed::score {A good move.}] {}
checkEq "an empty comment" [::seed::score {}] {}
checkEq "a malformed token" [::seed::score {[%eval abc]}] {}
checkEq "a token with trailing junk is not a score" [::seed::score {[%eval 0.34junk]}] {}
checkEq "a leading plus is still a score" [::seed::score {[%eval +0.20]}] 20

# The graph's range is a dozen pawns; a tablebase score must not flatten it.
checkEq "clamped high" [::seed::score {[%eval 25.00]}] 1200
checkEq "clamped low" [::seed::score {[%eval -25.00]}] -1200

# The graph's label for a seeded point.
checkEq "a positive score label" [::seed::label 34] {+0.34}
checkEq "a negative score label" [::seed::label -120] {-1.20}
checkEq "a mate label" [::seed::label 99700] {#3}
checkEq "a mate against" [::seed::label -99700] {#-3}
checkEq "a mate already delivered" [::seed::label 100000] {#0}
# The chart's click path calls a point's callback with an empty score, so the
# label has to answer "" rather than format nothing.
set err [catch { ::seed::label "" } emptyLabel]
checkEq "an empty score does not raise" $err 0
checkEq "and has no label" $emptyLabel {}

# A mate is a mate for the labels module, which builds the encoding, and not for a
# threshold kept here. This module's own threshold was 94000, so every mate past
# the 60th printed as a number - +939.00 for a mate in 61 - which is outside every
# score a reader can believe and is not a "#" either. The game's review writes
# this token and the ladder reads it back, so the two have to agree.
check "the encoding's origin is the labels module's" \
    [expr {$::seed::MATE_CP == 100000}]
set mateLabels 1
set roundTrip 1
foreach d {1 2 17 59 60 61 99 100} {
    set cp [::movelabels::mateToCp $d]
    if {[::seed::label $cp] ne "#$d"} {
        set mateLabels 0
        puts "    (mate $d printed [::seed::label $cp])"
    }
    if {[::seed::score "\[%eval [::seed::label $cp]\]"] != $cp} { set roundTrip 0 }
    set neg [expr {-$cp}]
    if {[::seed::label $neg] ne "#-$d"} { set mateLabels 0 }
    if {[::seed::score "\[%eval [::seed::label $neg]\]"] != $neg} { set roundTrip 0 }
}
check "every mate prints as #N, however far off" $mateLabels
check "and the token reads back to the same score" $roundTrip
checkEq "a mate past the encoding's reach is clamped, not a number" \
    [::seed::score {[%eval #150]}] 90000

# Nothing this module prints is outside a score a reader can believe, unless it
# is a mate: an engine's proved-win cp (9165, or 20000 for a tablebase win) is not
# 91.65 pawns, and the review's ladder reads it at the same ceiling.
set insideRange 1
foreach cp {-20000 -9165 -2001 -2000 -800 0 800 2000 2001 9165 20000} {
    set txt [::seed::label $cp]
    if {[scan $txt %f v] != 1 || abs($v) > 200.0} {
        set insideRange 0
        puts "    ($cp printed $txt)"
    }
}
check "no score prints outside +/-200.00" $insideRange
checkEq "a proved win prints at the ceiling" [::seed::label 9165] {+20.00}
checkEq "and so does a tablebase win" [::seed::label -20000] {-20.00}
checkEq "an ordinary score is untouched" [::seed::label -489] {-4.89}

# The chart can show scores from the side to move; the stored value is White's.
checkEq "white's chart keeps the stored sign" [::seed::forSide -35 black white] -35
checkEq "an engine-side chart flips a black-to-move point" [::seed::forSide -35 black engine] 35
checkEq "and leaves a white-to-move one alone" [::seed::forSide 35 white engine] 35

# A game's comments, one per position from the start.
set comments [list {opening} {[%eval 0.20]} {} {[%eval -0.35]} {}]
set points [::seed::points $comments]
checkEq "the first comment is the position before move 1" [dict exists $points 0] 0
checkEq "a score lands on its ply" [dict get $points 1] 20
checkEq "a gap stays a gap" [dict exists $points 2] 0
checkEq "and the next score is still read" [dict get $points 3] -35
checkEq "two of five comments carry one" [dict size $points] 2
checkEq "an evaluation before the first move is not a ply" \
    [dict exists [::seed::points [list {[%eval 0.20]} {}]] 0] 0

# Half the plies is the point at which the graph stops needing an engine pass.
check "a half-covered game counts as covered" [::seed::covers {1 10 2 20} 4]
check "a stray comment does not" [expr {![::seed::covers {1 10} 8]}]
check "an empty game is not covered" [expr {![::seed::covers {} 0]}]

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
