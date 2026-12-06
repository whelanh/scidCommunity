# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# tree_columns.tcl -- where the columns of a Tree window row are.
#
# sc_tree stats (src/tkscid.cpp sc_tree_stats) prints one row per move:
#
#    1: e4                        B00a      162: 54.0%   50.6%  2220  2202 ...
#   "%2u: %-25s %-5s %7u:%3d.%1d%%" then score, Elo, perf, avLen, year,
#   draws and win, each at a fixed width
#
# The title row (TreeTitleRow, padded by hand in every catalogue) and the
# Tree window's parsers expect the games colon at column 43. %-25s pads a
# move string but does not cut it, so at 4 plies a move string longer than 25
# characters (it can reach 31; "bxa8=Q bxa1=Q cxb8=Q cxb1=Q" is 27) pushes
# the rest of its row right, and so does a three-digit row number. A game
# count of eight digits takes the blank before the games column and pushes
# the rest right as well, so the games are read from column 35 on.
#
# At 1 ply the move column is about 20 blanks wide between the move and the
# ECO code; ::tree::compactLines narrows it for display (#607).
#
# Pure Tcl: no Tk and no sc_* commands, so the same code runs in the
# application and in tests/tcl/tree_columns.tcl.

namespace eval ::tree {}

# ::tree::rowShift line
#   How many characters the columns of a move row, from the games colon on,
#   are right of where the title row puts them: 0 for most rows, negative in
#   a row ::tree::compactLines narrowed. An empty
#   string for a line that is not a move row (the title, the rule, the totals
#   line).
#   Neither the move string nor the ECO code contains a colon, so the first
#   colon after the row number is the games colon. From row 1000 on the row
#   number's own colon is at column 4 or further right.
proc ::tree::rowShift {line} {
  if {![regexp -indices {^ *\d+: } $line r]} { return "" }
  set c [string first ":" $line [lindex $r 1]]
  if {$c < 0} { return "" }
  return [expr {$c - 43}]
}

# ::tree::compactLines lines -> {compactedLines shift}
#   The lines of sc_tree stats (split at "\n": title, move rows, rule line,
#   totals line) with the move column only as wide as it needs to be.
#
#   The move column becomes as wide as the longest move string and two blanks
#   (at most 25 columns, as sc_tree prints it), or as the text
#   another line (a translated title) has there, whichever is wider. Every move
#   row is rebuilt with that width, so a row pushed right by a long move string
#   or a three-digit row number lines up with the others. The other lines lose
#   the same number of characters from the right end of the move column, only
#   where all of them are blank, so a title never loses a letter and two of its
#   words are never joined; the rule line of underscores is cut to match. When
#   a move string is longer than 25 characters, the column grows instead and
#   the other lines get blanks (underscores) at column 29.
#
#   shift   how many characters the move column lost (negative: gained). In the
#           compacted lines the games colon of a row is at column
#           43 - shift, and ::tree::rowShift of a compacted row says where its
#           columns are, as it does for a raw one.
#
#   With no move row (an empty tree, an error message) the lines come back
#   unchanged with shift 0.
proc ::tree::compactLines {lines} {
  # The move column of the title: "%2u: " takes columns 0-3, "%-25s" columns
  # 4-28, and column 29 is the blank before the ECO code.
  set first 4
  set last 28
  set sep 29

  # Each move row: where its move field ends (the blank before the ECO code is
  # 14 columns left of the games colon, one more per games digit over 7).
  set width 0
  set rows {}
  foreach line $lines {
    if {[::tree::rowShift $line] eq ""} { lappend rows {} ; continue }
    set colon [expr {43 + [::tree::rowShift $line]}]
    regexp {(\d*)$} [string range $line 0 [expr {$colon - 1}]] -> digits
    set tail [expr {$colon - 14 - max(0, [string length $digits] - 7)}]
    if {$tail <= $first} { return [list $lines 0] }
    set move [string trimright [string range $line $first [expr {$tail - 1}]]]
    lappend rows [list $move $tail]
    set width [expr {max($width, [string length $move])}]
  }
  if {[lsearch -not -exact $rows {}] < 0} { return [list $lines 0] }
  # Two more blanks after the longest move, so short moves do not run into
  # the ECO code; never wider than the 25 columns sc_tree gives the moves.
  if {$width < $last - $first + 1} {
    set width [expr {min($width + 2, $last - $first + 1)}]
  }

  # The other lines' text in the move column (a title label) keeps its room,
  # and one blank stays between it and text on column 29.
  foreach line $lines r $rows {
    if {$r ne {} || [regexp {^_+$} $line]} { continue }
    for {set c $last} {$c >= $first + $width} {incr c -1} {
      if {![string is space [string index $line $c]]} {
        set width [expr {$c - $first + 1}]
        break
      }
    }
  }
  foreach line $lines r $rows {
    if {$r ne {} || [regexp {^_+$} $line]} { continue }
    if {$width < $last - $first + 1
        && ![string is space [string index $line [expr {$first + $width - 1}]]]
        && ![string is space [string index $line $sep]]} {
      incr width
      break
    }
  }
  set shift [expr {$last - $first + 1 - $width}]

  set out {}
  foreach line $lines r $rows {
    if {$r ne {}} {
      lassign $r move tail
      lappend out "[string range $line 0 [expr {$first - 1}]][format %-*s $width $move][string range $line $tail end]"
    } elseif {[string length $line] <= $sep} {
      lappend out $line
    } elseif {$shift >= 0} {
      lappend out [string replace $line [expr {$sep - $shift}] $last]
    } else {
      # Widen at the first blank from column 29 on, so no word is split.
      set pad [expr {[regexp {^_+$} $line] ? "_" : " "}]
      set at $sep
      if {$pad eq " "} {
        while {$at < [string length $line] && ![string is space [string index $line $at]]} {
          incr at
        }
      }
      lappend out "[string range $line 0 [expr {$at - 1}]][string repeat $pad [expr {-$shift}]][string range $line $at end]"
    }
  }
  return [list $out $shift]
}
