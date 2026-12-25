#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# copy_paste_game_app.tcl -- Ctrl+C and Ctrl+V move whole games as PGN text: the
# current game on the board and in the Notation, the selected games in a game
# list. Elsewhere they do nothing; text fields and selected text keep them.
#
#   xvfb-run -a ./scidCommunity tests/tcl/copy_paste_game_app.tcl

set fails 0
set checks 0
proc check {label got want} {
    incr ::checks
    if {$got eq $want} {
        puts "  ok   $label"
    } else {
        incr ::fails
        puts "  FAIL $label -- got {$got}, want {$want}"
    }
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
cd $root
if {[catch {source -encoding utf-8 [file join $root tcl start.tcl]} err]} {
    puts "FAIL sourcing tcl/start.tcl -- $err"
    puts "\n0 checks, 1 failures"
    exit 1
}

proc settle {} {
    after 150 {set ::settled 1}
    vwait ::settled
    update
}

# Keep the test on Tk's own clipboard: under Wayland the program uses wl-copy.
proc ::utils::setClipboardText {text} {
    clipboard clear
    clipboard append $text
}
proc setClip {text} { ::utils::setClipboardText $text }
proc clip {} { if {[catch {clipboard get} t]} { return "" }; return $t }
# What a clipboard text is: the whole game, the position, or itself.
proc kind {t} {
    if {[string match {\[Event *} $t]} { return game }
    if {$t eq [sc_pos fen]} { return fen }
    return $t
}

# A real key event on $w. state: 1 Shift, 2 Caps Lock, 4 Control.
proc press {w keysym state} {
    # A list behind another tab cannot take the focus.
    if {![winfo viewable $w]} { ::win::makeVisible $w; settle }
    focus -force $w
    update
    event generate $w <KeyPress> -keysym $keysym -state $state
    update
}
proc copyOn {w {keysym c} {state 4}} {
    setClip untouched
    press $w $keysym $state
    return [kind [clip]]
}

# Message boxes are recorded and answered with ::answer.
set asked {}
set answer ok
proc tk_messageBox {args} {
    lappend ::asked [dict get $args -message]
    return $::answer
}
proc asked {} { set a $::asked; set ::asked {}; return $a }

# Every paste must remove its temporary file and database.
close [file tempfile work]
file delete $work
append work _paste
set tmpdir [file join $work tmp]
file mkdir $tmpdir
set ::env(TMPDIR) $tmpdir
proc leftovers {} {
    return [list [glob -nocomplain -directory $::tmpdir *] [expr {[sc_base list] eq $::bases}]]
}
# No window may be told to refresh while the temporary database is open.
set seen {}
trace add execution ::notify::DatabaseModified enter {apply {{args} {
    if {[sc_base list] ne $::bases} { lappend ::seen [sc_base list] }
}}}

# The games of a base as "White moves", in order; the first one is <from>.
proc games {base {from 1}} {
    set res {}
    for {set g $from} {$g <= [sc_base numGames $base]} {incr g} {
        set pgn [sc_game pgn -base $base -gameNumber $g -english 1]
        regexp {\[White "([^"]*)"\]} $pgn -> white
        lappend res $white
    }
    return $res
}
# The moves of the current game, whatever the position shown.
proc moves {} { return [lindex [split [string trim [sc_game pgn -space 0 -english 1]] \n] end] }
proc pgn {white moves {tags ""}} {
    return "\[Event \"Test\"\]\n\[White \"$white\"\]\n\[Result \"*\"\]\n$tags\n$moves *\n"
}

# The text of the notice in the window that holds <w>, if there is one.
proc notice {w} {
    set n [regexp -inline {^\.[^.]*} $w].notice.msg
    return [expr {[winfo exists $n] ? [$n cget -text] : ""}]
}

set board .main.board
set base [sc_base create SCID5 [file join $work target]]
set other [sc_base create SCID5 [file join $work other]]
set bases [sc_base list]
::file::SwitchToBase $base
settle

puts "\nmenu"
set m .menu.edit
set acc {}
for {set i 0} {$i <= [$m index end]} {incr i} {
    if {[$m type $i] ne "command"} continue
    dict set acc [$m entrycget $i -command] [list [$m entrycget $i -accelerator] $i]
}
check "Copy Game shows Ctrl+C" [lindex [dict get $acc ::pgn::PgnClipboardCopy] 0] Ctrl+C
check "Paste PGN shows Ctrl+V" [lindex [dict get $acc importClipboardGame] 0] Ctrl+V

puts "\nthe board has the focus"
proc copies {} {
    setClip untouched
    event generate [focus -lastfor .] <KeyPress> -keysym c -state 4
    update
    return [kind [clip]]
}
focus -force [focus -lastfor .]
check "at start-up" [string match ".main*" [focus -lastfor .]] 1
check "at start-up Ctrl+C copies the game" [copies] game
proc clickSquare {sq} {
    set c $::board.bd
    lassign [$c coords sq$sq] x1 y1 x2 y2
    set x [expr {int(($x1 + $x2) / 2)}]
    set y [expr {int(($y1 + $y2) / 2)}]
    event generate $c <Motion> -x $x -y $y
    event generate $c <ButtonPress-1> -x $x -y $y
    event generate $c <ButtonRelease-1> -x $x -y $y -state 0x100
    update
}
::windows::gamelist::Open $base
settle
set glist [lindex $::windows::gamelist::wins end].games.glist
focus -force $glist
clickSquare 12
clickSquare 28
check "a move played with the mouse" [sc_game moves] 1.e4
check "after it Ctrl+C copies the game" [copies] game
check "with the unsaved move" [regexp {1\. ?e4} [clip]] 1
focus -force .
check "the main window itself counts as the board" [copies] game

sc_game new
sc_move addSan e4 e5 Nf3
puts "\nkeys on the board"
check "Ctrl+C copies the game" [copyOn $board c 4] game
check "Ctrl+C with Caps Lock copies the game" [copyOn $board C 6] game
check "Ctrl+Shift+C copies the position" [copyOn $board C 5] fen
check "Ctrl+Shift+C with Caps Lock copies the position" [copyOn $board C 7] fen
set lang $::language
set ::language I
setLanguage
check "Ctrl+C writes English piece letters" \
    [list [copyOn $board] [regexp {Nf3} [clip]]] {game 1}
set ::language $lang
setLanguage

set ::pasted {}
rename pasteFEN realPasteFEN
proc pasteFEN {} { lappend ::pasted fen }
set before [sc_game pgn]
setClip [pgn Shift "1. d4"]
foreach {state label} {5 "" 7 " with Caps Lock"} {
    set ::pasted {}
    press $board V $state
    check "Ctrl+Shift+V$label pastes the position, not a game" \
        [list $::pasted [expr {[sc_game pgn] eq $before}]] {fen 1}
}
rename pasteFEN {}
rename realPasteFEN pasteFEN

# Another program's clipboard may give its UTF-8 bytes for the STRING target.
clipboard clear
clipboard append -type STRING "J\u00c3\u00b6rg"
clipboard append -type UTF8_STRING "J\u00f6rg"
check "the clipboard is read as UTF-8" [::utils::getClipboardText] "J\u00f6rg"

puts "\npaste on the board: one game"
# The question about unsaved changes: the real dialog, answered by its buttons.
proc pasteAnswering {button w {keysym v} {state 4}} {
    set ::dialog 0
    after 200 [list apply {{button} {
        if {[winfo exists .confirmDiscard]} { set ::dialog 1; .confirmDiscard.$button invoke }
    }} $button]
    press $w $keysym $state
    settle
    return $::dialog
}
sc_game new
sc_move addSan e4 e5 Nf3
set before [sc_game pgn]
setClip [pgn One "1. d4 d5"]
check "unsaved changes: it asks" [pasteAnswering backBtn $board] 1
check "Go back keeps the game" [expr {[sc_game pgn] eq $before}] 1
check "leaves nothing behind" [leftovers] {{} 1}
check "it asks again" [pasteAnswering discardBtn $board] 1
check "the pasted game is the current one" [list [sc_game info white] [moves]] {One {1.d4 d5 *}}
check "it is not saved" [list [sc_game altered] [sc_game number] [sc_base numGames $base]] {1 0 0}
check "it starts at its first position" [sc_pos location] 0
check "no message" [asked] {}
sc_game new
setClip "1. e4 e5 2. Nf3"
check "nothing unsaved: no question" [pasteAnswering discardBtn $board V 6] 0
check "moves without a header or a result" [list [moves] [asked]] {{1.e4 e5 2.Nf3 *} {}}
check "no warning window for them" [winfo exists .ipgnWin] 0
sc_game new
setClip [pgn Menu "1. c4"]
$m invoke [lindex [dict get $acc importClipboardGame] 1]
settle
check "the menu entry does the same" [sc_game info white] Menu
setClip untouched
$m invoke [lindex [dict get $acc ::pgn::PgnClipboardCopy] 1]
check "and Copy Game too" [kind [clip]] game

puts "\npaste on the board: no game"
foreach {label text} {
    "an empty clipboard" " "
    "a sentence" "hello world, this is not a game"
    "a link" "https://lichess.org/abcdefgh"
} {
    set before [sc_game pgn]
    clipboard clear
    selection clear
    setClip $text
    press $board v 4
    check "$label: a message" [asked] [list [tr NoPgnGameFound]]
    check "$label: nothing changed" \
        [list [expr {[sc_game pgn] eq $before}] [sc_base numGames $base] {*}[leftovers]] {1 0 {} 1}
}

# As lichess.org exports them: a study with a chapter from a position, one
# without moves, shapes and names that are not ASCII; then a game with clocks.
set study "\[Event \"Studio: Capitolo 1\"\]
\[White \"M\u00fcller, J\u00f6rg\"\]
\[Black \"\u0141ukasz \u017belazny\"\]
\[Result \"*\"\]
\[UTCDate \"2024.05.01\"\]
\[ChapterName \"Capitolo 1\"\]
\[ChapterURL \"https://lichess.org/study/aaaaaaaa/bbbbbbbb\"\]

{ \[%csl Gd4,Re5\]\[%cal Ge2e4\] } 1. e4 { \[%cal Ge7e5\] Perch\u00e9? } 1... e5 (1... c5 2. Nf3 { a } (2. c3)) 2. Nf3 \$1 *


\[Event \"Studio: Finale\"\]
\[White \"Finale\"\]
\[Result \"*\"\]
\[SetUp \"1\"\]
\[FEN \"8/8/8/4k3/8/8/4P3/4K3 w - - 0 1\"\]

1. e4 { \[Event \"not a tag\"\]

1. d4 * } *


\[Event \"Studio: Vuoto\"\]
\[White \"Vuoto\"\]
\[Result \"*\"\]

 *


"
set lichess "\[Event \"rated blitz game\"\]
\[Site \"https://lichess.org/abcdefgh\"\]
\[Date \"2024.05.01\"\]
\[White \"Lichess\"\]
\[Black \"maia1\"\]
\[Result \"1-0\"\]
\[WhiteElo \"1500\"\]
\[WhiteRatingDiff \"+5\"\]
\[Variant \"Standard\"\]
\[TimeControl \"180+0\"\]
\[ECO \"C20\"\]
\[Termination \"Normal\"\]

1. e4 { \[%eval 0.18\] \[%clk 0:03:00\] } 1... e5 { \[%eval 0.21\] \[%clk 0:02:58\] } 2. Qh5?! { (0.21 \u2192 -0.33) Inaccuracy. } 1-0
"

puts "\npaste on the board: several games"
sc_game new
sc_move addSan c4
set before [sc_game pgn]
setClip $study
set answer cancel
press $board v 4
set name [::file::BaseName $base]
check "one question, with the number and the database" \
    [asked] [list [format [tr AddGamesConfirm] 3 $name]]
check "Cancel changes nothing" \
    [list [sc_base numGames $base] [expr {[sc_game pgn] eq $before}] {*}[leftovers]] {0 1 {} 1}
set answer ok
press $board v 4
check "OK adds a game for each chapter" [games $base] [list "M\u00fcller, J\u00f6rg" Finale Vuoto]
check "the current game stays" [list [llength [asked]] [expr {[sc_game pgn] eq $before}]] {1 1}
check "no warnings for a study" [winfo exists .ipgnWin] 0
check "leaves nothing behind" [leftovers] {{} 1}
set chapter [sc_game pgn -base $base -gameNumber 1 -english 1]
foreach {label part} [list \
    "names" "\u0141ukasz \u017belazny" "tags" {[ChapterURL "https://lichess.org/study/aaaaaaaa/bbbbbbbb"]} \
    "a comment" "Perch\u00e9?" "arrows" {[%cal Ge2e4]} "squares" {[%csl Gd4,Re5]}] {
    check "chapter 1 keeps $label" [string match "*[string map {[ \\[ ] \\] ? \\?} $part]*" $chapter] 1
}
check "chapter 1 keeps nested variations" [regexp {c3} $chapter] 1
check "chapter 2 keeps its position" [string match "*8/8/8/4k3/8/8/4P3/4K3 w*" \
    [sc_game pgn -base $base -gameNumber 2]] 1

sc_game new
setClip $lichess
press $board v 4
set got [sc_game pgn]
check "a Lichess game with clocks: current, no messages" \
    [list [sc_game info white] [asked] [winfo exists .ipgnWin]] {Lichess {} 0}
check "its clocks and evaluations stay" \
    [list [string match {*\[%clk 0:02:58\]*} $got] [string match {*\[%eval 0.18\]*} $got]] {1 1}

puts "\ntexts the parser has to split"
foreach {label text n warn} [list \
    "CRLF line ends" [string map {\n \r\n} $study] 3 0 \
    "a byte order mark" "\ufeff$study" 3 0 \
    "games without headers" "1. e4 e5 1-0\n\n1. d4 d5 0-1\n" 2 0 \
    "a sentence before the games" "Look at these:\n\n$study" 3 1 \
    "a sentence after the games" "${study}Copied from lichess" 3 1 \
    "a wrong move" "$study\n[pgn Bad {1. e4 e5 2. Ke4}]" 4 1] {
    set n0 [sc_base numGames $base]
    sc_game new
    setClip $text
    press $board v 4
    check $label [list [expr {[sc_base numGames $base] - $n0}] [llength [asked]] \
        [winfo exists .ipgnWin]] [list $n 1 $warn]
    destroy .ipgnWin
    settle
}
sc_game new
setClip "Look at this:\n\n[pgn Alone {1. e4}]"
press $board v 4
check "one game after a sentence is the current game" [list [sc_game info white] [asked]] {Alone {}}
check "and the warning is shown" \
    [string match "*Failed to parse the move: Look*" [.ipgnWin.text get 1.0 end]] 1
destroy .ipgnWin
check "leaves nothing behind" [leftovers] {{} 1}

puts "\nstopping a long paste"
settle
sc_game new
sc_move addSan c4
set before [sc_game pgn]
setClip [string repeat [pgn Long "[string repeat {1. Nf3 {[%clk 0:03:00]} Nf6 {[%clk 0:03:00]} 2. Ng1 Ng8 } 40]"] 10000]
set n0 [sc_base numGames $base]
proc stopPaste {} {
    if {[winfo exists .progressWin.f.cancel]} {
        .progressWin.f.cancel invoke
        set ::stopped 1
    } else {
        after 5 stopPaste
    }
}
stopPaste
press $board v 4
check "Cancel in the progress window stops it, nothing changed" [list [info exists ::stopped] [asked] \
    [expr {[sc_base numGames $base] - $n0}] [expr {[sc_game pgn] eq $before}] \
    [winfo exists .progressWin] {*}[leftovers]] {1 {} 0 1 0 {} 1}

check "no window saw the temporary database" $seen {}

puts "\nthe game list"
# <n> games in <other>, the list of <base> stays open on the current database.
set big ""
for {set i 1} {$i <= 60} {incr i} { append big [pgn "G$i" "1. e4 e5 2. Nf3"] \n }
::windows::gamelist::Open $other
settle
set list ""
foreach w $::windows::gamelist::wins { if {$::gamelistBase($w) == $other} { set list $w.games.glist } }
check "a second list, of another database" [expr {$list ne "" && [sc_base current] == $base}] 1
sc_game new
sc_move addSan c4
set before [sc_game pgn]

setClip [pgn G0 "1. d4"]
press $list v 4
check "Ctrl+V adds one game without a question" [list [games $other] [asked]] {G0 {}}
check "it is selected in the list" [$list selection] 1_0
setClip $big
press $list V 6
check "several: one question, with the list's database" \
    [asked] [list [format [tr AddGamesConfirm] 60 [::file::BaseName $other]]]
check "all added there" [list [sc_base numGames $other] [lindex [games $other] end]] {61 G60}
check "the current game and database stay" \
    [list [expr {[sc_game pgn] eq $before}] [sc_base current]] [list 1 $base]
check "leaves nothing behind" [leftovers] {{} 1}

proc whites {} {
    set res {}
    foreach {- w} [regexp -all -inline {\[White "([^"]*)"\]} [clip]] { lappend res $w }
    return $res
}
proc clickRow {item {state 0}} {
    lassign [$::list bbox $item] x y w h
    incr x 5
    incr y [expr {$h / 2}]
    set mod [expr {$state == 4 ? "Control-" : ""}]
    event generate $::list <${mod}ButtonPress-1> -x $x -y $y
    event generate $::list <${mod}ButtonRelease-1> -x $x -y $y
    update
}
proc copyList {{keysym c} {state 4}} {
    setClip untouched
    press $::list $keysym $state
    return [whites]
}
glist.ybar_ $list moveto 0
update
focus -force $board
clickRow 3_0
check "a click gives the list the focus" [focus] $list
check "Ctrl+C copies the selected game, not the open one" [copyList] G2
check "with Caps Lock" [copyList C 6] G2
clickRow 5_0 4
check "several selected games" [copyList] {G2 G4}
check "a notice says how many" [notice $list] [format [tr GamesCopied] 2]
glist.ybar_ $list moveto 1
update
check "the first ones are on another page" [$list exists 3_0] 0
clickRow 61_0 4
check "games selected on other pages too" [copyList] {G2 G4 G60}

# The text goes back in, and its games are all found.
set n0 [sc_base numGames $base]
focus -force $glist
settle
press $glist v 4
check "a notice says how many were pasted" [notice $glist] [format [tr GamesPasted] 3]
check "copied games paste as separate games" \
    [list [games $base [expr {$n0 + 1}]] [llength [asked]]] {{G2 G4 G60} 1}

glist.ybar_ $list moveto 0
::win::makeVisible $list
settle
clickRow 3_0
set find [winfo parent $list]
$find.find.text delete 0 end
$find.find.text insert end G7
glist.findgame_ $find 1
settle
check "a game reached with the find bar" [copyList] G7

# A key held at the end of the list must not go back to games already done.
glist.ybar_ $list moveto 1
settle
set last [sc_base numGames $other]
clickRow ${last}_0
foreach - {1 2} { press $list Delete 0; settle }
check "Delete repeated on the last game marks it once" [sc_base gameflag $other $last get del] 1
sc_base gameflag $other $last unset del
set n [sc_filter count $other dbfilter]
clickRow ${last}_0
foreach - {1 2 3} { press $list Delete 4; settle }
check "Ctrl+Delete repeated there filters out one game" [expr {$n - [sc_filter count $other dbfilter]}] 1

# The filter of the list may leave the new game out.
sc_filter reset $other dbfilter empty
settle
asked
setClip [pgn Hidden "1. e4"]
press $list v 4
check "a new game that the list does not show is announced" [notice $list] [tr GamePasted]
sc_filter reset $other dbfilter full
settle

# The open game is highlighted in its list: what is selected wins.
::file::SwitchToBase $other
::game::Load 2
settle
set ::glistMultiSel($list) {}
glist.loadvalues_ $list
check "nothing selected: the highlighted open game" [copyList] G1
clickRow 4_0
check "another game selected: only that one" [copyList] G3
set ::glistMultiSel($list) {}
$list selection set {}
check "nothing selected at all: a notice, the clipboard stays" \
    [list [copyList] [clip] [notice $list]] [list {} untouched [tr NoGameSelected]]
::file::SwitchToBase $base
settle

# Round trip of names, tags, shapes and variations through two databases.
set ::glistMultiSel($glist) {1_0 2_0 3_0}
focus -force $glist
press $glist c 4
set n0 [sc_base numGames $other]
press $list v 4
asked
set same 1
foreach a {1 2 3} {
    if {[sc_game pgn -base $base -gameNumber $a] ne
        [sc_game pgn -base $other -gameNumber [expr {$n0 + $a}]]} { set same 0 }
}
check "the study copied and pasted is the same study" $same 1

puts "\nread-only database"
set ro [file join $work readonly.pgn]
set f [open $ro w]; puts $f [pgn RO "1. e4"]; close $f
file attributes $ro -permissions 0444
set robase [sc_base open PGN $ro]
sc_base switch $base
set bases [sc_base list]
if {[sc_base isReadOnly $robase]} {
    ::windows::gamelist::Open $robase
    settle
    foreach w $::windows::gamelist::wins { if {$::gamelistBase($w) == $robase} { set rolist $w.games.glist } }
    setClip [pgn X "1. e4"]
    press $rolist v 4
    check "a message, nothing changed" \
        [list [string match "*[tr ErrReadOnly]" [lindex [asked] 0]] [sc_base numGames $robase]] {1 1}
    ::file::SwitchToBase $robase
    setClip $study
    press $board v 4
    check "several games on the board: the same" \
        [list [string match "*[tr ErrReadOnly]" [lindex [asked] 0]] [sc_base numGames $robase]] {1 1}
    check "leaves nothing behind" [leftovers] {{} 1}
    ::file::SwitchToBase $base
}
sc_base close $robase
set bases [sc_base list]
::windows::gamelist::Refresh
settle

puts "\nthe windows, docked and not"
# The last one gets none of the main window's keys: its own must do.
sc_game new
sc_move addSan e4 e5 Nf3
foreach {how dock undock} {
    "docked" 1 0
    "undocked from its tab" 1 1
    "opened undocked" 0 0
} {
    set l "Notation $how"
    if {[winfo exists .pgnWin]} { ::win::closeWindow .pgnWin; settle }
    set ::windowsDock $dock
    ::pgn::OpenClose
    settle
    if {$undock} {
        ::win::toggleDocked [lindex [::win::isDocked .pgnWin] 1]
        settle
    }
    check "$l: docked state" [expr {[lindex [::win::isDocked .pgnWin] 0] ne ""}] \
        [expr {$dock && !$undock}]
    set t .pgnWin.text
    focus -force $board
    event generate $t <ButtonPress-1> -x 2 -y 2
    event generate $t <ButtonRelease-1> -x 2 -y 2
    check "$l: a click gives it the focus" [focus] $t
    $t tag remove sel 1.0 end
    check "$l: Ctrl+C copies the game" [copyOn $t] game
    set from [$t search Nf3 1.0]
    $t tag add sel $from "$from + 3 chars"
    check "$l: Ctrl+C copies the selected text" [copyOn $t] Nf3
    check "$l: Caps Lock too" [copyOn $t C 6] Nf3
    check "$l: back on the board it is the game" [copyOn $board] game
    $t tag remove sel 1.0 end
    set n0 [sc_base numGames $base]
    setClip $study
    press $t v 4
    check "$l: Ctrl+V adds a study once" [list [expr {[sc_base numGames $base] - $n0}] [llength [asked]]] {3 1}

    set l "Game list $how"
    set wins $::windows::gamelist::wins
    ::windows::gamelist::Open $base
    settle
    set w ""
    foreach x $::windows::gamelist::wins { if {$x ni $wins} { set w $x } }
    if {$w eq ""} { set w [winfo parent [winfo parent $glist]] }
    if {$undock} { ::win::toggleDocked $w; settle }
    set list $w.games.glist
    check "$l: docked state" [expr {[lindex [::win::isDocked $w] 0] ne ""}] \
        [expr {$dock && !$undock}]
    set ::glistMultiSel($list) 2_0
    focus -force $list
    check "$l: Ctrl+C" [copyList] Finale
    set n0 [sc_base numGames $base]
    setClip [pgn X "1. e4"]
    press $list v 4
    check "$l: Ctrl+V adds the game once" [expr {[sc_base numGames $base] - $n0}] 1
    if {$w ni $wins} { ::win::closeWindow $w; settle }
}
::win::closeWindow .pgnWin
set ::windowsDock 1
settle
::win::toggleDocked .main
settle
check "board undocked: Ctrl+C copies the game" [copyOn $board] game
::win::toggleDocked .main
settle
check "board docked again: Ctrl+C copies the game" [copyOn $board] game

puts "\nthe notice"
copyOn $board
check "the game of the board: one notice" [notice $board] [tr GameCopied]
check "it does not take the focus" [focus] $board
check "it can be seen" [winfo containing [expr {[winfo rootx .main.notice] + 5}] [expr {[winfo rooty .main.notice] + 5}]] .main.notice.msg
after 2100 {set ::settled 1}
vwait ::settled
check "it goes away by itself" [notice $board] ""
copyOn $board
event generate .main.notice.msg <Button-1>
check "or with a click" [notice $board] ""
sc_game new
setClip "no game here"
press $board v 4
check "nothing pasted: no notice" [list [notice $board] [llength [asked]]] {{} 1}

puts "\nanywhere else"
::tree::make
::windows::stats::Open
settle
set n0 [sc_base numGames $base]
set before [sc_game pgn]
foreach w [list .treeWin$base .statsWin] {
    check "$w is open" [winfo exists $w] 1
    foreach x [list $w {*}[winfo children $w]] {
        if {[winfo class $x] in {Menu TEntry TCombobox}} continue
        setClip $study
        press $x c 4
        press $x v 4
        if {[clip] ne $study || [sc_base numGames $base] != $n0 || [sc_game pgn] ne $before || [asked] ne ""} {
            check "$x does nothing" 1 0
        }
    }
}
check "tree and statistics did nothing" [sc_base numGames $base] $n0

puts "\ngames with next to nothing in them"
set n0 [sc_base numGames $base]
setClip "\[Annotator \"Me\"\]\n\[ChapterName \"Intro\"\]\n\n*\n\n[pgn A "1. e4"]\n\[White \"B\"\]\n\n1. d4"
press $glist v 4
check "tags alone are a game, also when the last one has no result" \
    [list [expr {[sc_base numGames $base] - $n0}] [llength [asked]]] {3 1}
setClip "\[Result \"1-0\"\]\n\[Date \"2020.01.01\"\]\n\n1-0\n\n\[White \"B\"\]\n\n1. d4"
sc_game new
press $board v 4
check "a result alone too" [list [expr {[sc_base numGames $base] - $n0}] [llength [asked]]] {5 1}

puts "\neditable text"
entry .e
ttk::entry .te
ttk::combobox .cb
text .tx -height 2
pack .e .te .cb .tx
update
set before [sc_game pgn]
foreach w {.e .te .cb .tx} {
    set c [winfo class $w]
    set start [expr {$c eq "Text" ? "1.0" : 0}]
    $w insert $start field
    if {$c eq "Text"} { $w tag add sel 1.0 end-1c } else { $w selection range 0 end }
    check "$c: Ctrl+C copies its selection" [copyOn $w] field
    $w delete $start end
    setClip typed
    press $w v 4
    set got [expr {$c eq "Text" ? [$w get 1.0 end-1c] : [$w get]}]
    check "$c: Ctrl+V pastes into it" $got typed
    check "$c: the game stays" [list [asked] [expr {[sc_game pgn] eq $before}]] {{} 1}
    destroy $w
}
set entry [winfo parent $glist].find.text
glist.showfindbar_ $glist ly[winfo parent [winfo parent $glist]] 1
$entry delete 0 end
setClip typed
press $entry v 4
check "the list's search field: Ctrl+V pastes the text" [list [$entry get] [asked]] {typed {}}

puts "\nthe import window"
# In a proc: the button's script may return.
proc importOk {} { .importWin.b.ok invoke }
sc_game new
importPgnGame
set t .importWin.pane.edit.text
$t insert end $study
set n0 [sc_base numGames $base]
set answer cancel
importOk
check "several games: it asks" [list [llength [asked]] [sc_base numGames $base]] [list 1 $n0]
set answer ok
importOk
check "and adds them all" [expr {[sc_base numGames $base] - $n0}] 3
asked
$t delete 1.0 end
$t insert end [pgn Window "1. e4 e5"]
importOk
check "one game becomes the current game" [list [sc_game info white] [sc_base numGames $base]] \
    [list Window [expr {$n0 + 3}]]
check "the result is shown" [string trim [.importWin.pane.err.text get 1.0 end]] \
    "[tr Imported] 1 [tr game] [tr NoPgnErrorsWarnings]"
$t delete 1.0 end
sc_game new
$t insert end "\ufeff[pgn Marked "1. c4 c5"]"
importOk
check "a byte order mark does not empty the game" [list [sc_game info white] [moves]] {Marked {1.c4 c5 *}}
sc_game new
$t delete 1.0 end
$t insert end [pgn Window "1. e4 e5"]
importOk
$t delete 1.0 end
importOk
check "no text: the game stays" [list [sc_game info white] \
    [string trim [.importWin.pane.err.text get 1.0 end]]] [list Window [tr NoPgnGameFound]]
destroy .importWin
check "leaves nothing behind" [leftovers] {{} 1}

# macOS also has the Command keys, with the same action as the Control ones.
foreach mac {0 1} {
    set realMac $::macOS
    set ::macOS $mac
    set f [frame .macKeys]
    ::keyboard::bindGameClipboard $f
    set ::macOS $realMac
    foreach key {c Lock-C v Lock-V} {
        check "macOS $mac: Command-$key" [bind $f <Command-$key>] \
            [expr {$mac ? [bind $f <Control-$key>] : ""}]
    }
    destroy $f
}

# The engine shortcut keys cannot be set to these two.
foreach seq {Control-c Control-C Control-v Control-V} {
    check "engine key $seq is refused" [::enginecfg::setKey 1 $seq] false
}

sc_base switch $::clipbase_db
sc_base close $base
sc_base close $other
file delete -force $work
puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
