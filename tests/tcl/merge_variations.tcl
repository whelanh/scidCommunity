# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# merge_variations.tcl -- sc_game merge with and without the variations.
#
#   xvfb-run -a ./scidCommunity tests/tcl/merge_variations.tcl
#
# Without its last argument sc_game merge adds the bare main line of the other
# game, as the opening report relies on. With it the variations, comments and
# symbols come too, whatever move they belong to, and survive a save. Only what
# the current game does not have is added, in either case.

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

# Checks the result of a merge with the variations, and that a second one
# changes nothing.
proc checkMerge {label target source want} {
    checkEq $label [merged $target $source 500 1] $want
    sc_game merge $::other [sc_base numGames $::other] 500 1
    checkEq "  and again: no change" [moveText] $want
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
set full "{Intro} 1.e4 e5 2.Nf3 Nc6 3.Bb5 (3.Bc4 \$1 {Italian} 3...Bc5 4.c3 Nf6 {$who}) (3.d4 exd4 (3...d6 {Bad} 4.d5) 4.Nxd4) 3...a6"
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
checkMerge "goes to those moves" $target "1.e4 e5 (1...c5 2.Nf3) 2.Nf3 Nc6 {Usual} 3.Bc4" \
    "1.e4 e5 (1...c5 2.Nf3) 2.Nf3 Nc6 {Usual} 3.Bb5 (3.Bc4 {$who}) 3...a6"
checkMerge "even when the games have the same moves" "1.e4 e5 2.Nf3" "1.e4 e5 2.Nf3 (2.f4)" \
    "1.e4 e5 2.Nf3 (2.f4)"
checkMerge "evaluations too, but clocks only with the new moves" \
    $target "1.e4 {\[%clk 0:03:00\]} e5 {\[%eval 0.2\] \[%clk 0:03:00\]} 2.Nf3 Nc6 3.Bc4 {\[%clk 0:02:50\]}" \
    "1.e4 e5 {\[%eval 0.2\]} 2.Nf3 Nc6 3.Bb5 (3.Bc4 {\[%clk 0:02:50\] $who}) 3...a6"
checkEq "an order of moves the current game does not have" \
    [merged "1.Nf3 d5 2.d4 Nf6 3.c4" "1.d4 d5 2.Nf3 (2.c4) 2...Nf6 3.Bf4" 500 1] \
    "1.Nf3 (1.d4 d5 2.Nf3 (2.c4) 2...Nf6 3.Bf4 {$who}) 1...d5 2.d4 Nf6 3.c4"

puts "-- lines the current game has in a variation"
set najdorf "1.e4 e5 (1...c5 2.Nf3 d6 3.d4 cxd4 4.Nxd4 Nf6 5.Nc3 a6 6.Be2"
set line "1.e4 c5 2.Nf3 d6 3.d4 cxd4 4.Nxd4 Nf6 5.Nc3 a6"
checkMerge "are followed to the move that is new" "$najdorf) 2.Nf3" "$line 6.Bg5 {idea} (6.Be3 e5)" \
    "$najdorf (6.Bg5 {idea $who}) (6.Be3 e5)) 2.Nf3"
checkEq "also by the main line alone" [merged "$najdorf) 2.Nf3" "$line 6.Bg5 (6.Be3 e5) 6...e6"] \
    "$najdorf (6.Bg5 e6 {$who})) 2.Nf3"
sc_game merge $other [sc_base numGames $other]
checkEq "whose players are not repeated" [moveText] "$najdorf (6.Bg5 e6 {$who})) 2.Nf3"
checkEq "and are named when there is nothing else to add" \
    [merged "1.e4 e5 2.Nf3 Nc6" "1.e4 e5 2.Nf3"] "1.e4 e5 2.Nf3 {$who} 2...Nc6"
checkMerge "are extended where they end" "$najdorf) 2.Nf3" "$line 6.Be2 e5 7.Nb3" \
    "$najdorf e5 7.Nb3 {$who}) 2.Nf3"
checkMerge "variations of the merged game are followed too" \
    "1.e4 e5 (1...c5 2.Nf3 (2.c3 d5) 2...d6) 2.Nf3" "1.e4 e5 (1...c5 2.c3 Nf6 (2...d5 3.exd5)) 2.Nf3" \
    "1.e4 e5 (1...c5 2.Nf3 (2.c3 d5 (2...Nf6) 3.exd5) 2...d6) 2.Nf3"
checkMerge "of two variations with the same moves the longer is followed" \
    "1.e4 e5 (1...c5 2.Nf3) (1...c5 2.Nf3 d6 3.d4)" "1.e4 c5 2.Nf3 d6 3.Bb5+" \
    "1.e4 e5 (1...c5 2.Nf3) (1...c5 2.Nf3 d6 3.d4 (3.Bb5+ {$who}))"

checkMerge "and what is in the other is not added to it" \
    "1.e4 e5 (1...c5) (1...c5 2.Nf3 (2.c3 {Mine}))" "1.e4 c5 2.d4 (2.c3)" \
    "1.e4 e5 (1...c5 2.d4 {$who}) (1...c5 2.Nf3 (2.c3 {Mine}))"
checkMerge "alternatives to a variation's first move are found too" \
    "1.b3 (1.e4 (1.c4))" "1.g3 (1.c4 e5)" "1.b3 (1.e4 (1.c4 e5)) (1.g3 {$who})"
checkMerge "wherever the merged game has them" \
    "1.b3 (1.c4 (1.Nf3))" "1.c4 (1.b3 (1.Nf3))" "1.b3 (1.c4 (1.Nf3))"
checkMerge "with the comment before them" \
    "1.b3 (1.e4 ({Calm} 1.c4))" "1.b3 ({Flank} 1.c4 \$5)" "1.b3 (1.e4 ({Calm Flank} 1.c4 \$5))"

puts "-- a merged game that repeats its own moves in a variation"
set source "1.e4 e5 2.Nf3 (2.Nf3 d6 3.d4) 2...Nc6 3.Bb5"
checkMerge "its main line stays the main line" "1.e4" $source \
    "1.e4 e5 2.Nf3 Nc6 (2...d6 3.d4) 3.Bb5 {$who}"
checkMerge "also where it continues a variation" "1.d4 (1.e4 e5) 1...d5" $source \
    "1.d4 (1.e4 e5 2.Nf3 Nc6 (2...d6 3.d4) 3.Bb5 {$who}) 1...d5"
checkMerge "and so does each of its variations" "1.d4" "1.d4 (1.e4 e5 (1...e5 2.Nc3) 2.Nf3) 1...d5" \
    "1.d4 (1.e4 e5 2.Nf3 (2.Nc3)) 1...d5 {$who}"
checkMerge "a comment alone, when the current game repeats a move" \
    "1.Nf3 (1.Nf3)" "1.Nf3 Nf6 ({Why})" "1.Nf3 (1.Nf3) 1...Nf6 {$who} ({Why})"

puts "-- transpositions"
checkMerge "to such an alternative" \
    "1.b3 g6 2.c4 Nf6 3.Bb2 Na6 (3...Nc6 (3...a5))" "1.c4 g6 2.b3 Nf6 3.Bb2 a5 (3...Na6)" \
    "1.b3 g6 2.c4 Nf6 3.Bb2 Na6 (3...Nc6 (3...a5))"
checkMerge "into a variation" "1.e4 e5 (1...c5) (1...e6 2.d4 d5 3.Nc3 Nf6) 2.Nf3" "1.d4 e6 2.e4 d5 3.Nd2 \$1" \
    "1.e4 e5 (1...c5) (1...e6 2.d4 d5 3.Nc3 (3.Nd2 \$1 {$who}) 3...Nf6) 2.Nf3"
checkMerge "over clocks and evaluations" "1.e4 e6 2.d4 d5 3.Nc3" \
    "1.d4 {\[%egt 0:00:03\]} e6 {\[%eval 0.2\] \[%clk 0:03:00\]} 2.e4 {\[%emt 0:00:03\]} d5 3.Nd2 {\[%clk 0:02:00\]}" \
    "1.e4 e6 2.d4 d5 3.Nc3 (3.Nd2 {\[%clk 0:02:00\] $who})"
checkMerge "not over a comment" "1.e4 e6 2.d4 d5 3.Nc3" "1.d4 {Mine} e6 2.e4 d5 3.Nd2" \
    "1.e4 (1.d4 {Mine} 1...e6 2.e4 d5 3.Nd2 {$who}) 1...e6 2.d4 d5 3.Nc3"
checkMerge "not to a position without the right to castle" \
    "1.Nf3 Nf6 2.Rg1 Rg8 3.Rh1 Rh8 4.e3 e6" "1.e3 e6 2.Nf3 Nf6 3.Be2" \
    "1.Nf3 (1.e3 e6 2.Nf3 Nf6 3.Be2 {$who}) 1...Nf6 2.Rg1 Rg8 3.Rh1 Rh8 4.e3 e6"
checkMerge "nor without the en passant capture" \
    "1.e3 d6 2.e4 a6 3.e5 d5 4.d4" "1.e4 a6 2.e5 d5 3.exd6" \
    "1.e3 (1.e4 a6 2.e5 d5 3.exd6 {$who}) 1...d6 2.e4 a6 3.e5 d5 4.d4"
checkMerge "a repetition is not one" "1.e4 e5 2.Nf3 Nc6" "1.e4 e5 2.Nc3 Nc6 3.Nb1 Nb8 4.f4" \
    "1.e4 e5 2.Nf3 (2.Nc3 Nc6 3.Nb1 Nb8 4.f4 {$who}) 2...Nc6"

puts "-- comments both games have"
checkMerge "the longer is kept" "1.e4 {Good move} e5 {Solid} 2.Nf3" "1.e4 {Good} e5 {Solid, and old} 2.Nf3" \
    "1.e4 {Good move} 1...e5 {Solid, and old} 2.Nf3"
checkMerge "different ones are joined" "1.e4 {Mine}" "1.e4 {Other}" "1.e4 {Mine Other}"
checkMerge "squares and arrows are joined, the clock is mine" \
    "1.e4 {\[%csl Gf3\]\[%clk 0:01:00\] Text}" "1.e4 {\[%csl Rd4,Gf3\]\[%cal Gd2d4\]\[%clk 0:02:00\]\[%eval 0.3\] Text}" \
    "1.e4 {\[%cal Gd2d4\]\[%eval 0.3\] \[%csl Gf3,Rd4\]\[%clk 0:01:00\] Text}"
checkMerge "a longer text keeps my clock" \
    "1.e4 {\[%clk 0:01:00\] Text}" "1.e4 {\[%clk 0:02:00\] Text and more}" "1.e4 {\[%clk 0:01:00\] Text and more}"
checkMerge "a text comes without the clocks around it" "1.e4 e5 {Mine} 2.Nf3" \
    "1.e4 {\[%clk 0:02:00\] Good \[%emt 0:00:03\] move \[%egt 0:01:00\]} e5 {\[%clk 0:02:00\]\[%eval 0.3\]} 2.Nf3" \
    "1.e4 {Good move} 1...e5 {\[%eval 0.3\] Mine} 2.Nf3"
checkMerge "new variations keep their clocks" "1.e4 e5" \
    "1.e4 {\[%clk 0:03:00\]} e5 (1...c5 {\[%clk 0:02:00\] Sharp} 2.Nf3 {\[%emt 0:00:03\]})" \
    "1.e4 e5 (1...c5 {\[%clk 0:02:00\] Sharp} 2.Nf3 {\[%emt 0:00:03\]})"
checkMerge "before a variation" "1.e4 e5 ({Why} 1...c5 2.Nf3)" "1.e4 e5 ({Sharp} 1...c5 2.c3)" \
    "1.e4 e5 ({Why Sharp} 1...c5 2.Nf3 (2.c3))"
checkMerge "before a variation that is my main line" "1.e4 c5" "1.e4 e5 ({Sharp} 1...c5 2.c3) 2.Nf3" \
    "1.e4 c5 {Sharp} (1...e5 2.Nf3 {$who}) 2.c3"

puts "-- symbols both games have"
checkMerge "a second judgement of the move goes to the comment" "1.e4 \$1 e5" "1.e4 \$2 e5" "1.e4 \$1 {(?)} 1...e5"
checkMerge "and one of the position" "1.e4 \$10 {Mine} e5" "1.e4 \$16 e5" "1.e4 \$10 {Mine (+/-)} 1...e5"
checkMerge "one of each stay symbols" "1.e4 \$1 e5" "1.e4 \$16 \$146 e5" "1.e4 \$1 \$16 \$146 e5"
checkMerge "after the clock and the text" \
    "1.e4 \$1 {\[%clk 0:01:00\]} e5" "1.e4 \$2 {Why?} e5" "1.e4 \$1 {\[%clk 0:01:00\] Why? (?)} 1...e5"
checkMerge "a symbol that cannot be typed is a number" "1.e4 \$10 e5" "1.e4 \$12 e5" "1.e4 \$10 {(\$12)} 1...e5"
checkMerge "a move with all the symbols it can have" \
    "1.e4 \$1 \$10 \$22 \$36 \$40 \$44 \$48 e5" "1.e4 \$146 \$132 \$1 e5" \
    "1.e4 \$1 \$10 \$22 \$36 \$40 \$44 \$48 {(N) (\$132)} 1...e5"

# Two copies of a game merged into each other: the texts must stop growing.
set copies {}
foreach {base moves} [list $mine "1.e4 \$1 {Mine} e5 2.Nf3 (2.f4)" $other "1.e4 \$2 {Other} e5 2.Nf3 (2.d4 \$10)"] {
    lappend copies $base [addGame $base $moves]
}
set sizes {}
for {set i 0} {$i < 8} {incr i} {
    lassign [expr {$i % 2 ? [lreverse $copies] : $copies}] a b c d
    lassign [expr {$i % 2 ? [list $b $a $d $c] : [list $a $b $c $d]}] toBase toGame fromBase fromGame
    sc_base switch $toBase
    sc_game load $toGame
    sc_game merge $fromBase $fromGame 500 1
    sc_game save $toGame $toBase
    lappend sizes [string length [moveText]]
}
checkEq "two copies merged into each other stop growing" \
    [lrange $sizes 2 3] [lrange $sizes 6 7]
checkEq "with nothing repeated" \
    [list [regexp -all {Mine} [moveText]] [regexp -all {Other} [moveText]]] {1 1}

puts "-- the current game ends where the games part"
checkMerge "an unfinished game goes on" "1.e4 e5" "1.e4 e5 2.Nf3 (2.f4 exf4) 2...Nc6 {Fine}" \
    "1.e4 e5 2.Nf3 (2.f4 exf4) 2...Nc6 {Fine $who}"

# Like merged, but the current game is finished.
proc mergedInFinished {target source} {
    set gnum [addGame $::other $source]
    sc_base switch $::mine
    sc_game new
    sc_game import "\[Result \"0-1\"\]\n\n$target 0-1"
    sc_game merge $::other $gnum 500 1
    return [moveText]
}
set want "1.e4 e5 (1...e5 2.Nf3 (2.f4 exf4) 2...Nc6 {Fine $who}) 0-1"
checkEq "the last move of a finished one is repeated" \
    [mergedInFinished "1.e4 e5" "1.e4 e5 {Open} 2.Nf3 (2.f4 exf4) 2...Nc6 {Fine}"] \
    [string map {"e5 (" "e5 {Open} ("} $want]
sc_game merge $other [sc_base numGames $other] 500 1
checkEq "  and again: no change" [moveText] [string map {"e5 (" "e5 {Open} ("} $want]
checkEq "once: that variation is used again" \
    [mergedInFinished "1.e4 e5 (1...e5 2.Nf3)" "1.e4 e5 2.Nc3"] "1.e4 e5 (1...e5 2.Nf3 (2.Nc3 {$who})) 0-1"

checkEq "also as an alternative inside another variation" \
    [mergedInFinished "1.e4 e5 (1...c5 (1...e5 2.Nf3))" "1.e4 e5 2.Nc3"] \
    "1.e4 e5 (1...c5 (1...e5 2.Nf3 (2.Nc3 {$who}))) 0-1"

puts "-- the game and its position are left alone when there is nothing to add"
sc_base switch $mine
sc_game load [addGame $mine "1.e4 e5 2.Nf3 (2.f4) 2...Nc6"]
set gnum [addGame $other "1.e4 e5 2.f4"]
sc_base switch $mine
sc_move ply 2
set location [sc_pos location]
sc_game merge $other $gnum 500 1
checkEq "not altered" [sc_game altered] 0
checkEq "the same position" [sc_pos location] $location
sc_game merge $other $gnum
checkEq "altered by the players' names" [sc_game altered] 1

puts "-- the move limit"
set source "1.d4 d5 (1...Nf6 2.c4 g6 3.Nc3) 2.c4 (2.Nf3) 2...e6"
checkEq "cuts the main line, not the variations before the cut" \
    [merged "1.e4" $source 2 1] \
    "1.e4 (1.d4 d5 {1-0(2) W - B / E (1), S 2020} (1...Nf6 2.c4 g6 3.Nc3))"
checkEq "leaves out the analysis after it" \
    [merged "1.e4 e5 2.Nf3 Nc6 3.Bb5" "1.e4 e5 2.Nf3 Nc6 {Usual} 3.Bc4 (3.d4)" 4 1] \
    "1.e4 e5 2.Nf3 Nc6 {Usual} 3.Bb5"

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
    [set want "1.e4 Nf6 2.d4 Ng8 3.Nf3 Nf6 4.Nc3 d5 (4...e5 5.Nxe5 Nc6 6.Nxc6 bxc6 {$who}) 5.Nxd5"]
# Writing the text fills in the pieces again: save without asking for it.
sc_game new
sc_game import "1.e4 Nf6 2.d4 Ng8 3.Nf3 Nf6 4.Nc3 d5 *"
sc_game merge $other [sc_base numGames $other] 500 1
sc_game save 0 $mine
sc_game load [sc_base numGames $mine]
checkEq "is saved as it was merged" [moveText] $want

puts "-- a deep and a large game"
# Each level plays a knight move of the shuffle and leaves another one for it.
set line "a3"
for {set i 199} {$i >= 0} {incr i -1} {
    set line "[expr {$i % 2 ? "a6" : "a3"}] ([lindex {Nf3 Nf6 Ng1 Ng8} [expr {$i % 4}]] $line)"
}
set got [merged "1.c4" "1.$line" 500 1]
check "200 levels of variations" [expr {[regexp -all {\(} $got] >= 200}] \
    "[regexp -all {\(} $got] parentheses"
sc_game merge $other [sc_base numGames $other] 500 1
check "are not repeated" [expr {[moveText] eq $got}]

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
check "too many arguments" [catch {sc_game merge $clip $gnum 500 1 {} 1}]

puts "-- what a Game Review wrote is not added"
set scidTclDir [file normalize [file join [file dirname [info script]] .. .. tcl]]
foreach f {move_labels comment_colors review_report review_coach game_review} {
    source -encoding utf-8 [file join $scidTclDir tools $f.tcl]
}
array set translations {E,MoveLabelBook Book E,MoveLabelBest Best E,MoveLabelInaccuracy Inaccuracy}
# As the merge dialog does.
proc checkReviewed {label target source want} {
    checkEq $label [merged $target $source 500 1 ::review::stripGenerated] $want
    sc_base switch $::mine
    sc_game save 0 $::mine
    sc_game load [sc_base numGames $::mine]
    sc_game merge $::other [sc_base numGames $::other] 500 1 ::review::stripGenerated
    checkEq "  and again: no change" [moveText] $want
    check "  and the game is not altered" [expr {![sc_game altered]}]
}
proc verdict {text} { return [::commentcolors::wrapReview $text] }
set book [verdict {[Book]}]
set miss [verdict {[Inaccuracy] [%eval -0.35]}]
checkReviewed "the verdict" "1.e4 e5" "1.e4 {$book} e5 {[verdict {[Best] [%eval 0.2]}]}" "1.e4 e5 {\[%eval 0.2\]}"
checkReviewed "the user's text beside it arrives" "1.e4 a6" "1.e4 a6 {avevo pensato ad a6 $miss}" \
    "1.e4 a6 {\[%eval -0.35\] avevo pensato ad a6}"
checkReviewed "nor on the new moves" "1.e4" "1.e4 {$book} e5 {Mine $book}" \
    "1.e4 e5 {Mine $who}"
checkReviewed "other brackets are the user's" "1.e4 e5" \
    "1.e4 {\[Source\] \[Book\]} e5 {Inaccuracy. h3 was best.}" \
    "1.e4 {\[Source\]} 1...e5 {Inaccuracy. h3 was best.}"
checkReviewed "a verdict does not hide a transposition" "1.d4 Nf6 2.c4" \
    "1.c4 {$book} Nf6 {$book} 2.d4 e6" "1.d4 Nf6 2.c4 e6 {$who}"
set report [::commentcolors::wrapReviewLines "\[Game review\]\n  White: 90% accuracy\n  Phases: opening"]
set coach [::commentcolors::wrapCoachLines "Summary: a story.\nOpening: the Italian"]
checkReviewed "the report before the game" "1.e4 e5" "{My intro\n$report\n\n$coach} 1.e4 e5" "{My intro} 1.e4 e5"
checkReviewed "and nothing of it alone" "1.e4 e5" "{$report} 1.e4 e5" "1.e4 e5"
checkReviewed "the coach's summary without a report" "1.e4 e5" "{My intro\n\n$coach} 1.e4 e5" "{My intro} 1.e4 e5"
checkReviewed "but not a line of the user like it" "1.e4 e5" \
    "{007\nOpening: my notes\n$coach} 1.e4 e5" "{007 Opening: my notes} 1.e4 e5"
checkReviewed "nor with a report" "1.e4 e5" \
    "{Opening: my notes\n$report\n\n$coach} 1.e4 e5" "{Opening: my notes} 1.e4 e5"
checkReviewed "a review without its colours" "1.e4 e5" \
    "{My intro\n\[Game review\]\n  White: 90% accuracy\n\nSummary: a story.\nOpening: the Italian} 1.e4 e5" \
    "{My intro} 1.e4 e5"
checkReviewed "a coach's line" "1.e4 e5" \
    "1.e4 {Mine $book\n[::commentcolors::wrapCoach {[Coach] The centre.}]} e5" "1.e4 {Mine} 1...e5"
proc bgerror {msg} { set ::reported $msg }
checkEq "a filter that fails leaves the comment" \
    [merged "1.e4 e5" "1.e4 {Mine} e5" 500 1 {error oops}] "1.e4 {Mine} 1...e5"
update
checkEq "and its error is reported" $::reported "oops"

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
