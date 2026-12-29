#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# slow_windows_app.tcl -- a step does not wait for the Tree and Book windows.
#
#   xvfb-run -a ./scidCommunity tests/tcl/slow_windows_app.tcl
#
# The search of the Tree window and the lookup of the Book window can take
# longer than a step. ::notify::PosChanged leaves them for the end of a pause.
# What has to hold: the Comment Editor follows at once, quick steps cost one
# search, for the last position, a running search stops when the position
# changes, the rows of the position being left are not played, and nothing of
# this starts inside another operation's progress report. Tree training, which
# answers when the tree is refreshed, still does.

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

set base [sc_base create MEMORY slow_windows]
sc_base switch $base
sc_game new
foreach san {e4 e5 Nf3 Nc6 Bb5 a6 Ba4 Nf6} { sc_move addSan $san }
sc_move start
sc_move forward 1
sc_pos setComment "after e4"
sc_game save 0 $base
sc_move start
::tree::make $base
::makeCommentWin
update

# The Tree window fills itself once it is on screen (::tree::make returns
# before the search), so wait for that first fill before counting searches.
proc waitTree {} {
    global base
    for {set i 0} {$i < 100 && !$::tree(filled$base)} {incr i} {
        after 10 {set ::tick 1}
        vwait ::tick
    }
    update
}
waitTree
check "the Tree window opened and filled" $::tree(filled$base)

# Every position searched, in order. "hook" runs in the middle of the search.
rename sc_filter real_sc_filter
set ::searched {}
set ::hook {}
proc sc_filter {args} {
    if {[lindex $args 0] eq "search" && [lindex $args 3] eq "board" && [llength $args] == 4} {
        lappend ::searched [sc_pos location]
        set hook $::hook
        set ::hook {}
        eval $hook
        if {$::progressCanvas(cancel)} {
            lappend ::searched cancelled
            return -code error -errorcode $::ERROR::UserCancel "cancelled"
        }
    }
    uplevel 1 [list real_sc_filter {*}$args]
}
proc settle {} {
    while {[::notify::slowPending] || [info exists ::treeFilterUpdating_]} {
        after 10 {set ::tick 1}
        vwait ::tick
    }
    update
}
proc editorText {} { return [.commentWin.cf.txtframe.text get 1.0 end-1c] }

puts "a step"
settle
set ::searched {}
::move::Forward
update idletasks
checkEq "the Comment Editor shows the comment of the new move" [editorText] "after e4"
checkEq "without a search" $::searched {}
check "which is due" [::notify::slowPending]
::tree::selectCallback $base e5
checkEq "a click in the tree plays nothing meanwhile" [sc_pos location] 1
settle
checkEq "the search follows, once" $::searched 1
checkEq "and the tree accepts clicks again" $::tree(stale$base) 0

puts "\nquick steps"
set ::searched {}
for {set i 0} {$i < 4} {incr i} { ::move::Forward ; update }
settle
checkEq "cost one search, for the last position" $::searched 5

puts "\na step while the tree is searching"
set ::searched {}
::move::Forward
set ::hook {::move::Forward ; set ::atOnce $::progressCanvas(cancel)}
settle
checkEq "the search is cancelled by the step itself" $::atOnce 1
checkEq "and one for the new position replaces it" $::searched {6 cancelled 7}

puts "\nonly the comment changes"
set ::searched {}
focus -force .commentWin.cf.txtframe.text
.commentWin.cf.txtframe.text insert end "typed"
update
::windows::commenteditor::leave_
checkEq "Esc stores the comment" [sc_pos getComment] typed
settle
checkEq "and searches nothing" $::searched {}
::move::Back
settle
::move::Forward
settle
checkEq "the comment is there when the move is reached again" [editorText] typed

puts "\ntree training"
sc_move start
::notify::PosChanged
settle
set ::tree(training$base) 1
::tree::toggleTraining $base
settle
addMoveUCI e2e4
checkEq "the reply waits for the tree of the new position" [sc_pos location] 1
settle
settle
checkEq "and comes" [list [sc_pos location] [sc_game info previousMoveNT]] {2 e5}
sc_move start
::notify::PosChanged
settle
addMoveUCI e2e4
::move::Start
settle
settle
checkEq "but not where the user has gone meanwhile" [sc_pos location] 0
sc_move forward 2
set ::tree(training$base) 0
::tree::toggleTraining $base
settle
sc_move forward 5
::notify::PosChanged
settle

puts "\nanother operation is reporting its progress"
set ::searched {}
incr ::progressPumping
::move::Back
after [expr {3 * $::notify::slowPause}] {set ::tick 1}
vwait ::tick
checkEq "the refresh does not start inside it" $::searched {}
incr ::progressPumping -1
settle
checkEq "but after it" $::searched 6

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
