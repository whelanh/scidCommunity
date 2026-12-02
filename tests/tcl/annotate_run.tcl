#!/usr/bin/env tclsh
# The annotate run: the dialog's plan, the driver's pass, the write, and the one
# Cancel button - driven end to end with a stub engine and the stub game, so the
# wiring is exercised without Tk.
#
# What this gates that the pure tests cannot:
#
#   * the plan the dialog decides actually starts a pass on the pane's preset and
#     hands it the book end the dialog walked;
#   * the pass writes the game (the writer is wired, not merely defined);
#   * the progress line is the run's own state, and the Cancel label beside it is
#     "Stop now" for one game and "Stop after this game" in a batch, flipping on
#     the first press;
#   * a cancelled run writes nothing and leaves nothing running;
#   * a batch runs one pass per game and saves each one.

set fails 0
set checks 0

proc check {name cond} {
    global fails checks
    incr checks
    if {![uplevel 1 [list expr $cond]]} {
        incr fails
        puts "FAIL $name"
    }
}

proc checkEq {name got want} {
    global fails checks
    incr checks
    if {$got ne $want} {
        incr fails
        puts "FAIL $name -- got '$got' want '$want'"
    }
}

proc checkHas {name haystack needle} {
    global fails checks
    incr checks
    if {[string first $needle $haystack] < 0} {
        incr fails
        puts "FAIL $name -- '$needle' is not in '$haystack'"
    }
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tests tcl game_stub.tcl]
source [file join $root tcl enginecfg.tcl]
source [file join $root tcl tools move_labels.tcl]
source [file join $root tcl tools score_seed.tcl]
source [file join $root tcl tools engine_limits.tcl]
source [file join $root tcl tools comment_colors.tcl]
source [file join $root tcl tools game_review.tcl]
source [file join $root tcl tools review_driver.tcl]
source [file join $root tcl tools review_annotate.tcl]

array set ::informant {!? 0.3 ?! 0.3 ? 0.8 ?? 1.5 += 0.5 +/- 1.5 +- 2.5 +-- 4.0}
array set ::translations {
    E,StopNow           {Stop now}
    E,StopAfterThisGame {Stop after this game}
}
proc ::tr {tag args} {
    if {[info exists ::translations(E,$tag)]} { return $::translations(E,$tag) }
    return $tag
}

# The engine layer, stubbed the way tests/tcl/review_driver.tcl stubs it.
set ::sent {}
set ::closed {}
set ::connseq 0
namespace eval ::engine {}
proc ::engine::setLogCmd {id args} {}
proc ::engine::connect {id callback exe args {protocols {uci xboard}}} {
    incr ::connseq
    set ::engconn(channel_$id) chan$::connseq
    set ::engine_callback $callback
    lappend ::sent [list connect $id $exe $args $protocols]
    set ::opened $::connseq
}
proc ::engine::send {id msg args} { lappend ::sent [list send $id $msg [lindex $args 0]] }
proc ::engine::close {id} { lappend ::closed $id }

proc feed {msgType msgData} { {*}$::engine_callback [list $msgType $msgData] }

proc pump {} {
    after idle {set ::pumped 1}
    vwait ::pumped
    unset -nocomplain ::pumped
}

# The status line and the notifications, recorded rather than drawn.
namespace eval ::notify {}
namespace eval ::board {}
set ::painted {}
set ::updated 0
proc ::notify::PosChanged {args} {}
proc ::notify::DatabaseModified {args} {}
proc updateStatusBar {} { incr ::updated }
proc ::board::setInfoAlert {w header msg color cmd} {
    lappend ::painted [list $header $msg $cmd]
}

set ::engines(list) [list \
    [list Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {} {}]]

proc annotateSettings {} {
    set ::annotateBlunders allmoves
    set ::blunderThreshold 1.0
    set ::useAnalysisBook 0
    set ::addAnnotatorTag 0
    set ::isBatchOpening 0
    set ::analysis(uci1) 1
    set ::analysis(uci2) 1
    ::review::reset
    return
}

# One engine reply set for the position at `ply` of the fixture, with the score
# the side to move sees. The pass asks one position at a time, so every position
# is answered here in order.
proc answer {cp pv} {
    feed InfoPV [list 1 18 18 500 100 0 0 40 $cp cp 0 $pv]
    feed InfoBestMove {}
    return
}

########################################################################
### One game, from the dialog's plan to the written game

annotateSettings
::gamestub::reset [list {e4 e2e4} {e5 e7e5}]
set ::gamestub::number 3
set plan [::reviewannotate::dialogPlan 1 Stockfish 1 \
    [dict create game 3 blunders allmoves batch 0 batchEnd 3 bookEnd 0]]
checkEq "the plan is ready to run" [dict get $plan refuse] ""

# The header the run hands the progress board is composed here, while the run
# still knows which preset and which pane it is - never looked up later at draw
# time, when the reader may have switched either.
set headerFields [::reviewannotate::headerFields $plan]
checkEq "the header names the annotate source" [dict get $headerFields source] annotate
checkEq "the header names the pane's preset" [dict get $headerFields engine] Stockfish
checkEq "the header names the analysis pane" [dict get $headerFields origin] {analysispane 1}
check "a single-game plan carries no game number" \
    [expr {![dict exists $headerFields game]}]
checkEq "running it starts a pass" [::reviewannotate::run $plan] ""
check "the run is in flight" [::reviewannotate::running]

# The pass opens the pane's own preset on the driver's connection.
checkEq "the pane's preset is the engine" [lindex [lindex $::sent 0] 2] /usr/bin/stockfish

feed InfoConfig {}
checkHas "the first position is searched" [lindex $::sent end] {send 20 Go}
checkEq "the progress line starts at zero" [::reviewannotate::statusText] {0/3}

# e2e4 is the engine's own move at the first position, and e7e5 at the second.
answer 20 {e2e4 e7e5}
checkEq "progress follows the pass" [::reviewannotate::statusText] {1/3}
answer -20 {e7e5 g1f3}
answer 20 {g1f3 b8c6}
pump
checkEq "the pass finished cleanly" [dict get [::reviewdriver::status] state] done
checkEq "and wrote both moves" [dict get [::reviewdriver::status] written] 2
checkHas "the label landed in the game" [dict get [::gamestub::commentsByPly] 1] "\[MoveLabel"
checkEq "the run is over" [::reviewannotate::running] 0
checkEq "the progress line is handed back" $::reviewannotate::progressText ""
check "the board was told to redraw" [expr {$::updated > 0}]

# The progress line's Cancel was the single-game one, and it was a live button.
set lastPaint [lindex $::painted end]
checkEq "the status line names the pass" [lindex $lastPaint 0] "Annotate:"
checkEq "and offers the single-game Cancel" [lindex $lastPaint 2] ::reviewannotate::cancelAction

########################################################################
### Cancel stops a single game and writes nothing

annotateSettings
::gamestub::reset [list {e4 e2e4} {e5 e7e5}]
set plan [::reviewannotate::dialogPlan 1 Stockfish 1 \
    [dict create game 3 blunders allmoves batch 0 batchEnd 3 bookEnd 0]]
::reviewannotate::run $plan
feed InfoConfig {}
answer 20 {e2e4 e7e5}
checkEq "the label offers Stop now" [::reviewannotate::stopLabel [::reviewannotate::moreGames]] {Stop now}
checkEq "Cancel stops it" [::reviewannotate::cancelAction] 1
pump
checkEq "the pass is cancelled" [dict get [::reviewdriver::status] state] cancelled
checkEq "and the game is untouched" [::gamestub::commentsByPly] ""
checkEq "nothing is left running" [::reviewannotate::running] 0

########################################################################
### A batch: one pass per game, one save per game, and the Cancel escalation

annotateSettings
::gamestub::reset [list {e4 e2e4} {e5 e7e5}]
set ::gamestub::number 3
set plan [::reviewannotate::dialogPlan 1 Stockfish 1 \
    [dict create game 3 blunders allmoves batch 1 batchEnd 4 bookEnd 0]]
checkEq "the batch covers both games" [list [dict get $plan from] [dict get $plan to]] {3 4}
set openedBefore $::opened
checkEq "running it starts the first game" [::reviewannotate::run $plan] ""
checkEq "the batch Cancel ends after this game" \
    [::reviewannotate::stopLabel [::reviewannotate::moreGames]] {Stop after this game}
checkEq "and the game loaded is the first of the range" $::gamestub::number 3
feed InfoConfig {}
answer 20 {e2e4 e7e5}
answer -20 {e7e5 g1f3}
answer 20 {g1f3 b8c6}
pump
# The first game's pass wrote and was saved, and the second pass started: a
# batch is a chain, and only the completion hook can advance it.
checkHas "the first game was labelled" [dict get [::gamestub::commentsByPly] 1] "\[MoveLabel"
checkEq "the second game is loaded and searching" $::gamestub::number 4
check "one pass per game was opened" [expr {$::opened == $openedBefore + 2}]
checkEq "the progress line names the game" [::reviewannotate::statusText] {0/3 game 2/2}

feed InfoConfig {}
answer 20 {e2e4 e7e5}
answer -20 {e7e5 g1f3}
answer 20 {g1f3 b8c6}
pump
checkEq "the batch ends with the last game" [::reviewannotate::running] 0
checkEq "both passes finished cleanly" [dict get [::reviewdriver::status] state] done

# The escalation: in a batch the first press asks for the game in flight to be
# finished and the rest to be dropped; the label says so, then says Stop now.
annotateSettings
::gamestub::reset [list {e4 e2e4} {e5 e7e5}]
set ::gamestub::number 3
set plan [::reviewannotate::dialogPlan 1 Stockfish 1 \
    [dict create game 3 blunders allmoves batch 1 batchEnd 5 bookEnd 0]]
set openedBefore $::opened
::reviewannotate::run $plan
checkEq "a three-game batch starts at the first" $::gamestub::number 3
checkEq "and its Cancel ends after this game" \
    [::reviewannotate::stopLabel [::reviewannotate::moreGames]] {Stop after this game}
feed InfoConfig {}
check "the first press only asks for this game" [::reviewannotate::cancelAction]
checkEq "the label flips to Stop now" [::reviewannotate::stopLabel [::reviewannotate::moreGames] 1] {Stop now}
checkEq "and the run is still going" [::reviewannotate::running] 1
answer 20 {e2e4 e7e5}
answer -20 {e7e5 g1f3}
answer 20 {g1f3 b8c6}
pump
checkEq "the game in flight was finished and written" \
    [dict get [::reviewdriver::status] state] done
checkEq "the run ended there" [::reviewannotate::running] 0
checkEq "and no further game was loaded" $::gamestub::number 3
check "no further pass was opened" [expr {$::opened == $openedBefore + 1}]

########################################################################
### A game that cannot be read stops the batch: nothing is saved, no pass runs
###
### ::reviewannotate::nextGame pushes a copy of the base and loads the game to
### annotate. When the load fails there is no game of this run on the board - the
### base is - so the two things the finished-game step does must not happen: a save
### would write the user's own game into the unreadable game's slot, and advancing
### would start a pass on a range whose input is broken. The push has to be undone
### too, or a copy sits on the game stack for the user's own `sc_game pop` to find.

annotateSettings
::gamestub::reset [list {e4 e2e4} {e5 e7e5}]
set ::gamestub::number 3
set ::gamestub::failLoad {4}
set plan [::reviewannotate::dialogPlan 1 Stockfish 1 \
    [dict create game 3 blunders allmoves batch 1 batchEnd 4 bookEnd 0]]
set openedBefore $::opened
checkEq "a two-game batch runs its first game" [::reviewannotate::run $plan] ""
feed InfoConfig {}
answer 20 {e2e4 e7e5}
answer -20 {e7e5 g1f3}
answer 20 {g1f3 b8c6}
pump
checkEq "the game that was read is saved, once" $::gamestub::saves {3}
checkEq "the unreadable game is not written into" [llength $::gamestub::saves] 1
checkEq "the board is still on the base game" $::gamestub::number 3
checkEq "the push of the unreadable game is undone" \
    [list $::gamestub::pushes $::gamestub::pops] {2 2}
checkEq "the run stops there" [::reviewannotate::running] 0
checkEq "and nothing is left running" [::reviewannotate::running] 0
checkEq "no pass is opened for the unreadable game" $::opened [expr {$openedBefore + 1}]
checkEq "the progress line is handed back" $::reviewannotate::progressText ""

# The same failure at the head of a run is the message the dialog shows: the run
# never starts, and the base is left where it was.
set ::reviewannotate::run [dict create plan $plan games {4 5} index -1 stopAfter 0 last {0 0}]
set err [::reviewannotate::nextGame]
checkHas "an unreadable game is reported" $err "game 4 could not be read"
checkEq "the base is still the game on the board" $::gamestub::number 3
checkEq "the copy of the unreadable game is not left on the stack" \
    [list $::gamestub::pushes $::gamestub::pops] {3 3}
checkEq "and the run never started" [::reviewannotate::running] 0

########################################################################
### The book end belongs to each game of a batch, not to the first one
###
### configAnnotateOK walks the book on the game the dialog was opened over, so the
### plan's number is that game's. A batch loads the others one by one; each pass
### needs its own book end, or the second game's opening is skipped (or annotated)
### according to the first game's book walk.

annotateSettings
::gamestub::reset [list {e4 e2e4} {e5 e7e5}]
set ::gamestub::number 3
set ::useAnalysisBook 1
set ::useAnalysisBookName testbook.bin
set ::bookWalks {}
rename ::reviewannotate::findBookEnd ::reviewannotate::findBookEndSaved
proc ::reviewannotate::findBookEnd {bookFile slot} {
    lappend ::bookWalks [sc_game number]
    return [expr {[sc_game number] == 3 ? 0 : 2}]
}

# What the pass in flight was handed, or "none" while there is no pass at all.
proc passBookEnd {} {
    if {![dict size $::reviewdriver::pass]} { return "none" }
    if {![dict exists $::reviewdriver::pass bookEnd]} { return "none" }
    return [dict get $::reviewdriver::pass bookEnd]
}

set plan [::reviewannotate::dialogPlan 1 Stockfish 1 \
    [dict create game 3 blunders allmoves batch 1 batchEnd 4 bookEnd 5]]
checkEq "the batch starts" [::reviewannotate::run $plan] ""
checkEq "the book is walked for the game in flight" $::bookWalks {3}
checkEq "and its pass carries that game's book end" [passBookEnd] 0
feed InfoConfig {}
answer 20 {e2e4 e7e5}
answer -20 {e7e5 g1f3}
answer 20 {g1f3 b8c6}
pump
checkEq "the second game's book is walked too" $::bookWalks {3 4}
checkEq "and its pass carries its own book end, not the plan's" [passBookEnd] 2
# The pass for the second game is left searching; stopping it is the Cancel path
# the cancel section above already covers.
catch { ::reviewdriver::cancel 1 }
rename ::reviewannotate::findBookEnd {}
rename ::reviewannotate::findBookEndSaved ::reviewannotate::findBookEnd

########################################################################
### The tactical-exercises switch is Review Settings'
###
### The exercise probe drives scid's own analyser. Review Settings owns the
### switch now, and the review pass itself is UCI by construction, so there is
### no pane-engine gate to disagree with the saved preference.

proc probeSettings {} {
    annotateSettings
    ::review::setValue tactical_exercises 1
    # The blunder a puzzle is made of: 1.0 pawns lost from a level position, and one
    # move that keeps it (the second line is the alternative, not a book line).
    return
}

# The argument set that carries ::reviewannotate::markExercise past its own gates
# and into the analyser. The lines are in the writer's shape
# (::reviewdriver::lines: `{{cp pv} ...}`, White's point of view, best line first,
# second best far enough behind to be the only winning move).
set ::probeBefore -100
set ::probeAfter 100
set ::probeLines {{100 {d2d4 e7e5}} {-150 {g1f3 d7d5}}}

probeSettings
::gamestub::reset [list {e4 e2e4} {e5 e7e5}]
set ::gamestub::analyzeCalls {}
set marked [::reviewannotate::markExercise $::probeBefore $::probeAfter "" $::probeLines]
checkEq "the Review Settings switch marks the exercise" $marked 1
check "and the analyser was asked" [expr {[llength $::gamestub::analyzeCalls] > 0}]
checkEq "the mark is on the game" [lsearch -exact $::gamestub::flags T] 0

annotateSettings
::gamestub::reset [list {e4 e2e4} {e5 e7e5}]
set ::gamestub::analyzeCalls {}
set marked [::reviewannotate::markExercise $::probeBefore $::probeAfter "" $::probeLines]
checkEq "with the switch off nothing is marked" $marked 0
checkEq "and the analyser is never probed" $::gamestub::analyzeCalls {}

# The PV is UCI and sc_pos analyze answers SAN: the shallow probe has to compare
# the same notation, or every move looks non-obvious and every exercise gets the
# top difficulty.
probeSettings
::gamestub::reset [list {e4 e2e4} {e5 e7e5}]
set ::gamestub::sanMap(d2d4) d4
set ::gamestub::replies [list {0 d4} {0 d4} {0 d4}]
set ::gamestub::analyzeCalls {}
set marked [::reviewannotate::markExercise $::probeBefore $::probeAfter "" $::probeLines]
checkEq "an obvious move in SAN is not an exercise" $marked 0
checkEq "and the shallow probe stopped after three" \
    [llength $::gamestub::analyzeCalls] 3

########################################################################
### The dialog's variation controls reach the writer
###
### The dialog renders a White/Black side filter and a "Variation length (moves)"
### spinner, and the classic annotator read both: the toggles decided whether a
### move got the engine's line at all, the spinner clipped it to
### annotationVariationLength*2-1 plies. The plan carries them; this section runs
### the real pass and reads what the writer was handed, so a plan key that is
### computed and then dropped on the way fails here rather than in a game.

# The writer's own arguments, recorded instead of written: the variation is what
# this section is about, and the stub game drops variations anyway.
rename ::review::writeMove ::review::writeMoveSaved
proc ::review::writeMove {ply label eval_cp lines} {
    lappend ::wrote [list $ply $label $lines]
    return ""
}

proc wroteLines {ply} {
    foreach rec $::wrote {
        if {[lindex $rec 0] == $ply} { return [lindex $rec 2] }
    }
    return ""
}

proc wroteLabel {ply} {
    foreach rec $::wrote {
        if {[lindex $rec 0] == $ply} { return [lindex $rec 1] }
    }
    return ""
}

# The six-move fixture, driven the way the driver asks: one answer per position,
# in order, from the side to move. Black's 4...Nc6 is the blunder, and the engine's
# line at the position before it is four plies long - longer than the two-move
# (three-ply) clip this section asks the dialog for.
set ::PVS [list \
    {e2e4 e7e5} {e7e5 g1f3} {g1f3 b8c6} \
    {d7d5 e4d5 c6d5 g1f3} {d2d4 e7e5} {f1b5 a7a6} {a7a6}]

proc driveAnnotate {settings} {
    annotateSettings
    ::gamestub::reset [list \
        {e4 e2e4} {e5 e7e5} {Nf3 g1f3} {Nc6 b8c6} {Bb5 f1b5} {a6 a7a6}]
    set ::wrote {}
    set plan [::reviewannotate::dialogPlan 1 Stockfish 1 $settings]
    set err [::reviewannotate::run $plan]
    if {$err ne ""} { return $err }
    feed InfoConfig {}
    set i 0
    foreach cp {20 -30 25 -30 220 -215 210} {
        answer $cp [lindex $::PVS $i]
        incr i
    }
    pump
    return ""
}

checkEq "the White-only pass runs" [driveAnnotate [dict create \
    game 3 blunders allmoves batch 0 batchEnd 3 bookEnd 0 \
    white 1 black 0 varLength 4]] ""
checkEq "White-only draws no variation on Black's move" [wroteLines 4] ""
checkEq "but the move is still labelled" [wroteLabel 4] "mistake"

checkEq "the Black-only pass runs" [driveAnnotate [dict create \
    game 3 blunders allmoves batch 0 batchEnd 3 bookEnd 0 \
    white 0 black 1 varLength 2]] ""
checkEq "the engine's line was four plies long" [llength [lindex $::PVS 3]] 4
checkEq "Black-only draws it, clipped to the spinner's moves" \
    [lindex [wroteLines 4] 0 1] {d7d5 e4d5 c6d5}
checkEq "and only one line came back" [llength [wroteLines 4]] 1

checkEq "the defaults pass runs" [driveAnnotate [dict create \
    game 3 blunders allmoves batch 0 batchEnd 3 bookEnd 0]] ""
checkEq "with no length set the whole line is kept" \
    [lindex [wroteLines 4] 0 1] {d7d5 e4d5 c6d5 g1f3}
checkEq "and both sides are annotated" [wroteLabel 4] "mistake"

rename ::review::writeMove {}
rename ::review::writeMoveSaved ::review::writeMove

########################################################################
### A pass with nothing to search finishes, rather than waiting for a hook
###
### A game with no main-line moves, or one the book covers, makes the driver
### return without opening a pass: it sets state done and never fires -done.
### The run has to read that as a finished game, not leave the batch active.

rename ::reviewdriver::run ::reviewdriver::runSaved
proc ::reviewdriver::run {args} {
    set ::annotateRunArgs $args
    set ::reviewdriver::state [::reviewdriver::blankState done]
    return ""
}
set emptyPlan [dict create refuse "" from 3 to 3 game 3 batch 0 batchEnd 3 \
    bookEnd 0 engine {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {} {}} \
    tier label white 1 black 1 varPlies 0]
checkEq "a pass with nothing to search starts and finishes" \
    [::reviewannotate::run $emptyPlan] ""
checkEq "the run is over" [::reviewannotate::running] 0
check "and nothing is left borrowed" [expr {[dict size $::reviewannotate::run] == 0}]
set coachAt [lsearch -exact $::annotateRunArgs -coach]
check "annotate passes -coach 0" \
    [expr {$coachAt >= 0 && [lindex $::annotateRunArgs [expr {$coachAt + 1}]] eq "0"}]
rename ::reviewdriver::run {}
rename ::reviewdriver::runSaved ::reviewdriver::run

########################################################################
### A mark the game had no room for is a note, not a failed move
###
### MAX_NAGS is 8 and Game::AddNag refuses once nagCount + 1 >= MAX_NAGS
### (src/game.cpp), while sc_pos ignores the refusal. A move that arrives
### already carrying seven marks therefore loses the assessment the verdict
### wants - the verdict comment and its [%eval] are in the game, only the symbol
### beside them is not. ::reviewannotate::writeResults keeps that miss in
### `warnings` and still counts the move written, and ::reviewannotate::done
### used to read none of it: a batch whose only miss was a mark reported nothing
### at all. The miss is a note now: the run carries it in `notes`, not in
### `problems`, no "move(s) could not be written" is reported, and the summary
### box says which symbol was refused once the run ends.

annotateSettings
::gamestub::reset [list {e4 e2e4} {e5 e7e5}]
set ::gamestub::number 3
# Seven marks, none of them an assessment: the capacity the reported bug had.
sc_move ply 1
::gamestub::setField nags {?! ? ?? D N RR B}
sc_move ply 0
# The refusal the real board makes: AddNag takes no more once seven are there.
rename sc_pos sc_posUnbounded
proc sc_pos {sub args} {
    if {$sub eq "addNag" && [llength [::gamestub::field nags]] >= 7} {
        return [lindex $args 0]
    }
    return [sc_posUnbounded $sub {*}$args]
}
# The summary box, recorded rather than drawn: tclsh has no Tk.
set ::messages {}
proc tk_messageBox {args} {
    lappend ::messages [dict get $args -message]
    return ok
}

# One game first, where the driver keeps the finished state: the pass is done,
# no move failed, and the summary says what the board could not hold.
set plan [::reviewannotate::dialogPlan 1 Stockfish 1 \
    [dict create game 3 blunders allmoves batch 0 batchEnd 3 bookEnd 0]]
checkEq "the marked game runs" [::reviewannotate::run $plan] ""
feed InfoConfig {}
answer 20 {e2e4 e7e5}
answer -20 {e7e5 g1f3}
answer 20 {g1f3 b8c6}
pump
set st [::reviewdriver::status]
checkEq "the pass with a refused mark finished" [dict get $st state] done
checkEq "with no failed move" [dict get $st failed] 0
checkEq "both moves still counted written" [dict get $st written] 2
checkEq "nothing is an error" [dict get $st errors] {}
check "the refused mark is the writer's warning" \
    [expr {[string first "no room for the" [join [dict get $st warnings]]] >= 0}]
checkEq "the run is over" [::reviewannotate::running] 0
check "the summary says which mark was refused" \
    [expr {[string first "no room for the" [join $::messages "\n"]] >= 0}]
check "and does not call a move unwritten" \
    [expr {[string first "could not be written" [join $::messages "\n"]] < 0}]
checkEq "one note, no problem box" [llength $::messages] 1
sc_move ply 1
checkEq "the seven marks the move arrived with are untouched" \
    [llength [::gamestub::field nags]] 7
checkEq "and the assessment really was not placed" \
    [lsearch -exact [::gamestub::field nags] =] -1

# The batch is where the miss used to vanish: done ran on a clean pass and the
# warning went nowhere. It is on the run's non-failure `notes` now, with no
# problem beside it, and one summary for the whole range.
annotateSettings
::gamestub::reset [list {e4 e2e4} {e5 e7e5}]
set ::gamestub::number 3
sc_move ply 1
::gamestub::setField nags {?! ? ?? D N RR B}
sc_move ply 0
set ::messages {}
set plan [::reviewannotate::dialogPlan 1 Stockfish 1 \
    [dict create game 3 blunders allmoves batch 1 batchEnd 4 bookEnd 0]]
checkEq "the batch of two starts on the marked game" [::reviewannotate::run $plan] ""
feed InfoConfig {}
answer 20 {e2e4 e7e5}
answer -20 {e7e5 g1f3}
answer 20 {g1f3 b8c6}
pump
set batchNotes {}
catch { set batchNotes [dict get $::reviewannotate::run notes] }
check "the batch carries the miss as a note" \
    [expr {[string first "no room for the" $batchNotes] >= 0}]
check "and records no problem for it" [expr {
    ![dict exists $::reviewannotate::run problems] ||
    [dict get $::reviewannotate::run problems] eq ""
}]
checkEq "the run is still going, on the second game" [::reviewannotate::running] 1
feed InfoConfig {}
answer 20 {e2e4 e7e5}
answer -20 {e7e5 g1f3}
answer 20 {g1f3 b8c6}
pump
checkEq "the batch ends with the last game" [::reviewannotate::running] 0
check "the summary says which mark was refused" \
    [expr {[string first "no room for the" [join $::messages "\n"]] >= 0}]
checkEq "with a note and no problem box" [llength $::messages] 1

rename sc_pos {}
rename sc_posUnbounded sc_pos
rename tk_messageBox {}

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
