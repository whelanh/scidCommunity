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

#include "cloudfetch.h"

#if defined(_WIN32)

// NOMINMAX and ERROR: windows.h defines both, and they break std::min/max and
// the error codes of error.h for the rest of any translation unit that sees it
// (the same pair src/sc_info.cpp guards against).
#define NOMINMAX
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <winhttp.h>
#undef NOMINMAX
#undef ERROR

#include <cstdlib>

/**
 * Parses "<scheme>://host[:port]/path?query" and fetches it with WinHTTP, which
 * is part of Windows: no process is started, so no console window can flash
 * over the board, and the TLS is the platform's own.
 */
std::string cloudEvalFetchPlatform(const std::string &url) {
  bool secure = true;
  std::string rest;
  if (url.rfind("https://", 0) == 0) {
    secure = true;
    rest = url.substr(8);
  } else if (url.rfind("http://", 0) == 0) {
    secure = false;
    rest = url.substr(7);
  } else {
    return std::string();  // file:// and the like: nothing to fetch
  }

  std::string host = rest;
  std::string path = "/";
  const auto slash = rest.find('/');
  if (slash != std::string::npos) {
    host = rest.substr(0, slash);
    path = rest.substr(slash);
  }
  INTERNET_PORT port =
      secure ? INTERNET_DEFAULT_HTTPS_PORT : INTERNET_DEFAULT_HTTP_PORT;
  const auto colon = host.rfind(':');
  if (colon != std::string::npos) {
    port = static_cast<INTERNET_PORT>(std::atoi(host.c_str() + colon + 1));
    host = host.substr(0, colon);
  }
  const std::wstring whost(host.begin(), host.end());
  const std::wstring wpath(path.begin(), path.end());

  std::string body;
  HINTERNET session = WinHttpOpen(
      L"scidCommunity", WINHTTP_ACCESS_TYPE_DEFAULT_PROXY,
      WINHTTP_NO_PROXY_NAME, WINHTTP_NO_PROXY_BYPASS, 0);
  if (session == nullptr) {
    return body;
  }
  WinHttpSetTimeouts(session, 5000, 5000, 5000, 10000);
  HINTERNET connect = WinHttpConnect(session, whost.c_str(), port, 0);
  if (connect != nullptr) {
    HINTERNET request = WinHttpOpenRequest(
        connect, L"GET", wpath.c_str(), nullptr, WINHTTP_NO_REFERER,
        WINHTTP_DEFAULT_ACCEPT_TYPES, secure ? WINHTTP_FLAG_SECURE : 0);
    if (request != nullptr) {
      if (WinHttpSendRequest(request, L"Accept: */*\r\n", static_cast<DWORD>(-1),
                             WINHTTP_NO_REQUEST_DATA, 0, 0, 0) &&
          WinHttpReceiveResponse(request, nullptr)) {
        DWORD status = 0;
        DWORD size = sizeof status;
        WinHttpQueryHeaders(request,
                            WINHTTP_QUERY_STATUS_CODE |
                                WINHTTP_QUERY_FLAG_NUMBER,
                            WINHTTP_HEADER_NAME_BY_INDEX, &status, &size,
                            WINHTTP_NO_HEADER_INDEX);
        // 200 is an answer and 404 is "Lichess holds nothing for this FEN":
        // both carry the body the caller parses.
        if (status == 200 || status == 404) {
          bool failed = false;
          for (;;) {
            DWORD available = 0;
            if (!WinHttpQueryDataAvailable(request, &available)) {
              failed = true;
              break;
            }
            if (available == 0) {
              break;  // end of the body
            }
            std::string chunk(available, '\0');
            DWORD received = 0;
            if (!WinHttpReadData(request, &chunk[0], available, &received)) {
              failed = true;
              break;
            }
            if (received == 0) {
              break;
            }
            body.append(chunk.data(), received);
          }
          if (failed) {
            body.clear();  // never parse a half-received document
          }
        }
      }
      WinHttpCloseHandle(request);
    }
    WinHttpCloseHandle(connect);
  }
  WinHttpCloseHandle(session);
  return body;
}

#endif  // _WIN32
