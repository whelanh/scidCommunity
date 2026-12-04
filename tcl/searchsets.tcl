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
    # id -> {sources paths parent created}, sources being {{base filter} ...} and
    # paths the selection it was searched over, kept so the list can name it the
    # way the selector names a selection.
    variable sets [dict create]
    variable next 0
}

# ::searchsets::Create sources ?paths? ?parent?
#   A new set over `sources` ({{base filter} ...}). The filters belong to the set
#   from here on: it releases them when it closes, and nothing else may. `paths`
#   is the selection the search ran over, for naming it; `parent` is the set it
#   refines, or "". Returns the id.
proc ::searchsets::Create {sources {paths {}} {parent ""}} {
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
        ids $ids created [clock seconds]]
    ::notify::SearchSetsChanged
    return $id
}

# ::searchsets::Number id
#   The set's place in the session, for a list that must name it: set3 is 3.
proc ::searchsets::Number {id} {
    return [string range $id 3 end]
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

# ::searchsets::BaseClosed base
#   A source database was closed. Its handle is a slot the pool hands to the next
#   database opened, so a set that holds one can no longer name its own filters:
#   it is dropped, and the filters it still holds in the other databases are
#   released now, while those handles are still the databases they belong to.
proc ::searchsets::BaseClosed {base} {
    foreach id [::searchsets::List] {
        foreach src [::searchsets::Sources $id] {
            if {[lindex $src 0] == $base} {
                ::searchsets::Close $id [list $base]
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
