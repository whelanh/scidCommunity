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
        set text [wholeSentences [string range $text 0 1200]]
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
    if {[regexp {^(.*[.!?\u2026]["'\u201d\u2019)\]]*)\s} $text -> keep]} {
        return [string trim $keep]
    }
    if {![regexp {[.!?\u2026]["'\u201d\u2019)\]]*$} $text]} { return "" }
    return $text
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
#   providers behind this are ordinary chat completions: an id, a colon, then the
#   text, one per line, with the ids spelled exactly as given.
#
#   `intro` is the run's own preamble (the review's facts), which the per-item
#   prompts share; it is sent once here.
proc ::reviewprose::batchPrompt {items {intro ""}} {
    # The shape of each answer is its own question's business: the summary asks
    # for three labelled lines, a phase for a paragraph. This text used to demand
    # "one line, one or two sentences" of every answer, which contradicted the
    # questions it was wrapping - a reasoning model then spends its time on the
    # contradiction. Only the envelope is fixed here: an id opens an answer, and
    # a new id closes the one before it.
    set contract {}
    lappend contract "Answer every question below in one reply."
    lappend contract "Start each answer with the question's id in square brackets, then a colon, then the answer:"
    lappend contract "  \[id\]: the answer"
    lappend contract "An answer may run over several lines; the next id line starts the next answer. Follow the format the question itself asks for."
    lappend contract "Use each id exactly once and write nothing else: no preamble, no headings of your own, no markdown."
    lappend contract "If a question cannot be answered, write its id with the words 'no answer' and nothing else."
    set body {}
    # One document, sent once. Every prompt ends with the same FACTS block, so
    # it is hoisted in front of the questions instead of travelling with each
    # one: five copies of the game-level facts were most of a 16 KB request.
    # A prompt with no FACTS block (a caller that built its own) keeps its text.
    set doc ""
    set rules {}
    set shared 1
    foreach item $items {
        set text [dict get $item prompt]
        set at [string first "\nFACTS:\n" $text]
        if {$at < 0} { set shared 0 ; break }
        set r [string range $text 0 [expr {$at - 1}]]
        set d [string range $text [expr {$at + 8}] end]
        if {$doc eq ""} { set doc $d } elseif {$d ne $doc} { set shared 0 ; break }
        lappend rules $r
    }
    if {$shared && [llength $rules] == [llength $items]} {
        set i 0
        foreach item $items {
            set id [::reviewprose::itemId $item]
            lappend body "\[$id\] [lindex $rules $i]"
            incr i
        }
    } else {
        set doc ""
        foreach item $items {
            set id [::reviewprose::itemId $item]
            lappend body "\[$id\] [dict get $item prompt]"
        }
    }
    set parts {}
    if {$intro ne ""} { lappend parts $intro }
    lappend parts [join $contract "\n"]
    if {$doc ne ""} { lappend parts "FACTS:\n$doc" }
    lappend parts [join $body "\n\n"]
    return [join $parts "\n\n"]
}

# The id a question is answered under: the kind and key the queue already uses to
# place an answer, so a batch answer can be matched back to the item it belongs
# to without a second numbering that could drift.
proc ::reviewprose::itemId {item} {
    return "[dict get $item kind] [dict get $item key]"
}

# ::reviewprose::parseBatch
#   The answers in a batch reply, as a dict {kind key} -> text. A line whose id is
#   not one of the questions is dropped: an answer cannot be placed on a move it
#   was not asked about. Text that arrives without a whole sentence is kept as it
#   is - the writer has the final say on what a comment looks like, and a batch
#   answer that is short is still an answer.
proc ::reviewprose::parseBatch {text items} {
    set out [dict create]
    set known [dict create]
    foreach item $items { dict set known [::reviewprose::itemId $item] 1 }
    # The reply is read line by line, and a line that starts with an id opens an
    # answer. Continuation lines - a model that wrapped its prose - are appended
    # to the answer open above them, because dropping them loses half a sentence.
    set current ""
    foreach line [split [string map [list "\r\n" "\n" "\r" "\n"] $text] "\n"] {
        set line [string trim $line]
        if {$line eq ""} { continue }
        if {[regexp {^\[([^\]]+)\]:\s*(.*)$} $line -> id rest]} {
            set id [string trim $id]
            if {![dict exists $known $id]} {
                set current ""
                continue
            }
            set current $id
            dict set out $current $rest
            continue
        }
        if {$current ne ""} {
            dict set out $current "[dict get $out $current] $line"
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
#   onDone is called as {*}$cmd <results> <errors> <cancelled>.
proc ::reviewprose::run {prompts onProgress onDone} {
    variable job
    variable seq
    if {[dict size $job] && [dict get $job active]} { return 0 }
    incr seq
    set job [dict create id $seq prompts $prompts index 0 results {} errors {} \
        active 1 cancelled 0 token "" retried 0 onProgress $onProgress onDone $onDone]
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
    dict set job retried 0
    ::reviewprose::ask $id $item
    return
}

# Ask one question, with the budget it was given. The budget is 0 unless the item
# carries one, and 0 means "send no cap": a cap is on the model's thinking as well
# as on its answer, and how long the answer should be is asked for in the prompt.
# Nothing this layer writes carries one any more.
proc ::reviewprose::ask {id item {max ""}} {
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
    set token [::auto_comment::queryAsync [dict get $item prompt] $max $cb]
    dict set job token $token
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
        ::reviewprose::record $id $item "" [string range $text 6 end]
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
        if {$budget > 0 && ![dict get $job retried]} {
            dict set job retried 1
            ::reviewprose::ask $id $item [expr {min($budget * 2, 4000)}]
            return
        }
        set text [wholeSentences $text]
        if {$text eq ""} {
            ::reviewprose::record $id $item "" \
                "the answer was cut off before its first full stop"
            return
        }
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
