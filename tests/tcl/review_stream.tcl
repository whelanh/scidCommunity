#!/usr/bin/env tclsh
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_stream.tcl -- the reply reaches the reader while it is still arriving.
#
#   tclsh tests/tcl/review_stream.tcl
#
# ::auto_comment::queryAsync streams every chat reply off the wire already
# (stream:true on OpenAI-compatible, Ollama's NDJSON, Gemini's alt=sse), but the
# bytes were only parsed when the request ended. This harness pins the optional
# progress command: it is handed the model's thinking and the answer text as
# each grows - {answer thinking}, two fields, never mixed - coalesced to a tick,
# and its last call carries the reply the completion callback gets.
#
# The child is a real one: a curl script on PATH that writes the response head
# to the file named by -D and streams the body to stdout one line at a time,
# the way curl does. That is also the shape the async transport asks curl for,
# so the whole path under test is production's own.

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

# --------------------------------------------------------------- environment --
# What auto_comment.tcl reaches for at load time, with no Tk and no preferences
# of its own. Same preamble as review_transport.tcl.
proc options.store {varname {default ""}} {
    if {![info exists $varname]} { set $varname $default }
}
namespace eval ttk {}
namespace eval ::auto_comment {}
proc winfo {args} { return 0 }
proc tk_messageBox {args} { return ok }
proc raise {w} {}
proc focus {args} {}
proc ttk::label {args} {}
proc ttk::labelframe {args} {}
proc ttk::entry {args} {}
proc ttk::button {args} {}
proc ttk::combobox {args} {}
proc ttk::frame {args} {}
proc ttk::checkbutton {args} {}
proc pack {args} {}
proc bind {args} {}
proc font {{args ""}} { return "" }
proc openURL {args} {}
set ::language E
set ::translatePieces 0

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl tools auto_comment.tcl]

set sysTmp [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) \
              : [info exists ::env(TEMP)] ? $::env(TEMP) : "/tmp"}]
set tmproot [file join $sysTmp "auto_comment_stream_[pid]"]
catch { file delete -force $tmproot }
file mkdir [file join $tmproot bin]
set ::env(TMPDIR) $tmproot

# The stub: curl that streams the body to stdout, one line every STUB_CURL_STEP
# seconds, and writes a response head to the -D file. A failed transfer is the
# same script exiting 7 with its reason on stderr, after whatever lines it had
# already sent. --version answers at once because post303Flag probes curl once.
set stub [file join $tmproot bin curl]
set fh [open $stub w]
fconfigure $fh -encoding utf-8
puts $fh {
#!/bin/sh
for a in "$@"; do
  case "$a" in --version) echo "curl 8.23.0 (stub)"; exit 0;; esac
done
head=""
prev=""
for a in "$@"; do
  if [ "$prev" = "-D" ]; then head="$a"; fi
  prev="$a"
done
if [ -n "$head" ]; then
  printf 'HTTP/1.1 %s OK\r\nContent-Type: text/event-stream\r\n\r\n' "$STUB_CURL_STATUS" > "$head"
fi
if [ -n "$STUB_CURL_STREAM" ]; then
  while IFS= read -r line; do
    printf '%s\n' "$line"
    if [ -n "$STUB_CURL_STEP" ]; then sleep "$STUB_CURL_STEP"; fi
  done < "$STUB_CURL_STREAM"
fi
if [ -n "$STUB_CURL_FAIL" ]; then
  printf '%s\n' "$STUB_CURL_FAIL" >&2
  exit 7
fi
exit 0
}
close $fh
file attributes $stub -permissions 0755
set ::env(PATH) "[file join $tmproot bin]:$::env(PATH)"
set ::env(STUB_CURL_STATUS) 200
# Longer than STREAM_TICK: each line is its own progress call, so the partial
# answer is observed before the completion arrives.
set ::env(STUB_CURL_STEP) 0.2
set ::env(STUB_CURL_FAIL) ""
proc streamLines {name lines} {
    set path [file join $::tmproot $name]
    set fh [open $path w]
    fconfigure $fh -encoding utf-8
    foreach line $lines { puts $fh $line }
    close $fh
    return $path
}

# The SSE a reasoning model sends: an empty opening chunk, its thinking (which is
# not the answer and must never be shown), then the answer in two pieces.
set sseLines [list \
    {data: {"choices":[{"delta":{"role":"assistant","content":""}}]}} \
    {data: {"choices":[{"delta":{"reasoning_content":"pondering the position quietly","content":""}}]}} \
    {data: {"choices":[{"delta":{"content":"The knight "}}]}} \
    {data: {"choices":[{"delta":{"content":"goes to f3."}}]}} \
    {data: {"choices":[{"delta":{},"finish_reason":"stop"}]}} \
    {data: [DONE]}]
set ::env(STUB_CURL_STREAM) [streamLines sse.txt $sseLines]

set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://api.example.com"
set ::auto_comment::openaiKey "***"
set ::auto_comment::openaiModel "m"
# post303Flag's probe is a blocking exec of curl. It is answered once, here, so
# the measurement below is the request and nothing else.
set ::auto_comment::post303 ""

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

puts "\n== the progress command hears the answer grow, never the thinking =="

# Every call is recorded with the time it arrived, so "growing", "coalesced" and
# "final" are all read off the record rather than assumed.
set ::live {}
unset -nocomplain ::got
set t0 [clock milliseconds]
set token [::auto_comment::queryAsync "one prompt" 50 \
    {apply {{text} {set ::got $text}}} "" \
    {apply {{text {thinking ""}} {
        lappend ::live [list [expr {[clock milliseconds] - $::t0}] $text $thinking]
    }}}]
check "queryAsync takes a progress command and answers with a token" \
    [expr {$token ne ""}] $token
# An event loop tick while the child is still streaming: a transport that
# blocked the loop to read the reply would run this after the answer landed.
set ::ticks 0
after 40 {set ::ticks 1}
vwait ::ticks
check "the loop turns while the reply is still arriving" \
    [expr {![info exists ::got]}] "the answer was already in"
checkEq "and the model's text arrives by callback" [waitFor ::got 8000] \
    "The knight goes to f3."
# The first call opens the view - an empty string, before any text - and each
# later call carries more of the answer than the one before.
set texts {}
set thinks {}
foreach call $::live {
    lappend texts [lindex $call 1]
    lappend thinks [lindex $call 2]
}
check "the progress command is called before the first word arrives" \
    [expr {[llength $texts] >= 2 && [lindex $texts 0] eq ""}] $texts
check "the first piece is shown while the reply is still arriving" \
    [expr {[lsearch -exact $texts "The knight "] >= 0 \
        && [lindex $texts [lsearch -exact $texts "The knight "]] ne "The knight goes to f3."}] $texts
check "the partial text grows, never shrinks" \
    [expr {[lsearch -exact $texts "The knight "] < [lsearch -exact $texts "The knight goes to f3."]}] $texts
check "no answer ever carries the reasoning" \
    [expr {[llength [lsearch -all -inline -glob $texts *pondering*]] == 0}] $texts
check "the model's thinking reaches the view in its own field" \
    [expr {[lsearch -exact $thinks "pondering the position quietly"] >= 0}] $thinks
set firstThink -1
set firstAnswer -1
for {set i 0} {$i < [llength $thinks]} {incr i} {
    if {$firstThink < 0 && [lindex $thinks $i] ne ""} { set firstThink $i }
    if {$firstAnswer < 0 && [lindex $texts $i] ne ""} { set firstAnswer $i }
}
check "and it arrives before any answer text does" \
    [expr {$firstThink >= 0 && $firstAnswer >= 0 && $firstThink < $firstAnswer}] \
    "think at $firstThink, answer at $firstAnswer"
checkEq "the last call is the reply the callback got" [lindex $texts end] "The knight goes to f3."
check "the last call is the callback's own text" \
    [expr {[lindex $texts end] eq $::got}] "$::got / $texts"
check "the token is gone once the reply landed" \
    [expr {![info exists ::auto_comment::async($token)]}]

puts "\n== the stream is coalesced to a tick, and the last call is never skipped =="

# Forty content chunks, 3 ms apart: one request that would rewrite the view
# forty times if every chunk reached it. The tick is what keeps Tk out of the
# per-token path.
set many {}
for {set i 0} {$i < 40} {incr i} {
    lappend many [format {data: {"choices":[{"delta":{"content":"%d "}}]}} $i]
}
lappend many {data: [DONE]}
set ::env(STUB_CURL_STEP) 0.003
set ::env(STUB_CURL_STREAM) [streamLines many.txt $many]
set ::live {}
unset -nocomplain ::got
set token [::auto_comment::queryAsync "one prompt" 50 \
    {apply {{text} {set ::got $text}}} "" \
    {apply {{text {thinking ""}} {lappend ::live [list $text $thinking]}}}]
set final [waitFor ::got 8000]
set want ""
for {set i 0} {$i < 40} {incr i} { append want "$i " }
checkEq "forty chunks still end with the whole answer" $final [string trim $want]
checkEq "and the last progress call carries it too" [lindex $::live end 0] [string trim $want]
check "the forty chunks did not become forty repaints" \
    [expr {[llength $::live] <= 12}] "[llength $::live] calls: $::live"

puts "\n== an Ollama NDJSON stream shows its message content, not its thinking =="

# The local channel answers one JSON object per line: message.content is the
# answer and message.thinking is not, whatever order the fields arrive in.
set ndLines [list \
    {{"model":"m","message":{"role":"assistant","content":"","thinking":"deep thoughts here"},"done":false}} \
    {{"model":"m","message":{"role":"assistant","content":"Rook takes "},"done":false}} \
    {{"model":"m","message":{"role":"assistant","content":"e5."},"done":true}}]
set ::env(STUB_CURL_STEP) 0.2
set ::env(STUB_CURL_STREAM) [streamLines nd.txt $ndLines]
set ::auto_comment::provider local
set ::auto_comment::localUrl "http://127.0.0.1:11434"
set ::auto_comment::localModel "m"
set ::live {}
unset -nocomplain ::got
set token [::auto_comment::queryAsync "one prompt" 50 \
    {apply {{text} {set ::got $text}}} "" \
    {apply {{text {thinking ""}} {lappend ::live [list $text $thinking]}}}]
checkEq "the NDJSON reply is reassembled" [waitFor ::got 8000] "Rook takes e5."
set answers {}
set thoughts {}
foreach pair $::live {
    lappend answers [lindex $pair 0]
    lappend thoughts [lindex $pair 1]
}
check "its partial text was shown on the way" \
    [expr {[lsearch -exact $answers "Rook takes "] >= 0}] $answers
check "message.thinking reached the view in its own field" \
    [expr {[lsearch -exact $thoughts "deep thoughts here"] >= 0}] $thoughts
check "and never leaked into the answer" \
    [expr {[llength [lsearch -all -inline -glob $answers *deep\ thoughts*]] == 0}] $answers
checkEq "the last call is the reply again" [lindex $answers end] "Rook takes e5."
set ::auto_comment::provider openai

puts "\n== a stream that dies mid-answer clears the view and reports the failure =="

# Half an answer is not the model's answer. The partial text was on screen while
# it was arriving, and the failure's own call is the empty string, so a stale
# half sentence is not left standing where the reply would have been.
set cutLines [list \
    {data: {"choices":[{"delta":{"content":"Half an answer"}}]}}]
set ::env(STUB_CURL_STEP) 0.05
set ::env(STUB_CURL_STREAM) [streamLines cut.txt $cutLines]
set ::env(STUB_CURL_FAIL) "Empty reply from server"
set ::live {}
unset -nocomplain ::got
set token [::auto_comment::queryAsync "one prompt" 50 \
    {apply {{text} {set ::got $text}}} "" \
    {apply {{text {thinking ""}} {lappend ::live [list $text $thinking]}}}]
set reply [waitFor ::got 8000]
check "a stream cut before its end is a failed request" \
    [string match {ERROR: request failed: the reply stream ended*} $reply] $reply
set answers {}
foreach pair $::live { lappend answers [lindex $pair 0] }
check "the half answer was shown while it was arriving" \
    [expr {[lsearch -exact $answers "Half an answer"] >= 0}] $answers
checkEq "and the failure clears it" [lindex $answers end] ""
checkEq "and clears the thinking with it" [lindex $::live end 1] ""
set ::env(STUB_CURL_FAIL) ""

puts "\n== Cancel mid-stream kills the child and stops the progress calls =="

# A long slow stream: Cancel pressed after the first piece has been shown.
set longLines {}
for {set i 0} {$i < 40} {incr i} {
    lappend longLines [format {data: {"choices":[{"delta":{"content":"%d "}}]}} $i]
}
lappend longLines {data: [DONE]}
set ::env(STUB_CURL_STEP) 0.15
set ::env(STUB_CURL_STREAM) [streamLines long.txt $longLines]
set ::live {}
unset -nocomplain ::got
set token [::auto_comment::queryAsync "one prompt" 50 \
    {apply {{text} {set ::got $text}}} "" \
    {apply {{text {thinking ""}} {lappend ::live [list $text $thinking]}}}]
check "the request is in flight" [expr {[info exists ::auto_comment::async($token)]}]
for {set i 0} {$i < 200} {incr i} {
    if {[llength $::live] > 1} { break }
    after 20 {set ::tick 1}
    vwait ::tick
    unset -nocomplain ::tick
}
check "the first piece is on screen before Cancel" \
    [expr {[llength $::live] > 1}] $::live
set chan [dict get $::auto_comment::async($token) chan]
set childPid [pid $chan]
set seen [llength $::live]
::auto_comment::cancelAsync $token
check "the token is forgotten at once" \
    [expr {![info exists ::auto_comment::async($token)]}]
check "and the child is gone" [expr {[catch {exec kill -0 $childPid}]}] $childPid
after 500 {set ::tick 1}
vwait ::tick
unset -nocomplain ::tick
checkEq "no progress call arrives after Cancel" [llength $::live] $seen
check "and the reply never lands" [expr {![info exists ::got]}]

puts "\n== what a partial body answers before it is a whole stream =="

# Not a stream yet: a body that could be anything. No text is invented from a
# half line, and the parsers still give nothing until a line is whole.
set partial "data: {\"choices\":\[\{\"delta\":{\"content\":\"half"
checkEq "a partial SSE line is not an answer" \
    [::auto_comment::streamAnswerText $partial] ""
set whole "data: {\"choices\":\[\{\"delta\":{\"content\":\"whole\"}}]}\n"
checkEq "a whole line is" [::auto_comment::streamAnswerText $whole] "whole"
set think "data: {\"choices\":\[\{\"delta\":{\"reasoning_content\":\"mull\",\"content\":\"\"}}]}\n"
checkEq "thinking alone is never the answer" \
    [::auto_comment::streamAnswerText $think] ""
checkEq "but it is the view's thinking field" \
    [dict get [::auto_comment::streamLiveText $think] thinking] "mull"
checkEq "and its answer field stays empty" \
    [dict get [::auto_comment::streamLiveText $think] answer] ""
set lineThink {data: {"choices":[{"delta":{"reasoning_content":"mull","content":""}}]}}
checkEq "one SSE line's thinking is read on its own" \
    [dict get [::auto_comment::streamLineText $lineThink] thinking] "mull"
set lineAnswer {data: {"choices":[{"delta":{"content":"whole"}}]}}
checkEq "and its answer" \
    [dict get [::auto_comment::streamLineText $lineAnswer] answer] "whole"
set lineGem {data: {"candidates":[{"content":{"parts":[{"thought":true,"text":"plan "},{"text":"391"}]}}]}}
set gemPieces [::auto_comment::streamLineText $lineGem]
checkEq "a Gemini line splits thought from answer" \
    [list [dict get $gemPieces thinking] [dict get $gemPieces answer]] [list "plan " "391"]
set lineOllama {{"message":{"role":"assistant","content":"Rook","thinking":"hmm"},"done":false}}
set ollPieces [::auto_comment::streamLineText $lineOllama]
checkEq "an Ollama line carries both fields" \
    [list [dict get $ollPieces answer] [dict get $ollPieces thinking]] [list "Rook" "hmm"]
checkEq "the last HTTP status wins over a redirect hop" \
    [::auto_comment::statusFromHead "HTTP/1.1 301 Moved\r\nLocation: https://a/b\r\n\r\nHTTP/2 200\r\nContent-Type: text/event-stream\r\n\r\n"] 200
checkEq "no status line is the transport's no-response code" \
    [::auto_comment::statusFromHead ""] 000

file delete -force $tmproot
puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
