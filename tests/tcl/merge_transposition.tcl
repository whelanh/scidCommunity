# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# merge_transposition.tcl -- a merged game keeps its moves when it is saved.
#
#   xvfb-run -a ./scidCommunity tests/tcl/merge_transposition.tcl
#
# A stored move names its piece by the place in the list of pieces. When two
# games reach one position with, say, the knights swapped, the lists differ:
# moves merged with the other game's numbers were saved as another piece's.

set fails 0
set checks 0
proc checkEq {label got want} {
    incr ::checks
    if {$got eq $want} {
        puts "  ok   $label"
    } else {
        incr ::fails
        puts "  FAIL $label\n     got  '$got'\n     want '$want'"
    }
}

# The move text of the current game, on one line and without tags and result.
proc moveText {} {
    set pgn [sc_game pgn]
    regsub {^.*?\n\n} $pgn "" pgn
    regsub -all {\s+} $pgn " " pgn
    regsub {\s*\*\s*$} $pgn "" pgn
    return [string trim [string map {"( " ( " )" )} $pgn]]
}

set mine [sc_base create MEMORY merge_mine]
set other [sc_base create MEMORY merge_other]

# Merges each source in target, saves at once and returns the reloaded text.
# Writing the text before saving would hide the fault: it corrects the numbers.
proc mergedAndSaved {target sources} {
    set gnums {}
    sc_base switch $::other
    foreach source $sources {
        sc_game new
        sc_game import "$source *"
        sc_game save 0 $::other
        lappend gnums [sc_base numGames $::other]
    }
    sc_base switch $::mine
    sc_game new
    sc_game import "$target *"
    foreach gnum $gnums { sc_game merge $::other $gnum }
    sc_game save 0 $::mine
    sc_game new
    if {[catch {sc_game load [sc_base numGames $::mine]} err]} { return "load: $err" }
    return [moveText]
}

set who "{* - / (), 0}"
set knights "1.e4 Nf6 2.d4 Ng8 3.Nf3 Nf6 4.Nc3 d5"
set knightsSwapped "1.e4 Nf6 2.d4 Ng8 3.Nd2 Nf6 4.Ndf3 Ng8 5.Ne2 Nf6 6.Nc3"

checkEq "the same order of moves" \
    [mergedAndSaved $knights [list "1.e4 Nf6 2.d4 Ng8 3.Nf3 Nf6 4.Nc3 e5 5.Nxe5"]] \
    "$knights (4...e5 5.Nxe5 $who)"
checkEq "the knights swapped" \
    [mergedAndSaved $knights [list "$knightsSwapped e5 7.Nxe5 Nc6 8.Nxc6 bxc6"]] \
    "$knights (4...e5 5.Nxe5 Nc6 6.Nxc6 bxc6 $who)"
checkEq "one of them captured" \
    [mergedAndSaved $knights [list "$knightsSwapped Nxe4 7.Nxe4 d5 8.Neg5 h6 9.Nxf7 Kxf7 10.Ne5+"]] \
    "$knights (4...Nxe4 5.Nxe4 d5 6.Neg5 h6 7.Nxf7 Kxf7 8.Ne5+ $who)"
checkEq "several games merged one after the other" \
    [mergedAndSaved $knights [list "$knightsSwapped e5 7.Nxe5" "$knightsSwapped e6 7.Ng5" "$knightsSwapped c5 7.Nb5"]] \
    "$knights (4...e5 5.Nxe5 $who) (4...e6 5.Ng5 $who) (4...c5 5.Nb5 $who)"
checkEq "the current game ends there" \
    [mergedAndSaved "1.e4 Nf6 2.d4 Ng8 3.Nf3 Nf6 4.Nc3" [list "$knightsSwapped e5 7.Nxe5"]] \
    "1.e4 Nf6 2.d4 Ng8 3.Nf3 Nf6 4.Nc3 (4.Nc3 e5 5.Nxe5 $who)"

set rooks "1.a4 Nf6 2.h4 Ng8 3.Ra2 Nf6 4.Ra3 Ng8 5.Rhh3 d5"
checkEq "the rooks swapped" \
    [mergedAndSaved $rooks [list "1.a4 Nf6 2.h4 Ng8 3.Ra3 Nf6 4.Re3 Ng8 5.Re4 Nf6 6.Rh3 Ng8 7.Ra3 Nf6 8.Ree3 Ng8 9.Rh3 e5 10.Rhg3 Ke7 11.Rgd3 e4 12.Rab3"]] \
    "$rooks (5...e5 6.Rhg3 Ke7 7.Rgd3 e4 8.Rab3 $who)"

set queens "1.h4 g5 2.hxg5 h6 3.gxh6 Nf6 4.h7 Ng8 5.hxg8=Q Nc6 6.c4 Nb8 7.Qg4 Nc6 8.Qg3 Nb8 9.Qdb3 d5"
checkEq "a promoted queen in the other's place" \
    [mergedAndSaved $queens [list "1.h4 g5 2.hxg5 h6 3.gxh6 Nf6 4.h7 Ng8 5.hxg8=Q Nc6 6.c4 Nb8 7.Qg3 Nc6 8.Qgb3 Nb8 9.Qdc2 Nc6 10.Qg6 Nb8 11.Qgg3 e5 12.Qxe5+ Be7 13.Qxb7"]] \
    "$queens (9...e5 10.Qxe5+ Be7 11.Qxb7 $who)"

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
