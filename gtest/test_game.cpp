/*
 * Copyright (C) 2017 Fulvio Benini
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

#include "game.h"
#include "pgnparse.h"
#include "scidbase.h"
#include <algorithm>
#include <bytebuf.h>
#include <cstring>
#include <dstring.h>
#include <gtest/gtest.h>
#include <memory>
#include <random>

namespace {

const char *gameUTF8 = SCID_TESTDIR "res_gameUTF8.pgn";
const char *gameLatin1 = SCID_TESTDIR "res_gameLatin1.pgn";
const char *gameLatin1Conv = SCID_TESTDIR "res_gameLatin1expected.pgn";

} // namespace

TEST(Test_Game, clone) {
  for (auto filename : {gameUTF8, gameLatin1, gameLatin1Conv}) {

    scidBaseT dbase;
    ASSERT_EQ(OK, dbase.open("PGN", FMODE_Both, filename));
    ASSERT_NE(nullptr, dbase.getIndexEntry_bounds(0));

    Game game;
    ASSERT_EQ(OK, dbase.getGame(*dbase.getIndexEntry(0), game));

    std::mt19937 re(std::random_device{}());
    game.MoveToLocationInPGN(std::uniform_int_distribution<>{0, 500}(re));

    std::unique_ptr<Game> clone{game.clone()};

    ASSERT_EQ(clone->GetPgnOffset(), game.GetPgnOffset());

    auto board = game.currentPos()->GetBoard();
    ASSERT_TRUE(std::equal(board, board + 66, clone->currentPos()->GetBoard()));

    char sanGame[12] = {};
    game.GetSAN(sanGame);
    char sanClone[12] = {};
    clone->GetSAN(sanClone);
    ASSERT_STREQ(sanGame, sanClone);

    game.SetPgnFormat(PGN_FORMAT_Plain);
    game.ResetPgnStyle(PGN_STYLE_TAGS | PGN_STYLE_VARS | PGN_STYLE_COMMENTS |
                       PGN_STYLE_SCIDFLAGS);
    auto pgnGame = game.WriteToPGN(75, true);

    clone->SetPgnFormat(PGN_FORMAT_Plain);
    clone->ResetPgnStyle(PGN_STYLE_TAGS | PGN_STYLE_VARS | PGN_STYLE_COMMENTS |
                         PGN_STYLE_SCIDFLAGS);
    auto pgnClone = clone->WriteToPGN(75, true);

    ASSERT_TRUE(std::equal(pgnClone.first, pgnClone.first + pgnClone.second,
                           pgnGame.first, pgnGame.first + pgnGame.second));
  }
}

TEST(Test_Game, locationInPGN) {
  for (auto filename : {gameUTF8, gameLatin1, gameLatin1Conv}) {

    scidBaseT dbase;
    ASSERT_EQ(OK, dbase.open("PGN", FMODE_Both, filename));
    ASSERT_NE(nullptr, dbase.getIndexEntry_bounds(0));

    Game game;
    auto bufGame = dbase.getGame(*dbase.getIndexEntry(0));
    ASSERT_TRUE(bufGame);
    ASSERT_EQ(OK, game.DecodeMovesOnly(bufGame));

    unsigned location = 1;
    game.MoveToStart();
    while (true) {
      ++location;
      errorT errForward = game.MoveForwardInPGN();
      if (errForward != OK) {
        ASSERT_EQ(errForward, game.MoveToLocationInPGN(location));
        break;
      }

      ASSERT_EQ(location, game.GetLocationInPGN());
      if (!game.AtVarStart()) {
        ASSERT_EQ(location, game.GetPgnOffset());
      }

      std::string san = game.GetNextSAN();
      auto ply1 = game.GetCurrentPly();
      game.MoveToLocationInPGN(location);
      auto ply2 = game.GetCurrentPly();
      ASSERT_EQ(ply1, ply2);
      ASSERT_EQ(location, game.GetLocationInPGN());
      ASSERT_TRUE(san == game.GetNextSAN());
    }
  }
}

TEST(Test_Game, MoveToStart_MoveToEnd) {
  scidBaseT dbase;
  ASSERT_EQ(OK, dbase.open("PGN", FMODE_Both, gameUTF8));
  auto ie = dbase.getIndexEntry_bounds(0);
  ASSERT_NE(nullptr, ie);

  auto randomEngine = std::mt19937(std::random_device{}());
  auto distribution = std::uniform_int_distribution<>{2, 500};
  Game game;
  ASSERT_EQ(OK, dbase.getGame(*ie, game));

  for (int i = 0; i < 10; i++) {
    game.MoveToLocationInPGN(distribution(randomEngine));
    ASSERT_NE(0, game.GetCurrentPly());
    game.MoveToStart(); // Move to start from any position
    EXPECT_EQ(0, game.GetCurrentPly());
  }
  game.MoveToStart(); // Move to start from start
  EXPECT_EQ(0, game.GetCurrentPly());
  game.MoveToEnd(); // Move to end from start
  EXPECT_EQ(149, game.GetCurrentPly());
  game.MoveToEnd(); // Move to end from end
  EXPECT_EQ(149, game.GetCurrentPly());
  for (int i = 0; i < 10; i++) {
    game.MoveToLocationInPGN(distribution(randomEngine));
    game.MoveToEnd(); // Move to end from any position
    EXPECT_EQ(149, game.GetCurrentPly());
  }
}

TEST(Test_Game, viewTagPairs) {
  Game game;

  // Expect to visit the STR even for an empty game
  std::vector<std::pair<std::string, std::string>> expected_STR = {
      {"Event", ""}, {"Site", ""},  {"Date", "????.??.??"}, {"Round", ""},
      {"White", ""}, {"Black", ""}, {"Result", "*"}};
  std::vector<std::pair<std::string, std::string>> result_STR;
  game.viewTagPairs([&](const char *tag, const char *value) {
    result_STR.emplace_back(tag, value);
  });
  EXPECT_TRUE(std::equal(expected_STR.begin(), expected_STR.end(),
                         result_STR.begin(), result_STR.end()));

  // Set all possible tag-pair types and expect to visit them all
  std::vector<std::pair<std::string, std::string>> expected_extra;
  expected_STR[4].second = "white player";
  game.SetWhiteStr(expected_STR[4].second.c_str());
  expected_STR[5].second = "black \\player\"";
  game.SetBlackStr(expected_STR[5].second.c_str());
  expected_STR[2].second = "2018.06.11";
  game.SetDate(date_parsePGNTag("2018.06.11", 10));
  const char *white_elo = "2800";
  expected_extra.emplace_back("WhiteRapid", white_elo);
  game.setRating(WHITE, "Rapid", 5, {white_elo, white_elo + 4});
  expected_extra.emplace_back("BlackElo", "2650");
  game.SetBlackElo(2650);
  expected_extra.emplace_back("ECO", "A01");
  game.SetEco(eco_FromString("A01"));
  expected_extra.emplace_back("EventDate", "2018.06.01");
  game.SetEventDate(date_parsePGNTag("2018.06.01", 10));
  expected_extra.emplace_back("UTCDate", "2018.06.10");
  game.addTag("UTCDate", "2018.06.10");
  expected_extra.emplace_back("UTF-8", (const char *)u8"Hell\u00F6");
  game.addTag(expected_extra.back().first.c_str(),
              expected_extra.back().second.c_str());
  expected_extra.emplace_back("special chars", R"(Escape\\\" and \n {}\")");
  game.addTag(expected_extra.back().first.c_str(),
              expected_extra.back().second.c_str());
  expected_STR[6].second = "0-1";
  game.SetResult(RESULT_Black);
  expected_extra.emplace_back(
      "FEN", "8/N2P1pk1/2n2q2/1P2pp2/5PN1/QKPp1P2/8/8 w - - 0 1");
  game.SetStartFen(expected_extra.back().second.c_str());
  expected_STR[0].second = "event nAme";
  game.SetEventStr("event nAme");
  expected_STR[3].second = "round 4";
  game.SetRoundStr("round 4");
  expected_STR[1].second = "a long site maybe in a long country";
  game.SetSiteStr("a long site maybe in a long country");

  // Expect to visit the STR (in order)
  result_STR.clear();
  game.viewTagPairs([&](const char *tag, const char *value) {
    result_STR.emplace_back(tag, value);
  });
  auto it = result_STR.begin();
  for (auto &exp : expected_STR) {
    EXPECT_EQ(exp, *it++);
  }
  for (auto &exp : expected_extra) {
    EXPECT_EQ(exp, *it++);
  }
  EXPECT_EQ(it, result_STR.end());
}

// An order without "Others" falls back to writing the non-standard tags at the
// end; that fallback must follow the "sort other tags" preference too.
TEST(Test_Game, writePgnSortsFallbackTags) {
  struct Restore {
    ~Restore() {
      Game::SetTagOrder("WhiteElo BlackElo ECO EventDate ScidFlags Others");
      Game::SetSortOtherTags(false);
    }
  } restore;

  Game game;
  game.addTag("Zeta", "z");
  game.addTag("Alpha", "a");
  Game::SetTagOrder("ECO"); // no "Others": the safety net emits the extras
  Game::SetSortOtherTags(true);
  game.ResetPgnStyle(PGN_STYLE_TAGS);

  auto pgn = game.WriteToPGN();
  std::string text(pgn.first, pgn.second);
  auto alpha = text.find("[Alpha ");
  auto zeta = text.find("[Zeta ");
  ASSERT_NE(std::string::npos, alpha) << text;
  ASSERT_NE(std::string::npos, zeta) << text;
  EXPECT_LT(alpha, zeta) << text;
}

TEST(Test_Game, empty_tag_name) {
  std::vector<unsigned char> encodedGame;
  {
    Game game;
    game.addTag("Normal tag ", "normal  value");
    game.addTag("", "empty tag name");
    game.addTag("Annotator", "common tag");
    EXPECT_EQ(game.GetExtraTags().size(), 3);

    game.Encode(encodedGame);
  }

  ByteBuffer bbuf(encodedGame.data(), encodedGame.size());
  int i = 0;
  bbuf.decodeTags([&i](auto tag_name, auto tag_value) {
    if (i++ == 0) {
      EXPECT_EQ(tag_name, "Normal tag ");
      EXPECT_EQ(tag_value, "normal  value");
    } else {
      EXPECT_EQ(tag_name, "Annotator");
      EXPECT_EQ(tag_value, "common tag");
    }
  });
  EXPECT_EQ(i, 2);
}

TEST(Test_Game, encodeFEN) {
  std::vector<unsigned char> encodedGame;
  const char *kiwipete =
      "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1";
  {
    Game game;
    game.SetStartFen(kiwipete);
    game.Encode(encodedGame);
  }
  {
    ByteBuffer bbuf(encodedGame.data(), encodedGame.size());
    Game game;
    game.DecodeMovesOnly(bbuf);
    game.MoveToStart();
    char str[1024];
    game.currentPos()->PrintFEN(str);
    EXPECT_STREQ(kiwipete, str);
  }
}

TEST(Test_Game, currentPosUCI_startpos) {
  std::string_view pgn = "1.d4 (1.e4 e5 ( 1...c5)) (1.c4) 1...d5 2.c4";
  Game game;
  pgn::parse_game({pgn.data(), pgn.data() + pgn.size()}, PgnVisitor{game});

  const std::pair<unsigned, const char *> expected[] = {
      {0, "position startpos moves"},
      {1, "position startpos moves"},
      {2, "position startpos moves d2d4"},
      {3, "position startpos moves"},
      {4, "position startpos moves e2e4"},
      {5, "position startpos moves e2e4 e7e5"},
      {6, "position startpos moves e2e4"},
      {7, "position startpos moves e2e4 c7c5"},
      {8, "position startpos moves"},
      {9, "position startpos moves c2c4"},
      {10, "position startpos moves d2d4 d7d5"},
      {11, "position startpos moves d2d4 d7d5 c2c4"}};
  for (auto [pos, str] : expected) {
    game.MoveToLocationInPGN(pos);
    EXPECT_EQ(str, game.currentPosUCI());
  }
}

TEST(Test_Game, currentPosUCI_fen) {
  std::string_view pgn =
      "[FEN 8/8/8/8/2p5/1k1p4/p4N2/2K5 w - - 0 198]\n"
      "198.Kd2 ( 198.Nxd3 a1=R+ 199.Kd2 cxd3 )198...a1=Q 199.Ke3 Qe1+ 0-1";
  Game game;
  pgn::parse_game({pgn.data(), pgn.data() + pgn.size()}, PgnVisitor{game});

  const std::pair<unsigned, const char *> expected[] = {

      {0, "position fen 8/8/8/8/2p5/1k1p4/p4N2/2K5 w - - 0 198 moves"},
      {1, "position fen 8/8/8/8/2p5/1k1p4/p4N2/2K5 w - - 0 198 moves"},
      {2, "position fen 8/8/8/8/2p5/1k1p4/p4N2/2K5 w - - 0 198 moves c1d2"},
      {3, "position fen 8/8/8/8/2p5/1k1p4/p4N2/2K5 w - - 0 198 moves"},
      {4, "position fen 8/8/8/8/2p5/1k1p4/p4N2/2K5 w - - 0 198 moves f2d3"},
      {5,
       "position fen 8/8/8/8/2p5/1k1p4/p4N2/2K5 w - - 0 198 moves f2d3 a2a1r"},
      {6, "position fen 8/8/8/8/2p5/1k1p4/p4N2/2K5 w - - 0 198 moves f2d3 "
          "a2a1r c1d2"},
      {7, "position fen 8/8/8/8/2p5/1k1p4/p4N2/2K5 w - - 0 198 moves f2d3 "
          "a2a1r c1d2 c4d3"},
      {8,
       "position fen 8/8/8/8/2p5/1k1p4/p4N2/2K5 w - - 0 198 moves c1d2 a2a1q"},
      {9, "position fen 8/8/8/8/2p5/1k1p4/p4N2/2K5 w - - 0 198 moves c1d2 "
          "a2a1q d2e3"},
      {10, "position fen 8/8/8/8/2p5/1k1p4/p4N2/2K5 w - - 0 198 moves c1d2 "
           "a2a1q d2e3 a1e1"}

  };
  for (auto [pos, str] : expected) {
    game.MoveToLocationInPGN(pos);
    EXPECT_EQ(str, game.currentPosUCI());
  }
}

TEST(Test_Game, mainLineUCI_standard_start) {
	std::string_view pgn = "1.e4 e5 2.Nf3 Nc6 3.Bb5 a6 1/2-1/2";
	Game game;
	pgn::parse_game({pgn.data(), pgn.data() + pgn.size()}, PgnVisitor{game});

	auto result = game.mainLineUCI();

	std::vector<std::string> expected = {"position startpos moves",
	                                     "e2e4",
	                                     "e7e5",
	                                     "g1f3",
	                                     "b8c6",
	                                     "f1b5",
	                                     "a7a6"};
	EXPECT_EQ(expected, result);
}

TEST(Test_Game, mainLineUCI_fen) {
	std::string_view pgn = "[FEN \"8/8/8/8/2p5/1k1p4/p4N2/2K5 w - - 0 198\"]\n"
	                       "198.Kd2 a1=Q 199.Ke3 Qe1+ 0-1";
	Game game;
	pgn::parse_game({pgn.data(), pgn.data() + pgn.size()}, PgnVisitor{game});

	auto result = game.mainLineUCI();

	std::vector<std::string> expected = {
	    "position fen 8/8/8/8/2p5/1k1p4/p4N2/2K5 w - - 0 198 moves", "c1d2",
	    "a2a1q", "d2e3", "a1e1"};
	EXPECT_EQ(expected, result);
}

TEST(Test_Game, mainLineUCI_empty_game) {
	Game game;

	auto result = game.mainLineUCI();

	std::vector<std::string> expected = {"position startpos moves"};
	EXPECT_EQ(expected, result);
}

TEST(Test_Game, mainLineUCI_castling) {
	std::string_view pgn = "1.e4 e5 2.Nf3 Nc6 3.Bc4 Bc5 4.O-O Nf6 5.d3 O-O *";
	Game game;
	pgn::parse_game({pgn.data(), pgn.data() + pgn.size()}, PgnVisitor{game});

	auto result = game.mainLineUCI();

	std::vector<std::string> expected = {"position startpos moves",
	                                     "e2e4",
	                                     "e7e5",
	                                     "g1f3",
	                                     "b8c6",
	                                     "f1c4",
	                                     "f8c5",
	                                     "e1g1",
	                                     "g8f6",
	                                     "d2d3",
	                                     "e8g8"};
	EXPECT_EQ(expected, result);
}

TEST(Test_Game, mainLineUCI_ignores_variations) {
	std::string_view pgn = "1.e4 e5 (1...c5 2.Nf3) 2.Nf3 *";
	Game game;
	pgn::parse_game({pgn.data(), pgn.data() + pgn.size()}, PgnVisitor{game});

	auto result = game.mainLineUCI();

	std::vector<std::string> expected = {"position startpos moves", "e2e4",
	                                     "e7e5", "g1f3"};
	EXPECT_EQ(expected, result);
}

TEST(Test_Game, mainLineUCI_with_null_move) {
	std::string_view pgn =
	    "[FEN \"rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1\"]\n"
	    "1...e5 2.-- d5 3.exd5 *";
	Game game;
	pgn::parse_game({pgn.data(), pgn.data() + pgn.size()}, PgnVisitor{game});

	auto result = game.mainLineUCI();

	std::vector<std::string> expected = {
	    "position fen rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 "
	    "1 moves",
	    "e7e5",
	    "position fen rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - "
	    "1 2 moves",
	    "d7d5", "e4d5"};
	EXPECT_EQ(expected, result);
}

TEST(Test_Game, mainLineUCI_multiple_null_moves) {
	std::string_view pgn = "1.e4 -- 2.d4 -- 3.c4 -- 4.Nf3 *";
	Game game;
	pgn::parse_game({pgn.data(), pgn.data() + pgn.size()}, PgnVisitor{game});

	auto result = game.mainLineUCI();

	std::vector<std::string> expected = {
	    "position startpos moves",
	    "e2e4",
	    "position fen rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 1 "
	    "2 moves",
	    "d2d4",
	    "position fen rnbqkbnr/pppppppp/8/8/3PP3/8/PPP2PPP/RNBQKBNR w KQkq - 1 "
	    "3 moves",
	    "c2c4",
	    "position fen rnbqkbnr/pppppppp/8/8/2PPP3/8/PP3PPP/RNBQKBNR w KQkq - 1 "
	    "4 moves",
	    "g1f3"};
	EXPECT_EQ(expected, result);
}

// NAGs 141-145 (the ChessBase prefix symbols, which Lichess drops) become a
// comment after the move only when asked; the other NAGs, 140 and 146
// included, stay as they are.
TEST(Test_Game, writePgnNagComments) {
  std::string_view pgn =
      "1.e4 $140 $142 {note} e5 $1 $143 2.Nf3 $14 $141 $145 Nc6 $144 $146 *";
  Game game;
  PgnParseLog pgnLog;
  ASSERT_TRUE(pgnParseGame(pgn.data(), pgn.size(), game, pgnLog));
  auto write = [&](uint32_t style) {
    game.ResetPgnStyle(PGN_STYLE_COMMENTS | style);
    auto res = game.WriteToPGN();
    return std::string(res.first, res.second);
  };
  const auto plain = write(0);
  EXPECT_NE(std::string::npos, plain.find("1.e4 $140 $142 {note} 1...e5 $1 $143"))
      << plain;
  const auto text = write(PGN_STYLE_NAG_COMMENTS);
  EXPECT_NE(std::string::npos,
            text.find("1.e4 $140 {Better move} {note} 1...e5 $1 {Worse move} "
                      "2.Nf3 $14 {Aimed against, Editor's remark} "
                      "Nc6 $146 {Equivalent move}"))
      << text;
  EXPECT_EQ(std::string::npos, text.find("$14 $")) << text;
}

TEST(Test_Game, illegalPGN_Castling) {
  std::string_view pgn = "1.e4 e5 2.Nf3 Nf6 3.Be2 Be7 4.O-O O-O 5.O-O";
  Game game;
  PgnParseLog pgnLog;
  EXPECT_FALSE(pgnParseGame(pgn.data(), pgn.size(), game, pgnLog));
  EXPECT_FALSE(pgnLog.log.empty());
  char fen[256];
  game.MoveToEnd();
  game.currentPos()->PrintFEN(fen);
  EXPECT_STREQ(fen,
               "rnbq1rk1/ppppbppp/5n2/4p3/4P3/5N2/PPPPBPPP/RNBQ1RK1 w - - 6 5");
  game.MoveBackup();
  game.currentPos()->PrintFEN(fen);
  EXPECT_STREQ(fen,
               "rnbqk2r/ppppbppp/5n2/4p3/4P3/5N2/PPPPBPPP/RNBQ1RK1 b kq - 5 4");
}

TEST(Test_Game, illegalPGN_KingCapture) {
  std::string_view pgn = "1.d4 e6 2.e4 Bb4+ 3.-- Be1";
  Game game;
  PgnParseLog pgnLog;
  EXPECT_FALSE(pgnParseGame(pgn.data(), pgn.size(), game, pgnLog));
  EXPECT_FALSE(pgnLog.log.empty());
  char fen[256];
  game.MoveToEnd();
  game.currentPos()->PrintFEN(fen);
  EXPECT_STREQ(
      fen, "rnbqk1nr/pppp1ppp/4p3/8/1b1PP3/8/PPP2PPP/RNBQKBNR w KQkq - 1 3");
}

namespace {

/// Replace the move after the first comment with @e movecode
auto make_invalid(unsigned char movecode, std::string_view pgn) {
  std::vector<unsigned char> data;
  Game g;
  pgn::parse_game({pgn.data(), pgn.data() + pgn.size()}, PgnVisitor{g});
  g.Encode(data);
  auto comment_tag = std::find(data.begin(), data.end(), 12);
  if (comment_tag != data.end())
    *++comment_tag = movecode;
  return data;
}

template <typename DataT> std::string decode_gameview(DataT const &data) {
  auto bbuf = ByteBuffer{data.data() + 1, data.size()};
  auto fen = bbuf.decodeStartBoard().second;
  if (fen) {
    Position startPos;
    startPos.ReadFromFEN(fen);
    return GameView(bbuf, startPos).getMoveSAN(0, 99);
  }
  return GameView(bbuf).getMoveSAN(0, 99);
}

template <typename DataT> std::string decode_game(DataT const &data) {
  auto bbuf = ByteBuffer{data.data(), data.size()};
  Game game;
  game.DecodeMovesOnly(bbuf);
  game.MoveToStart();
  std::string moves;
  do {
    moves += ' ';
    moves.append(game.GetNextSAN());
  } while (game.MoveForward() == OK);
  moves.erase(0, 1);
  return moves;
}
} // namespace

TEST(Test_Game, illegalSCID4_Castling) {
  // The castling rook's index may change when another piece is captured.
  auto change_idx = make_invalid(
      0, // unchanged, valid sequence
      "[FEN kr6/8/8/8/8/8/8/1NB1K2R b K - 0 1]\n 1...Rxb1 2.O-O Kb7 3.Rf7+");
  EXPECT_EQ(decode_game(change_idx), "Rxb1 O-O Kb7 Rf7+ ");
  EXPECT_EQ(decode_gameview(change_idx), "1...Rxb1  2.O-O Kb7  3.Rf7+");

  // Chess960. Allowed by gameview.
  auto chess960 = make_invalid(
      9, // replace null-move with long castle
      "[FEN bnrbkrqn/pppppppp/8/8/8/8/PPPPPPPP/BNRBKRQN w KQkq - 0 1]\n"
      "1.b3 Ng6 2.e4 e5 3.Ng3 Nc6 4.f3 Bg5 5.Be2 a6 6.Nc3 d6 7.Nd5 {_} -- "
      "8.Nf5");
  EXPECT_EQ(decode_game(chess960),
            "b3 Ng6 e4 e5 Ng3 Nc6 f3 Bg5 Be2 a6 Nc3 d6 Nd5 O-O-O Nf5 ");
  EXPECT_EQ(decode_gameview(chess960),
            "1.b3 Ng6  2.e4 e5  3.Ng3 Nc6  4.f3 Bg5  5.Be2 a6  6.Nc3 d6  "
            "7.Nd5 O-O-O  8.Nf5");

  // Illegal castling. Allowed by both gameview and game.
  // The chess rules for castling (king not in check, empty squares between
  // the rook and the king final positions) are not enforced.
  auto obstacles = make_invalid(9, // replace 4.h4 with O-O-O
                                "1.d4 d5 2.Qd3 Nf6 3.Bg5 Nc6 {_} 4.h4");
  EXPECT_EQ(decode_game(obstacles), "d4 d5 Qd3 Nf6 Bg5 Nc6 O-O-O ");
  EXPECT_EQ(decode_gameview(obstacles),
            "1.d4 d5  2.Qd3 Nf6  3.Bg5 Nc6  4.O-O-O");

  auto check =
      make_invalid(10, // replace 5...h5 with O-O
                   "1.d4 d5 2.Nf3 e6 3.e3 Nf6 4.Nc3 Be7 5.Bb5+ {_} h5");
  EXPECT_EQ(decode_game(check), "d4 d5 Nf3 e6 e3 Nf6 Nc3 Be7 Bb5+ O-O ");
  EXPECT_EQ(decode_gameview(check),
            "1.d4 d5  2.Nf3 e6  3.e3 Nf6  4.Nc3 Be7  5.Bb5+ O-O");

  // Castle twice. Allowed by gameview: no changes to the board; the notations
  // is wrongly reported as O-O-O because the rook is to the left of the king.
  auto twice =
      make_invalid(10, // replace 5.a4 with O-O
                   "1.e4 e5 2.Nf3 Nf6 3.Be2 Be7 4.O-O O-O {_} 5.a4 a5 6.Kh1");
  EXPECT_EQ(decode_game(twice), "e4 e5 Nf3 Nf6 Be2 Be7 O-O O-O ");
  EXPECT_EQ(decode_gameview(twice),
            "1.e4 e5  2.Nf3 Nf6  3.Be2 Be7  4.O-O O-O  5.O-O-O a5  6.Kh1");

  // Moved rook. Allowed by gameview: the rook is moved to D1
  auto moved_rook = make_invalid(
      9, // replace 2.c4 with O-O-O
      "[FEN r3k2r/2p2p2/2pq1p2/p2pp2p/P2PP2P/2PQ1P2/2P2P2/R3K2R w KQkq]\n"
      "1.Ra3 Rh6 {_} 2.c4 O-O-O 3. Ra2");
  EXPECT_EQ(decode_game(moved_rook), "Ra3 Rh6 ");
  EXPECT_EQ(decode_gameview(moved_rook), "1.Ra3 Rh6  2.O-O O-O-O  3.Rd2");

  // No rook
  auto no_rook =
      make_invalid(9, // replace 2.c4 with O-O-O
                   "[FEN 2k2r2/ppp5/8/8/8/2P1N2R/5PP1/4K3 b - - 0 1]\n"
                   "1...a5 {_} 2.c4 a4 3.Rh5");
  EXPECT_EQ(decode_game(no_rook), "a5 ");
  EXPECT_EQ(decode_gameview(no_rook), "1...a5");

  // Captured rook
  auto captured_rook = make_invalid(
      9, // replace 4..f5 with O-O-O
      "[FEN r3k2r/2p2p2/2pq1p2/p2pp2p/P2PP2P/2PQ1P2/2P2P2/R3K2R w KQkq]\n"
      "1.Qa6 c5 2.Qxa8+ Qd8 3.Qc6+ Qd7 4.O-O {_} f5 5.Kh1 Kd8");
  EXPECT_EQ(decode_game(captured_rook), "Qa6 c5 Qxa8+ Qd8 Qc6+ Qd7 O-O ");
  EXPECT_EQ(decode_gameview(captured_rook),
            "1.Qa6 c5  2.Qxa8+ Qd8  3.Qc6+ Qd7  4.O-O");

  // occupied squares. Allowed by gameview: both pieces will be present on the
  // same square. The previous piece can be moved.
  auto occ_king =
      make_invalid(0, // replace 2.Nf3 with a null move
                   "1.e4 e5 {_} 2.Nf3 Nf6 3.Be2 Be7 4.O-O O-O 5.Kh1 a5 6.Nxe5");
  EXPECT_EQ(decode_game(occ_king), "e4 e5 -- Nf6 Be2 Be7 ");
  EXPECT_EQ(decode_gameview(occ_king),
            "1.e4 e5  2.-- Nf6  3.Be2 Be7  4.O-O O-O  5.Kh1 a5  6.Nf3");

  auto occ_rook =
      make_invalid(0, // replace 3...Be7 with a null move
                   "1.e4 e5 2.Nf3 Nf6 3.Be2 {_} Be7 4.O-O O-O 5.Kh1");
  EXPECT_EQ(decode_game(occ_rook), "e4 e5 Nf3 Nf6 Be2 -- O-O ");
  EXPECT_EQ(decode_gameview(occ_rook),
            "1.e4 e5  2.Nf3 Nf6  3.Be2 --  4.O-O O-O  5.Kh1");
}

TEST(Test_Game, illegalSCID4_KingCapture) {
  auto data = make_invalid(0, // null move
                           "1.d4 e6 2.e4 Bb4+ {_} 3.Ke2 Be1 4.Ke1");
  EXPECT_EQ(decode_gameview(data), "1.d4 e6  2.e4 Bb4+  3.-- Bxe1  4.a4");
  EXPECT_EQ(decode_game(data), "d4 e6 e4 Bb4+ -- ");
}

// ================================================================
// Tests for game_parseNag: symbolic NAG parsing
// ================================================================

TEST(Test_Game, parseNag_moves) {
  auto parse = [](const char *s) {
    return game_parseNag({s, s + std::strlen(s)});
  };
  // Move quality annotations
  EXPECT_EQ(NAG_GoodMove, parse("!"));
  EXPECT_EQ(NAG_PoorMove, parse("?"));
  EXPECT_EQ(NAG_ExcellentMove, parse("!!"));
  EXPECT_EQ(NAG_Blunder, parse("??"));
  EXPECT_EQ(NAG_InterestingMove, parse("!?"));
  EXPECT_EQ(NAG_DubiousMove, parse("?!"));
  EXPECT_EQ(NAG_OnlyMove, parse("[]"));
}

TEST(Test_Game, parseNag_positional) {
  auto parse = [](const char *s) {
    return game_parseNag({s, s + std::strlen(s)});
  };
  // Positional evaluations
  EXPECT_EQ(NAG_Equal, parse("="));
  EXPECT_EQ(NAG_Unclear, parse("~"));
  EXPECT_EQ(NAG_WhiteSlight, parse("+="));
  EXPECT_EQ(NAG_WhiteSlight, parse("+/="));
  EXPECT_EQ(NAG_BlackSlight, parse("=+"));
  EXPECT_EQ(NAG_BlackSlight, parse("=/+"));
  EXPECT_EQ(NAG_WhiteClear, parse("+/-"));
  EXPECT_EQ(NAG_BlackClear, parse("-/+"));
  EXPECT_EQ(NAG_WhiteDecisive, parse("+-"));
  EXPECT_EQ(NAG_BlackDecisive, parse("-+"));
  EXPECT_EQ(NAG_WhiteCrushing, parse("+--"));
  EXPECT_EQ(NAG_BlackCrushing, parse("--+"));
  EXPECT_EQ(NAG_Compensation, parse("=/&"));
  EXPECT_EQ(NAG_Compensation, parse("~="));
}

TEST(Test_Game, parseNag_attacks_and_counterplay) {
  auto parse = [](const char *s) {
    return game_parseNag({s, s + std::strlen(s)});
  };
  EXPECT_EQ(NAG_WithAttack, parse("+>"));
  EXPECT_EQ(NAG_WithBlackAttack, parse("->"));
  EXPECT_EQ(NAG_SlightCounterPlay, parse("<+>"));
  EXPECT_EQ(NAG_BlackSlightCounterPlay, parse("<->"));
  EXPECT_EQ(NAG_CounterPlay, parse("<++>"));
  EXPECT_EQ(NAG_BlackCounterPlay, parse("<-->"));
  EXPECT_EQ(NAG_DecisiveCounterPlay, parse("<+++>"));
  EXPECT_EQ(NAG_BlackDecisiveCounterPlay, parse("<--->"));
}

TEST(Test_Game, parseNag_spatial_and_misc) {
  auto parse = [](const char *s) {
    return game_parseNag({s, s + std::strlen(s)});
  };
  // Kingside/Queenside
  EXPECT_EQ(NAG_SlightKingSide, parse(">"));
  EXPECT_EQ(NAG_ModerateKingSide, parse(">>"));
  EXPECT_EQ(NAG_KingSide, parse(">>>"));
  EXPECT_EQ(NAG_SlightQueenSide, parse("<"));
  EXPECT_EQ(NAG_ModerateQueenSide, parse("<<"));
  EXPECT_EQ(NAG_QueenSide, parse("<<<"));

  // Centre
  EXPECT_EQ(NAG_SlightCentre, parse("[+]"));
  EXPECT_EQ(NAG_Centre, parse("[++]"));

  // Zugzwang
  EXPECT_EQ(NAG_ZugZwang, parse("ZZ"));
  EXPECT_EQ(NAG_BlackZugZwang, parse("zz"));

  // Special symbols
  EXPECT_EQ(NAG_Novelty, parse("N"));
  EXPECT_EQ(NAG_Diagram, parse("D"));
  EXPECT_EQ(NAG_WeakPoint, parse("x"));
  EXPECT_EQ(NAG_BishopPair, parse("BB"));
  EXPECT_EQ(NAG_OppositeBishops, parse("Bb"));
  EXPECT_EQ(NAG_WithIdea, parse("/\\"));
  EXPECT_EQ(NAG_Diagonal, parse("/"));
  EXPECT_EQ(NAG_File, parse("<=>"));
  EXPECT_EQ(NAG_Ending, parse("_|_"));
  EXPECT_EQ(NAG_Without, parse("_|"));
  EXPECT_EQ(NAG_With, parse("|_"));
  EXPECT_EQ(NAG_Etc, parse("||"));
  EXPECT_EQ(NAG_BetterIs, parse("(_)"));
  EXPECT_EQ(NAG_VariousMoves, parse("R"));
  EXPECT_EQ(NAG_Comment, parse("RR"));
  EXPECT_EQ(NAG_See, parse("--"));
  EXPECT_EQ(NAG_SeparatedPawns, parse("o-o"));
  EXPECT_EQ(NAG_UnitedPawns, parse("oo"));
  EXPECT_EQ(NAG_PassedPawn, parse("o^"));
}

TEST(Test_Game, parseNag_numeric) {
  auto parse = [](const char *s) {
    return game_parseNag({s, s + std::strlen(s)});
  };
  EXPECT_EQ(1, parse("$1"));
  EXPECT_EQ(14, parse("$14"));
  EXPECT_EQ(201, parse("$201"));
  EXPECT_EQ(0, parse("$0"));
}

TEST(Test_Game, parseNag_invalid) {
  auto parse = [](const char *s) {
    return game_parseNag({s, s + std::strlen(s)});
  };
  EXPECT_EQ(0, parse(""));
  EXPECT_EQ(0, parse("!@"));
  EXPECT_EQ(0, parse("?@"));
  EXPECT_EQ(0, parse("+@"));
  EXPECT_EQ(0, parse("=@"));
  EXPECT_EQ(0, parse("B@"));
  EXPECT_EQ(0, parse("Zx"));
  EXPECT_EQ(0, parse("za"));
  EXPECT_EQ(0, parse("toolongstr"));
}

// ================================================================
// Tests for game_printNag: NAG to string conversion
// ================================================================

TEST(Test_Game, printNag_numeric) {
  char buf[16];
  game_printNag(0, buf, false, PGN_FORMAT_Plain);
  EXPECT_STREQ("", buf);

  game_printNag(1, buf, false, PGN_FORMAT_Plain);
  EXPECT_STREQ("$1", buf);

  game_printNag(14, buf, false, PGN_FORMAT_Plain);
  EXPECT_STREQ("$14", buf);

  game_printNag(201, buf, false, PGN_FORMAT_Plain);
  EXPECT_STREQ("$201", buf);
}

TEST(Test_Game, printNag_symbolic) {
  char buf[16];
  game_printNag(NAG_GoodMove, buf, true, PGN_FORMAT_Plain);
  EXPECT_STREQ("!", buf);

  game_printNag(NAG_Blunder, buf, true, PGN_FORMAT_Plain);
  EXPECT_STREQ("??", buf);

  // Non-standard NAGs have no PGN text form: plain output uses "$<n>".
  game_printNag(NAG_WhiteSlight, buf, true, PGN_FORMAT_Plain);
  EXPECT_STREQ("$14", buf);

  game_printNag(NAG_BlackDecisive, buf, true, PGN_FORMAT_Plain);
  EXPECT_STREQ("$19", buf);

  game_printNag(NAG_Diagram, buf, true, PGN_FORMAT_Plain);
  EXPECT_STREQ("$201", buf);

  // Display formats (colour, HTML) keep the readable symbols.
  game_printNag(NAG_WhiteSlight, buf, true, PGN_FORMAT_Color);
  EXPECT_STREQ("+=", buf);

  game_printNag(NAG_Diagram, buf, true, PGN_FORMAT_Color);
  EXPECT_STREQ("D", buf);

  game_printNag(NAG_Diagram, buf, true, PGN_FORMAT_HTML);
  EXPECT_STREQ("<i>(D)</i>", buf);

  // $143 (worse move) shows as "<", escaped for each display format's
  // markup; plain PGN keeps "$143", since "<" there reads as $60.
  game_printNag(143, buf, true, PGN_FORMAT_Color);
  EXPECT_STREQ("<lt>", buf);
  game_printNag(143, buf, true, PGN_FORMAT_HTML);
  EXPECT_STREQ("&lt;", buf);
  game_printNag(143, buf, true, PGN_FORMAT_Plain);
  EXPECT_STREQ("$143", buf);
}

// ================================================================
// Tests for transPieces: piece letter translation
// ================================================================

TEST(Test_Game, transPieces_english) {
  int saved = language;
  language = 0; // English, no translation
  char str[] = "KQRBNPkqrbnp";
  transPieces(str);
  EXPECT_STREQ("KQRBNPkqrbnp", str); // unchanged
  language = saved;
}

TEST(Test_Game, transPieces_french) {
  int saved = language;
  language = 1; // French: PPKRQDRTBFNC
  char c = transPiecesChar('K');
  EXPECT_EQ('R', c); // King -> Roi
  c = transPiecesChar('Q');
  EXPECT_EQ('D', c); // Queen -> Dame
  c = transPiecesChar('B');
  EXPECT_EQ('F', c); // Bishop -> Fou
  c = transPiecesChar('N');
  EXPECT_EQ('C', c); // Knight -> Cavalier
  language = saved;
}

TEST(Test_Game, transPieces_portuguese) {
  int saved = language;
  language = 13; // Portuguese: PPKRQDRTBBNC
  char c = transPiecesChar('K');
  EXPECT_EQ('R', c); // King -> Rei
  c = transPiecesChar('Q');
  EXPECT_EQ('D', c); // Queen -> Dama
  c = transPiecesChar('R');
  EXPECT_EQ('T', c); // Rook -> Torre
  c = transPiecesChar('B');
  EXPECT_EQ('B', c); // Bishop -> Bispo
  c = transPiecesChar('N');
  EXPECT_EQ('C', c); // Knight -> Cavalo
  language = saved;
}

TEST(Test_Game, transPiecesChar_noMatch) {
  int saved = language;
  language = 1;
  // Lowercase letters should not be translated
  EXPECT_EQ('a', transPiecesChar('a'));
  EXPECT_EQ('z', transPiecesChar('z'));
  language = saved;
}

// ================================================================
// Tests for Game NAG management: AddNag, RemoveNag, ClearNags
// ================================================================

TEST(Test_Game, nag_add_and_clear) {
  std::string_view pgn = "1.e4 e5";
  Game game;
  PgnParseLog pgnLog;
  pgnParseGame(pgn.data(), pgn.size(), game, pgnLog);

  game.MoveToStart();
  game.MoveForward(); // after 1.e4

  EXPECT_EQ(OK, game.AddNag(NAG_GoodMove));
  byte *nags = game.GetNags();
  EXPECT_EQ(NAG_GoodMove, nags[0]);

  // Adding a zero NAG should be a no-op
  EXPECT_EQ(OK, game.AddNag(0));

  // Adding another move NAG (1-6) should replace
  EXPECT_EQ(OK, game.AddNag(NAG_Blunder));
  nags = game.GetNags();
  EXPECT_EQ(NAG_Blunder, nags[0]);

  // Add a positional NAG
  EXPECT_EQ(OK, game.AddNag(NAG_WhiteSlight));
  nags = game.GetNags();
  EXPECT_EQ(NAG_Blunder, nags[0]);
  EXPECT_EQ(NAG_WhiteSlight, nags[1]);

  // Replacing a positional NAG
  EXPECT_EQ(OK, game.AddNag(NAG_BlackDecisive));
  nags = game.GetNags();
  EXPECT_EQ(NAG_BlackDecisive, nags[1]);

  // ClearNags
  game.ClearNags();
  nags = game.GetNags();
  EXPECT_EQ(0, nags[0]);
}

TEST(Test_Game, nag_remove) {
  std::string_view pgn = "1.e4 e5";
  Game game;
  PgnParseLog pgnLog;
  pgnParseGame(pgn.data(), pgn.size(), game, pgnLog);

  game.MoveToStart();
  game.MoveForward();

  game.AddNag(NAG_ExcellentMove); // move NAG
  game.AddNag(NAG_WhiteClear);    // position NAG

  // Remove move NAG
  game.RemoveNag(true);
  byte *nags = game.GetNags();
  EXPECT_EQ(NAG_WhiteClear, nags[0]);

  // Remove position NAG
  game.RemoveNag(false);
  nags = game.GetNags();
  EXPECT_EQ(0, nags[0]);
}

// ================================================================
// Tests for Game::strip: removing variations, comments, NAGs
// ================================================================

// Number of NAGs actually stored in a move: AddNag keeps the array
// NUL-terminated, so the count stops at the first zero entry.
static int countNags(const byte *nags) {
  int n = 0;
  while (n < MAX_NAGS && nags[n] != 0)
    ++n;
  return n;
}

// Seven distinct symbols, one from each replaceable class (a move mark 1-6 and
// a position mark 10-21) plus five that are only ever appended.
static void fillToMax(Game &game) {
  const byte fill[] = {NAG_ExcellentMove, NAG_Equal,          NAG_OnlyMove,
                       NAG_ZugZwang,      NAG_BlackZugZwang,  NAG_MoreRoom,
                       NAG_DevelopmentAdvantage};
  for (byte nag : fill)
    EXPECT_EQ(OK, game.AddNag(nag));
}

static Game *newGameAfterFirstMove(std::string_view pgn = "1.e4 e5") {
  Game *game = new Game;
  PgnParseLog pgnLog;
  pgnParseGame(pgn.data(), pgn.size(), *game, pgnLog);
  game->MoveToStart();
  game->MoveForward();
  return game;
}

// AddNag's capacity guard covers the append path only: a move already holding
// MAX_NAGS-1 symbols must still accept the correction of an existing symbol,
// which needs no free slot.
TEST(Test_Game, nag_full_move_accepts_replacement) {
  std::unique_ptr<Game> game(newGameAfterFirstMove());
  fillToMax(*game);

  byte *nags = game->GetNags();
  ASSERT_EQ(7, countNags(nags));
  ASSERT_EQ(byte{0}, nags[MAX_NAGS - 1]); // still NUL-terminated

  // Correct the position assessment: "=" becomes "-+", in place.
  EXPECT_EQ(OK, game->AddNag(NAG_BlackDecisive));
  EXPECT_EQ(NAG_BlackDecisive, nags[1]);
  EXPECT_EQ(7, countNags(nags));

  // Correct the move mark: "!" becomes "?", in place.
  EXPECT_EQ(OK, game->AddNag(NAG_Blunder));
  EXPECT_EQ(NAG_Blunder, nags[0]);
  EXPECT_EQ(7, countNags(nags));
}

// An eighth distinct symbol still has nowhere to go: the refusal must leave
// the stored array byte-for-byte intact.
TEST(Test_Game, nag_full_move_refuses_distinct_symbol) {
  std::unique_ptr<Game> game(newGameAfterFirstMove());
  fillToMax(*game);

  byte *nags = game->GetNags();
  ASSERT_EQ(7, countNags(nags));

  byte before[MAX_NAGS];
  std::memcpy(before, nags, sizeof(before));

  EXPECT_EQ(ERROR_GameFull, game->AddNag(NAG_WithInitiative)); // 36: appended only
  EXPECT_EQ(0, std::memcmp(before, nags, sizeof(before)));
  EXPECT_EQ(7, countNags(nags));
}

// A zero NAG is a no-op regardless of how full the move is.
TEST(Test_Game, nag_zero_is_a_noop) {
  std::unique_ptr<Game> nonFull(newGameAfterFirstMove());
  ASSERT_EQ(OK, nonFull->AddNag(NAG_Equal));
  EXPECT_EQ(OK, nonFull->AddNag(0));
  EXPECT_EQ(1, countNags(nonFull->GetNags()));

  std::unique_ptr<Game> full(newGameAfterFirstMove());
  fillToMax(*full);
  ASSERT_EQ(7, countNags(full->GetNags()));

  byte before[MAX_NAGS];
  std::memcpy(before, full->GetNags(), sizeof(before));
  EXPECT_EQ(OK, full->AddNag(0));
  EXPECT_EQ(0, std::memcmp(before, full->GetNags(), sizeof(before)));
}

// CanAddNag is the query the Tcl layer asks before it takes an undo point, so
// it has to answer exactly what AddNag does: a mark of a replaced class fits
// even on a full move, a genuinely new symbol needs a free slot.
TEST(Test_Game, canAddNag_predicts_addNag) {
  std::unique_ptr<Game> game(newGameAfterFirstMove());
  EXPECT_TRUE(game->CanAddNag(NAG_Equal)); // appended on an empty move
  EXPECT_FALSE(game->CanAddNag(0));        // a zero NAG is never stored

  fillToMax(*game);
  EXPECT_EQ(7, countNags(game->GetNags()));
  EXPECT_TRUE(game->CanAddNag(NAG_BlackDecisive)); // 19: replaces the position mark
  EXPECT_TRUE(game->CanAddNag(NAG_Blunder));       // 4: replaces the move mark
  EXPECT_FALSE(game->CanAddNag(NAG_WithInitiative)); // 36: append, no slot left

  // The prediction and the write agree.
  EXPECT_EQ(ERROR_GameFull, game->AddNag(NAG_WithInitiative));
  EXPECT_EQ(OK, game->AddNag(NAG_BlackDecisive));
}

TEST(Test_Game, strip_variations) {
  std::string_view pgn = "1.e4 e5 (1...c5 2.Nf3) 2.Nf3 Nc6";
  Game game;
  pgn::parse_game({pgn.data(), pgn.data() + pgn.size()}, PgnVisitor{game});

  // After parsing, verify the game has variations by writing PGN
  game.SetPgnFormat(PGN_FORMAT_Plain);
  game.ResetPgnStyle(PGN_STYLE_TAGS | PGN_STYLE_VARS);
  auto pgn_before = game.WriteToPGN(75, true);
  std::string before(pgn_before.first, pgn_before.second);
  EXPECT_NE(std::string::npos, before.find("("));

  game.strip(true, false, false); // strip variations
  auto pgn_after = game.WriteToPGN(75, true);
  std::string after(pgn_after.first, pgn_after.second);
  EXPECT_EQ(std::string::npos, after.find("("));
}

TEST(Test_Game, strip_comments) {
  std::string_view pgn = "1.e4 {good move} e5 2.Nf3";
  Game game;
  pgn::parse_game({pgn.data(), pgn.data() + pgn.size()}, PgnVisitor{game});

  game.MoveToStart();
  game.MoveForward(); // after 1.e4
  EXPECT_STRNE("", game.GetMoveComment());

  game.strip(false, true, false); // strip comments
  game.MoveToStart();
  game.MoveForward();
  EXPECT_STREQ("", game.GetMoveComment());
}

TEST(Test_Game, strip_nags) {
  std::string_view pgn = "1.e4! e5 2.Nf3";
  Game game;
  PgnParseLog pgnLog;
  pgnParseGame(pgn.data(), pgn.size(), game, pgnLog);

  game.MoveToStart();
  game.MoveForward();
  EXPECT_NE(0, game.GetNags()[0]);

  game.strip(false, false, true); // strip NAGs
  game.MoveToStart();
  game.MoveForward();
  EXPECT_EQ(0, game.GetNags()[0]);
}

// ================================================================
// Tests for Game navigation edge cases
// ================================================================

TEST(Test_Game, navigation_boundaries) {
  std::string_view pgn = "1.e4 e5 2.Nf3";
  Game game;
  PgnParseLog pgnLog;
  pgnParseGame(pgn.data(), pgn.size(), game, pgnLog);

  // At start, MoveBackup should fail
  game.MoveToStart();
  EXPECT_TRUE(game.AtStart());
  EXPECT_NE(OK, game.MoveBackup());

  // At end, MoveForward should fail
  game.MoveToEnd();
  EXPECT_TRUE(game.AtEnd());
  EXPECT_NE(OK, game.MoveForward());

  // Move to specific ply
  game.MoveToPly(2); // after 1...e5
  EXPECT_EQ(2, game.GetCurrentPly());
}

TEST(Test_Game, navigation_variations) {
  std::string_view pgn = "1.e4 e5 (1...c5 2.Nf3) 2.Nf3";
  Game game;
  pgn::parse_game({pgn.data(), pgn.data() + pgn.size()}, PgnVisitor{game});

  game.MoveToStart();
  game.MoveForward(); // after 1.e4
  EXPECT_EQ(0u, game.GetVarLevel());

  // Enter variation
  EXPECT_EQ(OK, game.MoveIntoVariation(0));
  EXPECT_EQ(1u, game.GetVarLevel());

  // Exit variation
  EXPECT_EQ(OK, game.MoveExitVariation());
  EXPECT_EQ(0u, game.GetVarLevel());
}

TEST(Test_Game, setStartFen_valid) {
  Game game;
  const char *fen =
      "r1bqkbnr/pppppppp/2n5/8/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 1 2";
  EXPECT_EQ(OK, game.SetStartFen(fen));
  EXPECT_TRUE(game.HasNonStandardStart());
  char outFEN[256];
  game.HasNonStandardStart(outFEN);
  EXPECT_STREQ(fen, outFEN);
}

TEST(Test_Game, setStartFen_invalid) {
  Game game;
  EXPECT_NE(OK, game.SetStartFen("not a valid fen"));
  EXPECT_FALSE(game.HasNonStandardStart());
}

TEST(Test_Game, getResultStr) {
  Game game;
  EXPECT_EQ("*", game.GetResultStr());
  game.SetResult(RESULT_White);
  EXPECT_EQ("1-0", game.GetResultStr());
  game.SetResult(RESULT_Black);
  EXPECT_EQ("0-1", game.GetResultStr());
  game.SetResult(RESULT_Draw);
  EXPECT_EQ("1/2-1/2", game.GetResultStr());
}

// ================================================================
// Tests for the plain-PGN diagram written after a D (NAG_Diagram) move
// ================================================================

namespace {

// Writes the game the way a PGN export does: no line wrapping (the width is
// far larger than any line) and newlines kept as they are.
std::string pgnText(Game &game, gameFormatT format, uint style) {
  game.SetPgnFormat(format);
  game.ResetPgnStyle(style);
  auto buf = game.WriteToPGN(99999, true, false);
  return std::string(buf.first, buf.second);
}

const uint plainStyle = PGN_STYLE_TAGS | PGN_STYLE_COMMENTS | PGN_STYLE_VARS;

} // namespace

// The renderer on its own: an 8x8 grid of piece letters, the fyle letters,
// and the side to move with its castling and en passant state. The exact
// shape is pinned here because the board is meant to be read by a human in a
// text file.
TEST(Test_Game, plain_board_start_position) {
  Game game;
  DString dstr;
  game.currentPos()->DumpPlainBoard(&dstr);

  const std::string expected =
      "+---+---+---+---+---+---+---+---+\n"
      "| r | n | b | q | k | b | n | r | 8\n"
      "+---+---+---+---+---+---+---+---+\n"
      "| p | p | p | p | p | p | p | p | 7\n"
      "+---+---+---+---+---+---+---+---+\n"
      "|   |   |   |   |   |   |   |   | 6\n"
      "+---+---+---+---+---+---+---+---+\n"
      "|   |   |   |   |   |   |   |   | 5\n"
      "+---+---+---+---+---+---+---+---+\n"
      "|   |   |   |   |   |   |   |   | 4\n"
      "+---+---+---+---+---+---+---+---+\n"
      "|   |   |   |   |   |   |   |   | 3\n"
      "+---+---+---+---+---+---+---+---+\n"
      "| P | P | P | P | P | P | P | P | 2\n"
      "+---+---+---+---+---+---+---+---+\n"
      "| R | N | B | Q | K | B | N | R | 1\n"
      "+---+---+---+---+---+---+---+---+\n"
      "  a   b   c   d   e   f   g   h\n"
      "White to move, castling KQkq, en passant -.\n";
  EXPECT_EQ(expected, dstr.Data());
}

TEST(Test_Game, plain_diagram_board) {
  std::string_view pgn = "1.e4 e5 2.Nf3";
  Game game;
  PgnParseLog pgnLog;
  ASSERT_TRUE(pgnParseGame(pgn.data(), pgn.size(), game, pgnLog));
  game.MoveToStart();
  game.MoveForward(); // after 1.e4
  ASSERT_EQ(OK, game.AddNag(NAG_Diagram));

  auto out = pgnText(game, PGN_FORMAT_Plain, plainStyle | PGN_STYLE_DIAGRAM);

  // The move keeps its $201, and the board follows it as one comment.
  EXPECT_NE(std::string::npos, out.find("$201"));
  EXPECT_NE(std::string::npos,
            out.find("{\n+---+---+---+---+---+---+---+---+\n"));
  EXPECT_NE(std::string::npos, out.find("| r | n | b | q | k | b | n | r | 8"));
  EXPECT_NE(std::string::npos, out.find("| R | N | B | Q | K | B | N | R | 1"));
  EXPECT_NE(std::string::npos, out.find("  a   b   c   d   e   f   g   h"));
  // After 1.e4 it is Black to move and every castling right is still there.
  EXPECT_NE(std::string::npos,
            out.find("Black to move, castling KQkq, en passant -.\n}"));
  // The pawn that moved is on e4, and the comment is closed again.
  EXPECT_NE(std::string::npos,
            out.find("|   |   |   |   | P |   |   |   | 4"));

  // With the style off the very same game writes exactly what it did before
  // the diagram feature existed: the D symbol and no board.
  auto off = pgnText(game, PGN_FORMAT_Plain, plainStyle);
  EXPECT_EQ(std::string::npos, off.find("+---"));
  EXPECT_EQ(std::string::npos, off.find("{\n"));
  EXPECT_NE(std::string::npos, off.find("1.e4 $201 e5 2.Nf3"));
}

TEST(Test_Game, plain_diagram_reimport) {
  std::string_view pgn = "1.e4 {a comment} e5 2.Nf3";
  Game game;
  PgnParseLog pgnLog;
  ASSERT_TRUE(pgnParseGame(pgn.data(), pgn.size(), game, pgnLog));
  game.MoveToStart();
  game.MoveForward(); // after 1.e4
  ASSERT_EQ(OK, game.AddNag(NAG_Diagram));

  auto out = pgnText(game, PGN_FORMAT_Plain, plainStyle | PGN_STYLE_DIAGRAM);
  ASSERT_NE(std::string::npos, out.find("+---"));

  Game imported;
  PgnParseLog importLog;
  ASSERT_TRUE(pgnParseGame(out.data(), out.size(), imported, importLog));
  EXPECT_EQ("", importLog.log);

  imported.MoveToStart();
  EXPECT_STREQ("e4", imported.GetNextSAN());
  imported.MoveForward();
  // Moves, the D symbol and the author's own comment all came back.
  EXPECT_STREQ("e5", imported.GetNextSAN());
  imported.MoveForward();
  EXPECT_STREQ("Nf3", imported.GetNextSAN());

  imported.MoveToStart();
  imported.MoveForward(); // after 1.e4 again
  EXPECT_EQ(NAG_Diagram, imported.GetNags()[0]);
  std::string comment = imported.GetMoveComment();
  EXPECT_NE(std::string::npos, comment.find("a comment"));
  EXPECT_NE(std::string::npos, comment.find("| r | n | b | q | k | b | n | r |"));
}

// HTML draws a board for every D move whatever the style says: adding the
// plain-PGN diagram style must not change a single byte of it.
TEST(Test_Game, plain_diagram_html_unchanged) {
  std::string_view pgn = "1.e4 e5 2.Nf3";
  Game game;
  PgnParseLog pgnLog;
  ASSERT_TRUE(pgnParseGame(pgn.data(), pgn.size(), game, pgnLog));
  game.MoveToStart();
  game.MoveForward();
  ASSERT_EQ(OK, game.AddNag(NAG_Diagram));

  auto html = pgnText(game, PGN_FORMAT_HTML, plainStyle);
  auto htmlWithStyle =
      pgnText(game, PGN_FORMAT_HTML, plainStyle | PGN_STYLE_DIAGRAM);

  EXPECT_EQ(html, htmlWithStyle);
  EXPECT_NE(std::string::npos, html.find("<table Border=1"));
  EXPECT_NE(std::string::npos, html.find("src=\"bitmaps/bbq.gif\""));
}


TEST(Test_Game, VarExactMatch_lastPositionOfVariation) {
  const char *pgn =
      "[Event \"Var\"]\n[White \"A\"]\n[Black \"B\"]\n[Result \"1-0\"]\n\n"
      "1. e4 (1. d4 d5 2. c4 e6) 1... e5 2. Nf3 1-0";
  Game game;
  PgnParseLog log;
  ASSERT_TRUE(pgnParseGame(pgn, std::strlen(pgn), game, log)) << log.log;

  // Position reached by the last move of the variation (2...e6).
  Position pos;
  ASSERT_EQ(OK, pos.ReadFromFEN("rnbqkbnr/ppp2ppp/4p3/3p4/2PP4/8/"
                                "PP2PPPP/RNBQKBNR w KQkq - 0 4"));

  game.MoveToStart();
  EXPECT_TRUE(game.VarExactMatch(&pos, GAME_EXACT_MATCH_Exact));

  // Same position, wrong side to move: it must not match.
  Position posBlack;
  ASSERT_EQ(OK, posBlack.ReadFromFEN("rnbqkbnr/ppp2ppp/4p3/3p4/2PP4/8/"
                                     "PP2PPPP/RNBQKBNR b KQkq - 0 4"));
  game.MoveToStart();
  EXPECT_FALSE(game.VarExactMatch(&posBlack, GAME_EXACT_MATCH_Exact));
}
