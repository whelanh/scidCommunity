/*
* Copyright (C) 2016-2018 Fulvio Benini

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
#include <cstring>
#include <fstream>
#include <gtest/gtest.h>
#include <random>
#include <string>

namespace {

const char *gameUTF8 = SCID_TESTDIR "res_gameUTF8.pgn";
const char *gameLatin1 = SCID_TESTDIR "res_gameLatin1.pgn";
const char *gameLatin1Conv = SCID_TESTDIR "res_gameLatin1expected.pgn";

auto readFile(const char *filename) {
  std::string res;
  std::filebuf file;
  if (file.open(filename, std::ios::in | std::ios::binary)) {
    auto fileSz = file.pubseekoff(0, std::ios::end);
    if (fileSz > 0) {
      res.resize(static_cast<size_t>(fileSz));
      file.pubseekpos(0);
      file.sgetn(&res.front(), fileSz);
    }
  }
  return res;
}

} // end of anonymous namespace

TEST(Test_PgnParser, UTF8_char) {
  auto pgnUTF8 = readFile(gameUTF8);
  ASSERT_TRUE(pgnUTF8.size() > 0);

  Game game;
  PgnParseLog errors;
  ASSERT_TRUE(pgnParseGame(pgnUTF8.data(), pgnUTF8.size(), game, errors));
  EXPECT_TRUE(errors.log.empty());
  game.SetPgnFormat(PGN_FORMAT_Plain);
  game.ResetPgnStyle(PGN_STYLE_TAGS | PGN_STYLE_VARS | PGN_STYLE_COMMENTS |
                     PGN_STYLE_SCIDFLAGS);
  auto pgn = game.WriteToPGN(75, true);

  ASSERT_STREQ(pgnUTF8.c_str(), pgn.first);
}

TEST(Test_PgnParser, Latin1_char) {
  auto pgnLatin1 = readFile(gameLatin1);
  ASSERT_TRUE(pgnLatin1.size() > 0);

  Game game;
  PgnParseLog errors;
  ASSERT_TRUE(pgnParseGame(pgnLatin1.data(), pgnLatin1.size(), game, errors));
  EXPECT_TRUE(errors.log.empty());
  game.SetPgnFormat(PGN_FORMAT_Plain);
  game.ResetPgnStyle(PGN_STYLE_TAGS | PGN_STYLE_VARS | PGN_STYLE_COMMENTS |
                     PGN_STYLE_SCIDFLAGS);
  auto pgn = game.WriteToPGN(75, true);

  auto pgnUTF8 = readFile(gameLatin1Conv);
  ASSERT_TRUE(pgnUTF8.size() > 0);

  ASSERT_STREQ(pgnUTF8.c_str(), pgn.first);
}

TEST(Test_PgnParser, EPD) {
  const char *pgn =
      "rnbqkb1r/1ppppppp/5n2/p7/2P5/4P3/PP1P1PPP/RNBQKBNR b KQkq - 0 1;\n"
      "%escape line\n"
      "rq2r1k1/1bbn1pp1/1pp2n1p/p2p4/N2P3B/P2BP2P/1PQ1NPP1/2R2R1K b - -\n"
      "1B2K3/4b3/3pk3/5R2/8/7B/8/8 w - - bm Bb8-c7; ce +M3; pv Bb8-c7 Be7-f8 "
      "Ke8xf8 d6-d5 Rf5-f7+;\n"
      "1B2K3/4b3/3pk3/5R2/8/7B/8/8 w - - bm Bc7 Rf3+\n"
      ";pre-game comment, no warnings or errors\n"
      "unknown, fatal error\n"
      "[Event \"F/S Return Match\"]\n"
      "[Site \"Bel]gr\\\"ade], Serbia JUG\"]\n"
      "[Date \"1992.11.04\"]\n"
      "[Round \"29\"]\n"
      "[White \"Fischer, Robert J.\"]\r\n"
      "[Black \"Spassky, Boris V.\"]\n\r"
      ";29th game of the 1992 match\n"
      "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 {This opening is called\n"
      "the; Ruy% Lopez.}\n"
      "4. Ba4 Nf6 5. O-O\n"
      "; rnbqkb1r/1ppppppp/5n2/p7/2P5/4P3/PP1P1PPP/RNBQKBNR b KQkq -1; "
      "%comm\r\n"
      "Be7 ;6. Re1 b5 7. Bb3 d6 8. c3 O-O 9. h3 Nb8 10. d4 Nbd7\n"
      "[Event \"Partial game\"]\n"
      "[Site \"With few tags\"]\n"
      "1-0\n\n";
  const char *expected_game =
      "[Event \"F/S Return Match\"]\n"
      "[Site \"Bel]gr\"ade], Serbia JUG\"]\n"
      "[Date \"1992.11.04\"]\n"
      "[Round \"29\"]\n"
      "[White \"Fischer, Robert J.\"]\n"
      "[Black \"Spassky, Boris V.\"]\n"
      "[Result \"*\"]\n"
      "\n"
      "{29th game of the 1992 match} \n"
      "1.e4 e5 2.Nf3 Nc6 3.Bb5 a6 {This opening is called\nthe; Ruy% Lopez.} "
      "4.Ba4 "
      "Nf6 5.O-O {rnbqkb1r/1ppppppp/5n2/p7/2P5/4P3/PP1P1PPP/RNBQKBNR b KQkq "
      "-1; "
      "%comm} 5...Be7 {6. Re1 b5 7. Bb3 d6 8. c3 O-O 9. h3 Nb8 10. d4 Nbd7}"
      " *\n\n\n";

  char buf[128];
  Game game;
  game.SetPgnFormat(PGN_FORMAT_Plain);
  game.ResetPgnStyle(PGN_STYLE_TAGS | PGN_STYLE_VARS | PGN_STYLE_COMMENTS);

  auto len = std::strlen(pgn);
  PgnParseLog parseLog;
  game.Clear();
  ASSERT_TRUE(pgnParseGame(pgn + parseLog.n_bytes, len - parseLog.n_bytes, game,
                           parseLog));
  EXPECT_TRUE(parseLog.log.empty());
  game.GetCurrentPos()->PrintFEN(buf);
  EXPECT_STREQ(
      "rnbqkb1r/1ppppppp/5n2/p7/2P5/4P3/PP1P1PPP/RNBQKBNR b KQkq - 0 1", buf);
  EXPECT_STREQ("0 1;", game.GetMoveComment());

  game.Clear();
  ASSERT_TRUE(pgnParseGame(pgn + parseLog.n_bytes, len - parseLog.n_bytes, game,
                           parseLog));
  EXPECT_TRUE(parseLog.log.empty());
  game.GetCurrentPos()->PrintFEN(buf);
  EXPECT_STREQ(
      "rq2r1k1/1bbn1pp1/1pp2n1p/p2p4/N2P3B/P2BP2P/1PQ1NPP1/2R2R1K b - - 0 1",
      buf);
  EXPECT_STREQ("", game.GetMoveComment());

  game.Clear();
  ASSERT_TRUE(pgnParseGame(pgn + parseLog.n_bytes, len - parseLog.n_bytes, game,
                           parseLog));
  EXPECT_TRUE(parseLog.log.empty());
  game.GetCurrentPos()->PrintFEN(buf);
  EXPECT_STREQ("1B2K3/4b3/3pk3/5R2/8/7B/8/8 w - - 0 1", buf);
  EXPECT_STREQ("bm Bb8-c7; ce +M3; pv Bb8-c7 Be7-f8 Ke8xf8 d6-d5 Rf5-f7+;",
               game.GetMoveComment());

  game.Clear();
  ASSERT_TRUE(pgnParseGame(pgn + parseLog.n_bytes, len - parseLog.n_bytes, game,
                           parseLog));
  EXPECT_TRUE(parseLog.log.empty());
  game.GetCurrentPos()->PrintFEN(buf);
  EXPECT_STREQ("1B2K3/4b3/3pk3/5R2/8/7B/8/8 w - - 0 1", buf);
  EXPECT_STREQ("bm Bc7 Rf3+", game.GetMoveComment());

  game.Clear();
  ASSERT_FALSE(pgnParseGame(pgn + parseLog.n_bytes, len - parseLog.n_bytes,
                            game, parseLog));
  EXPECT_FALSE(parseLog.log.empty());
  EXPECT_NE(game.GetMoveComment(), nullptr);

  game.Clear();
  std::string last_log = parseLog.log;
  ASSERT_TRUE(pgnParseGame(pgn + parseLog.n_bytes, len - parseLog.n_bytes, game,
                           parseLog));
  EXPECT_TRUE(parseLog.log.size() > last_log.size());
  EXPECT_STREQ(expected_game, game.WriteToPGN(1024, true).first);

  game.Clear();
  last_log = parseLog.log;
  ASSERT_TRUE(pgnParseGame(pgn + parseLog.n_bytes, len - parseLog.n_bytes, game,
                           parseLog));
  EXPECT_STREQ(last_log.c_str(), parseLog.log.c_str());
  EXPECT_STREQ("Partial game", game.GetEventStr());

  game.Clear();
  ASSERT_FALSE(pgnParseGame(pgn + parseLog.n_bytes, len - parseLog.n_bytes,
                            game, parseLog));
  ASSERT_EQ(parseLog.n_bytes, len);
}

TEST(Test_PgnParser, is_PGNsymbol) {
  bool chars[256] = {false};
  for (unsigned ch = 'A'; ch <= 'Z'; ++ch) {
    chars[ch] = true;
  }
  for (unsigned ch = 'a'; ch <= 'z'; ++ch) {
    chars[ch] = true;
  }
  for (unsigned ch = '0'; ch <= '9'; ++ch) {
    chars[ch] = true;
  }
  const unsigned extra[] = {'_', '+', '#', '=', ':', '-'};
  for (unsigned ch : extra) {
    chars[ch] = true;
  }
  const unsigned drawresult_unclear[] = {'/', '~'};
  for (unsigned ch : drawresult_unclear) {
    chars[ch] = true;
  }
  const unsigned chess_variants[] = {',', '@'};
  for (unsigned ch : chess_variants) {
    chars[ch] = true;
  }

  for (int i = 0; i < 256; i++) {
    EXPECT_EQ(chars[i], pgn_impl::is_PGNsymbol(static_cast<signed char>(i)));
    EXPECT_EQ(chars[i], pgn_impl::is_PGNsymbol(static_cast<unsigned char>(i)));
  }
}

TEST(Test_PgnParser, pgn_trim) {
  const char *tests[] = {
      "Surname, Name  (2800)",                //
      "Surname, Name  (2800)       ",         //
      "    Surname, Name  (2800)",            //
      "    Surname, Name  (2800)       ",     //
      "\vSurname, Name  (2800)\r\n",          //
      " \t\n   Surname, Name  (2800)  \r\v  " //
  };

  for (auto str : tests) {
    auto str_view = std::make_pair(str, str + std::strlen(str));
    size_t n_newlines = std::count(str_view.first, str_view.second, '\n');
    EXPECT_EQ(n_newlines, pgn::trim(str_view));
    EXPECT_TRUE(std::equal(str_view.first, str_view.second, tests[0]));
  }
}

TEST(Test_PgnParser, date_parsePGNTag) {
  auto test = [](const char *str, const char *expected) {
    char buf[16];
    date_DecodeToString(date_parsePGNTag(str, std::strlen(str)), buf);
    EXPECT_STREQ(buf, expected);
  };

  test("2018.01.01", "2018.01.01");
  test("2018.01.31", "2018.01.31");
  test("2018.08.31", "2018.08.31");
  test("2018.08.32", "2018.08.??");
  test("2018.01.00", "2018.01.??");
  test("2018.01aaa", "2018.01.??");
  test("2018.01", "2018.01.??");

  test("2018.12.10", "2018.12.10");
  test("2018.13.10", "2018.??.10");
  test("2018.00.10", "2018.??.10");
  test("2018aaaa10", "2018.??.??");
  test("2018.13.33", "2018.??.??");
  test("2018.12", "2018.12.??");
  test("2018.00", "2018.??.??");
  test("2018.13", "2018.??.??");
  test("2018", "2018.??.??");

  test("2018.07.17", "2018.07.17");
  test("0001/01/01", "0001.01.01");
  test("2047/12/31", "2047.12.31");
  test("0000/12/31", "????.12.31");
  test("2048/01/01", "????.??.??");
  test("0000", "????.??.??");
  test("192", "0192.??.??");
  test("", "????.??.??");
  test("17.07.2018", "0017.07.??");

  test("2020.02.28", "2020.02.28");
  test("2018.02.28", "2018.02.28");
  test("2012.02.28", "2012.02.28");
  test("2000.02.28", "2000.02.28");
  test("1000.02.28", "1000.02.28");
  test("2020.02.29", "2020.02.29");
  test("2012.02.29", "2012.02.29");
  test("2000.02.29", "2000.02.29");

  // Accept incorrect days up to 31
  test("2018.01.32", "2018.01.??");
  test("2018.02.32", "2018.02.??");
  test("2018.04.31", "2018.04.31");
  test("2018.11.31", "2018.11.31");
  test("2018.02.31", "2018.02.31");
  test("2018.02.30", "2018.02.30");
  test("2018.02.29", "2018.02.29");
  test("1900.02.29", "1900.02.29");
  test("1000.02.29", "1000.02.29");

  // Test dates before year 1000
  test("0850.01.15", "0850.01.15");
  test("0001.12.25", "0001.12.25");
  test("0999.06.30", "0999.06.30");
  
  // Test dates with fewer than 4 digit years (non-standard but should be accepted)
  test("850.01.15", "0850.01.15");
  test("1.12.25", "0001.12.25");
  test("99.06.30", "0099.06.30");
  test("800.1.1", "0800.01.01");

  test("????.??.??", "????.??.??");
  test("2023.??.??", "2023.??.??");
  test("2023.01.??", "2023.01.??");

  // Trailing punctuation is stripped, while 3+ digit days are rejected.
  test("2021.05.09`", "2021.05.09");
  test("2021.5.099", "2021.05.??");
  test("2021.5.099`", "2021.05.??");
  test("2021.05.099", "????.??.??");
  test("2023.??.30", "2023.??.??");

  test("2023.10.2", "2023.10.02");
  test("2023.3.14", "2023.03.14");
  test("2023.1.2", "2023.01.02");

  // Trailing non-digit noise (e.g. stray backtick or space in TWIC PGNs)
  test("2021.05.09`", "2021.05.09");
  test("2016.11.17`", "2016.11.17");
  test("2021.05.09 ", "2021.05.09");
  test("2021.05.091", "????.??.??");
}

TEST(Test_PgnParser, TagPairs) {
  std::vector<const char *> v(11);
  v[0] = "[Event \"Rated Bul]let game\"]";
  v[1] = "[Site \"Test Site\"]";
  v[2] = "[Date \"2017.08.31\"]";
  v[3] = "[Round \"Test Round\"]";
  v[4] = R"([White "White "Senpai"])";
  v[5] = R"([Black "Black \ "Minister"])";
  v[6] = "[Result \"0-1\"]";
  v[7] = "[WhiteElo \"1106\"]";
  v[8] = "[BlackElo \"971\"]";
  v[9] = "[ECO \"B01\"]";
  v[10] = "[EventDate \"2017.07.30\"]";
  v.push_back("[UTCDate \"2017.08.31\"]");
  v.push_back("[UTCTime \"22:00:00\"]");
  v.push_back("[WhiteRatingDiff \"+28\"]");
  v.push_back("[BlackRatingDiff \"-7\"]");
  v.push_back("[WhiteCountry \"Italy\"]");
  v.push_back("[BlackCountry \" Test Country \"]");
  v.push_back("[Annotator \" none\"]");
  v.push_back("[PlyCount \"-5\"]");
  v.push_back("[Opening \"Scandinavian Defense\"]");
  v.push_back("[Variation \"\"]");
  v.push_back("[Setup \"\"]");
  v.push_back("[Source \"____\"]");
  v.push_back("[SetUp \"test_case_setup\"]");
  v.push_back("[TimeControl \"60+0\"]");
  v.push_back("[Termination \"Time forfeit\"]");
  v.push_back("[WhiteRating \"10\"]");
  v.push_back("[BlackRating \"20\"]");
  v.push_back("[WhiteRapid \"100\"]");
  v.push_back("[BlackRapid \"200\"]");
  v.push_back("[WhiteICCF \"999\"]");
  v.push_back("[BlackICCF \"666\"]");
  v.push_back("[WhiteDWZ \"1800\"]");
  v.push_back("[BlackDWZ \"1735\"]");
  v.push_back("[WhiteECF \"2777\"]");
  v.push_back("[BlackECF \"2999\"]");
  v.push_back("");
  v.push_back("0-1");
  v.push_back("");
  v.push_back("");

  auto test = [](const auto &v_src, const auto &v_expect, bool errors) {
    std::string expect;
    for (auto elem : v_expect) {
      expect.append(elem);
      expect.push_back('\n');
    }
    std::string src;
    for (auto elem : v_src) {
      src.append(elem);
      src.push_back('\n');
    }

    PgnParseLog parseLog;
    Game game;
    game.SetPgnFormat(PGN_FORMAT_Plain);
    game.ResetPgnStyle(PGN_STYLE_TAGS | PGN_STYLE_VARS | PGN_STYLE_COMMENTS);

    ASSERT_TRUE(pgnParseGame(src.c_str(), src.size(), game, parseLog));
    ASSERT_EQ(!parseLog.log.size(), !errors);
    auto pgn = game.WriteToPGN(75, true);
    src.assign(pgn.first, pgn.second);
    ASSERT_STREQ(src.c_str(), expect.c_str());
  };

  test(v, v, false);

  { // Correct order of the Seven Tag Roster.
    auto tmp = v;
    std::shuffle(tmp.begin(), tmp.begin() + 8,
                 std::mt19937{std::random_device{}()});
    test(tmp, v, false);
  }
  { // Use UTCDate only if Date is missing
    auto tmp_e = v;
    tmp_e[2] = "[Date \"2017.08.30\"]";
    auto tmp_s = tmp_e;
    test(tmp_s, tmp_e, false);
    tmp_s.erase(tmp_s.begin() + 2);
    test(tmp_s, v, false);
  }
  { // Trim white spaces not in the string token.
    auto tmp_s = v;
    auto tmp_e = v;
    tmp_e[1] = "[Site \"  Site test  \"]";
    tmp_s[1] = "[Site\n\"  Site test  \"]";
    test(tmp_s, tmp_e, false);
    tmp_s[1] = "[Site  \n\t\v\r\n\n   \"  Site test  \"   \n \t \v \r  ]";
    test(tmp_s, tmp_e, false);
  }
  { // Unescape \\ to \ and \" to "
    auto tmp_s = v;
    auto tmp_e = v;
    tmp_s[4] = R"([White "White\"Senpai"])";
    tmp_e[4] = R"([White "White"Senpai"])";
    tmp_s[5] = R"([Black "Black\"]Minister\\"])";
    tmp_e[5] = R"([Black "Black"]Minister\"])";
    test(tmp_s, tmp_e, false);
  }
  { // Wrong result.
    auto tmp_e = v;
    tmp_e[6] = "[Result \"*\"]";
    tmp_e[tmp_e.size() - 3] = "*";
    test(tmp_e, tmp_e, false);
    auto tmp_s = tmp_e;
    tmp_s.resize(tmp_e.size() - 3);
    tmp_s[6] = "[Result \"unknown\"]";
    test(tmp_s, tmp_e, true);
    tmp_s[6] = "[Result \"\"]";
    test(tmp_s, tmp_e, true);
    tmp_s.erase(tmp_s.begin() + 6);
    test(tmp_s, tmp_e, false);
  }
  { // Max tag pair length.
    auto test_ok = [&](const char *str) {
      auto tmp_s = v;
      tmp_s.insert(tmp_s.begin() + 11, str);
      test(tmp_s, tmp_s, false);
    };
    auto test_fail = [&](const char *str) {
      auto tmp_s = v;
      tmp_s.insert(tmp_s.begin() + 11, str);
      test(tmp_s, v, true);
    };

    auto max_value = 239;
    std::string str("[_ \"\"]");
    str.insert(str.end() - 2, max_value, 'c');
    test_ok(str.c_str());
    str.insert(str.end() - 2, 1, 'c');
    test_fail(str.c_str());

    auto max_tagname = 240;
    str = "[ \"\"]";
    str.insert(str.begin() + 1, max_tagname, 'c');
    test_ok(str.c_str());
    str.insert(str.begin() + 1, 1, 'c');
    test_fail(str.c_str());

    auto max_total = 120;
    str = "[ \"\"]";
    str.insert(str.begin() + 1, max_total, 'c');
    str.insert(str.end() - 2, max_total, 'c');
    test_ok(str.c_str());
    str.insert(str.end() - 2, 1, 'c');
    test_fail(str.c_str());

    str = "[ \"no empty name\"]";
    test_fail(str.c_str());
  }
  { // Tag on multiple lines
    auto tmp_s = v;
    tmp_s[1] = "\n[\n\n Site \n\n\n \"Test Site\"  \n \n  ]   \n";
    test(tmp_s, v, false);
  }
  { // Multiple tags on the same line and [Unclosed_string_token "value\"]
    auto tmp_s = v;
    auto tmp_e = v;

    tmp_e.insert(tmp_e.begin() + 11, "[Bad \"tag on the same line\"]");
    tmp_s[3] = "[Round \"Test Round\"] [Bad tag on the same line]";
    test(tmp_s, tmp_e, false);
    tmp_s[3] = "[Round Test Round] [Bad tag on the same line]";
    test(tmp_s, tmp_e, false);
    tmp_s[3] = "[Round Test Round\"] [Bad tag on the same line]";
    test(tmp_s, tmp_e, false);

    tmp_e[3] = "[Round \"Test Round\\\"]";
    tmp_s[3] = "[Round Test Round\\] [Bad tag on the same line]";
    test(tmp_s, tmp_e, false);
    tmp_s[3] = "[Round Test Round\\\"] [Bad tag on the same line]";
    test(tmp_s, tmp_e, false);

    tmp_e.erase(tmp_e.begin() + 11);
    tmp_s[3] = "[Round Test Round\\]";
    test(tmp_s, tmp_e, false);
    tmp_s[3] = "[Round Test Round\\\"]";
    test(tmp_s, tmp_e, false);
    tmp_s[3] = "[Round \"Test Round\\\"]";
    test(tmp_s, tmp_e, false);

    tmp_e[3] = "[Round \"Test Round\"] [Bad tag on the same line\"]";
    tmp_s[3] = "[Round \"Test Round\\\"] [Bad tag on the same line]";
    test(tmp_s, tmp_e, false);
  }
}

TEST(Test_PgnParser, MoveFullOfAnnotationSymbols) {
  // A move can carry at most MAX_NAGS annotation symbols. The extra ones are
  // dropped with a message that names the move: they are not malformed, so the
  // game must not spend its error budget nor lose the moves that follow.
  const char *pgn =
      "[Event \"Move full of symbols\"]\n"
      "1. e4 $140 $141 $142 $143 $144 $145 $146 $147 $148 e5\n"
      "2. Nf3 Nc6 3. Bb5 $150 $151 $152 $153 $154 $155 $156 $157 a6 4. Ba4 *\n";

  Game game;
  PgnParseLog parseLog;
  ASSERT_TRUE(pgnParseGame(pgn, std::strlen(pgn), game, parseLog));

  // One message per full move, naming the move and the first dropped symbol.
  auto occurrences = [](const std::string &str, const std::string &sub) {
    size_t n = 0;
    for (auto pos = str.find(sub); pos != std::string::npos;
         pos = str.find(sub, pos + sub.size()))
      ++n;
    return n;
  };
  EXPECT_EQ(2, occurrences(parseLog.log, "Too many annotation symbols"));
  // A dropped symbol is a warning: the input is not bad, so a caller that
  // accepts a game only when it parsed cleanly must still accept this one.
  EXPECT_FALSE(parseLog.has_errors);
  EXPECT_NE(std::string::npos, parseLog.log.find("on move 1: $147"));
  EXPECT_NE(std::string::npos, parseLog.log.find("on move 3: $157"));
  EXPECT_EQ(std::string::npos, parseLog.log.find("Invalid annotation symbol"));
  EXPECT_EQ(std::string::npos, parseLog.log.find("ignored the part after"));

  // The symbols that fit were kept.
  game.MoveToPly(1);
  auto nags = game.GetNags();
  size_t nNags = 0;
  while (nNags < MAX_NAGS && nags[nNags] != 0)
    ++nNags;
  EXPECT_EQ(MAX_NAGS - 1, nNags);

  // The rest of the game is there.
  game.MoveToStart();
  game.SetPgnFormat(PGN_FORMAT_Plain);
  game.ResetPgnStyle(PGN_STYLE_TAGS | PGN_STYLE_VARS | PGN_STYLE_COMMENTS);
  std::string written = game.WriteToPGN(1024, true).first;
  EXPECT_NE(std::string::npos, written.find("4.Ba4"));
}

// A game that starts from a FEN is reported with the move number the game
// counts in, not the one the parser's ply counter happens to hold.
TEST(Test_PgnParser, CapacityWarningNamesTheFenStartMoveNumber) {
  const char *pgn =
      "[Event \"FEN start\"]\n"
      "[FEN \"8/8/8/8/8/8/8/K6k w - - 0 37\"]\n"
      "[SetUp \"1\"]\n"
      "37. Ka2 $140 $141 $142 $143 $144 $145 $146 $147 *\n";

  Game game;
  PgnParseLog parseLog;
  ASSERT_TRUE(pgnParseGame(pgn, std::strlen(pgn), game, parseLog));

  EXPECT_NE(std::string::npos,
            parseLog.log.find("Too many annotation symbols on move 37: $147"));
  EXPECT_EQ(std::string::npos,
            parseLog.log.find("Too many annotation symbols on move 1:"));
}

// After Black's move the position already counts the next full move, and the
// warning must still name the move the symbols were on.
TEST(Test_PgnParser, CapacityWarningOfABlackMoveNamesItsOwnMove) {
  const char *pgn =
      "[Event \"Black move\"]\n"
      "1. e4 e5 $140 $141 $142 $143 $144 $145 $146 $147 *\n";

  Game game;
  PgnParseLog parseLog;
  ASSERT_TRUE(pgnParseGame(pgn, std::strlen(pgn), game, parseLog));

  EXPECT_NE(std::string::npos,
            parseLog.log.find("Too many annotation symbols on move 1: $147"));
  EXPECT_EQ(std::string::npos,
            parseLog.log.find("Too many annotation symbols on move 2:"));
}

// Two sibling variations start at the same ply and depth, but they are two
// moves: a warning suppressed for the second one is a dropped symbol nobody is
// told about.
TEST(Test_PgnParser, EachSiblingVariationsFullMoveIsReported) {
  const char *pgn =
      "[Event \"Sibling variations\"]\n"
      "1. e4 $140 $141 $142 $143 $144 $145 $146 $147\n"
      "(1. d4 $140 $141 $142 $143 $144 $145 $146 $147)\n"
      "(1. c4 $140 $141 $142 $143 $144 $145 $146 $147)\n"
      "$149 e5 *\n";

  Game game;
  PgnParseLog parseLog;
  ASSERT_TRUE(pgnParseGame(pgn, std::strlen(pgn), game, parseLog));

  size_t n = 0;
  const std::string sub = "Too many annotation symbols";
  for (auto pos = parseLog.log.find(sub); pos != std::string::npos;
       pos = parseLog.log.find(sub, pos + sub.size()))
    ++n;
  // The main line's move, both variations' first moves, and not the $149 that
  // comes back to the main-line move once the variations close.
  EXPECT_EQ(3, n);
}

TEST(Test_PgnParser, MalformedAnnotationSymbolSpendsTheErrorBudget) {
  // A token that is not an annotation symbol keeps the "Invalid annotation
  // symbol" message and still counts against the game's error budget.
  const char *pgn = "[Event \"Malformed symbols\"]\n1. e4 $0 $256 $512 e5 2. Nf3 *\n";

  Game game;
  PgnParseLog parseLog;
  ASSERT_FALSE(pgnParseGame(pgn, std::strlen(pgn), game, parseLog));

  EXPECT_TRUE(parseLog.has_errors);
  EXPECT_NE(std::string::npos, parseLog.log.find("Invalid annotation symbol: $0"));
  EXPECT_NE(std::string::npos,
            parseLog.log.find("Invalid annotation symbol: $256"));
  EXPECT_NE(std::string::npos,
            parseLog.log.find("ignored the part after the last error"));
  EXPECT_EQ(std::string::npos,
            parseLog.log.find("Too many annotation symbols"));
}

TEST(Test_PgnParser, TwicTrailingDateNoiseAndForfeitResults) {
  const char *pgn =
      "[Event \"Backtick date\"]\n"
      "[Date \"2021.05.09`\"]\n"
      "[White \"A\"]\n"
      "[Black \"B\"]\n"
      "[Result \"1-0\"]\n\n"
      "1. e4 e5 1-0\n\n"
      "[Event \"Double forfeit\"]\n"
      "[Date \"2020.01.01\"]\n"
      "[White \"A\"]\n"
      "[Black \"B\"]\n"
      "[Result \"0-0\"]\n\n"
      "0-0\n\n"
      "[Event \"White forfeit win\"]\n"
      "[Date \"2020.01.02\"]\n"
      "[White \"A\"]\n"
      "[Black \"B\"]\n"
      "[Result \"+/-\"]\n\n"
      "+/-\n\n"
      "[Event \"Black forfeit win\"]\n"
      "[Date \"2020.01.03\"]\n"
      "[White \"A\"]\n"
      "[Black \"B\"]\n"
      "[Result \"-/+\"]\n\n"
      "-/+\n\n"
      "[Event \"Typo result 1-O\"]\n"
      "[Date \"2020.01.04\"]\n"
      "[White \"A\"]\n"
      "[Black \"B\"]\n"
      "[Result \"1-O\"]\n\n"
      "1. d4 d5 1-O\n\n"
      "[Event \"Castling 0-0 and NAG +/- preserved\"]\n"
      "[Date \"2020.01.05\"]\n"
      "[White \"A\"]\n"
      "[Black \"B\"]\n"
      "[Result \"1-0\"]\n\n"
      "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. 0-0 +/- Be7 -/+ 1-0\n\n";

  const size_t len = std::strlen(pgn);
  PgnParseLog parseLog;
  Game game;

  auto next = [&]() {
    game.Clear();
    return pgnParseGame(pgn + parseLog.n_bytes, len - parseLog.n_bytes, game,
                        parseLog);
  };

  // 1. Backtick date
  ASSERT_TRUE(next());
  char dateBuf[16];
  date_DecodeToString(game.GetDate(), dateBuf);
  EXPECT_STREQ("2021.05.09", dateBuf);
  EXPECT_EQ(RESULT_White, game.GetResult());

  // 2. Double forfeit 0-0
  ASSERT_TRUE(next());
  EXPECT_STREQ("Double forfeit", game.GetEventStr());
  EXPECT_EQ(RESULT_None, game.GetResult());
  EXPECT_EQ(0u, game.GetNumHalfMoves());

  // 3. White forfeit win +/-
  ASSERT_TRUE(next());
  EXPECT_STREQ("White forfeit win", game.GetEventStr());
  EXPECT_EQ(RESULT_White, game.GetResult());
  EXPECT_EQ(0u, game.GetNumHalfMoves());

  // 4. Black forfeit win -/+
  ASSERT_TRUE(next());
  EXPECT_STREQ("Black forfeit win", game.GetEventStr());
  EXPECT_EQ(RESULT_Black, game.GetResult());
  EXPECT_EQ(0u, game.GetNumHalfMoves());

  // 5. Typo result 1-O
  ASSERT_TRUE(next());
  EXPECT_STREQ("Typo result 1-O", game.GetEventStr());
  EXPECT_EQ(RESULT_White, game.GetResult());
  EXPECT_EQ(2u, game.GetNumHalfMoves());

  // 6. Regular game using 0-0 castling and +/-, -/+ as NAGs
  ASSERT_TRUE(next());
  EXPECT_STREQ("Castling 0-0 and NAG +/- preserved", game.GetEventStr());
  EXPECT_EQ(RESULT_White, game.GetResult());
  EXPECT_EQ(10u, game.GetNumHalfMoves());

  EXPECT_FALSE(next());
  EXPECT_TRUE(parseLog.log.empty()) << parseLog.log;

  // Illegal 0-0 castling after moves in a non-forfeit game still logs an error.
  const char *badCastle =
      "[Event \"Illegal 0-0\"]\n[Result \"1-0\"]\n\n1. e4 e5 2. 0-0 1-0\n";
  PgnParseLog badLog;
  game.Clear();
  EXPECT_FALSE(pgnParseGame(badCastle, std::strlen(badCastle), game, badLog));
  EXPECT_TRUE(badLog.has_errors);
  EXPECT_NE(std::string::npos, badLog.log.find("Failed to parse the move: O-O"));
}

TEST(Test_PgnParser, ForfeitMarkerIsAnEvaluationInVariationsAndAfterResultTag) {
  // A later ordinary Result tag replaces a forfeit one, and a forfeit marker
  // inside a variation stays an evaluation: neither may end the game early.
  const char *pgn =
      "[Event \"Result tag replaced\"]\n"
      "[Result \"+/-\"]\n"
      "[Result \"1-0\"]\n\n"
      "1. e4 e5 2. Nf3 +/- Nc6 1-0\n\n"
      "[Event \"Variation evaluation\"]\n"
      "[Result \"+/-\"]\n\n"
      "1. e4 e5 (1... c5 +/-) 2. Nf3 Nc6 +/-\n\n";

  const size_t len = std::strlen(pgn);
  PgnParseLog parseLog;
  Game game;
  auto next = [&]() {
    game.Clear();
    return pgnParseGame(pgn + parseLog.n_bytes, len - parseLog.n_bytes, game,
                        parseLog);
  };

  ASSERT_TRUE(next());
  EXPECT_STREQ("Result tag replaced", game.GetEventStr());
  EXPECT_EQ(4u, game.GetNumHalfMoves());

  ASSERT_TRUE(next());
  EXPECT_STREQ("Variation evaluation", game.GetEventStr());
  EXPECT_EQ(4u, game.GetNumHalfMoves());
  EXPECT_EQ(RESULT_White, game.GetResult());

  EXPECT_FALSE(next());
}
