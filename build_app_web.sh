#!/bin/bash
# build_app_web.sh: build ScidCommunity.app on macOS with the scid-web
# browser interface in it.
#
# These are the steps .github/workflows/build-macos.yml runs: build_app.sh
# (Tcl/Tk and configure), make install into the bundle, then build the React
# page (web/) and scid-web (web_server/, CMake), copy both into
# ScidCommunity.app/Contents/scid beside the files they look for, add the
# --web launcher, sign the bundle, and check that the server answers.
#
# Usage: ./build_app_web.sh [options]
#   --clean           remove the previous build first (make distclean, tcltk/,
#                     ScidCommunity.app/, build-web/ and web/dist/)
#   --rebuild-tcltk   delete tcltk/ and build Tcl/Tk again
#   --no-web          build the desktop app only, without scid-web
#   --tests           also build and run the scid-web unit tests
#   --zip             also write scidCommunity-macos.zip
#   --open            open the app when the build finishes
#   -j N              parallel compile jobs (default: number of CPUs)
#   -h, --help        show this help
#
# Environment:
#   SCIDCOMMUNITY_VERSION   version stamped into the app (default: git describe)
#   Build_SourcesDirectory  tree to build (default: the folder of this script)
#
# macOS only: the .app bundle, Tk's Aqua build and the code signing are macOS
# specific. On Linux there is ./install_web.sh, which installs scidCommunity
# and scid-web for the system; or build the server on its own with
#   cmake -S . -B build -DBUILD_WEB_UI=ON

set -euo pipefail

script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
bundle=ScidCommunity.app
share_dir=$bundle/Contents/scid
macos_bin=$bundle/Contents/MacOS/scidCommunity

clean=0
rebuild_tcltk=0
with_web=1
with_tests=0
make_zip=0
open_app=0
jobs_n=""

usage() {
    awk 'NR == 1 { next }
         /^# Usage:/ { on = 1 }
         on && /^$/ { exit }
         on { sub(/^# ?/, ""); print }' "$0"
}

fail() {
    echo "build_app_web: $*" >&2
    exit 1
}

need() {
    command -v "$1" >/dev/null 2>&1 || fail "missing $1${2:+ - $2}"
}

while [ $# -gt 0 ]; do
    case "$1" in
        --clean)         clean=1 ;;
        --rebuild-tcltk) rebuild_tcltk=1 ;;
        --no-web)        with_web=0 ;;
        --tests)         with_tests=1 ;;
        --zip)           make_zip=1 ;;
        --open)          open_app=1 ;;
        -j)              [ $# -ge 2 ] || fail "-j needs a number of jobs"
                         jobs_n=$2; shift ;;
        -j*)             jobs_n=${1#-j} ;;
        -h|--help)       usage; exit 0 ;;
        *)               fail "unknown option: $1 (try --help)" ;;
    esac
    shift
done

[ "$(uname)" = Darwin ] || fail "this builds the macOS app bundle; on $(uname) run ./install_web.sh"

: "${Build_SourcesDirectory:=$script_dir}"
cd "$Build_SourcesDirectory"
[ -f build_app.sh ] && [ -f Makefile.conf ] || fail "no scidCommunity checkout in $Build_SourcesDirectory"
[ -f "$script_dir/web_server/CMakeLists.txt" ] || fail "web_server/ is missing from this checkout"

if [ -z "$jobs_n" ]; then
    jobs_n=$(sysctl -n hw.ncpu 2>/dev/null || echo 4)
fi
case "$jobs_n" in
    ''|*[!0-9]*) fail "-j needs a number, not '$jobs_n'" ;;
esac

need git
need make
need curl
need nc
need codesign "install the Xcode command line tools: xcode-select --install"
need install_name_tool "install the Xcode command line tools: xcode-select --install"
need otool "install the Xcode command line tools: xcode-select --install"
if [ "$with_web" = 1 ]; then
    need cmake "3.15 or newer, from Homebrew or cmake.org"
    need node
    need npm
    node_major=$(node -p 'process.versions.node.split(".")[0]')
    [ "$node_major" -ge 20 ] || fail "web/ needs Node.js 20 or newer (found $(node -v))"
fi

if [ "$clean" = 1 ]; then
    echo "== removing the previous build"
    if [ -f Makefile ]; then
        make distclean >/dev/null 2>&1 || true
    fi
    rm -rf tcltk "$bundle" build-web web/dist
    rm -f Makefile Makefile.bak
fi
if [ "$rebuild_tcltk" = 1 ]; then
    echo "== removing tcltk/"
    rm -rf tcltk
fi

# build_app.sh copies resources/macos into Contents/Resources, which nests the
# folder when one is already there, so start the bundle from nothing. Its Tcl/Tk
# half is what takes minutes and is kept unless it is missing or --rebuild-tcltk.
rm -rf "$bundle"

if [ -x tcltk/bin/tclsh8.6 ]; then
    echo "== reusing tcltk/ (pass --rebuild-tcltk to build Tcl/Tk again)"
    skip_tcltk=1
else
    echo "== building Tcl/Tk and configuring"
    skip_tcltk=""
fi
SCID_SKIP_TCLTK=$skip_tcltk bash build_app.sh

echo "== compiling scidCommunity"
make -j"$jobs_n" scidCommunity
echo "== installing into $bundle"
make install

[ -x "$share_dir/scidCommunity" ] || fail "make install did not put scidCommunity in $share_dir"

if [ "$with_web" = 1 ]; then
    echo "== building the web page"
    ( cd web && npm ci && npm run build )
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

    echo "== adding scid-web and the page to $share_dir"
    install -m 755 build-web/scid-web "$share_dir/"
    rm -rf "$share_dir/web"
    mkdir -p "$share_dir/web"
    cp -R web/dist/. "$share_dir/web/"

    # The bundle's libtk path is absolute after install_name_tool's absence;
    # point it at the copy inside the bundle, as the workflow does.
    old_tk=$(otool -L "$share_dir/scidCommunity" | awk '/libtk8\.6/ {print $1}')
    if [ -n "$old_tk" ]; then
        install_name_tool -change "$old_tk" \
            "@executable_path/../lib/libtk8.6.dylib" "$share_dir/scidCommunity"
    fi

    # A wrapper instead of the symlink make install leaves: it starts
    # scidCommunity from Contents/scid (where start.tcl is) and gives
    # "--web" to scid-web before that cd, so relative folders still work.
    rm -f "$macos_bin"
    cat > "$macos_bin" <<'WRAPPER'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ "$1" = "--web" ]; then shift; exec "$SCRIPT_DIR/../scid/scid-web" "$@"; fi
cd "$SCRIPT_DIR/../scid"
exec "$SCRIPT_DIR/../scid/scidCommunity" "$@"
WRAPPER
    chmod +x "$macos_bin"

    echo "== signing $bundle"
    codesign --force --deep -s - "$bundle"
    codesign --verify --deep --strict "$bundle"

    echo "== checking that the bundled scid-web answers"
    port=""
    for p in {8780..8800}; do
        if ! nc -z 127.0.0.1 "$p" >/dev/null 2>&1; then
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

    "$macos_bin" --web --port "$port" "$tmp" >"$tmp/scid-web.log" 2>&1 &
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
        || fail "scid-web did not find the web page in $share_dir/web"
    grep -q 'eco=loaded' "$tmp/scid-web.log" \
        || fail "scid-web did not load scid.eco from $share_dir"

    rm -rf "$tmp"
    trap - EXIT
fi

if [ "$make_zip" = 1 ]; then
    echo "== writing scidCommunity-macos.zip"
    rm -f scidCommunity-macos.zip
    ditto -c -k --sequesterRsrc --keepParent "$bundle" scidCommunity-macos.zip
fi

if [ "$open_app" = 1 ]; then
    open "$bundle"
fi

echo
echo "== done"
echo "   app: $(pwd)/$bundle"
if [ "$with_web" = 1 ]; then
    echo "   web: $(pwd)/$macos_bin --web ~/chess"
    echo "        (or Windows > Web Interface inside the app)"
fi
if [ "$make_zip" = 1 ]; then
    echo "   zip: $(pwd)/scidCommunity-macos.zip"
fi
exit 0
