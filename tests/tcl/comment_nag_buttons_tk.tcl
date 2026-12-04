#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# comment_nag_buttons_tk.tcl -- the Comment Editor's symbol buttons store the
# NAG they show.
#
#   xvfb-run -a wish tests/tcl/comment_nag_buttons_tk.tcl
#
# Each button is clicked and the token it hands to ::addNag is compared with
# the NAG code it stands for. The real comment window (tcl/windows/comment.tcl)
# is built; the game (sc_pos) and ::addNag are stubbed.

package require Tk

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

# ------------------------------------------------------------------ stubs --
proc tr {tag args} { return $tag }
set ::MB2 2
set ::MB3 3
image create photo tb_close -width 8 -height 8
foreach f {font_Regular font_Bold font_Italic font_BoldItalic font_Small} {
    font create $f
}
proc autoscrollText {bars frame widget style} {
    ttk::frame $frame
    text $widget -state disabled
    pack $widget -fill both -expand 1
}
namespace eval ::utils::tooltip {}
proc ::utils::tooltip::Set {args} {}
proc undoFeature {args} {}
set ::added {}
proc ::addNag {nag} { lappend ::added $nag }
namespace eval ::notify {}
proc ::notify::PosChanged {args} {}

# The side to move after the annotated move.
set ::side white
proc sc_pos {cmd args} {
    switch -- $cmd {
        getComment { return "" }
        getNags    { return 0 }
        isAt       { return 0 }
        side       { return $::side }
        default    { return "" }
    }
}

source [file join $root tcl utils win.tcl]
source [file join $root tcl windows comment.tcl]

# A background error would open Tk's modal dialog and hang the run.
proc bgerror {msg} {
    incr ::fails
    puts "  FAIL background error: $msg"
}

set ::windowsDock 0
::makeCommentWin
update

# Click the button labelled $label; what it handed to ::addNag.
proc clickMark {label} {
    set ::added {}
    foreach b [winfo children .commentWin.nf.b] {
        if {[$b cget -text] eq $label} {
            $b invoke
            return [join $::added]
        }
    }
    return "no button '$label'"
}

# ----------------------------------------------------------------- checks --
puts "\nthe added marks store their NAG code"

checkEq "□ stores \$8 (only move)" [clickMark □] {$8}
checkEq "↹ stores \$12 (equal, active)" [clickMark ↹] {$12}
checkEq "⌓ stores \$142 (better is)" [clickMark ⌓] {$142}
checkEq "R stores \$144 (equivalent move)" [clickMark R] {$144}

puts "\none button for a mark scid stores per side: the side that moved picks"

set ::side black
checkEq "↑ after a White move stores \$36" [clickMark ↑] {$36}
set ::side white
checkEq "↑ after a Black move stores \$37" [clickMark ↑] {$37}
set ::side black
checkEq "→ after a White move stores \$40" [clickMark →] {$40}
set ::side white
checkEq "→ after a Black move stores \$41" [clickMark →] {$41}

puts "\nthe existing marks still store their symbol"

checkEq "!! stores !!" [clickMark !!] !!
checkEq "+/- stores +/-" [clickMark +/-] +/-

puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
