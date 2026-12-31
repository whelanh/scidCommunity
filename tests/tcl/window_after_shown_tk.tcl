#!/usr/bin/env wish
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# window_after_shown_tk.tcl -- deferred window work waits for the idle turn after
# the map.
#
#   wish tests/tcl/window_after_shown_tk.tcl
#   xvfb-run -a wish tests/tcl/window_after_shown_tk.tcl
#
# A window's first paint is done in the idle turn Tk runs after the window maps,
# and on Windows that turn can take most of a second. ::win::afterShown hands
# the caller's command the idle turn after that one: it is queued from the Map
# event rather than run by the Map handler, and it is an idle handler rather
# than a timer, so a slow turn does not let it come due first. It runs once,
# for the window itself, and never when the window is destroyed before it runs.

set fails 0
set checks 0
fconfigure stdout -buffering none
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
source [file join $root tcl utils win.tcl]

# Stay in Tcl without servicing events for a while, so a timer is due but cannot
# fire until the event loop runs. update idletasks then runs idle handlers only:
# a command on a timer is still unrun, one on the idle queue runs.
proc busyWait {ms} {
    set end [expr {[clock milliseconds] + $ms}]
    while {[clock milliseconds] < $end} {}
}

puts "the Map event queues the command, it does not run it"
set w .shown1
toplevel $w
set ::ran {}
::win::afterShown $w { lappend ::ran run }
event generate $w <Map>
checkEq "the Map handler only queues it" $::ran {}
busyWait 60
checkEq "and nothing runs while the event loop is not servicing events" $::ran {}
update idletasks
checkEq "the idle turn after the Map runs it, with no timer involved" $::ran run

puts "\nit runs once, and the Map binding is gone"
update
event generate $w <Map>
update
checkEq "a second Map event runs nothing more" $::ran run
checkEq "the Map binding was removed" [bind $w <Map>] {}
destroy $w

puts "\nidle work already queued is ahead of the command"
set w .shown2
toplevel $w
set ::order {}
::win::afterShown $w { lappend ::order run }
event generate $w <Map>
# Tk's paint and whatever a Map handler queued are idle work too; a command
# that ran in the first idle turn could run inside the paint.
after idle { lappend ::order other }
update
checkEq "the command runs in the turn after the work queued behind it" $::order {other run}
destroy $w

puts "\na window shown for real"
set w .shown3
toplevel $w
set ::ran {}
::win::afterShown $w { lappend ::ran [winfo ismapped $w] }
wm deiconify $w
checkEq "the command has not run before the event loop" $::ran {}
update
checkEq "it runs once the window is on screen, mapped" $::ran 1
destroy $w

puts "\na window destroyed before the command runs is left alone"
set w .shown4
toplevel $w
set ::ran {}
::win::afterShown $w { lappend ::ran run }
event generate $w <Map>
destroy $w
update
checkEq "the command does not run" $::ran {}

puts "\na window recreated at the same path is left alone"
set w .shown4b
toplevel $w
update
set ::ran {}
::win::afterShown $w { lappend ::ran old }
# A Map event on the mapped window queues the command now; the destroy and
# recreate happen before the idle turns that would run it.
event generate $w <Map>
destroy $w
toplevel $w
update
checkEq "the old command does not run against the replacement" $::ran {}
set ::ran2 {}
::win::afterShown $w { lappend ::ran2 new }
update
checkEq "a command queued by the replacement runs" $::ran2 new
destroy $w

puts "\na replacement queued before the old idle runs keeps its Map handler"
set w .shown4d
toplevel $w
update
set ::ran {}
::win::afterShown $w { lappend ::ran old }
event generate $w <Map>
destroy $w
toplevel $w
set ::ran2 {}
::win::afterShown $w { lappend ::ran2 new }
update
checkEq "the replacement's Map handler survived the old idle" $::ran2 new
checkEq "and the old command still did not run" $::ran {}
destroy $w

puts "\nthe window's own Destroy handler still runs"
set w .shown4c
toplevel $w
set ::gone 0
bind $w <Destroy> { if {"%W" eq ".shown4c"} { incr ::gone } }
set ::ran {}
::win::afterShown $w { lappend ::ran run }
event generate $w <Map>
destroy $w
update
checkEq "the Destroy handler it already had ran" $::gone 1

puts "\na window that is already mapped"
set w .shown5
toplevel $w
wm deiconify $w
update
checkEq "the window is mapped" [winfo ismapped $w] 1
set ::ran {}
::win::afterShown $w { lappend ::ran run }
checkEq "the command does not run in the call" $::ran {}
update
checkEq "it runs on the idle turn that follows" $::ran run
destroy $w

puts "\na child that maps does not queue the command"
set w .shown6
toplevel $w
set ::ran {}
::win::afterShown $w { lappend ::ran run }
frame $w.f
pack $w.f
wm deiconify $w
update
checkEq "the command runs once, for the window itself" $::ran run
destroy $w

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
