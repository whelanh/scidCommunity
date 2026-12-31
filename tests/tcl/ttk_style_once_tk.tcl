#!/usr/bin/env wish
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# ttk_style_once_tk.tcl -- a window open never configures a ttk style.
#
#   wish tests/tcl/ttk_style_once_tk.tcl
#   xvfb-run -a wish tests/tcl/ttk_style_once_tk.tcl
#
# Configuring a ttk style while windows are on screen makes ttk invalidate
# every widget and repaint the app; on Windows that repaint ran ahead of a
# newly opened window and held it off screen for seconds. Each window module
# writes its style once per theme (at load, and from ::configure_style on a
# theme change), so opening the window again in the same theme must write
# nothing. This counts the real ttk::style write calls every module makes while
# driving its real open path: the Change Icon dialog, the Preferences Moves
# page and its highlight label, the board's player name bars, the scroll panels
# and the engine window's style, with the engine window's button builder read
# from its source because engine.tcl cannot be built here without the app.
#
# The application shell is stubbed; nothing here opens a database, an engine
# or the network.

set fails 0
set checks 0
fconfigure stdout -buffering none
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
set ::scidTclDir [file join $root tcl]

# --------------------------------------------------------------- style writes --
# Every ttk::style configure/map/layout/element-create call is a write; the
# read-only queries (lookup, theme use, configure with no value, ...) are not.
rename ::ttk::style ::ttk::style_real
set ::styleWrites {}
proc ::ttk::style {sub args} {
    set write 0
    switch -- $sub {
        configure { set write [expr {[llength $args] >= 3}] }
        map       { set write [expr {[llength $args] >= 2}] }
        layout    { set write [expr {[llength $args] >= 2}] }
        element   { set write [expr {[lindex $args 0] eq "create"}] }
    }
    if {$write} { lappend ::styleWrites [list $sub {*}$args] }
    return [::ttk::style_real $sub {*}$args]
}
proc styleReset {} { set ::styleWrites {} }
proc styleCount {} { return [llength $::styleWrites] }
proc styleConfigures {style} {
    set n 0
    foreach w $::styleWrites {
        if {[lindex $w 0] eq "configure" && [lindex $w 1] eq $style} { incr n }
    }
    return $n
}
proc extractProc {lines name} {
    set start [lsearch -regexp $lines "^proc $name ."]
    if {$start < 0} { return "" }
    set text ""
    for {set i $start} {$i < [llength $lines]} {incr i} {
        append text [lindex $lines $i] "\n"
        if {[info complete $text]} break
    }
    return $text
}

# --------------------------------------------------------------- environment --
proc tr {tag args} { return $tag }
proc ::options.store {varname {default ""}} { }
proc ::applyThemeColor_background {args} { }
namespace eval :: { variable tr }
set ::tr(AnnotateTime:) "Annotate time"
set ::tr(ColorMarker) ColorMarker
set ::tr(ChangeIcon) ChangeIcon
set ::tr(Cancel) Cancel
namespace eval ::win {}
proc ::win::createDialog {w args} { toplevel $w }
proc ::win::closeWindow {w} { destroy $w }
namespace eval ::windows {}
namespace eval ::windows::switcher {}
namespace eval ::notify {}
proc ::notify::EngineBestMove {args} { }
namespace eval ::engine {}
proc ::engine::send {args} { }
namespace eval ::utils {}
namespace eval ::utils::tooltip {}
proc ::utils::tooltip::Set {args} { }

# A theme with plain colours, so the styles written from the theme are stable.
ttk::style theme use clam
styleReset

source [file join $root tcl misc.tcl]

puts "\n== scroll panels: the style is written once per theme, not per panel =="
styleReset
::scrollPanel .sp1 .sp1.sb vertical
set firstPanel [styleCount]
check "the first scroll panel writes its scrollbar style" [expr {$firstPanel > 0}] \
    "writes=$firstPanel"
::scrollPanel .sp2 .sp2.sb vertical
checkEq "a second panel in the same theme writes nothing" [styleCount] $firstPanel
checkEq "and takes the thin scrollbar style" [.sp2.sb cget -style] Thin.Vertical.TScrollbar

# A theme change re-runs ::scrollPanelStyle through its <<ThemeChanged>>
# binding on both canvases; only the first pays for the rewrite.
styleReset
ttk::style theme use alt
update
set afterTheme [styleCount]
check "a theme change rewrites the scrollbar style" [expr {$afterTheme > 0}] \
    "writes=$afterTheme"
checkEq "only one panel pays for the rewrite" \
    [styleConfigures Thin.Vertical.TScrollbar] 1
checkEq "and the canvas takes the new theme colour" \
    [.sp1 cget -background] [ttk::style lookup TFrame -background]

puts "\n== board player bars: written once per theme, not per player bar =="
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
font create font_SmallBold -size 9 -weight bold
font create font_Small -size 9
font create font_Regular -size 10
styleReset
frame .bw
::board::addNamesBar .bw ::tstNames
checkEq "building a player bar in the loaded theme writes no style" [styleCount] 0
checkEq "White's bar shows the cream style" [.bw.playerW.name cget -style] BoardPlayerW.TLabel
checkEq "Black's bar shows the dark style" [.bw.playerB.name cget -style] BoardPlayerB.TLabel
checkEq "White's bar keeps its cream colour" \
    [winfo rgb . [ttk::style lookup BoardPlayerW.TLabel -background]] [winfo rgb . #EAE0C8]

ttk::style theme use clam
update
styleReset
::board::configurePlayerBarStyles
set barWrites [styleCount]
check "a theme change rewrites the player bar styles" [expr {$barWrites > 0}] \
    "writes=$barWrites"
::board::configurePlayerBarStyles
checkEq "asking again in that theme writes nothing" [styleCount] $barWrites

puts "\n== Change Icon dialog: written once per theme, not per open =="
proc sc_info {what args} { return 9 }
proc sc_base {sub args} {
    switch -- $sub {
        inUse { return 1 }
        extra { return {type 1} }
    }
    return ""
}
source [file join $root tcl windows switcher.tcl]
styleReset
changeBaseType 1
checkEq "opening Change Icon writes no style in the loaded theme" [styleCount] 0
checkEq "and the tree keeps its 36 px rows" [ttk::style lookup btypeWin.Treeview -rowheight] 36
destroy .btypeWin
changeBaseType 1
checkEq "opening it again writes no style either" [styleCount] 0
destroy .btypeWin

ttk::style theme use alt
update
styleReset
changeBaseType 1
set btypeWrites [styleCount]
check "a theme change rewrites the Change Icon style once" [expr {$btypeWrites > 0}] \
    "writes=$btypeWrites"
checkEq "and the tree still has its 36 px rows" [ttk::style lookup btypeWin.Treeview -rowheight] 36
destroy .btypeWin
changeBaseType 1
checkEq "a second open in that theme writes nothing" [styleCount] $btypeWrites
destroy .btypeWin

puts "\n== Preferences: highlight label style written once per theme, not per open =="
source [file join $root tcl windows preferences.tcl]
set autoplayDelay 1000
set tempdelay 1
array set moveEntry {Coord 1 AutoExpand 1}
set suggestMoves 0
set showVarPopup 0
namespace eval ::pgn {}
set ::pgn::repetitionAlert off
set ::pgn::moveNumberSpaces 0
set ::enginewin_moveNumbers 0
set ::lichessFormat 0
set glossOfDanger 0
array set tree {moveDepth 3}
set ::enginePvDisplayLength 10
set ::enginewin_history 0
set ::highlightLastMove 0
set ::arrowLastMove 0
set ::highlightLastMoveWidth 2
set ::highlightLastMoveNag 0
set ::highlightLastMoveEval 0
set showVarArrows 0
set showEngineVariationArrows 0
set ::fontOptions(Regular) {}
check "the highlight font exists when the module loads" [expr {[font actual ::preferences::hlFont -size] ne ""}] 1
checkEq "and the label style uses it" \
    [ttk::style lookup HighlightLastMove.TLabel -font] ::preferences::hlFont

ttk::frame .prefsTest
styleReset
::preferences::moves .prefsTest
checkEq "opening Preferences in the loaded theme writes no style" [styleCount] 0

ttk::style theme use clam
update
ttk::frame .prefsTest2
styleReset
::preferences::moves .prefsTest2
set prefWrites [styleCount]
check "a theme change rewrites the highlight style once" [expr {$prefWrites > 0}] \
    "writes=$prefWrites"
ttk::frame .prefsTest3
::preferences::moves .prefsTest3
checkEq "opening Preferences again in that theme writes nothing" [styleCount] $prefWrites

puts "\n== engine window: the autorun style is written once per theme =="
source [file join $root tcl tools accuracy.tcl]
source [file join $root tcl windows engine.tcl]
set fh [open [file join $root tcl windows engine.tcl] r]
set engLines [split [read $fh] "\n"]
close $fh
set btnBody [extractProc $engLines ::enginewin::createButtonsBar]
check "the engine window's button builder was read from engine.tcl" [expr {$btnBody ne ""}] 1
check "and builds its autorun button through the guarded style, not a style write" \
    [expr {[string first "::enginewin::Style" $btnBody] >= 0 \
        && ![regexp {ttk::style (configure|map|layout|element create)} $btnBody]}] 1
styleReset
::enginewin::Style
checkEq "styling the engine window in the loaded theme writes nothing" [styleCount] 0
ttk::style theme use alt
::enginewin::Style
set engWrites [styleCount]
check "a theme change rewrites the autorun style" [expr {$engWrites > 0}] \
    "writes=$engWrites"
checkEq "and the autorun button keeps its marker colour" \
    [ttk::style lookup EnginewinAuto.Toolbutton -foreground user1] #FF5E0E
::enginewin::Style
checkEq "styling it again in that theme writes nothing" [styleCount] $engWrites

puts "\n$::checks checks, $::fails failures"
exit [expr {$::fails ? 1 : 0}]
