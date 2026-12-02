---
name: notes
description: Use when starting an L task (or an M task that will span sessions), when resuming after /clear or compaction, and whenever a decision or finding is made. Keeps plan, notes and progress on disk in .planning/<slug>/ so context can be cleared without losing work.
---

# Keep notes on disk

The conversation is temporary. `.planning/` is the memory. Anything you would need after `/clear` must be in a file.

## Start a task
1. Pick a short slug from the task: `dark-mode-toggle`, `oauth-login`.
2. Create `.planning/<slug>/` at the project root (the folder holding package.json or .git), not in a parent folder. Add four files. Write `plan.md` using the skeleton in the `plan` skill (it carries the `size:`/`status:`/`phase:` header the hooks read). Write `notes.md`, `discussion.md` and `progress.md` exactly as below:

   `notes.md`:
   ```
   # Notes: <task title>
   <!-- Append-only, newest at the bottom. Every Decisions line carries exactly one
        source tag: [user] = the user chose it in their own words here;
        [agent-default] = the agent picked it without asking. Never write [user]
        for something the user did not actually say. -->

   ## Decisions
   - <YYYY-MM-DD> [agent-default] <decision> — why: <reason>

   ## Findings
   - <what was learned about the codebase, an API, a constraint>

   ## Open questions
   - <question still waiting for the user>
   ```

   `discussion.md`:
   ```
   # Discussion: <task title>
   <!-- Append-only, newest at the bottom. One entry per user message that gives
        input, asks for a change, makes a suggestion, answers a question or approves.
        Quote the user's own words (trim, never reword). "Changed" names every file
        edit that message caused, or "nothing" with the reason. -->

   ## <YYYY-MM-DD HH:MM>
   User: "<their words>"
   Kind: input | change | suggestion | answer | approval
   Changed: <plan.md: what | notes.md: what | nothing — why>
   ```

   `progress.md`:
   ```
   # Progress: <task title>
   <!-- Append-only session log. The verify gate reads lines starting with "VERIFY phase".
        Record each run as "VERIFY phase N: PASS|FAIL" with real output pasted under it.
        Never write PASS without having run the command. -->

   ## <YYYY-MM-DD HH:MM> session start
   - <what was done>
   ```
3. Write the slug (only the slug) to `.planning/ACTIVE`. Hooks use this file to find the current task.
4. Ask the user once whether `.planning/` should be committed or added to `.gitignore`, unless `.gitignore` already decides it.

## While working
| Write to | When |
|---|---|
| `notes.md` → Decisions | any decision, tagged `[user]` or `[agent-default]` |
| `notes.md` → Findings | something learned that you'd otherwise re-discover (a quirk, a constraint, where a thing lives) |
| `discussion.md` | every user message with input, a change, a suggestion, an answer or an approval |
| `progress.md` | after each meaningful step, and every verification run |
| `plan.md` | phase ticks, `status:`, `phase:` changes, and any change the user asks for |

Rule of thumb: after every 3 tool calls of reading or searching, write down what you learned. Keep entries short: one line each.

## User input updates the files
When the user gives input, changes something or suggests something:
1. Log it in `discussion.md` (their words, quoted).
2. Update `plan.md` right away so it matches: goal, assumptions (`confirmed by user? yes`), out of scope, phases. A suggestion you think is a bad idea is still logged; say why in chat and ask instead of silently ignoring it.
3. Log any decision it settles in `notes.md` as `[user]`, and remove questions it answered from Open questions.
4. Write `Changed:` in the discussion entry so the file shows cause and effect.

## Show everything in chat
The files are the record; the chat must show the same thing as it happens. Nothing gets written to `.planning/` that the user doesn't see.
- End every reply that wrote to `.planning/` with a block listing each change, one line each:
  ```
  preflight updates
  - discussion: logged your answer on git flow
  - plan: Phase 6 — dropped Vercel deploy (you: "no need to host")
  - decision [agent-default]: Playwright over Cypress — lighter, one tool
  - finding: brief says 15 days in header, 7 in Part B
  - open question: deadline?
  ```
- `[agent-default]` decisions are shown the moment they are made, with the reason, so the user can overrule them.
- Findings are shown as they are logged, not left for the user to discover in the file.

## Clear context on purpose
When the conversation gets long, or between phases on an L task:
1. Make sure `progress.md` says exactly where you are and what is next.
2. Suggest `/clear` to the user. preflight reloads the plan and recent progress at session start, so nothing is lost.
For big research or exploration, use a subagent and write its conclusion to `notes.md` instead of pulling everything into the main conversation.

## Resume
If the session starts with preflight context (an active task), read it, state in one line which phase you are on and what's next, then continue. Don't redo finished phases. If the task folder has no `discussion.md` (older task), create it from the template and start logging from now.

## Finish
When `status: done`, empty `.planning/ACTIVE` (or delete it). Keep the task folder as a record.
