/*
 * Copyright (C) 2026 Tommaso Bergamasco
 * SPDX-License-Identifier: GPL-2.0-or-later
 *
 * 2CBH layout derived from oschess-cb-bridge v1.0.3 (MIT), commit bffebfc4.
 * See docs/third-party-notices.md.
 *
 * This file is part of scidCommunity.
 *
 * scidCommunity is free software: you can redistribute it and/or modify it
 * under the terms of the GNU General Public License as published by the Free
 * Software Foundation, either version 2 of the License, or (at your option)
 * any later version.
 */

/** @file
 * Writes Scid games into a new ChessBase 2CBH database (ChessBase 17 and
 * later): `.2cbh` header records, `.2cbg` moves, `.2cba` annotations, the
 * `.2lid` names and the `.2lcd`/`.2lgd` indexes, which ChessBase does not
 * rebuild on its own (see cb2_index.h).
 *
 * Written, as the reader in codec_cb2.cpp reads them back:
 *  - players, annotator, event, site, event date, date, round and
 *    sub-round, result, Elo ratings, the basic ECO code;
 *  - moves and variations, from the standard position or a set-up one;
 *  - comments after a move and before a variation's first move, in
 *    UTF-8 for any language;
 *  - NAGs in ChessBase's three slots: the move (1-9, 22, 23), the
 *    prefix (140-145) and the evaluation (the others);
 *  - `[%csl]`/`[%cal]` in green, yellow and red as coloured squares and
 *    arrows, `[%mdl]` as medals, `[%evp]` before the first move as the
 *    evaluation profile (without its depths); other `[%...]` commands
 *    stay in the text.
 * Lost, and counted in Writer::Losses: other tags, a NAG whose slot is
 * taken, squares and arrows of other colours. A Chess960 game is written
 * when it starts from one of the 960 numbered positions (as the rules
 * give them: move 1, all castling rights); one from any other position is
 * skipped. Its castling words are four per start position, as in a
 * ChessBase file of 1,114 Chess960 games. A start with the king on e1 and
 * the rooks on a1 and h1 looks like ordinary chess to Scid, so such a game
 * is written as Chess960 only when its Variant tag says so.
 *
 * Bytes of a header record that the reader does not use are 0, which
 * ChessBase 26 accepts; the game list then shows no flags for
 * variations or comments until the database is repaired.
 */

#pragma once

#include "common.h"
#include <cstdint>
#include <fstream>
#include <map>
#include <string>
#include <string_view>
#include <vector>

class Game;

namespace cb2 {

class Writer {
public:
	/// What could not be written, over all the games added.
	struct Losses {
		uint64_t tags = 0;    ///< Tags other than the ones written.
		uint64_t nags = 0;    ///< NAGs whose slot was taken or out of range.
		uint64_t colours = 0; ///< Squares and arrows of other colours.
		uint64_t chess960 = 0; ///< Chess960 games from other starts, skipped.
	};

	Writer() = default;
	Writer(const Writer&) = delete;
	Writer& operator=(const Writer&) = delete;
	~Writer() { abort(); }

	/// Creates the database whose `.2cbh` file is @p path (UTF-8). Refuses,
	/// with ERROR_Exists, when any of its files is already there.
	errorT open(std::string_view path, std::string& why);

	/**
	 * Writes @p game.
	 * @returns nullptr when written, else why the game was skipped.
	 */
	const char* add(const Game& game);

	/// Writes the headers, names and indexes and closes the files. On
	/// failure the files are removed.
	errorT close(std::string& why);

	/// Closes and removes the files of a database not closed yet.
	void abort();

	/// True once a write to the database files has failed; close() reports it.
	bool failed() const { return !moves_.file || !annotations_.file; }

	uint32_t count() const { return nGames_; }
	const Losses& losses() const { return losses_; }

private:
	struct Output {
		std::ofstream file;
		uint64_t size = 0;
	};
	std::string base_; ///< The path without its extension.
	bool open_ = false;
	Output moves_, annotations_;
	std::vector<unsigned char> headers_;
	uint32_t nGames_ = 0;
	Losses losses_;

	/// The `.2lid` cells by type, and their ids by content.
	std::vector<std::string> cells_[6];
	std::map<std::string, int64_t> ids_[6];

	int64_t entity(int type, std::string cell);
	int64_t player(std::string_view name);
	static errorT append(Output& out, const std::string& bytes);
	std::string path(const char* ext) const { return base_ + ext; }
};

} // namespace cb2
