#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# game_list_search.tcl -- the search box of a game list finds a word in the names
# of the players, the event and the site.
#
#   xvfb-run -a ./scidCommunity tests/tcl/game_list_search.tcl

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

set base [sc_base create MEMORY game_list_search]
proc addGame {white black event site date} {
    sc_game new
    sc_game import "\[Event \"$event\"\]\n\[Site \"$site\"\]\n\[White \"$white\"\]\n\[Black \"$black\"\]\n\[Date \"$date\"\]\n\n1.e4 *"
    sc_game save 0 $::base
}
sc_base switch $base
addGame "Rossi, Luca" "Bianchi, Marco" "Rapid" "Padova" 2025.01.01
addGame "?" "?" "Torneo Chioggia: Morganti - LF" "Chioggia" 2026.01.01
addGame "Morganti, Lionello" "Verdi, Ugo" "Torneo di Padova" "Venezia" 2026.01.01
addGame "Verdi, Ugo" "Rossi, Luca" "Weekend" "Chioggia" 2025.01.01

# The numbers of the games left in the list by <text> and Return.
::windows::gamelist::Open $base
update
set w [lindex $::windows::gamelist::wins end]
proc found {text} {
    $::w.games.find.text delete 0 end
    $::w.games.find.text insert 0 $text
    glist.findgame_ $::w.games awe
    set res {}
    foreach {id line deleted} [sc_base gameslist $::base 0 100 $::gamelistFilter($::w) N+] { lappend res [lindex $line 0] }
    return $res
}
checkEq "a player or the event" [found Morganti] {2 3}
checkEq "the event or the site" [found Chioggia] {2 4}
checkEq "case does not matter" [found chioggia] {2 4}
checkEq "each word may be in another field" [found "Verdi Chioggia"] 4
checkEq "with a year" [found "Chioggia 2026"] 2
checkEq "! excludes all three" [found "!Chioggia"] {1 3}
checkEq "! after a word" [found "Morganti !Venezia"] 2
checkEq "exact, in quotes" [found {"Morganti, Lionello"}] 3
checkEq "+ adds" [found "Venezia + Rapid"] {1 3}
checkEq "only a player" [found "player Morganti"] 3
checkEq "not a player" [found "player !Morganti"] {1 2 4}
checkEq "only the event" [found "event Padova"] 3
checkEq "only White" [found "white Verdi"] 4
checkEq "no name" [found Nobody] {}
checkEq "no text: all" [found ""] {1 2 3 4}

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
