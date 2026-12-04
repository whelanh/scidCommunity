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
        puts "  FAIL $label[expr {$detail eq {} ? {} : \" -- $detail\"}]"
    }
}
proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "got '$got' want '$want'"
}

# ------------------------------------------------------------------ stubs --
namespace eval ::notify {}
proc ::notify::SearchSetsChanged {} { incr ::notifyCount }
namespace eval ::dbselect {}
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
checkEq "and one outside it starts from the database's own" \
    [::search::srcFilter_ .w 7] dbfilter

set ::search::target_(.v) [dict create paths {/db/one.si5}]
checkEq "a window with no set searches its databases' filters" \
    [::search::targetSet_ .v] ""
checkEq "which is the database's own filter" [::search::srcFilter_ .v 1] dbfilter

::searchsets::Close set1
checkEq "closing the last set leaves the list empty" [::searchsets::List] {}
checkEq "and released both of its filters" [llength $::released] 3

puts "\n$::checks checks, $::fails failures"
exit [expr {$::fails ? 1 : 0}]
