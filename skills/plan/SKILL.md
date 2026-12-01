---
name: plan
description: Use for L-sized tasks (and M tasks that span sessions) before writing any code. Writes .planning/<slug>/plan.md with phases and a verify step per phase, then gets the user's approval. Code edits are blocked by a hook until the plan is approved.
---

# Plan first

## 1. Look before planning
Read only what you need: the files the task touches, `package.json` scripts, existing patterns for the same kind of thing (components, state, API calls, tests). Write anything surprising to `notes.md` under Findings.

## 2. Write the plan
Write `.planning/<slug>/plan.md` from this skeleton. Keep the header lines exactly as shown (`size:`, `status:`, `phase:` as plain `key: value`); the hooks read them.

```
# Plan: <task title>

size: L
status: draft
phase: 1
<!-- status: draft -> waiting for approval (L code edits blocked) | approved | in-progress |
     waiting-user -> stopped to ask | done -> every phase verified. phase: current phase number. -->

## Goal
<one or two sentences: what will be true when this is finished>

## Assumptions
- <assumption> — confirmed by user? yes/no

## Out of scope
- <what this task will NOT do>

## Phases
- [ ] Phase 1: <title>
  - Files: <paths expected to change>
  - Verify: `<command(s) that prove this phase works>`
  - Done when: <observable result>
- [ ] Phase 2: <title>
  - Files:
  - Verify: ``
  - Done when:
```

Rules for phases:
- 2–6 phases. Each phase leaves the code working and is small enough to review as one commit.
- Every phase has a **Verify** line with real commands (from `package.json` or `.planning/config.md`) and a **Done when** line someone could check by looking.
- Name the files each phase touches. If you can't, you haven't looked enough.
- No "investigate", "figure out" or "TBD" phases. Investigation happens now, before the plan.

## 3. Ask for approval and stop
Show the user the goal, the phases (one line each) and any assumption that is not confirmed. Ask: approve, or change something? Then **stop and wait**. Do not start Phase 1 in the same turn.

If there is a real design choice inside the plan, use the `options` skill first; a plan built on a guessed decision is not ready for approval.

## 4. On approval
Only when the user says yes in their own words:
- set `status: in-progress` and `phase: 1`
- log `- <date> [user] approved plan` in `notes.md`
- start Phase 1

If the user asks for changes, edit the plan, keep `status: draft`, and ask again.

## Changing the plan later
If reality differs from the plan mid-build, stop, update `plan.md`, set `status: waiting-user`, explain the change in two or three lines, and ask before continuing. Small wording fixes don't need approval; new phases, dropped phases and changed approaches do.
