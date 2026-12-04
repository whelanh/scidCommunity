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
    # Row ids are "<base>:<gamenum>_<ply>".
    # Columns: tag -> {field sortchar heading width anchor}
    variable columns {
        db     {db     "" Database  80  w}
        num    {num    "" Number     60  e}
        white  {white  w  White     150  w}
        welo   {welo   W  Rating     55  e}
        black  {black  b  Black     150  w}
        belo   {belo   B  Rating     55  e}
        result {result r  Result     50  w}
        moves  {moves  m  Moves      55  e}
        date   {date   d  Date       85  w}
        event  {event  e  Event     150  w}
    }
    variable sortCol date
    variable sortDesc 1
    # A search that ran on several databases has no single list to show. The
    # merged window is what shows it by default; with this off, each database
    # gets its own game list, as a one-database search does.
    variable openOnMultiSearch 1
}

::options.store ::merged::openOnMultiSearch 1

# ::merged::Open
#   The menu entry: over the databases the last search used. Ones that are not
#   open are opened first, as a search does.
proc ::merged::Open {} {
    variable win

    if {[winfo exists $win]} {
        catch { raise $win }
        return
    }

    set selection [::dbselect::LastOrDefault]
    set paths [expr {[dict exists $selection paths] ? [dict get $selection paths] : {}}]
    if {![llength $paths]} {
        tk_messageBox -parent . -icon info -title scidCommunity \
            -message [::tr DBSelectNone]
        return
    }
    # Resolve answers a dict, not a list: lassign would take the keys.
    set resolved [::dbselect::Resolve $selection]
    set ids [dict get $resolved ids]
    ::search::reportOpenFailures_ $win [dict get $resolved failed]
    if {[llength $ids]} { ::merged::OpenBases $ids }
}

# ::merged::OpenOver bases
#   What a search over several databases opens: the handles it already has.
proc ::merged::OpenOver {bases} {
    if {[llength $bases] > 1} { ::merged::OpenBases $bases }
}

# ::merged::OpenBases bases
#   Builds the window - or rebuilds it over new databases - and shows the first
#   page.
proc ::merged::OpenBases {bases} {
    variable win

    if {[winfo exists $win]} { destroy $win }
    set sources {}
    foreach base $bases {
        lappend sources [list $base dbfilter [sc_base numGames $base]]
    }

    ::win::createWindow $win [::tr MergedListTitle] 800x400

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
    # What each handle named when the window opened: a handle is reused by
    # whoever opens next, so a row action checks it still names that file.
    set ::merged::names($win) {}
    foreach src $sources {
        set b [lindex $src 0]
        dict set ::merged::names($win) $b [::merged::NameOf $b]
    }
    set ::merged::page($win) 100
    set ::merged::state($win) \
        [::mergedlist::Create $sources [::merged::Criteria] $::merged::page($win)]

    bind $win <Destroy> [list apply {{w} {
        if {$w eq $::merged::win} { ::merged::Close }
    }} $win]
    bind $f.list <Double-1> [list ::merged::LoadGame $win]
    bind $f.list <Return> [list ::merged::LoadGame $win]
    bind $f.list <Prior> [list ::merged::Step $win -1]
    bind $f.list <Next> [list ::merged::Step $win 1]
    bind $f.list <Button-$::MB3> [list ::merged::Popup $win %X %Y]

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
#   reverses it.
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
    if {![::mergedlist::Sortable $crit]} { set crit "d-" }
    # The caches of the criteria being replaced are released, or every heading
    # clicked would leave a full sort cache per database until the window closes.
    if {[info exists ::merged::crit($win)] && $::merged::crit($win) ne $crit} {
        foreach base [::merged::Bases $win] {
            catch { sc_base sortcache $base release $::merged::crit($win) }
        }
    }
    foreach base [::merged::Bases $win] {
        catch { sc_base sortcache $base create $crit }
    }
    set ::merged::crit($win) $crit
    set ::merged::state($win) \
        [::mergedlist::Create $::merged::sources($win) $crit $::merged::page($win)]
    ::merged::Show $win page
}

# ::merged::Step win dir
proc ::merged::Step {win dir} {
    if {$dir > 0} {
        ::merged::Show $win page
    } else {
        ::merged::Show $win previous
    }
}

# ::merged::Show win op
#   Runs a cursor operation and draws what it returned. "previous" is a cursor
#   rather than a page, so the page is produced from it.
proc ::merged::Show {win op} {
    set state $::merged::state($win)
    if {$op eq "page"} {
        lassign [::mergedlist::Page $state] rows state
    } elseif {$op eq "redraw"} {
        # The page on screen again, from where it started: what an action that
        # changed the data under the list needs, so it does not jump a page on.
        lassign [::mergedlist::Page [::mergedlist::Rewind $state]] rows state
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
    # Re-selecting what survives the redraw keeps the keyboard where it was: an
    # action on a row must not also clear the selection the user just made.
    set keep [$list selection]
    $list delete [$list children {}]
    foreach row $rows {
        lassign $row base idx ginfo deleted
        set id "$base:$idx"
        $list insert {} end -id $id -values [list \
            [::file::BaseName $base] \
            [lindex [split $idx "_"] 0] \
            [lindex $ginfo 3] [lindex $ginfo 4] \
            [lindex $ginfo 5] [lindex $ginfo 6] \
            [lindex $ginfo 1] [lindex $ginfo 2] \
            [lindex $ginfo 7] [lindex $ginfo 8]]
        if {$deleted eq "D"} { $list item $id -tags deleted }
    }
    set still {}
    foreach id $keep {
        if {[$list exists $id]} { lappend still $id }
    }
    if {[llength $still]} { $list selection set $still }

    # The games the list holds are the filters' games, not the databases': a
    # search that matched a subset must say so. (The source's own total stays the
    # database size - it only bounds a page - so a filter that grows while the
    # window is open is still paged in full.)
    set total 0
    foreach src $::merged::sources($win) {
        lassign $src b f _t
        if {[catch { sc_filter count $b $f } n]} { set n [lindex $src 2] }
        incr total $n
    }
    $win.foot.status configure -text [format [::tr MergedStatus] \
        [llength $::merged::sources($win)] $total [llength $rows]]
}

# ::merged::Parts id
#   A row id "<base>:<gamenum>_<ply>" as a {base gamenum ply} triple. Rows are
#   passed around as ids on purpose: a list of one triple reads back as three
#   scalars, so a triple-list cannot survive a Tcl round trip.
proc ::merged::Parts {id} {
    lassign [split $id ":"] base idx
    lassign [split $idx "_"] gnum ply
    return [list $base $gnum $ply]
}

# ::merged::NameOf base
#   The file a database handle names now, or "" when it names nothing.
proc ::merged::NameOf {base} {
    if {[catch {sc_base filename $base} f]} { return "" }
    return $f
}

# ::merged::Selection win
#   The selected row ids, less the rows whose database was closed (and its handle
#   perhaps given to another) since the window opened: an action on those would
#   land in the wrong database.
proc ::merged::Selection {win} {
    set keep {}
    set stale 0
    foreach id [$win.body.list selection] {
        set base [lindex [::merged::Parts $id] 0]
        if {[info exists ::merged::names($win)] && [dict exists $::merged::names($win) $base]
                && [dict get $::merged::names($win) $base] eq [::merged::NameOf $base]} {
            lappend keep $id
        } else {
            set stale 1
        }
    }
    if {$stale} {
        tk_messageBox -parent $win -icon warning -type ok -title scidCommunity \
            -message "A database in this list was closed. Search again to refresh the list."
    }
    return $keep
}

# ::merged::LoadGame win
#   Loads the game the selected row names, from the database the row names.
proc ::merged::LoadGame {win} {
    set sel [::merged::Selection $win]
    if {![llength $sel]} { return }
    lassign [::merged::Parts [lindex $sel 0]] base gnum ply
    ::file::SwitchToBase $base 0
    catch { ::game::Load $gnum $ply }
}

# ::merged::PgnOf base gnum
#   One game as PGN text. sc_game reads the current database, so that is set
#   first; the caller puts it back.
proc ::merged::PgnOf {base gnum} {
    if {[sc_base current] != $base} { ::file::SwitchToBase $base 0 }
    # push/pop keep the base's current game, its unsaved edits and its number:
    # a bare load would replace the reader's game with the row's.
    sc_game push
    try {
        sc_game load $gnum
        return [sc_game pgn -width 75 -symbols $::pgn::symbolicNags \
            -indentVar $::pgn::indentVars -indentCom $::pgn::indentComments \
            -space $::pgn::moveNumberSpaces -format plain -column $::pgn::columnFormat \
            -markCodes $::pgn::stripMarks]
    } finally {
        sc_game pop
    }
}

# ::merged::Text rows
#   The PGN text of several rows, in list order, with the current database and
#   game put back afterwards: copying out of a merged list must not move the
#   reader to another database.
proc ::merged::Text {rows} {
    set was [sc_base current]
    set out {}
    try {
        foreach id $rows {
            lassign [::merged::Parts $id] base gnum ply
            lappend out [::merged::PgnOf $base $gnum]
        }
    } finally {
        catch { ::file::SwitchToBase $was 0 }
    }
    return $out
}

# ::merged::SetFlags win cmd
#   Delete (cmd=set) or undelete (cmd=unset) the selected rows, each in its own
#   database.
proc ::merged::SetFlags {win cmd} {
    set ids [::merged::Selection $win]
    if {![llength $ids]} { return }
    set touched {}
    set failed 0
    set why ""
    foreach id $ids {
        lassign [::merged::Parts $id] base gnum ply
        if {[catch { sc_base gameflag $base $gnum $cmd del } err]} {
            # A read-only database refuses the flag: say so rather than redraw as
            # though it had worked.
            incr failed
            set why $err
        }
        lappend touched $base
    }
    if {$failed} {
        tk_messageBox -parent $win -icon warning -type ok -title scidCommunity \
            -message "$failed of [llength $ids] games could not be changed: $why"
    }
    foreach base [lsort -unique $touched] { catch { ::notify::DatabaseModified $base } }
    ::merged::Show $win redraw
}

# ::merged::Copy win
#   The selected games to the clipboard as PGN text.
proc ::merged::Copy {win} {
    set rows [::merged::Selection $win]
    if {![llength $rows]} { return }
    clipboard clear
    clipboard append [join [::merged::Text $rows] "\n"]
}

# ::merged::Export win
#   The selected games to one PGN file, in the order the list shows them.
proc ::merged::Export {win} {
    set rows [::merged::Selection $win]
    if {![llength $rows]} { return }
    set fName [tk_getSaveFile -initialdir $::initialDir(base) \
        -filetypes {{ {PGN} {.pgn} }} -title [::tr GlistExportSelected]]
    if {$fName eq ""} { return }
    if {[file extension $fName] eq ""} { append fName ".pgn" }
    progressWindow scidCommunity [::tr GlistExportSelected] [::tr Cancel]
    set err [catch {
        set fp [open $fName w]
        try {
            foreach text [::merged::Text $rows] {
                puts $fp $text
                puts $fp ""
            }
        } finally {
            close $fp
        }
    }]
    closeProgressWindow
    if {$err && $::errorCode ne $::ERROR::UserCancel} { ERROR::MessageBox }
}

# ::merged::Popup win absX absY
proc ::merged::Popup {win absX absY} {
    if {![llength [$win.body.list selection]]} { return }
    set m $win.menu
    if {![winfo exists $m]} {
        menu $m -tearoff 0
        $m add command -label [::tr LoadGame] -command [list ::merged::LoadGame $win]
        $m add separator
        $m add command -label [::tr MergedCopyPgn] -command [list ::merged::Copy $win]
        $m add command -label [::tr GlistExportSelected] -command [list ::merged::Export $win]
        $m add separator
        $m add command -label [::tr DeleteGame] -command [list ::merged::SetFlags $win set]
        $m add command -label [::tr UndeleteGame] -command [list ::merged::SetFlags $win unset]
    }
    tk_popup $m $absX $absY
}

# ::merged::Bases ?win?
proc ::merged::Bases {{win ""}} {
    if {$win eq ""} { set win $::merged::win }
    if {![info exists ::merged::sources($win)]} { return {} }
    return [lmap src $::merged::sources($win) {lindex $src 0}]
}

# ::merged::Close
#   Releases the sort caches the window created for its databases.
proc ::merged::Close {} {
    variable win
    if {![info exists ::merged::crit($win)]} { return }
    foreach base [::merged::Bases $win] {
        catch { sc_base sortcache $base release $::merged::crit($win) }
    }
    unset -nocomplain ::merged::crit($win)
}
