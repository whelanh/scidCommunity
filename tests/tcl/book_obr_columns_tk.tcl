# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# book_obr_columns_tk.tcl -- the games column of an OpenBook Rich (.obr) panel.
#
#   xvfb-run -a wish tests/tcl/book_obr_columns_tk.tcl
#
# The Book window lists an .obr book's moves as "%-9s %8d %8.1f%% ..." under
# headers padded to the same widths. The games column was 8 digits wide in
# every position; it is now as wide as the largest count, or as its header
# plus the sort arrow's padding space (#607). This runs the real
# ::book::renderObrBook on a stubbed panel and checks that the header and the
# counts end on the same column (the arrow on or off, a long translated header,
# counts of 1 to 9 digits, a row without statistics), that the columns after it
# stay under their headers, and how wide the panel asks to be.

package require Tk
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

# ---------------------------------------------------------------- stubs --
# The labels of tcl/lang/english.tcl; a test may replace one.
array set ::labels {
    ObrBookMove Move ObrBookGames Games ObrBookFrequency Frequency
    ObrBookScore Score ObrBookWDB W/D/B% ObrBookElo Elo ObrBookPerf Perf
    ObrBookNoStats {(no statistics)}
    ObrBookDetail {%s  %d games (frequency %.1f%%): +%d =%d -%d (White/Draw/Black)  score %.1f%%  Elo %s  Perf %s  colour %s  flags 0x%02X}
    ObrColourRed red ObrColourBlue blue ObrColourGreen green
}
proc tr {tag {lang ""}} { return $::labels($tag) }
proc ::trans {move} { return $move }
proc sc_book {args} { return {} }
font create font_Fixed -family Courier -size 10
font create font_Small -family Helvetica -size 8

source -encoding utf-8 [file join $root tcl windows book.tcl]

toplevel .bookWin
frame .bookWin.1
ttk::label .bookWin.1.label
ttk::label .bookWin.1.info
text .bookWin.1.booktext -font font_Fixed
text .bookWin.1.opptext -font font_Fixed
pack .bookWin.1 .bookWin.1.label .bookWin.1.booktext .bookWin.1.opptext
set ::book::currentBook1 test.obr
set ::book::sortAlpha 0

# A row as renderBook receives it: {san "obr" games details}, details
# {san nag flags hasStats score games whiteWins draws blackWins elo perf rec}.
proc obrRow {san games {hasStats 1}} {
    set ww [expr {$games / 2}]
    set dd [expr {$games / 4}]
    set bw [expr {$games - $ww - $dd}]
    return [list $san obr $games [list $san 0 0 $hasStats 55.0 $games $ww $dd $bw 2300 2350 0]]
}

# Renders the rows; returns the text lines and the panel's width.
proc render {rows} {
    ::book::renderObrBook 1 $rows "" 0
    update idletasks
    set t .bookWin.1.booktext
    set lines {}
    foreach l [split [$t get 1.0 end-1c] "\n"] { lappend lines $l }
    return [list $lines [$t cget -width]]
}

# The column the games count (or "-") of a row ends on, and the column the
# header's games label ends on.
proc countEnd {line} {
    regexp -indices {^\S+\s+(\d+|-)} $line -> m
    return [lindex $m 1]
}
proc headerEnd {line label} {
    return [expr {[string first $label $line] + [string length $label] - 1}]
}
# The column the frequency header ends on, and the "%" of a row's frequency.
proc freqEnd {line} {
    regexp -indices {^\S+\s+\d+\s+[\d.]+%} $line m
    return [lindex $m 1]
}

# ------------------------------------------------------------------- runs --
puts "counts of up to 5 digits, english"
set rows [list [obrRow e4 41234] [obrRow d4 30210] [obrRow Nf3 950] [obrRow b3 7]]
lassign [render $rows] lines width
set head [lindex $lines 0]
check "the arrow marks the games header" [string match "*\u25bcGames*" $head] $head
set ends [lsort -unique [lmap l [lrange $lines 1 end-1] {countEnd $l}]]
checkEq "every count ends on one column" [llength $ends] 1
checkEq "  the column the header ends on" $ends [headerEnd $head Games]
checkEq "the column is 6 wide (\"Games\" and the arrow): the panel asks for 62" $width 62
checkEq "the frequency stays under its header" \
    [lsort -unique [lmap l [lrange $lines 1 end-1] {freqEnd $l}]] [headerEnd $head Frequency]

puts "\nthe arrow on another column"
set ::book::obrSortKey score
lassign [render $rows] lines width
checkEq "the games header keeps its column" \
    [headerEnd [lindex $lines 0] Games] [countEnd [lindex $lines 1]]
checkEq "  and the panel its width" $width 62
set ::book::obrSortKey games

puts "\nlarger counts widen the column"
foreach games {1234567 123456789} digits {7 9} {
    lassign [render [list [obrRow e4 $games] [obrRow d4 12]]] lines width
    set head [lindex $lines 0]
    checkEq "$digits digits: the counts end on one column" \
        [countEnd [lindex $lines 1]] [countEnd [lindex $lines 2]]
    checkEq "  the column the header ends on" [countEnd [lindex $lines 1]] [headerEnd $head Games]
    checkEq "  the panel asks for [expr {56 + $digits}]" $width [expr {56 + $digits}]
    checkEq "  the frequency stays under its header" \
        [freqEnd [lindex $lines 1]] [headerEnd $head Frequency]
}

puts "\na row without statistics"
lassign [render [list [obrRow e4 41234] [obrRow d4 0 0]]] lines width
checkEq "its '-' is under the counts" [countEnd [lindex $lines 2]] [countEnd [lindex $lines 1]]

puts "\na header longer than the counts (greek, 9 letters)"
set greek "\u03a0\u03b1\u03b9\u03c7\u03bd\u03af\u03b4\u03b9\u03b1"
set ::labels(ObrBookGames) $greek
lassign [render $rows] lines width
checkEq "the counts end where the header does" \
    [countEnd [lindex $lines 1]] [headerEnd [lindex $lines 0] $greek]
checkEq "the column is 10 wide: the panel asks for 66" $width 66
set ::labels(ObrBookGames) Games

checkEq "no background errors" $::bgerrors 0
puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
