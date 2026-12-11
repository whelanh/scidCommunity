#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# comment_focus_tk.tcl -- Ctrl+E goes to the comment, Esc comes back.
#
#   xvfb-run -a wish tests/tcl/comment_focus_tk.tcl
#
# Ctrl+E opens the Comment Editor when it is closed and, when it is open but
# hidden (a docked tab not shown, an undocked window behind another), shows
# it. Either way the cursor lands at the end of the comment text with the old
# comment selected, so typing replaces it and Right appends; the key never
# closes the window. Typing Ctrl+E inside the comment changes nothing, not even
# the cursor position. Esc in the comment stores it and gives the focus back to
# the widget that had it, so the arrow keys move through the game again. The
# Windows menu entry still opens and closes the window. A double click on a
# move in the PGN window goes to the move and then to its comment, as Ctrl+E.
#
# The real docking code (tcl/utils/win.tcl), the real key bindings
# (tcl/keyboard.tcl) and the real comment window (tcl/windows/comment.tcl) are
# used; the game (sc_pos) and the rest of the application are stubbed.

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

set root [file normalize [file join [file dirname [info script]] .. ..]]

# ------------------------------------------------------------------ stubs --
proc tr {tag args} { return $tag }
set ::MB2 2
set ::MB3 3
image create photo tb_close -width 8 -height 8
foreach f {font_Regular font_Bold font_Italic font_BoldItalic font_Small} {
    font create $f
}
proc autoscrollText {bars frame widget style} {
    ttk::frame $frame
    text $widget -state disabled
    pack $widget -fill both -expand 1
}
namespace eval ::utils::tooltip {}
proc ::utils::tooltip::Set {args} {}
proc undoFeature {args} {}
proc ::addNag {args} {}
namespace eval ::enginecfg {}
proc ::enginecfg::keySequence {id} { return "" }
namespace eval ::notify {}
set ::notified 0
proc ::notify::PosChanged {args} { incr ::notified }

set ::stubComment ""
proc sc_pos {cmd args} {
    switch -- $cmd {
        getComment { return $::stubComment }
        setComment { set ::stubComment [lindex $args 0] }
        getNags    { return 0 }
        isAt       { return 0 }
        side       { return white }
        default    { return "" }
    }
}

source [file join $root tcl utils win.tcl]
source [file join $root tcl windows comment.tcl]
source [file join $root tcl keyboard.tcl]

# A background error would open Tk's modal dialog and hang the run.
proc bgerror {msg} {
    incr ::fails
    puts "  FAIL background error: $msg"
}

# The main window as the application builds it: two notebooks in a paned
# window, the board in the first, the other windows in the second (the PGN
# window stands in for them). The board frame has "." in its bind tags, like
# every docked widget, so the main window's shortcuts reach it.
wm geometry . 800x600
ttk::panedwindow .pw -orient horizontal
pack .pw -fill both -expand 1
foreach nb {.pw.tb1 .pw.tb2} {
    ::docking::create_notebook_ $nb
    ::docking::insert_notebook_ .pw end $nb
}
frame .main -width 300 -height 300
::docking::insert_tab .main .pw.tb1 end [list -text Board]
frame .main.board -width 200 -height 200 -takefocus 1
pack .main.board
frame .pgnWin -width 300 -height 300
::docking::insert_tab .pgnWin .pw.tb2 end [list -text PGN]
# The comment window docks next to the PGN window.
lappend ::docking::prev_nb [list .pw.tb2 .commentWin]
keyboardShortcuts .
update

set txt .commentWin.cf.txtframe.text

proc settle {} { update; update idletasks; update }

# Xvfb has no window manager, and a window that has just been mapped is not
# viewable at once: `focus` answers with nothing until it is, and the checks
# below read the focus straight after an event. Wait for it, briefly and
# bounded, so a run on a slower machine reads the same as one on a fast one and
# a real difference still fails.
proc waitFocus {{want ""} {tries 100}} {
    for {set i 0} {$i < $tries} {incr i} {
        if {[focus] ne "" && ($want eq "" || [focus] eq $want)} { return 1 }
        after 10; update
    }
    return 0
}
proc press {w key} {
    event generate $w <KeyPress> -keysym $key -state 0x4
    settle
}
proc pressPlain {w key} {
    event generate $w <KeyPress> -keysym $key
    settle
}
proc selected {} {
    if {[$::txt tag ranges sel] eq ""} { return "" }
    return [$::txt get sel.first sel.last]
}
proc focusOn {w} {
    focus -force $w
    settle
}

# ---------------------------------------------------------------- docked --
puts "\ndocked: Ctrl+E opens the window and focuses the comment"

set ::windowsDock 1
focusOn .main.board
press .main.board e
checkEq "the window is open" [winfo exists .commentWin] 1
checkEq "the menu's check mark follows" $::windows::commenteditor::isOpen 1
checkEq "the comment text has the focus" [focus] $txt
checkEq "it is docked" [lindex [::win::isDocked .commentWin] 0] .pw.tb2

puts "\ndocked: Ctrl+E on a hidden tab shows it instead of closing it"

.pw.tb2 select .pgnWin
focusOn .main.board
check "the comment tab is hidden" [expr {![winfo viewable $txt]}]
press .main.board e
checkEq "the window is still open" [winfo exists .commentWin] 1
checkEq "its tab is shown" [.pw.tb2 select] .commentWin
checkEq "the comment text has the focus" [focus] $txt

puts "\ndocked: Ctrl+E while typing changes nothing"

$txt insert end "first line\nsecond"
$txt mark set insert 1.3
set before [$txt get 1.0 end-1c]
press $txt e
checkEq "the cursor did not move" [$txt index insert] 1.3
checkEq "the text did not change" [$txt get 1.0 end-1c] $before
checkEq "the window is still open" [winfo exists .commentWin] 1
checkEq "the comment keeps the focus" [focus] $txt

puts "\ndocked: Esc stores the comment and gives the focus back"

set ::notified 0
pressPlain $txt Escape
checkEq "the comment is stored" $::stubComment "first line\nsecond"
check "the other windows are told" [expr {$::notified > 0}] "notified $::notified"
checkEq "the window stays open" [winfo exists .commentWin] 1
checkEq "the board has the focus back" [focus] .main.board

puts "\nthe Windows menu entry still toggles"

::makeCommentWin toggle
settle
checkEq "the menu entry closes the window" [winfo exists .commentWin] 0
checkEq "the menu's check mark follows" $::windows::commenteditor::isOpen 0
::makeCommentWin toggle
settle
checkEq "and opens it again" [winfo exists .commentWin] 1

puts "\nEsc shows again the tab the comment covered"

# The PGN window shares the comment's notebook, as in the default layout.
.pgnWin configure -takefocus 1
.pw.tb2 select .pgnWin
focusOn .pgnWin
press .pgnWin e
checkEq "the comment tab covers the PGN window" [.pw.tb2 select] .commentWin
checkEq "the comment text has the focus" [focus] $txt
pressPlain $txt Escape
checkEq "the PGN window's tab is shown again" [.pw.tb2 select] .pgnWin
checkEq "and it has the focus back" [focus] .pgnWin
checkEq "the window stays open" [winfo exists .commentWin] 1

puts "\nEsc falls back to the board when the old widget is gone"

frame .main.other -takefocus 1
pack .main.other
focusOn .main.other
press .main.other e
checkEq "the comment text has the focus" [focus] $txt
destroy .main.other
pressPlain $txt Escape
checkEq "the board gets the focus" [focus] .main
checkEq "the window stays open" [winfo exists .commentWin] 1

puts "\nCtrl+E selects an old comment: typing replaces it, Right appends"

focusOn .main.board
press .main.board e
checkEq "the whole comment is selected" [selected] "first line\nsecond"
checkEq "the cursor is at its end" [$txt index insert] [$txt index end-1c]
pressPlain $txt x
checkEq "typing replaces it" [$txt get 1.0 end-1c] x
checkEq "the typed text starts where the selection did" $::windows::commenteditor::typingStart_ 1.0
pressPlain $txt Escape
checkEq "the new comment is stored" $::stubComment x
press .main.board e
pressPlain $txt Right
checkEq "Right drops the selection" [$txt tag ranges sel] ""
pressPlain $txt y
checkEq "and typing appends" [$txt get 1.0 end-1c] xy
pressPlain $txt Escape

::win::closeWindow .commentWin
settle

# -------------------------------------------------------------- undocked --
puts "\nundocked: Ctrl+E opens the window and focuses the comment"

set ::windowsDock 0
focusOn .main.board
press .main.board e
checkEq "the window is open" [winfo exists .commentWin] 1
checkEq "it is a window of its own" [winfo toplevel .commentWin] .commentWin
# CI's bare Xvfb has no window manager, which is what gives a new toplevel the
# X focus: [focus] then stays on the board. -lastfor is the widget the window
# takes the focus to, with or without a window manager.
checkEq "the comment text has the focus" [focus -lastfor .commentWin] $txt
checkEq "the comment it opens with is selected" [selected] xy

puts "\nundocked: Ctrl+E on a window behind the main one keeps it open"

lower .commentWin
focusOn .main.board
press .main.board e
checkEq "the window is still open" [winfo exists .commentWin] 1
checkEq "the comment text has the focus" [focus] $txt

puts "\nundocked: Ctrl+E while typing changes nothing"

$txt delete 1.0 end
$txt insert end "abc def"
$txt mark set insert 1.2
press $txt e
checkEq "the cursor did not move" [$txt index insert] 1.2
checkEq "the window is still open" [winfo exists .commentWin] 1

puts "\nundocked: Esc stores the comment and gives the focus back"

pressPlain $txt Escape
checkEq "the comment is stored" $::stubComment "abc def"
checkEq "the window stays open" [winfo exists .commentWin] 1
checkEq "the board has the focus back" [focus] .main.board

puts "\nundocked: Esc raises a game window the editor covers"

# The board is mapped, so it counts as viewable although the editor may sit on
# top of it: Esc must still raise it, not only move the focus.
set ::raised {}
rename ::win::makeVisible ::win::makeVisible_orig
proc ::win::makeVisible {wnd} { lappend ::raised $wnd; ::win::makeVisible_orig $wnd }
focusOn .main.board
press .main.board e
check "the board is viewable" [winfo viewable .main.board]
set ::raised {}
pressPlain $txt Escape
check "the board is raised although viewable" [expr {[lsearch $::raised .main.board] >= 0}] $::raised
rename ::win::makeVisible ""
rename ::win::makeVisible_orig ::win::makeVisible

puts "\nundocked: the menu entry still closes it"

::makeCommentWin toggle
settle
checkEq "the menu entry closes the window" [winfo exists .commentWin] 0

# ---------------------------------------------------------- double-click --
# The PGN window's text as pgn.tcl builds it, filled by the real htext.tcl:
# a main-line move and a move inside a variation.
puts "\ndouble-click on a move goes to the move and to its comment"

proc strIsPrefix {prefix str} { return [string equal -length [string length $prefix] $prefix $str] }
set ::pgnMoves {}
proc sc_move {cmd args} { if {$cmd eq "pgn"} { lappend ::pgnMoves [lindex $args 0] } }
proc updateBoard {args} {}
namespace eval ::pgn {}
proc ::pgn::CheckRepetition {} {}
proc ::pgn::ShowBoard {args} {}
proc ::pgn::HideBoard {} {}
set ::pgnContextMenus 0
proc ::pgn::contextMenu {args} { incr ::pgnContextMenus }
source [file join $root tcl htext.tcl]

set ::windowsDock 1
.pw.tb2 select .pgnWin
text .pgnWin.text -width 40 -height 5 -takefocus 1
pack .pgnWin.text -fill both -expand 1
# The app's own line, from tcl/windows/pgn.tcl:193 - the fixture has to write it
# because it does not source the whole PGN window. Not -force: what is under test
# is that a click puts the keyboard here, and forcing it would test the fixture.
bind .pgnWin.text <ButtonPress-1> "focus %W"
bind .pgnWin.text <ButtonPress-$::MB3> "::pgn::contextMenu .pgnWin.text %X %Y"
::htext::display .pgnWin.text "<m_2>1.e4</m> <var>( <m_5>1.d4</m> )</var> <m_3>e5</m>"
settle

proc tagXY {tag} {
    set i [lindex [.pgnWin.text tag ranges $tag] 0]
    lassign [.pgnWin.text bbox "$i + 1c"] x y
    return [list [expr {$x + 1}] [expr {$y + 2}]]
}
proc click {tag {button 1}} {
    lassign [tagXY $tag] x y
    event generate .pgnWin.text <Motion> -x $x -y $y
    event generate .pgnWin.text <ButtonPress-$button> -x $x -y $y
    event generate .pgnWin.text <ButtonRelease-$button> -x $x -y $y
}
proc doubleClick {tag} {
    click $tag
    click $tag
    settle
}

# The checks below are about what the window ASKS for, not about what the display
# grants: [focus] answers with nothing while a window the display has not drawn
# cannot hold it, so a headless run reported six behaviours gone wrong when the
# request was made correctly every time. `focus` is wrapped - the app's bindings
# run unchanged - and the wrapper records the widget it was asked to focus.
rename focus ::tk::focus
set ::focusAsked ""
proc focus {args} {
    set w [lindex $args end]
    if {$w ne "" && [string index $w 0] eq "."} { set ::focusAsked $w }
    return [::tk::focus {*}$args]
}

# Bound, so a late request is waited for rather than raced.
proc waitAsked {want {tries 100}} {
    for {set i 0} {$i < $tries} {incr i} {
        if {$::focusAsked eq $want} { return 1 }
        after 10; update
    }
    return 0
}
checkEq "the comment window is closed" [winfo exists .commentWin] 0
set ::pgnMoves {}
click m_3
settle
checkEq "a single click goes to the move" [lindex $::pgnMoves end] 3
checkEq "and does not open the comment" [winfo exists .commentWin] 0
check "the click asks the PGN text for the focus" [waitAsked .pgnWin.text] 1
checkEq "the PGN text has the focus" $::focusAsked .pgnWin.text

set ::pgnMoves {}
click m_3 3
settle
checkEq "a right click goes to the move" [lindex $::pgnMoves end] 3
checkEq "and opens the context menu" $::pgnContextMenus 1
checkEq "but not the comment" [winfo exists .commentWin] 0

set ::pgnMoves {}
doubleClick m_2
checkEq "a double click goes to the move" [lsort -unique $::pgnMoves] 2
checkEq "and opens the comment window" [winfo exists .commentWin] 1
check "the double click asks the comment for the focus" [waitAsked $txt] 1
checkEq "the comment text has the focus" $::focusAsked $txt
pressPlain $txt Escape
waitAsked .pgnWin.text
checkEq "Esc gives the focus back to the PGN text" $::focusAsked .pgnWin.text
checkEq "whose tab is shown again" [.pw.tb2 select] .pgnWin

set ::pgnMoves {}
click m_5
settle
checkEq "a single click on a variation move goes to it" [lindex $::pgnMoves end] 5
check "the variation click asks the PGN text for the focus" [waitAsked .pgnWin.text] 1
checkEq "and leaves the focus in the PGN text" $::focusAsked .pgnWin.text
doubleClick m_5
checkEq "a double click on a variation move goes to it" [lsort -unique $::pgnMoves] 5
checkEq "shows the comment again" [.pw.tb2 select] .commentWin
check "the variation double click asks the comment for the focus" [waitAsked $txt] 1
checkEq "with the focus in the comment text" $::focusAsked $txt
pressPlain $txt Escape

::win::closeWindow .commentWin
settle

puts "\nthe selection survives the position refresh"

# Another move's comment arrives after the editor selected the old one, and an
# imported comment that serializes differently ("&" vs "&amp;") is re-rendered
# by the refresh that follows a double click's second release.
foreach {label cmt} {{another move's comment} "other comment" {imported comment with &} "A & B"} {
    set ::stubComment "first"
    ::makeCommentWin
    settle
    focusOn $txt
    $txt tag add sel 1.0 end-1c
    set ::stubComment $cmt
    ::windows::commenteditor::Refresh
    settle
    checkEq "$label: the comment is shown" [$txt get 1.0 end-1c] $cmt
    checkEq "$label: and selected, so typing replaces it" [selected] $cmt
    checkEq "$label: with the cursor at its end" [$txt index insert] [$txt index end-1c]
}
::win::closeWindow .commentWin
settle

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
