#include "config.hpp"

#include <algorithm>
#include <charconv>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <nlohmann/json.hpp>
#include <set>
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
#include <unistd.h>
#endif

namespace fs = std::filesystem;

namespace scidweb {

namespace {

bool isWithinRoot(const fs::path& canonicalTarget, const fs::path& canonicalRoot) {
	auto rootIt = canonicalRoot.begin();
	auto targetIt = canonicalTarget.begin();
	for (; rootIt != canonicalRoot.end(); ++rootIt, ++targetIt) {
		if (targetIt == canonicalTarget.end() || *targetIt != *rootIt) {
			return false;
		}
	}
	return true;
}

bool hasTraversalComponent(const std::string& relPath) {
	if (relPath.empty() || relPath[0] == '/' || relPath.find('\0') != std::string::npos) {
		return true;
	}
	fs::path p(relPath);
	// Windows: "C:x", "C:\x", "\x" and "\\server\share" are not relative.
	if (p.has_root_name() || p.has_root_directory()) {
		return true;
	}
	for (const auto& part : p) {
		if (part == "..") {
			return true;
		}
	}
	return false;
}

// How far below a database or book folder a scan looks: the folder and four
// levels of subfolders. A folder such as the home folder or Downloads would
// otherwise be walked to the bottom, every file of it, on each catalog.
constexpr int kMaxScanDepth = 4;

// A hidden folder: a dot name (.git, .cache, ...), and on Windows also the
// hidden attribute.
bool isHiddenFolder(const fs::path& p) {
	const std::string name = p.filename().string();
	if (!name.empty() && name[0] == '.') return true;
#if defined(_WIN32)
	const DWORD attrs = ::GetFileAttributesW(p.c_str());
	if (attrs != INVALID_FILE_ATTRIBUTES && (attrs & FILE_ATTRIBUTE_HIDDEN)) return true;
#endif
	return false;
}

// Called for each folder a scan meets: hidden folders and those at the
// depth limit are not entered.
void limitScan(fs::recursive_directory_iterator& it) {
	if (it.depth() >= kMaxScanDepth || isHiddenFolder(it->path())) {
		it.disable_recursion_pending();
	}
}

uint64_t safeFileSize(const fs::path& p) {
	std::error_code ec;
	auto sz = fs::file_size(p, ec);
	return ec ? 0 : static_cast<uint64_t>(sz);
}

#if defined(_WIN32)
constexpr char kPathSeparator = ';';
constexpr const char* kExeSuffix = ".exe";
#else
constexpr char kPathSeparator = ':';
constexpr const char* kExeSuffix = "";
#endif

bool isExecutableFile(const fs::path& p) {
	std::error_code ec;
#if defined(_WIN32)
	return fs::is_regular_file(p, ec); // no execute bit; the .exe name says it
#else
	return fs::is_regular_file(p, ec) && ::access(p.c_str(), X_OK) == 0;
#endif
}

// `binary` in `dir`, as an executable file name for this platform.
std::optional<fs::path> findInDir(const fs::path& dir, const std::string& binary) {
	fs::path candidate = dir / (binary + kExeSuffix);
	if (isExecutableFile(candidate)) return candidate;
	return std::nullopt;
}

std::optional<fs::path> findInPath(const std::string& binary) {
	const char* pathEnv = std::getenv("PATH");
	if (!pathEnv) return std::nullopt;
	std::string pathStr(pathEnv);
	size_t start = 0;
	while (start <= pathStr.size()) {
		size_t end = pathStr.find(kPathSeparator, start);
		std::string dir = (end == std::string::npos)
		                      ? pathStr.substr(start)
		                      : pathStr.substr(start, end - start);
		if (!dir.empty()) {
			if (auto found = findInDir(dir, binary)) return found;
		}
		if (end == std::string::npos) break;
		start = end + 1;
	}
	return std::nullopt;
}

} // namespace

std::optional<fs::path>
resolveWithinRoots(const std::string& relPath,
                   const std::vector<fs::path>& roots) {
	if (hasTraversalComponent(relPath)) {
		return std::nullopt;
	}
	for (const auto& root : roots) {
		std::error_code ec;
		fs::path canonicalRoot = fs::weakly_canonical(root, ec);
		if (ec || !fs::exists(canonicalRoot, ec)) continue;

		fs::path candidate = fs::weakly_canonical(canonicalRoot / relPath, ec);
		if (ec) continue;
		if (isWithinRoot(candidate, canonicalRoot)) {
			return candidate;
		}
	}
	return std::nullopt;
}

std::vector<CatalogDbEntry>
scanDatabases(const std::vector<fs::path>& dbDirs) {
	std::vector<CatalogDbEntry> results;
	std::set<std::string> seenCanonical;
	// IDs are paths relative to the folder a database was found in. Two
	// folders can hold the same relative path (games.pgn in each), so only
	// the first folder's databases have plain IDs; the others', and any
	// path that itself starts with '@', get "@<folder index>/" in front.
	// Each ID then opens the very file it was listed for (resolveDatabase).

	for (size_t rootIndex = 0; rootIndex < dbDirs.size(); ++rootIndex) {
		const auto& root = dbDirs[rootIndex];
		std::error_code ec;
		fs::path canonicalRoot = fs::weakly_canonical(root, ec);
		if (ec || !fs::is_directory(canonicalRoot, ec)) continue;

		fs::recursive_directory_iterator it(
		    canonicalRoot, fs::directory_options::skip_permission_denied, ec);
		for (; !ec && it != fs::recursive_directory_iterator(); it.increment(ec)) {
			std::error_code entryEc;
			if (it->is_directory(entryEc)) {
				limitScan(it);
				continue;
			}
			if (!it->is_regular_file(entryEc)) continue;
			fs::path p = it->path();
			std::string ext = p.extension().string();
			std::transform(ext.begin(), ext.end(), ext.begin(), ::tolower);

			std::string codec;
			fs::path logicalPath = p;
			uint64_t totalSize = safeFileSize(p);

			if (ext == ".si5") {
				codec = "SCID5";
				logicalPath.replace_extension("");
				totalSize += safeFileSize(fs::path(logicalPath.string() + ".sg5"));
				totalSize += safeFileSize(fs::path(logicalPath.string() + ".sn5"));
			} else if (ext == ".si4") {
				codec = "SCID4";
				logicalPath.replace_extension("");
				totalSize += safeFileSize(fs::path(logicalPath.string() + ".sg4"));
				totalSize += safeFileSize(fs::path(logicalPath.string() + ".sn4"));
			} else if (ext == ".pgn") {
				codec = "PGN";
			} else {
				continue;
			}

			fs::path canonicalLogical = fs::weakly_canonical(logicalPath, ec);
			if (ec || !isWithinRoot(canonicalLogical, canonicalRoot)) continue;

			std::string key = codec + ":" + canonicalLogical.string();
			if (!seenCanonical.insert(key).second) continue;

			fs::path rel = fs::relative(logicalPath, canonicalRoot, ec);
			if (ec) continue;

			CatalogDbEntry entry;
			entry.id = rel.generic_string();
			if (rootIndex > 0 || entry.id.starts_with('@')) {
				entry.id = "@" + std::to_string(rootIndex) + "/" + entry.id;
			}
			entry.name = logicalPath.filename().string();
			entry.codec = codec;
			entry.fullPath = canonicalLogical.string();
			entry.sizeBytes = totalSize;
			results.push_back(std::move(entry));
		}
	}

	std::sort(results.begin(), results.end(), [](const auto& a, const auto& b) {
		if (a.sizeBytes != b.sizeBytes) return a.sizeBytes > b.sizeBytes;
		return a.id < b.id;
	});
	return results;
}

std::vector<CatalogBookEntry>
scanBooks(const std::vector<fs::path>& bookDirs) {
	std::vector<CatalogBookEntry> results;
	std::set<std::string> seen;

	for (const auto& root : bookDirs) {
		std::error_code ec;
		fs::path canonicalRoot = fs::weakly_canonical(root, ec);
		if (ec || !fs::is_directory(canonicalRoot, ec)) continue;

		fs::recursive_directory_iterator it(
		    canonicalRoot, fs::directory_options::skip_permission_denied, ec);
		for (; !ec && it != fs::recursive_directory_iterator(); it.increment(ec)) {
			std::error_code entryEc;
			if (it->is_directory(entryEc)) {
				limitScan(it);
				continue;
			}
			if (!it->is_regular_file(entryEc)) continue;
			fs::path p = it->path();
			std::string ext = p.extension().string();
			std::transform(ext.begin(), ext.end(), ext.begin(), ::tolower);
			if (ext != ".bin") continue;

			fs::path canonicalFile = fs::weakly_canonical(p, ec);
			if (ec || !isWithinRoot(canonicalFile, canonicalRoot)) continue;
			if (!seen.insert(canonicalFile.string()).second) continue;

			fs::path rel = fs::relative(p, canonicalRoot, ec);
			if (ec) continue;

			CatalogBookEntry entry;
			entry.id = rel.generic_string();
			entry.name = p.filename().string();
			entry.category = rel.has_parent_path() ? rel.parent_path().generic_string() : "top";
			entry.fullPath = canonicalFile.string();
			entry.sizeBytes = safeFileSize(canonicalFile);
			results.push_back(std::move(entry));
		}
	}

	std::sort(results.begin(), results.end(), [](const auto& a, const auto& b) {
		if ((a.category == "top") != (b.category == "top")) {
			return a.category == "top";
		}
		if (a.category != b.category) return a.category < b.category;
		return a.name < b.name;
	});
	return results;
}

namespace {

// resolveDatabase within the given folders (one, as it is called).
std::optional<CatalogDbEntry>
resolveDatabaseIn(const std::string& relId, const std::vector<fs::path>& dbDirs) {
	if (hasTraversalComponent(relId)) return std::nullopt;

	// Strip trailing .si5/.si4 if caller included it
	std::string cleanRel = relId;
	std::string lowerRel = cleanRel;
	std::transform(lowerRel.begin(), lowerRel.end(), lowerRel.begin(), ::tolower);
	if (lowerRel.ends_with(".si5") || lowerRel.ends_with(".si4")) {
		cleanRel.resize(cleanRel.size() - 4);
	}

	auto resolved = resolveWithinRoots(cleanRel, dbDirs);
	if (!resolved) return std::nullopt;

	std::error_code ec;
	CatalogDbEntry entry;
	entry.id = cleanRel;
	entry.name = resolved->filename().string();
	entry.fullPath = resolved->string();

	auto isFileWithinAnyRoot = [&](const fs::path& p, bool required) -> bool {
		std::error_code fileEc;
		if (!fs::exists(p, fileEc)) return !required;
		if (!fs::is_regular_file(p, fileEc)) return false;
		fs::path canonicalFile = fs::weakly_canonical(p, fileEc);
		if (fileEc) return false;
		for (const auto& root : dbDirs) {
			std::error_code rootEc;
			fs::path canonicalRoot = fs::weakly_canonical(root, rootEc);
			if (!rootEc && fs::exists(canonicalRoot, rootEc) &&
			    isWithinRoot(canonicalFile, canonicalRoot)) {
				return true;
			}
		}
		return false;
	};

	if (lowerRel.ends_with(".pgn") && isFileWithinAnyRoot(*resolved, true)) {
		entry.codec = "PGN";
		entry.sizeBytes = safeFileSize(*resolved);
		return entry;
	}
	fs::path si5(resolved->string() + ".si5");
	fs::path sg5(resolved->string() + ".sg5");
	fs::path sn5(resolved->string() + ".sn5");
	if (isFileWithinAnyRoot(si5, true) && isFileWithinAnyRoot(sg5, false) &&
	    isFileWithinAnyRoot(sn5, false)) {
		entry.codec = "SCID5";
		entry.sizeBytes = safeFileSize(si5) + safeFileSize(sg5) + safeFileSize(sn5);
		return entry;
	}
	fs::path si4(resolved->string() + ".si4");
	fs::path sg4(resolved->string() + ".sg4");
	fs::path sn4(resolved->string() + ".sn4");
	if (isFileWithinAnyRoot(si4, true) && isFileWithinAnyRoot(sg4, false) &&
	    isFileWithinAnyRoot(sn4, false)) {
		entry.codec = "SCID4";
		entry.sizeBytes = safeFileSize(si4) + safeFileSize(sg4) + safeFileSize(sn4);
		return entry;
	}
	return std::nullopt;
}

} // namespace

// An ID from scanDatabases: "@<n>/<path>" is <path> in folder n, and a
// plain path is in the first folder. A plain path the catalog did not list
// (--autoload, say) is looked for in the other folders too, in order.
std::optional<CatalogDbEntry>
resolveDatabase(const std::string& relId, const std::vector<fs::path>& dbDirs) {
	if (!relId.empty() && relId[0] == '@') {
		const size_t slash = relId.find('/');
		size_t index = 0;
		const char* first = relId.data() + 1;
		const char* last = relId.data() + (slash == std::string::npos ? relId.size() : slash);
		auto [ptr, err] = std::from_chars(first, last, index);
		if (slash == std::string::npos || err != std::errc() || ptr != last ||
		    index >= dbDirs.size()) {
			return std::nullopt;
		}
		auto entry = resolveDatabaseIn(relId.substr(slash + 1), {dbDirs[index]});
		if (entry) entry->id = relId;
		return entry;
	}
	for (const auto& root : dbDirs) {
		if (auto entry = resolveDatabaseIn(relId, {root})) return entry;
	}
	return std::nullopt;
}

std::optional<CatalogBookEntry>
resolveBook(const std::string& relId,
            const std::vector<fs::path>& bookDirs) {
	auto resolved = resolveWithinRoots(relId, bookDirs);
	if (!resolved) return std::nullopt;

	std::error_code ec;
	if (!fs::is_regular_file(*resolved, ec)) return std::nullopt;
	std::string ext = resolved->extension().string();
	std::transform(ext.begin(), ext.end(), ext.begin(), ::tolower);
	if (ext != ".bin") return std::nullopt;

	CatalogBookEntry entry;
	entry.id = relId;
	entry.name = resolved->filename().string();
	entry.fullPath = resolved->string();
	entry.sizeBytes = safeFileSize(*resolved);
	return entry;
}

std::vector<EngineSpec> loadEngines(const fs::path& configPath,
                                    const std::vector<fs::path>& bundledEngineDirs) {
	std::vector<EngineSpec> specs;
	std::error_code ec;
	if (!configPath.empty() && fs::is_regular_file(configPath, ec)) {
		std::ifstream in(configPath);
		if (in) {
			try {
				nlohmann::json j = nlohmann::json::parse(in);
				const auto& arr = j.is_array() ? j : j.value("engines", nlohmann::json::array());
				for (const auto& item : arr) {
					EngineSpec spec;
					spec.id = item.value("id", "");
					spec.name = item.value("name", spec.id);
					spec.command = item.value("command", "");
					spec.workdir = item.value("workdir", "");
					spec.defaultMultiPV = item.value("defaultMultiPV", 3);
					spec.defaultThreads = item.value("defaultThreads", 4);
					spec.defaultHashMb = item.value("defaultHashMb", 256);
					if (item.contains("args") && item["args"].is_array()) {
						for (const auto& a : item["args"]) {
							spec.args.push_back(a.get<std::string>());
						}
					}
					if (item.contains("options") && item["options"].is_object()) {
						for (auto it = item["options"].begin(); it != item["options"].end(); ++it) {
							spec.options[it.key()] = it.value().is_string()
							                             ? it.value().get<std::string>()
							                             : it.value().dump();
						}
					}
					if (!spec.id.empty() && !spec.command.empty()) {
						specs.push_back(std::move(spec));
					} else {
						std::cerr << "[scid-web] warning: skipping engine entry in "
						          << configPath.string() << " missing 'id' or 'command'\n";
					}
				}
				return specs;
			} catch (const std::exception& e) {
				std::cerr << "[scid-web] warning: failed to parse engines config "
				          << configPath.string() << ": " << e.what()
				          << " (falling back to auto-detection)\n";
			} catch (...) {
				std::cerr << "[scid-web] warning: failed to parse engines config "
				          << configPath.string() << " (falling back to auto-detection)\n";
			}
		}
	}

	// Auto-detect local Stockfish and optional SSH UCI wrappers
	if (auto sf = findInPath("stockfish")) {
		EngineSpec local;
		local.id = "sf-local";
		local.name = "Stockfish (local)";
		local.command = sf->string();
		local.defaultMultiPV = 3;
		local.defaultThreads = 4;
		local.defaultHashMb = 256;
		specs.push_back(std::move(local));
	}
	// The Stockfish a release bundles (the Windows release ships one in
	// engines\ beside bin\, where the desktop app also looks).
	for (const auto& dir : bundledEngineDirs) {
		if (auto sf = findInDir(dir, "stockfish")) {
			const bool alreadyListed =
			    std::any_of(specs.begin(), specs.end(),
			                [&](const EngineSpec& e) { return e.command == sf->string(); });
			if (alreadyListed) break;
			EngineSpec bundled;
			bundled.id = "sf-bundled";
			bundled.name = "Stockfish";
			bundled.command = sf->string();
			bundled.workdir = dir.string(); // its NNUE network files sit beside it
			bundled.defaultMultiPV = 3;
			bundled.defaultThreads = 4;
			bundled.defaultHashMb = 256;
			specs.push_back(std::move(bundled));
			break;
		}
	}
	if (const char* home = std::getenv("HOME")) {
		fs::path palatka = fs::path(home) / ".local/bin/sf-palatka-uci";
		if (isExecutableFile(palatka)) {
			EngineSpec e;
			e.id = "sf-palatka";
			e.name = "Stockfish 19 (palatka SSH)";
			e.command = palatka.string();
			e.defaultMultiPV = 3;
			e.defaultThreads = 6;
			e.defaultHashMb = 1024;
			specs.push_back(std::move(e));
		}
		fs::path bframe = fs::path(home) / ".local/bin/sf-bframe-uci";
		if (isExecutableFile(bframe)) {
			EngineSpec e;
			e.id = "sf-bframe";
			e.name = "Stockfish 19 (bframe SSH)";
			e.command = bframe.string();
			e.defaultMultiPV = 3;
			e.defaultThreads = 4;
			e.defaultHashMb = 512;
			specs.push_back(std::move(e));
		}
	}
	return specs;
}

} // namespace scidweb
