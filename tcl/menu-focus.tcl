###
### menu-focus.tcl: part of scidCommunity.
### Copyright (C) 2026 Hugh Whelan
### SPDX-License-Identifier: GPL-2.0-or-later
###
### Closes an open Tk menu when the user switches to another program on X11.
### Windows and macOS draw the menus themselves and close them; there this file
### installs nothing.
###

################################################################################
# On X11 Tk draws its menus and holds a global grab while one is open, relying
# on it to see the click or key that closes the menu. On a Wayland desktop the
# program runs under XWayland and the compositor does not go through that grab:
# Alt+Tab, a dock or a workspace switch leaves the menu open, on top of the
# other program (issue #798).
#
# A <FocusOut> binding is not enough to tell. Some compositors (Hyprland) give
# the focus to the menu's own window when it opens, so the main window loses it
# every time. What matters is that no window of the program has the focus, for
# more than the moment it takes to move from one window to the next.
#
# A menu is only closed if the program had the focus at some time while that
# menu was open. Under a window manager that takes the focus away as a side
# effect of opening a menu, the menus thus stay as Tk leaves them, rather than
# closing as soon as they open.
################################################################################

namespace eval ::menuFocus {
  variable intervalMs 100
  # Consecutive checks without the focus that close the menu.
  variable missesToClose 2
  # The pending check of each open menu.
  variable timer

  proc install {} {
    if {[tk windowingsystem] ne "x11"} { return }
    bind Menu <Map> +[list ::menuFocus::onMap %W]
  }

  proc onMap {w} {
    # Menubars and torn-off menus are meant to stay when the focus leaves.
    if {[catch {$w cget -type} type] || $type ne "normal"} { return }
    schedule $w 0 0
  }

  proc schedule {w hadFocus misses} {
    variable timer
    variable intervalMs
    if {[info exists timer($w)]} { after cancel $timer($w) }
    set timer($w) [after $intervalMs [list ::menuFocus::check $w $hadFocus $misses]]
  }

  proc check {w hadFocus misses} {
    variable timer
    variable missesToClose
    unset -nocomplain timer($w)
    if {![winfo exists $w] || ![winfo ismapped $w]} { return }
    if {[programHasFocus]} {
      set hadFocus 1
      set misses 0
    } elseif {$hadFocus && [incr misses] >= $missesToClose} {
      closeMenus $w
      return
    }
    schedule $w $hadFocus $misses
  }

  # sc_x11HasFocus asks the X server: while a context menu or a menubutton's
  # menu is open, "focus" goes on naming that menu after the focus has left.
  # Without the command (a harness run by a plain wish) "focus" has to do; it
  # fails when the focus is in a window Tk does not know by name, which is still
  # a window of this program.
  proc programHasFocus {} {
    if {[llength [info commands ::sc_x11HasFocus]]} { return [::sc_x11HasFocus] }
    return [expr {[catch {focus} f] || $f ne ""}]
  }

  # Closes the open menus the way Tk does for a click outside them. However a
  # menu was opened, the grab is on the menu at its root: the menubar, the
  # context menu or the menubutton.
  proc closeMenus {w} {
    set root [grab current $w]
    if {$root eq "" || [winfo class $root] ni {Menu Menubutton}} { return }
    if {[winfo class $root] eq "Menu"} {
      catch { $root postcascade none }
      catch { $root activate none }
    }
    catch { ::tk::MenuUnpost $root }
    # MenuUnpost keeps the grab of a menubar opened from the keyboard.
    catch { grab release $root }
  }
}

::menuFocus::install

###
### End of file: menu-focus.tcl
###
