# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# comment_facts.tcl -- the board core and the fact lines, in tclsh.
#
#   tclsh tests/tcl/comment_facts.tcl
#
# Two layers are checked here, and the order matters: the facts are only as
# trustworthy as the position they are computed from, so move generation is
# pinned against the published perft counts before any fact line is compared.
# Every fact test uses a move dict of the shape a caller has after an engine
# pass, so what is checked is the contract other code will use.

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
proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "got '$got' want '$want'"
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl utils chessboard.tcl]
source [file join $root tcl tools accuracy.tcl]
source [file join $root tcl tools comment_facts.tcl]

# ------------------------------------------------------------------- board --

proc perft {pos depth} {
    if {$depth == 0} { return 1 }
    set n 0
    foreach m [::chessboard::legalMoves $pos] {
        if {$depth == 1} {
            incr n
        } else {
            incr n [perft [::chessboard::makeMove $pos $m] [expr {$depth - 1}]]
        }
    }
    return $n
}

puts "board"

set fens {
    {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1}
    {r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1}
    {8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1}
    {rnbqkbnr/ppp1pppp/8/3pP3/8/8/PPPP1PPP/RNBQKBNR w KQkq d6 0 3}
}
foreach fen $fens {
    checkEq "FEN round trip: $fen" \
        [::chessboard::toFen [::chessboard::fromFen $fen]] $fen
}

# Published perft counts. They are the only cheap proof that move generation,
# castling rights, en passant and promotion are all right at the same time.
set startpos [::chessboard::fromFen {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1}]
checkEq "start position perft 1" [perft $startpos 1] 20
checkEq "start position perft 2" [perft $startpos 2] 400
checkEq "start position perft 3" [perft $startpos 3] 8902

set kiwipete [::chessboard::fromFen {r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1}]
checkEq "Kiwipete perft 1" [perft $kiwipete 1] 48
checkEq "Kiwipete perft 2" [perft $kiwipete 2] 2039

set pos3 [::chessboard::fromFen {8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1}]
checkEq "position 3 perft 1" [perft $pos3 1] 14
checkEq "position 3 perft 2" [perft $pos3 2] 191

proc seeOf {fen sq} {
    return [::chessboard::see [::chessboard::fromFen $fen] [::chessboard::sqIndex $sq]]
}
checkEq "SEE of an undefended rook" [seeOf {4k2r/8/8/8/8/8/8/R6R w - - 0 1} h8] 5
checkEq "SEE of a rook the king defends" [seeOf {6kr/8/8/8/8/8/8/R6R w - - 0 1} h8] 0
checkEq "SEE of a pawn capture" [seeOf {4k3/8/8/3n4/4P3/8/8/4K3 w - - 0 1} d5] 3
checkEq "SEE nets the recapture" [seeOf {3qk3/8/8/3n4/4P3/8/8/4K3 w - - 0 1} d5] 2
# A pawn that takes on the last rank promotes while capturing: the rook is
# worth 5 to the pawn, plus the 8 it becomes, less the queen taken back.
checkEq "SEE counts a promoting recapture" [seeOf {4k3/8/8/8/8/8/1pN5/R3K3 b - - 0 1} a1] 4

# ------------------------------------------------------------------- facts --

puts "facts"

# The move dict a caller has after an engine pass. fen_after is left out on
# purpose: it is a function of fen_before and the move, and the module derives
# it, so a caller that only has the game does not have to build it.
proc moveDict {fen played args} {
    set pos [::chessboard::fromFen $fen]
    set m [dict create fen_before $fen played $played \
        side [expr {[dict get $pos side] eq "w" ? "white" : "black"}] \
        ply 13 classification mistake]
    dict for {k v} $args { dict set m $k $v }
    return $m
}

set mate [::facts::forMove [moveDict {6k1/5ppp/8/8/8/8/5PPP/R5K1 w - - 0 1} a1a8]]
checkEq "a mating move is reported as mate, and the block stops there" $mate \
{played: White's rook moves from a1 to a8 with check
it is checkmate
White has rook on a1, king on g1, and 3 pawns
Black has king on g8, and 3 pawns
castling: White has no castling rights; Black has no castling rights
en passant: none available
fifty-move rule: 0 of 50 moves have passed since the last capture or pawn move; 50 more would allow a draw claim
repetition: not available for this position
material: White is 5 points up, and Black is missing a rook}

# Rule state is stated in the negative too: a fact that is merely absent is
# what lets a comment invent it.
set bare [::facts::forMove [moveDict {4k3/8/8/8/8/8/8/4K3 w - - 99 80} e1d2]]
foreach prefix {castling: en\ passant: fifty-move\ rule: material} {
    check "every block states '$prefix'" \
        [regexp "(?m)^$prefix" $bare]
}
check "no castling rights is said, not implied" \
    [string match {*White has no castling rights; Black has no castling rights*} $bare]
check "the remaining fifty-move moves are counted" \
    [expr {[string match {*49 of 50 moves have passed*} $bare] \
        && [string match {*1 more would allow a draw claim*} $bare]}]

set complete [::facts::forMove [moveDict {4k3/8/8/8/8/8/8/4K3 w - - 100 80} e1d2]]
check "a complete fifty-move count is a claim" \
    [string match {*fifty-move rule: fifty moves have passed*} $complete]

set rep3 [::facts::forMove [moveDict {4k3/8/8/8/8/8/8/4K3 w - - 0 80} e1d2 rep_count 3]]
check "the caller's repetition count is used verbatim" \
    [string match {*repetition: this position has occurred 3 times*} $rep3]
set rep1 [::facts::forMove [moveDict {4k3/8/8/8/8/8/8/4K3 w - - 0 80} e1d2 rep_count 1]]
check "a first occurrence is stated, not omitted" \
    [string match {*repetition: this position has not occurred before*} $rep1]

set ep [::facts::forMove [moveDict {rnbqkbnr/ppp1pppp/8/3pP3/8/8/PPPP1PPP/RNBQKBNR w KQkq d6 0 3} e5d6]]
check "an available en passant capture is named" \
    [string match {*en passant: a pawn can be captured on d6*} $ep]

# An en passant capture takes a pawn that never stood on the landing square, so
# naming the destination as the victim's square is a false fact: the pawn taken
# from e5 to d6 is the one on d5.
check "an en passant capture names the square the pawn was taken from" \
    [string match {*takes the pawn on d5*} $ep]
check "and not the landing square" [expr {![string match {*takes the pawn on d6*} $ep]}]

# Same claim where the capture is a real gain, so "wins the pawn" is emitted.
set epWin [::facts::forMove [moveDict {4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1} e5d6]]
check "a won en passant pawn is named on its own square" \
    [string match {*wins the pawn on d5*} $epWin]

# The engine's alternative is described the same way.
set epAlt [::facts::forMove [moveDict \
    {4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1} e1d1 best_uci e5d6 best_san exd6]]
check "an en passant alternative names the captured pawn's square" \
    [string match {*takes the pawn on d5*} $epAlt]

# A normal capture still names the square it lands on.
set plain [::facts::forMove [moveDict {4k3/8/8/3p4/4P3/8/8/4K3 w - - 0 1} e4d5]]
check "a normal capture names the destination square" \
    [string match {*takes the pawn on d5*} $plain]

# Repetition from the game requires sc_game. The real command returns a Tcl
# list whose first element is the whole header, not a flat command string; the
# position before move N is reached after N-1 plies.
set startpos {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1}
proc sc_game {args} {
    if {[lindex $args 0] eq "UCI_mainLine"} {
        return [list "position startpos moves" \
            g1f3 g8f6 f3g1 f6g8 g1f3 g8f6 f3g1 f6g8 e2e4]
    }
    return ""
}
checkEq "repetition counts the position the move was played in" \
    [::facts::repFromMainline $startpos 8] 3
set repMove [dict create fen_before $startpos played e2e4 side white ply 9 classification good]
check "the block states a repetition it can count" \
    [string match {*repetition: this position has occurred 3 times*} [::facts::forMove $repMove]]
set offLine [dict create fen_before {4k3/8/8/8/8/8/8/4K3 w - - 0 1} played e1d2 side white ply 9 classification good]
check "an uncountable repetition is stated, not omitted" \
    [string match {*repetition: not available for this position*} [::facts::forMove $offLine]]
check "without ply the repetition is not guessed" \
    [string match {*repetition: not available for this position*} \
        [::facts::forMove [dict create fen_before $startpos played e2e4 side white classification good]]]

# A game played from a set-up board carries its FEN in the header.
proc sc_game {args} {
    if {[lindex $args 0] eq "UCI_mainLine"} {
        return [list "position fen 4k3/8/8/8/8/8/8/4K3 w - - 0 1 moves" e1d2 e8d7 d2e1]
    }
    return ""
}
checkEq "a set-up board is replayed from its own FEN" \
    [::facts::repFromMainline {4k3/8/8/8/8/8/8/4K3 w - - 0 1} 0] 1

# A ply beyond the main line cannot be reached on it: the replay must not stop
# early and accept a coincidental match at the end of the line.
proc sc_game {args} {
    if {[lindex $args 0] eq "UCI_mainLine"} {
        return [list "position startpos moves" g1f3 g8f6 f3g1 f6g8]
    }
    return ""
}
checkEq "a ply on the main line is counted" [::facts::repFromMainline $startpos 4] 2
checkEq "a ply past the main line is not counted" [::facts::repFromMainline $startpos 8] {}
check "a position past the main line says not available" \
    [string match {*repetition: not available for this position*} \
        [::facts::forMove [dict create fen_before $startpos played e2e4 side white ply 8 classification good]]]

# An en passant square no pawn can use does not make a new position: after
# 1.e4 e5 2.Nf3 Nf6 3.Ng1 Ng8 the position repeats the one from ply 2.
proc sc_game {args} {
    if {[lindex $args 0] eq "UCI_mainLine"} {
        return [list "position startpos moves" e2e4 e7e5 g1f3 g8f6 f3g1 f6g8]
    }
    return ""
}
set afterE5 {rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6 0 2}
set sameLater {rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 6}
checkEq "an unusable ep square is not part of the position" \
    [::facts::sig $afterE5] [::facts::sig $sameLater]
checkEq "both occurrences of that position are counted" \
    [::facts::repFromMainline $afterE5 6] 2
check "a usable ep square still distinguishes positions" \
    [expr {[::facts::sig {rnbqkbnr/ppp1pppp/8/3pP3/8/8/PPPP1PPP/RNBQKBNR w KQkq d6 0 3}] ne \
           [::facts::sig {rnbqkbnr/ppp1pppp/8/3pP3/8/8/PPPP1PPP/RNBQKBNR w KQkq - 0 3}]}]
rename sc_game {}

# En passant is only available to a pawn, even when another piece can reach the
# ep square.
checkEq "a rook reaching the ep square is not an en passant capture" \
    [::facts::epLine {4k3/8/8/8/4P3/r7/8/4K3 b - e3 0 1}] {en passant: none available}

# A king can only take an undefended piece; counting it as a cheap attacker
# called every defended piece beside the enemy king hanging.
checkEq "a defended piece beside the enemy king is not hanging" \
    [::facts::hangingPieces {8/8/8/8/8/6k1/5R2/4K3 w - - 0 1} w] {}
checkEq "an undefended piece beside the enemy king is hanging" \
    [::facts::hangingPieces {8/8/8/8/8/8/6k1/4K2R b - - 0 1} w] [list [list rook h1]]
# A pinned attacker attacks geometrically but cannot capture.
checkEq "a pinned attacker does not threaten a piece" \
    [::facts::hangingPieces {4k3/4n3/8/5R2/8/8/8/K3R3 b - - 0 1} w] {}
checkEq "the same attacker unpinned does threaten it" \
    [::facts::hangingPieces {4k3/4n3/8/5R2/8/8/8/K1R5 b - - 0 1} w] [list [list rook f5]]
# A king defending a piece does not make a cheaper attack safe: Bxf2 Kxf2 is a
# rook won for a bishop, so the rook is still hanging (SEE = 2). This is the
# opposite of the review suggestion, which would have hidden a real loss.
checkEq "SEE wins the rook for a bishop" \
    [seeOf {4k3/8/1b6/8/8/3N4/5R2/4K3 b - - 1 1} f2] 2
check "a piece defended only by its king can still be won" \
    [string match {*it leaves the rook on f2 hanging*} \
        [::facts::motifLines [dict create fen_before {4k3/8/1b6/2N5/8/8/5R2/4K3 w - - 0 1} \
            played c5d3 side white ply 13 classification mistake]]]

# A capture is judged by what the move played nets, not by the cheapest
# attacker on that square.
set lost {8/4k3/5n2/3p4/2P5/8/8/3RK3 w - - 0 1}
checkEq "the rook capture loses a point" [::facts::captureNet $lost d1d5] -1
check "it is not reported as winning the pawn" \
    [expr {[lsearch -exact [::facts::gainsOf $lost d1d5 w] {wins the pawn on d5}] < 0}]
set clean {4k3/8/8/8/4p3/8/8/4R1K1 w - - 0 1}
checkEq "a clean capture still nets the pawn" [::facts::captureNet $clean e1e4] 1
checkEq "moving a rook to the ep square is not a capture" \
    [::facts::captureNet {4k3/8/8/8/4P3/r7/8/4K3 b - e3 0 1} a3e3] 0
# Rxa1 wins a bishop, but bxa1=Q and Nxa1 make the whole sequence lose a point.
checkEq "a capture that lets a pawn promote and be taken back loses" \
    [::facts::captureNet {4k3/8/8/8/8/8/1pN5/b3K2R w - - 0 1} h1a1] -1
# A promotion gains material even though the capture is recaptured: rook (+5)
# plus queen for pawn (+8) less the queen taken back (-9) is +4.
checkEq "a promoting capture counts the new piece" \
    [::facts::captureNet {r3k3/1Pn5/8/8/8/8/8/7K w - - 0 1} b7a8q] 4
checkEq "a promoting capture into a defended square still nets" \
    [::facts::captureNet {4k1rr/6P1/8/8/8/8/8/4K3 w - - 0 1} g7h8q] 4
checkEq "a quiet promotion that is taken back loses the pawn" \
    [::facts::captureNet {4k3/6P1/8/8/8/7K/8/6r1 w - - 0 1} g7g8q] -1

# An exchange that wins material is not "left hanging"; one that loses it is.
set good {6kr/8/8/4B3/8/8/8/4K3 w - - 0 1}
set mGood [dict create fen_before $good played e5h8 side white ply 13 classification good]
checkEq "Bxh8 Kxh8 wins two points" [::facts::captureNet $good e5h8] 2
check "a winning exchange is not called hanging" \
    [expr {![string match {*hanging*} [::facts::motifLines $mGood]]}]
set bad {4k3/8/3p4/4p3/8/8/8/4R1K1 w - - 0 1}
set mBad [dict create fen_before $bad played e1e5 side white ply 13 classification mistake]
checkEq "Rxe5 dxe5 loses four points" [::facts::captureNet $bad e1e5] -4
check "a losing exchange is still called hanging" \
    [string match {*it leaves the rook on e5 hanging*} [::facts::motifLines $mBad]]

# Material is stated as what is missing from the board, not as an arithmetic
# difference the reader has to reconcile with the position.
set mat [::facts::forMove [moveDict {rnbqkb1r/ppp2ppp/5n2/3pp3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 0 5} e4d5]]
check "one point of material is not \"1 points\"" \
    [string match {*material: White is 1 point up, and Black is missing a pawn*} $mat]
check "material names only what the trailing side lost that the leader did not" \
    [string match {*material: White is 1 point up, and Black is missing a pawn*} \
        [::facts::materialLine {4k3/pppp1ppp/8/8/8/8/PPPPPPPP/4K3 w - - 0 1}]]
# White has a promoted second queen and Black still has its own: Black has not
# lost a queen, so no queen may be named.
set promoted {{materialLine} {4k2q/8/8/8/8/8/8/QQ2K3 w - - 0 1}}
checkEq "an extra queen from promotion is not a loss for the opponent" \
    [::facts::materialLine {4k2q/8/8/8/8/8/8/QQ2K3 w - - 0 1}] \
    {material: White is 9 points up}

set alt [::facts::forMove [moveDict \
    {rnbqkb1r/ppp2ppp/5n2/3pp3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 0 5} e4d5 \
    best_uci b1c3 best_san Nc3 best_pv {b1c3 e7e5 g1f3}]]
check "the move played is credited with what it achieved" \
    [string match {*what the move played achieved: it takes the pressure off*} $alt]
check "the engine's alternative names the mover and the difference" \
    [string match {*better was Nc3 - White's knight on b1 moves to c3: it also*} $alt]
# The engine's line is not printed at all. Its continuation added nothing the
# scoresheet does not already list, and a model given one recited it -
# "the line that would have started runs with Black's queen taking on c6 and
# White's bishop coming to d5" - instead of saying what the move cost. The move
# is named, and what it achieves, and that is the fact.
check "the better move's continuation is not recited" \
    [expr {[string first "runs" $alt] < 0 && [string first "e7e5" $alt] < 0 \
        && [string first "g1f3" $alt] < 0}] $alt
check "and the better move is still named, with what it achieves" \
    [string match {*better was Nc3 - White's knight on b1 moves to c3*} $alt]

# A quiet better move has nothing to add beyond itself: the fact is the move, and
# the block says nothing about why the block is thin. It used to say "the facts
# here give no reason for the engine's preference", which reached the game as
# "the engine simply preferred h3 here without giving a reason in the facts" - a
# sentence about the machinery, which the reader has never seen.
set quiet [::facts::forMove [moveDict {4k3/8/8/8/8/8/PPPPPPPP/4K3 w - - 0 1} a2a4 \
    best_uci h2h3 best_san h3]]
check "a quiet better move is stated, and nothing is said about why" \
    [string match {*better was h3 - White's pawn on h2 moves to h3*} $quiet]
check "the block never refers to itself" \
    [expr {[string first {the facts} $quiet] < 0 \
        && [string first {engine's preference} $quiet] < 0}]

set dis [::facts::forMove [moveDict \
    {r1bqk2r/pppp1ppp/2n2n2/2b1p3/2B1P3/2N2N2/PPPP1PPP/R1BQK2R w KQkq - 6 5} f3e5 \
    best_uci c3d5 best_san Nd5 best_pv {c3d5} eval_after_cp -250]]
check "material and the engine disagreeing is stated, with the reason" \
    [string match {*material says White is 1 point up, yet the engine still has Black ahead*} $dis]
# A two-point swing is the exchange only when the pieces say so.
checkEq "a rook for a knight is the exchange" \
    [::facts::materialSwing {r3k3/8/8/8/8/8/4N3/R3K3 w - - 0 1} {4k3/8/8/8/8/8/8/R3K3 w - - 0 1}] \
    {White won the exchange (a rook for a knight)}
checkEq "two pawns are not the exchange" \
    [::facts::materialSwing {4k3/pppppppp/8/8/8/8/PPPPPPPP/4K3 w - - 0 1} \
                            {4k3/pppppp2/8/8/8/8/PPPPPPPP/4K3 w - - 0 1}] \
    {White won 2 pawns}
checkEq "a promotion is points, not a trade" \
    [::facts::materialSwing {4k3/1P6/8/8/8/8/8/4K3 w - - 0 1} {1Q2k3/8/8/8/8/8/8/4K3 w - - 0 1}] \
    {White came out 8 points of material ahead}
# The pieces both sides lost are cancelled before anything is named: a pawn
# each is not a win, and "a rook and a pawn for a rook and a pawn" reads as a
# gain in the other direction even though the arithmetic is right.
checkEq "equal pawn losses cancel before the wording" \
    [::facts::materialSwing {4k3/8/p7/8/3N4/8/1P6/4K3 w - - 0 1} \
                            {4k3/8/8/8/8/8/8/4K3 w - - 0 1}] \
    {Black won a knight}
checkEq "a trade that cancels to nothing is still a fact" \
    [::facts::materialSwing {r3k3/8/8/8/8/8/8/R3K3 w - - 0 1} \
                            {4k3/8/8/8/8/8/8/4K3 w - - 0 1}] \
    {even material exchange}
checkEq "but a window where nothing was exchanged names nothing" \
    [::facts::materialSwing {4k3/8/8/8/8/8/8/4K3 w - - 0 1} \
                            {4k3/8/8/8/8/8/8/4K3 w - - 0 1}] \
    {}

# A king on g1 is not proof of castling: the note may not claim it.
set castledNote [::facts::materialEvalNote [dict create \
    fen_after {4k3/8/8/8/8/8/PPPP1PPP/6K1 w - - 0 1} eval_after_cp -300]]
check "the material/eval note does not claim a side has castled" \
    [expr {[string first "castled" $castledNote] < 0}] $castledNote

# A caller with nothing but the game must still get a usable block.
set minimal [::facts::forMove [dict create \
    fen_before {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1} \
    played e2e4 side white]]
check "a dict without fen_after, best_* or classification still works" \
    [string match {played: White's pawn moves from e2 to e4*} $minimal]
check "material is stated when the position is level" \
    [string match {*material is level*} $minimal]

# The inventory is the guard against invented pieces: nothing that is not on
# the board may be named in it.
set inv [lsearch -all -inline -regexp [split $bare "\n"] {^(White|Black) has }]
checkEq "the inventory names only what is on the board" [join $inv "|"] \
    {White has king on e1|Black has king on e8}

# A fork built on a discovered check belongs to the piece that gives the check,
# not to the piece that moved.
set discovered [::facts::forkLine {k7/1R6/2B5/4q3/8/8/8/7K w - - 0 1} b7b5]
check "a discovered check is not credited to the moved piece" \
    [string match {*discovered check*} $discovered] $discovered
check "the moved piece's target is still named" \
    [string match {*rook on b5 attacks the queen on e5*} $discovered] $discovered
check "the piece giving the check is named" \
    [string match {*bishop on c6 checks the king*} $discovered] $discovered
set direct [::facts::forkLine {7k/1B6/8/8/8/8/8/3qR3 w - - 0 1} e1h1]
check "a direct check and attack is still a fork" \
    [string match {*fork: the rook on h1 checks the king and attacks the queen on d1*} $direct] $direct
# The same attack with the rook loose: the queen takes it, so nothing is forked.
# A "fork" whose piece is lost is a piece given away, and the word is what the
# model repeats - a review called an even exchange "a fork of the queen and the
# g2 pawn" because the attack was reported without asking what happens to the
# attacking piece.
checkEq "an attacker that can simply be taken is not a fork" \
    [::facts::forkLine {7k/8/8/8/8/8/K7/3qR3 w - - 0 1} e1h1] {}

# ── a gain has to survive the recapture ──────────────────────────────────────
#
# The owner's game (Hornet Open round 2, 2026-12-05): 7.h3, and 7...Bxf3 took the
# knight while the bishop landed on f3. The bishop attacks the queen on d1 and
# the pawn on g2, both undefended but for the king, so both were reported as won
# and the opening paragraph called it "a fork of the queen and the g2 pawn".
# White simply takes the bishop back with the queen or the g2 pawn: nothing is
# forked and nothing is won.
puts "\na gain has to survive the recapture"

set hornet7 "rn1qk2r/pp2bppp/2pp1n2/4p3/P1B1PPb1/3P1N1P/1PP3P1/RNBQK2R b KQkq - 0 7"
set gains [::facts::gainsOf $hornet7 g4f3 b]
checkEq "7...Bxf3 wins nothing: the knight is taken back" [::facts::captureNet $hornet7 g4f3] 0
check "and the fact says the even exchange it is, on the square it happened" \
    [expr {[lsearch -exact $gains {makes an even exchange on f3}] >= 0}] $gains
# Zero net material does not say WHICH pieces came off. The queens cancel here
# and a bishop is won for a knight, so naming the capture and the arriving piece
# called it "trades the bishop on d5 for the queen".
set cancelFen {6k1/5b2/4q3/3b4/5N2/8/8/K2Q4 w - - 0 1}
checkEq "the cancelling queens still measure zero" [::facts::captureNet $cancelFen d1d5] 0
check "and the fact claims no piece for another" \
    [expr {![string match {*trades the*} [join [::facts::gainsOf $cancelFen d1d5 w] " "]]}] \
    [::facts::gainsOf $cancelFen d1d5 w]
check "no fact calls the queen on d1 won" \
    [expr {![string match {*queen*} [join $gains " "]]}] $gains
check "and nothing is threatened from a piece White can take" \
    [expr {![string match {*threatens*} [join $gains " "]]}] $gains
check "no fork is claimed for an even exchange" \
    [expr {[::facts::forkLine $hornet7 g4f3] eq ""}]

# A double attack by a piece that is safe still counts, both targets.
set safeFork "r3k3/8/q7/1N6/8/8/8/4K3 w - - 0 1"
set forkGains [::facts::gainsOf $safeFork b5c7 w]
check "a knight forking a queen and a rook, itself safe, threatens both" \
    [expr {[lsearch -exact $forkGains {threatens the queen on a6 and the rook on a8}] >= 0}] $forkGains
# And the same move with the knight loose wins nothing and forks nothing.
set looseFork "r3k3/8/q7/1N6/8/6b1/8/4K3 w - - 0 1"
checkEq "the same fork with the knight taken by a bishop says nothing" \
    [::facts::gainsOf $looseFork b5c7 w] {}
checkEq "and is not a fork" [::facts::forkLine $looseFork b5c7] {}

# The punishment fact reads its motifs from motifLines, and the same filter has
# to hold there: a bishop that takes on f3 and is taken back forks nothing.
# White recaptures with g2f3 or d1f3, so the attack on Qd1 and Pg2 wins neither.
set punishBefore [::facts::afterMoveFen \
    {4k3/8/8/8/6b1/5N2/P5P1/3QK3 w - - 0 1} a2a3]
set punishMotifs [::facts::motifLines [dict create fen_before $punishBefore \
    played g4f3 side black ply 2 classification best]]
check "a punishment piece taken back forks nothing" \
    [expr {![string match {*fork*} [join $punishMotifs " "]]}] $punishMotifs
# The safe fork still forks: the filter drops a lost attacker, not the word.
set safeMotifs [::facts::motifLines [dict create fen_before $safeFork \
    played b5c7 side white ply 1 classification best]]
check "and a forking piece that survives still forks" \
    [string match {*at the same time - a fork*} [join $safeMotifs " "]] $safeMotifs

# A piece that lands pinned attacks geometrically but cannot take, so it has
# no target to report (and no fork to claim). The second position blocks the
# e-file and defends e5 from d4, so the knight both may and can take the queen:
# the pin is the only difference the pair tests.
set pinAttack {4r1k1/5q2/8/8/8/3N4/8/4K3 w - - 0 1}
check "a pinned piece does not attack a piece" \
    [expr {![string match {*attacks the queen on f7*} \
        [::facts::motifLines [dict create fen_before $pinAttack played d3e5 side white ply 13 classification mistake]]]}]
set freeAttack {4r1k1/5q2/8/8/3B4/3N4/4P3/4K3 w - - 0 1}
check "the same piece unpinned attacks it" \
    [string match {*attacks the queen on f7*} \
        [::facts::motifLines [dict create fen_before $freeAttack played d3e5 side white ply 13 classification mistake]]]
checkEq "a pinned checking piece is not a fork" \
    [::facts::forkLine {4r3/3k1q2/8/8/8/3N4/8/4K3 w - - 0 1} d3e5] {}

# A target the survival filter rejected is not a threat either. Bxf3 attacks the
# queen on d1 and the pawn on g2, White takes the bishop back, so the filter
# removes both - and they came straight back as "it now threatens the queen on
# d1 and the pawn on g2" from the hanging-piece difference below it, because
# clearing `hits` had also cleared the squares the threat loop keys on.
check "and no threat is claimed from the targets it rejected" \
    [expr {![string match {*threatens*} [join $punishMotifs " "]]}] $punishMotifs
check "and the punishment block does not name them either" \
    [expr {[string first "threatens the queen on d1" \
        [::facts::punishmentLine [dict create fen_before $punishBefore played g4f3 \
            side black ply 2 classification best punish_pv {d1f3}]]] < 0}]

# Chess960 castling is sent as the king onto its own rook, and `legalMoves`
# never lists that encoding - the punishment gate dropped the engine's castling
# reply and named no punishment at all.
set castleFen {4k2r/8/8/8/8/8/8/4K3 w k - 0 1}
set castleReply [dict create fen_before $castleFen played e1e2 side white ply 1 \
    classification mistake punish_pv {e8h8}]
checkEq "a Chess960 castling reply is a punishment the position can play" \
    [::facts::punishmentLine $castleReply] "the punishment: the king castles"
checkEq "and the same encoding names nothing without the right" \
    [::facts::punishmentLine [dict replace $castleReply \
        fen_before {4k2r/8/8/8/8/8/8/4K3 w - - 0 1}]] ""
checkEq "a king onto a rook that is not castling is not named" \
    [::facts::playable [::chessboard::fromFen {4k2r/8/8/8/8/8/8/4K3 w - - 0 1}] e8h8] 0

# The landing square is not the encoded target. A Chess960 castle is sent as the
# king onto its own rook, so `to` is the ROOK's square, and after the move that
# square is empty. Every read of "where the moved piece now stands" - its
# attacks from there, what can take it there - has to use the square the king
# really reaches, or it measures an empty square.
puts "\nthe square a Chess960 castle really lands on"

foreach {label fen uci wantTo wantLands} {
    {a normal castle}          {4k3/8/8/8/8/8/8/4K2R w K - 0 1} e1g1 g1 g1
    {a Chess960 kingside one}  {4k3/8/8/8/8/8/8/4K2R w K - 0 1} e1h1 h1 g1
    {a Chess960 queenside one} {4k3/8/8/8/8/8/8/R3K3 w Q - 0 1} e1a1 a1 c1
} {
    set d [::facts::describeMove $fen $uci]
    checkEq "$label keeps $wantTo as the square the encoding names" \
        [dict get $d to] $wantTo
    checkEq "and lands the king on $wantLands" [dict get $d lands] $wantLands
    checkEq "and is a castle" [dict get $d castle] 1
}

# The king's attacks are read from that square. Black castles queenside, the
# king e8 onto the rook a8: the king lands on c8 and attacks the knight on d7
# from there. Read from the rook's square - a8, empty once the castle is played
# - the scan found no piece at all and the motif line said nothing about it.
set castle960Fen {r3k3/3N4/8/8/8/8/8/1K6 b a - 0 1}
set castle960Move [dict create fen_before $castle960Fen played e8a8 side black ply 21]
checkEq "the castled king attacks from the square it lands on" \
    [::facts::motifLines $castle960Move] "{it attacks the knight on d7}"
checkEq "and the rook's square it was encoded on is empty afterwards" \
    [lindex [dict get [::chessboard::makeMove [::chessboard::fromFen $castle960Fen] e8a8] board] \
        [::chessboard::sqIndex a8]] ""

# A castle empties two squares. The save/benefit difference skipped only the
# king's from-square, so a rook that was hanging on h1 before O-O was reported
# as protected ON h1 after it - a square the rook had left for f1 on the way.
puts "\na castle empties the rook's square too"

set castleRookFen {4k2r/8/8/8/8/8/8/4K2R w K - 0 1}
checkEq "e1g1 empties the king's square and the rook's" \
    [::facts::vacatedSquares $castleRookFen e1g1 w] {e1 h1}
checkEq "the hanging rook that castled away is not a piece the move protects" \
    [::facts::gainsOf $castleRookFen e1g1 w] {}
checkEq "and the motif block says nothing about it" \
    [::facts::motifLines [dict create fen_before $castleRookFen played e1g1 \
        side white ply 21 classification good]] {}

# The queenside castle moves the a-rook to d1, and a1 is the same trap.
set castleQueenFen {r3k3/8/8/8/8/8/8/R3K3 w Q - 0 1}
checkEq "e1c1 empties a1 as well" \
    [::facts::vacatedSquares $castleQueenFen e1c1 w] {a1 e1}
checkEq "the hanging rook on a1 is not protected on the square it left" \
    [::facts::gainsOf $castleQueenFen e1c1 w] {}

# The other direction, so the fix is not just silence: after O-O the rook on f1
# defends the first rank, so a hanging rook on a1 IS saved - and the h1 rook,
# which only left its square, is still not named.
set castleSavesFen {r6r/8/8/8/8/8/8/R3K2R w KQ - 0 1}
checkEq "the rook the castle really defends is still reported" \
    [::facts::motifLines [dict create fen_before $castleSavesFen played e1g1 \
        side white ply 21 classification good]] [list {it protects the rook on a1}]
checkEq "and gainsOf names that one, and only that one" \
    [::facts::gainsOf $castleSavesFen e1g1 w] [list {protects the rook on a1}]

# Any other move empties one square, so nothing else about the difference moved.
checkEq "a plain move still empties only its from-square" \
    [::facts::vacatedSquares {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1} b1c3 w] b1

# ---------------------------------------------------------------------------
# The engine's line, as a scoresheet writes it (#422 item 2)
#
# Engine lines arrive as UCI: "e7e5 g1f3". The FACTS block is read by a model
# told to narrate in words and by a human reading the scoresheet beside the
# game, so a line in the block has to be SAN, and numbered the way a scoresheet
# numbers it. A helper that does not exist takes the whole harness down with it,
# so these cases reach the helpers through a catch: the red run has to name
# every gap, not stop at the first one.

puts "\nengine lines in scoresheet notation"

proc checkCall {label script} {
    if {[catch {uplevel 1 $script} got]} {
        check $label 0 "error: $got"
    } else {
        check $label [expr {$got ? 1 : 0}]
    }
}
proc checkEqCall {label script want} {
    if {[catch {uplevel 1 $script} got]} {
        check $label 0 "error: $got"
    } else {
        checkEq $label $got $want
    }
}

# tclsh has no sc_pos. The block must still carry the line, in the engine's own
# notation, rather than nothing at all.
checkEqCall "without a converter the line keeps the engine's notation" \
    {::facts::sanLine {8/8/8/8/8/8/8/K6k w - - 0 1} {a1a2 h1h2}} {a1a2 h1h2}

# A conversion that loses or invents a move is not a conversion of this line.
proc sc_pos {what args} {
    if {$what eq "coordToSAN"} { return {1.Nf3} }
    return ""
}
checkEqCall "a conversion that drops a move falls back to the engine's line" \
    {::facts::sanLine {8/8/8/8/8/8/8/K6k w - - 0 1} {g1f3 b8c6}} {g1f3 b8c6}

# sc_pos coordToSAN can only convert a whole line: the second move is not legal
# on the first move's destination. So it is one call, with the starting FEN.
set ::sanCalls {}
proc sc_pos {what args} {
    if {$what eq "coordToSAN"} {
        lappend ::sanCalls $args
        return {1.Nf3 Nc6}
    }
    return ""
}
checkEqCall "the whole line is converted from the position it starts in" \
    {::facts::sanLine {8/8/8/8/8/8/8/K6k w - - 0 1} {g1f3 b8c6}} {Nf3 Nc6}
checkEq "one conversion call for the line, not one per move" [llength $::sanCalls] 1
checkEq "and the position handed over is the one the line starts in" \
    [lindex $::sanCalls 0 0] {8/8/8/8/8/8/8/K6k w - - 0 1}

checkEqCall "a line with no ply is SAN but unnumbered" \
    {::facts::numberedLine 0 {Nf3 Nc6}} {Nf3 Nc6}
checkEqCall "a full stop marks the side to move, the ellipsis the other side" \
    {::facts::numberedLine 1 {e4 e5}} {1. e4 1... e5}
checkEqCall "a line is numbered from the ply it starts on, not from 1" \
    {::facts::numberedLine 14 {Nxd6 Qa5}} {7... Nxd6 8. Qa5}
checkEqCall "one number per move, none left bare" \
    {expr {[regexp -all -- {[0-9]+\.\.*} [::facts::numberedLine 13 {Nf3 Nc6 Bb5}]] == 3}} 1
# The review's ply is not the line's own count: a line that starts on Black's
# seventh move must not be told it is move 1.
checkEqCall "the numbering is the review's, not a restart at 1" \
    {expr {![string match {1...*} [::facts::numberedLine 14 {Nxd6}]]}} 1

checkEqCall "a line becomes the one string a fact carries" \
    {::facts::lineText {8/8/8/8/8/8/8/K6k w - - 0 1} {g1f3 b8c6} 1} {1. Nf3 1... Nc6}

# The number comes from the FEN, so a game set up at move 30 is not told it is
# move 1, and a line that starts on Black's seventh move carries the ellipsis.
checkEqCall "a set-up game keeps its own move number" \
    {::facts::lineText {8/8/8/8/8/8/8/K6k w - - 0 30} {g1f3 b8c6}} {30. Nf3 30... Nc6}
checkEqCall "a line that begins on Black's move uses the ellipsis" \
    {::facts::lineText {8/8/8/8/8/8/8/K6k b - - 4 7} {g1f3 b8c6}} {7... Nf3 8. Nc6}
checkEqCall "with no fullmove and no ply the line is SAN but unnumbered" \
    {::facts::lineText {not a fen} {g1f3 b8c6} 0} {Nf3 Nc6}

# lineText carries the whole line it is given: how much of it a fact prints is
# the fact's decision, not the flattener's.
proc sc_pos {what args} { return {5.Nd5 e5 6.Nf3 Nc6 7.Bb5 d6 8.O-O} }
checkEqCall "lineText does not clip; the caller decides" \
    {::facts::lineText {r1bqk2r/pppp1ppp/2n2n2/2b1p3/2B1P3/2N2N2/PPPP1PPP/R1BQK2R w KQkq - 6 5} \
        {c3d5 e7e5 g1f3 b8c6 f1b5 d7d6 e1g1} 13} \
    {5. Nd5 5... e5 6. Nf3 6... Nc6 7. Bb5 7... d6 8. O-O}

# A mate score is the '#' SAN carries, and it has to survive the flattening: a
# line that ends in mate is the reason a blunder's label exists.
proc sc_pos {what args} { return {1.Ra8#} }
checkEqCall "a mate score survives the flattening" \
    {::facts::lineText {6k1/5ppp/8/8/8/8/5PPP/R5K1 w - - 0 1} {a1a8} 13} {1. Ra8#}

# The block a user and a model actually see. The stub converts the moves these
# cases use, so what is asserted below is the block, not the helper.
set ::SANMAP {
    b1c3 Nc3  e7e5 e5  g1f3 Nf3  c3d5 Nd5  e4d5 exd5
    b8c6 Nc6  f1b5 Bb5  d7d6 d6  e1g1 O-O  b1a3 Na3  a8a1 Ra1#
    e4f2 Nf2#  e4d6 Nd6  c4d3 Bd3  c6c5 c5
}
proc sc_pos {what args} {
    if {$what ne "coordToSAN"} { return "" }
    lassign $args fen moves
    set parts [split $fen]
    set side [lindex $parts 1]
    set number [lindex $parts 5]
    if {![string is integer -strict $number] || $number < 1} { set number 1 }
    set white [expr {$side eq "w"}]
    set out {}
    foreach m $moves {
        set san [expr {[dict exists $::SANMAP $m] ? [dict get $::SANMAP $m] : $m}]
        if {$white} {
            lappend out "$number.$san"
            set white 0
        } else {
            lappend out "$number...$san"
            set white 1
            incr number
        }
    }
    return $out
}

set sanAlt [::facts::forMove [moveDict \
    {rnbqkb1r/ppp2ppp/5n2/3pp3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 0 5} e4d5 \
    best_uci b1c3 best_san Nc3 best_pv {b1c3 e7e5 g1f3}]]
check "the better move is SAN, and no continuation follows it" \
    [expr {[string first "e5 6. Nf3" $sanAlt] < 0 && [string first "runs" $sanAlt] < 0}] $sanAlt
check "and the move the engine preferred is still named in SAN" \
    [string match {*better was Nc3*} $sanAlt] $sanAlt
checkCall "no fact line carries a bare engine move once a converter exists" \
    {expr {[regexp -all -- {\m[a-h][1-8][a-h][1-8][qrbn]?\M} $sanAlt] == 0}}

# A phase fact is an index entry: it names the move and what the better move
# did, and sends the reader to the move's own section for the lines. A line cut
# to five plies was the shortest thing that looked complete, and it is what let
# a model reason from a position the line had already left.
set clipLine [::facts::phaseMoveLine [dict create \
    fen_before {r1bqk2r/pppp1ppp/2n2n2/2b1p3/2B1P3/2N2N2/PPPP1PPP/R1BQK2R w KQkq - 6 5} \
    played f3e5 side white ply 13 classification blunder \
    best_uci c3d5 best_san Nd5 \
    best_pv {c3d5 e7e5 g1f3 b8c6 f1b5 d7d6 e1g1}]]
check "a phase fact carries no clipped engine line" \
    [expr {[string first "The engine's line" $clipLine] < 0}] $clipLine
check "and names the section with the full lines" \
    [string match {*(see \[facts error move 7, White\])*} $clipLine] $clipLine
check "and no bare engine move" \
    [expr {![regexp -- {\m[a-h][1-8][a-h][1-8][qrbn]?\M} $clipLine]}] $clipLine

# A rook that steps off a file has given it up, and when the opponent is massed
# there the facts have to say so. A real review, given no such fact, wrote that a
# rook "walks onto the open file where White's rooks already sit" about 22...Rce8
# - the board's relation was the opposite: White's rooks held the c-file the
# rook had just left.
set leaveFile [dict create \
    fen_before {2r2rk1/ppp2ppp/8/8/8/8/2R2PPP/2R3K1 b - - 0 20} \
    played c8e8 side black ply 40 classification inaccuracy]
check "a rook leaving a file the opponent holds says so" \
    [string match {*it leaves the c-file, where White has two rooks*} [::facts::moveWhy $leaveFile]] \
    [::facts::moveWhy $leaveFile]
# The claim is about what is behind, not about every sideways rook move.
set leaveEmpty [dict create \
    fen_before {2r2rk1/ppp2ppp/8/8/8/8/PP3PPP/5RK1 b - - 0 20} \
    played c8e8 side black ply 40 classification inaccuracy]
checkEq "a rook leaving a file nobody holds says nothing" [::facts::moveWhy $leaveEmpty] {}

# Severity in the terms the label was computed from. Centipawns alone read the
# same in a level game and a decided one, so the block carries White's win
# chance before the move and after it, with the move named both times.
set wm [moveDict {r1bqk2r/pppp1ppp/2n2n2/2b1p3/2B1P3/2N2N2/PPPP1PPP/R1BQK2R w KQkq - 6 5} \
    f3e5 best_uci c3d5 best_san Nd5 best_pv {c3d5 e7e5 g1f3} \
    eval_before_white 20 eval_after_white -300 san Ne5]
set wf [::facts::forMove $wm]
check "the facts state White's win chance before the move and after it" \
    [string match {*White's win chance before White's 7th move: *%*After Ne5: *%*} $wf] $wf
check "and the win chance the alternative would have kept" \
    [string match {*White's win chance after Nd5 would be *%*} $wf] $wf
check "a move with no score carries no win chance at all" \
    [expr {[string first "win chance" $mate] < 0}] $mate
check "and ordinals read as words, not as a suffix glued to a number" \
    [expr {[::facts::ordinal 1] eq "1st" && [::facts::ordinal 11] eq "11th" \
        && [::facts::ordinal 22] eq "22nd" && [::facts::ordinal 113] eq "113th"}]

# A mate is not a point on the win-chance curve. Mate scores are stored as
# +/- (100000 - 100 * distance), and the curve would read one as 100% or 0% - a
# number nobody measured, on a line the score table already calls "mate".
set mateMove [moveDict {r1bqk2r/pppp1ppp/2n2n2/2b1p3/2B1P3/2N2N2/PPPP1PPP/R1BQK2R w KQkq - 6 5} \
    f3e5 eval_before_white 20 eval_after_white 99900 san Ne5]
checkEq "a mate score has no win chance" [::facts::winPct $mateMove eval_after_white] ""
checkEq "and no change to state" [::facts::winChanceChange $mateMove] ""
# The mate encoding starts at 90000 (::movelabels::isMate): a tablebase win
# reported as 9165 centipawns is a score on the curve.
dict set mateMove eval_after_white 9165
check "a large centipawn score still has a win chance" \
    [expr {[::facts::winPct $mateMove eval_after_white] ne ""}]

# A punishment that ends in mate is the reason the blunder is a blunder, and
# the claim has to be in the block. It is read off the board, not off the
# notation, because a UCI line carries no '#'.
# White's king is smothered by its own rook and pawns, so Nf2 is mate once the
# a-pawn moves: nothing can take the knight and a knight check cannot be blocked.
set matePunish [::facts::forMove [moveDict \
    {k7/8/8/8/4n3/8/P5PP/6RK w - - 0 7} a2a3 \
    best_uci a2a4 best_san a4 best_pv {a2a4} punish_pv {e4f2}]]
check "the punishment is named by its annotation, and says it is mate" \
    [string match {*the punishment: 7...Nf2# - it is checkmate*} $matePunish] $matePunish
# The whole line, exactly, and no stray bracket on the fixture's value: the
# third "]" closed nothing and rode along with the substituted word, so every
# glob above still matched while the fixture ended in a bracket no check saw.
check "and the fact is that line and nothing more" \
    [expr {[lsearch -exact [split $matePunish "\n"] {the punishment: 7...Nf2# - it is checkmate}] >= 0}] $matePunish
check "and the fixture carries no stray bracket" \
    [expr {[string index $matePunish end] ne "\]"}] [string range $matePunish end-20 end]
check "and no continuation of it is recited" \
    [expr {[string first "runs" $matePunish] < 0}] $matePunish
# The same reply without the mate names what it does instead of reciting it.
set quietPunish [::facts::forMove [moveDict \
    {k7/8/8/8/4n3/8/P5PP/6RK w - - 0 7} a2a3 \
    best_uci a2a4 best_san a4 best_pv {a2a4} punish_pv {e4d6}]]
check "a punishment that is not mate makes no mate claim" \
    [expr {[string first "checkmate" $quietPunish] < 0}] $quietPunish
check "and it is still named by its annotation" \
    [string match {*the punishment: 7...Nd6*} $quietPunish] $quietPunish

# The reply has to be a move this position can play. describeMove updates a
# board without asking whether the move is legal, so an engine line that does not
# belong to the position was still named: after 1.e4, e7e4 reads as Black's pawn
# taking the pawn on e4, and that name became a punishment fact.
set illegalPunish [dict create ply 1 side white played e2e4 \
    fen_before {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1} \
    classification mistake punish_pv {e7e4}]
checkEq "a reply the position cannot play is not a punishment" \
    [::facts::punishmentLine $illegalPunish] ""

# ---- a played move is named by its annotation, not by a description ---------
# The owner's play-test read "White's pawn moving from b2 to b3" where "9.b3"
# was both shorter and easier to find on the scoresheet. FACTS is what the model
# copies, so the annotation has to be in the fact.

puts "\na move is named by its annotation"

# The converter is present, as it is in the application.
proc sc_pos {what args} {
    if {$what ne "coordToSAN"} { return "" }
    lassign $args fen moves
    set parts [split $fen]
    set side [lindex $parts 1]
    set number [lindex $parts 5]
    if {![string is integer -strict $number] || $number < 1} { set number 1 }
    set white [expr {$side eq "w"}]
    set out {}
    foreach m $moves {
        set san [expr {[dict exists $::SANMAP $m] ? [dict get $::SANMAP $m] : $m}]
        if {$white} {
            lappend out "$number.$san"
            set white 0
        } else {
            lappend out "$number...$san"
            set white 1
            incr number
        }
    }
    return $out
}
# 11.Bd3, as the review that provoked this wrote it: the bishop from c4.
set whiteMove [dict create ply 21 side white played c4d3 \
    fen_before {r1bqk2r/pppp1ppp/2n2n2/2b1p3/2B1P3/2N2N2/PPPP1PPP/R1BQK2R w KQkq - 6 11} \
    classification good]
set pmLine [::facts::phaseMoveLine $whiteMove]
check "a phase fact names the move played as 11.Bd3" \
    [string match {11.Bd3*} $pmLine] $pmLine
checkEq "and the annotation is not preceded by the move's number and side" \
    [string first "move 11, White:" $pmLine] -1
check "and does not describe the piece and its squares" \
    [expr {[string first "bishop moves from" $pmLine] < 0}] $pmLine
check "the move's own block names it the same way" \
    [string match {*played: White's 11.Bd3*} [::facts::forMove $whiteMove]]
# Black's half-move carries the ellipsis: 11...c5.
set blackMove [dict create ply 22 side black played c6c5 \
    fen_before {r1bqk2r/pppp1ppp/2n2n2/2b1p3/2B1P3/2N2N2/PPPP1PPP/R1BQK2R b KQkq - 6 11} \
    classification good]
check "a Black move is named 11...c5, with the ellipsis" \
    [string match {11...c5*} [::facts::phaseMoveLine $blackMove]]

# With no converter the move is still described, and the description is the
# name: a fact may never print the engine's coordinate notation at a reader.
rename sc_pos {}
set noConv [dict create ply 21 side white played c4d3 \
    fen_before {r1bqk2r/pppp1ppp/2n2n2/2b1p3/2B1P3/2N2N2/PPPP1PPP/R1BQK2R w KQkq - 6 11} \
    classification good]
check "with no converter the fact describes the move" \
    [string match {*move 11, White: the bishop moves from c4 to d3*} [::facts::phaseMoveLine $noConv]]
check "and never prints the coordinate token" \
    [expr {![regexp -- {\m[a-h][1-8][a-h][1-8]\M} [::facts::forMove $noConv]]}]
# A record that carries the pass's own SAN does not need a converter at all.
set withSan [dict create ply 21 side white played c4d3 san Bd3 \
    fen_before {r1bqk2r/pppp1ppp/2n2n2/2b1p3/2B1P3/2N2N2/PPPP1PPP/R1BQK2R w KQkq - 6 11} \
    classification good]
check "the SAN the pass stored is used as it stands" \
    [string match {11.Bd3*} [::facts::phaseMoveLine $withSan]]

# A game set up at move 30 carries its own numbering. The ply counts from the
# game's first move, which here is Black's thirtieth; numbering the annotation
# from the ply called that move 1...e1 and gave it White's side marker.
puts "\na game set up mid-game is numbered from its FEN"

proc sc_pos {what args} {
    if {$what ne "coordToSAN"} { return "" }
    lassign $args fen moves
    set map {e2e1q e1=Q b2b3 b3 g1f1 Kf1}
    set out {}
    foreach m $moves {
        lappend out [expr {[dict exists $map $m] ? [dict get $map $m] : $m}]
    }
    return $out
}
set setupMove [dict create ply 1 side black played e2e1q san "e1=Q" \
    fen_before {6k1/8/8/8/8/8/4p3/6K1 b - - 0 30} classification mistake]
check "a move at Black's 30th is named 30...e1=Q" \
    [string match {30...e1=Q*} [::facts::phaseMoveLine $setupMove]]
check "and its own block names it the same way" \
    [string match {*played: Black's 30...e1=Q*} [::facts::forMove $setupMove]]
# The reply that punished it is White's thirty-first, not White's first. The
# FEN has Black to move and b2 holds a Black pawn, so b2b3 is Black's move: the
# side has to say so or the numbering under test is not the numbering claimed.
set setupPunish [dict create ply 2 side black played b2b3 \
    fen_before {6k1/8/8/8/8/8/1p6/6K1 b - - 0 30} classification mistake \
    punish_pv {g1f1}]
check "the punishment reply is numbered from its own position" \
    [string match {*the punishment: 31.Kf1*} [::facts::punishmentLine $setupPunish]]
catch { rename sc_pos {} }

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
