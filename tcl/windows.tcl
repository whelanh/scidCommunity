###
### windows.tcl: part of Scid.
### Copyright (C) 1999-2003  Shane Hudson.
###


########################################################################
###  Optional windows: all off initially.

set treeWin 0
set pgnWin 0
set filterGraph 0

# Hyprland has a known XWayland bug: toplevels created via the
# frame "-container 1" / toplevel "-use" reparenting trick below
# never receive keyboard focus, even though the same trick works
# fine on KDE, GNOME, Niri, and Windows. HYPRLAND_INSTANCE_SIGNATURE
# is set only by Hyprland, so use it to skip the reparenting trick
# there and fall back to a normal (non-dockable) toplevel instead.
# Trade-off: windows created this way can't be docked/undocked at
# runtime, and won't be remembered by layout save/restore, while
# running under Hyprland.
proc isHyprlandSession {} {
  return [info exists ::env(HYPRLAND_INSTANCE_SIGNATURE)]
}

################################################################################
# Creates a toplevel window depending of the docking option
################################################################################
proc createToplevel { {w} {closeto ""} {forceNative 0} } {
  # Raise window if already exist
  if { [winfo exists $w] } {
    lassign [::win::isDocked $w] docked_nb w
    if {$docked_nb ne ""} {
        $docked_nb select $w
    } else {
        wm deiconify $w
    }
    return "already_exists"
  }

  # TEMP: window-open timing probe (development only; remove before the PR).
  set _timingT0 [clock milliseconds]

  if {[isHyprlandSession] && $forceNative} {
    # Work around a Hyprland XWayland bug: windows built with the
    # container-embed trick below never receive keyboard focus.
    # Trade away docking for a normal, working toplevel.
    toplevel $w
    # TEMP: window-open timing probe (development only; remove before the PR).
    ::win::timingProbeStart $w $_timingT0
    ::win::timingProbeBuilt $w
    return
  }

  set f ".fdock[string range $w 1 end]"
  frame $f  -container 1
  toplevel $w -use [ winfo id $f ]
  # TEMP: window-open timing probe (development only; remove before the PR).
  # The named toplevel is the window the caller builds into and what the log
  # names, so it is the one hooked; the container frame is inside it.
  ::win::timingProbeStart $w $_timingT0

  # Set default width and height values, if they do not exists
  if {![info exists ::winGeometry($f)]} {
    set ::winGeometry($f) ""
  }

  ::win::manageWindow $f ""
  # TEMP: window-open timing probe (development only; remove before the PR).
  ::win::timingProbeBuilt $w
}

################################################################################
# In the case of a window closed without the context menu in docked mode, arrange for the tabs to be cleaned up
# This function is necessary only if does exists a "destroy" command for the win created with createToplevel
################################################################################
proc createToplevelFinalize {w} {
    bind $w <Destroy> "+if {\[string equal $w %W\]} {
      cleanup_todo_remove $w
    }"
}
proc cleanup_todo_remove { w } {
    set dockw ".fdock[string range $w 1 end]"
    set tab [::docking::find_tbn $dockw]
    if {$tab != ""} {
      $tab forget $dockw
      ::docking::_cleanup_tabs $tab
    }
    after idle "if {[winfo exists $dockw]} { destroy $dockw }"
    catch { focus .main }
}

# recordWinSize:
#   Records window width and height, for saving in options file.
#
proc recordWinSize {win} {
  global winWidth winHeight winX winY
  if {![winfo exists $win]} { return }
  set temp [wm geometry $win]

  set suffix ""
  set n [scan $temp "%dx%d+%d+%d" width height x y]
  if {$n == 4} {
    set winWidth${suffix}($win) $width
    set winHeight${suffix}($win) $height
    set winX${suffix}($win) $x
    set winY${suffix}($win) $y
  }
}

proc setWinLocation {win} {
  global winX winY
  set suffix ""
  if {[info exists winX${suffix}($win)]  &&  [info exists winY${suffix}($win)]  && \
        [set winX${suffix}($win)] >= 0  &&  [set winY${suffix}($win)] >= 0} {
    catch [list wm geometry $win "+[set winX${suffix}($win)]+[set winY${suffix}($win)]"]
  } elseif {[isHyprlandSession]} {
    after idle [list centerWindowHyprland $win]
  }
}

# Hyprland (XWayland) does not center floating windows, so they appear at the
# top-left of the screen, often partially off-screen. Center a toplevel over the
# main window once its contents have been laid out. Not over the screen: under
# XWayland that is all the monitors together, so its center can be the edge
# between two of them. The screen is the fallback while the main window is not
# shown. This is only used under Hyprland, so KDE, GNOME, Windows and other
# desktops keep their native window placement.
#
# placedOver is for the second look this proc schedules: at startup the
# compositor may still move or tile the main window after a dialog was placed.
# size, as {width height}, is for a caller that sizes the window itself; by
# default it is the size the contents ask for.
proc centerWindowHyprland {w {placedOver ""} {size ""}} {
  if {![winfo exists $w]} { return }
  update idletasks
  set sw [winfo screenwidth $w]
  set sh [winfo screenheight $w]
  set over [list 0 0 $sw $sh]
  if {$w ne "." && [winfo ismapped .]} {
    set over [list [winfo rootx .] [winfo rooty .] [winfo width .] [winfo height .]]
  }
  if {$placedOver eq ""} {
    after 500 [list centerWindowHyprland $w $over $size]
  } elseif {$over eq $placedOver} {
    return
  }
  lassign $over ox oy ow oh
  if {$size eq ""} { set size [list [winfo reqwidth $w] [winfo reqheight $w]] }
  lassign $size ww wh
  set x [expr {$ox + ($ow - $ww) / 2}]
  set y [expr {$oy + ($oh - $wh) / 2}]
  # The update notice opens a few seconds after the startup tip, which stays on
  # top: put it below the tip, or above it if there is no room, not under it.
  if {$w eq ".updateDlg" && [winfo exists .tipsWin] && [winfo ismapped .tipsWin]} {
    set gap 12
    set x [expr {[winfo rootx .tipsWin] + ([winfo width .tipsWin] - $ww) / 2}]
    set y [expr {[winfo rooty .tipsWin] + [winfo height .tipsWin] + $gap}]
    if {$y + $wh > $sh} { set y [expr {[winfo rooty .tipsWin] - $wh - $gap}] }
  }
  # Not above the main window, where a desktop bar may be, unless the dialog
  # would otherwise run past the bottom of the screen.
  set top [expr {max(0, min($oy, $sh - $wh))}]
  set x [expr {max(0, min($x, $sw - $ww))}]
  set y [expr {max($top, min($y, $sh - $wh))}]
  catch { wm geometry $w +$x+$y }
}

# Places a dialog with ::tk::PlaceWindow, which takes the same arguments. Under
# Hyprland it goes over the main window whatever they ask for: the pointer may
# be against a screen edge, where a desktop bar covers the title bar, and the
# screen's center may be between two monitors. Only for dialogs, not for popups
# that belong at the pointer.
proc placeDialog {w args} {
  if {![isHyprlandSession]} {
    ::tk::PlaceWindow $w {*}$args
    return
  }
  # PlaceWindow still shows the window, so a grab right after works as before.
  ::tk::PlaceWindow $w widget .
  centerWindowHyprland $w
}

proc setWinSize {win} {
  global winWidth winHeight
  set suffix ""
  if {[info exists winWidth${suffix}($win)]  &&  [info exists winHeight${suffix}($win)]  &&  \
        [set winWidth${suffix}($win) ] > 0  &&  [set winHeight${suffix}($win) ] > 0 } {
    catch [list wm geometry $win "[set winWidth${suffix}($win) ]x[set winHeight${suffix}($win) ]"]
  }
}

###
### End of file: windows.tcl
###
