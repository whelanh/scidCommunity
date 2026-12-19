# Run with ./scidCommunity tests/tcl/search_sets_app.tcl
#
# A refine has to be a search inside the set even when the set looks like a
# single database. That is the case a set reaches when one of its sources would
# not open: the target resolves to the remaining database alone, and the search
# must still start from the set's own filter and record the child set - not fall
# back to the database's own filter and create nothing.
#
# The databases are real: the filters come from sc_filter and the search is the
# window's own Search button, so this is the code the reader runs.
set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl start.tcl]
set ::autoLoadBases {}

set ::checks 0
proc check {label got expected} {
    incr ::checks
    if {$got ne $expected} { error "$label: expected '$expected', got '$got'" }
    puts "  ok   $label"
}
proc checkTrue {label cond {detail ""}} {
    incr ::checks
    if {!$cond} {
        if {$detail eq {}} {
            error $label
        }
        error "$label -- $detail"
    }
    puts "  ok   $label"
}

# Catch a modal dialog without blocking the run.
proc tk_messageBox {args} { lappend ::dialogs $args; return ok }
set ::dialogs {}

# A directory of the harness's own: a path that cannot be opened must not be a
# name that could hold a real database.
# A directory only this run can own: the name carries the process id, and only
# that directory is removed, so a directory that happened to exist first is never
# touched.
set fixtures [file normalize [file join [pwd] "sets-app-fixture-[pid]"]]
file mkdir $fixtures
# The directory goes even when a check ends the run early: it was made here, so
# nothing but this run's own files can be in it.
rename exit _exit_
proc exit {{code 0}} {
    global fixtures
    catch { file delete -force $fixtures }
    _exit_ $code
}
set missing [file join $fixtures no-such-database.si5]

set db [sc_base create MEMORY sets_first]
sc_base switch $db
sc_base import $db [file join $root tests tcl search_moves.pgn]
check "the database holds the five games" [sc_base numGames $db] 5

# The database's own filter holds a narrow set of games, and the set holds all
# of them: a refine that used the database's filter would answer a different
# number from one that used the set's, which is what this harness is watching.
sc_filter search $db dbfilter moves {e4} wb 0 -filter reset
set narrow [sc_filter count $db dbfilter]
checkTrue "the database's own filter is narrower than the base" \
    [expr {$narrow > 0 && $narrow < 5}] "count=$narrow"

set own [sc_filter new $db]
sc_filter reset $db $own full
set wide [sc_filter count $db $own]
check "the set's own filter holds every game" $wide 5

# A set with one source that resolves and one that cannot: the unresolvable path
# is what makes the original run look like a single-database search.
set paths [list [::dbselect::PathOf $db] $missing]
set setId [::searchsets::Create [list [list $db $own]] $paths]
check "the set holds one source" [llength [::searchsets::Sources $setId]] 1
check "and names the path that cannot open" [llength [dict get [::searchsets::Get $setId] paths]] 2

# The window refines that set over both paths.
::search::board
set w .wnd_BoardSearch
set ::search::target_($w) [dict create kind set id $setId paths $paths]
::search::targetChanged_ $w
check "the window resolves the set's databases" [llength $::search::dbase_($w)] 1
set ::search::filterOp_($w) and

set before [llength [::searchsets::List]]
::game::Clear
$w.buttons.search invoke
# The database that cannot open is reported, as it is for any search: the run
# goes ahead with the ones that resolved.
check "the search names the database that would not open" \
    [llength $::dialogs] 1
checkTrue "and says which one" \
    [expr {[string first "no-such-database" [join $::dialogs]] >= 0}] "dialogs=$::dialogs"

puts "\n== a refine over one resolved database is still a refine =="
check "a child set was made" [expr {[llength [::searchsets::List]] == $before + 1}] 1
set child [lindex [::searchsets::List] end]
check "it points at the set it refined" \
    [dict get [::searchsets::Get $child] parent] $setId
check "it holds the one database that resolved" \
    [::searchsets::Bases $child] [list $db]
# The whole point: the run started from the set's filter, not the database's.
check "it holds the games the set held, not the database's own filter's" \
    [::searchsets::Games $child] $wide
checkTrue "which is not what the database's filter would have answered" \
    [expr {[::searchsets::Games $child] != $narrow}] "child=$wide narrow=$narrow"

# The child owns a filter of its own: reusing the parent's would mean a later
# search of the parent changed its result, which is what a set exists to keep.
lassign [lindex [::searchsets::Sources $child] 0] childBase childFilter
check "the child's database is the one that resolved" $childBase $db
checkTrue "the child's filter is not the set's own" \
    [expr {$childFilter ne $own}] "child=$childFilter own=$own"
check "and it holds the refined games" [sc_filter count $db $childFilter] $wide

::searchsets::Close $child
checkTrue "closing the child gives its filter back" \
    [expr {[catch {sc_filter count $db $childFilter}] != 0}] \
    "filter $childFilter still exists"
check "and leaves the set it refined alone" [sc_filter count $db $own] $wide

puts "\n== a read-only search scans the set, not the database's filter =="
# The Comments window reads a filter and reports what it finds. Given a set, it
# must read the set's filters: reading the database's own would report a comment
# in a game the set never found.
set pgn [file join $fixtures commented.pgn]
set fh [open $pgn w]
puts $fh {[Event "One"] [Site "?"] [Date "2026.01.02"] [Round "1"]
[White "Epsilon"] [Black "Zeta"] [Result "1-0"]

1. e4 e5 2. Nf3 Nc6 {unique-word here} 1-0

[Event "Two"] [Site "?"] [Date "2026.01.02"] [Round "2"]
[White "Eta"] [Black "Theta"] [Result "0-1"]

1. d4 d5 2. c4 e6 0-1}
close $fh
set cdb [sc_base create SCID4 [file join $fixtures commented.si4]]
sc_base import $cdb $pgn
check "the commented database holds both games" [sc_base numGames $cdb] 2
sc_filter reset $cdb dbfilter full

# The set holds only the game without the comment.
set only [sc_filter new $cdb]
sc_filter search $cdb $only moves {d4} wb 0 -filter reset
check "the set holds the game without the comment" [sc_filter count $cdb $only] 1
set cset [::searchsets::Create [list [list $cdb $only]] [list [file join $fixtures commented.si4]]]

::search::comments::Open
set cw .searchCommentsWin
set ::search::target_($cw) [dict create kind set id $cset \
    paths [list [file join $fixtures commented.si4]]]
::search::targetChanged_ $cw
$cw.top.text delete 0 end
$cw.top.text insert 0 "unique-word"
::search::comments::Search
check "the set's filter has no such comment" [array size ::search::comments::hits] 0

# The same search without the set finds it, so the check above is about the set.
set ::search::target_($cw) [dict create kind databases \
    paths [list [file join $fixtures commented.si4]]]
::search::targetChanged_ $cw
::search::comments::Search
check "and the database's own filter does" \
    [expr {[array size ::search::comments::hits] == 1}] 1
catch { destroy $cw }

puts "\n== a set whose database is closed behind its back is gone =="
# Not every close goes through File > Close: tools that open a database of their
# own close it directly, and the slot is reused. A set checks what its handles
# still mean, so it cannot act on a database that inherited one. (An in-memory
# database cannot be closed at all - it answers to the clipbase's name - so this
# needs a database in a file.)
set tempPath [file join $fixtures reusable.si4]
set tempdb [sc_base create SCID4 $tempPath]
sc_base import $tempdb [file join $root tests tcl search_moves.pgn]
check "the second database holds the five games" [sc_base numGames $tempdb] 5
set tempFilter [sc_filter new $tempdb]
sc_filter reset $tempdb $tempFilter full
set direct [::searchsets::Create [list [list $tempdb $tempFilter]] [list $tempPath]]
check "the set is there while its database is" \
    [::searchsets::Bases $direct] [list $tempdb]
sc_base close $tempdb
check "a set whose database went reads as no set" [::searchsets::Get $direct] ""
check "and it is off the list" \
    [expr {[lsearch -exact [::searchsets::List] $direct] < 0}] 1

# The dialog that ran the search stays where the reader put it by default, and
# closes only when the reader asks for that; closing the window is not closing
# the search.
puts "\n== a set-presenting search keeps its window by default, and closes when asked =="
# A search that presents a set stays open by default; with the close preference
# on, it closes its window and leaves the reader with the view of what was found.
# This section opens a window and refines a set that is still open: the sets
# made above are gone by now (the section before closed them with their
# database), and a window pointing at a set that is gone searches its own
# database instead - a one-database search (see the next section).
set livePath [list [::dbselect::PathOf $db]]
set liveFilter [sc_filter new $db]
sc_filter reset $db $liveFilter full
set live [::searchsets::Create [list [list $db $liveFilter]] $livePath]
::search::board
set w .wnd_BoardSearch
set ::search::target_($w) [dict create kind set id $live paths $livePath]
::search::targetChanged_ $w
check "the window refines a set that is open" [::search::targetSet_ $w] $live
check "the close-after-search preference is off by default" \
    $::search::closeAfterSearch 0
set ::search::filterOp_($w) and
$w.buttons.search invoke
update
check "the dialog that ran the search stays open by default" [winfo exists $w] 1
# Closing the window is not closing the search: the list the reader is left
# with still holds what was found.
checkTrue "and the list holds the result the search found" \
    [expr {[sc_filter count $db dbfilter] > 0}]
# With the preference on, the search that presented the set closes its window.
set ::search::closeAfterSearch 1
$w.buttons.search invoke
update
check "with the preference on the dialog that ran the search is gone" \
    [winfo exists $w] 0
checkTrue "and the list holds the result the search found" \
    [expr {[sc_filter count $db dbfilter] > 0}]
set ::search::closeAfterSearch 0

puts "\n== a one-database search keeps its window for the next one =="
# A search of one database publishes into that database's own filter, which its
# game list already shows. The window stays open so the next search (OR, AND)
# can be joined to that result without reopening it and choosing the operation
# again.
sc_base switch $db
::search::header $db
set hw .wnd_HeaderSearch
set ::search::target_($hw) [dict create kind databases \
    paths [list [::dbselect::PathOf $db]]]
::search::targetChanged_ $hw
::search::header::defaults
set ::sWhite "Alpha"
set ::search::filterOp_($hw) reset
$hw.buttons.search invoke
update
check "the search found the one game" [sc_filter count $db dbfilter] 1
check "and the window that ran it is still open" [winfo exists $hw] 1
set ::sWhite "Gamma"
set ::search::filterOp_($hw) or
$hw.buttons.search invoke
update
check "an OR search from the same window adds to that result" \
    [sc_filter count $db dbfilter] 2
check "and the window is still open" [winfo exists $hw] 1
catch { ::win::closeWindow $hw }

# cdb is still open: its files are locked on Windows, and the delete would fail.
catch { sc_base close $cdb }
file delete -force $fixtures
puts "\n$::checks checks, 0 failures"
exit 0
