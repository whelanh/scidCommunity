#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# close_base_save_app.tcl -- Save while closing a database that is not current.
#
#   xvfb-run -a ./scidCommunity tests/tcl/close_base_save_app.tcl
#
# Closing another database from the switcher asks about its altered game. Save
# must write that game into the database it came from, not into the one on the
# board, and the dialog must name it.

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
update idletasks

# A database on disk, in a directory of its own.
close [file tempfile dir]
file delete $dir
file mkdir $dir

proc makeBase {name} {
    set base [sc_base create SCID5 [file join $::dir $name]]
    sc_base switch $base
    sc_game new
    sc_game tags set -white $name
    sc_game save 0
    return $base
}
set other [makeBase close_other]
set shown [makeBase close_shown]

# Alter the game of $other, then leave it for $shown.
::file::SwitchToBase $other
::game::Load 1
sc_move addSan e4
::file::SwitchToBase $shown

set ::title ""
proc answer {} {
    if {[grab current] ne ".confirmDiscard"} { after 50 answer; return }
    set ::title [.confirmDiscard.msg.txt.l1 cget -text]
    .confirmDiscard.saveBtn invoke
}
after 50 answer
::file::Close $other

# White and first move of game 1 of the current database.
proc game1 {} {
    sc_game load 1
    return [sc_game info white]/[sc_game info nextMove]
}
checkEq "the dialog names the database being closed" \
    [string match "*close_other: *" $::title] 1
checkEq "the database on the board keeps its own game" [game1] close_shown/
sc_base switch [sc_base open SCID5 [file join $dir close_other]]
checkEq "the game is saved into the closed one" [game1] close_other/e4

# "Load game" of the PGN viewer switches sc_base alone: the lists to refresh
# are those of the database saved to.
set other [sc_base current]
::file::SwitchToBase $shown
sc_base switch $other
sc_move end
sc_move addSan e5
rename ::notify::DatabaseModified ::notify::modified
proc ::notify::DatabaseModified {base} {
    set ::notified $base
    ::notify::modified $base
}
after 50 answer
::game::Load 1
checkEq "Save before loading refreshes the database saved to" $::notified $other
file delete -force $dir

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
