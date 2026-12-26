#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# comment_right_click_app.tcl -- the contextual menu of the Notation acts on the
# move or comment that was clicked, and opening it changes nothing.
#
#   xvfb-run -a ./scidCommunity tests/tcl/comment_right_click_app.tcl

set fails 0
set checks 0
proc checkEq {label got want} {
    incr ::checks
    if {$got eq $want} {
        puts "  ok   $label"
    } else {
        incr ::fails
        puts "  FAIL $label -- got '$got', want '$want'"
    }
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
cd $root
if {[catch {source -encoding utf-8 [file join $root tcl start.tcl]} err]} {
    puts "FAIL sourcing tcl/start.tcl -- $err"
    puts "\n0 checks, 1 failures"
    exit 1
}
update idletasks

# A posted menu would wait for the user.
proc tk_popup {args} {}
proc settle {} {
    for {set i 0} {$i < 4} {incr i} {
        after 30 {set ::tick 1}
        vwait ::tick
        update
    }
}
# Leaves in ::before the place before the click: bringing the text into view can
# scroll the window.
proc rightClick {what} {
    set text .pgnWin.text
    set index [$text search -- $what 1.0]
    $text see $index
    settle
    set ::before [whereNow]
    lassign [$text bbox $index] x y width height
    set at [list -x [expr {$x + 1}] -y [expr {$y + $height / 2}]]
    event generate $text <Motion> {*}$at
    event generate $text <ButtonPress-$::MB3> {*}$at
    event generate $text <ButtonRelease-$::MB3> {*}$at
    settle
}
set menu .pgnWin.text.ctxtMenu
proc deleteState {} { return [$::menu entrycget [tr EditDelete] -state] }
proc whereNow {} { return [list [sc_move pgn] [sc_var level] [.pgnWin.text yview]] }
proc has {args} { return [lmap text $args { string match "*$text*" [sc_game pgn] }] }

sc_base switch [sc_base create MEMORY comment_right_click]
set long [string repeat "A long comment that fills the window. " 60]
sc_game new
sc_game import "1.e4 e5 2.Nf3 Nc6 3.Bb5 ( {Quiet} 3.Bc4 Bc5 {Usual} ( 3...Nf6 {Knights} 4.Ng5 ) 4.c3 ) 3...a6 4.Ba4 {Played} Nf6 ( 4...d6 {Steinitz} 5.c3 {$long} ) 5.O-O {$long} Be7 {Far} *"
if {![winfo exists .pgnWin]} { ::pgn::OpenClose }
sc_move start
updateBoard -pgn
settle

foreach {what label state} {
    Ng5 "a move of an inner variation" normal
    Usual "a comment of a variation" normal
    Quiet "the comment before a variation" normal
    Nf3 "a move of the main line" disabled
    Played "a comment of the main line" disabled
} {
    rightClick $what
    checkEq "$label: Delete Variation" [deleteState] $state
}
.pgnWin.text yview moveto 0
settle
rightClick Usual
checkEq "the menu alone goes nowhere and scrolls nothing" [whereNow] $before

sc_move end
updateBoard
settle
.pgnWin.text yview moveto 0
settle
rightClick Steinitz
checkEq "nor when the current move is out of view" [whereNow] $before

# The current move is in another variation.
rightClick Knights
$menu invoke [tr EditDelete]
settle
checkEq "Delete Variation deletes the one clicked" [has Knights Usual Steinitz] {0 1 1}
rightClick Bc5
$menu.evals1 invoke "!?"
settle
checkEq "a symbol goes to the move clicked" [has {Bc5 $5}] 1
rightClick Quiet
$menu invoke [tr EditMain]
settle
checkEq "Make Main Line promotes the one clicked" \
    [regexp {3\.Bc4.*\(.*3\.Bb5} [sc_game pgn]] 1

sc_move start
sc_move forward 4
# It plays the first move of the variation too.
sc_var moveInto 0
sc_move back
set start [sc_move pgn]
::pgn::CheckRepetition
checkEq "looking for repetitions does not leave the start of a variation" \
    [list [sc_move pgn] [sc_var level]] [list $start 1]
sc_move pgn $start
::pgn::ShowBoard .pgnWin.text m_2 0 0
::pgn::HideBoard
checkEq "nor does the board of the middle button" \
    [list [sc_move pgn] [sc_var level]] [list $start 1]

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
