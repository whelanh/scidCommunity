#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# tree_columns_app.tcl -- the Tree window over the real sc_tree stats.
#
#   xvfb-run -a ./scidCommunity tests/tcl/tree_columns_app.tcl
#
# tests/tcl/tree_columns.tcl checks the column arithmetic on recorded rows.
# This one checks it against the columns the built binary's sc_tree stats
# prints today, in the real window. It builds a MEMORY base from a small
# synthetic PGN written at run time and opens its Tree window:
#
#   * at 1 and 4 plies from the start, where the window shows the move column
#     compacted (#607): the rows are the compacted sc_tree stats rows, ECO is
#     over the ECO codes, the score colour lands on the scores, the graph
#     (which reads the raw rows) still finds the moves, and File > Copy copies
#     the text shown;
#   * at 4 plies from rn6/1PP5/7k/8/7K/8/1pp5/RN6 w, where one move string,
#     "bxa8=Q bxa1=Q cxb8=Q cxb1=Q", is 27 characters and pushes its row two
#     columns right: that row's score is still the one coloured, the graph
#     still shows its whole move string and its score, and in the window the
#     row lines up with the others.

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
cd $root
if {[catch {source -encoding utf-8 [file join $root tcl start.tcl]} err]} {
    puts "FAIL sourcing tcl/start.tcl -- $err"
    puts "\n0 checks, 1 failures"
    exit 1
}
update idletasks

# ---------------------------------------------------------- the database --
set promoFen "rn6/1PP5/7k/8/7K/8/1pp5/RN6 w - - 0 1"
# {fen moves count result}; "" is the standard start position. Every game is
# rated, or the window leaves its row uncoloured.
set games [list \
    "" {e4 e5 Nf3 Nc6} 20 1-0 \
    "" {e4 d5 exd5 Qxd5} 10 1-0 \
    "" {d4 d5 c4 e6} 20 0-1 \
    "" {c4 e5} 6 1/2-1/2 \
    "" {Nf3 d5} 4 1/2-1/2 \
    $promoFen {bxa8=Q bxa1=Q cxb8=Q cxb1=Q} 20 1-0 \
    $promoFen {Kg4 Kg6 Kf4 Kf6} 16 0-1]
set fh [file tempfile pgn tree_columns.pgn]
set n 0
foreach {fen moves count result} $games {
    for {set k 0} {$k < $count} {incr k} {
        incr n
        set text ""
        set i 0
        foreach m $moves {
            if {$i % 2 == 0} { append text "[expr {$i / 2 + 1}]. " }
            append text "$m "
            incr i
        }
        puts $fh "\[Event \"Synthetic\"\]\n\[Round \"$n\"\]\n\[White \"W\"\]\n\[Black \"B\"\]"
        puts $fh "\[Result \"$result\"\]\n\[WhiteElo \"2200\"\]\n\[BlackElo \"2100\"\]"
        if {$fen ne ""} { puts $fh "\[SetUp \"1\"\]\n\[FEN \"$fen\"\]" }
        puts $fh "\n$text$result\n"
    }
}
close $fh
set base [sc_base create MEMORY tree_columns]
sc_base import $base $pgn
file delete $pgn
sc_base switch $base
checkEq "the base holds the games" [sc_base numGames $base] $n

# ------------------------------------------------------------ the window --
# Refreshes the tree of the current position at $plies; returns the text
# widget, the lines it shows and the raw sc_tree stats lines.
proc showTree {plies} {
    global base tree
    set tree(movedepth$base) $plies
    sc_filter search $base tree board
    ::tree::dorefresh $base
    update
    set w .treeWin$base.f.tl
    set shown [split [string trimright [$w get 1.0 end] "\n"] "\n"]
    return [list $w $shown [set ::tree::treeData$base]]
}

# The coloured ranges of the text widget, as {line text} pairs.
proc coloured {w} {
    set out {}
    foreach tag {greenfg redfg} {
        foreach {a b} [$w tag ranges $tag] {
            lappend out [list [lindex [split $a .] 0] [$w get $a $b]]
        }
    }
    return [lsort -integer -index 0 $out]
}

# The graph's x labels: "move (score%)\ngames: freq%" each.
proc graphLabels {} {
    global base
    if {[catch {::tree::graph $base 1; update} err]} { return [list error $err] }
    set labels [lmap l [::utils::graph::cget tree$base -xlabels] {lindex $l 1}]
    destroy .treeGraph$base
    return $labels
}

sc_game new
::tree::make $base
update
check "the Tree window opens" [winfo exists .treeWin$base.f.tl]

foreach plies {1 4} {
    puts "\n$plies ply from the start"
    lassign [showTree $plies] w shown raw
    lassign [::tree::compactLines $raw] want shift
    check "sc_tree stats printed move rows" [expr {[llength $raw] > 4}] "[llength $raw] lines"
    check "the move column was compacted" [expr {$shift > 0}] "shift $shift"
    checkEq "the window shows the compacted lines" $shown [lrange $want 0 end-1]
    checkEq "the title is narrower by the shift" \
        [string length [lindex $shown 0]] [expr {[string length [lindex $raw 0]] - $shift}]
    set eco [string first ECO [lindex $shown 0]]
    set row [lindex $shown 1]
    checkEq "ECO is over the ECO codes" \
        [list [string index $row [expr {$eco - 1}]] [regexp {^[A-E]\d\d} [string range $row $eco end]]] \
        [list " " 1]
    set hits [coloured $w]
    check "some scores are coloured" [expr {[llength $hits] >= 2}] "hits: $hits"
    set bad [lsearch -all -inline -not -regexp [lmap h $hits {lindex $h 1}] {^\s*\d+[.,]\d%$}]
    checkEq "every coloured range is a score" $bad {}
    set labels [graphLabels]
    set moves [lmap l $labels {lindex [split $l " "] 0}]
    check "the graph finds the moves" [expr {"e4" in $moves && "d4" in $moves}] \
        "labels: $labels"
    clipboard clear
    ::tree::menuCopyToSelection $base
    checkEq "Copy copies the text shown" \
        [string trimright [clipboard get] "\n"] [join $shown "\n"]
}

puts "\na move string of 27 characters"
sc_game startBoard $promoFen
lassign [showTree 4] w shown raw
set longRow [lsearch -inline $raw "*bxa8=Q bxa1=Q cxb8=Q cxb1=Q*"]
checkEq "sc_tree stats pushes that row 2 right" [string first ":" $longRow 4] 45
set hits [coloured $w]
set lineNo [expr {[lsearch $shown "*bxa8=Q bxa1=Q*"] + 1}]
checkEq "its score is the one coloured" \
    [lsearch -inline -index 0 -integer $hits $lineNo] [list $lineNo " 100.0%"]
set bad [lsearch -all -inline -not -regexp [lmap h $hits {lindex $h 1}] {^\s*\d+[.,]\d%$}]
checkEq "every coloured range is a score" $bad {}
set labels [graphLabels]
check "the graph shows the whole move string and its score" \
    [expr {"bxa8=Q bxa1=Q cxb8=Q cxb1=Q (100%)\n20: 56%" in $labels}] "labels: $labels"
set colons [lsort -unique [lmap l [lrange $shown 1 2] {string first ":" $l 4}]]
checkEq "in the window the long row lines up with the other" [llength $colons] 1
checkEq "  and the title's ECO with both" [string first ECO [lindex $shown 0]] \
    [expr {[lindex $colons 0] - 13}]

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
