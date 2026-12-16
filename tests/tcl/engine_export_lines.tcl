# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# engine_export_lines.tcl -- the engine window's lines, added to the game.
#
#   xvfb-run -a ./scidCommunity tests/tcl/engine_export_lines.tcl
#
# Discussion #632: a variation the engine window adds should say how good it is,
# and adding the same lines twice should not stack copies of them. The procs
# under test are lifted out of tcl/windows/engine.tcl by name (it cannot be
# sourced without a live window) and run against the real game and a real text
# widget laid out like the PV pane: depth, tab, score, tab, moves.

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
set fh [open [file join $root tcl windows engine.tcl] r]
set ::lines [split [read $fh] "\n"]
close $fh

namespace eval ::enginewin {}
namespace eval ::notify {}
proc lift {name} {
    set start [lsearch -exact $::lines "proc ::enginewin::$name \{*"]
    if {$start < 0} {
        set start [lsearch -glob $::lines "proc ::enginewin::$name \{*"]
    }
    if {$start < 0} { puts "  FAIL $name is not in engine.tcl" ; incr ::fails ; return }
    set text ""
    for {set i $start} {$i < [llength $::lines]} {incr i} {
        append text [lindex $::lines $i] "\n"
        if {[info complete $text]} break
    }
    eval $text
}
foreach p {getMoves exportMoves importLine exportLines importLines markEngineLine rowEval branchUCI
           dropDuplicateVar walkInto refreshMark firstPvLine linesAsComment
           copyLinesToComment} {
    lift $p
}
proc ::undoFeature {args} {}
proc ::notify::PosChanged {args} {}
proc ::untrans {s} { return $s }

# The PV pane: one row per line, the score and first move tagged `header`, the
# moves tagged `moves`, as ::enginewin's info handler writes them.
text .pv
proc setRows {rows} {
    .pv delete 1.0 end
    set n 0
    foreach row $rows {
        lassign $row depth score first rest
        incr n
        if {$n > 1} { .pv insert end "\n" }
        .pv insert end "$depth\t"
        # The info handler's rule: a score drawn from Black's side is tagged.
        set tags header
        if {$::enginewin::m_(scoreside,1) ne "white" && $::enginewin::pv_(btm,1)} {
            lappend tags blackview
        }
        .pv insert end $score $tags
        .pv insert end "\t"
        .pv insert end $first {header moves}
        .pv insert end " $rest" moves
    }
}
set ::enginewin_lastengine(1) Stockfish
set ::enginewin::m_(scoreside,1) white
set ::enginewin::pv_(btm,1) 0

proc pgn {} { return [sc_game pgn -variations 1 -comments 1 -width 1000] }
proc body {} { return [lindex [split [string trim [pgn]] "\n"] end] }

set b [sc_base create MEMORY export_lines]
sc_base switch $b

puts "scores on the lines"

sc_game new
sc_move addSan {e4 e5 Nf3}
sc_move ply 2
setRows {
    {24/31 +0.85 2.Nc3 Nf6}
    {24/30 +0.40 2.Bc4 Nf6}
}
::enginewin::exportLines 1 .pv
checkEq "each line carries the engine and its score with the depth" [body] \
    {1.e4 e5 2.Nf3 ( 2.Nc3 {Stockfish [%eval +0.85,24]} 2...Nf6 ) ( 2.Bc4 {Stockfish [%eval +0.40,24]} 2...Nf6 ) *}
checkEq "and the board is left where it was" [sc_pos location] 2

puts "adding the same lines again"

setRows {
    {28/35 +0.71 2.Nc3 Nf6}
    {28/33 +0.52 2.Bc4 Nf6}
}
::enginewin::exportLines 1 .pv
checkEq "no copies, and each line takes the new score" [body] \
    {1.e4 e5 2.Nf3 ( 2.Nc3 {Stockfish [%eval +0.71,28]} 2...Nf6 ) ( 2.Bc4 {Stockfish [%eval +0.52,28]} 2...Nf6 ) *}

# A longer line with the same start is new analysis, not a copy.
setRows {{30/36 +0.70 2.Nc3 {Nf6 3.d4}}}
::enginewin::exportLines 1 .pv
check "a longer line from the same start is still added" \
    [string match {*2...Nf6 3.d4*} [body]] [body]

puts "the score's point of view"

# The window shows the side to move's view; Black to move, so -0.30 there is
# +0.30 for White. A mate for the side to move is a mate for Black.
set ::enginewin::m_(scoreside,1) engine
set ::enginewin::pv_(btm,1) 1
setRows {
    {20 -0.30 1...c5 Nf3}
    {20 +M3 1...d5 exd5}
}
checkEq "a side-to-move score is turned to White's" [::enginewin::rowEval .pv 1] {+0.30,20}
checkEq "a mate for Black is a negative mate" [::enginewin::rowEval .pv 2] {#-3,20}
# The rows are not redrawn when the reader switches the view, or when the
# engine moves on to a White-to-move position: they keep what they meant.
set ::enginewin::m_(scoreside,1) white
set ::enginewin::pv_(btm,1) 0
checkEq "a row keeps its view after the setting changes" [::enginewin::rowEval .pv 1] {+0.30,20}
setRows {{20 -0.30 1.d4 d5}}
checkEq "a White-view row is not flipped" [::enginewin::rowEval .pv 1] {-0.30,20}
set ::enginewin::m_(scoreside,1) engine
setRows {{20 -0.30 1.d4 d5}}
checkEq "nor is a side-to-move row with White to move" [::enginewin::rowEval .pv 1] {-0.30,20}
set ::enginewin::m_(scoreside,1) white

puts "a reader's own line is not rewritten"

sc_game new
sc_move addSan {e4 e5 Nf3}
sc_move ply 2
sc_var create
sc_move addSan Nc3
sc_pos setComment "My idea."
sc_move addSan Nf6
sc_var exit
setRows {{24 +0.85 2.Nc3 Nf6}}
::enginewin::exportLines 1 .pv
checkEq "the line is not added again, and the reader's comment stays" [body] \
    {1.e4 e5 2.Nf3 ( 2.Nc3 {My idea.} 2...Nf6 ) *}

puts "lines that were already there"

# A line added earlier by clicking the PV has no comment: Add all lines gives
# it the engine's name and score rather than leaving it bare.
sc_game new
sc_move addSan {e4 e5 Nf3}
sc_move ply 2
sc_var create
sc_move addSan Nc3
sc_move addSan Nf6
sc_var exit
setRows {{24 +0.85 2.Nc3 Nf6}}
::enginewin::exportLines 1 .pv
checkEq "a bare line takes the engine's name and score" [body] \
    {1.e4 e5 2.Nf3 ( 2.Nc3 {Stockfish [%eval +0.85,24]} 2...Nf6 ) *}

# The engine's line is the game's own continuation: the played move keeps its
# comment - a review's verdict and [%eval] - and no copy is added.
sc_game new
sc_move addSan {e4 e5 Nf3}
sc_pos setComment {[best] [%eval +0.40]}
sc_move addSan {Nc6}
sc_move ply 2
setRows {{24 +0.85 2.Nf3 Nc6}}
::enginewin::exportLines 1 .pv
checkEq "the game's own move keeps its review comment" [body] \
    {1.e4 e5 2.Nf3 {[best] [%eval +0.40]} 2...Nc6 *}

puts "clicking a line"

sc_game new
sc_move addSan {e4 e5 Nf3}
sc_move ply 2
set loc [sc_move pgn]
setRows {{24 +0.85 2.Nc3 {Nf6 3.Bc4}}}
check "a click adds the line" [::enginewin::exportMoves .pv 1.end]
checkEq "and the board goes to its end" [list [sc_pos location] [sc_var level]] {5 1}
sc_move pgn $loc
::enginewin::exportMoves .pv 1.end
checkEq "clicking it again adds no copy" [body] \
    {1.e4 e5 2.Nf3 ( 2.Nc3 Nf6 3.Bc4 ) *}
checkEq "and walks into the line that is there" \
    [list [sc_pos location] [sc_var level] [sc_game info previousMoveUCI]] {5 1 f1c4}

# At the end of the game the first click extends it (Scid's convention); a
# second click is the main line's own continuation, not a new variation.
sc_game new
sc_move addSan {e4 e5}
sc_move end
set loc [sc_move pgn]
setRows {{24 +0.30 2.Nf3 {Nc6}}}
::enginewin::exportMoves .pv 1.end
checkEq "at the end the line continues the game" [body] {1.e4 e5 2.Nf3 Nc6 *}
sc_move pgn $loc
::enginewin::exportMoves .pv 1.end
checkEq "and a second click does not copy it as a variation" [body] {1.e4 e5 2.Nf3 Nc6 *}
checkEq "it walks to its end instead" [sc_pos location] 4

puts "right-click: the lines into the comment"

sc_game new
sc_move addSan {e4 e5 Nf3}
sc_move ply 2
set ::enginewin::m_(scoreside,1) white
set ::enginewin::pv_(btm,1) 0
set ::enginewin::pv_(pos,1) "position startpos moves e2e4 e7e5"
setRows {
    {24/31 +0.85 2.Nc3 {Nf6 3.Bc4}}
    {24/30 +M3 2.Bc4 Nf6}
}
check "a right-click on the searched position copies" [::enginewin::copyLinesToComment 1 .pv]
checkEq "one row per line, with depth and score" [sc_pos getComment] \
    "(d24) +0.85: 2.Nc3 Nf6 3.Bc4\n(d24) #3: 2.Bc4 Nf6"
sc_pos setComment "my note"
::enginewin::copyLinesToComment 1 .pv
checkEq "a comment already there is kept, the lines follow it" [sc_pos getComment] \
    "my note\n(d24) +0.85: 2.Nc3 Nf6 3.Bc4\n(d24) #3: 2.Bc4 Nf6"
# History below the live block (no header tag) is not copied.
.pv insert end "\n20\t+0.50\t2.d4 d5"
sc_pos setComment ""
::enginewin::copyLinesToComment 1 .pv
checkEq "only the newest block is copied" [llength [split [sc_pos getComment] "\n"]] 2
set before [sc_pos getComment]
sc_move ply 3
sc_pos setComment ""
check "on another position nothing is copied" \
    [expr {![::enginewin::copyLinesToComment 1 .pv] && [sc_pos getComment] eq ""}]
sc_move ply 2
checkEq "and the searched move's comment is untouched" [sc_pos getComment] $before

puts "the Lichess cloud-eval window's buttons"

# The window's own code, with the real UCI-to-SAN conversion; only the pieces
# of the full program it draws with are stubbed.
namespace eval ::board {
    variable squareIndex {}
    foreach r {1 2 3 4 5 6 7 8} {
        foreach f {a b c d e f g h} { lappend squareIndex $f$r }
    }
}
proc ::board::sq {sqname} { return [lsearch -exact $::board::squareIndex $sqname] }
if {[info commands ::tr] eq ""} { proc ::tr {key} { return $key } }
proc ::themeScoreColor {args} { return black }
namespace eval ::utils::tooltip {}
if {[info commands ::utils::tooltip::Set] eq ""} {
    proc ::utils::tooltip::Set {w text} { set ::tooltipOf($w) $text }
}
foreach img {tb_eng_addbestmove tb_eng_addlines} {
    if {[lsearch -exact [image names] ::icon::$img] < 0} {
        image create photo ::icon::$img -width 16 -height 16
    }
}
source [file join $root tcl tools uci_format.tcl]
source [file join $root tcl tools lichess_eval.tcl]

checkEq "a Lichess score becomes an \[%eval\] with the depth" \
    [::lichess_eval::evalValue 85 "" 42] {+0.85,42}
checkEq "a mate keeps its sign, White's view" \
    [::lichess_eval::evalValue "" -2 42] {#-2,42}

sc_game new
sc_move addSan {e4 e5}
set lw .lichessEvalResult
toplevel $lw
ttk::frame $lw.content
::lichess_eval::displayResult $lw \
    {{"fen":"x","depth":42,"pvs":[{"moves":"g1f3 b8c6 f1b5","cp":31},{"moves":"b1c3 g8f6","cp":18}]}} \
    [sc_pos fen]
check "the window has the two Add buttons" \
    [expr {[winfo exists $lw.buttons.addmove] && [winfo exists $lw.buttons.addlines]}]
checkEq "with the engine window's icons" \
    [list [$lw.buttons.addmove cget -image] [$lw.buttons.addlines cget -image]] \
    {::icon::tb_eng_addbestmove ::icon::tb_eng_addlines}
$lw.buttons.addlines invoke
# At the end of the game the best line continues it, as in the engine window.
checkEq "Add All Variations adds each line, marked Lichess with its score" [body] \
    {1.e4 e5 2.Nf3 {Lichess [%eval +0.31,42]} ( 2.Nc3 {Lichess [%eval +0.18,42]} 2...Nf6 ) 2...Nc6 3.Bb5 *}
checkEq "and the board stays where it was" [sc_pos location] 2
$lw.buttons.addlines invoke
checkEq "pressing it again adds no copies" [llength [regexp -all -inline Lichess [body]]] 2
# Add Move is a move entered on the board: addMoveUCI, which a game against
# the engine hears, not an import. The stub records it and plays it.
set ::uciPlayed {}
proc ::addMoveUCI {m} { lappend ::uciPlayed $m ; ::ucifmt::sc_move_add $m ; return 1 }
$lw.buttons.addmove invoke
checkEq "Add Move enters the best line's first move" $::uciPlayed g1f3
checkEq "and the board follows it" \
    [list [sc_pos location] [sc_game info previousMoveNT]] {3 Nf3}
namespace eval ::finishgame {}
set ::finishgame::active 1
sc_move back
$lw.buttons.addmove invoke
checkEq "nothing is entered while a finish pass plays the game" $::uciPlayed g1f3
set ::finishgame::active 0
sc_move forward
set before [body]
$lw.buttons.addlines invoke
checkEq "on another position the buttons add nothing" [body] $before
sc_game new
sc_move addSan {d4}
destroy $lw.result $lw.buttons
::lichess_eval::displayResult $lw \
    {{"depth":30,"pvs":[{"moves":"d7d5 c2c4","mate":-4}]}} [sc_pos fen]
$lw.buttons.addlines invoke
checkEq "a line from Black's move is numbered and marked" [body] \
    {1.d4 d5 {Lichess [%eval #-4,30]} 2.c4 *}
destroy $lw

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
