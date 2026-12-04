/*
 * Copyright (C) 2026 Tommaso Bergamasco
 * SPDX-License-Identifier: GPL-2.0-or-later
 *
 * The .2lcd and .2lgd layouts are not from oschess-cb-bridge (v1.0.3 has no
 * code for them): they were decoded here from ChessBase 26's own integrity
 * repairs. See docs/third-party-notices.md.
 *
 * This file is part of scidCommunity.
 *
 * scidCommunity is free software: you can redistribute it and/or modify it
 * under the terms of the GNU General Public License as published by the Free
 * Software Foundation, either version 2 of the License, or (at your option)
 * any later version.
 */

/** @file
 * The name index (`.2lcd`) and game index (`.2lgd`) of a 2CBH database,
 * built from its `.2cbh` and `.2lid` the way a ChessBase 26 integrity repair
 * builds them, byte for byte. ChessBase opens a database without them but
 * shows no Players tab and finds no player until a repair, so the writer
 * builds them itself. No I/O: the caller passes the file contents.
 *
 * `.2lcd` (big-endian unless said otherwise):
 *  - page 0: i32 1, i32 number of pages, i32 page size 4096;
 *  - page 1: one 128-byte record per list (players, tournaments, sources,
 *    annotators, teams, game titles, then three lists left empty): u16 flag
 *    (1 = the list has a page table), u32 page, i64 root id, i64 count,
 *    4 constant bytes, u16 name length, name;
 *  - data pages, stored byte-reversed: id N in slot N % 102 of the list's
 *    logical page N / 102, at 0xfd8 - 40 * slot: i32 X, u16 0, i16 balance,
 *    8-byte key, i64 parent, right, left (ids, -1 = none).
 * Each list is an AVL tree (balance = height(right) - height(left)) built
 * by inserting ids in order of first use, scanning the games in order. X is
 * -1 for a node never rewritten after its insertion, else the slot. Names
 * compare by an 8-byte key when both keys are set and differ, else by the
 * Windows word sort ignoring case (see nameSortKey()), then date and id.
 *
 * `.2lgd` (little-endian): u32 0x100, u32 chunk rows, u32 0, then 512-byte
 * rows. Row E holds, per column (players, tournaments, sources, annotators,
 * teams, game titles), entity E's first and last game and game count; a
 * list of 3 or more games with a gap goes into chained 30-game chunks, kept
 * in the second half of the rows.
 */

#pragma once

#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <vector>

namespace cb2 {

/// The Windows sort weights of one code point (see cb2_collation_table.h).
struct CollationWeights {
	uint32_t cp;
	uint8_t n; ///< Number of primary weights.
	uint16_t primary[3];
	uint8_t diacritic[3];
	uint8_t caseWeight[3];
	uint16_t special; ///< Hyphen and apostrophe: no primary weight.
};

/// The key whose byte order is the order of CompareStringEx(it-IT,
/// NORM_IGNORECASE) on @p utf8 (word sort: hyphen and apostrophe count only
/// when all else is equal), for Latin, Greek and Cyrillic text.
/// shortcut: other scripts sort after these, by code point; extend the
/// table in scripts/cb2_collation_table.py if a database needs them.
std::string nameSortKey(std::string_view utf8);

/// The `.2lcd` and `.2lgd` files for a database.
struct Indexes {
	std::vector<unsigned char> lcd;
	std::vector<unsigned char> lgd;
};

/// Builds the indexes of the database whose `.2cbh` and `.2lid` files hold
/// @p cbh and @p lid. Returns nullptr on success, else what is wrong.
/// shortcut: every game number is held in memory (4 bytes per name a game
/// refers to); stream the chunks if databases of tens of millions of games
/// are exported.
const char* buildIndexes(std::span<const unsigned char> cbh,
                         std::span<const unsigned char> lid, Indexes& out);

} // namespace cb2
