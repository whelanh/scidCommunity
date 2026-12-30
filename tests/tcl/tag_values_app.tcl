#!/usr/bin/env wish
# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# tag_values_app.tcl -- the list of annotators of the Header Search window:
# the names, their number of games and of games with text, the sort orders, the search for one
# annotator, and the replacement of several spellings with one.
#
#   xvfb-run -a ./scidCommunity tests/tcl/tag_values_app.tcl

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
# Answer the message boxes and keep their text.
set boxes {}
set answer yes
proc tk_messageBox {args} {
    lappend ::boxes [dict get $args -message]
    return $::answer
}

set tmp [file join [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) : [pwd]}] \
    "scid-tagvalues-[pid]-[clock milliseconds]"]
file mkdir $tmp
set base [sc_base create SCID5 [file join $tmp annotated]]
proc values {tag} { return [sc_base tagvalues $::base $tag] }
# {value games} without the games with text.
proc counts {{tag Annotator}} {
    set res {}
    foreach {value games written} [values $tag] { lappend res $value $games }
    return $res
}
set muller "M\u00fcller, Karsten"
foreach {white annotator} [list A "Tatai, Stefano" B "S Tatai" C "Tatai, Stefano" \
        D "" E $muller F "Zz" G "Zz" H "Zz" I "S Tatai & Zz"] {
    set tags "\[White \"$white\"\]\n\[Black \"X\"\]\n\[Opening \"Test $white\"\]\n"
    if {$white eq "D"} { append tags "\[Annotator \"\"\]\n" }
    if {$annotator ne ""} { append tags "\[Annotator \"$annotator\"\]\n" }
    set file [file join $tmp $white.pgn]
    set h [open $file w]
    fconfigure $h -encoding utf-8
    puts $h "$tags\n1. e4 {A comment} e5 (1... c5 2. Nf3) 2. Nf3 *"
    close $h
    sc_base import $base $file
}
check "nine games" [sc_base numGames $base] 9

# ------------------------------------------------------------- the commands --
check "values and their number of games" [counts] \
    [list $muller 1 "S Tatai" 1 "S Tatai & Zz" 1 "Tatai, Stefano" 2 "Zz" 3]
check "the tag name ignores case, as in a search" \
    [counts annotator] [counts]
check "an unused tag has no values" [values NoSuchTag] {}
check "an empty replacement is refused" \
    [catch {sc_base tagreplace $base Annotator "" "Zz"}] 1
check "a replacement too long to be stored is refused" \
    [catch {sc_base tagreplace $base Annotator [string repeat x 256] "Zz"}] 1

# ------------------------------------------------------- games with text --
set textBase [sc_base create MEMORY text]
foreach {annotator comment} [list \
    Words "White has a lasting initiative on the kingside" \
    Late "" \
    Clock "\[%emt 0:00:01\] \[%eval 0.35\] \[%csl Ge4 the words in a command do not count\]" \
    Tester "163MB, Hiarcs80.ctg, A1200 (e6)" \
    Markup "<span foreground=\"red\">e4</span> <b>good</b>" \
    Russian "\u0411\u0435\u043b\u044b\u0435 \u0441\u0442\u043e\u044f\u0442 \u043b\u0443\u0447\u0448\u0435 \u043f\u043e\u0441\u043b\u0435 \u0440\u0430\u0437\u043c\u0435\u043d\u0430" \
    Chinese "\u767d\u65b9\u5360\u4f18\u52bf"] {
    set file [file join $tmp text.pgn]
    set h [open $file w]
    fconfigure $h -encoding utf-8
    set late [expr {$annotator eq "Late" ? "{This move gives Black an easy game}" : ""}]
    puts $h "\[White \"$annotator\"\]\n\[Annotator \"$annotator\"\]\n"
    puts $h "1. e4 {$comment} e5 (1... c5 2. Nf3 $late) 2. Nf3 *"
    close $h
    sc_base import $textBase $file
}
set written {}
foreach {value games n} [sc_base tagvalues $textBase Annotator] {
    if {$n} { lappend written $value }
}
check "only comments in words count, also in a variation and in other scripts" \
    $written {Chinese Late Russian Words}
sc_base close $textBase

# --------------------------------------------------------------- the window --
sc_base switch $base
sc_game load 2
::notify::DatabaseChanged
settle
::search::header $base
settle
set s .wnd_HeaderSearch
::search::header::defaults
proc rows {w} {
    return [lmap i [$w.list.tree children {}] {$w.list.tree item $i -values}]
}
proc names {w} { return [lmap r [rows $w] {lindex $r 0}] }

$s.options.tagpair.list invoke
settle
set w $s.tagvalues
check "the button opens the list" [winfo exists $w] 1
check "sorted by name" [names $w] \
    [list $muller "S Tatai" "S Tatai & Zz" "Tatai, Stefano" "Zz"]
::search::tagvalues::sortBy_ $w games
check "sorted by games, the largest first" [lrange [rows $w] 0 1] \
    {{Zz 3 0} {{Tatai, Stefano} 2 0}}
::search::tagvalues::sortBy_ $w games
check "a second click reverses it" [lindex [rows $w] end] {Zz 3 0}
::search::tagvalues::sortBy_ $w value
check "nothing selected, nothing to do" \
    [list [$w.buttons.search instate disabled] [$w.replace.do instate disabled]] {1 1}

::search::tagvalues::select_ $w [list "S Tatai"]
settle
$w.buttons.search invoke
settle
check "a search finds that annotator alone" [sc_filter count $base dbfilter] 1
check "the list stays open" [winfo exists $w] 1

::search::tagvalues::select_ $w [list "S Tatai" "Tatai, Stefano"]
settle
check "the most used spelling is proposed" $::search::tagvalues::new_($w) "Tatai, Stefano"
check "a search needs one name" [$w.buttons.search instate disabled] 1
set answer no
$w.replace.do invoke
settle
check "No changes nothing" [dict get [counts] "S Tatai"] 1
set answer yes
set boxes {}
$w.replace.do invoke
settle
check "one question, with the number of games changed" $boxes \
    [list [format [::tr TagValuesConfirm] Annotator 1 "Tatai, Stefano"]]
check "the two spellings are one" [counts] \
    [list $muller 1 "S Tatai & Zz" 1 "Tatai, Stefano" 3 "Zz" 3]
check "the list shows it" [names $w] [list $muller "S Tatai & Zz" "Tatai, Stefano" "Zz"]
check "the open game has the new name too" \
    [string match {*Annotator "Tatai, Stefano"*} [sc_game tags get Extra]] 1
sc_game load 1
sc_game load 2
set pgn [sc_game pgn]
check "the other tags, the moves and the comments are kept" \
    [list [string match {*Opening "Test B"*} $pgn] \
        [string match "*A comment*" $pgn] [string match "*c5*" $pgn]] {1 1 1}

# A replacement stopped halfway keeps the games already changed, so the open
# game must follow: saving it would bring the old name back.
set many [sc_base create MEMORY many]
set file [file join $tmp many.pgn]
set h [open $file w]
for {set i 0} {$i < 1500} {incr i} {
    puts $h "\[White \"W$i\"\]\n\[Annotator \"Old\"\]\n\n1. e4 *\n"
}
close $h
sc_base import $many $file
sc_base switch $many
sc_game load 1
rename ::progressCallBack ::real_progressCallBack
proc ::progressCallBack {done args} {
    if {$done eq "init"} { return "100 100" }
    if {$done > 0} { return -code break }
}
# The progress is reported only every few milliseconds: the names that no game
# has make the replacement slow enough to be stopped.
set stopped [catch {
    sc_base tagreplace $many Annotator New {*}[lrepeat 100000 Odd] Old
}]
rename ::progressCallBack {}
rename ::real_progressCallBack ::progressCallBack
set left [sc_base tagvalues $many Annotator]
check "a stopped replacement has changed some of the games" \
    [list $stopped [expr {[lindex $left 1] > 0}] [expr {[lindex $left 4] > 0}]] {1 1 1}
check "and the open game with them" \
    [string match {*Annotator "New"*} [sc_game tags get Extra]] 1
sc_base switch $base
sc_base close $many

# One game with unreadable tags must not hide the others: a real database had
# one, and the list failed with the error "406" (ERROR_Decode).
sc_base close $base
set file [file join $tmp annotated.sg5]
set h [open $file r+b]
set data [read $h]
# The value is stored after its length: a length past the end is an error.
seek $h [expr {[string last "Test I" $data] - 1}]
puts -nonewline $h "\xff"
close $h
set base [sc_base open SCID5 [file join $tmp annotated]]
check "a damaged game is skipped" [counts] \
    [list $muller 1 "Tatai, Stefano" 3 "Zz" 3]
check "also by a replacement" [sc_base tagreplace $base Annotator "Zz 2" "Zz"] 3
sc_base tagreplace $base Annotator "Zz" "Zz 2"

# Strip PGN tags rewrites the games with the same code.
check "stripping a tag changes the readable games" [sc_base strip $base Opening] 8
check "and leaves the other tags" [list [counts Opening] \
    [dict get [counts] Zz]] {{} 3}

# ------------------------------------------------------ a read-only database --
destroy $w
sc_base close $base
# File permissions do not stop every user, so only the answer is read-only.
set base [sc_base open SCID5 [file join $tmp annotated]]
rename sc_base real_sc_base
proc sc_base {args} {
    if {[lindex $args 0] eq "isReadOnly"} { return 1 }
    return [uplevel 1 [list real_sc_base {*}$args]]
}
set ::search::target_($s) [dict create kind databases paths [list [::dbselect::PathOf $base]]]
::search::targetChanged_ $s
::search::tagvalues::Open $s
settle
::search::tagvalues::select_ $w [list "Zz"]
settle
set ::search::tagvalues::new_($w) "Other"
set boxes {}
$w.replace.do invoke
settle
check "a read-only database is refused, not changed" \
    [list [string match "*[::tr ErrReadOnly]" [lindex $boxes 0]] [llength $boxes] \
        [dict get [counts] Zz]] {1 1 3}

set ::sTagName NoSuchTag
set boxes {}
$s.options.tagpair.list invoke
settle
check "a tag nobody uses says so" $boxes [list [format [::tr TagValuesNone] NoSuchTag]]
check "and opens no list" [winfo exists $w] 0

destroy $s
sc_base close $base
file delete -force $tmp
puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
