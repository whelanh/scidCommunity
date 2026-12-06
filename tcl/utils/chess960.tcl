# Copyright (C) 2026 scidCommunity contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# chess960.tcl -- Chess960 start position numbers (0-959, Scharnagl scheme).
#
# Position 518 is the orthodox array RNBQKBNR. Pure Tcl, no dependency on the
# board code, so tests can source it on its own.

namespace eval ::chess960 {}

# ::chess960::backRank n
#   The white back rank for position number n ("RNBQKBNR" for 518), or "" if n
#   is not an integer from 0 to 959.
proc ::chess960::backRank {n} {
    if {![string is integer -strict $n] || $n < 0 || $n > 959} { return "" }
    set rank [lrepeat 8 {}]
    set b1 [expr {$n % 4}];  set n [expr {$n / 4}]
    lset rank [expr {2*$b1 + 1}] B          ;# light-squared bishop: b d f h
    set b2 [expr {$n % 4}];  set n [expr {$n / 4}]
    lset rank [expr {2*$b2}] B              ;# dark-squared bishop: a c e g
    set q [expr {$n % 6}];   set n [expr {$n / 6}]
    lset rank [lindex [::chess960::empties $rank] $q] Q
    set pairs {{0 1} {0 2} {0 3} {0 4} {1 2} {1 3} {1 4} {2 3} {2 4} {3 4}}
    set free [::chess960::empties $rank]
    foreach i [lindex $pairs $n] { lset rank [lindex $free $i] N }
    foreach sq [::chess960::empties $rank] p {R K R} { lset rank $sq $p }
    return [join $rank ""]
}

proc ::chess960::empties {rank} {
    set out {}
    for {set i 0} {$i < 8} {incr i} {
        if {[lindex $rank $i] eq ""} { lappend out $i }
    }
    return $out
}

# ::chess960::fen n
#   The start position FEN for number n, or "" if n is out of range.
proc ::chess960::fen {n} {
    set r [::chess960::backRank $n]
    if {$r eq ""} { return "" }
    return "[string tolower $r]/pppppppp/8/8/8/8/PPPPPPPP/$r w KQkq - 0 1"
}

# ::chess960::number fen
#   The position number (0-959) when the piece placement of fen is a Chess960
#   start position (either colour to move, any castling field), else "".
proc ::chess960::number {fen} {
    set placement [lindex [string trim $fen] 0]
    set ranks [split $placement /]
    if {[llength $ranks] != 8} { return "" }
    set back [string toupper [lindex $ranks 0]]
    if {[string length $back] != 8 || $back ne [string toupper [lindex $ranks 7]]} { return "" }
    if {[lindex $ranks 0] ne [string tolower $back] || [lindex $ranks 7] ne $back} { return "" }
    if {[lrange $ranks 1 6] ne {pppppppp 8 8 8 8 PPPPPPPP}} { return "" }
    # The array is small: search the 960 numbers rather than invert the scheme.
    for {set n 0} {$n < 960} {incr n} {
        if {[::chess960::backRank $n] eq $back} { return $n }
    }
    return ""
}
