# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# merged_window.tcl -- the merged game list over real databases.
#
#   ./scidCommunity tests/tcl/merged_window.tcl
#   xvfb-run -a ./scidCommunity tests/tcl/merged_window.tcl   (no display)
#
# mergedlist.tcl (the model) proves the paging. This one proves the window
# built on it: that it opens over a selection, shows the union newest first,
# pages forward and back, and that a row loads from ITS OWN database rather
# than from whichever database happens to be current.

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl start.tcl]
set ::autoLoadBases {}

set ::checks 0
proc check {label got expected} {
    incr ::checks
    if {$got ne $expected} { error "$label: expected '$expected', got '$got'" }
    puts "  ok   $label"
}

set dir [file normalize [file join [pwd] mergedwin-fixture]]
file delete -force $dir
file mkdir $dir
set ::scidBasesDir $dir

proc writePgn {path games} {
    set fh [open $path w]
    set n 0
    foreach {date white black} $games {
        incr n
        puts $fh "\[Event \"Fixture $n\"\]\n\[Site \"Nowhere\"\]\n\[Date \"$date\"\]\n\[Round \"$n\"\]"
        puts $fh "\[White \"$white\"\]\n\[Black \"$black\"\]\n\[Result \"1-0\"\]\n\n1. e4 e5 2. Nf3 Nc6 1-0\n"
    }
    close $fh
}
writePgn [file join $dir one.pgn] {
    2020.05.01 Anderssen Adolf
    2018.07.04 Carlsen Magnus
}
writePgn [file join $dir two.pgn] {
    2019.06.20 Fischer Robert
    2017.03.09 Ding Liren
}

# The selection the window opens over: both files, neither open yet.
set sel [dict create kind databases paths \
    [list [file join $dir one.pgn] [file join $dir two.pgn]]]
set ::dbselect::lastSelection $sel
set ::search::dbase_(.fake) {}

puts "\n== the window opens over the selection =="
::merged::Open
update idletasks
set win .mergedWin
check "the window exists" [winfo exists $win] 1
set list $win.body.list
check "both files were opened for it" [llength [::merged::Bases]] 2
check "it lists every game" [llength [$list children {}]] 4

puts "\n== newest first, with each row's own database =="
set dates {}
set basenames {}
foreach id [$list children {}] {
    lassign [split $id ":"] base idx
    lappend dates [$list set $id date]
    lappend basenames [::file::BaseName $base]
}
check "the newest game is first" [lindex $dates 0] "2020.05.01"
check "the oldest is last" [lindex $dates end] "2017.03.09"
check "rows come from both databases" [llength [lsort -unique $basenames]] 2

puts "\n== a row loads from its own database =="
# Pick a row that is not the current database's, so a wrong base shows up.
set other ""
foreach id [$list children {}] {
    lassign [split $id ":"] base idx
    if {$base != [sc_base current]} { set other $id; break }
}
check "there is a row from another database" [expr {$other ne ""}] 1
lassign [split $other ":"] wantBase wantIdx
lassign [split $wantIdx "_"] wantGame wantPly
$list selection set $other
::merged::LoadGame $win
update idletasks
check "the switched-to database is the row's" [sc_base current] $wantBase
check "the loaded game is the row's" [sc_game number] $wantGame

puts "\n== sorting by another heading =="
set sortCol ""
foreach tag {white date result} {
    if {[catch { $list heading $tag -command }]} { continue }
}
set before [$list set [lindex [$list children {}] 0] white]
::merged::SortBy $win white
update idletasks
set names {}
foreach id [$list children {}] { lappend names [$list set $id white] }
# A heading sorts descending first, like the single-database list: the check
# follows the direction the window reports rather than assuming one.
set expect [lsort -nocase $names]
if {[string index [::merged::Criteria] 1] eq "-"} { set expect [lreverse $expect] }
check "names come out in order" $names $expect
check "the criteria followed the heading" [::merged::Criteria] "w-"
::merged::SortBy $win white
check "clicking again reverses it" [::merged::Criteria] "w+"

puts "\n== paging =="
set ::merged::page($win) 2
::merged::Recreate $win
update idletasks
set firstPage [lmap id [$list children {}] {lindex [split $id ":"] 1}]
check "a page holds two rows" [llength $firstPage] 2
::merged::Step $win 1
update idletasks
set secondPage [lmap id [$list children {}] {lindex [split $id ":"] 1}]
check "the next page is different rows" [expr {$secondPage ne $firstPage}] 1
::merged::Step $win -1
update idletasks
set backPage [lmap id [$list children {}] {lindex [split $id ":"] 1}]
check "Previous page returns the first page" $backPage $firstPage

destroy $win
file delete -force $dir
puts "\n$::checks checks, 0 failures"
exit 0
