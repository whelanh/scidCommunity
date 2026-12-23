#!/usr/bin/env wish
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# comment_nags_tk.tcl -- the Comment Window's NAG field, reconciled against the game.
#
#   xvfb-run -a wish tests/tcl/comment_nags_tk.tcl
#
# The field is the user's edit of the move's annotation symbols, so the
# reconcile may only write the difference: a mark the field still holds must
# not be taken off and put back, because AddNag has a fixed capacity and the
# re-add would drop what did not fit. What the game refused has to be said on
# the board's info line, and the field must then show the marks the game holds.
#
# sc_pos is stubbed here with the semantics of src/game.cpp: getNags prints the
# six move marks as symbols and every other mark as "$<code>"; AddNag replaces a
# mark of the same class in place (move marks 1-6, position marks 10-21) and
# refuses an append past MAX_NAGS; sc_pos addNag X/Y removes a class.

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
proc checkCodes {label got want} {
    set g [lsort -integer $got]
    set w [lsort -integer $want]
    check $label [expr {$g eq $w}] "got '$got' want '$want'"
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl windows comment.tcl]
# The game stays at one move here.
proc ::windows::commenteditor::where_ {} { return "" }

# ------------------------------------------------------------------ stubs --
# The game's side of the boundary (src/game.cpp, src/tkscid.cpp).
namespace eval ::stub {
    variable nags {}
    variable clears 0
    variable added {}
    variable alerts {}
    variable undo 0
    variable store 0
}
set ::stub::symCodes {
    !! 3  ! 1  !? 5  ?! 6  ? 2  ?? 4
    N 146  D 201
    +-- 20  +- 18  +/- 16  += 14  = 10  =+ 15  -+ 19  -/+ 17  --+ 21  ~ 13
}
set ::stub::printSym {1 ! 2 ? 3 !! 4 ?? 5 !? 6 ?!}

proc ::stub::removeClass {lo hi} {
    variable nags
    for {set i 0} {$i < [llength $nags]} {incr i} {
        set code [lindex $nags $i]
        if {$code >= $lo && $code <= $hi} {
            set nags [lreplace $nags $i $i]
            return 1
        }
    }
    return 0
}

# Whether AddNag would store the token (src/game.cpp CanAddNag): a mark of a
# class AddNag replaces in place (1-6, 10-21) fits, anything else needs a slot.
proc ::stub::canAdd {token} {
    variable nags
    set code 0
    if {[regexp {^\$?([0-9]+)$} $token -> num]} {
        set code [expr {$num + 0}]
    } elseif {[dict exists $::stub::symCodes $token]} {
        set code [dict get $::stub::symCodes $token]
    }
    if {$code == 0} { return 0 }
    if {$code >= 1 && $code <= 6} {
        foreach old $nags { if {$old >= 1 && $old <= 6} { return 1 } }
    }
    if {$code >= 10 && $code <= 21} {
        foreach old $nags { if {$old >= 10 && $old <= 21} { return 1 } }
    }
    return [expr {[llength $nags] + 1 < 8}]
}

proc ::stub::addNag {token} {
    variable nags
    if {$token eq "X"} { ::stub::removeClass 1 6; return }
    if {$token eq "Y"} { ::stub::removeClass 10 21; return }
    set code 0
    if {[regexp {^\$?([0-9]+)$} $token -> num]} {
        set code [expr {$num + 0}]
    } elseif {[dict exists $::stub::symCodes $token]} {
        set code [dict get $::stub::symCodes $token]
    }
    if {$code == 0} { return }
    if {$code >= 1 && $code <= 6} {
        for {set i 0} {$i < [llength $nags]} {incr i} {
            set old [lindex $nags $i]
            if {$old >= 1 && $old <= 6} {
                set nags [lreplace $nags $i $i $code]
                return
            }
        }
        set nags [linsert $nags 0 $code]
        return
    }
    if {$code >= 10 && $code <= 21} {
        for {set i 0} {$i < [llength $nags]} {incr i} {
            set old [lindex $nags $i]
            if {$old >= 10 && $old <= 21} {
                set nags [lreplace $nags $i $i $code]
                return
            }
        }
    }
    # An append: MAX_NAGS is 8, the array keeps one zero terminator, so seven.
    if {[llength $nags] + 1 >= 8} { return }
    lappend nags $code
}

proc ::stub::nagText {} {
    variable nags
    if {![llength $nags]} { return 0 }
    set out ""
    foreach code $nags {
        if {$code >= 1 && $code <= 6} {
            append out [dict get $::stub::printSym $code] " "
        } else {
            append out "\$$code "
        }
    }
    return $out
}

proc sc_pos {what args} {
    switch -- $what {
        getNags { return [::stub::nagText] }
        clearNags {
            incr ::stub::clears
            lappend ::stub::added clearNags
            set ::stub::nags {}
        }
        addNag {
            set token [lindex $args 0]
            if {[lindex $args 1] eq "-check"} { return [::stub::canAdd $token] }
            lappend ::stub::added $token
            ::stub::addNag $token
            return 1
        }
        default { return "" }
    }
}

proc undoFeature {args} { incr ::stub::undo }
namespace eval ::notify {}
proc ::notify::PosChanged {args} {}
proc tr {tag args} { return $tag }
namespace eval ::board {}
proc ::board::setInfoAlert {args} { lappend ::stub::alerts $args }

# -------------------------------------------------------------- the window --
frame .main
frame .main.board
pack .main .main.board
frame .test
frame .test.nf
ttk::entry .test.nf.text
pack .test .test.nf .test.nf.text
set ::windows::commenteditor::w_ .test

proc resetStub {codes} {
    set ::stub::nags $codes
    set ::stub::clears 0
    set ::stub::added {}
    set ::stub::alerts {}
    set ::stub::undo 0
    set ::windows::commenteditor::undoNAGs_ 1
}
proc typeField {text} {
    .test.nf.text delete 0 end
    .test.nf.text insert end $text
}
proc fieldText {} { return [string trim [.test.nf.text get]] }
proc reconcile {} { ::windows::commenteditor::storeNAGs_ }

# A full move: one move mark, one position mark, and five marks of no class
# AddNag can take off (Novelty, Diagram and the plain "$<code>" marks).
set fullMove {1 10 8 22 26 35 146}
proc fullField {{over "!"}} {
    set out [list $over]
    foreach code {10 8 22 26 35 146} { lappend out "\$$code" }
    return [join $out " "]
}

puts "\na full move keeps the marks the edit did not touch"

resetStub $fullMove
typeField [fullField "!!"]
reconcile
checkCodes "only the move mark changed" $::stub::nags {3 10 8 22 26 35 146}
checkEq "the move still holds seven marks" [llength $::stub::nags] 7
check "and nothing was cleared and rewritten" [expr {$::stub::clears == 0}] $::stub::added
checkEq "the mark class was taken off by class, not by clearing" \
    [lsearch -exact $::stub::added X] 0
checkEq "only the difference was written" $::stub::added {X !!}
foreach code {10 8 22 26 35 146} {
    check "untouched mark \$$code is still stored" \
        [expr {[lsearch -exact $::stub::nags $code] >= 0}] $::stub::nags
}
checkEq "no alert on a successful edit" [llength $::stub::alerts] 0
checkEq "the edit cost one undo point" $::stub::undo 1
checkEq "the field still shows what the user typed" [fieldText] [fullField "!!"]

puts "\nmore symbols than fit are reported, and the field shows what is held"

resetStub $fullMove
typeField "[fullField "!"] += "
reconcile
checkEq "nothing was dropped from the move" [llength $::stub::nags] 7
checkCodes "the move still holds exactly its seven marks" $::stub::nags $fullMove
checkEq "the overflow is reported once" [llength $::stub::alerts] 1
checkEq "with the annotation-symbols header" [lindex $::stub::alerts 0 1] AnnotationSymbols
checkEq "and a translatable sentence" [lindex $::stub::alerts 0 2] NagSymbolsNotStored
checkEq "the field is reset to the game's marks" [fieldText] [string trim [::stub::nagText]]
check "the reset field names the move mark as a symbol" \
    [string match {! *} [fieldText]] [fieldText]

puts "\na single symbol still adds"

resetStub {}
typeField "??"
reconcile
checkCodes "the typed mark is stored" $::stub::nags {4}
checkEq "no alert" [llength $::stub::alerts] 0
checkEq "nothing was cleared" $::stub::clears 0
checkEq "the field keeps the typed spelling" [fieldText] "??"
checkEq "and the write cost one undo point" $::stub::undo 1

puts "\nan edit that only adds a symbol the move has no room for writes nothing"

# A full move holding no assessment mark: "+=" is a genuinely new symbol, so
# AddNag refuses it and nothing is stored. The alert and the field reset stay
# as they were, and an edit that writes nothing must not spend an undo point.
resetStub {1 146 8 22 26 35 148}
typeField "! \$146 \$8 \$22 \$26 \$35 \$148 +="
reconcile
checkCodes "the move is untouched" $::stub::nags {1 146 8 22 26 35 148}
checkEq "nothing was written" $::stub::added {}
checkEq "no undo point was spent" $::stub::undo 0
checkEq "the overflow is reported once" [llength $::stub::alerts] 1
checkEq "and the field shows what the game holds" [fieldText] [string trim [::stub::nagText]]

puts "\na single symbol still clears"

resetStub {2 14}
typeField ""
reconcile
checkEq "the move holds nothing" [llength $::stub::nags] 0
checkEq "both classes were taken off by class" $::stub::added {X Y}
checkEq "and nothing was cleared and rewritten" $::stub::clears 0
checkEq "no alert" [llength $::stub::alerts] 0

puts "\nan assessment is corrected on a full move"

resetStub $fullMove
typeField "! += \$8 \$22 \$26 \$35 \$146"
reconcile
checkCodes "the position mark was replaced, not added" $::stub::nags {1 14 8 22 26 35 146}
checkEq "the move still holds seven marks" [llength $::stub::nags] 7
checkEq "no alert" [llength $::stub::alerts] 0
checkEq "the correction went through Y, not a clear" $::stub::added {Y +=}

puts "\nmarks with no class of their own are written back losslessly"

resetStub {1 146 10}
typeField "! \$10"
reconcile
checkCodes "the novelty is gone and the rest survived" $::stub::nags {1 10}
checkEq "which needs the one clear" $::stub::clears 1
checkEq "no alert: the field fits" [llength $::stub::alerts] 0

resetStub {1 146 8 22 26 35 10}
typeField "! \$8 \$10 \$22 \$26 \$35 \$51 \$52"
reconcile
checkEq "an overflow on the write-back path is reported" [llength $::stub::alerts] 1
checkEq "and the field shows what the game holds" [fieldText] [string trim [::stub::nagText]]
checkCodes "the move kept the seven marks that fit" $::stub::nags {1 8 10 22 26 35 51}

puts "\na second mark of an occupied class does not replace the kept one"

resetStub $fullMove
typeField "[fullField "!"] +- "
reconcile
checkCodes "the move is untouched" $::stub::nags $fullMove
checkEq "nothing was written" $::stub::added {}
checkEq "no undo point was spent" $::stub::undo 0
checkEq "the clash is reported" [llength $::stub::alerts] 1
checkEq "and the field shows the mark that is stored" [fieldText] [string trim [::stub::nagText]]

puts "\na spelling the parser knows is the same mark to the field"

# $14 is shown by getNags as "+=", and "+/=" is what game_parseNag calls it too.
# A field that only knew one spelling would read the other as an unknown token
# and take the stored mark off.
resetStub {14}
typeField "+/="
reconcile
checkCodes "the stored mark is kept" $::stub::nags {14}
checkEq "nothing was written" $::stub::added {}
checkEq "no alert" [llength $::stub::alerts] 0

puts "\nx is the weak-point mark, not an unknown token"

resetStub {147}
typeField "x"
reconcile
checkCodes "the stored mark is kept" $::stub::nags {147}
checkEq "nothing was written" $::stub::added {}

puts "\na rewrite restores the retained marks before the new ones"

# One slot is freed by dropping the novelty and the field asks for two new
# marks: the retained ones go back first, or the move is full before they
# are restored and one of them is lost.
resetStub {1 10 8 22 26 35 146}
typeField "! \$40 \$41 \$10 \$8 \$22 \$26 \$35"
reconcile
set after $::stub::nags
checkEq "the move is full, not over" [llength $after] 7
foreach kept {1 10 8 22 26 35} {
    check "the retained mark $kept survived" \
        [expr {[lsearch -exact $after $kept] >= 0}] $after
}

puts "\na rewrite writes back only the marks the edit kept or added"

# Removing the novelty forces the move cleared and written back from the field.
# The typed "+-" clashes with the position mark the user kept, so it must not be
# written: AddNag would let it replace $10.
resetStub {1 146 10}
typeField "! \$10 +-"
reconcile
checkCodes "the kept position mark survived the rewrite" $::stub::nags {1 10}
checkEq "the clash is reported" [llength $::stub::alerts] 1

puts "\ntwo marks of one class are one mark too many"

resetStub {}
typeField "!? ??"
reconcile
checkCodes "the move holds the last one typed, as AddNag does" $::stub::nags {4}
checkEq "the conflict is reported rather than hidden" [llength $::stub::alerts] 1
checkEq "and the field shows the mark that is stored" [fieldText] "??"

puts "\nspellings are compared as marks, and typing is not interrupted"

resetStub {14}
typeField "+="
reconcile
checkCodes "the field and the game already agree" $::stub::nags {14}
checkEq "so nothing is written" $::stub::added {}
checkEq "and no alert" [llength $::stub::alerts] 0
checkEq "the field keeps its spelling" [fieldText] "+="

resetStub {}
typeField "+"
reconcile
checkEq "a half-typed symbol writes nothing" $::stub::added {}
checkEq "and does not alert" [llength $::stub::alerts] 0
checkEq "leaving the user free to finish it" [fieldText] "+"

puts "\nno existing marks: nothing to do, nothing said"

resetStub {}
typeField ""
reconcile
checkEq "no write" $::stub::added {}
checkEq "no undo point" $::stub::undo 0
checkEq "no alert" [llength $::stub::alerts] 0

puts "\na session without a board still edits"

resetStub {}
typeField "!"
rename ::board::setInfoAlert {}
check "reconciling with no board command raises nothing" [expr {![catch {reconcile}]}]
checkCodes "and the mark is still stored" $::stub::nags {1}
proc ::board::setInfoAlert {args} { lappend ::stub::alerts $args }

resetStub $fullMove
typeField "[fullField "!"] +- "
destroy .main.board
check "an overflow with no board widget raises nothing" [expr {![catch {reconcile}]}]
checkCodes "and still loses nothing" $::stub::nags $fullMove
frame .main.board
pack .main.board

puts "\nthe new sentence is translated where the symbols are"

set langdir [file join $root tcl lang]
set withSymbols 0
set missing {}
foreach file [lsort [glob -nocomplain [file join $langdir *.tcl]]] {
    set fh [open $file r]
    set data [read $fh]
    close $fh
    if {[string first "AnnotationSymbols" $data] < 0} { continue }
    incr withSymbols
    if {[string first "NagSymbolsNotStored" $data] < 0} {
        lappend missing [file tail $file]
    }
}
check "the language files carrying the symbol label were all found" \
    [expr {$withSymbols >= 20}] $withSymbols
checkEq "each of them carries the new key" $missing {}
set fh [open [file join $langdir english.tcl] r]
set english [read $fh]
close $fh
check "english.tcl has the English sentence" \
    [string match {*NagSymbolsNotStored*} $english]
check "and it says what the field is showing" \
    [string match {*the field shows the symbols the game holds*} $english]

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
