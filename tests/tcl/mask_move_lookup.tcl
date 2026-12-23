#!/usr/bin/env tclsh
# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# mask_move_lookup.tcl -- finding a move among a mask position's moves.
#
#   tclsh tests/tcl/mask_move_lookup.tcl
#
# Moves were looked up as the start of a regular expression, so "O-O" also
# found "O-O-O": its symbol was shown on the O-O row, and editing O-O changed
# it. tcl/windows/tree.tcl needs Tk, so the procedures are lifted out of it by
# name and their Tk calls are stubbed.

set fails 0
set checks 0
proc checkEq {label got want} {
    incr ::checks
    if {$got eq $want} {
        puts "  ok   $label"
    } else {
        incr ::fails
        puts "  FAIL $label -- got '$got' want '$want'"
    }
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
set fh [open [file join $root tcl windows tree.tcl] r]
set lines [split [read $fh] "\n"]
close $fh

namespace eval ::tree::mask {
    array set mask {}
    set dirty 0
    set defaultColor white
    set emptyNag "  "
    set cacheFenIndex pos
}

# Evaluates the definition of <procName> found in tree.tcl, if it is there.
proc lift {procName} {
    set start [lsearch -glob $::lines "proc $procName *"]
    if {$start < 0} return
    set text ""
    foreach line [lrange $::lines $start end] {
        append text $line "\n"
        if {[info complete $text]} break
    }
    uplevel #0 $text
}
foreach name {moveIndex addToMask removeFromMask moveExists getColor setColor
              getNag setNag getComment setComment setImage getImage} {
    lift ::tree::mask::$name
}

proc ::tree::refresh {args} {}
proc tr {args} { return [lindex $args 0] }
proc ::tr {args} { return [lindex $args 0] }
set ::warnings 0
proc tk_messageBox {args} { incr ::warnings }

# A position whose mask moves are <names>; only the first one is annotated.
proc setMask {args} {
    set moves {}
    foreach name $args {
        if {![llength $moves]} {
            lappend moves [list $name !! Green "long side" tb_cross {}]
        } else {
            lappend moves [list $name {} white {} {} {}]
        }
    }
    set ::tree::mask::mask(pos) [list $moves {}]
    set ::tree::mask::dirty 0
    set ::warnings 0
}
proc moves {} {
    if {![info exists ::tree::mask::mask(pos)]} { return {} }
    return [lindex $::tree::mask::mask(pos) 0]
}
proc names {} { lmap m [moves] { lindex $m 0 } }

puts "queenside castling in the mask, kingside not"
setMask O-O-O
set before [moves]
checkEq "O-O is not in the mask" [::tree::mask::moveExists O-O] 0
checkEq "it has no symbol" [::tree::mask::getNag O-O] "  "
checkEq "nor colour" [::tree::mask::getColor O-O] white
checkEq "nor comment" [::tree::mask::getComment O-O] ""
checkEq "nor marker" [::tree::mask::getImage O-O 0] tb_empty

::tree::mask::setNag O-O ?
::tree::mask::setColor O-O Red
::tree::mask::setComment O-O "short side"
::tree::mask::setImage O-O tb_empty 0
::tree::mask::removeFromMask O-O
checkEq "editing or removing O-O leaves O-O-O" [moves] $before
checkEq "and each edit asks to add the move first" $::warnings 4

::tree::mask::addToMask O-O
checkEq "O-O can be added beside it" [names] {O-O-O O-O}
::tree::mask::setNag O-O ?
checkEq "and annotated on its own entry" \
    [list [::tree::mask::getNag O-O] [::tree::mask::getNag O-O-O]] {{ ?} !!}
::tree::mask::removeFromMask O-O
checkEq "and removed without O-O-O" [moves] $before

puts "a move already in the mask"
setMask O-O-O O-O
::tree::mask::addToMask O-O
checkEq "is not added twice" [names] {O-O-O O-O}
checkEq "and the mask stays unmodified" $::tree::mask::dirty 0

puts "check and mate signs"
setMask Qxf7+
checkEq "a mate finds the move stored as a check" [::tree::mask::getNag Qxf7#] !!
setMask Qxf7#
checkEq "and the other way round" [::tree::mask::getNag Qxf7+] !!
checkEq "a name without the sign finds it" [::tree::mask::getNag Qxf7] !!
::tree::mask::addToMask Qxf7+
checkEq "and it is not added a second time" [names] Qxf7#
setMask O-O-O+
checkEq "castling with check is still not O-O" [::tree::mask::moveExists O-O+] 0

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
