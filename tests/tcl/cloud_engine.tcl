#!/usr/bin/env tclsh
# Copyright (C) 2026 scidCommunity contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# cloud_engine.tcl -- Offline tests for Lichess Cloud & ChessDB engine protocol.
#
#   tclsh tests/tcl/cloud_engine.tcl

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
source [file join $root tcl enginecomm.tcl]
source [file join $root tcl tools cloud_engine.tcl]

puts "provider key normalization"
checkEq "lichess canonical" [::cloudengine::providerKey "cloud://lichess"] "lichess"
checkEq "chessdb canonical" [::cloudengine::providerKey "cloud://chessdb"] "chessdb"
checkEq "lichess URL"       [::cloudengine::providerKey "https://lichess.org"] "lichess"
checkEq "chessdb URL"       [::cloudengine::providerKey "https://chessdb.cn"] "chessdb"
checkEq "unknown target"    [::cloudengine::providerKey "cloud://unknown"] ""

puts "\nLichess Cloud JSON parser"
set lichessSample {{"fen":"rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1","knodes":41234,"depth":42,"pvs":[{"moves":"c7c5 g1f3 d7d6","cp":28},{"moves":"e7e5 g1f3 b8c6","cp":35},{"moves":"c7c6 d2d4 d7d5","mate":-4}]}}
set pvsWhite [::cloudengine::parseLichessJson $lichessSample 0]
checkEq "Lichess parses 3 PVs" [llength $pvsWhite] 3
checkEq "PV1 multipv=1" [lindex $pvsWhite 0 0] 1
checkEq "PV1 depth=42" [lindex $pvsWhite 0 1] 42
checkEq "PV1 nodes=41234000" [lindex $pvsWhite 0 3] 41234000
checkEq "PV1 white cp=28" [lindex $pvsWhite 0 8] 28
checkEq "PV1 score_type=cp" [lindex $pvsWhite 0 9] "cp"
checkEq "PV1 moves" [lindex $pvsWhite 0 11] "c7c5 g1f3 d7d6"
checkEq "PV3 mate=-4" [lindex $pvsWhite 2 8] -4
checkEq "PV3 score_type=mate" [lindex $pvsWhite 2 9] "mate"

set pvsBlack [::cloudengine::parseLichessJson $lichessSample 1]
checkEq "Black-to-move flips cp +28 -> -28" [lindex $pvsBlack 0 8] -28
checkEq "Black-to-move flips mate -4 -> +4" [lindex $pvsBlack 2 8] 4

checkEq "Lichess 404 error body returns empty" \
    [::cloudengine::parseLichessJson {{"error":"Not found"}} 0] {}

puts "\nChessDB JSON parser & score normalization"
checkEq "normal cp score" [::cloudengine::normalizeChessdbScore 35] {35 cp}
checkEq "mate in 3 (29995)" [::cloudengine::normalizeChessdbScore 29995] {3 mate}
checkEq "mated in 1 (-29999)" [::cloudengine::normalizeChessdbScore -29999] {-1 mate}

set cdbAll {{"status":"ok","moves":[{"uci":"c7c5","san":"c5","score":-1,"rank":2,"winrate":"1.73","drawrate":"96.40","lossrate":"1.87"},{"uci":"e7e5","san":"e5","score":-5,"rank":1,"winrate":"1.50","drawrate":"95.00","lossrate":"3.50"},{"uci":"e7e6","san":"e6","score":-12,"rank":1,"winrate":"1.20","drawrate":"94.80","lossrate":"4.00"}]}}
set cdbPv  {{"status":"ok","score":-1,"depth":27,"pv":["c7c5","g1f3","e7e6"],"pvSAN":["c5","Nf3","e6"]}}
set cdbMsgs [::cloudengine::buildChessdbPVs $cdbAll $cdbPv 2]
checkEq "ChessDB respects maxPv=2" [llength $cdbMsgs] 2
checkEq "ChessDB PV1 merges querypv line" [lindex $cdbMsgs 0 11] "c7c5 g1f3 e7e6"
checkEq "ChessDB PV1 merges querypv depth" [lindex $cdbMsgs 0 1] 27
checkEq "ChessDB PV1 score" [lindex $cdbMsgs 0 8] -1
checkEq "ChessDB PV1 WDL per-mille" [lindex $cdbMsgs 0 10] {17 964 19}
checkEq "ChessDB PV2 move" [lindex $cdbMsgs 1 11] "e7e5"
checkEq "ChessDB PV2 WDL per-mille" [lindex $cdbMsgs 1 10] {15 950 35}
checkEq "ChessDB unknown status returns empty" \
    [::cloudengine::buildChessdbPVs {{"status":"unknown"}} {{"status":"unknown"}} 3] {}

puts "\n::engine::connect cloud lifecycle (mocked transport)"
set ::cloudengine::debounceMs 0
set ::received {}
proc testCallback {msg} {
    lappend ::received $msg
    if {[lindex $msg 0] eq "InfoBestMove"} {
        set ::doneFlag 1
    }
}
proc mockTransport {url cb} {
    if {[string match "*lichess.org*" $url]} {
        after 1 [list {*}$cb 1 $::lichessSample ""]
    } elseif {[string match "*action=queryall*" $url]} {
        after 1 [list {*}$cb 1 $::cdbAll ""]
    } else {
        after 1 [list {*}$cb 1 $::cdbPv ""]
    }
    return "mock_1"
}
set ::cloudengine::transportCmd mockTransport

# Test Lichess Cloud end-to-end
::engine::setLogCmd 91 "" ""
::engine::connect 91 testCallback "cloud://lichess" {} "cloud"
check "Lichess cloud connection reports connected" [::engine::connected 91]
checkEq "::engine::pid returns empty string for cloud channel" [::engine::pid 91] ""
::engine::send 91 SetOptions [list [list MultiPV 2]]
::engine::send 91 NewGame [list {}]
::engine::send 91 Go [list "position fen rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1" {}]
set ::doneFlag 0
after 2000 {set ::doneFlag timeout}
vwait ::doneFlag
checkEq "Lichess cloud finished Go without timeout" $::doneFlag 1
set types [lmap m $::received {lindex $m 0}]
check "received InfoConfig" [expr {"InfoConfig" in $types}]
check "received InfoReady"  [expr {"InfoReady" in $types}]
check "received InfoGo"     [expr {"InfoGo" in $types}]
check "received InfoPV"     [expr {"InfoPV" in $types}]
check "received InfoBestMove" [expr {"InfoBestMove" in $types}]
set bm [lindex [lsearch -inline -index 0 $::received "InfoBestMove"] 1 0]
checkEq "Lichess bestmove is c7c5" $bm "c7c5"
::engine::close 91
check "closed Lichess cloud reports disconnected" [expr {![::engine::connected 91]}]

# Test ChessDB end-to-end (including logRecv formatting without command substitution)
set ::received {}
set ::cdbLogs {}
proc logCdbRecv {line} { lappend ::cdbLogs $line }
::engine::setLogCmd 92 logCdbRecv ""
::engine::connect 92 testCallback "cloud://chessdb" {} "cloud"
::engine::send 92 SetOptions [list [list MultiPV 2]]
::engine::send 92 NewGame [list {}]
::engine::send 92 Go [list "position fen rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1" {}]
set ::doneFlag 0
after 2000 {set ::doneFlag timeout}
vwait ::doneFlag
checkEq "ChessDB cloud finished Go without timeout" $::doneFlag 1
set pvMsgs [lsearch -all -inline -index 0 $::received "InfoPV"]
checkEq "ChessDB emitted 2 InfoPV lines" [llength $pvMsgs] 2
checkEq "ChessDB PV1 has WDL" [lindex $pvMsgs 0 1 10] {17 964 19}
check {ChessDB logRecv captured [all] and [pv] lines} [expr {[llength $::cdbLogs] == 2 && [string match {\[all\] *} [lindex $::cdbLogs 0]]}]
::engine::close 92

puts "\nposition replay with sc_move addSan and failure handling"
set ::replayMoves {}
proc sc_game {sub args} { return "" }
proc sc_move {sub args} {
    if {$sub ne "addSan"} { error "unknown subcommand $sub" }
    set mv [lindex $args 0]
    if {$mv eq "illegal"} { error "illegal move" }
    lappend ::replayMoves $mv
}
proc sc_pos {sub} { return "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1" }
checkEq "position startpos moves (empty) returns startpos, not sc_pos fen" \
    [::cloudengine::resolvePositionToFen "position startpos moves"] \
    "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
checkEq "position fen ... moves (empty) strips trailing moves" \
    [::cloudengine::resolvePositionToFen "position fen 8/8/8/8/8/8/4K3/4k3 w - - 0 1 moves"] \
    "8/8/8/8/8/8/4K3/4k3 w - - 0 1"
set replayedFen [::cloudengine::resolvePositionToFen "position startpos moves e2e4"]
checkEq "resolvePositionToFen calls sc_move addSan" $::replayMoves {e2e4}
checkEq "resolvePositionToFen returns replayed FEN" $replayedFen "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1"
checkEq "resolvePositionToFen returns empty on replay error" \
    [::cloudengine::resolvePositionToFen "position startpos moves e2e4 illegal"] ""
rename sc_game ""
rename sc_move ""
rename sc_pos ""

puts "\npipe channel cleanup uses ::close"
set tmpPipe [open [file join [expr {[info exists env(TMPDIR)] ? $env(TMPDIR) : "/tmp"}] "scid_ce_pipe_[pid]"] w+]
::cloudengine::cancelFetch_ "fd:$tmpPipe"
check "cancelFetch_ actually closes channel" [expr {$tmpPipe ni [chan names]}]
catch {file delete -force [file join [expr {[info exists env(TMPDIR)] ? $env(TMPDIR) : "/tmp"}] "scid_ce_pipe_[pid]"]}

puts "\nChessDB removes completed part handle before second part finishes"
::engine::setLogCmd 93 "" ""
::engine::connect 93 testCallback "cloud://chessdb" {} "cloud"
set ch93 $::engconn(channel_93)
set gen93 $::cloudengine::state(93,gen)
set ::cloudengine::state(93,cdb_all_done) 0
set ::cloudengine::state(93,cdb_pv_done) 0
set ::cloudengine::state(93,cdb_all_handle) "th_all"
set ::cloudengine::state(93,cdb_pv_handle) "th_pv"
set ::cloudengine::state(93,handles) [list "th_all" "th_pv"]
::cloudengine::onChessdbPart_ 93 $ch93 $gen93 1 "all" 1 {{"status":"ok","moves":[]}} ""
checkEq "completed 'all' handle removed while 'pv' still pending" $::cloudengine::state(93,handles) [list "th_pv"]
::engine::close 93

puts "\nnon-analysis cloud engine guards"
set ::engines(list) [list \
    [list "Legacy Broken URL" "/usr/bin/old" {} "." 2500 400 "\"unclosed" 1 {}] \
    [list "Stockfish" "/usr/bin/stockfish" {} "." 3635 100 {} 1 {}] \
    [list "Lichess Cloud" "cloud://lichess" {} "." 0 200 {} 3 {}] \
    [list "ChessDB" "cloud://chessdb" {} "." 0 300 {} 3 {}]]
source [file join $root tcl enginecfg.tcl]
check "isCloud detects Lichess Cloud" [::enginecfg::isCloud [lindex $::engines(list) 2]]
check "isCloud false for Stockfish" [expr {![::enginecfg::isCloud [lindex $::engines(list) 1]]}]
checkEq "localNames leaves out the cloud presets, in last-used order" \
    [::enginecfg::localNames] [list "Legacy Broken URL" "Stockfish"]
proc ::options.store {args} {}
source [file join $root tcl tools finish_game.tcl]
checkEq "finishgame excludes cloud engines even with malformed legacy URL preset" \
    [::finishgame::engineNames] [list "Legacy Broken URL" "Stockfish"]

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
