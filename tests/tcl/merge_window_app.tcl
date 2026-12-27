#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# merge_window_app.tcl -- "Merge Game in" lets the user choose the target game.
#
#   xvfb-run -a ./scidCommunity tests/tcl/merge_window_app.tcl
#
# The window must start from the game open in the other database, and until OK
# it must change nothing: not the current database, not the open games, their
# unsaved changes and undo history, not the filters. Where exactly a merged line
# is placed is for merge_variations.tcl.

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
proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "got '$got' want '$want'"
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
cd $root
if {[catch {source -encoding utf-8 [file join $root tcl start.tcl]} err]} {
    puts "FAIL sourcing tcl/start.tcl -- $err"
    puts "\n0 checks, 1 failures"
    exit 1
}
update idletasks
proc bgerror {msg} {
    incr ::fails
    puts "  FAIL background error: $msg"
}
set ::messages {}
proc tk_messageBox {args} { lappend ::messages $args; return ok }

proc addGame {base white black date moves {tags ""}} {
    sc_base switch $base
    sc_game new
    sc_game import "\[White \"$white\"\]\n\[Black \"$black\"\]\n\[Event \"Event\"\]\n\[Date \"$date\"\]\n\[Result \"*\"\]\n$tags\n$moves *\n"
    sc_game save 0 $base
}
set dir [file join [expr {[info exists env(TMPDIR)] ? $env(TMPDIR) : "/tmp"}] merge_window_[pid]]
file mkdir $dir
set src [sc_base create SCID5 [file join $dir merge_src]]
set dst [sc_base create SCID5 [file join $dir merge_dst]]
set none [sc_base create MEMORY merge_none]
addGame $src Luca Rossi 2024.05.01 "1.e4 c5 (1...c6 {Solid}) 2.Nf3 d6 3.Bb5+! {Check}"
addGame $src Odd Start 2024.05.02 "1.Kd2" "\[SetUp \"1\"\]\n\[FEN \"4k3/8/8/8/8/8/8/4K3 w - - 0 1\"\]\n"
for {set i 1} {$i <= 60} {incr i} {
    addGame $dst White$i Black$i [expr {2061 - $i - 50}].01.01 "1.e4 e5 2.Nf3 Nc6"
}
addGame $dst Odd Target 1950.01.01 "1.Kd2" "\[SetUp \"1\"\]\n\[FEN \"4k3/8/8/8/8/8/8/4K3 w - - 0 1\"\]\n"

set w .mergeDialog
set glist $w.games.glist
set find $w.games.find.text
proc settle {} {
    for {set i 0} {$i < 4} {incr i} {
        after 30 {set ::tick 1}
        vwait ::tick
        update
    }
}
proc openWindow {base {gnum 1}} {
    ::game::mergeInBase $::src $base $gnum
    settle
}
proc preview {} { return [$::w.f.text get 1.0 end-1c] }
proc okEnabled {} { return [$::w.b.ok instate !disabled] }
proc label {} { return [lindex [split [$::w.what cget -text] "\n"] 1] }
# What must be the same after a window that was not confirmed.
proc state {} {
    set res [list current [sc_base current] $::curr_db]
    set current [sc_base current]
    foreach base [list $::src $::dst $::none] {
        sc_base switch $base
        lappend res $base [sc_game number] [sc_game altered] [sc_game undo size] \
            [sc_game redo size] [sc_pos fen] [sc_game pgn] [sc_base numGames $base] \
            [sc_filter count $base dbfilter]
    }
    sc_base switch $current
    return $res
}
proc search {text} {
    $::find delete 0 end
    $::find insert 0 $text
    focus -force $::find
    event generate $::find <Return>
    settle
}
proc rowCentre {item} {
    lassign [$::glist bbox $item] x y width height
    return [list -x [expr {$x + 10}] -y [expr {$y + $height / 2}]]
}

# Game 40 is open with two unsaved changes, one of them undone, at move 1.
sc_base switch $dst
sc_game load 40
undoFeature save
sc_pos setComment "unsaved note"
undoFeature save
sc_pos setComment "second note"
sc_game undo
sc_move start
sc_move forward
sc_filter reset $dst dbfilter empty
sc_filter search $dst dbfilter header -filter OR -player "White4"
sc_base switch $src
sc_game load 1
set ::curr_db $src
::notify::DatabaseChanged
::notify::GameChanged
settle
set before [state]

puts "-- at opening"
openWindow $dst
check "the window is there" [winfo exists $w]
check "says which game is merged" [string match "*Luca - Rossi*" [$w.what cget -text]]
check "and into which one" [string match "*merge_dst*40, White40 - Black40 (*" [label]] [label]
check "the open game is selected" [string match "40_*" [$glist selection]] [$glist selection]
check "and visible" [expr {[$glist bbox [$glist selection]] ne ""}]
check "the list has every game" [string match "* 61" [$w.games.find.size cget -text]] \
    [$w.games.find.size cget -text]
check "the preview has the unsaved changes" [string match "*unsaved note*" [preview]] [preview]
check "and the merged moves with the variation" \
    [expr {[string match "*Solid*" [preview]] && [string match "*Bb5+*" [preview]]}] [preview]
check "with symbols, not their numbers" [string match "*Bb5+!*" [preview]] [preview]
check "OK can be used" [okEnabled]
checkEq "the search field has the focus" [focus -lastfor $w] $find
checkEq "nothing has changed" [state] $before
checkEq "the window is modal" [grab current $w] $w

puts "-- the limits"
set merge(vars) 1
$w.vars invoke
check "without the variations" [expr {![string match "*Solid*" [preview]]}] [preview]
$w.vars invoke
$w.b.m5 invoke
check "the move limit is shown" [$w.b.m5 instate pressed]
$w.b.m20 invoke
check "and moves" [expr {[$w.b.m20 instate pressed] && [$w.b.m5 instate !pressed]}]

puts "-- choosing another game"
focus -force $find
event generate $find <Down>
settle
check "Down in the search field selects the next game" \
    [string match "41_*" [$glist selection]] [$glist selection]
check "the label follows" [string match "*41, White41*" [label]] [label]
check "the preview too" [string match "White41*Bb5+*" [preview]] [preview]
check "without the changes of the open game" [expr {![string match "*unsaved*" [preview]]}]
event generate $find <Up>
settle
check "Up selects the previous one" [string match "40_*" [$glist selection]] [$glist selection]
glist.ybar_ $glist moveto 0
settle
checkEq "scrolled away the game stays chosen" $merge(gnum) 40
event generate $glist <ButtonPress-1> {*}[rowCentre [lindex [$glist children {}] 1]]
event generate $glist <ButtonRelease-1> {*}[rowCentre [lindex [$glist children {}] 1]]
settle
checkEq "a click chooses" $merge(gnum) 2
glist.ybar_ $glist moveto 1
settle
glist.ybar_ $glist moveto 0
settle
check "and the row is selected again when it comes back" \
    [string match "2_*" [$glist selection]] [$glist selection]
checkEq "nothing has changed" [state] $before

puts "-- the keys and buttons of a game list"
set filterSize [sc_filter count $dst $merge(filter)]
set popups 0
rename tk_popup tk_popup_orig
proc tk_popup {args} { incr ::popups }
set row [rowCentre [$glist selection]]
focus -force $glist
foreach key {<Return> <Delete> <Control-Delete> <Control-x> <Control-X>} {
    event generate $glist $key
}
foreach button {2 3} {
    event generate $glist <ButtonPress-$button> {*}$row
    event generate $glist <ButtonRelease-$button> {*}$row
}
foreach n {1 2} {
    event generate $glist <ButtonPress-1> {*}$row
    event generate $glist <ButtonRelease-1> {*}$row
}
settle
checkEq "no menu" $popups 0
checkEq "no game leaves the list" [sc_filter count $dst $merge(filter)] $filterSize
checkEq "nor is deleted" [sc_base gameflag $dst 2 get del] 0
check "the window stays open" [winfo exists $w]
checkEq "and nothing is loaded" [state] $before

puts "-- sorting"
# Clicks the heading of the first column, the date.
proc clickDate {} {
    incr ::clickTime 1000 ;# or it would be a double click
    foreach event {Motion ButtonPress-1 ButtonRelease-1} {
        event generate $::glist <$event> -x 20 -y 8 -time $::clickTime
    }
    settle
}
clickDate ;# newest first
checkEq "another order keeps the choice" $merge(gnum) 2
check "selected" [string match "2_*" [$glist selection]] [$glist selection]
clickDate ;# oldest first: the game is near the end
check "and visible" [string match "2_*" [$glist selection]] [$glist selection]
event generate $w <Escape>
settle
openWindow $dst
checkEq "the order is the last one of the database" $::glist_Sort(merge) {7 +}
check "with the open game in view" [string match "40_*" [$glist selection]] [$glist selection]

puts "-- searching"
search "white1"
check "the search shows the games found" [string match "11 / 61" [$w.games.find.size cget -text]] \
    [$w.games.find.size cget -text]
checkEq "a game left out is not chosen any more" $merge(gnum) ""
check "so OK cannot be used" [expr {![okEnabled]}]
checkEq "and the window says what to do" [preview] $::tr(MergeChooseGame)
checkEq "the window is still modal" [grab current $w] $w
event generate $find <Down>
settle
check "Down chooses the first game found" [string match "White1*" [preview]] [preview]
check "OK can be used again" [okEnabled]
set chosen $merge(gnum)
search "white1 1992"
search "event event"
checkEq "a game found again stays chosen" $merge(gnum) $chosen
search "2009.01.01-2010.12.31"
check "years" [string match "2 / 61" [$w.games.find.size cget -text]] [$w.games.find.size cget -text]
# Cancel makes the search command fail with this code
rename sc_filter sc_filter_orig
proc sc_filter {args} {
    if {[lindex $args 0] eq "search"} {
        incr ::searches
        return -code error -errorcode $::ERROR::UserCancel ""
    }
    uplevel 1 [list sc_filter_orig {*}$args]
}
set searches 0
set messages {}
search "white1 + white2"
rename sc_filter ""
rename sc_filter_orig sc_filter
check "a cancelled search closes its progress window" [expr {![winfo exists .progressWin]}]
closeProgressWindow true
checkEq "and gives the grab back" [grab current $w] $w
checkEq "without searching the rest" $searches 1
checkEq "or a message" $messages {}
search "nobody"
event generate $find <Down>
settle
check "no result" [expr {$merge(gnum) eq "" && ![okEnabled]}]
$w.games.find.reset invoke
settle
check "the reset button shows all the games" [string match "* 61" [$w.games.find.size cget -text]]
checkEq "nothing has changed" [state] $before

puts "-- leaving without merging"
set filter $merge(filter)
event generate $find <Escape>
settle
check "Escape in the search field closes" [expr {![winfo exists $w]}]
check "the filter of the search is released" [catch {sc_filter count $dst $filter}]
openWindow $dst
set filter $merge(filter)
focus -force $glist
event generate $glist <Escape>
settle
check "Escape in the list closes" [expr {![winfo exists $w]}]
openWindow $dst
{*}[wm protocol $w WM_DELETE_WINDOW]
settle
check "the close button closes" [expr {![winfo exists $w]}]
openWindow $dst
$w.b.cancel invoke
check "Cancel closes" [expr {![winfo exists $w]}]
checkEq "no grab is left" [grab current .] ""
checkEq "nothing has changed" [state] $before

openWindow $dst
glist.ybar_ $glist moveto 0.5
$w.b.cancel invoke
check "closing cancels a pending reload of the list" \
    [expr {[lsearch -glob [lmap id [after info] {after info $id}] "*glist.loadvalues_ $glist*"] < 0}]
settle

puts "-- the window opened twice"
openWindow $dst
set filter $merge(filter)
openWindow $dst
check "there is one, with a filter of its own" [expr {[winfo exists $w] && [okEnabled]}]
$w.b.cancel invoke
check "and both filters are released" \
    [expr {[catch {sc_filter count $dst $filter}] && [catch {sc_filter count $dst $merge(filter)}]}]

puts "-- OK on the open game"
openWindow $dst
set shown [preview]
$w.b.ok invoke
settle
check "the window closes" [expr {![winfo exists $w]}]
checkEq "the database is the other one" [list [sc_base current] $::curr_db] [list $dst $dst]
checkEq "with the same game" [sc_game number] 40
checkEq "merged as in the preview" [string trim [sc_game pgn -indentV 1 -short 1 -symbols 1 -width 60]] \
    [string trim $shown]
check "and not saved" [sc_game altered]
undoFeature undo
settle
check "Undo removes the merge only" [string match "*unsaved note*" [sc_game pgn]] [sc_game pgn]
check "all of it" [expr {![string match "*Bb5*" [sc_game pgn]]}] [sc_game pgn]

puts "-- OK on another game, with unsaved changes in the open one"
::file::SwitchToBase $src
settle
set before [state]
rename ::game::ConfirmDiscard confirmDiscard
proc ::game::ConfirmDiscard {} { incr ::asked; return $::answer }
set asked 0
set answer 0
openWindow $dst
search "gnum 5"
event generate $find <Down>
settle
$w.b.ok invoke
settle
checkEq "the user is asked" $asked 1
checkEq "going back changes nothing" [state] $before
set answer 3
openWindow $dst
search "gnum 5"
event generate $find <Down>
settle
$w.b.ok invoke
settle
checkEq "otherwise the chosen game is loaded" [list [sc_base current] [sc_game number]] [list $dst 5]
check "and merged" [string match "*White5*Bb5+*" [sc_game pgn]] [sc_game pgn]
checkEq "with one step to undo" [sc_game undo size] 1
rename ::game::ConfirmDiscard ""
rename confirmDiscard ::game::ConfirmDiscard
undoFeature undo
sc_game load 5

puts "-- a target that is the current database"
openWindow $dst
search "black7"
search ""
event generate $find <Down>
settle
set first $merge(gnum)
glist.ybar_ $glist moveto 0.5
settle
checkEq "the open game does not take the choice back" $merge(gnum) $first
$w.b.cancel invoke

puts "-- a game merged into another one of its database"
::file::SwitchToBase $dst
addGame $dst Same Base 2024.06.01 "1.e4 e5 2.Nf3 Nc6 3.d4 {Scotch}"
set same [sc_base numGames $dst]
proc inFilter {gnum} { expr {[sc_base gamelocation $::dst $::merge(filter) N+ $gnum] ne "none"} }
proc openSame {} { ::game::mergeInBase $::dst $::dst $::same; settle }
foreach {how setup} {
    "open" {sc_game load $same}
    "open and changed" {sc_game load $same; sc_pos setComment unsaved}
    "not open" {sc_game load 5}
} {
    eval $setup
    ::notify::GameChanged
    set before [state]
    openSame
    check "$how: it is not in the list" [expr {![inFilter $same] && [inFilter 7]}]
    if {$how eq "not open"} {
        checkEq "$how: the open game is chosen" $merge(gnum) 5
    } else {
        check "$how: no game is chosen" [expr {$merge(gnum) eq "" && ![okEnabled]}]
    }
    search "same"
    check "$how: a search does not find it" [expr {![inFilter $same] && $merge(gnum) eq ""}]
    search ""
    check "$how: nor does the reset" [expr {![inFilter $same] && [inFilter 7]}]
    mergeInTarget $w 7
    settle
    check "$how: the preview" [string match "White7*3.d4*Scotch*" [preview]] [preview]
    check "$how: OK can be used" [okEnabled]
    checkEq "$how: nothing has changed" [state] $before
    $w.b.cancel invoke
}
sc_game load $same
openSame
mergeInTarget $w 7
settle
$w.b.ok invoke
settle
checkEq "OK loads the chosen game" [list [sc_base current] [sc_game number]] [list $dst 7]
check "and merges" [string match "*White7*3.d4*Scotch*" [sc_game pgn]] [sc_game pgn]
undoFeature undo
sc_game load $same
sc_game new
sc_game import "1.e4 e5 2.Nf3 Nc6 3.Bc4 {mine} *"
openSame
checkEq "a game never saved can be the target" $merge(gnum) 0
check "with its preview" [string match "*mine*3.d4*" [string map {\n " "} [preview]]] [preview]
$w.b.cancel invoke
sc_game load 5

puts "-- nothing to merge into"
::file::SwitchToBase $src
openWindow $none
check "an empty database has no choice" [expr {$merge(gnum) eq "" && ![okEnabled]}]
event generate $find <Down>
search "somebody"
check "nor after a search" [expr {![okEnabled]}]
$w.b.cancel invoke
settle

puts "-- a game that was never saved"
sc_base switch $none
sc_game import "1.e4 e5 2.Nc3 {mine} *"
sc_base switch $src
set before [state]
openWindow $none
checkEq "is what the window starts from" $merge(gnum) 0
check "and says so" [string match "*$::tr(MergeUnsavedGame)*" [label]] [label]
check "it is in the preview" [string match "*mine*" [preview]] [preview]
$w.b.cancel invoke
checkEq "nothing has changed" [state] $before
openWindow $none
$w.b.ok invoke
settle
check "OK merges into it" [expr {[sc_base current] == $none && [sc_game number] == 0 &&
    [string match "*mine*" [sc_game pgn]] && [string match "*Bb5+*" [sc_game pgn]]}] [sc_game pgn]
undoFeature undo
::file::SwitchToBase $src

puts "-- games that cannot be merged"
openWindow $dst
search "gnum 61"
event generate $find <Down>
settle
check "a target with another start position" \
    [expr {![okEnabled] && [string match "*non-standard start*" [preview]]}] [preview]
$w.b.cancel invoke
openWindow $dst 2
check "a source with another start position" \
    [expr {![okEnabled] && [string match "*non-standard start*" [preview]]}] [preview]
$w.b.cancel invoke

puts "-- very long names"
addGame $src [string repeat "Longname " 25] [string repeat "Otherone " 25] 2024.05.03 "1.e4 c5"
sc_base switch $src
openWindow $dst [sc_base numGames $src]
check "they do not make the window wider" \
    [expr {[winfo reqwidth $w.what] <= [winfo reqwidth $w.games]}] "[winfo reqwidth $w.what] > [winfo reqwidth $w.games]"
$w.b.cancel invoke

puts "-- the place of the merged line"
# The first line of the preview that the game did not have, and whether it is
# in view.
proc firstChange {} {
    global merge
    set current [sc_base current]
    sc_base switch $merge(base)
    sc_game push
    sc_game import [sc_game pgn -base $merge(base) -gameNumber $merge(gnum) -english 1]
    set before [split [sc_game pgn -indentV 1 -short 1 -symbols 1 -width 60] "\n"]
    sc_game pop
    sc_base switch $current
    set n 0
    while {[$::w.f.text get [incr n].0 $n.end] eq [lindex $before $n-1]} {}
    return [list $n [expr {[$::w.f.text dlineinfo $n.0] ne ""}]]
}
set moves "1.e4"
foreach reply {e5 e6 c6 d6 g6 b6 a6 Nf6 Nc6 d5} {
    append moves " (1.d4 $reply 2.c4 {[string repeat {A long comment. } 30]})"
}
append moves " c5 2.Nf3 Nc6 "
foreach reply {Bb5 Bc4 Nc3 c3 b3 g3} {
    append moves [expr {$reply eq "Bb5" ? "3.d4" : ""}] " (3.$reply {[string repeat {Another one. } 30]})"
}
addGame $dst Long Analysis 1950.01.02 $moves
sc_base switch $src
openWindow $dst
search "gnum [sc_base numGames $dst]"
event generate $find <Down>
settle
lassign [firstChange] line visible
check "is far from the start" [expr {$line > 30}] $line
check "and in view" $visible "line $line, view [$w.f.text yview]"
$w.b.m5 invoke
$w.b.m20 invoke
check "also after changing the limits" [lindex [firstChange] 1]
search "gnum 5"
event generate $find <Down>
settle
check "a short game is shown from the top" [expr {[$w.f.text dlineinfo 1.0] ne ""}]
$w.b.cancel invoke
sc_base switch $dst
set long [sc_base numGames $dst]
sc_game load $long
mergeGame $src 1
settle
set merge(base) $dst
set merge(gnum) $long
check "it is the long game" [expr {[lindex [firstChange] 0] > 30}] [firstChange]
check "Merge Game shows it too" [lindex [firstChange] 1] "view [$w.f.text yview]"
$w.b.cancel invoke
sc_game load 5
sc_base switch $src
mergeInWindow $dst [list sc_game number] {} "A title" "Nothing"
settle
checkEq "without new moves the window says so" [preview] $::tr(MergeNothingNew)
check "and OK cannot be used" [expr {![okEnabled]}]
$w.b.cancel invoke

puts "-- another command, without the limits"
mergeInWindow $dst [list sc_game merge $src 1 4] {} "A title" "A line"
settle
checkEq "the title is the caller's" [wm title $w] "scidCommunity: A title"
check "no controls for the limits" [expr {![winfo exists $w.vars] && ![winfo exists $w.b.m20]}]
check "the preview uses the command" \
    [expr {[string match "*c5*d6*" [preview]] && ![string match "*Bb5*" [preview]]}] [preview]
$w.b.ok invoke
settle
check "OK too" [expr {[string match "*d6*" [sc_game pgn]] && ![string match "*Bb5*" [sc_game pgn]]}]
undoFeature undo
sc_game load 5

puts "-- Merge Game, into the current game"
mergeGame $src 1
settle
check "shows its preview" [string match "White5*Bb5+*" [preview]] [preview]
check "has no list" [expr {![winfo exists $w.games]}]
$w.b.cancel invoke
check "Cancel leaves the game alone" [expr {![sc_game altered]}]
mergeGame $src 1
$w.b.ok invoke
settle
check "OK merges" [string match "*Bb5+*" [sc_game pgn]]
undoFeature undo
sc_game load 5
set messages {}
mergeGame $src 2
check "and it refuses in a message" [expr {[llength $messages] == 1 && ![winfo exists $w]}]

puts "-- the menu of the game list"
::windows::gamelist::Open $src
settle
set list [lindex $::windows::gamelist::wins end].games.glist
$list selection set [lindex [$list children {}] 0]
set ::glistMultiSel($list) [$list selection]
lassign [$list bbox [$list selection]] x y
glist.popupmenu_ $list [expr {$x + 5}] [expr {$y + 5}] 0 0 merge
set entry -1
for {set i 0} {$i <= [$list.game_menu.merge index end]} {incr i} {
    if {[string match "$dst *" [$list.game_menu.merge entrycget $i -label]]} { set entry $i }
}
$list.game_menu.merge invoke $entry
settle
check "a database opens the window" [string match "*merge_dst*" [label]] [label]
$w.b.cancel invoke

set own -1
for {set i 0} {$i <= [$list.game_menu.merge index end]} {incr i} {
    if {[string match "$src *" [$list.game_menu.merge entrycget $i -label]]} { set own $i }
}
check "the database of the list is there too" [expr {$own >= 0}]
$list.game_menu.merge invoke $own
settle
check "and opens the window" [string match "*merge_src*" [label]] [label]
$w.b.cancel invoke
set copies {}
for {set i 0} {$i <= [$list.game_menu.copy index end]} {incr i} { lappend copies [$list.game_menu.copy entrycget $i -label] }
check "but not in the menu to copy a game" [expr {[lsearch -glob $copies "$src *"] < 0 && [lsearch -glob $copies "$dst *"] >= 0}] $copies

puts "-- a database closed while the window is open"
openWindow $dst
sc_base switch $dst
sc_game new
sc_base switch $src
::file::Close $dst
settle
check "the target: the window closes" [expr {![winfo exists $w]}]
checkEq "the current database stays" [sc_base current] $src
set gone [sc_base create SCID5 [file join $dir merge_gone]]
sc_base switch $gone
foreach moves {"1.e4 e5" "1.d4 d5"} {
    sc_game new
    sc_game import "$moves *"
    sc_game save 0 $gone
}
sc_base switch $src
set before [list [sc_game number] [sc_game pgn] [sc_game altered]]
openWindow $gone
sc_base close $gone
$w.b.ok invoke
settle
checkEq "the target, behind its back: OK merges nowhere" \
    [list [sc_base current] [sc_game number] [sc_game pgn] [sc_game altered]] [list $src {*}$before]
openWindow $none
sc_base close $src
sc_base switch $none
event generate $find <Down>
showMergePreview $w
check "the source, behind its back: OK is off" [expr {![okEnabled]}]
$w.b.cancel invoke
settle

file delete -force $dir
puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
