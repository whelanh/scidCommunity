#!/usr/bin/env tclsh
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_progress.tcl -- the review progress board, without Tk.
#
#   tclsh tests/tcl/review_progress.tcl
#
# The progress board is decoration over a run: it is fed a position as a FEN,
# never the game, so it cannot move the user's board and cannot fight it for
# control. Everything that decides what it shows lives here, where tclsh can
# reach it: the FEN-to-board-string feed, the header each source composes, and
# the rule that a borrowed game is written without a frame being painted while
# it is current.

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
source [file join $root tcl utils chessboard.tcl]
source [file join $root tcl tools pv_text.tcl]

# The English text of every key this file adds. tr() answers in the reader's
# language in the app; a tclsh test has no language files, so it answers from
# here and an unknown tag answers itself, which is what Scid does for an
# untranslated string.
array set ::EN {
    ReviewGameButton           {Game Review}
    ReviewMoveButton           {Move Comment}
    Annotate                   {Annotate}
    FinishGame                 {Finish game}
    ReviewProgress             {Reviewing position %s of %s}
    ReviewProgressTitle        {Review progress}
    ReviewProgressIdle         {No review is running}
    ReviewProgressGameOf       {game %s of %s}
    ReviewProgressEngineWindow {Engine window %s}
    ReviewProgressRapid        {Rapid annotate}
}
proc tr {tag args} {
    if {[info exists ::EN($tag)]} { return $::EN($tag) }
    return $tag
}

source [file join $root tcl tools review_progress.tcl]

puts "== the position feed: a FEN becomes a board string =="

# ::board::update draws a 64-character string, index 0 = a1, upper case white,
# lower case black, "." for an empty square. Nothing else is drawn from it, so
# this is the whole contract between a run and the board.
checkEq "start position" \
    [::reviewprogress::positionToBoard \
        {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1}] \
    {RNBQKBNRPPPPPPPP................................pppppppprnbqkbnr}

checkEq "after 1.e4" \
    [::reviewprogress::positionToBoard \
        {rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1}] \
    {RNBQKBNRPPPP.PPP............P...................pppppppprnbqkbnr}

# The board string carries no side-to-move marker: that is the board's own
# field, and a progress board that showed it would be reading the game.
check "a FEN with no board part is refused rather than painted" \
    [expr {[::reviewprogress::positionToBoard ""] eq ""}]
check "a malformed FEN is refused rather than raising" \
    [expr {[::reviewprogress::positionToBoard {not/a/fen}] eq ""}]

puts "== the header names the engine and the source =="

# A header is composed where the run starts and carried in the job as a string:
# a lookup at draw time could name the engine of the window the user has since
# switched, which is the one thing the header must never do.
checkEq "Game Review in an engine window" \
    [::reviewprogress::header [dict create \
        source review engine {Stockfish Deep} origin [list enginewin 2]]] \
    {Game Review — Stockfish Deep (Engine window 2)}

checkEq "Move Comment in an engine window" \
    [::reviewprogress::header [dict create \
        source movecomment engine {Stockfish Deep} origin [list enginewin 2]]] \
    {Move Comment — Stockfish Deep (Engine window 2)}

checkEq "annotate in an engine window" \
    [::reviewprogress::header [dict create \
        source annotate engine {Stockfish Deep} origin [list enginewin 1]]] \
    {Annotate — Stockfish Deep (Engine window 1)}

checkEq "a batch pass carries the game number" \
    [::reviewprogress::header [dict create source annotate engine {Stockfish Deep} \
        origin [list enginewin 1] game 47 total 200]] \
    {Annotate — Stockfish Deep (Engine window 1) · game 47 of 200}

checkEq "a single-game pass carries no game number" \
    [::reviewprogress::header [dict create source annotate engine {Stockfish Deep} \
        origin [list enginewin 1] game 47]] \
    {Annotate — Stockfish Deep (Engine window 1)}

# A batch's game number changes with the game in flight. The header is still a
# field - it is recomposed from the job's own fields when the game moves, and the
# painter reads the field rather than looking anything up, so a covered window
# redrawn later cannot name a different engine or window than the run began with.
set batchToken [::reviewprogress::begin [dict create \
    source annotate engine {Stockfish Deep} origin [list enginewin 1] total 200]]
checkEq "a batch starts without a game in flight" \
    [dict get [::reviewprogress::job] header] \
    {Annotate — Stockfish Deep (Engine window 1)}
::reviewprogress::setSpec $batchToken \
    {position fen rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1 moves e7e5} \
    1 200 47
checkEq "the batch header follows the game in flight" \
    [dict get [::reviewprogress::job] header] \
    {Annotate — Stockfish Deep (Engine window 1) · game 47 of 200}
checkEq "and it is still made of the fields the run began with" \
    [dict get [::reviewprogress::job] source] annotate
::reviewprogress::finish $batchToken

checkEq "Finish Game names its source" \
    [::reviewprogress::header [dict create \
        source finish engine {Stockfish Deep} origin [list enginewin 1]]] \
    {Finish game — Stockfish Deep (Engine window 1)}

checkEq "Rapid annotate names its source" \
    [::reviewprogress::header [dict create source rapid engine {Stockfish Deep} \
        origin [list enginewin 1]]] \
    {Rapid annotate — Stockfish Deep (Engine window 1)}

# An engine name is not guaranteed: a run can be started from a window whose
# preset has since been deleted, and a header of "Game Review —  ()" is worse
# than one that names only what it knows.
checkEq "a missing engine name leaves no empty dash" \
    [::reviewprogress::header [dict create source review engine "" origin ""]] \
    {Game Review}

puts "== the job carries what it shows =="

set ::painted {}
proc ::recorder {job} { lappend ::painted $job ; return }

::reviewprogress::setPainter ::recorder
set token [::reviewprogress::begin [dict create \
    source review engine {Stockfish Deep} origin [list enginewin 2]]]
check "begin answers a token" [expr {$token ne ""}]
check "the window hears that a run started" [expr {[llength $::painted] == 1}]

::reviewprogress::setPosition $token \
    {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1} 12 40
set job [::reviewprogress::job]
checkEq "the job's header is the field begin composed" \
    [dict get $job header] {Game Review — Stockfish Deep (Engine window 2)}
checkEq "the job's board is the position it was fed" \
    [dict get $job board] {RNBQKBNRPPPPPPPP................................pppppppprnbqkbnr}
checkEq "the progress line counts the position" \
    [::reviewprogress::progressText $job] {Reviewing position 12 of 40}
check "the painter was called with the job" [expr {[llength $::painted] == 2}]

# A position the feed refuses is not painted: a stray frame of the wrong
# position is worse than a stale one, and the run keeps its last good board.
::reviewprogress::setPosition $token "" 13 40
checkEq "a refused position leaves the last board in place" \
    [dict get [::reviewprogress::job] board] \
    {RNBQKBNRPPPPPPPP................................pppppppprnbqkbnr}

# The job's `fen` field must be a FEN, not field 3 of the spec. A UCI FEN is six
# space-separated words, so `lindex ... 3` read the side to move; this pins the
# whole field, and the moves must differ from the FEN or the test proves nothing.
set spec {position fen rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1 moves e7e5}
::reviewprogress::setSpec $token $spec 4 40
checkEq "the job's fen is the spec's fen, verbatim" \
    [dict get [::reviewprogress::job] fen] \
    {rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1}
checkEq "the board is the position after the spec's moves" \
    [dict get [::reviewprogress::job] board] \
    {RNBQKBNRPPPP.PPP............P.......p...........pppp.ppprnbqkbnr}
checkEq "a bare FEN is its own fen" \
    [::reviewprogress::specFen {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1}] \
    {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1}
checkEq "startpos has no fen" [::reviewprogress::specFen {position startpos moves e2e4}] {}

# The window is decoration: a run that ends leaves no job, and the next one
# starts from the same slot rather than from a stale header.
::reviewprogress::finish $token
checkEq "no job once the run has ended" [::reviewprogress::job] {}

# A standard game's map is `position startpos moves ...`, not a FEN. The pane
# has to paint it and move its bar: an empty board string made setSpec return
# before recording the counts, so a live review showed only its header.
checkEq "startpos paints the initial array" \
    [::reviewprogress::specToBoard {position startpos}] \
    {RNBQKBNRPPPPPPPP................................pppppppprnbqkbnr}
checkEq "and 1.e4 replays from it" \
    [::reviewprogress::specToBoard {position startpos moves e2e4}] \
    {RNBQKBNRPPPP.PPP............P...................pppppppprnbqkbnr}
set t2 [::reviewprogress::begin [dict create source review engine E]]
::reviewprogress::setSpec $t2 {position startpos moves e2e4 e7e5} 3 40
checkEq "a startpos spec updates the board" \
    [dict get [::reviewprogress::job] board] \
    {RNBQKBNRPPPP.PPP............P.......p...........pppp.ppprnbqkbnr}
checkEq "and the bar's counts with it" \
    [dict get [::reviewprogress::job] total] 40
::reviewprogress::finish $t2
checkEq "and the startpos job ends cleanly" [::reviewprogress::job] {}

puts "== the coach's queue is a second measure =="

set ctoken [::reviewprogress::begin [dict create source review engine E \
    cancel ::reviewdriver::cancel]]
::reviewprogress::setSpec $ctoken {position startpos moves e2e4} 1 10
checkEq "the search count is recorded" [dict get [::reviewprogress::job] done] 1
checkEq "the run's cancel is a field" \
    [dict get [::reviewprogress::job] cancel] ::reviewdriver::cancel
::reviewprogress::setProse $ctoken 3 9
set cjob [::reviewprogress::job]
checkEq "the prose count is recorded" [dict get $cjob coachDone] 3
checkEq "with its total" [dict get $cjob coachTotal] 9
checkEq "and the search count is not replaced" [dict get $cjob total] 10
checkEq "a late prose count for another run is ignored" \
    [::reviewprogress::setProse other 1 2] 0
checkEq "and the run ends cleanly" [::reviewprogress::finish $ctoken] 1
checkEq "no coach queue job remains after it ends" [::reviewprogress::job] {}

puts "== the reply as it streams =="

# The coach's live prose is a field like the counts: a chunk replaces the text
# shown, and nothing in the pane looks anything up at draw time. A run the pane
# has moved on from is refused, whatever it says.
set stoken [::reviewprogress::begin [dict create source review engine E]]
checkEq "no stream text before a request starts" [dict get [::reviewprogress::job] coachText] ""
checkEq "the pane is not showing a reply" [dict get [::reviewprogress::job] coachLive] 0
checkEq "a partial answer is recorded" [::reviewprogress::setProseText $stoken "The knight "] 1
checkEq "verbatim" [dict get [::reviewprogress::job] coachText] "The knight "
checkEq "and the view is live" [dict get [::reviewprogress::job] coachLive] 1
checkEq "a chunk for another run is ignored" \
    [::reviewprogress::setProseText other "from a run the pane has left"] 0
checkEq "and changes nothing" [dict get [::reviewprogress::job] coachText] "The knight "
::reviewprogress::setProseText $stoken "The knight goes to f3."
checkEq "the next chunk grows it" \
    [dict get [::reviewprogress::job] coachText] "The knight goes to f3."
# Moving on to the next question: the finished answer goes, and the view is no
# longer live until the next request opens it.
::reviewprogress::setProse $stoken 1 3
checkEq "the next question starts with an empty view" \
    [dict get [::reviewprogress::job] coachText] ""
checkEq "and no live view until a request opens it" \
    [dict get [::reviewprogress::job] coachLive] 0
checkEq "an opening request marks the view live" \
    [::reviewprogress::setProseText $stoken ""] 1
checkEq "with nothing in it yet" [dict get [::reviewprogress::job] coachText] ""
checkEq "and the run ends cleanly" [::reviewprogress::finish $stoken] 1

puts "== the progress bar's fraction comes from the driver's counts =="

# ::reviewui::passFraction is the one progress source (#422): the dialog draws a
# determinate bar from the driver's done/total, and nothing else invents a
# percentage. "" is the repo's honest no-op for a count that cannot be trusted -
# a pass that has not searched yet has no fraction, not zero.
source [file join $root tcl tools review_ui.tcl]

checkEq "a pass half way through" [::reviewui::passFraction 20 40] {0.5000}
checkEq "a pass that has not started" [::reviewui::passFraction 0 40] {0.0000}
checkEq "a pass that has finished" [::reviewui::passFraction 40 40] {1.0000}
checkEq "a count past the total cannot overflow the bar" \
    [::reviewui::passFraction 45 40] {1.0000}
checkEq "no total is no fraction" [::reviewui::passFraction 3 0] {}
checkEq "a total that is not a number is no fraction" \
    [::reviewui::passFraction 3 abc] {}
checkEq "an empty total is no fraction" [::reviewui::passFraction 3 ""] {}
checkEq "a done that is not a number is no fraction" \
    [::reviewui::passFraction abc 40] {}

puts "== a borrowed game is written without a frame being painted =="

# The borrow idiom (tcl/game.tcl:65) is what lets a run write a game the reader
# is not looking at: push a copy, load the target, edit, save, pop. It walks the
# board while the target game is current - the very thing this card exists to
# stop - unless nothing may paint between the push and the pop. Tcl only paints
# at idle, so the rule is simply that the commit calls no paint entry point.
#
# Every entry point is stubbed, and each one that would paint records and
# raises: a commit that paints is not a commit that quietly flickers, it is a
# commit this test cannot get through.

namespace eval ::sc_game {}
namespace eval ::sc_move {}
namespace eval ::sc_pos {}
namespace eval ::ucifmt {}
namespace eval ::review {}
namespace eval ::board {}
namespace eval ::notify {}

set ::calls {}
set ::painted 0
set ::undo 0
proc ::record {what} { lappend ::calls $what ; return }
proc ::paintCall {what} { incr ::painted ; lappend ::calls "PAINT $what" ; error "painted: $what" }
proc ::update args { ::paintCall update }
proc ::updateBoard args { ::paintCall updateBoard }
proc ::sc_game {args} { ::record "game $args" ; return "" }
proc ::sc_move {args} { ::record "move $args" ; return "" }
proc ::sc_pos {args} { ::record "pos $args" ; return "" }
proc ::undoFeature {what args} {
    if {$what eq "save"} { ::record undosave ; return }
    incr ::undo ; ::record "undo $what"
}
proc ::ucifmt::sc_move_add {uci} { ::record "add $uci" ; return 0 }
proc ::notify::PosChanged args { ::paintCall notify }
proc ::board::update args { ::paintCall board }
proc ::review::mergeComment {existing new} { return [string trim "$existing $new"] }
proc ::review::cursorSave {} { ::record cursorsave ; return {loc 0 base 0 path {} fen {}} }
proc ::review::cursorRestore {state} { ::record cursorrestore ; return 1 }

# --- a game the reader is not looking at ---------------------------------------
set ::calls {}
set ::painted 0
set ::undo 0
set err [::reviewprogress::commitMoves 47 {e2e4 e7e5 g1f3}]

checkEq "the borrow wrote the game and said so" $err {}
check "nothing painted while the borrowed game was current" [expr {$::painted == 0}]

set order [list "game push copy" "game load 47" "move end" \
    "add e2e4" "add e7e5" "add g1f3" "game save 47" "game pop"]
set got {}
foreach call $::calls {
    if {[string match "add *" $call] || [string match "game *" $call] \
            || $call eq "move end"} {
        lappend got $call
    }
}
checkEq "the writes land once each, and the borrow is popped last" \
    [lrange $got 0 1] [lrange $order 0 1]
checkEq "the borrowed moves are appended at the end of the line" \
    [lrange $got 2 5] [lrange $order 2 5]
checkEq "the borrowed game is saved before it is popped" \
    [lrange $got 6 7] [lrange $order 6 7]
check "the cursor is put back exactly once" \
    [expr {[lsearch -exact $::calls cursorrestore] == \
        [expr {[llength $::calls] - 2}]}]
check "a commit that works leaves the undo layer alone" [expr {$::undo == 0}]

# --- the game the reader is looking at ----------------------------------------
set ::calls {}
set ::painted 0
set err [::reviewprogress::commitMoves "" {e2e4 e7e5}]
checkEq "the open game is written without a borrow" $err {}
check "the open game is not loaded, saved or popped" \
    [expr {[lsearch -exact $::calls "game load 47"] < 0}]
check "the open game's moves are appended at the end" \
    [expr {[lsearch -exact $::calls "move end"] >= 0}]
check "nothing painted for the open game either" [expr {$::painted == 0}]

# --- a refused move leaves nothing behind -------------------------------------
set ::calls {}
set ::painted 0
set ::undo 0
proc ::ucifmt::sc_move_add {uci} {
    ::record "add $uci"
    if {$uci eq "g1f3"} { return 1 }
    return 0
}
set err [::reviewprogress::commitMoves 47 {e2e4 e7e5 g1f3}]
check "a refused move is reported, not swallowed" [expr {$err ne ""}]
check "a refused move undoes the writes it had made" [expr {$::undo > 0}]
check "a refused commit still pops the borrow" \
    [expr {[lindex $::calls end] eq "game pop"}]
check "nothing painted on a refused commit" [expr {$::painted == 0}]

# --- cancel is not a commit ---------------------------------------------------
# The collect phase never touches the game, so a run cancelled during the
# search has nothing to undo. This is the whole of "cancel writes nothing".
set ::calls {}
checkEq "an empty move list is not a write at all" \
    [::reviewprogress::commitMoves 47 {}] {}
check "an empty move list still does not touch a game" \
    [expr {[lsearch -exact $::calls "game push copy"] < 0}]

puts "== the surface is a docked pane, not a window of its own =="

# The pane is registered with the application's docking layer and built into
# the frame that layer creates (tcl/utils/win.tcl). Two properties are readable
# without Tk, and both are the difference between a pane and the rejected popup.
set fh [open [file join $root tcl utils win.tcl] r]
set winTcl [read $fh]
close $fh
check "::docking::create_window registers the progress pane" \
    [expr {[string match {*reviewProgress*} $winTcl]}]
check "the arm keeps the fdock prefix every other arm keeps" \
    [regexp {\\\.\(fdock\)\?reviewProgress} $winTcl]

set fh [open [file join $root tcl tools review_progress_ui.tcl] r]
set uiTcl [read $fh]
close $fh
check "nothing in the pane creates a toplevel" \
    [expr {![regexp {\n[ \t]*toplevel[ \t]} $uiTcl]}]
check "nothing in the pane drives the window manager" \
    [expr {![regexp {\n[ \t]*wm[ \t]+(withdraw|deiconify|resizable|protocol|title|manage|geometry|state)} $uiTcl]}]
check "the pane's maker is a command the docking layer can call" \
    [expr {[regexp {\nproc ::reviewprogress::ui::open[ \t]} $uiTcl]}]

puts "== the job outlives every pane, and no painter can break a run =="

# The docking layer can destroy and rebuild the pane at any time (tab closed,
# undock, layout restore). The run must not notice: it publishes into the job,
# and the pane is a reader of that job.
::reviewprogress::setPainter {}
set token [::reviewprogress::begin [dict create source review engine {E} \
    origin {enginewin 1}]]
check "a run publishes with no painter at all" \
    [expr {[::reviewprogress::setPosition $token \
        {rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1} 5 40] == 1}]
checkEq "and the job still holds the position" \
    [dict get [::reviewprogress::job] done] 5

# A painter that raises is a pane that was destroyed mid-paint. It must not
# take the run down: the board is decoration over a job, not a party to it.
proc explodingPainter {job} { error "the pane went away" }
::reviewprogress::setPainter explodingPainter
set rc [catch { ::reviewprogress::setPosition $token \
    {rnbqkbnr/pppppppp/8/8/8/8/PPPP1PPP/RNBQKBNR w KQkq - 0 1} 6 40 } err]
check "a pane that raises cannot take the run down" [expr {$rc == 0}] $err
checkEq "and the job moved anyway" \
    [dict get [::reviewprogress::job] done] 6
::reviewprogress::setPainter {}

puts "== the engine's lines travel with the position they were searched from =="

# A run publishes the MultiPV set for the position on its board, as
# {multipv depth score score_type pv} in MultiPV order. An entry is that pair
# as the pass keeps it, and the pane draws it with ::pvtext - the formatter the
# engine window writes its own lines with.
set lineToken [::reviewprogress::begin [dict create source review engine {E} \
    origin {enginewin 1}]]
# The spec is a mid-game position: the fullmove number in its FEN is what the
# moves are numbered by, so a line is not numbered from move one.
set lineSpec {position fen 4k3/8/8/8/8/8/8/4K2R w K - 0 24 moves h1h2}
checkEq "the spec's own FEN is what the lines are numbered from" \
    [::reviewprogress::specFenAt $lineSpec] {4k3/8/8/8/8/8/7R/4K3 b - - 1 24}

check "a line published for a position the job does not hold moves the board" \
    [expr {[::reviewprogress::setLines $lineToken $lineSpec \
        {{1 22 34 cp e2e4 e7e5 g1f3}}] == 1}]
checkEq "and the board is the spec's position" \
    [dict get [::reviewprogress::job] board] \
    {....K..........R............................................k...}

# In tclsh there is no sc_pos, so the moves stay in the engine's own notation:
# an untranslated line is worth more than no line, and the harness can see that
# the conversion is what was skipped.
checkEq "a line reads depth, score, then its moves" \
    [join [::reviewprogress::lineText [::reviewprogress::job]] "\n"] \
    {22  -0.34  24...e2e4 25.e7e5 g1f3}

# A mate is not a centipawn count: ::pvtext::score writes it as one.
::reviewprogress::setLines $lineToken $lineSpec {{1 30 3 mate e2e4}}
checkEq "a mate is written as a mate" \
    [join [::reviewprogress::lineText [::reviewprogress::job]] "\n"] \
    {30  -M3  24...e2e4}

# MultiPV order is the engine's order, not the score order: a second line with a
# better score must not jump to the top, or the pane would renumber the lines
# while the reader is looking at them.
::reviewprogress::setLines $lineToken $lineSpec \
    {{1 22 -50 cp e2e4} {2 21 80 cp d2d4} {3 18 0 cp g1f3}}
checkEq "the lines keep the engine's own order" \
    [join [::reviewprogress::lineText [::reviewprogress::job]] "\n"] \
    {22  +0.50  24...e2e4
21  -0.80  24...d2d4
18  +0.00  24...g1f3}

# A new position has no lines yet, and the pane does not blank for it: the lines
# of the position before stay until this one reports its own, as the engine
# window's MultiPV display behaves. Blanking at every ply is the blink the reader
# sees.
::reviewprogress::setLines $lineToken $lineSpec {}
checkEq "an empty list keeps the lines of the position before it" \
    [join [::reviewprogress::lineText [::reviewprogress::job]] "\n"] \
    {22  +0.50  24...e2e4
21  -0.80  24...d2d4
18  +0.00  24...g1f3}
# The next position's lines replace them whole, and they are numbered from the
# position they were searched from - not from the ply the board has moved to.
set nextSpec {position fen 4k3/8/8/8/8/8/7R/4K3 b - - 1 30}
::reviewprogress::setLines $lineToken $nextSpec {{1 19 -20 cp e8d8}}
checkEq "the new position's line replaces the old ones and is numbered from it" \
    [join [::reviewprogress::lineText [::reviewprogress::job]] "\n"] {19  +0.20  30...e8d8}

# The score is White's, on both sides of the board: the engine reports it from
# the side to move, so a position White is winning by a pawn reads -1.00 for
# Black to move and +1.00 for White to move. Every other number the review shows
# is White's view, and a pane that kept the engine's sign read as "White is
# losing" on every move that left Black to move.
set whiteSpec {position fen 4k3/8/8/8/8/8/7R/4K3 w - - 0 24}
::reviewprogress::setLines $lineToken $whiteSpec {{1 20 -100 cp h1h8}}
checkEq "a score reported for the side to move reads as White's" \
    [join [::reviewprogress::lineText [::reviewprogress::job]] "\n"] {20  -1.00  24.h1h8}
::reviewprogress::setLines $lineToken $lineSpec {{1 20 -100 cp e2e4}}
checkEq "and the same score for Black to move reads the same way" \
    [join [::reviewprogress::lineText [::reviewprogress::job]] "\n"] {20  +1.00  24...e2e4}

checkEq "a line for a run the pane has moved on from is ignored" \
    [::reviewprogress::setLines otherrun $lineSpec {{1 20 0 cp e2e4}}] 0

puts "== a line is numbered the way a scoresheet numbers it =="

# The score text and the move conversion are ::pvtext's, shared with the engine
# window's own MultiPV display: one rule, two surfaces.
checkEq "a centipawn score reads as pawns" [::pvtext::score 34 cp] +0.34
checkEq "a mate reads as a mate" [::pvtext::score 3 mate] +M3
checkEq "a mate against the mover keeps its sign" [::pvtext::score -2 mate] -M2
checkEq "a score reported for White is flipped for Black" \
    [::pvtext::score 120 cp 1] -1.20
checkEq "a lower bound is written as its number" [::pvtext::score -35 lowerbound] -0.35
checkEq "and an empty score is no score" [::pvtext::score "" cp] ""
checkEq "a score that is not a number is no score" [::pvtext::score junk cp] ""
checkEq "a PV without sc_pos keeps the engine's notation" \
    [::pvtext::moves {4k3/8/8/8/8/8/7R/4K3 b - - 1 24} {d5 Nf3}] {d5 Nf3}

checkEq "White to move" \
    [::reviewprogress::numberedPv \
        {4k3/8/8/8/8/8/8/4K2R w K - 0 24} {Nf3 d5 Nc3}] {24.Nf3 d5 25.Nc3}
checkEq "Black to move names the side" \
    [::reviewprogress::numberedPv \
        {4k3/8/8/8/8/8/7R/4K3 b - - 1 24} {d5 Nf3}] {24...d5 25.Nf3}
# A position with no fullmove number is not numbered from one: a wrong number is
# worse than none.
checkEq "no fullmove number, no numbers" \
    [::reviewprogress::numberedPv {4k3/8/8/8/8/8/7R/4K3 b - -} {d5 Nf3}] {d5 Nf3}
checkEq "no FEN at all, no numbers" \
    [::reviewprogress::numberedPv "" {d5 Nf3}] {d5 Nf3}

# One formatter for both surfaces: the engine window's own MultiPV display must
# go through ::pvtext too, or the rule this harness holds the pane to is not the
# rule the window follows.
set fh [open [file join $root tcl windows engine.tcl] r]
set engineTcl [read $fh]
close $fh
check "the engine window writes its scores with ::pvtext::score" \
    [expr {[string first {::pvtext::score} $engineTcl] >= 0}]
check "and converts its lines with ::pvtext::moves" \
    [expr {[string first {::pvtext::moves} $engineTcl] >= 0}]

puts "== the board is as big as the space allows, and the lines still fit =="

# The pane picks the largest piece size whose board fits, from the sizes the
# piece set actually has - a board stretched between two steps would render at
# the lower one anyway.
set sizes {25 30 35 40 45 50}
checkEq "the largest size that fits" [::reviewprogress::boardFit 400 400 $sizes] 50
checkEq "the smaller of the two dimensions wins" \
    [::reviewprogress::boardFit 400 300 $sizes] 35
checkEq "no size fits, and the caller keeps what it has" \
    [::reviewprogress::boardFit 100 100 $sizes] 0
checkEq "a size list with rubbish in it is skipped, not fatal" \
    [::reviewprogress::boardFit 400 400 {a 30 {} 40}] 40

# Which arrangement leaves the bigger board: a wide pane has height to spend and
# puts the lines beside the board, a tall one puts them under it. Both reserve
# the lines, because a board that swallows them is not showing them.
set wide [::reviewprogress::stagePlan 1200 500 \
    [dict create linesW 300 linesH 80 sizes $sizes pad 8 extraW 20 extraH 20]]
checkEq "a wide pane puts the lines beside the board" \
    [dict get $wide orientation] side
checkEq "and the board is height-bound, not width-bound" \
    [dict get $wide psize] 50

set tall [::reviewprogress::stagePlan 460 900 \
    [dict create linesW 300 linesH 80 sizes $sizes pad 8 extraW 20 extraH 20]]
checkEq "a tall pane puts the lines under the board" \
    [dict get $tall orientation] below
checkEq "and the board is width-bound" [dict get $tall psize] 50
# The same pane with the lines beside the board leaves no room for one at all:
# 460 - 300 of lines - 8 pad - 20 of board chrome is less than the smallest
# board (25 * 8). That is the whole reason the arrangement is decided by
# measurement rather than by a fixed layout.
checkEq "beside the board, the same pane would have no board" \
    [::reviewprogress::boardFit [expr {460 - 300 - 8 - 20}] 900 $sizes] 0

# A tie keeps the lines beside the board: the same board, read without moving
# the eye off it.
set tie [::reviewprogress::stagePlan 440 440 \
    [dict create linesW 0 linesH 0 sizes {40} pad 0 extraW 0 extraH 0]]
checkEq "a tie is resolved towards the lines beside the board" \
    [dict get $tie orientation] side

puts ""
puts "$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
