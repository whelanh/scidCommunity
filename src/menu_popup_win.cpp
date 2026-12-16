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

#if defined(_WIN32)

// NOMINMAX and ERROR: windows.h defines both, and they break std::min/max and
// the error codes of error.h for the rest of any translation unit that sees it
// (the same pair src/httppost_win.cpp guards against).
#define NOMINMAX
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#undef NOMINMAX
#undef ERROR

#include <cwchar>

namespace {

struct PopupSearch {
  POINT pointer = {0, 0};
  bool hasPointerInside = false;
  bool hasFallback = false;
  RECT pointerRect = {0, 0, 0, 0};
  RECT fallbackRect = {0, 0, 0, 0};
};

BOOL CALLBACK findMenuPopup(HWND hwnd, LPARAM param) {
  PopupSearch *search = reinterpret_cast<PopupSearch *>(param);
  if (!IsWindowVisible(hwnd)) {
    return TRUE;
  }
  wchar_t className[64];
  const int len = GetClassNameW(hwnd, className, 64);
  if (len <= 0 || std::wcscmp(className, L"#32768") != 0) {
    return TRUE;
  }
  RECT rect;
  if (!GetWindowRect(hwnd, &rect)) {
    return TRUE;
  }
  if (!search->hasFallback) {
    search->fallbackRect = rect;
    search->hasFallback = true;
  }
  if (search->pointer.x >= rect.left && search->pointer.x <= rect.right &&
      search->pointer.y >= rect.top && search->pointer.y <= rect.bottom) {
    search->pointerRect = rect;
    search->hasPointerInside = true;
    return FALSE;  // the first popup holding the pointer in Z order is the top
  }
  return TRUE;
}

}  // namespace

std::string menuPopupRect() {
  PopupSearch search;
  if (!GetCursorPos(&search.pointer)) {
    search.pointer.x = 0;
    search.pointer.y = 0;
  }
  // EnumWindows walks top-level windows from topmost to bottommost, so the
  // first popup holding the pointer is the one on top: an open submenu wins
  // over the menu it came from.
  EnumWindows(findMenuPopup, reinterpret_cast<LPARAM>(&search));
  RECT rect;
  if (search.hasPointerInside) {
    rect = search.pointerRect;
  } else if (search.hasFallback) {
    rect = search.fallbackRect;
  } else {
    return std::string();
  }
  return std::to_string(rect.left) + " " + std::to_string(rect.top) + " " +
         std::to_string(rect.right) + " " + std::to_string(rect.bottom);
}

#endif  // _WIN32
