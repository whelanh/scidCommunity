#pragma once

#include "config.hpp"
#include <httplib.h>
#include <string>
#include <string_view>

namespace scidweb {

/// Generate a cryptographically random 64-hex-character session token.
std::string generateSessionToken();

/// Inject <meta name="scid-web-token" content="..."> into index.html for same-origin SPA bootstrap.
std::string injectMetaToken(const std::string& html, std::string_view token);

/// Enforces Host (anti-DNS-rebinding), Origin / Sec-Fetch-Site (anti-CSRF),
/// and per-session Bearer / X-Scid-Token authentication on /api/* routes.
class SecurityGuard {
public:
	explicit SecurityGuard(const ServerConfig& cfg);

	/// Validate an incoming API request. Returns true if allowed; on false,
	/// populates `res` with 403 JSON error.
	bool authorize(const httplib::Request& req, httplib::Response& res) const;

	/// Validate Host / Sec-Fetch-Site / Origin on static HTML bootstrap routes
	/// (without requiring a session token).
	bool authorizeStatic(const httplib::Request& req,
	                     httplib::Response& res) const;

private:
	bool authorizeHostAndFetchMetadata(const httplib::Request& req,
	                                   httplib::Response& res,
	                                   bool allowTopLevelNavigation) const;
	bool isAllowedHost(std::string_view hostHeader) const;
	bool isAllowedOrigin(std::string_view originHeader,
	                     std::string_view hostHeader) const;
	bool hasValidToken(const httplib::Request& req) const;

	std::string bindHost_;
	std::string authToken_;
	std::vector<std::string> allowedHosts_;
	std::vector<std::string> allowedOrigins_;
};

} // namespace scidweb
