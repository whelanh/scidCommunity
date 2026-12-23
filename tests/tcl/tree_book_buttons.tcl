#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# tree_book_buttons.tcl -- the Tree button bar and the Book side panel
# scroll, with a thin scrollbar, when the window is too small for them.
#
#   xvfb-run -a ./scidCommunity tests/tcl/tree_book_buttons.tcl
#
# Runs through the app binary: it sources tcl/start.tcl and opens the real
# Tree and Book windows. A window too small for its controls used to cut the
# last ones without a sign: Stop and Plies in the Tree, Help and Close in the
# Book (whelanh/scidCommunity#606). Now the panel scrolls (scrollPanel
# in tcl/misc.tcl) and a thin scrollbar shows that something is hidden.
#
# Each window is sized with "wm geometry" (undocked) or by shrinking the main
# window (docked), under four themes. Checked:
#
#   large enough  no scrollbar; the controls in their old order; the last
#                 one (Stop in the Tree, Close in the Book) at the right end
#                 of the Tree bar and at the bottom of the Book panel.
#   too small     the scrollbar is shown, at most 10 px thick, with a thumb
#                 that stands out from its trough; the last control starts
#                 out of view and scrolling to the end brings it whole into
#                 view.
#   any size      either the scrollbar is shown, or every control is whole in
#                 view: nothing is cut without a sign.
#   wheel         the wheel scrolls the panel (in the Tree also Shift+wheel)
#                 and leaves a combobox or spinbox under the pointer alone;
#                 while all fits, the spinbox takes the wheel as before.

set fails 0
set checks 0
proc check {name cond {detail ""}} {
    global fails checks
    incr checks
    if {![uplevel 1 [list expr $cond]]} {
        incr fails
        if {$detail eq ""} { puts "FAIL $name" } else { puts "FAIL $name -- $detail" }
    } else { puts "ok   $name" }
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
cd $root
if {[catch {source -encoding utf-8 [file join $root tcl start.tcl]} err]} {
    puts "FAIL sourcing tcl/start.tcl -- $err"
    puts "\n0 checks, 1 failures"
    exit 1
}
update idletasks

# Let the idle and "after 1" callbacks of the docking code run: undocking
# restores the stored geometry from "after idle after 1".
proc settle {} {
    set ::settled 0
    after 150 {set ::settled 1}
    vwait ::settled
    update
}

# Dock or undock the window kept in $frame, and let the layout settle.
proc undock {frame} {
    ::win::toggleDocked $frame
    settle
}
proc dock {frame} {
    if {[lindex [::win::isDocked $frame] 0] eq ""} {
        ::win::toggleDocked $frame
        settle
    }
}

# The widgets called $names inside $parent.
proc under {parent names} {
    set paths {}
    foreach n $names { lappend paths $parent.$n }
    return $paths
}

# $w is mapped, as large as it asks to be, and inside the visible part of the
# canvas $cv (the canvas clips it, it does not shrink it).
proc inView {w cv} {
    if {![winfo exists $w] || ![winfo ismapped $w]} { return 0 }
    set x [expr {[winfo rootx $w] - [winfo rootx $cv]}]
    set y [expr {[winfo rooty $w] - [winfo rooty $cv]}]
    return [expr {$x >= 0 && $y >= 0
                  && $x + [winfo width $w] <= [winfo width $cv]
                  && $y + [winfo height $w] <= [winfo height $cv]
                  && [winfo width $w] >= [winfo reqwidth $w]
                  && [winfo height $w] >= [winfo reqheight $w]}]
}
proc shown {sb} { expr {[winfo exists $sb] && [winfo manager $sb] ne "" && [winfo ismapped $sb]} }

# The widgets are all mapped and follow each other along $axis (x or y).
proc checkOrder {label axis widgets} {
    set ok 1
    set seen {}
    set prev -1
    foreach w $widgets {
        if {![winfo exists $w] || ![winfo ismapped $w]} {
            set ok 0
            lappend seen "[winfo name $w] unmapped"
            continue
        }
        set at [expr {$axis eq "x" ? [winfo rootx $w] : [winfo rooty $w]}]
        if {$at <= $prev} { set ok 0 }
        set prev $at
        lappend seen "[winfo name $w] $at"
    }
    check "$label: the controls keep their order" $ok $seen
}

# Either the scrollbar is shown, or every control is whole in view.
proc checkNoSilentCut {label cv sb widgets} {
    set cut {}
    foreach w $widgets { if {![inView $w $cv]} { lappend cut [winfo name $w] } }
    check "$label: scrollbar shown or nothing cut" {[shown $sb] || $cut eq ""} $cut
}

# Relative luminance of a colour, 0..1.
proc luminance {w colour} {
    lassign [winfo rgb $w $colour] r g b
    return [expr {(0.2126 * $r + 0.7152 * $g + 0.0722 * $b) / 65535.0}]
}

# The scrollbar is shown, thin, and its thumb stands out from the trough.
proc checkThinScrollbar {label sb} {
    check "$label: the scrollbar is shown" {[shown $sb]}
    if {![shown $sb]} { return }
    set thick [expr {[$sb cget -orient] eq "horizontal" ? [winfo height $sb] : [winfo width $sb]}]
    check "$label: the scrollbar is thin" {$thick > 0 && $thick <= 10} "$thick px"
    set style [$sb cget -style]
    set thumb [ttk::style lookup $style -background]
    set trough [ttk::style lookup $style -troughcolor]
    set diff [expr {abs([luminance $sb $thumb] - [luminance $sb $trough])}]
    check "$label: the thumb stands out from the trough" {$diff >= 0.15} \
        "thumb $thumb trough $trough luminance difference [format %.2f $diff]"
}

proc firstView {cv sb} {
    if {[winfo class $cv] ne "Canvas"} { return 0 }
    set xy [expr {[$sb cget -orient] eq "horizontal" ? "x" : "y"}]
    return [lindex [$cv ${xy}view] 0]
}

set base [sc_base current]
set tw .treeWin$base
set treeFrame .fdocktreeWin$base
set treeOrder {best graph bStartStop allgames training annotations depthlabel depth stop}
set bookOrder {combo1 combo2 combo3 countf alpha showother help close}
# Image-based themes (sciddark*, scid*) load on demand, see ::loadDeferredTheme.
set themes {default clam sand cobalt2 sciddarkblue scidblue}

foreach theme $themes {
    puts "\ntheme $theme"
    catch {::loadDeferredTheme $theme}
    ttk::style theme use $theme
    update idletasks
    set cv $tw.buttons
    set sb $tw.buttonssb
    set treeCtl [under $cv $treeOrder]

    # ---- Tree, undocked ---------------------------------------------------
    ::tree::make $base
    settle
    undock $treeFrame
    wm geometry $treeFrame 1100x400
    settle
    check "$theme, Tree 1100 wide: no scrollbar" {![shown $sb]}
    checkOrder "$theme, Tree 1100 wide" x $treeCtl
    set gap [expr {[winfo rootx $cv] + [winfo width $cv]
                   - [winfo rootx $cv.stop] - [winfo width $cv.stop]}]
    check "$theme, Tree 1100 wide: Stop at the right end" {$gap >= 0 && $gap <= 10} "$gap px"

    for {set width 1000} {$width >= 400} {incr width -100} {
        wm geometry $treeFrame ${width}x300
        settle
        checkNoSilentCut "$theme, Tree $width wide" $cv $sb $treeCtl
    }

    wm geometry $treeFrame 420x220
    settle
    checkThinScrollbar "$theme, Tree 420 wide" $sb
    check "$theme, Tree 420 wide: Stop starts out of view" {![inView $cv.stop $cv]}
    set depth $::tree(movedepth$base)
    foreach {ev name} {<MouseWheel> wheel <Shift-MouseWheel> Shift+wheel} {
        # From the start: one step may already reach the end of a short bar.
        catch {$cv xview moveto 0}
        update
        set before [firstView $cv $sb]
        event generate $cv.depth $ev -delta -120
        update
        check "$theme, Tree 420 wide: $name over Plies scrolls the bar" \
            {[firstView $cv $sb] > $before} "$before -> [firstView $cv $sb]"
    }
    check "$theme, Tree 420 wide: the wheel leaves Plies alone" \
        {$::tree(movedepth$base) == $depth} "$depth -> $::tree(movedepth$base)"
    catch {$cv xview moveto 1}
    update
    check "$theme, Tree 420 wide: scrolled to the end, Stop is in view" {[inView $cv.stop $cv]}

    wm geometry $treeFrame 1100x400
    settle
    check "$theme, Tree wide again: no scrollbar" {![shown $sb]}
    check "$theme, Tree wide again: the bar is back at its start" {[firstView $cv $sb] == 0}
    ::tree::closeTree $base
    settle

    # ---- Tree, docked in a small main window ------------------------------
    ::tree::make $base
    settle
    dock $treeFrame
    wm geometry . 800x500
    settle
    checkNoSilentCut "$theme, Tree docked, main window 800x500" $cv $sb $treeCtl
    catch {$cv xview moveto 1}
    update
    check "$theme, Tree docked, main window 800x500: Stop can be scrolled into view" \
        {[inView $cv.stop $cv]}
    ::tree::closeTree $base
    settle

    # ---- Book, undocked ---------------------------------------------------
    set cv .bookWin.main
    set sb .bookWin.mainsb
    set bookCtl [under $cv $bookOrder]
    ::book::open
    ::book::toggleSettings
    settle
    undock .fdockbookWin
    wm geometry .fdockbookWin 300x700
    settle
    check "$theme, Book 700 high: no scrollbar" {![shown $sb]}
    checkOrder "$theme, Book 700 high" y $bookCtl
    set gap [expr {[winfo rooty $cv] + [winfo height $cv]
                   - [winfo rooty $cv.close] - [winfo height $cv.close]}]
    check "$theme, Book 700 high: Close at the bottom" {$gap >= 0 && $gap <= 10} "$gap px"

    for {set height 640} {$height >= 160} {incr height -60} {
        wm geometry .fdockbookWin 300x$height
        settle
        checkNoSilentCut "$theme, Book $height high" $cv $sb $bookCtl
    }

    wm geometry .fdockbookWin 300x160
    settle
    checkThinScrollbar "$theme, Book 160 high" $sb
    check "$theme, Book 160 high: Close starts out of view" {![inView $cv.close $cv]}
    set book2 [$cv.combo2 get]
    set count $::book::bookCount
    set before [firstView $cv $sb]
    event generate $cv.combo2 <MouseWheel> -delta -120
    update
    check "$theme, Book 160 high: the wheel over a book chooser scrolls the panel" \
        {[firstView $cv $sb] > $before} "$before -> [firstView $cv $sb]"
    event generate $cv.countf.sp <MouseWheel> -delta 120
    update
    check "$theme, Book 160 high: the wheel leaves the choosers and the count alone" \
        {[$cv.combo2 get] eq $book2 && $::book::bookCount == $count} \
        "[$cv.combo2 get] count $::book::bookCount"
    # The popdown list of a chooser is a toplevel of its own: the panel must
    # not tag it, or it would lose its wheel once the panel overflows.
    catch {ttk::combobox::ConfigureListbox $cv.combo1}
    wm geometry .fdockbookWin 300x170
    settle
    set lb $cv.combo1.popdown.f.l
    check "$theme, Book 170 high: the popdown list keeps its own wheel" \
        {[winfo exists $lb] && [lindex [bindtags $lb] 0] ne $cv} [expr {[winfo exists $lb] ? [bindtags $lb] : "no popdown"}]
    catch {$cv yview moveto 1}
    update
    check "$theme, Book 160 high: scrolled to the end, Close is in view" {[inView $cv.close $cv]}

    wm geometry .fdockbookWin 300x700
    settle
    check "$theme, Book high again: no scrollbar" {![shown $sb]}
    check "$theme, Book high again: the panel is back at its top" {[firstView $cv $sb] == 0}
    set ::book::bookCount 1
    event generate $cv.countf.sp <MouseWheel> -delta 120
    update
    check "$theme, Book high again: the count spinbox takes the wheel" \
        {$::book::bookCount == 2} "count $::book::bookCount"
    set ::book::bookCount $count
    ::book::setBookCount
    ::win::closeWindow .fdockbookWin
    settle

    # ---- Book, docked in a small main window ------------------------------
    ::book::open
    ::book::toggleSettings
    settle
    dock .fdockbookWin
    wm geometry . 800x500
    settle
    checkNoSilentCut "$theme, Book docked, main window 800x500" $cv $sb $bookCtl
    ::win::closeWindow .fdockbookWin
    settle
}

puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
