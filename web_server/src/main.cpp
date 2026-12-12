#include "base_manager.hpp"
#include "book_manager.hpp"
#include "config.hpp"
#include "routes.hpp"
#include "security.hpp"
#include "uci_manager.hpp"

#include <atomic>
#include <cerrno>
#include <charconv>
#include <csignal>
#include <cstdlib>
#include <filesystem>
#include <fcntl.h>
#include <fstream>
#include <httplib.h>
#include <iostream>
#include <sstream>
#include <thread>
#include <unistd.h>

namespace {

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
	std::cout << "Usage: " << prog << " [options]\n"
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
	          << "  --auth-token <token>    Session token required for API calls (default: SCID_WEB_TOKEN or random)\n"
	          << "  --allowed-host <host>   Additional allowed Host header (repeatable, e.g. reverse proxy host)\n"
	          << "  --allowed-origin <orig> Additional allowed Origin header (repeatable, e.g. https://host:8780)\n"
	          << "  --help                  Show this help\n";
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
	std::signal(SIGPIPE, SIG_IGN);

	scidweb::ServerConfig cfg;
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
		} else {
			std::cerr << "Unknown option: " << arg << "\n";
			printUsage(argv[0]);
			return 2;
		}
	}

	bool generatedToken = false;
	if (cfg.authToken.empty()) {
		cfg.authToken = scidweb::generateSessionToken();
		generatedToken = true;
	}

	scidweb::BaseManager bases(cfg);
	scidweb::BookManager books(cfg.bookDirs);
	scidweb::UciManager uci(scidweb::loadEngines(cfg.enginesConfig));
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
		std::cout << "[scid-web] serving static frontend from " << cfg.staticDir << "\n";
	}

	int sigPipe[2] = {-1, -1};
	std::thread sigWatcher;
	if (createCloexecPipe(sigPipe)) {
		g_sigWriteFd = sigPipe[1];
		sigWatcher = std::thread([readFd = sigPipe[0], &server]() {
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

	std::cout << "[scid-web] listening on http://" << cfg.host << ":" << cfg.port
	          << " (eco=" << (bases.ecoLoaded() ? "loaded" : "none")
	          << ", engines=" << uci.listEngines().size() << ")\n";
	if (generatedToken) {
		std::cout << "[scid-web] session token: " << cfg.authToken << "\n";
	}
	std::cout << std::flush;

	const bool listenOk = server.listen(cfg.host, cfg.port);
	if (g_sigWriteFd >= 0) {
		const char b = 0;
		ssize_t ignored = ::write(g_sigWriteFd, &b, 1);
		(void)ignored;
		g_sigWriteFd = -1;
	}
	if (sigWatcher.joinable()) {
		sigWatcher.join();
	}
	if (sigPipe[1] >= 0) {
		::close(sigPipe[1]);
	}
	uci.shutdown();
	if (!listenOk) {
		std::cerr << "[scid-web] failed to bind " << cfg.host << ":" << cfg.port << "\n";
		return 1;
	}
	return 0;
}
