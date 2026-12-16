#include "engine_process.hpp"

#include <iostream>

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
#include <cerrno>
#include <csignal>
#include <mutex>
#include <fcntl.h>
#include <poll.h>
#include <sys/wait.h>
#include <unistd.h>
#endif

namespace scidweb {

EngineProcess::~EngineProcess() { terminate(); }

#if defined(_WIN32)

namespace {

std::wstring widen(const std::string& s) {
	if (s.empty()) return {};
	int n = ::MultiByteToWideChar(CP_UTF8, 0, s.data(), static_cast<int>(s.size()),
	                              nullptr, 0);
	std::wstring out(static_cast<size_t>(n), L'\0');
	::MultiByteToWideChar(CP_UTF8, 0, s.data(), static_cast<int>(s.size()),
	                      out.data(), n);
	return out;
}

// Quotes one argument so that CommandLineToArgvW (and the C runtime) reads
// it back unchanged: backslashes only need doubling before a quote.
std::wstring quoteArg(const std::wstring& arg) {
	if (!arg.empty() && arg.find_first_of(L" \t\n\v\"") == std::wstring::npos) {
		return arg;
	}
	std::wstring out = L"\"";
	for (size_t i = 0;; ++i) {
		size_t backslashes = 0;
		while (i < arg.size() && arg[i] == L'\\') {
			++i;
			++backslashes;
		}
		if (i == arg.size()) {
			out.append(backslashes * 2, L'\\');
			break;
		}
		if (arg[i] == L'"') {
			out.append(backslashes * 2 + 1, L'\\');
		} else {
			out.append(backslashes, L'\\');
		}
		out.push_back(arg[i]);
	}
	out.push_back(L'"');
	return out;
}

// One job object for every engine, never closed: when scid-web exits by any
// means, Windows closes it and KILL_ON_JOB_CLOSE ends the engines with it.
HANDLE killOnExitJob() {
	static HANDLE job = []() -> HANDLE {
		HANDLE h = ::CreateJobObjectW(nullptr, nullptr);
		if (h == nullptr) return nullptr;
		JOBOBJECT_EXTENDED_LIMIT_INFORMATION info{};
		info.BasicLimitInformation.LimitFlags = JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
		if (!::SetInformationJobObject(h, JobObjectExtendedLimitInformation, &info,
		                               sizeof(info))) {
			::CloseHandle(h); // a job without the limit would promise nothing
			return nullptr;
		}
		return h;
	}();
	return job;
}

std::string lastErrorText(const char* what) {
	return std::string(what) + " (Windows error " + std::to_string(::GetLastError()) + ")";
}

} // namespace

bool EngineProcess::start(const std::string& command,
                          const std::vector<std::string>& args,
                          const std::string& workdir, std::string& errorOut) {
	SECURITY_ATTRIBUTES sa{sizeof(sa), nullptr, TRUE};
	HANDLE inRead = nullptr, inWrite = nullptr, outRead = nullptr, outWrite = nullptr;
	if (!::CreatePipe(&inRead, &inWrite, &sa, 0)) {
		errorOut = lastErrorText("Failed to create pipes for UCI engine");
		return false;
	}
	if (!::CreatePipe(&outRead, &outWrite, &sa, 0)) {
		errorOut = lastErrorText("Failed to create pipes for UCI engine");
		::CloseHandle(inRead);
		::CloseHandle(inWrite);
		return false;
	}
	// Only the child's ends are inherited.
	::SetHandleInformation(inWrite, HANDLE_FLAG_INHERIT, 0);
	::SetHandleInformation(outRead, HANDLE_FLAG_INHERIT, 0);
	// The engine's stderr goes nowhere: without a console there is no place
	// to show it, and it must not mix into the UCI output.
	HANDLE nul = ::CreateFileW(L"NUL", GENERIC_WRITE, FILE_SHARE_READ | FILE_SHARE_WRITE,
	                           &sa, OPEN_EXISTING, 0, nullptr);
	if (nul == INVALID_HANDLE_VALUE) nul = nullptr;

	// Name exactly the handles to inherit, so an engine started at the same
	// moment on another thread cannot pick up this one's pipes (which would
	// keep them open after this engine exits).
	HANDLE inherit[3] = {inRead, outWrite, nul};
	const DWORD inheritCount = nul ? 3 : 2;
	SIZE_T attrSize = 0;
	::InitializeProcThreadAttributeList(nullptr, 1, 0, &attrSize);
	std::vector<char> attrBuf(attrSize);
	auto* attrs = reinterpret_cast<LPPROC_THREAD_ATTRIBUTE_LIST>(attrBuf.data());
	const bool attrsInit = ::InitializeProcThreadAttributeList(attrs, 1, 0, &attrSize);
	bool attrsOk = attrsInit &&
	               ::UpdateProcThreadAttribute(attrs, 0, PROC_THREAD_ATTRIBUTE_HANDLE_LIST,
	                                           inherit, inheritCount * sizeof(HANDLE),
	                                           nullptr, nullptr);
	if (!attrsOk) errorOut = lastErrorText("Failed to prepare engine handles");

	STARTUPINFOEXW si{};
	si.StartupInfo.cb = sizeof(si);
	si.StartupInfo.dwFlags = STARTF_USESTDHANDLES;
	si.StartupInfo.hStdInput = inRead;
	si.StartupInfo.hStdOutput = outWrite;
	si.StartupInfo.hStdError = nul;
	si.lpAttributeList = attrsOk ? attrs : nullptr;

	std::wstring cmdline = quoteArg(widen(command));
	for (const auto& a : args) {
		cmdline += L' ';
		cmdline += quoteArg(widen(a));
	}
	const std::wstring wworkdir = widen(workdir);

	// Suspended until it is in the job, so it never runs outside it.
	PROCESS_INFORMATION pi{};
	BOOL ok = attrsOk &&
	          ::CreateProcessW(nullptr, cmdline.data(), nullptr, nullptr, TRUE,
	                           EXTENDED_STARTUPINFO_PRESENT | CREATE_NO_WINDOW | CREATE_SUSPENDED,
	                           nullptr, wworkdir.empty() ? nullptr : wworkdir.c_str(),
	                           &si.StartupInfo, &pi);
	if (!ok && attrsOk) errorOut = lastErrorText(("Failed to start engine " + command).c_str());
	if (attrsInit) ::DeleteProcThreadAttributeList(attrs);
	::CloseHandle(inRead);
	::CloseHandle(outWrite);
	if (nul) ::CloseHandle(nul);
	if (!ok) {
		::CloseHandle(inWrite);
		::CloseHandle(outRead);
		return false;
	}
	HANDLE job = killOnExitJob();
	if (job == nullptr || !::AssignProcessToJobObject(job, pi.hProcess)) {
		// The engine still works, and a normal shutdown still ends it; only
		// killing scid-web outright would now leave it running.
		std::cerr << "[scid-web] warning: " << lastErrorText("engine not in the kill-on-exit job")
		          << "\n";
	}
	::ResumeThread(pi.hThread);
	::CloseHandle(pi.hThread);
	process_ = pi.hProcess;
	stdinWrite_ = inWrite;
	stdoutRead_ = outRead;
	return true;
}

bool EngineProcess::inputOpen() const { return stdinWrite_ != nullptr; }

bool EngineProcess::started() const { return process_ != nullptr; }

bool EngineProcess::write(const std::string& data) {
	if (stdinWrite_ == nullptr) return false;
	size_t off = 0;
	while (off < data.size()) {
		DWORD n = 0;
		if (!::WriteFile(static_cast<HANDLE>(stdinWrite_), data.data() + off,
		                 static_cast<DWORD>(data.size() - off), &n, nullptr) ||
		    n == 0) {
			return false;
		}
		off += n;
	}
	return true;
}

long EngineProcess::read(char* buf, std::size_t size, int timeoutMs) {
	if (stdoutRead_ == nullptr) return -1;
	HANDLE h = static_cast<HANDLE>(stdoutRead_);
	const ULONGLONG deadline = ::GetTickCount64() + static_cast<ULONGLONG>(timeoutMs);
	for (;;) {
		DWORD avail = 0;
		// Fails (ERROR_BROKEN_PIPE) once the engine has exited and its end of
		// the pipe is closed: that is end of output.
		if (!::PeekNamedPipe(h, nullptr, 0, nullptr, &avail, nullptr)) return -1;
		if (avail > 0) {
			DWORD n = 0;
			const DWORD want = static_cast<DWORD>(avail < size ? avail : size);
			if (!::ReadFile(h, buf, want, &n, nullptr) || n == 0) return -1;
			return static_cast<long>(n);
		}
		if (::GetTickCount64() >= deadline) return 0;
		::Sleep(10);
	}
}

void EngineProcess::closeInput() {
	if (stdinWrite_ != nullptr) {
		::CloseHandle(static_cast<HANDLE>(stdinWrite_));
		stdinWrite_ = nullptr;
	}
}

void EngineProcess::terminate() {
	closeInput();
	if (stdoutRead_ != nullptr) {
		::CloseHandle(static_cast<HANDLE>(stdoutRead_));
		stdoutRead_ = nullptr;
	}
	if (process_ != nullptr) {
		HANDLE p = static_cast<HANDLE>(process_);
		if (::WaitForSingleObject(p, 1000) == WAIT_TIMEOUT) {
			::TerminateProcess(p, 1);
			::WaitForSingleObject(p, 1000);
		}
		::CloseHandle(p);
		process_ = nullptr;
	}
}

#else // POSIX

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

} // namespace

bool EngineProcess::start(const std::string& command,
                          const std::vector<std::string>& args,
                          const std::string& workdir, std::string& errorOut) {
	// Writing to an engine that has exited must fail with EPIPE, not kill the
	// whole process with SIGPIPE (pipes have no MSG_NOSIGNAL).
	static std::once_flag ignoreSigpipe;
	std::call_once(ignoreSigpipe, [] { std::signal(SIGPIPE, SIG_IGN); });

	// Every fork in scid-web happens here. Holding this from pipe creation to
	// fork() keeps another engine's child from inheriting these pipes in the
	// moment before macOS's pipe() + fcntl(FD_CLOEXEC) marks them.
	static std::mutex forkMu;
	std::lock_guard<std::mutex> forkLock(forkMu);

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
	const char* commandPtr = command.c_str();
	const char* workdirPtr = workdir.empty() ? nullptr : workdir.c_str();
	std::vector<char*> argv;
	argv.reserve(args.size() + 2);
	argv.push_back(const_cast<char*>(commandPtr));
	for (const auto& a : args) {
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

		if (workdirPtr != nullptr && ::chdir(workdirPtr) != 0) {
			::_exit(127); // the engine would run without its files
		}
		::execvp(commandPtr, argv.data());
		::_exit(127);
	}

	// Parent process
	::close(inPipe[0]);
	::close(outPipe[1]);
	pid_ = pid;
	stdinFd_ = inPipe[1];
	stdoutFd_ = outPipe[0];
	return true;
}

bool EngineProcess::inputOpen() const { return stdinFd_ >= 0; }

bool EngineProcess::started() const { return pid_ > 0; }

bool EngineProcess::write(const std::string& data) {
	if (stdinFd_ < 0) return false;
	size_t off = 0;
	while (off < data.size()) {
		ssize_t n = ::write(stdinFd_, data.data() + off, data.size() - off);
		if (n < 0 && errno == EINTR) continue;
		if (n <= 0) return false;
		off += static_cast<size_t>(n);
	}
	return true;
}

long EngineProcess::read(char* buf, std::size_t size, int timeoutMs) {
	if (stdoutFd_ < 0) return -1;
	struct pollfd pfd;
	pfd.fd = stdoutFd_;
	pfd.events = POLLIN;
	pfd.revents = 0;
	int pr = ::poll(&pfd, 1, timeoutMs);
	if (pr < 0) return errno == EINTR ? 0 : -1;
	if (pr == 0) return 0;
	ssize_t n = ::read(stdoutFd_, buf, size);
	if (n < 0 && errno == EINTR) return 0;
	return n <= 0 ? -1 : static_cast<long>(n);
}

void EngineProcess::closeInput() {
	if (stdinFd_ >= 0) {
		::close(stdinFd_);
		stdinFd_ = -1;
	}
}

void EngineProcess::terminate() {
	closeInput();
	if (stdoutFd_ >= 0) {
		::close(stdoutFd_);
		stdoutFd_ = -1;
	}
	if (pid_ > 0) {
		int status = 0;
		for (int i = 0; i < 50; ++i) {
			pid_t r = ::waitpid(pid_, &status, WNOHANG);
			if (r < 0 && errno == EINTR) continue;
			if (r == pid_ || r < 0) {
				pid_ = -1;
				return;
			}
			::usleep(20000);
		}
		::kill(pid_, SIGTERM);
		::usleep(100000);
		pid_t r = ::waitpid(pid_, &status, WNOHANG);
		while (r < 0 && errno == EINTR) {
			r = ::waitpid(pid_, &status, WNOHANG);
		}
		if (r == 0) {
			::kill(pid_, SIGKILL);
			while (::waitpid(pid_, &status, 0) < 0 && errno == EINTR) {
			}
		}
		pid_ = -1;
	}
}

#endif

} // namespace scidweb
