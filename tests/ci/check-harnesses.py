#!/usr/bin/env python3
"""Check tests/ci/harnesses.tsv before the test jobs read it.

This is the reporting and consistency layer: a row that no job would run, a
mistyped job or interpreter, a path outside the test trees, an env or screen
value of the wrong shape, and a harness file that no row names. Every one of
those fails here with a line number instead of showing up later as a harness
that quietly stopped running.

It is NOT the execution boundary. Each job's loop validates a row again - the
interpreter it is allowed to run, the path allowlist, the env name, the screen
format - and only those checks decide what may be executed. That is deliberate:
the loops live in .github/workflows/, so changing them needs maintainer
approval, while this file can be edited by any pull request.

Usage, from the repository root:

    python3 tests/ci/check-harnesses.py            # check the tree
    python3 tests/ci/check-harnesses.py --root DIR # check another checkout

Under GitHub Actions the messages are annotated on the diff; elsewhere they are
printed as `path:line: message`. Exit status is 1 when anything is wrong.
"""

from __future__ import annotations

import argparse
import os
import re
import sys

MANIFEST = "tests/ci/harnesses.tsv"
IGNORE = "tests/ci/unwired-harnesses.txt"
TREES = ("tests/tcl", "tests/cql")

JOBS = {
    # job -> the interpreters its loop is allowed to run
    "tcl-harnesses": {"tclsh"},
    "tk-dialogs": {"wish"},
    "startup-smoke": {"app", "smoke"},
}

HARNESS_RE = re.compile(r"^tests/(?:tcl|cql)/[A-Za-z0-9_-]+\.tcl$")
TK_RE = re.compile(r"^tests/tcl/[A-Za-z0-9_-]+\.tcl$")
BOOT = "tests/startup_smoke.sh"

# What each job's loop will actually accept, so this check cannot call a row
# valid that the job would then refuse.
JOB_PATH = {
    "tcl-harnesses": HARNESS_RE,
    "tk-dialogs": TK_RE,
    "startup-smoke": HARNESS_RE,
}
ENV_RE = re.compile(r"^STARTUP_SMOKE_SECONDS=([0-9]+)$")
# startup_smoke.sh treats timeout(1)'s 124 as "the app was still alive", so a
# near-zero timeout would kill the app at once and still read as a green boot.
MIN_SMOKE_SECONDS, MAX_SMOKE_SECONDS = 5, 600
SCREEN_RE = re.compile(r"^[0-9]+x[0-9]+x[0-9]+$")


def control_chars(line: str) -> list[str]:
    return sorted({c for c in line if (ord(c) < 0x20 and c != "\t") or ord(c) == 0x7F})


def read_manifest(path: str) -> list[tuple[int, list[str]]]:
    rows = []
    with open(path, encoding="utf-8", errors="replace") as fh:
        for number, raw in enumerate(fh, 1):
            line = raw.rstrip("\n")
            if not line.strip() or line.startswith("#"):
                continue
            rows.append((number, line.split("\t")))
    return rows


def read_ignore(path: str) -> set[str]:
    try:
        with open(path, encoding="utf-8") as fh:
            return {
                line.strip()
                for line in fh
                if line.strip() and not line.strip().startswith("#")
            }
    except FileNotFoundError:
        return set()


def check(root: str = ".") -> list[str]:
    """Return one message per problem; an empty list means the manifest is sound."""
    manifest = os.path.join(root, MANIFEST)
    problems: list[str] = []
    rows = read_manifest(manifest)
    ignore = read_ignore(os.path.join(root, IGNORE))
    listed: set[str] = set()

    for number, fields in rows:
        if len(fields) > 6:
            problems.append(
                f"{number}: has {len(fields)} fields; a row is job, interpreter, "
                "path, label and optionally env and screen"
            )
            continue
        fields = fields + [""] * (6 - len(fields))
        job, interp, path, label, env, screen = fields

        bad = control_chars("\t".join(fields))
        if bad:
            problems.append(
                f"{number}: contains control character(s) "
                + ", ".join(f"0x{ord(c):02x}" for c in bad)
                + "; a row is plain text"
            )
            continue

        if not job:
            problems.append(f"{number}: has no job name")
            continue
        if job not in JOBS:
            problems.append(
                f'{number}: names job "{job}"; the jobs are '
                + ", ".join(sorted(JOBS))
            )
            continue
        if interp not in {"tclsh", "wish", "app", "smoke"}:
            problems.append(
                f'{number}: names interpreter "{interp}"; '
                "the interpreters are app, smoke, tclsh and wish"
            )
            continue
        if interp not in JOBS[job]:
            problems.append(
                f'{number}: {path} is listed for {job} with interpreter '
                f'"{interp}", which that job does not run, so nothing would '
                "run it"
            )
            continue
        if interp == "smoke" and path != BOOT:
            problems.append(
                f'{number}: {path} is marked smoke, but a smoke row always '
                f"boots {BOOT}"
            )
            continue
        if interp == "app" and path == BOOT:
            problems.append(
                f"{number}: {BOOT} must be marked smoke, not app"
            )
            continue
        if not (JOB_PATH[job].match(path) or (job == "startup-smoke" and path == BOOT)):
            where = "tests/tcl" if job == "tk-dialogs" else "tests/tcl or tests/cql"
            problems.append(
                f'{number}: names path "{path}"; {job} runs a .tcl under {where}'
            )
            continue
        if env and interp != "smoke":
            problems.append(
                f'{number}: has env "{env}" on a {interp} row; only the smoke '
                "row sets STARTUP_SMOKE_SECONDS"
            )
        elif env:
            match = ENV_RE.match(env)
            if not match:
                problems.append(
                    f'{number}: has env "{env}"; the only env a row may set is '
                    f"STARTUP_SMOKE_SECONDS=<{MIN_SMOKE_SECONDS}-{MAX_SMOKE_SECONDS}>"
                )
            elif not MIN_SMOKE_SECONDS <= int(match.group(1)) <= MAX_SMOKE_SECONDS:
                problems.append(
                    f'{number}: has env "{env}"; the boot must be given '
                    f"{MIN_SMOKE_SECONDS}-{MAX_SMOKE_SECONDS} seconds, because "
                    "startup_smoke.sh reads timeout's 124 as a successful boot"
                )
        if screen:
            if not SCREEN_RE.match(screen):
                problems.append(
                    f'{number}: has screen "{screen}"; screen is WIDTHxHEIGHTxDEPTH'
                )
            elif interp != "wish":
                # only the wish loops pass -s to xvfb-run; on any other runner
                # the value would be read and then silently ignored
                problems.append(
                    f'{number}: has screen "{screen}" on a {interp} row; only '
                    "the wish rows set the display geometry"
                )
        if not os.path.isfile(os.path.join(root, path)):
            problems.append(
                f'{number}: names path "{path}", which does not exist'
            )
        listed.add(path)

    if BOOT not in listed:
        problems.append(
            f"no row boots {BOOT}: without it nothing checks that the app starts"
        )

    for tree in TREES:
        directory = os.path.join(root, tree)
        if not os.path.isdir(directory):
            continue
        for name in sorted(os.listdir(directory)):
            if not name.endswith(".tcl"):
                continue
            path = f"{tree}/{name}"
            if path in listed or path in ignore:
                continue
            problems.append(
                f"{path} is not run by CI: add a row to {MANIFEST}, or list it "
                f"in {IGNORE}"
            )
    return problems


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=(__doc__ or "").splitlines()[0])
    parser.add_argument("--root", default=".", help="checkout to inspect")
    args = parser.parse_args(argv)

    problems = check(args.root)
    github = os.environ.get("GITHUB_ACTIONS") == "true"
    for message in problems:
        if github:
            print(f"::error file={MANIFEST}::{message}")
        elif re.match(r"^[0-9]+: ", message):
            number, rest = message.split(": ", 1)
            print(f"{MANIFEST}:{number}: {rest}")
        else:
            print(message)
    if problems:
        print(f"{len(problems)} problem(s) in {MANIFEST}", file=sys.stderr)
        return 1
    print(f"{MANIFEST}: {len(read_manifest(os.path.join(args.root, MANIFEST)))} rows, all valid")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
