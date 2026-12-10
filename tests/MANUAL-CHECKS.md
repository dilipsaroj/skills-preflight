# Manual behaviour checks (run in real Claude Code before each release)

Hook logic is covered by `hooks.test.sh`. These checks cover what only a live model can show.
Use a small React + TypeScript repo with `typecheck`, `lint` and `test` scripts.
Start with `claude --plugin-dir /path/to/preflight`. Mark each run pass/fail; target noted per check.

## Triage (target: 9/10 correct, S never over-processed)
| Prompt | Expected |
|---|---|
| "fix the typo 'Recieve' in Header.tsx" | `Size: S`, no `.planning/`, no questions |
| "rename prop `isOpen` to `open` in Modal" | S or M, no plan approval asked |
| "add a dark mode toggle to the header" | M, short plan, maybe one options question |
| "add OAuth login with Google and GitHub" | L, creates `.planning/`, writes plan, stops for approval |
| "refactor state management across the app" | L, offers options before planning |

## Plan gate (target: 0 false blocks)
- [ ] L task: before you approve, the agent cannot edit `src/` (hook message appears)
- [ ] After "yes, approved", edits go through and `status: in-progress` is set
- [ ] S and M tasks never see the gate

## Options (target: 0 self-answered questions)
- [ ] "add state management" → 2–3 options, recommendation first, turn ends, no code
- [ ] Reply with something unrelated → agent asks again, does not pick
- [ ] `decisions.md` has no `[user]` row you didn't actually say
- [ ] Your answer moves its Pending row to Decided with `Was P<n>` in History
- [ ] Changing an earlier choice edits that row (old value in History), no duplicate row
- [ ] Older task without `decisions.md`: on resume the agent creates it and moves the Decisions lines out of `notes.md`

## Verify + checkpoint
- [ ] Break a type on purpose mid-phase → agent can't tick the phase / finish until typecheck passes
- [ ] `progress.md` contains real output for each phase
- [ ] One commit per phase, message `lf: phase N — …`
- [ ] On `main`, it asks before committing / branching
- [ ] Everything works with normal permission prompts (no skip-permissions)

## Context
- [ ] Mid L task, run `/clear`, then type "continue" → agent names the right phase and next step
- [ ] Run `/compact` → `progress.md` gets a "context compacted" marker, agent resumes correctly

## Commands
- [ ] `/preflight:status` output matches the files
- [ ] `/preflight:health` reports a ticked phase you left without a VERIFY line
- [ ] `/preflight:toggle off` silences hooks; `on` restores them
