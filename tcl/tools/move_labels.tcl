# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Move labels: best, excellent, good, inaccuracy, mistake, blunder.
#
# The game's moves carry a score; what a reader wants is what the score meant.
# This turns the two evaluations around a move into one label, using the win
# percentage curve the tree already computes with (::accuracy::winPercent) so a
# label and an accuracy number can never disagree about the same move.
#
# Pure functions, no Tk and no sc_* commands: testable from tclsh. Nothing here
# searches or calls an engine - the caller supplies the evaluations.
#
# Evaluations are centipawns from the mover's point of view, or a mate distance
# encoded with ::movelabels::mateToCp so the logistic curve handles it: a mate
# is a win of 100%, and losing one is the largest drop there is.
#
# The thresholds follow Patzer's classifier (classifier.ts, MIT, (c) Arsen
# Apostolov and contributors), with one correction to its shape: the ladder is
# the WORSE of two bands. The win-percentage band is Patzer's - what the move did
# to the chance of winning the game - and it is the band that knows a drop of two
# points means different things in a drawn position and in a won one. The
# centipawn band is the same ladder read off the score itself, and it exists
# because the win curve saturates: past about four points, 99 centipawns move it
# under four points, so a decided position can lose a piece and still fall inside
# the "good" window. Reading only the first band let the position's score buy a
# better word for the move.
#
# Both bands are loss functions and neither is ever negative, so a move that
# improves the position cannot be demoted by the pair - and a level position is
# decided by the win-percentage band exactly as before, because that band is the
# stricter one there. Where the centipawn band is the stricter one it is the one
# that is right: half a pawn is half a pawn, in any position.
#   Permission is hereby granted, free of charge, to any person obtaining a copy
#   of this software and associated documentation files (the "Software"), to deal
#   in the Software without restriction, including without limitation the rights
#   to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
#   copies of the Software, and to permit persons to whom the Software is
#   furnished to do so, subject to the following conditions: The above copyright
#   notice and this permission notice shall be included in all copies or
#   substantial portions of the Software. THE SOFTWARE IS PROVIDED "AS IS",
#   WITHOUT WARRANTY OF ANY KIND.

# The refinements that ask whether a move was a sacrifice or a free capture act
# on the position itself, so they need tcl/utils/chessboard.tcl. Load it when it
# is not there rather than duplicating move generation.
if {[llength [info commands ::chessboard::see]] == 0} {
    set _boards {}
    if {[info exists ::scidTclDir]} {
        lappend _boards [file join $::scidTclDir utils chessboard.tcl]
    }
    lappend _boards [file join [file dirname [info script]] .. utils chessboard.tcl]
    foreach _f $_boards {
        if {[file exists $_f]} {
            catch { source -encoding utf-8 $_f }
            break
        }
    }
    unset _boards _f
}

# The win-percentage curve lives in tools/accuracy.tcl, which the engine window
# sources when it first opens. A label can be asked for before that has ever
# happened, so load it here when it is missing instead of keeping a second copy
# of the formula that could drift from the accuracy number beside it.
if {[llength [info commands ::accuracy::winPercent]] == 0} {
    set _candidates {}
    if {[info exists ::scidTclDir]} {
        lappend _candidates [file join $::scidTclDir tools accuracy.tcl]
    }
    lappend _candidates [file join [file dirname [info script]] accuracy.tcl]
    foreach _f $_candidates {
        if {[file exists $_f]} {
            catch { source -encoding utf-8 $_f }
            break
        }
    }
    unset _candidates _f
}

namespace eval ::movelabels {
    # A mate is encoded far outside any evaluation a search can return, so
    # "big number means mate" cannot misread a tablebase score (Stockfish
    # reports those as centipawns in the thousands).
    variable MATE_CP_THRESHOLD 90000
    # Opening moves are book, not judgement: a label on ply 5 teaches nothing.
    variable BOOK_PLIES 12
    # A best move beats the second-best by this much: the only move that keeps
    # the game.
    variable GREAT_GAP 200
    # A position that is already won: +1.50, which reads 63.5 on
    # ::accuracy::winPercent. It is the boundary between praise and no praise -
    # `great` and `brilliant` are withdrawn from here up - and it is the same
    # number the miss rule has always used for "had the game". Stated in
    # centipawns so the test is an exact integer comparison and no score sits on
    # the curve's rounding edge.
    variable WINNING_CP 150
    # Net material handed over, in centipawns: a piece for a pawn is the floor of
    # a mistake, a rook or more of it a blunder. Board values, not scores.
    variable HANDED_MISTAKE 200
    variable HANDED_BLUNDER 500
    # The engine's veto on a material claim: under this much evaluated loss the
    # compensation is real and the engine has already priced it, so the board
    # figure must not overrule it.
    variable SOUND_LOSS 50
    # A score at or past this is not a pawn count. Engines report a win they have
    # proved but cannot yet call a mate in the thousands - Stockfish answers 9165
    # for a position it mates in 13, and the same position answers 800 with a
    # different hash in hand - and the win curve has flattened long before +20.00.
    # The ladder and the [%eval] token both read a score at this ceiling, so a
    # proved win before a move and a proved win after it cannot be subtracted from
    # one another as if they were two pawn counts.
    variable DECISIVE_CP 2000
}

# Mate distance to centipawns. 0 is UCI's `mate 0`, the side to move already
# mated, so it encodes as the largest loss there is - not as a win. The distance
# is clamped to the furthest mate that still encodes past MATE_CP_THRESHOLD: a
# mate in 101 would otherwise land on 89900 and be scored on the centipawn curve
# as if it were an ordinary evaluation.
proc ::movelabels::mateToCp {mate} {
    variable MATE_CP_THRESHOLD
    set limit [expr {(100000 - $MATE_CP_THRESHOLD) / 100}]
    if {$mate > $limit} { set mate $limit }
    if {$mate < -$limit} { set mate [expr {-$limit}] }
    if {$mate > 0} { return [expr {100000 - $mate * 100}] }
    return [expr {-100000 - $mate * 100}]
}

proc ::movelabels::isMate {cp} {
    variable MATE_CP_THRESHOLD
    return [expr {abs($cp) >= $MATE_CP_THRESHOLD}]
}

# One score, on the scale the review reads it at: a mate keeps its encoding (it
# is a distance to mate, and prints as #N), and anything else is read at
# DECISIVE_CP. Past that ceiling a "centipawn" is the engine's own encoding of a
# win it has proved, not a measurement of material, and it moves with the search's
# hashing: the same position answers 800 or 9165 depending on what the engine had
# in hand. Reading every score at one ceiling is what stops "won before, won now"
# arriving as a forty-pawn loss, and what keeps a [%eval] token inside a number a
# reader can believe. Both the ladder's pair and the token go through here, so
# they cannot disagree about what a score means.
proc ::movelabels::capCp {cp} {
    variable DECISIVE_CP
    if {[isMate $cp]} { return $cp }
    if {$cp > $DECISIVE_CP} { return $DECISIVE_CP }
    if {$cp < -$DECISIVE_CP} { return -$DECISIVE_CP }
    return $cp
}

# An engine score as `mover` sees it. UCI scores are from the side to move, so
# they are negated when the mover is the other side.
proc ::movelabels::forMover {cp mate stm mover} {
    if {$mate ne ""} {
        set val [mateToCp $mate]
    } elseif {$cp ne ""} {
        set val $cp
    } else {
        set val 0
    }
    if {$stm eq $mover} { return $val }
    return [expr {-$val}]
}

# Centipawns given up, mate-aware and capped: a mate thrown away is the largest
# loss the ladder has a name for, and an uncapped mate distance would dwarf it.
#
# Two guards keep the banded ladder from inventing a loss, and both are about the
# units rather than about the move:
#
#   * A mate the mover holds is a distance to mate, not a count of pawns, so it
#     cannot be subtracted from the evaluation of what the move reached. Giving up
#     a mate for a position that still wins is a loss of certainty, and the win
#     band is the scale that measures it - as it does for a mate given up for a
#     level position, where it still says blunder. Walking INTO a mate is the other
#     pair, and there the cp band still reads the largest loss there is.
#   * Past DECISIVE_CP a score is the engine's encoding of a win it has proved, not
#     a pawn count: it answers 9165 for a position it mates in 13 and 800 for the
#     same position with a different hash in hand. Two such numbers cannot be
#     subtracted into a loss either, so the cp band abstains and the win curve -
#     which has flattened by then - decides.
proc ::movelabels::cpLoss {before after} {
    variable DECISIVE_CP
    if {[isMate $before] && [isMate $after]} {
        if {($before > 0) == ($after > 0)} { return 0 }
        # The signs say who mates, so negative to positive is the mover going
        # from being mated to mating. A legal move cannot produce that pair (a
        # mover already mated has no move to play), but cpLoss is "given up":
        # if the pair ever appears, an improvement must not read as the largest
        # loss there is.
        if {$before < 0 && $after > 0} { return 0 }
        return 1000
    }
    if {[isMate $before] && $before > 0} { return 0 }
    set b [capCp $before]
    set a [capCp $after]
    if {![isMate $b] && ![isMate $a] \
        && (abs($b) >= $DECISIVE_CP || abs($a) >= $DECISIVE_CP)} {
        return 0
    }
    return [expr {min(1000, max(0, $b - $a))}]
}

# The loss the material rule's veto reads: whether the engine saw this move cost
# anything at all, on the UNCAPPED pair.
#
# `cpLoss` is the right measure for the ladder - past DECISIVE_CP a score is a
# proved win rather than a pawn count, so the centipawn band abstains there - but
# the veto asks a different question, and answering it on clamped scores made the
# board floor silent exactly where it exists for: two proved wins both clamp to
# the ceiling, so their difference is zero and a rook given away in a won position
# read as no cost at all. The raw pair answers it, and the win band still decides
# the label; the board only overrules a loss the engine agrees was a loss.
#
# A mate is not a number here either: a pair with a mate on either side keeps
# `cpLoss`'s answer, which is the mate-aware one.
proc ::movelabels::vetoLoss {before after} {
    set loss [cpLoss $before $after]
    if {[isMate $before] || [isMate $after]} { return $loss }
    set raw [expr {min(1000, max(0, $before - $after))}]
    if {$raw > $loss} { return $raw }
    return $loss
}

# Percentage points of winning chances given up, mate-aware.
proc ::movelabels::winDrop {before after} {
    if {[isMate $before] && [isMate $after]} {
        if {($before > 0) == ($after > 0)} { return 0.0 }
        if {$before < 0 && $after > 0} { return 0.0 }
        return 100.0
    }
    # The curve is the scale a mate and an evaluation do share: a mate encodes far
    # enough out to read as 100% (or 0%), and a proved win reads at the ceiling,
    # so no pair is compared as two numbers that never meant the same thing.
    set drop [expr {[::accuracy::winPercent [capCp $before]] \
        - [::accuracy::winPercent [capCp $after]]}]
    return [expr {max(0.0, $drop)}]
}

# The label for one move. `before` and `after` are the evaluations of the
# position before the move and of the position after it, both from the mover's
# point of view; `isBest` marks the move the engine preferred.
#
# Two bands, worst-of. The win-percentage band is Patzer's ladder; the centipawn
# band is the same ladder on the score. Both are losses, so neither can reward a
# move, and the label is the worse of the two words - a level position is still
# decided by the win-percentage band, because that band is the stricter one
# there.
proc ::movelabels::label {before after {isBest 0}} {
    if {$isBest} { return best }
    set loss [cpLoss $before $after]
    set drop [winDrop $before $after]
    # The centipawn band scales with the score, because the engine's own
    # reproducibility does: between two hash states the same position answers
    # within ~18 cp at even and ~85 cp at +5 to +10 (the study's two arms,
    # 11 665 positions), so a fixed 50 cp floor calls noise an error in exactly
    # the positions where nothing is at stake. ::movelabels::cpScale is 1.0 at
    # level and 3.0 at the ceiling - deliberately under the measured 4.7x, and
    # the whole band scales, so the shape of the ladder is unchanged while its
    # resolution follows the noise.
    set s [cpScale $before]
    # Only the two small bands move with the score. The mistake/blunder edge stays
    # at an absolute 300: ~85 cp of hash noise cannot flip a 300 cp loss anywhere,
    # so there is nothing there for a scale to answer, and a blunder stays a blunder
    # in a won position. The inaccuracy band stretches with s but never past that
    # edge, so the ordering cannot invert.
    set incLoss [expr {min(200 * $s, 300.0)}]
    if {$loss < 25 * $s} { set byCp excellent } \
    elseif {$loss < 50 * $s} { set byCp good } \
    elseif {$loss < $incLoss} { set byCp inaccuracy } \
    elseif {$loss < 300} { set byCp mistake } \
    else { set byCp blunder }
    if {$drop < 2} { set byWin excellent } \
    elseif {$drop < 5} { set byWin good } \
    elseif {$drop < 10} { set byWin inaccuracy } \
    elseif {$drop < 20} { set byWin mistake } \
    else { set byWin blunder }
    if {[severity $byCp] >= [severity $byWin]} { return $byCp }
    return $byWin
}

# The factor the centipawn band is read at, as a function of the score before the
# move: 1.0 at level, 3.0 at DECISIVE_CP and beyond. It exists because the engine's
# own noise grows with the score - the same position answers within ~18 cp at even
# and ~85 cp around +5 to +10 in the study's two hash-state arms - so a threshold
# fixed in centipawns is a threshold in noise units that gets stricter as the
# position gets decided. A mate encoding answers the ceiling factor; the mate
# transitions are handled before the band is read.
proc ::movelabels::cpScale {before} {
    variable DECISIVE_CP
    # Exactly 1.0 wherever the position is not yet won, so no label inside
    # +/-WINNING_CP can move: the fixed ladder is settled there, and a move that
    # decides a game still in the balance is the case it was validated on. Above
    # it the factor rises linearly to 3.0 at the ceiling.
    variable WINNING_CP
    set a [expr {abs($before)}]
    if {$a <= $WINNING_CP} { return 1.0 }
    return [expr {1.0 + 2.0 * (min($a, $DECISIVE_CP) - $WINNING_CP) / ($DECISIVE_CP - $WINNING_CP)}]
}

# How bad a label is, so "at least a mistake" has a meaning: the six ladder words
# in order. A refinement word (forced, book, brilliant, great, miss) is a
# different claim rather than a rank, so it answers -1 and no rule reads it as
# one of these.
proc ::movelabels::severity {label} {
    return [lsearch -exact {best excellent good inaccuracy mistake blunder} $label]
}

# Whether the mover is already winning the game: WINNING_CP, +1.50, which reads
# 63.5 on the win-percentage curve. A mate score is a win of 100% and answers here
# too; a rule that wants to exempt a mate asks mateInvolved as well.
proc ::movelabels::isWinning {cp} {
    variable WINNING_CP
    return [expr {$cp >= $WINNING_CP}]
}

# A mate is a mate: a line that reaches one from the mover's side is exempt from
# the praise reject, in either score of the pair.
proc ::movelabels::mateInvolved {before after} {
    return [expr {([isMate $before] && $before > 0) || ([isMate $after] && $after > 0)}]
}

# Whether praise is withdrawn from this move. It is when the mover was already
# winning before it: `great` and `brilliant` are claims about a move that saved or
# decided something, and at +1.50 most moves win the game anyway. A forced mate
# is still the only move that mates, so a line that reaches one is exempt.
proc ::movelabels::praiseClosed {before after} {
    if {[mateInvolved $before $after]} { return 0 }
    return [isWinning $before]
}

# The words a reader sees. The labels above are identifiers - what a PGN, a
# report or a test stores - and they must not change with the UI language; the
# display text comes from the translation table (MoveLabelBest and friends in
# tcl/lang/*.tcl), so a language file that has not been updated yet still shows
# the English word through tr()'s fallback.
proc ::movelabels::text {label} {
    if {[llength [info commands tr]] == 0} { return $label }
    return [tr "MoveLabel[string totitle $label]"]
}

# Labels for a whole game from a list of evaluations, one per position from the
# start (White's point of view, as ::accuracy::calculate takes them), so move i
# is the pair cps[i], cps[i+1]. `bestPlies` are 0-based ply indexes the engine
# chose; the caller knows them, this does not search.
proc ::movelabels::game {cps {bestPlies {}}} {
    set out {}
    set n [expr {[llength $cps] - 1}]
    for {set i 0} {$i < $n} {incr i} {
        set b [lindex $cps $i]
        set a [lindex $cps [expr {$i + 1}]]
        # White moves on even plies; for Black both evaluations flip sign.
        if {$i % 2 == 1} { set b [expr {-$b}] ; set a [expr {-$a}] }
        set isBest [expr {[lsearch -exact $bestPlies $i] >= 0}]
        lappend out [label $b $a $isBest]
    }
    return $out
}

# ---- refinements ----------------------------------------------------------
# The six labels above read one score pair. These read what the move did to the
# board and what the engine's other lines were, and are the vocabulary a reader
# actually learns from: forced, book, brilliant, great, miss.
#
# Follows Patzer's classifier.ts refineClassification (MIT).

proc ::movelabels::pieceValue {p} {
    switch -- [string tolower $p] {
        p { return 1 }
        n - b { return 3 }
        r { return 5 }
        q { return 9 }
    }
    return 0
}

# The piece a UCI move captures, or "" when it captures nothing. An en-passant
# capture lands on an empty square, so its victim cannot be read from the
# destination: the pawn is taken beside it, and only a pawn lands there.
proc ::movelabels::captureVictim {pos uci} {
    set board [dict get $pos board]
    set to [::chessboard::sqIndex [string range $uci 2 3]]
    set victim [lindex $board $to]
    if {$victim ne ""} { return $victim }
    if {$to == [dict get $pos ep]} {
        set mover [lindex $board [::chessboard::sqIndex [string range $uci 0 1]]]
        if {$mover ne "" && [string tolower $mover] eq "p"} { return p }
    }
    return ""
}

# A capture that takes a piece standing there for free is the obvious move, not
# a great one: the opponent gave it away on the previous ply.
proc ::movelabels::isFreeCapture {fen uci} {
    # No early `return` inside the catch body: Tcl's catch swallows TCL_RETURN
    # and the value is lost, so the proc would answer 0 every time.
    set out 0
    if {[catch {
        set pos [::chessboard::fromFen $fen]
        set to [::chessboard::sqIndex [string range $uci 2 3]]
        set victim [captureVictim $pos $uci]
        if {$victim ne ""} {
            # "Nearly the whole value" is the test, but a pawn's value is 1, so
            # value-1 would be 0 and SEE (which never goes below zero) would
            # call every pawn capture free - including one that is recaptured.
            set out [expr {[::chessboard::see $pos $to] >= max(1, [pieceValue $victim] - 1)}]
        }
    }]} { set out 1 }
    return $out
}

proc ::movelabels::balanceOf {fen side} {
    lassign [::chessboard::material [::chessboard::fromFen $fen]] w b
    if {[string index $side 0] eq "w"} { return [expr {$w - $b}] }
    return [expr {$b - $w}]
}

# A position's identity for the repetition test: the board, the side to move, the
# castling rights and the en-passant square. The move counters are left out - two
# positions reached by different roads are the same position.
proc ::movelabels::keyOf {pos} {
    return [join [lrange [split [::chessboard::toFen $pos]] 0 3] " "]
}

# Is a capture available to the side to move? A capture is a legal move landing on
# an occupied square, or an en passant capture, which lands on the empty square
# beside the pawn it takes.
proc ::movelabels::captureAvailable {pos} {
    set board [dict get $pos board]
    set ep [dict get $pos ep]
    foreach m [::chessboard::legalMoves $pos] {
        set to [::chessboard::sqIndex [string range $m 2 3]]
        if {[lindex $board $to] ne ""} { return 1 }
        if {$to == $ep \
            && [string tolower [lindex $board [::chessboard::sqIndex [string range $m 0 1]]]] eq "p"} {
            return 1
        }
    }
    return 0
}

# The exchanges are over: nobody stands in check and there is nothing left to
# take. A check counts as unsettled because the answer to it is forced, and a
# forced answer is exactly where the next capture hides.
proc ::movelabels::isQuiet {pos} {
    if {[::chessboard::inCheck $pos [dict get $pos side]]} { return 0 }
    return [expr {![captureAvailable $pos]}]
}

# Net material the mover handed over, in centipawns, once the exchanges are over.
# "" means no claim: nothing here can show where they settle, and a claim without
# evidence is not made.
#
# The measure is the board, not the score. From the position before the move,
# walk the engine's line from the position after it while that position is not
# quiet, and compare the material balance at the first quiet position with the
# balance before the move. That is what makes an even exchange of any length
# settle at zero, and a piece left en prise count for exactly what the opponent
# takes.
#
# The line is the bound, not a ply budget: the walk ends at the end of the PV, at
# a repeated position, or at a move the board refuses. Each of those ends leaves
# the exchanges unfinished, so it answers "" and the label stands on the scores.
proc ::movelabels::materialHanded {fenBefore fenAfter side pv} {
    if {$fenBefore eq "" || $fenAfter eq ""} { return "" }
    set out ""
    if {[catch {
        set pos [::chessboard::fromFen $fenAfter]
        set seen {}
        set i 0
        set settled 0
        while {1} {
            lappend seen [keyOf $pos]
            if {[isQuiet $pos]} { set settled 1 ; break }
            if {$i >= [llength $pv]} { break }
            set m [lindex $pv $i]
            if {[lsearch -exact [::chessboard::legalMoves $pos] $m] < 0} { break }
            set pos [::chessboard::makeMove $pos $m]
            incr i
            # A position that comes back has not settled: the line loops, and the
            # material it shows is whatever the loop contains - not a result.
            if {[lsearch -exact $seen [keyOf $pos]] >= 0} { break }
        }
        if {$settled} {
            set out [expr {100 * ([balanceOf $fenBefore $side] - [balanceOf [::chessboard::toFen $pos] $side])}]
        }
    }]} { set out "" }
    return $out
}

# Does the engine's line simply trade back, restoring the material balance
# within a pawn? A sacrifice that is recaptured at once is a trade, not a
# brilliant move, however wide the engine's gap.
proc ::movelabels::isTrivialRecapture {side fenBefore pv fenAfterPlayed} {
    set balanceBefore [balanceOf $fenBefore $side]
    if {![llength $pv]} { return 0 }
    set out 0
    if {[catch {
        set start [::chessboard::fromFen $fenAfterPlayed]
        # Only a line that can actually be played from this position is
        # evidence: an engine line in the wrong notation, or one for another
        # position, used to be accepted because the first destination was
        # simply empty. A line that cannot be replayed proves nothing, so it
        # fails closed with the rest of the board checks.
        set line [lrange $pv 0 3]
        set pos $start
        set legal 1
        foreach uci $line {
            if {[lsearch -exact [::chessboard::legalMoves $pos] $uci] < 0} {
                set legal 0
                break
            }
            set pos [::chessboard::makeMove $pos $uci]
        }
        if {!$legal} {
            set out 1
        } elseif {[captureVictim $start [lindex $line 0]] ne ""} {
            # Both directions: the line has to come back to the material it
            # started with. A line that wins two points is not a trade-back,
            # and reading the difference one way round called it one.
            set out [expr {abs($balanceBefore - [balanceOf [::chessboard::toFen $pos] $side]) <= 1}]
        }
    }]} { set out 1 }
    return $out
}

# Refine a base label with what the move did and what the engine's alternatives
# were. `ctx` is a dict; every key is optional except the ones a rule needs.
#
#   is_best          1 when the engine chose this move
#   cp_before        evaluation before the move, mover's view (mate-encoded)
#   cp_after         evaluation after it, mover's view
#   cp_before_raw, cp_after_raw
#                    the same pair before the ceiling, for the material rule's
#                    veto; default to the clamped pair
#   cp_loss          ::movelabels::cpLoss of the two
#   win_drop         ::movelabels::winDrop of the two
#   ply              1-based ply of the move
#   legal_moves      number of legal moves in the position before it
#   in_book          explicit book flag; defaults to ply <= BOOK_PLIES
#   candidates       the engine's top evaluations from the mover's view, best
#                    first (MultiPV); the first two give the gap
#   played           the UCI move played
#   fen_before, fen_after, pv_after_played   the board, for the sacrifice test
#
# Returns forced, book, brilliant, great, miss, blunder, or the base label.
proc ::movelabels::refine {label ctx} {
    variable BOOK_PLIES
    variable GREAT_GAP
    variable SOUND_LOSS
    variable HANDED_MISTAKE
    variable HANDED_BLUNDER
    array set A {
        is_best 0 cp_before 0 cp_after 0 cp_before_raw "" cp_after_raw ""
        cp_loss 0 win_drop 0.0 ply 1
        legal_moves 20 in_book "" candidates {} played ""
        fen_before "" fen_after "" pv_after_played {}
    }
    foreach {k v} $ctx {
        if {[info exists A($k)]} { set A($k) $v }
    }
    # The material rule's veto reads a pair no ceiling has touched. A caller that
    # has only the clamped pair (or none at all) gets that, which is the measure
    # the veto used to read everywhere - correct for anything under DECISIVE_CP,
    # silence above it.
    if {$A(cp_before_raw) eq ""} { set A(cp_before_raw) $A(cp_before) }
    if {$A(cp_after_raw) eq ""} { set A(cp_after_raw) $A(cp_after) }

    # One legal move is not a choice, however much it wins or loses.
    if {$A(legal_moves) == 1} { return forced }

    set inBook [expr {$A(in_book) ne "" ? $A(in_book) : ($A(ply) <= $BOOK_PLIES)}]
    set badMove [expr {[lsearch -exact {mistake blunder} $label] >= 0}]
    if {$inBook && !$badMove} { return book }

    # A sound sacrifice that keeps the game: the piece given up comes back, so
    # the move is brilliant rather than a blunder the engine happens to like.
    # Nothing is brilliant in a position that was already won: the piece is not
    # being given up for the win, it is being given up while winning. A line that
    # reaches a mate is the exception.
    if {$A(is_best) && !$inBook && ![praiseClosed $A(cp_before) $A(cp_after)] \
        && $A(cp_before) <= 500 && $A(cp_after) >= -50 && $A(cp_loss) <= 20} {
        set sacrificed 0
        if {$A(fen_before) ne "" && $A(fen_after) ne ""} {
            # the mover is the side that was to move in fen_before
            set stm [lindex [split $A(fen_before)] 1]
            catch { set sacrificed [::chessboard::hangingMaterial $A(fen_before) $A(fen_after) $stm] }
        }
        # Brilliant claims the sacrifice is sound, and the evidence is the line:
        # with no PV there is nothing to show the piece is not simply taken, so
        # the claim stays unproven. Both helpers also fail closed (out = 1) when
        # the board work throws, so an error cannot stand in for evidence either.
        if {$sacrificed >= 2 && [llength $A(pv_after_played)] \
            && ![isTrivialRecapture \
                [lindex [split $A(fen_before)] 1] $A(fen_before) $A(pv_after_played) $A(fen_after)]} {
            return brilliant
        }
    }

    if {!$inBook} {
        # The only move that keeps the game: a wide gap between the best and
        # the second-best line. Not when the mover is already lost - then the
        # "only move" is a forced retreat - and not when it simply takes what
        # the opponent left hanging, or when the position was already won and
        # the gap is between two moves that both win.
        if {$A(is_best) && [llength $A(candidates)] >= 2 \
            && ![praiseClosed $A(cp_before) $A(cp_after)]} {
            set top [lindex $A(candidates) 0]
            set second [lindex $A(candidates) 1]
            # The free-capture exclusion is evidence, and a missing board is not
            # evidence that the move did not take something free: an absent
            # `fen_before` blocks the claim rather than passing it. The `played`
            # half stays as it was - a move with no UCI string cannot be tested
            # either.
            if {$top - $second >= $GREAT_GAP && $A(cp_after) >= -200 \
                && $A(cp_after) >= $A(cp_before) - 20 \
                && ($A(played) ne "" && $A(fen_before) ne "" \
                    && ![isFreeCapture $A(fen_before) $A(played)])} {
                return great
            }
        }
        # A rescue that turns a lost position into a playable one is the same
        # kind of find. It needs no candidates, so the board is the only thing
        # that can test it, and it fails closed the same way.
        if {$A(is_best) && $A(cp_before) <= -150 && $A(cp_after) >= -50 \
            && ($A(played) ne "" && $A(fen_before) ne "" \
                && ![isFreeCapture $A(fen_before) $A(played)])} {
            return great
        }
    }

    # A miss is a move that was already an error and gave up a win, rather than
    # merely a worse move: it had a big advantage, or a mate, and no longer has.
    # Decided BEFORE the blunder upgrade below, because "missed the win" is the
    # more informative name for exactly that shape - a move from +3.00 to 0.00
    # is a miss, not a blunder, and the upgrade would otherwise answer first.
    if {[lsearch -exact {inaccuracy mistake blunder} $label] >= 0} {
        if {$A(cp_before) >= 150 && $A(cp_after) < 50} { return miss }
        if {[isMate $A(cp_before)] && $A(cp_before) > 0 && ![isMate $A(cp_after)]} { return miss }
    }

    # Material handed over: the third measure, and the only one that reads the
    # board. In a decided position the score pair systematically understates what
    # a move cost - the win curve has flattened, so a piece for a pawn moves it a
    # point or two - and the ladder above cannot see it at all. So the board
    # settles it, in the one region where the scores cannot: |cp_before| >= 500,
    # where the position is decided. A level or moderately imbalanced position is
    # left to the engine's own price, which is authoritative there.
    #
    # Both ends count: a piece given away from a won position is a piece given
    # away. The engine keeps the veto - a loss under SOUND_LOSS is compensation it
    # has already priced, so a sacrifice it approves of is not an error - and a
    # walk that cannot show where the exchanges settle claims nothing.
    #
    # The veto's loss is the caller's `cp_loss`, or the raw difference of the pair
    # the pass measured - not the clamped one. In a proved-win position a score is
    # not a pawn count, so `cp_loss` is 0 while the piece that was hung still moves
    # the score by hundreds of centipawns: that is the fact the veto needs, and a
    # pair clamped to DECISIVE_CP cannot carry it (see ::movelabels::vetoLoss).
    set veto [expr {max($A(cp_loss), [vetoLoss $A(cp_before_raw) $A(cp_after_raw)])}]
    if {!$A(is_best) && !$inBook && $veto >= $SOUND_LOSS \
        && abs($A(cp_before)) >= 500} {
        set base [severity $label]
        if {$base >= 1} {
            set side [lindex [split $A(fen_before)] 1]
            set handed [materialHanded $A(fen_before) $A(fen_after) $side $A(pv_after_played)]
            if {$handed ne "" && $handed >= $HANDED_MISTAKE} {
                if {$handed >= $HANDED_BLUNDER} { set floor blunder } else { set floor mistake }
                if {[severity $floor] > $base} { return $floor }
            }
        }
    }

    # The two scales disagree near the ends of the curve, so a board loss that
    # big is a blunder even when the win-chance drop rounds under the line. It
    # applies to what is left once a missed win has been named above, and it is
    # gated on the same resolved book status as the labels above: a caller that
    # marked an early novelty out of book means the ply number, not the book.
    if {!$A(is_best) && !$inBook && $A(cp_loss) >= 300 \
        && $A(win_drop) >= 12 && abs($A(cp_before)) < 500} {
        return blunder
    }
    return $label
}
