---
description: Check .planning/ for broken, stale or inconsistent preflight files
---

Check the `.planning/` folder and report problems. Do not fix anything unless the user asks.

Check:
1. `.planning/ACTIVE` points to a folder that exists and contains `plan.md`, `decisions.md`, `notes.md`, `progress.md`, `discussion.md` (missing `discussion.md` or `decisions.md` on an older task is a warning, not an error).
2. `plan.md` has valid header lines: `size:` (S/M/L), `status:` (draft/approved/in-progress/waiting-user/done), `phase:` (a number within the phase count).
3. Every ticked phase `- [x] Phase N` has a matching `VERIFY phase N: PASS` line in `progress.md`.
4. `status: done` only if every phase is ticked.
5. Every Decided row in `decisions.md` has exactly one `[user]` or `[agent-default]` tag, and row ids are unique. `notes.md` still holding a Decisions section is a warning: move it into `decisions.md`.
6. Stale task: `status` is not `done` and `progress.md` was last changed more than 7 days ago (use `git log -1 --format=%cr -- <file>` or the file's modified time).
7. Task folders other than the active one whose `status` is not `done` (forgotten tasks).

Reply with a short list: `OK` lines collapsed into one, then each problem as `PROBLEM: <file> — <what> — suggested fix`.
