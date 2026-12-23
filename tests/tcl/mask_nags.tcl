#!/usr/bin/env tclsh
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# mask_nags.tcl -- NAGs in a Tree mask.
#
#   tclsh tests/tcl/mask_nags.tcl
#
# A symbol button of the Comment Editor that judges the move, filled into a
# mask from a game, shows in the tree's NAG column as the button's own label;
# one that judges the position goes to the move comment instead.

set fails 0
set checks 0
proc checkEq {label got want} {
    incr ::checks
    if {$got eq $want} {
        puts "  ok   $label"
    } else {
        incr ::fails
        puts "  FAIL $label -- got '$got' want '$want'"
    }
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
proc readLines {path} {
    set fh [open [file join $::root $path] r]
    set lines [split [read $fh] "\n"]
    close $fh
    return $lines
}
proc extractProc {lines name} {
    set start [lsearch -glob $lines "proc $name *"]
    set text ""
    foreach line [lrange $lines $start end] {
        append text $line "\n"
        if {$start >= 0 && [info complete $text]} { return $text }
    }
    error "cannot find proc $name"
}

namespace eval ::board {}
namespace eval ::tree::mask {
    variable mask
    array set mask {}
    set emptyNag "  "
    set defaultColor white
    set dirty 0
    set cacheFenIndex "other position"
}
proc ::tree::refresh {args} {}
proc ::tr {key} { return $key }
eval [extractProc [readLines tcl/main.tcl] nagCode]
eval [extractProc [readLines tcl/board.tcl] ::board::_nagDisplay]
set tree [readLines tcl/windows/tree.tcl]
foreach name {moveIndex moveExists getNag setNag getComment setComment toShortFen feedMask
              nagTokens isMoveNag nagSymbols nagText nagCell commentLine
              moveMark mergeNags} {
    eval [extractProc $tree ::tree::mask::$name]
}

# The {label token tooltip} rows of the Comment Editor's buttons.
set buttons {}
foreach line [readLines tcl/windows/comment.tcl] {
    if {[regexp {^\s+(\S+) (\S+) ([A-Z]\w+)$} $line -> label token tip]} {
        lappend buttons [subst -nocommands -novariables $label] $token $tip
    }
}
checkEq "symbol buttons found" [expr {[llength $buttons] / 3 >= 25}] 1

set fen "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
set short [::tree::mask::toShortFen $fen]
# Fills an empty mask (or the current one) with 1.e4 carrying <nags>.
proc fill {nags {keep 0}} {
    if {!$keep} { array unset ::tree::mask::mask }
    ::tree::mask::feedMask $::fen e4 $nags ""
}
proc shown {} { string trim [::tree::mask::nagCell e4 2] }
proc comment {} { string trim [::tree::mask::getComment e4 $::short] }
# How sc_base getGame spells the NAG a button adds.
proc gameSpelling {token} {
    set code [nagCode $token]
    expr {$code <= 6 ? $token : "\$$code"}
}

set moveButtons {ExcellentMove GoodMove InterestingMove DubiousMove PoorMove
                 Blunder OnlyMove BetterIs WorseMove EquivalentMove Novelty}
foreach {label token tip} $buttons {
    fill [gameSpelling $token]
    set ::tree::mask::cacheFenIndex $short
    if {$tip in $moveButtons} {
        checkEq "$tip shows as its button" [shown] $label
        checkEq "$tip stays out of the comment" [comment] ""
    } else {
        checkEq "$tip stays out of the column" [shown] ""
        checkEq "$tip goes to the comment" [comment] $label
    }
}

# Fills from a game move carrying <nags> and the comment <text>.
proc fillText {nags text {keep 0}} {
    if {!$keep} { array unset ::tree::mask::mask }
    ::tree::mask::feedMask $::fen e4 $nags $text
}
fill {! $14 $144}
checkEq "several move NAGs show, the evaluation does not" [shown] "!R"
checkEq "which is in the comment" [comment] "+="
checkEq "the column widens for them" [::tree::mask::nagCell e4 4] "  !R"
checkEq "training reads the move mark" [::tree::mask::moveMark [::tree::mask::getNag e4]] " !"
checkEq "no move mark, no training mark" [::tree::mask::moveMark {$144}] "  "
fill {! $14 $144} 1
checkEq "filling again changes nothing" [comment] "+="

fillText {$14} "good"
fillText {$14} "good" 1
checkEq "nor with a comment in the game" [comment] "+= good"

fill {$144}
fill {!} 1
checkEq "a later move mark goes first" [shown] "!R"
fill {? $16} 1
checkEq "a new move mark replaces the old one" [shown] "?R"
checkEq "and the old one is noted" [comment] "<!>(?!?) +/-"
fill {? $16} 1
checkEq "without repeating anything on a refill" [comment] "<!>(?!?) +/-"

# A mask as it was before: nothing stored is dropped or rewritten.
fill {}
::tree::mask::setNag e4 {$14} $short 0
::tree::mask::setComment e4 {$16 old} $short
fillText {$16} "old" 1
checkEq "a raw \$n comment is not repeated" [comment] {$16 old}
checkEq "a stored evaluation is kept" [::tree::mask::nagTokens [::tree::mask::getNag e4]] {{$14}}
checkEq "but not shown" [shown] ""
fill {!} 1
checkEq "also when a move mark is added" \
    [::tree::mask::nagTokens [::tree::mask::getNag e4]] {! {$14}}
# The line shows what the column leaves out, in front of the comment.
proc line {} {
    ::tree::mask::commentLine [::tree::mask::getNag e4 $::short] \
        [::tree::mask::getComment e4 $::short]
}
fill {}
::tree::mask::setNag e4 " ~" $short 0
checkEq "a stored \"~\" is not in the column" [shown] ""
checkEq "but on the line" [line] "~"
::tree::mask::setComment e4 "first\nsecond" $short
checkEq "in front of the comment" [line] "~ first"
fill {$13} 1
checkEq "a game's Unclear does not repeat it" [line] "~ first"
checkEq "and the stored field stays" [::tree::mask::nagTokens [::tree::mask::getNag e4]] "~"
::tree::mask::setNag e4 {! $14 $201} $short 0
checkEq "stored evaluations too" [line] "+= D first"
checkEq "while the move mark stays in the column" [shown] "!"
checkEq "a stored \"~\" is no move mark" [::tree::mask::moveMark "~"] "  "
set menuText [extractProc $tree ::tree::mask::contextMenu]
checkEq "the mask's menu does not offer it" [string first "~" $menuText] -1

# The NAGs a "foreach nag [ list ... ]" menu in <text> offers.
proc offered {text} {
    if {![regexp {foreach nag \[ list (.*?) \[::tr "None"\]} $text -> items]} { return "" }
    return [lmap nag $items { string trim $nag }]
}
set searchText [extractProc $tree ::tree::mask::searchMask]
checkEq "the mask search offers what the menu stores, and \"~\"" \
    [offered $searchText] [concat [offered $menuText] ~]

puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
