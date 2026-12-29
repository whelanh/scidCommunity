/*
* Copyright (C) 2016 Fulvio Benini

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

#include "scidbase.h"
#include "pgnparse.h"
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <algorithm>
#include <tuple>
#include <iterator>
#include <optional>
#include <string_view>
#include <gtest/gtest.h>

template <typename TCont>
std::string encodePgn(const TCont& game)
{
	std::string res;

	struct {
		const char sep = ' ';
		const char endl = '\n';
		const char RAVstart = '(';
		const char RAVend = ')';
		const char commentStart = '{';
		const char commentEnd = '}';
		const char* MoveNumEndW = ".";
		const char* MoveNumEndB = "...";
	} token;

	// 4.3: Lines with 80 or more printing characters are strongly discouraged
	// 8.2.1: Neither the first or the last character on an export format PGN line is a	space.
	const size_t lineLen = 80;
	auto formatLine = [&](std::string& src, std::string& dest) {
		size_t skip_start = src.find_first_not_of(token.sep);
		src.erase(0, skip_start);
		while (src.size() > lineLen) {
			size_t line_break = src.rfind(token.sep, lineLen);
			if (line_break == std::string::npos) {
				//TODO: break last comment
				line_break = src.find(token.sep, lineLen);
				if (line_break == std::string::npos) break;
			}

			dest.append(src.begin(), src.begin() + line_break);
			dest += token.endl;
			src.erase(0, line_break + 1);
		}
	};

	auto FEN_getColor = [](const std::string& FEN) {
		colorT res = NOCOLOR;
		size_t toMove = FEN.find(' ');
		if (toMove != std::string::npos && ++toMove < FEN.size()) {
			if (FEN[toMove] == 'w') res = WHITE;
			else if (FEN[toMove] == 'b') res = BLACK;
		}
		return res;
	};
	auto FEN_getMoveNum = [](const std::string& FEN) {
		std::string res;
		size_t moveNum = FEN.rfind(' ');
		if (moveNum != std::string::npos && ++moveNum < FEN.size()) {
			res = FEN.substr(moveNum, std::string::npos);
		}
		return res;
	};

	std::vector<uint> RAVid = { 0 };
	auto handleRAV = [&](uint RAVdepth, const uint& RAVnum) {
		std::pair<uint, uint> res = { 0,0 };
		if (++RAVdepth > RAVid.size()) {
			RAVid.push_back(RAVnum);
			ASSERT(RAVdepth == RAVid.size());
			res.first++;
		} else {
			while (RAVdepth < RAVid.size()) {
				RAVid.pop_back();
				res.second++;
			}

			if (RAVnum != RAVid.back()) {
				// New variation at the same depth
				RAVid.back() = RAVnum;
				res.first++;
				res.second++;
			}
		}
		return res;
	};

	bool forceMoveNum = false;
	auto needMoveNum = [&forceMoveNum](colorT lastCol) {
		// 8.2.2.2: Export format move number indications
		//
		// There are two export format move number indication formats, one for use
		// appearing immediately before a white move element and one for use appearing
		// immediately before a black move element.A white move number indication is
		// formed from the integer giving the fullmove number with a single period
		// character appended.A black move number indication is formed from the integer
		// giving the fullmove number with three period characters appended.
		//
		// All white move elements have a preceding move number indication.A black move
		// element has a preceding move number indication only in two cases : first, if
		// there is intervening annotation or commentary between the black move and the
		// previous white move; and second, if there is no previous white move in the
		// special case where a game starts from a position where Black is the active
		// player.
		//
		// There are no other cases where move number indications appear in PGN export
		// format.
		bool res = (lastCol == BLACK || forceMoveNum);
		forceMoveNum = false;
		return res;
	};

	std::string line;
	for (auto& pos : game) {
		auto ravs = handleRAV(pos.RAVdepth, pos.RAVnum);
		for (uint i = 0; i < ravs.second; i++) {
			line += token.sep;
			line += token.RAVend;
			forceMoveNum = true;
		}
		for (uint i = 0; i < ravs.first; i++) {
			line += token.sep;
			line += token.RAVstart;
			forceMoveNum = true;
		}

		if (pos.lastMoveSAN == "") {
			if (pos.FEN != "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1") {
				if (!res.empty() || !line.empty()) return "error";
				res += "[FEN \"";
				res += pos.FEN;
				res += '\"';
				res += token.endl;
				res += token.endl;
			}
		} else {
			colorT lastCol = FEN_getColor(pos.FEN);
			ASSERT(lastCol != NOCOLOR);
			bool printMoveNum = needMoveNum(lastCol);
			if (printMoveNum) {
				std::string num = FEN_getMoveNum(pos.FEN);
				const char* endMoveNum = token.MoveNumEndW;
				if (lastCol == WHITE) {
					endMoveNum = token.MoveNumEndB;
					int temp = atoi(num.c_str());
					num = std::to_string(--temp);
				}
				line += token.sep;
				line += num;
				line += endMoveNum;
			}

			line += token.sep;
			line += pos.lastMoveSAN;

			for (auto& e : pos.NAGs) {
				line += token.sep;
				line += '$';
				line += std::to_string(e);
				forceMoveNum = true;
			}
		}

		if (!pos.comment.empty()) {
			line += token.sep;
			line += token.commentStart;
			size_t prevLen = line.size();
			line += pos.comment;

			std::string::iterator strip_begin = line.begin() + prevLen;
			line.erase(std::remove(strip_begin, line.end(), token.endl), line.end());
			// 4.2: Tab characters, both horizontal and vertical, are not
			//      permitted in the export	format.
			line.erase(std::remove(strip_begin, line.end(), '\t'), line.end());
			line.erase(std::remove(strip_begin, line.end(), '\v'), line.end());
			// 5:   Brace comments do not nest;
			line.erase(std::remove(strip_begin, line.end(), token.commentEnd), line.end());

			line += token.commentEnd;
			forceMoveNum = true;
		}

		formatLine(line, res);
	}
	auto ravs = handleRAV(0, 0);
	for (uint i = 0; i < ravs.second; i++) {
		line += token.sep;
		line += token.RAVend;
	}

	formatLine(line, res);
	res.append(line.begin(), line.end());

	return res;
}


class Test_Scidbase : public ::testing::Test {
	virtual void SetUp() {
		test_GamePos.push_back(makeGamePos
			(0, 0, "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1", ""));
		test_GamePos.push_back(makeGamePos
			(0, 0, "rnbqkbnr/pppppppp/8/8/3P4/8/PPP1PPPP/RNBQKBNR b KQkq - 0 1", "d4"));
		test_GamePos.push_back(makeGamePos
			(0, 0, "rnbqkbnr/ppp1pppp/8/3p4/3P4/8/PPP1PPPP/RNBQKBNR w KQkq - 0 2", "d5"));
		test_GamePos.push_back(makeGamePos
			(0, 0, "rnbqkbnr/ppp1pppp/8/3p4/2PP4/8/PP2PPPP/RNBQKBNR b KQkq - 0 2", "c4"));
		test_GamePos.push_back(makeGamePos
			(1, 0, "rnbqkbnr/ppp1pppp/8/3p4/3P4/5N2/PPP1PPPP/RNBQKB1R b KQkq - 1 2", "Nf3"));
		test_GamePos.push_back(makeGamePos
			(1, 0, "rnbqkb1r/ppp1pppp/5n2/3p4/3P4/5N2/PPP1PPPP/RNBQKB1R w KQkq - 2 3", "Nf6"));
		test_GamePos.push_back(makeGamePos
			(2, 0, "rn1qkbnr/ppp1pppp/8/3p4/3P2b1/5N2/PPP1PPPP/RNBQKB1R w KQkq - 2 3", "Bg4"));
		test_GamePos.push_back(makeGamePos
			(1, 0, "rnbqkb1r/ppp1pppp/5n2/3p4/3P4/2P2N2/PP2PPPP/RNBQKB1R b KQkq - 0 3", "c3"));
		test_GamePos.push_back(makeGamePos
			(1, 1, "rnbqkbnr/ppp1pppp/8/3p4/3P4/6P1/PPP1PP1P/RNBQKBNR b KQkq - 0 2", "g3"));
		test_GamePos.push_back(makeGamePos
			(1, 1, "rnbqkb1r/ppp1pppp/5n2/3p4/3P4/6P1/PPP1PP1P/RNBQKBNR w KQkq - 1 3", "Nf6"));
		test_GamePos.push_back(makeGamePos
			(1, 1, "rnbqkb1r/ppp1pppp/5n2/3p4/3P4/6P1/PPP1PPBP/RNBQK1NR b KQkq - 2 3", "Bg2"));
		test_GamePos.push_back(makeGamePos
			(2, 0, "rnbqkb1r/ppp1pppp/5n2/3p4/3P4/5NP1/PPP1PP1P/RNBQKB1R b KQkq - 2 3", "Nf3"));

		auto& s = test_pgnLong;
		s += "{This time the money for the world championship was no problem. The Berliner\n";
		s += "Schachgesellschaft supplied 2500 Mark and Nardus 5000 Frank.} 1. d4 d5 2. c4 e6\n";
		s += "3. Nc3 c5 4. cxd5 exd5 5. Nf3 Be6 6. e4 $6 ( 6. Bg5 Nf6 7. e3 {led to a\n";
		s += "variation of the Tarrasch (Lasker-Lawrence, Cambridge Springs 1904).} ) 6...\n";
		s += "dxe4 7. Nxe4 Nc6 $1 8. Be3 ( 8. Nxc5 Bxc5 9. dxc5 Qxd1+ 10. Kxd1 O-O-O+ {Black\n";
		s += "has the better ending.} ) 8... cxd4 9. Nxd4 ( 9. Bxd4 Bb4+ $1 ( 9... Nxd4\n";
		s += "{(Tarrasch)} ) 10. Bc3 Qe7 ) 9... Qa5+ 10. Nc3 $2 ( 10. Qd2 Bb4 11. Nc3 O-O-O\n";
		s += "12. Nxc6 $1 12... bxc6 13. Qc1 Nf6 14. a3 {and a hard defence.} ) 10... O-O-O $1\n";
		s += "11. a3 {White is lost, because knight d4 lacks a sufficient support.} 11... Nh6\n";
		s += "$2 ( 11... Bc5 $1 12. b4 Bxd4 $1 13. Bxd4 Qg5 14. h4 ( 14. Ne2 Nxd4 15. Nxd4\n";
		s += "Qe5+ ) 14... Qg6 $19 {(Tarrasch).} ) 12. b4 Qe5 ( 12... Bxb4 $6 13. axb4 Qxb4\n";
		s += "14. Qc1 Rxd4 15. Ra4 $5 ( 15. Bxd4 Qxd4 16. Be2 ) 15... Rd1+ $1 16. Qxd1 Qxc3+\n";
		s += "17. Bd2 Qe5+ 18. Be2 {White takes the initiative.} ) 13. Ncb5 Nf5 $1 ( 13... a6\n";
		s += "14. Qc1 $1 14... axb5 15. Nxc6 bxc6 16. Qxc6+ Qc7 17. Qa8+ Qb8 $1 ( 17... Kd7\n";
		s += "18. Bxb5+ {is risky} ) 18. Qc6+ $1 $11 ( 18. Rc1+ $2 18... Bc4 ) ) 14. Rc1 $1\n";
		s += "14... Nxe3 15. fxe3 Qxe3+ 16. Be2 Be7 $1 ( 16... Rxd4 $6 17. Nxd4 Bxb4+\n";
		s += "{sacrifices too much.} 18. axb4 Rd8 19. b5 Rxd4 20. Qc2 Rc4 21. Qxc4 Bxc4 22.\n";
		s += "Rxc4 {and 23.bxc6 is good for White.} ) ( 16... Bb3 $2 17. Nxa7+ $1 ) 17. Rc3 $1\n";
		s += "( 17. Nxa7+ Kb8 18. Naxc6+ bxc6 19. Rxc6 Kb7 20. Qc2 $1 20... Rc8 $1 ( 20...\n";
		s += "Bh4+ $11 ) 21. Qc3 Qxc3+ 22. Rxc3 Kb6 {leads to a favourable endgame for Black.}\n";
		s += ") 17... Bh4+ $6 ( 17... Qxc3+ $1 18. Nxc3 Nxd4 {and a fine game (Tarrasch).} )\n";
		s += "18. g3 Qe4 $2 ( 18... Qxc3+ {is still okay.} ) 19. O-O Bf6 20. Rxf6 $1 {Suddenly\n";
		s += "White strikes.} 20... gxf6 21. Bf3 Qe5 22. Nxa7+ Kc7 23. Naxc6 bxc6 24. Rxc6+\n";
		s += "Kb8 25. Rb6+ Kc8 26. Qc1+ Kd7 27. Nxe6 fxe6 28. Rb7+ Ke8 29. Bc6+ {Lasker came\n";
		s += "back from a lost opening.}";
	}

protected:
	std::vector<gamepos::GamePos> test_GamePos;
	std::string test_pgnLong;
	const std::string test_pgnShort =
		"1. d4 d5 2. c4 ( 2. Nf3 Nf6 ( 2... Bg4 ) 3. c3 ) ( 2. g3 Nf6 3. Bg2 ( 3. Nf3 ) )";

	gamepos::GamePos makeGamePos(uint RAVdepth, uint RAVnum, const char* FEN, const char* SAN)
	{
		gamepos::GamePos res;
		res.RAVdepth = RAVdepth;
		res.RAVnum = RAVnum;
		res.FEN = FEN;
		res.lastMoveSAN = SAN;
		return res;
	}
};

auto collectPositions(const scidBaseT& dbase, gamenumT gnum) {
	auto ie_bounds = dbase.getIndexEntry_bounds(gnum);
	auto ie = dbase.getIndexEntry(gnum);
	Game game;
	if (ie_bounds && ie && dbase.getGame(*ie_bounds, game) == OK)
		return gamepos::collectPositions(game);

	return decltype(gamepos::collectPositions(game))();
}

TEST_F(Test_Scidbase, getGamePos1) {
	Game game;
	PgnParseLog parseLog;
	ASSERT_TRUE(pgnParseGame(test_pgnShort.c_str(), test_pgnShort.size(), game,
	                         parseLog));
	ASSERT_STREQ(parseLog.log.c_str(), "");

	scidBaseT dbase;
	ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
	ASSERT_EQ(OK, dbase.saveGame(&game));
	ASSERT_NE(nullptr, dbase.getIndexEntry_bounds(0));

	auto gamepos = collectPositions(dbase, 0);
	EXPECT_EQ(test_GamePos.size(), gamepos.size());
	size_t n = std::min(test_GamePos.size(), gamepos.size());
	for (size_t i = 0; i < n; i++) {
		const auto& e1 = test_GamePos[i];
		const auto& e2 = gamepos[i];
		EXPECT_EQ(e1.RAVdepth, e2.RAVdepth);
		EXPECT_EQ(e1.RAVnum, e2.RAVnum);
		EXPECT_EQ(e1.FEN, e2.FEN);
		EXPECT_EQ(e1.NAGs, e2.NAGs);
		EXPECT_EQ(e1.comment, e2.comment);
		EXPECT_EQ(e1.lastMoveSAN, e2.lastMoveSAN);
	}
}

TEST_F(Test_Scidbase, getGamePos2) {
	Game game;
	PgnParseLog parseLog;
	ASSERT_TRUE(pgnParseGame(test_pgnShort.c_str(), test_pgnShort.size(), game,
	                         parseLog));
	ASSERT_STREQ(parseLog.log.c_str(), "");

	scidBaseT dbase;
	ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
	ASSERT_EQ(OK, dbase.saveGame(&game));
	ASSERT_NE(nullptr, dbase.getIndexEntry_bounds(0));

	auto gamepos = collectPositions(dbase, 0);
	EXPECT_EQ(test_pgnShort.c_str(), encodePgn(gamepos));
}

TEST_F(Test_Scidbase, new_compose_delete_get_Filter) {
	scidBaseT dbase;
	ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));

	std::vector<std::pair<std::string, bool>> tests = {
	    {" dbfilter", false},   {"dbfilter ", false}, {"dbfilter", true},
	    {"tree", true},         {"+dbfilter", false}, {"++dbfilter", false},
	    {"++dbfilter+", false}, {"", false},          {"+", false},
	    {"++", false},          {"+++", false},       {" +", false},
	    {"+ ", false}
	};

	auto check = [&]() {
		std::string mask;
		for (const auto& e : tests) {
			bool valid = dbase.getFilter(e.first) != 0;
			EXPECT_EQ(e.second, valid);

			auto composed = dbase.composeFilter(e.first, mask);
			EXPECT_EQ(valid, dbase.getFilter(composed) != nullptr);
			if (valid) {
				auto [f1, f2] = dbase.getFilterComponents(composed);
				EXPECT_EQ(f1, e.first);
				EXPECT_EQ(f2, mask);
				EXPECT_EQ(e.first, dbase.composeFilter(composed, ""));

				mask = e.first;
			}
		}
	};

	check();

	for (size_t i = 0; i < 100; i++) {
		tests.emplace_back(dbase.newFilter(), true);
		auto unique = std::find(tests.begin(), tests.end(), tests.back());
		EXPECT_EQ(tests.end(), ++unique);
		check();
	}

	for (size_t i = 0, n = tests.size(); i < n; i += 4) {
		tests[i].second = false;
		dbase.deleteFilter(tests[i].first.c_str());
		check();
	}
}

TEST_F(Test_Scidbase, importGamesNoDup_skipsAndRestoresDeletedGames) {
	const auto pgn = std::string(
	    "[Event \"Test\"]\n"
	    "[Site \"Chess.com\"]\n"
	    "[Date \"2026.10.09\"]\n"
	    "[Round \"-\"]\n"
	    "[White \"alice\"]\n"
	    "[Black \"bob\"]\n"
	    "[Result \"1-0\"]\n"
	    "\n"
	    "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 1-0\n");
	const auto path = std::filesystem::temp_directory_path() /
	                  "scid_import_nodup_restore_test.pgn";
	{
		std::ofstream out(path);
		out << pgn;
	}

	scidBaseT dbase;
	ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));

	const auto import = [&](const char* file) {
		gamenumT nImported = 0;
		gamenumT nSkipped = 0;
		gamenumT nUpdated = 0;
		std::vector<gamenumT> updatedGames;
		std::string errorMsg;
		auto err = dbase.importGamesNoDup(ICodecDatabase::PGN, file, {},
		                                  errorMsg, nImported, nSkipped,
		                                  nUpdated, updatedGames);
		return std::make_tuple(err, nImported, nSkipped, nUpdated);
	};

	auto [err, nImported, nSkipped, nUpdated] = import(path.string().c_str());
	ASSERT_EQ(OK, err);
	EXPECT_EQ(1u, nImported);
	EXPECT_EQ(0u, nSkipped);
	EXPECT_EQ(0u, nUpdated);
	ASSERT_EQ(1u, dbase.numGames());

	// Importing the same game again must skip it.
	std::tie(err, nImported, nSkipped, nUpdated) =
	    import(path.string().c_str());
	ASSERT_EQ(OK, err);
	EXPECT_EQ(0u, nImported);
	EXPECT_EQ(1u, nSkipped);
	EXPECT_EQ(0u, nUpdated);
	ASSERT_EQ(1u, dbase.numGames());

	// Mark the game deleted (as the Twin Checker does), then import it again.
	// The existing game must be restored instead of adding a second copy.
	ASSERT_EQ(OK, dbase.setFlag(true, 1u << IndexEntry::IDX_FLAG_DELETE, 0));
	ASSERT_TRUE(dbase.getIndexEntry(0)->GetDeleteFlag());
	std::tie(err, nImported, nSkipped, nUpdated) =
	    import(path.string().c_str());
	ASSERT_EQ(OK, err);
	EXPECT_EQ(0u, nImported);
	EXPECT_EQ(1u, nSkipped);
	EXPECT_EQ(0u, nUpdated);
	ASSERT_EQ(1u, dbase.numGames());
	EXPECT_FALSE(dbase.getIndexEntry(0)->GetDeleteFlag());

	std::filesystem::remove(path);
}

// A PGN file that starts with a UTF-8 byte order mark has only its own games.
TEST_F(Test_Scidbase, importGames_skipsByteOrderMark) {
	const auto path = std::filesystem::temp_directory_path() /
	                  "scid_import_bom_test.pgn";
	{
		std::ofstream out(path, std::ios::binary);
		out << "\xEF\xBB\xBF[Event \"Test\"]\n[White \"Pirs, Matjaz\"]\n"
		       "[Black \"Staroske, Uwe\"]\n[Result \"1-0\"]\n\n"
		       "1. d4 d5 2. Bf4 c5 1-0\n";
	}
	scidBaseT dbase;
	ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
	std::string errorMsg;
	ASSERT_EQ(OK, dbase.importGames(ICodecDatabase::PGN, path.string().c_str(),
	                                {}, errorMsg));
	EXPECT_EQ(1u, dbase.numGames());
	EXPECT_EQ("", errorMsg);
	EXPECT_EQ(4u, dbase.getIndexEntry(0)->GetNumHalfMoves());
	std::filesystem::remove(path);
}

// One download (as from Import my chess.com / my Lichess) that holds the same
// online game more than once: a daily game first in progress, then finished,
// then the finished record again, and a Lichess game listed twice. Each game
// ends up once, as its latest record, and a re-download changes nothing.
TEST_F(Test_Scidbase, importGamesNoDup_sameOnlineGameTwiceInOneFile) {
	const std::string chesscom = "[Event \"Live Chess\"]\n"
	                             "[Site \"Chess.com\"]\n"
	                             "[Date \"2026.11.10\"]\n"
	                             "[Round \"-\"]\n"
	                             "[White \"alice\"]\n"
	                             "[Black \"bob\"]\n"
	                             "[Link \"https://www.chess.com/game/daily/777\"]\n";
	const std::string lichess = "[Event \"Rated blitz game\"]\n"
	                            "[Site \"https://lichess.org/AbCdEfGh\"]\n"
	                            "[Date \"2026.11.11\"]\n"
	                            "[Round \"-\"]\n"
	                            "[White \"carol\"]\n"
	                            "[Black \"dave\"]\n"
	                            "[Result \"0-1\"]\n\n"
	                            "1. f3 e5 2. g4 Qh4# 0-1\n\n";
	const std::string finished =
	    chesscom + "[Result \"1-0\"]\n\n"
	               "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7 1-0\n\n";
	const auto path = std::filesystem::temp_directory_path() /
	                  "scid_import_nodup_online_batch.pgn";
	{
		std::ofstream out(path);
		out << chesscom << "[Result \"*\"]\n\n1. e4 e5 2. Nf3 Nc6 *\n\n";
		out << finished << lichess << finished << lichess;
	}

	scidBaseT dbase;
	ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
	const auto import = [&] {
		gamenumT nImported = 0, nSkipped = 0, nUpdated = 0;
		std::vector<gamenumT> updatedGames;
		std::string errorMsg;
		EXPECT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
		                                     path.string().c_str(), {},
		                                     errorMsg, nImported, nSkipped,
		                                     nUpdated, updatedGames));
		return std::make_tuple(nImported, nSkipped, nUpdated);
	};

	auto [nImported, nSkipped, nUpdated] = import();
	EXPECT_EQ(2u, nImported); // the daily game and the Lichess game
	EXPECT_EQ(1u, nUpdated);  // the daily game, finished
	EXPECT_EQ(2u, nSkipped);  // the second finished record, the second Lichess
	ASSERT_EQ(2u, dbase.numGames());
	EXPECT_EQ(10u, dbase.getIndexEntry(0)->GetNumHalfMoves());
	EXPECT_EQ(RESULT_White, dbase.getIndexEntry(0)->GetResult());
	EXPECT_EQ(4u, dbase.getIndexEntry(1)->GetNumHalfMoves());

	// Downloading the same games again adds and changes nothing.
	std::tie(nImported, nSkipped, nUpdated) = import();
	EXPECT_EQ(0u, nImported);
	EXPECT_EQ(0u, nUpdated);
	EXPECT_EQ(5u, nSkipped);
	EXPECT_EQ(2u, dbase.numGames());

	std::filesystem::remove(path);
}

// Within one file, a game seen twice is imported once, while a game with the
// same players, Date and Result but other moves is a different game.
TEST_F(Test_Scidbase, importGamesNoDup_skipsDuplicatesWithinTheFile) {
	const std::string tags = "[Event \"Test\"]\n"
	                         "[Site \"?\"]\n"
	                         "[Date \"2024.08.01\"]\n"
	                         "[Round \"-\"]\n"
	                         "[White \"Pirs, Matjaz\"]\n"
	                         "[Black \"Staroske, Uwe\"]\n"
	                         "[Result \"1-0\"]\n\n";
	const auto path = std::filesystem::temp_directory_path() /
	                  "scid_import_nodup_batch_test.pgn";
	{
		std::ofstream out(path);
		out << tags << "1. d4 d5 2. Bf4 c5 1-0\n\n";
		out << tags << "1. d4 d5 2. Bf4 c5 1-0\n\n";
		out << tags << "1. d4 d5 2. Bf4 Nf6 1-0\n\n";
	}

	scidBaseT dbase;
	ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
	gamenumT nImported = 0;
	gamenumT nSkipped = 0;
	gamenumT nUpdated = 0;
	std::vector<gamenumT> updatedGames;
	std::string errorMsg;
	ASSERT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
	                                     path.string().c_str(), {}, errorMsg,
	                                     nImported, nSkipped, nUpdated,
	                                     updatedGames));
	EXPECT_EQ(2u, nImported);
	EXPECT_EQ(1u, nSkipped);
	EXPECT_EQ(0u, nUpdated);
	EXPECT_EQ(2u, dbase.numGames());

	std::filesystem::remove(path);
}

TEST_F(Test_Scidbase, importGamesNoDup_updatesByOnlineLink) {
	const auto shortPgn = std::string(
	    "[Event \"Live Chess\"]\n"
	    "[Site \"Chess.com\"]\n"
	    "[Date \"2026.11.10\"]\n"
	    "[Round \"-\"]\n"
	    "[White \"alice\"]\n"
	    "[Black \"bob\"]\n"
	    "[Result \"*\"]\n"
	    "[Link \"https://www.chess.com/game/daily/123456\"]\n"
	    "\n"
	    "1. e4 {[%clk 0:03:00]} e5 2. Nf3 Nc6 3. Bb5 a6 *\n");
	const auto longPgn = std::string(
	    "[Event \"Live Chess\"]\n"
	    "[Site \"Chess.com\"]\n"
	    "[Date \"2026.11.10\"]\n"
	    "[Round \"-\"]\n"
	    "[White \"alice\"]\n"
	    "[Black \"bob\"]\n"
	    "[Result \"1-0\"]\n"
	    "[Link \"https://www.chess.com/game/daily/123456\"]\n"
	    "\n"
	    "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7 1-0\n");
	const auto noLinkPgn = std::string(
	    "[Event \"Live Chess\"]\n"
	    "[Site \"Chess.com\"]\n"
	    "[Date \"2026.11.10\"]\n"
	    "[Round \"-\"]\n"
	    "[White \"alice\"]\n"
	    "[Black \"bob\"]\n"
	    "[Result \"1-0\"]\n"
	    "\n"
	    "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7 1-0\n");
	const auto shortPath = std::filesystem::temp_directory_path() /
	                       "scid_import_nodup_link_short.pgn";
	const auto longPath = std::filesystem::temp_directory_path() /
	                      "scid_import_nodup_link_long.pgn";
	const auto noLinkPath = std::filesystem::temp_directory_path() /
	                        "scid_import_nodup_link_none.pgn";
	{
		std::ofstream out(shortPath);
		out << shortPgn;
	}
	{
		std::ofstream out(longPath);
		out << longPgn;
	}
	{
		std::ofstream out(noLinkPath);
		out << noLinkPgn;
	}

	scidBaseT dbase;
	ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
	const auto import = [&](const char* file) {
		gamenumT nImported = 0;
		gamenumT nSkipped = 0;
		gamenumT nUpdated = 0;
		std::vector<gamenumT> updatedGames;
		std::string errorMsg;
		auto err = dbase.importGamesNoDup(ICodecDatabase::PGN, file, {},
		                                  errorMsg, nImported, nSkipped,
		                                  nUpdated, updatedGames);
		return std::make_tuple(err, nImported, nSkipped, nUpdated);
	};

	auto [err, nImported, nSkipped, nUpdated] =
	    import(shortPath.string().c_str());
	ASSERT_EQ(OK, err);
	ASSERT_EQ(1u, nImported);
	ASSERT_EQ(1u, dbase.numGames());
	const gamenumT shortHalfMoves =
	    dbase.getIndexEntry(0)->GetNumHalfMoves();

	// A user flag must survive an update; a deleted copy must be restored.
	ASSERT_EQ(OK, dbase.setFlag(true, 1u << IndexEntry::IDX_FLAG_USER, 0));
	ASSERT_EQ(OK, dbase.setFlag(true, 1u << IndexEntry::IDX_FLAG_DELETE, 0));

	// The same online game with more moves must replace the old copy.
	std::tie(err, nImported, nSkipped, nUpdated) =
	    import(longPath.string().c_str());
	ASSERT_EQ(OK, err);
	EXPECT_EQ(0u, nImported);
	EXPECT_EQ(0u, nSkipped);
	EXPECT_EQ(1u, nUpdated);
	ASSERT_EQ(1u, dbase.numGames());
	EXPECT_GT(dbase.getIndexEntry(0)->GetNumHalfMoves(), shortHalfMoves);
	EXPECT_TRUE(dbase.getIndexEntry(0)->GetFlag(
	    1u << IndexEntry::IDX_FLAG_USER));
	EXPECT_FALSE(dbase.getIndexEntry(0)->GetDeleteFlag());

	// Re-importing the shorter version must not downgrade the longer one.
	std::tie(err, nImported, nSkipped, nUpdated) =
	    import(shortPath.string().c_str());
	ASSERT_EQ(OK, err);
	EXPECT_EQ(0u, nImported);
	EXPECT_EQ(1u, nSkipped);
	EXPECT_EQ(0u, nUpdated);
	ASSERT_EQ(1u, dbase.numGames());

	// A later copy without a Link must still match the updated fingerprint.
	std::tie(err, nImported, nSkipped, nUpdated) =
	    import(noLinkPath.string().c_str());
	ASSERT_EQ(OK, err);
	EXPECT_EQ(0u, nImported);
	EXPECT_EQ(1u, nSkipped);
	EXPECT_EQ(0u, nUpdated);
	ASSERT_EQ(1u, dbase.numGames());

	std::filesystem::remove(shortPath);
	std::filesystem::remove(longPath);
	std::filesystem::remove(noLinkPath);
}

TEST_F(Test_Scidbase, importGamesNoDup_updatesByLichessUrl) {
	const auto shortPgn = std::string(
	    "[Event \"rated blitz game\"]\n"
	    "[Site \"https://lichess.org/abcd1234\"]\n"
	    "[Date \"2026.11.10\"]\n"
	    "[Round \"-\"]\n"
	    "[White \"alice\"]\n"
	    "[Black \"bob\"]\n"
	    "[Result \"*\"]\n"
	    "\n"
	    "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 *\n");
	const auto longPgn = std::string(
	    "[Event \"rated blitz game\"]\n"
	    "[Site \"https://lichess.org/abcd1234\"]\n"
	    "[Date \"2026.11.10\"]\n"
	    "[Round \"-\"]\n"
	    "[White \"alice\"]\n"
	    "[Black \"bob\"]\n"
	    "[Result \"1-0\"]\n"
	    "\n"
	    "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7 1-0\n");
	const auto shortPath = std::filesystem::temp_directory_path() /
	                       "scid_import_nodup_lichess_short.pgn";
	const auto longPath = std::filesystem::temp_directory_path() /
	                      "scid_import_nodup_lichess_long.pgn";
	{
		std::ofstream out(shortPath);
		out << shortPgn;
	}
	{
		std::ofstream out(longPath);
		out << longPgn;
	}

	scidBaseT dbase;
	ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
	const auto import = [&](const char* file) {
		gamenumT nImported = 0;
		gamenumT nSkipped = 0;
		gamenumT nUpdated = 0;
		std::vector<gamenumT> updatedGames;
		std::string errorMsg;
		auto err = dbase.importGamesNoDup(ICodecDatabase::PGN, file, {},
		                                  errorMsg, nImported, nSkipped,
		                                  nUpdated, updatedGames);
		return std::make_tuple(err, nImported, nSkipped, nUpdated);
	};

	auto [err, nImported, nSkipped, nUpdated] =
	    import(shortPath.string().c_str());
	ASSERT_EQ(OK, err);
	ASSERT_EQ(1u, nImported);
	const gamenumT shortHalfMoves =
	    dbase.getIndexEntry(0)->GetNumHalfMoves();

	std::tie(err, nImported, nSkipped, nUpdated) =
	    import(longPath.string().c_str());
	ASSERT_EQ(OK, err);
	EXPECT_EQ(0u, nImported);
	EXPECT_EQ(0u, nSkipped);
	EXPECT_EQ(1u, nUpdated);
	ASSERT_EQ(1u, dbase.numGames());
	EXPECT_GT(dbase.getIndexEntry(0)->GetNumHalfMoves(), shortHalfMoves);

	std::filesystem::remove(shortPath);
	std::filesystem::remove(longPath);
}

TEST_F(Test_Scidbase, importGamesNoDup_keepsAnnotatedCopy) {
	const auto annotatedPgn = std::string(
	    "[Event \"Live Chess\"]\n"
	    "[Site \"Chess.com\"]\n"
	    "[Date \"2026.11.10\"]\n"
	    "[Round \"-\"]\n"
	    "[White \"alice\"]\n"
	    "[Black \"bob\"]\n"
	    "[Result \"*\"]\n"
	    "[Link \"https://www.chess.com/game/daily/654321\"]\n"
	    "\n"
	    "1. e4 {my note} e5 2. Nf3 Nc6 3. Bb5 a6 *\n");
	const auto finishedPgn = std::string(
	    "[Event \"Live Chess\"]\n"
	    "[Site \"Chess.com\"]\n"
	    "[Date \"2026.11.10\"]\n"
	    "[Round \"-\"]\n"
	    "[White \"alice\"]\n"
	    "[Black \"bob\"]\n"
	    "[Result \"1-0\"]\n"
	    "[Link \"https://www.chess.com/game/daily/654321\"]\n"
	    "\n"
	    "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7 1-0\n");
	const auto annotatedPath = std::filesystem::temp_directory_path() /
	                           "scid_import_nodup_annotated.pgn";
	const auto finishedPath = std::filesystem::temp_directory_path() /
	                          "scid_import_nodup_annotated_full.pgn";
	{
		std::ofstream out(annotatedPath);
		out << annotatedPgn;
	}
	{
		std::ofstream out(finishedPath);
		out << finishedPgn;
	}

	scidBaseT dbase;
	ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
	const auto import = [&](const char* file) {
		gamenumT nImported = 0;
		gamenumT nSkipped = 0;
		gamenumT nUpdated = 0;
		std::vector<gamenumT> updatedGames;
		std::string errorMsg;
		auto err = dbase.importGamesNoDup(ICodecDatabase::PGN, file, {},
		                                  errorMsg, nImported, nSkipped,
		                                  nUpdated, updatedGames);
		return std::make_tuple(err, nImported, nSkipped, nUpdated);
	};

	auto [err, nImported, nSkipped, nUpdated] =
	    import(annotatedPath.string().c_str());
	ASSERT_EQ(OK, err);
	ASSERT_EQ(1u, nImported);
	const gamenumT annotatedHalfMoves =
	    dbase.getIndexEntry(0)->GetNumHalfMoves();

	std::tie(err, nImported, nSkipped, nUpdated) =
	    import(finishedPath.string().c_str());
	ASSERT_EQ(OK, err);
	EXPECT_EQ(0u, nImported);
	EXPECT_EQ(1u, nSkipped);
	EXPECT_EQ(0u, nUpdated);
	ASSERT_EQ(1u, dbase.numGames());
	EXPECT_EQ(annotatedHalfMoves,
	          dbase.getIndexEntry(0)->GetNumHalfMoves());

	Game stored;
	ASSERT_EQ(OK, dbase.getGame(*dbase.getIndexEntry(0), stored));
	bool foundNote = false;
	for (const auto& pos : gamepos::collectPositions(stored)) {
		if (pos.comment.find("my note") != std::string::npos) {
			foundNote = true;
			break;
		}
	}
	EXPECT_TRUE(foundNote);

	std::filesystem::remove(annotatedPath);
	std::filesystem::remove(finishedPath);
}

// Compacting a PGN database rewrites every game with the PGN codec, so it must
// use the same PGN format preferences as the exporters (Issue #534).
namespace {
std::optional<std::string>
writeAndCompactPgn(const std::filesystem::path &path, std::string_view pgn) {
	{
		std::ofstream out(path, std::ios::binary | std::ios::trunc);
		out.write(pgn.data(), pgn.size());
	}
	scidBaseT dbase;
	if (dbase.open("PGN", FMODE_Both, path.string().c_str()) != OK)
		return std::nullopt;
	if (dbase.compact(Progress()) != OK)
		return std::nullopt;
	dbase.Close();

	std::ifstream in(path, std::ios::binary);
	return std::string(std::istreambuf_iterator<char>(in), {});
}
} // namespace

// Without the preference the spaces a PGN file was imported with are lost.
TEST_F(Test_Scidbase, compactPgnHonorsMoveNumberSpace) {
	const std::string pgn = "[Event \"Test\"]\n"
	                        "[Site \"?\"]\n"
	                        "[Date \"2026.11.23\"]\n"
	                        "[Round \"?\"]\n"
	                        "[White \"alice\"]\n"
	                        "[Black \"bob\"]\n"
	                        "[Result \"1-0\"]\n"
	                        "\n"
	                        "1. e4 e5 2. Nf3 Nc6 1-0\n";
	const auto path = std::filesystem::temp_directory_path() /
	                  "scid_compact_move_num_space.pgn";

	struct Restore {
		~Restore() { Game::SetMoveNumSpace(false); }
	} restore;

	Game::SetMoveNumSpace(false);
	auto compacted = writeAndCompactPgn(path, pgn);
	ASSERT_TRUE(compacted);
	EXPECT_NE(std::string::npos, compacted->find("1.e4 e5 2.Nf3 Nc6"))
	    << *compacted;

	Game::SetMoveNumSpace(true);
	compacted = writeAndCompactPgn(path, pgn);
	ASSERT_TRUE(compacted);
	EXPECT_NE(std::string::npos, compacted->find("1. e4 e5 2. Nf3 Nc6"))
	    << *compacted;

	std::filesystem::remove(path);
}

// The line endings are a PGN format preference too: a compacted file must not
// silently switch to the platform's own terminator.
TEST_F(Test_Scidbase, compactPgnHonorsLineEndings) {
	const std::string pgn = "[Event \"Test\"]\n"
	                        "[Site \"?\"]\n"
	                        "[Date \"2026.11.23\"]\n"
	                        "[Round \"?\"]\n"
	                        "[White \"alice\"]\n"
	                        "[Black \"bob\"]\n"
	                        "[Result \"1-0\"]\n"
	                        "\n"
	                        "1. e4 e5 2. Nf3 Nc6 1-0\n";
	const auto path = std::filesystem::temp_directory_path() /
	                  "scid_compact_line_endings.pgn";

	struct Restore {
		~Restore() { Game::SetPgnEol(PGN_EOL_NATIVE); }
	} restore;

	Game::SetPgnEol(PGN_EOL_CRLF);
	auto compacted = writeAndCompactPgn(path, pgn);
	ASSERT_TRUE(compacted);
	EXPECT_NE(std::string::npos, compacted->find("\r\n")) << *compacted;
	for (size_t i = 0; i < compacted->size(); ++i) {
		if ((*compacted)[i] == '\n')
			EXPECT_TRUE(i > 0 && (*compacted)[i - 1] == '\r') << *compacted;
	}

	// A CRLF file must still parse, or compaction would corrupt the database.
	{
		scidBaseT reopened;
		ASSERT_EQ(OK, reopened.open("PGN", FMODE_ReadOnly,
		                            path.string().c_str()));
		EXPECT_EQ(1u, reopened.numGames());
	}

	Game::SetPgnEol(PGN_EOL_LF);
	compacted = writeAndCompactPgn(path, pgn);
	ASSERT_TRUE(compacted);
	EXPECT_EQ(std::string::npos, compacted->find('\r')) << *compacted;

	std::filesystem::remove(path);
}

// The tag order is a PGN format preference too: the PGN codec used to write
// Scid's built-in order whatever the preference said.
TEST_F(Test_Scidbase, compactPgnHonorsTagOrder) {
	const std::string pgn = "[Event \"Test\"]\n"
	                        "[Site \"?\"]\n"
	                        "[Date \"2026.11.23\"]\n"
	                        "[Round \"?\"]\n"
	                        "[White \"alice\"]\n"
	                        "[Black \"bob\"]\n"
	                        "[Result \"1-0\"]\n"
	                        "[Annotator \"me\"]\n"
	                        "[ECO \"C20\"]\n"
	                        "[WhiteElo \"2000\"]\n"
	                        "[Zeta \"z\"]\n"
	                        "[Alpha \"a\"]\n"
	                        "\n"
	                        "1. e4 e5 1-0\n";
	const auto path = std::filesystem::temp_directory_path() /
	                  "scid_compact_tag_order.pgn";

	struct Restore {
		~Restore() {
			Game::SetTagOrder("WhiteElo BlackElo ECO EventDate ScidFlags Others");
			Game::SetSortOtherTags(false);
		}
	} restore;

	auto order_of = [](const std::string &text, const char *tag) {
		return text.find(tag);
	};

	auto compacted = writeAndCompactPgn(path, pgn);
	ASSERT_TRUE(compacted);
	ASSERT_NE(std::string::npos, order_of(*compacted, "[WhiteElo "))
	    << *compacted;
	ASSERT_NE(std::string::npos, order_of(*compacted, "[ECO "))
	    << *compacted;
	ASSERT_NE(std::string::npos, order_of(*compacted, "[Annotator "))
	    << *compacted;
	EXPECT_LT(order_of(*compacted, "[WhiteElo "),
	          order_of(*compacted, "[ECO "));
	EXPECT_LT(order_of(*compacted, "[ECO "),
	          order_of(*compacted, "[Annotator "));
	// With sorting off, the non-standard tags keep the file's order.
	EXPECT_LT(order_of(*compacted, "[Zeta "),
	          order_of(*compacted, "[Alpha "));

	Game::SetTagOrder("Others ECO WhiteElo");
	compacted = writeAndCompactPgn(path, pgn);
	ASSERT_TRUE(compacted);
	EXPECT_LT(order_of(*compacted, "[Annotator "),
	          order_of(*compacted, "[ECO "));
	EXPECT_LT(order_of(*compacted, "[ECO "),
	          order_of(*compacted, "[WhiteElo "));

	// "Sort other tags alphabetically" is part of the same preference.
	Game::SetSortOtherTags(true);
	compacted = writeAndCompactPgn(path, pgn);
	ASSERT_TRUE(compacted);
	EXPECT_LT(order_of(*compacted, "[Alpha "),
	          order_of(*compacted, "[Annotator "));
	EXPECT_LT(order_of(*compacted, "[Annotator "),
	          order_of(*compacted, "[Zeta "));

	// The fallback for an order without "Others" must sort them too.
	Game::SetTagOrder("ECO WhiteElo");
	compacted = writeAndCompactPgn(path, pgn);
	ASSERT_TRUE(compacted);
	EXPECT_LT(order_of(*compacted, "[Alpha "),
	          order_of(*compacted, "[Annotator "));
	EXPECT_LT(order_of(*compacted, "[Annotator "),
	          order_of(*compacted, "[Zeta "));

	// An order that omits a data tag must not lose it: a hand-edited options
	// file or a direct sc_game setTagOrder call can omit keys, and compaction
	// must stay lossless.
	Game::SetTagOrder("Others ECO");
	compacted = writeAndCompactPgn(path, pgn);
	ASSERT_TRUE(compacted);
	EXPECT_NE(std::string::npos, order_of(*compacted, "[WhiteElo "))
	    << *compacted;

	Game::SetTagOrder("");
	compacted = writeAndCompactPgn(path, pgn);
	ASSERT_TRUE(compacted);
	EXPECT_NE(std::string::npos, order_of(*compacted, "[WhiteElo "))
	    << *compacted;
	EXPECT_NE(std::string::npos, order_of(*compacted, "[ECO "))
	    << *compacted;
	EXPECT_NE(std::string::npos, order_of(*compacted, "[Annotator "))
	    << *compacted;

	std::filesystem::remove(path);
}

TEST_F(Test_Scidbase, importGamesNoDup_matchesTwicAndLumbraNameVariants) {
	const std::string moves =
	    "1.e4 c5 2.Nc3 Nc6 3.g3 g6 4.Bg2 Bg7 5.d3 Nf6 6.Nge2 d6 7.O-O O-O "
	    "8.h3 Rb8 9.a4 a6 10.f4 Bd7 1-0\n\n";
	auto makeGame = [&](const std::string& white, const std::string& black,
	                    const std::string& date = "2026.12.13") {
		return "[Event \"Test\"]\n[Site \"Vienna AUT\"]\n[Date \"" + date +
		       "\"]\n[Round \"7.20\"]\n[White \"" + white +
		       "\"]\n[Black \"" + black + "\"]\n[Result \"1-0\"]\n\n" + moves;
	};

	const auto basePath = std::filesystem::temp_directory_path() /
	                      "scid_import_nodup_lumbra_base.pgn";
	const auto twicPath = std::filesystem::temp_directory_path() /
	                      "scid_import_nodup_twic_merge.pgn";
	{
		std::ofstream out(basePath);
		out << makeGame("Neckamm,L", "Brezlan,Noel");
		out << makeGame("Carlsen, Magnus", "Nepomniachtchi, Ian");
		out << makeGame("Antipov, Mikhail Al.", "Flores, Diego");
		out << makeGame("D\xC3\xAD" "az, Carlos", "Lu, Shanglei");
		out << makeGame("Vachier-Lagrave, Maxime", "Mamedyarov, Shakhriyar");
		out << makeGame("Polgar,J", "Brezlan,Noel");
		out << makeGame("Alireza2003", "Player 1");
	}
	{
		std::ofstream out(twicPath);
		// Exact case from Discussion #724 plus TWIC-style formatting variants:
		// all 5 should be recognized as duplicates of the existing games.
		out << makeGame("Neckamm,Leonard", "Brezlan, Noel");
		out << makeGame("Carlsen,M", "Nepomnyashchy,I");
		out << makeGame("Antipov,M2", "Flores,Di");
		out << makeGame("Diaz,Carlos", "Lu Shanglei");
		out << makeGame("Vachier Lagrave,M", "Mamedjarov,S");
		// Distinct players MUST NOT collide even with identical moves & date:
		out << makeGame("Polgar,Z", "Brezlan,Noel");
		out << makeGame("Alireza2004", "Player 1");
		out << makeGame("Alireza2003", "Player 2");
	}

	scidBaseT dbase;
	ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
	gamenumT nImported = 0, nSkipped = 0, nUpdated = 0;
	std::vector<gamenumT> updatedGames;
	std::string errorMsg;

	ASSERT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
	                                     basePath.string().c_str(), {},
	                                     errorMsg, nImported, nSkipped,
	                                     nUpdated, updatedGames));
	EXPECT_EQ(7u, nImported);
	EXPECT_EQ(0u, nSkipped);
	EXPECT_EQ(0u, nUpdated);

	ASSERT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
	                                     twicPath.string().c_str(), {},
	                                     errorMsg, nImported, nSkipped,
	                                     nUpdated, updatedGames));
	EXPECT_EQ(3u, nImported); // Polgar,Z; Alireza2004; Player 2
	EXPECT_EQ(5u, nSkipped);  // All 5 TWIC-formatted duplicates skipped
	EXPECT_EQ(0u, nUpdated);
	EXPECT_EQ(10u, dbase.numGames());

	std::filesystem::remove(basePath);
	std::filesystem::remove(twicPath);
}

TEST_F(Test_Scidbase, importGamesNoDup_matchesYearMonthPrefixAndUpgradesLonger) {
	const std::string shortMoves =
	    "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7";
	const std::string longMoves =
	    shortMoves + " 6. Re1 b5 7. Bb3 d6 8. c3 O-O";

	const auto path1 = std::filesystem::temp_directory_path() /
	                   "scid_import_nodup_prefix_1.pgn";
	const auto path2 = std::filesystem::temp_directory_path() /
	                   "scid_import_nodup_prefix_2.pgn";
	const auto path3 = std::filesystem::temp_directory_path() /
	                   "scid_import_nodup_prefix_3.pgn";
	{
		std::ofstream out(path1);
		// Unannotated truncated copy (10 plies, unknown day, "*" result).
		out << "[Event \"Open\"]\n[Site \"Vienna\"]\n[Date \"2026.12.??\"]\n"
		       "[Round \"1\"]\n[White \"Carlsen, Magnus\"]\n[Black \"Caruana, Fabiano\"]\n"
		       "[Result \"*\"]\n\n"
		    << shortMoves << " *\n\n";
		// Annotated truncated copy: must NOT be overwritten by a longer copy.
		out << "[Event \"Open\"]\n[Site \"Vienna\"]\n[Date \"2026.12.10\"]\n"
		       "[Round \"2\"]\n[White \"Anand, Viswanathan\"]\n[Black \"Kramnik, Vladimir\"]\n"
		       "[Result \"*\"]\n\n"
		       "1. e4 {keep me} e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7 *\n\n";
	}
	{
		std::ofstream out(path2);
		// Longer TWIC copy on a specific day in the same month with final result:
		// upgrades game 0 in place.
		out << "[Event \"Open\"]\n[Site \"Vienna AUT\"]\n[Date \"2026.12.13\"]\n"
		       "[Round \"1.1\"]\n[White \"Carlsen,M\"]\n[Black \"Caruana,F\"]\n"
		       "[Result \"1-0\"]\n\n"
		    << longMoves << " 1-0\n\n";
		// Longer copy of annotated game 1: must keep annotated copy and skip.
		out << "[Event \"Open\"]\n[Site \"Vienna AUT\"]\n[Date \"2026.12.11\"]\n"
		       "[Round \"2.1\"]\n[White \"Anand,V\"]\n[Black \"Kramnik,V\"]\n"
		       "[Result \"1/2-1/2\"]\n\n"
		    << longMoves << " 1/2-1/2\n\n";
		// Different month: distinct game, must be imported.
		out << "[Event \"Open\"]\n[Site \"Vienna AUT\"]\n[Date \"2026.11.13\"]\n"
		       "[Round \"1.1\"]\n[White \"Carlsen,M\"]\n[Black \"Caruana,F\"]\n"
		       "[Result \"1-0\"]\n\n"
		    << longMoves << " 1-0\n\n";
	}
	{
		std::ofstream out(path3);
		// Shorter copy arriving later must be skipped (never downgrades).
		out << "[Event \"Open\"]\n[Site \"Vienna\"]\n[Date \"2026.12.14\"]\n"
		       "[Round \"1\"]\n[White \"Carlsen, Magnus\"]\n[Black \"Caruana, Fabiano\"]\n"
		       "[Result \"*\"]\n\n"
		    << shortMoves << " *\n\n";
		// Within the same batch: short copy followed by longer copy, then short again.
		out << "[Event \"Batch\"]\n[Site \"?\"]\n[Date \"2025.05.01\"]\n"
		       "[Round \"1\"]\n[White \"Nakamura,H\"]\n[Black \"Firouzja,A\"]\n"
		       "[Result \"*\"]\n\n"
		    << shortMoves << " *\n\n";
		out << "[Event \"Batch\"]\n[Site \"?\"]\n[Date \"2025.05.02\"]\n"
		       "[Round \"1\"]\n[White \"Nakamura, Hikaru\"]\n[Black \"Firouzja, Alireza\"]\n"
		       "[Result \"1-0\"]\n\n"
		    << longMoves << " 1-0\n\n";
		out << "[Event \"Batch\"]\n[Site \"?\"]\n[Date \"2025.05.03\"]\n"
		       "[Round \"1\"]\n[White \"Nakamura,H\"]\n[Black \"Firouzja,A\"]\n"
		       "[Result \"*\"]\n\n"
		    << shortMoves << " *\n\n";
	}

	scidBaseT dbase;
	ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
	const auto import = [&](const std::filesystem::path& p) {
		gamenumT ni = 0, ns = 0, nu = 0;
		std::vector<gamenumT> updated;
		std::string errMsg;
		EXPECT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
		                                     p.string().c_str(), {}, errMsg, ni,
		                                     ns, nu, updated));
		return std::make_tuple(ni, ns, nu);
	};

	auto [ni, ns, nu] = import(path1);
	EXPECT_EQ(2u, ni);
	EXPECT_EQ(0u, ns);
	EXPECT_EQ(0u, nu);
	ASSERT_EQ(OK, dbase.setFlag(true, 1u << IndexEntry::IDX_FLAG_WHITE_OP, 0));

	std::tie(ni, ns, nu) = import(path2);
	EXPECT_EQ(1u, ni); // different month imported
	EXPECT_EQ(1u, ns); // annotated game kept
	EXPECT_EQ(1u, nu); // game 0 upgraded to 16 half-moves
	ASSERT_EQ(3u, dbase.numGames());
	EXPECT_EQ(16u, dbase.getIndexEntry(0)->GetNumHalfMoves());
	EXPECT_EQ(RESULT_White, dbase.getIndexEntry(0)->GetResult());
	EXPECT_TRUE(dbase.getIndexEntry(0)->GetFlag(1u << IndexEntry::IDX_FLAG_WHITE_OP));
	EXPECT_EQ(10u, dbase.getIndexEntry(1)->GetNumHalfMoves());

	std::tie(ni, ns, nu) = import(path3);
	EXPECT_EQ(1u, ni); // Nakamura vs Firouzja imported once
	EXPECT_EQ(2u, ns); // Carlsen shorter skipped + Nakamura 3rd shorter skipped
	EXPECT_EQ(1u, nu); // Nakamura upgraded in-batch to 16 half-moves
	ASSERT_EQ(4u, dbase.numGames());
	EXPECT_EQ(16u, dbase.getIndexEntry(0)->GetNumHalfMoves());
	EXPECT_EQ(16u, dbase.getIndexEntry(3)->GetNumHalfMoves());

	std::filesystem::remove(path1);
	std::filesystem::remove(path2);
	std::filesystem::remove(path3);
}

TEST_F(Test_Scidbase, importGamesNoDup_shortGamesStrictAndOnlineLinksDistinct) {
	const auto path = std::filesystem::temp_directory_path() /
	                  "scid_import_nodup_short_links.pgn";
	{
		std::ofstream out(path);
		// Short (< 10 plies) games on different days or results must NOT collapse.
		out << "[Event \"Match\"]\n[Date \"2026.05.01\"]\n[White \"Neckamm,L\"]\n"
		       "[Black \"Brezlan,Noel\"]\n[Result \"1/2-1/2\"]\n\n"
		       "1. e4 e5 2. Nf3 Nc6 1/2-1/2\n\n";
		out << "[Event \"Match\"]\n[Date \"2026.05.02\"]\n[White \"Neckamm, Leonard\"]\n"
		       "[Black \"Brezlan, Noel\"]\n[Result \"1/2-1/2\"]\n\n"
		       "1. e4 e5 2. Nf3 Nc6 1/2-1/2\n\n";
		// Exact same date, result & moves with variant name formatting: IS a duplicate.
		out << "[Event \"Match\"]\n[Date \"2026.05.01\"]\n[White \"Neckamm, Leonard\"]\n"
		       "[Black \"Brezlan, Noel\"]\n[Result \"1/2-1/2\"]\n\n"
		       "1. e4 e5 2. Nf3 Nc6 1/2-1/2\n\n";
		// Two >= 10-ply online games with identical moves/date but DIFFERENT Links:
		// both must be kept.
		const std::string tenPlies =
		    "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7";
		out << "[Event \"Live\"]\n[Site \"Chess.com\"]\n[Date \"2026.05.01\"]\n"
		       "[White \"alice\"]\n[Black \"bob\"]\n[Result \"1/2-1/2\"]\n"
		       "[Link \"https://www.chess.com/game/live/1001\"]\n\n"
		    << tenPlies << " 1/2-1/2\n\n";
		out << "[Event \"Live\"]\n[Site \"Chess.com\"]\n[Date \"2026.05.01\"]\n"
		       "[White \"alice\"]\n[Black \"bob\"]\n[Result \"1/2-1/2\"]\n"
		       "[Link \"https://www.chess.com/game/live/1002\"]\n\n"
		    << tenPlies << " 1/2-1/2\n\n";
		// Online game (>= 10 plies) whose Result finishes on the same move count:
		// must update in place rather than be skipped.
		out << "[Event \"Daily\"]\n[Site \"Chess.com\"]\n[Date \"2026.05.05\"]\n"
		       "[White \"alice\"]\n[Black \"bob\"]\n[Result \"*\"]\n"
		       "[Link \"https://www.chess.com/game/daily/2001\"]\n\n"
		    << tenPlies << " *\n\n";
		out << "[Event \"Daily\"]\n[Site \"Chess.com\"]\n[Date \"2026.05.05\"]\n"
		       "[White \"alice\"]\n[Black \"bob\"]\n[Result \"1-0\"]\n"
		       "[Link \"https://www.chess.com/game/daily/2001\"]\n\n"
		    << tenPlies << " 1-0\n\n";
	}

	scidBaseT dbase;
	ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
	gamenumT ni = 0, ns = 0, nu = 0;
	std::vector<gamenumT> updated;
	std::string errMsg;
	ASSERT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
	                                     path.string().c_str(), {}, errMsg, ni,
	                                     ns, nu, updated));
	EXPECT_EQ(5u, ni); // 2 short games + 2 distinct live Links + 1 daily game
	EXPECT_EQ(1u, ns); // 3rd short game skipped
	EXPECT_EQ(1u, nu); // daily game Result "*" -> "1-0" updated in place
	ASSERT_EQ(5u, dbase.numGames());
	EXPECT_EQ(RESULT_White, dbase.getIndexEntry(4)->GetResult());

	std::filesystem::remove(path);
}

// chess.com now writes a GUID into the PGN Link of every game, including those
// imported earlier under their numeric id. The same game under the two forms
// is a duplicate; two games that merely repeat the moves are not.
TEST_F(Test_Scidbase, importGamesNoDup_chesscomNumericAndGuidLinks) {
	const auto oldPath = std::filesystem::temp_directory_path() /
	                     "scid_import_nodup_link_forms_old.pgn";
	const auto newPath = std::filesystem::temp_directory_path() /
	                     "scid_import_nodup_link_forms_new.pgn";
	const std::string tenPlies =
	    "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7";
	auto game = [&](const char* link, const char* utcTime, const char* body,
	                const char* result = "1-0") {
		return std::string("[Event \"Live Chess\"]\n[Site \"Chess.com\"]\n"
		                   "[Date \"2026.12.05\"]\n[White \"alice\"]\n"
		                   "[Black \"bob\"]\n[Result \"") +
		       result + "\"]\n[UTCDate \"2026.12.05\"]\n[UTCTime \"" +
		       utcTime + "\"]\n[Link \"" + link + "\"]\n\n" + body + " " +
		       result + "\n\n";
	};
	{
		// Imported earlier, under the numeric ids.
		std::ofstream out(oldPath);
		out << game("https://www.chess.com/game/live/188833178574", "23:58:49",
		            "1. e4 {[Book]} e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7");
		// Same moves and day, another numeric id: a different game.
		out << game("https://www.chess.com/game/live/188833178999", "23:58:50",
		            tenPlies.c_str());
		// Unfinished daily game.
		out << game("https://www.chess.com/game/daily/2001", "10:00:00",
		            tenPlies.c_str(), "*");
		out << game("https://www.chess.com/game/live/188833179111", "11:00:00",
		            tenPlies.c_str());
	}
	{
		// The same games as chess.com's PGN download writes them now.
		std::ofstream out(newPath);
		// Same game as the first (same start time): a duplicate.
		out << game("https://www.chess.com/game/live/d1029b8d-f107-11f1-a318-bc853001000f",
		            "23:58:49", tenPlies.c_str());
		// Identical moves but another start time: a different game.
		out << game("https://www.chess.com/game/live/e2bd5c3e-f107-11f1-a318-bc853001000f",
		            "23:59:50", tenPlies.c_str());
		// The finished copy of the unfinished daily game: same moves, new
		// Result. The stored game takes the Result; no twin.
		out << game("https://www.chess.com/game/daily/f1a2b3c4-f107-11f1-a318-bc853001000f",
		            "10:00:00", tenPlies.c_str());
		// A suffix that is not a GUID (a query string) is not the other form
		// of a numeric id: a different game from the stored one.
		out << game("https://www.chess.com/game/live/188833179222?foo=1",
		            "11:00:00", tenPlies.c_str());
	}

	scidBaseT dbase;
	ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
	gamenumT ni = 0, ns = 0, nu = 0;
	std::vector<gamenumT> updated;
	std::string errMsg;
	ASSERT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
	                                     oldPath.string().c_str(), {}, errMsg,
	                                     ni, ns, nu, updated));
	EXPECT_EQ(4u, ni);
	EXPECT_EQ(0u, ns);
	ASSERT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
	                                     newPath.string().c_str(), {}, errMsg,
	                                     ni, ns, nu, updated));
	EXPECT_EQ(2u, ni);
	EXPECT_EQ(1u, ns);
	EXPECT_EQ(1u, nu);
	ASSERT_EQ(6u, dbase.numGames());
	EXPECT_EQ(RESULT_White, dbase.getIndexEntry(2)->GetResult());

	std::filesystem::remove(oldPath);
	std::filesystem::remove(newPath);
}

// More new games than the write buffer of the game file holds (8 KB), followed
// by the games already stored: a month downloaded from chess.com, newest game
// first. On Windows the stored games could not be read any more once the buffer
// was written to the file, and all of them were imported again.
TEST_F(Test_Scidbase, importGamesNoDup_storedGamesAfterManyNewGames) {
	const auto dir = std::filesystem::temp_directory_path();
	const auto oldPath = dir / "scid_import_nodup_spill_old.pgn";
	const auto newPath = dir / "scid_import_nodup_spill_new.pgn";
	constexpr int nStored = 20;
	constexpr int nNew = 20;
	auto game = [](int id) {
		const auto n = std::to_string(1000 + id);
		// The long comment makes 20 new games take about 20 KB.
		return "[Event \"Live Chess\"]\n[Site \"Chess.com\"]\n"
		       "[Date \"2026.12.05\"]\n[White \"alice\"]\n"
		       "[Black \"opponent" +
		       n +
		       "\"]\n[Result \"1-0\"]\n"
		       "[Link \"https://www.chess.com/game/live/18883317" +
		       n + "\"]\n\n1. e4 {" + std::string(1000, 'x') +
		       "} e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7 1-0\n\n";
	};
	{
		std::ofstream out(oldPath);
		for (int i = 0; i < nStored; ++i)
			out << game(i);
	}
	{
		std::ofstream out(newPath);
		for (int i = nStored + nNew; i-- > 0;)
			out << game(i);
	}

	const std::pair<const char*, std::vector<const char*>> formats[] = {
	    {"SCID4", {".si4", ".sn4", ".sg4"}}, {"SCID5", {".si5", ".sn5", ".sg5"}}};
	for (const auto& [codec, extensions] : formats) {
		SCOPED_TRACE(codec);
		const auto stem = (dir / "scid_import_nodup_spill_db").string();
		auto removeBase = [&, &exts = extensions]() {
			for (auto ext : exts)
				std::filesystem::remove(stem + ext);
		};
		removeBase();
		{
			scidBaseT dbase;
			ASSERT_EQ(OK, dbase.open(codec, FMODE_Create, stem.c_str()));
			gamenumT ni = 0, ns = 0, nu = 0;
			std::vector<gamenumT> updated;
			std::string errMsg;
			ASSERT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
			                                     oldPath.string().c_str(), {},
			                                     errMsg, ni, ns, nu, updated));
			EXPECT_EQ(gamenumT(nStored), ni);
			ASSERT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
			                                     newPath.string().c_str(), {},
			                                     errMsg, ni, ns, nu, updated));
			EXPECT_EQ(gamenumT(nNew), ni);
			EXPECT_EQ(gamenumT(nStored), ns);
			EXPECT_EQ(0u, nu);
			EXPECT_EQ(gamenumT(nStored + nNew), dbase.numGames());
		}
		removeBase();
	}
	std::filesystem::remove(oldPath);
	std::filesystem::remove(newPath);
}

TEST_F(Test_Scidbase, importGamesNoDup_foldsLatinExtendedAAndNumberedPlayers) {
	const auto path = std::filesystem::temp_directory_path() /
	                  "scid_import_nodup_fold_numbers.pgn";
	const std::string tenPlies =
	    "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7";
	auto import = [&](const std::string& pgn, gamenumT& ni, gamenumT& ns) {
		{
			std::ofstream out(path);
			out << pgn;
		}
		scidBaseT dbase;
		ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
		gamenumT nu = 0;
		std::vector<gamenumT> updated;
		std::string errMsg;
		ASSERT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
		                                     path.string().c_str(), {}, errMsg,
		                                     ni, ns, nu, updated));
		EXPECT_EQ(0u, nu);
	};

	// Lowercase z with caron (U+017E) must fold like z, and lowercase l with
	// stroke (U+0142) like L with stroke (U+0141).
	gamenumT ni = 0, ns = 0;
	import("[Event \"Open\"]\n[Date \"2026.05.01\"]\n[Round \"1\"]\n"
	       "[White \"Ko\xC5\xBEul, Zdenko\"]\n"
	       "[Black \"\xC5\x81" "awniczak, Pawel\"]\n[Result \"1-0\"]\n\n" +
	           tenPlies + " 1-0\n\n"
	           "[Event \"Open\"]\n[Date \"2026.05.01\"]\n[Round \"1.4\"]\n"
	           "[White \"Kozul,Z\"]\n[Black \"\xC5\x82" "awniczak,P\"]\n"
	           "[Result \"1-0\"]\n\n" +
	           tenPlies + " 1-0\n\n",
	       ni, ns);
	EXPECT_EQ(1u, ni);
	EXPECT_EQ(1u, ns);

	// "Player 1" and "Player 10" are different players.
	import("[Event \"Forfeits\"]\n[Date \"2026.05.02\"]\n[White \"Player 1\"]\n"
	       "[Black \"Smith, John\"]\n[Result \"0-1\"]\n\n0-1\n\n"
	       "[Event \"Forfeits\"]\n[Date \"2026.05.02\"]\n[White \"Player 10\"]\n"
	       "[Black \"Smith, John\"]\n[Result \"0-1\"]\n\n0-1\n\n",
	       ni, ns);
	EXPECT_EQ(2u, ni);
	EXPECT_EQ(0u, ns);

	std::filesystem::remove(path);
}

TEST_F(Test_Scidbase, importGamesNoDup_onlineLinkBeatsLinklessCopy) {
	const std::string moves10 =
	    "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7";
	const std::string moves12 = moves10 + " 6. Re1 b5";
	const std::string moves16 = moves12 + " 7. Bb3 d6 8. c3 O-O";

	const auto seedPath = std::filesystem::temp_directory_path() /
	                      "scid_import_nodup_link_prec_seed.pgn";
	const auto updatePath = std::filesystem::temp_directory_path() /
	                        "scid_import_nodup_link_prec_upd.pgn";

	// Case 1: a full linkless copy precedes a shorter linked copy. Importing
	// the finished linked copy must update the linked copy rather than
	// skipping against the linkless one.
	{
		{
			std::ofstream out(seedPath);
			out << "[Event \"Live\"]\n[Site \"?\"]\n[Date \"2026.05.01\"]\n"
			       "[Round \"1\"]\n[White \"alice\"]\n[Black \"bob\"]\n"
			       "[Result \"1-0\"]\n\n"
			    << moves16 << " 1-0\n\n";
			out << "[Event \"Live\"]\n[Site \"Chess.com\"]\n[Date \"2026.05.01\"]\n"
			       "[Round \"1\"]\n[White \"alice\"]\n[Black \"bob\"]\n"
			       "[Result \"*\"]\n"
			       "[Link \"https://www.chess.com/game/daily/777001\"]\n\n"
			    << moves10 << " *\n\n";
		}
		{
			std::ofstream out(updatePath);
			out << "[Event \"Live\"]\n[Site \"Chess.com\"]\n[Date \"2026.05.01\"]\n"
			       "[Round \"1\"]\n[White \"alice\"]\n[Black \"bob\"]\n"
			       "[Result \"1-0\"]\n"
			       "[Link \"https://www.chess.com/game/daily/777001\"]\n\n"
			    << moves16 << " 1-0\n\n";
		}

		scidBaseT dbase;
		ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
		gamenumT ni = 0, ns = 0, nu = 0;
		std::vector<gamenumT> updated;
		std::string errMsg;
		// Import the two seed games via standard PGN import so both exist in
		// the database before import_nodup runs.
		ASSERT_EQ(OK, dbase.importGames(ICodecDatabase::PGN,
		                                seedPath.string().c_str(), {}, errMsg));
		ASSERT_EQ(2u, dbase.numGames());
		ASSERT_EQ(16u, dbase.getIndexEntry(0)->GetNumHalfMoves());
		ASSERT_EQ(10u, dbase.getIndexEntry(1)->GetNumHalfMoves());

		ASSERT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
		                                     updatePath.string().c_str(), {},
		                                     errMsg, ni, ns, nu, updated));
		EXPECT_EQ(0u, ni);
		EXPECT_EQ(0u, ns);
		EXPECT_EQ(1u, nu);
		ASSERT_EQ(1u, updated.size());
		EXPECT_EQ(1u, updated[0]);
		EXPECT_EQ(16u, dbase.getIndexEntry(1)->GetNumHalfMoves());
		EXPECT_EQ(RESULT_White, dbase.getIndexEntry(1)->GetResult());
	}

	// Case 2: a 12-ply linkless copy precedes a 10-ply linked copy. Importing
	// the 16-ply linked copy must upgrade game 1 (the linked copy), not game 0.
	{
		{
			std::ofstream out(seedPath);
			out << "[Event \"Live\"]\n[Site \"?\"]\n[Date \"2026.05.01\"]\n"
			       "[Round \"1\"]\n[White \"alice\"]\n[Black \"bob\"]\n"
			       "[Result \"*\"]\n\n"
			    << moves12 << " *\n\n";
			out << "[Event \"Live\"]\n[Site \"Chess.com\"]\n[Date \"2026.05.01\"]\n"
			       "[Round \"1\"]\n[White \"alice\"]\n[Black \"bob\"]\n"
			       "[Result \"*\"]\n"
			       "[Link \"https://www.chess.com/game/daily/777002\"]\n\n"
			    << moves10 << " *\n\n";
		}
		{
			std::ofstream out(updatePath);
			out << "[Event \"Live\"]\n[Site \"Chess.com\"]\n[Date \"2026.05.01\"]\n"
			       "[Round \"1\"]\n[White \"alice\"]\n[Black \"bob\"]\n"
			       "[Result \"1-0\"]\n"
			       "[Link \"https://www.chess.com/game/daily/777002\"]\n\n"
			    << moves16 << " 1-0\n\n";
		}

		scidBaseT dbase;
		ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
		gamenumT ni = 0, ns = 0, nu = 0;
		std::vector<gamenumT> updated;
		std::string errMsg;
		ASSERT_EQ(OK, dbase.importGames(ICodecDatabase::PGN,
		                                seedPath.string().c_str(), {}, errMsg));
		ASSERT_EQ(2u, dbase.numGames());

		ASSERT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
		                                     updatePath.string().c_str(), {},
		                                     errMsg, ni, ns, nu, updated));
		EXPECT_EQ(0u, ni);
		EXPECT_EQ(0u, ns);
		EXPECT_EQ(1u, nu);
		ASSERT_EQ(1u, updated.size());
		EXPECT_EQ(1u, updated[0]);
		EXPECT_EQ(12u, dbase.getIndexEntry(0)->GetNumHalfMoves());
		EXPECT_EQ(16u, dbase.getIndexEntry(1)->GetNumHalfMoves());
	}

	std::filesystem::remove(seedPath);
	std::filesystem::remove(updatePath);
}

TEST_F(Test_Scidbase, importGamesNoDup_preservesLichessSiteOnLinklessUpgrade) {
	const std::string moves10 =
	    "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7";
	const std::string moves16 = moves10 + " 6. Re1 b5 7. Bb3 d6 8. c3 O-O";

	const auto lichessPath = std::filesystem::temp_directory_path() /
	                         "scid_import_nodup_lichess_preserve_1.pgn";
	const auto linklessPath = std::filesystem::temp_directory_path() /
	                          "scid_import_nodup_lichess_preserve_2.pgn";
	{
		std::ofstream out(lichessPath);
		out << "[Event \"Broadcast\"]\n"
		       "[Site \"https://lichess.org/AbCd1234\"]\n"
		       "[Date \"2026.05.10\"]\n[Round \"1\"]\n"
		       "[White \"Carlsen, Magnus\"]\n[Black \"Caruana, Fabiano\"]\n"
		       "[Result \"*\"]\n\n"
		    << moves10 << " *\n\n";
	}
	{
		std::ofstream out(linklessPath);
		out << "[Event \"Broadcast\"]\n[Site \"Oslo NOR\"]\n"
		       "[Date \"2026.05.10\"]\n[Round \"1.1\"]\n"
		       "[White \"Carlsen,M\"]\n[Black \"Caruana,F\"]\n"
		       "[Result \"1-0\"]\n\n"
		    << moves16 << " 1-0\n\n";
	}

	scidBaseT dbase;
	ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
	gamenumT ni = 0, ns = 0, nu = 0;
	std::vector<gamenumT> updated;
	std::string errMsg;

	ASSERT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
	                                     lichessPath.string().c_str(), {},
	                                     errMsg, ni, ns, nu, updated));
	ASSERT_EQ(1u, ni);

	ASSERT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
	                                     linklessPath.string().c_str(), {},
	                                     errMsg, ni, ns, nu, updated));
	EXPECT_EQ(0u, ni);
	EXPECT_EQ(0u, ns);
	EXPECT_EQ(1u, nu);
	ASSERT_EQ(1u, dbase.numGames());
	EXPECT_EQ(16u, dbase.getIndexEntry(0)->GetNumHalfMoves());

	Game stored;
	ASSERT_EQ(OK, dbase.getGame(*dbase.getIndexEntry(0), stored));
	EXPECT_STREQ("https://lichess.org/AbCd1234", stored.GetSiteStr());

	// Re-importing the shorter Lichess copy still matches by Site URL and skips.
	ASSERT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
	                                     lichessPath.string().c_str(), {},
	                                     errMsg, ni, ns, nu, updated));
	EXPECT_EQ(0u, ni);
	EXPECT_EQ(1u, ns);
	EXPECT_EQ(0u, nu);

	std::filesystem::remove(lichessPath);
	std::filesystem::remove(linklessPath);
}

TEST_F(Test_Scidbase, importGamesNoDup_ignoresUnicodePunctuationAndSpacesInNames) {
	const std::string moves =
	    "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7 1-0\n\n";
	auto makeGame = [&](const std::string& white, const std::string& black) {
		return "[Event \"Open\"]\n[Site \"?\"]\n[Date \"2026.06.01\"]\n"
		       "[Round \"1\"]\n[White \"" + white + "\"]\n[Black \"" + black +
		       "\"]\n[Result \"1-0\"]\n\n" + moves;
	};

	const auto path1 = std::filesystem::temp_directory_path() /
	                   "scid_import_nodup_unicode_punct_1.pgn";
	const auto path2 = std::filesystem::temp_directory_path() /
	                   "scid_import_nodup_unicode_punct_2.pgn";
	{
		std::ofstream out(path1);
		// Curly apostrophe (U+2019), en-dash (U+2013), NBSP (U+00A0),
		// and Cyrillic letters (must still be treated as letters).
		out << makeGame("O\xE2\x80\x99Neill, Paul",
		                "Vachier\xE2\x80\x93Lagrave, Maxime");
		out << makeGame("Carlsen,\xC2\xA0Magnus",
		                "\xD0\x9A\xD0\xB0\xD1\x80\xD0\xBF\xD0\xBE\xD0\xB2, "
		                "\xD0\x90\xD0\xBD\xD0\xB0\xD1\x82\xD0\xBE\xD0\xBB\xD0\xB8\xD0\xB9");
	}
	{
		std::ofstream out(path2);
		out << makeGame("O'Neill,P", "Vachier-Lagrave,M");
		out << makeGame("Carlsen,M",
		                "\xD0\x9A\xD0\xB0\xD1\x80\xD0\xBF\xD0\xBE\xD0\xB2,\xD0\x90");
	}

	scidBaseT dbase;
	ASSERT_EQ(OK, dbase.open("MEMORY", FMODE_Create, "Memory"));
	gamenumT ni = 0, ns = 0, nu = 0;
	std::vector<gamenumT> updated;
	std::string errMsg;

	ASSERT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
	                                     path1.string().c_str(), {}, errMsg, ni,
	                                     ns, nu, updated));
	EXPECT_EQ(2u, ni);

	ASSERT_EQ(OK, dbase.importGamesNoDup(ICodecDatabase::PGN,
	                                     path2.string().c_str(), {}, errMsg, ni,
	                                     ns, nu, updated));
	EXPECT_EQ(0u, ni);
	EXPECT_EQ(2u, ns);
	EXPECT_EQ(0u, nu);
	EXPECT_EQ(2u, dbase.numGames());

	std::filesystem::remove(path1);
	std::filesystem::remove(path2);
}
