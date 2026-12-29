# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# xfcc_finished.tcl -- updateGames of ::iccf and ::lss and games that are over, without Tk.
#
#   tclsh tests/tcl/xfcc_finished.tcl
#
# GetMyGames also returns games that have ended. They must still be synced to
# the database (that is how the result gets there) but appear in neither tab.
# The server reply is canned; the database is stubbed.

set fails 0
set checks 0
proc checkEq {label got want} {
    incr ::checks
    if {$got eq $want} { puts "  ok   $label" } else {
        incr ::fails ; puts "  FAIL $label (got '$got', want '$want')"
    }
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
proc tr {k} { return $k }
array set ::tr {ICCFUpdating "" ICCFGamesUpdated "%s %s %s" LSSUpdating "" LSSGamesUpdated "%s %s %s"}
proc update {args} {}
proc sc_base {sub args} { return 1 }
proc sc_filter {sub args} { return [expr {$sub eq "count" ? 0 : 1}] }
proc sc_game {args} { return 0 }

# id, myTurn, result ("-" leaves the element out)
set games {
    1 true  Ongoing             2 false Ongoing
    3 true  Draw                4 false Draw
    5 true  WhiteWins           6 false BlackWins
    7 true  WhiteWinAdjudicated 8 true  BlackWinAdjudicated
    9 true  DrawAdjudicated    10 true  WhiteDefaulted
    11 true BlackDefaulted     12 true  BothDefaulted
    13 true Cancelled          14 false AdjudicationPending
    15 true -                  16 true  SomethingNew
}
set ::reply ""
foreach {id turn result} $games {
    append ::reply "<ns1:XfccGame><ns1:id>$id</ns1:id><ns1:myTurn>$turn</ns1:myTurn><ns1:moves>1. e4</ns1:moves>"
    if {$result ne "-"} { append ::reply "<ns1:result>$result</ns1:result>" }
    append ::reply "</ns1:XfccGame>\n"
}

foreach ns {iccf lss} {
    puts "-- $ns"
    source -encoding utf-8 [file join $root tcl tools $ns.tcl]
    proc ::${ns}::populateGameList {} {}
    proc ::${ns}::addNewGame {game id tag} { lappend ::synced $id ; return $id }
    proc ::${ns}::soapRequest {args} { return $::reply }
    set ::${ns}::username u
    set ::${ns}::password p
    set ::synced {}

    ::${ns}::updateGames
    checkEq "Your Turn: running games only" [set ::${ns}::yourTurnGames] {1 15 16}
    checkEq "Waiting: running games only" [set ::${ns}::waitingGames] {2 14}
    checkEq "every game is still synced" [lsort -integer $::synced] {1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16}
}

puts "\n$::checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
