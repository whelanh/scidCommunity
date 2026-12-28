#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# book_settings_app.tcl -- the gear of the Book window shows and hides its
# settings panel.
#
#   xvfb-run -a ./scidCommunity tests/tcl/book_settings_app.tcl
#
# The panel is hidden when the window opens, and the books have its room. The
# gear is in the tab of the docked window, and in the menubar of the
# undocked one, next to the dock entry; it must survive undocking and docking back.
#
# The mouse wheel over the books scrolls them. It also stepped through the game,
# and where the game has variations it opened the variation window.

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

set root [file normalize [file join [file dirname [info script]] .. ..]]
cd $root
if {[catch {source -encoding utf-8 [file join $root tcl start.tcl]} err]} {
    puts "FAIL sourcing tcl/start.tcl -- $err"
    puts "\n0 checks, 1 failures"
    exit 1
}

# Undocking restores the geometry from "after idle after 1".
proc settle {} {
    after 150 {set ::settled 1}
    vwait ::settled
    update
}

# Clicks the $part ("menu" is the gear) of the window's tab; 0 if not found.
proc clickTab {part} {
    lassign [::win::isDocked .bookWin] nb wnd
    set idx [$nb index $wnd]
    for {set y 2} {$y < 60} {incr y 4} {
        for {set x 0} {$x < [winfo width $nb]} {incr x 2} {
            if {[::docking::identify_tab_ $nb $x $y] eq [list $idx 1 $part]} {
                ::docking::manage_click_ $nb 0 0 $x $y
                settle
                return 1
            }
        }
    }
    return 0
}

# Runs the gear of the undocked window's menubar; 0 if it has none.
proc clickMenubar {} {
    set m [.bookWin cget -menu]
    if {$m eq "" || [$m index end] != 1} { return 0 }
    $m invoke 1
    settle
    return 1
}

proc widths {} {
    return "[winfo width .bookWin], asks for [winfo reqwidth .bookWin]"
}

# One notch down and one up over the list of moves.
proc checkWheel {label} {
    set txt .bookWin.1.booktext
    $txt configure -state normal
    $txt delete 1.0 end
    $txt insert end [string repeat "e4\n" 300]
    $txt configure -state disabled
    update
    sc_game new
    foreach san {e4 e5 Nf3} { sc_move addSan $san }
    sc_move back 1
    set ply [sc_pos location]
    foreach {way button delta} {down 5 -120 up 4 120} {
        set top [lindex [$txt yview] 0]
        # Tk 9 reports the wheel as <MouseWheel> on X11 too.
        if {[package vsatisfies $::tk_version 9-]} {
            event generate $txt <MouseWheel> -delta $delta
        } else {
            event generate $txt <Button-$button>
        }
        update
        check "$label: the wheel $way scrolls the moves" \
            [expr {[lindex [$txt yview] 0] != $top}] "still at $top"
        check "$label: the wheel $way leaves the game where it is" \
            [expr {[sc_pos location] == $ply}] "from $ply to [sc_pos location]"
    }
}

# Two clicks: the panel comes, left of the books, and goes.
proc checkGear {label click} {
    set w .bookWin
    check "$label: the panel is hidden" [expr {![winfo ismapped $w.side]}]
    set width [winfo width $w.1]
    check "$label: the gear is there" [{*}$click]
    check "$label: a click shows the panel" [winfo ismapped $w.side]
    check "$label: it is left of the first book" \
        [expr {[winfo rootx $w.side] < [winfo rootx $w.1]}]
    if {[lindex [::win::isDocked $w] 0] ne ""} {
        check "$label: the books give it the room" [expr {[winfo width $w.1] < $width}]
    } else {
        check "$label: the window makes room for it" \
            [expr {[winfo width $w] >= [winfo reqwidth $w] && [winfo width $w.1] >= $width}] \
            "[widths], books $width -> [winfo width $w.1]"
    }
    focus -force $w.main.combo1
    update
    {*}$click
    check "$label: a second click hides it" [expr {![winfo ismapped $w.side]}]
    check "$label: the books have the room back" [expr {[winfo width $w.1] == $width}] \
        "$width -> [winfo width $w.1]"
    check "$label: the hidden chooser does not keep the keyboard" \
        [expr {![string match $w.main* [focus -lastfor $w]]}] [focus -lastfor $w]
}

set ::windowsDock 1
wm geometry . 1000x700
::book::open
settle
checkGear "docked" {clickTab menu}
checkWheel "docked"

::win::toggleDocked .fdockbookWin
settle
checkGear "undocked" clickMenubar
checkWheel "undocked"

clickMenubar
::win::toggleDocked .fdockbookWin
settle
check "docked again: an open panel stays open" [winfo ismapped .bookWin.side]
clickTab menu
checkGear "docked again" {clickTab menu}

check "the X is there" [clickTab close]
check "the X still closes the window" [expr {![winfo exists .bookWin]}]

::book::open
settle
check "opened again: the panel is hidden" [expr {![winfo ismapped .bookWin.side]}]
::win::closeWindow .bookWin

set ::windowsDock 0
array unset ::winGeometry .fdockbookWin
::book::open
settle
checkGear "opened undocked" clickMenubar
::win::closeWindow .fdockbookWin
settle

# From the second opening on the window has a remembered size, here the one
# without the panel, and it cannot be widened by hand.
set ::book::bookCount 1
array unset ::winGeometry .fdockbookWin
::book::open
settle
::win::closeWindow .fdockbookWin
settle
::book::open
settle
set w .bookWin
proc fits {} {
    expr {[winfo width .bookWin] >= [winfo reqwidth .bookWin]
          && [winfo ismapped .bookWin.1]}
}
set narrow [winfo width $w]
clickMenubar
check "reopened: the window makes room for the panel" [fits] [widths]
set ::book::bookCount 3
::book::setBookCount
settle
check "reopened: and for more books" [expr {[fits] && [winfo ismapped $w.3]}] [widths]
set ::book::bookCount 1
::book::setBookCount
settle
clickMenubar
check "reopened: hiding the panel gives its room back" \
    [expr {[winfo width $w] == $narrow}] "$narrow -> [winfo width $w]"
::win::closeWindow .fdockbookWin

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
