#pragma once

#include <filesystem>
#include <map>
#include <optional>
#include <string>
#include <vector>

namespace scidweb {

struct EngineSpec {
	std::string id;
	std::string name;
	std::string command;
	std::vector<std::string> args;
	std::string workdir;
	std::map<std::string, std::string> options;
	int defaultMultiPV = 3;
	int defaultThreads = 4;
	int defaultHashMb = 256;
};

struct CatalogDbEntry {
	std::string id;       // relative path from matched root (without .si5/.si4 ext)
	std::string name;     // display filename
	std::string codec;    // "SCID5" | "SCID4" | "PGN"
	std::string fullPath; // canonical path to pass to scidBaseT::open
	uint64_t sizeBytes = 0;
};

struct CatalogBookEntry {
	std::string id;       // relative path from matched book root (e.g. "gm2600.bin" or "eco/C50.bin")
	std::string name;     // basename
	std::string category; // parent folder or "top"
	std::string fullPath;
	uint64_t sizeBytes = 0;
};

struct ServerConfig {
	std::string host = "127.0.0.1";
	int port = 8780;
	std::vector<std::filesystem::path> dbDirs;
	std::vector<std::filesystem::path> bookDirs;
	std::filesystem::path ecoFile;
	std::filesystem::path enginesConfig;
	std::filesystem::path staticDir;
	std::vector<std::string> autoload;
	size_t treeCacheSize = 1000;
	bool readOnly = false;
	std::string authToken;
	std::vector<std::string> allowedHosts;
	std::vector<std::string> allowedOrigins;
};

/// Verify that `candidate` resolves inside one of `roots` (canonical containment).
std::optional<std::filesystem::path>
resolveWithinRoots(const std::string& relPath,
                   const std::vector<std::filesystem::path>& roots);

/// Discover all .si5, .si4, and .pgn databases under configured dbDirs.
std::vector<CatalogDbEntry>
scanDatabases(const std::vector<std::filesystem::path>& dbDirs);

/// Discover all .bin Polyglot books under configured bookDirs.
std::vector<CatalogBookEntry>
scanBooks(const std::vector<std::filesystem::path>& bookDirs);

/// Resolve a database relative ID/path into a validated CatalogDbEntry.
std::optional<CatalogDbEntry>
resolveDatabase(const std::string& relId,
                const std::vector<std::filesystem::path>& dbDirs);

/// Resolve a book relative ID/path into a validated CatalogBookEntry.
std::optional<CatalogBookEntry>
resolveBook(const std::string& relId,
            const std::vector<std::filesystem::path>& bookDirs);

/// Load engine definitions from JSON file, or auto-detect local Stockfish if absent.
std::vector<EngineSpec> loadEngines(const std::filesystem::path& configPath);

} // namespace scidweb
