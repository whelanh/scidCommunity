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

# The same lookups configure_style uses, including its field fallback.
proc themeColor {option} {
    switch -- $option {
        field { return [ttk::style lookup . -fieldbackground "" white] }
        fg    { return [ttk::style lookup . -foreground] }
        sel   { return [ttk::style lookup . -selectbackground] }
    }
}

# What the option database gives a widget created right now. A theme may
# override any of these through styleOption, so the ttk lookup alone is only the
# fallback.
proc probeText {} {
    set w .__theme_probe_text
    catch { destroy $w }
    text $w
    set got [list [$w cget -background] [$w cget -foreground] \
                  [$w cget -insertbackground] [$w cget -highlightbackground] \
                  [$w cget -selectbackground]]
    # What the database says a text widget takes now: the ttk lookups are only
    # the fallback, because a theme may override any of these.
    set want [list [::themeOptionValue $w background [themeColor field]] \
                   [::themeOptionValue $w foreground [themeColor fg]] \
                   [::themeOptionValue $w insertbackground [themeColor fg]] \
                   [::themeOptionValue $w highlightbackground [themeColor field]] \
                   [::themeOptionValue $w selectbackground [themeColor sel]]]
    destroy $w
    return [list $got $want]
}

proc probeList {} {
    set w .__theme_probe_list
    catch { destroy $w }
    listbox $w
    set got [list [$w cget -background] [$w cget -foreground] \
                  [$w cget -highlightbackground] [$w cget -selectbackground]]
    set want [list [::themeOptionValue $w background [themeColor field]] \
                   [::themeOptionValue $w foreground [themeColor fg]] \
                   [::themeOptionValue $w highlightbackground [themeColor field]] \
                   [::themeOptionValue $w selectbackground [themeColor sel]]]
    destroy $w
    return [list $got $want]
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

lassign [probeText] gotT wantT
lassign $gotT tbg tfg tins thlbg tsel
lassign $wantT wtbg wtfg wtins wthlbg wtsel
checkColor "a new text widget takes the theme's field colour" $tbg $wtbg
checkColor "its text colour is the theme foreground" $tfg $wtfg
checkColor "its insertion cursor is the theme foreground" $tins $wtins
checkColor "its focus ring is the theme's ring colour" $thlbg $wthlbg
checkColor "its selection is the theme selection colour" $tsel $wtsel

lassign [probeList] gotL wantL
lassign $gotL lbg lfg lhbg lsel
lassign $wantL wlbg wlfg wlhbg wlsel
checkColor "a new listbox takes the theme's field colour" $lbg $wlbg
checkColor "its text colour is the theme foreground" $lfg $wlfg
checkColor "its focus ring is the theme's ring colour" $lhbg $wlhbg
checkColor "its selection is the theme selection colour" $lsel $wlsel

puts "\nthe engine window's stored-evaluation pane"
if {![winfo exists .engineWin1.stored_eval.text]} {
    puts "  skip (this layout opens no engine window)"
} else {
    set pane .engineWin1.stored_eval.text
    set pbg [$pane cget -background]
    checkColor "the pane holds the theme's field colour" $pbg \
        [::themeOptionValue $pane background $field]
    if {[info exists ::darkThemes] && [ttk::style theme use] in $::darkThemes} {
        check "a dark theme leaves no white text pane behind" \
            [expr {![sameColor $pbg white]}] "bg='$pbg'"
    }
    # The score column carried a hard-coded Tk "blue", which disappears on a
    # dark pane. The helper picks the shade from the pane's own background, so
    # the check is that agreement, not a made-up contrast threshold.
    if {[lsearch -exact [$pane tag names] "score"] >= 0} {
        checkColor "the score colour matches the helper for this pane" \
            [$pane tag cget score -foreground] [::themeScoreColor $pbg]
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
    lassign [probeText] gotS wantS
    lassign $gotS sbg sfg sins shlbg ssel
    lassign $wantS wsbg wsfg wsins wshlbg wssel
    checkColor "after switching to $candidate a new text widget is repainted" $sbg $wsbg
    checkColor "and its text colour follows too" $sfg $wsfg
    if {[winfo exists .engineWin1.stored_eval.text]} {
        set pane .engineWin1.stored_eval.text
        check "the pane already on screen repaints with it" \
            [sameColor [$pane cget -background] $nextField] \
            "bg='[$pane cget -background]' want '$nextField'"
        if {[lsearch -exact [$pane tag names] "score"] >= 0} {
            checkColor "its score colour still matches the helper" \
                [$pane tag cget score -foreground] \
                [::themeScoreColor [$pane cget -background]]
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
        # option get takes the resource name as Tk spells it (selectColor), which
        # a lower-cased literal never matches.
        lassign [.themeGuardMenu configure -selectcolor] _o selName selClass
        set wantSel ""
        catch { set wantSel [option get .themeGuardMenu $selName $selClass] }
        if {$wantSel ne ""} {
            checkColor "its checkbutton indicator is repainted too" \
                [.themeGuardMenu cget -selectcolor] $wantSel
        }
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
        lassign [probeText] _gotN _wantN
        set nhlbg [lindex $_wantN 3]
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
catch { destroy .themeGuardMenu }
catch { destroy .themeGuardReport }
catch { ttk::style theme use $before }

puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
