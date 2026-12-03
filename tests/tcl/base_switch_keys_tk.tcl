#!/usr/bin/env wish
# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# base_switch_keys_tk.tcl -- Ctrl+1..9 switches database on any key layout.
#
#   xvfb-run -a wish tests/tcl/base_switch_keys_tk.tcl
#
# On a French AZERTY layout the key labelled "1" produces the keysym
# "ampersand", so <Control-Key-1> never matched (Issue #588). The binding now
# reads the physical digit-row key (X11 keycodes 10..18).

set fails 0
set checks 0
proc check {label cond {detail ""}} {
    incr ::checks
    if {$cond} { puts "  ok   $label" } else {
        incr ::fails
        puts "  FAIL $label[expr {$detail eq {} ? {} : " -- $detail"}]"
    }
}
proc checkEq {label got want} { check $label [expr {$got eq $want}] "got '$got' want '$want'" }

set root [file normalize [file join [file dirname [info script]] .. ..]]
set src [read [open [file join $root tcl keyboard.tcl]]]
namespace eval keyboard {}
foreach name {digitKey switchBaseKey} {
    regexp "proc ::keyboard::$name \\{.*?\\n\\}\\n" $src body
    eval $body
}
set ::switched {}
proc sc_info {what args} { return 9 }
namespace eval ::file {}
proc ::file::SwitchToBase {b} { lappend ::switched $b }

# the binding line installed by keyboardShortcuts
regexp {bind \$w <Control-KeyPress> \{[^\n]*\}} $src line
check "keyboardShortcuts binds <Control-KeyPress> to switchBaseKey" \
    [string match {*::keyboard::switchBaseKey %k %K*} $line] $line
check "no per-digit <Control-Key-\$i> loop remains" \
    [expr {![regexp {bind \$w <Control-Key-\$i>} $src]}]

toplevel .t
bind .t <Control-KeyPress> {::keyboard::switchBaseKey %k %K}
focus -force .t
update

# Tk derives the keycode of a synthetic event from its keysym, so a layout
# cannot be faked through "event generate": the layout-dependent part is
# tested on the proc itself, and the wiring through real events.
proc press {keycode state} {
    set ::switched {}
    event generate .t <KeyPress> -keycode $keycode -state $state
    return $::switched
}
set ctrl 0x4
# AZERTY digit row, unshifted: & e-acute " ' ( - e-grave _ c-cedilla
set azerty {ampersand eacute quotedbl apostrophe parenleft minus egrave underscore ccedilla}
if {[tk windowingsystem] eq "x11"} {
    for {set i 1} {$i <= 9} {incr i} {
        checkEq "AZERTY unshifted key $i resolves by keycode" \
            [::keyboard::digitKey [expr {$i + 9}] [lindex $azerty [expr {$i - 1}]]] $i
        checkEq "Ctrl+digit-row key $i switches to slot $i" \
            [press [expr {$i + 9}] $ctrl] $i
        checkEq "Ctrl+Shift+digit-row key $i switches to slot $i" \
            [press [expr {$i + 9}] [expr {$ctrl | 1}]] $i
    }
    checkEq "keycode 19 (the 0 key) is not a slot" [::keyboard::digitKey 19 parenright] 0
}
checkEq "keysym fallback (non-digit keycode, keysym 1)" [::keyboard::digitKey 200 1] 1
checkEq "keysym 0 is not a slot" [::keyboard::digitKey 200 0] 0
checkEq "Ctrl+d is not a digit" [press 40 $ctrl] {}
checkEq "digitKey of an unrelated key" [::keyboard::digitKey 40 d] 0
puts "$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
