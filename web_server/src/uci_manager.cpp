#include "uci_manager.hpp"

#include "position.h"
#include <algorithm>
#include <cctype>
#include <cstring>
#include <sstream>

namespace scidweb {

namespace {

std::vector<std::string> uciPvToSan(const std::string& fen,
                                    const std::vector<std::string>& pvUci) {
	std::vector<std::string> sanList;
	if (fen.empty() || pvUci.empty()) return sanList;

	Position pos;
	if (pos.ReadFromFEN(fen.c_str()) != OK) return sanList;

	sanList.reserve(pvUci.size());
	for (const auto& uci : pvUci) {
		if (uci.size() < 4) break;
		simpleMoveT sm;
		if (pos.ParseMove(&sm, uci.c_str(), uci.c_str() + uci.size()) != OK) {
			break;
		}
		char sanBuf[32] = {};
		pos.MakeSANString(&sm, sanBuf, SAN_CHECKTEST);
		sanList.emplace_back(sanBuf);
		pos.DoSimpleMove(sm);
	}
	return sanList;
}

} // namespace

std::optional<UciInfoLine> parseUciInfoLine(const std::string& line,
                                            const std::string& fen) {
	if (line.rfind("info ", 0) != 0) return std::nullopt;

	// Determine side to move from FEN so scores are normalized to White's POV
	bool blackToMove = false;
	{
		std::istringstream fss(fen);
		std::string boardPart, sidePart;
		if (fss >> boardPart >> sidePart) {
			blackToMove = (sidePart == "b");
		}
	}

	std::istringstream iss(line);
	std::string tok;
	iss >> tok; // "info"

	UciInfoLine info;
	bool hasScore = false;
	bool hasPv = false;

	while (iss >> tok) {
		if (tok == "depth") {
			iss >> info.depth;
		} else if (tok == "seldepth") {
			iss >> info.seldepth;
		} else if (tok == "multipv") {
			iss >> info.multipv;
		} else if (tok == "nodes") {
			iss >> info.nodes;
		} else if (tok == "nps") {
			iss >> info.nps;
		} else if (tok == "time") {
			iss >> info.timeMs;
		} else if (tok == "score") {
			std::string kind;
			int val = 0;
			if (iss >> kind >> val) {
				int whiteVal = blackToMove ? -val : val;
				if (kind == "cp") {
					info.scoreCp = whiteVal;
					hasScore = true;
				} else if (kind == "mate") {
					info.scoreMate = whiteVal;
					hasScore = true;
				}
			}
		} else if (tok == "lowerbound" || tok == "upperbound") {
			info.bound = tok;
		} else if (tok == "pv") {
			hasPv = true;
			std::string mv;
			while (iss >> mv) {
				info.pvUci.push_back(std::move(mv));
			}
			break;
		} else if (tok == "string") {
			return std::nullopt;
		}
	}

	if (!hasScore && !hasPv) return std::nullopt;
	if (!info.pvUci.empty() && !fen.empty()) {
		info.pvSan = uciPvToSan(fen, info.pvUci);
	}
	return info;
}

struct UciManager::ReaperControl {
	std::mutex mu;
	std::condition_variable cv;
	bool stop = false;
	bool wake = false;

	void notify() {
		{
			std::lock_guard<std::mutex> lk(mu);
			wake = true;
		}
		cv.notify_all();
	}
};

struct UciManager::StreamLease::Impl {
	std::shared_ptr<Session> session;
	std::shared_ptr<ReaperControl> reaperCtrl;
	std::atomic<bool> released{false};
	bool searchingAtOpen = false;
	std::string engineIdAtOpen;
	uint64_t searchGenAtOpen = 0;
};

UciManager::StreamLease::~StreamLease() { release(); }

UciManager::StreamLease::StreamLease(StreamLease&& other) noexcept = default;

UciManager::StreamLease&
UciManager::StreamLease::operator=(StreamLease&& other) noexcept {
	if (this != &other) {
		release();
		impl_ = std::move(other.impl_);
	}
	return *this;
}

void UciManager::StreamLease::release() {
	if (!impl_) return;
	if (impl_->released.exchange(true, std::memory_order_acq_rel)) return;
	if (impl_->session) {
		bool wakeReaper = false;
		{
			std::lock_guard<std::mutex> lk(impl_->session->mu);
			if (impl_->session->activeStreams > 0) {
				impl_->session->activeStreams -= 1;
			}
			const auto now = Session::Clock::now();
			impl_->session->lastActivity = now;
			if (impl_->session->activeStreams == 0) {
				impl_->session->disconnectedAt = now;
				wakeReaper = true;
			}
		}
		if (wakeReaper && impl_->reaperCtrl) {
			impl_->reaperCtrl->notify();
		}
	}
}

nlohmann::json UciManager::StreamLease::initialStateJson() const {
	if (!impl_) {
		return {{"searching", false}, {"engineId", ""}, {"searchGen", 0}};
	}
	return {
	    {"searching", impl_->searchingAtOpen},
	    {"engineId", impl_->engineIdAtOpen},
	    {"searchGen", impl_->searchGenAtOpen},
	};
}

void UciManager::Session::pushEvent(const std::string& ev,
                                    const nlohmann::json& payload) {
	{
		std::lock_guard<std::mutex> lock(mu);
		if (queue.size() >= 128) {
			queue.pop_front();
		}
		queue.push_back({ev, payload.dump()});
	}
	cv.notify_all();
}

void UciManager::Session::sendLine(const std::string& cmd) {
	std::lock_guard<std::mutex> lock(sendMu);
	proc.write(cmd + "\n");
}

void UciManager::Session::stopProcess() {
	stopReader.store(true, std::memory_order_relaxed);
	sendLine("stop");
	sendLine("quit");
	{
		std::lock_guard<std::mutex> lock(sendMu);
		proc.closeInput();
	}
	if (readerThread.joinable()) {
		readerThread.join();
	}
	readerExited.store(false, std::memory_order_release);
	{
		std::lock_guard<std::mutex> lock(mu);
		searching = false;
		pendingBestmoves = 0;
		currentFen.clear();
		engineId.clear();
	}
	bestmoveCv.notify_all();
	{
		std::lock_guard<std::mutex> lock(sendMu);
		proc.terminate();
	}
}

UciManager::UciManager(std::vector<EngineSpec> engines,
                       UciLifecycleOptions lifecycle)
    : engines_(std::move(engines)),
      lifecycle_(lifecycle),
      reaperCtrl_(std::make_shared<ReaperControl>()) {
	reaperThread_ = std::thread([this]() { reaperLoop(); });
}

UciManager::~UciManager() { shutdown(); }

void UciManager::shutdown() {
	bool expected = false;
	if (!shuttingDown_.compare_exchange_strong(expected, true,
	                                            std::memory_order_acq_rel)) {
		return;
	}
	if (reaperCtrl_) {
		{
			std::lock_guard<std::mutex> lk(reaperCtrl_->mu);
			reaperCtrl_->stop = true;
		}
		reaperCtrl_->cv.notify_all();
	}
	if (reaperThread_.joinable()) {
		reaperThread_.join();
	}
	std::vector<std::shared_ptr<Session>> all;
	{
		std::lock_guard<std::mutex> lock(sessionsMu_);
		for (auto& [_, s] : sessions_) {
			all.push_back(s);
		}
		sessions_.clear();
	}
	// Wake any evaluatePosition() waiting on bestmoveCv before locking lifecycleMu,
	// so shutdown() does not stall for the full search wait budget.
	for (auto& s : all) {
		{
			std::lock_guard<std::mutex> slk(s->mu);
			s->evicted = true;
		}
		s->bestmoveCv.notify_all();
		s->cv.notify_all();
	}
	for (auto& s : all) {
		std::lock_guard<std::mutex> lk(s->lifecycleMu);
		s->stopProcess();
		s->cv.notify_all();
	}
}

nlohmann::json UciManager::listEngines() const {
	nlohmann::json arr = nlohmann::json::array();
	for (const auto& e : engines_) {
		arr.push_back({
		    {"id", e.id},
		    {"name", e.name},
		    {"defaultMultiPV", e.defaultMultiPV},
		    {"defaultThreads", e.defaultThreads},
		    {"defaultHashMb", e.defaultHashMb},
		});
	}
	return arr;
}

const EngineSpec* UciManager::findEngine(const std::string& engineId) const {
	for (const auto& e : engines_) {
		if (e.id == engineId) return &e;
	}
	return nullptr;
}

namespace {
std::string sessionSlotKey(const std::string& sessionId, bool oneshot) {
	return std::string(oneshot ? "eval:" : "live:") +
	       (sessionId.empty() ? "default" : sessionId);
}

bool validateFenForUci(const std::string& fen, std::string& errorOut) {
	if (fen.find_first_of("\r\n") != std::string::npos ||
	    fen.find('\0') != std::string::npos) {
		errorOut = "Invalid FEN";
		return false;
	}
	Position checkPos;
	if (checkPos.ReadFromFEN(fen.c_str()) != OK) {
		errorOut = "Invalid FEN";
		return false;
	}
	return true;
}
} // namespace

std::shared_ptr<UciManager::Session>
UciManager::getOrCreateSession(const std::string& sessionId, bool oneshot) {
	const std::string key = sessionSlotKey(sessionId, oneshot);
	std::lock_guard<std::mutex> lock(sessionsMu_);
	auto& s = sessions_[key];
	if (!s) {
		s = std::make_shared<Session>();
	}
	return s;
}

std::shared_ptr<UciManager::Session>
UciManager::findSession(const std::string& sessionId, bool oneshot) const {
	const std::string key = sessionSlotKey(sessionId, oneshot);
	std::lock_guard<std::mutex> lock(sessionsMu_);
	auto it = sessions_.find(key);
	return it == sessions_.end() ? nullptr : it->second;
}

bool UciManager::spawnProcess(Session& s, const EngineSpec& spec, int multipv,
                              int threads, int hashMb, std::string& errorOut) {
	s.stopProcess();

	{
		std::lock_guard<std::mutex> lock(s.sendMu);
		if (!s.proc.start(spec.command, spec.args, spec.workdir, errorOut)) {
			return false;
		}
	}
	{
		std::lock_guard<std::mutex> lock(s.mu);
		s.engineId = spec.id;
	}
	s.currentMultiPV = multipv;
	s.currentThreads = threads;
	s.currentHashMb = hashMb;
	s.stopReader.store(false, std::memory_order_relaxed);
	s.readerExited.store(false, std::memory_order_relaxed);

	s.sendLine("uci");
	for (const auto& [k, v] : spec.options) {
		s.sendLine("setoption name " + k + " value " + v);
	}
	s.sendLine("setoption name Threads value " + std::to_string(threads));
	s.sendLine("setoption name Hash value " + std::to_string(hashMb));
	s.sendLine("setoption name MultiPV value " + std::to_string(multipv));
	s.sendLine("isready");

	Session* sp = &s;
	std::string engName = spec.name;
	std::string engId = spec.id;
	std::shared_ptr<ReaperControl> reaperCtrl = reaperCtrl_;

	s.readerThread = std::thread([sp, engName, engId, reaperCtrl]() {
		std::string buf;
		char chunk[4096];
		while (!sp->stopReader.load(std::memory_order_relaxed)) {
			// Only this thread reads; terminate() waits for it to end.
			long n = sp->proc.read(chunk, sizeof(chunk), 200);
			if (n < 0) break;
			if (n == 0) continue;
			{
				buf.append(chunk, static_cast<size_t>(n));
				size_t nl;
				while ((nl = buf.find('\n')) != std::string::npos) {
					std::string line = buf.substr(0, nl);
					buf.erase(0, nl + 1);
					if (!line.empty() && line.back() == '\r') line.pop_back();

					if (line == "uciok" || line == "readyok") {
						sp->pushEvent("engine_ready", {
						    {"engineId", engId},
						    {"engineName", engName},
						    {"status", line},
						});
					} else if (line.rfind("bestmove ", 0) == 0) {
						std::istringstream iss(line);
						std::string kw, best;
						iss >> kw >> best;
						{
							std::lock_guard<std::mutex> lk(sp->mu);
							if (sp->pendingBestmoves > 0) {
								--sp->pendingBestmoves;
								if (sp->pendingBestmoves == 0 &&
								    sp->captureStoppedBestmove) {
									sp->lastBestmove = best;
									sp->captureStoppedBestmove = false;
								}
							} else {
								sp->searching = false;
								sp->lastBestmove = best;
							}
						}
						sp->bestmoveCv.notify_all();
						sp->pushEvent("bestmove", {
						    {"engineId", engId},
						    {"bestmove", best},
						});
					} else if (line.rfind("info ", 0) == 0) {
						std::string fenCopy;
						{
							std::lock_guard<std::mutex> lk(sp->mu);
							if (sp->pendingBestmoves > 0 || sp->currentFen.empty()) {
								continue;
							}
							fenCopy = sp->currentFen;
						}
						if (auto parsed = parseUciInfoLine(line, fenCopy)) {
							if (parsed->multipv == 1 &&
							    (parsed->scoreCp.has_value() ||
							     parsed->scoreMate.has_value())) {
								std::lock_guard<std::mutex> lk(sp->mu);
								if (sp->pendingBestmoves == 0 &&
								    sp->currentFen == fenCopy &&
								    (parsed->bound.empty() || !sp->lastEvalInfo ||
								     !sp->lastEvalInfo->bound.empty())) {
									// A timed search often stops inside an aspiration
									// window, so its last line is only a bound: keep
									// the last exact score when there is one.
									sp->lastEvalInfo = *parsed;
								}
							}
							nlohmann::json ev = {
							    {"engineId", engId},
							    {"fen", fenCopy},
							    {"depth", parsed->depth},
							    {"seldepth", parsed->seldepth},
							    {"multipv", parsed->multipv},
							    {"nodes", parsed->nodes},
							    {"nps", parsed->nps},
							    {"timeMs", parsed->timeMs},
							    {"pvUci", parsed->pvUci},
							    {"pvSan", parsed->pvSan},
							};
							if (parsed->scoreCp) ev["scoreCp"] = *parsed->scoreCp;
							if (parsed->scoreMate) ev["scoreMate"] = *parsed->scoreMate;
							if (!parsed->bound.empty()) ev["bound"] = parsed->bound;
							sp->pushEvent("info", ev);
						}
					}
				}
			}
		}
		sp->readerExited.store(true, std::memory_order_release);
		{
			std::lock_guard<std::mutex> lk(sp->mu);
			sp->pendingBestmoves = 0;
			sp->searching = false;
		}
		sp->bestmoveCv.notify_all();
		if (reaperCtrl && !sp->stopReader.load(std::memory_order_relaxed)) {
			// Engine exited unexpectedly (crash or external kill): wake the
			// reaper so waitpid() runs promptly instead of leaving a zombie.
			reaperCtrl->notify();
		}
	});

	return true;
}

bool UciManager::startAnalysis(const std::string& sessionId,
                               const std::string& engineId,
                               const std::string& fen, int multipv, int threads,
                               int hashMb, std::string& errorOut,
                               uint64_t* searchGenOut) {
	if (shuttingDown_.load(std::memory_order_acquire)) {
		errorOut = "Server is shutting down";
		return false;
	}
	const EngineSpec* spec = findEngine(engineId);
	if (!spec) {
		errorOut = "Unknown engineId: " + engineId;
		return false;
	}
	if (!validateFenForUci(fen, errorOut)) {
		return false;
	}

	multipv = std::clamp(multipv > 0 ? multipv : spec->defaultMultiPV, 1, 5);
	threads = std::clamp(threads > 0 ? threads : spec->defaultThreads, 1, 32);
	hashMb = std::clamp(hashMb > 0 ? hashMb : spec->defaultHashMb, 16, 4096);

	std::shared_ptr<Session> s;
	std::unique_lock<std::mutex> lifecycleLock;
	for (;;) {
		if (shuttingDown_.load(std::memory_order_acquire)) {
			errorOut = "Server is shutting down";
			return false;
		}
		s = getOrCreateSession(sessionId);
		lifecycleLock = std::unique_lock<std::mutex>(s->lifecycleMu);
		{
			std::lock_guard<std::mutex> lk(s->mu);
			if (!s->evicted) break;
		}
		lifecycleLock = {};
	}

	bool needSpawn = false;
	{
		std::string currentEngineId;
		{
			std::lock_guard<std::mutex> lk(s->mu);
			currentEngineId = s->engineId;
		}
		std::lock_guard<std::mutex> lk(s->sendMu);
		needSpawn = (!s->proc.started() || currentEngineId != spec->id ||
		             !s->proc.inputOpen() ||
		             s->readerExited.load(std::memory_order_acquire));
	}
	if (needSpawn) {
		if (!spawnProcess(*s, *spec, multipv, threads, hashMb, errorOut)) {
			return false;
		}
	} else {
		bool needStop = false;
		bool needWait = false;
		{
			std::lock_guard<std::mutex> lk(s->mu);
			if (s->searching) {
				s->pendingBestmoves += 1;
				s->searching = false;
				s->captureStoppedBestmove = false;
				s->currentFen.clear();
				needStop = true;
				needWait = true;
			} else if (s->pendingBestmoves > 0) {
				s->captureStoppedBestmove = false;
				needWait = true;
			}
		}
		if (needStop) {
			s->sendLine("stop");
		}
		if (needWait) {
			std::unique_lock<std::mutex> lk(s->mu);
			s->bestmoveCv.wait_for(lk, std::chrono::milliseconds(500), [&]() {
				return s->pendingBestmoves == 0 ||
				       s->readerExited.load(std::memory_order_acquire);
			});
		}
		if (s->currentMultiPV != multipv) {
			s->currentMultiPV = multipv;
			s->sendLine("setoption name MultiPV value " + std::to_string(multipv));
		}
		if (s->currentThreads != threads) {
			s->currentThreads = threads;
			s->sendLine("setoption name Threads value " + std::to_string(threads));
		}
		if (s->currentHashMb != hashMb) {
			s->currentHashMb = hashMb;
			s->sendLine("setoption name Hash value " + std::to_string(hashMb));
		}
	}

	bool alreadyDead = false;
	uint64_t startedGen = 0;
	{
		const auto now = Session::Clock::now();
		std::lock_guard<std::mutex> lk(s->mu);
		s->lastActivity = now;
		if (s->activeStreams == 0) {
			// Give a fresh /stream connection the full grace window when
			// /analyze arrives slightly ahead of EventSource.
			s->disconnectedAt = now;
		}
		if (s->readerExited.load(std::memory_order_acquire)) {
			alreadyDead = true;
			s->searching = false;
			s->currentFen.clear();
		} else {
			startedGen = nextSearchGen_.fetch_add(1, std::memory_order_relaxed);
			s->currentFen = fen;
			s->searching = true;
			s->searchGen = startedGen;
			s->searchStartedAt = now;
			// Discard any queued timeout events from an earlier search generation.
			s->queue.erase(
			    std::remove_if(s->queue.begin(), s->queue.end(),
			                   [](const SseEvent& ev) {
				                   return ev.event == "engine_timeout";
			                   }),
			    s->queue.end());
		}
	}
	if (alreadyDead) {
		lifecycleLock.unlock();
		if (reaperCtrl_) reaperCtrl_->notify();
		errorOut = "Engine process exited";
		return false;
	}
	s->sendLine("position fen " + fen);
	s->sendLine("go infinite");
	if (s->readerExited.load(std::memory_order_acquire)) {
		lifecycleLock.unlock();
		if (reaperCtrl_) reaperCtrl_->notify();
		errorOut = "Engine process exited";
		return false;
	}
	if (searchGenOut) *searchGenOut = startedGen;
	return true;
}

bool UciManager::evaluatePosition(const std::string& sessionId,
                                  const std::string& engineId,
                                  const std::string& fen, int movetimeMs,
                                  int depth, int threads, int hashMb,
                                  UciInfoLine& infoOut,
                                  std::string& bestmoveOut,
                                  std::string& errorOut) {
	infoOut = {};
	bestmoveOut.clear();
	if (shuttingDown_.load(std::memory_order_acquire)) {
		errorOut = "Server is shutting down";
		return false;
	}
	const EngineSpec* spec = findEngine(engineId);
	if (!spec) {
		errorOut = "Unknown engineId: " + engineId;
		return false;
	}
	if (!validateFenForUci(fen, errorOut)) {
		return false;
	}

	depth = depth > 0 ? std::clamp(depth, 1, 24) : 0;
	movetimeMs = std::clamp(movetimeMs > 0 ? movetimeMs : 600, 100, 5000);
	const int defaultOneShotThreads = std::min(spec->defaultThreads, 4);
	const int defaultOneShotHash = std::min(spec->defaultHashMb, 256);
	threads = std::clamp(threads > 0 ? threads : defaultOneShotThreads, 1, 32);
	hashMb = std::clamp(hashMb > 0 ? hashMb : defaultOneShotHash, 16, 4096);

	std::shared_ptr<Session> s;
	std::unique_lock<std::mutex> lifecycleLock;
	for (;;) {
		if (shuttingDown_.load(std::memory_order_acquire)) {
			errorOut = "Server is shutting down";
			return false;
		}
		s = getOrCreateSession(sessionId, /*oneshot=*/true);
		lifecycleLock = std::unique_lock<std::mutex>(s->lifecycleMu);
		{
			std::lock_guard<std::mutex> lk(s->mu);
			if (!s->evicted) break;
		}
		lifecycleLock = {};
	}

	bool needSpawn = false;
	{
		std::string currentEngineId;
		{
			std::lock_guard<std::mutex> lk(s->mu);
			currentEngineId = s->engineId;
		}
		std::lock_guard<std::mutex> lk(s->sendMu);
		needSpawn = (!s->proc.started() || currentEngineId != spec->id ||
		             !s->proc.inputOpen() ||
		             s->readerExited.load(std::memory_order_acquire));
	}
	bool freshProcess = needSpawn;
	if (needSpawn) {
		if (!spawnProcess(*s, *spec, 1, threads, hashMb, errorOut)) {
			return false;
		}
	} else {
		bool needStop = false;
		bool needWait = false;
		{
			std::lock_guard<std::mutex> lk(s->mu);
			if (s->searching) {
				s->pendingBestmoves += 1;
				s->searching = false;
				s->captureStoppedBestmove = false;
				s->currentFen.clear();
				needStop = true;
				needWait = true;
			} else if (s->pendingBestmoves > 0) {
				s->captureStoppedBestmove = false;
				needWait = true;
			}
		}
		if (needStop) s->sendLine("stop");
		bool stillPending = false;
		if (needWait) {
			std::unique_lock<std::mutex> lk(s->mu);
			s->bestmoveCv.wait_for(lk, std::chrono::milliseconds(500), [&]() {
				return s->pendingBestmoves == 0 ||
				       s->readerExited.load(std::memory_order_acquire);
			});
			stillPending = s->pendingBestmoves > 0 &&
			               !s->readerExited.load(std::memory_order_acquire);
		}
		if (stillPending) {
			// A prior stopped search has not answered yet; respawn so the new
			// eval never loses info lines or consumes a stale bestmove.
			if (!spawnProcess(*s, *spec, 1, threads, hashMb, errorOut)) {
				return false;
			}
			freshProcess = true;
		} else {
			if (s->currentMultiPV != 1) {
				s->currentMultiPV = 1;
				s->sendLine("setoption name MultiPV value 1");
			}
			if (s->currentThreads != threads) {
				s->currentThreads = threads;
				s->sendLine("setoption name Threads value " + std::to_string(threads));
			}
			if (s->currentHashMb != hashMb) {
				s->currentHashMb = hashMb;
				s->sendLine("setoption name Hash value " + std::to_string(hashMb));
			}
		}
	}

	{
		const auto now = Session::Clock::now();
		std::lock_guard<std::mutex> lk(s->mu);
		s->lastActivity = now;
		s->disconnectedAt = now;
		if (s->readerExited.load(std::memory_order_acquire)) {
			errorOut = "Engine process exited";
			return false;
		}
		s->currentFen = fen;
		s->lastEvalInfo.reset();
		s->lastBestmove.clear();
		s->captureStoppedBestmove = false;
		s->searching = true;
		s->searchGen = nextSearchGen_.fetch_add(1, std::memory_order_relaxed);
		s->searchStartedAt = now;
	}

	s->sendLine("position fen " + fen);
	if (depth > 0) {
		s->sendLine("go depth " + std::to_string(depth));
	} else {
		s->sendLine("go movetime " + std::to_string(movetimeMs));
	}

	// A new process may need many seconds to load its network (Lc0) before it
	// searches. Giving up sooner would respawn it on every request, for ever.
	const int startupMs = freshProcess ? 15000 : 0;
	const int waitBudgetMs =
	    startupMs + (depth > 0 ? 10000 : movetimeMs + 3000);
	bool finished = false;
	{
		std::unique_lock<std::mutex> lk(s->mu);
		finished = s->bestmoveCv.wait_for(
		    lk, std::chrono::milliseconds(waitBudgetMs), [&]() {
			    return shuttingDown_.load(std::memory_order_acquire) ||
			           !s->searching ||
			           s->readerExited.load(std::memory_order_acquire);
		    });
	}

	if (!finished) {
		{
			std::lock_guard<std::mutex> lk(s->mu);
			if (s->searching) {
				s->pendingBestmoves += 1;
				s->captureStoppedBestmove = true;
				s->searching = false;
			}
		}
		s->sendLine("stop");
		std::unique_lock<std::mutex> lk(s->mu);
		s->bestmoveCv.wait_for(lk, std::chrono::milliseconds(500), [&]() {
			return s->pendingBestmoves == 0 ||
			       s->readerExited.load(std::memory_order_acquire);
		});
	}

	std::optional<UciInfoLine> captured;
	std::string best;
	bool exited = false;
	{
		const auto now = Session::Clock::now();
		std::lock_guard<std::mutex> lk(s->mu);
		s->lastActivity = now;
		s->disconnectedAt = now;
		s->currentFen.clear();
		s->captureStoppedBestmove = false;
		captured = s->lastEvalInfo;
		best = s->lastBestmove;
		exited = s->readerExited.load(std::memory_order_acquire);
	}
	if (exited && !captured && best.empty()) {
		lifecycleLock.unlock();
		if (reaperCtrl_) reaperCtrl_->notify();
		errorOut = "Engine process exited";
		return false;
	}
	if (!captured && best.empty()) {
		errorOut = "Engine evaluation timed out";
		return false;
	}

	if (captured) {
		infoOut = std::move(*captured);
	}
	if (best == "(none)") best.clear();
	bestmoveOut = best;
	if (!bestmoveOut.empty() &&
	    (infoOut.pvUci.empty() || infoOut.pvUci.front() != bestmoveOut)) {
		// The kept line can be older than the final choice of move.
		infoOut.pvUci = {bestmoveOut};
		infoOut.pvSan = uciPvToSan(fen, infoOut.pvUci);
	}
	return true;
}

bool UciManager::stopAnalysis(const std::string& sessionId) {
	auto s = findSession(sessionId);
	if (!s) return true;
	std::lock_guard<std::mutex> lifecycleLock(s->lifecycleMu);
	bool needStop = false;
	{
		std::lock_guard<std::mutex> lk(s->mu);
		s->lastActivity = Session::Clock::now();
		if (s->searching) {
			s->pendingBestmoves += 1;
			s->searching = false;
			s->currentFen.clear();
			needStop = true;
		}
	}
	if (needStop) {
		s->sendLine("stop");
	}
	return true;
}

std::shared_ptr<UciManager::StreamLease>
UciManager::openStream(const std::string& sessionId) {
	if (shuttingDown_.load(std::memory_order_acquire)) {
		return nullptr;
	}
	std::shared_ptr<Session> s;
	bool searchingAtOpen = false;
	std::string engineIdAtOpen;
	uint64_t searchGenAtOpen = 0;
	for (;;) {
		if (shuttingDown_.load(std::memory_order_acquire)) {
			return nullptr;
		}
		s = getOrCreateSession(sessionId);
		std::lock_guard<std::mutex> lk(s->mu);
		if (!s->evicted) {
			s->activeStreams += 1;
			s->lastActivity = Session::Clock::now();
			searchingAtOpen = s->searching;
			engineIdAtOpen = s->engineId;
			searchGenAtOpen = s->searchGen;
			break;
		}
	}
	auto lease = std::make_shared<StreamLease>();
	lease->impl_ = std::make_shared<StreamLease::Impl>();
	lease->impl_->session = std::move(s);
	lease->impl_->reaperCtrl = reaperCtrl_;
	lease->impl_->searchingAtOpen = searchingAtOpen;
	lease->impl_->engineIdAtOpen = std::move(engineIdAtOpen);
	lease->impl_->searchGenAtOpen = searchGenAtOpen;
	return lease;
}

bool UciManager::waitSessionEvent(const std::shared_ptr<Session>& s,
                                  SseEvent& out, int timeoutMs) {
	if (!s) return false;
	std::unique_lock<std::mutex> lk(s->mu);
	bool got = s->cv.wait_for(lk, std::chrono::milliseconds(timeoutMs), [&]() {
		return shuttingDown_.load(std::memory_order_acquire) || s->evicted ||
		       !s->queue.empty();
	});
	if (shuttingDown_.load(std::memory_order_acquire)) {
		return false;
	}
	if (s->evicted && s->queue.empty()) {
		return false;
	}
	if (!got || s->queue.empty()) {
		out = {"ping", "{}"};
		return true;
	}
	out = std::move(s->queue.front());
	s->queue.pop_front();
	return true;
}

bool UciManager::waitEvent(const std::string& sessionId, SseEvent& out,
                           int timeoutMs) {
	if (shuttingDown_.load(std::memory_order_acquire)) return false;
	return waitSessionEvent(getOrCreateSession(sessionId), out, timeoutMs);
}

bool UciManager::waitEvent(const StreamLease& lease, SseEvent& out,
                           int timeoutMs) {
	if (!lease.impl_ || !lease.impl_->session) return false;
	return waitSessionEvent(lease.impl_->session, out, timeoutMs);
}

std::size_t UciManager::sessionCount() const {
	std::lock_guard<std::mutex> lock(sessionsMu_);
	return sessions_.size();
}

bool UciManager::hasRunningProcess(const std::string& sessionId) const {
	auto s = findSession(sessionId);
	if (!s) return false;
	std::lock_guard<std::mutex> lk(s->sendMu);
	return s->proc.started() && !s->readerExited.load(std::memory_order_acquire);
}

bool UciManager::isSearching(const std::string& sessionId) const {
	auto s = findSession(sessionId);
	if (!s) return false;
	std::lock_guard<std::mutex> lk(s->mu);
	return s->searching;
}

void UciManager::reaperLoop() {
	const auto interval = std::max(lifecycle_.reaperInterval,
	                               std::chrono::milliseconds(10));
	auto nextWait = interval;
	for (;;) {
		{
			std::unique_lock<std::mutex> lk(reaperCtrl_->mu);
			reaperCtrl_->cv.wait_for(lk, nextWait, [&]() {
				return reaperCtrl_->stop || reaperCtrl_->wake;
			});
			if (reaperCtrl_->stop) return;
			reaperCtrl_->wake = false;
		}
		const bool skippedLocked = reapOnce();
		nextWait = skippedLocked
		               ? std::min(interval, std::chrono::milliseconds(20))
		               : interval;
	}
}

bool UciManager::reapOnce() {
	std::vector<std::pair<std::string, std::shared_ptr<Session>>> snapshot;
	{
		std::lock_guard<std::mutex> lock(sessionsMu_);
		snapshot.reserve(sessions_.size());
		for (const auto& [k, s] : sessions_) {
			snapshot.emplace_back(k, s);
		}
	}

	bool skippedLocked = false;
	for (auto& [key, s] : snapshot) {
		std::unique_lock<std::mutex> lifecycleLock(s->lifecycleMu,
		                                           std::try_to_lock);
		if (!lifecycleLock.owns_lock()) {
			skippedLocked = true;
			continue;
		}

		const auto now = Session::Clock::now();
		bool stopForOrphan = false;
		bool stopForTimeout = false;
		bool reapDeadProc = false;
		bool evictSession = false;
		std::string engIdForEvent;
		uint64_t genForEvent = 0;

		{
			std::lock_guard<std::mutex> lk(s->mu);
			if (s->evicted) continue;

			const bool deadProc = s->readerExited.load(std::memory_order_acquire);
			if (s->searching) {
				if (s->activeStreams == 0 &&
				    lifecycle_.orphanSearchGrace.count() >= 0 &&
				    (now - s->disconnectedAt) >= lifecycle_.orphanSearchGrace) {
					s->pendingBestmoves += 1;
					s->searching = false;
					s->currentFen.clear();
					stopForOrphan = true;
				} else if (lifecycle_.maxSearchDuration.count() > 0 &&
				           (now - s->searchStartedAt) >= lifecycle_.maxSearchDuration) {
					s->pendingBestmoves += 1;
					s->searching = false;
					s->currentFen.clear();
					s->lastActivity = now;
					stopForTimeout = true;
					engIdForEvent = s->engineId;
					genForEvent = s->searchGen;
				}
			}

			if (s->activeStreams == 0 && !s->searching) {
				const auto idleAnchor = std::max(s->lastActivity, s->disconnectedAt);
				if (deadProc ||
				    (lifecycle_.idleProcessTimeout.count() >= 0 &&
				     (now - idleAnchor) >= lifecycle_.idleProcessTimeout)) {
					s->evicted = true;
					evictSession = true;
				}
			} else if (deadProc) {
				reapDeadProc = true;
			}
		}

		if (stopForOrphan && !evictSession) {
			s->sendLine("stop");
		}
		if (stopForTimeout) {
			if (!evictSession) {
				s->sendLine("stop");
			}
			s->pushEvent("engine_timeout", {
			    {"engineId", engIdForEvent},
			    {"reason", "max_search_duration"},
			    {"searchGen", genForEvent},
			});
		}

		if (evictSession) {
			{
				std::lock_guard<std::mutex> mapLock(sessionsMu_);
				auto it = sessions_.find(key);
				if (it != sessions_.end() && it->second == s) {
					sessions_.erase(it);
				}
			}
			s->stopProcess();
			s->cv.notify_all();
		} else if (reapDeadProc) {
			if (s->readerExited.load(std::memory_order_acquire)) {
				s->stopProcess();
			}
		}
	}
	return skippedLocked;
}

} // namespace scidweb
