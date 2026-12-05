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
# (tcl/windows/tree_columns.tcl) says by how much. These checks feed them rows
# recorded from a real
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

# --------------------------------------------------------------- fixtures --
# Recorded from sc_tree stats (english title, scid.eco loaded) on a synthetic
# 300-game base; the rule line is 104 underscores.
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
set big [row 1 "e4" B00a 12345678 540 506 2220 2202 3 2009 29 3580]
checkEq "a recorded row is not pushed" [::tree::rowShift [lindex $ply4 5]] 0
checkEq "a 27-character move string pushes its row 2 right" [::tree::rowShift $long] 2
checkEq "row 100 is pushed 1 right" [::tree::rowShift $row100] 1
checkEq "eight-digit games push the rest 1 right" [::tree::rowShift $big] 1
foreach line [list $title $rule $total "" "Error: the file is not open."] {
    checkEq "not a move row: '[string range $line 0 11]'" [::tree::rowShift $line] ""
}
checkEq "getLineValues reads a row pushed right by its move string" \
    [::tree::getLineValues $long] {20 55.5 100.0 2250 2400 4 100.00}
checkEq "getLineValues reads row 100" \
    [::tree::getLineValues $row100] {10 2.5 40.0 2150 2100 3 10.00}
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

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
