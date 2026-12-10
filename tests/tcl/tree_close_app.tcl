#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# tree_close_app.tcl -- the tab of a docked window that has a menu.
#
#   xvfb-run -a ./scidCommunity tests/tcl/tree_close_app.tcl
#
# A docked window with its own menu (here the Tree window, on a MEMORY base)
# shows a close icon and a gear in its tab; the gear is light in a dark
# theme. A click on the X half is a close, on the gear half a menu click, on
# every drawn column of either and in themes that pad tabs differently; on
# the text neither; a click on the X closes the window, also while the tree
# is computing. The window has no close button of its own; File > Close
# still closes it.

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
update idletasks

set base [sc_base create MEMORY tree_close]
sc_base switch $base
set w .treeWin$base

# The row through the middle of the tab of $wnd and, on that row, where the
# tab's label (which starts with its icon) begins, as the theme draws it now.
# clam and its kin identify the label as their focus ring.
proc labelAt {nb wnd} {
    update
    set idx [$nb index $wnd]
    set rows {}
    for {set y 0} {$y < 60} {incr y} {
        for {set x 0} {$x < [winfo width $nb]} {incr x 2} {
            if {[$nb identify tab $x $y] eq $idx} { lappend rows $y; break }
        }
    }
    set y [expr {([lindex $rows 0] + [lindex $rows end]) / 2}]
    for {set x0 0} {[$nb identify tab $x0 $y] ne $idx} {incr x0} {}
    foreach pattern {*label *focus} {
        for {set x $x0} {$x < $x0 + 40} {incr x} {
            if {[string match $pattern [$nb identify element $x $y]]} {
                return [list $x $y [expr {$x - $x0}]]
            }
        }
    }
    return [list [expr {$x0 + 4}] $y 4]
}

# Opens the docked Tree window and selects its tab; returns the notebook, the
# tab, and where its label starts (see labelAt).
proc openTree {} {
    global base w
    set ::windowsDock 1
    ::tree::make $base
    update
    lassign [::win::isDocked $w] nb wnd
    $nb select $wnd
    return [list $nb $wnd {*}[labelAt $nb $wnd]]
}

puts "the tab"
lassign [openTree] nb wnd x0 y
check "the Tree window is docked" [expr {$nb ne ""}]
checkEq "its tab shows the close icon and the gear" [$nb tab $wnd -image] tb_tabmenuclose
check "its tab is titled Tree <base>" [string match "Tree $base:*" [$nb tab $wnd -text]] \
    [$nb tab $wnd -text]
# The image is the 16 px close icon, a 2 px gap, then the 12 px gear.
set closeX [expr {$x0 + 8}]
set gearX [expr {$x0 + [image width tb_close] + 2 + 6}]
checkEq "a click on the X is a close" \
    [lrange [::docking::identify_tab_ $nb $closeX $y] 1 2] {1 close}
checkEq "a click on the gear is a menu click" \
    [lrange [::docking::identify_tab_ $nb $gearX $y] 1 2] {1 menu}
checkEq "a click on the text is neither" \
    [lindex [::docking::identify_tab_ $nb [expr {$gearX + 30}] $y] 1] 0

# Mean luminance (0-255) of the opaque pixels of the gear in the tab image.
proc gearLuminance {} {
    set x0 [expr {[image width tb_close] + 2}]
    set sum 0.0
    set n 0
    for {set x $x0} {$x < [image width tb_tabmenuclose]} {incr x} {
        for {set y 0} {$y < [image height tb_tabmenuclose]} {incr y} {
            if {[tb_tabmenuclose transparency get $x $y]} { continue }
            lassign [tb_tabmenuclose get $x $y] r g b
            set sum [expr {$sum + 0.2126 * $r + 0.7152 * $g + 0.0722 * $b}]
            incr n
        }
    }
    expr {$n ? $sum / $n : -1}
}
# The gear follows the theme: dark on a light theme, light on a dark one.
set startTheme [ttk::style theme use]
ttk::style theme use default
update
set lum1 [gearLuminance]
catch {::loadDeferredTheme sciddarkblue}
ttk::style theme use sciddarkblue
update
set lum2 [gearLuminance]
check "in a dark theme the gear turns light" [expr {$lum2 > $lum1 + 60}] \
    "[format %.0f $lum1] -> [format %.0f $lum2]"
checkEq "  and keeps its size" [image width tb_tabmenuclose] \
    [expr {[image width tb_close] + 2 + 12}]
ttk::style theme use default
update
check "  and dark again in a light theme" [expr {abs([gearLuminance] - $lum1) < 1}]

# Every column of the X that is drawn is a close, and every one of the gear a
# menu click, in themes that pad their tabs differently.
proc opaqueColumns {img} {
    set cols {}
    for {set x 0} {$x < [image width $img]} {incr x} {
        for {set y 0} {$y < [image height $img]} {incr y} {
            if {![$img transparency get $x $y]} { lappend cols $x; break }
        }
    }
    return $cols
}
set closeCols [opaqueColumns tb_close]
set gearCols [lmap c [opaqueColumns ::icon::tb_tabgear] {expr {$c + [image width tb_close] + 2}}]
foreach theme {default alt clam sand cobalt2 sciddarkblue} {
    catch {::loadDeferredTheme $theme}
    if {[catch {ttk::style theme use $theme}]} { continue }
    lassign [labelAt $nb $wnd] x0 y pad
    set wrong {}
    foreach c $closeCols {
        if {[lrange [::docking::identify_tab_ $nb [expr {$x0 + $c}] $y] 1 2] ne {1 close}} {
            lappend wrong "X column $c"
        }
    }
    foreach c $gearCols {
        if {[lrange [::docking::identify_tab_ $nb [expr {$x0 + $c}] $y] 1 2] ne {1 menu}} {
            lappend wrong "gear column $c"
        }
    }
    checkEq "$theme, icon $pad px into the tab: the X closes, the gear opens the menu" \
        $wrong {}
}

ttk::style theme use $startTheme
lassign [labelAt $nb $wnd] x0 y
set closeX [expr {$x0 + 8}]
# A click that lands on the gear would post the menu and wait for the user.
if {[lindex [::docking::identify_tab_ $nb $closeX $y] 2] eq "close"} {
    ::docking::manage_click_ $nb 0 0 $closeX $y
}
update
check "a click on the X closes the window" [expr {![winfo exists $w]}]

# The X stays clickable while the tree computes. Closing the window then takes
# its progress bar away, which interrupts sc_tree stats with UserCancel: this
# stand-in does both at the point where the real click would land.
puts "\nclosing while the stats run"
lassign [openTree] nb wnd
rename sc_tree real_sc_tree
proc sc_tree {args} {
    if {[lindex $args 0] eq "stats" && [info exists ::closeNow]} {
        unset ::closeNow
        ::win::closeWindow $::wnd
        return -code error -errorcode $::ERROR::UserCancel "cancelled"
    }
    real_sc_tree {*}$args
}
set ::closeNow 1
set err [catch {::tree::refresh $base} msg]
rename sc_tree {}
rename real_sc_tree sc_tree
checkEq "the refresh ends without an error" $err/$msg 0/
check "the window is closed" [expr {![winfo exists $w]}]
check "the next refresh is not taken for a cancel" \
    [expr {![info exists ::treeFilterUpdating_]}]

# The tab X is the window's close button now: the one inside it is gone, and
# File > Close, which used to press it, still closes the window.
puts "\nthe close button and File > Close"
lassign [openTree] nb wnd
check "the window has no close button of its own" \
    [expr {![winfo exists $w.buttons.close]}]
$w.menu.file invoke end
update
check "File > Close closes the window" [expr {![winfo exists $w]}]
check "and its tab leaves the notebook" [expr {$wnd ni [$nb tabs]}] [$nb tabs]

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
