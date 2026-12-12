# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# xfcc_escape.tcl -- ::iccf::escapeXml and ::lss::escapeXml, without Tk.
#
#   tclsh tests/tcl/xfcc_escape.tcl
#
# The SOAP envelope goes to curl through exec, which writes it in the system
# encoding although it declares UTF-8, so the escape must leave pure ASCII:
# every character above U+007F becomes a numeric character reference.

set fails 0
set checks 0
proc check {label cond} {
    incr ::checks
    if {$cond} { puts "  ok   $label" } else { incr ::fails ; puts "  FAIL $label" }
}
proc checkEq {label got want} { check "$label (got '$got')" [expr {$got eq $want}] }

set root [file normalize [file join [file dirname [info script]] .. ..]]

# The two modules are Tk-heavy: take only the escape procs out of the source.
proc loadProcs {ns} {
    set f [open [file join $::root tcl tools $ns.tcl] r]
    fconfigure $f -encoding utf-8
    set src [read $f] ; close $f
    namespace eval ::$ns {}
    foreach name {escapeXml xmlCharRef unescapeXml} {
        if {![regexp "\n(proc ::${ns}::$name \{.*?\n\})\n" $src -> body]} {
            check "$ns: $name found in source" 0 ; continue
        }
        uplevel #0 $body
    }
}

foreach ns {iccf lss} {
    puts "-- $ns"
    loadProcs $ns
    set esc ::${ns}::escapeXml
    set unesc ::${ns}::unescapeXml
    checkEq "ASCII unchanged" [$esc "plain text 123 ~ move e2e4"] "plain text 123 ~ move e2e4"
    checkEq "empty" [$esc ""] ""
    checkEq "five specials" [$esc {a&b<c>d"e'f}] {a&amp;b&lt;c&gt;d&quot;e&apos;f}
    checkEq "e grave" [$esc "caff\u00e8"] {caff&#232;}
    checkEq "U+0080 and U+00FF" [$esc "\u0080\u00ff"] {&#128;&#255;}
    checkEq "U+007F stays" [$esc "\u007f"] "\u007f"
    checkEq "BMP: euro and CJK" [$esc "\u20ac\u4e2d"] {&#8364;&#20013;}
    checkEq "mixed" [$esc "a & \u00e8 < \u00fc"] {a &amp; &#232; &lt; &#252;}
    # Outside the BMP: one character in Tcl 9, a surrogate pair in Tcl 8.6
    # (built with format, as "\U1F600" is not a pair in every 8.6 build).
    proc nonBmp {cp} {
        if {[scan [format %c 0x10000] %c c] && $c == 0x10000} { return [format %c $cp] }
        set v [expr {$cp - 0x10000}]
        return [format %c [expr {0xD800 + ($v >> 10)}]][format %c [expr {0xDC00 + ($v & 0x3FF)}]]
    }
    set emoji [nonBmp 0x1F600]
    set gothic [nonBmp 0x10348]
    checkEq "non-BMP U+1F600" [$esc $emoji] {&#128512;}
    checkEq "non-BMP between ASCII" [$esc "x${gothic}y"] {x&#66376;y}
    check "output is pure ASCII" [regexp {^[\x00-\x7F]*$} [$esc "\u00e8\u20ac${emoji}\u00fc"]]
    checkEq "ASCII round trip" [$unesc [$esc {a&b<c>d"e'f}]] {a&b<c>d"e'f}
    # unescapeXml (responses) has no numeric references for non-ASCII: the
    # server returns raw UTF-8, so only the ASCII ones are decoded.
    checkEq "response with raw UTF-8" [$unesc "caff\u00e8 &amp; co"] "caff\u00e8 & co"
}

puts "\n$::checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
