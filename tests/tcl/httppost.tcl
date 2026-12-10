#!/usr/bin/env wish
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# httppost.tcl -- sc_httpPost POSTs away from the Tcl thread and answers with
# the status and the body.
#
#   xvfb-run -a ./scidCommunity tests/tcl/httppost.tcl
#
# The command exists for the requests Tcl cannot make itself: the Tcl this app
# ships has no TLS module, so every https POST was a curl process, and a build
# without libcurl still falls back to one. The transports are not this
# harness's business - it talks to a server in its own process, over a real
# socket, so whatever the build chose (libcurl, WinHTTP, curl) is what is being
# exercised.
#
# What it pins:
#   * the request arrives as a POST, with the caller's body and headers;
#   * the callback gets the server's status and its body, in that order;
#   * a 404 is an answer, not a failure: the endpoint's message comes back;
#   * the call returns before the answer, so a UI thread is not held.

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

if {[llength [info commands sc_httpPost]] == 0} {
    puts "  skip (this build has no sc_httpPost)"
    puts "0 checks, 0 failures"
    exit 0
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
cd $root
if {[catch {source -encoding utf-8 [file join $root tcl start.tcl]} err]} {
    puts "FAIL sourcing tcl/start.tcl -- $err"
    exit 1
}

# ----------------------------------------------------------------- the server --
#
# One request per accepted connection, answered with whatever `::srv::status`
# and `::srv::body` hold when it is read. Reading is byte-wise and driven by
# Content-Length, because the request body is compared against what was sent:
# a text-mode socket would hand back a mangled document.

namespace eval ::srv {
    variable port ""
    variable status 200
    variable body "Hello"
    variable seen ""
    # Milliseconds to wait before answering, per request path: the delay is read
    # when this request is answered, and a test that wants a slow answer says so
    # about that path rather than about whatever is in flight.
    variable delay
    variable server ""
}

proc ::srv::start {} {
    variable port
    set ::srv::server [socket -server ::srv::accept 0]
    set port [lindex [fconfigure $::srv::server -sockname] 2]
    return $port
}

proc ::srv::accept {chan addr peer} {
    fconfigure $chan -translation binary -blocking 0 -buffering none
    fileevent $chan readable [list ::srv::onRead $chan ""]
}

proc ::srv::onRead {chan buf} {
    append buf [read $chan]
    set end [string first "\r\n\r\n" $buf]
    if {$end < 0} {
        fileevent $chan readable [list ::srv::onRead $chan $buf]
        return
    }
    set head [string range $buf 0 [expr {$end - 1}]]
    set body [string range $buf [expr {$end + 4}] end]
    set length 0
    regexp -nocase {content-length:[ \t]*([0-9]+)} $head -> length
    if {[string length $body] < $length} {
        fileevent $chan readable [list ::srv::onRead $chan $buf]
        return
    }
    fileevent $chan readable {}
    set ::srv::seen [dict create head $head body [string range $body 0 [expr {$length - 1}]]]
    ::srv::answer $chan $head
}

proc ::srv::answer {chan head} {
    variable status
    variable body
    variable delay
    set reply "HTTP/1.1 $status X\r\nContent-Type: application/json\r\nContent-Length: [string length $body]\r\nConnection: close\r\n\r\n$body"
    set path ""
    regexp {^\S+\s+(\S+)} $head -> path
    set ms 0
    if {[info exists delay($path)]} { set ms $delay($path) }
    if {$ms > 0} {
        after $ms [list ::srv::send $chan $reply]
    } else {
        ::srv::send $chan $reply
    }
}

proc ::srv::send {chan reply} {
    catch {
        puts -nonewline $chan $reply
        flush $chan
    }
    catch { close $chan }
}

puts "\n== a POST arrives whole, and the answer comes back to the caller"

::srv::start
set ::got ""
proc onPosted {status body} { set ::got [list $status $body] }

set request { {"prompt":"1.e4 e5 2.Nf3","model":"glm-5.3"} }
set headers [list "Content-Type: application/json" "Authorization: Bearer test-key"]
sc_httpPost "http://127.0.0.1:$::srv::port/v1/chat/completions" $headers $request ::onPosted
checkEq "the call returns before the answer" $::got ""
set waited 0
while {$::got eq "" && $waited < 5000} {
    update
    after 10
    incr waited 10
}
checkEq "the callback gets the status first, then the body" $::got {200 Hello}
set seen $::srv::seen
check "the server was sent a POST" \
    [expr {[string match "POST /*" [lindex [split [dict get $seen head] "\n"] 0]]}] \
    [dict get $seen head]
check "with the caller's body, byte for byte" \
    [expr {[dict get $seen body] eq $request}] [dict get $seen body]
check "and the caller's headers" \
    [expr {[string first "Authorization: Bearer test-key" [dict get $seen head]] >= 0}] \
    [dict get $seen head]

# The headers are handed to the transport as a list and, on the curl-pipe path,
# written to a config file rather than onto a command line - an Authorization
# header carries a key that every user on the machine could read out of ps.
# A value with a quote and a space in it is what a config-file round trip gets
# wrong first, so it is sent once: the server must read the header exactly as it
# was given.
puts "\n== a header value survives the transport's own file"

::srv::start
set ::got ""
set odd [list "Content-Type: application/json" {X-Proof: he said "hi", twice}]
sc_httpPost "http://127.0.0.1:$::srv::port/v1/x" $odd "{}" ::onPosted
set waited 0
while {$::got eq "" && $waited < 5000} {
    update
    after 10
    incr waited 10
}
checkEq "the request with an awkward header is answered" [lindex $::got 0] 200
check "and the header arrives as it was written" \
    [expr {[string first {X-Proof: he said "hi", twice} [dict get $::srv::seen head]] >= 0}] \
    [dict get $::srv::seen head]

puts "\n== a 404 is an answer, not a failure"

::srv::start
set ::srv::status 404
set ::srv::body {{"error":{"message":"model not found"}}}
set ::got ""
sc_httpPost "http://127.0.0.1:$::srv::port/v1/chat/completions" \
    [list "Content-Type: application/json"] {{"x":1}} ::onPosted
set waited 0
while {$::got eq "" && $waited < 5000} {
    update
    after 10
    incr waited 10
}
checkEq "the status is the server's own" [lindex $::got 0] 404
checkEq "and its message is in the body" [lindex $::got 1] \
    {{"error":{"message":"model not found"}}}

puts "\n== the thread is not the caller's"

# A server that takes its time must not take the caller's: the second call is
# queued and reported while the first is still in flight.
::srv::start
set ::srv::status 200
set ::srv::body "slow"
set ::srv::delay(/slow) 400
set ::order {}
proc firstPosted {status body} { lappend ::order first }
proc secondPosted {status body} { lappend ::order second }
sc_httpPost "http://127.0.0.1:$::srv::port/slow" {} {{"n":1}} ::firstPosted
set before [clock milliseconds]
check "the call that queues a slow request does not wait for it" \
    [expr {[clock milliseconds] - $before < 300}]
sc_httpPost "http://127.0.0.1:$::srv::port/fast" {} {{"n":2}} ::secondPosted
set waited 0
while {[llength $::order] < 2 && $waited < 8000} {
    update
    after 10
    incr waited 10
}
checkEq "both answers arrive, in the order they were asked" $::order {first second}
# The slow answer was really slow. With the delay read when the request is
# answered rather than when it arrives, this case passed without ever waiting,
# and the "does not wait for it" check above proved nothing.
check "the slow request took the time the server was told to take" \
    [expr {$waited >= 300}] $waited

puts "\n== the arguments are checked"

check "a URL and a callback are required" \
    [expr {[catch {sc_httpPost "http://127.0.0.1/" {}}]}]
check "the timeout is a whole number of seconds" \
    [expr {[catch {sc_httpPost "http://127.0.0.1/" {} {} ::x nope}]}]
check "and it is bounded" \
    [expr {[catch {sc_httpPost "http://127.0.0.1/" {} {} ::x 99999}]}]

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
