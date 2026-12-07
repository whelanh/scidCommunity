# Copyright (C) 2026 scidCommunity contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# setup_chess960.tcl -- Chess960 position number in the Set Up Start Board dialog.
#
#   xvfb-run -a ./scidCommunity tests/tcl/setup_chess960.tcl
#
# Needs the app (the dialog), so it boots tcl/start.tcl itself.
set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl start.tcl]
set ::autoLoadBases {}

set fails 0
set checks 0
proc check {label cond} {
    incr ::checks
    if {[uplevel 1 [list expr $cond]]} { puts "  ok   $label" } else { incr ::fails; puts "  FAIL $label" }
}

# Numbering: known anchors, bijection and round trip.
check "518 is the orthodox array" {[::chess960::backRank 518] eq "RNBQKBNR"}
check "0 is BBQNNRKR" {[::chess960::backRank 0] eq "BBQNNRKR"}
check "959 is RKRNNQBB" {[::chess960::backRank 959] eq "RKRNNQBB"}
set seen {}
set ok 1
for {set n 0} {$n < 960} {incr n} {
    dict set seen [::chess960::backRank $n] 1
    if {[::chess960::number [::chess960::fen $n]] != $n} { set ok 0 }
}
check "960 distinct arrays" {[dict size $seen] == 960}
check "number inverts fen for every position" {$ok}
check "out of range gives no FEN" {[::chess960::fen 960] eq "" && [::chess960::fen -1] eq "" && [::chess960::fen x] eq ""}
check "middlegame is not a start position" {[::chess960::number "rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6 0 2"] eq ""}
check "mirrored back ranks only" {[::chess960::number "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNN w - - 0 1"] eq ""}

# The dialog.
setupBoard
update
set w .setup
check "dialog has the number field" {[winfo exists $w.r.c960.e]}
check "starting board shows 518" {$::setup960 == 518}

set ::setup960 0
setSetupBoardTo960
check "entering 0 sets the board" {[lindex $::setupFen 0] eq "bbqnnrkr/pppppppp/8/8/8/8/PPPPPPPP/BBQNNRKR"}
check "number stays 0" {$::setup960 == 0}

set ::setupFen "rkrnnqbb/pppppppp/8/8/8/8/PPPPPPPP/RKRNNQBB w KQkq - 0 1"
check "pasted FEN gives 959" {$::setup960 == 959}

setSetupBoardToFen $w "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
check "initial board gives 518" {$::setup960 == 518}
set ::setupBd [string replace $::setupBd 0 0 .]
set ::setupFen [makeSetupFen]
check "edited board clears the number" {$::setup960 eq ""}

set ::setup960 960
setSetupBoardTo960
check "out of range leaves the board alone" {[lindex $::setupFen 0] ne ""}

# Tags written when the dialog is accepted.
set ::setup960 0
setSetupBoardTo960
exitSetupBoard
set x [sc_game tag get Extra]
check "960 start sets Variant tag" {[string match {*Variant "Chess960"*} $x]}
check "960 start sets Position tag" {[string match {*Position "0"*} $x]}
setupTag960 518
set x [sc_game tag get Extra]
check "518 clears Position tag" {![string match {*Position*} $x]}

destroy $w
check "trace removed with the dialog" {[trace info variable ::setupFen] eq ""}
# The count line the harness manifest and the preflight read: a run that says
# how many checks it made can be told apart from a run that made none.
puts "$::checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
