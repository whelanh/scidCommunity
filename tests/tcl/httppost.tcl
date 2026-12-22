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
    # Every request's head, by path: a redirect test asks what the second hop
    # carried, and both hops arrive on this one server.
    variable heads [dict create]
    # Extra header lines for every answer, which is how a redirect is sent.
    variable extra {}
    # Answers for one path only: a redirect's first hop is a 302 and the hop it
    # points at is a 200, on one server.
    variable statusByPath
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
    regexp {^\S+\s+(\S+)} $head -> askedPath
    dict set ::srv::heads $askedPath $head
    ::srv::answer $chan $head
}

proc ::srv::answer {chan head} {
    variable status
    variable body
    variable delay
    set path ""
    regexp {^\S+\s+(\S+)} $head -> path
    # A redirect's first hop is a 302 and the hop it points at is a 200, on one
    # server: what is answered, and which extra headers go with it, can be said
    # about a path rather than about the whole run.
    set code $status
    if {[info exists ::srv::statusByPath] && [dict exists $::srv::statusByPath $path]} {
        set code [dict get $::srv::statusByPath $path]
    }
    set extra $::srv::extra
    if {[info exists ::srv::extraByPath] && [dict exists $::srv::extraByPath $path]} {
        set extra [dict get $::srv::extraByPath $path]
    }
    # A streaming answer: no Content-Length, the body ends when the server
    # closes, and a chunk goes out every `step` ms so the idle timer stays quiet.
    if {[info exists ::srv::streams] && [dict exists $::srv::streams $path]} {
        ::srv::stream $chan {*}[dict get $::srv::streams $path]
        return
    }
    if {[info exists ::srv::sseStreams] && [dict exists $::srv::sseStreams $path]} {
        ::srv::streamSse $chan {*}[dict get $::srv::sseStreams $path]
        return
    }
    if {$path eq "/tricklebytes"} {
        ::srv::trickle $chan 3
        return
    }
    if {[info exists ::srv::bodyByPath] && [dict exists $::srv::bodyByPath $path]} {
        set body [dict get $::srv::bodyByPath $path]
    }
    set extraHead ""
    foreach line $extra {
        append extraHead "$line\r\n"
    }
    set reply "HTTP/1.1 $code X\r\n${extraHead}Content-Type: application/json\r\nContent-Length: [string length $body]\r\nConnection: close\r\n\r\n$body"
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

# A streamed answer: `lines` SSE lines, one every `step` ms, then the connection
# stays open for `pause` ms before it closes. A zero pause closes right after the
# last line; a long one lets the idle timer fire while the ceiling is still far.
proc ::srv::stream {chan lines step pause} {
    catch {
        puts -nonewline $chan "HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nConnection: close\r\n\r\n"
        flush $chan
    }
    ::srv::streamTick $chan $lines $step $pause
}

proc ::srv::streamTick {chan lines step pause} {
    if {$lines <= 0} {
        after $pause [list catch [list close $chan]]
        return
    }
    if {[catch { puts -nonewline $chan "data: {\"t\":1}\n\n"; flush $chan }]} {
        catch { close $chan }
        return
    }
    after $step [list ::srv::streamTick $chan [expr {$lines - 1}] $step $pause]
}

# A slow trickle: one byte every 1200 ms with a 2 s idle setting. The average
# speed stays below one byte per second, so curl's average-speed option would
# abort it; the silence gap never reaches 2 s, so it must complete.
proc ::srv::trickle {chan left} {
    catch {
        puts -nonewline $chan "HTTP/1.1 200 OK\r\nContent-Length: 3\r\nConnection: close\r\n\r\n"
        flush $chan
    }
    ::srv::trickleTick $chan $left
}
proc ::srv::trickleTick {chan left} {
    if {$left <= 0} {
        after 50 [list catch [list close $chan]]
        return
    }
    if {[catch { puts -nonewline $chan "x"; flush $chan }]} {
        catch { close $chan }
        return
    }
    after 1200 [list ::srv::trickleTick $chan [expr {$left - 1}]]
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

puts "\n== a redirect is followed, and the key does not leave the origin"

# A provider that answers 302 is followed, which is why the transports follow at
# all. What must not be followed is the key: a redirect to another host is a host
# the caller never named, and a key handed to it is a key leaked. The same server
# answers both hops - 127.0.0.1 and localhost are one machine and two origins - so
# the second request's own headers are what the test reads.
proc waitFor {{ms 5000}} {
    set waited 0
    while {[set ::got] eq "" && $waited < $ms} {
        update
        after 10
        incr waited 10
    }
}
::srv::start
set ::srv::status 200
set ::srv::body "here"
set ::srv::statusByPath [dict create /same 302 /cross 302]
set ::srv::extraByPath [dict create /same [list "Location: /elsewhere"] \
    /cross [list "Location: http://localhost:$::srv::port/target"]]
set ::got ""
sc_httpPost "http://127.0.0.1:$::srv::port/same" \
    [list "Content-Type: application/json" "Authorization: Bearer ***"] "{}" ::onPosted
waitFor
checkEq "a redirect within the origin is followed" [lindex $::got 0] 200
checkEq "and its answer is the one that comes back" [lindex $::got 1] here
set firstHead [dict get $::srv::heads /same]
set hopHead [dict get $::srv::heads /elsewhere]
check "the first hop carried the key" \
    [expr {[string first "Authorization: Bearer ***" $firstHead] >= 0}] $firstHead
check "a hop in the same origin carries it too" \
    [expr {[string first "Authorization: Bearer ***" $hopHead] >= 0}] $hopHead
check "and the POST body goes with it" \
    [expr {[dict get $::srv::seen body] eq "{}"}] [dict get $::srv::seen body]

set ::srv::heads [dict create]
set ::got ""
sc_httpPost "http://127.0.0.1:$::srv::port/cross" \
    [list "Content-Type: application/json" "X-Api-Version: 2026-01-01" \
         "Authorization: Bearer ***" "x-goog-api-key: gem-key"] "{\"a\":1}" ::onPosted
waitFor
checkEq "a redirect to another host is still followed" [lindex $::got 1] here
set firstHead [dict get $::srv::heads /cross]
set hopHead [dict get $::srv::heads /target]
check "the first hop carried the key" \
    [expr {[string first "Authorization: Bearer ***" $firstHead] >= 0}] $firstHead
check "the hop at the other host did not" \
    [expr {[string first "Authorization" $hopHead] < 0}] $hopHead
# Gemini sends its key under its own header name, and a key by another name is
# still the key.
check "and neither did Gemini's key header" \
    [expr {[string first "gem-key" $hopHead] < 0 && [string first "gem-key" $firstHead] >= 0}] $hopHead
check "and the headers that are not the key still went" \
    [expr {[string first "X-Api-Version: 2026-01-01" $hopHead] >= 0}] $hopHead
check "with the body, as a POST" \
    [expr {[dict get $::srv::seen body] eq "{\"a\":1}"}] [dict get $::srv::seen body]
set ::srv::statusByPath [dict create]
set ::srv::extraByPath [dict create]

# A 3xx hop's HTML body must not reach the live progress command: it is not the
# answer, and a live view that shows it flashes a redirect page before the real
# reply arrives.
::srv::start
set ::srv::statusByPath [dict create /r302 302 /rfinal 200]
set ::srv::extraByPath [dict create /r302 [list "Location: /rfinal"]]
set ::srv::bodyByPath [dict create /r302 "REDIRECT-PAGE-BODY" /rfinal "FINAL-BODY"]
set ::hopChunks ""
proc onHopChunk {piece} { append ::hopChunks $piece }
set ::got ""
sc_httpPost "http://127.0.0.1:$::srv::port/r302" {} {} ::onPosted 0 0 ::onHopChunk
waitFor
checkEq "the redirect's final answer is returned" [lindex $::got 1] FINAL-BODY
check "the redirect hop's body never reached the progress command" \
    [expr {[string first "REDIRECT-PAGE-BODY" $::hopChunks] < 0}] $::hopChunks
check "the final hop's body did" \
    [expr {[string first "FINAL-BODY" $::hopChunks] >= 0}] $::hopChunks
unset -nocomplain ::srv::bodyByPath
set ::srv::statusByPath [dict create]
set ::srv::extraByPath [dict create]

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
set slowStarted [clock milliseconds]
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
    [expr {[clock milliseconds] - $slowStarted >= 300}] \
    "[expr {[clock milliseconds] - $slowStarted}] ms"

puts "\n== no ceiling, and the idle timer bounds a silent request =="

# timeout 0 is no limit: the request is answered however long the server takes.
::srv::start
set ::srv::status 200
set ::srv::body "slow but answered"
set ::srv::delay(/nobound) 700
set ::got ""
sc_httpPost "http://127.0.0.1:$::srv::port/nobound" {} "{}" ::onPosted 0 0
waitFor 5000
checkEq "a request with no ceiling is answered" [lindex $::got 0] 200
checkEq "and its body arrives whole" [lindex $::got 1] "slow but answered"

# The idle timer: no bytes at all for one second fails a request whose total
# ceiling is no limit, with the phrase the prose queue retries.
::srv::start
set ::srv::status 200
set ::srv::body "too late"
set ::srv::delay(/stall) 5000
set ::got ""
sc_httpPost "http://127.0.0.1:$::srv::port/stall" {} "{}" ::onPosted 0 1
waitFor 9000
checkEq "a silent request fails with no response" [lindex $::got 0] 0
check "with the idle phrase the queue retries" \
    [expr {[string first "nothing arrived for 1 second" [lindex $::got 1]] >= 0}] \
    [lindex $::got 1]

# The same idle bound with the optional progress command present: the coach
# passes both (the view's chunk command beside the idle timeout), and the timer
# must be read from argv[6] whatever follows it. Reading it only from the
# seven-argument shape silently turned the watchdog off for every coach request.
proc onQuietProgress {piece} { }
::srv::start
set ::srv::status 200
set ::srv::body "too late with a view"
set ::srv::delay(/stallview) 5000
set ::got ""
sc_httpPost "http://127.0.0.1:$::srv::port/stallview" {} "{}" ::onPosted 0 1 ::onQuietProgress
waitFor 9000
checkEq "the idle timer still bounds a request that also asks for progress" \
    [lindex $::got 0] 0
check "with the idle phrase, not a hang" \
    [expr {[string first "nothing arrived for 1 second" [lindex $::got 1]] >= 0}] \
    [lindex $::got 1]

# A stream that keeps sending keeps the idle timer quiet, so a request cut
# at its ceiling was being answered: the transport must name the ceiling and
# not "nothing arrived", because the prose queue retries the idle phrase and
# a retry re-pays the whole generation. idle < ceiling is the case that
# cannot be told apart by comparing the settings.
::srv::start
set ::srv::streams [dict create /trickle {1000 200 0}]
set ::got ""
sc_httpPost "http://127.0.0.1:$::srv::port/trickle" {} "{}" ::onPosted 3 1
waitFor 9000
checkEq "a stream cut by its ceiling fails with no response" [lindex $::got 0] 0
check "and the reason names the ceiling" \
    [expr {[string first "ceiling ran out" [lindex $::got 1]] >= 0}] \
    [lindex $::got 1]
check "not the idle phrase the queue retries" \
    [expr {[string first "nothing arrived" [lindex $::got 1]] < 0}] \
    [lindex $::got 1]

# With idle below the ceiling, a server that says nothing at all is still the
# idle timer: the ceiling has ten seconds left to run.
::srv::start
set ::srv::status 200
set ::srv::body "too late again"
set ::srv::delay(/stall2) 5000
set ::got ""
sc_httpPost "http://127.0.0.1:$::srv::port/stall2" {} "{}" ::onPosted 10 1
waitFor 9000
checkEq "a silent request under a longer ceiling fails with no response" \
    [lindex $::got 0] 0
check "with the idle phrase the queue retries" \
    [expr {[string first "nothing arrived for 1 second" [lindex $::got 1]] >= 0}] \
    [lindex $::got 1]

# idle 0 turns the timer off: the same slow server answers.
::srv::start
set ::srv::status 200
set ::srv::body "arrived in time"
set ::srv::delay(/patience) 1200
set ::got ""
sc_httpPost "http://127.0.0.1:$::srv::port/patience" {} "{}" ::onPosted 0 0
waitFor 6000
checkEq "idle 0 leaves a slow request alone" [lindex $::got 0] 200
checkEq "and its answer is read" [lindex $::got 1] "arrived in time"

# The idle bound is a gap between bytes, not an average speed: a trickle that
# sends one byte every 1.2 s with a 2 s idle setting keeps arriving and must
# complete (curl's old --speed-limit/--speed-time would abort it on average).
::srv::start
set ::got ""
sc_httpPost "http://127.0.0.1:$::srv::port/tricklebytes" {} {} ::onPosted 0 2
waitFor 9000
checkEq "a slow trickle under the idle gap is answered" [lindex $::got 0] 200
checkEq "with every byte it sent" [lindex $::got 1] xxx

puts "\n== the worker reports each piece of the body to the progress command =="

# A server that answers in pieces: the 200 and the headers that announce a stream,
# then one SSE line every `step` ms with a pause between - the shape a reasoning
# model answers in. The progress command hears the body as the worker reads it;
# the completion callback still gets the whole body and the status.
proc ::srv::streamSse {chan lines step} {
    catch {
        puts -nonewline $chan "HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nConnection: close\r\n\r\n"
        flush $chan
    }
    ::srv::sseTick $chan $lines $step
}
proc ::srv::sseTick {chan lines step} {
    if {![llength $lines]} {
        after 40 [list catch [list close $chan]]
        return
    }
    set line [lindex $lines 0]
    if {[catch {
        puts -nonewline $chan "$line\n"
        flush $chan
    }]} {
        catch { close $chan }
        return
    }
    after $step [list ::srv::sseTick $chan [lrange $lines 1 end] $step]
}

::srv::start
set ::srv::sseLines [list \
    {data: {"choices":[{"delta":{"role":"assistant","content":""}}]}} \
    {data: {"choices":[{"delta":{"reasoning_content":"pondering the position","content":""}}]}} \
    {data: {"choices":[{"delta":{"content":"The knight "}}]}} \
    {data: {"choices":[{"delta":{"content":"goes to f3."}}]}} \
    {data: {"choices":[{"delta":{},"finish_reason":"stop"}]}} \
    {data: [DONE]}]
# 200 ms between lines is over STREAM_TICK, so each line is its own progress call
# and the partial answer is seen before the completion lands.
set ::srv::sseStreams [dict create /piece [list $::srv::sseLines 200] \
    /v1/chat/completions [list $::srv::sseLines 200]]
set ::pieces {}
set ::finished ""
set ::ticks 0
proc onPieces {status body} { set ::finished [list $status $body] }
proc onPieceProgress {piece} { lappend ::pieces [list [clock milliseconds] $piece] }
set t0 [clock milliseconds]
sc_httpPost "http://127.0.0.1:$::srv::port/piece" \
    [list "Content-Type: application/json"] {{"m":1}} ::onPieces 0 0 ::onPieceProgress
# The loop turns while the worker reads: a POST that blocked the Tcl thread would
# run this after the answer had landed.
after 40 {set ::ticks 1}
vwait ::ticks
check "the call returns before the answer" [expr {$::finished eq ""}]
set waited 0
while {$::finished eq "" && $waited < 6000} {
    update
    after 10
    incr waited 10
}
checkEq "the completion callback still gets the status and the whole body" \
    [lindex $::finished 0] 200
set whole ""
foreach line $::srv::sseLines { append whole "$line\n" }
checkEq "byte for byte" [lindex $::finished 1] $whole
# The pieces: they arrive before the answer, they grow, and the reasoning chunk
# (whose bytes still arrived) is reported like any other piece of the body -
# reading the answer out of the stream is the Tcl layer's business.
check "the worker reported pieces while the body was still arriving" \
    [expr {[llength $::pieces] >= 1}] $::pieces
set firstAt [lindex $::pieces 0 0]
check "and reported them before the request finished" \
    [expr {$firstAt - $t0 < 600}] "first piece at [expr {$firstAt - $t0}] ms"
check "the pieces joined are the body" \
    [expr {[join [lmap p $::pieces {lindex $p 1}] ""] eq [lindex $::finished 1]}] $::pieces
check "the last piece arrived after the first, not with it" \
    [expr {[lindex $::pieces end 0] - $firstAt >= 100}] \
    "first $firstAt, last [lindex $::pieces end 0]"

# A complete line arriving just after another chunk is flushed at once, not
# held until the next chunk or completion: the server sends two lines 10 ms
# apart and then pauses for 1.2 s before closing.
::srv::start
set ::srv::streams [dict create /coalesce {2 10 1200}]
set ::pieces {}
set ::finished ""
sc_httpPost "http://127.0.0.1:$::srv::port/coalesce" {} {} ::onPieces 0 0 ::onPieceProgress
set waited 0
while {$waited < 350} { update ; after 10 ; incr waited 10 }
set held ""
foreach p $::pieces { append held [lindex $p 1] }
check "both complete lines reached the progress command during the pause" \
    [expr {[llength [split [string trimright $held "\n"] "\n"]] >= 2}] $::pieces
check "while the request was still open" [expr {$::finished eq ""}] $::finished
set waited 0
while {$::finished eq "" && $waited < 4000} { update ; after 10 ; incr waited 10 }
checkEq "and completion still carries the whole body" [lindex $::finished 0] 200

# Cancelling a native request aborts it in the worker, so a request queued
# behind it starts at once instead of waiting out the cancelled stream.
::srv::start
set ::srv::streams [dict create /long {200 30 0}]
set ::srv::status 200
set ::srv::body "fast-answer"
set ::fastGot ""
set ::slowGot ""
proc onSlow {status body} { set ::slowGot [list $status $body] }
proc onFast {status body} { set ::fastGot [list $status $body] }
sc_httpPost "http://127.0.0.1:$::srv::port/long" {} {} ::onSlow 0 0
set waited 0
while {$waited < 80} { update ; after 10 ; incr waited 10 }
sc_httpPostCancel ::onSlow
set tCancel [clock milliseconds]
sc_httpPost "http://127.0.0.1:$::srv::port/fast" {} {} ::onFast 0 0
set waited 0
while {$::fastGot eq "" && $waited < 2000} { update ; after 10 ; incr waited 10 }
checkEq "a request queued behind a cancelled one runs promptly" \
    $::fastGot {200 fast-answer}
check "without waiting for the cancelled six-second stream" \
    [expr {[clock milliseconds] - $tCancel < 1500}] \
    "waited [expr {[clock milliseconds] - $tCancel}] ms"
checkEq "a cancelled request fires no completion callback" $::slowGot ""

puts "\n== on the app's event loop, a streamed reply reaches the live view =="

# The whole path as the coach uses it: ::auto_comment::queryAsync on the native
# transport against a loopback endpoint streaming SSE. The view is opened with
# both fields empty, the model's thinking reaches its own field first, then the
# answer grows, the answer never carries the reasoning, and its last call is the
# reply the completion callback is given.
set savedProvider $::auto_comment::provider
set savedUrl $::auto_comment::openaiUrl
set savedModel $::auto_comment::openaiModel
set savedKey $::auto_comment::openaiKey
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "http://127.0.0.1:$::srv::port/v1/chat/completions"
set ::auto_comment::openaiModel "m"
set ::auto_comment::openaiKey ""
proc ::auto_comment::providerReady {} { return "" }
set ::live {}
unset -nocomplain ::got
set token [::auto_comment::queryAsync "hi" 0 \
    {apply {{text} {set ::got $text}}} "" \
    {apply {{text {thinking ""}} {
        lappend ::live [list [clock milliseconds] $text $thinking]
    }}}]
check "queryAsync opens a native request" [expr {$token ne ""}] $token
set waited 0
while {![info exists ::got] && $waited < 6000} {
    update
    after 10
    incr waited 10
}
checkEq "the reply reaches the callback" $::got "The knight goes to f3."
set texts {}
set thinks {}
foreach call $::live {
    lappend texts [lindex $call 1]
    lappend thinks [lindex $call 2]
}
check "the view opens empty before the first word" \
    [expr {[lindex $texts 0] eq "" && [lindex $thinks 0] eq ""}] $texts
check "then the model's thinking arrives in its own field" \
    [expr {[lsearch -exact $thinks "pondering the position"] >= 0}] $thinks
check "then shows the first answer piece while the rest is still arriving" \
    [expr {[lsearch -exact $texts "The knight "] >= 0 \
        && [lindex $texts end] ne "The knight "}] $texts
check "and the answer never carries the reasoning" \
    [expr {[llength [lsearch -all -inline -glob $texts *pondering*]] == 0}] $texts
checkEq "the last call is the reply" [lindex $texts end] "The knight goes to f3."
# Cancel mid-stream: the view hears nothing more and the reply never lands.
set ::live {}
unset -nocomplain ::got
set token [::auto_comment::queryAsync "hi" 0 \
    {apply {{text} {set ::got $text}}} "" \
    {apply {{text {thinking ""}} {lappend ::live [list $text $thinking]}}}]
set waited 0
while {[llength $::live] < 2 && $waited < 4000} {
    update
    after 10
    incr waited 10
}
check "the stream is under way before Cancel" [expr {[llength $::live] >= 2}] $::live
::auto_comment::cancelAsync $token
set seen [llength $::live]
update
after 400
update
checkEq "no piece arrives after Cancel" [llength $::live] $seen
check "and the reply never lands" [expr {![info exists ::got]}]
set ::auto_comment::provider $savedProvider
set ::auto_comment::openaiUrl $savedUrl
set ::auto_comment::openaiModel $savedModel
set ::auto_comment::openaiKey $savedKey
rename ::auto_comment::providerReady ""

puts "\n== the arguments are checked =="

check "a URL and a callback are required" \
    [expr {[catch {sc_httpPost "http://127.0.0.1/" {}}]}]
check "the timeout is a whole number of seconds" \
    [expr {[catch {sc_httpPost "http://127.0.0.1/" {} {} ::x nope}]}]
check "and it is bounded" \
    [expr {[catch {sc_httpPost "http://127.0.0.1/" {} {} ::x 99999}]}]
check "0 is accepted as no limit" \
    [expr {![catch {sc_httpPost "http://127.0.0.1/" {} {} ::x 0}]}]
check "the idle timeout is bounded" \
    [expr {[catch {sc_httpPost "http://127.0.0.1/" {} {} ::x 60 86401}]}]
check "and 0 turns it off" \
    [expr {![catch {sc_httpPost "http://127.0.0.1/" {} {} ::x 60 0}]}]

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
