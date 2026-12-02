---
name: triage
description: Use at the start of every coding or change request, before reading files or editing anything. Classifies the task as S, M or L and decides how much process it gets. Skip only for pure questions that change nothing.
---

# Triage: size the task before touching anything

Pick the size from what the user asked, not from how interesting it is. When unsure between two sizes, pick the **smaller** one; you can upgrade later, and over-processing a small task is the failure users hate most.

| Size | Looks like | Process |
|---|---|---|
| **S** | One file or a few lines; obvious fix; typo, rename, small style tweak, adding a log | Just do it. Run the quick check (typecheck or the relevant test) if one exists. No `.planning/` files. No questions unless the request is actually ambiguous. |
| **M** | A few files; clear goal; small feature or bugfix with a known cause | Short plan (3–6 lines) in your reply, plus what you assume and what you're skipping. Ask with the `options` skill only if there is a real fork. Build, run `verify`, commit. Create `.planning/` files only if the work will span sessions. |
| **L** | New feature, many files, unclear requirements, architecture or data-model change, anything you can't finish in one sitting | Full flow: `notes` skill to create `.planning/<slug>/`, `plan` skill to write the plan and get approval, `options` for real choices, build phase by phase, `verify` each phase, commit each phase. |

## Upgrade rule
If an S or M task turns out bigger (you hit an unknown, touch more files than expected, or find a design choice), stop, say so in one line, and switch to the bigger process. Never downgrade an L task to skip approval.

## Say the size
Start your reply with one short line: `Size: M — <reason in a few words>`. The user can override with `/preflight:size <S|M|L>`.

## Already active task
If a task is active in `.planning/ACTIVE`, the new message is probably about it. Continue that task at its current phase instead of re-triaging, unless the user clearly started something new.
