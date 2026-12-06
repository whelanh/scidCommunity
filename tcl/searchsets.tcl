###
### searchsets.tcl: the results of a search over several databases, kept while
### the session runs.
###
### A search on one database leaves its result in that database's filter, and
### there is one such filter per database. A search on several databases has no
### single home, so its result is a *set*: one filter per source database, held
### by the set rather than left in the database, and a record of which search
### produced it and over what.
###
### Sets are ephemeral. Nothing is written to the options file, nothing survives
### the session, and closing a set releases its filters - the memory they hold is
### one byte per game per source, so a set over a six-million-game database costs
### about six megabytes while it is open and nothing after.
###
### They are kept rather than recomputed because a set answers "what did that
### search find" after later searches have overwritten the databases' filters,
### and because refining one has to act on exactly the games it found, not on
### whatever those databases hold now.

namespace eval ::searchsets {
    # id -> {sources paths parent step ids created}, sources being
    # {{base filter} ...}, paths the selection it was searched over, kept so a
    # list can name it the way the selector names a selection, and step the
    # operation that made it ({op options hack invert native}, or "" for a set
    # made by something that is not a search). The step is what lets a database
    # added to the set later be brought up to the same result.
    variable sets [dict create]
    variable next 0
}

# ::searchsets::SamePath a b
#   Whether two recorded paths name the same database. Identity is the selector's
#   rule where the selector is loaded - it folds case the way the file system does
#   - and plain equality for a caller that drives the registry alone.
proc ::searchsets::SamePath {a b} {
    if {[llength [info commands ::dbselect::CanonKey]]} {
        return [expr {[::dbselect::CanonKey $a] eq [::dbselect::CanonKey $b]}]
    }
    return [expr {$a eq $b}]
}

# ::searchsets::Create sources ?paths? ?parent? ?step?
#   A new set over `sources` ({{base filter} ...}). The filters belong to the set
#   from here on: it releases them when it closes, and nothing else may. `paths`
#   is the selection the search ran over, for naming it; `parent` is the set it
#   refines, or ""; `step` is the operation that produced it. Returns the id.
proc ::searchsets::Create {sources {paths {}} {parent ""} {step ""}} {
    variable sets
    variable next
    incr next
    set id "set$next"
    # The handle a filter lives under is a pool slot, not an identity: the same
    # slot is handed to the next database opened. What each slot meant when the
    # set was made is recorded with it, so a set can tell whether its handles
    # still name the databases it was searched over.
    set ids [dict create]
    foreach src $sources {
        lassign $src base
        catch { dict set ids $base [::dbselect::PathOf $base] }
    }
    dict set sets $id [dict create sources $sources paths $paths parent $parent \
        step $step ids $ids created [clock seconds]]
    ::notify::SearchSetsChanged
    return $id
}

# ::searchsets::Step id
#   The operation that made the set, or "" when it was not made by a search.
proc ::searchsets::Step {id} {
    variable sets
    if {![dict exists $sets $id]} { return "" }
    set rec [dict get $sets $id]
    if {![dict exists $rec step]} { return "" }
    return [dict get $rec step]
}

# ::searchsets::Name id
#   How the set names itself now: its member databases and its number, because
#   two sets may hold the same databases and the first step can be removed while
#   the databases stay. "View 7 · megabase +3".
proc ::searchsets::Name {id} {
    set bases [::searchsets::Bases $id]
    if {![llength $bases]} { return "" }
    set head [lindex $bases 0]
    set name ""
    catch { set name [::file::BaseName $head] }
    if {$name eq ""} { set name [format "%s %s" [::tr Database] $head] }
    set rest [expr {[llength $bases] - 1}]
    if {$rest > 0} { append name " +$rest" }
    return [format [::tr SearchSetName] [::searchsets::Number $id] $name]
}

# ::searchsets::Number id
#   The number shown for a set: the number of the view it is shown in, or - for a
#   set no view has opened - its own place in the session, so the picker always
#   has something to name it by.
proc ::searchsets::Number {id} {
    set n [::searchsets::Carried $id]
    if {$n ne ""} { return $n }
    return [string range $id 3 end]
}

# ::searchsets::Carried id
#   The number of the view this set belongs to, carried by the nearest set in its
#   chain - itself, or the one it refines - that a view was opened for. A refine
#   therefore keeps its view's number and shows newer results under the same
#   name, and a view keeps the name when it is closed and opened again. "" means
#   no view has ever shown this chain.
proc ::searchsets::Carried {id} {
    variable sets
    set seen {}
    while {1} {
        set rec [::searchsets::Get $id]
        if {$rec eq ""} { break }
        if {[dict exists $rec no]} { return [dict get $rec no] }
        set parent ""
        catch { set parent [dict get $rec parent] }
        if {$parent eq "" || [lsearch -exact $seen $parent] >= 0} { break }
        lappend seen $parent
        set id $parent
    }
    return ""
}

# ::searchsets::SetNumber id n
#   Says which view a set is shown in. Numbers belong to views, not to searches:
#   a refine adds a step to a view without taking a number of its own.
proc ::searchsets::SetNumber {id n} {
    variable sets
    if {![dict exists $sets $id]} { return 0 }
    dict set sets $id no $n
    return 1
}

# ::searchsets::Summary id
#   How the set names itself: the selection it was searched over, in the
#   selector's own words.
proc ::searchsets::Summary {id} {
    set rec [::searchsets::Get $id]
    if {$rec eq ""} { return "" }
    set paths [dict get $rec paths]
    if {[llength $paths]} { return [::dbselect::Summary [dict create paths $paths]] }
    return [format "%s %s" [llength [::searchsets::Bases $id]] [::tr Database]]
}

# ::searchsets::List
#   Ids, oldest first, so a tab lists them in the order they were made.
proc ::searchsets::List {} {
    variable sets
    return [lsort -dictionary [dict keys $sets]]
}

# ::searchsets::Get id
#   The record, or "" when the set has been closed or has gone stale.
proc ::searchsets::Get {id} {
    variable sets
    if {![dict exists $sets $id]} { return "" }
    set rec [dict get $sets $id]
    if {[dict exists $rec ids]} {
        set stale [::searchsets::Stale [dict get $rec ids]]
        if {[llength $stale]} {
            # The stale slots may already belong to other databases: their
            # filters are not ours to release. The rest still are.
            ::searchsets::Close $id $stale
            return ""
        }
    }
    return $rec
}

# ::searchsets::Alive ids
#   Whether every handle still names the database it did when the set was made.
#   A closed database hands its slot to the next one opened, and a search window
#   can hold a set across that, so this is checked wherever a set is used rather
#   than trusted to the paths that close a database.
proc ::searchsets::Alive {ids} {
    return [expr {![llength [::searchsets::Stale $ids]]}]
}

# ::searchsets::Stale ids
#   The handles that no longer name the database they did when the set was made:
#   their slot has been handed to something else, so the set cannot act on them.
proc ::searchsets::Stale {ids} {
    set stale {}
    foreach {base path} $ids {
        if {[catch {::dbselect::HandleForPath $path} now]} { continue }
        if {$now != $base} { lappend stale $base }
    }
    return $stale
}

# ::searchsets::Sources id
#   {{base filter} ...}: what the merged list and a refine both need.
proc ::searchsets::Sources {id} {
    set rec [::searchsets::Get $id]
    if {$rec eq ""} { return {} }
    return [dict get $rec sources]
}

# ::searchsets::Bases id
proc ::searchsets::Bases {id} {
    return [lmap src [::searchsets::Sources $id] {lindex $src 0}]
}

# ::searchsets::Games id
#   How many games the set holds, summed over its sources' filters.
proc ::searchsets::Games {id} {
    set n 0
    foreach src [::searchsets::Sources $id] {
        lassign $src base filter
        catch { incr n [sc_filter count $base $filter] }
    }
    return $n
}

# ::searchsets::Close id ?skipBase?
#   Forget the set and give its filters back. `skipBase` names a database whose
#   filter must not be released: it has been closed, so the handle no longer
#   means the database the filter belongs to.
proc ::searchsets::Close {id {skipBases {}}} {
    variable sets
    if {![dict exists $sets $id]} { return }
    set sources [dict get $sets $id sources]
    dict unset sets $id
    foreach src $sources {
        lassign $src base filter
        if {[lsearch -exact $skipBases $base] >= 0} { continue }
        catch { sc_filter release $base $filter }
    }
    ::notify::SearchSetsChanged
    return
}

# ::searchsets::CloseChain id
#   Closes the set of a view that is gone, and the sets it refined that nothing
#   else needs: a refine leaves its parent behind (the replay of a database added
#   later starts from it), and left there for good the parent would keep its
#   filters allocated and its view number taken after the view is closed. A
#   parent another set still refines stays.
proc ::searchsets::CloseChain {id} {
    variable sets
    while {$id ne ""} {
        set parent ""
        if {[dict exists $sets $id parent]} { set parent [dict get $sets $id parent] }
        ::searchsets::Close $id
        if {$parent eq "" || ![dict exists $sets $parent]} { break }
        set needed 0
        dict for {other rec} $sets {
            if {[dict exists $rec parent] && [dict get $rec parent] eq $parent} {
                set needed 1
                break
            }
        }
        # A view that shows the parent (a new-filter search forks a chain) keeps it.
        if {[info exists ::merged::views] && [dict exists $::merged::views $parent]} { set needed 1 }
        if {$needed} { break }
        set id $parent
    }
}

# ::searchsets::AddSource id base filter
#   A database joins the set with a filter of its own in it. Replaces the pair
#   when the base is already a member, so a repeat add cannot list it twice.
#   Returns 1 when the set changed.
proc ::searchsets::AddSource {id base filter} {
    variable sets
    if {![dict exists $sets $id]} { return 0 }
    set sources [dict get $sets $id sources]
    set out {}
    set replaced 0
    set old ""
    foreach src $sources {
        if {[lindex $src 0] == $base} {
            set old [lindex $src 1]
            lappend out [list $base $filter]
            set replaced 1
        } else {
            lappend out $src
        }
    }
    if {!$replaced} { lappend out [list $base $filter] }
    # The filter this source held is nobody's once it is replaced, unless it is
    # the one being handed back in.
    if {$replaced && $old ne "" && $old ne $filter} {
        catch { sc_filter release $base $old }
    }
    dict set sets $id sources $out
    catch { dict set sets $id ids $base [::dbselect::PathOf $base] }
    # The selection the set was searched over travels with it: a later refinement
    # resolves the set from these paths, and a database that joined later is not
    # in the ones the search started from.
    set path ""
    catch { set path [::dbselect::PathOf $base] }
    if {$path ne ""} {
        set paths [dict get $sets $id paths]
        set known 0
        foreach p $paths {
            if {[::searchsets::SamePath $p $path]} { set known 1; break }
        }
        if {!$known} {
            lappend paths $path
            dict set sets $id paths $paths
        }
    }
    ::notify::SearchSetsChanged
    return 1
}

# ::searchsets::PruneSource id base ?release?
#   One database leaves the set. `release` says whether its filter is the set's
#   to give back: it is when the database is still open (the user removed it),
#   and it is not when the database closed - the handle then names nothing, and
#   a slot the pool has already handed to another database would release that
#   one's filter. A set that loses its last source closes. Returns 1 when the
#   set held that database.
proc ::searchsets::PruneSource {id base {release 1}} {
    variable sets
    if {![dict exists $sets $id]} { return 0 }
    set out {}
    set dropped ""
    foreach src [dict get $sets $id sources] {
        if {[lindex $src 0] == $base} {
            set dropped $src
        } else {
            lappend out $src
        }
    }
    if {$dropped eq ""} { return 0 }
    if {$release} {
        catch { sc_filter release [lindex $dropped 0] [lindex $dropped 1] }
    }
    dict set sets $id sources $out
    # The path this database was searched as leaves the selection with it, so a
    # later refinement does not try to resolve it again.
    set gone ""
    catch { set gone [dict get $sets $id ids $base] }
    catch { dict unset sets $id ids $base }
    if {$gone ne ""} {
        set paths {}
        foreach p [dict get $sets $id paths] {
            if {![::searchsets::SamePath $p $gone]} { lappend paths $p }
        }
        dict set sets $id paths $paths
    }
    # The last source going takes the set with it: a set with no databases has
    # no filters, no games and nothing left to name.
    if {![llength $out]} {
        ::searchsets::Close $id
    } else {
        ::notify::SearchSetsChanged
    }
    return 1
}

# ::searchsets::BaseClosed base
#   A source database was closed. Its handle is a slot the pool hands to the next
#   database opened, so that member can no longer be named: it is pruned, and the
#   filters the set still holds in the other databases stay right where they are.
#   The set closes only when it has no sources left.
#
#   This reads the stored record rather than ::searchsets::Get on purpose: the
#   close hook runs after the handle is gone, so the staleness check would read
#   every set holding it as wholly stale - the bug this replaces, where one
#   database closing closed the whole set.
proc ::searchsets::BaseClosed {base} {
    variable sets
    foreach id [lsort -dictionary [dict keys $sets]] {
        foreach src [dict get $sets $id sources] {
            if {[lindex $src 0] == $base} {
                ::searchsets::PruneSource $id $base 0
                break
            }
        }
    }
    return
}

# ::searchsets::Changed
#   Tell the windows that list sets; they redraw from ::searchsets::List.
proc ::searchsets::Changed {} {
    ::notify::SearchSetsChanged
    return
}
