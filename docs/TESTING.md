# Adding and running tests

Tcl harnesses live in `tests/tcl/` (`tests/cql/` for the CQL ones). CI runs them
from `.github/workflows/tcl-tests.yml`; the list of what runs, and with which
interpreter, is `tests/ci/harnesses.tsv`.

## Adding a harness

A new `tests/tcl/*.tcl` file needs **both** of these, or CI goes red or silently
skips it:

1. **A row in `tests/ci/harnesses.tsv`**: job, interpreter, path, label.
   The step "Every harness is wired" fails for any file under `tests/tcl/` that
   has no row (a library that other harnesses `source` goes in
   `tests/ci/unwired-harnesses.txt` instead).
2. **For `wish` and `app` harnesses, also a step in the workflow.** Only the
   `tcl-harnesses` job (the `tclsh` rows) runs straight from the manifest. The
   `tk-dialogs` and `startup-smoke` jobs still list their steps by hand, and the
   Tcl 9.0 job reads the manifest, so a row alone does not run the harness in
   those two jobs.

| Interpreter | Runs as | Use it when |
|---|---|---|
| `tclsh` | `tclsh <path>` | the logic needs no Tk and no `sc_*` commands |
| `wish` | `xvfb-run -a wish <path>` | it needs Tk widgets but not the engine |
| `app` | `xvfb-run -a AppDir/usr/bin/scidCommunity <path>` | it needs the `sc_*` commands (databases, filters, games) |

Keep rows grouped with related harnesses; appending to the end of a job's rows
is what makes two open PRs conflict on this file, and the fix is to keep both.

## Running locally

```sh
tclsh tests/tcl/<name>.tcl                       # tclsh rows
xvfb-run -a wish tests/tcl/<name>.tcl            # wish rows
xvfb-run -a build/scidCommunity tests/tcl/<name>.tcl   # app rows (needs a build)
```

The app binary reads the Tcl from the source tree, so a Tcl-only change does not
need a rebuild; a change under `src/` does.

## Writing them so they are safe to run anywhere

- **Never delete a path you did not create.** Make a fixture directory of your
  own (a `-[pid]-[clock milliseconds]` suffix under the temp directory) and
  remove only that. A fixed `./fixture` that a `file delete -force` removes will
  one day be somebody's real folder.
- **Close a database before deleting its files.** Windows refuses to delete
  files that are still open.
- **Make the assertion able to fail.** `lmap ... {winfo exists ...}` always has
  one element per item; sum the results instead. A check on a value the
  scenario never reaches (a selection with no row, a click on the wrong
  coordinates) passes without testing anything.
- **A test for a fix should fail without the fix.** Stash the fix and run it.
- Compare against what the code under test actually produces (the option
  database, `sc_base gameslist`), not a table copied from the implementation.

For logic in the modules of `scripts/mutation/targets.tsv`, the opt-in
mutation check shows which added lines no check would notice changing; see
`docs/MUTATION_TESTING.md`.

## Language catalogues

A new `translate` key goes through the pipeline (`propagatelang.tcl`,
`machineTranslate.py`, `cleanNewFiles.py`; see `docs/ADDING_A_LANGUAGE.md`),
not by hand-writing each catalogue. `tcl/lang/serbian.tcl` (Serbian Latin) is
legacy: do not add keys to it; only `SerbCyr.tcl` is maintained.
