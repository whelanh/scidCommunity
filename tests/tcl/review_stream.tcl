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
streamfile="$STUB_CURL_STREAM"
if [ -n "$head" ]; then
  printf 'HTTP/1.1 %s OK\r\nContent-Type: text/event-stream\r\n\r\n' "$STUB_CURL_STATUS" > "$head"
fi
if [ -n "$STUB_CURL_DIR" ]; then
  n=$(cat "$STUB_CURL_DIR/count" 2>/dev/null || echo 0)
  n=$((n+1))
  echo "$n" > "$STUB_CURL_DIR/count"
  body=""
  prev=""
  for a in "$@"; do
    case "$prev" in --data-binary|-d) body="$a";; esac
    prev="$a"
  done
  case "$body" in @*) body="${body#@}";; esac
  if [ -n "$body" ] && [ -f "$body" ]; then cp "$body" "$STUB_CURL_DIR/body.$n"; fi
  streamfile="$STUB_CURL_DIR/stream.$n"
  if [ -f "$STUB_CURL_DIR/step.$n" ]; then STUB_CURL_STEP=$(cat "$STUB_CURL_DIR/step.$n"); fi
fi
if [ -n "$streamfile" ]; then
  while IFS= read -r line; do
    printf '%s\n' "$line"
    if [ -n "$STUB_CURL_STEP" ]; then sleep "$STUB_CURL_STEP"; fi
  done < "$streamfile"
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
# A killed child is reaped asynchronously; give it a few ticks to disappear
# instead of reading kill -0 the instant the signal is sent.
set gone 0
for {set i 0} {$i < 50} {incr i} {
    if {[catch {exec kill -0 $childPid}]} { set gone 1 ; break }
    after 20 {set ::tick 1}
    vwait ::tick
    unset -nocomplain ::tick
}
check "and the child is gone" $gone $childPid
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
set bracePieces [::auto_comment::streamLineText {data: {"choices":[{"delta":{"reasoning_content":"check {analysis} braces","content":"The move is sound."}}]}}]
checkEq "braces inside a JSON string do not hide the fields beside it" \
    [list [dict get $bracePieces answer] [dict get $bracePieces thinking]] \
    [list "The move is sound." "check {analysis} braces"]
checkEq "the last HTTP status wins over a redirect hop" \
    [::auto_comment::statusFromHead "HTTP/1.1 301 Moved\r\nLocation: https://a/b\r\n\r\nHTTP/2 200\r\nContent-Type: text/event-stream\r\n\r\n"] 200
checkEq "no status line is the transport's no-response code" \
    [::auto_comment::statusFromHead ""] 000

puts "\n== a reply cut at the output limit is continued, not handed over as a stump =="

# The stub now answers from a directory: each curl invocation takes the next
# stream.N and has its request body copied to body.N, so a continuation turn's
# conversation can be read off the wire. step.N 0 skips the pacing sleeps.
proc contRun {name streams} {
    set dir [file join $::tmproot cont_$name]
    catch { file delete -force $dir }
    file mkdir $dir
    set i 0
    foreach lines $streams {
        incr i
        set fh [open [file join $dir stream.$i] w]
        fconfigure $fh -encoding utf-8
        foreach line $lines { puts $fh $line }
        close $fh
        set fh [open [file join $dir step.$i] w]
        puts $fh 0
        close $fh
    }
    set ::env(STUB_CURL_DIR) $dir
    return $dir
}
set ::auto_comment::provider pgs
set ::auto_comment::pgsKey "k"
set ::auto_comment::pgsModel "hy4"
set ::auto_comment::reasoningEffort "medium"

# A) the cut reply has answer text: the next request continues that assistant
# turn and the pieces are stitched.
set cutAnswer [list \
    {data: {"choices":[{"delta":{"content":"The knight"}}]}} \
    {data: {"choices":[{"delta":{},"finish_reason":"length"}]}} \
    {data: [DONE]}]
set moreAnswer [list \
    {data: {"choices":[{"delta":{"content":" goes to f3."}}]}} \
    {data: {"choices":[{"delta":{},"finish_reason":"stop"}]}} \
    {data: [DONE]}]
set dir [contRun answer [list $cutAnswer $moreAnswer]]
unset -nocomplain ::got
set ::contLive {}
::auto_comment::queryAsync "one prompt" 0 \
    {apply {{text} {set ::got $text}}} "" \
    {apply {{text {thinking ""}} {lappend ::contLive [list $text $thinking]}}}
waitFor ::got 8000
checkEq "a cut answer with text is continued and stitched" $::got "The knight goes to f3."
checkEq "the finished continuation is not a cut" $::auto_comment::cutOff 0
checkEq "two requests were sent" [string trim [read [set fh [open [file join $dir count]]]]] 2
close $fh
set body2 ""
catch { set body2 [::auto_comment::readAndDelete [file join $dir body.2]] }
check "the continuation carries the conversation" \
    [string match {*"role":"user","content":"one prompt"*} $body2] $body2
check "with the partial reply as the assistant turn" \
    [string match {*"role":"assistant","content":"The knight"*} $body2] $body2
check "and the continue instruction as the user turn" \
    [string match {*Continue exactly where you left off*} $body2] $body2
check "a Phoenix Grove continuation turns thinking off for that turn" \
    [string match {*"reasoning_effort":"none"*} $body2] $body2
check "and still asks for the documented 32768 maximum" \
    [string match {*"max_tokens":32768*} $body2] $body2
checkEq "the view's last call is the stitched reply" [lindex $::contLive end 0] \
    "The knight goes to f3."

# B) the cut reply has no answer, only thinking: the thinking is handed back as
# the assistant turn and the model is asked for the answer only.
set cutThink [list \
    {data: {"choices":[{"delta":{"reasoning_content":"I should count the pieces."}}]}} \
    {data: {"choices":[{"delta":{},"finish_reason":"length"}]}} \
    {data: [DONE]}]
set answerOnly [list \
    {data: {"choices":[{"delta":{"content":"White is better."}}]}} \
    {data: {"choices":[{"delta":{},"finish_reason":"stop"}]}} \
    {data: [DONE]}]
set dir [contRun think [list $cutThink $answerOnly]]
unset -nocomplain ::got
::auto_comment::queryAsync "one prompt" 0 {apply {{text} {set ::got $text}}}
waitFor ::got 8000
checkEq "a cut spent entirely on thinking is recovered" $::got "White is better."
set body2 ""
catch { set body2 [::auto_comment::readAndDelete [file join $dir body.2]] }
check "the thinking is handed back in the assistant turn" \
    [string match {*I should count the pieces.*} $body2] $body2
check "and the continuation asks for the answer only" \
    [string match {*You ran out of output budget while reasoning*} $body2] $body2

# C) two cuts in a row keep continuing while each turn adds text.
set part1 [list \
    {data: {"choices":[{"delta":{"content":"A"}}]}} \
    {data: {"choices":[{"delta":{},"finish_reason":"length"}]}} \
    {data: [DONE]}]
set part2 [list \
    {data: {"choices":[{"delta":{"content":" B"}}]}} \
    {data: {"choices":[{"delta":{},"finish_reason":"length"}]}} \
    {data: [DONE]}]
set part3 [list \
    {data: {"choices":[{"delta":{"content":" C."}}]}} \
    {data: {"choices":[{"delta":{},"finish_reason":"stop"}]}} \
    {data: [DONE]}]
set dir [contRun chain [list $part1 $part2 $part3]]
unset -nocomplain ::got
::auto_comment::queryAsync "one prompt" 0 {apply {{text} {set ::got $text}}}
waitFor ::got 8000
checkEq "two continuations are stitched in order" $::got "A B C."
checkEq "three requests were sent" \
    [string trim [read [set fh [open [file join $dir count]]]]] 3
close $fh
set body3 ""
catch { set body3 [::auto_comment::readAndDelete [file join $dir body.3]] }
check "the second continuation continues the accumulated answer" \
    [string match {*"role":"assistant","content":"A B"*} $body3] $body3

# D) a cut with neither answer nor thinking cannot be continued; the old error
# stands and only one request is made.
set emptyCut [list \
    {data: {"choices":[{"delta":{},"finish_reason":"length"}]}} \
    {data: [DONE]}]
set dir [contRun empty [list $emptyCut]]
unset -nocomplain ::got
::auto_comment::queryAsync "one prompt" 0 {apply {{text} {set ::got $text}}}
waitFor ::got 8000
check "an empty cut reports the output-budget error" \
    [string match {ERROR: the model used its whole output budget*} $::got] $::got
checkEq "and is not retried" \
    [string trim [read [set fh [open [file join $dir count]]]]] 1
close $fh

# E) a turn carrying thinking and text hands its thinking along, but an empty
# cut on the next turn must stop instead of re-sending the same thinking.
set thinkText [list \
    {data: {"choices":[{"delta":{"reasoning_content":"plan"}}]}} \
    {data: {"choices":[{"delta":{"content":"Hello"}}]}} \
    {data: {"choices":[{"delta":{},"finish_reason":"length"}]}} \
    {data: [DONE]}]
set emptySecond [list \
    {data: {"choices":[{"delta":{},"finish_reason":"length"}]}} \
    {data: [DONE]}]
set dir [contRun noRepeat [list $thinkText $emptySecond]]
unset -nocomplain ::got
::auto_comment::queryAsync "one prompt" 0 {apply {{text} {set ::got $text}}}
waitFor ::got 8000
checkEq "an empty limit-cut after thinking stops with the text already written" \
    $::got "Hello"
checkEq "and asks only twice, not a third reasoning handback" \
    [string trim [read [set fh [open [file join $dir count]]]]] 2
close $fh

# F) Gemini thinking-only cut: the empty-answer parser message is not fatal
# while the endpoint reported the limit; the thinking is handed back and the
# answer is requested on a second turn.
set ::auto_comment::provider gemini
set ::auto_comment::apiKey "k"
set ::auto_comment::model "gemini-3.6-flash"
set gemThink [list \
    {data: {"candidates":[{"content":{"parts":[{"thought":true,"text":"Thinking only."}]}}]}} \
    {data: {"candidates":[{"finishReason":"MAX_TOKENS"}]}}]
set gemAnswer [list \
    {data: {"candidates":[{"content":{"parts":[{"text":"Answer now."}]}}]}} \
    {data: {"candidates":[{"finishReason":"STOP"}]}}]
set dir [contRun gemThink [list $gemThink $gemAnswer]]
unset -nocomplain ::got
::auto_comment::queryAsync "one prompt" 0 {apply {{text} {set ::got $text}}}
waitFor ::got 8000
checkEq "a Gemini thinking-only MAX_TOKENS reply recovers" $::got "Answer now."
set body2 ""
catch { set body2 [::auto_comment::readAndDelete [file join $dir body.2]] }
check "the Gemini thinking is handed back" \
    [string match {*Thinking only.*} $body2] $body2
check "and the Gemini continuation asks for the answer only" \
    [string match {*You ran out of output budget while reasoning*} $body2] $body2

# G) DeepSeek thinking-only cut follows the same handback.
set ::auto_comment::provider deepseek
set ::auto_comment::deepseekApiKey "k"
set ::auto_comment::deepseekModel "deepseek-v4-pro"
set dsThink [list \
    {data: {"choices":[{"delta":{"reasoning_content":"Deep thinking."}}]}} \
    {data: {"choices":[{"delta":{},"finish_reason":"length"}]}} \
    {data: [DONE]}]
set dsAnswer [list \
    {data: {"choices":[{"delta":{"content":"Final answer."}}]}} \
    {data: {"choices":[{"delta":{},"finish_reason":"stop"}]}} \
    {data: [DONE]}]
set dir [contRun dsThink [list $dsThink $dsAnswer]]
unset -nocomplain ::got
::auto_comment::queryAsync "one prompt" 0 {apply {{text} {set ::got $text}}}
waitFor ::got 8000
checkEq "a DeepSeek thinking-only length reply recovers" $::got "Final answer."
set body2 ""
catch { set body2 [::auto_comment::readAndDelete [file join $dir body.2]] }
check "the DeepSeek thinking is handed back" \
    [string match {*Deep thinking.*} $body2] $body2

# H) a continuation keeps the provider, endpoint and model captured when the
# request started, even if Review Settings is edited while it is in flight.
set ::auto_comment::provider pgs
set ::auto_comment::pgsKey "k"
set ::auto_comment::pgsModel "hy4"
set ::auto_comment::reasoningEffort "medium"
set cutAnswer [list \
    {data: {"choices":[{"delta":{"content":"The knight"}}]}} \
    {data: {"choices":[{"delta":{},"finish_reason":"length"}]}} \
    {data: [DONE]}]
set moreAnswer [list \
    {data: {"choices":[{"delta":{"content":" goes to f3."}}]}} \
    {data: {"choices":[{"delta":{},"finish_reason":"stop"}]}} \
    {data: [DONE]}]
set dir [contRun snap [list $cutAnswer $moreAnswer]]
unset -nocomplain ::got
::auto_comment::queryAsync "one prompt" 0 {apply {{text} {set ::got $text}}}
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://changed.example.com"
set ::auto_comment::openaiKey "k"
set ::auto_comment::openaiModel "some-model"
waitFor ::got 8000
checkEq "the continuation reply still lands" $::got "The knight goes to f3."
set body2 ""
catch { set body2 [::auto_comment::readAndDelete [file join $dir body.2]] }
check "the continuation kept the captured Phoenix Grove model" \
    [string match {*"model":"hy4"*} $body2] $body2
check "and its documented max_tokens" \
    [string match {*"max_tokens":32768*} $body2] $body2
check "not the provider edited in while it ran" \
    [expr {![string match {*some-model*} $body2]}] $body2

# I) the curl fallback checks HTTP status and transport failure before a
# provider parser sees the body.
set ::auto_comment::provider gemini
set ::auto_comment::apiKey "k"
set ::auto_comment::model "gemini-3.6-flash"
set ::env(STUB_CURL_STATUS) 500
set errLines [streamLines sse500.txt {data: {"error":{"message":"gateway exploded"}}}]
set ::env(STUB_CURL_STREAM) $errLines
set ::env(STUB_CURL_DIR) ""
unset -nocomplain ::got
::auto_comment::queryAsync "one prompt" 0 {apply {{text} {set ::got $text}}}
waitFor ::got 8000
check "a Gemini fallback 5xx is reported as HTTP 500" \
    [string match {*HTTP 500*} $::got] $::got
check "not as a Gemini parse or empty-response error" \
    [expr {![string match {*Gemini returned an empty response*} $::got] \
        && ![string match {*Could not parse the Gemini response*} $::got]}] $::got
set ::env(STUB_CURL_STATUS) 200

# J) the Tcl curl fallback enforces the reply timeout as a silence gap: a line
# arrives, then the child sleeps past the bound, and the request fails with the
# idle phrase even though the child is still alive.
rename ::auto_comment::idleTimeoutSeconds ::_idleSecondsOrig
proc ::auto_comment::idleTimeoutSeconds {} { return 1 }
set ::env(STUB_CURL_DIR) ""
set ::env(STUB_CURL_STEP) 2
set ::env(STUB_CURL_STREAM) [streamLines slow.txt \
    [list {data: {"choices":[{"delta":{"content":"A"}}]}}]]
unset -nocomplain ::got
::auto_comment::queryAsync "one prompt" 0 {apply {{text} {set ::got $text}}}
waitFor ::got 5000
check "a silent Tcl curl child fails with the idle phrase" \
    [string match {*nothing arrived for 1 second*} $::got] $::got
rename ::auto_comment::idleTimeoutSeconds ""
rename ::_idleSecondsOrig ::auto_comment::idleTimeoutSeconds
set ::env(STUB_CURL_STEP) 0.2

unset -nocomplain ::env(STUB_CURL_DIR)

file delete -force $tmproot
puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
