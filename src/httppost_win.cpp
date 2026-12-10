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

#include "httppost.h"

#if defined(_WIN32)

// NOMINMAX and ERROR: windows.h defines both, and they break std::min/max and
// the error codes of error.h for the rest of any translation unit that sees it
// (the same pair src/cloudfetch_win.cpp guards against).
#define NOMINMAX
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <winhttp.h>
#undef NOMINMAX
#undef ERROR

#include <algorithm>
#include <cctype>
#include <cstdlib>
#include <string>

namespace {

struct UrlParts {
  bool secure = true;
  std::wstring host;
  std::wstring path;
  INTERNET_PORT port = INTERNET_DEFAULT_HTTPS_PORT;
};

// "<scheme>://host[:port]/path?query" as WinHTTP wants it. Returns false for
// anything that is not http or https: there is nothing to post to.
bool parseUrl(const std::string &url, UrlParts &out) {
  std::string rest;
  if (url.rfind("https://", 0) == 0) {
    out.secure = true;
    rest = url.substr(8);
  } else if (url.rfind("http://", 0) == 0) {
    out.secure = false;
    rest = url.substr(7);
  } else {
    return false;
  }
  std::string host = rest;
  std::string path = "/";
  const auto slash = rest.find('/');
  if (slash != std::string::npos) {
    host = rest.substr(0, slash);
    path = rest.substr(slash);
  }
  out.port = out.secure ? INTERNET_DEFAULT_HTTPS_PORT : INTERNET_DEFAULT_HTTP_PORT;
  const auto colon = host.rfind(':');
  if (colon != std::string::npos) {
    out.port = static_cast<INTERNET_PORT>(std::atoi(host.c_str() + colon + 1));
    host = host.substr(0, colon);
  }
  if (host.empty()) {
    return false;
  }
  out.host.assign(host.begin(), host.end());
  out.path.assign(path.begin(), path.end());
  return true;
}

// The URL WinHTTP's Location header points at, resolved against the request's
// own URL. Only the forms a server actually sends matter here: an absolute URL,
// a root-relative path, and a path-relative one.
std::string resolveLocation(const std::string &base, const std::string &location) {
  if (location.rfind("http://", 0) == 0 || location.rfind("https://", 0) == 0) {
    return location;
  }
  const auto schemeEnd = base.find("://");
  if (schemeEnd == std::string::npos) {
    return location;
  }
  const auto pathStart = base.find('/', schemeEnd + 3);
  const std::string origin =
      pathStart == std::string::npos ? base : base.substr(0, pathStart);
  if (!location.empty() && location[0] == '/') {
    return origin + location;
  }
  if (pathStart == std::string::npos) {
    return origin + "/" + location;
  }
  const auto lastSlash = base.rfind('/');
  if (lastSlash == std::string::npos || lastSlash < pathStart) {
    return origin + "/" + location;
  }
  return base.substr(0, lastSlash + 1) + location;
}

std::string headerValue(HINTERNET request, DWORD query) {
  DWORD size = 0;
  WinHttpQueryHeaders(request, query, WINHTTP_HEADER_NAME_BY_INDEX, nullptr,
                      &size, WINHTTP_NO_HEADER_INDEX);
  if (size == 0) {
    return std::string();
  }
  std::wstring wide(size / sizeof(wchar_t), L'\0');
  if (!WinHttpQueryHeaders(request, query, WINHTTP_HEADER_NAME_BY_INDEX,
                           &wide[0], &size, WINHTTP_NO_HEADER_INDEX)) {
    return std::string();
  }
  wide.resize(size / sizeof(wchar_t));
  // The result is NUL-terminated; the length includes it.
  while (!wide.empty() && wide.back() == L'\0') {
    wide.pop_back();
  }
  return std::string(wide.begin(), wide.end());
}

// One request, no redirect following: the caller decides what a 3xx meant, so
// that a POST can be repeated with its body the way curl's --post30x does.
//
// Returns false when the request never produced a response.
bool postOnce(const std::string &url, const std::vector<std::string> &headers,
              const std::string &body, long timeoutSeconds,
              HttpPostReply &reply, std::string &location) {
  UrlParts parts;
  if (!parseUrl(url, parts)) {
    return false;
  }
  location.clear();
  // Each hop reads its own body into the same reply: a 3xx page's body left
  // behind would be handed back in front of the page that was actually asked
  // for, and the caller parses JSON.
  reply.body.clear();
  HINTERNET session = WinHttpOpen(
      L"scidCommunity", WINHTTP_ACCESS_TYPE_DEFAULT_PROXY,
      WINHTTP_NO_PROXY_NAME, WINHTTP_NO_PROXY_BYPASS, 0);
  if (session == nullptr) {
    return false;
  }
  const DWORD timeoutMs =
      static_cast<DWORD>(std::max<long>(1, timeoutSeconds) * 1000);
  WinHttpSetTimeouts(session, 15000, 15000, 15000, timeoutMs);

  bool answered = false;
  HINTERNET connect = WinHttpConnect(session, parts.host.c_str(), parts.port, 0);
  if (connect != nullptr) {
    HINTERNET request = WinHttpOpenRequest(
        connect, L"POST", parts.path.c_str(), nullptr, WINHTTP_NO_REFERER,
        WINHTTP_DEFAULT_ACCEPT_TYPES, parts.secure ? WINHTTP_FLAG_SECURE : 0);
    if (request != nullptr) {
      std::wstring wideHeaders;
      for (const std::string &header : headers) {
        wideHeaders.append(header.begin(), header.end());
        wideHeaders.append(L"\r\n");
      }
      LPCWSTR headerBlock =
          wideHeaders.empty() ? WINHTTP_NO_ADDITIONAL_HEADERS : wideHeaders.c_str();
      const DWORD headerLength =
          wideHeaders.empty() ? 0 : static_cast<DWORD>(-1L);
      LPVOID payload =
          body.empty() ? WINHTTP_NO_REQUEST_DATA : const_cast<char *>(body.data());
      if (WinHttpSendRequest(request, headerBlock, headerLength, payload,
                             static_cast<DWORD>(body.size()),
                             static_cast<DWORD>(body.size()), 0) &&
          WinHttpReceiveResponse(request, nullptr)) {
        DWORD status = 0;
        DWORD size = sizeof status;
        if (WinHttpQueryHeaders(request,
                                WINHTTP_QUERY_STATUS_CODE |
                                    WINHTTP_QUERY_FLAG_NUMBER,
                                WINHTTP_HEADER_NAME_BY_INDEX, &status, &size,
                                WINHTTP_NO_HEADER_INDEX)) {
          answered = true;
          reply.status = static_cast<long>(status);
          if (status >= 300 && status < 400) {
            location = headerValue(request, WINHTTP_QUERY_LOCATION);
          }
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
            reply.body.append(chunk.data(), received);
          }
          if (failed) {
            reply.body.clear();  // never hand back a half-received document
          }
        }
      }
      WinHttpCloseHandle(request);
    }
    WinHttpCloseHandle(connect);
  }
  WinHttpCloseHandle(session);
  return answered;
}

}  // namespace

/**
 * POSTs with WinHTTP, which is part of Windows: no process is started, so no
 * console window can flash over the board, and the TLS is the platform's own.
 *
 * Redirects are followed here rather than by WinHTTP, because WinHTTP's own
 * policy turns a redirected POST into a GET: a base URL typed without its
 * https (the common mistake, and the one curl's --post30x exists for) would
 * arrive with no body. A 301, 302 or 303 is therefore repeated as a POST, exactly
 * as libcurl's CURL_REDIR_POST_ALL does, and an https request never follows a
 * redirect down to http.
 */
HttpPostReply httpPostPlatform(const std::string &url,
                               const std::vector<std::string> &headers,
                               const std::string &body, long timeoutSeconds) {
  HttpPostReply reply;
  std::string current = url;
  const bool startedSecure = url.rfind("https://", 0) == 0;
  for (int hop = 0; hop <= 5; ++hop) {
    std::string location;
    if (!postOnce(current, headers, body, timeoutSeconds, reply, location)) {
      return HttpPostReply();
    }
    if (reply.status < 300 || reply.status >= 400 || location.empty()) {
      return reply;
    }
    const std::string next = resolveLocation(current, location);
    if (startedSecure && next.rfind("https://", 0) != 0) {
      // Do not downgrade the request: the body and the key would go in clear
      // text. Report the redirect the way curl does when the scheme is refused.
      reply.status = 0;
      reply.body.clear();
      return reply;
    }
    current = next;
  }
  return HttpPostReply();
}

#endif  // _WIN32
