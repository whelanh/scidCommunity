#!/usr/bin/env bash
# Update the AUR, COPR and Flathub packaging for a release. Nothing is
# committed or pushed: every change is left for review.
#
#   1. Tag the release and wait for its GitHub release (with
#      scid-web-frontend-<version>.tar.gz) to be published.
#   2. scripts/release-packaging.sh prepare 5.1.4.90 "Short summary"
#        - AUR PKGBUILD: pkgver, pkgrel=1, _commit = the tag's commit, the
#          frontend tarball's sha256, and .SRCINFO. The source archive keeps
#          SKIP: GitHub regenerates archives, so their checksum is not stable
#          (do not run updpkgsums, which would record one).
#        - copr/scidcommunity.spec: commit, Version, Release 1, changelog
#        - data/io.github.whelanh.scidCommunity.appdata.xml: release entry
#      Then build/commit/push the AUR repo, and commit and push the spec and
#      appdata in this repository (that push triggers the COPR build).
#   3. scripts/release-packaging.sh flatpak 5.1.4.90
#        - Flathub checkout: new branch update_to_v<version> from
#          origin/master, commit = the newest commit on origin/github (the
#          one pushed in step 2), and the frontend tarball's URL and sha256.
#      Then commit, push and open the Flathub PR.
#
# Where the other two checkouts are (override with these variables):
#   AUR_DIR      default ~/Downloads/scidcommunity
#   FLATHUB_DIR  default ~/Downloads/io.github.whelanh.scidCommunity
#
# Needs: git, gh (logged in), python3, curl, sha256sum, and makepkg for
# .SRCINFO.

set -euo pipefail

REPO=whelanh/scidCommunity
SRC_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
AUR_DIR=${AUR_DIR:-$HOME/Downloads/scidcommunity}
FLATHUB_DIR=${FLATHUB_DIR:-$HOME/Downloads/io.github.whelanh.scidCommunity}
SPEC=$SRC_DIR/copr/scidcommunity.spec
APPDATA=$SRC_DIR/data/io.github.whelanh.scidCommunity.appdata.xml
MANIFEST=$FLATHUB_DIR/io.github.whelanh.scidCommunity.yml

die() { echo "error: $*" >&2; exit 1; }
say() { echo "==> $*"; }

usage() {
	sed -n '2,/^$/p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
	exit "${1:-0}"
}

check_version() {
	[[ $1 =~ ^[0-9]+(\.[0-9]+)+$ ]] || die "version '$1' is not like 5.1.4.90"
}

# Files the step edits must have no uncommitted changes, so the diff after
# the run is exactly what this script did.
require_clean() {
	local dir=$1; shift
	if [[ -n $(git -C "$dir" status --porcelain -- "$@") ]]; then
		die "uncommitted changes in $dir ($*); commit or stash them first"
	fi
}

# The release's frontend tarball checksum: GitHub's published digest, else
# the downloaded file's.
frontend_sha256() {
	local version=$1 asset="scid-web-frontend-$1.tar.gz" digest tmp
	digest=$(gh release view "v$version" -R "$REPO" --json assets \
		--jq ".assets[] | select(.name == \"$asset\") | .digest" 2>/dev/null || true)
	if [[ $digest == sha256:* ]]; then
		echo "${digest#sha256:}"
		return
	fi
	tmp=$(mktemp)
	if ! curl -fsSL -o "$tmp" \
		"https://github.com/$REPO/releases/download/v$version/$asset"; then
		rm -f "$tmp"
		die "release v$version has no $asset (is the release published?)"
	fi
	sha256sum "$tmp" | cut -d' ' -f1
	rm -f "$tmp"
}

cmd_prepare() {
	local version=$1 summary=$2
	check_version "$version"
	[[ -n $summary ]] || die "give a one-line summary for the changelogs"
	[[ $summary != *'"'* && $summary != *'<'* && $summary != *'&'* ]] ||
		die "keep \", < and & out of the summary"
	[[ -f $AUR_DIR/PKGBUILD ]] || die "no PKGBUILD in $AUR_DIR (set AUR_DIR)"
	require_clean "$SRC_DIR" copr/scidcommunity.spec data/io.github.whelanh.scidCommunity.appdata.xml
	require_clean "$AUR_DIR" PKGBUILD .SRCINFO

	say "Release v$version"
	git -C "$SRC_DIR" fetch -q --tags origin
	local commit
	commit=$(git -C "$SRC_DIR" rev-parse "v$version^{commit}" 2>/dev/null) ||
		die "no tag v$version (fetched from origin)"
	local sha
	sha=$(frontend_sha256 "$version")
	echo "    tag commit: $commit"
	echo "    scid-web-frontend-$version.tar.gz sha256: $sha"

	say "AUR: $AUR_DIR/PKGBUILD"
	python3 - "$AUR_DIR/PKGBUILD" "$version" "$commit" "$sha" <<'EOF'
import re, sys
path, version, commit, sha = sys.argv[1:]
s = open(path).read()
for pattern, repl in [(r"(?m)^pkgver=.*$", f"pkgver={version}"),
                      (r"(?m)^pkgrel=.*$", "pkgrel=1"),
                      (r'(?m)^_commit=".*"$', f'_commit="{commit}"')]:
    s, n = re.subn(pattern, repl, s)
    if n != 1:
        sys.exit(f"PKGBUILD: expected one line matching {pattern}, found {n}")
if "scid-web-frontend-${pkgver}.tar.gz" not in s:
    sys.exit("PKGBUILD has no scid-web-frontend source; add the scid-web lines first")
# The version compiled into the program: with a fixed one, the update check
# offers the installed release as new (issue #824).
if not re.search(r'(?m)^\s*export SCIDCOMMUNITY_VERSION="?\$(pkgver|\{pkgver\})"?\s*$', s):
    sys.exit('PKGBUILD: build() must have export SCIDCOMMUNITY_VERSION="$pkgver"')
# Sources: the commit archive (SKIP), then the frontend tarball.
s, n = re.subn(r"(?m)^sha256sums=\([^)]*\)",
               f"sha256sums=('SKIP'\n            '{sha}')", s)
if n != 1:
    sys.exit(f"PKGBUILD: expected one sha256sums=(...), found {n}")
s = s.replace("""# The archive is pinned by commit hash. The web page is a release asset: run
# updpkgsums after bumping pkgver to record its checksum.""",
"""# The archive is pinned by commit hash; GitHub regenerates archives, so its
# checksum is not stable (SKIP; do not run updpkgsums). The web page is a
# release asset with a fixed checksum, set by scidCommunity's
# scripts/release-packaging.sh.""")
open(path, "w").write(s)
EOF
	(cd "$AUR_DIR" && makepkg --printsrcinfo >.SRCINFO)
	echo "    pkgver, pkgrel, _commit, sha256sums and .SRCINFO updated"

	say "COPR: copr/scidcommunity.spec"
	python3 - "$SPEC" "$version" "$commit" "$summary" <<'EOF'
import datetime, re, sys
path, version, commit, summary = sys.argv[1:]
s = open(path).read()
for pattern, repl in [(r"(?m)^%global commit .*$", f"%global commit {commit}"),
                      (r"(?m)^Version:(\s+).*$", rf"Version:\g<1>{version}"),
                      (r"(?m)^Release:(\s+)\d+\.", r"Release:\g<1>1.")]:
    s, n = re.subn(pattern, repl, s)
    if n != 1:
        sys.exit(f"spec: expected one line matching {pattern}, found {n}")
# Changelog: "5.1.4.90" is written "5.1.4-90"; dates have no comma.
head, _, last = version.rpartition(".")
evr = f"{head}-{last}"
if re.search(rf"(?m)^\* .* - {re.escape(evr)}$", s):
    print(f"    changelog already has {evr}, left as is")
else:
    date = datetime.date.today().strftime("%a %b %d %Y")
    entry = (f"* {date} Hugh Whelan <brickhousedevelopers@gmail.com> - {evr}\n"
             f'- "{summary}"\n')
    if s.count("%changelog\n") != 1:
        sys.exit("spec: no single %changelog line")
    s = s.replace("%changelog\n", "%changelog\n" + entry)
if "scid-web-frontend-%{version}.tar.gz" not in s:
    print("    warning: the spec has no scid-web-frontend source (scid-web not built)")
open(path, "w").write(s)
EOF
	echo "    commit, Version, Release and changelog updated"

	say "appdata: data/io.github.whelanh.scidCommunity.appdata.xml"
	python3 - "$APPDATA" "$version" "$summary" <<'EOF'
import datetime, re, sys
path, version, summary = sys.argv[1:]
s = open(path).read()
if f'<release version="{version}"' in s:
    print(f"    already has a {version} entry, left as is")
    sys.exit()
m = re.search(r"(?m)^([ \t]*)<release version=", s)
if not m:
    sys.exit("appdata: no <release> entry to add the new one above")
date = datetime.date.today().isoformat()
entry = (f'{m.group(1)}<release version="{version}" date="{date}">\n'
         f"      <description>\n"
         f"        <p>{summary}</p>\n"
         f"      </description>\n"
         f"    </release>\n")
s = s[:m.start()] + entry + s[m.start():]
open(path, "w").write(s)
print("    release entry added")
EOF
	if command -v appstreamcli >/dev/null; then
		appstreamcli validate --no-net "$APPDATA" >/dev/null ||
			echo "    warning: appstreamcli validate reports problems; run it to see them"
	fi

	cat <<EOF

Done. Review with:
  git -C "$AUR_DIR" diff
  git -C "$SRC_DIR" diff
Next:
  - AUR: makepkg -sic (to test), then commit and push PKGBUILD and .SRCINFO
  - here: commit and push the spec and appdata (that starts the COPR build)
  - then: $0 flatpak $version
EOF
}

cmd_flatpak() {
	local version=$1
	check_version "$version"
	[[ -f $MANIFEST ]] || die "no manifest at $MANIFEST (set FLATHUB_DIR)"
	require_clean "$FLATHUB_DIR"

	git -C "$SRC_DIR" fetch -q origin github
	local commit
	commit=$(git -C "$SRC_DIR" rev-parse origin/github)
	if ! git -C "$SRC_DIR" show "$commit:copr/scidcommunity.spec" |
		grep -q "^Version:[[:space:]]*$version\$"; then
		die "origin/github ($commit) does not have Version $version in the spec; push the prepare changes first"
	fi
	local sha
	sha=$(frontend_sha256 "$version")
	echo "    scidCommunity commit: $commit"
	echo "    scid-web-frontend-$version.tar.gz sha256: $sha"

	local branch=update_to_v$version
	say "Flathub: branch $branch in $FLATHUB_DIR"
	git -C "$FLATHUB_DIR" fetch -q origin
	if git -C "$FLATHUB_DIR" rev-parse -q --verify "refs/heads/$branch" >/dev/null; then
		git -C "$FLATHUB_DIR" checkout -q "$branch"
		echo "    branch already existed; checked it out"
	else
		git -C "$FLATHUB_DIR" checkout -q -b "$branch" origin/master
	fi

	python3 - "$MANIFEST" "$version" "$commit" "$sha" <<'EOF'
import re, sys
path, version, commit, sha = sys.argv[1:]
s = open(path).read()
# The commit of the scidCommunity git source (other modules are archives).
s, n = re.subn(r"(url: https://github\.com/whelanh/scidCommunity\.git\n(\s+))commit: [0-9a-f]{40}[ \t]*",
               rf"\g<1>commit: {commit}", s)
if n != 1:
    sys.exit(f"manifest: expected one scidCommunity git source with a commit, found {n}")
s, n = re.subn(r"(releases/download/)v[^/\s]+/scid-web-frontend-[^/\s]+\.tar\.gz(\n(\s+))sha256: [0-9a-f]{64}",
               rf"\g<1>v{version}/scid-web-frontend-{version}.tar.gz\g<2>sha256: {sha}", s)
if n != 1:
    sys.exit(f"manifest: expected one scid-web-frontend archive with a sha256, found {n}"
             " (origin/master needs the scid-web lines, added for 5.1.4.89)")
open(path, "w").write(s)
EOF
	echo "    commit and frontend URL/sha256 updated"

	cat <<EOF

Done. Review with:
  git -C "$FLATHUB_DIR" diff
Next: commit ("Update to v$version"), git push -u origin $branch, and open
the PR on Flathub.
EOF
}

case ${1:-} in
	prepare) [[ $# -eq 3 ]] || usage 1; cmd_prepare "$2" "$3" ;;
	flatpak) [[ $# -eq 2 ]] || usage 1; cmd_flatpak "$2" ;;
	-h|--help|help) usage 0 ;;
	*) usage 1 ;;
esac
