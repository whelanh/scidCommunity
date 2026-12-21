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
# than from whichever database happens to be current. It also proves the view
# model: every search presents a set's own window, two sets give two windows,
# a closed database is pruned rather than closing the set, and the pager and
# the columns follow the list.

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl start.tcl]
set ::autoLoadBases {}
# The window's own title and geometry are part of what is tested here, and a
# docked window has neither: it is a tab in the main window.
set ::windowsDock 0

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

# Each game carries its own opening, so two searches can find different games.
proc writePgn {path games} {
    set fh [open $path w]
    set n 0
    foreach game $games {
        incr n
        lassign $game date white black moves
        puts $fh "\[Event \"Fixture $n\"\]\n\[Site \"Nowhere\"\]\n\[Date \"$date\"\]\n\[Round \"$n\"\]"
        puts $fh "\[White \"$white\"\]\n\[Black \"$black\"\]\n\[Result \"1-0\"\]\n"
        puts $fh "$moves 1-0\n"
    }
    close $fh
}
writePgn [file join $dir one.pgn] {
    {2020.05.01 Anderssen Adolf {1. e4 e5 2. Nf3 Nc6}}
    {2018.07.04 Carlsen Magnus {1. d4 d5 2. c4 e6}}
}
writePgn [file join $dir two.pgn] {
    {2019.06.20 Fischer Robert {1. d4 d5 2. c4 c6}}
    {2017.03.09 Ding Liren {1. e4 e5 2. Bc4 Nf6}}
}

# The selection the window opens over: both files, neither open yet.
set sel [dict create kind databases paths \
    [list [file join $dir one.pgn] [file join $dir two.pgn]]]
set ::merged::pagerMode auto
set ::merged::pagerCustom 100
set ::dbselect::lastSelection $sel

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
set ::merged::pagerMode custom
set ::merged::pagerCustom 2
::merged::PagerMode $win custom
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

puts "\n== the pager says which page this is =="
check "the first page is page 1 of 2" [$win.foot.pos cget -text] "Page 1 of 2"
::merged::Step $win 1
update idletasks
check "the second page says so" [$win.foot.pos cget -text] "Page 2 of 2"
# Issue #743: Next page on the last page used to show an empty page, and
# Previous then had to be pressed twice.
set lastPage [lmap id [$list children {}] {lindex [split $id ":"] 1}]
::merged::Step $win 1
update idletasks
check "Next page on the last page keeps its rows" \
    [lmap id [$list children {}] {lindex [split $id ":"] 1}] $lastPage
::merged::Step $win -1
update idletasks
check "and going back says so too" [$win.foot.pos cget -text] "Page 1 of 2"

puts "\n== the pager mode is an application option =="
# Sticky across views and across a restart: the mode is registered with the
# options writer, which is what carries it to the next start.
check "the mode is written to the options file" \
    [expr {[lsearch -exact $::autosave_opt ::merged::pagerMode] >= 0}] 1
check "and so is the custom size" \
    [expr {[lsearch -exact $::autosave_opt ::merged::pagerCustom] >= 0}] 1
::merged::PagerMode $win all
update idletasks
check "All games puts the whole result on one page" [::merged::PageSize $win] 4
check "and the list shows it" [llength [$list children {}]] 4
::merged::PagerMode $win custom
update idletasks
check "Custom returns to the chosen size" [::merged::PageSize $win] 2

puts "\n== Auto fits the list and follows a resize =="
# A page is as tall as the room under the heading: the heading holds no game, so
# counting it in asks for a row that is then clipped. The check is the arithmetic
# of it - the page fits, and one row more would not.
proc fitsPage {list rows} {
    set rh [::merged::RowHeight $list]
    set head [::merged::HeadingHeight $list]
    set h [winfo height $list]
    return [expr {$rows * $rh + $head <= $h && ($rows + 1) * $rh + $head > $h}]
}

# The widget a packed widget is laid out in: a geometry master is not a parent,
# and "the buttons have a row of their own" is a question about the master.
proc packMaster {w} {
    set info [pack info $w]
    set i [lsearch -exact $info -in]
    if {$i < 0 || $i + 1 >= [llength $info]} { return [winfo parent $w] }
    return [lindex $info [expr {$i + 1}]]
}
set ::merged::pagerMode auto
wm geometry $win 700x240
update
set small [::merged::PageSize $win]
check "Auto is the rows that fit" [expr {$small > 1}] 1
check "and the last row of the page is not clipped" \
    [fitsPage $list $small] 1
wm geometry $win 700x520
update
set tall [::merged::PageSize $win]
check "a taller list fits more rows" [expr {$tall > $small}] 1
check "and its page is not clipped either" [fitsPage $list $tall] 1

puts "\n== the columns are as wide as their content =="
set body [::merged::FontOf $list]
set head [::merged::FontOf $list 1]
set want [font measure $head White]
foreach id [$list children {}] {
    set n [font measure $body [$list set $id white]]
    if {$n > $want} { set want $n }
}
incr want 14
check "the White column fits its widest name" [$list column white -width] $want
check "Result is right-justified" [$list column result -anchor] e
# A width the reader gave a column is theirs until the next search.
dict set ::merged::over($win) white 1
$list column white -width 300
::merged::FitColumns $win
check "a dragged column keeps its width" [$list column white -width] 300

puts "\n== Database sorts, Number does not =="
::merged::SortBy $win db
check "the Database heading orders the list" [::merged::Criteria] "x-"
update idletasks
set seen {}
foreach id [$list children {}] {
    set b [lindex [split $id ":"] 0]
    if {[llength $seen] == 0 || [lindex $seen end] ne $b} { lappend seen $b }
}
check "every database is one run of rows" [llength $seen] [llength [lsort -unique $seen]]
::merged::SortBy $win num
check "the Number heading does not sort" [::merged::Criteria] "x-"

puts "\n== actions take their row's database =="
# Delete the flag on a row that belongs to the other database, then read it back
# from that database: a merged action that fell back to the current database
# would flag the wrong game.
::merged::SortBy $win date
update idletasks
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
$list selection set [lindex [$list children {}] 0]
set text [::merged::Text [::merged::Selection $win]]
check "the selected game came out as PGN" \
    [expr {[string first "e4 e5" $text] >= 0}] 1
check "the reader is still where they were" [sc_base current] $was
check "and on the same game" [sc_game number] $wasGame

puts "\n== a row shows its game number, not the position in it =="
set any [lindex [$list children {}] 0]
lassign [::merged::Parts $any] nb ng np
check "the Number column is the game's number" [$list set $any num] $ng

puts "\n== an action redraws the page on screen =="
set page [lrange [$list children {}] 0 3]
set keep [lindex $page 1]
$list selection set $keep
::merged::SetFlags $win unset
check "the same page is drawn again" [lrange [$list children {}] 0 3] $page
check "and the row the reader had selected is still selected" \
    [expr {[lsearch -exact [$list selection] $keep] >= 0}] 1

# A search over several databases decides what to show, and it is the search
# that decides it: the presentation point is inside the run, so this drives the
# real run rather than a helper of its own.
puts "\n== a multi-database search decides what to show =="
set bothBases [::merged::Bases $win]
destroy $win

# The windows below drive the shared run, which reports through the window it is
# given and stops a search when that window is gone: each fake search window has
# to exist for a run to finish. It carries the two widgets the run writes to -
# the target frame's label, which says what the window searches, and the label
# that reports progress - because those are part of what a search does.
canvas .progbar -width 300 -height 20
ttk::button .progstop -text Stop
progressBarSet .progbar 301 21
rename ::search::progress_ ::search::progress_real
proc ::search::progress_ {w action} {}

proc ::search::fakeWindow {w selection} {
    if {![winfo exists $w]} {
        toplevel $w
        wm withdraw $w
        ttk::label $w.label -anchor w
        ttk::frame $w.refdb
        ttk::label $w.refdb.summary -anchor w
    }
    set ::search::target_($w) $selection
    set ::search::dbase_($w) [::search::openMembers_ $w]
    set ::search::filter_($w) dbfilter
    set ::search::filterOp_($w) reset
    set ::search::barWidget_($w) .progbar
    set ::search::barWidth_($w) 301
    set ::search::hideWidgets_($w) {}
    set ::search::atRest_($w) keep
    set ::search::stopWidget_($w) .progstop
    set ::search::labelWidget_($w) $w.label
    $w.refdb.summary configure -text [::search::targetDescription_ $w]
}

set bothPaths [list [file join $dir one.pgn] [file join $dir two.pgn]]
set dbSelection [dict create kind databases paths $bothPaths]
set fw .fakesearch
::search::fakeWindow $fw $dbSelection
proc ::search::testMovesA {} { return [list [list moves {e4 e5} wb 0]] }
proc ::search::testMovesB {} { return [list [list moves {d4 d5} wb 0]] }

set views [lsearch -all [winfo children .] .mergedWin*]
set ::merged::openOnMultiSearch 0
::search::runAll_ $fw ::search::testMovesA -temp 1
update
check "with the preference off the merged window stays shut" \
    [lsearch -all [winfo children .] .mergedWin*] $views
# The result is a set either way: the preference only decides how it is shown.
check "the search still made its set" \
    [expr {[llength [::searchsets::List]] == 1}] 1
foreach s [::searchsets::List] { ::searchsets::Close $s }
update
# A search window closes itself once it has presented its result, so a run
# needs a window: this harness drives the run directly and makes one each time.
set ::merged::openOnMultiSearch 1
if {![winfo exists $fw]} { ::search::fakeWindow $fw $dbSelection }
::search::runAll_ $fw ::search::testMovesA -temp 1
update
check "the merged window is what opens" \
    [expr {[llength [lsearch -all [winfo children .] .mergedWin*]] == 1}] 1
# The default view is what the menu opens, and the sections below use it: the
# set views are the ones this harness goes on to test.
foreach s [::searchsets::List] { ::searchsets::Close $s }
update
::merged::Open
update
set win .mergedWin
check "the menu opens the default view" [winfo exists $win] 1

# A search's result is a set, and the window adopts it: the next search refines
# what is on screen instead of searching the same databases again, and the next
# window starts there too.
puts "\n== the set a search makes becomes the window's target =="
foreach s [::searchsets::List] { ::searchsets::Close $s }
::search::fakeWindow $fw $dbSelection
::search::runAll_ $fw ::search::testMovesA -temp 1
set adopted [lindex [::searchsets::List] 0]
check "the search made a set" [expr {$adopted ne ""}] 1
# Read before the window is allowed to close: while it is open its next search
# refines the set it made, and once it closes its target goes with it - which is
# why the picker's memory below is checked as well.
check "the window now searches inside it" [::search::targetSet_ $fw] $adopted
check "and its label names the view it opened" \
    [$fw.refdb.summary cget -text] [::searchsets::Name $adopted]
update
# The label the window showed is gone with the window: a search that presents a
# result closes its own window, so what survives is the picker's memory.
check "and the view it opened is named by its number" \
    [lindex [split [::searchsets::Name $adopted] " "] 0] "View"
check "the selection the next window starts from is the set" \
    [dict get [::dbselect::LastOrDefault] id] $adopted
check "and it still carries the databases" \
    [llength [dict get [::dbselect::LastOrDefault] paths]] 2

# The "Search (new filter)" button is the same run with -newFilter: the child it
# makes is a refinement of the set on screen, so it knows the set it came from.
# The operation is AND: a reset search starts a chain of its own (that is what
# IGNORE means), and a chain is what this section is about.
set child ""
if {![winfo exists $fw]} {
    ::search::fakeWindow $fw $dbSelection
    # The run above adopted the set on the window it closed, so the window that
    # runs this one starts where the last reader left off.
    set ::search::target_($fw) \
        [dict create kind set id $adopted paths $bothPaths]
    ::search::targetChanged_ $fw
}
set ::search::filterOp_($fw) and
::search::runAll_ $fw ::search::testMovesB -newFilter 1
update
foreach s [::searchsets::List] {
    if {$s ne $adopted} { set child $s }
}
check "the new-filter search made a child set" [expr {$child ne ""}] 1
check "whose parent is the set it refined" \
    [dict get [::searchsets::Get $child] parent] $adopted
check "and whose chain has both steps" [llength [::search::chainOf_ $child]] 2
check "the window targets the child it just made" [::search::targetSet_ $fw] $child
foreach s [::searchsets::List] { ::searchsets::Close $s }
update


# The status counts the games the filters hold, not the databases' games.
puts "\n== the status counts results =="
::merged::Open
update
set sb [lindex [::merged::Bases $win] 0]
set allGames 0
foreach b [::merged::Bases $win] { incr allGames [sc_base numGames $b] }
sc_filter reset $sb dbfilter empty
::merged::Show $win redraw
set shown 0
foreach b [::merged::Bases $win] { incr shown [sc_filter count $b dbfilter] }
check "the filters hold fewer games than the databases" [expr {$shown < $allGames}] 1
check "and the status says so" \
    [string first "$shown games" [$win.foot.status cget -text]] \
    [string first "$shown games" "[llength [::merged::Bases $win]] databases, $shown games"]
sc_filter reset $sb dbfilter full

# A handle names whatever opened after its database closed: a row action must not
# land in that other database.
puts "\n== a row whose database changed is not acted on =="
destroy $win
::merged::Open
update
set sl $win.body.list
set rowIds [$sl children {}]
$sl selection set [lindex $rowIds 0]
set ::staleWarned 0
rename tk_messageBox _tk_messageBox_real
proc tk_messageBox {args} { incr ::staleWarned; return ok }
check "a row of an unchanged database is acted on" [llength [::merged::Selection $win]] 1
set b0 [lindex [::merged::Parts [lindex $rowIds 0]] 0]
# The row's database is identified by its file, not by the name it shows.
dict set ::merged::paths($win) $b0 "/somewhere/else.si4"
check "a row whose handle names another file is dropped" [llength [::merged::Selection $win]] 0
check "and the reader is told" $::staleWarned 1
rename tk_messageBox {}
rename _tk_messageBox_real tk_messageBox

puts "\n== every search presents a set, -temp or not =="
rename tk_messageBox _tk_real
proc tk_messageBox {args} { puts "messageBox: $args"; return ok }
# The CQL window passes -temp 1 (its result lives in a temporary filter until the
# query succeeds). Gating the view on that flag left the merged list frozen for
# every CQL search; this drives the same flag through the shared run.
destroy $win
# The fake search windows were built above, with the progress bar the shared run
# drives. Each search starts from the databases, so each makes a set of its own:
# a second search in the same window would refine the first one's set.
set w $fw
set cmdA ::search::testMovesA
set cmdB ::search::testMovesB
foreach pair [list [list .fakesearchA $cmdA] [list .fakesearchB $cmdB]] {
    lassign $pair fw2 cmd
    ::search::fakeWindow $fw2 $dbSelection
    ::search::runAll_ $fw2 $cmd -temp 1
    update
}
set sets [::searchsets::List]
check "the two searches made two sets" [llength $sets] 2
set firstSet [lindex $sets 0]
set secondSet [lindex $sets 1]
set w1 [::merged::WinFor $firstSet]
set w2 [::merged::WinFor $secondSet]
check "each set has a window" [expr {$w1 ne "" && $w2 ne ""}] 1
check "and they are different windows" [expr {$w1 ne $w2}] 1
set rows1 [$w1.body.list children {}]
set rows2 [$w2.body.list children {}]
check "the first search's view shows its own games" [llength $rows1] 2
check "the second search's view shows its own games" [llength $rows2] 2
check "the two views show different games" [expr {$rows1 ne $rows2}] 1
check "and neither is the older default list" [winfo exists $win] 0
rename tk_messageBox {}
rename _tk_real tk_messageBox

puts "\n== Negate after Remove keeps the removed games out =="
# A removal is a step of the chain, and Negate does not touch it: every search
# step is inverted and every join swapped, while the games the reader excluded
# one at a time stay excluded.
set invSet $firstSet
set invWin $w1
set gone [lindex [$invWin.body.list children {}] 0]
lassign [::merged::Parts $gone] gb gnum gply
$invWin.body.list selection set $gone
::merged::ExcludeSelection $invWin
update
check "the removal takes that game out of the list" \
    [expr {[lsearch -exact [$invWin.body.list children {}] $gone] < 0}] 1
check "and it is a step of the chain" \
    [llength [lsearch -all [lmap node [::searchsets::Stack $invSet] \
        {::stack::IsRemove $node}] 1]] 1
::merged::NegateStack $invWin
update
check "and Negate does not put it back" \
    [expr {[lsearch -exact [$invWin.body.list children {}] $gone] < 0}] 1
check "the removal is still in the chain, untouched" \
    [llength [lsearch -all [lmap node [::searchsets::Stack $invSet] \
        {::stack::IsRemove $node}] 1]] 1

puts "\n== a new-filter search over several databases ==="
# The result of a search over several databases is a set whatever the button
# says; what -newFilter changes is that the databases' own filters are left as
# they were. Both are emptied first, so a copy would show up as games.
set b1 [lindex $bothBases 0]
set b2 [lindex $bothBases 1]
sc_filter reset $b1 dbfilter empty
sc_filter reset $b2 dbfilter empty
# This window starts over from the databases, not from a set a previous section
# left behind.
::search::fakeWindow $w $dbSelection
set before [::searchsets::List]
::search::runAll_ $w ::search::testMovesA -newFilter 1
update
set newSet ""
foreach s [::searchsets::List] {
    if {[lsearch -exact $before $s] < 0} { set newSet $s }
}
check "the new-filter search made a set of its own" [expr {$newSet ne ""}] 1
check "holding what each database found" [::searchsets::Games $newSet] 2
check "and it did not touch the databases' own filters" \
    [list [sc_filter count $b1 dbfilter] [sc_filter count $b2 dbfilter]] {0 0}
set nv [::merged::WinFor $newSet]
check "the set's view is open" [expr {$nv ne ""}] 1
::merged::PagerMode $nv all
update
check "and lists the result" [llength [$nv.body.list children {}]] 2

# The view's databases are edited in the database picker itself: the same list a
# search uses, offered without the views tab, with the databases this view holds
# already ticked - and OK is off until the ticks stand for a different set,
# because editing a membership re-runs the view's stack in every member.
puts "\n== the databases dialog is the picker =="
writePgn [file join $dir three.pgn] {
    {2021.01.01 Tal Mikhail {1. e4 e5 2. Nf3 Nf6}}
    {2016.02.02 Karpov Anatoly {1. d4 Nf6 2. c4 e6}}
}
set third [file join $dir three.pgn]
check "the third file is not open" [::dbselect::IsOpen $third] 0

::merged::Membership $nv
update
set dw .dbselect
check "the dialog is the picker" [winfo exists $dw] 1
check "with no tab strip" [expr {![winfo exists $dw.nb]}] 1
set tv $dw.databases.tree
check "the list is the dialog's own" [winfo exists $tv] 1
check "the view's databases are ticked" [llength [::dbselect::SelectedKeys]] 2
check "and OK waits for a change" [$dw.foot.ok cget -state] disabled

set thirdKey [::dbselect::CanonKey $third]
check "the list offers a database that is not open" \
    [expr {[$tv exists $thirdKey] ? 1 : 0}] 1
::dbselect::Toggle $thirdKey
update
check "ticking one turns OK on" [$dw.foot.ok cget -state] normal
$dw.foot.ok invoke
update
check "the file that was not open is open now" [::dbselect::IsOpen $third] 1
check "and joined the view" [llength [::searchsets::Bases $newSet]] 3
set newBase [::dbselect::HandleForPath $third]
set src [lindex [lsort -integer -index 0 [::searchsets::Sources $newSet]] end]
check "brought to the view's own result" [sc_filter count [lindex $src 0] [lindex $src 1]] 1

::merged::Membership $nv
update
check "re-opened, it shows all three" [llength [::dbselect::SelectedKeys]] 3
::dbselect::Toggle $thirdKey
update
$dw.foot.ok invoke
update
check "unticking takes the database out again" \
    [llength [::searchsets::Bases $newSet]] 2
unset -nocomplain newBase

puts "\n== a database added to a set joins at the set's own result =="
# setA is one search (moves e4 e5); setB refines it (AND moves d4 d5), so it
# holds nothing. Bringing another database to setB replays both searches there,
# in the order they were made: replayed newest first, setA's reset would run
# last and replace the intersection with setA's games.
sc_filter reset $b1 dbfilter full
sc_filter reset $b2 dbfilter full
set setA [::searchsets::Create [list [list $b2 [sc_filter new $b2]]] {} "" \
    {reset {moves {e4 e5} wb 0} {} 0 0}]
set setB [::searchsets::Create [list [list $b2 [sc_filter new $b2]]] {} $setA \
    {and {moves {d4 d5} wb 0} {} 0 0}]
check "the chain replays the searches oldest first" \
    [lindex [::search::chainOf_ $setB] 0] {reset {moves {e4 e5} wb 0} {} 0 0}
set fa [::search::MemberFilter_ $setA $b1]
check "the added database holds the set's games" [sc_filter count $b1 $fa] 1
sc_filter release $b1 $fa
set fb [::search::MemberFilter_ $setB $b1]
check "and the refinement's, not the games the refinement excluded" \
    [sc_filter count $b1 $fb] 0
sc_filter release $b1 $fb
::searchsets::Close $setB
::searchsets::Close $setA
update

puts "\n== a database added to a view is searched over its own filter =="
# The reader narrowed the database before adding it: the view's searches run over
# what is left, as they did before the chain kept levels. An AND view only - a
# RESET view searches every game, and that is held above.
set gv [::searchsets::Create [list [list $b2 [sc_filter new $b2]]] {} "" \
    {and {moves {e4 e5} wb 0} {} 0 0} [dict create $b2 [sc_filter new $b2]]]
# b1 has never been in this view, so it has no levels of its own: the case a
# reader adding a database meets. The search matches in b1 when nothing is
# filtered out (checked below), so finding none means the filter was the ground.
sc_filter reset $b1 dbfilter empty
set gvNone [::search::MemberFilter_ $gv $b1]
check "with every game filtered out, the added database finds none" \
    [sc_filter count $b1 $gvNone] 0
sc_filter release $b1 $gvNone
::searchsets::Close $gv
update
set gv [::searchsets::Create [list [list $b2 [sc_filter new $b2]]] {} "" \
    {and {moves {e4 e5} wb 0} {} 0 0} [dict create $b2 [sc_filter new $b2]]]
sc_filter reset $b1 dbfilter full
set gvAll [::search::MemberFilter_ $gv $b1]
check "and with nothing filtered out it finds the games" \
    [expr {[sc_filter count $b1 $gvAll] > 0}] 1
sc_filter release $b1 $gvAll
::searchsets::Close $gv
update

puts "\n== a view is named by its databases and its number =="
set title [wm title $w2]
set setName [::searchsets::Name $secondSet]
check "the tab is titled by the view alone" $title \
    "scidCommunity: View [::searchsets::Number $secondSet]"
check "and the view names its databases before its number" $setName \
    "View [::searchsets::Number $secondSet] \u00b7 [::file::BaseName [lindex [::searchsets::Bases $secondSet] 0]] +1"

puts "\n== two views at the same time =="
# Presenting a set that already has a window raises it instead of duplicating it.
set mergedWins [lsearch -all [winfo children .] .mergedWin*]
::merged::Present $firstSet
update
check "presenting it again did not open a second window" \
    [lsearch -all [winfo children .] .mergedWin*] $mergedWins
check "the first view kept its window" [::merged::WinFor $firstSet] $w1
check "and the second is still open" [winfo exists $w2] 1
# Views are numbered as views, not as searches: a refine adds a step to the view
# it is in, so the next view to open takes the next free number and the reader
# counting windows never meets a gap.
check "two open views are numbered 1 and 2" \
    [lsort -integer [list $::merged::no($w1) $::merged::no($w2)]] {1 2}

puts "\n== closing a member database prunes it =="
set victim [lindex [::searchsets::Bases $secondSet] 0]
set survivor [lindex [::searchsets::Bases $secondSet] 1]
sc_base close $victim
::searchsets::BaseClosed $victim
update
check "the set is still there" \
    [expr {[lsearch -exact [::searchsets::List] $secondSet] >= 0}] 1
check "with the other database" [::searchsets::Bases $secondSet] $survivor
check "the view is still open" [winfo exists $w2] 1
set left {}
foreach id [$w2.body.list children {}] { lappend left [lindex [split $id ":"] 0] }
check "and lists only the database that is left" [lsort -unique $left] $survivor
check "its rows are that database's games" [llength [$w2.body.list children {}]] 1
# Both searches ran over both databases, so both sets held it: the prune is
# applied to every set that did, and every view of them stays open.
check "the set of the other view lost it too" [::searchsets::Bases $firstSet] $survivor
check "and its view is still open" [winfo exists $w1] 1

puts "\n== closing the last member closes the view =="
sc_base close $survivor
::searchsets::BaseClosed $survivor
update
check "the sets are gone" [::searchsets::List] {}
check "and their windows with them" \
    [expr {![winfo exists $w1] && ![winfo exists $w2]}] 1

puts "\n== a window's geometry is clamped to the screen =="
set sw [winfo screenwidth .]
set sh [winfo screenheight .]
set g [::win::clampGeometry "800x400+20000+20000"]
check "a window saved off the screen is brought back on it" \
    [expr {[regexp {^(\d+)x(\d+)\+(\d+)\+(\d+)$} $g -> gw gh gx gy]
        && $gx + $gw <= $sw && $gy + $gh <= $sh}] 1
set g [::win::clampGeometry "20000x20000+0+0"]
check "a window larger than the screen is cut to it" \
    [expr {[regexp {^(\d+)x(\d+)\+(\d+)\+(\d+)$} $g -> gw gh gx gy]
        && $gw <= $sw && $gh <= $sh}] 1
check "a geometry with no position is left alone" \
    [::win::clampGeometry "800x400"] "800x400"

puts "\n== the dialog that has just been built keeps its own size =="
# The first <Configure> a toplevel reports can arrive before it has been laid
# out, as 1x1. Remembering that would restore the window as a dot the next time
# it opened, so a window that is not sized yet is not remembered.
set rd2 .rememberDialog2
if {[winfo exists $rd2]} { destroy $rd2 }
::win::createDialog $rd2 10 -remember 1
ttk::label $rd2.body -text [::tr Search]
grid $rd2.body
update
check "the dialog is as big as what it holds, not a dot" \
    [expr {[winfo width $rd2] == [winfo reqwidth $rd2] \
        && [winfo width $rd2] > 1}] 1
destroy $rd2
update

# A search window is a dialog that remembers where it was: closed and opened
# again, it comes back at the size and place it had. A docked tab has no place of
# its own, so neither remembering nor restoring may move it.
puts "\n== a search window comes back where it was left =="
set rd .rememberDialog
::win::createDialog $rd 10 -remember 1
wm geometry $rd 640x300+120+90
update
check "the dialog's geometry is remembered while it is open" \
    $::winGeometry($rd) "640x300+120+90"
destroy $rd
update
::win::createDialog $rd 10 -remember 1
update
check "so it reopens at the size and place it had" [wm geometry $rd] "640x300+120+90"

set ::winGeometry($rd) "500x200+10+10"
rename ::win::isDocked ::win::isDocked_real
proc ::win::isDocked {w} { return [list .fdock_tab $w] }
wm geometry $rd 700x400+200+200
update
check "a docked window is not remembered" $::winGeometry($rd) "500x200+10+10"
check "and its stored geometry is not restored" [::win::restoreWinGeometry $rd] 0
check "which leaves it where it is" [wm geometry $rd] "700x400+200+200"
rename ::win::isDocked {}
rename ::win::isDocked_real ::win::isDocked
destroy $rd
update

puts "\n== a row says which database, not what kind of file =="
# The column shows the database's name; with none stored, its file name without
# the extension. Two files, one named by its extra description.
set named [sc_base create SCID4 [file join $dir caissabase_2022_12_24-13_26_31.si4]]
check "a database with no name shows its file name without the extension" \
    [::merged::NameOf $named] "caissabase_2022_12_24-13_26_31"
sc_base extra $named description {ChessBase 2022}
check "a database with a name shows the name" \
    [::merged::NameOf $named] "ChessBase 2022"
check "and the view's label names it too" \
    [string match "*ChessBase 2022*" \
        [::searchsets::Name [::searchsets::Create [list [list $named [sc_filter new $named]]] {}]]] 1
sc_base close $named

foreach win [list $w1] { catch { destroy $win } }
destroy .progbar .progstop
file delete -force $dir
puts "\n$::checks checks, 0 failures"
exit 0
