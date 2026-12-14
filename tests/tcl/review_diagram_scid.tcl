# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_diagram_scid.tcl -- the review's marks against the app's own sc_pos.
#
#   xvfb-run -a ./build/scidCommunity tests/tcl/review_diagram_scid.tcl
#
# tests/tcl/game_review.tcl stubs sc_pos, and a stub is only as honest as the
# spelling it answers with: one that replies "D" certifies a comparison that
# never matches in the app. The app answers sc_pos getNags the way game_printNag
# prints a plain PGN - the six move marks as symbols, every other NAG as
# "$<code>" (D as $201, -+ as $19) - so this harness runs the review layer's own
# procs over a real game and checks two things the tclsh harness cannot:
#
#   * the decode in ::review::nags against the command the app really calls, and
#   * that a second review of the same game keeps exactly one diagram, and that
#     a mark the layer does not own survives being cleared and re-written.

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

# --------------------------------------------------------------- extraction --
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

namespace eval ::review {}

foreach name {nagSymbol nags addNagIfAbsent dropNag setDiagram hasDiagram} {
    eval [extractProc [file join $root tcl tools game_review.tcl] ::review::$name]
    check "$name was extracted" [expr {[llength [info commands ::review::$name]] == 1}]
}

# ------------------------------------------------------------------ the game --
sc_game new
foreach m {e4 e5 Nf3 Nc6 Bb5} { sc_move addSan $m }
sc_move ply 5
checkEq "the game is five plies long" [sc_pos location] 5

puts "\nthe read-back is the app's own spelling"
sc_pos addNag D
checkEq "a diagram is printed as a code" [join [sc_pos getNags]] {$201}
checkEq "and the review layer decodes it" [::review::nags] {D}

puts "\na second review keeps one diagram"
checkEq "the first pass writes the diagram" [::review::setDiagram 5 1] 1
checkEq "a second pass finds the one it wrote" [::review::setDiagram 5 1] 0
checkEq "so exactly one is stored" [regexp -all {\$201} [sc_pos getNags]] 1
checkEq "and hasDiagram can see it" [::review::hasDiagram 5] 1
checkEq "the removal works" [::review::setDiagram 5 0] 1
checkEq "leaving none" [regexp -all {\$201} [sc_pos getNags]] 0
checkEq "and hasDiagram answers no" [::review::hasDiagram 5] 0

puts "\na rewrite keeps the marks it does not own"
sc_move ply 5
sc_pos clearNags
sc_pos addNag "!"
sc_pos addNag "+-"
checkEq "a move mark and an assessment read back" [join [sc_pos getNags]] {! $18}
checkEq "dropping the assessment succeeds" [::review::dropNag "+-"] 1
checkEq "and the move mark is still on the move" [join [sc_pos getNags]] {!}

# The decode's symbols have to be ones game_parseNag accepts, or a mark that is
# taken off and re-added by a clear-and-rewrite is silently dropped. $44 and
# $147 are the two whose display symbols ("=/&", "x") are the interesting cases.
puts "\nthe marks a rewrite does not own round-trip"
sc_pos clearNags
sc_pos addNag "~="
sc_pos addNag "x"
checkEq "two exotic marks are stored" [join [sc_pos getNags]] {$44 $147}
checkEq "dropping one succeeds" [::review::dropNag "x"] 1
checkEq "and the other survives the clear-and-rewrite" [join [sc_pos getNags]] {$44}

puts ""
if {$fails} {
    puts "$checks checks, $fails failures"
    exit 1
}
puts "$checks checks, 0 failures"
exit 0
