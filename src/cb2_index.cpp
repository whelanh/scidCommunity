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

#include "cb2_index.h"
#include "cb2_format.h"
#include <algorithm>
#include <array>
#include <unordered_map>

#include "cb2_collation_table.h"

namespace cb2 {

namespace {

const CollationWeights* weightsOf(uint32_t cp) {
	const auto end = std::end(kCollationTable);
	auto it = std::lower_bound(
	    std::begin(kCollationTable), end, cp,
	    [](const CollationWeights& w, uint32_t c) { return w.cp < c; });
	return (it != end && it->cp == cp) ? it : nullptr;
}

/// The next code point of valid UTF-8 @p s at @p i, which it moves on.
uint32_t nextCodePoint(std::string_view s, size_t& i) {
	const auto c = static_cast<unsigned char>(s[i++]);
	const int extra = c < 0x80 ? 0 : c < 0xE0 ? 1 : c < 0xF0 ? 2 : 3;
	uint32_t cp = extra ? c & (0x3F >> extra) : c;
	for (int k = 0; k < extra && i < s.size(); ++k)
		cp = (cp << 6) | (static_cast<unsigned char>(s[i++]) & 0x3F);
	return cp;
}

void put16(std::string& out, uint16_t v) {
	out += char(v >> 8);
	out += char(v & 0xFF);
}

} // namespace

std::string nameSortKey(std::string_view utf8) {
	std::string prim, diac, cases, special;
	size_t nprim = 0;
	for (size_t i = 0; i < utf8.size();) {
		const auto cp = nextCodePoint(utf8, i);
		const auto* w = weightsOf(cp);
		if (!w) { // after every script of the table, by code point
			put16(prim, uint16_t(0xFF00 | (cp >> 16)));
			put16(prim, uint16_t(cp & 0xFFFF));
			diac.append(2, '\2');
			cases.append(2, '\2');
			nprim += 2;
			continue;
		}
		if (w->special) {
			put16(special, uint16_t(0xFFFF - nprim));
			put16(special, w->special);
		}
		if (w->n == 0 && w->diacritic[0]) { // a nonspacing mark
			if (diac.empty())
				diac += char(w->diacritic[0]);
			else
				diac.back() = char(diac.back() + w->diacritic[0]);
			continue;
		}
		for (int k = 0; k < w->n; ++k) {
			put16(prim, w->primary[k]);
			diac += char(w->diacritic[k]);
			cases += char(w->caseWeight[k]);
		}
		nprim += w->n;
	}
	for (auto* s : {&diac, &cases})
		while (!s->empty() && s->back() == '\2')
			s->pop_back();
	return prim + '\1' + diac + '\1' + cases + "\1\1" + special + '\0';
}

namespace {

constexpr size_t kPage = 4096;
constexpr int64_t kSlots = 102;

/// The `.2lid` file: entities by type and id.
class Lid {
	Bytes d_;
	size_t header_ = 0, block_ = 0;
	struct Type {
		size_t size, offset;
		int64_t count;
	};
	std::vector<Type> types_;

public:
	const char* parse(Bytes d) {
		d_ = d;
		if (d.size() < 8)
			return ".2lid file too short";
		const auto hs = be_i32(d, 0), nt = be_i32(d, 4);
		if (nt < 1 || nt > 32 || hs < 8 + 20 * nt || size_t(hs) > d.size())
			return ".2lid header not supported";
		header_ = size_t(hs);
		for (int i = 0; i < nt; ++i) {
			const auto size = be_i32(d, 8 + 20 * size_t(i));
			const auto count = be_i64(d, 12 + 20 * size_t(i));
			if (size < 0 || size > (1 << 20) || count < 0)
				return ".2lid entity type not supported";
			types_.push_back({size_t(size), block_, count});
			block_ += size_t(size);
		}
		return nullptr;
	}
	int64_t count(size_t t) const {
		return t < types_.size() ? types_[t].count : 0;
	}
	int64_t maxCount() const {
		int64_t n = 0;
		for (auto& t : types_)
			n = std::max(n, t.count);
		return n;
	}
	/// The bytes of entity @p i of type @p t, without their length.
	Bytes entity(size_t t, int64_t i) const {
		if (t >= types_.size() || i < 0 || i >= types_[t].count)
			return {};
		const auto& ty = types_[t];
		const uint64_t o = header_ + ty.offset + uint64_t(i) * block_;
		// the last container of the file may stop after its own bytes
		if (ty.size < 4 || o + 4 > d_.size())
			return {};
		const auto n = le_i32(d_, size_t(o));
		if (n <= 0 || size_t(n) > ty.size - 4 || o + 4 + size_t(n) > d_.size())
			return {};
		return d_.subspan(size_t(o) + 4, size_t(n));
	}
};

/// Up to @p k length-prefixed strings at the start of @p b.
std::vector<Bytes> strings(Bytes b, size_t k) {
	std::vector<Bytes> out;
	size_t i = 0;
	while (out.size() < k && i + 4 <= b.size()) {
		const auto n = size_t(std::max(le_i32(b, i), 0));
		const auto len = std::min(n, b.size() - i - 4);
		out.push_back(b.subspan(i + 4, len));
		i += 4 + n;
	}
	return out;
}

struct List {
	const char* name;
	uint8_t constant[4];
	int type; ///< Entity type of `.2lid`, -1 for a list left empty.
	std::vector<size_t> offsets; ///< Of its ids in a game record.
};

const List kLists[] = {
    {"Default Spieler", {1, 3, 1, 1}, 0, {0x18, 0x20}},
    {"Default Turnier", {2, 3, 2, 1}, 1, {0x28}},
    {"Default Quelle", {3, 3, 3, 1}, 2, {0x38}},
    {"Default Kommentator", {1, 3, 4, 1}, 0, {0x30}},
    {"Default Mannschaften", {5, 3, 5, 1}, 4, {0x40, 0x48}},
    {"Default Partietitle", {6, 3, 6, 1}, 5, {0x50}},
    {"Default Zeitkontrolle", {9, 3, 9, 1}, -1, {}},
    {"Texttitel", {6, 3, 6, 1}, -1, {}},
    {"Analysen", {6, 3, 6, 1}, -1, {}},
};
constexpr size_t kNumLists = std::size(kLists);

/// What a name compares by.
struct Name {
	std::array<uint8_t, 8> key{};
	int32_t date = 0;
	std::vector<std::string> sortKeys;
};

Name nameOf(const Lid& lid, int type, int64_t id) {
	const auto b = lid.entity(size_t(type), id);
	std::vector<Bytes> f;
	Name res;
	switch (type) {
	case 1: { // title, place; start date after them
		f = strings(b, 2);
		f.resize(2);
		const size_t at = 8 + f[0].size() + f[1].size();
		if (at + 4 <= b.size())
			res.date = le_i32(b, at);
		std::swap(f[0], f[1]);
		break;
	}
	case 0:
	case 2:
	case 4:
		f = strings(b, type == 4 ? 1 : 2);
		f.resize(2);
		break;
	default:
		f.resize(1);
	}
	auto lower = [](unsigned char c) {
		return c >= 'A' && c <= 'Z' ? uint8_t(c + 32) : uint8_t(c);
	};
	auto keyChar = [type](uint8_t c, bool tournament) {
		if ((c >= '0' && c <= '9') || (c >= 'a' && c <= 'z'))
			return true;
		// shortcut: the only other characters seen in keys ChessBase built
		static const std::string_view extra[] = {" ", "", " _", "", " -'"};
		return !tournament && type >= 0 && type < 5 &&
		       extra[type].find(char(c)) != std::string_view::npos;
	};
	const bool any = std::any_of(f.begin(), f.end(),
	                             [](Bytes s) { return !s.empty(); });
	if (type == 1 && (any || (res.date >> 9))) {
		const auto year = uint16_t(res.date >> 9);
		res.key[0] = uint8_t(year >> 8);
		res.key[1] = uint8_t(year);
		bool ok = true;
		for (size_t i = 0; i < 6 && i < f[0].size(); ++i) {
			res.key[2 + i] = lower(f[0][i]);
			ok = ok && keyChar(res.key[2 + i], true);
		}
		if (!ok)
			res.key = {};
	} else if (!any) {
		res.key[7] = 1;
	} else {
		bool ok = true;
		for (size_t i = 0; i < 8 && i < f[0].size(); ++i) {
			res.key[i] = lower(f[0][i]);
			ok = ok && keyChar(res.key[i], false);
		}
		if (!ok)
			res.key = {};
	}
	for (auto s : f)
		res.sortKeys.push_back(nameSortKey(decodeText(s)));
	return res;
}

/// An AVL tree of ids, with the nodes rewritten after their insertion.
class Tree {
	const std::vector<Name>& names_;
	bool tournaments_;

public:
	int64_t root = -1;
	std::vector<int64_t> P, L, R;
	std::vector<int8_t> B;
	std::vector<bool> touched;

	Tree(const std::vector<Name>& names, bool tournaments)
	    : names_(names), tournaments_(tournaments), P(names.size(), -1),
	      L(names.size(), -1), R(names.size(), -1), B(names.size(), 0),
	      touched(names.size(), false) {}

	int compare(int64_t a, int64_t b) const {
		const auto &na = names_[size_t(a)], &nb = names_[size_t(b)];
		const std::array<uint8_t, 8> zero{};
		if (na.key != zero && nb.key != zero && na.key != nb.key)
			return na.key < nb.key ? -1 : 1;
		if (tournaments_ && (na.date >> 9) != (nb.date >> 9))
			return (na.date >> 9) < (nb.date >> 9) ? -1 : 1;
		const auto n = std::min(na.sortKeys.size(), nb.sortKeys.size());
		for (size_t i = 0; i < n; ++i)
			if (auto c = na.sortKeys[i].compare(nb.sortKeys[i]))
				return c < 0 ? -1 : 1;
		if (na.date != nb.date)
			return na.date < nb.date ? -1 : 1;
		return (a > b) - (a < b);
	}

	void insert(int64_t n) {
		if (root == -1) {
			root = n;
			return;
		}
		auto cur = root;
		for (;;) {
			auto& side = compare(n, cur) < 0 ? L : R;
			if (side[size_t(cur)] == -1) {
				side[size_t(cur)] = n;
				P[size_t(n)] = cur;
				touched[size_t(cur)] = true;
				break;
			}
			cur = side[size_t(cur)];
		}
		for (auto child = n, par = cur; par != -1;
		     child = par, par = P[size_t(par)]) {
			B[size_t(par)] += R[size_t(par)] == child ? 1 : -1;
			touched[size_t(par)] = true;
			if (B[size_t(par)] == 0)
				break;
			if (B[size_t(par)] == 2 || B[size_t(par)] == -2) {
				rebalance(par);
				break;
			}
		}
	}

private:
	void touch(int64_t n) {
		if (n != -1)
			touched[size_t(n)] = true;
	}

	/// Rotates @p x left when @p rightHeavy, else right.
	void rotate(int64_t x, bool rightHeavy) {
		auto& up = rightHeavy ? R : L;   // x's child that rises
		auto& down = rightHeavy ? L : R; // its side that moves to x
		const auto y = up[size_t(x)];
		const auto inner = down[size_t(y)];
		const auto p = P[size_t(x)];
		up[size_t(x)] = inner;
		down[size_t(y)] = x;
		if (inner != -1)
			P[size_t(inner)] = x;
		touch(inner);
		P[size_t(x)] = y;
		P[size_t(y)] = p;
		if (p == -1)
			root = y;
		else if (L[size_t(p)] == x)
			L[size_t(p)] = y;
		else
			R[size_t(p)] = y;
		touch(x);
		touch(y);
		touch(p);
	}

	void rebalance(int64_t x) {
		const bool rh = B[size_t(x)] > 0;
		const auto y = rh ? R[size_t(x)] : L[size_t(x)];
		if (rh ? B[size_t(y)] < 0 : B[size_t(y)] > 0) {
			const auto z = rh ? L[size_t(y)] : R[size_t(y)];
			const auto bz = B[size_t(z)];
			rotate(y, !rh);
			rotate(x, rh);
			B[size_t(x)] = rh ? (bz > 0 ? -1 : 0) : (bz < 0 ? 1 : 0);
			B[size_t(y)] = rh ? (bz < 0 ? 1 : 0) : (bz > 0 ? -1 : 0);
			B[size_t(z)] = 0;
		} else {
			rotate(x, rh); // after an insertion y leans the same way as x
			B[size_t(x)] = B[size_t(y)] = 0;
		}
	}
};

void putBe(unsigned char* p, uint64_t v, int bytes) {
	for (int i = bytes - 1; i >= 0; --i, v >>= 8)
		p[i] = static_cast<unsigned char>(v);
}
void putLe(unsigned char* p, uint64_t v, int bytes) {
	for (int i = 0; i < bytes; ++i, v >>= 8)
		p[i] = static_cast<unsigned char>(v);
}

struct Games {
	Bytes cbh;
	size_t rs = 0;
	/// Calls @p f(game number, record) for each game and text, in order.
	template <typename F> void each(F f) const {
		for (size_t i = 1; i < cbh.size() / rs; ++i) {
			const auto r = cbh.subspan(i * rs, rs);
			if (!(r[0] & 0x80) && r[2] == 1)
				f(uint32_t(i), r);
		}
	}
};

const char* buildLcd(const Games& games, const Lid& lid,
                     std::vector<unsigned char>& out) {
	// ids in order of first use, and the pages they take: a list reaching a
	// new logical page takes the next free page for its page table (the
	// first time), then for the data
	std::vector<int64_t> ids[kNumLists];
	std::vector<std::vector<bool>> seen(kNumLists);
	std::vector<uint32_t> data[kNumLists]; // logical page -> page, 0 = none
	uint32_t table[kNumLists] = {};
	uint32_t npages = 2 + kNumLists;
	for (size_t k = 0; k < kNumLists; ++k) {
		data[k].push_back(uint32_t(2 + k));
		if (kLists[k].type >= 0)
			seen[k].resize(size_t(lid.count(size_t(kLists[k].type))));
	}
	const char* err = nullptr;
	games.each([&](uint32_t, Bytes r) {
		for (size_t k = 0; k < kNumLists; ++k) {
			for (auto o : kLists[k].offsets) {
				const auto v = le_i64(r, o);
				if (v < 0)
					continue;
				if (size_t(v) >= seen[k].size()) {
					err = "a game refers to a name the .2lid file does not hold";
					return;
				}
				if (seen[k][size_t(v)])
					continue;
				seen[k][size_t(v)] = true;
				ids[k].push_back(v);
				const auto lp = size_t(v / kSlots);
				if (lp >= kPage / 4) { // the page table is one page
					err = "too many names for the ChessBase index";
					return;
				}
				if (lp >= data[k].size())
					data[k].resize(lp + 1, 0);
				if (!data[k][lp]) {
					if (!table[k])
						table[k] = npages++;
					data[k][lp] = npages++;
				}
			}
		}
	});
	if (err)
		return err;

	out.assign(size_t(npages) * kPage, 0);
	putBe(&out[0], 1, 4);
	putBe(&out[4], npages, 4);
	putBe(&out[8], kPage, 4);
	auto* lists = &out[kPage];
	for (size_t k = kNumLists; k < 32; ++k) { // unused: empty root
		putBe(lists + 128 * k + 6, ~uint64_t(0), 8);
		lists[128 * k + 23] = 3;
		lists[128 * k + 25] = 1;
	}
	for (size_t k = 0; k < kNumLists; ++k) {
		const auto& li = kLists[k];
		std::vector<Name> names;
		if (li.type >= 0) {
			names.resize(seen[k].size());
			for (auto n : ids[k])
				names[size_t(n)] = nameOf(lid, li.type, n);
		}
		Tree tree(names, li.type == 1);
		for (auto n : ids[k])
			tree.insert(n);
		auto* rec = lists + 128 * k;
		uint32_t page = data[k][0];
		if (table[k]) {
			rec[1] = 1;
			page = table[k];
			for (size_t lp = 0; lp < data[k].size(); ++lp)
				putLe(&out[table[k] * kPage + 4 * lp], data[k][lp], 4);
		}
		putBe(rec + 2, page, 4);
		putBe(rec + 6, uint64_t(tree.root), 8);
		putBe(rec + 14, ids[k].size(), 8);
		std::copy_n(li.constant, 4, rec + 22);
		const std::string_view name = li.name;
		putBe(rec + 26, name.size(), 2);
		std::copy(name.begin(), name.end(), rec + 28);
		for (auto n : ids[k]) {
			const auto i = size_t(n);
			unsigned char slot[40];
			putBe(slot, tree.touched[i] ? uint64_t(n % kSlots) : ~uint64_t(0), 4);
			putBe(slot + 4, 0, 2);
			putBe(slot + 6, uint16_t(tree.B[i]), 2);
			std::copy_n(names[i].key.begin(), 8, slot + 8);
			putBe(slot + 16, uint64_t(tree.P[i]), 8);
			putBe(slot + 24, uint64_t(tree.R[i]), 8);
			putBe(slot + 32, uint64_t(tree.L[i]), 8);
			// pages are stored byte-reversed
			auto* p = &out[data[k][size_t(n / kSlots)] * kPage];
			const size_t o = 0xfd8 - 40 * size_t(n % kSlots);
			for (size_t j = 0; j < 40; ++j)
				p[kPage - 1 - (o + j)] = slot[j];
		}
	}
	return nullptr;
}

void buildLgd(const Games& games, const Lid& lid,
              std::vector<unsigned char>& out) {
	// per column: its record offsets (players, tournaments, sources,
	// annotators, teams, game titles)
	static const std::vector<size_t> columns[] = {
	    {}, {0x18, 0x20}, {0x28}, {0x38}, {0x30}, {0x40, 0x48}, {0x50}};
	struct Entry {
		std::vector<uint32_t> games, chunks;
		bool chunked = false;
	};
	std::unordered_map<uint64_t, Entry> lists;
	std::vector<uint64_t> order; // keys in order of first use
	uint32_t nchunks = 0;
	// a list moves to 30-game chunks once it has 3+ games and a gap; each
	// time its last chunk is full it takes the next row
	games.each([&](uint32_t i, Bytes r) {
		for (uint64_t col = 1; col < std::size(columns); ++col) {
			for (auto o : columns[col]) { // white == black: listed twice
				const auto e = le_i64(r, o);
				if (e < 0)
					continue;
				const auto key = col << 56 | uint64_t(e);
				auto [it, added] = lists.try_emplace(key);
				if (added)
					order.push_back(key);
				auto& en = it->second;
				auto& g = en.games;
				g.push_back(i);
				if (en.chunked) {
					if (g.size() % 30 == 1)
						en.chunks.push_back(nchunks++);
				} else if (g.size() >= 3 && g.back() - g.front() + 1 != g.size()) {
					en.chunked = true;
					for (size_t n = (g.size() + 29) / 30; n; --n)
						en.chunks.push_back(nchunks++);
				}
			}
		}
	});
	const auto rows = size_t(std::max<int64_t>(lid.maxCount(), nchunks));
	out.assign(12 + 512 * rows, 0xff);
	putLe(&out[0], 0x100, 4);
	putLe(&out[4], nchunks, 4);
	putLe(&out[8], 0, 4);
	auto row = [&](size_t n) { return &out[12 + 512 * n]; };
	for (size_t n = 0; n < rows; ++n) {
		std::fill_n(row(n) + 160, 96, 0);
		putLe(row(n) + 240, 12, 8);
		std::fill_n(row(n) + 264, 8, 0);
	}
	auto pair = [](unsigned char* p, uint32_t a, uint32_t b) {
		putLe(p, a, 4);
		putLe(p + 4, b, 4);
	};
	for (auto key : order) {
		const auto& en = lists[key];
		const auto& g = en.games;
		const size_t col = key >> 56;
		auto* b = row(size_t(key & ((uint64_t(1) << 56) - 1)));
		putLe(b + 160 + 8 * col, g.size(), 8);
		auto* first = b + 8 * col;
		auto* last = b + 8 * (10 + col);
		if (g.size() == 1) {
			pair(first, g[0], 0x40000000);
		} else if (g.size() == 2) {
			pair(first, g[0], 0x40000000);
			pair(last, g[1], 0);
		} else if (!en.chunked) {
			pair(first, g[0], 0x20000000);
			pair(last, g.back(), 0x20000000);
		} else {
			for (size_t j = 0; j < en.chunks.size(); ++j) {
				auto* c = row(en.chunks[j]);
				if (j + 1 < en.chunks.size())
					pair(c + 256, en.chunks[j + 1], 0);
				const auto from = 30 * j;
				const auto m = std::min<size_t>(30, g.size() - from);
				pair(c + 264, uint32_t(m), 0);
				for (size_t q = 0; q < m; ++q)
					pair(c + 272 + 8 * q, g[from + q], 0);
			}
			pair(first, en.chunks.front(), 0);
			pair(last, en.chunks.back(), 0);
		}
	}
}

} // namespace

const char* buildIndexes(Bytes cbh, Bytes lid, Indexes& out) {
	Lid entities;
	if (auto err = entities.parse(lid))
		return err;
	if (cbh.size() < 0x0c)
		return ".2cbh file too short";
	Games games{cbh, size_t(std::max<int16_t>(le_i16(cbh, 0x0a), 0))};
	if (games.rs < 0x58 || cbh.size() < games.rs)
		return ".2cbh record size not supported";
	if (auto err = buildLcd(games, entities, out.lcd))
		return err;
	buildLgd(games, entities, out.lgd);
	return nullptr;
}

} // namespace cb2
