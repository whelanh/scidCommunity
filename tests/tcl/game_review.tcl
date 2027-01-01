# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# game_review.tcl -- the review pass: its settings, its two decisions, and the
# line map the pass walks.
#
#   tclsh tests/tcl/game_review.tcl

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
source [file join $root tcl tools accuracy.tcl]
source [file join $root tcl tools move_labels.tcl]
source [file join $root tcl tools score_seed.tcl]
source [file join $root tcl tools comment_colors.tcl]
# The preset's Limits are part of what a pass runs on, so the layer that holds
# them is part of the harness.
source [file join $root tcl tools engine_limits.tcl]
source [file join $root tcl tools game_review.tcl]

puts "settings"

::review::reset
# Lines, depth and the time cap are the engine preset's, not the review's: one
# copy of each number, so the pass cannot search at a depth the dialog never
# showed. ::review::get answers for a review setting only.
foreach gone {mpv depth movetime} {
    check "::$gone is not a review setting any more" \
        [expr {[catch {::review::get $gone}] == 1}]
    checkEq "and cannot be set as one" [::review::setValue $gone 3] \
        "unknown setting: $gone"
}
checkEq "a diagram is written at mistakes and blunders by default" \
    [::review::get diagram] 1
# The coach is an extra layer over a review that works without it, so a fresh
# install must not spend a user's requests without being asked.
checkEq "coach prose is off by default" [::review::get coach] 0
checkEq "a variation shows the better move by default" [::review::get var_lines] 1
checkEq "no threshold by default" [::review::get var_cp] 0

checkEq "a variation count can be raised" [::review::setValue var_lines 5] ""
checkEq "and is remembered" [::review::get var_lines] 5
checkEq "beyond the widest the dialog offers is refused" \
    [::review::setValue var_lines 6] {var_lines must be 0..5}
checkEq "and keeps the old value" [::review::get var_lines] 5
checkEq "a negative variation count is refused" \
    [::review::setValue var_lines -1] {var_lines cannot be negative}
checkEq "a non-number is refused" [::review::setValue var_lines many] \
    {var_lines must be a whole number}
checkEq "an unknown key is refused" [::review::setValue colour red] {unknown setting: colour}
checkEq "no problems reported" [::review::problems] {}
::review::reset
checkEq "the variation count goes back with the working copy" \
    [::review::get var_lines] 1

# A file written by an older version still carries the three numbers; they are
# ignored rather than read as settings the review still has.
set ::reviewopt(mpv) 4
set ::reviewopt(depth) 25
set ::reviewopt(movetime) 900
set ::review::S [dict create]
check "a stale mpv in the options file is not read" \
    [expr {[catch {::review::get mpv}] == 1}]
unset ::reviewopt(mpv)
unset ::reviewopt(depth)
unset ::reviewopt(movetime)
::review::reset

puts "the limits a pass searches under"

# The preset's Limits, and nothing else. A review used to keep its own copy of
# both numbers and take the deeper of the two, which turned a depth-12 review
# into the preset's depth-30 one - 0.1 s a position against 80 s on Stockfish
# with three lines. ::review::passLimits is now the one place those two numbers
# are resolved, so every caller (Game Review, Move Comment, the batch, annotate)
# reads the same answer.
::review::reset
set noPreset [dict create depth {} movetime {}]
set fullPreset [dict create depth 30 movetime 900]
set depthOnly [dict create depth 12]

checkEq "a preset with a depth and a cap: both" \
    [::review::passLimits $fullPreset] {depth 30 movetime 900}
checkEq "a preset with a depth only: the depth, no cap" \
    [::review::passLimits $depthOnly] {depth 12 movetime {}}
checkEq "a preset with nothing: the unconfigured depth" \
    [::review::passLimits $noPreset] {depth 18 movetime {}}
checkEq "no preset at all is the same answer" [::review::passLimits {}] \
    {depth 18 movetime {}}
checkEq "a depth of zero states nothing" \
    [::review::passLimits [dict create depth 0]] {depth 18 movetime {}}
checkEq "a negative cap is no cap" \
    [::review::passLimits [dict create movetime -5]] {depth 18 movetime {}}

# ::review::effective is the whole picture for a pass, all of it the preset's.
set plain [list Plain /x {} {} 0 0 {} 1 {{MultiPV 3}} {}]
set deep [list Deep /x {} {} 0 0 {} 1 {{MultiPV 4} {Threads 8} {Hash 256}} \
    [dict create depth 30 movetime 900]]
set single [list Single /x {} {} 0 0 {} 1 {{MultiPV 1}} {}]
set wide [list Wide /x {} {} 0 0 {} 1 {{MultiPV 200}} {}]
set ::engines(list) [list $plain $deep $single $wide]
checkEq "a preset with no Limits: the unconfigured depth, no cap" \
    [dict get [::review::effective $plain] depth] 18
checkEq "and its own MultiPV" [dict get [::review::effective $plain] mpv] 3
checkEq "a deeper preset is the pass's depth" \
    [dict get [::review::effective $deep] depth] 30
checkEq "with its cap" [dict get [::review::effective $deep] movetime] 900
checkEq "its MultiPV, but no wider than the review can use" \
    [dict get [::review::effective $wide] mpv] 5
checkEq "and never below two: a verdict needs a second line" \
    [dict get [::review::effective $single] mpv] 2

# Threads, read against the limit the pass searches under. Threads cannot make a
# fixed-depth search deeper, and the pass's own measurements put a price on them
# at a fixed depth: 8.4 times the nodes for the same depth, 2.1 times the wall
# clock, and one judged move in four labelled differently on a rerun
# (docs/review-threads.md). A time cap buys none of them back: a pass whose cap
# binds is not reproducible either way, and at the shipped settings the cap never
# binds at all.
set depthPreset [list Dpth /x {} {} 0 0 {} 1 {{MultiPV 3} {Threads 8} {Hash 256}} \
    [dict create depth 22]]
set timePreset [list Time /x {} {} 0 0 {} 1 {{MultiPV 3} {Threads 8} {Hash 256}} \
    [dict create movetime 3000]]
set ::engines(list) [list $plain $deep $single $wide $depthPreset $timePreset]
checkEq "a depth-bound pass asks for one thread, whatever the preset says" \
    [dict get [::review::effective $depthPreset] threads] 1
checkEq "and keeps the depth the preset gave it" \
    [dict get [::review::effective $depthPreset] depth] 22
# ... and a time cap does not buy threads back. A pass whose cap binds is not
# reproducible either way (the stop is the clock), so pinning it to one thread
# removes the racy table at the cost of depth per position; a pass whose cap does
# not bind - every shipped setting - is depth-bounded in practice, where threads
# buy nothing.
checkEq "a time-capped pass asks for one thread too" \
    [dict get [::review::effective $timePreset] threads] 1
checkEq "and a preset that states no Threads is left stating none" \
    [dict get [::review::effective $plain] threads] ""
# A preset asking for a machine's worth of threads gets the same answer as one
# asking for two: there is no ceiling to state, because there is no number above 1.
set manyThreads [list Many /x {} {} 0 0 {} 1 {{Threads 64}} \
    [dict create movetime 3000]]
checkEq "a preset asking for 64 threads still gets one" \
    [dict get [::review::effective $manyThreads] threads] 1
::review::reset

puts "where the pass starts"

::review::reset
checkEq "no book, start at the first move" [::review::startPly 0] 0
checkEq "book ends at position 7: start one earlier" [::review::startPly 7] 6
checkEq "the plan runs from there to the end" [::review::plan 10 7] {7 8 9 10}
checkEq "the whole game when there is no book" [::review::plan 3 0] {1 2 3}
::review::setValue skip_book 0
checkEq "with book skipping off the pass starts at move 1" [::review::startPly 7] 0
checkEq "and covers the whole game" [::review::plan 3 7] {1 2 3}

puts "the pass's helpers are there"

# Asserted by absence on the pre-fix tree: every section below needs one of
# these, so naming them first makes the RED side report each missing anchor
# instead of stopping at the first call.
foreach helper {searchPlies mainLineMap playedMove cursorSave cursorRestore} {
    check "::review::$helper exists" \
        [expr {[llength [info commands ::review::$helper]] > 0}]
}

puts "the positions the pass searches"

::review::reset
checkEq "no book: the position before every move, and the last one" \
    [::review::searchPlies 3 0] {0 1 2 3}
checkEq "book ends at 7: the pass starts one position earlier" \
    [::review::searchPlies 10 7] {6 7 8 9 10}
checkEq "one move: the start and the position after it" \
    [::review::searchPlies 1 0] {0 1}
checkEq "an empty plan has no positions" [::review::searchPlies 0 0] {}
checkEq "a book that covers the game has no positions" [::review::searchPlies 3 5] {}
check "never a negative position" \
    [expr {[lindex [::review::searchPlies 3 0] 0] >= 0}]
::review::setValue skip_book 0
checkEq "with book skipping off, the whole game" [::review::searchPlies 3 7] {0 1 2 3}
::review::reset

puts "the main line as the pass reads it"

set map [::review::mainLineMap [list {position startpos moves} e2e4 e7e5]]
checkEq "plies counts the moves" [dict get $map plies] 2
checkEq "the move played at each ply" [dict get $map moves] {1 e2e4 2 e7e5}
checkEq "the position after each ply" [dict get $map positions] [list \
    0 "position startpos moves" \
    1 "position startpos moves e2e4" \
    2 "position startpos moves e2e4 e7e5"]
checkEq "the move played at ply 1" [::review::playedMove $map 1] e2e4
checkEq "the move played at ply 2" [::review::playedMove $map 2] e7e5
checkEq "a ply past the end has no move" [::review::playedMove $map 3] {}
checkEq "the setup is not a ply" [::review::playedMove $map 0] {}
checkEq "a setup-only game has no plies" \
    [dict get [::review::mainLineMap [list {position startpos moves}]] plies] 0
checkEq "an empty line maps to nothing" \
    [::review::playedMove [::review::mainLineMap {}] 1] {}

# A null move has no token: it is emitted as a fresh setup header in place of
# that ply's move, so it must read as "no move played" and must not shift the
# plies after it. The indexes do not move - the element is just not a move.
set fen "position fen 8/8/8/8/8/8/8/K6k w - - 0 1 moves"
set map [::review::mainLineMap [list {position startpos moves} e2e4 $fen e7e5]]
checkEq "a null move still counts as a ply" [dict get $map plies] 3
checkEq "the null ply has no move token" [dict get $map moves] [list 1 e2e4 2 "" 3 e7e5]
checkEq "a null move has no played move" [::review::playedMove $map 2] {}
check "a header is never reported as a move" \
    [expr {[string match "position *" [::review::playedMove $map 2]] == 0}]
set positions [dict get $map positions]
checkEq "the position before the null move" [dict get $positions 1] \
    "position startpos moves e2e4"
checkEq "the header is the position after it" [dict get $positions 2] $fen
checkEq "and the moves after it build on that header" [dict get $positions 3] \
    "$fen e7e5"

puts "which verdicts carry a variation"

# A variation is the move that should have been played, so it belongs on the
# moves the label says could have been better.
foreach label {mistake blunder miss} {
    check "a $label carries a variation" [::review::variationWanted $label]
}
foreach label {best excellent good inaccuracy forced book brilliant great} {
    check "a $label does not" [expr {![::review::variationWanted $label]}]
}

puts "the position assessment"

# The Informant table, in pawns from White's point of view. The thresholds are
# strict: 0.5 exactly is already "+=".
checkEq "a level position is =" [::review::scoreToNag 0.0] "="
checkEq "a small White plus is +=" [::review::scoreToNag 0.6] "+="
checkEq "a clear White plus is +/-" [::review::scoreToNag 1.6] "+/-"
checkEq "a winning White plus is +-" [::review::scoreToNag 2.6] "+-"
checkEq "a crushing White plus is +--" [::review::scoreToNag 4.5] "+--"
checkEq "the Black half mirrors it" [::review::scoreToNag -0.6] "=+"
checkEq "and a crushing Black plus is --+" [::review::scoreToNag -4.5] "--+"
checkEq "a negative level position is = too" [::review::scoreToNag -0.4] "="
checkEq "the threshold is strict" [::review::scoreToNag 0.5] "+="
checkEq "no score means no assessment" [::review::assessmentNag ""] ""
checkEq "centipawns become pawns" [::review::assessmentNag 160] "+/-"
set ::informant(+=) 1.0
checkEq "the thresholds are the user's" [::review::scoreToNag 0.8] "="
unset -nocomplain ::informant(+=)

# The band-change policy over a game's scored moves: nothing while the band
# stays equal, the first non-equal band at the move that tips the balance, no
# repeat while the band holds, and a return to equal writes "=".
set plan [::review::assessmentChanges \
    {{1 10} {2 30} {3 60} {4 200} {5 190} {6 400} {7 ""} {8 -60} {9 10}}]
checkEq "no assessment while the band stays equal" [dict exists $plan 1] 0
checkEq "not on the second equal move either" [dict exists $plan 2] 0
checkEq "the first non-equal band is at the move that tips it" \
    [dict get $plan 3] +=
checkEq "a change of band is written on the move it changes" \
    [dict get $plan 4] +/-
checkEq "the band is not repeated while it holds" [dict exists $plan 5] 0
checkEq "the next change is written too" [dict get $plan 6] +--
checkEq "an unscored move is skipped" [dict exists $plan 7] 0
checkEq "a return to a band writes it" [dict get $plan 8] =+
checkEq "a return to equal writes =" [dict get $plan 9] =
# The single commented move is the same rule with the band before the move as
# its start: nothing when the band did not change, the new band when it did.
checkEq "a level move writes no assessment" \
    [::review::assessmentChanges {{4 10}} =] {}
checkEq "the tipping move writes its band" \
    [::review::assessmentChanges {{4 160}} =] {4 +/-}
checkEq "with the before band as start, a match writes nothing" \
    [::review::assessmentChanges {{4 160}} +/-] {}
checkEq "and a change back to equal writes =" \
    [::review::assessmentChanges {{4 10}} +/-] {4 =}
checkEq "a move on its own is judged from the equal band" \
    [::review::assessmentOnChange 160] +/-
checkEq "and a level one writes nothing on its own" \
    [::review::assessmentOnChange 20] ""
# A quiet label's markSet carries the band too: the assessment is decoupled.
set ms [::review::markSet best 300]
checkEq "a quiet best move carries no move mark" [dict get $ms nag] ""
checkEq "but its band is there for the writer to plan with" \
    [dict get $ms assess] +-

puts "which lines become variations"

::review::reset
set lines {{20 pvA} {10 pvB} {-30 pvC}}
::review::setValue var_lines 0
checkEq "var_lines 0 writes no variation" [::review::selectLines $lines pvA] {}
::review::setValue var_lines 2
checkEq "two alternates, best first" [::review::selectLines $lines pvA] {pvB pvC}
checkEq "one alternate" [::review::selectLines [list {20 pvA} {10 pvB}] pvA] {pvB}
checkEq "the played move's own line is not a variation" \
    [::review::selectLines [list {20 pvA}] pvA] {}
# A blunder: the best line is not the move played, so it is the variation the
# game is missing - not line 2 of the engine's list.
checkEq "the best line is a variation when the game played something else" \
    [::review::selectLines $lines Qxd8] {pvA pvB}
checkEq "the played move is dropped wherever it ranks" \
    [::review::selectLines {{20 pvA} {10 pvB} {5 pvC}} pvB] {pvA pvC}
# Nothing is dropped when the caller cannot say which move was played.
checkEq "an unknown played move keeps the best line" \
    [::review::selectLines [list {20 pvA} {10 pvB}]] {pvA pvB}

# The worked example: best +2.50 for White is -250 for the Black mover, and an
# alternative that scores +3.00 is 50cp worse, so a 50cp threshold excludes it.
set example [list {-250 pvBest} {-300 pvWorse} {-280 pvCloser}]
checkEq "no threshold keeps both" [::review::selectLines $example pvBest] {pvWorse pvCloser}
::review::setValue var_cp 50
checkEq "a 50cp threshold drops the line exactly 50 worse" \
    [::review::selectLines $example pvBest] {pvCloser}
::review::setValue var_cp 100
checkEq "a wider threshold keeps them" [::review::selectLines $example pvBest] {pvWorse pvCloser}

# Lines that are not in order, or have no moves, are not variations.
checkEq "a line ahead of the best is ignored" \
    [::review::selectLines [list {10 pvA} {40 pvAhead}] pvA] {}
checkEq "a line with no moves is ignored" \
    [::review::selectLines [list {10 pvA} {-20 {}}] pvA] {}

# var_lines is the count that is inserted, not the count that is examined.
::review::setValue mpv 5
::review::setValue var_lines 1
::review::setValue var_cp 0
checkEq "only the first eligible alternate" \
    [::review::selectLines {{20 a} {10 b} {5 c}} a] {b}

puts "when the move comment may write"

::review::reset
checkEq "by default it waits for the review depth" [::review::moveCommentPlan 12] 18
checkEq "at the review depth it writes" [::review::moveCommentPlan 18] now
checkEq "deeper than the review depth writes too" [::review::moveCommentPlan 22] now
checkEq "with no depth reported it waits" [::review::moveCommentPlan ""] 18
# A preset may carry a deeper limit than the setting; the caller passes it in,
# because only the caller knows which engine the pass will run on.
checkEq "a deeper target is what it waits for" [::review::moveCommentPlan 20 30] 30
checkEq "and at that target it writes" [::review::moveCommentPlan 30 30] now
checkEq "an empty target is the setting" [::review::moveCommentPlan 12 ""] 18
::review::setValue move_comment_wait 0
checkEq "immediate mode writes whatever the engine has" [::review::moveCommentPlan 4] now
checkEq "and writes even with nothing to report" [::review::moveCommentPlan ""] now
# A time cap bounds the pass, not the wait. The wait is the review's depth: a
# capped pass may stop shallower than ::review::depth, and Move Comment then
# writes that shallower verdict rather than waiting for a depth the cap will
# never reach.
::review::reset
::review::setValue movetime 1000
checkEq "a time cap does not lower the depth the wait asks for" \
    [::review::moveCommentPlan 12] 18
checkEq "and a deep enough analysis still writes" [::review::moveCommentPlan 18] now
::review::reset

puts "the comment a move carries"

::review::reset
check "the label and the evaluation" \
    [string match {*\[%eval -1.20\]*} [::review::commentText blunder -120]]
check "a label without an evaluation" \
    [expr {[string first "%eval" [::review::commentText good ""]] < 0}]
checkEq "an existing comment is kept" \
    [::review::mergeComment {A fine move.} {[Blunder]}] {A fine move. [Blunder]}
checkEq "and is not repeated" \
    [::review::mergeComment {A fine move. [Blunder]} {[Blunder]}] {A fine move. [Blunder]}
checkEq "an empty comment is just the new text" \
    [::review::mergeComment {} {[Good]}] {[Good]}

# A second review has to replace what the first one wrote: one verdict, and the
# [%eval] the graph reads first must be the new one.
checkEq "a previous verdict and score are removed" \
    [::review::stripReviewTokens {A fine move. [good] [%eval +0.20]}] {A fine move.}
# The verdict is stored inside the review's colour span; stripping its tokens
# must not leave the empty wrapper behind.
checkEq "a wrapped verdict and score go with their span" \
    [::review::stripReviewTokens [::commentcolors::wrapReview {[good] [%eval +0.20]}]] {}
checkEq "a wrapped verdict leaves the reader's prose" \
    [::review::stripReviewTokens "My note. [::commentcolors::wrapReview {[good] [%eval +0.20]}]"] "My note."
checkEq "other tokens and the prose survive" \
    [::review::stripReviewTokens {[%clk 0:03:00] A fine move.}] {[%clk 0:03:00] A fine move.}
# Only the ladder's own words are removed. A positional rule also deleted a
# user's tag sitting in front of the evaluation.
checkEq "a known verdict and its score are removed" \
    [::review::stripReviewTokens {[good] [%eval +0.20]}] {}
checkEq "a user tag in front of the score survives" \
    [::review::stripReviewTokens {[Source] [%eval +0.20]}] {[Source]}
checkEq "a timestamp before the verdict survives" \
    [::review::stripReviewTokens {[%clk 0:03:00] [good] [%eval +0.20]}] \
    {[%clk 0:03:00]}
checkEq "a re-review leaves one verdict and one score" \
    [::review::mergeComment \
        [::review::stripReviewTokens {A fine move. [good] [%eval +0.20]}] \
        [::review::commentText blunder -120]] \
    {A fine move. [blunder] [%eval -1.20]}

puts "which labels are written into the game file"

# One checkbox per label on the Labels tab, all on by default: today's game
# file. The review computes every label exactly as the ladder did; the boxes
# choose only which word is written.
::review::reset
foreach label {best excellent good inaccuracy mistake blunder brilliant great miss forced book} {
    checkEq "the word for $label is written by default" [::review::get write_$label] 1
    checkEq "$label writes its word" [::review::commentText $label 20] \
        "\[[::movelabels::text $label]\] \[%eval +0.20\]"
}
checkEq "a book move writes its word" [::review::commentText book ""] {[book]}
# Nothing to write is nothing written: no empty brackets, no empty span.
::review::setValue write_good 0
checkEq "a quiet move with no evaluation writes nothing" \
    [::review::commentText good ""] ""
checkEq "and no span wrapper is left around nothing" \
    [::commentcolors::wrapReview [::review::commentText good ""]] ""
::review::reset

# Brilliant, great and forced require the engine's top move, so their ladder
# grade is best: with their own box off the word falls back to Best.
::review::setValue write_brilliant 0
checkEq "a brilliant move falls back to best" \
    [::review::commentText brilliant 30] {[best] [%eval +0.30]}
::review::setValue write_great 0
checkEq "great falls back to best too" [::review::commentText great 80] \
    {[best] [%eval +0.80]}
::review::setValue write_forced 0
checkEq "and forced" [::review::commentText forced 10] {[best] [%eval +0.10]}
::review::setValue write_best 0
checkEq "with best off as well a forced move writes no word" \
    [::review::commentText forced 10] {[%eval +0.10]}
checkEq "and a quiet one writes nothing at all" \
    [::review::commentText forced ""] ""
::review::reset

# Missed chance falls back to its base ladder grade: whichever of Inaccuracy,
# Mistake or Blunder the ladder gave before refine returned miss.
::review::setValue write_miss 0
checkEq "a missed chance falls back to its base grade" \
    [::review::commentText miss 100 mistake] {[mistake] [%eval +1.00]}
::review::setValue write_mistake 0
checkEq "with that box off too it writes no word" \
    [::review::commentText miss 100 mistake] {[%eval +1.00]}
checkEq "and another base grade still writes" \
    [::review::commentText miss 100 blunder] {[blunder] [%eval +1.00]}
::review::setValue write_miss 1
checkEq "with miss back on it wins over the base grade" \
    [::review::commentText miss 100 blunder] {[miss] [%eval +1.00]}
::review::reset

# Book has no fallback: book moves are never searched, so there is no base
# grade to fall back to.
::review::setValue write_book 0
checkEq "with its box off a book move writes nothing" \
    [::review::commentText book ""] ""
checkEq "and keeps only an evaluation if one is there" \
    [::review::commentText book 20] {[%eval +0.20]}
::review::reset

# The chains themselves.
checkEq "the chain of a brilliant move" [::review::labelChain brilliant] \
    {brilliant best}
checkEq "the chain of a great move" [::review::labelChain great] {great best}
checkEq "the chain of a forced move" [::review::labelChain forced] {forced best}
checkEq "the chain of a missed chance" \
    [::review::labelChain miss inaccuracy] {miss inaccuracy}
checkEq "of an ordinary label" [::review::labelChain blunder] blunder
checkEq "and of a book move" [::review::labelChain book] book

# The label whose word the boxes actually write: the first box in the chain
# that is on, or "" when none is. commentWord is this same choice in brackets,
# so the report and the moves cannot disagree.
::review::reset
checkEq "the written label of a great move is great" \
    [::review::writtenLabel great] great
checkEq "of a miss it is miss" [::review::writtenLabel miss mistake] miss
checkEq "of an ordinary label its own" [::review::writtenLabel blunder] blunder
::review::setValue write_great 0
checkEq "with great off a great move writes best" \
    [::review::writtenLabel great] best
::review::setValue write_best 0
checkEq "with best off too there is no written word" \
    [::review::writtenLabel great] ""
checkEq "and commentWord agrees: no brackets at all" \
    [::review::commentWord great] ""
::review::reset
::review::setValue write_miss 0
checkEq "a miss with its box off writes its base grade" \
    [::review::writtenLabel miss mistake] mistake
checkEq "commentWord agrees on the base word" \
    [::review::commentWord miss mistake] {[mistake]}
::review::setValue write_mistake 0
checkEq "and with the base grade off too, none" \
    [::review::writtenLabel miss mistake] ""
::review::reset
::review::setValue write_book 0
checkEq "a book move with its box off writes nothing" \
    [::review::writtenLabel book] ""
::review::reset

# A re-review has to replace what the last one wrote, whichever way the boxes
# were flipped in between: the old word never stacks.
::review::reset
set written [::review::mergeComment {} [::review::commentText good 20]]
checkEq "the first review writes the word and the score" \
    $written {[good] [%eval +0.20]}
::review::setValue write_good 0
checkEq "turning the good box off removes the old word and keeps the score" \
    [::review::mergeComment \
        [::review::stripReviewTokens "A fine move. $written"] \
        [::review::commentText good 20]] \
    {A fine move. [%eval +0.20]}
checkEq "a quiet move keeps the reader's prose and adds nothing" \
    [::review::mergeComment \
        [::review::stripReviewTokens {A fine move. [good] [%eval +0.20]}] \
        [::review::commentText good ""]] \
    {A fine move.}
::review::setValue write_good 1
checkEq "turning it back on puts the word back without stacking" \
    [::review::mergeComment \
        [::review::stripReviewTokens {A fine move. [%eval +0.20]}] \
        [::review::commentText good 20]] \
    {A fine move. [good] [%eval +0.20]}
::review::setValue write_book 0
checkEq "turning the book box off removes the old book word" \
    [::review::mergeComment \
        [::review::stripReviewTokens {[book]}] \
        [::review::commentText book ""]] ""

# The eleven label boxes and the Replace option are ordinary flags: only 0 or 1
# is taken, and a refusal keeps the value the setting already had.
::review::reset
::review::setValue write_miss 0
checkEq "a label flag refuses anything but 0 or 1" \
    [::review::setValue write_miss 2] {write_miss is 0 or 1}
checkEq "and keeps the value it had" [::review::get write_miss] 0
checkEq "a non-number is refused too" \
    [::review::setValue write_miss many] {write_miss must be a whole number}
checkEq "the replace option is on by default" [::review::get replace_marks] 1
checkEq "it refuses anything but 0 or 1" \
    [::review::setValue replace_marks 2] {replace_marks is 0 or 1}
checkEq "and is kept when refused" [::review::get replace_marks] 1
set ::reviewopt(write_book) 5
set ::reviewopt(replace_marks) -2
set ::review::S [dict create]
checkEq "a saved label flag above 1 is on, not invalid" \
    [::review::get write_book] 1
checkEq "a saved replace flag below 0 is on too" \
    [::review::get replace_marks] 1
array unset ::reviewopt
::review::reset

puts "the stub board"

# The sc_* layer is stubbed: the point of these checks is which calls are made,
# not what scid does with them. The review navigates by route, so the stub is a
# movelist rather than a ply counter. A node is one position and the move that
# led to it:
#
#   uci san     the move into it ("" at the root and at a null move)
#   comment     its comment;  nags  its NAGs
#   prev next   the move before and after it in its own line ("" at the ends)
#   vars        the variations branching from the position AFTER it, the first
#               move of each in order - what sc_var count/list/enter read, and
#               what renumbering a sibling changes
#   ply         the absolute sc_pos location
#
# sc_var level and number are read off the tree, never remembered: a sibling
# inserted before the cursor's own variation has to show up as a renumber.
set ::fakeNodes [dict create]
set ::fakeNextId 0
set ::fakeCur 0
set ::calls {}
set ::listAt {}

proc fakeNew {} {
    incr ::fakeNextId
    set id $::fakeNextId
    dict set ::fakeNodes $id [dict create uci "" san "" comment "" nags {} \
        prev "" next "" vars {} ply 0]
    return $id
}
# The class AddNag replaces in place: move marks 1-6 and position marks 10-21.
# Everything else is appended and needs a slot of its own.
proc fakeNagClass {nag} {
    switch -- $nag {
        ! - ? - !! - ?? - !? - ?! { return move }
        = - ~ - += - +/= - =+ - =/+ - +/- - -/+ - +- - -+ - +-- - --+ { return pos }
    }
    if {[regexp {^\$?([0-9]+)$} $nag -> c]} {
        if {$c >= 1 && $c <= 6} { return move }
        if {$c >= 10 && $c <= 21} { return pos }
    }
    return ""
}

# How sc_pos getNags spells a mark: the six move marks as symbols and every
# other NAG as "$<code>", which is what game_printNag answers for a plain PGN.
# A stub that replies "D" certifies a comparison that never matches in the app.
proc fakeNagSpelling {nag} {
    switch -- $nag {
        "="  { return "\$10" }
        "~"  { return "\$13" }
        "+=" { return "\$14" }
        "=+" { return "\$15" }
        "+/-" { return "\$16" }
        "-/+" { return "\$17" }
        "+-" { return "\$18" }
        "-+" { return "\$19" }
        "+--" { return "\$20" }
        "--+" { return "\$21" }
        "~=" { return "\$44" }
        N    { return "\$146" }
        x    { return "\$147" }
        D    { return "\$201" }
    }
    return $nag
}

proc fakeGet {id key} {
    if {![dict exists $::fakeNodes $id]} { return "" }
    return [dict get [dict get $::fakeNodes $id] $key]
}
proc fakeSet {id key value} {
    set n [dict get $::fakeNodes $id]
    dict set n $key $value
    dict set ::fakeNodes $id $n
}
# A game: the root, then the main line. A "" move is a null move - a ply with
# no move, which UCI_mainLine reports as a fresh position header.
proc fakeBoard {moves} {
    set ::fakeNodes [dict create]
    set ::fakeNextId 0
    dict set ::fakeNodes 0 [dict create uci "" san "" comment "" nags {} \
        prev "" next "" vars {} ply 0]
    set prev 0
    foreach m $moves {
        set id [fakeNew]
        fakeSet $id uci $m
        fakeSet $id san "SAN_$m"
        fakeSet $id prev $prev
        fakeSet $id ply [expr {[fakeGet $prev ply] + 1}]
        fakeSet $prev next $id
        set prev $id
    }
    set ::fakeCur $prev
    set ::calls {}
    set ::listAt {}
    set ::fakeGone {}
    return $prev
}
# The main-line node at `ply` (0 is the root), or the last one before it.
proc fakeAtPly {ply} {
    set id 0
    for {set i 0} {$i < $ply} {incr i} {
        set nxt [fakeGet $id next]
        if {$nxt eq ""} { break }
        set id $nxt
    }
    return $id
}
# Put the cursor on the main line at `ply`.
proc fakeGoto {ply} {
    set ::fakeCur [fakeAtPly $ply]
    set ::calls {}
    set ::listAt {}
    return $::fakeCur
}
# A variation branching from the position after node `branch`, inserted at
# `index` among its siblings ("" appends). Returns its nodes, first move first.
# No moves is an empty variation: one that has been opened and not filled - the
# only state in which cursorSave reports 0 moves inside a level.
proc fakeVariation {branch moves {index ""}} {
    set ids {}
    set prev $branch
    if {![llength $moves]} {
        set id [fakeNew]
        fakeSet $id prev $branch
        # A variation that has been opened and not filled is the branch position
        # itself: no move has been played, so the location counter has not
        # advanced past the branch. That is the state cursorSave reports as
        # 0 moves inside a level.
        fakeSet $id ply [fakeGet $branch ply]
        lappend ids $id
    } else {
        foreach m $moves {
            set id [fakeNew]
            fakeSet $id uci $m
            fakeSet $id san "SAN_$m"
            fakeSet $id prev $prev
            fakeSet $id ply [expr {[fakeGet $prev ply] + 1}]
            if {$prev ne $branch} { fakeSet $prev next $id }
            lappend ids $id
            set prev $id
        }
    }
    set vars [fakeGet $branch vars]
    if {$index eq ""} {
        lappend vars [lindex $ids 0]
    } else {
        set vars [linsert $vars $index [lindex $ids 0]]
    }
    fakeSet $branch vars $vars
    return $ids
}
# Put the cursor on node `id`. The variation stack is not remembered anywhere:
# it is read off the tree, so a renumbering is visible without being told.
proc fakeCursorAt {id} {
    set ::fakeCur $id
    set ::calls {}
    set ::listAt {}
    return $id
}
# The variation numbers entered to reach `id`, outermost first.
proc fakeRoute {id} {
    set route {}
    set cur $id
    while {$cur ne "" && $cur != 0} {
        set n [lsearch -exact [fakeGet [fakeGet $cur prev] vars] $cur]
        if {$n >= 0} { set route [linsert $route 0 $n] }
        set cur [fakeGet $cur prev]
    }
    return $route
}
# The first move of the innermost variation on the path to `id`.
proc fakeVarRoot {id} {
    set cur $id
    while {$cur ne "" && $cur != 0} {
        if {[lsearch -exact [fakeGet [fakeGet $cur prev] vars] $cur] >= 0} { return $cur }
        set cur [fakeGet $cur prev]
    }
    return ""
}
# `position ... moves ...` for the cursor's position, path-addressed: the moves
# since the root, or since the last null move.
proc fakeCurrentPos {{id ""}} {
    if {$id eq ""} { set id $::fakeCur }
    set path {}
    set cur $id
    while {$cur != 0} {
        if {[fakeGet $cur uci] eq ""} {
            set s "position fen FEN$cur moves"
            foreach m $path { append s " " $m }
            return $s
        }
        set path [linsert $path 0 [fakeGet $cur uci]]
        set cur [fakeGet $cur prev]
    }
    set s "position startpos moves"
    foreach m $path { append s " " $m }
    return $s
}
# A move added by ::ucifmt::sc_move_add: the fresh variation node becomes it and
# the cursor moves onto it, so every later move is the next in that variation.
proc fakeAddMove {m} {
    set id $::fakeCur
    if {[fakeGet $id uci] eq ""} {
        fakeSet $id uci $m
        fakeSet $id san "SAN_$m"
        fakeSet $id ply [expr {[fakeGet [fakeGet $id prev] ply] + 1}]
        return
    }
    set new [fakeNew]
    fakeSet $new uci $m
    fakeSet $new san "SAN_$m"
    fakeSet $new prev $id
    fakeSet $new ply [expr {[fakeGet $id ply] + 1}]
    fakeSet $id next $new
    set ::fakeCur $new
}
# Where the board is, in the terms a restore is judged by.
proc fakeWhere {} {
    return [list [sc_pos fen] [sc_pos location] [sc_var level] [sc_var number]]
}

# The board's own view of a position: a ply counter, a fen, and the comment and
# NAGs of the move that led to it. The fen is the node's identity - two nodes are
# the same position only if they are the same node - which is what a restore
# compares.
# (Comments cannot live inside a braced switch body: it is a list, so a `#` there
# is a pattern, not a comment.)
proc sc_pos {args} {
    switch -- [lindex $args 0] {
        location { return [fakeGet $::fakeCur ply] }
        side { return [expr {[fakeGet $::fakeCur ply] % 2 ? "black" : "white"}] }
        fen {
            set f ""
            catch { set f [fakeGet $::fakeCur fen] }
            if {$f eq ""} { return "FEN$::fakeCur" }
            return $f
        }
        getComment { return [fakeGet $::fakeCur comment] }
        setComment {
            lappend ::calls [list setComment [lindex $args 1]]
            fakeSet $::fakeCur comment [lindex $args 1]
            return ""
        }
        getNags {
            set nags [fakeGet $::fakeCur nags]
            if {![llength $nags]} { return 0 }
            set out {}
            foreach n $nags { lappend out [fakeNagSpelling $n] }
            return $out
        }
        addNag {
            set nag [lindex $args 1]
            lappend ::calls [list nag add $nag]
            set nags [fakeGet $::fakeCur nags]
            if {[lsearch -exact $nags $nag] >= 0} { return 1 }
            # src/game.cpp: a move mark and a position mark replace a mark of
            # their own class in place; every other symbol is appended, and a
            # move holds at most seven.
            set class [fakeNagClass $nag]
            if {$class ne ""} {
                # In place, at the index the class mark holds: Game::AddNag
                # overwrites that slot, it does not move the mark to the end.
                for {set i 0} {$i < [llength $nags]} {incr i} {
                    if {[fakeNagClass [lindex $nags $i]] eq $class} {
                        set nags [lreplace $nags $i $i $nag]
                        fakeSet $::fakeCur nags $nags
                        return 1
                    }
                }
            }
            if {[llength $nags] >= 7} { return 0 }
            lappend nags $nag
            fakeSet $::fakeCur nags $nags
            return 1
        }
        clearNags { fakeSet $::fakeCur nags {} ; return "" }
    }
    return ""
}
# Navigation. `sc_move ply N` is the MAIN line - MoveToStart then N MoveForward -
# so it leaves every variation; past the last move it stops there, as MoveToPly
# does. `forward` answers how many moves were actually made, 0 at the leaf, so a
# caller can find the end of a line without an error.
proc sc_move {args} {
    set what [lindex $args 0]
    set n [lindex $args 1]
    switch -- $what {
        ply {
            set ::fakeCur [fakeAtPly $n]
            lappend ::calls [list move ply $n]
            return ""
        }
        forward {
            set count 1
            if {$n ne ""} { set count $n }
            set made 0
            for {set i 0} {$i < $count} {incr i} {
                set nxt [fakeGet $::fakeCur next]
                if {$nxt eq ""} { break }
                set ::fakeCur $nxt
                incr made
            }
            lappend ::calls [list move forward $n]
            return $made
        }
        back {
            set count 1
            if {$n ne ""} { set count $n }
            set made 0
            for {set i 0} {$i < $count} {incr i} {
                set prev [fakeGet $::fakeCur prev]
                if {$prev eq ""} { break }
                # MoveBackup refuses at a variation's first move: the way out of
                # a variation is sc_var exit, not back.
                if {[lsearch -exact [fakeGet $prev vars] $::fakeCur] >= 0} { break }
                set ::fakeCur $prev
                incr made
            }
            lappend ::calls [list move back $n]
            return $made
        }
        end {
            set ::fakeCur [fakeAtPly 1000000]
            lappend ::calls [list move end $n]
            return ""
        }
        endVar {
            while {[fakeGet $::fakeCur next] ne ""} { set ::fakeCur [fakeGet $::fakeCur next] }
            lappend ::calls [list move endVar $n]
            return ""
        }
    }
    lappend ::calls [list move $what $n]
    return ""
}
# The variations at the current position. `list` answers the first move of every
# sibling, as the real command reports it: the only name a variation has that
# survives an insertion. `level` and `number` are read off the tree, so a
# renumbering is visible without being told.
proc sc_var {args} {
    lappend ::calls [list var [lindex $args 0]]
    switch -- [lindex $args 0] {
        count { return [llength [fakeGet $::fakeCur vars]] }
        list {
            lappend ::listAt [fakeGet $::fakeCur ply]
            set out {}
            foreach v [fakeGet $::fakeCur vars] { lappend out [fakeGet $v uci] }
            return $out
        }
        level { return [llength [fakeRoute $::fakeCur]] }
        number {
            set route [fakeRoute $::fakeCur]
            if {![llength $route]} { return 0 }
            return [lindex $route end]
        }
        enter {
            set n [lindex $args 1]
            set vars [fakeGet $::fakeCur vars]
            if {$n >= [llength $vars]} { error "No such variation!" }
            # A variation deleted between the save and the restore: the number
            # the cursor was saved with no longer names a line.
            if {[lsearch -exact $::fakeGone $n] >= 0} { error "No such variation!" }
            lset ::calls end [list var enter $n]
            # MoveIntoVariation and then MoveForward: entering plays the
            # variation's first move, so the cursor lands on that move.
            set ::fakeCur [lindex $vars $n]
            return ""
        }
        exit {
            set root [fakeVarRoot $::fakeCur]
            if {$root eq ""} { error "No such variation!" }
            set ::fakeCur [fakeGet $root prev]
            return ""
        }
        create {
            set id [fakeNew]
            fakeSet $id prev $::fakeCur
            fakeSet $id ply [expr {[fakeGet $::fakeCur ply] + 1}]
            set vars [fakeGet $::fakeCur vars]
            lappend vars $id
            fakeSet $::fakeCur vars $vars
            set ::fakeCur $id
            return ""
        }
        delete {
            set root [fakeVarRoot $::fakeCur]
            if {$root eq ""} { error "No such variation!" }
            lappend ::calls {var delete}
            set parent [fakeGet $root prev]
            fakeSet $parent vars [lsearch -all -inline -not -exact [fakeGet $parent vars] $root]
            set ::fakeCur $parent
            return ""
        }
    }
    return ""
}
# UCI_mainLine is the setup followed by the moves, as the real command returns
# it, so element $ply is the move played at ply $ply; a null move stands in for
# its own ply as a fresh position header.
proc sc_game {args} {
    set what [lindex $args 0]
    if {$what eq "UCI_mainLine"} {
        set out {"position startpos moves"}
        set id 0
        while {[set nxt [fakeGet $id next]] ne ""} {
            set id $nxt
            if {[fakeGet $id uci] eq ""} {
                lappend out "position fen FEN$id moves"
            } else {
                lappend out [fakeGet $id uci]
            }
        }
        return $out
    }
    if {$what eq "UCI_currentPos"} { return [fakeCurrentPos] }
    if {$what eq "info"} {
        switch -- [lindex $args 1] {
            previousMoveUCI {
                # A null move is spelled 0000 in UCI, as the real command does.
                if {$::fakeCur == 0} { return "" }
                if {[fakeGet $::fakeCur uci] eq ""} { return 0000 }
                return [fakeGet $::fakeCur uci]
            }
            previousMove { return [fakeGet $::fakeCur san] }
        }
    }
    return ""
}
namespace eval ::ucifmt {
    proc sc_move_add {moves} {
        lappend ::calls [list add $moves]
        fakeAddMove $moves
        return 0
    }
}

# The moves of a full game, long enough for every cursor below.
set game {e2e4 e7e5 g1f3 b8c6 f1b5 a7a6 b5a4 g8f6 d7d6 e4e5 a7a6}

puts "where the board was"

# On the main line there is nothing to walk back into: the ply counter is the
# whole position.
fakeBoard $game
fakeGoto 5
set state [::review::cursorSave]
checkEq "a main-line cursor is a ply" [dict get $state loc] 5
checkEq "whose base is itself" [dict get $state base] 5
checkEq "with an empty path" [dict get $state path] {}
checkEq "and it restores exactly" [::review::cursorRestore $state] 1
checkEq "leaving the board where it was" [list [sc_pos location] [sc_var level]] {5 0}

# One variation, branched from ply 3, cursor two moves inside it.
set var [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
fakeCursorAt [lindex $var 1]
set state [::review::cursorSave]
checkEq "one variation: the captured ply" [dict get $state loc] 5
checkEq "one variation: the main-line base" [dict get $state base] 3
checkEq "one variation: which one and how far in" [dict get $state path] {{0 2}}
checkEq "saving leaves the board on the base ply" [list [sc_pos location] [sc_var level]] {3 0}
set ::calls {}
checkEq "it restores exactly" [::review::cursorRestore $state] 1
checkEq "by walking the path" $::calls \
    {{move ply 3} {var enter 0} {move forward 1} {var level}}
checkEq "on the captured ply, in the variation" \
    [list [sc_pos location] [sc_var level] [sc_var number]] {5 1 0}

# A variation inside a variation: the path is outermost first, because that is
# the order a restore has to enter.
fakeBoard $game
fakeVariation [fakeAtPly 3] {a7a6 b5a4}
set outer [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
set inner [fakeVariation [lindex $outer 2] {b7b6 b5c6}]
fakeCursorAt [lindex $inner 1]
set state [::review::cursorSave]
checkEq "nested: the path is innermost-first when captured, outer first when read" \
    [dict get $state path] {{1 3} {0 2}}
checkEq "nested: the base is the main-line ply" [dict get $state base] 3
set ::calls {}
checkEq "nested: it restores exactly" [::review::cursorRestore $state] 1
checkEq "nested: entering each level and walking the rest of it" $::calls \
    {{move ply 3} {var enter 1} {move forward 2} {var enter 0} {move forward 1} {var level}}
checkEq "nested: on the captured ply, both levels deep" \
    [list [sc_pos location] [sc_var level] [fakeRoute $::fakeCur]] {8 2 {1 0}}

# A cursor inside a variation that has been opened and never filled: entering
# it plays nothing, so the restore has to step back out of a move that was not
# played.
fakeBoard $game
set empty [fakeVariation [fakeAtPly 3] {}]
fakeCursorAt [lindex $empty 0]
set state [::review::cursorSave]
checkEq "a cursor in an empty variation" [dict get $state path] {{0 0}}
set ::calls {}
checkEq "it restores exactly too" [::review::cursorRestore $state] 1
checkEq "with nothing to walk inside it" $::calls \
    {{move ply 3} {var enter 0} {move back {}} {var level}}
checkEq "and is still inside the variation" [list [sc_pos location] [sc_var level]] {3 1}

# An insertion at the same branch point renumbers the siblings - writeMove does
# exactly that - so the captured number may no longer name the same line. The
# restore must say so and retreat to the base ply, never land inside the wrong
# variation.
fakeBoard $game
set first [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
fakeVariation [fakeAtPly 3] {d7d5 e4d5 e5d4}
fakeCursorAt [lindex $first 1]
set state [::review::cursorSave]
checkEq "the first variation, two moves in" [dict get $state path] {{0 2}}
# A new variation before it: variation 0 is now a different line with the same
# move count, so the ply and level checks alone would accept it.
fakeVariation [fakeAtPly 3] {b7b6 g1f3} 0
checkEq "a renumbered sibling is not the same position" [::review::cursorRestore $state] 0
checkEq "and the board is on the base ply, not in some other line" \
    [list [sc_pos location] [sc_var level]] {3 0}
# A variation that is gone is the same fallback.
checkEq "a path into a variation that is gone falls back" \
    [::review::cursorRestore [list loc 5 base 3 path {{5 2}} fen nowhere]] 0
checkEq "and leaves the board on the base ply" \
    [list [sc_pos location] [sc_var level]] {3 0}

# A state that cannot be read is a fallback, not an exception.
checkEq "an unreadable cursor does not raise" \
    [::review::cursorRestore [list loc now base 2 path {}]] 0

puts "writing one move"

::review::reset
::review::setValue var_lines 1
# The engine's best line is the move played at ply 4, so it is not a variation.
fakeBoard {m1 m2 m3 pvBest m5 m6 m7 m8 m9 m10}
fakeGoto 5
fakeSet [fakeAtPly 4] comment "Existing note."
set ::calls {}
set err [::review::writeMove 4 blunder -120 {{-120 pvBest} {-200 pvAlt}}]
checkEq "it succeeds" $err {}
check "the comment is written at the move" \
    [expr {[lsearch -exact $::calls \
        "setComment {Existing note. [::commentcolors::wrapReview {[blunder] [%eval -1.20]}]}"] >= 0}]
set written [fakeGet [fakeAtPly 4] comment]
check "and the verdict carries the review's green" \
    [expr {[string first $::commentcolors::reviewColor $written] >= 0}] $written
check "a variation is created" [expr {[lsearch -exact $::calls {var create}] >= 0}]
check "with the alternate line" [expr {[lsearch -exact $::calls {add pvAlt}] >= 0}]
check "and not with the line the game already played" \
    [expr {[lsearch -exact $::calls {add pvBest}] < 0}]
check "and the game is left where it was" [expr {[sc_pos location] == 5}]

# The switches govern the write itself, not just commentText: a quiet move with
# its word turned off leaves the comment exactly as the reader wrote it, and a
# book move with book labels off gets no comment and no empty span.
::review::reset
::review::setValue write_good 0
fakeBoard {m1 m2 m3 pvBest m5 m6 m7 m8 m9 m10}
fakeGoto 5
fakeSet [fakeAtPly 4] comment "Existing note."
checkEq "a quiet move with good labels off writes nothing" \
    [::review::writeMove 4 good "" {}] {}
checkEq "and the reader's note is untouched, with no span around nothing" \
    [fakeGet [fakeAtPly 4] comment] "Existing note."
checkEq "a move with an evaluation writes only the score" \
    [::review::writeMove 4 good 20 {}] {}
checkEq "the comment carries the score and not the word" \
    [fakeGet [fakeAtPly 4] comment] \
    "Existing note. [::commentcolors::wrapReview {[%eval +0.20]}]"

# A re-review with the switch flipped replaces the word the first pass wrote:
# the writer's own strip and merge, not just the helpers called directly.
::review::reset
fakeBoard {m1 m2 m3 pvBest m5 m6 m7 m8 m9 m10}
fakeGoto 5
fakeSet [fakeAtPly 4] comment ""
checkEq "the first pass writes the word and the score" \
    [::review::writeMove 4 good 20 {}] {}
::review::setValue write_good 0
checkEq "the second pass takes the word off" \
    [::review::writeMove 4 good 20 {}] {}
checkEq "and the move carries one score and no word" \
    [fakeGet [fakeAtPly 4] comment] \
    [::commentcolors::wrapReview {[%eval +0.20]}]
::review::reset
::review::setValue write_book 0
fakeBoard {m1}
fakeGoto 1
fakeSet [fakeAtPly 1] comment ""
checkEq "a book move with book labels off writes nothing" \
    [::review::writeMove 1 book "" {}] {}
checkEq "and leaves no comment behind" [fakeGet [fakeAtPly 1] comment] ""

# A blunder: the best line is not the move played, so it is the variation.
fakeBoard {m1 m2 m3 m5 m6}
fakeGoto 5
set ::calls {}
::review::writeMove 4 blunder -120 {{-120 pvBest} {-200 pvAlt}}
check "the best line is inserted" [expr {[lsearch -exact $::calls {add pvBest}] >= 0}]
check "and the weaker line is not" [expr {[lsearch -exact $::calls {add pvAlt}] < 0}]

# No variations when the setting is off, and none when the move is not there.
set ::calls {}
::review::setValue var_lines 0
::review::writeMove 4 good 20 {{20 pvBest} {10 pvAlt}}
check "no variation with var_lines 0" [expr {[lsearch -exact $::calls {var create}] < 0}]

fakeBoard {m1 m2 m3}
fakeGoto 2
checkEq "a ply that is not in the game is refused" \
    [::review::writeMove 4 good 20 {}] {ply 4 is not in this game}
check "and the game is left where it was, not moved to the start" \
    [expr {[sc_pos location] == 2}]

# var_lines > 1 inserts every distinct alternative, and a variation a previous
# review already wrote is not duplicated.
::review::reset
::review::setValue var_lines 2
fakeBoard {m1 m2 m3 pvBest m5}
fakeGoto 5
fakeSet [fakeAtPly 4] comment "Existing note."
::review::writeMove 4 blunder -120 {{-120 pvBest} {-200 pvAlt} {-250 pvThird}}
check "both alternates are inserted" \
    [expr {[lsearch -exact $::calls {add pvAlt}] >= 0 \
        && [lsearch -exact $::calls {add pvThird}] >= 0}] $::calls
check "two variations are created" \
    [expr {[llength [lsearch -all $::calls {var create}]] == 2}] $::calls
checkEq "the variation list is read before the move, not after it" \
    [lindex $::listAt 0] 3

# A variation a previous review already wrote is not duplicated, and a new line
# is still added: the same tree, written twice.
fakeBoard {m1 m2 m3 pvBest m5}
fakeGoto 5
fakeVariation [fakeAtPly 3] {pvAlt q1 q2}
set ::calls {}
::review::writeMove 4 blunder -120 {{-120 pvBest} {-200 pvAlt} {-250 pvThird}}
check "an existing variation is not duplicated" \
    [expr {[lsearch -exact $::calls {add pvAlt}] < 0}] $::calls
check "a new one is still added" \
    [expr {[lsearch -exact $::calls {add pvThird}] >= 0}] $::calls

# A re-run meets the variation it wrote before: the line is not inserted again,
# but its [%eval] is the new search's, not the old one beside a fresh verdict.
# The mover at ply 4 is Black, so -200 for Black is +2.00 for White.
fakeBoard {m1 m2 m3 pvBest m5}
fakeGoto 5
set ours [fakeVariation [fakeAtPly 3] {pvAlt q1}]
fakeSet [lindex $ours 0] comment {Stockfish [%eval +3.10]}
set theirs [fakeVariation [fakeAtPly 3] {pvThird q3}]
fakeSet [lindex $theirs 0] comment {My own idea.}
set ::calls {}
::review::writeMove 4 blunder -120 {{-120 pvBest} {-200 pvAlt} {-250 pvThird}} Stockfish
checkEq "a re-run refreshes the score on the variation it wrote" \
    [fakeGet [lindex $ours 0] comment] {Stockfish [%eval +2.00]}
checkEq "and leaves a reader's variation with the same first move alone" \
    [fakeGet [lindex $theirs 0] comment] {My own idea.}
checkEq "nothing is inserted twice" [llength [lsearch -all $::calls {var create}]] 0
checkEq "and the game is left where it was" [sc_pos location] 5

# Which variations are the review's own: one an older review wrote names the
# engine but has no score yet, and one written with no engine name has only its
# [%eval]. Both take the new score; the name or the token is the whole claim.
fakeBoard {m1 m2 m3 pvBest m5}
fakeGoto 5
set named [fakeVariation [fakeAtPly 3] {pvAlt q1}]
fakeSet [lindex $named 0] comment {Stockfish}
set scored [fakeVariation [fakeAtPly 3] {pvThird q3}]
fakeSet [lindex $scored 0] comment {[%eval +0.10]}
::review::writeMove 4 blunder -120 {{-120 pvBest} {-200 pvAlt} {-250 pvThird}} Stockfish
checkEq "an older review's variation, named but unscored, takes the score" \
    [fakeGet [lindex $named 0] comment] {Stockfish [%eval +2.00]}
checkEq "a variation with only a score is refreshed too" \
    [fakeGet [lindex $scored 0] comment] {Stockfish [%eval +2.50]}

# A variation review may have written its own verdict on that first move: the
# refresh replaces the score and keeps the verdict, so the next variation
# review still knows the move's marks for its own. And when the reader's line
# and the review's start with the same move, the review's is still found.
fakeBoard {m1 m2 m3 pvBest m5}
fakeGoto 5
set reader [fakeVariation [fakeAtPly 3] {pvAlt r1}]
fakeSet [lindex $reader 0] comment {My own idea.}
set judged [fakeVariation [fakeAtPly 3] {pvAlt q1}]
fakeSet [lindex $judged 0] comment \
    "Stockfish [::commentcolors::wrapReview {[best] [%eval +3.10]}]"
::review::writeMove 4 blunder -120 {{-120 pvBest} {-200 pvAlt}} Stockfish
set c [fakeGet [lindex $judged 0] comment]
check "the review's line behind a reader's one with the same first move takes the score" \
    [expr {[regexp -all {\[%eval [^\]]*\]} $c] == 1 && [string match {*\[%eval +2.00\]} $c]}] $c
check "and keeps the verdict a variation review wrote there" \
    [string match {*\[best\]*} $c] $c
checkEq "the reader's line is untouched" [fakeGet [lindex $reader 0] comment] {My own idea.}

puts "writing a move inside a variation"

# The board was inside a variation when the review started: the write has to
# leave it there, path and all.
::review::reset
::review::setValue var_lines 1
fakeBoard {m1 m2 m3 pvBest m5}
set var [fakeVariation [fakeAtPly 3] {v1 v2}]
fakeCursorAt [lindex $var 1]
checkEq "a write inside a variation succeeds" \
    [::review::writeMove 4 blunder -120 {{-120 pvBest} {-200 pvAlt}}] {}
checkEq "and the variation path is restored" [list [sc_pos location] [sc_var level]] {5 1}
checkEq "in the same variation" [sc_var number] 0

# The refusal path restores it too - and a refusal is not a reason to move the
# board to the start of the line.
fakeBoard {m1 m2 m3}
set var [fakeVariation [fakeAtPly 3] {v1 v2}]
fakeCursorAt [lindex $var 1]
checkEq "a refused ply still says so" \
    [::review::writeMove 4 good 20 {}] {ply 4 is not in this game}
checkEq "and the variation path is restored" [list [sc_pos location] [sc_var level]] {5 1}
check "the board did not end up at the start of the line" \
    [expr {[sc_pos location] != 0}]

# The line the cursor stood in is gone by the time the write puts the cursor
# back - the hazard the map's anchors exist for. The comment landed, so the
# write counts as written, and the base ply it falls back to is a known
# position: keep it rather than jumping to the start of the game.
fakeBoard {m1 m2 m3 pvBest m5}
set var [fakeVariation [fakeAtPly 3] {v1 v2}]
fakeCursorAt [lindex $var 1]
set ::fakeGone {0}
checkEq "a write whose line is gone still counts as written" \
    [::review::writeMove 4 blunder -120 {{-120 pvBest} {-200 pvAlt}}] {}
checkEq "and the board is left on the base ply" \
    [list [sc_pos location] [sc_var level]] {3 0}

# A null move at the ply being written: there is no move to drop from the
# engine's lines, so the best line is inserted rather than discarded on a guess.
::review::reset
::review::setValue var_lines 1
fakeBoard {m1 m2 m3 {} m6 m7 m8 m9 m10}
fakeGoto 5
::review::writeMove 4 blunder -120 {{-120 pvBest} {-200 pvAlt}}
check "with a null move nothing is dropped" \
    [expr {[lsearch -exact $::calls {add pvBest}] >= 0}] $::calls

puts "a rejected variation move is a refusal"

# ::ucifmt::sc_move_add answers 1 when the game refuses a move. Half a line is not a
# line: the variation is deleted and the refusal is reported, so a caller that
# counts successful writes does not count a partial one.
::review::reset
::review::setValue var_lines 1
fakeBoard {m1 m2 m3 pvBest m5}
fakeGoto 5
namespace eval ::ucifmt {
    proc sc_move_add {moves} {
        lappend ::calls [list add $moves]
        fakeAddMove $moves
        if {$moves eq "pvAlt"} { return 1 }
        return 0
    }
}
set why [::review::writeMove 4 blunder -120 {{-120 pvBest} {-200 pvAlt}}]
check "a variation the game refuses is reported" [expr {$why ne ""}]
check "and names the move that was rejected" [string match {*pvAlt*} $why]
check "the half-written variation is deleted, not left behind" \
    [expr {[lsearch -exact $::calls {var delete}] >= 0}] $::calls
check "the comment still landed with its \[%eval\]" \
    [string match {*%eval*} [fakeGet [fakeAtPly 4] comment]]
namespace eval ::ucifmt {
    proc sc_move_add {moves} {
        lappend ::calls [list add $moves]
        fakeAddMove $moves
        return 0
    }
}

puts "the line the cursor is on"

# The line the review walks is the line the user is looking at: the main-line
# prefix to the branch, then the variation - and any variation inside it - to
# its leaf. It is addressed by route and keyed by line-local index, the shape
# mainLineMap already has, so the plan and the verdicts need nothing new.

# A cursor on the main line: the map is that line and nothing else.
fakeBoard {e2e4 e7e5 g1f3 b8c6 f1b5}
fakeGoto 5
set before [fakeWhere]
set map [::review::currentLineMap]
set ref [::review::mainLineMap [sc_game UCI_mainLine]]
checkEq "the main line: the same plies as mainLineMap" \
    [dict get $map plies] [dict get $ref plies]
checkEq "the main line: the same indexes" \
    [lsort -integer [dict keys [dict get $map moves]]] \
    [lsort -integer [dict keys [dict get $ref moves]]]
set bad {}
foreach k [dict keys [dict get $ref moves]] {
    if {[dict get $map moves $k] ne [dict get $ref moves $k]} { lappend bad move $k }
    if {[dict get $map positions $k] ne [dict get $ref positions $k]} { lappend bad position $k }
}
checkEq "the main line: the same move and position at every index" $bad {}
checkEq "the main line: the root position too" \
    [dict get $map positions 0] [dict get $ref positions 0]
checkEq "the main line: the node table is every index, the root included" \
    [lsort -integer [dict keys [dict get $map nodes]]] {0 1 2 3 4 5}
checkEq "the main line: nothing on it is a variation" \
    [dict get [dict get $map nodes] 3 route] {}
checkEq "the main line: the line kind" [dict get $map lineKind] main
checkEq "the main line: no route and no anchors" \
    [list [dict get $map cursorRoute] [dict get $map anchors]] {{} {}}
checkEq "the main line: the cursor index is the move under the cursor" \
    [dict get $map cursorIndex] 5
checkEq "the main line: every unlabelled move is judged" [dict get $map judged] {1 2 3 4 5}
checkEq "the main line: none of them is context" [dict get $map context] {}
checkEq "the main line: the cursor is untouched" [fakeWhere] $before

# A null move stands in for its own ply with a position header. The map records
# it as no move and takes the position from the header, exactly as mainLineMap
# reads the same game - the two must not disagree about a game with a null move
# in it, because the plan and the verdict layer read either map.
fakeBoard {e2e4 e7e5 {} f1b5}
fakeGoto 3
set map [::review::currentLineMap]
set ref [::review::mainLineMap [sc_game UCI_mainLine]]
set bad {}
foreach k [dict keys [dict get $ref moves]] {
    if {[dict get $map moves $k] ne [dict get $ref moves $k]} { lappend bad move $k }
    if {[dict get $map positions $k] ne [dict get $ref positions $k]} { lappend bad position $k }
}
checkEq "a null move: the same moves and positions as mainLineMap" $bad {}
checkEq "a null move: the ply carries no move" [dict get [dict get $map nodes] 3 uci] {}

# A map is built from a cursor, never guessed: a caller that hands over
# something else is told so rather than given the start of the game.
checkEq "a cursor that is not a cursorSave dict is refused" \
    [catch { ::review::currentLineMap [list loc 3] } err] 1
checkEq "and says what it wanted" $err "the cursor is not a cursorSave dict"

# A cursor in a variation: the prefix to the branch, then the variation to its
# leaf - the cursor standing two moves in does not shorten the line.
fakeBoard $game
set var [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
fakeCursorAt [lindex $var 1]
set before [fakeWhere]
set map [::review::currentLineMap]
checkEq "a variation: the prefix, then the variation to its leaf" [dict get $map plies] 6
checkEq "a variation: the moves" \
    [list [dict get $map moves 3] [dict get $map moves 4] \
        [dict get $map moves 5] [dict get $map moves 6]] {g1f3 c7c5 g1f3 d7d6}
checkEq "a variation: the position at the leaf" [dict get $map positions 6] \
    "position startpos moves e2e4 e7e5 g1f3 c7c5 g1f3 d7d6"
checkEq "a variation: every node past the branch is on the variation" \
    [list [llength [dict get [dict get $map nodes] 4 route]] \
        [llength [dict get [dict get $map nodes] 6 route]]] {1 1}
checkEq "a variation: the line kind" [dict get $map lineKind] variation
checkEq "a variation: the anchor is the variation's first move" [dict get $map anchors] {c7c5}
checkEq "a variation: the cursor's route" [dict get $map cursorRoute] {0}
checkEq "a variation: the cursor's index" [dict get $map cursorIndex] 5
checkEq "a variation: the ply is diagnostic, and the node carries it" \
    [dict get [dict get $map nodes] 5 ply] 5
checkEq "a variation: the cursor is untouched" [fakeWhere] $before

# A variation inside a variation: the route is outermost first and reaches
# through both levels to the innermost leaf.
fakeBoard $game
fakeVariation [fakeAtPly 3] {a7a6 b5a4}
set outer [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
set inner [fakeVariation [lindex $outer 2] {b7b6 b5c6}]
fakeCursorAt [lindex $inner 1]
set map [::review::currentLineMap]
checkEq "nested: both levels to the innermost leaf" [dict get $map plies] 8
checkEq "nested: the cursor is in both" [dict get $map cursorRoute] {1 0}
checkEq "nested: its index" [dict get $map cursorIndex] 8
checkEq "nested: both anchors, outermost first" [dict get $map anchors] {c7c5 b7b6}
checkEq "nested: the nested nodes carry both levels" \
    [list [dict get [dict get $map nodes] 7 route] \
        [dict get [dict get $map nodes] 8 route]] {{1 0} {1 0}}
checkEq "nested: the outer nodes carry one" [dict get [dict get $map nodes] 5 route] {1}
checkEq "nested: the moves" \
    [list [dict get $map moves 4] [dict get $map moves 7] [dict get $map moves 8]] \
    {c7c5 b7b6 b5c6}

# Each level's anchor is the variation's first move, and the walk refuses a
# sibling that has taken its number: entering on the number alone would label
# another line's move.
fakeBoard $game
set first [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
fakeVariation [fakeAtPly 3] {d7d5 e4d5 e5d4}
fakeCursorAt [lindex $first 1]
set map [::review::currentLineMap]
checkEq "the anchor is read at the branch, before entering" [dict get $map anchors] {c7c5}
fakeVariation [fakeAtPly 3] {b7b6 g1f3} 0
set ::calls {}
set ::seen {}
set r [::review::visitLine $map {4 5 6} \
    {apply {{node} { lappend ::seen [dict get $node index] }}}]
checkEq "a renumbered sibling is refused, not entered" [dict get $r restored] 0
checkEq "and the body never runs on the wrong line" $::seen {}
checkEq "and the board is left on the base ply" \
    [list [sc_pos location] [sc_var level]] {3 0}

# The route and the ply identify the line, not the move: an interior move
# replaced in place keeps both. The node's FEN is the position, and the walk
# must not run the body on the replacement.
fakeBoard $game
set var [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
fakeCursorAt [lindex $var 1]
set map [::review::currentLineMap]
fakeSet [lindex $var 1] fen "REPLACED"
set ::seen {}
set r [::review::visitLine $map {5} \
    {apply {{node} { lappend ::seen [dict get $node index] }}}]
checkEq "a changed position stops the walk" [dict get $r restored] 0
checkEq "and the body never runs on the replacement" $::seen {}
checkEq "and the board falls back to the base ply" \
    [list [sc_pos location] [sc_var level]] {3 0}

# Scid allows two sibling variations with the same first move. The first
# position and FEN are identical, so the next node is the first place the
# branch can be told apart; the walk must stop before the writer runs on the
# duplicate's first move.
fakeBoard $game
set first [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
fakeSet [lindex $first 0] fen "SAME-BRANCH"
fakeCursorAt [lindex $first 1]
set map [::review::currentLineMap]
set dup [fakeVariation [fakeAtPly 3] {c7c5 b7b6} 0]
fakeSet [lindex $dup 0] fen "SAME-BRANCH"
set ::seen {}
set r [::review::visitLine $map {4} \
    {apply {{node} { lappend ::seen [dict get $node index] }}}]
checkEq "a duplicate first move is not entered blindly" [dict get $r restored] 0
checkEq "and the first node is not written" $::seen {}
checkEq "and the board falls back to the base ply" \
    [list [sc_pos location] [sc_var level]] {3 0}

# The walk itself: one root-to-leaf pass, the body at each named node with the
# cursor on it, and the cursor back exactly. Every node's position is the map's
# own - the string the engine will be given.
fakeBoard $game
set outer [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
set inner [fakeVariation [lindex $outer 2] {b7b6 b5c6}]
fakeCursorAt [lindex $inner 0]
set map [::review::currentLineMap]
set before [fakeWhere]
set ::seen {}
set ::agree 1
# The body needs the map to compare positions against, and apply's body has no
# access to the harness's variables, so the map is passed in beside the node:
# visitLine appends the node to whatever command prefix it is given.
set mark [list apply {{map node} {
    set i [dict get $node index]
    lappend ::seen $i
    if {[sc_pos location] != [dict get $node ply]} { set ::agree 0 }
    if {[sc_pos fen] ne [dict get $node fen]} { set ::agree 0 }
    if {[sc_game UCI_currentPos] ne [dict get $map positions $i]} { set ::agree 0 }
}} $map]
set r [::review::visitLine $map {1 2 3 4 5 6 7 8} $mark]
checkEq "the walk visits every node in order" $::seen {1 2 3 4 5 6 7 8}
check "the cursor is on each node as the body runs" $::agree
checkEq "the walk puts the cursor back exactly" [dict get $r restored] 1
checkEq "and leaves it where the map found it" [fakeWhere] $before
# A subset of the line is walked without stopping short of it: the descent still
# goes to the leaf, only the body is selective.
set ::seen {}
set r [::review::visitLine $map {5} {apply {{node} { lappend ::seen [dict get $node index] }}}]
checkEq "a partial walk still reaches the node" $::seen {5}
checkEq "and restores the cursor" [dict get $r restored] 1

# What counts as reviewed: a verdict is the review's own label at the tail of
# the comment. A bare [%eval], the user's prose, a user NAG and a [Coach] line
# are notes, not verdicts, so the move is still judged.
fakeBoard $game
set var [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
fakeSet [lindex $var 0] comment {[%eval +0.30]}
fakeSet [lindex $var 1] comment {A quiet developing move.}
fakeSet [lindex $var 2] comment {[Coach] This keeps the tension.}
fakeSet [lindex $var 2] nags {?!}
fakeCursorAt [lindex $var 2]
set map [::review::currentLineMap]
checkEq "a bare \[%eval\] is not a verdict" \
    [dict get [dict get $map nodes] 4 hasVerdict] 0
checkEq "the user's prose is not a verdict" \
    [dict get [dict get $map nodes] 5 hasVerdict] 0
checkEq "a \[Coach\] line is not a verdict" \
    [dict get [dict get $map nodes] 6 hasVerdict] 0

# A verdict followed by the coach's prose is still the verdict: the coach block
# is a machine line, not the end of the comment. Without this, the old mark is
# never cleared beside the new verdict.
fakeSet [lindex $var 2] comment \
    "A note. \[blunder\] \[%eval -1.20\]\n\[Coach\] This keeps the tension."
fakeSet [lindex $var 2] nags {??}
set map [::review::currentLineMap]
checkEq "a verdict followed by coach prose is a verdict" \
    [dict get [dict get $map nodes] 6 hasVerdict] 1
checkEq "and its label is read" \
    [::review::labelOfComment [fakeGet [lindex $var 2] comment]] blunder
fakeSet [lindex $var 2] comment \
    "A note. \[mistake\] \[%eval -0.60\]\n\[Phase middlegame\] figures"
set map [::review::currentLineMap]
checkEq "a phase block after the verdict does not hide it" \
    [dict get [dict get $map nodes] 6 hasVerdict] 1
# Put the fixture back for the checks below.
fakeSet [lindex $var 2] comment {[Coach] This keeps the tension.}
fakeSet [lindex $var 2] nags {?!}
set map [::review::currentLineMap]

# The NAG is on the node - the stub is asked, not the map, because the map's
# nodes carry what a writer needs to read, not the whole position.
checkEq "the user's NAG is really on the node" [fakeGet [lindex $var 2] nags] {?!}
checkEq "a user NAG alone is not a verdict" \
    [dict get [dict get $map nodes] 6 hasVerdict] 0
checkEq "so the whole unlabelled line is judged" [dict get $map judged] {1 2 3 4 5 6}
checkEq "and there is no context to leave alone" [dict get $map context] {}
# A partial review: the labelled moves are context, the rest is the work.
fakeSet [fakeAtPly 1] comment "A good start. \[good\] \[%eval +0.00\]"
set map [::review::currentLineMap]
checkEq "a partly reviewed line judges only the gaps" [dict get $map judged] {2 3 4 5 6}
checkEq "and leaves the labelled move as context" [dict get $map context] {1}
# Every move labelled: the line is reviewed again rather than silently skipped.
foreach id [concat [list [fakeAtPly 1] [fakeAtPly 2] [fakeAtPly 3]] $var] {
    fakeSet $id comment {[good] [%eval +0.00]}
}
set map [::review::currentLineMap]
checkEq "a fully labelled line is judged whole, not silently skipped" \
    [dict get $map judged] {1 2 3 4 5 6}
checkEq "and has nothing left as context" [dict get $map context] {}

# The map is a read: the cursor is bit-identical after every build.
fakeBoard $game
set var [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
set inner [fakeVariation [lindex $var 2] {b7b6 b5c6}]
set exact 1
foreach id [list [fakeAtPly 0] [fakeAtPly 5] [lindex $var 0] [lindex $var 2] [lindex $inner 1]] {
    fakeCursorAt $id
    set before [fakeWhere]
    set map [::review::currentLineMap]
    if {[fakeWhere] ne $before} { set exact 0 }
    if {![dict exists $map cursorIndex]} { set exact 0 }
}
check "the cursor is bit-identical after every build" $exact

# A variation opened and never filled contributes no move, so it contributes no
# node: the line is the prefix, and the cursor is still inside it.
fakeBoard $game
set empty [fakeVariation [fakeAtPly 3] {}]
fakeCursorAt [lindex $empty 0]
set before [fakeWhere]
set map [::review::currentLineMap]
checkEq "an empty variation contributes no node" [dict get $map plies] 3
checkEq "and no anchor" [dict get $map anchors] {}
checkEq "and no variation route on the last node" \
    [dict get [dict get $map nodes] 3 route] {}
checkEq "the line is the prefix" [dict get $map lineKind] main
checkEq "and the cursor is still in the empty variation" [fakeWhere] $before

# A cursor at the variation's own start, before its first move, also records
# `moves 0` - but the variation is not empty. The first move, read at the branch,
# is what decides; the line includes the variation to its leaf.
fakeBoard $game
set var [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
rename ::review::cursorRestore ::review::cursorRestoreSaved
proc ::review::cursorRestore {state} { return 1 }
set startCursor [list loc 3 base 3 path {{0 0}} fen {}]
set map [::review::currentLineMap $startCursor]
rename ::review::cursorRestore {}
rename ::review::cursorRestoreSaved ::review::cursorRestore
checkEq "a variation start includes the variation" [dict get $map plies] 6
checkEq "and is a variation line" [dict get $map lineKind] variation
checkEq "with the variation's first move as the anchor" [dict get $map anchors] {c7c5}
checkEq "and the cursor index at its branch" [dict get $map cursorIndex] 3

# A null move is a ply, not a move to review. Its raw 0000 anchor keeps the
# route walkable, but the node carries no played move and is not part of the
# judged/context sets.
fakeBoard $game
set var [fakeVariation [fakeAtPly 3] {0000 g1f3 d7d6}]
fakeCursorAt [lindex $var 1]
set map [::review::currentLineMap]
checkEq "the null-move anchor is kept for the route" \
    [dict get [dict get $map nodes] 4 anchor] 0000
checkEq "but the node has no played move" [dict get $map moves 4] {}
check "and is not judged"     [expr {[lsearch -exact [dict get $map judged] 4] < 0}]
set ::seen {}
set r [::review::visitLine $map {5} \
    {apply {{node} { lappend ::seen [dict get $node index] }}}]
checkEq "the walk still enters the null-move variation" [dict get $r restored] 1
checkEq "and reaches the real move" $::seen {5}

# An interior null move is skipped the same way when the line is otherwise
# labelled: it must not leave the line permanently "unreviewed".
fakeBoard $game
set var [fakeVariation [fakeAtPly 3] {c7c5 0000 d7d6}]
fakeCursorAt [lindex $var 2]
foreach id [concat [list [fakeAtPly 1] [fakeAtPly 2] [fakeAtPly 3]] \
        [list [lindex $var 0] [lindex $var 2]]] {
    fakeSet $id comment {[good] [%eval +0.00]}
}
set map [::review::currentLineMap]
check "the interior null move is not judged" \
    [expr {[lsearch -exact [dict get $map judged] 5] < 0}]
check "and the labelled real moves are" \
    [expr {[lsearch -exact [dict get $map judged] 6] >= 0}]

# The node-local marks: D on the move before the node, and the previous
# verdict's marks off the node itself - both placed by route, so a variation
# node is written and its same-ply main-line move is not.
fakeBoard $game
set var [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
fakeCursorAt [lindex $var 2]
set map [::review::currentLineMap]
set before [fakeWhere]
checkEq "a diagram is marked on the move before the node" [::review::setDiagramAt $map 6 1] 1
checkEq "the diagram is on the variation's node" [fakeGet [lindex $var 1] nags] {D}
checkEq "and not on the main-line move of the same ply" [fakeGet [fakeAtPly 5] nags] {}
checkEq "with the cursor left where it was" [fakeWhere] $before
# A move before that is down to its last mark refuses the diagram, and the
# refusal is recorded: a missing D nobody is told about is the defect.
fakeSet [lindex $var 1] nags {! ? !! ?? !? ?! N}
checkEq "a diagram the full move before cannot take is reported" [::review::setDiagramAt $map 6 1] 0
checkEq "and the refusal is recorded" [set ::review::atRefused] 1
fakeSet [lindex $var 1] nags {D}
checkEq "index 1 has no move before it" [::review::setDiagramAt $map 1 1] 0
checkEq "and the diagram can be taken off again" [::review::setDiagramAt $map 6 0] 1

# A second review of the same game must find the diagram it wrote last time.
# sc_pos getNags spells it "$201" (game_printNag: a plain PGN may only write the
# six move marks), so only the decode in ::review::nags keeps it from reading as
# absent - which is what appended a second D on every pass.
checkEq "the diagram is placed again" [::review::setDiagramAt $map 6 1] 1
set ::fakeCur [lindex $var 1]
checkEq "the read-back is the real spelling" [join [sc_pos getNags]] {$201}
checkEq "and the review layer decodes it" [::review::nags] {D}
checkEq "so a second pass places no second diagram" [::review::setDiagramAt $map 6 1] 0
checkEq "the move carries exactly one" [fakeGet [lindex $var 1] nags] {D}
checkEq "and nothing was refused" [set ::review::atRefused] 0
checkEq "and it comes off the same way" [::review::setDiagramAt $map 6 0] 1

# The stub's model is the native one: a mark of a class replaces the mark of
# that class on a full move, and only a symbol with no class is refused.
set keepCur $::fakeCur
set keepNags [fakeGet [fakeAtPly 5] nags]
fakeSet [fakeAtPly 5] nags {! N D ~ $146 $148 $149}
set ::fakeCur [fakeAtPly 5]
checkEq "a move mark replaces the move mark on a full move" [sc_pos addNag "?"] 1
set after [fakeGet [fakeAtPly 5] nags]
check "it replaced the class and appended nothing" \
    [expr {[lsearch -exact $after ?] >= 0 && [lsearch -exact $after !] < 0
        && [llength $after] == 7}] $after
checkEq "a symbol with no class has no slot left" [sc_pos addNag {$158}] 0
set ::fakeCur $keepCur
fakeSet [fakeAtPly 5] nags $keepNags
checkEq "leaving nothing" [fakeGet [lindex $var 1] nags] {}

# clearMarksAt is gone: nothing is cleared wholesale on a re-review, only a
# conflicting mark is replaced when replace_marks is on. The verdict word in a
# comment is still read to tell a labelled node from an unlabelled one.

puts "writing one node"

# The writer addressed by index. It writes what ::review::writeMove writes for a
# main-line ply - the comment, the variations - plus the marks the driver keeps
# beside them, on the node the map names. The move played at the index is the
# map's own `uci`: reading it off the game's main line would answer about
# another line at the same ply, which is the bug the card exists for.

::review::reset
::review::setValue var_lines 1

# A verdict on a variation node, and the main-line move at the same ply left
# byte-identical.
fakeBoard {e2e4 e7e5 g1f3 b8c6 f1b5 a7a6}
set var [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
fakeCursorAt [lindex $var 1]
set map [::review::currentLineMap]
checkEq "the node at index 5 is the variation's second move" [dict get $map moves 5] g1f3
set mainComment [fakeGet [fakeAtPly 5] comment]
set before [fakeWhere]
checkEq "a verdict on a node succeeds" [::review::writeNode $map 5 blunder -120 {}] {}
check "and lands on the variation node" \
    [string match {*\[blunder\]*} [fakeGet [lindex $var 1] comment]]
check "with the evaluation beside it" \
    [string match {*\[%eval -1.20\]*} [fakeGet [lindex $var 1] comment]]
checkEq "the main-line move at the same ply keeps its comment" \
    [fakeGet [fakeAtPly 5] comment] $mainComment
checkEq "and the cursor is where it was found" [fakeWhere] $before

# A re-run replaces in place: one verdict, one [%eval], one colour span. The
# reader's prose and a [Coach] line survive - the review's own strip keeps them,
# and ::reviewcoach::strip is not the strip a verdict replacement uses.
set node [lindex $var 1]
set old [::commentcolors::wrapReview {[blunder] [%eval -1.20]}]
fakeSet $node comment "My note. \[Coach\] This keeps the tension. $old"
checkEq "a re-run at the same node succeeds" [::review::writeNode $map 5 mistake -60 {}] {}
set c [fakeGet $node comment]
checkEq "one verdict" \
    [llength [regexp -all -inline {\[(?:best|excellent|good|inaccuracy|mistake|blunder|brilliant|great|miss)\]} $c]] 1
checkEq "one evaluation" [llength [regexp -all -inline {\[%eval [^\]]*\]} $c]] 1
checkEq "one colour span" [llength [regexp -all -inline {<span style=} $c]] 1
check "the new verdict is the one in the comment" [string match {*\[mistake\]*} $c]
check "the reader's prose survives" [string match {*My note.*} $c]
check "and the coach line" [string match {*\[Coach\] This keeps the tension.*} $c]
checkEq "the cursor is where it was found" [fakeWhere] $before

# The alternatives branch from the position BEFORE the node - index-1 - never
# from the main line at the same ply. The played move's own line and a first
# move already there are not inserted; the line that is left is marked with the
# engine's name on its own first move.
fakeBoard {e2e4 e7e5 g1f3 b8c6 f1b5 a7a6}
::review::setValue var_lines 2
set var [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
set prior [fakeVariation [lindex $var 1] {b7b6 g8f6}]
fakeSet [lindex $prior 0] comment {Stockfish [%eval +9.99]}
fakeCursorAt [lindex $var 2]
set map [::review::currentLineMap]
set before [fakeWhere]
set ::calls {}
checkEq "a node with alternatives is written" \
    [::review::writeNode $map 6 blunder -120 {{-120 d7d6} {-200 b7b6} {-260 d7d5}} Stockfish] {}
check "the played move's own line is not inserted" \
    [expr {[lsearch -exact $::calls {add d7d6}] < 0}] $::calls
check "a first move already there is not inserted again" \
    [expr {[lsearch -exact $::calls {add b7b6}] < 0}] $::calls
checkEq "but the review's line already there takes the new score" \
    [fakeGet [lindex $prior 0] comment] {Stockfish [%eval +2.00]}
check "the line that is left is inserted" \
    [expr {[lsearch -exact $::calls {add d7d5}] >= 0}] $::calls
checkEq "one variation is created" [llength [lsearch -all $::calls {var create}]] 1
set vars [fakeGet [lindex $var 1] vars]
set firsts {}
foreach v $vars { lappend firsts [fakeGet $v uci] }
checkEq "at index-1, beside the line the reader is in" $firsts {b7b6 d7d5}
checkEq "and not at the branch point on the main line" \
    [llength [fakeGet [fakeAtPly 3] vars]] 1
set newVar [lindex $vars 1]
# The line's score is the mover's (Black's, before index 6): -2.60 for Black is
# +2.60 in the White-view [%eval] every other comment carries.
checkEq "the new variation is marked with the engine and its score" \
    [fakeGet $newVar comment] {Stockfish [%eval +2.60]}
checkEq "the cursor is where it was found" [fakeWhere] $before

# A refresh that fails inside the variation it entered still steps back out:
# the next line branches from the same position, not from inside that line.
fakeBoard {e2e4 e7e5 g1f3 b8c6 f1b5 a7a6}
set var [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
set prior [fakeVariation [lindex $var 1] {b7b6 g8f6}]
fakeSet [lindex $prior 0] comment {Stockfish [%eval +9.99]}
fakeCursorAt [lindex $var 2]
set map [::review::currentLineMap]
rename ::review::markVariation ::review::markVariationReal
set ::markFails 1
proc ::review::markVariation {args} {
    if {$::markFails} { set ::markFails 0 ; error "setComment refused" }
    ::review::markVariationReal {*}$args
}
::review::writeNode $map 6 blunder -120 {{-120 d7d6} {-200 b7b6} {-260 d7d5}} Stockfish
rename ::review::markVariation {}
rename ::review::markVariationReal ::review::markVariation
set firsts {}
foreach v [fakeGet [lindex $var 1] vars] { lappend firsts [fakeGet $v uci] }
checkEq "a failed refresh leaves the next line beside it, at index-1" $firsts {b7b6 d7d5}
checkEq "and nothing is inserted inside the refreshed line" \
    [llength [fakeGet [lindex $prior 0] vars]] 0

# A line the game refuses part-way is not a variation: it is deleted whole, so
# nothing is left behind, and the refusal is reported.
fakeBoard {e2e4 e7e5 g1f3 b8c6 f1b5 a7a6}
set var [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
fakeCursorAt [lindex $var 2]
set map [::review::currentLineMap]
namespace eval ::ucifmt {
    proc sc_move_add {moves} {
        lappend ::calls [list add $moves]
        fakeAddMove $moves
        if {$moves eq "d7d5"} { return 1 }
        return 0
    }
}
set ::calls {}
set why [::review::writeNode $map 6 blunder -120 {{-260 d7d5}} Stockfish]
check "a refused line is reported" [expr {$why ne ""}]
check "and names the move that was rejected" [string match {*d7d5*} $why]
check "the half-written variation is deleted, not left behind" \
    [expr {[lsearch -exact $::calls {var delete}] >= 0}] $::calls
checkEq "nothing is left at index-1" [fakeGet [lindex $var 1] vars] {}
check "the verdict comment still landed" \
    [string match {*\[blunder\]*} [fakeGet [lindex $var 2] comment]]
namespace eval ::ucifmt {
    proc sc_move_add {moves} {
        lappend ::calls [list add $moves]
        fakeAddMove $moves
        return 0
    }
}

# The first move has no predecessor to hang D on: the mark is written on the
# node and nowhere else.
::review::reset
fakeBoard {e2e4 e7e5 g1f3}
set var [fakeVariation [fakeAtPly 2] {c7c5}]
fakeCursorAt [lindex $var 0]
set map [::review::currentLineMap]
checkEq "a first move is written" [::review::writeNode $map 1 blunder -120 {}] {}
checkEq "and carries its label's NAG" [fakeGet [fakeAtPly 1] nags] {?? =+}
checkEq "with no diagram on the start position" [fakeGet [fakeAtPly 0] nags] {}

# The marks on a node: the NAG the label implies, the assessment from the same
# score, and the diagram on the move BEFORE - where the mistake was played -
# never on the main-line move of the same ply.
::review::reset
fakeBoard {e2e4 e7e5 g1f3 b8c6 f1b5 a7a6}
set var [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
fakeCursorAt [lindex $var 2]
set map [::review::currentLineMap]
set before [fakeWhere]
checkEq "a labelled node is written" [::review::writeNode $map 6 blunder -120 {}] {}
checkEq "the label's NAG is on the node" [fakeGet [lindex $var 2] nags] {?? =+}
checkEq "the diagram is on the move before" [fakeGet [lindex $var 1] nags] {D}
checkEq "not on the main-line move of the same ply" [fakeGet [fakeAtPly 5] nags] {}
checkEq "and the cursor is where it was found" [fakeWhere] $before
# A move that already carries the same mark keeps it (no conflict), and the
# word box does not touch the mark: with Brilliant off the comment carries the
# fallback word and the move still carries !!.
fakeSet [lindex $var 0] nags {!}
set map [::review::currentLineMap]
::review::writeNode $map 4 great 20 {}
checkEq "a mark the review also writes is left in place" [fakeGet [lindex $var 0] nags] {!}
fakeSet [lindex $var 1] nags {}
::review::setValue write_brilliant 0
set map [::review::currentLineMap]
::review::writeNode $map 5 brilliant 30 {}
checkEq "with the word box off the move mark is still written" \
    [fakeGet [lindex $var 1] nags] {!!}
check "and the word falls back to the chain's next box" \
    [string match {*\[best\] \[%eval +0.30\]*} [fakeGet [lindex $var 1] comment]] \
    [fakeGet [lindex $var 1] comment]
::review::setValue write_brilliant 1
# With the diagram switch off the verdict is written without a diagram: the mark
# belongs to the whole-game layer that ::reviewdriver gates, not to the verdict.
::review::setValue diagram 0
set map [::review::currentLineMap]
::review::writeNode $map 5 mistake -60 {}
checkEq "the diagram switch off writes no diagram" \
    [lsearch -exact [fakeGet [lindex $var 0] nags] D] -1
::review::setValue diagram 1

# The write order is one helper's. ::review::applyMarks decides the whole set
# before it writes anything and then applies it most important first: the
# diagram, the move mark, the assessment, the exercise. The writers pass in the
# acts that are mechanism (where D goes, how the cursor comes back, who writes
# the exercise) and read back the reasons.
namespace eval ::ord {
    proc diagram {} { lappend ::calls {ord diagram} ; return 1 }
    proc check {} { return 1 }
    proc onMove {} { lappend ::calls {ord onMove} ; return }
    proc exercise {} { lappend ::calls {ord exercise} ; return }
}
# Only the mark writes and the three ordered acts, so an unrelated navigation
# call between them cannot hide a re-ordering.
proc markOrder {} {
    set out {}
    foreach c $::calls {
        if {[lindex $c 0] eq "ord" || [lindex $c 0] eq "nag"} { lappend out $c }
    }
    return $out
}

::review::reset
fakeBoard {e2e4 e7e5 g1f3 b8c6}
fakeCursorAt [fakeAtPly 4]
set ::calls {}
set reasons [::review::applyMarks blunder -120 1 -where "ply 4" \
    -diagram ::ord::diagram -diagramCheck ::ord::check \
    -onMove ::ord::onMove -exercise ::ord::exercise]
checkEq "the diagram is placed first, then the mark, then the assessment, then the exercise" \
    [markOrder] {{ord diagram} {ord onMove} {nag add ??} {nag add =+} {ord exercise}}
checkEq "the mark and the assessment are on the move" \
    [fakeGet [fakeAtPly 4] nags] {?? =+}
checkEq "nothing was refused" $reasons {}
# The diagram was already checked by the caller's own command; a check that
# answers 0 is the read-back saying the mark did not fit.
namespace eval ::ord {
    proc check {} { return 0 }
}
set reasons [::review::applyMarks blunder -120 1 -where "ply 4" \
    -diagram ::ord::diagram -diagramCheck ::ord::check]
checkEq "a diagram that did not fit is a warning, not an error" \
    [lindex $reasons 0] {ply 4: no room for the diagram mark}
namespace eval ::ord {
    proc check {} { return 1 }
}
# The move before is down to its last slot: the diagram has it, so the
# assessment steps aside and says why.
::review::reset
fakeBoard {e2e4 e7e5 g1f3 b8c6}
fakeCursorAt [fakeAtPly 4]
set ::calls {}
set reasons [::review::applyMarks blunder -120 1 -where "ply 4" -reserve 1 \
    -diagram ::ord::diagram -diagramCheck ::ord::check -onMove ::ord::onMove]
checkEq "the reserved diagram keeps its place" \
    [markOrder] {{ord diagram} {ord onMove} {nag add ??}}
checkEq "and the assessment is the mark that stepped aside" \
    [lindex $reasons 0] {ply 4: the diagram took the last mark, =+ left out}
# A mark the user put on the move is replaced by default (replace_marks on):
# AddNag replaces the first move mark in place, and the review's ?? takes its
# place beside the assessment.
::review::reset
fakeBoard {e2e4 e7e5 g1f3 b8c6}
fakeCursorAt [fakeAtPly 4]
fakeSet [fakeAtPly 4] nags {!?}
set ::calls {}
set reasons [::review::applyMarks blunder -120 1 -where "ply 4" \
    -diagram ::ord::diagram -diagramCheck ::ord::check -onMove ::ord::onMove]
checkEq "a conflicting mark is replaced by default" [markOrder] \
    {{ord diagram} {ord onMove} {nag add ??} {nag add =+}}
checkEq "and the mark is the review's" [fakeGet [fakeAtPly 4] nags] {?? =+}
checkEq "with nothing to report" $reasons {}
# With the option off the existing mark is left alone and nothing is written
# for the move mark; the assessment is still written.
::review::reset
fakeBoard {e2e4 e7e5 g1f3 b8c6}
fakeCursorAt [fakeAtPly 4]
fakeSet [fakeAtPly 4] nags {!?}
::review::setValue replace_marks 0
set ::calls {}
set reasons [::review::applyMarks blunder -120 1 -where "ply 4" \
    -diagram ::ord::diagram -diagramCheck ::ord::check -onMove ::ord::onMove]
checkEq "a mark the user put there is not replaced with the option off" \
    [markOrder] {{ord diagram} {ord onMove} {nag add =+}}
checkEq "and the existing mark is kept beside the assessment" \
    [fakeGet [fakeAtPly 4] nags] {!? =+}
checkEq "with nothing to report" $reasons {}
::review::reset
# The same symbol already there is no conflict: nothing to do, either way.
fakeBoard {e2e4 e7e5 g1f3 b8c6}
fakeCursorAt [fakeAtPly 4]
fakeSet [fakeAtPly 4] nags {??}
::review::setValue replace_marks 0
set ::calls {}
set reasons [::review::applyMarks blunder -120 0 -where "ply 4" \
    -onMove ::ord::onMove]
checkEq "the same mark is already there and nothing is added for it" \
    [fakeGet [fakeAtPly 4] nags] {?? =+}
checkEq "with nothing to report" $reasons {}
# An assessment already on the move: replaced with the option on, kept with it
# off, and the same symbol is no conflict.
::review::reset
fakeBoard {e2e4 e7e5 g1f3 b8c6}
fakeCursorAt [fakeAtPly 4]
fakeSet [fakeAtPly 4] nags {+-}
::review::applyMarks blunder -120 0 -where "ply 4" -onMove ::ord::onMove
checkEq "a conflicting assessment is replaced by default" \
    [fakeGet [fakeAtPly 4] nags] {?? =+}
::review::reset
fakeBoard {e2e4 e7e5 g1f3 b8c6}
fakeCursorAt [fakeAtPly 4]
fakeSet [fakeAtPly 4] nags {+-}
::review::setValue replace_marks 0
set reasons [::review::applyMarks blunder -120 0 -where "ply 4" \
    -onMove ::ord::onMove]
checkEq "an assessment already there is kept with the option off" \
    [fakeGet [fakeAtPly 4] nags] {+- ??}
checkEq "the move mark alone was written, and the kept assessment is the reason" \
    $reasons {{ply 4: the existing +- assessment kept, =+ left out}}
# No symbol of that kind: written regardless of the option.
::review::reset
fakeBoard {e2e4 e7e5 g1f3 b8c6}
fakeCursorAt [fakeAtPly 4]
::review::setValue replace_marks 0
::review::applyMarks blunder -120 0 -where "ply 4" -onMove ::ord::onMove
checkEq "with nothing of that kind on the move both are written" \
    [fakeGet [fakeAtPly 4] nags] {?? =+}
# The ambiguous symbols "~" (unclear) and "~=" (unclear, level) are position
# assessments of the same kind: with the option off one already on the move is
# kept and nothing is written for the assessment; with it on the review's band
# replaces it rather than sitting beside it.
foreach amb {"~" "~="} {
    ::review::reset
    fakeBoard {e2e4 e7e5 g1f3 b8c6}
    fakeCursorAt [fakeAtPly 4]
    fakeSet [fakeAtPly 4] nags [list $amb]
    ::review::setValue replace_marks 0
    set reasons [::review::applyMarks blunder -120 0 -where "ply 4" \
        -onMove ::ord::onMove]
    checkEq "$amb already there is kept with the option off" \
        [fakeGet [fakeAtPly 4] nags] [list $amb ??]
    checkEq "and the kept assessment is the reason" $reasons \
        [list "ply 4: the existing $amb assessment kept, =+ left out"]
    ::review::reset
    fakeBoard {e2e4 e7e5 g1f3 b8c6}
    fakeCursorAt [fakeAtPly 4]
    fakeSet [fakeAtPly 4] nags [list $amb]
    set reasons [::review::applyMarks blunder -120 0 -where "ply 4" \
        -onMove ::ord::onMove]
    checkEq "$amb is replaced by the band's symbol with the option on" \
        [fakeGet [fakeAtPly 4] nags] {?? =+}
    checkEq "with nothing to report" $reasons {}
}
::review::reset

# A variation of the game's first move: the position before index 1 is the root,
# which no index of the map addresses and the walk never visits.
::review::reset
::review::setValue var_lines 1
fakeBoard {e2e4 e7e5}
set var [fakeVariation [fakeAtPly 0] {d2d4 d7d5}]
fakeCursorAt [lindex $var 0]
set map [::review::currentLineMap]
checkEq "a root variation line" [list [dict get $map plies] [dict get $map anchors]] {2 d2d4}
set ::calls {}
checkEq "its first node is written" [::review::writeNode $map 1 blunder -120 {{-120 c2c4}} Stockfish] {}
check "the alternative is inserted at the root" \
    [expr {[lsearch -exact $::calls {add c2c4}] >= 0}] $::calls
checkEq "beside the line the reader is in" [llength [fakeGet [fakeAtPly 0] vars]] 2

# An index that is not on the line is refused, and nothing is written.
fakeBoard $game
set var [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
fakeCursorAt [lindex $var 1]
set map [::review::currentLineMap]
set before [fakeWhere]
checkEq "an index past the line is refused" \
    [::review::writeNode $map 9 blunder -120 {}] {index 9 is not on this line}
checkEq "leaving the cursor where it was" [fakeWhere] $before

# A line that no longer matches the map - a sibling inserted at the branch
# renumbers the variation the map was built from - is refused before anything is
# written on the wrong node.
fakeBoard $game
set first [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
fakeCursorAt [lindex $first 1]
set map [::review::currentLineMap]
fakeVariation [fakeAtPly 3] {b7b6 g1f3} 0
set why [::review::writeNode $map 5 blunder -120 {}]
check "a renumbered line is refused" [expr {$why ne ""}]
checkEq "and nothing is written on the variation it left" \
    [fakeGet [lindex $first 1] comment] {}
checkEq "nor on the main-line move of the same ply" [fakeGet [fakeAtPly 5] nags] {}
checkEq "the board is left on the base ply" [list [sc_pos location] [sc_var level]] {3 0}

puts "\nsaved settings"
# Review Settings is an ordinary preference: the values are option variables, and
# the working copy starts from them. This is what a restart looks like. Lines,
# depth and the time cap are not among them any more - a file that still carries
# those three keys is read for the settings the review does have and the rest is
# ignored, so an upgrade does not resurrect a second copy of the preset's numbers.
::review::reset
set ::reviewopt(depth) 25
set ::reviewopt(mpv) 2
set ::reviewopt(movetime) 900
set ::reviewopt(var_lines) 2
set ::review::S [dict create]
checkEq "a saved variation count is the one in force" [::review::get var_lines] 2
check "a saved depth is not a review setting any more" \
    [expr {[catch {::review::get depth}] == 1}]
check "nor a saved mpv" [expr {[catch {::review::get mpv}] == 1}]
check "nor a saved cap" [expr {[catch {::review::get movetime}] == 1}]
checkEq "the settings that were never saved keep their default" \
    [::review::get var_cp] 0
::review::setValue var_lines 3
checkEq "a change is written where the options file reads it" $::reviewopt(var_lines) 3
::review::setValue var_lines 9
checkEq "and a refused change is not written" $::reviewopt(var_lines) 3
# A hand-edited options file must not decide how the pass searches.
set ::reviewopt(var_lines) 40
set ::review::S [dict create]
checkEq "a saved variation count above the ceiling is lowered to it" \
    [::review::get var_lines] 5
set ::reviewopt(var_lines) -2
set ::review::S [dict create]
checkEq "and a negative one is raised to zero" [::review::get var_lines] 0
set ::reviewopt(var_lines) nonsense
set ::review::S [dict create]
checkEq "a value that is not a number is ignored" [::review::get var_lines] 1
set ::reviewopt(move_comment_wait) 2
set ::reviewopt(diagram) 3
set ::review::S [dict create]
checkEq "a flag saved above 1 is on, not invalid" [::review::get move_comment_wait] 1
checkEq "and the diagram switch is normalised too" [::review::get diagram] 1
checkEq "and the setter accepts what was loaded" \
    [::review::setValue move_comment_wait [::review::get move_comment_wait]] ""
set ::reviewopt(skip_book) -4
set ::review::S [dict create]
checkEq "a negative flag is on as well" [::review::get skip_book] 1
checkEq "the diagram switch refuses anything but 0 or 1" \
    [::review::setValue diagram 2] "diagram is 0 or 1"
# The coach switch is a flag like the other two, and one a user may turn on.
checkEq "the coach can be turned on" [::review::setValue coach 1] ""
checkEq "and is remembered" [::review::get coach] 1
checkEq "the coach switch refuses anything but 0 or 1" \
    [::review::setValue coach 2] "coach is 0 or 1"
checkEq "and keeps the value it had" [::review::get coach] 1
checkEq "the coach can be turned off again" [::review::setValue coach 0] ""
set ::reviewopt(coach) 3
set ::review::S [dict create]
checkEq "a coach flag saved above 1 is on, not invalid" [::review::get coach] 1
set ::review::S [dict create]
array unset ::reviewopt
::review::reset

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
