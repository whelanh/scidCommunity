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
    # id -> {sources paths parent step stack levels ids created}, sources
    # being {{base filter} ...}, paths the selection it was searched over, kept
    # so a list can name it the way the selector names a selection, and step the
    # operation that made it ({op options hack invert native}, or "" for a set
    # made by something that is not a search).
    #
    # stack is the chain the view draws (see search/stack.tcl): the searches
    # that produced the set, oldest first, with their operators, inverts and
    # brackets, and the games the reader removed, which are chain steps too.
    # levels holds, per database, the filter each step of the chain left: it is
    # what makes removing the last step free and re-running from a middle one
    # possible.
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
proc ::searchsets::Create {sources {paths {}} {parent ""} {step ""} {grounds {}}} {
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

    # The stack the view draws. A refine is the parent's chain plus its own
    # step; a reset search starts a new chain, because that is what IGNORE says.
    set stack {}
    set levels [dict create]
    set op ""
    set invert 0
    if {$step ne ""} {
        set op [lindex $step 0]
        set invert [lindex $step 3]
    }
    set inherits 1
    # RESET is the reader saying "start a new stack here". It is a directive, not
    # an operator: the step it makes first carries AND, which is what it keeps and
    # what it shows again if it is moved down. RESET itself is never stored.
    set wasReset [expr {$op eq "reset"}]
    if {$wasReset} {
        set op "and"
        # A chain of one step has no levels to inherit: what the parent recorded is
        # the history of steps this chain does not have, and counting steps against
        # the parent's levels would put the next replay at the wrong step.
        set inherits 0
    }
    if {$parent ne "" && [dict exists $sets $parent]} {
        set prec [dict get $sets $parent]
        if {$inherits} {
            # What the parent is showing. A view walked back shows the steps up to
            # the leaf it walks to, and the search that made this child ran against
            # exactly that - so the chain the child carries is the one its numbers
            # came from, not the steps the parent has walked past.
            if {[llength [info commands ::searchsets::Chain]]} {
                set stack [::searchsets::Chain $parent]
            } elseif {[dict exists $prec stack]} {
                set stack [dict get $prec stack]
            }
        }
        if {$inherits && [dict exists $prec levels]} {
            # The levels are the parent's filters. This set reads them to rewind
            # to them, and does not own them: an entry marked `own` here would be
            # released when this set closes, taking the filter out from under the
            # set that made it. They are recorded as `ref` - read here, owned by
            # the set named in the entry - and ::searchsets::Close copies the ones
            # whose owner goes.
            set levels [dict create]
            # Only the databases this set holds a source in: a database the parent
            # reached but this child never did has no place in its chain, and a
            # level entry for it would be released here under a slot that may by
            # then belong to another database.
            set mineBases {}
            foreach src $sources { lappend mineBases [lindex $src 0] }
            foreach {base entries} [dict get $prec levels] {
                if {[lsearch -exact $mineBases $base] < 0} { continue }
                set out {}
                foreach entry $entries {
                    if {[lindex $entry 0] eq "own"} {
                        # The number the parent read stays with the filter it
                        # names: a view showing this chain must not walk the
                        # filter again to print it.
                        set ref [list ref $parent [lindex $entry 1]]
                        if {[lindex $entry 2] ne ""} {
                            lappend ref [lindex $entry 2]
                        }
                        lappend out $ref
                    } else {
                        lappend out $entry
                    }
                }
                dict set levels $base $out
            }
        }
        # The parent's result is the level this step starts from - for a reset
        # search there is no parent in the chain, so the step starts from the
        # database's own filter.
        foreach src $sources {
            lassign $src base
            set mine [expr {[dict exists $levels $base] ? [dict get $levels $base] : [list [list db dbfilter]]}]
            if {$inherits} {
                # The parent's result is copied, not named: this set's chain is
                # its own from here, and what it rewinds to must not move when
                # the parent's chain is edited afterwards.
                set seed ""
                catch {
                    set from ""
                    foreach psrc [::searchsets::Sources $parent] {
                        if {[lindex $psrc 0] == $base} { set from [lindex $psrc 1] }
                    }
                    if {$from ne ""} {
                        # The copy is what the set records: a filter made and then
                        # left empty is not the parent's result, and recording it
                        # would make this level say the view holds nothing.
                        set made ""
                        if {![catch {
                            set made [sc_filter new $base]
                            sc_filter copy $base $made $from
                        }]} {
                            set seed $made
                        } elseif {$made ne ""} {
                            # Only the handle this turn made: an older one from the
                            # loop before is not this database's to release.
                            catch { sc_filter release $base $made }
                        }
                    }
                }
                # The parent's result belongs at the index of its last applied
                # leaf - not after its checkpoints. Appending it left the copy one
                # place too far along, so dropping the step that followed read it
                # as if it were that step's result.
                set leaf [expr {[llength [info commands ::stack::Count]] ?
                    [::stack::Count $stack] : [llength $stack]}]
                set out [lrange $mine 0 [expr {$leaf - 1}]]
                if {$seed ne ""} {
                    lappend out [list own $seed]
                } else {
                    # The copy failed: record a level that resolves to nothing
                    # rather than the parent's, which is its live result and would
                    # follow the parent's next edit. A replay from here asks for
                    # the earlier step again, which is the truth.
                    lappend out [list gone ""]
                }
                dict set levels $base $out
            } else {
                dict set levels $base $mine
            }
        }
    }
    if {$step ne ""} {
        lappend stack [list s $op $step $invert]
    }
    if {[llength [info commands ::stack::Normalize]]} {
        set stack [::stack::Normalize $stack]
    }
    foreach src $sources {
        lassign $src base
        if {![dict exists $levels $base]} {
            # Level 0 is what the first step is computed over. A view that starts
            # a chain had each database searched over the filter the reader left in
            # it, and that filter is the ground: recorded here, so a re-run of the
            # first step searches what the view was made from rather than whatever
            # the database holds by then.
            # A reset (IGNORE) search does not read the filter the database held:
            # its result is the match alone, so there is no ground to record and
            # the replay starts from the whole database.
            set ground ""
            if {!$wasReset && [dict exists $grounds $base]} {
                set ground [dict get $grounds $base]
            }
            if {$ground ne ""} {
                dict set levels $base [list [list own $ground]]
            } else {
                dict set levels $base [list [list db dbfilter]]
            }
        }
    }

    dict set sets $id [dict create sources $sources paths $paths parent $parent \
        step $step stack $stack levels $levels ids $ids \
        created [clock seconds]]
    # The number of games each source holds is read here, with the filters, so a
    # view that has just opened has its number instead of counting on first draw.
    catch { ::searchsets::Recount $id }
    ::notify::SearchSetsChanged
    return $id
}

# ::searchsets::Stack id
#   The chain the view draws: step and group nodes, oldest first.
proc ::searchsets::Stack {id} {
    variable sets
    if {![dict exists $sets $id]} { return {} }
    set rec [dict get $sets $id]
    if {[dict exists $rec stack]} { return [dict get $rec stack] }
    # A set made before the stack existed: its chain is the parents' steps.
    set out {}
    if {[dict exists $rec step] && [dict get $rec step] ne ""} {
        lappend out [list s "" [dict get $rec step] \
            [lindex [dict get $rec step] 3]]
    }
    return $out
}

# ::searchsets::Cursor id
#   How far down the chain the view is showing: the number of steps applied, or
#   "" when the whole chain is. Walking the strip sets it; it never changes the
#   chain, and an edit clears it.
proc ::searchsets::Cursor {id} {
    variable sets
    if {![dict exists $sets $id]} { return "" }
    set rec [dict get $sets $id]
    if {[dict exists $rec cursor]} { return [dict get $rec cursor] }
    return ""
}

# ::searchsets::SetCursor id n
#   Says how much of the chain the view is showing. "" is the whole chain.
proc ::searchsets::SetCursor {id n} {
    variable sets
    if {![dict exists $sets $id]} { return 0 }
    if {$n eq ""} {
        catch { dict unset sets $id cursor }
    } else {
        dict set sets $id cursor $n
    }
    return 1
}

# ::searchsets::Chain id
#   The chain as the view is showing it: the whole stack, or the part of it the
#   cursor has reached. Everything that evaluates or measures the view's result
#   reads this, so walking the strip is a change of what is applied and not a
#   change to what the chain is.
proc ::searchsets::Chain {id} {
    set stack [::searchsets::Stack $id]
    set n [::searchsets::Cursor $id]
    if {$n eq ""} { return $stack }
    return [::stack::Truncate $stack $n]
}

# ::searchsets::SetStack id stack
#   Replaces the chain. The step a set reports as its own is the chain's last
#   search: a removal is not the operation the set was made by.
proc ::searchsets::SetStack {id stack} {
    variable sets
    if {![dict exists $sets $id]} { return 0 }
    # RESET belongs to whatever is first: a chain that carries it in the middle
    # - because the step that was first has been moved down - is read with AND
    # there, and is written that way too.
    if {[llength [info commands ::stack::Normalize]]} {
        set stack [::stack::Normalize $stack]
    }
    dict set sets $id stack $stack
    set leaf [::searchsets::LastSearchLeaf $stack]
    if {$leaf ne ""} {
        dict set sets $id step [lindex $leaf 2]
    } else {
        dict unset sets $id step
    }
    ::notify::SearchSetsChanged
    return 1
}

# ::searchsets::LastSearchLeaf nodes
#   The last step of the chain that is a search, or "" when every step is a
#   removal (or there is none).
proc ::searchsets::LastSearchLeaf {nodes} {
    set last ""
    foreach node $nodes {
        if {[lindex $node 0] eq "g"} {
            set inner [::searchsets::LastSearchLeaf [lindex $node 1]]
            if {$inner ne ""} { set last $inner }
        } elseif {![llength [info commands ::stack::IsRemove]] ||
            ![::stack::IsRemove $node]} {
            set last $node
        }
    }
    return $last
}

# ::searchsets::Levels id base
#   The filter each step of the chain left in one database, oldest first. Entry
#   0 is the content the chain started from: {db dbfilter}, {own filter} or
#   {set setId}, the filter another set holds there. An entry between them may be
#   a marker that names no filter ({none}) when a reorder stored a new order
#   without replaying the steps whose intermediate result is no longer known:
#   reading such an entry answers "" (::stack::LevelFilter) and a replay runs
#   from the first step instead.
proc ::searchsets::Levels {id base} {
    variable sets
    if {![dict exists $sets $id]} { return {{db dbfilter}} }
    set rec [dict get $sets $id]
    if {[dict exists $rec levels] && [dict exists [dict get $rec levels] $base]} {
        return [dict get [dict get $rec levels] $base]
    }
    return [list [list db dbfilter]]
}

# ::searchsets::SetLevels id base levels
proc ::searchsets::SetLevels {id base levels} {
    variable sets
    if {![dict exists $sets $id]} { return 0 }
    dict set sets $id levels $base $levels
    return 1
}

# ::searchsets::SetSources id sources
#   Replaces every source filter at once, which a replay does. The filters that
#   are no longer named are given back; the ones that are stay.
proc ::searchsets::SetSources {id sources} {
    variable sets
    if {![dict exists $sets $id]} { return 0 }
    set old [dict get $sets $id sources]
    foreach src $old {
        lassign $src base filter
        set keep 0
        foreach new $sources {
            if {[lindex $new 0] == $base && [lindex $new 1] eq $filter} {
                set keep 1
                break
            }
        }
        if {!$keep} { catch { sc_filter release $base $filter } }
    }
    dict set sets $id sources $sources
    # How many games each source holds is read while the filters are fresh, and
    # kept: counting walks the filter, and both the line and the dialog want the
    # same number for every redraw of the same result.
    ::searchsets::Recount $id
    ::notify::SearchSetsChanged
    return 1
}

# ::searchsets::Recount id
#   Reads the game count of every source filter and keeps it. Called when the
#   sources change, so a count is read once per change instead of once per
#   redraw.
proc ::searchsets::Recount {id} {
    variable sets
    if {![dict exists $sets $id]} { return 0 }
    set counts [dict create]
    foreach src [::searchsets::Sources $id] {
        lassign $src base filter
        if {![catch {sc_filter count $base $filter} n]} {
            dict set counts $base $n
        }
    }
    dict set sets $id counts $counts
    return 1
}

# ::searchsets::Count id base
#   The games the set's result holds in one database: the number recorded when the
#   level was written, which is what the strip and the dialog show without walking
#   a filter on every redraw. A filter is a bitmap of game numbers, so a database
#   gaining a game does not change what a level holds. The filter is walked only
#   when no number was recorded for it. "" when the set does not hold that database,
#   and a caller that gets "" counts it itself.
proc ::searchsets::Count {id base} {
    variable sets
    if {![dict exists $sets $id]} { return "" }
    set rec [dict get $sets $id]
    # The count is read when the replay writes the level - a filter is a bitmap of
    # game numbers, so a database gaining a game does not change what a level holds
    # - and the filter is walked only when no count was recorded for it.
    set stored ""
    if {[dict exists $rec counts] && [dict exists [dict get $rec counts] $base]} {
        set stored [dict get [dict get $rec counts] $base]
    }
    if {$stored ne ""} { return $stored }
    set filter ""
    foreach src [::searchsets::Sources $id] {
        if {[lindex $src 0] == $base} { set filter [lindex $src 1] }
    }
    if {$filter ne ""} {
        if {![catch { sc_filter count $base $filter } n]} { return $n }
    }
    return $stored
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
    set rec [dict get $sets $id]
    set sources [dict get $rec sources]
    set levels [expr {[dict exists $rec levels] ? [dict get $rec levels] : {}}]
    # Another set may hold a level that names one of these filters: copy it
    # before the filter goes.
    ::searchsets::DetachRefs $id $skipBases
    dict unset sets $id
    foreach src $sources {
        lassign $src base filter
        if {[lsearch -exact $skipBases $base] >= 0} { continue }
        catch { sc_filter release $base $filter }
    }
    foreach {base entries} $levels {
        if {[lsearch -exact $skipBases $base] >= 0} { continue }
        foreach entry $entries {
            if {[lindex $entry 0] eq "own"} {
                catch { sc_filter release $base [lindex $entry 1] }
            }
        }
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

# ::searchsets::ReleaseLevel owner base filter
#   Gives a level filter back, after copying it for every set that reads it as
#   a ref: a set refined from this one rewinds to the level this filter holds,
#   and the pool hands the name to the next filter that asks for it.
proc ::searchsets::ReleaseLevel {owner base filter} {
    variable sets
    if {$filter eq ""} { return }
    foreach other [dict keys $sets] {
        if {$other eq $owner} { continue }
        set rec [dict get $sets $other]
        if {![dict exists $rec levels] ||
            ![dict exists [dict get $rec levels] $base]} { continue }
        set out {}
        set changed 0
        foreach entry [dict get [dict get $rec levels] $base] {
            if {[lindex $entry 0] eq "ref" && [lindex $entry 1] eq $owner &&
                [lindex $entry 2] eq $filter} {
                set copy ""
                if {![catch {
                    set copy [sc_filter new $base]
                    sc_filter copy $base $copy $filter
                }]} {
                    # The number travels with the filter it was read from.
                    set own [list own $copy]
                    if {[llength $entry] > 3} { lappend own [lindex $entry 3] }
                    lappend out $own
                    set changed 1
                    continue
                }
                catch { sc_filter release $base $copy }
                # The copy failed and the filter is being released: the entry
                # stays where it is, reading as nothing, and the set is rewritten
                # so no ref names a filter that no longer exists.
                lappend out [list gone]
                set changed 1
                continue
            }
            lappend out $entry
        }
        if {$changed} { dict set sets $other levels $base $out }
    }
    catch { sc_filter release $base $filter }
    return
}

# ::searchsets::DetachRefs id skipBases
#   A set that closes takes its filters with it. A level entry that names one of
#   them - {set id} - is replaced by a copy, so a set that refines this one can
#   still rewind to the level.
proc ::searchsets::DetachRefs {id skipBases} {
    variable sets
    foreach other [dict keys $sets] {
        if {$other eq $id} { continue }
        set rec [dict get $sets $other]
        if {![dict exists $rec levels]} { continue }
        set levels [dict get $rec levels]
        foreach {base entries} $levels {
            if {[lsearch -exact $skipBases $base] >= 0} { continue }
            set out {}
            set changed 0
            foreach entry $entries {
                if {[lindex $entry 0] eq "ref" && [lindex $entry 1] eq $id} {
                    # A level this set inherited from the set that is closing: it
                    # is the closing set's filter, so it is copied before it goes.
                    set from [lindex $entry 2]
                    set copy ""
                    if {![catch {
                        set copy [sc_filter new $base]
                        sc_filter copy $base $copy $from
                    }]} {
                        lappend out [list own $copy [lindex $entry 3]]
                        set changed 1
                        continue
                    }
                    catch { sc_filter release $base $copy }
                    # The copy could not be made: the slot stays and reads as
                    # nothing, so every level after it keeps its place and a
                    # caller that needs it replays from the content.
                    set changed 1
                    lappend out [list gone]
                    continue
                }
                if {[lindex $entry 0] eq "set" && [lindex $entry 1] eq $id} {
                    # The filter to copy is the one this set holds there, read
                    # before anything is released.
                    set from ""
                    foreach src [dict get $sets $id sources] {
                        if {[lindex $src 0] == $base} { set from [lindex $src 1] }
                    }
                    set copy ""
                    if {$from ne ""} {
                        if {![catch {
                            set copy [sc_filter new $base]
                            sc_filter copy $base $copy $from
                        }]} {
                            lappend out [list own $copy]
                            set changed 1
                            continue
                        }
                        catch { sc_filter release $base $copy }
                    }
                    # No copy could be made. The entry keeps its place and reads
                    # as nothing, so a caller that needs it replays from the
                    # content: dropping it would shift every level after it.
                    set changed 1
                    lappend out [list gone]
                    continue
                }
                lappend out $entry
            }
            if {$changed} { dict set levels $base $out }
        }
        dict set sets $other levels $levels
    }
    return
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
    # The number of games this database holds is read here, with the filter,
    # rather than remembered from whatever used the slot before.
    if {![catch {sc_filter count $base $filter} n]} {
        if {![dict exists $sets $id counts]} { dict set sets $id counts [dict create] }
        dict set sets $id counts $base $n
    }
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
    # The levels the chain left in that database are the set's too.
    if {[dict exists $sets $id levels] && [dict exists [dict get $sets $id levels] $base]} {
        foreach entry [dict get [dict get $sets $id levels] $base] {
            if {[lindex $entry 0] eq "own" && $release} {
                ::searchsets::ReleaseLevel $id $base [lindex $entry 1]
            }
        }
        dict unset sets $id levels $base
    }
    # The count read for this database means nothing once the slot it was read in
    # is handed to another database - and a database that joined with no levels
    # recorded (an empty chain) has a count too.
    catch { dict unset sets $id counts $base }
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
