#!/usr/bin/env wish
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# tree_open_fill_app.tcl -- the Tree window maps before it searches.
#
#   xvfb-run -a ./scidCommunity tests/tcl/tree_open_fill_app.tcl
#
# The filter search and the move stats the first refresh runs take seconds on a
# large database. Run inside ::tree::make they held the window off screen for
# that time. The window opens at once and fills once it is on screen: the
# search runs with the window mapped, the rows arrive, and it runs once - a
# refresh another caller made while the window opened is not repeated.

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

set base [sc_base create MEMORY tree_open_fill]
sc_base switch $base
foreach moves {{e4 e5 Nf3 Nc6} {e4 e5 Nf3 Nc6} {e4 c5 Nf3 d6} {d4 d5 c4 e6}} {
    sc_game new
    foreach san $moves { sc_move addSan $san }
    sc_game save 0 $base
}
sc_move start

# Every tree "board" search, with the state of the window that asked for it.
rename sc_filter real_sc_filter
set ::searched {}
set ::pumpInSearch 0
proc sc_filter {args} {
    if {[lindex $args 0] eq "search" && [lindex $args 3] eq "board" && [llength $args] == 4} {
        lappend ::searched [list [sc_pos location] \
            [winfo exists .treeWin$::base] [winfo ismapped .treeWin$::base]]
        if {$::pumpInSearch} {
            # A search longer than a moment pumps the event loop (the progress
            # bar does); the window maps while the search is still running.
            set ::pumpInSearch 0
            update
            after 40 {set ::tick 1}
            vwait ::tick
        }
    }
    uplevel 1 [list real_sc_filter {*}$args]
}

# Resolves once the tree window has drawn its rows.
proc waitFilled {} {
    global base
    for {set i 0} {$i < 300 && !$::tree(filled$base)} {incr i} {
        after 10 {set ::tick 1}
        vwait ::tick
    }
    update
}

# The state of File > Graph, found by its command rather than its label.
proc graphMenuState {w} {
    set last [$w.menu.file index end]
    for {set i 0} {$i <= $last} {incr i} {
        if {[$w.menu.file type $i] eq "command" &&
            [string match "*::tree::graph *" [$w.menu.file entrycget $i -command]]} {
            return [$w.menu.file entrycget $i -state]
        }
    }
    return "missing"
}

set ::windowsDock 1
set w .treeWin$base

puts "the window opens before the search"
::tree::make $base
check "the window is built when ::tree::make returns" [winfo exists $w.f.tl] 1
check "and no search has run yet" [expr {$::searched eq {}}] $::searched
check "the rows are not filled yet" [expr {!$::tree(filled$base)}] "filled"
lassign [::win::isDocked $w] nb wnd
check "the tab is titled with the database" \
    [string match "Tree $base:*" [$nb tab $wnd -text]] [$nb tab $wnd -text]
checkEq "Graph is unavailable before the first fill" \
    [$w.buttons.graph cget -state] disabled
checkEq "and File > Graph is unavailable too" [graphMenuState $w] disabled
set gerr ""
catch {::tree::graph $base} gerr
check "Graph called before the fill does nothing" [expr {$gerr eq ""}] $gerr
check "and opens no graph window" [expr {![winfo exists .treeGraph$base]}]
if {[winfo exists .treeGraph$base]} { destroy .treeGraph$base }

update
waitFilled
check "the tree fills once the window is shown" [expr {$::tree(filled$base)}] "empty"
checkEq "Graph is available after the fill" [$w.buttons.graph cget -state] normal
checkEq "and File > Graph too" [graphMenuState $w] normal
check "the search ran once, with the window mapped" \
    [expr {[llength $::searched] == 1 && [lindex [lindex $::searched 0] 2] == 1}] $::searched
checkEq "for the position on the board" [lindex [lindex $::searched 0] 0] 0
set rows [split [string trimright [$w.f.tl get 1.0 end] "\n"] "\n"]
check "the moves are drawn" [expr {[llength $rows] > 2 && [lsearch -regexp $rows {e4|d4}] >= 0}] \
    [llength $rows]
check "the status line is filled in" \
    [expr {[string length [string trim [$w.status cget -text]]] > 0}] \
    [$w.status cget -text]

puts "\na refresh that ran meanwhile is not repeated"
::tree::closeTree $base
update
set ::searched {}
::tree::make $base
# A position change while the window opens reaches ::tree::refresh first. Its
# search fills the window; the deferred first fill must not search again.
::tree::refresh $base
waitFilled
check "the tree fills from that refresh" [expr {$::tree(filled$base)}] "empty"
checkEq "one search for the window" [llength $::searched] 1

puts "\na refresh already under way is not interrupted when the first fill comes due"
::tree::closeTree $base
update
set ::searched {}
::tree::make $base
set ::pumpInSearch 1
::tree::refresh $base
waitFilled
check "the window fills from the refresh that was running" [expr {$::tree(filled$base)}] "empty"
checkEq "one search: the fill waited for it instead of cancelling and restarting it" \
    [llength $::searched] 1

puts "\na window closed before it fills is left alone"
::tree::closeTree $base
update
set ::searched {}
::tree::make $base
::tree::closeTree $base
after 80 {set ::tick 1}
vwait ::tick
checkEq "no search after the window is gone" $::searched {}

puts "\nStop during the first fill leaves the window empty and inert"
update
set ::searched {}
::tree::make $base
rename sc_tree real_sc_tree
proc sc_tree {args} {
    if {[lindex $args 0] eq "stats" && [info exists ::stopInStats]} {
        unset ::stopInStats
        .treeWin$::base.buttons.stop invoke
        return -code error -errorcode $::ERROR::UserCancel "cancelled"
    }
    real_sc_tree {*}$args
}
set ::stopInStats 1
set ::pumpInSearch 1
::tree::refresh $base
rename sc_tree {}
rename real_sc_tree sc_tree
# The deferred first fill was waiting on this refresh; after Stop it must not
# start a search of its own.
after 180 {set ::tick 1}
vwait ::tick
update
check "the window stays open" [winfo exists $w] 1
check "the window stays empty" [expr {!$::tree(filled$base)}] "filled"
checkEq "no new search started after Stop" [llength $::searched] 1
checkEq "the rows are empty" [string trim [$w.f.tl get 1.0 end]] ""
checkEq "Graph stays unavailable" [$w.buttons.graph cget -state] disabled
checkEq "and File > Graph too" [graphMenuState $w] disabled
checkEq "Stop is disabled again" [$w.buttons.stop cget -state] disabled
after 120 {set ::tick 1}
vwait ::tick
update
checkEq "still one search after more idle time" [llength $::searched] 1
check "and still empty" [expr {!$::tree(filled$base)}] "filled"

puts "\na refresh the reader asks for fills it again"
::tree::refresh $base
waitFilled
check "the window fills" [expr {$::tree(filled$base)}] "empty"
checkEq "with one new search" [llength $::searched] 2
checkEq "Graph is available again" [$w.buttons.graph cget -state] normal

puts "\nAuto-load's fallback does not repeat a refresh that already filled the window"
::tree::closeTree $base
update
set ::searched {}
set ::tree::mask::autoLoadMask 1
set ::tree::mask::maskFile ""
# No usable recent mask: the auto-load attempt fails and the first fill falls
# back to the ordinary refresh after a refresh made while the window opened has
# already filled it. That refresh must fill the window alone.
set ::tree::mask::recentMask [list [file join $root tests data no_such_mask.stm]]
::tree::make $base
::tree::refresh $base
waitFilled
# Let the deferred first fill come due.
after 100 {set ::tick 1}
vwait ::tick
update
check "the tree fills from that refresh" [expr {$::tree(filled$base)}] "empty"
checkEq "one search for the window" [llength $::searched] 1

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
