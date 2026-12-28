# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# var_popup_tk.tcl -- the variation window opens once and closes on a choice.
#
#   xvfb-run -a wish tests/tcl/var_popup_tk.tcl
#
# With "show variation window" on, a step forward onto a move with variations
# opens .variations (showVars). Each wheel step on the board called
# ::move::Forward again, and showVars rebuilt the window while its own list had
# the focus, so the list became the focus to give back: choosing a move left the
# window open, and on X11 the focus was lost altogether. On Windows the window
# is built from an idle callback, so a fast wheel queued several rebuilds.
#
# On X11 the window also closed whenever it lost the focus, so under a window
# manager whose focus follows the mouse it vanished as the pointer left it.
#
# This runs the real showVars, main_mousewheelHandler, ::move::Forward and
# ::move::EnterVar against a stubbed game (one main move, two variations), on
# the X11 and on the Windows bindings.

package require Tk
# An error in a binding would otherwise open a modal dialog and stall the run.
proc bgerror {msg} { incr ::bgerrors; puts "  FAIL background error: $msg" }
set ::bgerrors 0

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
proc extractProc {src name} {
    set fh [open $src r]
    set lines [split [read $fh] "\n"]
    close $fh
    set text ""
    set found 0
    foreach line $lines {
        if {!$found} {
            if {[string match "proc $name *" [string trimleft $line]]} { set found 1 } else { continue }
        }
        append text $line "\n"
        if {[info complete $text]} { return $text }
    }
    error "cannot find proc $name in $src"
}
namespace eval ::move {}
foreach {file name} {main.tcl showVars main.tcl main_mousewheelHandler
                     main.tcl giveBackVarsFocus main.tcl placeVarsWindow
                     main.tcl trackVarsWindow
                     windows.tcl setWinLocation windows.tcl recordWinSize
                     windows.tcl isHyprlandSession
                     main.tcl closeVarsOnClick main.tcl closeVarsOnMove
                     main.tcl closeVarsWindow
                     move.tcl ::move::Forward move.tcl ::move::EnterVar} {
    eval [extractProc [file join $root tcl $file] $name]
}
# The click binding, which is not in a proc.
set fh [open [file join $root tcl main.tcl] r]
set clickBinding [lsearch -inline [split [read $fh] "\n"] {foreach button *closeVarsOnClick*}]
close $fh
eval $clickBinding

# ------------------------------------------------------------------- stubs --
# The position before 1.e4, with 1.d4 and 1.c4 as variations.
namespace eval ::notify {}
namespace eval ::utils::sound {}
namespace eval ::pgn {}
set ::ply 0
proc sc_pos {cmd args} { return 0 }
proc sc_var {cmd args} {
    switch -- $cmd {
        count { return [expr {$::ply == 0 ? 2 : 0}] }
        list { return {d4 c4} }
        moveInto { set ::cur "var[lindex $args 0]" }
        exit { set ::cur "" }
    }
}
proc sc_game {cmd what} { return [expr {$::ply == 0 ? "e4" : ""}] }
proc sc_move {cmd args} { set ::cur main }
proc getNextMoves {n} { return "" }
proc ::trans {m} { return $m }
proc ::move::drawVarArrows {} { return 0 }
proc ::move::Back {} { lappend ::entered back }
# A move is entered when the position changes; showVars only peeks into the
# lines to list their continuations.
proc ::notify::PosChanged {args} {
    # The real Windows is not X11, where closeVarsOnMove acts.
    if {!$::windowsOS} { closeVarsOnMove }
    lappend ::entered $::cur
    set ::ply 1
}
proc ::utils::sound::AnnounceForward {args} {}
proc undoFeature {action} { lappend ::undone $action }
proc ::pgn::CheckRepetition {} {}
set ::showVarPopup 1
set ::macOS 0
set ::gameInfo(hideNextMove) 0
set ::tr(empty) empty

frame .main
frame .main.board -width 200 -height 200 -takefocus 1
pack .main .main.board
wm geometry . +100+100
update

trace add execution showVars enter {apply {args { incr ::shown }}}
proc settle {} { update; after 50; update }
proc reset {} {
    destroy .variations
    unset -nocomplain ::varPopupPrevFocus
    set ::ply 0
    set ::shown 0
    set ::entered {}
    focus -force .main.board
    settle
}
proc giveBack {} { return $::varPopupPrevFocus }

foreach os {x11 windows} {
    set ::windowsOS [expr {$os eq "windows"}]
    puts "\n== $os bindings =="

    reset
    main_mousewheelHandler +1
    settle
    check "a wheel step opens the window" [winfo exists .variations]
    checkEq "  its list has the focus" [focus] .variations.lbVar
    main_mousewheelHandler +1
    main_mousewheelHandler +1
    settle
    checkEq "more wheel steps do not rebuild it" $::shown 1
    checkEq "  nor move" $::entered {}
    checkEq "  the focus to give back is the board" [giveBack] .main.board
    main_mousewheelHandler -1
    checkEq "the wheel still steps back" $::entered back
    check "  and closes the window, which listed the position left" [expr {![winfo exists .variations]}]
    checkEq "  giving the focus back to the board" [focus] .main.board
    main_mousewheelHandler +1
    settle
    check "  a wheel step forward opens it again" [winfo exists .variations]
    checkEq "  built anew" $::shown 2

    puts "-- a move chosen with the mouse"
    reset
    main_mousewheelHandler +1
    settle
    set lb .variations.lbVar
    lassign [$lb bbox 1] x y bw bh
    set x [expr {$x + 10}]
    set y [expr {$y + $bh / 2}]
    event generate $lb <ButtonPress-1> -x $x -y $y
    event generate $lb <ButtonRelease-1> -x $x -y $y
    settle
    checkEq "the chosen variation is entered" $::entered var0
    check "the window is gone" [expr {![winfo exists .variations]}]
    checkEq "the board has the focus back" [focus] .main.board

    puts "-- opened again while open (a queued rebuild)"
    reset
    ::move::Forward
    settle
    showVars
    settle
    checkEq "the focus to give back is still the board" [giveBack] .main.board
    # Without a window manager X gives the focus to nobody when the focused
    # window is destroyed, and a key event needs a focus to go to.
    focus -force .variations.lbVar
    event generate .variations.lbVar <Right>
    settle
    checkEq "Right enters the selected line" $::entered main
    check "the window is gone" [expr {![winfo exists .variations]}]
    checkEq "the board has the focus back" [focus] .main.board

    puts "-- keyboard"
    reset
    ::move::Forward
    settle
    event generate .variations.lbVar <Escape>
    settle
    check "Escape closes the window" [expr {![winfo exists .variations]}]
    checkEq "  without a move" $::entered {}
    checkEq "  and gives the focus back" [focus] .main.board
}

# The list has the keyboard, and the main window's keys do not reach it: this
# window ignored Ctrl+Z.
puts "\n== undo and redo while the window is open =="
foreach {key action} {z undo y redo} {
    reset
    showVars
    settle
    set ::undone {}
    event generate .variations.lbVar <Control-$key>
    settle
    checkEq "Ctrl+$key reaches the game" $::undone $action
    check "  and closes the window" [expr {![winfo exists .variations]}]
    checkEq "  the board has the keyboard again" [focus -lastfor .] .main.board
}

if {[tk windowingsystem] eq "x11"} {
    puts "\n== X11: the focus leaves the window =="
    set ::windowsOS 0
    entry .main.other
    pack .main.other
    reset
    ::move::Forward
    settle
    focus -force .main.other
    settle
    check "the window stays open without the focus" [winfo exists .variations]
    # A drag of the window, or a step of the wheel over it, is not a click
    # elsewhere either.
    event generate .main.board <ButtonPress-4>
    event generate .variations.lbVar <ButtonPress-3>
    settle
    check "  and after the wheel or a click in it" [winfo exists .variations]
    event generate .main.other <ButtonPress-1>
    settle
    check "a click in the main window closes it" [expr {![winfo exists .variations]}]
    checkEq "  without a move" $::entered {}

    reset
    ::move::Forward
    settle
    focus -force .main.board
    settle
    ::move::EnterVar 1
    settle
    check "a move made elsewhere closes it" [expr {![winfo exists .variations]}]
    set body [extractProc [file join $root tcl game.tcl] PosChanged]
    check "  because PosChanged calls closeVarsOnMove" [string match "*closeVarsOnMove*" $body]
}

if {[tk windowingsystem] eq "x11"} {
    puts "\n== X11: wheel steps while the pointer moves =="
    reset
    foreach step {1 2 3} {
        main_mousewheelHandler +1
        settle
        focus -force .main.board
        settle
    }
    checkEq "the window is built once, it does not flicker" $::shown 1
    check "  and is still open" [winfo exists .variations]
    main_mousewheelHandler -1
    checkEq "the wheel still steps back" $::entered back
    check "  and closes it" [expr {![winfo exists .variations]}]

    puts "\n== X11: the window it was opened from is closed =="
    reset
    toplevel .opener
    entry .opener.e
    pack .opener.e
    update
    focus -force .opener.e
    settle
    ::move::Forward
    settle
    checkEq "it was opened from there" [giveBack] .opener.e
    destroy .opener
    settle
    focus -force .variations.lbVar
    event generate .variations.lbVar <Return>
    settle
    checkEq "Return enters the line" $::entered main
    check "  and closes the window" [expr {![winfo exists .variations]}]
}

if {[tk windowingsystem] eq "x11"} {
    puts "\n== X11: opened by a mouse press =="
    # As the board's forward button does (::board::setButtonCmd).
    button .main.forward -text >
    bind .main.forward <ButtonPress-1> ::move::Forward
    pack .main.forward
    reset
    event generate .main.forward <ButtonPress-1>
    event generate .main.forward <ButtonRelease-1>
    settle
    check "the press that opens the window does not close it" [winfo exists .variations]

    puts "\n== X11: the position changes while the window has the focus =="
    checkEq "it has the focus" [focus] .variations.lbVar
    ::notify::PosChanged
    checkEq "the focus goes back to the board" [focus] .main.board
    check "  and the window is closed" [expr {![winfo exists .variations]}]
    reset
    ::move::Forward
    settle
    focus -force .main.other
    settle
    ::notify::PosChanged
    checkEq "a focus that is elsewhere is left there" [focus] .main.other
    reset
    ::move::Forward
    ::notify::PosChanged
    settle
    check "a queued window is not built after the change" [expr {$::shown == 0}]
}

puts "\n== Windows: Escape after the window it was opened from is closed =="
set ::windowsOS 1
reset
toplevel .opener
entry .opener.e
pack .opener.e
update
focus -force .opener.e
settle
::move::Forward
settle
destroy .opener
settle
focus -force .variations.lbVar
event generate .variations.lbVar <Escape>
settle
check "Escape closes the window" [expr {![winfo exists .variations]}]
checkEq "  without a move" $::entered {}

puts "\n== the window opens where it was moved =="
set ::windowsOS 0
# Open the window and wait until its moves are remembered (placeVarsWindow).
proc openTracked {} {
    reset
    ::move::Forward
    after 400 {set ::tracked 1}
    vwait ::tracked
    update
}
proc place {} { return "[winfo x .variations] [winfo y .variations]" }
openTracked
set overBoard [place]
check "a window that was not moved is not remembered" [expr {![info exists ::winX(.variations)]}]
wm geometry .variations +40+350
settle
check "the test moved the window" [expr {[place] ne $overBoard}]
set moved [place]
openTracked
checkEq "it opens again where it was moved" [place] $moved
wm geometry .variations +90+300
settle
wm geometry .variations +[lindex $moved 0]+[lindex $moved 1]
settle
checkEq "moved away and back, the last place is kept" "$::winX(.variations) $::winY(.variations)" $moved
set ::winX(.variations) [winfo screenwidth .]
openTracked
checkEq "a place off the screen is not used" [place] $overBoard

puts "\n== Windows: steps queued before the window is built =="
set ::windowsOS 1
reset
::move::Forward
::move::Forward
::move::Forward
checkEq "nothing is built before idle" [winfo exists .variations] 0
settle
checkEq "the window is built once" $::shown 1
checkEq "  and gives the focus back to the board" [giveBack] .main.board

puts "\n== Windows: a step back before the queued window is built =="
set ::windowsOS 1
reset
::move::Forward
main_mousewheelHandler -1
settle
check "the queued window is not built after the step back" [expr {![winfo exists .variations]}]
checkEq "  and the step back was made" $::entered back

checkEq "no background errors" $::bgerrors 0

puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
