# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# analysis_prefs_tk.tcl -- build the Analysis preferences page under Tk.
#
#   wish tests/tcl/analysis_prefs_tk.tcl
#   xvfb-run -a wish tests/tcl/analysis_prefs_tk.tcl   (no display)
#
# The Evaluation Bar Range setting: the page builds, the spinbox starts on the
# stored default, accepts 4 and 20, refuses out-of-range and non-integer
# entries, and storing a value changes the board's eval-bar range.
# The scid environment is stubbed; nothing here touches a database.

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

# --------------------------------------------------------------- environment --
proc tr {tag args} {
    if {[llength $args]} { return [lindex $args 0] }
    switch -- $tag {
        OptionsEvalBarRange { return "Evaluation Bar Range" }
    }
    return $tag
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
namespace eval ::board {}
set ::scidImgDir [file join $root img]
set ::boardStyles {Default}
set ::boardStyle Default
set ::boardSize 40
image create photo texLite -width 20 -height 20
image create photo texDark -width 20 -height 20
set ::boardfile_lite texLite
set ::boardfile_dark texDark
set ::borderwidth 5
set ::squareColor_lite "#ffffff"
set ::squareColor_dark "#888888"
set ::glossOfDanger 0
set ::arrowLastMove 0
set ::highlightLastMoveColor "#ff0000"
set ::highlightLastMoveNag 0
set ::highlightLastMoveEval 0
set ::START "RNBQKBNRPPPPPPPP................................pppppppprnbqkbnr"
set ::NAG ""
set ::MATE 0
set ::ATEND 0
set ::RESULT "*"
set ::MOVEUCI "e2e4"
set ::BOARD $::START
proc ::applyThemeColor_background {args} {}
proc ::applyThemeStyle {args} {}
proc sc_pos {args} {
    switch -- [lindex $args 0] {
        getNags { return $::NAG }
        isMate  { return $::MATE }
        isAt    { return $::ATEND }
        attacks { return {} }
    }
    return $::BOARD
}
proc sc_game {args} {
    if {[lindex $args 0] eq "tag"} { return $::RESULT }
    if {[lindex $args 1] eq "previousMoveUCI"} { return $::MOVEUCI }
    return ""
}

source [file join $root tcl board.tcl]
source [file join $root tcl windows preferences.tcl]

::board::new .b 40

# ---------------------------------------------------------------- build page --
puts "\nthe Analysis page"
ttk::frame .page
::preferences::analysis .page
update

set sb .page.range
checkEq "the page has a spinbox" [winfo class $sb] "TSpinbox"
checkEq "the label reads Evaluation Bar Range" [.page.rangeLabel cget -text] "Evaluation Bar Range:"
checkEq "the spinbox shows the stored default 4" $::preferences::evalBarRangeDisplay 4
check "the spinbox spans 4 to 20" \
    [expr {double([$sb cget -from]) == 4 && double([$sb cget -to]) == 20}] \
    "from=[$sb cget -from] to=[$sb cget -to]"
check "the spinbox increments by one" \
    [expr {double([$sb cget -increment]) == 1}]
check "the spinbox is wired to the display variable" \
    [expr {[$sb cget -textvariable] eq "::preferences::evalBarRangeDisplay"}]

# -------------------------------------------------- stores 4 and 20, updates board --
set ::preferences::evalBarRangeDisplay 4
::preferences::applyEvalBarRange
checkEq "accepts 4" $::board::evalBarRange 4
set ::preferences::evalBarRangeDisplay 20
::preferences::applyEvalBarRange
checkEq "accepts 20" $::board::evalBarRange 20
checkEq "the board's eval-bar range follows the setting" \
    $::board::_evalbarMaxScore(.b) 20

# ------------------------------------------------------- refuses bad entries --
check "key validation refuses 3" [expr {![::preferences::validateEvalBarRange 3]}]
check "key validation refuses 21" [expr {![::preferences::validateEvalBarRange 21]}]
check "key validation refuses non-digits" \
    [expr {![::preferences::validateEvalBarRange "wide"]}]
check "key validation allows an in-range value" \
    [expr {[::preferences::validateEvalBarRange 12]}]
check "key validation allows a cleared field while retyping" \
    [expr {[::preferences::validateEvalBarRange ""]}]

# An entry that bypasses key validation (a paste, a programmatic write) must
# not be stored: applyEvalBarRange keeps the stored value and puts it back.
set ::preferences::evalBarRangeDisplay 3
::preferences::applyEvalBarRange
checkEq "an out-of-range entry is not stored" $::board::evalBarRange 20
checkEq "the field returns to the stored value" $::preferences::evalBarRangeDisplay 20

set ::preferences::evalBarRangeDisplay "wide"
::preferences::applyEvalBarRange
checkEq "a non-integer entry is not stored" $::board::evalBarRange 20
checkEq "the field returns to the stored value after a non-integer" \
    $::preferences::evalBarRangeDisplay 20

set ::preferences::evalBarRangeDisplay ""
::preferences::applyEvalBarRange
checkEq "an empty entry is not stored" $::board::evalBarRange 20
checkEq "the field returns to the stored value after an empty entry" \
    $::preferences::evalBarRangeDisplay 20

# ------------------------------------------------------- default on a new page --
::board::setEvalBarRange 4
destroy .page
ttk::frame .page
::preferences::analysis .page
update
checkEq "a fresh page opens on the stored 4" $::preferences::evalBarRangeDisplay 4

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
