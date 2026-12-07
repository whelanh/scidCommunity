---
name: mutant-triage
description: Triage the surviving mutants of a Tcl mutation run (mutate_tcl.py or any list of file, line, original and mutated text) - decide one by one which are real test gaps, which are equivalent or not worth a test (the default: no new test), and add one-line checks to the existing harnesses only for gaps a user or a caller could observe, at most five per PR, verified by rerunning the mutants. Use when asked to review mutation survivors or to act on a mutation report.
---

# Triaging surviving mutants

A survivor is a code change no test noticed. It is a lead, not a defect:
about half of them change nothing that matters. The goal is the few checks
that pin down real behaviour, not a higher score. **Never edit production
code to kill a mutant.**

**Default to no new test.** A check that pins the implementation instead of
the behaviour makes a later refactor fail for no reason a user would see.
Add one only when the mutant changes something a user or a caller could
observe. "Equivalent" and "skip" are normal outcomes, not failures, and
most survivors should end there.

**At most five new checks per PR.** If more gaps qualify, keep the five a
user would notice first and list the rest in the report: a PR that needs
more says something about its size or design, so tell the author. Fixing a
check that passes for the wrong reason, or a stub that ignores its calls,
is not a new check: it makes the harness more truthful without making it
bigger. A stub fix makes the stub behave like the real call it stands in
for, nothing more; a "fix" that needs substantial new stub machinery
counts as new checks, against the five.

## Steps

1. Get the survivors. The PR author runs this before asking for review:
   `python scripts/mutation/mutate_tcl.py diff upstream/github` (the lines
   the branch adds in the modules of `scripts/mutation/targets.tsv`), and
   pastes the table it prints into the PR description. The `mutation`
   label is the maintainer's: he adds it when he wants CI to confirm a
   table, or when a contributor asks him to. Take the rows with
   `status` = `survived` in the TSV it writes (`file line op from to status
   how seconds detail code`). Group them by line, then by proc.
2. Read each proc whole. For each survivor, find **who feeds the input**
   (grep the callers in `tcl/`):
   - user text (a form field, a typed range), a database, the network;
   - only text the program wrote itself (a log row, a meta field written
     by a matching formatter);
   - a file that a crash, a sync client or an antivirus could damage.
3. Give each survivor one verdict and a one-line reason:
   - **gap**: a realistic input gives a different result that a user or a
     caller can see: a value returned, a file or a database written, a
     message, a board or a status shown, a call made to another module. A
     difference that stays inside the proc is not a gap. Write the check.
   - **equivalent**: no input can tell the two versions apart. State why
     (`left is only tested for zero`, `the value is never read`). "Probably
     harmless" is not a reason. After the rerun in step 6, record it in
     `scripts/mutation/equivalent.tsv` so the next run does not show it
     again: one tab-separated row of four columns, `file`, `op`, `code`
     (copied from the run's TSV) and the reason. Not before: the mutator
     never runs a mutant listed there, so a row added now would hide it
     from the rerun that checks the verdict.
   - **skip**: a different behaviour exists but no real path reaches it
     (input only ever machine-written, a caller that returns first, a state
     the UI cannot make). Name the caller or the writer, with `file:line`.
   - **test bug**: an existing check next to the survivor passes for the
     wrong reason (e.g. it passes a list where a number is meant, and is
     refused as a non-number). Fix that check, do not add another.
   - **dead code**: the mutated statement has no effect at all (its result
     is overwritten). Report it; remove it in a separate commit, not here.
   - **design question**: a test would freeze behaviour nobody decided
     (is 0 "unknown" or a value?). Do not write it; ask the author.
4. Rank the gaps by what a user would notice first and write the top
   five (cheapest first among equals):
   - in the harness that already tests the proc, in the matching section,
     in its own style (`check` / `checkEq`, a name that says the behaviour:
     `"a one-exercise circle completes"`);
   - one check per behaviour, killing every survivor of that behaviour;
   - fixtures in the file's real format (read the reader first: `log.tsv`
     is tab-separated, a row with spaces is ignored and kills nothing);
   - when the harness stubs a dependency (`sc_*`, the engine, Tk), a run
     of survivors on calls to it usually means the stub ignores them
     (`push`/`pop` that do nothing, a position that is the same before
     and after `sc_move end`). Make the stub behave like the real thing
     first, as the code's own comments describe it; one check then kills
     the whole run;
   - no new helper, no new harness, no new file.
5. Run the harness: every new check passes on the unmodified code.
6. Rerun the mutator on the same lines (`--lines`, or `diff` again). Every
   gap you wrote a check for and every **test bug** must now be killed. A
   gap still alive means the check is wrong (step 4 gives the usual
   causes). An equivalent that dies may mean the verdict was wrong: read
   the check that killed it and its failure message first. If the check
   fails because the behaviour really changed, reclassify it as a gap; if
   the kill was a timeout or a flaky run, rerun it with fewer jobs, and keep
   the verdict only if it then survives. For a gap, a timeout counts as
   killed when the gap's reason is a wait that never ends; otherwise
   rerun it with fewer jobs before trusting it.
7. Commit the checks and the new `equivalent.tsv` rows on their own
   (`tests: ...`), apart from the feature and from any dead-code removal;
   the body lists the gaps closed and the verdicts recorded.

## Report

For the author, who acts on it before review; short:

- counts per verdict, and the survivors before and after;
- gaps beyond the five checks, each with `file:line` and one line on what
  a user would see;
- per gap: `file:line`, the mutant, the check that kills it;
- skips and equivalents grouped by reason, one line per group;
- design questions and dead code, each with `file:line`.

## Limits

- Judging "equivalent" is the usual mistake: the rerun in step 6 is the
  only proof for gaps, and a careful argument the only one for the rest.
- Behaviour that depends on the platform (encoding, file order of `glob`)
  can survive on one system and die on another: say so in the reason.
- The share of real gaps follows the harness, not the code: 23 of 76 on
  a dense harness (Woodpecker, PR #560), 58 of 95 on a 19-check one
  (`xfcc_eval.tcl`, PR #572). A high share is a reason to read the
  harness's own claims against its checks, and to say so to the author
  rather than to write every check.
