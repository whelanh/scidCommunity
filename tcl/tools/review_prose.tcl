# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_prose.tcl -- run the coach prompts without blocking the board.
#
# The prompts themselves come from review_coach.tcl; this is the queue. One
# request at a time, through ::auto_comment's provider, with progress, cancel
# and an in-session cache. A request that fails is dropped: prose is an extra,
# and a missing model must not cost the review.
#
# No PGN writing here; the caller decides where the text lands
# (::reviewcoach::place).

namespace eval ::reviewprose {
    variable job {}
    variable cache [dict create]
    # A question the transport could not deliver was never put to the model: no
    # answer, no tokens, nothing to lose by asking it again. These are the waits
    # between those attempts, in milliseconds - 2 s, then 8 s, so a run makes
    # three attempts at most - and the backoff is what rides out an outage of
    # seconds. A test sets the list short; nothing else does.
    variable retryDelays {2000 8000}
    # How many retries the RUN may spend, not the question: an endpoint that is
    # down must not turn a fourteen-question review into forty requests.
    variable retryBudget 3
    # The cut-off for a failure that says nothing about why it failed. A refusal
    # arrives in milliseconds and a name that does not resolve in seconds, so a
    # request that ran longer was doing something; it is not repeated. This is a
    # fallback, not the rule: the classes that must never be retried (a reply that
    # was still arriving when its ceiling expired, a total timeout) are named in
    # ::reviewprose::transient, because the ceiling is the user's to set and can be
    # shorter than this cutoff.
    variable retryMaxSpent 20000
    # A run's identity. A reply carries the id it was asked under, so an answer
    # that arrives after its run was cancelled - or after the next run started -
    # cannot be recorded against a question it never answered.
    variable seq 0
}

# Clean what a model wrote before it is stored. auto_comment already normalises
# markdown and SAN in finishReply/cleanupText; this adds the review's own rules:
# one paragraph's worth of text, no surrounding quotes, no runaway length.
proc ::reviewprose::clean {text} {
    if {[llength [info commands ::auto_comment::cleanupText]]} {
        catch { set text [::auto_comment::cleanupText $text] }
    }
    # Typographic punctuation is mapped to ASCII before it reaches the PGN:
    # scid reads comments in the host codepage, so a UTF-8 em dash arrives as
    # mojibake. Accented letters are real text and are left alone.
    set q [format %c 34]
    set map [list [format %c 8212] - [format %c 8211] - [format %c 8216] ' \
        [format %c 8217] ' [format %c 8220] $q [format %c 8221] $q \
        [format %c 8230] ... [format %c 160] { }]
    set text [string map $map $text]
    set text [string trim $text]
    regsub {^["'“”]+} $text "" text
    regsub {["'“”]+$} $text "" text
    # Line structure is kept: the summary answers in three labelled lines, and
    # flattening them would fold LEVEL and OPENING into the summary. Runs of
    # blank lines collapse to one line break, and each line is trimmed.
    regsub -all {[ \t]+} $text " " text
    regsub -all {\s*\n\s*} $text "\n" text
    set text [join [lmap l [split $text "\n"] {string trim $l}] "\n"]
    set text [string trim $text]
    # A comment's brackets are structural: a model must not close our block or
    # open a token of its own.
    regsub -all {[\[\]]} $text "" text
    set text [string trim $text]
    # A cap, not a target: a model that ignores the prompt's length must not
    # put a page into the scoresheet, but a sentence cut in the middle of a
    # word reads as a bug in the review, so the cap takes whole sentences.
    if {[string length $text] > 1200} {
        set text [wholeSentences [string range $text 0 1199]]
    }
    return $text
}

# Whether the transport's last reply was cut off at its token limit. The answer
# text cannot say so - a model that runs out of budget mid-sentence returns text
# like any other - so the transport is asked, and the prose queue reads this
# from inside the callback it has just received.
proc ::reviewprose::wasCut {} {
    if {[info exists ::auto_comment::cutOff]} { return $::auto_comment::cutOff }
    return 0
}

# The answer's whole sentences: everything up to the last full stop that is
# followed by more text. The sentence the model was still writing is dropped,
# because half of it is not what it meant to say.
proc ::reviewprose::wholeSentences {text} {
    set text [string trim $text]
    # Text that ends on a sentence end is whole: the model stopped at a full
    # stop, so there is no half-written sentence to drop. This is asked first
    # because the form below matches greedily up to the last full stop followed by
    # whitespace, and trim has just removed that whitespace - every complete
    # two-sentence answer lost its last sentence.
    # The full-width stops and the Devanagari danda end a sentence too, and a
    # Chinese or Japanese sentence end is followed by the next sentence with no
    # space between them.
    if {[regexp {[.!?\u2026\u3002\uff01\uff1f\u0964]["'\u201d\u2019)\]]*$} $text]} { return $text }
    if {[regexp {^(.*(?:[.!?\u2026]["'\u201d\u2019)\]]*(?=\s)|[\u3002\uff01\uff1f\u0964]["'\u201d\u2019)\]]*))} $text -> keep]} {
        return [string trim $keep]
    }
    return ""
}

proc ::reviewprose::cacheKey {item} {
    return [list [dict get $item kind] [dict get $item key] [dict get $item prompt]]
}

# ::reviewprose::batchPrompt
#   One prompt carrying every question of a run, so a review costs one request
#   instead of one per comment. Every fact a question is built from is already in
#   hand when the first is asked, so the questions travel together; the answer is
#   parsed back into the same per-item results (::reviewprose::parseBatch), and
#   the per-item path remains the retry for anything the batch did not answer.
#
#   The contract is stated as instructions rather than a schema, because the
#   providers behind this are ordinary chat completions: each answer opens with
#   its question's label in square brackets and a colon, and the next numbered
#   question closes it.
#
#   `intro` is the run's own preamble (the review's facts), which the per-item
#   prompts share; it is sent once here.
#
#   The facts and the questions are two named sections with a banner between
#   them. They used to be one run of bracketed headings - `[facts game]`,
#   `[summary 0]` - so nothing marked where reference material stopped and the
#   asking began, and the questions carried no number to say they were a series.
#   The section names, the count and the numbering are all stated.
proc ::reviewprose::sectionWord {kind} {
    switch -- $kind {
        summary { return "summary" }
        phase   { return "phase paragraph" }
        moment  { return "move annotation" }
    }
    return $kind
}

# A block of prompt text with its trailing blank lines dropped: the batch joins
# blocks with a blank line of its own, and a block that ends in one double-spaces
# the next heading.
proc ::reviewprose::trimLines {text} {
    set lines [split $text "\n"]
    while {[llength $lines] && [string trim [lindex $lines end]] eq ""} {
        set lines [lrange $lines 0 end-1]
    }
    return [join $lines "\n"]
}

proc ::reviewprose::batchPrompt {items {intro ""}} {
    set n [llength $items]
    # The shape of each answer is its own question's business: the summary asks
    # for three labelled lines, a phase for a paragraph. Only the envelope is
    # fixed here: a numbered question opens an answer, and the next one closes
    # it. The example is built from this run's own second question, so it can
    # never show an id the run does not carry.
    set exNum [expr {$n >= 2 ? 2 : 1}]
    set exId [::reviewprose::itemId [lindex $items [expr {$n >= 2 ? 1 : 0}]]]
    set contract {}
    lappend contract "Answer every question below in one reply."
    lappend contract "This request has two sections. FACTS is reference material about the game and asks nothing. QUESTIONS is the only part that asks, and every question in it is numbered."
    lappend contract "How to answer:"
    lappend contract "- Answer every question, in the order it is numbered."
    lappend contract "- A question begins with a line of the form \"QUESTION $exNum of $n - answer as \[$exId\]:\". Begin its answer with that label in square brackets, a colon, then the answer:"
    lappend contract "    \[$exId\]: the answer"
    lappend contract "- An answer may run over several lines; the next QUESTION line starts the next answer. Do not restate the question."
    lappend contract "- Write each label exactly once, and write nothing outside the answers: no preamble, no headings of your own, no markdown, and no remarks about your own reply."
    lappend contract "- If a question cannot be answered, write its label with the words 'no answer' and nothing else."
    lappend contract "- Rules written under a group heading apply to every question in that group; a question may add to them, and both apply."
    set body {}
    # One document, sent once. Every prompt ends with the same FACTS block, so
    # it is hoisted in front of the questions instead of travelling with each
    # one: five copies of the game-level facts were most of a 16 KB request.
    # A prompt with no FACTS block (a caller that built its own) keeps its text.
    set doc ""
    set rules {}
    set asks {}
    set shared 1
    foreach item $items {
        set text [dict get $item prompt]
        set at [string first "\nFACTS:\n" $text]
        if {$at < 0} { set shared 0 ; break }
        set r [string range $text 0 [expr {$at - 1}]]
        set d [string range $text [expr {$at + 8}] end]
        if {$doc eq ""} { set doc $d } elseif {$d ne $doc} { set shared 0 ; break }
        lappend rules $r
        set ask ""
        catch { set ask [dict get $item ask] }
        lappend asks [expr {$ask ne "" ? $ask : $r}]
    }
    if {!$shared || [llength $rules] != [llength $items]} {
        set doc ""
        set asks {}
        foreach item $items { lappend asks [dict get $item prompt] }
    }
    set factsBody ""
    if {$intro ne ""} { set factsBody $intro }
    if {$doc ne ""} {
        if {$factsBody ne ""} { append factsBody "\n\n" }
        append factsBody $doc
    }
    set facts ""
    if {$factsBody ne ""} {
        set facts "FACTS (reference material about the game; nothing here is a question):\n$factsBody"
    }
    # The questions, numbered in the order they are asked, with the rules that
    # are shared by a kind written once above that kind's questions.
    lappend body "=========================== END OF FACTS ==========================="
    lappend body ""
    lappend body "QUESTIONS ($n) - answer these, and nothing in FACTS."
    lappend body "Rules shared by every question of a group are written once, under the group heading; each question then adds only what is particular to it."
    set seen [dict create]
    set i 0
    foreach item $items {
        incr i
        set kind [dict get $item kind]
        set id [::reviewprose::itemId $item]
        if {![dict exists $seen $kind]} {
            dict set seen $kind 1
            set r ""
            catch { set r [dict get $item rules] }
            if {$r ne ""} {
                set cnt 0
                foreach it $items { if {[dict get $it kind] eq $kind} { incr cnt } }
                lappend body ""
                if {$cnt == 1} {
                    lappend body "----- rules for the [sectionWord $kind] question -----"
                } else {
                    lappend body "----- rules for every [sectionWord $kind] ($cnt questions; they apply to each) -----"
                }
                foreach l [split [trimLines $r] "\n"] { lappend body $l }
            }
        }
        lappend body ""
        lappend body "QUESTION $i of $n - answer as \[$id\]:"
        foreach l [split [trimLines [lindex $asks [expr {$i - 1}]]] "\n"] { lappend body $l }
    }
    set parts {}
    lappend parts [join $contract "\n"]
    if {$facts ne ""} { lappend parts $facts }
    lappend parts [join $body "\n"]
    return [join $parts "\n\n"]
}

# The id a question is answered under: the label the model is told to write.
# A question that carries one names itself in the reader's terms - "move 8,
# Black", which is also the section that question is about - while the machine's
# own key ("moment 16", a ply) reads like a move number and is not one. A caller
# that built its own prompt keeps {kind key}.
proc ::reviewprose::itemId {item} {
    if {[dict exists $item label] && [dict get $item label] ne ""} {
        return [dict get $item label]
    }
    return "[dict get $item kind] [dict get $item key]"
}

# ::reviewprose::parseBatch
#   The answers in a batch reply, as a dict keyed by each question's label
#   (::reviewprose::itemId) -> text. A line whose id is
#   not one of the questions is dropped: an answer cannot be placed on a move it
#   was not asked about. Text that arrives without a whole sentence is kept as it
#   is - the writer has the final say on what a comment looks like, and a batch
#   answer that is short is still an answer.
proc ::reviewprose::parseBatch {text items} {
    set out [dict create]
    set known [dict create]
    foreach item $items { dict set known [::reviewprose::itemId $item] 1 }
    # The reply is read line by line, and a line carrying a label opens an
    # answer. The label need not open the line: the model is given headers of the
    # form "QUESTION 3 of 5 - answer as [phase opening]:" and may echo one, bold
    # it, or write "Answer: [phase opening]:" - refusing those loses an answer
    # that is right there. The first KNOWN label followed by a colon opens an
    # answer; anything else is a continuation of the answer open above, because
    # dropping continuation lines loses half a sentence.
    set current ""
    foreach line [split [string map [list "\r\n" "\n" "\r" "\n"] $text] "\n"] {
        set line [string trim $line]
        if {$line eq ""} { continue }
        set id ""
        set at -1
        foreach k [dict keys $known] {
            set i [string first "\[$k\]" $line]
            if {$i >= 0 && ($at < 0 || $i < $at)} { set at $i ; set id $k }
        }
        if {$id ne ""} {
            set rest [string range $line [expr {$at + [string length $id] + 2}] end]
            regsub {^\s*\**\s*} $rest "" rest
            if {[regexp {^:+\s*\**\s*(.*)$} $rest -> body]} {
                set current $id
                dict set out $current [string trim $body]
                continue
            }
        }
        # A label nobody asked about closes the open answer: its text must never
        # be placed on the question above it. A model that talks to itself
        # ("[move 26? no] - QUESTION 6:") must not have that line land in the
        # previous answer, so any line opening with a bracketed token counts.
        if {[regexp {^\[[^]]+\]} $line]} {
            set current ""
            continue
        }
        # Continuation lines keep their line break: the summary's answer is three
        # labelled lines and parseSummary reads them one per line, so joining
        # with a space turns three answers into one unparseable sentence. The
        # phase and move blocks flatten their text when they are placed, so a
        # wrapped paragraph is unaffected.
        if {$current ne ""} {
            dict set out $current "[dict get $out $current]\n$line"
        }
    }
    # "no answer" is the model saying it cannot answer, which is a failed item,
    # not prose that happens to read that way.
    foreach id [dict keys $out] {
        if {[string trim [dict get $out $id]] eq "no answer"} {
            dict unset out $id
        }
    }
    return $out
}

# ::reviewprose::run
#   Ask the provider every prompt in `prompts`, in order, one at a time. Answers
#   are keyed by {kind key prompt}, so a second review of the same game in the
#   same session is served from the cache. Returns 1 when the queue started, 0
#   when one was already running.
#
#   onProgress is called as {*}$cmd <done> <total> <kind> <key> <text> <error>
#   - "0 of N" before the first request, so a caller that is counting has
#   something to say while the model thinks.
#   onText, when given, is called as {*}$cmd <answer so far> <thinking so far>
#   for the question in flight: once with "" "" when its request opens, then with
#   the partial answer and reasoning the transport reports, and stopped with the
#   run. Nothing is called for it when it is empty.
#   onDone is called as {*}$cmd <results> <errors> <cancelled>.
proc ::reviewprose::run {prompts onProgress onDone {onText ""}} {
    variable job
    variable seq
    if {[dict size $job] && [dict get $job active]} { return 0 }
    incr seq
    set job [dict create id $seq prompts $prompts index 0 results {} errors {} \
        active 1 cancelled 0 token "" retried 0 attempt 0 started 0 max 0 timer "" \
        retries 0 onProgress $onProgress onDone $onDone onText $onText]
    if {$onProgress ne ""} {
        catch { {*}$onProgress 0 [llength $prompts] {} {} {} {} }
    }
    ::reviewprose::next
    return 1
}

proc ::reviewprose::next {} {
    variable job
    variable cache
    if {![dict size $job] || ![dict get $job active]} { return }
    set id [dict get $job id]
    set i [dict get $job index]
    set prompts [dict get $job prompts]
    if {$i >= [llength $prompts]} {
        ::reviewprose::finish
        return
    }
    set item [lindex $prompts $i]
    set key [cacheKey $item]
    if {[dict exists $cache $key]} {
        ::reviewprose::record $id $item [dict get $cache $key] ""
        return
    }
    # The callback is bound to the run and to the item it was asked for: a reply
    # for the wrong question, or for a run that is over, is not recorded.
    # The attempt count belongs to the question, not to the run: a retry is
    # counted for the one question that is outstanding.
    dict set job retried 0
    dict set job attempt 0
    dict set job started 0
    dict set job max 0
    dict set job timer ""
    ::reviewprose::ask $id $item
    return
}

# Ask one question, with the budget it was given. The budget is 0 unless the item
# carries one, and 0 means "send no cap": a cap is on the model's thinking as well
# as on its answer, and how long the answer should be is asked for in the prompt.
# Nothing this layer writes carries one any more.
proc ::reviewprose::ask {id item {max ""} {counts 1}} {
    variable job
    if {$max eq ""} {
        set max 0
        catch { if {[dict exists $item max]} { set max [dict get $item max] } }
    }
    # The callback is bound to the run and to the item it was asked for: a reply
    # for the wrong question, or for a run that is over, is not recorded.
    set cb [list apply {{id item args} {
        ::reviewprose::reply $id $item {*}$args
    }} $id $item]
    # The live view, when the caller gave one, is bound the same way: a piece of
    # an answer the queue has moved on from is not shown for another question.
    set onText ""
    catch { set onText [dict get $job onText] }
    set progress ""
    if {$onText ne ""} {
        # The transport hands both fields over: the answer and the model's
        # thinking. The driver's view takes both, so a one-argument lambda here
        # made every progress call raise wrong # args, which tellProgress caught
        # and dropped - the view heard nothing at all until the final reply.
        set progress [list apply {{id onText text {thinking ""}} {
            ::reviewprose::partial $id $onText $text $thinking
        }} $id $onText]
    }
    set token [::auto_comment::queryAsync [dict get $item prompt] $max $cb "" $progress]
    dict set job token $token
    # What this attempt was asked with, so a retry of it is asked the same way: a
    # question that was deliberately capped is not re-sent uncapped, and one whose
    # budget was raised because the answer was cut keeps the raised budget.
    dict set job max $max
    # The clock tells a blip from a request that spent its time waiting.
    dict set job started [clock milliseconds]
    dict set job timer ""
    # counts is how many TRANSPORT attempts this question has made. The re-ask for
    # a cut reply is not one: that answer arrived, so a failure after it is the
    # first failure, and counting it here would spend a retry that no request lost
    # and report "asked 3 times" after two failures.
    if {$counts} {
        dict set job attempt [expr {[dict get $job attempt] + 1}]
    }
    return
}

# Which failures are worth asking again.
#
# The rule is "do we know the model was not working", not "how long did it take".
# The ceiling is the user's to set (a coach setting, and its default is no limit),
# so a failure that arrives quickly is not evidence of anything: with a ten-second
# ceiling a healthy model is cut off in ten seconds and a retry would re-run work
# it was already doing. What separates the classes is what the transport says:
#
#   * an HTTP answer is the endpoint's own reply - a refused key stays refused, a
#     spent window is waited out, and a 5xx is the gateway's upstream failing
#     before any model was asked (that one IS retried);
#   * "still arriving when the ceiling ran out", a total timeout, a reply that
#     "stopped arriving" or "could not be read", and "no answer was received" all
#     happened while the endpoint was answering, so they are never retried;
#   * a refusal, a name that does not resolve and a connection that could not be
#     sent (or was reset before any answer) mean no model was generating: they
#     are retried.
#
# The idle phrase ("nothing arrived for ...") and "the request could not be sent"
# are retried by retryDelay however long they took: the first is a dead connection
# after an idle window, and the second never reached the endpoint, so neither
# re-pays a generation. Every other transient class is subject to the quick-
# failure test in retryDelay (retryMaxSpent): a request that ran long was doing
# work, whether or not its connection then died.
proc ::reviewprose::transient {reason} {
    # A gateway's own 5xx: the service behind it did not answer, so no model was
    # asked. Measured against a hosted gateway: bursts of 502 "upstream_error",
    # seconds apart, across every model it offered, that cleared by themselves.
    if {[regexp {^the endpoint answered HTTP 50[234]} $reason]} { return 1 }
    if {![string match "request failed:*" $reason]} { return 0 }
    # The request was being answered. A retry re-pays the whole generation, and
    # the model was working: this is the class that must never be repeated. The
    # ceiling phrase covers both ways a ceiling ends a request - the body-read
    # deadline and a redirect chain that ran out between hops - because a chain
    # that answered its hops was working too.
    foreach working {
        {still arriving when the}
        {ceiling ran out}
        {Timeout was reached}
        {Operation timed out after}
        {the reply stopped arriving}
        {the reply could not be read}
        {no answer was received}
    } {
        if {[string match -nocase "*$working*" $reason]} { return 0 }
    }
    # Not a transport failure at all: a setting the request cannot work with.
    # Asking again sends the same request. The downgrade refusal belongs here: the
    # chain re-sends the same https request and refuses it again, in milliseconds.
    # So does a URL curl cannot speak at all ("Protocol \"nonesuch\" not
    # supported"), which the local provider's presence-only check lets through.
    foreach setting {
        {is not http or https}
        {which is not https}
        {would not stop following redirects}
        {could not be built}
        {could not start a session}
        {not supported}
    } {
        if {[string match -nocase "*$setting*" $reason]} { return 0 }
    }
    return 1
}

# The failure as it is recorded once the attempts are spent. A reader who is told
# the question was asked three times knows the endpoint was out, rather than
# wondering whether the review simply had nothing to say.
#   times is how many attempts were made; "" reads the queue's own outstanding
#   question, which is what the per-question path always means.
proc ::reviewprose::attempted {reason {times ""}} {
    variable job
    set n $times
    if {$n eq ""} {
        set n 1
        catch { set n [dict get $job attempt] }
    }
    if {$n <= 1} { return $reason }
    return "$reason (asked $n times)"
}

# The wait before asking again, in milliseconds, or "" when the failure must not be
# repeated at all. One policy with two callers - the per-question queue and the
# whole-game batch - so a gateway that is out for a second costs a retry on either
# path and a model that was answering costs one on neither.
#   attempt is how many attempts have been made, started is when the last began
#   (0 when unknown).
proc ::reviewprose::retryDelay {reason attempt started} {
    variable retryDelays
    variable retryMaxSpent
    if {![::reviewprose::transient $reason]} { return "" }
    if {$attempt > [llength $retryDelays]} { return "" }
    # An idle timeout means the connection stopped answering, not that a model
    # was still generating: it is retried however long the request waited to be
    # declared idle.
    if {[string match "*nothing arrived for *" $reason]} {
        return [lindex $retryDelays [expr {$attempt - 1}]]
    }
    # A request that could not be sent never reached the endpoint: no model was
    # asked anything, so asking again costs a connection attempt, not a
    # generation - however long the failed connect took (a TCP connect timeout
    # outlasts the quick-failure cut-off).
    if {[string match "*the request could not be sent*" $reason]} {
        return [lindex $retryDelays [expr {$attempt - 1}]]
    }
    if {$started > 0
            && [expr {[clock milliseconds] - $started}] > $retryMaxSpent} {
        return ""
    }
    return [lindex $retryDelays [expr {$attempt - 1}]]
}

# Ask the outstanding question again after the backoff its next attempt has
# waited for. Returns 0 when no attempt is left, when the run's retry budget is
# spent, or when the failure that just arrived came too late to be a refusal: the
# caller then records the failure and moves on. The timer is kept so that Cancel
# can stop an attempt that has not been sent yet.
proc ::reviewprose::again {id item reason} {
    variable job
    variable retryBudget
    if {[dict get $job retries] >= $retryBudget} { return 0 }
    set delay [::reviewprose::retryDelay $reason \
        [dict get $job attempt] [dict get $job started]]
    if {$delay eq ""} { return 0 }
    dict set job retries [expr {[dict get $job retries] + 1}]
    dict set job timer [after $delay \
        [list ::reviewprose::ask $id $item [dict get $job max]]]
    return 1
}

# ::reviewprose::partial
#   A piece of the answer and thinking the model is writing for the question in
#   flight. Only the run that asked for it hears it: a cancelled run, or one the
#   queue has moved on from, drops it - the same rule the finished answer obeys.
proc ::reviewprose::partial {id onText text {thinking ""}} {
    variable job
    if {![dict size $job] || ![dict get $job active]} { return }
    if {[dict get $job id] ne $id} { return }
    if {[dict get $job cancelled]} { return }
    if {$onText eq ""} { return }
    catch { {*}$onText $text $thinking }
    return
}

proc ::reviewprose::reply {id item args} {
    variable job
    if {![dict size $job] || ![dict get $job active]} { return }
    if {[dict get $job id] ne $id} { return }
    # A cancelled run discards what the model says next, whatever the channel
    # does: killing the child is best-effort on both platforms, and on Windows a
    # curl the fallback cannot reach still answers. The reply is refused here, at
    # the point where it would become prose, not merely ignored one layer down.
    if {[dict get $job cancelled]} { return }
    set text [join $args " "]
    if {[string match "ERROR:*" $text]} {
        # "ERROR:" and the space after it are the transport's prefix, not the
        # reason: a leading space made every reason read as a different string
        # from the one the transport classifies.
        set reason [string trim [string range $text 6 end]]
        # A request that never reached the endpoint is the one failure worth
        # asking again: no answer was bought, and a transport that is out for a
        # second or two is exactly what a short backoff rides out.
        if {[::reviewprose::again $id $item $reason]} {
            return
        }
        ::reviewprose::record $id $item "" [::reviewprose::attempted $reason]
        return
    }
    set text [clean $text]
    if {[::reviewprose::wasCut]} {
        # The transport says the reply ran out of budget: the model was still
        # writing when it stopped. Asking once more with a bigger budget is the
        # difference between a paragraph and a stump; after that the whole
        # sentences that did arrive are kept, and a reply that never reached a
        # full stop is reported rather than written.
        # A retry passes a bigger budget, which only means anything when one was
        # asked for: with no cap sent, the endpoint's own limit cut the reply and
        # asking again would buy the same cut.
        set budget 0
        catch { if {[dict exists $item max]} { set budget [dict get $item max] } }
        # Gemini and DeepSeek are sent no token budget at all, so a bigger one
        # changes nothing there and the retry would only repeat the request.
        if {[info exists ::auto_comment::provider] \
                && $::auto_comment::provider in {gemini deepseek}} {
            set budget 0
        }
        if {$budget > 0 && ![dict get $job retried]} {
            dict set job retried 1
            ::reviewprose::ask $id $item [expr {min($budget * 2, 4000)}] 0
            return
        }
        set text [wholeSentences $text]
        if {$text eq ""} {
            ::reviewprose::record $id $item "" \
                "the answer was cut off before its first full stop"
            return
        }
    }
    if {$text eq ""} {
        # clean() answers "" for a reply it could not keep: over the cap with no
        # complete sentence in it, or nothing at all. Stored as a success, that is
        # an answer the queue counts as written and the reader never sees - the
        # review says it has prose and the comment is empty.
        ::reviewprose::record $id $item "" \
            "the answer was not text the review could keep"
        return
    }
    ::reviewprose::record $id $item $text ""
    return
}

proc ::reviewprose::record {id item text err} {
    variable job
    variable cache
    if {![dict size $job] || ![dict get $job active]} { return }
    if {[dict get $job id] ne $id} { return }
    if {[dict get $job cancelled]} { return }
    # Only the question that is outstanding can be answered. An out-of-order or
    # repeated reply must not advance the queue: one question, one answer.
    set i [dict get $job index]
    set prompts [dict get $job prompts]
    if {$i >= [llength $prompts] || [lindex $prompts $i] ne $item} { return }
    set key [cacheKey $item]
    set results [dict get $job results]
    set errors [dict get $job errors]
    if {$text ne ""} {
        dict set results $key $text
        dict set cache $key $text
    }
    if {$err ne ""} { dict set errors $key $err }
    set done [expr {$i + 1}]
    set total [llength $prompts]
    dict set job index $done
    dict set job results $results
    dict set job errors $errors
    set cb [dict get $job onProgress]
    if {$cb ne ""} {
        catch { {*}$cb $done $total [dict get $item kind] [dict get $item key] $text $err }
    }
    after 0 ::reviewprose::next
    return
}

proc ::reviewprose::finish {} {
    variable job
    if {![dict size $job]} { return }
    set results [dict get $job results]
    set errors [dict get $job errors]
    set cb [dict get $job onDone]
    set cancelled [dict get $job cancelled]
    set job {}
    if {$cb ne ""} { catch { {*}$cb $results $errors $cancelled } }
    return
}

# Drop the queue. What has already been answered stays in `results` and onDone
# sees it: prose that arrived is part of a game that was written, and throwing it
# away would lose work the model was paid for.
proc ::reviewprose::cancel {} {
    variable job
    if {![dict size $job]} { return }
    dict set job cancelled 1
    dict set job active 0
    # A retry that is still waiting in the backoff has sent nothing: the timer is
    # what stops it, because the run it belongs to is over.
    catch { after cancel [dict get $job timer] }
    set token ""
    catch { set token [dict get $job token] }
    if {$token ne ""} { catch { ::auto_comment::cancelAsync $token } }
    ::reviewprose::finish
    return
}

proc ::reviewprose::status {} {
    variable job
    if {![dict size $job]} {
        return [dict create active 0 done 0 total 0 cancelled 0]
    }
    return [dict create active [dict get $job active] \
        done [dict get $job index] total [llength [dict get $job prompts]] \
        cancelled [dict get $job cancelled]]
}

proc ::reviewprose::clearCache {} {
    variable cache
    set cache [dict create]
    return
}
