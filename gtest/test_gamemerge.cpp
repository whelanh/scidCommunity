// Copyright (C) 2026 Tommaso Bergamasco
// SPDX-License-Identifier: GPL-2.0-or-later

#include "gamemerge.h"
#include "pgnparse.h"
#include <gtest/gtest.h>

namespace {

void parse(std::string const &pgn, Game &dest) {
  PgnParseLog log;
  pgnParseGame(pgn.data(), pgn.size(), dest, log);
}

/// The moves, comments and variations of a game, without tags and result.
std::string moveText(Game &game) {
  game.ResetPgnStyle(PGN_STYLE_COMMENTS | PGN_STYLE_VARS);
  auto [str, len] = game.WriteToPGN(0);
  std::string res(str, len);
  res.erase(0, res.rfind("]\n") + 1);
  res.erase(0, res.find_first_not_of(" \n"));
  res.erase(res.find_last_not_of(" \n") + 1);
  return res.substr(0, res.rfind(' '));
}

struct Merge {
  const char *target;
  const char *source;
  const char *want;
};

} // namespace

TEST(Test_GameMerge, addsOnlyWhatIsMissing) {
  const Merge tests[] = {
      {"1.e4 e5 *", "1.e4 e5 *", "1.e4 e5"},
      {"1.e4 e5 *", "1.e4 c5 2.Nf3 *", "1.e4 e5 ( 1...c5 2.Nf3 {Ref} )"},
      {"1.e4 e5 (1...c5 2.Nf3) *", "1.e4 c5 2.Nf3 d6 *",
       "1.e4 e5 ( 1...c5 2.Nf3 d6 {Ref} )"},
      {"1.e4 (1.d4 (1.c4)) *", "1.c4 e5 *", "1.e4 ( 1.d4 ( 1.c4 e5 {Ref} ) )"},
      {"1.e4 e5 1-0", "1.e4 e5 2.Nf3 *", "1.e4 e5 ( 1...e5 2.Nf3 {Ref} )"},
      // The main line is not put into its own variation.
      {"1.e4 *", "1.e4 e5 2.Nf3 (2.Nf3 d6) 2...Nc6 *",
       "1.e4 e5 2.Nf3 Nc6 {Ref} ( 2...d6 )"},
  };
  for (auto const &test : tests) {
    Game src, dst;
    parse(test.source, src);
    parse(test.target, dst);
    const auto before = moveText(dst);
    EXPECT_EQ(before != test.want, mergeGame(src, dst, 999, "Ref", false));
    EXPECT_EQ(test.want, moveText(dst));
    EXPECT_FALSE(mergeGame(src, dst, 999, "Ref", false)) << test.want;
    EXPECT_EQ(test.want, moveText(dst));
  }
}

TEST(Test_GameMerge, reference) {
  Game src, dst;
  parse("1.e4 e5 2.Nf3 *", src);
  parse("1.e4 e5 *", dst);
  EXPECT_TRUE(mergeGame(src, dst, 1, "Ref", true));
  EXPECT_EQ("1.e4 {Ref} 1...e5", moveText(dst));
  EXPECT_FALSE(mergeGame(src, dst, 1, "Ref", true));
  EXPECT_FALSE(mergeGame(src, dst, 0, "Ref", true));
  EXPECT_TRUE(mergeGame(src, dst, 999, "", false));
  EXPECT_EQ("1.e4 {Ref} 1...e5 2.Nf3", moveText(dst));
}

TEST(Test_GameMerge, currentLocation) {
  Game src, dst;
  parse("1.e4 e5 2.Nc3 *", src);
  parse("1.e4 e5 2.Nf3 Nc6 *", dst);
  dst.MoveToStart();
  mergeGame(src, dst, 2, "", false);
  EXPECT_TRUE(dst.AtStart());
  mergeGame(src, dst, 999, "", false);
  EXPECT_EQ(2, dst.GetCurrentPly());
  EXPECT_EQ(0u, dst.GetVarLevel());
  EXPECT_STREQ("Nf3", dst.GetNextSAN());
}

TEST(Test_GameMerge, mergeComments) {
  using gamemerge::mergeComments;
  const Merge tests[] = {
      {"", "Other", "Other"},
      {"Mine", "", "Mine"},
      {"Good move", "Good", "Good move"},
      {"Good", "Good move", "Good move"},
      {"Mine", "Other", "Mine Other"},
      {"[%csl Gf3] Mine", "[%csl Gf3,Rd4]", "[%csl Gf3,Rd4] Mine"},
      {"[%eval 0.3]", "[%eval 0.5] Other", "[%eval 0.3] Other"},
      {"Mine", "[%eval 0.5]", "[%eval 0.5] Mine"},
      {"Open [%csl Gf3", "[%csl Rd4]", "[%csl Rd4] Open [%csl Gf3"},
  };
  for (auto const &test : tests) {
    const auto res = mergeComments(test.target, test.source);
    EXPECT_EQ(test.want, res);
    EXPECT_EQ(res, mergeComments(res, test.source));
  }
}

TEST(Test_GameMerge, commentFilter) {
  const auto filter = [](std::string text) {
    if (const auto pos = text.find("[Book]"); pos != text.npos)
      text.erase(pos, 6);
    return text.erase(0, text.find_first_not_of(' '));
  };
  // Not on the moves both games have, nor on the new ones.
  const Merge tests[] = {
      {"1.e4 *", "1.e4 {[%clk 0:01:00] [Book] Why} e5 {[Book] Yes} *",
       "1.e4 {Why} 1...e5 {Yes}"},
      {"1.e4 *", "1.e4 {[Book] [%eval 0.5]} *", "1.e4 {[%eval 0.5]}"},
      {"1.e4 *", "1.e4 e5 {[%clk 0:01:00] [Book]} *",
       "1.e4 e5 {[%clk 0:01:00]}"},
      {"1.e4 {Why} *", "1.e4 {[Book]} *", "1.e4 {Why}"},
      // It does not keep a transposition from being found.
      {"1.d4 Nf6 2.c4 *", "1.c4 {[Book]} Nf6 2.d4 e6 *", "1.d4 Nf6 2.c4 e6"},
  };
  for (auto const &test : tests) {
    Game src, dst;
    parse(test.source, src);
    parse(test.target, dst);
    const auto before = moveText(dst);
    EXPECT_EQ(before != test.want,
              mergeGame(src, dst, 999, "", false, filter));
    EXPECT_EQ(test.want, moveText(dst));
    EXPECT_FALSE(mergeGame(src, dst, 999, "", false, filter)) << test.want;
  }
}
