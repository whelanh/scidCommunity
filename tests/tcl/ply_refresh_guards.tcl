#!/usr/bin/env wish
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# ply_refresh_guards.tcl -- the per-ply refresh paths skip work that would not
# change anything.
#
#   xvfb-run -a ./scidCommunity tests/tcl/ply_refresh_guards.tcl
#
# Stepping through a game changes the position many times per second, and three
# of the things that run on every ply used to redo work whose result was already
# on screen:
#
#   * the comment editor re-applied -state to all 18 NAG buttons, and a ttk
#     button re-resolves its style on every assignment (~130ms of idle work);
#   * setTitle rewrote a docked window's notebook tab, re-measuring the tab
#     strip (~20ms);
#   * the stored-evaluation pane started a Lichess cloud-eval request per ply,
#     spawning a curl process each time.
#
# Each now skips when nothing would change. This pins the behaviour that
# skipping must not break: a state that really changes is still applied, a
# changed title still lands, and a cloud-eval request still fires once the
# position settles.

set fails 0
set checks 0
proc check {name cond {detail ""}} {
    global fails checks
    incr checks
    if {![uplevel 1 [list expr $cond]]} {
        incr fails
        if {$detail eq ""} { puts "FAIL $name" } else { puts "FAIL $name -- $detail" }
    } else { puts "ok   $name" }
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
cd $root
if {[catch {source -encoding utf-8 [file join $root tcl start.tcl]} err]} {
    puts "FAIL sourcing tcl/start.tcl -- $err"
    puts "\n0 checks, 1 failures"
    exit 1
}
update idletasks

puts "\nthe comment editor's NAG buttons follow the state they must show"
set nag [concat [list .commentWin.nf.clear .commentWin.nf.text] [winfo children .commentWin.nf.b]]
check "the pane has its NAG widgets" [expr {[llength $nag] > 2}] "[llength $nag] widgets"
sc_game new
sc_move addSan e4
sc_move addSan e5
sc_move start
::notify::PosChanged
update
set states [lmap w $nag { catch {$w cget -state} s ; set s }]
check "at the start of a game they are disabled" \
    [expr {[llength [lsort -unique $states]] == 1 && [lindex $states 0] eq "disabled"}] \
    "states=$states"
::move::Forward
update
set states [lmap w $nag { catch {$w cget -state} s ; set s }]
check "one move in they are enabled" \
    [expr {[llength [lsort -unique $states]] == 1 && [lindex $states 0] eq "normal"}] \
    "states=$states"
::move::Back
update
set states [lmap w $nag { catch {$w cget -state} s ; set s }]
check "and back at the start they are disabled again" \
    [expr {[llength [lsort -unique $states]] == 1 && [lindex $states 0] eq "disabled"}] \
    "states=$states"

puts "\na docked window's title still changes, and repeating it is a no-op"
lassign [::win::isDocked .main] nb w
check "the main board is docked for this test" [expr {$nb ne ""}] "isDocked='$nb'"
if {$nb ne ""} {
    ::setTitle .main "scidCommunity: First"
    check "the prefix is trimmed for the tab" \
        [expr {[$nb tab $w -text] eq "First"}] "tab='[$nb tab $w -text]'"
    ::setTitle .main "scidCommunity: First"
    check "asking for the same title again leaves it alone" \
        [expr {[$nb tab $w -text] eq "First"}] "tab='[$nb tab $w -text]'"
    ::setTitle .main "ScidCommunity - Second"
    check "a different title still lands" \
        [expr {[$nb tab $w -text] eq "Second"}] "tab='[$nb tab $w -text]'"
}

puts "\na cloud-eval request waits for the position to settle"
check "stored_eval carries a query delay" \
    [expr {[info exists ::stored_eval::queryDelay] && $::stored_eval::queryDelay > 0}] \
    "queryDelay='[expr {[info exists ::stored_eval::queryDelay] ? $::stored_eval::queryDelay : "missing"}]'"
if {![info exists ::stored_eval::queryDelay]} {
    puts "\n$checks checks, $fails failures"
    exit 1
}
# Keep the test off the network: curl fails fast against a closed local port.
set savedUrl $::stored_eval::apiUrl
set ::stored_eval::apiUrl "http://127.0.0.1:9/cloud-eval"
set fen [sc_pos fen]
::stored_eval::queryLichessAsync 9 $fen {}
set firstTimer $::stored_eval::pendingAfter(9)
check "the first request is only scheduled" [expr {$firstTimer ne ""}] "timer='$firstTimer'"
set pendingAfterFirst [array size ::stored_eval::pendingAfter]
::stored_eval::queryLichessAsync 9 $fen {}
check "a second ply replaces the pending request, it does not add one" \
    [expr {$::stored_eval::pendingAfter(9) ne $firstTimer}] \
    "timer='$::stored_eval::pendingAfter(9)' was '$firstTimer'"
check "one engine keeps one pending request" \
    [expr {[array size ::stored_eval::pendingAfter] == $pendingAfterFirst}] \
    "[array size ::stored_eval::pendingAfter] pending, was $pendingAfterFirst"
::stored_eval::cancelQuery 9
check "cancelling drops the pending request" \
    [expr {![info exists ::stored_eval::pendingAfter(9)]}]

# And it does fire once the position has been still for queryDelay.
::stored_eval::queryLichessAsync 9 $fen {}
set done 0
after [expr {$::stored_eval::queryDelay + 150}] {set done 1}
vwait done
check "after the delay the request has been sent" \
    [expr {![info exists ::stored_eval::pendingAfter(9)]}]
::stored_eval::cancelQuery 9
set ::stored_eval::apiUrl $savedUrl

puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
