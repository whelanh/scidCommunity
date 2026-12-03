# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# nag_move_integration.tcl -- addNag's read-back against the real Game::AddNag.
#
#   xvfb-run -a ./build/scidCommunity tests/tcl/nag_move_integration.tcl
#
# tests/tcl/nag_refusal.tcl stubs sc_pos, so it pins what addNag does with a
# read-back but not what the C++ actually answers. This harness runs in the
# built binary: the same two commands the UI uses (sc_pos addNag, sc_pos
# getNags) over a real game, so the code table in addNag is checked against
# game_printNag's own output ("!" for a suffix, "$201" for a diagram) and the
# replace-in-place order against the real Game::AddNag.
#
# The card: a symbol the move had no room for must be said in the info line, and
# a correction of a mark the move already carries must not be.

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

foreach name {nagCode nagCodes addNag} {
    eval [extractProc [file join $root tcl main.tcl] $name]
    check "$name was extracted" [expr {[llength [info procs $name]] == 1}]
}

# ------------------------------------------------------- the app's own hooks --
# start.tcl is not sourced in script mode, and nothing here needs a board: the
# info line is recorded rather than painted.
namespace eval ::board {}
namespace eval ::notify {}
proc ::board::setInfoAlert {w header msg color cmd} {
    lappend ::events alert
    lappend ::alerts [list $msg $header]
}
proc ::notify::PosChanged {args} { lappend ::events notify }
# The undo point is real here: sc_game undoPoint is the stack Ctrl+Z pops, so
# the card can be checked on the same undo queue the app uses.
proc undoFeature {action} {
    if {$action eq "save"} { sc_game undoPoint }
}
proc tr {tag args} { return "T:$tag" }

# Run the idle queue the way the app's event loop would: the message is put up
# after updateStatusBar has rebuilt the line, so it only appears once the
# pending idle callbacks have run.
proc pump {} {
    set ::pump 1
    after idle {set ::pump 0}
    while {$::pump} { vwait ::pump }
}

proc resetMove {symbols} {
    pump
    set ::alerts {}
    set ::events {}
    sc_game new
    sc_move addSan e4
    foreach sym $symbols { sc_pos addNag $sym }
    return [nagCodes [sc_pos getNags]]
}

# Seven symbols, none of them an assessment mark (10-21): a click on one of
# those is a genuinely new symbol for this move.
set noMark {! N D ~= x $148 $149}
# Seven symbols carrying one assessment mark, for the correction cases.
set withMark {! += N D ~= x $148}

puts "\n== the read-back is the game's own getNags output =="
checkEq "an unmarked move reads back as no codes" [resetMove {}] {}
sc_pos addNag "!"
sc_pos addNag "+-"
checkEq "a suffix is printed as its symbol" [sc_pos getNags] "! \$18 "
checkEq "and is compared as codes" [nagCodes [sc_pos getNags]] {1 18}

puts "\n== a full move refuses a new symbol, and says so =="
set before [resetMove $noMark]
checkEq "the move is full" [llength $before] 7
addNag "+-"
pump
checkEq "one alert" [llength $::alerts] 1
checkEq "the message is the translatable one" [lindex $::alerts 0 0] T:NagLimitReached
checkEq "no header: it appends to the info line" [lindex $::alerts 0 1] ""
checkEq "the game is untouched" [join [nagCodes [sc_pos getNags]]] [join $before]
checkEq "the refresh came first" [join $::events] {notify alert}

puts "\n== a full move corrects its assessment, silently =="
resetMove $withMark
addNag "="
pump
set codes [nagCodes [sc_pos getNags]]
checkEq "no alert" [llength $::alerts] 0
check "the new assessment is stored" [expr {10 in $codes}] $codes
check "the old one is gone" [expr {14 ni $codes}] $codes
checkEq "still seven symbols" [llength $codes] 7

puts "\n== a full move corrects its move mark, silently =="
resetMove $withMark
addNag "?"
pump
set codes [nagCodes [sc_pos getNags]]
checkEq "no alert" [llength $::alerts] 0
check "the new mark is stored" [expr {2 in $codes}] $codes
check "the old one is gone" [expr {1 ni $codes}] $codes

puts "\n== a move with room takes the symbol, silently =="
resetMove {!}
addNag "N"
pump
set codes [nagCodes [sc_pos getNags]]
checkEq "no alert" [llength $::alerts] 0
check "the novelty mark is stored" [expr {146 in $codes}] $codes

puts "\n== Clear still clears, and never reports =="
resetMove $withMark
addNag "X"
pump
set codes [nagCodes [sc_pos getNags]]
checkEq "no alert" [llength $::alerts] 0
check "the move mark is gone" [expr {1 ni $codes}] $codes

puts "\n== -check answers without writing =="
# A correction of a mark the move carries fits; a new symbol does not. -check
# stores nothing either way, which is what lets addNag decide about the undo
# point before the write.
resetMove $withMark
set before [nagCodes [sc_pos getNags]]
set beforeAltered [sc_game altered]
checkEq "a correction fits" [sc_pos addNag "=" -check] 1
checkEq "a new symbol has no room" [sc_pos addNag "+>" -check] 0
checkEq "the move is untouched by -check" [join [nagCodes [sc_pos getNags]]] [join $before]
checkEq "not even the dirty flag moved" [sc_game altered] $beforeAltered

puts "\n== a refused click on a clean imported game: no dirty flag, no undo point =="
# The card's own evidence: 'sc_game load 1' of an imported game reads altered 0,
# and a click on a symbol that move cannot take has to leave it 0.
set tmpdir [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) : "/tmp"}]
set dir [file join $tmpdir "nagint_[pid]_[clock milliseconds]"]
file mkdir $dir
set pgn [file join $dir full.pgn]
set fh [open $pgn w]
puts $fh "\[Event \"full\"\]"
puts $fh ""
puts $fh "1. e4 ! N \$8 \$22 \$26 \$35 \$148 e5 *"
close $fh
set base [sc_base create SCID4 [file join $dir base]]
sc_base switch $base
sc_base import $base $pgn
sc_game load 1
sc_move start
sc_move forward
pump
set ::alerts {}
checkEq "the imported game is not altered" [sc_game altered] 0
checkEq "and has no undo point" [sc_game undo size] 0

addNag "+="
pump
checkEq "the refusal is reported" [llength $::alerts] 1
checkEq "with the translatable message" [lindex $::alerts 0 0] T:NagLimitReached
checkEq "the game is still not altered" [sc_game altered] 0
checkEq "no undo point was spent" [sc_game undo size] 0
checkEq "the move still holds its seven symbols" [llength [nagCodes [sc_pos getNags]]] 7

puts "\n== an accepted correction on that game: one undo point, altered =="
set ::alerts {}
addNag "?"
pump
set codes [nagCodes [sc_pos getNags]]
checkEq "no alert" [llength $::alerts] 0
checkEq "the game is altered" [sc_game altered] 1
checkEq "exactly one undo point" [sc_game undo size] 1
check "the move mark was corrected" [expr {2 in $codes && 1 ni $codes}] $codes
checkEq "the count did not change" [llength $codes] 7

puts "\n== Ctrl+Z pops the correction, not an entry that changes nothing =="
sc_game undo
set codes [nagCodes [sc_pos getNags]]
check "the old move mark is back" [expr {1 in $codes && 2 ni $codes}] $codes
checkEq "still seven symbols" [llength $codes] 7
sc_game redo
set codes [nagCodes [sc_pos getNags]]
check "redo restores the correction" [expr {2 in $codes}] $codes
puts "\n== -check does not remove a mark either =="
# The removal tokens are checked like any other: a caller asks before it
# takes an undo point, so -check must leave the move exactly as it was.
resetMove $withMark
set before [nagCodes [sc_pos getNags]]
checkEq "X has a move mark to report" [sc_pos addNag X -check] 1
checkEq "and nothing was removed" [join [nagCodes [sc_pos getNags]]] [join $before]
checkEq "Y has the assessment to report" [sc_pos addNag Y -check] 1
checkEq "and still nothing was removed" [join [nagCodes [sc_pos getNags]]] [join $before]
# A move with no position mark answers no, and is left alone as well.
resetMove $noMark
set before [nagCodes [sc_pos getNags]]
checkEq "Y has nothing to report here" [sc_pos addNag Y -check] 0
checkEq "the move is untouched" [join [nagCodes [sc_pos getNags]]] [join $before]

puts "\n== a removal that takes a mark marks the game altered =="
# The dialog's own path removes marks now instead of clearing and rewriting them,
# and a removal has to dirty the game: otherwise ConfirmDiscard skips its save
# prompt and the edit is lost on the next game switch.
sc_game load 1
sc_move start
sc_move forward
pump
checkEq "a fresh load is not altered" [sc_game altered] 0
sc_pos addNag Y
checkEq "a removal that takes nothing leaves the game clean" [sc_game altered] 0
sc_pos addNag X
checkEq "a removal that takes the move mark alters the game" [sc_game altered] 1
check "and the mark is gone" [expr {1 ni [nagCodes [sc_pos getNags]]}] [sc_pos getNags]
catch {file delete -force $dir}

puts "\n== the context menu's own command strings =="
# The two PGN submenus send these; each has to reach the move unchanged.
foreach sym {! ? !? ?! !! ??} {
    resetMove {}
    eval [list addNag $sym]
    pump
    set codes [nagCodes [sc_pos getNags]]
    checkEq "menu '$sym' reaches the move" [lsearch -exact $codes [nagCode $sym]] 0
    checkEq "menu '$sym' says nothing" [llength $::alerts] 0
}
resetMove $noMark
eval [list addNag "+-"]
pump
checkEq "menu '+-' on a full move reports" [llength $::alerts] 1

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
