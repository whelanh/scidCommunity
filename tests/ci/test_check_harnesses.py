#!/usr/bin/env python3
"""Self-test for tests/ci/check-harnesses.py.

One case per rule the checker enforces, over a throwaway tree, so a later edit
that weakens a rule fails here instead of shipping. Run from the repository
root:

    python3 tests/ci/test_check_harnesses.py
"""

from __future__ import annotations

import importlib.util
import os
import subprocess
import sys
import tempfile
import textwrap
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
CHECKER = os.path.join(HERE, "check-harnesses.py")


def load_checker():
    spec = importlib.util.spec_from_file_location("check_harnesses", CHECKER)
    assert spec and spec.loader, f"cannot load {CHECKER}"
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


ch = load_checker()

GOOD_ROW = "tcl-harnesses\ttclsh\ttests/tcl/alpha.tcl\tAlpha\t\t"
GOOD_WISH = "tk-dialogs\twish\ttests/tcl/beta_tk.tcl\tBeta\t\t"
GOOD_BOOT = "startup-smoke\tsmoke\ttests/startup_smoke.sh\tBoot\tSTARTUP_SMOKE_SECONDS=10"


class Tree:
    """A throwaway checkout with a manifest, an ignore list and harness files."""

    def __init__(self, rows, files=("tests/tcl/alpha.tcl", "tests/tcl/beta_tk.tcl"), ignore="", boot=True):
        # a manifest with no boot row is itself a problem, so every fixture gets
        # one unless the case is about its absence
        if boot and "startup-smoke\t" not in rows:
            rows = rows.rstrip("\n") + "\n" + GOOD_BOOT + "\n"
            files = tuple(files) + ("tests/startup_smoke.sh",)
        self.dir = tempfile.TemporaryDirectory()
        root = self.dir.name
        for path in files:
            full = os.path.join(root, path)
            os.makedirs(os.path.dirname(full), exist_ok=True)
            with open(full, "w", encoding="utf-8") as fh:
                fh.write("puts ok\n")
        os.makedirs(os.path.join(root, "tests/ci"), exist_ok=True)
        with open(os.path.join(root, "tests/ci/harnesses.tsv"), "w", encoding="utf-8") as fh:
            fh.write(textwrap.dedent(rows).lstrip("\n"))
        with open(os.path.join(root, "tests/ci/unwired-harnesses.txt"), "w", encoding="utf-8") as fh:
            fh.write(ignore)

    def check(self):
        return ch.check(self.dir.name)

    def close(self):
        self.dir.cleanup()


class CheckHarnessManifest(unittest.TestCase):
    def tree(self, rows, **kw):
        t = Tree(rows, **kw)
        self.addCleanup(t.close)
        return t

    def assertProblem(self, problems, needle):
        self.assertTrue(problems, "expected a problem, got none")
        self.assertTrue(
            any(needle in p for p in problems),
            f"no problem mentioning {needle!r}; got: {problems}",
        )

    def test_clean_manifest_has_no_problems(self):
        t = self.tree(f"""
            # a comment, ignored
            {GOOD_ROW}
            {GOOD_WISH}
            startup-smoke\tsmoke\ttests/startup_smoke.sh\tBoot\tSTARTUP_SMOKE_SECONDS=10
        """, files=("tests/tcl/alpha.tcl", "tests/tcl/beta_tk.tcl", "tests/startup_smoke.sh"))
        self.assertEqual(t.check(), [])

    def test_unknown_job(self):
        t = self.tree(GOOD_ROW + "\n" + "tk-dialog\twish\ttests/tcl/alpha.tcl\tX\t\t\n")
        self.assertProblem(t.check(), 'names job "tk-dialog"')

    def test_unknown_interpreter(self):
        t = self.tree(GOOD_ROW + "\n" + "tk-dialogs\twishh\ttests/tcl/alpha.tcl\tX\t\t\n")
        self.assertProblem(t.check(), 'names interpreter "wishh"')

    def test_interpreter_the_job_cannot_run(self):
        t = self.tree("tcl-harnesses\twish\ttests/tcl/alpha.tcl\tX\t\t\n")
        self.assertProblem(t.check(), "which that job does not run")

    def test_path_outside_the_trees(self):
        t = self.tree("tcl-harnesses\ttclsh\ttcl/alpha.tcl\tX\t\t\n")
        self.assertProblem(t.check(), "runs a .tcl under tests/tcl or tests/cql")

    def test_path_traversal(self):
        t = self.tree("tcl-harnesses\ttclsh\ttests/tcl/../alpha.tcl\tX\t\t\n")
        self.assertProblem(t.check(), "runs a .tcl under tests/tcl or tests/cql")

    def test_absolute_path(self):
        t = self.tree("tcl-harnesses\ttclsh\t/etc/alpha.tcl\tX\t\t\n")
        self.assertProblem(t.check(), "runs a .tcl under tests/tcl or tests/cql")

    def test_control_character(self):
        t = self.tree(f"tcl-harnesses\ttclsh\ttests/tcl/alpha.tcl\tA\x01-- /bin/sh\t\t\n")
        self.assertProblem(t.check(), "contains control character")

    def test_env_must_be_the_boot_timeout(self):
        t = self.tree("startup-smoke\tsmoke\ttests/startup_smoke.sh\tX\tPATH=.\n",
                      files=("tests/startup_smoke.sh",))
        self.assertProblem(t.check(), "the only env a row may set is STARTUP_SMOKE_SECONDS")

    def test_cql_row_under_the_tk_job(self):
        t = self.tree("tk-dialogs\twish\ttests/cql/thing.tcl\tX\t\t\n",
                      files=("tests/tcl/alpha.tcl", "tests/cql/thing.tcl"))
        self.assertProblem(t.check(), "tk-dialogs runs a .tcl under tests/tcl")

    def test_boot_script_under_the_tclsh_job(self):
        t = self.tree("tcl-harnesses\ttclsh\ttests/startup_smoke.sh\tX\t\t\n",
                      files=("tests/tcl/alpha.tcl", "tests/startup_smoke.sh"))
        self.assertProblem(t.check(), "tcl-harnesses runs a .tcl under tests/tcl or tests/cql")

    def test_smoke_row_must_name_the_boot_script(self):
        t = self.tree("startup-smoke\tsmoke\ttests/tcl/alpha.tcl\tX\t\t\n")
        self.assertProblem(t.check(), "a smoke row always boots")

    def test_app_row_must_not_name_the_boot_script(self):
        t = self.tree("startup-smoke\tapp\ttests/startup_smoke.sh\tX\t\t\n",
                      files=("tests/tcl/alpha.tcl", "tests/startup_smoke.sh"))
        self.assertProblem(t.check(), "must be marked smoke, not app")

    def test_screen_on_a_row_whose_runner_ignores_it(self):
        t = self.tree("startup-smoke\tapp\ttests/tcl/alpha.tcl\tX\t\t800x480x24\n")
        self.assertProblem(t.check(), "only the wish rows set the display geometry")

    def test_env_on_a_row_whose_runner_ignores_it(self):
        t = self.tree("tk-dialogs\twish\ttests/tcl/beta_tk.tcl\tX\tSTARTUP_SMOKE_SECONDS=10\n")
        self.assertProblem(t.check(), "only the smoke row sets STARTUP_SMOKE_SECONDS")

    def test_missing_boot_row(self):
        t = self.tree(f"{GOOD_ROW}\n{GOOD_WISH}\n", boot=False)
        self.assertProblem(t.check(), "no row boots tests/startup_smoke.sh")

    def test_hyphenated_harness_name_is_allowed(self):
        t = self.tree("tcl-harnesses\ttclsh\ttests/tcl/foo-bar.tcl\tHyphen\t\t\n",
                      files=("tests/tcl/foo-bar.tcl",))
        self.assertEqual(t.check(), [])

    def test_extra_columns_are_rejected(self):
        t = self.tree(
            "tk-dialogs\twish\ttests/tcl/beta_tk.tcl\tX\t\t800x480x24\textra\n")
        self.assertProblem(t.check(), "has 7 fields")

    def test_smoke_timeout_below_the_floor(self):
        t = self.tree("startup-smoke\tsmoke\ttests/startup_smoke.sh\tX\tSTARTUP_SMOKE_SECONDS=1\n",
                      files=("tests/startup_smoke.sh",))
        self.assertProblem(t.check(), "must be given 5-600 seconds")

    def test_smoke_timeout_above_the_cap(self):
        t = self.tree("startup-smoke\tsmoke\ttests/startup_smoke.sh\tX\tSTARTUP_SMOKE_SECONDS=9999\n",
                      files=("tests/startup_smoke.sh",))
        self.assertProblem(t.check(), "must be given 5-600 seconds")

    def test_smoke_timeout_must_be_whole_seconds(self):
        t = self.tree("startup-smoke\tsmoke\ttests/startup_smoke.sh\tX\tSTARTUP_SMOKE_SECONDS=0.001s\n",
                      files=("tests/startup_smoke.sh",))
        self.assertProblem(t.check(), "the only env a row may set is")

    def test_env_without_a_value(self):
        t = self.tree("startup-smoke\tsmoke\ttests/startup_smoke.sh\tX\tSTARTUP_SMOKE_SECONDS=\n",
                      files=("tests/startup_smoke.sh",))
        self.assertProblem(t.check(), "the only env a row may set is STARTUP_SMOKE_SECONDS")

    def test_screen_shape(self):
        t = self.tree("tk-dialogs\twish\ttests/tcl/beta_tk.tcl\tX\t\t800x480\n")
        self.assertProblem(t.check(), "screen is WIDTHxHEIGHTxDEPTH")

    def test_missing_file(self):
        t = self.tree("tcl-harnesses\ttclsh\ttests/tcl/gone.tcl\tX\t\t\n")
        self.assertProblem(t.check(), "which does not exist")

    def test_unwired_harness_under_tests_tcl(self):
        t = self.tree(GOOD_ROW, files=("tests/tcl/alpha.tcl", "tests/tcl/orphan.tcl"))
        self.assertProblem(t.check(), "tests/tcl/orphan.tcl is not run by CI")

    def test_unwired_harness_under_tests_cql(self):
        # the glob used to cover tests/tcl only, so a new cql harness was silent
        t = self.tree("tcl-harnesses\ttclsh\ttests/tcl/alpha.tcl\tX\t\t\n",
                      files=("tests/tcl/alpha.tcl", "tests/cql/newcheck.tcl"))
        self.assertProblem(t.check(), "tests/cql/newcheck.tcl is not run by CI")

    def test_ignore_list_silences_a_library(self):
        t = self.tree(
            "tcl-harnesses\ttclsh\ttests/tcl/alpha.tcl\tX\t\t\n",
            files=("tests/tcl/alpha.tcl", "tests/tcl/helper.tcl"),
            ignore="tests/tcl/helper.tcl\n",
        )
        self.assertEqual(t.check(), [])


class CommandLine(unittest.TestCase):
    def run_checker(self, root, env=None):
        proc = subprocess.run(
            [sys.executable, CHECKER, "--root", root],
            capture_output=True, text=True,
            # GitHub sets GITHUB_ACTIONS=true on its runners, which switches the
            # checker to annotation output; a test asks for that explicitly.
            env={**os.environ, "GITHUB_ACTIONS": "", **(env or {})},
        )
        return proc

    def test_clean_tree_exits_zero(self):
        t = Tree(f"{GOOD_ROW}\n{GOOD_WISH}\n")
        self.addCleanup(t.close)
        proc = self.run_checker(t.dir.name)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        self.assertIn("all valid", proc.stdout)

    def test_bad_tree_exits_one_with_a_line_number(self):
        t = Tree(f"{GOOD_ROW}\ntk-dialog\twish\ttests/tcl/beta_tk.tcl\tX\t\t\n")
        self.addCleanup(t.close)
        proc = self.run_checker(t.dir.name)
        self.assertEqual(proc.returncode, 1)
        self.assertIn("tests/ci/harnesses.tsv:2:", proc.stdout)

    def test_github_annotation_shape(self):
        t = Tree(f"{GOOD_ROW}\ntk-dialog\twish\ttests/tcl/beta_tk.tcl\tX\t\t\n")
        self.addCleanup(t.close)
        proc = self.run_checker(t.dir.name, env={"GITHUB_ACTIONS": "true"})
        self.assertEqual(proc.returncode, 1)
        self.assertIn("::error file=tests/ci/harnesses.tsv::2: names job", proc.stdout)


if __name__ == "__main__":
    unittest.main(verbosity=2)
