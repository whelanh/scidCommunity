#include "base_manager.hpp"
#include "book_manager.hpp"
#include "config.hpp"
#include "routes.hpp"
#include "security.hpp"
#include "uci_manager.hpp"

#include <atomic>
#include <cerrno>
#include <charconv>
#include <chrono>
#include <csignal>
#include <cstdio>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <httplib.h>
#include <iostream>
#include <memory>
#include <mutex>
#include <optional>
#include <sstream>
#include <thread>
#include <vector>

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#ifndef NOGDI
#define NOGDI // wingdi.h defines ERROR, a constant in src/error.h
#endif
#include <windows.h>
#else
#include <fcntl.h>
#include <sys/socket.h>
#include <unistd.h>
#endif

#if defined(__APPLE__)
#include <mach-o/dyld.h>
#endif

namespace {

// Stops the server on Ctrl+C (and SIGTERM, or closing the console window on
// Windows), so main() can shut the engines down cleanly.
#if defined(_WIN32)

httplib::Server* g_ctrlServer = nullptr;

// Windows runs console control handlers on a thread of their own, so calling
// stop() here is safe, unlike in a POSIX signal handler. The engines are in a
// kill-on-close job (engine_process.cpp), so they end with scid-web even when
// Windows does not wait for main() to finish (closing the console window).
BOOL WINAPI handleConsoleCtrl(DWORD type) {
	if (type == CTRL_C_EVENT || type == CTRL_BREAK_EVENT || type == CTRL_CLOSE_EVENT) {
		if (g_ctrlServer) g_ctrlServer->stop();
		return TRUE;
	}
	return FALSE;
}

class ShutdownHook {
public:
	explicit ShutdownHook(httplib::Server& server) {
		g_ctrlServer = &server;
		::SetConsoleCtrlHandler(handleConsoleCtrl, TRUE);
	}
	~ShutdownHook() {
		::SetConsoleCtrlHandler(handleConsoleCtrl, FALSE);
		g_ctrlServer = nullptr;
	}
};

#else

int g_sigWriteFd = -1;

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

void handleSignal(int) {
	if (g_sigWriteFd >= 0) {
		const char b = 1;
		ssize_t ignored = ::write(g_sigWriteFd, &b, 1);
		(void)ignored;
	}
}

// A signal handler may only do async-signal-safe things, so it writes a byte
// to a pipe, and a watcher thread stops the server.
class ShutdownHook {
public:
	explicit ShutdownHook(httplib::Server& server) {
		if (createCloexecPipe(pipe_)) {
			g_sigWriteFd = pipe_[1];
			watcher_ = std::thread([readFd = pipe_[0], &server]() {
				char b = 0;
				for (;;) {
					ssize_t n = ::read(readFd, &b, 1);
					if (n < 0 && errno == EINTR) continue;
					if (n <= 0 || b == 0) break;
					server.stop();
					break;
				}
				::close(readFd);
			});
		}
		std::signal(SIGINT, handleSignal);
		std::signal(SIGTERM, handleSignal);
	}
	~ShutdownHook() {
		if (g_sigWriteFd >= 0) {
			const char b = 0; // tells the watcher to end
			ssize_t ignored = ::write(g_sigWriteFd, &b, 1);
			(void)ignored;
			g_sigWriteFd = -1;
		}
		if (watcher_.joinable()) watcher_.join();
		if (pipe_[1] >= 0) ::close(pipe_[1]);
	}

private:
	int pipe_[2] = {-1, -1};
	std::thread watcher_;
};

#endif

template <typename IntT>
bool parseStrictInt(const std::string& s, IntT minVal, IntT maxVal, IntT& out) {
	if (s.empty()) return false;
	IntT val{};
	const char* begin = s.data();
	const char* end = begin + s.size();
	auto [ptr, ec] = std::from_chars(begin, end, val);
	if (ec != std::errc() || ptr != end || val < minVal || val > maxVal) {
		return false;
	}
	out = val;
	return true;
}

void splitCsv(const std::string& s, std::vector<std::string>& out) {
	std::istringstream iss(s);
	std::string item;
	while (std::getline(iss, item, ',')) {
		if (!item.empty()) out.push_back(item);
	}
}

void printUsage(const char* prog) {
	std::cout << "Usage: " << prog << " [options] [database-folder ...]\n"
	          << "  Folders named without --db-dir are database folders too.\n"
	          << "  The web page, scid.eco and the books are found next to the\n"
	          << "  program when their options are left out.\n"
	          << "  --host <addr>           Bind address (default 127.0.0.1)\n"
	          << "  --port <port>           Listen port (default 8780)\n"
	          << "  --db-dir <dir>          Allowed database root directory (repeatable)\n"
	          << "  --book-dir <dir>        Allowed Polyglot .bin book directory (repeatable)\n"
	          << "  --eco-file <path>       Path to scid.eco\n"
	          << "  --engines-config <path> Path to engines.json\n"
	          << "  --static-dir <dir>      Path to built web/dist frontend directory\n"
	          << "  --autoload <id1,id2>    Comma-separated database IDs to open at startup\n"
	          << "  --tree-cache <n>        TreeCache position slots per DB (default 1000)\n"
	          << "  --read-only             Force all databases to open read-only\n"
	          << "  --stop-with-stdin       Stop when standard input closes (for a parent program\n"
	          << "                          that starts scid-web through a pipe)\n"
	          << "  --auth-token <token>    Session token required for API calls (default: SCID_WEB_TOKEN or random)\n"
	          << "  --allowed-host <host>   Additional allowed Host header (repeatable, e.g. reverse proxy host)\n"
	          << "  --allowed-origin <orig> Additional allowed Origin header (repeatable, e.g. https://host:8780)\n"
	          << "  --help                  Show this help\n";
}

// Folder of the running scid-web binary, or empty if it cannot be found.
std::filesystem::path executableDir() {
	namespace fs = std::filesystem;
	std::error_code ec;
#if defined(_WIN32)
	std::wstring buf(MAX_PATH, L'\0');
	for (;;) {
		DWORD n = ::GetModuleFileNameW(nullptr, buf.data(), static_cast<DWORD>(buf.size()));
		if (n == 0) return {};
		if (n < buf.size()) {
			buf.resize(n);
			return fs::path(buf).parent_path();
		}
		buf.resize(buf.size() * 2);
	}
#elif defined(__APPLE__)
	uint32_t size = 0;
	_NSGetExecutablePath(nullptr, &size);
	std::string buf(size, '\0');
	if (_NSGetExecutablePath(buf.data(), &size) == 0) {
		fs::path p = fs::canonical(buf.c_str(), ec);
		if (!ec) return p.parent_path();
	}
#else
	fs::path p = fs::read_symlink("/proc/self/exe", ec);
	if (!ec) return p.parent_path();
#endif
	return {};
}

// A folder that may hold Scid's shared files, and where the built web page
// sits inside it.
struct ShareDir {
	std::filesystem::path root;
	std::filesystem::path web;
};

// Most likely first: an installed tree (<prefix>/bin/scid-web beside
// <prefix>/share/scid, as in the packages), then the source tree of a build
// directory made inside it (build-web/scid-web), then the binary's own folder,
// which holds the shared files in the macOS app (Contents/scid), as the
// desktop app's start.tcl also allows. In a source tree the page is web/dist:
// web/ itself holds Vite's source index.html, which serves nothing.
std::vector<ShareDir> shareDirCandidates() {
	std::vector<ShareDir> out;
	const auto exeDir = executableDir();
	if (!exeDir.empty()) {
		const auto share = exeDir.parent_path() / "share" / "scid";
		out.push_back({share, share / "web"});
		const auto source = exeDir.parent_path();
		out.push_back({source, source / "web" / "dist"});
		out.push_back({exeDir, exeDir / "web"});
	}
	return out;
}

// Fills the paths not given on the command line from the share folder, so
// that `scid-web ~/chess` is enough once the program is installed.
void applyDefaultPaths(scidweb::ServerConfig& cfg) {
	namespace fs = std::filesystem;
	std::error_code ec;
	for (const auto& [share, web] : shareDirCandidates()) {
		if (cfg.staticDir.empty() && fs::is_regular_file(web / "index.html", ec)) {
			cfg.staticDir = web;
		}
		if (cfg.ecoFile.empty() && fs::is_regular_file(share / "scid.eco", ec)) {
			cfg.ecoFile = share / "scid.eco";
		}
		if (cfg.bookDirs.empty() && fs::is_directory(share / "books", ec)) {
			cfg.bookDirs.push_back(share / "books");
		}
	}
}

std::string readFileString(const std::filesystem::path& p) {
	std::ifstream ifs(p, std::ios::binary);
	if (!ifs) return "";
	std::ostringstream oss;
	oss << ifs.rdbuf();
	return oss.str();
}

} // namespace

int main(int argc, char* argv[]) {
#if defined(_WIN32)
	// Paths are UTF-8 (scid-web.manifest); print them as such.
	::SetConsoleOutputCP(CP_UTF8);
#else
	std::signal(SIGPIPE, SIG_IGN);
#endif

	scidweb::ServerConfig cfg;
	bool stopWithStdin = false;
	if (const char* envTok = std::getenv("SCID_WEB_TOKEN")) {
		if (envTok[0] != '\0') cfg.authToken = envTok;
	}
	for (int i = 1; i < argc; ++i) {
		std::string arg = argv[i];
		auto needVal = [&](const char* name) -> std::string {
			if (i + 1 >= argc) {
				std::cerr << "Missing value for " << name << "\n";
				std::exit(2);
			}
			return argv[++i];
		};

		if (arg == "--host") {
			cfg.host = needVal("--host");
		} else if (arg == "--port") {
			const std::string val = needVal("--port");
			if (!parseStrictInt<int>(val, 1, 65535, cfg.port)) {
				std::cerr << "Invalid --port: " << val << " (expected 1..65535)\n";
				return 2;
			}
		} else if (arg == "--db-dir") {
			cfg.dbDirs.emplace_back(needVal("--db-dir"));
		} else if (arg == "--book-dir") {
			cfg.bookDirs.emplace_back(needVal("--book-dir"));
		} else if (arg == "--eco-file") {
			cfg.ecoFile = needVal("--eco-file");
		} else if (arg == "--engines-config") {
			cfg.enginesConfig = needVal("--engines-config");
		} else if (arg == "--static-dir") {
			cfg.staticDir = needVal("--static-dir");
		} else if (arg == "--autoload") {
			splitCsv(needVal("--autoload"), cfg.autoload);
		} else if (arg == "--tree-cache") {
			const std::string val = needVal("--tree-cache");
			if (!parseStrictInt<size_t>(val, 0, std::numeric_limits<size_t>::max(),
			                            cfg.treeCacheSize)) {
				std::cerr << "Invalid --tree-cache: " << val << "\n";
				return 2;
			}
		} else if (arg == "--stop-with-stdin") {
			stopWithStdin = true;
		} else if (arg == "--read-only") {
			cfg.readOnly = true;
		} else if (arg == "--auth-token") {
			cfg.authToken = needVal("--auth-token");
		} else if (arg == "--allowed-host") {
			cfg.allowedHosts.emplace_back(needVal("--allowed-host"));
		} else if (arg == "--allowed-origin") {
			cfg.allowedOrigins.emplace_back(needVal("--allowed-origin"));
		} else if (arg == "--help" || arg == "-h") {
			printUsage(argv[0]);
			return 0;
		} else if (!arg.empty() && arg[0] != '-') {
			cfg.dbDirs.emplace_back(arg);
		} else {
			std::cerr << "Unknown option: " << arg << "\n";
			printUsage(argv[0]);
			return 2;
		}
	}

	applyDefaultPaths(cfg);
	if (cfg.dbDirs.empty()) {
		std::cerr << "[scid-web] no database folder given: pass one, e.g. "
		          << argv[0] << " ~/chess\n";
	}
	{
		std::error_code ec;
		if (!std::filesystem::is_regular_file(cfg.staticDir / "index.html", ec)) {
			std::cerr << "[scid-web] web page not found"
			          << (cfg.staticDir.empty() ? "" : " in " + cfg.staticDir.string())
			          << ": pass --static-dir <web/dist>\n";
		}
	}

	bool generatedToken = false;
	if (cfg.authToken.empty()) {
		cfg.authToken = scidweb::generateSessionToken();
		generatedToken = true;
	}

	scidweb::BaseManager bases(cfg);
	scidweb::BookManager books(cfg.bookDirs);
	// <prefix>/engines beside <prefix>/bin, as the desktop app's start.tcl
	// looks for engines (the Windows release bundles Stockfish there).
	std::vector<std::filesystem::path> bundledEngineDirs;
	if (const auto exeDir = executableDir(); !exeDir.empty()) {
		bundledEngineDirs.push_back(exeDir.parent_path() / "engines");
	}
	scidweb::UciManager uci(scidweb::loadEngines(cfg.enginesConfig, bundledEngineDirs));
	scidweb::SecurityGuard security(cfg);

	for (const auto& dbId : cfg.autoload) {
		std::string err;
		int status = 0;
		auto res = bases.openBase(dbId, err, status);
		if (res.is_null()) {
			std::cerr << "[scid-web] autoload warning (" << dbId << "): " << err << "\n";
		} else {
			std::cout << "[scid-web] autoloaded " << dbId << " ("
			          << res.value("numGames", 0) << " games in "
			          << res.value("openMs", 0) << " ms)\n";
		}
	}

	httplib::Server server;
	server.new_task_queue = [] { return new httplib::ThreadPool(16); };

	// Security headers
	server.set_default_headers({
	    {"X-Content-Type-Options", "nosniff"},
	    {"X-Frame-Options", "DENY"},
	    {"Referrer-Policy", "same-origin"},
	});

	scidweb::registerRoutes(server, bases, books, uci, &security);

	if (!cfg.staticDir.empty() && std::filesystem::is_directory(cfg.staticDir)) {
		server.set_mount_point("/", cfg.staticDir.string());
		const std::filesystem::path indexPath = cfg.staticDir / "index.html";
		if (std::filesystem::is_regular_file(indexPath)) {
			const std::string rawIndex = readFileString(indexPath);
			const std::string tokenizedIndex =
			    scidweb::injectMetaToken(rawIndex, cfg.authToken);
			server.set_file_request_handler(
			    [tokenizedIndex, &security](const httplib::Request& req,
			                                httplib::Response& res) {
				    if (req.path == "/" || req.path == "/index.html") {
					    if (!security.authorizeStatic(req, res)) {
						    res.set_header("Cache-Control", "no-store");
						    return;
					    }
					    res.set_header("Cache-Control", "no-store");
					    res.set_content(tokenizedIndex, "text/html; charset=utf-8");
				    }
			    });
		}
		std::cout << "[scid-web] serving static frontend from " << cfg.staticDir.string() << "\n";
	}

	// cpp-httplib's default on Linux and macOS is SO_REUSEPORT, which lets a
	// second scid-web bind the same port and take a share of the connections
	// (with its own session token). SO_REUSEADDR alone still allows a quick
	// restart, and a port in use fails here. (Windows: httplib already asks
	// for SO_EXCLUSIVEADDRUSE.)
#if !defined(_WIN32)
	server.set_socket_options([](socket_t sock) {
		int on = 1;
		::setsockopt(sock, SOL_SOCKET, SO_REUSEADDR, &on, sizeof(on));
	});
#endif

	// Claim the port before saying "listening", so the message is true and a
	// port already in use is reported instead.
	if (!server.bind_to_port(cfg.host, cfg.port)) {
		std::cerr << "[scid-web] cannot listen on " << cfg.host << ":" << cfg.port
		          << ": the port is in use (is scid-web already running?) or the address"
		             " is not on this computer; pass --port <number> to use another port\n";
		uci.shutdown();
		return 1;
	}

	std::optional<ShutdownHook> shutdownHook;
	shutdownHook.emplace(server);

	// Started by scidCommunity through a pipe: stop when the pipe closes,
	// which happens however scidCommunity ends, a crash included. Nothing is
	// expected on the pipe; anything read is ignored. Detached, as the read
	// may still be waiting when the server stops for another reason; it
	// reaches the server only through stdinStop, which main() clears before
	// the server is destroyed.
	struct StdinStop {
		std::mutex mu;
		httplib::Server* server = nullptr;
	};
	auto stdinStop = std::make_shared<StdinStop>();
	stdinStop->server = &server;
	if (stopWithStdin) {
		std::thread([stdinStop]() {
			char buf[256];
			while (std::fread(buf, 1, sizeof(buf), stdin) > 0) {
			}
			// stop() does nothing until the server is running, and the pipe
			// may close (Stop picked at once) before listen_after_bind() has
			// started: keep trying until it has stopped or main() is done.
			for (;;) {
				{
					std::lock_guard<std::mutex> lock(stdinStop->mu);
					if (!stdinStop->server) return;
					if (stdinStop->server->is_running()) {
						stdinStop->server->stop();
						return;
					}
				}
				std::this_thread::sleep_for(std::chrono::milliseconds(20));
			}
		}).detach();
	}

	std::cout << "[scid-web] listening on http://" << cfg.host << ":" << cfg.port
	          << " (eco=" << (bases.ecoLoaded() ? "loaded" : "none")
	          << ", engines=" << uci.listEngines().size() << ")\n";
	if (generatedToken) {
		std::cout << "[scid-web] session token: " << cfg.authToken << "\n";
	}
	std::cout << std::flush;

	const bool listenOk = server.listen_after_bind();
	{
		std::lock_guard<std::mutex> lock(stdinStop->mu);
		stdinStop->server = nullptr;
	}
	shutdownHook.reset();
	uci.shutdown();
	if (!listenOk) {
		std::cerr << "[scid-web] stopped accepting connections on " << cfg.host << ":"
		          << cfg.port << "\n";
		return 1;
	}
	return 0;
}
