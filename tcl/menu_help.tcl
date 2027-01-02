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
# hovered row and flip to the left when it would leave the screen. A menubar
# entry has no menu geometry of its own (the menubar spans the whole window),
# so its box anchors at the pointer instead. On Aqua the system menu manager
# draws the menu and Tk has no geometry for the posted menu at all, so the box
# anchors at the pointer there too (untested on macOS). When the hovered entry
# opens a submenu and that submenu is posted, the X11 box goes ABOVE the
# submenu instead (below it when there is no room above), because beside the
# parent menu is exactly where the submenu opens. On Windows the menu is a
# native Win32 popup window, which Tk cannot describe; the C++ command
# sc_menuPopupTree returns every visible popup window's screen rectangle and
# parent link (topmost first, so the submenu comes before its parent),
# sc_menuPopupItemRect returns the active row's own rectangle so the vertical
# position keys off the row's top edge rather than the pointer,
# sc_menuWorkArea returns the work area of the monitor holding the menu, and
# the box is placed from those rects. Without them (command absent, no popup
# window) the box falls back to an offset near the pointer.
################################################################################

namespace eval ::menuHelp {
    variable win .__menuHelp__
    # Gap between the menu's edge and the popup.
    variable gap 4
    # Distance from the pointer on Windows.
    variable pointerDx 16
    variable pointerDy 16
    # The menu whose entry help the popup is showing ("" when hidden).
    variable ownerMenu ""
    # On X11 a cascade entry can be selected before its delayed submenu maps:
    # {menu index child} until that child maps or the selection moves.
    variable pendingCascade ""
    # The windowing system whose placement rules apply. Empty means ask
    # [tk windowingsystem]; a harness can set it to exercise another branch.
    variable windingsystem ""
}

# True when m is a toplevel's menubar (the menu set with `$parent configure
# -menu $m`), not a posted dropdown or submenu. A dropdown's parent is a Menu
# widget; a menubar's parent is the toplevel itself (a menubutton also carries
# a -menu option, but its parent is the menubutton, so require the toplevel).
# Menu geometry and item indexes of a menubar describe no popup row, so callers
# use this to avoid asking the native popup lookup (Windows) or reading the
# menubar's own width (X11) for it.
proc ::menuHelp::isMenubar {m} {
    set p [winfo parent $m]
    if {$p eq "" || [winfo class $p] eq "Menu"} { return 0 }
    if {[winfo toplevel $p] ne $p} { return 0 }
    if {[catch {set mb [$p cget -menu]}]} { return 0 }
    return [expr {$mb ne "" && $mb eq $m}]
}

# How deep a menu sits in its cascade chain: the number of consecutive
# Menu-class ancestors (winfo parent while winfo class is Menu). A toplevel's
# menubar is 0, a dropdown is 1, its submenu 2, and so on. Pure, so the harness
# pins it on real menus.
proc ::menuHelp::menuDepth {m} {
    set depth 0
    if {![winfo exists $m]} { return $depth }
    set p [winfo parent $m]
    while {$p ne "" && [winfo exists $p] && [winfo class $p] eq "Menu"} {
        incr depth
        set p [winfo parent $p]
    }
    return $depth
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

    set font [::menuHelp::defaultFont]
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

# The popup follows the user's Small font (Options > Fonts), like the other
# tooltips; Tk's TkTooltipFont is a fixed small system size that
# ignores those settings. Falls back when the Scid fonts do not exist (plain
# harness).
proc ::menuHelp::defaultFont {} {
    foreach f {font_Small TkTooltipFont TkDefaultFont} {
        if {$f in [font names]} { return $f }
    }
    return TkDefaultFont
}

# Follows the tooltip's current colours/font, which the theme sets through
# ::tooltip::tooltip configure. Without the tooltip library (plain harness)
# the default tooltip look is kept.
proc ::menuHelp::applyLook {} {
    variable win
    set bg lightyellow
    set fg black
    set font [::menuHelp::defaultFont]
    if {![catch {::tooltip::tooltip configure} cfg]} {
        foreach {key val} $cfg {
            switch -- $key {
                -background { if {$val ne ""} { set bg $val } }
                -foreground { if {$val ne ""} { set fg $val } }
            }
        }
    }
    $win.f configure -background $bg
    $win.f.label configure -background $bg -foreground $fg -font $font
}

# Hides the popup; the window is kept for the next highlight. With a widget
# argument (the unpost/unmap handler) the request is honoured only when that
# menu is the one whose help is showing: when a submenu unmaps after the
# pointer moved to another row of its parent, the parent row's help stays up.
# Without an argument it always withdraws and forgets the owner.
proc ::menuHelp::hide {{w ""}} {
    variable win
    variable ownerMenu
    if {$w ne ""} {
        set m [::menuHelp::menuPath $w]
        if {$ownerMenu ne "" && $m ne $ownerMenu} { return }
    }
    ::menuHelp::clearPendingCascade
    set ownerMenu ""
    if {![winfo exists $win]} { return }
    catch {wm withdraw $win}
}

# Installs the hover handlers on one menu (and, through translateMenuLabels,
# on every submenu). %W is passed as-is: on Windows a menubar menu can report
# a Tk-internal name like ".#menu.#menu#file", which select() maps back.
set ::menuCancelId 0
proc ::menuHelp::bindMenu {m} {
    bind $m <<MenuSelect>> { ::menuHelp::hide; after cancel $::menuCancelId; set ::menuCancelId [after 1100 ::menuHelp::select %W] }
    bind $m <<MenuUnpost>> { ::menuHelp::hide %W }
    # Tk 8.6 has no <<MenuUnpost>> event; closing a menu unmaps it.
    bind $m <Unmap> { ::menuHelp::hide %W }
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

# Win32 window rectangles exclude their right and bottom edges; the left and
# top edges are inside.
proc ::menuHelp::rectContains {rect px py} {
    lassign $rect left top right bottom
    return [expr {$px >= $left && $px < $right &&
                  $py >= $top && $py < $bottom}]
}

# Keeps the box's top-left corner inside the work area, allowing negative
# desktop coordinates when a monitor sits left of or above the primary one.
proc ::menuHelp::clampXY {x y reqw reqh bounds} {
    lassign $bounds sleft stop sright sbottom
    if {$x + $reqw > $sright} { set x [expr {$sright - $reqw}] }
    if {$x < $sleft} { set x $sleft }
    if {$y + $reqh > $sbottom} { set y [expr {$sbottom - $reqh}] }
    if {$y < $stop} { set y $stop }
    return [list $x $y]
}

# Windows placement: beside the native popup menu described by rect
# ("left top right bottom"), flipping to the menu's left when the right side
# would leave the screen, level with the hovered row (centred on the pointer
# and kept inside the menu's vertical span). An empty rect means no popup rect
# is known: the box anchors near the pointer, offset right and below so it is
# never under the cursor, flipping when it would leave the screen.
# bounds is the work area "{sleft stop sright sbottom}" in signed desktop
# pixels. Pure arithmetic, so the harness can pin it on any platform.
proc ::menuHelp::placeXY {rect px py reqw reqh bounds} {
    variable gap
    variable pointerDx
    variable pointerDy
    lassign $bounds sleft stop sright sbottom
    if {$rect eq ""} {
        set x [expr {$px + $pointerDx}]
        set y [expr {$py + $pointerDy}]
        if {$x + $reqw > $sright} {
            set x [expr {$px - $reqw - 8}]
        }
        if {$y + $reqh > $sbottom} {
            set y [expr {$py - $reqh - 8}]
        }
    } else {
        lassign $rect left top right bottom
        set x [expr {$right + $gap}]
        if {$x + $reqw > $sright} {
            set x [expr {$left - $reqw - $gap}]
        }
        set y [expr {$py - $reqh / 2}]
        if {$y < $top} { set y $top }
        if {$y + $reqh > $bottom} { set y [expr {$bottom - $reqh}] }
        if {$y < $top} { set y $top }
    }
    return [::menuHelp::clampXY $x $y $reqw $reqh $bounds]
}

# Placement for an open submenu: ABOVE the submenu whose rect is subRect
# ("left top right bottom"), left-aligned with it and one gap clear of its top;
# when there is no room above the work area the box flips to just below the
# submenu. Clamped to the work area. Pure arithmetic, so the harness pins it.
proc ::menuHelp::placeAboveSubmenu {subRect reqw reqh bounds} {
    variable gap
    lassign $subRect left top right bottom
    lassign $bounds sleft stop sright sbottom
    set x $left
    if {$x + $reqw > $sright} { set x [expr {$sright - $reqw}] }
    if {$x < $sleft} { set x $sleft }
    set y [expr {$top - $reqh - $gap}]
    if {$y < $stop} {
        set y [expr {$bottom + $gap}]
    }
    return [::menuHelp::clampXY $x $y $reqw $reqh $bounds]
}

# From the list of visible native menu popups (topmost first), the pointer and
# an optional target chain depth, picks the parent popup rect and the submenu
# rect when one is up, and returns {parentRect submenuRect activeRect}. Each
# entry is "{{rect} parentIndex own}", with parentIndex the list index of the
# own popup whose HMENU owns this popup's HMENU (-1 for a root or a foreign
# popup) and own 1 for Scid's own popup, 0 for another application's (a plain
# 4-number rect or a 2-element entry is tolerated as an own root entry, index
# -1). Own popups have a chain depth: 0 for a root (parentIndex -1), else the
# parent's depth + 1; foreign entries have none. When the target depth names
# an own popup, that popup is the parent rect (the active Tk menu's native
# popup, keyboard submenu included) and activeRect is its rect; otherwise the
# pointer rule picks the entry holding the pointer, else the first, and
# activeRect is "". The submenu is the entry whose parentIndex equals the
# parent's list index and whose vertical span holds the pointer row, so a
# child opening to the left or the right is found and the parent's own parent
# (also left-adjacent) is not. Returns {parentRect submenuRect activeRect}; an
# empty submenuRect means no submenu is up and an empty activeRect means the
# parent rect came from the pointer rule, not from the target depth. Pure
# arithmetic, so the harness pins it.
proc ::menuHelp::chooseRects {entries px py {depth ""}} {
    set rects {}
    set parents {}
    set owns {}
    foreach e $entries {
        if {[llength $e] == 4} {
            lappend rects $e
            lappend parents -1
            lappend owns 1
        } else {
            lappend rects [lindex $e 0]
            lappend parents [lindex $e 1]
            if {[llength $e] >= 3} {
                lappend owns [lindex $e 2]
            } else {
                lappend owns 1
            }
        }
    }
    set n [llength $rects]
    set depths {}
    for {set i 0} {$i < $n} {incr i} {
        set d ""
        if {[lindex $owns $i]} {
            set d 0
            set p [lindex $parents $i]
            set steps 0
            while {$p != -1} {
                if {$p < 0 || $p >= $n || $p == $i || $steps > $n ||
                    ![lindex $owns $p]} {
                    set d ""
                    break
                }
                incr d
                set p [lindex $parents $p]
                incr steps
            }
        }
        lappend depths $d
    }
    set parent ""
    set parentIndex -1
    set active ""
    if {[string is integer -strict $depth]} {
        set i 0
        foreach d $depths {
            if {$d ne "" && $d == $depth} {
                set parent [lindex $rects $i]
                set parentIndex $i
                set active $parent
                break
            }
            incr i
        }
    }
    if {$parent eq ""} {
        set i 0
        foreach r $rects {
            if {[::menuHelp::rectContains $r $px $py]} {
                set parent $r
                set parentIndex $i
                break
            }
            incr i
        }
        if {$parent eq "" && $n > 0} {
            set parent [lindex $rects 0]
            set parentIndex 0
        }
    }
    set sub ""
    if {$parent ne ""} {
        set i 0
        foreach r $rects {
            if {$i != $parentIndex && [lindex $parents $i] == $parentIndex} {
                lassign $r left top right bottom
                if {$py >= $top && $py < $bottom} {
                    set sub $r
                    break
                }
            }
            incr i
        }
    }
    return [list $parent $sub $active]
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
# submenu's top edge will be; with no room above the work area it goes to the
# parent's left at the row when that fits, else below the parent when that
# fits, else the clamped fallback, never in the submenu's future area. Any
# other entry stays beside the parent aligned with the highlighted row's top.
# The item rect gives the row's real top edge, so a row places the box
# identically wherever the pointer sits inside it; without it the
# pointer-centred estimate is the fallback.
# bounds is the work area "{sleft stop sright sbottom}" in signed desktop
# pixels. Pure arithmetic, so the harness pins it on any platform.
proc ::menuHelp::placeCascade {type parentRect subRect itemRect px py reqw reqh bounds} {
    variable gap
    lassign $bounds sleft stop sright sbottom
    if {$type ne "cascade"} {
        if {$itemRect eq "" || $parentRect eq ""} {
            return [::menuHelp::placeXY $parentRect $px $py $reqw $reqh $bounds]
        }
        lassign $parentRect left top right bottom
        lassign $itemRect ileft rowTop iright ibottom
        set x [expr {$right + $gap}]
        if {$x + $reqw > $sright} {
            set x [expr {$left - $reqw - $gap}]
        }
        set y $rowTop
        if {$y < $top} { set y $top }
        if {$y + $reqh > $bottom} { set y [expr {$bottom - $reqh}] }
        if {$y < $top} { set y $top }
    } else {
        if {$subRect ne ""} {
            return [::menuHelp::placeAboveSubmenu $subRect $reqw $reqh $bounds]
        }
        if {$parentRect eq ""} {
            return [::menuHelp::placeXY "" $px $py $reqw $reqh $bounds]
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
        if {$x + $reqw > $sright} {
            set x [expr {$left - $reqw - $gap}]
        }
        # Keep the box's bottom one gap above the submenu's future top edge.
        set y [expr {$rowTop - $reqh - $gap}]
        if {$y < $stop} {
            # No room above: take the parent's left at the row only when it
            # fits, else the space below the parent when that fits, else the
            # old fallback (clamped).
            set leftX [expr {$left - $reqw - $gap}]
            if {$leftX >= $sleft} {
                set x $leftX
                set y $rowTop
            } elseif {$bottom + $gap + $reqh <= $sbottom} {
                set x [expr {$right + $gap}]
                if {$x < $sleft} { set x $sleft }
                if {$x + $reqw > $sright} { set x [expr {$sright - $reqw}] }
                set y [expr {$bottom + $gap}]
            } else {
                set x $leftX
                set y $rowTop
            }
        }
    }
    return [::menuHelp::clampXY $x $y $reqw $reqh $bounds]
}

# Remembers an X11 cascade whose submenu is not mapped yet, and asks to be
# called when that submenu maps.
proc ::menuHelp::rememberPendingCascade {m idx child} {
    variable pendingCascade
    ::menuHelp::clearPendingCascade
    set pendingCascade [list $m $idx $child]
    bind $child <Map> { ::menuHelp::cascadeMapped %W }
}

proc ::menuHelp::clearPendingCascade {} {
    variable pendingCascade
    if {$pendingCascade ne ""} {
        set child [lindex $pendingCascade 2]
        catch {bind $child <Map> {}}
    }
    set pendingCascade ""
}

# A remembered submenu mapped: recompute placement only when that cascade
# still owns the displayed help and is still the active entry.
proc ::menuHelp::cascadeMapped {w} {
    variable pendingCascade
    variable ownerMenu
    if {$pendingCascade eq ""} { return }
    lassign $pendingCascade m idx child
    if {$w ne $child} { return }
    ::menuHelp::clearPendingCascade
    if {$ownerMenu eq "" || $ownerMenu ne $m} { return }
    set active ""
    catch { set active [$m index active] }
    if {$active eq "" || $active eq "none" || $active != $idx} { return }
    ::menuHelp::select $m
}

# Handles <<MenuSelect>> on a menu: shows the highlighted entry's help beside
# the menu (above an open submenu), or hides the popup when there is no help or
# no active entry.
proc ::menuHelp::select {w} {
    variable win
    variable gap
    variable pointerDx
    variable pointerDy
    variable ownerMenu
    variable windingsystem

    ::menuHelp::clearPendingCascade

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

    set wsys [tk windowingsystem]
    if {[info exists windingsystem] && $windingsystem ne ""} {
        set wsys $windingsystem
    }
    set isWin [expr {$wsys eq "win32"}]
    set px 0
    set py 0
    set rect ""
    set sub ""
    set itemRect ""
    set bounds ""
    if {$isWin} {
        lassign [winfo pointerxy .] px py
        set tree ""
        catch { set tree [sc_menuPopupTree] }
        set popupRect ""
        if {[llength $tree] > 0} {
            # A posted dropdown (menuDepth 1) owns the native popup at chain
            # depth 0, its submenu (menuDepth 2) the one at depth 1, and so
            # on. A menubar (or a standalone menu at depth 0) keeps the
            # pointer rule: no own popup is targeted by depth.
            set depth [::menuHelp::menuDepth $m]
            if {$depth >= 1} {
                lassign [::menuHelp::chooseRects $tree $px $py \
                             [expr {$depth - 1}]] rect sub popupRect
            } else {
                lassign [::menuHelp::chooseRects $tree $px $py] rect sub
            }
        }
        # The native popup lookup answers for the posted dropdown's item
        # index; a menubar entry's index is not an index into that popup, so
        # leave itemRect unknown and let placeCascade use its pointer estimate.
        # The active menu's popup rect tells C++ which native popup to query.
        if {[string is integer -strict $idx] && ![::menuHelp::isMenubar $m]} {
            set count 0
            catch { set count [expr {[$m index end] + 1}] }
            if {$count > 0} {
                catch { set itemRect [sc_menuPopupItemRect $idx $count $popupRect] }
            }
        }
        # The work area of the monitor holding the menu, or of the monitor
        # holding the pointer when no menu rect is known.
        set anchor $rect
        if {$anchor eq ""} { set anchor $itemRect }
        catch { set bounds [sc_menuWorkArea $anchor] }
    }
    if {[llength $bounds] != 4} {
        set bounds [list 0 0 [winfo screenwidth $m] [winfo screenheight $m]]
    }
    set boundsw [expr {[lindex $bounds 2] - [lindex $bounds 0]}]
    $win.f.label configure -text $msg -wraplength [expr {$boundsw / 2}]
    update idletasks
    set reqw [winfo reqwidth $win]
    set reqh [winfo reqheight $win]

    set type ""
    catch { set type [$m type $idx] }

    if {$isWin} {
        lassign [::menuHelp::placeCascade $type $rect $sub $itemRect $px $py \
                     $reqw $reqh $bounds] x y
    } elseif {$wsys eq "aqua"} {
        # Aqua draws menus with the native NSMenu manager, which does not move
        # or map the Tk menu widget: winfo rootx/rooty $m, winfo width $m and
        # $m yposition describe no on-screen dropdown, and a posted submenu has
        # no Tk geometry either. The pointer is the only reliable anchor (the
        # highlight is driven by hovering its row), so the box goes near it.
        # This path is untested on macOS; the X11 path below is the proven one.
        lassign [winfo pointerxy .] px py
        lassign [::menuHelp::placeXY "" $px $py $reqw $reqh $bounds] x y
    } elseif {[::menuHelp::isMenubar $m]} {
        # A menubar's width is the whole window and yposition is not a row
        # offset, so neither can place the box; anchor at the pointer instead.
        lassign [winfo pointerxy .] px py
        lassign [::menuHelp::placeXY "" $px $py $reqw $reqh $bounds] x y
    } else {
        set screenw [winfo screenwidth $m]
        set screenh [winfo screenheight $m]
        set mx [winfo rootx $m]
        set my [winfo rooty $m]
        set x [expr {$mx + [winfo width $m] + $gap}]
        if {$x + $reqw > $screenw} {
            set x [expr {$mx - $reqw - $gap}]
        }
        set y [expr {$my + [$m yposition $idx]}]
        if {$type eq "cascade"} {
            set child ""
            catch { set child [$m entrycget $idx -menu] }
            if {$child ne "" && [winfo exists $child]} {
                if {[winfo ismapped $child]} {
                    set subRect [list \
                        [winfo rootx $child] [winfo rooty $child] \
                        [expr {[winfo rootx $child] + [winfo width $child]}] \
                        [expr {[winfo rooty $child] + [winfo height $child]}]]
                    lassign [::menuHelp::placeAboveSubmenu $subRect $reqw $reqh \
                                 $bounds] x y
                } else {
                    ::menuHelp::rememberPendingCascade $m $idx $child
                }
            }
        }
    }
    lassign [::menuHelp::clampXY $x $y $reqw $reqh $bounds] x y

    wm geometry $win ${reqw}x${reqh}+$x+$y
    catch {wm attributes $win -topmost 1}
    wm deiconify $win
    raise $win
    set ownerMenu $m
    # Let Tk apply the new geometry now: a menu posted over another one can
    # otherwise deliver a stale Configure before the new position takes effect.
    update idletasks
}

### End of file: menu_help.tcl
