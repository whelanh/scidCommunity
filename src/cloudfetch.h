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

#ifndef SCID_CLOUDFETCH_H
#define SCID_CLOUDFETCH_H

#include <string>

/**
 * cloudEvalFetchPlatform() - fetch a URL with the platform's own means.
 * @param url: the http:// or https:// URL to fetch
 *
 * Used when libcurl is not part of the build: WinHTTP on Windows, and the curl
 * pipe everywhere else. Returns the response body, or an empty string.
 *
 * The call blocks, so it belongs on a worker thread (see sc_cloudEval).
 */
std::string cloudEvalFetchPlatform(const std::string &url);

#endif
