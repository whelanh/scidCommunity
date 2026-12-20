#!/usr/bin/env tclsh
# SPDX-License-Identifier: GPL-2.0-or-later
#
# eboard_driver.tcl -- an e-board driver run as a UCI engine.
#
#   tclsh tests/tcl/eboard_driver.tcl
#
# Graham O'Neill's e-board drivers (https://goneill.co.nz/chess) are UCI
# engines with three additions, the ones Scid vs. PC answers to: the driver
# names its author ("id author Graham ONeill") and waits for "eboardok"; the
# move a player makes on the board is the driver's bestmove; and "move start"
# and "move back [N]" move through the game.
#
# Part one runs a stand-in driver as a real process through ::engine::connect,
# so the handshake and the parser are tested over a pipe, as the real driver is
# talked to. Part two lifts the engine window's e-board procedures out of
# tcl/windows/engine.tcl (it cannot be sourced: it wants Tk) and checks what
# they do with a move, against stubs of the game and the board.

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

# ------------------------------------------------------------ the driver --
# A driver that says what Graham's does. With "plain" it is an ordinary engine
# that happens to print the same navigation lines, which must then mean nothing.
set driver {
    fconfigure stdout -buffering line
    set plain [expr {[lindex $argv 0] eq "plain"}]
    while {[gets stdin line] >= 0} {
        switch -glob -- $line {
            uci {
                # "slow": a driver still reaching its board when asked.
                if {[lindex $argv 0] eq "slow"} { after 2500 }
                puts "id name Stand-in board"
                if {!$plain} { puts "id author Graham ONeill" }
                puts "uciok"
            }
            isready { puts "readyok" }
            "go*" {
                puts "move back 2"
                puts "move start"
                puts "move back"
                # A remark in the form a test build used, which is not a
                # report, and then the board reporting what it holds once the
                # lit move has been made ("move done", driver 1.3.1).
                puts "info string rnbqkbnr/pppppppp/8/8/3P4/8/PPP1PPPP/RNBQKBNR"
                puts "move done rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR"
                # A full FEN would do as well: only its placement is read.
                puts "move done rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6 0 2"
                puts "bestmove e2e4"
            }
            quit { exit 0 }
        }
    }
}
set fh [file tempfile driverFile eboard_driver.tcl]
puts $fh $driver
close $fh

proc record {id msg} {
    lappend ::got($id) $msg
    # What ::enginewin::eboardIdentified does for a driver: the position on
    # the screen replaces the search queued before the handshake.
    if {[lindex $msg 0] eq "InfoConfig" && [::engine::state $id eboard 0]} {
        ::engine::send $id Go [list "position startpos" {}]
    }
    if {[lindex $msg 0] in {InfoConfig InfoBestMove}} {
        lappend ::wakeQueue($id) [lindex $msg 0]
        set ::wake($id) [lindex $msg 0]
    }
}
proc sent {id line} { lappend ::sent($id) $line }

# Wait for the next queued message, or give up: a hang would be a failure
# nobody sees. Queueing avoids losing InfoConfig when InfoBestMove arrives in
# the same readable burst.
proc waitFor {id} {
    while {![info exists ::wakeQueue($id)] || [llength $::wakeQueue($id)] == 0} {
        set ::wake($id) ""
        set timer [after 5000 [list set ::wake($id) timeout]]
        vwait ::wake($id)
        after cancel $timer
        if {$::wake($id) eq "timeout"} { return timeout }
    }
    set next [lindex $::wakeQueue($id) 0]
    set ::wakeQueue($id) [lrange $::wakeQueue($id) 1 end]
    return $next
}

proc run {id mode {protocols uci}} {
    set ::got($id) {}
    set ::sent($id) {}
    set ::wakeQueue($id) {}
    ::engine::setLogCmd $id "" [list sent $id]
    ::engine::connect $id [list record $id] [info nameofexecutable] \
        [list $::driverFile $mode] $protocols
    # What an engine window queues as it opens on a loaded game: a new game,
    # then - before the engine has said who it is - an Autoscan search of the
    # game's last position.
    ::engine::send $id NewGame [list analysis]
    ::engine::send $id Go [list "position startpos moves e2e4 e7e5" {{movetime 50}}]
    set r1 [waitFor $id]
    set r2 [waitFor $id]
    return [list $r1 $r2]
}

puts "a driver that names Graham as its author"
checkEq "the handshake and a search complete" [run eb board] {InfoConfig InfoBestMove}
check "scidCommunity answers eboardok" [expr {"eboardok" in $::sent(eb)}] $::sent(eb)
check "a driver is not sent ucinewgame (its \"NEW GAME\" prompt)" \
    [expr {"ucinewgame" ni $::sent(eb)}] $::sent(eb)
check "but still isready" [expr {"isready" in $::sent(eb)}] $::sent(eb)
checkEq "the search queued before the handshake is replaced by the screen's position" \
    [lsearch -all -inline -glob $::sent(eb) position*] {{position startpos}}
checkEq "the connection is marked as an e-board" [::engine::state eb eboard 0] 1
set nav [lmap m $::got(eb) { if {[lindex $m 0] ne "InfoEboard"} continue; lindex $m 1 }]
checkEq "move back N, move start, move back and the board's placement reach the window, in order" \
    $nav {{back 2} {start 1} {back 1} {placed rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR} {placed rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR}}
set best [lsearch -inline -index 0 $::got(eb) InfoBestMove]
checkEq "the board's move is the bestmove" [lindex $best 1 0] e2e4
::engine::close eb
checkEq "closing forgets the mark" [::engine::state eb eboard 0] 0

puts "\nan ordinary engine"
checkEq "the handshake and a search complete" [run pl plain] {InfoConfig InfoBestMove}
check "no eboardok is sent" [expr {"eboardok" ni $::sent(pl)}] $::sent(pl)
check "an engine is still sent ucinewgame" [expr {"ucinewgame" in $::sent(pl)}] $::sent(pl)
checkEq "and keeps its queued search" \
    [lsearch -all -inline -glob $::sent(pl) position*] {{position startpos moves e2e4 e7e5}}
checkEq "the connection is not an e-board" [::engine::state pl eboard 0] 0
checkEq "its move lines are not navigation" \
    [lsearch -all -inline -index 0 $::got(pl) InfoEboard] {}
::engine::close pl

# --------------------------------------------------------- the window --
set fh [open [file join $root tcl windows engine.tcl] r]
set ::lines [split [read $fh] "\n"]
close $fh

proc lift {anchor} {
    set start [lsearch -exact $::lines $anchor]
    if {$start < 0} { check "found: $anchor" 0; return 0 }
    set text ""
    for {set i $start} {$i < [llength $::lines]} {incr i} {
        append text [lindex $::lines $i] "\n"
        if {[info complete $text]} break
    }
    eval $text
    return 1
}

namespace eval ::enginewin {}
namespace eval ::utils::sound {}
namespace eval ::move {}

puts "\nthe engine window"
check "isEboard is lifted" [lift "proc ::enginewin::isEboard \{id\} \{"]
check "eboardMove is lifted" [lift "proc ::enginewin::eboardMove \{id move position onScreen\} \{"]
check "eboardNav is lifted" [lift "proc ::enginewin::eboardNav \{id cmd count\} \{"]
check "playSearchLimits is lifted" [lift "proc ::enginewin::playSearchLimits \{id\} \{"]
check "analyzeMainLine is lifted" [lift "proc ::enginewin::analyzeMainLine \{id\} \{"]
check "protocolFor is lifted" [lift "proc ::enginewin::protocolFor \{uci\} \{"]
check "eboardCancelGuide is lifted" [lift "proc ::enginewin::eboardCancelGuide \{id\} \{"]
check "eboardPlaced is lifted" [lift "proc ::enginewin::eboardPlaced \{id placement\} \{"]
check "eboardPosAnnotated is lifted" [lift "proc ::enginewin::eboardPosAnnotated \{\} \{"]
check "eboardGuideStep is lifted" [lift "proc ::enginewin::eboardGuideStep \{id placement \{deadline \"\"\} \{gen \"\"\}\} \{"]
check "eboardIdentified is lifted" [lift "proc ::enginewin::eboardIdentified \{id\} \{"]

puts "\nwhen the engine says who it is"
set ::resent {}
proc ::enginewin::onPosChanged {{ids ""} {pgn ""}} { lappend ::resent $ids }
set ::engconn(state_7) {eboard 1}
set ::engconn(state_8) {}
::enginewin::eboardIdentified 7
::enginewin::eboardIdentified 8
checkEq "a driver is sent the position on the screen again; an engine is not" $::resent 7

check "eboardEngines is lifted" [lift "proc ::enginewin::eboardEngines \{\} \{"]
puts "\nwhich presets are running as a board"
namespace eval ::enginecfg {}
array set ::enginewin::engState {7 run 8 run}
set ::enginecfg::engConfig_7 [list "Chessnut Pro" /x/NUT_eng-1.0]
set ::enginecfg::engConfig_8 [list "Stockfish 19" /x/stockfish]
checkEq "the driver's preset, not the engine's" [::enginewin::eboardEngines] [list "Chessnut Pro"]
array unset ::enginewin::engState
unset ::enginecfg::engConfig_7 ::enginecfg::engConfig_8


puts "\nthe protocol a preset is spoken to in"
checkEq "a preset marked UCI: UCI only" [::enginewin::protocolFor 1] uci
checkEq "a preset marked xboard: xboard" [::enginewin::protocolFor 0] xboard
checkEq "a network preset" [::enginewin::protocolFor 2] network
checkEq "a new preset: UCI, then xboard if that goes unanswered" \
    [::enginewin::protocolFor ""] {uci xboard}
# A driver slow to answer "uci" (2.5 s, past the 2 s the fallback waits)
# completes the handshake as UCI and is never sent xboard's commands.
checkEq "a slow driver marked UCI completes its handshake" \
    [run slow slow [::enginewin::protocolFor 1]] {InfoConfig InfoBestMove}
check "and is not sent xboard" [expr {"xboard" ni $::sent(slow)}] $::sent(slow)
checkEq "and is answered eboardok" [::engine::state slow eboard 0] 1
::engine::close slow
file delete $driverFile
check "playToggle is lifted" [lift "proc ::enginewin::playToggle \{id\} \{"]

# Window 1 is an e-board connection, as ::uci::parseline would have marked it.
set ::engconn(state_1) {eboard 1}

# Stubs: the game is a position string; a move added appends to it.
set ::following 1
set ::connected 1
proc ::engine::connected {id} { return $::connected }
proc ::enginewin::stateFollow {id} { return $::following }
proc ::enginewin::playActive {id} { return 0 }
proc ::enginewin::onPosChanged {{ids ""} {pgn ""}} { lappend ::log resend }
proc ::utils::sound::PlaySound {s} { lappend ::log $s }
proc sc_game {sub} { return $::pos }
proc addMoveUCI {move} {
    lappend ::log "add $move"
    if {!$::legal} { return 0 }
    append ::pos " $move"
    return 1
}
proc ::move::Start {} { lappend ::log start; set ::pos "position startpos" }
proc ::move::Back {n} { lappend ::log "back $n"; if {$::canGoBack} { set ::pos "back" } }

proc fresh {} {
    set ::log {}
    set ::pos "position startpos"
    set ::legal 1
    set ::canGoBack 1
    set ::following 1
    set ::connected 1
}

fresh
::enginewin::eboardMove 1 e2e4 "position startpos" 1
checkEq "a legal board move goes in as a mouse move would, and nothing else" $::log {{add e2e4}}

fresh
set ::legal 0
::enginewin::eboardMove 1 e2e5 "position startpos" 1
checkEq "an illegal one sounds the alert and the position is sent again" \
    $::log {{add e2e5} sound_alert resend}

fresh
::enginewin::eboardMove 1 e2e4 "position startpos" 0
checkEq "an answer for another position is not played; the driver is asked again" \
    $::log {resend}

fresh
set ::pos "position startpos moves d2d4"
::enginewin::eboardMove 1 e2e4 "position startpos" 1
checkEq "nor is one the game has moved on from" $::log {resend}

fresh
::enginewin::eboardMove 1 0000 "position startpos" 1
checkEq "a null answer is not a move" $::log {resend}

fresh
set ::following 0
::enginewin::eboardMove 1 e2e4 "position startpos" 1
::enginewin::eboardNav 1 start 1
checkEq "a paused or locked window takes nothing from the board" $::log {}

fresh
set ::connected 0
::enginewin::eboardMove 1 e2e4 "position startpos" 1
checkEq "nor does a closed connection" $::log {}

fresh
set ::pos "position startpos moves e2e4 e7e5"
::enginewin::eboardNav 1 back 2
checkEq "move back N goes back N" $::log {{back 2}}

fresh
set ::canGoBack 0
::enginewin::eboardNav 1 back 1
checkEq "at the start, the position is sent again so the driver is not left waiting" \
    $::log {{back 1} resend}

fresh
set ::pos "position startpos moves e2e4"
::enginewin::eboardNav 1 start 1
checkEq "move start goes to the start" $::log {start}

fresh
set ::pos "position startpos moves e2e4"
set ::enginewin::pgnviewer(1) 2
::enginewin::eboardNav 1 back 1
::enginewin::eboardNav 1 start 1
checkEq "a PGN viewer's pane does not move the main game" $::log {}
unset ::enginewin::pgnviewer(1)

puts "\nguided replay: the board reports the lit move made"
proc ::move::Forward {} { lappend ::log forward }
set ::fen "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1"
proc sc_pos {sub} { return $::fen }
set e4 rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR
set ::enginewin::eboardGuide 1
set ::enginewin::eboardGuidePause 0
set ::enginewin::eboardGuidePauseAnnotated 1
set ::enginewin::eboardSoundPollMs 100
set ::enginewin::eboardSoundWaitCapMs 5000

fresh
::enginewin::eboardNav 1 placed $e4
checkEq "the board holds the position on the screen: on to the next move" $::log {forward}

fresh
::enginewin::eboardNav 1 placed rnbqkbnr/pppppppp/8/8/3P4/8/PPP1PPPP/RNBQKBNR
checkEq "a piece on another square: nothing" $::log {}

fresh
set ::enginewin::eboardGuide 0
::enginewin::eboardNav 1 placed $e4
checkEq "guided replay switched off: nothing" $::log {}
set ::enginewin::eboardGuide 1

fresh
set ::following 0
::enginewin::eboardNav 1 placed $e4
checkEq "a paused or locked window: nothing" $::log {}

fresh
set ::enginewin::pgnviewer(1) 2
::enginewin::eboardNav 1 placed $e4
checkEq "a PGN viewer's pane: nothing" $::log {}
unset ::enginewin::pgnviewer(1)

# jottojott (#658): "one is rushed through a game". A pause before the next
# move is lit gives time to think.
puts "\nguided replay with a pause"
proc settle {ms} { after $ms set ::settled 1; vwait ::settled }
set ::enginewin::eboardGuidePause 0.2

fresh
::enginewin::eboardNav 1 placed $e4
checkEq "not at once" $::log {}
settle 400
checkEq "but after the pause" $::log {forward}

fresh
::enginewin::eboardNav 1 placed $e4
set ::fen "rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6 0 2"
settle 400
checkEq "the screen moved on during the pause: nothing" $::log {}
set ::fen "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1"

fresh
::enginewin::eboardNav 1 placed $e4
set ::enginewin::eboardGuide 0
settle 400
checkEq "switched off during the pause: nothing" $::log {}
set ::enginewin::eboardGuide 1

fresh
::enginewin::eboardNav 1 placed $e4
settle 100
::enginewin::eboardNav 1 placed $e4
settle 400
checkEq "a second report restarts the pause: one step, not two" $::log {forward}

fresh
set ::enginewin::eboardGuidePause ""
::enginewin::eboardNav 1 placed $e4
checkEq "an empty pause is no pause" $::log {forward}
set ::enginewin::eboardGuidePause 0

puts "\nguided replay: annotated moves and cue playback"
set ::nags {}
set ::comment ""
proc sc_pos {sub} {
    switch -- $sub {
        fen { return $::fen }
        getNags { return $::nags }
        getComment { return $::comment }
    }
    return ""
}
# Lift ::utils::sound::nagCue and ::utils::sound::CuesFor from sound.tcl.
namespace eval ::utils::sound {}
set ::scidShareDir $root
set sndFh [open [file join $root tcl utils sound.tcl] r]
set ::sndLines [split [read $sndFh] "\n"]
close $sndFh
set nagStart [lsearch -exact $::sndLines "array set ::utils::sound::nagCue \{"]
check "nagCue is lifted from sound.tcl" [expr {$nagStart >= 0}]
if {$nagStart >= 0} {
    set nagText ""
    for {set i $nagStart} {$i < [llength $::sndLines]} {incr i} {
        append nagText [lindex $::sndLines $i] "\n"
        if {[info complete $nagText]} break
    }
    eval $nagText
}
set cueStart [lsearch -exact $::sndLines "proc ::utils::sound::CuesFor \{nags comment\} \{"]
check "CuesFor is lifted from sound.tcl" [expr {$cueStart >= 0}]
if {$cueStart >= 0} {
    set cueText ""
    for {set i $cueStart} {$i < [llength $::sndLines]} {incr i} {
        append cueText [lindex $::sndLines $i] "\n"
        if {[info complete $cueText]} break
    }
    eval $cueText
}
set ::cuePending 0
proc ::utils::sound::CuePending {} { return $::cuePending }
set ::enginewin::eboardGuidePause 0
set ::enginewin::eboardGuidePauseAnnotated 1
set ::enginewin::eboardSoundPollMs 25
set ::enginewin::eboardSoundWaitCapMs 120

fresh
set ::nags {}
set ::comment {[%clk 0:05:00] [%eval +0.35]}
::enginewin::eboardNav 1 placed $e4
checkEq "clock/eval-only comment does not stop guided replay" $::log {forward}

fresh
set ::nags {}
set ::comment "A sharp idea."
::enginewin::eboardNav 1 placed $e4
checkEq "human comment stops guided replay when enabled" $::log {}

fresh
set ::nags {!}
set ::comment ""
::enginewin::eboardNav 1 placed $e4
checkEq "NAG mark stops guided replay when enabled" $::log {}

fresh
set ::enginewin::eboardGuidePauseAnnotated 0
::enginewin::eboardNav 1 placed $e4
checkEq "annotated move advances when stop-on-annotated is off" $::log {forward}

fresh
set ::cuePending 1
::enginewin::eboardNav 1 placed $e4
checkEq "waits while an annotation cue is playing" $::log {}
after 40 { set ::cuePending 0 }
settle 120
checkEq "advances once the cue finishes" $::log {forward}

fresh
set ::cuePending 1
::enginewin::eboardNav 1 placed $e4
checkEq "still waiting before cap" $::log {}
settle 200
checkEq "advances after bounded timeout cap even if cue stays pending" $::log {forward}
set ::cuePending 0

fresh
set ::cuePending 1
::enginewin::eboardNav 1 placed $e4
set ::fen "rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6 0 2"
after 40 { set ::cuePending 0 }
settle 120
checkEq "screen moved on while waiting for cue: nothing" $::log {}
set ::fen "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1"

fresh
set ::cuePending 1
::enginewin::eboardNav 1 placed $e4
set oldGen $::enginewin::guideGen(1)
::enginewin::eboardCancelGuide 1
after 40 { set ::cuePending 0 }
settle 120
checkEq "game switched at same placement while waiting for cue: cancelled" $::log {}
::enginewin::eboardGuideStep 1 $e4 "" $oldGen
checkEq "stale queued callback with old generation: ignored" $::log {}
set ::cuePending 0
set ::enginewin::eboardGuidePauseAnnotated 1
set ::nags {}
set ::comment ""

puts "\nAutoscan and Play from here"
# Autoscan is on by default ({{movetime 50}}): for an engine it searches the
# main line's unevaluated positions. For an e-board each would be a position
# shown on the board with a 50 ms limit.
set ::sentGo {}
proc ::engine::send {id msg {data ""}} { lappend ::sentGo [list $id $msg $data] }
proc ::enginewin::stateLocked {id} { return 0 }
set ::enginewin_autorun(1) {{movetime 50}}
set ::enginewin_autorun(9) {{movetime 50}}
set ::engconn(state_9) {}
foreach id {1 9} {
    set ::enginewin::m_(mainLine,$id) {{position startpos} {position startpos moves e2e4}}
    set ::enginewin::pv_(depths,$id) [dict create]
    set ::enginewin::pv_(seeded,$id) [dict create]
    set ::enginewin::pv_(postponed,$id) ""
}
checkEq "Autoscan does not walk an e-board through the game" [::enginewin::analyzeMainLine 1] 0
checkEq "and sends it nothing" $::sentGo {}
checkEq "an engine still scans" [::enginewin::analyzeMainLine 9] 1
checkEq "with its time limit" [lindex $::sentGo 0 2 1] {{movetime 50}}

set ::dialogAsked 0
proc ::enginewin::playDialog {id} { incr ::dialogAsked; return 0 }
proc ::enginewin::playBusy {id} { return 0 }
set ::following 0
::enginewin::playToggle 1
checkEq "Play from here is not offered on an e-board" $::dialogAsked 0
::enginewin::playToggle 9
checkEq "but is on an engine" $::dialogAsked 1

puts "\nwhich windows drive a board"
set ::engconn(state_7) {eboard 1}
set ::engconn(state_8) {}
proc ::engine::state {id field {default ""}} {
    if {![info exists ::engconn(state_$id)] || ![dict exists $::engconn(state_$id) $field]} {
        return $default
    }
    return [dict get $::engconn(state_$id) $field]
}
checkEq "an e-board connection" [::enginewin::isEboard 7] 1
checkEq "an engine" [::enginewin::isEboard 8] 0
set ::enginewin::pgnviewer(7) 3
checkEq "a PGN viewer's engine pane does not" [::enginewin::isEboard 7] 0
unset ::enginewin::pgnviewer(7)

set ::enginewin::depth(7) 20
set ::enginewin::movetime(7) 5000
checkEq "an e-board search has no limits: the player takes the time they take" \
    [::enginewin::playSearchLimits 7] {depth {} movetime {}}
set ::enginewin::depth(8) 20
set ::enginewin::movetime(8) 5000
checkEq "an engine keeps its own" [::enginewin::playSearchLimits 8] {depth 20 movetime 5000}

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
