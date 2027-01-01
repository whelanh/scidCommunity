#!/usr/bin/env wish
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# preferences_lazy_pages_app.tcl -- a Preferences page is built when it is
# first shown.
#
#   xvfb-run -a ./scidCommunity tests/tcl/preferences_lazy_pages_app.tcl
#
# ::preferences::Open builds every page's widgets (the board page the
# heaviest) before the window appears. Each page's widgets are now
# built the first time its row is selected: the window opens with only the
# page on screen built, a row builds its page on selection and shows it alone,
# selecting a page again builds nothing more, and a reopened window builds its
# pages for the fresh window.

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

set w .preferences
set ::windowsDock 1
set nPages [expr {[llength [::preferences::pages]] / 2}]
set allPages [lmap {tag init} [::preferences::pages] {incr allPagesAt; expr {$allPagesAt - 1}}]
proc pageChildren {i} { llength [winfo children $::w.c.f.$i] }
proc pagesBuilt {} {
    set out {}
    for {set i 0} {$i < $::nPages} {incr i} {
        if {[pageChildren $i] > 0} { lappend out $i }
    }
    return $out
}

puts "opening the window builds only the page it shows"
::preferences::Open
check "the preferences window is open" [winfo exists $w.c.f] 1
checkEq "only the first page is built" [pagesBuilt] 0
check "the first page is on screen" [expr {[winfo manager $w.c.f.0] ne ""}] "hidden"
checkEq "and no other page is gridded" \
    [lsort -unique [lmap i [lrange $allPages 1 end] {winfo manager $w.c.f.$i}]] {{}}

puts "\nselecting a row builds its page and shows it alone"
$w.options.list selection set 7
update
check "the Moves page is built when it is selected" [expr {[pageChildren 7] > 0}] 0
checkEq "it is the page on screen" [winfo manager $w.c.f.7] grid
set built [pagesBuilt]
checkEq "no other page was built for it" $built {0 7}
set moves [pageChildren 7]
set board0 [pageChildren 0]

$w.options.list selection set 0
update
check "back on the Board page" [expr {[winfo manager $w.c.f.0] ne ""}] "hidden"
checkEq "the Board page was not built a second time" [pageChildren 0] $board0
checkEq "and the Moves page is off screen" [winfo manager $w.c.f.7] {}
checkEq "the Moves page kept its widgets" [pageChildren 7] $moves
$w.options.list selection set 7
update
checkEq "selecting Moves again builds nothing more" [pageChildren 7] $moves

puts "\nevery page builds on first selection"
set bad {}
for {set i 0} {$i < $nPages} {incr i} {
    $w.options.list selection set $i
    update
    if {[pageChildren $i] == 0 || [winfo manager $w.c.f.$i] eq ""} {
        lappend bad $i
    }
    foreach other $allPages {
        if {$other != $i && [winfo manager $w.c.f.$other] ne ""} { lappend bad "grid$i-$other" }
    }
}
checkEq "each row's page is built and shown when its row is selected" $bad {}
checkEq "all pages build on demand" [llength [pagesBuilt]] $nPages
check "the last page built its own controls" [expr {[pageChildren [lindex $allPages end]] > 0}] 0

puts "\na reopened window builds its pages afresh"
::win::closeWindow $w
update
::preferences::Open
update
checkEq "the reopened window starts with only its first page built" [pagesBuilt] 0
$w.options.list selection set 7
update
check "the selected page is built again for the new window" [expr {[pageChildren 7] > 0}] 0

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
