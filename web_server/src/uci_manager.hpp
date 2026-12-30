#pragma once

#include "config.hpp"
#include "engine_process.hpp"
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <cstddef>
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

struct UciLifecycleOptions {
	/// Stop an active search when no SSE stream is attached for this long
	/// (absorbs transient EventSource reconnects and /analyze racing /stream).
	std::chrono::milliseconds orphanSearchGrace{std::chrono::seconds(15)};
	/// Shut down and evict an idle engine process with no SSE stream after this long.
	std::chrono::milliseconds idleProcessTimeout{std::chrono::seconds(60)};
	/// Cap continuous search time on a single position so an open forgotten tab
	/// cannot burn CPU indefinitely. Set <= 0 to disable.
	std::chrono::milliseconds maxSearchDuration{std::chrono::minutes(15)};
	/// How often the background reaper checks sessions.
	std::chrono::milliseconds reaperInterval{std::chrono::seconds(2)};
};

class UciManager {
public:
	class StreamLease {
	public:
		StreamLease() = default;
		~StreamLease();
		StreamLease(const StreamLease&) = delete;
		StreamLease& operator=(const StreamLease&) = delete;
		StreamLease(StreamLease&& other) noexcept;
		StreamLease& operator=(StreamLease&& other) noexcept;

		void release();
		nlohmann::json initialStateJson() const;

	private:
		friend class UciManager;
		struct Impl;
		std::shared_ptr<Impl> impl_;
	};

	explicit UciManager(std::vector<EngineSpec> engines,
	                    UciLifecycleOptions lifecycle = {});
	~UciManager();

	nlohmann::json listEngines() const;

	bool startAnalysis(const std::string& sessionId, const std::string& engineId,
	                   const std::string& fen, int multipv, int threads,
	                   int hashMb, std::string& errorOut,
	                   uint64_t* searchGenOut = nullptr);

	/// Run a bounded one-shot MultiPV=1 evaluation on an isolated session slot
	/// so the caller's live SSE analysis stream is never disturbed.
	/// If `depth > 0`, runs `go depth <depth>`; otherwise `go movetime <movetimeMs>`.
	bool evaluatePosition(const std::string& sessionId,
	                      const std::string& engineId, const std::string& fen,
	                      int movetimeMs, int depth, int threads, int hashMb,
	                      UciInfoLine& infoOut, std::string& bestmoveOut,
	                      std::string& errorOut);

	bool stopAnalysis(const std::string& sessionId);

	/// Register an active SSE stream for `sessionId`. Releasing or destroying
	/// the returned lease marks the stream disconnected.
	std::shared_ptr<StreamLease> openStream(const std::string& sessionId);

	/// Blocking pop for SSE streaming; returns false when stream should close.
	bool waitEvent(const std::string& sessionId, SseEvent& out,
	               int timeoutMs = 15000);
	bool waitEvent(const StreamLease& lease, SseEvent& out,
	               int timeoutMs = 15000);

	std::size_t sessionCount() const;
	bool hasRunningProcess(const std::string& sessionId) const;
	bool isSearching(const std::string& sessionId) const;

	void shutdown();

private:
	struct ReaperControl;

	struct Session {
		using Clock = std::chrono::steady_clock;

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
		std::optional<UciInfoLine> lastEvalInfo;
		std::string lastBestmove;
		bool captureStoppedBestmove = false;
		bool searching = false;
		bool evicted = false;
		uint64_t searchGen = 0;
		int pendingBestmoves = 0;
		int activeStreams = 0;
		Clock::time_point lastActivity = Clock::now();
		Clock::time_point disconnectedAt = Clock::now();
		Clock::time_point searchStartedAt{};
		int currentMultiPV = 3;
		int currentThreads = 4;
		int currentHashMb = 256;
		EngineProcess proc;
		std::thread readerThread;

		void pushEvent(const std::string& ev, const nlohmann::json& payload);
		void sendLine(const std::string& cmd);
		void stopProcess();
	};

	std::shared_ptr<Session> getOrCreateSession(const std::string& sessionId,
	                                            bool oneshot = false);
	std::shared_ptr<Session> findSession(const std::string& sessionId,
	                                     bool oneshot = false) const;
	const EngineSpec* findEngine(const std::string& engineId) const;
	bool spawnProcess(Session& s, const EngineSpec& spec, int multipv,
	                  int threads, int hashMb, std::string& errorOut);
	bool waitSessionEvent(const std::shared_ptr<Session>& s, SseEvent& out,
	                      int timeoutMs);
	void reaperLoop();
	bool reapOnce();

	std::vector<EngineSpec> engines_;
	UciLifecycleOptions lifecycle_;
	mutable std::mutex sessionsMu_;
	std::unordered_map<std::string, std::shared_ptr<Session>> sessions_;
	std::atomic<bool> shuttingDown_{false};
	std::atomic<uint64_t> nextSearchGen_{1};
	std::shared_ptr<ReaperControl> reaperCtrl_;
	std::thread reaperThread_;
};

} // namespace scidweb
