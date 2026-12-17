#!/bin/bash
# install_web.sh: build and install scidCommunity with the scid-web browser
# interface on Linux, as one step instead of
#
#   sudo make clean && ./configure && sudo make install
#
# It runs make clean, ./configure, make and make install, then builds the React
# page (web/) and scid-web (web_server/, CMake) and installs them. The page and
# scid-web go into SHAREDIR beside scidCommunity and scid.eco/books, and a
# scid-web symlink goes into BINDIR: that is the folder scid-web looks in for
# its page, so "Windows > Web Interface" works and plain `scid-web <folder>`
# needs no other options.
#
# Usage: ./install_web.sh [options] [configure arguments]
#   --no-clean      keep the object files (default: make clean first)
#   --distclean     make distclean instead of make clean
#   --no-install    build everything, install nothing
#   --no-web        install scidCommunity only, without scid-web
#   --tests         also build and run the scid-web unit tests
#   --no-verify     do not start scid-web to check that it answers
#   -j N            parallel compile jobs (default: number of CPUs)
#   -h, --help      show this help
#
# Arguments that do not start with "-" are passed to ./configure, for example
#   ./install_web.sh BINDIR=/usr/bin SHAREDIR=/usr/share/scid
#
# Environment:
#   SUDO                   command for the install steps when they need root
#                          (default: sudo; may carry options, e.g. SUDO="doas -n";
#                          set SUDO= when running as root)
#   SCIDCOMMUNITY_VERSION  version stamped into the build
#
# Needs tclsh, g++, make and the Tcl/Tk development headers, plus CMake and
# Node.js 20 or newer for scid-web (Debian/Ubuntu: build-essential tcl-dev
# tk-dev cmake nodejs npm).

set -euo pipefail

script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
cd "$script_dir"

do_clean=1
distclean=0
do_install=1
with_web=1
with_tests=0
verify=1
jobs_n=""
configure_args=()

usage() {
    awk 'NR == 1 { next }
         /^# Usage:/ { on = 1 }
         on && /^$/ { exit }
         on { sub(/^# ?/, ""); print }' "$0"
}

fail() {
    echo "install_web: $*" >&2
    exit 1
}

need() {
    command -v "$1" >/dev/null 2>&1 || fail "missing $1${2:+ - $2}"
}

while [ $# -gt 0 ]; do
    case "$1" in
        --no-clean)   do_clean=0 ;;
        --distclean)  distclean=1 ;;
        --no-install) do_install=0 ;;
        --no-web)     with_web=0 ;;
        --tests)      with_tests=1 ;;
        --no-verify)  verify=0 ;;
        -j)           [ $# -ge 2 ] || fail "-j needs a number of jobs"
                      jobs_n=$2; shift ;;
        -j*)          jobs_n=${1#-j} ;;
        -h|--help)    usage; exit 0 ;;
        --)           shift
                      while [ $# -gt 0 ]; do
                          configure_args+=("$1")
                          shift
                      done
                      break ;;
        -*)           fail "unknown option: $1 (try --help)" ;;
        *)            configure_args+=("$1") ;;
    esac
    shift
done

[ -x ./configure ] || fail "no ./configure in $script_dir"
[ -f Makefile.conf ] || fail "no Makefile.conf in $script_dir"
[ -f "$script_dir/web_server/CMakeLists.txt" ] || fail "web_server/ is missing from this checkout"

if [ -z "$jobs_n" ]; then
    jobs_n=$(nproc 2>/dev/null || getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)
fi
case "$jobs_n" in
    ''|*[!0-9]*) fail "-j needs a number, not '$jobs_n'" ;;
esac

need tclsh "Debian/Ubuntu: sudo apt install tcl-dev tk-dev"
need make
compiler=g++
for arg in ${configure_args[@]+"${configure_args[@]}"}; do
    case "$arg" in COMPILE=*) compiler=${arg#COMPILE=} ;; esac
done
need "$compiler" "Debian/Ubuntu: sudo apt install build-essential (or pass COMPILE=... to ./configure)"
need gcc "the bundled Phalanx engine builds with gcc; Debian/Ubuntu: sudo apt install gcc"
if [ "$with_web" = 1 ]; then
    need cmake "3.15 or newer; Debian/Ubuntu: sudo apt install cmake"
    need node "20 or newer; Debian/Ubuntu: sudo apt install nodejs npm"
    need npm
    need curl
    node_major=$(node -p 'process.versions.node.split(".")[0]')
    [ "$node_major" -ge 20 ] || fail "web/ needs Node.js 20 or newer (found $(node -v))"
fi

if [ -f Makefile ] && { [ "$distclean" = 1 ] || [ "$do_clean" = 1 ]; }; then
    if [ "$distclean" = 1 ]; then
        echo "== make distclean"
        make distclean
    else
        echo "== make clean"
        make clean
    fi
fi

echo "== ./configure ${configure_args[*]:-}"
./configure ${configure_args[@]+"${configure_args[@]}"}

echo "== make -j$jobs_n"
make -j"$jobs_n"

if [ "$with_web" = 1 ]; then
    echo "== building the web page"
    # npm warns that chessground is "no longer supported" (every published version
    # carries that flag, so nothing newer exists to move to); errors still show.
    ( cd web && npm ci --no-fund --no-audit --loglevel=error && npm run build --loglevel=warn )
    [ -f web/dist/index.html ] || fail "web/dist/index.html was not produced"

    echo "== building scid-web"
    gtest_opt=""
    if [ "$with_tests" = 1 ]; then
        gtest_opt="-DGTEST=ON"
    fi
    # A build-web/ configured for another source or generator cannot be reused:
    # cmake refuses to mix them, and the top-level "cmake -DBUILD_WEB_UI=ON"
    # build leaves one there too. Start it over when it does not match.
    if [ -f build-web/CMakeCache.txt ]; then
        web_src=$(cd web_server && pwd -P)
        cached_src=$(sed -n 's/^CMAKE_HOME_DIRECTORY:INTERNAL=//p' build-web/CMakeCache.txt | head -n 1)
        cached_src=$(cd "$cached_src" 2>/dev/null && pwd -P || printf '%s\n' "$cached_src")
        cached_gen=$(sed -n 's/^CMAKE_GENERATOR:INTERNAL=//p' build-web/CMakeCache.txt | head -n 1)
        stale=""
        if [ "$cached_src" != "$web_src" ]; then
            stale="source ${cached_src:-unknown}"
        fi
        if [ -n "$cached_gen" ] && [ "$cached_gen" != "${CMAKE_GENERATOR:-Unix Makefiles}" ]; then
            stale="${stale:+$stale and }generator $cached_gen"
        fi
        if [ -n "$stale" ]; then
            echo "== removing build-web/ (configured for $stale)"
            rm -rf build-web
        fi
    fi
    # shellcheck disable=SC2086
    cmake -S web_server -B build-web -DCMAKE_BUILD_TYPE=Release $gtest_opt
    cmake --build build-web --target scid-web -j"$jobs_n"

    if [ "$with_tests" = 1 ]; then
        echo "== running the scid-web tests"
        cmake --build build-web --target scid_web_tests -j"$jobs_n"
        ./build-web/scid_web_tests
    fi
fi

if [ "$do_install" = 0 ]; then
    echo
    echo "== done (not installed)"
    echo "   app:    $script_dir/scidCommunity"
    [ "$with_web" = 1 ] && echo "   server: $script_dir/build-web/scid-web"
    exit 0
fi

makefile_var() {
    sed -n "s/^$1 *= *//p" Makefile | head -n 1
}
BINDIR=$(makefile_var BINDIR)
SHAREDIR=$(makefile_var SHAREDIR)
[ -n "$BINDIR" ] && [ -n "$SHAREDIR" ] \
    || fail "cannot read BINDIR and SHAREDIR from the generated Makefile"

# The install folders belong to root on a normal /usr/local prefix; when
# they are writable (a home folder prefix) make install runs without sudo.
writable() {
    local p=$1
    while [ ! -e "$p" ]; do
        p=$(dirname "$p")
    done
    [ -w "$p" ]
}
install_as=""
if [ "$(id -u)" -ne 0 ] && { ! writable "$BINDIR" || ! writable "$SHAREDIR"; }; then
    install_as=${SUDO-sudo}
fi
as_root() {
    if [ -n "$install_as" ]; then
        # shellcheck disable=SC2086  # SUDO may carry options, e.g. "doas -n"
        $install_as "$@"
    else
        "$@"
    fi
}

echo "== make install (BINDIR=$BINDIR SHAREDIR=$SHAREDIR)"
as_root make install

if [ "$with_web" = 1 ]; then
    echo "== installing scid-web and the page into $SHAREDIR"
    as_root install -m 755 build-web/scid-web "$SHAREDIR/scid-web"
    as_root rm -rf "$SHAREDIR/web"
    as_root install -d "$SHAREDIR/web"
    as_root cp -R web/dist/. "$SHAREDIR/web/"

    # scid-web finds web/, scid.eco and books/ in its own folder in an install
    # like this, and the Web Interface menu looks beside scidCommunity, so the
    # program lives in SHAREDIR; the symlink just puts it on PATH. A symlink is
    # fine there because it resolves to SHAREDIR before scid-web looks around.
    as_root install -d "$BINDIR"
    as_root ln -sfn "$SHAREDIR/scid-web" "$BINDIR/scid-web"

    if [ "$verify" = 1 ]; then
        echo "== checking that scid-web answers"
        port=""
        for p in {8780..8800}; do
            if ! (exec 3<>"/dev/tcp/127.0.0.1/$p") 2>/dev/null; then
                port=$p
                break
            fi
        done
        [ -n "$port" ] || fail "no free port between 8780 and 8800 for the check"

        tmp=$(mktemp -d "${TMPDIR:-/tmp}/scid-web-check.XXXXXX")
        pid=""
        cleanup() {
            [ -n "$pid" ] && kill "$pid" 2>/dev/null || true
            rm -rf "$tmp"
        }
        trap cleanup EXIT

        "$SHAREDIR/scid-web" --port "$port" "$tmp" >"$tmp/scid-web.log" 2>&1 &
        pid=$!
        code=000
        for _ in {1..20}; do
            code=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$port/" 2>/dev/null || true)
            if [ "$code" = 200 ]; then
                break
            fi
            sleep 1
        done
        kill "$pid" 2>/dev/null || true
        wait "$pid" 2>/dev/null || true
        pid=""
        grep -v 'session token' "$tmp/scid-web.log" || true

        [ "$code" = 200 ] || fail "scid-web did not answer on port $port"
        grep -q 'serving static frontend' "$tmp/scid-web.log" \
            || fail "scid-web did not find the web page in $SHAREDIR/web"
        grep -q 'eco=loaded' "$tmp/scid-web.log" \
            || fail "scid-web did not load scid.eco from $SHAREDIR"

        rm -rf "$tmp"
        trap - EXIT
    fi
fi

echo
echo "== done"
echo "   app:    $BINDIR/scidCommunity"
if [ "$with_web" = 1 ]; then
    echo "   page:   $SHAREDIR/web"
    echo "   server: $BINDIR/scid-web <database folder>   then http://127.0.0.1:8780"
    echo "           (or Windows > Web Interface inside scidCommunity)"
fi
exit 0
