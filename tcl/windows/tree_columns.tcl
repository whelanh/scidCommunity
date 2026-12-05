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
# Pure Tcl: no Tk and no sc_* commands, so the same code runs in the
# application and in tests/tcl/tree_columns.tcl.

namespace eval ::tree {}

# ::tree::rowShift line
#   How many characters the columns of a move row, from the games colon on,
#   are right of where the title row puts them: 0 for most rows. An empty
#   string for a line that is not a move row (the title, the rule, the totals
#   line).
#   Neither the move string nor the ECO code contains a colon, so the first
#   colon after the row number is the games colon.
proc ::tree::rowShift {line} {
  if {![regexp {^ *\d+: } $line]} { return "" }
  set c [string first ":" $line 4]
  if {$c < 0} { return "" }
  return [expr {$c - 43}]
}
