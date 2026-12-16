/*
* This file is part of Scid (Shane's Chess Information Database).
*
* Scid is free software: you can redistribute it and/or modify
* it under the terms of the GNU General Public License as published by
* the Free Software Foundation; either version 3 of the License, or
* (at your option) any later version.
*
* Scid is distributed in the hope that it will be useful,
* but WITHOUT ANY WARRANTY; without even the implied warranty of
* MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
* GNU General Public License for more details.
*
* You should have received a copy of the GNU General Public License
* along with Scid. If not, see <http://www.gnu.org/licenses/>.
*/

#ifndef SCID_MENU_POPUP_H
#define SCID_MENU_POPUP_H

#include <string>

/**
 * menuPopupRects() - the screen rectangles of every open native menu popup.
 *
 * On Windows each visible menu dropdown is a Win32 popup menu window of class
 * "#32768"; an open submenu is a second such window and, being above its
 * parent, comes first. Tk's own TkMenu window is hidden, so Tk cannot describe
 * them. Returns a Tcl list of "{left top right bottom}" (screen pixels) in
 * EnumWindows order (topmost first); "" when no popup menu is open (the menu
 * just closed). On other platforms it always returns "".
 */
std::string menuPopupRects();

/**
 * menuPopupRect() - the screen rectangle of the open native menu popup window.
 *
 * Returns "left top right bottom" (screen pixels) of the topmost visible popup
 * window that holds the mouse pointer, or the topmost visible one when none
 * does; "" when no popup menu is open (the menu just closed). On other
 * platforms it always returns "".
 */
std::string menuPopupRect();

/**
 * menuPopupItemRect() - the screen rectangle of the highlighted menu item.
 *
 * Returns "left top right bottom" (screen pixels) of the menu item under the
 * mouse pointer in the topmost visible popup window that holds the pointer;
 * "" when no popup menu holds the pointer or no item rectangle contains it
 * (the menu just closed). On other platforms it always returns "".
 */
std::string menuPopupItemRect();

#endif
