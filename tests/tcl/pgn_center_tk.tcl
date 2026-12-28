#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# pgn_center_tk.tcl -- the PGN window keeps the current move in its middle.
#
#   xvfb-run -a wish tests/tcl/pgn_center_tk.tcl
#
# With "Center Current Move" on: a step shows the move's line half way down the
# window, painting once, or not at all while the move stays on the same line; a
# redraw of the whole text does not show another part of it; a resize centres
# again. A click leaves the text where it is until a second click can no longer
# make a double one, so a double click opens the comment of the move clicked.
# With the option off the text moves only when the move is out of sight.
# With or without it, a key that walks through the game leaves the text on the
# current move where the game cannot follow, as at the end of a variation.
#
# The real PGN window (tcl/windows/pgn.tcl) and the real text renderer
# (tcl/htext.tcl) are used; the game and the rest of the application are
# stubbed.

package require Tk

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
proc bgerror {msg} {
    incr ::fails
    puts "  FAIL background error: $msg"
}

set root [file normalize [file join [file dirname [info script]] .. ..]]

# ------------------------------------------------------------------ stubs --
namespace eval ::pgn {}
array set ::pgnColor {Current yellow Comment darkgreen Var blue Nag red}
foreach opt {showColor indentVars indentComments symbolicNags moveNumberSpaces
             shortHeader boldMainLine columnFormat stripMarks showPhoto
             showDiagram figurine} {
    set ::pgn::$opt 0
}
set ::pgn::showColor 1
set ::MB2 2
set ::MB3 3
set ::windowsOS 0
set ::tr(PgnWindowTitle) "PGN %s"
foreach f {font_Regular font_Bold font_Italic font_BoldItalic font_Small} {
    font create $f -family Courier -size 10
}
foreach i {tablebase eval lichess chesscom tree explorer} {
    image create photo ::icon::tb_web_$i -width 8 -height 8
}
proc strIsPrefix {prefix str} { return [string equal -length [string length $prefix] $prefix $str] }
proc tr {tag args} { return $tag }
proc setMenu {args} {}
proc setTitle {args} {}
proc translateMenuLabels {args} {}
proc RegisterDropEvents {args} {}
proc busyCursor {args} {}
proc unbusyCursor {args} {}
proc bindMouseWheel {args} {}
proc ttk_text {w args} { text $w {*}$args }
proc autoscrollBars {bars frame w} { grid $w -in $frame -sticky news
    grid rowconfigure $frame 0 -weight 1; grid columnconfigure $frame 0 -weight 1 }
namespace eval ::utils::tooltip {}
proc ::utils::tooltip::Set {args} {}
namespace eval ::win {}
proc ::win::createWindow {w title} { toplevel $w; wm geometry $w 400x500; return 1 }
namespace eval ::keyboard {}
proc ::keyboard::bindGameClipboard {w} {}
namespace eval ::lichess_tournament {}
proc ::lichess_tournament::stopGamePolling {} {}
proc ::lichess_tournament::onGameOpened {} {}

# A game of numbered moves, some with a comment that takes several lines.
set ::numMoves 400
set ::here 0
proc sc_game {cmd args} {
    if {$cmd ne "pgn"} { return 1 }
    set pgn "<h1>Header</h1><br>"
    for {set i 1} {$i <= $::numMoves} {incr i} {
        append pgn "<m_$i>$i.Nf3</m> "
        if {$i % 25 == 0} { append pgn "<c_$i>[string repeat {a long comment } 20]</c> " }
    }
    return $pgn
}
proc sc_pos {cmd args} { return $::here }
proc sc_move {cmd args} { set ::here [lindex $args 0] }
proc updateBoard {args} { ::pgn::update_current_move }
set ::commentOn {}
proc ::makeCommentWin {args} { lappend ::commentOn $::here }

source [file join $root tcl htext.tcl]
source [file join $root tcl windows pgn.tcl]
proc ::pgn::CheckRepetition {args} {}

# ---------------------------------------------------------------- helpers --
set t .pgnWin.text
proc wait {ms} { after $ms {set ::waited 1}; vwait ::waited; update }
# Pixels between the middle of the current move's line and that of the window
proc offCentre {} {
    set line [$::t dlineinfo Current.first]
    if {$line eq ""} { return "out of sight" }
    return [expr {[lindex $line 1] + [lindex $line 3] / 2 - [winfo height $::t] / 2}]
}
# Tk reports the view each time it has painted a different one
set ::painted {}
proc view {args} { lappend ::painted [$::t index @0,0] }
proc step {to} {
    set ::painted {}
    set ::here $to
    ::pgn::update_current_move
    update
}
proc click {x y} {
    event generate $::t <Motion> -x $x -y $y
    event generate $::t <ButtonPress-1> -x $x -y $y
    event generate $::t <ButtonRelease-1> -x $x -y $y
    update
}

set ::pgn::keepMoveCentred 1
::pgn::OpenClose
update
wait 200
$t configure -yscrollcommand view
wait 50

# ------------------------------------------------------------------ steps --
puts "steps"
step 200
checkEq "a jump puts the move in the middle" [offCentre] 0
checkEq "and paints once" [llength $::painted] 1

foreach {label dir} {forward 1 back -1} {
    set wrong {}
    set repainted {}
    for {set i 0} {$i < 60} {incr i} {
        set lineBefore [$t index "Current.first display linestart"]
        step [expr {$::here + $dir}]
        if {[offCentre] ne "0"} { lappend wrong "$::here:[offCentre]" }
        set same [expr {[$t index "Current.first display linestart"] eq $lineBefore}]
        if {[llength $::painted] != !$same} { lappend repainted "$::here:$::painted" }
    }
    checkEq "stepping $label keeps every move in the middle" $wrong {}
    checkEq "painting once for a new line, never on the same one" $repainted {}
}

step 1
checkEq "the first move shows the top of the text" [$t index @0,0] 1.0
step $::numMoves
checkEq "the last move shows the foot of the text" [lindex [$t yview] 1] 1.0

# ---------------------------------------------------------- redraw, resize --
puts "\nredraw and resize"
step 210
set top [$t index @0,0]
set ::painted {}
::pgn::Refresh 1
wait 100
checkEq "a redraw paints no other part of the text" [lsort -unique $::painted] $top
checkEq "and leaves the move in the middle" [offCentre] 0
wm geometry .pgnWin 300x350
wait 100
checkEq "a smaller window centres the move again" [offCentre] 0
wm geometry .pgnWin 400x500
wait 100
checkEq "and so does a larger one" [offCentre] 0

# ------------------------------------------------------------------ click --
puts "\nclick"
step 210
set clicked 222
lassign [$t bbox m_$clicked.first+1c] x y
incr x 2; incr y 2
set top [$t index @0,0]
click $x $y
checkEq "a click goes to the move" $::here $clicked
checkEq "without moving the text under the pointer" [$t index @0,0] $top
click $x $y
checkEq "so a double click opens that move's comment" $::commentOn $clicked
wait 700
checkEq "and then the move goes to the middle" [offCentre] 0
$t yview scroll 5 units
update
set top [$t index @0,0]
# past the end of a line there is no move to go to
click [expr {[winfo width $t] - 3}] 3
wait 700
checkEq "a click that changes no move does not bring the view back" \
    [list $::here [$t index @0,0]] [list $clicked $top]

# ------------------------------------------------------------------- keys --
# Only the text sees the keys here: the game stays on its move, as it does at
# the end of a variation. Tk's cursor in the text is on the header.
puts "\nkeys that cannot move in the game"
proc pressAll {} {
    set moved {}
    set top [$::t index @0,0]
    foreach key {Left Right Up Down Home End} {
        $::t mark set insert 1.0
        update
        set ::painted {}
        event generate $::t <$key>
        update
        if {[$::t index @0,0] ne $top || [llength $::painted]} { lappend moved $key }
    }
    return $moved
}
focus -force $t
update
step 210
checkEq "the current move stays in the middle" [pressAll] {}

# ------------------------------------------------------------- option off --
puts "\noption off"
step 210
set ::pgn::keepMoveCentred 0
set top [$t index @0,0]
step 212
checkEq "a move in sight does not scroll the text" [$t index @0,0] $top
step 350
check "a move out of sight is brought into it" [expr {[offCentre] ne "out of sight"}]
checkEq "a key that cannot move in the game does not scroll it either" [pressAll] {}
wm geometry .pgnWin 400x450
wait 100
check "a resize does not centre" [expr {[offCentre] ne "0"}]

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
