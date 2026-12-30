// Copyright (C) 2026 Hugh Whelan
// SPDX-License-Identifier: GPL-2.0-or-later

/** @file
 * Find the games annotated in words. Shared by "sc_base tagvalues", which counts
 * them, and "sc_filter search ... tags", which finds them: the two must agree.
 */

#pragma once

#include "pgn_encode.h"
#include "scidbase.h"
#include <cctype>
#include <string>

/// Tells written comments from what programs and testers put in one: clock
/// times, evaluations, moves, hash sizes, book names.
/// @returns true if the comment has at least MIN_WORDS words, ignoring the
/// [%...] commands and the comment editor's markup.
inline bool isWrittenComment(const char* comment) {
	constexpr int MIN_WORDS = 5;
	constexpr int MIN_LETTERS = 3; // Shorter ones are mostly moves and units

	const std::string text = pgn::strip_comment_markup(comment);
	int words = 0;
	int letters = 0;
	auto endWord = [&] {
		if (letters >= MIN_LETTERS)
			++words;
		letters = 0;
	};
	for (size_t i = 0; i < text.size(); ++i) {
		const auto ch = static_cast<unsigned char>(text[i]);
		if (ch == '[' && i + 1 < text.size() && text[i + 1] == '%') {
			endWord();
			i = text.find(']', i);
			if (i == std::string::npos)
				break;
		} else if (ch >= 0xE3 && ch <= 0xED) {
			// Chinese, Japanese and Korean: words are not separated by
			// spaces, or are only a few characters long.
			endWord();
			++words;
		} else if (ch >= 0xC0 || (ch < 0x80 && std::isalpha(ch))) {
			++letters;
		} else if (ch < 0x80) { // Not a UTF-8 continuation byte
			endWord();
		}
	}
	endWord();
	return words >= MIN_WORDS;
}

/// @returns true if at least one comment of the game, also in a variation, is a
/// written one (see isWrittenComment()).
inline bool hasWrittenComment(scidBaseT const& dbase, IndexEntry const& ie) {
	if (ie.GetCommentCount() == 0)
		return false;

	Game game;
	if (dbase.getGame(ie, game) != OK)
		return false;

	game.MoveToStart();
	do {
		const char* comment = game.GetMoveComment();
		if (comment && *comment && isWrittenComment(comment))
			return true;
	} while (game.MoveForwardInPGN() == OK);
	return false;
}
