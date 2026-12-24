#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# tree_mask_annotations_app.tcl -- the Tree's Annotations option with a mask.
#
#   xvfb-run -a ./scidCommunity tests/tcl/tree_mask_annotations_app.tcl
#
# The annotations come from the database's games; the mask holds the user's
# own symbols. Ticking the option, stepping through the moves and unticking it
# must leave the mask's data and its "modified" state as they were. While it is
# ticked, a move without a mask symbol shows the database's one.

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
cd $root
if {[catch {source -encoding utf-8 [file join $root tcl start.tcl]} err]} {
    puts "FAIL sourcing tcl/start.tcl -- $err"
    puts "\n0 checks, 1 failures"
    exit 1
}
update idletasks

set base [sc_base create MEMORY tree_mask_annotations]
sc_base switch $base
# {move annotation}: e4 is questioned in two games, d4 is a novelty.
foreach {move nag} {e4 ? e4 ? d4 {$146} c4 {}} {
    sc_game new
    sc_move addSan $move
    if {$nag ne ""} { sc_pos addNag $nag }
    sc_game save 0
}
checkEq "the base holds the games" [sc_base numGames $base] 4

# A mask where e4 has the user's "!", d4 only an evaluation, which the column
# leaves out, and Nf3, with two symbols, is in no game.
sc_game new
set fen [::tree::mask::toShortFen [sc_pos fen]]
close [file tempfile tmp]
set maskFile [file join [file dirname $tmp] tree_mask_annotations_[pid].stm]
file delete $tmp
set fh [open $maskFile w]
puts $fh "set ::tree::mask::maskSerialized [list [list $fen [list {
    {e4 ! white {} {} {}} {d4 {$14} white {} {} {}} {Nf3 {!! $144} white {} {} {}}} {}]]]"
close $fh

::tree::make $base
update
::tree::mask::open $maskFile
set w .treeWin$base

proc refreshTree {} {
    sc_filter search $::base tree board
    ::tree::dorefresh $::base
    update
}
proc maskData {} { array get ::tree::mask::mask }
# The window's line of <move>, without the column of images.
proc line {move} {
    set t $::w.f.tl
    set at [$t search -regexp "(: |\\s)$move\\M" 1.0 end]
    if {$at eq ""} { return "" }
    return [$t get "$at linestart" "$at lineend"]
}
proc dbNags {} {
    lmap {a b} [$::w.f.tl tag ranges dbnag] { string trim [$::w.f.tl get $a $b] }
}

refreshTree
set data [maskData]
set plain [$w.f.tl get 1.0 end]
checkEq "the mask opens unmodified" $::tree::mask::dirty 0

$w.buttons.annotations invoke
refreshTree
checkEq "ticking leaves the mask's data" [maskData] $data
checkEq "and does not mark it modified" $::tree::mask::dirty 0
check "the user's symbol is shown" [regexp {!\s+1: e4} [line e4]] [line e4]
check "a move without one shows the database's" [regexp {N\s+\d: d4|\$146\s+\d: d4} [line d4]] [line d4]
checkEq "set apart, and only where the mask has none" [llength [dbNags]] 1
check "a mask evaluation stays on the line" [string match {*+=*} [line d4]] [line d4]
check "a move with two symbols shows both" [regexp {!!R\s+Nf3} [line Nf3]] [line Nf3]
set cols [lmap m {e4 d4} { string first ":" [line $m] }]
checkEq "the rows stay aligned" [lindex $cols 0] [lindex $cols 1]

sc_move addSan e4
refreshTree
sc_move back
refreshTree
checkEq "stepping leaves the mask's data" [maskData] $data
checkEq "stepping does not mark it modified" $::tree::mask::dirty 0

$w.buttons.annotations invoke
refreshTree
checkEq "unticking leaves the mask's data" [maskData] $data
checkEq "unticking does not mark it modified" $::tree::mask::dirty 0
checkEq "and the window is as before" [$w.f.tl get 1.0 end] $plain

file delete $maskFile
puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
