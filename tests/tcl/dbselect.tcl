# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# dbselect.tcl -- the database selector's model, run by the binary.
#
#   ./scidCommunity tests/tcl/dbselect.tcl
#   xvfb-run -a ./scidCommunity tests/tcl/dbselect.tcl   (no display)
#
# The window itself is dbselect_tk.tcl. This one proves what the selector reads
# and writes: the folder listing (with the descriptions and game counts of
# databases that are not open), one row per file, the summary line, the resolve
# step that opens what a search needs, and the presets.

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl start.tcl]
set ::autoLoadBases {}

set ::checks 0
proc check {label got expected} {
    incr ::checks
    if {$got ne $expected} { error "$label: expected '$expected', got '$got'" }
    puts "  ok   $label"
}

set dir [file normalize [file join [pwd] dbselect-fixture]]
file delete -force $dir
file mkdir [file join $dir archive]
set ::scidBasesDir $dir

# Two databases in the folder, one of them also open, one in a subfolder, and a
# PGN base: PGN files are databases too.
sc_base create SCID5 [file join $dir alpha.si5]
sc_base extra 1 description "Alpha Base"
sc_base import 1 [file join $root tests tcl search_moves.pgn]
sc_base create SCID5 [file join $dir archive beta.si5]
sc_base import 2 [file join $root tests tcl search_moves.pgn]
sc_base close 2
file copy [file join $root tests tcl search_moves.pgn] [file join $dir moves.pgn]
# The extension is what decides, whatever its case: a case-sensitive file system
# has games.Pgn next to games.pgn.
file copy [file join $root tests tcl search_moves.pgn] [file join $dir "mixed.Pgn"]

set rows [::dbselect::Available]
set alphaKey [::dbselect::CanonKey [file join $dir alpha.si5]]
set betaKey [::dbselect::CanonKey [file join $dir archive beta.si5]]
set pgnKey [::dbselect::CanonKey [file join $dir moves.pgn]]
check "alpha is open" [expr {[dict get $rows $alphaKey open] > 0}] 1
check "beta is not open" [dict get $rows $betaKey open] 0
check "one row per file: the open alpha is not repeated" [dict size $rows] 5
check "a PGN with an upper-case extension is listed" \
    [dict exists $rows [::dbselect::CanonKey [file join $dir "mixed.Pgn"]]] 1
check "the description names the row" [dict get $rows $alphaKey name] "Alpha Base"
check "a closed database is named by its file" [dict get $rows $betaKey name] beta
check "a closed database reads its game count from the file" \
    [expr {[dict get $rows $betaKey games] > 0}] 1
check "its folder is relative to the bases folder" [dict get $rows $betaKey folder] "bases/archive/"
check "an open database reports a measured footprint" [dict get $rows $alphaKey source] measure
check "a closed one reports an estimate" [dict get $rows $betaKey source] estimate
check "an open database measures its footprint" \
    [expr {[dict get $rows $alphaKey memory] > 0}] 1
check "a closed database with games estimates one" \
    [expr {[dict get $rows $betaKey memory] > 0}] 1

# PGN bases: listed by the scan, formatted by the file name, and their counts
# stay unknown until the search opens them - describe reads a header that a PGN
# does not have.
check "the PGN file is a row" [dict exists $rows $pgnKey] 1
check "it is not open" [dict get $rows $pgnKey open] 0
check "its format comes from the extension" [dict get $rows $pgnKey format] PGN
check "its game count is unknown, not zero" [dict get $rows $pgnKey games] ""
check "its memory is unknown" [dict get $rows $pgnKey memory] ""
check "a PGN opens as the PGN base type" [::dbselect::FormatForFile [file join $dir moves.pgn]] PGN
set pgnSelection [dict create kind databases paths [list [file join $dir moves.pgn]]]
set wasCurrent [sc_base current]
set resolved [::dbselect::Resolve $pgnSelection]
check "a PGN selection resolves" [llength [dict get $resolved ids]] 1
check "nothing failed" [llength [dict get $resolved failed]] 0
check "the PGN base has its games" \
    [expr {[sc_base numGames [lindex [dict get $resolved ids] 0]] > 0}] 1
# The File menu tags a PGN with its icon; a search opening the same file must
# leave it looking the same in the Switcher.
check "the PGN carries the File menu's type tag" \
    [::dbselect::ExtraValue [lindex [dict get $resolved ids] 0] type] 3
check "current database restored after opening it" [sc_base current] $wasCurrent
sc_base close [lindex [dict get $resolved ids] 0]

set one [dict create kind databases paths [list [file join $dir alpha.si5]]]
check "summary of one" [::dbselect::Summary $one] "Alpha Base (Database 1)"
set two [dict create kind databases paths [list [file join $dir alpha.si5] [file join $dir archive beta.si5]]]
check "summary of two, one closed" [::dbselect::Summary $two] "2 databases — 1 not open"
check "summary of none" [::dbselect::Summary [dict create kind databases paths {}]] \
    [::tr DBSelectNone]

# Resolving opens the closed one, puts the current database back, keeps it open.
set wasCurrent [sc_base current]
set resolved [::dbselect::Resolve $two]
check "both resolved" [llength [dict get $resolved ids]] 2
check "nothing failed" [llength [dict get $resolved failed]] 0
check "current database restored" [sc_base current] $wasCurrent
check "beta is open now" [::dbselect::IsOpen [file join $dir archive beta.si5]] 1
check "and keeps its resolution" [::dbselect::HandleForPath [file join $dir archive beta.si5]] 2

set gone [dict create kind databases paths [list [file join $dir gone.si5]]]
set resolved [::dbselect::Resolve $gone]
check "a missing file is reported" [llength [dict get $resolved failed]] 1
check "a missing file resolves to nothing" [llength [dict get $resolved ids]] 0

# Presets: the default name joins the members with " + ".
check "default preset name" [::dbselect::DefaultPresetName \
    [list [file join $dir alpha.si5] [file join $dir archive beta.si5]]] \
    "Alpha Base + beta"

# A preset is read back in another session, so only identities that survive one
# are stored: an in-memory database's slot can belong to something else by then.
check "an in-memory member is not durable" \
    [::dbselect::DurablePaths [list "<memory:5>" "<clipbase>" [file join $dir alpha.si5]]] \
    [list "<clipbase>" [file join $dir alpha.si5]]
check "the clipbase is durable" [::dbselect::DurablePaths {<clipbase>}] {<clipbase>}

# Startup loads the options file before this module, so the module must not
# overwrite what was restored (a "variable presets {}" did).
set ::dbselect::presets {Restored {/x/a.si5}}
::options.store ::dbselect::presets
check "options.store keeps a restored preset" \
    [dict get $::dbselect::presets Restored] {/x/a.si5}
unset ::dbselect::presets
::options.store ::dbselect::presets
check "and supplies the default when nothing was restored" \
    [expr {[dict size $::dbselect::presets] == 0}] 1
dict set ::dbselect::presets "My set" [list [file join $dir alpha.si5] \
                                            [file join $dir archive beta.si5]]
check "the preset is listed" [lindex [::dbselect::PresetNames] 0] "My set"
check "the preset keeps its paths" [dict get $::dbselect::presets "My set"] \
    [list [file join $dir alpha.si5] [file join $dir archive beta.si5]]
dict unset ::dbselect::presets "My set"
check "a preset can be deleted" [::dbselect::PresetNames] {}

file delete -force $dir
puts "\n$::checks checks, 0 failures"
exit 0
