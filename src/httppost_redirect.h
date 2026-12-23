/*
* This file is part of Scid (Shane's Chess Information Database).
*
* Scid is free software: you can redistribute it and/or modify
* it under the terms of the GNU General Public License as published by
* the Free Software Foundation; either version 2 of the License, or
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

#ifndef SCID_HTTPPOST_REDIRECT_H
#define SCID_HTTPPOST_REDIRECT_H

#include <algorithm>
#include <cctype>
#include <chrono>
#include <cstdlib>
#include <functional>
#include <string>
#include <vector>

#include "httppost.h"

// The redirect rule, in one place, because all three transports have it.
//
// A provider's key travels in an Authorization header. A 30x that points at
// another host must not take that header with it: the answer came from a server
// the caller never named, and a key handed to it is a key leaked. The rule is the
// same whichever transport sends the request - the credential-bearing headers come
// off when the hop's scheme, host or port differs from the original URL's, the
// other headers stay, and the redirect is still followed. libcurl and the curl
// process both resend every header a caller set on a redirect, so leaving this to
// the transport is leaving it undone.

namespace httppost {

inline std::string lowerAscii(std::string s) {
  std::transform(s.begin(), s.end(), s.begin(), [](unsigned char c) {
    return static_cast<char>(std::tolower(c));
  });
  return s;
}

// "scheme://[user@]host[:port]/path" - enough of it to tell one origin from
// another. Returns false for anything that is not http or https.
inline bool originOf(const std::string &url, bool &secure, std::string &host,
                     int &port) {
  // The scheme is case-insensitive (RFC 3986 3.1), and the Tcl side accepts an
  // endpoint typed as HTTPS://: a case-sensitive test here made the first hop a
  // "different origin" and sent it without its key.
  const std::string scheme = lowerAscii(url.substr(0, url.find("://") + 3));
  std::string rest;
  if (scheme == "https://") {
    secure = true;
    rest = url.substr(8);
  } else if (scheme == "http://") {
    secure = false;
    rest = url.substr(7);
  } else {
    return false;
  }
  const auto slash = rest.find_first_of("/?#");
  std::string authority = slash == std::string::npos ? rest : rest.substr(0, slash);
  const auto at = authority.rfind('@');
  if (at != std::string::npos) {
    authority = authority.substr(at + 1);
  }
  port = secure ? 443 : 80;
  // An IPv6 literal is bracketed and its colons are not a port separator.
  const auto close = authority.rfind(']');
  const auto colon = authority.rfind(':');
  if (colon != std::string::npos && (close == std::string::npos || colon > close)) {
    port = std::atoi(authority.c_str() + colon + 1);
    authority = authority.substr(0, colon);
  }
  if (authority.empty()) {
    return false;
  }
  host = lowerAscii(authority);
  return true;
}

// Whether two URLs share a scheme, a host and a port.
inline bool sameOrigin(const std::string &a, const std::string &b) {
  bool secureA = false;
  bool secureB = false;
  std::string hostA;
  std::string hostB;
  int portA = 0;
  int portB = 0;
  if (!originOf(a, secureA, hostA, portA) || !originOf(b, secureB, hostB, portB)) {
    return false;
  }
  return secureA == secureB && portA == portB && hostA == hostB;
}

// The headers a request may keep when it is repeated on another origin: the
// credential-bearing ones are dropped, everything else - the content type, the
// provider's API version - travels as usual.
inline std::vector<std::string> withoutCredentials(
    const std::vector<std::string> &headers) {
  std::vector<std::string> out;
  for (const std::string &header : headers) {
    const std::string name = lowerAscii(header.substr(0, header.find(':')));
    // x-goog-api-key is how Gemini sends its key: a header by another name is
    // still the key.
    if (name == "authorization" || name == "cookie" ||
        name == "proxy-authorization" || name == "x-goog-api-key" ||
        name == "x-api-key" || name == "api-key") {
      continue;
    }
    out.push_back(header);
  }
  return out;
}

// The URL a Location header points at, resolved against the request's own URL.
// Only the forms a server actually sends matter: an absolute URL, a
// protocol-relative one, a root-relative path, and a path-relative one.
inline bool isSecureUrl(const std::string &url) {
  return lowerAscii(url.substr(0, 8)) == "https://";
}

inline std::string resolveLocation(const std::string &base,
                                   const std::string &location) {
  const std::string head = lowerAscii(location.substr(0, 8));
  if (head.rfind("http://", 0) == 0 || head.rfind("https://", 0) == 0) {
    return location;
  }
  const auto schemeEnd = base.find("://");
  if (schemeEnd == std::string::npos) {
    return location;
  }
  const auto pathStart = base.find('/', schemeEnd + 3);
  const std::string origin =
      pathStart == std::string::npos ? base : base.substr(0, pathStart);
  // A location that begins with // names a host: "//other.host/x" is
  // "scheme://other.host/x", not a path on this origin.
  if (location.rfind("//", 0) == 0) {
    return base.substr(0, schemeEnd) + ":" + location;
  }
  if (!location.empty() && location[0] == '/') {
    return origin + location;
  }
  // A query-only reference keeps the whole path and replaces the query
  // (RFC 3986 5.2.2): "?region=us" from /v1/chat/completions is
  // /v1/chat/completions?region=us, not /v1/chat/?region=us.
  if (!location.empty() && location[0] == '?') {
    return base.substr(0, base.find_first_of("?#")) + location;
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

// One hop: a request that was not allowed to follow its own redirects, and the
// Location it answered with, if any.
struct Hop {
  HttpPostReply reply;
  std::string location;
};

// Perform one request without following redirects. remainingSeconds is what is
// left of the caller's ceiling (0 means there is none), and idleSeconds is the
// per-read idle bound (0 turns it off).
using Once = std::function<Hop(const std::string &url,
                               const std::vector<std::string> &headers,
                               const std::string &body, long remainingSeconds,
                               long idleSeconds)>;

// POST, following up to five redirects, with the credentials stripped from any
// hop that leaves the original origin. The whole chain is bounded by
// timeoutSeconds (0 means no limit), and the last hop's answer is what the
// caller gets. idleSeconds bounds each read: no bytes for that long fails the
// request with the idle phrase.
inline HttpPostReply httpPostFollow(const std::string &url,
                                    const std::vector<std::string> &headers,
                                    const std::string &body, long timeoutSeconds,
                                    long idleSeconds, const Once &once) {
  const auto started = std::chrono::steady_clock::now();
  const bool startedSecure = isSecureUrl(url);
  std::string current = url;
  std::string location;
  bool credentialsAllowed = true;
  Hop hop;
  for (int n = 0; n <= 5; ++n) {
    long remaining = 0;
    if (timeoutSeconds > 0) {
      const long spent = static_cast<long>(std::chrono::duration_cast<std::chrono::seconds>(
                                               std::chrono::steady_clock::now() - started)
                                               .count());
      remaining = timeoutSeconds - spent;
      if (remaining <= 0) {
        // The chain stopped before a final answer, so whatever the last hop
        // carried is not the endpoint's reply: the usual shape here is a 3xx whose
        // page is still in the body, because the chain spent the whole ceiling
        // hopping. Reporting that 3xx would tell the caller the endpoint answered
        // when nothing did, so the hop's answer goes and the ceiling is named.
        hop.reply.status = 0;
        hop.reply.body = "the " + std::to_string(timeoutSeconds) +
                         " s ceiling ran out before the request was answered";
        hop.location.clear();
        return hop.reply;
      }
    }
    // Once the chain has left the request's origin the credentials stay off, even
    // if a later hop comes back: the key was offered to a server the caller never
    // named, and whether the next hop is trusted again is not that server's call.
    if (!sameOrigin(url, current)) {
      credentialsAllowed = false;
    }
    hop = once(current, credentialsAllowed ? headers : withoutCredentials(headers),
               body, remaining, idleSeconds);
    if (hop.reply.status < 300 || hop.reply.status >= 400 || hop.location.empty()) {
      return hop.reply;
    }
    const std::string next = resolveLocation(current, hop.location);
    if (startedSecure && !isSecureUrl(next)) {
      // Do not downgrade the request: the body and the key would go in clear
      // text. Nothing was read from the host that answered, so this is the
      // no-response shape, not an answer - and the reason says what was refused,
      // because "no response from the endpoint" would send the reader looking for
      // a network fault that is not there.
      hop.reply.status = 0;
      hop.reply.body =
          "the endpoint redirected to " + next +
          ", which is not https: the request and its key were not sent in clear "
          "text";
      return hop.reply;
    }
    current = next;
  }
  return hop.reply;
}

}  // namespace httppost

#endif  // SCID_HTTPPOST_REDIRECT_H
