# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# pv_text.tcl -- how an engine line reads, wherever the app shows one.
#
# The engine window has drawn the engine's MultiPV lines since long before the
# review existed, and the review's progress pane now shows the lines a search is
# considering. Two surfaces, one rule: a score is written the same way and a
# line's moves are converted the same way, so a reader comparing the two is not
# comparing two programs' ideas of "+0.24".
#
# Nothing here knows about a widget, a window or a game. Both callers pass a
# position and a PV, and a tclsh harness can hold the text to what it says.

namespace eval ::pvtext {}

# A score as both surfaces write it: "+0.24" for a centipawn score, "+M3" and
# "-M2" for a mate. `flip` writes the score from the other side, which is what
# the engine window does with a score the engine reported for White while Black
# is the side to move.
#
# A bound (`lowerbound`, `upperbound`) is written as the number it is: what the
# bound means is the caller's to say, and the engine window already appends it
# to the line.
#
# "" in, "" out, and a score that is not a number is "" as well: a line without
# a score is honest, a line with a number that is not one is not.
proc ::pvtext::score {score scoreType {flip 0}} {
    if {![string is integer -strict $score]} { return "" }
    set value [expr {$flip ? -$score : $score}]
    if {$scoreType eq "mate"} {
        if {$value >= 0} { return "+M$value" }
        return "-M[string range $value 1 end]"
    }
    return [format "%+.2f" [expr {$value / 100.0}]]
}

# The moves of a line in SAN, from the position it starts in. sc_pos owns the
# conversion; without it (tclsh, a build without the C board) the engine's own
# notation is worth more than nothing, and the caller can see from the text that
# it was not translated.
#
# sc_pos writes a move number with each move ("12.Nf3", or "12...Nf3" when
# Black moves first). The review's pane numbers its lines itself, the way a
# scoresheet does, so by default the conversion answers the bare moves. The
# engine window keeps sc_pos's numbers unless the reader turned that off
# (`keepNumbers` 1), which is its default preference.
proc ::pvtext::moves {fen pv {keepNumbers 0}} {
    if {![llength $pv]} { return {} }
    if {[llength [info commands sc_pos]]} {
        set out {}
        catch { set out [sc_pos coordToSAN $fen $pv] }
        if {[llength $out] == [llength $pv]} {
            if {$keepNumbers} { return $out }
            set bare {}
            foreach token $out {
                regsub {^[0-9]+\.+} $token "" token
                lappend bare $token
            }
            return $bare
        }
    }
    return $pv
}

###
### End of file: pv_text.tcl
