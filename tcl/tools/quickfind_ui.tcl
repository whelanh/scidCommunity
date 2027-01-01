### quickfind_ui.tcl: Quick Find header bar (.qfbar) and in-window overlay (.qfpanel).
### Part of scidCommunity.
### SPDX-License-Identifier: GPL-2.0-or-later

if {[llength [info commands ::options.store]]} {
    ::options.store ::quickfind::showTopBar 1
    ::options.store ::quickfind::viewMode "list"
    ::options.store ::quickfind::barInOwnRow 0
} else {
    if {![info exists ::quickfind::showTopBar]} {
        set ::quickfind::showTopBar 1
    }
    if {![info exists ::quickfind::viewMode]} {
        set ::quickfind::viewMode "list"
    }
    if {![info exists ::quickfind::barInOwnRow]} {
        set ::quickfind::barInOwnRow 0
    }
}
if {$::quickfind::viewMode ni {list grid}} {
    set ::quickfind::viewMode "list"
}

namespace eval ::quickfind::ui {
    variable bar .qfbar
    variable panel .qfpanel
    variable topbar .topbar
    variable topbarSpacer .topbar.qfspacer
    variable topbarMode 0
    variable topbarAnchor ""

    variable compactWidth 500
    variable sideMargin 12
    variable bottomMargin 16
    variable hiddenBarTopOffset 8
    variable minExpandedWidth 320
    variable minExpandedHeight 220
    variable minCompactHeight 140
    variable gridColumns 2
    variable playerDebounceMs 120

    variable queryVar ""
    variable suppressTrace 0
    variable isOpen 0
    variable expanded 0
    variable activeCategory "all"
    variable selectedIndex -1
    variable prevFocus ""

    variable tier1Items {}
    variable playerItems {}
    variable shownItems {}
    variable lastRank [dict create]
    variable emptyMode 1

    variable itemRects [dict create]
    variable lastRootSize ""
    variable playerTimer ""
    variable openTimer ""
    variable rootHooksInstalled 0
    variable palette [dict create]
    variable fontOpts
    array set fontOpts {}
    variable topbarStyled ""
}

proc ::quickfind::ui::blendHex_ {c1 c2 weight1} {
    if {[catch {winfo rgb . $c1} rgb1] || [catch {winfo rgb . $c2} rgb2]} {
        return $c1
    }
    set w2 [expr {1.0 - $weight1}]
    lassign $rgb1 r1 g1 b1
    lassign $rgb2 r2 g2 b2
    set r [expr {int(($r1 * $weight1 + $r2 * $w2) / 256.0)}]
    set g [expr {int(($g1 * $weight1 + $g2 * $w2) / 256.0)}]
    set b [expr {int(($b1 * $weight1 + $b2 * $w2) / 256.0)}]
    foreach ch {r g b} {
        if {[set $ch] < 0} { set $ch 0 }
        if {[set $ch] > 255} { set $ch 255 }
    }
    return [format "#%02x%02x%02x" $r $g $b]
}

proc ::quickfind::ui::isDarkColor_ {color} {
    if {[catch {winfo rgb . $color} rgb]} {
        return 0
    }
    lassign $rgb r g b
    return [expr {(0.299 * $r + 0.587 * $g + 0.114 * $b) < 32768.0}]
}

proc ::quickfind::ui::resolvePalette {} {
    variable palette
    set frameBg [ttk::style lookup TFrame -background "" ""]
    if {$frameBg eq ""} {
        set frameBg [ttk::style lookup . -background "" "#ececec"]
    }
    set fieldBg [ttk::style lookup TEntry -fieldbackground "" ""]
    set fg [ttk::style lookup TLabel -foreground "" ""]
    if {$fg eq ""} {
        set fg [ttk::style lookup . -foreground "" "#1c1e21"]
    }

    set dark [isDarkColor_ $frameBg]
    if {$fieldBg eq "" || [catch {winfo rgb . $fieldBg}]} {
        set panelBg [expr {$dark ? [blendHex_ "#ffffff" $frameBg 0.06] : "#ffffff"}]
    } else {
        set panelBg $fieldBg
    }
    if {[isDarkColor_ $panelBg] != $dark} {
        set dark [isDarkColor_ $panelBg]
    }

    set accent   [expr {$dark ? "#6cb6ff" : "#1b5fd1"}]
    set border   [blendHex_ $fg $panelBg 0.24]
    set barBg    $frameBg
    set boxBg    $panelBg
    set muted    [blendHex_ $fg $panelBg 0.58]
    set secFg    [blendHex_ $fg $panelBg 0.72]
    set selBg    [blendHex_ $accent $panelBg [expr {$dark ? 0.26 : 0.15}]]
    set hoverBg  [blendHex_ $fg $panelBg [expr {$dark ? 0.12 : 0.07}]]
    set cardBg   [blendHex_ $fg $panelBg [expr {$dark ? 0.06 : 0.03}]]
    set matchFg  $accent
    set matchBg  [blendHex_ $accent $panelBg [expr {$dark ? 0.28 : 0.16}]]
    set badgeBg  [blendHex_ $fg $panelBg 0.11]
    set badgeFg  [blendHex_ $fg $panelBg 0.78]
    set openFg   [expr {$dark ? "#6ee798" : "#177a37"}]
    set openBg   [blendHex_ $openFg $panelBg 0.16]
    set disFg    [blendHex_ $fg $panelBg 0.45]
    set warnFg   [expr {$dark ? "#f0b86c" : "#9a5b00"}]
    set warnBg   [blendHex_ $warnFg $panelBg 0.15]
    set pillActBg [blendHex_ $accent $panelBg [expr {$dark ? 0.30 : 0.18}]]

    set palette [dict create \
        dark      $dark \
        barBg     $barBg \
        boxBg     $boxBg \
        panelBg   $panelBg \
        border    $border \
        fg        $fg \
        muted     $muted \
        secFg     $secFg \
        accent    $accent \
        selBg     $selBg \
        hoverBg   $hoverBg \
        cardBg    $cardBg \
        matchFg   $matchFg \
        matchBg   $matchBg \
        badgeBg   $badgeBg \
        badgeFg   $badgeFg \
        openFg    $openFg \
        openBg    $openBg \
        disFg     $disFg \
        warnFg    $warnFg \
        warnBg    $warnBg \
        pillActBg $pillActBg]
    return $palette
}

# Derives the qf_* fonts from the application's. An unchanged font is left
# alone: "font configure" makes Tk recompute every widget at the next idle turn,
# and when that runs from an update inside a window's <Destroy> handler (closing
# a tree window) Tk measures a font already freed and crashes.
proc ::quickfind::ui::ensureFonts_ {} {
    variable fontOpts
    set baseReg [expr {"font_Regular" in [font names] ? "font_Regular" : "TkDefaultFont"}]
    set baseSml [expr {"font_Small"   in [font names] ? "font_Small"   : $baseReg}]

    set regActual [font actual $baseReg]
    set smlActual [font actual $baseSml]

    foreach {fname actual weight} [list \
        qf_RegularFont   $regActual normal \
        qf_BoldFont      $regActual bold \
        qf_SmallFont     $smlActual normal \
        qf_SmallBoldFont $smlActual bold] {
        set opts [list \
            -family [dict get $actual -family] \
            -size   [dict get $actual -size] \
            -weight $weight \
            -slant  [dict get $actual -slant]]
        if {$fname in [font names]} {
            if {![info exists fontOpts($fname)] || $fontOpts($fname) ne $opts} {
                catch { font configure $fname {*}$opts }
            }
        } else {
            catch { font create $fname {*}$opts }
        }
        set fontOpts($fname) $opts
    }
}

proc ::quickfind::ui::fitText_ {text fontName maxPx} {
    if {$maxPx <= 20 || $text eq ""} {
        return ""
    }
    if {[font measure $fontName $text] <= $maxPx} {
        return $text
    }
    set ell "\u2026"
    set ellW [font measure $fontName $ell]
    set target [expr {$maxPx - $ellW}]
    if {$target <= 0} {
        return $ell
    }
    set lo 0
    set hi [string length $text]
    while {$lo < $hi} {
        set mid [expr {($lo + $hi + 1) / 2}]
        set sub [string range $text 0 [expr {$mid - 1}]]
        if {[font measure $fontName $sub] <= $target} {
            set lo $mid
        } else {
            set hi [expr {$mid - 1}]
        }
    }
    return "[string range $text 0 [expr {$lo - 1}]]$ell"
}

# Installs bindings on a Quick Find search entry. <Control-k> and
# <Control-space> end with break so TEntry's X11 kill-line class binding never
# truncates the query text.
proc ::quickfind::ui::installEntryBindings_ {entry} {
    bind $entry <Control-k>     { ::quickfind::ui::onEntryShortcut %W ; break }
    bind $entry <Control-K>     { ::quickfind::ui::onEntryShortcut %W ; break }
    bind $entry <Control-space> { ::quickfind::ui::onEntryShortcut %W ; break }

    bind $entry <Button-1> +[list ::quickfind::ui::onEntryClick $entry]

    bind $entry <Up>    { ::quickfind::ui::stepSelection Up    ; break }
    bind $entry <Down>  { ::quickfind::ui::stepSelection Down  ; break }
    bind $entry <Prior> { ::quickfind::ui::stepSelection Prior ; break }
    bind $entry <Next>  { ::quickfind::ui::stepSelection Next  ; break }

    bind $entry <Control-Left>  { ::quickfind::ui::stepSelection Left  ; break }
    bind $entry <Control-Right> { ::quickfind::ui::stepSelection Right ; break }
    bind $entry <Left>  { if {[::quickfind::ui::handleGridHorizKey Left %s]}  { break } }
    bind $entry <Right> { if {[::quickfind::ui::handleGridHorizKey Right %s]} { break } }

    bind $entry <Return>   { ::quickfind::ui::activateSelected ; break }
    bind $entry <KP_Enter> { ::quickfind::ui::activateSelected ; break }

    bind $entry <Tab>          { ::quickfind::ui::cycleCategory 1  ; break }
    bind $entry <Shift-Tab>    { ::quickfind::ui::cycleCategory -1 ; break }
    catch { bind $entry <ISO_Left_Tab> { ::quickfind::ui::cycleCategory -1 ; break } }

    bind $entry <Escape> { ::quickfind::ui::close 1 ; break }
}

proc ::quickfind::ui::handleGridHorizKey {key {state 0}} {
    variable isOpen
    variable shownItems
    if {[string is integer -strict $state] && ($state & 1)} {
        return 0
    }
    if {$isOpen && $::quickfind::viewMode eq "grid" && [llength $shownItems] > 0} {
        stepSelection $key
        return 1
    }
    return 0
}

proc ::quickfind::ui::onEntryShortcut {w} {
    variable isOpen
    if {!$isOpen} {
        open
    }
    if {[winfo exists $w]} {
        $w selection range 0 end
    }
}

# Closes the panel when focus moves to any widget outside Quick Find, but not
# when it moves to a control inside the bar or panel (pills, Show more, ...).
proc ::quickfind::ui::onAnyFocusOut {w} {
    variable isOpen
    variable bar
    variable panel
    if {!$isOpen} {
        return
    }
    if {$w eq $bar || [string match "$bar.*" $w] ||
        $w eq $panel || [string match "$panel.*" $w]} {
        after idle [list ::quickfind::ui::checkFocusAfterOut_]
    }
}

proc ::quickfind::ui::checkFocusAfterOut_ {} {
    variable isOpen
    variable bar
    variable panel
    if {!$isOpen} {
        return
    }
    set cur ""
    catch { set cur [focus] }
    if {$cur eq ""} {
        return
    }
    if {$cur ne $bar && ![string match "$bar.*" $cur] &&
        $cur ne $panel && ![string match "$panel.*" $cur]} {
        close 0
    }
}

proc ::quickfind::ui::onEntryClick {w} {
    variable isOpen
    variable openTimer
    if {$isOpen} {
        return
    }
    rememberFocus_
    if {$openTimer ne ""} {
        catch { after cancel $openTimer }
    }
    set openTimer [after idle { ::quickfind::ui::finishEntryClick_ }]
}

proc ::quickfind::ui::finishEntryClick_ {} {
    variable isOpen
    variable openTimer
    set openTimer ""
    if {!$isOpen} {
        openPanel_ 0
    }
}

proc ::quickfind::ui::buildBar_ {} {
    variable bar
    variable topbarMode
    if {[winfo exists $bar]} {
        return
    }
    ensureFonts_
    set pal [resolvePalette]

    if {$topbarMode} {
        ttk::frame $bar -padding {4 1 4 1}
    } else {
        ttk::frame $bar -padding {8 4 8 4}
    }
    frame $bar.box -bd 0 -highlightthickness 1 \
        -background [dict get $pal boxBg] \
        -highlightbackground [dict get $pal border] \
        -highlightcolor [dict get $pal accent]
    if {$topbarMode} {
        pack $bar.box -side left -fill x -expand 1 -padx {6 4} -pady 2
    } else {
        pack $bar.box -anchor center
    }

    label $bar.box.icon -text "\u2315" -bd 0 -padx 6 -pady 2 \
        -font qf_RegularFont \
        -background [dict get $pal boxBg] \
        -foreground [dict get $pal muted]

    ttk::entry $bar.box.entry -width 36 \
        -textvariable ::quickfind::ui::queryVar

    label $bar.box.clear -text "\u00d7" -bd 0 -padx 5 -pady 1 \
        -cursor hand2 -font qf_BoldFont \
        -background [dict get $pal boxBg] \
        -foreground [dict get $pal muted]
    bind $bar.box.clear <Button-1> { ::quickfind::ui::clearQuery ; break }

    label $bar.box.hint -text [::quickfind::trOr QuickFindShortcutHint "Ctrl+K"] \
        -bd 0 -padx 6 -pady 2 -font qf_SmallFont \
        -background [dict get $pal boxBg] \
        -foreground [dict get $pal muted]
    bind $bar.box.hint <Button-1> { ::quickfind::ui::open ; break }
    bind $bar.box.icon <Button-1> { ::quickfind::ui::open ; break }

    # The entry is packed last so that a narrow bar shortens it, not the hint
    # and the clear button.
    pack $bar.box.icon  -side left
    pack $bar.box.hint  -side right
    pack $bar.box.entry -side left -fill x -expand 1 -pady 2

    installEntryBindings_ $bar.box.entry
    bind $bar <<ThemeChanged>> {+::quickfind::ui::onThemeChanged %W}

    trace remove variable ::quickfind::ui::queryVar write ::quickfind::ui::onQueryWrite_
    trace add variable ::quickfind::ui::queryVar write ::quickfind::ui::onQueryWrite_
}

# X11 Tk draws the window menubar as a Menu widget, which cannot hold an entry
# widget. A custom topbar mirrors .menu with menubuttons and hosts .qfbar right
# after Help, so Quick Find shares the menubar row instead of taking a second
# one. Other platforms keep their native menubar and the packed .qfbar row.
proc ::quickfind::ui::canUseTopBar_ {} {
    if {[catch {tk windowingsystem} wsys] || $wsys ne "x11"} {
        return 0
    }
    if {![winfo exists .menu] || [winfo class .menu] ne "Menu"} {
        return 0
    }
    return 1
}

proc ::quickfind::ui::topbarIsAttached_ {} {
    if {[catch {. cget -menu} cur]} {
        return 0
    }
    return [expr {$cur eq ".menu"}]
}

proc ::quickfind::ui::ensureTopBarSpacer_ {} {
    variable topbarSpacer
    if {![winfo exists $topbarSpacer]} {
        ttk::frame $topbarSpacer
        pack propagate $topbarSpacer 0
    }
}

# A flat menubutton look for the mirrored menu bar: the theme's TMenubutton
# layout without its dropdown indicator, since a menubar entry is a label.
# Written again only when the theme or its colours differ: configuring a style
# makes ttk repaint every widget of the app.
proc ::quickfind::ui::ensureTopBarStyle_ {} {
    variable topbarStyled
    set style QuickFind.TMenubutton
    set layout ""
    catch {set layout [ttk::style layout TMenubutton]}
    regsub -all {Menubutton\.indicator\s+-side\s+\S+\s+-sticky\s+\{[^\}]*\}\s*} $layout "" layout
    set bg [ttk::style lookup . -background]
    if {$bg eq ""} { set bg [ttk::style lookup TFrame -background "" "#ececec"] }
    set fg [ttk::style lookup . -foreground]
    if {$fg eq ""} { set fg [ttk::style lookup TLabel -foreground "" "#1c1e21"] }
    set activeBg [ttk::style lookup . -background active $bg]
    set activeFg [ttk::style lookup . -foreground active $fg]
    set disabledFg [ttk::style lookup . -foreground disabled $fg]
    set font TkMenuFont
    if {[llength [info commands font]] && "font_Menu" in [font names]} {
        set font font_Menu
    }
    set want [list [ttk::style theme use] $layout $bg $fg $activeBg $activeFg $disabledFg $font]
    if {$want eq $topbarStyled} { return }
    set topbarStyled $want
    if {$layout ne ""} {
        catch {ttk::style layout $style $layout}
    }
    catch {
        ttk::style configure $style \
            -background $bg -foreground $fg -relief flat -borderwidth 0 \
            -padding {8 4} -font $font
        ttk::style map $style \
            -background [list active $activeBg pressed $activeBg disabled $bg] \
            -foreground [list active $activeFg disabled $disabledFg]
    }
}

proc ::quickfind::ui::installTopBar_ {} {
    variable topbar
    variable topbarMode
    if {[info exists ::quickfind::barInOwnRow] && $::quickfind::barInOwnRow} {
        return 0
    }
    if {![canUseTopBar_]} {
        return 0
    }
    if {!$topbarMode} {
        if {![topbarIsAttached_]} {
            return 0
        }
        catch {. configure -menu {}}
        set topbarMode 1
    }
    ensureTopBarStyle_
    if {![winfo exists $topbar]} {
        ttk::frame $topbar -padding {6 2 6 2}
        bind $topbar <<ThemeChanged>> {+::quickfind::ui::styleTopBar_}
    }
    ensureTopBarSpacer_
    return 1
}

proc ::quickfind::ui::styleTopBar_ {} {
    ensureTopBarStyle_
}

# Switches .qfbar between its default place in the topbar and the older packed
# row below the native menubar.
proc ::quickfind::ui::setBarMode_ {inTopBar} {
    variable bar
    if {![winfo exists $bar]} {
        return
    }
    catch {pack forget $bar.box}
    if {$inTopBar} {
        catch {$bar configure -padding {4 1 4 1}}
        catch {pack $bar.box -side left -fill x -expand 1 -padx {6 4} -pady 2}
    } else {
        catch {$bar configure -padding {8 4 8 4}}
        catch {pack $bar.box -anchor center}
    }
}

proc ::quickfind::ui::uninstallTopBar_ {} {
    variable topbar
    variable topbarMode
    variable bar
    variable topbarAnchor
    if {!$topbarMode && ![winfo exists $topbar]} {
        return 0
    }
    if {[winfo exists $bar]} {
        catch {place forget $bar}
    }
    if {[winfo exists $topbar]} {
        destroy $topbar
    }
    set topbarMode 0
    set topbarAnchor ""
    if {[winfo exists .menu]} {
        catch {. configure -menu .menu}
    }
    return 1
}

# Applies the Misc preference immediately: own row restores the native menubar
# and packs .qfbar before .pw; the default embeds it after Help in the topbar.
proc ::quickfind::ui::applyBarPlacement {} {
    variable bar
    variable panel
    variable topbar
    variable topbarMode
    variable isOpen
    if {![llength [info commands winfo]] || ![winfo exists .]} {
        return
    }
    if {[info exists ::quickfind::barInOwnRow] && $::quickfind::barInOwnRow} {
        uninstallTopBar_
        if {![winfo exists $bar]} {
            buildBar_
        } else {
            setBarMode_ 0
        }
        applyBarVisibility
        return
    }
    if {![canUseTopBar_]} {
        applyBarVisibility
        return
    }
    if {$topbarMode && ![winfo exists $topbar]} {
        set topbarMode 0
    }
    if {![installTopBar_]} {
        applyBarVisibility
        return
    }
    if {![winfo exists $bar]} {
        buildBar_
    } else {
        setBarMode_ 1
    }
    packTopBar_
    refreshTopBar_
    if {$isOpen && [winfo exists $panel]} {
        syncInlineSearchBar_
        placeAndClampPanel_
    }
}

proc ::quickfind::ui::packTopBar_ {} {
    variable topbar
    if {![winfo exists $topbar]} {
        return
    }
    if {[winfo exists .pw] && [winfo manager .pw] eq "pack"} {
        pack $topbar -side top -fill x -before .pw
    } else {
        pack $topbar -side top -fill x
    }
}

proc ::quickfind::ui::sizeTopBarSpacer_ {} {
    variable topbarSpacer
    variable bar
    if {![winfo exists $topbarSpacer] || ![winfo exists $bar]} {
        return
    }
    set reqW [winfo reqwidth $bar]
    if {$reqW <= 1} { set reqW 360 }
    set rootW [winfo width .]
    if {$rootW <= 1} { set rootW 1024 }
    set cap [expr {max(150, $rootW / 3)}]
    set w [expr {min($reqW, 420, $cap)}]
    set reqH [winfo reqheight $bar]
    if {$reqH <= 1} { set reqH 28 }
    catch { $topbarSpacer configure -width $w -height $reqH }
}

proc ::quickfind::ui::packTopBarSpacer_ {anchor} {
    variable topbarSpacer
    variable topbarAnchor
    set topbarAnchor $anchor
    if {![winfo exists $topbarSpacer]} {
        return
    }
    sizeTopBarSpacer_
    set opts [list -side left -padx {10 6} -pady 2]
    if {$anchor ne "" && [winfo exists $anchor]} {
        pack $topbarSpacer {*}$opts -after $anchor
    } else {
        pack $topbarSpacer {*}$opts
    }
}

# Rebuilds the mirror buttons from .menu; the Quick Find bar and its spacer
# survive so an open bar keeps its entry text while the toolbar is redrawn.
proc ::quickfind::ui::refreshTopBar_ {} {
    variable topbar
    variable topbarSpacer
    variable topbarMode
    if {!$topbarMode || ![winfo exists $topbar] || ![winfo exists .menu]} {
        return
    }
    ensureTopBarSpacer_
    foreach child [winfo children $topbar] {
        if {$child ne $topbarSpacer} {
            destroy $child
        }
    }
    pack forget $topbarSpacer

    set n [.menu index end]
    if {$n eq "none"} {
        return
    }
    set helpIdx -1
    set lastCascade -1
    for {set i 0} {$i <= $n} {incr i} {
        if {[.menu type $i] ne "cascade"} { continue }
        set lastCascade $i
        set sub ""
        catch {set sub [.menu entrycget $i -menu]}
        set tag ""
        catch {set tag $::MenuLabels(.menu,$i)}
        if {$sub eq ".menu.helpmenu" || $tag eq "Help"} {
            set helpIdx $i
        }
    }
    set spacerAfter [expr {$helpIdx >= 0 ? $helpIdx : $lastCascade}]

    set spacerPacked 0
    set anchorWidget ""
    set lastW ""
    for {set i 0} {$i <= $n} {incr i} {
        if {!$spacerPacked && $i > $spacerAfter} {
            packTopBarSpacer_ $anchorWidget
            set spacerPacked 1
        }
        set type [.menu type $i]
        if {$type eq "separator"} { continue }
        set w ""
        if {$type eq "cascade"} {
            set sub ""
            catch {set sub [.menu entrycget $i -menu]}
            if {$sub eq "" || ![winfo exists $sub]} { continue }
            set img ""
            catch {set img [.menu entrycget $i -image]}
            set lbl ""
            catch {set lbl [.menu entrycget $i -label]}
            set under 0
            catch {set under [.menu entrycget $i -underline]}
            set w $topbar.mb$i
            bindMenuSteps_ $sub
            if {$img ne "" && $lbl eq ""} {
                ttk::menubutton $w -menu $sub -image $img \
                    -style QuickFind.TMenubutton -padding {2 0}
            } else {
                ttk::menubutton $w -menu $sub -text $lbl -underline $under \
                    -style QuickFind.TMenubutton -cursor hand2
            }
            set st normal
            catch {set st [.menu entrycget $i -state]}
            if {$st ne "normal"} {
                catch {$w configure -state $st}
            }
            pack $w -side left
        } elseif {$type eq "command"} {
            set img ""
            catch {set img [.menu entrycget $i -image]}
            set lbl ""
            catch {set lbl [.menu entrycget $i -label]}
            set cmd ""
            catch {set cmd [.menu entrycget $i -command]}
            set w $topbar.cmd$i
            if {$img ne ""} {
                ttk::button $w -image $img -style QuickFind.TMenubutton \
                    -padding {2 0}
            } else {
                ttk::button $w -text $lbl -style QuickFind.TMenubutton
            }
            if {$cmd ne ""} {
                $w configure -command $cmd
            }
            set st normal
            catch {set st [.menu entrycget $i -state]}
            if {$st ne "normal"} {
                catch {$w state disabled}
            }
            pack $w -side left -padx 1 -pady 1
        }
        if {$w ne ""} {
            set lastW $w
            if {$i == $spacerAfter} {
                set anchorWidget $w
            }
        }
    }
    if {!$spacerPacked} {
        set anchor $anchorWidget
        if {$anchor eq ""} { set anchor $lastW }
        packTopBarSpacer_ $anchor
    }
    applyBarVisibility
}

# The menubuttons of the mirrored menu bar that can be opened, left to right.
proc ::quickfind::ui::topBarMenus_ {} {
    variable topbar
    variable topbarMode
    if {!$topbarMode || ![winfo exists $topbar]} { return {} }
    return [lmap w [pack slaves $topbar] {
        if {[winfo class $w] ne "TMenubutton" || [$w instate disabled]} { continue }
        set w
    }]
}

# Opens a menu of the mirrored bar from the keyboard: the one whose underlined
# letter is char, or the first for "" (F10). Tk's own traversal knows a native
# menu bar and classic menubuttons only. Returns whether it opened one.
proc ::quickfind::ui::traverseToMenu_ {char} {
    foreach mb [topBarMenus_] {
        set under [$mb cget -underline]
        if {$char eq "" || ($under >= 0 &&
            [string equal -nocase $char [string index [$mb cget -text] $under]])} {
            postTopBarMenu_ $mb
            return 1
        }
    }
    return 0
}

proc ::quickfind::ui::postTopBarMenu_ {mb {activate 1}} {
    ::tk::MenuUnpost {}
    event generate $mb <<Invoke>>
    set m [$mb cget -menu]
    if {$activate && [winfo viewable $m]} { ::tk::MenuFirstEntry $m }
}

# Left and Right in a menu posted from the mirrored bar move to the next menu
# along, as in a native menu bar. Returns 0 for what Tk's own Menu binding
# handles: entering and leaving a submenu, and every key with the native bar.
proc ::quickfind::ui::stepTopBarMenu_ {m delta} {
    set active ""
    catch { set active [$m type active] }
    if {$delta > 0 && $active eq "cascade"} { return 0 }
    set top $m
    while {[winfo parent $top] ne ".menu"} {
        if {$delta < 0 || $top eq "."} { return 0 }
        set top [winfo parent $top]
    }
    set mbs [topBarMenus_]
    set at [lsearch -exact [lmap mb $mbs {$mb cget -menu}] $top]
    if {$at < 0} { return 0 }
    postTopBarMenu_ [lindex $mbs [expr {($at + $delta) % [llength $mbs]}]]
    return 1
}

# With a menu of the mirrored bar open, pointing at another heading opens that
# one. The open menu holds the grab, so it is the one told of the motion.
proc ::quickfind::ui::hoverTopBarMenu_ {m x y} {
    variable topbar
    set over [winfo containing $x $y]
    if {![string match "$topbar.*" $over] || $over ni [topBarMenus_]} { return }
    set posted $::tk::Priv(popup)
    if {$posted eq "" || [$over cget -menu] eq $posted} { return }
    postTopBarMenu_ $over 0
}

proc ::quickfind::ui::bindMenuSteps_ {m} {
    bind $m <Motion> { ::quickfind::ui::hoverTopBarMenu_ %W %X %Y }
    bind $m <Left>  { if {[::quickfind::ui::stepTopBarMenu_ %W -1]} { break } }
    bind $m <Right> { if {[::quickfind::ui::stepTopBarMenu_ %W 1]} { break } }
    # Tk's own <Escape> goes back to .menu, which is not on screen here.
    if {[winfo parent $m] eq ".menu"} {
        bind $m <Escape> { if {$::quickfind::ui::topbarMode} { ::tk::MenuUnpost %W; break } }
    }
    foreach child [winfo children $m] {
        if {[winfo class $child] eq "Menu"} { bindMenuSteps_ $child }
    }
}

proc ::quickfind::ui::buildPanel_ {} {
    variable panel
    if {[winfo exists $panel]} {
        return
    }
    ensureFonts_
    set pal [resolvePalette]
    set pBg [dict get $pal panelBg]

    frame $panel -bd 0 -highlightthickness 1 \
        -background $pBg \
        -highlightbackground [dict get $pal border] \
        -highlightcolor [dict get $pal border]

    # Inline search row used only when the top header bar (.qfbar) is hidden.
    frame $panel.search -background $pBg -padx 8 -pady 6
    label $panel.search.icon -text "\u2315" -bd 0 -padx 4 \
        -font qf_RegularFont -background $pBg -foreground [dict get $pal muted]
    ttk::entry $panel.search.entry -textvariable ::quickfind::ui::queryVar
    label $panel.search.clear -text "\u00d7" -bd 0 -padx 5 -cursor hand2 \
        -font qf_BoldFont -background $pBg -foreground [dict get $pal muted]
    bind $panel.search.clear <Button-1> { ::quickfind::ui::clearQuery ; break }
    pack $panel.search.icon  -side left
    pack $panel.search.entry -side left -fill x -expand 1
    installEntryBindings_ $panel.search.entry

    frame $panel.top -background $pBg -padx 10 -pady 5
    label $panel.top.count -text "" -anchor w -bd 0 \
        -font qf_SmallBoldFont -background $pBg -foreground [dict get $pal secFg]

    frame $panel.top.modes -background $pBg
    button $panel.top.listBtn -text [::quickfind::trOr QuickFindViewList "List"] \
        -bd 1 -relief flat -padx 8 -pady 1 -cursor hand2 \
        -font qf_SmallFont -highlightthickness 0 \
        -command [list ::quickfind::ui::setViewMode list]
    button $panel.top.gridBtn -text [::quickfind::trOr QuickFindViewGrid "Grid"] \
        -bd 1 -relief flat -padx 8 -pady 1 -cursor hand2 \
        -font qf_SmallFont -highlightthickness 0 \
        -command [list ::quickfind::ui::setViewMode grid]

    pack $panel.top.count   -side left -fill x -expand 1
    pack $panel.top.gridBtn -side right -padx {2 0}
    pack $panel.top.listBtn -side right

    frame $panel.pills -background $pBg -padx 8 -pady 2
    foreach cat [concat [list all] $::quickfind::categories] {
        button $panel.pills.$cat -text [::quickfind::categoryLabel $cat] \
            -bd 1 -relief flat -padx 6 -pady 1 -cursor hand2 \
            -font qf_SmallFont -highlightthickness 0 \
            -command [list ::quickfind::ui::selectCategory $cat]
    }

    frame $panel.sepTop -height 1 -background [dict get $pal border]

    frame $panel.body -background $pBg
    canvas $panel.body.canvas -bd 0 -highlightthickness 0 \
        -background $pBg -yscrollcommand [list $panel.body.vsb set]
    ttk::scrollbar $panel.body.vsb -orient vertical \
        -command [list $panel.body.canvas yview]
    pack $panel.body.canvas -side left -fill both -expand 1

    bind $panel.body.canvas <Button-4>   { ::quickfind::ui::onWheel -1 ; break }
    bind $panel.body.canvas <Button-5>   { ::quickfind::ui::onWheel  1 ; break }
    bind $panel.body.canvas <MouseWheel> { ::quickfind::ui::onWheel [expr {%D > 0 ? -1 : 1}] ; break }
    bind $panel.body.canvas <Motion>     { ::quickfind::ui::onCanvasMotion %x %y }

    frame $panel.sepBot -height 1 -background [dict get $pal border]
    frame $panel.footer -background $pBg -padx 10 -pady 5
    label $panel.footer.hint \
        -text [::quickfind::trOr QuickFindFooterHint "\u2191\u2193 Navigate \u00b7 Enter Open \u00b7 Tab Filter \u00b7 Esc Close"] \
        -anchor w -bd 0 -font qf_SmallFont \
        -background $pBg -foreground [dict get $pal muted]
    button $panel.footer.more -text "" -bd 1 -relief flat -padx 10 -pady 2 \
        -cursor hand2 -font qf_SmallBoldFont -highlightthickness 0 \
        -command ::quickfind::ui::expand
    button $panel.footer.less -text [::quickfind::trOr QuickFindShowLess "Show less"] \
        -bd 1 -relief flat -padx 10 -pady 2 -cursor hand2 \
        -font qf_SmallBoldFont -highlightthickness 0 \
        -command ::quickfind::ui::collapse

    pack $panel.footer.hint -side left -fill x -expand 1

    pack $panel.top    -side top -fill x
    pack $panel.pills  -side top -fill x
    pack $panel.sepTop -side top -fill x
    pack $panel.footer -side bottom -fill x
    pack $panel.sepBot -side bottom -fill x
    pack $panel.body   -side top -fill both -expand 1
}

proc ::quickfind::ui::installRootHooks_ {} {
    variable rootHooksInstalled
    if {$rootHooksInstalled || ![winfo exists .]} {
        return
    }
    set rootHooksInstalled 1
    bind . <Configure> +[list ::quickfind::ui::onRootConfigure %W]
    bind . <Alt-Key> {+ if {[::quickfind::ui::traverseToMenu_ %A]} { break } }
    bind . <F10> {+ if {[::quickfind::ui::traverseToMenu_ ""]} { break } }
    bind all <ButtonPress-1> +[list ::quickfind::ui::onGlobalButtonPress %W]
    bind all <FocusOut> +[list ::quickfind::ui::onAnyFocusOut %W]
}

# Ensures .qfbar exists and is mounted in the topbar after Help on X11, or
# packed at the top of . before .pw elsewhere, when $::quickfind::showTopBar
# is enabled; hides it when the option is off.
proc ::quickfind::ui::ensureMounted {} {
    variable bar
    if {![llength [info commands winfo]] || ![winfo exists .]} {
        return
    }
    set inTopBar [installTopBar_]
    buildBar_
    buildPanel_
    installRootHooks_
    if {$inTopBar} {
        packTopBar_
        refreshTopBar_
    } else {
        applyBarVisibility
    }
}

proc ::quickfind::ui::applyBarVisibility {} {
    variable bar
    variable panel
    variable topbar
    variable topbarSpacer
    variable topbarMode
    variable topbarAnchor
    variable isOpen
    if {![winfo exists $bar]} {
        buildBar_
    }
    styleTopBar_
    if {$topbarMode && [winfo exists $topbar]} {
        packTopBar_
        if {[info exists ::quickfind::showTopBar] && $::quickfind::showTopBar} {
            sizeTopBarSpacer_
            set opts [list -side left -padx {10 6} -pady 2]
            if {$topbarAnchor ne "" && [winfo exists $topbarAnchor]} {
                pack $topbarSpacer {*}$opts -after $topbarAnchor
            } else {
                pack $topbarSpacer {*}$opts
            }
            raise $bar
            place $bar -in $topbarSpacer -x 0 -y 0 -relwidth 1 -relheight 1
        } else {
            place forget $bar
            pack forget $topbarSpacer
        }
    } elseif {[info exists ::quickfind::showTopBar] && $::quickfind::showTopBar} {
        set beforeOpt {}
        if {[winfo exists .pw] && [winfo manager .pw] eq "pack"} {
            set beforeOpt [list -before .pw]
        }
        pack $bar -side top -fill x {*}$beforeOpt
    } else {
        pack forget $bar
    }
    if {$isOpen && [winfo exists $panel]} {
        syncInlineSearchBar_
        placeAndClampPanel_
    }
}

proc ::quickfind::ui::syncInlineSearchBar_ {} {
    variable panel
    if {![winfo exists $panel]} {
        return
    }
    if {[info exists ::quickfind::showTopBar] && $::quickfind::showTopBar} {
        pack forget $panel.search
    } else {
        pack $panel.search -side top -fill x -before $panel.top
    }
}

proc ::quickfind::ui::syncClearButtons_ {} {
    variable bar
    variable panel
    variable queryVar
    set hasText [expr {$queryVar ne ""}]
    if {[winfo exists $bar.box.clear]} {
        if {$hasText} {
            pack $bar.box.clear -side right -before $bar.box.entry
        } else {
            pack forget $bar.box.clear
        }
    }
    if {[winfo exists $panel.search.clear]} {
        if {$hasText} {
            pack $panel.search.clear -side right -before $panel.search.entry
        } else {
            pack forget $panel.search.clear
        }
    }
}

proc ::quickfind::ui::applyThemeStyles_ {} {
    variable bar
    variable panel
    ensureFonts_
    set pal [resolvePalette]
    set pBg [dict get $pal panelBg]
    set fg  [dict get $pal fg]
    set mut [dict get $pal muted]
    set brd [dict get $pal border]
    set acc [dict get $pal accent]

    if {[winfo exists $bar]} {
        set bBg [dict get $pal boxBg]
        $bar.box configure -background $bBg -highlightbackground $brd -highlightcolor $acc
        $bar.box.icon configure -background $bBg -foreground $mut -font qf_RegularFont
        $bar.box.clear configure -background $bBg -foreground $mut -font qf_BoldFont
        $bar.box.hint configure -background $bBg -foreground $mut \
            -font qf_SmallFont -text [::quickfind::trOr QuickFindShortcutHint "Ctrl+K"]
    }

    styleTopBar_

    if {[winfo exists $panel]} {
        $panel configure -background $pBg -highlightbackground $brd -highlightcolor $brd
        $panel.search configure -background $pBg
        $panel.search.icon configure -background $pBg -foreground $mut
        $panel.search.clear configure -background $pBg -foreground $mut
        $panel.top configure -background $pBg
        $panel.top.count configure -background $pBg -foreground [dict get $pal secFg] -font qf_SmallBoldFont
        $panel.pills configure -background $pBg
        $panel.sepTop configure -background $brd
        $panel.sepBot configure -background $brd
        $panel.body configure -background $pBg
        $panel.body.canvas configure -background $pBg
        $panel.footer configure -background $pBg
        $panel.footer.hint configure -background $pBg -foreground $mut -font qf_SmallFont \
            -text [::quickfind::trOr QuickFindFooterHint "\u2191\u2193 Navigate \u00b7 Enter Open \u00b7 Tab Filter \u00b7 Esc Close"]

        foreach {btn mode labelTag fallback} {
            listBtn list QuickFindViewList "List"
            gridBtn grid QuickFindViewGrid "Grid"
        } {
            set active [expr {$::quickfind::viewMode eq $mode}]
            $panel.top.$btn configure \
                -text [::quickfind::trOr $labelTag $fallback] \
                -font [expr {$active ? "qf_SmallBoldFont" : "qf_SmallFont"}] \
                -background [expr {$active ? [dict get $pal pillActBg] : [dict get $pal badgeBg]}] \
                -foreground [expr {$active ? $acc : $fg}] \
                -activebackground [dict get $pal hoverBg] \
                -activeforeground $fg
        }

        foreach fbtn {more less} {
            $panel.footer.$fbtn configure \
                -font qf_SmallBoldFont \
                -background [dict get $pal pillActBg] \
                -foreground $acc \
                -activebackground [dict get $pal hoverBg] \
                -activeforeground $fg
        }
        $panel.footer.less configure -text [::quickfind::trOr QuickFindShowLess "Show less"]

        stylePills_
    }
}

proc ::quickfind::ui::stylePills_ {} {
    variable panel
    variable activeCategory
    variable lastRank
    variable emptyMode
    variable palette

    if {![winfo exists $panel.pills]} {
        return
    }
    if {[dict size $palette] == 0} {
        resolvePalette
    }
    set pal $palette
    set counts [expr {[dict exists $lastRank catCounts] ? [dict get $lastRank catCounts] : [dict create]}]

    foreach cat [concat [list all] $::quickfind::categories] {
        set btn $panel.pills.$cat
        if {![winfo exists $btn]} { continue }
        set lbl [::quickfind::categoryLabel $cat]
        if {!$emptyMode && [dict exists $counts $cat]} {
            append lbl " ([dict get $counts $cat])"
        }
        set isAct [expr {$activeCategory eq $cat}]
        $btn configure \
            -text $lbl \
            -font [expr {$isAct ? "qf_SmallBoldFont" : "qf_SmallFont"}] \
            -background [expr {$isAct ? [dict get $pal pillActBg] : [dict get $pal badgeBg]}] \
            -foreground [expr {$isAct ? [dict get $pal accent] : [dict get $pal badgeFg]}] \
            -activebackground [dict get $pal hoverBg] \
            -activeforeground [dict get $pal fg]
    }
}

# Wraps the category buttons into rows. Each row is a frame of its own: in one
# grid a wide button would widen its column in every row.
proc ::quickfind::ui::layoutPills_ {availWidth} {
    variable panel
    set pills $panel.pills
    if {![winfo exists $pills]} {
        return
    }
    set maxRowW [expr {max(200, $availWidth - 16)}]
    foreach child [winfo children $pills] {
        pack forget $child
    }
    set row -1
    set usedW $maxRowW
    foreach cat [concat [list all] $::quickfind::categories] {
        set btn $pills.$cat
        if {![winfo exists $btn]} { continue }
        set bw [expr {[winfo reqwidth $btn] + 4}]
        if {$usedW + $bw > $maxRowW} {
            incr row
            set usedW 0
            if {![winfo exists $pills.row$row]} { frame $pills.row$row }
            $pills.row$row configure -background [$pills cget -background]
            pack $pills.row$row -side top -anchor w
        }
        pack $btn -in $pills.row$row -side left -padx {0 4} -pady 2
        raise $btn
        incr usedW $bw
    }
}

proc ::quickfind::ui::onThemeChanged {w} {
    variable bar
    variable isOpen
    if {$w ne $bar} {
        return
    }
    applyThemeStyles_
    if {$isOpen} {
        renderPanel_
    }
}

proc ::quickfind::ui::refreshLanguage {} {
    variable isOpen
    applyThemeStyles_
    refreshTopBar_
    if {$isOpen} {
        refreshDataAndRender_ 1
    }
}

proc ::quickfind::ui::activeEntry_ {} {
    variable bar
    variable panel
    if {[info exists ::quickfind::showTopBar] && $::quickfind::showTopBar && [winfo exists $bar.box.entry]} {
        return $bar.box.entry
    }
    if {[winfo exists $panel.search.entry]} {
        return $panel.search.entry
    }
    return $bar.box.entry
}

proc ::quickfind::ui::rememberFocus_ {} {
    variable bar
    variable panel
    variable prevFocus
    set cur ""
    catch { set cur [focus] }
    if {$cur ne "" &&
        $cur ne $bar && ![string match "$bar.*" $cur] &&
        $cur ne $panel && ![string match "$panel.*" $cur]} {
        set prevFocus $cur
    }
}

proc ::quickfind::ui::open {{initialQuery ""}} {
    variable queryVar
    variable suppressTrace
    ensureMounted
    rememberFocus_

    if {$initialQuery ne ""} {
        set suppressTrace 1
        set queryVar $initialQuery
        set suppressTrace 0
    }

    openPanel_ 1
}

proc ::quickfind::ui::openPanel_ {focusEntry} {
    variable isOpen
    variable expanded
    ensureMounted
    set wasOpen $isOpen
    set isOpen 1
    if {!$wasOpen} {
        set expanded 0
    }

    syncInlineSearchBar_
    syncClearButtons_
    applyThemeStyles_
    refreshDataAndRender_ 1

    if {$focusEntry} {
        set entry [activeEntry_]
        if {[winfo exists $entry]} {
            focus $entry
            $entry selection range 0 end
            $entry icursor end
        }
    }
}

proc ::quickfind::ui::close {{restoreFocus 1}} {
    variable panel
    variable isOpen
    variable expanded
    variable prevFocus
    variable playerTimer
    variable openTimer

    if {$playerTimer ne ""} {
        catch { after cancel $playerTimer }
        set playerTimer ""
    }
    if {$openTimer ne ""} {
        catch { after cancel $openTimer }
        set openTimer ""
    }
    set isOpen 0
    set expanded 0
    if {[winfo exists $panel]} {
        place forget $panel
    }

    if {$restoreFocus} {
        if {$prevFocus ne "" && [winfo exists $prevFocus]} {
            catch { focus $prevFocus }
        } elseif {[winfo exists .main.board]} {
            catch { focus .main.board }
        } elseif {[winfo exists .]} {
            catch { focus . }
        }
    }
}

proc ::quickfind::ui::clearQuery {} {
    variable queryVar
    set queryVar ""
    set entry [activeEntry_]
    if {[winfo exists $entry]} {
        focus $entry
    }
}

proc ::quickfind::ui::insertPrefix {prefixStr} {
    variable queryVar
    variable activeCategory
    set activeCategory "all"
    set val [expr {[string index $prefixStr end] eq ":" ? "$prefixStr " : "$prefixStr "}]
    set queryVar $val
    set entry [activeEntry_]
    if {[winfo exists $entry]} {
        focus $entry
        $entry selection clear
        $entry icursor end
    }
}

proc ::quickfind::ui::applyHistoryQuery {histText} {
    variable queryVar
    set queryVar $histText
    set entry [activeEntry_]
    if {[winfo exists $entry]} {
        focus $entry
        $entry selection clear
        $entry icursor end
    }
}

proc ::quickfind::ui::clearHistoryAction {} {
    ::quickfind::clearHistory
    refreshDataAndRender_ 1
}

proc ::quickfind::ui::expand {} {
    variable expanded
    variable isOpen
    if {!$isOpen} {
        openPanel_ 0
    }
    set expanded 1
    recomputeAndRender_ 0
}

proc ::quickfind::ui::collapse {} {
    variable expanded
    variable selectedIndex
    set expanded 0
    recomputeAndRender_ 0
    if {$selectedIndex >= [llength $::quickfind::ui::shownItems]} {
        set selectedIndex [expr {[llength $::quickfind::ui::shownItems] - 1}]
    }
}

proc ::quickfind::ui::setViewMode {mode} {
    if {$mode ni {list grid}} {
        return
    }
    set ::quickfind::viewMode $mode
    applyThemeStyles_
    renderPanel_
}

proc ::quickfind::ui::selectCategory {cat} {
    variable activeCategory
    variable isOpen
    if {$cat ne "all" && $cat ni $::quickfind::categories} {
        return
    }
    set activeCategory $cat
    if {!$isOpen} {
        openPanel_ 0
    } else {
        recomputeAndRender_ 1
    }
}

proc ::quickfind::ui::cycleCategory {delta} {
    variable activeCategory
    set allCats [concat [list all] $::quickfind::categories]
    set idx [lsearch -exact $allCats $activeCategory]
    if {$idx < 0} { set idx 0 }
    set n [llength $allCats]
    set nextIdx [expr {($idx + $delta + $n) % $n}]
    selectCategory [lindex $allCats $nextIdx]
}

proc ::quickfind::ui::onQueryWrite_ {args} {
    variable suppressTrace
    variable isOpen
    variable expanded
    if {$suppressTrace} {
        return
    }
    syncClearButtons_
    set expanded 0
    if {!$isOpen} {
        openPanel_ 0
    } else {
        refreshDataAndRender_ 1
    }
}

proc ::quickfind::ui::schedulePlayerLookup_ {raw} {
    variable playerTimer
    variable playerDebounceMs
    if {$playerTimer ne ""} {
        catch { after cancel $playerTimer }
        set playerTimer ""
    }
    set parsed [::quickfind::parseQuery $raw]
    if {[string length [dict get $parsed query]] < 2} {
        return
    }
    set playerTimer [after $playerDebounceMs [list ::quickfind::ui::runPlayerLookup_ $raw]]
}

proc ::quickfind::ui::runPlayerLookup_ {expectedRaw} {
    variable playerTimer
    variable isOpen
    variable queryVar
    variable playerItems
    set playerTimer ""
    if {!$isOpen || $queryVar ne $expectedRaw} {
        return
    }
    set fetched [::quickfind::collectPlayers $expectedRaw]
    if {$fetched eq $playerItems} {
        return
    }
    set playerItems $fetched
    recomputeAndRender_ 0
}

proc ::quickfind::ui::refreshDataAndRender_ {resetSelection} {
    variable queryVar
    variable tier1Items
    variable playerItems

    ::quickfind::ensureStateLoaded
    set raw $queryVar
    set tier1Items [::quickfind::collectTier1 $raw]
    set playerItems {}
    schedulePlayerLookup_ $raw
    recomputeAndRender_ $resetSelection
}

proc ::quickfind::ui::recomputeAndRender_ {resetSelection} {
    variable queryVar
    variable activeCategory
    variable expanded
    variable tier1Items
    variable playerItems
    variable shownItems
    variable lastRank
    variable emptyMode
    variable selectedIndex

    set prevSelectedId ""
    if {!$resetSelection && $selectedIndex >= 0 && $selectedIndex < [llength $shownItems]} {
        set prevItem [lindex $shownItems $selectedIndex]
        if {[dict exists $prevItem id]} {
            set prevSelectedId [dict get $prevItem id]
        }
    }

    set trimmed [string trim $queryVar]
    set emptyMode [expr {$trimmed eq "" && $activeCategory eq "all"}]

    if {$emptyMode} {
        set sugg [::quickfind::suggestedItems $tier1Items]
        set shownItems $sugg
        set lastRank [dict create \
            total     [llength $sugg] \
            shown     $sugg \
            groups    [expr {[llength $sugg] ? [list [list suggested $sugg]] : {}}] \
            hasMore   0 \
            moreCount 0 \
            catCounts [dict create]]
    } else {
        set combined [concat $tier1Items $playerItems]
        set lastRank [::quickfind::rankAndSlice $combined $queryVar [dict create \
            category $activeCategory \
            expanded $expanded \
            limit    $::quickfind::compactLimit \
            frecency $::quickfind::frecency]]
        set shownItems [dict get $lastRank shown]
    }

    set nShown [llength $shownItems]
    if {$nShown == 0} {
        set selectedIndex -1
    } elseif {$resetSelection || $prevSelectedId eq ""} {
        set selectedIndex 0
    } else {
        set restored 0
        for {set i 0} {$i < $nShown} {incr i} {
            if {[dict get [lindex $shownItems $i] id] eq $prevSelectedId} {
                set selectedIndex $i
                set restored 1
                break
            }
        }
        if {!$restored} {
            set selectedIndex 0
        }
    }

    renderPanel_
}

proc ::quickfind::ui::rootDimensions_ {} {
    set rw [winfo width .]
    set rh [winfo height .]
    if {$rw <= 1 || $rh <= 1} {
        if {![catch {wm geometry .} geom] && [regexp {^([0-9]+)x([0-9]+)} $geom -> gw gh]} {
            if {$gw > 1} { set rw $gw }
            if {$gh > 1} { set rh $gh }
        }
    }
    if {$rw <= 1} { set rw 1024 }
    if {$rh <= 1} { set rh 768 }
    return [list $rw $rh]
}

proc ::quickfind::ui::topOffset_ {} {
    variable bar
    variable topbar
    variable topbarMode
    variable hiddenBarTopOffset
    if {$topbarMode && [winfo exists $topbar]} {
        set th [winfo height $topbar]
        if {$th <= 1} {
            set th [winfo reqheight $topbar]
        }
        set ty [winfo y $topbar]
        if {$ty < 0} { set ty 0 }
        return [expr {$ty + $th + 2}]
    }
    if {[info exists ::quickfind::showTopBar] && $::quickfind::showTopBar && [winfo exists $bar]} {
        set bh [winfo height $bar]
        if {$bh <= 1} {
            set bh [winfo reqheight $bar]
        }
        set by [winfo y $bar]
        if {$by < 0} { set by 0 }
        return [expr {$by + $bh + 2}]
    }
    return $hiddenBarTopOffset
}

proc ::quickfind::ui::computeTargetWidth_ {rootW} {
    variable expanded
    variable compactWidth
    variable sideMargin
    variable minExpandedWidth

    set clampMargin [expr {2 * $sideMargin}]
    if {$expanded} {
        set targetW [expr {[winfo screenwidth .] / 2}]
        set maxW [expr {max($minExpandedWidth, $rootW - $clampMargin)}]
        if {$maxW > $rootW - 4 && $rootW > 40} {
            set maxW [expr {$rootW - 4}]
        }
        return [expr {min($targetW, $maxW)}]
    }
    set maxCompactW [expr {max(180, $rootW - $clampMargin)}]
    return [expr {min($compactWidth, $maxCompactW)}]
}

proc ::quickfind::ui::drawItemContent_ {c idx item x1 y1 x2 y2 isCard} {
    variable selectedIndex
    variable palette

    set pal $palette
    set isSel [expr {$idx == $selectedIndex}]
    set disabled [expr {[dict exists $item disabled] ? [dict get $item disabled] : ""}]
    set isDis [expr {$disabled ne ""}]
    set isOpenBadge [expr {!$isDis && [dict exists $item open] && [dict get $item open]}]
    set shortcut [expr {[dict exists $item shortcut] ? [dict get $item shortcut] : ""}]
    set title [dict get $item title]
    set subtitle [expr {[dict exists $item subtitle] ? [dict get $item subtitle] : ""}]
    set spans [expr {[dict exists $item spans] ? [dict get $item spans] : {}}]

    set bgFill [expr {$isSel ? [dict get $pal selBg] : ($isCard ? [dict get $pal cardBg] : [dict get $pal panelBg])}]
    set bgOut  [expr {$isSel ? [dict get $pal accent] : ($isCard ? [dict get $pal border] : "")}]

    $c create rectangle $x1 $y1 $x2 $y2 \
        -fill $bgFill -outline $bgOut -width 1 \
        -tags [list qf_item qf_item_$idx qf_bg_$idx]

    if {$isSel} {
        $c create rectangle $x1 [expr {$y1 + 3}] [expr {$x1 + 3}] [expr {$y2 - 3}] \
            -fill [dict get $pal accent] -outline "" \
            -tags [list qf_item qf_item_$idx qf_acc_$idx]
    }

    set rightEdge [expr {$x2 - 8}]
    set badgeY [expr {$y1 + 6}]

    if {$shortcut ne ""} {
        set scW [expr {[font measure qf_SmallFont $shortcut] + 10}]
        set bx1 [expr {$rightEdge - $scW}]
        set bh  [expr {[font metrics qf_SmallFont -linespace] + 4}]
        if {$bx1 > $x1 + 80} {
            $c create rectangle $bx1 $badgeY $rightEdge [expr {$badgeY + $bh}] \
                -fill [dict get $pal badgeBg] -outline [dict get $pal border] \
                -tags [list qf_item qf_item_$idx]
            $c create text [expr {$bx1 + 5}] [expr {$badgeY + 2}] \
                -anchor nw -text $shortcut -font qf_SmallFont \
                -fill [dict get $pal badgeFg] \
                -tags [list qf_item qf_item_$idx]
            set rightEdge [expr {$bx1 - 6}]
        }
    }

    if {$isDis} {
        set rTxt [fitText_ $disabled qf_SmallFont 110]
        set rw [expr {[font measure qf_SmallFont $rTxt] + 10}]
        set bx1 [expr {$rightEdge - $rw}]
        set bh  [expr {[font metrics qf_SmallFont -linespace] + 4}]
        if {$bx1 > $x1 + 70} {
            $c create rectangle $bx1 $badgeY $rightEdge [expr {$badgeY + $bh}] \
                -fill [dict get $pal warnBg] -outline "" \
                -tags [list qf_item qf_item_$idx]
            $c create text [expr {$bx1 + 5}] [expr {$badgeY + 2}] \
                -anchor nw -text $rTxt -font qf_SmallFont \
                -fill [dict get $pal warnFg] \
                -tags [list qf_item qf_item_$idx]
            set rightEdge [expr {$bx1 - 6}]
        }
    } elseif {$isOpenBadge} {
        set oTxt [::quickfind::trOr QuickFindBadgeOpen "Open"]
        set ow [expr {[font measure qf_SmallBoldFont $oTxt] + 10}]
        set bx1 [expr {$rightEdge - $ow}]
        set bh  [expr {[font metrics qf_SmallBoldFont -linespace] + 4}]
        if {$bx1 > $x1 + 70} {
            $c create rectangle $bx1 $badgeY $rightEdge [expr {$badgeY + $bh}] \
                -fill [dict get $pal openBg] -outline "" \
                -tags [list qf_item qf_item_$idx]
            $c create text [expr {$bx1 + 5}] [expr {$badgeY + 2}] \
                -anchor nw -text $oTxt -font qf_SmallBoldFont \
                -fill [dict get $pal openFg] \
                -tags [list qf_item qf_item_$idx]
            set rightEdge [expr {$bx1 - 6}]
        }
    }

    set textX [expr {$x1 + 10}]
    set maxTitleW [expr {max(40, $rightEdge - $textX)}]
    set dispTitle [fitText_ $title qf_BoldFont $maxTitleW]
    set dispLen [string length $dispTitle]
    set hasEllipsis [expr {$dispTitle ne $title && [string index $dispTitle end] eq "\u2026"}]
    set usableLen [expr {$hasEllipsis ? ($dispLen - 1) : $dispLen}]

    set titleY [expr {$y1 + 5}]
    set lineH [font metrics qf_RegularFont -linespace]
    set titleFg [expr {$isDis ? [dict get $pal disFg] : [dict get $pal fg]}]

    if {[llength $spans] == 0} {
        $c create text $textX $titleY -anchor nw -text $dispTitle \
            -font qf_RegularFont -fill $titleFg \
            -tags [list qf_item qf_item_$idx]
    } else {
        set curX $textX
        set pos 0
        foreach sp $spans {
            lassign $sp s e
            if {$s >= $usableLen} { break }
            if {$e > $usableLen} { set e $usableLen }
            if {$s > $pos} {
                set pre [string range $dispTitle $pos [expr {$s - 1}]]
                $c create text $curX $titleY -anchor nw -text $pre \
                    -font qf_RegularFont -fill $titleFg \
                    -tags [list qf_item qf_item_$idx]
                incr curX [font measure qf_RegularFont $pre]
            }
            if {$e > $s} {
                set mid [string range $dispTitle $s [expr {$e - 1}]]
                set mw [font measure qf_BoldFont $mid]
                $c create rectangle $curX $titleY [expr {$curX + $mw}] [expr {$titleY + $lineH}] \
                    -fill [dict get $pal matchBg] -outline "" \
                    -tags [list qf_item qf_item_$idx qf_match_span]
                $c create text $curX $titleY -anchor nw -text $mid \
                    -font qf_BoldFont -fill [dict get $pal matchFg] \
                    -tags [list qf_item qf_item_$idx qf_match_text]
                incr curX $mw
            }
            set pos $e
        }
        if {$pos < $dispLen} {
            set tail [string range $dispTitle $pos end]
            $c create text $curX $titleY -anchor nw -text $tail \
                -font qf_RegularFont -fill $titleFg \
                -tags [list qf_item qf_item_$idx]
        }
    }

    if {$subtitle ne ""} {
        set subY [expr {$titleY + $lineH + 1}]
        set subMaxW [expr {max(40, $x2 - $textX - 8)}]
        set dispSub [fitText_ $subtitle qf_SmallFont $subMaxW]
        $c create text $textX $subY -anchor nw -text $dispSub \
            -font qf_SmallFont -fill [dict get $pal muted] \
            -tags [list qf_item qf_item_$idx]
    }

    $c bind qf_item_$idx <ButtonRelease-1> [list ::quickfind::ui::activateIndex $idx]
}

proc ::quickfind::ui::drawEmptyExtras_ {c startY canvasW} {
    variable palette
    set pal $palette
    set y $startY
    set secH [expr {[font metrics qf_SmallBoldFont -linespace] + 8}]
    set chipH [expr {[font metrics qf_SmallFont -linespace] + 8}]

    $c create text 10 [expr {$y + 4}] -anchor nw \
        -text [::quickfind::trOr QuickFindScopedPrefixes "Scoped Prefixes"] \
        -font qf_SmallBoldFont -fill [dict get $pal secFg] \
        -tags qf_section_prefixes
    incr y $secH

    set cx 10
    set maxX [expr {$canvasW - 10}]
    set pIdx 0
    foreach spec [::quickfind::prefixSpecs] {
        set pfx [dict get $spec prefix]
        set lbl [dict get $spec label]
        set cw [expr {[font measure qf_SmallFont $lbl] + 14}]
        if {$cx > 10 && ($cx + $cw) > $maxX} {
            set cx 10
            incr y [expr {$chipH + 4}]
        }
        set tag "qf_prefix_$pIdx"
        $c create rectangle $cx $y [expr {$cx + $cw}] [expr {$y + $chipH}] \
            -fill [dict get $pal badgeBg] -outline [dict get $pal border] \
            -tags [list qf_prefix $tag]
        $c create text [expr {$cx + 7}] [expr {$y + 4}] -anchor nw \
            -text $lbl -font qf_SmallFont -fill [dict get $pal accent] \
            -tags [list qf_prefix $tag]
        $c bind $tag <ButtonRelease-1> [list ::quickfind::ui::insertPrefix $pfx]
        incr cx [expr {$cw + 6}]
        incr pIdx
    }
    incr y [expr {$chipH + 10}]

    set hist $::quickfind::history
    $c create text 10 [expr {$y + 4}] -anchor nw \
        -text [::quickfind::trOr QuickFindRecentSearches "Recent Searches"] \
        -font qf_SmallBoldFont -fill [dict get $pal secFg] \
        -tags qf_section_history

    if {[llength $hist] > 0} {
        set clrTxt [::quickfind::trOr QuickFindClearHistory "Clear"]
        set clrW [expr {[font measure qf_SmallBoldFont $clrTxt] + 12}]
        set bx2 [expr {$canvasW - 10}]
        set bx1 [expr {$bx2 - $clrW}]
        set bh  [expr {[font metrics qf_SmallBoldFont -linespace] + 4}]
        $c create rectangle $bx1 [expr {$y + 2}] $bx2 [expr {$y + 2 + $bh}] \
            -fill [dict get $pal badgeBg] -outline [dict get $pal border] \
            -tags qf_clear_history
        $c create text [expr {$bx1 + 6}] [expr {$y + 4}] -anchor nw \
            -text $clrTxt -font qf_SmallBoldFont -fill [dict get $pal accent] \
            -tags qf_clear_history
        $c bind qf_clear_history <ButtonRelease-1> { ::quickfind::ui::clearHistoryAction }
    }
    incr y $secH

    if {[llength $hist] == 0} {
        $c create text 14 $y -anchor nw \
            -text [::quickfind::trOr QuickFindNoHistory "No recent searches"] \
            -font qf_SmallFont -fill [dict get $pal muted] \
            -tags qf_history_empty
        incr y [expr {[font metrics qf_SmallFont -linespace] + 10}]
    } else {
        set rowH [expr {[font metrics qf_RegularFont -linespace] + 8}]
        set hIdx 0
        foreach hq $hist {
            set htag "qf_hist_$hIdx"
            $c create rectangle 8 $y [expr {$canvasW - 8}] [expr {$y + $rowH}] \
                -fill [dict get $pal panelBg] -outline "" \
                -tags [list qf_hist $htag]
            set dispH [fitText_ "\u2315  $hq" qf_RegularFont [expr {$canvasW - 28}]]
            $c create text 14 [expr {$y + 4}] -anchor nw \
                -text $dispH -font qf_RegularFont -fill [dict get $pal fg] \
                -tags [list qf_hist $htag]
            $c bind $htag <ButtonRelease-1> [list ::quickfind::ui::applyHistoryQuery $hq]
            incr y [expr {$rowH + 2}]
            incr hIdx
        }
        incr y 6
    }

    return $y
}

proc ::quickfind::ui::renderPanel_ {} {
    variable panel
    variable isOpen
    variable expanded
    variable emptyMode
    variable lastRank
    variable shownItems
    variable itemRects
    variable gridColumns
    variable palette

    if {!$isOpen || ![winfo exists $panel]} {
        return
    }
    ensureFonts_
    if {[dict size $palette] == 0} {
        resolvePalette
    }
    set pal $palette

    lassign [rootDimensions_] rootW rootH
    set targetW [computeTargetWidth_ $rootW]

    set total [expr {[dict exists $lastRank total] ? [dict get $lastRank total] : 0}]
    set nShown [llength $shownItems]
    if {$emptyMode} {
        $panel.top.count configure -text [::quickfind::trOr QuickFindSuggested "Suggested"]
    } elseif {$total == 0} {
        $panel.top.count configure -text [::quickfind::trOr QuickFindNoResults "No matching items"]
    } elseif {$expanded || $nShown == $total} {
        $panel.top.count configure -text [format [::quickfind::trOr QuickFindCountAll "%d results"] $total]
    } else {
        $panel.top.count configure -text [format [::quickfind::trOr QuickFindCountTop "Top %d of %d"] $nShown $total]
    }

    foreach {btn mode} {listBtn list gridBtn grid} {
        set active [expr {$::quickfind::viewMode eq $mode}]
        $panel.top.$btn configure \
            -font [expr {$active ? "qf_SmallBoldFont" : "qf_SmallFont"}] \
            -background [expr {$active ? [dict get $pal pillActBg] : [dict get $pal badgeBg]}] \
            -foreground [expr {$active ? [dict get $pal accent] : [dict get $pal fg]}]
    }

    set hasMore   [expr {[dict exists $lastRank hasMore]   ? [dict get $lastRank hasMore]   : 0}]
    set moreCount [expr {[dict exists $lastRank moreCount] ? [dict get $lastRank moreCount] : 0}]
    pack forget $panel.footer.more
    pack forget $panel.footer.less
    if {!$emptyMode && !$expanded && $hasMore && $moreCount > 0} {
        $panel.footer.more configure -text [format [::quickfind::trOr QuickFindShowMore "Show more (+%d)"] $moreCount]
        pack $panel.footer.more -side right -padx {6 0}
    } elseif {!$emptyMode && $expanded && $total > $::quickfind::compactLimit} {
        pack $panel.footer.less -side right -padx {6 0}
    }

    # A disabled result leaves its reason here.
    $panel.footer.hint configure -text [::quickfind::trOr QuickFindFooterHint \
        "\u2191\u2193 Navigate \u00b7 Enter Open \u00b7 Tab Filter \u00b7 Esc Close"]

    stylePills_
    layoutPills_ $targetW

    set c $panel.body.canvas
    $c delete all
    set itemRects [dict create]

    set vsbReserve 18
    set canvasW [expr {max(160, $targetW - 4 - $vsbReserve)}]

    set regLineH [font metrics qf_RegularFont -linespace]
    set smlLineH [font metrics qf_SmallFont -linespace]
    set itemH    [expr {$regLineH + $smlLineH + 14}]
    set secH     [expr {[font metrics qf_SmallBoldFont -linespace] + 8}]
    set isGrid   [expr {$::quickfind::viewMode eq "grid"}]

    set y 6
    set idx 0

    if {!$emptyMode && $total == 0} {
        $c create text [expr {$canvasW / 2}] 28 -anchor n \
            -text [::quickfind::trOr QuickFindEmptyHint "No matches found. Try another keyword or switch category."] \
            -font qf_RegularFont -fill [dict get $pal muted] \
            -width [expr {$canvasW - 24}] -justify center \
            -tags qf_no_results
        set y 80
    } else {
        set groups [expr {[dict exists $lastRank groups] ? [dict get $lastRank groups] : {}}]
        foreach grp $groups {
            lassign $grp gCat gItems
            if {[llength $gItems] == 0} { continue }

            if {!$emptyMode} {
                $c create text 10 [expr {$y + 3}] -anchor nw \
                    -text [::quickfind::categoryTitle $gCat] \
                    -font qf_SmallBoldFont -fill [dict get $pal secFg] \
                    -tags [list qf_section qf_section_$gCat]
                incr y $secH
            }

            if {$isGrid} {
                set gap 6
                set padX 8
                set colW [expr {max(70, ($canvasW - 2 * $padX - ($gridColumns - 1) * $gap) / $gridColumns)}]
                set col 0
                foreach it $gItems {
                    set x1 [expr {$padX + $col * ($colW + $gap)}]
                    set x2 [expr {$x1 + $colW}]
                    set y1 $y
                    set y2 [expr {$y1 + $itemH}]
                    dict set itemRects $idx [list $x1 $y1 $x2 $y2]
                    drawItemContent_ $c $idx $it $x1 $y1 $x2 $y2 1
                    incr idx
                    incr col
                    if {$col >= $gridColumns} {
                        set col 0
                        incr y [expr {$itemH + 4}]
                    }
                }
                if {$col != 0} {
                    incr y [expr {$itemH + 4}]
                }
            } else {
                foreach it $gItems {
                    set x1 6
                    set x2 [expr {$canvasW - 6}]
                    set y1 $y
                    set y2 [expr {$y1 + $itemH}]
                    dict set itemRects $idx [list $x1 $y1 $x2 $y2]
                    drawItemContent_ $c $idx $it $x1 $y1 $x2 $y2 0
                    incr idx
                    incr y [expr {$itemH + 2}]
                }
            }
            incr y 4
        }
    }

    if {$emptyMode} {
        set y [drawEmptyExtras_ $c $y $canvasW]
    }

    set contentH [expr {$y + 4}]
    placeAndClampPanel_ $contentH $canvasW
    seeSelected_
}

proc ::quickfind::ui::chromeHeight_ {} {
    variable panel
    update idletasks
    set h 4
    foreach sub {search top pills sepTop sepBot footer} {
        if {[winfo exists $panel.$sub] && [winfo manager $panel.$sub] ne ""} {
            incr h [winfo reqheight $panel.$sub]
        }
    }
    return $h
}

proc ::quickfind::ui::placeAndClampPanel_ {{contentH ""} {drawnCanvasW ""}} {
    variable panel
    variable bar
    variable isOpen
    variable expanded
    variable sideMargin
    variable bottomMargin
    variable minExpandedHeight
    variable minCompactHeight

    if {!$isOpen || ![winfo exists $panel]} {
        return
    }

    lassign [rootDimensions_] rootW rootH
    set topOff [topOffset_]
    set panelW [computeTargetWidth_ $rootW]
    set chromeH [chromeHeight_]

    set c $panel.body.canvas
    if {$contentH eq ""} {
        set sr [$c cget -scrollregion]
        set contentH [expr {[llength $sr] == 4 ? [lindex $sr 3] : 160}]
    }

    if {$expanded} {
        set targetH [expr {[winfo screenheight .] / 2}]
        set maxH [expr {max($minExpandedHeight, $rootH - $topOff - $bottomMargin)}]
        if {$topOff + $maxH > $rootH - 4 && $rootH > $topOff + 40} {
            set maxH [expr {$rootH - $topOff - 4}]
        }
        set panelH [expr {min($targetH, $maxH)}]
    } else {
        set availH [expr {max($minCompactHeight, $rootH - $topOff - $bottomMargin)}]
        if {$topOff + $availH > $rootH - 4 && $rootH > $topOff + 40} {
            set availH [expr {$rootH - $topOff - 4}]
        }
        set naturalH [expr {$chromeH + $contentH}]
        set panelH [expr {min($naturalH, $availH)}]
    }

    set viewH [expr {max(40, $panelH - $chromeH)}]
    set needScroll [expr {$contentH > ($viewH + 2)}]

    if {$needScroll} {
        if {[winfo manager $panel.body.vsb] eq ""} {
            pack $panel.body.vsb -side right -fill y -before $c
        }
    } else {
        if {[winfo manager $panel.body.vsb] ne ""} {
            pack forget $panel.body.vsb
        }
        $c yview moveto 0
    }

    set effCanvasW [expr {$drawnCanvasW ne "" ? $drawnCanvasW : max(120, $panelW - ($needScroll ? 20 : 4))}]
    $c configure -scrollregion [list 0 0 $effCanvasW [expr {max($viewH, $contentH)}]]

    set x [expr {($rootW - $panelW) / 2}]
    if {$x < $sideMargin} { set x $sideMargin }
    if {$x + $panelW > $rootW} {
        set x [expr {max(0, $rootW - $panelW)}]
    }

    place $panel -in . -x $x -y $topOff -width $panelW -height $panelH
    raise $panel
}

proc ::quickfind::ui::onRootConfigure {w} {
    variable isOpen
    variable lastRootSize
    if {$w ne "."} {
        return
    }
    set curSize [list [winfo width .] [winfo height .]]
    if {$curSize eq $lastRootSize} {
        return
    }
    set lastRootSize $curSize
    sizeTopBarSpacer_
    if {$isOpen} {
        renderPanel_
    }
}

proc ::quickfind::ui::onGlobalButtonPress {w} {
    variable isOpen
    variable bar
    variable panel
    if {!$isOpen} {
        return
    }
    if {$w eq $panel || [string match "$panel.*" $w]} {
        return
    }
    if {$w eq $bar || [string match "$bar.*" $w]} {
        return
    }
    close 0
}

# Category headers reset the grid column, so an odd-sized category leaves a
# single card on its last row; matching the nearest row's x-center keeps
# Up/Down aligned visually across category boundaries.
proc ::quickfind::ui::gridVerticalTarget_ {key} {
    variable itemRects
    variable selectedIndex
    if {![dict exists $itemRects $selectedIndex]} {
        return $selectedIndex
    }
    lassign [dict get $itemRects $selectedIndex] cx1 cy1 cx2 cy2
    set curMidX [expr {($cx1 + $cx2) / 2.0}]

    set hasRow 0
    set targetY 0.0
    dict for {idx rect} $itemRects {
        lassign $rect x1 y1 x2 y2
        if {$key eq "Down"} {
            if {$y1 > ($cy1 + 1)} {
                if {!$hasRow || $y1 < $targetY} {
                    set targetY $y1
                    set hasRow 1
                }
            }
        } elseif {$key eq "Up"} {
            if {$y1 < ($cy1 - 1)} {
                if {!$hasRow || $y1 > $targetY} {
                    set targetY $y1
                    set hasRow 1
                }
            }
        }
    }
    if {!$hasRow} {
        return $selectedIndex
    }

    set bestIdx $selectedIndex
    set bestDist ""
    dict for {idx rect} $itemRects {
        lassign $rect x1 y1 x2 y2
        if {abs($y1 - $targetY) <= 2} {
            set midX [expr {($x1 + $x2) / 2.0}]
            set dist [expr {abs($midX - $curMidX)}]
            if {$bestDist eq "" || $dist < $bestDist} {
                set bestDist $dist
                set bestIdx $idx
            }
        }
    }
    return $bestIdx
}

proc ::quickfind::ui::stepSelection {key} {
    variable isOpen
    variable shownItems
    variable selectedIndex
    variable gridColumns
    variable itemRects

    if {!$isOpen} {
        openPanel_ 0
    }
    set n [llength $shownItems]
    if {$n <= 0} {
        return -1
    }
    if {$::quickfind::viewMode eq "grid" && $key in {Up Down} && [dict exists $itemRects $selectedIndex]} {
        set next [gridVerticalTarget_ $key]
    } else {
        set cols [expr {$::quickfind::viewMode eq "grid" ? $gridColumns : 1}]
        set next [::quickfind::moveSelection $n $selectedIndex $key $::quickfind::viewMode $cols]
    }
    if {$next != $selectedIndex} {
        set prev $selectedIndex
        set selectedIndex $next
        updateSelectionVisual_ $prev $next
        seeSelected_
    }
    return $selectedIndex
}

proc ::quickfind::ui::updateSelectionVisual_ {prevIdx nextIdx} {
    variable panel
    variable itemRects
    variable palette

    if {![winfo exists $panel.body.canvas]} {
        return
    }
    set c $panel.body.canvas
    set pal $palette
    set isCard [expr {$::quickfind::viewMode eq "grid"}]

    if {$prevIdx >= 0 && [dict exists $itemRects $prevIdx]} {
        set baseFill [expr {$isCard ? [dict get $pal cardBg] : [dict get $pal panelBg]}]
        set baseOut  [expr {$isCard ? [dict get $pal border] : ""}]
        $c itemconfigure qf_bg_$prevIdx -fill $baseFill -outline $baseOut
        $c delete qf_acc_$prevIdx
    }
    if {$nextIdx >= 0 && [dict exists $itemRects $nextIdx]} {
        $c itemconfigure qf_bg_$nextIdx -fill [dict get $pal selBg] -outline [dict get $pal accent]
        lassign [dict get $itemRects $nextIdx] x1 y1 x2 y2
        $c delete qf_acc_$nextIdx
        $c create rectangle $x1 [expr {$y1 + 3}] [expr {$x1 + 3}] [expr {$y2 - 3}] \
            -fill [dict get $pal accent] -outline "" \
            -tags [list qf_item qf_item_$nextIdx qf_acc_$nextIdx]
    }
}

proc ::quickfind::ui::onCanvasMotion {cx cy} {
    variable panel
    variable itemRects
    variable selectedIndex
    variable palette

    set c $panel.body.canvas
    set y [$c canvasy $cy]
    set x [$c canvasx $cx]
    dict for {idx rect} $itemRects {
        lassign $rect x1 y1 x2 y2
        if {$x >= $x1 && $x <= $x2 && $y >= $y1 && $y <= $y2} {
            $c configure -cursor hand2
            return
        }
    }
    $c configure -cursor ""
}

proc ::quickfind::ui::seeSelected_ {} {
    variable panel
    variable selectedIndex
    variable itemRects

    if {$selectedIndex < 0 || ![dict exists $itemRects $selectedIndex]} {
        return
    }
    set c $panel.body.canvas
    if {![winfo exists $c]} {
        return
    }
    set sr [$c cget -scrollregion]
    if {[llength $sr] != 4} {
        return
    }
    set totalH [expr {double([lindex $sr 3])}]
    if {$totalH <= 1.0} {
        return
    }
    lassign [$c yview] topFrac botFrac
    set visTop [expr {$topFrac * $totalH}]
    set visBot [expr {$botFrac * $totalH}]
    set viewH  [expr {$visBot - $visTop}]
    if {$viewH <= 1.0 || $viewH >= $totalH} {
        return
    }

    lassign [dict get $itemRects $selectedIndex] _ y1 _ y2
    if {$y1 < $visTop} {
        set target [expr {max(0.0, ($y1 - 6.0) / $totalH)}]
        $c yview moveto $target
    } elseif {$y2 > $visBot} {
        set target [expr {min(1.0, ($y2 + 6.0 - $viewH) / $totalH)}]
        $c yview moveto $target
    }
}

proc ::quickfind::ui::onWheel {units} {
    variable panel
    if {![winfo exists $panel.body.canvas] || [winfo manager $panel.body.vsb] eq ""} {
        return
    }
    $panel.body.canvas yview scroll [expr {$units * 2}] units
}

proc ::quickfind::ui::activateSelected {} {
    variable selectedIndex
    return [activateIndex $selectedIndex]
}

proc ::quickfind::ui::activateIndex {idx} {
    variable shownItems
    variable queryVar

    if {$idx < 0 || $idx >= [llength $shownItems]} {
        return 0
    }
    set item [lindex $shownItems $idx]
    set disabled [expr {[dict exists $item disabled] ? [dict get $item disabled] : ""}]
    if {$disabled ne ""} {
        variable panel
        if {[winfo exists $panel.footer.hint]} {
            $panel.footer.hint configure -text "[dict get $item title]: $disabled"
        }
        return 0
    }
    set cmd [expr {[dict exists $item command] ? [dict get $item command] : {}}]
    if {[llength $cmd] == 0} {
        return 0
    }

    set q [string trim $queryVar]
    if {$q ne ""} {
        ::quickfind::recordHistory $q
    }
    if {[dict exists $item id]} {
        ::quickfind::recordUse [dict get $item id]
    }

    # Focus goes back first: a command that opens no window would leave it in
    # the search box, and one that does moves it itself.
    close 1
    uplevel #0 $cmd
    return 1
}
