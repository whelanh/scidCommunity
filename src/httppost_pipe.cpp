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

#if !defined(_WIN32)

#include <algorithm>
#include <cctype>
#include <cerrno>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <sstream>
#include <string>
#include <fcntl.h>
#include <poll.h>
#include <signal.h>
#include <unistd.h>
#include <vector>
#include <sys/wait.h>

namespace {

// A single word for /bin/sh, whatever it holds: the body is never on the
// command line, but a URL or a header can carry a quote or a space.
std::string shellQuote(const std::string &word) {
  std::string out = "'";
  for (const char c : word) {
    if (c == '\'') {
      out += "'\\''";
    } else {
      out.push_back(c);
    }
  }
  out += "'";
  return out;
}

// A file only this process knows the name of, for the request body, the response
// header block and anything else the transport needs on disk. Returns false when
// the file cannot be created.
bool tempFile(std::string &path) {
  std::string tmpl = "/tmp/scid-post-XXXXXX";
  std::vector<char> name(tmpl.begin(), tmpl.end());
  name.push_back('\0');
  const int fd = mkstemp(name.data());
  if (fd < 0) {
    return false;
  }
  close(fd);
  path.assign(name.data());
  return true;
}

// A header for a curl config file, quoted the way that file reads it: a value
// may hold a backslash or a quote, and the config file is a shell-free format
// whose only escapes are those two inside double quotes.
std::string configQuote(const std::string &text) {
  std::string out = "\"";
  for (const char c : text) {
    if (c == '\\' || c == '"') {
      out.push_back('\\');
    }
    out.push_back(c);
  }
  out.push_back('"');
  return out;
}

std::string readFile(const std::string &path) {
  std::ifstream in(path, std::ios::binary);
  std::ostringstream buf;
  buf << in.rdbuf();
  return buf.str();
}

bool writeFile(const std::string &path, const std::string &data) {
  std::ofstream out(path, std::ios::binary | std::ios::trunc);
  if (!out) {
    return false;
  }
  out.write(data.data(), static_cast<std::streamsize>(data.size()));
  // Closed before it is judged: a small write sits in the buffer, and a flush
  // that fails in the destructor would leave curl reading half a config file.
  out.close();
  return !out.fail();
}


/**
 * POSTs with a curl process: no system HTTP client is linked here, and the Tcl
 * that ships with the app has no TLS module, so this is the last resort of the
 * three transports. It runs on a worker thread, so it costs the board nothing.
 *
 * The body goes in a file rather than in argv: it is a JSON document of however
 * many kilobytes the caller pasted, and the command line has limits. curl's own
 * complaint goes to its own file too, because a transport failure that reports
 * only "nothing came back" is a message about the wrong thing - the reason is
 * what the caller shows.
 */
int readPidFile(const std::string &path) {
  const std::string text = readFile(path);
  if (text.empty()) { return 0; }
  return std::atoi(text.c_str());
}

httppost::Hop pipeOnce(const std::string &url,
                       const std::vector<std::string> &headers,
                       const std::string &body, long timeoutSeconds,
                       long idleSeconds, const HttpPostChunk &onChunk,
                       const std::atomic<bool> *cancel = nullptr) {
  httppost::Hop hop;
  std::string requestFile;
  std::string errorFile;
  std::string configFile;
  std::string pidFile;
  if (!tempFile(requestFile) || !tempFile(errorFile) ||
      !tempFile(configFile) || !tempFile(pidFile)) {
    for (const std::string &f : {requestFile, errorFile, configFile, pidFile}) {
      if (!f.empty()) { std::remove(f.c_str()); }
    }
    return hop;
  }
  if (!writeFile(requestFile, body)) {
    for (const std::string &f : {requestFile, errorFile, configFile, pidFile}) {
      std::remove(f.c_str());
    }
    return hop;
  }
  // No -L: a redirect is httppost::httpPostFollow's business, because curl resends
  // every header the caller set - the provider's key included - to whatever host
  // the Location names, and following a hop at a time is the only way to take the
  // key off a hop that leaves the request's origin.
  std::string cmd = "curl -sS --connect-timeout 15";
  // The ceiling and idle bound are enforced by the poll loop below; curl's own
  // --max-time would race the loop and report its generic timeout wording.
  cmd += " -X POST";
  // A JSON body is the common case, but a caller that names its own
  // Content-Type must not end up sending two: the endpoint reads the first and
  // the second is a lie about the body.
  bool hasContentType = false;
  for (const std::string &header : headers) {
    if (httppost::lowerAscii(header.substr(0, header.find(':'))) ==
        "content-type") {
      hasContentType = true;
      break;
    }
  }
  // The headers go in a config file, not in argv: an Authorization header
  // carries the provider's key, and a command line is readable by every user on
  // the machine through ps while the request is in flight. The file is one
  // mkstemp made without a name anyone can guess and it is removed below; the
  // body follows the same rule for the same reason.
  std::string config;
  if (!hasContentType) {
    config += "header = " + configQuote("Content-Type: application/json") + "\n";
  }
  for (const std::string &header : headers) {
    config += "header = " + configQuote(header) + "\n";
  }
  if (!writeFile(configFile, config)) {
    for (const std::string &f : {requestFile, errorFile, configFile, pidFile}) {
      std::remove(f.c_str());
    }
    return hop;
  }
  cmd += " --config " + shellQuote(configFile);
  // The body goes to stdout so it can be read while it arrives; -i puts each
  // response's header block in front of it, and the read loop parses the status
  // and Location out as they stream, withholding a redirect hop's body from the
  // live view.
  cmd += " -H " + shellQuote("Expect:");
  cmd += " -i -N";
  cmd += " --data-binary @" + shellQuote(requestFile);
  cmd += " " + shellQuote(url) + " 2>" + shellQuote(errorFile);
  // The pid of the shell (which execs curl, so it is curl's pid too) lets the
  // read loop kill a transfer its own silence or ceiling bound ends.
  cmd = "echo $$ > " + shellQuote(pidFile) + "; exec " + cmd;

  FILE *pipe = popen(cmd.c_str(), "r");
  if (pipe != nullptr) {
    const int fd = fileno(pipe);
    const auto started = std::chrono::steady_clock::now();
    auto lastActivity = started;
    const auto deadline =
        started + std::chrono::milliseconds(std::max<long>(1, timeoutSeconds) * 1000);
    const auto idleLimit = std::chrono::milliseconds(std::max<long>(0, idleSeconds) * 1000);
    // The shell writes its PID before exec'ing curl, so an abort can kill the
    // process even if cancellation arrives immediately after popen. Wait briefly
    // for that write rather than entering cleanup with no PID to signal.
    int childPid = 0;
    for (int i = 0; i < 200 && childPid == 0; ++i) {
      childPid = readPidFile(pidFile);
      if (childPid == 0) { usleep(1000); }
    }
    std::string abortReason;
    bool headersDone = false;
    bool proxyBlock = false;
    std::string raw;       // bytes not yet parsed as header lines
    long liveStatus = 0;
    std::string liveWhere;
    char buf[4096];
    for (;;) {
      if (cancel != nullptr && cancel->load()) {
        abortReason = "request cancelled";
        break;
      }
      const auto now = std::chrono::steady_clock::now();
      if (timeoutSeconds > 0 && now >= deadline) {
        abortReason = "the reply was still arriving when the " +
                      std::to_string(timeoutSeconds) + " s ceiling ran out";
        break;
      }
      if (idleSeconds > 0 && now - lastActivity >= idleLimit) {
        abortReason = idleFailureText(idleSeconds);
        break;
      }
      const bool bounded = timeoutSeconds > 0 || idleSeconds > 0 || cancel != nullptr;
      struct pollfd pfd;
      pfd.fd = fd;
      pfd.events = POLLIN;
      pfd.revents = 0;
      const int ready = poll(&pfd, 1, bounded ? 500 : -1);
      if (ready < 0) {
        if (errno == EINTR) { continue; }
        break;
      }
      if (ready == 0) { continue; }
      const ssize_t got = read(fd, buf, sizeof buf);
      if (got <= 0) { break; }
      lastActivity = std::chrono::steady_clock::now();
      raw.append(buf, static_cast<size_t>(got));
      if (!headersDone) {
        size_t consume = 0;
        while (!headersDone) {
          const auto nl = raw.find('\n', consume);
          if (nl == std::string::npos) { break; }
          std::string line = raw.substr(consume, nl - consume + 1);
          consume = nl + 1;
          if (line.rfind("HTTP/", 0) == 0) {
            std::istringstream in(line);
            std::string proto;
            in >> proto >> liveStatus;
            liveWhere.clear();
            // A proxy CONNECT block answers 200 Connection established before
            // curl prints the endpoint's own status block.
            const std::string lower = httppost::lowerAscii(line);
            proxyBlock = lower.find("connection established") != std::string::npos;
          } else if (line == "\r\n" || line == "\n") {
            if ((liveStatus >= 100 && liveStatus < 200) || proxyBlock) {
              // An interim block is not the response: discard it and wait for
              // the next status line (redirect hops' bodies stay withheld).
              liveStatus = 0;
              liveWhere.clear();
              proxyBlock = false;
            } else {
              headersDone = true;
            }
          } else {
            const auto colon = line.find(':');
            if (colon != std::string::npos &&
                httppost::lowerAscii(line.substr(0, colon)) == "location") {
              std::string value = line.substr(colon + 1);
              const auto first = value.find_first_not_of(" \t");
              const auto last = value.find_last_not_of(" \t\r\n");
              liveWhere = first == std::string::npos
                              ? std::string()
                              : value.substr(first, last - first + 1);
            }
          }
        }
        if (consume > 0) { raw.erase(0, consume); }
      }
      if (headersDone && !raw.empty()) {
        hop.reply.body.append(raw);
        if (!(liveStatus >= 300 && liveStatus < 400) && onChunk) {
          onChunk(raw);
        }
        raw.clear();
      }
    }
    if (!abortReason.empty()) {
      int pid = readPidFile(pidFile);
      if (pid <= 0) { pid = childPid; }
      // A loaded machine can delay the shell's PID write past the opening wait.
      // Keep polling for it before deciding there is nothing to signal; if the
      // child already exited, the pipe reaches EOF and pclose will return.
      while (pid <= 0) {
        struct pollfd pfd;
        pfd.fd = fd;
        pfd.events = POLLIN;
        pfd.revents = 0;
        const int ready = poll(&pfd, 1, 50);
        pid = readPidFile(pidFile);
        if (pid > 0) { break; }
        if (ready > 0) {
          char drain[64];
          const ssize_t got = read(fd, drain, sizeof drain);
          if (got <= 0) { break; }
        }
      }
      if (pid > 0) { kill(pid, SIGTERM); }
      pclose(pipe);
      hop.reply.status = 0;
      hop.reply.body = abortReason;
      hop.location.clear();
    } else {
      const int exited = pclose(pipe);
      hop.reply.status = liveStatus;
      hop.location = liveWhere;
      // curl prints a status even for a transfer it abandoned: a 200 whose body
      // was cut off by --max-time or a reset exits non-zero, and the half-read
      // document is not the server's answer. Without --fail a 4xx or 5xx exits 0,
      // so the endpoint's own error page still arrives as an answer.
      bool connectTimedOut = false;
      if (exited != 0) {
        if (WIFEXITED(exited) && WEXITSTATUS(exited) == 28 && liveStatus == 0) {
          connectTimedOut = true;
        }
        hop.reply.status = 0;
      }
      if (hop.reply.status == 0) {
        // Nothing answered: the reason is curl's, and it is the only thing the
        // caller can report that is about the failure rather than the server.
        // `--connect-timeout` exits 28 before any header; name it as a failed
        // connection so the retry rule sees a request that never reached the model.
        hop.reply.body = connectTimedOut
                             ? std::string("the request could not be sent (the "
                                           "connection timed out)")
                             : readFile(errorFile);
        hop.location.clear();
      }
    }
  }
  std::remove(requestFile.c_str());
  std::remove(errorFile.c_str());
  std::remove(configFile.c_str());
  std::remove(pidFile.c_str());
  return hop;
}

}  // namespace

HttpPostReply httpPostPlatform(const std::string &url,
                               const std::vector<std::string> &headers,
                               const std::string &body, long timeoutSeconds,
                               long idleSeconds,
                               const HttpPostChunk &onChunk,
                               const std::atomic<bool> *cancel) {
  return httppost::httpPostFollow(
      url, headers, body, timeoutSeconds, idleSeconds,
      [&onChunk, cancel](const std::string &hopUrl,
                 const std::vector<std::string> &hopHeaders,
                 const std::string &hopBody, long remaining, long hopIdle) {
        return pipeOnce(hopUrl, hopHeaders, hopBody, remaining, hopIdle, onChunk,
                        cancel);
      });
}

#endif  // !_WIN32
