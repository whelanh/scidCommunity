/*
* This file is part of Scid (Shane's Chess Information Database).
*
* Scid is free software: you can redistribute it and/or modify
* it under the terms of the GNU General Public License as published by
* the Free Software Foundation.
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
 * menuPopupRect() - the screen rectangle of the open native menu popup window.
 *
 * On Windows the visible menu dropdown is a Win32 popup menu window of class
 * "#32768"; Tk's own TkMenu window is a hidden window that only carries the
 * <<MenuSelect>> event, so winfo rootx/width and $menu yposition do not
 * describe it. Returns "left top right bottom" (screen pixels) of the visible
 * popup window that holds the mouse pointer, or the topmost visible one when
 * none does; "" when no popup menu is open (the menu just closed). On other
 * platforms it always returns "".
 */
std::string menuPopupRect();

#endif
