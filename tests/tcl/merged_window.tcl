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

puts "\n== actions take their row's database =="
# Delete the flag on a row that belongs to the other database, then read it back
# from that database: a merged action that fell back to the current database
# would flag the wrong game.
set id [lindex [$list children {}] 0]
lassign [::merged::Parts $id] targetBase targetGame targetPly
# Make a DIFFERENT database current first: an action that fell back to "the
# current database" would then flag the wrong game.
foreach b [sc_base list] {
    if {$b != $targetBase && [sc_base numGames $b] > 0} {
        ::file::SwitchToBase $b 0
        break
    }
}
check "the current database is not the row's" [expr {[sc_base current] != $targetBase}] 1
# A game loaded in the current database, so "came back to where I was" is
# something the check below can actually see.
catch { ::game::Load 1 0 }
$list selection set $id
::merged::SetFlags $win set
update idletasks
check "the row's own game is flagged deleted" \
    [sc_base gameflag $targetBase $targetGame get del] 1
check "and the action did not switch databases under the reader" \
    [expr {[sc_base current] != $targetBase}] 1

# Copying out of the list must not move the reader.
set was [sc_base current]
set wasGame [sc_game number]
# The action re-paged the list, so select a row of the page now shown.
$list selection set [lindex [$list children {}] 0]
set text [::merged::Text [::merged::Selection $win]]
check "the selected game came out as PGN" \
    [expr {[string first "e4 e5" $text] >= 0}] 1
check "the reader is still where they were" [sc_base current] $was
check "and on the same game" [sc_game number] $wasGame

puts "\n== a row shows its game number, not the position in it =="
# sc_base gameslist answers "12_0", so the Number column has to take the
# number out of the token rather than show the token itself.
set any [lindex [$list children {}] 0]
lassign [::merged::Parts $any] nb ng np
check "the Number column is the game's number" [$list set $any num] $ng

puts "\n== an action redraws the page on screen =="
# The cursor lives past the page that was drawn, so a plain Show page fetches the
# next one: the reader would lose their place on every delete.
set page [lrange [$list children {}] 0 3]
set keep [lindex $page 1]
$list selection set $keep
::merged::SetFlags $win unset
check "the same page is drawn again" [lrange [$list children {}] 0 3] $page
check "and the row the reader had selected is still selected" \
    [expr {[lsearch -exact [$list selection] $keep] >= 0}] 1

# A search over several databases shows one merged list, or one list each.
puts "\n== a multi-database search decides what to show =="
set ::merged::openOnMultiSearch 1
set bothBases [::merged::Bases $win]
destroy $win
::search::showResults_ .fakesearch $bothBases
update idletasks
check "the merged window is what opens" [winfo exists $win] 1

set ::merged::openOnMultiSearch 0
destroy $win
set opened {}
::search::showResults_ .fakesearch [list [lindex [sc_base list] 1] [lindex [sc_base list] 2]]
update idletasks
check "with the preference off the merged window stays shut" [winfo exists $win] 0
set ::merged::openOnMultiSearch 1

# The status counts the games the filters hold, not the databases' games.
puts "\n== the status counts results =="
::search::showResults_ .fakesearch $bothBases
update idletasks
set sb [lindex [::merged::Bases $win] 0]
set allGames 0
foreach b [::merged::Bases $win] { incr allGames [sc_base numGames $b] }
sc_filter reset $sb dbfilter empty
::merged::Show $win redraw
set shown 0
foreach b [::merged::Bases $win] { incr shown [sc_filter count $b dbfilter] }
check "the filters hold fewer games than the databases" [expr {$shown < $allGames}] 1
check "and the status says so" \
    [string first "$shown games" [$win.foot.status cget -text]] [string first "$shown games" "[llength [::merged::Bases $win]] databases, $shown games"]
sc_filter reset $sb dbfilter full

# A handle names whatever opened after its database closed: a row action must not
# land in that other database.
puts "\n== a row whose database changed is not acted on =="
destroy $win
::search::showResults_ .fakesearch $bothBases
update idletasks
set sl $win.body.list
set rowIds [$sl children {}]
$sl selection set [lindex $rowIds 0]
set ::staleWarned 0
rename tk_messageBox _tk_messageBox_real
proc tk_messageBox {args} { incr ::staleWarned; return ok }
check "a row of an unchanged database is acted on" [llength [::merged::Selection $win]] 1
set b0 [lindex [::merged::Parts [lindex $rowIds 0]] 0]
dict set ::merged::names($win) $b0 "/somewhere/else.si4"
check "a row whose handle names another file is dropped" [llength [::merged::Selection $win]] 0
check "and the reader is told" $::staleWarned 1
rename tk_messageBox {}
rename _tk_messageBox_real tk_messageBox

destroy $win
file delete -force $dir
puts "\n$::checks checks, 0 failures"
exit 0
