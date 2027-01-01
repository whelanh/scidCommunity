#!/usr/bin/env tclsh
# The engine pass behind Game Review / Move Comment, driven by a stub engine.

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

# The run state's warnings, whether or not the writer reports that key: a check
# that reads a missing key has to fail, not abort the rest of the file.
proc warnText {{st ""}} {
    if {$st eq ""} { set st [::reviewdriver::status] }
    if {![dict exists $st warnings]} { return "" }
    return [dict get $st warnings]
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl tools accuracy.tcl]
source [file join $root tcl tools move_labels.tcl]
source [file join $root tcl tools score_seed.tcl]
source [file join $root tcl enginecfg.tcl]
source [file join $root tcl tools engine_limits.tcl]
source [file join $root tcl tools comment_colors.tcl]

# A verdict is stored inside the review's colour span; the tests spell that out.
proc verdict {text} { return [::commentcolors::wrapReview $text] }
source [file join $root tcl tools game_review.tcl]
# ::reviewui::presetNote is the read-only line Review Settings shows; the note it
# prints has to be the numbers this harness sends to the engine, not a second
# calculation, so the module is loaded here too.
source [file join $root tcl tools review_ui.tcl]
source [file join $root tcl tools review_driver.tcl]
# The cloud pre-pass and its two dependencies: review_cloud names a position's
# FEN through ::chessboard and asks ::lichess_eval for the transport. Sourced so
# the driver's cloud path (below) is exercised rather than stubbed away by
# ::reviewdriver::cloudModule returning false.
source [file join $root tcl utils chessboard.tcl]
source [file join $root tcl tools lichess_eval.tcl]
source [file join $root tcl tools review_cloud.tcl]

# The engine layer, stubbed: the driver's job is which messages it sends and
# what it does with the replies, not how a pipe to Stockfish works. The stub keeps
# ::engine::connect's own parameter list and records the argv that list would build,
# because whether "uci" is the protocol or the engine's first argument is decided
# there.
set ::sent {}
set ::closed {}
set ::argv_seen {}
set ::connseq 0
namespace eval ::engine {}
proc ::engine::setLogCmd {id args} {}
proc ::engine::connect {id callback exe args {protocols {uci xboard}}} {
    incr ::connseq
    set ::engconn(channel_$id) chan$::connseq
    set ::engconn(callback_$id) $callback
    set ::engine_callback $callback
    lappend ::sent [list connect $id $exe $args $protocols]
    # What the real connect hands the OS: the engine, then the args list.
    lappend ::argv_seen [concat [list $exe] $args]
}
proc ::engine::send {id msg args} {
    lappend ::sent [list send $id $msg [lindex $args 0]]
}
proc ::engine::close {id} {
    unset -nocomplain ::engconn(channel_$id)
    unset -nocomplain ::engconn(callback_$id)
    lappend ::closed $id
}
# No stand-in engine here is an e-board driver (tests/tcl/eboard_driver.tcl).
proc ::engine::state {id field {default ""}} { return $default }

# The cloud transport, stubbed: deliver one depth-50 reply (deeper than the
# review's 18) on the next idle, so the timed path's StopGo is exercised without
# a network. Three lines so a MultiPV-3 pass can use them.
proc ::lichess_eval::cloudEvalAsync {fen variant mpv callback {group ""}} {
    set json {{"depth":50,"pvs":[{"moves":"e2e4 e7e5","cp":20},{"moves":"d2d4 g8f6","cp":15},{"moves":"g1f3 d7d5","cp":10}]}}
    after idle [list {*}$callback 1 $json ""]
    return ""
}

# The board notification the write phase ends with. What it is called with decides
# whether the game text is regenerated (the review changed comments all through
# the game) or only the current move is refreshed.
namespace eval ::notify {}
set ::notified {}
proc ::notify::PosChanged {arg} { lappend ::notified $arg }

proc feed {msgType msgData} {
    {*}$::engine_callback [list $msgType $msgData]
}

# The driver queues its close instead of closing inside the engine's reply (a close
# there unset the arrays ::engine::reply walks next), so a test that wants to see the
# close has to run the event loop.
proc pump {} {
    after idle {set ::pumped 1}
    vwait ::pumped
    unset -nocomplain ::pumped
}

set enginecfg {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {
    {Threads 8 integer 1 1 128}
    {Hash 256 spin 16 1 4096}
    {MultiPV 1 spin 1 1 10}
}}
# The same preset with a time cap. A depth-bound preset runs the pass on one
# thread whatever its Threads say (docs/review-threads.md), so the ceiling a
# preset's threads are cut to is tested on a TIME-bound one, where they are
# actually taken.
set timedcfg [list {*}$enginecfg [dict create movetime 3000]]

puts "a run that never timed out still counts its timeouts"

# The docs promise cloudTimeouts on the run's status; a key that only appears
# after the first give-up is missing on every healthy run.
checkEq "blankState carries the give-up count" \
    [dict exists [::reviewdriver::blankState] cloudTimeouts] 1
checkEq "at zero" [dict get [::reviewdriver::blankState] cloudTimeouts] 0

puts "what a pass runs with"
::review::reset
# Every pass runs on one thread: the depth arrives either way at the shipped
# settings, and threads only cost nodes, wall time and a different label on a
# rerun. A time cap does not buy them back - a pass whose cap binds is not
# reproducible either way, so pinning it still removes the racy table.
checkEq "a depth-bound pass asks for one thread, whatever the config says" \
    [dict get [::review::effective $enginecfg] threads] 1
checkEq "and so does a time-capped one" \
    [dict get [::review::effective $timedcfg] threads] 1
checkEq "and so does hash" [dict get [::review::effective $enginecfg] hash] 256
# Lines is the preset's MultiPV now, floored at two: a verdict needs a second
# line, so one line cannot be a review.
checkEq "the preset's MultiPV is the pass's line count" \
    [dict get [::review::effective $enginecfg] mpv] 2
::review::setValue threads 2
checkEq "the preset still wins over a ::review value" \
    [dict get [::review::effective $timedcfg] threads] 1
set three {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {{MultiPV 3 spin 1 1 10}}}
checkEq "a preset asking for three lines gets three" \
    [dict get [::review::effective $three] mpv] 3
set wide {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {{MultiPV 5 spin 1 1 10}}}
checkEq "a preset asking for more lines is respected" \
    [dict get [::review::effective $wide] mpv] 5
set enormous {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {{MultiPV 60 spin 1 1 256}}}
checkEq "and one asking for sixty is capped at what a review can use" \
    [dict get [::review::effective $enormous] mpv] 5
::review::reset
::review::setValue threads 4
::review::setValue hash_mb 64
checkEq "an engine that advertises nothing leaves them unset" \
    [dict get [::review::engineDefaults {X /x {} {} 0 0 {} 1 {}}] threads] {}
checkEq "and a pass cannot borrow ::review's threads for it" \
    [dict get [::review::effective {X /x {} {} 0 0 {} 1 {}}] threads] {}
checkEq "nor its hash" \
    [dict get [::review::effective {X /x {} {} 0 0 {} 1 {}}] hash] {}

# The pass is a second engine process: the preset's reservation is allocated
# again beside the window's own engine. A preset sized for an interactive search
# on a 128 GB machine (Threads 64, Hash 110000) put two ~107 GB searches in RAM
# and systemd-oomd killed the session 28 positions into a 90-position review.
set huge [list Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 \
    {{Threads 64} {Hash 110000}} [dict create movetime 3000]]
checkEq "a pass asking for a machine's worth of threads gets one" \
    [dict get [::review::effective $huge] threads] 1
checkEq "and at most a TT a batch search can use" \
    [dict get [::review::effective $huge] hash] 2048
set modest [list Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 \
    {{Threads 4} {Hash 128}} [dict create movetime 3000]]
checkEq "and one below both keeps its hash" \
    [dict get [::review::effective $modest] hash] 128
::review::reset

# The read-only note Review Settings shows is built from ::review::effective, the
# same resolver configure() sends its SetOptions from, so its figures are the
# pass's own rather than the preset's reservation. The dialog surface is
# tests/tcl/review_settings_dialog.tcl; here the numbers the note prints are
# pinned against the resolver the driver reads.
#
# The note's words come from the language files in the app, and ::reviewui::tr
# answers the key itself when there are none. The two templates it needs are
# supplied for this section so its text can be compared exactly, then removed so
# the rest of the harness sees what an untranslated run sees.
proc ::tr {key args} {
    switch -- $key {
        ReviewFromPreset { return {%s (from engine preset)} }
        ReviewMovetime   { return {Time cap (ms)} }
        default          { return $key }
    }
}
puts "\nthe note the dialog shows is the pass's own"
set noted [list Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 \
    {{Threads 8} {Hash 256} {MultiPV 3}} [dict create movetime 3000]]
checkEq "threads, hash, lines and the pass's depth, from the preset" \
    [::reviewui::presetNote $noted] \
    {Threads 1/8, Hash 256 MB, Lines 3, Depth 18, Time cap (ms): 3000 (from engine preset)}
check "the note names the preset as the source" \
    [string match {* (from engine preset)} [::reviewui::presetNote $noted]]
checkEq "a preset sized for an interactive search is shown as the pass's share" \
    [::reviewui::presetNote $huge] \
    {Threads 1/64, Hash 2048/110000 MB, Lines 2, Depth 18, Time cap (ms): 3000 (from engine preset)}
checkEq "a preset below the hash ceiling is shown as it is" \
    [::reviewui::presetNote $modest] \
    {Threads 1/4, Hash 128 MB, Lines 2, Depth 18, Time cap (ms): 3000 (from engine preset)}
checkEq "the preset's Limits are the note's depth and cap" \
    [::reviewui::presetNote {Deep /x {} {} 0 0 {} 1 {{MultiPV 3}} {depth 30 movetime 900}}] \
    {Lines 3, Depth 30, Time cap (ms): 900 (from engine preset)}
# There is no review-side number left for the note to disagree with: neither the
# defaults nor the dialog's setting list carries a lines, depth or cap key.
checkEq "the review's defaults hold no copy of the preset's numbers" \
    [list [dict exists [::review::defaults] mpv] \
          [dict exists [::review::defaults] depth] \
          [dict exists [::review::defaults] movetime]] {0 0 0}
checkEq "and the dialog's setting list names none of them" \
    [list [lsearch -exact [::reviewui::settingKeys] mpv] \
          [lsearch -exact [::reviewui::settingKeys] depth] \
          [lsearch -exact [::reviewui::settingKeys] movetime]] {-1 -1 -1}
rename ::tr {}

puts "\nthe pre-pass switch is the engine's"

# The switch lives in element 8 beside Threads and MultiPV: whether the pre-pass
# is worth waiting for is a property of the config, not of the user. "" is "this
# config says nothing", which is what every engines.dat written before it moved
# there carries.
set plain {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {}}
checkEq "a config that says nothing says nothing" \
    [dict get [::review::engineDefaults $plain] cloud_eval] {}
set swcfg {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {{cloud_eval false}}}
checkEq "the switch reads back off" \
    [dict get [::review::engineDefaults $swcfg] cloud_eval] 0
set oncfg {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {{cloud_eval true}}}
checkEq "and on when the config says so" \
    [dict get [::review::engineDefaults $oncfg] cloud_eval] 1
# 0/1 is the other spelling a hand-edited engines.dat may carry; anything else is
# an absent value rather than an error.
set zerocfg {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {{cloud_eval 0}}}
checkEq "0 is the same answer as false" \
    [dict get [::review::engineDefaults $zerocfg] cloud_eval] 0
set oddcfg {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {{cloud_eval maybe}}}
checkEq "a value that is not a switch is not one" \
    [dict get [::review::engineDefaults $oddcfg] cloud_eval] ""

# Config over the built-in default: an engine that says nothing keeps the
# pre-pass on, and an engine that says off is off.
::review::reset
checkEq "a config that says nothing keeps the pre-pass on" \
    [dict get [::review::effective $plain] cloud_eval] 1
checkEq "a config off is off" \
    [dict get [::review::effective $swcfg] cloud_eval] 0
checkEq "and a config on is on" \
    [dict get [::review::effective $oncfg] cloud_eval] 1

# The upgrade: the row was a global setting, so an options file from an older
# version still carries ::reviewopt(cloud_eval) and still lists it for autosave.
# The saved value is DROPPED - the per-config switch governs and defaults to on -
# and taking the option out of ::autosave_opt is what stops the next options write
# from saving it again. A config that says nothing is not disabled by it.
#
# The read of the options file is ::review::saved (the first session read), so
# that is the call this is asserted through, not ::review::reset.
set ::reviewopt(cloud_eval) 0
lappend ::autosave_opt ::reviewopt(cloud_eval)
set ::review::S [dict create]
set loaded [::review::saved]
checkEq "a saved global off does not disable a config that says nothing" \
    [dict get [::review::effective $plain] cloud_eval] 1
checkEq "and the retired value is not in the settings any more" \
    [dict exists $loaded cloud_eval] 0
checkEq "nor listed for the options file" \
    [lsearch -exact $::autosave_opt ::reviewopt(cloud_eval)] -1
checkEq "and the variable itself is gone" [info exists ::reviewopt(cloud_eval)] 0
checkEq "so the setter refuses the retired name" \
    [::review::setValue cloud_eval 0] "unknown setting: cloud_eval"
unset -nocomplain ::reviewopt(cloud_eval)
::review::reset

puts "\nwhere the depth and the cap come from"
# The engine preset's Limits, and nothing else. A review used to hold a second
# copy of both numbers and take the deeper of the two, so a depth-12 review
# searched 30 (0.1 s a position against 80 s on Stockfish with three lines).
set plain {Plain /x {} {} 0 0 {} 1 {} {}}
set deep {Deep /x {} {} 0 0 {} 1 {} {depth 30 movetime 900}}
set shallow {Shallow /x {} {} 0 0 {} 1 {} {depth 12}}
set ::engines(list) [list $plain $deep $shallow]
::review::reset
checkEq "a preset with no Limits: the unconfigured depth" \
    [dict get [::review::effective $plain] depth] 18
checkEq "a preset's depth is the pass's depth" \
    [dict get [::review::effective $deep] depth] 30
checkEq "a shallow one is the pass's depth too" \
    [dict get [::review::effective $shallow] depth] 12
checkEq "a preset with no cap leaves the pass uncapped" \
    [dict get [::review::effective $plain] movetime] ""
checkEq "the preset's cap reaches the pass" \
    [dict get [::review::effective $deep] movetime] 900
# There is no review-side number left to override it with: the setter does not
# know these keys at all.
checkEq "a review cannot set a depth" [::review::setValue depth 18] \
    {unknown setting: depth}
checkEq "nor a cap" [::review::setValue movetime 2000] \
    {unknown setting: movetime}
checkEq "and the preset's answer stands" \
    [dict get [::review::effective $deep] movetime] 900

puts "a pass over three positions"
set ::progress {}
set ::done ""
proc onProgress {n total ply lines} { lappend ::progress [list $n $total $ply] }
proc onDone {results} { set ::done $results }
set positions {{4 {fen A}} {5 {fen B}} {6 {fen C}}}
set token [::reviewdriver::start $enginecfg $positions 3 [dict create depth 18] ::onProgress ::onDone]
checkEq "the engine was opened on the pass's own id" [lindex $::sent 0] {connect 20 /usr/bin/stockfish {} uci}
checkEq "with uci as the protocol, never as the engine's argument" \
    [lindex $::argv_seen 0] {/usr/bin/stockfish}

# Engine windows are allocated their ids from this same pool, and
# ::engine::connect closes whatever connection already holds the id it is given -
# so a window opened on 20 would take the pass's engine. ::enginewin::Open asks
# this before it hands out an id.
check "the pass's id is kept for the pass" [::reviewdriver::reservedId 20]
checkEq "and asking is the id the pass really uses" \
    [::reviewdriver::reservedId $::reviewdriver::ENGINE_ID] 1
check "a window id is not reserved" [expr {![::reviewdriver::reservedId 1]}]
check "the worker ids after it are kept too" [expr {[::reviewdriver::reservedId 21] && [::reviewdriver::reservedId 28]}]
check "the next one up is not" [expr {![::reviewdriver::reservedId 29]}]
feed InfoConfig {Threads 8 Hash 256 MultiPV 3}
set opt [lsearch -inline $::sent {send 20 SetOptions*}]
check "the pass asks for its own MultiPV" [string match {*MultiPV 3*} $opt]
# This preset states no time cap, so the pass is depth-bound and asks for a
# single thread: the threads cannot buy depth it has already limited.
check "a depth-bound pass asks the engine for one thread" [string match {*Threads 1*} $opt]
check "and not for the preset's own" [expr {![string match {*Threads 8*} $opt]}]
checkEq "the first position is searched at the review depth" [lindex $::sent end] {send 20 Go {{fen A} {{depth 18}}}}

feed InfoPV {1 10 12 500 200 0 0 90 cp 0 e2e4 e7e5}
feed InfoPV {1 12 15 900 300 0 0 120 cp 0 d2d4 d7d5}
# A shallower line for the same slot must not overwrite the deeper one: an
# engine can report depths out of order between PV updates.
feed InfoPV {1 9 9 100 50 0 0 30 cp 0 d2d4 d7d5}
feed InfoPV {2 8 9 300 100 0 0 60 cp 0 c2c4 c7c5}
feed InfoBestMove {}
checkEq "progress reports the position just finished" [lindex $::progress 0] {1 3 4}
checkEq "the next position is searched" [lindex $::sent end] {send 20 Go {{fen B} {{depth 18}}}}

feed InfoPV {1 9 10 400 100 0 0 70 cp 0 g1f3 g8f6}
feed InfoBestMove {}
feed InfoPV {1 11 11 500 100 0 0 80 cp 0 b1c3 b8c6}
feed InfoBestMove {}

checkEq "the engine is not closed from inside the last reply" $::closed {}
pump
checkEq "the engine is closed once the reply has returned" $::closed {20}
check "the result carries every ply" [expr {[llength [dict keys $::done]] == 3}]
set first [dict get $::done 4]
checkEq "the deepest line is kept, not the last" [lindex [dict get $first 1] 0] 12
checkEq "and the second MultiPV slot too" [lindex [dict get $first 2] 0] 8
checkEq "positions after the first are recorded" [lindex [dict get [dict get $::done 6] 1] 0] 11

# The shapes the preset can produce, as Go messages: the driver hands
# ::enginelimits::goLimits the dict ::review::passLimits built, so neither the
# pass nor a caller string-builds "go depth N movetime M".
puts "the go command a capped pass sends"
checkEq "no cap: depth alone" \
    [::enginelimits::goLimits [::review::passLimits {depth {} movetime {}}]] \
    {{depth 18}}
checkEq "a cap: both bounds in one message" \
    [::enginelimits::goLimits [::review::passLimits {depth {} movetime 900}]] \
    {{depth 18} {movetime 900}}
checkEq "the preset's own depth and cap" \
    [::enginelimits::goLimits [::review::passLimits {depth 30 movetime 900}]] \
    {{depth 30} {movetime 900}}

set ::sent {}
set cappedcfg {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {}}
set ::engines(list) [list \
    [list Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {} [dict create movetime 900]]]
::review::reset
set token [::reviewdriver::start $cappedcfg {{4 {fen A}}} 3 \
    [dict create depth 18 movetime 900] ::onProgress ::onDone]
feed InfoConfig {}
checkEq "the engine is sent both bounds in one Go" [lindex $::sent end] \
    {send 20 Go {{fen A} {{depth 18} {movetime 900}}}}
feed InfoBestMove {}
pump
set ::engines(list) {}

# The preset's reservation is not allocated a second time: a pass asks for the
# bounded values ::review::effective returns, which is what keeps a 110 GB preset
# from doubling the machine's memory use.
puts "a pass over a preset set up for a long analysis"
set ::sent {}
::reviewdriver::stop $token
pump
set huge [list Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 \
    {{Threads 64} {Hash 110000}} [dict create movetime 3000]]
set token [::reviewdriver::start $huge {{4 {fen A}}} 3 [dict create depth 18] ::onProgress ::onDone]
feed InfoConfig {}
set opt [lsearch -inline $::sent {send 20 SetOptions*}]
check "the pass is sent one thread" [string match {*Threads 1*} $opt]
check "and only a table it can use" [string match {*Hash 2048*} $opt]
check "the preset's own numbers never reach the second engine" \
    [expr {![string match {*Threads 64*} $opt] && ![string match {*Hash 110000*} $opt]}]
# The note Review Settings shows prints the numbers configure() sent: the same
# ::review::effective dict, so the dialog cannot promise a figure the pass does
# not run with.
set passEff [::review::effective $huge]
check "the note's threads are the ones the pass was sent" \
    [string match "*Threads [dict get $passEff threads]*" $opt]
check "and the note's hash" \
    [string match "*Hash [dict get $passEff hash]*" $opt]
feed InfoBestMove {}
pump

puts "stopping a pass"
set ::sent {}
set ::done ""
set token [::reviewdriver::start $enginecfg {{4 {fen A}} {5 {fen B}}} 3 [dict create depth 18] ::onProgress ::onDone]
feed InfoConfig {}
feed InfoPV {1 10 10 0 0 0 0 10 cp 0 e2e4}
set searches [lsearch -all -inline -glob $::sent {send 20 Go*}]
checkEq "stop reports it did something" [::reviewdriver::stop $token] 1
checkEq "no further search is started" [lsearch -all -inline -glob $::sent {send 20 Go*}] $searches
pump
checkEq "the engine is closed" [lindex $::closed end] 20
checkEq "and the pass is forgotten" [::reviewdriver::stop $token] 0

puts "a preset that passes arguments to its engine"
set ::sent {}
set ::argv_seen {}
set ::closed {}
set withargs {Stockfish /usr/bin/stockfish {-t 4 --no-smp} {} 0 0 {} 1 {}}
set code [catch { ::reviewdriver::start $withargs {{4 {fen A}}} 2 [dict create depth 18] {} {} } token]
checkEq "the preset's arguments do not overflow the connect call" $code 0
if {$code == 0} {
    checkEq "the preset's arguments reach the engine" \
        [lindex $::argv_seen 0] {/usr/bin/stockfish -t 4 --no-smp}
    checkEq "and uci is still the protocol" [lindex $::sent 0] \
        {connect 20 /usr/bin/stockfish {-t 4 --no-smp} uci}
    ::reviewdriver::stop $token
    pump
}

puts "a pass stopped from its own progress handler"
set ::sent {}
set ::closed {}
set ::stopped ""
proc onProgressStop {n total ply lines} {
    if {$n == 1} {
        set ::stopped [::reviewdriver::stop $::stopToken]
    }
}
set ::stopToken [::reviewdriver::start $enginecfg {{4 {fen A}} {5 {fen B}}} 2 [dict create depth 18] ::onProgressStop ::onDone]
feed InfoConfig {}
feed InfoBestMove {}
checkEq "the handler stopped the pass" $::stopped 1
check "and no position after it is started" \
    [expr {[llength [lsearch -all -inline -glob $::sent {send 20 Go*}]] == 1}]
pump
checkEq "the engine is closed once the loop runs" $::closed {20}

puts "an engine that dies mid-pass"
set ::sent {}
set ::closed {}
set ::done {}
set ::progress {}
set token [::reviewdriver::start $enginecfg {{4 {fen A}} {5 {fen B}} {6 {fen C}}} 3 [dict create depth 18] ::onProgress ::onDone]
feed InfoConfig {}
feed InfoPV {1 10 11 0 0 0 0 10 cp 0 e2e4}
feed InfoBestMove {}
feed InfoPV {1 9 9 0 0 0 0 20 cp 0 d2d4}
feed InfoDisconnected {}
checkEq "the pass still completes, with what it had" [dict keys $::done] {4}
checkEq "no position after the loss is started" \
    [lsearch -all -inline -glob $::sent {send 20 Go*}] \
    [list {send 20 Go {{fen A} {{depth 18}}}} {send 20 Go {{fen B} {{depth 18}}}}]
checkEq "nothing is closed: the connection is already gone" $::closed {}
checkEq "and the dead pass is forgotten" [::reviewdriver::stop $token] 0

puts "a close queued by one pass does not close the next"
set ::sent {}
set ::closed {}
set first [::reviewdriver::start $enginecfg {{4 {fen A}}} 2 [dict create depth 18] ::onProgress ::onDone]
feed InfoConfig {}
feed InfoBestMove {}
checkEq "the id is free the moment the last reply is in" [::reviewdriver::busy 20] 0
set second [::reviewdriver::start $enginecfg {{4 {fen A}}} 2 [dict create depth 18] ::onProgress ::onDone]
pump
checkEq "the queued close leaves the new connection alone" $::closed {}
feed InfoConfig {}
feed InfoBestMove {}
pump
checkEq "and the pass that owns it still closes it" $::closed {20}

puts "the caller-side procs are there"

# Asserted by absence on the pre-change module: every section below needs one of
# these, so naming them first makes the RED side report each missing anchor
# instead of stopping at the first call. `lineScore`/`blankState` and friends are
# internal and are exercised through the five public ones.
foreach helper {positions lines verdicts run status cancel} {
    check "::reviewdriver::$helper exists" \
        [expr {[llength [info commands ::reviewdriver::$helper]] > 0}]
}

puts "the positions a pass searches"

# The game commands do not exist yet in this harness, so a `positions` that read
# the board to build a position string would fail here rather than quietly pass:
# every position has to come out of the map it is handed.
set ::engines(list) {}
set map [::review::mainLineMap [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]]
checkEq "one pair per searched position, in search order" \
    [::reviewdriver::positions $map 4 0] [list \
        [list 0 "position startpos moves"] \
        [list 1 "position startpos moves e2e4"] \
        [list 2 "position startpos moves e2e4 e7e5"] \
        [list 3 "position startpos moves e2e4 e7e5 g1f3"] \
        [list 4 "position startpos moves e2e4 e7e5 g1f3 b8c6"]]
::review::reset
checkEq "a book end starts the pass one position earlier" \
    [::reviewdriver::positions $map 4 3] [list \
        [list 2 "position startpos moves e2e4 e7e5"] \
        [list 3 "position startpos moves e2e4 e7e5 g1f3"] \
        [list 4 "position startpos moves e2e4 e7e5 g1f3 b8c6"]]
checkEq "an empty plan asks for no position" [::reviewdriver::positions $map 0 0] {}
checkEq "a book that covers the game asks for none either" \
    [::reviewdriver::positions $map 4 5] {}

# A caller that judges only some moves still needs each one's successor: the
# engine may not rank the move played, and the successor is then the only score
# the verdict can compare against.
checkEq "each selected move brings its own successor" \
    [::reviewdriver::planPositions $map {1 3}] [list \
        [list 0 "position startpos moves"] \
        [list 1 "position startpos moves e2e4"] \
        [list 2 "position startpos moves e2e4 e7e5"] \
        [list 3 "position startpos moves e2e4 e7e5 g1f3"]]

puts "the lines a pass keeps"

# MultiPV index order, never sorted by score: the third slot here is the worst
# one, and it stays third. The `cp` is the engine's own number for the side to
# move, which is the mover of the move this position precedes.
set r [dict create 0 [dict create \
    1 {20 34 cp {e2e4 e7e5}} \
    2 {19 12 cp {d2d4 d7d5}} \
    3 {18 -8 cp {c2c4}}]]
checkEq "index order, not score order" [::reviewdriver::lines $r 0 3] \
    [list [list 34 {e2e4 e7e5}] [list 12 {d2d4 d7d5}] [list -8 {c2c4}]]
checkEq "trimmed to the mpv the pass asked for" [::reviewdriver::lines $r 0 2] \
    [list [list 34 {e2e4 e7e5}] [list 12 {d2d4 d7d5}]]
checkEq "a position nobody searched has no lines" [::reviewdriver::lines $r 9 3] {}
checkEq "and no mpv means no lines" [::reviewdriver::lines $r 0 0] {}

set sparse [dict create 0 [dict create \
    1 {20 34 cp {e2e4}} \
    3 {18 5 cp {c2c4}}]]
checkEq "a missing slot is absent, not renumbered" \
    [::reviewdriver::lines $sparse 0 3] [list [list 34 {e2e4}] [list 5 {c2c4}]]

set odd [dict create 0 [dict create \
    1 {20 34 cp {e2e4}} \
    2 {20 90 lowerbound {d2d4}} \
    3 {20 90 upperbound {c2c4}} \
    4 {20 34 cp {}} \
    5 {20 "" cp {g1f3}}]]
checkEq "a bound, an empty pv and an empty score are not lines" \
    [::reviewdriver::lines $odd 0 5] [list [list 34 {e2e4}]]

set mate [dict create 0 [dict create 1 {20 3 mate {e2e4 e7e5}}]]
checkEq "a mate becomes the encoding the labels and the graph share" \
    [::reviewdriver::lines $mate 0 1] [list [list 99700 {e2e4 e7e5}]]

# Some engines omit `depth` on the lines they report, and ::uci::parseline leaves
# the depth slot empty when they do. Dropping those lines recorded the ply as
# unjudged even though the engine had scored it; the collector before the ranking
# was written kept the first one.
puts "a line with no depth is still a line"

set ::reviewdriver::job(collectTest) [dict create lines {}]
::reviewdriver::collect collectTest {1 {} 22 900 300 0 0 120 34 cp 0 {e2e4 e7e5}}
checkEq "a depth-less line fills an empty slot" \
    [dict get $::reviewdriver::job(collectTest) lines] \
    [dict create 1 {0 34 cp {e2e4 e7e5}}]
::reviewdriver::collect collectTest {1 18 22 900 300 0 0 120 40 cp 0 {e2e4 c7c5}}
checkEq "a measured line outranks it" \
    [dict get $::reviewdriver::job(collectTest) lines] \
    [dict create 1 {18 40 cp {e2e4 c7c5}}]

# Two exact lines at the same depth are the engine finishing an iteration (or
# repeating itself): the later one is the fresher reading, so it takes the slot
# instead of a stale first one being kept for the rest of the search.
puts "an equal-depth line replaces the one in the slot"

::reviewdriver::collect collectTest {1 18 22 900 300 0 0 120 10 cp 0 {d2d4 d7d5}}
::reviewdriver::collect collectTest {1 18 22 900 300 0 0 120 25 cp 0 {d2d4 c7c5}}
checkEq "the later line at the same depth is kept" \
    [dict get $::reviewdriver::job(collectTest) lines] \
    [dict create 1 {18 25 cp {d2d4 c7c5}}]
::reviewdriver::collect collectTest {1 17 22 900 300 0 0 120 99 cp 0 {c2c4}}
checkEq "and a shallower one still is not" \
    [dict get $::reviewdriver::job(collectTest) lines] \
    [dict create 1 {18 25 cp {d2d4 c7c5}}]
unset ::reviewdriver::job(collectTest)

puts "what the engine's lines say about each move"

set vmap [::review::mainLineMap [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]]
set vres [dict create \
    0 [dict create \
        1 {20 30 cp {e2e4 e7e5}} \
        2 {20 20 cp {d2d4 d7d5}}] \
    1 [dict create \
        1 {20 40 cp {c7c5}} \
        2 {20 25 cp {e7e5 g1f3}} \
        3 {20 10 cp {d7d5}}] \
    2 [dict create \
        1 {20 50 cp {d2d4}} \
        2 {20 40 cp {b1c3}}] \
    3 [dict create \
        1 {20 -120 cp {e7e6}}] \
    4 [dict create \
        1 {20 800 cp {g8f6}}]]
set verd [::reviewdriver::verdicts $vmap $vres]
checkEq "every move whose reference position was searched has a verdict" \
    [dict keys $verd] {1 2 3 4}
# The move the engine preferred is best; the [%eval] is the successor's own
# search (-40: Black to move there, +40 for Black), not the root line's +30.
checkEq "the move the engine preferred is best" [dict get $verd 1] {best best -40}
# Ranked second by the engine, and this is the row the owner's game was built
# from: the root scored e7e5 at +25 for Black (a 15cp drop from its best line,
# which the old rule read as excellent) while the search of the position the move
# reached says White +50, i.e. Black -50. The label reads the second figure -
# the one the comment's [%eval] prints beside it - so the reader and the ladder
# cannot be looking at two different pairs.
checkEq "a ranked move is judged by the successor the comment prints" \
    [dict get $verd 2] {inaccuracy inaccuracy 50}
# Nowhere in the MultiPV window: the searched successor answers too, negated
# because the side to move there is the opponent.
checkEq "a move outside the window falls back to its successor" \
    [dict get $verd 3] {excellent excellent 120}
checkEq "a big drop past the window is a blunder" [dict get $verd 4] {blunder blunder 800}

# The invariant the owner keeps testing, stated as itself: a move whose successor
# search rates it ABOVE the root's best line cannot carry a loss label, whatever
# the root said about the line. Root best +300, the played move ranked at +100,
# and the reached position searched at +320 for the mover.
set impMap [::review::mainLineMap [list {position startpos moves} e2e4 e7e5]]
set impRes [dict create \
    0 [dict create \
        1 {20 300 cp {d2d4 d7d5}} \
        2 {20 100 cp {e2e4 e7e5}}] \
    1 [dict create 1 {20 -320 cp {e7e5 g1f3}}]]
checkEq "a move better than the engine's own line is not a loss" \
    [dict get [::reviewdriver::verdicts $impMap $impRes] 1] {excellent excellent 320}

puts "a won position read as a won position"

# The pair the owner's game supplied. The engine searched the position before the
# move as a mate (17) and the position after it in its proved-win region (-8229
# from the side to move, i.e. White still wins): comparing a distance to mate with
# an evaluation made a move that kept the mate a thousand-centipawn blunder, and
# the coach's prose was built from that verdict.
#
# The played move is not the engine's first choice, so the verdict measures the
# searched successor - the same shape the game had.
proc tokenOk {token} {
    if {[string index $token 0] eq "#"} { return 1 }
    if {[scan $token %f v] != 1} { return 0 }
    return [expr {abs($v) <= 200.0}]
}
proc verdictOf {rootLine succLine played} {
    set map [::review::mainLineMap [list {position startpos moves} $played e7e5]]
    set res [dict create 0 [dict create 1 $rootLine] 1 [dict create 1 $succLine]]
    set ply 1
    set v [dict get [::reviewdriver::verdicts $map $res] $ply]
    lassign $v label base eval_cp
    return [list $label $eval_cp [::seed::label $eval_cp]]
}
lassign [verdictOf {22 17 mate {d2d4 e7e5}} {22 -8229 cp {e7e5 g1f3}} e2e4] \
    lab evalCp token
checkEq "a mate kept for a proved win is not a loss" $lab excellent
checkEq "its score token is one a reader can believe" [tokenOk $token] 1

# Both ends in the proved-win region, which is where the game's -50.85 and -82.29
# came from: the same position answers 800 or 9165 depending on the hash, so two
# such scores cannot be a forty-pawn loss either.
lassign [verdictOf {22 5085 cp {d2d4 e7e5}} {22 -9165 cp {e7e5 g1f3}} e2e4] \
    lab evalCp token
checkEq "two proved wins are not a loss" $lab excellent
checkEq "and its token is read at the ceiling too" [tokenOk $token] 1

# The reverse pair, which improves the mover: an evaluation before the move and a
# mate after it (score_type `mate`, which is how the engine reports one). An
# improvement is never a loss, and the token is its "#N".
lassign [verdictOf {22 300 cp {d2d4 e7e5}} {22 -17 mate {e7e5 g1f3}} e2e4] \
    lab evalCp token
checkEq "a move that reaches a mate is not a loss" \
    [expr {[::movelabels::severity $lab] <= 2}] 1
checkEq "and its token is the mate" $token {#17}

# Every judged move in the game was inside +/-200.00 or a mate; this checks the
# one conversion that makes that true, on the raw scores that broke it.
foreach score {5085 8229 9165 20000 -9165} {
    set cp [::reviewdriver::lineScore [list 22 $score cp {e2e4}]]
    check "a raw $score reaches the review as a believable score" \
        [tokenOk [::seed::label $cp]]
}

# A move with no successor and not the engine's choice has no measurement to
# support a label: no verdict, rather than an "excellent" nothing measured.
set short [dict remove $vres 4]
check "an unmeasured move gets no verdict" \
    [expr {![dict exists [::reviewdriver::verdicts $vmap $short] 4]}]
checkEq "and the moves that were measured keep theirs" \
    [dict keys [::reviewdriver::verdicts $vmap $short]] {1 2 3}

puts "a null move is a header, not a move to judge"

# A null move costs a ply in the map but is not a move: there is nothing to
# label, and writing a comment and variations into it would corrupt the game.
set nmap [::review::mainLineMap [list \
    {position startpos moves} e2e4 \
    {position fen rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1 moves} \
    d7d5]]
set nres [dict create \
    0 [dict create 1 {20 30 cp {e2e4}}] \
    1 [dict create 1 {20 20 cp {g1f3}}] \
    2 [dict create 1 {20 15 cp {d7d5}}]]
set nverd [::reviewdriver::verdicts $nmap $nres]
checkEq "the null move gets no verdict" [dict keys $nverd] {1 3}
# The header says who moves next, so the comment after a null move still carries
# White's point of view rather than a ply-parity guess.
checkEq "and the move after it is still judged from the right side" \
    [dict get $nverd 3] {best best -15}

puts "a game that starts with Black to move"
set fmap [::review::mainLineMap [list \
    {position fen 4k3/8/8/8/8/8/8/4K2R b - - 0 1 moves} e8d8]]
set fres [dict create \
    0 [dict create 1 {20 120 cp {e8d8}}] \
    1 [dict create 1 {20 60 cp {e1e2}}]]
checkEq {[%eval] is White's point of view, not the ply's parity} \
    [dict get [::reviewdriver::verdicts $fmap $fres] 1] {best best 60}

puts "the refinement layer: forced, book, brilliant, great and miss"

# What a move did, not only what it cost. These are ::movelabels::refine's labels,
# and what this pins is the wiring: the context judge assembles from the map, the
# results and the pass's own book boundary, and the fact that every figure it
# cannot prove is left out rather than guessed.

# One legal move is not a choice, however much it loses. Black here has only
# Ka8-a7: the rook on b1 covers b8 and b7.
set forceMap [::review::mainLineMap [list \
    {position fen k7/8/8/8/8/8/8/1R5K b - - 0 1 moves} a8a7]]
set forceRes [dict create \
    0 [dict create 1 {20 0 cp {a8a7}}] \
    1 [dict create 1 {20 500 cp {b1b2}}]]
checkEq "a sole legal move is forced, not a blunder" \
    [dict get [::reviewdriver::verdicts $forceMap $forceRes] 1] {forced best 500}
# With three legal moves the same loss is the move's own: nothing is forced.
set looseMap [::review::mainLineMap [list \
    {position fen k7/8/8/8/8/8/8/7K b - - 0 1 moves} a8b8]]
set looseRes [dict create \
    0 [dict create 1 {20 0 cp {a8a7}}] \
    1 [dict create 1 {20 500 cp {h1g2}}]]
checkEq "one of three legal moves is not forced" \
    [dict get [::reviewdriver::verdicts $looseMap $looseRes] 1] {blunder blunder 500}

# The book is the review's own answer, and it is the book END: a pass that left
# the book at ply 2 has its third move judged even though the ladder's own ply
# window (12) would still call it theory. With no book at all the opening is
# judged rather than labelled, because a caller with no book has no book.
checkEq "a move inside the book is book, not a verdict" \
    [dict get [::reviewdriver::verdicts $vmap $vres 2] 1] {book best -40}
checkEq "a move past the book end is judged, not called book" \
    [dict get [::reviewdriver::verdicts $vmap $vres 2] 3] {excellent excellent 120}
checkEq "a blunder inside the book keeps its name" \
    [dict get [::reviewdriver::verdicts $vmap $vres 2] 4] {blunder blunder 800}

# A sound sacrifice is brilliant: the piece comes back two or more, the engine
# chose the move, and the line does not simply trade straight back. The sacrifice
# is the one the label harness proves on the board (Nxe5, rook for knight).
set sacFen {r1bqk2r/pppp1ppp/2n2n2/2b1p3/2B1P3/2N2N2/PPPP1PPP/R1BQK2R w KQkq - 6 5}
set sacMap [::review::mainLineMap [list "position fen $sacFen moves" f3e5]]
set sacRes [dict create \
    0 [dict create 1 {20 20 cp {f3e5 c6e5}}] \
    1 [dict create 1 {20 -10 cp {c6e5}}]]
checkEq "a sound sacrifice is brilliant" \
    [dict get [::reviewdriver::verdicts $sacMap $sacRes] 1] {brilliant best 10}
# A line that takes the piece back at once is a trade, and the label is the
# ladder's own (best): the sacrifice was never one.
set tradeMap [::review::mainLineMap [list \
    {position fen rnbqkbnr/ppp2ppp/8/3pp3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 0 4 moves} f3e5]]
set tradeRes [dict create \
    0 [dict create 1 {20 20 cp {f3e5 d5e4}}] \
    1 [dict create 1 {20 -10 cp {d5e4 f3e5}}]]
checkEq "a trade is not a sacrifice" \
    [dict get [::reviewdriver::verdicts $tradeMap $tradeRes] 1] {best best 10}

# The only move that keeps the game: the gap between the best and the second line
# is the claim, so it takes two lines to make it.
set gapMap [::review::mainLineMap [list {position startpos moves} e2e4]]
set gapRes [dict create \
    0 [dict create \
        1 {20 30 cp {e2e4 e7e5}} \
        2 {20 -180 cp {d2d4 d7d5}}] \
    1 [dict create 1 {20 -20 cp {e7e5 g1f3}}]]
checkEq "the only move that keeps the game is great" \
    [dict get [::reviewdriver::verdicts $gapMap $gapRes] 1] {great best 20}
# The same move with a one-line reply: the gap to a second line is unknown, so the
# claim cannot be made. This is the ChessDB case, and nothing may invent the line.
set oneMap [::review::mainLineMap [list {position startpos moves} e2e4]]
set oneRes [dict create \
    0 [dict create 1 {20 30 cp {e2e4 e7e5}}] \
    1 [dict create 1 {20 -20 cp {e7e5 g1f3}}]]
checkEq "a one-line reply cannot earn great" \
    [dict get [::reviewdriver::verdicts $oneMap $oneRes] 1] {best best 20}

# A win given away is a miss, not a blunder: the move had the game and no longer
# has it. d2d4 throws away +2.00 for +0.20.
set missMap [::review::mainLineMap [list {position startpos moves} d2d4]]
set missRes [dict create \
    0 [dict create 1 {20 200 cp {e2e4 e7e5}}] \
    1 [dict create 1 {20 -20 cp {e7e5 g1f3}}]]
checkEq "a thrown-away win is a miss" \
    [dict get [::reviewdriver::verdicts $missMap $missRes] 1] {miss mistake 20}

# The verifier still only ever moves a label down: a brilliant the second engine
# withdrew is best, and refine cannot put it back.
set corrected [dict merge $sacRes [dict create corrections [dict create 1 best]]]
checkEq "a verifier's correction still only moves a refined label down" \
    [dict get [::reviewdriver::verdicts $sacMap $corrected] 1] {best best 10}

puts "what the refinement is given, and what it is not given"

# The boards are the map's own replay: the position before the move is the one the
# engine searched, replayed from the spec, never read off the board on screen.
checkEq "the boards are the map's own replay" \
    [dict get [::reviewdriver::fens $vmap] 4] \
    {r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3}
checkEq "the one-position answer agrees with the walk" \
    [::reviewdriver::fenAt $vmap 4] [dict get [::reviewdriver::fens $vmap] 4]
# A null move's header restarts the walk: the map names the position after it, and
# that position is what the next move is judged from.
checkEq "a null move's header is a position of its own" \
    [dict get [::reviewdriver::fens $nmap] 2] \
    {rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1}
# A spec that cannot be replayed is no position at all, not an empty board.
set badMap [::review::mainLineMap [list {position startpos moves} e2e4 zzzz]]
checkEq "a spec that will not replay is not a position" \
    [::reviewdriver::specPosition {position startpos moves e2e4 zzzz}] ""
check "and it takes its successors with it" \
    [expr {[dict exists [::reviewdriver::fens $badMap] 1]
        && ![dict exists [::reviewdriver::fens $badMap] 2]}]

set oneArgs [::reviewdriver::refineArgs $oneMap $oneRes [dict get $oneRes 0] \
    [::reviewdriver::refineContext $oneMap 0] 1 e2e4 30 20 1]
check "a one-line reply leaves the candidates out" \
    [expr {![dict exists $oneArgs candidates]}]
checkEq "the board, the move the move reached, and the count are there" \
    [list [dict exists $oneArgs fen_before] [dict exists $oneArgs fen_after] \
        [dict get $oneArgs legal_moves]] {1 1 20}
checkEq "the book answer is the pass's, not the ply's" [dict get $oneArgs in_book] 0
checkEq "the reached position's search is the sacrifice's line" \
    [dict get $oneArgs pv_after_played] {e7e5 g1f3}
# A move with no search of the position it reaches has no line to show: a -plies
# pass' last move, a mate, a position the pass could not measure.
set noSuccArgs [::reviewdriver::refineArgs $oneMap [dict remove $oneRes 1] \
    [dict get $oneRes 0] [::reviewdriver::refineContext $oneMap 0] 1 e2e4 30 20 1]
check "without that search there is no line" \
    [expr {![dict exists $noSuccArgs pv_after_played]}]

set twoArgs [::reviewdriver::refineArgs $gapMap $gapRes [dict get $gapRes 0] \
    [::reviewdriver::refineContext $gapMap 0] 1 e2e4 30 20 1]
checkEq "two lines are two candidates, best first" \
    [dict get $twoArgs candidates] {30 -180}
checkEq "and the reached position's line is the sacrifice's evidence" \
    [dict get $twoArgs pv_after_played] {e7e5 g1f3}

# A promotion is one move, not four. ::chessboard::legalMoves emits an entry per
# promotion piece - a7a8q, a7a8r, a7a8b, a7a8n - so a position whose only legal move
# is a promotion reported four moves, and the forced test (exactly one) never
# fired: the only move in the position was labelled `best`. Counted by from-to
# squares, four promotions of one pawn are the one choice a reader faces.
# White: Ka1, Ra2, pawns a3 b2 h7; the rook and the two pawns are blocked, b1 is
# covered by the bishop, and h7-h8 is the whole of White's game.
set promoMap [::review::mainLineMap [list \
    {position fen 8/7P/6b1/8/p7/Pp6/RP6/K7 w - - 0 1 moves} h7h8q]]
set promoRes [dict create \
    0 [dict create 1 {20 500 cp {h7h8q}}] \
    1 [dict create 1 {20 0 cp {}}]]
set promoVerdict [lindex [dict get [::reviewdriver::verdicts $promoMap $promoRes] 1] 0]
checkEq "a promotion is the only legal move, and it is forced" $promoVerdict forced
checkEq "so no mark is written for it" [::review::nagForLabel $promoVerdict] ""

# The same promotion from the cheap path. A move that was not the engine's choice
# is normally decided without a board when the engine's own lines named two root
# moves, and that count is of *moves*: h7h8q and h7h8r are two promotions of one
# pawn, so the reply proves nothing about the mover's choice. Counted as UCI
# strings it read as two, the board was skipped, `legal_moves` was never set,
# `refine` fell back to its default of 20 and the only move in the position was
# called a blunder. Played is the rook promotion and slot 1 is the queen's, so the
# mover is not on the engine's move and `$isBest || $distinct < 2` is the branch
# under test - only counting the from-to squares reaches the board.
set promoPickMap [::review::mainLineMap [list \
    {position fen 8/7P/6b1/8/p7/Pp6/RP6/K7 w - - 0 1 moves} h7h8r]]
set promoPickRes [dict create \
    0 [dict create \
        1 {20 500 cp {h7h8q}} \
        2 {20 100 cp {h7h8r}}] \
    1 [dict create 1 {20 0 cp {}}]]
set promoPickArgs [::reviewdriver::refineArgs $promoPickMap $promoPickRes \
    [dict get $promoPickRes 0] [::reviewdriver::refineContext $promoPickMap 0] \
    1 h7h8r 500 100 0]
checkEq "two promotions of one pawn are one root move, so the board is asked" \
    [expr {[dict exists $promoPickArgs legal_moves] \
        ? [dict get $promoPickArgs legal_moves] : ""}] 1
checkEq "and the mover's only move is forced, not judged on its drop" \
    [lindex [dict get [::reviewdriver::verdicts $promoPickMap $promoPickRes] 1] 0] forced

# The gap `great` claims is the engine's first two ranked slots, and neither may be
# a bound. `lowerbound`/`upperbound` is how far a search got before it stopped, not
# a score: slot 1 +30, slot 2 `lowerbound 20`, slot 3 -300 used to skip the bound and
# read the gap as 330, when the second-best line is *at least* 20 and the gap to it
# is at most 10. Unknown, not small - so no candidates, and no `great`.
set boundMap [::review::mainLineMap [list {position startpos moves} e2e4]]
set boundRes [dict create \
    0 [dict create \
        1 {20 30 cp {e2e4 e7e5}} \
        2 {20 20 lowerbound {d2d4 d7d5}} \
        3 {20 -300 cp {c2c4 c7c5}}] \
    1 [dict create 1 {20 -20 cp {e7e5 g1f3}}]]
set boundArgs [::reviewdriver::refineArgs $boundMap $boundRes [dict get $boundRes 0] \
    [::reviewdriver::refineContext $boundMap 0] 1 e2e4 30 30 1]
check "a bound in slot 2 leaves the gap unknown, not wide" \
    [expr {![dict exists $boundArgs candidates]}]
checkEq "and the move is not great on a ceiling" \
    [lindex [dict get [::reviewdriver::verdicts $boundMap $boundRes] 1] 0] best

# Two searches are not one gap either. Each slot carries the depth it was reported
# at, and a capped search can replace slot 1 with a newer, deeper line while slot 2
# still holds an older one: pairing a depth-20 score with a depth-14 one measures
# the difference between two searches, which is the evidence the cloud pre-pass
# refuses to commit. Slot 2 has to share slot 1's depth, or the gap is unknown.
set crossMap [::review::mainLineMap [list {position startpos moves} e2e4]]
set crossRes [dict create \
    0 [dict create \
        1 {20 30 cp {e2e4 e7e5}} \
        2 {14 -300 cp {d2d4 d7d5}}] \
    1 [dict create 1 {20 -20 cp {e7e5 g1f3}}]]
set crossArgs [::reviewdriver::refineArgs $crossMap $crossRes [dict get $crossRes 0] \
    [::reviewdriver::refineContext $crossMap 0] 1 e2e4 30 30 1]
check "a second line from another search is not a second candidate" \
    [expr {![dict exists $crossArgs candidates]}]
checkEq "and no great is claimed across two searches" \
    [lindex [dict get [::reviewdriver::verdicts $crossMap $crossRes] 1] 0] best
# The control: two exact lines, both at slot 1's depth, a real gap. If this stops
# being `great` the two rules above have disabled the feature rather than corrected
# the evidence it runs on.
set deepRes [dict create \
    0 [dict create \
        1 {20 30 cp {e2e4 e7e5}} \
        2 {20 -300 cp {d2d4 d7d5}}] \
    1 [dict create 1 {20 -20 cp {e7e5 g1f3}}]]
set deepArgs [::reviewdriver::refineArgs $crossMap $deepRes [dict get $deepRes 0] \
    [::reviewdriver::refineContext $crossMap 0] 1 e2e4 30 30 1]
checkEq "two exact lines at one depth are two candidates" \
    [dict get $deepArgs candidates] {30 -300}
checkEq "and the real gap still earns great" \
    [lindex [dict get [::reviewdriver::verdicts $crossMap $deepRes] 1] 0] great

# A gap is not a claim about a board nobody could build. `refine`'s `great` branch
# skips its free-capture exclusion when `fen_before` is missing - it reads an
# absence as "not a free capture" - and the caller used to hand it candidates from
# the two scores alone, so a move the board could not replay was labelled great on
# the gap, including a move that simply took what was left hanging. The replay
# failing is the caller's evidence gap, so the caller withholds the claim: no
# `fen_before`, no `candidates`. `position startpos moves zzzz` cannot be walked
# past zzzz, so there is no board before the move at all.
set noBoardMap [::review::mainLineMap [list {position startpos moves zzzz} e2e4]]
set noBoardRes [dict create \
    0 [dict create \
        1 {20 30 cp {e2e4 e7e5}} \
        2 {20 -300 cp {d2d4 d7d5}}] \
    1 [dict create 1 {20 -20 cp {e7e5 g1f3}}]]
set noBoardArgs [::reviewdriver::refineArgs $noBoardMap $noBoardRes \
    [dict get $noBoardRes 0] [::reviewdriver::refineContext $noBoardMap 0] \
    1 e2e4 30 20 1]
check "a replay that failed leaves the board out, so the gap is not a pair" \
    [expr {![dict exists $noBoardArgs fen_before] && ![dict exists $noBoardArgs candidates]}]
checkEq "and the move is best, not great on a board nobody can show" \
    [lindex [dict get [::reviewdriver::verdicts $noBoardMap $noBoardRes] 1] 0] best
# The positive control: the identical two lines, the identical gap, at a position
# the board *can* replay. If this stops being great the gate has switched the
# label off rather than made the caller prove the board behind it.
set boardMap [::review::mainLineMap [list {position startpos moves} e2e4]]
set boardArgs [::reviewdriver::refineArgs $boardMap $noBoardRes \
    [dict get $noBoardRes 0] [::reviewdriver::refineContext $boardMap 0] \
    1 e2e4 30 20 1]
checkEq "the same gap beside a board the replay reached is still a pair" \
    [dict get $boardArgs candidates] {30 -300}
checkEq "and that move is still great" \
    [lindex [dict get [::reviewdriver::verdicts $boardMap $noBoardRes] 1] 0] great

# What refinement is told the move reached. The best line's own score at the root
# is the *before* figure; with no search of the position after the move there is
# no second figure at all, and passing the first one twice lets the gap branch
# read `cp_after >= cp_before - 20` off a number compared with itself. The base
# ladder still gets its pair (that is what `best` is made of); refinement, which
# is a claim about what the move kept, gets nothing to claim from - so the base
# label stands.
set unmeasuredMap [::review::mainLineMap [list {position startpos moves} e2e4]]
set unmeasuredRes [dict create \
    0 [dict create \
        1 {20 30 cp {e2e4 e7e5}} \
        2 {20 -300 cp {d2d4 d7d5}}]]
checkEq "a gap with no score for the reached position is best, not great" \
    [lindex [dict get [::reviewdriver::verdicts $unmeasuredMap $unmeasuredRes] 1] 0] best
# The positive control: the same two lines, the same gap, and the reached
# position actually searched. If this stops being great the rule has switched
# the label off rather than made the caller prove the position behind it.
set measuredRes [dict merge $unmeasuredRes [dict create 1 [dict create 1 {20 -20 cp {e7e5 g1f3}}]]]
checkEq "and the same gap with a score after the move is great" \
    [lindex [dict get [::reviewdriver::verdicts $unmeasuredMap $measuredRes] 1] 0] great

# `forced` and `book` are facts about the position before the move, not
# judgements about the score it reached: they must survive a missing successor
# score. White's king on a1 has exactly one legal move (a1b1), and the position
# after it is not searched.
set forcedMap [::review::mainLineMap \
    [list {position fen 7k/8/8/8/8/8/6q1/K7 w - - 0 1} a1b1]]
set forcedRes [dict create 0 [dict create 1 {20 30 cp {a1b1}}]]
checkEq "a sole legal move with no successor score is still forced" \
    [lindex [dict get [::reviewdriver::verdicts $forcedMap $forcedRes] 1] 0] forced
# The same fixture with the successor searched is forced too: the label must
# not depend on whether that score happened to arrive.
set forcedMeasured [dict merge $forcedRes \
    [dict create 1 [dict create 1 {20 -25 cp {h8g8}}]]]
checkEq "and it is forced when the successor is searched as well" \
    [lindex [dict get [::reviewdriver::verdicts $forcedMap $forcedMeasured] 1] 0] forced
# Book is the other score-free label: a move inside the pass's book boundary
# with no successor score reads as theory rather than as a judgement.
checkEq "a book move with no successor score is still book" \
    [lindex [dict get [::reviewdriver::verdicts $unmeasuredMap $unmeasuredRes 5] 1] 0] book

set badArgs [::reviewdriver::refineArgs $badMap [dict create] \
    [dict create 1 {20 30 cp {e2e4 e7e5}}] \
    [::reviewdriver::refineContext $badMap 0] 2 zzzz 30 20 0]
check "a move the board cannot play has no move count" \
    [expr {![dict exists $badArgs legal_moves]}]

# What a reader sees. These five labels reach the writer for the first time here,
# so the mark each one carries and the token it puts in the comment are pinned
# with the wiring rather than left to the ladder's own harness.
checkEq "a brilliant move is marked !!" [::review::nagForLabel brilliant] "!!"
checkEq "a great move is marked !" [::review::nagForLabel great] "!"
checkEq "a missed win is marked ?" [::review::nagForLabel miss] "?"
checkEq "a forced move carries no mark" [::review::nagForLabel forced] ""
checkEq "and a book move carries none either" [::review::nagForLabel book] ""
check "and the verdict token names the label" \
    [string match {*\[brilliant\]*} [::review::commentText brilliant 30]]

puts "a pass over a game: search first, write after"

# The sc_* layer, stubbed the way tests/tcl/game_review.tcl stubs it: what is
# under test is which calls are made and in what order.
set ::events {}
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeVarAt ""
set ::fakeVarFirst ""
set ::fakeComments {}
set ::fakeComment ""
set ::fakeNags {}
proc nagsAt {ply} {
    if {[dict exists $::fakeNags $ply]} { return [dict get $::fakeNags $ply] }
    return ""
}
# How sc_pos getNags spells a mark: the six move marks as symbols and every
# other NAG as "$<code>" (game_printNag, plain PGN). A stub that answers "D"
# would let the review layer pass while the app compares a symbol to a code.
proc fakeNagSpelling {nag} {
    switch -- $nag {
        "="  { return "\$10" }
        "~"  { return "\$13" }
        "+=" { return "\$14" }
        "=+" { return "\$15" }
        "+/-" { return "\$16" }
        "-/+" { return "\$17" }
        "+-" { return "\$18" }
        "-+" { return "\$19" }
        "+--" { return "\$20" }
        "--+" { return "\$21" }
        "~=" { return "\$44" }
        N    { return "\$146" }
        x    { return "\$147" }
        D    { return "\$201" }
    }
    return $nag
}
proc sc_pos {args} {
    set what [lindex $args 0]
    # Recorded so a test can see every board command the pass reaches for: a NAG
    # is invisible to a caller that never asks for it.
    lappend ::events [list pos $what]
    switch -- $what {
        location { return $::fakeLoc }
        side { return [expr {$::fakeLoc % 2 ? "black" : "white"}] }
        fen { return "$::fakeLoc/$::fakeLevel" }
        getComment {
            set key $::fakeLoc
            if {$::fakeLevel > 0} { set key "var:$::fakeVarAt:$::fakeLoc" }
            if {[dict exists $::fakeComments $key]} {
                return [dict get $::fakeComments $key]
            }
            return $::fakeComment
        }
        setComment {
            set key $::fakeLoc
            if {$::fakeLevel > 0} { set key "var:$::fakeVarAt:$::fakeLoc" }
            lappend ::events [list setComment [lindex $args 1]]
            dict set ::fakeComments $key [lindex $args 1]
            return ""
        }
        getNags {
            if {[dict exists $::fakeNags $::fakeLoc]} {
                set out {}
                foreach n [dict get $::fakeNags $::fakeLoc] {
                    lappend out [fakeNagSpelling $n]
                }
                return $out
            }
            return ""
        }
        addNag {
            set nag [lindex $args 1]
            set nags [nagsAt $::fakeLoc]
            # Scid replaces the first move mark instead of appending a second;
            # ::review::applyMarks writes over a user's mark only when
            # replace_marks is on (the default), and leaves it when it is off.
            set six {! ? !! ?? !? ?!}
            if {[lsearch -exact $six $nag] >= 0} {
                set i 0
                foreach n $nags {
                    if {[lsearch -exact $six $n] >= 0} {
                        set nags [lreplace $nags $i $i $nag]
                        dict set ::fakeNags $::fakeLoc $nags
                        return ""
                    }
                    incr i
                }
            }
            # MAX_NAGS is 8 and AddNag refuses once seven are there.
            if {[llength $nags] + 1 >= 8} { return "" }
            lappend nags $nag
            dict set ::fakeNags $::fakeLoc $nags
            return ""
        }
        clearNags {
            dict set ::fakeNags $::fakeLoc {}
            return ""
        }
    }
    return ""
}
proc sc_move {args} {
    set what [lindex $args 0]
    set n [lindex $args 1]
    switch -- $what {
        ply {
            if {$n <= $::fakeLen} {
                set ::fakeLoc $n
                set ::fakeLevel 0
                set ::fakeNums {}
                set ::fakeExit {}
            }
        }
        forward {
            if {$n eq ""} { set n 1 }
            incr ::fakeLoc $n
        }
        back { incr ::fakeLoc -1 }
    }
    return ""
}
proc sc_var {args} {
    switch -- [lindex $args 0] {
        level  { return $::fakeLevel }
        number { return [lindex $::fakeNums end] }
        count  { return 0 }
        list   {
            if {[dict exists $::fakeVars $::fakeLoc]} {
                return [dict get $::fakeVars $::fakeLoc]
            }
            return {}
        }
        enter {
            lappend ::fakeExit $::fakeLoc
            lappend ::fakeNums [lindex $args 1]
            incr ::fakeLevel
            incr ::fakeLoc
            return ""
        }
        exit {
            if {$::fakeLevel == 0} { error "No such variation!" }
            # A variation that was inserted whole is one the game now holds: its
            # first move is what a second review has to find and not repeat.
            if {$::fakeVarFirst ne "" && $::fakeVarAt ne ""} {
                dict lappend ::fakeVars $::fakeVarAt $::fakeVarFirst
            }
            set ::fakeVarFirst ""
            set ::fakeLoc [lindex $::fakeExit end]
            set ::fakeExit [lrange $::fakeExit 0 end-1]
            set ::fakeNums [lrange $::fakeNums 0 end-1]
            incr ::fakeLevel -1
            return ""
        }
        create {
            lappend ::events {var create}
            set ::fakeVarAt $::fakeLoc
            set ::fakeVarFirst ""
            lappend ::fakeExit $::fakeLoc
            lappend ::fakeNums 0
            incr ::fakeLevel
            return ""
        }
    }
    return ""
}
proc sc_game {args} {
    if {[lindex $args 0] eq "UCI_mainLine"} { return $::fakeMainLine }
    if {[lindex $args 0] eq "tags"} {
        if {[lindex $args 1] eq "get"} { return $::fakeExtra }
        if {[lindex $args 1] eq "set"} {
            set raw [lindex $args 3]
            set ::fakeExtraList $raw
            set lines {}
            foreach entry $raw {
                if {[llength $entry] == 2} {
                    lassign $entry name value
                    lappend lines "$name \"$value\""
                } else {
                    lappend lines $entry
                }
            }
            set ::fakeExtra [join $lines "\n"]
            return ""
        }
    }
    return ""
}
set ::fakeExtra ""
namespace eval ::ucifmt {
    proc sc_move_add {moves} {
        if {!$::fakeLevel} { return 0 }
        if {$::fakeVarFirst eq ""} { set ::fakeVarFirst $moves }
        # The real command advances the cursor; the stubbed variation first
        # move is where the engine-name comment lands.
        incr ::fakeLoc
        return 0
    }
}

# Every engine message and every write lands in one log, so the order they
# happened in is a fact about the run rather than an assumption.
proc writesSoFar {} {
    set out {}
    foreach e $::events {
        if {[lindex $e 0] eq "setComment" || [string equal $e {var create}]} {
            lappend out $e
        }
    }
    return $out
}
proc feedEvent {msgType msgData} {
    lappend ::events [list msg $msgType]
    {*}$::engine_callback [list $msgType $msgData]
}
proc onRunProgress {done total} { lappend ::runProgress [list $done $total] }

# The deterministic report is part of the pass: the default writer must ask for
# it, once, from the same results, with the pass's own `report` flag. Recorded
# here rather than written, because the report's module has its own test; the
# flag is what decides whether a whole game or a single move gets one.
namespace eval ::reviewreport {}
set ::reportCalls {}
proc ::reviewreport::write {p results} {
    lappend ::reportCalls [dict create report [dict get $p report] \
        results [llength $results]]
}

::review::reset
::review::setValue var_lines 1
set runcfg {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {
    {Threads 8 integer 1 1 128}
    {Hash 256 spin 16 1 4096}
    {MultiPV 3 spin 1 1 10}
}}
set ::sent {}
set ::closed {}
set ::runProgress {}
set ::events {}

checkEq "a pass over the whole line starts" \
    [::reviewdriver::run $runcfg -progress ::onRunProgress] ""
checkEq "and reports that it is searching" [dict get [::reviewdriver::status] state] searching
checkEq "with every position of the line to search" \
    [dict get [::reviewdriver::status] total] 5
checkEq "nothing is written before the engine has answered" [writesSoFar] {}

feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
checkEq "the first position searched is the start of the line" \
    [lindex $::sent end] {send 20 Go {{position startpos moves} {{depth 18}}}}

feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 20 cp 0 d2d4 d7d5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 40 cp 0 c7c5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 25 cp 0 e7e5 g1f3}
feedEvent InfoPV {3 20 22 900 300 0 0 120 10 cp 0 d7d5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 50 cp 0 d2d4}
feedEvent InfoPV {2 20 22 900 300 0 0 120 40 cp 0 b1c3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -120 cp 0 e7e6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 800 cp 0 g8f6}
feedEvent InfoBestMove {}
pump

set st [::reviewdriver::status]
checkEq "the pass finished" [dict get $st state] done
checkEq "every position answered" [dict get $st searched] 5
checkEq "every move was written" [dict get $st written] 4
checkEq "none was refused" [dict get $st failed] 0
checkEq "the cursor was verified back where the pass found it" [dict get $st restored] 1
checkEq "which is where the reader left it" [list $::fakeLoc $::fakeLevel] {2 0}
checkEq "progress reports each finished position" [lindex $::runProgress 0] {1 5}
checkEq "all of them" [llength $::runProgress] 5

# The pass writes the game's report as well as its moves: the header block in the
# game comment is the only place the accuracy, the tally and the key moments
# reach the user, and it comes from these same results.
checkEq "the default writer asks for the game report" [llength $::reportCalls] 1
checkEq "with the whole-game flag" \
    [dict get [lindex $::reportCalls 0] report] 1
check "and the results it just wrote" \
    [expr {[dict get [lindex $::reportCalls 0] results] > 0}]

# The write phase may only begin once the engine is done with the game: a write
# moves the board, and the position strings came from a snapshot of it.
set lastBest -1
set firstWrite -1
set i 0
foreach e $::events {
    if {[lindex $e 0] eq "msg" && [lindex $e 1] eq "InfoBestMove"} { set lastBest $i }
    if {$firstWrite < 0 && ([lindex $e 0] eq "setComment" || [string equal $e {var create}])} {
        set firstWrite $i
    }
    incr i
}
check "nothing is written until the last InfoBestMove" \
    [expr {$lastBest >= 0 && $firstWrite > $lastBest}]

set comments {}
set engineMarks {}
foreach e $::events {
    if {[lindex $e 0] ne "setComment"} { continue }
    set text [lindex $e 1]
    if {[string match {Stockfish *} $text]} {
        lappend engineMarks $text
    } elseif {[string first {%eval} $text] >= 0} {
        lappend comments $text
    }
}
checkEq "the verdicts are written once each, in ply order" $comments [list \
    [verdict {[best] [%eval -0.40]}] \
    [verdict {[inaccuracy] [%eval +0.50]}] \
    [verdict {[excellent] [%eval +1.20]}] \
    [verdict {[blunder] [%eval +8.00]}]]
# The blunder at ply 4 is Black's: the best line's -1.20 for Black is +1.20 in
# White's view, the same view as the verdicts' [%eval].
checkEq "the variation's first move carries the engine name and its score" \
    $engineMarks {{Stockfish [%eval +1.20]}}
# The record carries the limits the pass ran with, not just the engine: the same
# engine at another depth has not measured the same game.
check "the whole-game review records the engine and its depth in the Annotator tag" \
    [expr {[string first {Annotator "Stockfish (depth 18)"} $::fakeExtra] >= 0}]
checkEq {and the [%eval] token reads back as the score that was written} \
    [::seed::score [lindex $comments 2]] 120
checkEq "a mate round-trips through the same token" \
    [::seed::score [::review::commentText best [::movelabels::mateToCp 3]]] \
    [::movelabels::mateToCp 3]

puts "a refused write is collected, not fatal"

# The board has two plies but the map says four: the last two writes are refused
# and the first two still land.
set ::fakeLen 2
set ::events {}
set ::runProgress {}
::review::reset
::review::setValue var_lines 0
checkEq "a second pass starts" [::reviewdriver::run $runcfg] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 40 cp 0 c7c5}
feedEvent InfoPV {3 20 22 900 300 0 0 120 25 cp 0 e7e5}
feedEvent InfoPV {4 20 22 900 300 0 0 120 10 cp 0 d7d5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 40 cp 0 c7c5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 25 cp 0 e7e5 g1f3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 50 cp 0 d2d4}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -120 cp 0 e7e6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 800 cp 0 g8f6}
feedEvent InfoBestMove {}
pump

set st [::reviewdriver::status]
checkEq "the pass still finished" [dict get $st state] done
checkEq "the moves that fit were written" [dict get $st written] 2
checkEq "the ones that did not are counted, not fatal" [dict get $st failed] 2
checkEq "and their reasons are kept" [dict get $st errors] \
    {{ply 3 is not in this game} {ply 4 is not in this game}}
set ::fakeLen 4

puts "one move at a time: -plies"

# Move Comment is a review of one move: the same pass, told which moves to
# judge. Without that a comment would write the rest of the game as well.
::review::reset
::review::setValue var_lines 0
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeComments {}
set ::fakeComment ""
set ::events {}
set ::reportCalls {}
set ::runProgress {}
set ::fakeLen 4
set ::sent {}
checkEq "a single move starts" [::reviewdriver::run $runcfg -plies {3}] ""
checkEq "and only the two positions that judge it" \
    [dict get [::reviewdriver::status] total] 2
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
checkEq "the first Go is the position before the move" [lindex $::sent end] \
    {send 20 Go {{position startpos moves e2e4 e7e5} {{depth 18}}}}
feedEvent InfoPV {1 20 22 900 300 0 0 120 50 cp 0 d2d4}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 20 cp 0 b8c6}
feedEvent InfoBestMove {}
pump
set st [::reviewdriver::status]
set comments {}
foreach e $::events {
    if {[lindex $e 0] eq "setComment"} { lappend comments [lindex $e 1] }
}
checkEq "the pass finished" [dict get $st state] done
checkEq "only the move asked for was written" [llength $comments] 1
check "and its comment carries the score the pass measured" \
    [expr {[string first {%eval -0.20} [lindex $comments 0]] >= 0}]
checkEq "and the pass asks for no game report" \
    [dict get [lindex $::reportCalls 0] report] 0

# The pre-pass switch reaches the pass the same way: ::reviewdriver::run reads
# ::review::effective's answer from the config it was handed, once, at the start.
# run() answers "" rather than its token, so the job array is where the pass it
# started is read.
proc runningToken {} {
    set best -1
    set out ""
    foreach t [array names ::reviewdriver::job] {
        if {![regexp {^pass(\d+)$} $t -> n]} { continue }
        if {$n > $best} { set best $n ; set out $t }
    }
    return $out
}

puts "\nthe pre-pass switch reaches the pass"

::review::reset
set ::events {}
set ::sent {}
set noprepass {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {{cloud_eval false}}}
checkEq "a run on a config that turns the pre-pass off starts" \
    [::reviewdriver::run $noprepass -plies {1}] ""
set token [runningToken]
checkEq "and the pass runs with the pre-pass off" \
    [dict get $::reviewdriver::job($token) cloud] 0
::reviewdriver::cancel
pump
# A config that says nothing runs with it on, which is the built-in default.
set ::sent {}
::review::reset
checkEq "a run on a config that says nothing starts" \
    [::reviewdriver::run $runcfg -plies {1}] ""
set token [runningToken]
checkEq "and runs with the pre-pass on" \
    [dict get $::reviewdriver::job($token) cloud] 1
::reviewdriver::cancel
pump

# The depth is the caller's answer too: a comment has to be the one a review
# would have written, so the window searches at the review's depth, and a
# shallow window analysis is not that depth.
::review::reset
set ::events {}
set ::sent {}
checkEq "a caller's depth starts" [::reviewdriver::run $runcfg -depth 8 -plies {1}] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
checkEq "and the Go carries it, not the setting's 18" [lindex $::sent end] \
    {send 20 Go {{position startpos moves} {{depth 8}}}}
::reviewdriver::cancel
pump
set ::sent {}
checkEq "a list of moves is what -plies takes" \
    [::reviewdriver::run $runcfg -plies {1 two}] {-plies must be a list of move numbers}
checkEq "nothing was opened for it" $::sent {}
checkEq "a depth must be a whole number" \
    [::reviewdriver::run $runcfg -depth deep] {-depth must be a whole number}
checkEq "and neither was that" $::sent {}

# The cap is the engine preset's, read through ::review::effective exactly as the
# depth is, so a run cannot search on a bound the reader never set anywhere. The
# Go carries both when both are set: the engine stops at whichever comes first.
puts "a capped run"
set capped {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {} {movetime 900}}
set ::engines(list) [list $capped]
::review::reset
set ::events {}
set ::sent {}
checkEq "a capped run starts" [::reviewdriver::run $capped -plies {1}] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
checkEq "and its Go carries the preset's cap" [lindex $::sent end] \
    {send 20 Go {{position startpos moves} {{depth 18} {movetime 900}}}}
::reviewdriver::cancel
pump
# A preset with no cap leaves the pass uncapped: `go depth N` and no time bound.
set uncapped {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {} {}}
set ::engines(list) [list $uncapped]
set ::events {}
set ::sent {}
checkEq "an uncapped run starts" [::reviewdriver::run $uncapped -plies {1}] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
checkEq "and its Go carries the depth alone" [lindex $::sent end] \
    {send 20 Go {{position startpos moves} {{depth 18}}}}
::reviewdriver::cancel
pump
set ::engines(list) {}
::review::reset

puts "a second review replaces the first"

# The point of writing into the open game: the user presses Game Review twice,
# and the second run replaces its labels, its [%eval]s and its variations instead
# of stacking a second copy of each. ::review::writeMove strips the old verdict
# and dedupes variations by first move; this proves it through the whole pass,
# on a board that remembers what was written.
::review::reset
::review::setValue var_lines 1
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeComments {}
set ::fakeComment ""
set ::fakeNags {}
set ::events {}
set ::runProgress {}
# The move at ply 2 already carries the user's own note and a NAG. The pass adds
# its verdict to the comment; with Replace conflicting marks and assessments on
# (the default) the review's ?! takes the user's !? on the first pass, and the
# second pass replaces only the verdict. The user's mark was "!?" rather than
# the "?!" this game's first pass labels the move with: a label's own mark is the
# review's to take off again on a re-review, and a user's mark that happens to
# be the same symbol is then indistinguishable from it.
dict set ::fakeComments 2 "A fine move."
dict set ::fakeNags 2 "!?"
# A hand-made assessment on a move whose verdict is the best (no mark, band
# unchanged). Nothing is cleared any more, so the quiet verdict leaves the
# user's own assessment on the move alone.
dict set ::fakeNags 1 "+-"

checkEq "the first review starts" [::reviewdriver::run $runcfg] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 20 cp 0 d2d4 d7d5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 40 cp 0 c7c5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 25 cp 0 e7e5 g1f3}
feedEvent InfoPV {3 20 22 900 300 0 0 120 10 cp 0 d7d5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 50 cp 0 d2d4}
feedEvent InfoPV {2 20 22 900 300 0 0 120 40 cp 0 b1c3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -120 cp 0 e7e6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 800 cp 0 g8f6}
feedEvent InfoBestMove {}
pump
checkEq "the first review wrote every move" \
    [dict get [::reviewdriver::status] written] 4
checkEq "and left the user's own note in front of its verdict" \
    [dict get $::fakeComments 2] "A fine move. [verdict {[inaccuracy] [%eval +0.50]}]"
# The position assessment follows the band change, so ply 2 (the first move
# that leaves the equal band) gets += while ply 1 keeps its own assessment.
checkEq "the move that tips the balance carries its assessment" \
    [nagsAt 2] "?! +="
checkEq "a quiet verdict leaves an assessment on the move alone" \
    [nagsAt 1] "+-"
# Only the blunder (ply 4) gets a variation: the best and excellent moves have
# no better move to show, so their next-best line is not inserted.
checkEq "only the blunder's better move is in the game" \
    $::fakeVars {3 e7e6}
checkEq "the labels the first review gave" [list \
    [dict get $::fakeComments 1] [dict get $::fakeComments 3] [dict get $::fakeComments 4]] \
    [list [verdict {[best] [%eval -0.40]}] [verdict {[excellent] [%eval +1.20]}] [verdict {[blunder] [%eval +8.00]}]]
checkEq "the blunder carries the mark its label implies" [nagsAt 4] "?? +--"
checkEq "and the move before it has only the diagram" [nagsAt 3] "D"

# The same game, different answers.
set ::events {}
set ::runProgress {}
set ::notified {}
checkEq "the second review starts" [::reviewdriver::run $runcfg -notify 1] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 10 cp 0 e2e4 d7d5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 5 cp 0 d2d4}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 8 cp 0 e7e5 g1f3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 6 cp 0 g1f3 b8c6}
feedEvent InfoPV {2 20 22 900 300 0 0 120 4 cp 0 d2d4}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 4 cp 0 b8c6 g1f3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 3 cp 0 g1f3}
feedEvent InfoBestMove {}
pump
set st [::reviewdriver::status]
checkEq "the second review finished" [dict get $st state] done
checkEq "writing into the game it found" [dict get $st written] 4
checkEq "the old verdict is gone, not stacked" \
    [dict get $::fakeComments 1] [verdict {[best] [%eval -0.08]}]
checkEq "one verdict and one score per move" \
    [regexp -all {\[%eval [^\]]*\]} [dict get $::fakeComments 1]] 1
checkEq "the user's note and the new verdict, in that order" \
    [dict get $::fakeComments 2] "A fine move. [verdict {[best] [%eval +0.06]}]"
checkEq "the marks nothing was written on survive both runs" [nagsAt 2] "?! +="
checkEq "a second review does not stack the same Annotator entry" \
    [regexp -all {Stockfish} $::fakeExtra] 1
checkEq "a finished review regenerates the game text" \
    [lindex $::notified end] -pgn
checkEq "a verdict from the first run is replaced, not appended" \
    [dict get $::fakeComments 3] [verdict {[best] [%eval -0.04]}]
checkEq "and so is the last one" [dict get $::fakeComments 4] [verdict {[best] [%eval +0.03]}]
checkEq "the variations were not inserted a second time" \
    $::fakeVars {3 e7e6}
checkEq "so no variation was created at all" [lsearch -all $::events {var create}] {}
# A NAG is not the pass's to touch: it writes comments and moves the cursor, and
# asks the board for nothing else. A NAG already on the move cannot be eaten.
set asked {}
foreach e $::events {
    if {[lindex $e 0] eq "pos"} { lappend asked [lindex $e 1] }
}
checkEq "the second pass writes only comments, no marks" \
    [lsort -unique $asked] {fen getComment location setComment}
# The second run's verdicts are all best: no mark is written for them and
# nothing is taken off the moves either, so what the first pass wrote stays.
set leftover ""
catch { set leftover [dict get $::fakeNags 4] }
checkEq "nothing is taken off the blunder move on a re-review" $leftover "?? +--"
set diag ""
catch { set diag [dict get $::fakeNags 3] }
checkEq "and its diagram stays" $diag "D"
checkEq "the board ends where the user left it" [list $::fakeLoc $::fakeLevel] {2 0}
checkEq "and the driver says the restore was exact" [dict get $st restored] 1

puts "a band change the diagram's last mark displaces is written at the next scored move"

# The move before a blunder arrives with six marks, so its last free slot goes to
# the diagram and the band change the blunder brings (+-) has nowhere to go. The
# band is then pending, not lost: the next scored move in the same band carries
# it, and a move that does not change the band repeats nothing.
::review::reset
::review::setValue var_lines 0
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeComments {}
set ::fakeComment ""
set ::fakeNags {}
set ::events {}
set ::runProgress {}
dict set ::fakeNags 1 {N x RR B $158 $159}
checkEq "the pass over a full move starts" [::reviewdriver::run $runcfg] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -30 cp 0 c7c5 g1f3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 320 cp 0 d2d4 d7d5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -320 cp 0 d7d5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 320 cp 0 d7d5}
feedEvent InfoBestMove {}
pump
set st [::reviewdriver::status]
checkEq "every move was written" [dict get $st written] 4
checkEq "the blunder carries its mark and no assessment" [nagsAt 2] "??"
checkEq "the diagram took the predecessor's last mark" \
    [list [llength [nagsAt 1]] [lindex [nagsAt 1] end]] {7 D}
check "the displaced band change is the warning" \
    [expr {[string first {ply 2: the diagram took the last mark, +- left out} \
        [warnText $st]] >= 0}]
checkEq "the next scored move writes the pending band" [nagsAt 3] "+-"
checkEq "and the move after it repeats nothing" [nagsAt 4] ""
::review::reset

puts "a band change the Replace option keeps is written at the next scored move"

# With the option off, an assessment already on the move is kept and nothing is
# written for the band change; the band stays pending, so the next scored move in
# the same band carries it rather than the review going silent on the change.
::review::reset
::review::setValue var_lines 0
::review::setValue replace_marks 0
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeComments {}
set ::fakeComment ""
set ::fakeNags {}
set ::events {}
set ::runProgress {}
dict set ::fakeNags 2 {+=}
checkEq "the pass with the option off starts" [::reviewdriver::run $runcfg] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -30 cp 0 c7c5 g1f3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 320 cp 0 d2d4 d7d5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -320 cp 0 d7d5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 320 cp 0 d7d5}
feedEvent InfoBestMove {}
pump
set st [::reviewdriver::status]
checkEq "every move was written" [dict get $st written] 4
checkEq "the kept assessment stays and the mark is written beside it" \
    [nagsAt 2] {+= ??}
check "the kept assessment is the warning" \
    [expr {[string first {ply 2: the existing += assessment kept, +- left out} \
        [warnText $st]] >= 0}]
checkEq "the next scored move writes the pending band" [nagsAt 3] "+-"
checkEq "and the move after it repeats nothing" [nagsAt 4] ""
::review::reset

puts "a mark is replaced on the move it belongs to"

# The move was a blunder last time (?? and a diagram on the move before). It is
# a mistake now: the old marks go, and the ? lands on the move itself, not on
# the move the diagram was taken off.
::review::reset
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeComments {}
set ::fakeNags {}
set ::events {}
set ::runProgress {}
dict set ::fakeComments 4 {[Blunder] [%eval +8.00]}
dict set ::fakeNags 4 "??"
dict set ::fakeNags 3 "D"
checkEq "the pass starts over a previous verdict" [::reviewdriver::run $runcfg] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 20 cp 0 d2d4}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 c2c4}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -120 cp 0 e7e6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 290 cp 0 g8f6}
feedEvent InfoBestMove {}
pump
checkEq "the old blunder mark is replaced by the mistake's" [nagsAt 4] "? +-"
checkEq "and the diagram has not moved" [nagsAt 3] "D"
::review::reset

puts "a conflicting user move mark is replaced by default"

# With Replace conflicting marks and assessments on (the default), Scid's
# AddNag replaces the first move mark in place, so the review's ?? takes the
# place of the user's !? and the label still lands.
::review::reset
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeComments {}
set ::fakeNags {}
set ::events {}
set ::runProgress {}
dict set ::fakeNags 4 "!?"
checkEq "the pass runs over the user's mark" [::reviewdriver::run $runcfg] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 20 cp 0 d2d4}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 c2c4}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -120 cp 0 e7e6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 800 cp 0 g8f6}
feedEvent InfoBestMove {}
pump
checkEq "the existing mark is replaced by the review's" [nagsAt 4] "?? +--"
check "and the review's label still landed" \
    [expr {[string first {[blunder]} [dict get $::fakeComments 4]] >= 0}]
# With the Replace option off the user's mark is left alone and the review
# writes no move mark on that move; its label and assessment still land.
::review::reset
::review::setValue replace_marks 0
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeComments {}
set ::fakeNags {}
set ::events {}
set ::runProgress {}
dict set ::fakeNags 4 "!?"
checkEq "the pass runs over the user's mark with the option off" \
    [::reviewdriver::run $runcfg] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 20 cp 0 d2d4}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 c2c4}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -120 cp 0 e7e6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 800 cp 0 g8f6}
feedEvent InfoBestMove {}
pump
checkEq "the user's mark is kept with the option off" [nagsAt 4] "!? +--"
check "and the review's label still landed" \
    [expr {[string first {[blunder]} [dict get $::fakeComments 4]] >= 0}]
::review::reset

puts "an unmeasured move keeps what the last review wrote"

# The engine can answer a position without a usable score (a bound, no PV). The
# move then has no verdict; the last review's comment and marks must be left
# alone rather than half-cleared.
::review::reset
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeComments {}
set ::fakeNags {}
set ::events {}
set ::runProgress {}
dict set ::fakeComments 4 {[Blunder] [%eval +8.00]}
dict set ::fakeNags 4 "??"
dict set ::fakeNags 3 "D"
checkEq "a single-move pass starts" [::reviewdriver::run $runcfg -plies {4}] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 lowerbound 0 e7e6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 800 cp 0 g8f6}
feedEvent InfoBestMove {}
pump
checkEq "the unmeasured move was not written"     [dict get [::reviewdriver::status] written] 0
checkEq "its comment is untouched" \
    [dict get $::fakeComments 4] {[Blunder] [%eval +8.00]}
checkEq "and so is its mark" [nagsAt 4] "??"
checkEq "and the diagram before it" [nagsAt 3] "D"
::review::reset

puts "a verdict outranks a bound in the same slot"

# A capped search stops mid-line: the engine reports a slot as a bound, then
# finishes the exact score. Keeping the deepest line per slot and nothing else
# dropped the exact one - at the same depth it was "not deeper" - and a deeper
# bound overwrote an exact line already in hand. ::reviewdriver::lineScore refuses
# a bound, so either way the ply was written with no verdict at all.
proc fakeBoard {} {
    set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
    set ::fakeLen 4
    set ::fakeLoc 2
    set ::fakeLevel 0
    set ::fakeNums {}
    set ::fakeExit {}
    set ::fakeVars {}
    set ::fakeComments {}
    set ::fakeNags {}
    set ::events {}
    set ::runProgress {}
}

::review::reset
fakeBoard
checkEq "the pass starts on a position answered by a bound first" \
    [::reviewdriver::run $runcfg] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 lowerbound 0 e2e4}
feedEvent InfoPV {1 20 22 900 300 0 0 120 10 cp 0 e2e4 d7d5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 5 cp 0 d2d4}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 8 cp 0 e7e5 g1f3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 6 cp 0 g1f3 b8c6}
feedEvent InfoPV {2 20 22 900 300 0 0 120 4 cp 0 d2d4}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 4 cp 0 b8c6 g1f3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 3 cp 0 g1f3}
feedEvent InfoBestMove {}
pump
checkEq "the exact line at the same depth took the slot" \
    [dict get [::reviewdriver::status] written] 4

# The other order: the slot already holds a verdict and a deeper bound arrives
# after it. Depth alone would have replaced it.
::review::reset
fakeBoard
checkEq "a pass where the bound comes last starts" \
    [::reviewdriver::run $runcfg] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 18 22 900 300 0 0 120 10 cp 0 e2e4 d7d5}
feedEvent InfoPV {1 22 22 900 300 0 0 120 30 lowerbound 0 e2e4}
feedEvent InfoPV {2 20 22 900 300 0 0 120 5 cp 0 d2d4}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 8 cp 0 e7e5 g1f3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 6 cp 0 g1f3 b8c6}
feedEvent InfoPV {2 20 22 900 300 0 0 120 4 cp 0 d2d4}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 4 cp 0 b8c6 g1f3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 3 cp 0 g1f3}
feedEvent InfoBestMove {}
pump
checkEq "a deeper bound does not overwrite a verdict" \
    [dict get [::reviewdriver::status] written] 4
::review::reset

# Some engines omit `depth`, and ::uci::parseline leaves the slot empty when they
# do. The collector dropped every such line, so a capped pass recorded the ply as
# unjudged and wrote nothing for the move even though the engine had scored it.
puts "a pass whose engine reports no depth still judges the move"

::review::reset
fakeBoard
checkEq "the depth-less pass starts" [::reviewdriver::run $runcfg -plies {1}] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 {} 22 900 300 0 0 120 30 cp 0 {e2e4 e7e5}}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 12 cp 0 {e7e5 g1f3}}
feedEvent InfoBestMove {}
pump
checkEq "the move is judged from the line with no depth" \
    [dict get [::reviewdriver::status] written] 1
::review::reset

puts "a first-move blunder has no diagram to place"

# The diagram goes on the move before the error; the first move has no such
# move, so the absence of a D is not a full move - it must not be reported as a
# failed write.
::review::reset
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5]
set ::fakeLen 2
set ::fakeLoc 1
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeComments {}
set ::fakeNags {}
set ::events {}
set ::runProgress {}
checkEq "the first-move pass starts" [::reviewdriver::run $runcfg -plies {1}] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 0 cp 0 d2d4 e7e5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 800 cp 0 e7e5}
feedEvent InfoBestMove {}
pump
set st [::reviewdriver::status]
checkEq "the move is written" [dict get $st written] 1
checkEq "and not reported as a failed diagram" [dict get $st failed] 0
checkEq "the mark is on the first move" [nagsAt 1] "?? --+"
::review::reset

puts "a full move cannot take the mark, and the run still completes"

# AddNag has fixed capacity (MAX_NAGS 8) and sc_pos ignores its refusal. A move
# already carrying seven NAGs gets the comment but not every mark it promises.
# What could not be placed is a WARNING: the move and its comment are in the game,
# so the pass ends done and the status line is not "Review failed". A verdict the
# board refused, or a line the map cannot address, is still an error (see "a
# verdict the game refused is still a failure").
::review::reset
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeComments {}
set ::fakeNags {}
set ::events {}
set ::runProgress {}
dict set ::fakeNags 4 {D = +- +/- += =+ -/+ -+}
dict set ::fakeNags 3 {= +- +/- += =+ -/+ -+}
checkEq "the single-move pass starts" [::reviewdriver::run $runcfg -plies {4}] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -120 cp 0 e7e6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 800 cp 0 g8f6}
feedEvent InfoBestMove {}
pump
set st [::reviewdriver::status]
checkEq "a mark that did not fit does not fail the move" [dict get $st failed] 0
checkEq "and the move is still counted as written" [dict get $st written] 1
checkEq "no error is reported" [dict get $st errors] {}
check "the reason names the mark" \
    [expr {[string first {no room for the ?? mark} [warnText $st]] >= 0}]
check "and the diagram's own failure is kept too" \
    [expr {[string first {no room for the diagram mark} [warnText $st]] >= 0}]
check "the comment still landed" \
    [expr {[string first {[blunder]} [dict get $::fakeComments 4]] >= 0}]
::review::reset

puts "the assessment follows the band change over the game"

# A game that starts level, tips at move 3 (a quiet move), holds the band at
# move 4, returns to equal at move 5 and holds it at move 6. The assessment is
# written only where the band changes: += at ply 3 and = at ply 5, nowhere
# else. The quiet move carries the first one.
::review::reset
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6 f1b5 a7a6]
set ::fakeLen 6
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeComments {}
set ::fakeNags {}
set ::events {}
set ::runProgress {}
checkEq "the band-change pass starts" [::reviewdriver::run $runcfg] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 20 cp 0 d2d4}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -10 cp 0 c7c5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e7e5 g1f3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -55 cp 0 g1f3 b8c6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 55 cp 0 b8c6 g1f3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -5 cp 0 f1b5 a7a6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 5 cp 0 a7a6}
feedEvent InfoBestMove {}
pump
checkEq "the band-change pass wrote every move" \
    [dict get [::reviewdriver::status] written] 6
checkEq "no assessment while the band is equal" [nagsAt 1] ""
checkEq "nor on the second equal move" [nagsAt 2] ""
checkEq "the quiet move that tips the balance carries the first assessment" \
    [nagsAt 3] "+="
checkEq "no assessment on the move that holds the band" [nagsAt 4] ""
checkEq "a return to equal writes =" [nagsAt 5] "="
checkEq "and the band is not repeated after it" [nagsAt 6] ""
::review::reset

puts "Move Comment writes the assessment only when the band changed"

# One move is the same band-change rule with the position before it as the
# start: when the band is unchanged nothing is written on the move, and when it
# changes the after-move band is written.
::review::reset
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeComments {}
set ::fakeNags {}
set ::events {}
set ::runProgress {}
checkEq "a one-move pass starts" [::reviewdriver::run $runcfg -plies {4}] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 20 cp 0 e7e6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 10 cp 0 g8f6}
feedEvent InfoBestMove {}
pump
checkEq "a move whose band did not change writes no assessment" [nagsAt 4] ""
::review::reset
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeComments {}
set ::fakeNags {}
set ::events {}
set ::runProgress {}
checkEq "a one-move pass over a band change starts" \
    [::reviewdriver::run $runcfg -plies {4}] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 600 cp 0 e7e6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -100 cp 0 g8f6}
feedEvent InfoBestMove {}
pump
check "a band change on the move writes the after-move band (=+)" \
    [expr {[lsearch -exact [nagsAt 4] =+] >= 0}]
# With the blunder word switched off, the mark and the assessment are still
# written: the Labels tab boxes hide only the word.
::review::reset
::review::setValue write_blunder 0
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeComments {}
set ::fakeNags {}
set ::events {}
set ::runProgress {}
checkEq "a pass with the blunder word off starts" \
    [::reviewdriver::run $runcfg -plies {4}] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 600 cp 0 e7e6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -100 cp 0 g8f6}
feedEvent InfoBestMove {}
pump
check "the word is hidden but the move mark is still written" \
    [expr {[lsearch -exact [nagsAt 4] ??] >= 0}] 
check "and the assessment is still written" \
    [expr {[lsearch -exact [nagsAt 4] =+] >= 0}]
check "the comment carries the evaluation and no word" \
    [expr {[string first {[blunder]} [dict get $::fakeComments 4]] < 0 \
        && [string first {[%eval} [dict get $::fakeComments 4]] >= 0}] 
::review::reset

puts "a label word in the user's prose is not a verdict"

# Only a trailing [Label] (or [Label] [%eval ...]) is ours. Users write
# "[Blunder]" in prose too, and their marks must survive.
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 4
set ::fakeLevel 0
set ::fakeComments [dict create 4 {My [Blunder] note.}]
set ::fakeNags [dict create 4 "??" 3 "D"]
checkEq "the prose label is not read as a verdict" \
    [::review::labelOfComment {My [Blunder] note.}] ""
checkEq "so the mark stays" [nagsAt 4] "??"
checkEq "and the diagram stays" [nagsAt 3] "D"
checkEq "a trailing label is read" \
    [::review::labelOfComment {A fine move. [Blunder] [%eval +8.00]}] blunder
checkEq "a wrapped trailing label is read" \
    [::review::labelOfComment [verdict {A fine move. [Blunder] [%eval +8.00]}]] blunder
checkEq "a wrapped prose label is still not a verdict" \
    [::review::labelOfComment [verdict {My [Blunder] note.}]] ""
# The coach's phase heading is "[Opening phase]" now; a verdict followed by it
# is still the move's verdict.
checkEq "a verdict followed by a phase block is still read" \
    [::review::labelOfComment "A fine move. \[Blunder\]\n\n\[Opening phase\] moves 1-10 - accuracy W 90.0% B 80.0%."] blunder

puts "a refused variation still leaves a marked comment"

# writeMove writes the comment first and can then fail on a variation. The
# comment is in the game and must not be left promising a mark it did not get.
rename ::review::writeMove ::review::writeMoveSaved
proc ::review::writeMove {ply label eval_cp lines {engine ""} {base ""}} {
    sc_move ply $ply
    sc_pos setComment "\[$label\] \[%eval 0.00\]"
    return [list "the variation move d2d4 was rejected"]
}
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5]
set ::fakeLen 2
set ::fakeLoc 1
set ::fakeLevel 0
set ::fakeComments {}
set ::fakeNags {}
set ::events {}
set ::runProgress {}
checkEq "the single-move pass starts" [::reviewdriver::run $runcfg -plies {1}] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 0 cp 0 d2d4 e7e5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 800 cp 0 e7e5}
feedEvent InfoBestMove {}
pump
set st [::reviewdriver::status]
checkEq "the variation failure is reported" [dict get $st failed] 1
checkEq "the comment is marked all the same" [nagsAt 1] "?? --+"
check "and its comment is the verdict" \
    [expr {[string first {[blunder]} [dict get $::fakeComments 1]] >= 0}]
rename ::review::writeMove {}
rename ::review::writeMoveSaved ::review::writeMove
::review::reset

puts "a plan past a shortened game does not touch another move"

# sc_move answers OK even when the ply is past the end, leaving the board on the
# last move; clearing marks for that ply must not take them off that move.
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 3
set ::fakeLoc 3
set ::fakeLevel 0
set ::fakeComments [dict create 3 {[Blunder] [%eval +8.00]}]
set ::fakeNags [dict create 3 "??" 2 "D"]
checkEq "the comment on the last move is untouched" \
    [dict get $::fakeComments 3] {[Blunder] [%eval +8.00]}
checkEq "and its mark" [nagsAt 3] "??"
checkEq "and the diagram before it" [nagsAt 2] "D"

puts "the diagram switch"

# The mark is the label's, always; the diagram is a choice. With it off the
# blunder still says ??, and nothing lands on the move before.
::review::reset
::review::setValue diagram 0
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeComments {}
set ::fakeNags {}
set ::events {}
set ::runProgress {}
checkEq "the pass starts with diagrams off" [::reviewdriver::run $runcfg] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 20 cp 0 d2d4 d7d5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 40 cp 0 c7c5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 25 cp 0 e7e5 g1f3}
feedEvent InfoPV {3 20 22 900 300 0 0 120 10 cp 0 d7d5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 50 cp 0 d2d4}
feedEvent InfoPV {2 20 22 900 300 0 0 120 40 cp 0 b1c3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -120 cp 0 e7e6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 800 cp 0 g8f6}
feedEvent InfoBestMove {}
pump
checkEq "the blunder still carries its mark" [nagsAt 4] "?? +--"
set diag ""
catch { set diag [dict get $::fakeNags 3] }
checkEq "and no diagram or assessment was written" $diag ""
::review::reset

puts "the opening book is labelled, not judged"

# The window tells the pass where the book ends. Book moves are written [Book]
# with no [%eval] and no variation; the move that leaves the book is judged
# normally. The early book positions are not even searched.
::review::reset
::review::setValue var_lines 1
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVars {}
set ::fakeComments {}
set ::fakeNags {}
set ::events {}
set ::runProgress {}
checkEq "a pass with a book end starts" [::reviewdriver::run $runcfg -bookEnd 2] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
checkEq "the early book positions are not searched" \
    [lindex $::sent end] {send 20 Go {{position startpos moves e2e4} {{depth 18}}}}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 20 cp 0 d2d4 d7d5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 10 cp 0 c2c4}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -120 cp 0 e7e6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 800 cp 0 g8f6}
feedEvent InfoBestMove {}
pump
set st [::reviewdriver::status]
checkEq "every move was written" [dict get $st written] 4
checkEq "the two book moves are labelled as book" \
    [list [dict get $::fakeComments 1] [dict get $::fakeComments 2]] \
    [list [verdict {[book]}] [verdict {[book]}]]
check "and carry no evaluation" \
    [expr {[string first {[%eval} [dict get $::fakeComments 1]] < 0}]
check "the move that leaves the book is judged" \
    [regexp {\[(best|excellent|good|inaccuracy|mistake|blunder)\]} \
        [dict get $::fakeComments 3]]

puts "refusing to start"

set ::sent {}
checkEq "no engine is a refusal, not a silent choice" [::reviewdriver::run ""] \
    {no engine selected}
checkEq "and nothing was opened" $::sent {}
# ::enginecfg::save drops an option sitting at its default, so a preset that
# never overrode MultiPV carries no mpv key - that is not evidence the engine
# cannot do it. The pass asks for MultiPV on its own connection, and a one-line
# engine ignores the option and answers with one line.
checkEq "a preset that never set MultiPV still starts" \
    [::reviewdriver::run {Plain /usr/bin/plain {} {} 0 0 {} 1 {{Threads 2}}}] ""
check "and a connection was opened for it" [expr {[llength $::sent] > 0}]
::reviewdriver::cancel
pump
set ::sent {}
# The pass pins the protocol to uci, so an XBoard preset would never answer the
# handshake and the run would sit in `searching` until the user cancelled. The
# preset here advertises MultiPV on purpose: without the protocol check it would
# pass every other gate and open a connection nothing can answer.
checkEq "an XBoard preset that advertises MultiPV is refused, not left waiting" \
    [::reviewdriver::run {Phalanx /usr/bin/phalanx {} {} 0 0 {} 0 {{MultiPV 3}}}] \
    {the review needs a UCI engine}
checkEq "and nothing was opened for it either" $::sent {}
checkEq "a cloud preset is refused, not opened as a program" \
    [::reviewdriver::run {{Lichess Cloud} cloud://lichess {} . 0 0 {} 3 {}}] \
    {the review needs a local engine, not a cloud one}
checkEq "and nothing was opened for the cloud preset" $::sent {}

::review::reset
checkEq "the first of two passes starts" [::reviewdriver::run $runcfg] ""
# Give the running pass one position, so a second call that read the map before
# refusing would visibly rewrite its counts.
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoBestMove {}
checkEq "the running pass has searched a position" \
    [dict get [::reviewdriver::status] searched] 1
set ::fakeMainLine [list {position startpos moves} e2e4]
checkEq "a second pass over the same connection is refused" \
    [::reviewdriver::run $runcfg] {engine 20 is already running a pass}
checkEq "and the running pass keeps its state and counts" \
    [list [dict get [::reviewdriver::status] state] \
          [dict get [::reviewdriver::status] total] \
          [dict get [::reviewdriver::status] searched]] {searching 5 1}
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]

puts "a cancelled pass writes nothing"

feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoBestMove {}
set ::events {}
checkEq "cancelling the run stops it" [::reviewdriver::cancel] 1
checkEq "the pass is cancelled" [dict get [::reviewdriver::status] state] cancelled
checkEq "nothing is written" [writesSoFar] {}
checkEq "and the reader is left where the pass found them" \
    [list $::fakeLoc $::fakeLevel] {2 0}
pump

puts "an exact restore is the position, not the ply"

# cursorRestore compares the saved FEN, because a ply counter can land on a
# different position when the game changed during the asynchronous search.
set exact [dict create cursor [dict create loc 2 base 2 path {} fen {2/0}]]
checkEq "the same position is an exact restore" [::reviewdriver::restoreRun $exact] 1
set moved [dict create cursor [dict create loc 2 base 2 path {} fen {9/0}]]
checkEq "a different position at the same ply is not" [::reviewdriver::restoreRun $moved] 0

puts "\nthe engine window's hand-off to the driver (tcl/windows/engine.tcl)"

# The window's widgets cannot be exercised from tclsh, but who owns a run is not a
# widget: it is what happens when a second engine window presses Game Review while
# the first one's pass is still in flight. One pass exists at a time, so the
# refused press must leave the window that started it with its Cancel button and
# its status line. The file is loaded here on top of the fake board and the stub
# engine, with the widget commands it reaches for stubbed out. This is the last
# section in the file because those stubs are global.
set ::scidTclDir [file join $root tcl]
set ::scidShareDir [file join $root share]
set ::scidVersion test
set ::scidName Scid
set ::language english
set ::initialdir $root
set ::windowsOS 0
set ::macOS 0
set ::unixOS 1
set ::showGameInfo 0
# The status line's words, as a tclsh test has no language files: an untranslated
# key is what Scid itself shows, but a label with an argument needs its template.
array set ::EN {
    ReviewProgress {Reviewing position %s of %s}
    ReviewFailed   {Review failed: %s}
}
proc ::tr {key args} {
    if {![info exists ::EN($key)]} { return $key }
    if {[llength $args] == 0} { return $::EN($key) }
    return [eval [list format $::EN($key)] $args]
}
namespace eval ::utils {}
namespace eval ::utils::tooltip {}
proc ::utils::tooltip::Set {args} {}
proc button_image {args} { return "" }
proc addBindtagToTree {args} {}
proc collapseMenubuttons {args} {}
namespace eval ::win {}
proc ::win::add {args} {}
namespace eval ::pgn {}
proc ::pgn::Refresh {args} {}
namespace eval ::board {}
proc ::board::update {args} {}
proc ::board::setmarks {args} {}
namespace eval ::chart {}
proc ::chart::clear {args} {}
# Every widget is there: ::enginewin::reviewStart's first guard is that its button
# exists, and a harness that has no window should still reach the hand-off.
proc winfo {args} { return 1 }
proc unknown {args} { return "" }

source [file join $root tcl misc.tcl]
source [file join $root tcl tools review_ui.tcl]
if {[catch { source [file join $root tcl windows engine.tcl] } err]} {
    puts "LOAD ERROR: $err"
}

# Two engine windows on the same fake board, both analysing with the stub engine's
# preset. ::enginecfg::get reads ::engines(list), which an earlier section emptied.
set ::engines(list) [list \
    [list Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {} {}]]
set ::enginewin::engState(1) 1
set ::enginewin::engState(2) 1
set ::enginewin_lastengine(1) Stockfish
set ::enginewin_lastengine(2) Stockfish
set ::enginewin::reviewstatus(1) ""
set ::enginewin::reviewstatus(2) ""
set ::fakeLoc 2
set ::fakeLevel 0
set ::events {}

# The panel edits the live config, and ::engines(list) is written only when the
# frame is destroyed: a switch turned now has to be the one the next pass reads.
# The saved preset above says nothing about the pre-pass, so it resolves to on;
# the live config below turns it off.
set ::enginecfg::engConfig_1 \
    [list Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {{cloud_eval false}} {}]
checkEq "a switch changed in the panel is what the pass reads" \
    [dict get [::review::effective \
        [dict get [::enginewin::reviewRunState 1] engine]] cloud_eval] 0
# And the saved preset is the fallback when the window has no live config (it has
# not connected yet, or it is pointed at another engine).
unset -nocomplain ::enginecfg::engConfig_1
checkEq "without a live config the saved preset answers" \
    [dict get [::review::effective \
        [dict get [::enginewin::reviewRunState 1] engine]] cloud_eval] 1

checkEq "the first window's press starts the pass" \
    [::enginewin::reviewStart 1 [::enginewin::reviewRunState 1]] 1
checkEq "and the window owns it" $::enginewin::reviewowner 1
checkEq "so its Cancel is live" [::enginewin::reviewPass 1] searching
checkEq "and its status line is the driver's" \
    [regexp {^Reviewing position 0 of [0-9]+$} $::enginewin::reviewstatus(1)] 1

# The second window presses Game Review while that pass is still searching. The
# driver refuses it, and the refusal is the second window's business only.
checkEq "a second window's press starts nothing" \
    [::enginewin::reviewStart 2 [::enginewin::reviewRunState 2]] ""
checkEq "the second window is told why" \
    [regexp {already running a pass} $::enginewin::reviewstatus(2)] 1
checkEq "and a refused press of its button raises no error" \
    [catch {::enginewin::reviewGame 2}] 0
checkEq "the window that started the pass still owns it" $::enginewin::reviewowner 1
checkEq "so its Cancel is still live" [::enginewin::reviewPass 1] searching
checkEq "and the second window cannot cancel another window's pass" \
    [dict get [::reviewui::buttons [dict create game 4 engine $::enginecfg \
        move e2e4 pass [::enginewin::reviewPass 2]]] cancel] disabled

# The pass is still searching: its progress still reaches the window that owns it,
# and stopping it from there still stops it. One position of the five is searched.
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoBestMove {}
checkEq "the owning window's status line still follows the pass" \
    $::enginewin::reviewstatus(1) {Reviewing position 1 of 5}
checkEq "the refusing window's line is not overwritten by it" \
    [regexp {already running a pass} $::enginewin::reviewstatus(2)] 1
::enginewin::reviewCancel 1
checkEq "Cancel still stops the pass" [dict get [::reviewdriver::status] state] cancelled
checkEq "and nothing was written" [writesSoFar] {}
checkEq "the window is handed back" $::enginewin::reviewowner ""
pump

# A new game is a new board: the pass's saved cursor belongs to the game that
# is going away, and putting it back would move the new game to that ply.
set ::fakeLoc 2
set ::fakeLevel 0
checkEq "a second press starts a pass again" \
    [::enginewin::reviewStart 1 [::enginewin::reviewRunState 1]] 1
set ::fakeLoc 0
set ::fakeLen 4
::enginewin::reviewStopAll
checkEq "the new game stops the pass" [dict get [::reviewdriver::status] state] cancelled
checkEq "and the old cursor is not put back into it" $::fakeLoc 0
checkEq "and the window is handed back" $::enginewin::reviewowner ""
pump

# Game Review asks the first book where the opening ends; Move Comment names its
# move and is not skipped by the book.
namespace eval ::book {}
set ::book::lastBook1 testbook.bin
set ::scidBooksDir /books
checkEq "the window's book is the first one in the Book window" \
    [::enginewin::reviewBook] /books/testbook.bin
rename ::review::bookEnd ::review::bookEndSaved
set ::bookArgs {}
proc ::review::bookEnd {file args} { set ::bookArgs [list $file {*}$args] ; return 2 }
set reviewState [::enginewin::reviewRunState 1]
checkEq "Game Review asks the book where the opening ends" \
    [dict get $reviewState bookEnd] 2
checkEq "in its own slot, and asks for the whole line when all book" \
    [list [lindex $::bookArgs 1] [lindex $::bookArgs 2]] [list 5 1]
set call [::reviewui::runCall $reviewState]
set at [lsearch -exact [dict get $call args] -bookEnd]
checkEq "and tells the driver" [lindex [dict get $call args] [expr {$at + 1}]] 2
checkEq "Move Comment judges the move it names" \
    [dict get [::enginewin::reviewRunState 1 {2}] bookEnd] 0
rename ::review::bookEnd {}
rename ::review::bookEndSaved ::review::bookEnd
unset ::book::lastBook1
unset ::scidBooksDir

# A pass started outside a window (annotate mode calls the same driver) is not a
# window's to cancel: closing an engine window must not stop it.
checkEq "a script-started pass begins" [::reviewdriver::run $::runcfg] ""
::enginewin::reviewCancel 1
checkEq "closing a window does not cancel it" \
    [dict get [::reviewdriver::status] state] searching
::reviewdriver::cancel
pump

# The caller's completion hook: annotate mode chains one pass per game on it, so
# it has to fire exactly once per pass - when the pass finishes, and when it is
# cancelled. A cancelled pass that never called it would leave a batch waiting
# for a game that is never written.
puts "\nthe caller's completion hook"
set ::hookCalls {}
proc onRunDone {state} { lappend ::hookCalls [dict get $state state] }
set ::sent {}
set ::events {}
checkEq "a pass with a hook starts" \
    [::reviewdriver::run $::runcfg -plies {1} -done ::onRunDone] ""
feedEvent InfoConfig {}
feedEvent InfoPV {1 18 18 900 300 0 0 120 20 cp 0 e2e4 e7e5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 18 18 900 300 0 0 120 -20 cp 0 e7e5 g1f3}
feedEvent InfoBestMove {}
pump
checkEq "the hook fires once when the pass finishes" $::hookCalls {done}

set ::hookCalls {}
set ::sent {}
set ::events {}
set ::fakeLoc 2
checkEq "a second pass with a hook starts" \
    [::reviewdriver::run $::runcfg -plies {1} -done ::onRunDone] ""
feedEvent InfoConfig {}
::reviewdriver::cancel
pump
checkEq "and it fires once when the pass is cancelled" $::hookCalls cancelled

# A caller that gives no hook is unaffected: the driver does not invent one.
set ::sent {}
::reviewdriver::run $::runcfg -plies {1}
feedEvent InfoConfig {}
feedEvent InfoPV {1 18 18 900 300 0 0 120 20 cp 0 e2e4 e7e5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 18 18 900 300 0 0 120 -20 cp 0 e7e5 g1f3}
feedEvent InfoBestMove {}
pump
checkEq "a pass without a hook still finishes" \
    [dict get [::reviewdriver::status] state] done

# ── the coach: prose is the last layer, and the run is not over until it lands ──
#
# A full review writes the labels, the report and the marks, and only then asks
# the model for prose. The pass stays open - and the game is already written -
# while the answers arrive, so a Cancel during that wait still ends the run.
puts "\nthe coach runs after the write, and holds the run open"

namespace eval ::reviewcoach {}
namespace eval ::reviewprose {}
# The progress job the pane draws from, so the live view a pass hands the coach
# can be followed all the way onto it.
source [file join $root tcl tools review_progress.tcl]
set ::coachStarts {}
set ::coachClears {}
set ::proseCancels 0
proc ::reviewcoach::start {p results cb {onProgress ""} {onText ""}} {
    lappend ::coachStarts [dict create p $p cb $cb onProgress $onProgress onText $onText]
    return 1
}
proc ::reviewcoach::clear {p results} { lappend ::coachClears [dict get $p token] }
proc ::reviewprose::cancel {} {
    incr ::proseCancels
    # The real queue finishes its job and calls the coach's callback, which is
    # what closes the run: a cancelled queue still reports what it kept.
    if {[llength $::coachStarts]} {
        {*}[dict get [lindex $::coachStarts end] cb]
    }
}
proc ::reviewprose::status {} { return [dict create active 1 done 0 total 0 cancelled 0] }

proc feedFullReview {} {
    feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
    feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
    feedEvent InfoPV {2 20 22 900 300 0 0 120 20 cp 0 d2d4 d7d5}
    feedEvent InfoBestMove {}
    feedEvent InfoPV {1 20 22 900 300 0 0 120 40 cp 0 c7c5}
    feedEvent InfoPV {2 20 22 900 300 0 0 120 25 cp 0 e7e5 g1f3}
    feedEvent InfoPV {3 20 22 900 300 0 0 120 10 cp 0 d7d5}
    feedEvent InfoBestMove {}
    feedEvent InfoPV {1 20 22 900 300 0 0 120 50 cp 0 d2d4}
    feedEvent InfoPV {2 20 22 900 300 0 0 120 40 cp 0 b1c3}
    feedEvent InfoBestMove {}
    feedEvent InfoPV {1 20 22 900 300 0 0 120 -120 cp 0 e7e6}
    feedEvent InfoBestMove {}
    feedEvent InfoPV {1 20 22 900 300 0 0 120 800 cp 0 g8f6}
    feedEvent InfoBestMove {}
    pump
}

::review::reset
::review::setValue coach 1
set ::sent {}
set ::events {}
set ::fakeComments {}
set ::fakeNags {}
set ::fakeVars {}
set ::fakeLoc 0
set ::hookCalls {}
checkEq "a full review with the coach on starts" \
    [::reviewdriver::run $::runcfg -done ::onRunDone \
        -header [dict create source review engine {Stockfish Deep} origin {enginewin 1}]] ""
feedFullReview
checkEq "the labels were written before the model was asked" \
    [dict get [::reviewdriver::status] written] 4
checkEq "the coach was started once" [llength $::coachStarts] 1
checkEq "the previous run's prose is taken off before the writer" \
    [llength $::coachClears] 1
checkEq "the pass is not over while the model is writing" \
    [dict get [::reviewdriver::status] state] writing
checkEq "and the caller's hook has not fired" $::hookCalls {}
set entry [lindex $::coachStarts 0]
checkEq "the coach is told how far it has got, in the caller's vocabulary" \
    [dict get $entry onProgress] ::reviewdriver::proseProgress
::reviewdriver::proseProgress 3 7
checkEq "the status line counts the answers" \
    [list [dict get [::reviewdriver::status] coachDone] \
          [dict get [::reviewdriver::status] coachTotal]] {3 7}

# The live reply: the driver hands the coach a view command bound to this pass,
# and what the transport reports through it lands on the progress job the pane
# draws from - only while this pass is the one open.
set passToken [dict get $entry p token]
set liveCmd [dict get $entry onText]
check "the coach is handed a live view bound to this pass" \
    [expr {[lindex $liveCmd 0] eq "::reviewdriver::proseLive" \
        && [lindex $liveCmd 1] eq $passToken}]
{*}$liveCmd ""
checkEq "an opening request marks the pane's view live" \
    [dict get [::reviewprogress::job] coachLive] 1
{*}$liveCmd "The knight "
checkEq "a partial answer reaches the pane's job" \
    [dict get [::reviewprogress::job] coachText] "The knight "
::reviewdriver::proseLive anotherPass "a chunk for a pass that is over"
checkEq "a chunk for another pass is ignored" \
    [dict get [::reviewprogress::job] coachText] "The knight "
::reviewdriver::proseProgress 3 7
checkEq "a question advancing clears the finished text" \
    [dict get [::reviewprogress::job] coachText] ""
# The answers have landed: now, and only now, does the run end.
{*}[dict get $entry cb]
pump
checkEq "the run ends when the prose lands" \
    [dict get [::reviewdriver::status] state] done
checkEq "and the hook fires, once" $::hookCalls done

puts "\na run with the coach off does not wait for prose"
::review::setValue coach 0
set ::coachStarts {}
set ::coachClears {}
set ::hookCalls {}
checkEq "the review starts" [::reviewdriver::run $::runcfg -done ::onRunDone] ""
feedFullReview
checkEq "no coach was asked" [llength $::coachStarts] 0
checkEq "but the previous prose is still taken off" [llength $::coachClears] 1
checkEq "the run is over at once" [dict get [::reviewdriver::status] state] done
checkEq "and the hook still fired" $::hookCalls done

puts "\nthe annotate path turns the coach off explicitly"
# Annotate ships tier 1 without AI prose. Even with the Game Review coach
# setting on, the pass must not queue a model request or wait for it.
::review::setValue coach 1
set ::coachStarts {}
set ::coachClears {}
set ::hookCalls {}
set ::fakeLoc 0
checkEq "a pass with -coach 0 starts" \
    [::reviewdriver::run $::runcfg -coach 0 -done ::onRunDone] ""
feedFullReview
checkEq "the setting really is on" [::review::get coach] 1
checkEq "no coach was asked" [llength $::coachStarts] 0
checkEq "but the previous prose is still taken off" [llength $::coachClears] 1
checkEq "the run is over at once" [dict get [::reviewdriver::status] state] done
checkEq "and the hook fired" $::hookCalls done

puts "\nan annotate pass leaves the coach's blocks alone"
# An annotate pass has its own writer, so it is not the Game Review that owns
# the coach blocks: with -coach 0 it must neither ask the model nor strip the
# prose a previous review wrote.
::review::setValue coach 1
set ::coachStarts {}
set ::coachClears {}
set ::hookCalls {}
set ::fakeLoc 0
proc ::annotateWriter {p results} { return [dict create written 0 failed 0 errors {}] }
checkEq "a custom-writer pass starts" \
    [::reviewdriver::run $::runcfg -coach 0 -writer ::annotateWriter] ""
feedFullReview
checkEq "no coach was asked" [llength $::coachStarts] 0
checkEq "and the coach's prose was not taken off" [llength $::coachClears] 0
checkEq "the pass is over" [dict get [::reviewdriver::status] state] done

puts "\na single-move pass never runs the coach"
::review::setValue coach 1
set ::coachStarts {}
set ::coachClears {}
set ::fakeLoc 2
checkEq "Move Comment starts" [::reviewdriver::run $::runcfg -plies {1}] ""
feedEvent InfoConfig {}
feedEvent InfoPV {1 18 18 900 300 0 0 120 20 cp 0 e2e4 e7e5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 18 18 900 300 0 0 120 -20 cp 0 e7e5 g1f3}
feedEvent InfoBestMove {}
pump
checkEq "one move is not a review the coach writes for" [llength $::coachStarts] 0
# And it is not a full review, so it must not take the prose off either.
checkEq "and nothing is cleared" [llength $::coachClears] 0
checkEq "the pass finished" [dict get [::reviewdriver::status] state] done

puts "\na coach that cannot start does not hold the run open"
::review::setValue coach 1
set ::fakeLoc 0
proc ::reviewcoach::start {p results cb {onProgress ""} {onText ""}} { return 0 }
checkEq "the review starts" [::reviewdriver::run $::runcfg -done ::onRunDone] ""
set ::hookCalls {}
feedFullReview
checkEq "with no provider the run is simply over" \
    [dict get [::reviewdriver::status] state] done
checkEq "and the review still completed" [dict get [::reviewdriver::status] written] 4

puts "\nCancel while the model is writing ends the run and keeps the prose"
set ::proseCancels 0
set ::hookCalls {}
proc ::reviewcoach::start {p results cb {onProgress ""} {onText ""}} {
    lappend ::coachStarts [dict create p $p cb $cb onProgress $onProgress onText $onText]
    return 1
}
# What the real chain does on a cancel: ::reviewprose::cancel finishes the job and
# ::reviewcoach::finish passes the queue's `cancelled` on to the driver's callback.
proc ::reviewprose::cancel {} {
    incr ::proseCancels
    if {[llength $::coachStarts]} {
        {*}[dict get [lindex $::coachStarts end] cb] 1
    }
}
checkEq "the review starts" [::reviewdriver::run $::runcfg -done ::onRunDone] ""
feedFullReview
checkEq "the pass is open" [dict get [::reviewdriver::status] state] writing
checkEq "Cancel reports that it cancelled something" [::reviewdriver::cancel] 1
pump
checkEq "the queue is dropped" $::proseCancels 1
checkEq "the run is over" [dict get [::reviewdriver::status] state] cancelled
checkEq "and it says it was cancelled, not that it finished" $::hookCalls cancelled

puts "\na reply that arrives after the cancel does not reopen the run"

# The kill is best-effort, so the transport can still deliver the answer it was
# waiting for - after the run closed as cancelled. A second delivery of the same
# completion must change nothing: the pass is gone, the hook has already fired,
# and no state a caller reads may flip back to done.
set ::lateCb [dict get [lindex $::coachStarts end] cb]
set raised [catch { {*}$::lateCb 0 } why]
check "the late completion raises nothing" [expr {$raised == 0}]
pump
checkEq "the run stays cancelled" [dict get [::reviewdriver::status] state] cancelled
checkEq "and the hook does not fire again" $::hookCalls cancelled
checkEq "a stale completion cannot close a run that is not there" \
    [::reviewdriver::proseActive [dict get [lindex $::coachStarts end] p token]] 0
::review::setValue coach 0
::review::reset

puts "\nthe whole-game request keeps the run open"

# The coach has two shapes, and the batch is not the queue: proseActive has to see
# it, or Cancel finds no prose job, closes the run, and the answer lands in a game
# the reader stopped. The queue's own status is stubbed false here, so what keeps
# the run open is the batch and nothing else.
# This harness stubs the coach, so the command it asks about is stubbed too.
proc ::reviewcoach::batchActive {} { return 1 }
set ::reviewdriver::proseJob [dict create token batchtok p {}]
check "a batch is a run in flight" [::reviewdriver::proseActive batchtok]
rename ::reviewcoach::batchActive ""
set ::reviewdriver::proseJob {}

puts "\nthe engine name on an exported variation"

checkEq "the comment goes after the variation's first move" \
    [::enginewin::markEngineLine {1.e4 e5 2.Nf3} {Stockfish 16}] \
    {1.e4 {Stockfish 16} e5 2.Nf3}
checkEq "a Black first move keeps its ellipsis" \
    [::enginewin::markEngineLine {12...e5 13.Nf3} {Stockfish 16}] \
    {12...e5 {Stockfish 16} 13.Nf3}
checkEq "a spaced move number keeps the number with its move" \
    [::enginewin::markEngineLine {1. e4 e5} {Stockfish 16}] \
    {1. e4 {Stockfish 16} e5}
checkEq "an unnamed engine leaves the line alone" \
    [::enginewin::markEngineLine {1.e4 e5} {}] {1.e4 e5}
checkEq "a brace in the name cannot end the comment early" \
    [::enginewin::markEngineLine {1.e4 e5} {Stockfish {16}}] \
    {1.e4 {Stockfish (16)} e5}

puts "\nthe Annotator tag"

namespace eval ::auto_comment {}
proc ::auto_comment::activeModelLabel {} { return "Google Gemini gemini-3.6-flash" }
checkEq "a whole-game review records the engine and the model" \
    [::review::annotatorRecord Stockfish 1] \
    {Stockfish; Google Gemini gemini-3.6-flash}
checkEq "coach off records the engine alone" \
    [::review::annotatorRecord Stockfish 0] Stockfish
# The limits the pass ran with are part of the record: a second run can only
# trust the evaluations already in the game if it can tell that the game was
# measured by this engine at this depth and this ceiling.
checkEq "a pass's depth is recorded" \
    [::review::annotatorRecord Stockfish 0 {depth 22}] {Stockfish (depth 22)}
checkEq "a time ceiling is recorded with it, in the unit the settings use" \
    [::review::annotatorRecord Stockfish 0 {depth 22 movetime 5000}] \
    {Stockfish (depth 22 · movetime 5000 ms)}
checkEq "no ceiling is no ceiling, not a ceiling of zero" \
    [::review::annotatorRecord Stockfish 0 {depth 22 movetime ""}] \
    {Stockfish (depth 22)}
checkEq "a ceiling without a depth still records the ceiling" \
    [::review::annotatorRecord Stockfish 0 {depth "" movetime 1500}] \
    {Stockfish (movetime 1500 ms)}
checkEq "no limits at all leaves the parenthesis off" \
    [::review::annotatorRecord Stockfish 0 {}] Stockfish
checkEq "and the model follows the limits, after the separator" \
    [::review::annotatorRecord Stockfish 1 {depth 22}] \
    {Stockfish (depth 22); Google Gemini gemini-3.6-flash}

# One engine is one annotator whatever limits it ran at: the name is what the
# tag keys on, so a record at another depth replaces the entry rather than
# adding a second annotator that is the same annotator.
checkEq "the name of a plain record is the whole text" \
    [::review::annotatorName {Stockfish 16}] {Stockfish 16}
checkEq "the limits are not part of the name" \
    [::review::annotatorName {Stockfish 16 (depth 22 · movetime 5000 ms)}] \
    {Stockfish 16}
checkEq "and neither is the model" \
    [::review::annotatorName {Stockfish 16 (depth 22); Google Gemini g}] \
    {Stockfish 16}
# A preset may carry parentheses of its own: only the record's own limits suffix
# comes off, or "Stockfish 16 (NNUE)" and "Stockfish 16 (Pure)" are one annotator.
checkEq "a preset's own parentheses stay in its name" \
    [::review::annotatorName {Stockfish 16 (NNUE)}] {Stockfish 16 (NNUE)}
# annotatorRecord writes a time cap alone as "(movetime N ms)": that is limits too.
checkEq "a movetime-only suffix is not part of the name" \
    [::review::annotatorName {Stockfish 16 (movetime 1500 ms)}] {Stockfish 16}

set ::fakeExtra {Annotator "Stockfish 16 (depth 18)"}
::review::appendAnnotator {Stockfish 16 (depth 22)}
checkEq "the same engine at a new depth replaces its entry" \
    [string trim $::fakeExtra] {Annotator "Stockfish 16 (depth 22)"}

set ::fakeExtra ""
checkEq "the first review creates the tag" \
    [::review::appendAnnotator {Stockfish 16}] 1
checkEq "with the engine's name" [string trim $::fakeExtra] \
    {Annotator "Stockfish 16"}
checkEq "a second review with the same engine does not duplicate it" \
    [::review::appendAnnotator {Stockfish 16}] 1
checkEq "still one entry" [regexp -all Stockfish $::fakeExtra] 1
checkEq "a different record is appended" \
    [::review::appendAnnotator {Gemini gemini-3.6-flash}] 1
checkEq "and the tag keeps both, comma separated" [string trim $::fakeExtra] \
    {Annotator "Stockfish 16, Gemini gemini-3.6-flash"}
# A review that toggles coach prose must update the engine's entry, not append
# a second copy of the engine.
set ::fakeExtra {Annotator "John, Stockfish 16"}
::review::appendAnnotator {Stockfish 16; Gemini gemini-3.6-flash}
checkEq "a changed record replaces the same engine's entry" \
    [string trim $::fakeExtra] \
    {Annotator "John, Stockfish 16; Gemini gemini-3.6-flash"}
# A quote used to make the entry a non-pair, which the tag setter drops and
# which would have taken the rest of the Annotator value with it.
set ::fakeExtra ""
::review::appendAnnotator {Stockfish "fast"}
checkEq "a quote in the record still leaves a pair" \
    [llength [lindex $::fakeExtraList 0]] 2
checkEq "and stores a quote as an apostrophe the PGN header can carry" \
    [lindex [lindex $::fakeExtraList 0] 1] {Stockfish 'fast'}
# The engine comparison is exact: a preset called "Stockfish 1" is not the
# already-recorded "Stockfish 16".
set ::fakeExtra {Annotator "Stockfish 16"}
::review::appendAnnotator {Stockfish 1}
checkEq "a shorter engine name is a different record" \
    [string trim $::fakeExtra] {Annotator "Stockfish 16, Stockfish 1"}

puts "\nplay from here"

check "a move appended to the position is the reader's move" \
    [::enginewin::playSuccessor {position startpos moves e2e4} \
        {position startpos moves e2e4 e7e5}]
check "navigating back is not a move" \
    [expr {![::enginewin::playSuccessor \
        {position startpos moves e2e4 e7e5} {position startpos moves e2e4}]}]
check "a comment change leaves the position unchanged" \
    [expr {![::enginewin::playSuccessor \
        {position startpos moves e2e4} {position startpos moves e2e4}]}]
checkEq "a sub-millisecond limit becomes one millisecond" \
    [::enginewin::playTimeMs 0.0004] 1
checkEq "zero seconds is still no time limit" [::enginewin::playTimeMs 0] 0
checkEq "a depth-only entry is accepted with a blank time" \
    [::enginewin::playLimitsFromInput "" 1] {0 1}
checkEq "a time-only entry is accepted with a blank depth" \
    [::enginewin::playLimitsFromInput 4 ""] {4000 0}
checkEq "both blank is no limit" [::enginewin::playLimitsFromInput "" ""] ""
checkEq "both zero is no limit" [::enginewin::playLimitsFromInput 0 0] ""
checkEq "a malformed depth is refused" [::enginewin::playLimitsFromInput 4 nope] ""
set ::enginewin::depth(1) 66
set ::enginewin::movetime(1) 310000
set ::enginewin::playOn(1) 1
set ::enginewin::playLimits(1) [dict create time 4000 depth 1]
checkEq "a play search uses the dialog limits, not the analysis toolbar" \
    [::enginewin::playSearchLimits 1] {depth 1 movetime 4000}
set ::enginewin::playOn(1) 0
checkEq "and the toolbar limits return when play is off" \
    [::enginewin::playSearchLimits 1] {depth 66 movetime 310000}
set ::enginewin::playOn(1) 1
set ::enginewin::playLimits(1) [dict create time 4000 depth 0]
checkEq "a zero depth is no depth limit, not go depth 0" \
    [::enginewin::playSearchLimits 1] {depth {} movetime 4000}
set ::enginewin::playLimits(1) [dict create time 0 depth 1]
checkEq "a zero time is no movetime limit, not go movetime 0" \
    [::enginewin::playSearchLimits 1] {depth 1 movetime {}}
check "the time limit can fire first" \
    [::enginewin::playLimitReached 5000 20 5 5000]
check "the depth limit can fire first" \
    [::enginewin::playLimitReached 5000 20 20 100]
check "neither limit reached yet" \
    [expr {![::enginewin::playLimitReached 5000 20 5 100]}]

# The state machine, without a window: a user move arms it, a PV for the same
# position plays the best move when the depth limit is reached.
set ::playedMove ""
proc ::addMoveUCI {move {animate ""}} { set ::playedMove $move ; return 1 }
set ::enginewin::engState(1) follow.run
set ::enginewin::playOn(1) 1
set ::enginewin::playOwn(1) 0
set ::enginewin::playLimits(1) [dict create time 0 depth 1]
set ::enginewin::playPos(1) {position startpos moves e2e4}
set ::enginewin::m_(position,1) {position startpos moves e2e4 e7e5}
set ::enginewin::pv_(pos,1) {position startpos moves e2e4 e7e5}
catch { unset ::finishgame::active }
set ::enginewin::reviewowner ""
::enginewin::playPosition 1 {position startpos moves e2e4 e7e5} -pgn
check "a user move arms the engine's reply" $::enginewin::playArmed(1)
::enginewin::playInfo 1 1 {e7e5 g1f3}
# The move is written from an idle callback, not inside the engine message.
::enginewin::playFire 1
checkEq "the first limit that fires plays the engine's move" $::playedMove e7e5
check "and disarms the reply" [expr {!$::enginewin::playArmed(1)}]

# The engine window's own depth cap may stop the search before the requested
# depth. Its best move is still the answer; the mode must not wait forever.
set ::playedMove ""
set ::enginewin::playOn(1) 1
set ::enginewin::playArmed(1) 1
set ::enginewin::playOwn(1) 0
set ::enginewin::playBest(1) e7e5
set ::enginewin::playSeenDepth(1) 8
set ::enginewin::playLimits(1) [dict create time 0 depth 20]
set ::enginewin::playPos(1) {position startpos moves e2e4 e7e5}
set ::enginewin::m_(position,1) {position startpos moves e2e4 e7e5}
set ::enginewin::engState(1) follow.done
::enginewin::playDone 1
::enginewin::playFire 1
checkEq "an engine that finishes below the requested depth still answers" \
    $::playedMove e7e5
::enginewin::playStop 1

puts "\na move that arrives full keeps its verdict, and reports what did not fit"

# The reported bug, end to end. A move reaches the review already carrying seven
# usable NAGs - none of them an assessment - so the assessment the verdict wants
# has nowhere to go: MAX_NAGS is 8 and Game::AddNag refuses once nagCount + 1 >=
# MAX_NAGS (src/game.cpp), and sc_pos ignores the refusal. v5.1.4.80 answered
# "Review failed: ply 23: no room for the = assessment" although the comment, its
# [%eval] and the variation were all in the game. The move's write is a partial
# one, and the part that did not land is a warning: the run is done, the warning
# names the symbol, and the status line says nothing rather than "Review failed".
#
# The scores are chosen so the verdict is a miss whose resulting position is
# level: 500 for Black before the move, 0 after, so [%eval] is 0.00 and the
# assessment is "=" - the exact symbol in the report. The release line's verdict
# path calls that shape a miss rather than a blunder (a move from a big advantage
# to an equal position gave up the win), and writes it as [miss].
::review::reset
# tclsh has no language file, and ::tr answers an unknown key with the key
# itself: without this the verdict is written as [MoveLabelMiss] and does not
# read back as the word a reader sees.
set ::EN(MoveLabelMiss) miss
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeNums {}
set ::fakeExit {}
set ::fakeVarAt ""
set ::fakeVarFirst ""
set ::fakeComments {}
set ::fakeVars {}
set ::events {}
set ::sent {}
set ::fakeNags [dict create 4 {?! ? ?? D N RR B}]
checkEq "the whole-game pass starts" [::reviewdriver::run $runcfg] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 20 cp 0 e7e5 g1f3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 550 cp 0 g1f3 b8c6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 500 cp 0 g8f6}
feedEvent InfoPV {2 20 22 900 300 0 0 120 -400 cp 0 b8c6 e7e6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 0 cp 0 g1f3}
feedEvent InfoBestMove {}
pump
set st [::reviewdriver::status]
checkEq "the run finishes" [dict get $st state] done
checkEq "with no failed move" [dict get $st failed] 0
checkEq "and every move of the line written" [dict get $st written] 4
checkEq "nothing is an error" [dict get $st errors] {}
check "the assessment that did not fit is a warning" \
    [expr {[string first {ply 4: no room for the = assessment} [warnText $st]] >= 0}]
check "and the warning does not call it a failure" \
    [expr {[string first "failed" [warnText $st]] < 0}]
# The three things that were written, on the move itself: the verdict word, its
# [%eval], and the variation the blunder justifies.
set c4 ""
catch { set c4 [dict get $::fakeComments 4] }
check "the verdict comment is in the game" \
    [expr {[string first {[miss]} $c4] >= 0}]
check "with the [%eval] the warning's score came from" \
    [expr {[regexp {\[%eval [+-]?0\.00\]} $c4] == 1}]
checkEq "and one variation was inserted" [dict size $::fakeVars] 1
check "which is the engine's alternative, not the move played" \
    [expr {[string first g8f6 [dict values $::fakeVars]] >= 0}]
checkEq "the seven marks the move arrived with are untouched" [llength [nagsAt 4]] 7
checkEq "and the assessment really was not placed" [lsearch -exact [nagsAt 4] =] -1
checkEq "the status line says nothing, not that the review failed" \
    [::reviewui::statusText $st] ""
::review::reset

puts "\none free slot on the move before a blunder keeps the diagram, not the assessment"

# The diagram is written on the move BEFORE the verdict (::review::setDiagram
# addresses ply - 1) and the assessment on the verdict move itself. A
# mistake/blunder with diagrams on has two marks to place, and when the
# predecessor has exactly one slot left - MAX_NAGS is 8 with a NUL sentinel, so
# seven fill it and six marks leave one - the diagram is the mark that must
# survive: it is what a reader follows to the mistake, while the assessment can
# be read back from the [%eval] the verdict comment carries. The assessment is
# left out, and the omission is a warning rather than a failed move.
proc slotBoard {nags} {
    set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
    set ::fakeLen 4
    set ::fakeLoc 2
    set ::fakeLevel 0
    set ::fakeNums {}
    set ::fakeExit {}
    set ::fakeVars {}
    set ::fakeVarAt ""
    set ::fakeVarFirst ""
    set ::fakeComments {}
    set ::events {}
    set ::runProgress {}
    set ::fakeNags [dict create]
    if {[llength $nags]} { dict set ::fakeNags 3 $nags }
}

# The two engine answers a single move needs: the position before it (best line
# +100 for Black, the move played scored -400 at the root - which the label no
# longer reads, because the root's own score of the move is a different search
# from the one the comment prints) and the position after it (White +600, so
# Black's own figure is -600 and the move is a blunder on the printed pair). A
# bigger advantage before the move would make it a miss, which carries no
# diagram; the assessment is the score's own mark, +--.
proc slotFeed {} {
    feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
    feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 e7e6}
    feedEvent InfoPV {2 20 22 900 300 0 0 120 -400 cp 0 b8c6}
    feedEvent InfoBestMove {}
    feedEvent InfoPV {1 20 22 900 300 0 0 120 600 cp 0 g1f3}
    feedEvent InfoBestMove {}
    pump
}

::review::reset
set ::EN(MoveLabelBlunder) blunder
slotBoard {! !? ? !! ?? N}
checkEq "the one-slot pass starts" [::reviewdriver::run $runcfg -plies {4}] ""
slotFeed
set st [::reviewdriver::status]
checkEq "the one-slot run finishes" [dict get $st state] done
checkEq "and its move is written" [dict get $st written] 1
checkEq "with nothing failed" [dict get $st failed] 0
checkEq "no error is reported" [dict get $st errors] {}
check "the diagram kept the predecessor's last slot" \
    [expr {[lsearch -exact [nagsAt 3] D] >= 0}]
checkEq "the six marks it arrived with are untouched" [llength [nagsAt 3]] 7
checkEq "and the assessment gave the slot up" [lsearch -exact [nagsAt 4] +--] -1
check "the omission is a warning for the ply" \
    [expr {[regexp {ply 4:.*(diagram|assessment|[Ll]eft out)} [warnText $st]] == 1}]
check "and not the old assessment-full warning" \
    [expr {[string first {no room for the +-- assessment} [warnText $st]] < 0}]
checkEq "the status line does not say the review failed" \
    [::reviewui::statusText $st] ""

# The ordering guard: the reverse - the assessment written while the diagram is
# refused - must never pass, so state it as an implication rather than as two
# independent strings. In the one-slot case the assessment is the one that goes
# without, and the diagram is there.
set dKept [expr {[lsearch -exact [nagsAt 3] D] >= 0}]
set assessKept [expr {[lsearch -exact [nagsAt 4] +--] >= 0}]
check "the diagram is present whenever the assessment is" \
    [expr {!$assessKept || $dKept}]
checkEq "which in the one-slot case means the diagram and no assessment" \
    [list $dKept $assessKept] [list 1 0]

puts "\ntwo free slots on the move before a blunder keep both marks"

# The normal case, untouched: with five marks on the predecessor there is room
# for the diagram and for the assessment, so both are written and the pass has
# nothing to warn about.
::review::reset
set ::EN(MoveLabelBlunder) blunder
slotBoard {! !? ? !! ??}
checkEq "the two-slot pass starts" [::reviewdriver::run $runcfg -plies {4}] ""
slotFeed
set st [::reviewdriver::status]
checkEq "the two-slot run finishes" [dict get $st state] done
checkEq "its move is written" [dict get $st written] 1
checkEq "with nothing failed" [dict get $st failed] 0
check "the diagram is on the move before" \
    [expr {[lsearch -exact [nagsAt 3] D] >= 0}]
check "and the assessment is on the verdict move" \
    [expr {[lsearch -exact [nagsAt 4] +--] >= 0}]
checkEq "with nothing left out" [warnText $st] ""
::review::reset

puts "\na verdict the game refused is still a failure"

# The warning rule is about marks. A verdict the board would not take is not a
# "no room for the" mark miss: it fails the move, it is reported as an error, and
# the status line carries it - the half of the rule that keeps a real failure
# from being swallowed.
::review::reset
set ::fakeMainLine [list {position startpos moves} e2e4 e7e5 g1f3 b8c6]
set ::fakeLen 4
set ::fakeLoc 2
set ::fakeLevel 0
set ::fakeComments {}
set ::fakeVars {}
set ::fakeNags {}
set ::events {}
rename ::review::writeMove ::review::writeMoveRefused
proc ::review::writeMove {ply label eval_cp lines {engine ""} {base ""}} {
    # Only the blunder is refused: the other moves are written for real, so the
    # count says one failure and not four.
    if {$ply == 4} { return "ply 4: the verdict was refused by the board" }
    return [::review::writeMoveRefused $ply $label $eval_cp $lines $engine]
}
checkEq "the pass starts" [::reviewdriver::run $runcfg] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 20 cp 0 e7e5 g1f3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 550 cp 0 g1f3 b8c6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 500 cp 0 g8f6}
feedEvent InfoPV {2 20 22 900 300 0 0 120 -400 cp 0 b8c6 e7e6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 0 cp 0 g1f3}
feedEvent InfoBestMove {}
pump
set st [::reviewdriver::status]
checkEq "a refused verdict still fails its move" [dict get $st failed] 1
checkEq "and the move is not counted as written" [dict get $st written] 3
checkEq "the refusal is an error, in the board's own words" [dict get $st errors] \
    [list {ply 4: the verdict was refused by the board}]
checkEq "and it is not filed as a warning" [warnText $st] ""
checkEq "so the status line says the review failed" \
    [::reviewui::statusText $st] \
    {Review failed: ply 4: the verdict was refused by the board}
rename ::review::writeMove {}
rename ::review::writeMoveRefused ::review::writeMove
::review::reset

puts "\nthe line a variation pass reviews (::reviewdriver::run -line, writeLine)"

# ── the tree board ──────────────────────────────────────────────────────────
#
# The board stubbed above counts plies: every node is on one line. A line map is
# addressed by ROUTE - the main-line prefix to the branch, then the variation
# number entered at each level - and keyed by line-local index, so this section
# swaps in the node tree ::review::currentLineMap and ::review::writeNode were
# written against, the same stub tests/tcl/game_review.tcl keeps beside its own
# checks. It replaces the flat stub globally, which is why it is last.
set ::fakeNodes [dict create]
set ::fakeNextId 0
set ::fakeCur 0
set ::calls {}
set ::listAt {}

proc fakeNew {} {
    incr ::fakeNextId
    set id $::fakeNextId
    dict set ::fakeNodes $id [dict create uci "" san "" comment "" nags {} \
        prev "" next "" vars {} ply 0]
    return $id
}
proc fakeGet {id key} {
    if {![dict exists $::fakeNodes $id]} { return "" }
    return [dict get [dict get $::fakeNodes $id] $key]
}
proc fakeSet {id key value} {
    set n [dict get $::fakeNodes $id]
    dict set n $key $value
    dict set ::fakeNodes $id $n
}
proc fakeBoard {moves} {
    set ::fakeNodes [dict create]
    set ::fakeNextId 0
    dict set ::fakeNodes 0 [dict create uci "" san "" comment "" nags {} \
        prev "" next "" vars {} ply 0]
    set prev 0
    foreach m $moves {
        set id [fakeNew]
        fakeSet $id uci $m
        fakeSet $id san "SAN_$m"
        fakeSet $id prev $prev
        fakeSet $id ply [expr {[fakeGet $prev ply] + 1}]
        fakeSet $prev next $id
        set prev $id
    }
    set ::fakeCur $prev
    set ::calls {}
    set ::listAt {}
    set ::fakeGone {}
    return $prev
}
# The main-line node at `ply` (0 is the root), or the last one before it.
proc fakeAtPly {ply} {
    set id 0
    for {set i 0} {$i < $ply} {incr i} {
        set nxt [fakeGet $id next]
        if {$nxt eq ""} { break }
        set id $nxt
    }
    return $id
}
# A variation branching from the position after node `branch`, inserted at
# `index` among its siblings ("" appends). Returns its nodes, first move first.
proc fakeVariation {branch moves {index ""}} {
    set ids {}
    set prev $branch
    foreach m $moves {
        set id [fakeNew]
        fakeSet $id uci $m
        fakeSet $id san "SAN_$m"
        fakeSet $id prev $prev
        fakeSet $id ply [expr {[fakeGet $prev ply] + 1}]
        if {$prev ne $branch} { fakeSet $prev next $id }
        lappend ids $id
        set prev $id
    }
    set vars [fakeGet $branch vars]
    if {$index eq ""} {
        lappend vars [lindex $ids 0]
    } else {
        set vars [linsert $vars $index [lindex $ids 0]]
    }
    fakeSet $branch vars $vars
    return $ids
}
proc fakeCursorAt {id} {
    set ::fakeCur $id
    set ::calls {}
    set ::listAt {}
    return $id
}
# The variation numbers entered to reach `id`, outermost first - read off the
# tree, so a renumbering is visible without being told.
proc fakeRoute {id} {
    set route {}
    set cur $id
    while {$cur ne "" && $cur != 0} {
        set n [lsearch -exact [fakeGet [fakeGet $cur prev] vars] $cur]
        if {$n >= 0} { set route [linsert $route 0 $n] }
        set cur [fakeGet $cur prev]
    }
    return $route
}
proc fakeVarRoot {id} {
    set cur $id
    while {$cur ne "" && $cur != 0} {
        if {[lsearch -exact [fakeGet [fakeGet $cur prev] vars] $cur] >= 0} { return $cur }
        set cur [fakeGet $cur prev]
    }
    return ""
}
proc fakeCurrentPos {{id ""}} {
    if {$id eq ""} { set id $::fakeCur }
    set path {}
    set cur $id
    while {$cur != 0} {
        if {[fakeGet $cur uci] eq ""} {
            set s "position fen FEN$cur moves"
            foreach m $path { append s " " $m }
            return $s
        }
        set path [linsert $path 0 [fakeGet $cur uci]]
        set cur [fakeGet $cur prev]
    }
    set s "position startpos moves"
    foreach m $path { append s " " $m }
    return $s
}
proc fakeAddMove {m} {
    set id $::fakeCur
    if {[fakeGet $id uci] eq ""} {
        fakeSet $id uci $m
        fakeSet $id san "SAN_$m"
        fakeSet $id ply [expr {[fakeGet [fakeGet $id prev] ply] + 1}]
        return
    }
    set new [fakeNew]
    fakeSet $new uci $m
    fakeSet $new san "SAN_$m"
    fakeSet $new prev $id
    fakeSet $new ply [expr {[fakeGet $id ply] + 1}]
    fakeSet $id next $new
    set ::fakeCur $new
}
proc fakeWhere {} {
    return [list [sc_pos fen] [sc_pos location] [sc_var level] [sc_var number]]
}

proc sc_pos {args} {
    switch -- [lindex $args 0] {
        location { return [fakeGet $::fakeCur ply] }
        fen { return "FEN$::fakeCur" }
        getComment { return [fakeGet $::fakeCur comment] }
        setComment {
            lappend ::calls [list setComment [lindex $args 1]]
            fakeSet $::fakeCur comment [lindex $args 1]
            return ""
        }
        getNags {
            set nags [fakeGet $::fakeCur nags]
            if {![llength $nags]} { return 0 }
            set out {}
            foreach n $nags { lappend out [fakeNagSpelling $n] }
            return $out
        }
        addNag {
            set nag [lindex $args 1]
            lappend ::calls [list nag add $nag]
            set nags [fakeGet $::fakeCur nags]
            if {[lsearch -exact $nags $nag] >= 0} { return "" }
            # MAX_NAGS is 8 and AddNag refuses once seven are there - the same
            # capacity the flat stub above keeps, so a node can arrive full.
            if {[llength $nags] + 1 >= 8} { return "" }
            lappend nags $nag
            fakeSet $::fakeCur nags $nags
            return ""
        }
        clearNags { fakeSet $::fakeCur nags {} ; return "" }
    }
    return ""
}
proc sc_move {args} {
    set what [lindex $args 0]
    set n [lindex $args 1]
    switch -- $what {
        ply {
            set ::fakeCur [fakeAtPly $n]
            lappend ::calls [list move ply $n]
            return ""
        }
        forward {
            set count 1
            if {$n ne ""} { set count $n }
            set made 0
            for {set i 0} {$i < $count} {incr i} {
                set nxt [fakeGet $::fakeCur next]
                if {$nxt eq ""} { break }
                set ::fakeCur $nxt
                incr made
            }
            lappend ::calls [list move forward $n]
            return $made
        }
        back {
            set count 1
            if {$n ne ""} { set count $n }
            set made 0
            for {set i 0} {$i < $count} {incr i} {
                set prev [fakeGet $::fakeCur prev]
                if {$prev eq ""} { break }
                if {[lsearch -exact [fakeGet $prev vars] $::fakeCur] >= 0} { break }
                set ::fakeCur $prev
                incr made
            }
            lappend ::calls [list move back $n]
            return $made
        }
        end {
            set ::fakeCur [fakeAtPly 1000000]
            lappend ::calls [list move end $n]
            return ""
        }
        endVar {
            while {[fakeGet $::fakeCur next] ne ""} { set ::fakeCur [fakeGet $::fakeCur next] }
            lappend ::calls [list move endVar $n]
            return ""
        }
    }
    lappend ::calls [list move $what $n]
    return ""
}
proc sc_var {args} {
    lappend ::calls [list var [lindex $args 0]]
    switch -- [lindex $args 0] {
        count { return [llength [fakeGet $::fakeCur vars]] }
        list {
            lappend ::listAt [fakeGet $::fakeCur ply]
            set out {}
            foreach v [fakeGet $::fakeCur vars] { lappend out [fakeGet $v uci] }
            return $out
        }
        level { return [llength [fakeRoute $::fakeCur]] }
        number {
            set route [fakeRoute $::fakeCur]
            if {![llength $route]} { return 0 }
            return [lindex $route end]
        }
        enter {
            set n [lindex $args 1]
            set vars [fakeGet $::fakeCur vars]
            if {$n >= [llength $vars]} { error "No such variation!" }
            if {[lsearch -exact $::fakeGone $n] >= 0} { error "No such variation!" }
            lset ::calls end [list var enter $n]
            set ::fakeCur [lindex $vars $n]
            return ""
        }
        exit {
            set root [fakeVarRoot $::fakeCur]
            if {$root eq ""} { error "No such variation!" }
            set ::fakeCur [fakeGet $root prev]
            return ""
        }
        create {
            set id [fakeNew]
            fakeSet $id prev $::fakeCur
            fakeSet $id ply [expr {[fakeGet $::fakeCur ply] + 1}]
            set vars [fakeGet $::fakeCur vars]
            lappend vars $id
            fakeSet $::fakeCur vars $vars
            set ::fakeCur $id
            return ""
        }
        delete {
            set root [fakeVarRoot $::fakeCur]
            if {$root eq ""} { error "No such variation!" }
            lappend ::calls {var delete}
            set parent [fakeGet $root prev]
            fakeSet $parent vars [lsearch -all -inline -not -exact [fakeGet $parent vars] $root]
            set ::fakeCur $parent
            return ""
        }
    }
    return ""
}
proc sc_game {args} {
    set what [lindex $args 0]
    if {$what eq "UCI_mainLine"} {
        set out {"position startpos moves"}
        set id 0
        while {[set nxt [fakeGet $id next]] ne ""} {
            set id $nxt
            if {[fakeGet $id uci] eq ""} {
                lappend out "position fen FEN$id moves"
            } else {
                lappend out [fakeGet $id uci]
            }
        }
        return $out
    }
    if {$what eq "UCI_currentPos"} { return [fakeCurrentPos] }
    if {$what eq "info"} {
        switch -- [lindex $args 1] {
            previousMoveUCI {
                if {$::fakeCur == 0} { return "" }
                if {[fakeGet $::fakeCur uci] eq ""} { return 0000 }
                return [fakeGet $::fakeCur uci]
            }
            previousMove { return [fakeGet $::fakeCur san] }
        }
    }
    # The Annotator tag is a whole-game record: it is recorded rather than
    # written, so a line pass that reached it is visible as a call.
    if {$what eq "tags"} {
        if {[lindex $args 1] eq "get"} { return $::fakeExtra }
        if {[lindex $args 1] eq "set"} {
            lappend ::tagWrites [lindex $args 3]
            set ::fakeExtra [lindex $args 3]
            return ""
        }
    }
    return ""
}
namespace eval ::ucifmt {
    proc sc_move_add {moves} {
        lappend ::calls [list add $moves]
        fakeAddMove $moves
        return 0
    }
}

set ::fakeExtra ""
set ::tagWrites {}

# The label words in the language the test reads comments in. tclsh has no
# language file, and ::tr answers an unknown key with the key itself: without
# these a verdict would be written as [MoveLabelBest] and would not read back as
# one, so hasVerdict and the fixture's own labels would disagree.
set ::EN(MoveLabelBest) best
set ::EN(MoveLabelExcellent) excellent
set ::EN(MoveLabelGood) good
set ::EN(MoveLabelMistake) mistake

# The whole-game layers a line pass must not reach. They are recorders, not
# absent commands: a missing command is skipped by [info commands], and a skip is
# not evidence that the writer never asked.
namespace eval ::reviewannotate {}
set ::tacticalCalls {}
set ::openingMarks {}
proc ::reviewannotate::writeTactical {args} { lappend ::tacticalCalls $args ; return "" }
proc ::reviewannotate::openingMark {p} { lappend ::openingMarks [dict get $p token] }

# ── the fixture ────────────────────────────────────────────────────────────
#
# A five-move main line (indexes 1-5), a three-move variation at index 3
# (indexes 4-6, the cursor two moves in), and a verdict already on indexes 1, 2,
# 3 and 6. The judged set is therefore the variation's two middle nodes: the
# partial review D6 completes node by node.
set ::lineGame {e2e4 e7e5 g1f3 b8c6 f1b5}
proc lineSetup {} {
    fakeBoard $::lineGame
    set var [fakeVariation [fakeAtPly 3] {c7c5 g1f3 d7d6}]
    fakeCursorAt [lindex $var 1]
    fakeSet [fakeAtPly 1] comment [verdict {[best] [%eval +0.30]}]
    fakeSet [fakeAtPly 2] comment [verdict {[excellent] [%eval +0.10]}]
    fakeSet [fakeAtPly 3] comment [verdict {[best] [%eval +0.20]}]
    fakeSet [lindex $var 2] comment [verdict {[good] [%eval +0.05]}]
    return $var
}
# The Go position of every search the pass sent, in the order it sent them.
proc goSpecs {} {
    set out {}
    foreach s $::sent {
        if {[lindex $s 0] eq "send" && [lindex $s 2] eq "Go"} {
            lappend out [lindex [lindex $s 3] 0]
        }
    }
    return $out
}
proc setComments {} {
    set out {}
    foreach c $::calls {
        if {[lindex $c 0] eq "setComment"} { lappend out [lindex $c 1] }
    }
    return $out
}

::review::reset
::review::setValue var_lines 0
::review::setValue coach 1

set var [lineSetup]
set ::mapBefore [fakeWhere]
set map [::review::currentLineMap]
checkEq "the fixture is a variation line" [dict get $map lineKind] variation
checkEq "whose judged set is the unlabelled variation nodes" [dict get $map judged] {4 5}
checkEq "and whose labelled prefix is context" [dict get $map context] {1 2 3 6}

puts "a line pass searches only what it judges"

set ::sent {}
set ::events {}
set ::reportCalls {}
set ::coachStarts {}
set ::coachClears {}
set ::hookCalls {}
checkEq "a line pass starts" \
    [::reviewdriver::run $runcfg -line $map -bookEnd 4] ""
checkEq "the board is back on the variation cursor at once" [fakeWhere] $::mapBefore
checkEq "with the judged nodes' positions, and no others" [dict get [::reviewdriver::status] total] 3
checkEq "the reference and successor of each, in index order" \
    [dict get $::reviewdriver::pass positions] [list \
        [list 3 [dict get $map positions 3]] \
        [list 4 [dict get $map positions 4]] \
        [list 5 [dict get $map positions 5]]]
# -bookEnd is a main-line concept: the line starts at its own first move, so a
# prefix node already labelled [Book] is skipped by the judged set and never by
# the book gate.
checkEq "and -bookEnd 4 did not gate the line" [dict get $::reviewdriver::pass bookEnd] 0
checkEq "the plan is the map's judged set" [dict get $::reviewdriver::pass plan] {4 5}
checkEq "and the pass carries the line it was given" \
    [list [dict get $::reviewdriver::pass lineKind] \
          [dict get $::reviewdriver::pass lineRoute] \
          [dict get $::reviewdriver::pass lineAnchors]] [list variation {0} {c7c5}]
checkEq "a line pass turns the whole-game layers off" \
    [list [dict get $::reviewdriver::pass report] [dict get $::reviewdriver::pass coach]] {0 0}

puts "the write is node-local, and the whole-game layers are not reached"

feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
checkEq "the first search is the first judged node's reference position" \
    [lindex [goSpecs] 0] [dict get $map positions 3]
# Index 3: the engine's best line is the move the line plays there, so index 4
# is best.
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 c7c5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 -20 cp 0 d7d5}
feedEvent InfoBestMove {}
# Index 4: the played move is ranked second, and the search of the position it
# reaches answers 300 for the other side - the figure the comment prints - so
# index 5 is a blunder: a mark, an assessment and a diagram.
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 b8c6}
feedEvent InfoPV {2 20 22 900 300 0 0 120 -100 cp 0 g1f3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 300 cp 0 a7a6}
feedEvent InfoBestMove {}
pump

set st [::reviewdriver::status]
checkEq "the line pass finished" [dict get $st state] done
checkEq "both judged nodes were written" [dict get $st written] 2
checkEq "none was refused" [dict get $st failed] 0
checkEq "and the cursor is back on the variation" [dict get $st restored] 1
checkEq "which is where the reader left it" [fakeWhere] $::mapBefore
# The node at that index, not the main-line move at the same ply.
checkEq "the verdict lands on the variation node" \
    [fakeGet [lindex $var 0] comment] [verdict {[best] [%eval +1.00]}]
checkEq "and on the next one" \
    [fakeGet [lindex $var 1] comment] [verdict {[blunder] [%eval -3.00]}]
checkEq "the main-line node at the same ply is untouched" \
    [fakeGet [fakeAtPly 4] comment] ""
checkEq "the label's mark is on the variation node" \
    [expr {[lsearch -exact [fakeGet [lindex $var 1] nags] ??] >= 0}] 1
check "and the assessment beside it" \
    [expr {[lsearch -exact [fakeGet [lindex $var 1] nags] \
        [::review::assessmentNag -300]] >= 0}]
check "and the diagram on the move before it" \
    [expr {[lsearch -exact [fakeGet [lindex $var 0] nags] D] >= 0}]
# Every whole-game layer: off, and never asked for.
checkEq "no deterministic report" $::reportCalls {}
checkEq "no coach prose asked for" $::coachStarts {}
checkEq "and none taken off" $::coachClears {}
checkEq "no opening mark" $::openingMarks {}
checkEq "no tactical exercise" $::tacticalCalls {}
checkEq "no Annotator tag" $::tagWrites {}

# The delegation itself: with a variation pass, writeResults answers in
# writeLine's vocabulary. Called without the branch, the main-line body would
# reach ::reviewreport::write - which is why the empty report list above is
# evidence about which writer ran.
set bare [dict create map $map plan {} mpv 3 engine $runcfg lineKind variation]
checkEq "writeResults hands a line pass to writeLine" [dict get [::reviewdriver::writeResults $bare {}] written] 0
checkEq "and still asks for no report" $::reportCalls {}

puts "a forced line pass judges every node"

set ::sent {}
set var [lineSetup]
set map [::review::currentLineMap]
checkEq "a forced line pass starts" [::reviewdriver::run $runcfg -line $map -force 1] ""
checkEq "and searches the whole line" [dict get [::reviewdriver::status] total] 7
checkEq "every index, not just the judged ones" [dict get $::reviewdriver::pass plan] {1 2 3 4 5 6}
checkEq "which is one position per node" \
    [llength [dict get $::reviewdriver::pass positions]] 7
checkEq "Cancel stops it" [::reviewdriver::cancel] 1
pump

puts "a line map is refused when it is not one"

set ::sent {}
checkEq "a map without its tables is refused" \
    [::reviewdriver::run $runcfg -line [dict remove $map nodes]] "the line map has no nodes"
checkEq "and nothing was opened" $::sent {}
checkEq "a force that is not 0 or 1 is refused" \
    [::reviewdriver::run $runcfg -force 2] "-force must be 0 or 1"
checkEq "the main-line pass gains no line keys" [dict exists $::reviewdriver::pass lineKind] 0

puts "the verifier is still on for a line pass"

if {[llength [info commands ::reviewverify::jobs]] == 0} {
    source [file join $root tcl tools review_verify.tcl]
}
set ::engines(list) [list \
    [list Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {} {}] \
    [list Verifier /usr/bin/verifier {} {} 0 0 {} 1 {} {}]]
set jobs [::reviewverify::jobs $map [dict create \
    3 [dict create 1 {20 100 cp {c7c5}}] \
    4 [dict create 1 {20 100 cp {b8c6}}]] {4 great} 0]
checkEq "a Great claim on a line index is a job on the line's own position" \
    [lindex $jobs 0] [list 4 3 [dict get $map positions 3] c7c5 great]
checkEq "and an index the line does not have is no job" \
    [::reviewverify::jobs $map {} {9 great} 0] {}

# The driver's half: a line pass queues the second opinion, and the write waits
# for it. jobs and start are recorded here; the index keying was proved above.
rename ::reviewverify::jobs ::reviewverify::jobsReal
set ::verifyJobs {}
set ::verifyStarts {}
set ::verifyWrites {}
proc ::reviewverify::jobs {map results labels bookEnd} {
    lappend ::verifyJobs [dict create labels [dict keys $labels] \
        results [dict keys $results] bookEnd $bookEnd]
    return [list [list 4 3 [dict get $map positions 3] c7c5 great]]
}
proc ::reviewverify::start {enginecfg jobs mpv lim onDone} {
    lappend ::verifyStarts [list $jobs $mpv]
    return vtok
}
proc verifyWriter {results corrections} { lappend ::verifyWrites $corrections }
set vp [dict create map $map engine $runcfg verifier Verifier mpv 3 \
    limits [dict create depth 18] bookEnd 0 token t9]
set vres [dict create 3 [dict create 1 {20 100 cp {c7c5}}] \
    4 [dict create 1 {20 100 cp {b8c6}}]]
checkEq "a line pass still takes a second opinion" \
    [::reviewdriver::verifyWrite $vp $vres ::verifyWriter] 1
checkEq "on labels keyed by the line's index" [dict get [lindex $::verifyJobs 0] labels] {4}
checkEq "from the results keyed the same way" \
    [dict get [lindex $::verifyJobs 0] results] {3 4}
checkEq "with the book gate off" [dict get [lindex $::verifyJobs 0] bookEnd] 0
checkEq "and the second engine is asked for them" [llength $::verifyStarts] 1
checkEq "the writer waits: nothing is written yet" $::verifyWrites {}
::reviewdriver::verifiedDone $vp ::verifyWriter $vres {4 inaccuracy}
checkEq "the corrections reach the writer" [lindex $::verifyWrites 0] {4 inaccuracy}
rename ::reviewverify::jobs {}
rename ::reviewverify::jobsReal ::reviewverify::jobs

puts "Cancel before the write writes nothing"

set var [lineSetup]
set ::mapBefore [fakeWhere]
set map [::review::currentLineMap]
set ::sent {}
set ::events {}
checkEq "a line pass starts" [::reviewdriver::run $runcfg -line $map] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 c7c5}
feedEvent InfoBestMove {}
checkEq "the first position answered" [dict get [::reviewdriver::status] searched] 1
checkEq "Cancel stops it" [::reviewdriver::cancel] 1
checkEq "nothing is written" [setComments] {}
checkEq "and the cursor is back on the variation" [fakeWhere] $::mapBefore
pump

puts "an anchor that has been renumbered stops the write"

set var [lineSetup]
set map [::review::currentLineMap]
set ::sent {}
set ::events {}
checkEq "a line pass starts" [::reviewdriver::run $runcfg -line $map] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 c7c5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 -20 cp 0 d7d5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 b8c6}
feedEvent InfoPV {2 20 22 900 300 0 0 120 -100 cp 0 g1f3}
feedEvent InfoBestMove {}
# The reader inserts a variation ahead of the one the map was built from while
# the search runs: number 0 is no longer the line whose anchor the map recorded.
fakeVariation [fakeAtPly 3] {b7b6 g1f3} 0
feedEvent InfoPV {1 20 22 900 300 0 0 120 300 cp 0 a7a6}
feedEvent InfoBestMove {}
pump
set st [::reviewdriver::status]
checkEq "the write stops at the node that is no longer there" [dict get $st failed] 1
checkEq "and says which line it was" [dict get $st errors] [list {index 4 is not on this line}]
checkEq "nothing further is written" [setComments] {}
checkEq "the restore falls back to the line's base ply" [dict get $st restored] 0
checkEq "which is the prefix the line shares with the game" \
    [list [sc_pos location] [sc_var level]] {3 0}

puts "\na line node that arrives full is a warning, not a failed node"

# The node-local twin of the whole-game case above. writeNode reports
# "index N: no room for the X assessment" when the node is already carrying
# seven NAGs, and writeLine has to read a mark that did not fit as a warning: the
# node is written, the run is done, the warning names the symbol. A reason that is
# not a mark miss, and a line the map can no longer address, stay errors.
set var [lineSetup]
fakeSet [lindex $var 1] nags {?! ? ?? D N RR B}
set map [::review::currentLineMap]
set ::sent {}
set ::events {}
::review::setValue var_lines 0
checkEq "a line pass starts" [::reviewdriver::run $runcfg -line $map] ""
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 c7c5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 -20 cp 0 d7d5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 b8c6}
feedEvent InfoPV {2 20 22 900 300 0 0 120 -100 cp 0 g1f3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 300 cp 0 a7a6}
feedEvent InfoBestMove {}
pump
set st [::reviewdriver::status]
set assess [::review::assessmentNag -300]
checkEq "the line pass finished" [dict get $st state] done
checkEq "no node failed" [dict get $st failed] 0
checkEq "both judged nodes were written" [dict get $st written] 2
checkEq "nothing is an error" [dict get $st errors] {}
check "the assessment that did not fit is a warning" \
    [expr {[string first "index 5: no room for the $assess assessment" \
        [warnText $st]] >= 0}]
checkEq "the node's verdict is in the game" \
    [fakeGet [lindex $var 1] comment] [verdict {[blunder] [%eval -3.00]}]
checkEq "the seven marks it arrived with are untouched" \
    [llength [fakeGet [lindex $var 1] nags]] 7
checkEq "and the assessment really was not placed" \
    [lsearch -exact [fakeGet [lindex $var 1] nags] $assess] -1
checkEq "the status line says nothing, not that the review failed" \
    [::reviewui::statusText $st] ""

# The contrasts, driven through writeLine itself so the rule is tested where it
# lives rather than through a search: writeLine classifies writeNode's reasons.
set var [lineSetup]
set map [::review::currentLineMap]
fakeCursorAt [fakeAtPly 2]
set lres [dict create \
    3 [dict create 1 {20 100 cp {c7c5}}] \
    4 [dict create 1 {20 100 cp {b8c6}}] \
    5 [dict create 1 {20 100 cp {d7d6}}]]
set lp [dict create map $map plan {4 5} mpv 3 engine $runcfg lineKind variation]

puts "\na line reason that is not a mark miss is a failed node"

rename ::review::writeNode ::review::writeNodeReal
proc ::review::writeNode {map index label eval_cp lines {engine ""} {base ""} {marks ""}} {
    if {$index == 5} { return [list "index 5: the alternatives could not be written"] }
    return ""
}
set counts [::reviewdriver::writeLine $lp $lres]
checkEq "one node was written" [dict get $counts written] 1
checkEq "and the other failed" [dict get $counts failed] 1
checkEq "in the writer's own words" [dict get $counts errors] \
    [list {index 5: the alternatives could not be written}]
checkEq "and it is not filed as a warning" [warnText $counts] ""

puts "\na line that is not on this line still stops the write"

# A renumbered anchor is not a mark miss: the node cannot be addressed, so it
# fails and nothing after it on the same line is written - five is never asked
# for, which is what `stale` means here.
set ::writeNodeSeen {}
proc ::review::writeNode {map index label eval_cp lines {engine ""} {base ""} {marks ""}} {
    lappend ::writeNodeSeen $index
    if {$index == 4} { return [list "index 4 is not on this line"] }
    return ""
}
set counts [::reviewdriver::writeLine $lp $lres]
checkEq "the write stops at the node the map cannot address" $::writeNodeSeen {4}
checkEq "which fails" [dict get $counts failed] 1
checkEq "with the map's own words" [dict get $counts errors] \
    [list {index 4 is not on this line}]
checkEq "and is not a warning" [warnText $counts] ""
rename ::review::writeNode {}
rename ::review::writeNodeReal ::review::writeNode
::review::reset

puts "\na failed alternatives write does not hold the band back"

# writeNode writes the verdict comment and its marks before it tries the
# alternatives, so an alternatives failure costs the node its lines only: the
# band that landed on the node is the last one written, and the next node in the
# same band adds nothing.
set var [lineSetup]
set map [::review::currentLineMap]
set lres [dict create \
    3 [dict create 1 {20 100 cp {c7c5}}] \
    4 [dict create 1 {20 100 cp {g1f3}}] \
    5 [dict create 1 {20 -100 cp {d7d6}}]]
set lp [dict create map $map plan {4 5} mpv 3 engine $runcfg lineKind variation]
rename ::review::writeNode ::review::writeNodeReal
set ::lineAssess {}
proc ::review::writeNode {map index label eval_cp lines {engine ""} {base ""} {marks ""}} {
    lappend ::lineAssess [dict get $marks assess]
    if {$index == 4} { return [list "index 4: the alternatives could not be written"] }
    return ""
}
set counts [::reviewdriver::writeLine $lp $lres]
rename ::review::writeNode {}
rename ::review::writeNodeReal ::review::writeNode
checkEq "the node whose alternatives failed is the failed one" [dict get $counts failed] 1
checkEq "the band was written once and not repeated after the alternatives failed" \
    $::lineAssess [list "+=" ""]
::review::reset

puts "\nGame Review inside a variation (tcl/windows/engine.tcl, tcl/tools/review_ui.tcl)"

# Spec test 18: the press decides the line. A cursor inside a variation reviews
# that variation - one map, built once at press time and carried in the state -
# and the main-line press is left exactly as it was (D1). The tree stub and
# engine.tcl are both loaded by now, so this section drives the window's own
# hand-off rather than a driver call of its own.

# The map is built once per press and never on the button-refresh path, so the
# two are counted rather than inferred from the state.
set ::mapBuilds 0
rename ::review::currentLineMap ::review::currentLineMapReal
proc ::review::currentLineMap {{cursor ""}} {
    incr ::mapBuilds
    return [::review::currentLineMapReal $cursor]
}

# The book has to be visibly on for the game and off for the line: a stubbed book
# that would answer 4 is asked by the first press and not by the second.
namespace eval ::book {}
set ::book::lastBook1 testbook.bin
set ::scidBooksDir /books
rename ::review::bookEnd ::review::bookEndSaved
set ::bookArgs {}
proc ::review::bookEnd {file args} {
    set ::bookArgs [list $file {*}$args]
    return 4
}

set var [lineSetup]
set ::mapBefore [fakeWhere]
checkEq "the fixture's cursor is inside a variation" [sc_var level] 1

# The button refresh is O(1) - the card's fourth item: it must not build a map.
set ::mapBuilds 0
set refresh [::enginewin::reviewState 1]
checkEq "the button refresh builds no line map" $::mapBuilds 0
checkEq "and counts the whole game, as the buttons always have" \
    [dict get $refresh game] 5
# Move Comment names the line's own move from the board's previous move - O(1),
# no map (D10; the press is section "Move Comment inside a variation" below).
checkEq "and names the move the reader is on, in the same O(1)" \
    [dict get $refresh move] g1f3

set ::mapBuilds 0
set varState [::enginewin::reviewRunState 1]
checkEq "the press walks the line exactly once" $::mapBuilds 1
checkEq "and the state carries it" [expr {[dict exists $varState line]}] 1
set line [expr {[dict exists $varState line] ? [dict get $varState line] : {}}]
checkEq "the state's game is the line's plies" \
    [list [dict get $varState game] [dict get $line plies]] {6 6}
checkEq "and it is a variation" [dict get $line lineKind] variation
checkEq "the one the cursor is on" [dict get $line cursorRoute] {0}
checkEq "no book end for a line, whatever the book says" [dict get $varState bookEnd] 0
checkEq "and the book is not asked at all" $::bookArgs {}
checkEq "nor does the press move the reader's board" [fakeWhere] $::mapBefore

# The main-line press: the same state it always was (D1).
set ::mapBuilds 0
set ::bookArgs {}
fakeCursorAt [fakeAtPly 2]
set mainState [::enginewin::reviewRunState 1]
checkEq "the main-line press builds no line map" $::mapBuilds 0
checkEq "its state carries no line" [expr {[dict exists $mainState line]}] 0
checkEq "the game is the open game" [dict get $mainState game] 5
checkEq "and the book still ends the opening" [dict get $mainState bookEnd] 4
checkEq "which is the book's own answer" [lindex $::bookArgs 1] 5

# The call. The main line's argument list is the one this window made before the
# change: same arguments, same order, and no -line and no -force in it.
set mainCall [::reviewui::runCall $mainState]
checkEq "the main-line call is unchanged" [dict get $mainCall args] \
    [list [dict get $mainState engine] -bookEnd 4 \
          -header [dict get $mainState header] \
          -progress [list ::enginewin::reviewProgress 1] -notify 1]
checkEq "with no -line in it" [lsearch -exact [dict get $mainCall args] -line] -1
checkEq "and no -force" [lsearch -exact [dict get $mainCall args] -force] -1

set varCall [::reviewui::runCall $varState]
set at [lsearch -exact [dict get $varCall args] -line]
check "the line press hands the driver the map" [expr {$at >= 0}]
check "as the very map the state carries" \
    [expr {[lindex [dict get $varCall args] [expr {$at + 1}]] eq [dict get $varState line]}]
checkEq "with the book gate at 0" \
    [lindex [dict get $varCall args] [expr {[lsearch -exact [dict get $varCall args] -bookEnd] + 1}]] 0
checkEq "and still no -force" [lsearch -exact [dict get $varCall args] -force] -1
checkEq "the call still ends with the progress and notify pair" \
    [lrange [dict get $varCall args] end-3 end] \
    [list -progress [list ::enginewin::reviewProgress 1] -notify 1]

# -force is the driver/tests switch: it reaches the driver only when a caller put
# it in the state, and Game Review never does.
set forced [dict merge $varState [dict create force 1]]
set forcedCall [::reviewui::runCall $forced]
checkEq "a caller that asks for a forced pass gets -force 1" \
    [lindex [dict get $forcedCall args] [expr {[lsearch -exact [dict get $forcedCall args] -force] + 1}]] 1

# A line that cannot be built is a refusal in the map's own words, carried by the
# state and shown through the existing ReviewFailed string: no new key.
set var [lineSetup]
rename ::review::currentLineMap ::review::currentLineMapCounted
proc ::review::currentLineMap {{cursor ""}} {
    error "the cursor could not be put back on its line"
}
set refused [::enginewin::reviewRunState 1]
checkEq "a line that cannot be built is refused" \
    [dict get $refused refusal] {the cursor could not be put back on its line}
checkEq "with no game claimed for it" [dict get $refused game] 0
checkEq "and the call says why" \
    [dict get [::reviewui::runCall $refused] reason] \
    {the cursor could not be put back on its line}
checkEq "which is the existing failed-review line" \
    [::reviewui::failedText {the cursor could not be put back on its line}] \
    {Review failed: the cursor could not be put back on its line}
rename ::review::currentLineMap {}
rename ::review::currentLineMapCounted ::review::currentLineMap
rename ::review::bookEnd {}
rename ::review::bookEndSaved ::review::bookEnd
unset ::book::lastBook1
unset ::scidBooksDir

puts "\na node with no verdict keeps its marks"

# A planned node whose search produced no verdict must be left alone, comment
# and marks together. Clearing first and then continuing leaves a comment with
# no marks beside it.
set var [lineSetup]
fakeSet [lindex $var 1] comment {[blunder] [%eval -1.20]}
fakeSet [lindex $var 1] nags {??}
set map [::review::currentLineMap]
set noVerdict [dict create map $map plan {5} mpv 3 engine $runcfg \
    lineKind variation]
set counts [::reviewdriver::writeLine $noVerdict {}]
checkEq "nothing was written" [dict get $counts written] 0
checkEq "the verdict comment is still there" \
    [fakeGet [lindex $var 1] comment] {[blunder] [%eval -1.20]}
checkEq "and the mark beside it survived" [fakeGet [lindex $var 1] nags] {??}

puts "\nMove Comment inside a variation (spec test 19, tcl/windows/engine.tcl)"

# D10: a variation's move can be commented on the same terms as a main-line
# move - one node, the writer this branch already has, `-plies` naming the
# line's own index. The hazard is the same-index main-line node: a variation's
# ply counter is not a key of its map (D3), so a press that named the move by
# `sc_pos location` would label the game's move instead of the line's.
#
# The button refresh runs on every board change, so it must answer "is there a
# move here" without building a map: `sc_game info previousMoveUCI` is O(1).
set var [lineSetup]
fakeCursorAt [lindex $var 1]
set ::mapBuilds 0
set varRefresh [::enginewin::reviewState 1]
checkEq "the button refresh builds no line map for Move Comment" $::mapBuilds 0
checkEq "and names the move the reader is on" [dict get $varRefresh move] g1f3
checkEq "so Move Comment is live inside a variation" \
    [dict get [::reviewui::buttons $varRefresh] movecomment] normal
checkEq "and Game Review with it" \
    [dict get [::reviewui::buttons $varRefresh] review] normal

# The move the button names is the line's, not the game's: the map's cursor
# index is the variation's second move, while the main line plays another move
# at the same ply counter.
set map [::review::currentLineMap]
checkEq "which is the move at the map's own cursor index" \
    [::review::playedMove $map [dict get $map cursorIndex]] g1f3
checkEq "and not the move the game plays at that ply" \
    [::review::playedMove [::review::mainLineMap [sc_game UCI_mainLine]] \
        [sc_pos location]] f1b5

# The press, with the hand-off recorded rather than run: the arguments and the
# walk count can be read without a pass in flight.
rename ::enginewin::reviewStart ::enginewin::reviewStartReal
set ::presses {}
proc ::enginewin::reviewStart {id state} { lappend ::presses [list $id $state] ; return 1 }

set var [lineSetup]
fakeCursorAt [lindex $var 0]
set ::mapBuilds 0
::enginewin::reviewMove 1
checkEq "a variation press starts one pass" [llength $::presses] 1
set pressState [lindex [lindex $::presses 0] 1]
checkEq "walking the line exactly once" $::mapBuilds 1
set pressLine ""
catch { set pressLine [dict get $pressState line] }
set pressIndex ""
catch { set pressIndex [dict get $pressLine cursorIndex] }
checkEq "and the state carries the map it walked" \
    [expr {$pressLine ne "" && $pressIndex == 4}] 1
set pressNamed ""
catch { set pressNamed [dict get $pressState plies] }
checkEq "the move is the map's index, not the board's ply counter" \
    $pressNamed {4}

set pressPlies ""
catch { set pressPlies [dict get $pressLine plies] }
set pressGame ""
catch { set pressGame [dict get $pressState game] }
checkEq "which is the index of the move that produced this position" \
    $pressGame $pressPlies

# A map handed to the state is not walked a second time.
set ::mapBuilds 0
set handed [::enginewin::reviewRunState 1 {} "" review $pressLine]
checkEq "a handed map is not walked again" $::mapBuilds 0
check "the state carries the map it was handed" \
    [expr {[dict get $handed line] eq $pressLine}]
checkEq "with the line's plies as its game" [dict get $handed game] [dict get $pressLine plies]

set pressCall2 [::reviewui::runCall $pressState]
set at [lsearch -exact [dict get $pressCall2 args] -plies]
checkEq "the call names that one index" \
    [lindex [dict get $pressCall2 args] [expr {$at + 1}]] {4}
set at [lsearch -exact [dict get $pressCall2 args] -line]
check "the call hands the driver the map" [expr {$at >= 0}]
check "as the very map the state carries" \
    [expr {[lindex [dict get $pressCall2 args] [expr {$at + 1}]] eq $pressLine}]
checkEq "with the book gate at 0" \
    [lindex [dict get $pressCall2 args] [expr {[lsearch -exact [dict get $pressCall2 args] -bookEnd] + 1}]] 0
checkEq "and no -force" [lsearch -exact [dict get $pressCall2 args] -force] -1

# A main-line depth entry at the same numeric index is a different position,
# not the variation's analysis. The comment must use the review's depth.
set ::enginewin::pv_(depths,1) [dict create 3 30]
set ::presses {}
set var [lineSetup]
fakeCursorAt [lindex $var 0]
::enginewin::reviewMove 1
set depthState [lindex [lindex $::presses 0] 1]
checkEq "the variation comment uses the review depth" \
    [dict get $depthState depth] 18
unset ::enginewin::pv_(depths,1)

# The number comes from the map. A map whose cursorIndex the board does not
# agree with is passed through as it stands: sc_pos location says where the
# board is, and that is not what names a variation's move.
rename ::review::currentLineMap ::review::currentLineMapCounted2
proc ::review::currentLineMap {{cursor ""}} {
    set m [::review::currentLineMapCounted2 $cursor]
    dict set m cursorIndex 6
    return $m
}
set ::presses {}
::enginewin::reviewMove 1
set doctored ""
catch { set doctored [dict get [lindex [lindex $::presses end] 1] plies] }
checkEq "the press takes the map's index, whatever the board says" $doctored {6}
checkEq "while the board's ply counter says otherwise" [sc_pos location] 4
rename ::review::currentLineMap {}
rename ::review::currentLineMapCounted2 ::review::currentLineMap

# The main line: the same call it always was - the main-line ply, and no -line.
set ::presses {}
fakeCursorAt [fakeAtPly 2]
set ::mapBuilds 0
::enginewin::reviewMove 1
set mainPress [lindex [lindex $::presses end] 1]
set mainPlies ""
catch { set mainPlies [dict get $mainPress plies] }
checkEq "a main-line press names the ply the board is on" $mainPlies {2}
checkEq "and carries no line" [expr {[dict exists $mainPress line]}] 0
set mainPressCall [::reviewui::runCall $mainPress]
checkEq "so its call has no -line in it" \
    [lsearch -exact [dict get $mainPressCall args] -line] -1

# And for real: the write lands on the variation node, and the main-line node at
# the same ply is untouched.
rename ::enginewin::reviewStart {}
rename ::enginewin::reviewStartReal ::enginewin::reviewStart

puts "the variation's node is written, and the game's move at the same ply is not"

set var [lineSetup]
fakeCursorAt [lindex $var 0]
set ::mapBefore [fakeWhere]
set map [::review::currentLineMap]
set ::sent {}
set ::events {}
set ::reportCalls {}
set ::coachStarts {}
set ::coachClears {}
set ::openingMarks {}
set ::tacticalCalls {}
set ::tagWrites {}
::enginewin::reviewMove 1
checkEq "the press starts the pass" [dict get [::reviewdriver::status] state] searching
checkEq "over one node, which is two positions" [dict get [::reviewdriver::status] total] 2
checkEq "the same one the map judged" [dict get $::reviewdriver::pass plan] {4}
checkEq "with the line on the pass" [dict get $::reviewdriver::pass lineKind] variation
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
checkEq "the first search is the node's reference position" \
    [lindex [goSpecs] 0] [dict get $map positions 3]
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 c7c5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 -20 cp 0 d7d5}
feedEvent InfoBestMove {}
# The second search is the position the variation's move made - the line's, not
# the game's move at the same ply.
checkEq "and the second is the position the line's move made" \
    [lindex [goSpecs] 1] [dict get $map positions 4]
checkEq "not the position the game's move at the same ply makes" \
    [expr {[lindex [goSpecs] 1] ne \
        [dict get [::review::mainLineMap [sc_game UCI_mainLine]] positions 4]}] 1
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 b8c6}
feedEvent InfoBestMove {}
pump
set st [::reviewdriver::status]
checkEq "the press finished" [dict get $st state] done
checkEq "and wrote its one node" [dict get $st written] 1
checkEq "nothing refused" [dict get $st failed] 0
checkEq "the verdict lands on the variation node" \
    [fakeGet [lindex $var 0] comment] [verdict {[best] [%eval +1.00]}]
checkEq "the game's move at the same ply keeps its own comment" \
    [fakeGet [fakeAtPly 4] comment] ""
checkEq "and the write touched one node's comment, and only one" \
    [llength [setComments]] 1
checkEq "the cursor is back on the variation" [dict get $st restored] 1
checkEq "which is where the reader left it" [fakeWhere] $::mapBefore
checkEq "a one-node press writes no report" $::reportCalls {}
checkEq "no coach prose" $::coachStarts {}
checkEq "no opening mark" $::openingMarks {}
checkEq "no tactical exercise" $::tacticalCalls {}
checkEq "and no Annotator tag" $::tagWrites {}

# The variation's Move Comment starts from the band of the position before the
# node, the single-move case of the main line's rule - not from equality. Here
# the position before is +1.00 for the mover's opponent (Black -1.00 = White
# +1.00, band +=) and the move keeps +1.00, so the band is unchanged and no
# assessment is written; a start from "=" would have added one.
set var [lineSetup]
fakeCursorAt [lindex $var 0]
set ::sent {}
set ::events {}
::enginewin::reviewMove 1
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -100 cp 0 c7c5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 -20 cp 0 d7d5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 b8c6}
feedEvent InfoBestMove {}
pump
checkEq "the variation Move Comment writes its verdict" \
    [fakeGet [lindex $var 0] comment] [verdict {[best] [%eval +1.00]}]
checkEq "and no assessment, the band unchanged from the position before" \
    [fakeGet [lindex $var 0] nags] ""

puts "\nGame Review's progress: one job, the variation's position, a finish"

# Spec test 20 (D8): a variation mini-batch is ONE job. The board it draws is
# replayed from the spec the pass queued - never read off the game - so the pane
# follows the line into the variation. The `· game N of M` field belongs to batch
# runs; a Game Review does not set it.
set ::EN(ReviewProgressGameOf) {game %s of %s}
set ::EN(ReviewProgressIdle) {No review is running}
source [file join $root tcl utils chessboard.tcl]
source [file join $root tcl tools review_progress.tcl]
namespace eval ::reviewprogress::ui {}
set ::paneOpens 0
proc ::reviewprogress::ui::open {} { incr ::paneOpens }
set ::begins {}
rename ::reviewprogress::begin ::reviewprogress::beginReal
proc ::reviewprogress::begin {fields} {
    lappend ::begins $fields
    return [::reviewprogress::beginReal $fields]
}
# The board of a move list, on the pure board: the expectation, computed from the
# moves rather than from the string the pane was handed.
proc boardAfter {moves} {
    set pos [::chessboard::fromFen \
        {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1}]
    foreach m $moves { set pos [::chessboard::makeMove $pos $m] }
    set out ""
    foreach sq [dict get $pos board] {
        if {$sq eq ""} { append out "." } else { append out $sq }
    }
    return $out
}

set var [lineSetup]
set map [::review::currentLineMap]
set ::sent {}
set ::events {}
set ::paneOpens 0
set ::mapBuilds 0
::enginewin::reviewGame 1
checkEq "pressing Game Review in a variation starts the pass" \
    [dict get [::reviewdriver::status] state] searching
checkEq "and opens the progress pane onto it" $::paneOpens 1
checkEq "walking the line once for the whole press" $::mapBuilds 1
checkEq "as one job, not one per position" [llength $::begins] 1
checkEq "whose header carries no game number" \
    [expr {[dict exists [lindex $::begins 0] game]}] 0
checkEq "and no total of games either" \
    [expr {[dict exists [lindex $::begins 0] total]}] 0
checkEq "so the job's own game field stays unset" \
    [dict get [::reviewprogress::job] game] ""
# A batch run's header does carry the field, which is what the check above bites
# on: the pane's one header proc answers both.
checkEq "the same header would say the game number for a batch" \
    [string match {*game 3 of 7*} [::reviewprogress::header \
        [dict create source review engine E game 3 total 7]]] 1

checkEq "the pane starts on the position the first search is made from" \
    [dict get [::reviewprogress::job] board] [boardAfter {e2e4 e7e5 g1f3}]
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
checkEq "which is the line's own reference position" \
    [lindex [goSpecs] 0] [dict get $map positions 3]

# The first position answered: the pass moves on to the node the variation's move
# made, and the pane replays that spec on the pure board.
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 c7c5}
feedEvent InfoBestMove {}
checkEq "and follows the search into the variation" \
    [dict get [::reviewprogress::job] spec] [dict get $map positions 4]
checkEq "the board being the position the variation's move made" \
    [dict get [::reviewprogress::job] board] [boardAfter {e2e4 e7e5 g1f3 c7c5}]
checkEq "not the empty board a refusal would leave" \
    [expr {[dict get [::reviewprogress::job] board] ne ""}] 1
checkEq "and not the branch point it started from" \
    [expr {[dict get [::reviewprogress::job] board] ne [boardAfter {e2e4 e7e5 g1f3}]}] 1

# The lines the search is considering reach the pane as it searches, not one
# position later: an Info line is the engine still thinking, and the reader
# watching the pane is watching that. The publish is throttled by time - an
# Info line is not a paint - so the harness drops the window rather than
# sleeping, and proves the throttle by leaving it alone once.
unset -nocomplain ::reviewdriver::lineAt
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 c7c5}
checkEq "the pane is given the lines of the position it is searching" \
    [dict get [::reviewprogress::job] lines] {{1 20 100 cp c7c5}}
# The window is 200 ms of wall clock, and two feeds this close together are
# usually inside it - but "usually" is a loaded CI machine failing a correct
# throttle. The clock is put where the test wants it: the last publish 50 ms ago,
# which is inside the window whatever the machine is doing.
set lineToken [lindex [array names ::reviewdriver::job] 0]
set ::reviewdriver::lineAt($lineToken) [expr {[clock milliseconds] - 50}]
feedEvent InfoPV {2 20 22 900 300 0 0 120 90 cp 0 e7e6}
checkEq "a second Info inside the window does not repaint the pane" \
    [dict get [::reviewprogress::job] lines] {{1 20 100 cp c7c5}}
set ::reviewdriver::lineAt($lineToken) [expr {[clock milliseconds] - 300}]
feedEvent InfoPV {2 20 22 900 300 0 0 120 90 cp 0 e7e6}
checkEq "and the next window carries both of the engine's lines" \
    [dict get [::reviewprogress::job] lines] {{1 20 100 cp c7c5} {2 20 90 cp e7e6}}

# The throttle must not swallow the last set of a position. Inside the window the
# set is collected but not painted; the flush at the end of the position draws it,
# and without that the reader keeps an older set while the search is over.
set lineToken [lindex [array names ::reviewdriver::job] 0]
set ::reviewdriver::lineAt($lineToken) [clock milliseconds]
feedEvent InfoPV {3 20 22 900 300 0 0 120 80 cp 0 d2d4}
checkEq "a set inside the window is not painted" \
    [llength [dict get [::reviewprogress::job] lines]] 2
check "the flush paints it" [::reviewdriver::publishLines $lineToken 1]
checkEq "and the pane carries the newest set" \
    [llength [dict get [::reviewprogress::job] lines]] 3
# Put the set back where the checks below expect it: they are about a position
# that has not reported yet, not about this three-line one.
dict set ::reviewdriver::job($lineToken) shown \
    [dict create 1 {20 100 cp c7c5} 2 {20 90 cp e7e6}]
::reviewdriver::publishLines $lineToken 1

# Moving on to the next position does not blank the pane: the last lines stay
# under the new board until this position's search reports its own, which is what
# the engine window's own MultiPV display does. A pane that empties at every ply
# is the blink a reader sees. The pass's own collection still starts empty, so no
# verdict can be taken from the previous position's line.
feedEvent InfoBestMove {}
checkEq "the pane keeps the last lines until the next position answers" \
    [dict get [::reviewprogress::job] lines] {{1 20 100 cp c7c5} {2 20 90 cp e7e6}}
set jobToken [lindex [array names ::reviewdriver::job] 0]
checkEq "and the search collects nothing for the new position yet" \
    [dict get $::reviewdriver::job($jobToken) lines] {}
# The new position's first line starts a new set: a slot kept from the position
# before would be drawn under this position's FEN, numbered and signed from it.
set ::reviewdriver::lineAt($jobToken) [expr {[clock milliseconds] - 300}]
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 b8c6}
checkEq "the new position's first line replaces the old set rather than joining it" \
    [dict get [::reviewprogress::job] lines] {{1 20 100 cp b8c6}}
# The pane reads a line's moves as the rest of its entry (lrange 4 end), so a
# multi-move line must not reach it nested as one element.
checkEq "a multi-move line reaches the pane as its moves" \
    [::reviewdriver::lineEntries [dict create 1 {22 34 cp {e2e4 e7e5 g1f3}}]] \
    {{1 22 34 cp e2e4 e7e5 g1f3}}

# To the end: three searches, two writes, and the job cleared.
feedEvent InfoPV {1 20 22 900 300 0 0 120 100 cp 0 b8c6}
feedEvent InfoPV {2 20 22 900 300 0 0 120 -100 cp 0 g1f3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 300 cp 0 a7a6}
feedEvent InfoBestMove {}
pump
checkEq "the pass finished" [dict get [::reviewdriver::status] state] done
checkEq "the run began exactly one job" [llength $::begins] 1
checkEq "and finish cleared it" [::reviewprogress::job] ""

puts "\na time-capped pass whose cloud reply is deeper stops the search and settles"
# The cloud reply (depth 50) is deeper than the depth bound (18): cloudArrived
# stops the local search. The engine layer answers a stop with InfoReady and
# suppresses InfoBestMove, so the driver must treat InfoReady as the search
# ending or the pass hangs on that position (the "Reviewing position 1 of N"
# hang). The engine and cloud stubs above run the real StopGo -> InfoReady round
# trip here.
set ::sent {}
set ::cprogress {}
proc onCloudProgress {done total ply lines} { lappend ::cprogress [list $done $total] }
set cpositions {{1 {position startpos}} {2 {position startpos moves e2e4}}}
set ctoken [::reviewdriver::start $enginecfg $cpositions 3 {depth 18 movetime 900} onCloudProgress {} 1 standard]
feed InfoConfig {}
checkEq "a timed pass searches beside the query" [lindex $::sent end] \
    {send 20 Go {{position startpos} {{depth 18} {movetime 900}}}}
pump
checkEq "the deeper reply stops the search" [lindex $::sent end] {send 20 StopGo {}}
# The lines the verdict will use are the reply's, and they are what the pane is
# shown: a position the pre-pass answered is not a position the run left blank,
# and a pane left on the position before would show lines this run never
# considered. `shown` is the slot set publishLines hands the pane.
checkEq "the reply's lines become the lines the pane shows" \
    [lmap s [lsort -integer [dict keys [dict get $::reviewdriver::job($ctoken) shown]]] \
        {lrange [dict get $::reviewdriver::job($ctoken) shown $s] 0 1}] \
    {{50 20} {50 15} {50 10}}
feed InfoReady {}
checkEq "the stopped position settles and the next one searches" [lindex $::sent end] \
    {send 20 Go {{position startpos moves e2e4} {{depth 18} {movetime 900}}}}
checkEq "one position was settled" $::cprogress {{1 2}}

# ---------------------------------------------------------------------------
# A cancelled pass hands the engine window back (::reviewdriver::endRun)
# ---------------------------------------------------------------------------
#
# ::enginewin learns that a run is over from one place only: the board
# notification the driver sends when a run ends (::notify::PosChanged ->
# ::enginewin::reviewRefreshAll -> ::enginewin::reviewStatus), which writes the
# status line and lets go of ::reviewowner. The spy above swallows that
# notification, so this section installs the handler the app has
# (tcl/windows/engine.tcl) and counts the calls as it passes them on.
#
# Every cancelled exit has to reach it. The progress pane's Cancel calls
# ::reviewdriver::cancel directly - it has no window to go through - so a cancel
# that ends the run by hand leaves the window showing "Reviewing position N of
# M" with a live Cancel button over a pass that no longer exists, and the
# window's next press is refused because the run is still on the books.

# The cloud section above leaves a pass in flight with no run waiting for it:
# close it, and any job it still holds, or the first press below is refused with
# "already running a pass".
catch { ::reviewdriver::cancel 1 }
foreach token [array names ::reviewdriver::job] {
    catch { ::reviewdriver::stop $token 0 }
}
pump
set ::reviewdriver::pass {}
set ::reviewdriver::proseJob {}
set ::reviewdriver::state [::reviewdriver::blankState]
proc ::notify::PosChanged {args} {
    lappend ::notified [lindex $args 0]
    if {$::enginewin::reviewowner ne ""} {
        catch { ::enginewin::reviewRefreshAll }
    }
}

# The window's three facts, read the way ::enginewin::reviewRefresh reads them:
# the status line (the label's -textvariable), who owns the pass, and Cancel.
proc winCancelState {id} {
    dict get [::reviewui::buttons [::enginewin::reviewState $id]] cancel
}
proc windowHandedBack {id} {
    list $::enginewin::reviewstatus($id) $::enginewin::reviewowner \
        [winCancelState $id]
}
proc pressReview {id} {
    ::enginewin::reviewStart $id [::enginewin::reviewRunState $id]
}
# The first position of a five-ply game, answered: enough for a cancel to have
# something to stop.
proc searchOnce {} {
    feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
    feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
    feedEvent InfoBestMove {}
}
# The whole search, answered: the pass leaves `searching` on its own when the
# last position it queued has replied, which is where the write phase begins.
proc searchAll {} {
    feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
    for {set i 0} {$i < 12 && \
            [dict get [::reviewdriver::status] state] eq "searching"} {incr i} {
        feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
        feedEvent InfoPV {2 20 22 900 300 0 0 120 10 cp 0 d2d4 d7d5}
        feedEvent InfoBestMove {}
    }
}

fakeBoard {e2e4 e7e5 g1f3 b8c6}
::review::reset
set ::engines(list) [list \
    [list Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {} {}] \
    [list Verifier /usr/bin/verifier {} {} 0 0 {} 1 {} {}]]
set ::enginewin::engState(1) 1
set ::enginewin_lastengine(1) Stockfish
set ::enginewin::reviewstatus(1) ""
set ::enginewin::reviewowner ""

puts "\ncancelling during the search hands the window back"

set ::notified {}
set ::events {}
checkEq "the window starts a pass" [pressReview 1] 1
checkEq "and owns it" $::enginewin::reviewowner 1
searchOnce
checkEq "its status line follows the search" \
    [regexp {^Reviewing position 1 of [0-9]+$} $::enginewin::reviewstatus(1)] 1
checkEq "and its Cancel is live" [winCancelState 1] normal
set ::notified {}
checkEq "the pane's Cancel stops the pass" [::reviewdriver::cancel] 1
checkEq "the driver says it was cancelled" \
    [dict get [::reviewdriver::status] state] cancelled
checkEq "and nothing was written" [writesSoFar] {}
checkEq "the board was told once" [llength $::notified] 1
checkEq "the status line is empty" $::enginewin::reviewstatus(1) ""
checkEq "the window owns nothing" $::enginewin::reviewowner ""
checkEq "so its Cancel is disabled" [winCancelState 1] disabled
checkEq "a new review starts from the same window" [pressReview 1] 1
::enginewin::reviewCancel 1
pump

puts "\ncancelling while the verifier is pending hands the window back"

# A run with a verifier waits one event turn after the last search for
# ::reviewdriver::verifyAfterIdle, and Cancel has to see that wait: it is the
# verifyPending key runDone sets before it queues the turn. The second engine is
# a preset this session has, so the pass really carries the verifier.
checkEq "the verifier is a preset this session has" \
    [::review::setValue verifier Verifier] ""
set ::notified {}
set ::verifyStops {}
checkEq "the window starts a pass that asks for a second opinion" \
    [pressReview 1] 1
searchAll
checkEq "the pass is waiting on the verifier" \
    [dict get [::reviewdriver::status] state] writing
checkEq "and its Cancel is still live" [winCancelState 1] normal
set ::notified {}
checkEq "the pending-verify cancel is answered" [::reviewdriver::cancel] 1
checkEq "the pass is cancelled" \
    [dict get [::reviewdriver::status] state] cancelled
checkEq "nothing was left to verify" $::verifyStops {}
checkEq "the board was told once" [llength $::notified] 1
checkEq "the window is handed back" [windowHandedBack 1] [list "" "" disabled]
checkEq "and a new review starts from that window" [pressReview 1] 1
::enginewin::reviewCancel 1
pump

puts "\ncancelling during the verification hands the window back"

# The write phase's wait is the verifier's own search: the pass's job is gone,
# verifyToken names the second engine's search, and the run stays open (state
# writing) until ::reviewdriver::verifiedDone. The second engine is recorded, not
# driven - it is the cancel's own exit this case is about.
rename ::reviewverify::jobs ::reviewverify::jobsSaved
proc ::reviewverify::jobs {map results labels bookEnd} {
    return [list [list 2 1 [dict get $map positions 1] e2e4 great]]
}
rename ::reviewverify::stop ::reviewverify::stopSaved
proc ::reviewverify::stop {{which ""}} {
    lappend ::verifyStops $which
    return [::reviewverify::stopSaved $which]
}
set ::verifyStops {}
set ::notified {}
checkEq "the window starts a pass that will be verified" [pressReview 1] 1
searchAll
pump
checkEq "the pass is in its write phase" \
    [dict get [::reviewdriver::status] state] writing
checkEq "with a verification in flight" \
    [dict get $::reviewdriver::pass verifyToken] vtok
checkEq "and a Cancel still live" [winCancelState 1] normal
set ::notified {}
checkEq "the verify-cancel is answered" [::reviewdriver::cancel] 1
checkEq "the pass is cancelled" \
    [dict get [::reviewdriver::status] state] cancelled
checkEq "the verification was stopped by its own token" $::verifyStops vtok
checkEq "the board was told once" [llength $::notified] 1
checkEq "the window is handed back" [windowHandedBack 1] [list "" "" disabled]
checkEq "and a new review starts from that window" [pressReview 1] 1
::enginewin::reviewCancel 1
pump
rename ::reviewverify::stop ::reviewverify::stopSaved2
rename ::reviewverify::stopSaved ::reviewverify::stop
rename ::reviewverify::stopSaved2 {}
rename ::reviewverify::jobs ::reviewverify::jobsSaved2
rename ::reviewverify::jobsSaved ::reviewverify::jobs
rename ::reviewverify::jobsSaved2 {}

puts "\na finished review notifies the board exactly once"

# The write phase used to announce the labels and endRun announce again: one
# finished run, two notifications. The board notification is what hands the
# window back, so the count is the defect, not the redraw.
fakeBoard {e2e4 e7e5 g1f3 b8c6}
::review::reset
unset -nocomplain ::reviewopt(verifier)
set ::notified {}
set ::events {}
checkEq "a full pass starts from the window" [pressReview 1] 1
feedEvent InfoConfig {Threads 8 Hash 256 MultiPV 3}
feedEvent InfoPV {1 20 22 900 300 0 0 120 30 cp 0 e2e4 e7e5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 20 cp 0 d2d4 d7d5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 40 cp 0 c7c5}
feedEvent InfoPV {2 20 22 900 300 0 0 120 25 cp 0 e7e5 g1f3}
feedEvent InfoPV {3 20 22 900 300 0 0 120 10 cp 0 d7d5}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 50 cp 0 d2d4}
feedEvent InfoPV {2 20 22 900 300 0 0 120 40 cp 0 b1c3}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 -120 cp 0 e7e6}
feedEvent InfoBestMove {}
feedEvent InfoPV {1 20 22 900 300 0 0 120 800 cp 0 g8f6}
feedEvent InfoBestMove {}
pump
checkEq "the pass finished" [dict get [::reviewdriver::status] state] done
checkEq "and the board was told exactly once" [llength $::notified] 1
checkEq "with the whole game's text regenerated" [lindex $::notified 0] -pgn
checkEq "the window is handed back" [windowHandedBack 1] [list "" "" disabled]


puts "\na cloud reply that never arrives does not leave the pass waiting"

# A transport that starts and then says nothing. On Windows a Tcl handed a
# program it could not start hands back exactly that: a channel, no error, and no
# readable event ever. The depth-only pass would wait for that reply for ever -
# the review that stops on its first position and never moves (reported against
# the cloud pre-pass) - so the wait carries a deadline, and a position whose
# reply does not come is searched locally instead. The rest of the pass stops
# asking, because one dead transport is not worth fifteen seconds a position.
set ::queries 0
proc ::lichess_eval::cloudEvalAsync {fen variant mpv callback {group ""}} {
    incr ::queries
    return ""
}
# The time-capped pass above is still searching its second position; a second
# run cannot start beside it, so it is stopped first.
foreach stale [array names ::reviewdriver::job] {
    ::reviewdriver::stop $stale
}
pump
::reviewcloud::reset
set ::sent {}
set ::cprogress {}
set wpositions {{1 {position startpos}} {2 {position startpos moves e2e4}}}
set wtoken [::reviewdriver::start $enginecfg $wpositions 3 {depth 18 movetime {}} \
    onCloudProgress {} 1 standard]
feed InfoConfig {}
checkEq "the pass asked the cloud" $::queries 1
checkEq "and no search was started while it waits" \
    [lsearch -index 2 $::sent Go] -1
checkEq "and the wait carries a deadline" \
    [expr {[dict exists $::reviewdriver::job($wtoken) cloudTimer]}] 1
# The deadline passes: the position is searched locally and the cloud is done
# with for this pass.
::reviewdriver::cloudTimedOut $wtoken [list $wtoken 0]
checkEq "the deadline searches the position itself" [lindex $::sent end] \
    {send 20 Go {{position startpos} {{depth 18}}}}
checkEq "and the pass stops asking" [::reviewcloud::enabled] 0
checkEq "with the timeout on the record" \
    [dict get [::reviewdriver::status] cloudTimeouts] 1
feed InfoBestMove {}
checkEq "the next position is searched without a query" \
    [list $::queries [lindex $::sent end]] \
    {1 {send 20 Go {{position startpos moves e2e4} {{depth 18}}}}}
feed InfoBestMove {}
pump
checkEq "and the pass finishes" [dict get [::reviewdriver::status] state] done

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
