#!/usr/bin/env tclsh
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_prose_audit.tcl -- read a review's prose and name the moves it gets
# wrong.
#
#   tclsh scripts/review_prose_audit.tcl game.pgn
#   tclsh scripts/review_prose_audit.tcl --moves "1. e4 e5 2. Nf3 Nc6" note.txt
#   tclsh scripts/review_prose_audit.tcl --moves "1. e4 e5" --prose note.txt
#
# The coach's prose is written by a model, so the defects it was caught making
# are not assertion failures: no test can make a model write a move number. What
# a test CAN do is read the prose afterwards and apply the rules the prompt
# states. This is that reader, and it is an audit, not a gate: it reports, it
# never rewrites, and it is not on any write path.
#
# Two rules, the two that are mechanical:
#
#   1. Every move the prose names carries its number, in annotation form
#      ("17.Kd1", "25...O-O-O"). A move named without one - a bare SAN, or a
#      piece and the squares it moved between - leaves a reader unable to find
#      it on the scoresheet.
#   2. A move the game did not play is stated as hypothetical ("could have
#      played", "if Black had played", "would have been"). A numbered reference
#      that is not the game's move at that ply, in a sentence that marks nothing
#      conditional, is a line presented as the game.
#
# What it cannot see: how deep into a line a sentence reached (a PV is not in
# the prose), and whether a sentence's chess is *right*. Both need the FACTS the
# question was sent with, and a reviewer.

namespace eval ::proseaudit {
    # A sentence that carries any of these is writing about a move that was not
    # played, which is what rule 2 asks for. The list is the shape, not a
    # phrase list for the model to copy: the prompt tells it to state the fact
    # in its own words, and this recognises the kinds of wording that do.
    variable CONDITIONAL {
        "could have" "would have" "should have" "might have"
        "had played" "had been played" "instead"
    }
}

# A reference that carries its number: 17.Kd1, 25...O-O-O, 9...a6, 30...e8=Q.
variable ::proseaudit::MOVEREF {([0-9]+)(\.\.\.|\.)(O-O-O|O-O|0-0-0|0-0|[KQRBN][a-h]?[1-8]?x?[a-h][1-8](?:=[QRBN])?|[a-h]x[a-h][1-8](?:=[QRBN])?)[+#!?]*}

# A SAN a reader is expected to place: a piece move, a pawn capture, or a
# castle. A bare pawn push ("e4") is deliberately not here - in prose that token
# is a square far more often than it is a move, and a checker that cries wolf is
# a checker nobody reads.
variable ::proseaudit::BARE {\m(?:[KQRBN][a-h]?[1-8]?x?[a-h][1-8]|[a-h]x[a-h][1-8](?:=[QRBN])?|O-O-O|O-O)[+#!?]*\M}

# A move described as a piece and its squares instead of by its annotation:
# "the bishop grabbing the b4 pawn", "White's queen going to d3", "Black
# follows with the bishop to g5". The verb is what makes it a move rather than a
# piece standing somewhere ("the punishment attacks the queen on d5" is a fact
# about a square, and stays quiet).
variable ::proseaudit::DESCRIBED {(\m(?:king|queen|rook|bishop|knight|pawn)\M)[^.!?]{0,60}\m(?:to|from|onto|into|takes?|took|taking|grabs?|grabbing|captures?|capturing|moves?|moving|goes|going|went|comes|coming|came)\M[^.!?]{0,30}\m[a-h][1-8]\M}

# The SAN without the notation that says nothing about WHICH move it is.
proc ::proseaudit::bare {token} {
    regsub {[+#!?]+$} $token "" t
    return $t
}

# The main line of a PGN as SAN, in ply order: comments, variations (nested),
# tags and move numbers all come out. A variation is not the game, so a move
# that only appears inside one is not a move the game played.
#
# Scanned with `string first` rather than one regexp per construct: a regexp
# that matches up to a closing brace has to name that brace in a character
# class, and inside a braced Tcl word that brace ends the word before the
# pattern is ever compiled.
proc ::proseaudit::stripComments {text} {
    set out ""
    set pos 0
    while {[set a [string first "\{" $text $pos]] >= 0} {
        append out [string range $text $pos [expr {$a - 1}]] " "
        set b [string first "\}" $text $a]
        if {$b < 0} { set pos [string length $text] ; break }
        set pos [expr {$b + 1}]
    }
    append out [string range $text $pos end]
    return $out
}

proc ::proseaudit::stripVariations {text} {
    # Innermost first: "( ( ) )" needs the inner one gone before the outer one
    # can end. A bounded loop, so a file that never closes does not spin here.
    for {set guard 0} {$guard < 200} {incr guard} {
        set a -1
        for {set i 0} {$i < [string length $text]} {incr i} {
            set c [string index $text $i]
            if {$c eq "("} { set a $i ; continue }
            if {$c eq ")" && $a >= 0} {
                set text [string replace $text $a $i " "]
                set a -1
                break
            }
        }
        if {$a < 0 && $i >= [string length $text]} break
    }
    return $text
}

proc ::proseaudit::mainline {pgn} {
    set t [stripComments $pgn]
    set t [stripVariations $t]
    # Tags are not moves.
    regsub -all {\[[^\]]*\]} $t " " t
    set out {}
    foreach tok [regexp -all -inline {\S+} $t] {
        # A move number, with or without a move glued to it.
        if {[regexp {^([0-9]+)(\.\.\.|\.)(.*)$} $tok -> n dots rest]} {
            set tok [string trim $rest]
            if {$tok eq ""} { continue }
        }
        if {[regexp {^(1-0|0-1|1/2-1/2|\*)$} $tok]} { continue }
        if {[regexp {^\$[0-9]+$} $tok]} { continue }
        # Castling is written both ways in the wild.
        regsub {^0-0-0} $tok "O-O-O" tok
        regsub {^0-0} $tok "O-O" tok
        lappend out $tok
    }
    return $out
}

# The sentences of a paragraph. A full stop inside an annotation ("17.Kd1") is
# followed by a digit and is not a sentence end, which is why this is not a
# regexp on [.!?] alone.
proc ::proseaudit::sentences {text} {
    set out {}
    set start 0
    set n [string length $text]
    for {set i 0} {$i < $n} {incr i} {
        set c [string index $text $i]
        if {[string first $c ".!?"] < 0} continue
        # Consume a run of terminators ("?!", "..."), then require whitespace or
        # the end of the text.
        set j $i
        while {$j < $n && [string first [string index $text $j] ".!?"] >= 0} { incr j }
        if {$j >= $n || [string is space [string index $text $j]]} {
            lappend out [list $start [expr {$j - 1}]]
            set start $j
        }
        set i $j
    }
    if {$start < $n} { lappend out [list $start [expr {$n - 1}] ] }
    return $out
}

proc ::proseaudit::sentenceAt {spans offset} {
    set last ""
    foreach s $spans {
        lassign $s a b
        if {$offset >= $a && $offset <= $b} { return $s }
        if {$offset > $b} { set last $s }
    }
    if {$last ne ""} { return $last }
    return [list $offset $offset]
}

proc ::proseaudit::conditional {sentence} {
    variable CONDITIONAL
    set s [string tolower $sentence]
    foreach marker $CONDITIONAL {
        if {[string first $marker $s] >= 0} { return 1 }
    }
    return 0
}

# The findings for one block of prose against one game. Each finding is a dict:
# reason (unnumbered | described | not-played), text (the sentence), detail (the
# token or the move the game played instead). `mainline` may be empty, in which
# case rule 2 cannot be applied and rule 1 still is.
proc ::proseaudit::findings {prose mainline} {
    variable MOVEREF
    variable BARE
    variable DESCRIBED
    set out {}
    set spans [sentences $prose]

    # Rule 1a: a SAN that no number precedes. The number, when there is one,
    # sits immediately in front with nothing between: "17.Kd1", "25...O-O-O".
    set pos 0
    while {[regexp -start $pos -indices $BARE $prose m]} {
        lassign $m a b
        set pos [expr {$b + 1}]
        set before [string range $prose [expr {max(0, $a - 8)}] [expr {$a - 1}]]
        if {[regexp {[0-9]+(\.\.\.|\.)$} $before]} continue
        lassign [sentenceAt $spans $a] sa sb
        lappend out [dict create reason unnumbered \
            text [string trim [string range $prose $sa $sb]] \
            detail [string range $prose $a $b]]
    }

    # Rule 1b: a move described as a piece and its squares.
    set pos 0
    while {[regexp -start $pos -indices $DESCRIBED $prose m]} {
        lassign $m a b
        set pos [expr {$b + 1}]
        lassign [sentenceAt $spans $a] sa sb
        lappend out [dict create reason described \
            text [string trim [string range $prose $sa $sb]] \
            detail [string range $prose $a $b]]
    }

    # Rule 2: a numbered move that is not the game's move at that ply, in a
    # sentence that marks nothing conditional.
    if {[llength $mainline]} {
        set pos 0
        while {[regexp -start $pos -indices $MOVEREF $prose m]} {
            lassign $m ma mb
            set whole [string range $prose $ma $mb]
            set pos [expr {$mb + 1}]
            if {![regexp {^([0-9]+)(\.\.\.|\.)(.*)$} $whole -> num dots rest]} continue
            set san [bare $rest]
            set ply [expr {$dots eq "..." ? $num * 2 : $num * 2 - 1}]
            if {$ply < 1 || $ply > [llength $mainline]} continue
            set played [bare [lindex $mainline [expr {$ply - 1}]]]
            if {$san eq $played} continue
            lassign [sentenceAt $spans $ma] sa sb
            set sentence [string trim [string range $prose $sa $sb]]
            if {[conditional $sentence]} continue
            lappend out [dict create reason not-played text $sentence \
                detail "$whole is not the game's move here (ply $ply is $played)"]
        }
    }
    return $out
}

proc ::proseaudit::report {prose mainline} {
    set out {}
    set n 0
    foreach f [findings $prose $mainline] {
        incr n
        lappend out [format {%d. %s: "%s"} $n [dict get $f reason] [dict get $f text]]
        lappend out [format {   %s} [dict get $f detail]]
    }
    return [join $out "\n"]
}

# Every comment body in a PGN, in order: the prose a review wrote into the game.
proc ::proseaudit::comments {pgn} {
    set out {}
    set pos 0
    while {[set a [string first "\{" $pgn $pos]] >= 0} {
        set b [string first "\}" $pgn $a]
        if {$b < 0} break
        set text [string trim [string range $pgn [expr {$a + 1}] [expr {$b - 1}]]]
        if {$text ne ""} { lappend out $text }
        set pos [expr {$b + 1}]
    }
    return $out
}

proc ::proseaudit::usage {} {
    puts stderr "usage: review_prose_audit.tcl \[--moves MOVETEXT\] \[--prose FILE\] \[game.pgn\]"
    exit 2
}

proc ::proseaudit::main {argv} {
    set moves ""
    set proseFile ""
    set pgnFile ""
    set i 0
    while {$i < [llength $argv]} {
        set a [lindex $argv $i]
        switch -- $a {
            --moves { incr i ; set moves [lindex $argv $i] }
            --prose { incr i ; set proseFile [lindex $argv $i] }
            --help  { usage }
            default { set pgnFile $a }
        }
        incr i
    }
    set texts {}
    if {$pgnFile ne ""} {
        set f [open $pgnFile r]
        fconfigure $f -encoding utf-8 -translation auto
        set pgn [read $f]
        close $f
        if {$moves eq ""} { set moves $pgn }
        set texts [comments $pgn]
    } elseif {$proseFile ne ""} {
        set f [open $proseFile r]
        fconfigure $f -encoding utf-8 -translation auto
        lappend texts [read $f]
        close $f
    } else {
        usage
    }
    if {$moves eq ""} {
        puts stderr "no moves: rule 2 needs the game, so pass --moves or a PGN"
        exit 2
    }
    set line [mainline $moves]
    set total 0
    foreach text $texts {
        set found [findings $text $line]
        incr total [llength $found]
        foreach f $found {
            puts [format {%s: "%s"} [dict get $f reason] [dict get $f text]]
            puts [format {   %s} [dict get $f detail]]
        }
    }
    if {$total == 0} {
        puts "no findings: every move named carries its number, and no move the game did not play is stated as one."
        exit 0
    }
    puts [format {%d finding%s} $total [expr {$total == 1 ? "" : "s"}]]
    exit 1
}

if {[info exists ::argv0] && [file normalize $::argv0] eq [file normalize [info script]]} {
    ::proseaudit::main $argv
}
