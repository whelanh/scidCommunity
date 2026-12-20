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
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <sstream>
#include <string>
#include <unistd.h>
#include <vector>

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

// A file only this process knows the name of, for the request body and for the
// reply. Returns false when the file cannot be created.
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
httppost::Hop pipeOnce(const std::string &url,
                       const std::vector<std::string> &headers,
                       const std::string &body, long timeoutSeconds,
                       long idleSeconds) {
  httppost::Hop hop;
  std::string requestFile;
  std::string replyFile;
  std::string errorFile;
  std::string configFile;
  if (!tempFile(requestFile) || !tempFile(replyFile) || !tempFile(errorFile) ||
      !tempFile(configFile)) {
    for (const std::string &f : {requestFile, replyFile, errorFile, configFile}) {
      if (!f.empty()) { std::remove(f.c_str()); }
    }
    return hop;
  }
  if (!writeFile(requestFile, body)) {
    for (const std::string &f : {requestFile, replyFile, errorFile, configFile}) {
      std::remove(f.c_str());
    }
    return hop;
  }
  // No -L: a redirect is httppost::httpPostFollow's business, because curl resends
  // every header the caller set - the provider's key included - to whatever host
  // the Location names, and following a hop at a time is the only way to take the
  // key off a hop that leaves the request's origin.
  std::string cmd = "curl -sS --connect-timeout 15";
  // 0 is no limit: the whole-request ceiling is left off the command line.
  if (timeoutSeconds > 0) {
    cmd += " --max-time " + std::to_string(timeoutSeconds);
  }
  // The idle bound: curl aborts a transfer that receives less than one byte
  // per second for idleSeconds, resetting on every byte it reads.
  if (idleSeconds > 0) {
    cmd += " --speed-limit 1 --speed-time " + std::to_string(idleSeconds);
  }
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
    for (const std::string &f : {requestFile, replyFile, errorFile, configFile}) {
      std::remove(f.c_str());
    }
    return hop;
  }
  cmd += " --config " + shellQuote(configFile);
  // The status, and where the answer said to go next: %{redirect_url} is curl's
  // own resolution of the Location, and empty when there was none.
  cmd += " -o " + shellQuote(replyFile) + " -w '%{http_code} %{redirect_url}'";
  cmd += " --data-binary @" + shellQuote(requestFile);
  cmd += " " + shellQuote(url) + " 2>" + shellQuote(errorFile);

  FILE *pipe = popen(cmd.c_str(), "r");
  if (pipe != nullptr) {
    std::string said;
    char buf[64];
    size_t got;
    while ((got = fread(buf, 1, sizeof buf, pipe)) > 0) {
      said.append(buf, got);
    }
    const int exited = pclose(pipe);
    // curl writes the code it asked for, a space and the redirect target, and
    // nothing else on stdout; 000 is "no response", which is what a transport
    // failure leaves.
    const auto space = said.find(' ');
    hop.reply.status =
        static_cast<long>(std::strtol(said.substr(0, space).c_str(), nullptr, 10));
    if (space != std::string::npos) {
      hop.location = said.substr(space + 1);
      while (!hop.location.empty() &&
             (hop.location.back() == '\n' || hop.location.back() == '\r')) {
        hop.location.pop_back();
      }
    }
    hop.reply.body = readFile(replyFile);
    // curl prints %{http_code} even for a transfer it abandoned: a 200 whose body
    // was cut off by --max-time or a reset exits non-zero, and the half-read
    // document is not the server's answer. Without --fail a 4xx or 5xx exits 0,
    // so the endpoint's own error page still arrives as an answer.
    if (exited != 0) {
      hop.reply.status = 0;
    }
    if (hop.reply.status == 0) {
      // Nothing answered: the reason is curl's, and it is the only thing the
      // caller can report that is about the failure rather than the server.
      hop.reply.body = readFile(errorFile);
      // curl exit 28 --speed-time says "Operation too slow": name the idle
      // bound the way the other two transports do.
      if (idleSeconds > 0 &&
          hop.reply.body.find("Operation too slow") != std::string::npos) {
        hop.reply.body = idleFailureText(idleSeconds);
      }
      hop.location.clear();
    }
  }
  std::remove(requestFile.c_str());
  std::remove(replyFile.c_str());
  std::remove(errorFile.c_str());
  std::remove(configFile.c_str());
  return hop;
}

}  // namespace

HttpPostReply httpPostPlatform(const std::string &url,
                               const std::vector<std::string> &headers,
                               const std::string &body, long timeoutSeconds,
                               long idleSeconds) {
  return httppost::httpPostFollow(
      url, headers, body, timeoutSeconds, idleSeconds,
      [](const std::string &hopUrl, const std::vector<std::string> &hopHeaders,
         const std::string &hopBody, long remaining, long hopIdle) {
        return pipeOnce(hopUrl, hopHeaders, hopBody, remaining, hopIdle);
      });
}

#endif  // !_WIN32
