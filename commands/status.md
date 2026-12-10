---
description: Show the active preflight task, its phase, and what's next
---

Read `.planning/ACTIVE`. If it is missing or empty, say "No active preflight task." and stop.

Otherwise read that task's `plan.md`, the last 30 lines of `progress.md`, and `decisions.md` (Decided and Pending), the Open questions section of `notes.md`, and the last 5 entries of `discussion.md`. Reply in this shape and nothing more:

```
Task:    <title> (<slug>)   size <S|M|L>   status <status>
Phase:   <N> of <total> — <phase title>
Done:    <ticked phases, one line each, with their VERIFY result>
Next:    <the next concrete step>
Waiting: <Pending rows in decisions.md and open questions for the user, or "nothing">
Decided: <count of rows, and how many are [agent-default] the user can still overrule>
Latest:  <the user's last 3 inputs from discussion.md and what each changed>
```
