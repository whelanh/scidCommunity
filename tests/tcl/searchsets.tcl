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
proc tr {key args} {
    if {$key eq "SearchSetName"} { return "View %s \u00b7 %s" }
    return $key
}
namespace eval ::file {}
proc ::file::BaseName {base} { return "db$base" }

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
            # A count that says which database and which filter it came from:
            # one number for every filter would let a count be stored under the
            # wrong database and still read back as the expected value.
            lassign $args base
            dict set ::filters $id [expr {100 * $base + $::nextFilter}]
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
checkEq "and how many games it holds" [::searchsets::Games $id] \
    [expr {[sc_filter count 1 $a] + [sc_filter count 2 $b]}]
checkEq "and it names the selection it came from" [::searchsets::Summary $id] "2 databases"
checkEq "the id carries its place in the session" [::searchsets::Number $id] 1
checkEq "creating a set tells the windows that list them" $::notifyCount 1

puts "\n== a refine records what it refined =="
set c [sc_filter new 1]
set refined [::searchsets::Create [list [list 1 $c]] {/db/one.si5} $id]
checkEq "the new set is its own" [::searchsets::List] {set1 set2}
checkEq "and points at the set it came from" \
    [dict get [::searchsets::Get $refined] parent] $id

puts "\n== a refine copies the ground it rewinds to =="
# The level the new chain starts from is a filter of its own, copied when the
# set is made: the parent's chain can be edited afterwards and this one still
# rewinds to what the parent held at the fork.
set seedFilters [lmap e [::searchsets::Levels $refined 1] {
    expr {[lindex $e 0] eq "own" ? [lindex $e 1] : [continue]}
}]
checkEq "the set holds one level of its own, the ground it starts from" \
    [llength $seedFilters] 1
check "and it is not the parent's result" \
    [expr {[lindex $seedFilters 0] ne [lindex [::searchsets::Sources set1] 0 1]}] 1

puts "\n== closing a set gives its filters back, once =="
::searchsets::Close $refined
checkEq "the set is gone" [::searchsets::List] set1
checkEq "its filter and its copy were released" $::released \
    [list [list 1 $c] [list 1 [lindex $seedFilters 0]]]
checkEq "the set it refined still holds its own" \
    [llength [::searchsets::Sources set1]] 2
::searchsets::Close $refined
checkEq "closing it twice releases nothing more" [llength $::released] 2

puts "\n== a search starts from the set's filter in that database =="
set ::search::target_(.w) [dict create kind set id set1 paths {/db/one.si5 /db/two.si5}]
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
checkEq "and released both of its filters" [llength $::released] 4

puts "\n== a set closed under a search window stops naming one =="
# A window that still points at a closed set would search nothing at all: the
# set has no filters, so every database would be filtered out of the run.
set ::search::target_(.stale) [dict create kind set id setGone paths {/db/one.si5}]
checkEq "a set that no longer exists is not a target" \
    [::search::targetSet_ .stale] ""
checkEq "and the window goes back to its own selection" \
    [expr {[dict exists $::search::target_(.stale) id] ? "still there" : "cleared"}] cleared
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
set ::search::target_(.r) [dict create kind set id $refineSet paths {/db/one.si5 /db/two.si5}]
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

puts "\n== a set names itself by its databases and its number =="
# The number is what tells two sets over the same databases apart, and the first
# database plus a count is what says which databases they are.
set n1 [::searchsets::Create [list [list 1 f20] [list 2 f21]] {<memory:1> <memory:2>}]
checkEq "the name is the view and its databases" [::searchsets::Name $n1] \
    "View [::searchsets::Number $n1] \u00b7 db1 +1"
set n2 [::searchsets::Create [list [list 2 f22]] {<memory:2>}]
checkEq "a single database is named alone" [::searchsets::Name $n2] \
    "View [::searchsets::Number $n2] \u00b7 db2"
check "two sets over the same databases have different names" \
    [expr {[::searchsets::Name $n1] ne [::searchsets::Name $n2]}] 1
# A refine adds a step to a view, so the step answers with the view's number and
# a window showing it keeps the name the reader learned. The number is written on
# the set when a view opens for it; a step never takes one of its own.
::searchsets::SetNumber $n1 3
set n3 [::searchsets::Create [list [list 1 f23]] {<memory:1>} $n1]
checkEq "a step answers with its view's number" [::searchsets::Number $n3] 3
set deeper [::searchsets::Create [list [list 1 f24]] {<memory:1>} $n3]
checkEq "and so does a step of a step" \
    [::searchsets::Number $deeper] [::searchsets::Number $n1]
checkEq "the description still follows the databases" \
    [lindex [split [::searchsets::Name $deeper] "\u00b7"] 1] " db1"
checkEq "of each step, not of the view's first" \
    [lindex [split [::searchsets::Name $n1] "\u00b7"] 1] " db1 +1"
::searchsets::Close $n3
::searchsets::Close $deeper

::searchsets::Close $n1

puts "\n== closing a view gives back the sets it refined =="
set p1 [::searchsets::Create [list [list 1 f40]] {<memory:1>}]
set c1 [::searchsets::Create [list [list 1 f41]] {<memory:1>} $p1]
set c2 [::searchsets::Create [list [list 1 f42]] {<memory:1>} $p1]
::searchsets::CloseChain $c1
check "a parent another set still refines stays" \
    [expr {[lsearch -exact [::searchsets::List] $p1] >= 0}] 1
::searchsets::CloseChain $c2
check "and goes with the last one that needed it" \
    [expr {[lsearch -exact [::searchsets::List] $p1] < 0}] 1
::searchsets::Close $n2

puts "\n== a database joins and leaves the set =="
set join [::searchsets::Create [list [list 1 f30]] {<memory:1>}]
set ::released {}
check "a database can be added" [::searchsets::AddSource $join 2 f31] 1
checkEq "and it is a source of the set" [::searchsets::Sources $join] \
    [list [list 1 f30] [list 2 f31]]
checkEq "the view's name counts it" [::searchsets::Name $join] \
    "View [::searchsets::Number $join] \u00b7 db1 +1"
check "adding it again replaces rather than duplicates" \
    [expr {[llength [::searchsets::Sources $join]]}] 2
::searchsets::AddSource $join 2 f32
checkEq "the second add is the source now" [lindex [::searchsets::Sources $join] 1] \
    [list 2 f32]
# A member the reader removes is still open, so its filter is the set's to give
# back - unlike one whose database has closed.
check "removing a member says it did" [::searchsets::PruneSource $join 2 1] 1
checkEq "the member is gone" [::searchsets::Sources $join] [list [list 1 f30]]
checkEq "and its filters came back" $::released [list [list 2 f31] [list 2 f32]]
check "removing a member the set does not hold does nothing" \
    [expr {[::searchsets::PruneSource $join 2 1] == 0}] 1
check "removing the last member closes the set" \
    [expr {[::searchsets::PruneSource $join 1 1] == 1 && [llength [::searchsets::List]] == 0}] 1
checkEq "and gives its filter back" [lindex $::released end] [list 1 f30]

puts "\n== a closed database is pruned, not a reason to close the set =="
# A handle is a slot the pool hands to the next database opened, so the member
# whose database closed cannot be named any more - but the set's other filters
# are still the databases they were taken from.
set a2 [sc_filter new 3]
set b2 [sc_filter new 4]
set c2 [sc_filter new 4]
set keep [::searchsets::Create [list [list 4 $c2]] {<memory:4>}]
set pruned [::searchsets::Create [list [list 3 $a2] [list 4 $b2]] \
    {<memory:3> <memory:4>}]
set ::released {}
::searchsets::BaseClosed 3
checkEq "the set keeps the database that is still open" [::searchsets::Bases $pruned] 4
checkEq "and only that one is left" [::searchsets::Sources $pruned] [list [list 4 $b2]]
checkEq "nothing is released into a handle that now means nothing" $::released {}
check "the set is still listed" \
    [expr {[lsearch -exact [::searchsets::List] $pruned] >= 0}] 1
checkEq "a set that did not use it is untouched" [::searchsets::Bases $keep] 4
# Its last database going takes the set with it, and the filter that was in it
# is not released: the handle no longer names that database.
::searchsets::BaseClosed 4
checkEq "the set with no databases left is gone" [::searchsets::List] {}
checkEq "and nothing was released for a database that closed" $::released {}

# A parent with two steps in its chain: the child keeps the levels below its
# own step as refs, and only the one at the leaf it starts from is copied.
proc refineParent {src level1 level2} {
    set id [::searchsets::Create [list [list 1 $src]] {} "" \
        [list "" {moves {e4} wb 0} {} 0 0]]
    # A chain node, as the stack module writes one: the searchsets harness runs
    # without the stack module loaded, so the shape is spelled out here.
    ::searchsets::SetStack $id [concat [::searchsets::Stack $id] \
        [list [list s and [list and {moves {d4} wb 0} {} 0 0] 0]]]
    ::searchsets::SetLevels $id 1 [list [list db dbfilter] [list own $level1] \
        [list own $level2]]
    return $id
}

puts "\n== a set that refines another does not own its levels =="
# The levels a refine inherits are the parent's filters. If the child held them
# as its own it would release them when it closed, and the parent would be left
# rewinding to a filter that no longer exists - or to a slot the pool had handed
# to another database.
set pset [refineParent f40 f41 f42A]
set cset [::searchsets::Create [list [list 1 f42]] {} $pset \
    [list and {moves {e4} wb 0} {} 0 0]]
checkEq "the child reads the parent's level" \
    [lindex [::searchsets::Levels $cset 1] 1] [list ref $pset f41]
set ::released {}
::searchsets::Close $cset
check "the child does not release the parent's level filter" \
    [expr {[lsearch -exact $::released [list 1 f41]] < 0}] 1
::searchsets::Close $pset
checkEq "the parent releases it, once" \
    [llength [lsearch -all -exact $::released [list 1 f41]]] 1

puts "\n== a set that closes hands its inherited levels on as copies =="
# And when the parent goes first, the child must still be able to rewind: the
# level it read from the parent is copied into the child's own record.
set p2set [refineParent f50 f51 f52A]
set c2set [::searchsets::Create [list [list 1 f52]] {} $p2set \
    [list and {moves {e4} wb 0} {} 0 0]]
set ::released {}
::searchsets::Close $p2set
set entry [lindex [::searchsets::Levels $c2set 1] 1]
checkEq "the level the child had from the parent is its own copy now" \
    [lindex $entry 0] "own"
check "and it is not the filter that was released" \
    [expr {[lindex $entry 1] ne "f51"}] 1

puts "\n== a reset search starts a chain with no levels of its own =="
# A reset (IGNORE) search is a new chain of one step. Inheriting the parent's
# levels would leave history for steps this chain does not have, and the next
# replay would count to the wrong step.
set rparent [::searchsets::Create [list [list 1 f60]]]
::searchsets::SetLevels $rparent 1 [list [list db dbfilter] [list own f61]]
set rchild [::searchsets::Create [list [list 1 f62]] {} $rparent \
    [list reset {moves {e4} wb 0} {} 0 0]]
checkEq "the reset set's chain is the one step" \
    [llength [::searchsets::Stack $rchild]] 1
checkEq "and its levels are the database, nothing more" \
    [::searchsets::Levels $rchild 1] {{db dbfilter}}
set ::released {}
::searchsets::Close $rchild
check "the parent's level filter is untouched" \
    [expr {[lsearch -exact $::released [list 1 f61]] < 0}] 1

puts "\n== a count belongs to a database, not to the slot it was read in =="
set mf1 [sc_filter new 1]
set mf2 [sc_filter new 2]
set m1 [::searchsets::Create \
    [list [list 1 $mf1] [list 2 $mf2]] {/db/one.si5 /db/two.si5}]
# The count is read when the set is made, so a view that has only just opened
# shows its number instead of counting on the first redraw.
checkEq "a new set has its count from the start" \
    [::searchsets::Count $m1 2] [sc_filter count 2 $mf2]
check "and each database has its own number" \
    [expr {[::searchsets::Count $m1 1] != [::searchsets::Count $m1 2]}] 1
::searchsets::PruneSource $m1 2 0
checkEq "the database that left took its count with it" [::searchsets::Count $m1 2] ""
set mf3 [sc_filter new 2]
::searchsets::AddSource $m1 2 $mf3
checkEq "and a database that joins is counted where it joins" \
    [::searchsets::Count $m1 2] [sc_filter count 2 $mf3]
::searchsets::Close $m1

puts "\n$::checks checks, $::fails failures"
exit [expr {$::fails ? 1 : 0}]

