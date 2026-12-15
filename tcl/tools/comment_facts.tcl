# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Deterministic chess facts for a move comment.
#
# The model reasons freely, and everything its prose may assert about the board
# comes from here. One call builds the whole block for a move - what the move
# did, what it attacked, what it left hanging, the piece inventory, the rule
# state stated positively AND in the negative, and material against the engine's
# score. The prose layer is then free to write English, and has nothing it may
# state left to invent.
#
# Every line is computed from the FEN and the move. Nothing here searches, and
# nothing calls an engine. Rule state (castling rights, en passant, the
# fifty-move clock, repetition) is always stated, including when the answer is
# "none": a fact that is merely absent is what lets a model invent it.
#
# The motif vocabulary follows Patzer's coach/tactics.ts (moveMotifs), MIT
# licence, (c) Arsen Apostolov and contributors:
#   Permission is hereby granted, free of charge, to any person obtaining a copy
#   of this software and associated documentation files (the "Software"), to deal
#   in the Software without restriction, including without limitation the rights
#   to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
#   copies of the Software, and to permit persons to whom the Software is
#   furnished to do so, subject to the following conditions: The above copyright
#   notice and this permission notice shall be included in all copies or
#   substantial portions of the Software. THE SOFTWARE IS PROVIDED "AS IS",
#   WITHOUT WARRANTY OF ANY KIND.
#
# Entry point: ::facts::forMove, which takes a move dict and returns the fact
# block as newline-separated lines.
#   required   fen_before, played (UCI), side ("white"/"black")
#   optional   fen_after, ply, best_uci, best_san, best_pv, best_pv_long,
#              classification, eval_after_cp, punish_pv, rep_count
# fen_after is derived from fen_before and played when it is not given, and the
# engine's alternative is only described when best_uci names one.

namespace eval ::facts {
    variable NAME
    array set NAME {p pawn n knight b bishop r rook q queen k king}
    variable VALUE
    array set VALUE {p 1 n 3 b 3 r 5 q 9 k 0}
}

proc ::facts::pieceName {p} {
    variable NAME
    if {$p eq ""} { return "" }
    return $NAME([string tolower $p])
}

proc ::facts::valueOf {p} {
    variable VALUE
    if {$p eq ""} { return 0 }
    return $VALUE([string tolower $p])
}

proc ::facts::sideWord {color} {
    return [expr {$color eq "w" ? "White" : "Black"}]
}

proc ::facts::other {color} {
    return [expr {$color eq "w" ? "b" : "w"}]
}

# Does the piece on `from` attack `target`? Geometric, like chess.js
# attackers(): pins are ignored, which is what the motif vocabulary wants.
proc ::facts::attacksFrom {pos from target} {
    if {$from == $target} { return 0 }
    set board [dict get $pos board]
    set p [lindex $board $from]
    if {$p eq ""} { return 0 }
    set kind [string tolower $p]
    set df [expr {[::chessboard::fileOf $target] - [::chessboard::fileOf $from]}]
    set dr [expr {[::chessboard::rankOf $target] - [::chessboard::rankOf $from]}]
    set adf [expr {abs($df)}]
    set adr [expr {abs($dr)}]
    switch -- $kind {
        p {
            set fwd [expr {[string is upper $p] ? 1 : -1}]
            return [expr {$adf == 1 && $dr == $fwd}]
        }
        n { return [expr {($adf == 1 && $adr == 2) || ($adf == 2 && $adr == 1)}] }
        k { return [expr {$adf <= 1 && $adr <= 1}] }
    }
    set diag [expr {$adf == $adr && $adf > 0}]
    set straight [expr {($df == 0) != ($dr == 0)}]
    if {$kind eq "b" && !$diag} { return 0 }
    if {$kind eq "r" && !$straight} { return 0 }
    if {$kind eq "q" && !($diag || $straight)} { return 0 }
    if {!($diag || $straight)} { return 0 }
    set sf [expr {$df == 0 ? 0 : ($df > 0 ? 1 : -1)}]
    set sr [expr {$dr == 0 ? 0 : ($dr > 0 ? 1 : -1)}]
    set pf [expr {[::chessboard::fileOf $from] + $sf}]
    set pr [expr {[::chessboard::rankOf $from] + $sr}]
    while {$pf != [::chessboard::fileOf $target] || $pr != [::chessboard::rankOf $target]} {
        if {[lindex $board [expr {$pr * 8 + $pf}]] ne ""} { return 0 }
        incr pf $sf
        incr pr $sr
    }
    return 1
}

proc ::facts::attackersOf {pos sq byColor} {
    set board [dict get $pos board]
    set out {}
    for {set i 0} {$i < 64} {incr i} {
        set p [lindex $board $i]
        if {$p eq ""} continue
        if {[::chessboard::colorOf $p] ne $byColor} continue
        if {[attacksFrom $pos $i $sq]} {
            lappend out [list [pieceName $p] [valueOf $p] $i]
        }
    }
    return $out
}

# Can the piece on `from` legally capture on `to`? A pinned piece attacks
# geometrically but cannot take, and a claim that a piece is hanging is a claim
# about captures, so the legality of the move matters here.
proc ::facts::legalCapture {pos from to side} {
    set out 0
    if {![catch {
        set after [::chessboard::makeMove $pos \
            "[::chessboard::sqName $from][::chessboard::sqName $to]"]
        set out [expr {![::chessboard::inCheck $after $side]}]
    }]} {}
    return $out
}

# Can the position play `uci` at all? `legalMoves` is the answer for an
# ordinary move, but it writes castling as the king's two-square move and never
# as the engine's Chess960 encoding, where the king lands on its own rook
# (`e8h8`). `makeMove` accepts that encoding as the castle it is, so a fact that
# gated only on `legalMoves` dropped the engine's castling reply and named no
# punishment at all. The extra test is narrow on purpose: our king onto our OWN
# rook, both on our back rank, with a castling right still held, and the
# position after the move not leaving our king in check.
proc ::facts::playable {pos uci} {
    if {[lsearch -exact [::chessboard::legalMoves $pos] $uci] >= 0} { return 1 }
    set out 0
    if {![catch {
        set board [dict get $pos board]
        set from [::chessboard::sqIndex [string range $uci 0 1]]
        set to [::chessboard::sqIndex [string range $uci 2 3]]
        set piece [lindex $board $from]
        set color [::chessboard::colorOf $piece]
        set ourRook [expr {$color eq "w" ? "R" : "r"}]
        set backRank [expr {$color eq "w" ? 0 : 7}]
        set rights [dict get $pos castle]
        set held [expr {$color eq "w" ? [regexp {[A-Z]} $rights] : [regexp {[a-z]} $rights]}]
        set out [expr {
            [string tolower $piece] eq "k"
            && [lindex $board $to] eq $ourRook
            && $from / 8 == $backRank && $to / 8 == $backRank
            && $held
            && ![::chessboard::inCheck [::chessboard::makeMove $pos $uci] $color]
        }]
    }]} {}
    return $out
}

# Pieces of `color` that are attacked and either undefended or attacked by
# something cheaper. Returns a list of {piece square}.
proc ::facts::hangingPieces {fen color} {
    set pos [::chessboard::fromFen $fen]
    set board [dict get $pos board]
    set them [other $color]
    set out {}
    for {set i 0} {$i < 64} {incr i} {
        set p [lindex $board $i]
        if {$p eq ""} continue
        if {[::chessboard::colorOf $p] ne $color} continue
        if {[string tolower $p] eq "k"} continue
        # Only a legal capture threatens a piece: a pinned attacker attacks
        # geometrically but cannot take it. Defenders stay geometric - the
        # square still holds our piece here, so a defender's recapture can only
        # be judged after the capture, and counting a pinned defender merely
        # leaves a piece unmentioned instead of calling it hanging wrongly.
        set att {}
        foreach a [attackersOf $pos $i $them] {
            if {[legalCapture $pos [lindex $a 2] $i $them]} { lappend att $a }
        }
        if {![llength $att]} continue
        set def [attackersOf $pos $i $color]
        # A king (value 0) can only take an undefended piece; counting it as a
        # cheap attacker would call every defended piece beside the enemy king
        # hanging. Undefended pieces are covered by the first test below.
        set minAtt 99
        foreach a $att {
            set v [lindex $a 1]
            if {$v == 0} continue
            if {$v < $minAtt} { set minAtt $v }
        }
        if {![llength $def] || $minAtt < [valueOf $p]} {
            lappend out [list [pieceName $p] [::chessboard::sqName $i]]
        }
    }
    return $out
}

# Flip the side to move (a null move) so we can ask "what would they do?".
proc ::facts::passTurn {fen} {
    set parts [split $fen]
    lset parts 1 [other [lindex $parts 1]]
    lset parts 3 "-"
    return [join $parts " "]
}

# First mating move for the side to move: {uci san} or "".
proc ::facts::mateInOne {fen} {
    set pos [::chessboard::fromFen $fen]
    set them [other [dict get $pos side]]
    foreach m [::chessboard::legalMoves $pos] {
        set after [::chessboard::makeMove $pos $m]
        if {![::chessboard::inCheck $after $them]} continue
        if {[llength [::chessboard::legalMoves $after]] == 0} {
            set san ""
            if {[llength [info commands sc_pos]]} {
                catch { set san [sc_pos coordToSAN $fen $m] }
            }
            return [list $m $san]
        }
    }
    return ""
}

# Everything about a single move, from the position it was played in.
proc ::facts::describeMove {fen uci} {
    set pos [::chessboard::fromFen $fen]
    set from [::chessboard::sqIndex [string range $uci 0 1]]
    set to   [::chessboard::sqIndex [string range $uci 2 3]]
    set board [dict get $pos board]
    set piece [lindex $board $from]
    set victim [lindex $board $to]
    set ep [dict get $pos ep]
    # The captured piece usually stands on the destination square, but an en
    # passant capture takes a pawn that never stood there: it is beside the
    # landing square, one rank back for the capturing pawn.
    set capSq $to
    if {$victim eq "" && $to == $ep && [string tolower $piece] eq "p"} {
        set victim "p"
        set capSq [expr {[dict get $pos side] eq "w" ? $to - 8 : $to + 8}]
    }
    set after [::chessboard::makeMove $pos $uci]
    set mover [dict get $pos side]
    set them [other $mover]
    set home [expr {$mover eq "w" ? 0 : 7}]
    set kind [string tolower $piece]
    # Chess960 castling is encoded as the king moving onto its OWN rook, and
    # makeMove plays it as the castle it is. Read as a capture it named a
    # punishment "the king takes the rook on h8" - our own piece, taken by
    # ourselves - so the encoding is recognised here too.
    set ownRook [expr {$mover eq "w" ? "R" : "r"}]
    set chess960Castle [expr {$kind eq "k" && $victim eq $ownRook}]
    if {$chess960Castle} {
        set victim ""
        set capSq $to
    }
    # Where the moved piece actually stands after the move. `to` is the square
    # the encoding names, which for a Chess960 castle is the ROOK's - the king
    # is on the g or c file of its own rank, and that rook square is empty once
    # the move is played. Every question about the square the moved piece now
    # occupies (its attacks from there, what can take it there) has to read
    # this, or it reads an empty square. For every other move the two agree.
    set lands $to
    if {$chess960Castle} {
        set kingSide [expr {[::chessboard::fileOf $to] > [::chessboard::fileOf $from]}]
        set lands [expr {[::chessboard::rankOf $from] * 8 + ($kingSide ? 6 : 2)}]
    }
    set check [::chessboard::inCheck $after $them]
    return [dict create \
        piece [pieceName $piece] \
        from [::chessboard::sqName $from] to [::chessboard::sqName $to] \
        lands [::chessboard::sqName $lands] \
        capture [pieceName $victim] capture_value [valueOf $victim] \
        capture_sq [::chessboard::sqName $capSq] \
        check $check \
        mate [expr {$check && [llength [::chessboard::legalMoves $after]] == 0}] \
        castle [expr {$kind eq "k" && ($chess960Castle || abs($to - $from) == 2)}] \
        promo [expr {[string length $uci] > 4}] \
        develops [expr {($kind eq "n" || $kind eq "b") && [::chessboard::rankOf $from] == $home && [::chessboard::rankOf $to] != $home}] \
        side [sideWord $mover]]
}

# The squares this move emptied, read from the boards rather than from the
# encoding. A castle moves two pieces - the king and a rook - and only the
# king's from-square is the encoding's `from`. A save/benefit difference that
# skips just that one square treats the rook's square as a piece our move has
# saved: from {4k2r/8/8/8/8/8/8/4K2R w K - 0 1} a hanging rook on h1 is off h1
# once e1g1 is played, so the difference reported "it protects the rook on h1"
# about the square the rook left. Naming the rook's home file would answer
# standard chess alone, and a Chess960 castle may put its rook on any file, so
# the board answers it: a square where one of ours stood and a different piece
# (or nothing) stands afterwards was vacated by this move.
proc ::facts::vacatedSquares {fen uci mover} {
    if {[catch { set before [::chessboard::fromFen $fen] }]} { return {} }
    if {[catch { set after [::chessboard::makeMove $before $uci] }]} { return {} }
    set bb [dict get $before board]
    set ab [dict get $after board]
    set out {}
    for {set i 0} {$i < 64} {incr i} {
        set p [lindex $bb $i]
        if {$p eq "" || [::chessboard::colorOf $p] ne $mover} continue
        if {[lindex $ab $i] eq $p} continue
        lappend out [::chessboard::sqName $i]
    }
    return $out
}

# The most valuable thing the side to move can win (piece, square, value).
proc ::facts::biggestTarget {fen} {
    set pos [::chessboard::fromFen $fen]
    set board [dict get $pos board]
    set best ""
    set bestVal 0
    set seen {}
    foreach m [::chessboard::legalMoves $pos] {
        set to [::chessboard::sqIndex [string range $m 2 3]]
        set victim [lindex $board $to]
        set capSq $to
        if {$victim eq ""} {
            if {$to != [dict get $pos ep]} continue
            # en passant: the pawn taken stands beside the landing square
            set victim p
            set capSq [expr {[dict get $pos side] eq "w" ? $to - 8 : $to + 8}]
        }
        if {[lsearch -exact $seen $to] >= 0} continue
        lappend seen $to
        set v [::chessboard::see $pos $to]
        if {$v > $bestVal} {
            set bestVal $v
            set best [dict create square [::chessboard::sqName $to] \
                capture_sq [::chessboard::sqName $capSq] \
                piece [pieceName $victim] value $v]
        }
    }
    return $best
}


# The piece set, so the model cannot invent a piece that isn't there. Pawns are
# counted, not located - a full pawn list is noise a comment never needs.
proc ::facts::inventoryLine {fen color} {
    set pos [::chessboard::fromFen $fen]
    set board [dict get $pos board]
    set pieces {}
    set pawns 0
    for {set i 0} {$i < 64} {incr i} {
        set p [lindex $board $i]
        if {$p eq ""} continue
        if {[::chessboard::colorOf $p] ne $color} continue
        if {[string tolower $p] eq "p"} { incr pawns; continue }
        lappend pieces [list [valueOf $p] $i "[pieceName $p] on [::chessboard::sqName $i]"]
    }
    # king, queen, rooks, bishops, knights - the way a player would list them
    set pieces [lsort -command {apply {{a b} {
        set va [lindex $a 0]; set vb [lindex $b 0]
        if {$va != $vb} { return [expr {$vb - $va}] }
        return [expr {[lindex $a 1] - [lindex $b 1]}]
    }}} $pieces]
    set named {}
    foreach e $pieces { lappend named [lindex $e 2] }
    set pieces $named
    set s "[sideWord $color] has [join $pieces {, }]"
    if {$pawns == 1} {
        append s ", and one pawn"
    } elseif {$pawns > 1} {
        append s ", and $pawns pawns"
    } elseif {![llength $pieces]} {
        set s "[sideWord $color] has only the king"
    }
    return $s
}


# Who may still castle, so the text cannot invent a castling plan for a side
# that lost the right twenty moves ago.

# ---- rule-state facts ------------------------------------------------------
# Three things a comment can invent and cannot see: en passant, repetition and
# the fifty-move clock. All three are computed, never inferred.

# Is a legal en-passant capture available in this position? The ep square
# alone is not enough: after most double pushes no pawn can use it.
proc ::facts::epCaptureAvailable {fen} {
    set ep [lindex [split $fen] 3]
    if {$ep eq "" || $ep eq "-"} { return 0 }
    set out 0
    if {![catch {
        set pos [::chessboard::fromFen $fen]
        set to [::chessboard::sqIndex $ep]
        set board [dict get $pos board]
        if {[lindex $board $to] eq ""} {
            set side [dict get $pos side]
            foreach m [::chessboard::legalMoves $pos] {
                if {[string range $m 2 3] ne $ep} continue
                set from [::chessboard::sqIndex [string range $m 0 1]]
                set p [lindex $board $from]
                if {$p ne "" && [string tolower $p] eq "p" &&
                    [::chessboard::colorOf $p] eq $side} {
                    set out 1
                    break
                }
            }
        }
    }]} {}
    return $out
}

# A position signature: everything that makes two positions "the same" for
# repetition. The move counters are deliberately dropped, and so is an en
# passant square no pawn can use: two positions repeat only when the same en
# passant captures are available (FIDE 9.2), so a double push nobody can answer
# does not make a new position.
proc ::facts::sig {fen} {
    lassign [split $fen] board side castle ep
    if {![epCaptureAvailable $fen]} { set ep "-" }
    return "$board $side $castle $ep"
}

# Always stated, positive or negative: the absence of the line is what let the
# model invent rule states in the first place.
proc ::facts::epLine {fen} {
    set ep [lindex [split $fen] 3]
    if {$ep ne "" && $ep ne "-" && [epCaptureAvailable $fen]} {
        return "en passant: a pawn can be captured on $ep"
    }
    return "en passant: none available"
}

# Always stated, with the remainder, so the model can tell how far away it is.
# The halfmove field counts plies; a scoresheet counts moves, and one move is two
# plies, so only a completed pair is a move that has passed: at 99 plies 49 moves
# have passed and one more completes the fiftieth. The claim needs 100 plies.
proc ::facts::clockLine {fen} {
    set half [lindex [split $fen] 4]
    if {![string is integer -strict $half]} { set half 0 }
    if {$half >= 100} {
        return "fifty-move rule: fifty moves have passed since the last capture or pawn move, either side may claim a draw"
    }
    set moves [expr {$half / 2}]
    set left [expr {50 - $moves}]
    return "fifty-move rule: $moves of 50 moves have passed since the last capture or pawn move; $left more would allow a draw claim"
}

proc ::facts::repetitionLine {count} {
    if {$count eq ""} { return "repetition: not available for this position" }
    if {$count <= 1} { return "repetition: this position has not occurred before" }
    if {$count == 2} { return "repetition: this position has now occurred twice" }
    return "repetition: this position has occurred $count times, so a draw can be claimed"
}

# Repetition count for the position on the board, from the game's main line.
# Returns "" when the board is on a variation (the main line no longer matches)
# so the caller can say "not available" instead of guessing.
proc ::facts::repFromMainline {fen ply} {
    if {[llength [info commands sc_game]] == 0} { return "" }
    # sc_game UCI_mainLine returns a Tcl list whose first element is the whole
    # header ("position startpos moves" or "position fen <fen> moves") and whose
    # remaining elements are the moves. Splitting it as a string breaks that
    # first element into tokens, so ["moves"] was never found and the count was
    # always "not available".
    if {[catch { set ml [sc_game UCI_mainLine] }]} { return "" }
    if {![llength $ml]} { return "" }
    # A null move in the game re-emits a header in the middle of the list; the
    # replay below stops on it (makeMove rejects it) and reports "not available"
    # rather than counting plies that do not exist on the board.
    set header [lindex $ml 0]
    set moves [lrange $ml 1 end]
    if {[regexp {^position fen (.+) moves$} $header -> startFen]} {
        # played from a set-up board
    } elseif {$header eq "position startpos moves"} {
        set startFen {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1}
    } else {
        return ""
    }
    # The position after $ply plies can only be on the main line if the main
    # line is at least that long. Without this check the loop below stops at the
    # end of the line and a coincidental match there (a variation returning to
    # the same position, say) was counted as if the ply had been reached.
    if {$ply > [llength $moves]} { return "" }
    set pos [::chessboard::fromFen $startFen]
    set seen [dict create]
    dict incr seen [sig [::chessboard::toFen $pos]]
    for {set k 0} {$k < $ply} {incr k} {
        if {[catch { set pos [::chessboard::makeMove $pos [lindex $moves $k]] }]} { return "" }
        dict incr seen [sig [::chessboard::toFen $pos]]
    }
    if {[sig [::chessboard::toFen $pos]] ne [sig $fen]} { return "" }
    return [dict get $seen [sig $fen]]
}

proc ::facts::castlingLine {fen} {
    set rights [lindex [split $fen] 2]
    set w {} ; set b {}
    if {[string first "K" $rights] >= 0} { lappend w kingside }
    if {[string first "Q" $rights] >= 0} { lappend w queenside }
    if {[string first "k" $rights] >= 0} { lappend b kingside }
    if {[string first "q" $rights] >= 0} { lappend b queenside }
    # Always stated, in the negative when it applies: a fact that is absent
    # leaves the model free to invent the right, which is exactly what it did.
    set out {}
    foreach {who lst} [list White $w Black $b] {
        if {[llength $lst]} {
            lappend out "$who may still castle [join $lst { and }]"
        } else {
            lappend out "$who has no castling rights"
        }
    }
    return "castling: [join $out {; }]"
}

proc ::facts::materialLine {fen} {
    lassign [::chessboard::material [::chessboard::fromFen $fen]] w b
    if {$w == $b} { return "material is level" }
    set diff [expr {abs($w - $b)}]
    set who [expr {$w > $b ? "White" : "Black"}]
    # "Black is 8 pawns up" is arithmetic the reader reads as a bug when the
    # queen is simply gone, so name the pieces instead of the points.
    set behind [expr {$w > $b ? "Black" : "White"}]
    set board [dict get [::chessboard::fromFen $fen] board]
    # Naming only the trailing side's losses blames it for pieces the leader
    # has also traded ("Black has lost a queen" when White's queen is gone too
    # reads as a queen lost for nothing), so report the surplus it lost alone.
    array set onBoardW {q 0 r 0 b 0 n 0 p 0}
    array set onBoardB {q 0 r 0 b 0 n 0 p 0}
    foreach p $board {
        if {$p eq ""} continue
        set k [string tolower $p]
        if {![info exists onBoardW($k)]} continue
        if {[::chessboard::colorOf $p] eq "w"} {
            incr onBoardW($k)
        } else {
            incr onBoardB($k)
        }
    }
    set gone {}
    foreach {k n full} {q 1 queen r 2 rook b 2 bishop n 2 knight p 8 pawn} {
        # More than a full set of a type means a promotion, and then the other
        # side's deficit of that type proves nothing about a capture.
        if {($w > $b ? $onBoardW($k) : $onBoardB($k)) > $n} { continue }
        # missing = full set minus what is on the board, so the trailing side's
        # surplus loss for this type is what the leader still has.
        set short [expr {$w > $b ? $onBoardW($k) - $onBoardB($k)
                                 : $onBoardB($k) - $onBoardW($k)}]
        if {$short <= 0} continue
        if {$short == 1} {
            lappend gone "a $full"
        } else {
            lappend gone "$short ${full}s"
        }
    }
    set pts [expr {$diff == 1 ? "point" : "points"}]
    if {[llength $gone]} {
        # "is missing", not "has lost": a game may start from a set-up board, and
        # then the pieces were never on the board to be lost.
        return "material: $who is $diff $pts up, and $behind is missing [join [lrange $gone 0 1] { and }]"
    }
    return "material: $who is $diff $pts up"
}

proc ::facts::namesOf {list} {
    set out {}
    foreach e $list { lappend out "the [lindex $e 0] on [lindex $e 1]" }
    return $out
}


# What the engine's move achieves, in the same vocabulary - so the facts can
# say "better was Rc1, which defends the bishop" rather than naming a move.
proc ::facts::castleAfter {fen uci mover} {
    if {[catch { set after [::chessboard::makeMove [::chessboard::fromFen $fen] $uci] }]} { return 0 }
    # after the move it is the opponent's turn: pass it back to ask "can I castle?"
    set mine [::chessboard::fromFen [passTurn [::chessboard::toFen $after]]]
    set king [expr {$mover eq "w" ? "e1" : "e8"}]
    set short "$king[expr {$mover eq "w" ? "g1" : "g8"}]"
    set long  "$king[expr {$mover eq "w" ? "c1" : "c8"}]"
    foreach m [::chessboard::legalMoves $mine] {
        if {$m eq $short || $m eq $long} { return 1 }
    }
    return 0
}


# Pieces off their home squares: the cheap, checkable proxy for development.
proc ::facts::development {fen color} {
    set pos [::chessboard::fromFen $fen]
    set board [dict get $pos board]
    # a1 b1 c1 d1 f1 g1 h1 / a8 .. h8, minus the king's square (e1/e8)
    set home [expr {$color eq "w" ? {0 1 2 3 5 6 7} : {56 57 58 59 61 62 63}}]
    set n 0
    # a piece counts as developed once it has left a home square
    for {set i 0} {$i < 64} {incr i} {
        set p [lindex $board $i]
        if {$p eq ""} continue
        if {[::chessboard::colorOf $p] ne $color} continue
        set k [string tolower $p]
        if {$k ne "n" && $k ne "b" && $k ne "r" && $k ne "q"} continue
        if {[lsearch -exact $home $i] >= 0} continue
        incr n
    }
    return $n
}


# Legal-move count for a colour, as a rough activity score. For the side not to
# move the position is flipped with a null move; if that leaves the flipped side
# in check the count would only be check evasions, so it returns -1 (unknown).
proc ::facts::mobility {fen color} {
    # No `return` inside the catch body: Tcl swallows TCL_RETURN, and the proc
    # would answer -1 every time (this bit twice already in this file).
    set out -1
    if {[catch {
        set pos [::chessboard::fromFen $fen]
        if {[dict get $pos side] ne $color} {
            set pos [::chessboard::fromFen [passTurn $fen]]
            if {[::chessboard::inCheck $pos $color]} {
                set out -1
            } else {
                set out [llength [::chessboard::legalMoves $pos]]
            }
        } else {
            set out [llength [::chessboard::legalMoves $pos]]
        }
    } err]} {
        set out -1
    }
    return $out
}

# When material and the engine disagree about who is better, say so and say
# why: a two-pawn lead that the engine scores against you is development and
# king safety, and that is exactly the kind of thing a reader cannot see from
# the material count alone.
proc ::facts::materialEvalNote {m} {
    if {![dict exists $m eval_after_cp] || ![dict exists $m fen_after]} { return "" }
    set ea [dict get $m eval_after_cp]
    if {[catch { lassign [::chessboard::material [::chessboard::fromFen [dict get $m fen_after]]] w b }]} { return "" }
    set diff [expr {$w - $b}]
    if {$diff == 0 || $ea == 0} { return "" }
    # both expressed from White's side; opposite signs means a real disagreement
    if {(($diff > 0) && ($ea > 0)) || (($diff < 0) && ($ea < 0))} { return "" }
    if {abs($ea) < 100} { return "" }
    set matWho [expr {$diff > 0 ? "White" : "Black"}]
    set matAmt [expr {abs($diff)}]
    set evWho [expr {$ea > 0 ? "White" : "Black"}]
    set dw [development [dict get $m fen_after] w]
    set db [development [dict get $m fen_after] b]
    set why {}
    if {$dw != $db} {
        set ahead [expr {$dw > $db ? "White" : "Black"}]
        set gap [expr {abs($dw - $db)}]
        lappend why "$ahead has $gap more pieces developed"
    }
    # No castling clause: a king on g1 may have walked there after losing the
    # right to castle, and a FEN cannot tell the two apart.
    # Activity: the part development and castling do not cover.
    if {[dict exists $m fen_after]} {
        set mw [mobility [dict get $m fen_after] w]
        set mb [mobility [dict get $m fen_after] b]
        if {$mw >= 0 && $mb >= 0 && abs($mw - $mb) >= 5} {
            set ahead [expr {$mw > $mb ? "White" : "Black"}]
            lappend why "$ahead has [expr {abs($mw - $mb)}] more legal moves"
        }
    }
    # Material is counted in pawn units, but a five-point lead is a rook, not
    # five pawns; say points, as materialLine does.
    set pointWord [expr {$matAmt == 1 ? "point" : "points"}]
    set note "material says $matWho is $matAmt $pointWord up, yet the engine still has $evWho ahead"
    if {[llength $why] == 1} {
        append note " - [lindex $why 0]"
    } elseif {[llength $why] > 1} {
        append note " - [join [lrange $why 0 end-1] {, }], and [lindex $why end]"
    }
    return $note
}

# What the move played nets on its destination square: the piece it took, less
# what the opponent's best continuation takes back. Negative when the exchange
# loses material. ::chessboard::see answers "what can be won on this square by
# whoever is to move", starting with its cheapest attacker - which, after the
# move, is the opponent, and may be a different capture from the one played.
proc ::facts::captureNet {fen uci} {
    set net 0
    if {[catch {
        set before [::chessboard::fromFen $fen]
        set to [::chessboard::sqIndex [string range $uci 2 3]]
        set from [::chessboard::sqIndex [string range $uci 0 1]]
        set board [dict get $before board]
        set piece [lindex $board $from]
        set victim [lindex $board $to]
        set gained 0
        if {$victim ne ""} {
            set gained [valueOf $victim]
        } else {
            # the ep square is empty; only a pawn moving there captures
            if {$to == [dict get $before ep] && $piece ne "" &&
                [string tolower $piece] eq "p"} {
                set gained 1
            }
        }
        # A Chess960 castle is sent as the king onto its own rook, and
        # `makeMove` plays it as the castle it is: nothing is captured, and the
        # king ends on the g or c file of its own rank rather than on `to`.
        # Read as a capture this counted the castle as winning the rook (+5)
        # and asked `see` about the rook square the king never reached.
        set ownRook [expr {[dict get $before side] eq "w" ? "R" : "r"}]
        set castle [expr {[string tolower $piece] eq "k" && $victim eq $ownRook}]
        set seesq $to
        if {$castle} {
            set gained 0
            set kingSide [expr {[::chessboard::fileOf $to] > [::chessboard::fileOf $from]}]
            set seesq [expr {[::chessboard::rankOf $from] * 8 + ($kingSide ? 6 : 2)}]
        }
        # A promotion is material gained even though nothing was captured, and
        # SEE values the promoted piece when it is taken back. The pawn leaves
        # the board, the promoted piece arrives: count the difference.
        set promoted 0
        if {[string length $uci] > 4} {
            set promoted [expr {[valueOf [string index $uci 4]] - [valueOf p]}]
        }
        set after [::chessboard::makeMove $before $uci]
        set net [expr {$gained + $promoted - [::chessboard::see $after $seesq]}]
    }]} {}
    return $net
}

# What a move achieves, as a short list of phrases. Used for the engine's move
# ("better was X: it protects ... and develops ...") and, by difference, for the
# contrast with the move that was actually played.
proc ::facts::gainsOf {fen uci mover} {
    set them [other $mover]
    set before [::chessboard::fromFen $fen]
    if {[catch { set after [::chessboard::makeMove $before $uci] }]} { return {} }
    set fa [::chessboard::toFen $after]
    set d [describeMove $fen $uci]
    set out {}

    # What the arriving piece is worth where it lands: `see` answers what the
    # opponent wins on that square, starting with their cheapest attacker, and
    # the opponent is to move after the move.
    #
    # A gain has to survive the recapture. `hangingPieces` asks whether a target
    # is attacked and undefended, never whether the attacker is still there next
    # move, so a bishop taking on f3 reported the queen on d1 and the pawn on g2
    # as won - each undefended but for the king - and the prose called an even
    # exchange "a fork of the queen and the g2 pawn". White simply took the
    # bishop back. An attack by a piece that is itself lost on the square is not
    # a threat, and a capture that is taken back is a trade.
    set fromSq [dict get $d from]
    # Squares this move emptied: a castle moves a rook as well as the king, and
    # skipping only `from` read the vacated rook square as a piece the move had
    # saved ("it protects the rook on h1" after O-O, where h1 is empty).
    set vacated [vacatedSquares $fen $uci $mover]
    # The square the moved piece now stands on: for a Chess960 castle `to` is
    # the rook's square and the board there is empty, so the arrival check ran
    # on a square nothing had landed on.
    set toSq [dict get $d lands]
    set toIdx -1
    if {$toSq ne ""} { catch { set toIdx [::chessboard::sqIndex $toSq] } }
    set arrivedLost 0
    if {$toIdx >= 0} {
        set oppSees 0
        catch { set oppSees [::chessboard::see $after $toIdx] }
        if {$oppSees > 0} { set arrivedLost 1 }
    }

    set mineBefore [hangingPieces $fen $mover]
    set mineAfter [hangingPieces $fa $mover]
    set theirsBefore [hangingPieces $fen $them]
    set theirsAfter [hangingPieces $fa $them]

    # Material won by the capture that was played, not by whichever capture on
    # that square would be cheapest for a hypothetical mover.
    if {[dict get $d capture] ne ""} {
        set net [captureNet $fen $uci]
        if {$net >= 1} {
            lappend out "wins the [dict get $d capture] on [dict get $d capture_sq]"
        } elseif {$net == 0 && $arrivedLost && [dict get $d capture_value] >= 3} {
            # An even exchange, and that is all this proves. Zero net material
            # does not say WHICH pieces came off: in `Qxd5 Qxd5 Nxd5 Bxd5` the
            # queens cancel and a bishop is won for a knight, so naming the
            # capture and the arriving piece reported "trades the bishop on d5
            # for the queen". Unless the pieces left after the cancellation are
            # established, the square is the only thing the fact can state.
            lappend out "makes an even exchange on [dict get $d capture_sq]"
        }
    }

    # pieces of ours that stop being hangable
    foreach e $mineBefore {
        if {[lsearch -exact $vacated [lindex $e 1]] >= 0} continue
        if {[lsearch -exact $mineAfter $e] >= 0} continue
        set sq [::chessboard::sqIndex [lindex $e 1]]
        set stillAttacked 0
        foreach a [attackersOf $after $sq $them] {
            if {[legalCapture $after [lindex $a 2] $sq $them]} {
                set stillAttacked 1
                break
            }
        }
        if {$stillAttacked} {
            lappend out "protects the [lindex $e 0] on [lindex $e 1]"
        } else {
            lappend out "takes the pressure off the [lindex $e 0] on [lindex $e 1]"
        }
    }
    # the piece that moved is not "protected" by itself: it walked away
    set wasHanging [expr {[lsearch -exact $mineBefore [list [dict get $d piece] $fromSq]] >= 0}]
    set stillHanging [expr {[lsearch -exact $mineAfter [list [dict get $d piece] $toSq]] >= 0}]
    if {$wasHanging && !$stillHanging} {
        lappend out "moves the [dict get $d piece] out of danger"
    }

    # enemy pieces that become takeable or attacked
    set hits {}
    foreach e $theirsAfter {
        if {[lsearch -exact $theirsBefore $e] >= 0} continue
        lappend hits $e
    }
    if {[llength $hits]} {
        # A threat is something the opponent has to answer. An attack the
        # arriving piece makes is not one while that piece is lost where it
        # stands - the answer is to take it - so the target counts only when
        # some other piece of ours attacks it too, or the arrived piece survives.
        set real {}
        foreach e $hits {
            if {$arrivedLost && $toIdx >= 0 && [legalCapture $after $toIdx [::chessboard::sqIndex [lindex $e 1]] $mover]} {
                set also 0
                foreach a [attackersOf $after [::chessboard::sqIndex [lindex $e 1]] $mover] {
                    if {[lindex $a 2] == $toIdx} continue
                    if {[legalCapture $after [lindex $a 2] [::chessboard::sqIndex [lindex $e 1]] $mover]} {
                        set also 1
                        break
                    }
                }
                if {!$also} continue
            }
            lappend real $e
        }
        if {[llength $real]} { lappend out "threatens [join [namesOf $real] { and }]" }
    }

    if {[dict get $d develops]} { lappend out "develops a piece" }
    # Only with the right still on the board: the legality test alone has been
    # wrong in the wild, and a false "can castle" is what the reader noticed.
    set rights [lindex [split $fen] 2]
    set hasRight [expr {$mover eq "w" ? ([string first "K" $rights] >= 0 || [string first "Q" $rights] >= 0) : ([string first "k" $rights] >= 0 || [string first "q" $rights] >= 0)}]
    if {$hasRight && ![dict get $d castle] && [castleAfter $fen $uci $mover]} {
        lappend out "lets [sideWord $mover] castle next move"
    }
    if {[dict get $d mate]} {
        lappend out "is checkmate"
        return $out
    }

    set allowsMate [mateInOne $fa]
    if {$allowsMate eq ""} {
        set mt [mateInOne [passTurn $fa]]
        if {$mt ne ""} {
            set san [lindex $mt 1]
            lappend out [expr {$san ne "" ? "threatens mate with $san" : "threatens mate"}]
        }
    }
    return $out
}

# Legal destinations per square for one side's bishops, rooks and queens.
# Claims like "this frees the bishop" are checkable against this map: a piece
# that was boxed in and now has moves was genuinely freed; a piece that gains
# one square beside the pawn that stepped aside was not.
proc ::facts::sliderMap {fen color} {
    set stm [lindex [split $fen] 1]
    if {$stm ne $color} { set fen [::facts::passTurn $fen] }
    if {[catch { set pos [::chessboard::fromFen $fen] }]} { return {} }
    set board [dict get $pos board]
    array set cnt {}
    for {set i 0} {$i < 64} {incr i} {
        set p [lindex $board $i]
        if {$p eq ""} continue
        if {[::chessboard::colorOf $p] ne $color} continue
        set k [string tolower $p]
        if {$k ne "b" && $k ne "r" && $k ne "q"} continue
        set cnt($i) 0
    }
    if {[catch {
        foreach m [::chessboard::legalMoves $pos] {
            set f [::chessboard::sqIndex [string range $m 0 1]]
            if {[info exists cnt($f)]} { incr cnt($f) }
        }
    }]} { return {} }
    array get cnt
}

# Pieces of the mover's that the move genuinely frees: boxed in before, with
# real scope after. The piece that moved is not counted - it freed itself.
proc ::facts::freedPieces {fen uci mover} {
    set d [::facts::describeMove $fen $uci]
    set fromSq [::chessboard::sqIndex [dict get $d from]]
    set before [::facts::sliderMap $fen $mover]
    if {![llength $before]} { return {} }
    if {[catch { set after [::chessboard::makeMove [::chessboard::fromFen $fen] $uci] }]} { return {} }
    set fa [::facts::passTurn [::chessboard::toFen $after]]
    set amap [::facts::sliderMap $fa $mover]
    if {![llength $amap]} { return {} }
    array set a $amap
    array set b $before
    set out {}
    foreach {sq n} $before {
        if {$sq == $fromSq} continue
        if {![info exists a($sq)]} continue
        set gain [expr {$a($sq) - $n}]
        if {($n == 0 && $a($sq) >= 3) || ($gain >= 5 && $a($sq) >= 5)} {
            set name [::facts::pieceOn $fen $sq]
            if {$name ne ""} { lappend out "the $name" }
        }
    }
    return $out
}

# `sq` is a board index, as produced by sliderMap.
proc ::facts::pieceOn {fen sq} {
    if {[catch { set pos [::chessboard::fromFen $fen] }]} { return "" }
    set p [lindex [dict get $pos board] $sq]
    if {$p eq ""} { return "" }
    return "[::facts::pieceName $p] on [::chessboard::sqName $sq]"
}

# ---- the motif block -------------------------------------------------------

proc ::facts::motifLines {m} {
    set fb [dict get $m fen_before]
    set played [dict get $m played]
    set mover [expr {[dict get $m side] eq "white" ? "w" : "b"}]
    set them [other $mover]
    set lines {}

    set p [describeMove $fb $played]
    set after [::chessboard::makeMove [::chessboard::fromFen $fb] $played]

    # A mating move needs no other explanation, and the motif pass below would
    # report the mated king as an attacked piece and a fresh "mate threat".
    if {[dict get $p mate]} {
        lappend lines "it is checkmate"
        return $lines
    }
    if {[dict get $p develops]} { lappend lines "it develops a minor piece" }

    # what the moved piece hits from its new square. `lands` is that square: a
    # Chess960 castle's `to` is the rook's square, and the board there is empty
    # once the castle is played, so reading `to` here found no piece at all and
    # the castled king's attacks were never scanned.
    set to [::chessboard::sqIndex [dict get $p lands]]
    set hits {}
    set board [dict get $after board]
    for {set i 0} {$i < 64} {incr i} {
        set q [lindex $board $i]
        if {$q eq ""} continue
        if {[::chessboard::colorOf $q] ne $them} continue
        if {![attacksFrom $after $to $i]} continue
        # A piece can land on a square where it is pinned; it still attacks
        # geometrically, but it cannot take. The king is the exception: the
        # check itself is legal and is reported as a check.
        if {[string tolower $q] ne "k" &&
            ![legalCapture $after $to $i $mover]} continue
        set defended [expr {[llength [attackersOf $after $i $them]] > 0}]
        if {[string tolower $q] eq "k" || [valueOf $q] > [valueOf [lindex $board $to]] || !$defended} {
            lappend hits [list [pieceName $q] [::chessboard::sqName $i]]
        }
    }
    # A fork is a threat only while the forking piece is still there: an attack
    # from a piece the opponent takes back wins nothing, and this vocabulary is
    # what the punishment fact reads. The filter is the one gainsOf applies - a
    # target counts only when another piece of ours attacks it, or the arrived
    # piece survives.
    set arrivedLost 0
    if {$to >= 0} {
        set oppSees 0
        catch { set oppSees [::chessboard::see $after $to] }
        if {$oppSees > 0} { set arrivedLost 1 }
    }
    # Every square the moved piece attacks, whether or not the target survives
    # the filter below. A rejected target is attacked only by a piece that is
    # itself lost, so it is not a threat - and the newThreats loop further down
    # must not re-report it as one, which is what happened while this list was
    # built from the filtered hits: Bxf3 was taken back, so the attack won
    # nothing, and "it now threatens the queen on d1 and the pawn on g2" was
    # emitted from the hanging-piece difference instead. A target hit by some
    # other piece is not in this list and is still reported there.
    set hitSquares {}
    foreach h $hits { lappend hitSquares [lindex $h 1] }
    if {$arrivedLost && [llength $hits]} {
        set real {}
        foreach h $hits {
            set tsq [::chessboard::sqIndex [lindex $h 1]]
            set also 0
            foreach a [attackersOf $after $tsq $mover] {
                if {[lindex $a 2] == $to} continue
                if {[legalCapture $after [lindex $a 2] $tsq $mover]} { set also 1 ; break }
            }
            if {$also} { lappend real $h }
        }
        set hits $real
    }
    if {[llength $hits] >= 2} {
        lappend lines "it attacks [join [namesOf $hits] { and }] at the same time - a fork"
    } elseif {[llength $hits] == 1 && [dict get $p check]} {
        lappend lines "it attacks [lindex [namesOf $hits] 0] while giving check"
    } elseif {[llength $hits] == 1} {
        lappend lines "it attacks [lindex [namesOf $hits] 0]"
    }

    # hanging before vs after, for both sides
    set mineBefore [hangingPieces $fb $mover]
    set mineAfter [hangingPieces [::chessboard::toFen $after] $mover]
    set theirsBefore [hangingPieces $fb $them]
    set theirsAfter [hangingPieces [::chessboard::toFen $after] $them]

    # The piece that moved is special: it did not "save" itself by leaving a
    # square, and it is not "left hanging" on a square it never stood on. A
    # castle empties two squares - the king's and the rook's - so the difference
    # below skips every square this move vacated, not just `from`: h1 was empty
    # after O-O and the line still claimed the move protected the rook there.
    set fromSq [dict get $p from]
    set toSq [dict get $p lands]
    set vacated [vacatedSquares $fb $played $mover]
    set wasHangingAtFrom [expr {[lsearch -exact $mineBefore [list [dict get $p piece] $fromSq]] >= 0}]
    set isHangingAtTo [expr {[lsearch -exact $mineAfter [list [dict get $p piece] $toSq]] >= 0}]
    set newHangs {}
    foreach e $mineAfter {
        if {[lindex $e 1] eq $toSq} continue
        if {[lsearch -exact $mineBefore $e] < 0} { lappend newHangs $e }
    }
    set newSaves {}
    foreach e $mineBefore {
        if {[lsearch -exact $vacated [lindex $e 1]] >= 0} continue
        if {[lsearch -exact $mineAfter $e] < 0} { lappend newSaves $e }
    }
    if {$wasHangingAtFrom && !$isHangingAtTo} {
        set escapes [list [list [dict get $p piece] $fromSq]]
    } else {
        set escapes {}
    }
    # A piece that took something of equal or greater value is not "left
    # hanging" when the recapture only trades it back.
    set net [captureNet $fb $played]
    if {$isHangingAtTo && !$wasHangingAtFrom && $net < 0} {
        lappend newHangs [list [dict get $p piece] $toSq]
    }
    set newThreats {}
    foreach e $theirsAfter {
        if {[lsearch -exact $theirsBefore $e] >= 0} continue
        # already reported as a fork/attack target above
        if {[lsearch -exact $hitSquares [lindex $e 1]] >= 0} continue
        lappend newThreats $e
    }

    if {[llength $newHangs]} {
        lappend lines "it leaves [join [namesOf $newHangs] { and }] hanging"
    }
    foreach e $escapes {
        lassign $e epiece esq
        lappend lines "it moves the $epiece on $esq out of danger"
    }
    if {[llength $newSaves]} {
        set afterPos [::chessboard::fromFen [::chessboard::toFen $after]]
        set stillHit 0
        foreach e $newSaves {
            set sq [::chessboard::sqIndex [lindex $e 1]]
            foreach a [attackersOf $afterPos $sq $them] {
                if {[legalCapture $afterPos [lindex $a 2] $sq $them]} {
                    set stillHit 1
                    break
                }
            }
            if {$stillHit} break
        }
        if {$stillHit} {
            lappend lines "it protects [join [namesOf $newSaves] { and }]"
        } else {
            lappend lines "it takes the pressure off [join [namesOf $newSaves] { and }]"
        }
    }
    if {[llength $newThreats]} {
        lappend lines "it now threatens [join [namesOf $newThreats] { and }]"
    }

    # mate motifs
    set fa [::chessboard::toFen $after]
    set allowsMate [mateInOne $fa]
    if {$allowsMate ne ""} {
        set san [lindex $allowsMate 1]
        if {$san ne ""} {
            lappend lines "the opponent can now mate in one with $san"
        } else {
            lappend lines "the opponent can now mate in one"
        }
    }
    set theyThreatened [mateInOne [passTurn $fb]]
    if {$theyThreatened ne "" && $allowsMate eq ""} {
        lappend lines "it stops the opponent's mate threat"
    }
    # A move that is already mate does not also "create a mate threat".
    set mateThreat [expr {[dict get $p mate] ? "" : [mateInOne [passTurn $fa]]}]
    if {$mateThreat ne ""} {
        set san [lindex $mateThreat 1]
        if {$san ne ""} {
            lappend lines "it creates a mate threat with $san"
        } else {
            lappend lines "it creates a mate threat"
        }
    }
    return $lines
}



# The one thing that best explains a move, from the board alone. Deliberately
# conservative: only claims we can prove without deep search.

# "the bishop takes the knight on f6" / "the rook moves from f1 to e1".
# `gerund` gives "taking"/"moving" for sentences that already have a subject.
proc ::facts::movePhrase {d {gerund 0}} {
    if {[dict get $d castle]} { return "the king castles" }
    set piece [dict get $d piece]
    set verb [expr {$gerund ? "taking" : "takes"}]
    if {[dict get $d capture] ne ""} {
        return "the $piece $verb the [dict get $d capture] on [dict get $d capture_sq]"
    }
    if {$gerund} { return "the $piece moving from [dict get $d from] to [dict get $d to]" }
    return "the $piece moves from [dict get $d from] to [dict get $d to]"
}

proc ::facts::moveWhy {m} {
    set fb [dict get $m fen_before]
    set fa [expr {[dict exists $m fen_after] ? [dict get $m fen_after] : ""}]
    if {$fa eq ""} {
        if {[catch { set fa [::chessboard::toFen [::chessboard::makeMove [::chessboard::fromFen $fb] [dict get $m played]]] }]} {
            return ""
        }
    }
    set d [describeMove $fb [dict get $m played]]
    if {[dict get $d mate]} { return "it is checkmate" }
    # A trade that gives back what the move took is not "left for the opponent":
    # only a negative net makes the destination square a mistake.
    set net [captureNet $fb [dict get $m played]]
    # what the side to move can win now that the move is on the board
    set t [biggestTarget $fa]
    if {$t ne "" && [dict get $t value] >= 3} {
        if {[dict get $t square] ne [dict get $d to] || $net < 0} {
            return "it leaves the [dict get $t piece] on [dict get $t capture_sq] for the opponent to take"
        }
    }
    set mover [expr {[dict get $d side] eq "White" ? "w" : "b"}]
    set mine [hangingPieces $fa $mover]
    foreach e $mine {
        if {[lindex $e 1] eq [dict get $d to] && $net < 0} {
            return "it puts the [lindex $e 0] on [lindex $e 1] where it can be taken"
        }
    }
    # A rook steps off a file, and the opponent is massed there: the move has
    # given that file up, and that is the consequence on the board. Without the
    # fact a model invents the relation it cannot see - a real review said a rook
    # "walks onto the open file where White's rooks already sit" about 22...Rce8,
    # while White's rooks stood on the c-file the rook had just left.
    set fromSq [dict get $d from]
    set toSq [dict get $d to]
    set fromFile [string index $fromSq 0]
    if {$fromFile ne "" && $fromFile ne [string index $toSq 0]} {
        set letter ""
        catch {
            set board [dict get [::chessboard::fromFen $fb] board]
            set letter [string tolower [lindex $board [::chessboard::sqIndex $fromSq]]]
        }
        if {$letter in {r q}} {
            lassign [heavyPiecesOn $fa [other $mover] $fromFile] rooks queens
            if {$rooks + $queens >= 2} {
                set what {}
                if {$rooks == 1} {
                    lappend what "a rook"
                } elseif {$rooks == 2} {
                    lappend what "two rooks"
                } elseif {$rooks > 2} {
                    lappend what "$rooks rooks"
                }
                if {$queens} { lappend what "the queen" }
                return "it leaves the $fromFile-file, where [sideWord [other $mover]] has [join $what { and }]"
            }
        }
    }
    return ""
}

# How many rooks and queens a side has on one file - the measure of whether a
# piece leaving that file left anything behind.
proc ::facts::heavyPiecesOn {fen color file} {
    set board [dict get [::chessboard::fromFen $fen] board]
    set rooks 0
    set queens 0
    for {set i 0} {$i < 64} {incr i} {
        set p [lindex $board $i]
        if {$p eq "" || [::chessboard::colorOf $p] ne $color} continue
        if {[string index [::chessboard::sqName $i] 0] ne $file} continue
        switch -- [string tolower $p] {
            r { incr rooks }
            q { incr queens }
        }
    }
    return [list $rooks $queens]
}

# ---- engine lines, as a scoresheet writes them ------------------------------
# Engine lines arrive as UCI ("e7e5 g1f3"). The block is read by a model told to
# narrate in words and by a human reading the scoresheet beside the game, so a
# line in it is converted to SAN when scid can do it, and numbered the way a
# scoresheet numbers it. Only what is printed changes: every position, capture,
# hanging piece and count below still works from UCI.

# Convert a whole line from the position it starts in. One call, not one per
# move: the second move is only legal after the first, so a per-move call would
# ask for the SAN of a move that is not on that board.
# tclsh has no sc_pos. There the line keeps the engine's notation rather than
# becoming empty, and a conversion that loses or invents a move is treated the
# same way: a wrong line is worse than a foreign notation.
proc ::facts::sanLine {fen moves} {
    if {![llength $moves]} { return {} }
    if {[llength [info commands sc_pos]]} {
        set out {}
        catch { set out [sc_pos coordToSAN $fen $moves] }
        if {[llength $out] == [llength $moves]} {
            # sc_pos coordToSAN writes the scoresheet's numbering with each move
            # ("1.Nf3", "1...e5"). sanLine is the bare move: the caller owns the
            # number, and a setup position's fullmove is not the converter's
            # count from the game's first move.
            set bare {}
            foreach token $out {
                regsub {^[0-9]+\.+} $token "" token
                lappend bare $token
            }
            return $bare
        }
    }
    return $moves
}

# The SAN of one move, or "" when it cannot be built. sanLine answers a whole
# line and falls back to the engine's notation, which is right for a line the
# reader may compare with an engine window; it is useless as a NAME, because
# "c4d3" is not a move anyone can find on a scoresheet. This answers only a
# conversion that actually happened: one token, and not the coordinate token
# handed back unchanged.
proc ::facts::sanOf {fen uci} {
    if {$uci eq "" || ![llength [info commands sc_pos]]} { return "" }
    set out {}
    catch { set out [sc_pos coordToSAN $fen [list $uci]] }
    if {[llength $out] != 1} { return "" }
    set token [lindex $out 0]
    regsub {^[0-9]+\.+} $token "" token
    if {$token eq ""} { return "" }
    if {[regexp {^[a-h][1-8][a-h][1-8][qrbn]?$} $token]} { return "" }
    return $token
}

# The annotation of the move a record is about: the SAN the pass stored, else
# the move converted from its own position, else "". A move the reader knows
# from the scoresheet is named by that notation; only when neither source can
# produce it does a fact fall back to describing the piece and its squares.
proc ::facts::moveSan {m} {
    if {[dict exists $m san] && [dict get $m san] ne ""} { return [dict get $m san] }
    if {[dict exists $m played] && [dict exists $m fen_before]} {
        return [sanOf [dict get $m fen_before] [dict get $m played]]
    }
    return ""
}

# "30...e5" for the move played from `fen`: the annotation as a scoresheet
# writes it. The FEN's own fullmove number and side decide the number, because
# a game set up at move 30 is not a game whose first ply is 1 - the ply is a
# count from the game's first move and is only the fallback for a FEN with no
# usable fullmove, the same rule ::facts::numberedFor follows.
proc ::facts::annotated {fen ply san} {
    if {$san eq ""} { return "" }
    set start [::facts::fenStart $fen]
    if {[llength $start]} {
        lassign $start number side
        return [expr {$side eq "w" ? "$number.$san" : "$number...$san"}]
    }
    if {![string is integer -strict $ply] || $ply < 1} { return $san }
    set mv [expr {($ply + 1) / 2}]
    return [expr {$ply % 2 ? "$mv.$san" : "$mv...$san"}]
}

# "12... Nxd6 13. Nxd6 Qa5": every move carries its number, because a line
# starts mid-game and a reader has nothing else to place it by. startPly is
# one-based and odd for White to move, so the number is the review's own ply and
# not a count that restarts at 1 for every line. With no ply the moves are SAN
# but unnumbered: a wrong number is worse than none.
proc ::facts::numberedLine {startPly moves} {
    if {![string is integer -strict $startPly] || $startPly < 1} {
        return [join $moves { }]
    }
    set out {}
    set ply $startPly
    foreach one $moves {
        if {$ply % 2} {
            lappend out "[expr {($ply + 1) / 2}]."
        } else {
            lappend out "[expr {$ply / 2}]..."
        }
        lappend out $one
        incr ply
    }
    return [join $out { }]
}

# The number and side a FEN starts on. A game set up at move 30 carries its own
# fullmove number; a count from the game's first ply would call its first move
# 1. {} when the FEN has no usable fullmove.
proc ::facts::fenStart {fen} {
    set parts [split [string trim $fen]]
    set side [lindex $parts 1]
    set number 0
    catch { set number [lindex $parts 5] }
    if {![string is integer -strict $number] || $number < 1} { return {} }
    if {$side ne "w" && $side ne "b"} { set side w }
    return [list $number $side]
}

# Number moves from the position they are played from: "30. Nf3 30... Nc6"
# for a set-up game, not a restart at 1. `startPly` is only the fallback for a
# FEN that has no fullmove number.
proc ::facts::numberedFor {fen moves {startPly 0}} {
    set start [::facts::fenStart $fen]
    if {![llength $start]} { return [::facts::numberedLine $startPly $moves] }
    lassign $start number side
    set out {}
    set white [expr {$side eq "w"}]
    foreach one $moves {
        if {$white} {
            lappend out "$number."
            set white 0
        } else {
            lappend out "$number..."
            set white 1
            incr number
        }
        lappend out $one
    }
    return [join $out { }]
}

# The FEN after `move` is played from `fen`, or "" when the move is not on that
# board. A line's second move is numbered from this position, not from the game.
proc ::facts::afterMoveFen {fen move} {
    if {$move eq ""} { return "" }
    set out ""
    catch {
        set pos [::chessboard::fromFen $fen]
        set out [::chessboard::toFen [::chessboard::makeMove $pos $move]]
    }
    return $out
}

# A line as one fact-friendly string. It carries the whole line it is given: how
# much of it a fact prints is that fact's decision. A mate score is the '#' SAN
# carries, so it survives the flattening.
proc ::facts::lineText {fen moves {startPly 0}} {
    return [numberedFor $fen [sanLine $fen $moves] $startPly]
}

# True when a line, played from the position it starts in, ends in mate. The
# notation cannot answer this - a UCI line carries no '#' - so the board does.
proc ::facts::mateAtEnd {fen moves} {
    if {![llength $moves]} { return 0 }
    set pos [::chessboard::fromFen $fen]
    foreach m $moves {
        if {[lsearch -exact [::chessboard::legalMoves $pos] $m] < 0} { return 0 }
        set pos [::chessboard::makeMove $pos $m]
    }
    set them [dict get $pos side]
    return [expr {[::chessboard::inCheck $pos $them] && [llength [::chessboard::legalMoves $pos]] == 0}]
}

# One line about a move for the phase paragraph: what it was, how it was
# judged, and (when it was bad) what the engine wanted instead.
proc ::facts::phaseMoveLine {m {opts ""}} {
    set noclass [expr {[lsearch -exact $opts "-noclass"] >= 0}]
    set d [describeMove [dict get $m fen_before] [dict get $m played]]
    set ply [dict get $m ply]
    # A move that was played is named by its annotation, the way the scoresheet
    # in front of the reader names it. The narrative - "the pawn moves from b2
    # to b3" - is longer than "9.b3" and reads as a description of the game
    # rather than as an index entry. Describing the piece and its squares is the
    # fallback for a position the board cannot convert, not the default.
    set san [annotated [dict get $m fen_before] $ply [moveSan $m]]
    if {$san ne ""} {
        set what $san
    } else {
        set what [movePhrase $d]
        if {[dict get $d check]} { append what " with check" }
        if {[dict get $d promo]} { append what " and promotes" }
    }
    set cls [dict get $m classification]
    # An annotation already carries the move number and the side it belongs to -
    # 20...a5 is Black's twentieth move - so a "move 20, Black:" in front of it
    # says both twice, and the notes opened with it. The prefix survives only on
    # the fallback, where $what is a description and nothing in it numbers the
    # move or names the side making it.
    if {$san ne ""} {
        set line $what
    } else {
        set line "move [expr {($ply + 1) / 2}], [dict get $d side]: $what"
    }

    # Every listed move says what it is, in the one place that reads the same
    # for every verdict: right after the move. A line that only recites the move
    # and what it did - "13.Qh5, and it threatens the pawn on e5" - reads
    # identically whether the move is being praised or condemned, and sits in a
    # list whose neighbours are errors. The label is the reader's only way to
    # tell which of those it is.
    if {!$noclass && ([lsearch -exact {inaccuracy mistake miss blunder} $cls] >= 0
            || [lsearch -exact {great brilliant} $cls] >= 0)} {
        append line " ($cls)"
    }

    set why [moveWhy $m]
    if {$why ne ""} { append line ", and $why" }

    if {[lsearch -exact {inaccuracy mistake miss blunder} $cls] >= 0} {
        set bs [expr {[dict exists $m best_san] ? [dict get $m best_san] : ""}]
        set bu [expr {[dict exists $m best_uci] ? [dict get $m best_uci] : ""}]
        set mover [expr {[dict get $d side] eq "White" ? "w" : "b"}]
        set bg [expr {$bu ne "" ? [gainsOf [dict get $m fen_before] $bu $mover] : {}}]
        set pg [gainsOf [dict get $m fen_before] [dict get $m played] $mover]
        set bg [lrange $bg 0 2]
        # The reason the engine's move is better is what it does that the play
        # did not. Shared gains are acknowledged ("also") so a reader is not
        # told that only one move protects the pawn when both do.
        set shared {}
        set extras {}
        foreach g $bg { if {[lsearch -exact $pg $g] >= 0} { lappend shared $g } else { lappend extras $g } }
        set phrase ""
        if {[llength $shared] && [llength $extras]} {
            append phrase ": it also [join $shared { and }], and unlike the move played it [join $extras { and }]"
        } elseif {[llength $extras]} {
            append phrase ": it [join $extras {, }]"
        } elseif {[llength $shared]} {
            # Every gain the engine's move has, the move played has too - which
            # makes none of them the reason it was preferred. Said on the line,
            # because FACTS is what the model may assert, and a cost both moves
            # share is not a cost of the one that was played.
            append phrase " (it [join $shared { and }], but the move played does the same)"
        }
        if {$bs ne ""} {
            append line ". Better was $bs$phrase"
        } elseif {$phrase ne ""} {
            append line ". Better was the engine's move$phrase"
        }
        # No engine line here. This is the one-line index the summary and the
        # phase blocks are built from, and a line cut to five plies is exactly
        # what let a model build on a position the line had already left. The
        # full lines live in the move's own section, so this points at it by
        # name rather than describing it.
        append line " (see \[facts error [::facts::errorLabel $m]\])"
    } elseif {[lsearch -exact {great brilliant} $cls] >= 0} {
        # A move that gets into a phase list without a label has to say what it
        # won, or the list is a bare recital of moves the prompt forbids naming.
        set mover [expr {[dict get $d side] eq "White" ? "w" : "b"}]
        set playedGains [gainsOf [dict get $m fen_before] [dict get $m played] $mover]
        # A gain the engine's own move has too says nothing about this one.
        set bu [expr {[dict exists $m best_uci] ? [dict get $m best_uci] : ""}]
        set others {}
        if {$bu ne "" && $bu ne [dict get $m played]} {
            catch { set others [gainsOf [dict get $m fen_before] $bu $mover] }
        }
        set pg {}
        foreach g $playedGains {
            if {[lsearch -exact $others $g] < 0} { lappend pg $g }
        }
        if {[llength $pg]} {
            append line ", and it [join [lrange $pg 0 2] {, }]"
        }
    }
    return $line
}

# White's win chance at a stored score, on the same curve the accuracy figures
# and the move labels use: one definition of "win chance" for the whole review.
# A score that is absent or not a number has no win chance to state, and a mate
# score is the end of the curve, so the callers skip the line rather than
# printing a number nobody measured.
proc ::facts::winPct {m key} {
    if {![dict exists $m $key]} { return "" }
    set v [dict get $m $key]
    if {$v eq ""} { return "" }
    if {![string is double -strict $v]} { return "" }
    # A mate is the end of the curve, not a point on it: mate scores are stored as
    # +/- (100000 - 100 * distance), and the curve would read them as a win chance
    # of 100% or 0% - a number nobody measured, on a line the score table already
    # calls "mate". The threshold is the move labels' own: a tablebase win
    # reported as 9165 centipawns is a score on the curve, not a mate.
    if {abs($v) >= 90000} { return "" }
    if {[llength [info commands ::accuracy::winPercent]] == 0} { return "" }
    return [::accuracy::winPercent $v]
}

# The severity of a move in the terms a reader can act on: White's win chance
# before it, and after it, with the move named both times. Centipawns alone
# overstate a loss in a won position and understate one in a level position, so
# the number the coach reasons with is the win chance, not the score.
proc ::facts::winChanceChange {m} {
    set b [winPct $m eval_before_white]
    set a [winPct $m eval_after_white]
    if {$b eq "" || $a eq ""} { return "" }
    set side [expr {[dict exists $m side] ? [string totitle [dict get $m side]] : ""}]
    set san [expr {[dict exists $m san] ? [dict get $m san] : ""}]
    if {$side eq "" || $san eq ""} { return "" }
    set num 0
    if {[dict exists $m ply] && [string is integer -strict [dict get $m ply]]} {
        set num [expr {([dict get $m ply] + 1) / 2}]
    }
    set whose [expr {$num > 0 ? "$side's [ordinal $num] move" : "$side's move"}]
    return [format "White's win chance before %s: %.0f%%. After %s: %.0f%%." \
        $whose $b $san $a]
}

# The same statement for the move the engine preferred: what the mover would
# have kept. The position's own score before the move is that figure, because a
# root search scores the best move as the position stands.
proc ::facts::winChanceBetter {m} {
    set b [winPct $m eval_before_white]
    if {$b eq ""} { return "" }
    set san [expr {[dict exists $m best_san] ? [dict get $m best_san] : ""}]
    if {$san eq ""} { return "" }
    return [format "White's win chance after %s would be %.0f%%." $san $b]
}

# What a move is called where two sections could share a number: White's 17th
# and Black's 17th are different moves, and a section headed only "move 17"
# sends a question to the wrong one.
proc ::facts::errorLabel {m} {
    set side ""
    catch { if {[dict exists $m side]} { set side [string totitle [dict get $m side]] } }
    set num 0
    if {[dict exists $m ply] && [string is integer -strict [dict get $m ply]]} {
        set num [expr {([dict get $m ply] + 1) / 2}]
    }
    if {$side eq ""} { return "move $num" }
    return "move $num, $side"
}

# The ordinal a move number needs in a sentence ("14th"), so the facts read as
# prose rather than as a move list with a suffix glued on.
proc ::facts::ordinal {n} {
    set n [expr {abs($n)}]
    set last [expr {$n % 10}]
    set last2 [expr {$n % 100}]
    if {$last2 >= 11 && $last2 <= 13} { return "${n}th" }
    switch -- $last {
        1 { return "${n}st" }
        2 { return "${n}nd" }
        3 { return "${n}rd" }
    }
    return "${n}th"
}

# The reply that punished a move, named by its annotation, and only what it does
# on the position it reaches. The caller stores the engine's continuation as
# punish_pv; no fact prints it, because a line is a recitation of moves the
# reader already has, and a model handed one narrates it instead of stating the
# consequence. "" when there is no punishment to name.
proc ::facts::punishmentLine {m} {
    if {![dict exists $m punish_pv]} { return "" }
    set pv [dict get $m punish_pv]
    if {![llength $pv]} { return "" }
    set fa [afterMoveFen [dict get $m fen_before] [dict get $m played]]
    if {$fa eq ""} { return "" }
    set first [lindex $pv 0]
    # A punishment is a move the position can play. describeMove updates a board
    # without asking whether the move is legal, so an engine line that does not
    # belong to the position would still be named by the descriptive fallback.
    # `playable` also accepts the Chess960 castling reply the engine sends, which
    # legalMoves never lists.
    set legal 0
    catch {
        set legal [::facts::playable [::chessboard::fromFen $fa] $first]
    }
    if {!$legal} { return "" }
    set ply 0
    if {[dict exists $m ply] && [string is integer -strict [dict get $m ply]]} {
        set ply [dict get $m ply]
    }
    set name ""
    catch { set name [annotated $fa [expr {$ply > 0 ? $ply + 1 : 0}] [sanOf $fa $first]] }
    if {$name eq ""} {
        catch { set name [movePhrase [describeMove $fa $first]] }
    }
    # An engine line the position cannot follow names no punishment: better to
    # print nothing than a line that is not the board's.
    if {$name eq ""} { return "" }
    # What the punishment does, read off the board it reaches: the pieces it
    # attacks, what it leaves hanging, whether it mates. motifLines is the same
    # measured vocabulary a move's own block uses, and it never narrates a
    # continuation.
    set what {}
    set stm [lindex [split $fa] 1]
    catch {
        set what [motifLines [dict create fen_before $fa played $first \
            side [expr {$stm eq "w" ? "white" : "black"}] classification best]]
    }
    set line "the punishment: $name"
    # Whether the game played the punishment, when the caller knows. A line the
    # game did not follow is hypothetical, and the prose may say so only if the
    # fact does: a note told the reader "Black follows with the bishop to g5"
    # when the game had played 46...Kd3 and g5 was the engine's answer. A
    # caller that does not say (a comment written outside a review) keeps the
    # plain line, which names no claim either way.
    set played ""
    catch { set played [dict get $m punish_played] }
    if {$played eq "0"} {
        set line "the punishment, which the game did not play: $name"
        set reply ""
        catch { set reply [dict get $m punish_game_reply] }
        if {$reply ne ""} { append line ", where the game played $reply" }
    }
    if {[llength $what]} {
        append line " - [join [lrange $what 0 1] {; }]"
    }
    return $line
}

proc ::facts::forMove {m} {
    set lines {}
    set played [dict get $m played]
    set best [expr {[dict exists $m best_uci] ? [dict get $m best_uci] : ""}]
    set fb [dict get $m fen_before]
    # The position after the move is a function of the position before it, so a
    # caller that has only the game can leave it out.
    set fa [expr {[dict exists $m fen_after] ? [dict get $m fen_after]
        : [::chessboard::toFen [::chessboard::makeMove [::chessboard::fromFen $fb] $played]]}]
    # Downstream helpers ask for the position after the move; give it to them
    # whether the caller passed it or we derived it.
    dict set m fen_after $fa

    set p [describeMove $fb $played]
    # The move played is named by its annotation, the way the scoresheet names
    # it: "played: White's 9.b3". The narrative - "White's pawn moves from b2 to
    # b3" - is longer, and it is what the model copied into the prose.
    set psan [annotated $fb [expr {[dict exists $m ply] ? [dict get $m ply] : 0}] [moveSan $m]]
    if {$psan ne ""} {
        lappend lines "played: [dict get $p side]'s $psan"
    } else {
        set what [movePhrase $p]
        if {[dict get $p check]} { append what " with check" }
        if {[dict get $p promo]} { append what " and promotes" }
        # strip only the leading article: "the queen takes the pawn" -> "queen takes the pawn"
        regsub {^the } $what "" what
        lappend lines "played: [dict get $p side]'s $what"
    }
    # Severity first, in the terms the coach may reason with. The scores alone
    # let a model treat a move in a won position as harmless and one in a level
    # position as decisive; the win chance is what the label was computed from.
    set wc [winChanceChange $m]
    if {$wc ne ""} { lappend lines $wc }

    foreach l [motifLines $m] { lappend lines $l }

    # What the move actually achieved, stated before any alternative. Without
    # this the reader (and the model) infers from "the better move wins the
    # pawn" that the played move did not - which is how a queen capture came to
    # be described as "leaving the pawn untouched".
    set mover [expr {[dict get $m side] eq "white" ? "w" : "b"}]
    set pg [gainsOf $fb $played $mover]
    # A gain the engine's own move has too is not something this move achieved:
    # it is a property of the position both moves reach. The line says so,
    # because the facts are what the model may assert, and "the move allows
    # Black to castle" is the cost of nothing when the better move allows it too.
    set sharedWithBest {}
    if {$best ne "" && $best ne $played} {
        catch { set sharedWithBest [gainsOf $fb $best $mover] }
    }
    set pgDistinct {}
    foreach g $pg {
        if {[lsearch -exact $sharedWithBest $g] < 0} { lappend pgDistinct $g }
    }
    if {[llength $pgDistinct] && ![dict get $p mate]} {
        lappend lines "what the move played achieved: it [join $pgDistinct {, }]"
    }
    set pgShared {}
    foreach g $pg {
        if {[lsearch -exact $sharedWithBest $g] >= 0} { lappend pgShared $g }
    }
    if {[llength $pgShared]} {
        if {[llength $pgDistinct]} {
            lappend lines "the better move would also achieve: it [join $pgShared {, }]"
        } else {
            lappend lines "what the move played achieved: it [join $pgShared {, }], which the better move would also have achieved"
        }
    }

    # The engine's answer, named by its annotation. Its continuation is not
    # printed: a line is a recitation of moves the reader already has on the
    # scoresheet, and a model given one narrates it instead of saying what the
    # move achieved. What is printed is the move and what it does on the
    # position it reaches.
    if {$best ne "" && $best ne $played} {
        set b [describeMove $fb $best]
        # Name the side that makes the alternative. "the pawn taking the knight
        # on e5" left two of three models reading the pawn as White's and
        # asserting a recapture White cannot make.
        set bside [dict get $b side]
        set bpiece [dict get $b piece]
        set bfrom [dict get $b from]
        set bto [dict get $b to]
        if {[dict get $b castle]} {
            set bwhat "$bside's king castles"
        } elseif {[dict get $b capture] ne ""} {
            set bwhat "$bside's $bpiece on $bfrom takes the [dict get $b capture] on [dict get $b capture_sq]"
        } else {
            set bwhat "$bside's $bpiece on $bfrom moves to $bto"
        }
        if {[dict get $b check]} { append bwhat " with check" }
        set bsan [expr {[dict exists $m best_san] ? [dict get $m best_san] : ""}]
        set bg [gainsOf $fb $best $mover]
        set shared {}
        set extra {}
        foreach g [lrange $bg 0 2] {
            if {[lsearch -exact $pg $g] >= 0} { lappend shared $g } else { lappend extra $g }
        }
        # The tail must not leave the model to invent a reason, and must not
        # report on itself. Two cases used to write "the facts here give no
        # reason for the engine's preference" and "the engine's preference is
        # positional and not captured by these facts", which reached the game as
        # sentences like "the engine simply preferred h3 here without giving a
        # reason in the facts": a statement about the machinery, which the reader
        # has never seen and cannot act on. FACTS is what the model is told; it is
        # not something the reader is told about. When nothing more can be said
        # about the better move, nothing more is said: "better was h3 - White's
        # pawn on h2 moves to h3" is the whole fact.
        set tail ""
        if {[llength $shared] && [llength $extra]} {
            set tail ": it also [join $shared { and }], and unlike the move played it [join $extra { and }]"
        } elseif {[llength $extra]} {
            set tail ": it [join [lrange $extra 0 2] {, }]"
        }
        if {$bsan ne ""} {
            lappend lines "better was $bsan - $bwhat$tail"
        } else {
            lappend lines "better was $bwhat$tail"
        }
        set wb [winChanceBetter $m]
        if {$wb ne ""} { lappend lines $wb }
    }

    # The punishment: the reply that answers the move played, named by its
    # annotation with only what it does on the position it reaches. The engine's
    # continuation of it is on the record (punish_pv) because the summary needs
    # to know whether it ends in mate, but no fact prints it: narrating a line is
    # not saying what the move cost.
    set punish [punishmentLine $m]
    if {$punish ne ""} { lappend lines $punish }

    lappend lines [inventoryLine $fb "w"]
    lappend lines [inventoryLine $fb "b"]
    set ruleLines {}
    lappend ruleLines [castlingLine $fb]
    lappend ruleLines [epLine $fb]
    lappend ruleLines [clockLine $fb]
    if {[dict exists $m rep_count]} {
        lappend ruleLines [repetitionLine [dict get $m rep_count]]
    } else {
        # ply counts the move being commented, one-based (phaseMoveLine derives
        # the move number from it), so the position before it is ply-1 plies
        # into the game. Replaying $ply would reach the position after the move,
        # whose side to move never matches. Without ply there is no way to know
        # where the position is in the game, and replaying zero moves would
        # answer for the start position instead.
        if {[dict exists $m ply] && [dict get $m ply] > 0} {
            set ply [dict get $m ply]
            lappend ruleLines [repetitionLine [repFromMainline $fb [expr {$ply - 1}]]]
        } else {
            lappend ruleLines [repetitionLine ""]
        }
    }
    foreach l $ruleLines { if {$l ne ""} { lappend lines $l } }
    # (rule lines are all non-empty by construction now)
    lappend lines [materialLine $fa]
    set note [materialEvalNote $m]
    if {$note ne ""} { lappend lines $note }
    return [join $lines "\n"]
}

# ---- material swing and forks ----------------------------------------------
# What an error actually cost, and whether the punishment was a fork. A comment
# that says "the rook was taken" when the sequence was a fork winning the
# exchange teaches the wrong lesson: the capture was not the point.

# Pieces per type and side, as {w,q 1 w,r 2 ... b,p 8}: the raw material of a
# position, from which a swing can name what actually changed hands.
proc ::facts::pieceCounts {fen} {
    array set c {w,q 0 w,r 0 w,b 0 w,n 0 w,p 0 b,q 0 b,r 0 b,b 0 b,n 0 b,p 0}
    foreach p [dict get [::chessboard::fromFen $fen] board] {
        if {$p eq ""} continue
        set k [string tolower $p]
        set side [expr {[string is upper $p] ? "w" : "b"}]
        if {[info exists c($side,$k)]} { incr c($side,$k) }
    }
    return [array get c]
}

proc ::facts::_countPhrase {pairs} {
    set words {}
    foreach {k n} $pairs {
        set name [pieceName $k]
        if {$n == 1} { lappend words "a $name" } else { lappend words "$n ${name}s" }
    }
    if {![llength $words]} { return "" }
    if {[llength $words] == 1} { return [lindex $words 0] }
    return "[join [lrange $words 0 end-1] {, }] and [lindex $words end]"
}

# Net material won and lost between two positions, from the point of view of
# the side that came out ahead. The value difference is always reported; the
# pieces are named only from the counts, because a two-point swing is not
# necessarily a rook for a knight - it can be two pawns.
#
# The pieces both sides lost are cancelled before anything is named: a rook
# traded for a rook is not a win, and "won a rook and a pawn for a rook and a
# pawn" is arithmetically right while reading as a gain in the other direction.
# A trade that cancels to nothing is still a fact ("even material exchange"),
# so a caller can say the exchange was level instead of saying nothing; a
# window in which no piece left the board returns "", because nothing was
# exchanged and there is no material fact to state.
proc ::facts::materialSwing {fenA fenB} {
    # The value difference comes from total material, which a promotion changes
    # correctly (a pawn becomes a queen); the piece lists below only describe
    # what left the board.
    set wa 0 ; set ba 0 ; set wb 0 ; set bb 0
    set ok 1
    if {[catch {
        lassign [::chessboard::material [::chessboard::fromFen $fenA]] wa ba
        lassign [::chessboard::material [::chessboard::fromFen $fenB]] wb bb
    }]} { set ok 0 }
    if {!$ok} { return "" }
    set delta [expr {($ba - $bb) - ($wa - $wb)}]

    set a "" ; set b ""
    catch { set a [pieceCounts $fenA] }
    catch { set b [pieceCounts $fenB] }
    if {$a eq "" || $b eq ""} { return "" }
    array set A $a ; array set B $b

    set lostW {} ; set lostB {} ; set appeared 0
    foreach k {q r b n p} {
        set d [expr {$A(w,$k) - $B(w,$k)}]
        if {$d > 0} { lappend lostW $k $d } elseif {$d < 0} { set appeared 1 }
        set d [expr {$A(b,$k) - $B(b,$k)}]
        if {$d > 0} { lappend lostB $k $d } elseif {$d < 0} { set appeared 1 }
    }
    set side [expr {$delta > 0 ? "White" : "Black"}]
    set points [expr {abs($delta)}]

    # Cancel the pieces both sides lost, keeping the board's own order so the
    # wording reads q/r/b/n/p rather than in the order they happened to cancel.
    array set LW $lostW
    array set LB $lostB
    set netW {} ; set netB {}
    foreach k {q r b n p} {
        set cw [expr {[info exists LW($k)] ? $LW($k) : 0}]
        set cb [expr {[info exists LB($k)] ? $LB($k) : 0}]
        set common [expr {$cw < $cb ? $cw : $cb}]
        set cw [expr {$cw - $common}]
        set cb [expr {$cb - $common}]
        if {$cw > 0} { lappend netW $k $cw }
        if {$cb > 0} { lappend netB $k $cb }
    }
    if {$delta == 0} {
        # Pieces left the board and neither side came out ahead: that is a
        # trade, and it is said. A window where nothing was exchanged has no
        # material fact at all, and a promotion that happens to balance the
        # value is not a trade either.
        if {!$appeared && ([llength $lostW] || [llength $lostB])} {
            return "even material exchange"
        }
        return ""
    }

    # A piece that appeared where a pawn used to be was promoted, not won, so
    # "won X for Y" would name the wrong pieces; the points are still right.
    if {$appeared} {
        set word [expr {$points == 1 ? "point" : "points"}]
        return "$side came out $points $word of material ahead"
    }

    set won  [expr {$delta > 0 ? $netB : $netW}]
    set gave [expr {$delta > 0 ? $netW : $netB}]

    # A rook for a knight is worth exactly two points and is the common shape,
    # but name it only when the counts show that trade.
    if {[llength $won] == 2 && [llength $gave] == 2 &&
        [lindex $won 0] eq "r" && [lindex $gave 0] eq "n" &&
        [lindex $won 1] == 1 && [lindex $gave 1] == 1} {
        return "$side won the exchange (a rook for a knight)"
    }
    if {![llength $won] && ![llength $gave]} {
        set word [expr {$points == 1 ? "point" : "points"}]
        return "$side came out $points $word of material ahead"
    }
    if {![llength $gave]} { return "$side won [_countPhrase $won]" }
    return "$side won [_countPhrase $won] for [_countPhrase $gave]"
}

# A fork in its useful sense: the move gives check AND attacks another piece
# worth a minor piece or more. Returns "" for anything else.
proc ::facts::forkLine {fenBefore uci} {
    if {[string length $uci] < 4} { return "" }
    set pos ""
    catch { set pos [::chessboard::fromFen $fenBefore] }
    if {$pos eq ""} { return "" }
    set pos2 ""
    catch { set pos2 [::chessboard::makeMove $pos $uci] }
    if {$pos2 eq ""} { return "" }
    set toSq [::chessboard::sqIndex [string range $uci 2 3]]
    set bd2 [dict get $pos2 board]
    set piece [::chessboard::pieceAt $bd2 $toSq]
    if {$piece eq ""} { return "" }
    set mover [::chessboard::colorOf $piece]
    set other [expr {$mover eq "w" ? "b" : "w"}]
    # A fork wins material only while the forking piece is still there. `see`
    # answers what the opponent takes on that square, cheapest attacker first:
    # a positive figure means the "fork" is a piece given away.
    set oppSees 0
    catch { set oppSees [::chessboard::see $pos2 $toSq] }
    if {$oppSees > 0} { return "" }
    set ksq -1
    catch { set ksq [::chessboard::kingSquare $pos2 $other] }
    if {$ksq < 0} { return "" }
    # the move must give check, or it is not a fork in the sense that matters
    set check 0
    catch { set check [::chessboard::attacked $pos2 $ksq $mover] }
    if {!$check} { return "" }
    set targets {}
    for {set sq 0} {$sq < 64} {incr sq} {
        if {$sq == $ksq} continue
        set p [::chessboard::pieceAt $bd2 $sq]
        if {$p eq ""} continue
        if {[::chessboard::colorOf $p] ne $other} continue
        set v 0
        catch { set v [::facts::valueOf $p] }
        if {$v < 3} continue
        set hit 0
        catch { set hit [::facts::attacksFrom $pos2 $toSq $sq] }
        if {!$hit} continue
        # A moved piece that is itself pinned cannot take the target.
        if {![::facts::legalCapture $pos2 $toSq $sq $mover]} continue
        lappend targets "the [string tolower [::facts::pieceName $p]] on [::chessboard::sqName $sq]"
        if {[llength $targets] >= 2} break
    }
    if {![llength $targets]} { return "" }
    set me "[string tolower [::facts::pieceName $piece]] on [::chessboard::sqName $toSq]"
    # The check may be the moved piece's own, or a discovered one from a piece
    # it uncovered; crediting the moved piece with a check it does not give is
    # a false fact either way.
    set direct 0
    catch { set direct [::facts::attacksFrom $pos2 $toSq $ksq] }
    if {$direct} {
        return "the punishment is a fork: the $me checks the king and attacks [join $targets { and }]"
    }
    set checker ""
    for {set sq 0} {$sq < 64} {incr sq} {
        if {$sq == $toSq} continue
        set p [::chessboard::pieceAt $bd2 $sq]
        if {$p eq ""} continue
        if {[::chessboard::colorOf $p] ne $mover} continue
        set hit 0
        catch { set hit [::facts::attacksFrom $pos2 $sq $ksq] }
        if {!$hit} continue
        set checker "the [string tolower [::facts::pieceName $p]] on [::chessboard::sqName $sq]"
        break
    }
    if {$checker eq ""} { return "" }
    return "the punishment is a discovered check: the $me attacks [join $targets { and }] while $checker checks the king"
}
