# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# search_moves_tk.tcl -- the Moves search window under real Tk.
#
#   wish tests/tcl/search_moves_tk.tcl
#   xvfb-run -a wish tests/tcl/search_moves_tk.tcl   (no display)
#
# search_moves.tcl (run by the binary) proves the search itself. This one
# proves the window hands the search the right thing: the move list as one Tcl
# list, the side to move and the mate flag, in the order sc_search_moves reads
# them. The database is stubbed and the sc_filter call is recorded, so a change
# in the widget wiring that would silently search for the wrong moves fails
# here instead of in the game list.

set fails 0
set checks 0
proc check {label cond {detail ""}} {
    incr ::checks
    if {$cond} {
        puts "  ok   $label"
    } else {
        incr ::fails
        if {$detail eq ""} { puts "  FAIL $label" } else { puts "  FAIL $label -- $detail" }
    }
}
# The call a window made, by name. A run makes filters of its own before it
# composes, and publishes and releases after it searches, so the position of a
# call in the log is not something a check can rely on.
proc callOf {name} {
    foreach c $::calls {
        if {[lindex $c 0] eq $name} { return $c }
    }
    return {}
}

proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "got '$got' want '$want'"
}

# --------------------------------------------------------------- environment --
set root [file normalize [file join [file dirname [info script]] .. ..]]
set ::COMMAND Control
source [file join $root tcl misc.tcl]
proc tr {tag args} { return $tag }
namespace eval ::win {}
# createDialog gives a dialog the hints that keep it above the main window:
# transient to it, and a dialog type.
proc ::win::createDialog {w args} {
    toplevel $w
    catch { wm transient $w . }
    catch { wm attributes $w -type dialog }
}
proc ::win::closeWindow {w} { destroy $w }
namespace eval ::ERROR {
    variable UserCancel 2
    variable messages {}
    proc MessageBox {args} { lappend ::ERROR::messages $args }
}
proc ::setTitle {w title} { wm title $w $title }
namespace eval ::file {}
proc ::file::BaseName {id} { return "Base $id" }
proc sc_base {command args} {
    switch -- $command {
        current  { return 1 }
        list     { return {1 12} }
        filename { return "path[lindex $args 0]" }
        inUse    { return 1 }
        numGames { return 0 }
        extra    { return {} }
        memory   { return {index 0 names 0 filters 0 sortCaches 0 total 0} }
        describe { error "not a database file" }
        default  { error "Unexpected sc_base call: $command" }
    }
}
proc autoscrollBars {axis parent canvas} {
    grid $canvas -sticky news
    grid columnconfigure $parent 0 -weight 1
    grid rowconfigure $parent 0 -weight 1
}
proc ::applyThemeColor_background {w} {}
namespace eval ::notify {}
proc ::notify::filter {args} {}
namespace eval ::windows::gamelist {}
proc ::windows::gamelist::formatFilterText {a b} { return "$a of $b" }
proc ::windows::gamelist::Open {args} {}

# Record every sc_filter call so the Search button's contract can be read back.
set ::calls {}
proc sc_filter {args} {
    lappend ::calls $args
    switch -- [lindex $args 0] {
        sizes   { return {0 0 0} }
        compose { return composed }
        new     { return newfilter }
    }
    return ""
}

# The search window builds its target with the shared selector.
# options.store sets a default ONLY when the variable is not there: startup has
# already restored the saved value by the time a module registers its own.
proc ::options.store {varname {default ""}} {
    if {![info exists $varname]} { set $varname $default }
}
namespace eval ::utils {}
proc ::utils::thousands {n args} { return $n }
namespace eval ::utils::tooltip {}
proc ::utils::tooltip::Set {args} {}
source [file join $root tcl dbselect.tcl]
source [file join $root tcl search search.tcl]
source [file join $root tcl search board.tcl]

# --------------------------------------------------------------------- tests --
puts "\n== the window builds =="
::search::moves
set w .wnd_SearchMoves
check "the window exists" [winfo exists $w]
check "the moves entry is there" [winfo exists $w.options.moves.text]
check "the three side buttons are there" \
    [expr {[winfo exists $w.options.side.white] && [winfo exists $w.options.side.black] && [winfo exists $w.options.side.both]}]
check "the mate checkbutton is there" [winfo exists $w.options.mate]
check "the search button is there" [winfo exists $w.buttons.search]

puts "\n== the defaults =="
checkEq "either side by default" $::search::movesOptSide_ wb
checkEq "mate not required by default" $::search::movesOptMate_ 0
checkEq "the entry starts empty" $::search::movesOptText_ ""

puts "\n== search target =="
check "the selector button is there" [winfo exists $w.refdb.choose]
check "the summary says what the window searches" [expr {[$w.refdb.summary cget -text] ne ""}]
checkEq "the window starts on one database" [llength $::search::dbase_($w)] 1
check "new-filter search is enabled for one database" [$w.buttons.search_new instate !disabled]

# Two databases: the target is a list, and the result is a set, which has a
# view of its own - a new-filter search has somewhere to put it.
set ::search::target_($w) [dict create kind databases \
    paths [list [::dbselect::PathOf 1] [::dbselect::PathOf 12]]]
::search::targetChanged_ $w
checkEq "two databases selected" [llength $::search::dbase_($w)] 2
check "a new list is offered for several databases too" \
    [$w.buttons.search_new instate !disabled]
check "ordinary search is enabled for several databases" [$w.buttons.search instate !disabled]

# What the button asks is whether there is a selection to search at all, not how
# many databases are open: a target of one closed file has no open member, and a
# target of one open plus one closed file has one.
set ::search::target_($w) [dict create kind databases paths {path3}]
::search::targetChanged_ $w
checkEq "a single closed database has no open member" $::search::dbase_($w) ""
check "still offers a new list" [$w.buttons.search_new instate !disabled]

set ::search::target_($w) [dict create kind databases paths {path1 path3}]
::search::targetChanged_ $w
checkEq "one open member, two selected" [llength $::search::dbase_($w)] 1
check "a second selected database keeps the new list" \
    [$w.buttons.search_new instate !disabled]

# A window that OPENS on a multi-database selection sets that button when it
# finishes building: the member list is assigned before the trace exists.
set fw .mtarget
toplevel $fw
frame $fw.buttons
ttk::button $fw.buttons.search_new -text "new"
set ::search::target_($fw) [dict create kind databases paths {path1 path3}]
::search::addTargetFrame $fw
update idletasks
check "a window opened on several databases starts with the list enabled" \
    [$fw.buttons.search_new instate !disabled]
destroy $fw

puts "\n== the selector reports back to the window =="
# The window used to be redrawn when the dialog opened, before anything was
# chosen, so its summary was one choice stale and a cancel looked applied. The
# selector now calls back on OK only.
set summaryBefore [$w.refdb.summary cget -text]
::search::ChooseTarget_ $w
update idletasks
check "the selector opens" [winfo exists .dbselect]
checkEq "as a transient of the search window" [wm transient .dbselect] $w
checkEq "the summary waits for OK" [$w.refdb.summary cget -text] $summaryBefore

::dbselect::ClearSelection
::dbselect::Toggle [::dbselect::CanonKey path1]
::dbselect::Accept
update idletasks
checkEq "OK moves the window to the chosen database" $::search::dbase_($w) 1
check "OK rewrites the summary" \
    [expr {[$w.refdb.summary cget -text] ne $summaryBefore}]

# A cancel leaves the window as it was.
set summaryNow [$w.refdb.summary cget -text]
::search::ChooseTarget_ $w
update idletasks
::dbselect::ClearSelection
::dbselect::Toggle [::dbselect::CanonKey path12]
destroy .dbselect
update idletasks
checkEq "a cancel changes nothing" $::search::dbase_($w) 1
checkEq "and leaves the summary alone" [$w.refdb.summary cget -text] $summaryNow

# Back to one database, which the rest of this harness searches.
set ::search::target_($w) [dict create kind databases \
    paths [list [::dbselect::PathOf 12]]]
::search::targetChanged_ $w
checkEq "one database selected again" $::search::dbase_($w) 12
check "new-filter search is re-enabled for one database" [$w.buttons.search_new instate !disabled]

puts "\n== a pasted line of notation becomes a move list =="
set ::search::movesOptText_ "1. e4 e5 2. Nf3"
set ::calls {}
$w.buttons.search invoke
# The search call itself, not the last call recorded: the run publishes its
# result into the database's filter and releases the one it searched, so a
# release can follow it.
set call [callOf search]
checkEq "the filter is composed from the window's" [lrange [callOf compose] 0 2] {compose 12 dbfilter}
checkEq "and reset before the search" [lrange [callOf reset] 0 1] {reset 12}
checkEq "the search call" [lrange $call 0 6] {search 12 composed moves {e4 e5 Nf3} wb 0}
checkEq "the filter operation is carried" [lrange $call 7 end] {-filter AND}

puts "\n== the side to move and the mate flag reach the search =="
set ::search::movesOptSide_ b
set ::search::movesOptMate_ 1
set ::calls {}
$w.buttons.search invoke
set call [callOf search]
checkEq "black to move, mate required" [lrange $call 3 6] {moves {e4 e5 Nf3} b 1}

puts "\n== the wildcard and the check mark are passed through untouched =="
set ::search::movesOptText_ "d4 ? c4 Qh4+"
set ::calls {}
$w.buttons.search invoke
set call [callOf search]
checkEq "the query is not rewritten" [lindex $call 4] {d4 ? c4 Qh4+}

puts "\n== Defaults restores the window =="
set ::search::movesOptText_ "e4"
set ::search::movesOptSide_ w
set ::search::movesOptMate_ 1
$w.buttons.reset_values invoke
checkEq "the entry is cleared" $::search::movesOptText_ ""
checkEq "either side again" $::search::movesOptSide_ wb
checkEq "mate unticked again" $::search::movesOptMate_ 0

destroy $w

puts "\n== the comments search describes the whole selection =="
# dbase_ holds the members that are open, which is not the selection: one open
# database plus one closed file is still two databases to search.
source [file join $root tcl search comments.tcl]
set cw .cstatus
toplevel $cw
label $cw.status -text ""
set ::search::comments::win $cw
set ::search::target_($cw) [dict create kind databases paths {path1 path3}]
set ::search::dbase_($cw) {1}
::search::comments::describe
checkEq "a mixed selection is described as a whole" [$cw.status cget -text] \
    [::dbselect::Summary $::search::target_($cw)]
set ::search::target_($cw) [dict create kind databases paths {path3}]
set ::search::dbase_($cw) {}
::search::comments::describe
checkEq "a single closed database is named, not called unselected" \
    [$cw.status cget -text] [::dbselect::Summary $::search::target_($cw)]
destroy $cw

puts "\n== search windows stay above the main window =="
# The preference defaults on: every search window is transient to the main
# window and keeps the dialog type, so it stays above the board.
checkEq "the keep-above preference is on by default" $::search::keepAbove 1
::search::moves
set mw .wnd_SearchMoves
checkEq "the Moves window is transient to the main window" [wm transient $mw] "."
checkEq "and keeps the dialog type" [wm attributes $mw -type] dialog
# Off is the tiling window manager's escape hatch: the hints are stripped and
# the window is a normal peer the WM may tile.
set ::search::keepAbove 0
::search::moves
checkEq "with the preference off the Moves window is not transient" \
    [wm transient $mw] ""
checkEq "and is a normal window" [wm attributes $mw -type] normal
destroy $mw
set ::search::keepAbove 1

# Comments builds its toplevel without createDialog; the preference still
# gives it the same transient dialog hints.
# (The describe test above pointed the namespace at its stub window.)
set ::search::comments::win .searchCommentsWin
::search::comments::Open
set cw .searchCommentsWin
check "the Comments window opened" [winfo exists $cw] 1
checkEq "it is transient to the main window" [wm transient $cw] "."
checkEq "and is a dialog while the preference is on" [wm attributes $cw -type] dialog
set ::search::keepAbove 0
destroy $cw
::search::comments::Open
checkEq "with the preference off it is not transient" [wm transient $cw] ""
checkEq "and is a normal window" [wm attributes $cw -type] normal
destroy $cw
set ::search::keepAbove 1

puts "\n== a search window closes after a search only when asked =="
# Default off: the window stays open so the next search (AND, OR) is made from
# the same window without reopening it.
checkEq "the close-after-search preference is off by default" \
    $::search::closeAfterSearch 0
::search::moves
set mw .wnd_SearchMoves
set ::search::movesOptText_ "e4"
$mw.buttons.search invoke
update
check "with the preference off the window stays open after a run" \
    [winfo exists $mw] 1
# On: every search window that presented a result closes, one database or set.
set ::search::closeAfterSearch 1
$mw.buttons.search invoke
update
checkEq "with the preference on the window closes after a successful run" \
    [winfo exists $mw] 0
# A failed run keeps its window with the preference on: what has to change is
# in the window.
::search::moves
set mw .wnd_SearchMoves
rename sc_filter ::sc_filter_real
proc sc_filter {args} {
    lappend ::calls $args
    switch -- [lindex $args 0] {
        sizes   { return {0 0 0} }
        compose { return composed }
        new     { return newfilter }
        search  { error "simulated backend failure" }
    }
    return ""
}
set ::ERROR::messages {}
$mw.buttons.search invoke
update
check "a failed run keeps its window with the preference on" \
    [winfo exists $mw] 1
checkEq "and the failure was reported" [llength $::ERROR::messages] 1
rename sc_filter {}
rename ::sc_filter_real sc_filter
destroy $mw
set ::search::closeAfterSearch 0

puts ""
if {$fails} {
    puts "FAILED $fails of $checks checks"
    exit 1
}
puts "$checks checks, 0 failures"
exit 0
