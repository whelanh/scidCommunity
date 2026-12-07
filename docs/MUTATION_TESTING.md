# Mutation testing (opt-in)

Passing tests show that code runs, not that a test would fail if the code were
wrong. The mutation check tests the tests: it makes small changes to the Tcl
lines a branch adds (`<` to `<=`, `&&` to `||`, `+` to `-`, a deleted command,
an empty return) and reruns every harness that loads the file. A change no
harness notices is a **survivor**: a lead to a missing check, with its file and
line.

It came out of Discussion #622 and is opt-in, non-blocking and limited to a
few logic-heavy modules. It checks the tests, not the code: a clean run means
the tests would notice changes to the added lines, not that those lines are
right.

## What it covers

Only the modules in `scripts/mutation/targets.tsv`: pure-Tcl, `tclsh`-tested,
logic-heavy code (accuracy, move labels, performance rating, score seed, EPD
analysis, Lichess puzzles, ICCF/LSS evaluate, Woodpecker, the board model in
`tcl/utils/chessboard.tcl`, the review report, comment facts, search sets). It
does not see GUI/Tk code, the C++ engine or translations, and it mutates only
lines the branch **adds**, so a pure refactor reports nothing.

## For contributors

If your PR adds logic to a module in `targets.tsv`, run this before asking for
review, from the repository root with `tclsh` on `PATH`:

```sh
python scripts/mutation/mutate_tcl.py diff upstream/github
```

(`upstream` being your remote for `whelanh/scidCommunity`.) Paste the table it
prints into the PR description. It takes seconds to a minute on a desktop.

Then look at the survivors, by hand or with the `mutant-triage` skill (ask
Claude Code to "triage the mutation survivors"). The rules, in short:

- **Default to no new test.** Add a check only when the mutant changes
  something a user or a caller could observe: a value returned, a file or
  database written, a message or board shown. A check that pins the
  implementation makes a later refactor fail for no reason anyone would see.
- **At most five new checks per PR**, the five a user would notice first. Fixing
  a check that passes for the wrong reason, or a stub that ignores its calls,
  does not count. If more gaps qualify, list them in the PR: needing more
  usually says something about the PR's size.
- **Equivalent mutants** (no input can tell them apart from the original) go in
  `scripts/mutation/equivalent.tsv` with a one-line reason, *after* the rerun
  that proves your new checks: the mutator never runs a mutant listed there.
- **Never change production code to kill a mutant.** Dead code a survivor
  reveals is removed in its own commit.

Read the survivors, not the score. Scores vary a lot by module and harness and
are not a target.

## For the maintainer

- **The `mutation` label** runs the same check in CI
  (`.github/workflows/mutation-diff.yml`) and writes the table to the job
  summary. Outside contributors cannot add labels; add it when you want CI to
  confirm a pasted table, or when asked. It never fails the PR and never
  comments; each push to a labelled PR runs it again.
- **When to ask for it:** new logic in a target module, a large batch of new
  tests, or a number a user sees (accuracy, ratings, scores). Skip it for GUI,
  C++, translation and documentation changes, and for small fixes that already
  bring a targeted test.
- **When a harness starts loading a target module,** add it to that module's
  row in `targets.tsv` by hand. Otherwise its catches are not counted and its
  mutants show as false survivors. Nothing flags this automatically.
- **Stale `equivalent.tsv` rows:** a row stops matching when its line changes.
  `python scripts/mutation/test_mutate_tcl.py` prints a `NOTE` for each; judge
  the line again or delete the row.
- **Budget:** the CI job runs mutants for at most 20 minutes (the rest are
  reported as "not run") and times out at 30.

### Sunset

After about 10 labelled PRs (`gh pr list --state all --label mutation`, plus
the PRs that pasted a table), look at whether the check caught anything that
mattered beyond the first trial. If it did not, delete
`.github/workflows/mutation-diff.yml`; the script and skill can stay as local
tools or go too.

## Running it directly

```sh
# every mutant of a file, against the harnesses that load it
python scripts/mutation/mutate_tcl.py run tcl/tools/accuracy.tcl review_report,perf_rating
# only some lines
python scripts/mutation/mutate_tcl.py run tcl/tools/xfcc_eval.tcl xfcc_eval --lines 80-120
# list the mutants without running them
python scripts/mutation/mutate_tcl.py list tcl/tools/woodpecker_core.tcl
# the mutator's own self-test
python scripts/mutation/test_mutate_tcl.py
```

Each run writes a TSV (`file line op from to status how seconds detail code`)
next to where it is run; `status` is `killed`, `timeout` (counted as caught),
`survived`, `equivalent`, `invalid` or `not-run`. No repository file is
modified: the harness loads the mutant through a redirected `source`, and the
harnesses' temporary files go in the mutator's own work directory, removed at
the end.

Known limits: the Tcl parsing is an approximation; an unbraced multi-word
`expr` (`expr $a + 1`) is not mutated; `wish` harnesses are not run.
