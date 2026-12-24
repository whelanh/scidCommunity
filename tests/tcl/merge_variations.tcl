# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# merge_variations.tcl -- sc_game merge with and without the variations.
#
#   xvfb-run -a ./scidCommunity tests/tcl/merge_variations.tcl
#
# Without its last argument sc_game merge adds the bare main line of the other
# game, as the opening report relies on. With it the variations, comments and
# symbols come too, whatever move they belong to, and survive a save.

set fails 0
set checks 0
proc check {label cond {detail ""}} {
    incr ::checks
    if {$cond} {
        puts "  ok   $label"
    } else {
        incr ::fails
        puts "  FAIL $label[expr {$detail eq "" ? "" : " -- $detail"}]"
    }
}
proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "\n     got  '$got'\n     want '$want'"
}

# The move text of the current game, on one line and without tags and result.
proc moveText {} {
    set pgn [sc_game pgn]
    regsub {^.*?\n\n} $pgn "" pgn
    regsub -all {\s+} $pgn " " pgn
    set pgn [string map {"( " ( " )" )} $pgn]
    regsub {\s*\*?\s*$} $pgn "" pgn
    return [string trim $pgn]
}

# Saves a game in base and returns its number.
proc addGame {base moves} {
    sc_base switch $base
    sc_game new
    sc_game import "\[White \"W\"\]\n\[Black \"B\"\]\n\[Event \"E\"\]\n\[Site \"S\"\]\n\[Date \"2020.01.01\"\]\n\[Round \"1\"\]\n\[Result \"1-0\"\]\n\n$moves 1-0\n"
    sc_game save 0 $base
    return [sc_base numGames $base]
}

# Merges source in target and returns the resulting move text.
proc merged {target source args} {
    set gnum [addGame $::other $source]
    sc_base switch $::mine
    sc_game new
    sc_game import "$target *"
    sc_game merge $::other $gnum {*}$args
    return [moveText]
}

set who "1-0 W - B / E (1), S 2020"
set mine [sc_base create MEMORY merge_mine]
set other [sc_base create MEMORY merge_other]

puts "-- without the variations"
set target "1.e4 e5 2.Nf3 Nc6 3.Bb5 a6"
set source "{Intro} 1.e4 e5 2.Nf3 Nc6 3.Bc4 \$1 {Italian} (3.d4 exd4 (3...d6 {Bad} 4.d5) 4.Nxd4) 3...Bc5 4.c3 Nf6"
set bare "1.e4 e5 2.Nf3 Nc6 3.Bb5 (3.Bc4 Bc5 4.c3 Nf6 {$who}) 3...a6"
checkEq "the main line only" [merged $target $source] $bare
checkEq "also with a move limit" [merged $target $source 500] $bare
checkEq "and with the argument off" [merged $target $source 500 0] $bare

puts "-- with the variations"
set full "1.e4 e5 2.Nf3 Nc6 3.Bb5 ({Intro} 3.Bc4 \$1 {Italian} (3.d4 exd4 (3...d6 {Bad} 4.d5) 4.Nxd4) 3...Bc5 4.c3 Nf6 {$who}) 3...a6"
checkEq "nested lines, comments and symbols" [merged $target $source 500 1] $full

sc_game save 0 $mine
sc_game new
sc_game load [sc_base numGames $mine]
checkEq "the same after saving and reloading" [moveText] $full

checkEq "comments before a variation, several variations, several symbols" \
    [merged "1.e4 e5" "1.d4 \$1 \$14 d5 ({Why not} 1...Nf6 2.c4 \$5 (2.Bg5) (2.Nf3 g6)) (1...f5) 2.c4" 500 1] \
    "1.e4 (1.d4 \$1 \$14 d5 ({Why not} 1...Nf6 2.c4 \$5 (2.Bg5) (2.Nf3 g6)) (1...f5) 2.c4 {$who}) 1...e5"

puts "-- the merged game's last comment"
checkEq "is kept before the players" \
    [merged "1.e4 e5" "1.e4 c5 2.Nf3 {\[%csl Gf3\]\[%cal Gf3d4\] \[%eval 0.3\] Open}" 500 1] \
    "1.e4 e5 (1...c5 2.Nf3 {\[%csl Gf3\]\[%cal Gf3d4\] \[%eval 0.3\] Open $who})"

puts "-- analysis of the moves both games share"
checkEq "starts the variation at the first annotated move" \
    [merged $target "1.e4 e5 (1...c5 2.Nf3) 2.Nf3 Nc6 {Usual} 3.Bc4" 500 1] \
    "1.e4 e5 (1...e5 (1...c5 2.Nf3) 2.Nf3 Nc6 {Usual} 3.Bc4 {$who}) 2.Nf3 Nc6 3.Bb5 a6"
checkEq "even when the games have the same moves" \
    [merged "1.e4 e5 2.Nf3" "1.e4 e5 2.Nf3 (2.f4)" 500 1] \
    "1.e4 e5 2.Nf3 (2.Nf3 {$who} (2.f4))"
checkEq "clocks and evaluations do not count" \
    [merged $target "1.e4 {\[%clk 0:03:00\]} e5 {\[%eval 0.2\] \[%clk 0:03:00\]} 2.Nf3 Nc6 3.Bc4 {\[%clk 0:02:50\]}" 500 1] \
    "1.e4 e5 2.Nf3 Nc6 3.Bb5 (3.Bc4 {\[%clk 0:02:50\] $who}) 3...a6"
checkEq "an order of moves the current game does not have" \
    [merged "1.Nf3 d5 2.d4 Nf6 3.c4" "1.d4 d5 2.Nf3 (2.c4) 2...Nf6 3.Bf4" 500 1] \
    "1.Nf3 (1.d4 d5 2.Nf3 (2.c4) 2...Nf6 3.Bf4 {$who}) 1...d5 2.d4 Nf6 3.c4"

puts "-- the current game ends where the games part"
checkEq "its last move is repeated" \
    [merged "1.e4 e5" "1.e4 e5 2.Nf3 (2.f4 exf4) 2...Nc6 {Fine}" 500 1] \
    "1.e4 e5 (1...e5 2.Nf3 (2.f4 exf4) 2...Nc6 {Fine $who})"

puts "-- the move limit"
set source "1.d4 d5 (1...Nf6 2.c4 g6 3.Nc3) 2.c4 (2.Nf3) 2...e6"
checkEq "cuts the main line, not the variations before the cut" \
    [merged "1.e4" $source 2 1] \
    "1.e4 (1.d4 d5 {1-0(2) W - B / E (1), S 2020} (1...Nf6 2.c4 g6 3.Nc3))"
checkEq "analysis after the cut does not move the start" \
    [merged "1.e4 e5 2.Nf3 Nc6 3.Bb5" "1.e4 e5 2.Nf3 Nc6 3.Bc4 (3.d4)" 4 1] \
    [merged "1.e4 e5 2.Nf3 Nc6 3.Bb5" "1.e4 e5 2.Nf3 Nc6 3.Bc4 (3.d4)" 4]

puts "-- null moves, castling, captures and promotions"
set moves "1.d4 -- (1...e5 2.dxe5 f6 3.exf6 Bd6 4.fxg7 Nf6 5.gxh8=Q+ (5.gxh8=N) 5...Ke7) 2.e4 e5 3.Nf3 Nf6 4.Bd3 Be7 5.O-O (5.dxe5) 5...O-O"
checkEq "are copied" [merged "1.e4" $moves 500 1] "1.e4 ($moves {$who})"
sc_game save 0 $mine
sc_game load [sc_base numGames $mine]
checkEq "and saved" [moveText] "1.e4 ($moves {$who})"

# With the knights swapped the position is the same but its pieces are listed
# in another order, and a stored move names its piece by the place in that list.
checkEq "a transposition with the knights swapped" \
    [merged "1.e4 Nf6 2.d4 Ng8 3.Nf3 Nf6 4.Nc3 d5" \
        "1.e4 Nf6 2.d4 Ng8 3.Nd2 Nf6 4.Ndf3 Ng8 5.Ne2 Nf6 6.Nc3 e5 (6...d5 7.Nxd5) 7.Nxe5 Nc6 8.Nxc6 bxc6" 500 1] \
    [set want "1.e4 Nf6 2.d4 Ng8 3.Nf3 Nf6 4.Nc3 d5 (4...e5 (4...d5 5.Nxd5) 5.Nxe5 Nc6 6.Nxc6 bxc6 {$who})"]
# Writing the text fills in the pieces again: save without asking for it.
sc_game new
sc_game import "1.e4 Nf6 2.d4 Ng8 3.Nf3 Nf6 4.Nc3 d5 *"
sc_game merge $other [sc_base numGames $other] 500 1
sc_game save 0 $mine
sc_game load [sc_base numGames $mine]
checkEq "is saved as it was merged" [moveText] $want

puts "-- a deep and a large game"
set line "d4"
for {set i 0} {$i < 200} {incr i} {
    set line [expr {$i % 2 ? "e4 ($line)" : "d4 ($line)"}]
}
set got [merged "1.c4" "1.$line" 500 1]
check "200 levels of variations" [expr {[regexp -all {\(} $got] == 202}] \
    "[regexp -all {\(} $got] parentheses"

set gnum [addGame $other "1.d4 {[string repeat "long comment " 9000]} d5 (1...Nf6 {tail})"]
sc_base switch $mine
sc_game new
sc_game import "1.e4 {[string repeat "my comment " 5000]} e5 *"
sc_game save 0 $mine
set mineNum [sc_base numGames $mine]
sc_game load $mineNum
set before [moveText]
sc_game undoPoint
sc_game merge $other $gnum 500 1
check "a result too large for the database is refused when saving" \
    [catch {sc_game save $mineNum}]
sc_game undo
checkEq "and undo gives the game back" [moveText] $before
sc_game load $mineNum
checkEq "which is still in the database" [moveText] $before

puts "-- undo, the clipbase, and refusals"
set got [merged $target "1.e4 c5 (1...e6)" 500 1]
sc_game new
sc_game import "$target *"
set before [moveText]
sc_game undoPoint
sc_game merge $other [sc_base numGames $other] 500 1
checkEq "the merge is there" [moveText] $got
sc_game undo
checkEq "undo removes all of it" [moveText] $before

set clip [sc_info clipbase]
set gnum [addGame $clip "1.e4 c5 (1...e6)"]
sc_base switch $mine
sc_game new
sc_game import "$target *"
sc_game merge $clip $gnum 500 1
checkEq "from the clipbase" [moveText] $got

sc_base switch $clip
sc_game load $gnum
set before [moveText]
check "a game is not merged into itself" [catch {sc_game merge $clip $gnum 500 1}]
check "nor one that does not exist" [catch {sc_game merge $clip 99 500 1}]
checkEq "and the current game stays as it was" [moveText] $before
check "too many arguments" [catch {sc_game merge $clip $gnum 500 1 1}]

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
