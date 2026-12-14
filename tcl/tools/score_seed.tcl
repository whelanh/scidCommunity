# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# score_seed.tcl -- turn the [%eval] comments already in a game into score-graph
# points, so the graph can show what is known before any engine runs.
#
# A game that came from Lichess, from a previous review, or from Ctrl+Shift+A
# already carries its evaluations. Re-searching those positions is wasted time
# and, worse, it replaces a stored score with a shallower guess. The graph reads
# them first and the engine only fills the gaps.
#
# Pure Tcl: the comment text in, centipawns out. The caller walks the game.

namespace eval ::seed {
    # The mate encoding's origin, shared with ::movelabels::mateToCp: a mate is
    # 100000 - 100 * distance, and which values are mates is the labels module's
    # answer (::movelabels::isMate) rather than a second threshold kept here. A
    # [%eval] written from this module is read back by the ladder, so the two have
    # to agree about the token or a mate in 61 prints as +939.00.
    variable MATE_CP 100000
    # Stored evaluations beyond this are clamped: the graph's vertical range is
    # a dozen pawns, and a +25.00 from a tablebase probe would flatten it.
    variable MAX_CP 1200
}

# A mate is recognised in one place, and it lives in the labels module: this
# module writes the [%eval] the ladder reads back, and a second copy of the
# threshold is how a mate in 61 came to print as +939.00 - past every score a
# reader can believe, and not a "#" either. Load it the way the labels module
# loads its own helpers when the file was not sourced first.
if {[llength [info commands ::movelabels::isMate]] == 0} {
    set _seedLabels {}
    if {[info exists ::scidTclDir]} {
        lappend _seedLabels [file join $::scidTclDir tools move_labels.tcl]
    }
    lappend _seedLabels [file join [file dirname [info script]] move_labels.tcl]
    foreach _seedFile $_seedLabels {
        if {[file exists $_seedFile]} {
            catch { source -encoding utf-8 $_seedFile }
            break
        }
    }
    # The sourced module cleans up variables of its own, so these are named apart
    # from its and removed without complaint.
    unset -nocomplain _seedFile _seedLabels
}

# Centipawns from a move comment, or "" when it carries no evaluation.
# Understands `[%eval 0.34]`, `[%eval #3]`, `[%eval #-3]`, `[%eval 0.34,18]`
# (score, depth - the depth is ignored here; provenance is the caller's) and
# the `[%eval -6,64/23]` form some exporters write.
proc ::seed::score {comment} {
    variable MATE_CP
    variable MAX_CP
    if {![regexp {\[%eval\s+([^\]\s]+)} $comment -> token]} { return "" }
    # A mate is written #N or #-N; anything else is a score.
    if {[regexp {^#(-?)(\d+)} $token -> sign n]} {
        # The distance is clamped where mateToCp clamps it, so a "#150" someone
        # wrote reads back as the furthest mate the encoding holds instead of as
        # a number the ladder would call an evaluation.
        set dist [expr {$n eq "" ? 0 : $n}]
        if {$dist > 100} { set dist 100 }
        set cp [expr {$MATE_CP - 100 * $dist}]
        return [expr {$sign eq "-" ? -$cp : $cp}]
    }
    # Strip the depth suffix and normalise a decimal comma. The two exporter
    # forms put the depth after "/" ("-6,64/23", comma is the decimal point) or
    # after "," only when the score itself uses a point ("0.34,18"). The whole
    # value then has to be a number: scan accepts a numeric prefix, which made
    # "0.34junk" a score and marked a ply as evaluated on the strength of it.
    set value $token
    if {[string first "/" $value] >= 0} {
        set value [string map {, .} [lindex [split $value "/"] 0]]
    } elseif {[string first "," $value] >= 0 && [string first "." $value] >= 0} {
        set value [lindex [split $value ","] 0]
    } else {
        set value [string map {, .} $value]
    }
    if {![regexp {^[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)$} $value]} { return "" }
    set cp [expr {round($value * 100)}]
    if {$cp > $MAX_CP} { return $MAX_CP }
    if {$cp < -$MAX_CP} { return -$MAX_CP }
    return $cp
}

# The value to plot for a stored score. [%eval] is White's perspective; a chart
# set to "engine" shows the side to move's, so a black-to-move point is negated.
# The "white" setting plots the stored value as it stands.
proc ::seed::forSide {cp side scoreside} {
    if {$scoreside eq "engine" && $side eq "black"} { return [expr {-$cp}] }
    return $cp
}

# The score as the graph's label shows it: pawns with a sign, or #N for a mate.
# A missing score has no label; the chart's click path passes "" here.
#
# A mate is a mate here because the labels module says so - it owns the encoding -
# and every other score is read at ::movelabels::capCp, the ceiling the ladder
# reads too. That is what keeps a [%eval] token inside a number a reader can
# believe: -20.00 for a position the engine has won, rather than the -91.65 its
# proved-win encoding carries.
proc ::seed::label {cp} {
    variable MATE_CP
    if {$cp eq ""} { return "" }
    if {[::movelabels::isMate $cp]} {
        set dist [expr {abs($cp) >= $MATE_CP ? 0 : int(($MATE_CP - abs($cp)) / 100)}]
        return [expr {$cp > 0 ? "#$dist" : "#-$dist"}]
    }
    return [format {%+.2f} [expr {[::movelabels::capCp $cp] / 100.0}]]
}

# A dict of ply -> centipawns from a list of comments, where the list is indexed
# from ply 1 (element 0 is the comment of the position before the first move and
# is ignored). Plies without an evaluation are simply absent, which is what the
# caller tests to decide what to search.
proc ::seed::points {comments} {
    set out [dict create]
    set ply 0
    foreach comment $comments {
        # Element 0 is the position before the first move (ply 0), so it is
        # checked before `ply` advances; element 1 is the position after move 1.
        if {$ply >= 1} {
            set cp [score $comment]
            if {$cp ne ""} { dict set out $ply $cp }
        }
        incr ply
    }
    return $out
}

# Does this game already know its scores? True when at least half the plies
# carry one: a single stray comment should not stop the engine pass.
proc ::seed::covers {points plies} {
    if {$plies < 1} { return 0 }
    return [expr {[dict size $points] * 2 >= $plies}]
}
