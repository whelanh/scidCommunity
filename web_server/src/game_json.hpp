#pragma once

#include <nlohmann/json.hpp>

class Game;
class PBook;
class Position;
struct simpleMoveT;

namespace scidweb {

/// Serialize a decoded SCID Game (tags, start FEN, recursive move tree with
/// variations/NAGs/comments, ECO, and plain PGN) to JSON.
nlohmann::json serializeGame(Game& game, const PBook* ecoBook = nullptr);

/// Convert a SCID Position + simpleMoveT into a standard UCI move string
/// (using e1g1/e1c1/e8g8/e8c8 for standard castling).
std::string simpleMoveToUci(const Position& pos, const simpleMoveT& sm);

} // namespace scidweb
