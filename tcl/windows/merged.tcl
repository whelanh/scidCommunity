###
### windows/merged.tcl: one game list over several databases.
###
### The window is deliberately not a copy of the single-database game list: it
### owns a source list (base + filter per database) and takes every row's
### database from the row itself, so no action can be applied to the wrong base
### by falling back to "the current database". Paging, ordering and the cursor
### live in ::mergedlist; this file is the list, the headings and the actions.
###

namespace eval ::merged {
    variable win .mergedWin
    # Row ids are "<base>:<index>", where index is "gamenum_ply".
    # Columns: tag -> {field sortchar heading width anchor}
    variable columns {
        db    {db    "" Database  80  w}
        num   {num   "" Number     60  e}
        white {white w  White     150  w}
        welo  {welo  W  Rating     55  e}
        black {black b  Black     150  w}
        belo  {belo  B  Rating     55  e}
        result {result r Result    50  w}
        moves {moves m  Moves      55  e}
        date  {date  d  Date       85  w}
        event {event e  Event     150  w}
    }
    variable sortCol date
    variable sortDesc 1
}

# ::merged::Open ?selection?
#   Opens the merged list over a database selection (the dict the selector
#   writes). Without one, over the selection the last search used. Databases
#   that are not open are opened first, as a search does.
proc ::merged::Open {} {
    variable win
    variable sortCol
    variable sortDesc

    if {[winfo exists $win]} {
        catch { raise $win }
        return
    }

    set selection [::dbselect::LastOrDefault]
    set paths [expr {[dict exists $selection paths] ? [dict get $selection paths] : {}}]
    if {[llength $paths] < 1} {
        tk_messageBox -parent . -icon info -title scidCommunity \
            -message [::tr DBSelectNone]
        return
    }
    # Resolve answers a dict, not a list: lassign would take the keys.
    set resolved [::dbselect::Resolve $selection]
    set ids [dict get $resolved ids]
    set failed [dict get $resolved failed]
    ::search::reportOpenFailures_ $win $failed
    if {[llength $ids] < 1} { return }

    set sources {}
    foreach base $ids { lappend sources [list $base dbfilter [sc_base numGames $base]] }

    ::win::createWindow $win [::tr MergedListTitle] 640x320

    set f [ttk::frame $win.body]
    pack $f -fill both -expand 1

    ttk::treeview $f.list -columns [dict keys $::merged::columns] -show headings \
        -selectmode extended
    foreach tag [dict keys $::merged::columns] {
        lassign [dict get $::merged::columns $tag] field sortchar heading width anchor
        $f.list heading $tag -text [::tr $heading] \
            -command [list ::merged::SortBy $win $tag]
        $f.list column $tag -width $width -anchor $anchor -stretch 0
    }
    $f.list column white -stretch 1
    $f.list column black -stretch 1
    $f.list column event -stretch 1
    ttk::scrollbar $f.ys -orient vertical -command [list $f.list yview]
    $f.list configure -yscrollcommand [list $f.ys set]
    grid $f.list -row 0 -column 0 -sticky nsew
    grid $f.ys -row 0 -column 1 -sticky ns
    grid rowconfigure $f 0 -weight 1
    grid columnconfigure $f 0 -weight 1

    ttk::frame $win.foot
    pack $win.foot -fill x
    ttk::label $win.foot.status -anchor w
    ttk::button $win.foot.prev -text [::tr MergedPrev] -command [list ::merged::Step $win -1]
    ttk::button $win.foot.next -text [::tr MergedNext] -command [list ::merged::Step $win 1]
    pack $win.foot.status -side left -padx 6
    pack $win.foot.next $win.foot.prev -side right -padx 4

    set ::merged::sources($win) $sources
    set ::merged::page($win) 100
    set ::merged::state($win) \
        [::mergedlist::Create $sources [::merged::Criteria] $::merged::page($win)]
    set ::merged::first($win) 0

    bind $win <Destroy> [list apply {{w} {
        if {$w eq $::merged::win} { ::merged::Close }
    }} $win]

    bind $f.list <Double-1> [list ::merged::LoadGame $win]
    bind $f.list <Return> [list ::merged::LoadGame $win]
    bind $f.list <Prior> [list ::merged::Step $win -1]
    bind $f.list <Next> [list ::merged::Step $win 1]

    ::merged::Recreate $win
    focus $f.list
}

# ::merged::Criteria
#   The sort criteria string for the current column and direction.
proc ::merged::Criteria {} {
    variable sortCol
    variable sortDesc
    lassign [dict get $::merged::columns $sortCol] field ch heading width anchor
    if {$ch eq ""} { return "d-" }
    return "$ch[string index "+-" $sortDesc]"
}

# ::merged::SortBy win tag
#   Clicking a heading orders the list by it; clicking the same heading again
#   reverses it. A heading whose field cannot be merged says so instead of
#   ordering the list differently from the databases.
proc ::merged::SortBy {win tag} {
    variable sortCol
    variable sortDesc
    lassign [dict get $::merged::columns $tag] field ch heading width anchor
    if {$ch eq ""} { return }
    if {$tag eq $sortCol} {
        set sortDesc [expr {!$sortDesc}]
    } else {
        set sortCol $tag
        set sortDesc 1
    }
    ::merged::Recreate $win
}

# ::merged::Recreate win
#   New criteria means new sort caches: one per database, released when the
#   window closes. Then the first page.
proc ::merged::Recreate {win} {
    set crit [::merged::Criteria]
    if {![::mergedlist::Sortable $crit]} {
        set crit "d-"
    }
    foreach base [::merged::Bases] {
        catch { sc_base sortcache $base create $crit }
    }
    set ::merged::crit($win) $crit
    set ::merged::state($win) \
        [::mergedlist::Create $::merged::sources($win) $crit $::merged::page($win)]
    ::merged::Show $win {::mergedlist::Page}
}

# ::merged::Step win dir
#   Previous or next page.
proc ::merged::Step {win dir} {
    if {$dir > 0} {
        ::merged::Show $win {::mergedlist::Page}
    } else {
        ::merged::Show $win {::mergedlist::Previous}
    }
}

# ::merged::Show win op
#   Runs a cursor operation and draws what it returned. "Previous" returns a
#   cursor rather than rows, so the page is produced from it.
proc ::merged::Show {win op} {
    set state $::merged::state($win)
    if {$op eq "::mergedlist::Page"} {
        lassign [::mergedlist::Page $state] rows state
    } else {
        set prev [::mergedlist::Previous $state]
        if {![llength $prev]} { return }
        set state $prev
        lassign [::mergedlist::Page $state] rows state
    }
    set ::merged::state($win) $state
    set ::merged::rows($win) $rows
    ::merged::Draw $win $rows
}

# ::merged::Draw win rows
proc ::merged::Draw {win rows} {
    set list $win.body.list
    $list delete [$list children {}]
    foreach row $rows {
        lassign $row base idx ginfo deleted
        set id "$base:$idx"
        $list insert {} end -id $id -values [list \
            [::file::BaseName $base] \
            [lindex $idx 0] \
            [lindex $ginfo 3] [lindex $ginfo 4] \
            [lindex $ginfo 5] [lindex $ginfo 6] \
            [lindex $ginfo 1] [lindex $ginfo 2] \
            [lindex $ginfo 7] [lindex $ginfo 8]]
        if {$deleted eq "D"} { $list item $id -tags deleted }
    }
    set total 0
    foreach src $::merged::sources($win) { incr total [lindex $src 2] }
    $win.foot.status configure -text [format [::tr MergedStatus] \
        [llength $::merged::sources($win)] $total [llength $rows]]
}

# ::merged::LoadGame win
#   Loads the game the selected row names, from the database the row names.
proc ::merged::LoadGame {win} {
    set list $win.body.list
    set sel [$list selection]
    if {![llength $sel]} { return }
    lassign [split [lindex $sel 0] ":"] base idx
    lassign [split $idx "_"] gnum ply
    ::file::SwitchToBase $base 0
    catch { ::game::Load $gnum $ply }
}

# ::merged::Bases
proc ::merged::Bases {{win ""}} {
    if {$win eq ""} { set win $::merged::win }
    set out {}
    foreach src $::merged::sources($win) { lappend out [lindex $src 0] }
    return $out
}

# ::merged::Close
#   Releases the sort caches the window created for its databases.
proc ::merged::Close {} {
    variable win
    if {![info exists ::merged::crit($win)]} { return }
    foreach base [::merged::Bases] {
        catch { sc_base sortcache $base release $::merged::crit($win) }
    }
}
