#!/usr/bin/env tclsh
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# tree_columns.tcl -- the columns of the Tree window's rows.
#
#   tclsh tests/tcl/tree_columns.tcl
#
# The Tree window shows the text sc_tree stats prints, one row per move:
#
#   "%2u: %-25s %-5s %7u:%3d.%1d%%" then score, Elo, perf, avLen, year,
#   draws and win (src/tkscid.cpp sc_tree_stats)
#
# and reads values back from fixed columns of it: ::tree::getLineValues for
# the score colour, the colour range itself and the graph. A move string
# longer than 25 characters, a three-digit row number or an eight-digit game
# count pushes the rest of a row right; ::tree::rowShift
# (tcl/windows/tree_columns.tcl) says by how much.
#
# For display, ::tree::compactLines narrows the 25-character move column to
# the longest move string (#607). The checks below make sure that only blanks
# go, that ECO stays under ECO in every catalogue's title, that no title loses
# a letter or has two words joined, that the parsed fields are where
# ::tree::rowShift says in the compacted rows, and that a row pushed right
# lines up with the others.
#
# These checks feed them rows recorded from a real
# sc_tree stats run (1 and 4 plies, a 300-game synthetic base) and rows built
# here with the C++ format for the cases a small base does not produce.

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
source [file join $root tcl windows tree_columns.tcl]
# tree.tcl only defines procs at load time, so tclsh can source it.
source [file join $root tcl windows tree.tcl]
source [file join $root tests tcl lang_registry.tcl]

# --------------------------------------------------------------- fixtures --
# Recorded from sc_tree stats (english title, scid.eco loaded) on a synthetic
# 300-game base; the rule line is 104 underscores. The title is the english
# one from before it said "Move": a label wider than the 1-ply moves.
set title    {    Move(s)                   ECO       Frequency    Score  AvElo Perf avLen AvYear %Draws     %Win}
set rule     [string repeat _ 104]
set total    {TOTAL:                                  300:100.0%   51.6%  2208  2222     2  2007   30%      33.00%}
set ply1 {
{ 1: e4                        B00a      162: 54.0%   50.6%  2220  2202     3  2009   29%      35.80%}
{ 2: d4                        A40a       65: 21.6%   56.9%  2189  2274     3  2005   33%      40.00%}
{ 3: c4                        A10        20:  6.6%   65.0%  2230  2381     2  2004   40%      45.00%}
{ 4: b3                        A01        19:  6.3%   42.1%  2125  2098     2  2008   31%      26.31%}
{ 5: Nf3                       A04        18:  6.0%   50.0%  2192  2307     2  2010   11%      44.44%}
{ 6: f4                        A02        16:  5.3%   37.5%  2141  2053     3  2005   37%      18.75%}
}
set ply4 {
{ 1: e4 e5 Nf3 Nc6             C44a       65: 21.6%   66.1%  2233  2259     3  2010   33%      49.23%}
{ 2: d4 d5 c4 e6               D30a       30: 10.0%   66.6%  2166  2382     3  2008   33%      50.00%}
{ 3: e4 c5 Nf3 d6              B50a       30: 10.0%   26.6%  2214  2081     4  2006   33%      10.00%}
{ 9: f4 e5 fxe5 d6             A02        16:  5.3%   37.5%  2141  2053     3  2005   37%      18.75%}
{10: d4 Nf6 c4 e6              E00a       15:  5.0%   46.6%  2204  2199     3  2004   40%      26.66%}
{12: e4 d5 exd5 Qxd5           B01b       12:  4.0%   62.5%  2176  2379     3  2012   25%      50.00%}
{14: e4 e5 f4 exf4             C33        10:  3.3%   50.0%  2253  2230     3  2008   20%      40.00%}
}

# A move row as sc_tree_stats prints it: freq and score in tenths of a
# percent, win in hundredths; a 0 Elo, perf, avLen or year is left blank.
proc row {n move eco games freq {score 500} {elo 2200} {perf 2210} {len 3} {year 2010} {draws 30} {win 3500}} {
    set r [format "%2u: %-25s %-5s %7u:%3d.%1d%%" $n $move $eco $games \
        [expr {$freq / 10}] [expr {$freq % 10}]]
    append r [format "  %3d.%1d%%" [expr {$score / 10}] [expr {$score % 10}]]
    foreach v [list $elo $perf $len $year] {
        if {$v == 0} { append r "      " } else { append r [format "  %4d" $v] }
    }
    append r [format "  %3d%%" $draws]
    append r [format "     %3d.%02d%%" [expr {$win / 100}] [expr {$win % 100}]]
    return $r
}

# ------------------------------------------------------- getLineValues --
puts "::tree::getLineValues"
checkEq "the format here is the format sc_tree printed" \
    [row 1 e4 B00a 162 540 506 2220 2202 3 2009 29 3580] [lindex $ply1 0]
checkEq "a 1-ply row: games, freq, score, Elo, perf, avLen, win" \
    [::tree::getLineValues [lindex $ply1 0]] {162 54.0 50.6 2220 2202 3 35.80}
checkEq "a 4-ply row" \
    [::tree::getLineValues [lindex $ply4 5]] {12 4.0 62.5 2176 2379 3 50.00}
checkEq "an average length of three digits" \
    [::tree::getLineValues [row 1 e4 B00a 50 500 520 2300 2310 104 2001 25 1200]] \
    {50 50.0 52.0 2300 2310 104 12.00}
checkEq "no average length reads as 0" \
    [::tree::getLineValues [row 1 e4 B00a 50 500 520 2300 2310 0 2001 25 1200]] \
    {50 50.0 52.0 2300 2310 0 12.00}
# Without an Elo or a perf the row is not coloured, as before.
checkEq "no Elo: not parsed" [::tree::getLineValues [row 1 e4 B00a 50 500 520 0 0]] {}
checkEq "no perf (under 10 rated games): not parsed" \
    [::tree::getLineValues [row 1 e4 B00a 50 500 520 2300 0]] {}

# ---------------------------------------------------- rows pushed right --
puts "\nrows pushed right"
# 27 characters, from the position rn6/1PP5/7k/8/7K/8/1pp5/RN6 w at 4 plies.
set long [row 1 "bxa8=Q bxa1=Q cxb8=Q cxb1=Q" "" 20 555 1000 2250 2400 4 2010 0 10000]
set row100 [row 100 "d4" A40a 10 25 400 2150 2100 3 2005 20 1000]
# From row 1000 on the row number's colon is at column 4, where the games
# colon used to be looked for from: the whole tree came back uncompacted.
set row1000 [row 1000 "d4 d5 c4" D06a 10 25 400 2150 2100 3 2005 20 1000]
set big [row 1 "e4" B00a 12345678 540 506 2220 2202 3 2009 29 3580]
checkEq "a recorded row is not pushed" [::tree::rowShift [lindex $ply4 5]] 0
checkEq "a 27-character move string pushes its row 2 right" [::tree::rowShift $long] 2
checkEq "row 100 is pushed 1 right" [::tree::rowShift $row100] 1
checkEq "row 1000 is pushed 2 right" [::tree::rowShift $row1000] 2
checkEq "eight-digit games push the rest 1 right" [::tree::rowShift $big] 1
foreach line [list $title $rule $total "" "Error: the file is not open."] {
    checkEq "not a move row: '[string range $line 0 11]'" [::tree::rowShift $line] ""
}
checkEq "getLineValues reads a row pushed right by its move string" \
    [::tree::getLineValues $long] {20 55.5 100.0 2250 2400 4 100.00}
checkEq "getLineValues reads row 100" \
    [::tree::getLineValues $row100] {10 2.5 40.0 2150 2100 3 10.00}
checkEq "getLineValues reads row 1000"     [::tree::getLineValues $row1000] {10 2.5 40.0 2150 2100 3 10.00}
checkEq "getLineValues reads eight-digit games" \
    [::tree::getLineValues $big] {12345678 54.0 50.6 2220 2202 3 35.80}
checkEq "getLineValues does not read the title" [::tree::getLineValues $title] {}
# The score colour range of displayLines and the graph's score, from the row's
# own columns.
set o [::tree::rowShift $long]
checkEq "the colour range of a pushed row is its score" \
    [string range $long [expr {51 + $o}] [expr {57 + $o}]] " 100.0%"
checkEq "the graph's move of a pushed row is the whole move string" \
    [string trim [string range $long 4 [expr {28 + $o}]]] "bxa8=Q bxa1=Q cxb8=Q cxb1=Q"
checkEq "the graph's games of a pushed row" \
    [string trim [string range $long [expr {35 + $o}] [expr {42 + $o}]]] 20
set o [::tree::rowShift $big]
checkEq "the graph's games of an eight-digit count" \
    [string trim [string range $big [expr {35 + $o}] [expr {42 + $o}]]] 12345678

# ------------------------------------------------------------ compaction --
# The lines displayLines receives: title, rows, rule, totals, and the empty
# string after the last "\n".
proc treeLines {title rows} {
    return [list $title {*}$rows $::rule $::total ""]
}

# The title row of every catalogue, read the way the program defines it.
proc titleRows {} {
    set out {}
    foreach pair [languageCatalogues $::root] {
        lassign $pair letter file
        set fh [open [file join $::root tcl lang $file] r]
        fconfigure $fh -encoding utf-8
        set text [read $fh]
        close $fh
        if {[regexp "translate $letter TreeTitleRow\\s*(?:\\\\\\n\\s*)?\\{(\[^\\n\]*)\\}" $text -> t]} {
            dict set out [file rootname $file] $t
        }
    }
    return $out
}

# The colon of the games column: the first after the row number's.
proc gamesColon {line} {
    return [string first ":" $line [expr {[string first ":" $line] + 1}]]
}

# The fields the window reads from a row, at the columns ::tree::rowShift
# gives: getLineValues's games, freq, score, Elo, perf, avLen and win, the
# colour range of displayLines, the graph's games, freq and score, and the
# move string.
proc fields {line} {
    set o [::tree::rowShift $line]
    set f {}
    foreach {a b} {35 43  44 49  51 56  58 63  64 69  70 75  51 57  52 57} {
        lappend f [string trim [string range $line [expr {$a + $o}] [expr {$b + $o}]]]
    }
    lappend f [string range $line end-8 end]
    lappend f [string trim [string range $line 4 [expr {28 + $o}]]]
    return $f
}

# A non-row line with the blanks put back: removed at 29 - shift, or the
# inserted ones taken out again.
proc restore {line shift} {
    set pad [expr {[regexp {^_+$} $line] ? "_" : " "}]
    set at [expr {29 - $shift}]
    if {$shift == 0 || [string length $line] <= min($at, 29)} { return $line }
    if {$shift > 0} {
        return "[string range $line 0 [expr {$at - 1}]][string repeat $pad $shift][string range $line $at end]"
    }
    set i [string first [string repeat $pad [expr {-$shift}]] $line 29]
    return [string replace $line $i [expr {$i - $shift - 1}]]
}

# Every line: only blanks moved, same words, parsed fields unchanged, rows
# lined up. Returns {compactedLines shift}.
proc checkLines {label raw} {
    lassign [::tree::compactLines $raw] out shift
    checkEq "$label: one line out per line in" [llength $out] [llength $raw]
    set blanks 1
    set words 1
    set same 1
    set lined 1
    set bad ""
    foreach r $raw o $out {
        if {[::tree::rowShift $r] eq ""} {
            if {[restore $o $shift] ne $r} { set blanks 0; set bad "'$o'" }
        } else {
            if {[fields $r] ne [fields $o]} { set same 0; set bad "[fields $r] / [fields $o]" }
            # The colon of the games column, less what the games take over 7.
            set colon [gamesColon $o]
            regexp {(\d*):$} [string range $o 0 $colon] -> digits
            set colon [expr {$colon - max(0, [string length $digits] - 7)}]
            if {$colon != 43 - $shift} { set lined 0; set bad "'$o'" }
        }
        if {![regexp {^_+$} $r]
            && [regexp -all -inline {\S+} $r] ne [regexp -all -inline {\S+} $o]} {
            set words 0; set bad "'$r' -> '$o'"
        }
    }
    check "$label: other lines only lose (or gain) blanks" $blanks $bad
    check "$label: every line keeps its words" $words $bad
    check "$label: the parsed fields read the same values" $same $bad
    check "$label: the games colons line up" $lined $bad
    return [list $out $shift]
}

puts "\ncompaction at 1 ply, english title"
lassign [checkLines "1 ply" [treeLines $title $ply1]] out shift
# The title's "Move(s)" ends at column 10: the column keeps columns 4-10.
checkEq "the move column loses 18 blanks" $shift 18
checkEq "the title keeps its first label" [string range [lindex $out 0] 0 10] "    Move(s)"
checkEq "ECO starts at column 12 in the title" [string first ECO [lindex $out 0]] 12
checkEq "a row reads move, then ECO" [lindex $out 1] \
    { 1: e4      B00a      162: 54.0%   50.6%  2220  2202     3  2009   29%      35.80%}
checkEq "the rule line is shorter by the same amount" \
    [string length [lindex $out 7]] [expr {104 - 18}]
checkEq "the totals' games are under the rows' games" \
    [string first ":" [lindex $out 8] 6] [string first ":" [lindex $out 1] 4]
checkEq "rowShift of a compacted row" [::tree::rowShift [lindex $out 1]] -18
checkEq "getLineValues reads a compacted row as the raw one" \
    [::tree::getLineValues [lindex $out 1]] [::tree::getLineValues [lindex $ply1 0]]
set o [::tree::rowShift [lindex $out 1]]
checkEq "the colour range of a compacted row is its score" \
    [string range [lindex $out 1] [expr {51 + $o}] [expr {57 + $o}]] "  50.6%"

puts "\ncompaction at 4 plies, english title"
lassign [checkLines "4 plies" [treeLines $title $ply4]] out shift
# The longest move string, "e4 d5 exd5 Qxd5", is 15 characters: columns 4-18,
# then two blanks.
checkEq "the move column loses 8 blanks" $shift 8
checkEq "ECO starts at column 22 in the title" [string first ECO [lindex $out 0]] 22
checkEq "... and in the longest row" [string range [lindex $out 6] 19 25] "   B01b"

puts "\nthe title row of every catalogue"
set titles [titleRows]
check "every catalogue has a title row" \
    [expr {[dict size $titles] == [llength [languageCatalogues $root]]}] \
    "[dict size $titles] titles"
foreach {lang want1} {english 20 hungary 20 nederlan 20 czech 20 bulgarian 20} {
    set t [dict get $titles $lang]
    lassign [::tree::compactLines [treeLines $t $ply1]] out shift
    checkEq "$lang: 1 ply loses $want1" $shift $want1
    checkEq "$lang: ECO over the ECO codes" [string first ECO [lindex $out 0]] [expr {30 - $shift}]
    checkEq "$lang: the title is as long as before less the shift" \
        [string length [lindex $out 0]] [expr {[string length $t] - $shift}]
}
checkEq "hungarian is 105 characters" [string length [dict get $titles hungary]] 105
checkEq "czech is 97 characters" [string length [dict get $titles czech]] 97
set long27 [row 3 "bxa8=Q bxa1=Q cxb8=Q cxb1=Q" "" 20 555 1000 2250 2400 4 2010 0 10000]
set kept 1
set eco 1
set bad ""
dict for {lang t} $titles {
    foreach case {1 4 long} rows [list $ply1 $ply4 [list {*}$ply4 $long27]] {
        lassign [::tree::compactLines [treeLines $t $rows]] out shift
        foreach r [treeLines $t $rows] o $out {
            if {([::tree::rowShift $r] eq "" && [restore $o $shift] ne $r)
                || (![regexp {^_+$} $r]
                    && [regexp -all -inline {\S+} $r] ne [regexp -all -inline {\S+} $o])} {
                set kept 0
                append bad " $lang/$case"
            }
        }
        # A title padded to the columns stays over them.
        if {[string first ECO $t] == 30 && [string first ECO [lindex $out 0]] != 30 - $shift} {
            set eco 0
            append bad " $lang/$case/eco"
        }
    }
}
check "no catalogue's title loses a letter or has two words joined" $kept $bad
check "a title with ECO at column 30 keeps it over the ECO codes" $eco $bad
# Single-spaced titles have words across the move column: nothing to remove.
foreach lang {korean swahili} {
    lassign [::tree::compactLines [treeLines [dict get $titles $lang] $ply1]] out shift
    checkEq "$lang (single-spaced title): nothing removed" $shift 0
}

# A title padded one blank short: ECO on column 29, right after the blanks
# that go. One blank stays, so "Move(s)" and "ECO" are not joined.
set short "    Move(s)[string repeat { } 18][string range $title 30 end]"
lassign [checkLines "a title with ECO on column 29" [treeLines $short $ply1]] out shift
checkEq "  one blank stays between its labels" [string range [lindex $out 0] 0 14] "    Move(s) ECO"

puts "\ncompaction of rows the small base does not produce"
lassign [checkLines "a 27-character move string" [treeLines $title [list {*}$ply4 $long27]]] out shift
checkEq "  the move column grows by 2" $shift -2
checkEq "  ECO moves right by 2 in the title" [string first ECO [lindex $out 0]] 32
checkEq "  the long row keeps its move string whole" \
    [string trim [string range [lindex $out end-3] 4 30]] "bxa8=Q bxa1=Q cxb8=Q cxb1=Q"
checkEq "  the rule line grows by 2" [string length [lindex $out end-2]] 106
set long31 [row 3 "exf8=Q+ exf1=Q+ gxh8=Q+ gxh1=Q+" "" 20 555]
lassign [checkLines "a 31-character move string at 1-ply widths" \
    [treeLines $title [list {*}$ply1 $long31]]] out shift
checkEq "  the move column grows by 6" $shift -6

set hidden [row 1 "---" "" 162 540]
lassign [checkLines "training hides the moves" [treeLines $title [list $hidden]]] out shift
checkEq "  '---' compacts like a move" $shift 18

set rows100 [list [row 99 "e4" B00a 20 50] $row100]
lassign [checkLines "row 100" [treeLines $title $rows100]] out shift
checkEq "  row 100 lines up with row 99" \
    [gamesColon [lindex $out 2]] [gamesColon [lindex $out 1]]
set rows1000 [list [row 999 "e4 e5 Nf3" C40a 20 50] $row1000]
lassign [checkLines "row 1000" [treeLines $title $rows1000]] out shift
checkEq "  row 1000 still compacts" [expr {$shift > 0}] 1
checkEq "  row 1000 lines up with row 999"     [gamesColon [lindex $out 2]] [gamesColon [lindex $out 1]]
lassign [checkLines "eight-digit games" [treeLines $title [list $big [lindex $ply1 1]]]] out shift
checkEq "  the eight-digit row still compacts" $shift 18

foreach {label raw} [list \
        "an empty tree (title only)" [list $title] \
        "an error message" [list "Error: the file is not open."] \
        "no lines" {}] {
    lassign [::tree::compactLines $raw] out shift
    checkEq "$label: nothing removed" $shift 0
    checkEq "$label: returned as given" $out $raw
}

# ------------------------------------------------------------ mask columns --
# tb_empty fills the marker columns of a row without a marker: it has to let
# the tree's background through, at the size of the theme's ::icon::tb_empty.
puts "\nmask marker columns"
set fh [open [file join $root img buttons tb_empty.gif] rb]
set gif [read $fh]
close $fh
binary scan $gif @6ss width height
checkEq "tb_empty.gif is 16x16" [list $width $height] {16 16}
# The graphic control extension (21 f9 04) with its transparent flag set.
set at [string first "\x21\xf9\x04" $gif]
set flags 0
if {$at >= 0} { binary scan $gif @[expr {$at + 3}]c flags }
check "tb_empty.gif has a transparent colour" [expr {$flags & 1}]

# The "white" every move gets by default paints nothing; a marker the user
# picked, "White" included, is painted.
checkEq "the default mask colour has no background" \
    [::tree::mask::shownColor $::tree::mask::defaultColor] ""
foreach color {White green} {
    checkEq "the $color marker keeps its background" \
        [::tree::mask::shownColor $color] $color
}
# displayLines needs Tk: check that both its colour cells go through shownColor.
checkEq "both colour cells use shownColor" \
    [regexp -all {\-background \[::tree::mask::shownColor} [info body ::tree::displayLines]] 2

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
