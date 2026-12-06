###
### windows/merged.tcl: one game list per set, over several databases.
###
### The window is deliberately not a copy of the single-database game list: it
### owns a source list (base + filter per database) and takes every row's
### database from the row itself, so no action can be applied to the wrong base
### by falling back to "the current database". Paging, ordering and the cursor
### live in ::mergedlist; this file is the list, the headings and the actions.
###
### A view is what the window shows, and there is one per set: the set's id is
### the view's identity, its sources are the set's own {base filter} pairs, and
### it lives and dies with the set. The key "default" is the list the menu opens
### over the databases the last selection names; it is not the result of a
### search, so it has no set - but it is still a view, with its own window.
###

namespace eval ::merged {
    # key -> window path. The key is a set id, or "default".
    variable views [dict create]
    # The default view, and the window the menu entry opens.
    variable win .mergedWin
    # Row ids are "<base>:<gamenum>_<ply>".
    # Columns: tag -> {field sortchar heading width anchor}
    # "x" is the merge's own criterion: the Database column is ordered by the
    # name each row's database is displayed under (::mergedlist::Compare).
    variable columns {
        db     {db     x  Database  80  w}
        num    {num    "" Number     60  e}
        white  {white  w  White     150  w}
        welo   {welo   W  Rating     55  e}
        black  {black  b  Black     150  w}
        belo   {belo   B  Rating     55  e}
        result {result r  Result     50  e}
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
    # How many games a page holds: rows that fit the list (auto), the whole
    # result (all), or a number the reader chose (custom). The mode is an
    # application option, so every view and every start uses the same one.
    variable pagerMode auto
    variable pagerCustom 100
}

::options.store ::merged::openOnMultiSearch 1
::options.store ::merged::pagerMode auto
::options.store ::merged::pagerCustom 100

# ::merged::Retarget w setId
#   Points an open view at the set that refines the one it shows. The window, its
#   geometry and its sort order stay; the sources, the title and the rows come
#   from the new set.
proc ::merged::Retarget {w setId} {
    variable views
    set old [::merged::KeyOf $w]
    if {$old eq ""} { return "" }
    if {$old eq $setId} { return $w }
    dict unset views $old
    dict set views $setId $w
    # A new result is where the column widths are measured from scratch.
    unset -nocomplain ::merged::over($w)
    ::merged::Sync $w
    ::win::makeVisible $w
    return $w
}

# ::merged::NoOf key
#   The number of the view showing a set, or "" when none is. A view's number is
#   its own: a refine keeps it, and a new-filter search that forks the chain
#   takes the next free one, so the name a reader learned stays on the window.
proc ::merged::NoOf {key} {
    set w [::merged::WinFor $key]
    if {$w eq ""} { return "" }
    if {![info exists ::merged::no($w)]} { return "" }
    return $::merged::no($w)
}

# ::merged::FreeNo key
#   The number a new view takes: the number of the chain it shows, unless a view
#   already answers to it - then the next one up.
proc ::merged::FreeNo {key} {
    variable views
    set used {}
    foreach k [dict keys $views] {
        set w [dict get $views $k]
        if {[info exists ::merged::no($w)]} { lappend used $::merged::no($w) }
    }
    set n [::searchsets::Number $key]
    if {![string is integer -strict $n]} { set n [expr {[llength $used] + 1}] }
    while {[lsearch -exact $used $n] >= 0 || [winfo exists .mergedWin$n]} { incr n }
    return $n
}

# ::merged::PathFor key
#   The widget path a view uses. The default view keeps the name the menu and
#   the tests know; a set's window carries the set's number, so it is the same
#   path every time that set is presented.
proc ::merged::PathFor {key} {
    variable win
    if {$key eq "default"} { return $win }
    return ".mergedWin[::searchsets::Number $key]"
}

# ::merged::WinFor key
#   The window of a view, or "" when it has none open.
proc ::merged::WinFor {key} {
    variable views
    if {![dict exists $views $key]} { return "" }
    set w [dict get $views $key]
    if {![winfo exists $w]} {
        dict unset views $key
        return ""
    }
    return $w
}

# ::merged::KeyOf w
#   The view a window shows: a set id, "default", or "" when the window is not
#   a view (any more).
proc ::merged::KeyOf {w} {
    variable views
    foreach {key path} $views {
        if {$path eq $w} { return $key }
    }
    return ""
}

# ::merged::SetOf w
#   The set a view shows, or "" for the default view.
proc ::merged::SetOf {w} {
    set key [::merged::KeyOf $w]
    if {$key eq "default" || $key eq ""} { return "" }
    return $key
}

# ::merged::Open
#   The menu entry: over the databases the last selection names. Ones that are
#   not open are opened first, as a search does.
proc ::merged::Open {} {
    set w [::merged::WinFor default]

    if {$w ne ""} {
        ::win::makeVisible $w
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
    ::search::reportOpenFailures_ . [dict get $resolved failed]
    if {[llength $ids]} { ::merged::OpenBases $ids }
}

# ::merged::OpenBases bases
#   Builds the default view - or rebuilds it over new databases - and shows the
#   first page. Its sources are each database's own filter, because there is no
#   set to hold filters of its own.
proc ::merged::OpenBases {bases} {
    set sources {}
    foreach base $bases {
        lappend sources [list $base dbfilter [sc_base numGames $base]]
    }
    set w [::merged::WinFor default]
    if {$w eq ""} { set w [::merged::Build default] }
    set ::merged::sources($w) $sources
    set ::merged::names($w) [dict create]
    foreach src $sources {
        set b [lindex $src 0]
        catch { dict set ::merged::names($w) $b [::merged::NameOf $b] }
    }
    ::merged::Retitle default
    ::merged::Recreate $w
}

# ::merged::Present setId ?newView?
#   The one place a search's result reaches the list, whichever dialog ran it.
#   A set without a view gets one; a set that already has one is raised rather
#   than opened twice. With `newView` the result is a list of its own even when
#   it refines a set that has a view open: asking for a new filter is asking for
#   the old result to stay where it is and the new one to show beside it.
proc ::merged::Present {setId {newView 0}} {
    if {[::searchsets::Get $setId] eq ""} { return "" }
    set w ""
    if {!$newView} { set w [::merged::WinFor $setId] }
    if {$w eq "" && !$newView} {
        # A refinement belongs to the view that shows the set it refines. The
        # chain behind a view grows with every step; the view is what the reader
        # is looking at, so it stays and shows the new result rather than being
        # left behind while a second window opens beside it.
        set parent ""
        catch { set parent [dict get [::searchsets::Get $setId] parent] }
        if {$parent ne ""} {
            set pw [::merged::WinFor $parent]
            if {$pw ne ""} { set w [::merged::Retarget $pw $setId] }
        }
    }
    if {$w eq ""} { set w [::merged::Build $setId] }
    if {$w eq ""} { return "" }
    # A new result is where the column widths are measured from scratch: a drag
    # override was the reader's answer to the previous result, not to this one.
    unset -nocomplain ::merged::over($w)
    ::merged::Sync $w
    ::win::makeVisible $w
    return $w
}

# ::merged::Alive win
#   Whether the view still means what it did. A set can go stale behind the
#   window's back - a database closed without the close hook having run - and its
#   filters then belong to no database: anything that would read them takes the
#   view down first instead of asking for games that are not there.
proc ::merged::Alive {win} {
    set id [::merged::SetOf $win]
    if {$id eq ""} { return 1 }
    if {[::searchsets::Get $id] ne ""} { return 1 }
    ::merged::Drop $win
    return 0
}

# ::merged::Sync w
#   Re-reads the view's sources from its set and redraws. A set that has gone -
#   its last database closed, or it was closed under the window - takes its view
#   with it.
proc ::merged::Sync {w} {
    set id [::merged::SetOf $w]
    if {$id eq ""} { return }
    if {[::searchsets::Get $id] eq ""} {
        ::merged::Drop $w
        return
    }
    set sources {}
    foreach src [::searchsets::Sources $id] {
        lassign $src base filter
        set total 0
        catch { set total [sc_filter count $base $filter] }
        lappend sources [list $base $filter $total]
    }
    if {![llength $sources]} {
        ::merged::Drop $w
        return
    }
    set ::merged::sources($w) $sources
    set ::merged::names($w) [dict create]
    foreach src $sources {
        set b [lindex $src 0]
        catch { dict set ::merged::names($w) $b [::merged::NameOf $b] }
    }
    ::merged::Retitle $id
    ::merged::Recreate $w
}

# ::merged::SyncViews
#   What a set changing means to the views: the sources are re-read, and a set
#   that has gone lets its window go. Bound to <<NotifySearchSets>>.
proc ::merged::SyncViews {} {
    variable views
    foreach key [dict keys $views] {
        if {$key eq "default"} { continue }
        set w [::merged::WinFor $key]
        if {$w eq ""} { continue }
        ::merged::Sync $w
    }
}

# ::merged::Retitle key
#   The window says what it lists: the databases of a set and its number.
proc ::merged::Retitle {key} {
    set w [::merged::WinFor $key]
    if {$w eq ""} { return }
    # A view is titled by itself - "View 7" - because that is what a tab has room
    # for and what the picker and the target line show in full ("View 7 ·
    # megabase +3"). The default list is not a search result, so it keeps its
    # name.
    if {$key eq "default"} {
        set bases [lmap src $::merged::sources($w) {lindex $src 0}]
        set name [::merged::BasesName $bases]
        set hint [::tr MergedListTitle]
    } else {
        # The window's own number, not the number the set would answer with: a
        # refine keeps the one it has.
        set n [::searchsets::Number $key]
        if {[info exists ::merged::no($w)]} { set n $::merged::no($w) }
        set name [format [::tr MergedViewTitle] $n]
        set hint ""
    }
    if {$hint ne "" && $name ne ""} {
        ::setTitle $w "scidCommunity: $hint \u2014 $name"
    } elseif {$name ne ""} {
        ::setTitle $w "scidCommunity: $name"
    } elseif {$hint ne ""} {
        ::setTitle $w "scidCommunity: $hint"
    }
    if {[winfo exists $w.bar.dbs]} {
        $w.bar.dbs configure -text \
            [format [::tr MergedDatabases] [llength $::merged::sources($w)]]
    }
}

# ::merged::BasesName bases
#   "megabase +3": the first database and how many more there are.
proc ::merged::BasesName {bases} {
    if {![llength $bases]} { return "" }
    set name ""
    catch { set name [::file::BaseName [lindex $bases 0]] }
    if {$name eq ""} { set name [format "%s %s" [::tr Database] [lindex $bases 0]] }
    set rest [expr {[llength $bases] - 1}]
    if {$rest > 0} { append name " +$rest" }
    return $name
}

# ::merged::Build key
#   Creates the window of a view and returns its path.
proc ::merged::Build {key} {
    variable views
    variable columns
    variable win

    if {$key eq "default"} {
        set w [::merged::PathFor $key]
    } else {
        set w .mergedWin[::merged::FreeNo $key]
        set ::merged::no($w) [string range $w 10 end]
    }
    if {[winfo exists $w]} { destroy $w }

    ::win::createWindow $w [::tr MergedListTitle] 800x400

    set b $w.bar
    ttk::frame $b
    pack $b -fill x -side top
    ttk::button $b.dbs -text [format [::tr MergedDatabases] 0] \
        -command [list ::merged::Membership $w]
    pack $b.dbs -side left -padx 6 -pady 4

    set f [ttk::frame $w.body]
    pack $f -fill both -expand 1

    ttk::treeview $f.list -columns [dict keys $columns] -show headings \
        -selectmode extended
    foreach tag [dict keys $columns] {
        lassign [dict get $columns $tag] field sortchar heading width anchor
        $f.list heading $tag -text [::tr $heading] \
            -command [list ::merged::SortBy $w $tag]
        $f.list column $tag -width $width -anchor $anchor -stretch 0
    }
    ttk::scrollbar $f.ys -orient vertical -command [list $f.list yview]
    $f.list configure -yscrollcommand [list $f.ys set]
    grid $f.list -row 0 -column 0 -sticky nsew
    grid $f.ys -row 0 -column 1 -sticky ns
    grid rowconfigure $f 0 -weight 1
    grid columnconfigure $f 0 -weight 1

    ttk::frame $w.foot
    pack $w.foot -fill x -side bottom
    ttk::label $w.foot.status -anchor w
    ttk::label $w.foot.pos -anchor e
    ttk::button $w.foot.prev -text [::tr MergedPrev] -command [list ::merged::Step $w -1]
    ttk::button $w.foot.next -text [::tr MergedNext] -command [list ::merged::Step $w 1]
    ttk::menubutton $w.foot.mode -text [::tr MergedPagerAuto] -direction above
    menu $w.foot.mode.menu -tearoff 0
    $w.foot.mode configure -menu $w.foot.mode.menu
    $w.foot.mode.menu add command -label [::tr MergedPagerAuto] \
        -command [list ::merged::PagerMode $w auto]
    $w.foot.mode.menu add command -label [::tr MergedPagerAll] \
        -command [list ::merged::PagerMode $w all]
    $w.foot.mode.menu add command -label [::tr MergedPagerCustomAsk] \
        -command [list ::merged::AskRows $w]
    pack $w.foot.status -side left -padx 6
    pack $w.foot.mode $w.foot.next $w.foot.pos $w.foot.prev -side right -padx 4

    dict set views $key $w
    if {$key eq "default"} { set win $w }
    catch { wm protocol $w WM_DELETE_WINDOW [list ::merged::closeView $w] }

    bind $w <Destroy> [list ::merged::Forgot $w]
    # A set that changes - a member added or pruned, a set closed - redraws its
    # views. A closed database's hook runs before this event is handled, so the
    # pruning is already in the set when the window re-reads it.
    bind $w <<NotifySearchSets>> [list ::merged::SyncViews]
    bind $f.list <Double-1> [list ::merged::LoadGame $w]
    bind $f.list <Return> [list ::merged::LoadGame $w]
    bind $f.list <Prior> [list ::merged::Step $w -1]
    bind $f.list <Next> [list ::merged::Step $w 1]
    bind $f.list <Button-$::MB3> [list ::merged::Popup $w %X %Y]
    bind $f.list <ButtonPress-1> [list ::merged::Press $w %x %y]
    bind $f.list <ButtonRelease-1> [list ::merged::Release $w %x %y]
    # Auto fits the list as the window is resized, and the columns are measured
    # again: a wider window is a taller page and wider cells.
    bind $f.list <Configure> [list ::merged::Resized $w]

    set ::merged::sources($w) {}
    set ::merged::names($w) {}
    set ::merged::page($w) 100
    set ::merged::state($w) [::mergedlist::Create {} [::merged::Criteria] 100]
    return $w
}

# ::merged::Drop w
#   Takes the window down without closing its set: the set is already gone (or
#   was never there).
proc ::merged::Drop {w} {
    variable views
    set key [::merged::KeyOf $w]
    if {$key eq ""} { return }
    dict unset views $key
    set ::merged::detached($w) 1
    ::merged::ReleaseCaches $w
    foreach arr {sources names state page rows over crit size no} {
        unset -nocomplain ::merged::${arr}($w)
    }
    catch { destroy $w }
}

# ::merged::Forgot w
#   The window is gone. Its set goes with it: a set with no view would keep its
#   filters alive with nothing on screen to show or close them.
proc ::merged::Forgot {w} {
    variable views
    set key [::merged::KeyOf $w]
    if {$key eq ""} { return }
    dict unset views $key
    ::merged::ReleaseCaches $w
    foreach arr {sources names state page rows over crit size no} {
        unset -nocomplain ::merged::${arr}($w)
    }
    if {$key ne "default" && ![info exists ::merged::detached($w)]} {
        catch { ::searchsets::Close $key }
    }
    unset -nocomplain ::merged::detached($w)
}

# ::merged::closeView w
#   The window's close control. The set goes with the window, as it does for
#   every other way a window disappears (see Forgot).
proc ::merged::closeView {w} {
    ::win::closeWindow $w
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
#   reverses it. A column with no criterion (Number) does not sort.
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
    if {![::merged::Alive $win]} { return }
    set crit [::merged::Criteria]
    if {![::mergedlist::Sortable $crit]} { set crit "d-" }
    set fetch [::mergedlist::FetchCriteria $crit]
    # The caches of the criteria being replaced are released, or every heading
    # clicked would leave a full sort cache per database until the window closes.
    if {[info exists ::merged::crit($win)] && $::merged::crit($win) ne $fetch} {
        foreach base [::merged::Bases $win] {
            catch { sc_base sortcache $base release $::merged::crit($win) }
        }
    }
    foreach base [::merged::Bases $win] {
        catch { sc_base sortcache $base create $fetch }
    }
    set ::merged::crit($win) $fetch
    set ::merged::page($win) [::merged::PageSize $win]
    set ::merged::state($win) [::mergedlist::Create $::merged::sources($win) \
        $crit $::merged::page($win)]
    ::merged::Show $win page
}

# ::merged::Bases ?win?
proc ::merged::Bases {{win ""}} {
    if {$win eq ""} { set win [::merged::WinFor default] }
    if {$win eq "" || ![info exists ::merged::sources($win)]} { return {} }
    return [lmap src $::merged::sources($win) {lindex $src 0}]
}

# ::merged::Total win
#   How many games the view holds now: the filters' games, not the databases'.
#   Each source keeps the count it was built with as the page's bound (a filter
#   can grow while the window is open and must still page in full), so the live
#   count is read from the filters here.
proc ::merged::Total {win} {
    if {![info exists ::merged::sources($win)]} { return 0 }
    set n 0
    foreach src $::merged::sources($win) {
        lassign $src base filter bound
        if {[catch { sc_filter count $base $filter } live]} { set live $bound }
        incr n $live
    }
    return $n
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
    if {![::merged::Alive $win]} { return }
    set state $::merged::state($win)
    set size [::merged::PageSize $win]
    set ::merged::page($win) $size
    if {$op eq "page"} {
        lassign [::mergedlist::Page $state $size] rows state
    } elseif {$op eq "redraw"} {
        # The page on screen again, from where it started: what an action that
        # changed the data under the list needs, so it does not jump a page on.
        lassign [::mergedlist::Page [::mergedlist::Rewind $state] $size] rows state
    } else {
        set prev [::mergedlist::Previous $state]
        if {![llength $prev]} { return }
        set state $prev
        lassign [::mergedlist::Page $state $size] rows state
    }
    set ::merged::state($win) $state
    set ::merged::rows($win) $rows
    ::merged::Draw $win $rows
}

# ::merged::Resized win
#   The list changed size. Auto's page is defined by that size, so it is
#   recomputed and the page on screen is produced again from the row it starts
#   at; the columns are measured again as well.
proc ::merged::Resized {win} {
    if {![info exists ::merged::state($win)]} { return }
    set list $win.body.list
    set size "[winfo width $list]x[winfo height $list]"
    if {[info exists ::merged::size($win)] && $::merged::size($win) eq $size} { return }
    set ::merged::size($win) $size
    if {$::merged::pagerMode eq "auto"} {
        ::merged::Repage $win
    } else {
        ::merged::Draw $win [expr {[info exists ::merged::rows($win)] ? $::merged::rows($win) : {}}]
    }
}

# ::merged::Repage win
#   Produces the page on screen again with the size it should now have, without
#   losing the reader's place: the row the page starts at is where it starts at.
proc ::merged::Repage {win} {
    if {![info exists ::merged::state($win)]} { return }
    if {![::merged::Alive $win]} { return }
    set size [::merged::PageSize $win]
    set ::merged::page($win) $size
    set state [dict replace [::mergedlist::Rewind $::merged::state($win)] page $size]
    lassign [::mergedlist::Page $state $size] rows state
    set ::merged::state($win) $state
    set ::merged::rows($win) $rows
    ::merged::Draw $win $rows
}

# ::merged::PageSize win
#   How many rows the next page holds: the rows that fit (auto), the whole
#   result (all), or the reader's number (custom).
proc ::merged::PageSize {win} {
    switch -- $::merged::pagerMode {
        all {
            set n [::merged::Total $win]
            return [expr {$n > 0 ? $n : 1}]
        }
        custom {
            return [expr {$::merged::pagerCustom > 0 ? $::merged::pagerCustom : 100}]
        }
        default {
            return [::merged::AutoRows $win]
        }
    }
}

# ::merged::AutoRows win
#   The rows that fit the list as it is now. The list's height includes the
#   heading row, which holds no game: a page counted from the whole height asks
#   for one row more than fits and the last of them is clipped. Before the window
#   is mapped there is no height to read, and the old default is used until the
#   first resize.
proc ::merged::AutoRows {win} {
    set list $win.body.list
    set h 0
    catch { set h [winfo height $list] }
    if {$h <= 1} { return 100 }
    set rh [::merged::RowHeight $list]
    set n [expr {int(floor(($h - [::merged::HeadingHeight $list]) / double($rh)))}]
    if {$n < 1} { set n 1 }
    return $n
}

# ::merged::HeadingHeight list
#   How much of the list's height the heading takes. The first row is drawn
#   immediately below it, so the y of that row's box is the heading's height.
#   A list with no row in it gives nothing to measure, and then no page is
#   clipped anyway: only the rows that are there can be cut off.
proc ::merged::HeadingHeight {list} {
    set first [lindex [$list children {}] 0]
    if {$first eq ""} { return 0 }
    set box {}
    catch { set box [$list bbox $first] }
    if {[llength $box] != 4} { return 0 }
    set y [lindex $box 1]
    return [expr {$y > 0 ? $y : 0}]
}

# ::merged::RowHeight list
#   One row's height in the list: the height of a row it holds, or the style's
#   row height when it holds none.
proc ::merged::RowHeight {list} {
    set first [lindex [$list children {}] 0]
    if {$first ne ""} {
        set box [$list bbox $first]
        if {[llength $box] == 4 && [lindex $box 3] > 1} { return [lindex $box 3] }
    }
    set rh 0
    catch { set rh [ttk::style lookup Treeview -rowheight] }
    if {$rh < 1} {
        set rh [expr {[font metrics [::merged::FontOf $list]] + 2}]
    }
    return [expr {$rh > 0 ? $rh : 20}]
}

# ::merged::PagerMode win mode
#   The reader picked a pager mode. It is an application option: every view and
#   the next start use it too.
proc ::merged::PagerMode {win mode} {
    set ::merged::pagerMode $mode
    if {[info exists ::merged::state($win)]} {
        ::merged::Repage $win
    }
}

# ::merged::AskRows win
#   Asks for a page size and switches to it. Nothing is changed on Cancel or on
#   anything that is not a positive number.
proc ::merged::AskRows {win} {
    set d .mergedRows
    if {[winfo exists $d]} { destroy $d }
    ::win::createDialog $d
    wm title $d "scidCommunity: [::tr MergedPagerCustomAsk]"
    ttk::label $d.label -text [::tr MergedPagerRows]
    ttk::entry $d.entry -width 10
    $d.entry insert 0 $::merged::pagerCustom
    ttk::button $d.ok -text OK -command [list ::merged::AskRowsDone $win $d]
    ttk::button $d.cancel -text [::tr Cancel] -command [list destroy $d]
    grid $d.label -row 0 -column 0 -columnspan 2 -sticky w -pady {0 6}
    grid $d.entry -row 1 -column 0 -sticky w
    grid $d.ok $d.cancel -row 2 -column 0 -columnspan 2 -sticky e -pady {8 0}
    bind $d <Return> [list ::merged::AskRowsDone $win $d]
    bind $d <Escape> [list destroy $d]
    focus $d.entry
    grab $d
}

# ::merged::AskRowsDone win dialog
proc ::merged::AskRowsDone {win d} {
    set text [string trim [$d.entry get]]
    set n 0
    if {[catch {scan $text %d n}]} { set n 0 }
    if {$n > 0} {
        set ::merged::pagerCustom $n
        ::merged::PagerMode $win custom
    }
    destroy $d
}

# ::merged::FontOf list ?heading?
#   The font the list (or its headings) is drawn in, for measuring a column.
proc ::merged::FontOf {list {heading 0}} {
    set style [expr {$heading ? "Treeview.Heading" : "Treeview"}]
    set font ""
    catch { set font [ttk::style lookup $style -font] }
    if {$font eq ""} { catch { set font [ttk::style lookup Treeview -font] } }
    if {$font eq ""} { set font TkDefaultFont }
    return $font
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

    ::merged::FitColumns $win
    ::merged::UpdatePager $win

    # The games the list holds are the filters' games, not the databases': a
    # search that matched a subset must say so. (The source's own total stays the
    # database size - it only bounds a page - so a filter that grows while the
    # window is open is still paged in full.)
    $win.foot.status configure -text [format [::tr MergedStatus] \
        [llength $::merged::sources($win)] [::merged::Total $win] [llength $rows]]
}

# ::merged::UpdatePager win
#   The pager's own line and the mode control say what page this is and how many
#   rows a page holds.
proc ::merged::UpdatePager {win} {
    set total [::merged::Total $win]
    set size [expr {[info exists ::merged::page($win)] ? $::merged::page($win) : 100}]
    set pages 1
    if {$size > 0} { set pages [expr {int(ceil(double($total) / $size))}] }
    if {$pages < 1} { set pages 1 }
    set cur 1
    if {[info exists ::merged::state($win)]} {
        # The cursor stack holds the start of the page on screen and of each
        # page before it, so its length is the page number.
        catch { set cur [llength [dict get $::merged::state($win) back]] }
    }
    if {$cur < 1} { set cur 1 }
    if {$cur > $pages} { set cur $pages }
    $win.foot.pos configure -text [format [::tr MergedPagerPage] $cur $pages]
    switch -- $::merged::pagerMode {
        all { $win.foot.mode configure -text [::tr MergedPagerAll] }
        custom { $win.foot.mode configure -text \
            [format [::tr MergedPagerCustom] $size] }
        default { $win.foot.mode configure -text \
            [format [::tr MergedPagerAuto] $size] }
    }
}

# ::merged::Press win x y / ::merged::Release win x y
#   A drag on a column separator is the reader taking that column's width into
#   their own hands: it is remembered as an override, and FitColumns leaves the
#   column alone until the next search.
proc ::merged::Press {win x y} {
    set list $win.body.list
    set ::merged::pressRegion($win) ""
    set ::merged::pressColumn($win) ""
    catch { set ::merged::pressRegion($win) [$list identify region $x $y] }
    catch { set ::merged::pressColumn($win) [$list identify column $x $y] }
}

proc ::merged::Release {win x y} {
    if {![info exists ::merged::pressRegion($win)]} { return }
    set region $::merged::pressRegion($win)
    set tag $::merged::pressColumn($win)
    if {$region eq "separator" && $tag ne ""} {
        dict set ::merged::over($win) $tag 1
    }
    unset -nocomplain ::merged::pressRegion($win)
    unset -nocomplain ::merged::pressColumn($win)
}

# ::merged::FitColumns win
#   Sizes every column to the widest value on the page, with the heading text as
#   the floor. A column the reader dragged keeps the width they gave it until the
#   next search.
proc ::merged::FitColumns {win} {
    variable columns
    set list $win.body.list
    if {![winfo exists $list]} { return }
    set body [::merged::FontOf $list]
    set head [::merged::FontOf $list 1]
    foreach tag [dict keys $columns] {
        if {[info exists ::merged::over($win)] && [dict exists $::merged::over($win) $tag]} {
            continue
        }
        lassign [dict get $columns $tag] field sortchar heading width anchor
        set w [font measure $head [::tr $heading]]
        foreach id [$list children {}] {
            set text [$list set $id $tag]
            set n [font measure $body $text]
            if {$n > $w} { set w $n }
        }
        # Room for the cell's own padding, and never below the declared width of
        # a column whose heading is shorter than its values were meant to be.
        incr w 14
        if {$w < 40} { set w 40 }
        $list column $tag -width $w
    }
}

# ::merged::ReleaseCaches win
#   Releases the sort caches the window created for its databases.
proc ::merged::ReleaseCaches {win} {
    if {![info exists ::merged::crit($win)]} { return }
    foreach base [::merged::Bases $win] {
        catch { sc_base sortcache $base release $::merged::crit($win) }
    }
    unset -nocomplain ::merged::crit($win)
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
            -message [::tr MergedStaleDatabase]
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
            -message [format [::tr MergedFlagFailed] $failed [llength $ids] $why]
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

# ::merged::Membership win
#   The set's databases: what the view lists, a row each with its game count, and
#   Add and Remove. A change is made to the set, and the view follows it like any
#   other change.
#
#   The rows are a treeview with columns of their own, so a database and its
#   count each have a place: a name that is longer than the dialog has no way to
#   push the buttons out of it, and the buttons sit in a row of their own rather
#   than sharing the list's column.
proc ::merged::Membership {win} {
    set id [::merged::SetOf $win]
    if {$id eq ""} {
        tk_messageBox -parent $win -icon info -title scidCommunity \
            -message [::tr MergedNoSet]
        return
    }
    set d .mergedMembers
    if {[winfo exists $d]} { destroy $d }
    ::win::createDialog $d
    wm title $d "scidCommunity: [::tr MergedMembersTitle]"
    ttk::label $d.head -text [::searchsets::Name $id] -anchor w
    ttk::treeview $d.list -show headings -selectmode extended \
        -columns {db games} -height 8
    $d.list heading db -text [::tr Database]
    $d.list column db -width 240 -stretch 1 -anchor w
    $d.list heading games -text [::tr DBColumnGames]
    $d.list column games -width 90 -stretch 0 -anchor e
    ttk::scrollbar $d.ys -orient vertical -command [list $d.list yview]
    $d.list configure -yscrollcommand [list $d.ys set]
    ttk::frame $d.buttons
    ttk::button $d.add -text [::tr MergedMembersAdd] -command [list ::merged::MemberAdd $win $d]
    ttk::button $d.remove -text [::tr MergedMembersRemove] \
        -command [list ::merged::MemberRemove $win $d]
    ttk::button $d.close -text [::tr Close] -command [list destroy $d]
    pack $d.add -in $d.buttons -side left
    pack $d.close $d.remove -in $d.buttons -side right -padx {4 0}
    grid $d.head -row 0 -column 0 -columnspan 2 -sticky we -pady {0 6}
    grid $d.list -row 1 -column 0 -sticky nsew
    grid $d.ys -row 1 -column 1 -sticky ns
    grid $d.buttons -row 2 -column 0 -columnspan 2 -sticky we -pady {8 0}
    grid rowconfigure $d 1 -weight 1
    grid columnconfigure $d 0 -weight 1
    set ::merged::memberList($d) $id
    ::merged::DrawMembers $win $d
    bind $d <Escape> [list destroy $d]
    grab $d
}

# ::merged::DrawMembers win dialog
#   The set's databases, a row each, and the dialog sized to what it holds: the
#   name column grows to its longest database, and the minimum size is the size
#   the whole dialog needs, so a button is never cut off.
proc ::merged::DrawMembers {win d} {
    if {![winfo exists $d.list]} { return }
    set id $::merged::memberList($d)
    $d.list delete [$d.list children {}]
    set ::merged::memberBases($d) {}
    set widest [font measure [::merged::FontOf $d.list 1] [::tr Database]]
    set body [::merged::FontOf $d.list]
    foreach src [::searchsets::Sources $id] {
        lassign $src base filter
        set games 0
        catch { set games [sc_filter count $base $filter] }
        set name [::merged::BasesName [list $base]]
        set n [font measure $body $name]
        if {$n > $widest} { set widest $n }
        $d.list insert {} end -id $base -values [list $name \
            [::utils::thousands $games 100000]]
        lappend ::merged::memberBases($d) $base
    }
    incr widest 20
    if {$widest > 160} { $d.list column db -width $widest }
    if {[winfo exists $d.head]} { $d.head configure -text [::searchsets::Name $id] }
    # Measured after the rows are in: the minimum is the size that holds every
    # control, so the reader cannot shrink the dialog onto its own buttons.
    update idletasks
    catch { wm minsize $d [winfo reqwidth $d] [winfo reqheight $d] }
}

# ::merged::MemberRemove win dialog
#   Removes the selected databases from the set. The filters are the set's, so
#   they are given back as each row goes.
proc ::merged::MemberRemove {win d} {
    set id $::merged::memberList($d)
    set chosen [$d.list selection]
    if {![llength $chosen]} { return }
    foreach base $chosen {
        ::searchsets::PruneSource $id $base 1
    }
    ::merged::DrawMembers $win $d
}

# ::merged::MemberAddChoices_ id
#   What can still join the set: the databases its view could list and it does
#   not hold yet - the ones that are open and the files the selector finds, which
#   is the choice a search offers. {{path name open} ...}, where open is the
#   database's handle or 0 for a file that is not open yet.
proc ::merged::MemberAddChoices_ {id} {
    set choices {}
    if {![llength [info commands ::dbselect::Available]]} { return $choices }
    set held {}
    foreach base [::searchsets::Bases $id] {
        catch { lappend held [::dbselect::CanonKey [::dbselect::PathOf $base]] }
    }
    set rows [::dbselect::Available]
    foreach key [::dbselect::RowKeys] {
        if {[lsearch -exact $held $key] >= 0} { continue }
        set rec [dict get $rows $key]
        lappend choices [list [dict get $rec path] [dict get $rec name] \
            [dict get $rec open]]
    }
    return $choices
}

# ::merged::MemberAdd win dialog
#   Adds one database the set does not hold yet, brought to the same result as
#   the rest: the set's searches are re-run there. A database that is not open is
#   opened first, because there is no filter to replay the chain into otherwise.
proc ::merged::MemberAdd {win d} {
    set id $::merged::memberList($d)
    set choices [::merged::MemberAddChoices_ $id]
    if {![llength $choices]} {
        tk_messageBox -parent $d -icon info -title scidCommunity \
            -message [::tr MergedMembersNone]
        return
    }
    set pick .mergedMemberPick
    if {[winfo exists $pick]} { destroy $pick }
    ::win::createDialog $pick
    wm title $pick "scidCommunity: [::tr MergedMembersAdd]"
    ttk::label $pick.label -text [::tr MergedMembersPick] -anchor w
    listbox $pick.list -height 8 -width 36 -exportselection 0
    foreach c $choices { $pick.list insert end [lindex $c 1] }
    $pick.list selection set 0
    ttk::button $pick.ok -text OK \
        -command [list ::merged::MemberAddDone $win $d $pick $choices]
    ttk::button $pick.cancel -text [::tr Cancel] -command [list destroy $pick]
    grid $pick.label -row 0 -column 0 -sticky we -pady {0 6}
    grid $pick.list -row 1 -column 0 -sticky nsew
    grid $pick.ok $pick.cancel -row 2 -column 0 -sticky e -pady {8 0}
    grid rowconfigure $pick 1 -weight 1
    grid columnconfigure $pick 0 -weight 1
    focus $pick.list
    grab $pick
}

# ::merged::MemberAddDone win dialog pick choices
proc ::merged::MemberAddDone {win d pick choices} {
    set chosen [$pick.list curselection]
    destroy $pick
    if {![llength $chosen]} { return }
    lassign [lindex $choices [lindex $chosen 0]] path name open
    set base $open
    if {$base == 0} {
        # A file that is not open: it is opened here, as a search opens it, and
        # the chain is replayed into the database it turned out to be.
        set resolved [::dbselect::Resolve [dict create kind databases paths [list $path]]]
        set ids [dict get $resolved ids]
        if {![llength $ids]} {
            ::search::reportOpenFailures_ $d [dict get $resolved failed]
            return
        }
        set base [lindex $ids 0]
    }
    set id $::merged::memberList($d)
    set filter [::search::MemberFilter_ $id $base]
    if {$filter eq ""} { return }
    if {[::searchsets::AddSource $id $base $filter]} {
        # The view follows the set; the membership list follows it too.
        ::merged::DrawMembers $win $d
    } else {
        catch { sc_filter release $base $filter }
    }
}
