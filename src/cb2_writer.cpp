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

#include "cb2_writer.h"
#include "cb2_annotations.h"
#include "cb2_format.h"
#include "cb2_index.h"
#include "cb2_moves.h"
#include "date.h"
#include "game.h"
#include "misc.h"
#include <array>
#include <cctype>
#include <chrono>
#include <cstdlib>
#include <filesystem>
#include <thread>

namespace cb2 {

namespace {

constexpr size_t kRecordSize = 192;
constexpr uint32_t kNone = 0xffffffff;
/// Deepest nesting of variations written, as the reader accepts.
constexpr int kMaxDepth = 1024;

/// `.2lid` entity types and their container sizes, as ChessBase 26 writes
/// them: players, tournaments, sources, (unused), teams, game titles.
enum { PLAYER = 0, TOURNAMENT = 1, SOURCE = 2, TITLE = 5 };
constexpr int32_t kCellSize[6] = {1024, 1120, 220, 1024, 314, 532};

void put(std::string& s, uint64_t v, int bytes) {
	for (int i = 0; i < bytes; ++i, v >>= 8)
		s += char(v & 0xff);
}
void putBe(std::string& s, uint64_t v, int bytes) {
	for (int i = bytes - 1; i >= 0; --i)
		s += char((v >> (8 * i)) & 0xff);
}
void putAt(std::vector<unsigned char>& b, size_t at, uint64_t v, int bytes) {
	for (int i = 0; i < bytes; ++i, v >>= 8)
		b[at + i] = static_cast<unsigned char>(v);
}

/// A length-prefixed string of an entity, cut to @p max bytes at a
/// character boundary.
std::string counted(std::string_view s, size_t max) {
	if (s.size() > max) {
		// Cut at @p max, backing up to the lead byte only when the cut
		// falls inside a character (the first byte left out is a
		// continuation byte).
		size_t cut = max;
		while (cut > 0 && (static_cast<unsigned char>(s[cut]) & 0xC0) == 0x80)
			--cut;
		s = s.substr(0, cut);
	}
	std::string res;
	put(res, s.size(), 4);
	res += s;
	return res;
}

std::string trim(std::string_view s) {
	auto space = [](char c) {
		return c == ' ' || c == '\t' || c == '\r' || c == '\n';
	};
	while (!s.empty() && space(s.front()))
		s.remove_prefix(1);
	while (!s.empty() && space(s.back()))
		s.remove_suffix(1);
	return std::string(s);
}

/// A Scid date as ChessBase packs it: year << 9 | month << 5 | day.
uint32_t cbDate(dateT d) {
	return date_GetYear(d) << 9 | date_GetMonth(d) << 5 | date_GetDay(d);
}

std::string frame(uint16_t tag, const std::string& content) {
	static const char magic[] = "\x88\x77\x66\x55\x44\x33\x22\x11";
	std::string f(magic, 8);
	put(f, content.size(), 4);
	put(f, 0, 4); // no spare area
	const auto* p = reinterpret_cast<const unsigned char*>(content.data());
	putBe(f, frameChecksum(Bytes(p, content.size())), 8);
	put(f, tag, 2);
	f += content;
	put(f, content.size() + 34, 8);
	return f;
}

/// What a comment holds, with `[%csl]`, `[%cal]` and `[%mdl]` taken out.
struct Notes {
	std::string text;
	std::vector<std::array<uint8_t, 2>> squares; ///< colour, square byte
	std::vector<std::array<uint8_t, 3>> arrows;  ///< colour, from, to
	std::vector<uint32_t> medals;
	std::vector<int> profile; ///< `[%evp]`, game comment only
};

/// A square as an annotation stores it: numbered from 1, file by file.
int squareByte(std::string_view s) {
	if (s.size() != 2 || s[0] < 'a' || s[0] > 'h' || s[1] < '1' || s[1] > '8')
		return -1;
	return (s[0] - 'a') * 8 + (s[1] - '1') + 1;
}

int colourOf(char c) {
	switch (c) {
	case 'G':
		return 2;
	case 'Y':
		return 3;
	case 'R':
		return 4;
	}
	return -1;
}

/// The values of `[%evp 0,n-1,v1,...,vn]` as the reader writes it, else
/// none.
std::vector<int> evaluationValues(const std::string& args) {
	std::vector<int> v;
	const char* p = args.c_str();
	for (;;) {
		char* end;
		const long x = std::strtol(p, &end, 10);
		if (end == p || x < -32768 || x > 32767)
			return {};
		v.push_back(int(x));
		if (*end == 0)
			break;
		if (*end != ',')
			return {};
		p = end + 1;
	}
	if (v.size() < 3 || v[0] != 0 || v[1] != int(v.size()) - 3)
		return {};
	return std::vector<int>(v.begin() + 2, v.end());
}

/// @p game: the comment before the first move, the only one that holds an
/// evaluation profile.
Notes parseComment(std::string_view c, uint64_t& lostColours, bool game = false) {
	Notes n;
	std::string text;
	size_t i = 0;
	while (i < c.size()) {
		const auto p = c.find("[%", i);
		const auto q = p == c.npos ? c.npos : c.find(']', p);
		if (q == c.npos) {
			text += c.substr(i);
			break;
		}
		const auto body = c.substr(p + 2, q - p - 2);
		const auto cmd = body.substr(0, body.find(' '));
		const auto profile = game && cmd == "evp" && n.profile.empty()
		                         ? evaluationValues(trim(body.substr(3)))
		                         : std::vector<int>();
		if (cmd != "csl" && cmd != "cal" && cmd != "mdl" && profile.empty()) {
			text += c.substr(i, q + 1 - i);
			i = q + 1;
			continue;
		}
		text += c.substr(i, p - i);
		i = q + 1;
		while (!text.empty() && text.back() == ' ' && i < c.size() && c[i] == ' ')
			++i; // one space where the command was
		const auto args = trim(body.substr(cmd.size()));
		if (!profile.empty()) {
			n.profile = profile;
			continue;
		}
		if (cmd == "mdl") {
			n.medals.push_back(uint32_t(std::strtoul(args.c_str(), nullptr, 10)));
			continue;
		}
		const size_t width = cmd == "csl" ? 3 : 5;
		for (size_t a = 0; a < args.size();) {
			auto e = args.find(',', a);
			if (e == args.npos)
				e = args.size();
			const auto item = trim(std::string_view(args).substr(a, e - a));
			a = e + 1;
			const int colour = item.empty() ? -1 : colourOf(item[0]);
			const int from = item.size() == width ? squareByte(item.substr(1, 2)) : -1;
			const int to = width == 5 && item.size() == 5 ? squareByte(item.substr(3, 2)) : 0;
			if (colour < 0 || from < 0 || to < 0) {
				++lostColours;
				continue;
			}
			if (width == 3)
				n.squares.push_back({uint8_t(colour), uint8_t(from)});
			else
				n.arrows.push_back({uint8_t(colour), uint8_t(from), uint8_t(to)});
		}
	}
	n.text = trim(text);
	return n;
}

void textAnnotation(std::string& out, uint16_t type, const std::string& text) {
	put(out, type, 2);
	put(out, 0, 2);
	put(out, language::Any, 2);
	put(out, text.size(), 4);
	out += text;
}

/// The annotations of one position, in the order ChessBase writes them
/// most often: text before, symbols, text after, squares, arrows, medals.
/// Gives their number.
int annotationItems(std::string& out, const Notes* before, const moveT* move,
                    const Notes& after, Writer::Losses& losses) {
	int n = 0;
	if (before && !before->text.empty()) {
		textAnnotation(out, 0x82, before->text);
		++n;
	}
	if (move && move->nagCount) {
		uint8_t slots[3] = {};
		for (size_t k = 0; k < move->nagCount; ++k) {
			const auto nag = move->nags[k];
			const int s = (nag >= 1 && nag <= 9) || nag == 22 || nag == 23 ? 0
			              : nag >= 140 && nag <= 145                     ? 2
			                                                             : 1;
			if (nag == 0)
				continue;
			if (slots[s])
				++losses.nags;
			else
				slots[s] = nag;
		}
		if (slots[0] || slots[1] || slots[2]) {
			put(out, 0x03, 2);
			out.append(reinterpret_cast<const char*>(slots), 3);
			++n;
		}
	}
	if (!after.text.empty()) {
		textAnnotation(out, 0x02, after.text);
		++n;
	}
	std::vector<std::array<uint8_t, 2>> squares = after.squares;
	std::vector<std::array<uint8_t, 3>> arrows = after.arrows;
	if (before) {
		squares.insert(squares.end(), before->squares.begin(), before->squares.end());
		arrows.insert(arrows.end(), before->arrows.begin(), before->arrows.end());
	}
	if (!squares.empty()) {
		put(out, 0x04, 2);
		put(out, 2 * squares.size(), 4);
		for (auto& s : squares)
			out.append(reinterpret_cast<const char*>(s.data()), 2);
		++n;
	}
	if (!arrows.empty()) {
		put(out, 0x05, 2);
		put(out, 3 * arrows.size(), 4);
		for (auto& a : arrows)
			out.append(reinterpret_cast<const char*>(a.data()), 3);
		++n;
	}
	// Medals of a comment before a variation's first move have no slot of
	// their own: write them with the ones after the move.
	std::vector<uint32_t> medals = after.medals;
	if (before)
		medals.insert(medals.end(), before->medals.begin(), before->medals.end());
	for (auto m : medals) {
		put(out, 0x22, 2);
		put(out, m, 4);
		++n;
	}
	if (!after.profile.empty()) {
		// 01, a length, a count, then per value: centipawns, a depth (not
		// known here: 0) and a flag (0 centipawns, 1 mate in n plies)
		put(out, 0x26, 2);
		out += '\1';
		put(out, 2 + 4 * after.profile.size(), 4);
		put(out, after.profile.size(), 2);
		for (int v : after.profile) {
			const int flag = v == 32767 ? 2 : (v > 29000 && v < 30000) || (v < -29000 && v > -30000) ? 1 : 0;
			const int value = flag == 2   ? 0
			                  : flag == 0 ? v
			                  : v > 0     ? 30000 - v
			                              : -30000 - v;
			put(out, uint16_t(int16_t(value)), 2);
			put(out, 0, 1);
			put(out, uint64_t(flag), 1);
		}
		++n;
	}
	return n;
}

Piece cbPiece(pieceT type) {
	switch (type) {
	case KING:
		return Piece::King;
	case QUEEN:
		return Piece::Queen;
	case KNIGHT:
		return Piece::Knight;
	case BISHOP:
		return Piece::Bishop;
	case ROOK:
		return Piece::Rook;
	}
	return Piece::Pawn;
}

/// The word of move @p sm, played from @p pos.
uint16_t moveWord(const Position& pos, const simpleMoveT& sm, int chess960) {
	MoveWord m;
	if (sm.isNullMove()) {
		m.kind = MoveWord::Null;
	} else if (sm.isCastle()) {
		m.kind = MoveWord::Castle;
		m.black = pos.GetToMove() == BLACK;
		m.kingside = sm.isCastle() > 0;
	} else {
		const auto p = pos.GetPiece(sm.from);
		if (p == EMPTY)
			return 0;
		m.kind = MoveWord::Normal;
		m.black = piece_Color(p) == BLACK;
		m.piece = cbPiece(piece_Type(p));
		m.from = sm.from;
		m.to = sm.to;
		const auto target = pos.GetPiece(sm.to);
		if (target != EMPTY)
			m.captured = static_cast<Captured>(int(cbPiece(piece_Type(target))));
		else if (m.piece == Piece::Pawn && square_Fyle(sm.from) != square_Fyle(sm.to))
			m.captured = Captured::EnPassant;
		if (sm.promote != EMPTY) {
			m.promotes = true;
			m.promotion = cbPiece(piece_Type(sm.promote));
		}
	}
	return encodeMove(m, chess960);
}

/// The number 0-959 of the Chess960 start position @p pos is, or -1 when it
/// is not one: the pieces on their first ranks, white to move, move 1, every
/// castling right and no en passant square.
int chess960StartNumber(const Position& pos) {
	if (pos.GetToMove() != WHITE || pos.GetFullMoveCount() != 1 ||
	    pos.GetEPTarget() != NULL_SQUARE || pos.GetCount(WHITE) != 16 ||
	    pos.GetCount(BLACK) != 16)
		return -1;
	for (colorT c : {WHITE, BLACK})
		for (castleDirT d : {QSIDE, KSIDE})
			if (!pos.GetCastling(c, d))
				return -1;
	for (unsigned n = 0; n < 960; ++n) {
		const auto rank = chess960Rank(n);
		bool same = true;
		for (int f = 0; same && f < 8; ++f) {
			const auto w = pos.GetPiece(f), b = pos.GetPiece(56 + f);
			same = w != EMPTY && b != EMPTY && piece_Color(w) == WHITE &&
			       piece_Color(b) == BLACK && cbPiece(piece_Type(w)) == rank[f] &&
			       cbPiece(piece_Type(b)) == rank[f] &&
			       pos.GetPiece(8 + f) == piece_Make(WHITE, PAWN) &&
			       pos.GetPiece(48 + f) == piece_Make(BLACK, PAWN);
		}
		if (same)
			return int(n);
	}
	return -1;
}

/// True when a Variant tag value names Chess960.
bool isChess960Variant(const char* v) {
	if (!v)
		return false;
	std::string s(v);
	for (auto& c : s)
		c = char(std::tolower(static_cast<unsigned char>(c)));
	return s == "chess960" || s == "fischerandom" || s == "fischer random";
}

/// A game's moves as a first-child/next-sibling tree, as ChessBase holds
/// them. Node 0 is the start.
struct Tree {
	struct Node {
		uint16_t word = 0;
		uint32_t firstChild = kNone, lastChild = kNone, nextSibling = kNone;
		const moveT* move = nullptr;
		const moveT* lineStart = nullptr; ///< A variation's first move only.
	};
	std::vector<Node> nodes{Node{}};
	int chess960 = -1; ///< The start position number of a Chess960 game.

	uint32_t add(uint32_t parent, const Node& n) {
		const auto id = uint32_t(nodes.size());
		nodes.push_back(n);
		auto& p = nodes[parent];
		if (p.lastChild == kNone)
			p.firstChild = id;
		else
			nodes[p.lastChild].nextSibling = id;
		p.lastChild = id;
		return id;
	}

	/// Adds the line after @p start (a START_MARKER), played from @p pos,
	/// below @p parent. A move's variations become its later siblings.
	const char* addLine(uint32_t parent, const moveT* start, Position pos,
	                    int depth) {
		if (depth > kMaxDepth)
			return "variations nested too deeply";
		for (auto m = start->next; m && !m->endMarker(); m = m->next) {
			Node n;
			n.word = moveWord(pos, m->moveData, chess960);
			if (!n.word)
				return "a move ChessBase cannot store";
			n.move = m;
			if (depth > 0 && m == start->next)
				n.lineStart = start;
			const auto id = add(parent, n);
			for (auto v = m->varChild; v; v = v->varChild)
				if (auto why = addLine(parent, v, pos, depth + 1))
					return why;
			pos.DoSimpleMove(m->moveData);
			parent = id;
		}
		return nullptr;
	}

	/// Why the reader (CodecCB2::treeLimits) would refuse this tree: a game
	/// the writer must not write, or it could not be read back.
	const char* limits() const {
		constexpr size_t kMaxMainLinePlies = 1023, kMaxVariationsPerMove = 255;
		size_t plies = 0;
		for (auto n = nodes[0].firstChild; n != kNone; n = nodes[n].firstChild)
			++plies;
		if (plies > kMaxMainLinePlies)
			return "main line longer than 1023 half-moves";
		for (const auto& parent : nodes) {
			size_t children = 0;
			for (auto n = parent.firstChild; n != kNone; n = nodes[n].nextSibling)
				++children;
			if (children > kMaxVariationsPerMove + 1)
				return "more than 255 variations on a move";
		}
		return nullptr;
	}

	/// The move words: each move, 0xfffd when an alternative to it
	/// follows, its line to a 0xffff, then the alternative.
	std::string words() const {
		std::string out;
		put(out, kMoves, 2);
		std::vector<uint32_t> pending;
		auto n = nodes[0].firstChild;
		if (n == kNone)
			put(out, kEndOfLine, 2);
		while (n != kNone) {
			put(out, nodes[n].word, 2);
			if (nodes[n].nextSibling != kNone) {
				put(out, kAlternative, 2);
				pending.push_back(nodes[n].nextSibling);
			}
			if (nodes[n].firstChild != kNone) {
				n = nodes[n].firstChild;
				continue;
			}
			put(out, kEndOfLine, 2);
			n = kNone;
			if (!pending.empty()) {
				n = pending.back();
				pending.pop_back();
			}
		}
		return out;
	}

	/// The nodes in PGN order (each alternative, with all that follows it,
	/// right after the move it replaces): the order annotations count.
	std::vector<uint32_t> pgnOrder() const {
		std::vector<uint32_t> res;
		struct Step {
			bool alternatives;
			uint32_t node, alt;
		};
		std::vector<Step> steps = {{false, 0, kNone}};
		while (!steps.empty()) {
			const auto s = steps.back();
			steps.pop_back();
			if (!s.alternatives) {
				const auto main = nodes[s.node].firstChild;
				if (main == kNone)
					continue;
				res.push_back(main);
				const auto alt = nodes[main].nextSibling;
				steps.push_back({alt != kNone, main, alt});
			} else if (s.alt == kNone) {
				steps.push_back({false, s.node, kNone});
			} else {
				steps.push_back({true, s.node, nodes[s.alt].nextSibling});
				res.push_back(s.alt);
				steps.push_back({false, s.alt, kNone});
			}
		}
		return res;
	}

	size_t mainLinePlies() const {
		size_t n = 0;
		for (auto c = nodes[0].firstChild; c != kNone; c = nodes[c].firstChild)
			++n;
		return n;
	}
};

/// The start section of a set-up game: the move number, the side to move
/// and castling rights, the en passant file, the pieces.
std::string setupWords(const Position& pos) {
	std::string out;
	put(out, kStartPosition, 2);
	put(out, pos.GetFullMoveCount(), 2);
	const unsigned castling = (pos.GetCastling(WHITE, QSIDE) ? 1 : 0) |
	                          (pos.GetCastling(WHITE, KSIDE) ? 2 : 0) |
	                          (pos.GetCastling(BLACK, QSIDE) ? 4 : 0) |
	                          (pos.GetCastling(BLACK, KSIDE) ? 8 : 0);
	put(out, castling << 8 | (pos.GetToMove() == BLACK ? 1 : 0), 2);
	const auto ep = pos.GetEPTarget();
	put(out, ep == NULL_SQUARE ? 0 : square_Fyle(ep) + 1, 2);
	std::vector<uint16_t> pieces;
	for (squareT sq = 0; sq < 64; ++sq) {
		const auto p = pos.GetPiece(sq);
		if (p == EMPTY)
			continue;
		const auto w = encodePieceWord(
		    {sq, piece_Color(p) == BLACK, cbPiece(piece_Type(p))});
		if (w)
			pieces.push_back(w);
	}
	std::sort(pieces.begin(), pieces.end());
	for (auto w : pieces)
		put(out, w, 2);
	return out;
}

std::filesystem::path fsPath(const std::string& utf8) {
	auto p = reinterpret_cast<const char8_t*>(utf8.data());
	return std::filesystem::path(p, p + utf8.size());
}

errorT writeFile(const std::string& path, const void* data, size_t n) {
	std::ofstream f(fsPath(path), std::ios::binary | std::ios::trunc);
	if (!f)
		return ERROR_FileOpen;
	f.write(static_cast<const char*>(data), std::streamsize(n));
	f.close();
	return f ? OK : ERROR_FileWrite;
}

const char* const kExtensions[] = {".2cbh", ".2cbg", ".2cba",
                                   ".2lid", ".2lgd", ".2lcd"};

} // namespace

errorT Writer::open(std::string_view path, std::string& why) {
	abort();
	std::string p(path);
	if (p.size() > 5) {
		std::string ext = p.substr(p.size() - 5);
		for (auto& c : ext)
			c = char(std::tolower(static_cast<unsigned char>(c)));
		if (ext == ".2cbh")
			p.resize(p.size() - 5);
	}
	base_ = p;
	for (auto ext : kExtensions) {
		std::error_code ec;
		if (std::filesystem::exists(fsPath(this->path(ext)), ec)) {
			why = this->path(ext) + " already exists";
			return ERROR_Exists;
		}
	}
	headers_.clear();
	nGames_ = 0;
	losses_ = {};
	for (int t = 0; t < 6; ++t) {
		cells_[t].clear();
		ids_[t].clear();
	}
	open_ = true; // from here abort() removes what was created
	for (auto [out, ext, version] : {std::tuple{&moves_, ".2cbg", 5},
	                                 std::tuple{&annotations_, ".2cba", 0}}) {
		out->file.open(fsPath(this->path(ext)), std::ios::binary);
		out->size = 0;
		std::string head;
		put(head, 0, 8); // the file size, written by close()
		put(head, 0x0c | uint64_t(version) << 24, 4);
		if (!out->file || append(*out, head) != OK) {
			why = "cannot create " + this->path(ext);
			abort();
			return ERROR_FileOpen;
		}
	}
	return OK;
}

errorT Writer::append(Output& out, const std::string& bytes) {
	out.file.write(bytes.data(), std::streamsize(bytes.size()));
	out.size += bytes.size();
	return out.file ? OK : ERROR_FileWrite;
}

int64_t Writer::entity(int type, std::string cell) {
	auto [it, added] = ids_[type].try_emplace(cell, int64_t(cells_[type].size()));
	if (added)
		cells_[type].push_back(std::move(cell));
	return it->second;
}

int64_t Writer::player(std::string_view name) {
	// the inverse of the reader's "Last, First"; spaces are kept, as
	// ChessBase keeps them
	std::string last(name == "?" ? std::string_view() : name), first;
	if (auto comma = last.find(", "); comma != std::string::npos) {
		first = last.substr(comma + 2);
		last.resize(comma);
	}
	// after the names: as in every player ChessBase 26 writes
	static const std::string tail("\0\0\0\0\0\0\0\0\xff\xff\xff\xff\x08\0\0\0"
	                              "\xff\xff\xff\xff\xff\xff\xff\xff",
	                              24);
	return entity(PLAYER, counted(last, 480) + counted(first, 480) + tail);
}

const char* Writer::add(const Game& game) {
	if (!open_)
		return "the database is not open";
	char fen[256];
	Position start = Position::getStdStart();
	const bool setup = game.HasNonStandardStart(fen);
	if (setup && start.ReadFromFEN(fen) != OK)
		return "start position not valid";
	// A Chess960 game is stored by the number of its start position, which
	// ChessBase also uses for the castling words; a start that is none of
	// the 960 is not written.
	// Scid sees the king on e1 with the rooks on a1 and h1 as ordinary chess,
	// so the game's Variant tag is taken as well.
	int chess960 = -1;
	if (start.isChess960() || isChess960Variant(game.FindExtraTag("Variant"))) {
		chess960 = chess960StartNumber(start);
		if (chess960 < 0) {
			++losses_.chess960;
			return "Chess960 game from a position that is not one of the 960";
		}
	}
	Tree tree;
	tree.chess960 = chess960;
	if (auto why = tree.addLine(0, game.movetree(), start, 0))
		return why;
	if (auto why = tree.limits())
		return why;

	// moves
	std::string moves;
	if (chess960 >= 0) {
		put(moves, kStartPosition, 2);
		put(moves, uint64_t(chess960), 2);
	} else if (setup) {
		moves = setupWords(start);
	}
	moves += tree.words();
	const auto movesOffset = moves_.size;
	if (append(moves_, frame(chess960 >= 0 ? 2 : 1, moves)) != OK)
		return "cannot write the .2cbg file";

	// annotations
	std::string blocks;
	auto block = [&](int32_t position, const Notes* before, const moveT* move,
	                 const Notes& after) {
		std::string items;
		if (int n = annotationItems(items, before, move, after, losses_)) {
			put(blocks, uint32_t(position), 4);
			put(blocks, uint32_t(n), 4);
			blocks += items;
		}
	};
	block(kGamePosition, nullptr, nullptr,
	      parseComment(game.movetree()->comment, losses_.colours, true));
	const auto order = tree.pgnOrder();
	for (size_t k = 0; k < order.size(); ++k) {
		const auto& n = tree.nodes[order[k]];
		Notes before;
		if (n.lineStart)
			before = parseComment(n.lineStart->comment, losses_.colours);
		block(int32_t(k), n.lineStart ? &before : nullptr, n.move,
		      parseComment(n.move->comment, losses_.colours));
	}
	put(blocks, 0x7fffffff, 4);
	const auto annotationsOffset = annotations_.size;
	if (append(annotations_, frame(kAnnotationTag, blocks)) != OK)
		return "cannot write the .2cba file";

	// header record
	const char* white = game.GetWhiteStr();
	const char* black = game.GetBlackStr();
	std::string event = game.GetEventStr(), site = game.GetSiteStr();
	if (event == "?")
		event.clear();
	if (site == "?")
		site.clear();
	const uint32_t eventDate = cbDate(game.GetEventDate());
	std::string tournament = counted(site, 500) + counted(event, 500);
	put(tournament, eventDate, 4);
	std::string tail(104, '\0'); // as in every tournament ChessBase 26 writes
	tail[30] = tail[41] = tail[52] = 7;
	tournament += tail;
	const char* annotator = game.FindExtraTag("Annotator");

	std::vector<unsigned char> r(kRecordSize, 0);
	r[0] = 1; // a game
	r[2] = 1;
	r[3] = 1;
	putAt(r, 0x08, movesOffset, 8);
	putAt(r, 0x10, annotationsOffset, 8);
	putAt(r, 0x18, uint64_t(player(white)), 8);
	putAt(r, 0x20, uint64_t(player(black)), 8);
	putAt(r, 0x28, uint64_t(entity(TOURNAMENT, tournament)), 8);
	putAt(r, 0x30, uint64_t(player(annotator ? annotator : "")), 8);
	putAt(r, 0x38, uint64_t(entity(SOURCE, std::string(20, '\0'))), 8);
	putAt(r, 0x40, ~uint64_t(0), 8); // no teams
	putAt(r, 0x48, ~uint64_t(0), 8);
	putAt(r, 0x50, uint64_t(entity(TITLE, std::string(4, '\0'))), 8);
	switch (game.GetResult()) {
	case RESULT_Black:
		r[0x58] = 0;
		break;
	case RESULT_Draw:
		r[0x58] = 1;
		break;
	case RESULT_White:
		r[0x58] = 2;
		break;
	default:
		r[0x58] = 3; // as ChessBase stores games without a result
	}
	const char* round = game.GetRoundStr();
	char* end = nullptr;
	const long rd = std::strtol(round, &end, 10);
	const long sub = (end && *end == '.') ? std::strtol(end + 1, nullptr, 10) : 0;
	putAt(r, 0x5a, uint16_t(rd > 0 && rd < 32768 ? rd : 0), 2);
	putAt(r, 0x5c, uint16_t(sub > 0 && sub < 32768 ? sub : 0), 2);
	putAt(r, 0x60, game.GetWhiteElo(), 2);
	putAt(r, 0x70, game.GetBlackElo(), 2);
	if (chess960 >= 0)
		putAt(r, 0x80, 64576 + chess960, 2); // as ChessBase stores them
	else if (const auto eco = game.GetEco(); eco != ECO_None)
		putAt(r, 0x80, ((eco - 1) / 131 + 1) * 128, 2);
	putAt(r, 0x8a, (tree.mainLinePlies() + 1) / 2, 2);
	putAt(r, 0xbc, cbDate(game.GetDate()), 4);
	headers_.insert(headers_.end(), r.begin(), r.end());

	for (const auto& tag : game.GetExtraTags())
		if (tag.first != "Annotator" && tag.first != "SetUp")
			++losses_.tags;
	++nGames_;
	return nullptr;
}

errorT Writer::close(std::string& why) {
	if (!open_) {
		why = "the database is not open";
		return ERROR_FileNotOpen;
	}
	auto fail = [&](errorT err, const std::string& what) {
		why = what;
		abort();
		return err;
	};
	for (auto [out, ext] : {std::pair{&moves_, ".2cbg"}, std::pair{&annotations_, ".2cba"}}) {
		std::string size;
		put(size, out->size, 8);
		out->file.seekp(0);
		out->file.write(size.data(), 8);
		out->file.close();
		if (!out->file)
			return fail(ERROR_FileWrite, "cannot write " + path(ext));
	}

	// .2cbh: the header record, then the games
	std::vector<unsigned char> cbh(kRecordSize, 0);
	cbh[0x08] = 0x26;
	putAt(cbh, 0x0a, kRecordSize, 2);
	cbh[0x0d] = 5;
	putAt(cbh, 0x10, uint64_t(nGames_) + 1, 4);
	cbh.insert(cbh.end(), headers_.begin(), headers_.end());

	// .2lid: the header, then per id one container of each type
	std::string lid;
	int64_t ids = 0;
	putBe(lid, 184, 4);
	putBe(lid, 6, 4);
	for (int t = 0; t < 6; ++t) {
		putBe(lid, uint32_t(kCellSize[t]), 4);
		putBe(lid, cells_[t].size(), 8);
		putBe(lid, ~uint64_t(0), 8); // no free entity
		ids = std::max<int64_t>(ids, int64_t(cells_[t].size()));
	}
	putBe(lid, 0xffffffff, 4);
	putBe(lid, 1, 4);
	for (int t = 0; t < 6; ++t) {
		putBe(lid, uint32_t(t), 4);
		putBe(lid, 1, 4);
	}
	size_t used = lid.size(); // the file ends after the last entity
	for (int64_t i = 0; i < ids; ++i) {
		for (int t = 0; t < 6; ++t) {
			const size_t at = lid.size();
			lid.append(size_t(kCellSize[t]), '\0');
			if (i < int64_t(cells_[t].size())) {
				const auto& c = cells_[t][size_t(i)];
				std::string len;
				put(len, c.size(), 4);
				lid.replace(at, 4, len);
				lid.replace(at + 4, c.size(), c);
				used = at + 4 + c.size();
			}
		}
	}
	lid.resize(used);

	Indexes ix;
	const auto* lidBytes = reinterpret_cast<const unsigned char*>(lid.data());
	if (auto err = buildIndexes(cbh, Bytes(lidBytes, lid.size()), ix))
		return fail(ERROR_Corrupt, err);
	if (writeFile(path(".2cbh"), cbh.data(), cbh.size()) != OK ||
	    writeFile(path(".2lid"), lid.data(), lid.size()) != OK ||
	    writeFile(path(".2lcd"), ix.lcd.data(), ix.lcd.size()) != OK ||
	    writeFile(path(".2lgd"), ix.lgd.data(), ix.lgd.size()) != OK)
		return fail(ERROR_FileWrite, "cannot write the database files");
	open_ = false;
	return OK;
}

void Writer::abort() {
	if (!open_)
		return;
	open_ = false;
	moves_.file.close();
	annotations_.file.close();
	for (auto ext : kExtensions) {
		// Antivirus or cloud sync may hold a file for a moment.
		for (int attempt = 0; attempt < 5; ++attempt) {
			std::error_code ec;
			std::filesystem::remove(fsPath(path(ext)), ec);
			if (!ec)
				break;
			std::this_thread::sleep_for(std::chrono::milliseconds(100));
		}
	}
}

} // namespace cb2
