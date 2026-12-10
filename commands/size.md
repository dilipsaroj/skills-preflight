---
description: Override preflight's task size (S, M or L) for the current task
argument-hint: S | M | L
---

The user is overriding the task size to: **$ARGUMENTS**

- If `$ARGUMENTS` is not S, M or L, ask which one they meant and stop.
- If a task is active (`.planning/ACTIVE` names a folder with a `plan.md`), change its `size:` line to the new value and add a `[user]` row `Size | size set to $ARGUMENTS` in its `decisions.md` (old size in History).
- If the new size is **L** and no plan exists yet, follow the `notes` and `plan` skills now: create the files, write the plan, ask for approval, and stop.
- If the new size is **S**, drop the ceremony: no new planning files, just do the task and run the quickest relevant check.

Confirm the change in one line.
