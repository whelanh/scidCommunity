/*
* Copyright (C) 2014-2016  Fulvio Benini

* This file is part of Scid (Shane's Chess Information Database).
*
* Scid is free software: you can redistribute it and/or modify
* it under the terms of the GNU General Public License as published by
* the Free Software Foundation.
*
* Scid is distributed in the hope that it will be useful,
* but WITHOUT ANY WARRANTY; without even the implied warranty of
* MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
* GNU General Public License for more details.
*
* You should have received a copy of the GNU General Public License
* along with Scid.  If not, see <http://www.gnu.org/licenses/>.
*/

#include "scidbase.h"
#include "codec_cb2.h"
#include "codec_memory.h"
#include "codec_pgn.h"
#include "codec_scid4.h"
#include "codec_scid5.h"
#include "common.h"
#include "filelock.h"
#include "misc.h"
#include "sortcache.h"
#include "stored.h"
#include <algorithm>
#include <atomic>
#include <cctype>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <string_view>
#include <thread>
#include <type_traits>
#include <unordered_map>
#include <unordered_set>

std::pair<ICodecDatabase*, errorT>
ICodecDatabase::open(Codec codec, fileModeT fMode, const char* filename,
                     const Progress& progress, Index* idx, NameBase* nb) {
	auto createCodec = [](auto codec) -> ICodecDatabase* {
		switch (codec) {
		case ICodecDatabase::MEMORY:
			return new CodecMemory();
		case ICodecDatabase::SCID4:
			return new CodecSCID4();
		case ICodecDatabase::PGN:
			return new CodecPgn();
		case ICodecDatabase::SCID5:
			return new CodecSCID5();
		case ICodecDatabase::CB2:
			break; // an import source only
		}
		return nullptr;
	};

	auto obj = createCodec(codec);
	if (!obj)
		return {nullptr, ERROR_CodecUnsupFeat};
	auto err = obj->dyn_open(fMode, filename, progress, idx, nb);
	if (err != OK && err != ERROR_NameDataLoss) {
		delete obj;
		obj = nullptr;
	}
	return {obj, err};
}

scidBaseT::scidBaseT() {
	idx = new Index;
	nb_ = new NameBase;
	game = new Game;
	gameNumber = -1;
	gameAltered = false;
	inUse = false;
	fileMode_ = FMODE_None;
	dbFilter = new Filter(0);
	treeFilter = new Filter(0);
	stats_ = nullptr;
}

scidBaseT::~scidBaseT() {
	if (inUse)
		Close();

	delete idx;
	delete nb_;
	delete game;
	delete stats_;
	delete dbFilter;
	delete treeFilter;
}

errorT scidBaseT::openHelper(ICodecDatabase::Codec dbtype, fileModeT fMode,
                             const char* filename, const Progress& progress) {
	assert(filename);

	if (inUse)
		return ERROR_FileInUse;

	// File-based locking for write modes (skip for MEMORY databases)
	if (dbtype != ICodecDatabase::MEMORY &&
	    (fMode == FMODE_WriteOnly || fMode == FMODE_Both || fMode == FMODE_Create)) {
		// The codecs accept more than one spelling of the same database:
		// CodecSCID5 appends .si5 to a name without an extension, and
		// CodecSCID4 strips .si4 and puts it back. Take the lock on the file
		// the codec will actually open - otherwise /data/games and
		// /data/games.si5 would each get their own lock and both could write.
		// Canonicalising afterwards closes the same hole for a relative path,
		// a ./ in the middle and a symlinked directory.
		auto databasePath = [&] {
			auto path = pathFromUtf8(filename);
			if (dbtype == ICodecDatabase::SCID4) {
				if (path.extension() != ".si4")
					path += ".si4";
			} else if (dbtype == ICodecDatabase::SCID5) {
				if (path.extension().empty())
					path += ".si5";
			}
			std::error_code ec;
			auto canonical = std::filesystem::weakly_canonical(path, ec);
			return ec ? path : canonical;
		}();
		auto lockPath = databasePath;
		lockPath += ".lock";
		auto lock = std::make_unique<filelock::Lock>();
		switch (filelock::acquire(lockPath, *lock)) {
		case filelock::Status::InUse:
			return ERROR_FileInUse;
		case filelock::Status::Error:
			return ERROR_FileWrite;
		case filelock::Status::Acquired:
			break;
		}
		lock_ = std::move(lock);
	}

	auto [db, err] = ICodecDatabase::open(dbtype, fMode, filename, progress,
	                                      idx, nb_);
	if (db) {
		codec_.reset(db);
		inUse = true;
		fileMode_ = (fMode == FMODE_Create) ? FMODE_Both : fMode;
		gameNumber = -1;
		err_open_ = err;

		// Initialize the filters: all the games are included by default.
		all_filter_.Init(numGames());
		dbFilter->Init(numGames());
		treeFilter->Init(numGames());
		ASSERT(filters_.empty());

		// Default treeCache size: 1000 (O(1) LRU makes larger caches cheap)
		treeCache.CacheResize(1000);
	} else {
		idx->Close();
		nb_->Clear();
		// Release the database: the lock goes with it.
		lock_.reset();
	}

	return err;
}

void scidBaseT::Close() {
	ASSERT(inUse);

	for (auto& sortCache : sortCaches_) {
		delete sortCache.second;
	}
	sortCaches_.clear();

	idx->Close();
	nb_->Clear();
	codec_ = nullptr;

	clear();
	game->Clear();
	fileMode_ = FMODE_None;
	gameNumber = -1;
	gameAltered = false;
	all_filter_.Init(0);
	dbFilter->Init(0);
	treeFilter->Init(0);
	for (size_t i = 0, n = filters_.size(); i < n; i++)
		delete filters_[i].second;
	filters_.clear();
	inUse = false;

	// Only now is the database really free. Releasing the lock any earlier -
	// in particular before codec_ is destroyed - would remove the lock file
	// while this process still has the database files open, and the next
	// process could start writing into them.
	lock_.reset();
}

scidBaseT::MemoryFootprint scidBaseT::memoryFootprint() const {
	MemoryFootprint res;
	if (!inUse) return res;

	res.index = idx->memory();
	res.names = nb_->memory();
	res.filters = dbFilter->memory() + treeFilter->memory() + all_filter_.memory();
	for (auto const& f : filters_) res.filters += f.second->memory();
	for (auto const& sc : sortCaches_) res.sortCaches += sc.second->memory();
	return res;
}

void scidBaseT::clear() {
	if (stats_ != nullptr) {
		delete stats_;
		stats_ = nullptr;
	}
	duplicates_.reset();
	treeCache.Clear();
	for (nameT nt = NAME_PLAYER; nt < NUM_NAME_TYPES; nt++) {
		nameFreq_[nt].resize(0);
	}
	peakEloCache_.clear();
}

std::string scidBaseT::getFileName() const {
	if (!inUse) {
		return "<empty>";
	}
	const auto filenames = codec_->getFilenames();
	return filenames.empty() ? "<clipbase>" : filenames[0];
}

errorT scidBaseT::beginTransaction() {
	if (err_open_) // Allow modifications only if open returned OK
		return err_open_;

	// A base-wide scan pumps UI events; a write dispatched from the callback
	// (import, copy games, save, rename...) would resize the index and game
	// file while the workers are reading them.
	if (isBusy())
		return ERROR_Busy;

	if (isReadOnly())
		return ERROR_FileReadOnly;

	for (auto& sortCache : sortCaches_) {
		sortCache.second->prepareForChanges();
	}
	return OK;
}

errorT scidBaseT::endTransaction(gamenumT gNum) {
	clear();
	errorT res = codec_->flush();

	auto n_games = numGames();
	if (dbFilter->Size() != n_games) {
		all_filter_.Resize(n_games);
		dbFilter->Resize(n_games);
		treeFilter->Resize(n_games);
		for (auto& filter : filters_) {
			filter.second->Resize(n_games);
		}
	}

	for (auto& sortCache : sortCaches_) {
		sortCache.second->checkForChanges(gNum);
	}

	return res;
}

errorT scidBaseT::saveGame(Game* game, gamenumT replacedGameId) {
	if (auto errModify = beginTransaction())
		return errModify;

	std::vector<byte> buf;
	auto [ie, tags] = game->Encode(buf);
	auto gamedata = ByteBuffer(buf.data(), buf.size());

	errorT err = (replacedGameId < numGames())
	                 ? codec_->saveGame(ie, tags, gamedata, replacedGameId)
	                 : codec_->addGame(ie, tags, gamedata);
	errorT errClear = endTransaction(replacedGameId);
	return (err != OK) ? err : errClear;
}

errorT scidBaseT::importGames(const scidBaseT* srcBase, const HFilter& filter,
                              const Progress& progress) {
	ASSERT(srcBase != 0);
	ASSERT(filter != 0);
	if (srcBase == this)
		return ERROR_BadArg;

	if (auto errModify = beginTransaction())
		return errModify;

	errorT err = OK;
	size_t iProgress = 0;
	size_t totGames = filter->size();
	for (const auto gNum : filter) {
		err = importGameHelper(srcBase, gNum);
		if (err != OK)
			break;

		if (++iProgress % 8192 == 0) {
			if (!progress.report(iProgress, totGames))
				break;
		}
	}
	errorT errClear = endTransaction();
	return (err == OK) ? errClear : err;
}

errorT scidBaseT::importGameHelper(const scidBaseT* srcBase, gamenumT gNum) {
	const auto ie = srcBase->getIndexEntry(gNum);
	if (const auto data = srcBase->codec_->getGameData(ie->GetOffset(),
	                                                   ie->GetLength()))
		return codec_->addGame(*ie, srcBase->tagRoster(*ie), data);

	return ERROR_FileRead;
}

namespace {

/// Streams every game of @p src (a source with the interface that
/// CodecProxy::parseGames() takes: CodecPgn or CodecCB2) into @p dest.
/// @p errorMsg gets the source's errors and warnings.
template <typename TSource>
errorT importFromSource(ICodecDatabase& dest, TSource& src,
                        const Progress& progress, std::string& errorMsg) {
	uint64_t nChess960Errors = 0;
	uint64_t nTooLong = 0;
	std::vector<byte> buf;
	auto res = CodecPgn::parseGames(progress, src, [&](Game& game) {
		buf.clear();
		auto [ie, tags] = game.Encode(buf);
		auto err = dest.addGame(ie, tags, {buf.data(), buf.size()});
		if constexpr (std::is_same_v<TSource, CodecCB2>) {
			// A ChessBase game can carry more annotations than a Scid game
			// holds (128 KB): keep its moves rather than stop the import.
			if (err == ERROR_GameLengthLimit) {
				++nTooLong;
				game.strip(true, true, true);
				buf.clear();
				auto [ie2, tags2] = game.Encode(buf);
				err = dest.addGame(ie2, tags2, {buf.data(), buf.size()});
			}
		}
		if (err == ERROR_CodecChess960) {
			++nChess960Errors;
			err = OK;
		}
		return err;
	});
	errorMsg = src.parseErrors();
	if (nChess960Errors) {
		errorMsg.append("Ignored ");
		errorMsg.append(std::to_string(nChess960Errors));
		errorMsg.append(" chess960 game(s).\n");
	}
	if (nTooLong) {
		errorMsg.append(std::to_string(nTooLong));
		errorMsg.append(" game(s) too long for the database: imported without "
		                "variations, comments and NAGs.\n");
	}
	return res;
}

} // namespace

errorT scidBaseT::importGames(ICodecDatabase::Codec dbtype,
                              const char* filename, const Progress& progress,
                              std::string& errorMsg) {
	ASSERT(dbtype == ICodecDatabase::PGN || dbtype == ICodecDatabase::CB2);

	if (auto errModify = beginTransaction())
		return errModify;

	errorT res;
	if (dbtype == ICodecDatabase::CB2) {
		CodecCB2 cb2;
		res = cb2.open(filename, FMODE_ReadOnly);
		if (res == OK)
			res = importFromSource(*codec_, cb2, progress, errorMsg);
		else
			errorMsg = cb2.parseErrors();
	} else {
		CodecPgn pgn;
		res = pgn.open(filename, FMODE_ReadOnly);
		if (res == OK)
			res = importFromSource(*codec_, pgn, progress, errorMsg);
	}

	auto res_endTrans = endTransaction();
	return (res != OK) ? res : res_endTrans;
}

namespace {

// FNV-1a 64-bit hashing constants.
constexpr uint64_t kFnvOffsetBasis = 1469598103934665603ULL;
constexpr uint64_t kFnvPrime = 1099511628211ULL;

// Fold a code point to its ASCII lowercase base letter for the Latin-script
// ranges that occur in chess player names (ASCII, Latin-1 Supplement and Latin
// Extended-A). Diacritics are stripped so e.g. "Díaz", "DÍAZ" and "Diaz", or
// "Širov" and "Sirov" fold to the same key. Characters outside these ranges are
// returned unchanged.
uint32_t foldLatinBaseCodepoint(uint32_t cp) {
	if (cp < 0x80)
		return (cp >= 'A' && cp <= 'Z') ? cp + ('a' - 'A') : cp;

	// Latin-1 Supplement (U+00C0..U+00FF): lowercase first, then strip marks.
	if (cp >= 0x00C0 && cp <= 0x00DE && cp != 0x00D7)
		cp += 0x20;
	switch (cp) {
	case 0x00E0: case 0x00E1: case 0x00E2: case 0x00E3: case 0x00E4: case 0x00E5:
		return 'a';
	case 0x00E7:
		return 'c';
	case 0x00E8: case 0x00E9: case 0x00EA: case 0x00EB:
		return 'e';
	case 0x00EC: case 0x00ED: case 0x00EE: case 0x00EF:
		return 'i';
	case 0x00F0:
		return 'd';
	case 0x00F1:
		return 'n';
	case 0x00F2: case 0x00F3: case 0x00F4: case 0x00F5: case 0x00F6: case 0x00F8:
		return 'o';
	case 0x00F9: case 0x00FA: case 0x00FB: case 0x00FC:
		return 'u';
	case 0x00FD: case 0x00FF:
		return 'y';
	default:
		break;
	}

	// Latin Extended-A (U+0100..U+017F).
	if (cp == 0x0130 || cp == 0x0131) // İ, ı
		return 'i';
	if (cp == 0x0178) // Ÿ
		return 'y';
	// Uppercase letters have even code points in U+0100..U+0137 and
	// U+014A..U+0177, but odd ones in U+0139..U+0148 and U+0179..U+017E.
	if ((cp >= 0x0100 && cp <= 0x0137) || (cp >= 0x014A && cp <= 0x0177)) {
		if (!(cp & 1))
			cp += 1;
	} else if ((cp >= 0x0139 && cp <= 0x0148) ||
	           (cp >= 0x0179 && cp <= 0x017E)) {
		if (cp & 1)
			cp += 1;
	}
	if (cp >= 0x0101 && cp <= 0x0105) return 'a'; // ā ă ą
	if (cp >= 0x0107 && cp <= 0x010D) return 'c'; // ć ĉ ċ č
	if (cp >= 0x010F && cp <= 0x0111) return 'd'; // ď đ
	if (cp >= 0x0113 && cp <= 0x011B) return 'e'; // ē ĕ ė ę ě
	if (cp >= 0x011D && cp <= 0x0123) return 'g'; // ĝ ğ ġ ģ
	if (cp >= 0x0125 && cp <= 0x0127) return 'h'; // ĥ ħ
	if (cp >= 0x0129 && cp <= 0x012F) return 'i'; // ĩ ī ĭ į
	if (cp == 0x0135) return 'j';                 // ĵ
	if (cp == 0x0137) return 'k';                 // ķ
	if (cp >= 0x013A && cp <= 0x0142) return 'l'; // ĺ ļ ľ ŀ ł
	if (cp >= 0x0144 && cp <= 0x014B) return 'n'; // ń ņ ň ŋ
	if (cp >= 0x014D && cp <= 0x0151) return 'o'; // ō ŏ ő
	if (cp >= 0x0155 && cp <= 0x0159) return 'r'; // ŕ ŗ ř
	if (cp >= 0x015B && cp <= 0x0161) return 's'; // ś ŝ ş š
	if (cp >= 0x0163 && cp <= 0x0167) return 't'; // ţ ť ŧ
	if (cp >= 0x0169 && cp <= 0x0173) return 'u'; // ũ ū ŭ ů ű ų
	if (cp == 0x0175) return 'w';                 // ŵ
	if (cp == 0x0177) return 'y';                 // ŷ
	if (cp >= 0x017A && cp <= 0x017E) return 'z'; // ź ż ž

	return cp;
}

uint32_t decodeUtf8(const unsigned char*& s, const unsigned char* e) {
	uint32_t cp = *s;
	int len = 1;
	if (cp >= 0xC0) {
		if ((cp & 0xE0) == 0xC0 && s + 1 < e) {
			cp = ((*s & 0x1F) << 6) | (s[1] & 0x3F);
			len = 2;
		} else if ((cp & 0xF0) == 0xE0 && s + 2 < e) {
			cp = ((*s & 0x0F) << 12) | ((s[1] & 0x3F) << 6) | (s[2] & 0x3F);
			len = 3;
		} else if ((cp & 0xF8) == 0xF0 && s + 3 < e) {
			cp = ((*s & 0x07) << 18) | ((s[1] & 0x3F) << 12) |
			     ((s[2] & 0x3F) << 6) | (s[3] & 0x3F);
			len = 4;
		}
	}
	s += len;
	return cp;
}

bool isNameLetter(uint32_t cp) {
	if ((cp >= 'a' && cp <= 'z') || (cp >= 'A' && cp <= 'Z'))
		return true;
	// Exclude ASCII non-letters, C1 controls, NBSP, Latin-1 punctuation/symbols,
	// math symbols (× ÷), General Punctuation (curly quotes, en/em dashes,
	// Unicode spaces), CJK punctuation, and BOM so they act as separators like
	// ASCII punctuation rather than letters (e.g. "O’Neill" == "O'Neill").
	if (cp < 0xC0 || cp == 0x00D7 || cp == 0x00F7)
		return false;
	if (cp >= 0x2000 && cp <= 0x206F)
		return false;
	if (cp >= 0x3000 && cp <= 0x303F)
		return false;
	if (cp == 0xFEFF)
		return false;
	return true;
}

bool isNameDigit(uint32_t cp) { return cp >= '0' && cp <= '9'; }

bool isNameAlnum(uint32_t cp) { return isNameLetter(cp) || isNameDigit(cp); }

// Canonical representation of a chess player name used to match duplicates
// across databases with different formatting conventions:
//   - "Neckamm,L"         vs "Neckamm,Leonard" vs "Neckamm, Leonard"
//   - "Carlsen,M"         vs "Carlsen, Magnus"
//   - "Antipov,M2"        vs "Antipov, Mikhail Al."
//   - "Lu Shanglei"       vs "Lu, Shanglei"
//   - "Vachier-Lagrave,M" vs "Vachier Lagrave, Maxime"
//   - "Díaz, Carlos"      vs "Diaz,Carlos"
//   - "Mamedyarov,S"      vs "Mamedjarov, Shakhriyar" (via 4-char surname prefix)
// while keeping distinct players separate ("Polgar,J" vs "Polgar,Z",
// "Player 1" vs "Player 2", "Alireza2003" vs "Alireza2004").
struct ParsedPlayerName {
	std::vector<uint32_t> surname;
	std::vector<uint32_t> given;
	uint64_t prefix4Hash = kFnvOffsetBasis;
	uint64_t exactNormHash = kFnvOffsetBasis;
	bool surnameHasDigit = false;
};

ParsedPlayerName parsePlayerName(const char* name) {
	ParsedPlayerName out;
	if (name == nullptr)
		return out;

	const unsigned char* s = reinterpret_cast<const unsigned char*>(name);
	const unsigned char* e = s + std::strlen(name);
	while (s < e && std::isspace(*s))
		++s;
	while (e > s && std::isspace(e[-1]))
		--e;

	// Compute folded exact hash (used as fallback for punctuation-only names
	// like "?").
	{
		const unsigned char* p = s;
		uint64_t h = kFnvOffsetBasis;
		while (p < e) {
			h ^= foldLatinBaseCodepoint(decodeUtf8(p, e));
			h *= kFnvPrime;
		}
		out.exactNormHash = h;
	}

	// Split into surname and given-name slices:
	// - If a comma is present ("Carlsen, Magnus", "Van Foreest,Jorden"),
	//   everything before the first comma is the surname and after is given.
	// - Otherwise, if whitespace is present ("Lu Shanglei", "Player 1"),
	//   the first token is the surname and the rest is the given name.
	// - Single token ("alice", "Kasparov") has an empty given name.
	const unsigned char* comma = std::find(s, e, static_cast<unsigned char>(','));
	const unsigned char* surEnd = e;
	const unsigned char* givStart = e;
	if (comma != e) {
		surEnd = comma;
		givStart = comma + 1;
	} else {
		const unsigned char* sp =
		    std::find_if(s, e, [](unsigned char c) { return std::isspace(c); });
		if (sp != e) {
			surEnd = sp;
			givStart = sp;
		}
	}

	// Fold surname alphanumerics (ignoring spaces, hyphens, apostrophes, dots).
	for (const unsigned char* p = s; p < surEnd;) {
		const uint32_t cp = foldLatinBaseCodepoint(decodeUtf8(p, surEnd));
		if (isNameAlnum(cp)) {
			if (isNameDigit(cp))
				out.surnameHasDigit = true;
			out.surname.push_back(cp);
		}
	}

	// Fold the first token of the given name:
	// - Skip leading spaces/punctuation.
	// - If it starts with a letter, collect letters until whitespace, dot, or
	//   digit (so "M2" -> "m", "R. J." -> "r", "Mikhail Al." -> "mikhail").
	// - If it starts with a digit ("Player 1"), keep digits so "1" != "2".
	const unsigned char* gp = givStart;
	while (gp < e) {
		const unsigned char* prev = gp;
		const uint32_t cp = foldLatinBaseCodepoint(decodeUtf8(gp, e));
		if (isNameAlnum(cp)) {
			gp = prev;
			break;
		}
	}
	if (gp < e) {
		const unsigned char* prev = gp;
		const uint32_t firstCp = foldLatinBaseCodepoint(decodeUtf8(gp, e));
		gp = prev;
		const bool digitToken = isNameDigit(firstCp);
		while (gp < e) {
			const uint32_t cp = foldLatinBaseCodepoint(decodeUtf8(gp, e));
			if (digitToken ? isNameDigit(cp) : isNameLetter(cp))
				out.given.push_back(cp);
			else
				break;
		}
	}

	if (out.surname.empty()) {
		out.prefix4Hash = out.exactNormHash;
	} else {
		uint64_t h = kFnvOffsetBasis;
		const size_t n = std::min<size_t>(out.surname.size(), 4);
		for (size_t i = 0; i < n; ++i) {
			h ^= out.surname[i];
			h *= kFnvPrime;
		}
		out.prefix4Hash = h;
	}
	return out;
}

bool isCodepointPrefix(const std::vector<uint32_t>& a,
                       const std::vector<uint32_t>& b) {
	if (a.size() > b.size())
		return false;
	return std::equal(a.begin(), a.end(), b.begin());
}

bool playerNamesCompatible(const ParsedPlayerName& a, const ParsedPlayerName& b,
                           bool allowPrefix4Surname) {
	if (a.surname.empty() || b.surname.empty())
		return a.exactNormHash == b.exactNormHash;

	if (a.surname != b.surname) {
		if (!allowPrefix4Surname || a.surnameHasDigit || b.surnameHasDigit)
			return false;
		if (a.prefix4Hash != b.prefix4Hash)
			return false;
	}

	if (a.given.empty() || b.given.empty())
		return true;

	// "Player 1" and "Player 10" are different players: a number is not an
	// abbreviation, so numeric given names must match exactly.
	if (isNameDigit(a.given.front()) || isNameDigit(b.given.front()))
		return a.given == b.given;

	return isCodepointPrefix(a.given, b.given) ||
	       isCodepointPrefix(b.given, a.given);
}

// Hash an out-of-range name id. An index entry may reference a player-name id
// that no longer exists in the NameBase (e.g. after a bad edit or upgrade);
// hashing the id itself keeps games with *different* unknown players in
// separate fingerprint buckets. Using a constant here (like the "?" name)
// would make every such game share one bucket and could falsely match two
// unrelated games that happen to have identical dates, results and moves.
uint64_t nameHashOfUnknownId(idNumberT id) {
	uint64_t hash = kFnvOffsetBasis ^ 0x9E3779B97F4A7C15ULL;
	hash ^= static_cast<uint64_t>(id);
	hash *= kFnvPrime;
	return hash;
}

// Combine the two player hashes. Used to limit the Link lookup to games
// between the same two players, which avoids decoding the whole database
// merely to find an updated version of one game.
uint64_t combinePlayers(uint64_t whiteHash, uint64_t blackHash) {
	return (whiteHash ^ blackHash) * kFnvPrime;
}

// Combine canonical player prefix hashes and Year into an order-sensitive
// 64-bit bucket key. Month, Day, Result, surname/given-name compatibility and
// HomePawnData prefix are checked on bucket candidates in RAM before decoding
// any game from disk.
uint64_t combineLooseKey(uint64_t whiteHash, uint64_t blackHash,
                         uint32_t year) {
	uint64_t key = kFnvOffsetBasis;
	key = (key ^ whiteHash) * kFnvPrime;
	key = (key ^ blackHash) * kFnvPrime;
	key = (key ^ static_cast<uint64_t>(year)) * kFnvPrime;
	return key;
}

// The round number before any board number ("6.3" -> 6, "6" -> 6), or -1 for
// "?", "-" and other values that start without a digit.
int leadingRoundNumber(const char* round) {
	if (round == nullptr || !std::isdigit(static_cast<unsigned char>(*round)))
		return -1;
	int n = 0;
	for (; std::isdigit(static_cast<unsigned char>(*round)) && n < 100000; ++round)
		n = n * 10 + (*round - '0');
	return n;
}

bool movesArePrefixMatch(const std::vector<std::string>& a,
                         const std::vector<std::string>& b) {
	const size_t minLen = std::min(a.size(), b.size());
	return std::equal(a.begin(), a.begin() + minLen, b.begin());
}

// A 64-bit digest of a main line, so that games imported earlier in the same
// run can be compared without keeping every move list in memory: a large
// import (millions of games) would otherwise hold gigabytes of strings. The
// digest is compared only between games that already share compatible
// players, the year and the move count, so a false match is not a practical
// concern.
uint64_t movesDigest(const std::vector<std::string>& moves) {
	uint64_t h = kFnvOffsetBasis;
	for (const auto& mv : moves) {
		for (unsigned char c : mv)
			h = (h ^ c) * kFnvPrime;
		h = (h ^ uint64_t{' '}) * kFnvPrime;
	}
	return (h ^ static_cast<uint64_t>(moves.size())) * kFnvPrime;
}

} // namespace

bool isAutomaticComment(std::string_view comment) {
	auto skipSpace = [&](size_t pos) {
		while (pos < comment.size() &&
		       std::isspace(static_cast<unsigned char>(comment[pos])))
			++pos;
		return pos;
	};

	size_t pos = 0;
	while (true) {
		pos = skipSpace(pos);
		if (pos == comment.size())
			return true;
		if (comment[pos] != '[')
			return false;

		auto end = comment.find(']', pos + 1);
		if (end == std::string_view::npos)
			return false;
		std::string_view token = comment.substr(pos + 1, end - pos - 1);
		if (token.rfind("%clk ", 0) != 0 &&
		    token.rfind("%eval ", 0) != 0 &&
		    token.rfind("%emt ", 0) != 0)
			return false;
		pos = end + 1;
	}
}

namespace {

// True if the old copy has analysis the user would not want replaced: a
// variation, a NAG, a coloured square/arrow, or a text comment. Clock and
// evaluation comments written by chess.com/Lichess do not count.
bool gameHasUserAnnotations(Game& game, const IndexEntry& ie) {
	if (ie.GetVariationsFlag() || ie.GetNagsFlag())
		return true;
	for (const auto& pos : gamepos::collectPositions(game)) {
		if (pos.RAVdepth > 0 || !pos.NAGs.empty())
			return true;
		if (!isAutomaticComment(pos.comment))
			return true;
	}
	return false;
}

// True if a Site tag carries a unique Lichess game URL (eight alphanumeric
// characters), as opposed to a study/tournament URL shared by many games.
bool isLichessGameUrl(const char* site) {
	if (!site)
		return false;
	const char* lichess = nullptr;
	if (std::strncmp(site, "https://lichess.org/", 20) == 0)
		lichess = site + 20;
	else if (std::strncmp(site, "http://lichess.org/", 19) == 0)
		lichess = site + 19;
	return lichess && std::strlen(lichess) == 8 &&
	       std::strspn(
	           lichess,
	           "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz") ==
	           8;
}

// Return the stable identity of an online game: the chess.com Link tag, or
// the Lichess game URL stored in the Site tag. Empty for local PGNs.
std::string gameLink(const Game& game) {
	// Only a chess.com game URL. A generic Link tag could be a page shared by
	// many games, which must not make them overwrite one another.
	if (const char* link = game.FindExtraTag("Link"); link) {
		if (std::strncmp(link, "https://www.chess.com/game/", 27) == 0 ||
		    std::strncmp(link, "http://www.chess.com/game/", 26) == 0) {
			return link;
		}
	}

	const char* site = game.GetSiteStr();
	if (isLichessGameUrl(site))
		return site;
	return {};
}

// chess.com Links come in two forms for the same game: the older numeric id
// (".../game/live/188833178574") and, in the PGN download for every game now,
// a GUID (".../game/live/d1029b8d-f107-11f1-a318-bc853001000f").
std::string chesscomLinkId(const std::string& link) {
	if (link.find("chess.com/game/") == std::string::npos)
		return {};
	const size_t slash = link.rfind('/');
	if (slash == std::string::npos)
		return {};
	return link.substr(slash + 1);
}

bool isNumericId(const std::string& id) {
	return !id.empty() && std::all_of(id.begin(), id.end(), [](char c) {
		return std::isdigit(static_cast<unsigned char>(c)) != 0;
	});
}

// 8-4-4-4-12 hexadecimal digits, nothing else (no query string).
bool isGuidId(const std::string& id) {
	if (id.size() != 36)
		return false;
	for (size_t i = 0; i < id.size(); ++i) {
		const bool dash = i == 8 || i == 13 || i == 18 || i == 23;
		if (dash ? id[i] != '-'
		         : std::isxdigit(static_cast<unsigned char>(id[i])) == 0)
			return false;
	}
	return true;
}

// True if two different online Links can still name the same game: both are
// chess.com Links of different forms (numeric id vs GUID) and both games
// started at the same UTC moment. Two Links of the same form that differ are
// two different games (quick games can repeat their moves exactly), and so
// is a pair whose start time is missing or differs.
bool sameGameUnderOtherLinkForm(const Game& a, const std::string& linkA,
                                const Game& b, const std::string& linkB) {
	const std::string idA = chesscomLinkId(linkA);
	const std::string idB = chesscomLinkId(linkB);
	const bool numericThenGuid = isNumericId(idA) && isGuidId(idB);
	const bool guidThenNumeric = isGuidId(idA) && isNumericId(idB);
	if (!numericThenGuid && !guidThenNumeric)
		return false;
	const char* timeA = a.FindExtraTag("UTCTime");
	const char* timeB = b.FindExtraTag("UTCTime");
	if (!timeA || !timeB || std::strcmp(timeA, timeB) != 0)
		return false;
	const char* dateA = a.FindExtraTag("UTCDate");
	const char* dateB = b.FindExtraTag("UTCDate");
	return !dateA || !dateB || std::strcmp(dateA, dateB) == 0;
}

} // namespace

errorT scidBaseT::importGamesNoDup(ICodecDatabase::Codec dbtype,
                                   const char* filename,
                                   const Progress& progress,
                                   std::string& errorMsg, gamenumT& nImported,
                                   gamenumT& nSkipped, gamenumT& nUpdated,
                                   std::vector<gamenumT>& updatedGames) {
	ASSERT(dbtype == ICodecDatabase::PGN);
	nImported = 0;
	nSkipped = 0;
	nUpdated = 0;
	updatedGames.clear();
	gamenumT nRestored = 0;
	gamenumT nKeptAnnotated = 0;
	uint64_t nChess960Errors = 0;

	if (auto errModify = beginTransaction())
		return errModify;

	// Build a fingerprint index of the games already in the database.
	// Each game is keyed by (White surname 4-char prefix, Black surname 4-char
	// prefix, Year); Month, Day, Result, full player-name compatibility, and
	// HomePawnData prefix are checked in RAM before decoding any game from disk.
	//
	// For games of at least 10 half-moves (5 full moves, matching Scid's Twin
	// Checker), matching tolerates formatting differences in player names
	// (comma spacing, abbreviated first names/initials, diacritics, and
	// 4-char surname transliterations), differing/missing Day within the same
	// Year+Month, differing Result, and truncated move prefixes (upgrading an
	// unannotated shorter copy in place when the incoming game is longer).
	// A truncated-prefix match also needs the same round number, the same
	// full date or the same online Link. Loose matching applies only when
	// both players are named and the year is known.
	// Short games (< 10 half-moves) stay strict (exact folded surname +
	// compatible given name, exact Date, Result, and full move list) so
	// 0-move forfeits and short draws are never falsely collapsed.
	//
	// Games marked for deletion are included: they are still in the database
	// until it is compacted, and the Twin Checker may leave one copy of a
	// duplicated pair flagged as deleted. If such a game matches, it is
	// undeleted instead of importing another copy (which would make the old
	// and new copies reappear as twins when the Twin Checker undeletes all).
	constexpr uint16_t kMinPrefixPlies = 10;

	struct DupKey {
		uint64_t key;
		gamenumT gnum;
		bool operator<(const DupKey& o) const { return key < o.key; }
	};

	const gamenumT numGames = this->numGames();
	const NameBase* nb = getNameBase();

	// A SCID5 base buffers the games written by this run, and cannot read them
	// back until its files are flushed: flush before reading a game added or
	// rewritten earlier in the run. Each flush syncs the files, so do it only
	// when such a game is read, not after every write.
	std::unordered_set<gamenumT> rewritten;
	bool unflushed = false;
	// Set when the data of a stored game cannot be read from the file. Such a
	// game cannot be compared, and taking it for "not a duplicate" would import
	// a second copy of every following game: the import stops instead. A game
	// that is read but cannot be decoded is only skipped as a candidate.
	bool readFailed = false;
	auto readGame = [&](gamenumT gnum, Game& game) -> errorT {
		if (unflushed && (gnum >= numGames || rewritten.count(gnum))) {
			if (auto err = codec_->flush()) {
				readFailed = true;
				return err;
			}
			unflushed = false;
		}
		const IndexEntry& ie = *getIndexEntry(gnum);
		if (ie.GetLength() != 0 && !getGame(ie)) {
			readFailed = true;
			return ERROR_FileRead;
		}
		return getGame(ie, game);
	};

	std::vector<uint64_t> playerPrefix4(nb->GetNumNames(NAME_PLAYER));
	for (idNumberT id = 0; id < playerPrefix4.size(); ++id)
		playerPrefix4[id] =
		    parsePlayerName(nb->GetName(NAME_PLAYER, id)).prefix4Hash;

	auto getPlayerPrefix4 = [&](idNumberT id) -> uint64_t {
		if (id < playerPrefix4.size())
			return playerPrefix4[id];
		if (id < nb->GetNumNames(NAME_PLAYER))
			return parsePlayerName(nb->GetName(NAME_PLAYER, id)).prefix4Hash;
		return nameHashOfUnknownId(id);
	};

	auto getParsedPlayer = [&](idNumberT id) -> ParsedPlayerName {
		if (id < nb->GetNumNames(NAME_PLAYER))
			return parsePlayerName(nb->GetName(NAME_PLAYER, id));
		ParsedPlayerName unknown;
		unknown.exactNormHash = nameHashOfUnknownId(id);
		unknown.prefix4Hash = unknown.exactNormHash;
		return unknown;
	};

	std::vector<DupKey> index;
	index.reserve(numGames);
	for (gamenumT g = 0; g < numGames; ++g) {
		if ((g & 0x1FFF) == 0 && !progress.report(g, numGames)) {
			endTransaction();
			return ERROR_UserCancel;
		}
		const IndexEntry* ie = getIndexEntry(g);
		const uint64_t wh = getPlayerPrefix4(ie->GetWhite());
		const uint64_t bl = getPlayerPrefix4(ie->GetBlack());
		index.push_back(
		    {combineLooseKey(wh, bl, date_GetYear(ie->GetDate())), g});
	}
	std::sort(index.begin(), index.end());

	// Existing games grouped by their two players for online Link lookups.
	// Built lazily on the first incoming game that actually carries a chess.com
	// or Lichess Link, so large offline collection merges (TWIC/Lumbra/etc.)
	// pay zero memory or startup time for it.
	bool byPlayersBuilt = false;
	std::unordered_map<uint64_t, std::vector<gamenumT>> byPlayers;
	auto ensureByPlayers = [&]() {
		if (byPlayersBuilt)
			return;
		byPlayersBuilt = true;
		byPlayers.reserve(std::min<size_t>(numGames, 100000));
		for (gamenumT g = 0; g < numGames; ++g) {
			const IndexEntry* ie = getIndexEntry(g);
			const uint64_t wh = getPlayerPrefix4(ie->GetWhite());
			const uint64_t bl = getPlayerPrefix4(ie->GetBlack());
			byPlayers[combinePlayers(wh, bl)].push_back(g);
		}
	};

	// Fingerprints of games imported during this run, used to skip or upgrade
	// duplicates within the batch itself.
	struct BatchEntry {
		uint64_t movesDigest;
		gamenumT gnum;
	};
	std::unordered_map<uint64_t, std::vector<BatchEntry>> batch;

	// Duplicate match result across both pre-existing games and earlier games
	// in the current batch. Priority:
	//   1. Live match with exPlies >= inPlies -> skip incoming immediately.
	//   2. Longest live match with exPlies < inPlies -> upgrade in place.
	//   3. Deleted match with exPlies >= inPlies -> restore deleted & skip.
	//   4. Longest deleted match with exPlies < inPlies -> upgrade & restore.
	enum class MatchAction { None, Skip, Upgrade };
	struct DupMatch {
		MatchAction action = MatchAction::None;
		gamenumT gnum = INVALID_GAMEID;
		bool deleted = false;
		uint16_t existingPlies = 0;
	};

	auto findDuplicate = [&](uint64_t key, const ParsedPlayerName& inWhite,
	                         const ParsedPlayerName& inBlack,
	                         const IndexEntry& inIE,
	                         const std::vector<std::string>& moves,
	                         uint64_t digest,
	                         const std::string& link,
	                         const char* inRound) -> DupMatch {
		const dateT inDate = inIE.GetDate();
		const uint32_t inYear = date_GetYear(inDate);
		const uint32_t inMonth = date_GetMonth(inDate);
		const resultT inResult = inIE.GetResult();
		const uint16_t inPlies = inIE.GetNumHalfMoves();
		const byte* inHP = inIE.GetHomePawnData();
		const bool inHasStart = inIE.GetStartFlag();
		const int inRoundNum = leadingRoundNumber(inRound);
		// Loose matching needs real names and a known year: "?" players or
		// "????" dates are typical of repertoire and study files, whose lines
		// often extend one another without being the same game.
		const bool inLooseOk = inYear != 0 && !inWhite.surname.empty() &&
		                       !inBlack.surname.empty();

		DupMatch bestLiveUpgrade;
		DupMatch bestDeletedSkip;
		DupMatch bestDeletedUpgrade;

		auto inspectCandidate = [&](gamenumT gnum, bool hasBatchDigest,
		                            uint64_t batchDigest) -> bool {
			const IndexEntry* ie = getIndexEntry(gnum);
			const uint16_t exPlies = ie->GetNumHalfMoves();
			if (ie->GetStartFlag() != inHasStart)
				return false;

			const bool usePrefixMode = inLooseOk &&
			    (exPlies >= kMinPrefixPlies && inPlies >= kMinPrefixPlies);
			if (!usePrefixMode) {
				if (exPlies != inPlies || ie->GetDate() != inDate ||
				    ie->GetResult() != inResult ||
				    ie->GetFinalMatSig() != inIE.GetFinalMatSig())
					return false;
			} else {
				const dateT exDate = ie->GetDate();
				if (date_GetYear(exDate) != inYear)
					return false;
				const uint32_t exMonth = date_GetMonth(exDate);
				if (exMonth != 0 && inMonth != 0 && exMonth != inMonth)
					return false;
				if (!hpSig_Prefix(ie->GetHomePawnData(), inHP))
					return false;
			}

			const ParsedPlayerName exWhite = getParsedPlayer(ie->GetWhite());
			if (!playerNamesCompatible(exWhite, inWhite, usePrefixMode))
				return false;
			const ParsedPlayerName exBlack = getParsedPlayer(ie->GetBlack());
			if (!playerNamesCompatible(exBlack, inBlack, usePrefixMode))
				return false;

			const bool isDeleted = ie->GetDeleteFlag();
			if (hasBatchDigest && exPlies == inPlies &&
			    batchDigest == digest && link.empty()) {
				// Exact move digest hit against a game already added in this
				// batch; no disk decode needed.
				if (!isDeleted)
					return true;
				if (bestDeletedSkip.action == MatchAction::None)
					bestDeletedSkip = {MatchAction::Skip, gnum, true, exPlies};
				return false;
			}

			Game existing;
			if (readGame(gnum, existing) != OK)
				return false;

			if (!link.empty()) {
				const std::string exLink = gameLink(existing);
				if (!exLink.empty() && exLink != link)
					return false;
			}

			// When one game is only a prefix of the other, a loose match is
			// not enough: two games of a match in the same month can share the
			// shorter one's moves, and an upgrade overwrites the existing game
			// for good. Ask for the same online game, the same round number
			// ("6" matches "6.3") or the same full date.
			if (inPlies != exPlies && usePrefixMode &&
			    (link.empty() || gameLink(existing) != link)) {
				const idNumberT roundId = ie->GetRound();
				const int exRoundNum =
				    roundId < nb->GetNumNames(NAME_ROUND)
				        ? leadingRoundNumber(nb->GetName(NAME_ROUND, roundId))
				        : -1;
				const bool sameRound = inRoundNum >= 0 && inRoundNum == exRoundNum;
				const bool sameDay =
				    date_GetDay(inDate) != 0 && ie->GetDate() == inDate;
				if (!sameRound && !sameDay)
					return false;
			}

			const auto exMoves = existing.mainLineUCI();
			if (!usePrefixMode) {
				if (exMoves != moves)
					return false;
			} else {
				if (!movesArePrefixMatch(exMoves, moves))
					return false;
			}

			if (inPlies <= exPlies) {
				if (!isDeleted)
					return true;
				if (bestDeletedSkip.action == MatchAction::None ||
				    exPlies > bestDeletedSkip.existingPlies)
					bestDeletedSkip = {MatchAction::Skip, gnum, true, exPlies};
			} else {
				if (!isDeleted) {
					if (bestLiveUpgrade.action == MatchAction::None ||
					    exPlies > bestLiveUpgrade.existingPlies)
						bestLiveUpgrade = {MatchAction::Upgrade, gnum, false,
						                   exPlies};
				} else {
					if (bestDeletedUpgrade.action == MatchAction::None ||
					    exPlies > bestDeletedUpgrade.existingPlies)
						bestDeletedUpgrade = {MatchAction::Upgrade, gnum, true,
						                      exPlies};
				}
			}
			return false;
		};

		if (auto batchIt = batch.find(key); batchIt != batch.end()) {
			for (const auto& e : batchIt->second) {
				if (inspectCandidate(e.gnum, true, e.movesDigest))
					return {MatchAction::Skip, e.gnum, false, inPlies};
			}
		}

		auto range = std::equal_range(
		    index.begin(), index.end(), DupKey{key, 0},
		    [](const DupKey& a, const DupKey& b) { return a.key < b.key; });
		for (auto it = range.first; it != range.second; ++it) {
			if (inspectCandidate(it->gnum, false, 0))
				return {MatchAction::Skip, it->gnum, false, inPlies};
		}

		if (bestLiveUpgrade.action != MatchAction::None)
			return bestLiveUpgrade;
		if (bestDeletedSkip.action != MatchAction::None)
			return bestDeletedSkip;
		if (bestDeletedUpgrade.action != MatchAction::None)
			return bestDeletedUpgrade;
		return {};
	};

	// Links of games added during this run, so a later record for the same
	// online game can update the earlier one instead of adding a second copy.
	std::unordered_map<std::string, gamenumT> batchLinks;

	// Find an existing game with the same online identity. Only the games
	// between the same two players are decoded, which keeps this cheap.
	auto findLinked = [&](const std::string& link, uint64_t playersKey,
	                      const Game& inGame) {
		ensureByPlayers();
		auto bucket = byPlayers.find(playersKey);
		if (bucket == byPlayers.end())
			return INVALID_GAMEID;

		gamenumT deletedMatch = INVALID_GAMEID;
		for (auto gnum : bucket->second) {
			const IndexEntry* ie = getIndexEntry(gnum);
			Game existing;
			if (readGame(gnum, existing) != OK)
				continue;
			const std::string exLink = gameLink(existing);
			if (exLink != link &&
			    !sameGameUnderOtherLinkForm(existing, exLink, inGame, link))
				continue;
			if (!ie->GetDeleteFlag())
				return gnum;
			if (deletedMatch == INVALID_GAMEID)
				deletedMatch = gnum;
		}
		return deletedMatch;
	};

	// Replace an existing game with the newly parsed version, preserving the
	// user's flags and any extra tags the new PGN no longer carries. Comments
	// and variations belong to the old move graph and are replaced with the
	// incoming game's annotations (normally just the online clock comments).
	auto updateExisting = [&](gamenumT gnum, Game& game, uint64_t whiteHash,
	                          uint64_t blackHash, uint64_t& updatedKey) {
		updatedKey = 0;
		const IndexEntry oldIE = *getIndexEntry(gnum);
		char flags[IndexEntry::IDX_NUM_FLAGS + 1] = {};
		oldIE.GetFlagStr(flags, "WBMENPTKQ!?U123456");
		game.SetScidFlags(flags);

		Game oldGame;
		if (readGame(gnum, oldGame) == OK) {
			if (gameHasUserAnnotations(oldGame, oldIE)) {
				// Keep the user's analysis. Do not add a second copy either:
				// the existing game already represents this game.
				if (oldIE.GetDeleteFlag()) {
					IndexEntry restored = oldIE;
					restored.SetDeleteFlag(false);
					if (auto err = codec_->saveIndexEntry(restored, gnum))
						return err;
					idx->replaceEntry(restored, gnum);
				}
				++nKeptAnnotated;
				++nSkipped;
				return OK;
			}
			for (const auto& tag : oldGame.GetExtraTags()) {
				if (game.FindExtraTag(tag.first.c_str()) == nullptr)
					game.addTag(tag.first, tag.second);
			}
			// Preserve an existing Lichess game URL in Site when an incoming
			// linkless copy upgrades it (chess.com Links are preserved above as
			// extra tags, but Lichess stores its game URL in the standard Site
			// header).
			if (!isLichessGameUrl(game.GetSiteStr()) &&
			    isLichessGameUrl(oldGame.GetSiteStr())) {
				game.SetSiteStr(oldGame.GetSiteStr());
			}
		} else if (readFailed) {
			return ERROR_FileRead;
		}

		std::vector<byte> updateBuf;
		auto [ie, tags] = game.Encode(updateBuf);
		const uint64_t newKey =
		    combineLooseKey(whiteHash, blackHash, date_GetYear(ie.GetDate()));
		if (oldIE.GetNumHalfMoves() > ie.GetNumHalfMoves()) {
			// Never replace a longer game with a shorter one. If the longer
			// copy was marked deleted, bring it back instead.
			if (oldIE.GetDeleteFlag()) {
				IndexEntry restored = oldIE;
				restored.SetDeleteFlag(false);
				if (auto err = codec_->saveIndexEntry(restored, gnum))
					return err;
				idx->replaceEntry(restored, gnum);
			}
			++nSkipped;
			return OK;
		}

		ie.SetDeleteFlag(false);
		unflushed = true;
		rewritten.insert(gnum);
		auto err =
		    codec_->saveGame(ie, tags, {updateBuf.data(), updateBuf.size()}, gnum);
		if (err == ERROR_CodecChess960) {
			++nChess960Errors;
			return OK;
		}
		if (err != OK)
			return err;
		++nUpdated;
		updatedGames.push_back(gnum);
		updatedKey = newKey;
		return OK;
	};

	auto refreshIndicesAfterUpdate = [&](gamenumT gnum, uint64_t oldKey,
	                                     uint64_t updatedKey, uint64_t digest) {
		if (updatedKey == 0)
			return;
		if (gnum < numGames) {
			if (updatedKey != oldKey) {
				auto pos = std::lower_bound(
				    index.begin(), index.end(), DupKey{updatedKey, gnum},
				    [](const DupKey& a, const DupKey& b) {
					    return a.key < b.key;
				    });
				index.insert(pos, {updatedKey, gnum});
			}
			return;
		}
		if (updatedKey == oldKey) {
			if (auto it = batch.find(oldKey); it != batch.end()) {
				for (auto& entry : it->second) {
					if (entry.gnum == gnum) {
						entry.movesDigest = digest;
						return;
					}
				}
			}
		} else if (auto it = batch.find(oldKey); it != batch.end()) {
			auto& entries = it->second;
			entries.erase(std::remove_if(entries.begin(), entries.end(),
			                             [&](const BatchEntry& entry) {
				                             return entry.gnum == gnum;
			                             }),
			              entries.end());
			if (entries.empty())
				batch.erase(it);
		}
		batch[updatedKey].push_back({digest, gnum});
	};

	CodecPgn pgn;
	auto res = pgn.open(filename, FMODE_ReadOnly);
	if (res == OK) {
		std::vector<byte> buf;
		res = CodecPgn::parseGames(progress, pgn, [&](Game& game) {
			const ParsedPlayerName inWhite = parsePlayerName(game.GetWhiteStr());
			const ParsedPlayerName inBlack = parsePlayerName(game.GetBlackStr());
			const uint64_t key = combineLooseKey(
			    inWhite.prefix4Hash, inBlack.prefix4Hash,
			    date_GetYear(game.GetDate()));
			const uint64_t playersKey =
			    combinePlayers(inWhite.prefix4Hash, inBlack.prefix4Hash);
			const std::string link = gameLink(game);

			buf.clear();
			auto [ie, tags] = game.Encode(buf);
			auto moves = game.mainLineUCI();
			const uint64_t digest = movesDigest(moves);

			// Check exact online identity (chess.com Link or Lichess Site URL)
			// before fuzzy duplicate matching so an existing linked record is
			// always matched and updated rather than shadowed by a linkless
			// copy of the same game.
			if (!link.empty()) {
				gamenumT linked = INVALID_GAMEID;
				auto batchLink = batchLinks.find(link);
				if (batchLink != batchLinks.end())
					linked = batchLink->second;
				else
					linked = findLinked(link, playersKey, game);
				if (readFailed)
					return ERROR_FileRead;

				if (linked != INVALID_GAMEID) {
					const IndexEntry oldIE = *getIndexEntry(linked);
					const uint16_t exPlies = oldIE.GetNumHalfMoves();
					const uint16_t inPlies = ie.GetNumHalfMoves();
					Game existing;
					const bool unchangedOrShorter =
					    exPlies > inPlies ||
					    (exPlies == inPlies &&
					     oldIE.GetStartFlag() == ie.GetStartFlag() &&
					     oldIE.GetResult() == ie.GetResult() &&
					     readGame(linked, existing) == OK &&
					     existing.mainLineUCI() == moves);
					if (readFailed)
						return ERROR_FileRead;
					if (unchangedOrShorter) {
						if (oldIE.GetDeleteFlag()) {
							IndexEntry restored = oldIE;
							restored.SetDeleteFlag(false);
							if (auto err =
							        codec_->saveIndexEntry(restored, linked))
								return err;
							idx->replaceEntry(restored, linked);
							++nRestored;
						}
						++nSkipped;
						batchLinks[link] = linked;
						return OK;
					}
					const uint64_t oldKey = combineLooseKey(
					    getPlayerPrefix4(oldIE.GetWhite()),
					    getPlayerPrefix4(oldIE.GetBlack()),
					    date_GetYear(oldIE.GetDate()));
					uint64_t updatedKey = 0;
					auto err = updateExisting(linked, game, inWhite.prefix4Hash,
					                          inBlack.prefix4Hash, updatedKey);
					if (err != OK)
						return err;
					refreshIndicesAfterUpdate(linked, oldKey, updatedKey,
					                          digest);
					batchLinks[link] = linked;
					return OK;
				}
			}

			// Check for duplicates against earlier games in this batch and
			// games already in the database.
			auto match =
			    findDuplicate(key, inWhite, inBlack, ie, moves, digest, link,
			                  game.GetRoundStr());
			if (readFailed)
				return ERROR_FileRead;
			if (match.action == MatchAction::Skip) {
				if (match.deleted) {
					IndexEntry restored = *getIndexEntry(match.gnum);
					restored.SetDeleteFlag(false);
					if (auto err = codec_->saveIndexEntry(restored, match.gnum))
						return err;
					idx->replaceEntry(restored, match.gnum);
					++nRestored;
				}
				++nSkipped;
				return OK;
			}
			if (match.action == MatchAction::Upgrade) {
				const IndexEntry oldIE = *getIndexEntry(match.gnum);
				const uint64_t oldKey = combineLooseKey(
				    getPlayerPrefix4(oldIE.GetWhite()),
				    getPlayerPrefix4(oldIE.GetBlack()),
				    date_GetYear(oldIE.GetDate()));
				if (link.empty()) {
					// The upgrade takes the longer move list, but must not
					// make the header worse: keep the existing player name
					// when it is the fuller one ("Carlsen, Magnus", not
					// "Carlsen,M"), and the existing date when the incoming
					// one is less precise.
					auto keepFullerName = [&](idNumberT exId,
					                          const ParsedPlayerName& in,
					                          auto setName) {
						if (exId >= nb->GetNumNames(NAME_PLAYER))
							return;
						const char* exName = nb->GetName(NAME_PLAYER, exId);
						if (parsePlayerName(exName).given.size() >= in.given.size())
							setName(exName);
					};
					keepFullerName(oldIE.GetWhite(), inWhite,
					               [&](const char* n) { game.SetWhiteStr(n); });
					keepFullerName(oldIE.GetBlack(), inBlack,
					               [&](const char* n) { game.SetBlackStr(n); });
					const dateT exDate = oldIE.GetDate();
					const dateT inDate = game.GetDate();
					if ((date_GetMonth(inDate) == 0 && date_GetMonth(exDate) != 0) ||
					    (date_GetDay(inDate) == 0 && date_GetDay(exDate) != 0))
						game.SetDate(exDate);
				}
				uint64_t updatedKey = 0;
				auto err = updateExisting(match.gnum, game, inWhite.prefix4Hash,
				                          inBlack.prefix4Hash, updatedKey);
				if (err != OK)
					return err;
				refreshIndicesAfterUpdate(match.gnum, oldKey, updatedKey,
				                          digest);
				if (!link.empty() && updatedKey != 0)
					batchLinks[link] = match.gnum;
				return OK;
			}

			unflushed = true;
			auto err = codec_->addGame(ie, tags, {buf.data(), buf.size()});
			if (err == ERROR_CodecChess960) {
				++nChess960Errors;
				return OK;
			}
			if (err != OK)
				return err;

			++nImported;
			if (!link.empty())
				batchLinks[link] = this->numGames() - 1;
			batch[key].push_back({digest, this->numGames() - 1});
			return OK;
		});
		errorMsg = pgn.parseErrors();
		if (nKeptAnnotated) {
			errorMsg.append("Kept ");
			errorMsg.append(std::to_string(nKeptAnnotated));
			errorMsg.append(
			    " annotated existing game(s) unchanged instead of overwriting them.\n");
		}
		if (nRestored) {
			errorMsg.append("Restored ");
			errorMsg.append(std::to_string(nRestored));
			errorMsg.append(
			    " previously deleted game(s) instead of importing duplicates.\n");
		}
		if (nChess960Errors) {
			errorMsg.append("Ignored ");
			errorMsg.append(std::to_string(nChess960Errors));
			errorMsg.append(" chess960 game(s).\n");
		}
	}

	auto res_endTrans = endTransaction();
	return (res != OK) ? res : res_endTrans;
}

errorT scidBaseT::invertFlag(uint flag, uint gNum) {
	return setFlag(!getFlag(flag, gNum), flag, gNum);
}

errorT scidBaseT::invertFlags(uint flag, const HFilter& filter) {
	return transformIndex(filter, Progress(),
	                      [&](IndexEntry& ie) {
		                      const auto value = ie.GetFlag(flag);
		                      ie.SetFlag(flag, !value);
		                      return true;
	                      })
	    .first;
}

errorT scidBaseT::setFlag(bool value, uint flag, uint gNum) {
	ASSERT(gNum < idx->GetNumGames());

	IndexEntry ie = *getIndexEntry(gNum);
	ie.SetFlag(flag, value);

	if (auto errModify = beginTransaction())
		return errModify;

	// Preserve the duplicate list when just a single flag is changed.
	auto keep_duplicates = extractDuplicates();

	const auto res = codec_->saveIndexEntry(ie, gNum);
	const auto err = endTransaction(gNum);

	setDuplicates(std::move(keep_duplicates));
	return res != OK ? res : err;
}

errorT scidBaseT::setFlags(bool value, uint flag, const HFilter& filter) {
	return transformIndex(filter, Progress(),
	                      [&](IndexEntry& ie) {
		                      ie.SetFlag(flag, value);
		                      return true;
	                      })
	    .first;
}

/**
 * Filters
 */
std::string scidBaseT::newFilter() {
	std::string newname = (filters_.size() == 0) ? "a_" : filters_.back().first;
	if (newname[0] == 'z') {
		newname = 'a' + newname;
	} else {
		newname = ++(newname[0]) + newname.substr(1);
	}
	filters_.push_back(std::make_pair(newname, new Filter(numGames())));
	return newname;
}

std::string scidBaseT::composeFilter(std::string_view mainFilter,
                                     std::string_view maskFilter) const {
	std::string res;
	if (mainFilter.empty())
		return res;

	if (mainFilter[0] != '+') {
		res = mainFilter;
	} else {
		size_t maskName = mainFilter.find('+', 1);
		if (maskName != std::string::npos)
			res = mainFilter.substr(1, maskName - 1);
	}

	if (!maskFilter.empty()) {
		res = '+' + res + "+";
		res.append(maskFilter);
	}

	if (getFilter(res) == 0)
		res.clear();
	return res;
}

void scidBaseT::deleteFilter(const char* filterId) {
	for (size_t i = 0, n = filters_.size(); i < n; i++) {
		if (filters_[i].first == filterId) {
			delete filters_[i].second;
			filters_.erase(filters_.begin() + i);
			break;
		}
	}
}

HFilter scidBaseT::getFilter(std::string_view filterId) const {
	const auto findFilter = [&](auto const& id) -> Filter* {
		if (id == "dbfilter")
			return dbFilter;
		if (id == "tree")
			return treeFilter;
		if (id == "all")
			return &all_filter_;

		for (auto const& [name, filter] : filters_) {
			if (name == id)
				return filter;
		}
		return nullptr;
	};

	Filter* main = nullptr;
	const Filter* mask = nullptr;
	if (filterId.empty() || filterId[0] != '+') {
		main = findFilter(filterId);
	} else {
		size_t maskName = filterId.find('+', 1);
		if (maskName != std::string::npos) {
			main = findFilter(filterId.substr(1, maskName - 1));
			mask = findFilter(filterId.substr(maskName + 1));
		}
	}
	return HFilter(main, mask);
}

std::pair<std::string, std::string>
scidBaseT::getFilterComponents(std::string_view filterID) const {
	if (filterID.empty())
		return {};

	if (filterID[0] != '+')
		return {std::string(filterID), {}};

	size_t maskName = filterID.find('+', 1);
	ASSERT(maskName != std::string::npos);
	ASSERT(getFilter(filterID.substr(1, maskName - 1)) != nullptr);
	ASSERT(getFilter(filterID.substr(maskName + 1)) != nullptr);

	return {std::string(filterID.substr(1, maskName - 1)),
	        std::string(filterID.substr(maskName + 1))};
}

/**
 * Statistics
 */
const scidBaseT::Stats& scidBaseT::getStats() const {
	if (stats_ == nullptr)
		stats_ = new scidBaseT::Stats(this);
	return *stats_;
}

scidBaseT::Stats::Eco::Eco() : count(0) {
	std::fill_n(results, NUM_RESULT_TYPES, 0);
}

scidBaseT::Stats::Stats(const scidBaseT* dbase) {
	std::fill(flagCount, flagCount + IndexEntry::IDX_NUM_FLAGS, 0);
	minDate = ZERO_DATE;
	maxDate = ZERO_DATE;
	nYears = 0;
	sumYears = 0;
	std::fill_n(nResults, NUM_RESULT_TYPES, 0);
	nRatings = 0;
	sumRatings = 0;
	minRating = 0;
	maxRating = 0;

	// Read stats from index entry of each game:
	for (gamenumT gnum = 0, n = dbase->numGames(); gnum < n; gnum++) {
		const IndexEntry* ie = dbase->getIndexEntry(gnum);
		nResults[ie->GetResult()]++;
		eloT elo = ie->GetWhiteElo();
		if (elo > 0) {
			nRatings++;
			sumRatings += elo;
			if (minRating == 0) {
				minRating = elo;
			}
			if (elo < minRating) {
				minRating = elo;
			}
			if (elo > maxRating) {
				maxRating = elo;
			}
		}
		elo = ie->GetBlackElo();
		if (elo > 0) {
			nRatings++;
			sumRatings += elo;
			if (minRating == 0) {
				minRating = elo;
			}
			if (elo < minRating) {
				minRating = elo;
			}
			if (elo > maxRating) {
				maxRating = elo;
			}
		}
		dateT date = ie->GetDate();
		if (gnum == 0) {
			maxDate = minDate = date;
		}
		if (date_GetYear(date) > 0) {
			if (date < minDate) {
				minDate = date;
			}
			if (date > maxDate) {
				maxDate = date;
			}
			nYears++;
			sumYears += date_GetYear(date);
		}

		for (uint flag = 0; flag < IndexEntry::IDX_NUM_FLAGS; flag++) {
			bool value = ie->GetFlag(1 << flag);
			if (value) {
				flagCount[flag]++;
			}
		}

		resultT result = ie->GetResult();
		ecoT eco = ie->GetEcoCode();
		if (eco == 0) {
			ecoEmpty_.count++;
			ecoEmpty_.results[result]++;
		} else {
			ecoValid_.count++;
			ecoValid_.results[result]++;
			eco = eco_Reduce(eco);
			ecoStats_[eco].count++;
			ecoStats_[eco].results[result]++;
			eco /= 27;
			ecoGroup3_[eco].count++;
			ecoGroup3_[eco].results[result]++;
			eco /= 10;
			ecoGroup2_[eco].count++;
			ecoGroup2_[eco].results[result]++;
			eco /= 10;
			ecoGroup1_[eco].count++;
			ecoGroup1_[eco].results[result]++;
		}
	}
}

const scidBaseT::Stats::Eco*
scidBaseT::Stats::getEcoStats(const char* ecoStr) const {
	ASSERT(ecoStr != 0);

	if (*ecoStr == 0)
		return &ecoValid_;

	ecoT eco = eco_FromString(ecoStr);
	if (eco == 0)
		return 0;
	eco = eco_Reduce(eco);

	switch (strlen(ecoStr)) {
	case 0:
		return &ecoValid_;
	case 1:
		return &(ecoGroup1_[eco / 2700]);
	case 2:
		return &(ecoGroup2_[eco / 270]);
	case 3:
		return &(ecoGroup3_[eco / 27]);
	case 4:
	case 5:
		return &(ecoStats_[eco]);
	}

	return 0;
}

namespace {

// Each FullMove is a uint32_t; pack up to 4 of them into a uint64_t pair used
// as a hash-map key so lookup is O(1) instead of O(number of nodes).
// We use two uint64_t words to cover all 4 moves (128 bits total).
struct MoveSeqKey {
	uint64_t lo = 0; // moves 0-1
	uint64_t hi = 0; // moves 2-3
	bool operator==(const MoveSeqKey& o) const noexcept {
		return lo == o.lo && hi == o.hi;
	}
};
struct MoveSeqKeyHash {
	size_t operator()(const MoveSeqKey& k) const noexcept {
		// FNV-1a-inspired combine
		size_t h = k.lo ^ (k.lo >> 33);
		h ^= (k.hi * 0xff51afd7ed558ccdULL);
		return h;
	}
};

MoveSeqKey makeMoveSeqKey(const FullMove* seq, int size) {
	MoveSeqKey k;
	uint32_t words[4] = {0, 0, 0, 0};
	for (int i = 0; i < size && i < 4; ++i) {
		static_assert(sizeof(FullMove) == sizeof(uint32_t));
		std::memcpy(&words[i], &seq[i], sizeof(uint32_t));
	}
	k.lo = (static_cast<uint64_t>(words[0]) << 32) | words[1];
	k.hi = (static_cast<uint64_t>(words[2]) << 32) | words[3];
	return k;
}

// Partial results accumulated by one worker thread.
struct TreeStatAccumulator {
	std::unordered_map<MoveSeqKey, size_t, MoveSeqKeyHash> index;
	std::vector<TreeNode> nodes;
};

unsigned treeStatThreads(gamenumT n) {
	unsigned maxThreads = std::thread::hardware_concurrency();
	// An explicit count is honoured as-is (tests and benchmarks use this to
	// compare the serial and parallel paths on a small base).
	if (const char* env = std::getenv("SCID_TREE_THREADS")) {
		long v = std::strtol(env, nullptr, 10);
		if (v > 0) maxThreads = static_cast<unsigned>(v);
	} else {
		maxThreads = std::min(maxThreads, static_cast<unsigned>(n / (128 * 1024)));
	}
	// The per-thread partial maps are merged at the end, so keep the number
	// of shards moderate even on machines with many cores.
	if (maxThreads > 16) maxThreads = 16;
	return std::max(1u, maxThreads);
}

bool accumulateTreeStats(const scidBaseT& base, const HFilter& filter,
                         int moveDepth, gamenumT begin, gamenumT end,
                         TreeStatAccumulator& acc, std::atomic<gamenumT>* done,
                         std::atomic<unsigned>* filled,
                         std::atomic<bool>* stop, const byte* snapshot,
                         const Progress* progress, gamenumT total) {
	constexpr gamenumT REP_FREQ = 32 * 1024;
	gamenumT rep = 0;
	FullMove seq[4];

	// Snapshot this range before any progress is reported. The progress
	// callback pumps Tcl events, so a re-entrant search could otherwise
	// rewrite the filter while the workers are reading it. In the parallel
	// path the monitor waits for every worker to reach this point before
	// pumping events; in the serial path the caller passes the snapshot.
	std::vector<byte> flags;
	if (filled) {
		flags.resize(end - begin);
		for (gamenumT i = begin; i < end; ++i) flags[i - begin] = filter.get(i);
		filled->fetch_add(1, std::memory_order_release);
		filled->notify_all();
	}

	for (gamenumT gnum = begin; gnum < end; ++gnum) {
		if (stop && stop->load(std::memory_order_acquire))
			break;

		const uint ply = snapshot ? snapshot[gnum] : flags[gnum - begin];
		if (ply != 0) {
			const uint pos = ply - 1;
			const IndexEntry* ie = base.getIndexEntry(gnum);

			// Extract move sequence of length moveDepth (or shorter if the
			// game ends). The fixed array avoids a heap allocation per game.
			int count = 0;
			for (int depth = 0; depth < moveDepth; ++depth) {
				// StoredLine is in memory; only fall back to the game body
				// when the index does not carry this move.
				FullMove move = StoredLine::getMove(ie->GetStoredLineCode(),
				                                    pos + depth);
				if (!move)
					move = base.getGame(ie).getMove(pos + depth);
				if (!move)
					break;
				seq[count++] = move;
			}

			if (count != 0) {
				const MoveSeqKey key = makeMoveSeqKey(seq, count);
				auto [mapIt, inserted] = acc.index.emplace(key, acc.nodes.size());
				if (inserted) {
					acc.nodes.emplace_back(
					    std::vector<FullMove>(seq, seq + count));
				}
				TreeNode& node = acc.nodes[mapIt->second];
				node.add(ie->GetResult(), ie->GetWhiteElo(),
				         ie->GetBlackElo(), ie->GetYear());
				node.lengthSum += (ie->GetNumHalfMoves() + 1) / 2;
				node.lengthCount++;
			}
		}

		++rep;
		if (done && rep % REP_FREQ == 0) {
			done->fetch_add(REP_FREQ, std::memory_order_relaxed);
			done->notify_one();
		}
		// Serial path: the calling thread is the worker, so report directly.
		if (progress && rep % REP_FREQ == 0 &&
		    !progress->report(gnum + 1, total)) {
			return false;
		}
	}

	if (done) {
		done->fetch_add(rep % REP_FREQ, std::memory_order_relaxed);
		done->notify_one();
	}
	if (progress && !progress->report(end, total))
		return false;
	return true;
}

} // namespace

std::vector<TreeNode> scidBaseT::getTreeStat(const HFilter& filter,
                                             int moveDepth,
                                             const Progress& progress,
                                             bool* cancelled) const {
	std::vector<TreeNode> res;
	if (cancelled) *cancelled = false;

	// The progress callback pumps UI events; keep the base from being closed
	// while the workers use it.
	BusyGuard busy(*this);

	// Base-wide scan: let the OS read ahead instead of faulting one page at
	// a time (the mapping is otherwise in MADV_RANDOM mode).
	ScanModeGuard scan(*this);

	// Clamp moveDepth to valid range [1, 4]
	if (moveDepth < 1) moveDepth = 1;
	if (moveDepth > 4) moveDepth = 4;

	const gamenumT n = numGames();
	if (n == 0) return res;

	const unsigned nThreads = treeStatThreads(n);
	if (nThreads <= 1) {
		// Snapshot the filter before reporting progress: the callback pumps
		// Tcl events, which may start a search that rewrites it.
		std::vector<byte> flags(n);
		for (gamenumT i = 0; i < n; ++i) flags[i] = filter.get(i);
		TreeStatAccumulator acc;
		const bool ok =
		    accumulateTreeStats(*this, filter, moveDepth, 0, n, acc, nullptr,
		                        nullptr, nullptr, flags.data(), &progress, n);
		if (!ok) {
			if (cancelled) *cancelled = true;
			return {};
		}
		res = std::move(acc.nodes);
	} else {
		std::vector<TreeStatAccumulator> accs(nThreads);
		std::atomic<gamenumT> done{0};
		std::atomic<unsigned> filled{0};
		std::atomic<bool> stop{false};
		std::vector<std::thread> jobs;
		jobs.reserve(nThreads);
		for (unsigned i = 0; i < nThreads; ++i) {
			const gamenumT begin = static_cast<gamenumT>(
			    static_cast<uint64_t>(i) * n / nThreads);
			const gamenumT end = static_cast<gamenumT>(
			    static_cast<uint64_t>(i + 1) * n / nThreads);
			jobs.emplace_back(accumulateTreeStats, std::cref(*this),
			                  std::cref(filter), moveDepth, begin, end,
			                  std::ref(accs[i]), &done, &filled, &stop, nullptr,
			                  nullptr, n);
		}

		// Wait for every range to be snapshotted before reporting progress:
		// report() pumps the UI event loop, which may start another filter
		// write on this base.
		unsigned nFilled = filled.load(std::memory_order_acquire);
		while (nFilled != nThreads) {
			filled.wait(nFilled, std::memory_order_acquire);
			nFilled = filled.load(std::memory_order_acquire);
		}

		gamenumT reported = 0;
		while (reported != n) {
			done.wait(reported, std::memory_order_relaxed);
			reported = done.load(std::memory_order_relaxed);
			if (!progress.report(reported, n)) {
				stop.store(true, std::memory_order_release);
				break;
			}
		}
		for (auto& job : jobs) job.join();

		if (stop.load(std::memory_order_acquire)) {
			if (cancelled) *cancelled = true;
			return {};
		}

		// Merge the shards. The first shard keeps its nodes; the others are
		// folded into it or appended as new nodes.
		res = std::move(accs[0].nodes);
		auto& index = accs[0].index;
		for (unsigned i = 1; i < nThreads; ++i) {
			for (auto& node : accs[i].nodes) {
				const MoveSeqKey key = makeMoveSeqKey(
				    node.moves.data(), static_cast<int>(node.moves.size()));
				auto [mapIt, inserted] = index.emplace(key, res.size());
				if (inserted)
					res.push_back(std::move(node));
				else
					res[mapIt->second].merge(node);
			}
		}
	}

	// Most games first; ties are broken on the move sequence so the output
	// does not depend on the order of the games in the database.
	std::sort(res.begin(), res.end(), [](auto const& a, auto const& b) {
		if (a.freq[0] != b.freq[0]) return a.freq[0] > b.freq[0];
		const size_t common = std::min(a.moves.size(), b.moves.size());
		for (size_t i = 0; i < common; ++i) {
			if (!(a.moves[i] == b.moves[i]))
				return a.moves[i].getSAN() < b.moves[i].getSAN();
		}
		return a.moves.size() < b.moves.size();
	});
	return res;
}

std::vector<scidBaseT::TreeNAGEntry>
scidBaseT::getTreeNAGs(const HFilter& filter, eloT minElo) const {
	std::vector<TreeNAGEntry> results;
	ScanModeGuard scan(*this);
	std::map<std::string, std::map<byte, uint>> nagHist;
	std::map<std::string, std::pair<uint64_t, uint>> eloData;

	for (gamenumT gnum = 0, n = numGames(); gnum < n; gnum++) {
		uint ply = filter.get(gnum);
		if (ply == 0)
			continue;
		ply--;

		const IndexEntry* ie = getIndexEntry(gnum);

		if (ie->GetNagCount() == 0)
			continue;

		eloT wElo = ie->GetWhiteElo();
		eloT bElo = ie->GetBlackElo();
		if (minElo > 0 && std::max(wElo, bElo) < minElo)
			continue;

		auto gv = getGame(ie);
		FullMove fm = gv.getMove(ply);
		if (!fm)
			continue;

		auto nags = gv.collectNextNAGs();
		if (nags.empty())
			continue;

		std::string key = fm.getSAN();

		for (auto nag : nags) {
			nagHist[key][nag]++;
		}

		auto& elo = eloData[key];
		elo.first += std::max(wElo, bElo);
		elo.second++;
	}

	results.reserve(nagHist.size());
	for (auto& [key, nags] : nagHist) {
		TreeNAGEntry entry;
		entry.moveSAN = key;
		entry.nagFreqs = std::move(nags);

		auto it = eloData.find(key);
		if (it != eloData.end() && it->second.second > 0) {
			entry.avgElo = static_cast<eloT>(
			    it->second.first / it->second.second);
		}

		results.push_back(std::move(entry));
	}

	return results;
}

errorT scidBaseT::getCompactStat(unsigned long long* n_deleted,
                                 unsigned long long* n_unused,
                                 unsigned long long* n_sparse,
                                 unsigned long long* n_badNameId) {
	std::vector<uint> nbFreq[NUM_NAME_TYPES];
	for (nameT n = NAME_PLAYER; n < NUM_NAME_TYPES; n++) {
		nbFreq[n].resize(nb_->namebase_size(n), 0);
	}

	uint64_t last_offset = 0;
	*n_sparse = 0;
	*n_deleted = 0;
	for (gamenumT i = 0, n = numGames(); i < n; i++) {
		const IndexEntry* ie = getIndexEntry(i);
		if (ie->GetDeleteFlag()) {
			*n_deleted += 1;
			continue;
		}

		auto offset = ie->GetOffset();
		if (offset < last_offset)
			*n_sparse += 1;
		last_offset = offset;

		nbFreq[NAME_PLAYER][ie->GetWhite()] += 1;
		nbFreq[NAME_PLAYER][ie->GetBlack()] += 1;
		nbFreq[NAME_EVENT][ie->GetEvent()] += 1;
		nbFreq[NAME_SITE][ie->GetSite()] += 1;
		nbFreq[NAME_ROUND][ie->GetRound()] += 1;
	}

	*n_unused = 0;
	for (nameT n = NAME_PLAYER; n < NUM_NAME_TYPES; n++) {
		*n_unused += std::count(nbFreq[n].begin(), nbFreq[n].end(), 0);
	}

	*n_badNameId = idx->GetBadNameIdCount();
	return OK;
}

errorT scidBaseT::compact(const Progress& progress) {
	std::vector<std::filesystem::path> filenames;
	for (auto const& e : codec_->getFilenames()) {
		auto data = (const char8_t*)e.data();
		filenames.emplace_back(data, data + e.size());
	}
	if (filenames.empty())
		return ERROR_CodecUnsupFeat;

	// 1) Create a new temporary database
	ICodecDatabase::Codec dbtype = codec_->getType();
	scidBaseT tmp;
	auto tmp_filename = filenames[0];
	tmp_filename.replace_filename(tmp_filename.stem().u8string() +
	                              u8"__COMPACT__" +
	                              tmp_filename.extension().u8string());
	if (auto err_Create = tmp.openHelper(
	        dbtype, FMODE_Create, (const char*)tmp_filename.u8string().c_str()))
		return err_Create;

	// 2) Create the list of games to be copied
	std::vector<std::pair<uint64_t, gamenumT>> sort;
	for (gamenumT i = 0, n = numGames(); i < n; i++) {
		const IndexEntry* ie = getIndexEntry(i);
		if (ie->GetDeleteFlag()) {
			continue;
		}
		uint64_t order = static_cast<uint64_t>(ie->GetStoredLineCode()) << 56;
		const byte* hp = ie->GetHomePawnData();
		order |= static_cast<uint64_t>(hp[0]) << 48;
		order |= static_cast<uint64_t>(hp[1]) << 40;
		order |= static_cast<uint64_t>(hp[2]) << 32;
		order |= static_cast<uint64_t>(hp[3]) << 24;
		order |= ie->GetFinalMatSig() & 0xFFFFFF;
		sort.emplace_back(order, i);
	}
	// Reorder only larger, not PGN, databases
	if (sort.size() > 10000 && codec_->getType() != ICodecDatabase::PGN)
		std::stable_sort(sort.begin(), sort.end());

	// 3) Copy the Index Header
	auto extraInfo = getExtraInfo();
	errorT err_Header = tmp.beginTransaction();
	for (auto& pair : extraInfo) {
		if (err_Header != OK)
			break;

		if (std::strcmp(pair.first, "autoload") == 0) {
			gamenumT autoloadOld = strGetUnsigned(pair.second.c_str());
			size_t autoloadNew = 1;
			for (size_t i = 0, n = sort.size(); i < n; ++i) {
				if (sort[i].second + 1 == autoloadOld) {
					autoloadNew = i + 1;
					break;
				}
			}
			pair.second = std::to_string(autoloadNew);
		}
		err_Header = tmp.codec_->setExtraInfo(pair.first, pair.second.c_str());
	}

	// 4) Copy the games
	uint iProgress = 0;
	bool err_UserCancel = false;
	errorT err_AddGame = OK;
	for (auto it = sort.cbegin(); it != sort.cend(); ++it) {
		err_AddGame = tmp.importGameHelper(this, it->second);
		if (err_AddGame != OK)
			break;

		// TODO:
		//- update bookmarks game number
		//   (*it).second   == old game number
		//   tmp.numGames() == new game number
		if (++iProgress % 8192 == 0) {
			if (!progress.report(iProgress, sort.size())) {
				err_UserCancel = true;
				break;
			}
		}
	}

	// 5) Finalize the new database
	errorT err_NbWrite = tmp.endTransaction();
	std::vector<std::filesystem::path> tmp_filenames;
	for (auto const& e : tmp.codec_->getFilenames()) {
		auto data = (const char8_t*)e.data();
		tmp_filenames.emplace_back(data, data + e.size());
	}
	tmp.Close();
	auto err_Close = (filenames.size() == tmp_filenames.size()) ? OK : ERROR;

	// 6) Error: cleanup and report
	if (err_Header != OK || err_AddGame != OK || err_UserCancel ||
	    err_NbWrite != OK || err_Close != OK) {
		for (auto const& fname : tmp_filenames) {
			std::filesystem::remove(fname);
		}
		if (err_Header != OK)
			return err_Header;
		if (err_AddGame != OK)
			return err_AddGame;
		if (err_UserCancel)
			return ERROR_UserCancel;
		if (err_NbWrite != OK)
			return err_NbWrite;

		return err_Close;
	}

	// 7) Remember the active filters and SortCaches
	std::vector<std::string> filters(filters_.size());
	for (size_t i = 0, n = filters_.size(); i < n; i++) {
		filters[i] = filters_[i].first;
	}
	std::vector<std::pair<std::string, int>> oldSC;
	for (auto& sortCache : sortCaches_) {
		int refCount = sortCache.second->incrRef(0);
		if (refCount >= 0)
			oldSC.emplace_back(sortCache.first, refCount);
	}

	// 8) Remove the old database
	Close();
	for (auto const& fname : filenames) {
		if (!std::filesystem::remove(fname))
			return ERROR_CompactRemove;
	}

	// 9) Success: rename the files and open the new database
	auto ec = std::error_code{};
	for (size_t i = 0, n = filenames.size(); !ec && i < n; i++) {
		std::filesystem::rename(tmp_filenames[i], filenames[i], ec);
	}
	errorT res = openHelper(dbtype, FMODE_Both,
	                        (const char*)filenames[0].u8string().c_str());

	// 10) Re-create filters and SortCaches
	if (res == OK || res == ERROR_NameDataLoss) {
		for (size_t i = 0, n = filters.size(); i < n; i++) {
			filters_.push_back(
			    std::make_pair(filters[i], new Filter(numGames())));
		}
		for (size_t i = 0, n = oldSC.size(); i < n; i++) {
			const std::string& criteria = oldSC[i].first;
			SortCache* sc = SortCache::create(idx, nb_, criteria.c_str());
			if (sc != nullptr) {
				sc->incrRef(oldSC[i].second);
				sortCaches_.emplace_back(criteria, sc);
			}
		}
	}

	return res;
}

/**
 * Retrieve a SortCache object matching the supplied @e criteria.
 * A new SortCache with refCount equal to 0 is created if a suitable object is
 * not found in @e sortCaches_. Objects with refCount <= 0 are destroyed by the
 * @e releaseSortCache function independently from the provided @e criteria
 * argument (implementing a rudimentary garbage collector).
 * @param criteria: the list of fields by which games will be ordered.
 *                  Each field should be followed by '+' to indicate an
 *                  ascending order or by '-' for a descending order.
 * @returns a pointer to a SortCache object in case of success, nullptr otherwise.
 */
SortCache* scidBaseT::getSortCache(const char* criteria) {
	ASSERT(criteria != nullptr);

	for (auto& sortCache : sortCaches_) {
		if (sortCache.first == criteria)
			return sortCache.second;
	}

	SortCache* sc = SortCache::create(idx, getNameBase(), criteria);
	if (sc != nullptr)
		sortCaches_.emplace_back(criteria, sc);

	return sc;
}

void scidBaseT::releaseSortCache(const char* criteria) {
	size_t i = 0;
	while (i < sortCaches_.size()) {
		const char* tmp = sortCaches_[i].first.c_str();
		int decr = std::strcmp(criteria, tmp) ? 0 : -1;
		if (sortCaches_[i].second->incrRef(decr) <= 0) {
			delete sortCaches_[i].second;
			sortCaches_.erase(sortCaches_.begin() + i);
			continue; // do not increment i
		}
		i += 1;
	}
}

bool scidBaseT::createSortCache(const char* criteria) {
	if (auto sc = getSortCache(criteria)) {
		sc->incrRef(1);
		return true;
	}
	return false;
}

size_t scidBaseT::listGames(const char* criteria, size_t start, size_t count,
                            const HFilter& filter, gamenumT* destCont) {
	const SortCache* sc = getSortCache(criteria);
	if (sc == nullptr)
		return 0;

	return sc->select(start, count, filter, destCont);
}

size_t scidBaseT::sortedPosition(const char* criteria, const HFilter& filter,
                                 gamenumT gameId) {
	ASSERT(filter != nullptr && filter->size() <= numGames());

	if (gameId >= numGames() || filter->get(gameId) == 0)
		return INVALID_GAMEID;

	SortCache* sc = getSortCache(criteria);
	if (sc == nullptr)
		return INVALID_GAMEID;

	return sc->sortedPosition(gameId, filter);
}
