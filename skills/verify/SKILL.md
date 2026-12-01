---
name: verify
description: Use at the end of every phase (M and L tasks) and before saying any task is done or fixed. Runs real verification commands, records the actual output in progress.md, then makes a git checkpoint commit. A hook blocks finishing a phase without a recorded PASS.
---

# Verify, record, checkpoint

## 1. Find the commands
In order of priority:
1. The phase's **Verify** line in `plan.md`
2. `verify:` in `.planning/config.md`
3. Scripts in `package.json`, in this order if present: `typecheck` (or `tsc --noEmit` if there is a `tsconfig.json` and no script), `lint`, `test`, `build`
4. The project's obvious equivalents for other stacks (`cargo test`, `go test ./...`, `pytest`, …)

Run tests in non-watch mode (`CI=true`, `--run`, `--watchAll=false`). If no check exists at all, say so plainly and describe the manual check you did instead. That is a weak verification; flag it, don't hide it.

## 2. Run them for real
Run each command. Read the output. Exit code 0 is necessary but not enough: look for skipped tests, warnings promoted to errors, and "0 tests found".

## 3. Record the evidence
Append to `.planning/<slug>/progress.md`:

```
VERIFY phase <N>: PASS
$ <command>
<last ~20 lines of real output>
```

Use `FAIL` when it failed, then fix and re-run. Never write `PASS` for a command you did not run in this phase. Never paste output from memory.

## 4. Mark the phase and checkpoint
Only after a recorded PASS:
1. Tick the phase in `plan.md` (`- [x] Phase N: …`) and set `phase:` to the next number.
2. Commit (unless `commit_per_phase: no`):
   - On `main`/`master` with `protect_main: yes` (default): ask once whether to create a branch first.
   - Stage only the files this phase touched (plus `.planning/` if the user keeps it in git). Never `git add -A` blindly.
   - Message: `lf: phase <N> — <phase title>`
3. If all phases are ticked: set `status: done`, add a short summary to `progress.md`, and tell the user what was verified and how.

## S tasks
No files. Run the quickest relevant check and mention the result in one line, e.g. `typecheck passed`.

## Honesty rule
"Should work", "looks correct" and "I've implemented" are not verification. If you could not run a check, say "not verified" and why.
