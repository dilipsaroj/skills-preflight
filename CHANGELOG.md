# Changelog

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
