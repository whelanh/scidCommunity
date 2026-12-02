# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# pgn_column_export.tcl -- column-style ("one move per line") PGN export stays
# within the export format.
#
#   xvfb-run -a ./scidCommunity tests/tcl/pgn_column_export.tcl
#
# The PGN export format is strict about three things the column style used to
# get wrong: a single blank line after the last tag pair (section 8.1.1), no
# tab characters anywhere (section 4.2), and the termination marker concluding
# the movetext on the last move's line (section 8.2). The blank line in
# particular was enough to make strict readers such as python-chess read the
# game as empty.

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

set stem [file join /tmp "scid_pgncol_[pid]"]
set pgnFile "${stem}.pgn"
set fd [open $pgnFile w]
puts $fd {[Event "Test"]}
puts $fd {[Site "?"]}
puts $fd {[Date "2026.01.01"]}
puts $fd {[Round "1"]}
puts $fd {[White "Alice"]}
puts $fd {[Black "Bob"]}
puts $fd {[Result "1-0"]}
puts $fd ""
puts $fd {1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 1-0}
close $fd

set h [sc_base create SCID5 "${stem}_db"]
sc_base import $h $pgnFile
sc_game load 1

# How many blank lines immediately follow the last tag pair?
proc blankLinesAfterTags {pgn} {
    set lines [split $pgn "\n"]
    set lastTag -1
    set n [llength $lines]
    for {set i 0} {$i < $n} {incr i} {
        if {[string index [lindex $lines $i] 0] eq "\x5b"} { set lastTag $i }
    }
    set blanks 0
    for {set i [expr {$lastTag + 1}]} {$i < $n} {incr i} {
        if {[lindex $lines $i] eq ""} { incr blanks } else { break }
    }
    return $blanks
}

# A clean game pins the core conformance: a single blank line, no tabs, and
# the result on the last move's line.
set col [sc_game pgn -column 1 -tags 1]
check "one blank line after the tags" \
    [expr {[blankLinesAfterTags $col] == 1}] "blanks=[blankLinesAfterTags $col]"
check "no tab characters in the column export" \
    [expr {[string first "\t" $col] < 0}]
# The result is flush with the last move, not on its own line after a blank.
check "the result concludes the last move's line" \
    [expr {[string first "a6 1-0" $col] >= 0}]

# Export format: no movetext line starts with a space, and adjacent tokens are
# separated by a single space.
set movetext [lrange [split $col "\n"] end-6 end]
set badStart 0
set multiSpace 0
foreach l $movetext {
    if {[string index $l 0] eq " "} { incr badStart }
    if {[string first "  " $l] >= 0} { incr multiSpace }
}
check "no column movetext line starts with a space" [expr {$badStart == 0}] "lines=$badStart"
check "single space between column movetext tokens" [expr {$multiSpace == 0}] "lines=$multiSpace"

# The reporter's exact recipe: comments and variations exported and indented.
set rich [sc_game pgn -column 1 -comments 1 -variations 1 \
    -indentComments 1 -indentVariations 1]
check "one blank line after the tags (comments and variations on)" \
    [expr {[blankLinesAfterTags $rich] == 1}] "blanks=[blankLinesAfterTags $rich]"
check "no tab characters with comments and variations on" \
    [expr {[string first "\t" $rich] < 0}]

# The non-column export is unchanged and is the reference: no tabs, one blank
# line, result flush with the last move.
set plain [sc_game pgn -tags 1]
check "the plain export has no tabs" [expr {[string first "\t" $plain] < 0}]
check "the plain export has one blank line after the tags" \
    [expr {[blankLinesAfterTags $plain] == 1}] "blanks=[blankLinesAfterTags $plain]"

sc_base close $h
foreach f [glob -nocomplain "${stem}*"] {
    catch {file delete -force $f}
}

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
