# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# dbselect_tk.tcl -- the database selector window under real Tk.
#
#   wish tests/tcl/dbselect_tk.tcl
#   xvfb-run -a wish tests/tcl/dbselect_tk.tcl   (no display)
#
# dbselect.tcl (run by the binary) proves what the selector reads. This one
# proves the window: the rows and their status, ticking a row, the footer's
# disabled OK, presets (prefilled name, replace, apply) and the selection the
# dialog writes back.

set fails 0
set checks 0
proc check {label cond {detail ""}} {
    incr ::checks
    if {$cond} {
        puts "  ok   $label"
    } else {
        incr fails
        if {$detail eq ""} { puts "  FAIL $label" } else { puts "  FAIL $label -- $detail" }
    }
}
proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "got '$got' want '$want'"
}

# --------------------------------------------------------------- environment --
# options.store sets a default ONLY when the variable is not there: startup has
# already restored the saved value by the time a module registers its own.
proc ::options.store {varname {default ""}} {
    if {![info exists $varname]} { set $varname $default }
}
proc ::tr {tag args} {
    # The real catalogue is checked by dbselect.tcl's run; here the keys are
    # enough, except the ones whose text the checks read.
    switch -- $tag {
        DBSelectNone { return "No database selected" }
        DBSelectOne  { return "%s (Database %s)" }
        DBSelectMany { return "%s databases — %s not open" }
        DBSelectPicked { return "%s selected — %s not open" }
        SelectDatabases { return "Databases" }
        DBStatusOpen { return "Open #%s" }
        DBStatusClosed { return "Not open" }
        clipbase { return "Clipbase" }
        Database { return "Database" }
    }
    return $tag
}
namespace eval ::win {}
proc ::win::createDialog {w args} { toplevel $w }
proc ::setTitle {w title} { wm title $w $title }
proc dialogbutton {w args} { return [eval [list ttk::button $w] $args] }
proc ::packdlgbuttons {args} {}
namespace eval ::utils {}
proc ::utils::thousands {n args} { return $n }
set ::dialogs {}
proc tk_messageBox {args} { lappend ::dialogs $args; return yes }

# Two open databases and one file in the bases folder. The open ones answer
# through the same identity the selector uses.
proc sc_info {what} {
    if {$what eq "clipbase"} { return 12 }
    return ""
}
proc sc_base {command args} {
    switch -- $command {
        current  { return 1 }
        list     { return {1 12} }
        filename { return [expr {[lindex $args 0] == 1 ? "path1" : "<clipbase>"}] }
        inUse    { return 1 }
        numGames { return [expr {[lindex $args 0] == 1 ? 120 : 0}] }
        extra    { return {} }
        memory   { return {index 6720 names 400 filters 15 sortCaches 0 total 7135} }
        describe { return {Scid5 100 ""} }
    }
    return ""
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl dbselect.tcl]

set dir [file join [pwd] dbselect-tk-fixture]
file delete -force $dir
file mkdir $dir
close [open [file join $dir gamma.si5] w]
set ::scidBasesDir $dir

# --------------------------------------------------------------------- tests --
puts "\n== the window builds =="
set selection [dict create kind databases paths [list "path1"]]
::dbselect::Open selection
set w .dbselect
update idletasks
check "the dialog exists" [winfo exists $w]
check "it has a notebook" [winfo exists $w.nb]
checkEq "the tab is the database list" [$w.nb tab $w.nb.databases -text] Databases
check "the tree lists three rows: two open, one file" \
    [expr {[llength [$w.nb.databases.tree children {}]] == 3}] \
    [$w.nb.databases.tree children {}]
check "the presets row is there" [winfo exists $w.nb.databases.preset.combo]

set tv $w.nb.databases.tree
set openRow ""
set fileRow ""
foreach row [$tv children {}] {
    if {[$tv set $row status] eq "Open #1"} { set openRow $row }
    if {[$tv set $row folder] eq "bases/"} { set fileRow $row }
}
check "an open row says which slot it is" [expr {$openRow ne ""}]
check "the clipbase is one row" [expr {[lsearch -exact [$tv children {}] "<clipbase>"] >= 0}]
check "a file row is marked not open" \
    [expr {[$tv set $fileRow status] eq "Not open"}]

puts "\n== ticking rows =="
::dbselect::ClearSelection
update idletasks
checkEq "Clear leaves nothing selected" [llength [::dbselect::SelectedKeys]] 0
checkEq "and OK is disabled" [$w.foot.ok cget -state] disabled
checkEq "the footer count says so" [$w.foot.count cget -text] "No database selected"

# Click the file row where it is drawn.
lassign [$tv bbox $fileRow] fx fy fw fh
::dbselect::Click [expr {$fx + 5}] [expr {$fy + $fh / 2}]
update idletasks
checkEq "a click ticks the row" [llength [::dbselect::SelectedKeys]] 1
checkEq "OK is enabled again" [$w.foot.ok cget -state] normal
checkEq "the foot counts the selection" [$w.foot.count cget -text] "1 selected — 1 not open"

::dbselect::Click [expr {$fx + 5}] [expr {$fy + $fh / 2}]
checkEq "a second click unticks it" [llength [::dbselect::SelectedKeys]] 0

# The keyboard ticks through the list: redrawing must not throw the focus away,
# or Space works once and then nothing.
$tv focus $fileRow
::dbselect::ToggleFocus
update idletasks
checkEq "Space ticks the focused row" [llength [::dbselect::SelectedKeys]] 1
checkEq "and the focus stays on it" [$tv focus] $fileRow

puts "\n== All open =="
::dbselect::SelectAllOpen
update idletasks
checkEq "All open ticks both open databases" [llength [::dbselect::SelectedKeys]] 2
checkEq "and counts the closed one" [$w.foot.count cget -text] "2 selected — 0 not open"

puts "\n== presets =="
set combo $w.nb.databases.preset.combo
::dbselect::PromptSavePreset
update idletasks
set d .dbselect_save
check "the save dialog asks for a name" [winfo exists $d]
checkEq "the name is prefilled from the selection" [$d.entry get] "Clipbase + path1"
$d.entry delete 0 end
$d.entry insert 0 "Open pair"
::dbselect::UpdateReplaceNote $d.entry $d.note
$d.ok invoke
update idletasks
check "the preset is stored" [expr {[dict exists $::dbselect::presets "Open pair"]}]
checkEq "and the combo shows it" [$combo get] "Open pair"
checkEq "the combo lists it" [lindex [$combo cget -values] 0] "Open pair"

# Saving the same name again replaces rather than duplicating.
::dbselect::SelectAllOpen
::dbselect::PromptSavePreset
$d.entry delete 0 end
$d.entry insert 0 "Open pair"
::dbselect::UpdateReplaceNote $d.entry $d.note
checkEq "an existing name is reported before Save" [$d.note cget -text] DBPresetReplace
$d.ok invoke
checkEq "one preset, not two" [llength [::dbselect::PresetNames]] 1

::dbselect::PresetApply "Open pair"
update idletasks
checkEq "applying the preset ticks its databases" [llength [::dbselect::SelectedKeys]] 2

puts "\n== delete =="
$combo set "Open pair"
::dbselect::PromptDeletePreset
checkEq "delete asks first" [llength $::dialogs] 1
checkEq "and the preset is gone" [llength [::dbselect::PresetNames]] 0

puts "\n== asked for the databases alone, for a view that has them already =="
# What editing a view's membership asks for: one list, no strip, the view's own
# databases ticked to begin with, and OK only once the ticks mean something else.
set memberSel [dict create kind databases paths {path1}]
set ::applied ""
::dbselect::Open memberSel -tabs databases -select {path1} -requirechange 1 \
    -title "Databases · View 4" -command {set ::applied 1}
update idletasks
check "the window is open" [winfo exists $w]
check "with no notebook" [expr {![winfo exists $w.nb]}]
check "the list is the window's own" [winfo exists $w.databases.tree]
checkEq "and the title names the view it edits" [wm title $w] \
    "scidCommunity: Databases · View 4"
checkEq "what the caller named is ticked" [llength [::dbselect::SelectedKeys]] 1
checkEq "the presets row is kept" [expr {[winfo exists $w.databases.preset.combo] ? 1 : 0}] 1
checkEq "OK is off while nothing has changed" [$w.foot.ok cget -state] disabled
# Return reaches Accept where the button is greyed out: the rule holds there too.
::dbselect::Accept
update idletasks
check "Return on an unchanged selection applies nothing" [expr {[winfo exists $w]}]
checkEq "and runs no callback" $::applied ""
set otherRow ""
foreach row [$w.databases.tree children {}] {
    if {$row ne [::dbselect::CanonKey path1]} { set otherRow $row; break }
}
::dbselect::Toggle $otherRow
update idletasks
checkEq "a change turns OK on" [$w.foot.ok cget -state] normal
::dbselect::Toggle $otherRow
update idletasks
checkEq "and taking it back turns OK off again" [$w.foot.ok cget -state] disabled
::dbselect::Toggle $otherRow
::dbselect::Accept
update idletasks
checkEq "OK applies a changed selection" $::applied 1
checkEq "the ticked pair is the selection" [llength [dict get $memberSel paths]] 2

puts "\n== a membership edit is not a choice the next window starts from =="
# OK in the picker remembers the databases as the next window's start. Editing a
# view's membership is a change to that view, so the remembered selection stays
# what the last pick of databases was.
set ::dbselect::lastSelection [dict create kind databases paths {path1}]
set ::applied ""
set memberSel [dict create kind databases paths {path1}]
::dbselect::Open memberSel -tabs databases -select {path1} -requirechange 1 \
    -remember 0 -command {set ::applied 1}
update idletasks
set otherRow ""
foreach row [$w.databases.tree children {}] {
    if {$row ne [::dbselect::CanonKey path1]} { set otherRow $row; break }
}
::dbselect::Toggle $otherRow
update idletasks
::dbselect::Accept
update idletasks
checkEq "the edit was applied" $::applied 1
checkEq "the selection it produced is the ticks" [llength [dict get $memberSel paths]] 2
checkEq "and what the next window starts from is untouched" \
    [dict get $::dbselect::lastSelection paths] {path1}

puts "\n== the dialog belongs to the window that asked for it =="
::dbselect::ClearSelection
toplevel .owner
wm geometry .owner 400x300+40+40
set ownerSel [dict create kind databases paths [list "path1"]]
set ::fired ""
::dbselect::Open ownerSel -parent .owner -command {set ::fired 1}
update idletasks
checkEq "the dialog is a transient of the owner" [wm transient $w] .owner
# Tick whatever is on the list and press OK: the callback is what redraws the
# owner, so it must run after the selection, not when the dialog opened.
checkEq "nothing has run yet" $::fired ""
set firstRow [lindex [$tv children {}] 0]
if {![llength [::dbselect::SelectedKeys]]} { ::dbselect::Toggle $firstRow }
set wantPaths {}
foreach k [::dbselect::SelectedKeys] { lappend wantPaths [dict get $::dbselect::rows $k path] }
::dbselect::Accept
update idletasks
checkEq "OK runs the callback" $::fired 1
checkEq "after the selection was written" [dict get $ownerSel paths] $wantPaths
set ::fired ""
::dbselect::Open ownerSel -parent .owner -command {set ::fired 1}
update idletasks
destroy $w
update idletasks
checkEq "a cancel runs no callback" $::fired ""
destroy .owner

puts "\n== OK writes the selection back =="
::dbselect::Open selection
update idletasks
::dbselect::ClearSelection
set openKey [lindex [$tv children {}] 0]
::dbselect::Toggle $openKey
::dbselect::Accept
check "the dialog is closed" [expr {![winfo exists $w]}]
checkEq "the selection names the ticked database" [dict get $selection paths] $openKey
checkEq "and says what kind it is" [dict get $selection kind] databases
checkEq "the selection is remembered for the next search" \
    [dict get $::dbselect::lastSelection paths] $openKey

file delete -force $dir
if {$fails} {
    puts "\nFAILED $fails of $::checks checks"
    exit 1
}
puts "\n$::checks checks, 0 failures"
exit 0
