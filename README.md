# preflight

**Discipline for Claude Code that scales with the task.**
Size the task → plan first → ask before deciding → verify every phase → checkpoint with git → keep notes on disk.
A typo gets zero ceremony. A feature gets the full flow, enforced by hooks.

> 5 skills · 5 small bash hooks · 4 commands. Readable in 10 minutes. Works without `--dangerously-skip-permissions`.

---

## Why

Coding agents jump straight into code, guess instead of asking, say "done" without running anything, and lose the thread when context fills up. Existing frameworks fix this with dozens of commands and agents, and charge the same ceremony for a one-line fix as for a feature.

preflight keeps only what changes outcomes, and makes the important parts **deterministic** (hooks) instead of hoping the model remembers a prompt.

## The six pillars

| Pillar | What happens | Enforced by |
|---|---|---|
| **Size first** | Every change request is classified **S / M / L** before any work. Unsure → smaller. | `triage` skill + per-prompt hook |
| **Clear context** | M/L state lives in `.planning/<task>/`. After `/clear` or compaction the plan and recent progress are reloaded automatically. | `SessionStart` + `PreCompact` hooks |
| **Plan first** | L tasks get a phased plan with a verify step per phase. **Code edits are blocked** until you approve it. | `PreToolUse` hook (plan gate) |
| **Ask for options** | Real design choices get 2–3 options with trade-offs, then the agent **stops**. It never answers its own question. Every decision is logged as `[user]` or `[agent-default]`. | `options` skill + gate while `waiting-user` |
| **Verifiable phases** | A phase can't be marked done without a recorded `VERIFY phase N: PASS` with real command output. | `Stop` hook (verify gate) |
| **Checkpoints** | One git commit per verified phase (`lf: phase N — …`). Asks before committing on `main`. | `verify` skill |

### How the size changes the process

| Size | Example | Process |
|---|---|---|
| **S** | fix a typo, rename a prop | Do it, run the quick check. No files, no questions. |
| **M** | add a dark-mode toggle | Short plan in the reply, options only if there's a real fork, verify, commit. |
| **L** | add OAuth login | `.planning/` files, approved plan, phase-by-phase with verify + commit each. |

Override any time: `/preflight:size L`.

## Install

In Claude Code:

```
/plugin marketplace add dilipsaroj/skills-preflight
/plugin install preflight@skills-preflight
```

Restart Claude Code (or start a new session) so the hooks load.

**Requirements:** Claude Code with plugin support, `bash` (macOS/Linux; Git Bash on Windows). `jq` is used if installed, not required.

### Claude Code vs other agents

preflight's enforcement lives in **hooks**, which are a Claude Code plugin feature. Other agents read only the skills.

| Agent | Install | What you get |
|---|---|---|
| **Claude Code (CLI)** | `/plugin marketplace add dilipsaroj/skills-preflight` | **Full:** 5 skills + 5 hooks + 4 commands. Plan gate, verify gate and auto-resume actually enforce. |
| **Cursor / Codex** | `npx skills add dilipsaroj/skills-preflight` | **Skills only** — guidance the model may follow. No hooks, so no plan gate, no verify gate, no auto-resume, no `/preflight:*` commands. |

If you want the gates, use Claude Code. Elsewhere preflight is advice, not enforcement.

## Commands

| Command | Does |
|---|---|
| `/preflight:size S\|M\|L` | Override the task size |
| `/preflight:status` | Active task, phase, what's next, what's waiting on you |
| `/preflight:health` | Find broken, stale or inconsistent `.planning/` files |
| `/preflight:toggle off\|on` | Disable/enable hooks for this project (`.planning/.lf-off`) |

Disable everywhere: uninstall, or set `PREFLIGHT_DISABLE=1`.

## Files it creates (M/L tasks only)

```
.planning/
├── ACTIVE                 # slug of the current task
├── config.md              # optional overrides (verify commands, commit rules)
└── oauth-login/
    ├── plan.md            # size, status, phase + phased plan with verify steps
    ├── decisions.md       # every decision as a table row ([user] / [agent-default]) + pending questions; loaded in full on resume
    ├── notes.md           # findings, open questions
    ├── discussion.md      # every user input, change or suggestion, and what it changed
    └── progress.md        # session log + VERIFY results with real output
```

`plan.md` header the hooks read:

```
size: L
status: draft | approved | in-progress | waiting-user | done
phase: 2
```

Commit `.planning/` with your code or add it to `.gitignore`. preflight asks once.

## Config (optional)

`.planning/config.md`:

```
verify: npm run typecheck && npm run lint && npm test
commit_per_phase: yes
protect_main: yes
```

Without it, verify commands are detected from `package.json` (`typecheck`, `lint`, `test`, `build`).

## What the hooks will and won't do

- **Plan gate** blocks `Edit`/`Write` only when the active task is **L** and its plan is `draft` or `waiting-user`. Files inside `.planning/` are always allowed. S and M tasks are never blocked.
- **Verify gate** stops the agent from ending its turn only when `plan.md` *claims* something is done (a ticked phase or `status: done`) without a passing verification on record. Asking you a question or stopping mid-phase is always allowed. It blocks at most once per stop to avoid loops.
- Hooks never run your tests themselves and never touch files outside `.planning/`.

## Honest limits

- Triage and "never answer your own question" are model behaviour guided by skills and reminders, not hard guarantees. The `[agent-default]` tag exists so you can see when the agent decided something itself.
- The verify gate checks that verification was **recorded**, not that the output is genuine. The skill forbids writing PASS without running the command; review `progress.md` on important work.
- Claude Code's `/rewind` doesn't track files changed by bash commands. Git commits per phase are the real checkpoint.
- Monorepo per-package state is planned for v0.2.

## Development

```
bash tests/hooks.test.sh            # hook unit tests (uses jq if present)
LF_NO_JQ=1 bash tests/hooks.test.sh # same tests on the no-jq fallback
```

Try it locally without publishing:

```
claude --plugin-dir ./preflight
```

See `tests/MANUAL-CHECKS.md` for the behaviour checks to run in a real Claude Code session before each release.

## Credits

Ideas inspired by [obra/superpowers](https://github.com/obra/superpowers), [planning-with-files](https://github.com/OthmanAdi/planning-with-files), [Karpathy-inspired guidelines](https://github.com/forrestchang/andrej-karpathy-skills) and the GSD workflow. preflight is an independent implementation written from scratch.

## License

MIT © 2026 Dilip Kumar Saroj
