#!/usr/bin/env wish
# Copyright (C) 2026
# SPDX-License-Identifier: GPL-2.0-or-later
#
# quickfind_prefs_tk.tcl -- Misc. page of the Preferences dialog: the Quick Find
# placement toggle and its description.
#
#   xvfb-run -a wish tests/tcl/quickfind_prefs_tk.tcl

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

proc tr {tag args} {
    if {[llength $args]} { return [lindex $args 0] }
    if {$tag eq "OptionsMisc"} { return "Misc." }
    if {$tag eq "OptionsQuickFindOwnRow"} {
        return "Place Quick Find bar on its own row"
    }
    if {$tag eq "OptionsQuickFindOwnRowDesc"} {
        return "Show the Quick Find search bar on a separate row below the menu bar instead of beside Help in the top bar."
    }
    return $tag
}

set ::autosave_opt {}
proc ::options.store {varname {default ""}} {
    if {![info exists $varname]} { set $varname $default }
    if {[lsearch -exact $::autosave_opt $varname] < 0} {
        lappend ::autosave_opt $varname
    }
}

namespace eval ::win {}
proc ::win::createWindow {w title} { toplevel $w; return 1 }
proc ::win::makeVisible {w} {}
proc autoscrollBars {args} {}
proc ::applyThemeColor_background {w} {}
font create font_Regular -family TkDefaultFont -size 10
font create font_Small -family TkDefaultFont -size 9
set ::language E
array set ::menuLabel {E,ConfigureScid "Configure Scid"}

source [file join $root tcl tools quickfind_core.tcl]
source [file join $root tcl tools quickfind_ui.tcl]
source [file join $root tcl windows preferences.tcl]

set ::placementApplied 0
proc ::quickfind::ui::applyBarPlacement {} {
    incr ::placementApplied
}

# Stub the other preference pages; only the Misc page is under test.
proc chooseBoardColors {t} {}
proc ConfigToolbar {t} {}
proc configInformant {t} {}
proc configFICS {t} {}
namespace eval ::recentFiles {}
proc ::recentFiles::configure {t} {}
namespace eval ::utils::sound {}
proc ::utils::sound::OptionsDialog {t} {}
foreach page {fonts internationalization analysis moves gamelist search pgnExport} {
    proc ::preferences::$page {t} {}
}

puts "\nthe placement preference defaults and is saved"
checkEq "barInOwnRow is off by default (bar after Help)" \
    $::quickfind::barInOwnRow 0
check "barInOwnRow is registered for options.dat" \
    [expr {[lsearch -exact $::autosave_opt ::quickfind::barInOwnRow] >= 0}] 1

puts "\nthe Misc page"
ttk::frame .page
::preferences::misc .page
update

set cb .page.qfOwnRow
set desc .page.qfOwnRowDesc
check "the page has the own-row checkbutton" [winfo exists $cb] 1
checkEq "its label reads as named" [$cb cget -text] \
    "Place Quick Find bar on its own row"
checkEq "it is bound to barInOwnRow" [$cb cget -variable] \
    ::quickfind::barInOwnRow
checkEq "its command applies the placement live" [$cb cget -command] \
    ::quickfind::ui::applyBarPlacement
check "it starts unticked" [expr {![$cb instate selected]}] 1
check "the page has the description label" [winfo exists $desc] 1
checkEq "the description explains the toggle" [$desc cget -text] \
    "Show the Quick Find search bar on a separate row below the menu bar instead of beside Help in the top bar."
check "the description wraps in the page" \
    [expr {[$desc cget -wraplength] > 0 && [$desc cget -justify] eq "left"}]

set ::placementApplied 0
$cb invoke
checkEq "invoking stores barInOwnRow on" $::quickfind::barInOwnRow 1
checkEq "invoking applies the placement live" $::placementApplied 1
check "the toggle is ticked after invoking" [expr {[$cb instate selected]}] 1
$cb invoke
checkEq "invoking again stores barInOwnRow off" $::quickfind::barInOwnRow 0
checkEq "and applies the placement live again" $::placementApplied 2
destroy .page

puts "\nwhere the Misc page sits in the preferences list"
::preferences::Open
set w .preferences
update
set list $w.options.list
set values {}
foreach item [$list children {}] {
    lappend values [lindex [$list item $item -values] 0]
}
set iMisc [lsearch -exact $values "Misc."]
check "the preferences list includes Misc." [expr {$iMisc >= 0}] "values=$values"
checkEq "Misc. is the last page" $iMisc [expr {[llength $values] - 1}]
$list selection set $iMisc
update
set page $w.c.f.$iMisc
check "choosing Misc. shows the Misc page" \
    [expr {[winfo manager $page] ne ""}] 1
check "the Misc page exposes the Quick Find toggle" \
    [winfo exists $page.qfOwnRow] 1
destroy $w

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
