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
 * menuPopupTree() - the visible native menu popup windows and their parents.
 *
 * On Windows each visible menu dropdown is a Win32 popup menu window of class
 * "#32768"; an open submenu is a second such window and, being above its
 * parent, comes first. Tk's own TkMenu window is hidden, so Tk cannot describe
 * them. Returns a Tcl list of entries
 * "{{left top right bottom} parentIndex own}", one per visible popup in
 * EnumWindows order (topmost first), with screen pixels in the rectangle. own
 * is 1 when the window belongs to this process and 0 for another application's
 * popup (whose HMENU is never queried, so its parentIndex is -1). parentIndex
 * is the index in that list of the own popup whose HMENU has this popup's
 * HMENU as a direct submenu (GetSubMenu), or -1 when none does (a root menu, a
 * foreign popup, or an HMENU that could not be read). Returns "" when no popup
 * menu is open (the menu just closed). On other platforms it always returns
 * "".
 */
std::string menuPopupTree();

/**
 * menuPopupItemRect(idx, count, popupRect) - the screen rectangle of the active
 * item.
 *
 * idx is the active Tk entry index and count the Tk entry count (end + 1).
 * popupRect is the active Tk menu's native popup rectangle "left top right
 * bottom" (or "" when unknown): the visible own popup whose window rect
 * matches it exactly is used, so a submenu highlighted from the keyboard is
 * queried even while the pointer stays over its parent. When popupRect is
 * empty or matches no own popup, the visible popup window that holds the mouse
 * pointer is used, or the topmost visible one when none does. The Tk index is
 * reconciled against the native HMENU item count (equal: pos = idx; one less
 * and idx > 0: pos = idx - 1; anything else: no match) and GetMenuItemRect is
 * asked for that position. Returns "left top right bottom" (screen pixels), or
 * "" when no popup menu is visible, the HMENU cannot be read, the counts
 * disagree, or the item has no rectangle (the caller then falls back to its
 * pointer estimate). On other platforms it always returns "".
 */
std::string menuPopupItemRect(int idx, int count, const std::string &popupRect);

/**
 * menuWorkArea(rect) - the work area of the monitor holding rect.
 *
 * rect is a native popup rectangle "left top right bottom" in signed desktop
 * pixels, or "" when no menu rectangle is known (the monitor holding the mouse
 * pointer is used then). Returns the work area as "left top right bottom" in
 * signed desktop pixels (MonitorFromRect/MonitorFromPoint with
 * MONITOR_DEFAULTTONEAREST and GetMonitorInfoW), or "" on failure or when rect
 * cannot be parsed. On other platforms it always returns "".
 */
std::string menuWorkArea(const std::string &rect);

#endif
