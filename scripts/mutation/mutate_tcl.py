#!/usr/bin/env python3
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
"""Mutation testing for the pure-Tcl modules (a prototype, see the Discussion).

Parses a Tcl file just enough to know which words are scripts, which are expr
conditions and which are literals, then makes one small change at a time
(relational, logical and arithmetic operators, deleted commands, empty
returns, swapped constants), never in strings or comments, and reruns the
harnesses. A change no harness notices is a survivor: a check may be missing.
No repo file is modified: the harness loads the mutant through a redirected
`source`.

Run from the repository root; needs tclsh 8.6+ on PATH (or TCLSH=path):
  python scripts/mutation/mutate_tcl.py list FILE
  python scripts/mutation/mutate_tcl.py run FILE HARNESS[,HARNESS...] [--lines a-b,c-d] [--jobs N] [--out tsv]
  python scripts/mutation/mutate_tcl.py diff BASE [--budget SECONDS] [--summary FILE]
e.g.
  python scripts/mutation/mutate_tcl.py run tcl/tools/woodpecker_core.tcl woodpecker_core
  python scripts/mutation/mutate_tcl.py diff upstream/github

`diff` mutates only the lines the working tree adds since its merge base with
BASE, in the modules listed in targets.tsv, with the harnesses listed there.
Mutants recorded in equivalent.tsv are not run, in any mode.
"""
import argparse, concurrent.futures as cf, os, pathlib, re, shutil, subprocess, sys, tempfile, time

TCLSH = os.environ.get("TCLSH") or shutil.which("tclsh") or "tclsh"
WORK = pathlib.Path(tempfile.mkdtemp(prefix="mutate_tcl_"))  # redirect script and mutants
HERE = pathlib.Path(__file__).parent
MAX_LISTED = 20  # survivors shown in the diff summary

# ------------------------------------------------------------------ parser --
class Word:
    __slots__ = ("kind", "s", "e", "cs", "ce")  # kind brace|quote|bare; s..e whole, cs..ce content
    def __init__(self, kind, s, e, cs, ce):
        self.kind, self.s, self.e, self.cs, self.ce = kind, s, e, cs, ce

def skip_brace(t, i):
    """t[i] == '{' -> index after matching '}'."""
    depth = 0
    n = len(t)
    while i < n:
        c = t[i]
        if c == "\\":
            i += 2; continue
        if c == "{": depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0: return i + 1
        i += 1
    return n

def skip_bracket(t, i):
    """t[i] == '[' -> index after matching ']' (script semantics)."""
    _, j = parse_script(t, i + 1, len(t), close="]")
    return min(j + 1, len(t))

def skip_quote(t, i):
    i += 1; n = len(t)
    while i < n:
        c = t[i]
        if c == "\\": i += 2; continue
        if c == "[": i = skip_bracket(t, i); continue
        if c == '"': return i + 1
        i += 1
    return n

def parse_script(t, i, end, close=None):
    """Return ([[Word...], ...], index where parsing stopped)."""
    cmds = []
    while i < end:
        # skip whitespace and command separators
        while i < end and (t[i] in " \t\n\r;" or t.startswith("\\\n", i)):
            i += 2 if t[i] == "\\" else 1
        if i >= end: break
        if close and t[i] == close: return cmds, i
        if t[i] == "#":
            while i < end and t[i] != "\n":
                i += 2 if t[i] == "\\" else 1
            continue
        words = []
        while i < end:
            while i < end and (t[i] in " \t" or t.startswith("\\\n", i)):
                i += 2 if t[i] == "\\" else 1
            if i >= end or t[i] in "\n;\r": break
            if close and t[i] == close: break
            s = i
            if t.startswith("{*}", i) and i + 3 < end and t[i + 3] not in " \t\n;":
                i += 3; s = i
            if t[i] == "{":
                j = skip_brace(t, i); words.append(Word("brace", s, j, s + 1, j - 1)); i = j
            elif t[i] == '"':
                j = skip_quote(t, i); words.append(Word("quote", s, j, s + 1, j - 1)); i = j
            else:
                j = i
                while j < end and t[j] not in " \t\n;\r" and not (close and t[j] == close):
                    if t[j] == "\\": j += 2; continue
                    if t[j] == "[": j = skip_bracket(t, j); continue
                    j += 1
                words.append(Word("bare", s, j, s, j)); i = j
        if words: cmds.append(words)
    return cmds, i

# --------------------------------------------------------------- mutations --
EXPR_OPS = [  # (regex on masked expr text, replacement, operator name)
    (r"==", "!=", "eq->ne"), (r"!=", "==", "ne->eq"),
    (r"(?<![<>!=])<=", "<", "le->lt"), (r"(?<![<>!=])>=", ">", "ge->gt"),
    (r"(?<![<>])<(?![<=])", "<=", "lt->le"), (r"(?<![<>-])>(?![>=])", ">=", "gt->ge"),
    (r"&&", "||", "and->or"), (r"\|\|", "&&", "or->and"),
    (r"(?<![\w$])eq(?!\w)", "ne", "streq->strne"), (r"(?<![\w$])ne(?!\w)", "eq", "strne->streq"),
    (r"(?<![\w.$])0(?![\w.])", "1", "0->1"), (r"(?<![\w.$])1(?![\w.])", "0", "1->0"),
    (r"(?<![\w$])true(?!\w)", "false", "true->false"), (r"(?<![\w$])false(?!\w)", "true", "false->true"),
]
ARITH = {"+": ("-", "plus->minus"), "-": ("+", "minus->plus"), "*": ("/", "mul->div"),
         "/": ("*", "div->mul"), "%": ("*", "mod->mul")}
SWAP = {"0": ("1", "0->1"), "1": ("0", "1->0"), "true": ("false", "true->false"), "false": ("true", "false->true")}
NO_DELETE = {"variable", "global", "upvar", "namespace", "package", "proc", "return", "set"} - {"set"}

class Mutator:
    def __init__(self, text):
        self.t = text
        self.sites = []  # (start, end, replacement, op)

    def add(self, s, e, rep, op):
        self.sites.append((s, e, rep, op))

    def lit(self, w):
        return self.t[w.cs:w.ce] if w.kind != "quote" else None

    # an expr text region [s, e): mask literals and recurse into [..]
    def expr(self, s, e):
        t = self.t
        masked = list(t[s:e])
        i = s
        while i < e:
            c = t[i]
            if c == "\\": i += 2; continue
            if c == '"':
                j = min(skip_quote(t, i), e)
                for k in range(i, j): masked[k - s] = " "
                i = j; continue
            if c == "{":
                j = min(skip_brace(t, i), e)
                for k in range(i, j): masked[k - s] = " "
                i = j; continue
            if c == "[":
                j = min(skip_bracket(t, i), e)
                self.script(i + 1, j - 1, in_proc=True, stmt=False)
                for k in range(i, j): masked[k - s] = " "
                i = j; continue
            if c == "$":  # mask variable references incl. array index
                m = re.match(r"\$(\{[^}]*\}|[\w:]+(\([^)]*\))?)", t[i:e])
                if m:
                    for k in range(i, i + m.end()): masked[k - s] = " "
                    i += m.end(); continue
            i += 1
        m_text = "".join(masked)
        for rx, rep, op in EXPR_OPS:
            for m in re.finditer(rx, m_text):
                self.add(s + m.start(), s + m.end(), rep, op)
        # arithmetic: binary + and - only (not a sign, not the exponent of 1e-5), * / % but not **
        for m in re.finditer(r"[-+*/%]", m_text):
            c, k = m.group(), s + m.start()
            if c in "+-":
                before = t[s:k].rstrip()
                if not re.search(r"[\w)\]}\"]$", before) or re.search(r"\d[eE]$", before): continue
            elif c == "*" and "*" in m_text[m.start() - 1:m.start()] + m_text[m.end():m.end() + 1]: continue
            rep, op = ARITH[c]
            self.add(k, k + 1, rep, op)

    def cond(self, w):
        """An if/while condition word: operators inside + negate the whole."""
        self.expr(w.cs, w.ce)
        self.add(w.cs, w.ce, "!(" + self.t[w.cs:w.ce] + ")", "negate-cond")

    def body(self, w, in_proc):
        if w.kind == "brace":
            self.script(w.cs, w.ce, in_proc)

    def script(self, s, e, in_proc, stmt=True):
        cmds, _ = parse_script(self.t, s, e)
        for words in cmds:
            self.command(words, in_proc, stmt)

    def command(self, ws, in_proc, stmt=True):
        t = self.t
        name = self.lit(ws[0]) if ws[0].kind != "quote" else None
        n = len(ws)
        lit = [self.lit(w) for w in ws]
        handled = set([0])  # word indexes already treated as script/expr
        # ---- structural commands
        if name == "if":
            i = 1
            while i < n:
                self.cond(ws[i]); handled.add(i); i += 1
                if i < n and lit[i] == "then": i += 1
                if i < n: self.body(ws[i], in_proc); handled.add(i); i += 1
                if i < n and lit[i] == "elseif": i += 1; continue
                if i < n and lit[i] == "else": i += 1
                if i < n: self.body(ws[i], in_proc); handled.add(i); i += 1
                break
        elif name == "while" and n == 3:
            self.cond(ws[1]); self.body(ws[2], in_proc); handled |= {1, 2}
        elif name == "for" and n == 5:
            self.body(ws[1], in_proc); self.cond(ws[2]); self.body(ws[3], in_proc); self.body(ws[4], in_proc)
            handled |= {1, 2, 3, 4}
        elif name in ("foreach", "lmap") and n >= 4:
            self.body(ws[-1], in_proc); handled.add(n - 1)
        elif name == "proc" and n == 4:
            self.body(ws[3], True); handled |= {1, 2, 3}
        elif name == "namespace" and n >= 4 and lit[1] == "eval":
            self.body(ws[-1], in_proc); handled |= set(range(1, n))
        elif name == "catch" and n >= 2:
            self.body(ws[1], in_proc); handled.add(1)
        elif name == "try" and n >= 2:
            self.body(ws[1], in_proc); handled.add(1)
            i = 2
            while i < n:
                if lit[i] in ("on", "trap") and i + 3 < n:
                    self.body(ws[i + 3], in_proc); handled |= {i, i + 1, i + 2, i + 3}; i += 4
                elif lit[i] == "finally" and i + 1 < n:
                    self.body(ws[i + 1], in_proc); handled |= {i, i + 1}; i += 2
                else: i += 1
        elif name == "switch" and n >= 3:
            last = ws[-1]
            if last.kind == "brace":
                inner, _ = parse_script(t, last.cs, last.ce)  # list words ~ script words
                flat = [w for c in inner for w in c]
                for k in range(1, len(flat), 2):
                    if self.lit(flat[k]) != "-": self.body(flat[k], in_proc)
                handled.add(n - 1)
            handled |= set(range(1, n))  # options/patterns are data
        elif name == "dict" and n >= 4 and lit[1] in ("for", "map", "with", "update", "filter"):
            if lit[1] != "filter": self.body(ws[-1], in_proc)
            handled |= set(range(1, n))
        elif name == "expr" and n == 2 and ws[1].kind == "brace":
            self.expr(ws[1].cs, ws[1].ce); handled.add(1)
        elif name in ("apply", "after", "uplevel", "eval", "time", "trace", "bind", "interp",
                      "oo::class", "oo::define", "method", "constructor", "regexp", "regsub",
                      "string", "format", "scan", "binary", "clock", "subst", "lsearch", "lsort"):
            # data-like or callback args: only bare-word substitutions
            pass
        # ---- simple command mutations
        if in_proc and name == "return" and n == 2 and lit[1] not in ("", "{}") and ws[1].kind != "quote" or \
           in_proc and name == "return" and n == 2 and ws[1].kind == "quote" and t[ws[1].cs:ws[1].ce] != "":
            self.add(ws[1].s, ws[1].e, "{}", "return->empty")
        if name == "incr" and n == 2:
            self.add(ws[1].e, ws[1].e, " -1", "incr->decr")
        if in_proc and stmt and name not in NO_DELETE and name is not None:
            self.add(ws[0].s, ws[-1].e, "", "delete-cmd")
        if name in ("string", "regexp", "regsub", "format", "scan", "binary", "clock", "subst"):
            handled |= set(range(1, n))
        # ---- remaining words: 0/1/true/false swaps; recurse into [..] of bare words
        for k in range(1, n):
            if k in handled: continue
            w = ws[k]
            if w.kind == "bare":
                v = t[w.s:w.e]
                if v in SWAP:
                    self.add(w.s, w.e, *SWAP[v])
                j = w.s
                while j < w.e:
                    if t[j] == "\\": j += 2; continue
                    if t[j] == "[":
                        jj = skip_bracket(t, j); self.script(j + 1, jj - 1, in_proc, stmt=False); j = jj; continue
                    j += 1

def mutants(text):
    m = Mutator(text)
    m.script(0, len(text), in_proc=False)
    seen, out = set(), []
    for s, e, rep, op in sorted(m.sites):
        if (s, e, rep) in seen: continue
        seen.add((s, e, rep))
        out.append((s, e, rep, op, text.count("\n", 0, s) + 1))
    return out

# ------------------------------------------------------- targets, verdicts --
def norm(code):
    """A source line as equivalent.tsv keys it: whitespace runs collapsed."""
    return " ".join(code.split())

def read_tsv(path):
    """Rows of a tab-separated file, without blank and # lines."""
    return [l.split("\t") for l in path.read_text(encoding="utf-8").splitlines()
            if l.strip() and not l.startswith("#")]

def targets():
    """targets.tsv: module -> harness names."""
    return {r[0]: r[1].split(",") for r in read_tsv(HERE / "targets.tsv")}

def equivalent():
    """equivalent.tsv: the (file, op, line) of mutants judged equivalent."""
    return {(r[0], r[1], norm(r[2])) for r in read_tsv(HERE / "equivalent.tsv")}

def line_of(text, ln):
    return norm(text.split("\n")[ln - 1])

def hunks(diff):
    """Line ranges a `git diff -U0` adds on its new side (pure deletions add none)."""
    return [(int(a), int(a) + int(b or 1) - 1)
            for a, b in re.findall(r"^@@ -\S+ \+(\d+)(?:,(\d+))? @@", diff, re.M) if b != "0"]

def summary_md(files, survivors):
    """files: (file, added lines, {status: n}); survivors: (file, line, op, from, to, code)."""
    md = ["## Mutation check (opt-in, non-blocking)", "",
          "| module | lines added | mutants | caught | survived | equivalent | not run or invalid |",
          "| --- | --- | --- | --- | --- | --- | --- |"]
    for f, added, c in files:
        md.append(f"| `{f}` | {added} | {sum(c.values())} | {c.get('killed', 0) + c.get('timeout', 0)} "
                  f"| {c.get('survived', 0)} | {c.get('equivalent', 0)} | {c.get('not-run', 0) + c.get('invalid', 0)} |")
    if not files:
        md.append("| (no line added in a module of scripts/mutation/targets.tsv) | | | | | | |")
    if survivors:
        md += ["", f"### Survivors ({min(len(survivors), MAX_LISTED)} of {len(survivors)} shown)", "",
               "| where | change | line |", "| --- | --- | --- |"]
        cell = lambda s: "`" + norm(s).replace("|", "\\|") + "`" if s.strip() else "(empty)"
        for f, ln, op, frm, to, code in survivors[:MAX_LISTED]:
            md.append(f"| `{f}:{ln}` | {cell(frm)} -> {cell(to)} ({op}) | {cell(code[:80])} |")
    md += ["", "A survivor is a lead, not a defect. Add a check only when a user or a caller could "
           "observe the change, at most five per PR; record equivalent mutants in "
           "`scripts/mutation/equivalent.tsv`. How to judge them: `.claude/skills/mutant-triage/SKILL.md`."]
    return "\n".join(md) + "\n"

# ------------------------------------------------------------------ runner --
REDIRECT = r'''
lassign $argv target mutant harness
set argv [lrange $argv 3 end]; set argc [llength $argv]; set argv0 $harness
set ::__target [file normalize $target]
# read now: a harness may replace open/read before the target is sourced
set f [open $mutant r]; set ::__text [read $f]; close $f; unset f
rename ::source ::__realsource
proc ::source {args} {
    if {[file normalize [lindex $args end]] eq $::__target} {
        set old [info script]; info script $::__target
        set code [catch {uplevel 1 $::__text} r opts]
        info script $old
        if {$code == 0 || $code == 2} { return $r }
        # catch options carry -level 0, which would not leave this proc
        return -options [dict incr opts -level] $r
    }
    uplevel 1 [list ::__realsource {*}$args]
}
::__realsource $harness
'''

def summary(out):
    lines = [l for l in out.splitlines() if l.strip()]
    fails = sorted(l.strip() for l in lines if l.lstrip().startswith("FAIL"))
    return (lines[-1] if lines else ""), fails

# A mutant that crashes a harness skips its cleanup, so its temp files would
# pile up in the system temp directory: every run gets one inside WORK, which
# is removed at the end. The harnesses name their files by pid, so parallel
# runs can share it.
def tmp_env():
    tmp = WORK / "tmp"
    tmp.mkdir(exist_ok=True)
    return {**os.environ, "TMPDIR": str(tmp), "TMP": str(tmp), "TEMP": str(tmp)}

def run_one(repo, target, harness, path, timeout):
    t0 = time.perf_counter()
    try:
        p = subprocess.run([TCLSH, str(WORK / "redirect.tcl"), target, str(path), harness], cwd=repo,
                           env=tmp_env(), capture_output=True, text=True, timeout=timeout, errors="replace")
        rc, out = p.returncode, p.stdout + p.stderr
    except subprocess.TimeoutExpired:
        rc, out = "T", ""
    return rc, out, time.perf_counter() - t0

def run_file(repo, file, harnesses, text, ms, jobs, deadline):
    """Run the mutants ms of file; one (status, how, seconds, detail) each.
    Mutants not started by the deadline (perf_counter time) are 'not-run'."""
    base = []  # per harness: (name, rc, last, fails, timeout, clean time); fastest first
    for h in harnesses:
        h = h if "/" in h else f"tests/tcl/{h}.tcl"
        rc, out, t = run_one(repo, file, h, repo / file, 300)
        last, fails = summary(out)
        base.append((h, rc, last, fails, max(5.0, 10 * t), t))
        print(f"baseline {h} rc={rc} t={t:.2f}s last={last!r}", flush=True)
    base.sort(key=lambda b: b[5])
    stem = pathlib.Path(file).stem
    def job(idx):
        if time.perf_counter() > deadline:
            return "not-run", "", 0.0, ""
        s, e, rep, op, ln = ms[idx]
        p = WORK / f"{stem}_m{idx}.tcl"
        p.write_bytes((text[:s] + rep + text[e:]).encode("utf-8", "surrogateescape"))
        st, how, msg, total = "survived", "", "", 0.0
        for h, brc, blast, bfails, tmo, _ in base:  # stop at the first harness that kills
            rc, out, dt = run_one(repo, file, h, p, tmo)
            total += dt
            last, fails = summary(out)
            if rc == "T": st, msg = "timeout", h; break
            if "syntax error in expression" in out or "missing close-" in out or "extra characters after close" in out:
                st, msg = "invalid", last; break
            if not (rc == brc and last == blast and fails == bfails):
                st = "killed"; how = "crash" if "while executing" in out else "assert"
                msg = pathlib.Path(h).stem + ": " + ((sorted(set(fails) - set(bfails))[:1] or [last])[0])[:90]
                break
        p.unlink()
        return st, how, total, msg
    with cf.ThreadPoolExecutor(jobs) as ex:
        return list(ex.map(job, range(len(ms))))

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd", choices=("list", "run", "diff"))
    ap.add_argument("file", help="the Tcl file (list, run) or the base ref (diff)")
    ap.add_argument("harness", nargs="?")
    ap.add_argument("--repo", default=".")
    ap.add_argument("--lines", default=""); ap.add_argument("--jobs", type=int, default=os.cpu_count())
    ap.add_argument("--out", default="")
    ap.add_argument("--budget", type=float, default=0, help="seconds; mutants not started by then are not run")
    ap.add_argument("--summary", default="", help="diff: append a Markdown summary to this file")
    a = ap.parse_args()
    repo = pathlib.Path(a.repo)
    git = lambda *args: subprocess.run(["git", "-C", str(repo), *args], capture_output=True, text=True,
                                       encoding="utf-8", errors="surrogateescape", check=True).stdout
    if a.cmd == "diff":
        base = git("merge-base", a.file, "HEAD").strip()
        tg = targets()
        work = [(f, tg[f], hunks(git("diff", "-U0", base, "--", f)))
                for f in git("diff", "--name-only", "--diff-filter=d", base).split() if f in tg]
    else:
        keep = [tuple(map(int, r.split("-"))) if "-" in r else (int(r), int(r)) for r in a.lines.split(",") if r]
        work = [(a.file, (a.harness or "").split(","), keep or [(1, 10**9)])]
    eq = equivalent()
    if a.cmd != "list":
        (WORK / "redirect.tcl").write_text(REDIRECT)
    deadline = time.perf_counter() + (a.budget or 1e9)
    t0 = time.perf_counter(); cpu = 0.0
    rows, files, total = [], [], {}
    for f, harnesses, rng in work:
        text = (repo / f).read_bytes().decode("utf-8", "surrogateescape")
        ms = [m for m in mutants(text) if any(lo <= m[4] <= hi for lo, hi in rng)]
        if a.cmd == "list":
            for s, e, rep, op, ln in ms:
                print(f"{ln}\t{op}\t{text[s:e][:40]!r}\t{rep[:40]!r}")
            print(f"# {len(ms)} mutants", file=sys.stderr)
            continue
        if not ms:  # added lines with nothing to mutate (comments, data) still get a row
            files.append((f, sum(hi - lo + 1 for lo, hi in rng) if a.cmd == "diff" else 0, {}))
            continue
        skip = [(f, m[3], line_of(text, m[4])) in eq for m in ms]
        res = run_file(repo, f, harnesses, text, [m for m, k in zip(ms, skip) if not k], a.jobs, deadline)
        res.reverse()
        counts = {}
        for (s, e, rep, op, ln), k in zip(ms, skip):
            st, how, dt, msg = ("equivalent", "", 0.0, "equivalent.tsv") if k else res.pop()
            counts[st] = counts.get(st, 0) + 1; total[st] = total.get(st, 0) + 1; cpu += dt
            rows.append((f, ln, op, text[s:e][:60], rep[:60], st, how, dt, msg, line_of(text, ln)))
        files.append((f, sum(hi - lo + 1 for lo, hi in rng) if a.cmd == "diff" else 0, counts))
    if a.cmd == "list":
        shutil.rmtree(WORK, ignore_errors=True); return
    wall = time.perf_counter() - t0
    name = a.out or ((pathlib.Path(a.file).stem if a.cmd == "run" else "diff") + ".mut.tsv")
    with open(name, "w", encoding="utf-8") as out:
        out.write("file\tline\top\tfrom\tto\tstatus\thow\tseconds\tdetail\tcode\n")
        for f, ln, op, frm, to, st, how, dt, msg, code in rows:
            out.write(f"{f}\t{ln}\t{op}\t{frm!r}\t{to!r}\t{st}\t{how}\t{dt:.2f}\t{msg}\t{code}\n")
    # a timeout counts as caught, as in PIT and Stryker: the limit is 10x the clean run, at least 5 s
    k, sv = total.get("killed", 0) + total.get("timeout", 0), total.get("survived", 0)
    score = k / (k + sv) if k + sv else 0
    print(f"generated={len(rows)} {total} score={score:.3f} ((killed+timeout)/(killed+timeout+survived)) "
          f"wall={wall:.1f}s cpu_sum={cpu:.1f}s jobs={a.jobs} out={name}")
    if a.summary:
        surv = [(f, ln, op, frm, to, code) for f, ln, op, frm, to, st, *_, code in rows if st == "survived"]
        with open(a.summary, "a", encoding="utf-8") as s:
            s.write(summary_md(files, surv))
    shutil.rmtree(WORK, ignore_errors=True)

if __name__ == "__main__":
    main()
