#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# comp_save_app.tcl -- saving a tournament game leaves the current database
# alone: the user may have switched to another one while the engines played.
#
#   xvfb-run -a ./scidCommunity tests/tcl/comp_save_app.tcl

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

set tourney [sc_base create MEMORY comp_tourney]
set other [sc_base create MEMORY comp_other]
::file::SwitchToBase $other 0

array set ::comp::_Data [list database $tourney tournament Test site Test \
    timecontrol pergame base 1 incr 0 savebrokengame 0 replaybrokengame 0 \
    name,1)(nameW A name,1)(nameB B round,1 1 fen,1 startpos \
    moves,1 {e2e4 e7e5} comments,1 {{} {}} result,1 = mate,1 0]
::comp::compSaveGame 1

checkEq "the game went to the tournament database" [sc_base numGames $tourney] 1
checkEq "nothing was added to the other database" [sc_base numGames $other] 0
checkEq "the current database is still the user's" [sc_base current] $other

set ::comp::_Data(database) 999
catch {::comp::compSaveGame 1}
checkEq "a failed switch does not leave the save lock held" $::comp::cSGLock 0

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
