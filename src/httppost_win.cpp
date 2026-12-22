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
#include "httppost_redirect.h"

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
#include <chrono>
#include <cctype>
#include <cstdlib>
#include <string>

namespace {

// UTF-8 to UTF-16, for anything WinHTTP is handed. A byte-wise widening mangles
// every character above ASCII, and the strings here carry the reader's own
// language as well as the key.
std::wstring utf8ToWide(const std::string &text) {
  if (text.empty()) {
    return std::wstring();
  }
  const int size = MultiByteToWideChar(CP_UTF8, 0, text.data(),
                                       static_cast<int>(text.size()), nullptr, 0);
  if (size <= 0) {
    return std::wstring();
  }
  std::wstring out(static_cast<size_t>(size), L'\0');
  MultiByteToWideChar(CP_UTF8, 0, text.data(), static_cast<int>(text.size()),
                      &out[0], size);
  return out;
}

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
  const std::string scheme = httppost::lowerAscii(url.substr(0, 8));
  if (scheme.rfind("https://", 0) == 0) {
    out.secure = true;
    rest = url.substr(8);
  } else if (scheme.rfind("http://", 0) == 0) {
    out.secure = false;
    rest = url.substr(7);
  } else {
    return false;
  }
  std::string host = rest;
  std::string path = "/";
  const auto slash = rest.find_first_of("/?");
  if (slash != std::string::npos) {
    host = rest.substr(0, slash);
    path = rest.substr(slash);
    if (path[0] == '?') {
      path.insert(0, "/");
    }
  }
  out.port = out.secure ? INTERNET_DEFAULT_HTTPS_PORT : INTERNET_DEFAULT_HTTP_PORT;
  // An IPv6 literal is bracketed and its colons are not a port separator, the
  // same reading httppost::originOf gives it. WinHttpConnect wants it unbracketed.
  const auto close = host.rfind(']');
  const auto colon = host.rfind(':');
  if (colon != std::string::npos && (close == std::string::npos || colon > close)) {
    out.port = static_cast<INTERNET_PORT>(std::atoi(host.c_str() + colon + 1));
    host = host.substr(0, colon);
  }
  if (host.size() >= 2 && host.front() == '[' && host.back() == ']') {
    host = host.substr(1, host.size() - 2);
  }
  if (host.empty()) {
    return false;
  }
  // Converted, not widened byte by byte: a non-ASCII character in a configured
  // base URL would otherwise send the request to another path.
  out.host = utf8ToWide(host);
  out.path = utf8ToWide(path);
  return true;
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

// The reason WinHTTP gives for refusing a call, in the words the reader sees.
//
// WinHTTP's own contract is that every failed call sets the thread's last error
// and says nothing else: no message, no body, no status. The reply has one field
// for a reason, and without this every failure on this transport arrived as
// status 0 with an empty body - which the Tcl layer can only report as "no
// response from the endpoint". A name that does not resolve, a refused
// connection, a TLS handshake the platform declined and a reply that stopped
// arriving all read alike, and none of them named the cause. libcurl and the curl
// process both put their own words in this field; this is WinHTTP's.
//
// The number stays in the text: it is what a bug report needs, while the words
// let the reader tell a network fault from an endpoint that is simply down.
std::string winErrorReason(const std::string &what, DWORD error) {
  std::string reason = what + " (WinHTTP error " + std::to_string(error);
  const char *name = nullptr;
  switch (error) {
    case ERROR_WINHTTP_TIMEOUT:
      name = "timed out";
      break;
    case ERROR_WINHTTP_NAME_NOT_RESOLVED:
      name = "the name did not resolve";
      break;
    case ERROR_WINHTTP_CANNOT_CONNECT:
      name = "cannot connect";
      break;
    case ERROR_WINHTTP_CONNECTION_ERROR:
      name = "the connection failed";
      break;
    case ERROR_WINHTTP_SECURE_FAILURE:
      name = "the TLS handshake failed";
      break;
    case ERROR_WINHTTP_INVALID_SERVER_RESPONSE:
      name = "the answer was not HTTP";
      break;
    case ERROR_WINHTTP_OPERATION_CANCELLED:
      name = "the request was cancelled";
      break;
    case ERROR_WINHTTP_UNRECOGNIZED_SCHEME:
      name = "the URL's scheme is not one WinHTTP speaks";
      break;
    case ERROR_NOT_ENOUGH_MEMORY:
      name = "out of memory";
      break;
    default:
      break;
  }
  if (name != nullptr) {
    reason += ": ";
    reason += name;
  }
  reason += ")";
  return reason;
}

// One request, no redirect following: the caller decides what a 3xx meant, so
// that a POST can be repeated with its body the way curl's --post30x does.
//
// timeoutSeconds is the whole request's ceiling (0 means no limit) and
// idleSeconds is the per-read idle bound (0 turns it off).
//
// Returns false when the request never produced a response.
bool postOnce(const std::string &url, const std::vector<std::string> &headers,
              const std::string &body, long timeoutSeconds, long idleSeconds,
              HttpPostReply &reply, std::string &location,
              const HttpPostChunk &onChunk, long remainingSeconds = -1,
              const std::atomic<bool> *cancel = nullptr) {
  UrlParts parts;
  if (!parseUrl(url, parts)) {
    reply.body = "the endpoint URL is not http or https: \"" + url + "\"";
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
    reply.body = winErrorReason("WinHTTP could not start a session", GetLastError());
    return false;
  }
  // The ceiling is the request's, not the hop's: each redirect gets what is left
  // of it, so a chain of five cannot wait five times what the caller asked for.
  // A ceiling of 0 is no limit: the deadline is skipped and WinHTTP gets 0
  // (infinite) timeouts on every phase, leaving the idle bound as the only
  // thing that can end a silent request.
  const bool unbounded = timeoutSeconds <= 0;
  const long allowed =
      remainingSeconds >= 0 ? remainingSeconds : timeoutSeconds;
  const DWORD timeoutMs =
      unbounded ? 0
                : static_cast<DWORD>(std::max<long>(1, allowed) * 1000);
  const long idleMs = idleSeconds > 0 ? idleSeconds * 1000 : 0;
  // Resolve and connect take curl's 15 s connect bound, also when the total
  // ceiling is No limit: a route that blackholes the connection must fail as a
  // named timeout and leave the request retryable, instead of waiting on the OS
  // TCP timeout. Sending the body after the connection is up is bounded by the
  // ceiling when one is set and left open otherwise; the receive timeout below
  // is the idle bound.
  const int stepMs =
      unbounded ? 15000 : static_cast<int>(std::min<DWORD>(15000, timeoutMs));
  const int sendMs = unbounded ? 0 : static_cast<int>(timeoutMs);
  // The receive timeout is per read and resets on each read: the idle bound
  // when one is set, otherwise the ceiling.
  int receiveMs = 0;
  if (idleMs > 0) {
    receiveMs = static_cast<int>(unbounded ? idleMs : std::min<long>(timeoutMs, idleMs));
  } else {
    receiveMs = static_cast<int>(timeoutMs);
  }
  WinHttpSetTimeouts(session, stepMs, stepMs, sendMs, receiveMs);

  bool answered = false;
  HINTERNET connect = WinHttpConnect(session, parts.host.c_str(), parts.port, 0);
  if (connect != nullptr) {
    HINTERNET request = WinHttpOpenRequest(
        connect, L"POST", parts.path.c_str(), nullptr, WINHTTP_NO_REFERER,
        WINHTTP_DEFAULT_ACCEPT_TYPES, parts.secure ? WINHTTP_FLAG_SECURE : 0);
    if (request != nullptr) {
      // WinHTTP follows a 3xx on its own by default, resending every header -
      // the key included - to the Location's host and turning a 301/302 POST
      // into a bodyless GET. The hop is handed back instead, so that
      // httppost::httpPostFollow applies the one redirect rule all three
      // transports share.
      // A WinHTTP that refuses the option would follow on its own with the key:
      // then nothing is sent at all.
      DWORD redirectPolicy = WINHTTP_OPTION_REDIRECT_POLICY_NEVER;
      const bool policySet =
          WinHttpSetOption(request, WINHTTP_OPTION_REDIRECT_POLICY,
                           &redirectPolicy, sizeof redirectPolicy) != FALSE;
      // Widening one byte at a time turns every UTF-8 character above ASCII into
      // two of the wrong ones: a header carries a key, a model name and, in a
      // non-English window, the prompt's own encoding.
      std::wstring wideHeaders;
      for (const std::string &header : headers) {
        wideHeaders.append(utf8ToWide(header));
        wideHeaders.append(L"\r\n");
      }
      LPCWSTR headerBlock =
          wideHeaders.empty() ? WINHTTP_NO_ADDITIONAL_HEADERS : wideHeaders.c_str();
      const DWORD headerLength =
          wideHeaders.empty() ? 0 : static_cast<DWORD>(-1L);
      LPVOID payload =
          body.empty() ? WINHTTP_NO_REQUEST_DATA : const_cast<char *>(body.data());
      const auto sent = std::chrono::steady_clock::now();
      // Each step reports itself: a chained condition cannot say which of the
      // three refused, and on this transport the refusal is the only diagnostic
      // a reader ever gets.
      if (!policySet) {
        // A WinHTTP that refuses this would follow the redirect itself with the
        // key: nothing is sent at all.
        reply.body = winErrorReason(
            "WinHTTP would not stop following redirects on its own, so the "
            "request was not sent",
            GetLastError());
      } else if (!WinHttpSendRequest(request, headerBlock, headerLength, payload,
                                     static_cast<DWORD>(body.size()),
                                     static_cast<DWORD>(body.size()), 0)) {
        reply.body = winErrorReason("the request could not be sent", GetLastError());
      } else if (!WinHttpReceiveResponse(request, nullptr)) {
        const DWORD error = GetLastError();
        // No headers within the idle bound is the same silence as no bytes of
        // a body: name it with the idle words so the retry rule recognises it.
        // A timeout before the connect bound (15 s) elapsed is the connection
        // failing, not the endpoint going silent after answering.
        const bool beforeDeadline =
            unbounded ||
            std::chrono::steady_clock::now() <=
                sent + std::chrono::milliseconds(timeoutMs);
        const auto waited = std::chrono::duration_cast<std::chrono::milliseconds>(
            std::chrono::steady_clock::now() - sent);
        const auto idleLimit = std::chrono::milliseconds(idleMs);
        if (error == ERROR_WINHTTP_TIMEOUT && idleSeconds > 0 &&
            beforeDeadline && waited + std::chrono::milliseconds(500) >= idleLimit) {
          reply.body = idleFailureText(idleSeconds);
        } else if (error == ERROR_WINHTTP_TIMEOUT && beforeDeadline) {
          reply.body =
              "the request could not be sent (the connection timed out)";
        } else {
          reply.body = winErrorReason("no answer was received", error);
        }
      } else {
        DWORD status = 0;
        DWORD size = sizeof status;
        if (!WinHttpQueryHeaders(request,
                                 WINHTTP_QUERY_STATUS_CODE |
                                     WINHTTP_QUERY_FLAG_NUMBER,
                                 WINHTTP_HEADER_NAME_BY_INDEX, &status, &size,
                                 WINHTTP_NO_HEADER_INDEX)) {
          reply.body = winErrorReason("the answer carried no HTTP status",
                                      GetLastError());
        } else {
          answered = true;
          reply.status = static_cast<long>(status);
          const bool redirect = status >= 300 && status < 400;
          if (redirect) {
            location = headerValue(request, WINHTTP_QUERY_LOCATION);
          }
          // Why the body stopped arriving, when it did: the loop below has one
          // place to report each ending, and the reason travels with it.
          std::string failReason;
          // The receive timeout is per read, not for the body: a server that
          // trickles bytes would hold the worker past the caller's ceiling. The
          // clock started before the request was sent, so the wait for the
          // headers counts too. The body loop waits in one-second slices so a
          // cancel or a deadline is noticed without the idle timeout elapsing.
          const auto deadline = sent + std::chrono::milliseconds(timeoutMs);
          WinHttpSetTimeouts(request, 15000, 15000, 0, 1000);
          auto lastActivity = std::chrono::steady_clock::now();
          for (;;) {
            if (cancel != nullptr && cancel->load()) {
              failReason = "request cancelled";
              break;
            }
            const auto now = std::chrono::steady_clock::now();
            if (!unbounded && now > deadline) {
              failReason = "the reply was still arriving when the " +
                           std::to_string(timeoutMs / 1000) +
                           " s ceiling ran out";
              break;
            }
            if (idleSeconds > 0 && now - lastActivity > idleLimit) {
              failReason = idleFailureText(idleSeconds);
              break;
            }
            DWORD available = 0;
            if (!WinHttpQueryDataAvailable(request, &available)) {
              const DWORD error = GetLastError();
              if (error == ERROR_WINHTTP_TIMEOUT) {
                continue;  // one-second slice: check cancel/deadlines again
              }
              failReason =
                  winErrorReason("the reply stopped arriving", error);
              break;
            }
            if (available == 0) {
              break;  // end of the body
            }
            std::string chunk(available, '\0');
            DWORD received = 0;
            if (!WinHttpReadData(request, &chunk[0], available, &received)) {
              const DWORD error = GetLastError();
              if (error == ERROR_WINHTTP_TIMEOUT) {
                continue;
              }
              failReason = winErrorReason("the reply could not be read", error);
              break;
            }
            if (received == 0) {
              break;
            }
            lastActivity = std::chrono::steady_clock::now();
            reply.body.append(chunk.data(), received);
            if (onChunk && !redirect) {
              onChunk(std::string(chunk.data(), received));
            }
          }
          if (!failReason.empty()) {
            // A truncated body is not the server's answer, and a 200 with the
            // first half of a JSON document is worse than a failure: report it as
            // one, the way the libcurl path does - and say what ended the read.
            reply.body = failReason;
            reply.status = 0;
            answered = false;
          }
        }
      }
      WinHttpCloseHandle(request);
    } else {
      reply.body = winErrorReason("the request could not be built", GetLastError());
    }
    WinHttpCloseHandle(connect);
  } else {
    reply.body = winErrorReason("no connection to the endpoint could be opened",
                                GetLastError());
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
                               const std::string &body, long timeoutSeconds,
                               long idleSeconds,
                               const HttpPostChunk &onChunk,
                               const std::atomic<bool> *cancel) {
  // The redirect rule - which headers a hop may carry, and that an https request
  // never follows a redirect down to http - is httppost::httpPostFollow, shared
  // with libcurl and the curl process so that all three transports do the same
  // thing with a provider's key.
  return httppost::httpPostFollow(
      url, headers, body, timeoutSeconds, idleSeconds,
      [&](const std::string &hopUrl, const std::vector<std::string> &hopHeaders,
          const std::string &hopBody, long remaining, long hopIdle) {
        httppost::Hop hop;
        if (!postOnce(hopUrl, hopHeaders, hopBody, timeoutSeconds, hopIdle,
                      hop.reply, hop.location, onChunk, remaining, cancel)) {
          // The reason postOnce left in the reply is the only thing that reaches
          // the reader: a fresh HttpPostReply here threw it away and turned every
          // WinHTTP failure into "no response from the endpoint". The status stays
          // 0, and a redirect that was never followed goes with it.
          hop.reply.status = 0;
          hop.location.clear();
          if (hop.reply.body.empty()) {
            hop.reply.body = "the request failed with no reason from WinHTTP";
          }
        }
        return hop;
      });
}

#endif  // _WIN32
