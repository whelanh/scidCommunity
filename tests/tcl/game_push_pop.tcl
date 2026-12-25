# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# game_push_pop.tcl -- sc_game push/pop brings the game's number back with it.
#
#   xvfb-run -a ./scidCommunity tests/tcl/game_push_pop.tcl
#
# A pass that writes a game the reader is not looking at borrows it with
# `sc_game push copy` -> `load` -> write -> `save` -> `pop`. The reader's game
# comes back on the board, and the number that names it has to come back too:
# anything asking `sc_game number` afterwards must hear about the game on the
# board, not the one the push borrowed over. The ICCF and LSS windows ask it to
# decide whose moves are on the board, so the Evaluate pass's last game - whose
# own row then read the reader's game's moves - was the one that did not show
# its new move until it was double-clicked and loaded.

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

# The board's main line, as the windows read it.
proc boardMoves {} {
    sc_move end
    return [sc_game moves nomoves]
}

set b [sc_base create MEMORY push_pop]
sc_base switch $b

# Game 1 is the reader's, four moves long. Games 2..4 are a pass's Your Turn
# games, sitting two moves in.
sc_game new
sc_game import "e4 e5 Nf3 Nc6"
sc_game save 0 $b
foreach i {2 3 4} {
    sc_game new
    sc_game import "d4 d5"
    sc_game save 0 $b
}
sc_base switch $b
sc_game load 1
sc_move end
set before [sc_game number]

puts "-- the pass writes the last game"
sc_game push copy
sc_game load 4
sc_move end
sc_move addSan c4
sc_game save 4
sc_game pop

check "the reader's game is still on the board" \
    [expr {[boardMoves] eq "e4 e5 Nf3 Nc6"}] "moves=[boardMoves]"
check "sc_game number still names the reader's game" \
    [expr {[sc_game number] == $before}] "before=$before after=[sc_game number]"

puts "-- the written game kept its move"
sc_game load 4
check "the loaded game is the current one" [expr {[sc_game number] == 4}] \
    "number=[sc_game number]"
check "and it has the move the pass wrote" \
    [expr {[boardMoves] eq "d4 d5 c4"}] "moves=[boardMoves]"

puts "-- a game that is not saved yet comes back as itself"
sc_game new
sc_game import "c4 e5"
set unsavedBefore [sc_game number]
sc_game push
sc_game new
sc_game import "g3 g6"
sc_game save 0 $b
sc_game pop
check "the unsaved game is still the game on the board" \
    [expr {[sc_game number] == $unsavedBefore}] \
    "before=$unsavedBefore after=[sc_game number]"
check "and its moves are still there" \
    [expr {[boardMoves] eq "c4 e5"}] "moves=[boardMoves]"

puts "-- an empty game has no number"
sc_game load 1
sc_game push
check "sc_game number is 0" [expr {[sc_game number] == 0}] [sc_game number]
sc_game pop
check "and the reader's is back" [expr {[sc_game number] == 1}] [sc_game number]

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
