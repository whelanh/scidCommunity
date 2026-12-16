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

bool rectContains(const RECT &rect, const POINT &point) {
  return point.x >= rect.left && point.x <= rect.right &&
         point.y >= rect.top && point.y <= rect.bottom;
}

struct PopupWindow {
  HWND hwnd;
  RECT rect;
};

struct PopupWindowList {
  std::vector<PopupWindow> windows;
};

BOOL CALLBACK collectMenuPopupWindows(HWND hwnd, LPARAM param) {
  PopupWindowList *list = reinterpret_cast<PopupWindowList *>(param);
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
  PopupWindow window;
  window.hwnd = hwnd;
  window.rect = rect;
  list->windows.push_back(window);
  return TRUE;
}

// Every visible menu popup window in EnumWindows order (topmost first), with
// its handle so the menu items inside it can be queried.
std::vector<PopupWindow> visibleMenuPopupWindows() {
  PopupWindowList list;
  EnumWindows(collectMenuPopupWindows, reinterpret_cast<LPARAM>(&list));
  return list.windows;
}

// Finds the item rectangle of hmenu that contains the pointer, using owner as
// the window passed to GetMenuItemRect.
bool findItemRectContaining(HWND owner, HMENU hmenu, const POINT &pointer,
                            RECT *out) {
  const int count = GetMenuItemCount(hmenu);
  if (count <= 0) {
    return false;
  }
  RECT rect;
  for (int i = 0; i < count; ++i) {
    if (GetMenuItemRect(owner, hmenu, i, &rect) && rectContains(rect, pointer)) {
      *out = rect;
      return true;
    }
  }
  return false;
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

#ifndef MN_GETHMENU
#define MN_GETHMENU 0x01E1
#endif

std::string menuPopupItemRect() {
  POINT pointer = {0, 0};
  if (!GetCursorPos(&pointer)) {
    return std::string();
  }
  const std::vector<PopupWindow> windows = visibleMenuPopupWindows();
  HWND chosen = nullptr;
  for (const PopupWindow &window : windows) {
    if (rectContains(window.rect, pointer)) {
      chosen = window.hwnd;
      break;
    }
  }
  if (chosen == nullptr) {
    return std::string();
  }
  HMENU hmenu = reinterpret_cast<HMENU>(
      static_cast<INT_PTR>(SendMessageW(chosen, MN_GETHMENU, 0, 0)));
  if (hmenu == nullptr) {
    return std::string();
  }
  RECT item;
  if (findItemRectContaining(chosen, hmenu, pointer, &item) ||
      findItemRectContaining(nullptr, hmenu, pointer, &item)) {
    return rectString(item);
  }
  return std::string();
}

#endif  // _WIN32
