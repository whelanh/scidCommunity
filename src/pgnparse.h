/*
 * Copyright (C) 2018  Fulvio Benini
 *
 * This file is part of SCID (Shane's Chess Information Database).
 *
 * SCID is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation.
 *
 * SCID is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with SCID. If not, see <http://www.gnu.org/licenses/>.
 *
 */

/** @file
 * Implements a parser that converts PGN text into SCID's Game objects.
 */

#ifndef SCID_PGNPARSE_H
#define SCID_PGNPARSE_H

#include "game.h"
#include "pgn_lexer.h"
#include <string>
#include <string_view>
#include <unordered_set>
#include <utility>
#include <vector>

/**
 * This class implements a PGN "visitor" that invokes the appropriate member
 * functions of the associated Game object for each type of PGN token.
 * Errors are stored as <line number, error message> pairs; if the maximum
 * number of errors is reached tokens are ignored until the end of the Game.
 */
class PgnVisitor {
	Game& game;
	std::vector<std::pair<size_t, std::string>> errors_;
	/// True when a message was an error, not a warning: a full move's dropped
	/// symbol is reported without making the input bad.
	bool hasErrors_ = false;
	size_t linenum_ = 0;
	int nErrorsAllowed_ = 2;
	/// Non-zero when the Result header used a non-standard forfeit marker
	/// ('1' for "+/-", '0' for "-/+", '*' for "0-0" or "-/-"), so a matching
	/// movetext terminator ends the game instead of being parsed as a move/NAG.
	char headerForfeitResult_ = 0;
	/// The moves already reported as full of NAGs. A set, not the last one:
	/// the parse returns to a main-line move after a variation's `)`, and that
	/// move must not be reported a second time.
	std::unordered_set<const moveT *> nagCapacityReported_;

	using TView = std::pair<const char*, const char*>;
	friend struct PgnParseLog;

public:
	explicit PgnVisitor(Game& g) : game(g) {}

	void visitPGN_inputEOF() {
		if (nErrorsAllowed_)
			logErr("Unexpected end of input (result missing ?).");
	}

	void visitPGN_inputUnexpectedPGNHeader() {
		if (nErrorsAllowed_)
			logErr("Unexpected end of game: PGN header '[' seen "
			       "inside game (result missing ?).");
	}

	bool visitPGN_Comment(TView comment) {
		if (nErrorsAllowed_ < 0) { // Skip until the end of the game
			linenum_ += std::count(comment.first, comment.second, '\n');
			return true;
		}

		linenum_ += pgn::trim(comment);
		auto& str = game.accessMoveComment();
		auto prevSz = str.size();
		str.append(comment.first, comment.second);
		linenum_ += pgn::normalize(str, prevSz);
		return true;
	}

	bool visitPGN_EndOfLine() {
		++linenum_;
		return true;
	}

	void visitPGN_EPD(TView line) {
		ASSERT(nErrorsAllowed_ >= 0);
		std::string tmp(line.first, line.second);
		if (game.SetStartFen(tmp.c_str()) == OK) {
			auto opcode = std::find_if(
			    line.first, line.second, [spaces = 0](char ch) mutable {
				    return (ch == ' ') ? spaces++ == 4 : spaces == 4;
			    });
			visitPGN_Comment(std::make_pair(opcode, line.second));
		} else {
			logFatalErr("Failed to parse EPD record: ", line);
		}
	}

	bool visitPGN_Escape(TView) { return true; }

	bool visitPGN_MoveNum(TView) { return true; }

	bool visitPGN_NAG(TView token) {
		if (nErrorsAllowed_ < 0) // Skip until the end of the game
			return true;

		auto nag_code = game_parseNag(token);
		if (nag_code == 0)
			return logErr("Invalid annotation symbol: ", token);

		if (game.AddNag(nag_code) != ERROR_GameFull)
			return true;

		// The move already carries the maximum number of annotation symbols.
		// The token is not malformed, so report the first dropped symbol of
		// each move through the non-fatal path and keep parsing: spending the
		// error budget would discard the rest of an otherwise valid game.
		if (!nagCapacityReported_.insert(game.GetCurrentMoveNode()).second)
			return true;

		// The number of the move that was annotated: the ply count is absolute
		// (it includes a FEN start's offset), and after Black's move the
		// position's own full-move count has already moved on to the next one.
		std::string msg = "Too many annotation symbols on move ";
		msg += std::to_string((game.currentPos()->GetPlyCounter() + 1) / 2);
		msg += ": ";
		msg.append(token.first, token.second);
		return logWarning(msg.c_str());
	}

	void visitPGN_ResultFinal(char resultCh) {
		auto result = RESULT_None;
		switch (resultCh) {
		case '0':
			result = RESULT_Black;
			break;
		case '1':
			result = RESULT_White;
			break;
		case '/':
			result = RESULT_Draw;
			break;
		default:
			ASSERT(resultCh == '*');
		}

		auto prev_result = game.GetResult();
		if (result != prev_result) {
			// Use the end-of-game result instead of the header tag result
			game.SetResult(result);
			if (prev_result != RESULT_None && nErrorsAllowed_ >= 0)
				logErr("Final result did not match the header tag.");
		}
	}

	bool visitPGN_SANMove(TView tok) {
		if (nErrorsAllowed_ < 0) // Skip until the end of the game
			return true;

		const auto len = std::distance(tok.first, tok.second);
		if (len == 3) {
			// Accept common typo "O-1" as Black wins termination.
			if (std::equal(tok.first, tok.first + 3, "O-1")) {
				visitPGN_ResultFinal('0');
				return false;
			}
			// Accept FIDE/ChessBase forfeit markers ("+/-", "-/+", "-/-") as
			// game termination when no moves have been played yet or when the
			// header explicitly carried that forfeit result. In normal games
			// with moves, "+/-" and "-/+" remain NAG evaluation symbols, and so
			// do they inside a variation.
			const bool noMoves = (game.GetNumHalfMoves() == 0);
			const bool mainLine = (game.GetVarLevel() == 0);
			if (std::equal(tok.first, tok.first + 3, "+/-") && mainLine &&
			    (noMoves || headerForfeitResult_ == '1')) {
				visitPGN_ResultFinal('1');
				return false;
			}
			if (std::equal(tok.first, tok.first + 3, "-/+") && mainLine &&
			    (noMoves || headerForfeitResult_ == '0')) {
				visitPGN_ResultFinal('0');
				return false;
			}
			if (std::equal(tok.first, tok.first + 3, "-/-") && mainLine &&
			    (noMoves || headerForfeitResult_ == '*')) {
				visitPGN_ResultFinal('*');
				return false;
			}
		}

		simpleMoveT sm;
		auto err = game.GetCurrentPos()->ParseMove(&sm, tok.first, tok.second);
		if (err != OK) {
			if (game_parseNag(tok)) // may be 'D', 'N' or a weird suffix
				return visitPGN_NAG(tok);

			return logFatalErr("Failed to parse the move: ", tok);
		}
		return (game.AddMove(sm) == OK)
		           ? true
		           : logFatalErr("Failed to add the move: ", tok);
	}

	bool visitPGN_Suffix(TView token) { return visitPGN_NAG(token); }

	bool visitPGN_TagPair(TView tag, TView value) {
		linenum_ += std::count(value.first, value.second, '\n');
		if (nErrorsAllowed_ < 0) // Skip until the end of the game
			return true;

		auto tagLen = std::distance(tag.first, tag.second);
		auto valueLen = std::distance(value.first, value.second);
		if (tagLen == 0 || tagLen + valueLen > 240 ||
		    !parseTagPair(tag.first, tagLen, value)) // Failure
		{
			const auto tag_sv = std::string_view(tag.first, tagLen);
			const auto value_sv = std::string_view(value.first, valueLen);
			std::string tag_parsed;
			std::string value_parsed;
			game.viewTagPairs([&](auto game_tag, auto game_value) {
				if (tag_sv == game_tag) {
					tag_parsed = game_tag;
					value_parsed = game_value;
				}
			});
			if (tag_sv != tag_parsed || value_sv != value_parsed) {
				std::string err(tag_sv);
				err.append(" \"");
				err.append(value_sv);
				err.append("\" ==> ");
				err.append(tag_parsed);
				err.append(" \"");
				err.append(value_parsed);
				err.push_back('"');
				logWarning("Error parsing the tag pair: ",
				           {err.c_str(), err.c_str() + err.size()});
			}
		}
		return true;
	}

	bool visitPGN_Unknown(TView token) {
		if (nErrorsAllowed_ < 0) // Skip until the end of the game
			return true;

		// Accept misspelled castling moves, or a double-forfeit "0-0"
		// terminator when castling is not legal in the position and either
		// the header declared a double forfeit or no moves have been played.
		std::string tmp(token.first, token.second);
		if (tmp == "0-0" || tmp == "00") {
			if (tmp == "0-0") {
				simpleMoveT sm;
				static constexpr char kCastle[] = "O-O";
				if (game.GetCurrentPos()->ParseMove(&sm, kCastle, kCastle + 3) !=
				        OK &&
				    game.GetVarLevel() == 0 &&
				    (headerForfeitResult_ == '*' ||
				     game.GetNumHalfMoves() == 0)) {
					visitPGN_ResultFinal('*');
					return false;
				}
			}
			tmp = "O-O";
			return visitPGN_SANMove({tmp.c_str(), tmp.c_str() + 3});
		}
		if (tmp == "0-0-0" || tmp == "000") {
			tmp = "O-O-O";
			return visitPGN_SANMove({tmp.c_str(), tmp.c_str() + 5});
		}

		return logErr("Unknown token: ", token);
	}

	bool visitPGN_VariationStart() {
		if (nErrorsAllowed_ < 0) // Skip until the end of the game
			return true;

		if (game.AddVariation() != OK)
			return logFatalErr("Failed to add a new variation.");

		return true;
	}

	bool visitPGN_VariationEnd() {
		if (nErrorsAllowed_ < 0) // Skip until the end of the game
			return true;

		if (game.MoveExitVariation() != OK || game.MoveForward() != OK)
			return logFatalErr("Failed to exit from variation.");

		return true;
	}

private:
	bool logWarning(const char* str1, TView str2 = {nullptr, nullptr}) {
		errors_.emplace_back(linenum_, str1);
		if (std::distance(str2.first, str2.second) > 200) {
			errors_.back().second.append(str2.first, 200);
			errors_.back().second.append("...");
		} else {
			errors_.back().second.append(str2.first, str2.second);
		}
		return true;
	}

	bool logErr(const char* str1, TView str2 = {nullptr, nullptr}) {
		--nErrorsAllowed_;
		hasErrors_ = true;
		return logWarning(str1, str2);
	}

	bool logFatalErr(const char* str1, TView str2 = {nullptr, nullptr}) {
		nErrorsAllowed_ = 0;
		return logErr(str1, str2);
	}

	bool parseTagResult(TView str) {
		// A repeated Result tag replaces the earlier one, forfeit marker too.
		headerForfeitResult_ = 0;
		auto len = std::distance(str.first, str.second);
		if (len > 0 && *str.first == '*') {
			game.SetResult(RESULT_None);
			return true;
		}
		if (len >= 3) {
			if (std::equal(str.first, str.first + 3, "1-0") ||
			    std::equal(str.first, str.first + 3, "1-O")) {
				game.SetResult(RESULT_White);
				return true;
			}
			if (std::equal(str.first, str.first + 3, "+/-")) {
				game.SetResult(RESULT_White);
				headerForfeitResult_ = '1';
				return true;
			}
			if (std::equal(str.first, str.first + 3, "0-1") ||
			    std::equal(str.first, str.first + 3, "O-1")) {
				game.SetResult(RESULT_Black);
				return true;
			}
			if (std::equal(str.first, str.first + 3, "-/+")) {
				game.SetResult(RESULT_Black);
				headerForfeitResult_ = '0';
				return true;
			}
			if (std::equal(str.first, str.first + 3, "1/2")) {
				game.SetResult(RESULT_Draw);
				return true;
			}
			if (std::equal(str.first, str.first + 3, "0-0") ||
			    std::equal(str.first, str.first + 3, "-/-")) {
				game.SetResult(RESULT_None);
				headerForfeitResult_ = '*';
				return true;
			}
		}
		return logErr("Invalid Result tag: ", str);
	}

	bool parseTagPair(const char* tag, size_t tagLen, TView value) {
		switch (tagLen) {
		case 3:
			if (std::equal(tag, tag + 3, "ECO")) {
				std::string tmp{value.first, value.second};
				game.SetEco(eco_FromString(tmp.c_str()));
				return true;
			}
			if (std::equal(tag, tag + 3, "FEN")) {
				std::string tmp{value.first, value.second};
				return game.SetStartFen(tmp.c_str()) == OK;
			}
			break;
		case 4:
			if (std::equal(tag, tag + 4, "Date")) {
				const auto date = date_parsePGNTag(value);
				game.SetDate(date);
				return !date_isPartial(date);
			}
			break;
		case 6:
			if (std::equal(tag, tag + 6, "Result"))
				return parseTagResult(value);
			break;
		case 7:
			if (std::equal(tag, tag + 7, "UTCDate") &&
			    game.GetDate() == ZERO_DATE) {
				// Add two tags: "UTCDate" and the standard "Date".
				const auto date = date_parsePGNTag(value);
				if (!date_isPartial(date))
					game.SetDate(date);
			}
			break;
		case 9:
			if (std::equal(tag, tag + 9, "EventDate")) {
				const auto date = date_parsePGNTag(value);
				game.SetEventDate(date);
				return !date_isPartial(date);
			}
			if (std::equal(tag, tag + 9, "ScidFlags")) {
				game.SetScidFlags(value.first,
				                  std::distance(value.first, value.second));
				return true;
			}
			break;
		}
		if (tagLen >= 8) {
			// Look for Rating Types: only the first Rating type found for
			// each player is added as the rating. Any extra ratings are
			// just added as normal tags.
			if (std::equal(tag, tag + 5, "White") && game.GetWhiteElo() == 0) {
				auto res = game.setRating(WHITE, tag + 5, tagLen - 5, value);
				if (res >= 0)
					return res;
			} else if (std::equal(tag, tag + 5, "Black") &&
			           game.GetBlackElo() == 0) {
				auto res = game.setRating(BLACK, tag + 5, tagLen - 5, value);
				if (res >= 0)
					return res;
			}
		}
		// The c++20 {value.first, value.second} fails on AppleClang13
		size_t valueLen = std::distance(value.first, value.second);
		auto& str = game.addTag({tag, tagLen}, {value.first, valueLen});
		linenum_ += pgn::normalize<true>(str, 0);
		return true;
	}
};

/**
 * Format and store errors.
 */
struct PgnParseLog {
	std::string log;
	/// True when the log holds error messages, not only warnings.
	bool has_errors = false;
	unsigned long long n_bytes = 0;
	unsigned long long n_lines = 0;
	unsigned long long n_games = 0;

	/**
	 * Format and store errors occurred while parsing a Game.
	 * It also updates the byte, line, and game counters.
	 * @returns false if part of the game was ignored, true otherwise.
	 */
	bool logGame(size_t nBytes, const PgnVisitor& visitor) {
		++n_games;
		has_errors = has_errors || visitor.hasErrors_;
		for (auto& e : visitor.errors_) {
			log += "(game " + std::to_string(n_games);
			log += ", line " + std::to_string(n_lines + e.first) + ") ";
			log += e.second;
			log += "\n";
		}
		n_lines += visitor.linenum_;
		n_bytes += nBytes;
		if (visitor.nErrorsAllowed_ < 0) {
			log += "(game " + std::to_string(n_games);
			log += ", line " + std::to_string(n_lines) + ") ";
			log += "End of game, ignored the part after the last error.\n";
			return false;
		}
		return true;
	}
};

/**
 * Convert PGN text into a SCID's Game object.
 * @param input:    the memory containing the PGN text.
 * @param inputLen: the number of chars in @e input.
 * @param game:     the Game object where the game will be stored.
 *                  The object is not automatically cleared so that moves can
 *                  be added to an already existing one.
 * @param log:      stores eventual parsing error.
 * @returns true if a game was parsed successfully (maybe with errors, but
 * without ignoring any part), false otherwise.
 */
inline bool pgnParseGame(const char* input, size_t inputLen, Game& game,
                         PgnParseLog& log) {
	struct VisitorNoEOF : public PgnVisitor {
		explicit VisitorNoEOF(Game& g) : PgnVisitor(g) {}
		void visitPGN_inputEOF() {}
	} visitor(game);

	auto parse = pgn::parse_game({input, input + inputLen}, visitor);
	if (!log.logGame(parse.first, visitor))
		return false;

	if (parse.first == inputLen && !parse.second &&
	    *game.GetMoveComment() == '\0')
		return false;

	return true;
}

#endif // idndef SCID_PGNPARSE_H
