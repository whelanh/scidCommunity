# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# nag_refusal.tcl -- a symbol the move had no room for is said out loud.
#
#   tclsh tests/tcl/nag_refusal.tcl
#
# sc_pos addNag reports whether the symbol was stored (0 for a new symbol a full
# move had no room for) and only writes when it stores, so a refused click no
# longer dirties the game or spends an undo point. addNag still reads the move
# back with sc_pos getNags and puts a line in the board's info bar when the
# symbol is not there.
#
# The stubbed sc_pos below is the contract the C++ fix in this series provides:
# a replacement of an existing move mark (1-6) or position mark (10-21) is done
# in place before the capacity check, so a correction succeeds on a full move and
# only a genuinely new symbol is refused.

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

# --------------------------------------------------------------- extraction --
set root [file normalize [file join [file dirname [info script]] .. ..]]
set src [file join $root tcl main.tcl]

proc extractProc {src name} {
    set fh [open $src r]
    set lines [split [read $fh] "\n"]
    close $fh
    set text ""
    set found 0
    foreach line $lines {
        if {!$found} {
            if {[string match "proc $name *" $line]} { set found 1 } else { continue }
        }
        append text $line "\n"
        if {[info complete $text]} { return $text }
    }
    error "cannot find proc $name in $src"
}

foreach name {nagCode nagCodes addNag} {
    eval [extractProc $src $name]
    check "$name was extracted" [expr {[llength [info procs $name]] == 1}]
}

# ------------------------------------------------------------------- stubs --
namespace eval ::board {}
namespace eval ::notify {}

proc ::board::setInfoAlert {w header msg color cmd} {
    lappend ::events alert
    lappend ::alerts [list $w $header $msg $color $cmd]
}
proc ::notify::PosChanged {args} { lappend ::events notify }
# The undo point is what Ctrl+Z pops: only a write that happens may cost one.
proc undoFeature {action} {
    if {$action eq "save"} { incr ::undoSaves }
}
proc tr {tag args} { return "T:$tag" }

# What the move holds, as codes: the array AddNag keeps (MAX_NAGS 8, the last
# slot the NUL terminator, so 7 symbols are the most a move can carry).
set ::nags {}
set ::events {}
set ::alerts {}
set ::undoSaves 0
set ::written 0

# The inverse of game_parseNag for the symbols the UI sends; a code of 0 is what
# the C++ parser answers for something that is not a NAG.
proc parseNag {sym} {
    switch -- $sym {
        !   { return 1 }
        ?   { return 2 }
        !!  { return 3 }
        ??  { return 4 }
        !?  { return 5 }
        ?!  { return 6 }
        =   { return 10 }
        ~   { return 13 }
        +=  - +/= { return 14 }
        =+  - =/+ { return 15 }
        +/- { return 16 }
        -/+ { return 17 }
        +-  { return 18 }
        -+  { return 19 }
        +-- { return 20 }
        --+ { return 21 }
        N   { return 146 }
        D   { return 201 }
    }
    return 0
}

# What tkscid.cpp prints back: the six suffixes as symbols, the rest as "$N".
proc printNags {} {
    if {![llength $::nags]} { return "0" }
    set out ""
    set symbols {1 ! 2 ? 3 !! 4 ?? 5 !? 6 ?!}
    foreach n $::nags {
        if {$n >= 1 && $n <= 6} {
            append out [dict get $symbols $n] " "
        } else {
            append out "\$$n "
        }
    }
    return $out
}

# Whether AddNag would store the code (src/game.cpp CanAddNag): a mark of a
# class AddNag replaces in place (1-6 and 10-21) always fits, anything else
# needs a free slot. This is what sc_pos addNag -check answers.
proc canAddCode {code} {
    if {$code == 0} { return 0 }
    foreach {low high} {1 6 10 21} {
        if {$code >= $low && $code <= $high} {
            foreach n $::nags {
                if {$n >= $low && $n <= $high} { return 1 }
            }
        }
    }
    return [expr {[llength $::nags] + 1 < 8}]
}

proc addNagCode {code} {
    if {$code == 0} { return OK }
    if {![canAddCode $code]} { return ERROR_GameFull }
    foreach {low high} {1 6 10 21} {
        if {$code >= $low && $code <= $high} {
            for {set i 0} {$i < [llength $::nags]} {incr i} {
                set n [lindex $::nags $i]
                if {$n >= $low && $n <= $high} {
                    lset ::nags $i $code
                    return OK
                }
            }
        }
    }
    if {$code >= 1 && $code <= 6} {
        set ::nags [linsert $::nags 0 $code]
    } else {
        lappend ::nags $code
    }
    return OK
}

# The C++ command as tkscid.cpp now answers it: 1 when the symbol was stored, 0
# when the move had no room, and with -check nothing is written and the answer
# is whether it would be.
proc sc_pos {sub args} {
    switch -- $sub {
        addNag {
            set sym [lindex $args 0]
            set check [expr {[lindex $args 1] eq "-check"}]
            if {$sym eq "X" || $sym eq "Y"} {
                if {$check} { return 1 }
                set keep {}
                foreach n $::nags {
                    set isMove [expr {$n >= 1 && $n <= 6}]
                    set isPos  [expr {$n >= 10 && $n <= 21}]
                    if {($sym eq "X" && $isMove) || ($sym eq "Y" && $isPos)} { continue }
                    lappend keep $n
                }
                set ::nags $keep
                set ::written 1
                return
            }
            set code [parseNag $sym]
            if {$code == 0} { return 0 }
            if {$check} { return [canAddCode $code] }
            if {[addNagCode $code] ne "OK"} { return 0 }
            set ::written 1
            return 1
        }
        getNags { return [printNags] }
    }
    error "unexpected sc_pos $sub"
}

# Run the idle queue the way the app's event loop would, without waiting on a
# variable that a healthy test may never set.
proc pump {} {
    set ::pump 1
    after idle {set ::pump 0}
    while {$::pump} { vwait ::pump }
}

proc reset {nags} {
    pump
    set ::nags $nags
    set ::events {}
    set ::alerts {}
    set ::undoSaves 0
    set ::written 0
}

# Seven symbols is as many as a move can hold. `full` carries one mark of each
# kind AddNag replaces in place; `fullNoMark` carries none of the 10-21
# assessment marks, so clicking one there is a genuinely new symbol.
set full {1 14 146 201 44 148 149}
set fullNoMark {1 146 201 44 148 149 150}
set roomy {1 10}

# ------------------------------------------------------------------- coding --
puts "\n== a symbol is compared by code, not by text =="
checkEq "! is 1" [nagCode !] 1
checkEq "!! is 3" [nagCode !!] 3
checkEq "+- is 18" [nagCode +-] 18
checkEq "N is 146" [nagCode N] 146
checkEq "D is 201" [nagCode D] 201
checkEq "a numeric form is taken as written" [nagCode {$18}] 18
checkEq "X is not a NAG" [nagCode X] ""
checkEq "Y is not a NAG" [nagCode Y] ""
checkEq "the read-back keeps the codes" [nagCodes {! $18 $201 }] {1 18 201}
checkEq "an empty move reads back as no codes" [nagCodes 0] {}

puts "\n== a full move refuses a new symbol, and says so =="
reset $fullNoMark
addNag "+="
pump
check "one alert" [expr {[llength $::alerts] == 1}] [llength $::alerts]
checkEq "the alert is the translatable message" \
    [lindex $::alerts 0 2] T:NagLimitReached
checkEq "the alert has no header, it appends to the info line" \
    [lindex $::alerts 0 1] ""
check "the game is untouched" [expr {$::nags eq $fullNoMark}] $::nags
checkEq "nothing was written" $::written 0
checkEq "no undo point was spent" $::undoSaves 0
checkEq "the status bar was refreshed" [lindex $::events 0] notify
checkEq "the message comes after the refresh, or it would be overwritten" \
    [join $::events] {notify alert}

puts "\n== a full move corrects an existing position mark, silently =="
reset $full
addNag "="
pump
checkEq "no alert" [llength $::alerts] 0
checkEq "the assessment is replaced, not added" [llength $::nags] 7
check "the new assessment is on the move" [expr {10 in $::nags}] $::nags
check "the old one is gone" [expr {14 ni $::nags}] $::nags
checkEq "the correction was written" $::written 1
checkEq "and cost exactly one undo point" $::undoSaves 1

puts "\n== a full move corrects an existing move mark, silently =="
reset $full
addNag "?"
pump
checkEq "no alert" [llength $::alerts] 0
check "the new mark is on the move" [expr {2 in $::nags}] $::nags
check "the old one is gone" [expr {1 ni $::nags}] $::nags
checkEq "the count is unchanged" [llength $::nags] 7

puts "\n== a move with room takes the symbol, silently =="
reset $roomy
addNag "N"
pump
checkEq "no alert" [llength $::alerts] 0
check "the symbol is stored" [expr {146 in $::nags}] $::nags
checkEq "the count grew" [llength $::nags] 3
checkEq "the write happened" $::written 1
checkEq "and cost exactly one undo point" $::undoSaves 1

puts "\n== Clear is not a NAG and never reports =="
reset $full
addNag "X"
pump
checkEq "no alert" [llength $::alerts] 0
check "the move marks are gone" [expr {1 ni $::nags}] $::nags
checkEq "the position marks stay" [llength $::nags] 6
checkEq "Clear keeps its undo point, as it always had" $::undoSaves 1

puts "\n== every symbol the UI can send has a code =="
# A menu entry whose symbol the table does not know would silently never
# report, so the table is checked against the menus and buttons themselves.
set menuSyms {}
set fh [open [file join $root tcl windows pgn.tcl] r]
set pgnText [read $fh]
close $fh
set menuPattern "-command \\{::addNag (\[^}\]+)\\}"
foreach {all sym} [regexp -all -inline -- $menuPattern $pgnText] {
    lappend menuSyms $sym
}
check "the PGN context menu has its symbols" [expr {[llength $menuSyms] >= 20}] [llength $menuSyms]
set unknown {}
foreach sym $menuSyms {
    if {$sym in {X Y}} continue
    if {[nagCode $sym] eq ""} { lappend unknown $sym }
}
checkEq "the context menu only sends symbols with a code" $unknown {}

set fh [open [file join $root tcl windows comment.tcl] r]
set commentText [read $fh]
close $fh
# The buttons are built from rows of "label token tooltip" triples inside
# `foreach marks [subst ... { {row} {row} {row} }]`; the token is what a click
# sends to ::addNag, so those are the symbols.
set buttonSyms {}
if {[regexp {foreach marks \[subst -nocommands -novariables \{(.*?)\}\] \{} $commentText -> block]} {
    set words [regexp -all -inline {[^\s{}]+} $block]
    foreach {label sym description} $words {
        lappend buttonSyms $sym
    }
}
set unknown {}
foreach sym $buttonSyms {
    if {[nagCode $sym] eq ""} { lappend unknown $sym }
}
check "the comment window has its symbol buttons" [expr {[llength $buttonSyms] >= 15}] [llength $buttonSyms]
checkEq "the comment window only sends symbols with a code" $unknown {}

puts "\n== the UI entry points all go through addNag =="
# Three ways to put a symbol on a move: the PGN context menu's two submenus, and
# the comment window's symbol buttons. All three must call ::addNag, or one of
# them keeps the old silent behaviour.
check "no submenu item calls sc_pos addNag directly" \
    [expr {[regexp -all {sc_pos addNag} $pgnText] == 0}]
check "the submenus call ::addNag" \
    [expr {[regexp -all -- $menuPattern $pgnText] >= 20}]
check "the symbol buttons call ::addNag" \
    [expr {[regexp -all -- {-command \[list ::addNag \$nag\]} $commentText] == 1}]

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
