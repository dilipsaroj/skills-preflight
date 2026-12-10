---
name: options
description: Use when a task has a real design choice the user should make (library, data shape, UX behaviour, architecture, scope) or when the request is ambiguous. Presents 2-3 options with trade-offs and a recommendation, asks, and stops. Never answers its own question.
---

# Ask for options, then stop

## Is this a real choice?
Ask the user only when **all** are true:
- there are at least two reasonable answers,
- they lead to noticeably different code, cost, or behaviour,
- the wrong pick would cost more than a few minutes to undo.

Otherwise pick the conventional option, record it as an `[agent-default]` row in `decisions.md` (or mention it in one line for S tasks), and keep going. Asking about trivia is as bad as guessing on big things.

## How to ask
1. One question at a time. Bundle only if the questions are independent and you have at most 3.
2. Give 2–3 options. For each: one-line description, the main upside, the main downside.
3. Put your recommendation first and say why in one sentence.
4. Use the `AskUserQuestion` tool when it is available; otherwise ask in plain text with numbered options.
5. If a plan exists, set `status: waiting-user` in `plan.md`.
6. **Stop.** End your turn. Do not write code, do not continue the plan, do not "assume option 1 for now".

## The rule that matters most
**Never answer your own question.** Do not write "I'll go with A since it's recommended" in the same turn you asked. Do not treat silence, a vague reply, or an unrelated message as a choice. If the reply doesn't pick an option, ask once more, briefly.

## Logging
When you ask, add the question as a Pending row in `decisions.md`. When the user answers, move it to Decided as a `[user]` row:
`| D<n> | <date> | <area> | <decision> | [user] | chose <option> over <others> | Was P<n> |`
Use `[user]` only for what the user actually said. If you had to fill a gap yourself, it is `[agent-default]`, even if you think they would agree.
