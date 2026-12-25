#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_book_end_app.tcl -- variations do not end the review's book walk.
#
#   xvfb-run -a ./scidCommunity tests/tcl/review_book_end_app.tcl
#
# ::review::bookEnd walked the game with ::move::Forward, which at a move with
# variations draws the arrows (the default) or asks which line to take, and does
# not move: the opening seemed to end at the first variation.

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

sc_base switch [sc_base create MEMORY review_book_end]
sc_game new
# Six book moves, then one the book does not have; variations on moves 1 and 3.
foreach san {e4 e5 Nf3 Nc6 Bb5 a6 h4} { sc_move addSan $san }
foreach {ply san} {0 d4 4 Bc4} {
    sc_move ply $ply
    sc_var create
    sc_move addSan $san
    sc_var exit
}
sc_move ply 0
::notify::GameChanged
update

set book [file join $root books gm2600.bin]
foreach {popup arrows} {0 0 0 1 1 0 1 1} {
    set ::showVarPopup $popup
    set ::showVarArrows $arrows
    set marks $::board::_mark(.main.board)
    checkEq "popup $popup arrows $arrows: book end" [::review::bookEnd $book 5 1] 6
    update
    checkEq "popup $popup arrows $arrows: no variation window" [winfo exists .variations] 0
    checkEq "popup $popup arrows $arrows: no arrows left" \
        [expr {$::board::_mark(.main.board) eq $marks}] 1
    destroy .variations
    set ::board::_mark(.main.board) $marks
}

puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
