# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# search_prefs_tk.tcl -- the Search page of the preferences dialog, under Tk.
#
#   wish tests/tcl/search_prefs_tk.tcl
#   xvfb-run -a wish tests/tcl/search_prefs_tk.tcl   (no display)
#
# The Search page holds two switches: search windows stay above the main window
# (default on) and close after a search (default off). Both persist through
# options.store, the page sits between Game list and PGN Export in the
# preferences list, and every catalogue carries the labels. The scid
# environment is stubbed; nothing here touches a database.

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
set root [file normalize [file join [file dirname [info script]] .. ..]]
proc tr {tag args} {
    array set m {
        OptionsBoard "Chessboard"
        OptionsAnalysis "Analysis"
        OptionsFonts "Fonts"
        OptionsToolbar "Toolbar"
        OptionsInternationalization "Internationalization"
        OptionsRecent "Recent files"
        OptionsSounds "Sounds"
        OptionsMoves "Moves"
        OptionsGamelist "Game list"
        OptionsSearch "Search"
        OptionsPGNExport "PGN Export"
        ConfigureInformant "Informant"
        OptionsFICS "FICS"
        OptionsSearchKeepAbove "Keep search windows above the main window"
        OptionsSearchCloseAfter "Close a search window after a search"
    }
    if {[info exists m($tag)]} { return $m($tag) }
    return $tag
}

# options.store registers a default and its variable in ::autosave_opt, the list
# options.tcl writes back to options.dat.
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
set ::language E
array set ::menuLabel {E,ConfigureScid "Configure Scid"}

source [file join $root tcl search search.tcl]
source [file join $root tcl windows preferences.tcl]

# The other pages are stubbed: this harness is about the Search page and where
# it sits in the dialog's list.
proc chooseBoardColors {t} {}
proc ConfigToolbar {t} {}
proc configInformant {t} {}
proc configFICS {t} {}
namespace eval ::recentFiles {}
proc ::recentFiles::configure {t} {}
namespace eval ::utils::sound {}
proc ::utils::sound::OptionsDialog {t} {}
foreach page {fonts internationalization analysis moves gamelist pgnExport} {
    proc ::preferences::$page {t} {}
}

# ----------------------------------------------------------------- defaults --
puts "\nthe two search preferences"
checkEq "keep search windows above the main window is on by default" \
    $::search::keepAbove 1
checkEq "close a search window after a search is off by default" \
    $::search::closeAfterSearch 0
check "the keep-above setting is registered for options.dat" \
    [expr {[lsearch -exact $::autosave_opt ::search::keepAbove] >= 0}] 1
check "the close-after-search setting is registered too" \
    [expr {[lsearch -exact $::autosave_opt ::search::closeAfterSearch] >= 0}] 1

# ---------------------------------------------------------------- build page --
puts "\nthe Search page"
ttk::frame .page
::preferences::search .page
update

set kb .page.keepAbove
set cb .page.closeAfter
check "the page has a keep-above checkbutton" [winfo exists $kb] 1
checkEq "its label reads as named" [$kb cget -text] \
    "Keep search windows above the main window"
checkEq "it is bound to the keep-above preference" \
    [$kb cget -variable] ::search::keepAbove
checkEq "its command applies the switch to open windows" \
    [$kb cget -command] ::search::keepAboveApply
check "and starts ticked" [expr {[$kb instate selected]}] 1
check "the page has a close-after-search checkbutton" [winfo exists $cb] 1
checkEq "its label reads as named" [$cb cget -text] \
    "Close a search window after a search"
checkEq "it is bound to the close-after-search preference" \
    [$cb cget -variable] ::search::closeAfterSearch
check "and starts unticked" [expr {![$cb instate selected]}] 1
$kb invoke
checkEq "toggling the keep-above switch stores it off" $::search::keepAbove 0
$kb invoke
checkEq "and back on" $::search::keepAbove 1
$cb invoke
checkEq "toggling the close switch stores it on" $::search::closeAfterSearch 1
$cb invoke
checkEq "and back off" $::search::closeAfterSearch 0
# The switch acts on the search windows already open, not only on the next one:
# a window that registered in ::search::dbase_ (every search window does) is
# made transient or a peer window when the switch is turned over.
toplevel .tstSearchWin
set ::search::dbase_(.tstSearchWin) {}
$kb invoke
checkEq "turning keep-above off makes an open search window a peer window" \
    [wm transient .tstSearchWin] ""
$kb invoke
checkEq "and turning it back on makes it transient to the main window" \
    [wm transient .tstSearchWin] .
unset -nocomplain ::search::dbase_(.tstSearchWin)
destroy .tstSearchWin
destroy .page

# ----------------------------------------------------------- page placement --
puts "\nwhere the page sits in the preferences list"
::preferences::Open
set w .preferences
update
set list $w.options.list
set values {}
foreach item [$list children {}] {
    lappend values [lindex [$list item $item -values] 0]
}
set iGame [lsearch -exact $values "Game list"]
set iSearch [lsearch -exact $values "Search"]
set iPgn [lsearch -exact $values "PGN Export"]
check "the list names Game list, Search and PGN Export" \
    [expr {$iGame >= 0 && $iSearch >= 0 && $iPgn >= 0}] \
    "values=$values"
checkEq "Search is placed right after Game list" $iSearch [expr {$iGame + 1}]
checkEq "and right before PGN Export" $iPgn [expr {$iSearch + 1}]
$list selection set $iSearch
update
set page $w.c.f.$iSearch
check "choosing Search shows the Search page" \
    [expr {[winfo manager $page] ne ""}] 1
check "whose switches are the ones built above" \
    [expr {[winfo exists $page.keepAbove] && [winfo exists $page.closeAfter]}] 1
destroy $w

# --------------------------------------------------------------- catalogues --
puts "\nevery catalogue carries the Search page's strings"
# The keys a catalogue defines, read from the translate lines themselves: a
# substring test would take OptionsSearchKeepAbove as carrying OptionsSearch.
proc catalogueKeys {text} {
    set out [dict create]
    foreach line [split $text "\n"] {
        if {[regexp {^\s*translate\s+\S+\s+(\S+)(?:\s|$)} $line -> k]} {
            dict set out $k 1
        }
    }
    return $out
}
set probeKeys [catalogueKeys "translate D OptionsSearchKeepAbove {a}\ntranslate D OptionsSearchCloseAfter {b}\n"]
check "the catalogue reader needs the exact key, not a longer one it sits in" \
    [expr {[dict exists $probeKeys OptionsSearchKeepAbove] &&
           [dict exists $probeKeys OptionsSearchCloseAfter] &&
           ![dict exists $probeKeys OptionsSearch]}] 1
set missing {}
source [file join $root tests tcl lang_registry.tcl]
set langLegacy [legacyCatalogues]
foreach f [lsort [glob -nocomplain -directory [file join $root tcl lang] *.tcl]] {
    set name [file tail $f]
    # Not language files: the tools that maintain them; and the legacy catalogues
    # take no new keys (docs/TESTING.md).
    if {$name in {checklangs.tcl propagatelang.tcl removedeadlang.tcl removetoken.tcl} \
        || $name in $langLegacy} {
        continue
    }
    set fh [open $f r]
    fconfigure $fh -encoding utf-8
    set text [read $fh]
    close $fh
    set defined [catalogueKeys $text]
    foreach key {OptionsSearch OptionsSearchKeepAbove OptionsSearchCloseAfter} {
        if {![dict exists $defined $key]} { lappend missing "$name:$key" }
    }
}
checkEq "no catalogue is missing a Search page key" $missing ""

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
