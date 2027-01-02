#!/usr/bin/env wish
# Copyright (C) 2026
# SPDX-License-Identifier: GPL-2.0-or-later
#
# quickfind_gui.tcl -- Tk/Ttk harness for the Quick Find bar (.qfbar embedded
# in the X11 topbar after Help) and in-window overlay panel (.qfpanel).
#
#   xvfb-run -n 205 -s "-screen 0 1280x1024x24" wish tests/tcl/quickfind_gui.tcl

set fails 0
set checks 0

proc bgerror {msg} {
    incr ::fails
    puts "  FAIL background error: $msg"
    return
}

proc check {label cond {detail ""}} {
    incr ::checks
    if {$cond} {
        puts "  ok   $label"
    } else {
        incr ::fails
        if {$detail eq ""} {
            puts "  FAIL $label"
        } else {
            puts "  FAIL $label -- $detail"
        }
    }
}

proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "got '$got' want '$want'"
}

proc settle {} {
    update idletasks
    update
}

set root [file normalize [file join [file dirname [info script]] .. ..]]

set tmpBase [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR)
                 : [info exists ::env(TEMP)]   ? $::env(TEMP) : "/tmp"}]
set tmpDir [file join $tmpBase "scid_quickfind_gui-[pid]-[clock milliseconds]"]
file mkdir $tmpDir
set statePath [file join $tmpDir "quickfind.dat"]
proc scidConfigFile {type} {
    if {$type eq "quickfind"} { return $::statePath }
    return [file join $::tmpDir "$type.dat"]
}

set ::windowsOS 0
set ::macOS 0
set ::unixOS 1
set ::MB3 3
set ::windowsDock 1
set ::language E
set ::curr_db 1
set ::clipbase_db 9
array set ::tr {
    Board "Board"
}
proc tr {tag args} {
    if {[info exists ::tr($tag)]} { return $::tr($tag) }
    return $tag
}

# Load real English catalogue entries into ::tr / ::helpMessage.
set ::optionsFile [file join $tmpDir "options.dat"]
proc menuText {lang tag label underline {help ""}} {
    set ::menuLabel($lang,$tag) $label
    set ::menuUnder($lang,$tag) $underline
    if {![info exists ::tr($tag)]} { set ::tr($tag) $label }
    if {$help ne ""} { set ::helpMessage($lang,$tag) $help }
}
proc translate {lang tag text} {
    set ::tr($tag) $text
}
proc helpMsg {lang btn text} {
    set ::helpMessage($lang,$btn) $text
}
source [file join $root tcl lang english.tcl]
setLanguage_E

# Real docking layer + minimal CreateMainBoard stub for layout_restore tests.
image create photo tb_close
source [file join $root tcl utils win.tcl]
set ::docking::prev_nb {}

proc ::CreateMainBoard {w} {
    if {![winfo exists $w.board]} {
        canvas $w.board -width 320 -height 320 -takefocus 1
        pack $w.board -fill both -expand 1
    }
}

# Action tracking stubs.
set ::dispatched {}
namespace eval ::windows::gamelist {}
namespace eval ::windows::switcher {}
namespace eval ::windows::eco {}
namespace eval ::pgn {}
namespace eval ::enginewin {}
namespace eval ::preferences {}
proc ::windows::gamelist::Open {args} { lappend ::dispatched "gamelist" }
proc ::windows::switcher::Open {args} { lappend ::dispatched "switcher" }
proc ::windows::eco::OpenClose {args} { lappend ::dispatched "eco" }
proc ::pgn::OpenClose {args}          { lappend ::dispatched "pgn" }
proc ::enginewin::Open {args}         { lappend ::dispatched [list "engine" {*}$args] }
proc ::preferences::Open {args}       { lappend ::dispatched "prefs" }
proc ::helpWindow {topic args}        { lappend ::dispatched [list "help" $topic] }

# Build a representative menu tree with >15 entries plus a disabled entry.
menu .menu -tearoff 0
. configure -menu .menu
menu .menu.helpmenu -tearoff 0
menu .menu.tools -tearoff 0
.menu add cascade -label "Tools" -menu .menu.tools
.menu add cascade -label "Help" -menu .menu.helpmenu
.menu.helpmenu add command -label "Contents" \
    -command [list lappend ::dispatched "help_contents"]
.menu add command -image tb_close -command [list lappend ::dispatched "mirrored_toolbar"]
for {set i 1} {$i <= 16} {incr i} {
    set lbl [format "Analysis Utility %02d" $i]
    .menu.tools add command -label $lbl \
        -accelerator [expr {$i == 1 ? "Ctrl+Shift+U" : ""}] \
        -command [list lappend ::dispatched "tool_$i"]
    set ::MenuLabels(.menu.tools,[expr {$i - 1}]) "ToolTag$i"
}
.menu.tools add command -label "Compact ReadOnly Action" -state disabled \
    -command [list lappend ::dispatched "should_never_run"]
set ::MenuLabels(.menu.tools,16) "FileMaintCompact"
for {set i 1} {$i <= 3} {incr i} {
    .menu.tools add command -label "CrossGrid Action $i" \
        -command [list lappend ::dispatched "crossgrid_cmd_$i"]
    set ::MenuLabels(.menu.tools,[expr {16 + $i}]) "CrossGridTag$i"
}
proc sc_base {sub args} {
    switch -- $sub {
        isReadOnly { return 1 }
        numGames   { return 0 }
        list       { return {} }
    }
    return ""
}

array set ::helpTitle {
    Contents       "scidCommunity Help Contents"
    CQL            "Chess Query Language (CQL)"
    Searches       "Searches in scidCommunity"
    CrossGridHelp1 "CrossGrid Manual 1"
    CrossGridHelp2 "CrossGrid Manual 2"
}

# Set up initial main window geometry and a real layout in slot 1.
wm geometry . 1024x768+0+0
settle

set ::docking::layout_list(1) [list \
    [list MainWindowGeometry 1024x768+0+0 ""] \
    [list [list .pw horizontal {}] [list TNotebook .pw.nb {.main}]]]
::docking::layout_restore 1
settle

source [file join $root tcl tools quickfind_core.tcl]
source [file join $root tcl tools quickfind_ui.tcl]
::quickfind::ui::ensureMounted
settle

# --------------------------------------------------------- bar mount & layout --
puts "== .qfbar mounting, toggle, and layout_restore survival =="

check ".qfbar exists" [winfo exists .qfbar]
check ".qfbar.box.entry exists" [winfo exists .qfbar.box.entry]
check ".qfbar is mapped when showTopBar is 1" [winfo ismapped .qfbar]
check ".topbar replaces the native .menu menubar" \
    [expr {[winfo exists .topbar] && [. cget -menu] eq ""}]
check "Help menu button exists in .topbar" \
    [expr {[winfo exists .topbar.mb1] && [.topbar.mb1 cget -text] eq "Help"}]
set packedSlaves [pack slaves .]
checkEq ".topbar is packed first (before .pw)" [lindex $packedSlaves 0] ".topbar"
check ".pw is packed after .topbar" [expr {[lsearch -exact $packedSlaves ".pw"] > 0}]
check ".topbar sits visually above .pw" [expr {[winfo y .topbar] < [winfo y .pw]}]
checkEq ".qfbar is placed inside the topbar spacer" \
    [winfo manager .qfbar] "place"
check ".qfbar sits on the same row, right after Help" \
    [expr {[winfo rootx .qfbar] >= [winfo rootx .topbar.mb1] + [winfo width .topbar.mb1] &&
           [winfo rooty .qfbar] <= [winfo rooty .topbar.mb1] + [winfo height .topbar.mb1]}]
check ".qfbar sits above .pw without taking a packed row" \
    [expr {[winfo rooty .qfbar] + [winfo height .qfbar] <= [winfo rooty .pw] + 2}]
check "toolbar icon after Help is mirrored after the Quick Find bar" \
    [expr {[winfo exists .topbar.cmd2] &&
           [winfo rootx .topbar.cmd2] >= [winfo rootx .qfbar] + [winfo width .qfbar]}]

set ::quickfind::showTopBar 0
::quickfind::ui::applyBarVisibility
settle
checkEq ".qfbar unmaps when showTopBar is 0" [winfo ismapped .qfbar] 0
checkEq ".qfbar spacer is unpacked when showTopBar is 0" \
    [winfo manager .topbar.qfspacer] ""

set ::quickfind::showTopBar 1
::quickfind::ui::applyBarVisibility
settle
checkEq ".qfbar remounts when showTopBar is 1" [winfo ismapped .qfbar] 1
checkEq ".qfbar is placed back after Help" [winfo manager .qfbar] "place"
check "spacer is repacked after Help" \
    [expr {[winfo manager .topbar.qfspacer] eq "pack" &&
           [winfo rootx .qfbar] > [winfo rootx .topbar.mb1]}]

# Layout restore must preserve .topbar, .qfbar and .qfpanel and keep .topbar
# before .pw.
::docking::layout_restore 1
settle
check ".topbar survives ::docking::layout_restore" [winfo exists .topbar]
check ".qfbar survives ::docking::layout_restore" [winfo exists .qfbar]
check ".qfpanel survives ::docking::layout_restore" [winfo exists .qfpanel]
check ".qfbar remains mapped after layout_restore" [winfo ismapped .qfbar]
checkEq ".topbar remains packed before .pw after layout_restore" \
    [lindex [pack slaves .] 0] ".topbar"
checkEq ".qfbar remains placed after layout_restore" \
    [winfo manager .qfbar] "place"

# -------------------------- placement preference: separate row (Misc page) -
puts "\n== placement toggle: own row restores native menubar and packed .qfbar =="

set ::quickfind::barInOwnRow 1
::quickfind::ui::applyBarPlacement
settle
check ".topbar is removed in own-row mode" [expr {![winfo exists .topbar]}]
checkEq "native .menu menubar is restored" [. cget -menu] ".menu"
checkEq ".qfbar is packed in own-row mode" [winfo manager .qfbar] "pack"
checkEq ".qfbar is packed first (before .pw) in own-row mode" \
    [lindex [pack slaves .] 0] ".qfbar"
check ".qfbar is mapped in own-row mode" [winfo ismapped .qfbar]

::docking::layout_restore 1
settle
check ".topbar stays absent after layout_restore in own-row mode" \
    [expr {![winfo exists .topbar]}]
checkEq ".qfbar stays packed before .pw after layout_restore in own-row mode" \
    [lindex [pack slaves .] 0] ".qfbar"

set ::quickfind::barInOwnRow 0
::quickfind::ui::applyBarPlacement
settle
check ".topbar returns for the default placement" [winfo exists .topbar] 1
checkEq "native menubar is detached for the default placement" [. cget -menu] ""
checkEq ".qfbar is placed in the topbar again" [winfo manager .qfbar] "place"
check ".qfbar sits right after Help again" \
    [expr {[winfo rootx .qfbar] >= [winfo rootx .topbar.mb1] + [winfo width .topbar.mb1] &&
           [winfo rooty .qfbar] <= [winfo rooty .topbar.mb1] + [winfo height .topbar.mb1]}]

# ---------------------------------------------- in-window overlay & empty UI --
puts "\n== in-window overlay (.qfpanel inside .) & empty query state =="

focus .main.board
settle
::quickfind::ui::open
settle

check ".qfpanel is mapped on open" [winfo ismapped .qfpanel]
checkEq ".qfpanel is managed by place (not a separate toplevel)" \
    [winfo manager .qfpanel] "place"
checkEq ".qfpanel shares toplevel '.' (never an OS popup window)" \
    [winfo toplevel .qfpanel] "."
checkEq "focus moves to .qfbar.box.entry" [focus] ".qfbar.box.entry"

set c .qfpanel.body.canvas
check "empty state renders Suggested items" \
    [expr {[llength [$c find withtag qf_item_0]] > 0}]
check "empty state renders Scoped Prefixes chips" \
    [expr {[llength [$c find withtag qf_prefix_0]] > 0}]
check "empty state renders Recent Searches section" \
    [expr {[llength [$c find withtag qf_section_history]] > 0}]

# Clicking a scoped prefix chip inserts prefix into entry.
::quickfind::ui::insertPrefix "win:"
settle
checkEq "clicking prefix chip inserts 'win: '" [.qfbar.box.entry get] "win: "

# Clear query, verify history recording + Clear button in empty state.
::quickfind::recordHistory "PGN Window"
::quickfind::ui::clearQuery
settle
check "recorded history item renders in empty state" \
    [expr {[llength [$c find withtag qf_hist_0]] > 0}]
check "Clear button renders when history is non-empty" \
    [expr {[llength [$c find withtag qf_clear_history]] > 0}]
::quickfind::ui::clearHistoryAction
settle
checkEq "Clear button empties history" [llength $::quickfind::history] 0
checkEq "history row removed from canvas" [llength [$c find withtag qf_hist_0]] 0

# ------------------------------------ selection, spans, Return & click, Esc --
puts "\n== auto-selection #0, matched highlight spans, Return, click, disabled, and Escape =="

set ::dispatched {}
set ::quickfind::ui::queryVar "Analysis Utility 01"
settle

checkEq "first item (#0) is auto-selected" $::quickfind::ui::selectedIndex 0
check "selected item #0 has visual accent indicator" \
    [expr {[llength [$c find withtag qf_acc_0]] > 0}]
check "matched title characters have bold/accent highlight spans" \
    [expr {[llength [$c find withtag qf_match_span]] > 0 &&
           [llength [$c find withtag qf_match_text]] > 0}]
checkEq "<= 10 matches hides Show more button" \
    [winfo ismapped .qfpanel.footer.more] 0

# Pressing <Return> invokes #0, records history, and closes .qfpanel.
event generate .qfbar.box.entry <Return>
settle
checkEq "<Return> dispatched selected item #0" $::dispatched {tool_1}
checkEq "<Return> closed .qfpanel" [winfo ismapped .qfpanel] 0
checkEq "<Return> recorded query in history" \
    [lindex $::quickfind::history 0] "Analysis Utility 01"

# Reopen and dispatch via mouse click on item #1.
set ::dispatched {}
::quickfind::ui::open "Analysis Utility"
settle
check "more than 1 item rendered" [expr {[llength $::quickfind::ui::shownItems] >= 2}]
lassign [dict get $::quickfind::ui::itemRects 1] x1 y1 x2 y2
set clickWant [list "tool_[string trimleft [lindex [dict get [lindex $::quickfind::ui::shownItems 1] title] end] 0]"]
set clickX [expr {($x1 + $x2) / 2}]
set clickY [expr {($y1 + $y2) / 2}]
event generate $c <ButtonPress-1>   -x $clickX -y $clickY
event generate $c <ButtonRelease-1> -x $clickX -y $clickY
settle
checkEq "mouse click dispatched item #1" $::dispatched $clickWant
checkEq "mouse click closed .qfpanel" [winfo ismapped .qfpanel] 0

# A command that moves no focus leaves it where it was before the search.
focus .main.board
settle
::quickfind::ui::open "Analysis Utility 02"
settle
event generate .qfbar.box.entry <Return>
settle
checkEq "focus is back on the board after a command" [focus] ".main.board"

# The bar is narrower than its contents ask for; the clear button must fit.
::quickfind::ui::open "Analysis"
settle
foreach part {clear hint} {
    set p .qfbar.box.$part
    check "the $part label fits in the bar" \
        [expr {[winfo ismapped $p] && [winfo x $p] + [winfo width $p] <= [winfo width .qfbar.box]}]
}
set cut {}
foreach cat [concat all $::quickfind::categories] {
    set p .qfpanel.pills.$cat
    if {![winfo ismapped $p] ||
        [winfo rootx $p] + [winfo width $p] > [winfo rootx .qfpanel] + [winfo width .qfpanel]} {
        lappend cut $cat
    }
}
checkEq "every category button fits in the panel" $cut {}
event generate .qfbar.box.clear <Button-1>
settle
checkEq "the clear button empties the query" [.qfbar.box.entry get] ""
checkEq "and hides itself" [winfo ismapped .qfbar.box.clear] 0

puts "\n== opening the panel restyles nothing, so Tk does not redraw the app =="
::quickfind::ui::close 0
rename ::font ::realFont
set ::restyled {}
proc ::font {args} {
    if {[lindex $args 0] eq "configure" && [llength $args] > 2} { lappend ::restyled $args }
    uplevel 1 [list ::realFont {*}$args]
}
trace add execution ::ttk::style enter {apply {{cmd op} {
    if {[lindex $cmd 1] in {configure map layout} && [llength $cmd] > 3} { lappend ::restyled $cmd }
}}}
::quickfind::ui::open "Analysis"
settle
::quickfind::ui::close 0
checkEq "no font or ttk style is configured" $::restyled {}
rename ::font {}
rename ::realFont ::font

puts "\n== the mirrored menu bar answers the keyboard =="
proc mappedMenus {} {
    return [lmap m [winfo children .menu] {if {![winfo ismapped $m]} { continue }; set m}]
}
.menu entryconfigure 0 -underline 0
.menu entryconfigure 1 -underline 0
::quickfind::ui::refreshTopBar_
focus -force .main.board
settle
# Tk knows the Alt modifier of a generated event only after a first key event.
event generate .main.board <Key-Shift_L>
foreach {key want} [list <Alt-t> .menu.tools <Alt-h> .menu.helpmenu \
                        <F10> [.topbar.mb0 cget -menu]] {
    event generate .main.board $key
    settle
    checkEq "$key opens $want" [mappedMenus] $want
    event generate $want <Escape>
    settle
    checkEq "<Escape> closes it" [mappedMenus] {}
    checkEq "and focus returns to the board" [focus] .main.board
}
event generate .main.board <Alt-t>
settle
event generate .menu.tools <Right>
settle
checkEq "<Right> moves to the next menu" [mappedMenus] .menu.helpmenu
event generate .menu.helpmenu <Left>
settle
checkEq "<Left> moves back" [mappedMenus] .menu.tools
set over .topbar.mb1
event generate .menu.tools <Motion> -rootx [expr {[winfo rootx $over] + 5}] \
    -rooty [expr {[winfo rooty $over] + 5}]
settle
checkEq "pointing at another heading opens its menu" [mappedMenus] .menu.helpmenu
event generate .menu.helpmenu <Escape>
settle
event generate .main.board <Alt-t>
settle
event generate .menu.tools <Escape>
settle

# Disabled item stays non-destructive.
set ::dispatched {}
::quickfind::ui::open "Compact ReadOnly Action"
settle
checkEq "disabled item matched at #0" \
    [dict get [lindex $::quickfind::ui::shownItems 0] title] "Compact ReadOnly Action"
checkEq "disabled item carries Read-only reason" \
    [dict get [lindex $::quickfind::ui::shownItems 0] disabled] "Read-only"
event generate .qfbar.box.entry <Return>
settle
checkEq "disabled item did NOT execute on <Return>" $::dispatched {}
checkEq "disabled item kept .qfpanel open" [winfo ismapped .qfpanel] 1
check "the footer says why" [string match "*Read-only" [.qfpanel.footer.hint cget -text]]
set ::quickfind::ui::queryVar "Analysis"
settle
check "until the query changes" \
    [expr {![string match "*Read-only" [.qfpanel.footer.hint cget -text]]}]

# <Control-k> on .qfbar.box.entry must NOT kill text from cursor to end of line.
.qfbar.box.entry delete 0 end
.qfbar.box.entry insert 0 "sicilian"
.qfbar.box.entry icursor 2
settle
event generate .qfbar.box.entry <Control-k>
settle
checkEq "<Control-k> on entry preserves full text (no X11 kill-line)" \
    [.qfbar.box.entry get] "sicilian"

# <Escape> closes .qfpanel and restores focus to .main.board.
focus .main.board
settle
::quickfind::ui::open "Analysis"
settle
checkEq "entry focused while open" [focus] ".qfbar.box.entry"
event generate .qfbar.box.entry <Escape>
settle
checkEq "<Escape> closed .qfpanel" [winfo ismapped .qfpanel] 0
checkEq "<Escape> restored focus to .main.board" [focus] ".main.board"

# ------------------- Show more (+N), 1/4-screen size, clamp & scrollbar -----
puts "\n== Show more (+N) expansion, 1/4-screen sizing, 520x360 clamping, and scrollbar =="

wm geometry . 1024x768+0+0
settle

::quickfind::ui::open "Analysis"
settle
set totalHits [dict get $::quickfind::ui::lastRank total]
check "query produces > 10 matches ($totalHits)" [expr {$totalHits > 10}]
checkEq "compact mode shows exactly 10 items" \
    [llength $::quickfind::ui::shownItems] 10
check "Show more button is mapped when total > 10" \
    [winfo ismapped .qfpanel.footer.more]
check "Show more label displays +N count" \
    [string match "Show more (+*)" [.qfpanel.footer.more cget -text]]

set compactW [winfo width .qfpanel]
set compactH [winfo height .qfpanel]

# Click "Show more (+N)" to expand in-place!
.qfpanel.footer.more invoke
settle

checkEq "expanded panel stays inside '.' (not a new toplevel)" \
    [winfo toplevel .qfpanel] "."
check "expanded panel remains mapped" [winfo ismapped .qfpanel]
checkEq "expanded mode renders all $totalHits matching items" \
    [llength $::quickfind::ui::shownItems] $totalHits
checkEq "Show more button hides once expanded" \
    [winfo ismapped .qfpanel.footer.more] 0
check "Show less button appears when expanded" \
    [winfo ismapped .qfpanel.footer.less]

set wantExpW [expr {[winfo screenwidth .] / 2}]
set wantExpH [expr {[winfo screenheight .] / 2}]
checkEq "expanded width on 1280x1024 screen is 1/4-screen width ($wantExpW)" \
    [winfo width .qfpanel] $wantExpW
checkEq "expanded height on 1280x1024 screen is 1/4-screen height ($wantExpH)" \
    [winfo height .qfpanel] $wantExpH
check "expanded panel grew larger than compact preview" \
    [expr {[winfo width .qfpanel] > $compactW}]

# Verify scrollbar auto-appears and scrolls when expanded items exceed viewport.
# Add enough items via broad query ("a") so content definitely exceeds 512px.
set ::quickfind::ui::queryVar "a"
settle
.qfpanel.footer.more invoke
settle
check "broad query has > 25 items ([llength $::quickfind::ui::shownItems])" \
    [expr {[llength $::quickfind::ui::shownItems] > 25}]
check "scrollbar is mapped when expanded content exceeds viewport" \
    [winfo ismapped .qfpanel.body.vsb]
lassign [$c yview] yTop0 yBot0
check "canvas viewport shows a fraction of full content ($yBot0 < 1.0)" \
    [expr {$yBot0 < 1.0}]
::quickfind::ui::onWheel 3
settle
lassign [$c yview] yTop1 yBot1
check "scrolling advances canvas yview ($yTop1 > $yTop0)" \
    [expr {$yTop1 > $yTop0}]

# Resize main window to small 520x360 and verify strict clamping inside '.'!
wm geometry . 520x360+0+0
settle
::quickfind::ui::onRootConfigure .
settle

set rootW [winfo width .]
set rootH [winfo height .]
set panX  [winfo x .qfpanel]
set panY  [winfo y .qfpanel]
set panW  [winfo width .qfpanel]
set panH  [winfo height .qfpanel]

check "small window is 520x360 (got ${rootW}x${rootH})" \
    [expr {$rootW == 520 && $rootH == 360}]
checkEq "expanded width clamped to rootW - 24 (496)" $panW [expr {$rootW - 24}]
check "clamped panel left edge is inside '.' ($panX >= 0)" [expr {$panX >= 0}]
check "clamped panel right edge is inside '.' ([expr {$panX + $panW}] <= $rootW)" \
    [expr {($panX + $panW) <= $rootW}]
check "clamped panel top edge is inside '.' ($panY >= 0)" [expr {$panY >= 0}]
check "clamped panel bottom edge is inside '.' ([expr {$panY + $panH}] <= $rootH)" \
    [expr {($panY + $panH) <= $rootH}]
check "scrollbar remains mapped and functional in clamped 520x360 window" \
    [winfo ismapped .qfpanel.body.vsb]

# "Show less" collapses back to Top 10.
.qfpanel.footer.less invoke
settle
checkEq "Show less returns to compact Top 10" \
    [llength $::quickfind::ui::shownItems] 10
check "Show more button reappears after Show less" \
    [winfo ismapped .qfpanel.footer.more]

wm geometry . 1024x768+0+0
settle
::quickfind::ui::onRootConfigure .
settle

# ------------------------------- List / Grid toggle & category pills ---------
puts "\n== List / Grid toggle, 2D arrow navigation, and category filter pills =="

::quickfind::ui::open "Analysis Utility"
settle
focus .qfbar.box.entry
settle

checkEq "default viewMode is list" $::quickfind::viewMode "list"
lassign [dict get $::quickfind::ui::itemRects 0] lx0 ly0 _ _
lassign [dict get $::quickfind::ui::itemRects 1] lx1 ly1 _ _
check "in list mode items 0 and 1 stack vertically" \
    [expr {$lx0 == $lx1 && $ly1 > $ly0}]

# Switch to Grid mode via top-of-box Grid toggle button.
.qfpanel.top.gridBtn invoke
settle
checkEq "Grid button switches viewMode to grid" $::quickfind::viewMode "grid"
lassign [dict get $::quickfind::ui::itemRects 0] gx0 gy0 _ _
lassign [dict get $::quickfind::ui::itemRects 1] gx1 gy1 _ _
lassign [dict get $::quickfind::ui::itemRects 2] gx2 gy2 _ _
check "in grid mode items 0 and 1 sit side-by-side in 2 columns" \
    [expr {$gy0 == $gy1 && $gx1 > $gx0}]
check "in grid mode item 2 starts row 2 below item 0" \
    [expr {$gx2 == $gx0 && $gy2 > $gy0}]

# 2D keyboard navigation in Grid mode.
checkEq "grid starts at index 0" $::quickfind::ui::selectedIndex 0
event generate .qfbar.box.entry <Right>
settle
checkEq "grid <Right> moves 0 -> 1" $::quickfind::ui::selectedIndex 1
event generate .qfbar.box.entry <Down>
settle
checkEq "grid <Down> moves 1 -> 3 (+2)" $::quickfind::ui::selectedIndex 3
event generate .qfbar.box.entry <Left>
settle
checkEq "grid <Left> moves 3 -> 2 (-1)" $::quickfind::ui::selectedIndex 2
event generate .qfbar.box.entry <Up>
settle
checkEq "grid <Up> moves 2 -> 0 (-2)" $::quickfind::ui::selectedIndex 0

# Cross-category 2D Grid visual column alignment (odd count in category 1) + Shift+Arrow preservation.
set ::quickfind::ui::queryVar "CrossGrid"
settle
checkEq "CrossGrid renders 3 cmd + 2 help items (5 total)" \
    [llength $::quickfind::ui::shownItems] 5
checkEq "item 2 is last odd card of cmd category" \
    [dict get [lindex $::quickfind::ui::shownItems 2] category] "cmd"
checkEq "item 3 is first col-0 card of help category" \
    [dict get [lindex $::quickfind::ui::shownItems 3] category] "help"
lassign [dict get $::quickfind::ui::itemRects 2] cgx2 _ _ _
lassign [dict get $::quickfind::ui::itemRects 3] cgx3 _ _ _
lassign [dict get $::quickfind::ui::itemRects 4] cgx4 _ _ _
checkEq "items 2 and 3 share col-0 x-coordinate across category boundary" $cgx2 $cgx3
check "item 4 is in col 1 to the right of item 3" [expr {$cgx4 > $cgx3}]

# Step from 0 -> 2 (col 0 row 1 of cmd), then <Down> across category header into col 0 of help (index 3, NOT 4!).
event generate .qfbar.box.entry <Down>
settle
checkEq "grid <Down> moves 0 -> 2 within cmd col 0" $::quickfind::ui::selectedIndex 2
event generate .qfbar.box.entry <Down>
settle
checkEq "cross-category grid <Down> from odd tail 2 lands on col-0 item 3 (not 4)" \
    $::quickfind::ui::selectedIndex 3
event generate .qfbar.box.entry <Up>
settle
checkEq "cross-category grid <Up> from col-0 item 3 returns to item 2" \
    $::quickfind::ui::selectedIndex 2

# Shift+Left / Shift+Right bypasses grid card navigation so text selection works.
checkEq "handleGridHorizKey with Shift state (1) returns 0" \
    [::quickfind::ui::handleGridHorizKey Left 1] 0
checkEq "Shift state leaves selectedIndex unchanged at 2" \
    $::quickfind::ui::selectedIndex 2
checkEq "handleGridHorizKey unshifted (0) returns 1" \
    [::quickfind::ui::handleGridHorizKey Right 0] 1
checkEq "unshifted Right advances selectedIndex 2 -> 3" \
    $::quickfind::ui::selectedIndex 3
checkEq "handleGridHorizKey unshifted Left (0) returns 1" \
    [::quickfind::ui::handleGridHorizKey Left 0] 1
checkEq "unshifted Left moves selectedIndex 3 -> 2" \
    $::quickfind::ui::selectedIndex 2

set ::quickfind::ui::queryVar "Analysis Utility"
settle

# Switch back to List mode via List toggle button.
.qfpanel.top.listBtn invoke
settle
checkEq "List button restores viewMode to list" $::quickfind::viewMode "list"
event generate .qfbar.box.entry <Down>
settle
checkEq "list <Down> moves 0 -> 1 (+1)" $::quickfind::ui::selectedIndex 1

# Category filter pills + <Tab> cycling.
set ::quickfind::ui::queryVar "Window"
settle
.qfpanel.pills.win invoke
settle
checkEq "Windows pill sets activeCategory to win" \
    $::quickfind::ui::activeCategory "win"
set allWin 1
foreach it $::quickfind::ui::shownItems {
    if {[dict get $it category] ne "win"} { set allWin 0 }
}
check "Windows pill filters shown items exclusively to win category" \
    [expr {[llength $::quickfind::ui::shownItems] > 0 && $allWin}]

.qfpanel.pills.all invoke
settle
checkEq "All pill resets activeCategory to all" \
    $::quickfind::ui::activeCategory "all"
event generate .qfbar.box.entry <Tab>
settle
checkEq "<Tab> cycles category pill from all to cmd" \
    $::quickfind::ui::activeCategory "cmd"

# Outside click closes .qfpanel; live Board window carries Open=1; debounced players merge.
::quickfind::ui::selectCategory "win"
set ::quickfind::ui::queryVar "Board"
settle
check "open Board window carries open=1 badge state" \
    [expr {[llength $::quickfind::ui::shownItems] > 0 &&
           [dict get [lindex $::quickfind::ui::shownItems 0] open] == 1}]

event generate .main.board <ButtonPress-1> -x 10 -y 10
settle
checkEq "outside click on .main.board closes .qfpanel" [winfo ismapped .qfpanel] 0

# Debounced Tier-2 player lookup updates asynchronously after synchronous Tier-1 render.
proc sc_base {sub args} {
    switch -- $sub {
        isReadOnly { return 1 }
        numGames   { return 50 }
        list       { return {} }
    }
    return ""
}
proc sc_name {sub args} {
    if {$sub eq "plist"} {
        return [list [list 88 "2015" "2026" 2850 "Carlsen, Magnus"]]
    }
    return {}
}
::quickfind::ui::selectCategory "all"
::quickfind::ui::open "player: Carlsen"
settle
checkEq "Tier-1 synchronous pass before debounce has 0 player items" \
    [llength $::quickfind::ui::shownItems] 0
after 180 { set ::debounceDone 1 }
vwait ::debounceDone
settle
checkEq "debounced Tier-2 pass populates matching player item" \
    [dict get [lindex $::quickfind::ui::shownItems 0] title] "Carlsen, Magnus"

# Moving focus away from the search entry closes the panel, and returning focus
# to the entry does not reopen it by itself.
puts "\n== focus away from search box closes the overlay and does not reopen =="
::quickfind::ui::close 0
focus .main.board
settle
::quickfind::ui::open "Board"
settle
check "panel is open before focus leaves the entry" [winfo ismapped .qfpanel]
focus .topbar.mb1
settle
checkEq "focus moving to a toolbar entry closes the panel" \
    [winfo ismapped .qfpanel] 0
checkEq "isOpen is 0 after focus moves to a toolbar entry" \
    $::quickfind::ui::isOpen 0
focus .qfbar.box.entry
settle
checkEq "returning focus to the entry does not reopen the panel" \
    [winfo ismapped .qfpanel] 0
event generate .qfbar.box.entry <Button-1> -x 5 -y 5
settle
settle
check "clicking the entry opens the panel again" [winfo ismapped .qfpanel]
focus .qfpanel.body.canvas
settle
check "focus inside a panel control keeps the panel open" \
    [winfo ismapped .qfpanel]
focus .main.board
settle
checkEq "focus moving back to the main window closes the panel" \
    [winfo ismapped .qfpanel] 0

::quickfind::ui::close 0
file delete -force -- $tmpDir

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
