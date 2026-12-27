# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# merge_one_variation.tcl -- sc_var copy and sc_var paste.
#
#   xvfb-run -a ./scidCommunity tests/tcl/merge_one_variation.tcl
#
# The variation that holds the current move is copied whole, whichever of its
# moves is current, and nothing else of its game goes with it. How a line is
# placed in the other game is for merge_variations.tcl.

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
    regsub {\s*(\*|0-1)?\s*$} $pgn "" pgn
    return [string trim $pgn]
}

proc newGame {moves {result *}} {
    sc_game new
    sc_game import "\[White \"W\"\]\n\[Black \"B\"\]\n\[Result \"$result\"\]\n\n$moves $result\n"
}

# Goes to the first move written as <san>, in the order of the PGN.
proc goTo {san} {
    for {set n 1} {$n < 100} {incr n} {
        sc_move pgn $n
        if {[sc_game info previousMoveNT] eq $san} { return }
    }
    error "$san not found"
}

# Copies the variation with the move <san> of the game <source> and pastes it
# into <target>. Returns the moves of the result.
proc pasted {target source san args} {
    newGame $source
    goTo $san
    sc_var copy
    newGame $target
    sc_var paste {*}$args
    return [moveText]
}

set mine [sc_base create MEMORY one_var_mine]
sc_base switch $mine

puts "-- nothing copied yet"
newGame "1.e4 e5"
check "there is nothing to paste" [catch {sc_var paste} err] $err
check "the main line is not a variation" [catch {sc_var copy} err] $err

puts "-- the variation, whole, from any of its moves"
set source "{Intro} 1.e4 \$1 {Mine} e5 (1...e6 {French}) 2.Nf3 (2.d4 {Centre}) ({Gambit} 2.f4 \$5 exf4 {Taken} (2...d5 \$1 {Falkbeer} 3.exd5 (3.Nf3) 3...e4) 3.Nf3 \$14) (2.Nc3) 2...Nc6 3.Bb5 {Ruy}"
set target "1.e4 e5 2.Nf3 Nf6 3.d4"
set want "1.e4 e5 2.Nf3 ({Gambit} 2.f4 \$5 exf4 {Taken} (2...d5 \$1 {Falkbeer} 3.exd5 (3.Nf3) 3...e4) 3.Nf3 \$14) 2...Nf6 3.d4"
foreach move {f4 exf4} {
    checkEq "from $move" [pasted $target $source $move] $want
}
sc_var paste
checkEq "again: no change" [moveText] $want
newGame $source
goTo exf4
sc_move forward
sc_var copy
newGame $target
sc_var paste
checkEq "from its last move" [moveText] $want
newGame $source
goTo f4
sc_move back
checkEq "(before its first move)" [list [sc_var level] [sc_pos isAt vstart]] {1 1}
sc_var copy
newGame $target
sc_var paste
checkEq "from before its first move" [moveText] $want

checkEq "a nested one goes without the rest of its parent" [pasted $target $source d5] \
    "1.e4 e5 2.Nf3 (2.f4 d5 \$1 {Falkbeer} 3.exd5 (3.Nf3) 3...e4) 2...Nf6 3.d4"
checkEq "the first move's alternatives are kept" \
    [pasted "1.e4 e5" "1.e4 ({Closed} 1.d4 (1.c4 c5) 1...d5) 1...e5" d5] \
    "1.e4 ({Closed} 1.d4 d5) (1.c4 c5) 1...e5"

puts "-- only its own moves"
checkEq "without sub-variations, comments and symbols" [pasted $target $source f4 0] \
    "1.e4 e5 2.Nf3 (2.f4 exf4 3.Nf3) 2...Nf6 3.d4"
sc_var paste 1
checkEq "the rest can be added later" [moveText] $want

puts "-- the comment before it"
checkEq "goes to the first move of a main line" \
    [pasted "1.e4 e5 2.f4" $source f4 1] \
    "1.e4 e5 2.f4 \$5 {Gambit} 2...exf4 {Taken} (2...d5 \$1 {Falkbeer} 3.exd5 (3.Nf3) 3...e4) 3.Nf3 \$14"
checkEq "and stays before a line that is already a variation" \
    [pasted "1.e4 e5 2.Nf3 (2.f4 d6)" "1.e4 e5 2.Nf3 ({Gambit} 2.f4 exf4)" f4] \
    "1.e4 e5 2.Nf3 ({Gambit} 2.f4 d6 (2...exf4))"
checkEq "is not lost over a transposition" \
    [pasted "1.d4 Nf6 2.c4" "1.e4 ({Queen} 1.c4 Nf6 2.d4 e6)" c4] \
    "1.d4 ({Queen} 1.c4 Nf6 2.d4 e6) 1...Nf6 2.c4"

puts "-- the comment filter"
proc noBook {comment} { return [string trim [string map {{[Book]} ""} $comment]] }
checkEq "what it removes does not arrive" \
    [pasted "1.e4 e5 2.Nf3 (2.f4 d6)" "1.e4 e5 2.Nf3 (2.f4 {\[Book\] Mine} exf4 {\[Book\]})" f4 1 noBook] \
    "1.e4 e5 2.Nf3 (2.f4 {Mine} 2...d6 (2...exf4))"

puts "-- the source game"
newGame $source
goTo f4
sc_game save 0 $mine
sc_game load [sc_base numGames $mine]
goTo exf4
set before [list [sc_pos location] [sc_pos fen] [sc_game altered] [moveText]]
sc_var copy
checkEq "does not change" [list [sc_pos location] [sc_pos fen] [sc_game altered] [moveText]] $before
sc_var paste
checkEq "nor when the variation is pasted into it" \
    [list [sc_pos location] [sc_pos fen] [sc_game altered] [moveText]] $before
sc_var paste 0
checkEq "or its moves alone" \
    [list [sc_pos location] [sc_pos fen] [sc_game altered] [moveText]] $before
set twice "1.e4 e5 ({Sharp} 1...c5 2.Nf3 {One} (2.Nf3 {Two} 2...d6) 2...e6) (1...c5 {Again}) 2.Nf3"
newGame $twice
set before [moveText]
goTo e6
sc_var copy
sc_var paste
checkEq "nor one that repeats moves with other comments" [moveText] $before
newGame "1.e4 ({Closed} 1.d4 (1.c4 c5) 1...d5) 1...e5"
set before [moveText]
goTo d5
sc_var copy
sc_var paste
checkEq "nor one with an alternative to its first move" [moveText] $before

puts "-- the copy lives on"
newGame $source
goTo f4
sc_var copy
sc_var delete
sc_game save 0 $mine
newGame $target
check "a failed copy" [catch {sc_var copy}]
newGame "1.e4 e5 2.Nf3 ({only a comment}) 2...Nc6"
sc_move start
sc_move forward 2
sc_var moveInto 0
check "also of an empty variation" [catch {sc_var copy} err] $err
sc_base switch [sc_info clipbase]
newGame $target
sc_var paste
checkEq "leaves it, also in another database" [moveText] $want
sc_base switch $mine

puts "-- the target"
newGame $target
sc_move start
sc_move forward 3
sc_game undoPoint
set before [moveText]
sc_var paste
check "is altered" [sc_game altered]
sc_game undo
checkEq "undo takes it all back" [moveText] $before
sc_game save 0 $mine
sc_game load [sc_base numGames $mine]
sc_var paste
sc_game save [sc_game number] $mine
sc_game load [sc_base numGames $mine]
checkEq "saved and reloaded" [moveText] $want
newGame "1.e4 e5" 0-1
sc_var paste
checkEq "the score of a finished game does not grow" [moveText] \
    "1.e4 e5 (1...e5 2.f4 \$5 {Gambit} 2...exf4 {Taken} (2...d5 \$1 {Falkbeer} 3.exd5 (3.Nf3) 3...e4) 3.Nf3 \$14)"

puts "-- refusals"
sc_game new
check "a game without moves" [catch {sc_var paste} err] $err
check "stays so" [expr {![sc_game altered]}]
sc_game import "\[SetUp \"1\"\]\n\[FEN \"4k3/8/8/8/8/8/4P3/4K3 w - - 0 1\"\]\n\n1.e4 (1.e3 Kd7) 1...Ke7 *"
check "a game from a set-up position" [catch {sc_var paste} err] $err
goTo Kd7
check "nor is a variation copied from one" [catch {sc_var copy} err] $err
check "too many arguments" [catch {sc_var paste 1 {} 1}]

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
