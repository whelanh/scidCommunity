#pragma once

#include "config.hpp"
#include <mutex>
#include <nlohmann/json.hpp>
#include <string>

namespace scidweb {

class BookManager {
public:
	explicit BookManager(std::vector<std::filesystem::path> bookDirs);
	~BookManager();

	std::vector<CatalogBookEntry> catalog() const;

	/// Query Polyglot .bin book moves for a FEN position.
	/// Returns JSON: { book, fen, moves: [{ san, uci, pct, score, depth }] }
	nlohmann::json queryMoves(const std::string& bookRelId,
	                          const std::string& fen,
	                          std::string& errorOut);

private:
	std::vector<std::filesystem::path> bookDirs_;
	std::mutex mu_;
	std::string loadedBookPath_;
	bool slotOpen_ = false;
};

} // namespace scidweb
