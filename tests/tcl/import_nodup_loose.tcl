# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# import_nodup_loose.tcl -- duplicate matching of TWIC-style copies.
#
#   xvfb-run -a ./scidCommunity tests/tcl/import_nodup_loose.tcl
#
# sc_base import_nodup matches a TWIC copy of a game ("Carlsen,M", another
# day, a truncated move list) with the copy already in the database. These
# checks run on a SCID5 file base: unlike a memory base, it cannot read back a
# game written earlier in the same import until its files are flushed.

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

set stem [file join /tmp "scid_import_loose_[pid]"]
set short {1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7}
set long "$short 6. Re1 b5 7. Bb3 d6 8. c3 O-O"

# Write the games {white black date round result moves} to a PGN file.
proc writePgn {path games} {
    set fd [open $path w]
    fconfigure $fd -encoding utf-8
    foreach g $games {
        lassign $g white black date round result moves
        puts $fd "\[Event \"Open\"\]\n\[Site \"?\"\]\n\[Date \"$date\"\]"
        puts $fd "\[Round \"$round\"\]\n\[White \"$white\"\]\n\[Black \"$black\"\]"
        puts $fd "\[Result \"$result\"\]\n\n$moves $result\n"
    }
    close $fd
}

# Import <games> into a new base; returns {imported skipped updated numGames}.
# With <separate>, each game is imported on its own, so later games are
# compared with games read back from the file.
proc importInto {name games {keep 0} {separate 0}} {
    set h [sc_base create SCID5 "${::stem}_$name"]
    set batches [expr {$separate ? [lmap g $games {list $g}] : [list $games]}]
    lassign {0 0 0} ni ns nu
    set i 0
    foreach batch $batches {
        set pgn "${::stem}_$name[incr i].pgn"
        writePgn $pgn $batch
        lassign [sc_base import_nodup $h $pgn] bi bs bu
        incr ni $bi; incr ns $bs; incr nu $bu
    }
    set res [list $ni $ns $nu [sc_base numGames $h]]
    if {$keep} { return [list $h $res] }
    sc_base close $h
    return $res
}

# A truncated copy followed by the full TWIC copy in the same file.
set res [importInto batch [list \
    [list "Carlsen, Magnus" "Caruana, Fabiano" 2026.07.01 1 * $short] \
    [list "Carlsen,M" "Caruana,F" 2026.07.03 1.1 1-0 $long]] 1]
lassign $res h counts
lassign $counts ni ns nu n
check "a longer copy in the same file upgrades the shorter one" \
    [expr {$ni == 1 && $ns == 0 && $nu == 1 && $n == 1}] "imported=$ni skipped=$ns updated=$nu games=$n"
sc_base switch $h
sc_game load 1
check "the upgraded game has the full move list" \
    [expr {[string first "8.c3" [sc_game pgn -tags 0]] >= 0}] [sc_game pgn -tags 0]
check "the upgrade keeps the fuller player names" \
    [expr {[sc_game tags get White] eq "Carlsen, Magnus" && [sc_game tags get Black] eq "Caruana, Fabiano"}] \
    "[sc_game tags get White] - [sc_game tags get Black]"
sc_base close $h

# The same upgrade when the TWIC copy, without a day, comes in a later import.
lassign [importInto later [list \
    [list "Carlsen, Magnus" "Caruana, Fabiano" 2026.07.01 1 * $short] \
    [list "Carlsen,M" "Caruana,F" 2026.07.?? 1.1 1-0 $long]] 1 1] h counts
lassign $counts ni ns nu n
sc_base switch $h
sc_game load 1
check "a later import upgrades the game but keeps names and date" \
    [expr {$nu == 1 && $n == 1 && [sc_game tags get White] eq "Carlsen, Magnus"
           && [sc_game tags get Date] eq "2026.07.01"}] \
    "updated=$nu games=$n [sc_game tags get White] [sc_game tags get Date]"
sc_base close $h

lassign [importInto batchshort [list \
    [list "Carlsen, Magnus" "Caruana, Fabiano" 2026.07.01 1 1-0 $long] \
    [list "Carlsen,M" "Caruana,F" 2026.07.03 1.1 * $short]]] ni ns nu n
check "a shorter copy later in the same file is skipped" \
    [expr {$ni == 1 && $ns == 1 && $n == 1}] "imported=$ni skipped=$ns updated=$nu games=$n"

# Two games of one match in the same month: game 1 ends after the moves that
# open game 3. They are different games, in either order, whether they come
# in one file or game 3 is imported into a base that has game 1.
foreach {label order separate} {
    "game 1 then game 3" {1 3} 0
    "game 3 then game 1" {3 1} 0
    "game 3 into a base with game 1" {1 3} 1
    "game 1 into a base with game 3" {3 1} 1
} {
    set games {}
    foreach r $order {
        if {$r == 1} {
            lappend games [list "Carlsen, Magnus" "Caruana, Fabiano" 2026.07.01 1 1/2-1/2 $short]
        } else {
            lappend games [list "Carlsen, Magnus" "Caruana, Fabiano" 2026.07.05 3 1-0 $long]
        }
    }
    lassign [importInto match[join $order ""]$separate $games 0 $separate] ni ns nu n
    check "match games are both kept ($label)" \
        [expr {$ni == 2 && $ns == 0 && $nu == 0 && $n == 2}] "imported=$ni skipped=$ns updated=$nu games=$n"
}

# Repertoire lines with unknown players and dates extend one another.
lassign [importInto rep [list \
    [list ? ? ????.??.?? ? * $long] \
    [list ? ? ????.??.?? ? * $short]] 0 1] ni ns nu n
check "repertoire lines with unknown players are all kept" \
    [expr {$ni == 2 && $ns == 0 && $n == 2}] "imported=$ni skipped=$ns updated=$nu games=$n"

foreach f [glob -nocomplain "${stem}*"] {
    catch {file delete -force $f}
}

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
