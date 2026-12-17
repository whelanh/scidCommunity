#!/usr/bin/env wish
# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# menu_help_popup_tk.tcl -- the hovered menu item's help text in a popup beside
# the open menu, and never in the board's info bar.
#
#   xvfb-run -a wish tests/tcl/menu_help_popup_tk.tcl
#
# The popup follows the highlighted entry at once (no timer), moves with the
# row, and hides on MenuSelect none, <<MenuUnpost>>, closing the menu, and any
# entry with no help text. The board's info bar keeps the current-move comment.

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
proc popupState {} {
    if {![winfo exists .__menuHelp__]} { return "absent" }
    return [wm state .__menuHelp__]
}
proc popupXY {} {
    if {![regexp {^[0-9]+x[0-9]+\+(-?[0-9]+)\+(-?[0-9]+)$} \
            [wm geometry .__menuHelp__] -> x y]} {
        return {? ?}
    }
    return [list $x $y]
}
proc overlaps {ax ay aw ah bx by bw bh} {
    return [expr {$ax < $bx + $bw && $bx < $ax + $aw && \
                  $ay < $by + $bh && $by < $ay + $ah}]
}

set root [file normalize [file join [file dirname [info script]] .. ..]]

# Stubs for the application context menus.tcl is sourced in.
set ::macOS 0
set ::language E
set ::languages {E}
set ::langName(E) English
set ::langUnderline(E) 0
proc tr {tag args} { return $tag }
proc updateMenuStates args {}
namespace eval ::enginecfg {
    proc keyLabel args { return "" }
    proc shortcutEngine args { return "" }
}
set ::helpMessage(E,One)   "Help for the first entry"
set ::helpMessage(E,Two)   "Help for the second entry"
set ::helpMessage(E,Three) "Open an existing Scid database"
set ::helpMessage(E,Sub)   "Open the submenu"

# Count every status bar repaint the hover handler might ask for.
set ::statusBarCalls 0
proc updateStatusBar {} { incr ::statusBarCalls }

source [file join $root tcl menu_help.tcl]
source [file join $root tcl menus.tcl]

# The real translateMenuLabels, on entries that carry help and one that does
# not, plus a submenu reached by the recursion.
menu .tmenu -tearoff 0
.tmenu add command -label One
.tmenu add command -label Two
.tmenu add separator
.tmenu add command -label NoHelp
menu .tmenu.sub -tearoff 0
.tmenu.sub add command -label Three
.tmenu add cascade -label Sub -menu .tmenu.sub
translateMenuLabels .tmenu

check "translateMenuLabels installs the hover handler" \
    [string match "*::menuHelp::select*" [bind .tmenu <<MenuSelect>>]] \
    [bind .tmenu <<MenuSelect>>]
check "and the close handler on <<MenuUnpost>>" \
    [string match "*::menuHelp::hide*" [bind .tmenu <<MenuUnpost>>]] \
    [bind .tmenu <<MenuUnpost>>]
check "the submenu gets the handlers by recursion" \
    [expr {[string match "*::menuHelp::select*" [bind .tmenu.sub <<MenuSelect>>]]}] \
    [bind .tmenu.sub <<MenuSelect>>]

puts "\nthe hovered entry shows its help immediately, beside the menu"

.tmenu post 200 150
update
.tmenu activate 0
event generate .tmenu <<MenuSelect>>

# Nothing called update, no timer ran: the handler did the work itself.
checkEq "the popup is shown at once, without an update" [popupState] "normal"
checkEq "with the entry's plain help text" \
    [.__menuHelp__.f.label cget -text] "Help for the first entry"
check "no \[Help\]: prefix" \
    [expr {![string match {*\[Help\]*} [.__menuHelp__.f.label cget -text]]}]
update
checkEq "and the menu stays posted" [expr {[winfo ismapped .tmenu]}] 1
set id1 [winfo id .__menuHelp__]

set menuX [winfo rootx .tmenu]
set menuW [winfo width .tmenu]
set row0 [expr {[winfo rooty .tmenu] + [.tmenu yposition 0]}]
lassign [popupXY] x1 y1
checkEq "the popup sits beside the menu's right edge" $x1 \
    [expr {$menuX + $menuW + $::menuHelp::gap}]
checkEq "aligned with the first row" $y1 $row0

puts "\nmoving the highlight updates the text and the row"

.tmenu activate 1
event generate .tmenu <<MenuSelect>>
checkEq "the text follows the highlight" \
    [.__menuHelp__.f.label cget -text] "Help for the second entry"
lassign [popupXY] x2 y2
set row1 [expr {[winfo rooty .tmenu] + [.tmenu yposition 1]}]
checkEq "the box moves to the second row's height" $y2 $row1
check "the row heights differ" [expr {$y2 != $y1}] "y1=$y1 y2=$y2"
checkEq "beside the menu edge still" $x2 \
    [expr {$menuX + $menuW + $::menuHelp::gap}]
checkEq "one persistent window, not recreated per row" \
    [winfo id .__menuHelp__] $id1

puts "\nno help, no active entry and closing all hide it"

# An entry without help text hides the box rather than showing it empty.
.tmenu activate 3
event generate .tmenu <<MenuSelect>>
checkEq "an entry with no help text hides the popup" [popupState] "withdrawn"

# From a shown state straight to an entry with no help.
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
checkEq "shown again first" [popupState] "normal"
.tmenu activate 3
event generate .tmenu <<MenuSelect>>
checkEq "then hidden by the help-less entry" [popupState] "withdrawn"

# MenuSelect with active none.
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
.tmenu activate none
event generate .tmenu <<MenuSelect>>
checkEq "MenuSelect none hides the popup" [popupState] "withdrawn"

# <<MenuUnpost>> (Tk 9 / generated by the test; Tk 8.6 unmaps instead).
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
event generate .tmenu <<MenuUnpost>>
checkEq "<<MenuUnpost>> hides the popup" [popupState] "withdrawn"

# Closing the posted menu unmaps it and hides the popup too.
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
checkEq "shown before the menu closes" [popupState] "normal"
.tmenu unpost
update
checkEq "closing the menu hides the popup" [popupState] "withdrawn"

puts "\nan unmap from a menu that does not own the help leaves it up"

# The parent row's help must survive its submenu closing while the pointer is
# still on that row (Tk unposts the submenu after the parent row selects).
.tmenu post 200 150
update
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
checkEq "the owner's help is showing" [popupState] "normal"
event generate .tmenu.sub <<MenuUnpost>>
checkEq "a <<MenuUnpost>> from another menu keeps the popup" [popupState] "normal"
event generate .tmenu.sub <Unmap>
checkEq "an <Unmap> from another menu keeps the popup" [popupState] "normal"
checkEq "and the owner's help text is unchanged" \
    [.__menuHelp__.f.label cget -text] "Help for the first entry"
event generate .tmenu <<MenuUnpost>>
checkEq "the owner's own <<MenuUnpost>> hides it" [popupState] "withdrawn"

# The submenu's own help still hides when the submenu itself closes.
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
.tmenu.sub activate 0
event generate .tmenu.sub <<MenuSelect>>
checkEq "the submenu's help replaces the parent's" \
    [.__menuHelp__.f.label cget -text] "Open an existing Scid database"
event generate .tmenu.sub <<MenuUnpost>>
checkEq "the submenu's own <<MenuUnpost>> hides it" [popupState] "withdrawn"
.tmenu unpost
update

puts "\nswitching menus and the screen edge"

# Highlighting a submenu moves the box beside the submenu.
.tmenu post 200 150
update
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
.tmenu.sub post 330 230
update
.tmenu.sub activate 0
event generate .tmenu.sub <<MenuSelect>>
checkEq "the submenu's help replaces the parent's" \
    [.__menuHelp__.f.label cget -text] "Open an existing Scid database"
lassign [popupXY] x3 y3
checkEq "the box sits beside the submenu" $x3 \
    [expr {[winfo rootx .tmenu.sub] + [winfo width .tmenu.sub] + $::menuHelp::gap}]
.tmenu.sub unpost
.tmenu unpost
update

# A menu hugging the right edge flips the box to its left.
set sw [winfo screenwidth .]
.tmenu post [expr {$sw - $menuW - 4}] 150
update
.tmenu activate 1
event generate .tmenu <<MenuSelect>>
update
lassign [popupXY] x4 y4
set reqw [winfo reqwidth .__menuHelp__]
check "at the right edge the box flips to the left of the menu" \
    [expr {$x4 < [winfo rootx .tmenu]}] \
    "popup x=$x4 menu x=[winfo rootx .tmenu]"
check "and stays on screen" [expr {$x4 >= 0 && $x4 + $reqw <= $sw}] \
    "x=$x4 w=$reqw screen=$sw"
.tmenu unpost
update

puts "\na posted submenu puts the box above it, not beside the parent"

.tmenu post 200 150
update
set pX [winfo rootx .tmenu]
set pY [winfo rooty .tmenu]
set pW [winfo width .tmenu]
set pH [winfo height .tmenu]
.tmenu.sub post [expr {$pX + $pW}] 150
update
checkEq "the submenu is posted and mapped" [expr {[winfo ismapped .tmenu.sub]}] 1

# Hover the cascade entry (index 4, label Sub) while the submenu is posted.
.tmenu activate 4
event generate .tmenu <<MenuSelect>>
checkEq "the cascade entry's help shows" [popupState] "normal"
checkEq "with the cascade entry's own help text" \
    [.__menuHelp__.f.label cget -text] "Open the submenu"
lassign [popupXY] xs ys
set subX [winfo rootx .tmenu.sub]
set subY [winfo rooty .tmenu.sub]
set subW [winfo width .tmenu.sub]
set subH [winfo height .tmenu.sub]
set pw [winfo reqwidth .__menuHelp__]
set ph [winfo reqheight .__menuHelp__]
checkEq "the box's left edge lines up with the submenu" $xs $subX
checkEq "the box sits one gap above the submenu's top" \
    [expr {$ys + $ph}] [expr {$subY - $::menuHelp::gap}]
check "the box does not overlap the submenu" \
    [expr {![overlaps $xs $ys $pw $ph $subX $subY $subW $subH]}] \
    "box=$xs,$ys ${pw}x$ph sub=$subX,$subY ${subW}x$subH"
check "the box does not overlap the parent menu" \
    [expr {![overlaps $xs $ys $pw $ph $pX $pY $pW $pH]}] \
    "box=$xs,$ys ${pw}x$ph parent=$pX,$pY ${pW}x$pH"

# An ordinary entry in the parent still puts the box beside the parent.
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
lassign [popupXY] xo yo
checkEq "an ordinary entry stays beside the parent menu" $xo \
    [expr {[winfo rootx .tmenu] + [winfo width .tmenu] + $::menuHelp::gap}]

# An entry inside the posted submenu still puts the box beside the submenu.
.tmenu.sub activate 0
event generate .tmenu.sub <<MenuSelect>>
lassign [popupXY] xsub ysub
checkEq "an entry inside the submenu stays beside the submenu" $xsub \
    [expr {[winfo rootx .tmenu.sub] + [winfo width .tmenu.sub] + $::menuHelp::gap}]
.tmenu.sub unpost
.tmenu unpost
update

puts "\nX11 cascade near the top of the screen: the subRect is numeric and flips below"

# A posted cascade submenu hugging the top edge makes placeAboveSubmenu take
# its flip-below branch on the rect select builds itself. The old expression
# left a stray ']' glued on the bottom, so expr threw and the box never showed.
set ::aboveSubRects {}
rename ::menuHelp::placeAboveSubmenu ::menuHelp::placeAboveSubmenuReal
proc ::menuHelp::placeAboveSubmenu {subRect reqw reqh bounds} {
    lappend ::aboveSubRects $subRect
    return [::menuHelp::placeAboveSubmenuReal $subRect $reqw $reqh $bounds]
}
.tmenu post 200 4
update
.tmenu.sub post [expr {[winfo rootx .tmenu] + [winfo width .tmenu]}] 4
update
checkEq "top-edge submenu is posted and mapped" \
    [expr {[winfo ismapped .tmenu.sub]}] 1
.tmenu activate 4
set selectCode [catch { ::menuHelp::select .tmenu } selectErr]
checkEq "select does not throw for a cascade near the top" $selectCode 0
if {$selectCode} { puts "    select error: $selectErr" }
checkEq "select passed one submenu rect to placeAboveSubmenu" \
    [llength $::aboveSubRects] 1
set builtSubRect [lindex $::aboveSubRects 0]
checkEq "the submenu rect has four elements" [llength $builtSubRect] 4
set allInt [expr {[llength $builtSubRect] == 4}]
foreach elem $builtSubRect {
    if {![string is integer -strict $elem]} { set allInt 0 }
}
check "the submenu rect's four elements are integers" $allInt $builtSubRect
checkEq "the box is shown for the top-edge cascade" [popupState] "normal"
lassign [popupXY] tx ty
set topSubY [winfo rooty .tmenu.sub]
set topSubBottom [expr {$topSubY + [winfo height .tmenu.sub]}]
set phTop [winfo reqheight .__menuHelp__]
check "the submenu is near the top, so the flip-below branch is taken" \
    [expr {$topSubY - $phTop - $::menuHelp::gap < 0}] "subY=$topSubY ph=$phTop"
checkEq "the box flipped one gap below the submenu's bottom" $ty \
    [expr {$topSubBottom + $::menuHelp::gap}]
check "the box ends up mapped below the child" \
    [expr {$ty >= $topSubBottom}] "y=$ty subBottom=$topSubBottom"
check "the flipped box stays on screen" \
    [expr {$ty >= 0 && $ty + $phTop <= [winfo screenheight .]}] "y=$ty"
rename ::menuHelp::placeAboveSubmenu ""
rename ::menuHelp::placeAboveSubmenuReal ::menuHelp::placeAboveSubmenu
.tmenu.sub unpost
.tmenu unpost
update

puts "\ndelayed X11 submenu: placement refreshes when the selected cascade's child maps"

# On Tk 8.6/X11 a cascade is selected before its delayed submenu maps. The box
# shows beside the parent at once and moves above the child once it opens.
.tmenu post 200 150
update
.tmenu.sub unpost
update
checkEq "the submenu starts unmapped" [expr {[winfo ismapped .tmenu.sub]}] 0
.tmenu activate 4
event generate .tmenu <<MenuSelect>>
checkEq "the cascade's help shows at once" [popupState] "normal"
lassign [popupXY] dx0 dy0
checkEq "before the submenu maps the box is beside the parent" $dx0 \
    [expr {[winfo rootx .tmenu] + [winfo width .tmenu] + $::menuHelp::gap}]

set sx [expr {[winfo rootx .tmenu] + [winfo width .tmenu]}]
.tmenu.sub post $sx [winfo rooty .tmenu]
update
checkEq "the delayed submenu is mapped" [expr {[winfo ismapped .tmenu.sub]}] 1
lassign [popupXY] dx1 dy1
set subX2 [winfo rootx .tmenu.sub]
set subY2 [winfo rooty .tmenu.sub]
set pw2 [winfo reqwidth .__menuHelp__]
set ph2 [winfo reqheight .__menuHelp__]
checkEq "mapping the submenu moves the box above it: left edge" $dx1 $subX2
checkEq "mapping the submenu moves the box above it: bottom one gap clear" \
    [expr {$dy1 + $ph2}] [expr {$subY2 - $::menuHelp::gap}]
check "mapping the submenu: the box clears the submenu" \
    [expr {![overlaps $dx1 $dy1 $pw2 $ph2 $subX2 $subY2 \
                [winfo width .tmenu.sub] [winfo height .tmenu.sub]]}]
.tmenu.sub unpost
update

# A child that maps after the selection moved elsewhere does not move the box.
.tmenu activate 4
event generate .tmenu <<MenuSelect>>
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
lassign [popupXY] dx2 dy2
checkEq "selection moved: the box is back beside the parent" $dx2 \
    [expr {[winfo rootx .tmenu] + [winfo width .tmenu] + $::menuHelp::gap}]
.tmenu.sub post $sx [winfo rooty .tmenu]
update
lassign [popupXY] dx3 dy3
checkEq "a child mapped after the move leaves x unchanged" $dx3 $dx2
checkEq "a child mapped after the move leaves y unchanged" $dy3 $dy2
checkEq "and the parent row's help is still the text" \
    [.__menuHelp__.f.label cget -text] "Help for the first entry"
.tmenu.sub unpost
.tmenu unpost
update

puts "\nwin32 placement: beside the native menu rect, flip on the screen edge"

# Fake native menu rects: the Windows arithmetic pinned on any platform.
# placeXY rect px py reqw reqh screenw screenh -> {x y}
set gap $::menuHelp::gap

# A menubar dropdown at {800 300 960 600}; the pointer is on a row at y=450.
lassign [::menuHelp::placeXY {800 300 960 600} 900 450 120 80 {0 0 1920 1080}] px1 py1
checkEq "the box sits just right of the menu rect" $px1 [expr {960 + $gap}]
checkEq "and is centred on the hovered row" $py1 [expr {450 - 40}]

# Near the right screen edge it flips to the left of the menu instead.
lassign [::menuHelp::placeXY {800 300 960 600} 900 450 120 80 {0 0 1000 1080}] px2 py2
checkEq "at the right edge it flips to the menu's left" $px2 \
    [expr {800 - 120 - $gap}]
checkEq "the vertical position is unchanged by the flip" $py2 $py1

# Flip threshold boundary: fits exactly when right+gap+reqw == screenw.
lassign [::menuHelp::placeXY {800 300 960 600} 900 450 120 80 {0 0 1084 1080}] px3 py3
checkEq "the box stays right when it fits exactly" $px3 [expr {960 + $gap}]
lassign [::menuHelp::placeXY {800 300 960 600} 900 450 120 80 {0 0 1083 1080}] px4 py4
checkEq "one pixel narrower flips it left" $px4 [expr {800 - 120 - $gap}]

# An open submenu is its own rect: the box sits beside the submenu, not the parent.
lassign [::menuHelp::placeXY {400 200 560 500} 520 260 120 80 {0 0 1920 1080}] px5 py5
checkEq "beside an open submenu's rect" $px5 [expr {560 + $gap}]

# Vertical clamp to the menu's span: near the top row the box cannot rise
# above the menu's top; near the bottom row it cannot fall below its bottom.
lassign [::menuHelp::placeXY {800 300 960 600} 900 310 120 80 {0 0 1920 1080}] px6 py6
checkEq "near the top row the box stops at the rect's top" $py6 300
lassign [::menuHelp::placeXY {800 300 960 600} 900 590 120 80 {0 0 1920 1080}] px7 py7
checkEq "near the bottom row it stops at the rect's bottom" $py7 520

# A menu shorter than the box keeps the box's top at the menu's top.
lassign [::menuHelp::placeXY {800 300 960 360} 900 330 120 80 {0 0 1920 1080}] px8 py8
checkEq "a rect shorter than the box still starts at the rect's top" $py8 300

# The flipped position is clamped into the screen when even the left side
# cannot hold the box.
lassign [::menuHelp::placeXY {700 300 900 600} 850 450 800 80 {0 0 1000 1080}] px9 py9
checkEq "a flip that would leave the left edge is clamped to 0" $px9 0

# No rect (command absent or the menu just closed): pointer-offset fallback.
lassign [::menuHelp::placeXY "" 500 400 120 80 {0 0 1920 1080}] px10 py10
checkEq "without a rect the box offsets right of the pointer" $px10 \
    [expr {500 + $::menuHelp::pointerDx}]
checkEq "and below the pointer" $py10 [expr {400 + $::menuHelp::pointerDy}]

# The fallback keeps today's flip at the screen edges too.
lassign [::menuHelp::placeXY "" 1900 1050 120 80 {0 0 1920 1080}] px11 py11
checkEq "the fallback flips left near the right edge" $px11 \
    [expr {1900 - 120 - 8}]
checkEq "the fallback flips up near the bottom edge" $py11 \
    [expr {1050 - 80 - 8}]

puts "\nwin32 submenu placement: above the submenu rect, never over a menu"

# A parent menu at {200 150 400 500} and its posted submenu at
# {400 150 560 400}; the pointer is on the cascade row at (300, 250).
# EnumWindows lists the topmost popup first: the submenu before its parent.
lassign [::menuHelp::chooseRects \
    {{{400 150 560 400} 1} {{200 150 400 500} -1}} 300 250] \
    parentR subR
checkEq "the pointer picks the parent menu rect" $parentR "200 150 400 500"
checkEq "and the other rect to its right is the submenu" $subR "400 150 560 400"

# With the submenu up, the box goes above it, left-aligned.
lassign [::menuHelp::placeAboveSubmenu $subR 120 80 {0 0 1920 1080}] ax ay
checkEq "above the submenu: left-aligned with it" $ax 400
checkEq "above the submenu: one gap clear of its top" \
    [expr {$ay + 80}] [expr {150 - $gap}]
check "the box is above the submenu and clears it" \
    [expr {$ay + 80 <= 150}]
check "the box overlaps the submenu's rect not at all" \
    [expr {![overlaps $ax $ay 120 80 400 150 160 250]}]
check "the box overlaps the parent menu's rect not at all" \
    [expr {![overlaps $ax $ay 120 80 200 150 200 350]}]

# No room above the screen: the box flips below the submenu.
lassign [::menuHelp::placeAboveSubmenu {400 40 560 320} 120 80 {0 0 1920 1080}] bx by
checkEq "with no room above, the box flips below the submenu" $by \
    [expr {320 + $gap}]

# Near the right screen edge the box is clamped into the screen.
lassign [::menuHelp::placeAboveSubmenu {1850 200 1920 500} 120 80 {0 0 1920 1080}] cx cy
checkEq "near the right edge the box is clamped on screen" $cx \
    [expr {1920 - 120}]

# A below-the-submenu flip that would leave the bottom edge is clamped too.
lassign [::menuHelp::placeAboveSubmenu {400 40 560 1070} 120 80 {0 0 1920 1080}] dx dy
checkEq "a flip below that would leave the bottom is clamped" \
    [expr {$dy + 80}] 1080

# No submenu rect up: the parent is chosen and the beside-parent placement
# stays exactly as it was.
lassign [::menuHelp::chooseRects {{{200 150 400 500} -1}} 300 250] onlyP onlyS
checkEq "with no submenu rect the parent is chosen" $onlyP "200 150 400 500"
checkEq "and no submenu rect is reported" $onlyS ""
lassign [::menuHelp::placeXY $onlyP 300 250 120 80 {0 0 1920 1080}] ex ey
checkEq "so the box keeps the beside-parent placement" $ex \
    [expr {400 + $gap}]

# A pointer on the submenu picks the submenu as parent, with no submenu of
# its own to the right.
lassign [::menuHelp::chooseRects \
    {{{400 150 560 400} 1} {{200 150 400 500} -1}} 450 250] \
    sp ss
checkEq "a pointer on the submenu picks the submenu rect" $sp "400 150 560 400"
checkEq "and finds no submenu to the right of it" $ss ""

puts "\nwin32 cascade placement: predicted above the submenu that opens after the hover delay"

# On Windows the submenu is not posted yet when the cascade row's MenuSelect
# fires, so placeCascade predicts its column and puts the box above the row.
# parent {800 300 960 600}, pointer (900,450), box 120x24, screen 1920x1080.
lassign [::menuHelp::placeCascade cascade {800 300 960 600} "" "" \
             900 450 120 24 {0 0 1920 1080}] kx1 ky1
checkEq "predicted above: in the submenu's column right of the parent" $kx1 \
    [expr {960 + $gap}]
checkEq "predicted above: one gap clear above the hovered row's top" $ky1 \
    [expr {450 - 12 - 24 - $gap}]
check "predicted above: the box's bottom clears the pointer row" \
    [expr {$ky1 + 24 <= 450}] "y=$ky1"
check "predicted above: the box clears the parent menu" \
    [expr {![overlaps $kx1 $ky1 120 24 800 300 160 300]}] \
    "box=$kx1,$ky1 120x24 parent=800,300 160x300"

# Right screen edge: flips to the parent's left, same row clearance.
lassign [::menuHelp::placeCascade cascade {800 300 960 600} "" "" \
             900 450 120 24 {0 0 1000 1080}] kx2 ky2
checkEq "predicted above at the right edge flips to the parent's left" $kx2 \
    [expr {800 - 120 - $gap}]
checkEq "the right-edge flip keeps the vertical placement" $ky2 $ky1
check "the right-edge flip stays on screen" \
    [expr {$kx2 >= 0 && $kx2 + 120 <= 1000}] "x=$kx2"

# No room above the screen: parent near the top, box goes to the parent's
# left at the hovered row, never in the submenu's column.
lassign [::menuHelp::placeCascade cascade {800 10 960 300} "" "" \
             900 30 120 24 {0 0 1920 1080}] kx3 ky3
checkEq "no room above: to the parent's left of the submenu column" $kx3 \
    [expr {800 - 120 - $gap}]
checkEq "no room above: at the hovered row" $ky3 [expr {30 - 12}]
check "no room above: the box starts on screen" \
    [expr {$ky3 >= 0 && $kx3 >= 0}] "x=$kx3 y=$ky3"

# A non-cascade entry with a submenu rect present ignores it and stays beside
# the parent (a submenu rect can be stale from a previous cascade row).
lassign [::menuHelp::placeCascade command {800 300 960 600} \
             {960 300 1120 600} "" 900 450 120 24 {0 0 1920 1080}] kx4 ky4
lassign [::menuHelp::placeXY {800 300 960 600} 900 450 120 24 {0 0 1920 1080}] kx5 ky5
checkEq "non-cascade with a submenu rect ignores it: x" $kx4 $kx5
checkEq "non-cascade with a submenu rect ignores it: y" $ky4 $ky5
checkEq "non-cascade keeps the parent's right edge" $kx4 [expr {960 + $gap}]

# A real submenu rect (already posted) still uses placeAboveSubmenu.
lassign [::menuHelp::placeCascade cascade {800 300 960 600} \
             {960 300 1120 600} "" 900 450 120 24 {0 0 1920 1080}] kx6 ky6
lassign [::menuHelp::placeAboveSubmenu {960 300 1120 600} 120 24 {0 0 1920 1080}] kx7 ky7
checkEq "posted submenu rect: left-aligned with the submenu" $kx6 $kx7
checkEq "posted submenu rect: one gap above its top" $ky6 $ky7
checkEq "posted submenu rect: sits above the submenu" [expr {$ky6 + 24}] \
    [expr {300 - $gap}]

# No parent rect at all: the pointer-offset fallback stays.
lassign [::menuHelp::placeCascade cascade "" "" "" 500 400 120 24 {0 0 1920 1080}] \
    kx8 ky8
checkEq "no rect at all falls back to the pointer offset: x" $kx8 \
    [expr {500 + $::menuHelp::pointerDx}]
checkEq "no rect at all falls back to the pointer offset: y" $ky8 \
    [expr {400 + $::menuHelp::pointerDy}]

puts "\nwin32 item-rect placement: the row's own top edge fixes y"

# The highlighted item's screen rect {800 450 960 474} inside the parent
# {800 300 960 600}; box 120x24, screen 1920x1080. The pointer sits inside the
# row: near its top (455) or near its bottom (470).
set item {800 450 960 474}
lassign [::menuHelp::placeCascade cascade {800 300 960 600} "" $item \
             900 455 120 24 {0 0 1920 1080}] ix1 iy1
lassign [::menuHelp::placeCascade cascade {800 300 960 600} "" $item \
             900 470 120 24 {0 0 1920 1080}] ix2 iy2
checkEq "item rect: entering the row from above or below gives the same x" \
    $ix1 $ix2
checkEq "item rect: entering the row from above or below gives the same y" \
    $iy1 $iy2
checkEq "item rect: the cascade box sits in the submenu's column" $ix1 \
    [expr {960 + $gap}]
checkEq "item rect: the cascade box's bottom clears the row by one gap" \
    [expr {$iy1 + 24}] [expr {450 - $gap}]
check "item rect: the cascade box clears the highlighted row" \
    [expr {$iy1 + 24 <= 450}] "y=$iy1"
check "item rect: the cascade box clears the parent menu" \
    [expr {![overlaps $ix1 $iy1 120 24 800 300 160 300]}] \
    "box=$ix1,$iy1 120x24 parent=800,300 160x300"

# Right screen edge: flips to the parent's left, same row clearance.
lassign [::menuHelp::placeCascade cascade {800 300 960 600} "" $item \
             900 470 120 24 {0 0 1000 1080}] ix3 iy3
checkEq "item rect: at the right edge the box flips to the parent's left" \
    $ix3 [expr {800 - 120 - $gap}]
checkEq "item rect: the right-edge flip keeps the row's y" $iy3 $iy1

# Non-cascade entry: beside the parent, top aligned with the row's top, and
# the pointer's position inside the row changes nothing.
lassign [::menuHelp::placeCascade command {800 300 960 600} "" $item \
             900 455 120 24 {0 0 1920 1080}] ix4 iy4
lassign [::menuHelp::placeCascade command {800 300 960 600} "" $item \
             900 470 120 24 {0 0 1920 1080}] ix5 iy5
checkEq "item rect: a non-cascade box's top aligns with the row's top" $iy4 450
checkEq "item rect: a non-cascade box ignores where the pointer sits in the row: x" \
    $ix4 $ix5
checkEq "item rect: a non-cascade box ignores where the pointer sits in the row: y" \
    $iy4 $iy5

# No room above the row: the box goes to the parent's left, top at the row.
lassign [::menuHelp::placeCascade cascade {800 300 960 600} "" $item \
             900 455 120 500 {0 0 1920 1080}] ix6 iy6
checkEq "item rect: no room above puts the box at the parent's left" $ix6 \
    [expr {800 - 120 - $gap}]
checkEq "item rect: no room above puts the box top at the row's top" $iy6 450

# No item rect: the pointer-centred estimate stays as the fallback.
lassign [::menuHelp::placeCascade cascade {800 300 960 600} "" "" \
             900 450 120 24 {0 0 1920 1080}] ix7 iy7
checkEq "item rect absent: the cascade box falls back to the pointer estimate" \
    $iy7 [expr {450 - 12 - 24 - $gap}]
lassign [::menuHelp::placeCascade command {800 300 960 600} "" "" \
             900 450 120 24 {0 0 1920 1080}] ix8 iy8
lassign [::menuHelp::placeXY {800 300 960 600} 900 450 120 24 {0 0 1920 1080}] \
    ix9 iy9
checkEq "item rect absent: a non-cascade box keeps today's pointer-centred y" \
    $iy8 $iy9

# A posted submenu rect still wins over the item rect.
lassign [::menuHelp::placeCascade cascade {800 300 960 600} \
             {960 300 1120 600} $item 900 455 120 24 {0 0 1920 1080}] ix10 iy10
lassign [::menuHelp::placeAboveSubmenu {960 300 1120 600} 120 24 {0 0 1920 1080}] \
    ix11 iy11
checkEq "item rect with a posted submenu: the submenu wins on x" $ix10 $ix11
checkEq "item rect with a posted submenu: the submenu wins on y" $iy10 $iy11

puts "\nwin32 hit testing: exclusive right and bottom edges"

check "a point on the left/top edge is inside a rect" \
    [::menuHelp::rectContains {100 200 300 400} 100 200]
check "a point on the right edge is outside a rect" \
    [expr {![::menuHelp::rectContains {100 200 300 400} 300 250]}]
check "a point on the bottom edge is outside a rect" \
    [expr {![::menuHelp::rectContains {100 200 300 400} 200 400]}]
check "a point one pixel inside the right/bottom edge is inside" \
    [::menuHelp::rectContains {100 200 300 400} 299 399]

# chooseRects follows the same convention: at a shared boundary the rect that
# starts there holds the pointer, not the one that ends there.
lassign [::menuHelp::chooseRects \
    {{{100 200 300 400} -1} {{300 200 500 400} -1}} 300 250] eP eS
checkEq "at a shared edge the following rect holds the pointer" $eP \
    "300 200 500 400"
lassign [::menuHelp::chooseRects \
    {{{100 200 300 400} -1} {{300 200 500 400} -1}} 299 399] eP2 eS2
checkEq "one pixel inside the first rect it still holds the pointer" $eP2 \
    "100 200 300 400"
lassign [::menuHelp::chooseRects \
    {{{100 200 300 400} -1} {{300 200 500 400} -1}} 300 400] eP3 eS3
checkEq "on the bottom edge of the first rect the next rect is not it" $eP3 \
    "100 200 300 400"

puts "\nwin32 submenu identity: left-opening children and ancestors"

# The bot's case: parent {1600 380 1820 790}, posted child opening to the LEFT
# at {1360 480 1600 800}, pointer (1720,710) on the parent.
lassign [::menuHelp::chooseRects \
    {{{1360 480 1600 800} 1} {{1600 380 1820 790} -1}} 1720 710] lP lS
checkEq "a left-opening child is found by its parent link" $lS \
    "1360 480 1600 800"
checkEq "and the pointer still picks the parent" $lP "1600 380 1820 790"

# A child opening to the left of a parent whose own parent sits to the right.
lassign [::menuHelp::chooseRects \
    {{{100 300 300 500} 1} {{300 300 500 500} 2} {{500 300 700 500} -1}} \
    400 400] gP gS
checkEq "the pointer picks the middle parent" $gP "300 300 500 500"
checkEq "its left-opening child, not its parent, is the submenu" $gS \
    "100 300 300 500"

# Without the child, the parent's own parent (parentIndex points elsewhere) is
# not mistaken for a submenu of the parent.
lassign [::menuHelp::chooseRects \
    {{{300 300 500 500} 1} {{500 300 700 500} -1}} 400 400] gP2 gS2
checkEq "no child: the parent is still chosen" $gP2 "300 300 500 500"
checkEq "no child: the ancestor is not taken for one" $gS2 ""

# A right-opening child is still found by identity.
lassign [::menuHelp::chooseRects \
    {{{700 300 900 500} 1} {{500 300 700 500} -1}} 600 400] rP rS
checkEq "a right-opening child is found by its parent link" $rS \
    "700 300 900 500"

# A child whose vertical span misses the pointer row is not selected.
lassign [::menuHelp::chooseRects \
    {{{700 600 900 800} 1} {{500 300 700 500} -1}} 600 400] mP mS
checkEq "a child that misses the pointer row is not the submenu" $mS ""

# A plain 4-number rect list is tolerated as root entries (no parent links).
lassign [::menuHelp::chooseRects \
    {{500 300 700 500} {300 300 500 500}} 400 400] pP pS
checkEq "plain rects: the pointer picks its rect" $pP "300 300 500 500"
checkEq "plain rects: no identity, so no submenu" $pS ""

puts "\nwin32 active-menu geometry: the active Tk menu's popup, not the pointer's"

# The keyboard case: pointer stays on the parent's cascade row at (300, 250)
# while the active menu is its submenu (Tk depth 2 -> chain depth 1). Entries
# carry own=1; the child {400 150 560 400} is at chain depth 1 (parentIndex 1).
lassign [::menuHelp::chooseRects \
    {{{400 150 560 400} 1 1} {{200 150 400 500} -1 1}} 300 250 1] \
    aP aS aA
checkEq "active depth 1 picks the child over the pointer's parent" $aP \
    "400 150 560 400"
checkEq "and reports the child as the active popup rect" $aA "400 150 560 400"
checkEq "the child has no submenu of its own" $aS ""

# The same entries at active depth 0 (the parent dropdown itself) pick the
# root even though the pointer holds over the parent too.
lassign [::menuHelp::chooseRects \
    {{{400 150 560 400} 1 1} {{200 150 400 500} -1 1}} 450 250 0] \
    bP bS bA
checkEq "active depth 0 picks the root popup, not the pointer's submenu" $bP \
    "200 150 400 500"
checkEq "and reports the root as the active popup rect" $bA "200 150 400 500"
checkEq "with the pointer row inside the child, the child is the submenu" $bS \
    "400 150 560 400"

# No own popup at the target depth: the pointer rule is the fallback and no
# active popup rect is reported.
lassign [::menuHelp::chooseRects \
    {{{200 150 400 500} -1 1}} 300 250 1] cP cS cA
checkEq "no own popup at depth 1: the pointer entry is chosen" $cP \
    "200 150 400 500"
checkEq "and no active popup rect is reported" $cA ""

# A three-level chain: grandchild {560 150 720 400} parentIndex 1 -> child
# {400 150 560 400} parentIndex 2 -> root {200 150 400 500} parentIndex -1.
lassign [::menuHelp::chooseRects \
    {{{560 150 720 400} 1 1} {{400 150 560 400} 2 1} {{200 150 400 500} -1 1}} \
    450 250 2] gdP gdS gdA
checkEq "active depth 2 picks the grandchild" $gdP "560 150 720 400"
checkEq "and reports it as the active popup rect" $gdA "560 150 720 400"

# Foreign popups have no chain depth and are never the active popup: a foreign
# window listed at the top is skipped for the depth pick, and a foreign entry
# at depth 0 does not stand in for the own root.
lassign [::menuHelp::chooseRects \
    {{{700 300 900 500} -1 0} {{200 150 400 500} -1 1}} 300 250 1] fP fS fA
checkEq "foreign entries are skipped: no own popup at depth 1, pointer picks" \
    $fP "200 150 400 500"
checkEq "foreign entries leave no active popup rect" $fA ""
lassign [::menuHelp::chooseRects \
    {{{700 300 900 500} -1 0} {{200 150 400 500} -1 1}} 350 350 0] \
    f2P f2S f2A
checkEq "a foreign entry is not picked as the own popup at depth 0" $f2P \
    "200 150 400 500"
checkEq "the own root is picked at depth 0 despite the foreign window above" \
    $f2A "200 150 400 500"

# A foreign marker still leaves the 2-element entry format working (own=1).
lassign [::menuHelp::chooseRects \
    {{{400 150 560 400} 1} {{200 150 400 500} -1}} 300 250 1] oP oS oA
checkEq "2-element entries are own popups for the depth pick" $oP \
    "400 150 560 400"

puts "\nwin32 cascade fallback: fit-checked left, else below, else clamp"

# The bot's case: parent {0 20 160 220}, row top 24, 100x30 box, work area
# {0 0 1920 1080}: no room above and no room left, so the box goes below.
lassign [::menuHelp::placeCascade cascade {0 20 160 220} "" \
             {0 24 160 48} 50 30 100 30 {0 0 1920 1080}] fx fy
check "no room above or left: the box moves below the parent" \
    [expr {$fy >= 220}] "y=$fy"
checkEq "below the parent it starts one gap under the parent" $fy \
    [expr {220 + $gap}]
check "below the parent it clears the parent menu" \
    [expr {![overlaps $fx $fy 100 30 0 20 160 200]}] "box=$fx,$fy"
check "below the parent it stays in the work area" \
    [expr {$fx >= 0 && $fx + 100 <= 1920 && $fy + 30 <= 1080}]

# Without an item rect the same fallback clears the parent.
lassign [::menuHelp::placeCascade cascade {0 20 160 220} "" "" \
             50 39 100 30 {0 0 1920 1080}] fx2 fy2
check "no item rect: the below-parent fallback still clears the parent" \
    [expr {$fy2 >= 220}] "y=$fy2"

# With room on the left the left fallback is still taken.
lassign [::menuHelp::placeCascade cascade {300 20 460 220} "" \
             {300 24 460 48} 350 30 100 30 {-200 0 1920 1080}] lx ly
checkEq "with room on the left the left fallback is chosen" $lx \
    [expr {300 - 100 - $gap}]
checkEq "and it sits at the row top" $ly 24

puts "\nwin32 work-area bounds: signed desktop coordinates on another monitor"

# A monitor to the left of the primary: work area {-1920 0 0 1080}. A menu at
# {-1280 300 -1180 500} puts the box just right of it, still negative.
lassign [::menuHelp::placeXY {-1280 300 -1180 500} -1250 400 120 24 \
             {-1920 0 0 1080}] nx1 ny1
checkEq "the box stays beside a menu on the left monitor" $nx1 \
    [expr {-1180 + $gap}]
check "and is never snapped to the primary display" \
    [expr {$nx1 < 0}] "x=$nx1"
check "and stays inside the left monitor" \
    [expr {$nx1 >= -1920 && $nx1 + 120 <= 0}] "x=$nx1"
checkEq "and keeps the row's vertical position" $ny1 388

# The right-edge flip inside the left monitor stays in that monitor.
lassign [::menuHelp::placeXY {-120 300 -20 500} -70 400 120 24 \
             {-1920 0 0 1080}] nx2 ny2
checkEq "at the left monitor's right edge the box flips left inside it" $nx2 \
    [expr {-120 - 120 - $gap}]
check "the flip stays on the left monitor" \
    [expr {$nx2 >= -1920 && $nx2 + 120 <= 0}] "x=$nx2"

# A cascade box keys off the active row on the left monitor too.
lassign [::menuHelp::placeCascade command {-1280 300 -1180 500} "" \
             {-1280 300 -1180 324} -1250 310 120 24 {-1920 0 0 1080}] \
    nx3 ny3
checkEq "a cascade box keys off the active row on the left monitor" $ny3 300
checkEq "and sits beside the menu there" $nx3 [expr {-1180 + $gap}]
check "and is not clamped to zero" [expr {$nx3 < 0}] "x=$nx3"

# Above a submenu on the left monitor.
lassign [::menuHelp::placeAboveSubmenu {-1180 200 -1000 500} 120 24 \
             {-1920 0 0 1080}] nx4 ny4
checkEq "above a submenu on the left monitor: left-aligned with it" $nx4 -1180
checkEq "above a submenu on the left monitor: one gap clear of its top" \
    [expr {$ny4 + 24}] [expr {200 - $gap}]

puts "\nmenubar identity: a toplevel's menubar is not a posted menu"

toplevel .mbwin
wm geometry .mbwin 600x300+300+200
menu .mbwin.mb -tearoff 0
.mbwin.mb add command -label One
.mbwin.mb add command -label Two
menu .mbwin.mb.file -tearoff 0
.mbwin.mb.file add command -label Three
menu .mbwin.mb.sub -tearoff 0
.mbwin.mb.sub add command -label Two
.mbwin.mb.file add cascade -label Sub -menu .mbwin.mb.sub
menu .mbwin.mb.file.sub -tearoff 0
.mbwin.mb.file.sub add command -label One
.mbwin.mb.file add cascade -label Deep -menu .mbwin.mb.file.sub
.mbwin.mb add cascade -label File -menu .mbwin.mb.file
.mbwin configure -menu .mbwin.mb
wm deiconify .mbwin
update
translateMenuLabels .mbwin.mb

check "a menubar's parent is the toplevel, not a Menu" \
    [expr {[winfo class [winfo parent .mbwin.mb]] ne "Menu"}] \
    [winfo class [winfo parent .mbwin.mb]]
check "isMenubar is true for the toplevel's menubar" \
    [expr {[::menuHelp::isMenubar .mbwin.mb]}]
check "isMenubar is false for a dropdown menu" \
    [expr {![::menuHelp::isMenubar .mbwin.mb.file]}]
check "isMenubar is false for a submenu" \
    [expr {![::menuHelp::isMenubar .mbwin.mb.sub]}]
check "isMenubar is false for a posted standalone menu" \
    [expr {![::menuHelp::isMenubar .tmenu]}]
check "isMenubar is false for a submenu of the harness menu" \
    [expr {![::menuHelp::isMenubar .tmenu.sub]}]
menubutton .mbwin.btn -text Mode
menu .mbwin.btn.menu -tearoff 0
.mbwin.btn.menu add command -label One
.mbwin.btn configure -menu .mbwin.btn.menu
check "isMenubar is false for a menubutton's popup menu" \
    [expr {![::menuHelp::isMenubar .mbwin.btn.menu]}]
.mbwin configure -menu {}
check "a menu dropped from its toplevel's -menu is not a menubar" \
    [expr {![::menuHelp::isMenubar .mbwin.mb]}]
.mbwin configure -menu .mbwin.mb

puts "\nmenu depth: the cascade chain counts consecutive Menu ancestors"

checkEq "a menubar sits at depth 0" [::menuHelp::menuDepth .mbwin.mb] 0
checkEq "a dropdown is depth 1" [::menuHelp::menuDepth .mbwin.mb.file] 1
checkEq "its nested submenu is depth 2" \
    [::menuHelp::menuDepth .mbwin.mb.file.sub] 2
checkEq "a submenu widget parented at the menubar is depth 1" \
    [::menuHelp::menuDepth .mbwin.mb.sub] 1
checkEq "a menubutton's popup menu is depth 0" \
    [::menuHelp::menuDepth .mbwin.btn.menu] 0
checkEq "the standalone posted menu is depth 0" \
    [::menuHelp::menuDepth .tmenu] 0
checkEq "its submenu is depth 1" [::menuHelp::menuDepth .tmenu.sub] 1
checkEq "a nonexistent menu is depth 0" \
    [::menuHelp::menuDepth .mbwin.nosuch] 0

proc warpto {x y} {
    event generate . <Motion> -warp 1 -x $x -y $y
    update
    return [winfo pointerxy .]
}

puts "\nx11 menubar placement: the box anchors at the pointer, not the window edge"

lassign [warpto 420 310] wpx wpy
.mbwin.mb activate 0
event generate .mbwin.mb <<MenuSelect>>
checkEq "hovering a menubar entry shows its help" [popupState] "normal"
checkEq "with the menubar entry's help text" \
    [.__menuHelp__.f.label cget -text] "Help for the first entry"
lassign [popupXY] mbx mby
set mbReqW [winfo reqwidth .__menuHelp__]
set mbReqH [winfo reqheight .__menuHelp__]
check "the menubar box sits near the pointer in x" \
    [expr {$mbx >= $wpx && $mbx <= $wpx + $::menuHelp::pointerDx}] \
    "x=$mbx pointer=$wpx"
check "and near the pointer in y" \
    [expr {$mby >= $wpy && $mby <= $wpy + $::menuHelp::pointerDy}] \
    "y=$mby pointer=$wpy"
check "not at the toplevel width + gap (the old menubar formula)" \
    [expr {$mbx != [winfo rootx .mbwin] + [winfo width .mbwin] + $::menuHelp::gap}] \
    "x=$mbx"
check "not at the menubar widget's own width + gap" \
    [expr {$mbx != [winfo rootx .mbwin.mb] + [winfo width .mbwin.mb] + $::menuHelp::gap}] \
    "x=$mbx"
check "the menubar box is mapped on screen" \
    [expr {$mbx >= 0 && $mby >= 0 && $mbx + $mbReqW <= [winfo screenwidth .] \
                && $mby + $mbReqH <= [winfo screenheight .]}] \
    "box=$mbx,$mby ${mbReqW}x$mbReqH"

puts "\nwin32 menubar skip: no native popup item-rect lookup for a menubar entry"

set ::itemRectCalls 0
proc sc_menuPopupTree {} { return "" }
proc sc_menuWorkArea {anchor} { return {0 0 1280 1024} }
proc sc_menuPopupItemRect {idx count {popupRect ""}} {
    incr ::itemRectCalls
    lappend ::itemRectPopupRects $popupRect
    return "10 10 20 20"
}
set ::itemRectPopupRects {}
set ::menuHelp::windingsystem win32
lassign [warpto 420 310] vpx vpy
.mbwin.mb activate 0
event generate .mbwin.mb <<MenuSelect>>
checkEq "win32 menubar entry: help still shows" [popupState] "normal"
checkEq "win32 menubar entry: the menubar index is never looked up in the popup" \
    $::itemRectCalls 0
lassign [popupXY] vmx vmy
check "win32 menubar entry: the box sits on screen at the pointer" \
    [expr {$vmx >= $vpx && $vmx <= $vpx + $::menuHelp::pointerDx \
                && $vmy >= $vpy && $vmy <= $vpy + $::menuHelp::pointerDy \
                && $vmx >= 0 && $vmy >= 0 \
                && $vmx + [winfo reqwidth .__menuHelp__] <= 1280}] \
    "box=$vmx,$vmy pointer=$vpx,$vpy"

.tmenu post 200 150
update
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
checkEq "win32 dropdown entry: the item rect is looked up" $::itemRectCalls 1
checkEq "win32 dropdown entry: text is the hovered entry's" \
    [.__menuHelp__.f.label cget -text] "Help for the first entry"
checkEq "win32 dropdown entry with no popup tree: no active popup rect" \
    [lindex $::itemRectPopupRects end] ""

# The active Tk menu, not the pointer, names the native popup: a posted
# submenu (menuDepth 1) selects the chain-depth-0 own popup and passes its
# rectangle to the item lookup.
proc sc_menuPopupTree {} {
    return {{{400 150 560 400} 1 1} {{200 150 400 500} -1 1}}
}
set ::itemRectPopupRects {}
.tmenu.sub post 400 150
update
.tmenu.sub activate 0
event generate .tmenu.sub <<MenuSelect>>
checkEq "win32 submenu entry: the active popup's rect is passed to the lookup" \
    [lindex $::itemRectPopupRects end] "200 150 400 500"
checkEq "win32 submenu entry: help shows for the submenu's active entry" \
    [.__menuHelp__.f.label cget -text] "Open an existing Scid database"
.tmenu.sub unpost
update
proc sc_menuPopupTree {} { return "" }
.tmenu unpost
update
set ::menuHelp::windingsystem ""

puts "\naqua placement: the pointer is the anchor, never Tk menu geometry"

proc winfoRecorded {scriptVar} {
    set ::winfoCalls {}
    rename winfo ::winfoReal
    proc ::winfo {sub args} {
        lappend ::winfoCalls $sub
        return [::winfoReal $sub {*}$args]
    }
    set code [catch {uplevel 1 $scriptVar} res opts]
    catch {rename ::winfo ""}
    rename ::winfoReal winfo
    if {$code} { return -options $opts $res }
    return $res
}

set ::menuHelp::windingsystem aqua
lassign [warpto 420 310] apx apy
.tmenu post 200 150
update
.tmenu activate 0
winfoRecorded { event generate .tmenu <<MenuSelect>> }
checkEq "aqua: the popup shows" [popupState] "normal"
checkEq "aqua: with the hovered entry's text" \
    [.__menuHelp__.f.label cget -text] "Help for the first entry"
check "aqua: rootx is never consulted" \
    [expr {[lsearch -exact $::winfoCalls rootx] < 0}] $::winfoCalls
check "aqua: rooty is never consulted" \
    [expr {[lsearch -exact $::winfoCalls rooty] < 0}] $::winfoCalls
lassign [popupXY] aqx aqy
check "aqua: the box sits near the pointer in x" \
    [expr {$aqx >= $apx && $aqx <= $apx + $::menuHelp::pointerDx}] \
    "x=$aqx pointer=$apx"
check "aqua: the box sits near the pointer in y" \
    [expr {$aqy >= $apy && $aqy <= $apy + $::menuHelp::pointerDy}] \
    "y=$aqy pointer=$apy"
check "aqua: not beside the Tk menu widget" \
    [expr {$aqx != [winfo rootx .tmenu] + [winfo width .tmenu] + $::menuHelp::gap}] \
    "x=$aqx"

# Control: an unset windingsystem falls back to the host windowing system
# (X11 here), which reads the menu geometry and places the box beside it.
unset ::menuHelp::windingsystem
winfoRecorded { event generate .tmenu <<MenuSelect>> }
checkEq "unset windingsystem falls back to the host windowing system" \
    [popupState] "normal"
check "x11 fallback: rootx is consulted again" \
    [expr {[lsearch -exact $::winfoCalls rootx] >= 0}] $::winfoCalls
lassign [popupXY] xqx xqy
checkEq "x11 fallback: the box sits beside the Tk menu" $xqx \
    [expr {[winfo rootx .tmenu] + [winfo width .tmenu] + $::menuHelp::gap}]
checkEq "x11 fallback: aligned with the hovered row" $xqy \
    [expr {[winfo rooty .tmenu] + [.tmenu yposition 0]}]
set ::menuHelp::windingsystem ""
.tmenu unpost
update

puts "\nno menuHelpMessage writer, and the info bar keeps the comment"

check "the hover handler never called updateStatusBar" \
    [expr {$::statusBarCalls == 0}] "calls=$::statusBarCalls"
check "the menuHelpMessage global is gone" \
    [expr {![info exists ::menuHelpMessage]}]
set ::menuHelpMessage "stale hover text"
.tmenu post 200 150
update
.tmenu activate 0
event generate .tmenu <<MenuSelect>>
checkEq "a set menuHelpMessage does not change the popup text" \
    [.__menuHelp__.f.label cget -text] "Help for the first entry"
checkEq "and still nothing repainted the status bar" \
    [expr {$::statusBarCalls}] 0
.tmenu unpost
update

# Now the real updateStatusBar from main.tcl: the current-move comment is what
# the info bar shows, menuHelpMessage or not.
set tmp [file join [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) : "/tmp"}] \
             "menu-help-tk-[pid]-[clock milliseconds]"]
file mkdir $tmp
set ::scidDataDir $tmp
set ::scidUserDir $tmp
set ::scidConfigDir $tmp
set ::scidShareDir $tmp
frame .main
frame .main.board
namespace eval ::pgn {
    proc hideStaleRepetitionNotice {} {}
    proc currentRepetitionCount {} { return 0 }
    proc repetitionMessage args { return "" }
}
namespace eval ::board {
    variable alerts {}
    proc setInfoAlert {args} { lappend ::board::alerts $args }
    proc setInfo {args} {}
    proc addInfo {args} {}
    proc updateEvalBar {args} {}
    proc evalBarScoreFromComment {comment} { return {"" ""} }
}
namespace eval ::gameclock {
    proc isRunning {} { return 1 }
}
proc sc_pos {what} {
    switch -- $what {
        side        { return white }
        getComment  { return "A fine comment" }
        getPrevComment { return {} }
        moveNumber  { return 1 }
    }
    return ""
}
proc sc_game {what args} {
    if {$what eq "info"} {
        switch -- [lindex $args 0] {
            previousMoveNT { return e4 }
            ECO { return "" }
            date { return "2026.12.16" }
            event { return "Test" }
        }
        return ""
    }
    return ""
}
proc sc_var {what} { return 0 }
array set ::gamePlayers {clockW {} clockB {} movetime {} photoW {} photoB {}}

source [file join $root tcl main.tcl]

check "updateStatusBar has no menuHelpMessage early return" \
    [expr {[string first menuHelpMessage [info body updateStatusBar]] == -1}]

set ::board::alerts {}
updateStatusBar
set alert [lindex $::board::alerts end]
check "the info bar gets the current-move comment" \
    [expr {[lsearch -exact $alert "A fine comment"] >= 0}] $alert
set commentArgs $alert

# Same call with the popup on screen and a stale menuHelpMessage set.
set ::board::alerts {}
.tmenu post 200 150
update
.tmenu activate 1
event generate .tmenu <<MenuSelect>>
checkEq "the popup is showing meanwhile" [popupState] "normal"
set ::menuHelpMessage "Hover text that must not reach the bar"
updateStatusBar
set alert [lindex $::board::alerts end]
checkEq "the comment is unchanged while the popup shows" $alert $commentArgs
set joined [join $alert " "]
check "no \[Help\]: text in the info bar" \
    [expr {![string match {*\[Help\]*} $joined]}]
check "no hover text in the info bar" \
    [expr {![string match "*Hover text that must not reach the bar*" $joined]}]
.tmenu unpost
update
unset ::menuHelpMessage

# The popup follows the user's Regular font, not Tk's small tooltip font.
catch {font create font_Regular -family [font actual TkDefaultFont -family] -size 17}
::menuHelp::applyLook
checkEq "popup label uses font_Regular" [.__menuHelp__.f.label cget -font] font_Regular
# With the tooltip library loaded (the real app) its -font must not win.
source tcl/utils/tklib_tooltip.tcl
::menuHelp::applyLook
checkEq "popup keeps font_Regular with the tooltip library" [.__menuHelp__.f.label cget -font] font_Regular

file delete -force $tmp

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
