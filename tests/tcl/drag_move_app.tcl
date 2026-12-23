#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# drag_move_app.tcl -- a piece dropped on its square does not travel there again.
#
#   xvfb-run -a ./scidCommunity tests/tcl/drag_move_app.tcl
#
# releaseSquare asks for no animation, because the hand has already moved the
# piece. A move the game did not have obeyed; one it already had, on the main
# line or in a variation, went through ::move::Follow and was animated from the
# square it had left. Steps and moves made by two clicks stay animated.

set fails 0
set checks 0
proc checkEq {label got want} {
    incr ::checks
    if {$got eq $want} {
        puts "  ok   $label"
    } else {
        incr ::fails
        puts "  FAIL $label -- got '$got' want '$want'"
    }
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
cd $root
if {[catch {source -encoding utf-8 [file join $root tcl start.tcl]} err]} {
    puts "FAIL sourcing tcl/start.tcl -- $err"
    puts "\n0 checks, 1 failures"
    exit 1
}
update
set ::animateDelay 200

sc_base switch [sc_base create MEMORY drag_move]
sc_game new
foreach san {e4 e5 Nf3} { sc_move addSan $san }
sc_move start
sc_var create
sc_move addSan d4
sc_var exit
sc_move start
::notify::GameChanged
update
# The tip of the day opens on a new profile and, on a small screen, covers the
# squares the pieces are dropped on.
destroy .tipsWin
update

proc moving {} { return $::board::_animate(.main.board,moving) }
proc settle {} { ::board::waitForAnimation 0; update }
# Where the pointer is, in the screen coordinates the bindings pass.
proc at {square} {
    lassign [::board::midSquare .main.board [::board::sq $square]] x y
    return [list [expr {int($x) + [winfo rootx .main.board.bd]}] \
                 [expr {int($y) + [winfo rooty .main.board.bd]}]]
}
proc drag {from to} {
    settle
    pressSquare [::board::sq $from]
    releaseSquare .main.board {*}[at $to]
    set res "[sc_game info previousMoveUCI] [moving]"
    settle
    return $res
}

checkEq "a drop on the game's next move is not animated" [drag e2 e4] "e2e4 0"
sc_move start; ::notify::PosChanged
checkEq "nor on the first move of a variation" [drag d2 d4] "d2d4 0"
checkEq "nor is a move the game did not have" [drag g8 f6] "g8f6 0"

sc_var exit
sc_move start
sc_move forward 1 ;# past the variation, where a step would ask which line
::notify::PosChanged; settle
::move::Forward
checkEq "a step forward is animated" "[sc_game info previousMoveUCI] [moving]" "e7e5 1"
settle
pressSquare [::board::sq g1]
pressSquare [::board::sq f3]
checkEq "a move made by two clicks is animated" "[sc_game info previousMoveUCI] [moving]" "g1f3 1"
settle

puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
