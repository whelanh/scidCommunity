#!/usr/bin/env tclsh
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# engine_reply.tcl -- a reply survives the callback that closes its engine.
#
#   tclsh tests/tcl/engine_reply.tcl
#
# The one-shot connections (the threat probe, the verifier) open an engine, send
# one search and close the connection from inside the callback that receives the
# answer. ::engine::reply invoked that callback first and then walked the
# connection's client list -- which the callback's ::engine::close had already
# unset. The failure was invisible at the call site: the message had been
# delivered, so it surfaced as a stray background error.
#
# The engine side and the client side are real sockets, not stubs, because the
# contract is about what happens to a channel that close has shut: chan event,
# chan puts and chan close must all behave as they do against a live engine.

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
proc checkEq {label got want {detail ""}} {
    if {$detail eq ""} { set detail "got '$got' want '$want'" }
    check $label [expr {$got eq $want}] $detail
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl enginecomm.tcl]

# A connected pair of sockets. ::engine::close calls chan event on the engine
# side, and only a socket supports it; a pipe write end answers "channel is not
# readable" before the path under test is reached.
proc socketPair {} {
    set ::accepted ""
    set server [socket -server {apply {{chan addr port} {set ::accepted $chan}}} \
        -myaddr 127.0.0.1 0]
    set port [lindex [chan configure $server -sockname] 2]
    set client [socket 127.0.0.1 $port]
    vwait ::accepted
    chan close $server
    return [list $client $::accepted]
}

# Build the connection record ::engine::close and ::engine::destroy_ expect.
# Two independent socket pairs: the first is the engine link, the second is the
# network client's link, so what the client was sent can be read back from the
# far end. Returns the id.
proc newConn {id callback} {
    lassign [socketPair] engineSide enginePeer
    lassign [socketPair] clientSide clientPeer
    # A socket is fully buffered by default; a reply the test cannot read until
    # the channel closes would make the echo assertion untestable.
    chan configure $clientSide -buffering line
    set ::engconn(protocol_$id) uci
    set ::engconn(callback_$id) $callback
    set ::engconn(channel_$id) $engineSide
    set ::engconn(serverchannel_$id) {}
    set ::engconn(netclients_$id) [list [list $clientSide 127.0.0.1 1]]
    set ::engconn(waitReply_$id) {}
    set ::engconn(sendQueue_$id) {}
    set ::engconn(options_$id) {}
    # ::engine::connect requires the log hooks to exist before it opens a
    # connection, and rawsend reads logSend_ unconditionally on close.
    set ::engconn(logSend_$id) ""
    set ::enginePeer($id) $enginePeer
    set ::clientPeer($id) $clientPeer
    return $id
}

# What the network client was sent, or "" when it was closed without a write.
# The read yields first: a non-blocking gets on the loopback arrives one event
# later even though the write has already returned.
proc clientSaw {id} {
    set clientSide $::clientPeer($id)
    chan configure $clientSide -blocking 0
    after 100
    return [string trim [read $clientSide]]
}

# A parser that recognises one line, the way ::uci::parseline does for a
# bestmove: it stores the move and asks ::engine::onMessages_ to finish the
# reply. Kept as named procs because onMessages_ calls the value as a command
# prefix.
proc engine_reply_parseBest {id line} {
    set ::engconn(InfoBestMove_$id) {e2e4}
    return 1
}
proc engine_reply_noStop {id} { return }
proc engine_reply_closeOnSend {id} { ::engine::close $id }

puts "\na callback that closes the engine"

set ::seen ""
newConn rp [list apply {{msg} {
    set ::seen $msg
    ::engine::close rp
}}]
set rc [catch {::engine::reply rp {InfoBestMove {e2e4}}} err]
checkEq "the reply does not raise" $rc 0 $err
checkEq "and the callback still sees the message" $::seen {InfoBestMove {e2e4}}
check "the connection is torn down" [expr {![info exists ::engconn(channel_rp)]}]
checkEq "and no client is written to after the close" [clientSaw rp] ""

puts "\nclosing twice"

set rc [catch {::engine::close rp} err]
checkEq "a second close is a no-op" $rc 0 $err

puts "\nan ordinary reply, engine left open"

set ::seen ""
newConn rp2 [list apply {{msg} {set ::seen $msg}}]
set rc [catch {::engine::reply rp2 {InfoBestMove {d2d4}}} err]
checkEq "the reply does not raise" $rc 0 $err
checkEq "the callback sees the message" $::seen {InfoBestMove {d2d4}}
checkEq "and the client is echoed, unchanged" [clientSaw rp2] {InfoBestMove {d2d4}}
check "the connection survives" [expr {[info exists ::engconn(channel_rp2)]}]

puts "\nno clients at all"

set ::seen ""
newConn rp3 [list apply {{msg} {set ::seen $msg}}]
chan close [lindex $::engconn(netclients_rp3) 0 0]
set ::engconn(netclients_rp3) {}
set rc [catch {::engine::reply rp3 {InfoReady {}}} err]
checkEq "no clients is not an error" $rc 0 $err
checkEq "and the callback still runs" $::seen {InfoReady {}}

puts "\ndestroy_ with a local reply whose callback closes too"

set ::seen ""
newConn rp4 [list apply {{msg} {
    set ::seen $msg
    catch {::engine::close rp4}
}}]
set rc [catch {::engine::destroy_ rp4 {InfoDisconnected {}}} err]
checkEq "destroy_ does not raise" $rc 0 $err
checkEq "and the local reply reaches the callback" $::seen {InfoDisconnected {}}

puts "\na callback that closes from the message loop"

# The guard in reply is not enough on its own: the reader owns the line it just
# replied to. Before this check ::engine::onMessages_ unset the Info* key
# destroy_ had already removed and re-armed the fileevent on a closed channel.
set ::seen ""
newConn rp5 [list apply {{msg} {
    set ::seen $msg
    ::engine::close rp5
}}]
set ::engconn(parselinerp5) engine_reply_parseBest
set ::engconn(logRecv_rp5) ""
set ::engconn(waitReply_rp5) "Go"
set ::engconn(StopGorp5) [list engine_reply_noStop rp5]
puts $::enginePeer(rp5) "bestmove e2e4"
flush $::enginePeer(rp5)
after 50
set rc [catch {::engine::onMessages_ rp5 $::engconn(channel_rp5)} err]
checkEq "the message loop does not raise" $rc 0 $err
checkEq "and the callback sees the message" $::seen {InfoBestMove e2e4}
check "the connection is torn down" [expr {![info exists ::engconn(channel_rp5)]}]

puts "\na callback that closes from done_'s own reply"

set ::seen ""
newConn rp6 [list apply {{msg} {
    set ::seen $msg
    ::engine::close rp6
}}]
set ::engconn(waitReply_rp6) "NewGame"
set rc [catch {::engine::done_ rp6} err]
checkEq "done_ does not raise" $rc 0 $err
checkEq "and the callback sees the reply" $::seen {InfoReady {}}
check "the connection is torn down" [expr {![info exists ::engconn(channel_rp6)]}]
# The timer for a connection that closed is still queued in some paths; a
# done_ for an engine that is gone is a no-op rather than an array error.
set rc [catch {::engine::done_ rp6} err]
checkEq "a done_ for a closed engine is a no-op" $rc 0 $err

puts "\na replacement connection is not the one the reader owns"

newConn rp7 [list apply {{msg} {}}]
set oldChan $::engconn(channel_rp7)
lassign [socketPair] newEngine newPeer
set ::engconn(channel_rp7) $newEngine
checkEq "a replaced channel is not the one open under the id" \
    [::engine::open_ rp7 $oldChan] 0
checkEq "and the id is open on the new channel" \
    [::engine::open_ rp7 $newEngine] 1

puts "\ndone_ leaves a replacement connection's own handshake alone"

set ::seen ""
newConn rp8 [list apply {{msg} {
    set ::seen $msg
    ::engine::close rp8
    # The callback reconnects the same id, as a send hook or a one-shot could.
    lassign [socketPair] e p
    set ::engconn(channel_rp8) $e
    set ::engconn(waitReply_rp8) "hello"
    set ::engconn(sendQueue_rp8) {}
}}]
set ::engconn(waitReply_rp8) "NewGame"
set rc [catch {::engine::done_ rp8} err]
checkEq "done_ does not raise when the callback reconnects" $rc 0 $err
checkEq "and the replacement keeps its own handshake" \
    $::engconn(waitReply_rp8) "hello"
checkEq "and its queue is untouched" $::engconn(sendQueue_rp8) ""

puts "\na send hook that closes the engine"

set ::seen ""
newConn rp9 [list apply {{msg} {set ::seen $msg}}]
set ::engconn(StopGorp9) [list engine_reply_noStop rp9]
set ::engconn(Gorp9) [list engine_reply_closeOnSend rp9]
set ::engconn(sendQueue_rp9) [list [list Go {}]]
set rc [catch {::engine::done_ rp9} err]
checkEq "done_ does not raise when the Go send closes the engine" $rc 0 $err
checkEq "and no InfoGo reply is attempted" $::seen ""
set rc [catch {::engine::reply rp9 {InfoReady {}}} err]
checkEq "a reply to a closed engine is a no-op" $rc 0 $err

puts "\na burst of lines leaves room for the idle loop"

# Each line takes longer than a slice, as a score graph redrawn for each does.
proc engine_reply_slowLine {id line} {
    after 15
    lappend ::lines $line
    return 0
}
set ::lines {}
set ::drawnAfter ""
newConn rp10 [list apply {{msg} {}}]
chan configure $::engconn(channel_rp10) -blocking 0
set ::engconn(parselinerp10) engine_reply_slowLine
set ::engconn(logRecv_rp10) ""
foreach n {1 2 3 4 5 6} { puts $::enginePeer(rp10) "info $n" }
flush $::enginePeer(rp10)
after 50
after idle {set ::drawnAfter [llength $::lines]}
chan event $::engconn(channel_rp10) readable [list ::engine::onMessages_ rp10 $::engconn(channel_rp10)]
set deadline [after 5000 {set ::lines timeout}]
while {[llength $::lines] < 6 && $::lines ne "timeout"} { vwait ::lines }
after cancel $deadline
check "a redraw comes before the last line" \
    [expr {$::drawnAfter ne "" && $::drawnAfter < 6}] "after '$::drawnAfter' lines"
checkEq "and every line is read, in order" $::lines \
    {{info 1} {info 2} {info 3} {info 4} {info 5} {info 6}}
# Closed with a slice still to come.
set ::engconn(StopGorp10) [list engine_reply_noStop rp10]
set ::bgerrors 0
proc bgerror {msg} { incr ::bgerrors; puts "background error: $msg" }
puts $::enginePeer(rp10) "info 7\ninfo 8"
flush $::enginePeer(rp10)
vwait ::lines
::engine::close rp10
after 50 {set ::tick 1}
vwait ::tick
checkEq "closing between two slices raises nothing" $::bgerrors 0

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
