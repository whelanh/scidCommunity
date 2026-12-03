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

# The app's own engine pane queries cloud eval when the position changes. Point
# the API at a path curl cannot open for the duration of the test: those
# requests then fail at once instead of holding the worker thread for up to
# curl's --max-time and delaying the request this test makes.
set ::plyGuardSavedApiUrl $::stored_eval::apiUrl
set ::stored_eval::apiUrl "file:///nonexistent/cloud-eval"
catch { ::stored_eval::cancelQuery 1 }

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
set ::stored_eval::apiUrl "file:///nonexistent/cloud-eval"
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


puts "\nlanding on a stored position drops the request for the one left behind"
::enginewin::Open 1
update
check "the engine pane is open for this check" \
    [expr {[winfo exists .engineWin1.stored_eval]}] "[winfo children .]"
if {[winfo exists .engineWin1.stored_eval]} {
    set fen [sc_pos fen]
    set fenKey [::stored_eval::fenKey $fen]
    ::stored_eval::clear 1
    ::stored_eval::queryLichessAsync 1 $fen {}
    check "a request is waiting out the debounce" \
        [expr {[info exists ::stored_eval::pendingAfter(1)]}]
    # The reader steps onto a position that already has an evaluation: no
    # request is needed, and the one scheduled for the previous position must
    # not be sent for a board that is no longer on screen.
    ::stored_eval::store 1 $fenKey 30 test {{1 30 cp e2e4}}
    ::enginewin::updateStoredEvalDisplay 1
    check "the stored position cancels the pending request" \
        [expr {![info exists ::stored_eval::pendingAfter(1)]}]
    ::stored_eval::clear 1
    ::stored_eval::cancelQuery 1

    # A new game must drop a request still waiting out the debounce too.
    ::stored_eval::queryLichessAsync 1 $fen {}
    ::enginewin::onNewGame 1
    check "a new game cancels the pending request" \
        [expr {![info exists ::stored_eval::pendingAfter(1)]}]
    ::stored_eval::cancelQuery 1
}

puts "\nthe cloud-eval request runs off the Tcl thread"
# The engine pane queries cloud eval on every position change; close it so this
# section owns the worker's only request.
catch { ::stored_eval::cancelQuery 1 }
catch { destroy .engineWin1 }
if {[llength [info commands sc_cloudEval]] == 0} {
    puts "  skip (this build has no sc_cloudEval)"
} elseif {[auto_execok curl] eq ""} {
    puts "  skip (no curl on PATH)"
} else {
    proc ::plyGuardCallback {args} { set ::plyGuardGot $args }
    # file:// keeps this off the network on the platforms whose fetch is curl;
    # the Windows fetch is WinHTTP, which only speaks http(s).
    if {$::windowsOS} {
        puts "  skip the round trip (the Windows fetch is WinHTTP)"
    } else {
        # file:// keeps this off the network while still going through curl on the
        # worker thread and back through the Tcl event.
        set tmp [file join $::env(HOME) "ply_guard_cloud_eval.json"]
        set fh [open $tmp w]
        puts $fh {{"depth":29,"pvs":[{"moves":"e2e4 e7e5","cp":46},{"moves":"d2d4","cp":17}]}}
        close $fh

        set ::plyGuardGot ""
        sc_cloudEval "file://$tmp" ::plyGuardCallback
        after 6000 {set ::plyGuardGot timeout}
        vwait ::plyGuardGot
        file delete $tmp
        set gotBody [lindex $::plyGuardGot 0]
        check "the worker thread's answer reaches Tcl" \
            [expr {[string match "*depth*29*" $gotBody]}] "got '$gotBody'"
        set parsed [::stored_eval::parseLichessJson_ $gotBody [sc_pos fen]]
        check "and parses into the stored-eval shape" \
            [expr {[llength $parsed] == 2 && [lindex $parsed 0] eq 29
                   && [llength [lindex $parsed 1]] == 2}] \
            "parsed='$parsed'"

    }

    # The pane routes through the thread, not the curl pipe: on the pipe path an
    # unreachable URL leaves a pending channel behind.
    set savedUrl $::stored_eval::apiUrl
    ::stored_eval::queryLichessAsync 7 [sc_pos fen] ::plyGuardCallback
    set settled 0
    after [expr {$::stored_eval::queryDelay + 250}] {set settled 1}
    vwait settled
    check "the request went to sc_cloudEval, not a curl pipe" \
        [expr {![info exists ::stored_eval::pendingFd(7)]}]
    check "and its debounce timer is gone once sent" \
        [expr {![info exists ::stored_eval::pendingAfter(7)]}]
    ::stored_eval::cancelQuery 7
    set ::stored_eval::apiUrl $savedUrl
}

puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
