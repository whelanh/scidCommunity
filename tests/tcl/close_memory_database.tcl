# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# close_memory_database.tcl -- an in-memory database can be closed, the
# clipbase cannot.
#
#   xvfb-run -a ./scidCommunity tests/tcl/close_memory_database.tcl
#
# Both answer "<clipbase>" as their file name. sc_base close went by that name,
# so every in-memory database, such as the one of a Woodpecker session, stayed
# open until the program ended.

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
proc addGame {base moves} {
    sc_base switch $base
    sc_game new
    sc_game import "$moves *"
    sc_game save 0 $base
}

set clip [sc_info clipbase]
addGame $clip "1.e4 e5"
set before [sc_base list]

set kept [sc_base create MEMORY kept]
addGame $kept "1.d4 d5"
set closed [sc_base create MEMORY closed]
addGame $closed "1.c4 c5"
checkEq "an in-memory database is closed, even the current one" [catch {sc_base close $closed}] 0
checkEq "and leaves the list" [expr {$closed in [sc_base list]}] 0
checkEq "another one stays open" [sc_base numGames $kept] 1
sc_base switch $clip
checkEq "its place is free again" [sc_base create MEMORY again] $closed
checkEq "and empty" [sc_base numGames $closed] 0
sc_base close $closed
sc_base close $kept
checkEq "the databases are those of the start" [sc_base list] $before

checkEq "the clipbase is not closed" [catch {sc_base close $clip}] 1
checkEq "and keeps its game" [sc_base numGames $clip] 1

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
