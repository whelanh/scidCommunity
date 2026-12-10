#!/usr/bin/env tclsh
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_cloud.tcl -- the Lichess cloud pre-pass, decided and driven without a
# network and without a real engine.
#
#   tclsh tests/tcl/review_cloud.tcl
#
# ::lichess_eval's async entry point is stubbed: a request is recorded and its
# callback held, and the test decides when (and whether) the reply lands. That is
# the property the driver has to have - the pass must never wait on the network -
# so the stub is the assertion, not a convenience.

set fails 0
set checks 0

proc check {name cond} {
    global fails checks
    incr checks
    if {![uplevel 1 [list expr $cond]]} {
        incr fails
        puts "FAIL $name"
    }
}

proc checkEq {name got want} {
    global fails checks
    incr checks
    if {$got ne $want} {
        incr fails
        puts "FAIL $name -- got '$got' want '$want'"
    }
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl tools accuracy.tcl]
source [file join $root tcl tools move_labels.tcl]
source [file join $root tcl tools score_seed.tcl]
source [file join $root tcl enginecfg.tcl]
source [file join $root tcl tools engine_limits.tcl]
source [file join $root tcl tools game_review.tcl]
source [file join $root tcl tools review_cloud.tcl]
source [file join $root tcl tools review_driver.tcl]
source [file join $root tcl tools review_verify.tcl]

# ------------------------------------------------------------------ stubs --
# The engine layer, as tests/tcl/review_driver.tcl stubs it: what the driver
# sends, not how a pipe to Stockfish works.
set ::sent {}
set ::closed {}
set ::connseq 0
namespace eval ::engine {}
proc ::engine::setLogCmd {id args} {}
proc ::engine::connect {id callback exe args {protocols {uci xboard}}} {
    incr ::connseq
    set ::engconn(channel_$id) chan$::connseq
    set ::engconn(callback_$id) $callback
    set ::engine_callback $callback
    lappend ::sent [list connect $id $exe $args $protocols]
}
proc ::engine::send {id msg args} {
    lappend ::sent [list send $id $msg [lindex $args 0]]
}
proc ::engine::close {id} {
    unset -nocomplain ::engconn(channel_$id)
    unset -nocomplain ::engconn(callback_$id)
    lappend ::closed $id
}

proc feed {msgType msgData} {
    {*}$::engine_callback [list $msgType $msgData]
}

# ::lichess_eval's transport, stubbed. A request is recorded and the callback is
# held: nothing answers until the test says so, which is exactly the "never block
# the run on the cloud" contract.
namespace eval ::lichess_eval {}
set ::cloudRequests {}
set ::cloudCallbacks {}
# Set to 1 to make the transport fail to start: ::reviewcloud::query's catch
# branch, which is what a broken transport (no curl, no http package) looks like
# from the module above it.
set ::cloudThrow 0
proc ::lichess_eval::cloudEvalAsync {fen variant mpv callback {group ""}} {
    if {$::cloudThrow} {
        error {couldn't execute "curl": no such file or directory}
    }
    lappend ::cloudRequests [list $fen $variant $mpv $group]
    lappend ::cloudCallbacks $callback
    return "stubfd[llength $::cloudCallbacks]"
}

# The reply lands. `ok 0` is a transport failure.
proc cloudAnswer {json {ok 1}} {
    if {![llength $::cloudCallbacks]} { error "no cloud request in flight" }
    set cb [lindex $::cloudCallbacks end]
    set ::cloudCallbacks [lrange $::cloudCallbacks 0 end-1]
    {*}$cb $ok $json ""
}

# One cloud reply body. `pvs` is {{moves score kind} ...}, kind cp or mate.
proc cloudJson {depth pvs} {
    set items {}
    foreach pv $pvs {
        lassign $pv moves score kind
        if {$kind eq "mate"} {
            lappend items "{\"moves\":\"$moves\",\"mate\":$score}"
        } else {
            lappend items "{\"moves\":\"$moves\",\"cp\":$score}"
        }
    }
    return "{\"fen\":\"stub\",\"knodes\":100,\"depth\":$depth,\"pvs\":\[[join $items ,]\]}"
}

set ::WIDE {
    {{e2e4 e7e5 g1f3} 20 cp}
    {{d2d4 d5 c2c4} 10 cp}
    {{c2c4 e5} 5 cp}
}

# How many of one engine message the pass has sent.
proc sentCount {msg} {
    set n 0
    foreach e $::sent {
        if {[lindex $e 2] eq $msg} { incr n }
    }
    return $n
}

# One position per pass unless a test asks for more: the interesting decision is
# per position, and a pass that finishes is the simplest thing to assert on.
set ::enginecfg {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {}}
set ::START {position startpos}
set ::BLACK {position fen rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1}
set ::BLACK2 {position fen rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 7 12}

set ::results ""
set ::doneCalls 0
proc onDone {results} {
    set ::results $results
    incr ::doneCalls
}

# Start a pass over `positions`, hand it the handshake, and stop: whatever the
# driver does next (wait for the cloud, or send Go) has happened by the return.
proc newPass {positions mpv lim {cloud 1} {variant standard}} {
    set ::sent {}
    set ::results ""
    set ::doneCalls 0
    set ::cloudRequests {}
    set ::cloudCallbacks {}
    set err [::reviewdriver::start $::enginecfg $positions $mpv $lim {} ::onDone $cloud $variant]
    feed InfoConfig {}
    return ""
}

# A local search that reached `depth`, in the driver's own line shape.
proc localLines {depth} {
    feed InfoPV [list 1 $depth $depth 900 300 0 0 120 20 cp 0 e2e4 e7e5]
    feed InfoPV [list 2 $depth $depth 900 300 0 0 120 10 cp 0 d2d4 d5]
    feed InfoPV [list 3 $depth $depth 900 300 0 0 120 5 cp 0 c2c4 e5]
}

# Finish a pass that is still running, so a check that failed does not leave the
# next section unable to start one ("engine 20 is already running a pass").
proc drainPass {} {
    if {![llength [array names ::reviewdriver::job]]} { return }
    localLines 18
    feed InfoBestMove {}
}

puts "the comparison"

checkEq "a depth bound with the cloud at the bound is the cloud" \
    [::reviewcloud::decide 18 0 18 0] cloud
checkEq "a depth bound the cloud beats is the cloud" \
    [::reviewcloud::decide 18 0 22 0] cloud
checkEq "a cloud shallower than the depth bound is local" \
    [::reviewcloud::decide 18 0 17 0] local
checkEq "with a time cap the deeper evaluation wins" \
    [::reviewcloud::decide 18 900 22 20] cloud
checkEq "and a tie goes to the local engine" \
    [::reviewcloud::decide 18 900 20 20] local
checkEq "a cloud under the local depth loses even under a depth bound" \
    [::reviewcloud::decide 30 900 20 22] local
checkEq "under a depth bound only, a cloud at the bound is the cloud" \
    [::reviewcloud::reaches 18 18] 1
checkEq "and a shallower one does not" [::reviewcloud::reaches 18 17] 0
checkEq "no depth bound means no ceiling to match" [::reviewcloud::reaches 0 40] 0
# The stop/cancel rule under a time cap: only a reply PAST the bound settles the
# position early. At the bound the search can still tie with it, and the tie is
# the local engine's, so that reply waits for the comparison at completion.
checkEq "a reply past the depth bound is unambiguously deeper" \
    [::reviewcloud::deeper 18 19] 1
checkEq "a reply at the depth bound is not" [::reviewcloud::deeper 18 18] 0
checkEq "and no depth bound means nothing to be past" [::reviewcloud::deeper 0 40] 0

puts "\nthe FEN the cloud is asked about"

checkEq "startpos is the standard start position" \
    [lrange [split [::reviewcloud::fenForSpec {position startpos}] " "] 0 3] \
    {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -}
checkEq "and its moves are played out" \
    [lrange [split [::reviewcloud::fenForSpec {position startpos moves e2e4}] " "] 0 3] \
    {rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3}
checkEq "a FEN header is replayed too" \
    [lrange [split [::reviewcloud::fenForSpec $::BLACK2] " "] 0 3] \
    {rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3}
checkEq "a spec that cannot be followed has no FEN" \
    [::reviewcloud::fenForSpec {position startpos moves e2e4 e2e4}] ""
checkEq "and neither has a header this cannot read" \
    [::reviewcloud::fenForSpec {position nowhere}] ""
set blackFen [::reviewcloud::fenForSpec $::BLACK]
set blackFen2 [::reviewcloud::fenForSpec $::BLACK2]
checkEq "the cache key drops the move counters" \
    [::reviewcloud::key $blackFen] [::reviewcloud::key $blackFen2]
checkEq "but keeps the en-passant square" \
    [::reviewcloud::key $blackFen] \
    "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3"

puts "\nnormalisation to the driver's convention"

set entry [::reviewcloud::parse [cloudJson 30 $::WIDE] \
    {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1}]
checkEq "the reply's depth is kept" [::reviewcloud::depth $entry] 30
set white [::reviewcloud::lines $entry 3]
checkEq "White to move: the cloud's score is already the mover's" \
    [lindex [dict get $white 1] 1] 20
checkEq "and the primary line's moves are kept" \
    [lindex [dict get $white 1] 3] {e2e4 e7e5 g1f3}
checkEq "the second line keeps its slot" [lindex [dict get $white 2] 1] 10

set entry [::reviewcloud::parse [cloudJson 30 $::WIDE] $blackFen]
set black [::reviewcloud::lines $entry 3]
checkEq "Black to move: the cloud's score is negated to the mover" \
    [lindex [dict get $black 1] 1] -20
checkEq "and so is the second line" [lindex [dict get $black 2] 1] -10

set mateJson [cloudJson 24 {
    {{e2e4 e7e5} 3 mate}
    {{d2d4 d5} 10 cp}
    {{c2c4 e5} 5 cp}
}]
set entry [::reviewcloud::parse $mateJson $blackFen]
set lines [::reviewcloud::lines $entry 3]
checkEq "a mate distance is the app's mate line" [lindex [dict get $lines 1] 2] mate
checkEq "and it is negated for the side that is being mated" \
    [lindex [dict get $lines 1] 1] -3
checkEq "which the driver scores with its own mate encoding" \
    [::reviewdriver::lineScore [dict get $lines 1]] [::movelabels::mateToCp -3]
set entry [::reviewcloud::parse $mateJson {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1}]
checkEq "and left alone for the side that is mating" \
    [lindex [dict get [::reviewcloud::lines $entry 3] 1] 1] 3

puts "\na reply the verdict cannot use"

set thin [::reviewcloud::parse [cloudJson 30 {{{e2e4 e7e5} 20 cp}}] $blackFen]
checkEq "one line for a three-line verdict is not a shortcut" \
    [::reviewcloud::lines $thin 3] ""
checkEq "a reply with no evaluation is no evaluation" \
    [::reviewcloud::parse "{\"error\":\"No cloud evaluation available\"}" $blackFen] ""
checkEq "and a reply with no depth is unusable too" \
    [::reviewcloud::parse "{\"pvs\":\[{\"moves\":\"e2e4\",\"cp\":3}\]}" $blackFen] ""

puts "\ndepth bound only: the cloud at the depth asked for skips the search"

::reviewcloud::reset
checkEq "the pass starts" [newPass [list [list 0 $::START]] 3 {depth 20 movetime {}}] ""
checkEq "the cloud is asked about the position" [llength $::cloudRequests] 1
# Its own group, not the eval pane's stream: the worker keeps one pending
# request per group, and a shared one dropped this pass's request whenever the
# eval pane asked about the board - the pre-pass then waited out its deadline
# and searched every position locally.
checkEq "under the pre-pass's own group" \
    [lindex $::cloudRequests 0 3] review
checkEq "and no search is sent while the answer is out" [sentCount Go] 0
# The stub has not answered: this is the "no synchronous network call" property.
checkEq "the pass has produced nothing yet" $::doneCalls 0
cloudAnswer [cloudJson 25 $::WIDE]
checkEq "a reply at the depth asked for is adopted with no Go at all" [sentCount Go] 0
checkEq "and the pass finishes" $::doneCalls 1
checkEq "the cloud's lines are the position's result" \
    [lindex [dict get [dict get $::results 0] 1] 1] 20
checkEq "the evaluation says where it came from" \
    [dict get [dict get [::reviewdriver::status] sources] 0] {source cloud depth 25}

::reviewcloud::reset
checkEq "a shallower cloud starts a pass too" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime {}}] ""
cloudAnswer [cloudJson 16 $::WIDE]
checkEq "a cloud under the depth bound is not adopted" [sentCount Go] 1
checkEq "and the position is searched locally" \
    [lindex [lindex $::sent end] 3 1] {{depth 20}}
localLines 20
feed InfoBestMove {}
checkEq "the pass finishes on the local lines" \
    [dict get [dict get [::reviewdriver::status] sources] 0] {source local depth 20}

puts "\na time cap: the deeper evaluation wins when the search ends"

::reviewcloud::reset
checkEq "the search runs beside the query" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime 900}] ""
checkEq "the cloud is asked" [llength $::cloudRequests] 1
checkEq "and the local search is sent at once" [sentCount Go] 1
cloudAnswer [cloudJson 25 $::WIDE]
localLines 18
feed InfoBestMove {}
checkEq "a deeper cloud wins" \
    [lindex [dict get [dict get $::results 0] 1] 0] 25
checkEq "and the run says the cloud answered it" \
    [dict get [dict get [::reviewdriver::status] sources] 0] {source cloud depth 25}

::reviewcloud::reset
checkEq "a second capped pass starts" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime 900}] ""
cloudAnswer [cloudJson 12 $::WIDE]
localLines 18
feed InfoBestMove {}
checkEq "a shallower cloud loses to the search" \
    [lindex [dict get [dict get $::results 0] 1] 0] 18
checkEq "and the run says local" \
    [dict get [dict get [::reviewdriver::status] sources] 0] {source local depth 18}

::reviewcloud::reset
checkEq "a tie is the local engine's" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime 900}] ""
cloudAnswer [cloudJson 18 $::WIDE]
localLines 18
feed InfoBestMove {}
checkEq "at the same depth the local lines are kept" \
    [lindex [dict get [dict get $::results 0] 1] 1] 20
checkEq "and the source is local" \
    [dict get [dict get [::reviewdriver::status] sources] 0] {source local depth 18}

# D > C > L: the cloud is under the depth bound and still beats the search the
# time cap cut short. This is why the comparison cannot happen before the search.
::reviewcloud::reset
checkEq "a capped pass with a depth bound starts" \
    [newPass [list [list 0 $::START]] 3 {depth 30 movetime 900}] ""
cloudAnswer [cloudJson 20 $::WIDE]
localLines 12
feed InfoBestMove {}
checkEq "the cloud wins though it is under the depth bound" \
    [lindex [dict get [dict get $::results 0] 1] 0] 20

puts "\na depth bound and a time cap: only a reply past the bound stops the search"

::reviewcloud::reset
checkEq "the capped pass starts" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime 900}] ""
checkEq "the local search is running" [sentCount Go] 1
cloudAnswer [cloudJson 21 $::WIDE]
checkEq "a cloud deeper than the bound cancels it" [sentCount StopGo] 1
localLines 15
feed InfoBestMove {}
checkEq "and the cloud's lines are what the position keeps" \
    [lindex [dict get [dict get $::results 0] 1] 0] 21
checkEq "with the cloud named as the source" \
    [dict get [dict get [::reviewdriver::status] sources] 0] {source cloud depth 21}

# C == D under a time cap. The search can still reach the bound, so a tie with the
# cloud is possible and the tie is the local engine's: the reply must not cancel
# the search. It is compared when the search ends, and there it loses the tie.
::reviewcloud::reset
checkEq "a capped pass at the bound starts" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime 900}] ""
cloudAnswer [cloudJson 20 $::WIDE]
checkEq "a cloud merely at the bound does not cancel it" [sentCount StopGo] 0
localLines 20
feed InfoBestMove {}
checkEq "the tie keeps the local engine's lines" \
    [dict get [dict get [::reviewdriver::status] sources] 0] {source local depth 20}

# The same reply, held in the cache. A cached entry is adopted without searching
# under a depth bound only; under a time cap a cached evaluation at the bound is
# no more decisive than a fresh one, and the position is searched.
::reviewcloud::reset
checkEq "a depth-only pass seeds the cache" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime {}}] ""
cloudAnswer [cloudJson 20 $::WIDE]
checkEq "the depth-only rule adopts a reply at the bound" \
    [dict get [dict get [::reviewdriver::status] sources] 0] {source cloud depth 20}
checkEq "the capped pass starts" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime 900}] ""
checkEq "a cached evaluation at the bound does not skip the search" [sentCount Go] 1
checkEq "and nothing is asked about a position the cache holds" \
    [llength $::cloudRequests] 0
localLines 20
feed InfoBestMove {}
checkEq "the tie is the local engine's here too" \
    [dict get [dict get [::reviewdriver::status] sources] 0] {source local depth 20}

::reviewcloud::reset
checkEq "a capped pass under the bound starts" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime 900}] ""
cloudAnswer [cloudJson 14 $::WIDE]
checkEq "a cloud under the bound lets the search run" [sentCount StopGo] 0
localLines 18
feed InfoBestMove {}
checkEq "and a deeper local result is kept" \
    [lindex [dict get [dict get $::results 0] 1] 0] 18

puts "\na reply that never lands does not extend the run"

::reviewcloud::reset
checkEq "the capped pass starts" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime 900}] ""
checkEq "the query is out" [llength $::cloudRequests] 1
localLines 18
feed InfoBestMove {}
checkEq "the search completes with no cloud answer" $::doneCalls 1
checkEq "and the local lines are adopted" \
    [lindex [dict get [dict get $::results 0] 1] 0] 18
checkEq "the run is over, not waiting" \
    [llength [array names ::reviewdriver::job]] 0
cloudAnswer [cloudJson 30 $::WIDE]
checkEq "a late reply changes nothing" \
    [lindex [dict get [dict get $::results 0] 1] 0] 18

puts "\nthe engine going away still names where the position's evaluation came from"

# The position that was searching when the engine died falls back to a cloud
# evaluation it already holds. The result carries the cloud's lines and the
# status must say so for that ply as well - a status that describes the run has
# to describe what the run published.
::reviewcloud::reset
checkEq "the capped pass starts" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime 900}] ""
cloudAnswer [cloudJson 25 $::WIDE]
checkEq "a deeper reply stops the search" [sentCount StopGo] 1
feed InfoDisconnected {}
checkEq "the pass reports the position the engine died on" \
    [lindex [dict get [dict get $::results 0] 1] 0] 25
set ::published ""
catch { set ::published [dict get [dict get [::reviewdriver::status] sources] 0] }
checkEq "and its source is published with it" $::published {source cloud depth 25}

puts "\na reply the verdict cannot use falls back to the search"

::reviewcloud::reset
checkEq "the capped pass starts" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime 900}] ""
cloudAnswer [cloudJson 30 {{{e2e4 e7e5} 20 cp}}]
localLines 18
feed InfoBestMove {}
checkEq "a one-line reply does not feed a three-line verdict" \
    [lindex [dict get [dict get $::results 0] 1] 0] 18

::reviewcloud::reset
checkEq "a depth-only pass starts" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime {}}] ""
cloudAnswer [cloudJson 30 {{{e2e4 e7e5} 20 cp}}]
checkEq "and a one-line reply sends the search after all" [sentCount Go] 1
localLines 18
feed InfoBestMove {}
checkEq "which then finishes the pass" $::doneCalls 1

puts "\nno network is not a slow pass"

::reviewcloud::reset
set ::cloudRequests {}
checkEq "the depth-only pass starts" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime {}}] ""
cloudAnswer "" 0
checkEq "a transport failure searches the position" [sentCount Go] 1
localLines 18
feed InfoBestMove {}
checkEq "and the pass finishes" $::doneCalls 1
checkEq "the cloud is not asked again in this pass" \
    [::reviewcloud::enabled] 0
::reviewcloud::reset
checkEq "a reset makes it usable again" [::reviewcloud::enabled] 1

# A failure ends the cloud for the pass that saw it, not for the session: the
# next pass asks again rather than paying for one rate limit (or one offline
# start) for the rest of the session while the setting still shows it on.
::reviewcloud::reset
checkEq "the failing pass starts" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime {}}] ""
cloudAnswer "" 0
checkEq "the transport failure stops this pass asking" [::reviewcloud::enabled] 0
localLines 18
feed InfoBestMove {}
checkEq "and it finishes locally" $::doneCalls 1
checkEq "a second pass starts" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime {}}] ""
checkEq "and asks the cloud again" [llength $::cloudRequests] 1
# A harness must not die on the case it is there to disprove: with no request in
# flight there is nothing to answer, and the check above is the failure.
catch { cloudAnswer [cloudJson 25 $::WIDE] }
checkEq "adopting what it is told" \
    [dict get [dict get [::reviewdriver::status] sources] 0] {source cloud depth 25}
# However that went, no pass is left running: a check that failed above must not
# take the next section down with "already running a pass".
drainPass

# A pass with the pre-pass off neither clears the flag nor sets it: the next
# cloud-enabled pass is the one that decides, and until then the state is exactly
# as the last cloud pass left it.
::reviewcloud::reset
checkEq "a pass that fails starts" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime {}}] ""
cloudAnswer "" 0
checkEq "the cloud is off" [::reviewcloud::enabled] 0
localLines 18
feed InfoBestMove {}
checkEq "a pass with the pre-pass off starts" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime {}} 0] ""
checkEq "and leaves the flag exactly as it was" [::reviewcloud::enabled] 0
localLines 18
feed InfoBestMove {}
checkEq "and finishes locally" $::doneCalls 1

# The transport could not even be started: ::lichess_eval::cloudEvalAsync threw
# instead of returning a handle. No reply is coming, so the pass must search the
# position and move on rather than wait for one.
::reviewcloud::reset
set ::cloudThrow 1
checkEq "a pass whose transport cannot start still starts" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime {}}] ""
checkEq "nothing is asked of a transport that is not there" \
    [llength $::cloudRequests] 0
checkEq "the cloud is off for the pass" [::reviewcloud::enabled] 0
checkEq "and the position is searched at once" [sentCount Go] 1
localLines 18
feed InfoBestMove {}
checkEq "the pass finishes instead of waiting for a reply" $::doneCalls 1
set ::cloudThrow 0

# The shape the real transport produces on an outage before the status check:
# ok 1 with an empty body. It is not "Lichess holds nothing for this FEN", and
# mistaking it for one is what made an offline pass re-ask at every position.
::reviewcloud::reset
checkEq "a two-position pass starts" \
    [newPass [list [list 0 $::START] [list 1 $::BLACK]] 3 {depth 20 movetime {}}] ""
cloudAnswer "" 1
checkEq "an empty reply is a failure to answer, not an empty answer" [sentCount Go] 1
checkEq "and it stops the pass asking" [::reviewcloud::enabled] 0
localLines 18
feed InfoBestMove {}
checkEq "the next position is not asked about" [llength $::cloudRequests] 1
checkEq "it is searched instead" [sentCount Go] 2
localLines 18
feed InfoBestMove {}
checkEq "and the pass finishes" $::doneCalls 1

puts "\nthe cache is the position, not the move counters"

::reviewcloud::reset
checkEq "a two-position pass starts" \
    [newPass [list [list 0 $::BLACK] [list 1 $::BLACK2]] 3 {depth 20 movetime {}}] ""
checkEq "the first position is asked about" [llength $::cloudRequests] 1
cloudAnswer [cloudJson 25 $::WIDE]
# The second position has the same placement, side, castling and en-passant
# square; only its counters differ, so it is the same evaluation.
checkEq "the second position hits the cache" [llength $::cloudRequests] 1
checkEq "and the pass finishes on it" $::doneCalls 1
checkEq "both positions carry a cloud evaluation" \
    [list [dict get [dict get [::reviewdriver::status] sources] 0 source] \
          [dict get [dict get [::reviewdriver::status] sources] 1 source]] \
    {cloud cloud}
checkEq "Black's score is the mover's" \
    [lindex [dict get [dict get $::results 0] 1] 1] -20

# The other answer Lichess gives: a 404 body saying it holds nothing for the FEN.
# That one IS remembered - it is a fact about the position, not a failed request
# - so the same position is not asked about twice.
::reviewcloud::reset
checkEq "a two-position pass starts" \
    [newPass [list [list 0 $::BLACK] [list 1 $::BLACK2]] 3 {depth 20 movetime {}}] ""
cloudAnswer "{\"error\":\"No cloud evaluation available for the given position\"}"
checkEq "a position Lichess holds nothing for is searched" [sentCount Go] 1
checkEq "and the pass is still asking" [::reviewcloud::enabled] 1
localLines 18
feed InfoBestMove {}
checkEq "the same position is not asked about again" [llength $::cloudRequests] 1
localLines 18
feed InfoBestMove {}
checkEq "and that position is searched too" $::doneCalls 1
checkEq "neither position came from the cloud" \
    [list [dict get [dict get [::reviewdriver::status] sources] 0 source] \
          [dict get [dict get [::reviewdriver::status] sources] 1 source]] \
    {local local}

puts "\nthe toggle"

::reviewcloud::reset
::review::reset
# The switch is per engine configuration now (element 8, beside Threads and
# MultiPV), so the global row is GONE rather than defaulted somewhere else: a pass
# must not consult a setting no dialog can change.
checkEq "the global cloud pre-pass row is retired" [catch {::review::get cloud_eval}] 1
# A config that says nothing keeps the built-in default, on: every engines.dat
# written before the switch moved there is one of those.
checkEq "a config that says nothing keeps the pre-pass on" \
    [dict get [::review::effective $::enginecfg] cloud_eval] 1
# A config that turns it off decides for itself, and the pass it starts asks
# nothing. (The retired key's own setter refusal and the 0 spelling a hand-edited
# engines.dat may carry are pinned in tests/tcl/review_driver.tcl.)
set offcfg $::enginecfg
lset offcfg 8 {{cloud_eval false}}
checkEq "a config that turns it off says so" \
    [dict get [::review::effective $offcfg] cloud_eval] 0
checkEq "and the pass it starts asks nothing" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime {}} \
        [dict get [::review::effective $offcfg] cloud_eval]] ""
checkEq "no request is made" [llength $::cloudRequests] 0
checkEq "and the position is searched" [sentCount Go] 1
localLines 18
feed InfoBestMove {}
checkEq "the pass finishes on the local lines" \
    [dict get [dict get [::reviewdriver::status] sources] 0] {source local depth 18}

# The same config with the switch spelled 0, which is what a hand-edited
# engines.dat may carry, is pinned in tests/tcl/review_driver.tcl.

# A variant whose FEN this module cannot replay is searched locally rather than
# asked about: the cloud is a standard-chess shortcut.
::reviewcloud::reset
checkEq "a chess960 pass starts" \
    [newPass [list [list 0 $::START]] 3 {depth 20 movetime {}} 1 chess960] ""
checkEq "and asks the cloud nothing" [llength $::cloudRequests] 0
checkEq "with the search sent instead" [sentCount Go] 1
localLines 18
feed InfoBestMove {}

puts "\nthe verifier never re-uses a cloud value"

# The verifier's pass starts from ::reviewverify::begin, which asks the driver
# for a pass of its own. That pass must have the pre-pass off: the cache is
# process-wide, so a verifier that asked would be handed the very evaluation the
# pass just adopted, and the label it exists to withdraw could never move. The
# request is the assertion - the cloud module and its stub are loaded here, so a
# pass that asked would show up in this count.
::reviewcloud::reset
set ::sent {}
checkEq "the verifier starts" \
    [expr {[::reviewverify::begin $::enginecfg \
        [list [list 2 1 $::START e2e4 brilliant]] 3 {depth 20 movetime {}} \
        ::verifierAnswered] ne ""}] 1
feed InfoConfig {}
checkEq "it asks the cloud nothing" [llength $::cloudRequests] 0
checkEq "and searches the position on its own engine" [sentCount Go] 1

puts "\nno curl: the async query falls back to the Tcl http package"

# The stub above is the module's own contract. This section replaces it with the
# REAL ::lichess_eval, because the finding is in the transport: with no curl on
# PATH, the synchronous query has always fallen back to the Tcl http package and
# the asynchronous one did not, so a machine without curl lost the whole pre-pass
# while the eval window kept working.
source [file join $root tcl tools lichess_eval.tcl]

# A loopback server stands in for lichess.org: nothing here leaves the machine,
# and the status and body it answers are the test's to set.
set ::httpCode 200
set ::httpBody ""
set ::httpHits 0
# Non-blocking on purpose: the http package connects asynchronously, and a
# blocking `gets` in an accept handler would hold the event loop until the
# request line arrived - a deadlock, not a slow test.
proc httpAccept {chan addr port} {
    fconfigure $chan -blocking 0 -translation binary
    set ::httpBuf($chan) ""
    fileevent $chan readable [list httpServed $chan]
}
proc httpServed {chan} {
    if {[catch { append ::httpBuf($chan) [read $chan] }]} {
        fileevent $chan readable {}
        unset -nocomplain ::httpBuf($chan)
        catch { close $chan }
        return
    }
    if {[string first "\n\n" [string map {"\r\n" "\n"} $::httpBuf($chan)]] < 0} {
        if {[eof $chan]} {
            fileevent $chan readable {}
            unset -nocomplain ::httpBuf($chan)
            catch { close $chan }
        }
        return
    }
    fileevent $chan readable {}
    unset -nocomplain ::httpBuf($chan)
    incr ::httpHits
    set body $::httpBody
    puts -nonewline $chan "HTTP/1.1 $::httpCode X\r\nContent-Type: application/json\r\nContent-Length: [string length $body]\r\nConnection: close\r\n\r\n$body"
    flush $chan
    # The client closes once it has read Content-Length bytes; give it a turn.
    after 100 [list catch [list close $chan]]
}
set server [socket -server httpAccept 0]
set ::httpPort [lindex [fconfigure $server -sockname] 2]

set savedUrl $::lichess_eval::apiUrl
set ::lichess_eval::apiUrl "http://127.0.0.1:$::httpPort/api/cloud-eval"
# No curl, and no shell to find one with: the pipeline cannot start.
set savedPath $::env(PATH)
set ::env(PATH) /nonexistent

# A reply that has to be waited for must fail the check, not hang the harness.
proc waitFor {varName ms} {
    upvar #0 $varName var
    set deadline [expr {[clock milliseconds] + $ms}]
    while {![info exists var] && [clock milliseconds] < $deadline} {
        after 20 {set ::tick 1}
        vwait ::tick
        unset -nocomplain ::tick
    }
    if {![info exists var]} { return "__timeout__" }
    return $var
}

set probeFen {rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1}
set body [cloudJson 24 $::WIDE]
set ::httpBody $body
set ::httpCode 200

# Warm the packages the fallback loads, so the measurement below is of the
# request returning to the event loop, not of a cold package load: on a loaded
# CI runner the first `package require http` and `tls` can take longer than the
# bound this check used to use, and the load is not the behaviour under test.
catch {package require http}
catch {package require tls}
catch {::http::register https 443 ::tls::socket}

unset -nocomplain ::httpReply
set t0 [clock milliseconds]
::lichess_eval::cloudEvalAsync $probeFen standard 3 \
    {apply {{ok data err} {set ::httpReply [list $ok $data $err]}}}
set elapsed [expr {[clock milliseconds] - $t0}]
# A blocking geturl cannot answer here at all: the loopback server is only
# served from this event loop, so it sits in the 10 s timeout instead of merely
# crossing the bound. Keep the bound loose enough for a loaded runner to still
# distinguish that from a request that returned at once.
check "the caller is not held while the fallback request runs" [expr {$elapsed < 2000}]
# Timing-free form of the same property: no event-loop turn has run between the
# call and here, so a request that returned without waiting cannot have applied
# its reply yet, while one that blocked (and so had to pump the loop) will have.
check "the reply is applied after the call, not during it" \
    [expr {![info exists ::httpReply]}]
checkEq "the fallback answers with the reply body" [waitFor ::httpReply 8000] \
    [list 1 $body ""]
checkEq "and it really went over http" $::httpHits 1

# A 404 is the other answer Lichess gives, and it must read as \"nothing stored\"
# through this path too: ok=1 with the error body, which is what ::reviewcloud
# caches as none.
set notFound "{\"error\":\"No cloud evaluation available for the given position\"}"
set ::httpCode 404
set ::httpBody $notFound
unset -nocomplain ::httpReply
::lichess_eval::cloudEvalAsync $probeFen standard 3 \
    {apply {{ok data err} {set ::httpReply [list $ok $data $err]}}}
checkEq "a 404 body arrives as an answer, not a failure" [waitFor ::httpReply 8000] \
    [list 1 $notFound ""]
checkEq "and it carries no evaluation" \
    [::reviewcloud::parse $notFound $probeFen] ""

# Anything else is the transport failing, with the same reason the curl path
# gives: the reply did not arrive.
set ::httpCode 500
set ::httpBody "{\"error\":\"boom\"}"
unset -nocomplain ::httpReply
::lichess_eval::cloudEvalAsync $probeFen standard 3 \
    {apply {{ok data err} {set ::httpReply [list $ok $data $err]}}}
lassign [waitFor ::httpReply 8000] ok data err
checkEq "a 500 is a failure, not an empty answer" $ok 0
checkEq "and it names the status" $err \
    "the cloud eval reply did not arrive (HTTP 500)"

set ::env(PATH) $savedPath
set ::lichess_eval::apiUrl $savedUrl
catch { close $server }

puts "\na body that will not parse is no answer"

# A 200 whose body this code cannot read must not be remembered as "nothing
# stored here": the cache would be lying, and a later position would be told
# that Lichess has no evaluation for it. ::reviewcloud::parse is total today,
# so the throw is injected - the contract is what the cache writes must obey.
::reviewcloud::reset
set probeKey [::reviewcloud::cacheKey $probeFen 3]
# A transport that hands back a handle without asking anybody.
rename ::lichess_eval::cloudEvalAsync ::lichess_eval::cloudEvalAsyncReal
proc ::lichess_eval::cloudEvalAsync {fen variant mpv callback {group ""}} { return pipe1 }
rename ::reviewcloud::parse ::reviewcloud::parseReal
proc ::reviewcloud::parse {json fen} { error "not a body this code knows" }
::reviewcloud::begin h1 {} {} 3 standard {}
checkEq "the position was asked" \
    [::reviewcloud::query h1 $probeFen standard 3 {}] 1
::reviewcloud::arrived h1 1 "<html>not json</html>"
checkEq "nothing is cached for it" [info exists ::reviewcloud::cache($probeKey)] 0
checkEq "and the pass stops asking" $::reviewcloud::unusable 1
rename ::reviewcloud::parse ""
rename ::reviewcloud::parseReal ::reviewcloud::parse
rename ::lichess_eval::cloudEvalAsync ""
rename ::lichess_eval::cloudEvalAsyncReal ::lichess_eval::cloudEvalAsync

puts "\na 404 and a rate limit are not the same answer"

# Lichess answers "no cloud evaluation for this position" as a 404 with an
# error body, and that is an answer: the position really has no evaluation.
# An error body that says something else - a rate limit, a server error - is
# not: nothing is remembered about the FEN, and the pass stops asking.
::reviewcloud::reset
set probeKey [::reviewcloud::cacheKey $probeFen 3]
if {[llength [info commands ::lichess_eval::cloudEvalAsyncReal]] == 0} {
    rename ::lichess_eval::cloudEvalAsync ::lichess_eval::cloudEvalAsyncReal
}
proc ::lichess_eval::cloudEvalAsync {fen variant mpv callback {group ""}} { return pipe1 }
::reviewcloud::begin h2 {} {} 3 standard {}
::reviewcloud::query h2 $probeFen standard 3 {}
::reviewcloud::arrived h2 1 {{"error":"No cloud evaluation available for the given position"}}
checkEq "a 404 body is cached as no evaluation" \
    [expr {[info exists ::reviewcloud::cache($probeKey)] ? $::reviewcloud::cache($probeKey) : "unset"}] none
checkEq "and the pass keeps asking" $::reviewcloud::unusable 0

::reviewcloud::reset
::reviewcloud::begin h3 {} {} 3 standard {}
::reviewcloud::query h3 $probeFen standard 3 {}
::reviewcloud::arrived h3 1 {{"error":"Too many requests"}}
checkEq "a rate limit is not remembered as no evaluation" \
    [info exists ::reviewcloud::cache($probeKey)] 0
checkEq "and the pass stops asking" $::reviewcloud::unusable 1
rename ::lichess_eval::cloudEvalAsync ""
rename ::lichess_eval::cloudEvalAsyncReal ::lichess_eval::cloudEvalAsync

puts "\nthe pre-pass takes the shared worker-thread transport first"

# sc_cloudEval is the path the navigation and stored evaluations use: a worker
# thread, libcurl when the build has it, the platform client otherwise. When the
# command is there the async query must go through it, not open a pipe. A stub
# stands in for it here; the real one answers on the thread and posts the body
# back as an event, which is what the callback below mirrors.
set ::threadUrl ""
set ::threadCb ""
set ::threadReply ""
proc ::testCloudReply {ok data err} { set ::threadReply [list $ok $data $err] }
proc sc_cloudEval {url callback {group ""}} {
    set ::threadUrl $url
    set ::threadCb $callback
    set ::threadGroup $group
    return ""
}
set h [::lichess_eval::cloudEvalAsync $probeFen standard 3 ::testCloudReply]
checkEq "the worker thread was asked" [string match "cloud*" $h] 1
checkEq "with the request url" [string match "*multiPv=3*" $::threadUrl] 1
# The thread answers with the body only.
set threadBody {{"pvs":[{"moves":"e2e4 e7e5"}]}}
{*}$::threadCb $threadBody
checkEq "the body arrives as the answer" [lindex $::threadReply 0] 1
checkEq "and is handed on whole" [lindex $::threadReply 1] $threadBody

# A callback passed as a command prefix with arguments - the pre-pass's own
# shape, "::reviewcloud::arrived {pass1 0}". Freezing it in another [list ...]
# made the whole prefix one command name, so the answer died inside the
# callback's own catch and the pre-pass never heard from the worker: it waited
# out its deadline and searched every position locally.
set ::prefixGot ""
proc ::prefixCallback {tag ok data err} {
    set ::prefixGot [list $tag $ok [string length $data]]
}
set hPrefix [::lichess_eval::cloudEvalAsync $probeFen standard 3 \
    [list ::prefixCallback pass1]]
{*}$::threadCb $threadBody
checkEq "a multi-word callback prefix is run with the answer" \
    $::prefixGot [list pass1 1 [string length $threadBody]]

# A request the pass walked away from is not delivered.
set ::threadReply "untouched"
set h2 [::lichess_eval::cloudEvalAsync $probeFen standard 3 ::testCloudReply]
set cb2 $::threadCb
::lichess_eval::cancel $h2
{*}$cb2 $threadBody
checkEq "a late answer to an abandoned request is dropped" $::threadReply untouched

# An empty body is the fetch failing, not an evaluation.
set ::threadReply ""
set h3 [::lichess_eval::cloudEvalAsync $probeFen standard 3 ::testCloudReply]
{*}$::threadCb ""
checkEq "an empty body is a failure" [lindex $::threadReply 0] 0
rename sc_cloudEval ""

puts "\nthe engine window's own answers are read, not re-asked"

# The window asks Lichess the same question and keeps the answer in
# ::stored_eval, per engine. A review of a game the window has looked at must
# read that record: re-asking for positions it already holds is what made one
# run fetch 15 of its 16 positions from the network.
source [file join $root tcl tools stored_eval.tcl]
# The spec is turned into a FEN by ::chessboard, the pure-Tcl board: without it
# ::reviewcloud::fenForSpec answers "" and every position is searched locally,
# which is what the sections above only ever saw because they passed no spec.
source [file join $root tcl utils chessboard.tcl]
::reviewcloud::reset
::stored_eval::clearAll
set heldFen {rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1}
::stored_eval::store 1 [::stored_eval::fenKey $heldFen] 30 lichess \
    {{1 24 cp e7e5 g1f3 b8c6} {2 18 cp c7c5}} 
checkEq "the window's record is found whichever engine asked" \
    [llength [::stored_eval::find [::reviewcloud::key $heldFen]]] 3

set limits [dict create depth 20 movetime 0]
set ::asked {}
if {[llength [info commands ::lichess_eval::cloudEvalAsyncReal]] == 0} {
    rename ::lichess_eval::cloudEvalAsync ::lichess_eval::cloudEvalAsyncReal
}
proc ::lichess_eval::cloudEvalAsync {fen variant mpv callback {group ""}} {
    lappend ::asked $fen
    return pipe1
}
# A spec is the string the driver sends the engine, not a Tcl list: a list
# stringifies the FEN inside braces and ::chessboard cannot read it.
set heldSpec "position fen $heldFen"
set answer [::reviewcloud::begin hs $heldSpec $limits 2 standard {}]
checkEq "a position the window holds is answered from its record" \
    [dict get $answer action] cloud
checkEq "at the window's depth" [dict get $answer depth] 30
checkEq "and nothing was asked of the network" $::asked {}
checkEq "the lines come with it" [dict size [dict get $answer lines]] 2

# A record the pass cannot use is not an answer: a MultiPV-1 record cannot serve
# a verdict that needs the alternatives, and the position is asked as usual.
::reviewcloud::reset
set narrow [::reviewcloud::begin hn $heldSpec $limits 3 standard {}]
checkEq "a narrower record than the verdict needs is not taken" \
    [dict get $narrow action] wait
checkEq "so the position is asked" [llength $::asked] 1
# A record shallower than the depth bound is not a shortcut either. Kept in the
# cache it would answer "no cloud answer" for every later position in the pass,
# and a depth-only review would search locally a position the cloud had already
# answered past its own bound.
::reviewcloud::reset
::stored_eval::clearAll
::stored_eval::store 1 [::stored_eval::fenKey $heldFen] 10 lichess \
    {{1 24 cp e7e5 g1f3 b8c6} {2 18 cp c7c5}}
set ::asked {}
set shallow [::reviewcloud::begin hs2 $heldSpec $limits 2 standard {}]
checkEq "a record under the depth asked for is not adopted" \
    [dict get $shallow action] wait
checkEq "so the position is asked of the service after all" [llength $::asked] 1

# The store holds what the window searched as well as what the service answered.
# A depth-only pass that took the window's own record would skip its search on
# the strength of a position that happened to be on screen, and the count of what
# the cloud answered would include a search the cloud never ran.
::reviewcloud::reset
::stored_eval::clearAll
::stored_eval::store 1 [::stored_eval::fenKey $heldFen] 30 engine \
    {{1 24 cp e7e5 g1f3 b8c6} {2 18 cp c7c5}}
set ::asked {}
set own [::reviewcloud::begin hs3 $heldSpec $limits 2 standard {}]
checkEq "the window's own search is not a cloud answer" [dict get $own action] wait
checkEq "and the position is asked" [llength $::asked] 1

# The deepest record and the deepest record that can answer the question are not
# the same one: a deep MultiPV-1 record must not hide a shallower one holding the
# lines the verdict needs.
::stored_eval::clearAll
set findFen {rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1}
set findKey [::stored_eval::fenKey $findFen]
# Two engines hold the same position: the store is per engine, and the deeper
# record is not allowed to be replaced by the shallower one.
::stored_eval::store 1 $findKey 30 lichess {{1 24 cp e7e5}}
::stored_eval::store 2 $findKey 12 lichess {{1 18 cp e7e5} {2 14 cp c7c5}}
checkEq "the deepest record is the deep one" \
    [lindex [::stored_eval::find $findKey] 0] 30
checkEq "and the deepest record with two lines is the other" \
    [lindex [::stored_eval::find $findKey 2] 0] 12
# A caller that may only use one kind of record asks for it, or the deepest record
# of the other kind wins and is then thrown away - taking a usable one with it.
::stored_eval::clearAll
::stored_eval::store 1 $findKey 30 engine {{1 24 cp e7e5} {2 18 cp c7c5}}
::stored_eval::store 2 $findKey 25 lichess {{1 22 cp e7e5} {2 16 cp c7c5}}
checkEq "the deepest record of any kind is the engine's" \
    [lindex [::stored_eval::find $findKey] 0] 30
checkEq "the cloud answer is the lichess one" \
    [lindex [::stored_eval::find $findKey 0 lichess] 0] 25
::stored_eval::clearAll
::stored_eval::clearAll

# A reply with a hole in it is not a shorter reply: the lines are numbered, and
# the second would be handed to the verdict as the best move. The hole is refused
# where it is read - a parse carrying a depth, which is the only reply the pass
# would ever see - and again by ::reviewcloud::lines for a set built by hand.
::reviewcloud::reset
set holedJson {{"depth":24,"pvs":[{"moves":"","cp":20},{"moves":"e7e5 g1f3","cp":15}]}}
checkEq "a reply whose first line has no move is unusable whole" \
    [::reviewcloud::parse $holedJson $blackFen] ""
set holedSet [dict create depth 24 stm b \
    pvs [list [list "" 20 ""] [list "e7e5 g1f3" 15 ""]]]
checkEq "and a set with a hole in it is not renumbered" \
    [::reviewcloud::lines $holedSet 2] ""

rename ::lichess_eval::cloudEvalAsync ""
rename ::lichess_eval::cloudEvalAsyncReal ::lichess_eval::cloudEvalAsync
::stored_eval::clearAll

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
