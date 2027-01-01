#!/usr/bin/env tclsh
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_ui.tcl -- the engine window's two review buttons, without Tk.
#
#   tclsh tests/tcl/review_ui.tcl
#
# Everything a widget would otherwise have to decide lives here: which button
# is live, which positions a pass searches, what the settings dialog holds and
# what it stores. The Tk glue in tcl/windows/engine.tcl stays a few lines of
# widget calls, and is guarded so a missing widget or engine is a no-op.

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
source [file join $root tcl tools accuracy.tcl]
source [file join $root tcl tools move_labels.tcl]
source [file join $root tcl tools score_seed.tcl]
source [file join $root tcl enginecfg.tcl]
source [file join $root tcl tools engine_limits.tcl]
source [file join $root tcl tools comment_colors.tcl]
source [file join $root tcl tools game_review.tcl]
source [file join $root tcl tools review_ui.tcl]

# The English text of every key this file adds, so a label is asserted as
# something a reader would recognise rather than as a key name, and so the key
# set the language files must carry is written down in one place. A tclsh test
# has no language files; tr() returns the key when a tag is unknown, which is
# what Scid itself does for an untranslated string.
array set ::EN {
    ReviewGameButton        {Game Review}
    ReviewGameButtonTooltip {Review and label every move of the current line}
    ReviewMoveButton        {Move Comment}
    ReviewMoveButtonTooltip {Label the highlighted move and write it in}
    ReviewSettings          {Review Settings}
    ReviewSettingsTooltip   {Configure the review settings}
    ReviewVarLines          {Variations to write}
    ReviewVarCp             {Variation margin (cp)}
    ReviewReplaceMarks      {Replace conflicting marks and assessments}
    ReviewLabelsTab         {Labels}
    ReviewLabelsIntro       {These choose which words the review writes into the game's move comments (Game Review, batch annotate and Move Comment alike); [%eval …] is always written; the board marks are not changed by these boxes.}
    ReviewLabelDescBest     {the top move, the engine's first choice}
    ReviewLabelDescExcellent {a slip, less than 2% winning chance lost}
    ReviewLabelDescGood     {a slip, 2–5% winning chance lost}
    ReviewLabelDescInaccuracy {an error, 5–10% winning chance lost}
    ReviewLabelDescMistake  {an error, 10–20% winning chance lost}
    ReviewLabelDescBlunder  {an error, 20% or more winning chance lost}
    ReviewLabelDescBrilliant {a sound sacrifice, the top move and not already winning}
    ReviewLabelDescGreat    {the only move, keeps the game or saves a lost position}
    ReviewLabelDescMiss     {a winning advantage thrown away}
    ReviewLabelDescForced   {the only legal move, no other move playable}
    ReviewLabelDescBook     {a book move, follows the opening book}
    MoveLabelBest           {Best}
    MoveLabelExcellent      {Excellent}
    MoveLabelGood           {Good}
    MoveLabelInaccuracy     {Inaccuracy}
    MoveLabelMistake        {Mistake}
    MoveLabelBlunder        {Blunder}
    MoveLabelBrilliant      {Brilliant}
    MoveLabelGreat          {Great}
    MoveLabelMiss           {Missed chance}
    MoveLabelForced         {Forced}
    MoveLabelBook           {Book}
    ReviewMoveWait          {Wait for the review depth}
    ReviewMovetime          {Time cap (ms)}
    ReviewCloudEval         {Cloud pre-pass}
    ReviewFromPreset        {%s (from engine preset)}
    ReviewProgress          {Reviewing position %s of %s}
    ReviewWaitForDepth      {Waiting for depth %s}
    ReviewFailed            {Review failed: %s}
    ReviewCoach             {Coach prose}
    ReviewCoachProgress     {annotating %s of %s · prose %s of %s}
    ReviewCoachStreamWaiting {Waiting for the reply...}
    ReviewWriting           {Writing the review...}
    ReviewTab               {Review}
    ReviewCoachTab          {Coach}
    ReviewCoachNoModel      {Coach prose is on, but no model is configured. Choose a provider and model on the Coach tab of Review Settings.}
    ReviewCoachKept         {Review cancelled: %s of %s coach notes were kept.}
    ReviewCoachDiscarded    {The review is complete, but the coach prose was discarded: another game was opened while the model was writing.}
    ToolsWhatThreat         {What's the threat?}
    ToolsWhatThreatTooltip  {Ask the engine what the side to move is threatening}
    WhatThreatRunning       {A threat probe is already running.}
    WhatThreatNoEngine      {No engine is configured. Choose one in Tools -> Configure Engines, or open an engine window first.}
    WhatThreatNoPosition    {There is no position to look at.}
    WhatThreatNoMove        {There is no move here to comment on. Go to a move in the game first.}
    WhatThreatFailed        {The threat probe could not run: %s}
    WhatThreatNothingForcing {%s has nothing forcing here: no move wins material or gives check.}
    ReviewVerifier          {Verifier engine}
    ReviewVerifierOff       {Off (no verification)}
    Lines                   {Lines}
    Depth                   {Depth}
    Hash                    {Hash}
}
set ::EN(ReviewCloudAdopted) {%s from the cloud}
proc tr {tag} {
    if {[info exists ::EN($tag)]} { return $::EN($tag) }
    return $tag
}
# The keys that must be in every maintained language file: the ones above that
# Scid already carried, and the review's own, which the assertion at the end of
# this file checks in every catalogue except the legacy ones.
set ::NEWKEYS {
    ReviewGameButton ReviewGameButtonTooltip ReviewMoveButton
    ReviewMoveButtonTooltip ReviewSettings ReviewSettingsTooltip
    ReviewVarLines ReviewVarCp
    ReviewReplaceMarks ReviewLabelsTab ReviewLabelsIntro
    ReviewLabelDescBest ReviewLabelDescExcellent ReviewLabelDescGood
    ReviewLabelDescInaccuracy ReviewLabelDescMistake ReviewLabelDescBlunder
    ReviewLabelDescBrilliant ReviewLabelDescGreat ReviewLabelDescMiss
    ReviewLabelDescForced ReviewLabelDescBook
    MoveLabelBest MoveLabelExcellent MoveLabelGood MoveLabelInaccuracy
    MoveLabelMistake MoveLabelBlunder MoveLabelBrilliant MoveLabelGreat
    MoveLabelMiss MoveLabelForced MoveLabelBook
    ReviewMoveWait ReviewMovetime ReviewFromPreset ReviewProgress
    ReviewWaitForDepth ReviewFailed ReviewCloudEval
    ReviewCoach ReviewCoachProgress ReviewCoachStreamWaiting ReviewWriting ReviewTab ReviewCoachTab
    ReviewCoachNoModel ReviewCoachKept ReviewCoachDiscarded
    ReviewCloudAdopted
    ToolsWhatThreat ToolsWhatThreatTooltip
    WhatThreatRunning WhatThreatNoEngine WhatThreatNoPosition
    WhatThreatNoMove
    WhatThreatFailed WhatThreatNothingForcing
    ReviewVerifier ReviewVerifierOff
}

puts "which button is live"

# One dict in, one dict out: the window asks this before it draws the bar and
# after every event that can change the answer - a new game, an engine starting
# or stopping, a pass starting, finishing or being cancelled. `reason` is for
# the log and for tests, not for the user: a disabled button keeps its tooltip.
set live [dict create game 20 engine Stockfish pass {} move e2e4]
set b [::reviewui::buttons $live]
checkEq "with a game and an engine, Game Review is live" [dict get $b review] normal
checkEq "and so is Move Comment" [dict get $b movecomment] normal
checkEq "nothing to cancel" [dict get $b cancel] disabled
checkEq "and no reason to give" [dict get $b reason] ""

set nogame [dict replace $live game 0]
checkEq "no game: Game Review is disabled" [dict get [::reviewui::buttons $nogame] review] disabled
checkEq "no game: the reason says so" [dict get [::reviewui::buttons $nogame] reason] {no game}
checkEq "no game: Move Comment is disabled too" \
    [dict get [::reviewui::buttons $nogame] movecomment] disabled

set noengine [dict replace $live engine {}]
checkEq "no engine: Game Review is disabled" \
    [dict get [::reviewui::buttons $noengine] review] disabled
checkEq "no engine: the reason says so" \
    [dict get [::reviewui::buttons $noengine] reason] {no engine}
checkEq "no engine: Move Comment is disabled" \
    [dict get [::reviewui::buttons $noengine] movecomment] disabled

# The start of the line has no move under the cursor, so there is nothing for
# Move Comment to label; the whole line can still be reviewed.
set atStart [dict replace $live move {}]
checkEq "start position: nothing to comment" \
    [dict get [::reviewui::buttons $atStart] movecomment] disabled
checkEq "start position: the game can still be reviewed" \
    [dict get [::reviewui::buttons $atStart] review] normal
checkEq "start position: no reason against the review" \
    [dict get [::reviewui::buttons $atStart] reason] ""

# At the end of the game the reader is on the last move, which is exactly the
# move Move Comment is for: it stays live there.
set atLast [dict replace $live move g1f3 game 3]
checkEq "the last move can be commented" \
    [dict get [::reviewui::buttons $atLast] movecomment] normal

puts "which move Move Comment judges"

# sc_pos location is the ply the board is on, so the move under the cursor is
# the one that produced that position: ply `here`, not `here + 1`. The pass
# searches here-1 and here, and the window's depth map is read at here-1.
set map [::review::mainLineMap [list {position startpos moves} e2e4 e7e5 g1f3]]
checkEq "the start of the line has no move to comment" \
    [::reviewui::moveCommentPly $map 0] ""
checkEq "the first move is judged at ply 1" \
    [::reviewui::moveCommentPly $map 1] 1
checkEq "the highlighted move, not the one after it" \
    [::reviewui::moveCommentPly $map 2] 2
checkEq "the last move is judged at its own ply" \
    [::reviewui::moveCommentPly $map 3] 3
checkEq "a ply past the line has no move" \
    [::reviewui::moveCommentPly $map 4] ""
checkEq "a non-numeric location has no move" \
    [::reviewui::moveCommentPly $map ""] ""

# A pass owns the engine it runs on, and the window's buttons must not start a
# second one over it. Cancel is the way out, so it is live in every pass state.
set busy [dict replace $live pass searching]
checkEq "a running pass disables Game Review" [dict get [::reviewui::buttons $busy] review] disabled
checkEq "and Move Comment, which shares the window" \
    [dict get [::reviewui::buttons $busy] movecomment] disabled
checkEq "but Cancel is live" [dict get [::reviewui::buttons $busy] cancel] normal
checkEq "with a reason" [dict get [::reviewui::buttons $busy] reason] {pass running}
checkEq "Cancel stays live while the pass writes" \
    [dict get [::reviewui::buttons [dict replace $live pass writing]] cancel] normal

# The window calls this from event handlers: a key that is missing must come
# back as a disabled button, never as an error that leaves the bar stale.
checkEq "an empty state is a disabled pair, not an error" \
    [dict get [::reviewui::buttons {}] review] disabled
checkEq "and its Cancel is disabled" [dict get [::reviewui::buttons {}] cancel] disabled

puts "what a press of Game Review asks the driver to do"

# The whole decision a press makes - which entry point the window calls and with
# which arguments - in one pure function, so it is asserted here instead of being
# read off a widget callback. A pass that searches and writes nothing is exactly
# the failure this phase is about, so the arguments are asserted one by one.
::review::reset
set preset {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {{Threads 8}}}
set base [dict create game 20 engine $preset driver 1 bookEnd 0 plies {} depth {} \
    progress {::enginewin::reviewProgress 1} notify 1]
set call [::reviewui::runCall $base]
checkEq "a review calls the driver's run, not the raw pass" \
    [dict get $call entry] ::reviewdriver::run
checkEq "on this engine, from the first move, refreshing the board at the end" \
    [dict get $call args] \
    [list $preset -bookEnd 0 -progress {::enginewin::reviewProgress 1} -notify 1]
checkEq "and there is nothing to explain" [dict get $call reason] ""
checkEq "the whole line means no -plies" \
    [expr {[lsearch -exact [dict get $call args] -plies] < 0}] 1
checkEq "and the pass's own depth means no -depth" \
    [expr {[lsearch -exact [dict get $call args] -depth] < 0}] 1

# The book's end is the caller's answer, not a constant in the window.
checkEq "a book end goes through as -bookEnd" \
    [lindex [dict get [::reviewui::runCall [dict replace $base bookEnd 7]] args] 2] 7

# Move Comment is one move, and a move it already has a depth for is searched at
# that depth: the two facts that make it a comment rather than a review.
set one [::reviewui::runCall [dict replace $base plies 3 depth 20]]
set args [dict get $one args]
checkEq "Move Comment still calls run" [dict get $one entry] ::reviewdriver::run
checkEq "with the one move to judge, at the depth it has" \
    [lrange $args [lsearch -exact $args -plies] end-4] {-plies 3 -depth 20}
checkEq "and the same engine" [lindex $args 0] $preset

# A press with nothing to review is refused here, before anything is opened:
# ::reviewdriver::run would open an engine and only then refuse.
foreach {label state want} {
    {no game}        {game 0}                  {no game}
    {no engine}      {engine {}}               {no engine}
    {no driver}      {driver 0}                {no review driver}
} {
    set s [dict replace $base {*}$state]
    set c [::reviewui::runCall $s]
    checkEq "$label: nothing is called" [dict get $c entry] ""
    checkEq "$label: and nothing is passed" [dict get $c args] {}
    checkEq "$label: but the reason is the one the window shows" [dict get $c reason] $want
}
checkEq "an empty state is a refusal, not an error" \
    [dict get [::reviewui::runCall {}] reason] {no game}

puts "the status line the driver's state maps to"

# The window no longer tracks its own token: the line is the driver's state,
# translated into the words the user reads. A run that finished says nothing -
# the labels in the game are the report - and a run that did not says why.
proc passState {state args} {
    set d [dict create state $state searched 0 total 0 written 0 failed 0 \
        errors {} reason "" restored 0]
    return [dict merge $d $args]
}
checkEq "nothing running says nothing" [::reviewui::statusText [passState idle]] ""
checkEq "a search says where it has got to" \
    [::reviewui::statusText [passState searching searched 2 total 7]] \
    {Reviewing position 2 of 7}
checkEq "before the first answer it still says how many there are" \
    [::reviewui::statusText [passState searching total 7]] \
    {Reviewing position 0 of 7}
# The engine pass is over when the write phase starts; the coach may still be
# waiting on a model. A pass that is doing useful work must say so rather than
# showing an empty line, and while the coach counts answers the line carries
# both counts - the search is over, and the reader can see how much prose is
# still to come.
checkEq "the write phase says it is writing" \
    [::reviewui::statusText [passState writing searched 7 total 7]] \
    {Writing the review...}
checkEq "and while the coach is waiting it counts both" \
    [::reviewui::statusText [passState writing searched 31 total 31 \
        coachDone 7 coachTotal 9]] \
    {annotating 31 of 31 · prose 7 of 9}
checkEq "a coach count with nothing to annotate still reads" \
    [::reviewui::statusText [passState writing coachDone 0 coachTotal 2]] \
    {annotating 0 of 0 · prose 0 of 2}
checkEq "a finished run leaves the game to speak for it" \
    [::reviewui::statusText [passState done searched 7 total 7 written 7]] ""
checkEq "a cancelled run wrote nothing and says nothing" \
    [::reviewui::statusText [passState cancelled searched 3 total 7]] ""
checkEq "a run that could not start is reported" \
    [::reviewui::statusText [passState failed reason {engine 20 is already running a pass}]] \
    {Review failed: engine 20 is already running a pass}
checkEq "a run that lost its engine is reported in the driver's words" \
    [::reviewui::statusText [passState failed reason {the engine stopped after 3 of 7 positions}]] \
    {Review failed: the engine stopped after 3 of 7 positions}
# A finished pass can still have refused a move: writeMove leaves the game where
# it found it, so the rest of the review landed and the refusal is the only thing
# the user has to be told.
checkEq "a move the game refused is reported, not swallowed" \
    [::reviewui::statusText [passState done written 3 failed 1 \
        errors {{ply 4 is not in this game}}]] \
    {Review failed: ply 4 is not in this game}
checkEq "an empty state is idle" [::reviewui::statusText {}] ""

puts "what the settings dialog holds"

# The dialog owns the rows ::reviewui::settingKeys lists. Threads, Hash, Lines
# (MultiPV), Depth and the time cap are not among them: they belong to the engine
# preset (#382, and its Limits), and a second place to hold them was the second
# copy the pass then had to choose between. The dialog shows them, read-only,
# from the preset. Nor is the cloud pre-pass switch: it moved to the engine
# configuration, where a browsing preset and a verdict preset can answer
# differently.
::review::reset
set s [::reviewui::settings]
checkEq "every Review row and Labels checkbox, in the dialog's order" [dict keys $s] \
    {var_lines var_cp replace_marks move_comment_wait diagram opening_errors opening_window tactical_exercises coach verifier write_best write_excellent write_good write_inaccuracy write_mistake write_blunder write_brilliant write_great write_miss write_forced write_book}
checkEq "a variation to write by default" [dict get $s var_lines] 1
checkEq "the coach off unless it is asked for" [dict get $s coach] 0
# The Replace option opens on: a conflicting mark is replaced by default.
checkEq "replacing conflicting marks on by default" [dict get $s replace_marks] 1
# Every label word opens on: today's game file, one untick away from quiet.
foreach key [::reviewui::labelKeys] {
    checkEq "$key on by default" [dict get $s $key] 1
}
# A retired setting is not a setting with a default of 0: the dialog must not read
# one at all, or the pass would consult a value no row can change.
checkEq "the pre-pass switch is gone from the dialog" \
    [dict exists $s cloud_eval] 0
checkEq "the retired group switches are gone too" \
    [list [dict exists $s good_labels] [dict exists $s book_labels]] {0 0}
# The verifier is off by default: today's behaviour exactly, and the labels are
# written as the search produced them.
checkEq "and no verifier engine" [dict get $s verifier] ""

set good [dict create var_lines 2 var_cp 40 replace_marks 0 \
    move_comment_wait 0 diagram 1 \
    opening_errors 1 opening_window 15 tactical_exercises 1 coach 1 verifier ""]
foreach key [::reviewui::labelKeys] { dict set good $key 0 }
checkEq "a valid dialog is stored without complaint" [::reviewui::applySettings $good] {}
checkEq "and reads straight back" [::reviewui::settings] $good
checkEq "the variation count is stored as the review's own option" \
    $::reviewopt(var_lines) 2
# A dialog dict is keyed by the dialog's own fields: one that carries a number the
# review no longer holds (an older harness, a stale dict) is ignored, not stored -
# there is nothing on the review side to store it in.
checkEq "an engine number in the dict is not a review setting" \
    [::reviewui::applySettings [dict create depth 24]] {}
checkEq "and the rest of the edit landed" [::review::get coach] 1

puts "\nthe verifier engine row"

# The row is a list of the presets this session has, Off first: Off is the
# default and the second engine is the point. The combobox shows the Off word,
# and the options file carries "" for it.
::review::reset
checkEq "the choices start with Off" [lindex [::reviewui::verifierChoices] 0] \
    {Off (no verification)}
checkEq "Off is stored as an empty setting" \
    [::reviewui::verifierValue [::reviewui::verifierOff]] ""
checkEq "a preset name is its own value" [::reviewui::verifierValue Komodo] Komodo
checkEq "and reads back as the same word" [::reviewui::verifierLabel ""] \
    [::reviewui::verifierOff]
# The verifier names an engine preset. A name this session does not have would
# open nothing and skip the second opinion silently, so it is refused. The
# presets are the session's own list (::engines(list)), the same one the engine
# window's list is drawn from.
set ::engines(list) [list \
    [list Komodo /usr/bin/komodo {} {} 0 0 {} 1 {} {}] \
    [list Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {} {}]]
set why [::reviewui::applySettings [dict create verifier "No Such Engine"]]
check "a preset that does not exist is refused" [expr {[llength $why] == 1}]
checkEq "naming it" [lindex $why 0] {no engine preset called No Such Engine}
checkEq "and the setting keeps what it had" [::review::get verifier] ""
checkEq "a preset this session has is accepted" \
    [::reviewui::applySettings [dict create verifier Komodo]] {}
checkEq "and is stored by name" [::review::get verifier] Komodo
checkEq "and reads back through ::review::verifier" [::review::verifier] Komodo
# Keep the setting naming Komodo, remove the preset from the session, and the
# accessor has to read Off rather than name an engine that cannot be opened.
set ::engines(list) [lsearch -all -inline -not -index 0 $::engines(list) Komodo]
checkEq "and the stored name is still there" [::review::get verifier] Komodo
checkEq "a setting for a preset that is gone reads as Off" [::review::verifier] ""
checkEq "Off is always accepted" \
    [::reviewui::applySettings [dict create verifier [::reviewui::verifierOff]]] {}
checkEq "and is stored as Off" [::review::get verifier] ""
unset ::engines(list)
# The dialog the next block starts from, restored: this one reset it.
checkEq "the whole dialog applies again after the verifier rows" \
    [::reviewui::applySettings $good] {}

# One refused field must not lose the others: the user pressed OK once, and a
# dialog that silently drops the whole edit is worse than a refusal.
set bad [dict create var_lines 9 var_cp 50 move_comment_wait 1]
set why [::reviewui::applySettings $bad]
checkEq "one refusal, for the one bad field" [llength $why] 1
checkEq "naming the setting and its ceiling" [lindex $why 0] {var_lines must be 0..5}
checkEq "the other fields still land" [dict get [::reviewui::settings] move_comment_wait] 1
checkEq "and the refused one keeps what it had" \
    [dict get [::reviewui::settings] var_lines] 2

# A value that is not a number is a refusal too, not an error out of the dialog.
set why [::reviewui::applySettings \
    [dict create var_lines many var_cp 0 move_comment_wait 1]]
checkEq "a nonsense number is refused by name" [lindex $why 0] \
    {var_lines must be a whole number}
checkEq "and the fields after it still land" [dict get [::reviewui::settings] var_cp] 0

# A field the dialog does not have is ignored rather than stored - threads is the
# preset's - but a setting the review really does not hold is reported, because
# that is a caller asking for something this dialog cannot deliver.
checkEq "an engine field is not a dialog field" \
    [::reviewui::applySettings [dict create threads 8]] {}

puts "the preset's read-only line"

# Lines, depth and the cap are the preset's now, so this one line is where the
# dialog says what the pass will use. The preset below states no time cap, so
# the pass is depth-bound and takes one thread whatever the preset reserves
# (docs/review-threads.md): the line shows the share the pass really takes,
# which is the only figure the reader can act on.
::review::reset
set enginecfg {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 \
    {{Threads 8 integer 1 1 128} {Hash 256 spin 16 1 4096} {MultiPV 3 spin 1 1 10}}}
set capped {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {} {depth 30 movetime 900}}
checkEq "threads, hash and the pass's numbers" \
    [::reviewui::presetLimits $enginecfg] {Threads 1/8, Hash 256 MB, Lines 3, Depth 18}
checkEq "one engine field on its own is still a line" \
    [::reviewui::presetLimits {X /x {} {} 0 0 {} 1 {{Threads 4 integer 1 1 128}}}] \
    {Threads 1/4, Lines 2, Depth 18}
checkEq "a preset that advertises nothing still shows the pass's depth" \
    [::reviewui::presetLimits {X /x {} {} 0 0 {} 1 {}}] {Lines 2, Depth 18}
checkEq "a preset with Limits shows them" \
    [::reviewui::presetLimits $capped] {Lines 2, Depth 30, Time cap (ms): 900}
# A time cap is the other half of the same rule: it does not buy the preset's
# threads back, so the note says the pass takes one of the eight it advertises.
checkEq "a time-capped preset shows the one thread the pass takes" \
    [::reviewui::presetLimits [list {*}[lrange $enginecfg 0 9] {depth 30 movetime 900}]] \
    {Threads 1/8, Hash 256 MB, Lines 3, Depth 30, Time cap (ms): 900}

# The line under the dialog's own fields: the numbers, and where they come from.
checkEq "the note says where they come from" \
    [::reviewui::presetNote $enginecfg] \
    {Threads 1/8, Hash 256 MB, Lines 3, Depth 18 (from engine preset)}
# The note is what the pass will take, not what the preset reserves: a preset of
# Threads 64 / Hash 110000 is run as 1 / 2048, because the pass is a second engine
# and the preset's full reservation would be allocated beside the window's. The
# share is shown as "share/raw" so the reader can see which number is the
# preset's.
checkEq "the note shows the pass's share of a large preset" \
    [::reviewui::presetNote {X /x {} {} 0 0 {} 1 {{Threads 64} {Hash 110000}}}] \
    {Threads 1/64, Hash 2048/110000 MB, Lines 2, Depth 18 (from engine preset)}

# engines.dat is a text file: a Limits value out of range must not reach the
# pass, so ::review::presetLimits cleans what it reads (depth <= 500,
# movetime <= 1 h) and the note falls back to the pass's own depth.
checkEq "an out-of-range stored limit is dropped" \
    [::reviewui::presetLimits {X /x {} {} 0 0 {} 1 {} {depth 100000 movetime 7200000}}] \
    {Lines 2, Depth 18}

# A pass runs at least two lines, so a preset that asks for one runs two: the
# pair says which number is the preset's, as Threads and Hash do.
checkEq "a one-line preset is shown as the pass's floor of two" \
    [::reviewui::presetLimits {X /x {} {} 0 0 {} 1 {{MultiPV 1 spin 1 1 10}}}] \
    {Lines 2/1, Depth 18}

puts "the move comment's gate"

# ::review::moveCommentPlan already decides now-or-wait (merged with #378): with
# move_comment_wait set, a comment waits until the analysis reaches the review
# depth, because a verdict written from a depth-12 result is not the verdict the
# user asked for. The window needs that decision as something it can put in the
# status line and act on, so it is handed back as one dict.
::review::reset
set st [::reviewui::moveCommentStatus 20]
checkEq "deep enough: write now" [dict get $st action] now
checkEq "and there is nothing to wait for" [dict get $st depth] ""
checkEq "too shallow: wait" [dict get [::reviewui::moveCommentStatus 12] action] wait
checkEq "and say which depth it waits for" [dict get [::reviewui::moveCommentStatus 12] depth] 18
checkEq "nothing analysed yet is a wait too" [dict get [::reviewui::moveCommentStatus ""] action] wait
checkEq "a nonsense depth is a wait, not a write" \
    [dict get [::reviewui::moveCommentStatus deep] action] wait

::review::setValue move_comment_wait 0
checkEq "with the wait turned off, write whatever the engine has" \
    [dict get [::reviewui::moveCommentStatus 4] action] now
# The depth a comment waits for is the pass's, and the pass's is the engine
# preset's: a caller that knows the preset passes its depth in (the engine window
# does), and one that does not gets what an unconfigured preset gets.
::review::setValue move_comment_wait 1
checkEq "the depth it waits for is the pass's" \
    [dict get [::reviewui::moveCommentStatus 20 24] depth] 24
checkEq "and with no preset it is the unconfigured depth" \
    [dict get [::reviewui::moveCommentStatus 12] depth] 18

# The status line is the driver's state, not a sentence about waiting: see
# statusText below, which is where every press's line comes from.

puts "the progress line"

checkEq "a pass says where it is" [::reviewui::progressText 2 7] {Reviewing position 2 of 7}
checkEq "the first position is the first" [::reviewui::progressText 0 7] {Reviewing position 0 of 7}
checkEq "a pass with no positions says nothing" [::reviewui::progressText 0 0] ""

# A failed pass has to say so, in the window, with the reason the driver or the
# board gave: an empty status line after Cancel is fine, after a failure it is a
# silent no-op.
checkEq "a failure names its reason" \
    [::reviewui::failedText {ply 12 is not in this game}] \
    {Review failed: ply 12 is not in this game}
checkEq "no reason, no failure text" [::reviewui::failedText ""] ""

# The two buttons' own labels and tooltips come from the tables above, so the
# window never holds a user-visible string.
checkEq "the Game Review button's text" [::reviewui::label ReviewGameButton] {Game Review}
checkEq "its tooltip" [::reviewui::label ReviewGameButtonTooltip] \
    {Review and label every move of the current line}
checkEq "the Move Comment button's text" [::reviewui::label ReviewMoveButton] {Move Comment}
checkEq "the settings dialog's title" [::reviewui::label ReviewSettings] {Review Settings}
foreach key {var_lines var_cp replace_marks move_comment_wait diagram coach verifier} {
    check "the $key row has a label" \
        [expr {[::reviewui::settingLabel $key] ne "" && [::reviewui::settingLabel $key] ne $key}]
}
checkEq "the replace row names what it does" \
    [::reviewui::settingLabel replace_marks] {Replace conflicting marks and assessments}
checkEq "the retired group switches have no label" \
    [list [::reviewui::settingLabel good_labels] [::reviewui::settingLabel book_labels]] [list "" ""]
checkEq "an unknown row has no label" [::reviewui::settingLabel colour] ""
# The Labels tab: eleven rows in ladder order, each a label word with a muted
# description beside it.
checkEq "the Labels tab lists eleven flags in ladder order" [join [::reviewui::labelKeys]] \
    {write_best write_excellent write_good write_inaccuracy write_mistake write_blunder write_brilliant write_great write_miss write_forced write_book}
set wantText {Best Excellent Good Inaccuracy Mistake Blunder Brilliant Great {Missed chance} Forced Book}
set gotText {}
set gotDesc {}
foreach key [::reviewui::labelKeys] {
    lappend gotText [::reviewui::labelText $key]
    lappend gotDesc [::reviewui::labelDesc $key]
}
checkEq "each checkbox is named by its label word" $gotText $wantText
checkEq "each row has its description" $gotDesc [list \
    {the top move, the engine's first choice} \
    {a slip, less than 2% winning chance lost} \
    {a slip, 2–5% winning chance lost} \
    {an error, 5–10% winning chance lost} \
    {an error, 10–20% winning chance lost} \
    {an error, 20% or more winning chance lost} \
    {a sound sacrifice, the top move and not already winning} \
    {the only move, keeps the game or saves a lost position} \
    {a winning advantage thrown away} \
    {the only legal move, no other move playable} \
    {a book move, follows the opening book}]
checkEq "the Labels tab is named" [::reviewui::label ReviewLabelsTab] {Labels}
checkEq "and its intro says what the boxes govern" \
    [::reviewui::label ReviewLabelsIntro] \
    {These choose which words the review writes into the game's move comments (Game Review, batch annotate and Move Comment alike); [%eval …] is always written; the board marks are not changed by these boxes.}

puts "the keys every maintained language file must carry"

# Scid ships one file per language, and a string that reaches only English
# leaves every other user with an English button in a translated window. The
# check is written from ::NEWKEYS so the list here cannot drift from the module,
# and the codes come from addLanguage so a new catalogue is checked without
# editing this test. The files on disk are compared with that list, so a file
# added without registering it fails loudly instead of being silently ignored.
set langDir [file join $root tcl lang]
source [file join $root tests tcl lang_registry.tcl]
set langCodes [dict create]
foreach pair [languageCatalogues $root] {
    dict set langCodes [lindex $pair 1] [lindex $pair 0]
}
# Not language files: the tools that maintain them.
set langTools {checklangs.tcl propagatelang.tcl removedeadlang.tcl removetoken.tcl}
# The legacy catalogues take no new keys (docs/TESTING.md), so they are not
# required to carry the review's.
set langLegacy [legacyCatalogues]
set langOnDisk {}
foreach f [glob -nocomplain [file join $langDir *.tcl]] {
    if {[lsearch -exact $langTools [file tail $f]] >= 0} { continue }
    lappend langOnDisk [file tail $f]
}
checkEq "every language file on disk is one this test knows the code for" \
    [lsort $langOnDisk] [lsort [dict keys $langCodes]]

proc langText {file} {
    set fh [open $file r]
    fconfigure $fh -encoding utf-8
    set text [read $fh]
    close $fh
    return $text
}

set missingAll {}
foreach file [lsort [dict keys $langCodes]] {
    if {$file in $langLegacy} { continue }
    set code [dict get $langCodes $file]
    set text [langText [file join $langDir $file]]
    set missing {}
    foreach key $::NEWKEYS {
        if {![regexp "translate $code $key \\{(.+?)\\}" $text -> word] ||
            [string trim $word] eq ""} {
            lappend missing $key
        }
    }
    check "$file carries every review key ([llength $::NEWKEYS])" [expr {![llength $missing]}] \
        "missing: $missing"
    if {[llength $missing]} { lappend missingAll $file }
}
check "no language file is missing a review key" [expr {![llength $missingAll]}] \
    "files: $missingAll"

# And the English text is the text this test asserts the labels against, so a
# label that reads "Lines" here and "MultiPV" there fails.
set english [langText [file join $langDir english.tcl]]
foreach key $::NEWKEYS {
    regexp "translate E $key \\{(.+?)\\}" $english -> word
    checkEq "english.tcl says what the label shows ($key)" $word $::EN($key)
}

# Spot checks that these are translations and not the English text a
# propagation run left behind.
regexp {translate D ReviewGameButton \{(.+?)\}} [langText [file join $langDir deutsch.tcl]] -> de
regexp {translate F ReviewMoveButton \{(.+?)\}} [langText [file join $langDir francais.tcl]] -> fr
regexp {translate M ReviewProgress \{(.+?)\}} [langText [file join $langDir chinese.tcl]] -> zh
check "german Game Review is not the English word" [expr {$de ne "Game Review"}] "got '$de'"
check "french Move Comment is not the English word" [expr {$fr ne "Move Comment"}] "got '$fr'"
check "chinese progress keeps both placeholders" \
    [expr {[llength [regexp -all -inline {%s} $zh]] == 2}] "got '$zh'"

puts "the depth a one-move comment searches at"

# Move Comment runs the same pass over one move. Which depth it uses is the
# setting's decision: with move_comment_wait on, the comment has to be the one a
# review would have written, so the pass searches at the review's depth and the
# status line says what it is waiting for. With the wait off, the analysis the
# window is already showing is good enough and nothing waits.
::review::reset
set d [::reviewui::moveCommentDepth 20]
checkEq "the analysis is deep enough: search at what it has" [dict get $d depth] 20
checkEq "and do not make the user wait" [dict get $d wait] 0
set d [::reviewui::moveCommentDepth 12]
checkEq "too shallow: search at the review's depth" [dict get $d depth] 18
checkEq "and say we are waiting" [dict get $d wait] 1
checkEq "nothing analysed: the review's depth, waiting" \
    [dict get [::reviewui::moveCommentDepth ""] depth] 18
# A preset with its own deeper limit raises the depth a review searches at
# (::review::effective), so Move Comment has to wait for that depth and search to
# it, not to the setting: one move cannot get two verdicts at two depths.
set d [::reviewui::moveCommentDepth 20 30]
checkEq "the preset's deeper floor is the depth to search" [dict get $d depth] 30
checkEq "and an analysis at 20 is not deep enough for it" [dict get $d wait] 1
set d [::reviewui::moveCommentDepth 30 30]
checkEq "at the preset's depth the comment can be written" [dict get $d depth] 30
checkEq "and nothing waits" [dict get $d wait] 0
checkEq "an empty target still means the review's own depth" \
    [dict get [::reviewui::moveCommentDepth 12] depth] 18

::review::setValue move_comment_wait 0
checkEq "with the wait off, a shallow analysis is still enough" \
    [dict get [::reviewui::moveCommentDepth 4] depth] 4
# 0 is what the depth map holds for a position whose analysis is queued and has
# not answered yet; it is not a depth to search at.
checkEq "a queued position is not a depth to search" \
    [dict get [::reviewui::moveCommentDepth 0] depth] 18
checkEq "and it does not wait for a number that is already there" \
    [dict get [::reviewui::moveCommentDepth 0] wait] 0
checkEq "and nothing waits" [dict get [::reviewui::moveCommentDepth 4] wait] 0
::review::reset

puts "the dialog's spin boxes"

# A spinbox needs bounds, and they have to agree with what ::review::setValue
# accepts: a box that offers a value the setter refuses is a dialog that cannot
# be completed. Only the review's own settings have rows now.
foreach key [concat {var_lines var_cp replace_marks move_comment_wait diagram coach} [::reviewui::labelKeys]] {
    set range [::reviewui::settingRange $key]
    check "$key has a range" [expr {[llength $range] == 2}]
    lassign $range lo hi
    set now [::review::get $key]
    check "$key's current value is inside its range" [expr {$now >= $lo && $now <= $hi}] \
        "now $now, range $range"
    check "$key's range agrees with the setter" \
        [expr {[::review::setValue $key $lo] eq "" && [::review::setValue $key $hi] eq ""}] \
        "range $range refused by setValue"
    ::review::reset
}
checkEq "an unknown row has no range" [::reviewui::settingRange colour] ""
checkEq "and the engine's numbers have no row at all" \
    [::reviewui::settingRange depth] ""
::review::reset
# The variation box follows the preset's MultiPV, which the engine window passes
# in; a caller with no preset gets the widest the setting itself allows.
checkEq "the variation box follows the preset's MultiPV" \
    [lindex [::reviewui::settingRange var_lines 3] 1] 3
checkEq "and one line means no variations at all" \
    [lindex [::reviewui::settingRange var_lines 1] 1] 0
checkEq "with no preset given it offers the widest the review can use" \
    [lindex [::reviewui::settingRange var_lines] 1] 5

puts "\nthe engine window's guards (read, not run: this harness has no Tk)"

# tcl/windows/engine.tcl cannot be loaded here, and each of these is one clause
# in a loop or a line in a <Destroy> binding. Both are invisible until the case
# they exist for happens - a window opened on the pass's own connection, or a
# window closed while its pass is still searching - so they are asserted as text.
set engineSrc [langText [file join $root tcl windows engine.tcl]]
check "a window never takes the pass's connection id" \
    [regexp {while \{\[winfo exists \.engineWin\$id\] \|\| \[::enginewin::idReserved \$id\]\}} $engineSrc]
check "and a viewer's window neither" \
    [regexp {while \{\[info exists ::enginewin::pgnviewer\(\$id\)\] \|\| \[::enginewin::idReserved \$id\]\}} $engineSrc]
check "closing a window stops its pass" \
    [regexp {catch \{ ::enginewin::reviewCancel \$id \}} $engineSrc]
check "and a new game stops any pass, whichever window started it" \
    [regexp {catch \{ ::enginewin::reviewStopAll \}} $engineSrc]
# The window no longer keeps the pass's results: ::reviewdriver::run writes them
# into the game, and ::reviewdriver::status is the only copy of the run's state.
check "the window asks what to call instead of calling the raw pass" \
    [regexp {::reviewui::runCall \$state} $engineSrc]
check "a finished run is announced by the driver's board refresh" \
    [regexp -- {progress \[list ::enginewin::reviewProgress \$id\] notify 1} $engineSrc]
check "and gives the window back when it does" \
    [regexp {::enginewin::reviewRefreshAll} $engineSrc]
check "the status line is the driver's state, not a token" \
    [regexp {::reviewui::statusText \[::reviewdriver::status\]} $engineSrc]
check "Cancel asks the driver, not a token it tracked" \
    [regexp {::reviewdriver::cancel} $engineSrc]
check "the settings dialog caps variations by the preset's MultiPV" \
    [regexp {::reviewui::settingRange \$key \$presetMpv} $engineSrc]
check "and reads that MultiPV from ::review::effective" \
    [regexp {::review::effective \$::enginewin::reviewsetcfg} $engineSrc]

puts "\nthe cloud pre-pass says how much of the pass it answered"

# A fact about the run in flight, on the status line and nowhere else: it is not
# written into the game and nothing has to be dismissed.
set st [dict create state searching searched 12 total 41 cloudAdopted 9]
check "the searching line names the cloud's share" \
    [expr {[string first "9" [::reviewui::statusText $st]] >= 0}] [::reviewui::statusText $st]
set st [dict create state searching searched 12 total 41 cloudAdopted 0]
check "a pass the cloud did not answer says nothing about it" \
    [expr {[string first "cloud" [::reviewui::statusText $st]] < 0}] [::reviewui::statusText $st]

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
