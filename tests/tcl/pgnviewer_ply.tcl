# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# pgnviewer_ply.tcl -- the PGN viewer opens at the game list's ply.
#
#   xvfb-run -a ./scidCommunity tests/tcl/pgnviewer_ply.tcl
#
# "Open in PGN viewer" in the game list passes the filter ply, the main-line
# half-move count that Load Game hands to sc_move ply. The viewer numbers its
# positions differently: one entry per position of sc_base getGame, variations
# included, so a ply is not an index once the game has a variation before it.
# This maps every main-line ply of real games (comments, nested variations, a
# game from a FEN) through ::pgnviewer::goPositionMainLine and checks that the
# viewer shows the position sc_move ply reaches. It needs the binary's own
# sc_base getGame, so it runs inside the built application.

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
source -encoding utf-8 [file join $root tcl windows pgnviewer.tcl]

# The window itself is not built here: record where the viewer is sent.
proc ::pgnviewer::update {w n ply} { set ::pgnviewer::_move($n) $ply }

set pgn {[Event "Viewer ply test"]
[Site "?"]
[Date "2026.12.03"]
[Round "1"]
[White "White A"]
[Black "Black A"]
[Result "1-0"]

{Opening remark} 1. e4 {King pawn} (1. d4 d5 (1... Nf6 2. c4 {Indian}) 2. c4)
1... e5 2. Nf3 $1 Nc6 (2... d6 {Philidor} 3. d4) 3. Bb5 {Spanish} a6 4. Ba4 Nf6
5. O-O 1-0

[Event "Viewer ply test"]
[Site "?"]
[Date "2026.12.03"]
[Round "2"]
[White "White B"]
[Black "Black B"]
[Result "*"]
[SetUp "1"]
[FEN "rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2"]

2. Nf3 {from FEN} (2. Bc4 Nf6) 2... Nc6 3. Bc4 Bc5 *
}
set tmp [file join [expr {[info exists ::env(TEMP)] ? $::env(TEMP) : "/tmp"}] pgnviewer_ply_[pid].pgn]
set fd [open $tmp w]
puts -nonewline $fd $pgn
close $fd
set id [sc_base create MEMORY pgnviewer_ply_test]
sc_base switch $id
sc_base import $id $tmp
file delete $tmp
checkEq "the base holds the two games" [sc_base numGames $id] 2

# Load game $g into viewer slot 1 the way Refresh does.
proc loadViewer {g} {
    set ::pgnviewer::_game(1) [sc_base getGame $::id $g]
    set ::pgnviewer::_maxply(1) [expr {[llength $::pgnviewer::_game(1)] - 1}]
    ::pgnviewer::calcMainline 1
    set ::pgnviewer::_move(1) 0
}
proc viewerFen {} { lindex $::pgnviewer::_game(1) $::pgnviewer::_move(1) 2 }
proc gameFen {g ply} { sc_game load $g; sc_move ply $ply; sc_pos fen }

foreach {g plies} {1 9 2 4} {
    puts "\n== game $g: every main-line ply =="
    loadViewer $g
    for {set p 0} {$p <= $plies} {incr p} {
        set ::pgnviewer::_move(1) 0
        ::pgnviewer::goPositionMainLine 1 $p
        checkEq "ply $p shows the position Load Game reaches" [viewerFen] [gameFen $g $p]
        lassign [lindex $::pgnviewer::_game(1) $::pgnviewer::_move(1)] rav depth
        checkEq "  and it is on the main line" "$rav $depth" "0 0"
    }
    puts "\n== game $g: a ply past the end =="
    set ::pgnviewer::_move(1) 0
    ::pgnviewer::goPositionMainLine 1 [expr {$plies + 1}]
    checkEq "the viewer stays at the start" $::pgnviewer::_move(1) 0
}

puts "\n== the game list's own ply =="
sc_filter search $id dbfilter moves {Bb5} wb 0
set items [lmap {item line deleted} [sc_base gameslist $id 0 10 dbfilter N+] { set item }]
checkEq "only game 1 plays Bb5, before move 5" $items [list 1_4]
lassign [split [lindex $items 0] _] g ply
loadViewer $g
::pgnviewer::goPositionMainLine 1 $ply
checkEq "the viewer shows the position before Bb5" [viewerFen] [gameFen $g $ply]
check "past the variations, its index is not the ply" [expr {$::pgnviewer::_move(1) > $ply}] \
    "index $::pgnviewer::_move(1), ply $ply"

puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
