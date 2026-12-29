#!/usr/bin/env wish
# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# menu_focus_app.tcl -- an open menu closes when the focus goes to another
# program (issue #798).
#
#   xvfb-run -a ./scidCommunity tests/tcl/menu_focus_app.tcl
#
# On a Wayland desktop Alt+Tab reaches the compositor although Tk holds a
# global grab, and the X focus leaves the program while its menu is open. A
# second interpreter, another X client, takes the focus here to the same
# effect. It needs the application's binary: sc_x11HasFocus is what sees the
# focus leave while a context menu is open.

set fails 0
set checks 0
proc check {label cond} {
    incr ::checks
    if {$cond} { puts "  ok   $label" } else { incr ::fails ; puts "  FAIL $label" }
}
proc finish {} {
    catch { puts $::other exit ; close $::other }
    puts "\n$::checks checks, $::fails failures"
    exit [expr {$::fails ? 1 : 0}]
}
after 60000 { check "the harness ends" 0 ; finish }

if {[tk windowingsystem] ne "x11"} {
    puts "skipped: X11 only"
    exit 0
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl menu-focus.tcl]

proc wait {ms} { after $ms {set ::waited 1} ; vwait ::waited }
proc until {script {ms 5000}} {
    set end [expr {[clock milliseconds] + $ms}]
    while {[clock milliseconds] < $end} {
        if {[uplevel #0 $script]} { return 1 }
        wait 20
    }
    return 0
}

# The other program: takes the focus when told to.
set helper [file join [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) : "/tmp"}] menu_focus_[pid].tcl]
set fh [open $helper w]
puts $fh {
    wm geometry . 200x100+500+400
    fconfigure stdin -blocking 0
    fileevent stdin readable {
        if {[gets stdin line] < 0} { if {[eof stdin]} { exit } ; return }
        if {$line eq "exit"} { exit }
        focus -force .
    }
}
close $fh
set other [open "|[list [info nameofexecutable] $helper]" r+]
fconfigure $other -buffering line -blocking 0
wait 1000
file delete $helper

wm geometry . 400x300+20+20
frame .f -width 300 -height 200 -takefocus 1
pack .f
menu .bar -tearoff 0
menu .bar.game -tearoff 0
.bar.game add command -label New
.bar.game add cascade -label Export -menu .bar.game.export
menu .bar.game.export -tearoff 0
.bar.game.export add command -label PGN
.bar add cascade -label Game -menu .bar.game
. configure -menu .bar
menu .context -tearoff 0
.context add command -label Copy
ttk::menubutton .mb -text Presets -menu .mb.m
menu .mb.m -tearoff 0
.mb.m add command -label One
pack .mb
update

proc takeFocusBack {} {
    focus -force .f
    until {sc_x11HasFocus}
}
proc loseFocus {} {
    puts $::other focus
    until {expr {![sc_x11HasFocus]}}
}
# The menubar's menus are clones with a name of their own.
proc openMenus {} {
    set res {}
    foreach w [info commands .*] {
        if {[winfo exists $w] && [winfo class $w] eq "Menu" && [$w cget -type] eq "normal" && [winfo ismapped $w]} {
            lappend res $w
        }
    }
    return $res
}

check "the command is there" [llength [info commands ::sc_x11HasFocus]]
check "the program can take the focus" [takeFocusBack]
check "and see it go" [loseFocus]

# How many menus each case has open: the submenu and its parent make two.
foreach {name levels open} {
    "menubar menu"      1 { ::tk::FirstMenu .f }
    "context menu"      1 { tk_popup .context 100 100 }
    "menubutton's menu" 1 { ::ttk::menubutton::Popdown .mb }
    "submenu"           2 { ::tk::FirstMenu .f ; [lindex [openMenus] 0] postcascade 1 }
} {
    puts "\n$name"
    takeFocusBack
    eval $open
    check "opens" [until {expr {[llength [openMenus]] == $levels}} 1000]
    wait 700
    check "stays open while the program has the focus" [expr {[llength [openMenus]] == $levels}]
    check "the focus leaves" [loseFocus]
    check "the menu closes" [until {expr {![llength [openMenus]]}} 2000]
    check "the grab is released" [expr {[grab current .] eq ""}]
    check "the focus is not taken back" [expr {![sc_x11HasFocus]}]
    foreach w [openMenus] { $w unpost }
    catch { grab release [grab current .] }
}

# A window manager that gives the focus to nobody while a menu opens must not
# make menus unusable.
puts "\nno focus from the start"
loseFocus
tk_popup .context 100 100
wait 700
check "a menu opened without the focus stays" [winfo ismapped .context]
::tk::MenuUnpost .context

# A torn-off menu is a window of its own, meant to stay.
puts "\ntorn-off menu"
takeFocusBack
set torn [::tk::TearOffMenu .context 150 150]
wait 300
loseFocus
wait 700
check "stays open" [winfo ismapped $torn]

finish
