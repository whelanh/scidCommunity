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

#if !defined(_WIN32)

#include <cstdio>

// No system HTTP client here, and the Tcl that ships with the app has no TLS
// module, so the fetch stays a curl pipe. It runs on a worker thread, so it
// costs the board nothing.
std::string cloudEvalFetchPlatform(const std::string &url) {
  std::string body;
  std::string cmd = "curl -s --max-time 10 -H \"Accept: */*\" \"" + url + "\"";
  FILE *pipe = popen(cmd.c_str(), "r");
  if (pipe != nullptr) {
    char buf[4096];
    size_t got;
    while ((got = fread(buf, 1, sizeof buf, pipe)) > 0) {
      body.append(buf, got);
    }
    const bool readFailed = ferror(pipe) != 0;
    const int status = pclose(pipe);
    // A transfer that timed out after a complete PV object is still a failed
    // transfer: do not hand the caller a truncated document.
    if (readFailed || status != 0) {
      body.clear();
    }
  }
  return body;
}

#endif  // !_WIN32
