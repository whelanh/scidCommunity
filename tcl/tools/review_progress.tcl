# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_progress.tcl -- what a review progress board shows, without Tk.
#
# A review runs on its own engine connection and never touches the board: the
# reader can walk the game, open another one, or do nothing at all while it
# works. The progress board is the window onto that work, and it is fed a
# position as a FEN and nothing else. It has no game, no cursor and no clock, so
# it cannot move the user's board and cannot fight it for control - which is the
# whole point of it existing rather than the review drawing on the main board.
#
# Everything a widget would otherwise have to decide is here, where tclsh can
# reach it: the FEN-to-board-string feed, the header each source composes, and
# the job the window draws from. tcl/tools/review_progress_ui.tcl keeps the
# widgets and reads nothing but the job.

namespace eval ::reviewprogress {
    # The run the board is showing, or "" when nothing is running. One board,
    # one run: a second run started while the first is in flight takes the
    # board, because it is decoration over a run and the newest run is the one
    # the reader asked for.
    variable job ""
    variable seq 0
    # The window's draw hook, as {*}$painter <job>. Empty in tclsh, which is
    # what makes this file sourceable without Tk.
    variable painter ""
}

# The position the board draws, as ::board::update wants it: 64 characters,
# index 0 = a1, upper case white, lower case black, "." for an empty square.
#
# A FEN the parser refuses answers "": a stray frame of the wrong position is
# worse than a stale one, and the run keeps its last good board.
proc ::reviewprogress::positionToBoard {fen} {
    if {[string trim $fen] eq ""} { return "" }
    if {[catch { set pos [::chessboard::fromFen $fen] }]} { return "" }
    set out ""
    foreach square [dict get $pos board] {
        if {$square eq ""} { append out "." } else { append out $square }
    }
    if {[string length $out] != 64} { return "" }
    return $out
}

# The FEN a driver spec searches FROM: everything after `fen` up to `moves`, or
# the whole string when it is a bare FEN. `position startpos` has no FEN and
# answers "".
#
# This exists because the FEN is a multi-word field: `lindex ... 3` reads the
# side to move, not the FEN, and a job whose `fen` field is not a FEN is a trap
# for the next reader of the job dict.
proc ::reviewprogress::specFen {spec} {
    set words [regexp -all -inline {\S+} [string trim $spec]]
    set at [lsearch -exact $words fen]
    # A bare FEN is the whole spec: no `fen` keyword to find, and treating it as
    # "no fen" would empty the field for exactly the callers that pass one.
    # `position startpos ...` really has no FEN, and answers "".
    if {$at < 0} {
        if {[lindex $words 0] eq "position"} { return "" }
        return [string trim $spec]
    }
    set rest [lrange $words [expr {$at + 1}] end]
    set m [lsearch -exact $rest moves]
    if {$m >= 0} { set rest [lrange $rest 0 [expr {$m - 1}]] }
    return [join $rest " "]
}

# A position a pass searches, as ::reviewdriver hands it to the engine:
# "position fen <fen> moves <m1> <m2> ...", or a bare FEN. The FEN alone is the
# position before the moves, so the moves are replayed on the pure board rather
# than on the game: the board the reader is looking at is not this pass's.
proc ::reviewprogress::specToBoard {spec} {
    set spec [string trim $spec]
    if {$spec eq ""} { return "" }
    set words [regexp -all -inline {\S+} $spec]
    set fen ""
    set moves {}
    set at [lsearch -exact $words fen]
    if {$at >= 0} {
        set rest [lrange $words [expr {$at + 1}] end]
        set m [lsearch -exact $rest moves]
        if {$m >= 0} {
            set fen [join [lrange $rest 0 [expr {$m - 1}]] " "]
            set moves [lrange $rest [expr {$m + 1}] end]
        } else {
            set fen [join $rest " "]
        }
    } elseif {[lindex $words 0] eq "position" && [lindex $words 1] eq "startpos"} {
        # A standard game's map carries "position startpos moves ..." rather
        # than a FEN. It is a position like any other: start from the standard
        # array and replay the moves. Without this the board string was empty,
        # ::reviewprogress::setSpec returned before recording its counts, and a
        # live review left the pane on its header with a still board and bar.
        set fen {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1}
        set m [lsearch -exact $words moves]
        if {$m >= 0} { set moves [lrange $words [expr {$m + 1}] end] }
    } else {
        set fen $spec
    }
    set board [::reviewprogress::positionToBoard $fen]
    if {$board eq "" || ![llength $moves]} { return $board }
    # A move list the pure board cannot play is not a position: keep the FEN's,
    # which is still the position the search started from.
    if {[catch {
        set pos [::chessboard::fromFen $fen]
        foreach uci $moves { set pos [::chessboard::makeMove $pos $uci] }
        set out ""
        foreach square [dict get $pos board] {
            if {$square eq ""} { append out "." } else { append out $square }
        }
        if {[string length $out] == 64} { set board $out }
    }]} { return $board }
    return $board
}

# The source, as a reader names it. The tokens are the runs, not the windows:
# two windows can run the same Game Review, and the header says which run.
proc ::reviewprogress::sourceLabel {source} {
    switch -- $source {
        review      { return [tr ReviewGameButton] }
        movecomment { return [tr ReviewMoveButton] }
        annotate    { return [tr Annotate] }
        rapid       { return [tr ReviewProgressRapid] }
        finish      { return [tr FinishGame] }
        default     { return $source }
    }
}

# Where the run came from, as {kind index}: the engine window that asked. The
# pane origin the classic Finish Game and the annotate pass used went with the
# Analysis window (#437 §5). Composed here rather than at draw time, because the
# window may have been closed by the time the board repaints.
proc ::reviewprogress::originText {spec} {
    if {![llength $spec]} { return "" }
    lassign $spec kind n
    switch -- $kind {
        enginewin    { return [format [tr ReviewProgressEngineWindow] $n] }
        default      { return [lindex $spec 0] }
    }
}

# The header, composed once where the run starts and carried in the job as a
# field. A lookup at draw time could name the engine of a window the user has
# since pointed elsewhere - the one thing a header must never do.
#
#   <source> — <engine> (<origin>) · game <n> of <total>
#
# Every part after the source is optional: a run whose preset was deleted keeps
# its name if it had one and shows only what it knows if it did not.
proc ::reviewprogress::header {fields} {
    set source ""
    catch { set source [dict get $fields source] }
    set out [::reviewprogress::sourceLabel $source]
    set engine ""
    catch { set engine [dict get $fields engine] }
    if {$engine ne ""} { append out " \u2014 $engine" }
    set origin ""
    catch { set origin [dict get $fields origin] }
    if {[llength $origin]} { set origin [::reviewprogress::originText $origin] }
    if {$origin ne ""} { append out " ($origin)" }
    set game ""
    set total ""
    catch { set game [dict get $fields game] }
    catch { set total [dict get $fields total] }
    if {$game ne "" && $total ne ""} {
        append out " \u00b7 " [format [tr ReviewProgressGameOf] $game $total]
    }
    return $out
}

# The window's draw hook. Empty in tclsh: a run with no window open still
# records its job, and the window picks it up when it is opened.
proc ::reviewprogress::setPainter {cmd} {
    variable painter
    set painter $cmd
    return
}

proc ::reviewprogress::paint {} {
    variable job
    variable painter
    if {$painter eq ""} { return }
    # An empty job is painted too: the window has to hear that a run ended and
    # fall back to saying so, rather than freezing on the last position.
    # A painter that raises must not take the run down with it: the board is
    # decoration over a job, not a party to it.
    catch { {*}$painter $job }
    return
}

# A run has started. `fields` are the header's fields (source, engine, origin,
# and for a batch run game and total); the token is what the run publishes
# against, so a late reply from a run that has already ended is ignored.
proc ::reviewprogress::begin {fields} {
    variable job
    variable seq
    incr seq
    set token "progress$seq"
    set game ""
    set total ""
    catch { set game [dict get $fields game] }
    catch { set total [dict get $fields total] }
    # The run's own stop, for the pane's Cancel. It is a field like the header:
    # the pane serves every run, and only the owner of a run may stop it.
    set cancel ""
    catch { set cancel [dict get $fields cancel] }
    set job [dict create token $token \
        header [::reviewprogress::header $fields] \
        source [expr {[dict exists $fields source] ? [dict get $fields source] : ""}] \
        fields $fields cancel $cancel \
        board "" fen "" ply "" done "" total "" game $game totalGames $total \
        coachDone "" coachTotal "" coachText "" coachThink "" coachLive 0 \
        lines {} lineFen ""]
    ::reviewprogress::paint
    return $token
}

# The coach's queue, after the search. Its counts are a second measure rather
# than a replacement: the search bar is full by then, and the prose bar says how
# much of the model work is left. A late reply for a run the pane has moved on
# from is ignored, like every other feed. The counts also close the view of the
# answer that just landed: what arrives next is another question's.
proc ::reviewprogress::setProse {token done total} {
    variable job
    if {![dict size $job] || [dict get $job token] ne $token} { return 0 }
    if {![string is integer -strict $done] || ![string is integer -strict $total]} {
        return 0
    }
    if {$total < 1} { return 0 }
    dict set job coachDone $done
    dict set job coachTotal $total
    dict set job coachText ""
    dict set job coachThink ""
    dict set job coachLive 0
    ::reviewprogress::paint
    return 1
}

# ::reviewprogress::setProseText
#   What a coach request is showing so far: the answer it has written (text) and
#   the model's own thinking (thinking). Either may be "" - a fresh request, or
#   the transport's failure call, which takes a half answer off the view - and
#   the view is live either way, the pane showing its placeholder until the first
#   piece arrives. The next question's counts, or the end of the run, take the
#   view away. The token is checked like the counts: a chunk from a run the pane
#   has left is dropped.
proc ::reviewprogress::setProseText {token text {thinking ""}} {
    variable job
    if {![dict size $job] || [dict get $job token] ne $token} { return 0 }
    dict set job coachText $text
    dict set job coachThink $thinking
    dict set job coachLive 1
    ::reviewprogress::paint
    return 1
}

proc ::reviewprogress::job {} {
    variable job
    return $job
}

# The header is a field, but a batch's game number is part of it and the game
# changes. Recomposing it from the fields the run began with keeps the promise
# the design makes: the header never looks anything up at draw time, so a
# covered window redrawn later still names the engine and pane the run started
# with, while the number follows the game in flight.
proc ::reviewprogress::rehead {job} {
    if {![dict exists $job fields]} { return $job }
    set fields [dict get $job fields]
    dict set fields game [dict get $job game]
    dict set fields total [dict get $job total]
    dict set job fields $fields
    dict set job header [::reviewprogress::header $fields]
    return $job
}

# The position the run is searching now. `done`/`total` are the run's search
# counts when it has them; a batch run also passes the game it is on, so the
# header's game number moves with the run rather than at the next begin.
#
# Returns 1 when the board changed, 0 when the position was refused or the
# token is not the run the board is showing.
proc ::reviewprogress::setPosition {token fen {done ""} {total ""} {game ""}} {
    variable job
    if {![dict size $job] || [dict get $job token] ne $token} { return 0 }
    set board [::reviewprogress::positionToBoard $fen]
    if {$board eq ""} { return 0 }
    dict set job fen $fen
    dict set job board $board
    # A position is a new position: what was considered there is not this
    # position's lines, and the lines carry their own FEN for numbering.
    dict set job lineFen $fen
    dict set job lines {}
    if {$done ne ""} { dict set job done $done }
    if {$total ne ""} { dict set job total $total }
    if {$game ne ""} { dict set job game $game }
    set job [::reviewprogress::rehead $job]
    ::reviewprogress::paint
    return 1
}

# The position a pass is searching, from the spec the driver queued. Same
# contract as setPosition, with the moves in the spec replayed on the pure
# board so the board shows where the search actually is.
proc ::reviewprogress::setSpec {token spec {done ""} {total ""} {game ""}} {
    variable job
    if {![dict size $job] || [dict get $job token] ne $token} { return 0 }
    set board [::reviewprogress::specToBoard $spec]
    if {$board eq ""} { return 0 }
    dict set job fen [::reviewprogress::specFen $spec]
    dict set job board $board
    catch { dict set job spec $spec }
    # The lines stay where they are until this position reports its own, and so
    # does the fen they are numbered from: setLines moves both together. Clearing
    # them here blanked the pane at every ply, which is the blink a reader
    # watching the lines sees, and the engine window - the display this one is
    # meant to match - does not do it.
    if {$done ne ""} { dict set job done $done }
    if {$total ne ""} { dict set job total $total }
    if {$game ne ""} { dict set job game $game }
    set job [::reviewprogress::rehead $job]
    ::reviewprogress::paint
    return 1
}

# ---- the lines the search is considering -----------------------------------
#
# A search answers one MultiPV set per ply, and the pane shows the set that
# belongs to the position on its board: the lines the engine has on the table
# now, not the ones it had a ply ago. An entry is
# {multipv depth score score_type pv} in MultiPV order - the shape
# ::reviewdriver::lineEntries takes from the running pass - so what is drawn is
# the line the review will judge the move by, not a second reading of the
# engine's output.
#
# The lines travel with the spec they were searched from. A line drawn under
# another position's board is worse than no line at all, and publishing the two
# together is what makes that impossible.

# The position a spec describes, on the pure board: "" when the spec names no
# position or its moves cannot be played.
proc ::reviewprogress::specPosition {spec} {
    set spec [string trim $spec]
    if {$spec eq ""} { return "" }
    set words [regexp -all -inline {\S+} $spec]
    set fen ""
    set moves {}
    set at [lsearch -exact $words fen]
    if {$at >= 0} {
        set rest [lrange $words [expr {$at + 1}] end]
        set m [lsearch -exact $rest moves]
        if {$m >= 0} {
            set fen [join [lrange $rest 0 [expr {$m - 1}]] " "]
            set moves [lrange $rest [expr {$m + 1}] end]
        } else {
            set fen [join $rest " "]
        }
    } elseif {[lindex $words 0] eq "position" && [lindex $words 1] eq "startpos"} {
        set fen {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1}
        set m [lsearch -exact $words moves]
        if {$m >= 0} { set moves [lrange $words [expr {$m + 1}] end] }
    } else {
        set fen $spec
    }
    set pos ""
    if {[catch { set pos [::chessboard::fromFen $fen] }]} { return "" }
    foreach uci $moves {
        if {[catch { set pos [::chessboard::makeMove $pos $uci] }]} { return "" }
    }
    return $pos
}

# The FEN of the position a spec searches FROM: the spec's own FEN with its
# moves played. A line starts mid-game, so this is what numbers its moves and
# what sc_pos converts them from - a count from move one would number it wrong.
proc ::reviewprogress::specFenAt {spec} {
    set pos [::reviewprogress::specPosition $spec]
    if {$pos eq ""} { return "" }
    return [::chessboard::toFen $pos]
}

# The lines the engine is considering at the position on the board. `spec` is
# the position they were searched from: when it is not the one the job holds,
# the board follows it, because the lines belong to that position.
#
# An empty list is a position that has not answered yet, not an erasure: the
# pane keeps the lines of the position before it, which is what the engine
# window does while following a game. Blanking the pane at every ply is a display
# that blinks at the reader and says nothing a new board does not already say;
# the lines are replaced whole when the new position reports its own.
proc ::reviewprogress::setLines {token spec entries} {
    variable job
    if {![dict size $job] || [dict get $job token] ne $token} { return 0 }
    set held ""
    catch { set held [dict get $job spec] }
    set moved 0
    if {$spec ne "" && $spec ne $held} {
        set board [::reviewprogress::specToBoard $spec]
        if {$board ne ""} {
            dict set job spec $spec
            dict set job fen [::reviewprogress::specFen $spec]
            dict set job board $board
            set moved 1
        }
    }
    if {[llength $entries]} {
        # The numbering is the position's the lines were searched from, kept
        # beside them: the next ply's fen is already on the job, and a line
        # renumbered from the wrong position is a claim the run never made.
        if {$spec ne ""} {
            dict set job lineFen [::reviewprogress::specFenAt $spec]
        }
        dict set job lines $entries
        set moved 1
    }
    if {$moved} { ::reviewprogress::paint }
    return 1
}

# The pane's lines, one entry each: {depth score moves}, in MultiPV order - the
# shape the pane's text widget writes as "depth, score, moves".
#
# The score and the moves are ::pvtext's, which is what the engine window writes
# its own MultiPV lines with, so a line cannot read two ways in two places. The
# numbering is the pane's own: a line here starts mid-game, and a reader has
# nothing else to place its first move by.
proc ::reviewprogress::lineParts {job} {
    set out {}
    set entries {}
    catch { set entries [dict get $job lines] }
    if {![llength $entries]} { return $out }
    set fen ""
    catch { set fen [dict get $job lineFen] }
    # The engine reports a score from the side to move's point of view: after a
    # White move it is Black's view of the position, so a +3 for White arrives as
    # -3. Every other number a review shows - the [%eval] written beside the move,
    # accuracy, the graph - is White's view, so a pane that printed the engine's
    # own sign read as "White is losing" on half the moves.
    set flip 0
    if {[lindex [split [string trim $fen]] 1] eq "b"} { set flip 1 }
    foreach entry $entries {
        # pv is the rest of the entry, not its fifth element: lassign drops what
        # is left over, and a line truncated to its first move is not the line
        # the search is considering.
        set depth [lindex $entry 1]
        set score [lindex $entry 2]
        set scoreType [lindex $entry 3]
        set pv [lrange $entry 4 end]
        if {![llength $pv]} { continue }
        set moves [::reviewprogress::numberedPv $fen [::pvtext::moves $fen $pv]]
        if {$moves eq ""} { continue }
        lappend out [list $depth [::pvtext::score $score $scoreType $flip] $moves]
    }
    return $out
}

# The same lines as text, one string each: "22  +0.24  e4 e5 2.Nf3". The pane
# writes the parts into its own widget; a harness, and the pane's own width
# measurement, want the line as a reader would read it.
proc ::reviewprogress::lineText {job} {
    set out {}
    foreach part [::reviewprogress::lineParts $job] {
        lassign $part depth score moves
        set line ""
        if {$depth ne ""} { append line "$depth  " }
        if {$score ne ""} { append line "$score  " }
        append line $moves
        lappend out [string trim $line]
    }
    return $out
}

# "12.Nf3 d5 13.Nc3": the first move carries the number and the side, because a
# line starts mid-game and a reader has nothing else to place it by. A FEN that
# names no fullmove number leaves the moves unnumbered rather than numbered
# from one.
proc ::reviewprogress::numberedPv {fen sans} {
    if {![llength $sans]} { return "" }
    set words [split [string trim $fen]]
    set side [lindex $words 1]
    set num [lindex $words 5]
    if {$fen eq "" || ![string is integer -strict $num] || $num < 1} {
        return [join $sans " "]
    }
    if {$side ne "b"} { set side w }
    set out {}
    set first 1
    foreach san $sans {
        if {$side eq "w"} {
            lappend out "$num.$san"
            set side b
        } elseif {$first} {
            # Black moves first in this line, so the move number needs the side
            # ("24...d5"). Once White has moved, the number is White's and
            # Black's move follows it unnumbered.
            lappend out "$num...$san"
            incr num
            set side w
        } else {
            lappend out $san
            incr num
            set side w
        }
        set first 0
    }
    return [join $out " "]
}

# ---- how big the board can be ----------------------------------------------
#
# The pane's job is the same at every size: a board big enough to read, and the
# lines the search is considering beside it or under it. Which of the two
# arrangements leaves the bigger board is arithmetic, not a taste - a wide pane
# has height to spend and puts the lines beside the board, a tall one has width
# and puts them under it - so it is decided here, where tclsh can hold it.
#
# Both take the panes's own numbers: the sizes the piece set actually has
# ($::boardSizes, so a board is never stretched off its step), and the space the
# board's frame adds around its canvas (rank and file labels, the headroom a
# tall piece needs).

# The largest piece size whose board fits the space a canvas may fill. 0 when
# not even the smallest one does: the caller keeps what it has.
proc ::reviewprogress::boardFit {availW availH sizes} {
    set best 0
    foreach size $sizes {
        if {![string is integer -strict $size] || $size < 1} { continue }
        if {$size * 8 > $availW || $size * 8 > $availH} { continue }
        if {$size > $best} { set best $size }
    }
    return $best
}

# The arrangement for a stage of w by h, and the board size it allows.
#
#   pad     the gap between the board and the lines, and between them and the
#           stage's edge
#   linesW  the width the lines need beside the board
#   linesH  the height they need under it
#   sizes   the candidate piece sizes
#   extraW  what the board's frame adds to its canvas, horizontally
#   extraH  the same vertically
#
# Answers {orientation side|below psize}. A tie goes to `side`: with the same
# board, the lines beside it are read without moving the eye off the board.
proc ::reviewprogress::stagePlan {w h opts} {
    set pad 8
    set linesW 0
    set linesH 0
    set sizes {}
    set extraW 0
    set extraH 0
    foreach key {pad linesW linesH sizes extraW extraH} {
        if {[dict exists $opts $key]} { set $key [dict get $opts $key] }
    }
    set side [::reviewprogress::boardFit \
        [expr {$w - $linesW - $pad - $extraW}] \
        [expr {$h - $extraH}] $sizes]
    set below [::reviewprogress::boardFit \
        [expr {$w - $extraW}] \
        [expr {$h - $linesH - $pad - $extraH}] $sizes]
    if {$side >= $below} {
        return [dict create orientation side psize $side]
    }
    return [dict create orientation below psize $below]
}

# The progress line under the board. A run that has not searched yet says so
# rather than showing 0 of 0.
proc ::reviewprogress::progressText {job} {
    set done ""
    set total ""
    catch { set done [dict get $job done] }
    catch { set total [dict get $job total] }
    if {$done eq "" || $total eq ""} { return [tr ReviewProgressIdle] }
    return [format [tr ReviewProgress] $done $total]
}

# The run is over: nothing to show. The window stays open and says so, because
# closing it would be the run's decision and the run has none to make.
proc ::reviewprogress::finish {token} {
    variable job
    if {![dict size $job] || [dict get $job token] ne $token} { return 0 }
    set job ""
    ::reviewprogress::paint
    return 1
}

# Write a collected continuation into a game, once.
#
#   game   the game index to write, or "" / "0" for the game that is open
#   moves  the UCI moves to append at the end of the main line
#   note   an optional comment for the final position (a tablebase result)
#
# Returns "" when the moves landed, or the reason nothing was written.
#
# Nothing here paints. Tcl only paints when the event loop runs, so a commit
# that calls no `update`, no `updateBoard`, no `::notify::PosChanged` and no
# `::board::update` is atomic on screen however long it takes: the reader never
# sees the borrowed game. That is the whole of the rule, and it is why a run
# that writes a game the reader is not looking at can borrow one at all (the
# idiom at tcl/game.tcl:65: push a copy, load, edit, save, pop).
#
# A refused move undoes what it had written and pops the borrow; a cancelled
# run never reaches here, because the collect phase does not touch the game.
proc ::reviewprogress::commitMoves {game moves {note ""}} {
    if {![llength $moves] && $note eq ""} { return "" }
    set out ""
    set borrowed 0
    set marked 0
    if {[catch {
        if {$game ne "" && $game ne "0"} {
            sc_game push copy
            sc_game load $game
            set borrowed 1
        }
        # One restore point for the whole commit: a move the game refuses half
        # way through must not leave the line half extended.
        catch { undoFeature save ; set marked 1 }
        set cursor [::review::cursorSave]
        sc_move end
        foreach uci $moves {
            if {[::ucifmt::sc_move_add $uci]} {
                set out "the move $uci was rejected"
                break
            }
        }
        if {$out eq "" && $note ne ""} {
            catch {
                sc_pos setComment [::review::mergeComment \
                    [sc_pos getComment] $note]
            }
        }
        if {$out eq "" && $borrowed} { sc_game save $game }
        if {$out ne "" && $marked} { catch { undoFeature undo } }
        # Same discipline as ::review::writeMove: a restore that could not find
        # its line leaves a known position, and only -1 needs the start.
        set restored 1
        if {[catch { set restored [::review::cursorRestore $cursor] }]} {
            set restored 1
        }
        if {$restored < 0} { catch { sc_move ply 0 } }
    } err]} {
        set out $err
        if {$marked} { catch { undoFeature undo } }
    }
    if {$borrowed} { catch { sc_game pop } }
    return $out
}
