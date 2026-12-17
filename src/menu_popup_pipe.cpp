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

#include "menu_popup.h"

#if !defined(_WIN32)

// Only Windows draws menus as native popup windows; everywhere else the menu
// is Tk-drawn and reports its own geometry through winfo and yposition.
std::string menuPopupTree() { return std::string(); }
std::string menuPopupItemRect(int, int, const std::string &) { return std::string(); }
std::string menuWorkArea(const std::string &) { return std::string(); }

#endif  // !_WIN32
