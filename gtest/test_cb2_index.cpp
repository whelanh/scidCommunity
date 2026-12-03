/*
 * Copyright (C) 2026 Tommaso Bergamasco
 * SPDX-License-Identifier: GPL-2.0-or-later
 *
 * This file is part of scidCommunity.
 */

#include "cb2_collation_pairs.h"
#include "cb2_index.h"
#include <cstring>
#include <gtest/gtest.h>
#include <string>
#include <vector>

namespace {

using Buf = std::vector<unsigned char>;

const char* str(const char8_t* s) { return reinterpret_cast<const char*>(s); }

int sign(int v) { return (v > 0) - (v < 0); }

void put(Buf& b, size_t at, uint64_t v, int bytes, bool bigEndian) {
	if (b.size() < at + bytes)
		b.resize(at + bytes, 0);
	for (int i = 0; i < bytes; ++i, v >>= 8)
		b[bigEndian ? at + bytes - 1 - i : at + i] = static_cast<unsigned char>(v);
}

void putString(Buf& b, std::string_view s) {
	put(b, b.size(), s.size(), 4, false);
	b.insert(b.end(), s.begin(), s.end());
}

/// The generator of the reference databases: it must stay identical to
/// make() in the notes script cb2_index_fixture.py, which computed the
/// expected hashes with the Python reference builder (itself byte-identical
/// to ChessBase 26 integrity repairs on 8 real databases).
struct Rng {
	uint64_t x;
	int64_t operator()(int64_t n) {
		x = x * 6364136223846793005ull + 1442695040888963407ull;
		return int64_t((x >> 33) % uint64_t(n));
	}
};

const char* const kLast[] = {
    // UTF-8 bytes: Mueller with u-umlaut, Strasse with sharp s, Karpov in
    // Cyrillic, Papadopoulos in Greek, a CJK name, O-slash, A-acute, and
    // Nemeth with a combining acute accent
    "M\xc3\xbc" "ller", "Mueller", "Muller", "Stra\xc3\x9f" "e", "Strasse",
    "O'Neil", "ONeil", "van der Berg", "Anne-Marie",
    "\xd0\x9a\xd0\xb0\xd1\x80\xd0\xbf\xd0\xbe\xd0\xb2",
    "\xce\xa0\xce\xb1\xcf\x80\xce\xb1\xce\xb4\xcf\x8c\xcf\x80\xce\xbf\xcf\x85"
    "\xce\xbb\xce\xbf\xcf\x82",
    "\xe4\xb8\x81", "Smith", "smith", "\xc3\x98st", "", "Zz", "\xc3\x81" "b",
    "a_b", "Ne\xcc\x81meth"};
const char* const kFirst[] = {"Hans", "", "J.", "Anna", "jose", "\xc3\x89lodie"};
const char* const kTitles[] = {"Open", "open", "Ch-ITA", "", "\xc3\x96lympiade",
                               "Torneo 2"};

void makeDatabase(uint64_t seed, int64_t players, int games, Buf& cbh, Buf& lid) {
	Rng rnd{seed};
	const int64_t sizes[] = {96, 128, 96, 32, 64, 32};
	const int64_t tour = 12, src = 3, teams = 4;
	const int64_t counts[] = {players, tour, src, 0, teams, 1};
	std::vector<Buf> ents[6];
	for (int64_t i = 0; i < players; ++i) {
		std::string last = kLast[i % std::size(kLast)];
		if (i >= int64_t(std::size(kLast)))
			last += " " + std::to_string(i / std::size(kLast));
		Buf e;
		putString(e, last);
		putString(e, kFirst[i % std::size(kFirst)]);
		ents[0].push_back(e);
	}
	for (int64_t i = 0; i < tour; ++i) {
		Buf e;
		putString(e, kTitles[i % std::size(kTitles)]);
		putString(e, i % 2 ? "Roma" : "");
		put(e, e.size(), uint32_t((1990 + i % 7) << 9 | (i % 12 + 1) << 5 | (i % 28 + 1)), 4, false);
		ents[1].push_back(e);
	}
	for (int64_t i = 0; i < src; ++i) {
		Buf e;
		putString(e, "Source " + std::to_string(i));
		putString(e, "Pub");
		ents[2].push_back(e);
	}
	for (const char* t : {"Team A", "team-b", "", "Squadra"}) {
		Buf e;
		putString(e, t);
		ents[4].push_back(e);
	}
	ents[5].push_back({});
	const int nt = 6, hs = 8 + 20 * nt;
	lid.clear();
	put(lid, 0, hs, 4, true);
	put(lid, 4, nt, 4, true);
	for (int t = 0; t < nt; ++t) {
		put(lid, 8 + 20 * t, sizes[t], 4, true);
		put(lid, 12 + 20 * t, counts[t], 8, true);
		put(lid, 20 + 20 * t, 0, 8, true);
	}
	for (int64_t i = 0; i < players; ++i) { // players are the most numerous
		for (int t = 0; t < nt; ++t) {
			const size_t at = lid.size();
			lid.resize(at + sizes[t], 0);
			if (i < int64_t(ents[t].size())) {
				const auto& e = ents[t][i];
				put(lid, at, e.size(), 4, false);
				std::copy(e.begin(), e.end(), lid.begin() + at + 4);
			}
		}
	}
	const int rs = 208;
	cbh.assign(rs, 0);
	put(cbh, 0x0a, rs, 2, false);
	for (int g = 1; g <= games; ++g) {
		Buf r(rs, 0);
		r[0] = g % 37 == 0 ? 0x80 : 0;
		r[2] = g % 41 == 0 ? 2 : 1;
		const int64_t w = g % 3 == 0 ? 0 : rnd(players);
		const int64_t b = g % 23 == 0 ? w : rnd(players);
		const int64_t ann = g % 5 == 0 ? rnd(players) : -1;
		const int64_t source = g % 4 ? rnd(src) : -1;
		int64_t tw = -1, tb = -1;
		if (g % 7 == 0) {
			tw = rnd(teams);
			tb = rnd(teams);
		}
		const int64_t t = rnd(tour);
		const int64_t refs[] = {w, b, t, ann, source, tw, tb, 0};
		for (int k = 0; k < 8; ++k)
			put(r, 0x18 + 8 * k, uint64_t(refs[k]), 8, false);
		cbh.insert(cbh.end(), r.begin(), r.end());
	}
}

uint64_t fnv(const Buf& b) {
	uint64_t v = 0xcbf29ce484222325ull;
	for (auto c : b)
		v = (v ^ c) * 0x100000001b3ull;
	return v;
}

} // namespace

TEST(Test_CB2Index, names_sort_as_windows_word_sort_ignoring_case) {
	// pairs frozen from CompareStringEx by scripts/cb2_collation_table.py
	for (const auto& p : kCollationPairs) {
		const auto a = cb2::nameSortKey(str(p.a));
		const auto b = cb2::nameSortKey(str(p.b));
		EXPECT_EQ(sign(a.compare(b)), p.sign) << str(p.a) << " vs " << str(p.b);
	}
}

TEST(Test_CB2Index, hyphen_and_apostrophe_count_last) {
	using cb2::nameSortKey;
	EXPECT_LT(nameSortKey("coop"), nameSortKey("co-op"));
	EXPECT_LT(nameSortKey("co-op"), nameSortKey("coopa"));
	EXPECT_LT(nameSortKey("ONeil"), nameSortKey("O'Neil"));
	EXPECT_EQ(nameSortKey("Stra\xc3\x9f" "e"), nameSortKey("Strasse"));
	EXPECT_EQ(nameSortKey("MULLER"), nameSortKey("muller"));
}

TEST(Test_CB2Index, indexes_match_the_reference_builder) {
	struct Expected {
		uint64_t seed;
		int64_t players;
		int games;
		size_t lcdSize;
		uint64_t lcdHash;
		size_t lgdSize;
		uint64_t lgdHash;
	};
	// 130 and 250 players need page tables; player 0 plays a third of the
	// games, so its list is chained in many 30-game chunks
	const Expected cases[] = {
	    {1, 30, 60, 45056, 0xc1d5c3eb116a669dull, 19980, 0xc97af7a4125eaba0ull},
	    {2, 130, 400, 61440, 0x53ed89b50d9c3b29ull, 86028, 0xd07898d7531e3e6eull},
	    {3, 250, 1500, 69632, 0x7afb7942e09920efull, 224268, 0x8d82e4cf0b87fc81ull},
	};
	for (const auto& c : cases) {
		Buf cbh, lid;
		makeDatabase(c.seed, c.players, c.games, cbh, lid);
		cb2::Indexes out;
		ASSERT_EQ(cb2::buildIndexes(cbh, lid, out), nullptr);
		EXPECT_EQ(out.lcd.size(), c.lcdSize) << "seed " << c.seed;
		EXPECT_EQ(fnv(out.lcd), c.lcdHash) << "seed " << c.seed;
		EXPECT_EQ(out.lgd.size(), c.lgdSize) << "seed " << c.seed;
		EXPECT_EQ(fnv(out.lgd), c.lgdHash) << "seed " << c.seed;
	}
}

TEST(Test_CB2Index, a_2lid_ending_after_its_last_name_is_read_whole) {
	// ChessBase does not pad the last container to its full size
	Buf cbh, lid;
	makeDatabase(2, 130, 400, cbh, lid);
	cb2::Indexes padded, trimmed;
	ASSERT_EQ(cb2::buildIndexes(cbh, lid, padded), nullptr);
	while (lid.back() == 0)
		lid.pop_back();
	ASSERT_EQ(cb2::buildIndexes(cbh, lid, trimmed), nullptr);
	EXPECT_EQ(padded.lcd, trimmed.lcd);
	EXPECT_EQ(padded.lgd, trimmed.lgd);
}

TEST(Test_CB2Index, damaged_input_is_refused) {
	Buf cbh, lid;
	makeDatabase(1, 30, 60, cbh, lid);
	cb2::Indexes out;
	EXPECT_NE(cb2::buildIndexes(cbh, Buf(lid.begin(), lid.begin() + 7), out), nullptr);
	EXPECT_NE(cb2::buildIndexes(Buf(cbh.begin(), cbh.begin() + 8), lid, out), nullptr);
	auto bad = cbh;
	put(bad, 208 + 0x18, 30, 8, false); // white: player 30 of 30
	EXPECT_NE(cb2::buildIndexes(bad, lid, out), nullptr);
	bad = cbh;
	put(bad, 0x0a, 0x40, 2, false); // records too short for the name fields
	EXPECT_NE(cb2::buildIndexes(bad, lid, out), nullptr);
}
