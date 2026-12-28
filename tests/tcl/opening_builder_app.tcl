# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# opening_builder_app.tcl -- the Opening Builder against a real database: a
# small base generated here, the tree provider's filters and counts, the
# theory set, a transposition the database really has, and the lines written
# into the open game. It needs the sc_* commands, so it runs inside the built
# application:
#
#   xvfb-run -a scidCommunity tests/tcl/opening_builder_app.tcl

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
foreach f {utils/chessboard.tcl tools/move_labels.tcl tools/lichess_eval.tcl tools/review_cloud.tcl
           windows/book.tcl tools/opening_builder_core.tcl tools/opening_builder.tcl
           tools/opening_builder_ui.tcl} {
    source -encoding utf-8 [file join $root tcl $f]
}

# The movetext of the current game, on one line.
proc body {} {
    set pgn [string map {"\n\n" \x01} [sc_game pgn -comments 1 -variations 1 -tags 1 -width 10000]]
    return [string trim [string map {"\n" " "} [lindex [split $pgn \x01] 1]]]
}
# The current game after a result is written into it. The game is put back.
proc bodyWith {res} {
    sc_game undoPoint
    ::obuilder::tree::writeGame $res
    set text [body]
    sc_game undo
    return $text
}

set tmp [file join [expr {[info exists ::env(TEMP)] ? $::env(TEMP) : "/tmp"}] obuilder_app_[pid]]
file delete -force $tmp
file mkdir $tmp

# ----------------------------------------------------------- the database --
# n games of each line: {n whiteElo blackElo year result moves}
set lines {
    {10 2500 2400 2024 1-0     {e4 e5 Nf3 Nc6 Bb5 a6}}
    {4  2500 2400 2024 1/2-1/2 {e4 e5 Nf3 Nc6 Bc4 Bc5}}
    {6  2450 2450 2023 0-1     {e4 c5 Nf3 d6 d4 cxd4}}
    {3  2400 2400 2022 1-0     {Nf3 c5 e4 d6 d4 cxd4}}
    {2  2400 2300 2021 1-0     {e4 e6 d4 d5}}
    {8  1800 1800 2024 1-0     {d4 d5 c4 e6}}
    {1  2600 2500 2025 1-0     {e4 a6 d4 b5}}
}
set pgn ""
set g 0
foreach l $lines {
    lassign $l n we be year res moves
    for {set i 0} {$i < $n} {incr i} {
        incr g
        append pgn "\[Event \"T\"\]\n\[Site \"?\"\]\n\[Date \"$year.01.0[expr {$i % 9 + 1}]\"\]\n"
        append pgn "\[Round \"$g\"\]\n\[White \"W$g\"\]\n\[Black \"B$g\"\]\n"
        append pgn "\[Result \"$res\"\]\n\[WhiteElo \"$we\"\]\n\[BlackElo \"$be\"\]\n\n"
        set mv ""
        set k 0
        foreach san $moves {
            if {$k % 2 == 0} { append mv "[expr {$k / 2 + 1}]. " }
            append mv "$san "
            incr k
        }
        append pgn "$mv$res\n\n"
    }
}
set fd [open [file join $tmp games.pgn] w]
puts -nonewline $fd $pgn
close $fd
set b [sc_base create SCID5 [file join $tmp base]]
lassign [sc_base import $b [file join $tmp games.pgn]] count errors
checkEq "the games were imported" $count $g
sc_base switch $b
sc_game new

# --------------------------------------------------------------- provider --
puts "provider"
set p [::obuilder::params tournament {color w theoryElo 2300 trendYears 3}]
::obuilder::tree::begin $b [sc_pos fen] $p 2025
checkEq "the root holds every game" [::obuilder::tree::count {}] $g
checkEq "a node counts the games through it" [::obuilder::tree::count {e4 e5}] 14
checkEq "... and further down" [::obuilder::tree::count {e4 e5 Nf3 Nc6 Bb5}] 10
set ms [::obuilder::tree::moves {} all]
checkEq "the root's moves" [lsort [lmap m $ms {dict get $m san}]] {Nf3 d4 e4}
set e4 [lsearch -inline -index 1 $ms e4]
checkEq "a move carries its games" [dict get $e4 games] 23
checkEq "... its UCI" [dict get $e4 uci] e2e4
check "... and the FEN after it" [string match "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq*" [dict get $e4 fen]] [dict get $e4 fen]
set th [::obuilder::tree::moves {} theory]
checkEq "the theory set drops the 1800 games" [lsort [lmap m $th {dict get $m san}]] {Nf3 e4}
::obuilder::tree::begin $b [sc_pos fen] [::obuilder::params tournament {color w oppElo 1800}] 2025
checkEq "... unless the opponents are rated 1800" \
    [lsort [lmap m [::obuilder::tree::moves {} theory] {dict get $m san}]] {Nf3 d4 e4}
::obuilder::tree::begin $b [sc_pos fen] $p 2025
set rc [::obuilder::tree::moves {} recent]
checkEq "the recent set keeps the last trendYears years" \
    [lsort [lmap m $rc {list [dict get $m san] [dict get $m games]}]] {{e4 21}}
set w [lsearch -inline -index 1 [::obuilder::tree::moves {e4 e5 Nf3 Nc6} all] Bb5]
set gs [::obuilder::tree::model {e4 e5 Nf3 Nc6 Bb5 a6}]
checkEq "model games: every win is a candidate" [llength $gs] 10
checkEq "... with what the choice looks at" [dict remove [lindex $gs 0] white black] \
    {welo 2500 belo 2400 date 2024.01.09 result 1-0 moves 3}
checkEq "... and every draw, written as in a game's header" \
    [lsort -unique [lmap g [::obuilder::tree::model {e4 e5 Nf3 Nc6 Bc4 Bc5}] { dict get $g result }]] 1/2-1/2
checkEq "a game my side lost is no candidate" [::obuilder::tree::model {e4 c5 Nf3 d6 d4 cxd4}] {}
checkEq "the results come as White, draws, Black" [list [dict get $w w] [dict get $w d] [dict get $w l]] {10 0 0}
set fens [::obuilder::tree::line {e4 e5} 3]
checkEq "line follows the most played moves" [llength $fens] 3
check "... and ends after 3.Bb5" [string match "r1bqkbnr/pppp1ppp/2n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R b*" [lindex $fens end]] [lindex $fens end]
::obuilder::tree::finish
check "finish releases the state" [expr {![::obuilder::tree::isOpen]}]

# The replies come from the recent games of opponents around oppElo: Black's
# Elo for a White repertoire.
foreach {elo path want} {
    2400 e4 {{a6 1} {c5 6} {e5 14}}
    2200 e4 {{e5 14}}
    1800 {} {{d4 8}}
    0    {} {{d4 8} {e4 21}}
} {
    set p [::obuilder::params tournament [list color w theoryElo 2300 trendYears 3 oppElo $elo]]
    ::obuilder::tree::begin $b [sc_pos fen] $p 2025
    checkEq "the replies of opponents around $elo" \
        [lsort [lmap m [::obuilder::tree::moves $path current] {list [dict get $m san] [dict get $m games]}]] $want
    checkEq "... beside those of 2400 and more" \
        [lmap m [::obuilder::tree::moves {} strong] {list [dict get $m san] [dict get $m games]}] {{e4 21} {Nf3 3}}
    ::obuilder::tree::finish
}
set p [::obuilder::params tournament {color w theoryElo 2300 trendYears 3}]

# The node filters are rebuilt from an ancestor once the oldest are dropped.
set ::obuilder::tree::MAX_FILTERS 2
::obuilder::tree::begin $b [sc_pos fen] $p 2025
foreach path {{e4} {e4 e5} {e4 e5 Nf3} {e4 e5 Nf3 Nc6} {d4}} { ::obuilder::tree::count $path }
checkEq "only MAX_FILTERS node filters are held" [llength $::obuilder::tree::S(lru)] 2
checkEq "a dropped node is searched again" [::obuilder::tree::count {e4 e5}] 14
::obuilder::tree::finish
set ::obuilder::tree::MAX_FILTERS 48

# ------------------------------------------------------------------- book --
puts "book"
set p [::obuilder::params tournament [list color w theoryElo 2300 book [file join $root books gm2600.bin]]]
::obuilder::tree::begin $b [sc_pos fen] $p 2025
set bk [::obuilder::tree::book {}]
set e4 [lsearch -inline -index 1 $bk e4]
check "a Polyglot book answers at the root, with a numeric weight" \
    [expr {$e4 ne "" && [string is double -strict [dict get $e4 weight]] && [dict get $e4 weight] > 0}] $bk
checkEq "... as a .bin book" [dict get $e4 kind] bin
check "... with the FEN after the move" [string match "*4P3*" [dict get $e4 fen]]
::obuilder::tree::finish

# The books the dialog offers; it starts from the first.
set scidShareDir $root
set scidBooksDir [file join $tmp obuilder-books]
file mkdir $scidBooksDir
checkEq "without a book of one's own, the one that comes with the program" \
    [lmap f [::obuilder::ui::books] { file tail $f }] Elo2400.bin
foreach f {mine.obr a.bin} { close [::open [file join $scidBooksDir $f] w] }
checkEq "... after an OBR, which judges the moves" \
    [lmap f [::obuilder::ui::books] { file tail $f }] {mine.obr Elo2400.bin a.bin}
set ::book::currentBook1 gone.obr
checkEq "... but not one the Book window had and is no longer there" \
    [file tail [lindex [::obuilder::ui::books] 0]] mine.obr
unset ::book::currentBook1
file delete -force $scidBooksDir
set scidBooksDir [file join $root books]
checkEq "... and once, when it is in the books folder too" \
    [llength [lsearch -all [::obuilder::ui::books] *Elo2400.bin]] 1
unset scidShareDir scidBooksDir

# An OBR book through the real provider code, with sc_book's answer
# recorded: 1.e4 green (0x80), 1.d4 !? (blue), 1.f3 red (0x40).
rename sc_book sc_book_real
proc sc_book {op args} {
    switch -- $op {
        load - close { return }
        obrmoves {
            return {0 {100 40 30 30 2400 2400 0} {
                {e4 0 0 1 55.0 60 30 18 12 2400 2420 128}
                {d4 5 0 1 54.0 30 15 9 6 2400 2410 128}
                {f3 0 0 1 30.0 10 2 2 6 2200 2100 64}}}
        }
    }
    return [sc_book_real $op {*}$args]
}
set p [::obuilder::params tournament [list color w theoryElo 2300 book x.obr]]
::obuilder::tree::begin $b [sc_pos fen] $p 2025
set bk [::obuilder::tree::book {}]
checkEq "OBR colours from the recommendation and the NAG" \
    [lmap r $bk { list [dict get $r san] [dict get $r colour] [dict get $r nag] }] {{e4 green 0} {d4 blue 5} {f3 red 0}}
::obuilder::tree::finish
rename sc_book {}
rename sc_book_real sc_book

# ------------------------------------------------------- cloud evaluation --
# Replies in the shape of lichess.org/api/cloud-eval, served by a stand-in
# for the transport so that no request leaves the machine. The first was
# recorded on 2026-12-19 (pvs cut to two); the others are written for the
# test.
puts "cloud evaluation"
set ::cloudReplies [dict create \
    "r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq -" \
    {{"fen":"r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3","knodes":1,"depth":40,"pvs":[{"moves":"f1b5 g8f6","cp":22},{"moves":"f1c4 g8f6","cp":19}]}} \
    "rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq -" \
    {{"fen":"x","depth":50,"pvs":[{"moves":"g1f3 b8c6","cp":-35},{"moves":"b1c3 g8f6","cp":-40}]}} \
    "rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq -" \
    {{"fen":"x","depth":45,"pvs":[{"moves":"b8c6 f1b5","cp":60}]}}]
set ::cloudAsked {}
set ::cloudMode recorded
rename ::lichess_eval::cloudEvalAsync ::lichess_eval::cloudEvalAsync_real
proc ::lichess_eval::cloudEvalAsync {fen variant mpv callback {group eval}} {
    lappend ::cloudAsked [::obuilder::fenKey $fen]
    set key [::obuilder::fenKey $fen]
    if {$::cloudMode eq "offline"} {
        after 5 [list {*}$callback 0 "" "Could not resolve host"]
    } elseif {[dict exists $::cloudReplies $key]} {
        after 5 [list {*}$callback 1 [dict get $::cloudReplies $key]]
    } else {
        after 5 [list {*}$callback 1 {{"error":"No cloud evaluation available for that position"}}]
    }
    return stub
}
set f3 "r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3"
set ev [::obuilder::tree::evalFen $f3]
checkEq "an evaluation for the side to move, with its lines" [dict get $ev pvs] {{f1b5 22 {f1b5 g8f6}} {f1c4 19 {f1c4 g8f6}}}
set ev [::obuilder::tree::evalFen "rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2"]
checkEq "White's view turned to the mover's (White to move: kept)" [lindex [dict get $ev pvs] 0] {g1f3 -35 {g1f3 b8c6}}
checkEq "a position Lichess does not hold is empty" [::obuilder::tree::evalFen "8/8/8/8/8/8/k7/K7 w - - 0 1"] ""
set n [llength $::cloudAsked]
::obuilder::tree::evalFen $f3
checkEq "answers are cached by position" [llength $::cloudAsked] $n
checkEq "a UCI move is played as SAN" [::obuilder::tree::play $f3 f1b5] \
    {Bb5 {r1bqkbnr/pppp1ppp/2n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R b KQkq - 3 3}}
checkEq "an illegal one is refused" [::obuilder::tree::play $f3 e1e5] ""
# Waits until the provider can send a request at once.
proc cloudIdle {} {
    while {$::obuilder::tree::evBusy} { vwait ::obuilder::tree::evBusy }
    while {$::obuilder::tree::evResting} { vwait ::obuilder::tree::evResting }
}
# The pause between requests holds also when each is waited for in turn.
cloudIdle
set t0 [clock milliseconds]
foreach k {q r} { ::obuilder::tree::evalFen "8/8/8/8/8/3${k}4/8/K7 w - - 0 1" }
set took [expr {[clock milliseconds] - $t0}]
check "two evaluations in turn keep the pause between them" \
    [expr {$took >= $::obuilder::tree::EVAL_GAP_MS}] "$took ms"
cloudIdle
# A prefetch in flight fails while another position waits in the queue: the
# wait ends with it, not at the timeout.
set ::cloudMode offline
::obuilder::tree::prefetch "8/8/8/8/8/8/1k6/K7 w - - 0 1"
set t0 [clock milliseconds]
checkEq "a request lost to another's failure is down" [::obuilder::tree::evalFen "8/8/8/8/8/8/2k5/K7 w - - 0 1"] down
check "without waiting for the timeout" [expr {[clock milliseconds] - $t0 < 2000}]
set ::cloudMode recorded
set ::obuilder::tree::evDown 0

# The build with the evaluation on: the line ends get an evaluation NAG.
set p [::obuilder::params tournament {color w theoryElo 2300 pCutoff 0.1 minGames 2 minGamesMine 2 maxPly 3}]
set res [::obuilder::tree::run $b $p]
set body [bodyWith $res]
check "a line ends with the evaluation's NAG (+0.6 for White)" [string match {*2.Nf3 $14 *} $body] $body

# The build is over, by Cancel or not: what is still queued is not asked for.
# The build above may have left a request in flight or its pause running, which
# would hold back the first one here.
cloudIdle
set ::cloudAsked {}
sc_game new
::obuilder::tree::begin $b [sc_pos fen] $p
foreach k {k q r} { ::obuilder::tree::prefetch "8/8/8/8/8/8/3${k}4/K7 w - - 0 1" }
::obuilder::tree::finish
after 1000 { set ::waited 1 }
vwait ::waited
checkEq "a build that ended asks Lichess nothing more" [llength $::cloudAsked] 1

# Offline: the build still ends, says so, and stops asking.
set ::cloudMode offline
array unset ::obuilder::tree::EV
set ::cloudAsked {}
set res [::obuilder::tree::run $b $p]
checkEq "offline: the build ends" [dict get $res status] done
check "... with a note" [expr {[lsearch -index 0 [dict get $res notes] EvalDown] >= 0}] [dict get $res notes]
checkEq "... after one request" [llength $::cloudAsked] 1
rename ::lichess_eval::cloudEvalAsync {}
rename ::lichess_eval::cloudEvalAsync_real ::lichess_eval::cloudEvalAsync
array unset ::obuilder::tree::EV

# ------------------------------------------------------------------ build --
puts "build"
# The rest runs without the cloud evaluation (it was checked above).
set p [::obuilder::params tournament {color w theoryElo 2300 pCutoff 0.1 minGames 2 minGamesMine 2 cloudEval 0 replyStats 0}]
sc_game new
set res [::obuilder::tree::run $b $p]
checkEq "the build ends" [dict get $res status] done
check "the build leaves the user's game untouched" [expr {[sc_game moves] eq "" && ![sc_game altered]}]
checkEq "the skeleton" [bodyWith $res] \
    {1.e4 e5 ( 1...c5 2.Nf3 d6 3.d4 cxd4 ) 2.Nf3 Nc6 3.Bb5 a6 {W9 2500 - B9 2400, 2024 1-0 (3)} *}
# 1...e6 (2 of 23 games, p 0.087) stays under the cutoff; 1...a6 under
# minGames. Only the main line has a model game: 3...cxd4 was a Black win.

# The transposition: with 1.Nf3 as White's second choice (p 0.5, built
# before 1.e4 c5 at p 0.26), 1.Nf3 c5 2.e4 reaches the position of 1.e4 c5
# 2.Nf3. It was built first, but the main move's line develops it.
set p [::obuilder::params tournament {color w theoryElo 2300 pCutoff 0.1 minGames 2 minGamesMine 2 myAlternatives 1 altFactor 0.5 cloudEval 0 replyStats 0}]
set res [::obuilder::tree::run $b $p]
set body [bodyWith $res]
check "the second road is marked as a transposition" [string match {*( 1.Nf3 c5 2.e4 \{-> 2...d6 3.d4 cxd4\} )*1...c5 2.Nf3 d6*} $body] $body

# Sharp prefers Bb5 (10 decisive games) to Bc4 (4 draws) anyway; Solid finds
# no exchange within the look-ahead and says it fell back.
set p [::obuilder::params tournament {color w theoryElo 2300 pCutoff 0.1 minGames 2 minGamesMine 2 style solid cloudEval 0 replyStats 0}]
set res [::obuilder::tree::run $b $p]
check "a style that finds nothing leaves a note" [expr {[llength [dict get $res notes]] == 1}] [dict get $res notes]

# A root after moves: the search starts there and the moves go on from it.
sc_move addSan e4
sc_move addSan e5
set p [::obuilder::params tournament {color w theoryElo 2300 pCutoff 0.1 minGames 2 minGamesMine 2 cloudEval 0 replyStats 0}]
set res [::obuilder::tree::run $b $p]
checkEq "the tree goes on from the root" [bodyWith $res] {1.e4 e5 2.Nf3 Nc6 3.Bb5 a6 {W9 2500 - B9 2400, 2024 1-0 (3)} *}
# The model game: of the ten 1-0 games after 3.Bb5 a6 (all 2500 - 2400, same
# year), the most recent date wins the tie: W9 played on 2024.01.09.
set rootP [dict get [dict get [dict get $res nodes] 0] games]
checkEq "the root counts only the games that reach it" $rootP 14

# ----------------------------------------------------------- the open game --
puts "the open game"
# The dialog's part that writes, on the real game commands; only what
# redraws the windows is left out.
namespace eval ::notify { proc PosChanged {args} {} }
proc updateMainGame {} {}
proc tr {key} { return $key }
proc undoFeature {action} {
    if {$action eq "save"} { sc_game undoPoint } else { sc_game undo }
}
proc place {} { return [list [sc_game moves] [sc_var level] [sc_pos fen]] }
proc startGame {pgn} {
    sc_game new
    sc_game import $pgn
    sc_move start
}
set line {W9 2500 - B9 2400, 2024 1-0 (3)}
set p [::obuilder::params tournament {color w theoryElo 2300 pCutoff 0.1 minGames 2 minGamesMine 2 cloudEval 0 replyStats 0}]

# In a variation the user played: 2.d4 is the choice, the build goes below it.
startGame "\[White \"Me\"\]\n\n1.e4 e5 (1...c5 2.Nc3 \$1 {Mine} Nc6) 2.Bc4 Nf6 *"
sc_move forward 1
sc_var moveInto 0
set at [place]
set before [body]
set res [::obuilder::tree::run $b $p]
check "it is written" [::obuilder::ui::addToGame $res {}]
checkEq "in a variation, its moves become variations of what is there" [body] \
    {1.e4 e5 ( 1...c5 2.Nc3 $1 {Mine} ( 2.Nf3 d6 3.d4 cxd4 ) 2...Nc6 ) 2.Bc4 Nf6 *}
checkEq "the current position stays" [place] $at
checkEq "a game with a header keeps it" [list [sc_game tags get White] [sc_game tags get Event]] {Me {}}
set after [body]
::obuilder::ui::addToGame $res {}
checkEq "a second time adds nothing" [body] $after
sc_game undo
sc_game undo
checkEq "one Undo takes a build back" [body] $before
sc_game redo
checkEq "... and Redo gives it back" [body] $after

# The build does not look at the moves after the position.
startGame "1.e4 e5 (1...a6 2.a3) 2.Bc4 (2.f4 exf4) 2...Nf6 *"
set full [::obuilder::tree::run $b $p]
sc_game new
checkEq "a full game and an empty one give the same build" $full [::obuilder::tree::run $b $p]

# Known moves are followed, also into a variation, and keep their notes.
startGame "1.d4 (1.e4 \$6 {My note} e5 2.Nf3) 1...d5 *"
::obuilder::tree::writeGame $full
checkEq "the moves there are followed, the missing ones added" [body] \
    "1.d4 ( 1.e4 \$6 {My note} 1...e5 ( 1...c5 2.Nf3 d6 3.d4 cxd4 ) 2.Nf3 Nc6 3.Bb5 a6 {$line} ) 1...d5 *"
# A comment goes after the user's, a symbol only where there is none.
startGame "1.e4 {My note} e5 \$2 *"
sc_move forward 2
foreach {op arg} {comment Theirs nag 14 comment Theirs} { ::obuilder::tree::sink $op $arg }
sc_move back
::obuilder::tree::sink comment Theirs
::obuilder::tree::sink nag 14
checkEq "notes and symbols of the user stay" [body] {1.e4 $14 {My note; Theirs} 1...e5 $2 {Theirs} *}

# A line that transposes into the game is still written where it was built.
startGame "1.e4 (1.Nf3 c5) 1...c5 2.Nf3 d6 *"
sc_var moveInto 0
sc_move forward 1
::obuilder::tree::writeGame [::obuilder::tree::run $b $p]
checkEq "a line that transposes stays where it was built" [body] \
    {1.e4 ( 1.Nf3 c5 2.e4 d6 3.d4 cxd4 {W23 2400 - B23 2400, 2022 1-0 (3)} ) 1...c5 2.Nf3 d6 *}

# A game that starts from a set-up position.
sc_game new
sc_game startBoard "rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2"
set res [::obuilder::tree::run $b $p]
::obuilder::tree::writeGame $res
checkEq "a set-up position" [body] "2.Nf3 Nc6 3.Bb5 a6 {$line} *"

# A game without a header gets the build's.
sc_game new
sc_move addSan e4
::obuilder::ui::addToGame [::obuilder::tree::run $b $p] {}
checkEq "a game without a header is named" [list [sc_game tags get Event] [sc_game tags get Black] \
    [sc_game tags get Extra]] [list "White/Main lines/Tournament" "1.e4" "Annotator \"Opening Builder\"\n"]
sc_game undo
checkEq "... and Undo takes that back too" [sc_game tags get Event] ""

# The opening's name from inside a variation without a named position: the
# search goes on along the line the variation leaves. The limit on sc_move
# makes a search that never ends fail instead of hanging.
sc_eco read [file join $root scid.eco]
sc_game new
foreach m {e4 e5 Nf3 Nc6 Bb5 a6 Ba4 Nf6 O-O Be7 Re1 b5 Bb3 d6 c3 O-O h3} { sc_move addSan $m }
set named [sc_game info ECO]
foreach m {Na5 Bc2 c5 a3 h6 a4 g6 Na3 Kg7 Kh1 Rb8} { sc_move addSan $m }
sc_move back
sc_var create
sc_move addSan Ra7
set place [sc_pos location]
rename sc_move sc_moveReal
set steps 0
proc sc_move {args} {
    if {[incr ::steps] > 100} { error "no end" }
    return [sc_moveReal {*}$args]
}
set found [::obuilder::ui::openingName]
rename sc_move {}
rename sc_moveReal sc_move
check "the line has a named position" [expr {$named ne ""}]
check "the opening is found from a variation" [expr {$found ne "" && $steps <= 100}] "'$found' after $steps steps"
checkEq "... and the game stays where it was" [sc_pos location] $place

# The fractions of Advanced: 5 for 5 % would leave the file empty.
checkEq "a share above 1 cannot be typed" [lmap v {"" . .5 0.05 1 1.5 5} { ::obuilder::ui::validNumber $v real }] \
    {1 1 1 1 1 0 0}

# A build that cannot be written leaves the game as it was.
sc_game new
sc_move addSan e4
set res [::obuilder::tree::run $b $p]
set before [body]
proc tk_messageBox {args} { set ::shown $args }
rename ::obuilder::ui::nameGame nameGame_real
proc ::obuilder::ui::nameGame {params} { error "no room" }
checkEq "an error is reported" [::obuilder::ui::addToGame $res {}] 0
check "... in a message" [string match "*no room*" $::shown] $::shown
checkEq "... and nothing stays in the game" [body] $before
rename ::obuilder::ui::nameGame {}
rename nameGame_real ::obuilder::ui::nameGame

# The whole of Build: the dialog is gone before the search starts, and what
# came of it is said over the board.
sc_game new
sc_move addSan e4
toplevel $::obuilder::ui::W
set shown ""
set during ""
proc progressWindow {args} { set ::during [winfo exists $::obuilder::ui::W] }
proc closeProgressWindow {args} { set ::focused {} }
rename focus focusReal
proc focus {args} { set ::focused $args }
proc changeProgressWindow {args} {}
proc progressCallBack {args} { return $::goOn }
namespace eval ::pgn { proc showNotice {msg {ms 0}} { set ::shown $msg } }
array set ::progressCanvas {cancel 0}
set goOn 1
array set ::obuilder::ui::opt [list base $b cloudEval 0 color w book ""]
::obuilder::ui::loadPreset tournament
set ::obuilder::ui::opt(minGames) 2
set ::obuilder::ui::opt(minGamesMine) 2
::obuilder::ui::run
checkEq "the dialog closes when the build starts" $during 0
checkEq "the outcome is shown" $shown ObuilderSummary
# At times no window had the keyboard then, and Ctrl+Z did nothing.
checkEq "the board gets the keyboard" $focused {-force .main.board}
check "... and the lines are in the game" [string match "*2.Nf3*" [body]] [body]
sc_game undo
set before [body]
set ::progressCanvas(cancel) 1
::obuilder::ui::run
checkEq "Cancel is said too" $shown ObuilderCancelled
checkEq "... and adds nothing" [body] $before
set ::progressCanvas(cancel) 0
rename focus {}
rename focusReal focus
foreach name {progressWindow closeProgressWindow changeProgressWindow progressCallBack} { rename $name {} }

# A search pumps events while it runs, and a window may borrow the game then.
sc_game new
sc_move addSan e4
set borrowed 0
proc progressCallBack {done args} {
    if {$done eq "init"} { return 1 }
    incr ::borrowed
    sc_game push copyfast
    sc_game pop
    return 1
}
::obuilder::tree::run $b $p
rename progressCallBack {}
check "the searches let events run" [expr {$borrowed > 0}] $borrowed
checkEq "the game survives a window that borrows it" [sc_game moves] "1.e4"

# Cancel from the progress callback.
sc_game new
set res [::obuilder::tree::run $b $p {apply {{d} { return 0 }}}]
checkEq "cancel" [dict get $res status] cancelled
check "nothing is left held after cancel" [expr {![::obuilder::tree::isOpen]}]

# Cancel while the build is being set up, at each of its searches: every
# filter goes back.
rename sc_filter sc_filterReal
proc sc_filter {op args} {
    if {$op eq "search" && [incr ::searches] == $::stopAt} { error "cancelled" }
    set res [sc_filterReal $op {*}$args]
    if {$op eq "new"} { incr ::held }
    if {$op eq "release"} { incr ::held -1 }
    return $res
}
set left {}
foreach stopAt {1 2 3 4 5} {
    set searches 0
    set held 0
    catch { ::obuilder::tree::run $b $p }
    lappend left $held
}
rename sc_filter {}
rename sc_filterReal sc_filter
checkEq "a cancelled start holds no filter" $left {0 0 0 0 0}

sc_base close $b
file delete -force $tmp
puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
