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
    dict set sets $id [dict create sources $sources paths $paths parent $parent \
        created [clock seconds]]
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
#   The record, or "" when the set has been closed.
proc ::searchsets::Get {id} {
    variable sets
    if {![dict exists $sets $id]} { return "" }
    return [dict get $sets $id]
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

# ::searchsets::Close id
#   Forget the set and give its filters back.
proc ::searchsets::Close {id} {
    variable sets
    set sources [::searchsets::Sources $id]
    dict unset sets $id
    foreach src $sources {
        lassign $src base filter
        catch { sc_filter release $base $filter }
    }
    ::notify::SearchSetsChanged
    return
}

# ::searchsets::Changed
#   Tell the windows that list sets; they redraw from ::searchsets::List.
proc ::searchsets::Changed {} {
    ::notify::SearchSetsChanged
    return
}
