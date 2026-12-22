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

#ifndef SCID_HTTPPOST_H
#define SCID_HTTPPOST_H

#include <atomic>
#include <functional>
#include <string>
#include <vector>

/**
 * HttpPostReply - what a POST produced.
 *
 * status is the HTTP status the server answered with, or 0 when no response was
 * read at all (a refused connection, a DNS failure, a timeout). body is the
 * response body as the server sent it; when status is 0 it is the transport's own
 * reason instead, or empty if it has none - the same field, because the caller
 * has one message to show and the reason is what it is about.
 *
 * A 4xx or 5xx is an answer, not a failure: the endpoint's own message is in
 * body, and it is what the caller reports to the user.
 */
struct HttpPostReply {
  long status = 0;
  std::string body;
};

/**
 * HttpPostChunk - each piece of the response body, on the worker thread as the
 * transport reads it. A caller that wants the reply while it is still arriving
 * (a streamed chat answer shown as it is written) hands one of these down; the
 * body is still completed and returned as usual, and the last bytes may sit in
 * no chunk at all when the request ends quickly.
 */
using HttpPostChunk = std::function<void(const std::string &chunk)>;

/**
 * idleFailureText() - the failure text for a request that received nothing for
 * the idle timeout. All three transports use the same words, and the Tcl layer
 * classifies the phrase as a transient failure worth retrying.
 */
inline std::string idleFailureText(long idleSeconds) {
  if (idleSeconds > 0 && idleSeconds % 60 == 0) {
    const long minutes = idleSeconds / 60;
    return "nothing arrived for " + std::to_string(minutes) +
           (minutes == 1 ? " minute" : " minutes");
  }
  return "nothing arrived for " + std::to_string(idleSeconds) +
         (idleSeconds == 1 ? " second" : " seconds");
}

/**
 * httpPostPlatform() - POST a body with the platform's own means.
 * @param url: the http:// or https:// URL to post to
 * @param headers: "Name: value" request headers
 * @param body: the request body, sent as-is
 * @param timeoutSeconds: the whole request's ceiling; 0 means no limit
 * @param idleSeconds: fail when no bytes arrive for this long; 0 turns it off
 * @param onChunk: called on the worker thread with each piece of the body read,
 * or empty for a caller that only wants the finished answer
 *
 * Used when libcurl is not part of the build: WinHTTP on Windows, and a curl
 * process everywhere else. curl is the last resort of the three and the only one
 * that spawns a process, so the call is made from a worker thread either way
 * (see sc_httpPost).
 */
HttpPostReply httpPostPlatform(const std::string &url,
                               const std::vector<std::string> &headers,
                               const std::string &body, long timeoutSeconds,
                               long idleSeconds,
                               const HttpPostChunk &onChunk = HttpPostChunk(),
                               const std::atomic<bool> *cancel = nullptr);

#endif
