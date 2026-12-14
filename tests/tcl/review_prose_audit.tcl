#!/usr/bin/env tclsh
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_prose_audit.tcl -- the prose audit reads a review the way a player does.
#
#   tclsh tests/tcl/review_prose_audit.tcl
#
# The coach's prose is written by a model, so no harness can make it write a
# move number. What a harness can pin is the checker that reads the prose
# afterwards: the sentences the owner actually caught (a move named by its
# piece and squares, a bare SAN, an engine line written as the game), the
# sentences that are right and must stay quiet, and the PGN reading the checker
# needs so it can be pointed at a stored review. The checker itself is
# scripts/review_prose_audit.tcl, and it is an audit, not a gate: this pins its
# judgement, not the model's output.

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
source [file join $root scripts review_prose_audit.tcl]

# An Italian, as the moves a review would be reading: the game's own line, and
# what a reader has on the scoresheet.
set main [::proseaudit::mainline {1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7}]

puts "\nthe game the prose is read against"
checkEq "ten plies, the movetext's own moves" [llength $main] 10
checkEq "numbered from the movetext, not the tokens" [lindex $main 0] e4
checkEq "a pawn capture keeps its SAN" [lindex $main 1] e5
checkEq "and the last move is the one the game reached" [lindex $main end] Be7

# The PGN the review stores the prose in: comments, a nested variation and the
# tags are all around the moves and none of them is a move. A variation is a
# line the game did not play, so its moves must not shift the ply numbering.
set pgn {[Event "Audit fixture"]
[Result "1-0"]
[ECO "C60"]

1. e4 {[%eval 0.20] A comment.} e5 2. Nf3 (2. Bc4 Nf6 (2... Nxe4 3. Qe2) 3. d3) Nc6
3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7 1-0}
set fromPgn [::proseaudit::mainline $pgn]
checkEq "a stored PGN reads to the same line" $fromPgn $main
check "the result is not a move" \
    [expr {[lsearch -exact $fromPgn 1-0] < 0 && [lsearch -exact $fromPgn 0-1] < 0}]
check "a variation's moves stay out of the main line" \
    [expr {[lsearch -exact $fromPgn Bc4] < 0 && [lsearch -exact $fromPgn d3] < 0}]
check "and so do a nested variation's" \
    [expr {[lsearch -exact $fromPgn Qe2] < 0}]
checkEq "the comments come back as the prose they are" \
    [::proseaudit::comments $pgn] {{[%eval 0.20] A comment.}}

# A full stop inside an annotation is not a sentence end: splitting there cut
# "17.Kd1" in half and every later sentence offset with it.
set spans [::proseaudit::sentences {The move 17.Kd1 was forced. Black replied 17...Bg5, and the game went on.}]
checkEq "two sentences, split where a sentence ends" [llength $spans] 2
checkEq "and the annotation stays whole" \
    [string trim [string range {The move 17.Kd1 was forced. Black replied 17...Bg5, and the game went on.} {*}[lindex $spans 0]]] \
    "The move 17.Kd1 was forced."

puts "\nthe defects the owner read, and the audit sees"
# The three forms from the 2026-12-05 review, word for word: a move named by
# its piece and the square it took, a bare SAN, and a bishop "following" that
# the game never played.
set bad {The bishop grabbing the b4 pawn left the centre to Black. After Nxc4 White's attack died. Black follows with the bishop to g5.}
set found [::proseaudit::findings $bad $main]
set reasons {}
foreach f $found { lappend reasons [dict get $f reason] }
check "a move named by its piece and squares is a finding" \
    [expr {[lsearch -exact $reasons described] >= 0}] $reasons
check "a bare SAN is a finding" [expr {[lsearch -exact $reasons unnumbered] >= 0}] $reasons
check "and there are three of them, one per sentence" [llength $found] $found
check "the bishop the game never moved is one of them" \
    [expr {[string first "bishop to g5" [dict get [lindex $found 2] detail]] >= 0 \
        || [string first "bishop to g5" [dict get [lindex $found end] detail]] >= 0}] $found

# An engine line written as the game: the number is right, the move is not the
# game's and nothing marks it conditional.
set notPlayed {The game turned on 5...Nxe4, which cost Black a pawn.}
set np [::proseaudit::findings $notPlayed $main]
checkEq "a numbered move the game did not play is a finding" \
    [llength $np] 1
checkEq "and it is named as the game's move" \
    [expr {[llength $np] ? [dict get [lindex $np 0] reason] : "none"}] not-played

# The same move, marked as the hypothetical it is: no finding. The wording is
# the prose's own, which is why the check is a set of markers and not a phrase.
set ci 0
foreach conditional [list \
    {Black could have played 5...Nxe4, which wins a pawn.} \
    {If Black had played 5...Nxe4, the game would have gone differently.} \
    {Black should have played 5...Nxe4, and the pawn falls.} \
    {Black played 5...Nc6 instead of 5...Nxe4, and the pawn fell.}] {
    incr ci
    set c [::proseaudit::findings $conditional $main]
    check "a conditional statement of a line is not a finding ($ci)" \
        [expr {![llength $c]}] "$conditional -> $c"
}

# A move the game played, written the way the rules ask: no finding, however
# often it appears.
set played {The game turned on 5...Be7, and 5...Be7 kept the king's cover.}
checkEq "a move the game played is not a finding" \
    [::proseaudit::findings $played $main] {}

# A fact about a piece on a square is not a move reference: the audit may not
# cry wolf at "the punishment attacks the queen on d5", which is what FACTS
# says and what the prose is allowed to repeat.
checkEq "a piece standing on a square is not a move" \
    [::proseaudit::findings {The punishment attacks the queen on d5.} $main] {}

# With no game there is no rule 2, and rule 1 still holds: the audit is useful
# on a block of prose handed over without its scoresheet.
set noGame [::proseaudit::findings {After Nxc4 White's attack died. 5...Nxe4 was never played.} {}]
set noGameReasons {}
foreach f $noGame { lappend noGameReasons [dict get $f reason] }
check "without a game the bare SAN is still a finding" \
    [expr {[lsearch -exact $noGameReasons unnumbered] >= 0}] $noGameReasons
check "and the unplayed move is not judged, because nothing says what was played" \
    [expr {[lsearch -exact $noGameReasons not-played] < 0}] $noGameReasons

# A clean passage - what the rules ask for - is silent, which is the only way
# an audit stays readable.
set clean {The game turned on 5...Be7. White's 6.Re1 met 6...b5, and 7.Bb3 left the bishop on its best diagonal.}
checkEq "a paragraph written to the rules raises nothing" \
    [::proseaudit::findings $clean $main] {}
checkEq "and its report is empty" [::proseaudit::report $clean $main] ""

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
