#!/usr/bin/env wish
# Copyright (C) 2027
# SPDX-License-Identifier: GPL-2.0-or-later
#
# preferences_search_app.tcl -- Quick Find finds the settings in Preferences.
#
#   xvfb-run -a ./scidCommunity tests/tcl/preferences_search_app.tcl
#
# ::preferences::settings is a list kept beside the pages it describes. This
# builds every real page and compares: each listed setting is on its page, and
# each checkbutton and radiobutton with words for a label is listed. Then it
# searches and activates settings as a user does, and checks the keys and menu
# states Quick Find depends on in the full application.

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
wm geometry . 1024x768+0+0
update
set w .preferences

puts "the list of settings matches the real pages"
checkEq "it covers the pages, in their order" \
    [lmap {page words settings} [::preferences::settings] {set page}] \
    [dict keys [::preferences::pages]]
::preferences::Open
proc toggles {w} {
    set out {}
    foreach c [winfo children $w] {
        if {[winfo class $c] in {TCheckbutton TRadiobutton}} { lappend out $c }
        lappend out {*}[toggles $c]
    }
    return $out
}
set missing {}
set unlisted {}
set nr 0
foreach {page words settings} [::preferences::settings] {
    $w.options.list selection set $nr
    update
    set found {}
    foreach {labels more} $settings {
        set widget [::preferences::findLabel $w.c.f.$nr [tr [lindex $labels end]]]
        if {$widget eq ""} { lappend missing $page:$labels }
        lappend found $widget
    }
    foreach t [toggles $w.c.f.$nr] {
        # The board size's "Auto" and the numbered border and coordinate styles
        # are found through the board page's own words.
        if {$page eq "OptionsBoard"} { continue }
        if {$t ni $found} { lappend unlisted "$page:[$t cget -text]" }
    }
    incr nr
}
checkEq "every listed setting is on its page" $missing {}
checkEq "every checkbutton and radiobutton is listed" $unlisted {}
check "the Misc. page is there" [expr {"OptionsMisc" in [dict keys [::preferences::pages]]}]
::win::closeWindow $w
update

puts "\nsearching \"annotate\" finds the annotation symbols setting"
proc titles {} { return [lmap it $::quickfind::ui::shownItems {dict get $it title}] }
proc activate {title} {
    set at [lsearch -exact [titles] $title]
    ::quickfind::ui::activateIndex $at
    update
    return $at
}
focus -force .main.board
update
::quickfind::ui::open "annotate"
update
set nag [tr OptionsMovesHighlightLastMoveNag]
check "it is among the results shown first" [expr {$nag in [titles]}] [titles]
activate $nag
set nr [lsearch -exact [dict keys [::preferences::pages]] OptionsMoves]
checkEq "choosing it opens Preferences on the Moves page" \
    [$w.options.list selection] $nr
checkEq "with its checkbutton focused" [focus] $w.c.f.$nr.marksn
checkEq "and pointed out" [$w.c.f.$nr.marksn cget -style] Found.TCheckbutton
set top [expr {[winfo rooty $w.c.f.$nr.marksn] - [winfo rooty $w.c]}]
check "and scrolled into view" [expr {$top >= 0 && $top < [winfo height $w.c]}] $top

::quickfind::ui::open "pref: sound theme"
update
activate [tr SoundsTheme]
checkEq "a setting on another page switches the open window to it" \
    [$w.options.list selection] [lsearch -exact [dict keys [::preferences::pages]] OptionsSounds]

::win::closeWindow $w
update
::quickfind::ui::open "pref: misc"
update
activate [tr OptionsMisc]
checkEq "the Misc. page opens from the search" \
    [$w.options.list selection] [lsearch -exact [dict keys [::preferences::pages]] OptionsMisc]
::win::closeWindow $w
update

puts "\na window built in another language is built again"
::preferences::Show OptionsMoves
update
set ::language F
setLanguage
::preferences::Show OptionsMoves OptionsMovesHighlightLastMoveNag
update
checkEq "the setting is found by its label now" \
    [$w.c.f.$nr.marksn cget -style] Found.TCheckbutton
set ::language E
setLanguage
::win::closeWindow $w
update

puts "\nCtrl+Space opens Quick Find from the board"
set ::spaceKeys 0
rename ::mainBoardSpaceKey ::realSpaceKey
proc ::mainBoardSpaceKey {w} { incr ::spaceKeys; return 1 }
focus -force .main.board
update
event generate .main.board <Control-space>
update
checkEq "the panel opens" $::quickfind::ui::isOpen 1
checkEq "and the board does not play the engine's move" $::spaceKeys 0
::quickfind::ui::close
update
event generate .main.board <space>
checkEq "Space alone still does" $::spaceKeys 1

::enginewin::Open 1
update
set tag $::enginewin::spaceTag(1)
check "the engine window leaves Ctrl+Space to Quick Find" \
    [string match "*::quickfind::ui::open*" [bind $tag <Control-space>]]

text .note
pack .note
focus -force .note
update
event generate .note <Control-space>
update
checkEq "an editable text keeps Ctrl+Space" $::quickfind::ui::isOpen 0
destroy .note

puts "\na disabled submenu disables what is under it"
proc trainingItems {} {
    return [lmap it [::quickfind::collectMenus] {
        if {![string match ".menu.play.training*" [lindex [dict get $it command] 1]]} { continue }
        set it
    }]
}
set before [trainingItems]
check "the training commands are listed" [expr {[llength $before] > 0}]
checkEq "and enabled" [lsort -unique [lmap it $before {dict get $it disabled}]] {{}}
set ::playMode 1
check "in play mode each gives a reason" \
    [expr {"" ni [lmap it [trainingItems] {dict get $it disabled}]}]
set ::ran 0
set first [lindex $before 0]
lassign [dict get $first command] - m idx
set savedCmd [$m entrycget $idx -command]
$m entryconfigure $idx -command {set ::ran 1}
uplevel #0 [dict get $first command]
checkEq "and one listed before does not run" $::ran 0
unset ::playMode
uplevel #0 [dict get $first command]
checkEq "until play mode ends" $::ran 1
$m entryconfigure $idx -command $savedCmd

puts "\nan ECO result shows the ECO Browser when the database is empty"
::quickfind::filterByAwe B90
update
check "it opens" [winfo exists .ecograph]
::quickfind::filterByAwe B90
update
check "and stays open the second time" [winfo exists .ecograph]
checkEq "on the chosen code" $::windows::eco::code B90

puts "\nthe player lookup without years"
set base [sc_base create MEMORY qf_players]
set ::curr_db $base
sc_game new
sc_game tags set -white "Adams, A" -black "Baker, B" -date 2001.02.03
sc_game save 0
checkEq "years are returned by default" [sc_name plist -name Adams] \
    {{1 2001 2001 0 {Adams, A}}}
checkEq "-years 0 leaves them out" [sc_name plist -name Adams -years 0] \
    {{1 0 0 0 {Adams, A}}}
checkEq "a sort by year computes them anyway" \
    [sc_name plist -name Adams -years 0 -sort oldest] {{1 2001 2001 0 {Adams, A}}}
checkEq "Quick Find finds the player" \
    [lmap it [::quickfind::collectPlayers adams] {dict get $it title}] {{Adams, A}}

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
