# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# game_review.tcl -- the review pass's settings and decisions.
#
# The engine work lives with the engine layer; this file owns the choices that
# decide what the pass does and what it writes back, so they can be tested
# without an engine and without Tk:
#
#   * how many lines and variations the pass writes back (var_lines, var_cp):
#     the search's own Lines, Depth and time cap are the engine preset's;
#   * where the pass starts, given the opening book (bookEnd - 1, so the move
#     that leaves the book has the reference position it needs);
#   * which of the engine's lines become variations in the game, and how far
#     behind the best line a variation may be before it is noise (var_lines,
#     var_cp);
#   * the snapshot of the main line the pass searches from, and the positions it
#     asks about (the board itself never moves while the engine runs);
#   * where the board was, so that a write can leave it there exactly, variation
#     path included.
#
# Nothing here searches: the caller supplies the results and does the sc_* work.
# Nothing here writes either, beyond one move's comment, its variations and the
# marks that go beside them.

namespace eval ::review {
    # Lines (MultiPV), depth and the time cap are NOT in DEFAULTS: they are the
    # engine preset's (its UCIoptions MultiPV and its Limits), one source for both
    # the window's own searches and a review. Two copies of the same number
    # disagreed - the preset said 30, the review's table said 18, and
    # ::review::effective had to pick - so the table kept only what a review
    # decides for itself.
    variable DEFAULTS {
        var_lines 1
        var_cp 0
        replace_marks 1
        write_best 1
        write_excellent 1
        write_good 1
        write_inaccuracy 1
        write_mistake 1
        write_blunder 1
        write_brilliant 1
        write_great 1
        write_miss 1
        write_forced 1
        write_book 1
        move_comment_wait 1
        diagram 1
        opening_errors 0
        opening_window 12
        tactical_exercises 0
        coach 0
        threads 0
        hash_mb 128
        skip_book 1
        verifier ""
    }
    # The cloud pre-pass switch is NOT a global setting: it lives in the engine
    # configuration's option list (element 8, beside Threads/Hash/MultiPV) because
    # whether the pre-pass is worth waiting for is a property of that config - a
    # 100 ms browsing preset gains nothing from it and a depth-18 verdict preset
    # gains a lot. An engine config that says nothing about it keeps this built-in
    # default, on, which is what an engines.dat written before it moved there
    # carries.
    variable PREPASS_DEFAULT {cloud_eval 1}
    # The key as it was spelled while it was a global setting. An options file from
    # an older version can still carry it; it is dropped (::review::retireGlobals
    # says why).
    variable RETIRED_GLOBALS {cloud_eval}
    # The label words the review may write, one flag each: the Labels tab of
    # Review Settings. The label names are the ladder's own, so the flag for a
    # label is write_<label>.
    variable WRITE_FLAGS {
        write_best write_excellent write_good write_inaccuracy write_mistake
        write_blunder write_brilliant write_great write_miss write_forced
        write_book
    }
    variable S [dict create]
    variable MAX_MPV 5
    # The depth a pass searches when the engine preset states none. Not a setting
    # and not a second opinion: a preset with no Limits.depth would otherwise be
    # `go infinite`, so this is what an unconfigured preset gets, and Review
    # Settings says so on the row that shows the preset's numbers.
    variable REVIEW_DEPTH 18
    # The old annotate dialog offered 10-20 moves for the opening-errors finder,
    # and 12 by default. A hand-edited options file is held to the same range.
    variable MIN_OPENING_WINDOW 10
    variable MAX_OPENING_WINDOW 20
    # The pass is a second engine process, so every resource it is given is
    # allocated again beside the window's own engine. A preset sized for a long
    # interactive search - Threads 64 and Hash 110000 MB on a 128 GB machine -
    # then puts two of those in memory, and the machine swaps itself to death
    # before the review is half done. A batch of short, fixed-depth searches
    # cannot use a TT that size anyway, so the pass has a ceiling. It is a
    # ceiling, not a setting: a preset that asks for less keeps what it asks for.
    #
    # The hash ceiling is 2048 MB so that a preset asking for a normal 1 GB (or
    # 2 GB) table gets it - capping at 512 silently ran every review on a quarter
    # of the configured TT, and the dialog then reported 512 as though the
    # preset had said so. The ceiling still bounds the absurd case: 110000 MB
    # becomes 2048, two passes stay inside 4 GB.
    variable MAX_PASS_HASH 2048
}

proc ::review::defaults {} {
    variable DEFAULTS
    return $DEFAULTS
}

# Settings start at the defaults and are then whatever the caller saved.
proc ::review::reset {} {
    variable S
    variable DEFAULTS
    set S $DEFAULTS
    return $S
}

# The settings in force at the start of a session: the defaults, with whatever
# the user saved over the top. Each setting is an ordinary option variable
# (::reviewopt(key), registered at the end of this file), so Review Settings
# behaves like every other preference - an edit is written to the options file
# with the rest of them and read back at the next start.
#
# A hand-edited options file must not decide how deep a pass searches, so the
# loaded values are clamped here as well as in setValue.
proc ::review::saved {} {
    variable DEFAULTS
    variable MAX_MPV
    variable MIN_OPENING_WINDOW
    variable MAX_OPENING_WINDOW
    set S $DEFAULTS
    foreach key [dict keys $DEFAULTS] {
        if {[info exists ::reviewopt($key)] &&
            [string is integer -strict $::reviewopt($key)]} {
            dict set S $key $::reviewopt($key)
        }
    }
    # The verifier is a preset NAME, not a number, so it is read as a string:
    # "" is Off, the default, and anything else names the second engine. A name
    # whose preset has since gone is Off at the point of use
    # (::review::verifier), not an error at load - the session must still start
    # with an engines.dat that no longer carries it.
    set name ""
    if {[info exists ::reviewopt(verifier)]} { set name [string trim $::reviewopt(verifier)] }
    dict set S verifier $name
    # var_lines is capped by the engine preset's MultiPV, which is not known
    # here (it is read at the point of use, ::review::effective), so the file can
    # only be held to the widest value the dialog offers.
    if {[dict get $S var_lines] < 0} { dict set S var_lines 0 }
    if {[dict get $S var_lines] > $MAX_MPV} { dict set S var_lines $MAX_MPV }
    if {[dict get $S var_cp] < 0} { dict set S var_cp 0 }
    if {[dict get $S opening_window] < $MIN_OPENING_WINDOW} {
        dict set S opening_window $MIN_OPENING_WINDOW
    }
    if {[dict get $S opening_window] > $MAX_OPENING_WINDOW} {
        dict set S opening_window $MAX_OPENING_WINDOW
    }
    # The flags are on or off, and setValue takes only 0 or 1: a file that says 2
    # must not open the dialog on a value pressing OK would refuse.
    variable WRITE_FLAGS
    foreach flag [concat {replace_marks move_comment_wait skip_book diagram \
            opening_errors tactical_exercises coach} $WRITE_FLAGS] {
        if {[dict get $S $flag] != 0} { dict set S $flag 1 }
    }
    ::review::retireGlobals
    return $S
}

# Take the pre-pass switch out of the options file now that it is per engine
# configuration.
#
# The saved value is DROPPED, not carried into the presets: the per-config switch
# governs and defaults to on, and a global "off" written before the move says
# nothing about which presets the user wanted the pre-pass skipped in - folding it
# into all of them would silently keep the pass off where it was only ever
# switched off globally. A user who wants it off now unticks it on the config
# that should not ask.
#
# ::reviewopt(cloud_eval) is not registered any more (the registration below walks
# ::review::defaults, and the key is not in it), so nothing reads it. What would
# keep it ALIVE is ::autosave_opt: the options file lists every variable to save,
# and the list survives a load, so options.write would go on writing the retired
# setting forever. Removing the entry is the whole of the retirement.
proc ::review::retireGlobals {} {
    variable RETIRED_GLOBALS
    if {![info exists ::autosave_opt]} { return }
    set keep {}
    foreach elem $::autosave_opt {
        set retired 0
        foreach key $RETIRED_GLOBALS {
            if {$elem eq "::reviewopt($key)"} {
                unset -nocomplain ::reviewopt($key)
                set retired 1
                break
            }
        }
        if {!$retired} { lappend keep $elem }
    }
    set ::autosave_opt $keep
    return
}

# Write the working copy where the options file reads it. Called by setValue, so
# a value the setter refused is never saved.
proc ::review::save {} {
    variable S
    if {![dict size $S]} { return }
    foreach {key value} $S { set ::reviewopt($key) $value }
}

proc ::review::all {} {
    variable S
    if {![dict size $S]} { set S [::review::saved] }
    return $S
}

proc ::review::get {key} {
    variable S
    if {![dict size $S]} { set S [::review::saved] }
    if {![dict exists $S $key]} { error "unknown review setting: $key" }
    return [dict get $S $key]
}

# The engine preset a review's second opinion runs on, or "" for Off.
#
# The setting is a preset name, so it is checked against the presets this session
# actually has: a name whose preset was deleted, or an engines.dat that has not
# been read yet, is Off - a review still runs, it just has no second opinion.
# Nothing here throws: a verifier is never an error path.
proc ::review::verifier {} {
    variable S
    if {![dict size $S]} { catch { set S [::review::saved] } }
    set name ""
    catch { set name [dict get $S verifier] }
    if {$name eq ""} { return "" }
    set names {}
    catch { set names [::enginecfg::localNames] }
    if {[lsearch -exact $names $name] < 0} { return "" }
    return $name
}

# Set one setting, refusing values the pass cannot honour. Returns "" on
# success or the reason it was refused; the old value is kept either way.
proc ::review::setValue {key value} {
    variable S
    variable MAX_MPV
    variable MIN_OPENING_WINDOW
    variable MAX_OPENING_WINDOW
    if {![dict size $S]} { reset }
    if {![dict exists $S $key]} { return "unknown setting: $key" }
    # The verifier names an engine preset, so it is the one setting that is not a
    # whole number. "" is Off. A name that is not a preset this session has is
    # refused: the pass would open nothing and quietly skip its second opinion,
    # which reads as "the verifier said yes" when it never ran.
    if {$key eq "verifier"} {
        set name [string trim $value]
        if {$name ne ""} {
            set names {}
            catch { set names [::enginecfg::localNames] }
            if {[llength $names] && [lsearch -exact $names $name] < 0} {
                return "no engine preset called $name"
            }
        }
        dict set S verifier $name
        ::review::save
        return ""
    }
    if {![string is integer -strict $value]} { return "$key must be a whole number" }
    set previous [dict get $S $key]
    set value [expr {$value}]
    # Lines, depth and the time cap are the engine preset's (its UCIoptions
    # MultiPV and its Limits), so a review has no copy of them to set here: the
    # dialog shows them read-only from the preset, and the engine window's own
    # controls are where they change. An unknown key is refused below.
    switch -- $key {
        var_lines {
            if {$value < 0} { return "var_lines cannot be negative" }
            if {$value > $MAX_MPV} { return "var_lines must be 0..$MAX_MPV" }
        }
        var_cp {
            if {$value < 0} { return "var_cp cannot be negative" }
        }
        replace_marks {
            if {$value < 0 || $value > 1} { return "replace_marks is 0 or 1" }
        }
        move_comment_wait {
            if {$value < 0 || $value > 1} { return "move_comment_wait is 0 or 1" }
        }
        diagram {
            if {$value < 0 || $value > 1} { return "diagram is 0 or 1" }
        }
        opening_errors {
            if {$value < 0 || $value > 1} { return "opening_errors is 0 or 1" }
        }
        opening_window {
            if {$value < $MIN_OPENING_WINDOW || $value > $MAX_OPENING_WINDOW} {
                return "opening_window must be $MIN_OPENING_WINDOW..$MAX_OPENING_WINDOW"
            }
        }
        tactical_exercises {
            if {$value < 0 || $value > 1} { return "tactical_exercises is 0 or 1" }
        }
        coach {
            if {$value < 0 || $value > 1} { return "coach is 0 or 1" }
        }
        threads {
            if {$value < 0} { return "threads cannot be negative" }
        }
        hash_mb {
            if {$value < 16} { return "hash_mb must be at least 16" }
        }
        skip_book {
            if {$value < 0 || $value > 1} { return "skip_book is 0 or 1" }
        }
        default {
            variable WRITE_FLAGS
            if {$key ni $WRITE_FLAGS} { return "unknown setting: $key" }
            if {$value < 0 || $value > 1} { return "$key is 0 or 1" }
        }
    }
    dict set S $key $value
    # var_lines runs into the preset's MultiPV at the point of use
    # (::reviewdriver's lines, which never yields more of them than the preset
    # asks for, under ::review::selectLines): the preset can change under a saved
    # setting, so the cap cannot be enforced against a number this table does not
    # hold.
    ::review::save
    return ""
}

# The resources a pass should use, read from the engine's own config: Threads
# and Hash are properties of that preset, and MultiPV is the preset's own value.
# A key the engine does not advertise comes back empty.
#
# The cloud pre-pass switch is read from the same place even though it is not a
# UCI option: the engine configuration's option list is where a per-config
# decision belongs, and it is already the one list a preset carries from session
# to session. "" is "this config says nothing", which is what every engines.dat
# written before the switch moved there carries.
proc ::review::engineDefaults {enginecfg} {
    set out [dict create threads "" hash "" mpv "" cloud_eval ""]
    foreach elem [lindex $enginecfg 8] {
        lassign $elem name value
        switch -nocase -- $name {
            threads { dict set out threads $value }
            hash    { dict set out hash $value }
            multipv { dict set out mpv $value }
            cloud_eval { dict set out cloud_eval [::review::flagValue $value] }
        }
    }
    return $out
}

# That switch, as 0 or 1, or "" when the stored value is neither.
#
# The engine configuration dialog writes it true/false, the shape element 8's
# other on/off options already use, and 0/1 is read too so a hand-edited
# engines.dat works. Anything else is an absent value rather than an error: the
# built-in default is the answer to a config that does not say.
proc ::review::flagValue {value} {
    switch -nocase -- [string trim $value] {
        true  - yes - on  - 1 { return 1 }
        false - no  - off - 0 { return 0 }
    }
    return ""
}

# The limits one position of a pass is searched under: the engine preset's own,
# and nothing else.
#
# There used to be a second copy of both numbers in Review Settings, and the two
# disagreed: a preset carrying `Limits {depth 30}` beside a review set to 12
# searched 30 (0.1 s a position at 12, 80 s at 30 on Stockfish with three
# lines), and the dialog's number was a claim the pass did not keep. Lines,
# depth and the time cap are the preset's now - one source for the window's own
# searches and for a review - and the dialog shows them read-only.
#
# A preset that states no depth would be `go infinite`, so ::review::REVIEW_DEPTH
# is what an unconfigured preset gets; a preset that states no time cap gets
# none. Answers {depth N movetime M}, the shape ::enginelimits::goLimits turns
# into a Go message.
proc ::review::passLimits {preset} {
    variable REVIEW_DEPTH
    set depth $REVIEW_DEPTH
    if {[dict exists $preset depth]} {
        set presetDepth [dict get $preset depth]
        if {[string is integer -strict $presetDepth] && $presetDepth > 0} {
            set depth $presetDepth
        }
    }
    set movetime ""
    if {[dict exists $preset movetime]} {
        set presetTime [dict get $preset movetime]
        if {[string is integer -strict $presetTime] && $presetTime > 0} {
            set movetime $presetTime
        }
    }
    return [dict create depth $depth movetime $movetime]
}

# The engine preset's Limits for this engine, or an empty dict when there is no
# preset behind it (a harness, or a name that has since gone).
proc ::review::presetLimits {enginecfg} {
    if {[llength $enginecfg] < 10} { return {} }
    if {[info commands ::enginelimits::of] eq ""} { return {} }
    # The preset's own entry, not a lookup by name: a caller may hold the entry
    # for an engine whose name the list no longer carries (a renamed preset, a
    # harness), and its Limits are still what that engine was configured with.
    set lim {}
    catch { set lim [::enginelimits::of $enginecfg] }
    # The stored dict is not trusted: engines.dat can be hand-edited, and a
    # depth of 100000 or a two-hour movetime would start a pass nobody asked
    # for. ::enginelimits::clean drops what ::enginelimits::valid rejects.
    if {[info commands ::enginelimits::clean] ne ""} {
        catch { set lim [::enginelimits::clean $lim] }
    }
    return $lim
}

# The settings a pass actually runs with, all of them the engine preset's.
#
# Hash: the preset's, capped as a pass's share (MAX_PASS_HASH) because the pass is
# a second process beside the window's engine.
#
# Threads: one, whatever the preset asks for. A review is a measurement, and a
# multi-threaded search is not reproducible - one table, written by every thread
# and read racily on purpose - so the same position labels differently on a
# rerun (~25% of judged moves, measured) and a fixed-depth search spends 8.4x the
# nodes to arrive at the same depth, 2.1x slower. The preset's own engine still
# gets its threads; only the pass is pinned. See docs/review-threads.md.
# MultiPV: the preset's, floored at 2 - a verdict without a second line cannot
# tell a mistake from the only move available - and capped at MAX_MPV, the widest
# the review's own controls and variations go. Depth and time: the preset's
# Limits, through ::review::passLimits.
proc ::review::effective {enginecfg} {
    variable MAX_PASS_HASH
    variable MAX_MPV
    set defaults [::review::engineDefaults $enginecfg]
    set threads [dict get $defaults threads]
    set hash [dict get $defaults hash]
    if {$hash ne "" && $hash > $MAX_PASS_HASH} {
        set hash $MAX_PASS_HASH
    }
    # The preset's MultiPV is the pass's, and the engine window's own control is
    # where it is set - but a preset that says nothing is not a preset that asked
    # for one line. The review's stored Lines value (from before the setting moved
    # to the preset) is the next answer, and only then the old floor of two.
    set mpv [dict get $defaults mpv]
    if {![string is integer -strict $mpv] || $mpv < 1} {
        # The preset says nothing about MultiPV. That is not a request for one
        # line: the review's stored Lines value (from before the setting moved to
        # the preset) is the next answer, and two is the last.
        set mpv 0
        catch { set mpv $::reviewopt(mpv) }
        if {![string is integer -strict $mpv] || $mpv < 1} { set mpv 2 }
    }
    # A preset that does say one line still gets two: a verdict needs a second
    # line to be a verdict.
    if {$mpv < 2} { set mpv 2 }
    if {$mpv > $MAX_MPV} { set mpv $MAX_MPV }
    set lim [::review::passLimits [::review::presetLimits $enginecfg]]
    # Threads: one, whatever the preset says. The pass is depth-bounded in
    # practice - the shipped settings finish a position in seconds against a time
    # cap two orders of magnitude away - so threads cannot buy depth there; what
    # they do buy is a different answer on a rerun, because the table is written
    # by every thread and read racily on purpose (one judged move in four came out
    # differently, and a fixed depth cost 8.4x the nodes, 2.1x the wall clock).
    # A pass whose time cap does bind is not reproducible either way: the stop is
    # the clock, not a fixed tree. Pinning the threads there still removes the
    # racy table, and costs depth per position. The measurements are in
    # docs/review-threads.md.
    #
    # A preset that states no Threads keeps stating none: "" is the engine's own
    # default, and a pass may not invent an option the engine does not
    # advertise. So the rule bites where a preset has an answer to override.
    if {$threads ne ""} { set threads 1 }
    # The pre-pass switch: config over the built-in default, and the config wins
    # even when the answer is "off". Nothing global is consulted - the row that
    # used to hold it is gone, so the only two answers are the preset's and the
    # default's.
    set cloud [::review::switchValue $defaults cloud_eval]
    return [dict create threads $threads hash $hash mpv $mpv \
        depth [dict get $lim depth] movetime [dict get $lim movetime] \
        cloud_eval $cloud]
}

# The pre-pass switch resolved: what the config says, or the built-in default when
# it says nothing.
proc ::review::switchValue {defaults key} {
    variable PREPASS_DEFAULT
    set value [dict get $defaults $key]
    if {$value eq ""} { return [dict get $PREPASS_DEFAULT $key] }
    return $value
}

# Cross-field problems, for a dialog that wants to show them all at once. The
# review no longer holds a MultiPV of its own, so there is no second column to
# check var_lines against: ::reviewdriver::lines only ever yields as many lines
# as the preset's MultiPV, and var_lines is the review's own ceiling under
# them.
proc ::review::problems {} {
    return {}
}

# Position index the engine pass starts at.
#
# `bookEnd` is the first position that is no longer in the book (0 when the
# game never leaves it, or when book skipping is off). The pass starts one
# position EARLIER: the label for the move that leaves the book is judged from
# the evaluations and the alternative lines of the position before it, so
# starting at bookEnd would leave that move unjudgeable - the exact case an
# early novelty needs.
proc ::review::startPly {bookEnd} {
    set s [all]
    if {![dict get $s skip_book]} { return 0 }
    if {$bookEnd <= 0} { return 0 }
    return [expr {$bookEnd - 1}]
}

# The plies to search: every move from `startPly` to the end of the line.
# `plies` is the number of moves in the main line.
# How many plies of the open game follow `bookFile` from the first move: the
# moves that are in the book. `allBook` decides a game that never leaves the
# book: 1 answers the whole line (every move is a book move), 0 answers 0 (the
# classic annotator's "there is nothing to skip").
#
# The walk uses a book slot of its own so the Book window's and the annotator's
# books are not disturbed, and puts the board back where it found it.
proc ::review::bookEnd {bookFile {slot 5} {allBook 0}} {
    set end 0
    set plies 0
    catch { set plies [dict get [mainLineMap [sc_game UCI_mainLine]] plies] }
    set cursor [cursorSave]
    # The opening starts at the first move, not wherever the cursor is.
    catch { sc_move ply 0 }
    if {[catch {
        sc_book load $bookFile $slot
        set end 0
        # Step only while the move the game played is one the book offers from
        # this position. Merely asking whether the book has any move here would
        # step past a deviation: a game that plays 1.a3 against a book offering
        # 1.e4 would count the a3 itself as a book move and never judge it.
        while {![sc_pos isAt vend]} {
            lassign [sc_book moves $slot] bookmoves
            if {![string length $bookmoves]} { break }
            # Not ::move::Forward: at variations it asks which line and stays put.
            sc_move forward
            set played [sc_game info previousMoveNT]
            if {[lsearch -nocase -exact $bookmoves $played] < 0} {
                # The game left the book here: the move is not a book ply.
                catch { sc_move back 1 }
                break
            }
            incr end
        }
        sc_book close $slot
        if {$end >= $plies && !$allBook} {
            # The game never leaves the book: the annotator has nothing to skip.
            set end 0
        }
    }]} {
        catch { sc_book close $slot }
        set end 0
    }
    catch { cursorRestore $cursor }
    return $end
}

proc ::review::plan {plies bookEnd} {
    set out {}
    set start [startPly $bookEnd]
    for {set i [expr {$start + 1}]} {$i <= $plies} {incr i} { lappend out $i }
    return $out
}

# The positions (not moves) the engine pass searches: the reference position
# for each planned move - the position before it - plus the position after the
# last move, so that move can still be judged when its played move is not among
# the engine's lines. Ascending, so the pass walks the game forwards in the
# order a human reads it; `{}` when there is nothing to search, and never a
# negative position.
proc ::review::searchPlies {plies bookEnd} {
    set moves [plan $plies $bookEnd]
    if {![llength $moves]} { return {} }
    set out {}
    foreach m $moves { lappend out [expr {$m - 1}] }
    lappend out $plies
    return [lsort -unique -integer $out]
}

# The main line as `sc_game UCI_mainLine` returns it, indexed the way the rest
# of the pass needs it.
#
# Element 0 is the setup every position string starts from; every later element
# is one ply. A null move is not a token: it is emitted as a fresh
# "position fen ... moves" header IN PLACE OF that ply's move, so the indexes do
# not shift - the element at a null-move ply is simply not a move. Hence:
#
#   plies      the number of moves (null moves included)
#   moves      ply -> the UCI move played there, "" for a null move
#   positions  ply -> the "position ... moves" string of the position AFTER
#              that ply, restarted at every mid-list header
#
# `positions` is what spares the pass the board's own navigation while the
# engine runs: the strings are read once, before anything is written.
proc ::review::mainLineMap {ml} {
    set moves [dict create]
    set positions [dict create]
    if {[llength $ml] < 1} {
        return [list plies 0 moves $moves positions $positions]
    }
    set plies 0
    set acc [lindex $ml 0]
    dict set positions 0 $acc
    for {set ply 1} {$ply < [llength $ml]} {incr ply} {
        set token [lindex $ml $ply]
        if {[string match "position *" $token]} {
            # A null move: the header stands in for the move, and becomes the
            # base every position after it is built from.
            set acc $token
            dict set moves $ply ""
        } else {
            set acc "$acc $token"
            dict set moves $ply $token
        }
        dict set positions $ply $acc
        set plies $ply
    }
    return [list plies $plies moves $moves positions $positions]
}

# The move the game played at `ply`: the UCI token, or "" when there is none -
# a null move, a ply past the end of the line, or a ply the map does not have.
# It never returns a `position ...` header: that is a setup string, not a move,
# and a caller that treated it as one would look for a variation that cannot
# exist.
proc ::review::playedMove {map ply} {
    if {![string is integer -strict $ply]} { return "" }
    if {[catch { set moves [dict get $map moves] }]} { return "" }
    if {![dict exists $moves $ply]} { return "" }
    set token [dict get $moves $ply]
    if {$token eq "" || [string match "position *" $token]} { return "" }
    return $token
}

# Where the board is, in a form that can be put back exactly.
#
# `sc_move ply N` walks the MAIN line (`MoveToPly` is `MoveToStart` then N
# `MoveForward`s), so it always lands outside any variation, and `sc_pos
# location` is a ply counter: inside a variation it keeps counting but cannot
# say which line the board is in. What identifies a position is the ply counter
# plus the variation numbers walked to reach it, each with the number of moves
# played inside that variation.
#
#   {loc <absolute ply> base <main-line ply> path {{<var> <moves inside>} ...}}
#
# The path is outermost first, which is the order a restore has to enter.
proc ::review::cursorSave {} {
    set loc 0
    set base 0
    set path {}
    set fen ""
    if {[catch {
        # The position identity has to be read before walking out: the walk
        # leaves the cursor on the base ply, which is a different position.
        set fen [sc_pos fen]
        set loc [sc_pos location]
        set inner $loc
        # Exit one level at a time. `sc_var exit` returns to the position the
        # variation branched from, so the ply counter difference across the two
        # is how many moves were played inside that variation.
        while {[sc_var level] > 0} {
            set number [sc_var number]
            sc_var exit
            set outer [sc_pos location]
            lappend path [list $number [expr {$inner - $outer}]]
            set inner $outer
        }
        set base $inner
    }]} {
        # A cursor that cannot be read cannot be described; the ply counter
        # alone is still an honest answer, and it is on the main line.
        set base $loc
        set path {}
    }
    # The FEN identifies the position itself: a sibling renumbered by an
    # insertion can reach the same ply at the same level on a different line,
    # and the counter/level checks alone would call that an exact restore.
    return [list loc $loc base $base path [lreverse $path] fen $fen]
}

# Put the board back where `cursorSave` found it. Returns 1 when it landed
# exactly, or 0 when it could not and left the board on the main line at the
# saved base ply.
#
# `sc_var enter n` moves into the variation AND plays its first move, so the
# moves still to walk are `moves inside - 1`; 0 means the board was at the
# variation's own start, before its first move.
#
# A restore never raises and never lands inside the wrong variation. The
# realistic failure is a sibling renumbered by an insertion at the same branch
# point (`::review::writeMove` does exactly that), so the path it entered is
# checked against the recorded ply counter and level, and a mismatch retreats to
# the base ply rather than guessing.
# 1 when the exact path is restored; 0 when the line is gone and the board is
# left on the main-line base ply, which is still a known position; -1 when even
# that could not be done and the caller has to choose a safe position.
proc ::review::cursorRestore {state} {
    set exact 0
    if {[catch {
        set base [dict get $state base]
        sc_move ply $base
        foreach step [dict get $state path] {
            lassign $step number moves
            sc_var enter $number
            if {$moves == 0} {
                sc_move back
            } else {
                sc_move forward [expr {$moves - 1}]
            }
        }
        set wantFen ""
        if {[dict exists $state fen]} { set wantFen [dict get $state fen] }
        set gotFen ""
        catch { set gotFen [sc_pos fen] }
        if {[sc_pos location] == [dict get $state loc]
                && [sc_var level] == [llength [dict get $state path]]
                && ($wantFen eq "" || $gotFen eq $wantFen)} {
            set exact 1
        } elseif {[catch { sc_move ply $base }]} {
            set exact -1
        }
    }]} {
        set exact -1
        if {![catch { sc_move ply [dict get $state base] }]} { set exact 0 }
    }
    return $exact
}

# ── the line the cursor stands on ───────────────────────────────────────────
#
# Game Review judges the line the user is looking at. A line is addressed by
# ROUTE - the main-line prefix up to the branch, then the variation number
# entered at each level, outermost first - and keyed by line-local index, the
# shape mainLineMap already has: index 0 is the start position and 1..N are the
# moves. The plan, the searched positions and the verdict layer therefore read
# either map without changing.
#
# `ply` - the absolute sc_pos location - is carried per node for diagnostics and
# for the diagram check. It is never a key: the same ply is on every line that
# passes through it.

# The move that led to the position the board is on, as UCI; "" at the start of
# the game and at a null move. A null move is spelled 0000 in UCI and stands in
# for its own ply with a position header, so it is recorded as no move - the
# same thing mainLineMap does with the header it sees there.
proc ::review::nodeMove {} {
    set move ""
    catch { set move [sc_game info previousMoveUCI] }
    if {$move eq "0000"} { set move "" }
    return $move
}

# And its SAN, for the node's readable name.
proc ::review::nodeSan {} {
    set san ""
    catch { set san [sc_game info previousMove] }
    return $san
}

# Everything the map and the writer need about the position the board is on.
# `move` is passed in when the caller already knows it - the anchor that
# sc_var enter played - so the node and the anchor cannot disagree.
proc ::review::lineNode {index route {move ""} {anchor ""}} {
    set ply 0
    catch { set ply [sc_pos location] }
    set fen ""
    catch { set fen [sc_pos fen] }
    set comment ""
    catch { set comment [sc_pos getComment] }
    if {$move eq ""} { set move [nodeMove] }
    # A null move is 0000 on the board but no move for the writer. Keep the raw
    # anchor separately: visitLine still has to find the variation by it.
    if {$move eq "0000"} { set move "" }
    if {$anchor eq ""} { set anchor $move }
    return [dict create index $index route $route ply $ply fen $fen \
        uci $move anchor $anchor san [nodeSan] comment $comment \
        hasVerdict [expr {[labelOfComment $comment] ne ""}]]
}

# The line the cursor is on, as a route-addressed map.
#
#   cursor   a ::review::cursorSave dict, or one taken now
#
# Returns a dict:
#   plies       N, moves on the line
#   moves       index -> UCI played there ("" for a null move)
#   positions   index -> "position ..." spec of the position AFTER that index
#   nodes       index -> {index route ply fen uci san comment hasVerdict}
#   judged      indices to search and write (see below)
#   context     the indices left alone because they already carry a verdict
#   cursor      the captured cursor
#   cursorRoute variation numbers of the cursor, outermost first
#   cursorIndex base + sum of the route's depths: the move under the cursor
#   anchors     the first move of each route level, outermost first
#   lineKind    "main" | "variation"
#
# A variation line is the main-line prefix 1..base, then each route level's
# moves up to the next branch, then the innermost variation to its leaf. Either
# way the line runs to its end, not to the point the cursor stands on: on the
# main line that makes the map exactly mainLineMap's, inside a variation it makes
# the map the whole of that variation.
#
# The anchors exist because cursorSave records numbers and depths but not
# first moves, and `sc_var enter` both moves into a variation and plays its
# first move: the first move of each level has to be read before entering, or a
# sibling renumbered by an insertion would send the walk into another line.
#
# `judged` is the moves whose comment carries no verdict, so a review completes
# a partly labelled line node by node. A line whose every move is already
# labelled is judged whole rather than silently writing nothing - the main line
# already behaves so - and `context` is then empty.
#
# The board is left exactly where the cursor was; a restore that is not exact
# aborts the map with an error, so a caller that cannot trust the board never
# gets a map to write from.
proc ::review::currentLineMap {{cursor ""}} {
    if {$cursor eq ""} { set cursor [cursorSave] }
    # A map is only worth building from a cursor it can describe: a caller that
    # hands over something else would otherwise get a one-node map that looks
    # like the start of the game.
    set base 0
    set path {}
    if {[catch {
        set base [dict get $cursor base]
        set path [dict get $cursor path]
    }]} {
        error "the cursor is not a cursorSave dict"
    }
    set cursorRoute {}
    foreach step $path { lappend cursorRoute [lindex $step 0] }
    set nodes [dict create]
    set moves [dict create]
    set positions [dict create]
    set anchors {}
    set plies 0
    set why ""
    if {[catch {
        # cursorSave walked out of every variation to the main-line base ply.
        # The walk starts at the root and reads every position off the board
        # itself, so a line map and a game map cannot disagree about where a
        # move leaves the position.
        sc_move ply 0
        dict set positions 0 [sc_game UCI_currentPos]
        dict set nodes 0 [lineNode 0 {} ""]
        for {set i 1} {$i <= $base} {incr i} {
            if {[sc_move forward 1] < 1} {
                error "the main line is shorter than the cursor's base ply"
            }
            set plies $i
            set node [lineNode $i {}]
            dict set nodes $i $node
            dict set moves $i [dict get $node uci]
            dict set positions $i [sc_game UCI_currentPos]
        }
        # One level at a time: read the anchors at the branch point, enter,
        # then walk the moves the cursor had played inside that variation.
        set level 0
        set extend 1
        foreach step $path {
            lassign $step number depth
            set sibs {}
            catch { set sibs [sc_var list UCI] }
            set anchor [lindex $sibs $number]
            # `moves 0` is also the cursor at a nonempty variation's first
            # position, before its first move has been played. The variation's
            # first move, not the cursor depth, decides whether there is a line
            # to enter; only a genuinely empty variation contributes no node.
            if {$anchor eq ""} {
                # A cursor that claims moves inside a variation that is not
                # there is a broken route. A depth of 0 with no anchor is an
                # empty variation at its own start, which contributes nothing.
                if {$depth > 0} {
                    error "variation $number is not on this line"
                }
                set extend 0
                break
            }
            lappend anchors $anchor
            sc_var enter $number
            incr plies
            set route [lrange $cursorRoute 0 $level]
            # The anchor is the raw UCI move for route validation; a null move
            # is 0000 on the board but no move for the writer.
            set node [lineNode $plies $route "" $anchor]
            dict set nodes $plies $node
            dict set moves $plies [dict get $node uci]
            dict set positions $plies [sc_game UCI_currentPos]
            for {set k 1} {$k < $depth} {incr k} {
                if {[sc_move forward 1] < 1} {
                    error "the variation is shorter than the cursor"
                }
                incr plies
                set node [lineNode $plies $route]
                dict set nodes $plies $node
                dict set moves $plies [dict get $node uci]
                dict set positions $plies [sc_game UCI_currentPos]
            }
            incr level
        }
        # To the leaf: the line is reviewed to its end, not to the point the
        # cursor happens to stand on. On the main line that is the whole game, so
        # a main-line map is mainLineMap's; inside a variation it is that
        # variation's leaf. `sc_move forward` answers 0 at the end of the line,
        # which is the loop `sc_move endVar` runs - kept explicit because every
        # position on the way is a node of the map.
        if {$extend} {
            set route $cursorRoute
            while {[sc_move forward 1] > 0} {
                incr plies
                set node [lineNode $plies $route]
                dict set nodes $plies $node
                dict set moves $plies [dict get $node uci]
                dict set positions $plies [sc_game UCI_currentPos]
            }
        }
    } err]} {
        set why $err
    }
    # The board goes back before anything else is decided: a map that moves the
    # cursor is a map the caller cannot trust to have changed nothing.
    if {[cursorRestore $cursor] != 1 && $why eq ""} {
        set why "the cursor could not be put back on its line"
    }
    if {$why ne ""} { error $why }
    set unlabelled {}
    set labelled {}
    for {set i 1} {$i <= $plies} {incr i} {
        # A null move is a ply, not a move to review. Keep its position in the
        # map, but do not let it count as an unreviewed move: otherwise a line
        # whose real moves are all labelled would be judged as the null move
        # alone on the next press.
        set uci ""
        catch { set uci [dict get [dict get $nodes $i] uci] }
        if {$uci eq ""} { continue }
        if {[dict get [dict get $nodes $i] hasVerdict]} {
            lappend labelled $i
        } else {
            lappend unlabelled $i
        }
    }
    if {[llength $unlabelled]} {
        set judged $unlabelled
        set context $labelled
    } else {
        set judged $labelled
        set context {}
    }
    set lastRoute {}
    if {$plies > 0} { set lastRoute [dict get $nodes $plies route] }
    set cursorIndex $base
    foreach step $path { incr cursorIndex [lindex $step 1] }
    return [dict create plies $plies moves $moves positions $positions \
        nodes $nodes judged $judged context $context cursor $cursor \
        cursorRoute $cursorRoute cursorIndex $cursorIndex anchors $anchors \
        lineKind [expr {[llength $lastRoute] ? "variation" : "main"}]]
}

# Walk the line once with the cursor, running `body` at each named index.
#
# This is the only proc that moves the board imperatively for a line: one
# cursorSave, one root-to-leaf walk, one cursorRestore. `indices` are line
# indexes (1..plies); `body` is called as `{*}$body <node>` with the cursor on
# that node and receives the node's dict from the map.
#
# The descent uses the primitives cursorRestore uses - `sc_move ply` for the
# prefix, `sc_move forward` inside a line, `sc_var enter` at a branch - plus the
# anchor: the variation number alone cannot say which branch is meant, because
# an insertion renumbers the siblings. The first move is therefore confirmed
# before every enter, and a mismatch aborts to the base ply - a known position -
# rather than entering the wrong branch.
#
# Returns {restored <1|0|-1>}: 1 the walk ran and the cursor is back exactly,
# 0 the line was not what the map described and the board is on the base ply,
# -1 the cursor could not even be read.
proc ::review::visitLine {map indices body} {
    set nodes [dict create]
    catch { set nodes [dict get $map nodes] }
    set plies 0
    catch { set plies [dict get $map plies] }
    set want {}
    foreach i $indices {
        if {[string is integer -strict $i] && $i >= 1 && $i <= $plies} { lappend want $i }
    }
    set want [lsort -unique -integer $want]
    # The prefix's last index: where an abort leaves the board.
    set base 0
    for {set i 1} {$i <= $plies} {incr i} {
        if {![llength [dict get $nodes $i route]]} { set base $i }
    }
    set cursor ""
    if {[catch { set cursor [cursorSave] }]} { return [list restored -1] }
    set stopped 0
    set failed ""
    set failedInfo ""
    if {[catch {
        sc_move ply 0
        set prev {}
        for {set i 1} {$i <= $plies} {incr i} {
            set node [dict get $nodes $i]
            set route [dict get $node route]
            if {[llength $route] > [llength $prev]} {
                set number [lindex $route end]
                set anchor ""
                catch { set anchor [dict get $node anchor] }
                if {$anchor eq ""} { catch { set anchor [dict get $node uci] } }
                set sibs {}
                catch { set sibs [sc_var list UCI] }
                if {$number >= [llength $sibs] || [lindex $sibs $number] ne $anchor} {
                    set stopped 1
                    break
                }
                sc_var enter $number
            } elseif {[sc_move forward 1] < 1} {
                set stopped 1
                break
            }
            if {[sc_pos location] != [dict get $node ply]} { set stopped 1 ; break }
            # The ply counter and the route anchor identify the line, not the
            # move: an interior move replaced in place keeps both. The node's
            # FEN is the position itself, so compare it before any callback can
            # write the old verdict onto the replacement move.
            set wantFen ""
            catch { set wantFen [dict get $node fen] }
            set liveFen ""
            catch { set liveFen [sc_pos fen] }
            if {$wantFen ne "" && $liveFen ne $wantFen} { set stopped 1 ; break }
            # A branch is identified by its first move, and Scid allows two
            # sibling variations to start with the same move. The duplicate's
            # first position is identical, so confirm the next node on the same
            # route before the writer runs on the first one.
            if {[llength $route] > [llength $prev] && $i < $plies} {
                set nextNode [dict get $nodes [expr {$i + 1}]]
                if {[llength [dict get $nextNode route]] == [llength $route]} {
                    if {[catch { sc_move forward 1 } made] || $made < 1} {
                        set stopped 1
                        break
                    }
                    set nextFen ""
                    catch { set nextFen [sc_pos fen] }
                    if {$nextFen ne [dict get $nextNode fen]} {
                        set stopped 1
                        break
                    }
                    if {[catch { sc_move back 1 } made] || $made < 1} {
                        set stopped 1
                        break
                    }
                }
            }
            if {[lsearch -exact $want $i] >= 0} { {*}$body $node }
            set prev $route
        }
    } err]} {
        set failed $err
        set failedInfo $::errorInfo
    }
    if {$failed ne ""} {
        # The body failed part-way: put the cursor back and let the caller see
        # why, with the body's own trace. The walk decides nothing else.
        catch { cursorRestore $cursor }
        error $failed $failedInfo
    }
    if {$stopped} {
        catch { sc_move ply $base }
        return [list restored 0]
    }
    return [list restored [cursorRestore $cursor]]
}

# The diagram tag D on the move BEFORE `index`: the NAGs of a position belong to
# the move that led to it, and the exporter draws the position after that move -
# which is where the mistake was played. Node-local ::review::setDiagram: the
# cursor is placed by route, not by ply, and the main-line original is
# untouched. Returns 1 when the mark was set or cleared, 0 when it was not.
proc ::review::setDiagramAt {map index on} {
    if {![string is integer -strict $index] || $index < 2} { return 0 }
    variable atResult
    variable atRefused
    set atResult 0
    set atRefused 0
    set r {}
    catch {
        set r [visitLine $map [list [expr {$index - 1}]] [list ::review::diagramNode $on]]
    }
    if {![dict exists $r restored] || [dict get $r restored] != 1} { return 0 }
    return $atResult
}

# The node the diagram mark goes on. The cursor is on it, so the check
# setDiagram makes - is this the position the mark names - is the node's own
# ply.
proc ::review::diagramNode {on node} {
    variable atResult
    variable atRefused
    set atResult 0
    if {[catch { sc_pos location } loc] || $loc != [dict get $node ply]} { return }
    if {$on} {
        set atResult [addNagIfAbsent D]
        # addNagIfAbsent answers 1 for a write and 0 for a mark that was
        # there already; a move with no room answers 1 too, so the move is
        # read back rather than trusted.
        if {$atResult && [lsearch -exact [::review::nags] D] < 0} {
            # The attempt happened; the mark is not there: a refusal.
            set atResult 0
            set atRefused 1
        }
    } else {
        set atResult [dropNag D]
    }
    return
}

# How many marks the move before `index` can still take, and whether it already
# carries the diagram. D is not `index`'s own mark: it belongs on the move
# before, where the mistake was played from, so it competes for that move's
# slots - which that move's own verdict has also been writing into.
#
# MAX_NAGS is 8 with a NUL sentinel (src/movetree.h), and Game::AddNag appends
# only while nagCount + 1 < MAX_NAGS (src/game.cpp): seven are usable, so a move
# carrying six has exactly one slot left. The replacements AddNag does in place
# (a move mark over a move mark, a position mark over a position mark) need no
# slot of their own.
#
# `free` is 0 when the line cannot be walked back to index-1 and for index 1 -
# a line's first move has no move before it to put D on.
proc ::review::roomAt {map index} {
    set none [dict create free 0 diagram 0]
    if {![string is integer -strict $index] || $index < 2} { return $none }
    variable roomResult
    set roomResult $none
    set r {}
    catch { set r [visitLine $map [list [expr {$index - 1}]] [list ::review::roomAtNode]] }
    if {![dict exists $r restored] || [dict get $r restored] != 1} { return $none }
    return $roomResult
}

# The body roomAt's walk runs with the cursor on the move before the node.
proc ::review::roomAtNode {node} {
    variable roomResult
    if {[catch { sc_pos location } loc] || $loc != [dict get $node ply]} { return }
    set marks {}
    catch { set marks [nags] }
    set free [expr {7 - [llength $marks]}]
    if {$free < 0} { set free 0 }
    set roomResult [dict create free $free \
        diagram [expr {[lsearch -exact $marks D] >= 0}]]
    return
}

# Does the diagram take the last mark the move before can give? Yes for a
# mistake/blunder with diagrams on, when that move is not already carrying D and
# has exactly one slot free.
#
# The two marks are on different moves - the assessment stays on the verdict's
# own move, whose slots are untouched - so this is a choice, not a capacity
# squeeze: when the move before is down to one slot the review spends it on the
# diagram, and leaves the assessment out. D is the mark the game cannot say in
# words, while the assessment is the very score the [%eval] beside the verdict
# already shows, so of the two the diagram is the one worth its slot.
proc ::review::diagramTakesLastSlot {label diagram free hasD} {
    if {!$diagram} { return 0 }
    if {$label ne "mistake" && $label ne "blunder"} { return 0 }
    if {$hasD} { return 0 }
    return [expr {$free == 1}]
}

# When the Move Comment button may write.
#
# The current analysis may be shallower than a review, and a comment written
# from a depth-12 result is not the comment the user asked for. With
# move_comment_wait set (the default), the button waits until the running
# analysis reaches the review depth; without it, it writes whatever the engine
# has now. Returns "now", or the depth it is waiting for.
proc ::review::moveCommentPlan {depth_now {depth ""}} {
    set s [all]
    set target $depth
    # The depth a comment has to agree with is the pass's, and the pass's is the
    # engine preset's (::review::passLimits). A caller that knows the preset
    # passes its depth in; one that does not gets the unconfigured depth, the same
    # answer ::review::effective would give a preset with no Limits.
    if {$target eq ""} { set target [dict get [::review::passLimits {}] depth] }
    if {![dict get $s move_comment_wait]} { return now }
    if {$depth_now ne "" && [string is integer -strict $depth_now] && $depth_now >= $target} {
        return now
    }
    return $target
}

# The NAG that stands beside a label, if any. A label is the review's word; a
# NAG is the mark a PGN reader and the board's annotation display show, so the
# two have to agree. best/excellent/good are unmarked, as in the classic ladder.
proc ::review::nagForLabel {label} {
    switch -- $label {
        blunder    { return "??" }
        mistake - miss { return "?" }
        inaccuracy { return "?!" }
        brilliant  { return "!!" }
        great      { return "!" }
    }
    return ""
}

# The position-assessment marks: "=" for a level position, "+="/"+/-" for a
# small and a clear White advantage, "+-"/"+--" for a winning one, and the
# mirrored half for Black. They are NAGs 10-21, a different slot from the six
# move marks, so a move can carry both. The Informant thresholds are the ones in
# options.tcl; the fallbacks keep this callable in a tclsh that has not loaded
# them.
variable ::review::ASSESSMENT_KEYS {+= +/- +- +--}
variable ::review::ASSESSMENT_DEFAULTS {0.5 1.5 2.5 4.0}
variable ::review::ASSESSMENT_TABLE {= += +/- +- +-- = =+ -/+ -+ --+}

# The assessment for one score in pawns from White's point of view - the same
# figure [%eval] shows. The comparison is strict, as in the classic annotator:
# 0.5 exactly is already "+=".
proc ::review::scoreToNag {score} {
    variable ASSESSMENT_KEYS
    variable ASSESSMENT_DEFAULTS
    variable ASSESSMENT_TABLE
    if {![string is double -strict $score]} { return "" }
    set tmp [expr {abs($score)}]
    set i 0
    foreach key $ASSESSMENT_KEYS fallback $ASSESSMENT_DEFAULTS {
        set limit $fallback
        if {[info exists ::informant($key)]} { set limit $::informant($key) }
        if {$tmp < $limit} { break }
        incr i
    }
    if {$score < 0.0} { set i [expr {$i + 5}] }
    return [lindex $ASSESSMENT_TABLE $i]
}

# The assessment a verdict carries, from the position's [%eval]: "" when the
# pass had no score to show, so the mark can never disagree with the number in
# the comment.
proc ::review::assessmentNag {eval_cp} {
    if {$eval_cp eq "" || ![string is double -strict $eval_cp]} { return "" }
    return [::review::scoreToNag [expr {$eval_cp / 100.0}]]
}

# The symbols an assessment can be, for taking one off the move. The nine bands
# the review writes, and the two ambiguous symbols a game may already carry -
# "~" (unclear) and "~=" (unclear, level) - which are the same kind of position
# assessment, so the Replace option treats them alike.
proc ::review::assessmentNags {} {
    return {= ~ += =+ +/- -/+ +- -+ +-- --+ ~=}
}

# Put `nag` on the move as its one assessment, keeping every other NAG. AddNag
# replaces the first position NAG and appends when there is none, so any second
# one is cleared first: a move is not meant to carry two assessments.
proc ::review::setAssessment {nag} {
    if {$nag eq ""} { return 0 }
    set marks [::review::assessmentNags]
    set keep {}
    set replacing 0
    foreach n [::review::nags] {
        if {[lsearch -exact $marks $n] >= 0} {
            set replacing 1
        } else {
            lappend keep $n
        }
    }
    # With nothing in the assessment slot AddNag appends and leaves the other
    # marks alone; only a second assessment has to be cleared first.
    if {!$replacing} {
        sc_pos addNag $nag
        return 1
    }
    sc_pos clearNags
    foreach n $keep { sc_pos addNag $n }
    sc_pos addNag $nag
    return 1
}

# The assessment symbols already on the move, as a list.
proc ::review::assessmentsHere {} {
    set marks [::review::assessmentNags]
    set out {}
    foreach n [::review::nags] {
        if {[lsearch -exact $marks $n] >= 0} { lappend out $n }
    }
    return $out
}

# The label a comment already carries, in the current language or in English, or
# "" when it carries none. The review still reads it to know whether a node was
# labelled at all (hasVerdict); it no longer removes marks by it.
proc ::review::labelOfComment {comment} {
    # Our token is at the end of the comment - [Label] or [Label] [%eval ...] -
    # because writeMove appends it to whatever was there. A label word in the
    # middle of the user's prose must not be mistaken for a previous verdict.
    # The verdict lives inside the review's colour span, so the tail is compared
    # with the span tags removed.
    set tail [regsub -all {</?span[^>]*>} [string trim $comment] ""]
    # The coach writes whole lines after the verdict. They are machine markers,
    # not prose: a verdict followed by [Coach] or [Phase ...] is still the
    # move's verdict, and hiding it would leave the old mark on the move.
    # The phase heading is "[Opening phase]" now, in the window's language, and
    # "[Phase ...]" in a game reviewed before: both are coach lines.
    set phaseHeads [list "Opening phase" "Middlegame phase" "Endgame phase"]
    catch { set phaseHeads [::reviewcoach::phaseLabels] }
    while {1} {
        set before $tail
        regsub -line {\s*\[Phase [^\]]*\][^\n]*$} $tail {} tail
        foreach head $phaseHeads {
            regsub -all {[][\\.*+?(){}^$|]} $head {\\&} esc
            regsub -line "\\s*\\\[$esc\\\]\[^\n\]*\$" $tail {} tail
        }
        regsub -line {\s*\[Coach\][^\n]*$} $tail {} tail
        set tail [string trim $tail]
        if {$tail eq $before} { break }
    }
    regsub {\s*\[%eval [^\]]*\]\s*$} $tail {} tail
    foreach label {best excellent good inaccuracy mistake blunder brilliant great miss forced book} {
        foreach word [list [::movelabels::text $label] [string totitle $label]] {
            set token "\[$word\]"
            set n [string length $token]
            if {$word ne "" && [string length $tail] >= $n &&
                [string equal [string range $tail end-[expr {$n - 1}] end] $token]} {
                return $label
            }
        }
    }
    return ""
}

# The symbol a code stands for. sc_pos getNags prints the six move marks as
# symbols and every other NAG as "$<code>", because a plain PGN may only spell
# those six - so the review layer decodes the codes here and nowhere else.
# Every caller compares marks by symbol, and a comparison against D that meets
# "$201" matches nothing and fails silently. The symbols are ones game_parseNag
# accepts, so a mark that is cleared and re-added by a rewrite round-trips; a
# code the table does not know is left as "$<code>", which addNag accepts
# unchanged and no caller compares against.
proc ::review::nagSymbol {token} {
    if {![regexp {^\$([0-9]+)$} $token -> code]} { return $token }
    switch -- $code {
        1   { return "!" }
        2   { return "?" }
        3   { return "!!" }
        4   { return "??" }
        5   { return "!?" }
        6   { return "?!" }
        10  { return "=" }
        13  { return "~" }
        14  { return "+=" }
        15  { return "=+" }
        16  { return "+/-" }
        17  { return "-/+" }
        18  { return "+-" }
        19  { return "-+" }
        20  { return "+--" }
        21  { return "--+" }
        44  { return "~=" }
        146 { return "N" }
        147 { return "x" }
        201 { return "D" }
    }
    return $token
}

# The move's NAGs as a list of symbols; "0" is what sc_pos reports for none.
proc ::review::nags {} {
    set nags [sc_pos getNags]
    if {$nags eq "0"} { return {} }
    set out {}
    foreach n $nags { lappend out [nagSymbol $n] }
    return $out
}

# True when the move already carries a move mark. Six symbols: the five the
# review writes plus !? (Scid's AddNag replaces the first move mark in place,
# so with replace_marks off an existing !? must be seen as a conflict or it
# would be overwritten). With replace_marks on (the default) the review's own
# mark replaces it in place; with the option off a mark already there is left
# alone and the review writes none.
proc ::review::hasMoveNag {} {
    foreach n {! ? !! ?? !? ?!} {
        if {[lsearch -exact [::review::nags] $n] >= 0} { return 1 }
    }
    return 0
}

proc ::review::addNagIfAbsent {nag} {
    if {$nag eq ""} { return 0 }
    if {[lsearch -exact [::review::nags] $nag] >= 0} { return 0 }
    sc_pos addNag $nag
    return 1
}

# Remove one NAG and keep the rest. There is no remove-Nag command; clear and
# re-add the ones that stay. A NAG the user put on the move is kept unless it is
# the same symbol the review wrote.
proc ::review::dropNag {nag} {
    set nags [::review::nags]
    if {[lsearch -exact $nags $nag] < 0} { return 0 }
    set keep [lsearch -all -inline -not -exact $nags $nag]
    sc_pos clearNags
    foreach n $keep { sc_pos addNag $n }
    return 1
}

# The diagram tag D sits on the move BEFORE `ply`: the NAGs of a position belong
# to the move that led to it, and the exporter draws the position after that
# move - which is where the mistake was played. A D on the move before a move the
# last review labelled mistake/blunder is treated as the review's and replaced;
# one anywhere else is left alone.
proc ::review::setDiagram {ply on} {
    if {![string is integer -strict $ply] || $ply < 2} { return 0 }
    if {[catch { sc_move ply [expr {$ply - 1}] }]} { return 0 }
    if {[catch { sc_pos location } loc] || $loc != [expr {$ply - 1}]} { return 0 }
    if {$on} {
        return [::review::addNagIfAbsent D]
    }
    return [::review::dropNag D]
}

# Is the diagram on the move before `ply`? The read-back a writer makes after
# ::review::setDiagram: D is append-only and AddNag has a fixed capacity, so a
# refused diagram is told from one that was already there by reading it back.
# The cursor is left on the move the mark belongs to, as setDiagram leaves it.
proc ::review::hasDiagram {ply} {
    if {![string is integer -strict $ply] || $ply < 2} { return 0 }
    if {[catch { sc_move ply [expr {$ply - 1}] }]} { return 0 }
    return [expr {[lsearch -exact [::review::nags] D] >= 0}]
}

# ── the write order, in one place ───────────────────────────────────────────
#
# The two marks a verdict carries:
#
#   nag     the move mark the label implies ("" for best/good/excellent)
#   assess  the position assessment the writer planned for this move: a band
#           that differs from the last one written, from the same score the
#           [%eval] shows ("" when the band did not change or the pass had no
#           score). Decoupled from the move mark: a quiet move may carry an
#           assessment and a marked move may carry none.
#
# A writer that has to plan around the marks - to know which slot the diagram
# takes, or whether the exercise applies - asks this instead of re-deriving
# them, so the mapping from verdict to marks exists once.
proc ::review::markSet {label eval_cp} {
    set nag [nagForLabel $label]
    return [dict create nag $nag assess [assessmentOnChange $eval_cp]]
}

# The assessment a move is given on its own: the band of the position after the
# move when it differs from the equal band a game starts on. "" while the band
# stays equal or there is no score. A pass with neighbours carries the band
# forward itself (::reviewdriver::writeResults and writeLine) and advances it
# only when the assessment is really written, so a band the diagram's last mark
# displaces stays pending for the next scored move.
proc ::review::assessmentOnChange {eval_cp {last "="}} {
    set band [assessmentNag $eval_cp]
    if {$band eq "" || $band eq $last} { return "" }
    return $band
}

# The assessment to write on each scored move of a game, in game order.
#
# `scores` is an ordered list of {ply eval_cp} - the scored moves only, so a
# book or unscored move is simply absent and the last band carries over.
# `start` is the last assessment before the first scored move: the equal band
# "=" for a game, or the band of the position before a single commented move.
# A band is written only where it differs from the last one written, so the
# first assessment appears at the move that first tips the balance, nothing is
# repeated while the band holds, and a return to equal writes "=". Returns a
# dict ply -> assessment symbol. The writers walk a pass move by move instead,
# so a band whose assessment could not be placed stays pending; this answers the
# same rule over a whole list at once and is what the harnesses pin it with.
proc ::review::assessmentChanges {scores {start "="}} {
    set last $start
    set out [dict create]
    foreach pair $scores {
        lassign $pair ply eval_cp
        set band [assessmentNag $eval_cp]
        if {$band eq ""} { continue }
        if {$band ne $last} {
            dict set out $ply $band
            set last $band
        }
    }
    return $out
}

# ::review::applyMarks is the single implementation of the order a review writes
# a move's marks in, most important first:
#
#   1. D, the diagram request - reserved and placed first. It is append-only (it
#      never replaces a mark) and it is the one the game cannot say in words,
#      so where the move before can give only one slot the diagram takes it.
#   2. The move mark (!!, ?, ??, !, ?! ...). A mark already on the move is
#      replaced when replace_marks is on (the default) and left alone when it
#      is off; the same symbol already there is no conflict and writes nothing.
#   3. The assessment (=, +-, ...) - when the writer planned one on this move
#      and the diagram has not taken the move-before's last slot. An assessment
#      already on the move is replaced when replace_marks is on and left alone
#      when it is off; nothing is ever taken off a move.
#   4. The exercise nag - last, and a no-op when it would repeat the move mark
#      already placed: its own writer finds the symbol there and adds only the
#      flag and the difficulty comment.
#
# The whole set is decided before anything is written - ::review::markSet for
# the two marks, then the caller's reservation - so a move that arrives full
# loses its least important mark and never the one the rest was planned around:
# a writer cannot write, then discover that the move is full.
#
# `label` and `eval_cp` are the verdict (::review::markSet reads them); `diagram`
# is the review's diagram setting, used only together with -diagram. The acts
# that are mechanism rather than order are the caller's, as command prefixes:
#
#   -diagram CMD       places D on the move before the verdict's; run first.
#   -diagramCheck CMD  answers 1 when D is on its move; "" trusts the placement.
#   -onMove CMD        puts the cursor back on the move being marked, after the
#                      diagram step and before the marks.
#   -exercise CMD      the exercise's own writer, run last.
#   -where PREFIX      "ply 12" / "index 3": what every reason starts with.
#   -reserve 0|1       1 when the diagram has the move-before's last mark, so
#                      the assessment steps aside - ::review::diagramTakesLastSlot
#                      or ::review::roomAt decided it, before this call.
#   -marks DICT        the {nag ... assess ...} set the caller decided itself,
#                      for a writer whose marks do not come from a label. The
#                      classic annotate pass is that writer: its move mark is
#                      the Informant drop ladder (::reviewannotate::nagForDrop),
#                      which is not the label ladder on purpose - a two-pawn
#                      drop is "??" even where the review's word is [Mistake] -
#                      and it writes an assessment on moves that carry no mark.
#                      Empty (the default) means ::review::markSet decides.
#
# Returns the reasons a mark did not fit, in the writers' own words ("ply 4: no
# room for the = assessment"). A mark that did not fit is a warning, not a
# refused move: the verdict comment and its [%eval] are in the game either way.
# The cursor is left on the move being marked.
proc ::review::applyMarks {label eval_cp diagram args} {
    array set o {-where {} -reserve 0 -diagram {} -diagramCheck {} \
        -onMove {} -exercise {} -marks {} -errorVar {}}
    array set o $args
    set where $o(-where)
    set pre [expr {$where eq "" ? "" : "$where: "}]
    set reasons {}
    # Decide the whole set before writing anything. hasMoveNag reads the move the
    # cursor stands on, which is why the caller leaves it on the verdict's move.
    set marks $o(-marks)
    if {![dict size $marks]} { set marks [markSet $label $eval_cp] }
    set nag [dict get $marks nag]
    set assess [dict get $marks assess]
    # Whether a mark already on the move is replaced by the review's, or left
    # alone: the Replace conflicting marks and assessments setting, on by
    # default. A harness without the review layer gets the default.
    set replace 1
    catch { set replace [::review::get replace_marks] }
    # 1. The diagram, first and append-only.
    if {$diagram && $o(-diagram) ne ""} {
        catch { {*}$o(-diagram) }
        if {$o(-diagramCheck) ne ""} {
            if {[catch {{*}$o(-diagramCheck)} placed]} { set placed 0 }
            if {!$placed} {
                lappend reasons "${pre}no room for the diagram mark"
            }
        }
    }
    if {$o(-onMove) ne ""} { catch { {*}$o(-onMove) } }
    # 2. The move mark.
    if {$nag ne ""} {
        if {![hasMoveNag] || $replace} {
            catch { addNagIfAbsent $nag }
            if {[lsearch -exact [nags] $nag] < 0} {
                lappend reasons "${pre}no room for the $nag mark"
            }
        }
    }
    # 3. The assessment the writer planned for this move, or nothing when the
    # band did not change. An assessment already on the move is replaced only
    # when replace_marks is on - and the same symbol is no conflict at all.
    # Nothing is taken off a move.
    if {$assess ne "" && !$o(-reserve)} {
        set existing [assessmentsHere]
        set same [expr {[llength $existing] == 1 && [lindex $existing 0] eq $assess}]
        if {!$same && (![llength $existing] || $replace)} {
            catch { setAssessment $assess }
            if {[lsearch -exact [nags] $assess] < 0} {
                lappend reasons "${pre}no room for the $assess assessment"
            }
        } elseif {!$same} {
            # The option keeps the symbol already on the move: nothing written for
            # the assessment, and the reason says so, so a writer knows the band
            # change did not land here.
            lappend reasons "${pre}the existing [lindex $existing 0] assessment kept, $assess left out"
        }
    } elseif {$assess ne "" && $o(-reserve)} {
        lappend reasons "${pre}the diagram took the last mark, $assess left out"
    }
    # 4. The exercise, last. A writer that throws is a failure, not a mark the
    # move had no room for, so it goes to the caller's own error list when one
    # was named: only the capacity misses above are warnings, and a pass that
    # files a real write failure as a warning counts the move as written.
    if {$o(-exercise) ne ""} {
        if {[catch { {*}$o(-exercise) } ex]} {
            if {$o(-errorVar) ne ""} {
                upvar 1 $o(-errorVar) failedReasons
                lappend failedReasons "${pre}$ex"
            } else {
                lappend reasons "${pre}$ex"
            }
        }
    }
    return $reasons
}

# The labels whose word may stand in for `label`, most specific first. The
# review computes every label exactly as the ladder did; the Labels tab's boxes
# choose only which word is written, so a hidden label falls back to the next
# word in its chain and, when none is ticked, writes no word at all:
#
#   brilliant, great, forced  the top move's own grade, Best
#   miss                     its base ladder grade (Inaccuracy, Mistake or
#                            Blunder, whichever the ladder gave before refine
#                            returned miss)
#   book                     nothing - a book move is never searched, so it
#                            has no base grade
#   every other label        itself
proc ::review::labelChain {label {base ""}} {
    switch -- $label {
        brilliant { return {brilliant best} }
        great     { return {great best} }
        forced    { return {forced best} }
        miss      { return [expr {$base ne "" ? [list miss $base] : {miss}}] }
        book      { return {book} }
    }
    return [list $label]
}

# Whether the review writes a label's word into a comment: its box on the
# Labels tab. A harness with no review layer writes it.
proc ::review::writesWord {label} {
    if {[catch { ::review::get write_$label } on]} { return 1 }
    return $on
}

# The label whose word the boxes actually write: the first candidate in the
# label's chain whose box is on, or "" when every box in the chain is off.
# The report reads this too, so the header's tally and key moments count and
# name the word the move's own comment carries.
proc ::review::writtenLabel {label {base ""}} {
    foreach cand [labelChain $label $base] {
        if {[writesWord $cand]} { return $cand }
    }
    return ""
}

# The word a label's chain picks, or "" when every box in the chain is off.
proc ::review::commentWord {label {base ""}} {
    set cand [writtenLabel $label $base]
    if {$cand eq ""} { return "" }
    return "\[[::movelabels::text $cand]\]"
}

# The comment a move carries: the word the label's chain picks, then the
# evaluation as [%eval] so the graph and other tools read it back. The Labels
# tab's boxes leave the chosen word out of the game file: a word on every judged
# move buries the marks that matter. The [%eval] stays either way - ::seed::score
# reads the first one it finds and the graph depends on it - and nothing is
# written for a move that has neither.
proc ::review::commentText {label eval_cp {base ""}} {
    set txt [commentWord $label $base]
    if {$eval_cp ne ""} {
        if {$txt ne ""} { append txt " " }
        append txt "\[%eval [::seed::label $eval_cp]\]"
    }
    return $txt
}

# Drop what a previous review wrote: our label, in the language it was written
# in, and the [%eval] beside it. A re-review has to replace them rather than
# stack a second verdict, and ::seed::score reads the first [%eval] it finds, so
# leaving the old one makes the graph show the score that was just replaced.
# Other tokens ([%clk], [%emt]) and the user's prose are kept.
# The words the label ladder can have written, in the current language and in
# English (always loaded as the fallback). Only these brackets are ours: a
# positional rule ("anything in front of an evaluation") also deletes a user's
# [Source] tag, and a verdict written under a language this session never
# loaded is left alone rather than guessed at.
proc ::review::labelWords {} {
    set words {}
    foreach label {best excellent good inaccuracy mistake blunder brilliant great miss forced book} {
        lappend words [::movelabels::text $label]
        set key "MoveLabel[string totitle $label]"
        if {[info exists ::translations(E,$key)]} {
            lappend words $::translations(E,$key)
        }
    }
    return [lsort -unique $words]
}

proc ::review::stripReviewTokens {comment} {
    return [stripLabels [regsub -all {\[%eval\s+[^\]]*\]} $comment ""]]
}

# The part of stripReviewTokens that leaves the evaluations.
proc ::review::stripLabels {out} {
    foreach word [labelWords] {
        set out [string map [list "\[$word\]" ""] $out]
    }
    # The verdict is written in one span. Removing its tokens can leave the
    # wrapper behind; a second review must not stack empty spans.
    set out [::commentcolors::stripEmpty $out]
    # Collapse the gap the tokens left, but not the line breaks of a comment
    # the user wrote themselves.
    return [string trim [regsub -all {[ \t]{2,}} $out " "]]
}

# A comment without all that a review and its coach wrote by themselves: the
# verdict, the report before the game and the coach's lines. sc_game merge calls
# it, because they are about the game that was reviewed.
proc ::review::stripGenerated {comment} {
    # All of it has a word in brackets, or the coach's colour. Looking for more
    # than a verdict is slow: the coach's lines are known by the words of every
    # language.
    set coach "<span style=\"color:$::commentcolors::coachColor\">"
    set hasCoach [expr {[string first $coach $comment] >= 0}]
    if {!$hasCoach && [string first "\[" $comment] < 0} { return $comment }
    set out [stripLabels $comment]
    if {!$hasCoach && [string first "\[" $out] < 0} { return $out }
    set noReport [::reviewreport::stripHeader $out]
    if {[string first "<span style=\"color:" $comment] >= 0} {
        # A line such as "Opening: ..." is the coach's only in its colour:
        # otherwise it is the reader's.
        set lines {}
        foreach line [split $noReport "\n"] {
            if {[string first $coach $line] == 0} { set line [::reviewcoach::stripHeader $line] }
            lappend lines $line
        }
        set out [join $lines "\n"]
    } elseif {$noReport ne $out} {
        # An exported game has lost the colours: only the report tells that the
        # coach's lines can be there.
        set out [::reviewcoach::stripHeader $noReport]
    }
    return [::commentcolors::stripEmpty [::reviewcoach::strip $out]]
}

# Mark the variation the cursor is on as the engine's. The comment is plain
# text, not a review span: it says where the line came from, and a variation the
# reader adds later has no such comment.
#
# `eval_cp` is the line's score in White's view, or "". It goes beside the name
# as the same [%eval] the played move carries, so the reader sees how much
# better the alternative was. A new score replaces the [%eval] already on the
# move, and nothing else: a verdict label a variation review wrote here stays,
# so the next one can still tell its marks for the review's own. Its [%eval] is
# replaced too, on purpose - it is the score of the same position (the move's
# own), and two would leave ::seed::score reading the older one.
proc ::review::markVariation {engine {eval_cp ""}} {
    set old [sc_pos getComment]
    set new $old
    if {$eval_cp ne ""} {
        set new [string trim [regsub -all {[ \t]*\[%eval\s+[^\]]*\]} $new ""]]
    }
    if {$engine ne "" && [string first $engine $new] < 0} {
        set new [string trim "$new $engine"]
    }
    if {$eval_cp ne ""} {
        set new [string trim "$new \[%eval [::seed::label $eval_cp]\]"]
    }
    if {$new ne $old} { sc_pos setComment $new }
}

# A line's score, from the mover's view, as White's: the cursor stands on the
# position the variations branch from, so the side to move is the mover.
proc ::review::lineEval {cp} {
    if {$cp eq ""} { return "" }
    set side ""
    catch { set side [sc_pos side] }
    return [expr {$side eq "black" ? -$cp : $cp}]
}

# A second review meets a variation it already wrote: the first move is the
# same, so the line is not inserted again, but its score is the new search's.
# Only a variation the review wrote - one carrying the engine's name or an
# [%eval] - is touched; a reader's own line that happens to start with the same
# move keeps its comment. The cursor is on the branch point and goes back there.
proc ::review::refreshVariation {n engine eval_cp} {
    if {$eval_cp eq ""} { return }
    if {[catch { sc_var enter $n }]} { return }
    # The callers swallow a failed refresh and go on to insert the next line,
    # so the cursor leaves the variation whatever happens inside it.
    try {
        set old [sc_pos getComment]
        if {($engine ne "" && [string first $engine $old] >= 0) ||
                [string first "\[%eval" $old] >= 0} {
            markVariation $engine $eval_cp
        }
    } finally {
        sc_var exit
    }
}

# What a whole-game review records: the engine, the limits the pass actually ran
# with, and the provider/model when the coach was asked to write prose and a
# provider is configured. The tag says what was used, not what answered.
#
# The limits are part of the record because they are what makes a second run
# comparable: the same engine at a different depth has not measured the same
# game, and a run that wants to lean on the evaluations already in the game has
# to be able to tell the two apart. A pass with no time ceiling records none:
# "no cap" is not a cap of zero, and the parenthesis is left out entirely rather
# than written empty.
#
#   Stockfish 16 (depth 22 · movetime 5000 ms)
#   Stockfish 16 (depth 22)
#   Stockfish 16; Google Gemini gemini-3.6-flash
#
# ` · ` separates the parts, not `,`: an Annotator value is a comma-separated
# list of annotators, so a comma inside one record would cut it in two.
proc ::review::annotatorRecord {engine {coach 0} {limits ""}} {
    set tag $engine
    set depth ""
    set movetime ""
    catch { set depth [dict get $limits depth] }
    catch { set movetime [dict get $limits movetime] }
    set parts {}
    if {[string is integer -strict $depth] && $depth > 0} {
        lappend parts "depth $depth"
    }
    if {[string is integer -strict $movetime] && $movetime > 0} {
        lappend parts "movetime $movetime ms"
    }
    if {[llength $parts]} {
        append tag " ([join $parts { · }])"
    }
    if {$coach && [llength [info commands ::auto_comment::activeModelLabel]]} {
        set model ""
        catch { set model [::auto_comment::activeModelLabel] }
        if {$model ne ""} { append tag "; $model" }
    }
    return $tag
}

# The engine a record is about: the text before the model separator and before
# the limits parenthesis. Two records of one engine at different depths are the
# same annotator, so the tag replaces its entry instead of growing a second one -
# a game reviewed at depth 18 and then at depth 22 must not claim two annotators.
proc ::review::annotatorName {text} {
    set name [string trim [lindex [split $text ";"] 0]]
    # Only the record's own limits suffix comes off - "(depth 22)", "(depth 22 ·
    # movetime 5000 ms)" - because a preset may carry parentheses of its own:
    # "Stockfish 16 (NNUE)" cut at the first " (" collapsed two presets into one
    # annotator, and the second review replaced the first one's entry.
    regsub {\s*\((depth\s+\d+(\s*·\s*movetime\s+\d+\s*ms)?|movetime\s+\d+\s*ms)\)$} $name "" name
    return [string trim $name]
}

# Append to the game's Annotator tag, keeping whatever is there. Unlike the
# classic annotator's helper this does not append the same text twice: a second
# Game Review of the same game with the same engine must not grow the tag.
proc ::review::appendAnnotator {text} {
    if {$text eq ""} { return 0 }
    # PGN writes an extra tag as Name "value"; a quote inside the value would
    # close the header string and leave the tag unreadable. A name is not
    # prose, so a straight apostrophe is a safe replacement.
    set text [string map {"\"" "'"} $text]
    if {[catch { set extra [sc_game tags get "Extra"] }]} { return 0 }
    # The engine is the part before the model separator and before the limits:
    # replacing the entry for the same engine rather than appending keeps a
    # review that toggles coach prose - or is re-run at another depth - from
    # writing the engine twice.
    set engine [::review::annotatorName $text]
    set nExtra {}
    set seen 0
    set other ""
    foreach line $extra {
        if {$seen == 1} {
            set entries {}
            set replaced 0
            foreach entry [split $line ","] {
                set entry [string trim $entry]
                if {$entry eq ""} { continue }
                set entryEngine [::review::annotatorName $entry]
                if {$entryEngine eq $engine} {
                    lappend entries $text
                    set replaced 1
                } else {
                    lappend entries $entry
                }
            }
            if {!$replaced} { lappend entries $text }
            # A two-element Tcl list survives a quote or a brace in either
            # value; building the quoted line by hand did not, and the tag
            # setter silently drops an entry that is not a pair.
            lappend nExtra [list Annotator [join $entries ", "]]
            set seen 2
        } elseif {$other ne ""} {
            lappend nExtra [list $other $line]
            set other ""
        } elseif {[string match "Annotator" $line]} {
            set seen 1
        } else {
            set other $line
        }
    }
    if {$seen == 0} {
        lappend nExtra [list Annotator $text]
    }
    if {[catch { sc_game tags set -extra $nExtra }]} { return 0 }
    return 1
}

# Add `new` to a comment unless it is already there, so a second run does not
# stack labels.
proc ::review::mergeComment {existing new} {
    set existing [string trim $existing]
    if {$new eq ""} { return $existing }
    if {[string first $new $existing] >= 0} { return $existing }
    return [string trim "$existing $new"]
}

# Write one move's comment and its variations into the game. `ply` is the move
# number in the main line (1-based), `lines` are the engine's lines for the
# position before it, best first, in centipawns from the mover's view. The line
# the played move owns is not inserted as a variation of itself; the others are.
#
# Nothing else in the game is touched: the move's own comment is merged, the
# variations branch from the position before it, and the game is left where it
# was found. Returns "" or the reason nothing was written.
# The writeMove signature: `base` is the ladder's own grade before refine, used
# only by the missed-chance fallback word (::review::labelChain).
proc ::review::writeMove {ply label eval_cp lines {engine ""} {base ""}} {
    # No `return` inside the catch body: Tcl turns it into TCL_RETURN, the catch
    # reports a failure and the handler would undo a write that succeeded.
    set out ""
    # The restore result: 1 exact, 0 left on the base ply (known), -1 unknown.
    # The refusal path and the write path both restore the cursor; only -1 needs
    # the start of the line as a position that is always valid.
    set restore 1
    if {[catch {
        set cursor [cursorSave]
        sc_move ply $ply
        if {[sc_pos location] != $ply} {
            set out "ply $ply is not in this game"
            set restore [cursorRestore $cursor]
        } else {
            # Which line is the game's own move, so it is not inserted as a
            # variation of itself. "" when the move cannot be read - a null move
            # has no token in the map at all: selectLines then keeps the best
            # line rather than dropping it on a guess.
            set played ""
            catch {
                set played [playedMove [mainLineMap [sc_game UCI_mainLine]] $ply]
            }
            set want [::commentcolors::wrapReview [commentText $label $eval_cp $base]]
            sc_pos setComment [mergeComment \
                [stripReviewTokens [sc_pos getComment]] $want]
            # The variations already at the position BEFORE the move, by their
            # first move: a second review must not duplicate one, and var_lines
            # > 1 must still add each distinct line. sc_var list reads the first
            # move of every variation and leaves the cursor where it found it.
            sc_move ply $ply
            sc_move back
            set existing {}
            catch { set existing [sc_var list UCI] }
            foreach scored [selectScoredLines $lines $played] {
                lassign $scored cp pv
                set first [lindex $pv 0]
                if {$first eq ""} { continue }
                sc_move ply $ply
                sc_move back
                set eval_line [lineEval $cp]
                set same [lsearch -all -exact $existing $first]
                if {[llength $same]} {
                    foreach n $same {
                        catch { refreshVariation $n $engine $eval_line }
                    }
                    continue
                }
                # A variation the game refuses part-way is not a variation: the
                # engine's line is inserted whole or dropped whole, and a
                # half-written one is deleted rather than left behind. The
                # refusal is reported, so the caller does not count a partial
                # line as written.
                set bad ""
                set firstMove 1
                if {[catch {
                    sc_var create
                    foreach uci $pv {
                        if {[::ucifmt::sc_move_add $uci]} {
                            set bad "the variation move $uci was rejected"
                            break
                        }
                        # The engine's name belongs to the variation it opened,
                        # not to the played move: a later variation of the
                        # reader's own carries no such comment.
                        if {$firstMove} {
                            ::review::markVariation $engine $eval_line
                            set firstMove 0
                        }
                    }
                    if {$bad eq ""} {
                        sc_var exit
                    } else {
                        catch { sc_var delete }
                    }
                } err]} {
                    catch { sc_var delete }
                    catch { sc_var exit }
                    if {$bad eq ""} {
                        set bad "the variation could not be inserted: $err"
                    }
                }
                if {$bad ne ""} {
                    lappend out $bad
                } else {
                    lappend existing $first
                }
            }
            set restore [cursorRestore $cursor]
        }
    } err]} {
        set out $err
        set restore -1
    }
    # A restore that fell back to the base ply did not fail the write, and that
    # base is a known position: leave it. Only when the cursor could not be
    # placed at all does the start of the line become the safe choice.
    if {$restore < 0} { catch { sc_move ply 0 } }
    return $out
}

# ── the node writer ─────────────────────────────────────────────────────────
#
# ::review::writeMove writes the move at a main-line ply: it finds that ply with
# `sc_move ply`, which walks the game's own line and leaves every variation. A
# line map is a different address space - its indexes are line-local, and the
# same index is a different move on every line through the position. writeNode is
# writeMove addressed by index, standing on the node with ::review::visitLine,
# and it writes the same three things: the comment, the alternatives branching
# from the position before the move, and the marks that go beside them.
#
# The move played at the index is the map's own `uci`. Asking the game for it -
# `playedMove [mainLineMap [sc_game UCI_mainLine]] $index` - is the hazard this
# writer exists to close: at the same index the main line plays something else,
# and the played move's own line would then be inserted as an alternative.

# Write one node of a line map.
#
#   map      a ::review::currentLineMap dict
#   index    the line-local index of the move to write (1..plies)
#   label    the ladder's label for the move
#   eval_cp  the position's score in centipawns, from the mover's view, or ""
#   lines    the engine's lines for the position BEFORE the move, as writeMove
#            takes them, best first
#   engine   the engine's name for the alternatives' own comment
#
# `base` and `marks` are the verdict's ladder grade and the {nag assess} set the
# writer planned (::review::markSet decides when `marks` is empty); nothing is
# cleared here and nothing is decided here that belongs to the caller - whether
# a variation is wanted at all is ::review::variationWanted's.
#
# The cursor is left where it was found on every path, refusals included, and the
# game is never pushed or copied. Returns "" or the reasons nothing, or not
# everything, was written - a refused alternative is a reason, not a failure of
# the verdict, exactly as writeMove reports it.
proc ::review::writeNode {map index label eval_cp lines {engine ""} {base ""} {marks ""}} {
    variable nodeReasons
    set nodeReasons {}
    set out ""
    if {![string is integer -strict $index] || $index < 1} {
        return "index $index is not a move on this line"
    }
    set node ""
    catch { set node [dict get [dict get $map nodes] $index] }
    if {$node eq ""} {
        return "index $index is not on this line"
    }
    # The move the game played here, as the map records it.
    set played ""
    catch { set played [dict get $node uci] }
    # 1. The node: the verdict comment and the marks that go beside it. Each
    # phase below stands on the board through visitLine, which saves the cursor
    # once, walks, and restores it: this proc takes no save of its own, because
    # cursorSave leaves the board on the base ply and a save taken here would be
    # the wrong position for the walk to put back.
    #
    # Whether the diagram takes the move-before's last mark is decided here,
    # before phase 1 writes the assessment: the marks are phase 1's (this node)
    # and phase 2's (the move before), so the reservation has to be settled
    # before phase 1 writes anything. `diagram` is read once and phase 2 reuses
    # it.
    set diagram 0
    catch { set diagram [::review::get diagram] }
    set reserve 0
    if {$diagram && $index >= 2 &&
            ($label eq "mistake" || $label eq "blunder")} {
        set room [roomAt $map $index]
        set reserve [diagramTakesLastSlot $label $diagram \
            [dict get $room free] [dict get $room diagram]]
    }
    set r {}
    set exact 1
    if {[catch {
        set r [visitLine $map [list $index] \
            [list ::review::writeNodeVerdict $label $eval_cp $reserve $base $marks]]
    } err]} {
        lappend out "index $index: $err"
        set exact 0
    } elseif {![dict exists $r restored] || [dict get $r restored] != 1} {
        lappend out "index $index is not on this line"
        set exact 0
    }
    # 2. The diagram on the move before, where the mistake was played. 0 is also
    # what setDiagramAt answers for a diagram that is already there, so its
    # answer cannot tell a refusal from a mark that was ours already: it is not
    # read as one.
    if {$exact && $diagram && $index >= 2 &&
            ($label eq "mistake" || $label eq "blunder")} {
        catch { setDiagramAt $map $index 1 }
        # A move before the verdict that is down to its last mark refuses the
        # diagram, and a missing D nobody is told about is the defect this
        # ordering exists to prevent.
        if {[set ::review::atRefused]} {
            lappend nodeReasons "index $index: no room for the diagram mark"
        }
    }
    # 3. The alternatives, from the position before the move. Last, because an
    # insertion renumbers the siblings at that branch point and every walk to the
    # node above has already been made.
    if {$exact && [llength $lines]} {
        if {[writeNodeAlternatives $map $index $engine $lines $played] != 1} {
            lappend nodeReasons "index $index: the alternatives could not be written"
        }
    }
    foreach why $nodeReasons { lappend out $why }
    # Nothing else puts the board back: the walks do it themselves, and a walk
    # that stopped because the line is not what the map described leaves it on
    # the base ply - a known position, which is the same fallback ::review::cursorRestore
    # takes when the line it recorded is gone.
    return $out
}

# The body writeNode's first walk runs with the cursor on the node: the comment
# the main-line writer writes, then the marks the driver keeps beside it. A
# refusal is a reason in ::review::nodeReasons, never an exception - an
# exception aborts the walk.
#
# `reserve` says the diagram has the move-before's last mark (::review::roomAt
# and ::review::diagramTakesLastSlot decided it): the assessment then stays off
# this node, and the reason says so in the driver's own words so a reader sees a
# choice rather than a full move.
proc ::review::writeNodeVerdict {label eval_cp reserve base marks node} {
    variable nodeReasons
    # stripReviewTokens is the review's own strip: it takes our label, in the
    # language it was written in, and the [%eval] beside it, and keeps the
    # reader's prose - a [Coach] line among it. ::reviewcoach::strip is the
    # coach's own strip and would take that line with ours, so it is not used
    # here.
    sc_pos setComment [mergeComment \
        [stripReviewTokens [sc_pos getComment]] \
        [::commentcolors::wrapReview [commentText $label $eval_cp $base]]]
    set i [dict get $node index]
    # The marks the verdict promises, in ::review::applyMarks' one order: the
    # move mark (replaced in place when replace_marks is on, left alone when it
    # is off), the assessment, and the reason when the diagram has taken the
    # last slot the move before can give. A refusal is a reason here, never an
    # exception: an exception aborts the walk.
    #
    # The diagram's own placement is phase 2's, not this one: it is addressed by
    # the line map (::review::setDiagramAt) and only after the walk above has
    # landed exactly where the map says. `reserve` says the reservation was made
    # for it, which is what keeps the assessment off this node.
    foreach why [applyMarks $label $eval_cp 0 \
        -where "index $i" -reserve $reserve -marks $marks] {
        lappend nodeReasons $why
    }
    return
}

# The alternatives for the node at `index`, from the position before it. Returns
# the walk's own report, as visitLine does: 1 the cursor is back exactly, 0 the
# line is not what the map described, -1 the cursor could not be read.
proc ::review::writeNodeAlternatives {map index engine lines played} {
    variable nodeReasons
    if {$index >= 2} {
        set r {}
        if {[catch {
            set r [visitLine $map [list [expr {$index - 1}]] \
                [list ::review::writeNodeBranch $index $engine $lines $played]]
        } err]} {
            lappend nodeReasons \
                "index $index: the alternatives could not be inserted: $err"
            return -1
        }
        if {[dict exists $r restored]} { return [dict get $r restored] }
        return -1
    }
    # index 1: the position before the first move is the start of the line. The
    # map records it as node 0, but visitLine's walk begins at the first move and
    # never visits it - `sc_move ply 0` is where that walk starts, and it is the
    # same position however deep the line's branch is.
    set cursor ""
    if {[catch { set cursor [cursorSave] }]} { return -1 }
    set exact 1
    if {[catch {
        sc_move ply 0
        # The start position is node 0's own identity: a game whose start board
        # was replaced must not receive the old line's alternatives.
        set wantFen ""
        catch { set wantFen [dict get [dict get $map nodes] 0 fen] }
        set liveFen ""
        catch { set liveFen [sc_pos fen] }
        if {$wantFen eq "" || $liveFen eq $wantFen} {
            writeNodeBranch $index $engine $lines $played \
                [dict create index 0 ply 0 route {}]
        } else {
            set exact 0
        }
    } err]} {
        lappend nodeReasons "index 1: the alternatives could not be inserted: $err"
        set exact 0
    }
    if {[cursorRestore $cursor] != 1} { set exact 0 }
    return $exact
}

# The body the alternatives walk runs with the cursor on the position the
# variations branch from: the move at `index` has been played, so this is the
# position before it and `sc_var create` adds a sibling of the line the reader is
# on rather than a variation of the move itself.
proc ::review::writeNodeBranch {index engine lines played node} {
    variable nodeReasons
    # The variations already here, by their first move: a second review must not
    # duplicate one, and var_lines > 1 must still add each distinct line. The list
    # is read once, before the first create, and each line this write adds is
    # appended to it, so a line is never inserted twice by one write. The engine's
    # lines never share a first move - MultiPV ranks distinct root moves - so a
    # first move names at most one of them; the variations it matches are every
    # one already here that starts with it, and refreshVariation leaves the
    # reader's alone.
    set existing {}
    catch { set existing [sc_var list UCI] }
    foreach scored [selectScoredLines $lines $played] {
        lassign $scored cp pv
        set first [lindex $pv 0]
        if {$first eq ""} { continue }
        set eval_line [lineEval $cp]
        set same [lsearch -all -exact $existing $first]
        if {[llength $same]} {
            foreach n $same { catch { refreshVariation $n $engine $eval_line } }
            continue
        }
        # A variation the game refuses part-way is not a variation: the engine's
        # line is inserted whole or dropped whole, and a half-written one is
        # deleted rather than left behind.
        set bad ""
        set firstMove 1
        if {[catch {
            sc_var create
            foreach uci $pv {
                if {[::ucifmt::sc_move_add $uci]} {
                    set bad "the variation move $uci was rejected"
                    break
                }
                # The engine's name belongs to the variation it opened, not to
                # the line beside it.
                if {$firstMove} {
                    markVariation $engine $eval_line
                    set firstMove 0
                }
            }
            if {$bad eq ""} {
                sc_var exit
            } else {
                catch { sc_var delete }
            }
        } err]} {
            catch { sc_var delete }
            catch { sc_var exit }
            if {$bad eq ""} { set bad "the variation could not be inserted: $err" }
        }
        if {$bad ne ""} {
            lappend nodeReasons "index $index: $bad"
            # A body that lost the board cannot write the next line: another
            # create here would branch from the wrong position.
            set here ""
            catch { set here [sc_pos location] }
            if {$here ne "" && [dict exists $node ply] &&
                    $here != [dict get $node ply]} {
                return
            }
            continue
        }
        lappend existing $first
    }
    return
}

# Whether a verdict should carry a variation at all. A variation is the move
# that should have been played, so it belongs where the label says one existed:
# a mistake, a blunder, or a missed win. Best, excellent and good moves have no
# better move to show, and the next-best line at one of those would be noise;
# an inaccuracy is deliberately left out too, because the gain is small and the
# variations would outnumber the interesting ones.
proc ::review::variationWanted {label} {
    return [expr {[lsearch -exact {mistake blunder miss} $label] >= 0}]
}

# Which of the engine's lines become variations.
#
# `lines` is a list of {cp pv}, best first, in centipawns from the mover's point
# of view - the same figure the label ladder uses. `played` is the move the game
# actually played, in UCI, and the one line it owns is never a variation: the
# engine's best line is the played move's own line when that move was best, and
# on a blunder it is the strongest alternative and belongs in the game. A
# `played` of "" means the caller cannot say which move was played, and then
# nothing is dropped - the best line is kept rather than discarded on a guess.
#
# var_cp is a noise filter: a line that is further behind the best line than
# var_cp centipawns is not worth inserting. The comparison is strict, so a
# threshold of 50 excludes a line exactly 50cp worse - "3.0 or more" in the
# worked example. var_cp 0 means no filter at all.
proc ::review::selectLines {lines {played ""}} {
    set out {}
    foreach line [selectScoredLines $lines $played] { lappend out [lindex $line 1] }
    return $out
}

# selectLines with each line's score kept: {cp pv} pairs, best first, the cp in
# the mover's view as `lines` gave it. The writers need the score to put it on
# the variation.
proc ::review::selectScoredLines {lines {played ""}} {
    set s [all]
    set want [dict get $s var_lines]
    set limit [dict get $s var_cp]
    if {$want < 1 || ![llength $lines]} { return {} }
    # Drop the played move's own line wherever it ranks: the best line is an
    # alternative worth inserting whenever the game played something else, and
    # when the game move is a lower MultiPV root its line is not an alternative
    # to itself either.
    set candidates {}
    foreach line $lines {
        if {$played ne "" && [string equal [lindex [lindex $line] 1 0] $played]} {
            continue
        }
        lappend candidates $line
    }
    set best [lindex [lindex $lines 0] 0]
    set out {}
    foreach line $candidates {
        if {[llength $out] >= $want} { break }
        lassign $line cp pv
        if {![llength $pv]} { continue }
        # An alternative that is ahead of the "best" line means the caller
        # mis-ordered the lines; it is not a reason to insert a variation.
        if {$cp > $best} { continue }
        if {$limit > 0 && ($best - $cp) >= $limit} { continue }
        lappend out [list $cp $pv]
    }
    return $out
}


# Every setting is a saved option. options.store keeps a value the options file
# already carried and writes the default for one that is new; the array element
# is the variable options.write saves, like ::showEvalBar($w) in main.tcl.
if {[llength [info commands options.store]]} {
    foreach key [dict keys [::review::defaults]] {
        options.store ::reviewopt($key) [dict get [::review::defaults] $key]
    }
}
