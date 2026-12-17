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

#include <cstdio>
#include <cwchar>
#include <vector>

#ifndef MN_GETHMENU
#define MN_GETHMENU 0x01E1
#endif

namespace {

std::string rectString(const RECT &rect) {
  return std::to_string(rect.left) + " " + std::to_string(rect.top) + " " +
         std::to_string(rect.right) + " " + std::to_string(rect.bottom);
}

// Win32 window rectangles have exclusive right and bottom edges.
bool rectContains(const RECT &rect, const POINT &point) {
  return point.x >= rect.left && point.x < rect.right &&
         point.y >= rect.top && point.y < rect.bottom;
}

// Parses "left top right bottom" (signed desktop pixels) into rect.
bool parseRect(const std::string &text, RECT &rect) {
  int left = 0;
  int top = 0;
  int right = 0;
  int bottom = 0;
  if (std::sscanf(text.c_str(), "%d %d %d %d", &left, &top, &right, &bottom) !=
      4) {
    return false;
  }
  rect.left = left;
  rect.top = top;
  rect.right = right;
  rect.bottom = bottom;
  return true;
}

bool sameRect(const RECT &a, const RECT &b) {
  return a.left == b.left && a.top == b.top && a.right == b.right &&
         a.bottom == b.bottom;
}

struct PopupWindow {
  HWND hwnd;
  RECT rect;
  HMENU hmenu;
  bool own;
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
  // EnumWindows sees every process's menu popups. A synchronous SendMessageW
  // to a foreign popup would block Scid's UI thread if that application stops
  // pumping messages, so only our own popups get the MN_GETHMENU request; a
  // foreign one keeps its rectangle with no HMENU.
  DWORD pid = 0;
  GetWindowThreadProcessId(hwnd, &pid);
  PopupWindow window;
  window.hwnd = hwnd;
  window.rect = rect;
  window.own = (pid == GetCurrentProcessId());
  window.hmenu = nullptr;
  if (window.own) {
    window.hmenu = reinterpret_cast<HMENU>(
        static_cast<INT_PTR>(SendMessageW(hwnd, MN_GETHMENU, 0, 0)));
  }
  list->windows.push_back(window);
  return TRUE;
}

// Every visible menu popup window in EnumWindows order (topmost first), with
// its rectangle and (for Scid's own popups) HMENU so the menu items and
// parent/child links can be queried.
std::vector<PopupWindow> visibleMenuPopupWindows() {
  PopupWindowList list;
  EnumWindows(collectMenuPopupWindows, reinterpret_cast<LPARAM>(&list));
  return list.windows;
}

// The index of the popup whose HMENU carries child's HMENU as a direct
// submenu, or -1 when there is none (root menu, or an unreadable HMENU).
int findParentIndex(const std::vector<PopupWindow> &windows, size_t child) {
  const HMENU childMenu = windows[child].hmenu;
  if (childMenu == nullptr) {
    return -1;
  }
  for (size_t parent = 0; parent < windows.size(); ++parent) {
    if (parent == child) {
      continue;
    }
    const HMENU parentMenu = windows[parent].hmenu;
    if (parentMenu == nullptr) {
      continue;
    }
    const int count = GetMenuItemCount(parentMenu);
    for (int i = 0; i < count; ++i) {
      if (GetSubMenu(parentMenu, i) == childMenu) {
        return static_cast<int>(parent);
      }
    }
  }
  return -1;
}

}  // namespace

std::string menuPopupTree() {
  const std::vector<PopupWindow> windows = visibleMenuPopupWindows();
  std::string out;
  for (size_t i = 0; i < windows.size(); ++i) {
    const std::string entry = "{" + rectString(windows[i].rect) + "} " +
                              std::to_string(findParentIndex(windows, i)) +
                              " " + (windows[i].own ? "1" : "0");
    if (!out.empty()) {
      out += " ";
    }
    out += "{" + entry + "}";
  }
  return out;
}

std::string menuPopupItemRect(int idx, int count, const std::string &popupRect) {
  if (idx < 0 || count <= 0) {
    return std::string();
  }
  const std::vector<PopupWindow> windows = visibleMenuPopupWindows();
  if (windows.empty()) {
    return std::string();
  }
  // The active Tk menu names its native popup by its exact rectangle (the
  // keyboard can highlight a submenu while the pointer stays on its parent).
  // Fall back to the popup holding the pointer, else the topmost visible one,
  // only when the rectangle is missing or matches no own popup.
  size_t chosen = windows.size();
  RECT wanted;
  if (parseRect(popupRect, wanted)) {
    for (size_t i = 0; i < windows.size(); ++i) {
      if (windows[i].own && sameRect(windows[i].rect, wanted)) {
        chosen = i;
        break;
      }
    }
  }
  if (chosen == windows.size()) {
    chosen = 0;
    POINT pointer = {0, 0};
    if (GetCursorPos(&pointer)) {
      for (size_t i = 0; i < windows.size(); ++i) {
        if (rectContains(windows[i].rect, pointer)) {
          chosen = i;
          break;
        }
      }
    }
  }
  const HWND hwnd = windows[chosen].hwnd;
  const HMENU hmenu = windows[chosen].hmenu;
  if (hmenu == nullptr) {
    return std::string();
  }
  const int items = GetMenuItemCount(hmenu);
  int pos = -1;
  if (items == count) {
    pos = idx;
  } else if (items == count - 1 && idx > 0) {
    pos = idx - 1;
  } else {
    return std::string();
  }
  if (pos < 0 || pos >= items) {
    return std::string();
  }
  RECT rect;
  if (!GetMenuItemRect(hwnd, hmenu, pos, &rect)) {
    return std::string();
  }
  return rectString(rect);
}

std::string menuWorkArea(const std::string &rect) {
  HMONITOR monitor = nullptr;
  if (rect.empty()) {
    POINT pointer = {0, 0};
    if (!GetCursorPos(&pointer)) {
      return std::string();
    }
    monitor = MonitorFromPoint(pointer, MONITOR_DEFAULTTONEAREST);
  } else {
    RECT menuRect;
    if (!parseRect(rect, menuRect)) {
      return std::string();
    }
    monitor = MonitorFromRect(&menuRect, MONITOR_DEFAULTTONEAREST);
  }
  if (monitor == nullptr) {
    return std::string();
  }
  MONITORINFO info;
  info.cbSize = sizeof(info);
  if (!GetMonitorInfoW(monitor, &info)) {
    return std::string();
  }
  return rectString(info.rcWork);
}

#endif  // _WIN32
