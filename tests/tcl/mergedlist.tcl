# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# mergedlist.tcl -- the merged page over several databases, run by the binary.
#
#   ./scidCommunity tests/tcl/mergedlist.tcl
#   xvfb-run -a ./scidCommunity tests/tcl/mergedlist.tcl   (no display)
#
# Proves what a merged results window would depend on: pages of the union in
# the databases' own order, no row twice, no row lost between pages, the cursor
# stack reproducing a page exactly, and unknown dates sorting where the sort
# cache puts them.
#
# The paging cursor advances by the rows a page TAKES, not the rows it fetches;
# a test that only checks the first page cannot see the difference. These walk
# several pages over databases of uneven size, which is where a wrong advance
# shows up as a duplicate or a gap.

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl mergedlist.tcl]

set ::checks 0
proc check {label got expected} {
    incr ::checks
    if {$got ne $expected} { error "$label: expected '$expected', got '$got'" }
    puts "  ok   $label"
}

set dir [file normalize [file join [pwd] mergedlist-fixture]]
file delete -force $dir
file mkdir $dir
set ::scidBasesDir $dir
set ::autoLoadBases {}

# Three databases with dates that interleave, one game without a date, and one
# pair of equal dates across two databases.
proc writePgn {path games} {
    set fh [open $path w]
    set n 0
    foreach {date white black result} $games {
        incr n
        puts $fh "\[Event \"Fixture $n\"\]"
        puts $fh "\[Site \"Nowhere\"\]"
        puts $fh "\[Date \"$date\"\]"
        puts $fh "\[Round \"$n\"\]"
        puts $fh "\[White \"$white\"\]"
        puts $fh "\[Black \"$black\"\]"
        puts $fh "\[Result \"$result\"\]"
        puts $fh ""
        puts $fh "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 1/2-1/2"
        puts $fh ""
    }
    close $fh
}

writePgn [file join $dir one.pgn] {
    2020.05.01 Anderssen Adolf 1-0
    2019.01.15 Bronstein David 0-1
    2018.07.04 Carlsen Magnus 1/2-1/2
    2017.03.09 Ding Liren 1-0
}
writePgn [file join $dir two.pgn] {
    2020.05.01 Euwe Max 0-1
    2019.06.20 Fischer Robert 1-0
    2016.11.11 Geller Efim 1/2-1/2
}
writePgn [file join $dir three.pgn] {
    2021.02.02 Hou Yifan 1-0
    2015.12.31 Ivanchuk Vassily 0-1
}

set sources {}
foreach name {one two three} {
    sc_base open PGN [file join $dir $name.pgn]
    set b [sc_base current]
    sc_filter reset $b dbfilter full
    sc_base sortcache $b create "d-"
    lappend sources [list $b dbfilter [sc_base numGames $b]]
}
check "three databases open" [llength $sources] 3

# ------------------------------------------------------------------ ordering --
puts "\n== a merged list, newest first =="
set state [::mergedlist::Create $sources "d-"]
set rows {}
set pages 0
while {1} {
    lassign [::mergedlist::Page $state 4] page state
    incr pages
    if {![llength $page]} break
    lappend rows {*}$page
}
set total 0
foreach src $sources { incr total [lindex $src 2] }
check "every game appears once" [llength $rows] $total

set dates [lmap r $rows {lindex [lindex $r 2] 7}]
check "the newest game comes first" [lindex $dates 0] "2021.02.02"
# 2015.12.31 is the oldest real date; the fixture has no undated game in these
# three, so the last row is the oldest.
check "the oldest game comes last" [lindex $dates end] "2015.12.31"
set decreasing 1
set prev ""
foreach d $dates {
    if {$prev ne "" && [::mergedlist::Date $d] > [::mergedlist::Date $prev]} { set decreasing 0 }
    set prev $d
}
check "dates never increase" $decreasing 1
check "the equal date pair is adjacent" \
    [expr {[lsearch -exact $dates 2020.05.01] + 1 == [lindex [lsearch -all -exact $dates 2020.05.01] 1]}] 1

# ------------------------------------------------------------- no duplicates --
set ids {}
foreach r $rows { lappend ids "[lindex $r 0]:[lindex $r 1]" }
check "no row twice" [llength [lsort -unique $ids]] [llength $ids]

# --------------------------------------------------- the cursor stack pages --
puts "\n== Previous page =="
set state [::mergedlist::Create $sources "d-" 4]
lassign [::mergedlist::Page $state 4] first state
lassign [::mergedlist::Page $state 4] second state
set back [::mergedlist::Previous $state]
lassign [::mergedlist::Page $back 4] again back
check "the page went back to the first page's rows" [lmap r $again {lindex $r 1}] \
    [lmap r $first {lindex $r 1}]
check "and it is not the second page" [expr {[lmap r $again {lindex $r 1}] ne [lmap r $second {lindex $r 1}]}] 1

# ------------------------------------------------------------ unknown dates --
puts "\n== a database with an undated game =="
writePgn [file join $dir four.pgn] {
    2020.01.01 Lasker Emanuel 1-0
    ??????.??.?? Morphy Paul 1/2-1/2
}
sc_base open PGN [file join $dir four.pgn]
set b4 [sc_base current]
sc_filter reset $b4 dbfilter full
sc_base sortcache $b4 create "d-"
set state [::mergedlist::Create [list [list $b4 dbfilter [sc_base numGames $b4]]] "d-"]
set alone {}
while {1} {
    lassign [::mergedlist::Page $state 4] page state
    if {![llength $page]} break
    lappend alone {*}$page
}
set d4 [lmap r $alone {lindex [lindex $r 2] 7}]
check "the sort cache itself puts the undated game last" [lindex $d4 end] {????.??.??}
set state [::mergedlist::Create [concat $sources [list [list $b4 dbfilter [sc_base numGames $b4]]]] "d-"]
set mixed {}
while {1} {
    lassign [::mergedlist::Page $state 4] page state
    if {![llength $page]} break
    lappend mixed {*}$page
}
check "so the merge does too" [lindex [lmap r $mixed {lindex [lindex $r 2] 7}] end] {????.??.??}

# ------------------------------------------------------------ another order --
puts "\n== white's name, ascending =="
check "the criteria are mergeable" [::mergedlist::Sortable "w+"] 1
set state [::mergedlist::Create $sources "w+"]
set byName {}
while {1} {
    lassign [::mergedlist::Page $state 3] page state
    if {![llength $page]} break
    lappend byName {*}$page
}
set names [lmap r $byName {lindex [lindex $r 2] 3}]
set sorted [lsort -nocase $names]
check "names come out in order" $names $sorted
check "every game appears once, in name order" [llength $byName] $total

puts "\n== results and partial dates, as the sort cache ranks them =="
# sc_base gameslist spells a draw "=-=", and the cache ranks results unknown,
# 0-1, draw, 1-0 (RESULT_SORT in src/sortcache.cpp).
proc cmpRes {a b} {
    set ix [dict get $::mergedlist::index r]
    set ga [lrepeat 20 {}]; set gb [lrepeat 20 {}]
    lset ga $ix $a; lset gb $ix $b
    return [::mergedlist::FieldCompare r $ga $gb]
}
set ranked [lsort -command cmpRes {1-0 =-= 0-1 *}]
check "results ascend unknown, 0-1, draw, 1-0" $ranked {* 0-1 =-= 1-0}
check "a draw compares without an error" [expr {[cmpRes =-= =-=] == 0}] 1
check "a year alone is a date" [expr {[::mergedlist::Date 2020.??.??] > 0}] 1
check "a known month sorts after an unknown one" \
    [expr {[::mergedlist::Date 2020.05.??] > [::mergedlist::Date 2020.??.??]}] 1
check "and an unknown year sorts first of all" \
    [expr {[::mergedlist::Date ????.??.??] < [::mergedlist::Date 2020.??.??]}] 1

puts "\n== country cannot be merged =="
check "c is not sortable" [::mergedlist::Sortable "c+"] 0
check "an unknown field is not sortable" [::mergedlist::Sortable "z+"] 0
check "a malformed criteria is not sortable" [::mergedlist::Sortable "d"] 0

file delete -force $dir
puts "\n$::checks checks, 0 failures"
exit 0
