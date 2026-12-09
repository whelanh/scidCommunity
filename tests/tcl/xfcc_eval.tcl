# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# xfcc_eval.tcl -- the Evaluate button of the ICCF/LSS windows, without Tk.
#
#   tclsh tests/tcl/xfcc_eval.tcl
#
# The engine layer and the database are stubbed. Checked: only Your Turn games
# that sit exactly at the server's move count are searched, the engine gets the
# F2 preset's limits (or the fixed fallback), each best move is committed to
# its own database game, and a cancel or lost engine ends the pass cleanly.

set fails 0
set checks 0
proc check {label cond} {
    incr ::checks
    if {$cond} { puts "  ok   $label" } else { incr ::fails ; puts "  FAIL $label" }
}
proc checkEq {label got want} { check "$label (got '$got')" [expr {$got eq $want}] }
# The harness takes well under a second; a pass that waits forever fails here
# instead of holding the CI job until its six-hour limit.
after 30000 { puts "  FAIL a pass never ended (timed out after 30 s)" ; exit 1 }

set root [file normalize [file join [file dirname [info script]] .. ..]]
proc update {args} {}
proc catch_btn {} {}
proc tk_messageBox {args} { lappend ::boxes $args ; return ok }
proc winfo {args} { return 1 }
array set ::tr {Cancel Cancel
  LSSEvaluate Evaluate LSSEvaluating {Evaluating %s of %s} LSSEvaluated {done %s skipped %s failed %s}
  LSSNoDatabase nodb LSSNeedUpdate needupdate LSSEvaluateNoEngine noengine}

# environment
set ::curbase 1
set ::curfile a.si5
set ::inUse 1
proc sc_base {sub args} { switch $sub { current { return $::curbase } filename { return $::curfile } inUse { return $::inUse } } ; return 1 }
# The reader's game is pushed before a database game is loaded; a load with
# nothing pushed would replace it. The position is the game's end only after
# sc_move end.
set ::depth 0
proc sc_game {sub args} {
    switch $sub {
        variant { return [expr {[info exists ::variants($::loaded)] ? $::variants($::loaded) : 0}] }
        push { incr ::depth ; return }
        pop { incr ::depth -1 ; set ::loaded "" ; set ::atEnd 0 ; return }
        load { if {!$::depth} { set ::clobbered 1 } ; set ::loaded [lindex $args 0] ; set ::atEnd 0 ; return }
    }
}
proc sc_move {args} { if {$args eq "end"} { set ::atEnd 1 } }
proc sc_pos {args} { return [expr {$::atEnd ? $::fens($::loaded) : "start"}] }
namespace eval ::chessboard {}
proc ::chessboard::fromFen {f} { return [dict create fen $f] }
proc ::chessboard::legalMoves {p} { return [expr {[dict get $p fen] eq "mated" ? {} : {e2e4}}] }
namespace eval ::enginewin {}
namespace eval ::enginecfg {}
proc ::enginecfg::windowEngine {id last} { return [expr {$::f2 ne "" ? $::f2 : $last}] }
proc ::enginecfg::get {n} { return [expr {$n in {"" Gone} ? "" : [list $n]}] }
namespace eval ::enginelimits {}
proc ::enginelimits::forName {n {fb {}}} { return [expr {$::legacy ? [dict merge {depth {} movetime {}} $fb] : $::lim}] }
set ::legacy 0
proc ::enginelimits::goLimits {l} {
    set o {} ; foreach k {depth movetime} { if {[dict exists $l $k] && [dict get $l $k] ne ""} { lappend o [list $k [dict get $l $k]] } } ; return $o
}
namespace eval ::engineNoWin {}
proc ::engineNoWin::initEngine {id name cb} {
    if {$name eq "Broken"} { error "cannot start Broken" }
    set ::cb $cb ; lappend ::log "init $name"
}
proc ::engineNoWin::closeEngine {id} { lappend ::log close }
namespace eval ::engine {}
# After StopGo the engine layer swallows the stopped search's reply.
set ::stopped 0
proc ::engine::send {id what {data {}}} {
    if {$what eq "NewGame"} { lappend ::newgames $data }
    if {$what eq "StopGo"} { set ::stopped 1 }
    if {$what eq "Go"} {
        lappend ::log "go $data"
        regexp {fen (\S+)} [lindex $data 0] -> f0
        if {[info exists ::duringSearch($f0)]} { eval $::duringSearch($f0) }
        regexp {fen (\S+)} [lindex $data 0] -> f
        after idle [list if {!$::stopped} [list {*}$::cb [list InfoBestMove [list $::reply($f)]]]]
    }
}
namespace eval ::reviewprogress {}
set ::commits {}
# A commit with a note is logged with it, so the plain cases read as before.
proc ::reviewprogress::commitMoves {g moves {note ""}} {
    lappend ::commits [expr {$note eq "" ? [list $g $moves] : [list $g $moves $note]}] ; return ""
}
# The move is added to the borrowed game, then the PGN window's count is asked.
namespace eval ::ucifmt {}
proc ::ucifmt::sc_move_add {m} { if {!$::depth} { set ::clobbered 1 } ; return 0 }
namespace eval ::pgn {}
proc ::pgn::getRepetitionCount {} { expr {$::atEnd && [info exists ::reps($::loaded)] ? $::reps($::loaded) : 1} }
# the window namespace
namespace eval ::lss {
    variable games {x} yourTurnGames {1 2 3 4 5} statusText ""
    array set gameData {} ; array set gameToDbMap {}
}
proc ::lss::dictGetDefault {d k def} { expr {[dict exists $d $k] ? [dict get $d $k] : $def} }
proc ::lss::parseSanTokens {s} { return $s }
proc ::lss::dbMoves {n} { return $::dbm($n) }
proc ::lss::populateGameList {} { set ::repopulated 1 }
set ::widgets {}
foreach w {eval update send} { proc .lss.nb.yourturn.top.$w {args} "lappend ::widgets \[list $w {*}\$args\]" }
foreach {id srv db fen} {
  1 {e4 e5} {e4 e5} fenA
  2 {d4}    {d4 d5} fenB
  3 {c4}    {c4}    mated
  4 {Nf3}   {Nf3}   fenD
  5 {b3}    {b3}    fenE } {
    set ::lss::gameData($id) [dict create moves $srv]
    set ::lss::gameToDbMap($id) [expr {$id * 10}]
    set ::dbm([expr {$id * 10}]) $db
    set ::fens([expr {$id * 10}]) $fen
}
unset ::lss::gameToDbMap(5)   ;# no database game for this one
array set ::reply {fenA a2a3 fenD g1f3}
set ::f2 "Stockfish"
set ::lim {depth 20 movetime {}}
set ::log {}

source [file join $root tcl tools xfcc_eval.tcl]

puts "-- run"
set ::xfcceval::EngineId xfccEval
::xfcceval::run lss LSS .lss
checkEq "committed moves" $::commits {{10 a2a3} {40 g1f3}}
checkEq "limits sent" [lindex $::log 1] "go {position fen fenA} {{depth 20}}"
check "engine opened with F2 preset" [expr {[lindex $::log 0] eq "init Stockfish"}]
check "engine closed" [expr {[lindex $::log end] eq "close"}]
checkEq "status" $::lss::statusText "done 2 skipped 3 failed 0"
check "list refreshed" [info exists ::repopulated]
check "idle after run" [expr {!$::xfcceval::active}]
check "the reader's game is never replaced" [expr {![info exists ::clobbered] && $::depth == 0}]
checkEq "Evaluate reads Cancel and the other buttons are off during the pass" $::widgets \
    {{eval configure -text Cancel} {update state disabled} {send state disabled} {eval configure -text Evaluate} {update state !disabled} {send state !disabled}}

puts "-- variant comes from the evaluated game, not the reader's"
checkEq "NewGame variant" [lindex $::newgames 0] {analysis post_pv post_wdl 0}
set ::variants(40) 1
set ::commits {} ; set ::newgames {}
::xfcceval::run lss LSS .lss
checkEq "chess960 sent for game 40" [lindex $::newgames 1] {analysis post_pv post_wdl 1}
unset ::variants(40)

puts "-- a move that repeats a position for the third time is commented"
set ::commits {}
set ::reps(10) 3 ; set ::reps(40) 2
::xfcceval::run lss LSS .lss
checkEq "threefold flagged, twofold not" $::commits {{10 a2a3 {threefold repetition}} {40 g1f3}}
check "the reader's game is never replaced" [expr {![info exists ::clobbered] && $::depth == 0}]
unset ::reps(10) ::reps(40)

puts "-- an error in one game does not wedge the pass"
set ::commits {}
rename ::lss::dbMoves ::lss::dbMovesReal
proc ::lss::dbMoves {n} { if {$n == 10} { error "game gone" } ; return [::lss::dbMovesReal $n] }
::xfcceval::run lss LSS .lss
checkEq "other game still evaluated" $::commits {{40 g1f3}}
check "inactive afterwards" [expr {!$::xfcceval::active}]
checkEq "status" $::lss::statusText "done 1 skipped 3 failed 1"
rename ::lss::dbMoves {} ; rename ::lss::dbMovesReal ::lss::dbMoves

puts "-- game edited during the search is not written to"
set ::commits {}
set ::duringSearch(fenA) {set ::dbm(10) {e4 e5 Nc3}}
::xfcceval::run lss LSS .lss
checkEq "edited game skipped, other written" $::commits {{40 g1f3}}
checkEq "status" $::lss::statusText "done 1 skipped 4 failed 0"
unset ::duringSearch(fenA) ; set ::dbm(10) {e4 e5}

puts "-- database switched during the search ends the pass"
set ::commits {}
set ::duringSearch(fenA) {set ::curbase 2}
::xfcceval::run lss LSS .lss
checkEq "nothing written" $::commits {}
check "inactive afterwards" [expr {!$::xfcceval::active}]
checkEq "status" $::lss::statusText "done 0 skipped 0 failed 1"
unset ::duringSearch(fenA) ; set ::curbase 1

puts "-- same slot, different database file ends the pass"
set ::commits {}
set ::duringSearch(fenA) {set ::curfile b.si5}
::xfcceval::run lss LSS .lss
checkEq "nothing written" $::commits {}
unset ::duringSearch(fenA) ; set ::curfile a.si5

puts "-- a second press during a search cancels the pass"
set ::commits {}
set ::duringSearch(fenA) {after 0 {::xfcceval::run lss LSS .lss}}
::xfcceval::run lss LSS .lss
checkEq "nothing written" $::commits {}
checkEq "status" $::lss::statusText "done 0 skipped 0 failed 0"
check "the search was stopped" $::stopped
unset ::duringSearch(fenA)
# The stopped search's reply may still be queued: let it go before the next pass.
after idle {set ::settled 1} ; vwait ::settled ; set ::stopped 0
::xfcceval::run lss LSS .lss
checkEq "the next pass runs in full" $::commits {{10 a2a3} {40 g1f3}}

puts "-- the engine going away mid-search ends the pass"
set ::commits {}
set ::duringSearch(fenA) {set ::stopped 1 ; after 0 [list {*}$::cb {InfoDisconnected {}}]}
::xfcceval::run lss LSS .lss
checkEq "nothing written" $::commits {}
checkEq "status" $::lss::statusText "done 0 skipped 0 failed 1"
unset ::duringSearch(fenA)
# The stopped search's reply may still be queued: let it go before the next pass.
after idle {set ::settled 1} ; vwait ::settled ; set ::stopped 0

puts "-- an engine refusing a search ends the pass"
set ::commits {}
unset ::reply(fenA)
::xfcceval::run lss LSS .lss
checkEq "no later game is tried" $::commits {}
checkEq "status" $::lss::statusText "done 0 skipped 0 failed 1"
set ::reply(fenA) a2a3

puts "-- a game that disagrees with the server is left alone; database game 1 is a game"
set ::commits {}
set ::dbm(20) {e4}
set ::lss::gameToDbMap(4) 1 ; set ::dbm(1) {Nf3} ; set ::fens(1) fenD
::xfcceval::run lss LSS .lss
checkEq "same length, other move: skipped; game 1 written" $::commits {{10 a2a3} {1 g1f3}}
checkEq "status" $::lss::statusText "done 2 skipped 3 failed 0"
set ::dbm(20) {d4 d5} ; set ::lss::gameToDbMap(4) 40

puts "-- an engine that does not start"
set ::f2 Broken ; set ::boxes {} ; set ::log {}
::xfcceval::run lss LSS .lss
checkEq "its error is shown" [lindex $::boxes 0 1] "cannot start Broken"
checkEq "and it is closed" $::log close
set ::f2 Stockfish

puts "-- no database, no games"
set ::inUse 0 ; set ::boxes {}
::xfcceval::run lss LSS .lss
checkEq "no database: refused" [lindex $::boxes 0 1] nodb
set ::inUse 1 ; set ::lss::games {} ; set ::boxes {}
::xfcceval::run lss LSS .lss
checkEq "no games read yet: refused" [lindex $::boxes 0 1] needupdate
set ::lss::games {x}

puts "-- an ICCF game not started yet"
namespace eval ::iccf { array set gameData {1 {}} ; array set gameToDbMap {1 10} }
proc ::iccf::gameStarted {d} { return 0 }
checkEq "skipped" [::xfcceval::one iccf 1 xfccEval {} [::xfcceval::baseId]] skipped

puts "-- legacy preset: the window's global limits apply"
set ::legacy 1
set ::enginewin::depth_limit 66 ; set ::enginewin::movetime_limit 310000
checkEq "global limits used" [::xfcceval::limits Stockfish] {{depth 66} {movetime 310000}}
set ::legacy 0
puts "-- fallback limits"
set ::lim {depth {} movetime {}}
checkEq "fixed movetime" [::xfcceval::limits Stockfish] {{movetime 5000}}

puts "-- no engine"
set ::f2 ""
set ::boxes {}
::xfcceval::run lss LSS .lss
checkEq "refused with message" [lindex $::boxes 0 1] noengine 
set ::enginewin_lastengine(1) Komodo
checkEq "no F2 preset: the engine window's last one" [::xfcceval::engineName] Komodo
set ::f2 Gone
checkEq "an F2 preset since deleted: none" [::xfcceval::engineName] ""

puts "\n$::checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
