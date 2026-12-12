#include "uci_manager.hpp"

#include "position.h"
#include <cctype>
#include <csignal>
#include <cstring>
#include <fcntl.h>
#include <poll.h>
#include <sstream>
#include <sys/wait.h>
#include <unistd.h>

namespace scidweb {

namespace {

bool createCloexecPipe(int fds[2]) {
#if defined(__APPLE__)
	if (::pipe(fds) != 0) return false;
	::fcntl(fds[0], F_SETFD, FD_CLOEXEC);
	::fcntl(fds[1], F_SETFD, FD_CLOEXEC);
	return true;
#else
	return ::pipe2(fds, O_CLOEXEC) == 0;
#endif
}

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
	if (stdinFd < 0) return;
	std::string full = cmd + "\n";
	ssize_t off = 0;
	while (off < static_cast<ssize_t>(full.size())) {
		ssize_t n = ::write(stdinFd, full.data() + off, full.size() - off);
		if (n <= 0) break;
		off += n;
	}
}

void UciManager::Session::stopProcess() {
	stopReader.store(true, std::memory_order_relaxed);
	sendLine("stop");
	sendLine("quit");
	{
		std::lock_guard<std::mutex> lock(sendMu);
		if (stdinFd >= 0) {
			::close(stdinFd);
			stdinFd = -1;
		}
	}
	if (readerThread.joinable()) {
		readerThread.join();
	}
	{
		std::lock_guard<std::mutex> lock(mu);
		searching = false;
		pendingBestmoves = 0;
		currentFen.clear();
	}
	bestmoveCv.notify_all();
	if (stdoutFd >= 0) {
		::close(stdoutFd);
		stdoutFd = -1;
	}
	if (pid > 0) {
		int status = 0;
		for (int i = 0; i < 10; ++i) {
			pid_t r = ::waitpid(pid, &status, WNOHANG);
			if (r == pid || r < 0) {
				pid = -1;
				break;
			}
			::usleep(20000);
		}
		if (pid > 0) {
			::kill(pid, SIGTERM);
			::usleep(50000);
			if (::waitpid(pid, &status, WNOHANG) == 0) {
				::kill(pid, SIGKILL);
				::waitpid(pid, &status, 0);
			}
			pid = -1;
		}
	}
	engineId.clear();
}

UciManager::UciManager(std::vector<EngineSpec> engines)
    : engines_(std::move(engines)) {}

UciManager::~UciManager() { shutdown(); }

void UciManager::shutdown() {
	shuttingDown_.store(true, std::memory_order_relaxed);
	std::vector<std::shared_ptr<Session>> all;
	{
		std::lock_guard<std::mutex> lock(sessionsMu_);
		for (auto& [_, s] : sessions_) {
			all.push_back(s);
		}
		sessions_.clear();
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

std::shared_ptr<UciManager::Session>
UciManager::getOrCreateSession(const std::string& sessionId) {
	std::string key = sessionId.empty() ? "default" : sessionId;
	std::lock_guard<std::mutex> lock(sessionsMu_);
	auto& s = sessions_[key];
	if (!s) {
		s = std::make_shared<Session>();
	}
	return s;
}

bool UciManager::spawnProcess(Session& s, const EngineSpec& spec, int multipv,
                              int threads, int hashMb, std::string& errorOut) {
	s.stopProcess();

	int inPipe[2] = {-1, -1};
	int outPipe[2] = {-1, -1};
	if (!createCloexecPipe(inPipe) || !createCloexecPipe(outPipe)) {
		errorOut = "Failed to create pipes for UCI engine";
		if (inPipe[0] >= 0) { ::close(inPipe[0]); ::close(inPipe[1]); }
		if (outPipe[0] >= 0) { ::close(outPipe[0]); ::close(outPipe[1]); }
		return false;
	}

	// Build exec/chdir arguments in the parent before fork() so the child
	// only executes async-signal-safe calls.
	const char* commandPtr = spec.command.c_str();
	const char* workdirPtr = spec.workdir.empty() ? nullptr : spec.workdir.c_str();
	std::vector<char*> argv;
	argv.reserve(spec.args.size() + 2);
	argv.push_back(const_cast<char*>(commandPtr));
	for (const auto& a : spec.args) {
		argv.push_back(const_cast<char*>(a.c_str()));
	}
	argv.push_back(nullptr);

	pid_t pid = ::fork();
	if (pid < 0) {
		errorOut = "fork() failed for UCI engine";
		::close(inPipe[0]); ::close(inPipe[1]);
		::close(outPipe[0]); ::close(outPipe[1]);
		return false;
	}

	if (pid == 0) {
		// Child process (async-signal-safe only)
		::dup2(inPipe[0], STDIN_FILENO);
		::dup2(outPipe[1], STDOUT_FILENO);
		::close(inPipe[0]); ::close(inPipe[1]);
		::close(outPipe[0]); ::close(outPipe[1]);

		if (workdirPtr != nullptr) {
			(void)::chdir(workdirPtr);
		}
		::execvp(commandPtr, argv.data());
		::_exit(127);
	}

	// Parent process
	::close(inPipe[0]);
	::close(outPipe[1]);

	{
		std::lock_guard<std::mutex> lock(s.sendMu);
		s.pid = pid;
		s.stdinFd = inPipe[1];
	}
	s.stdoutFd = outPipe[0];
	s.engineId = spec.id;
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

	s.readerThread = std::thread([sp, engName, engId]() {
		std::string buf;
		char chunk[4096];
		while (!sp->stopReader.load(std::memory_order_relaxed)) {
			struct pollfd pfd;
			pfd.fd = sp->stdoutFd;
			pfd.events = POLLIN;
			int pr = ::poll(&pfd, 1, 200);
			if (pr < 0) break;
			if (pr == 0) continue;

			if (pfd.revents & (POLLIN | POLLHUP)) {
				ssize_t n = ::read(sp->stdoutFd, chunk, sizeof(chunk));
				if (n <= 0) break;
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
							} else {
								sp->searching = false;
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
	});

	return true;
}

bool UciManager::startAnalysis(const std::string& sessionId,
                               const std::string& engineId,
                               const std::string& fen, int multipv, int threads,
                               int hashMb, std::string& errorOut) {
	const EngineSpec* spec = findEngine(engineId);
	if (!spec) {
		errorOut = "Unknown engineId: " + engineId;
		return false;
	}
	Position checkPos;
	if (checkPos.ReadFromFEN(fen.c_str()) != OK) {
		errorOut = "Invalid FEN";
		return false;
	}

	multipv = std::clamp(multipv > 0 ? multipv : spec->defaultMultiPV, 1, 5);
	threads = std::clamp(threads > 0 ? threads : spec->defaultThreads, 1, 32);
	hashMb = std::clamp(hashMb > 0 ? hashMb : spec->defaultHashMb, 16, 4096);

	auto s = getOrCreateSession(sessionId);
	std::lock_guard<std::mutex> lifecycleLock(s->lifecycleMu);

	bool needSpawn = false;
	{
		std::lock_guard<std::mutex> lk(s->sendMu);
		needSpawn = (s->pid <= 0 || s->engineId != spec->id || s->stdinFd < 0 ||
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
				s->currentFen.clear();
				needStop = true;
				needWait = true;
			} else if (s->pendingBestmoves > 0) {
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

	{
		std::lock_guard<std::mutex> lk(s->mu);
		s->currentFen = fen;
		s->searching = true;
	}
	s->sendLine("position fen " + fen);
	s->sendLine("go infinite");
	return true;
}

bool UciManager::stopAnalysis(const std::string& sessionId) {
	auto s = getOrCreateSession(sessionId);
	bool needStop = false;
	{
		std::lock_guard<std::mutex> lk(s->mu);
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

bool UciManager::waitEvent(const std::string& sessionId, SseEvent& out,
                           int timeoutMs) {
	auto s = getOrCreateSession(sessionId);
	std::unique_lock<std::mutex> lk(s->mu);
	bool got = s->cv.wait_for(lk, std::chrono::milliseconds(timeoutMs), [&]() {
		return shuttingDown_.load(std::memory_order_relaxed) || !s->queue.empty();
	});
	if (shuttingDown_.load(std::memory_order_relaxed)) {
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

} // namespace scidweb
