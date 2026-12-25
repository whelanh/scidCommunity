#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# comment_step_app.tcl -- a comment stays with the move it was written for.
#
#   xvfb-run -a ./scidCommunity tests/tcl/comment_step_app.tcl
#
# The Comment Editor stores what is typed in the game at once, but follows the
# game and tells the PGN window from the event loop. Whatever comes first there,
# a comment or symbol must end up in the game on its own move and on no other,
# the editor must then show the current move, and the PGN window must show the
# comment. The PGN window replaces only the text of the moves that changed: it
# must look as if the whole game had been shown again.
#
# Events are put in the queue together ("-when tail"), as they are found there
# when the application was busy.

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
cd $root
if {[catch {source -encoding utf-8 [file join $root tcl start.tcl]} err]} {
    puts "FAIL sourcing tcl/start.tcl -- $err"
    puts "\n0 checks, 1 failures"
    exit 1
}
update idletasks
proc bgerror {msg} {
    incr ::fails
    puts "  FAIL background error: $msg"
}

set ::pgn::showPhoto 0
set ::showVarPopup 0
set ::showVarArrows 0
set ::pgn::indentVars 1
set ::pgn::indentComments 1
set base [sc_base create MEMORY comment_step]
set other [sc_base create MEMORY comment_step_2]
proc makeGame {base} {
    sc_base switch $base
    sc_game new
    foreach san {e4 e5 Nf3 Nc6 Bb5 a6 Ba4 Nf6} { sc_move addSan $san }
    sc_move start
    sc_move forward 4
    sc_var create
    foreach san {Bc4 Bc5} { sc_move addSan $san }
    sc_var exit
    sc_move start
    sc_move forward 2
    sc_pos setComment "after e5"
    sc_pos addNag !
    sc_game save 0 $base
}
makeGame $other
makeGame $base
makeGame $base
sc_game load 1
if {![winfo exists .pgnWin]} { ::pgn::OpenClose }
::makeCommentWin
update
set txt .commentWin.cf.txtframe.text
set nag .commentWin.nf.text
set pgn .pgnWin.text

proc settle {} {
    for {set i 0} {$i < 3} {incr i} {
        after 30 {set ::tick 1}
        vwait ::tick
    }
    update
}
# The comments and symbols of the game, in PGN order, without the empty ones.
proc notes {} {
    set here [sc_move pgn]
    set out {}
    foreach tag [regexp -all -inline {<m_\d+>} [sc_game pgn -format color]] {
        set n [string range $tag 3 end-1]
        sc_move pgn $n
        set c [sc_pos getComment]
        set s [string trim [sc_pos getNags]]
        if {$c ne "" || $s ne "0"} { lappend out "[sc_game info previousMoveNT]:$c:$s" }
    }
    sc_move pgn $here
    return $out
}
# The PGN window as text and tags, without the ones that only follow the reader.
proc shown {} {
    set out {}
    foreach {k v i} [$::pgn dump -text -tag 1.0 end] {
        if {$v in {Current sel}} { continue }
        if {[string match "span_*" $v]} { set v "span [$::pgn tag cget $v -foreground]" }
        if {$k eq "text"} {
            append run $v
        } else {
            if {[info exists run]} { lappend out $run ; unset run }
            # Tags that start or end at the same place have no order.
            lappend out [list $k $v $i]
        }
    }
    return [list [$::pgn get 1.0 end] [lsort $out]]
}
proc checkShown {label} {
    set got [shown]
    set cur [$::pgn tag ranges Current]
    ::pgn::Refresh 1
    check "$label: the PGN window is as shown anew" [expr {$got eq [shown]}]
    checkEq "$label: with the current move marked" $cur [$::pgn tag ranges Current]
}
proc reset {ply {w ""}} {
    sc_game load 1
    ::notify::GameChanged
    sc_move ply $ply
    ::notify::PosChanged
    settle
    if {$w ne ""} {
        focus -force $w
        update
    }
}
proc key {w sym {type KeyPress}} { event generate $w <$type> -keysym $sym -when tail }
proc type {w keys} {
    foreach k $keys {
        key $w $k
        key $w $k KeyRelease
    }
}
proc wheel {n} {
    for {set i 0} {$i < $n} {incr i} { event generate .main.board.bd <Button-5> -when tail }
}
# After the queue: where the notes are, and that editor and PGN window agree.
proc verify {label location want {comment ""}} {
    settle
    checkEq "$label: notes" [notes] $want
    checkEq "$label: current move" [sc_pos location] $location
    checkEq "$label: the editor shows its comment" [$::txt get 1.0 end-1c] $comment
    checkShown $label
}

puts "typing, Esc and an arrow at once"
reset 3 .main
::makeCommentWin
settle
type $txt {n e w}
key $txt Escape
type .main {Right}
verify "Esc, Right" 4 {{e5:after e5:!} Nf3:new:0}
reset 3 .main
::makeCommentWin
settle
type $txt {n e w}
key $txt Escape
type .main {Left}
verify "Esc, Left" 2 {{e5:after e5:!} Nf3:new:0} "after e5"

puts "\na step without Esc, before the store timer"
foreach n {1 3} {
    reset 3 $txt
    type $txt {n e w}
    wheel $n
    verify "wheel x$n" [expr {3 + $n}] {{e5:after e5:!} Nf3:new:0}
}
reset 3 $txt
key $txt x
wheel 1
key $txt x KeyRelease
verify "wheel before the key release" 4 {{e5:after e5:!} Nf3:x:0}
reset 3 $txt
$txt insert end "pasted"
::move::Back
verify "text changed without a key" 2 {{e5:after e5:!} Nf3:pasted:0} "after e5"
reset 3 $txt
::move::Forward
type $txt {x}
verify "typed before the editor has followed" 4 {{e5:after e5:!} Nf3:x:0}
reset 2 $txt
set e5 m_[sc_pos pgnOffset]
reset 3 $txt
type $txt {n e w}
$pgn see 1.0
set at [lindex [$pgn tag nextrange $e5 1.0] 0]
lassign [$pgn bbox $at] x y
foreach e {ButtonPress-1 ButtonRelease-1} {
    event generate $pgn <Motion> -x [expr {$x + 2}] -y [expr {$y + 2}] -when tail
    event generate $pgn <$e> -x [expr {$x + 2}] -y [expr {$y + 2}] -when tail
}
verify "click in the PGN window" 2 {{e5:after e5:!} Nf3:new:0} "after e5"
reset 3 $txt
key $txt x
event generate . <<TestMove>> -when tail
bind . <<TestMove>> { addMoveUCI d7d6 }
verify "a new move entered" 4 {{e5:after e5:!} Nf3:x:0}
bind . <<TestMove>> {}

puts "\nseveral comments and steps before the PGN window follows"
reset 1 $txt
foreach k {a b c} {
    key $txt End
    type $txt $k
    update
    wheel 1
    update
}
verify "a comment on each of three moves" 4 {e4:a:0 {e5:after e5b:!} Nf3:c:0}
reset 5 $txt
sc_move back
sc_var enter 0
::notify::PosChanged
settle
type $txt {v a r}
wheel 1
settle
checkEq "in a variation: notes" [notes] {{e5:after e5:!} Bc4:var:0}
checkShown "in a variation"

reset 3 $txt
$txt insert end "late"
sc_move start
sc_move forward 4
sc_var enter 0
sc_move back
::windows::commenteditor::Refresh
checkEq "at the start of a variation: notes" [notes] {{e5:after e5:!} Nf3:late:0}
checkEq "at the start of a variation: still there" \
    [list [sc_var level] [sc_pos isAt vstart]] {1 1}

puts "\nthe symbols field"
reset 3 $nag
key $nag exclam
wheel 1
key $nag exclam KeyRelease
verify "a symbol, then a step" 4 {{e5:after e5:!} Nf3::!}
reset 2 $nag
wheel 1
key $nag N KeyRelease
verify "a key released on the next move" 3 {{e5:after e5:!}}
reset 3 $nag
::move::Forward
type $nag {question}
verify "a symbol typed before the editor has followed" 4 {{e5:after e5:!} Nf3::?}
checkEq "and the field shows the current move" [$nag get] ""
reset 3 $nag
type $nag {question}
key $nag Escape
type .main {Right}
verify "a symbol, Esc, Right" 4 {{e5:after e5:!} Nf3::?}

puts "\nanother game, another base"
foreach {label script} {
    "another game" {sc_game load 2 ; ::notify::GameChanged}
    "another base" {::file::SwitchToBase $other 0}
    "a new game" {sc_game new ; ::notify::GameChanged}
} {
    set want {{e5:after e5:!}}
    foreach how {typed pasted late} {
        ::file::SwitchToBase $base 0
        reset 0 $txt
        bind . <<TestLoad>> $script
        switch $how {
            typed {
                key $txt x
                event generate . <<TestLoad>> -when tail
                key $txt x KeyRelease
            }
            pasted {
                $txt insert end "pasted"
                uplevel #0 $script
            }
            late {
                uplevel #0 $script
                type $txt x
            }
        }
        settle
        if {$label eq "a new game"} { set want {} }
        checkEq "$label, $how: its own notes only" [notes] $want
        sc_move start
        checkEq "$label, $how: none before the first move" [sc_pos getComment] ""
        # The game it was typed into is still open in the other base: only what
        # was typed there before the switch may be before its first move.
        if {$label eq "another base"} {
            ::file::SwitchToBase $base 0
            sc_move start
            checkEq "$label, $how: the game left behind" [sc_pos getComment] \
                [expr {$how eq "typed" ? "x" : ""}]
        }
        bind . <<TestLoad>> {}
    }
}
::file::SwitchToBase $base 0
reset 0 $txt
key $txt x
bind . <<TestSwitch>> { ::file::SwitchToBase $other 0 }
event generate . <<TestSwitch>> -when tail
settle
::file::SwitchToBase $base 0
settle
sc_move start
checkEq "a comment typed before the switch is in the first base" [sc_pos getComment] x

puts "\nonly the text around the change is replaced"
reset 5 $txt
rename ::htext::resetSpanTags real_resetSpanTags
proc ::htext::resetSpanTags {w} { if {$w eq $::pgn} { incr ::rebuilds } ; real_resetSpanTags $w }
foreach {label script changes} {
    "comment"      {sc_pos setComment "<span style=\"color:#c00000\">red</span> 1 < 2"} 0
    "longer"       {sc_pos setComment "one\ntwo"} 0
    "removed"      {sc_pos setComment ""} 0
    "symbols"      {sc_pos addNag !? ; sc_pos addNag +=} 0
    "in variation" {sc_move back ; sc_var enter 0 ; sc_move forward ; sc_pos setComment "var"} 0
    "last move"    {sc_move end ; sc_pos setComment "the end"} 0
    "two moves"    {sc_pos setComment "" ; sc_move back ; sc_pos setComment "both"} 0
    "nothing"      {} 0
    "before move 1" {sc_move start ; sc_pos setComment "intro"} 1
    "the D symbol" {sc_move forward ; sc_pos addNag D} 0
    "a diagram"    {set ::pgn::showDiagram 1} 1
    "next to it"   {sc_pos setComment "diagram"} 1
    "a new move"   {sc_move end ; sc_move addSan O-O} 1
} {
    set rebuilds 0
    eval $script
    ::notify::PosChanged pgnonly
    settle
    checkEq "$label: full rebuilds" $rebuilds $changes
    checkShown $label
}

# The move after the comment starts at another column each time, one of them a
# multiple of ten: the text index 1.20 is not the number 1.2.
set ::pgn::indentVars 0
set ::pgn::indentComments 0
reset 4
sc_var enter 0
::notify::PosChanged
settle
set wrong {}
for {set n 1} {$n <= 10} {incr n} {
    sc_pos setComment [string repeat x $n]
    ::notify::PosChanged pgnonly
    settle
    set got [shown]
    ::pgn::Refresh 1
    if {$got ne [shown]} { lappend wrong $n }
}
checkEq "at any column, the variation keeps its tags" $wrong {}

# Other widgets show comments with a colour too, between two changes.
reset 1
sc_pos setComment "<span style=\"color:#c00000\">red</span>"
::notify::PosChanged pgnonly
settle
text .other
::htext::display .other "plain"
sc_move forward 2
sc_pos setComment "<span style=\"color:#0000c0\">blue</span>"
::notify::PosChanged pgnonly
settle
checkShown "a second colour"

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
