#!/usr/bin/env wish
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# book_open_fill_app.tcl -- the Book window opens before its books load.
#
#   xvfb-run -a ./scidCommunity tests/tcl/book_open_fill_app.tcl
#
# Reading the book files and drawing their moves is most of what opening the
# Book window costs, and it ran inside ::book::open before the window could
# appear. The window now maps first and fills once it is on screen: the book is
# loaded with the window mapped, its moves are drawn, and a window closed before
# that is left alone (no book is loaded for it).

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

set base [sc_base create MEMORY book_open_fill]
sc_base switch $base
sc_game new
foreach san {e4 e5 Nf3 Nc6} { sc_move addSan $san }
sc_game save 0 $base
sc_move start
sc_game new

# The books this repository ships, not whatever profile books the machine has.
set ::scidBooksDir [file join $root books]

# Where each book load happened, and whether the window was mapped by then.
rename sc_book real_sc_book
set ::bookLoads {}
proc sc_book {args} {
    if {[lindex $args 0] eq "load"} {
        lappend ::bookLoads [list [winfo exists .bookWin] [winfo ismapped .bookWin]]
    }
    uplevel 1 [list real_sc_book {*}$args]
}

set ::windowsDock 1
set w .bookWin

puts "the window opens before its books load"
::book::open
check "the window is built when ::book::open returns" [winfo exists $w.1.booktext] 1
check "its controls are there" [expr {[winfo exists $w.main.combo1] && [winfo exists $w.3.booktext]}] 1
checkEq "and no book is open yet" $::book::currentBook1 ""
checkEq "no book was loaded before the window appeared" $::bookLoads {}

update
for {set i 0} {$i < 300 && $::book::currentBook1 eq ""} {incr i} {
    after 10 {set ::tick 1}
    vwait ::tick
}
update
check "the book opens once the window is shown" \
    [expr {$::book::currentBook1 ne "" && $::book::currentBook1 eq $::book::lastBook1}] \
    "$::book::currentBook1 / $::book::lastBook1"
check "the load ran with the window mapped" \
    [expr {[llength $::bookLoads] >= 1 && [lindex [lindex $::bookLoads 0] 1] == 1}] $::bookLoads
set rows [lrange [split [string trimright [$w.1.booktext get 1.0 end] "\n"] "\n"] 0 end]
check "the moves are drawn" [expr {[llength $rows] >= 2}] [llength $rows]
check "the panel names the book" [expr {[$w.1.label cget -text] ne ""}] [$w.1.label cget -text]

puts "\nselecting a book still reloads and redraws at once"
set ::bookLoads {}
$w.main.combo1 current 1
event generate $w.main.combo1 <<ComboboxSelected>>
update
check "a chosen book is loaded and drawn" \
    [expr {[llength $::bookLoads] == 1 && $::book::currentBook1 eq [$w.main.combo1 get]}] \
    "$::bookLoads / $::book::currentBook1"

puts "\na window closed before it fills loads nothing"
::win::closeWindow $w
update
set ::bookLoads {}
::book::open
::win::closeWindow $w
after 80 {set ::tick 1}
vwait ::tick
update
checkEq "no book was loaded for the closed window" $::bookLoads {}
checkEq "and no book is left open" $::book::currentBook1 ""

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
