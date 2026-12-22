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
#include <condition_variable>
#include <mutex>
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
// Async WinHTTP state: one asynchronous call is in flight at a time and the
// callback only records its result for the waiting worker. WinHTTP receive
// timeouts cancel the whole request, so the worker owns the ceiling and idle
// limits and aborts by closing the request handle.
struct WinHttpWait {
  std::mutex mutex;
  std::condition_variable cv;
  bool opDone = false;
  DWORD bytes = 0;
  DWORD error = 0;
  std::string readData;
  bool handleClosed = false;
};

void CALLBACK winHttpCallback(HINTERNET, DWORD_PTR context, DWORD status,
                              LPVOID information, DWORD length) {
  auto *state = reinterpret_cast<WinHttpWait *>(context);
  if (state == nullptr) {
    return;
  }
  std::lock_guard<std::mutex> lock(state->mutex);
  switch (status) {
    case WINHTTP_CALLBACK_STATUS_SENDREQUEST_COMPLETE:
    case WINHTTP_CALLBACK_STATUS_HEADERS_AVAILABLE:
      state->opDone = true;
      break;
    case WINHTTP_CALLBACK_STATUS_DATA_AVAILABLE: {
      DWORD available = 0;
      if (information != nullptr) {
        available = *static_cast<const DWORD *>(information);
      }
      state->bytes = available;
      state->opDone = true;
      break;
    }
    case WINHTTP_CALLBACK_STATUS_READ_COMPLETE:
      state->readData.clear();
      if (information != nullptr && length > 0) {
        state->readData.assign(static_cast<const char *>(information), length);
      }
      state->opDone = true;
      break;
    case WINHTTP_CALLBACK_STATUS_REQUEST_ERROR: {
      DWORD error = ERROR_GEN_FAILURE;
      if (information != nullptr) {
        error = static_cast<const WINHTTP_ASYNC_RESULT *>(information)->dwError;
      }
      state->error = error;
      state->opDone = true;
      break;
    }
    case WINHTTP_CALLBACK_STATUS_HANDLE_CLOSING:
      state->handleClosed = true;
      break;
    default:
      return;
  }
  state->cv.notify_all();
}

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
  reply.body.clear();
  HINTERNET session = WinHttpOpen(
      L"scidCommunity", WINHTTP_ACCESS_TYPE_DEFAULT_PROXY,
      WINHTTP_NO_PROXY_NAME, WINHTTP_NO_PROXY_BYPASS, WINHTTP_FLAG_ASYNC);
  if (session == nullptr) {
    reply.body = winErrorReason("WinHTTP could not start a session", GetLastError());
    return false;
  }
  // Connect/resolve share curl's 15 s bound; send/receive are unbounded in
  // WinHTTP because our wait loop enforces the ceiling, idle gap and cancel.
  WinHttpSetTimeouts(session, 15000, 15000, 0, 0);
  const WINHTTP_STATUS_CALLBACK previous =
      WinHttpSetStatusCallback(session, winHttpCallback,
                               WINHTTP_CALLBACK_FLAG_ALL_NOTIFICATIONS, 0);
  if (previous == WINHTTP_INVALID_STATUS_CALLBACK) {
    reply.body = winErrorReason("WinHTTP could not set a status callback",
                                GetLastError());
    WinHttpCloseHandle(session);
    return false;
  }
  const bool unbounded = timeoutSeconds <= 0;
  const long allowed =
      remainingSeconds >= 0 ? remainingSeconds : timeoutSeconds;
  const DWORD timeoutMs =
      unbounded ? 0
                : static_cast<DWORD>(std::max<long>(1, allowed) * 1000);
  const long idleMs = idleSeconds > 0 ? idleSeconds * 1000 : 0;
  const auto idleLimit = std::chrono::milliseconds(idleMs);

  bool answered = false;
  HINTERNET connect = WinHttpConnect(session, parts.host.c_str(), parts.port, 0);
  if (connect != nullptr) {
    HINTERNET request = WinHttpOpenRequest(
        connect, L"POST", parts.path.c_str(), nullptr, WINHTTP_NO_REFERER,
        WINHTTP_DEFAULT_ACCEPT_TYPES, parts.secure ? WINHTTP_FLAG_SECURE : 0);
    if (request != nullptr) {
      WinHttpWait state;
      // WinHttpReadData may still be writing into this buffer when a wait
      // aborts, so it must outlive closeRequest() below.
      std::string readBuffer;
      DWORD_PTR context = reinterpret_cast<DWORD_PTR>(&state);
      const bool contextSet =
          WinHttpSetOption(request, WINHTTP_OPTION_CONTEXT_VALUE, &context,
                           sizeof context) != FALSE;
      auto closeRequest = [&]() {
        if (request == nullptr) { return; }
        WinHttpCloseHandle(request);
        request = nullptr;
        if (contextSet) {
          std::unique_lock<std::mutex> lock(state.mutex);
          state.cv.wait(lock, [&] { return state.handleClosed; });
        }
      };
      if (!contextSet) {
        reply.body = winErrorReason("the request could not be built", GetLastError());
        closeRequest();
      } else {
        // WinHTTP follows a 3xx on its own by default, resending every header -
        // the key included - to the Location's host and turning a 301/302 POST
        // into a bodyless GET. The hop is handed back instead, so that
        // httppost::httpPostFollow applies the one redirect rule all three
        // transports share.
        DWORD redirectPolicy = WINHTTP_OPTION_REDIRECT_POLICY_NEVER;
        const bool policySet =
            WinHttpSetOption(request, WINHTTP_OPTION_REDIRECT_POLICY,
                             &redirectPolicy, sizeof redirectPolicy) != FALSE;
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
        const auto deadline =
            sent + std::chrono::milliseconds(timeoutMs);

        auto beginWait = [&]() {
          std::lock_guard<std::mutex> lock(state.mutex);
          state.opDone = false;
          state.error = 0;
          state.bytes = 0;
          state.readData.clear();
        };
        auto noteCall = [&](BOOL ok) {
          if (ok) { return; }
          const DWORD error = GetLastError();
          if (error == ERROR_IO_PENDING) { return; }
          std::lock_guard<std::mutex> lock(state.mutex);
          state.error = error;
          state.opDone = true;
          state.cv.notify_all();
        };
        auto waitStep = [&](bool checkIdle,
                            std::chrono::steady_clock::time_point idleSince,
                            std::string &reason, DWORD &error,
                            bool sending) -> bool {
          std::unique_lock<std::mutex> lock(state.mutex);
          for (;;) {
            if (state.opDone) {
              error = state.error;
              return error == 0;
            }
            if (cancel != nullptr && cancel->load()) {
              reason = "request cancelled";
              return false;
            }
            const auto now = std::chrono::steady_clock::now();
            if (!unbounded && now >= deadline) {
              const char *phase = sending
                  ? "the request was still being sent when the "
                  : "the reply was still arriving when the ";
              reason = std::string(phase) +
                       std::to_string(timeoutMs / 1000) + " s ceiling ran out";
              return false;
            }
            if (checkIdle && idleSeconds > 0 && now - idleSince >= idleLimit) {
              reason = idleFailureText(idleSeconds);
              return false;
            }
            state.cv.wait_for(lock, std::chrono::milliseconds(50));
          }
        };
        auto cancelledError = [&](DWORD error) {
          return error == ERROR_WINHTTP_OPERATION_CANCELLED && cancel != nullptr &&
                 cancel->load();
        };

        if (!policySet) {
          reply.body = winErrorReason(
              "WinHTTP would not stop following redirects on its own, so the "
              "request was not sent",
              GetLastError());
        } else {
          beginWait();
          noteCall(WinHttpSendRequest(request, headerBlock, headerLength, payload,
                                      static_cast<DWORD>(body.size()),
                                      static_cast<DWORD>(body.size()), context));
          std::string abortReason;
          DWORD opError = 0;
          if (!waitStep(true, sent, abortReason, opError, true)) {
            if (abortReason.empty()) {
              abortReason = cancelledError(opError)
                                ? std::string("request cancelled")
                                : (opError == ERROR_WINHTTP_TIMEOUT
                                       ? std::string("the request could not be "
                                                     "sent (the connection timed "
                                                     "out)")
                                       : winErrorReason(
                                             "the request could not be sent",
                                             opError));
            }
            reply.body = abortReason;
          } else {
            auto lastActivity = std::chrono::steady_clock::now();
            beginWait();
            noteCall(WinHttpReceiveResponse(request, nullptr));
            abortReason.clear();
            opError = 0;
            if (!waitStep(true, lastActivity, abortReason, opError, false)) {
              if (abortReason.empty()) {
                abortReason = cancelledError(opError)
                                  ? std::string("request cancelled")
                                  : winErrorReason("no answer was received",
                                                   opError);
              }
              reply.body = abortReason;
            } else {
              DWORD status = 0;
              DWORD size = sizeof status;
              if (!WinHttpQueryHeaders(request,
                                       WINHTTP_QUERY_STATUS_CODE |
                                           WINHTTP_QUERY_FLAG_NUMBER,
                                       WINHTTP_HEADER_NAME_BY_INDEX, &status,
                                       &size, WINHTTP_NO_HEADER_INDEX)) {
                reply.body = winErrorReason("the answer carried no HTTP status",
                                            GetLastError());
              } else {
                answered = true;
                reply.status = static_cast<long>(status);
                const bool redirect = status >= 300 && status < 400;
                if (redirect) {
                  location = headerValue(request, WINHTTP_QUERY_LOCATION);
                }
                lastActivity = std::chrono::steady_clock::now();
                std::string failReason;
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
                  beginWait();
                  noteCall(WinHttpQueryDataAvailable(request, nullptr));
                  abortReason.clear();
                  opError = 0;
                  if (!waitStep(true, lastActivity, abortReason, opError, false)) {
                    if (!abortReason.empty()) {
                      failReason = abortReason;
                    } else if (cancelledError(opError)) {
                      failReason = "request cancelled";
                    } else {
                      failReason =
                          winErrorReason("the reply stopped arriving", opError);
                    }
                    break;
                  }
                  DWORD available = 0;
                  {
                    std::lock_guard<std::mutex> lock(state.mutex);
                    available = state.bytes;
                  }
                  if (available == 0) {
                    break;
                  }
                  readBuffer.assign(available, '\0');
                  beginWait();
                  noteCall(
                      WinHttpReadData(request, &readBuffer[0], available, nullptr));
                  abortReason.clear();
                  opError = 0;
                  if (!waitStep(true, lastActivity, abortReason, opError, false)) {
                    if (!abortReason.empty()) {
                      failReason = abortReason;
                    } else if (cancelledError(opError)) {
                      failReason = "request cancelled";
                    } else {
                      failReason =
                          winErrorReason("the reply could not be read", opError);
                    }
                    break;
                  }
                  std::string data;
                  {
                    std::lock_guard<std::mutex> lock(state.mutex);
                    data.swap(state.readData);
                  }
                  if (data.empty()) {
                    break;
                  }
                  lastActivity = std::chrono::steady_clock::now();
                  reply.body.append(data);
                  if (onChunk && !redirect) {
                    onChunk(data);
                  }
                }
                if (!failReason.empty()) {
                  reply.body = failReason;
                  reply.status = 0;
                  answered = false;
                }
              }
            }
          }
        }
      }
      closeRequest();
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
