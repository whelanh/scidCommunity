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
    ::merged::Sync $w 1
    ::win::makeVisible $w
    return $w
}

# ::merged::ChainView setId
#   The window that holds another set of the same view, or "" when the set stands
#   alone. It answers with a window, not with a set: it is passed straight to
#   ::merged::Retarget, which takes the window and the set it should show.
#   A view's number belongs to the view and is carried down the chain it refines,
#   so two sets of one chain answer to the same number; the set the view is
#   mapped for is the first of them that has a window.
proc ::merged::ChainView {setId} {
    variable views
    set no [::searchsets::Number $setId]
    if {$no eq ""} { return "" }
    foreach key [dict keys $views] {
        if {$key eq "default" || $key eq $setId} { continue }
        if {[::searchsets::Get $key] eq ""} { continue }
        if {[::searchsets::Number $key] ne $no} { continue }
        set w [::merged::WinFor $key]
        if {$w ne ""} { return $w }
    }
    return ""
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
#   The number a new view takes: the lowest one no open view answers to. Views
#   are counted as views, not as searches - a refine adds a step to a view
#   without making another one, and a search that does make one opens View 2, not
#   View 3 - so a reader counting windows never meets a gap.
proc ::merged::FreeNo {key} {
    variable views
    set used {}
    # Every number a live set already answers to, and every one an open window
    # shows: a number is never given twice while its view is still around.
    if {[llength [info commands ::searchsets::Carried]]} {
        foreach id [::searchsets::List] {
            set n [::searchsets::Carried $id]
            if {$n ne ""} { lappend used $n }
        }
    }
    foreach k [dict keys $views] {
        set w [dict get $views $k]
        if {![winfo exists $w]} { continue }
        if {[info exists ::merged::no($w)]} { lappend used $::merged::no($w) }
    }
    set n 1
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
    # The sort caches belong to the databases the list held, not to the ones it
    # is about to hold: released here, because the criteria may not change and
    # Recreate reads the new list by then.
    ::merged::ReleaseCaches $w
    set ::merged::sources($w) $sources
    set ::merged::names($w) [dict create]
    set ::merged::paths($w) [dict create]
    foreach src $sources {
        set b [lindex $src 0]
        catch { dict set ::merged::names($w) $b [::merged::NameOf $b] }
        catch { dict set ::merged::paths($w) $b [::dbselect::PathOf $b] }
    }
    ::merged::Retitle default
    ::merged::DrawStrip $w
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
        if {$w eq ""} {
            # No window on the set it refines: the chain it belongs to is still
            # the chain of a view that is open, and its number says which. A
            # refine stays in the view it was made in even when the set the view
            # was showing is no longer the set the window is mapped for.
            set chainWin [::merged::ChainView $setId]
            if {$chainWin ne ""} { set w [::merged::Retarget $chainWin $setId] }
        }
    }
    if {$w eq ""} { set w [::merged::Build $setId] }
    if {$w eq ""} { return "" }
    # A new result is where the column widths are measured from scratch: a drag
    # override was the reader's answer to the previous result, not to this one.
    unset -nocomplain ::merged::over($w)
    ::merged::Sync $w 1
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
proc ::merged::Sync {w {force 0}} {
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
    # Nothing changed for this view - another window's search, or a notification
    # for another view: the reader keeps their page.
    set same [expr {!$force && [info exists ::merged::sources($w)]
                    && $::merged::sources($w) eq $sources}]
    set ::merged::sources($w) $sources
    # A chain that changed while the sources stood still still has to be drawn:
    # a walk stopped after the edit was stored leaves the new steps over the old
    # results, and the chips have to say so before a click is taken on them.
    catch {
        set chainNow [::searchsets::Stack $id]
        if {$same && (![info exists ::merged::chain($w)] ||
                      $::merged::chain($w) ne $chainNow)} { set same 0 }
        set ::merged::chain($w) $chainNow
    }
    set ::merged::names($w) [dict create]
    set ::merged::paths($w) [dict create]
    foreach src $sources {
        set b [lindex $src 0]
        catch { dict set ::merged::names($w) $b [::merged::NameOf $b] }
        catch { dict set ::merged::paths($w) $b [::dbselect::PathOf $b] }
    }
    ::merged::Retitle $id
    if {$same} { return }
    ::merged::DrawStrip $w
    ::merged::Recreate $w
}

# ::merged::SyncViews
#   What a set changing means to the views: the sources are re-read, and a set
#   that has gone lets its window go. Bound to <<NotifySearchSets>>.
proc ::merged::SyncViews {} {
    # Every window gets the notification and each has this bound: once per burst.
    if {[info exists ::merged::syncPending]} { return }
    set ::merged::syncPending [after idle ::merged::SyncViewsNow]
}

proc ::merged::SyncViewsNow {} {
    variable views
    unset -nocomplain ::merged::syncPending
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
    if {[winfo exists $w.strip.dbs]} {
        $w.strip.dbs configure -text \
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

# ::merged::StripFont w
#   The font the strip draws with: the program's regular one when it is there.
proc ::merged::StripFont {w} {
    # The text of the list below it: a strip that draws smaller than the games
    # it describes reads as a caption, not as a row of controls.
    set f ""
    catch { set f [ttk::style lookup Treeview -font] }
    if {$f ne "" && ![catch {font actual $f}]} { return $f }
    if {[info exists ::font_Regular]} { return $::font_Regular }
    return TkDefaultFont
}

# ::merged::StripSized name font delta
#   A font like `font` by `delta` points, made once and reused by every redraw.
proc ::merged::StripSized {name font delta} {
    # `font actual` on a name that does not exist does not raise: Tk reads it as a
    # font description and answers with a fallback, so asking it here never made the
    # font. The names it has are the answer.
    if {[lsearch -exact [font names] $name] < 0} {
        set size [expr {max(7, [font actual $font -size] + $delta)}]
        font create $name -family [font actual $font -family] -size $size
    }
    return $name
}

# ::merged::RemovedHere id games
#   The games of a removal step that this view takes out: the ones named in a
#   database the view holds. Counted with the same key EvalSeq matches on, so the
#   chip says what the view did rather than what the step names.
proc ::merged::RemovedHere {id games} {
    set keys {}
    foreach src [::searchsets::Sources $id] {
        lappend keys [::stack::DbKey [lindex $src 0]]
    }
    set out {}
    foreach game $games {
        if {[lsearch -exact $keys [lindex $game 0]] >= 0} { lappend out $game }
    }
    return $out
}

# ::merged::StripColors
#   The strip is drawn, not styled, so its colours come from the theme it is
#   drawn in: the frame's background for the line, the tree's for the chips, and
#   a shade between both for the edges. A theme that answers none of them gets
#   the plain widget colours.
proc ::merged::StripColors {} {
    set bg ""
    foreach cls {TFrame TLabel} {
        if {$bg ne ""} break
        catch { set bg [ttk::style lookup $cls -background] }
    }
    if {$bg eq ""} { catch { set bg [. cget -background] } }
    if {$bg eq ""} { set bg white }
    set fg ""
    foreach cls {TLabel Treeview TButton} {
        if {$fg ne ""} break
        catch { set fg [ttk::style lookup $cls -foreground] }
    }
    if {$fg eq ""} { set fg black }
    set chip ""
    catch { set chip [ttk::style lookup Treeview -background] }
    if {$chip eq "" || $chip eq $bg} {
        set chip [::merged::Shade $bg [expr {[::merged::IsDark $bg] ? 18 : -10}]]
    }
    set edge [::merged::Shade $chip [expr {[::merged::IsDark $chip] ? 30 : -35}]]
    set mute [::merged::Shade $fg [expr {[::merged::IsDark $bg] ? -60 : 70}]]
    set accent ""
    catch { set accent [ttk::style lookup Treeview -selectbackground] }
    if {$accent eq ""} { set accent $edge }
    return [list $bg $fg $chip $edge $mute $accent]
}

# ::merged::IsDark colour
proc ::merged::IsDark {colour} {
    if {![regexp {^\#(..)(..)(..)$} $colour -> r g b]} { return 0 }
    return [expr {0.299 * [expr {"0x$r"}] + 0.587 * [expr {"0x$g"}] \
        + 0.114 * [expr {"0x$b"}] < 128}]
}

# ::merged::Shade colour delta
#   `colour` moved `delta` steps toward white (positive) or black (negative).
proc ::merged::Shade {colour delta} {
    if {![regexp {^\#(..)(..)(..)$} $colour -> r g b]} { return $colour }
    set out "#"
    foreach part [list $r $g $b] {
        set v [expr {"0x$part" + $delta}]
        if {$v < 0} { set v 0 }
        if {$v > 255} { set v 255 }
        append out [format %02x $v]
    }
    return $out
}

# ::merged::StripRound cv x1 y1 x2 y2 r args
#   A rounded rectangle as one canvas item, so a chip is a single hit target.
#   A smoothed polygon is what a canvas has for this: its corners come out
#   round and it takes a fill and an outline like any other shape.
proc ::merged::StripRound {cv x1 y1 x2 y2 r args} {
    set pts {}
    foreach {x y} [list \
        [expr {$x1 + $r}] $y1 [expr {$x2 - $r}] $y1 \
        $x2 [expr {$y1 + $r}] \
        $x2 [expr {$y2 - $r}] \
        [expr {$x2 - $r}] $y2 [expr {$x1 + $r}] $y2 \
        $x1 [expr {$y2 - $r}] \
        $x1 [expr {$y1 + $r}]] {
        lappend pts $x $y
    }
    return [eval [list $cv create polygon] $pts \
        [list -smooth 1 -splinesteps 12 -width 1] $args]
}

# ::merged::ColorDistance a b
#   How far apart two colours are, 0 (the same) to 765. Used where two colours
#   have to be told apart rather than merely differ.
proc ::merged::ColorDistance {a b} {
    if {![regexp {^\#(..)(..)(..)$} $a -> ar ag ab]} { return 0 }
    if {![regexp {^\#(..)(..)(..)$} $b -> br bg bb]} { return 0 }
    return [expr {abs("0x$ar" - "0x$br") + abs("0x$ag" - "0x$bg") \
        + abs("0x$ab" - "0x$bb")}]
}

# ::merged::StripCounts id
#   How many games the set held after each step, summed over its databases. A
#   position whose filter cannot be read has no count, and its chip shows none.
proc ::merged::StripCounts {id} {
    set counts {}
    set total [::stack::Count [::searchsets::Chain $id]]
    for {set i 1} {$i <= $total} {incr i} {
        lappend counts [::merged::StepCount $id $i]
    }
    return $counts
}

# ::merged::StepCount id leaf
#   How many games the chain has found after step `leaf`, in every database the
#   view holds, or "" when that cannot be counted. Counting walks the level the
#   step left behind, so it is as cheap as reading a filter - but on a large
#   database it is not free, and the Edit stack dialog asks for one step at a
#   time for that reason.
proc ::merged::StepCount {id leaf} {
    set bases [::searchsets::Bases $id]
    set total [::stack::Count [::searchsets::Chain $id]]
    set sum 0
    foreach base $bases {
        set stored ""
        if {$leaf == $total} {
            # The set's own result: the number was read when the sources were
            # written, and again after an edit changed them.
            set stored [::searchsets::Count $id $base]
            if {$stored ne ""} { incr sum $stored; continue }
            set filter ""
            foreach src [::searchsets::Sources $id] {
                if {[lindex $src 0] == $base} { set filter [lindex $src 1] }
            }
        } else {
            # A step inside a bracket leaves its own filter, and the chain's
            # result up to that point is not that filter: the bracket has not been
            # joined with what came before it yet, so the chip says nothing.
            if {![::stack::LeafEndsElement [::searchsets::Chain $id] $leaf]} {
                return ""
            }
            set entry [lindex [::searchsets::Levels $id $base] $leaf]
            # Only this set's own level carries the number it found: a level
            # inherited from the set this one refined names a filter it reads
            # and does not own, and its third field is that filter.
            set stored ""
            switch -- [lindex $entry 0] {
                own { set stored [lindex $entry 2] }
                ref {
                    if {[llength $entry] > 3} { set stored [lindex $entry 3] }
                }
            }
            if {$stored ne ""} { incr sum $stored; continue }
            set filter [::stack::LevelFilter $base $entry]
        }
        if {$filter eq "" || [catch {sc_filter count $base $filter} n]} {
            return ""
        }
        incr sum $n
    }
    return $sum
}

# ::merged::StripTokens id
#   The strip as tokens, each {kind text leaf path count applied mark}:
#     step <text> <leaf> <path> <count> <applied> <mark>
#                                        a search or a removal, clickable, with
#                                        an x to drop it; `applied` is 0 for a
#                                        step the view has walked past, which is
#                                        drawn muted; `mark` says what stands at
#                                        its left - `inv` a step that is
#                                        inverted, `not` one that is not, and
#                                        `remove` a removal, which is never
#                                        inverted
#     op   <text> ""     <path> ""             the operator the step joins with
#     paren <text> ""    ""     ""             a bracket
#   The `leaf` field is the step's evaluation position, which a narrow window
#   counts when it hides some; the path is what an edit needs to name the node.
proc ::merged::StripTokens {id} {
    set stack [::searchsets::Stack $id]
    set counts [::merged::StripCounts $id]
    set ::merged::stripLeaf_($id) 0
    set reached [::stack::Count [::searchsets::Chain $id]]
    return [::merged::StripNodes $id $stack $counts {} $reached]
}

# ::merged::StripNodes id nodes counts ?prefix?
#   The tokens of one node list. Every step's operator is drawn before it, the
#   first included - it is applied, so it has to be visible. A bracket's is its
#   first member's, drawn before the bracket's own row.
proc ::merged::StripNodes {id nodes counts {prefix {}} {reached -1}} {
    set out {}
    set i 0
    foreach node $nodes {
        set path [concat $prefix [list $i]]
        if {[::stack::IsGroup $node]} {
            # The bracket's own operator, drawn unless the bracket is the first
            # member of another: then the outer bracket already carries it.
            if {$prefix eq "" || $i > 0} {
                lappend out [list op [string toupper [::stack::JoinOp $node]] "" $path ""]
            }
            lappend out [list paren "(" "" "" ""]
            lappend out {*}[::merged::StripNodes $id \
                [::stack::Members $node] $counts $path $reached]
            lappend out [list paren ")" "" "" ""]
        } else {
            # Every step shows the operator it is joined with - the chain's first
            # too, since the reader sets it there and it is applied. The first
            # member of a bracket is the exception: its operator IS the bracket's,
            # already drawn on the bracket's own row, and drawing it again reads as
            # two.
            if {$prefix eq "" || $i > 0} {
                lappend out [list op [string toupper [::stack::JoinOp $node]] "" $path ""]
            }
            incr ::merged::stripLeaf_($id)
            set leaf $::merged::stripLeaf_($id)
            set count [lindex $counts [expr {$leaf - 1}]]
            set text ""
            if {![::stack::IsRemove $node]} {
                set text [::stack::Label [::stack::StepOf $node]]
            }
            # Every chip carries a mark at its left: the sign when a step can be
            # inverted, and the removal's own sign for the step that cannot.
            set mark "not"
            if {[::stack::IsRemove $node]} {
                set mark "remove"
                # Only the games this view has: a removal step names games in every
                # database it was made in, and the ones in databases this view does
                # not hold are not games it removed.
                set text [::stack::RemoveLabel \
                    [::merged::RemovedHere $id [::stack::RemovedGames $node]]]
            } elseif {[::stack::Inverted $node]} {
                set mark "inv"
            }
            set applied [expr {$reached < 0 || $leaf <= $reached}]
            lappend out [list step $text $leaf $path $count $applied $mark]
        }
        incr i
    }
    return $out
}

# ::merged::StripTarget stack path
#   The path an operator edit on this node has to reach: a group has no operator
#   of its own, so its join operator is its first member's, recursively.
proc ::merged::StripTarget {stack path} {
    set node [::stack::Get $stack $path]
    if {$node eq "" || ![::stack::IsGroup $node]} { return $path }
    return [::merged::StripTarget $stack [concat $path {0}]]
}

# ::merged::StripToggleOp win path
#   Flips the operator the step at `path` joins with, and replays from there.
proc ::merged::StripToggleOp {win path} {
    set id [::merged::SetOf $win]
    if {$id eq ""} { return }
    set stack [::searchsets::Stack $id]
    set path [::merged::StripTarget $stack $path]
    set node [::stack::Get $stack $path]
    if {$node eq "" || [::stack::IsRemove $node]} { return }
    set op [::stack::JoinOp $node]
    set op [expr {$op eq "or" ? "and" : "or"}]
    ::merged::StripEdit $win [::stack::Replace $stack $path \
        [::stack::WithOp $node $op]]
}

# ::merged::StripToggleInvert win path
#   Turns the step at `path` over: the mark at its left goes from faint to solid
#   and the chain is re-run from that step. A removal is never inverted - the
#   games it names were taken out one at a time - so its mark is not a control.
#   An edit is the end of walking: the view shows the whole chain again, from
#   the step that changed.
proc ::merged::StripToggleInvert {win path} {
    set id [::merged::SetOf $win]
    if {$id eq ""} { return }
    set stack [::searchsets::Stack $id]
    set node [::stack::Get $stack $path]
    if {$node eq "" || [::stack::IsGroup $node] || [::stack::IsRemove $node]} {
        return
    }
    set out [::stack::Replace $stack $path \
        [::stack::WithInverted $node [expr {[::stack::Inverted $node] ? 0 : 1}]]]
    ::merged::StripEdit $win $out
}

# ::merged::StripWalk win leaf
#   Walks the chain to a point: the view shows the result of the first `leaf`
#   searches, and the ones after it stay in the chain, drawn muted. Nothing is
#   deleted - clicking the last step applies the whole chain again - so the
#   strip can be walked back and forth to see what each step did.
proc ::merged::StripWalk {win leaf} {
    set id [::merged::SetOf $win]
    if {$id eq ""} { return }
    set stack [::searchsets::Stack $id]
    set total [::stack::Count $stack]
    if {$total < 1} { return }
    set cur [::searchsets::Cursor $id]
    set now [expr {$cur eq "" ? $total : $cur}]
    if {$leaf >= $total} {
        if {$cur eq ""} { return }
        # The whole chain again: the steps that were walked past are run once
        # more, from the first of them.
        set want ""
        set start [expr {$now + 1}]
    } else {
        if {$leaf == $now} { return }
        # Going down costs nothing: the level the walk stops at is still live
        # and the ones above it are released. Coming back up runs the steps
        # that were walked past.
        set want $leaf
        set start [expr {$now + 1}]
    }
    ::searchsets::SetCursor $id $want
    set short [::searchsets::Chain $id]
    if {[catch {::stack::ApplyEdits $id $short $start 0} msg opts]} {
        # A Stop leaves the sources where they were, so the walk is undone with
        # them: the line must not show a result that was never applied.
        ::searchsets::SetCursor $id $cur
        if {[dict exists $opts -errorcode] &&
            [dict get $opts -errorcode] eq $::ERROR::UserCancel} {
            ::merged::DrawStrip $win
            return
        }
        ERROR::MessageBox $msg
        ::merged::DrawStrip $win
        return
    }
    ::notify::SearchSetsChanged
    ::merged::Sync $win
    ::merged::DrawStrip $win
    return
}

# ::merged::StripDropStep win path
#   Takes the step at `path` out of the chain and replays what is left of it.
proc ::merged::StripDropStep {win path} {
    set id [::merged::SetOf $win]
    if {$id eq ""} { return }
    set stack [::searchsets::Stack $id]
    set out [::stack::Delete $stack $path]
    if {$out eq $stack} { return }
    ::merged::StripEdit $win $out
}

# ::merged::StripEdit win stack
#   Writes an edit made on the strip and replays from the step that changed. A
#   Stop keeps the chain the reader asked for, with the databases it managed to
#   bring to it, exactly as the dialog's Apply does.
proc ::merged::StripEdit {win stack} {
    set id [::merged::SetOf $win]
    if {$id eq ""} { return }
    if {[catch {::stack::ApplyEdits $id $stack} msg opts]} {
        if {[dict exists $opts -errorcode] &&
            [dict get $opts -errorcode] eq $::ERROR::UserCancel} {
            ::merged::DrawStrip $win
            return
        }
        ERROR::MessageBox $msg
    }
    ::notify::SearchSetsChanged
    ::merged::Sync $win
    ::merged::DrawStrip $win
    return
}

# ::merged::DrawStrip win
#   Draws the chain of the view on one line: chips for the steps with the
#   operator each joins with in front of it, brackets around a group, and the
#   games the reader removed as a chip of their own. Everything on the line is a
#   control: the operator flips on a click, the x on a chip drops that step, and
#   the chip itself opens the chain for more.
#   The default view is not the result of a search and has no chain, so it has
#   no strip.
proc ::merged::DrawStrip {win} {
    if {![winfo exists $win.strip]} { return }
    set strip $win.strip
    set id [::merged::SetOf $win]
    if {$id eq "" || [::searchsets::Get $id] eq ""} {
        # No chain: the row stays (the databases button lives there), the
        # drawing goes, and so does the way into a chain that is not there.
        pack forget $strip.rows
        pack forget $strip.edit
        return
    }
    pack $strip -fill x -side top
    pack $strip.edit -side right -padx {6 4} -pady 2
    pack $strip.rows -side left -fill x -expand 1 -padx {2 2}
    set ::merged::strip($win) [::merged::StripTokens $id]
    unset -nocomplain ::merged::shown_($win)
    # Fit decides what the line holds, and draws it: a strip that has not been
    # given a width yet shows all of it, and the Configure that follows fits it.
    ::merged::FitStrip $win
}

# ::merged::DrawStripNow win
#   The drawing half: lays out the tokens that FitStrip says are visible.
proc ::merged::DrawStripNow {win} {
    set strip $win.strip
    set cv $strip.rows
    if {![winfo exists $cv]} { return }
    $cv delete all
    set tokens $::merged::strip($win)
    if {![llength $tokens]} { return }
    lassign [::merged::StripColors] bg fg chipBg edge mute accent
    $cv configure -background $bg
    set font [::merged::StripFont $cv]
    set small [::merged::StripSized ::mergedStripSmall $font -1]
    set bold [::merged::StripSized ::mergedStripBold $font 0]
    catch { font configure $bold -weight bold }
    if {![info exists ::merged::stripBoldDone]} {
        set ::merged::stripBoldDone 1
    }
    set lead 0
    if {[info exists ::merged::shown_($win)]} {
        set lead [lindex $::merged::shown_($win) 0]
        if {$lead eq ""} { set lead 0 }
    }
    set hidden 0
    set walkMark 0
    for {set i 0} {$i < $lead} {incr i} {
        if {[lindex $tokens $i 0] eq "step"} { incr hidden }
    }
    set pad 4
    set x 6
    set hgt [winfo height $cv]
    if {$hgt <= 1} { set hgt 26 }
    set mid [expr {$hgt / 2}]
    set h 22
    set top [expr {$mid - $h / 2}]
    set bottom [expr {$top + $h}]
    if {$hidden > 0} {
        set text [format [::tr StackEarlier] $hidden]
        set tw [font measure $small $text]
        set tag "more"
        ::merged::StripRound $cv $x $top [expr {$x + $tw + 10}] $bottom 5 \
            -fill $chipBg -outline $edge -tags [list $tag more]
        $cv create text [expr {$x + 5}] $mid -text $text -anchor w \
            -font $small -fill $fg -tags [list $tag more]
        $cv bind $tag <Button-1> [list ::merged::StripAct $win open {}]
        $cv bind $tag <Enter> [list $cv configure -cursor hand2]
        $cv bind $tag <Leave> [list $cv configure -cursor ""]
        incr x [expr {$tw + 10 + [::merged::StripGap]}]
    }
    set i 0
    foreach token $tokens {
        incr i
        if {$i <= $lead} { continue }
        lassign $token kind text leaf path count applied mark
        if {$applied eq ""} { set applied 1 }
        if {$kind eq "paren"} {
            $cv create text $x $mid -text $text -anchor w \
                -font $bold -fill $mute
            incr x [expr {[font measure $bold $text] + 4}]
            continue
        }
        if {$kind eq "op"} {
            set tag "op$i"
            set tw [font measure $small $text]
            ::merged::StripRound $cv $x $top [expr {$x + $tw + 8}] $bottom 5 \
                -fill $bg -outline $edge -tags [list $tag op]
            $cv create text [expr {$x + 4}] $mid -text $text -anchor w \
                -font $small -fill $fg -tags [list $tag op]
            # The operator before a removal is drawn but is not a control: a
            # removal subtracts in place, and StripToggleOp leaves it alone.
            set removal 0
            catch {
                set removal [::stack::IsRemove [::stack::Get \
                    [::searchsets::Stack [::merged::SetOf $win]] $path]]
            }
            # A removal's operator is not a control either, and a canvas keeps a
            # tag's bindings after the items carrying it are gone: a chain that
            # redraws a removal where a search used to be would hand it that
            # search's action. Cleared, like the invert mark below.
            if {!$removal} {
                $cv bind $tag <Button-1> [list ::merged::StripAct $win op $path]
                $cv bind $tag <Enter> [list $cv configure -cursor hand2]
                $cv bind $tag <Leave> [list $cv configure -cursor ""]
            } else {
                $cv bind $tag <Button-1> {}
                $cv bind $tag <Enter> {}
                $cv bind $tag <Leave> {}
            }
            incr x [expr {$tw + 8 + [::merged::StripGap]}]
            continue
        }
        # A step - a search or a removal: a chip, a mark at its left, and an x
        # of its own. A step the view has walked past is not part of the result,
        # and saying so takes more than a quieter colour: it is drawn hollow with
        # a dashed outline, its text is muted, it carries no count, and the line
        # is divided before it, so the applied part and the rest cannot be
        # mistaken for each other.
        set unapplied [expr {!$applied}]
        if {$unapplied && !$walkMark} {
            # The line is divided where the result stops: everything left of
            # this mark is applied, everything right of it is not.
            set walkMark 1
            $cv create line [expr {$x + 2}] [expr {$top - 5}] \
                [expr {$x + 2}] [expr {$bottom + 5}] \
                -fill $mute -dash {2 3} -width 1 -tags [list walkmark]
            incr x 9
        }
        set ctext $text
        set tw [font measure $font $ctext]
        set cw 0
        set hasCount [expr {$count ne "" && $applied}]
        if {$hasCount} { set cw [font measure $small [::utils::thousands $count 100000]] }
        # The mark is room the chip has to leave for itself, on every chip: the
        # text of one chip then lines up with the next whether or not a step of
        # the chain is inverted.
        set mw [::merged::StripMarkWidth $small]
        set width [expr {$tw + 14 + 16 + $mw}]
        if {$hasCount} { set width [expr {$width + 6 + $cw}] }
        set tag "c$i"
        if {$unapplied} {
            # Square and dashed, so it cannot be mistaken for a chip that is
            # applied even where the theme's two fills are close: a canvas
            # polygon takes no dash, so the walked-past chip is a rectangle.
            $cv create rectangle [expr {$x + 1}] $top \
                [expr {$x + $width - 1}] $bottom \
                -fill $bg -outline $mute -dash {3 3} -width 1 \
                -tags [list $tag chip unapplied]
        } else {
            ::merged::StripRound $cv $x $top [expr {$x + $width}] $bottom 5 \
                -fill $chipBg -outline $edge -tags [list $tag chip]
        }
        # The mark at the chip's left: faint when the step is upright, solid
        # when it is inverted, and the removal's own sign on a step that is
        # never inverted. It carries its own tag and nothing else, so a click on
        # it is a click on the mark and not on the chip that walks the chain.
        set mkx [expr {$x + 7}]
        set mkT [list ${tag}inv]
        # The state of a step has to be legible without close reading, so an
        # inverted step carries a filled badge: the glyph is knocked out of the
        # text colour rather than tinted. Upright steps keep a faint glyph in the
        # same place, so every chip's text starts at the same column and there is
        # always something to aim at.
        if {$mark eq "remove"} {
            $cv create text $mkx $mid -text "\u2296" -anchor w -font $small \
                -fill $mute -tags $mkT
        } elseif {$mark eq "inv"} {
            if {$unapplied} {
                $cv create rectangle [expr {$x + 4}] [expr {$mid - 6}] \
                    [expr {$x + 3 + $mw}] [expr {$mid + 6}] -outline $mute \
                    -fill $bg -tags $mkT
                $cv create text $mkx $mid -text "\u00ac" -anchor w -font $small \
                    -fill $mute -tags $mkT
            } else {
                $cv create rectangle [expr {$x + 4}] [expr {$mid - 6}] \
                    [expr {$x + 3 + $mw}] [expr {$mid + 6}] -outline $fg \
                    -fill $fg -tags $mkT
                $cv create text $mkx $mid -text "\u00ac" -anchor w -font $small \
                    -fill $bg -tags $mkT
            }
        } else {
            $cv create text $mkx $mid -text "\u00ac" -anchor w -font $small \
                -fill $mute -tags $mkT
        }
        # A removal's mark is not a control: there is nothing to invert there.
        # Its tag is cleared rather than left alone, because a canvas keeps a
        # tag's bindings after the items that carried it are gone: a chain that
        # redraws a removal where a search used to be would otherwise hand it
        # that search's action.
        if {$mark ne "remove"} {
            $cv bind ${tag}inv <Button-1> [list ::merged::StripAct $win invert $path]
            $cv bind ${tag}inv <Enter> [list $cv configure -cursor hand2]
            $cv bind ${tag}inv <Leave> [list $cv configure -cursor ""]
        } else {
            $cv bind ${tag}inv <Button-1> {}
            $cv bind ${tag}inv <Enter> {}
            $cv bind ${tag}inv <Leave> {}
        }
        set ink [expr {$applied ? $fg : $mute}]
        $cv create text [expr {$x + 7 + $mw}] $mid -text $ctext -anchor w \
            -font $font -fill $ink -tags [list $tag chip]
        if {$hasCount} {
            $cv create text [expr {$x + 7 + $mw + $tw + 6}] $mid \
                -text [::utils::thousands $count 100000] -anchor w \
                -font $small -fill $mute -tags [list $tag chip]
        }
        set xm [expr {$x + $width - 12}]
        $cv create text $xm $mid -text "\u00d7" -anchor c -font $small \
            -fill $mute -tags [list ${tag}x x]
        if {$kind eq "step"} {
            $cv bind $tag <Button-1> [list ::merged::StripAct $win walk $leaf]
        } else {
            $cv bind $tag <Button-1> [list ::merged::StripAct $win open {}]
        }
        $cv bind $tag <Enter> [list $cv configure -cursor hand2]
        $cv bind $tag <Leave> [list $cv configure -cursor ""]
        $cv bind ${tag}x <Button-1> [list ::merged::StripAct $win dropstep $path]
        $cv bind ${tag}x <Enter> [list $cv configure -cursor hand2]
        $cv bind ${tag}x <Leave> [list $cv configure -cursor ""]
        incr x [expr {$width + [::merged::StripGap]}]
    }
    return
}

# ::merged::StripGap
#   The pixels the line leaves after a chip. One number for the drawing and the
#   fit, because a fit that guesses it differently clips the end of the chain.
proc ::merged::StripGap {} {
    return 6
}

# ::merged::StripMarkWidth small
#   The room a chip's mark takes at its left. One width for every mark, so the
#   labels of a chain line up whether a step is inverted, upright or a removal.
proc ::merged::StripMarkWidth {small} {
    set w [font measure $small "\u00ac"]
    set w2 [font measure $small "\u2296"]
    return [expr {(($w > $w2) ? $w : $w2) + 4}]
}

# ::merged::StripAct win action arg
#   What a click on the line does. Every drawn thing carries its own action as
#   a canvas binding on its tag, so a click finds what it landed on however the
#   line is scrolled, refitted or redrawn - there is no coordinate arithmetic
#   to get wrong, and nothing to keep in step with the drawing.
proc ::merged::StripAct {win action arg} {
    switch -- $action {
        open     { ::merged::EditStack $win }
        walk     { ::merged::StripWalk $win $arg }
        op       { ::merged::StripToggleOp $win $arg }
        invert   { ::merged::StripToggleInvert $win $arg }
        dropstep { ::merged::StripDropStep $win $arg }
    }
}

# ::merged::StripWidths tokens font small
#   What each token costs on the line, in pixels: the drawn widths, because the
#   line is drawn and nothing asks a widget how wide it would like to be.
proc ::merged::StripWidths {tokens font small} {
    set out {}
    set markW [::merged::StripMarkWidth $small]
    foreach token $tokens {
        lassign $token kind text leaf path count
        switch -- $kind {
            step {
                set w [expr {[font measure $font $text] + 30 + $markW}]
                if {$count ne ""} {
                    incr w [expr {[font measure $small \
                        [::utils::thousands $count 100000]] + 6}]
                }
            }
            op   { set w [expr {[font measure $small $text] + 14}] }
            default { set w [expr {[font measure $font $text] + 10}] }
        }
        # DrawStripNow steps over the gap after every chip, so a chip costs its
        # own width and the gap that follows it; a fit that leaves the gap out
        # keeps too many and runs the first of them under the edge.
        lappend out [expr {$w + [::merged::StripGap]}]
    }
    return $out
}

# ::merged::FitStrip win
#   A strip longer than the line shows the tail that fits. When something has to
#   be left out, the line starts with an "… N earlier" chip that opens the
#   chain - a search that is not drawn has no controls left on the line - and
#   that chip costs the room it takes, so it is counted twice: once as if it
#   were there, once not, until the answer stops changing.
proc ::merged::FitStrip {win} {
    if {![info exists ::merged::strip($win)]} { return }
    set strip $win.strip
    if {![winfo exists $strip.rows]} { return }
    set tokens $::merged::strip($win)
    if {![llength $tokens]} {
        # An empty chain draws nothing, and the line that was there goes with
        # it: leaving the last drawing up would leave chips for searches that
        # are no longer in the chain.
        ::merged::DrawStripNow $win
        return
    }
    set font [::merged::StripFont $strip]
    set small [::merged::StripSized ::mergedStripSmall $font -1]
    set widths [::merged::StripWidths $tokens $font $small]
    set width [winfo width $strip]
    if {$width <= 1} {
        if {![info exists ::merged::shown_($win)]} {
            set ::merged::shown_($win) {0}
            ::merged::DrawStripNow $win
        }
        return
    }
    set btnW [expr {[winfo reqwidth $strip.edit] + 12}]
    # The line is packed between two buttons: the databases on the left and Edit
    # on the right. Both take room off the canvas, and a fit that counts only
    # one of them puts the tail chips past the end, which is the end the reader
    # is working from.
    set dbsW 0
    if {[winfo exists $strip.dbs]} { set dbsW [expr {[winfo reqwidth $strip.dbs] + 6}] }
    set avail [expr {$width - $btnW - $dbsW - 10}]

    # A walked line is divided before the first step it has not applied, and the
    # divider takes room of its own: a fit that leaves it out puts the last chip
    # under the edge.
    set setId ""
    catch { set setId [::merged::SetOf $win] }
    if {$setId ne ""} {
        set cur ""
        catch { set cur [::searchsets::Cursor $setId] }
        if {$cur ne ""} { incr avail -9 }
    }
    set morePx [expr {[font measure $small [format [::tr StackEarlier] 99]] + 22}]
    # The count chip is room the line has to leave: it is reserved by the fit,
    # not taken off the width as well, or the chip in front of it is the one that
    # gets cut off by the button that ends the line.
    set first [::merged::StripFirst $tokens $widths $avail 0]
    if {$first > 0} {
        set first [::merged::StripFirst $tokens $widths $avail $morePx]
    }
    if {[info exists ::merged::shown_($win)] &&
        [lindex $::merged::shown_($win) 0] eq $first} {
        return
    }
    set ::merged::shown_($win) [list $first]
    ::merged::DrawStripNow $win
}

# ::merged::StripFirst tokens widths avail ?leadWidth?
#   The index of the first token that fits when the line is laid out from the
#   end, `leadWidth` pixels being reserved for the count in front of it.
proc ::merged::StripFirst {tokens widths avail {leadWidth 0}} {
    set used $leadWidth
    set first [llength $tokens]
    for {set i [expr {[llength $tokens] - 1}]} {$i >= 0} {incr i -1} {
        set w [lindex $widths $i]
        if {$used + $w > $avail} { break }
        incr used $w
        set first $i
    }
    # Nothing fits: the line shows the count alone rather than a chip cut off by
    # the button that ends the line, so no token is drawn.
    return $first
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
        # The number is the view's, and it is written on the set so that the
        # window keeps its name across a refine, a close and a reopen.
        catch { ::searchsets::SetNumber $key $::merged::no($w) }
    }
    if {[winfo exists $w]} { destroy $w }

    ::win::createWindow $w [::tr MergedListTitle] 800x400

    # One row over the games: the databases the list holds, the chain that
    # made it, and the way into the chain. The row is always there - the
    # databases are as true of a plain merged list as of a view - and only the
    # chain is drawn or left out of it.
    set strip [ttk::frame $w.strip]
    pack $strip -fill x -side top
    ttk::button $strip.dbs -text [format [::tr MergedDatabases] 0] \
        -command [list ::merged::Membership $w]
    pack $strip.dbs -side left -padx {6 4} -pady 2
    ttk::button $strip.edit -text "[::tr StackEdit]\u2026" \
        -command [list ::merged::EditStack $w]
    pack $strip.edit -side right -padx {6 4} -pady 2
    canvas $strip.rows -height 28 -highlightthickness 0 -borderwidth 0 \
        -yscrollincrement 1
    pack $strip.rows -side left -fill x -expand 1 -padx {2 2}
    bind $strip <Configure> [list ::merged::FitStrip $w]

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

    # A <Destroy> binding on a toplevel also runs for every child that is
    # destroyed (the toplevel is in a child's bindtags), so it says which
    # widget went: redrawing the strip destroys its chips, and that must not
    # take the window and its set with it.
    bind $w <Destroy> [list ::merged::Forgot %W $w]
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
    ::merged::ReleaseCaches $w
    # `chain` and `shown_` are what the line was drawn from, and `strip` is what
    # it draws: with the window gone they are state nothing can reach again.
    foreach arr {sources names state page rows over crit held size no chain shown_ strip} {
        unset -nocomplain ::merged::${arr}($w)
    }
    catch { destroy $w }
}

# ::merged::Forgot eventWidget w
#   The window is gone. Its set goes with it: a set with no view would keep its
#   filters alive with nothing on screen to show or close them. A child
#   destroyed by a redraw reaches this binding too (`eventWidget` is not `w`),
#   and is ignored.
proc ::merged::Forgot {eventWidget w} {
    if {$eventWidget ne $w} { return }
    variable views
    set key [::merged::KeyOf $w]
    if {$key eq ""} { return }
    dict unset views $key
    ::merged::ReleaseCaches $w
    # `chain` and `shown_` are what the line was drawn from, and `strip` is what
    # it draws: with the window gone they are state nothing can reach again.
    foreach arr {sources names state page rows over crit held size no chain shown_ strip} {
        unset -nocomplain ::merged::${arr}($w)
    }
    if {$key ne "default"} { catch { ::searchsets::CloseChain $key } }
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
    # A reference is kept while its database and criterion are unchanged - taking
    # it again would be a leak, and giving it up would rebuild the whole cache on
    # every refresh. Entries for databases that left or a criterion that changed
    # are released; only the missing ones are created.
    set want [::merged::Bases $win]
    if {[info exists ::merged::held($win)]} {
        dict for {base held} $::merged::held($win) {
            if {[lsearch -exact $want $base] < 0 || $held ne $fetch} {
                catch { sc_base sortcache $base release $held }
                dict unset ::merged::held($win) $base
            }
        }
    }
    foreach base $want {
        if {[info exists ::merged::held($win)] && [dict exists $::merged::held($win) $base]} {
            continue
        }
        if {![catch { sc_base sortcache $base create $fetch }]} {
            dict set ::merged::held($win) $base $fetch
        }
    }
    set ::merged::crit($win) $fetch
    set ::merged::page($win) [::merged::PageSize $win]
    set ::merged::state($win) [::mergedlist::Create $::merged::sources($win) \
        $crit $::merged::page($win)]
    ::merged::Show $win page
    # TEMP: window-open timing probe (development only; remove before the PR).
    catch { ::win::timingProbeMark $win open }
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
#   rather than a page, so the page is produced from it. A "page" past the
#   last one, or a "previous" from the first, draws nothing and leaves the page
#   on screen as it was.
proc ::merged::Show {win op} {
    if {![::merged::Alive $win]} { return }
    set state $::merged::state($win)
    set size [::merged::PageSize $win]
    set ::merged::page($win) $size
    if {$op eq "page"} {
        # Next page past the last one finds no rows. Taking that empty page
        # would push a cursor on the back stack, so Previous would need an
        # extra press to return (issue #743). An empty page is kept only as
        # the first page of a search that matched nothing.
        set had [llength [dict get $state back]]
        lassign [::mergedlist::Page $state $size] rows next
        if {![llength $rows] && $had} { return }
        set state $next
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
#   A list with no row in it gives nothing to measure, and the heading is about
#   as tall as a row: a page sized now (a view that opened empty and is refined
#   to a result) must not count the heading as one of its rows.
proc ::merged::HeadingHeight {list} {
    set first [lindex [$list children {}] 0]
    if {$first eq ""} { return [::merged::RowHeight $list] }
    set box {}
    catch { set box [$list bbox $first] }
    # A row scrolled out of view has no box: the heading is about a row tall.
    if {[llength $box] != 4} { return [::merged::RowHeight $list] }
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
        set rh [expr {[font metrics [::merged::FontOf $list] -linespace] + 2}]
    }
    return [expr {$rh > 0 ? $rh : 20}]
}

# ::merged::PagerMode win mode
#   The reader picked a pager mode. It is an application option: every view and
#   the next start use it too.
proc ::merged::PagerMode {win mode} {
    set ::merged::pagerMode $mode
    # Every view uses the mode, so every open one is paged by it.
    set wins $win
    foreach key [dict keys $::merged::views] {
        set w [dict get $::merged::views $key]
        if {$w ne $win && [winfo exists $w]} { lappend wins $w }
    }
    foreach w $wins {
        if {[info exists ::merged::state($w)]} { ::merged::Repage $w }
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
        # `identify column` answers with a position (#2); the override is kept
        # by the column's own name, which is what FitColumns looks for.
        catch { set tag [$win.body.list column $tag -id] }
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
    if {[info exists ::merged::held($win)]} {
        dict for {base crit} $::merged::held($win) {
            catch { sc_base sortcache $base release $crit }
        }
    }
    unset -nocomplain ::merged::held($win)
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
    # The database's own name, or its file name without the extension: a row
    # says which database a game came from, not what kind of file that is.
    if {[catch {::file::BaseName $base} name]} { return "" }
    return $name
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
        # The database's file, not its displayed name: two databases can carry
        # the same name, and a handle that was closed can be given to another.
        set same 0
        if {[info exists ::merged::paths($win)] && [dict exists $::merged::paths($win) $base]} {
            set was [dict get $::merged::paths($win) $base]
            catch { set same [expr {[::dbselect::PathOf $base] eq $was}] }
        }
        if {$same} {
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
        $m add separator
        # The two whole-chain actions of the view, appended from the entry points
        # a filter menu already has: Negate, and a selection edit.
        $m add command -label [::tr SearchNegate] -command [list ::merged::NegateStack $win]
        $m add command -label [::tr MergedRemoveFromFilter] \
            -command [list ::merged::ExcludeSelection $win]
    }
    # Negate is offered only where it is the complement: a chain joined with the
    # set by OR has none this model can write, and the dialog says the same by
    # disabling its own button.
    set id [::merged::SetOf $win]
    set ok [expr {$id ne "" && [::stack::Negatable [::searchsets::Stack $id]]}]
    for {set i 0} {$i <= [$m index end]} {incr i} {
        if {[$m type $i] eq "command" && [$m entrycget $i -label] eq [::tr SearchNegate]} {
            $m entryconfigure $i -state [expr {$ok ? "normal" : "disabled"}]
            break
        }
    }
    tk_popup $m $absX $absY
}

# ::merged::NegateStack win
#   The right-click Negate: the chain turned over by De Morgan's dual, every
#   search step inverted and every join swapped. A second Negate is the chain it
#   started from. The games the reader removed stay removed - they are steps of
#   the chain and Negate does not touch them. This is a property of the view's
#   chain, not an operation on a database's filter.
proc ::merged::NegateStack {win} {
    set id [::merged::SetOf $win]
    if {$id eq ""} {
        tk_messageBox -parent $win -icon info -title scidCommunity \
            -message [::tr MergedNoSet]
        return
    }
    ::merged::StripEdit $win [::stack::Negate [::searchsets::Stack $id]]
}

# ::merged::ExcludeSelection win
#   The selected rows as a removal step of the view's chain: the games the
#   reader picks stop being part of the result, and the step stays in the chain
#   where a fork inherits it and where it can be dropped again.
proc ::merged::ExcludeSelection {win} {
    set id [::merged::SetOf $win]
    if {$id eq ""} {
        tk_messageBox -parent $win -icon info -title scidCommunity \
            -message [::tr MergedNoSet]
        return
    }
    set rows [::merged::Selection $win]
    if {![llength $rows]} { return }
    set games {}
    foreach id2 $rows {
        lassign [::merged::Parts $id2] base gnum ply
        lappend games [list $base $gnum]
    }
    # The full stored chain, for the same reason the other chain actions use it:
    # StripEdit publishes what it is given, so a chain cut at the walk cursor would
    # delete the steps past it. The removal is appended after them and only it is
    # re-run - and, like every other edit to the chain, publishing it ends the walk:
    # the reader is shown the whole chain without those games, not the step they
    # were looking at.
    ::merged::StripEdit $win \
        [concat [::searchsets::Stack $id] [list [::stack::RemoveStep $games]]]
}

# ::merged::Membership win
#   The view's databases, edited in the database picker itself: the same list,
#   the same rows, offered without the views tab, with the databases the view
#   already holds ticked. OK makes the ticked set the view's membership: a
#   database that is new to the view joins and has the view's stack applied
#   inside it, an unticked one leaves and its filters go back.
proc ::merged::Membership {win} {
    set id [::merged::SetOf $win]
    if {$id eq ""} {
        tk_messageBox -parent $win -icon info -title scidCommunity \
            -message [::tr MergedNoSet]
        return
    }
    set paths {}
    foreach base [::searchsets::Bases $id] {
        catch { lappend paths [::dbselect::PathOf $base] }
    }
    set ::merged::memberTarget [dict create kind databases paths $paths]
    ::dbselect::Open ::merged::memberTarget -parent $win -tabs databases \
        -select $paths -requirechange 1 -remember 0 \
        -title [format "%s \u00b7 %s" [::tr MergedMembersTitle] \
                    [format [::tr MergedViewTitle] [::searchsets::Number $id]]] \
        -command [list ::merged::MembershipApply $win $id]
}

# ::merged::MembershipApply win id
#   What the picker's OK means here: the ticks it left behind are the view's
#   databases. Arrivals first, because a departure can empty the set, and with it
#   the stack an arrival has to replay; the notification each one sends redraws
#   the view. An arrival that cannot join (a file that will not open, a replay
#   that fails or is stopped) is reported where it fails and holds the departures
#   back; arrivals that had already joined stay, so the view may end up with
#   some of what was asked for.
proc ::merged::MembershipApply {win id} {
    if {[::searchsets::Get $id] eq ""} { return }
    set chosen {}
    foreach path [dict get $::merged::memberTarget paths] {
        lappend chosen [::dbselect::CanonKey $path]
    }
    set held {}
    foreach base [::searchsets::Bases $id] {
        set path ""
        catch { set path [::dbselect::PathOf $base] }
        lappend held $base $path
    }
    # Arrivals first. A database leaving can be the set's last one, and the set
    # going takes with it the stack an arrival has to replay.
    set failed 0
    foreach path [dict get $::merged::memberTarget paths] {
        set key [::dbselect::CanonKey $path]
        set member 0
        foreach {base was} $held {
            if {[::dbselect::CanonKey $was] eq $key} { set member 1; break }
        }
        if {$member} { continue }
        # A file that is not open is opened here, as a search opens one, and the
        # stack is replayed into the database it turned out to be.
        set resolved [::dbselect::Resolve [dict create kind databases paths [list $path]]]
        set ids [dict get $resolved ids]
        if {![llength $ids]} {
            ::search::reportOpenFailures_ $win [dict get $resolved failed]
            set failed 1
            continue
        }
        set base [lindex $ids 0]
        set filter [::search::MemberFilter_ $id $base]
        if {$filter eq ""} { set failed 1; continue }
        if {![::searchsets::AddSource $id $base $filter]} {
            catch { sc_filter release $base $filter }
        }
    }
    # What the ticks did not keep goes now, with the stack already replayed into
    # what they added.
    # A member that could not join holds the departures back: they would
    # otherwise take the last database, and the view with it, for nothing.
    if {!$failed && [::searchsets::Get $id] ne ""} {
        foreach {base path} $held {
            if {[lsearch -exact $chosen [::dbselect::CanonKey $path]] < 0} {
                ::searchsets::PruneSource $id $base 1
            }
        }
    }
}