#include "routes.hpp"

#include <limits>
#include <nlohmann/json.hpp>

namespace scidweb {

namespace {

void sendJson(httplib::Response& res, int status, const nlohmann::json& body) {
	res.status = status;
	res.set_content(body.dump(), "application/json; charset=utf-8");
}

void sendError(httplib::Response& res, int status, const std::string& msg) {
	sendJson(res, status, {{"error", msg}});
}

std::optional<nlohmann::json> parseBody(const httplib::Request& req,
                                        httplib::Response& res) {
	try {
		if (req.body.empty()) return nlohmann::json::object();
		auto parsed = nlohmann::json::parse(req.body);
		if (!parsed.is_object()) {
			sendError(res, 400, "Invalid JSON body: expected a JSON object");
			return std::nullopt;
		}
		return parsed;
	} catch (const std::exception& e) {
		sendError(res, 400, std::string("Invalid JSON body: ") + e.what());
		return std::nullopt;
	}
}

bool parsePathInt(const std::string& raw, int& out, httplib::Response& res) {
	try {
		size_t pos = 0;
		long v = std::stol(raw, &pos);
		if (pos != raw.size() || v < std::numeric_limits<int>::min() ||
		    v > std::numeric_limits<int>::max()) {
			sendError(res, 400, "Invalid integer path parameter");
			return false;
		}
		out = static_cast<int>(v);
		return true;
	} catch (...) {
		sendError(res, 400, "Invalid integer path parameter");
		return false;
	}
}

bool parsePathUInt32(const std::string& raw, uint32_t& out,
                     httplib::Response& res) {
	try {
		size_t pos = 0;
		unsigned long v = std::stoul(raw, &pos);
		if (pos != raw.size() || v > std::numeric_limits<uint32_t>::max()) {
			sendError(res, 400, "Invalid unsigned integer path parameter");
			return false;
		}
		out = static_cast<uint32_t>(v);
		return true;
	} catch (...) {
		sendError(res, 400, "Invalid unsigned integer path parameter");
		return false;
	}
}

int parseIntParam(const httplib::Request& req, const std::string& key,
                  int defaultVal) {
	if (!req.has_param(key)) return defaultVal;
	try {
		return std::stoi(req.get_param_value(key));
	} catch (...) {
		return defaultVal;
	}
}

size_t parseSizeParam(const httplib::Request& req, const std::string& key,
                      size_t defaultVal) {
	if (!req.has_param(key)) return defaultVal;
	try {
		return static_cast<size_t>(std::stoull(req.get_param_value(key)));
	} catch (...) {
		return defaultVal;
	}
}

} // namespace

void registerRoutes(httplib::Server& server, BaseManager& bases,
                    BookManager& books, UciManager& uci,
                    const SecurityGuard* security) {
	if (security != nullptr) {
		server.set_pre_routing_handler(
		    [security](const httplib::Request& req, httplib::Response& res) {
			    if (req.path.rfind("/api/", 0) == 0) {
				    if (!security->authorize(req, res)) {
					    return httplib::Server::HandlerResponse::Handled;
				    }
			    }
			    return httplib::Server::HandlerResponse::Unhandled;
		    });
	}

	// Health
	server.Get("/api/v1/health", [&](const httplib::Request&, httplib::Response& res) {
		sendJson(res, 200, {
		    {"status", "ok"},
		    {"version", SCID_WEB_VERSION},
		    {"ecoLoaded", bases.ecoLoaded()},
		    {"openBases", bases.openBaseCount()},
		});
	});

	// Catalog: databases
	server.Get("/api/v1/catalog/databases", [&](const httplib::Request&, httplib::Response& res) {
		auto entries = bases.catalog();
		nlohmann::json arr = nlohmann::json::array();
		for (const auto& e : entries) {
			arr.push_back({
			    {"id", e.id},
			    {"name", e.name},
			    {"codec", e.codec},
			    {"sizeBytes", e.sizeBytes},
			});
		}
		sendJson(res, 200, {{"databases", std::move(arr)}});
	});

	// Catalog: books
	server.Get("/api/v1/catalog/books", [&](const httplib::Request&, httplib::Response& res) {
		auto entries = books.catalog();
		nlohmann::json arr = nlohmann::json::array();
		for (const auto& e : entries) {
			arr.push_back({
			    {"id", e.id},
			    {"name", e.name},
			    {"category", e.category},
			    {"sizeBytes", e.sizeBytes},
			});
		}
		sendJson(res, 200, {{"books", std::move(arr)}});
	});

	// Engines list
	server.Get("/api/v1/engines", [&](const httplib::Request&, httplib::Response& res) {
		sendJson(res, 200, {{"engines", uci.listEngines()}});
	});

	// Open bases list
	server.Get("/api/v1/bases", [&](const httplib::Request&, httplib::Response& res) {
		sendJson(res, 200, {{"bases", bases.listOpenBases()}});
	});

	// Open a database
	server.Post("/api/v1/bases/open", [&](const httplib::Request& req, httplib::Response& res) {
		auto body = parseBody(req, res);
		if (!body) return;
		std::string relPath;
		try {
			relPath = body->value("path", "");
		} catch (const nlohmann::json::exception& e) {
			sendError(res, 400, std::string("Invalid request body: ") + e.what());
			return;
		}
		if (relPath.empty()) {
			sendError(res, 400, "Missing 'path'");
			return;
		}
		std::string err;
		int status = 200;
		auto out = bases.openBase(relPath, err, status);
		if (out.is_null()) {
			sendError(res, status, err);
			return;
		}
		sendJson(res, status, out);
	});

	// Close a database
	server.Post(R"(/api/v1/bases/(\d+)/close)", [&](const httplib::Request& req, httplib::Response& res) {
		int baseId = 0;
		if (!parsePathInt(req.matches[1], baseId, res)) return;
		std::string err;
		if (!bases.closeBase(baseId, err)) {
			sendError(res, 404, err);
			return;
		}
		sendJson(res, 200, {{"closed", baseId}});
	});

	// Windowed games list
	server.Get(R"(/api/v1/bases/(\d+)/games)", [&](const httplib::Request& req, httplib::Response& res) {
		int baseId = 0;
		if (!parsePathInt(req.matches[1], baseId, res)) return;
		std::string filterId = req.has_param("filterId") ? req.get_param_value("filterId") : "dbfilter";
		std::string sort = req.has_param("sort") ? req.get_param_value("sort") : "N+";
		size_t start = parseSizeParam(req, "start", 0);
		size_t count = parseSizeParam(req, "count", 100);

		std::string err;
		int status = 200;
		auto out = bases.listGames(baseId, filterId, sort, start, count, err, status);
		if (out.is_null()) {
			sendError(res, status, err);
			return;
		}
		sendJson(res, status, out);
	});

	// Decode single game (1-based gameNum)
	server.Get(R"(/api/v1/bases/(\d+)/games/(\d+))", [&](const httplib::Request& req, httplib::Response& res) {
		int baseId = 0;
		uint32_t gnum = 0;
		if (!parsePathInt(req.matches[1], baseId, res) ||
		    !parsePathUInt32(req.matches[2], gnum, res)) {
			return;
		}
		std::string err;
		int status = 200;
		auto out = bases.getGame(baseId, gnum, err, status);
		if (out.is_null()) {
			sendError(res, status, err);
			return;
		}
		sendJson(res, status, out);
	});

	// Save (replace or append) a game in PGN format to a writable database
	server.Post(R"(/api/v1/bases/(\d+)/games/save)", [&](const httplib::Request& req, httplib::Response& res) {
		int baseId = 0;
		if (!parsePathInt(req.matches[1], baseId, res)) return;
		auto body = parseBody(req, res);
		if (!body) return;

		uint32_t gameNum = 0;
		std::string pgn;
		try {
			if (body->contains("gameNum") && !(*body)["gameNum"].is_null()) {
				const auto& gn = (*body)["gameNum"];
				if (gn.is_number_unsigned()) {
					uint64_t v = gn.get<uint64_t>();
					if (v > std::numeric_limits<uint32_t>::max()) {
						sendError(res, 400, "Invalid 'gameNum'");
						return;
					}
					gameNum = static_cast<uint32_t>(v);
				} else if (gn.is_number_integer()) {
					int64_t v = gn.get<int64_t>();
					if (v < 0 ||
					    v > static_cast<int64_t>(std::numeric_limits<uint32_t>::max())) {
						sendError(res, 400, "Invalid 'gameNum'");
						return;
					}
					gameNum = static_cast<uint32_t>(v);
				} else {
					sendError(res, 400, "Invalid 'gameNum'");
					return;
				}
			}
			pgn = body->value("pgn", "");
		} catch (const nlohmann::json::exception& e) {
			sendError(res, 400, std::string("Invalid request body: ") + e.what());
			return;
		}
		if (pgn.empty()) {
			sendError(res, 400, "Missing 'pgn'");
			return;
		}
		std::string err;
		int status = 200;
		auto out = bases.saveGame(baseId, gameNum, pgn, err, status);
		if (out.is_null()) {
			sendError(res, status, err);
			return;
		}
		sendJson(res, status, out);
	});

	// Header search
	server.Post(R"(/api/v1/bases/(\d+)/search/header)", [&](const httplib::Request& req, httplib::Response& res) {
		int baseId = 0;
		if (!parsePathInt(req.matches[1], baseId, res)) return;
		auto body = parseBody(req, res);
		if (!body) return;

		std::string sessionId;
		HeaderSearchQuery q;
		try {
			sessionId = body->value("sessionId", "default");
			q.player = body->value("player", "");
			q.white = body->value("white", "");
			q.black = body->value("black", "");
			q.event = body->value("event", "");
			q.site = body->value("site", "");
			q.round = body->value("round", "");
			q.dateMin = body->value("dateMin", "");
			q.dateMax = body->value("dateMax", "");
			q.eloMin = body->value("eloMin", 0);
			q.eloMax = body->value("eloMax", 0);
			q.weloMin = body->value("weloMin", 0);
			q.weloMax = body->value("weloMax", 0);
			q.beloMin = body->value("beloMin", 0);
			q.beloMax = body->value("beloMax", 0);
			q.ecoMin = body->value("ecoMin", "");
			q.ecoMax = body->value("ecoMax", "");
			q.result = body->value("result", "");
			q.flags = body->value("flags", "");
			q.filterOp = body->value("filterOp", "RESET");
		} catch (const nlohmann::json::exception& e) {
			sendError(res, 400, std::string("Invalid request body: ") + e.what());
			return;
		}

		std::string err;
		int status = 200;
		auto out = bases.searchHeader(baseId, sessionId, q, err, status);
		if (out.is_null()) {
			sendError(res, status, err);
			return;
		}
		sendJson(res, status, out);
	});

	// Position / board search
	server.Post(R"(/api/v1/bases/(\d+)/search/position)", [&](const httplib::Request& req, httplib::Response& res) {
		int baseId = 0;
		if (!parsePathInt(req.matches[1], baseId, res)) return;
		auto body = parseBody(req, res);
		if (!body) return;

		std::string sessionId;
		PositionSearchQuery q;
		try {
			sessionId = body->value("sessionId", "default");
			q.fen = body->value("fen", "");
			if (q.fen.empty()) {
				sendError(res, 400, "Missing 'fen'");
				return;
			}
			q.searchType = body->value("searchType", "exact");
			q.inVariations = body->value("inVariations", false);
			q.ignoreColors = body->value("ignoreColors", false);
			q.filterOp = body->value("filterOp", "RESET");
		} catch (const nlohmann::json::exception& e) {
			sendError(res, 400, std::string("Invalid request body: ") + e.what());
			return;
		}

		std::string err;
		int status = 200;
		auto out = bases.searchPosition(baseId, sessionId, q, err, status);
		if (out.is_null()) {
			sendError(res, status, err);
			return;
		}
		sendJson(res, status, out);
	});

	// Material & piece pattern search
	server.Post(R"(/api/v1/bases/(\d+)/search/material)", [&](const httplib::Request& req, httplib::Response& res) {
		int baseId = 0;
		if (!parsePathInt(req.matches[1], baseId, res)) return;
		auto body = parseBody(req, res);
		if (!body) return;

		std::string sessionId;
		MaterialSearchQuery q;
		try {
			sessionId = body->value("sessionId", "default");
			q.wqMin = body->value("wqMin", 0);
			q.wqMax = body->value("wqMax", 9);
			q.bqMin = body->value("bqMin", 0);
			q.bqMax = body->value("bqMax", 9);
			q.wrMin = body->value("wrMin", 0);
			q.wrMax = body->value("wrMax", 10);
			q.brMin = body->value("brMin", 0);
			q.brMax = body->value("brMax", 10);
			q.wbMin = body->value("wbMin", 0);
			q.wbMax = body->value("wbMax", 10);
			q.bbMin = body->value("bbMin", 0);
			q.bbMax = body->value("bbMax", 10);
			q.wnMin = body->value("wnMin", 0);
			q.wnMax = body->value("wnMax", 10);
			q.bnMin = body->value("bnMin", 0);
			q.bnMax = body->value("bnMax", 10);
			q.wpMin = body->value("wpMin", 0);
			q.wpMax = body->value("wpMax", 8);
			q.bpMin = body->value("bpMin", 0);
			q.bpMax = body->value("bpMax", 8);
			q.minMove = body->value("minMove", 1);
			q.maxMove = body->value("maxMove", 999);
			q.matchLength = body->value("matchLength", 1);
			q.bishops = body->value("bishops", "any");
			q.diffMin = body->value("diffMin", -40);
			q.diffMax = body->value("diffMax", 40);
			q.ignoreColors = body->value("ignoreColors", false);
			q.filterOp = body->value("filterOp", "RESET");
			if (body->contains("patterns") && (*body)["patterns"].is_array()) {
				for (const auto& item : (*body)["patterns"]) {
					if (!item.is_object()) {
						sendError(res, 400, "Invalid pattern entry in 'patterns'");
						return;
					}
					MaterialPatternSpec spec;
					spec.piece = item.value("piece", "");
					spec.file = item.value("file", "");
					spec.rank = item.value("rank", "");
					spec.exclude = item.value("exclude", false);
					if (!spec.piece.empty()) {
						q.patterns.push_back(std::move(spec));
					}
				}
			}
		} catch (const nlohmann::json::exception& e) {
			sendError(res, 400, std::string("Invalid request body: ") + e.what());
			return;
		}

		std::string err;
		int status = 200;
		auto out = bases.searchMaterial(baseId, sessionId, q, err, status);
		if (out.is_null()) {
			sendError(res, status, err);
			return;
		}
		sendJson(res, status, out);
	});

	// Reset header filter
	server.Post(R"(/api/v1/bases/(\d+)/search/reset)", [&](const httplib::Request& req, httplib::Response& res) {
		int baseId = 0;
		if (!parsePathInt(req.matches[1], baseId, res)) return;
		auto body = parseBody(req, res);
		if (!body) return;
		std::string sessionId;
		try {
			sessionId = body->value("sessionId", "default");
		} catch (const nlohmann::json::exception& e) {
			sendError(res, 400, std::string("Invalid request body: ") + e.what());
			return;
		}
		std::string err;
		int status = 200;
		auto out = bases.resetFilter(baseId, sessionId, err, status);
		if (out.is_null()) {
			sendError(res, status, err);
			return;
		}
		sendJson(res, status, out);
	});

	// NameBase autocomplete suggestions (player / event / site / round)
	server.Get(R"(/api/v1/bases/(\d+)/names)", [&](const httplib::Request& req, httplib::Response& res) {
		int baseId = 0;
		if (!parsePathInt(req.matches[1], baseId, res)) return;
		std::string type = req.has_param("type") ? req.get_param_value("type") : "player";
		std::string q = req.has_param("q") ? req.get_param_value("q") : "";
		size_t limit = parseSizeParam(req, "limit", 15);
		std::string err;
		int status = 200;
		auto out = bases.suggestNames(baseId, type, q, limit, err, status);
		if (out.is_null()) {
			sendError(res, status, err);
			return;
		}
		sendJson(res, status, out);
	});

	// Opening Tree query
	server.Post(R"(/api/v1/bases/(\d+)/tree)", [&](const httplib::Request& req, httplib::Response& res) {
		int baseId = 0;
		if (!parsePathInt(req.matches[1], baseId, res)) return;
		auto body = parseBody(req, res);
		if (!body) return;

		std::string fen, sessionId, headerFilterId, sortBy;
		uint64_t reqId = 0;
		bool applyToFilter = false;
		try {
			fen = body->value("fen", "");
			if (fen.empty()) {
				sendError(res, 400, "Missing 'fen'");
				return;
			}
			sessionId = body->value("sessionId", "default");
			reqId = body->value("reqId", uint64_t(0));
			headerFilterId = body->value("filterId", "");
			sortBy = body->value("sort", "frequency");
			applyToFilter = body->value("applyToFilter", false);
		} catch (const nlohmann::json::exception& e) {
			sendError(res, 400, std::string("Invalid request body: ") + e.what());
			return;
		}

		std::string err;
		int status = 200;
		auto out = bases.queryTree(baseId, fen, sessionId, reqId, headerFilterId,
		                           sortBy, applyToFilter, err, status);
		if (out.is_null()) {
			sendError(res, status, err);
			return;
		}
		sendJson(res, status, out);
	});

	// ECO lookup
	server.Get("/api/v1/eco", [&](const httplib::Request& req, httplib::Response& res) {
		if (!req.has_param("fen")) {
			sendError(res, 400, "Missing 'fen' query param");
			return;
		}
		std::string err;
		auto out = bases.lookupEco(req.get_param_value("fen"), err);
		if (out.is_null()) {
			sendError(res, 400, err);
			return;
		}
		sendJson(res, 200, out);
	});

	// Polyglot book moves
	server.Get("/api/v1/books/moves", [&](const httplib::Request& req, httplib::Response& res) {
		if (!req.has_param("book") || !req.has_param("fen")) {
			sendError(res, 400, "Missing 'book' or 'fen' query param");
			return;
		}
		std::string err;
		auto out = books.queryMoves(req.get_param_value("book"),
		                            req.get_param_value("fen"), err);
		if (out.is_null()) {
			sendError(res, 404, err);
			return;
		}
		sendJson(res, 200, out);
	});

	// Engine SSE stream
	server.Get("/api/v1/engine/stream", [&](const httplib::Request& req, httplib::Response& res) {
		std::string sessionId = req.has_param("sessionId")
		                            ? req.get_param_value("sessionId")
		                            : "default";
		auto lease = uci.openStream(sessionId);
		auto idleTicks = std::make_shared<int>(0);
		auto sentInitialState = std::make_shared<bool>(false);
		res.set_header("Cache-Control", "no-cache");
		res.set_header("Connection", "keep-alive");
		res.set_header("X-Accel-Buffering", "no");

		res.set_chunked_content_provider(
		    "text/event-stream",
		    [&uci, lease, idleTicks, sentInitialState](size_t, httplib::DataSink& sink) {
			    if (!lease) {
				    sink.done();
				    return false;
			    }
			    if (!*sentInitialState) {
				    *sentInitialState = true;
				    std::string chunk = "event: engine_state\ndata: " +
				                        lease->initialStateJson().dump() +
				                        "\n\n";
				    return sink.write(chunk.data(), chunk.size());
			    }
			    for (;;) {
				    SseEvent ev;
				    if (!uci.waitEvent(*lease, ev, 500)) {
					    sink.done();
					    return false;
				    }
				    if (ev.event == "ping") {
					    if (sink.is_writable && !sink.is_writable()) {
						    return false;
					    }
					    if (++(*idleTicks) < 20) {
						    continue;
					    }
					    *idleTicks = 0;
					    static const char kKeepalive[] = ": keepalive\n\n";
					    return sink.write(kKeepalive, sizeof(kKeepalive) - 1);
				    }
				    *idleTicks = 0;
				    std::string chunk =
				        "event: " + ev.event + "\ndata: " + ev.data + "\n\n";
				    return sink.write(chunk.data(), chunk.size());
			    }
		    },
		    [lease](bool) mutable {
			    if (lease) lease->release();
		    });
	});

	// Engine start/update analysis
	server.Post("/api/v1/engine/analyze", [&](const httplib::Request& req, httplib::Response& res) {
		auto body = parseBody(req, res);
		if (!body) return;

		std::string sessionId, engineId, fen;
		int multipv = 0, threads = 0, hashMb = 0;
		try {
			sessionId = body->value("sessionId", "default");
			engineId = body->value("engineId", "");
			fen = body->value("fen", "");
			multipv = body->value("multipv", 0);
			threads = body->value("threads", 0);
			hashMb = body->value("hashMb", 0);
		} catch (const nlohmann::json::exception& e) {
			sendError(res, 400, std::string("Invalid request body: ") + e.what());
			return;
		}

		if (engineId.empty() || fen.empty()) {
			sendError(res, 400, "Missing 'engineId' or 'fen'");
			return;
		}
		std::string err;
		uint64_t searchGen = 0;
		if (!uci.startAnalysis(sessionId, engineId, fen, multipv, threads,
		                       hashMb, err, &searchGen)) {
			sendError(res, 400, err);
			return;
		}
		sendJson(res, 200,
		         {{"ok", true}, {"engineId", engineId}, {"searchGen", searchGen}});
	});

	// Engine bounded one-shot evaluation (used by Quiz alt-move grading & What's the Threat)
	server.Post("/api/v1/engine/eval", [&](const httplib::Request& req, httplib::Response& res) {
		auto body = parseBody(req, res);
		if (!body) return;

		std::string sessionId, engineId, fen;
		int movetimeMs = 0, depth = 0, threads = 0, hashMb = 0;
		try {
			sessionId = body->value("sessionId", "default");
			engineId = body->value("engineId", "");
			fen = body->value("fen", "");
			movetimeMs = body->value("movetimeMs", 600);
			depth = body->value("depth", 0);
			threads = body->value("threads", 0);
			hashMb = body->value("hashMb", 0);
		} catch (const nlohmann::json::exception& e) {
			sendError(res, 400, std::string("Invalid request body: ") + e.what());
			return;
		}

		if (engineId.empty() || fen.empty()) {
			sendError(res, 400, "Missing 'engineId' or 'fen'");
			return;
		}
		UciInfoLine info;
		std::string bestmove;
		std::string err;
		if (!uci.evaluatePosition(sessionId, engineId, fen, movetimeMs, depth,
		                          threads, hashMb, info, bestmove, err)) {
			sendError(res, 400, err);
			return;
		}
		nlohmann::json out = {
		    {"ok", true},
		    {"engineId", engineId},
		    {"fen", fen},
		    {"depth", info.depth},
		    {"seldepth", info.seldepth},
		    {"nodes", info.nodes},
		    {"nps", info.nps},
		    {"timeMs", info.timeMs},
		    {"bestMoveUci", bestmove},
		    {"pvUci", info.pvUci},
		    {"pvSan", info.pvSan},
		};
		if (info.scoreCp) out["scoreCp"] = *info.scoreCp;
		if (info.scoreMate) out["scoreMate"] = *info.scoreMate;
		if (!info.bound.empty()) out["bound"] = info.bound;
		sendJson(res, 200, out);
	});

	// Engine stop
	server.Post("/api/v1/engine/stop", [&](const httplib::Request& req, httplib::Response& res) {
		auto body = parseBody(req, res);
		if (!body) return;
		std::string sessionId;
		try {
			sessionId = body->value("sessionId", "default");
		} catch (const nlohmann::json::exception& e) {
			sendError(res, 400, std::string("Invalid request body: ") + e.what());
			return;
		}
		uci.stopAnalysis(sessionId);
		sendJson(res, 200, {{"ok", true}});
	});

	(void)parseIntParam;
}

} // namespace scidweb
