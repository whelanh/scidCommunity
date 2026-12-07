---
name: mutant-triage
description: Triage the surviving mutants of a Tcl mutation run (mutate_tcl.py or any list of file, line, original and mutated text) - decide one by one which are real test gaps, which are equivalent or not worth a test, and add one-line checks to the existing harnesses only for the real gaps, verified by rerunning the mutants. Use when asked to review mutation survivors or to act on a mutation report.
---

# Triaging surviving mutants

A survivor is a code change no test noticed. It is a lead, not a defect:
about half of them change nothing that matters. The goal is the few checks
that pin down real behaviour, not a higher score. **Never edit production
code to kill a mutant.**

## Steps

1. Get the survivors: the rows with `status` = `survived` in the run's TSV
   (`line op from to status how seconds detail`), limited to the lines the
   change under review added. Group them by line, then by proc.
2. Read each proc whole. For each survivor, find **who feeds the input**
   (grep the callers in `tcl/`):
   - user text (a form field, a typed range), a database, the network;
   - only text the program wrote itself (a log row, a meta field written
     by a matching formatter);
   - a file that a crash, a sync client or an antivirus could damage.
3. Give each survivor one verdict and a one-line reason:
   - **gap**: a realistic input behaves differently. Write the check.
   - **equivalent**: no input can tell the two versions apart. State why
     (`left is only tested for zero`, `the value is never read`). "Probably
     harmless" is not a reason.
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
4. Write the gap checks, cheapest first:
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
6. Rerun the mutator on the same lines (`--lines`). Every **gap** and
   **test bug** must now be killed. A gap still alive means the check is
   wrong (step 4 gives the usual causes). An equivalent that dies means the
   verdict was wrong: reclassify it as a gap. A timeout counts as killed
   when the gap's reason is a wait that never ends; otherwise rerun it
   with fewer jobs before trusting it.
7. Commit the checks on their own (`tests: ...`), apart from the feature
   and from any dead-code removal; the body lists the gaps closed.

## Report

To the author or the reviewer, short:

- counts per verdict, and the survivors before and after;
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
  harness's own claims against its checks.
