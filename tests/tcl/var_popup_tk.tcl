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
            if {[string match "proc $name *" $line]} { set found 1 } else { continue }
        }
        append text $line "\n"
        if {[info complete $text]} { return $text }
    }
    error "cannot find proc $name in $src"
}
namespace eval ::move {}
foreach {file name} {main.tcl showVars main.tcl main_mousewheelHandler
                     move.tcl ::move::Forward move.tcl ::move::EnterVar} {
    eval [extractProc [file join $root tcl $file] $name]
}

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
proc ::notify::PosChanged {args} { lappend ::entered $::cur; set ::ply 1 }
proc ::utils::sound::AnnounceForward {args} {}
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
proc giveBack {} { lindex [bind .variations <Escape>] 1 }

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
