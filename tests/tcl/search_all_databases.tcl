# Run with ./scidCommunity tests/tcl/search_all_databases.tcl
# Exercise the dialogs and their real filters, including the Clipbase.
set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl start.tcl]
# Startup opens these on the first event loop iteration. Use only the test bases.
set ::autoLoadBases {}


set ::checks 0
proc check {label got expected} {
    incr ::checks
    if {$got ne $expected} { error "$label: expected '$expected', got '$got'" }
    puts "  ok   $label"
}

# The selector's "All open", applied without opening the dialog: the window's
# target is the list of files every open database was opened from.
proc selectAll {w} {
    set paths {}
    foreach base [sc_base list] { lappend paths [::dbselect::PathOf $base] }
    set ::search::target_($w) [dict create kind databases paths $paths]
    ::search::targetChanged_ $w
    check "every open database selected in $w" \
        [llength $::search::dbase_($w)] [llength [sc_base list]]
}

proc selectOne {w base} {
    set ::search::target_($w) [dict create kind databases \
        paths [list [::dbselect::PathOf $base]]]
    ::search::targetChanged_ $w
}

proc counts {} {
    return [lmap db $::databases {sc_filter count $db dbfilter}]
}

# Catch a modal error dialog without blocking the test.
proc tk_messageBox {args} { lappend ::dialogs $args; return ok }
set dialogs {}

sc_base create MEMORY search_all_first
sc_base create MEMORY search_all_second
set databases [sc_base list]
check "two databases and the Clipbase" [llength $databases] 3
check "Clipbase is among the targets" [expr {[sc_info clipbase] in $databases}] 1
foreach db $databases {
    sc_base import $db [file join $root tests tcl search_moves.pgn]
}
lassign $databases first second third
sc_base switch $third

::search::moves
set w .wnd_SearchMoves
selectAll $w
set ::search::movesOptText_ e4
$w.buttons.search invoke
check "Moves finds both e4 games in each database" [counts] {2 2 2}

# Each database starts AND and OR with its own previous results. Picking the
# databases again is how a reader starts a set over: the search the section above
# made is a set now, and every window that targets it searches inside it.
sc_filter reset $first dbfilter empty
sc_filter reset $third dbfilter full
set ::search::filterOp_($w) and
selectAll $w
set ::search::movesOptText_ Nf3
$w.buttons.search invoke
check "AND uses each database's filter" [counts] {0 2 3}
set ::search::filterOp_($w) or
selectAll $w
set ::search::movesOptText_ d4
$w.buttons.search invoke
check "OR uses each database's filter" [counts] {1 3 4}

proc recordSearched {command op} {
    if {[lindex $command 1] eq "search"} { lappend ::searched [lindex $command 2] }
}

# Deliver Stop through the Tk event loop during database two's backend call.
proc stopOnSecond {command op} {
    if {[lindex $command 1] ne "search"} { return }
    set db [lindex $command 2]
    lappend ::searched $db
    if {$db eq $::second} {
        set ::interruptedFilter [lindex $command 3]
        set ::progressText [$::w.filterOp cget -text]
        after 0 [list $::w.buttons.stop invoke]
    }
}
set searched {}
set beforeStop [counts]
set ::search::filterOp_($w) reset
set ::search::movesOptText_ e4
trace add execution sc_filter enter stopOnSecond
try {
    $w.buttons.search invoke
} finally {
    trace remove execution sc_filter enter stopOnSecond
}
check "Stop ends the loop in the second database" $searched [list $first $second]
# A stopped run changes nothing: the database it had already finished is put back
# to what it held, the same rule a stopped view edit follows.
check "a stopped run leaves every database as it was" [counts] $beforeStop
check "the interrupted temporary filter was released" \
    [catch {sc_filter sizes $second $interruptedFilter}] 1
check "progress identifies the interrupted database" $progressText "2/3 — [::file::BaseName $second]"

# Stop should return the dialog to its search controls.
update idletasks
check "Search is visible after Stop" [winfo ismapped $w.buttons.search] 1
check "Search is enabled after Stop" [$w.buttons.search instate !disabled] 1
check "Stop is hidden after cancellation" [winfo ismapped $w.buttons.stop] 0

# Retry the same e4 query in this dialog and compare with the uninterrupted run.
# The stopped run made no set and left every database as it was, so the retry
# starts from the same databases a fresh search would - the same choice the picker
# offers - and must find the same games.
selectAll $w
$w.buttons.search invoke
check "retry after Stop finds both e4 games in every database" [counts] {2 2 2}
destroy $w

# Start Board Search with full filters so it must find the two matches itself.
.menu.search invoke [tr SearchResetAll]
::search::board
set w .wnd_BoardSearch
selectAll $w
check "Board's operator frame offers the invert toggle" \
    [expr {[winfo manager $w.filterOp.invert] ne ""}] 1
# The toggle modifies the operation the radios choose, so it sits on that row
# and not on a line of its own: a second line was what pushed the window's
# contents past the size it opens at.
set invCell [grid info $w.filterOp.invert]
check "the invert toggle shares the operator row" [dict get $invCell -row] 0
check "and stands after the three operations" \
    [expr {[dict get $invCell -column] > \
        [dict get [grid info $w.filterOp.reset] -column] \
        && [dict get $invCell -row] == [dict get [grid info $w.filterOp.reset] -row]}] 1
check "on the same row as the radios" \
    [expr {[dict get [grid info $w.filterOp.and] -row] == 0}] 1
sc_game load 1
sc_move start
sc_move forward 1
set position [sc_pos fen]
$w.buttons.search invoke
check "all targets use the active e4 position" [counts] {2 2 2}
# The same search, complemented: the games the position is not reached in.
set ::search::invert_($w) 1
selectAll $w
$w.buttons.search invoke
check "an inverted board search is the complement" [counts] {3 3 3}
check "the board search cleared the toggle" $::search::invert_($w) 0
check "the same database remains active" [sc_base current] $third
check "the active board is preserved" [sc_pos fen] $position
destroy $w

::search::header
set w .wnd_HeaderSearch
selectAll $w
check "the operator frame offers an invert toggle" \
    [expr {[winfo manager $w.filterOp.invert] ne ""}] 1
check "and the new-view button names a view" \
    [$w.buttons.search_new cget -text] "Search (New View)"
# Defaults is the window's own reset: the toggle goes back to off with it, along
# with the fields the window searches on.
set ::search::invert_($w) 1
$w.buttons.reset_values invoke
check "Defaults turns the invert toggle off" $::search::invert_($w) 0
set ::sWhite Beta
set ::sIgnoreCol Yes
$w.buttons.search invoke
check "Header includes the swapped-color match" [counts] {1 1 1}
set ::search::invert_($w) 1
$w.buttons.search invoke
check "Invert excludes the match in either color" [counts] {4 4 4}
# The toggle belongs to the search that ran. Left on, it would silently invert
# the next refinement of the same window.
check "the invert toggle cleared itself" $::search::invert_($w) 0
selectAll $w
$w.buttons.search invoke
check "the next search is upright again" [counts] {1 1 1}
destroy $w

.menu.search invoke [tr SearchResetAll]
check "the Search menu resets all filters" [counts] {5 5 5}

# Single-database Search (New Filter) opens a separate Game List.
foreach db $databases {
    ::windows::gamelist::Open $db dbfilter
    set originalList($db) [lindex $::windows::gamelist::wins end]
}
::search::moves $first
set w .wnd_SearchMoves
set ::search::filterOp_($w) reset
set ::search::movesOptText_ e4
$w.buttons.search invoke
update
set firstTree $originalList($first).games.glist
check "ordinary search shows two games in A's original list" [llength [$firstTree children {}]] 2

set listsBefore $::windows::gamelist::wins
set ::search::filterOp_($w) and
set ::search::movesOptText_ {e4 e5}
$w.buttons.search_new invoke
update
set newLists {}
foreach listWin $::windows::gamelist::wins {
    if {$listWin ni $listsBefore} { lappend newLists $listWin }
}
check "New Filter opens exactly one Game List" [llength $newLists] 1
set newList [lindex $newLists 0]
check "the new list belongs to A" [::windows::gamelist::GetBase $newList] $first
set resultTree $newList.games.glist
check "the new list shows only Ruy Lopez" \
    [lmap row [$resultTree children {}] { $resultTree set $row GlistEvent }] {{Ruy Lopez}}
check "the original lists still show 2, 5, and 5 games" [lmap db $databases {
    llength [$originalList($db).games.glist children {}]
}] {2 5 5}

# The toggle applies to whichever button runs, so a list of its own can be made
# inverted in one pass - no search first and a negate after it.
set ::search::filterOp_($w) reset
set ::search::movesOptText_ e4
set ::search::invert_($w) 1
set listsBefore $::windows::gamelist::wins
$w.buttons.search_new invoke
update
set invertedLists {}
foreach listWin $::windows::gamelist::wins {
    if {$listWin ni $listsBefore} { lappend invertedLists $listWin }
}
check "an inverted new search opens one Game List" [llength $invertedLists] 1
set invertedTree "[lindex $invertedLists 0].games.glist"
check "the inverted list is the complement of e4: three of five games" \
    [llength [$invertedTree children {}]] 3
check "the toggle cleared itself after the new-view search" \
    $::search::invert_($w) 0
destroy $w

# A failure in one database ends the run and reports how many were not searched.
::search::moves
set w .wnd_SearchMoves
selectAll $w
set ::search::filterOp_($w) reset
set ::search::movesOptText_ e4
proc failOnSecond {command op} {
    if {[lindex $command 1] eq "search" && [lindex $command 2] eq $::second} {
        error "simulated backend failure"
    }
}
set dialogs {}
set searched {}
trace add execution sc_filter enter failOnSecond
trace add execution sc_filter enter recordSearched
try {
    $w.buttons.search invoke
} finally {
    trace remove execution sc_filter enter failOnSecond
    trace remove execution sc_filter enter recordSearched
}
check "a failure skips the databases after it" $searched [list $first $second]
check "the failure is shown once" [llength $dialogs] 2
check "the skipped count is reported" [lindex $dialogs end end] \
    [format [::tr SearchAllSkipped] 2]
set dialogs {}
destroy $w

# ---------------------------------------------------------------------------
# Every search offers all open databases. CQL, material and comment searches
# take their database and filter from sc_filter search, so the shared run
# applies them exactly as it applies the others.
# ---------------------------------------------------------------------------
puts "\n== a failed invert search is reported ==\n"
# Invert searches into a filter of its own and can fail before there is one:
# the failure still has to reach the user.
::search::header
set w .wnd_HeaderSearch
selectOne $w $first
set ::search::filterOp_($w) reset
set ::sWhite Beta
set ::sIgnoreCol Yes
set dialogs {}
proc failEverySearch {command op} {
    if {[lindex $command 1] eq "search"} { error "simulated backend failure" }
}
trace add execution sc_filter enter failEverySearch
set ::search::invert_($w) 1
try {
    $w.buttons.search invoke
} finally {
    trace remove execution sc_filter enter failEverySearch
}
check "the failed invert search is reported" [llength $dialogs] 1
check "and the toggle cleared itself even though the search failed" \
    $::search::invert_($w) 0
set dialogs {}
destroy $w

puts "\n== CQL searches every open database ==\n"
::search::cql
set w .wnd_SearchCQL
selectAll $w
set ::search::filterOp_($w) reset
$w.options.query.text delete 1.0 end
$w.options.query.text insert 1.0 "cql(:gamenumber 1 2) K"
$w.buttons.search invoke
check "CQL finds the two games in every database" [counts] {2 2 2}
check "a CQL window removes the invert toggle (a query negates itself)" \
    [expr {[winfo manager $w.filterOp.invert] eq ""}] 1
check "CQL leaves the current database alone" [sc_base current] $third
check "the status line reports one line per database" \
    [llength [split [$w.options.query.status cget -text] "\n"]] 3

# The operation applies to each database's own filter, as it does for moves.
set ::search::filterOp_($w) and
$w.options.query.text delete 1.0 end
$w.options.query.text insert 1.0 "cql(:gamenumber 1 1) K"
$w.buttons.search invoke
check "CQL AND uses each database's filter" [counts] {1 1 1}
set ::search::filterOp_($w) or
$w.options.query.text delete 1.0 end
$w.options.query.text insert 1.0 "cql(:gamenumber 4 4) K"
$w.buttons.search invoke
check "CQL OR adds to each database's filter" [counts] {2 2 2}

# A run that fails part way still reports the databases that finished. It starts
# over from the databases: the window searches inside the set the last run made,
# and this checks what three databases do.
selectAll $w
set ::searchCalls 0
set dialogs {}
proc failSecondSearch {command op} {
    if {[lindex $command 1] eq "search"} {
        incr ::searchCalls
        if {$::searchCalls == 2} { error "simulated backend failure" }
    }
}
set ::search::filterOp_($w) reset
$w.options.query.text delete 1.0 end
$w.options.query.text insert 1.0 "cql(:gamenumber 1 2) K"
trace add execution sc_filter enter failSecondSearch
try {
    $w.buttons.search invoke
} finally {
    trace remove execution sc_filter enter failSecondSearch
}
set statusText [$w.options.query.status cget -text]
check "the finished database is reported" \
    [expr {[string first [::search::databaseName_ $first] $statusText] >= 0}] 1
check "and the failure is named with it" \
    [expr {[string first "simulated backend failure" $statusText] >= 0}] 1

# A query the engine rejects leaves every database's filter alone.
selectAll $w
set ::search::filterOp_($w) reset
set dialogs {}
$w.options.query.text delete 1.0 end
$w.options.query.text insert 1.0 "cql(no paren"
$w.buttons.search invoke
check "a rejected query changes no filter" [counts] {2 2 2}
check "it is reported, and the skipped databases counted" [llength $dialogs] 2
# The query failed on the first database, so none of the three was searched.
set skippedMessage [format [::tr SearchAllSkipped] 3]
check "one dialog says how many databases were not searched" \
    [expr {[lsearch -glob $dialogs *$skippedMessage*] >= 0}] 1
set dialogs {}
destroy $w

puts "\n== Material searches every open database ==\n"
.menu.search invoke [tr SearchResetAll]
::search::material
set w .sm
check "Material stays above the main window by default" [wm transient $w] "."
selectAll $w
foreach piece {wq bq wr br wb bb wn bn wm bm wp bp} {
    set pMin($piece) 0
    set pMax($piece) 9
}
set ignoreColors 0
set minMoveNum 0
set maxMoveNum 999
set minHalfMoves 1
set sameBishops 0
set oppBishops 0
set minMatDiff -40
set maxMatDiff 40
for {set i 1} {$i <= 10} {incr i} { set pattBool($i) 0 }
$w.b3.search invoke
check "Material matches every game in every database" [counts] {5 5 5}
check "Material's operator frame offers the invert toggle" \
    [expr {[winfo manager $w.filterOp.invert] ne ""}] 1
set ::search::invert_($w) 1
selectAll $w
$w.b3.search invoke
check "Material inverts to the games it does not match" [counts] {0 0 0}
check "Material's invert toggle cleared itself" $::search::invert_($w) 0
check "Material leaves the current database alone" [sc_base current] $third
destroy $w

puts "\n== an OR search does not pre-mark the games it has not examined ==\n"
# An OR search used to be staged as a negated AND over the complement, so every
# unexamined game was marked as included before the scan began: a Stop in the
# middle left the whole database looking like a match. The material backend
# applies OR itself, so nothing is staged and a Stop keeps only what it saw.
.menu.search invoke [tr SearchResetAll]
sc_filter reset $first dbfilter empty
::search::material
set w .sm
selectOne $w $first
set ::search::filterOp_($w) or
foreach p {wq bq wr br wb bb wn bn wm bm wp bp} {
    set pMin($p) 0
    set pMax($p) 9
}
set ignoreColors 0
set minMoveNum 0
set maxMoveNum 999
set minHalfMoves 1
set sameBishops 0
set oppBishops 0
set minMatDiff -40
set maxMatDiff 40
for {set i 1} {$i <= 10} {incr i} { set pattBool($i) 0 }
# What the filter holds at the moment the backend is called.
set ::duringSearch ""
proc snapshotFilter {command op} {
    if {[lindex $command 1] eq "search"} {
        set ::duringSearch [sc_filter count $::first dbfilter]
    }
}
trace add execution sc_filter enter snapshotFilter
try {
    $w.b3.search invoke
} finally {
    trace remove execution sc_filter enter snapshotFilter
}
check "the filter was not pre-marked before the scan" $::duringSearch 0
check "the completed OR still finds every game" \
    [sc_filter count $first dbfilter] [sc_base numGames $first]
destroy $w

puts "\n== Comments searches every open database ==\n"
# The fixture games carry no comments, so give every database one commented
# game: the search has to find the same comment once in each of them.
set cpg [file join [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) : "/tmp"}] \
             "search_all_comments[pid].pgn"]
set fh [open $cpg w]
puts $fh "\[Event \"Comment fixture\"\]\n\[White \"Ann\"\]\n\[Black \"Bob\"\]\n\[Result \"1-0\"\]\n\n1. e4 {the Sicilian is not played here} e5 2. Nf3 1-0"
close $fh
foreach db [lrange $databases 0 1] { sc_base import $db $cpg }
file delete $cpg

::search::comments::Open
set w .searchCommentsWin
selectAll $w
# A comment search reads a filter and writes none, so it has no operator frame
# and nothing to invert.
check "Comments has no operator frame" [winfo exists $w.filterOp] 0
check "and no invert state" [info exists ::search::invert_($w)] 0
$w.top.text insert 0 "Sicilian"
$w.top.search invoke
set tv $w.results.tv
check "one hit in each database that has the comment" \
    [llength [$tv children {}]] 2
check "the hits name their database" \
    [lsort -unique [lmap row [$tv children {}] { $tv set $row database }]] \
    [lsort [lrange $databases 0 1]]
check "the status line counts each database" \
    [expr {[string first [::search::databaseName_ $first] \
        [$w.status cget -text]] >= 0}] 1
# The third database was searched and held no match: saying nothing about it
# would leave the user unable to tell it was looked at.
check "a searched database with no match is still counted" \
    [expr {[string first [::search::databaseName_ [lindex $databases 2]] \
        [$w.status cget -text]] >= 0}] 1

# A stopped search keeps the rows that are there instead of replacing them with
# the databases that happened to finish.
set rowsBefore [llength [$tv children {}]]
rename ::progressCallBack ::saved_progress_
proc ::progressCallBack {args} {
    if {[lindex $args 0] eq "init"} { return 1 }
    return -code break
}
$w.top.search invoke
rename ::progressCallBack {}
rename ::saved_progress_ ::progressCallBack
check "a stopped comment search keeps its previous rows" \
    [llength [$tv children {}]] $rowsBefore

# Every file in the selection failed to open: the run searched nothing, so the
# rows it had must stay - an empty hit list is not "0 matching comments".
rename tk_messageBox ::saved_tkmb
proc tk_messageBox {args} { return ok }
set ::search::target_($w) [dict create kind databases \
    paths [list [file join $::scidBasesDir "not-here.si5"]]]
::search::targetChanged_ $w
$w.top.search invoke
rename tk_messageBox {}
rename ::saved_tkmb ::tk_messageBox
check "a run that opened nothing keeps the previous rows" \
    [llength [$tv children {}]] $rowsBefore
selectAll $w
::search::targetChanged_ $w

# A hit belongs to its own database: jumping to one loads it there.
sc_base switch $third
set target ""
foreach row [$tv children {}] {
    if {[$tv set $row database] ne $third} { set target $row; break }
}
$tv selection set $target
$tv focus $target
::search::comments::Jump
check "Jump switches to the hit's database" \
    [sc_base current] [$tv set $target database]
check "and loads the game it names" [sc_game number] [$tv set $target game]

# The window registered a selector, a label and a describer: all of them go
# with the window, or the next database change refreshes a window that is gone.
# The search above selected every database; name a single one, because that is
# the entry a database change looks for.
selectOne $w $first
destroy $w
check "the closed window left nothing registered" \
    [info exists ::search::dbase_($w)] 0
check "a database change after closing it is harmless" \
    [catch {::notify::DatabaseModified $first} msg] 0

puts "\n== a stale hit is refused, not jumped into another game ==\n"
# The clipbase can be emptied and refilled, so a hit's game number can point at
# a different game by the time the row is clicked. The jump says so instead of
# loading that game and applying the hit's move offset to it.
set cpg2 [file join [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) : "/tmp"}] \
              "search_all_stale[pid].pgn"]
set fh [open $cpg2 w]
puts $fh "\[Event \"Stale fixture\"\]\n\[White \"Ann\"\]\n\[Black \"Bob\"\]\n\[Result \"1-0\"\]\n\n1. e4 {the Sicilian is not played here} e5 2. Nf3 1-0"
close $fh
sc_clipbase clear
sc_base import $third $cpg2
file delete $cpg2

::search::comments::Open
set w .searchCommentsWin
selectAll $w
$w.top.text insert 0 "Sicilian"
$w.top.search invoke
set tv $w.results.tv
set staleRow ""
foreach row [$tv children {}] {
    if {[$tv set $row database] eq $third} { set staleRow $row; break }
}
check "the clipbase holds a hit" [expr {$staleRow ne ""}] 1

# Slot 1 now holds another game: same count, different players.
sc_clipbase clear
sc_base import $third [file join $root tests tcl search_moves.pgn]
set dialogs {}
$tv selection set $staleRow
$tv focus $staleRow
::search::comments::Jump
check "the jump reports one message" [llength $dialogs] 1
check "and says the game it came from is gone" \
    [expr {[string first [tr SearchResultGone] [lindex $dialogs 0]] >= 0}] 1
# The hit's offset belongs to the game that is gone: it must not be applied to
# whatever took its place.
check "the hit's move is not played into the new game" \
    [expr {[string first "(Start of game)" [sc_game info currentMove]] >= 0}] 1
set dialogs {}
destroy $w

::search::material
set w .sm
selectOne $w $first
destroy $w
set ::dbselect::lastSelection [dict create kind databases \
    paths [list [::dbselect::PathOf $first]]]
::search::material
set w .sm
check "a new window starts from the remembered selection" \
    $::search::dbase_($w) $first
destroy $w

puts "\n== a multi-database search closes its window only when asked =="
# With the close preference on, a search over several databases closes its
# window like a one-database search does; a failed run keeps its window.
::search::moves
set w .wnd_SearchMoves
selectAll $w
set ::search::filterOp_($w) reset
set ::search::movesOptText_ e4
set ::search::closeAfterSearch 1
$w.buttons.search invoke
update
check "a successful multi-database search closes its window when asked" \
    [winfo exists $w] 0
::search::moves
set w .wnd_SearchMoves
selectAll $w
set ::search::filterOp_($w) reset
set ::search::movesOptText_ e4
set dialogs {}
set searched {}
trace add execution sc_filter enter failOnSecond
try {
    $w.buttons.search invoke
} finally {
    trace remove execution sc_filter enter failOnSecond
}
update
check "a failed multi-database search keeps its window" [winfo exists $w] 1
set dialogs {}
destroy $w
set ::search::closeAfterSearch 0
set ::search::keepAbove 0
::search::material
set w .sm
check "with keep-above off Material is a normal peer window" \
    [wm transient $w] ""
destroy $w
set ::search::keepAbove 1

puts "\n== a window never comes back too small for what it holds =="
# A window that grew a control must not come back at the size it was last left
# at, with the new control off the edge: a restored size is a floor to grow from
# and never a ceiling. A window of its own, so the answer does not depend on how
# the harness docks.
toplevel .geomprobe
set w .geomprobe
frame $w.c -width 420 -height 260
pack $w.c
update
set reqw [winfo reqwidth $w]
set reqh [winfo reqheight $w]
check "the window asks for room for its controls" \
    [expr {$reqw >= 420 && $reqh >= 260}] 1

wm geometry $w 200x150
update
check "a small window can be made small" [winfo width $w] 200
::win::growToContent $w
update
check "and is grown back to fit its content" \
    [expr {[winfo width $w] >= $reqw && [winfo height $w] >= $reqh}] 1

# The same, through the restore path a window takes when it opens: the saved
# size is honoured where it is big enough and grown where it is not.
set ::winGeometry($w) "200x150+10+10"
check "a saved size is restored" [::win::restoreWinGeometry $w] 1
update
check "and grown to fit, not left at 200 wide" \
    [expr {[winfo width $w] >= $reqw && [winfo height $w] >= $reqh}] 1

set ::winGeometry($w) "900x600+10+10"
check "a saved size with room to spare is restored" [::win::restoreWinGeometry $w] 1
update
check "and left as it was" [winfo width $w] 900

# The app-wide way out: forget everything, and the open window is sized to its
# content instead of to whatever it was last left at.
set ::winGeometry(.wnd_NeverOpened) "100x100+0+0"
::win::resetAllGeometry
update
check "the reset forgets a window that is not open" \
    [expr {$::winGeometry(.wnd_NeverOpened) eq ""}] 1
lassign [::win::contentSize $w] needw needh
check "and puts the open one back to what its content needs" \
    [expr {[winfo width $w] < 900 && [winfo width $w] >= $needw}] 1
check "the menu offers it" \
    [expr {[info exists ::menuLabel($::language,OptionsResetGeometry)] && \
        $::menuLabel($::language,OptionsResetGeometry) ne ""}] 1
destroy $w

check "no search errors" $dialogs {}
puts "\n$::checks checks, 0 failures"
exit 0
