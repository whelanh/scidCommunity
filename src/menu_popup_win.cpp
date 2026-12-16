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
#include <vector>

namespace {

struct PopupList {
  std::vector<RECT> rects;
};

BOOL CALLBACK collectMenuPopups(HWND hwnd, LPARAM param) {
  PopupList *list = reinterpret_cast<PopupList *>(param);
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
  list->rects.push_back(rect);
  return TRUE;
}

// Every visible menu popup window in EnumWindows order: topmost first, so an
// open submenu comes before the menu it came from.
std::vector<RECT> visibleMenuPopups() {
  PopupList list;
  EnumWindows(collectMenuPopups, reinterpret_cast<LPARAM>(&list));
  return list.rects;
}

std::string rectString(const RECT &rect) {
  return std::to_string(rect.left) + " " + std::to_string(rect.top) + " " +
         std::to_string(rect.right) + " " + std::to_string(rect.bottom);
}

}  // namespace

std::string menuPopupRects() {
  const std::vector<RECT> rects = visibleMenuPopups();
  std::string out;
  for (const RECT &rect : rects) {
    if (!out.empty()) {
      out += " ";
    }
    out += "{" + rectString(rect) + "}";
  }
  return out;
}

std::string menuPopupRect() {
  POINT pointer = {0, 0};
  if (!GetCursorPos(&pointer)) {
    pointer.x = 0;
    pointer.y = 0;
  }
  const std::vector<RECT> rects = visibleMenuPopups();
  if (rects.empty()) {
    return std::string();
  }
  // The first popup holding the pointer in EnumWindows order is the one on
  // top; when none holds it, the topmost visible one is used.
  const RECT *chosen = &rects.front();
  for (const RECT &rect : rects) {
    if (pointer.x >= rect.left && pointer.x <= rect.right &&
        pointer.y >= rect.top && pointer.y <= rect.bottom) {
      chosen = &rect;
      break;
    }
  }
  return rectString(*chosen);
}

#endif  // _WIN32
