# Threads in the review pass

The review pass reads **Threads** and **Hash** from the engine preset
(`tcl/tools/game_review.tcl:304-330`), capped at `MAX_PASS_THREADS` (8, `:83`) and
`MAX_PASS_HASH`. This note records what multi-threading costs the pass, measured
rather than assumed, and why the numbers are worth re-taking when the engine
changes.

## Why threads are not free here

The transposition table is **one table shared by every thread**, and Stockfish
leaves the accesses racy on purpose — `tt.h`:

> "There is only one global hash table for the engine and all its threads … we
> even allow racy updates between threads to and from the TT, as taking the time
> to synchronize access would cost thinking time and thus Elo."

So a multi-threaded search is not reproducible even from an empty table: which
thread writes what, and which entries survive, depends on timing.

At a fixed **depth** the cost is nodes. Lazy SMP gives every thread a slightly
different tree, so four threads reach the same depth having searched far more
positions. Nodes are cheap only if the wall clock rewards them; at a fixed depth
it does not.

## The measurement

Stockfish 19, Ryzen 7 2700X under WSL2, presets of 64 MB and 512 MB.

Reproducibility, fixed 60 000-node budget, 44 games (88 game-sides, 3 244 judged
moves), shipped ceiling:

| arm | accuracy | ACPL | perf rating | moves whose label changes vs the repeat |
|---|---|---|---|---|
| 1 thread | 83.25 | 40.0 | 1685 | **0 (0.0%)** |
| 4 threads | 83.23 | 40.7 | 1657 | 814 (25.1%) |
| 8 threads | 83.34 | 40.3 | 1670 | — (25.3% against 1 thread) |

Wall clock and nodes at a fixed depth, one position, `go depth 22`, 512 MB table:

| threads | wall | nodes |
|---|---|---|
| 1 | 6.4 s | 2.3 M |
| 4 | 13.2 s | 19.3 M |

Four threads buy about 4× the throughput and spend 8.4× the nodes, so they finish
**2.1× slower** at the same depth. At depth 18 over three games, one game at a
time: 187 s / 292 s / 416 s for 1 / 4 / 8 threads.

## When threads would help

Only when the limit is **time**, not depth. A time-limited search spends extra
nodes on a deeper tree, which is the normal engine-scaling case; a depth-limited
search spends them on duplication and stops at the same place. The review pass is
depth-limited in practice — depth 22 finished in 3.6–6.4 s against a 120 s
`movetime` — so at the shipped presets the depth bound arrives first and threads
cannot buy anything.

## The rule the pass runs by

`::review::effective` (`tcl/tools/game_review.tcl`) reads the limits the pass will
search under and decides Threads from them:

- **No time cap** (`::review::passLimits` gives no movetime): **1 thread**,
  whatever the preset's Threads say. The pass is bounded by depth either way -
  `passLimits` always supplies one - and the threads would only add duplicated
  nodes, wall time and a different label on a rerun.
- **A time cap** (movetime set): the preset's Threads, still capped at
  `MAX_PASS_THREADS` (8), because there the extra nodes buy depth.

The discriminator is the time cap, not the presence of a Depth: every pass has a
Depth, so "depth-bound" on its own would describe all of them. A preset that
sets both is read as time-capped - the cap is the limit it asked the pass to
obey - and if such a search happens to finish on depth first, that pass is still
not reproducible.

The preset is the only input. A review pass is configured from its engine preset
and the verifier - the second opinion on the Brilliant and Great labels - is
configured from ITS preset, with the same review caps applied (threads to 8, hash
to 2048) and the same one-thread rule read off that preset's own limits. The
limits the verifier is then made to search under are the pass's, so a second
opinion searches as deep, or as long, as the pass it is checking; the thread
count is the user's preset's, because the engine is the user's choice. Nothing
about the pass's limits rewrites the preset.

A preset that states no Threads is left stating none: "" is the engine's own
default, and the pass does not invent a UCI option the engine does not
advertise. The preset itself is never rewritten — only the numbers the pass
takes from it. The same proc decides for every pass (Game Review, Move Comment,
batch annotate, the rapid pass, the threat probe), so there is one rule.

## Scope of the result — read this before reusing the numbers

- **Engine and version specific.** Both the node overhead of Lazy SMP and its
  parallel scaling change between engine releases and between engines. The
  *reproducibility* argument follows from a shared, racy hash and applies to any
  engine built that way; the *time* result is Stockfish 19's and must be
  re-measured for another engine or another version.
- **Not expected to change with the CPU in direction.** More cores raise
  throughput for both arms; they do not remove the duplicated nodes. A machine
  with many more cores could still tip the wall-clock balance, which is why the
  re-measurement is a measurement and not an extrapolation.
- **Preset specific.** The overhead depends on depth, hash size and MultiPV. The
  numbers above are for the shipped presets; a much larger hash reduces the
  penalty, a much smaller one increases it.
- **Pinned settings may want to differ per engine.** If a future pass pins
  threads per engine or per version, that is the place for it — a single global
  constant would be wrong for the next engine.

## Re-measuring

The measurements came from a separate study tree, not from this one: the engine
pass harness and the corpus are not part of this repository, so there is no script
here to re-run. What a re-measurement has to reproduce is the shape of the
experiment, and it is deliberately simple:

- one engine pass per arm, the same positions in the same order, `MultiPV 1`,
  the same depth or node budget, and only `Threads` varying between arms;
- the second arm of the reproducibility check is the *same* settings run twice,
  not a different thread count — that is what separates "the engine varies with
  threads" from "the engine varies at all";
- compare the per-move labels of two arms, not the engine's own evals: the
  question is whether a reader's verdict changes, and a label is the verdict.

A harness cannot see this: the difference is not a failing assertion, it is a
different answer to the same question.
