# Changelog

## 0.1.3 — 2026-12-10
- New `decisions.md` per task: one table row per decision (`[user]` / `[agent-default]`, why, history) plus a Pending table for open questions. A changed decision edits its row instead of adding a new line.
- Fix: decisions were lost on resume. They lived in append-only `notes.md`, and session start only loads its last 25 lines, so early decisions dropped out of context. Session start now loads `decisions.md` in full, and tells the agent to create it when an older task has none.
- `notes.md` keeps findings and open questions only. `options`, `plan`, `/preflight:size`, `/preflight:status` and `/preflight:health` read and write `decisions.md`.
- Prompt reminder: answers are logged as a `[user]` row in `decisions.md`.
- Fix: a line with an inline `<!-- ... -->` comment was dropped whole when state was loaded on resume (any planning file). Only the comment text is stripped now, and text after a closing `-->` is kept.

## 0.1.2 — 2026-12-02
- New `discussion.md` per task: every user input, change, suggestion, answer and approval, quoted, with what it changed. Loaded on resume, shown in `/preflight:status`.
- Everything is shown in chat: the full plan before approval (phases with files, verify, done-when; every `[agent-default]` decision; findings), and a `preflight updates` list at the end of every reply that wrote to `.planning/`.
- User input updates `plan.md` and `notes.md` right away.
- Fix: session-start and prompt hooks still missed the task when Claude Code was started in a parent folder (e.g. `~`), because they only walked up. With no file being edited, they now also look up to 3 folders below the root; one task is used, several are listed. Prunes hidden folders, `node_modules` and `Library` (about 0.1s in a home folder). The plan gate still only walks up from the edited file.
- Fix: session-start no longer says "This project uses preflight" in folders without `.planning/`.
- Per-prompt size reminder now says to skip it for questions that change nothing.

## 0.1.1 — 2026-12-02
- Fix: hooks found no task when Claude Code was started in a parent folder of the project, so the plan gate and stop gate silently did nothing. Hooks now walk up from the edited file (or the hook cwd) to the nearest `.planning/ACTIVE`.
- `notes` skill: create `.planning/` at the project root.
- Tests for a project nested below the session root.

## 0.1.0 — 2026-12-01
First release.
- Skills: `triage`, `plan`, `options`, `verify`, `notes`
- Hooks: session resume (startup/resume/clear/compact), per-prompt reminder, pre-compact marker, plan gate for L tasks, verify gate on stop
- Commands: `size`, `status`, `health`, `toggle`
- Templates for `plan.md`, `notes.md`, `progress.md`, `config.md`
- Hook unit tests (with and without jq) and a manual behaviour checklist
