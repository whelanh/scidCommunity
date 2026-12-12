#pragma once

#include "config.hpp"
#include <atomic>
#include <condition_variable>
#include <deque>
#include <memory>
#include <mutex>
#include <nlohmann/json.hpp>
#include <optional>
#include <string>
#include <thread>
#include <unordered_map>
#include <vector>

namespace scidweb {

struct UciInfoLine {
	int depth = 0;
	int seldepth = 0;
	int multipv = 1;
	std::optional<int> scoreCp;   // White-perspective centipawns
	std::optional<int> scoreMate; // White-perspective mate in N (+ white mates, - black mates)
	std::string bound;            // "", "lowerbound", "upperbound"
	uint64_t nodes = 0;
	uint64_t nps = 0;
	uint64_t timeMs = 0;
	std::vector<std::string> pvUci;
	std::vector<std::string> pvSan;
};

/// Pure parser for a UCI `info ...` line (also unit-tested directly).
std::optional<UciInfoLine> parseUciInfoLine(const std::string& line,
                                            const std::string& fen);

struct SseEvent {
	std::string event;
	std::string data;
};

class UciManager {
public:
	explicit UciManager(std::vector<EngineSpec> engines);
	~UciManager();

	nlohmann::json listEngines() const;

	bool startAnalysis(const std::string& sessionId, const std::string& engineId,
	                   const std::string& fen, int multipv, int threads,
	                   int hashMb, std::string& errorOut);

	bool stopAnalysis(const std::string& sessionId);

	/// Blocking pop for SSE streaming; returns false when stream should close.
	bool waitEvent(const std::string& sessionId, SseEvent& out,
	               int timeoutMs = 15000);

	void shutdown();

private:
	struct Session {
		std::mutex lifecycleMu;
		std::mutex mu;
		std::mutex sendMu;
		std::condition_variable cv;
		std::condition_variable bestmoveCv;
		std::deque<SseEvent> queue;
		std::atomic<bool> stopReader{false};
		std::atomic<bool> readerExited{false};
		std::string engineId;
		std::string currentFen;
		bool searching = false;
		bool waitingBestmove = false;
		int currentMultiPV = 3;
		int currentThreads = 4;
		int currentHashMb = 256;
		pid_t pid = -1;
		int stdinFd = -1;
		int stdoutFd = -1;
		std::thread readerThread;

		void pushEvent(const std::string& ev, const nlohmann::json& payload);
		void sendLine(const std::string& cmd);
		void stopProcess();
	};

	std::shared_ptr<Session> getOrCreateSession(const std::string& sessionId);
	const EngineSpec* findEngine(const std::string& engineId) const;
	bool spawnProcess(Session& s, const EngineSpec& spec, int multipv,
	                  int threads, int hashMb, std::string& errorOut);

	std::vector<EngineSpec> engines_;
	std::mutex sessionsMu_;
	std::unordered_map<std::string, std::shared_ptr<Session>> sessions_;
	std::atomic<bool> shuttingDown_{false};
};

} // namespace scidweb
