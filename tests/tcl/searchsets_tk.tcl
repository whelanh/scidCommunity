#!/usr/bin/env wish
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# searchsets_tk.tcl -- the Sets tab of the database selector, under Tk.
#
#   wish tests/tcl/searchsets_tk.tcl
#   xvfb-run -a wish tests/tcl/searchsets_tk.tcl
#
# searchsets.tcl proves the data: what a set owns, what it answers, and how a
# search starts from it. This harness proves the tab a user picks a set on:
# a row per open set with the selection it came from and its game count, the
# tab following a set that closes, and "Search this set" handing the search
# window a selection that names both the databases and the set.

set fails 0
set checks 0
proc check {label cond {detail ""}} {
    incr ::checks
    if {$cond} {
        puts "  ok   $label"
    } else {
        incr ::fails
        if {$detail eq {}} {
            puts "  FAIL $label"
        } else {
            puts "  FAIL $label -- $detail"
        }
    }
}
proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "got '$got' want '$want'"
}

set root [file normalize [file join [file dirname [info script]] .. ..]]

# ------------------------------------------------------------------ stubs --
# The dialog is built by dbselect, which asks the program for its databases and
# for the tr() catalogue; neither is what is under test here.
namespace eval ::win {}
proc ::win::createDialog {w} { toplevel $w }
proc ::win::isDocked {w} { return {} }
proc tr {key args} { 
    switch -- $key {
        SearchSetName { return "View %s \u00b7 %s" }
    }
    return $key
}
# The set names itself by its databases' file names, which the program answers
# for a database handle.
namespace eval ::file {}
proc ::file::BaseName {base} {
    return [expr {$base == 1 ? "MyGames.si5" : "Caro.si4"}]
}
proc menuUpdateBases {} {}
namespace eval ::notify {}
proc ::notify::SearchSetsChanged {} {}
namespace eval ::options {}
# options.store only sets a default when the variable is absent, as the real one
# does: startup has restored the saved values before a module registers.
proc ::options.store {varname {default ""}} {
    if {![info exists $varname]} { set $varname $default }
}
namespace eval ::utils {}
proc ::utils::thousands {n {limit 0}} { return $n }
namespace eval ::dbselect {}
source [file join $root tcl searchsets.tcl]

# The sets are stubbed: what is under test is the tab, not how a search made one.
namespace eval ::searchsets {
    variable sets [dict create \
        set1 [dict create sources {{1 f1} {2 f2}} paths {/g/MyGames.si5 /g/Caro.si4} \
                  parent "" created 0] \
        set2 [dict create sources {{1 f3}} paths {/g/MyGames.si5} \
                  parent set1 created 0]]
    variable next 2
}
# The registry is faked here, so its handles are too: what this harness checks
# is the tab, not whether the databases behind it are still open.
proc ::searchsets::Alive {ids} { return 1 }
proc ::searchsets::Games {id} { return [expr {$id eq "set1" ? 1234 : 7}] }
proc ::searchsets::Summary {id} {
    return [expr {$id eq "set1" ? "2 databases" : "1 database"}]
}

source [file join $root tcl dbselect.tcl]

# dbselect, with just enough of the program around it: no databases to list, so
# the tab under test is the only thing with a row in it.
proc ::dbselect::Available {} { return {} }
proc ::dbselect::Scan {dir {depth 1}} { return {} }
proc ::dbselect::PresetNames {} { return {} }

# ------------------------------------------------------------------ tests --
puts "\n== a row for every open set =="
set ::sel [dict create kind databases paths {}]
set ::ran 0
::dbselect::Open ::sel -command { incr ::ran }
update idletasks
set st .dbselect.nb.sets.tree
check "the selector has a Sets tab" [expr {[winfo exists $st] ? 1 : 0}] 1
checkEq "one row per set, in the order they were made" \
    [$st children {}] {set1 set2}
checkEq "a row names the view, then its databases" \
    [$st set set1 set] "View 1 \u00b7 MyGames.si5 +1"
checkEq "and how many games it holds" [$st set set1 games] 1234

puts "\n== the tab follows a set that closes =="
::searchsets::Close set2
::dbselect::RedrawSets
checkEq "the closed set is gone" [$st children {}] set1

puts "\n== Search this set hands over the set and its databases =="
$st selection set set1
::dbselect::UseSet
checkEq "the window's selection names the set" [dict get $::sel id] set1
checkEq "and the databases it was searched over" \
    [dict get $::sel paths] {/g/MyGames.si5 /g/Caro.si4}
checkEq "the window is told to search again" $::ran 1
checkEq "and the dialog is gone" [winfo exists .dbselect] 0

# What is chosen here is what the next search starts from: the set, not the
# databases it was searched over.
checkEq "the last selection is the set" [dict get $::dbselect::lastSelection id] set1
checkEq "so the next window starts from it" [dict get [::dbselect::LastOrDefault] id] set1
checkEq "with the databases still named" \
    [dict get [::dbselect::LastOrDefault] paths] {/g/MyGames.si5 /g/Caro.si4}

# A set id saved by an earlier run can name an unrelated set in this one.
set saved $::dbselect::lastSelection
dict set ::dbselect::lastSelection session other-run
checkEq "an id from another run is not believed" \
    [dict get [::dbselect::LastOrDefault] kind] databases
set ::dbselect::lastSelection $saved

# Picking databases is the way to start a new set, so it drops the set.
::dbselect::Remember [dict create kind databases paths {/g/Other.si5}]
checkEq "picking databases forgets the set" \
    [dict exists $::dbselect::lastSelection id] 0
checkEq "and the next window starts from them" \
    [dict get [::dbselect::LastOrDefault] paths] /g/Other.si5

puts "\n$::checks checks, $::fails failures"
exit [expr {$::fails ? 1 : 0}]
