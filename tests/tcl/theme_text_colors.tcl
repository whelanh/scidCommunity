#!/usr/bin/env wish
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# theme_text_colors.tcl -- classic text and listbox widgets follow the theme.
#
#   xvfb-run -a ./scidCommunity tests/tcl/theme_text_colors.tcl
#
# Runs through the app binary: it sources tcl/start.tcl so that configure_style
# is the real one. A plain Tk text widget takes its colours from the option
# database, whose defaults are white, so the engine window's stored-evaluation
# pane stayed white inside every dark theme while the ttk widgets around it were
# painted correctly. configure_style now sets *Text.* and *Listbox.* from the
# theme lookups; this pins the mapping, the pane that exposed it, and that a
# theme switch reaches widgets created after the switch.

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

# Colour names and hex are the same colour; compare what Tk resolved.
proc sameColor {got want} {
    if {[catch {winfo rgb . $got} a] || [catch {winfo rgb . $want} b]} {
        return [expr {$got eq $want}]
    }
    return [expr {$a eq $b}]
}
proc checkColor {name got want} {
    check $name [sameColor $got $want] "got '$got' want '$want'"
}

# Perceived brightness 0..1: "would this text be readable on that background".
proc luma {colour} {
    if {[catch {winfo rgb . $colour} rgb]} { return 0.5 }
    lassign $rgb r g b
    expr {(0.299 * $r + 0.587 * $g + 0.114 * $b) / 65535.0}
}

# The same lookups configure_style uses, including its field fallback.
proc themeColor {option} {
    switch -- $option {
        field { return [ttk::style lookup . -fieldbackground "" white] }
        fg    { return [ttk::style lookup . -foreground] }
        sel   { return [ttk::style lookup . -selectbackground] }
    }
}

proc probeText {} {
    set w .__theme_probe_text
    catch { destroy $w }
    text $w
    set result [list [$w cget -background] [$w cget -foreground] \
                     [$w cget -insertbackground] [$w cget -highlightbackground] \
                     [$w cget -selectbackground]]
    destroy $w
    return $result
}

proc probeList {} {
    set w .__theme_probe_list
    catch { destroy $w }
    listbox $w
    set result [list [$w cget -background] [$w cget -foreground] \
                     [$w cget -highlightbackground] [$w cget -selectbackground]]
    destroy $w
    return $result
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
cd $root
if {[catch {source -encoding utf-8 [file join $root tcl start.tcl]} err]} {
    puts "FAIL sourcing tcl/start.tcl -- $err"
    puts "\n0 checks, 1 failures"
    exit 1
}
update idletasks

puts "\nthe active theme paints classic widgets ([ttk::style theme use])"
set field [themeColor field]
set fg [themeColor fg]
set sel [themeColor sel]

# A theme may pick its own focus-ring shade; it must be one of the theme's own
# panel colours, never Tk's stock #d9d9d9.
set panel [ttk::style lookup . -background]
proc themeRing {ring field panel} {
    expr {[sameColor $ring $field] || [sameColor $ring $panel]}
}

lassign [probeText] tbg tfg tins thlbg tsel
checkColor "a new text widget takes the theme's field colour" $tbg $field
checkColor "its text colour is the theme foreground" $tfg $fg
checkColor "its insertion cursor is the theme foreground" $tins $fg
check "its focus ring is one of the theme's panel colours" \
    [themeRing $thlbg $field $panel] "got '$thlbg' field '$field' panel '$panel'"
checkColor "its selection is the theme selection colour" $tsel $sel

lassign [probeList] lbg lfg lhbg lsel
checkColor "a new listbox takes the theme's field colour" $lbg $field
checkColor "its text colour is the theme foreground" $lfg $fg
check "its focus ring is one of the theme's panel colours" \
    [themeRing $lhbg $field $panel] "got '$lhbg' field '$field' panel '$panel'"
checkColor "its selection is the theme selection colour" $lsel $sel

puts "\nthe engine window's stored-evaluation pane"
if {![winfo exists .engineWin1.stored_eval.text]} {
    puts "  skip (this layout opens no engine window)"
} else {
    set pane .engineWin1.stored_eval.text
    set pbg [$pane cget -background]
    checkColor "the pane holds the theme's field colour" $pbg $field
    if {[info exists ::darkThemes] && [ttk::style theme use] in $::darkThemes} {
        check "a dark theme leaves no white text pane behind" \
            [expr {![sameColor $pbg white]}] "bg='$pbg'"
        check "and no light focus ring" \
            [expr {![sameColor [$pane cget -highlightbackground] "#d9d9d9"]}] \
            "highlightbackground='[$pane cget -highlightbackground]'"
    }
    # The score column carried a hard-coded Tk "blue", which disappears on a
    # dark pane. It has to contrast with whatever background the theme gives.
    if {[lsearch -exact [$pane tag names] "score"] >= 0} {
        set scoreFg [$pane tag cget score -foreground]
        set sl [luma $scoreFg]
        set pl [luma [$pane cget -background]]
        check "the score colour contrasts with the pane" \
            [expr {abs($sl - $pl) > 0.25}] \
            "score '$scoreFg' (luma $sl) on a pane of luma $pl"
    }
}

puts "\na theme switch reaches widgets created afterwards"
# Windows make their own menubuttons (the engine window's thread and hash
# pickers), and those menus are not cascades of .menu: they took their colours
# from the option database when they were created, like everything else.
catch { destroy .themeGuardMenu }
menu .themeGuardMenu -tearoff 0
# A pane that carries its own palette on purpose (the printed report is black on
# white in every theme) must survive a switch untouched. catch: the marker is
# what a fix introduces, so this file still runs against the code before it.
catch { destroy .themeGuardReport }
# Explicitly the current theme's colours, so value comparison alone cannot tell
# this pane from a theme-managed one: only the marker can.
text .themeGuardReport -background [themeColor field] -foreground [themeColor fg]
set reportBg [.themeGuardReport cget -background]
set reportFg [.themeGuardReport cget -foreground]
catch { ::themeExemptWidget .themeGuardReport }
# Prefer a registered dark theme, so the white-pane assertion is exercised on a
# clean profile where the startup theme is light.
set before [ttk::style theme use]
set candidates [lsort -unique [concat [ttk::style theme names] \
    [expr {[info exists ::deferredThemes] ? [dict keys $::deferredThemes] : {}}]]]
set ordered {}
foreach t $candidates {
    if {[info exists ::darkThemes] && $t in $::darkThemes} { lappend ordered $t }
}
foreach t $candidates { if {$t ni $ordered} { lappend ordered $t } }

set switched ""
foreach candidate $ordered {
    if {$candidate eq $before} continue
    catch { ::loadDeferredTheme $candidate }
    if {[catch { ttk::style theme use $candidate }]} continue
    update idletasks
    set nextField [themeColor field]
    set nextFg [themeColor fg]
    if {[sameColor $nextField $field] && [sameColor $nextFg $fg]} continue
    set switched $candidate
    lassign [probeText] sbg sfg sins shlbg ssel
    check "after switching to $candidate a new text widget is repainted" \
        [sameColor $sbg $nextField] "got '$sbg' want '$nextField'"
    check "and its text colour follows too" \
        [sameColor $sfg $nextFg] "got '$sfg' want '$nextFg'"
    if {[winfo exists .engineWin1.stored_eval.text]} {
        set pane .engineWin1.stored_eval.text
        checkColor "the pane already on screen repaints with it" \
            [$pane cget -background] $nextField
        if {[lsearch -exact [$pane tag names] "score"] >= 0} {
            check "its score colour still contrasts after the switch" \
                [expr {abs([luma [$pane tag cget score -foreground]] \
                           - [luma [$pane cget -background]]) > 0.25}]
        }
    }
    # A menu takes the theme's own *Menu.background when it registers one (the
    # scid themes do), not the ttk root colour.
    proc menuBg {w} {
        set v [option get $w background Menu]
        if {$v eq ""} { return [ttk::style lookup . -background] }
        return $v
    }
    if {[winfo exists .menu]} {
        checkColor "the menubar repaints with it as well" \
            [.menu cget -background] [menuBg .menu]
    }
    if {[winfo exists .themeGuardMenu]} {
        checkColor "a menu outside the menubar repaints too" \
            [.themeGuardMenu cget -background] [menuBg .themeGuardMenu]
    }
    if {[winfo exists .themeGuardReport]} {
        check "a pane with a palette of its own keeps it" \
            [expr {[sameColor [.themeGuardReport cget -background] $reportBg]
                   && [sameColor [.themeGuardReport cget -foreground] $reportFg]}] \
            "bg='[.themeGuardReport cget -background]' was '$reportBg'"
    }
    # A theme's own styleOption entries beat the derived colours on widgets made
    # after the switch, so the repainted ones have to match them: one theme must
    # not show an open pane and a fresh one with two different rings.
    if {[winfo exists .engineWin1.stored_eval.text]} {
        set pane .engineWin1.stored_eval.text
        lassign [probeText] _nbg _nfg _nins nhlbg _nsel
        check "an open text widget's ring matches a fresh one" \
            [sameColor [$pane cget -highlightbackground] $nhlbg] \
            "open '[$pane cget -highlightbackground]' fresh '$nhlbg'"
    }
    if {[info exists ::darkThemes] && $candidate in $::darkThemes \
            && [winfo exists .engineWin1.stored_eval.text]} {
        set pane .engineWin1.stored_eval.text
        check "the pane is not white under $candidate either" \
            [expr {![sameColor [$pane cget -background] white]}] \
            "bg='[$pane cget -background]'"
    }
    break
}
if {$switched eq ""} {
    puts "  skip (no other theme offers different colours)"
}
puts "\na theme's own menu colours reach a menu already on screen"
# sciddark registers *Menu.background one shade darker than the ttk root, so a
# repaint that uses the root colour lands somewhere a new menu never would.
set menuTheme ""
foreach elem $::themeOptions {
    lassign $elem t pat val
    if {[string match -nocase "*Menu.background" $pat]} { set menuTheme $t; break }
}
if {$menuTheme eq ""} {
    puts "  skip (no registered theme overrides the menu background)"
} else {
    catch { ::loadDeferredTheme $menuTheme }
    if {[catch { ttk::style theme use $menuTheme }]} {
        puts "  skip (cannot select $menuTheme)"
    } else {
        update idletasks
        set wantMenuBg [option get .themeGuardMenu background Menu]
        set rootBg [ttk::style lookup . -background]
        if {$wantMenuBg eq "" || [sameColor $wantMenuBg $rootBg]} {
            puts "  skip ($menuTheme's menu background equals the root colour)"
        } else {
            checkColor "an existing menu takes the theme's menu background" \
                [.themeGuardMenu cget -background] $wantMenuBg
        }
    }
}
puts "\nthe selected theme's own options reach a widget already on screen"
# The scid themes register *Text.highlightBackground through styleOption. If the
# repaint runs before those entries are installed it resolves the derived ring
# instead, and the open pane disagrees with a widget created a moment later.
# A clean profile has those themes deferred, so try each candidate and keep the
# first whose own ring differs from the derived field colour.
set themeCandidates [lsort -unique [concat \
    [lsearch -all -inline -index 0 $::themeOptions *] \
    [expr {[info exists ::deferredThemes] ? [dict keys $::deferredThemes] : {}}]]]
set ringTheme ""
if {[winfo exists .engineWin1.stored_eval.text]} {
    foreach t $themeCandidates {
        catch { ::loadDeferredTheme $t }
        if {[catch { ttk::style theme use $t }]} continue
        update idletasks
        set r [option get .engineWin1.stored_eval.text highlightBackground Text]
        if {$r ne "" && ![sameColor $r [themeColor field]]} { set ringTheme $t; break }
    }
}
if {$ringTheme eq ""} {
    puts "  skip (no theme overrides the text ring)"
} elseif {![winfo exists .engineWin1.stored_eval.text]} {
    puts "  skip (this layout opens no engine window)"
} else {
    update idletasks
    set pane .engineWin1.stored_eval.text
    lassign [probeText] _rb _rf _ri freshRing _rs
    check "an open text widget takes the theme's own ring" \
        [sameColor [$pane cget -highlightbackground] $freshRing] \
        "open '[$pane cget -highlightbackground]' fresh '$freshRing' after $ringTheme"
}

catch { destroy .themeGuardMenu }
catch { destroy .themeGuardReport }
catch { ttk::style theme use $before }

puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
