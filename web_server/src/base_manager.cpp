#include "base_manager.hpp"

#include "game.h"
#include "game_json.hpp"
#include "matsig.h"
#include "pbook.h"
#include "pgnparse.h"
#include "position.h"
#include "scidbase.h"
#include "searchboard.h"
#include "searchpos.h"
#include <algorithm>
#include <cctype>
#include <chrono>
#include <cmath>
#include <cstring>

// Defined in src/searchindex.cpp (declared without pulling in tkscid.h / tcl.h)
errorT search_index(const scidBaseT* base, HFilter& filter, int argc,
                    const char** argv, const Progress& progress);

namespace scidweb {

namespace {

std::pair<std::string, std::string> splitEcoStr(std::string_view ecoStr) {
	if (ecoStr.empty()) return {"", ""};
	size_t sp = ecoStr.find(' ');
	if (sp == std::string_view::npos) {
		return {std::string(ecoStr), ""};
	}
	std::string code(ecoStr.substr(0, sp));
	std::string_view name = ecoStr.substr(sp + 1);
	if (name.size() >= 2 && name.front() == '"' && name.back() == '"') {
		name = name.substr(1, name.size() - 2);
	}
	return {std::move(code), std::string(name)};
}

std::string fullMoveToUci(const Position& pos, FullMove m) {
	if (!m || m.isNull()) return "";
	simpleMoveT sm;
	if (m.isCastle()) {
		auto side = m.getTo() > m.getFrom() ? KING : QUEEN;
		pos.makeMove(m.getFrom(), m.getFrom(), side, sm);
	} else {
		auto promo = m.isPromo() ? m.getPromo() : INVALID_PIECE;
		pos.makeMove(m.getFrom(), m.getTo(), promo, sm);
	}
	return simpleMoveToUci(pos, sm);
}

bool isValidSortCriteria(const std::string& crit) {
	if (crit.empty() || crit.size() > 30 || (crit.size() % 2) != 0) return false;
	static const std::string validFields = "dyesnwborRmDEWBVCA150iNc";
	for (size_t i = 0; i < crit.size(); i += 2) {
		if (validFields.find(crit[i]) == std::string::npos) return false;
		if (crit[i + 1] != '+' && crit[i + 1] != '-') return false;
	}
	return true;
}

bool globMatchNameIcase(std::string_view text, std::string_view pat) {
	size_t ti = 0, pi = 0;
	size_t starIdx = std::string_view::npos;
	size_t matchTi = 0;
	auto lower = [](char c) {
		return static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
	};

	while (ti < text.size()) {
		if (pi < pat.size() &&
		    (pat[pi] == '?' || lower(pat[pi]) == lower(text[ti]))) {
			++ti;
			++pi;
		} else if (pi < pat.size() && pat[pi] == '*') {
			starIdx = pi++;
			matchTi = ti;
		} else if (starIdx != std::string_view::npos) {
			pi = starIdx + 1;
			ti = ++matchTi;
		} else {
			return false;
		}
	}
	while (pi < pat.size() && pat[pi] == '*') {
		++pi;
	}
	return pi == pat.size();
}

filterOpT parseFilterOp(const std::string& op) {
	std::string up = op;
	std::transform(up.begin(), up.end(), up.begin(), ::toupper);
	if (up == "AND") return FILTEROP_AND;
	if (up == "OR") return FILTEROP_OR;
	return FILTEROP_RESET;
}

std::string sanitizeSession(const std::string& s) {
	return s.empty() ? "default" : s;
}

class CancelProgress : public Progress::Impl {
public:
	CancelProgress(std::shared_ptr<std::atomic<uint64_t>> gen, uint64_t expected)
	    : gen_(std::move(gen)), expected_(expected) {}

	bool report(size_t, size_t, const char*) override {
		return gen_->load(std::memory_order_relaxed) == expected_;
	}

private:
	std::shared_ptr<std::atomic<uint64_t>> gen_;
	uint64_t expected_;
};

nlohmann::json baseSummaryJson(const CatalogDbEntry& meta, int id,
                               const scidBaseT& base) {
	std::string description;
	std::string dbType;
	for (const auto& [k, v] : base.getExtraInfo()) {
		if (std::strcmp(k, "description") == 0) description = v;
		if (std::strcmp(k, "type") == 0) dbType = v;
	}
	return nlohmann::json{
	    {"baseId", id},
	    {"id", meta.id},
	    {"name", meta.name},
	    {"codec", meta.codec},
	    {"sizeBytes", meta.sizeBytes},
	    {"numGames", base.numGames()},
	    {"readOnly", base.isReadOnly()},
	    {"description", description},
	    {"type", dbType},
	};
}

} // namespace

BaseManager::BaseManager(const ServerConfig& config) : config_(config) {
	if (!config_.ecoFile.empty()) {
		// The core takes file names as UTF-8 (a wide string on Windows).
		const std::u8string ecoUtf8 = config_.ecoFile.u8string();
		auto [err, pb] =
		    PBook::ReadEcoFile(reinterpret_cast<const char*>(ecoUtf8.c_str()));
		if (err == OK && pb) {
			ecoBook_ = std::move(pb);
		}
	}
}

BaseManager::~BaseManager() {
	std::lock_guard<std::mutex> lock(poolMu_);
	for (auto& [id, mb] : bases_) {
		std::lock_guard<std::mutex> bLock(mb->mu);
		if (mb->base && mb->base->inUse) {
			mb->base->Close();
		}
	}
	bases_.clear();
}

bool BaseManager::ecoLoaded() const { return ecoBook_ != nullptr; }

size_t BaseManager::openBaseCount() const {
	std::lock_guard<std::mutex> lock(poolMu_);
	return bases_.size();
}

std::vector<CatalogDbEntry> BaseManager::catalog() const {
	return scanDatabases(config_.dbDirs);
}

std::shared_ptr<BaseManager::ManagedBase> BaseManager::getBase(int baseId) {
	std::lock_guard<std::mutex> lock(poolMu_);
	auto it = bases_.find(baseId);
	return (it == bases_.end()) ? nullptr : it->second;
}

std::shared_ptr<std::atomic<uint64_t>>
BaseManager::getTreeGen(const std::string& sessionId, int baseId) {
	std::string key = sanitizeSession(sessionId) + "#" + std::to_string(baseId);
	std::lock_guard<std::mutex> lock(genMu_);
	auto& ptr = treeGens_[key];
	if (!ptr) {
		ptr = std::make_shared<std::atomic<uint64_t>>(0);
	}
	return ptr;
}

nlohmann::json BaseManager::openBase(const std::string& relId,
                                     std::string& errorOut, int& httpStatus) {
	auto entry = resolveDatabase(relId, config_.dbDirs);
	if (!entry) {
		httpStatus = 404;
		errorOut = "Database not found or outside allowed directories: " + relId;
		return nullptr;
	}

	// Return already-open base if canonical path matches
	{
		std::lock_guard<std::mutex> lock(poolMu_);
		auto it = pathToBaseId_.find(entry->fullPath);
		if (it != pathToBaseId_.end()) {
			auto mb = bases_[it->second];
			std::lock_guard<std::mutex> bLock(mb->mu);
			httpStatus = 200;
			return baseSummaryJson(mb->meta, mb->id, *mb->base);
		}
	}

	auto mb = std::make_shared<ManagedBase>();
	mb->meta = *entry;
	mb->base = std::make_unique<scidBaseT>();

	auto t0 = std::chrono::steady_clock::now();
	errorT err = ERROR;
	bool inUse = false;
	if (!config_.readOnly && (entry->codec == "SCID5" || entry->codec == "SCID4")) {
		err = mb->base->open(entry->codec, FMODE_Both, entry->fullPath.c_str());
		inUse = (err == ERROR_FileInUse);
		if (err != OK && err != ERROR_NameDataLoss) {
			// Fall back transparently to read-only (e.g. 0444 reference DBs)
			mb->base = std::make_unique<scidBaseT>();
			err = mb->base->open(entry->codec, FMODE_ReadOnly,
			                     entry->fullPath.c_str());
		}
	} else {
		err = mb->base->open(entry->codec, FMODE_ReadOnly,
		                     entry->fullPath.c_str());
	}
	if (err != OK && err != ERROR_NameDataLoss) {
		if (inUse && err == ERROR_FileOpen) {
			// Another program (scidCommunity, say) has it open for writing.
			// Linux and macOS then still open it read-only; Windows refuses
			// even that, as the core shares an open database for reading only.
			httpStatus = 409;
			errorOut = "The database is open in another program; close it there and try again";
			return nullptr;
		}
		httpStatus = 500;
		errorOut = "Failed to open database (SCID error " + std::to_string(err) + ")";
		return nullptr;
	}
	mb->base->treeCache.CacheResize(config_.treeCacheSize);
	auto elapsedMs = std::chrono::duration_cast<std::chrono::milliseconds>(
	                     std::chrono::steady_clock::now() - t0)
	                     .count();

	int assignedId = 0;
	{
		std::lock_guard<std::mutex> lock(poolMu_);
		// Re-check race if two requests opened same DB concurrently
		auto it = pathToBaseId_.find(entry->fullPath);
		if (it != pathToBaseId_.end()) {
			mb->base->Close();
			auto existing = bases_[it->second];
			std::lock_guard<std::mutex> bLock(existing->mu);
			if (!existing->closed && existing->base) {
				httpStatus = 200;
				return baseSummaryJson(existing->meta, existing->id, *existing->base);
			}
		}
		assignedId = nextBaseId_++;
		mb->id = assignedId;
		pathToBaseId_[entry->fullPath] = assignedId;
		bases_[assignedId] = mb;
	}

	auto res = baseSummaryJson(mb->meta, assignedId, *mb->base);
	res["openMs"] = elapsedMs;
	httpStatus = 200;
	return res;
}

bool BaseManager::closeBase(int baseId, std::string& errorOut) {
	std::shared_ptr<ManagedBase> mb;
	{
		std::lock_guard<std::mutex> lock(poolMu_);
		auto it = bases_.find(baseId);
		if (it == bases_.end()) {
			errorOut = "Base not found";
			return false;
		}
		mb = it->second;
		pathToBaseId_.erase(mb->meta.fullPath);
		bases_.erase(it);
	}
	std::lock_guard<std::mutex> bLock(mb->mu);
	mb->closed = true;
	if (mb->base && mb->base->inUse) {
		mb->base->Close();
	}
	return true;
}

nlohmann::json BaseManager::listOpenBases() {
	std::vector<std::shared_ptr<ManagedBase>> snapshot;
	{
		std::lock_guard<std::mutex> lock(poolMu_);
		for (const auto& [id, mb] : bases_) {
			snapshot.push_back(mb);
		}
	}
	std::sort(snapshot.begin(), snapshot.end(),
	          [](const auto& a, const auto& b) { return a->id < b->id; });

	nlohmann::json arr = nlohmann::json::array();
	for (const auto& mb : snapshot) {
		std::lock_guard<std::mutex> bLock(mb->mu);
		if (mb->closed || !mb->base) continue;
		arr.push_back(baseSummaryJson(mb->meta, mb->id, *mb->base));
	}
	return arr;
}

nlohmann::json BaseManager::listGames(int baseId, const std::string& filterId,
                                      const std::string& sortCriteria,
                                      size_t start, size_t count,
                                      std::string& errorOut, int& httpStatus) {
	auto mb = getBase(baseId);
	if (!mb) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}

	std::string crit = sortCriteria.empty() ? "N+" : sortCriteria;
	if (!isValidSortCriteria(crit)) {
		httpStatus = 400;
		errorOut = "Invalid sort criteria: " + crit;
		return nullptr;
	}
	count = std::min<size_t>(count, 500);

	std::lock_guard<std::mutex> lock(mb->mu);
	if (mb->closed || !mb->base) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}
	std::string fid = filterId.empty() ? "dbfilter" : filterId;
	HFilter filter = mb->base->getFilter(fid);
	if (filter == nullptr) {
		filter = mb->base->getFilter("dbfilter");
		fid = "dbfilter";
	}

	size_t totalMatched = filter->size();

	// Maintain at most 2 non-natural SortCaches per base to bound RAM on 13M+ DBs
	if (crit != "N+" && crit != "N-") {
		auto it = std::find(mb->cachedSorts.begin(), mb->cachedSorts.end(), crit);
		if (it == mb->cachedSorts.end()) {
			while (mb->cachedSorts.size() >= 2) {
				mb->base->releaseSortCache(mb->cachedSorts.front().c_str());
				mb->cachedSorts.pop_front();
			}
			if (mb->base->createSortCache(crit.c_str())) {
				mb->cachedSorts.push_back(crit);
			}
		}
	}

	std::vector<gamenumT> ids(count);
	size_t returned = 0;
	if (start < totalMatched && count > 0) {
		if (crit == "N+" && totalMatched == mb->base->numGames()) {
			returned = std::min(count, totalMatched - start);
			for (size_t i = 0; i < returned; ++i) {
				ids[i] = static_cast<gamenumT>(start + i);
			}
		} else if (crit == "N-" && totalMatched == mb->base->numGames()) {
			returned = std::min(count, totalMatched - start);
			for (size_t i = 0; i < returned; ++i) {
				ids[i] = static_cast<gamenumT>(totalMatched - 1 - (start + i));
			}
		} else {
			returned = mb->base->listGames(crit.c_str(), start, count, filter,
			                               ids.data());
		}
	}

	const NameBase* nb = mb->base->getNameBase();
	nlohmann::json rows = nlohmann::json::array();
	char dateBuf[32] = {};
	char eventDateBuf[32] = {};
	char ecoBuf[16] = {};
	char flagBuf[32] = {};

	for (size_t i = 0; i < returned; ++i) {
		gamenumT gnum = ids[i];
		const IndexEntry* ie = mb->base->getIndexEntry(gnum);
		date_DecodeToString(ie->GetDate(), dateBuf);
		date_DecodeToString(ie->GetEventDate(), eventDateBuf);
		eco_ToExtendedString(ie->GetEcoCode(), ecoBuf);
		std::memset(flagBuf, 0, sizeof(flagBuf));
		ie->GetFlagStr(flagBuf, "WBMENPTKQ!?U123456");
		const eloT welo = ie->GetWhiteElo();
		const eloT belo = ie->GetBlackElo();

		rows.push_back({
		    {"gameNum", gnum + 1},
		    {"white", nb->GetName(NAME_PLAYER, ie->GetWhite())},
		    {"black", nb->GetName(NAME_PLAYER, ie->GetBlack())},
		    {"whiteElo", welo},
		    {"blackElo", belo},
		    {"avgElo", (welo > 0 && belo > 0) ? (welo + belo) / 2 : 0},
		    {"result", RESULT_LONGSTR[ie->GetResult()]},
		    {"date", std::string(dateBuf)},
		    {"eventDate", std::string(eventDateBuf)},
		    {"year", ie->GetYear()},
		    {"eco", std::string(ecoBuf)},
		    {"plyCount", ie->GetNumHalfMoves()},
		    {"event", nb->GetName(NAME_EVENT, ie->GetEvent())},
		    {"site", nb->GetName(NAME_SITE, ie->GetSite())},
		    {"round", nb->GetName(NAME_ROUND, ie->GetRound())},
		    {"flags", std::string(flagBuf)},
		    {"comments", ie->GetCommentCount()},
		    {"variations", ie->GetVariationCount()},
		    {"nags", ie->GetNagCount()},
		    {"endMaterial", std::string(matsig_makeString(ie->GetFinalMatSig()))},
		    {"customStart", ie->GetStartFlag()},
		    {"deleted", ie->GetDeleteFlag()},
		    {"rating", ie->GetRating()},
		});
	}

	httpStatus = 200;
	return nlohmann::json{
	    {"baseId", baseId},
	    {"filterId", fid},
	    {"sort", crit},
	    {"start", start},
	    {"total", mb->base->numGames()},
	    {"matched", totalMatched},
	    {"games", std::move(rows)},
	};
}

nlohmann::json BaseManager::getGame(int baseId, uint32_t gameNum,
                                    std::string& errorOut, int& httpStatus) {
	auto mb = getBase(baseId);
	if (!mb) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}

	std::lock_guard<std::mutex> lock(mb->mu);
	if (mb->closed || !mb->base) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}
	if (gameNum == 0 || gameNum > mb->base->numGames()) {
		httpStatus = 404;
		errorOut = "Game number out of range";
		return nullptr;
	}

	const IndexEntry* ie = mb->base->getIndexEntry(gameNum - 1);
	Game game;
	errorT err = mb->base->getGame(*ie, game);
	if (err != OK) {
		httpStatus = 500;
		errorOut = "Failed to decode game (SCID error " + std::to_string(err) + ")";
		return nullptr;
	}

	auto res = serializeGame(game, ecoBook_.get());
	res["baseId"] = baseId;
	res["gameNum"] = gameNum;
	httpStatus = 200;
	return res;
}

nlohmann::json BaseManager::searchHeader(int baseId,
                                         const std::string& sessionId,
                                         const HeaderSearchQuery& q,
                                         std::string& errorOut,
                                         int& httpStatus) {
	auto mb = getBase(baseId);
	if (!mb) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}

	auto isGlobPattern = [](const std::string& val) -> bool {
		if (val.empty()) return false;
		if (val.size() > 2 && val.front() == '"' && val.back() == '"') {
			return false;
		}
		return val.find_first_of("*?") != std::string::npos;
	};

	struct GlobRule {
		nameT nt;
		bool matchWhiteOrBlack = false;
		std::string pattern;
	};
	std::vector<GlobRule> globRules;
	std::vector<std::string> args;
	auto addNameOrGlob = [&](const std::string& flag, nameT nt,
	                         bool bothSides, const std::string& val) {
		if (val.empty()) return;
		if (isGlobPattern(val)) {
			globRules.push_back(GlobRule{nt, bothSides, val});
		} else {
			args.push_back(flag);
			args.push_back(val);
		}
	};
	auto addArg = [&](const std::string& flag, const std::string& val) {
		if (!val.empty()) {
			args.push_back(flag);
			args.push_back(val);
		}
	};

	addNameOrGlob("-player", NAME_PLAYER, true, q.player);
	addNameOrGlob("-white", NAME_PLAYER, false, q.white);
	addNameOrGlob("-black", NAME_PLAYER, false, q.black);
	addNameOrGlob("-event", NAME_EVENT, false, q.event);
	addNameOrGlob("-site", NAME_SITE, false, q.site);
	addNameOrGlob("-round", NAME_ROUND, false, q.round);
	if (!q.dateMin.empty() || !q.dateMax.empty()) {
		std::string dMin = q.dateMin.empty() ? "0000.00.00" : q.dateMin;
		std::string dMax = q.dateMax.empty() ? "2099.12.31" : q.dateMax;
		addArg("-date", dMin + " " + dMax);
	}
	if (q.eloMin > 0 || q.eloMax > 0) {
		int lo = q.eloMin > 0 ? q.eloMin : 0;
		int hi = q.eloMax > 0 ? q.eloMax : MAX_ELO;
		addArg("-elo", std::to_string(lo) + " " + std::to_string(hi));
	}
	if (q.weloMin > 0 || q.weloMax > 0) {
		int lo = q.weloMin > 0 ? q.weloMin : 0;
		int hi = q.weloMax > 0 ? q.weloMax : MAX_ELO;
		addArg("-welo", std::to_string(lo) + " " + std::to_string(hi));
	}
	if (q.beloMin > 0 || q.beloMax > 0) {
		int lo = q.beloMin > 0 ? q.beloMin : 0;
		int hi = q.beloMax > 0 ? q.beloMax : MAX_ELO;
		addArg("-belo", std::to_string(lo) + " " + std::to_string(hi));
	}
	if (!q.ecoMin.empty() || !q.ecoMax.empty()) {
		std::string eMin = q.ecoMin.empty() ? "A00" : q.ecoMin;
		std::string eMax = q.ecoMax.empty() ? "E99z" : q.ecoMax;
		addArg("-eco", eMin + " " + eMax);
	}
	addArg("-result", q.result);
	addArg("-flag", q.flags);

	std::vector<const char*> argv;
	argv.reserve(args.size());
	for (const auto& s : args) argv.push_back(s.c_str());

	const filterOpT filterOp = parseFilterOp(q.filterOp);
	std::string sess = sanitizeSession(sessionId);
	std::lock_guard<std::mutex> lock(mb->mu);
	if (mb->closed || !mb->base) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}
	auto& fid = mb->sessionHeaderFilters[sess];
	if (fid.empty()) {
		fid = mb->base->newFilter();
	}
	HFilter filter = mb->base->getFilter(fid);

	const std::string tmpFid = mb->base->newFilter();
	struct TempFilterGuard {
		scidBaseT* base;
		std::string name;
		~TempFilterGuard() { base->deleteFilter(name.c_str()); }
	} tmpGuard{mb->base.get(), tmpFid};
	HFilter tmpFilter = mb->base->getFilter(tmpFid);

	auto t0 = std::chrono::steady_clock::now();
	errorT err = OK;
	if (!argv.empty()) {
		err = search_index(mb->base.get(), tmpFilter,
		                   static_cast<int>(argv.size()), argv.data(),
		                   Progress());
	} else {
		tmpFilter->includeAll();
	}

	if (err == OK && !globRules.empty()) {
		const NameBase* nb = mb->base->getNameBase();
		auto compileMask = [&](nameT nt, const std::string& pat) {
			idNumberT count = nb->GetNumNames(nt);
			std::vector<bool> mask(count, false);
			for (idNumberT id = 0; id < count; ++id) {
				const char* nm = nb->GetName(nt, id);
				if (nm && globMatchNameIcase(nm, pat)) {
					mask[id] = true;
				}
			}
			return mask;
		};
		const bool hasPlayerGlob = isGlobPattern(q.player);
		const bool hasWhiteGlob = isGlobPattern(q.white);
		const bool hasBlackGlob = isGlobPattern(q.black);
		const bool hasEventGlob = isGlobPattern(q.event);
		const bool hasSiteGlob = isGlobPattern(q.site);
		const bool hasRoundGlob = isGlobPattern(q.round);
		auto playerMask = hasPlayerGlob ? compileMask(NAME_PLAYER, q.player) : std::vector<bool>{};
		auto whiteMask = hasWhiteGlob ? compileMask(NAME_PLAYER, q.white) : std::vector<bool>{};
		auto blackMask = hasBlackGlob ? compileMask(NAME_PLAYER, q.black) : std::vector<bool>{};
		auto eventMask = hasEventGlob ? compileMask(NAME_EVENT, q.event) : std::vector<bool>{};
		auto siteMask = hasSiteGlob ? compileMask(NAME_SITE, q.site) : std::vector<bool>{};
		auto roundMask = hasRoundGlob ? compileMask(NAME_ROUND, q.round) : std::vector<bool>{};

		std::vector<gamenumT> toClear;
		for (gamenumT gnum : tmpFilter) {
			const IndexEntry* ie = mb->base->getIndexEntry(gnum);
			bool keep = true;
			if (hasPlayerGlob &&
			    !playerMask[ie->GetWhite()] && !playerMask[ie->GetBlack()]) {
				keep = false;
			}
			if (keep && hasWhiteGlob && !whiteMask[ie->GetWhite()]) keep = false;
			if (keep && hasBlackGlob && !blackMask[ie->GetBlack()]) keep = false;
			if (keep && hasEventGlob && !eventMask[ie->GetEvent()]) keep = false;
			if (keep && hasSiteGlob && !siteMask[ie->GetSite()]) keep = false;
			if (keep && hasRoundGlob && !roundMask[ie->GetRound()]) keep = false;
			if (!keep) toClear.push_back(gnum);
		}
		for (gamenumT gnum : toClear) {
			tmpFilter.set(gnum, 0);
		}
	}

	if (err == OK) {
		switch (filterOp) {
		case FILTEROP_RESET:
			filter.copyFrom(tmpFilter);
			break;
		case FILTEROP_AND:
			filter.andWith(tmpFilter);
			break;
		case FILTEROP_OR:
			filter.orWith(tmpFilter);
			break;
		}
	}

	auto elapsedMs = std::chrono::duration_cast<std::chrono::milliseconds>(
	                     std::chrono::steady_clock::now() - t0)
	                     .count();

	if (err != OK) {
		httpStatus = 500;
		errorOut = "Header search failed (SCID error " + std::to_string(err) + ")";
		return nullptr;
	}

	httpStatus = 200;
	return nlohmann::json{
	    {"baseId", baseId},
	    {"filterId", fid},
	    {"matched", filter->size()},
	    {"total", mb->base->numGames()},
	    {"elapsedMs", elapsedMs},
	};
}

namespace {

bool parsePatternSpec(const MaterialPatternSpec& spec, patternT& out) {
	out.pieceMatch = EMPTY;
	out.rankMatch = NO_RANK;
	out.fyleMatch = NO_FYLE;
	out.flag = spec.exclude ? 0 : 1;

	std::string p = spec.piece;
	std::transform(p.begin(), p.end(), p.begin(), ::tolower);
	if (p == "wk") out.pieceMatch = WK;
	else if (p == "wq") out.pieceMatch = WQ;
	else if (p == "wr") out.pieceMatch = WR;
	else if (p == "wb") out.pieceMatch = WB;
	else if (p == "wn") out.pieceMatch = WN;
	else if (p == "wp") out.pieceMatch = WP;
	else if (p == "bk") out.pieceMatch = BK;
	else if (p == "bq") out.pieceMatch = BQ;
	else if (p == "br") out.pieceMatch = BR;
	else if (p == "bb") out.pieceMatch = BB;
	else if (p == "bn") out.pieceMatch = BN;
	else if (p == "bp") out.pieceMatch = BP;
	else return false;

	if (!spec.file.empty() && spec.file != "?" && spec.file != "*") {
		char f = static_cast<char>(std::tolower(static_cast<unsigned char>(spec.file[0])));
		if (f < 'a' || f > 'h') return false;
		out.fyleMatch = static_cast<fyleT>(f - 'a');
	}
	if (!spec.rank.empty() && spec.rank != "?" && spec.rank != "*") {
		char r = spec.rank[0];
		if (r < '1' || r > '8') return false;
		out.rankMatch = static_cast<rankT>(r - '1');
	}
	return true;
}

patternT flippedPattern(patternT p) {
	if (p.rankMatch != NO_RANK) {
		p.rankMatch = static_cast<rankT>(RANK_8 - p.rankMatch);
	}
	p.pieceMatch = PIECE_FLIP[p.pieceMatch];
	return p;
}

} // namespace

nlohmann::json BaseManager::searchPosition(int baseId,
                                           const std::string& sessionId,
                                           const PositionSearchQuery& q,
                                           std::string& errorOut,
                                           int& httpStatus) {
	auto mb = getBase(baseId);
	if (!mb) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}

	Position pos;
	if (pos.ReadFromFEN(q.fen.c_str()) != OK) {
		httpStatus = 400;
		errorOut = "Invalid FEN";
		return nullptr;
	}

	bool useHpSigSpeedup = false;
	gameExactMatchT searchType = GAME_EXACT_MATCH_Exact;
	std::string st = q.searchType;
	std::transform(st.begin(), st.end(), st.begin(), ::tolower);
	if (st.empty() || st == "exact") {
		searchType = GAME_EXACT_MATCH_Exact;
		useHpSigSpeedup = true;
	} else if (st == "pawns") {
		searchType = GAME_EXACT_MATCH_Pawns;
		useHpSigSpeedup = true;
	} else if (st == "files" || st == "fyles") {
		searchType = GAME_EXACT_MATCH_Fyles;
	} else if (st == "material") {
		searchType = GAME_EXACT_MATCH_Material;
	} else {
		httpStatus = 400;
		errorOut = "Invalid searchType: " + q.searchType;
		return nullptr;
	}

	filterOpT filterOp = parseFilterOp(q.filterOp);
	std::string sess = sanitizeSession(sessionId);
	std::lock_guard<std::mutex> lock(mb->mu);
	if (mb->closed || !mb->base) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}
	auto& fid = mb->sessionHeaderFilters[sess];
	if (fid.empty()) {
		fid = mb->base->newFilter();
	}
	HFilter filter = mb->base->getFilter(fid);

	auto t0 = std::chrono::steady_clock::now();

	if (filterOp == FILTEROP_RESET) {
		filter->includeAll();
		filterOp = FILTEROP_AND;
	}

	const gamenumT n = mb->base->numGames();
	std::vector<gamenumT> candidates;
	if (filterOp == FILTEROP_AND) {
		candidates.reserve(filter->size());
		for (gamenumT gnum : filter) {
			candidates.push_back(gnum);
		}
	} else {
		candidates.reserve(n - filter->size());
		for (gamenumT gnum = 0; gnum < n; ++gnum) {
			if (filter.get(gnum) == 0) {
				candidates.push_back(gnum);
			}
		}
	}

	BoardSearchOptions boardOptions;
	boardOptions.matchType = searchType;
	boardOptions.ignoreColors = q.ignoreColors;
	boardOptions.searchInVariations = q.inVariations;
	boardOptions.useIndexOptimizations = useHpSigSpeedup;

	BoardSearchResult search =
	    boardSearch(*mb->base, candidates, {pos}, boardOptions, Progress());
	if (search.readError) {
		httpStatus = 500;
		errorOut = "Error reading game file during position search";
		return nullptr;
	}

	for (size_t i = 0; i < candidates.size(); ++i) {
		const uint8_t ply = search.ply[i];
		if (filterOp == FILTEROP_AND) {
			filter.set(candidates[i], ply);
		} else if (ply != 0) {
			filter.set(candidates[i], ply);
		}
	}

	auto elapsedMs = std::chrono::duration_cast<std::chrono::milliseconds>(
	                     std::chrono::steady_clock::now() - t0)
	                     .count();
	httpStatus = 200;
	return nlohmann::json{
	    {"baseId", baseId},
	    {"filterId", fid},
	    {"matched", filter->size()},
	    {"total", mb->base->numGames()},
	    {"elapsedMs", elapsedMs},
	};
}

nlohmann::json BaseManager::searchMaterial(int baseId,
                                           const std::string& sessionId,
                                           const MaterialSearchQuery& q,
                                           std::string& errorOut,
                                           int& httpStatus) {
	auto mb = getBase(baseId);
	if (!mb) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}

	auto clampByte = [](int v, int lo, int hi) -> byte {
		return static_cast<byte>(std::clamp(v, lo, hi));
	};

	byte minC[MAX_PIECE_TYPES] = {0};
	byte maxC[MAX_PIECE_TYPES] = {0};
	byte minFlip[MAX_PIECE_TYPES] = {0};
	byte maxFlip[MAX_PIECE_TYPES] = {0};

	minC[WQ] = clampByte(q.wqMin, 0, 9);
	maxC[WQ] = std::max(minC[WQ], clampByte(q.wqMax, 0, 9));
	minC[BQ] = clampByte(q.bqMin, 0, 9);
	maxC[BQ] = std::max(minC[BQ], clampByte(q.bqMax, 0, 9));
	minC[WR] = clampByte(q.wrMin, 0, 10);
	maxC[WR] = std::max(minC[WR], clampByte(q.wrMax, 0, 10));
	minC[BR] = clampByte(q.brMin, 0, 10);
	maxC[BR] = std::max(minC[BR], clampByte(q.brMax, 0, 10));
	minC[WB] = clampByte(q.wbMin, 0, 10);
	maxC[WB] = std::max(minC[WB], clampByte(q.wbMax, 0, 10));
	minC[BB] = clampByte(q.bbMin, 0, 10);
	maxC[BB] = std::max(minC[BB], clampByte(q.bbMax, 0, 10));
	minC[WN] = clampByte(q.wnMin, 0, 10);
	maxC[WN] = std::max(minC[WN], clampByte(q.wnMax, 0, 10));
	minC[BN] = clampByte(q.bnMin, 0, 10);
	maxC[BN] = std::max(minC[BN], clampByte(q.bnMax, 0, 10));
	minC[WP] = clampByte(q.wpMin, 0, 8);
	maxC[WP] = std::max(minC[WP], clampByte(q.wpMax, 0, 8));
	minC[BP] = clampByte(q.bpMin, 0, 8);
	maxC[BP] = std::max(minC[BP], clampByte(q.bpMax, 0, 8));

	minC[WM] = static_cast<byte>(std::min<int>(20, minC[WB] + minC[WN]));
	maxC[WM] = static_cast<byte>(std::min<int>(20, maxC[WB] + maxC[WN]));
	minC[BM] = static_cast<byte>(std::min<int>(20, minC[BB] + minC[BN]));
	maxC[BM] = static_cast<byte>(std::min<int>(20, maxC[BB] + maxC[BN]));

	if (q.ignoreColors) {
		minFlip[WQ] = minC[BQ]; maxFlip[WQ] = maxC[BQ];
		minFlip[WR] = minC[BR]; maxFlip[WR] = maxC[BR];
		minFlip[WB] = minC[BB]; maxFlip[WB] = maxC[BB];
		minFlip[WN] = minC[BN]; maxFlip[WN] = maxC[BN];
		minFlip[WP] = minC[BP]; maxFlip[WP] = maxC[BP];
		minFlip[WM] = minC[BM]; maxFlip[WM] = maxC[BM];
		minFlip[BQ] = minC[WQ]; maxFlip[BQ] = maxC[WQ];
		minFlip[BR] = minC[WR]; maxFlip[BR] = maxC[WR];
		minFlip[BB] = minC[WB]; maxFlip[BB] = maxC[WB];
		minFlip[BN] = minC[WN]; maxFlip[BN] = maxC[WN];
		minFlip[BP] = minC[WP]; maxFlip[BP] = maxC[WP];
		minFlip[BM] = minC[WM]; maxFlip[BM] = maxC[WM];
	}

	bool oppBishops = true;
	bool sameBishops = true;
	std::string bish = q.bishops;
	std::transform(bish.begin(), bish.end(), bish.begin(), ::tolower);
	if (bish == "same") {
		oppBishops = false;
		sameBishops = true;
	} else if (bish == "opposite") {
		oppBishops = true;
		sameBishops = false;
	}

	int minDiff = std::min(q.diffMin, q.diffMax);
	int maxDiff = std::max(q.diffMin, q.diffMax);
	int minMove = std::max(0, q.minMove);
	int maxMove = std::max(minMove, q.maxMove);
	int minPly = minMove > 0 ? (minMove * 2 - 1) : 0;
	int maxPly = maxMove * 2;
	int matchLength = std::max(1, q.matchLength);

	uint hpExcludeMask = HPSIG_Empty;
	uint hpExMaskFlip = HPSIG_Empty;
	std::vector<patternT> patt;
	std::vector<patternT> flipPatt;
	for (const auto& spec : q.patterns) {
		patternT p{};
		if (!parsePatternSpec(spec, p)) {
			httpStatus = 400;
			errorOut = "Invalid material pattern: " + spec.piece;
			return nullptr;
		}
		if (!p.flag && piece_Type(p.pieceMatch) == PAWN &&
		    p.rankMatch == NO_RANK && p.fyleMatch != NO_FYLE) {
			colorT col = piece_Color(p.pieceMatch);
			colorT flipCol = (col == WHITE ? BLACK : WHITE);
			hpExcludeMask = hpSig_AddPawn(hpExcludeMask, col, p.fyleMatch);
			hpExMaskFlip = hpSig_AddPawn(hpExMaskFlip, flipCol, p.fyleMatch);
		}
		patt.push_back(p);
		flipPatt.push_back(flippedPattern(p));
	}

	bool checkMsig = !(maxC[WQ] > 3 || maxC[BQ] > 3 || maxC[WR] > 3 ||
	                   maxC[BR] > 3 || maxC[WB] > 3 || maxC[BB] > 3 ||
	                   maxC[WN] > 3 || maxC[BN] > 3);
	matSigT msig = checkMsig ? matsig_Make(maxC) : 0;
	matSigT msigFlip = checkMsig ? MATSIG_FlipColor(msig) : 0;

	filterOpT filterOp = parseFilterOp(q.filterOp);
	std::string sess = sanitizeSession(sessionId);
	std::lock_guard<std::mutex> lock(mb->mu);
	if (mb->closed || !mb->base) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}
	auto& fid = mb->sessionHeaderFilters[sess];
	if (fid.empty()) {
		fid = mb->base->newFilter();
	}
	HFilter filter = mb->base->getFilter(fid);

	auto t0 = std::chrono::steady_clock::now();
	if (filterOp == FILTEROP_RESET) {
		filter->includeAll();
		filterOp = FILTEROP_AND;
	}

	Game tmpGame;
	const gamenumT n = mb->base->numGames();
	for (gamenumT gnum = 0; gnum < n; ++gnum) {
		if (filterOp == FILTEROP_AND) {
			if (filter.get(gnum) == 0) continue;
		} else {
			if (filter.get(gnum) != 0) continue;
			filter.set(gnum, 1);
		}

		const IndexEntry* ie = mb->base->getIndexEntry(gnum);
		if (ie->GetLength() == 0) {
			filter.set(gnum, 0);
			continue;
		}
		if (static_cast<int>(ie->GetNumHalfMoves()) < minMove &&
		    !ie->GetStartFlag()) {
			filter.set(gnum, 0);
			continue;
		}

		bool possibleMatch = true;
		bool possibleFlip = q.ignoreColors;

		if (checkMsig &&
		    !matsig_isReachable(msig, ie->GetFinalMatSig(),
		                        ie->GetPromotionsFlag(),
		                        ie->GetUnderPromoFlag())) {
			possibleMatch = false;
		}
		if (possibleFlip && checkMsig &&
		    !matsig_isReachable(msigFlip, ie->GetFinalMatSig(),
		                        ie->GetPromotionsFlag(),
		                        ie->GetUnderPromoFlag())) {
			possibleFlip = false;
		}
		if (possibleMatch && hpExcludeMask != HPSIG_Empty) {
			if ((hpSig_Final(ie->GetHomePawnData()) & hpExcludeMask) != 0) {
				possibleMatch = false;
			}
		}
		if (possibleFlip && hpExMaskFlip != HPSIG_Empty) {
			if ((hpSig_Final(ie->GetHomePawnData()) & hpExMaskFlip) != 0) {
				possibleFlip = false;
			}
		}
		if (!possibleMatch && !possibleFlip) {
			filter.set(gnum, 0);
			continue;
		}

		auto bbuf = mb->base->getGame(*ie);
		if (!bbuf) {
			filter.set(gnum, 0);
			continue;
		}

		bool hasPromo = ie->GetPromotionsFlag() || ie->GetUnderPromoFlag();
		bool matched = false;
		if (possibleMatch) {
			auto clone = bbuf;
			matched = tmpGame.MaterialMatch(
			    hasPromo, clone, minC, maxC, patt.data(), patt.size(), minPly,
			    maxPly, matchLength, oppBishops, sameBishops, minDiff, maxDiff);
		}
		if (!matched && possibleFlip) {
			matched = tmpGame.MaterialMatch(
			    hasPromo, bbuf, minFlip, maxFlip, flipPatt.data(),
			    flipPatt.size(), minPly, maxPly, matchLength, oppBishops,
			    sameBishops, minDiff, maxDiff);
		}

		if (matched) {
			uint plyOfMatch = tmpGame.GetCurrentPly() + 1 -
			                  static_cast<uint>(matchLength);
			byte b = static_cast<byte>(plyOfMatch + 1 > 255 ? 255 : plyOfMatch + 1);
			if (b == 0) b = 1;
			filter.set(gnum, b);
		} else {
			filter.set(gnum, 0);
		}
	}

	auto elapsedMs = std::chrono::duration_cast<std::chrono::milliseconds>(
	                     std::chrono::steady_clock::now() - t0)
	                     .count();
	httpStatus = 200;
	return nlohmann::json{
	    {"baseId", baseId},
	    {"filterId", fid},
	    {"matched", filter->size()},
	    {"total", mb->base->numGames()},
	    {"elapsedMs", elapsedMs},
	};
}

nlohmann::json BaseManager::saveGame(int baseId, uint32_t gameNum,
                                     const std::string& pgn,
                                     std::string& errorOut, int& httpStatus) {
	auto mb = getBase(baseId);
	if (!mb) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}
	if (pgn.empty()) {
		httpStatus = 400;
		errorOut = "Empty PGN payload";
		return nullptr;
	}

	std::lock_guard<std::mutex> lock(mb->mu);
	if (mb->closed || !mb->base) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}
	if (mb->base->isReadOnly()) {
		httpStatus = 403;
		errorOut = "Database is read-only";
		return nullptr;
	}

	gamenumT replacedId = INVALID_GAMEID;
	if (gameNum > 0) {
		if (gameNum > mb->base->numGames()) {
			httpStatus = 404;
			errorOut = "Game number out of range";
			return nullptr;
		}
		replacedId = gameNum - 1;
	}

	Game game;
	game.Clear();
	PgnParseLog parseLog;
	if (!pgnParseGame(pgn.data(), pgn.size(), game, parseLog)) {
		httpStatus = 400;
		errorOut = "Invalid PGN: " + parseLog.log;
		return nullptr;
	}

	errorT err = mb->base->saveGame(&game, replacedId);
	if (err != OK) {
		httpStatus = 500;
		errorOut = "Failed to save game (SCID error " + std::to_string(err) + ")";
		return nullptr;
	}

	uint32_t savedNum = (replacedId == INVALID_GAMEID)
	                        ? static_cast<uint32_t>(mb->base->numGames())
	                        : gameNum;

	// Re-decode from disk/index so returned JSON reflects canonical SCID state
	Game canonicalGame;
	const IndexEntry* ie = mb->base->getIndexEntry(savedNum - 1);
	Game& gameToSerialize =
	    (mb->base->getGame(*ie, canonicalGame) == OK) ? canonicalGame : game;

	auto gameJson = serializeGame(gameToSerialize, ecoBook_.get());
	gameJson["baseId"] = baseId;
	gameJson["gameNum"] = savedNum;

	httpStatus = 200;
	return nlohmann::json{
	    {"baseId", baseId},
	    {"gameNum", savedNum},
	    {"numGames", mb->base->numGames()},
	    {"replaced", replacedId != INVALID_GAMEID},
	    {"game", std::move(gameJson)},
	};
}

nlohmann::json BaseManager::resetFilter(int baseId,
                                        const std::string& sessionId,
                                        std::string& errorOut,
                                        int& httpStatus) {
	auto mb = getBase(baseId);
	if (!mb) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}

	std::string sess = sanitizeSession(sessionId);
	std::lock_guard<std::mutex> lock(mb->mu);
	if (mb->closed || !mb->base) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}
	auto it = mb->sessionHeaderFilters.find(sess);
	if (it != mb->sessionHeaderFilters.end()) {
		HFilter f = mb->base->getFilter(it->second);
		if (f != nullptr) {
			f->includeAll();
		}
	}
	httpStatus = 200;
	return nlohmann::json{
	    {"baseId", baseId},
	    {"filterId", "dbfilter"},
	    {"matched", mb->base->numGames()},
	    {"total", mb->base->numGames()},
	};
}

nlohmann::json BaseManager::queryTree(int baseId, const std::string& fen,
                                      const std::string& sessionId,
                                      uint64_t reqId,
                                      const std::string& headerFilterId,
                                      const std::string& sortBy,
                                      bool applyToFilter, std::string& errorOut,
                                      int& httpStatus) {
	auto mb = getBase(baseId);
	if (!mb) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}

	Position pos;
	if (pos.ReadFromFEN(fen.c_str()) != OK) {
		httpStatus = 400;
		errorOut = "Invalid FEN";
		return nullptr;
	}

	std::string sess = sanitizeSession(sessionId);
	auto genPtr = getTreeGen(sess, baseId);
	uint64_t myGen = reqId ? reqId : (genPtr->fetch_add(1, std::memory_order_relaxed) + 1);
	// Always store the latest requested generation so older in-flight scans cancel
	uint64_t prev = genPtr->load(std::memory_order_relaxed);
	while (myGen > prev && !genPtr->compare_exchange_weak(prev, myGen, std::memory_order_relaxed)) {
	}
	if (myGen < prev) {
		httpStatus = 200;
		return nlohmann::json{{"cancelled", true}, {"reqId", myGen}};
	}

	auto t0 = std::chrono::steady_clock::now();
	std::lock_guard<std::mutex> lock(mb->mu);
	if (mb->closed || !mb->base) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}

	// Re-check after acquiring mutex in case a newer request superseded us while waiting
	if (genPtr->load(std::memory_order_relaxed) != myGen) {
		httpStatus = 200;
		return nlohmann::json{{"cancelled", true}, {"reqId", myGen}};
	}

	HFilter baseTreeFilter(mb->base->treeFilter);
	bool cached = mb->base->treeCache.cacheRestore(pos, *mb->base->treeFilter);
	if (!cached) {
		Progress progress(new CancelProgress(genPtr, myGen));
		SearchPos sp(pos);
		bool completed = sp.setFilter(*mb->base, baseTreeFilter, progress);
		if (!completed) {
			httpStatus = 200;
			return nlohmann::json{{"cancelled", true}, {"reqId", myGen}};
		}
		mb->base->treeCache.cacheAdd(pos, *mb->base->treeFilter);
	}

	// Compose with optional header filter: main=headerFilter, mask="tree" so
	// HFilter::get() returns the exact ply stored in treeFilter!
	std::string effectiveFilterId = "tree";
	if (!headerFilterId.empty() && headerFilterId != "dbfilter") {
		std::string composed = mb->base->composeFilter(headerFilterId, "tree");
		if (!composed.empty()) {
			effectiveFilterId = composed;
		}
	}
	HFilter effectiveFilter = mb->base->getFilter(effectiveFilterId);
	auto tree = mb->base->getTreeStat(effectiveFilter);

	std::string returnedFilterId;
	if (applyToFilter) {
		auto& sfid = mb->sessionTreeFilters[sess];
		if (sfid.empty()) {
			sfid = mb->base->newFilter();
		}
		HFilter snap = mb->base->getFilter(sfid);
		snap->clear();
		for (gamenumT g : effectiveFilter) {
			snap.set(g, effectiveFilter.get(g));
		}
		returnedFilterId = sfid;
	}

	if (sortBy == "score") {
		bool whiteToMove = (pos.GetToMove() == WHITE);
		std::sort(tree.begin(), tree.end(), [&](const auto& a, const auto& b) {
			return whiteToMove ? (a.score() > b.score()) : (a.score() < b.score());
		});
	} else if (sortBy == "alpha") {
		std::sort(tree.begin(), tree.end(), [](const auto& a, const auto& b) {
			FullMove ma = !a.moves.empty() ? a.moves[0] : FullMove();
			FullMove mbMove = !b.moves.empty() ? b.moves[0] : FullMove();
			std::string sa = ma ? ma.getSAN() : "[end]";
			std::string sb = mbMove ? mbMove.getSAN() : "[end]";
			return sa < sb;
		});
	}

	uint64_t totalGames = 0;
	uint64_t sumWhiteWins = 0;
	uint64_t sumDraws = 0;
	uint64_t sumBlackWins = 0;
	double eloWeightSum = 0.0;
	uint64_t eloWeightCnt = 0;
	for (const auto& node : tree) {
		totalGames += node.freq[0];
		sumWhiteWins += node.freq[RESULT_White];
		sumDraws += node.freq[RESULT_Draw];
		sumBlackWins += node.freq[RESULT_Black];
		if (node.eloCount > 0) {
			const auto eloSum = (!node.moves.empty() && node.moves[0].getColor() == WHITE)
			                        ? node.eloWhiteSum
			                        : node.eloBlackSum;
			eloWeightSum += static_cast<double>(eloSum);
			eloWeightCnt += node.eloCount;
		}
	}

	// Collect top 12 highest-rated games reaching this position (index-only, zero decodes)
	struct TopCandidate {
		gamenumT gnum;
		int scoreElo;
		dateT date;
		int ply;
	};
	constexpr size_t kMaxTopGames = 12;
	std::vector<TopCandidate> topCands;
	topCands.reserve(kMaxTopGames + 1);
	auto betterCand = [](const TopCandidate& a, const TopCandidate& b) {
		if (a.scoreElo != b.scoreElo) return a.scoreElo > b.scoreElo;
		if (a.date != b.date) return a.date > b.date;
		return a.gnum > b.gnum;
	};
	for (gamenumT g : effectiveFilter) {
		const IndexEntry* ie = mb->base->getIndexEntry(g);
		int we = ie->GetWhiteElo();
		int be = ie->GetBlackElo();
		int scoreElo = (we > 0 && be > 0) ? (we + be) : std::max(we, be);
		dateT dt = ie->GetDate();
		byte rawPly = effectiveFilter.get(g);
		int ply = rawPly > 0 ? static_cast<int>(rawPly) - 1 : 0;
		TopCandidate cand{g, scoreElo, dt, ply};
		if (topCands.size() < kMaxTopGames) {
			topCands.push_back(cand);
			if (topCands.size() == kMaxTopGames) {
				std::sort(topCands.begin(), topCands.end(), betterCand);
			}
		} else if (betterCand(cand, topCands.back())) {
			auto posIt = std::upper_bound(topCands.begin(), topCands.end(), cand, betterCand);
			topCands.insert(posIt, cand);
			topCands.pop_back();
		}
	}
	if (topCands.size() < kMaxTopGames) {
		std::sort(topCands.begin(), topCands.end(), betterCand);
	}

	const NameBase* nb = mb->base->getNameBase();
	nlohmann::json topGamesJson = nlohmann::json::array();
	char dateBuf[32] = {};
	char ecoBuf[16] = {};
	for (const auto& c : topCands) {
		const IndexEntry* ie = mb->base->getIndexEntry(c.gnum);
		date_DecodeToString(ie->GetDate(), dateBuf);
		eco_ToExtendedString(ie->GetEcoCode(), ecoBuf);
		topGamesJson.push_back({
		    {"gameNum", c.gnum + 1},
		    {"white", nb->GetName(NAME_PLAYER, ie->GetWhite())},
		    {"black", nb->GetName(NAME_PLAYER, ie->GetBlack())},
		    {"whiteElo", ie->GetWhiteElo()},
		    {"blackElo", ie->GetBlackElo()},
		    {"result", RESULT_LONGSTR[ie->GetResult()]},
		    {"date", std::string(dateBuf)},
		    {"eco", std::string(ecoBuf)},
		    {"event", nb->GetName(NAME_EVENT, ie->GetEvent())},
		    {"ply", c.ply},
		});
	}

	uint64_t decidedTotal = sumWhiteWins + sumDraws + sumBlackWins;
	double summaryScoreWhite =
	    decidedTotal > 0
	        ? std::round((100.0 * (sumWhiteWins + 0.5 * sumDraws) / decidedTotal) * 10.0) / 10.0
	        : 0.0;
	int summaryAvgElo =
	    eloWeightCnt > 0 ? static_cast<int>(std::lround(eloWeightSum / eloWeightCnt)) : 0;

	nlohmann::json movesJson = nlohmann::json::array();
	for (const auto& node : tree) {
		FullMove move = !node.moves.empty() ? node.moves[0] : FullMove();
		std::string san = move ? move.getSAN() : "[end]";
		std::string uci = fullMoveToUci(pos, move);

		std::string moveEco;
		if (ecoBook_ && move && !move.isNull()) {
			Position nextPos = pos;
			simpleMoveT sm;
			if (move.isCastle()) {
				auto side = move.getTo() > move.getFrom() ? KING : QUEEN;
				nextPos.makeMove(move.getFrom(), move.getFrom(), side, sm);
			} else {
				auto promo = move.isPromo() ? move.getPromo() : INVALID_PIECE;
				nextPos.makeMove(move.getFrom(), move.getTo(), promo, sm);
			}
			nextPos.DoSimpleMove(sm);
			auto [c, _] = splitEcoStr(ecoBook_->findECOstr(&nextPos));
			moveEco = std::move(c);
		}

		double pct = totalGames > 0 ? (100.0 * node.freq[0] / totalGames) : 0.0;
		movesJson.push_back({
		    {"san", san},
		    {"uci", uci},
		    {"count", node.freq[0]},
		    {"whiteWins", node.freq[RESULT_White]},
		    {"draws", node.freq[RESULT_Draw]},
		    {"blackWins", node.freq[RESULT_Black]},
		    {"pct", std::round(pct * 10.0) / 10.0},
		    {"scoreWhite", node.score() / 10.0},
		    {"drawPct", std::round(node.percDraws() * 10.0) / 10.0},
		    {"avgElo", static_cast<int>(std::lround(node.avgElo()))},
		    {"perfElo", static_cast<int>(std::lround(node.eloPerformance()))},
		    {"avgYear", static_cast<int>(std::lround(node.avgYear()))},
		    {"eco", moveEco},
		});
	}

	std::string posEco, posEcoName;
	if (ecoBook_) {
		Position tmp = pos;
		std::tie(posEco, posEcoName) = splitEcoStr(ecoBook_->findECOstr(&tmp));
	}

	auto elapsedMs = std::chrono::duration_cast<std::chrono::milliseconds>(
	                     std::chrono::steady_clock::now() - t0)
	                     .count();

	httpStatus = 200;
	return nlohmann::json{
	    {"baseId", baseId},
	    {"cancelled", false},
	    {"reqId", myGen},
	    {"cached", cached},
	    {"elapsedMs", elapsedMs},
	    {"totalGames", totalGames},
	    {"summary",
	     {
	         {"whiteWins", sumWhiteWins},
	         {"draws", sumDraws},
	         {"blackWins", sumBlackWins},
	         {"scoreWhite", summaryScoreWhite},
	         {"avgElo", summaryAvgElo},
	     }},
	    {"eco", posEco},
	    {"ecoName", posEcoName},
	    {"treeFilterId", returnedFilterId},
	    {"moves", std::move(movesJson)},
	    {"topGames", std::move(topGamesJson)},
	};
}

nlohmann::json BaseManager::lookupEco(const std::string& fen,
                                      std::string& errorOut) const {
	Position pos;
	if (pos.ReadFromFEN(fen.c_str()) != OK) {
		errorOut = "Invalid FEN";
		return nullptr;
	}
	std::string code, name;
	if (ecoBook_) {
		std::tie(code, name) = splitEcoStr(ecoBook_->findECOstr(&pos));
	}
	return nlohmann::json{
	    {"eco", code},
	    {"name", name},
	};
}

namespace {

bool startsWithIcase(std::string_view text, std::string_view prefix) {
	if (prefix.size() > text.size()) return false;
	for (size_t i = 0; i < prefix.size(); ++i) {
		if (std::tolower(static_cast<unsigned char>(text[i])) !=
		    std::tolower(static_cast<unsigned char>(prefix[i]))) {
			return false;
		}
	}
	return true;
}

} // namespace

nlohmann::json BaseManager::suggestNames(int baseId, const std::string& type,
                                         const std::string& query, size_t limit,
                                         std::string& errorOut,
                                         int& httpStatus) {
	auto mb = getBase(baseId);
	if (!mb) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}

	std::string t = type;
	std::transform(t.begin(), t.end(), t.begin(), ::tolower);
	nameT nt = NAME_PLAYER;
	if (t.empty() || t == "player" || t == "white" || t == "black") {
		nt = NAME_PLAYER;
		t = "player";
	} else if (t == "event") {
		nt = NAME_EVENT;
	} else if (t == "site") {
		nt = NAME_SITE;
	} else if (t == "round") {
		nt = NAME_ROUND;
	} else {
		httpStatus = 400;
		errorOut = "Invalid name type: " + type;
		return nullptr;
	}

	limit = std::clamp<size_t>(limit, 1, 50);

	// Trim whitespace and optional outer quotes for suggestion matching
	std::string q = query;
	auto isSpace = [](unsigned char ch) { return std::isspace(ch) != 0; };
	while (!q.empty() && isSpace(static_cast<unsigned char>(q.front()))) q.erase(q.begin());
	while (!q.empty() && isSpace(static_cast<unsigned char>(q.back()))) q.pop_back();
	if (q.size() >= 2 && q.front() == '"' && q.back() == '"') {
		q = q.substr(1, q.size() - 2);
	}
	const bool useGlob = (q.find_first_of("*?") != std::string::npos);

	std::lock_guard<std::mutex> lock(mb->mu);
	if (mb->closed || !mb->base) {
		httpStatus = 404;
		errorOut = "Base not found";
		return nullptr;
	}
	const NameBase* nb = mb->base->getNameBase();
	const idNumberT n = nb->GetNumNames(nt);

	struct NameCand {
		int tier; // 0 = exact/prefix/glob match, 1 = substring match
		uint freq;
		const char* name;
	};
	auto better = [](const NameCand& a, const NameCand& b) {
		if (a.tier != b.tier) return a.tier < b.tier;
		if (a.freq != b.freq) return a.freq > b.freq;
		return std::strcmp(a.name, b.name) < 0;
	};

	std::vector<NameCand> best;
	best.reserve(limit + 1);

	for (idNumberT id = 0; id < n; ++id) {
		const char* name = nb->GetName(nt, id);
		if (!name || name[0] == '\0') continue;

		int tier = -1;
		if (q.empty()) {
			tier = 0;
		} else if (useGlob) {
			if (globMatchNameIcase(name, q)) tier = 0;
		} else if (startsWithIcase(name, q)) {
			tier = 0;
		} else if (strAlphaContains(name, q.c_str())) {
			tier = 1;
		}
		if (tier < 0) continue;

		uint freq = mb->base->getNameFreq(nt, id);
		if (freq == 0) continue;

		NameCand cand{tier, freq, name};
		if (best.size() < limit) {
			best.push_back(cand);
			if (best.size() == limit) {
				std::sort(best.begin(), best.end(), better);
			}
		} else if (better(cand, best.back())) {
			auto it = std::upper_bound(best.begin(), best.end(), cand, better);
			best.insert(it, cand);
			best.pop_back();
		}
	}
	if (best.size() < limit) {
		std::sort(best.begin(), best.end(), better);
	}

	nlohmann::json matches = nlohmann::json::array();
	for (const auto& c : best) {
		matches.push_back({{"name", c.name}, {"count", c.freq}});
	}

	httpStatus = 200;
	return nlohmann::json{
	    {"baseId", baseId},
	    {"type", t},
	    {"query", q},
	    {"matches", std::move(matches)},
	};
}

} // namespace scidweb
