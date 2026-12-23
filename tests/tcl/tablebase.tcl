# SPDX-License-Identifier: GPL-2.0-or-later
#
# tablebase.tcl -- how the Lichess tablebase replies are shown.
#
#   xvfb-run -a wish tests/tcl/tablebase.tcl
#
# The replies are cut down from the API's: nothing here uses the network.

package require Tk
wm withdraw .

set fails 0
set checks 0
proc check {label got want} {
    incr ::checks
    if {$got eq $want} {
        puts "  ok   $label"
    } else {
        incr ::fails
        puts "  FAIL $label -- got '$got' want '$want'"
    }
}

set root [file normalize [file join [file dirname [info script]] .. ..]]

# Every tag stands for itself until the popup checks load the English catalogue.
proc tr {tag} {
    return [expr {[info exists ::english($tag)] ? $::english($tag) : $tag}]
}
proc ::themeFollowsFrame {w} {}

source [file join $root tcl tools tablebase.tcl]

# One move of a reply. $category is the API's: the side to move after it.
proc move {san category {dtz 2} {dtm null}} {
    return [string map [list @S $san @C $category @Z $dtz @M $dtm] \
        {{"uci":"a1a2","san":"@S","dtz":@Z,"dtm":@M,"category":"@C"}}]
}
proc reply {category moves {dtm null}} {
    return "{\"dtz\":1,\"dtm\":$dtm,\"category\":\"$category\",\"moves\":\[[join $moves ,]\]}"
}

toplevel .tbWin
frame .tbWin.pos
text .tbWin.pos.text

# The move list as {heading {san verdict} ...}, in the order shown.
proc shown {json} {
    ::tablebase::window::displayResults $json "8/8/8/8/8/8/8/8 w - - 0 1"
    set out {}
    foreach line [split [.tbWin.pos.text get 1.0 end-1c] \n] {
        set words [regexp -all -inline {\S+} $line]
        if {[string match TB*Moves [lindex $words 0]]} {
            lappend out [lindex $words 0]
        } elseif {"DTZ:" in $words} {
            set last [lindex $words end]
            if {![string match {*[a-z]*} $last]} { set last "" }
            lappend out [list [lindex $words 0] $last]
        }
    }
    return $out
}

puts "a move's category is the opponent's"
check "loss wins, win loses" \
    [shown [reply win [list [move b6 loss] [move Ke5 draw] [move Kd5 win]]]] \
    {TBWinMoves {b6 {}} TBDrawMoves {Ke5 {}} TBLossMoves {Kd5 {}}}

puts "other verdicts are grouped and named from the mover's side"
check "rounded and partial results" \
    [shown [reply win [list [move a1 syzygy-loss] [move a2 maybe-loss] \
        [move a3 syzygy-win] [move a4 maybe-win]]]] \
    {TBWinMoves {a1 syzygy-win} {a2 maybe-win} TBLossMoves {a3 syzygy-loss} {a4 maybe-loss}}
check "drawn under the 50-move rule, and unknown" \
    [shown [reply cursed-win [list [move Kd2 blessed-loss] [move e3 draw] \
        [move Kf2 cursed-win] [move Kd1 unknown]]]] \
    {TBDrawMoves {Kd2 cursed-win} {e3 {}} {Kf2 blessed-loss} TBUnknownMoves {Kd1 {}}}

puts "the API's order is kept"
check "a later move with a smaller DTZ stays later" \
    [shown [reply win [list [move Qb7 loss -2 -10] [move a4 loss -2 -12] \
        [move Qh7+ loss -1 -28]]]] \
    {TBWinMoves {Qb7 {}} {a4 {}} {Qh7+ {}}}

puts "a position without moves says so"
::tablebase::window::displayResults [reply loss {}] "8/8/8/8/8/8/8/8 w - - 0 1"
check "no moves" [string match *TBNoMoves* [.tbWin.pos.text get 1.0 end]] 1
::tablebase::window::displayResults {{"category":"loss","moves":[ ]}} "8/8/8/8/8/8/8/8 w - - 0 1"
check "a blank move list" [string match *TBNoMoves* [.tbWin.pos.text get 1.0 end]] 1

# The popup's description of a reply.
proc popup {json} {
    destroy .p
    toplevel .p
    ::tablebase::displayResult .p $json "8/8/8/8/8/8/8/8 w - - 0 1"
    return [.p.result.desc get 1.0 end-1c]
}

# What translate does with a catalogue entry.
set fh [open [file join $root tcl lang english.tcl] r]
fconfigure $fh -encoding utf-8
foreach {- tag text} [regexp -all -inline -line \
        {^translate E (TB\w+|White|Black|Close) \{(.*)\}$} [read $fh]] {
    set english($tag) [string map {\\n \n} $text]
}
close $fh

puts "every tag the lookup uses is in the English catalogue"
set fh [open [file join $root tcl tools tablebase.tcl] r]
set missing {}
foreach {- tag} [regexp -all -inline {\[tr (TB\w+)\]} [read $fh]] {
    if {![info exists english($tag)]} { lappend missing $tag }
}
close $fh
check "no missing tag" $missing {}

puts "each category is described"
foreach category {win loss draw syzygy-win syzygy-loss cursed-win blessed-loss
        maybe-win maybe-loss unknown} {
    set text [popup [reply $category {}]]
    check "$category, with its blanks filled" \
        [regexp {%s|TB[A-Z]|^$} $text] 0
}
check "the loser and the winner are not swapped" \
    [string match "This position is losing for White (winning for Black).*Black can win in 1 halfmoves*" \
        [popup [reply loss {}]]] 1

puts "the popup reads the position, not its moves"
check "a move's DTM is not the position's" \
    [string match *mate* [popup [reply win [list [move Kd2 loss] [move Rxd7 win 1 12]]]]] 0
check "the position's DTM, in halfmoves" \
    [string match "*Forced mate in 21 halfmoves.*" [popup [reply win {} 21]]] 1
check "syzygy-win is described" \
    [string match "*winning for White, but the 50-move rule*" [popup [reply syzygy-win {}]]] 1
check "syzygy-loss is described" \
    [string match "*losing for White, but the 50-move rule*" [popup [reply syzygy-loss {}]]] 1

# The one-line result that Finish Game notes; it stops only on a verdict.
proc ::tablebase::buildUrl {fen} { return "" }
proc ::tablebase::httpQuery {url} { return [list 1 $::body ""] }
proc result {category} {
    set ::body [reply $category {}]
    return [::tablebase::queryTablebaseResult "8/8/8/8/8/8/8/8 w - - 0 1"]
}

puts "the result line"
check "cursed win is a draw" [result cursed-win] "draw with perfect play (cursed win for White)"
check "syzygy-win" [result syzygy-win] "winning for White (the 50-move rule may allow a draw)"
check "syzygy-loss" [result syzygy-loss] "losing for White (the 50-move rule may allow a draw)"
check "unknown is not a verdict" [string match error:* [result unknown]] 1

puts "$checks checks, $fails failures"
exit [expr {$fails > 0}]
