# Run with ./scidCommunity tests/tcl/dbselect_set_target.tcl
#
# The picker's Sets tab has to reach the search window it was opened from: after
# "Use" the window's target is the set (so its label names the set, and the next
# search refines it) rather than the databases the set was searched over. That
# path has no other harness: merged_window covers what a view shows, searchsets
# covers the registry, and this covers the hand-off between them.
#
# The databases are real and so is the picker; only the message box is stubbed.
set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl start.tcl]
set ::autoLoadBases {}
# A search window closes itself once it has presented a result, which is pinned
# in search_sets_app and in search_stack_clicks. This harness drives one search
# after another through the same window, so its windows stay open.
proc ::search::closeWhenDone_ {w} { return }


set ::checks 0
proc check {label cond {detail ""}} {
    incr ::checks
    if {!$cond} { error "$label ${detail}" }
    puts "  ok   $label"
}
proc checkEq {label got want} {
    incr ::checks
    if {$got ne $want} { error "$label: expected '$want', got '$got'" }
    puts "  ok   $label"
}
proc tk_messageBox {args} { return ok }

# A directory only this run can own.
set ::dir [file normalize [file join [pwd] "dbselect-set-[pid]"]]
file mkdir $::dir
rename exit _exit_
proc exit {{code 0}} {
    catch { file delete -force $::dir }
    _exit_ $code
}

set a [sc_base create SCID4 [file join $::dir a.si4]]
set b [sc_base create SCID4 [file join $::dir b.si4]]
set fa [sc_filter new $a]
sc_filter search $a $fa moves {e4} wb 0 -filter reset
set fb [sc_filter new $b]
sc_filter search $b $fb moves {d4} wb 0 -filter reset
set paths [list [file join $::dir a.si4] [file join $::dir b.si4]]
set setId [::searchsets::Create [list [list $a $fa] [list $b $fb]] $paths]
puts "set $setId = [::searchsets::Name $setId]"

::search::moves
update
set w ""
foreach n [array names ::search::target_] {
    if {[string match *.searchMovesWin $n] || [string match .wnd_SearchMoves $n]} { set w $n }
}
if {$w eq ""} { set w [lindex [array names ::search::target_] 0] }
check "the Moves search window is open" [expr {$w ne ""}]

# The window starts on the databases, as it does when it is opened over a pick.
set ::search::target_($w) [dict create kind databases paths $paths]
::search::targetChanged_ $w

# What "Select databases…" does.
::dbselect::Open ::search::target_($w) -parent $w \
    -command [list ::search::targetChanged_ $w]
update
set dw $::dbselect::win
check "the picker is open" [winfo exists $dw]
check "it has a Sets tab" [expr {[lsearch -exact [$dw.nb tabs] $dw.nb.sets] >= 0}]

set st $dw.nb.sets.tree
$st selection set $setId
checkEq "the set is the picker's selection" [$st selection] $setId

::dbselect::UseSet
update
checkEq "the window targets the set" [::search::targetSet_ $w] $setId
check "the label names the set" \
    [string match "[::searchsets::Name $setId]*" [$w.refdb.summary cget -text]]
checkEq "the sticky remembers the set" [dict get [::dbselect::LastOrDefault] id] $setId

# Re-opened on the set and closed with the databases tab's OK (Accept, Return from
# that tab): the tab on screen decides, so the set is not demoted to its members.
::dbselect::Open ::search::target_($w) -parent $w \
    -command [list ::search::targetChanged_ $w]
update
checkEq "re-opened on the set, the Sets tab is active" [$dw.nb select] $dw.nb.sets
$dw.nb select $dw.nb.databases
::dbselect::Accept
update
checkEq "OK from the databases tab keeps the set" [::search::targetSet_ $w] $setId

# The consequence: an AND search here adds a step to the set's chain.
set before [::searchsets::List]
set ::search::filterOp_($w) and
set ::search::movesOptText_ {e4}
set ::search::movesOptSide_ wb
catch { ::search::runAll_ $w ::search::movesOptions }
update
set child ""
foreach id [::searchsets::List] { if {[lsearch -exact $before $id] < 0} { set child $id } }
check "the AND search made a child set" [expr {$child ne ""}]
if {$child ne ""} {
    checkEq "its parent is the picked set" \
        [dict get [::searchsets::Get $child] parent] $setId
    # The refinement adds its step to the chain the picked set already had. The
    # picked set here carries no step of its own - its databases hold different
    # searches, so no one operation describes it - and a chain counts steps, not
    # the sets behind them: the child's chain is the parent's plus this step.
    checkEq "its chain is the picked set's chain plus the refinement" \
        [llength [::search::chainOf_ $child]] \
        [expr {[llength [::search::chainOf_ $setId]] + 1}]
    # One view, showing the new result: a refinement must not open a second
    # window beside the one the reader is looking at.
    set viewW [::merged::WinFor $child]
    check "the view shows the refined result" [expr {$viewW ne ""}]
    # The window keeps its name: a refine moves the view on to the new result,
    # it does not make a second view that would answer to the next number.
    checkEq "the refined result answers with the view's number" \
        [::searchsets::Number $child] [string range $setId 3 end]
    checkEq "and the window is still that view" \
        [::merged::NoOf $child] [string range $setId 3 end]
    # The Views tab lists views, not searches: the set this refine replaced and
    # the one it produced are the same view, and the row stands for what the
    # view is showing now.
    ::dbselect::Open ::search::target_($w) -parent $w \
        -command [list ::search::targetChanged_ $w]
    update
    set rows [$dw.nb.sets.tree children {}]
    checkEq "the views tab lists the view once" [llength $rows] 1
    checkEq "and its row is the result the view is showing" \
        [lindex $rows 0] $child
    destroy $dw
    set wins 0
    foreach path [winfo children .] {
        if {[string match ".mergedWin*" $path]} { incr wins }
    }
    checkEq "no second merged window was opened" $wins 1
}

# And the exception: asking for a new filter asks for the new result beside the
# old one, so the view that showed the parent stays on the parent.
if {$child ne ""} {
    set firstView [::merged::WinFor $child]
    set ::search::filterOp_($w) and
    set ::search::movesOptText_ {d4}
    catch { ::search::runAll_ $w ::search::movesOptions -newFilter 1 }
    update
    set fork ""
    foreach id [::searchsets::List] {
        if {[lsearch -exact [list $setId $child] $id] < 0} { set fork $id }
    }
    check "Search (new filter) made a set of its own" [expr {$fork ne ""}]
    if {$fork ne ""} {
        set forkView [::merged::WinFor $fork]
        check "and a view of its own" \
            [expr {$forkView ne "" && $forkView ne $firstView}]
        checkEq "the view of the parent still shows the parent" \
            [::merged::SetOf $firstView] $child
        set wins 0
        foreach path [winfo children .] {
            if {[string match ".mergedWin*" $path]} { incr wins }
        }
        checkEq "so two views are open now" $wins 2
    }
}

puts "\n== a search window opened again still searches inside the view =="
# A search window closes itself once it has presented its result, so the next
# search is made in a window opened fresh. Opened over one of the view's own
# databases, it must still search inside the view: otherwise every search after
# the first would make a view of its own beside the one on screen.
set viewSet [lindex [::searchsets::List] 0]
foreach s [::searchsets::List] {
    if {[::merged::WinFor $s] ne ""} { set viewSet $s }
}
set before [llength [::searchsets::List]]
set wins 0
foreach path [winfo children .] {
    if {[string match ".mergedWin*" $path]} { incr wins }
}
# The database the new window is opened over is one the view holds.
set memberBase [lindex [::searchsets::Bases $viewSet] 0]
set w2 .wnd_SearchMoves
::search::moves $memberBase
update
checkEq "the window opened over one of the view's databases" \
    [::search::targetSet_ $w2] $viewSet
set ::search::filterOp_($w2) and
set ::search::movesOptText_ e4
set ::search::movesOptSide_ wb
catch { ::search::runAll_ $w2 ::search::movesOptions }
update
set children 0
foreach s [::searchsets::List] {
    set rec [::searchsets::Get $s]
    if {$rec eq "" || ![dict exists $rec parent]} { continue }
    if {[dict get $rec parent] eq $viewSet} { incr children }
}
check "the search made a refinement of that view" [expr {$children >= 1}] 1
check "and no view was added beside it" \
    [expr {[llength [::searchsets::List]] == $before + 1}] 1
set wins2 0
foreach path [winfo children .] {
    if {[string match ".mergedWin*" $path]} { incr wins2 }
}
checkEq "the view it was made in is the one on screen" $wins2 $wins

puts "\n$::checks checks, 0 failures"
exit 0
