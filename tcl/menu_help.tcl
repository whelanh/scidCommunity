###
### menu_help.tcl: part of scidCommunity.
### Copyright (C) 2026 Hugh Whelan
### SPDX-License-Identifier: GPL-2.0-or-later
###
### Shows the help text of the menu item under the pointer in a small popup
### beside the open menu. The board's info bar is left alone: it keeps showing
### the current move's comment while the user moves across a menu.
###

################################################################################
# One popup window, moved and relabelled as the highlight moves. It is a
# borderless topmost toplevel with the tooltip look, but a window of its own:
# the tooltip library's <<MenuSelect>> handler withdraws its window on every
# selection and waits 500 ms before showing it, and menu help has to follow the
# highlight at once (Tk does not service after timers while a menu item stays
# highlighted on Windows).
#
# On X11 the menu is Tk-drawn and reports its position, width and the row's
# offset (yposition), so the box can sit beside the menu aligned with the
# hovered row and flip to the left when it would leave the screen. When the
# hovered entry opens a submenu and that submenu is posted, the box goes ABOVE
# the submenu instead (below it when there is no room above), because beside
# the parent menu is exactly where the submenu opens. On Windows the menu is a
# native Win32 popup window, which Tk cannot describe; the C++ command
# sc_menuPopupRects returns every visible popup window's screen rectangle
# (topmost first, so the submenu comes before its parent), sc_menuPopupItemRect
# returns the highlighted row's own rectangle so the vertical position keys off
# the row's top edge rather than the pointer, and the box is placed from those
# rects. Without them (command absent, no popup window) the box falls back to
# an offset near the pointer.
################################################################################

namespace eval ::menuHelp {
    variable win .__menuHelp__
    # Gap between the menu's edge and the popup.
    variable gap 4
    # Distance from the pointer on Windows.
    variable pointerDx 16
    variable pointerDy 16
}

# Creates the persistent popup once.
proc ::menuHelp::ensureWindow {} {
    variable win
    if {[winfo exists $win]} { return }

    toplevel $win -class Tooltip -borderwidth 0
    wm overrideredirect $win 1
    catch {wm attributes $win -topmost 1}
    catch {wm attributes $win -type tooltip}
    wm positionfrom $win program
    wm withdraw $win

    set font TkTooltipFont
    if {[catch {font actual $font}]} { set font TkDefaultFont }
    # Same widget layout as the tooltip window (frame + label) so the
    # *Tooltip option database entries and the theme keep it styled alike.
    frame $win.f -highlightthickness 0 -relief solid -borderwidth 1 \
        -background lightyellow
    label $win.f.label -justify left -highlightthickness 0 -relief flat \
        -borderwidth 0 -padx 3p -pady 3p \
        -background lightyellow -foreground black -font $font
    grid $win.f
    grid $win.f.label -sticky w
}

# Follows the tooltip's current colours/font, which the theme sets through
# ::tooltip::tooltip configure. Without the tooltip library (plain harness)
# the default tooltip look is kept.
proc ::menuHelp::applyLook {} {
    variable win
    set bg lightyellow
    set fg black
    set font TkTooltipFont
    if {[catch {font actual $font}]} { set font TkDefaultFont }
    if {![catch {::tooltip::tooltip configure} cfg]} {
        foreach {key val} $cfg {
            switch -- $key {
                -background { if {$val ne ""} { set bg $val } }
                -foreground { if {$val ne ""} { set fg $val } }
                -font       { if {$val ne ""} { set font $val } }
            }
        }
    }
    $win.f configure -background $bg
    $win.f.label configure -background $bg -foreground $fg -font $font
}

# Hides the popup; the window is kept for the next highlight.
proc ::menuHelp::hide {} {
    variable win
    if {![winfo exists $win]} { return }
    catch {wm withdraw $win}
}

# Installs the hover handlers on one menu (and, through translateMenuLabels,
# on every submenu). %W is passed as-is: on Windows a menubar menu can report
# a Tk-internal name like ".#menu.#menu#file", which select() maps back.
proc ::menuHelp::bindMenu {m} {
    bind $m <<MenuSelect>> { ::menuHelp::select %W }
    bind $m <<MenuUnpost>> { ::menuHelp::hide }
    # Tk 8.6 has no <<MenuUnpost>> event; closing a menu unmaps it.
    bind $m <Unmap> { ::menuHelp::hide }
}

# Resolves the menu window path from the name the event reported.
proc ::menuHelp::menuPath {w} {
    if {[winfo exists $w]} { return $w }
    # Tcl/Tk reports strange window names for menus that are a toplevel
    # window main menu, e.g. ".menu.file" as ".#menu.#menu#file" and
    # ".menu.file.utils" as ".#menu.#menu#file.#menu#file#utils".
    # Converting '#' to '.' recovers the real path.
    regsub -all {\#} [winfo name $w] . path
    if {[winfo exists $path]} { return $path }
    return ""
}

# Windows placement: beside the native popup menu described by rect
# ("left top right bottom"), flipping to the menu's left when the right side
# would leave the screen, level with the hovered row (centred on the pointer
# and kept inside the menu's vertical span). An empty rect means no popup rect
# is known: the box anchors near the pointer, offset right and below so it is
# never under the cursor, flipping when it would leave the screen.
# Pure arithmetic, so the harness can pin it on any platform.
proc ::menuHelp::placeXY {rect px py reqw reqh screenw screenh} {
    variable gap
    variable pointerDx
    variable pointerDy
    if {$rect eq ""} {
        set x [expr {$px + $pointerDx}]
        set y [expr {$py + $pointerDy}]
        if {$x + $reqw > $screenw} {
            set x [expr {$px - $reqw - 8}]
        }
        if {$y + $reqh > $screenh} {
            set y [expr {$py - $reqh - 8}]
        }
    } else {
        lassign $rect left top right bottom
        set x [expr {$right + $gap}]
        if {$x + $reqw > $screenw} {
            set x [expr {$left - $reqw - $gap}]
        }
        set y [expr {$py - $reqh / 2}]
        if {$y < $top} { set y $top }
        if {$y + $reqh > $bottom} { set y [expr {$bottom - $reqh}] }
        if {$y < $top} { set y $top }
    }
    if {$x + $reqw > $screenw} { set x [expr {$screenw - $reqw}] }
    if {$x < 0} { set x 0 }
    if {$y + $reqh > $screenh} { set y [expr {$screenh - $reqh}] }
    if {$y < 0} { set y 0 }
    return [list $x $y]
}

# Placement for an open submenu: ABOVE the submenu whose rect is subRect
# ("left top right bottom"), left-aligned with it and one gap clear of its top;
# when there is no room above the screen the box flips to just below the
# submenu. Clamped to the screen. Pure arithmetic, so the harness pins it.
proc ::menuHelp::placeAboveSubmenu {subRect reqw reqh screenw screenh} {
    variable gap
    lassign $subRect left top right bottom
    set x $left
    if {$x + $reqw > $screenw} { set x [expr {$screenw - $reqw}] }
    if {$x < 0} { set x 0 }
    set y [expr {$top - $reqh - $gap}]
    if {$y < 0} {
        set y [expr {$bottom + $gap}]
    }
    if {$y + $reqh > $screenh} { set y [expr {$screenh - $reqh}] }
    if {$y < 0} { set y 0 }
    return [list $x $y]
}

# From the list of visible native menu popup rects (topmost first) and the
# pointer, picks the parent popup rect (the one holding the pointer, else the
# first) and the submenu rect when one is up: the first OTHER rect sitting to
# the right of the parent whose vertical span holds the pointer row. Returns
# {parentRect submenuRect}; an empty submenuRect means no submenu is up. Pure
# arithmetic, so the harness pins it.
proc ::menuHelp::chooseRects {rects px py} {
    set parent ""
    foreach r $rects {
        lassign $r left top right bottom
        if {$px >= $left && $px <= $right && $py >= $top && $py <= $bottom} {
            set parent $r
            break
        }
    }
    if {$parent eq "" && [llength $rects] > 0} {
        set parent [lindex $rects 0]
    }
    set sub ""
    if {$parent ne ""} {
        lassign $parent pleft ptop pright pbottom
        foreach r $rects {
            if {$r eq $parent} { continue }
            lassign $r left top right bottom
            if {$left >= $pright - 4 && $top <= $py && $py <= $bottom} {
                set sub $r
                break
            }
        }
    }
    return [list $parent $sub]
}

# Windows placement for the highlighted entry, given its Tk type ("cascade"
# for an entry that opens a submenu), the native popup rect holding the pointer
# ("" when none is known), the submenu rect when one is already visible ("")
# and the highlighted item's screen rect ("" when unknown).
# A cascade entry whose submenu is posted puts the box above that submenu.
# Windows posts the submenu only after the system hover delay, so on the first
# highlight no submenu rect exists yet: the box goes now into the submenu's
# column (right of the parent, flipping to the parent's left at the screen
# edge) with its bottom one gap above the highlighted row's top, where the
# submenu's top edge will be; with no room above the screen it goes to the
# parent's left at the row, never in the submenu's future area. Any other entry
# stays beside the parent aligned with the highlighted row's top. The item rect
# gives the row's real top edge, so a row places the box identically wherever
# the pointer sits inside it; without it the pointer-centred estimate is the
# fallback.
# Pure arithmetic, so the harness pins it on any platform.
proc ::menuHelp::placeCascade {type parentRect subRect itemRect px py reqw reqh screenw screenh} {
    variable gap
    if {$type ne "cascade"} {
        if {$itemRect eq "" || $parentRect eq ""} {
            return [::menuHelp::placeXY $parentRect $px $py $reqw $reqh $screenw $screenh]
        }
        lassign $parentRect left top right bottom
        lassign $itemRect ileft rowTop iright ibottom
        set x [expr {$right + $gap}]
        if {$x + $reqw > $screenw} {
            set x [expr {$left - $reqw - $gap}]
        }
        set y $rowTop
        if {$y < $top} { set y $top }
        if {$y + $reqh > $bottom} { set y [expr {$bottom - $reqh}] }
        if {$y < $top} { set y $top }
    } else {
        if {$subRect ne ""} {
            return [::menuHelp::placeAboveSubmenu $subRect $reqw $reqh $screenw $screenh]
        }
        if {$parentRect eq ""} {
            return [::menuHelp::placeXY "" $px $py $reqw $reqh $screenw $screenh]
        }
        lassign $parentRect left top right bottom
        if {$itemRect ne ""} {
            lassign $itemRect ileft rowTop iright ibottom
        } else {
            # Fallback: estimate the row top about half a box height above the
            # pointer (same font scale as a menu row).
            set rowTop [expr {$py - $reqh / 2}]
        }
        set x [expr {$right + $gap}]
        if {$x + $reqw > $screenw} {
            set x [expr {$left - $reqw - $gap}]
        }
        # Keep the box's bottom one gap above the submenu's future top edge.
        set y [expr {$rowTop - $reqh - $gap}]
        if {$y < 0} {
            # No room above: put the box to the parent menu's left at the row.
            set x [expr {$left - $reqw - $gap}]
            set y $rowTop
        }
    }
    if {$x + $reqw > $screenw} { set x [expr {$screenw - $reqw}] }
    if {$x < 0} { set x 0 }
    if {$y + $reqh > $screenh} { set y [expr {$screenh - $reqh}] }
    if {$y < 0} { set y 0 }
    return [list $x $y]
}

# Handles <<MenuSelect>> on a menu: shows the highlighted entry's help beside
# the menu (above an open submenu), or hides the popup when there is no help or
# no active entry.
proc ::menuHelp::select {w} {
    variable win
    variable gap
    variable pointerDx
    variable pointerDy

    set m [::menuHelp::menuPath $w]
    if {$m eq ""} {
        ::menuHelp::hide
        return
    }
    set idx ""
    catch { set idx [$m index active] }
    if {$idx eq "" || $idx eq "none"} {
        ::menuHelp::hide
        return
    }

    # The label key stored by translateMenuLabels (before translation).
    set lbl ""
    catch { set lbl $::MenuLabels($m,$idx) }
    if {$lbl eq ""} {
        regsub -all {\#} [winfo name $w] . alt
        catch { set lbl $::MenuLabels($alt,$idx) }
    }
    set msg ""
    if {$lbl ne ""} {
        catch { set msg $::helpMessage($::language,$lbl) }
    }
    if {$msg eq ""} {
        ::menuHelp::hide
        return
    }

    ::menuHelp::ensureWindow
    ::menuHelp::applyLook

    set screenw [winfo screenwidth $m]
    set screenh [winfo screenheight $m]
    $win.f.label configure -text $msg -wraplength [expr {$screenw / 2}]
    update idletasks
    set reqw [winfo reqwidth $win]
    set reqh [winfo reqheight $win]

    if {[tk windowingsystem] eq "win32"} {
        lassign [winfo pointerxy .] px py
        set rects ""
        catch { set rects [sc_menuPopupRects] }
        set rect ""
        set sub ""
        if {[llength $rects] > 0} {
            lassign [::menuHelp::chooseRects $rects $px $py] rect sub
        } else {
            catch { set rect [sc_menuPopupRect] }
        }
        set itemRect ""
        catch { set itemRect [sc_menuPopupItemRect] }
        set type ""
        catch { set type [$m type $idx] }
        lassign [::menuHelp::placeCascade $type $rect $sub $itemRect $px $py \
                     $reqw $reqh $screenw $screenh] x y
    } else {
        set mx [winfo rootx $m]
        set my [winfo rooty $m]
        set x [expr {$mx + [winfo width $m] + $gap}]
        if {$x + $reqw > $screenw} {
            set x [expr {$mx - $reqw - $gap}]
        }
        set y [expr {$my + [$m yposition $idx]}]
        set type ""
        catch { set type [$m type $idx] }
        if {$type eq "cascade"} {
            set sub ""
            catch { set sub [$m entrycget $idx -menu] }
            if {$sub ne "" && [winfo exists $sub] && [winfo ismapped $sub]} {
                set subRect [list \
                    [winfo rootx $sub] [winfo rooty $sub] \
                    [expr {[winfo rootx $sub] + [winfo width $sub]}] \
                    [expr {[winfo rooty $sub] + [winfo height $sub]}]]
                lassign [::menuHelp::placeAboveSubmenu $subRect $reqw $reqh \
                             $screenw $screenh] x y
            }
        }
    }
    if {$x + $reqw > $screenw} { set x [expr {$screenw - $reqw}] }
    if {$x < 0} { set x 0 }
    if {$y + $reqh > $screenh} { set y [expr {$screenh - $reqh}] }
    if {$y < 0} { set y 0 }

    wm geometry $win ${reqw}x${reqh}+$x+$y
    catch {wm attributes $win -topmost 1}
    wm deiconify $win
    raise $win
    # Let Tk apply the new geometry now: a menu posted over another one can
    # otherwise deliver a stale Configure before the new position takes effect.
    update idletasks
}

### End of file: menu_help.tcl
