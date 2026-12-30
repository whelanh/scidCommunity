#!/usr/bin/env wish
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# engine_close_progress_app.tcl -- closing an engine window ends its Autoscan
# job on the review progress pane.
#
#   xvfb-run -a ./scidCommunity tests/tcl/engine_close_progress_app.tcl
#
# The progress pane is one board for the whole app. Rapid annotate is the engine
# window's own Autoscan pass, and a job began by a window that is then closed (or
# whose engine is stopped, disconnected or replaced) was never finished: the pane
# kept painting it as a run in progress when nothing was running. Closing the
# window ends that window's job and the pane falls back to idle; another window's
# run is left alone.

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

set base [sc_base create MEMORY engine_close_progress]
sc_base switch $base
sc_game new
foreach san {e4 e5 Nf3 Nc6} { sc_move addSan $san }
sc_game save 0 $base
sc_move start
sc_game new

# No engine process is launched: this is the window's bookkeeping, and the
# preset only has to name one.
proc ::enginewin::connectEngine {args} {}

set idleText [tr ReviewProgressIdle]
proc paneText {} { return [.reviewProgress.progress cget -text] }
proc paneIdle {} { expr {[paneText] eq $::idleText && ![.reviewProgress.cancel instate !disabled]} }
proc waitPane {} {
    after idle {set ::tick 1}
    vwait ::tick
    update
}

proc openEngine {id} {
    ::enginewin::Open $id Harness 0
    return [winfo exists .engineWin$id.config]
}

proc beginRapid {id} {
    return [::reviewprogress::begin [dict create source rapid engine Harness \
        origin [list enginewin $id] cancel [list ::enginewin::stop $id]]]
}

set ::windowsDock 1
puts "the pane and two engine windows"
::reviewprogress::ui::open
check "the progress pane is open" [winfo exists .reviewProgress.progress] 1
check "with nothing running it shows idle" [paneIdle] [paneText]
check "engine window 1 opens" [openEngine 1] 1
check "engine window 2 opens" [openEngine 2] 1

puts "\nclosing a window ends its own rapid job"
set tok [beginRapid 1]
::reviewprogress::ui::redraw
check "the run is on the pane" [expr {![paneIdle]}] [paneText]
::win::closeWindow .engineWin1
waitPane
checkEq "closing engine window 1 ends its job" [::reviewprogress::job] {}
check "the pane falls back to idle" [paneIdle] [paneText]

puts "\nanother window's run is left alone"
set tok2 [beginRapid 2]
::reviewprogress::ui::redraw
check "engine window 2's run is on the pane" [expr {![paneIdle]}] [paneText]
::enginewin::Open 1 Harness 0
::win::closeWindow .engineWin1
waitPane
check "closing engine window 1 keeps engine window 2's run" \
    [expr {[dict get [::reviewprogress::job] token] eq $tok2}] [::reviewprogress::job]
::win::closeWindow .engineWin2
waitPane
checkEq "closing engine window 2 ends that run" [::reviewprogress::job] {}
check "the pane is idle again" [paneIdle] [paneText]

puts "\nstopping the engine ends the run it was reporting"
check "engine window 1 opens again" [openEngine 1] 1
set tok3 [beginRapid 1]
::reviewprogress::ui::redraw
::enginewin::changeState 1 follow.*
check "window 1 is following" [::enginewin::stateFollow 1] 1
catch { ::enginewin::stop 1 }
waitPane
checkEq "stopping the engine ends its rapid job" [::reviewprogress::job] {}
check "the pane shows idle" [paneIdle] [paneText]

puts "\na queued evaluation on the stopped window adds no job"
# The network protocol delivers queued InfoPV lines straight to the callback;
# after Stop the window is paused, and a line still reaches record.
sc_game load 1
set ::enginewin::pv_(btm,1) 0
set ::enginewin::pv_(pos,1) {position startpos moves e4 e5 Nf3 Nc6}
set ::enginewin_autorun(1) {{movetime 50}}
set key "[sc_base current],[sc_game number]"
unset -nocomplain ::rapid_annotate::scores($key)
::rapid_annotate::record 1 {1} 10 50 cp e2e4
checkEq "recording a line on the paused window begins no rapid job" \
    [::reviewprogress::job] {}
check "the evaluation is still recorded" \
    [dict exists $::rapid_annotate::scores($key) 1] \
    [expr {[info exists ::rapid_annotate::scores($key)] ? $::rapid_annotate::scores($key) : "unset"}]
unset -nocomplain ::rapid_annotate::scores($key)
::win::closeWindow .engineWin1

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
