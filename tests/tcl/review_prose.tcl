# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_prose.tcl -- the coach queue, with a stub provider.
#
#   tclsh tests/tcl/review_prose.tcl
#
# The runner must send one prompt at a time and in order, keep the answers, drop
# a failed request without failing the run, answer a repeat from the cache, and
# cancel without asking for another. Nothing here touches a network or a board:
# ::auto_comment::queryAsync is replaced by a stub that hands the test the
# callback it was given, so a reply can arrive when the test says so - including
# a reply for the wrong question, and a reply from a run that was cancelled.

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
source [file join $root tcl tools review_prose.tcl]

# The stub provider: every request is recorded, and its callback is kept so the
# test decides when (and whether) an answer arrives.
namespace eval ::auto_comment {}
set ::asked {}
set ::asks {}
set ::cancelled {}
set ::seq 0
proc ::auto_comment::queryAsync {prompt {max 300} cb {timeout ""} {progress ""}} {
    lappend ::asked [list $prompt $max]
    lappend ::asks [list $prompt $max $cb $progress]
    incr ::seq
    return "tok$::seq"
}
proc ::auto_comment::cancelAsync {token} { lappend ::cancelled $token }
proc ::auto_comment::cleanupText {text} { return [string trim $text] }

# Answer the oldest outstanding request.
proc answer {text} {
    set ask [lindex $::asks 0]
    set ::asks [lrange $::asks 1 end]
    {*}[lindex $ask 2] $text
}
proc answersQueued {} { return [llength $::asks] }
# What the model has written so far on the oldest outstanding request, the way the
# transport reports it: through the request's progress command.
proc chunk {text} {
    set ask [lindex $::asks 0]
    set progress [lindex $ask 3]
    if {$progress ne ""} { {*}$progress $text }
}

proc item {kind key prompt {max ""}} {
    set d [dict create kind $kind key $key prompt $prompt]
    if {$max ne ""} { dict set d max $max }
    return $d
}

proc runIt {prompts} {
    set ::done 0
    set ::results {}
    set ::errors {}
    set ::progress {}
    set ::wasCancelled 0
    # A run starts with no outstanding question. Anything still here belongs to
    # a run that was cancelled, and is captured by name where a test needs it.
    set ::asks {}
    ::reviewprose::run $prompts \
        [list apply {{d t k key text err} {
            lappend ::progress [list $d $t $k $key $text $err]
        }}] \
        [list apply {{r e c} {
            set ::results $r ; set ::errors $e ; set ::wasCancelled $c ; set ::done 1
        }}]
    return
}
# Let the queue advance (every answer schedules the next request with `after 0`)
# and stop when the run says it is finished.
proc settle {} {
    for {set i 0} {$i < 200} {incr i} {
        if {$::done} { return }
        after 5 {set ::tick 1}
        vwait ::tick
        unset -nocomplain ::tick
    }
}

puts "\none prompt at a time, in order"

set prompts [list [item move 1 "move prompt"] [item phase opening "phase prompt"]]
runIt $prompts
checkEq "the first prompt is sent before any answer" [llength $::asked] 1
checkEq "and it is the first one" [lindex $::asked 0 0] "move prompt"
checkEq "progress starts at zero, before the first answer" [lindex $::progress 0 0] 0
checkEq "the run is not finished while a question is open" $::done 0
answer "the move"
settle
checkEq "the second prompt follows the first answer" [lindex $::asked 1 0] "phase prompt"
checkEq "one request at a time, never two" [llength $::asked] 2
checkEq "nothing is outstanding once the reply landed" [answersQueued] 1
answer "the phase"
settle
checkEq "the run finishes when the queue is empty" $::done 1
checkEq "the first answer is kept under its own key" \
    [dict get $::results [list move 1 "move prompt"]] "the move"
checkEq "and the second under its own" \
    [dict get $::results [list phase opening "phase prompt"]] "the phase"
checkEq "progress counts the start and both answers" [llength $::progress] 3
checkEq "and ends at two" [lindex $::progress end 0] 2
checkEq "each answer is reported with its own subject" \
    [lindex $::progress end 2] "phase"

puts "\nthe item's own token budget reaches the provider"

set ::asked {}
runIt [list [item summary 0 "sum" 800] [item move 3 "moment" 320]]
answer "S"
settle
answer "M"
settle
checkEq "the summary asks for its own budget" [lindex $::asked 0 1] 800
checkEq "and a move for its own" [lindex $::asked 1 1] 320

puts "\na long reply is kept whole, and a blank one is a failure"

# There is no character cap on a review-prose answer: a long reply is the
# model's answer and clean() keeps it as written, since cutting it would drop
# the labelled lines a summary ends with. A reply with no text at all is the
# one clean() cannot keep, and an empty answer recorded as a success is prose
# the review says it has and the reader never sees.
set ::asked {}
runIt [list [item moment 7 "runaway prompt"]]
set runaway [string repeat "and then " 300]
answer $runaway
settle
set keptLong ""
catch { set keptLong [dict get $::results [list moment 7 "runaway prompt"]] }
check "a reply over the old cap is kept whole" \
    [expr {$keptLong eq [string trim $runaway]}] "kept [string length $keptLong] chars"
set ::asked {}
runIt [list [item moment 8 "blank prompt"]]
set ::errors {}
set ::results {}
answer "   "
settle
checkEq "nothing is written for a blank reply" [dict size $::results] 0
checkEq "and the failure is reported" [dict size $::errors] 1
check "with a reason about the answer, not about the run" \
    [expr {[string first "not text the review could keep" \
        [dict get $::errors [lindex [dict keys $::errors] 0]]] >= 0}]

puts "\na reply the transport reports as cut is asked once more"

# A model can spend its whole budget on its answer and stop mid-sentence; the
# transport knows (finish_reason "length") and says so, and the queue asks the
# same question once more with twice the budget before it writes anything.
proc answerCut {text} {
    set ask [lindex $::asks 0]
    set ::asks [lrange $::asks 1 end]
    set ::auto_comment::cutOff 1
    {*}[lindex $ask 2] $text
    set ::auto_comment::cutOff 0
}
set ::asked {}
runIt [list [item phase opening "cut prompt one" 500]]
answerCut "White stood better when the phase began. Black could not"
settle
checkEq "the same question is asked again, not the next one" [llength $::asked] 2
checkEq "with twice the budget" [lindex $::asked 1 1] 1000
checkEq "and the queue has not advanced" [dict get [::reviewprose::status] done] 0
answer "White stood better when the phase began. Black could not hold."
settle
checkEq "the whole answer is what is kept" \
    [dict get $::results [list phase opening "cut prompt one"]] \
    "White stood better when the phase began. Black could not hold."
# A second cut ends the retrying: the sentences that arrived are kept, and a
# reply that never reached a full stop is an error rather than a stump in the
# scoresheet.
set ::asked {}
runIt [list [item phase opening "cut prompt two" 500]]
answerCut "White stood better. Black could not"
settle
answerCut "The first sentence. And then it sto"
settle
checkEq "one retry only" [llength $::asked] 2
checkEq "and the whole sentences are kept" \
    [dict get $::results [list phase opening "cut prompt two"]] "The first sentence."
set ::asked {}
runIt [list [item phase opening "cut prompt three" 500]]
answerCut "White sto"
settle
answerCut "Black cou"
settle
check "a reply with no full stop is reported, not written" \
    [expr {![dict exists $::results [list phase opening "cut prompt three"]]}]
check "and the reason is recorded" \
    [expr {[string first "cut off" \
        [dict get $::errors [list phase opening "cut prompt three"]]] >= 0}] $::errors

# Gemini and DeepSeek are sent no budget, so a retry with a bigger one would
# only repeat the same request: the whole sentences are kept straight away.
set ::asked {}
set ::auto_comment::provider gemini
runIt [list [item phase opening "cut prompt four" 500]]
answerCut "White stood better. Black could not"
settle
set ::auto_comment::provider ""
checkEq "a provider that takes no budget is not asked again" [llength $::asked] 1
checkEq "and its whole sentences are kept" \
    [dict get $::results [list phase opening "cut prompt four"]] "White stood better."

puts "\nthe cache answers the second run"

::reviewprose::clearCache
set ::asked {}
runIt $prompts
answer "again"
settle
answer "again too"
settle
set ::asked {}
runIt $prompts
settle
checkEq "nothing was sent again" [llength $::asked] 0
checkEq "and the run still finished" $::done 1
checkEq "with the cached answer under its key" \
    [dict get $::results [list move 1 "move prompt"]] "again"

puts "\na failed request is dropped, not fatal"

::reviewprose::clearCache
set ::asked {}
runIt $prompts
answer "ERROR: no model"
settle
checkEq "the next prompt still ran" [llength $::asked] 2
answer "the phase"
settle
checkEq "the good answer is written" [dict size $::results] 1
checkEq "the failure is recorded" [dict size $::errors] 1
checkEq "and the run finished" $::done 1
checkEq "the failure is not text" [dict get $::results [list phase opening "phase prompt"]] "the phase"

puts "\na reply for a question that is no longer outstanding is ignored"

::reviewprose::clearCache
set ::asked {}
runIt $prompts
set firstCb [lindex $::asks 0 2]
answer "right"
settle
checkEq "the first answer moved the queue on" \
    [dict get [::reviewprose::status] done] 1
checkEq "and the second question was asked" [lindex $::asked 1 0] "phase prompt"
# The same callback again: a duplicated or retried delivery of a question that
# is already answered. It must not advance the queue past the question that is
# now outstanding, and it must not replace the answer that landed.
{*}$firstCb "duplicate"
settle
checkEq "a repeated answer does not advance the queue again" \
    [dict get [::reviewprose::status] done] 1
answer "the phase"
settle
checkEq "the recorded answer is still the first one" \
    [dict get $::results [list move 1 "move prompt"]] "right"
checkEq "both answers landed" [dict size $::results] 2
checkEq "and the run finished" $::done 1

puts "\ncancel stops before the next prompt"

::reviewprose::clearCache
set ::asked {}
set ::cancelled {}
runIt [list [item move 4 "slow"] [item move 5 "never"]]
::reviewprose::cancel
settle
checkEq "the outstanding request was cancelled" [llength $::cancelled] 1
checkEq "and the next prompt was never sent" [llength $::asked] 1
checkEq "the run says it was cancelled" $::wasCancelled 1
checkEq "and it finished" $::done 1
checkEq "keeping nothing, because nothing had arrived" [dict size $::results] 0

puts "\na cancelled answer cannot land in the next run"

::reviewprose::clearCache
set ::asked {}
runIt [list [item move 6 "first run"]]
set stale [lindex $::asks 0 2]
set ::asks [lrange $::asks 1 end]
::reviewprose::cancel
settle
# A new run, then the old request's reply. It belongs to no live question.
runIt [list [item move 7 "second run"]]
{*}$stale "answer to a dead run"
settle
checkEq "the dead run's answer is not given to the live one" [dict size $::results] 0
checkEq "and the live run is still waiting" $::done 0
answer "fresh"
settle
checkEq "its own answer is recorded" \
    [dict get $::results [list move 7 "second run"]] "fresh"
checkEq "and the run finished" $::done 1

puts "\na reply delivered after the cancel is refused, not written"

# The kill is best-effort: on Windows the fallback can leave a curl running, and
# the reply it eventually writes is still delivered to the callback the transport
# was given. That delivery must not become prose, and it must not reopen the run
# that Cancel closed.
::reviewprose::clearCache
set ::asked {}
runIt [list [item move 10 "slow"] [item move 11 "never"]]
set late [lindex $::asks 0 2]
set ::asks [lrange $::asks 1 end]
::reviewprose::cancel
settle
set progressBefore [llength $::progress]
set resultsBefore [dict size $::results]
set raised [catch { {*}$late "prose nobody asked for" } why]
check "the late reply raises nothing" [expr {$raised == 0}] $why
settle
checkEq "it is not recorded" [dict size $::results] $resultsBefore
checkEq "the run does not advance" [llength $::progress] $progressBefore
checkEq "and it stays cancelled" $::wasCancelled 1
checkEq "with nothing queued behind it" [llength $::asked] 1

puts "\nthe prose the model writes"

# The summary answers in labelled lines. Cleaning must not fold them together,
# or OPENING becomes part of the summary; an older three-line reply is the
# fixture.
set three "SUMMARY: one.\nLEVEL: two.\nOPENING: three."
checkEq "the summary keeps its labelled lines" [::reviewprose::clean $three] $three
checkEq "a typographic dash becomes ascii" \
    [::reviewprose::clean "a [format %c 8211] b"] "a - b"
checkEq "a curly quote becomes ascii" \
    [::reviewprose::clean "it[format %c 8217]s"] "it's"
checkEq "brackets cannot open a token of ours" \
    [::reviewprose::clean "text \[Coach\] more"] "text Coach more"
checkEq "surrounding quotes come off" \
    [::reviewprose::clean "\"a note\""] "a note"
# There is no character cap: a long answer is kept in full, and the labelled
# lines it ends with survive. clean() used to cut anything past 1200 characters
# and the cut took a summary's OPENING: line with it.
set long ""
for {set i 0} {$i < 40} {incr i} {
    append long "Sentence number [expr {$i + 1}] is long enough to fill a line. "
}
check "the long answer is well over the old cap" \
    [expr {[string length [string trim $long]] > 1200}]
set keptLong [::reviewprose::clean $long]
check "a long answer is not cut" \
    [expr {$keptLong eq [string trim $long]}] "kept [string length $keptLong] of [string length [string trim $long]]"
set longSum "SUMMARY: [string trim $long]\nOPENING: French: Advance"
set keptSum [::reviewprose::clean $longSum]
check "and a long summary keeps its labelled lines" \
    [expr {$keptSum eq $longSum}] "kept [string length $keptSum] of [string length $longSum]"
check "with the OPENING line still at its start" \
    [expr {[string first "\nOPENING: French: Advance" $keptSum] >= 0}] $keptSum
checkEq "the whole sentences are what is kept" \
    [::reviewprose::wholeSentences "One. Two. Three was still bei"] "One. Two."
checkEq "a Chinese reply cut mid-sentence keeps its whole sentences" \
    [::reviewprose::wholeSentences "\u4e00\u3002\u4e8c\u3002\u4e09\u662f"] "\u4e00\u3002\u4e8c\u3002"
checkEq "and a Hindi one ends at its danda" \
    [::reviewprose::wholeSentences "\u090f\u0915 \u0964 \u0926\u094b"] "\u090f\u0915 \u0964"
checkEq "a reply with no full stop keeps nothing" \
    [::reviewprose::wholeSentences "One two three"] ""
checkEq "an empty answer stays empty" [::reviewprose::clean "   "] ""

puts "\nthe status a caller can ask for"

check "an idle queue says so" \
    [expr {[dict get [::reviewprose::status] active] == 0}]
::reviewprose::clearCache
runIt [list [item move 8 "a"] [item move 9 "b"]]
checkEq "a running queue knows its place" \
    [list [dict get [::reviewprose::status] active] [dict get [::reviewprose::status] done] \
          [dict get [::reviewprose::status] total]] {1 0 2}
::reviewprose::cancel
settle

puts "\none request carries the whole game's questions"

# Every fact a question is built from is in hand before the first one is asked, so
# the questions can travel in one request: one round trip per game instead of one
# per comment. These two halves - the prompt and the parse - are what makes that
# safe; the queue still asks one at a time.
set items [list \
    [dict create kind moment key 5 prompt "Why was 3.Nf3 a mistake?"] \
    [dict create kind phase key opening prompt "How did the opening go?"]]
set prompt [::reviewprose::batchPrompt $items "game 7, White 2100"]
check "the batch names every question" \
    [expr {[string first "\[moment 5\]" $prompt] >= 0 \
        && [string first "\[phase opening\]" $prompt] >= 0}]
check "it carries the facts once, not once per question" \
    [expr {[string first "game 7, White 2100" $prompt] >= 0}]
check "and states the answer contract" \
    [expr {[string first "in square brackets" $prompt] >= 0}]
# The contract wraps questions that ask for their own shape (the summary wants
# labelled lines), so it must allow an answer to run on. Demanding "one
# line, one or two sentences" of every answer contradicted them, and a reasoning
# model spends its time on the contradiction instead of the answer.
check "and lets an answer run past one line" \
    [expr {[string first "run over several lines" $prompt] >= 0}]
check "without dictating a shape the questions contradict" \
    [expr {[string first "one or two sentences" $prompt] < 0}]

# Facts and questions are two named sections with a banner between them, and the
# questions are numbered. Both sides used to open with a bracketed heading -
# `[facts game]` and `[moment 5]` in one run - so nothing said where the
# reference material stopped, or that the questions were a series rather than
# more facts. The model had to guess, and a model that guesses answers a fact.
set rich [list \
    [dict create kind summary key 0 prompt "The summary, for this game.\nFACTS:\n\[facts game\]\nthe game" rules "summary rules" ask "The summary, for this game."] \
    [dict create kind phase key opening prompt "The opening, for this game.\nFACTS:\n\[facts game\]\nthe game" rules "phase rules" ask "The opening, for this game."] \
    [dict create kind phase key middlegame prompt "The middlegame, for this game.\nFACTS:\n\[facts game\]\nthe game" rules "phase rules" ask "The middlegame, for this game."]]
set rp [::reviewprose::batchPrompt $rich]
set before [string range $rp 0 [expr {[string first "END OF FACTS" $rp] - 1}]]
set after [string range $rp [string first "END OF FACTS" $rp] end]
check "the request says which section is reference material" \
    [expr {[string first "FACTS (reference material" $rp] >= 0}]
check "and where the facts end and the questions begin" \
    [expr {[string first "END OF FACTS" $rp] >= 0 && [string first "QUESTIONS (3)" $rp] >= 0}] $rp
check "no fact heading appears among the questions" \
    [expr {[string first "\[facts " $after] < 0}] $after
check "the questions are numbered as a series" \
    [expr {[string first "QUESTION 1 of 3 - answer as \[summary 0\]:" $rp] >= 0 \
        && [string first "QUESTION 2 of 3 - answer as \[phase opening\]:" $rp] >= 0 \
        && [string first "QUESTION 3 of 3 - answer as \[phase middlegame\]:" $rp] >= 0}] $rp
# The same rules for two questions of a kind are written once, above that kind's
# questions: the batch exists to stop the shared text travelling per question.
check "the shared rules of a kind are sent once" \
    [expr {[string first "phase rules" $rp] >= 0 \
        && [string last "phase rules" $rp] == [string first "phase rules" $rp]}] $rp
check "and each question carries only what is particular to it" \
    [expr {[string first "The middlegame, for this game." $after] >= 0}] $after
check "the contract shows an answer label this run really carries" \
    [expr {[string first "\[phase opening\]: the answer" $rp] >= 0}] $rp

# A question may name the label it is answered under: an annotation answers as
# the move it is about, which is also the section it names.
checkEq "a question answers under its own label" \
    [::reviewprose::itemId [dict create kind moment key 16 label {move 8, Black}]] \
    {move 8, Black}
checkEq "and a question without one keeps the key it was queued by" \
    [::reviewprose::itemId [dict create kind moment key 16]] {moment 16}

set reply "\[moment 5\]: 3.Nf3 dropped a pawn.\n\[phase opening\]: Black equalised early."
set answers [::reviewprose::parseBatch $reply $items]
checkEq "an answer lands on the question it was asked about" \
    [dict get $answers "moment 5"] "3.Nf3 dropped a pawn."
checkEq "and so does the next one" [dict get $answers "phase opening"] "Black equalised early."

# A model that wraps a line must not lose half a sentence, and an id nobody asked
# about must never be placed on a move.
set wrapped "\[moment 5\]: 3.Nf3 dropped\na pawn.\n\[phase opening\]: Black equalised.\n\[moment 99\]: not mine."
set answers [::reviewprose::parseBatch $wrapped $items]
checkEq "a wrapped answer keeps its second line" \
    [dict get $answers "moment 5"] "3.Nf3 dropped\na pawn."
checkEq "an id that was never asked is dropped" [dict exists $answers "moment 99"] 0

# A summary answer has labelled lines, and an older three-line reply is a good
# fixture: place's parseSummary reads them one per line, so joining continuation
# lines with a space turned a good answer into one sentence that carried the
# labels as prose.
set three "\[summary\]: SUMMARY: the game turned on move 9.\nLEVEL: both club players.\nOPENING: French"
set answers [::reviewprose::parseBatch $three [list [dict create kind summary key 0 label summary prompt "s"]]]
checkEq "a summary answer keeps its three lines" \
    [dict get $answers summary] "SUMMARY: the game turned on move 9.\nLEVEL: both club players.\nOPENING: French"

# A model that second-guesses itself mid-reply writes a bracketed token that is
# not a label ("[move 26? no] - QUESTION 6:"); that line must not land in the
# answer above it.
set stray "\[moment 5\]: an answer.\n\[move 26? no\] - QUESTION 6:\n\[phase opening\]: another."
set answers [::reviewprose::parseBatch $stray $items]
checkEq "a stray bracketed line does not join the answer above" \
    [dict get $answers "moment 5"] "an answer."

# The reply's shape is not the model's strong suit. It may echo the question
# header it was given, bold the label, or put a space before the colon; the
# answer is there in each case, and refusing the shape throws it away.
set echoed "QUESTION 1 of 2 - answer as \[moment 5\]: 3.Nf3 dropped a pawn.\nQUESTION 2 of 2 - answer as \[phase opening\]: Black equalised."
set answers [::reviewprose::parseBatch $echoed $items]
checkEq "an echoed question header still opens its answer" \
    [dict get $answers "moment 5"] "3.Nf3 dropped a pawn."
checkEq "and the next one does too" \
    [dict get $answers "phase opening"] "Black equalised."

set bold "**\[moment 5\]:** 3.Nf3 dropped a pawn.\nAnswer: \[phase opening\] : Black equalised."
set answers [::reviewprose::parseBatch $bold $items]
checkEq "a bold label opens its answer" [dict get $answers "moment 5"] "3.Nf3 dropped a pawn."
checkEq "and so does one after a word, with a spaced colon" \
    [dict get $answers "phase opening"] "Black equalised."
# A bare mention of a label mid-prose is not an answer boundary.
set mention "\[moment 5\]: see \[phase opening\] for the rest."
set answers [::reviewprose::parseBatch $mention $items]
checkEq "a label mentioned in prose does not split the answer" \
    [dict get $answers "moment 5"] "see \[phase opening\] for the rest."

# "no answer" is the model declining, which is a failed item, not prose.
set answers [::reviewprose::parseBatch "\[moment 5\]: no answer" $items]
checkEq "a declined question is not prose" [dict exists $answers "moment 5"] 0

puts "\nthe transport, when nothing answers"

# Wait for the queue to reach a state on its own: a retry comes back on the event
# loop, after its backoff.
proc settleFor {cond} {
    for {set i 0} {$i < 200} {incr i} {
        if {[uplevel 1 [list expr $cond]]} { return 1 }
        after 5 {set ::tick 1}
        vwait ::tick
        unset -nocomplain ::tick
    }
    return 0
}

set opener [item phase opening "opening ask"]
set openerKey [list phase opening "opening ask"]
# A millisecond between attempts, and an attempt that spent no time at all: the
# backoff and the ceiling are the two things a test cannot wait out itself.
set ::reviewprose::retryDelays {1 1}
set ::reviewprose::retryMaxSpent 60000

# A question whose request never reached the endpoint is asked again. Nothing
# answered, so no answer was bought and the question is still unanswered.
set ::asked {}
::reviewprose::clearCache
runIt [list $opener]
checkEq "the question goes out once" [llength $::asked] 1
answer "ERROR: request failed: no response from the endpoint (WinHTTP error 12029: cannot connect)"
checkEq "a failed attempt leaves nothing outstanding" [answersQueued] 0
check "the question is asked again after the backoff" [settleFor {[answersQueued] == 1}]
check "and nothing is reported as failed while the retry waits" [expr {!$::done}]
# The retry is answered: the answer is the run's, and the extra attempt is
# invisible in what the caller sees.
answer "The opening stayed level, and White held the pawn into the middlegame."
settle
checkEq "the retry's answer is the run's answer" \
    [dict get $::results $openerKey] \
    "The opening stayed level, and White held the pawn into the middlegame."
checkEq "and a run that answered after a retry reports no failure" [dict size $::errors] 0

# Three attempts and no more: an endpoint that stays down must not turn a review
# into a loop, and the reader is told how often the question was asked.
set ::asked {}
::reviewprose::clearCache
runIt [list $opener]
for {set i 0} {$i < 3} {incr i} {
    answer "ERROR: request failed: cannot connect"
    if {$i < 2} {
        check "attempt [expr {$i + 1}] is followed by another" [settleFor {[answersQueued] == 1}]
    }
}
settle
checkEq "the attempts stop at three" [llength $::asked] 3
check "the recorded failure says how many times it was asked" \
    [string match "*asked 3 times*" [dict get $::errors $openerKey]] [dict get $::errors $openerKey]

# A gateway's own 5xx is worth the same retry: the service behind it did not
# answer, so nothing was asked of any model and the wait costs nothing. A 500 is
# the request's own fault and is not repeated, and neither is a 4xx.
set ::asked {}
::reviewprose::clearCache
runIt [list $opener]
answer "ERROR: the endpoint answered HTTP 502: {\"error\":{\"message\":\"The request could not be completed. Please try again.\",\"code\":\"upstream_error\"}}"
check "a gateway's 502 is asked again" [settleFor {[answersQueued] == 1}]
answer "ERROR: the endpoint answered HTTP 500: something the request did"
settle
checkEq "a 500 is the request's own fault and is not asked again" [llength $::asked] 2
check "and a 4xx is not either" [expr {![::reviewprose::transient "the endpoint answered HTTP 401: bad key"]}]
check "while a 503 is" [::reviewprose::transient "the endpoint answered HTTP 503: unavailable"]
# The gateway's own words now follow the status, so a JSON-bodied 502 still names
# the status the classifier matches on - before this, the provider's message
# replaced it and the retry never fired for the case it was written for.
check "a 502 whose body carries the provider's message still names the status" \
    [::reviewprose::transient "the endpoint answered HTTP 502: The request could not be completed. Please try again."]
check "an endpoint curl cannot speak is not retried" \
    [expr {![::reviewprose::transient "request failed: curl: (1) Protocol \"nonesuch\" not supported"]}]

# A retry must never be forced on a model that is answering. The ceiling is the
# user's to set, so a short one cuts a healthy model off quickly - and a retry
# would re-pay the whole generation. What decides is the class of failure, not the
# clock: "still arriving when the ceiling ran out" means the model was working.
set ::asked {}
::reviewprose::clearCache
set ::reviewprose::retryMaxSpent 60000
runIt [list $opener]
answer "ERROR: request failed: the reply was still arriving when the 10 s ceiling ran out"
settle
checkEq "a reply that was still arriving when its ceiling expired is not asked again" [llength $::asked] 1
check "and the cut is recorded as the failure" \
    [string match "*still arriving*" [dict get $::errors $openerKey]] [dict get $::errors $openerKey]

# The same class by another transport's words: libcurl's total timeout, and the
# curl process's own message.
foreach spoken {
    "ERROR: request failed: Timeout was reached"
    "ERROR: request failed: Operation timed out after 180001 milliseconds with 0 bytes received"
} {
    set ::asked {}
    ::reviewprose::clearCache
    runIt [list $opener]
    answer $spoken
    settle
    checkEq "a total timeout is a model that was working, not a blip: $spoken" \
        [llength $::asked] 1
}

# A WinHTTP timeout before the request got out is not a model that was
# answering: the connect/send phase failed, nothing reached the endpoint, and
# it is asked again even after a wait longer than the quick-failure cut-off.
set ::asked {}
::reviewprose::clearCache
set ::reviewprose::retryMaxSpent 5
runIt [list $opener]
after 20 {set ::tick 1}
vwait ::tick
unset -nocomplain ::tick
answer "ERROR: request failed: the request could not be sent (WinHTTP error 12002: timed out)"
check "a WinHTTP timeout while sending is asked again" \
    [settleFor {[answersQueued] == 1}]
checkEq "and the request was sent a second time" [llength $::asked] 2
answer "The answer after the send timeout."
settle
check "the retry finishes the question" [expr {[dict size $::results] == 1}]
set ::reviewprose::retryMaxSpent 60000

# A WinHTTP timeout once the endpoint had the request (no answer received, or
# the reply stopped arriving) is still a model that was working: not repeated.
foreach spoken {
    "ERROR: request failed: no answer was received (WinHTTP error 12002: timed out)"
    "ERROR: request failed: the reply stopped arriving (WinHTTP error 12002: timed out)"
    "ERROR: request failed: the reply could not be read (WinHTTP error 12002: timed out)"
} {
    set ::asked {}
    ::reviewprose::clearCache
    runIt [list $opener]
    answer $spoken
    settle
    checkEq "a receive-phase WinHTTP timeout is not asked again: $spoken" [llength $::asked] 1
}

# An idle timeout is the one late failure that IS retried: nothing arrived for
# minutes means the connection stopped answering, and the user's idle setting
# decided how long to wait - the quick-failure cut-off is about a model that was
# still generating.
set ::asked {}
::reviewprose::clearCache
set ::reviewprose::retryMaxSpent 5
runIt [list $opener]
after 20 {set ::tick 1}
vwait ::tick
unset -nocomplain ::tick
answer "ERROR: request failed: nothing arrived for 5 minutes"
check "an idle timeout is asked again however long it waited" [settleFor {[answersQueued] == 1}]
checkEq "and the request was sent a second time" [llength $::asked] 2
answer "the answer after the idle timeout"
settle
check "and the retried request finishes the question" \
    [expr {[dict size $::results] == 1}]
set ::reviewprose::retryMaxSpent 60000

# The two reasons the shared redirect rule writes: a chain that ran out of ceiling
# between hops (the last hop answered 3xx, so the chain was working) and a refusal
# to send the key down to http. Neither is worth a second request, and the ceiling
# one is not caught by the clock either - with a ceiling shorter than the cut-off
# it would look like a quick refusal.
foreach spoken {
    "ERROR: request failed: the 10 s ceiling ran out before the request was answered"
    "ERROR: request failed: the endpoint redirected to http://api.example.com/v1, which is not https: the request and its key were not sent in clear text"
} {
    set ::asked {}
    ::reviewprose::clearCache
    runIt [list $opener]
    answer $spoken
    settle
    checkEq "a chain that answered its hops is not asked again, and neither is a downgrade: [string range $spoken 7 60]" \
        [llength $::asked] 1
}

# The quick-failure cut-off applies to every class that survives classification,
# not only to the unrecognised ones: a connection that dies late may have been
# generating for minutes, and a retry re-pays exactly that.
set ::asked {}
::reviewprose::clearCache
set ::reviewprose::retryMaxSpent 5
runIt [list $opener]
after 20 {set ::tick 1}
vwait ::tick
unset -nocomplain ::tick
answer "ERROR: request failed: no connection to the endpoint could be opened (WinHTTP error 12029: cannot connect)"
settle
checkEq "a connection that dies late is recorded, not repeated" [llength $::asked] 1
set ::reviewprose::retryMaxSpent 20000

# A setting the request cannot work with is not a transport failure either:
# asking again sends the same unusable request.
set ::asked {}
::reviewprose::clearCache
runIt [list $opener]
answer "ERROR: request failed: the endpoint URL is not http or https: \"api.example.com\""
settle
checkEq "an unusable setting is not asked again" [llength $::asked] 1
set ::reviewprose::retryMaxSpent 20000

# The retry budget is the run's, not the question's: an endpoint that is down must
# not turn a fourteen-question review into forty requests.
set ::reviewprose::retryBudget 1
set ::asked {}
::reviewprose::clearCache
runIt [list $opener [item phase middlegame "middlegame ask"]]
answer "ERROR: request failed: no connection to the endpoint could be opened (WinHTTP error 12029: cannot connect)"
check "the run's one retry is spent on the first question" [settleFor {[answersQueued] == 1}]
answer "ERROR: request failed: no connection to the endpoint could be opened (WinHTTP error 12029: cannot connect)"
# The second question's own attempt, which the spent budget leaves unrepeated.
check "the second question is asked once" [settleFor {[answersQueued] == 1}]
answer "ERROR: request failed: no connection to the endpoint could be opened (WinHTTP error 12029: cannot connect)"
settle
checkEq "no question after the budget gets a retry" [llength $::asked] 3
checkEq "and both failures are recorded" [dict size $::errors] 2
set ::reviewprose::retryBudget 3

# An HTTP answer is the endpoint's own reply, and repeating it repeats a request
# that was answered: a refused key stays refused, and a spent window is waited
# out rather than hammered.
set ::asked {}
::reviewprose::clearCache
runIt [list $opener]
answer "ERROR: the endpoint answered HTTP 429: quota window spent"
settle
checkEq "an HTTP answer is never asked again" [llength $::asked] 1
check "and the endpoint's own reason reaches the caller" \
    [string match "*HTTP 429*" [dict get $::errors $openerKey]] [dict get $::errors $openerKey]

# An attempt that spent its whole ceiling was not a blip: the endpoint was
# reachable and slow, and another 180 s of the same waiting buys nothing.
set ::asked {}
::reviewprose::clearCache
set ::reviewprose::retryMaxSpent 0
runIt [list $opener]
after 10 {set ::tick 1}
vwait ::tick
unset -nocomplain ::tick
# A reason that classification would otherwise retry: the elapsed gate is the only
# thing that can stop this one, which is what the check is about.
answer "ERROR: request failed: no connection to the endpoint could be opened (WinHTTP error 12029: cannot connect)"
settle
checkEq "a retryable class that arrived late is still not asked again" [llength $::asked] 1
set ::reviewprose::retryMaxSpent 20000

# A reply cut at its budget is re-asked with a bigger one, and that re-ask is not a
# transport attempt: if it then fails, the retry it gets is the FIRST one (a 2 s
# wait, the whole allowance intact) and it carries the raised budget rather than
# falling back to no cap.
set ::asked {}
::reviewprose::clearCache
set ::reviewprose::retryDelays {1 1}
runIt [list [item phase opening "opening ask" 100]]
set ::auto_comment::cutOff 1
answer "The opening stayed level, and White held the pawn into the middlegame, but the sentence was still"
set ::auto_comment::cutOff 0
checkEq "the cut answer is re-asked with a bigger budget" [lindex [lindex $::asked 1] 1] 200
answer "ERROR: request failed: no connection to the endpoint could be opened (WinHTTP error 12029: cannot connect)"
check "the cut answer's re-ask failing earns the first retry" [settleFor {[answersQueued] == 1}]
checkEq "and that retry keeps the raised budget, not no cap" [lindex [lindex $::asked 2] 1] 200
# Two failures, three requests: the re-ask did not spend a retry, and the count a
# reader is shown is the number of transport attempts.
answer "ERROR: request failed: no connection to the endpoint could be opened (WinHTTP error 12029: cannot connect)"
check "the second failure earns the second retry" [settleFor {[answersQueued] == 1}]
answer "ERROR: request failed: no connection to the endpoint could be opened (WinHTTP error 12029: cannot connect)"
settle
checkEq "three transport attempts in all, the cut re-ask among neither" [llength $::asked] 4
check "and the failure names the transport attempts it took" \
    [string match "*asked 3 times*" [dict get $::errors $openerKey]] [dict get $::errors $openerKey]
set ::reviewprose::retryDelays {2000 8000}

# Cancel while a retry is waiting in its backoff: nothing has been sent, and the
# timer is what stops the attempt the reader never asked for.
set ::asked {}
::reviewprose::clearCache
set ::reviewprose::retryDelays {300 300}
runIt [list $opener]
answer "ERROR: request failed: cannot connect"
::reviewprose::cancel
after 400 {set ::tick 1}
vwait ::tick
unset -nocomplain ::tick
checkEq "a cancel during the backoff stops the retry that had not been sent" [llength $::asked] 1
checkEq "and the run closes as cancelled" $::wasCancelled 1
set ::reviewprose::retryDelays {2000 8000}

puts "\nwhat the model is writing reaches the live view, and stops with the run"

# The queue is the one seam the review gives a model question: the live view hangs
# off the same request, so the text a reader sees while a question is being
# answered is the queue's, bound to the run and the question it was asked for.
set ::live {}
set ::liveThink {}
set ::done 0
set ::results {}
set ::asks {}
::reviewprose::clearCache
::reviewprose::run [list [item move 1 "move prompt"] [item phase opening "phase prompt"]] \
    "" [list apply {{r e c} {set ::results $r ; set ::done 1}}] \
    [list apply {{text {thinking ""}} {lappend ::live $text ; lappend ::liveThink $thinking}}]
set prog [lindex [lindex $::asks 0] 3]
check "a request carries a progress command when a view is watching" [expr {$prog ne ""}]
{*}$prog "" ""
{*}$prog "The knight " "checking the square"
{*}$prog "The knight goes to f3." "checking the square done"
checkEq "each piece reaches the view, in order" $::live \
    [list "" "The knight " "The knight goes to f3."]
checkEq "and the model's thinking reaches it in its own field" $::liveThink \
    [list "" "checking the square" "checking the square done"]
answer "The knight goes to f3."
settle
check "the next question has a progress command of its own" \
    [expr {[llength $::asks] == 1 && [lindex [lindex $::asks 0] 3] ne ""}]
# The second question is open: a chunk for the first one's request is dropped by
# the transport, and one that does arrive is the second question's.
set ::live {}
set ::liveThink {}
{*}[lindex [lindex $::asks 0] 3] "The opening " "thinking twice"
checkEq "the second question's partial answer is shown" $::live [list "The opening "]
checkEq "with the thinking that came with it" $::liveThink [list "thinking twice"]
answer "The opening was level."
settle
checkEq "and the run finishes as before" $::done 1

# Nobody watching: the request is asked with no progress command at all, so a
# caller that does not want a live view pays nothing for the option.
set ::asks {}
::reviewprose::clearCache
set ::done 0
::reviewprose::run [list [item move 2 "quiet prompt"]] "" \
    [list apply {{r e c} {set ::done 1}}]
checkEq "a run with no view asks with no progress command" \
    [lindex [lindex $::asks 0] 3] ""
::reviewprose::cancel

# Cancel: a chunk the transport still delivers for a cancelled run reaches no
# view, exactly as its answer would not become prose.
set ::live {}
set ::done 0
set ::asks {}
::reviewprose::clearCache
::reviewprose::run [list [item move 3 "cancelled prompt"]] "" \
    [list apply {{r e c} {set ::done 1}}] \
    [list apply {{text} {lappend ::live $text}}]
set staleProg [lindex [lindex $::asks 0] 3]
{*}$staleProg "half a sen"
::reviewprose::cancel
set ::live {}
{*}$staleProg "half a sentence that arrived after the cancel"
checkEq "a cancelled run shows nothing more" $::live {}

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
