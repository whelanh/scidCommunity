#include "book_manager.hpp"

#include "game_json.hpp"
#include "polyglot.h"
#include "position.h"
#include <sstream>

namespace scidweb {

BookManager::BookManager(std::vector<std::filesystem::path> bookDirs)
    : bookDirs_(std::move(bookDirs)) {}

BookManager::~BookManager() {
	std::lock_guard<std::mutex> lock(mu_);
	if (slotOpen_) {
		polyglot_close(0);
		slotOpen_ = false;
	}
}

std::vector<CatalogBookEntry> BookManager::catalog() const {
	return scanBooks(bookDirs_);
}

nlohmann::json BookManager::queryMoves(const std::string& bookRelId,
                                       const std::string& fen,
                                       std::string& errorOut) {
	auto entry = resolveBook(bookRelId, bookDirs_);
	if (!entry) {
		errorOut = "Book not found or outside allowed book directories";
		return nullptr;
	}

	Position pos;
	if (pos.ReadFromFEN(fen.c_str()) != OK) {
		errorOut = "Invalid FEN";
		return nullptr;
	}

	std::lock_guard<std::mutex> lock(mu_);
	if (!slotOpen_ || loadedBookPath_ != entry->fullPath) {
		if (slotOpen_) {
			polyglot_close(0);
			slotOpen_ = false;
			loadedBookPath_.clear();
		}
		int st = polyglot_open(entry->fullPath.c_str(), 0);
		if (st == -1) {
			errorOut = "Failed to open Polyglot book";
			return nullptr;
		}
		slotOpen_ = true;
		loadedBookPath_ = entry->fullPath;
	}

	char fenNorm[256] = {};
	pos.PrintFEN(fenNorm);

	// polyglot_moves (both .obr and scid_book_disp) bounds its output to the buffer
	char movesBuf[POLYGLOT_MOVES_BUFSIZE] = {};
	auto extra = polyglot_moves(movesBuf, fenNorm, 0);
	movesBuf[sizeof(movesBuf) - 1] = '\0';

	// Parse pairs: " e4 45% d4 35% Nf3 20%"
	nlohmann::json movesJson = nlohmann::json::array();
	std::istringstream iss(movesBuf);
	std::string sanToken, pctToken;
	size_t idx = 0;

	while (iss >> sanToken >> pctToken) {
		double pct = 0.0;
		try {
			if (!pctToken.empty() && pctToken.back() == '%') {
				pctToken.pop_back();
			}
			pct = std::stod(pctToken);
		} catch (...) {
			pct = 0.0;
		}

		// Resolve SAN to UCI against current position
		std::string uci;
		simpleMoveT sm;
		if (pos.ParseMove(&sm, sanToken.c_str(),
		                  sanToken.c_str() + sanToken.size()) == OK) {
			uci = simpleMoveToUci(pos, sm);
		}

		nlohmann::json item = {
		    {"san", sanToken},
		    {"uci", uci},
		    {"pct", pct},
		};
		if (idx < extra.size()) {
			auto [score, depth, engineIdx] = extra[idx];
			if (depth > 0 || score != 0) {
				item["score"] = score;
				item["depth"] = depth;
			}
		}
		movesJson.push_back(std::move(item));
		++idx;
	}

	return nlohmann::json{
	    {"book", entry->id},
	    {"name", entry->name},
	    {"fen", std::string(fenNorm)},
	    {"moves", std::move(movesJson)},
	};
}

} // namespace scidweb
