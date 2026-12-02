#!/usr/bin/env tclsh
# The parity gate for issue #380 phase C.
#
# One game, annotated twice: once by the classic pipeline
# (tcl/tools/analysis.tcl - the real procs, driven with the same engine
# evaluations the analysis window would have handed them) and once by the review
# (::reviewannotate::writeResults, the write phase annotate mode now uses). The
# artefacts compared are the ones the classic pipeline exists for, read back
# through the exporters that consume them:
#
#   * the PGN NAG stream, rendered by the RTF exporter's own ::rtf::nagToSymbol;
#   * the RTF game walk (::rtf::collectGame), including the board diagram the
#     "D" NAG asks for and which move it lands on;
#   * the exercise: the game's T flag, the filter that selects it, and the
#     "****D<difficulty> <before>-><after>" comment.
#
# Anything that differs is asserted as differing, on purpose: the review also
# writes its label and its [%eval], which is the point of the mode and which the
# classic pipeline never wrote. That difference is named in the test so that a
# later reader does not have to diff two artefacts to find it.

set fails 0
set checks 0

proc check {name cond} {
    global fails checks
    incr checks
    if {![uplevel 1 [list expr $cond]]} {
        incr fails
        puts "FAIL $name"
    }
}

proc checkEq {name got want} {
    global fails checks
    incr checks
    if {$got ne $want} {
        incr fails
        puts "FAIL $name -- got '$got' want '$want'"
    }
}

proc checkHas {name haystack needle} {
    global fails checks
    incr checks
    if {[string first $needle $haystack] < 0} {
        incr fails
        puts "FAIL $name -- '$needle' is not in '$haystack'"
    }
}

proc checkHasNot {name haystack needle} {
    global fails checks
    incr checks
    if {[string first $needle $haystack] >= 0} {
        incr fails
        puts "FAIL $name -- '$needle' is in '$haystack'"
    }
}

# The comment at `ply`, or "" when the move carries none: a comment that held
# nothing but the review's tokens is gone once they are taken off, and the stub
# game then reports no comment at all.
proc commentAt {comments ply} {
    if {![dict exists $comments $ply]} { return "" }
    return [dict get $comments $ply]
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tests tcl game_stub.tcl]
source [file join $root tcl tools move_labels.tcl]
source [file join $root tcl tools score_seed.tcl]
source [file join $root tcl tools comment_colors.tcl]
source [file join $root tcl tools game_review.tcl]
source [file join $root tcl tools review_driver.tcl]
source [file join $root tcl tools review_annotate.tcl]

# The classic pipeline under test, loaded whole: the point of the gate is that
# the shipped procs and the new writer agree, not that a copy of them does.
namespace eval ::book {}
set ::book::lastBook1 ""
if {[catch {source [file join $root tcl tools analysis.tcl]} err]} {
    puts "FAIL cannot load the classic annotator: $err"
    puts "checks $checks fails [expr {$fails + 1}]"
    exit 1
}
# The exporter whose walk and NAG rendering are the artefacts.
source [file join $root tcl file rtf.tcl]

# The Informant thresholds the classic annotator reads from the options file.
array set informant {!? 0.3 ?! 0.3 ? 0.8 ?? 1.5 += 0.5 +/- 1.5 +- 2.5 +-- 4.0}

########################################################################
### The fixture
###
### A six-move Ruy Lopez in which Black's 4...Nc6 throws away two pawns and is
### the only move worth marking. `CPS` is the evaluation of every position from
### the start, in centipawns from White's point of view - the analysis window's
### own figures, which both pipelines are handed.

set ::MOVES {{e4 e2e4} {e5 e7e5} {Nf3 g1f3} {Nc6 b8c6} {Bb5 f1b5} {a6 a7a6}}
set ::CPS {20 30 25 30 220 215 210}

# The engine's preferred line from each position, in UCI. Position 3 is the one
# where the game's move (b8c6) is not the engine's choice: that is the blunder.
set ::BEST [dict create \
    0 {e2e4 e7e5} \
    1 {e7e5 g1f3} \
    2 {g1f3 b8c6} \
    3 {d7d5 e4d5} \
    4 {d2d4 e7e5} \
    5 {f1b5 a7a6} \
    6 {a7a6}]

# The annotate dialog's settings, in the state both halves of the gate read.
proc settings {} {
    set ::annotateBlunders blundersonly
    set ::annotateWhiteMoves 0
    set ::annotateBlackMoves 0
    set ::blunderThreshold 1.0
    set ::isShortAnnotation 1
    set ::addScoreToShortAnnotations 1
    set ::scoreAllMoves 0
    set ::addAnnotatorTag 0
    set ::markTacticalExercises 1
    ::review::setValue tactical_exercises 1
    set ::annotationVariationLength 4
    set ::wentOutOfBook 0
    set ::useAnalysisBook 0
    set ::isBatchOpening 0
    set ::analysis(uci1) 1
    set ::analysis(depth1) 18
    set ::analysis(prevdepth1) 18
    set ::analysis(moves1) ""
    set ::analysis(prevmoves1) ""
    set ::analysis(scoremate1) 0
    set ::analysis(prevscoremate1) 0
    return
}

# What scid's own analyser answers while the exercise's difficulty is measured:
# three shallow probes that disagree (so the move is not obvious), then the
# timing ladder, which still finds the move at the five longest budgets and not
# at the shorter ones - a difficulty of 6.
proc queueAnalyze {} {
    ::gamestub::queueReplies [list \
        [list 0 "g1f3"] [list 0 "d2d4"] [list 0 "d2d4"] \
        [list 0 "a2a3"] [list 0 "a2a3"] [list 0 "a2a3"] [list 0 "a2a3"] [list 0 "a2a3"] \
        [list 0 "d2d4"] [list 0 "d2d4"] [list 0 "d2d4"]]
    return
}

# The engine's lines at the position after each move, in the shape the classic
# analysis window keeps them ({lineNumber score moves}), which is what
# markExercise reads. A section that needs different figures - the conformance
# matrix below searches a much larger blunder - sets ::CLASSIC_LINES.
proc classicLines {ply} {
    if {[info exists ::CLASSIC_LINES] && [dict exists $::CLASSIC_LINES $ply]} {
        return [dict get $::CLASSIC_LINES $ply]
    }
    if {$ply == 4} {
        return {{1 2.20 {d2d4 e7e5}} {2 0.50 {g1f3 d7d5}}}
    }
    return {{1 0.20 {e2e4}} {2 0.10 {d2d4}}}
}

# Run the classic pipeline over the fixture exactly as annotate mode does: the
# board walks forward one move at a time and addAnnotation is called once the
# engine has answered for the position it reached. Answers the marks the run
# could not place - addAnnotation's warning list, empty when every symbol fit.
# `doSettings` is 0 for a caller that has already put the settings in place (the
# conformance matrix runs it with the exercise switched off).
proc classicAnnotate {{doSettings 1}} {
    if {$doSettings} { settings }
    set n [llength $::MOVES]
    set ::analysis(score1) [expr {[lindex $::CPS 0] / 100.0}]
    set ::analysis(prevscore1) [expr {[lindex $::CPS 0] / 100.0}]
    set ::initialAnalysis 1
    sc_move ply 0
    addAnnotation 1
    set reasons {}
    for {set ply 1} {$ply <= $n} {incr ply} {
        sc_move ply $ply
        set ::analysis(score1) [expr {[lindex $::CPS $ply] / 100.0}]
        set ::analysis(multiPV1) [classicLines $ply]
        foreach why [addAnnotation 1] { lappend reasons $why }
    }
    return $reasons
}

# The symbols each move carries, in any order: AddNag keeps a move mark at
# nags[0] and appends the rest, so which slot a symbol sits in is not part of
# what a writer promises - the set is.
proc sortedNags {} {
    set out [dict create]
    foreach {ply nags} [::gamestub::nagsByPly] {
        dict set out $ply [lsort $nags]
    }
    return $out
}

# Run the review's write phase over the same game, from the same evaluations:
# the results dict is what ::reviewdriver collects from the engine, with each
# position's lines from the point of view of the side to move.
proc reviewAnnotate {{blunders blundersonly}} {
    settings
    set ::annotateBlunders $blunders
    set map [::review::mainLineMap [sc_game UCI_mainLine]]
    set results {}
    set i 0
    foreach cps $::CPS {
        set sign [expr {$i % 2 == 0 ? 1 : -1}]
        set lines [dict create 1 [list 18 [expr {$sign * $cps}] cp [dict get $::BEST $i]]]
        if {$i == 4} {
            # MultiPV 2 at the position after the blunder: the exercise gate
            # needs the second-best line, and the shallow probes need a best
            # move that is not the one the game played.
            dict set lines 2 [list 18 50 cp {g1f3 d7d5}]
        }
        dict set results $i $lines
        incr i
    }
    set p [dict create map $map plies [dict get $map plies] bookEnd 0 mpv 3]
    return [::reviewannotate::writeResults $p $results]
}

# The export artefacts, read through the exporters' own code.
proc artefact {} {
    set elements [::rtf::collectGame]
    # Element 0 is the position before the first move, and is only there when
    # that position carries something; every element after it is one move.
    if {[llength $elements] && [lindex [lindex $elements 0] 0] eq ""} {
        set elements [lrange $elements 1 end]
    }
    set nags {}
    set diagrams {}
    set ply 0
    foreach element $elements {
        incr ply
        lappend nags [lindex $element 1]
        if {[lindex $element 4] ne ""} { lappend diagrams $ply }
    }
    return [dict create nags $nags diagrams $diagrams flags $::gamestub::flags]
}

########################################################################
### The gate

::gamestub::reset $::MOVES
queueAnalyze
classicAnnotate
set classic [artefact]
set classicSorted [sortedNags]
set classicComments [::gamestub::commentsByPly]

::gamestub::reset $::MOVES
queueAnalyze
set counts [reviewAnnotate]
set review [artefact]
set reviewSorted [sortedNags]
set reviewComments [::gamestub::commentsByPly]

checkEq "only the blunder carries the review's write" [dict get $counts written] 1
checkEq "and the moves the mode leaves alone are counted" [dict get $counts skipped] 5
checkEq "none was refused" [dict get $counts errors] ""

# 1. The diagram. The RTF exporter draws a board wherever the "D" NAG sits, and
#    the classic puts it on the move BEFORE the blunder so the diagram shows the
#    position the blunder was played in. Same move, same diagram.
checkEq "the classic export has the blunder's diagram" [dict get $classic diagrams] "3"
checkEq "the review export has it on the same move" [dict get $review diagrams] "3"

# 2. The PGN NAGs, rendered by the exporter: "??" for the blunder and the
#    position assessment beside it, nothing on the quiet moves.
checkEq "the classic wrote the blunder's NAGs" [lindex [dict get $classic nags] 3] "?? +/-"
checkEq "the review writes the same NAGs" [dict get $review nags] [dict get $classic nags]
# Per move and order-insensitive: with room for every symbol the two writers
# must leave the same set on the same moves, whichever slot AddNag stored it in.
checkEq "the same symbols on the same moves, in any order" \
    $reviewSorted $classicSorted
check "and the blunder carries both of them" \
    [expr {[dict get $classicSorted 4] eq {+/- ??}}]

# 3. The exercise: the flag, the filter that selects it, and the comment.
checkEq "the classic flagged the game T" [dict get $classic flags] "T"
checkEq "the review flags it too" [dict get $review flags] "T"
checkEq "and the T filter selects it" [::reviewannotate::exerciseGames 1 1] "1"
checkHas "the classic marked it an exercise" [dict get $classicComments 4] "****D6 0.3->2.2"
checkHas "the review marked it the same" [dict get $reviewComments 4] "****D6 0.3->2.2"
checkHas "the difficulty came from the timing ladder" \
    [dict get $reviewComments 4] "****D6 0.3->2.2"

# 4. The difference the mode is for, stated rather than left to be discovered:
#    the review writes its verdict word and the [%eval] token, and the classic
#    never did. Nothing in (1)-(3) above depends on it.
checkHas "the review writes its label" [dict get $reviewComments 4] "\[MoveLabelMistake\]"
checkHas "the review writes the percent-eval token" [dict get $reviewComments 4] "\[%eval +2.20\]"
checkHasNot "the classic wrote neither" [dict get $classicComments 4] "\[MoveLabel"

########################################################################
### The mode is a filter, and it filters the whole write
###
### The gate above runs in blunders-only mode, on the six-move fixture. Two
### things have to hold: the moves the classic does not mark carry nothing of the
### review's either - a label or a [%eval] left on a quiet move would make a
### sparse annotation look like an all-moves one - and all-moves mode still labels
### every judged move. Both are asserted here so a later change to the filter
### fails this gate, not only the writer's own tests.

foreach ply {1 2 3 5 6} {
    checkHasNot "blunders-only leaves move $ply unlabelled" \
        [commentAt $reviewComments $ply] "\[MoveLabel"
    checkHasNot "and without an evaluation token" \
        [commentAt $reviewComments $ply] "\[%eval"
}
checkHas "the blunder is still labelled" [commentAt $reviewComments 4] "\[MoveLabelMistake\]"

::gamestub::reset $::MOVES
queueAnalyze
set counts [reviewAnnotate allmoves]
set everyMove [::gamestub::commentsByPly]
checkEq "all-moves writes every judged move" [dict get $counts written] 6
checkEq "and skips none" [dict get $counts skipped] 0
for {set ply 1} {$ply <= 6} {incr ply} {
    checkHas "all-moves labels move $ply" [commentAt $everyMove $ply] "\[MoveLabel"
    checkHas "with an evaluation token" [commentAt $everyMove $ply] "\[%eval"
}

########################################################################
### The other branch: a move better than the engine's line
###
### The one mark the classic writes outside the moves it annotates. A gain of
### two pawns is not a blunder, so nothing gets the assessment or the diagram -
### only "!?" - and the two pipelines have to agree about that too.

set ::MOVES {{e4 e2e4} {e5 e7e5} {Nf3 g1f3} {Nc6 b8c6}}
set ::CPS {20 30 20 220 215}
# The engine's choice at each position, and the same figure the classic side
# gets from classicLines. The played move at ply 3 is not it: a move can be
# better than the engine's line without being the engine's move, and that is the
# branch this fixture tests.
set ::BEST [dict create \
    0 {e2e4 e7e5} \
    1 {e7e5 g1f3} \
    2 {e2e4 e7e5} \
    3 {d7d5 e4d5} \
    4 {a7a6}]

::gamestub::reset $::MOVES
queueAnalyze
classicAnnotate
set classic [artefact]

::gamestub::reset $::MOVES
queueAnalyze
set counts [reviewAnnotate]
set review [artefact]

checkEq "the gain is marked !? by the classic" [lindex [dict get $classic nags] 2] "!?"
checkEq "the review marks it the same way" [dict get $review nags] [dict get $classic nags]
checkEq "and no diagram is drawn for a gain" [dict get $review diagrams] ""
checkEq "neither pipeline calls it an exercise" [dict get $review flags] ""

########################################################################
### Two slots free on the move before a blunder: the diagram still fits
###
### The re-sequenced writer must not change what a game with room looks like:
### the diagram on the move before, and both marks on the blunder itself, the
### same set the review writes for the same inputs.

set ::MOVES {{e4 e2e4} {e5 e7e5} {Nf3 g1f3} {Nc6 b8c6} {Bb5 f1b5} {a6 a7a6}}
set ::CPS {20 30 25 30 220 215 210}
set ::BEST [dict create \
    0 {e2e4 e7e5} \
    1 {e7e5 g1f3} \
    2 {g1f3 b8c6} \
    3 {d7d5 e4d5} \
    4 {d2d4 e7e5} \
    5 {f1b5 a7a6} \
    6 {a7a6}]

::gamestub::reset $::MOVES
# Five marks on the move before the blunder: two slots left, so the diagram and
# the assessment both fit.
sc_move ply 3
::gamestub::setField nags {! !? ? !! ??}
sc_move ply 0
queueAnalyze
set roomy [classicAnnotate]
set roomySorted [sortedNags]

::gamestub::reset $::MOVES
sc_move ply 3
::gamestub::setField nags {! !? ? !! ??}
sc_move ply 0
queueAnalyze
reviewAnnotate
set roomyReview [sortedNags]

checkEq "with room to spare the classic writes the review's symbols" \
    $roomyReview $roomySorted
checkEq "the diagram joins the move before" [dict get $roomySorted 3] \
    {! !! !? ? ?? D}
checkEq "and the blunder carries its mark and its assessment" \
    [dict get $roomySorted 4] {+/- ??}
checkEq "nothing was refused" $roomy ""

########################################################################
### One free slot on the move before a blunder: the diagram takes it
###
### MAX_NAGS is 8 with a NUL sentinel and Game::AddNag appends only while
### nagCount + 1 < MAX_NAGS (src/game.cpp), so a move carrying six marks has
### exactly one slot left. Decided up front and written in order of importance,
### the diagram takes that slot and the assessment steps aside: the diagram is the
### mark the game cannot say in words, while the assessment is the score the
### `[%eval]` beside the verdict already shows. The omission is a warning - the
### comment, its score and the variation are in the game either way.
###
### Before, the writer appended D at the end without knowing how full the move
### before was: on six marks both got placed and the score was said twice, and on
### seven the diagram was refused in silence.

# The board's own AddNag, which game_stub does not model: a second move mark
# replaces the first in place, and the eighth symbol is refused.
rename sc_pos sc_posUnbounded
proc sc_pos {sub args} {
    if {$sub ne "addNag"} { return [sc_posUnbounded $sub {*}$args] }
    set nag [lindex $args 0]
    set six {! ? !! ?? !? ?!}
    set nags [::gamestub::field nags]
    if {[lsearch -exact $six $nag] >= 0} {
        set i 0
        foreach n $nags {
            if {[lsearch -exact $six $n] >= 0} {
                ::gamestub::setField nags [lreplace $nags $i $i $nag]
                return $nag
            }
            incr i
        }
    }
    if {[llength $nags] + 1 >= 8} { return 0 }
    return [sc_posUnbounded $sub {*}$args]
}

::gamestub::reset $::MOVES
sc_move ply 3
::gamestub::setField nags {! !? ? !! ?? N}
sc_move ply 0
queueAnalyze
set tight [classicAnnotate]

sc_move ply 3
set beforeNags [::gamestub::field nags]
sc_move ply 4
set blunderNags [::gamestub::field nags]
set blunderComment [::gamestub::field comment]

checkEq "the move before keeps its six marks and takes the diagram" \
    [llength $beforeNags] 7
check "the diagram is on the move before the blunder" \
    [expr {[lsearch -exact $beforeNags D] >= 0}]
checkEq "the blunder keeps its mark" $blunderNags {??}
check "the assessment is the mark that was left out" \
    [expr {[lsearch -exact $blunderNags "+/-"] < 0}]
checkEq "said as a warning, in the writers' own words" \
    $tight [list "ply 4: the diagram took the last mark, +/- left out"]
checkEq "the comment is in the game" $blunderComment \
    "****D6 0.3->2.2  18:+2.20"
checkEq "and the game is still marked an exercise" $::gamestub::flags "T"

########################################################################
### A move-before that is already full: the loss is said, not silent
###
### Seven marks fill a move. The diagram cannot be appended and nothing steps
### aside for it - the assessment is on the move being annotated and its slots are
### untouched - so the review is written without a board and the refusal comes back
### as a warning instead of disappearing.

::gamestub::reset $::MOVES
sc_move ply 3
::gamestub::setField nags {! !? ? !! ?? N RR}
sc_move ply 0
queueAnalyze
set full [classicAnnotate]

sc_move ply 3
set fullBefore [::gamestub::field nags]
sc_move ply 4
set fullBlunder [::gamestub::field nags]

checkEq "the full move before is untouched" [llength $fullBefore] 7
check "no diagram was squeezed in" \
    [expr {[lsearch -exact $fullBefore D] < 0}]
checkEq "the blunder still gets both its marks" $fullBlunder {?? +/-}
checkEq "and the refusal is a warning" $full \
    [list "ply 4: no room for the diagram mark"]

########################################################################
### A move mark the user put there is theirs
###
### AddNag replaces the first move mark instead of adding beside it, so every
### writer here asks ::review::hasMoveNag first - including the exercise, whose
### own copy of the symbol would otherwise overwrite the user's.

::gamestub::reset $::MOVES
sc_move ply 4
::gamestub::setField nags {!}
sc_move ply 0
queueAnalyze
set kept [classicAnnotate]

sc_move ply 4
set keptNags [::gamestub::field nags]

check "the user's ! is not replaced by the annotator's ??" \
    [expr {[lsearch -exact $keptNags "!"] >= 0 && [lsearch -exact $keptNags "??"] < 0}]
check "the assessment is written beside it" \
    [expr {[lsearch -exact $keptNags "+/-"] >= 0}]
checkEq "and the game is still marked an exercise" $::gamestub::flags "T"
checkEq "nothing was refused" $kept ""

rename sc_pos {}
rename sc_posUnbounded sc_pos

########################################################################
### The conformance matrix: four writers, four questions
###
### Every writer that puts a verdict's marks into a game asks the same
### questions of ::review::applyMarks now, and the answers have to be the
### same: where the diagram goes when the move before is nearly full, that
### nothing is lost when there is room, that a mark the user put there is
### theirs, and that the exercise spends no slot on the mark it repeats. The
### parity sections above pin the two annotate writers against each other; this
### one pins all four writers - ::reviewdriver::writeResults (the main-line
### review pass), ::review::writeNode (the line/node writer),
### ::reviewannotate::writeResults (the annotate pass) and the classic
### annotator - against the same four answers on the same game.
###
### The fixture is the parity game with one change: the blunder costs four
### pawns rather than two, so the review's label ladder and the classic's
### Informant drop ladder agree that the move is a blunder ("??") and the four
### writers can be compared on the same symbols. On the two-pawn game they do
### not agree - the review's word is [Mistake] and marks "?", the classic's drop
### ladder marks "??" - which is the difference ::review::applyMarks' -marks
### override exists for, and which the parity sections above assert on purpose.
###
### Each writer is driven the way its caller drives it: the driver with a pass
### dict whose plan is the blunder's ply, the node writer with the line map of
### the whole main line, the annotate writer with the pass dict it is given, and
### the classic annotator move by move through the real addAnnotation.

set ::CON_MOVES {{e4 e2e4} {e5 e7e5} {Nf3 g1f3} {Nc6 b8c6} {Bb5 f1b5} {a6 a7a6}}
set ::CON_CPS {20 30 25 30 600 590 580}
set ::CON_BEST [dict create \
    0 {e2e4 e7e5} \
    1 {e7e5 g1f3} \
    2 {g1f3 b8c6} \
    3 {d7d5 e4d5} \
    4 {d2d4 e7e5} \
    5 {f1b5 a7a6} \
    6 {a7a6}]
set conWriters {driver node annotate classic}

# Lay the conformance game out from scratch: the moves, the marks the move
# before the blunder already carries, the user's own mark if any, and the
# engine's answers. `exercises` is both the Review Settings switch and the
# classic annotator's own copy of it.
proc conSetup {preMarks exercises {userMark ""}} {
    ::gamestub::reset $::CON_MOVES
    ::review::reset
    settings
    ::review::setValue diagram 1
    ::review::setValue tactical_exercises $exercises
    set ::markTacticalExercises $exercises
    set ::MOVES $::CON_MOVES
    set ::CPS $::CON_CPS
    set ::BEST $::CON_BEST
    set ::CLASSIC_LINES [dict create 4 {{1 6.00 {d2d4 e7e5}} {2 0.50 {g1f3 d7d5}}}]
    if {[llength $preMarks]} {
        sc_move ply 3
        ::gamestub::setField nags $preMarks
    }
    if {$userMark ne ""} {
        sc_move ply 4
        ::gamestub::setField nags [list $userMark]
    }
    sc_move ply 0
    set ::conNagAttempts {}
    queueAnalyze
    return
}

# The pass's results for the conformance game, in ::reviewdriver's shape: every
# position searched, and a second line at the blunder's successor so the
# exercise gate has a puzzle to recognise and the shallow probes a move that is
# not the engine's.
proc conResults {} {
    set results {}
    set i 0
    foreach cps $::CON_CPS {
        set sign [expr {$i % 2 == 0 ? 1 : -1}]
        set lines [dict create 1 [list 18 [expr {$sign * $cps}] cp [dict get $::CON_BEST $i]]]
        if {$i == 4} {
            dict set lines 2 [list 18 50 cp {g1f3 d7d5}]
        }
        dict set results $i $lines
        incr i
    }
    return $results
}

# The four writers, each entered the way its own caller enters it. The node
# writer is handed the verdict's own eval_cp, exactly as
# ::reviewdriver::writeLine hands it one.
proc conDriver {} {
    set map [::review::mainLineMap [sc_game UCI_mainLine]]
    set p [dict create map $map plies [dict get $map plies] bookEnd 0 \
        mpv 3 plan {4} engine {Stockfish} report 0]
    return [::reviewdriver::writeResults $p [conResults]]
}
proc conNode {} {
    set map [::review::currentLineMap]
    return [::review::writeNode $map 4 blunder 600 {}]
}
proc conAnnotate {} {
    set map [::review::mainLineMap [sc_game UCI_mainLine]]
    set p [dict create map $map plies [dict get $map plies] bookEnd 0 mpv 3]
    return [::reviewannotate::writeResults $p [conResults]]
}
proc conClassic {} {
    return [classicAnnotate 0]
}
proc conRun {writer} {
    switch -- $writer {
        driver   { return [conDriver] }
        node     { return [conNode] }
        annotate { return [conAnnotate] }
        classic  { return [conClassic] }
    }
    return ""
}

# What each writer reports. The two review passes answer the {written failed
# errors warnings} dict; the node writer and the classic annotator answer a list
# of reasons, every one of which is a mark that did not fit - neither has a
# failure vocabulary on this path.
proc conWarnings {writer ret} {
    if {$writer eq "driver" || $writer eq "annotate"} { return [dict get $ret warnings] }
    return $ret
}
proc conErrors {writer ret} {
    if {$writer eq "driver" || $writer eq "annotate"} { return [dict get $ret errors] }
    return {}
}

# The whole game's marks as one comparison string: ply 1 upwards, each move's
# symbols sorted, so which slot AddNag stored a symbol in is not compared.
proc conCanon {} {
    set parts {}
    for {set ply 1} {$ply <= 6} {incr ply} {
        lappend parts "$ply=[conAt $ply]"
    }
    return [join $parts " "]
}

# One move's marks, in any order, read back through sc_pos getNags - the same
# read the exporters and the writers use, so the comparison is on what the game
# carries rather than on the stub's own field.
proc conAt {ply} {
    sc_move ply $ply
    return [lsort [::review::nags]]
}

# How many times a writer asked the game for `nag` on `ply`, from the stub's own
# log of AddNag calls.
proc conAttempts {ply nag} {
    set n 0
    foreach a $::conNagAttempts {
        lassign $a at what
        if {$at == $ply && $what eq $nag} { incr n }
    }
    return $n
}

# The board's own AddNag, which game_stub does not model: a second move mark
# replaces the first in place, and the eighth symbol is refused. Every call is
# logged, which is how the exercise's no-op is told from a second write.
rename sc_pos sc_posUnbounded
proc sc_pos {sub args} {
    if {$sub ne "addNag"} { return [sc_posUnbounded $sub {*}$args] }
    set nag [lindex $args 0]
    lappend ::conNagAttempts [list $::gamestub::cursor $nag]
    set six {! ? !! ?? !? ?!}
    set nags [::gamestub::field nags]
    if {[lsearch -exact $six $nag] >= 0} {
        set i 0
        foreach n $nags {
            if {[lsearch -exact $six $n] >= 0} {
                ::gamestub::setField nags [lreplace $nags $i $i $nag]
                return $nag
            }
            incr i
        }
    }
    if {[llength $nags] + 1 >= 8} { return 0 }
    return [sc_posUnbounded $sub {*}$args]
}

# game_stub's sc_move answers the cursor after every move; the real command
# answers the moves actually made, 0 at the end of the line - which is how
# ::review::currentLineMap knows the line has run out.
rename sc_move sc_movePlain
proc sc_move {sub args} {
    if {$sub eq "forward"} {
        set before $::gamestub::cursor
        sc_movePlain forward {*}$args
        return [expr {$::gamestub::cursor - $before}]
    }
    return [sc_movePlain $sub {*}$args]
}

# sc_game's UCI_currentPos and previousMoveUCI, which game_stub leaves out: the
# line map and ::review::writeNode read both.
rename sc_game sc_gamePlain
proc sc_game {sub args} {
    if {$sub eq "UCI_currentPos"} {
        set pos "position startpos moves"
        set i 0
        foreach node $::gamestub::moves {
            if {$i >= $::gamestub::cursor} break
            append pos " " [dict get $node uci]
            incr i
        }
        return $pos
    }
    if {$sub eq "info" && [lindex $args 0] eq "previousMoveUCI"} {
        set n [::gamestub::node $::gamestub::cursor]
        if {$n eq ""} { return "" }
        return [dict get $n uci]
    }
    return [sc_gamePlain $sub {*}$args]
}

# 1. One free slot on the move before: the diagram takes it and the assessment
#    steps aside, the omission is a warning, and the move is written either way.
foreach w $conWriters {
    conSetup {! !? ? !! ?? N} 1
    set ret [conRun $w]
    checkEq "$w/one-slot: the move before keeps six marks and takes the diagram" \
        [llength [conAt 3]] 7
    check "$w/one-slot: the diagram is on the move before the blunder" \
        [expr {[lsearch -exact [conAt 3] D] >= 0}]
    checkEq "$w/one-slot: the blunder keeps its mark and no assessment" \
        [conAt 4] {??}
    checkHas "$w/one-slot: the omission is a warning" \
        [join [conWarnings $w $ret] " | "] "took the last mark"
    checkEq "$w/one-slot: and not an error" [conErrors $w $ret] ""
    if {$w eq "driver" || $w eq "annotate"} {
        checkEq "$w/one-slot: the move still counts written" [dict get $ret written] 1
        checkEq "$w/one-slot: and not failed" [dict get $ret failed] 0
    }
}

# 2. Room for everything: the four writers leave the same symbols on the same
#    moves, and the three that own the exercise add its flag and comment
#    without adding a NAG.
set ::conRoom {}
foreach w $conWriters {
    conSetup {! !? ? !! ??} 1
    set ret [conRun $w]
    dict set ::conRoom $w [conCanon]
    checkEq "$w/room: the diagram joins the move before" [conAt 3] {! !! !? ? ?? D}
    checkEq "$w/room: the blunder carries its mark and its assessment" \
        [conAt 4] {+-- ??}
    checkEq "$w/room: nothing is reported as an error" [conErrors $w $ret] ""
    checkEq "$w/room: and no mark was refused" [conWarnings $w $ret] ""
}
foreach w {node annotate classic} {
    checkEq "$w/room: the review driver's marks on the same moves" \
        [dict get $::conRoom $w] [dict get $::conRoom driver]
}
foreach w {driver annotate classic} {
    conSetup {! !? ? !! ??} 1
    conRun $w
    check "$w/room: the game is marked an exercise" \
        [expr {[lsearch -exact $::gamestub::flags T] >= 0}]
    sc_move ply 4
    checkHas "$w/room: with the difficulty comment" \
        [sc_pos getComment] "****D6 0.3->6.0"
    sc_move ply 0
}

# 3. A mark the user put there is theirs: AddNag replaces the first move mark in
#    place, so no writer may write its own over it - the assessment goes beside
#    it and the diagram still goes on the move before.
foreach w $conWriters {
    conSetup {! !? ? !! ??} 1 "!"
    set ret [conRun $w]
    checkEq "$w/user-mark: the user's ! is kept" [conAt 4] {! +--}
    check "and the annotator's ?? is not written" \
        [expr {[lsearch -exact [conAt 4] "??"] < 0}]
    check "$w/user-mark: the diagram still goes on the move before" \
        [expr {[lsearch -exact [conAt 3] D] >= 0}]
    checkEq "$w/user-mark: nothing is reported as an error" [conErrors $w $ret] ""
}

# 4. The exercise writes no second copy of the mark it repeats: the mark is
#    already on the move, so its own writer must find it there and add only the
#    flag and the comment. Asserted from both sides - the nag set is the same
#    with the exercise on and off, and the move mark is asked for exactly once -
#    because a second write on a real board would replace whatever mark the
#    move carried (which is what case 3 catches).
foreach w $conWriters {
    conSetup {! !? ? !! ??} 1
    conRun $w
    set on [conCanon]
    set attemptsOn [conAttempts 4 "??"]
    set flagOn [expr {[lsearch -exact $::gamestub::flags T] >= 0}]
    conSetup {! !? ? !! ??} 0
    conRun $w
    set off [conCanon]
    set attemptsOff [conAttempts 4 "??"]
    set flagOff [expr {[lsearch -exact $::gamestub::flags T] >= 0}]
    checkEq "$w/exercise: the nag set is the same with the exercise on and off" $on $off
    checkEq "$w/exercise: the move mark is written once, so the exercise writes none" \
        $attemptsOn 1
    checkEq "$w/exercise: and the run without it writes it once too" $attemptsOff 1
    checkEq "$w/exercise: one ?? and one +--, so no slot was spent on it" \
        [conAt 4] {+-- ??}
    if {$w eq "node"} {
        checkEq "$w/exercise: the line writer runs no exercise at all" \
            [list $flagOn $flagOff] {0 0}
    } else {
        checkEq "$w/exercise: the exercise is what the on run did" \
            [list $flagOn $flagOff] {1 0}
    }
}

rename sc_pos {}
rename sc_posUnbounded sc_pos
rename sc_move {}
rename sc_movePlain sc_move
rename sc_game {}
rename sc_gamePlain sc_game

puts "checks $checks fails $fails"
exit [expr {$fails ? 1 : 0}]
