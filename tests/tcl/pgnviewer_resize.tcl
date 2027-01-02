# SPDX-License-Identifier: GPL-2.0-or-later
#
# pgnviewer_resize.tcl -- the PGN viewer keeps the size the user gives it
# (issue #805).
#
#   xvfb-run -a ./scidCommunity tests/tcl/pgnviewer_resize.tcl
#
# The board follows the window's size, so a resize changes the size the contents
# ask for. On Windows, Tk then computes the window's size again; on X11 it does
# not, but any wm minsize makes it. Each resize here is followed by some of
# those, which a window with a -setgrid widget answers by changing size.

set fails 0
set checks 0
proc checkEq {label got want} {
    incr ::checks
    if {$got eq $want} {
        puts "  ok   $label"
    } else {
        incr ::fails
        puts "  FAIL $label -- got '$got', want '$want'"
    }
}
proc pause {ms} { after $ms {set ::paused 1}; vwait ::paused }

set root [file normalize [file join [file dirname [info script]] .. ..]]
cd $root
if {[catch {source -encoding utf-8 [file join $root tcl start.tcl]} err]} {
    puts "FAIL sourcing tcl/start.tcl -- $err"
    puts "\n0 checks, 1 failures"
    exit 1
}
update

set base [sc_base create MEMORY pgnviewer_resize]
sc_base switch $base
sc_game new
sc_game import "\[White \"A\"\]\n\[Black \"B\"\]\n\n1.e4 e5 2.Nf3 *"
sc_game save 0 $base
::pgnviewer::new $base 1
set w .pv1
pause 300

checkEq "the window is measured in pixels" [wm grid $w] {}
set boards {}
# The middle size is much larger: fonts differ between machines, and the board
# grows in steps.
foreach size {800x450 1200x900 700x400} {
    wm geometry $w $size
    pause 200
    for {set i 0} {$i < 4} {incr i} {
        wm minsize $w [expr {1 + $i % 2}] 1
        pause 50
    }
    checkEq "stays at $size" "[winfo width $w]x[winfo height $w]" $size
    lappend boards [::board::size $w.bd]
}
lassign $boards small large smallest
checkEq "the board follows the window (squares of $boards)" \
    [expr {$large > $small && $large > $smallest}] 1

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
