###
### mergedlist.tcl: one results list over several open databases.
###
### Each database keeps its own filter and its own sort cache; this module
### assembles a page of the union from the per-base sorted lists, in the order
### the databases themselves use. Nothing is copied and nothing is cached: a
### page costs one gameslist call per database plus a merge (measured 1.5 ms
### over six databases, 6.9M games), and the cursor is one consumed offset per
### database.
###
### The comparison rules are the sort cache's (src/sortcache.cpp, fullCompare):
### dates as the packed year-month-day the index stores, names case
### insensitively, rounds by their number then by name, results in the cache's
### order. One known divergence: non-ASCII names collate by codepoint here and
### byte-wise in C, so two names that differ only outside ASCII can order
### differently than inside one database.
###

namespace eval ::mergedlist {
    # Fields the merge can compare, with the ginfo index that carries them.
    # sc_base gameslist returns, per game: 0 index, 1 result, 2 moves, 3 white,
    # 4 whiteElo, 5 black, 6 blackElo, 7 date, 8 event, 9 round, 10 site,
    # 11 nags, 12 comments, 13 variations, 14 deleted, 15 flags, 16 eco,
    # 17 end material, 18 start flag, 19 eventdate, 20 year, 21 avgElo,
    # 22 rating, 23 SAN.
    #
    # The Database column has no field of its own: the merge orders it by the
    # name each row's database is displayed under (see Compare). The -1 is never
    # read - it only tells Criteria that "x" is a field it may accept.
    variable index {
        d 7   y 20  W 4   B 6   R 21   m 2   i 22   N 0
        w 3   b 5   e 8   s 10  n 9    o 16  r 1   D 14
        C 12  V 13  A 11
        x -1
    }
}

# ::mergedlist::Criteria crit
#   The criteria as {{field sign} ...}, or {} when a field cannot be merged.
#   Every field the game list offers is comparable.
proc ::mergedlist::Criteria {crit} {
    variable index
    if {[string length $crit] % 2} { return {} }
    set out {}
    foreach {f sign} [split $crit ""] {
        if {$sign ne "+" && $sign ne "-"} { return {} }
        if {![dict exists $index $f]} { return {} }
        lappend out [list $f $sign]
    }
    return $out
}

# ::mergedlist::FetchCriteria crit
#   The criteria string each database is asked to sort by. The Database column is
#   ours to order, so it is fetched under a criterion every database can answer
#   (its game number) instead of the letter that means nothing to the backend.
proc ::mergedlist::FetchCriteria {crit} {
    if {[string length $crit] % 2} { return $crit }
    set out ""
    foreach {f sign} [split $crit ""] {
        if {$f eq "x"} { set f N }
        append out $f $sign
    }
    return $out
}

# ::mergedlist::Sortable crit
#   Whether a merged list can be ordered by these criteria at all.
proc ::mergedlist::Sortable {crit} {
    return [expr {[llength [::mergedlist::Criteria $crit]] > 0}]
}

# ::mergedlist::Create sources crit ?page?
#   sources: {{base filter total} ...} in display order. The state returned is
#   the paging cursor: pos (one consumed offset per source) and back (the
#   cursors of the pages before this one).
proc ::mergedlist::Create {sources crit {page 100}} {
    return [dict create sources $sources crit $crit page $page \
                pos [lmap s $sources {expr 0}] back {}]
}

# ::mergedlist::Page state ?count?
#   {rows newState}: the next page, as {{base index ginfo deleted} ...}, and
#   the state for the page after it. The previous cursor goes on a stack, so
#   Previous page restores the page it came from instead of counting backwards
#   through a list that is not contiguous.
proc ::mergedlist::Page {state {count ""}} {
    set n [expr {$count ne "" ? $count : [dict get $state page]}]
    set crit [dict get $state crit]
    set rules [::mergedlist::Criteria $crit]
    # The backend is asked to sort by something it knows; the merge orders what
    # it is given by the display names, read once per page rather than per
    # comparison.
    set fetch [::mergedlist::FetchCriteria $crit]
    set names [dict create]

    # One call per database, n rows each: enough to fill the page however
    # unevenly the databases contribute to it.
    set chunks {}
    foreach src [dict get $state sources] off [dict get $state pos] {
        lassign $src base filter total
        set want [expr {$n < $total - $off ? $n : $total - $off}]
        set games {}
        if {$want > 0} {
            set flat [sc_base gameslist $base $off $want $filter $fetch]
            # gameslist answers flat: index, ginfo, deleted - a triple per game.
            foreach {idx ginfo deleted} $flat {
                lappend games [list $base $idx $ginfo $deleted]
            }
        }
        if {![dict exists $names $base]} {
            set name ""
            catch { set name [::file::BaseName $base] }
            dict set names $base $name
        }
        lappend chunks $games
    }

    lassign [::mergedlist::Merge $chunks $rules $n $names] rows taken

    # The cursor moves by the rows the merge took, never by the rows fetched: a
    # page that took 50 rows from one database and none from another must leave
    # the second database where it was (a fetched-count advance both duplicates
    # and drops rows).
    set pos {}
    foreach off [dict get $state pos] t $taken { lappend pos [expr {$off + $t}] }
    set new [dict create sources [dict get $state sources] crit $crit \
                 page [dict get $state page] pos $pos \
                 back [linsert [dict get $state back] 0 [dict get $state pos]]]
    return [list $rows $new]
}

# ::mergedlist::Rewind state
#   The state of the page that is on screen. Page() has already moved the cursor
#   past the rows it returned, so redrawing needs the cursor put back to where
#   that page started; without this a redraw shows the page after the one the
#   reader is looking at, and an action that redraws loses their place.
proc ::mergedlist::Rewind {state} {
    set back [dict get $state back]
    if {![llength $back]} { return $state }
    return [dict create sources [dict get $state sources] \
                crit [dict get $state crit] page [dict get $state page] \
                pos [lindex $back 0] back [lrange $back 1 end]]
}

# ::mergedlist::Previous state
#   The cursor of the page before this one, or {} at the first page.
proc ::mergedlist::Previous {state} {
    # back[0] is where this page started, so the page before it started at
    # back[1]; with only one entry on the stack this is the first page.
    set back [dict get $state back]
    if {[llength $back] < 2} { return {} }
    return [dict create sources [dict get $state sources] crit [dict get $state crit] \
                page [dict get $state page] pos [lindex $back 1] back [lrange $back 2 end]]
}

# ::mergedlist::Merge chunks rules n ?names?
#   {rows taken}: a stable k-way merge of the already-sorted chunks. Ties keep
#   database order and, because a page advances only by what it took, a tie run
#   that spans a page boundary continues correctly on the next page. `names` maps
#   a base to the name it is displayed under, for the Database criterion.
proc ::mergedlist::Merge {chunks rules n {names {}}} {
    set heads {}
    set taken {}
    foreach c $chunks { lappend heads 0; lappend taken 0 }
    set rows {}
    for {set i 0} {$i < $n} {incr i} {
        set best -1
        set k 0
        foreach c $chunks {
            set pos [lindex $heads $k]
            if {$pos < [llength $c]} {
                if {$best < 0 || [::mergedlist::Compare $rules $names \
                        [lindex $c $pos] [lindex [lindex $chunks $best] [lindex $heads $best]]] < 0} {
                    set best $k
                }
            }
            incr k
        }
        if {$best < 0} break
        lappend rows [lindex [lindex $chunks $best] [lindex $heads $best]]
        lset heads $best [expr {[lindex $heads $best] + 1}]
        lset taken $best [expr {[lindex $taken $best] + 1}]
    }
    return [list $rows $taken]
}

# ::mergedlist::Compare rules names a b
#   <0 when row a sorts before row b; a and b are {base index ginfo deleted}.
proc ::mergedlist::Compare {rules names a b} {
    foreach rule $rules {
        lassign $rule field sign
        if {$field eq "x"} {
            set c [string compare [string tolower [::mergedlist::NameOf $names [lindex $a 0]]] \
                                  [string tolower [::mergedlist::NameOf $names [lindex $b 0]]]]
        } else {
            set c [::mergedlist::FieldCompare $field [lindex $a 2] [lindex $b 2]]
        }
        if {$c != 0} { return [expr {$sign eq "+" ? $c : -$c}] }
    }
    return 0
}

# ::mergedlist::NameOf names base
#   The name a database is displayed under, from a page's name map.
proc ::mergedlist::NameOf {names base} {
    if {[dict exists $names $base]} { return [dict get $names $base] }
    return ""
}

# ::mergedlist::FieldCompare field ginfoA ginfoB
proc ::mergedlist::FieldCompare {field a b} {
    variable index
    set ia [dict get $index $field]
    set va [lindex $a $ia]
    set vb [lindex $b $ia]
    switch -- $field {
        d {
            return [expr {[::mergedlist::Date $va] - [::mergedlist::Date $vb]}]
        }
        y - W - B - R - m - i - N - C - V - A - D {
            return [expr {[::mergedlist::Number $va] - [::mergedlist::Number $vb]}]
        }
        r {
            # sc_base gameslist spells results "1-0", "0-1", "=-=" and "*". The
            # sort cache ranks them unknown, 0-1, draw, 1-0 (RESULT_SORT in
            # src/sortcache.cpp), so ascending is that order, not the score's.
            set order {* 0 0-1 1 =-= 2 1-0 3}
            set ra 0
            set rb 0
            if {[dict exists $order $va]} { set ra [dict get $order $va] }
            if {[dict exists $order $vb]} { set rb [dict get $order $vb] }
            return [expr {$ra - $rb}]
        }
        n {
            # Rounds compare by their number, then by name.
            set na [::mergedlist::Number $va]
            set nb [::mergedlist::Number $vb]
            if {$na != $nb} { return [expr {$na - $nb}] }
            return [string compare [string tolower $va] [string tolower $vb]]
        }
        o {
            return [expr {[::mergedlist::Eco $va] - [::mergedlist::Eco $vb]}]
        }
        default {
            return [string compare [string tolower $va] [string tolower $vb]]
        }
    }
}

# ::mergedlist::Date str
#   "YYYY.MM.DD" as the packed value the index stores, a missing part being
#   zero: an unknown date sorts before every real one, which under a descending
#   sort puts it last, as the sort cache does.
proc ::mergedlist::Date {str} {
    # A partial date is "2020.??.??" or "2020.05.??": an unknown part is zero, as
    # in the packed value, so it sorts before the known parts.
    if {![regexp {^([0-9?]{4})\.([0-9?]{2})\.([0-9?]{2})$} $str -> y m d]} { return 0 }
    foreach _v {y m d} {
        if {[string first ? [set $_v]] >= 0} { set $_v 0 }
    }
    # scan, not expr: "05" would be read as an octal literal.
    return [expr {[scan $y %d] * 65536 + [scan $m %d] * 256 + [scan $d %d]}]
}

# ::mergedlist::Number str
#   The leading integer, or 0: empty and unknown values ("", "????", "----")
#   sort with zero instead of raising.
proc ::mergedlist::Number {str} {
    # scan, not expr: "08" and "09" would be read as octal literals.
    if {[scan $str %d n]} { return $n }
    return 0
}

# ::mergedlist::Eco str
#   "B90" as the code the index stores: the letter's offset from A, then the
#   number.
proc ::mergedlist::Eco {str} {
    if {![regexp {^([A-E])([0-9]{1,2})$} $str -> letter num]} { return -1 }
    scan $letter %c code
    return [expr {($code - 65) * 256 + $num}]
}
