#include "game_json.hpp"

#include "game.h"
#include "pbook.h"
#include "position.h"
#include <cstring>
#include <string>

namespace scidweb {

std::string simpleMoveToUci(const Position& pos, const simpleMoveT& sm) {
	if (sm.isNullMove()) {
		return "0000";
	}
	if (sm.castling) {
		squareT from = sm.from;
		squareT to = sm.to;
		// Standard chess castling uses king target square (g1/c1/g8/c8) in UCI
		if (from == E1 && (to == H1 || to == G1)) return "e1g1";
		if (from == E1 && (to == A1 || to == C1)) return "e1c1";
		if (from == E8 && (to == H8 || to == G8)) return "e8g8";
		if (from == E8 && (to == A8 || to == C8)) return "e8c8";
		// Fallback for Chess960: king-to-rook
		char buf[8] = {};
		auto end = sm.toLongNotation(buf);
		*end = '\0';
		return std::string(buf);
	}
	char buf[8] = {};
	auto end = sm.toLongNotation(buf);
	*end = '\0';
	return std::string(buf);
}

namespace {

nlohmann::json collectLine(Game& game, uint32_t& nextId, const PBook* ecoBook,
                           bool isMainline, std::string& deepestEco,
                           std::string& deepestEcoName) {
	nlohmann::json nodes = nlohmann::json::array();

	while (!game.AtVarEnd()) {
		auto beforeLoc = game.currentLocation();
		uint nVars = game.GetNumVariations();
		const simpleMoveT* nextSm = game.GetCurrentMove();
		Position posBefore = *game.currentPos();
		std::string uci = nextSm ? simpleMoveToUci(posBefore, *nextSm) : "0000";

		if (game.MoveForward() != OK) {
			break;
		}

		char sanBuf[32] = {};
		game.GetPrevSAN(sanBuf);

		char fenBuf[256] = {};
		game.currentPos()->PrintFEN(fenBuf);

		if (isMainline && ecoBook) {
			Position tmpPos = *game.currentPos();
			auto ecoStr = ecoBook->findECOstr(&tmpPos);
			if (!ecoStr.empty()) {
				size_t sp = ecoStr.find(' ');
				if (sp != std::string_view::npos) {
					deepestEco = std::string(ecoStr.substr(0, sp));
					std::string_view rest = ecoStr.substr(sp + 1);
					if (rest.size() >= 2 && rest.front() == '"' && rest.back() == '"') {
						rest = rest.substr(1, rest.size() - 2);
					}
					deepestEcoName = std::string(rest);
				} else {
					deepestEco = std::string(ecoStr);
				}
			}
		}

		nlohmann::json nagsJson = nlohmann::json::array();
		for (byte* nag = game.GetNags(); nag && *nag != 0; ++nag) {
			char nagBuf[32] = {};
			game_printNag(*nag, nagBuf, true, PGN_FORMAT_Plain);
			if (nagBuf[0] != '\0') {
				nagsJson.push_back(std::string(nagBuf));
			}
		}

		std::string comment = game.GetMoveComment();
		uint32_t nodeId = nextId++;
		int ply = static_cast<int>(game.currentPos()->GetPlyCounter());

		auto afterLoc = game.currentLocation();
		nlohmann::json variations = nlohmann::json::array();

		if (nVars > 0) {
			for (uint v = 0; v < nVars; ++v) {
				game.restoreLocation(beforeLoc);
				if (game.MoveIntoVariation(v) == OK) {
					std::string varPreComment = game.GetMoveComment();
					std::string dummyEco, dummyName;
					auto varNodes = collectLine(game, nextId, nullptr, false,
					                            dummyEco, dummyName);
					if (!varNodes.empty()) {
						if (!varPreComment.empty()) {
							varNodes[0]["preComment"] = varPreComment;
						}
						variations.push_back(std::move(varNodes));
					}
				}
			}
			game.restoreLocation(afterLoc);
		}

		nlohmann::json node = {
		    {"id", nodeId},
		    {"ply", ply},
		    {"san", std::string(sanBuf)},
		    {"uci", uci},
		    {"fen", std::string(fenBuf)},
		    {"nags", std::move(nagsJson)},
		    {"comment", comment},
		};
		if (!variations.empty()) {
			node["variations"] = std::move(variations);
		}
		nodes.push_back(std::move(node));
	}

	return nodes;
}

} // namespace

nlohmann::json serializeGame(Game& game, const PBook* ecoBook) {
	auto saved = game.currentLocation();
	game.MoveToStart();

	// Include [ScidFlags]: the client sends these tags back when it saves, and
	// the game replacing the stored one takes its flags from them.
	game.AddPgnStyle(PGN_STYLE_SCIDFLAGS);
	nlohmann::json tags = nlohmann::json::object();
	game.viewTagPairs([&](const char* tag, const char* value) {
		tags[tag] = value ? value : "";
	});

	char startFenBuf[256] = {};
	game.currentPos()->PrintFEN(startFenBuf);
	std::string rootComment = game.GetMoveComment();

	uint32_t nextId = 1;
	std::string deepestEco;
	std::string deepestEcoName;
	nlohmann::json moves =
	    collectLine(game, nextId, ecoBook, true, deepestEco, deepestEcoName);

	// Fallback ECO from tag if PBook didn't find a deeper match
	if (deepestEco.empty() && tags.contains("ECO")) {
		deepestEco = tags["ECO"].get<std::string>();
	}

	// Render plain PGN
	game.SetPgnFormat(PGN_FORMAT_Plain);
	game.ResetPgnStyle(PGN_STYLE_TAGS | PGN_STYLE_COMMENTS | PGN_STYLE_VARS |
	                   PGN_STYLE_SYMBOLS);
	auto [pgnPtr, pgnLen] = game.WriteToPGN(80, true, false);
	std::string pgnStr = (pgnPtr && pgnLen > 0) ? std::string(pgnPtr, pgnLen) : "";

	game.restoreLocation(saved);

	return nlohmann::json{
	    {"tags", std::move(tags)},
	    {"startFen", std::string(startFenBuf)},
	    {"initialPly", game.initialPlyCounter()},
	    {"rootComment", rootComment},
	    {"eco", deepestEco},
	    {"ecoName", deepestEcoName},
	    {"moves", std::move(moves)},
	    {"pgn", std::move(pgnStr)},
	};
}

} // namespace scidweb
