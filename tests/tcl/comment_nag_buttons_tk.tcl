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

proc sc_pos {cmd args} {
    switch -- $cmd {
        getComment { return "" }
        getNags    { return 0 }
        isAt       { return 0 }
        side       { return white }
        default    { return "" }
    }
}

source [file join $root tcl utils win.tcl]
source [file join $root tcl windows comment.tcl]
# The game stays at one move here.
proc ::windows::commenteditor::where_ {} { return "" }

# A background error would open Tk's modal dialog and hang the run.
proc bgerror {msg} {
    incr ::fails
    puts "  FAIL background error: $msg"
}

set ::windowsDock 0
set ::macOS 0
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

# The labels of one row of buttons, left to right.
proc rowLabels {row} {
    set byCol {}
    foreach b [grid slaves .commentWin.nf.b -row $row] {
        dict set byCol [dict get [grid info $b] -column] [$b cget -text]
    }
    set out {}
    foreach col [lsort -integer [dict keys $byCol]] { lappend out [dict get $byCol $col] }
    return [join $out]
}

# ----------------------------------------------------------------- checks --
puts "\none row per kind of mark, in annotators' order"

checkEq "row 1: the move marks" [rowLabels 0] "!! ! !? ?! ? ?? \u25A1 \u2313 <"
checkEq "row 2: the evaluations, the level ones last" [rowLabels 1] \
    "+- +/- += =+ -/+ -+ = \u21B9 ~"
checkEq "row 3: the other marks" [rowLabels 2] "\u2191 \u2193 \u2192 \u2190 R N D"
puts "\nthe added marks store their NAG code"

checkEq "\u25A1 stores \$8 (only move)" [clickMark \u25A1] {$8}
checkEq "\u21B9 stores \$12 (equal, active)" [clickMark \u21B9] {$12}
checkEq "\u2313 stores \$142 (better is)" [clickMark \u2313] {$142}
checkEq "R stores \$144 (equivalent move)" [clickMark R] {$144}
checkEq "< stores \$143 (worse move)" [clickMark <] {$143}

puts "\nthe initiative and the attack have a button per side"

checkEq "\u2191 stores \$36 (White's initiative)" [clickMark \u2191] {$36}
checkEq "\u2193 stores \$37 (Black's initiative)" [clickMark \u2193] {$37}
checkEq "\u2192 stores \$40 (White's attack)" [clickMark \u2192] {$40}
checkEq "\u2190 stores \$41 (Black's attack)" [clickMark \u2190] {$41}

puts "\nthe existing marks still store their symbol"

checkEq "!! stores !!" [clickMark !!] !!
checkEq "+/- stores +/-" [clickMark +/-] +/-

puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
