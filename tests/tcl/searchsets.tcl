# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# searchsets.tcl -- sets: the result of a search over several databases.
#
#   tclsh tests/tcl/searchsets.tcl
#
# A set owns one filter per source database and gives them back when it closes,
# so the checks are about ownership (nothing released twice, nothing released
# that was not the set's), about what a set can be asked (its bases, its games),
# and about the two seams a search uses: which filter to start from in a base,
# and which set a window is refining.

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

# ------------------------------------------------------------------ stubs --
namespace eval ::notify {}
proc ::notify::SearchSetsChanged {} { incr ::notifyCount }
namespace eval ::dbselect {}
# A handle is a slot the next database opened inherits, so a set records the
# identity each slot had. These stubs make a path name that identity, and let a
# test close one.
set ::closedPaths {}
proc ::dbselect::PathOf {base} { return "<memory:$base>" }
proc ::dbselect::HandleForPath {path} {
    if {[lsearch -exact $::closedPaths $path] >= 0} { return 0 }
    if {[string match "<memory:*>" $path]} { return [string range $path 8 end-1] }
    return 0
}
proc ::dbselect::Summary {selection} {
    return "[llength [dict get $selection paths]] databases"
}
proc tr {key args} { return $key }

# A filter store: new hands out ids per base, count is what a set holds.
set ::filters [dict create]
set ::released {}
set ::nextFilter 0
proc sc_filter {sub args} {
    switch -- $sub {
        new {
            lassign $args base
            incr ::nextFilter
            set id "f$::nextFilter"
            dict set ::filters $id 42
            return $id
        }
        release {
            lassign $args base id
            lappend ::released [list $base $id]
            dict unset ::filters $id
            return ""
        }
        count {
            lassign $args base id
            if {![dict exists $::filters $id]} { error "no such filter $id" }
            return [dict get $::filters $id]
        }
        copy { return "" }
    }
    return ""
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl searchsets.tcl]
namespace eval ::search {
    variable target_
}
source [file join $root tcl search search.tcl]

# ------------------------------------------------------------------ tests --
puts "\n== a set is the filters a search left behind =="
set a [sc_filter new 1]
set b [sc_filter new 2]
set id [::searchsets::Create [list [list 1 $a] [list 2 $b]] {/db/one.si5 /db/two.si5}]
checkEq "the set is listed" [::searchsets::List] set1
checkEq "it knows its databases" [::searchsets::Bases $id] {1 2}
checkEq "and how many games it holds" [::searchsets::Games $id] 84
checkEq "and it names the selection it came from" [::searchsets::Summary $id] "2 databases"
checkEq "the id carries its place in the session" [::searchsets::Number $id] 1
checkEq "creating a set tells the windows that list them" $::notifyCount 1

puts "\n== a refine records what it refined =="
set c [sc_filter new 1]
set refined [::searchsets::Create [list [list 1 $c]] {/db/one.si5} $id]
checkEq "the new set is its own" [::searchsets::List] {set1 set2}
checkEq "and points at the set it came from" \
    [dict get [::searchsets::Get $refined] parent] $id

puts "\n== closing a set gives its filters back, once =="
::searchsets::Close $refined
checkEq "the set is gone" [::searchsets::List] set1
checkEq "its filter was released" $::released [list [list 1 $c]]
checkEq "the set it refined still holds its own" \
    [llength [::searchsets::Sources set1]] 2
::searchsets::Close $refined
checkEq "closing it twice releases nothing more" [llength $::released] 1

puts "\n== a search starts from the set's filter in that database =="
set ::search::target_(.w) [dict create paths {/db/one.si5 /db/two.si5} set set1]
checkEq "the window knows which set it refines" [::search::targetSet_ .w] set1
checkEq "and searches inside the set's filter" [::search::srcFilter_ .w 1] $a
checkEq "for every database of the set" [::search::srcFilter_ .w 2] $b
checkEq "a database outside the set contributes nothing" \
    [::search::srcFilter_ .w 7] ""

set ::search::target_(.v) [dict create paths {/db/one.si5}]
checkEq "a window with no set searches its databases' filters" \
    [::search::targetSet_ .v] ""
checkEq "which is the database's own filter" [::search::srcFilter_ .v 1] dbfilter

::searchsets::Close set1
checkEq "closing the last set leaves the list empty" [::searchsets::List] {}
checkEq "and released both of its filters" [llength $::released] 3

puts "\n== a set closed under a search window stops naming one =="
# A window that still points at a closed set would search nothing at all: the
# set has no filters, so every database would be filtered out of the run.
set ::search::target_(.stale) [dict create paths {/db/one.si5} set setGone]
checkEq "a set that no longer exists is not a target" \
    [::search::targetSet_ .stale] ""
checkEq "and the window goes back to its own selection" \
    [expr {[dict exists $::search::target_(.stale) set] ? "still there" : "cleared"}] cleared
checkEq "so its search covers the databases it was given" \
    [::search::withinSet_ .stale {1 2}] {1 2}

puts "\n== a refine stays inside the databases the set reached =="
# A database the set never reached - the run was stopped, or it would not open -
# must contribute nothing to a refine: its own filter holds games the set never
# found, and a search there would add them to the result.
set f1 [sc_filter new 1]
set f2 [sc_filter new 2]
set refineSet [::searchsets::Create [list [list 1 $f1] [list 2 $f2]] \
    {/db/one.si5 /db/two.si5}]
set ::search::target_(.r) [dict create paths {/db/one.si5 /db/two.si5} set $refineSet]
checkEq "only the set's own databases are searched" \
    [::search::withinSet_ .r {1 2 7}] {1 2}
checkEq "a database the set does not hold is left out" \
    [::search::withinSet_ .r {7}] {}
set ::search::target_(.p) [dict create paths {/db/one.si5 /db/two.si5}]
checkEq "a window with no set searches every database it was given" \
    [::search::withinSet_ .p {1 2 7}] {1 2 7}
::searchsets::Close $refineSet

puts "\n== a set whose handle no longer names its database is gone =="
# The close hook covers the paths that close a database through the program, but
# a handle is reused by whoever opens next, so a set checks what its handles mean
# where it is used rather than trusting the close to have told it.
set live [::searchsets::Create [list [list 5 f9]] {<memory:5>}]
checkEq "the set is there while its database is" [::searchsets::Bases $live] 5
set ::released {}
lappend ::closedPaths "<memory:5>"
checkEq "a set whose slot was taken over reads as no set" [::searchsets::Get $live] ""
checkEq "and its filter in the slot that was taken over is not released there" \
    $::released {}

check "and it is dropped from the list" \
    [expr {[lsearch -exact [::searchsets::List] $live] < 0}] 1
checkEq "its filters are not counted against another database" \
    [::searchsets::Games $live] 0

puts "\n== a set goes when a database it holds goes =="
# A handle is a slot: the pool hands it to the next database opened, so a set
# that kept one would later release another database's filter.
set a2 [sc_filter new 3]
set b2 [sc_filter new 4]
set c2 [sc_filter new 4]
set keep [::searchsets::Create [list [list 4 $c2]] {/db/four.si5}]
set doomed [::searchsets::Create [list [list 3 $a2] [list 4 $b2]] \
    {/db/three.si5 /db/four.si5}]
set ::released {}
::searchsets::BaseClosed 3
checkEq "the set that used the closed database is gone" \
    [::searchsets::List] $keep
checkEq "and its other filter was given back while it was still that database" \
    $::released [list [list 4 $b2]]
checkEq "a set that did not use it is untouched" \
    [::searchsets::Bases $keep] 4
::searchsets::Close $keep
checkEq "closing the survivor releases only its own" [llength $::released] 2

puts "\n$::checks checks, $::fails failures"
exit [expr {$::fails ? 1 : 0}]
