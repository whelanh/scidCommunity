#!/usr/bin/env wish
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# tree_open_gamelist_app.tcl -- a base opened as tree gets no game list window,
# and closing a database closes the list windows that showed it.
#
#   xvfb-run -a ./scidCommunity tests/tcl/tree_open_gamelist_app.tcl
#
# Opening a base as tree used to open a game list window for it as a side
# effect, and closing that database repointed the list window to another
# database instead of closing it. Opening a base normally still opens its game
# list window, and File > Close closes the list windows of the closed database
# rather than leaving one showing a different database.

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
# Every section below runs undocked except the docked one; without this
# ::windowsDock stays docked and the undocked close path is never tested. The
# startup layout restores an empty docked game list window, so close it and
# let ::file::Open create the window below ::windowsDock 0.
set ::windowsDock 0
foreach w $::windows::gamelist::wins { ::win::closeWindow $w }

# A modal ConfirmDiscard dialog would block the run; fail loudly instead.
proc bgerror {msg} { puts stderr "BGERROR: $msg"; exit 1 }
proc watchDialog {} {
    if {[winfo exists .confirmDiscard]} {
        puts stderr "FAIL unexpected ConfirmDiscard dialog"
        exit 1
    }
    after 100 watchDialog
}
after 100 watchDialog

# A fixture directory of its own, removed at the end.
close [file tempfile dir]
file delete $dir
file mkdir $dir

proc makeBase {name} {
    set base [sc_base create SCID5 [file join $::dir $name]]
    sc_base switch $base
    sc_game new
    sc_game tags set -white $name
    sc_game save 0
    return $base
}
set a [makeBase base_a]
set pathA [sc_base filename $a]
set b [makeBase base_b]
set pathB [sc_base filename $b]
::file::Close $b
::file::Close $a

# The game list windows showing $base.
proc winsOn {base} {
    set out {}
    foreach w $::windows::gamelist::wins {
        if {$::gamelistBase($w) == $base} { lappend out $w }
    }
    return $out
}
# Every list window still exists and shows a base in use.
proc winsSane {} {
    foreach w $::windows::gamelist::wins {
        if {![winfo exists $w]} { return [list "missing $w" 0] }
        if {![sc_base inUse $::gamelistBase($w)]} {
            return [list "$w shows closed base $::gamelistBase($w)" 0]
        }
    }
    return [list "" 1]
}

puts "opening a base normally"
checkEq "::file::Open opens base_a" [::file::Open $pathA] 0
set listA [winsOn $a]
checkEq "a game list window shows base_a" [llength $listA] 1
lassign [::win::isDocked [lindex $listA 0]] dockNb
check "the game list window is undocked" [expr {$dockNb eq ""}] $dockNb
checkEq "base_a is current" [sc_base current] $a
set winsBefore $::windows::gamelist::wins

puts "\nopening a base as tree"
checkEq "::file::openBaseAsTree opens base_b" [::file::openBaseAsTree $pathB] 0
checkEq "base_a stays current" [sc_base current] $a
check "the tree window of base_b is open" [winfo exists .treeWin$b]
checkEq "no game list window shows base_b" [llength [winsOn $b]] 0
checkEq "the game list windows are the ones already open" \
    $::windows::gamelist::wins $winsBefore
checkEq "base_a's list window still shows base_a" \
    $::gamelistBase([lindex $listA 0]) $a

puts "\nclosing the locked tree closes base_b and its list windows"
::windows::gamelist::Open $b
checkEq "a game list window shows base_b" [llength [winsOn $b]] 1
::tree::closeTree $b
check "the tree window is gone" [expr {![winfo exists .treeWin$b]}]
checkEq "base_b is closed" [sc_base inUse $b] 0
checkEq "no game list window shows base_b" [llength [winsOn $b]] 0
checkEq "base_a's list window is still open" [winfo exists [lindex $listA 0]] 1
checkEq "base_a's list window still shows base_a" \
    $::gamelistBase([lindex $listA 0]) $a
checkEq "no window was left showing a closed database or repointed" \
    $::windows::gamelist::wins $winsBefore
lassign [winsSane] why sane
check "every list window exists and shows a base in use" $sane $why

puts "\nclosing a database that is not current closes its list window"
checkEq "::file::Open reopens base_b" [::file::Open $pathB] 0
set listB [winsOn $b]
checkEq "a game list window shows base_b" [llength $listB] 1
::file::SwitchToBase $a
::file::Close $b
checkEq "base_b is closed" [sc_base inUse $b] 0
checkEq "no game list window shows base_b" [llength [winsOn $b]] 0
checkEq "base_a stays current" [sc_base current] $a
checkEq "base_a's list window is still open" [winfo exists [lindex $listA 0]] 1
checkEq "the list windows are the ones already open" \
    $::windows::gamelist::wins $winsBefore
lassign [winsSane] why sane
check "every list window exists and shows a base in use" $sane $why

puts "\na docked game list window closes with its database"
set savedDock $::windowsDock
set ::windowsDock 1
checkEq "::file::Open reopens base_b docked" [::file::Open $pathB] 0
set listB [winsOn $b]
checkEq "a game list window shows base_b" [llength $listB] 1
lassign [::win::isDocked [lindex $listB 0]] nb wnd
check "the game list window is docked" [expr {$nb ne ""}] "$nb $wnd"
::file::SwitchToBase $a
::file::Close $b
checkEq "base_b is closed" [sc_base inUse $b] 0
checkEq "its game list window is closed" [winfo exists [lindex $listB 0]] 0
check "its tab has left the notebook" \
    [expr {![winfo exists $nb] || [lindex $listB 0] ni [$nb tabs]}] \
    [expr {[winfo exists $nb] ? [$nb tabs] : ""}]
checkEq "the list windows are the ones already open" \
    $::windows::gamelist::wins $winsBefore
set ::windowsDock $savedDock

puts "\nclosing the current database closes its list window"
checkEq "::file::Open reopens base_b" [::file::Open $pathB] 0
checkEq "base_b is current" [sc_base current] $b
checkEq "a game list window shows base_b" [llength [winsOn $b]] 1
# The list window's first page is loaded on an idle turn; let it finish
# before the base closes.
update
::file::Close $b
checkEq "base_b is closed" [sc_base inUse $b] 0
checkEq "no game list window shows base_b" [llength [winsOn $b]] 0
checkEq "base_a's list window is still open" [winfo exists [lindex $listA 0]] 1
checkEq "base_a's list window still shows base_a" \
    $::gamelistBase([lindex $listA 0]) $a
checkEq "the list windows are the ones already open" \
    $::windows::gamelist::wins $winsBefore
lassign [winsSane] why sane
check "every list window exists and shows a base in use" $sane $why

puts "\nswitching to a base refreshes its list window"
::file::SwitchToBase $a
checkEq "base_a is current" [sc_base current] $a
checkEq "base_a's list window is still the one open" $::windows::gamelist::wins $winsBefore

::file::Close $a
checkEq "the last list window, undocked, closes too" $::windows::gamelist::wins {}

puts "\nthe last docked list window keeps its pane for the next database"
set ::windowsDock 1
::windows::gamelist::Open $::clipbase_db
set last [lindex $::windows::gamelist::wins 0]
# A pane of its own, as in the default layout: it goes when its last tab does.
::docking::move_tab_ $last [lindex [::win::isDocked $last] 0] e
set pane [lindex [::win::isDocked $last] 0]
checkEq "the list is alone in its pane" [$pane tabs] $last
checkEq "::file::Open reopens base_a" [::file::Open $pathA] 0
checkEq "the list shows base_a" [winsOn $a] $last
update
::file::Close $a
checkEq "the list stays open" $::windows::gamelist::wins $last
checkEq "it shows the clipbase" $::gamelistBase($last) $::clipbase_db
checkEq "::file::Open opens base_b" [::file::Open $pathB] 0
# base_b takes the handle base_a freed, so ask for the current one.
checkEq "the same list shows base_b" [winsOn [sc_base current]] $last
checkEq "in the same pane" [lindex [::win::isDocked $last] 0] $pane
update
::file::Close
set ::windowsDock $savedDock

file delete -force $dir
puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
