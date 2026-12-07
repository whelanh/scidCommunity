#!/usr/bin/env python3
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
"""Self-test of mutate_tcl.py: which changes its parser makes and where it must
not make any, the diff and summary helpers, targets.tsv / equivalent.tsv
against the code, and (only when tclsh is found) the redirect that loads a
mutant.  python scripts/mutation/test_mutate_tcl.py
"""
import pathlib, shutil, sys, tempfile
sys.path.insert(0, str(pathlib.Path(__file__).parent))
import mutate_tcl
from mutate_tcl import MAX_LISTED, equivalent, hunks, line_of, mutants, norm, summary_md, targets

def ops(tcl):
    """The (operator, original text) pairs for a snippet."""
    return [(op, tcl[s:e]) for s, e, rep, op, ln in mutants(tcl)]

def names(tcl):
    return [op for op, _ in ops(tcl)]

checks = fails = 0
def check(label, cond):
    global checks, fails
    checks += 1
    if not cond:
        fails += 1
        print(f"  FAIL {label}")

# The usual changes on an if inside a proc.
got = names("proc p {a x} { if {$a < 1} { return $x } }")
for op in ("lt->le", "negate-cond", "1->0", "return->empty", "delete-cmd"):
    check(f"an if in a proc gets {op}", op in got)

# Strings, comments and plain brace words are data, never code.
got = names('proc p {} {\n  set s "a < b"\n  # x < y && z\n  puts {a == b}\n}')
check("nothing inside a string, a comment or a brace word",
      not any(op in got for op in ("lt->le", "and->or", "eq->ne")))
got = names('proc p {s} { if {$s eq "a < b" || $s eq {c > d}} { return 1 } }')
check("nor inside a string or braces within a condition",
      "streq->strne" in got and "or->and" in got and "lt->le" not in got and "gt->ge" not in got)

# Arithmetic: binary operators only.
src = "proc p {a b} { expr {-$a + 1e-5 * 2**3 - $b / 4 % 3} }"
got = ops(src)
minus = [s for s, e, rep, op, ln in mutants(src) if op == "minus->plus"]
check("the sign of -$a is left alone, the binary - is changed", minus == [src.index("- $b")])
check("binary + and - are swapped", ("plus->minus", "+") in got)
check("the exponent of 1e-5 is left alone", sum(op == "minus->plus" for op, _ in got) == 1)
check("** is not split into two *", sum(op == "mul->div" for op, _ in got) == 1)
check("/ and % are changed", "div->mul" in [o for o, _ in got] and "mod->mul" in [o for o, _ in got])

# A variable's array index is part of the name.
got = ops("proc p {} { expr {$x(1) == 0} }")
check("$x(1) keeps its index", ("1->0", "1") not in got and ("0->1", "0") in got)

# Top-level commands are setup, not logic: no deletions outside a proc.
check("no command deleted outside a proc", "delete-cmd" not in names("set a 1\nputs $a\n"))

# Nested brackets and while/for conditions are reached.
got = names("proc p {n} { set i 0; while {$i <= $n} { incr i }; return [expr {$n > 2 ? 1 : 0}] }")
for op in ("le->lt", "incr->decr", "gt->ge"):
    check(f"loops and nested brackets get {op}", op in got)

# The diff mode reads only added lines: a pure deletion adds none.
d = "@@ -3,0 +4,2 @@ x\n+a\n+b\n@@ -9 +11 @@\n-c\n+d\n@@ -20,3 +21,0 @@\n-e\n"
check("hunks: added ranges only", hunks(d) == [(4, 5), (11, 11)])

# The summary lists at most MAX_LISTED survivors, and a | in code keeps the table.
surv = [("f.tcl", i, "lt->le", "<", "<=", "if {$a < 1 || $b} {") for i in range(30)]
md = summary_md([("f.tcl", 30, {"survived": 30})], surv)
check("the summary lists at most 20 survivors", md.count("`f.tcl:") == MAX_LISTED and "20 of 30" in md)
check("a | in code is escaped", "\\|\\|" in md)
md = summary_md([], [("f.tcl", 1, "delete-cmd", "foreach x $a {\n  puts $x\n}", "", "foreach x $a {")])
check("a mutant over several lines stays on one table row", "`foreach x $a { puts $x }` -> (empty)" in md)
md = summary_md([("f.tcl", 3, {"killed": 2, "invalid": 1})], [])
check("an invalid mutant is counted in a column, so the row adds up", "| `f.tcl` | 3 | 3 | 2 | 0 | 0 | 1 |" in md)

# A verdict matches its line whatever the spacing.
check("equivalent.tsv keys ignore spacing", norm("  if {$a  <\t1} {") == "if {$a < 1} {")

# Every target module and harness exists and runs in the tclsh CI job; a
# recorded verdict whose line has changed is listed.
root = pathlib.Path(__file__).resolve().parents[2]
ci = {l.split("\t")[2] for l in (root / "tests/ci/harnesses.tsv").read_text(encoding="utf-8").splitlines()
      if l.count("\t") >= 2 and l.split("\t")[1] == "tclsh"}
for f, hs in targets().items():
    check(f"{f} exists", (root / f).is_file())
    for h in hs:
        check(f"{h} (for {f}) is a tclsh harness of tests/ci/harnesses.tsv", f"tests/tcl/{h}.tcl" in ci)
texts = {}
for f, op, code in equivalent():
    if f not in texts:
        t = (root / f).read_text(encoding="utf-8")
        texts[f] = {(m[3], line_of(t, m[4])) for m in mutants(t)}
    if (op, code) not in texts[f]:  # its line changed: a note, so one stale row does not stop the check
        print(f"  NOTE equivalent.tsv row matches no mutant now, judge the line again: {f} {op} {code[:50]}")

# The harness gets the mutant even when it replaces open before sourcing the
# target (batch_annotate stubs open for its engine pipes).
if shutil.which(mutate_tcl.TCLSH):
    d = pathlib.Path(tempfile.mkdtemp())
    (d / "target.tcl").write_text("proc hello {} { return original }\n")
    (d / "mutant.tcl").write_text("proc hello {} { return mutant }\n")
    (d / "harness.tcl").write_text("rename open __open; proc open {args} { error stub }\n"
                                   "catch { source [file join [file dirname [info script]] target.tcl] }\n"
                                   "puts [hello]\n")
    (mutate_tcl.WORK / "redirect.tcl").write_text(mutate_tcl.REDIRECT)
    rc, out, _ = mutate_tcl.run_one(d, "target.tcl", "harness.tcl", d / "mutant.tcl", 30)
    check("the mutant is loaded even when the harness replaces open", out.strip() == "mutant")
    # A crashed harness leaves its temp files where the mutator removes them.
    (d / "harness.tcl").write_text("puts $::env(TMPDIR)\n")
    rc, out, _ = mutate_tcl.run_one(d, "target.tcl", "harness.tcl", d / "mutant.tcl", 30)
    check("a harness's TMPDIR is inside the mutator's work directory",
          pathlib.Path(out.strip()).parent == mutate_tcl.WORK)
    shutil.rmtree(d, ignore_errors=True)
shutil.rmtree(mutate_tcl.WORK, ignore_errors=True)

print(f"{checks} checks, {fails} failures")
sys.exit(1 if fails else 0)
