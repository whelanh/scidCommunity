#!/usr/bin/env wish
# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# menu_help_popup_tk.tcl -- the hovered menu item's help text in a popup beside
# the open menu, and never in the board's info bar.
#
#   xvfb-run -a wish tests/tcl/menu_help_popup_tk.tcl
#
# The popup follows the highlighted entry at once (no timer), moves with the
# row, and hides on MenuSelect none, <<MenuUnpost>>, closing the menu, and any
# entry with no help text. The board's info bar keeps the current-move comment.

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
proc popupState {} {
    if {![winfo exists .__menuHelp__]} { return "absent" }
    return [wm state .__menuHelp__]
}
proc popupXY {} {
    if {![regexp {^[0-9]+x[0-9]+\+(-?[0-9]+)\+(-?[0-9]+)$} \
            [wm geometry .__menuHelp__] -> x y]} {
        return {? ?}
    }
    return [list $x $y]
}

set root [file normalize [file join [file dirname [info script]] .. ..]]

# Stubs for the application context menus.tcl is sourced in.
set ::macOS 0
set ::language E
set ::languages {E}
set ::langName(E) English
set ::langUnderline(E) 0
proc tr {tag args} { return $tag }
proc updateMenuStates args {}
namespace eval ::enginecfg {
    proc keyLabel args { return "" }
    proc shortcutEngine args { return "" }
}
set ::helpMessage(E,One)   "Help for the first entry"
set ::helpMessage(E,Two)   "Help for the second entry"
set ::helpMessage(E,Three) "Open an existing Scid database"

# Count every status bar repaint the hover handler might ask for.
set ::statusBarCalls 0
proc updateStatusBar {} { incr ::statusBarCalls }

source [file join $root tcl menu_help.tcl]
source [file join $root tcl menus.tcl]

# The real translateMenuLabels, on entries that carry help and one that does
# not, plus a submenu reached by the recursion.
menu .tmenu -tearoff 0
.tmenu add command -label One
.tmenu add command -label Two
.tmenu add separator
.tmenu add command -label NoHelp
menu .tmenu.sub -tearoff 0
.tmenu.sub add command -label Three
.tmenu add cascade -label Sub -menu .tmenu.sub
translateMenuLabels .tmenu

check "translateMenuLabels installs the hover handler" \
    [string match "*::menuHelp::select*" [bind .tmenu <<MenuSelect>>]] \
    [bind .tmenu <<MenuSelect>>]
check "and the close handler on <<MenuUnpost>>" \
    [string match "*::menuHelp::hide*" [bind .tmenu <<MenuUnpost>>]] \
    [bind .tmenu <<MenuUnpost>>]
check "the submenu gets the handlers by recursion" \
    [expr {[string match "*::menuHelp::select*" [bind .tmenu.sub <<MenuSelect>>]]}] \
    [bind .tmenu.sub <<MenuSelect>>]

puts "\nthe hovered entry shows its help immediately, beside the menu"

.tmenu post 200 150
update
.tmenu activate 0
event generate .tmenu <<MenuSelect>>

# Nothing called update, no timer ran: the handler did the work itself.
checkEq "the popup is shown at once, without an update" [popupState] "normal"
checkEq "with the entry's plain help text" \
    [.__menuHelp__.f.label cget -text] "Help for the first entry"
check "no \[Help\]: prefix" \
    [expr {![string match {*\[Help\]*} [.__menuHelp__.f.label cget -text]]}]
update
checkEq "and the menu stays posted" [expr {[winfo ismapped .tmenu]}] 1
set id1 [winfo id .__menuHelp__]

set menuX [winfo rootx .tmenu]
set menuW [winfo width .tmenu]
set row0 [expr {[winfo rooty .tmenu] + [.tmenu yposition 0]}]
lassign [popupXY] x1 y1
checkEq "the popup sits beside the menu's right edge" $x1 \
    [expr {$menuX + $menuW + $::menuHelp::gap}]
checkEq "aligned with the first row" $y1 $row0

puts "\nmoving the highlight updates the text and the row"

.tmenu activate 1
event generate .tmenu <<MenuSelect>>
checkEq "the text follows the highlight" \
    [.__menuHelp__.f.label cget -text] "Help for the second entry"
lassign [popupXY] x2 y2
set row1 [expr {[winfo rooty .tmenu] + [.tmenu yposition 1]}]
checkEq "the box moves to the second row's height" $y2 $row1
check "the row heights differ" [expr {$y2 != $y1}] "y1=$y1 y2=$y2"
checkEq "beside the menu edge still" $x2 \
    [expr {$menuX + $menuW + $::menuHelp::gap}]
checkEq "one persistent window, not recreated per row" \
    [winfo id .__menuHelp__] $id1

puts "\nno help, no active entry and closing all hide it"

# An entry without help text hides the box rather than showing it empty.
.tmenu activate 3
event generate .tmenu <<MenuSelect>>
checkEq "an entry with no help text hides the popup" [popupState] "withdrawn"

# From a shown state straight to an entry with no help.
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
checkEq "shown again first" [popupState] "normal"
.tmenu activate 3
event generate .tmenu <<MenuSelect>>
checkEq "then hidden by the help-less entry" [popupState] "withdrawn"

# MenuSelect with active none.
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
.tmenu activate none
event generate .tmenu <<MenuSelect>>
checkEq "MenuSelect none hides the popup" [popupState] "withdrawn"

# <<MenuUnpost>> (Tk 9 / generated by the test; Tk 8.6 unmaps instead).
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
event generate .tmenu <<MenuUnpost>>
checkEq "<<MenuUnpost>> hides the popup" [popupState] "withdrawn"

# Closing the posted menu unmaps it and hides the popup too.
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
checkEq "shown before the menu closes" [popupState] "normal"
.tmenu unpost
update
checkEq "closing the menu hides the popup" [popupState] "withdrawn"

puts "\nswitching menus and the screen edge"

# Highlighting a submenu moves the box beside the submenu.
.tmenu post 200 150
update
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
.tmenu.sub post 330 230
update
.tmenu.sub activate 0
event generate .tmenu.sub <<MenuSelect>>
checkEq "the submenu's help replaces the parent's" \
    [.__menuHelp__.f.label cget -text] "Open an existing Scid database"
lassign [popupXY] x3 y3
checkEq "the box sits beside the submenu" $x3 \
    [expr {[winfo rootx .tmenu.sub] + [winfo width .tmenu.sub] + $::menuHelp::gap}]
.tmenu.sub unpost
.tmenu unpost
update

# A menu hugging the right edge flips the box to its left.
set sw [winfo screenwidth .]
.tmenu post [expr {$sw - $menuW - 4}] 150
update
.tmenu activate 1
event generate .tmenu <<MenuSelect>>
update
lassign [popupXY] x4 y4
set reqw [winfo reqwidth .__menuHelp__]
check "at the right edge the box flips to the left of the menu" \
    [expr {$x4 < [winfo rootx .tmenu]}] \
    "popup x=$x4 menu x=[winfo rootx .tmenu]"
check "and stays on screen" [expr {$x4 >= 0 && $x4 + $reqw <= $sw}] \
    "x=$x4 w=$reqw screen=$sw"
.tmenu unpost
update

puts "\nwin32 placement: beside the native menu rect, flip on the screen edge"

# Fake native menu rects: the Windows arithmetic pinned on any platform.
# placeXY rect px py reqw reqh screenw screenh -> {x y}
set gap $::menuHelp::gap

# A menubar dropdown at {800 300 960 600}; the pointer is on a row at y=450.
lassign [::menuHelp::placeXY {800 300 960 600} 900 450 120 80 1920 1080] px1 py1
checkEq "the box sits just right of the menu rect" $px1 [expr {960 + $gap}]
checkEq "and is centred on the hovered row" $py1 [expr {450 - 40}]

# Near the right screen edge it flips to the left of the menu instead.
lassign [::menuHelp::placeXY {800 300 960 600} 900 450 120 80 1000 1080] px2 py2
checkEq "at the right edge it flips to the menu's left" $px2 \
    [expr {800 - 120 - $gap}]
checkEq "the vertical position is unchanged by the flip" $py2 $py1

# Flip threshold boundary: fits exactly when right+gap+reqw == screenw.
lassign [::menuHelp::placeXY {800 300 960 600} 900 450 120 80 1084 1080] px3 py3
checkEq "the box stays right when it fits exactly" $px3 [expr {960 + $gap}]
lassign [::menuHelp::placeXY {800 300 960 600} 900 450 120 80 1083 1080] px4 py4
checkEq "one pixel narrower flips it left" $px4 [expr {800 - 120 - $gap}]

# An open submenu is its own rect: the box sits beside the submenu, not the parent.
lassign [::menuHelp::placeXY {400 200 560 500} 520 260 120 80 1920 1080] px5 py5
checkEq "beside an open submenu's rect" $px5 [expr {560 + $gap}]

# Vertical clamp to the menu's span: near the top row the box cannot rise
# above the menu's top; near the bottom row it cannot fall below its bottom.
lassign [::menuHelp::placeXY {800 300 960 600} 900 310 120 80 1920 1080] px6 py6
checkEq "near the top row the box stops at the rect's top" $py6 300
lassign [::menuHelp::placeXY {800 300 960 600} 900 590 120 80 1920 1080] px7 py7
checkEq "near the bottom row it stops at the rect's bottom" $py7 520

# A menu shorter than the box keeps the box's top at the menu's top.
lassign [::menuHelp::placeXY {800 300 960 360} 900 330 120 80 1920 1080] px8 py8
checkEq "a rect shorter than the box still starts at the rect's top" $py8 300

# The flipped position is clamped into the screen when even the left side
# cannot hold the box.
lassign [::menuHelp::placeXY {700 300 900 600} 850 450 800 80 1000 1080] px9 py9
checkEq "a flip that would leave the left edge is clamped to 0" $px9 0

# No rect (command absent or the menu just closed): pointer-offset fallback.
lassign [::menuHelp::placeXY "" 500 400 120 80 1920 1080] px10 py10
checkEq "without a rect the box offsets right of the pointer" $px10 \
    [expr {500 + $::menuHelp::pointerDx}]
checkEq "and below the pointer" $py10 [expr {400 + $::menuHelp::pointerDy}]

# The fallback keeps today's flip at the screen edges too.
lassign [::menuHelp::placeXY "" 1900 1050 120 80 1920 1080] px11 py11
checkEq "the fallback flips left near the right edge" $px11 \
    [expr {1900 - 120 - 8}]
checkEq "the fallback flips up near the bottom edge" $py11 \
    [expr {1050 - 80 - 8}]

puts "\nno menuHelpMessage writer, and the info bar keeps the comment"

check "the hover handler never called updateStatusBar" \
    [expr {$::statusBarCalls == 0}] "calls=$::statusBarCalls"
check "the menuHelpMessage global is gone" \
    [expr {![info exists ::menuHelpMessage]}]
set ::menuHelpMessage "stale hover text"
.tmenu post 200 150
update
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
checkEq "a set menuHelpMessage does not change the popup text" \
    [.__menuHelp__.f.label cget -text] "Help for the first entry"
checkEq "and still nothing repainted the status bar" \
    [expr {$::statusBarCalls}] 0
.tmenu unpost
update

# Now the real updateStatusBar from main.tcl: the current-move comment is what
# the info bar shows, menuHelpMessage or not.
set tmp [file join [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) : "/tmp"}] \
             "menu-help-tk-[pid]-[clock milliseconds]"]
file mkdir $tmp
set ::scidDataDir $tmp
set ::scidUserDir $tmp
set ::scidConfigDir $tmp
set ::scidShareDir $tmp
frame .main
frame .main.board
namespace eval ::pgn {
    proc hideStaleRepetitionNotice {} {}
    proc currentRepetitionCount {} { return 0 }
    proc repetitionMessage args { return "" }
}
namespace eval ::board {
    variable alerts {}
    proc setInfoAlert {args} { lappend ::board::alerts $args }
    proc setInfo {args} {}
    proc addInfo {args} {}
    proc updateEvalBar {args} {}
    proc evalBarScoreFromComment {comment} { return {"" ""} }
}
namespace eval ::gameclock {
    proc isRunning {} { return 1 }
}
proc sc_pos {what} {
    switch -- $what {
        side        { return white }
        getComment  { return "A fine comment" }
        getPrevComment { return {} }
        moveNumber  { return 1 }
    }
    return ""
}
proc sc_game {what args} {
    if {$what eq "info"} {
        switch -- [lindex $args 0] {
            previousMoveNT { return e4 }
            ECO { return "" }
            date { return "2026.12.16" }
            event { return "Test" }
        }
        return ""
    }
    return ""
}
proc sc_var {what} { return 0 }
array set ::gamePlayers {clockW {} clockB {} movetime {} photoW {} photoB {}}

source [file join $root tcl main.tcl]

check "updateStatusBar has no menuHelpMessage early return" \
    [expr {[string first menuHelpMessage [info body updateStatusBar]] == -1}]

set ::board::alerts {}
updateStatusBar
set alert [lindex $::board::alerts end]
check "the info bar gets the current-move comment" \
    [expr {[lsearch -exact $alert "A fine comment"] >= 0}] $alert
set commentArgs $alert

# Same call with the popup on screen and a stale menuHelpMessage set.
set ::board::alerts {}
.tmenu post 200 150
update
.tmenu activate 1
event generate .tmenu <<MenuSelect>>
checkEq "the popup is showing meanwhile" [popupState] "normal"
set ::menuHelpMessage "Hover text that must not reach the bar"
updateStatusBar
set alert [lindex $::board::alerts end]
checkEq "the comment is unchanged while the popup shows" $alert $commentArgs
set joined [join $alert " "]
check "no \[Help\]: text in the info bar" \
    [expr {![string match {*\[Help\]*} $joined]}]
check "no hover text in the info bar" \
    [expr {![string match "*Hover text that must not reach the bar*" $joined]}]
.tmenu unpost
update
unset ::menuHelpMessage

file delete -force $tmp

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
