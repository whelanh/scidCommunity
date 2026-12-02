#!/usr/bin/env wish
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# engine_limits_editor_tk.tcl -- the Depth and Time-cap fields of the engine
# configuration panel.
#
#   xvfb-run -a wish tests/tcl/engine_limits_editor_tk.tcl
#
# The preset owns its search limits, and the panel is where they are edited
# without touching the engine window's toolbar. This harness builds the two
# fields for real (the text widget, the entries, the focus-out save) and reads
# engines.dat back after every save, because the file - not the dict - is what
# the next run loads.
#
# The rest of the panel (name, command, protocol) belongs to the engine
# window's own test; ::enginecfg::createConfigWidgets calls the limit rows
# directly, so they can be built and driven here on their own.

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

# --------------------------------------------------------------- environment --
proc tr {tag args} {
    if {[info exists ::TR($tag)]} { return $::TR($tag) }
    if {[llength $args]} { return [lindex $args 0] }
    return $tag
}
array set ::TR {
    EngineLimits     Limits
    EngineLimitsHint {Leave a field empty for no limit.}
    Depth            Depth
    TimeMs           Time(ms)
}
# Tooltips are decoration; what matters here is that setting one does not throw
# when the panel is built.
set ::tooltips {}
namespace eval ::utils {}
namespace eval ::utils::tooltip {}
proc ::utils::tooltip::Set {widget text} {
    lappend ::tooltips [list $widget $text]
}

# engines.dat, written where the panel's save path expects it. It lives in the
# OS temp directory so an aborted run cannot leave it in the source tree.
set ::tmpbase [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) \
                 : [info exists ::env(TEMP)] ? $::env(TEMP) : "/tmp"}]
set ::enginesFile [file join $::tmpbase "scid_engine_limits_editor_[pid].dat"]
proc scidConfigFile {type} { return $::enginesFile }
set ::scidVersion test

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl tools engine_limits.tcl]
source [file join $root tcl enginecfg.tcl]

# The file's reader: `engine` turns a stanza into a preset entry. Take just that
# proc from the engine list's module, which needs Tk globals this harness does
# not have.
set fh [open [file join $root tcl tools enginelist.tcl] r]
set src [read $fh]
close $fh
eval [string range $src [string first "proc engine {arglist}" $src] \
          [expr {[string first "\nproc ::enginelist::read" $src] - 1}]]

wm withdraw .

# ------------------------------------------------------------------- helpers --
# The panel as the engine window builds it: a text widget with a tab stop and a
# live record for the window's id.
proc panel {id name {cfg ""}} {
    set frame .cfg$id
    if {[winfo exists $frame]} { destroy $frame }
    ttk::frame $frame
    text $frame.text -wrap none -width 60 -height 6
    $frame.text configure -tabs [list 90 left]
    if {$cfg eq ""} {
        set cfg [lsearch -exact -inline -index 0 $::engines(list) $name]
    }
    set ::enginecfg::engConfig_$id $cfg
    ::enginecfg::createLimitWidgets $id $frame $cfg
    $frame.text configure -state disabled
    return $frame
}
proc configOf {name} {
    return [lindex [lsearch -exact -inline -index 0 $::engines(list) $name] 9]
}
proc fileText {} {
    if {![file exists $::enginesFile]} { return "" }
    set fh [open $::enginesFile r]
    set text [read $fh]
    close $fh
    return $text
}
# What the user does: type into a field and leave it.
proc typeAndLeave {frame widget value} {
    set w $frame.text.$widget
    $w delete 0 end
    $w insert end $value
    event generate $w <FocusOut>
    update
    return $w
}

# ------------------------------------------------------ a preset with no limits --
puts "\na preset that has never had limits"

# Nine elements: written by a version that had no Limits field. It must stay
# that way - an entry with no field falls back to the legacy global limits, and
# creating an empty one would silently change what the engine is told.
set ::engines(list) [list [list Legacy /x {} {} 0 0 {} 1 {}]]
set f [panel 1 Legacy]
check "the panel shows a depth field" [winfo exists $f.text.limitdepth]
check "the panel shows a time-cap field" [winfo exists $f.text.limitmovetime]
checkEq "the depth field starts blank" [$f.text.limitdepth get] {}
checkEq "the time-cap field starts blank" [$f.text.limitmovetime get] {}
check "leaving either field saves" \
    [expr {[bind $f.text.limitdepth <FocusOut>] ne "" && \
           [bind $f.text.limitmovetime <FocusOut>] ne ""}]

typeAndLeave $f limitdepth ""
typeAndLeave $f limitmovetime ""
checkEq "a blank panel leaves the preset at nine elements" \
    [llength [lindex $::engines(list) 0]] 9
check "and the file carries no Limits line" \
    [expr {[string first "Limits" [fileText]] < 0}]

# ------------------------------------------------------------ one field at a time --
puts "\none field at a time"

typeAndLeave $f limitdepth 20
checkEq "a typed depth is stored" [configOf Legacy] {depth 20}
check "the file carries only the depth" \
    [string match {*  Limits {depth 20}*} [fileText]]

set ::engines(list) [list [list Timed /x {} {} 0 0 {} 1 {}]]
set f [panel 2 Timed]
typeAndLeave $f limitmovetime 1500
checkEq "a typed time cap is stored" [configOf Timed] {movetime 1500}
check "the file carries only the movetime" \
    [string match {*  Limits {movetime 1500}*} [fileText]]

set ::engines(list) [list [list Both /x {} {} 0 0 {} 1 {}]]
set f [panel 3 Both]
typeAndLeave $f limitdepth 18
typeAndLeave $f limitmovetime 250
checkEq "both fields land in the preset" [configOf Both] {depth 18 movetime 250}
check "and in the file" [string match {*  Limits {depth 18 movetime 250}*} [fileText]]

# ------------------------------------------------------------------- reopening --
puts "\nwhat the panel shows the next time it opens"

set f [panel 3 Both]
checkEq "a reopened panel shows the stored depth" [$f.text.limitdepth get] 18
checkEq "and the stored time cap" [$f.text.limitmovetime get] 250
set before [fileText]
typeAndLeave $f limitdepth 18
typeAndLeave $f limitmovetime 250
checkEq "focus-out on unchanged fields writes nothing" [fileText] $before

# ------------------------------------------------------------- clearing the fields --
puts "\nclearing a preset that has limits"

# An empty Limits field is a preset that says "no limit". Blanking both fields
# must keep that statement; dropping the element would hand the engine the old
# global limits instead.
typeAndLeave $f limitdepth ""
typeAndLeave $f limitmovetime ""
checkEq "the preset keeps its Limits field, empty" [configOf Both] {}
check "and the file says so" [string match {*  Limits {}*} [fileText]]
checkEq "the reloaded preset reports no limit" \
    [::enginelimits::goLimits [::enginelimits::stored [lindex $::engines(list) 0]]] {}

# ------------------------------------------------------------------ bad numbers --
puts "\nwhat is refused"

set ::engines(list) [list [list Deep /x {} {} 0 0 {} 1 {} {depth 30}]]
set f [panel 4 Deep]
set before [fileText]
set w [typeAndLeave $f limitdepth 0]
check "a zero depth marks the field" \
    [string match Error.* [$w cget -style]]
checkEq "and writes nothing" [fileText] $before
checkEq "the stored depth is untouched" [configOf Deep] {depth 30}
set w [typeAndLeave $f limitmovetime 99999999]
check "an out-of-range time cap marks the field" \
    [string match Error.* [$w cget -style]]
checkEq "and writes nothing either" [fileText] $before
# The field keeps what was typed so it can be corrected, and the mark clears as
# soon as the value is acceptable again. The other field is still holding the
# refused zero, so nothing is written until it is put right as well.
checkEq "the refused value stays in the field" [$w get] 99999999
set w [typeAndLeave $f limitdepth 30]
check "the depth mark clears once the number is acceptable" [expr {[$w cget -style] eq ""}]
checkEq "but the other refused field still holds the save" [configOf Deep] {depth 30}
set w [typeAndLeave $f limitmovetime 400]
checkEq "a corrected value is stored" [configOf Deep] {depth 30 movetime 400}
check "and the field is no longer marked" [expr {[$w cget -style] eq ""}]

# ------------------------------------------------- a hand-edited file stays put --
puts "\na value typed into the file by hand"

set fh [open $::enginesFile w]
puts $fh "# Analysis engines list file for Scid test with UCI support"
puts $fh ""
puts $fh "engine {"
puts $fh "  Name Hand"
puts $fh "  Cmd  /x"
puts $fh "  Dir  {}"
puts $fh "  Limits {movetime 500 depth 30}"
puts $fh "}"
close $fh
# Read it the way the app does: the loader fills the defaults in, then the panel
# opens on what it stored.
set ::engines(list) {}
source $::enginesFile
set f [panel 5 Hand]
checkEq "the panel shows the depth from the file" [$f.text.limitdepth get] 30
checkEq "and the time cap" [$f.text.limitmovetime get] 500
set before [fileText]
typeAndLeave $f limitdepth 30
typeAndLeave $f limitmovetime 500
checkEq "an untouched hand-edited value is not rewritten" [fileText] $before
check "and the file still reads as it was typed" \
    [string match {*Limits {movetime 500 depth 30}*} [fileText]]

file delete -force $::enginesFile

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
