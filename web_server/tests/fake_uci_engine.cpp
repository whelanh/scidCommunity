// A minimal UCI engine for the scid-web engine tests (test_web_backend.cpp).
//
// It answers only when it was started the way the test starts it: with the
// arguments in kExpectedArgs, character for character, and in a working
// directory holding kMarkerFile. That checks the command line quoting (on
// Windows the arguments travel as one string that the child splits again) and
// the workdir handling, which the bundled Stockfish relies on to find its
// network files. Started any other way it prints why on stderr and exits.
//
// A marker file that starts with "slow" makes "isready" take four seconds, like
// an engine that loads a large network.

#include <chrono>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <string>
#include <thread>

namespace {

const char* const kExpectedArgs[] = {
    "plain",
    "with space",
    "with \"quotes\"",
    "trailing backslash\\",
    "",
};
const char* const kMarkerFile = "fake_engine_marker.txt";

} // namespace

int main(int argc, char* argv[]) {
	constexpr int expectedCount = sizeof(kExpectedArgs) / sizeof(kExpectedArgs[0]);
	if (argc != expectedCount + 1) {
		std::cerr << "fake_uci_engine: expected " << expectedCount << " arguments, got "
		          << (argc - 1) << "\n";
		return 2;
	}
	for (int i = 0; i < expectedCount; ++i) {
		if (std::string(argv[i + 1]) != kExpectedArgs[i]) {
			std::cerr << "fake_uci_engine: argument " << i << " is [" << argv[i + 1]
			          << "], expected [" << kExpectedArgs[i] << "]\n";
			return 2;
		}
	}
	std::error_code ec;
	if (!std::filesystem::exists(kMarkerFile, ec)) {
		std::cerr << "fake_uci_engine: " << kMarkerFile << " not in the working directory\n";
		return 3;
	}

	std::string marker;
	std::ifstream(kMarkerFile) >> marker;

	std::string line;
	while (std::getline(std::cin, line)) {
		if (!line.empty() && line.back() == '\r') line.pop_back();
		if (line == "uci") {
			std::cout << "id name Fake UCI engine\nuciok" << std::endl;
		} else if (line == "isready") {
			if (marker == "slow") {
				std::this_thread::sleep_for(std::chrono::seconds(4));
			}
			std::cout << "readyok" << std::endl;
		} else if (line.rfind("go movetime ", 0) == 0 ||
		           line.rfind("go depth ", 0) == 0) {
			// One-shot search answers at once. Like Stockfish, it can stop inside
			// an aspiration window, so the last line is only a bound.
			std::cout << "info depth 10 seldepth 14 multipv 1 score cp 31 nodes 200 nps 20000 "
			             "time 10 pv c7c5 g1f3"
			          << std::endl;
			std::cout << "info depth 11 seldepth 14 multipv 1 score cp 90 lowerbound "
			             "nodes 300 nps 20000 time 15 pv c7c5"
			          << std::endl;
			std::cout << "bestmove c7c5" << std::endl;
		} else if (line.rfind("go", 0) == 0) {
			// Black to move in the test position: Black's +31 is White's -31.
			std::cout << "info depth 1 seldepth 2 multipv 1 score cp 31 nodes 20 nps 2000 "
			             "time 10 pv c7c5 g1f3"
			          << std::endl;
		} else if (line == "stop") {
			std::cout << "bestmove c7c5" << std::endl;
		} else if (line == "quit") {
			break;
		}
	}
	return 0;
}
