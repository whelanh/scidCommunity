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
# it. Either way the cursor lands in the comment text, and the key never
# closes the window. Typing Ctrl+E inside the comment changes nothing, not even
# the cursor position. Esc in the comment stores it and gives the focus back to
# the widget that had it, so the arrow keys move through the game again. The
# Windows menu entry still opens and closes the window.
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
proc press {w key} {
    event generate $w <KeyPress> -keysym $key -state 0x4
    settle
}
proc pressPlain {w key} {
    event generate $w <KeyPress> -keysym $key
    settle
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

::win::closeWindow .commentWin
settle

# -------------------------------------------------------------- undocked --
puts "\nundocked: Ctrl+E opens the window and focuses the comment"

set ::windowsDock 0
focusOn .main.board
press .main.board e
checkEq "the window is open" [winfo exists .commentWin] 1
checkEq "it is a window of its own" [winfo toplevel .commentWin] .commentWin
checkEq "the comment text has the focus" [focus] $txt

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

puts "\nundocked: the menu entry still closes it"

::makeCommentWin toggle
settle
checkEq "the menu entry closes the window" [winfo exists .commentWin] 0

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
