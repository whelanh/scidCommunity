# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# book_click_tk.tcl -- a move clicked in the Book window is played.
#
#   xvfb-run -a wish tests/tcl/book_click_tk.tcl
#
# A click on the move the game goes on with called ::move::Forward, as the
# forward button does. Where the game has variations, that opens the variation
# window (or only draws the arrows) and plays nothing, although the click had
# chosen the move; the other moves of the book were played at once.
#
# The mouse wheel over a move's results bar scrolls the list.
#
# This runs the real ::book::renderBook and ::book::renderObrBook on a stubbed
# panel and clicks their rows with the mouse.

package require Tk
proc bgerror {msg} { incr ::bgerrors; puts "  FAIL background error: $msg" }
set ::bgerrors 0

set fails 0
set checks 0
proc checkEq {name got want} {
    incr ::checks
    if {$got eq $want} {
        puts "  ok   $name"
    } else {
        incr ::fails
        puts "  FAIL $name -- got '$got' want '$want'"
    }
}

set root [file normalize [file join [file dirname [info script]] .. ..]]

# ---------------------------------------------------------------- stubs --
proc tr {tag {lang ""}} { return $tag }
proc ::trans {move} { return $move }
proc sc_book {args} { return {} }
proc sc_pos {args} { return "" }
font create font_Fixed -family Courier -size 10
font create font_Small -family Helvetica -size 8
set ::done {}
proc addSanMove {san} { lappend ::done "play $san" }
namespace eval ::move {}
proc ::move::Forward {} { lappend ::done forward }
set ::slowPending 0
namespace eval ::notify {}
proc ::notify::slowPending {} { return $::slowPending }

source -encoding utf-8 [file join $root tcl windows book.tcl]
proc ::book::hoverMove {args} {}
proc ::book::showObrInfo {args} {}

toplevel .bookWin
frame .bookWin.1
ttk::label .bookWin.1.label
ttk::label .bookWin.1.info
text .bookWin.1.booktext -font font_Fixed -width 80
text .bookWin.1.opptext -font font_Fixed -height 2
pack .bookWin.1 .bookWin.1.label .bookWin.1.booktext .bookWin.1.opptext
set ::book::currentBook1 test
set ::book::sortAlpha 0
set txt .bookWin.1.booktext

# Click the row of $txt that lists $san, on its first letter.
proc clickRow {san} {
    set ::done {}
    update
    lassign [$::txt bbox [$::txt search -regexp "^$san\\M" 1.0]] x y w h
    event generate $::txt <Motion> -x [expr {$x + 2}] -y [expr {$y + $h / 2}]
    event generate $::txt <ButtonPress-1> -x [expr {$x + 2}] -y [expr {$y + $h / 2}]
    event generate $::txt <ButtonRelease-1> -x [expr {$x + 2}] -y [expr {$y + $h / 2}]
    update
    return $::done
}

# ------------------------------------------------------------------- runs --
# The game goes on with Bb5; Bc4 may be one of its variations or a new move.
puts "Polyglot book"
::book::renderBook 1 {{Bb5 60 0 0 0} {Bc4 40 0 0 0}} Bb5 {} 0
checkEq "a click on the game's next move plays it" [clickRow Bb5] {{play Bb5}}
checkEq "a click on another move plays it" [clickRow Bc4] {{play Bc4}}
# The board has moved on and the window still lists the position it left.
set ::slowPending 1
checkEq "a click before the window is refreshed plays nothing" [clickRow Bc4] {}
set ::slowPending 0

puts "\nOBR book"
# {san "obr" games {san nag flags hasStats score games white draws black elo perf rec}}
set rows {}
foreach {san games} {Bb5 600 Bc4 400} {
    lappend rows [list $san obr $games [list $san 0 0 1 55.0 $games [expr {$games / 2}] \
        [expr {$games / 4}] [expr {$games / 4}] 2300 2350 0]]
}
::book::renderObrBook 1 $rows Bb5 0
checkEq "a click on the game's next move plays it" [clickRow Bb5] {{play Bb5}}
checkEq "a click on another move plays it" [clickRow Bc4] {{play Bc4}}
set bars [$txt window names]
checkEq "each move has its results bar" [llength $bars] 2
set ::done {}
foreach bar [lsort $bars] { event generate $bar <ButtonPress-1> -x 3 -y 3 }
checkEq "a click on the bar plays the move too" [lsort $::done] {{play Bb5} {play Bc4}}
# The bar covers a part of the list: the wheel over it scrolls the list.
$txt configure -height 1
update
set bar [lindex [lsort $bars] 0]
# Tk 9 reports the wheel as <MouseWheel> on X11 too.
proc wheelDown {w {state 0}} {
    if {[package vsatisfies $::tk_version 9-]} {
        event generate $w <MouseWheel> -delta -120 -state $state
    } else {
        event generate $w <Button-5> -state $state
    }
    update
}
wheelDown $bar
checkEq "the wheel over the bar scrolls the moves" [expr {[lindex [$txt yview] 0] > 0}] 1
# With Shift (state 1) the text scrolls sideways, so the bar does too.
$txt configure -width 5 -wrap none
$txt yview moveto 0
update
wheelDown $bar 1
checkEq "Shift and the wheel over the bar scroll sideways" \
    [list [expr {[lindex [$txt xview] 0] > 0}] [lindex [$txt yview] 0]] {1 0.0}

checkEq "no background errors" $::bgerrors 0
puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
