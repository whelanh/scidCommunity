# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_coach.tcl -- the coach's facts and prompts, without a model.
#
#   tclsh tests/tcl/review_coach.tcl
#
# A prompt is only as good as its FACTS: the model may name nothing that is not
# there, so these checks pin the facts, the report figures, the hard rules and
# the shape of a reply. No model, no network, no board.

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
# The one FACTS line that opens with a given prefix, so a check can pin the
# whole line rather than a substring that a longer line would also match.
proc factLine {facts prefix} {
    foreach ln [split $facts "\n"] {
        if {[string first $prefix $ln] == 0} { return $ln }
    }
    return ""
}
# The coach writes its blocks inside its colour span; the tests spell that out.
proc coachSpan {text} { return [::commentcolors::wrapCoach $text] }

set root [file normalize [file join [file dirname [info script]] .. ..]]
set ::scidTclDir [file join $root tcl]
source [file join $root tcl utils chessboard.tcl]
source [file join $root tcl tools accuracy.tcl]
source [file join $root tcl tools comment_facts.tcl]
source [file join $root tcl tools comment_colors.tcl]
source [file join $root tcl tools review_report.tcl]
source [file join $root tcl tools review_coach.tcl]

set startFen "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
set afterFen [::chessboard::toFen \
    [::chessboard::makeMove [::chessboard::fromFen $startFen] e2e4]]

proc mv {ply side uci cls before after} {
    return [dict create ply $ply side $side played $uci \
        fen_before $::startFen fen_after $::afterFen \
        classification $cls eval_before_white $before eval_after_white $after \
        eval_after_cp $after cp_loss [expr {abs($before - $after)}]]
}

set m [mv 1 white e2e4 good 20 20]
# The fixture carries one great move with something to say for itself, and one
# error that carries the alternative its phase line promises: a phase list that
# names either kind must say what it is, and no fixture meant to prove that can
# be made only of quiet moves.
set bad [mv 9 white e2e4 inaccuracy 20 -40]
dict set bad best_uci d2d4
dict set bad best_san d4
set moves {}
for {set ply 1} {$ply <= 16} {incr ply} {
    if {$ply == 9} { lappend moves $bad ; continue }
    set cls good
    set uci e2e4
    if {$ply == 3} { set cls great ; set uci g1f3 }
    lappend moves [mv $ply [expr {$ply % 2 ? "white" : "black"}] \
        $uci $cls 20 20]
}

puts "\nthe move facts"

set facts [::reviewcoach::moveFacts $m]
check "the move is described, not just named" \
    [expr {[string first "played:" $facts] >= 0}]
check "the verdict is in the facts" \
    [expr {[string first "verdict: good" $facts] >= 0}]
check "and the engine's line is available" \
    [expr {[string first "FACTS" $facts] < 0}]
check "each fact stays on its own line" \
    [expr {[regexp -line {^played: \S+.*\s\S+.*\s\S+} $facts] \
        && [llength [split $facts "\n"]] < 40}]

puts "\nthe game facts"

# The fixture's only error is White's. The side the turn line names comes from
# the evals (`losingSide`, via `evalSide`), not from the result: the last eval
# here is level (|cp| < 100) and there is no seal, so no side is named and the
# summary's fallback names the only error there is, White's, whatever the result
# says. The result feeds the `result:` line alone, and 0-1 is here so that line
# reads "result: Black won".
set gfgame [dict create result 0-1 opening "Test Opening"]
set gf [::reviewcoach::gameFacts $moves $gfgame]
foreach want {{result: Black won} {opening: Test Opening} {the level this game's play showed:} {the game turned here} {weakest phase}} {
    check "it carries $want" [expr {[string first $want $gf] >= 0}]
}
check "and the moves that changed the result" \
    [expr {[string first "errors by" $gf] >= 0 || [string first "chances offered" $gf] >= 0}]
# The level named here and the number the report prints are one estimate: the
# band is read from the report's own `rating`, so a review cannot print "≈2400"
# and then write "club player" from a different curve.
set wsum [::reviewreport::sideSummary $moves white]
set bsum [::reviewreport::sideSummary $moves black]
set want "the level this game's play showed: White [::reviewcoach::levelBand [dict get $wsum rating]], Black [::reviewcoach::levelBand [dict get $bsum rating]]"
check "the level band reads the report's rating, not another figure" \
    [expr {[string first $want $gf] >= 0}] $gf
# The ladder itself, band by band, on the boundaries: the words a reader sees
# are drawn from the performance rating, so their edges are part of the
# contract, not an implementation detail.
foreach {lo hi word} {
    1       799     {beginner}
    800     1199    {improver}
    1200    1599    {club player}
    1600    1999    {advanced club player}
    2000    2199    {expert}
    2200    2400    {master}
    2401    2900    {grandmaster}
} {
    check "a $lo-$hi performance rating reads \"$word\"" \
        [expr {[::reviewcoach::levelBand $lo] eq $word \
            && [::reviewcoach::levelBand $hi] eq $word}] \
        "[::reviewcoach::levelBand $lo] / [::reviewcoach::levelBand $hi]"
}
checkEq "no rating, no words" [::reviewcoach::levelBand 0] ""

# The combined summary's common-error statement names one thing that would have
# improved the weaker side's play, and it must come from the facts rather than
# from the rule's own example: the example was copied verbatim into a game where
# nothing was hanging. It generalises about the weaker side's errors, so the
# facts have to show more than one: a single "costliest error" fact turned the
# answer into a recitation of that move, which the scoresheet already annotates.
check "the game facts list the weaker side's errors" \
    [expr {[string first "the errors by White" $gf] >= 0}] $gf
check "each with the opponent's answer, named once in the heading" \
    [expr {[string first "each with Black's answer:" $gf] >= 0}] $gf
check "and every listed error carries its answer" \
    [expr {[string first "answered:" $gf] >= 0}] $gf
check "and no single error is labelled the costliest" \
    [expr {[string first "costliest error" $gf] < 0}] $gf

# The list is the weaker side's, and the cap is applied after that side's errors
# are picked out: a cap taken across both sides let the stronger side's errors
# fill it and left the weaker side with nothing to generalise about.
# White holds six errors and Black one. The fixture's errors carry no per-move
# loss in the side summary, so both sides rate alike and the tie names Black the
# weaker side: capping before the side is chosen would fill the list with White's
# six and leave Black nothing, which is the bug this checks.
set manyMoves {}
for {set mply 1} {$mply <= 14} {incr mply} {
    set mm [mv $mply [expr {$mply % 2 ? "white" : "black"}] e2e4 good 20 20]
    if {$mply % 2 == 1 && $mply <= 11} {
        dict set mm classification blunder
        dict set mm eval_after_white 900
        dict set mm cp_loss 880
    }
    if {$mply == 12} {
        dict set mm classification mistake
        dict set mm eval_after_white -900
        dict set mm cp_loss 880
    }
    lappend manyMoves $mm
}
set manyFacts [::reviewcoach::gameFacts $manyMoves [dict create result 0-1]]
set weakerWord ""
regexp {the weaker side: (White|Black)} $manyFacts -> weakerWord
checkEq "the weaker side is named, and it is the side with one error" $weakerWord Black
check "and the errors listed are that side's, not the stronger side's six" \
    [expr {[string first "the errors by $weakerWord" $manyFacts] >= 0}] $manyFacts

# A punishment that finishes the game says so. The summary used to be told only
# about material, and reported "Black won a pawn" for a game lost to a mate that
# came three moves earlier.
puts "\nthe punishment that ends the game"

set mateFen "rnbqkbnr/pppp1ppp/8/4p3/8/5P2/PPPPP1PP/RNBQKBNR w KQkq - 0 2"
set blunder [dict create ply 3 side white played g2g4 classification blunder \
    fen_before $mateFen fen_after $::startFen \
    eval_before_white 20 eval_after_white -9000 \
    eval_before_cp 20 eval_after_cp -9000 cp_loss 9000 \
    player_before 20 player_after -9000 best_uci d2d4 best_san d4]
# The reply after the blunder carries the mate; withPunish copies its line onto
# the turn as punish_pv, which is what the summary reads.
set mating [dict create ply 4 side black played d8h4 classification best \
    fen_before $::startFen fen_after $::startFen \
    eval_before_white -9000 eval_after_white -9000 \
    best_pv {d8h4} best_uci d8h4]
set game [dict create result 0-1 opening "Test"]
set withP [::reviewcoach::withPunish [list $blunder $mating]]
set mf [::reviewcoach::summaryFacts $withP [dict create result 0-1]]
# The line is the engine's, and the fact says so: the opponent may have answered
# with something else, and the summary must not present a line the game never
# entered as what happened. The moves of that line are not printed - the
# scoresheet has them; the mate is what the summary needs to know.
check "the punishment according to the engine is in the summary facts" \
    [expr {[string first "the punishment according to the engine ends in checkmate" $mf] >= 0}] $mf
check "and no fact calls it the line the game played" \
    [expr {[string first "the line after the move played" $mf] < 0}] $mf
check "and no fact recites the engine's moves" \
    [expr {![regexp -- {\m[a-h][1-8][a-h][1-8]\M} $mf]}] $mf
# A mate is named only when the engine's own line ends in one: the punishment facts
# carry no threat of their own, measured off the board.
check "no punishment fact claims a mate the engine's line does not show" \
    [expr {[string first "threatens mate" $mf] < 0}] $mf
check "and the mate it ends in is a fact the summary can state" \
    [expr {[lsearch -exact [split $mf "\n"] {the punishment according to the engine ends in checkmate}] >= 0}] $mf

# The turning point is the error that began the collapse, not the later move
# that crossed a threshold. The shape is a real game: the queen blunder leaves
# Black on 13%, and a second error three moves later drops it under 10%.
puts "\nthe move the game turned on"

proc turningMove {ply side cls before after} {
    set pb [expr {$side eq "white" ? $before : -$before}]
    set pa [expr {$side eq "white" ? $after : -$after}]
    return [dict create ply $ply side $side classification $cls \
        eval_before_white $before eval_after_white $after \
        eval_before_cp $before eval_after_cp $after \
        player_before $pb player_after $pa]
}
set story {}
for {set ply 1} {$ply <= 32} {incr ply} {
    lappend story [turningMove $ply [expr {$ply % 2 ? "white" : "black"}] best 0 0]
}
lappend story [turningMove 33 black blunder 0 504]
lappend story [turningMove 34 white best 504 552]
lappend story [turningMove 35 black best 552 538]
lappend story [turningMove 36 white best 538 586]
lappend story [turningMove 37 black inaccuracy 586 772]
lappend story [turningMove 38 white best 772 815]
set turn [::reviewcoach::turningMove $story]
checkEq "the turning move is the blunder that started the collapse" \
    [dict get $turn ply] 33
checkEq "and it is the loser's move" [dict get $turn side] black

# The scan starts AFTER the last position the loser was still in the game, not
# at it. A move that left the loser on 36% has not crossed the line; naming it
# as the move the game turned on points the reader at an error from a position
# the game was not yet lost from. The records alternate sides by ply parity, the
# way a real game does.
puts "\nthe scan starts after the last competitive position"

set crossed {}
set prev 0
foreach {ply side cls ev} {21 white best 0  22 black mistake -100  23 white blunder -900  24 black best -900} {
    lappend crossed [turningMove $ply $side $cls $prev $ev]
    set prev $ev
}
checkEq "the turning move is the error that crossed the line, not the one before it" \
    [dict get [::reviewcoach::turningMove $crossed] ply] 23

# An intervening recovery cannot reintroduce an obsolete error: the earlier
# marker is the last contestable position, and here that is five moves before
# the collapse, past a decisive lead that the loser then gave back.
set recovery {}
set ply 20
set prev 0
foreach ev {0 150 -900 -900 -900 -900 -900 900} {
    incr ply
    set side [expr {$ply % 2 ? "white" : "black"}]
    set cls [expr {$ply == 22 || $ply == 28 ? "blunder" : "best"}]
    lappend recovery [turningMove $ply $side $cls $prev $ev]
    set prev $ev
}
checkEq "a recovery before the collapse does not name an obsolete error" \
    [dict get [::reviewcoach::turningMove $recovery] ply] 28

# The same shape with the loser's lead in the middle: White-relative 0, +900,
# -900, -900, -900, +900. Black errs at 22 and White takes a decisive lead;
# White errs at 23 and Black takes it back; Black errs at 26 and gives it back.
# The balance marker sits at ply 21 and the win-chance marker at ply 25, so
# without the bound the scan would start at ply 22 and name the error that gave
# White the first lead, not the one that lost Black the lead it held at plies
# 23-25. The scan may not start before the first position of the lead it is
# measuring against, so it names 26.
puts "\nthe scan starts inside the lead that was given back"

set gaveItBack {}
set ply 20
set prev 0
foreach ev {0 900 -900 -900 -900 900} {
    incr ply
    set side [expr {$ply % 2 ? "white" : "black"}]
    # 23 swings 1800 points for White, so it is no `best` move either.
    set cls [expr {$ply == 22 || $ply == 23 || $ply == 26 ? "blunder" : "best"}]
    lappend gaveItBack [turningMove $ply $side $cls $prev $ev]
    set prev $ev
}
checkEq "the turning move is the error that gave the lead back" \
    [dict get [::reviewcoach::turningMove $gaveItBack] ply] 26
checkEq "and it is the loser's move" \
    [dict get [::reviewcoach::turningMove $gaveItBack] side] black

# A decisive lead that appears before the loser regained 20% decides the game
# there. The fixture below is written in plies, and the fact this block checks
# speaks the scoresheet's move numbers - (ply + 1) / 2 - so both units are named
# here: Black errs at ply 30 (move 15) and White is at +900; that lead never
# ends, though Black climbs back to 25% (the eval falls to +250 - still a White
# lead, so the turn list does not close it) and errs again at ply 60 (move 30).
# Searched from the loser's last competitive ply the window ran on to that later
# error and named it, three moves after the game was sealed; searched from the
# seal it stops at ply 30, so the answer is the error after the last competitive
# ply and not the one that came after the game was decided.
puts "\nthe window ends at the seal, not at a later lead"

set sealedGame {}
set prev 0
for {set ply 20} {$ply <= 64} {incr ply} {
    set side [expr {$ply % 2 ? "white" : "black"}]
    if {$ply <= 29} {
        set ev 0 ; set cls best
    } elseif {$ply == 30} {
        set ev 900 ; set cls blunder
    } elseif {$ply == 60} {
        set ev 1500 ; set cls blunder
    } else {
        set ev [expr {$ply < 60 ? 250 : 1500}] ; set cls best
    }
    lappend sealedGame [turningMove $ply $side $cls $prev $ev]
    set prev $ev
}
set st [::reviewcoach::turningMove $sealedGame]
checkEq "the turning move is the error after the last competitive ply" [dict get $st ply] 30
checkEq "and it is the loser's move" [dict get $st side] black
check "and not the error Black made after the game was decided" \
    [expr {[dict get $st ply] != 60}]
# The seal is the one `turnFacts` names, read from the same turn list, so the
# summary's sentence and the turn line name the same move.
set stFacts [join [::reviewcoach::turnFacts $sealedGame] "\n"]
check "the turns fact seals the game at the same move" \
    [expr {[string first "sealed for White with a decisive lead from move 15" $stFacts] >= 0}] $stFacts

# The same game with the seal a strong move by the winner: the loser's only
# error comes after the seal, so there is no turning move - and the summary may
# not fall back to that error, or its own turn line would name a move made after
# the game was decided while its turns fact says the game was sealed before it.
# Pinned on the owner's game once it is built, below.

# ── the owner's game: the first error of the collapse, not the last nail ─────
#
# Hornet Open round 2, 2026-12-05, White lost. The review summarised it as
# turning on 37.Ke4 - the move that walked into a forced mate - while its own
# middlegame and endgame paragraphs put the collapse at 26.Ne3. Three things
# made that possible and all three are pinned here:
#
#  * in a decided position `contestion` is 0, so every candidate's significance
#    is 0 and the scan fell through to the move that crossed the 10% line;
#  * the win-chance line alone starts the collapse a move late (26...Rh7 leaves
#    the loser on 20.3%), which names 27.Kg3 - an error in a lost position;
#  * nothing stopped the answer from being a move made after the game was
#    already decided (|cp| >= 800), which is where 37.Ke4 sits.
#
# The fixture is this game's own plies with the review's own figures, so the
# answer is the move the review's prose named, not a number chosen to fit.
puts "\nthe turning move in the owner's game"

set hornetUci "e2e4 d7d6 f1c4 g8f6 d2d3 c7c6 a2a4 e7e5 f2f4 c8g4 g1f3 f8e7 h2h3 g4f3 \
d1f3 b8d7 b1c3 a7a6 f4f5 b7b5 a4b5 a6b5 a1a8 d8a8 c4b3 d7c5 e1g1 c5b3 c2b3 e8g8 \
g2g4 b5b4 c3e2 f6d7 g4g5 a8e8 f5f6 e7d8 f6g7 g8g7 e2g3 g7h8 g3f5 e8e6 h3h4 f7f6 \
g5g6 h7g6 g1h2 f8f7 f5e3 f7h7 h2g3 d7c5 e3g4 f6f5 e4f5 d8h4 g3g2 g6f5 f3f5 e6f5 \
f1f5 c5d3 c1d2 h8g7 d2g5 h4g5 f5g5 g7f7 g2f3 h7h3 f3e4 d6d5"
set hornetSan "e4 d6 Bc4 Nf6 d3 c6 a4 e5 f4 Bg4 Nf3 Be7 h3 Bxf3 Qxf3 Nbd7 Nc3 a6 \
f5 b5 axb5 axb5 Rxa8 Qxa8 Bb3 Nc5 O-O Nxb3 cxb3 O-O g4 b4 Ne2 Nd7 g5 Qe8 f6 Bd8 \
fxg7 Kxg7 Ng3 Kh8 Nf5 Qe6 h4 f6 g6 hxg6 Kh2 Rf7 Ne3 Rh7 Kg3 Nc5 Ng4 f5 exf5 Bxh4+ \
Kg2 gxf5 Qxf5 Qxf5 Rxf5 Nxd3 Bd2 Kg7 Bg5 Bxg5 Rxg5+ Kf7 Kf3 Rh3+ Ke4 d5+"
set hornetRows {
    {Excellent 22} {Excellent 34} {Good 3} {Best 0} {Excellent -5}
    {Excellent 14} {Inaccuracy -44} {Inaccuracy 36} {Inaccuracy -35}
    {Good 0} {Best 7} {Mistake 196} {Mistake 82} {Best 83}
    {Best 66} {Excellent 80} {Good 48} {Inaccuracy 112}
    {Inaccuracy 28} {Best 21} {Inaccuracy -70} {Best -77}
    {Best -72} {Best -76} {Great -74} {Best -72} {Excellent -77}
    {Excellent -77} {Best -75} {Excellent -50} {Excellent -55}
    {Best -51} {Excellent -68} {Inaccuracy 0} {Best -9}
    {Inaccuracy 65} {Best 75} {Best 63} {Best 62} {Best 68}
    {Best 70} {Best 76} {Best 69} {Excellent 91} {Excellent 80}
    {Best 85} {Mistake -27} {Best -18} {Inaccuracy -124}
    {Best -138} {Mistake -311} {Best -371} {Inaccuracy -549}
    {Good -504} {Excellent -556} {Inaccuracy -484} {Excellent -523}
    {Best -568} {Best -575} {Best -594} {Best -599} {Best -586}
    {Best -568} {Good -592} {Good -652} {Best -657}
    {Inaccuracy -894} {Inaccuracy -696} {Best -685} {Best -697}
    {Excellent -715} {Best -725} {Inaccuracy -10000} {Best -10000}
}
proc playedGame {uci sans rows} {
    set pos [::chessboard::fromFen $::startFen]
    set out {}
    set prev 0
    set ply 0
    foreach u $uci s $sans {
        incr ply
        lassign [lindex $rows [expr {$ply - 1}]] cls cp
        set side [expr {$ply % 2 ? "white" : "black"}]
        set fb [::chessboard::toFen $pos]
        set pos [::chessboard::makeMove $pos $u]
        set fa [::chessboard::toFen $pos]
        lappend out [dict create ply $ply side $side san $s played $u \
            fen_before $fb fen_after $fa classification [string tolower $cls] \
            eval_before_white $prev eval_after_white $cp \
            eval_before_cp $prev eval_after_cp $cp \
            player_before [expr {$side eq "white" ? $prev : -$prev}] \
            player_after [expr {$side eq "white" ? $cp : -$cp}]]
        set prev $cp
    }
    return $out
}
set hornet [playedGame $hornetUci $hornetSan $hornetRows]
set ht [::reviewcoach::turningMove $hornet]
checkEq "the game turned on 26.Ne3" [list [dict get $ht ply] [dict get $ht side] [dict get $ht san]] \
    {51 white Ne3}
check "and not on the move that walked into mate (37.Ke4)" \
    [expr {[dict get $ht ply] != 73}]
# The cross-check with the turns fact: the decisive lead (|cp| >= 800) appears at
# 34.Bg5, so no move after it can be the move that decided the game.
set decided 0
foreach hm $hornet {
    if {abs([dict get $hm eval_after_cp]) >= 800} { set decided [dict get $hm ply] ; break }
}
checkEq "the decisive lead the turns fact names starts at 34.Bg5" $decided 67
check "the turning move comes before it" [expr {[dict get $ht ply] < $decided}]

# The phase blocks are built from a different selection (phase + label), and the
# change must not move them: the middlegame still names 24.g6 and 26.Ne3.
set phases [::reviewreport::phaseSplit $hornet]
set midFacts [::reviewcoach::phaseFacts $hornet middlegame]
check "the middlegame facts still name 24.g6" \
    [expr {[string first "move 24, White" $midFacts] >= 0}] $midFacts
check "and 26.Ne3" [expr {[string first "move 26, White" $midFacts] >= 0}]
# The summary's turn line and the turns line now agree on the same stretch of the
# game, rather than the summary naming a move inside the lost endgame.
set hornetSummary [::reviewcoach::summaryFacts $hornet [dict create result 0-1 opening Test]]
check "the summary's turn line names 26.Ne3" \
    [expr {[string first "the game turned here: 26.Ne3" $hornetSummary] >= 0}] \
    [string range $hornetSummary 0 200]
check "and the turns fact seals the game later, at move 34" \
    [expr {[string first "sealed for Black with a decisive lead from move 34" $hornetSummary] >= 0}]

# The owner's game with every error before the seal erased: the only errors left
# are ones White made after the game was decided (34...Nc5's inaccuracy and the
# mate), so there is no turning move - and the summary may not fall back to one
# of them, or its turn line would name a move made after the seal while its own
# turns fact says the game was sealed at move 34.
set lateOnly {}
foreach lm $hornet {
    if {[dict get $lm ply] <= 67} {
        lappend lateOnly [dict replace $lm classification best]
    } else {
        lappend lateOnly $lm
    }
}
checkEq "with no error before the seal there is no turning move" \
    [::reviewcoach::turningMove $lateOnly] ""
set lateSummary [::reviewcoach::summaryFacts $lateOnly [dict create result 0-1 opening Test]]
check "and the summary names no move the game turned on" \
    [expr {[string first "the game turned here" $lateSummary] < 0}] \
    [string range $lateSummary 0 300]

# And the QUESTION may not demand one either: "name the move the game turned on
# and what it cost" and "name nothing FACTS does not" cannot both be obeyed when
# FACTS names no turning move, so the requirement is conditional on the fact.
set lateDoc [::reviewcoach::factsDocument $lateOnly [dict create result 0-1 opening Test]]
check "a document with no turn says so" \
    [expr {[string first "the game turned here" $lateDoc] < 0}]
set lateRules [::reviewcoach::summaryRules 0]
set lateAsk [::reviewcoach::summaryAsk 0]
check "the rules ask for no turning move when there is none" \
    [expr {[string first "Name the move FACTS marks" $lateRules] < 0}] $lateRules
check "and say none is there" \
    [expr {[string first "names no move the game turned on" $lateRules] >= 0}] $lateRules
check "the ask demands no turning move when there is none" \
    [expr {[string first "must name the move the game turned on" $lateAsk] < 0}] $lateAsk
check "and no cost for one" \
    [expr {[string first "what it cost" $lateAsk] < 0}] $lateAsk
# The positive case is unchanged: a document that carries the turn line still
# asks for it, and the prompt decides from the document it is sent with.
check "the rules still ask for the turn when FACTS names one" \
    [expr {[string first "Name the move FACTS marks" [::reviewcoach::summaryRules]] >= 0}]
check "the ask still demands its cost when FACTS names one" \
    [expr {[string first "must name the move the game turned on and what it cost" [::reviewcoach::summaryAsk]] >= 0}]
set turnDoc [::reviewcoach::factsDocument $moves $gfgame]
check "a prompt built from a document with a turn still asks for it" \
    [expr {[string first "must name the move the game turned on" [::reviewcoach::summaryPrompt $turnDoc]] >= 0}]
check "and one built from a document without a turn asks for none" \
    [expr {[string first "names no move the game turned on" [::reviewcoach::summaryPrompt $lateDoc]] >= 0}]
# The batch sends the rules and the ask separately, so both halves of the same
# question have to be the turn-less ones - a batch that sent one of each would
# ask the model to name a move the facts do not have.
set lateBatch {}
foreach item [::reviewcoach::buildPrompts $lateOnly [dict create result 0-1 opening Test]] {
    if {[dict get $item kind] ne "summary"} continue
    set lateBatch $item
}
check "the batch's summary rules match its ask" \
    [expr {[string first "names no move the game turned on" [dict get $lateBatch rules]] >= 0
        && [string first "names no move the game turned on" [dict get $lateBatch ask]] >= 0}] $lateBatch

# ── whose error the turn line names ─────────────────────────────────────────
#
# The side the line may name comes from the EVALUATION, not from the result: a
# player resigns or flags in a won position and a draw is agreed one move from
# mate, so the result is the record of an event, not a statement of who was
# winning. Three steps decide the side - the side behind at the seal, else the
# sign of the final eval, else no side at all - and the result enters none of
# them: a decisive result the eval contradicts does not silence the line, it is
# simply not read, so the line still names the move that threw the win. The
# fallback draws from every error by either side while the scan names only the
# named side's, so a line that named the wrong side would also hand
# `punishmentFacts` a punishment for a move that decided nothing.
#
# These fixtures are the same eight plies of a Ruy Lopez with synthetic figures -
# a shape (who was winning, where the lead was held, who slipped), not a game's
# record.
puts "\nwhose error the game turned on"

set ruyUci "e2e4 e7e5 g1f3 b8c6 f1b5 a7a6 b5a4 g8f6"
set ruySan "e4 e5 Nf3 Nc6 Bb5 a6 Ba4 Nf6"
proc ruyGame {rows} { return [playedGame $::ruyUci $::ruySan $rows] }

# Black's error on move 3 loses the game: +900 from ply 6 to the end, so the
# seal names Black and White's earlier slip (a quiet 30 -> 30 line) cannot be
# the turn. The result here is a DRAW agreed in that decided position: the
# record says nobody lost, the evaluation says Black did, and the result does
# not move the side - it only vetoes a line it contradicts, and a draw
# contradicts nothing.
set sealedDraw [ruyGame {
    {Best 20} {Best 20} {Best 20} {Best 20}
    {Best 30} {Blunder 900} {Best 900} {Best 900}
}]
checkEq "the side behind at the seal is the losing side" \
    [::reviewcoach::losingSide $sealedDraw 1-0] black
checkEq "and an agreed draw in that position does not move it" \
    [::reviewcoach::losingSide $sealedDraw 1/2-1/2] black
set sealSum [::reviewcoach::summaryFacts $sealedDraw [dict create result 1/2-1/2 opening Test]]
check "a game decided on the board names the move that decided it, drawn result or not" \
    [expr {[string first "the game turned here: 3...a6" $sealSum] >= 0}] \
    [string range $sealSum 0 400]

# The same seal with the result agreeing: White wins, and White's own slip
# (500 -> 400) is inside the window while Black never errs, so no line is
# written at all.
set winnerSlip [ruyGame {
    {Best 480} {Best 480} {Best 500} {Best 500}
    {Inaccuracy 400} {Best 400} {Best 900} {Best 900}
}]
checkEq "the side behind at the seal of a decisive game" \
    [::reviewcoach::losingSide $winnerSlip 1-0] black
set slipSum [::reviewcoach::summaryFacts $winnerSlip [dict create result 1-0 opening Test]]
check "a winner's own error is never the move the game turned on" \
    [expr {[string first "the game turned here" $slipSum] < 0}] \
    [string range $slipSum 0 300]

# The same game with one black error inside the window: the losing side's own
# error is what the line names, not nothing - and an unspecified result reads
# the same side, since the seal is not the result's to name.
set loserErr [ruyGame {
    {Best 480} {Best 480} {Best 500} {Best 500}
    {Inaccuracy 400} {Blunder 700} {Best 900} {Best 900}
}]
set errSum [::reviewcoach::summaryFacts $loserErr [dict create result 1-0 opening Test]]
check "the loser's own error is named" \
    [expr {[string first "the game turned here: 3...a6" $errSum] >= 0}] \
    [string range $errSum 0 300]
set starSum [::reviewcoach::summaryFacts $loserErr [dict create result "*" opening Test]]
check "and an unspecified result names the same error" \
    [expr {[string first "the game turned here: 3...a6" $starSum] >= 0}]

# No seal at all - the game was never decided by a lead that held - so the sign
# of the final eval decides: White was worse throughout and White's error on
# move 2 is the turn.
set noSeal [ruyGame {
    {Best -20} {Best -20} {Blunder -300} {Best -320}
    {Best -380} {Best -400} {Best -420} {Best -430}
}]
checkEq "no seal leaves the losing side to the final eval" \
    [::reviewcoach::losingSide $noSeal "*"] white
checkEq "and a decisive result that agrees with it changes nothing" \
    [::reviewcoach::losingSide $noSeal 0-1] white
set noSealSum [::reviewcoach::summaryFacts $noSeal [dict create result 0-1 opening Test]]
check "and White's own error is the move the line names" \
    [expr {[string first "the game turned here: 2.Nf3" $noSealSum] >= 0}] \
    [string range $noSealSum 0 400]

# The owner's example: White reaches a winning eval and resigns, so the result
# says Black won 0-1. The review is about the game, not the players: the
# resignation is a player decision and does not move where the game turned, so
# the line still names the move that threw the win and says nothing about the
# resignation. That move is Black's inaccuracy on move 2, and the evaluation is
# what names it: the score rises 40 -> 300 at that ply - Black's own position
# falling from level to three pawns down - and not again until White's lead
# arrives at move 4. The drop is why the fixture tests an eval-based selection
# rather than a classification: with 40 -> 40 the ply showed no loss at all and
# only the fallback could have reached it.
set resignedWon [ruyGame {
    {Best 20} {Best 20} {Best 40} {Inaccuracy 300}
    {Best 300} {Best 320} {Best 900} {Best 900}
}]
checkEq "a resignation in a won position names the side the eval names" \
    [::reviewcoach::losingSide $resignedWon 0-1] black
checkEq "and the result does not change it" \
    [::reviewcoach::losingSide $resignedWon "*"] black
set resSum [::reviewcoach::summaryFacts $resignedWon [dict create result 0-1 opening Test]]
check "a resignation in a won position still writes the turn line" \
    [expr {[string first "the game turned here" $resSum] >= 0}] \
    [string range $resSum 0 400]
check "and it names the move that threw the win" \
    [expr {[string first "the game turned here: 2...Nc6" $resSum] >= 0}] \
    [string range $resSum 0 400]
check "and says nothing about the resignation" \
    [expr {![regexp -nocase {resign} $resSum]}] $resSum

# The other shape of the same contradiction: the evaluation says BLACK was
# winning to the end (-900) and the result says White won. The eval is the
# evidence, so the line names White's slip at move 3 - the move that threw the
# game - and the result is not consulted.
set disagree [ruyGame {
    {Best -20} {Best -20} {Best -40} {Best -40}
    {Inaccuracy -300} {Best -900} {Best -900} {Best -900}
}]
checkEq "a decisive result against the eval does not silence the side" \
    [::reviewcoach::losingSide $disagree 1-0] white
set disSum [::reviewcoach::summaryFacts $disagree [dict create result 1-0 opening Test]]
check "and the turn line is still written" \
    [expr {[string first "the game turned here: 3." $disSum] >= 0}] \
    [string range $disSum 0 300]

# A draw with a big swing: White reached +900 and gave it back, so no decisive
# lead held to the end and the final eval is level. Both sides stay, and the
# line names the move that threw the win - worded so that it calls neither side
# a winner or a loser, because the side that was winning lost the win.
set drawn [ruyGame {
    {Best 20} {Best 20} {Best 900} {Best 900}
    {Blunder 0} {Best 0} {Best 0} {Best 0}
}]
checkEq "a level final eval names no side" [::reviewcoach::losingSide $drawn 1/2-1/2] ""
set drawSum [::reviewcoach::summaryFacts $drawn [dict create result 1/2-1/2 opening Test]]
check "a drawn game still names the move that threw the win" \
    [expr {[string first "the game turned here: 3.Bb5" $drawSum] >= 0}] \
    [string range $drawSum 0 400]
check "and a drawn game calls neither side a winner or a loser" \
    [expr {![regexp -nocase {\m(winners?|losers?)\M} $drawSum]}] $drawSum

# The bot's shape (PR review round 10): Black errs at move 2, White's third move
# hands him a decisive lead, and Black then bleeds it back a little at a time
# while White holds the score - so every Black move after the lead classifies
# `good`, the scan finds nothing inside its window, and the fallback used to
# reach back to the error Black recovered from and name it. The lead is given
# back (the eval ends 200 for White), so the fallback stops there: no turn line
# at all, because no move in the final collapse is what lost the game.
#
# The second game is the same eight plies with the lead held to the end. The
# bound is a lead the loser GAVE BACK, not any lead, so here it changes nothing:
# the same move is still named. Without that distinction a bound at the lead
# would silence the resignation fixture too.
set gaveBackLead [ruyGame {
    {Best 20} {Best 20} {Best 40} {Inaccuracy 300}
    {Blunder -900} {Best -600} {Best -300} {Best 200}
}]
checkEq "a lead the loser gave back leaves the side to the final eval" \
    [::reviewcoach::losingSide $gaveBackLead 1-0] black
checkEq "the lead the loser gave back is the ply it began at" \
    [::reviewcoach::gaveBackPly $gaveBackLead black] 5
set gaveBackSum [::reviewcoach::summaryFacts $gaveBackLead \
    [dict create result 1-0 opening Test]]
check "an error before a lead the loser gave back is not the move the game turned on" \
    [expr {[string first "the game turned here" $gaveBackSum] < 0}] \
    [string range $gaveBackSum 0 400]
check "and the facts still say where the lead was and that it went" \
    [expr {[string first "a decisive lead for Black from move 3" $gaveBackSum] >= 0 \
        && [string first "White ahead from move 4" $gaveBackSum] >= 0}] \
    [string range $gaveBackSum 0 400]

set heldLead [ruyGame {
    {Best 20} {Best 40} {Inaccuracy -300} {Best -300}
    {Best -900} {Best -900} {Best -900} {Best -900}
}]
checkEq "a decisive lead that held to the end is the seal, not a lead given back" \
    [::reviewcoach::gaveBackPly $heldLead white] ""
set heldSum [::reviewcoach::summaryFacts $heldLead [dict create result 0-1 opening Test]]
check "so the error before it is still the move the game turned on" \
    [expr {[string first "the game turned here: 2.Nf3" $heldSum] >= 0}] \
    [string range $heldSum 0 400]

# A game the review could not score: no eval anywhere, so no seal, no final eval
# to read a side from, and no cost to rank an error by. None of the facts above
# can be stated, and an unranked error is not "the costliest error".
set noEval {}
# `mv`, not `m`: a bare `foreach` at file scope writes the GLOBAL `m` the later
# "the same input gives the same facts" checks compare against.
foreach mv [ruyGame {
    {Best 0} {Blunder 0} {Best 0} {Inaccuracy 0}
    {Best 0} {Best 0} {Best 0} {Best 0}
}] {
    # Every scored field empty, which is what a review that could not reach an
    # engine leaves behind - the keys are there, the numbers are not.
    foreach k {eval_before_white eval_after_white eval_before_cp eval_after_cp
               player_before player_after} {
        dict set mv $k ""
    }
    lappend noEval $mv
}
checkEq "a game with no eval data names no side" \
    [::reviewcoach::losingSide $noEval 1-0] ""
checkEq "and no turn" [::reviewcoach::turningMove $noEval 1-0] ""
set noEvalSum [::reviewcoach::summaryFacts $noEval [dict create result 1-0 opening Test]]
check "and writes no turn line" \
    [expr {[string first "the game turned here" $noEvalSum] < 0}] \
    [string range $noEvalSum 0 300]

# ── the punishment's cost, read where the exchange settles ───────────────────
#
# The reported game (2026-12-05): 16.Nb5 axb5 17.Bxb5 Kf8 18.a5 Rxa5 19.Rxa5
# Qxa5. The old window was the turning ply + 6, which closed one ply before a
# recapture (White's temporary rook counted as won) or six plies out, where the
# a-pawn of the NEXT error was charged to this move. The walk stops at the first
# ply after the turn whose move is neither a capture nor a check - Kf8 here.
#
# This fixture has the same shape: the knight goes to b5, the a6 pawn takes it,
# the bishop takes that pawn back, and the king moves. The pawn that falls at
# ply 6 belongs to a second error (a2a4), which is what a six-ply window would
# have charged to the knight move.
puts "\nthe punishment is measured where the exchange settles"

proc walkedGame {fen moves} {
    set out {}
    set cur $fen
    set ply 0
    foreach spec $moves {
        lassign $spec side uci cls before after
        incr ply
        set nxt [::chessboard::toFen [::chessboard::makeMove \
            [::chessboard::fromFen $cur] $uci]]
        lappend out [dict create ply $ply side $side played $uci classification $cls \
            fen_before $cur fen_after $nxt \
            eval_before_white $before eval_after_white $after \
            eval_before_cp $before eval_after_cp $after \
            cp_loss [expr {abs($before - $after)}]]
        set cur $nxt
    }
    return $out
}

# Black: rook a8, king h8, pawns a6 and e6. White: king b1, knight d4, bishop
# d3, pawns a2 b2 f2 g2 h2.
set captureGame [walkedGame {r6k/7p/p3p3/8/3N4/3B4/PP3PPP/1K6 w - - 0 1} {
    {white d4b5 blunder 30 -170}
    {black a6b5 best -170 -170}
    {white d3b5 best -170 -170}
    {black h8g8 best -170 -170}
    {white a2a4 inaccuracy -170 -210}
    {black a8a4 best -210 -210}
    {white b1c1 best -210 -210}
}]
checkEq "the exchange settles on the first quiet move after it" \
    [dict get [::reviewcoach::settledMove $captureGame 1] ply] 4
set capFacts [::reviewcoach::punishmentFacts [lindex $captureGame 0] $captureGame]
check "the material is the cost of the knight move" \
    [expr {[lsearch -exact $capFacts {net material after the punishment: Black won a knight for a pawn}] >= 0}] $capFacts
# The a4 pawn falls at ply 6, so a six-ply window would say "Black won a knight"
# - the same verdict, for a pawn nobody had lost yet at the settled position.
# The point of the pin is that the number comes from the settled ply, so the
# window is asserted directly: the fact equals the swing into the quiet ply.
checkEq "and it is the swing into the settled position" \
    [::facts::materialSwing [dict get [lindex $captureGame 0] fen_before] \
        [dict get [lindex $captureGame 3] fen_after]] {Black won a knight for a pawn}
# A material fact is not the outcome on its own: the balance moves with the
# evals, and both ends are the vocabulary the phase facts already use.
check "the balance before and after is a fact too" \
    [expr {[lsearch -exact $capFacts {balance after the punishment: level -> Black somewhat better}] >= 0}] $capFacts

# A positional turning point has no material to name at all, and a block with a
# move and a reply and no consequence is what the model fills in itself.
puts "\na quiet punishment gets a balance line"

set quietGame [walkedGame $::startFen {
    {white e2e4 best 20 20}
    {black e7e5 best 20 20}
    {white g1f3 blunder 20 -400}
    {black b8c6 best -400 -400}
    {white f1c4 best -400 -400}
}]
set quietFacts [::reviewcoach::punishmentFacts [lindex $quietGame 2] $quietGame]
check "no material line is invented where nothing was taken" \
    [expr {[string first "net material after the punishment" $quietFacts] < 0}] $quietFacts
check "and the balance is the consequence instead" \
    [expr {[lsearch -exact $quietFacts {balance after the punishment: level -> Black clearly better}] >= 0}] $quietFacts

# The balance line's left end is the assessment of the eval before the move, not
# the token "level": every fixture above starts level, so a hardcoded word passed
# them all and the fact would have said "level" for a side already three pawns up.
puts "\nthe balance line reads both ends"

set aheadGame [walkedGame $::startFen {
    {white e2e4 best 120 120}
    {black e7e5 best 120 120}
    {white g1f3 blunder 120 -400}
    {black b8c6 best -400 -400}
    {white f1c4 best -400 -400}
}]
set aheadFacts [::reviewcoach::punishmentFacts [lindex $aheadGame 2] $aheadGame]
check "the left end is the assessment before the move, not a fixed word" \
    [expr {[lsearch -exact $aheadFacts {balance after the punishment: White somewhat better -> Black clearly better}] >= 0}] $aheadFacts

# A window that never settles has no position after the punishment, and the turn
# carries its own eval_after_white - the position after the mistake, before the
# reply. Reading that end of the balance labelled the mistake's own change as
# the punishment's result, so the balance is omitted where the material is: both
# facts are read at the same settled position.
puts "\nan unsettled punishment states neither material nor balance"

# A rolling exchange twelve plies long: each ply takes the piece the ply before
# it put on d5, so the walk uses its whole window with material still moving.
# The game goes on past the window (the king steps away on ply 14), which is
# what makes the empty answer right: the position is not final and twelve
# plies of it are a snapshot, not a settled exchange.
set rollingMoves {
    {white g1h2 blunder 30 -170}
    {white e4d5 best -170 -170}
    {black e6d5 best -170 -170}
    {white c3d5 best -170 -170}
    {black f6d5 best -170 -170}
    {white c4d5 best -170 -170}
    {black d8d5 best -170 -170}
    {white d1d5 best -170 -170}
    {black a5d5 best -170 -170}
    {white h1d5 best -170 -170}
    {black b7d5 best -170 -170}
    {white f4d5 best -170 -170}
    {black e5d5 best -170 -170}
    {black d5e5 best -170 -170}
}
set rollingGame [walkedGame {3q4/1b6/4pn2/r2pk3/2B1PN2/2N5/8/3R2KQ w - - 0 1} $rollingMoves]
checkEq "a twelve-ply exchange leaves no settled position" \
    [::reviewcoach::settledMove $rollingGame 1] ""
set rollingFacts [::reviewcoach::punishmentFacts [lindex $rollingGame 0] $rollingGame]
check "so no material is stated" \
    [expr {[string first "net material after the punishment" $rollingFacts] < 0}] $rollingFacts
check "and no balance either, though the turn carries both evals" \
    [expr {[string first "balance after the punishment" $rollingFacts] < 0}] $rollingFacts

# The same exchange with the game ENDING on the window's last ply: no record
# follows it, so nothing can change the material any more and the last position
# walked is the settled one. A game ending one ply earlier always answered this
# way; only the window's own edge answered empty.
set finalGame [walkedGame {3q4/1b6/4pn2/r2pk3/2B1PN2/2N5/8/3R2KQ w - - 0 1} \
    [lrange $rollingMoves 0 12]]
checkEq "a game that ends inside the window settles on its last position" \
    [dict get [::reviewcoach::settledMove $finalGame 1] ply] 13
set finalFacts [::reviewcoach::punishmentFacts [lindex $finalGame 0] $finalGame]
check "and then the material is stated" \
    [expr {[string first "net material after the punishment" $finalFacts] >= 0}] $finalFacts

# The answer's side, and whether the earlier mistake forced it, are two
# measurements: the error's loss against the answer's own. They were one
# sentence - "the punished side answered with: ..., which was forced by the
# earlier mistake" - so the model wrote the sentence, and the facts state them
# separately now. The second one is stated only where the numbers say so.
puts "\nthe forced answer is a fact of its own"

set forcedGame [walkedGame $::startFen {
    {white e2e4 blunder 20 -400}
    {black e7e5 best -400 -400}
    {white g1f3 best -400 -400}
}]
set forcedFacts [::reviewcoach::punishmentFacts [lindex $forcedGame 0] $forcedGame]
# This harness has no converter, so the answer is named by the description and
# the fallback prefix; what the check pins is that the line ends there, without
# the clause about the mistake that used to be joined to it.
set answerFact ""
foreach f $forcedFacts {
    if {[string match {the punished side answered with: *the knight moves from g1 to f3} $f]} {
        set answerFact $f
    }
}
check "the punished side's answer is its own fact" \
    [expr {$answerFact ne "" && [string first "forced" $answerFact] < 0}] $forcedFacts
check "and the mistake forcing it is another" \
    [expr {[lsearch -exact $forcedFacts {that answer was forced by the earlier mistake}] >= 0}] $forcedFacts
# The same block with an answer that lost 300 of its own for the side that
# played it: nothing was forced. (The `after` has to be worse for White than the
# `before`; at -100 the eval would rise 300 for White, which is a gain, and the
# check would pass on a move that lost nothing.)
set unforcedGame [walkedGame $::startFen {
    {white e2e4 blunder 20 -400}
    {black e7e5 best -400 -400}
    {white g1f3 blunder -400 -700}
}]
set unforcedFacts [::reviewcoach::punishmentFacts [lindex $unforcedGame 0] $unforcedGame]
check "an answer with a loss of its own is not called forced" \
    [expr {[string first "forced by the earlier mistake" $unforcedFacts] < 0}] $unforcedFacts

# The "forced" test is in win points, not centipawns: a turn made in a decided
# position can cost 300 centipawns (6.4 points, 900 -> 600), and an answer after it is not
# forced by anything. On the old centipawn thresholds this exact game produced the
# clause.
set flatGame [walkedGame $::startFen {
    {white e2e4 inaccuracy 900 600}
    {black e7e5 best 600 600}
    {white g1f3 best 600 590}
}]
set flatFacts [::reviewcoach::punishmentFacts [lindex $flatGame 0] $flatGame]
check "a big centipawn drop worth 6.4 points does not force the answer" \
    [expr {[string first "forced by the earlier mistake" $flatFacts] < 0}] $flatFacts

# A check has not settled anything either: the walk stops where the position is
# quiet and still, and a quiet check is still carrying its threat. Without that
# branch the stop is the checking ply itself, one ply early.
puts "\na check is not a settled position"

# Black: king e8, queen d8, rook a8, bishop c8, pawns a7 b7 c7 f7 g7 h7. White:
# king g1, queen d1, rooks a1 h1, pawns a2 b2 c2 e2 g2 h2. Qd8-h4+ is a quiet
# check down the f2 hole, and g2-g3 is a quiet block: the walk stops there.
set checkGame [walkedGame {r1bq2k1/ppp2ppp/8/8/8/8/PPP1P1PP/R2QK2R w - - 0 1} {
    {white a2a3 blunder 30 -170}
    {black d8h4 best -170 -170}
    {white g2g3 best -170 -170}
    {black h4g5 best -170 -170}
}]
checkEq "a quiet check is walked through, not stopped at" \
    [dict get [::reviewcoach::settledMove $checkGame 1] ply] 3

# The zwischenzug: a quiet move between a capture and the recapture on the same
# square would stop the walk with the recapture still to come, so a quiet ply
# whose successor takes back on the last capture's square is walked through too.
puts "\nthe zwischenzug is walked through"

# Black: king e8, knight f6, pawns a7 b7 c7 f7 g7 h7. White: king g1, queen d1,
# rooks a1 h1, bishop c4, knight c3, pawns a2 b2 e4 f2 g2 h2. Black takes on e4,
# White checks with Bb5+, Black blocks with c6 - the quiet ply the guard saves -
# and White recaptures on e4. The stop is the quiet ply after that.
set zwGame [walkedGame {4k3/ppp2ppp/5n2/8/2B1P3/2N5/PP3PPP/R2Q2K1 w - - 0 1} {
    {white a2a3 blunder 30 -170}
    {black f6e4 best -170 -170}
    {white c4b5 best -170 -170}
    {black c7c6 best -170 -170}
    {white c3e4 best -170 -170}
    {black b7b6 best -170 -170}
}]
checkEq "the walk continues past a quiet ply whose successor recaptures" \
    [dict get [::reviewcoach::settledMove $zwGame 1] ply] 6
# The recapture is what carries it: with the same quiet block followed by a move
# that takes nothing, the walk stops on that quiet ply, so the pin above is
# grading the guard and not the shape of the fixture.
set zwNoGame [walkedGame {4k3/ppp2ppp/5n2/8/2B1P3/2N5/PP3PPP/R2Q2K1 w - - 0 1} {
    {white a2a3 blunder 30 -170}
    {black f6e4 best -170 -170}
    {white c4b5 best -170 -170}
    {black c7c6 best -170 -170}
    {white d1e2 best -170 -170}
    {black b7b6 best -170 -170}
}]
checkEq "and a quiet ply with no recapture behind it still stops the walk" \
    [dict get [::reviewcoach::settledMove $zwNoGame 1] ply] 4

# A quiet threat has not settled the punishment either: the knight that forks
# the queen and the rook neither captures nor checks, and stopping on it charges
# the blunder for the pawn it took while the rook it forces is still to come.
puts "\na quiet fork is not a settled punishment"

set forkGame [walkedGame {6k1/7p/8/2n5/8/8/3p3P/R2Q2K1 w - - 0 1} {
    {white d1d2 blunder 30 -170}
    {black c5b3 best -170 -170}
    {white d2e2 best -170 -170}
    {black b3a1 best -170 -170}
    {white g1h1 best -170 -170}
    {black h7h6 best -170 -170}
}]
checkEq "the walk continues through the fork to the material it wins" \
    [dict get [::reviewcoach::settledMove $forkGame 1] ply] 5
set forkFacts [::reviewcoach::punishmentFacts [lindex $forkGame 0] $forkGame]
check "and the cost is the rook the fork won, not the pawn it took" \
    [expr {[lsearch -exact $forkFacts {net material after the punishment: Black won a rook for a pawn}] >= 0}] $forkFacts

# ── the game's turns ────────────────────────────────────────────────────────
#
# The fact the summary is written from used to be "decided by move N, after
# which the result was no longer in doubt" - the FIRST ply either side reached
# eight pawns - which is false in a game that swings back. It is a list now:
# decisive lead, each turn-back, the seal, keyed on the eval.
puts "\nthe turns of the game"

proc turnGame {evals} {
    set out {}
    set ply 0
    foreach cp $evals {
        incr ply
        lappend out [dict create ply $ply side [expr {$ply % 2 ? "white" : "black"}] \
            classification best \
            eval_before_cp $cp eval_after_cp $cp eval_before_white $cp eval_after_white $cp]
    }
    return $out
}

# Decided at move 8, level again at move 12, sealed by Black at move 20.
set swing {}
for {set ply 1} {$ply <= 14} {incr ply} { lappend swing 0 }
for {set ply 15} {$ply <= 22} {incr ply} { lappend swing 900 }
for {set ply 23} {$ply <= 38} {incr ply} { lappend swing 60 }
for {set ply 39} {$ply <= 44} {incr ply} { lappend swing -900 }
set swingGame [turnGame $swing]
set turns [::reviewcoach::turnFacts $swingGame]
checkEq "a game that swings back is one line, every turn in order" [join $turns] \
    {the game's turns, in order: a decisive lead for White from move 8; level again on move 12; sealed for Black with a decisive lead from move 20}
# The same shape on a real board, so the line can be checked where the summary
# actually builds it: decided at move 3, level again at move 4, sealed by Black
# at move 5.
set swingBoard [walkedGame $::startFen {
    {white e2e4 best 0 0}
    {black e7e5 best 0 0}
    {white g1f3 best 0 0}
    {black b8c6 best 0 0}
    {white f1c4 best 900 900}
    {black g8f6 best 900 900}
    {white b1c3 best 60 60}
    {black f8c5 best 60 60}
    {white d2d3 best -900 -900}
    {black d7d6 best -900 -900}
}]
set sumFacts [::reviewcoach::summaryFacts $swingBoard [dict create result 0-1]]
check "and the summary facts carry it, not a verdict about move 3" \
    [expr {[string first "the game's turns, in order: a decisive lead for White from move 3; level again on move 4; sealed for Black with a decisive lead from move 5" $sumFacts] >= 0}] $sumFacts
check "the old first-crossing claim is gone" \
    [expr {[string first "no longer in doubt" $sumFacts] < 0}] $sumFacts

# The rules the summary is written by, read against the game above. They used to
# promise a fact the facts block no longer carries - that FACTS names the move
# which decided the game, after which errors did not change the result - so the
# model was told to state a referent that is not there and forbidden the very
# story this game tells: a lead held from move 3, given back on move 4.
puts "\nthe summary rules read the turns fact"

set sRules [::reviewcoach::summaryRules]
set sPrompt [::reviewcoach::summaryPrompt $sumFacts]
check "the rules name the turns line" \
    [expr {[string first "the game's turns" $sRules] >= 0}] $sRules
check "and allow a side to hold a lead and lose it" \
    [expr {[string first "lose it" $sRules] >= 0}] $sRules
check "and name a turn-back by the ply the evaluation returned on" \
    [expr {[string first "where the evaluation returned" $sRules] >= 0}] $sRules
check "no claim that one move decided the game survives the prompt" \
    [expr {[string first "decided the game" $sPrompt] < 0}] $sPrompt
check "nothing says the result was out of doubt" \
    [expr {[string first "no longer in doubt" $sPrompt] < 0}] $sPrompt
check "and a single decision point is forbidden, not asserted" \
    [expr {[string first "Never say one move settled the game" $sRules] >= 0}] $sRules
# The ask's own prohibition is about an error that changed nothing, which reads
# the same in a game that swings back: it forbids what the turns do not show.
check "the summary still forbids an error that changed nothing" \
    [expr {[string first "error that did not change the result" $sPrompt] >= 0}] $sPrompt

# A lead that holds is a seal and nothing else.
set held {}
for {set ply 1} {$ply <= 20} {incr ply} { lappend held 0 }
for {set ply 21} {$ply <= 30} {incr ply} { lappend held 900 }
checkEq "a lead that holds is the seal" [join [::reviewcoach::turnFacts [turnGame $held]]] \
    {the game's turns, in order: sealed for White with a decisive lead from move 11}

# A sign flip under the threshold is a turn-back to the other side, not level.
set flipped {}
for {set ply 1} {$ply <= 14} {incr ply} { lappend flipped 0 }
for {set ply 15} {$ply <= 20} {incr ply} { lappend flipped 900 }
for {set ply 21} {$ply <= 30} {incr ply} { lappend flipped -300 }
checkEq "the sign flipping is a turn-back to the other side" \
    [join [::reviewcoach::turnFacts [turnGame $flipped]]] \
    {the game's turns, in order: a decisive lead for White from move 8; Black ahead from move 11}

# A game that never gets eight pawns ahead has no turns to list.
checkEq "a game that never got away has no turns fact" \
    [join [::reviewcoach::turnFacts [turnGame {0 20 -40 60 -80 90}]]] {}

# The turn list is quoted into the summary, which is told to use ITS numbers, and
# a game set up at White's 30th has no ply 1: the count from the game's first
# move called it "move 1" while the annotation on the same move said 30... The
# number comes from the position the move was played from.
set setupTurn [list \
    [dict create ply 1 side white classification best \
        fen_before {4k3/8/8/8/8/8/8/4K3 w - - 0 30} \
        eval_before_cp 0 eval_after_cp 900] \
    [dict create ply 2 side black classification best \
        fen_before {4k3/8/8/8/8/8/8/4K3 b - - 0 30} \
        eval_before_cp 900 eval_after_cp 900]]
checkEq "a game set up at move 30 is numbered from the scoresheet" \
    [join [::reviewcoach::turnFacts $setupTurn]] \
    {the game's turns, in order: sealed for White with a decisive lead from move 30}
# A record with no position still gets the ply count rather than nothing.
set plyTurn [list [dict create ply 21 side white classification best \
    eval_before_cp 0 eval_after_cp 900]]
checkEq "a record with no fen falls back to the ply" \
    [join [::reviewcoach::turnFacts $plyTurn]] \
    {the game's turns, in order: sealed for White with a decisive lead from move 11}

# "the only event was ..." reached a scoresheet: the rule that produced it called
# a change an event, and the model used the word at the reader.
check "the phase rules do not call a change an event" \
    [expr {[string first "one clause per event" [::reviewcoach::phaseRules]] < 0}]
check "and forbid the word at the reader" \
    [expr {[string first {do not call a move or a stretch of play an "event"} \
        [string tolower [::reviewcoach::phaseRules]]] >= 0}] \
    [::reviewcoach::phaseRules]

# The shared phase rules hold the invariants only: the state rule and the
# boundary rule are phase-conditional, so they live in the per-phase focus that
# phaseAsk returns, and the shared block no longer asks for either. The length is
# the writer's: the sentence-count limit is gone, so the choice is not stated.
set pr [::reviewcoach::phaseRules]
check "the phase rules no longer demand one sentence for the state" \
    [expr {[string first "Open with one sentence on the state of the phase" $pr] < 0}] $pr
check "and carry no sentence-count limit" \
    [expr {[string first "One sentence or two" $pr] < 0 \
        && [string first "Three to five sentences" $pr] < 0}] $pr
check "and ask for plain prose alone" \
    [expr {[string first "- Plain prose: no list, no heading, no preamble, no markdown." $pr] >= 0}] $pr
check "the shared phase rules carry no state rule" \
    [expr {[string first "who stood better when it began" $pr] < 0 \
        && [string first "Give the state of the phase" $pr] < 0}] $pr
check "and no boundary rule" \
    [expr {[string first "When FACTS says why this phase began where it did" $pr] < 0 \
        && [string first "Do not name the move that starts the phase" $pr] < 0 \
        && [string first "says nothing about a boundary" $pr] < 0}] $pr
# The rule that invited the model to retell each error's move notes is gone: the
# per-phase focus asks for how the balance moved instead.
check "and no rule asks for the change one move at a time" \
    [expr {[string first "what changed it" $pr] < 0 \
        && [string first "one change at a time" $pr] < 0}] $pr
# The naming rule needs no exception now: a boundary move is named only for what
# it allowed or prevented, like any other move.
check "and the naming rule names a move only for what it allowed or prevented" \
    [expr {[string first "- Name a move only when you are stating what it allowed or prevented. Never simply report that a move was played." $pr] >= 0 \
        && [string first "or when it is the boundary move the rule above asks you to name" $pr] < 0}] $pr

# Each phase's focus is its own instruction: the opening has no boundary or
# earlier state, the middlegame and endgame state the reason their boundary fell
# there without naming the move, and neither retells the phase's error notes.
set askOpening "You are writing about the opening phase: the section \[facts phase opening\]. Write a paragraph that describes how the opening went: who stood better by its end and what the opening produced for the middlegame. The opening has no boundary reason and no earlier state in FACTS; do not write about how it began."
set askMiddlegame "You are writing about the middlegame: the section \[facts phase middlegame\]. Write a paragraph that describes the middlegame as a phase. Begin with the reason FACTS gives for the middlegame beginning where it did; do not name the move that starts it. Say who stood better when it began, who stood better when it ended, and how the balance moved between the two; then what the phase was like - what the better side did to build or keep the advantage, and what the worse side was trying to do. The errors in this phase each have their own note: do not recount them here. Name a move only where the phase's story turns on it, and only for what it did to the balance."
set askEndgame "You are writing about the endgame: the section \[facts phase endgame\]. Write a paragraph that describes the ending. Begin with the reason FACTS gives for the endgame beginning where it did; do not name the move that starts it. Say who stood better when it began and when it ended - whether the better side converted cleanly or let chances slip, and whether the worse side had a real chance. The errors in this phase each have their own note: do not recount them here. Name a move only where the story of the ending turns on it."
checkEq "the opening's focus asks for its end state and what it produced" \
    [::reviewcoach::phaseAsk opening] $askOpening
checkEq "the middlegame's focus asks for the phase and its boundary reason" \
    [::reviewcoach::phaseAsk middlegame] $askMiddlegame
checkEq "the endgame's focus asks for the ending and its boundary reason" \
    [::reviewcoach::phaseAsk endgame] $askEndgame
check "an unknown phase raises" \
    [expr {[catch {::reviewcoach::phaseAsk bogus}] == 1}]

set pf [::reviewcoach::phaseFacts $moves opening]
check "a phase has its figures" \
    [expr {[string first "phase: opening" $pf] >= 0 && [string first "accuracy:" $pf] >= 0}]
check "and the opening states where it ended" \
    [expr {[string first "state at the end of this phase:" $pf] >= 0}] $pf
# The opening starts level, so stating where it began states the obvious: its
# FACTS drop the start line the middlegame and endgame keep.
check "but no state at the start of the opening" \
    [expr {[string first "state at the start of this phase:" $pf] < 0}] $pf

# A phase lists the moves the facts can say something about. The swing rule it
# used before admitted quiet moves in a level opening and dropped the errors of
# a phase that was already decided: a phase could name four errors and then say
# it may name none.
set notab [::reviewcoach::phaseNotable $moves opening]
set notabPlies {}
foreach nm $notab { lappend notabPlies [dict get $nm ply] }
check "a phase names the error it has a section for" \
    [expr {[lsearch -exact $notabPlies 9] >= 0}] $notabPlies
check "and leaves out the quiet move it could only name" \
    [expr {[lsearch -exact $notabPlies 1] < 0}] $notabPlies

set tab [::reviewcoach::scoreTable $moves]
check "the moves table says which side a score favours" \
    [expr {[string first "a plus is White ahead, a minus Black" [lindex $tab 0]] >= 0}] \
    [lindex $tab 0]
check "and what the label column is" \
    [expr {[string first "a label where the move was an error" [lindex $tab 0]] >= 0}] \
    [lindex $tab 0]
# A mate is a result, not a percentage: the row says "mate" and carries no win
# chance. The naming used to sit inside the win-chance branch, which a mate never
# reaches, so a mating row printed "-".
set mateRow [mv 3 white e2e4 blunder 20 99900]
set mateTable [::reviewcoach::scoreTable [list $mateRow]]
check "a mating row says mate" \
    [expr {[string first "mate" $mateTable] >= 0}] $mateTable
check "and prints no percentage for it" \
    [expr {[string first "%" $mateTable] < 0}] $mateTable
# The mate threshold is the move labels' own: a tablebase win reported in
# centipawns is a score, not a forced mate.
set tbTable [::reviewcoach::scoreTable [list [mv 3 white e2e4 good 20 9165]]]
check "a tablebase score below the mate encoding is not called mate" \
    [expr {[string first "mate" [lindex $tbTable 1]] < 0}] $tbTable
# A ply left out of the collection (no usable score) must not take the White
# move before it out of the table with it.
set gapTable [::reviewcoach::scoreTable [list [mv 1 white e2e4 good 20 30] \
    [mv 3 white d2d4 good 30 40]]]
check "a White move whose Black reply is missing keeps its row" \
    [expr {[llength $gapTable] == 3 && [string match "*1. *" [lindex $gapTable 1]] \
        && [string match "*2. *" [lindex $gapTable 2]]}] $gapTable

puts "\nthe prompts"

# One facts document, sent with every question: the prompts end with it, and
# each question names the section it is about.
set doc [::reviewcoach::factsDocument $moves $gfgame]
check "the document is sectioned" \
    [expr {[string first {[facts game]} $doc] >= 0 && [string first {[facts moves]} $doc] >= 0 \
        && [string first {[facts phase opening]} $doc] >= 0}]
# Two moves can share a number: White's 17th and Black's 17th are different
# moves, and a section headed only "move 17" sends a question to the wrong one.
set twos {}
foreach ply {33 34} {
    lappend twos [mv $ply [expr {$ply % 2 ? "white" : "black"}] e2e4 inaccuracy 20 -300]
}
set doc2 [::reviewcoach::factsDocument $twos $gfgame]
check "a move number two moves share still names the side" \
    [expr {[string first {[facts error move 17, White]} $doc2] >= 0 \
        && [string first {[facts error move 17, Black]} $doc2] >= 0}] $doc2


# The document is read by a model, end to end, and no check above this line
# looks at it that way: each one asks whether a fragment is present. Five
# defects reached a real review that way - a phase that listed four errors and
# then said it may name none, a pointer reading "(its own section has both
# lines)", a table whose header explained neither its label column nor the sign
# of a score, quiet moves listed with nothing to say about them, and an error
# index whose commas belonged to the labels. So the document is now checked as
# a document: references resolve, sections agree with each other, and every
# listed move carries something the reader can use.
proc docSections {doc} {
    set out {}
    foreach line [split $doc "\n"] {
        if {[regexp {^\[(facts [^]]+)\]$} $line -> nm]} { lappend out $nm }
    }
    return $out
}
proc docSection {doc name} {
    set out {}
    set on 0
    foreach line [split $doc "\n"] {
        if {[regexp {^\[(facts [^]]+)\]$} $line -> nm]} {
            set on [expr {$nm eq $name}]
            continue
        }
        if {$on} { lappend out $line }
    }
    return [join $out "\n"]
}

set secs [docSections $doc]
check "no two sections share a heading" \
    [expr {[llength $secs] == [llength [lsort -unique $secs]]}] $secs

# A reference the reader cannot resolve is worse than no reference.
set dangling {}
foreach line [split $doc "\n"] {
    foreach {- ref} [regexp -all -inline {\[(facts [^]]+)\]} $line] {
        if {[lsearch -exact $secs $ref] < 0} { lappend dangling $ref }
    }
}
check "every section reference resolves to a section" \
    [expr {![llength $dangling]}] $dangling

# The two things a phase says about its moves must agree.
foreach nm $secs {
    if {![string match "facts phase *" $nm]} continue
    set body [docSection $doc $nm]
    set errs [regexp -line {^errors in this phase: (.+?) - } $body -> listed]
    set none [string match "*moves you may name in this phase: none*" $body]
    check "the $nm section agrees with itself about its moves" \
        [expr {!($errs && $none)}] $body
}

# What a phase promises about its errors is a place to look, not a sentence to
# write: "with what the move cost" named a phrasing, and the model wrote the
# phrasing rather than the facts under it. The block now says where the balance
# is (before, after) and what the better move achieved.
set promised {}
foreach nm $secs {
    if {![string match "facts phase *" $nm]} continue
    set body [docSection $doc $nm]
    if {[string first "errors in this phase:" $body] < 0} continue
    if {[string first "what the move cost" $body] >= 0
            || [string first "where the balance changed" $body] < 0} {
        lappend promised $nm
    }
}
check "a phase that lists errors promises the balance, not a phrase" \
    [expr {![llength $promised]}] $promised

# Every move the phase invites the reader to name states its verdict, and
# carries the evidence that verdict needs: a bad move its severity, the better
# move and the section holding its lines; a great move its label and what it
# won. A line with neither - "13.Qh5, and it threatens the pawn on e5" - reads
# as a bare recital and cannot be told from a move the paragraph is praising,
# which is exactly how 13.Qh5 (a great move) reached a real review looking like
# an error nobody had explained.
proc phaseLineIsComplete {line} {
    if {[regexp {\((?:inaccuracy|mistake|miss|blunder)\)\. Better was } $line]} {
        return [regexp {\(see \[facts error [^]]+\]\)$} $line]
    }
    if {[regexp {\((?:great|brilliant)\), and it } $line]} {
        return 1
    }
    return 0
}
# The moves a phase lists, by the label that introduces them. Selecting them by
# "  move *" found them only while a listed move was prefixed with its number
# and side; the line now starts with the annotation, so the selection follows
# the block instead of the prefix.
proc phaseListLines {body} {
    set out {}
    set inside 0
    foreach line [split $body "\n"] {
        if {[string match "the moves that shaped this phase*" $line]} { set inside 1 ; continue }
        if {!$inside} continue
        if {![string match "  *" $line]} break
        lappend out $line
    }
    return $out
}
set bare {}
set listed 0
foreach nm $secs {
    if {![string match "facts phase *" $nm]} continue
    foreach line [phaseListLines [docSection $doc $nm]] {
        incr listed
        if {![phaseLineIsComplete $line]} { lappend bare $line }
    }
}
check "every move a phase lists states its verdict and the evidence for it" \
    [expr {![llength $bare]}] $bare
# ... and the selection found the list at all: a phase whose moves were never
# read would pass the check above by having nothing to look at.
check "the phase lists were read, not skipped" [expr {$listed > 0}] $listed
# ... and the fixture really does put a great move in front of it, so the check
# is not passing by having nothing to look at.
set greatLines {}
foreach nm $secs {
    if {![string match "facts phase *" $nm]} continue
    foreach line [phaseListLines [docSection $doc $nm]] {
        if {[string match "  *(great)*" $line]} { lappend greatLines $line }
    }
}
check "the phase list names a great move, and labels it" \
    [expr {[llength $greatLines] > 0}] $greatLines
# A check that has only ever passed proves nothing: the two shapes that shipped
# must be the shapes it rejects.
check "a bare recital is not a complete line" \
    [expr {![phaseLineIsComplete "  13.Qh5, and it threatens the pawn on e5, lets White castle next move"]}]
check "a great move without its label is not complete" \
    [expr {![phaseLineIsComplete "  13.Qh5, and it threatens the pawn on e5"]}]
check "a labelled error without the section it points at is not complete" \
    [expr {![phaseLineIsComplete "  9...d6 (blunder). Better was Na5: it threatens the bishop on c4"]}]
check "and the line this commit writes passes" \
    [phaseLineIsComplete "  13.Qh5 (great), and it threatens the pawn on e5, threatens mate with 13.Qxf7#"]

# A table the reader has to interpret has to say how to read it.
set movesBody [docSection $doc "facts moves"]
set header [lindex [split $movesBody "\n"] 0]
foreach part {score win chance label White ahead} {
    check "the moves table explains $part" \
        [expr {[string first $part $header] >= 0}] $header
}

set mp [::reviewcoach::movePrompt $m $doc]
check "the move prompt ends with the facts document" \
    [expr {[string first "FACTS:" $mp] > 0 && [string first $doc $mp] > 0}]
check "and names the move's own section" \
    [expr {[string first "\[facts error move" $mp] > 0}]
check "and bans the labels it is not" \
    [expr {[string first {"inaccuracy"} $mp] >= 0}]
set mmp [::reviewcoach::momentPrompt $m $doc]
check "the moment prompt is the move prompt with facts" \
    [expr {[string first "FACTS:" $mmp] > 0 && [string first "judged a good" $mmp] > 0}]
check "and names the section it is about" \
    [expr {[string first "\[facts error move" $mmp] > 0}]
set pp [::reviewcoach::phasePrompt opening $doc]
check "the phase prompt carries the facts" \
    [expr {[string first $doc $pp] > 0 && [string first "Never name a piece" $pp] > 0}]
check "and names the phase section it is about" \
    [expr {[string first {[facts phase opening]} $pp] > 0}]
check "and carries its own phase's focus" \
    [expr {[string first $askOpening $pp] == 0}] $pp
set ppm [::reviewcoach::phasePrompt middlegame $doc]
check "the middlegame prompt carries its own focus, not the opening's" \
    [expr {[string first $askMiddlegame $ppm] == 0 \
        && [string first $askOpening $ppm] < 0}] $ppm
set ppe [::reviewcoach::phasePrompt endgame $doc]
check "the endgame prompt carries its own focus, not the middlegame's" \
    [expr {[string first $askEndgame $ppe] == 0 \
        && [string first $askMiddlegame $ppe] < 0}] $ppe
# One shared rules block for all three, after the focus.
check "and all three carry the same shared phase rules" \
    [expr {[string first [::reviewcoach::phaseRules] $pp] > 0 \
        && [string first [::reviewcoach::phaseRules] $ppm] > 0 \
        && [string first [::reviewcoach::phaseRules] $ppe] > 0}]
set sp [::reviewcoach::summaryPrompt $doc]
check "the summary prompt carries the facts" \
    [expr {[string first $doc $sp] > 0}]
check "the summary asks for two labelled lines and no LEVEL line" \
    [expr {[string first "Answer in exactly two lines" $sp] >= 0 \
        && [string first "SUMMARY:" $sp] >= 0 && [string first "OPENING:" $sp] >= 0 \
        && [string first "LEVEL:" $sp] < 0}] $sp
check "and sets no sentence or word cap on the combined summary" \
    [expr {[string first "at most three sentences" $sp] < 0 \
        && [string first "sixty words" $sp] < 0 \
        && [string first "one short paragraph" $sp] >= 0}] $sp
check "the combined summary carries the levels and the common-error theme" \
    [expr {[string first "how each side played" $sp] >= 0 \
        && [string first "what most of the weaker side's errors had in common" $sp] >= 0 \
        && [string first {never "White is a grandmaster"} $sp] >= 0 \
        && [string first "do not use the words habit or pattern" $sp] >= 0}] $sp

# The rules that could be read two ways are pinned by the wording that replaced
# them. "Do not describe what a line shows beyond the moves printed in it" banned
# adding to a line and could be read as an order to recite it, which the phase
# paragraph is separately forbidden to do.
check "the ambiguous \"beyond the moves printed\" phrasing is gone" \
    [expr {[string first "beyond the moves printed" $pp] < 0 \
        && [string first "beyond the moves printed" $mp] < 0}]
check "a note never narrates the continuation of the punishment" \
    [expr {[string first "never narrate what would have followed it" $mp] >= 0 \
        && [string first "describe only the moves it prints" $mp] < 0}] $mp
check "the phase rules forbid walking the moves backwards as well as forwards" \
    [expr {[string first "backward" $pp] >= 0 && [string first "earlier" $pp] >= 0 \
        && [string first "finally" $pp] >= 0}] $pp

# One move rule, in all three blocks. Every move the prose names carries its
# number in annotation form, a move the game did not play is hypothetical, and a
# line is one move deep. The block that competed with the first of those -
# "describe a move only in FACTS' words: it moved from x to y, took the piece on
# z" - is what the model followed instead, and is how "the bishop grabbing the
# b4 pawn" reached a review with no move number anywhere in it.
set missing {}
set contradicting {}
foreach kind {move phase summary} {
    set rules ""
    switch -- $kind {
        move    { set rules [::reviewcoach::moveRules] }
        phase   { set rules [::reviewcoach::phaseRules] }
        summary { set rules [::reviewcoach::summaryRules] }
    }
    foreach want [list \
        "Name every move you mention by its annotation, with its number" \
        "A move the game did not play is hypothetical" \
        "Whether a move is hypothetical is a question about that move alone" \
        "Go one move into a line" ] {
        if {[string first $want $rules] < 0} { lappend missing "$kind: $want" }
    }
    # The permissive wordings, in the words they used. "never add that it was
    # not played" forbade the one thing that lets a reader tell a line from the
    # game, so it went with them.
    foreach gone [list "it moved from x to y" "took the piece on z" \
                       "never add that it was not played"] {
        if {[string first $gone $rules] >= 0} { lappend contradicting "$kind: $gone" }
    }
}
check "all three blocks carry the move rule, the hypothetical rule and the depth bound" \
    [expr {![llength $missing]}] $missing
check "and none still offers to describe the piece and the squares instead" \
    [expr {![llength $contradicting]}] $contradicting
check "the move block treats a better move as the punishment is treated" \
    [expr {[string first "A better move is treated as the punishment is" \
        [::reviewcoach::moveRules]] >= 0}] [::reviewcoach::moveRules]
check "and says whether the game played the punishment" \
    [expr {[string first "says whether the game played it" \
        [::reviewcoach::moveRules]] >= 0}] [::reviewcoach::moveRules]
# A model may put its labels on one line; the values are still read, and an old
# LEVEL line is read past rather than folded into the summary.
set oneLine [::reviewcoach::parseSummary "SUMMARY: the game turned on move 9. LEVEL: both played like club players. OPENING: French: Advance"]
checkEq "the summary parses labels written on one line" \
    [list [dict get $oneLine summary] [dict get $oneLine opening]] \
    [list "the game turned on move 9." "French: Advance"]
checkEq "and an old LEVEL line is not one of its blocks" \
    [lsort [dict keys $oneLine]] {opening summary}
# A label is split only where a label can be: at the start of a line, or after a
# sentence end. Splitting on any " opening:" cut a summary sentence that said
# "the opening: a Sicilian" into a fake OPENING line.
set midLabel [::reviewcoach::parseSummary \
    "SUMMARY: he played the opening: a quiet one.\nLEVEL: both club players.\nOPENING: the Italian"]
checkEq "a colon in the middle of a sentence is not a label" \
    [dict get $midLabel opening] "the Italian"
# A Chinese or Japanese sentence end is followed by the next label with no space.
set cjk [::reviewcoach::parseSummary "SUMMARY: \u767d\u65b9\u8f93\u4e86\u3002 LEVEL: \u90fd\u5f88\u5f3a\u3002OPENING: \u897f\u897f\u91cc"]
checkEq "a label after a full-width full stop is still a label" \
    [list [dict get $cjk summary] [dict get $cjk opening]] \
    [list "\u767d\u65b9\u8f93\u4e86\u3002" "\u897f\u897f\u91cc"]
check "and the sentence that used the word stays whole" \
    [expr {[string first "opening: a quiet one" [dict get $midLabel summary]] >= 0}] \
    [dict get $midLabel summary]
check "and the old LEVEL line does not land in the summary" \
    [expr {[string first "both club players" [dict get $midLabel summary]] < 0 \
        && [string first "LEVEL" [dict get $midLabel summary]] < 0}] \
    [dict get $midLabel summary]

check "a summary answer carries its SUMMARY and OPENING labels" \
    [expr {[::reviewcoach::answerFits summary "SUMMARY: the game turned on move 9, and White won a rook for it.\nOPENING: French"] \
        && ![::reviewcoach::answerFits summary "SUMMARY: the game turned on move 9, and White won a rook for it."]}]
check "and an old LEVEL line does not stop an answer fitting" \
    [::reviewcoach::answerFits summary "SUMMARY: the game turned on move 9, and White won a rook for it.\nLEVEL: club players.\nOPENING: French"]

check "the summary question says its two labels are one answer" \
    [expr {[string first "not separate answers" $sp] >= 0 \
        && [string first "nothing is written before the first" $sp] >= 0 \
        && [string first "All three" $sp] < 0}] $sp

# FACTS-only. The synthetic move carries a deliberately unusual SAN - a
# disambiguated knight move - and an engine line, so the prompt has something it
# may name; the check is that it names nothing else. The instruction around the
# fact block carries no move, no square and no number of its own.
set mu [mv 3 white e2e4 mistake 20 -300]
dict set mu best_uci g1f3
dict set mu best_san "Nbd7"
dict set mu best_pv {d7d5 e4e5 g8f6}
set ufacts [::reviewcoach::moveFacts $mu]
set up [::reviewcoach::movePrompt $mu $ufacts]
# The one line that names the move is the pointer to its section; everything
# else in the instruction is shape.
set uinstr $up
regsub -all {The move you are annotating is move [0-9]+, [A-Za-z]+\. Its facts are the section \[facts error move [0-9]+, [A-Za-z]+\]\.} $uinstr "" uinstr
regsub -all {move [0-9]+, (White|Black)} $uinstr {move N, Side} uinstr
# The rule that shows the shape of an annotation names two of them; they are
# examples, like the summary's worked sentences, and not claims about a game.
regsub -all {9\.\.\.a6} $uinstr "" uinstr
regsub -all {9\.b3} $uinstr "" uinstr
set uinstr [string map [list $ufacts ""] $uinstr]
check "the SAN the facts carry reaches the prompt" \
    [expr {[string first "Nbd7" $up] >= 0}]
check "and the prompt names it only inside the fact block" \
    [expr {[string first "Nbd7" $uinstr] < 0}]
check "no move the facts do not carry is named" \
    [expr {[string first "Qxh7+" $up] < 0 && [string first "Ra8" $up] < 0}]
check "the instruction names no square of its own" \
    [expr {![regexp -- {[a-h][1-8]} $uinstr]}]
check "and no number of its own" [expr {![regexp -- {[0-9]} $uinstr]}]

# The phase prompt names its phase, and the phase is in the facts it carries.
check "the phase prompt names the phase its facts carry" \
    [expr {[string first "the section \[facts phase opening\]" $pp] >= 0 \
        && [string first "phase: opening" $doc] >= 0}]
check "and names no square outside its facts" \
    [expr {![regexp -- {[a-h][1-8]} [string map [list $doc "" {9.b3} "" {9...a6} ""] $pp]]}]

# The summary prompt is the one prompt whose instruction carries worked
# examples, and each names a square ("... took the pawn on e4 ...") to show the
# shape of the answer. They are a shape, not a claim about this game: take the
# two of them out and the instruction names no square either.
set ex1 "the game turned on move 9, when Black's queen took the pawn on e4 and was won for a rook"
set ex2 "Black taking on e4 and losing the queen for a rook is a summary"
set sinstr [string map [list $doc ""] $sp]
check "the summary prompt carries its worked examples" \
    [expr {[string first $ex1 $sp] >= 0 && [string first $ex2 $sp] >= 0}]
# The naming rule's own examples are the annotation every block carries now, so
# they come out with the worked sentences: what the check is about is a square
# the instruction invented, not one it shows as the shape of a reference.
check "and names no square outside them" \
    [expr {![regexp -- {[a-h][1-8]} \
        [string map [list $ex1 "" $ex2 "" {9.b3} "" {9...a6} ""] $sinstr]]}]

puts "\nwhat a review asks for"

# The set the prompts are built from: sixteen plies, the opening ends at ply 8
# (the board is down to ten majors and minors), so two phases have moves and the
# endgame never starts; three plies carry a verdict - 3, 9 and 15.
set sparseFen "r1b1kbnr/pppppppp/8/8/8/8/PPPPPPPP/R1B1KBNR w KQkq - 0 1"
proc mvAt {ply side uci cls before after fenAfter} {
    return [dict create ply $ply side $side played $uci \
        fen_before $::startFen fen_after $fenAfter \
        classification $cls eval_before_white $before eval_after_white $after \
        eval_after_cp $after cp_loss [expr {abs($before - $after)}]]
}
set judged {}
for {set ply 1} {$ply <= 16} {incr ply} {
    set cls good
    set to 20
    set fenAfter $::afterFen
    if {$ply >= 9} { set fenAfter $::sparseFen }
    if {$ply == 3} { set cls mistake ; set to -60 }
    if {$ply == 9} { set cls miss ; set to -200 }
    if {$ply == 15} { set cls blunder ; set to -700 }
    lappend judged [mvAt $ply [expr {$ply % 2 ? "white" : "black"}] \
        e2e4 $cls 20 $to $fenAfter]
}
# The three judged plies are White's moves, so this is a game Black won: a
# result of 1-0 here would put White's errors in a game White won, which the
# turn line now refuses to name.
set game [dict create result 0-1 opening "Test Opening"]
set prompts [::reviewcoach::buildPrompts $judged $game]
# Kept for the batch check further down, which needs ::reviewprose loaded: a
# later section replaces `prompts` with questions of its own.
set orderPrompts $prompts
set kinds {}
set keys {}
foreach item $prompts {
    lappend kinds [dict get $item kind]
    lappend keys [dict get $item key]
}
checkEq "three judged moves, two phases and a summary is six prompts" [llength $prompts] 6
checkEq "the judged moves come first" [lrange $kinds 0 2] {moment moment moment}
checkEq "in ply order" [lrange $keys 0 2] {3 9 15}
checkEq "then one prompt for each phase, in the game's order" [lrange $kinds 3 4] {phase phase}
checkEq "with the phases those two" [lrange $keys 3 4] {opening middlegame}
checkEq "and the summary last, written from the game the moves taught" [lindex $kinds 5] summary
# The order is the one request's reading order, so the relationship is what
# matters, not only these six positions: no move question may follow a phase,
# and the summary may not precede anything.
set lastMove -1
set firstPhase 99
set summaryAt -1
set idx 0
foreach k $kinds {
    if {$k eq "moment"} { set lastMove $idx }
    if {$k eq "phase" && $firstPhase == 99} { set firstPhase $idx }
    if {$k eq "summary"} { set summaryAt $idx }
    incr idx
}
check "every move question precedes every phase question, and both precede the summary" \
    [expr {$lastMove < $firstPhase && $firstPhase < $summaryAt}] \
    "lastMove=$lastMove firstPhase=$firstPhase summaryAt=$summaryAt"
# The list is not what the model sees: the batch is, and it numbers the
# questions in list order. That check needs ::reviewprose, so it runs in the
# section below that loads it, against these same six prompts.

set nofacts 0
foreach item $prompts {
    if {[string first "FACTS:" [dict get $item prompt]] <= 0} { incr nofacts }
}
checkEq "and every prompt carries its own facts" $nofacts 0

# The rules stay one shared block for every phase question: the batch writes a
# kind's rules once, keyed by the kind alone, so splitting them per phase would
# send the first phase's rules for all three.
set phaseRuleStrings {}
foreach item $prompts {
    if {[dict get $item kind] eq "phase"} { lappend phaseRuleStrings [dict get $item rules] }
}
checkEq "every phase question carries the same rules" \
    [llength [lsort -unique $phaseRuleStrings]] 1
checkEq "and they are the phase rules" \
    [lindex $phaseRuleStrings 0] "[::reviewcoach::phaseRules][::reviewcoach::languageDirective]"

# The phase boundary states WHY it fell there, never the move that starts the
# phase: the phase block sits on that move in the scoresheet already. Plies 9
# and later carry a board with ten pieces beyond the pawns, which is the signal
# that ends the opening here.
set opf [::reviewcoach::phaseFacts $judged middlegame]
checkEq "the middlegame section states the reason its boundary fell there" \
    [factLine $opf "the middlegame begins"] \
    "the middlegame begins when 10 or fewer pieces remained on the board"
check "the middlegame states both where it began and where it ended" \
    [expr {[string first "state at the start of this phase:" $opf] >= 0 \
        && [string first "state at the end of this phase:" $opf] >= 0}] $opf
# The boundary belongs to the phase that starts there: the opening's own section
# says nothing about it, because the game's first move is not a boundary.
check "and the opening section names no boundary" \
    [expr {[string first "begins when" [::reviewcoach::phaseFacts $judged opening]] < 0}]

# The boundary line no longer depends on the boundary move having a name, and
# the phase's notable moves still name the move where it earned a section.
set bndPly [dict get [dict get [::reviewreport::phaseSplit $judged] openingEnd] ply]
set bm [::reviewcoach::moveAt $judged $bndPly]
check "the boundary move is the one the split names" [expr {$bm ne ""}]
set bndAnn [::reviewcoach::annotationOf $bm]
check "and the boundary line carries no move name" \
    [expr {$bndAnn ne "" \
        && [string first $bndAnn [factLine $opf "the middlegame begins"]] < 0 \
        && [string first "begins with" [factLine $opf "the middlegame begins"]] < 0}] \
    "$bndAnn / [factLine $opf "the middlegame begins"]"

# A phase whose moves are all quiet still carries its boundary reason, and the
# facts then allow no move at all - flatly, with no exception for a boundary.
set quietMoves {}
foreach qm $judged { lappend quietMoves [dict merge $qm [dict create classification excellent]] }
set qpf [::reviewcoach::phaseFacts $quietMoves middlegame]
check "a phase of quiet moves still states its boundary reason" \
    [expr {[string first "the middlegame begins when 10 or fewer pieces remained on the board" $qpf] >= 0}] $qpf
checkEq "and allows no move at all" \
    [factLine $qpf "moves you may name in this phase:"] \
    "moves you may name in this phase: none"
checkEq "an opening with nothing notable says none, flatly" \
    [factLine [::reviewcoach::phaseFacts $quietMoves opening] "moves you may name in this phase:"] \
    "moves you may name in this phase: none"

checkEq "the mixedness signal is stated as the entanglement it measured" \
    [::reviewcoach::boundaryWords [dict create signal mixedness value 168]] \
    "the position became greatly entangled"
# The wording is deliberate (pawns are not pieces); do not reword it to "pieces
# beyond the pawns" or to a list of piece types - see ::reviewcoach::boundaryWords.
checkEq "the piece count is stated in the owner's words, pawns not counted" \
    [::reviewcoach::boundaryWords [dict create signal pieces value 10]] \
    "10 or fewer pieces remained on the board"
checkEq "Smyrnov's signal is stated as the development it measured" \
    [::reviewcoach::boundaryWords [dict create signal smyrnov value 1]] \
    "minor piece development was completed"
# An unrecognised signal is a programming error: there is never a phase change
# whose reason is unknown, so the call raises rather than inventing prose.
check "an unknown boundary signal raises" \
    [expr {[catch {::reviewcoach::boundaryWords [dict create signal bogus value 1]}] == 1}]

# The boundary line stands without the move's name, so a boundary move whose
# annotation the board cannot build loses nothing and leaves no hole.
set namelessMoves {}
foreach nm $judged {
    if {[dict get $nm ply] == $bndPly} {
        lappend namelessMoves [dict merge $nm [dict create san "" fen_before "" played ""]]
    } else {
        lappend namelessMoves $nm
    }
}
set npf [::reviewcoach::phaseFacts $namelessMoves middlegame]
checkEq "a boundary move with no annotation still gets the reason line" \
    [factLine $npf "the middlegame begins"] \
    "the middlegame begins when 10 or fewer pieces remained on the board"

# The endgame's edge is stated the same way, cause only: the split takes the
# first move after the opening's boundary whose board is within the endgame
# rule's material total (kings excluded); both queens come off here (38 points
# to 20) and the recapture is the move on which the count crosses. The threshold
# is the rule's own, not the total this particular board happened to land on.
set endGame [walkedGame {r2qk2r/8/8/8/8/8/8/R2QK2R w KQkq - 0 20} {
    {white d1d8 blunder 30 900}
    {black e8d8 best 900 900}
    {white a1a2 best 900 900}
    {black a8a7 best 900 900}
    {white h1h2 best 900 900}
    {black h8h7 best 900 900}
    {white e1e2 best 900 900}
    {black d8e8 best 900 900}
}]
set egf [::reviewcoach::phaseFacts $endGame endgame]
checkEq "the endgame section states the reason its boundary fell there" \
    [factLine $egf "the endgame begins"] \
    "the endgame begins when 26 points or fewer of material remained on the board"
set egStart ""
catch { set egStart [dict get [::reviewreport::phaseSplit $endGame] endgameStart] }
set egm ""
if {$egStart ne ""} { set egm [::reviewcoach::moveAt $endGame [dict get $egStart ply]] }
check "the endgame boundary move is the one the split names" [expr {$egm ne ""}]
set egAnn [::reviewcoach::annotationOf $egm]
check "and the endgame boundary line carries no move name" \
    [expr {$egAnn ne "" \
        && [string first $egAnn [factLine $egf "the endgame begins"]] < 0}] \
    "$egAnn / [factLine $egf "the endgame begins"]"
check "the endgame states both where it began and where it ended" \
    [expr {[string first "state at the start of this phase:" $egf] >= 0 \
        && [string first "state at the end of this phase:" $egf] >= 0}] $egf

# Each question travels in two halves so the batch can send the shared one once:
# `ask` is what is particular to this question, `rules` is what every question of
# its kind is told. The composed prompt is ask + rules + facts, so a question
# asked alone and the same question asked in a batch say the same thing.
set split_bad 0
foreach item $prompts {
    set ask ""
    set rules ""
    catch { set ask [dict get $item ask] }
    catch { set rules [dict get $item rules] }
    if {$ask eq "" || $rules eq ""} { incr split_bad ; continue }
    set composed [dict get $item prompt]
    set head [string range $composed 0 [expr {[string first "\nFACTS:" $composed] - 1}]]
    if {$head eq ""} { incr split_bad ; continue }
    # ask and rules are the whole instruction, in one order or the other: the
    # only thing left after taking both out is the separator between them.
    set rest [string map [list $ask "" [string trimright $rules] ""] [string trim $head]]
    if {[string trim $rest] ne ""} { incr split_bad }
}
checkEq "every question is its own part plus its kind's rules" $split_bad 0
# What is particular must not carry the shared half: two moves would then send
# the same rules twice through two different questions.
set shared_repeated 0
foreach item $prompts {
    set ask ""
    catch { set ask [dict get $item ask] }
    if {[string first "Use only the FACTS" $ask] >= 0} { incr shared_repeated }
}
checkEq "and the shared rules are not repeated in it" $shared_repeated 0

# The facts state measurements; the sentence that joins them is the model's.
# Every kind of note is told so, and no rules block names a phrase to
# reproduce: the forced clause "the balance went from X to Y, where the better
# move would have kept it X" was ours, so it came back in every bad move of a
# game - the same class of defect as the "was not played" clause before it.
set principleless {}
set phrasing {}
foreach kind {move phase summary} {
    # Each rules block is fetched on its own: the text carries unbalanced
    # braces and quotes, so it cannot be carried as a list element.
    set rules ""
    switch -- $kind {
        move    { set rules [::reviewcoach::moveRules] }
        phase   { set rules [::reviewcoach::phaseRules] }
        summary { set rules [::reviewcoach::summaryRules] }
    }
    if {[string first "not words to copy" $rules] < 0} { lappend principleless $kind }
    foreach phrase [list "in FACTS' own words" "in FACTS' own terms" \
                         "the balance went from" "what the move cost"] {
        if {[string first $phrase $rules] >= 0} { lappend phrasing "$kind: $phrase" }
    }
}
check "every kind of note is told the facts are measurements, not wording" \
    [expr {![llength $principleless]}] $principleless
check "and no rule names a phrase to reproduce" \
    [expr {![llength $phrasing]}] $phrasing

# The digits rule and the annotation rule must not contradict each other: every
# annotation FACTS writes carries a move number (9.b3, 9...a6), so a rule that
# banned every digit told the model to break one rule or the other.
set mRules [::reviewcoach::moveRules]
set digitRule ""
foreach line [split $mRules "\n"] {
    if {[string first "no digits" $line] >= 0} { set digitRule $line ; break }
}
check "the digits rule exempts the move number an annotation carries" \
    [expr {$digitRule ne "" && [string first "annotation" $digitRule] >= 0}] $digitRule
check "and still bans scores, percentages and accuracy figures" \
    [expr {[string first "scores, percentages, accuracy" $digitRule] >= 0}] $digitRule

# The note's first words are the note's. A move question that asked to be
# written as "move 20, Black" put back the label the annotation already carries,
# which is the prefix the owner read at the head of every note.
set moveAsks {}
foreach item $prompts {
    if {[dict get $item kind] eq "moment"} { lappend moveAsks [dict get $item ask] }
}
check "a move question does not ask for the move's number and side as its opener" \
    [expr {[string first "Write it as move " [join $moveAsks "\n"]] < 0}] $moveAsks
check "and says not to open by repeating them" \
    [expr {[string first "Do not open by repeating the move's number and side" [join $moveAsks "\n"]] >= 0}] $moveAsks

# The label a question is answered under names the question, not the machine's
# key: a move annotation answers as "move 8, White" - the section it is about -
# not as "moment 16", which reads like a move number and is not one.
set labels {}
set label_bad 0
foreach item $prompts {
    set l ""
    catch { set l [dict get $item label] }
    if {$l eq "" || [lsearch -exact $labels $l] >= 0} { incr label_bad }
    lappend labels $l
}
checkEq "every question has its own label to answer under" $label_bad 0
check "a move question is labelled with the move and its side" \
    [expr {[lsearch -exact $labels {move 2, White}] >= 0}] $labels

# A move with no verdict of its own gets no prompt: the other thirteen plies are
# "good" and none of them is a key moment.
check "a move with no verdict gets no prompt" \
    [expr {[lsearch -exact $keys 7] < 0 && [lsearch -exact $keys 12] < 0}]

# Tier 2 is mistake, miss or blunder. The report's key moments also include
# brilliant, great and inaccuracy moves; keyMoments returns those by design, but
# a prompt built for a mistake asks what the move failed to do, which is the
# wrong question for a good move. Such a key moment gets no prompt.
set bright [mvAt 5 white e2e4 brilliant 20 20 $::afterFen]
set bprompts [::reviewcoach::buildPrompts [list $bright] {}]
set bmoments 0
foreach item $bprompts {
    if {[dict get $item kind] eq "moment"} { incr bmoments }
}
checkEq "a brilliant key moment gets no prompt" $bmoments 0

# The reply that punished a move is attached from the next analysed position, so
# the move's facts can say what the move allowed.
set p0 [mv 1 white e2e4 blunder 20 -300]
dict set p0 best_uci g1f3
dict set p0 best_san "Nf3"
dict set p0 best_pv {g1f3 d7d5}
set p1 [mv 2 black e7e5 good -300 -300]
dict set p1 best_pv {b8c6 g1f3 d2d4}
set punished [::reviewcoach::buildPrompts [list $p0 $p1] {}]
set mprompt ""
foreach item $punished {
    if {[dict get $item kind] eq "moment" && [dict get $item key] == 1} {
        set mprompt [dict get $item prompt]
    }
}
check "the punishment reaches the move prompt, and its continuation does not" \
    [expr {[string first "the knight moves from b8 to c6" $mprompt] >= 0 \
        && [string first "g1f3" $mprompt] < 0 \
        && [string first "d2d4" $mprompt] < 0}] $mprompt
# The game answered 1.e4 with 1...e5; the engine's answer is 1...Nc6. The fact
# says the game did not play it, which is what lets the note call it
# hypothetical: a note that read "Black follows with the bishop to g5" was
# describing an answer the game never gave, and no fact contradicted it.
check "a punishment the game did not play says so" \
    [expr {[string first "the punishment, which the game did not play:" $mprompt] >= 0 \
        && [string first "where the game played" $mprompt] >= 0}] $mprompt
set p1played [mv 2 black b8c6 good -300 -300]
dict set p1played best_pv {b8c6 g1f3 d2d4}
set asPlayed [::reviewcoach::buildPrompts [list $p0 $p1played] {}]
set pprompt ""
foreach item $asPlayed {
    if {[dict get $item kind] eq "moment" && [dict get $item key] == 1} {
        set pprompt [dict get $item prompt]
    }
}
# The same punishment, and this time the game played it: it is a fact, and the
# fact says it the plain way rather than hedging a move the scoresheet shows.
check "a punishment the game played is stated as a fact" \
    [expr {[string first "the punishment: the knight moves from b8 to c6" $pprompt] >= 0 \
        && [string first "which the game did not play" $pprompt] < 0}] $pprompt

# The engine's move and the game's are compared on the SAN as well as on the UCI
# token, so a move written one way by each is still the game's. The stub here is
# keyed on the UCI and answers the board's truth: an earlier version answered
# "Nc6" for every move, which made a different move (the game's b8a6, Na6) look
# like the engine's b8c6 and tested nothing. What this fixture can show is the
# other half of the rule - two genuinely different moves stay different, so the
# game is not credited with a punishment it never played.
rename ::facts::sanOf ::facts::sanOfReal
proc ::facts::sanOf {fen uci} {
    switch -- $uci {
        b8a6 { return "Na6" }
        b8c6 { return "Nc6" }
    }
    return ""
}
set p1alias [mv 2 black b8a6 good -300 -300]
dict set p1alias best_pv {b8c6 g1f3}
set aliasPrompts [::reviewcoach::buildPrompts [list $p0 $p1alias] {}]
set aprompt ""
foreach item $aliasPrompts {
    if {[dict get $item kind] eq "moment" && [dict get $item key] == 1} {
        set aprompt [dict get $item prompt]
    }
}
check "a punishment the game did not play stays hypothetical" \
    [expr {[string first "which the game did not play" $aprompt] >= 0}] $aprompt
rename ::facts::sanOf {}
rename ::facts::sanOfReal ::facts::sanOf

puts "\nthe facts a bad move's note is built from"

# The reported game: after 11...c5 the facts offered a capture on c6 that the
# board cannot make, and a claim the better move also made. c6 is empty once
# the pawn leaves it, and no fact may name a capture there.
proc sc_pos {what args} {
    if {$what ne "coordToSAN"} { return "" }
    lassign $args fen moves
    set map {c6c5 c5 f2f4 f4 d7b6 Nb6 d7c5 Nc5 e6e5 e5}
    set out {}
    foreach m $moves {
        lappend out [expr {[dict exists $map $m] ? [dict get $map $m] : $m}]
    }
    return $out
}
# Black: knight d7, pawns b5 c6 d6, king e8. White: pawn d5, king e1, f2.
set c5Game [walkedGame {4k3/3n4/2pp4/1p1P4/8/8/5P2/4K3 b - - 0 11} {
    {black c6c5 inaccuracy 20 -80}
    {white f2f4 best -80 -80}
}]
# A real game's numbering: ...c5 is Black's eleventh move. The ply and the
# engine's alternative are set on the records the game itself carries, so the
# turn handed to `punishmentFacts` is that same record: a copy that kept the
# recorded ply 1 would have tested a game whose numbering disagrees with the
# turn's.
set c5Game [lreplace $c5Game 0 0 \
    [dict replace [lindex $c5Game 0] ply 22 best_uci d7b6 best_san Nb6]]
set c5Game [lreplace $c5Game 1 1 [dict replace [lindex $c5Game 1] ply 23]]
set c5Turn [lindex $c5Game 0]
set c5Facts [::reviewcoach::punishmentFacts $c5Turn $c5Game]
check "the punishment facts name no square the pawn has left" \
    [expr {[string first "c6" $c5Facts] < 0}] $c5Facts
# The move played is named by its annotation, which is the whole difference
# between "the pawn moves from c6 to c5" (a square White's d5 pawn faces) and
# "11...c5" (the scoresheet's own entry).
set c5Line [::facts::phaseMoveLine $c5Turn]
check "11...c5 is named by its annotation" \
    [string match {11...c5*} $c5Line] $c5Line
checkEq "and the fact does not repeat the move's number and side in front of it" \
    [string first "move 11, Black:" $c5Line] -1
check "and the fact does not put a black pawn on c6 for the model to take" \
    [expr {[string first "c6" $c5Line] < 0}] $c5Line
check "its own block names it the same way" \
    [string match {*played: Black's 11...c5*} [::reviewcoach::moveFacts $c5Turn]]

# A cost both moves share is not a cost of the move that was played. The
# engine's own move here keeps Black's castling right exactly as the played one
# does, so FACTS says so instead of offering "it lets Black castle" as the
# reason it was preferred.
set shared [dict create ply 23 side black played d7b6 \
    fen_before {4k2r/3n4/4p3/8/8/8/4P3/4K3 b k - 0 12} \
    classification inaccuracy best_uci d7c5 best_san Nc5]
set sharedLine [::facts::phaseMoveLine $shared]
check "a gain the better move shares is not offered as its reason" \
    [expr {[string first ": it lets Black castle next move" $sharedLine] < 0}] $sharedLine
check "and the fact says the move played does the same" \
    [string match {*but the move played does the same*} $sharedLine] $sharedLine

# The punishment fact names the piece standing on the punished square and says
# nothing about what the engine's move would have left there: a square is not a
# piece. Two rooks are two pieces - White's a4d4 puts one rook on d4 and the
# engine's d1d4 leaves a different rook of the same type there, with the same
# attack on it - so only the piece the punishment actually attacks is reported.
# This is the position the removed shared-form clause was written for, and the
# fact must not gain the shared form here: the shared cost, when there is one,
# is phaseMoveLine's to state.
set originGame [walkedGame {7k/1p6/8/5n2/R7/8/8/3R3K w - - 0 1} {
    {white a4d4 blunder 20 -200}
    {black b7b6 best -200 -200}
}]
set originTurn [lindex $originGame 0]
dict set originTurn best_uci d1d4
dict set originTurn best_san Rd4
set originFacts [::reviewcoach::punishmentFacts $originTurn $originGame]
check "a different rook the better move leaves on d4 is not the same cost" \
    [expr {[lsearch -exact $originFacts {the punishment attacks the rook on d4}] >= 0 \
        && [string first "left it there" [join $originFacts "\n"]] < 0}] $originFacts

# An attack is only an attack if carrying it out wins material: a knight on c5
# taken and answered by a rook winning the bishop is a poisoned piece, not a
# hanging one. The punishment attacks c5 here, but the pawn on b4 takes the rook
# back, so the fact is not claimed.
set poisonedGame [walkedGame {r3k3/8/8/8/1P6/1N6/8/4K3 w - - 0 1} {
    {white b3c5 blunder 20 -200}
    {black a8c8 best -200 -200}
}]
set poisonedFacts [::reviewcoach::punishmentFacts [lindex $poisonedGame 0] $poisonedGame]
check "an attack the defender can answer by winning material is not a fact" \
    [expr {[lsearch -exact $poisonedFacts {the punishment attacks the knight on c5}] < 0}] $poisonedFacts
# The same board without the defenders: the rook takes the knight for free.
set hangingGame [walkedGame {r3k3/8/8/8/8/1N6/8/4K3 w - - 0 1} {
    {white b3c5 blunder 20 -200}
    {black a8c8 best -200 -200}
}]
set hangingFacts [::reviewcoach::punishmentFacts [lindex $hangingGame 0] $hangingGame]
check "and an upright attack on an undefended piece is still a fact" \
    [expr {[lsearch -exact $hangingFacts {the punishment attacks the knight on c5}] >= 0}] $hangingFacts

# What the move cost, as facts. The block was missing the consequence - the note
# described the move and left the verdict to say what it was for - and it gave
# it back as one sentence of ours, which the model then wrote into every bad
# move of the game. The balance before, the balance after and the balance the
# better move would reach are three measurements, and the sentence joining them is the
# model's.
set costly [mv 9 white e2e4 inaccuracy 500 -200]
dict set costly best_uci d2d4
dict set costly best_san d4
set costlyFacts [::reviewcoach::moveFacts $costly]
set costlyLines [split $costlyFacts "\n"]
# Not caught: costFacts exists, so an error in it is a defect the harness must
# report rather than an empty list the check below would read as "costs
# nothing".
set costList [::reviewcoach::costFacts $costly]
checkEq "a bad move's block carries three facts about the balance" \
    [llength $costList] 3
check "the balance before the move is one of them" \
    [expr {[lsearch -exact $costlyLines {balance before: White clearly better}] >= 0}] $costlyFacts
check "the balance after it is another" \
    [expr {[lsearch -exact $costlyLines {balance after: Black somewhat better}] >= 0}] $costlyFacts
check "and the balance after the better move is the third" \
    [expr {[lsearch -exact $costlyLines {after the better move: White clearly better}] >= 0}] $costlyFacts
check "no fact is the joined sentence the notes used to repeat" \
    [expr {[string first "the balance went from" $costlyFacts] < 0}] $costlyFacts
check "no fact carries a continuation past the punishment" \
    [expr {[string first "runs " $costlyFacts] < 0}] $costlyFacts
# A move whose balance words do not move has no cost to state at the resolution
# the vocabulary has, so it gets no facts rather than three that say the same
# thing twice.
set flat [mv 9 white e2e4 inaccuracy 30 10]
set flatList [::reviewcoach::costFacts $flat]
checkEq "a move the balance vocabulary cannot tell apart costs nothing to say" \
    [llength $flatList] 0

# The board stub goes back now: the three blocks above name moves through
# `coordToSAN` - the shared gain, the two rooks on d4 and the balances - and with
# no stub those calls were caught and the moves fell back to their UCI, so the
# checks ran against a tree that could not name a move at all and could pass or
# fail for reasons unrelated to what they name.
rename sc_pos {}

puts "\nthe prose markers"

checkEq "the prose markers come off together" \
    [::reviewcoach::strip "\[Best\] \[%eval +0.20\] \[Phase opening\] moves 1-2 - accuracy W 80.0% B 70.0%, ACPL W 30 B 40. \[Coach\] words"] \
    "\[Best\] \[%eval +0.20\]"

# A phase label is words a reader may write; the figures after it are what only
# this layer writes. A reader's line that names the label is the reader's, and a
# strip that deletes it also deletes whatever they said after it.
checkEq "a reader's line that names a phase label is left alone" \
    [::reviewcoach::strip "1. e4 e5 \[Opening phase\] my own analysis"] \
    "1. e4 e5 \[Opening phase\] my own analysis"

# The sentence after the figures is not a reader's: place writes the block as
# "[label] $figures" and then appends the phase prose with a space on that same
# line (tcl/tools/review_coach.tcl:1708-1710), so the rest of the block's line is
# the coach's own paragraph and the strip takes the whole line. The sentence in
# this fixture stands for that paragraph - not for anything a reader wrote
# beside the block.
checkEq "the coach's phase prose, on the block's own line, goes with the block" \
    [::reviewcoach::strip "\[Opening phase\] moves 1-2 - accuracy W 80.0% B 70.0%, ACPL W 30 B 40. The centre went.\n\[Middlegame phase\] I still like Black here."] \
    "\[Middlegame phase\] I still like Black here."

# What a reader writes is a line of its own, below the block: the block's line
# carries the label and the figures and nothing else, and the reader's sentence
# underneath survives the strip.
checkEq "a reader's line under the coach's block survives it" \
    [::reviewcoach::strip "\[Opening phase\] moves 1-2 - accuracy W 80.0% B 70.0%, ACPL W 30 B 40.\nThe centre went.\n\[Middlegame phase\] I still like Black here."] \
    "The centre went.\n\[Middlegame phase\] I still like Black here."

# The header block is the coach's too: turning the coach off has to take it
# away, and the report's own header must survive.
puts "\nthe header block"

set ::loc 0
set ::comments [dict create]
proc sc_move {what {n 0}} {
    if {$what eq "ply"} { set ::loc $n }
    return ""
}
proc sc_pos {what args} {
    switch -- $what {
        location { return $::loc }
        getComment { return [expr {[dict exists $::comments $::loc] ? [dict get $::comments $::loc] : ""}] }
        setComment { dict set ::comments $::loc [lindex $args 0] ; return "" }
    }
    return ""
}
namespace eval ::review {}
proc ::review::cursorSave {} { return [list $::loc 0] }
proc ::review::cursorRestore {c} { set ::loc [lindex $c 0] ; return 1 }

dict set ::comments 0 "\[Game review\]\n  White: 90% accuracy\n\nSummary: old story\nLevel: old level\nOpening: old name"
::reviewcoach::stripHeaderAtStart
check "the header summary comes off" \
    [expr {[string first "old story" [dict get $::comments 0]] < 0 \
        && [string first "old level" [dict get $::comments 0]] < 0 \
        && [string first "old name" [dict get $::comments 0]] < 0}]
check "and the report header stays" \
    [expr {[string first "\[Game review\]" [dict get $::comments 0]] >= 0}]

# The report's own lines are indented under [Game review] and say "White:" and
# "Phases:", so a label at the start of a line is the coach's and nobody else's.
checkEq "an indented report line is not a header block" \
    [::reviewcoach::stripHeader "\[Game review\]\n  White: 90%\n  Phases: opening"] \
    "\[Game review\]\n  White: 90%\n  Phases: opening"

puts "\nthe same results set gives the same prompts"

checkEq "the prompts are byte-identical on a second build" \
    [::reviewcoach::buildPrompts $judged $game] $prompts
checkEq "and the order the game's facts were written in does not matter" \
    [::reviewcoach::buildPrompts $judged [dict create opening "Test Opening" result 0-1]] $prompts
# No clock, no random: a prompt that changed between two runs of the same game
# would be a prompt nobody could check.
foreach p {banWords gameMeta movePrompt momentPrompt phasePrompt summaryPrompt parseSummary buildPrompts} {
    set body [info body ::reviewcoach::$p]
    check "$p reads no clock and no random" \
        [expr {![regexp -- {\m(rand|srand|clock)\M} $body]}]
}

puts "\nthe summary reply"

set sm [::reviewcoach::parseSummary "summary: one line.\nLevel: club.\nOPENING: NONE"]
checkEq "the summary tag is read whatever its case" [dict get $sm summary] "one line."
checkEq "and NONE is no opening" [dict get $sm opening] ""
checkEq "the blocks that come back are the two the writer wants" \
    [lsort [dict keys $sm]] {opening summary}
check "an unexpected LEVEL line is ignored, not written into the summary" \
    [expr {[string first "club" [dict get $sm summary]] < 0}] [dict get $sm summary]

# A reply missing a block comes back with that block empty, so the writer writes
# no line for it; the reply is not read as if the block had been there.
set half [::reviewcoach::parseSummary "SUMMARY: a story.\nLEVEL: club player"]
checkEq "a reply missing a block keeps the blocks it has" [dict get $half summary] "a story."
checkEq "and the missing block comes back empty" [dict get $half opening] ""
check "and the old LEVEL line stays out of the summary" \
    [expr {[string first "club player" [dict get $half summary]] < 0}] [dict get $half summary]

# An extra block is not one of the two the writer has, so it cannot land in one
# of them.
set extra [::reviewcoach::parseSummary "SUMMARY: a story.\nLEVEL: club player\nOPENING: the Italian\nMOTIFS: a fork"]
checkEq "a block the prompt never asked for is not invented" \
    [lsort [dict keys $extra]] {opening summary}
checkEq "and the blocks that were asked for still land" [dict get $extra opening] "the Italian"

# A model that wraps the paragraph puts its continuation on the next line. The
# block is written on one line, so the continuation belongs to the line it
# follows rather than being dropped.
set wrapped [::reviewcoach::parseSummary "SUMMARY: first line of the story\nand its continuation.\nOPENING: French"]
checkEq "a wrapped summary paragraph keeps its continuation line" \
    [dict get $wrapped summary] "first line of the story and its continuation."
checkEq "and the opening after it still lands" [dict get $wrapped opening] "French"
# Prose after the OPENING line is not part of the opening's name: an unlabelled
# line once ran on into the value ("French: Advance A closing aside ...").
set trailing [::reviewcoach::parseSummary "SUMMARY: the game turned on move 9, and White won a rook for it.\nOPENING: French: Advance\nA closing aside the model added."]
checkEq "an unlabelled line after OPENING does not join the opening name" \
    [dict get $trailing opening] "French: Advance"
checkEq "and the summary is left alone by it" \
    [dict get $trailing summary] "the game turned on move 9, and White won a rook for it."
# The opening's name may still start on the line after its label: the label
# alone was the shape a wrapped value took, and only a line after a VALUE is
# the model's added prose.
set wrappedOpen [::reviewcoach::parseSummary "SUMMARY: the game turned on move 9, and White won a rook for it.\nOPENING:\nFrench: Advance\nA closing aside the model added."]
checkEq "an opening name on the line after its label is read" \
    [dict get $wrappedOpen opening] "French: Advance"
checkEq "and the summary is left alone by it" \
    [dict get $wrappedOpen summary] "the game turned on move 9, and White won a rook for it."
# A reply that is only an old LEVEL line counts as labelled, so it does not
# fall back to dumping the label into the summary.
set onlyLevel [::reviewcoach::parseSummary "LEVEL: both played like club players."]
checkEq "a reply that is only an old LEVEL line has no summary" \
    [list [dict get $onlyLevel summary] [dict get $onlyLevel opening]] [list "" ""]

# An empty labelled line carries no value: it must neither wipe a block that a
# previous line filled, nor pass for a reply with no labels at all (which would
# dump the whole labelled text into the summary and print SUMMARY:/LEVEL: onto
# the scoresheet).
set wiped [::reviewcoach::parseSummary "SUMMARY: a story.\nSUMMARY:"]
checkEq "an empty labelled line does not wipe the block above it" [dict get $wiped summary] "a story."
set emptyLabel [::reviewcoach::parseSummary "SUMMARY:\nLEVEL: club"]
checkEq "and an empty labelled line is not read as the whole reply" \
    [dict get $emptyLabel summary] ""

# No labels at all: the prompt asks for two labelled lines, and a reply that
# ignores the shape is still read, as one summary.
set plain [::reviewcoach::parseSummary "A single line of prose."]
checkEq "an unlabelled reply is read as the summary" [dict get $plain summary] "A single line of prose."
checkEq "and it leaves the other block empty" [dict get $plain opening] ""

puts "\nthe game's identifying facts"

# No game open: the meta is empty rather than raising.
set gm [::reviewcoach::gameMeta]
check "with no game open the meta is empty" \
    [expr {[dict get $gm result] eq "" && [dict get $gm opening] eq ""}]
checkEq "and it carries the two facts a prompt needs" [lsort [dict keys $gm]] {opening result}

proc sc_game {what args} {
    if {$what eq "tags"} {
        switch -- [lindex $args 1] {
            Result { return " 1-0 " }
            Opening { return " Sicilian Defence " }
        }
    }
    return ""
}
set gm [::reviewcoach::gameMeta]
checkEq "the result is read off the game's tags" [dict get $gm result] "1-0"
checkEq "and the opening name" [dict get $gm opening] "Sicilian Defence"

# A header that carries only an ECO code still has a name in the opening table:
# the prose must not be told the name is missing when it can be derived.
proc sc_game {what args} {
    if {$what eq "tags"} {
        switch -- [lindex $args 1] {
            Opening { return "" }
            ECO { return "B20" }
        }
    }
    return ""
}
namespace eval ::auto_comment {}
proc ::auto_comment::getOpeningName {eco} {
    if {$eco eq "B20"} { return "Sicilian Defence" }
    return $eco
}
set gm [::reviewcoach::gameMeta]
checkEq "an ECO code alone still gives the opening its name" [dict get $gm opening] "Sicilian Defence"

# A "name" that is only the code repeated is not a name.
proc ::auto_comment::getOpeningName {eco} { return $eco }
set gm [::reviewcoach::gameMeta]
check "a name that is only the code is not a name" [expr {[dict get $gm opening] eq ""}]

puts "\nthe same input gives the same facts"

checkEq "move facts are deterministic" [::reviewcoach::moveFacts $m] $facts
checkEq "game facts are deterministic" \
    [::reviewcoach::gameFacts $moves [dict create result 0-1 opening "Test Opening"]] $gf
checkEq "so is the move prompt" [::reviewcoach::movePrompt $m $doc] $mp

# ── the notation the scoresheet uses survives the reply cleaner ─────────────
#
# `::auto_comment::cleanupText` upper-cases a lower-case piece letter, and a
# b-file pawn capture is spelled exactly like a lower-case bishop capture: it
# rewrites "9.bxc6" to "9.Bxc6", a different move from the one the scoresheet
# annotates (checked against that function: 9.axb6 and 9.Bxc6 are untouched and
# "nf3" becomes "Nf3"). The move rules tell the model to copy each annotation as
# FACTS writes it, so a normal review reaches this. FACTS knows what it wrote.
puts "\nthe cleaner cannot turn a pawn capture into a piece capture"

set pawnCapture [dict create ply 17 side white played b5c6 classification mistake san bxc6]
# A game with only the pawn capture on c6: the capital the cleaner wrote is that
# pawn capture, and FACTS' spelling goes back.
checkEq "a b-file pawn capture keeps its file letter" \
    [::reviewcoach::keepFactsSan "The reply is 9.Bxc6, and it wins a pawn." [list $pawnCapture]] \
    "The reply is 9.bxc6, and it wins a pawn."
checkEq "and a second mention of it is restored too" \
    [::reviewcoach::keepFactsSan "9.Bxc6 is better than 9.Bxc6." [list $pawnCapture]] \
    "9.bxc6 is better than 9.bxc6."
checkEq "an a-file pawn capture is left alone" \
    [::reviewcoach::keepFactsSan "so 9.axb6 is called for." [list $pawnCapture]] \
    "so 9.axb6 is called for."
# A bishop capture of the same square: FACTS writes it with a capital, so there
# is nothing to restore and nothing to change.
set bishopCapture [dict create ply 21 side black played d7c6 classification mistake san Bxc6]
checkEq "a real bishop capture is left alone" \
    [::reviewcoach::keepFactsSan "so 9.Bxc6 is called for." [list $bishopCapture]] \
    "so 9.Bxc6 is called for."
checkEq "text with no such annotation is unchanged" \
    [::reviewcoach::keepFactsSan "White stood better and lost." [list $pawnCapture]] \
    "White stood better and lost."
# A reply that copied the FACTS token verbatim is the normal path, and it is
# written as it arrived.
checkEq "the FACTS token a reply copied is not touched" \
    [::reviewcoach::keepFactsSan "9.bxc6 keeps the pawn." [list $pawnCapture]] \
    "9.bxc6 keeps the pawn."
# The game, not the token, is the evidence. A game that itself contains a bishop
# capture on c6 may be naming that move, so the capital is left as the model
# wrote it - here it is a real bishop capture the pawn capture must not overwrite.
checkEq "a game that also names a bishop capture on the square leaves the capital alone" \
    [::reviewcoach::keepFactsSan "so 9.Bxc6 is called for." [list $pawnCapture $bishopCapture]] \
    "so 9.Bxc6 is called for."
# FACTS writes a bishop capture with check as `Bxc6+` and with mate as `Bxc6#`,
# and the game's SANs keep the suffix. Looking the bare `Bxc6` up against those
# spellings found nothing, so a real bishop capture with check was rewritten to
# the pawn capture; the comparison now trims the suffix first.
set bishopCheck [dict create ply 21 side black played d7c6 classification mistake san {Bxc6+}]
checkEq "a bishop capture with check is left alone" \
    [::reviewcoach::keepFactsSan "so 9.Bxc6+ is called for." [list $pawnCapture $bishopCheck]] \
    "so 9.Bxc6+ is called for."
set bishopMate [dict create ply 21 side black played d7c6 classification mistake san {Bxc6#}]
checkEq "a bishop capture with mate is left alone" \
    [::reviewcoach::keepFactsSan "so 9.Bxc6# is called for." [list $pawnCapture $bishopMate]] \
    "so 9.Bxc6# is called for."
# The other side of the same coin: a pawn capture with check is still a pawn
# capture, and the suffix is not part of what is put back.
set pawnCheck [dict create ply 17 side white played b5c6 classification mistake san {bxc6+}]
checkEq "a b-file pawn capture with check keeps its file letter and its check" \
    [::reviewcoach::keepFactsSan "so 9.Bxc6+ wins a pawn with check." [list $pawnCheck]] \
    "so 9.bxc6+ wins a pawn with check."

# ── the prose layer: where the text lands and what replaces it ────────────────
#
# A review is a scoresheet the reader comes back to, so the coach's text has to
# sit beside the labels without burying them, and a second review has to replace
# it rather than stack a second copy. The board is stubbed: what is under test is
# which comment gets which block, and what a strip takes off.
puts "\nthe prose block comes off and nothing else does"

checkEq "a coach note goes, the label and the score stay" \
    [::reviewcoach::strip "\[Best\] \[%eval +0.20\]\n\n\[Coach\] The knight came out."] \
    "\[Best\] \[%eval +0.20\]"
checkEq "a phase block goes the same way" \
    [::reviewcoach::strip "\[Mistake\] \[%eval -1.00\]\n\n\[Phase opening\] moves 1-8 - accuracy W 80.0% B 70.0%, ACPL W 30 B 40."] \
    "\[Mistake\] \[%eval -1.00\]"
# The defect this replaces: a block rule that ran to the next "[" took the
# reader's own note with it. A note UNDER the block is theirs and stays.
checkEq "a note the reader wrote under the block survives" \
    [::reviewcoach::strip "\[Best\]\n\[Coach\] A note.\n\nMy own thought."] \
    "\[Best\]\n\nMy own thought."
checkEq "and so does one above it" \
    [::reviewcoach::strip "My own thought.\n\n\[Coach\] A note."] \
    "My own thought."
checkEq "a comment with no coach block is untouched" \
    [::reviewcoach::strip "\[Best\] \[%eval +0.10\]"] "\[Best\] \[%eval +0.10\]"
# The figures and the label are ONE line, so the strip may not let the gap
# between them cross a line break: a reader who writes "[Opening phase]" and
# pastes the figures on the next line would have had that line deleted with it,
# and a full review saves the deletion even with coaching off.
set twoLines "\[Opening phase\]\nmoves 1-8 - accuracy W 80.0% B 70.0%, ACPL W 30 B 40."
checkEq "a label with its figures on the next line is not a block" \
    [::reviewcoach::strip $twoLines] $twoLines
set splitLabel "\[Phase\nopening\] moves 1-8 - accuracy W 80.0% B 70.0%, ACPL W 30 B 40."
checkEq "and the legacy label cannot span a line break either" \
    [::reviewcoach::strip $splitLabel] $splitLabel
checkEq "the same label and figures on one line still go" \
    [::reviewcoach::strip "\[Opening phase\] moves 1-8 - accuracy W 80.0% B 70.0%, ACPL W 30 B 40."] ""
checkEq "an empty comment stays empty" [::reviewcoach::strip ""] ""
# The writer stores each block inside its colour span; the strip has to take the
# wrapper with the text, and a wrapped header line the same way.
checkEq "a wrapped coach note goes with its span" \
    [::reviewcoach::strip [coachSpan {[Coach] A note.}]] ""
checkEq "a wrapped phase block goes with its span" \
    [::reviewcoach::strip [coachSpan {[Opening phase] moves 1-2 - accuracy W 80.0% B 70.0%, ACPL W 30 B 40.}]] ""
checkEq "a wrapped header line is stripped" \
    [::reviewcoach::stripHeader [coachSpan {Summary: A story.}]] ""
checkEq "the wrapped header's neighbours survive" \
    [::reviewcoach::stripHeader "[coachSpan {Summary: A story.}]\n[coachSpan {Level: Club.}]\nMy note."] \
    "My note."

puts "\nwhere each answer lands"

# The board: a comment per ply, addressed the way scid addresses it.
set ::fakeLen 8
set ::fakeLoc 0
set ::fakeComments {}
set ::fakeTags {Result 1-0 Opening {Test Opening} ECO B20}
proc sc_move {what n} {
    if {$what eq "ply" && $n <= $::fakeLen} { set ::fakeLoc $n }
    return
}
proc sc_pos {args} {
    switch -- [lindex $args 0] {
        location { return $::fakeLoc }
        getComment {
            if {[dict exists $::fakeComments $::fakeLoc]} {
                return [dict get $::fakeComments $::fakeLoc]
            }
            return ""
        }
        setComment { dict set ::fakeComments $::fakeLoc [lindex $args 1] ; return "" }
    }
    return ""
}
proc sc_game {what args} {
    if {$what eq "number"} { return 7 }
    if {$what eq "tags"} {
        if {[dict exists $::fakeTags [lindex $args 1]]} {
            return " [dict get $::fakeTags [lindex $args 1]] "
        }
    }
    return ""
}
# The report's own half, stubbed: placement must not depend on how the report
# collects or where it splits the phases.
proc ::reviewreport::collect {p results} {
    set out {}
    for {set ply 1} {$ply <= 8} {incr ply} {
        lappend out [dict create ply $ply]
    }
    return $out
}
proc ::reviewreport::phaseSplit {moves} {
    return [dict create \
        opening [dict create from 1 to 4 accW 83.2 accB 79.1 acplW 34 acplB 41] \
        middlegame [dict create from 5 to 8 accW 71.0 accB 66.5 acplW 55 acplB 62]]
}

set ::fakeComments [dict create 5 "\[Mistake\] \[%eval -2.10\]"]
set prompts {}
foreach {kind key prompt} {
    summary 0 "the summary prompt"
    phase opening "the opening prompt"
    phase middlegame "the middlegame prompt"
    moment 5 "the moment prompt"
    moment 6 "a moment that never answered"
} {
    lappend prompts [dict create kind $kind key $key prompt $prompt]
}
set results {}
dict set results [list summary 0 "the summary prompt"] \
    "SUMMARY: The game turned on move 3.\nOPENING: Test Opening."
dict set results [list phase opening "the opening prompt"] "Both sides developed."
dict set results [list phase middlegame "the middlegame prompt"] "Black lost the thread."
dict set results [list moment 5 "the moment prompt"] "The bishop was never developed."
# The moment at ply 6 failed: no text at all for it.

set ::reviewcoach::game 7
::reviewcoach::place {} {} $prompts $results
check "the summary block is at the start of the game" \
    [expr {[dict get $::fakeComments 0] eq \
        "[coachSpan {Summary: The game turned on move 3.}]\n[coachSpan {Opening: Test Opening.}]"}] \
    [dict get $::fakeComments 0]
check "the summary block carries the coach's colour" \
    [expr {[string first $::commentcolors::coachColor [dict get $::fakeComments 0]] >= 0}]
checkEq "the opening phase block sits at the phase's last move" \
    [string map {"\n" " | "} [dict get $::fakeComments 4]] \
    [coachSpan {[Opening phase] moves 1-2 - accuracy W 83.2% B 79.1%, ACPL W 34 B 41. Both sides developed.}]
checkEq "the middlegame fits on one line at its own last move" \
    [string map {"\n" " | "} [dict get $::fakeComments 8]] \
    [coachSpan {[Middlegame phase] moves 3-4 - accuracy W 71.0% B 66.5%, ACPL W 55 B 62. Black lost the thread.}]
checkEq "the coach note lands on the move it is about, after the label" \
    [string map {"\n" " | "} [dict get $::fakeComments 5]] \
    "\[Mistake\] \[%eval -2.10\] |  | [coachSpan {[Coach] The bishop was never developed.}]"
# A failed request is a missing sentence, not a missing review.
check "a move whose answer failed gets no coach block" \
    [expr {![dict exists $::fakeComments 6]}]

puts "\na second review replaces the first, it does not stack"

set results2 {}
dict set results2 [list summary 0 "the summary prompt"] \
    "SUMMARY: Replaced.\nLEVEL: New level.\nOPENING: New opening."
dict set results2 [list moment 5 "the moment prompt"] "A new note."
# An old review's Level line sits above the new block: the re-review strips it
# and writes none of its own.
dict set ::fakeComments 0 "[dict get $::fakeComments 0]\n[coachSpan {Level: Old level.}]"
set ::reviewcoach::game 7
::reviewcoach::place {} {} $prompts $results2
checkEq "one coach note on the move, not two" \
    [string map {"\n" " | "} [dict get $::fakeComments 5]] \
    "\[Mistake\] \[%eval -2.10\] |  | [coachSpan {[Coach] A new note.}]"
checkEq "one summary block, with the new text" [dict get $::fakeComments 0] \
    "[coachSpan {Summary: Replaced.}]\n[coachSpan {Opening: New opening.}]"
check "the old Level line is gone and no new one is written" \
    [expr {[string first "Old level" [dict get $::fakeComments 0]] < 0 \
        && [string first "New level" [dict get $::fakeComments 0]] < 0 \
        && [string first "Level:" [dict get $::fakeComments 0]] < 0}] [dict get $::fakeComments 0]
check "the old opening sentence is gone" \
    [expr {[string first "Both sides developed" [dict get $::fakeComments 4]] < 0}]
# And the phase that answered nothing this time still shows its figures.
checkEq "a phase with no new prose keeps its figures only" \
    [string map {"\n" " | "} [dict get $::fakeComments 4]] \
    [coachSpan {[Opening phase] moves 1-2 - accuracy W 83.2% B 79.1%, ACPL W 34 B 41.}]
check "the middlegame's old sentence went with the old run" \
    [expr {[string first "Black lost the thread" [dict get $::fakeComments 8]] < 0}]

puts "\na reader's note under a block is theirs"

set ::fakeComments [dict create 5 "\[Mistake\] \[%eval -2.10\]\n\n\[Coach\] Old note.\n\nI looked this up: the bishop should have gone to b5."]
set ::reviewcoach::game 7
::reviewcoach::place {} {} [list [dict create kind moment key 5 prompt "the moment prompt"]] \
    [dict create [list moment 5 "the moment prompt"] "A new note."]
set c [dict get $::fakeComments 5]
check "the old note is gone" [expr {[string first "Old note" $c] < 0}] $c
check "the new note is in" [expr {[string first "\[Coach\] A new note." $c] >= 0}] $c
check "and the reader's own line survived" \
    [expr {[string first "I looked this up" $c] >= 0}] $c

# A prompted move can also be the last ply of a phase, so placement writes the
# note and then the phase block onto the same comment. The strip before the
# phase write deleted the note that had just landed, and the reader lost a
# successful answer to a failed one.
puts "\na note and a phase block that share a move both stay"

set ::fakeComments [dict create]
set ::reviewcoach::game 7
set sharedResults {}
dict set sharedResults [list moment 4 "the moment prompt"] "The bishop was never developed."
dict set sharedResults [list phase opening "the opening prompt"] "Both sides developed."
::reviewcoach::place {} {} [list \
    [dict create kind moment key 4 prompt "the moment prompt"] \
    [dict create kind phase key opening prompt "the opening prompt"]] $sharedResults
set sharedComment [dict get $::fakeComments 4]
check "the move note written first is still there" \
    [expr {[string first "\[Coach\] The bishop was never developed." $sharedComment] >= 0}] $sharedComment
check "and the phase block is written beside it" \
    [expr {[string first "\[Opening phase\]" $sharedComment] >= 0}] $sharedComment

# The ask order is the READING order - the errors first, then the game-level
# account - and the moment prompts are queued before the phase prompts. The
# order the blocks are WRITTEN in is what the reader sees, and it is not the ask
# order: a mistake on a phase's last ply shares the phase's node, and the phase
# block belongs above the note about that move, as it read before the ask order
# changed. So the prompts below are in ask order, note first, and the comment
# must still put the phase block first.
puts "\nat a shared node the phase block comes first, whatever the ask order"

set ::fakeComments [dict create]
set ::reviewcoach::game 7
set orderResults {}
dict set orderResults [list moment 4 "the moment prompt"] "The bishop was never developed."
dict set orderResults [list phase opening "the opening prompt"] "Both sides developed."
::reviewcoach::place {} {} [list \
    [dict create kind moment key 4 prompt "the moment prompt"] \
    [dict create kind phase key opening prompt "the opening prompt"]] $orderResults
set sharedComment [dict get $::fakeComments 4]
check "the note is at the shared node" \
    [expr {[string first "\[Coach\] The bishop was never developed." $sharedComment] >= 0}] $sharedComment
check "and so is the phase block" \
    [expr {[string first "\[Opening phase\]" $sharedComment] >= 0}] $sharedComment
check "the phase block is written above the note, though the note was asked first" \
    [expr {[string first "\[Opening phase\]" $sharedComment] <
           [string first "\[Coach\]" $sharedComment]}] $sharedComment

puts "\nwith the coach off the tool's prose goes and nothing else does"

set ::fakeComments [dict create \
    0 "\[Game review\]\n  White: A\n  Black: B\n  Phases: 2\n\nSummary: Old summary.\nLevel: Old level.\nOpening: Old opening." \
    4 "\[Best\] \[%eval +0.40\]\n\n\[Phase opening\] moves 1-2 - accuracy W 80.0% B 70.0%, ACPL W 30 B 40.\n\nMy note." \
    5 "\[Mistake\] \[%eval -2.10\]\n\n\[Coach\] Old note."]
set ::reviewcoach::game 7
::reviewcoach::clear {} {}
checkEq "the header block is gone, the report's header is not" \
    [dict get $::fakeComments 0] \
    "\[Game review\]\n  White: A\n  Black: B\n  Phases: 2"
checkEq "the phase block is gone and the reader's line under it stays" \
    [dict get $::fakeComments 4] "\[Best\] \[%eval +0.40\]\n\nMy note."
checkEq "the coach note is gone, the label and the score stay" \
    [dict get $::fakeComments 5] "\[Mistake\] \[%eval -2.10\]"

puts "\ncancelling says what was kept"

# The module asks ::tr for its strings; a tclsh test has no language files, so
# these are the English text the languages carry.
proc tr {tag} {
    switch -- $tag {
        ReviewCoachKept { return "Review cancelled: %s of %s coach notes were kept." }
        ReviewCoachFailed { return "Coach prose: %s of %s answers failed; %s came back with prose. The first failure was: %s" }
        ReviewCoachNoModel { return "Coach prose is on, but no model is configured." }
        ReviewCoachDiscarded { return "The review is complete, but the coach prose was discarded." }
        ReviewCoachSummaryLabel { return "Resumen" }
        ReviewCoachLevelLabel { return "Nivel" }
        ReviewCoachOpeningLabel { return "Apertura" }
        ReviewReportOpening { return "apertura" }
        default {
            # The catalogues carry the three phase keys; a tclsh test sources
            # no language file, so the stub carries what the Spanish one says.
            if {[info exists ::language] && $::language eq "S"} {
                switch -- $tag {
                    ReviewCoachOpeningPhase { return "Fase de apertura" }
                    ReviewCoachMiddlegamePhase { return "Fase de medio juego" }
                }
            }
        }
    }
    return $tag
}
proc tk_messageBox {args} { lappend ::boxes $args ; return ok }
set ::boxes {}
set ::reviewcoach::game 7
::reviewcoach::finish {} {} [list [dict create kind moment key 5 prompt p]] "" \
    [dict create "moment 5 p" "the knight left the pawn on e5 undefended and the bishop took it"] {} 1
check "a cancelled run reports what it kept" [expr {[llength $::boxes] == 1}]
check "in a sentence naming both counts" \
    [expr {[string first "1 of 1" [lindex [lindex $::boxes 0] end]] >= 0}] $::boxes

# The shape rule holds on every path, not only in the batch: an answer that is
# the right subject and the wrong size is missing prose, not prose.
set ::boxes {}
::reviewcoach::finish {} {} [list [dict create kind phase key opening prompt p]] "" \
    [dict create [list phase opening p] "The opening was level."] {} 0
checkEq "a four-word phase answer is not placed" [llength $::boxes] 1
check "and it is counted as missing, not as written" \
    [expr {[string first "1 of 1" [lindex $::boxes 0]] >= 0}] [lindex $::boxes 0]
set ::boxes {}
set ::reviewcoach::game 99
::reviewcoach::finish {} {} {} "" {} {} 0
check "a game that changed under the model is reported, not silent" \
    [expr {[llength $::boxes] == 1}]
set ::boxes {}
set ::reviewcoach::game 7
::reviewcoach::finish {} {} {} "" {} {} 0
check "an ordinary finish says nothing" [expr {[llength $::boxes] == 0}]

# A question that failed is prose the game does not get, and a review that
# quietly writes none reads as "the coach had nothing to say". Say it once, with
# the count and the first reason, so a model that answered nothing is
# diagnosable rather than guessed at.
set ::boxes {}
set ::prompts [list [dict create kind moment key 5 prompt p max 0] \
                    [dict create kind moment key 6 prompt q max 0]]
::reviewcoach::finish {} {} $::prompts "" {} \
    [dict create "moment 6 q" "no content in the completion"] 0
check "a failed question is reported, not silent" [expr {[llength $::boxes] == 1}]
set ::msg [lindex [lindex $::boxes 0] end]
check "in a sentence with both counts" \
    [expr {[string first "1 of 2" $::msg] >= 0}] $::msg
check "and the reason the model gave" \
    [expr {[string first "no content in the completion" $::msg] >= 0}] $::msg
set ::boxes {}

# The callback that closes the run is told which of the two endings it got:
# a cancelled queue is not a finished one, and the driver states it as such.
set ::endArgs {}
set ::boxes {}
::reviewcoach::finish {} {} {} [list apply {{args} {set ::endArgs $args}}] {} {} 1
checkEq "a cancelled finish tells its callback so" $::endArgs 1
set ::endArgs {}
::reviewcoach::finish {} {} {} [list apply {{args} {set ::endArgs $args}}] {} {} 0
checkEq "and a finished one says it finished" $::endArgs 0

puts "\nstarting the queue"

namespace eval ::reviewprose {}
namespace eval ::auto_comment {}
set ::proseRun {}
proc ::reviewprose::run {prompts onProgress onDone {onText ""}} {
    lappend ::proseRun [list $prompts $onProgress $onDone $onText]
    return 1
}
proc ::auto_comment::providerReady {} { return $::providerWhy }
# What the prompts would be: the wire from the queue to the model is what this
# section checks, not the prompt texts (they are checked above).
proc ::reviewcoach::buildPrompts {moves game} {
    return [list [dict create kind moment key 5 prompt "a prompt" max 320]]
}
set ::providerWhy "no model selected"
set ::boxes {}
set ::reviewcoach::game 7
checkEq "with no provider the coach does not start" \
    [::reviewcoach::start {} {} ""] 0
check "and says why, once" [expr {[llength $::boxes] == 1}]
checkEq "nothing was asked of the model" $::proseRun {}
set ::providerWhy ""
checkEq "with a provider the queue starts" [::reviewcoach::start {} {} ""] 1
check "the queue was given prompts" \
    [expr {[llength [lindex [lindex $::proseRun 0] 0]] > 0}]
check "and a callback for when it finishes" \
    [expr {[lindex [lindex $::proseRun 0] 2] ne ""}]
checkEq "and no live view when the caller gave none" \
    [lindex [lindex $::proseRun 0] 3] ""
set liveCmd [list ::reviewdriver::proseLive ptok]
checkEq "a live view is handed to the queue with the prompts" \
    [::reviewcoach::start {} {} "" "" $liveCmd] 1
checkEq "as the caller built it" [lindex [lindex $::proseRun end] 3] $liveCmd
checkEq "the game the review belongs to is remembered" $::reviewcoach::game 7
# A queue that refuses to start (one is already running) must not leave this run
# waiting for a callback that will never come: the run ends instead.
proc ::reviewprose::run {prompts onProgress onDone {onText ""}} { return 0 }
checkEq "a refused queue makes the coach say it did not start" \
    [::reviewcoach::start {} {} ""] 0
checkEq "and the game it was writing for is forgotten" $::reviewcoach::game ""

puts "\nthe whole game is asked in one request"

# Five questions, five round trips, four failures: a game whose facts are all in
# hand before the first question can travel in one request. This is that path -
# one call to the model, answers placed by the same keys the queue uses.
# The real batch prompt and parse: this section grades them together with the
# coach, and a stub of both would grade nothing.
source [file join $root tcl tools review_prose.tcl]
# The six prompts are not what the model sees: the batch is, and it numbers the
# questions in list order. Read the one text that is sent and check that the
# moves are asked first, the phases after them, and the summary last.
set orderBatch [::reviewprose::batchPrompt $orderPrompts]
set idMove [::reviewprose::itemId [lindex $orderPrompts 0]]
set idPhase [::reviewprose::itemId [lindex $orderPrompts 3]]
set idSum [::reviewprose::itemId [lindex $orderPrompts 5]]
set atMove [string first "QUESTION 1 of 6 - answer as \[$idMove\]:" $orderBatch]
set atPhase [string first "QUESTION 4 of 6 - answer as \[$idPhase\]:" $orderBatch]
set atSum [string first "QUESTION 6 of 6 - answer as \[$idSum\]:" $orderBatch]
check "the batch asks a move question first" [expr {$atMove >= 0}] $atMove
check "then the first phase" [expr {$atPhase > $atMove}] "move=$atMove phase=$atPhase"
check "and the summary is the last question it asks" [expr {$atSum > $atPhase}] \
    "phase=$atPhase summary=$atSum"
set ::proseRun {}
proc ::reviewprose::run {prompts onProgress onDone {onText ""}} {
    lappend ::proseRun [list $prompts $onProgress $onDone]
    return 1
}
proc ::reviewcoach::buildPrompts {moves game} {
    return [list \
        [dict create kind moment key 5 prompt "question five" max 0] \
        [dict create kind phase key opening prompt "question opening" max 0]]
}
set ::batchReq ""
proc ::auto_comment::queryAsync {prompt max cb {timeout ""} {progress ""}} {
    set ::batchReq [list $prompt $max $cb $timeout $progress]
    return "batchtoken"
}
set ::providerWhy ""
set ::placed {}
proc ::reviewcoach::place {p moves prompts results} { set ::placed $results ; return 1 }
set ::reviewcoach::game 7
checkEq "two questions go out as one request" [::reviewcoach::start {} {} ""] 1
checkEq "nothing went through the per-item queue" $::proseRun {}
set batch [lindex $::batchReq 0]
check "the one prompt carries both ids" \
    [expr {[string first "\[moment 5\]" $batch] >= 0 \
        && [string first "\[phase opening\]" $batch] >= 0}] $batch
checkEq "and asks for no token cap" [lindex $::batchReq 1] 0
# The whole-game request carries no ceiling of its own: the transport reads the
# coach's Request ceiling setting (default no limit), so one setting covers both
# the batch and the per-question queue.
checkEq "the batch passes no ceiling of its own" [lindex $::batchReq 3] ""
# The live view is the caller's command, passed on unchanged: the coach does not
# know what a reader is shown, it only carries the view to the request.
set liveCmd [list ::reviewdriver::proseLive ptok]
::reviewcoach::start {} {} "" "" $liveCmd
checkEq "the live view reaches the whole-game request" [lindex $::batchReq 4] $liveCmd

# A transport that cannot send at all schedules its own ERROR callback; the run
# belongs to the batch either way, and the per-question queue must not also start
# - two paths would finish the same run.
set ::proseRun {}
set ::batchReq {}
proc ::auto_comment::queryAsync {prompt max cb {timeout ""} {progress ""}} { return "" }
checkEq "a batch the transport refused still owns the run" [::reviewcoach::start {} {} ""] 1
checkEq "and the queue is not started beside it" $::proseRun {}
proc ::auto_comment::queryAsync {prompt max cb {timeout ""} {progress ""}} {
    set ::batchReq [list $prompt $max $cb $timeout]
    return "batchtoken"
}
# The refused batch took the run with it; the section below is about a batch that
# went out, so one is started with the recording transport again.
set ::placed {}
set ::boxes {}
::reviewcoach::start {} {} ""

# The batch is a run in flight, and Cancel has to be able to say so: it does not
# go through the per-question queue, so the queue's status cannot speak for it.
check "the whole-game request is a run in flight" [::reviewcoach::batchActive]

# The reply is placed against the questions by the keys the queue already uses.
set cb [lindex $::batchReq 2]
{*}$cb "\[moment 5\]: The knight left the pawn on e5 undefended, and the bishop took it while the queen was still on d1.\n\[phase opening\]: The phase began level and ended with Black ahead: the knight left the pawn on e5 undefended and the bishop took it, and White never recovered the pawn."
checkEq "each answer lands on its own question" [dict size $::placed] 2
checkEq "the moment's prose is the moment's" \
    [dict get $::placed [list moment 5 "question five"]] "The knight left the pawn on e5 undefended, and the bishop took it while the queen was still on d1."

# Cancelled while the request is out: nothing is placed, and nothing is reported,
# because the run was closed when the reader stopped it.
set ::placed {}
set ::boxes {}
::reviewcoach::start {} {} ""
set cb [lindex $::batchReq 2]
checkEq "the batch can be stopped" [::reviewcoach::batchStop] 1
check "and it is no longer a run in flight" [expr {![::reviewcoach::batchActive]}]
{*}$cb "\[moment 5\]: The knight left the pawn on e5 undefended, and the bishop took it while the queen was still on d1.\n\[phase opening\]: The phase began level and ended with Black ahead, and White never recovered the pawn after the knight left e5 undefended."
checkEq "a cancelled batch places nothing" [dict size $::placed] 0
checkEq "and reports nothing" [llength $::boxes] 0

# A refused send right after a cancelled batch: the cancel flag is cleared before
# the request goes out, so the ERROR the transport schedules is not mistaken for a
# late answer to the batch the user stopped, and the run still closes.
set ::batchReq ""
proc ::auto_comment::queryAsync {prompt maxTokens cb {timeout ""} {progress ""}} {
    set ::batchReq [list $prompt $maxTokens $cb $timeout]
    return ""
}
::reviewcoach::start {} {} ""
checkEq "a refused batch send is attempted" [llength $::batchReq] 4
{*}[lindex $::batchReq 2] "ERROR: request failed: the endpoint URL is not http or https: \"api.example.com\""
checkEq "and its failure reaches the review instead of dying on the old flag" \
    [llength $::boxes] 1

# A batch answer is written to the scoresheet like any other: cleaned first, so a
# bracketed aside of the model's own cannot become a token of the review's.
set ::placed {}
::reviewcoach::start {} {} ""
set cb [lindex $::batchReq 2]
{*}$cb "\[moment 5\]: The knight left the pawn on e5 undefended \[sic\], and the bishop took it while the queen was still on d1.\n\[phase opening\]: The phase began level and ended with Black ahead, and White never recovered the pawn after the knight left e5 undefended."
set momentText [dict get $::placed [list moment 5 "question five"]]
check "the bracket of the model's own does not reach the game" \
    [expr {[string first {[} $momentText] < 0}] $momentText

# A reply that never named a question is not the end of that question: the
# answers that arrived are kept, and the one that did not is asked again on its
# own. One request is a gamble; the retry is what makes it a recoverable one.
set ::placed {}
set ::proseRun {}
proc ::auto_comment::queryAsync {prompt max cb {timeout ""} {progress ""}} { set ::batchReq [list $prompt $max $cb $timeout] ; return "batchtoken" }
::reviewcoach::start {} {} ""
set cb [lindex $::batchReq 2]
set ::boxes {}
{*}$cb "\[moment 5\]: The knight left the pawn on e5 undefended, and the bishop took it while the queen was still on d1."
checkEq "nothing is placed while the re-ask is open" [dict size $::placed] 0
checkEq "and the unanswered question is asked again" [llength $::proseRun] 1
set retry [lindex $::proseRun 0]
checkEq "the re-ask carries only the unanswered question" [llength [lindex $retry 0]] 1
checkEq "and it is the phase that was missing" [dict get [lindex [lindex $retry 0] 0] key] opening
checkEq "nothing is reported as failed while the re-ask is open" [llength $::boxes] 0
# The re-ask answers: both answers are placed and the run closes clean.
{*}[lindex $retry 2] [dict create [list phase opening "question opening"] \
    "The opening stayed level: Black never converted the pawn, and White met every idea without a slip."] {} 0
checkEq "both answers are placed, the batch's and the re-ask's" [dict size $::placed] 2
checkEq "and the run reports no failure" [llength $::boxes] 0

# A reply cut at its budget was cut in its last answer only. The answers before
# it were finished, and one that happens to end without a full stop is still
# whole: trimming it to its last full stop threw it away and asked again.
set ::placed {}
set ::proseRun {}
set ::auto_comment::cutOff 1
::reviewcoach::start {} {} ""
{*}[lindex $::batchReq 2] "\[moment 5\]: The knight left the pawn on e5 undefended, and the bishop took it while the queen was still on d1\n\[phase opening\]: The phase began level and ended with Black ahead, and White never recovered the pawn after the knight left e5. Then White tried to"
set ::auto_comment::cutOff 0
check "a finished answer before the cut is kept whole" \
    [dict exists $::placed [list moment 5 "question five"]] $::placed
check "and the answer that was cut loses its unfinished sentence" \
    [expr {[dict exists $::placed [list phase opening "question opening"]] \
        && [string first "Then White" [dict get $::placed [list phase opening "question opening"]]] < 0}] $::placed

# A request that failed outright leaves every question unanswered, and the run
# says so: one request failing used to be reported as "1 of 2 answers failed",
# which reads like one answer was lost and the other was written.
set ::boxes {}
::reviewcoach::start {} {} ""
set cb [lindex $::batchReq 2]
{*}$cb "ERROR: request failed: curl: (28) Operation timed out after 180012 milliseconds"
check "a failed request counts every question it carried" \
    [expr {[string first "2 of 2 answers failed" [lindex $::boxes 0]] >= 0}] [lindex $::boxes 0]

# The batch is the coach's usual path, so a gateway that blinks for a second used
# to cost the whole review's prose: "9 of 9 answers failed" from one request. It is
# asked again now, on the same policy as the queue - and the model that was
# answering is still never asked twice.
set ::reviewprose::retryDelays {1 1}
set ::batchAsks {}
proc ::auto_comment::queryAsync {prompt maxTokens cb {timeout ""} {progress ""}} {
    lappend ::batchAsks [list $prompt $timeout $cb $progress]
    return "btok[llength $::batchAsks]"
}
proc batchSettle {cond} {
    for {set i 0} {$i < 200} {incr i} {
        if {[uplevel 1 [list expr $cond]]} { return 1 }
        after 5 {set ::tick 1}
        vwait ::tick
        unset -nocomplain ::tick
    }
    return 0
}
set ::placed {}
set ::boxes {}
set liveCmd [list ::reviewdriver::proseLive ptok]
::reviewcoach::start {} {} "" "" $liveCmd
checkEq "the whole-game request goes out once" [llength $::batchAsks] 1
checkEq "the first attempt is asked with the caller's live view" \
    [lindex [lindex $::batchAsks 0] 3] $liveCmd
{*}[lindex [lindex $::batchAsks 0] 2] \
    "ERROR: the endpoint answered HTTP 502: The request could not be completed. Please try again."
check "a gateway 502 on the whole-game request is asked again" \
    [batchSettle {[llength $::batchAsks] == 2}]
checkEq "and the retry is asked with the same live view" \
    [lindex [lindex $::batchAsks 1] 3] $liveCmd
checkEq "and nothing is reported as failed while it waits" [llength $::boxes] 0
# The second attempt answers: every question is placed and the run closes clean.
{*}[lindex [lindex $::batchAsks 1] 2] \
    "\[moment 5\]: The knight left the pawn on e5 undefended, and the bishop took it while the queen was still on d1.\n\[phase opening\]: The phase began level and ended with Black ahead, and White never recovered the pawn after the knight left e5 undefended."
check "the retry's answer is placed" [expr {[dict size $::placed] == 2}] $::placed
checkEq "and a run answered after a retry reports no failure" [llength $::boxes] 0

# A model that was answering is never asked again: the same policy the queue uses.
set ::batchAsks {}
set ::placed {}
set ::boxes {}
::reviewcoach::start {} {} ""
{*}[lindex [lindex $::batchAsks 0] 2] \
    "ERROR: request failed: Operation timed out after 900012 milliseconds with 0 bytes received"
batchSettle {[llength $::boxes] > 0}
checkEq "a whole-game request that timed out is not asked again" [llength $::batchAsks] 1
check "and the run says every question it carried failed" \
    [expr {[string first "2 of 2 answers failed" [lindex $::boxes 0]] >= 0}] [lindex $::boxes 0]

# Attempts are finite: three, and the failure names the count.
set ::batchAsks {}
set ::placed {}
set ::boxes {}
::reviewcoach::start {} {} ""
for {set i 0} {$i < 3} {incr i} {
    {*}[lindex [lindex $::batchAsks $i] 2] "ERROR: request failed: cannot connect"
    if {$i < 2} { batchSettle {[llength $::batchAsks] > [expr {$i + 1}]} }
}
batchSettle {[llength $::boxes] > 0}
checkEq "the whole-game request stops at three attempts" [llength $::batchAsks] 3
check "and the failure says how many times it was asked" \
    [expr {[string first "asked 3 times" [lindex $::boxes 0]] >= 0}] [lindex $::boxes 0]

# Cancel while a retry waits in its backoff: nothing is re-sent.
set ::batchAsks {}
set ::placed {}
set ::boxes {}
set ::reviewprose::retryDelays {300 300}
::reviewcoach::start {} {} ""
{*}[lindex [lindex $::batchAsks 0] 2] "ERROR: request failed: cannot connect"
::reviewcoach::batchStop
after 400 {set ::tick 1}
vwait ::tick
unset -nocomplain ::tick
checkEq "a cancel during the batch backoff stops the retry that had not been sent" [llength $::batchAsks] 1
# The cancel flag is what a later run clears when it starts; this section called
# the transport directly, so it hands the run back clean.
set ::reviewcoach::batchCancelled 0
set ::reviewprose::retryDelays {2000 8000}

rename ::auto_comment::queryAsync {}
puts "\nthe language the window shows"

# The prose lands in a game comment, so it is written in the language the window
# shows. English is the prompts' own language and needs no directive.
set ::language E
checkEq "English adds no directive" [::reviewcoach::languageDirective] ""
# The label reads as a phrase a reader would write, not an English tag with the
# translated noun behind it ("Phase opening").
checkEq "the phase label puts the words in the reader's order" \
    [::reviewcoach::phaseLabel opening] "Opening phase"
set ::language S
check "Spanish is named in the directive" \
    [expr {[string first "Spanish" [::reviewcoach::languageDirective]] >= 0}]
check "the move prompt carries it" \
    [expr {[string first "Spanish" [::reviewcoach::movePrompt $m $doc]] >= 0}]
check "the phase prompt too" \
    [expr {[string first "Spanish" [::reviewcoach::phasePrompt opening $doc]] >= 0}]
set ssp [::reviewcoach::summaryPrompt $doc]
check "and the summary names it while keeping its two labels" \
    [expr {[string first "Spanish" $ssp] >= 0 && [string first "SUMMARY:" $ssp] >= 0 \
        && [string first "OPENING:" $ssp] >= 0 && [string first "LEVEL:" $ssp] < 0}] $ssp
check "and the directive keeps those two labels" \
    [expr {[string first "labels SUMMARY: and OPENING:" $ssp] >= 0}] $ssp
# A game reviewed before the language changed keeps no stale header: the English
# labels are stripped as well as the translated ones.
checkEq "the header block is stripped in the window's language" \
    [::reviewcoach::stripHeader "Resumen: una historia.\nNivel: club.\nApertura: la italiana"] ""
checkEq "and the English one still is" \
    [::reviewcoach::stripHeader "Summary: a story.\nLevel: club.\nOpening: the Italian"] ""
# The label is looked up in the window's catalogue, and every catalogue now
# carries the three keys; a tclsh test sources no language files, so the stub
# stands in for the catalogue entry a translated window would read.
# The mechanism that uses that entry is what these checks exercise.
checkEq "a catalogue entry, when one exists, is what the label uses" \
    [::reviewcoach::phaseLabel middlegame] "Fase de medio juego"
checkEq "and a block written in the label is stripped, not left beside the new one" \
    [::reviewcoach::strip "\[Best\] \[%eval +0.20\]\n\n\[Middlegame phase\] moves 1-2 - accuracy W 80.0% B 70.0%, ACPL W 30 B 40."] \
    "\[Best\] \[%eval +0.20\]"
checkEq "the label this layer wrote before the reorder is still stripped" \
    [::reviewcoach::strip "\[Best\] \[%eval +0.20\]\n\n\[Phase apertura\] moves 1-2 - accuracy W 80.0% B 70.0%, ACPL W 30 B 40."] \
    "\[Best\] \[%eval +0.20\]"
unset -nocomplain ::language

puts "\nthe phase labels in every catalogue"

# The label is looked up in the window's own catalogue, so a catalogue without
# the key shows an English heading in a translated window while the figures
# beside it translate. The languages come from addLanguage through the shared
# registry, so a catalogue added later is covered without editing this test.
source [file join $root tests tcl lang_registry.tcl]
set phaseKeys {ReviewCoachOpeningPhase ReviewCoachMiddlegamePhase ReviewCoachEndgamePhase}
set phaseMissing {}
foreach pair [languageCatalogues $root] {
    lassign $pair code file
    set fh [open [file join $root tcl lang $file] r]
    fconfigure $fh -encoding utf-8
    set text [read $fh]
    close $fh
    set words [dict create]
    foreach line [split $text "\n"] {
        if {[regexp "^translate\\s+$code\\s+(\\S+)\\s+\\{(.*)\\}\\s*\$" $line -> key word]} {
            dict set words $key $word
        }
    }
    foreach key $phaseKeys {
        if {![dict exists $words $key] || [string trim [dict get $words $key]] eq ""} {
            lappend phaseMissing "$file:$key"
        }
    }
}
check "every catalogue defines the three phase labels" \
    [expr {![llength $phaseMissing]}] "missing: [join $phaseMissing {, }]"

puts "\nthe catalogues this session never loaded"

# ::translations holds English and the window's own language and nothing else,
# so after a restart in another language a phase block's label is spelled in a
# catalogue the table no longer carries. Spanish has never been sourced here:
# its labels come out of its file, and the third one is nowhere else in this
# test, so only the file can supply it.
set ::languages {S D}
array set ::langSourceFile {S spanish.tcl D deutsch.tcl}
array set ::langEncoding {S utf-8 D utf-8}
set everyLabel [::reviewcoach::phaseLabels]
check "a catalogue this session never sourced contributes its three labels" \
    [expr {"Fase de apertura" in $everyLabel \
        && "Fase de medio juego" in $everyLabel \
        && "Fase de final" in $everyLabel}] $everyLabel
checkEq "and a block written with one of them is stripped, not stacked" \
    [::reviewcoach::strip "\[Best\] \[%eval +0.20\]\n\n\[Fase de final\] jugadas 20-30 - precisión B 70.0% N 60.0%, ACPL B 30 N 40."] \
    "\[Best\] \[%eval +0.20\]"
# The figures are the catalogue's own, read from the same file as its label: a
# Spanish line does not match the English figure words, and the conversions are
# matched as numbers so a catalogue that opens with them (Korean, Turkish) works
# the same way.
checkEq "and the figures come from that catalogue, not the English words" \
    [::reviewcoach::strip "\[Fase de final\] moves 20-30 - accuracy W 70.0% B 60.0%, ACPL W 30 B 40."] \
    "\[Fase de final\] moves 20-30 - accuracy W 70.0% B 60.0%, ACPL W 30 B 40."
# A reader's sentence that names a translated label is not a block: it carries
# no figures, so it and whatever follows it stay.
checkEq "a reader's line naming a translated label survives" \
    [::reviewcoach::strip "1. e4 e5 \[Fase de final\] creo que las negras están mejor"] \
    "1. e4 e5 \[Fase de final\] creo que las negras están mejor"
checkEq "a key no catalogue defines is empty, not an error" \
    [::reviewreport::catalogueWord S NoSuchReviewKey] ""
# The coach's own header labels are stripped the same way, so its file read
# covers them too: this word is in the German catalogue and nowhere in this test.
check "a catalogue this session never sourced contributes its header labels" \
    [expr {"Zusammenfassung" in [::reviewcoach::headerLabels]}]

# Korean opens its figures line with the numbers, so the label is followed by a
# word the English pattern does not know and the figures themselves are what
# identify the block. The claim was measured once by hand; here it is mechanical.
set ::languages {S D k}
array set ::langSourceFile {S spanish.tcl D deutsch.tcl k korean.tcl}
array set ::langEncoding {S utf-8 D utf-8 k utf-8}
set kWriter "\[Best\] \[%eval +0.20\]\n\n\[중간게임 단계\] 1-8 이동 - 정확도 W 80.0% B 70.0%, ACPL W 30 B 40."
set kLegacy "\[Best\] \[%eval +0.20\]\n\n\[Phase 중간게임 단계\] 1-8 이동 - 정확도 W 80.0% B 70.0%, ACPL W 30 B 40."
checkEq "a Korean block the writer shaped is stripped" \
    [::reviewcoach::strip $kWriter] "\[Best\] \[%eval +0.20\]"
checkEq "and the same block under the old \[Phase ...\] label" \
    [::reviewcoach::strip $kLegacy] "\[Best\] \[%eval +0.20\]"
checkEq "a reader's Korean line carrying only the label survives" \
    [::reviewcoach::strip "1. e4 e5 \[중간게임 단계\] 내 분석"] \
    "1. e4 e5 \[중간게임 단계\] 내 분석"

puts "\nthe batch asks again for what it did not answer"

# The shape check. The summary is the only question whose answer carries labels
# of its own; a phase answer holding them is the summary in the wrong place.
check "a summary answer carries its two lines" \
    [::reviewcoach::answerFits summary "SUMMARY: the game turned on move 9, and White won a rook for it.\nOPENING: French"]
check "and an old LEVEL line is not required and does not refuse it" \
    [::reviewcoach::answerFits summary "SUMMARY: the game turned on move 9, and White won a rook for it.\nLEVEL: both played like club players.\nOPENING: French"]
check "and an OPENING word inside a sentence is not the label" \
    [expr {![::reviewcoach::answerFits summary "SUMMARY: he played the opening: a quiet one, and White won a rook for it."]}]
check "and a label shape parseSummary cannot split is refused" \
    [expr {![::reviewcoach::answerFits summary "SUMMARY: the game turned on move 9, and White won a rook for it.\n**OPENING:** French"]}]
# A SUMMARY: line with nothing on it is the shape and none of the content: the
# word floor is cleared by the OPENING value, and place would write an Opening
# line with no summary beside it.
check "and an empty SUMMARY line is refused" \
    [expr {![::reviewcoach::answerFits summary "SUMMARY:\nOPENING: French: Advance, and the game turned on move 9 when White won a rook"]}]
check "a summary whose text starts on the next line still fits" \
    [::reviewcoach::answerFits summary "SUMMARY:\nthe game turned on move 9, and White won a rook for it.\nOPENING: French"]
# Both of these are long enough to clear the word floor, so what refuses them is
# the label rule itself and not the floor: remove that rule and these two go red.
check "and one without SUMMARY: is not the answer that was asked for" \
    [expr {![::reviewcoach::answerFits summary \
        "LEVEL: White played like a club player in this game.\nOPENING: the French Advance"]}]
check "a phase answer may not be the summary's text" \
    [expr {![::reviewcoach::answerFits phase \
        "LEVEL: White played like a club player in this game.\nOPENING: the French Advance"]}]
check "and a phase answer of its own is fine" \
    [::reviewcoach::answerFits phase "White stood better when it began, and Black levelled the position before the phase ended."]
check "a move note of two sentences fits" \
    [::reviewcoach::answerFits moment "The rook left the c-file, where White had two rooks; Qb7 kept it and held the balance."]
check "a placeholder is not an answer" \
    [expr {![::reviewcoach::answerFits phase "Opening summary paragraph about French Advance opening etc."]}]
check "and a one-clause note is not one either" \
    [expr {![::reviewcoach::answerFits moment "Annotation about the rook move mistake."]}]

# The recovery: a batch reply that answers one phase with the summary's text and
# leaves the other unanswered must ask again for exactly those two, keep what
# arrived, and place all of it. A real review lost the middlegame this way.
source [file join $root tcl tools review_prose.tcl]
namespace eval ::auto_comment {}
set ::retryAsks {}
proc ::auto_comment::queryAsync {prompt {max 300} cb {timeout ""} {progress ""}} {
    lappend ::retryAsks [list $prompt $cb]
    return "tok[llength $::retryAsks]"
}
proc ::auto_comment::cancelAsync {token} {}
proc ::auto_comment::cleanupText {text} { return [string trim $text] }
proc answerRetry {text} {
    set ask [lindex $::retryAsks 0]
    set ::retryAsks [lrange $::retryAsks 1 end]
    {*}[lindex $ask 1] $text
}
proc settleRetry {cond} {
    for {set i 0} {$i < 400} {incr i} {
        if {[uplevel 1 [list expr $cond]]} { return 1 }
        after 5 {set ::retryTick 1}
        vwait ::retryTick
        unset -nocomplain ::retryTick
    }
    return 0
}

rename ::reviewcoach::place ::reviewcoach::place_real_
set ::placedResults {}
set ::placedDone 0
proc ::reviewcoach::place {p moves prompts results} {
    set ::placedResults $results ; set ::placedDone 1 ; return 1
}
rename ::reviewcoach::say ::reviewcoach::say_real_
set ::said {}
proc ::reviewcoach::say {key args} { lappend ::said $key }

proc batchDone {cancelled} {}

# Four questions, built here rather than by the builder: an earlier section of
# this file replaces buildPrompts with a stub, and the retry is about the reply,
# not about how the questions were made.
set bprompts [list \
    [dict create kind summary key 0 label summary \
        prompt "SUMMARY ask\nFACTS:\nthe game" rules "summary rules" ask "SUMMARY ask"] \
    [dict create kind phase key opening label {phase opening} \
        prompt "opening ask\nFACTS:\nthe game" rules "phase rules" ask "opening ask"] \
    [dict create kind phase key middlegame label {phase middlegame} \
        prompt "middlegame ask\nFACTS:\nthe game" rules "phase rules" ask "middlegame ask"] \
    [dict create kind moment key 5 label {move 3, White} \
        prompt "move ask\nFACTS:\nthe game" rules "move rules" ask "move ask"]]
set reply ""
foreach item $bprompts {
    set kind [dict get $item kind]
    set id [::reviewprose::itemId $item]
    if {$kind eq "summary"} {
        append reply "\[$id\]: SUMMARY: the game turned on move 9.\nOPENING: French: Advance.\n"
    } elseif {$kind eq "phase"} {
        # The opening phase gets the summary's lines; the middlegame gets nothing.
        if {[dict get $item key] eq "opening"} {
            # Long enough to clear the phase question's word floor, so what
            # refuses it is the label rule and not the floor: the point is that a
            # summary-shaped answer under a phase label is not a phase answer.
            append reply "\[$id\]: LEVEL: both players looked like club players here.\nOPENING: the French, Advance variation, a quiet one.\n"
        }
    } else {
        append reply "\[$id\]: The rook left the c-file and gave White the open file, which decided the middlegame.\n"
    }
}
::reviewcoach::batchReply {} {} $bprompts batchDone $reply
checkEq "the unanswered questions are asked again, and only those" \
    [llength $::retryAsks] 1
set askedKey ""
foreach item $bprompts {
    if {[dict get $item prompt] eq [lindex $::retryAsks 0 0] && [dict get $item kind] eq "phase"} {
        set askedKey [dict get $item key]
    }
}
check "the first re-ask is the phase that came first" [expr {$askedKey eq "opening"}] $askedKey
answerRetry "The opening was level until Black's h6; White's build-up decided it."
check "the second phase follows the first answer" \
    [settleRetry {[llength $::retryAsks] == 1}] \
    "asks=[llength $::retryAsks] placed=[dict size $::placedResults] done=$::placedDone"
set secondKey ""
foreach item $bprompts {
    if {[dict get $item prompt] eq [lindex $::retryAsks 0 0] && [dict get $item kind] eq "phase"} {
        set secondKey [dict get $item key]
    }
}
checkEq "and it is the other phase" $secondKey middlegame
answerRetry "Black lost the middlegame when the rook went to e8."
check "the run finishes once the last answer lands" [settleRetry {$::placedDone == 1}]
checkEq "every answer is placed, the batch's and the retry's" [dict size $::placedResults] 4
checkEq "and nothing is reported as failed" [llength $::said] 0
# The answer that arrived under the phase label but was the summary's text is
# replaced, not kept: the retry's answer is the one placed.
set openingText ""
foreach item $bprompts {
    if {[dict get $item kind] eq "phase" && [dict get $item key] eq "opening"} {
        catch { set openingText [dict get $::placedResults [list phase opening [dict get $item prompt]]] }
    }
}
check "the misplaced answer was replaced by the re-asked one" \
    [string match "*level until Black's h6*" $openingText] $openingText

# A reply that answers everything asks nothing: one request stays one request.
set ::retryAsks {}
set ::placedResults {}
set ::placedDone 0
::reviewprose::clearCache
set full ""
foreach item $bprompts {
    set id [::reviewprose::itemId $item]
    if {[dict get $item kind] eq "summary"} {
        append full "\[$id\]: SUMMARY: the game turned on move 9, and White won a rook for it.\nOPENING: French\n"
    } else {
        append full "\[$id\]: The rook left the c-file and gave White the open file, which decided the middlegame.\n"
    }
}
::reviewcoach::batchReply {} {} $bprompts batchDone $full
checkEq "a complete reply is not asked again" [llength $::retryAsks] 0
checkEq "and everything it carried is placed" [dict size $::placedResults] 4

# The summary is the last question asked, so the answer a reply is still writing
# when it is cut is the summary's: it carries SUMMARY: and not its OPENING line.
# That answer is asked again on its own, and if the re-ask is cut the same way the
# review keeps the phases and the notes and says the summary is missing, rather
# than writing a stub under a label it does not have.
set ::retryAsks {}
set ::placedResults {}
set ::placedDone 0
# One message the run had already emitted, so the failure is not the first thing
# in the list: the check at the end asks whether the review reported it, and an
# index of 0 would make an extra earlier message turn a correct run red.
set ::said [list ReviewCoachKept]
::reviewprose::clearCache
set cut ""
foreach item $orderPrompts {
    set id [::reviewprose::itemId $item]
    switch -- [dict get $item kind] {
        moment  { append cut "\[$id\]: The rook left the c-file and gave White the open file, which decided it.\n" }
        phase   { append cut "\[$id\]: White stood better when it began, and Black levelled the position before the phase ended.\n" }
        summary { append cut "\[$id\]: SUMMARY: the game turned on move 9, when Black's queen was won for a rook" }
    }
}
::reviewcoach::batchReply {} {} $orderPrompts batchDone $cut
checkEq "a summary cut before its OPENING line is asked again, and only it" \
    [llength $::retryAsks] 1
set sumPrompt ""
foreach item $orderPrompts {
    if {[dict get $item kind] eq "summary"} { set sumPrompt [dict get $item prompt] }
}
check "and the re-ask is the summary's own question" \
    [expr {[lindex $::retryAsks 0 0] eq $sumPrompt}] [lindex $::retryAsks 0 0]
# The re-ask is cut the same way: the answer never arrives whole.
answerRetry "SUMMARY: the game turned on move 9, when Black's queen was won for a rook"
check "the run still finishes when the re-ask lands" [settleRetry {$::placedDone == 1}]
checkEq "the phases and the notes are kept" [dict size $::placedResults] 5
checkEq "and no summary block is written in their place" \
    [dict exists $::placedResults [list summary 0 $sumPrompt]] 0
check "the review says an answer is missing rather than passing silently" \
    [expr {[lsearch -exact $::said ReviewCoachFailed] >= 0}] $::said

rename ::reviewcoach::place {}
rename ::reviewcoach::place_real_ ::reviewcoach::place
rename ::reviewcoach::say {}
rename ::reviewcoach::say_real_ ::reviewcoach::say
::reviewprose::cancel

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
