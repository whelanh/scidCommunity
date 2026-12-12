#include "security.hpp"

#include <algorithm>
#include <array>
#include <cctype>
#include <fstream>
#include <nlohmann/json.hpp>
#include <random>

namespace scidweb {

namespace {

std::string toLowerAscii(std::string_view s) {
	std::string out(s);
	std::transform(out.begin(), out.end(), out.begin(), [](unsigned char c) {
		return static_cast<char>(std::tolower(c));
	});
	return out;
}

std::string trimAscii(std::string_view s) {
	size_t b = 0;
	while (b < s.size() && std::isspace(static_cast<unsigned char>(s[b]))) ++b;
	size_t e = s.size();
	while (e > b && std::isspace(static_cast<unsigned char>(s[e - 1]))) --e;
	return std::string(s.substr(b, e - b));
}

bool constantTimeEquals(std::string_view a, std::string_view b) {
	if (a.size() != b.size()) return false;
	unsigned char diff = 0;
	for (size_t i = 0; i < a.size(); ++i) {
		diff |= static_cast<unsigned char>(a[i]) ^ static_cast<unsigned char>(b[i]);
	}
	return diff == 0;
}

struct ParsedAuthority {
	bool valid = false;
	std::string hostOnly;   // lowercase bare host (without brackets or port)
	std::string authority;  // lowercase host[:port] (with brackets if IPv6)
};

ParsedAuthority parseAuthority(std::string_view raw) {
	ParsedAuthority out;
	std::string s = toLowerAscii(trimAscii(raw));
	if (s.empty()) return out;
	for (unsigned char c : s) {
		if (std::isspace(c) || c == '/' || c == '?' || c == '#' || c == '@') {
			return out;
		}
	}

	out.authority = s;
	if (s.front() == '[') {
		auto close = s.find(']');
		if (close == std::string::npos || close <= 1) return ParsedAuthority{};
		out.hostOnly = s.substr(1, close - 1);
		if (close + 1 < s.size()) {
			if (s[close + 1] != ':' || close + 2 >= s.size()) {
				return ParsedAuthority{};
			}
			for (size_t i = close + 2; i < s.size(); ++i) {
				if (!std::isdigit(static_cast<unsigned char>(s[i]))) {
					return ParsedAuthority{};
				}
			}
		}
		out.valid = true;
		return out;
	}

	auto colon = s.find(':');
	if (colon == std::string::npos) {
		out.hostOnly = s;
		out.valid = true;
		return out;
	}
	// Reject multiple colons without brackets
	if (s.find(':', colon + 1) != std::string::npos || colon == 0 ||
	    colon + 1 >= s.size()) {
		return ParsedAuthority{};
	}
	for (size_t i = colon + 1; i < s.size(); ++i) {
		if (!std::isdigit(static_cast<unsigned char>(s[i]))) {
			return ParsedAuthority{};
		}
	}
	out.hostOnly = s.substr(0, colon);
	out.valid = true;
	return out;
}

struct ParsedOrigin {
	bool valid = false;
	std::string normalized; // scheme://host[:port] lowercase
	ParsedAuthority auth;
};

ParsedOrigin parseOrigin(std::string_view raw) {
	ParsedOrigin out;
	std::string s = toLowerAscii(trimAscii(raw));
	std::string_view rest;
	std::string scheme;
	if (s.rfind("http://", 0) == 0) {
		scheme = "http://";
		rest = std::string_view(s).substr(7);
	} else if (s.rfind("https://", 0) == 0) {
		scheme = "https://";
		rest = std::string_view(s).substr(8);
	} else {
		return out;
	}
	auto auth = parseAuthority(rest);
	if (!auth.valid) return out;
	out.valid = true;
	out.normalized = scheme + auth.authority;
	out.auth = std::move(auth);
	return out;
}

bool isLoopbackName(std::string_view hostOnly) {
	return hostOnly == "127.0.0.1" || hostOnly == "localhost" ||
	       hostOnly == "::1";
}

void sendForbidden(httplib::Response& res, const std::string& msg) {
	res.status = 403;
	res.set_content(nlohmann::json{{"error", msg}}.dump(),
	                "application/json; charset=utf-8");
}

std::string htmlEscapeAttr(std::string_view s) {
	std::string out;
	out.reserve(s.size());
	for (char c : s) {
		switch (c) {
		case '&': out += "&amp;"; break;
		case '"': out += "&quot;"; break;
		case '\'': out += "&#39;"; break;
		case '<': out += "&lt;"; break;
		case '>': out += "&gt;"; break;
		default: out += c; break;
		}
	}
	return out;
}

} // namespace

std::string generateSessionToken() {
	std::array<unsigned char, 32> bytes{};
	bool ok = false;
	std::ifstream urandom("/dev/urandom", std::ios::binary);
	if (urandom) {
		urandom.read(reinterpret_cast<char*>(bytes.data()),
		             static_cast<std::streamsize>(bytes.size()));
		ok = urandom.gcount() == static_cast<std::streamsize>(bytes.size());
	}
	if (!ok) {
		std::random_device rd;
		for (auto& b : bytes) {
			b = static_cast<unsigned char>(rd() & 0xFFu);
		}
	}

	static constexpr char kHex[] = "0123456789abcdef";
	std::string hex;
	hex.reserve(bytes.size() * 2);
	for (unsigned char b : bytes) {
		hex.push_back(kHex[(b >> 4) & 0x0F]);
		hex.push_back(kHex[b & 0x0F]);
	}
	return hex;
}

std::string injectMetaToken(const std::string& html, std::string_view token) {
	if (token.empty()) return html;
	const std::string meta =
	    "<meta name=\"scid-web-token\" content=\"" + htmlEscapeAttr(token) + "\" />";

	const std::string lower = toLowerAscii(html);
	auto pos = lower.find("</head>");
	if (pos != std::string::npos) {
		std::string out;
		out.reserve(html.size() + meta.size() + 8);
		out.append(html, 0, pos);
		out.append("  ");
		out.append(meta);
		out.append("\n");
		out.append(html, pos, html.size() - pos);
		return out;
	}
	return meta + "\n" + html;
}

SecurityGuard::SecurityGuard(const ServerConfig& cfg)
    : bindHost_(toLowerAscii(trimAscii(cfg.host))),
      authToken_(cfg.authToken) {
	if (bindHost_ != "0.0.0.0" && bindHost_ != "::" && bindHost_ != "[::]" &&
	    !bindHost_.empty()) {
		std::string normBind = bindHost_;
		if (normBind.find(':') != std::string::npos && normBind.front() != '[') {
			normBind = "[" + normBind + "]";
		}
		auto parsed = parseAuthority(normBind);
		if (parsed.valid) {
			allowedHosts_.push_back(parsed.hostOnly);
		}
	}
	for (const auto& h : cfg.allowedHosts) {
		auto parsed = parseAuthority(h);
		if (parsed.valid) {
			allowedHosts_.push_back(parsed.authority);
			if (parsed.authority != parsed.hostOnly) {
				allowedHosts_.push_back(parsed.hostOnly);
			}
		}
	}
	for (const auto& o : cfg.allowedOrigins) {
		auto parsed = parseOrigin(o);
		if (parsed.valid) {
			allowedOrigins_.push_back(parsed.normalized);
		}
	}
}

bool SecurityGuard::isAllowedHost(std::string_view hostHeader) const {
	auto parsed = parseAuthority(hostHeader);
	if (!parsed.valid) return false;
	if (isLoopbackName(parsed.hostOnly)) {
		return true;
	}
	for (const auto& allowed : allowedHosts_) {
		if (parsed.authority == allowed || parsed.hostOnly == allowed) {
			return true;
		}
	}
	return false;
}

bool SecurityGuard::isAllowedOrigin(std::string_view originHeader,
                                    std::string_view hostHeader) const {
	auto origin = parseOrigin(originHeader);
	if (!origin.valid) return false;

	for (const auto& allowed : allowedOrigins_) {
		if (origin.normalized == allowed) {
			return true;
		}
	}

	auto host = parseAuthority(hostHeader);
	if (!host.valid) return false;
	return origin.auth.authority == host.authority;
}

bool SecurityGuard::hasValidToken(const httplib::Request& req) const {
	if (authToken_.empty()) return true;

	if (req.has_header("X-Scid-Token")) {
		if (constantTimeEquals(trimAscii(req.get_header_value("X-Scid-Token")),
		                       authToken_)) {
			return true;
		}
	}

	if (req.has_header("Authorization")) {
		std::string auth = trimAscii(req.get_header_value("Authorization"));
		if (auth.size() > 7 && toLowerAscii(std::string_view(auth).substr(0, 7)) == "bearer ") {
			if (constantTimeEquals(trimAscii(std::string_view(auth).substr(7)),
			                       authToken_)) {
				return true;
			}
		}
	}

	// Browser EventSource cannot send custom headers; accept ?token= on the
	// read-only SSE endpoint only.
	if (req.method == "GET" && req.path == "/api/v1/engine/stream" &&
	    req.has_param("token")) {
		if (constantTimeEquals(req.get_param_value("token"), authToken_)) {
			return true;
		}
	}

	return false;
}

bool SecurityGuard::authorizeHostAndFetchMetadata(
    const httplib::Request& req, httplib::Response& res,
    bool allowTopLevelNavigation) const {
	if (!req.has_header("Host")) {
		sendForbidden(res, "Missing Host header");
		return false;
	}
	const std::string hostHeader = req.get_header_value("Host");
	if (!isAllowedHost(hostHeader)) {
		sendForbidden(res, "Forbidden Host header");
		return false;
	}

	const bool originInAllowlist =
	    req.has_header("Origin") && [&]() {
		    auto origin = parseOrigin(req.get_header_value("Origin"));
		    if (!origin.valid) return false;
		    return std::find(allowedOrigins_.begin(), allowedOrigins_.end(),
		                     origin.normalized) != allowedOrigins_.end();
	    }();

	if (req.has_header("Sec-Fetch-Site")) {
		const std::string sfs =
		    toLowerAscii(trimAscii(req.get_header_value("Sec-Fetch-Site")));
		if (sfs == "cross-site" && !originInAllowlist) {
			// Standard Fetch Metadata Resource Isolation Policy: allow top-level
			// GET document navigations on static bootstrap routes (e.g., clicking
			// a link from a dashboard, note, or chat), while continuing to block
			// cross-site subresources, iframes, fetch/XHR, POST forms, and all
			// /api/* calls.
			const bool isTopLevelDocumentNav =
			    allowTopLevelNavigation && req.method == "GET" &&
			    req.has_header("Sec-Fetch-Mode") &&
			    toLowerAscii(trimAscii(req.get_header_value("Sec-Fetch-Mode"))) ==
			        "navigate" &&
			    req.has_header("Sec-Fetch-Dest") &&
			    toLowerAscii(trimAscii(req.get_header_value("Sec-Fetch-Dest"))) ==
			        "document";
			if (!isTopLevelDocumentNav) {
				sendForbidden(res, "Cross-site request blocked");
				return false;
			}
		}
	}

	if (req.has_header("Origin")) {
		if (!isAllowedOrigin(req.get_header_value("Origin"), hostHeader)) {
			sendForbidden(res, "Forbidden Origin header");
			return false;
		}
	}

	return true;
}

bool SecurityGuard::authorizeStatic(const httplib::Request& req,
                                    httplib::Response& res) const {
	return authorizeHostAndFetchMetadata(req, res, /*allowTopLevelNavigation=*/true);
}

bool SecurityGuard::authorize(const httplib::Request& req,
                              httplib::Response& res) const {
	if (!authorizeHostAndFetchMetadata(req, res, /*allowTopLevelNavigation=*/false)) {
		return false;
	}

	// Health probe is unauthenticated (safe read-only status check), still Host/Origin checked above.
	if (req.method == "GET" && req.path == "/api/v1/health") {
		return true;
	}

	if (!hasValidToken(req)) {
		sendForbidden(res, "Missing or invalid session token");
		return false;
	}

	return true;
}

} // namespace scidweb
