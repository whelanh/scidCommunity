#!/usr/bin/env python3
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
"""Self-test of mutate_tcl.py: which changes its parser makes and where it must
not make any, and equivalent.tsv against the code. No tclsh needed.  python scripts/mutation/test_mutate_tcl.py
"""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from mutate_tcl import equivalent, line_of, mutants, norm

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
got = ops("proc p {a b} { expr {-$a + 1e-5 * 2**3 - $b / 4 % 3} }")
check("the sign of -$a is left alone", got.count(("minus->plus", "-")) == 1)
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

# A verdict matches its line whatever the spacing.
check("equivalent.tsv keys ignore spacing", norm("  if {$a  <\t1} {") == "if {$a < 1} {")

# A recorded verdict whose line has changed is listed.
root = pathlib.Path(__file__).resolve().parents[2]
texts = {}
for f, op, code in equivalent():
    if f not in texts:
        t = (root / f).read_text(encoding="utf-8")
        texts[f] = {(m[3], line_of(t, m[4])) for m in mutants(t)}
    if (op, code) not in texts[f]:  # its line changed: a note, so one stale row does not stop the check
        print(f"  NOTE equivalent.tsv row matches no mutant now, judge the line again: {f} {op} {code[:50]}")

print(f"{checks} checks, {fails} failures")
sys.exit(1 if fails else 0)
