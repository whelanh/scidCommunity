# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_ui.tcl -- the engine window's two review buttons, without Tk.
#
# Game Review and Move Comment are two buttons over one engine pass. What they
# do is decided here, where it can be tested from tclsh: which of them is live,
# which positions a pass searches, what the settings dialog holds and what it
# stores. tcl/windows/engine.tcl keeps the widgets, and every call into it is
# guarded so a missing widget or engine is a no-op rather than an error in the
# middle of a game.
#
# Nothing here searches and nothing here touches the board.

namespace eval ::reviewui {}

# What a press of Game Review or Move Comment asks the engine pass to do.
#
# The driver's entry point and every argument it is given, decided here so a
# tclsh test can reach it. Which position each move is searched at belongs to
# ::reviewdriver::planPositions, and which moves are judged belongs to
# ::review::plan; this only decides the call.
#
#   game     plies in the open main line (0: no game, or an empty one)
#   engine   the preset ::enginecfg::get answered ({} when none is selected)
#   driver   1 when ::reviewdriver::run is loaded
#   bookEnd  where the opening book ends (0: search from the first move)
#   plies    the moves to judge ({}: every move the plan covers)
#   depth    the depth to search ({}: the pass decides, from ::review::effective)
#   progress the command the driver calls as {*}$progress <done> <total>
#   notify   1 to refresh the board once the write phase ends
#   line     the ::review::currentLineMap to review, when the reader is not on the
#            main line ({} on the main line: the driver takes the game's own line)
#   force    1 to judge every node of the line; only a caller that sets it gets it
#            passed on (Game Review never does)
#   refusal  why the press cannot press at all, in the words of whatever refused -
#            a line that could not be built is the one caller today
#
# Answers {entry <command> args <argv> reason <why entry is empty>}. A missing
# key is that key's default, so a window caught mid-teardown is refused rather
# than raising inside a button callback.
proc ::reviewui::runCall {state} {
    set out [dict create entry "" args {} reason ""]
    set game [expr {[dict exists $state game] ? [dict get $state game] : 0}]
    set engine [expr {[dict exists $state engine] ? [dict get $state engine] : {}}]
    set driver [expr {[dict exists $state driver] ? [dict get $state driver] : 0}]
    set bookEnd [expr {[dict exists $state bookEnd] ? [dict get $state bookEnd] : 0}]
    set plies [expr {[dict exists $state plies] ? [dict get $state plies] : {}}]
    set depth [expr {[dict exists $state depth] ? [dict get $state depth] : ""}]
    set progress [expr {[dict exists $state progress] ? [dict get $state progress] : ""}]
    set notify [expr {[dict exists $state notify] ? [dict get $state notify] : 0}]
    set line [expr {[dict exists $state line] ? [dict get $state line] : ""}]
    set force [expr {[dict exists $state force] ? [dict get $state force] : ""}]
    set refusal [expr {[dict exists $state refusal] ? [dict get $state refusal] : ""}]
    # The header's fields, composed by the caller while it still knows what the
    # run is: the source, the engine and the window it came from. The driver
    # composes the string once and carries it in the job, so a header can never
    # name an engine the reader has since switched the window to.
    set header [expr {[dict exists $state header] ? [dict get $state header] : ""}]
    # A press that refused itself says so in its own words before the defaults
    # are consulted: "no game" is a different answer from "the line is gone".
    if {$refusal ne ""} {
        return [dict replace $out reason $refusal]
    }
    if {![string is integer -strict $game] || $game < 1} {
        return [dict replace $out reason {no game}]
    }
    if {![llength $engine]} {
        return [dict replace $out reason {no engine}]
    }
    if {!$driver} {
        return [dict replace $out reason {no review driver}]
    }
    set args [list $engine -bookEnd $bookEnd]
    if {[llength $plies]} { lappend args -plies $plies }
    if {$depth ne ""} { lappend args -depth $depth }
    if {$header ne ""} { lappend args -header $header }
    # After -header and before -progress/-notify, so the main-line list is the one
    # it always was: both of these are absent unless the press put them there.
    if {$line ne ""} { lappend args -line $line }
    if {$force ne ""} { lappend args -force $force }
    lappend args -progress $progress -notify $notify
    return [dict create entry ::reviewdriver::run args $args reason ""]
}

# Which of the window's three review controls are live, from the state the
# window is in. Nothing here reads a widget or asks the engine: the caller
# passes what it knows, so this is the whole decision and it is testable.
#
#   game   plies in the open game (0: no game, or an empty one)
#   engine the analysis engine's name ("" when none is selected)
#   pass   "" , or the pass state: searching, writing
#   move   the UCI move the reader is on - the one that led to this position
#          ("" at the start of the line)
#
# A pass owns its own engine connection, but it owns the window's buttons too:
# starting a second pass over a running one is a Go with no engine behind it.
# Cancel is the way out, so it is live exactly while a pass is.
#
# `reason` is not shown to the user - a disabled button keeps its tooltip - but
# it is what a bug report needs, and it is what the tests assert.
proc ::reviewui::buttons {state} {
    set game [expr {[dict exists $state game] ? [dict get $state game] : 0}]
    set engine [expr {[dict exists $state engine] ? [dict get $state engine] : ""}]
    set pass [expr {[dict exists $state pass] ? [dict get $state pass] : ""}]
    set move [expr {[dict exists $state move] ? [dict get $state move] : ""}]
    set out [dict create review disabled movecomment disabled cancel disabled reason ""]
    if {$pass ne ""} {
        dict set out cancel normal
        dict set out reason {pass running}
        return $out
    }
    if {![string is integer -strict $game] || $game < 1} {
        dict set out reason {no game}
        return $out
    }
    if {$engine eq ""} {
        dict set out reason {no engine}
        return $out
    }
    dict set out review normal
    # No move under the cursor is nothing for Move Comment to label.
    # It is not a reason against the review, which covers the whole line.
    if {$move ne ""} { dict set out movecomment normal }
    return $out
}

# The settings the dialog owns, in the order it applies them.
#
# Threads, Hash, Lines (MultiPV), Depth and the time cap are deliberately absent:
# they are properties of the engine preset (#382, and its Limits), set from the
# window's own controls, and a review dialog that also held them was a second
# copy of the same number - the copy the pass then had to choose between. The
# dialog shows them read-only from the preset, beside Threads and Hash. Nor is the
# cloud pre-pass switch here: it moved to the engine configuration, where a
# browsing preset and a verdict preset can answer differently.
variable ::reviewui::SETTING_KEYS {var_lines var_cp replace_marks move_comment_wait diagram opening_errors opening_window tactical_exercises coach verifier}

# The review setting a dialog row edits, and the label it shows.
variable ::reviewui::SETTING_LABELS {
    var_lines         ReviewVarLines
    var_cp            ReviewVarCp
    replace_marks     ReviewReplaceMarks
    move_comment_wait ReviewMoveWait
    diagram           Diagram
    opening_errors    FindOpeningErrors
    opening_window    ReviewOpeningMoves
    tactical_exercises MarkTacticalExercises
    coach             ReviewCoach
    verifier          ReviewVerifier
}

# The Labels tab's eleven checkboxes, in the dialog's row order: the ladder's
# labels followed by the three position facts and the book. Each flag is the
# setting that decides whether that label's word is written into a comment.
variable ::reviewui::LABEL_KEYS {
    write_best write_excellent write_good write_inaccuracy write_mistake
    write_blunder write_brilliant write_great write_miss write_forced
    write_book
}

# The MoveLabel* key a checkbox shows as its text, and the muted one-line
# description beside it.
variable ::reviewui::LABEL_TEXTS {
    write_best        MoveLabelBest
    write_excellent   MoveLabelExcellent
    write_good        MoveLabelGood
    write_inaccuracy  MoveLabelInaccuracy
    write_mistake     MoveLabelMistake
    write_blunder     MoveLabelBlunder
    write_brilliant   MoveLabelBrilliant
    write_great       MoveLabelGreat
    write_miss        MoveLabelMiss
    write_forced      MoveLabelForced
    write_book        MoveLabelBook
}
variable ::reviewui::LABEL_DESCRIPTIONS {
    write_best        ReviewLabelDescBest
    write_excellent   ReviewLabelDescExcellent
    write_good        ReviewLabelDescGood
    write_inaccuracy  ReviewLabelDescInaccuracy
    write_mistake     ReviewLabelDescMistake
    write_blunder     ReviewLabelDescBlunder
    write_brilliant   ReviewLabelDescBrilliant
    write_great       ReviewLabelDescGreat
    write_miss        ReviewLabelDescMiss
    write_forced      ReviewLabelDescForced
    write_book        ReviewLabelDescBook
}

proc ::reviewui::settingKeys {} {
    variable ::reviewui::SETTING_KEYS
    return $::reviewui::SETTING_KEYS
}

proc ::reviewui::labelKeys {} {
    variable ::reviewui::LABEL_KEYS
    return $::reviewui::LABEL_KEYS
}

# A label checkbox's text (the label word itself) and its muted description.
proc ::reviewui::labelText {key} {
    variable ::reviewui::LABEL_TEXTS
    if {![dict exists $::reviewui::LABEL_TEXTS $key]} { return "" }
    return [::reviewui::tr [dict get $::reviewui::LABEL_TEXTS $key]]
}

proc ::reviewui::labelDesc {key} {
    variable ::reviewui::LABEL_DESCRIPTIONS
    if {![dict exists $::reviewui::LABEL_DESCRIPTIONS $key]} { return "" }
    return [::reviewui::tr [dict get $::reviewui::LABEL_DESCRIPTIONS $key]]
}

proc ::reviewui::settingLabel {key} {
    variable ::reviewui::SETTING_LABELS
    if {![dict exists $::reviewui::SETTING_LABELS $key]} { return "" }
    return [::reviewui::tr [dict get $::reviewui::SETTING_LABELS $key]]
}

# What the dialog opens with: the Review tab's rows and the Labels tab's
# checkboxes.
proc ::reviewui::settings {} {
    set out [dict create]
    foreach key [concat [::reviewui::settingKeys] [::reviewui::labelKeys]] {
        dict set out $key [::review::get $key]
    }
    return $out
}

# Store what the dialog holds. Every field is offered to ::review::setValue,
# which owns the rules; a refusal is collected and the next field is still
# tried, because the user pressed OK once and losing the four good fields to
# the one bad one is worse than showing them the refusal. Returns the reasons,
# in dialog order; "" means the whole edit landed.
proc ::reviewui::applySettings {values} {
    set why {}
    foreach key [concat [::reviewui::settingKeys] [::reviewui::labelKeys]] {
        if {![dict exists $values $key]} { continue }
        if {$key eq "verifier"} {
            set reason [::review::setValue verifier \
                [::reviewui::verifierValue [dict get $values $key]]]
        } else {
            set reason [::review::setValue $key [dict get $values $key]]
        }
        if {$reason ne ""} { lappend why $reason }
    }
    return $why
}

# The Verifier engine row's choices: Off first, then the presets this session
# has. The combobox holds the label a reader sees, so Off is a word rather than
# the empty string a combobox renders as a blank line;
# ::reviewui::verifierValue turns that label back into the setting's value, and
# the options file carries "" for Off.
proc ::reviewui::verifierOff {} {
    return [::reviewui::label ReviewVerifierOff]
}

proc ::reviewui::verifierChoices {} {
    set out [list [::reviewui::verifierOff]]
    set names {}
    catch { set names [::enginecfg::localNames] }
    foreach name $names { lappend out $name }
    return $out
}

proc ::reviewui::verifierLabel {value} {
    if {$value eq ""} { return [::reviewui::verifierOff] }
    return $value
}

proc ::reviewui::verifierValue {label} {
    if {$label eq [::reviewui::verifierOff]} { return "" }
    return $label
}

# Threads and Hash as the preset advertises them, for the dialog's read-only
# line: "Threads 8, Hash 256 MB". Empty when the engine advertises neither,
# which is an engines.dat written before ::enginelimits existed.
proc ::reviewui::presetLimits {enginecfg} {
    # ::review::effective, not the preset: the pass runs on a second engine, on one
    # thread and under ::review::MAX_PASS_HASH, so the dialog should not promise
    # the preset's full reservation. "From engine preset" stays true - these are
    # its numbers, reduced to what a pass may take.
    #
    # When the ceiling bites, the note says both figures - "Threads 8/64",
    # "Hash 2048/110000 MB" - the pass's share first and the preset's own second,
    # so a reader who configured 64 threads or a 1 GB table can see where the
    # number they see came from instead of reading it as the preset's statement.
    set d [::review::effective $enginecfg]
    set raw [::review::engineDefaults $enginecfg]
    set parts {}
    # "Threads" has no translation key of its own (no language file carries one);
    # the other three read from the keys the dialog's own rows used, so the note
    # is translated wherever the window is.
    if {[dict get $d threads] ne ""} {
        set t [dict get $d threads]
        set rt [dict get $raw threads]
        lappend parts [expr {[string is integer -strict $rt] && $rt > $t
            ? "Threads $t/$rt" : "Threads $t"}]
    }
    if {[dict get $d hash] ne ""} {
        set h [dict get $d hash]
        set rh [dict get $raw hash]
        lappend parts [expr {[string is integer -strict $rh] && $rh > $h
            ? "[::reviewui::tr Hash] $h/$rh MB"
            : "[::reviewui::tr Hash] $h MB"}]
    }
    # The three numbers a review used to keep its own copy of. They are the
    # preset's now, so this is where the dialog says what the pass will use -
    # and a preset that states no depth uses ::review::REVIEW_DEPTH, which the
    # note reports as the depth it really is.
    set mpv [dict get $d mpv]
    set rmpv [dict get $raw mpv]
    # Lines is floored at 2 for a pass, so a preset configured with one line runs
    # two: the pair says which number came from where, like Threads and Hash.
    lappend parts [expr {[string is integer -strict $rmpv] && $rmpv != $mpv
        ? "[::reviewui::tr Lines] $mpv/$rmpv"
        : "[::reviewui::tr Lines] $mpv"}]
    lappend parts "[::reviewui::tr Depth] [dict get $d depth]"
    set ms [dict get $d movetime]
    if {$ms ne ""} { lappend parts "[::reviewui::tr ReviewMovetime]: $ms" }
    return [join $parts ", "]
}

# The read-only line itself, under ReviewFromPreset. It is never "" now that the
# preset is the only source of Lines and Depth: there is always a number to show.
proc ::reviewui::presetNote {enginecfg} {
    set limits [::reviewui::presetLimits $enginecfg]
    if {$limits eq ""} { return "" }
    return [format [::reviewui::tr ReviewFromPreset] $limits]
}

# The translation table, or the key itself when there is none: a tclsh test has
# no language files, and a missing translation must not be an error on a button.
proc ::reviewui::tr {key} {
    # Fully qualified: an unqualified `info commands tr` finds this very proc,
    # because it runs inside ::reviewui.
    if {[llength [info commands ::tr]] == 0} { return $key }
    return [::tr $key]
}

# A user-visible string this module owns: a button's text, a tooltip, a title.
proc ::reviewui::label {key} {
    return [::reviewui::tr $key]
}

# What Move Comment does from the current analysis depth.
#
#   {action now}          write with what the engine has
#   {action wait depth N} wait until the analysis reaches N
#
# ::review::moveCommentPlan owns the rule (it is ::review's setting and its
# depth); this only turns "now, or the depth to wait for" into a dict the window
# can branch on without re-parsing a number that is either "now" or a depth.
proc ::reviewui::moveCommentStatus {depth_now {target ""}} {
    set plan [::review::moveCommentPlan $depth_now $target]
    if {[string equal $plan now]} {
        return [dict create action now depth ""]
    }
    return [dict create action wait depth $plan]
}

# The status line while a pass runs. "" when there is nothing to report, so the
# window can clear the label rather than show "position 0 of 0".
proc ::reviewui::progressText {done total} {
    if {![string is integer -strict $total] || $total < 1} { return "" }
    return [format [::reviewui::tr ReviewProgress] $done $total]
}

# The progress pane's determinate bar (#422 item 3), from the driver's own
# counts and from nothing else: one progress source, so the bar and the status
# line can never disagree.
#
# A fraction of the pass, 0.0 to 1.0, four places. "" when there is no total to
# divide by - a pass that has not queued its positions has no fraction, and a
# bar frozen at zero is a worse answer than an empty one. A count past the total
# is the pass's own bookkeeping finishing early; it clamps rather than overflows
# the bar.
proc ::reviewui::passFraction {done total} {
    if {![string is integer -strict $total] || $total < 1} { return "" }
    if {![string is integer -strict $done]} { return "" }
    if {$done < 0} { set done 0 }
    if {$done > $total} { set done $total }
    return [format %.4f [expr {double($done) / double($total)}]]
}

# The status line the driver's state maps to, so the window holds no state of
# its own about a pass: it asks ::reviewdriver::status and this says what to show.
#
# "" when there is nothing to say - idle before a press, a run that finished
# (the labels in the game are the report) and a cancelled one (it wrote
# nothing). The write phase says it is writing, and while the coach is waiting
# on a model it counts the answers. A run that did not finish, or finished with
# moves the game refused, says why in the driver's or the board's own words.
proc ::reviewui::statusText {st} {
    set state idle
    catch { set state [dict get $st state] }
    switch -- $state {
        searching {
            set done 0
            catch { set done [dict get $st searched] }
            set total 0
            catch { set total [dict get $st total] }
            set line [::reviewui::progressText $done $total]
            # How much of this pass the cloud pre-pass answered. A fact about the
            # run in flight, so it lives on the status line and nowhere else: it
            # is not written into the game and nothing waits to be dismissed.
            set cloud 0
            catch { set cloud [dict get $st cloudAdopted] }
            if {[string is integer -strict $cloud] && $cloud > 0} {
                append line " \u00b7 " [format [::reviewui::tr ReviewCloudAdopted] $cloud]
            }
            return $line
        }
        writing {
            # The pass itself is over: the labels and the report are in the game.
            # The coach may still be waiting on a model, and a pass that is doing
            # useful work must say so instead of going quiet. While it counts
            # answers the line carries both figures - the search is done and the
            # reader can see how much prose is still to come.
            set ctotal 0
            catch { set ctotal [dict get $st coachTotal] }
            if {[string is integer -strict $ctotal] && $ctotal > 0} {
                set cdone 0
                catch { set cdone [dict get $st coachDone] }
                set total 0
                catch { set total [dict get $st total] }
                set done 0
                catch { set done [dict get $st searched] }
                return [format [::reviewui::tr ReviewCoachProgress] $done $total $cdone $ctotal]
            }
            return [::reviewui::tr ReviewWriting]
        }
        failed {
            set reason ""
            catch { set reason [dict get $st reason] }
            if {$reason eq ""} {
                # A pass that lost its engine says so in its own words; one whose
                # writes the game refused has the refusal instead.
                catch { set reason [lindex [dict get $st errors] 0] }
            }
            return [::reviewui::failedText $reason]
        }
        done {
            set failed 0
            catch { set failed [dict get $st failed] }
            if {$failed > 0} {
                set reason ""
                catch { set reason [lindex [dict get $st errors] 0] }
                return [::reviewui::failedText $reason]
            }
            return ""
        }
    }
    return ""
}

# And the status line when it ends badly: the reason is the driver's or the
# board's own words, and swallowing it leaves the user with a pass that did
# nothing and said nothing.
proc ::reviewui::failedText {reason} {
    if {$reason eq ""} { return "" }
    return [format [::reviewui::tr ReviewFailed] $reason]
}

# The depth a one-move comment searches at, and whether anything has to wait.
#
# `depth_now` is the window's analysis depth for the position BEFORE the
# commented move: the pass searches that position first, so its depth is what
# says whether the comment can be written from the analysis already on screen.
#
# With move_comment_wait on (the default) the comment has to be the one a review
# would have written, so a shallow analysis is not good enough and the pass
# searches at the review's depth. With it off the window's own analysis is the
# answer whenever it has a number at all: that is what "write whatever the engine
# has now" means, and re-searching it at 18 would be doing the work twice.
proc ::reviewui::moveCommentDepth {depth_now {target ""}} {
    # The depth a comment has to agree with is the pass's, and that is the engine
    # preset's (::review::passLimits). A caller with no preset - a harness - gets
    # what an unconfigured preset gets.
    if {$target eq ""} { set target [dict get [::review::passLimits {}] depth] }
    set st [::reviewui::moveCommentStatus $depth_now $target]
    if {[dict get $st action] eq "now"} {
        set depth $target
        # 0 is the window's "queued, nothing back yet" marker, not a depth: a
        # `go depth 0` searches nothing at all.
        if {[string is integer -strict $depth_now] && $depth_now > 0} {
            set depth $depth_now
        }
        return [dict create depth $depth wait 0]
    }
    return [dict create depth $target wait 1]
}

# The move Move Comment judges: the one the reader is on, which is the move that
# produced the current position (ply `here`, where `here` is sc_pos location),
# not the move played from it. "" when there is no such move: the start of the
# line, a null move (a `position ...` header), or a ply the main line does not
# have.
#
# The pass searches `here - 1` and `here`, the positions before and after the
# move; the depth already reached is the window's entry for `here - 1`.
proc ::reviewui::moveCommentPly {map here} {
    if {![string is integer -strict $here] || $here < 1} { return "" }
    if {[::review::playedMove $map $here] eq ""} { return "" }
    return $here
}

# The bounds a dialog spin box offers. They agree with ::review::setValue, which
# is still the authority: a value the box should never have offered is refused
# and reported rather than silently clamped. var_cp has no upper bound in the
# setter; 500 is where a variation margin stops being a filter and starts being
# "write no variations at all".
variable ::reviewui::SETTING_RANGES {
    var_lines         {0 5}
    var_cp            {0 500}
    replace_marks     {0 1}
    move_comment_wait {0 1}
    diagram           {0 1}
    opening_errors    {0 1}
    opening_window    {10 20}
    tactical_exercises {0 1}
    coach             {0 1}
}

proc ::reviewui::settingRange {key {mpv ""}} {
    variable ::reviewui::SETTING_RANGES
    if {[lsearch -exact [::reviewui::labelKeys] $key] >= 0} { return {0 1} }
    if {![dict exists $::reviewui::SETTING_RANGES $key]} { return "" }
    set range [dict get $::reviewui::SETTING_RANGES $key]
    # var_lines is capped by mpv, so its box has to follow mpv or it offers a
    # number the setter refuses. mpv 1 means no alternatives at all, and then the
    # only value the setter takes is 0.
    if {$key eq "var_lines"} {
        # The ceiling is the preset's MultiPV, which the caller passes in (the
        # engine window resolves it from the preset it has open). A caller that
        # passes nothing gets the widest the setting itself allows.
        if {$mpv eq "" || ![string is integer -strict $mpv]} {
            set mpv 5
        }
        set hi [expr {$mpv < 2 ? 0 : $mpv}]
        return [list [lindex $range 0] $hi]
    }
    return $range
}
