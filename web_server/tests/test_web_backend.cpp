#include "base_manager.hpp"
#include "book_manager.hpp"
#include "config.hpp"
#include "game_json.hpp"
#include "routes.hpp"
#include "security.hpp"
#include "uci_manager.hpp"

#if defined(_WIN32)
#include <windows.h>
#endif
#include "game.h"
#include "pgnparse.h"
#include "scidbase.h"
#include <cstring>
#include <filesystem>
#include <fstream>
#include <gtest/gtest.h>
#include <httplib.h>
#include <set>
#include <thread>

namespace fs = std::filesystem;

namespace {

fs::path makeTempDir(const std::string& suffix) {
	fs::path p = fs::temp_directory_path() / ("scid_web_test_" + suffix);
	std::error_code ec;
	fs::remove_all(p, ec);
	fs::create_directories(p);
	return p;
}

} // namespace

TEST(ConfigSecurity, RejectsPathTraversal) {
	auto dir = makeTempDir("traversal");
	std::ofstream(dir / "sample.pgn") << "[Event \"Test\"]\n\n1. e4 e5 *\n";

	std::vector<fs::path> roots = {dir};
	EXPECT_TRUE(scidweb::resolveWithinRoots("sample.pgn", roots).has_value());
	EXPECT_FALSE(scidweb::resolveWithinRoots("../etc/passwd", roots).has_value());
	EXPECT_FALSE(scidweb::resolveWithinRoots("/etc/passwd", roots).has_value());
#if defined(_WIN32)
	EXPECT_FALSE(scidweb::resolveWithinRoots("..\\sample.pgn", roots).has_value());
	EXPECT_FALSE(scidweb::resolveWithinRoots("C:\\Windows\\win.ini", roots).has_value());
	EXPECT_FALSE(scidweb::resolveWithinRoots("C:win.ini", roots).has_value());
	EXPECT_FALSE(scidweb::resolveWithinRoots("\\Windows\\win.ini", roots).has_value());
	EXPECT_FALSE(scidweb::resolveWithinRoots("\\\\server\\share\\x.pgn", roots).has_value());
#endif
	EXPECT_FALSE(scidweb::resolveWithinRoots("sub/../../etc/passwd", roots).has_value());

	std::error_code cleanupEc; // a base still open keeps its files on Windows
	fs::remove_all(dir, cleanupEc);
}

// A scan looks four levels of subfolders deep and skips hidden folders, so a
// broad folder (home, Downloads) is not walked to the bottom.
TEST(ConfigSecurity, ScanStopsAtDepthAndSkipsHiddenFolders) {
	auto dir = makeTempDir("scan_depth");
	const std::string pgn = "[Event \"T\"]\n\n1. e4 *\n";
	fs::path four = dir / "a" / "b" / "c" / "d";
	fs::create_directories(four / "e");
	fs::create_directories(dir / ".hidden");
	std::ofstream(dir / "top.pgn") << pgn;
	std::ofstream(four / "deep.pgn") << pgn;
	std::ofstream(four / "e" / "deeper.pgn") << pgn;
	std::ofstream(dir / ".hidden" / "secret.pgn") << pgn;
#if defined(_WIN32)
	// Windows also hides a folder by its attribute, whatever its name.
	fs::create_directories(dir / "Private");
	std::ofstream(dir / "Private" / "private.pgn") << pgn;
	::SetFileAttributesW((dir / "Private").c_str(), FILE_ATTRIBUTE_HIDDEN);
#endif

	std::set<std::string> names;
	for (const auto& e : scidweb::scanDatabases({dir})) names.insert(e.name);
	EXPECT_EQ(names, (std::set<std::string>{"top.pgn", "deep.pgn"}));
	std::error_code cleanupEc;
	fs::remove_all(dir, cleanupEc);
}

// Several database folders: every catalog ID opens the very file it was
// listed for, when two folders hold the same name and when one folder sits
// deeper inside another than the scan looks.
TEST(ConfigSecurity, CatalogIdsOpenTheListedFileAcrossFolders) {
	auto dir = makeTempDir("multi_root");
	const std::string pgn = "[Event \"T\"]\n\n1. e4 *\n";
	fs::path a = dir / "a";
	fs::path b = dir / "b";
	fs::path nested = a / "x" / "y" / "z" / "u" / "v";
	fs::create_directories(b);
	fs::create_directories(nested);
	std::ofstream(a / "games.pgn") << pgn;
	std::ofstream(b / "games.pgn") << pgn << pgn; // a different file, same name
	std::ofstream(nested / "deep.pgn") << pgn;

	auto catalog = scidweb::scanDatabases({a, b, nested});
	std::set<std::string> ids;
	for (const auto& e : catalog) {
		ids.insert(e.id);
		auto resolved = scidweb::resolveDatabase(e.id, {a, b, nested});
		ASSERT_TRUE(resolved.has_value()) << e.id;
		EXPECT_EQ(fs::path(resolved->fullPath), fs::path(e.fullPath)) << e.id;
	}
	EXPECT_EQ(ids, (std::set<std::string>{"games.pgn", "@1/games.pgn", "@2/deep.pgn"}));
	// A folder whose own name starts with '@' is not read as a folder index.
	fs::create_directories(a / "@archive");
	std::ofstream(a / "@archive" / "old.pgn") << pgn;
	for (const auto& e : scidweb::scanDatabases({a})) {
		if (e.name != "old.pgn") continue;
		EXPECT_EQ(e.id, "@0/@archive/old.pgn");
		auto resolved = scidweb::resolveDatabase(e.id, {a});
		ASSERT_TRUE(resolved.has_value());
		EXPECT_EQ(fs::path(resolved->fullPath), fs::path(e.fullPath));
	}
	// A plain path the catalog did not list still opens from a later folder.
	EXPECT_TRUE(scidweb::resolveDatabase("deep.pgn", {a, b, nested}).has_value());
	EXPECT_FALSE(scidweb::resolveDatabase("@7/games.pgn", {a, b}).has_value());
	EXPECT_FALSE(scidweb::resolveDatabase("@x/games.pgn", {a, b}).has_value());
	EXPECT_FALSE(scidweb::resolveDatabase("@1/../a/games.pgn", {a, b}).has_value());
	std::error_code cleanupEc;
	fs::remove_all(dir, cleanupEc);
}

TEST(UciParser, ParsesCpMateAndMultiPvNormalizedToWhite) {
	const std::string startFen =
	    "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1";
	const std::string blackMoveFen =
	    "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1";

	// White to move: +32 cp stays +32
	auto w = scidweb::parseUciInfoLine(
	    "info depth 20 seldepth 28 multipv 1 score cp 32 nodes 123456 nps 500000 time 240 pv e2e4 e7e5 g1f3",
	    startFen);
	ASSERT_TRUE(w.has_value());
	EXPECT_EQ(w->depth, 20);
	EXPECT_EQ(w->multipv, 1);
	ASSERT_TRUE(w->scoreCp.has_value());
	EXPECT_EQ(*w->scoreCp, 32);
	ASSERT_EQ(w->pvSan.size(), 3u);
	EXPECT_EQ(w->pvSan[0], "e4");
	EXPECT_EQ(w->pvSan[1], "e5");
	EXPECT_EQ(w->pvSan[2], "Nf3");

	// Black to move: engine reports +150 cp (good for Black) -> -150 White POV
	auto b = scidweb::parseUciInfoLine(
	    "info depth 18 multipv 2 score cp 150 lowerbound pv c7c5 g1f3",
	    blackMoveFen);
	ASSERT_TRUE(b.has_value());
	ASSERT_TRUE(b->scoreCp.has_value());
	EXPECT_EQ(*b->scoreCp, -150);
	EXPECT_EQ(b->bound, "lowerbound");
	ASSERT_EQ(b->pvSan.size(), 2u);
	EXPECT_EQ(b->pvSan[0], "c5");
	EXPECT_EQ(b->pvSan[1], "Nf3");

	// Black to move: mate 3 for Black -> -3 White POV
	auto m = scidweb::parseUciInfoLine(
	    "info depth 12 multipv 1 score mate 3 pv c7c5", blackMoveFen);
	ASSERT_TRUE(m.has_value());
	ASSERT_TRUE(m->scoreMate.has_value());
	EXPECT_EQ(*m->scoreMate, -3);
}

TEST(BaseManagerAndTree, OpenSearchTreeAndGameJsonRoundTrip) {
	auto dir = makeTempDir("pgn_roundtrip");
	{
		std::ofstream pgn(dir / "mini.pgn");
		pgn << "[Event \"Test Open\"]\n"
		    << "[Site \"Jacksonville\"]\n"
		    << "[Date \"2026.12.05\"]\n"
		    << "[Round \"1\"]\n"
		    << "[White \"Carlsen, Magnus\"]\n"
		    << "[Black \"Nakamura, Hikaru\"]\n"
		    << "[Result \"1-0\"]\n"
		    << "[WhiteElo \"2830\"]\n"
		    << "[BlackElo \"2802\"]\n"
		    << "[ECO \"C50\"]\n\n"
		    << "1. e4 e5 {Solid reply} 2. Nf3 Nc6 (2... Nf6 {Petroff}) 3. Bc4! Bc5 1-0\n\n"
		    << "[Event \"Test Open\"]\n"
		    << "[Site \"Jacksonville\"]\n"
		    << "[Date \"2026.12.05\"]\n"
		    << "[Round \"2\"]\n"
		    << "[White \"Anand, Viswanathan\"]\n"
		    << "[Black \"Carlsen, Magnus\"]\n"
		    << "[Result \"0-1\"]\n"
		    << "[WhiteElo \"2750\"]\n"
		    << "[BlackElo \"2830\"]\n"
		    << "[ECO \"B20\"]\n\n"
		    << "1. e4 c5 2. Nf3 d6 0-1\n";
	}

	scidweb::ServerConfig cfg;
	cfg.dbDirs = {dir};
	cfg.ecoFile = fs::path(SCID_REPO_DIR) / "scid.eco";

	scidweb::BaseManager mgr(cfg);
	EXPECT_TRUE(mgr.ecoLoaded());

	std::string err;
	int status = 0;
	auto opened = mgr.openBase("mini.pgn", err, status);
	ASSERT_FALSE(opened.is_null()) << err;
	EXPECT_EQ(status, 200);
	EXPECT_EQ(opened["numGames"], 2);
	int baseId = opened["baseId"];

	// Opening tree from start position
	auto tree = mgr.queryTree(
	    baseId, "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1",
	    "sess1", 1, "", "frequency", false, err, status);
	ASSERT_FALSE(tree.is_null()) << err;
	EXPECT_EQ(tree["totalGames"], 2);
	ASSERT_EQ(tree["moves"].size(), 1u);
	EXPECT_EQ(tree["moves"][0]["san"], "e4");
	EXPECT_EQ(tree["moves"][0]["uci"], "e2e4");
	EXPECT_EQ(tree["moves"][0]["count"], 2);

	// Header search for White = Carlsen
	scidweb::HeaderSearchQuery q;
	q.white = "Carlsen";
	auto searched = mgr.searchHeader(baseId, "sess1", q, err, status);
	ASSERT_FALSE(searched.is_null()) << err;
	EXPECT_EQ(searched["matched"], 1);

	// List games with header filter
	auto list = mgr.listGames(baseId, searched["filterId"], "N+", 0, 10, err, status);
	ASSERT_FALSE(list.is_null()) << err;
	ASSERT_EQ(list["games"].size(), 1u);
	EXPECT_EQ(list["games"][0]["white"], "Carlsen, Magnus");
	EXPECT_EQ(list["games"][0]["round"], "1");
	EXPECT_EQ(list["games"][0]["avgElo"], (2830 + 2802) / 2);
	EXPECT_EQ(list["games"][0]["year"], 2026);
	EXPECT_EQ(list["games"][0]["deleted"], false);
	EXPECT_EQ(list["games"][0]["customStart"], false);
	EXPECT_TRUE(list["games"][0].contains("eventDate"));
	EXPECT_TRUE(list["games"][0].contains("endMaterial"));
	EXPECT_TRUE(list["games"][0].contains("rating"));

	// List all games sorted descending by Round (n-)
	auto byRound = mgr.listGames(baseId, "dbfilter", "n-", 0, 10, err, status);
	ASSERT_FALSE(byRound.is_null()) << err;
	ASSERT_EQ(byRound["games"].size(), 2u);
	EXPECT_EQ(byRound["games"][0]["round"], "2");
	EXPECT_EQ(byRound["games"][1]["round"], "1");

	// List all games sorted descending by Average Elo (R-)
	auto byAvgElo = mgr.listGames(baseId, "dbfilter", "R-", 0, 10, err, status);
	ASSERT_FALSE(byAvgElo.is_null()) << err;
	ASSERT_EQ(byAvgElo["games"].size(), 2u);
	EXPECT_GE(byAvgElo["games"][0]["avgElo"].get<int>(),
	          byAvgElo["games"][1]["avgElo"].get<int>());

	// Decode game 1 and verify variation, comment, and NAG serialization
	auto g1 = mgr.getGame(baseId, 1, err, status);
	ASSERT_FALSE(g1.is_null()) << err;
	EXPECT_EQ(g1["tags"]["White"], "Carlsen, Magnus");
	ASSERT_GE(g1["moves"].size(), 6u);
	EXPECT_EQ(g1["moves"][1]["san"], "e5");
	EXPECT_EQ(g1["moves"][1]["comment"], "Solid reply");
	// Move 4 (index 3, 2...Nc6) should have variation 2...Nf6
	ASSERT_TRUE(g1["moves"][3].contains("variations"));
	ASSERT_EQ(g1["moves"][3]["variations"].size(), 1u);
	EXPECT_EQ(g1["moves"][3]["variations"][0][0]["san"], "Nf6");
	EXPECT_EQ(g1["moves"][3]["variations"][0][0]["comment"], "Petroff");
	// Move 5 (index 4, 3.Bc4!) should have "!" NAG
	ASSERT_FALSE(g1["moves"][4]["nags"].empty());
	EXPECT_EQ(g1["moves"][4]["nags"][0], "!");

	std::error_code cleanupEc; // a base still open keeps its files on Windows
	fs::remove_all(dir, cleanupEc);
}

TEST(BookManager, QueriesBundledPolyglotBook) {
	fs::path booksDir = fs::path(SCID_REPO_DIR) / "books";
	ASSERT_TRUE(fs::is_directory(booksDir));

	scidweb::BookManager bm({booksDir});
	auto cat = bm.catalog();
	ASSERT_FALSE(cat.empty());

	std::string err;
	auto res = bm.queryMoves(
	    "gm2600.bin",
	    "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1", err);
	ASSERT_FALSE(res.is_null()) << err;
	ASSERT_FALSE(res["moves"].empty());
	// Top GM moves from starting position should have valid SAN and UCI
	EXPECT_FALSE(res["moves"][0]["san"].get<std::string>().empty());
	EXPECT_EQ(res["moves"][0]["uci"].get<std::string>().size(), 4u);
}

TEST(BaseManagerAdvanced, PositionMaterialTopGamesAndSi5Save) {
	auto dir = makeTempDir("si5_advanced");
	fs::path basePath = dir / "workbench";

	// Create a writable SCID5 database with 2 games
	{
		scidBaseT db;
		ASSERT_EQ(db.open("SCID5", FMODE_Create, basePath.string().c_str()), OK);
		const char* pgn1 =
		    "[Event \"Alpha Cup\"]\n[Site \"StAug\"]\n[Date \"2026.10.01\"]\n"
		    "[Round \"1\"]\n[White \"Carlsen, Magnus\"]\n[Black \"Caruana, Fabiano\"]\n"
		    "[Result \"1-0\"]\n[WhiteElo \"2835\"]\n[BlackElo \"2805\"]\n\n"
		    "1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 1-0\n";
		const char* pgn2 =
		    "[Event \"Endgame Study\"]\n[Site \"StAug\"]\n[Date \"2026.10.02\"]\n"
		    "[Round \"2\"]\n[White \"Alpha\"]\n[Black \"Beta\"]\n"
		    "[Result \"1/2-1/2\"]\n[WhiteElo \"2200\"]\n[BlackElo \"2180\"]\n"
		    "[SetUp \"1\"]\n[FEN \"8/8/8/8/8/2k5/2p5/2K2R2 w - - 0 1\"]\n\n"
		    "1. Rf3+ Kd4 2. Kxc2 1/2-1/2\n";
		Game g1, g2;
		PgnParseLog log1, log2;
		ASSERT_TRUE(pgnParseGame(pgn1, std::strlen(pgn1), g1, log1)) << log1.log;
		ASSERT_TRUE(pgnParseGame(pgn2, std::strlen(pgn2), g2, log2)) << log2.log;
		ASSERT_EQ(db.saveGame(&g1), OK);
		ASSERT_EQ(db.saveGame(&g2), OK);
		db.Close();
	}

	scidweb::ServerConfig cfg;
	cfg.dbDirs = {dir};
	cfg.ecoFile = fs::path(SCID_REPO_DIR) / "scid.eco";
	scidweb::BaseManager mgr(cfg);

	std::string err;
	int status = 0;
	auto opened = mgr.openBase("workbench", err, status);
	ASSERT_FALSE(opened.is_null()) << err;
	EXPECT_EQ(opened["readOnly"], false);
	EXPECT_EQ(opened["numGames"], 2);
	int baseId = opened["baseId"];

	// 1. Opening tree should include summary & topGames ordered by Elo
	auto tree = mgr.queryTree(
	    baseId, "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1",
	    "s1", 1, "", "frequency", false, err, status);
	ASSERT_FALSE(tree.is_null()) << err;
	EXPECT_EQ(tree["totalGames"], 1);
	EXPECT_EQ(tree["summary"]["whiteWins"], 1);
	ASSERT_EQ(tree["topGames"].size(), 1u);
	EXPECT_EQ(tree["topGames"][0]["white"], "Carlsen, Magnus");
	EXPECT_EQ(tree["topGames"][0]["ply"], 1);

	// 2. Position search (exact after 1. e4 e5 2. Nf3 Nc6)
	scidweb::PositionSearchQuery pq;
	pq.fen = "r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3";
	pq.searchType = "exact";
	auto posRes = mgr.searchPosition(baseId, "s1", pq, err, status);
	ASSERT_FALSE(posRes.is_null()) << err;
	EXPECT_EQ(posRes["matched"], 1);

	// 3. Material search (K+R vs K+P: 0 queens, 1 white rook, 0 black rooks, 0 minors, 0 white pawns, 1 black pawn)
	scidweb::MaterialSearchQuery mq;
	mq.wqMax = 0; mq.bqMax = 0;
	mq.wrMin = 1; mq.wrMax = 1; mq.brMax = 0;
	mq.wbMax = 0; mq.bbMax = 0; mq.wnMax = 0; mq.bnMax = 0;
	mq.wpMax = 0; mq.bpMin = 1; mq.bpMax = 1;
	mq.minMove = 0;
	auto matRes = mgr.searchMaterial(baseId, "s1", mq, err, status);
	ASSERT_FALSE(matRes.is_null()) << err;
	EXPECT_EQ(matRes["matched"], 1);

	// 4. Save edited Game #1 (replace with comment + NAG + variation)
	const std::string editedPgn =
	    "[Event \"Alpha Cup\"]\n[Site \"StAug\"]\n[Date \"2026.10.01\"]\n"
	    "[Round \"1\"]\n[White \"Carlsen, Magnus\"]\n[Black \"Caruana, Fabiano\"]\n"
	    "[Result \"1-0\"]\n[WhiteElo \"2835\"]\n[BlackElo \"2805\"]\n\n"
	    "1. e4 e5 2. Nf3 Nc6 3. Bb5 $1 {Ruy Lopez} (3. Bc4 Bc5) 3... a6 4. Ba4 Nf6 1-0\n";
	auto saved1 = mgr.saveGame(baseId, 1, editedPgn, err, status);
	ASSERT_FALSE(saved1.is_null()) << err;
	EXPECT_EQ(saved1["replaced"], true);
	EXPECT_EQ(saved1["gameNum"], 1);
	EXPECT_EQ(saved1["numGames"], 2);
	EXPECT_EQ(saved1["game"]["moves"][4]["san"], "Bb5");
	EXPECT_EQ(saved1["game"]["moves"][4]["comment"], "Ruy Lopez");
	ASSERT_FALSE(saved1["game"]["moves"][4]["nags"].empty());
	EXPECT_EQ(saved1["game"]["moves"][4]["nags"][0], "!");
	ASSERT_EQ(saved1["game"]["moves"][4]["variations"].size(), 1u);

	// 5. Append new Game #3 (gameNum == 0)
	const std::string newPgn =
	    "[Event \"New Prep\"]\n[White \"Acero\"]\n[Black \"Opponent\"]\n[Result \"*\"]\n\n"
	    "1. d4 d5 2. c4 e6 *\n";
	auto saved3 = mgr.saveGame(baseId, 0, newPgn, err, status);
	ASSERT_FALSE(saved3.is_null()) << err;
	EXPECT_EQ(saved3["replaced"], false);
	EXPECT_EQ(saved3["gameNum"], 3);
	EXPECT_EQ(saved3["numGames"], 3);

	// 6. Read-only mode must refuse save with 403. Close the writable copy
	// first: on Windows the core shares an open database for reading only, so
	// a second handle cannot open it while the first can write.
	ASSERT_TRUE(mgr.closeBase(baseId, err)) << err;
	scidweb::ServerConfig roCfg = cfg;
	roCfg.readOnly = true;
	scidweb::BaseManager roMgr(roCfg);
	auto roOpened = roMgr.openBase("workbench", err, status);
	ASSERT_FALSE(roOpened.is_null()) << err;
	EXPECT_EQ(roOpened["readOnly"], true);
	auto denied = roMgr.saveGame(roOpened["baseId"], 1, editedPgn, err, status);
	EXPECT_TRUE(denied.is_null());
	EXPECT_EQ(status, 403);

	std::error_code cleanupEc; // a base still open keeps its files on Windows
	fs::remove_all(dir, cleanupEc);
}

// A database another program holds for writing (the desktop app, say): Linux
// and macOS open it read-only beside the writer; Windows refuses any second
// open, and scid-web must say why instead of quoting a SCID error number.
TEST(BaseManagerAdvanced, DatabaseHeldByAnotherProgram) {
	auto dir = makeTempDir("si5_held");
	fs::path basePath = dir / "held";
	scidBaseT holder; // stands in for the other program: holds the lock
	ASSERT_EQ(holder.open("SCID5", FMODE_Create, basePath.string().c_str()), OK);

	scidweb::ServerConfig cfg;
	cfg.dbDirs = {dir};
	scidweb::BaseManager mgr(cfg);
	std::string err;
	int status = 0;
	auto opened = mgr.openBase("held", err, status);
#if defined(_WIN32)
	EXPECT_TRUE(opened.is_null());
	EXPECT_EQ(status, 409);
	EXPECT_NE(err.find("open in another program"), std::string::npos) << err;
#else
	ASSERT_FALSE(opened.is_null()) << err;
	EXPECT_EQ(opened["readOnly"], true);
#endif
	std::error_code cleanupEc;
	fs::remove_all(dir, cleanupEc);
}

// Saving replaces the game with the PGN the client sends back, which is built
// from the tags getGame returned. The game's flags (Deleted, user flags) must
// travel in those tags, or every save of a flagged game silently clears them.
TEST(BaseManagerAdvanced, SaveKeepsGameFlags) {
	auto dir = makeTempDir("si5_flags");
	fs::path basePath = dir / "flagged";
	{
		scidBaseT db;
		ASSERT_EQ(db.open("SCID5", FMODE_Create, basePath.string().c_str()), OK);
		const char* pgn =
		    "[Event \"Flags\"]\n[White \"A\"]\n[Black \"B\"]\n[Result \"*\"]\n"
		    "[ScidFlags \"DW\"]\n\n1. e4 e5 *\n";
		Game g;
		PgnParseLog log;
		ASSERT_TRUE(pgnParseGame(pgn, std::strlen(pgn), g, log)) << log.log;
		ASSERT_EQ(db.saveGame(&g), OK);
		db.Close();
	}

	scidweb::ServerConfig cfg;
	cfg.dbDirs = {dir};
	scidweb::BaseManager mgr(cfg);
	std::string err;
	int status = 0;
	auto opened = mgr.openBase("flagged", err, status);
	ASSERT_FALSE(opened.is_null()) << err;
	int baseId = opened["baseId"];

	auto game = mgr.getGame(baseId, 1, err, status);
	ASSERT_FALSE(game.is_null()) << err;
	ASSERT_TRUE(game["tags"].contains("ScidFlags"));
	EXPECT_EQ(game["tags"]["ScidFlags"], "DW");

	// What the web client sends on save: its tags, then the edited moves.
	std::string pgn;
	for (const auto& [k, v] : game["tags"].items()) {
		pgn += "[" + k + " \"" + v.get<std::string>() + "\"]\n";
	}
	pgn += "\n1. e4 e5 2. Nf3 *\n";
	auto saved = mgr.saveGame(baseId, 1, pgn, err, status);
	ASSERT_FALSE(saved.is_null()) << err;
	// The returned game is decoded again from the stored index entry.
	ASSERT_TRUE(saved["game"]["tags"].contains("ScidFlags"));
	EXPECT_EQ(saved["game"]["tags"]["ScidFlags"], "DW");

	std::error_code cleanupEc; // a base still open keeps its files on Windows
	fs::remove_all(dir, cleanupEc);
}

TEST(SearchWildcardsAndAutocomplete, AnchoredGlobAndNameSuggestions) {
	auto dir = makeTempDir("glob_names");
	{
		std::ofstream pgn(dir / "players.pgn");
		pgn << "[Event \"Riga\"]\n[White \"Tal, Mikhail\"]\n[Black \"Spassky, Boris\"]\n[Result \"1-0\"]\n\n1. e4 e5 1-0\n\n"
		    << "[Event \"Riga\"]\n[White \"Tal, Mikhail\"]\n[Black \"Botvinnik, Mikhail\"]\n[Result \"1-0\"]\n\n1. e4 c5 1-0\n\n"
		    << "[Event \"Moscow\"]\n[White \"Tal, Mihail\"]\n[Black \"Keres, Paul\"]\n[Result \"1/2-1/2\"]\n\n1. e4 e5 1/2-1/2\n\n"
		    << "[Event \"Open\"]\n[White \"Vymetal, Milan\"]\n[Black \"Catal, Metin\"]\n[Result \"0-1\"]\n\n1. d4 d5 0-1\n";
	}

	scidweb::ServerConfig cfg;
	cfg.dbDirs = {dir};
	scidweb::BaseManager mgr(cfg);
	std::string err;
	int status = 0;
	auto opened = mgr.openBase("players.pgn", err, status);
	ASSERT_FALSE(opened.is_null()) << err;
	int baseId = opened["baseId"];

	// Anchored glob: "Tal, M*" matches Mikhail + Mihail (3 games) and excludes Vymetal/Catal!
	scidweb::HeaderSearchQuery q1;
	q1.player = "Tal, M*";
	auto r1 = mgr.searchHeader(baseId, "g1", q1, err, status);
	ASSERT_FALSE(r1.is_null()) << err;
	EXPECT_EQ(r1["matched"], 3);

	// Single-char '?' glob: "Tal, M?hail" matches only "Tal, Mihail" (1 game)
	scidweb::HeaderSearchQuery q2;
	q2.player = "Tal, M?hail";
	auto r2 = mgr.searchHeader(baseId, "g1", q2, err, status);
	ASSERT_FALSE(r2.is_null()) << err;
	EXPECT_EQ(r2["matched"], 1);

	// Unquoted substring (backwards compatible): "Tal, M" matches all 4 games (including Vymetal/Catal)
	scidweb::HeaderSearchQuery q3;
	q3.player = "Tal, M";
	auto r3 = mgr.searchHeader(baseId, "g1", q3, err, status);
	ASSERT_FALSE(r3.is_null()) << err;
	EXPECT_EQ(r3["matched"], 4);

	// Autocomplete: prefix matches ("Tal, Mikhail" count=2, "Tal, Mihail" count=1) come before substring ("Vymetal, Milan")
	auto sug = mgr.suggestNames(baseId, "player", "Tal, M", 10, err, status);
	ASSERT_FALSE(sug.is_null()) << err;
	ASSERT_GE(sug["matches"].size(), 3u);
	EXPECT_EQ(sug["matches"][0]["name"], "Tal, Mikhail");
	EXPECT_EQ(sug["matches"][0]["count"], 2);
	EXPECT_EQ(sug["matches"][1]["name"], "Tal, Mihail");
	EXPECT_EQ(sug["matches"][1]["count"], 1);

	// Autocomplete with glob "Tal, M*" excludes Vymetal & Catal
	auto sugGlob = mgr.suggestNames(baseId, "player", "Tal, M*", 10, err, status);
	ASSERT_FALSE(sugGlob.is_null()) << err;
	EXPECT_EQ(sugGlob["matches"].size(), 2u);

	std::error_code cleanupEc; // a base still open keeps its files on Windows
	fs::remove_all(dir, cleanupEc);
}

// A minimum rating with no maximum reaches the highest rating a base can hold.
TEST(SearchRatings, OpenEndedMinimumReachesTheLimit) {
	auto dir = makeTempDir("search_ratings");
	{
		std::ofstream pgn(dir / "engines.pgn");
		for (int elo : {2850, 4000, int(MAX_ELO)}) {
			pgn << "[White \"Engine\"]\n[Black \"Other\"]\n"
			    << "[WhiteElo \"" << elo << "\"]\n[BlackElo \"" << elo
			    << "\"]\n\n1. e4 *\n\n";
		}
	}
	scidweb::ServerConfig cfg;
	cfg.dbDirs = {dir};
	scidweb::BaseManager mgr(cfg);
	std::string err;
	int status = 0;
	auto opened = mgr.openBase("engines.pgn", err, status);
	ASSERT_FALSE(opened.is_null()) << err;
	for (auto field : {&scidweb::HeaderSearchQuery::eloMin,
	                   &scidweb::HeaderSearchQuery::weloMin,
	                   &scidweb::HeaderSearchQuery::beloMin}) {
		scidweb::HeaderSearchQuery q;
		q.*field = 2900;
		auto found = mgr.searchHeader(opened["baseId"], "r", q, err, status);
		ASSERT_FALSE(found.is_null()) << err;
		EXPECT_EQ(found["matched"], 2);
	}
	std::error_code cleanupEc;
	fs::remove_all(dir, cleanupEc);
}

TEST(SecurityGuardHttp, EnforcesHostOriginAndSessionToken) {
	auto dir = makeTempDir("http_security");
	{
		std::ofstream pgn(dir / "mini.pgn");
		pgn << "[Event \"Sec Test\"]\n[White \"A\"]\n[Black \"B\"]\n[Result \"*\"]\n\n1. e4 e5 *\n";
	}

	scidweb::ServerConfig cfg;
	cfg.host = "127.0.0.1";
	cfg.dbDirs = {dir};
	cfg.authToken = "test-secret-token-1234";
	cfg.allowedOrigins = {"http://localhost:5173"};

	scidweb::BaseManager bases(cfg);
	scidweb::BookManager books(cfg.bookDirs);
	scidweb::UciManager uci({});
	scidweb::SecurityGuard security(cfg);

	httplib::Server server;
	scidweb::registerRoutes(server, bases, books, uci, &security);
	int port = server.bind_to_any_port("127.0.0.1");
	ASSERT_GT(port, 0);
	std::thread serverThread([&]() { server.listen_after_bind(); });
	struct ServerCleanup {
		httplib::Server& srv;
		std::thread& th;
		fs::path dir;
		~ServerCleanup() {
			srv.stop();
			if (th.joinable()) th.join();
			std::error_code ec;
			fs::remove_all(dir, ec);
		}
	} cleanup{server, serverThread, dir};
	server.wait_until_ready();

	httplib::Client cli("127.0.0.1", port);
	// Each check gets its own connection: a keep-alive socket the server closes
	// at its request limit can lose the next response on Windows.
	cli.set_keep_alive(false);

	// 1. Health endpoint works without token on loopback Host
	auto health = cli.Get("/api/v1/health");
	ASSERT_TRUE(health);
	EXPECT_EQ(health->status, 200);

	// 2. DNS rebinding: foreign Host header is rejected with 403
	auto badHost = cli.Get("/api/v1/health", {{"Host", "evil.example:8780"}});
	ASSERT_TRUE(badHost);
	EXPECT_EQ(badHost->status, 403);

	// 3. Cross-origin POST is rejected with 403 even with valid token
	auto badOrigin = cli.Post(
	    "/api/v1/bases/open",
	    {{"Origin", "https://evil.example"}, {"X-Scid-Token", cfg.authToken}},
	    R"({"path":"mini.pgn"})", "application/json");
	ASSERT_TRUE(badOrigin);
	EXPECT_EQ(badOrigin->status, 403);

	// 4. Cross-site Sec-Fetch-Site is rejected with 403
	auto badFetchSite = cli.Post(
	    "/api/v1/bases/open",
	    {{"Sec-Fetch-Site", "cross-site"}, {"X-Scid-Token", cfg.authToken}},
	    R"({"path":"mini.pgn"})", "application/json");
	ASSERT_TRUE(badFetchSite);
	EXPECT_EQ(badFetchSite->status, 403);

	// 5. Missing or wrong session token is rejected with 403
	auto noTok = cli.Post("/api/v1/bases/open", R"({"path":"mini.pgn"})", "application/json");
	ASSERT_TRUE(noTok);
	EXPECT_EQ(noTok->status, 403);

	auto wrongTok = cli.Post(
	    "/api/v1/bases/open", {{"X-Scid-Token", "wrong"}},
	    R"({"path":"mini.pgn"})", "application/json");
	ASSERT_TRUE(wrongTok);
	EXPECT_EQ(wrongTok->status, 403);

	// 6. Same-origin Host + matching Origin + valid token succeeds
	const std::string sameOrigin = "http://127.0.0.1:" + std::to_string(port);
	auto okOpen = cli.Post(
	    "/api/v1/bases/open",
	    {{"Origin", sameOrigin}, {"X-Scid-Token", cfg.authToken}},
	    R"({"path":"mini.pgn"})", "application/json");
	ASSERT_TRUE(okOpen);
	EXPECT_EQ(okOpen->status, 200);

	// 7. Explicitly allowlisted Origin + Bearer auth succeeds
	auto okBearer = cli.Get(
	    "/api/v1/bases",
	    {{"Origin", "http://localhost:5173"},
	     {"Authorization", "Bearer " + cfg.authToken}});
	ASSERT_TRUE(okBearer);
	EXPECT_EQ(okBearer->status, 200);

	// 8. HTML meta token injection places token before </head>
	const std::string injected =
	    scidweb::injectMetaToken("<html><head><title>Test</title></head><body></body></html>",
	                             cfg.authToken);
	EXPECT_NE(injected.find("meta name=\"scid-web-token\""), std::string::npos);
	EXPECT_NE(injected.find(cfg.authToken), std::string::npos);

	// 9. Wildcard bind without --allowed-host still rejects foreign Host (anti-DNS-rebinding)
	scidweb::ServerConfig wildCfg;
	wildCfg.host = "0.0.0.0";
	wildCfg.authToken = "tok";
	scidweb::SecurityGuard wildGuard(wildCfg);
	httplib::Request wildReq;
	httplib::Response wildRes;
	wildReq.method = "GET";
	wildReq.path = "/";
	wildReq.headers.emplace("Host", "evil.example:8780");
	EXPECT_FALSE(wildGuard.authorizeStatic(wildReq, wildRes));
	EXPECT_EQ(wildRes.status, 403);

	// 10. Unbracketed IPv6 bind host normalizes so bracketed Host header is accepted
	scidweb::ServerConfig ipv6Cfg;
	ipv6Cfg.host = "fd00::5";
	ipv6Cfg.authToken = "tok";
	scidweb::SecurityGuard ipv6Guard(ipv6Cfg);
	httplib::Request ipv6Req;
	httplib::Response ipv6Res;
	ipv6Req.method = "GET";
	ipv6Req.path = "/";
	ipv6Req.headers.emplace("Host", "[fd00::5]:8780");
	EXPECT_TRUE(ipv6Guard.authorizeStatic(ipv6Req, ipv6Res));

	// 11. Malformed JSON type and out-of-range uint32 return 400 rather than 500/wrap
	auto badType = cli.Post(
	    "/api/v1/bases/open",
	    {{"Origin", sameOrigin}, {"X-Scid-Token", cfg.authToken}},
	    R"({"path":5})", "application/json");
	ASSERT_TRUE(badType);
	EXPECT_EQ(badType->status, 400);

	auto badGameNum = cli.Post(
	    "/api/v1/bases/1/games/save",
	    {{"Origin", sameOrigin}, {"X-Scid-Token", cfg.authToken}},
	    R"({"gameNum":4294967297,"pgn":"1. e4 *"})", "application/json");
	ASSERT_TRUE(badGameNum);
	EXPECT_EQ(badGameNum->status, 400);

	// 12. Fetch Metadata: top-level cross-site GET document navigation to /
	//     is allowed (clicking a link from another site), while iframes,
	//     fetch/XHR, POST forms, and /api/* remain blocked.
	{
		scidweb::ServerConfig navCfg;
		navCfg.host = "127.0.0.1";
		navCfg.authToken = "tok";
		navCfg.allowedHosts = {"chess.example.ts.net:8780"};
		scidweb::SecurityGuard navGuard(navCfg);

		auto makeReq = [](const std::string& method, const std::string& path,
		                  std::initializer_list<std::pair<std::string, std::string>> hdrs) {
			httplib::Request req;
			req.method = method;
			req.path = path;
			req.headers.emplace("Host", "chess.example.ts.net:8780");
			for (const auto& kv : hdrs) {
				req.headers.emplace(kv.first, kv.second);
			}
			return req;
		};

		// Top-level link click to / -> allowed
		{
			auto req = makeReq("GET", "/",
			                   {{"Sec-Fetch-Site", "cross-site"},
			                    {"Sec-Fetch-Mode", "navigate"},
			                    {"Sec-Fetch-Dest", "document"}});
			httplib::Response res;
			EXPECT_TRUE(navGuard.authorizeStatic(req, res));
		}

		// Cross-site iframe embed of / -> blocked
		{
			auto req = makeReq("GET", "/",
			                   {{"Sec-Fetch-Site", "cross-site"},
			                    {"Sec-Fetch-Mode", "navigate"},
			                    {"Sec-Fetch-Dest", "iframe"}});
			httplib::Response res;
			EXPECT_FALSE(navGuard.authorizeStatic(req, res));
			EXPECT_EQ(res.status, 403);
		}

		// Cross-site fetch() to / -> blocked
		{
			auto req = makeReq("GET", "/",
			                   {{"Sec-Fetch-Site", "cross-site"},
			                    {"Sec-Fetch-Mode", "cors"},
			                    {"Sec-Fetch-Dest", "empty"}});
			httplib::Response res;
			EXPECT_FALSE(navGuard.authorizeStatic(req, res));
			EXPECT_EQ(res.status, 403);
		}

		// Cross-site POST form navigation to / -> blocked
		{
			auto req = makeReq("POST", "/",
			                   {{"Sec-Fetch-Site", "cross-site"},
			                    {"Sec-Fetch-Mode", "navigate"},
			                    {"Sec-Fetch-Dest", "document"}});
			httplib::Response res;
			EXPECT_FALSE(navGuard.authorizeStatic(req, res));
			EXPECT_EQ(res.status, 403);
		}

		// Cross-site top-level navigation to /api/v1/health -> still blocked
		{
			auto req = makeReq("GET", "/api/v1/health",
			                   {{"Sec-Fetch-Site", "cross-site"},
			                    {"Sec-Fetch-Mode", "navigate"},
			                    {"Sec-Fetch-Dest", "document"}});
			httplib::Response res;
			EXPECT_FALSE(navGuard.authorize(req, res));
			EXPECT_EQ(res.status, 403);
		}
	}
}

#ifdef SCID_FAKE_UCI_ENGINE
// A whole analysis through UciManager and EngineProcess, with the fake engine
// in fake_uci_engine.cpp: it answers only when its arguments survived the
// command line (quotes, spaces, a trailing backslash, an empty argument) and
// it runs in the configured working directory.
TEST(UciManagerProcess, AnalysesWithArgumentsAndWorkdir) {
	auto workdir = makeTempDir("fake_engine_cwd");
	std::ofstream(workdir / "fake_engine_marker.txt") << "x\n";

	scidweb::EngineSpec spec;
	spec.id = "fake";
	spec.name = "Fake";
	spec.command = SCID_FAKE_UCI_ENGINE;
	spec.args = {"plain", "with space", "with \"quotes\"", "trailing backslash\\", ""};
	spec.workdir = workdir.string();
	scidweb::UciManager uci({spec});

	const std::string fen = "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1";
	std::string error;
	ASSERT_TRUE(uci.startAnalysis("s1", "fake", fen, 1, 1, 16, error)) << error;

	auto waitFor = [&](const std::string& name) -> nlohmann::json {
		scidweb::SseEvent ev;
		for (int i = 0; i < 50; ++i) {
			if (!uci.waitEvent("s1", ev, 200)) break;
			if (ev.event == name) return nlohmann::json::parse(ev.data);
		}
		return nullptr;
	};

	auto info = waitFor("info");
	ASSERT_FALSE(info.is_null()) << "no info line: the engine did not accept its "
	                                "arguments or working directory";
	EXPECT_EQ(info["scoreCp"], -31);
	EXPECT_EQ(info["pvSan"], nlohmann::json::array({"c5", "Nf3"}));

	ASSERT_TRUE(uci.stopAnalysis("s1"));
	auto best = waitFor("bestmove");
	ASSERT_FALSE(best.is_null());
	EXPECT_EQ(best["bestmove"], "c7c5");

	// A second search reuses the running engine.
	ASSERT_TRUE(uci.startAnalysis("s1", "fake", fen, 1, 1, 16, error)) << error;
	EXPECT_FALSE(waitFor("info").is_null());

	uci.shutdown();
	std::error_code cleanupEc;
	fs::remove_all(workdir, cleanupEc);
}

TEST(UciManagerProcess, ReportsAnEngineThatCannotStart) {
	scidweb::EngineSpec spec;
	spec.id = "missing";
	spec.name = "Missing";
	spec.command = (fs::temp_directory_path() / "no_such_engine_scid_web").string();
	scidweb::UciManager uci({spec});
	std::string error;
	const std::string fen = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1";
	// POSIX forks before exec fails, so the start itself succeeds there and
	// the stream just ends; Windows fails at CreateProcess. Neither may hang.
	if (!uci.startAnalysis("s2", "missing", fen, 1, 1, 16, error)) {
		EXPECT_FALSE(error.empty());
	}
	uci.shutdown();
}

namespace {

template <typename Pred>
bool waitUntil(Pred pred, std::chrono::milliseconds timeout) {
	const auto deadline = std::chrono::steady_clock::now() + timeout;
	while (std::chrono::steady_clock::now() < deadline) {
		if (pred()) return true;
		std::this_thread::sleep_for(std::chrono::milliseconds(15));
	}
	return pred();
}

scidweb::EngineSpec makeFakeEngineSpec(const fs::path& workdir) {
	scidweb::EngineSpec spec;
	spec.id = "fake";
	spec.name = "Fake";
	spec.command = SCID_FAKE_UCI_ENGINE;
	spec.args = {"plain", "with space", "with \"quotes\"", "trailing backslash\\", ""};
	spec.workdir = workdir.string();
	return spec;
}

} // namespace

TEST(UciManagerProcess, StopsOrphanSearchAndEvictsIdleSessionOnStreamDisconnect) {
	auto workdir = makeTempDir("fake_engine_reaper");
	std::ofstream(workdir / "fake_engine_marker.txt") << "x\n";

	scidweb::UciLifecycleOptions opts;
	opts.orphanSearchGrace = std::chrono::milliseconds(100);
	opts.idleProcessTimeout = std::chrono::milliseconds(250);
	opts.maxSearchDuration = std::chrono::milliseconds(0);
	opts.reaperInterval = std::chrono::milliseconds(25);

	scidweb::UciManager uci({makeFakeEngineSpec(workdir)}, opts);
	const std::string fen =
	    "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1";

	// Stopping an unknown session must not allocate a ghost session entry.
	EXPECT_TRUE(uci.stopAnalysis("unknown-session"));
	EXPECT_EQ(uci.sessionCount(), 0u);

	auto lease = uci.openStream("s-orphan");
	ASSERT_NE(lease, nullptr);

	std::string error;
	ASSERT_TRUE(uci.startAnalysis("s-orphan", "fake", fen, 1, 1, 16, error)) << error;
	ASSERT_TRUE(waitUntil([&]() { return uci.isSearching("s-orphan"); },
	                      std::chrono::milliseconds(500)));
	EXPECT_TRUE(uci.hasRunningProcess("s-orphan"));
	EXPECT_EQ(uci.sessionCount(), 1u);

	// Client closes tab / SSE disconnects without calling /engine/stop.
	lease->release();

	// Search must stop once orphanSearchGrace elapses.
	EXPECT_TRUE(waitUntil([&]() { return !uci.isSearching("s-orphan"); },
	                      std::chrono::milliseconds(1500)));

	// Engine process must shut down and session must be evicted after idleProcessTimeout.
	EXPECT_TRUE(waitUntil(
	    [&]() {
		    return !uci.hasRunningProcess("s-orphan") && uci.sessionCount() == 0u;
	    },
	    std::chrono::milliseconds(2000)));

	uci.shutdown();
	std::error_code cleanupEc;
	fs::remove_all(workdir, cleanupEc);
}

TEST(UciManagerProcess, BriefReconnectSurvivesGraceWindow) {
	auto workdir = makeTempDir("fake_engine_reconnect");
	std::ofstream(workdir / "fake_engine_marker.txt") << "x\n";

	scidweb::UciLifecycleOptions opts;
	opts.orphanSearchGrace = std::chrono::milliseconds(200);
	opts.idleProcessTimeout = std::chrono::milliseconds(400);
	opts.maxSearchDuration = std::chrono::milliseconds(0);
	opts.reaperInterval = std::chrono::milliseconds(25);

	scidweb::UciManager uci({makeFakeEngineSpec(workdir)}, opts);
	const std::string fen =
	    "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1";

	auto lease1 = uci.openStream("s-reconn");
	std::string error;
	ASSERT_TRUE(uci.startAnalysis("s-reconn", "fake", fen, 1, 1, 16, error)) << error;

	// Drop and immediately reconnect within orphanSearchGrace.
	lease1->release();
	auto lease2 = uci.openStream("s-reconn");
	ASSERT_NE(lease2, nullptr);
	EXPECT_TRUE(lease2->initialStateJson()["searching"].get<bool>());

	std::this_thread::sleep_for(std::chrono::milliseconds(300));
	EXPECT_TRUE(uci.isSearching("s-reconn"));
	EXPECT_TRUE(uci.hasRunningProcess("s-reconn"));

	lease2->release();
	uci.shutdown();
	std::error_code cleanupEc;
	fs::remove_all(workdir, cleanupEc);
}

TEST(UciManagerProcess, MaxSearchDurationStopsSearchAndEmitsTimeout) {
	auto workdir = makeTempDir("fake_engine_timeout");
	std::ofstream(workdir / "fake_engine_marker.txt") << "x\n";

	scidweb::UciLifecycleOptions opts;
	opts.orphanSearchGrace = std::chrono::seconds(10);
	opts.idleProcessTimeout = std::chrono::seconds(10);
	opts.maxSearchDuration = std::chrono::milliseconds(150);
	opts.reaperInterval = std::chrono::milliseconds(25);

	scidweb::UciManager uci({makeFakeEngineSpec(workdir)}, opts);
	const std::string fen =
	    "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1";

	auto lease = uci.openStream("s-timeout");
	std::string error;
	uint64_t gen1 = 0;
	ASSERT_TRUE(uci.startAnalysis("s-timeout", "fake", fen, 1, 1, 16, error, &gen1))
	    << error;
	EXPECT_GT(gen1, 0u);

	bool sawTimeout = false;
	for (int i = 0; i < 40; ++i) {
		scidweb::SseEvent ev;
		if (!uci.waitEvent(*lease, ev, 100)) break;
		if (ev.event == "engine_timeout") {
			auto j = nlohmann::json::parse(ev.data);
			EXPECT_EQ(j["engineId"], "fake");
			EXPECT_EQ(j["reason"], "max_search_duration");
			EXPECT_EQ(j["searchGen"].get<uint64_t>(), gen1);
			sawTimeout = true;
			break;
		}
	}
	EXPECT_TRUE(sawTimeout);
	EXPECT_FALSE(uci.isSearching("s-timeout"));

	// Reconnecting after a search stopped reports searching=false.
	auto stateLease = uci.openStream("s-timeout");
	ASSERT_NE(stateLease, nullptr);
	EXPECT_FALSE(stateLease->initialStateJson()["searching"].get<bool>());
	stateLease->release();

	// Starting a successor search assigns a strictly newer searchGen and
	// purges any stale queued timeout from the earlier search.
	uint64_t gen2 = 0;
	ASSERT_TRUE(uci.startAnalysis("s-timeout", "fake", fen, 1, 1, 16, error, &gen2))
	    << error;
	EXPECT_GT(gen2, gen1);

	lease->release();
	uci.shutdown();
	std::error_code cleanupEc;
	fs::remove_all(workdir, cleanupEc);
}

TEST(UciManagerProcess, HttpSseDisconnectReapsEngineSession) {
	auto workdir = makeTempDir("fake_engine_http_sse");
	std::ofstream(workdir / "fake_engine_marker.txt") << "x\n";

	scidweb::ServerConfig cfg;
	cfg.host = "127.0.0.1";
	cfg.authToken = "sse-test-token";

	scidweb::BaseManager bases(cfg);
	scidweb::BookManager books(cfg.bookDirs);

	scidweb::UciLifecycleOptions opts;
	opts.orphanSearchGrace = std::chrono::milliseconds(100);
	opts.idleProcessTimeout = std::chrono::milliseconds(200);
	opts.maxSearchDuration = std::chrono::milliseconds(0);
	opts.reaperInterval = std::chrono::milliseconds(25);
	scidweb::UciManager uci({makeFakeEngineSpec(workdir)}, opts);
	scidweb::SecurityGuard security(cfg);

	httplib::Server server;
	server.new_task_queue = [] { return new httplib::ThreadPool(4); };
	scidweb::registerRoutes(server, bases, books, uci, &security);
	int port = server.bind_to_any_port("127.0.0.1");
	ASSERT_GT(port, 0);
	std::thread serverThread([&]() { server.listen_after_bind(); });
	std::atomic<bool> sawState{false};
	std::atomic<bool> sawInfo{false};
	std::thread sseClient;
	struct Cleanup {
		httplib::Server& srv;
		std::thread& th;
		std::thread& clientTh;
		scidweb::UciManager& uci;
		fs::path dir;
		~Cleanup() {
			uci.shutdown();
			srv.stop();
			if (clientTh.joinable()) clientTh.join();
			if (th.joinable()) th.join();
			std::error_code ec;
			fs::remove_all(dir, ec);
		}
	} cleanup{server, serverThread, sseClient, uci, workdir};
	server.wait_until_ready();

	sseClient = std::thread([&]() {
		httplib::Client cli("127.0.0.1", port);
		cli.set_read_timeout(5, 0);
		std::string acc;
		cli.Get(
		    "/api/v1/engine/stream?sessionId=http-s1&token=" + cfg.authToken,
		    [&](const char* data, size_t len) {
			    acc.append(data, len);
			    if (acc.find("event: engine_state") != std::string::npos) {
				    sawState.store(true, std::memory_order_release);
			    }
			    if (acc.find("event: info") != std::string::npos) {
				    sawInfo.store(true, std::memory_order_release);
				    return false; // abort stream to simulate closed browser tab
			    }
			    return true;
		    });
	});

	// Wait briefly for SSE stream to register, then start analysis.
	ASSERT_TRUE(waitUntil([&]() { return uci.sessionCount() == 1u; },
	                      std::chrono::milliseconds(2000)));

	httplib::Client apiCli("127.0.0.1", port);
	const std::string sameOrigin = "http://127.0.0.1:" + std::to_string(port);
	auto startRes = apiCli.Post(
	    "/api/v1/engine/analyze",
	    {{"Origin", sameOrigin}, {"X-Scid-Token", cfg.authToken}},
	    R"({"sessionId":"http-s1","engineId":"fake","fen":"rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1","multipv":1})",
	    "application/json");
	ASSERT_TRUE(startRes);
	EXPECT_EQ(startRes->status, 200);
	auto startJson = nlohmann::json::parse(startRes->body);
	EXPECT_GT(startJson["searchGen"].get<uint64_t>(), 0u);

	if (sseClient.joinable()) sseClient.join();
	EXPECT_TRUE(sawState.load(std::memory_order_acquire));
	EXPECT_TRUE(sawInfo.load(std::memory_order_acquire));

	// After the SSE client disconnects, the server must stop and evict the engine.
	EXPECT_TRUE(waitUntil(
	    [&]() {
		    return !uci.isSearching("http-s1") &&
		           !uci.hasRunningProcess("http-s1") &&
		           uci.sessionCount() == 0u;
	    },
	    std::chrono::milliseconds(3000)));
}

TEST(UciManagerProcess, ReapsExitedEngineProcessPromptly) {
	// Passing unexpected args makes fake_uci_engine exit immediately (exit 2),
	// exercising unexpected child exit / zombie reaping across platforms.
	scidweb::EngineSpec spec;
	spec.id = "exits-fast";
	spec.name = "Exits Fast";
	spec.command = SCID_FAKE_UCI_ENGINE;
	spec.args = {"unexpected-arg"};

	scidweb::UciLifecycleOptions opts;
	opts.orphanSearchGrace = std::chrono::seconds(30);
	opts.idleProcessTimeout = std::chrono::seconds(30);
	opts.reaperInterval = std::chrono::seconds(5);
	scidweb::UciManager uci({spec}, opts);

	const std::string fen =
	    "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1";
	std::string error;
	const bool started =
	    uci.startAnalysis("s-dead", "exits-fast", fen, 1, 1, 16, error);
	if (!started) {
		EXPECT_FALSE(error.empty());
	}

	// Even with long idle/reaper timers (5s interval, 30s grace), reader EOF
	// wakes the reaper (and retries promptly if lifecycleMu was busy) so
	// waitpid() runs and the dead disconnected session is evicted immediately.
	EXPECT_TRUE(waitUntil(
	    [&]() {
		    return !uci.hasRunningProcess("s-dead") && uci.sessionCount() == 0u;
	    },
	    std::chrono::milliseconds(2000)));

	uci.shutdown();
}

TEST(UciManagerProcess, OneShotEvalReturnsScoreAndBestmoveViaHttp) {
	namespace fs = std::filesystem;
	const fs::path workdir =
	    fs::temp_directory_path() / "scid_web_eval_engine_test";
	fs::create_directories(workdir);
	struct DirGuard {
		const fs::path& dir;
		~DirGuard() {
			std::error_code ec;
			fs::remove_all(dir, ec);
		}
	} dirCleanup{workdir};
	{
		std::ofstream marker(workdir / "fake_engine_marker.txt");
		marker << "ok\n";
	}

	scidweb::EngineSpec spec;
	spec.id = "fake";
	spec.name = "Fake";
	spec.command = SCID_FAKE_UCI_ENGINE;
	spec.args = {
	    "plain",
	    "with space",
	    "with \"quotes\"",
	    "trailing backslash\\",
	    "",
	};
	spec.workdir = workdir.string();

	scidweb::ServerConfig cfg;
	cfg.authToken = "eval-token";
	scidweb::SecurityGuard guard(cfg);
	scidweb::BaseManager bases(cfg);
	scidweb::BookManager books({});
	scidweb::UciManager uci({spec});

	httplib::Server srv;
	scidweb::registerRoutes(srv, bases, books, uci, &guard);
	const int port = srv.bind_to_any_port("127.0.0.1");
	ASSERT_GT(port, 0);
	std::thread serverThread([&]() { srv.listen_after_bind(); });
	struct Guard {
		httplib::Server& srv;
		std::thread& thread;
		scidweb::UciManager& uci;
		const fs::path& workdir;
		~Guard() {
			uci.shutdown();
			srv.stop();
			if (thread.joinable()) thread.join();
			std::error_code ec;
			fs::remove_all(workdir, ec);
		}
	} cleanup{srv, serverThread, uci, workdir};
	srv.wait_until_ready();

	// Start live analyses on both "eval-s1" and "eval:eval-s1" / "eval-s1::oneshot"
	// to prove the oneshot namespace is disjoint from caller session IDs.
	std::string startErr;
	const std::string liveFen =
	    "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1";
	ASSERT_TRUE(
	    uci.startAnalysis("eval-s1", "fake", liveFen, 1, 1, 16, startErr))
	    << startErr;
	ASSERT_TRUE(uci.startAnalysis("eval-s1::oneshot", "fake", liveFen, 1, 1,
	                              16, startErr))
	    << startErr;
	ASSERT_TRUE(
	    uci.startAnalysis("eval:eval-s1", "fake", liveFen, 1, 1, 16, startErr))
	    << startErr;
	ASSERT_TRUE(uci.isSearching("eval-s1"));
	ASSERT_TRUE(uci.isSearching("eval-s1::oneshot"));
	ASSERT_TRUE(uci.isSearching("eval:eval-s1"));

	httplib::Client cli("127.0.0.1", port);
	const std::string sameOrigin = "http://127.0.0.1:" + std::to_string(port);
	const std::string fen =
	    "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1";
	auto res = cli.Post(
	    "/api/v1/engine/eval",
	    {{"Origin", sameOrigin}, {"X-Scid-Token", cfg.authToken}},
	    nlohmann::json({
	        {"sessionId", "eval-s1"},
	        {"engineId", "fake"},
	        {"fen", fen},
	        {"movetimeMs", 500},
	    }).dump(),
	    "application/json");
	ASSERT_TRUE(res);
	EXPECT_EQ(res->status, 200);
	auto body = nlohmann::json::parse(res->body);
	EXPECT_TRUE(body["ok"].get<bool>());
	EXPECT_EQ(body["scoreCp"].get<int>(), -31); // Black +31 => White -31
	EXPECT_EQ(body["bestMoveUci"].get<std::string>(), "c7c5");
	ASSERT_FALSE(body["pvSan"].empty());
	EXPECT_EQ(body["pvSan"][0].get<std::string>(), "c5");
	// The engine's last line was a bound; the exact score before it is kept.
	EXPECT_EQ(body["depth"].get<int>(), 10);
	EXPECT_FALSE(body.contains("bound"));

	// Disjoint oneshot namespace must leave all live sessions running.
	EXPECT_TRUE(uci.isSearching("eval-s1"));
	EXPECT_TRUE(uci.isSearching("eval-s1::oneshot"));
	EXPECT_TRUE(uci.isSearching("eval:eval-s1"));

	// Reject FEN strings containing line breaks (UCI command injection guard).
	auto badFenRes = cli.Post(
	    "/api/v1/engine/eval",
	    {{"Origin", sameOrigin}, {"X-Scid-Token", cfg.authToken}},
	    nlohmann::json({
	        {"sessionId", "eval-s1"},
	        {"engineId", "fake"},
	        {"fen", fen + "\nsetoption name Threads value 64"},
	        {"movetimeMs", 500},
	    }).dump(),
	    "application/json");
	ASSERT_TRUE(badFenRes);
	EXPECT_EQ(badFenRes->status, 400);

	std::string badStartErr;
	EXPECT_FALSE(uci.startAnalysis(
	    "eval-s1", "fake", fen + "\nsetoption name Threads value 64", 1, 1, 16,
	    badStartErr));

	uci.stopAnalysis("eval-s1");
	uci.stopAnalysis("eval-s1::oneshot");
	uci.stopAnalysis("eval:eval-s1");
}

TEST(UciManagerProcess, OneShotEvalWaitsForSlowEngineStartup) {
	namespace fs = std::filesystem;
	const fs::path workdir =
	    fs::temp_directory_path() / "scid_web_slow_engine_test";
	fs::create_directories(workdir);
	{
		std::ofstream marker(workdir / "fake_engine_marker.txt");
		marker << "slow\n";
	}

	scidweb::EngineSpec spec;
	spec.id = "fake";
	spec.name = "Fake";
	spec.command = SCID_FAKE_UCI_ENGINE;
	spec.args = {"plain", "with space", "with \"quotes\"",
	             "trailing backslash\\", ""};
	spec.workdir = workdir.string();
	scidweb::UciManager uci({spec});

	scidweb::UciInfoLine info;
	std::string best, err;
	EXPECT_TRUE(uci.evaluatePosition(
	    "slow", "fake",
	    "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1", 100, 0, 1,
	    16, info, best, err))
	    << err;
	EXPECT_EQ(best, "c7c5");

	uci.shutdown();
	std::error_code ec;
	fs::remove_all(workdir, ec);
}
#endif
