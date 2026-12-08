#!/usr/bin/env tclsh
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# engine_limits_dialog.tcl -- the Depth and Time cap fields of Configure
# Engines' Edit dialog, from the fields to the file.
#
#   tclsh tests/tcl/engine_limits_dialog.tcl
#
# The dialog itself is Tk; what it decides is not. Its OK button passes the two
# typed limits to ::enginelist::saveEdit, which hands them to
# ::enginelist::applyEdit, which builds the preset entry - and ::enginecfg::write
# puts it in engines.dat. All of that runs here, on the same procs the buttons
# call, with the engine list window (never open in a tclsh) stubbed out.
#
# The cases are the ones a preset can be in: never had limits, one field, both,
# both cleared, and a value typed into the file by hand.

set fails 0
set checks 0
proc check {name cond} {
    global fails checks
    incr checks
    if {![uplevel 1 [list expr $cond]]} {
        incr fails
        puts "FAIL $name"
    }
}
proc checkEq {name got want} {
    global fails checks
    incr checks
    if {$got ne $want} {
        incr fails
        puts "FAIL $name -- got '$got' want '$want'"
    }
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
set ::tmpbase [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) \
                 : [info exists ::env(TEMP)] ? $::env(TEMP) : "/tmp"}]
set ::tmp [file join $::tmpbase "scid_engine_limits_dialog_[pid].dat"]
proc scidConfigFile {type} { return $::tmp }
set ::scidVersion 5.0

# The window's own machinery: not part of what this harness measures.
proc winfo {args} { return 0 }
namespace eval ::engineNoWin {}
proc ::engineNoWin::saveEngineSetup {args} { return 1 }
set ::windowsOS 0
foreach dir {scidEnginesDir scidExeDir scidShareDir scidUserDir} {
    set ::$dir /nonexistent
}

source [file join $root tcl tools engine_limits.tcl]
source [file join $root tcl enginecfg.tcl]
source [file join $root tcl tools enginelist.tcl]

proc fileText {} {
    ::enginecfg::write
    set fh [open $::tmp r]
    set text [read $fh]
    close $fh
    return $text
}
# What the dialog's OK button does, without the widgets: the fields it shows,
# passed on to the proc that stores them.
proc applyDialog {name depth movetime} {
    global engines
    set idx [lsearch -exact -index 0 $engines(list) $name]
    set e [lindex $engines(list) $idx]
    set fields [lrange $e 0 8]
    lset fields 0 $name
    ::enginelist::saveEdit $idx $fields "" [list depth $depth movetime $movetime]
}

puts "a preset that never had limits"
set ::engines(list) [list [list Legacy /x {} {} 0 0 {} 1 {}]]
applyDialog Legacy "" ""
checkEq "a blank dialog leaves the entry nine elements long" \
    [llength [lindex $::engines(list) 0]] 9
check "and the file gains no Limits line" \
    [expr {[string first "Limits" [fileText]] < 0}]

puts "one field at a time"
applyDialog Legacy 20 ""
checkEq "a depth is stored alone" [lindex [lindex $::engines(list) 0] 9] {depth 20}
check "and the file carries only the depth" \
    [string match {*  Limits {depth 20}*} [fileText]]
applyDialog Legacy "" 1500
checkEq "a time cap replaces it" [lindex [lindex $::engines(list) 0] 9] {movetime 1500}
check "and the file carries only the movetime" \
    [string match {*  Limits {movetime 1500}*} [fileText]]
set ::engines(list) [list [list Both /x {} {} 0 0 {} 1 {}]]
applyDialog Both 18 250
checkEq "both fields are stored together" \
    [lindex [lindex $::engines(list) 0] 9] {depth 18 movetime 250}
check "and written together" [string match {*  Limits {depth 18 movetime 250}*} [fileText]]

puts "clearing the fields"
applyDialog Both "" ""
checkEq "a preset that had limits keeps an empty field" \
    [lindex [lindex $::engines(list) 0] 9] {}
check "and the file says no limit" [string match {*  Limits {}*} [fileText]]
checkEq "which the reader reports as no limit" \
    [::enginelimits::goLimits [::enginelimits::of [lindex $::engines(list) 0]]] {}

puts "reloading what the dialog wrote"
applyDialog Both 24 ""
applyDialog Both 24 900
set ::engines(list) {}
source $::tmp
checkEq "the depth reloads" \
    [dict get [::enginelimits::of [::enginecfg::get Both]] depth] 24
checkEq "the time cap reloads" \
    [dict get [::enginelimits::of [::enginecfg::get Both]] movetime] 900
checkEq "and the search gets both" \
    [::enginelimits::goLimits [::enginelimits::of [::enginecfg::get Both]]] \
    {{depth 24} {movetime 900}}

puts "what the dialog must not touch"
# The dialog edits a whole preset; a limits save writes the limits and carries
# everything else - including the review's own switch - exactly as it was.
set ::engines(list) [list [list Rev /x {} {} 0 0 {} 1 {{Threads 4} {cloud_eval false}} {}]]
applyDialog Rev 30 ""
checkEq "the UCI option and the review switch survive" \
    [lindex [lindex $::engines(list) 0] 8] {{Threads 4} {cloud_eval false}}
checkEq "the depth is stored beside them" \
    [lindex [lindex $::engines(list) 0] 9] {depth 30}
check "and the file keeps them" \
    [string match {*Threads 4*} [fileText]]
check "including the review's switch" [string match {*cloud_eval false*} [fileText]]

puts "a value typed into the file by hand"
set fh [open $::tmp w]
puts $fh "# Analysis engines list file for Scid test with UCI support"
puts $fh ""
puts $fh "engine {"
puts $fh "  Name Hand"
puts $fh "  Cmd  /x"
puts $fh "  Dir  {}"
puts $fh "  Limits {movetime 500 depth 30}"
puts $fh "}"
close $fh
set ::engines(list) {}
source $::tmp
set before [lindex [lindex $::engines(list) 0] 9]
applyDialog Hand 30 500
checkEq "an untouched value keeps the shape it was given" \
    [lindex [lindex $::engines(list) 0] 9] $before
check "and the file still reads as it was typed" \
    [string match {*Limits {movetime 500 depth 30}*} [fileText]]
applyDialog Hand 31 500
checkEq "a changed depth keeps the other key where it was" \
    [lindex [lindex $::engines(list) 0] 9] {movetime 500 depth 31}

puts "a panel opened on a legacy preset"
# The options panel snapshots the preset when it opens; for a nine-element
# legacy entry the snapshot has no limits slot, and writing it back after the
# dialog's save must not drop the limits just stored.
set ::engines(list) [list [list Old /x {} {} 0 0 {} 1 {}]]
set ::enginecfg::engConfig_editEngine [list Old /x {} {} 0 0 {} 1 {}]
rename ::engineNoWin::saveEngineSetup ::engineNoWin::saveEngineSetup_orig
proc ::engineNoWin::saveEngineSetup {args} {
    set ::written [set ::enginecfg::engConfig_editEngine]
    return 1
}
applyDialog Old 22 ""
checkEq "the snapshot written back carries the new limits" \
    [lindex $::written 9] {depth 22}
rename ::engineNoWin::saveEngineSetup ""
rename ::engineNoWin::saveEngineSetup_orig ::engineNoWin::saveEngineSetup

puts "a ready engine window's live record"
# Its configuration frame autosaves the record on close; element 9 there must
# follow the dialog's save or the old limits are written back.
set ::engines(list) [list [list Live /x {} {} 0 0 {} 1 {} {depth 18}]]
set ::enginecfg::engConfig_7 [list Live /x {} {} 0 0 {} 1 {} {depth 18}]
applyDialog Live 22 ""
checkEq "the live record carries the new limits" \
    [lindex $::enginecfg::engConfig_7 9] {depth 22}
unset ::enginecfg::engConfig_7

puts "an out-of-range value"
check "zero is refused before anything is written" \
    [expr {![::enginelimits::valid depth 0]}]
check "a time cap beyond an hour is refused" \
    [expr {![::enginelimits::valid movetime 3600001]}]
check "and a non-number is refused" [expr {![::enginelimits::valid depth abc]}]

puts "the window that is open on that preset"
# The toolbar's two entries follow these variables, and the configuration
# panel's two fields follow the live record. A window on another preset must not
# be touched, nor one whose limits are borrowed for a running pass.
namespace eval ::enginewin {}
set ::enginewin::depth(3) 12
set ::enginewin::movetime(3) 400
set ::enginecfg::engConfig_3 [list Live /x {} {} 0 0 {} 1 {} {depth 12 movetime 400}]
set ::enginewin::depth(4) 30
set ::enginewin::movetime(4) 900
set ::enginecfg::engConfig_4 [list Other /x {} {} 0 0 {} 1 {} {depth 30 movetime 900}]
set ::enginewin::depth(5) 15
set ::enginewin::movetime(5) 250
set ::enginecfg::engConfig_5 [list Busy /x {} {} 0 0 {} 1 {} {depth 15 movetime 250}]
set ::enginewin::m_(limitsHeld,5) 1

::enginecfg::syncWindowLimits Live 22 750
checkEq "the open window takes the new depth" $::enginewin::depth(3) 22
checkEq "and the new time cap" $::enginewin::movetime(3) 750
checkEq "a window on another engine keeps its own" $::enginewin::depth(4) 30
checkEq "with its own time cap" $::enginewin::movetime(4) 900
checkEq "a window holding a pass's budget is left alone" \
    $::enginewin::depth(5) 15
checkEq "and keeps the pass's time cap" $::enginewin::movetime(5) 250
unset -nocomplain ::enginewin::m_(limitsHeld,5)
foreach id {3 4 5} {
    unset -nocomplain ::enginewin::depth($id) ::enginewin::movetime($id)
    unset -nocomplain ::enginecfg::engConfig_$id
}

file delete -force $::tmp

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
