#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# merge_variation_app.tcl -- "Merge Variation in", from the Notation window.
#
#   xvfb-run -a ./scidCommunity tests/tcl/merge_variation_app.tcl
#
# A right click on a move of a variation, a database in the menu, a game in the
# window, OK: only that variation must arrive, and stay after a save. The window
# itself is for merge_window_app.tcl, the two commands for
# merge_one_variation.tcl.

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
# A posted menu would wait for the user.
proc tk_popup {menu args} { set ::popup $menu }

proc addGame {base white black date moves {tags ""}} {
    sc_base switch $base
    sc_game new
    sc_game import "\[White \"$white\"\]\n\[Black \"$black\"\]\n\[Event \"Event\"\]\n\[Date \"$date\"\]\n\[Result \"*\"\]\n$tags\n$moves *\n"
    sc_game save 0 $base
}
proc settle {} {
    for {set i 0} {$i < 4} {incr i} {
        after 30 {set ::tick 1}
        vwait ::tick
        update
    }
}
# The move text of the current game, on one line.
proc moveText {} {
    regsub {^.*?\n\n} [sc_game pgn] "" pgn
    regsub -all {\s+} $pgn " " pgn
    return [string trim [string map {"( " ( " )" )} $pgn] " *"]
}
# Right-clicks on the text <what> of the Notation window.
proc rightClick {what} {
    set text .pgnWin.text
    set index [$text search -- $what 1.0]
    if {$index eq ""} { error "'$what' is not in the Notation window" }
    $text see $index
    update
    lassign [$text bbox "$index + [string length $what] c - 1c"] x y width height
    set at [list -x [expr {$x + 1}] -y [expr {$y + $height / 2}]]
    event generate $text <Motion> {*}$at
    set ::popup ""
    event generate $text <ButtonPress-$::MB3> {*}$at
    event generate $text <ButtonRelease-$::MB3> {*}$at
    update
}
# The state of the entry "Merge Variation in" of the menu, and its databases.
proc entryState {} { return [$::popup entrycget $::tr(MergeVariationIn) -state] }
proc databases {} {
    set menu [$::popup entrycget $::tr(MergeVariationIn) -menu]
    set res {}
    for {set i 0} {$i <= [$menu index end]} {incr i} { lappend res [$menu entrycget $i -label] }
    return $res
}
proc choose {base} {
    set menu [$::popup entrycget $::tr(MergeVariationIn) -menu]
    $menu invoke [lsearch -glob [databases] "$base *"]
    settle
}
proc search {text} {
    $::find delete 0 end
    $::find insert 0 $text
    focus -force $::find
    event generate $::find <Return>
    settle
}
proc chooseGame {gnum} {
    search "gnum $gnum"
    event generate $::find <Down>
    settle
}
proc preview {} { return [$::w.f.text get 1.0 end-1c] }
proc okEnabled {} { return [$::w.b.ok instate !disabled] }
proc label {line} { return [lindex [split [$::w.what cget -text] "\n"] $line] }

set w .mergeDialog
set find $w.games.find.text
set dir [file join [expr {[info exists env(TMPDIR)] ? $env(TMPDIR) : "/tmp"}] merge_variation_[pid]]
file mkdir $dir
set games [sc_base create SCID5 [file join $dir tournament]]
set book [sc_base create SCID5 [file join $dir openings]]
addGame $games Luca Rossi 2026.05.01 "1.e4 {My game} e5 2.Nf3 Nc6 3.Bb5 (3.Nc3 Nf6) ({Quiet} 3.Bc4 \$1 {\[$::tr(MoveLabelBook)\]} Bc5 {Usual} (3...Nf6 {Two knights} 4.Ng5 d5) 4.c3 Nf6 5.d3 a6 6.O-O) 3...a6 4.Ba4 {Played}"
addGame $games Luca Verdi 2026.05.02 "1.d4 d5"
addGame $games Set Up 2026.05.03 "1.e4 (1.e3 Kd7) 1...Ke7" \
    "\[SetUp \"1\"\]\n\[FEN \"4k3/8/8/8/8/8/4P3/4K3 w - - 0 1\"\]\n"
addGame $book Sicilian Chapter 2020.01.01 "1.e4 c5"
addGame $book Italian Chapter 2020.01.02 "1.e4 e5 2.Nf3 Nc6 (2...d6 {Philidor}) 3.Bc4 {Mine} Nf6"
addGame $book Spanish Chapter 2020.01.03 "1.e4 e5 2.Nf3 Nc6 3.Bb5 Nf6"
sc_base switch $book
sc_game load 1
::file::SwitchToBase $games
sc_game load 1
::pgn::OpenClose
::notify::GameChanged
settle
if {![winfo exists .pgnWin]} { ::pgn::OpenClose; settle }
set merge(vars) 1

puts "-- the menu"
rightClick "Ba4"
checkEq "on the main line it is off, like Delete Variation" \
    [list [entryState] [$popup entrycget [tr EditDelete] -state]] {disabled disabled}
rightClick "Ng5"
checkEq "on a variation both can be used" \
    [list [entryState] [$popup entrycget [tr EditDelete] -state]] {normal normal}
check "lists the databases, the current one too" \
    [expr {"$games tournament" in [databases] && "$book openings" in [databases]}] [databases]
sc_base extra $book description "My openings"
rename sc_base sc_base_orig
proc sc_base {args} {
    if {$args eq [list isReadOnly $::games]} { return 1 }
    return [uplevel 1 [list sc_base_orig {*}$args]]
}
rightClick "Ng5"
check "but not a read-only one" [expr {[lsearch -glob [databases] "$games *"] == -1}] [databases]
check "under their own names" [expr {"$book My openings" in [databases]}] [databases]
rename sc_base ""
rename sc_base_orig sc_base

puts "-- the window"
rightClick "4.c3"
choose $book
set before [list [sc_pos fen] [sc_game altered] [moveText]]
check "says what is merged and from where" \
    [string match "$::tr(MergeVariation): 3.Bc4 Bc5 4.c3 Nf6 5.d3 a6 ...*Luca - Rossi (2026.05.01)*" [label 0]] [label 0]
check "and into which game" [string match "*My openings*1, Sicilian - Chapter*" [label 1]] [label 1]
check "has the box for the variations only" [expr {[winfo exists $w.vars] && ![winfo exists $w.b.m20]}]
chooseGame 2
check "the preview has the variation and its analysis" \
    [string match "*Philidor*Two knights*Bc5*Usual*O-O*" [string map {\n " "} [preview]]] [preview]
check "and nothing else of its game" \
    [expr {![regexp {Bb5|Nc3|My game|Played|Luca} [preview]]}] [preview]
$w.vars invoke
check "without the box only its moves" \
    [expr {[string match "*Bc5*O-O*" [string map {\n " "} [preview]]] && ![regexp {Usual|knights} [preview]]}] [preview]
$w.vars invoke
event generate $w <Escape>
settle
checkEq "Escape changes nothing" [list [sc_pos fen] [sc_game altered] [moveText]] $before

puts "-- the whole story"
rightClick "4.c3"
choose $book
chooseGame 2
$w.b.ok invoke
settle
checkEq "OK opens the chosen game" [list [sc_base current] [sc_game number]] [list $book 2]
set want "1.e4 e5 2.Nf3 Nc6 (2...d6 {Philidor}) 3.Bc4 \$1 {Mine Quiet} 3...Nf6 {Two knights} (3...Bc5 {Usual} 4.c3 Nf6 5.d3 a6 6.O-O) 4.Ng5 d5"
checkEq "with the variation in its place" [moveText] $want
undoFeature undo
checkEq "one undo takes it back" [moveText] \
    "1.e4 e5 2.Nf3 Nc6 (2...d6 {Philidor}) 3.Bc4 {Mine} 3...Nf6"
undoFeature redo
sc_game save 2 $book
sc_game load 1
sc_game load 2
checkEq "saved and loaded again" [moveText] $want
sc_base close $book
set book [sc_base open SCID5 [file join $dir openings]]
sc_base switch $book
sc_game load 2
checkEq "and after opening the file again" [moveText] $want
::file::SwitchToBase $games
settle
checkEq "the game it came from is as before" [list [sc_game altered] [moveText]] [list 0 [lindex $before 2]]
rightClick "4.c3"
choose $book
chooseGame 2
checkEq "a second time there is nothing to add" [preview] $::tr(MergeNothingNew)
check "and OK is off" [expr {![okEnabled]}]
$w.b.cancel invoke

puts "-- another game of the same database"
::file::SwitchToBase $book
sc_game load 3
sc_move start
sc_game import "1.e4 e5 2.Nf3 Nc6 3.Bb5 Nf6 (3...a6 4.Ba4 {Main} (4.Bxc6 dxc6)) *"
undoFeature save
sc_pos setComment "unsaved"
::notify::GameChanged
settle
rename ::game::ConfirmDiscard confirmDiscard
proc ::game::ConfirmDiscard {} { incr ::asked; return $::answer }
rightClick "Ba4"
choose $book
set before [list [sc_game number] [sc_pos fen] [moveText]]
check "no game is chosen at first" [expr {$merge(gnum) eq "" && ![okEnabled]}] $merge(gnum)
checkEq "and the window asks for one" [preview] $::tr(MergeChooseGame)
checkEq "none is selected" [$w.games.glist selection] {}
checkEq "nor looks so" [$w.games.glist tag configure current -background] {}
checkEq "the game it comes from is not in the list" \
    [sc_base gamelocation $book $merge(filter) N+ [sc_game number]] none
chooseGame 1
set shown [preview]
check "another one has" [okEnabled] $shown
set asked 0
set answer 0
$w.b.ok invoke
settle
checkEq "OK asks about the unsaved changes" $asked 1
checkEq "going back leaves the game as it was" [list [sc_game number] [sc_pos fen] [moveText]] $before
rightClick "Ba4"
choose $book
chooseGame 1
set answer 3
$w.b.ok invoke
settle
checkEq "going on loads the chosen game" [sc_game number] 1
checkEq "and merges the variation of the discarded one" [moveText] \
    "1.e4 c5 (1...e5 2.Nf3 Nc6 3.Bb5 a6 4.Ba4 {Main} (4.Bxc6 dxc6))"
rename ::game::ConfirmDiscard ""
rename confirmDiscard ::game::ConfirmDiscard
undoFeature undo

puts "-- a game that was never saved"
sc_game new
sc_game import "1.d4 d5 (1...Nf6 2.c4) *"
::notify::GameChanged
settle
rightClick "c4"
choose $book
check "is not chosen either" [expr {$merge(gnum) eq "" && ![okEnabled]}]
$w.b.cancel invoke

puts "-- a variation that cannot be merged"
::file::SwitchToBase $games
sc_game load 3
::notify::GameChanged
settle
rightClick "Kd7"
choose $book
check "of a set-up position: a message, no window" \
    [expr {[llength $messages] == 1 && ![winfo exists $w]}] $messages

file delete -force $dir
puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
