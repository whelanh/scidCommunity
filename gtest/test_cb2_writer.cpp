/*
 * Copyright (C) 2026 Tommaso Bergamasco
 * SPDX-License-Identifier: GPL-2.0-or-later
 *
 * This file is part of scidCommunity.
 */

#include "cb2_fixture.h"
#include "cb2_moves.h"
#include "cb2_writer.h"
#include "codec_cb2.h"
#include "game.h"
#include "pgnparse.h"
#include <gtest/gtest.h>

using namespace cb2test;

namespace {

void parse(const std::string& pgn, Game& g) {
	PgnParseLog log;
	EXPECT_TRUE(pgnParseGame(pgn.data(), pgn.size(), g, log)) << pgn;
}

std::string toPgn(Game& g) { return g.WriteToPGN(0, false).first; }

/// Writes @p pgns to a new 2CBH database and reads every game back.
std::vector<std::string> roundTrip(const std::vector<std::string>& pgns,
                                   cb2::Writer::Losses* losses = nullptr) {
	TempDir dir;
	const auto path = dir.file("out.2cbh");
	cb2::Writer w;
	std::string why;
	EXPECT_EQ(w.open(path, why), OK) << why;
	for (const auto& p : pgns) {
		Game g;
		parse(p, g);
		EXPECT_EQ(w.add(g), nullptr) << p;
	}
	EXPECT_EQ(w.close(why), OK) << why;
	if (losses)
		*losses = w.losses();

	std::vector<std::string> res;
	CodecCB2 codec;
	EXPECT_EQ(codec.open(path.c_str(), FMODE_ReadOnly), OK);
	Game g;
	while (codec.parseNext(g) == OK)
		res.push_back(toPgn(g));
	EXPECT_EQ(codec.counts().incomplete, 0u) << codec.parseErrors();
	EXPECT_EQ(codec.counts().damaged, 0u) << codec.parseErrors();
	return res;
}

/// @p pgn as it reads back: "?" for no event, site or round, as the
/// importer writes them, and no SetUp tag (the FEN tag is enough).
std::string expected(const std::string& pgn) {
	Game g;
	parse(pgn, g);
	if (!*g.GetEventStr())
		g.SetEventStr("?");
	if (!*g.GetSiteStr())
		g.SetSiteStr("?");
	if (!*g.GetRoundStr())
		g.SetRoundStr("?");
	g.RemoveExtraTag("SetUp");
	return toPgn(g);
}

} // namespace

TEST(Test_CB2Writer, every_move_and_piece_word_encodes_back) {
	size_t moves = 0;
	for (unsigned w = 1; w < 0xb12d; ++w) { // normal moves and castling
		const auto m = cb2::decodeMove(uint16_t(w));
		ASSERT_NE(m.kind, cb2::MoveWord::Invalid) << w;
		EXPECT_EQ(cb2::encodeMove(m), w) << w;
		++moves;
	}
	EXPECT_EQ(moves, 0xb12cu);
	EXPECT_EQ(cb2::encodeMove(cb2::decodeMove(cb2::kNullMove)), cb2::kNullMove);
	for (unsigned w = 0xc02d; w <= 0xc30c; ++w) {
		cb2::SetupPiece p;
		ASSERT_TRUE(cb2::decodePieceWord(uint16_t(w), p));
		EXPECT_EQ(cb2::encodePieceWord(p), w) << w;
	}
}

TEST(Test_CB2Writer, games_read_back_as_written) {
	const std::vector<std::string> pgns = {
	    // header fields, a result and a game comment
	    "[Event \"Ch ITA\"]\n[Site \"Roma\"]\n[Date \"2026.11.03\"]\n"
	    "[Round \"5.2\"]\n[White \"Rossi, Mario\"]\n[Black \"Bianchi\"]\n"
	    "[Result \"1-0\"]\n[WhiteElo \"2450\"]\n[BlackElo \"2380\"]\n"
	    "[ECO \"C42\"]\n[EventDate \"2026.11.01\"]\n[Annotator \"Verdi, Anna\"]\n\n"
	    "{A game comment} 1.e4 e5 2.Nf3 Nf6 1-0\n",
	    // nested variations, comments before and after moves, NAGs in the
	    // three slots
	    "[White \"A\"]\n[Black \"B\"]\n[Result \"*\"]\n\n"
	    "1.d4 $1 $14 (1.e4 {King's pawn} e5 (1...c5 $5 2.Nf3) 2.Nf3) "
	    "(1.c4 $146) 1...d5 2.c4 {Queen's gambit} (2.Nf3 $142 Nf6) 2...e6 *\n",
	    // coloured squares and arrows, medals, a comment kept as text
	    "[White \"A\"]\n[Black \"B\"]\n[Result \"1/2-1/2\"]\n\n"
	    "1.e4 {[%csl Ge4,Rd5][%cal Gg1f3,Yb1c3] Central} e5 "
	    "{[%mdl 4] Medal [%clk 0:05:00]} 1/2-1/2\n",
	    // castling, en passant, promotions with and without capture
	    "[White \"A\"]\n[Black \"B\"]\n[Result \"0-1\"]\n"
	    "[FEN \"r3k2r/1PP5/8/3pP3/8/8/8/R3K2R w KQkq d6 0 30\"]\n[SetUp \"1\"]\n\n"
	    "30.exd6 O-O 31.bxa8=N Rxa8 32.c8=Q+ Rxc8 33.O-O 0-1\n",
	    // an evaluation profile with mates and a missing value, players whose
	    // names keep their spaces
	    "[White \"Neri , Luca \"]\n[Black \"Gialli,L\"]\n[Result \"*\"]\n\n"
	    "{[%evp 0,3,25,-30,29990,32767] [%csl Rd4] Profile} 1.e4 e5 *\n",
	    // an evaluation of exactly 30000 is a centipawn value, not a mate; a
	    // medal in front of a variation's first move
	    "[White \"A\"]\n[Black \"B\"]\n[Result \"*\"]\n\n"
	    "{[%evp 0,1,30000,-30000]} 1.e4 (1.d4 {[%mdl 2]} d5) e5 *\n",
	    // a null move, a game without moves
	    "[White \"A\"]\n[Black \"B\"]\n[Result \"*\"]\n\n1.e4 -- 2.d4 *\n",
	    "[White \"?\"]\n[Black \"?\"]\n[Result \"*\"]\n\n*\n",
	};
	const auto back = roundTrip(pgns);
	ASSERT_EQ(back.size(), pgns.size());
	for (size_t i = 0; i < pgns.size(); ++i)
		EXPECT_EQ(back[i], expected(pgns[i])) << "game " << i;
}

TEST(Test_CB2Writer, what_cannot_be_written_is_counted) {
	cb2::Writer::Losses losses;
	const auto back = roundTrip(
	    {"[White \"A\"]\n[Black \"B\"]\n[Result \"*\"]\n[Opening \"x\"]\n"
	     "[PlyCount \"2\"]\n\n"
	     "1.e4 $1 $14 $36 {[%csl Ge4,Bd4][%cal Cg1f3]} e5 *\n"},
	    &losses);
	ASSERT_EQ(back.size(), 1u);
	EXPECT_EQ(losses.nags, 1u); // $36 after $14: the evaluation slot is taken
	EXPECT_EQ(losses.colours, 2u); // blue square, cyan arrow
	EXPECT_EQ(losses.tags, 2u); // Opening, PlyCount
	EXPECT_EQ(back[0].find("Opening"), std::string::npos);
	EXPECT_NE(back[0].find("[%csl Ge4]"), std::string::npos);
}

TEST(Test_CB2Writer, a_game_the_reader_would_refuse_is_skipped) {
	auto knights = [](int rounds) {
		std::string pgn = "[White \"A\"]\n[Black \"B\"]\n[Result \"*\"]\n\n";
		for (int i = 1; i <= rounds; ++i)
			pgn += std::to_string(i) + ".Nf3 Nf6 " + std::to_string(i + 1) + ".Ng1 Ng8 ";
		return pgn + "*\n";
	};
	TempDir dir;
	cb2::Writer w;
	std::string why;
	ASSERT_EQ(w.open(dir.file("out.2cbh"), why), OK) << why;
	Game ok, tooLong;
	parse(knights(255), ok); // 1020 plies
	parse(knights(256), tooLong); // 1024 plies
	EXPECT_EQ(w.add(ok), nullptr);
	EXPECT_NE(w.add(tooLong), nullptr);
	EXPECT_EQ(w.count(), 1u);
}

TEST(Test_CB2Writer, chess960_start_numbers_match_the_reader) {
	// Positions of a ChessBase database (the games of a user's file).
	const std::pair<unsigned, const char*> known[] = {
	    {30, "nqnrkbbr"}, {412, "rbqnnkbr"}, {72, "nbnrbkqr"},
	    {662, "rnbkrbnq"}, {958, "rkrnnbbq"}};
	for (const auto& [n, rank] : known) {
		const auto r = cb2::chess960Rank(n);
		for (int f = 0; f < 8; ++f) {
			static const char name[] = "KQNBRP";
			EXPECT_EQ(char(name[int(r[f])] - 'A' + 'a'), rank[f]) << n;
		}
	}
}

TEST(Test_CB2Writer, chess960_games_read_back_as_written) {
	// 1.O-O O-O castles by swapping king and rook; the second game
	// castles queenside after a bishop steps aside.
	const std::vector<std::string> pgns = {
	    "[White \"A\"]\n[Black \"B\"]\n[Result \"*\"]\n[Variant \"chess960\"]\n"
	    "[FEN \"nqnrkbbr/pppppppp/8/8/8/8/PPPPPPPP/NQNRKBBR w HDhd - 0 1\"]\n"
	    "[SetUp \"1\"]\n\n*\n",
	    "[White \"A\"]\n[Black \"B\"]\n[Result \"*\"]\n[Variant \"chess960\"]\n"
	    "[FEN \"rbbqnkrn/pppppppp/8/8/8/8/PPPPPPPP/RBBQNKRN w GAga - 0 1\"]\n"
	    "[SetUp \"1\"]\n\n1.O-O O-O 2.e4 e5 *\n",
	    "[White \"A\"]\n[Black \"B\"]\n[Result \"*\"]\n[Variant \"chess960\"]\n"
	    "[FEN \"nrkbbqnr/pppppppp/8/8/8/8/PPPPPPPP/NRKBBQNR w HBhb - 0 1\"]\n"
	    "[SetUp \"1\"]\n\n1.c3 c6 2.Bc2 Bc7 3.O-O-O O-O-O *\n",
	};
	cb2::Writer::Losses losses;
	const auto back = roundTrip(pgns, &losses);
	EXPECT_EQ(losses.chess960, 0u);
	ASSERT_EQ(back.size(), pgns.size());
	// The Variant tag is not kept: the start position tells the variant.
	for (size_t i = 0; i < pgns.size(); ++i) {
		Game g;
		parse(pgns[i], g);
		g.RemoveExtraTag("Variant");
		g.RemoveExtraTag("SetUp");
		g.SetEventStr("?");
		g.SetSiteStr("?");
		g.SetRoundStr("?");
		EXPECT_EQ(back[i], toPgn(g)) << "game " << i;
	}
}

TEST(Test_CB2Writer, chess960_start_with_king_e1_and_rooks_a1_h1_is_found_by_its_variant_tag) {
	// Scid takes the position for ordinary chess (KQkq); ChessBase files
	// of Chess960 games hold it as number 414.
	TempDir dir;
	const auto path = dir.file("k.2cbh");
	cb2::Writer w;
	std::string why;
	ASSERT_EQ(w.open(path, why), OK);
	Game g;
	parse("[Variant \"Chess960\"]\n"
	      "[FEN \"rqnnkbbr/pppppppp/8/8/8/8/PPPPPPPP/RQNNKBBR w KQkq - 0 1\"]\n"
	      "[SetUp \"1\"]\n\n1.e4 e5 *\n",
	      g);
	EXPECT_EQ(w.add(g), nullptr);
	Game plain; // the same without the tag stays a set-up game
	parse("[FEN \"rqnnkbbr/pppppppp/8/8/8/8/PPPPPPPP/RQNNKBBR w KQkq - 0 1\"]\n"
	      "[SetUp \"1\"]\n\n1.e4 e5 *\n",
	      plain);
	EXPECT_EQ(w.add(plain), nullptr);
	EXPECT_EQ(w.close(why), OK) << why;
	cb2::HeaderTable table;
	ASSERT_EQ(table.open(path, why), OK) << why;
	EXPECT_EQ(table.record(1).eco(), 64576 + 414);
	EXPECT_NE(table.record(2).eco(), 64576 + 414);
}

TEST(Test_CB2Writer, chess960_games_from_other_positions_are_skipped) {
	TempDir dir;
	cb2::Writer w;
	std::string why;
	ASSERT_EQ(w.open(dir.file("x.2cbh"), why), OK);
	Game g;
	// a numbered position, but with move 1.e4 already played
	parse("[Variant \"chess960\"]\n"
	      "[FEN \"bbqnnrkr/pppppppp/8/8/4P3/8/PPPP1PPP/BBQNNRKR b HFhf e3 0 1\"]\n"
	      "[SetUp \"1\"]\n\n1...e5 *\n",
	      g);
	EXPECT_NE(w.add(g), nullptr);
	EXPECT_EQ(w.losses().chess960, 1u);
	EXPECT_EQ(w.close(why), OK) << why;
}

TEST(Test_CB2Writer, each_name_is_written_once) {
	// The same players (also as each other's opponent), event, site and
	// annotator in every game: the .2lid does not grow with the games.
	auto lidSize = [](int nGames) {
		TempDir dir;
		cb2::Writer w;
		std::string why;
		EXPECT_EQ(w.open(dir.file("x.2cbh"), why), OK) << why;
		for (int i = 0; i < nGames; ++i) {
			Game g;
			parse(i % 2 ? "[Event \"E\"]\n[Site \"S\"]\n[White \"Rossi, Mario\"]\n"
			              "[Black \"Bianchi\"]\n[Annotator \"Verdi\"]\n"
			              "[Result \"*\"]\n\n1.e4 *\n"
			            : "[Event \"E\"]\n[Site \"S\"]\n[White \"Bianchi\"]\n"
			              "[Black \"Rossi, Mario\"]\n[Annotator \"Verdi\"]\n"
			              "[Result \"*\"]\n\n1.d4 *\n",
			      g);
			EXPECT_EQ(w.add(g), nullptr);
		}
		EXPECT_EQ(w.close(why), OK) << why;
		return std::filesystem::file_size(dir.file("x.2lid"));
	};
	EXPECT_EQ(lidSize(2), lidSize(5));
}

TEST(Test_CB2Writer, an_existing_database_is_not_touched) {
	TempDir dir;
	const auto lid = dir.file("x.2lid");
	writeFile(lid, Buf{1, 2, 3});
	cb2::Writer w;
	std::string why;
	EXPECT_EQ(w.open(dir.file("x.2cbh"), why), ERROR_Exists);
	EXPECT_TRUE(std::filesystem::exists(lid));
	EXPECT_EQ(std::filesystem::file_size(lid), 3u);
	EXPECT_FALSE(std::filesystem::exists(dir.file("x.2cbg")));
}

TEST(Test_CB2Writer, an_unfinished_database_is_removed) {
	TempDir dir;
	{
		cb2::Writer w;
		std::string why;
		ASSERT_EQ(w.open(dir.file("x.2cbh"), why), OK);
		Game g;
		parse("[White \"A\"]\n[Black \"B\"]\n[Result \"*\"]\n\n1.e4 *\n", g);
		ASSERT_EQ(w.add(g), nullptr);
		EXPECT_TRUE(std::filesystem::exists(dir.file("x.2cbg")));
	} // destroyed without close()
	EXPECT_TRUE(std::filesystem::is_empty(dir.path));
}
