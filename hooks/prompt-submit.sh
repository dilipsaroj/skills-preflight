#!/usr/bin/env bash
# UserPromptSubmit: one short reminder per prompt (kept tiny to save tokens).
# Stdout becomes context for Claude.
. "$(dirname "$0")/lib.sh"
lf_disabled && exit 0

if lf_active; then
  size="$(lf_field size)"; status="$(lf_field status)"; phase="$(lf_field phase)"
  total="$(lf_phases_all | wc -l | tr -d ' ')"
  echo "[preflight] Active task '$LF_SLUG' (size ${size:-?}, status ${status:-?}, phase ${phase:-?} of ${total:-?}). Continue it unless this message clearly starts something new."
  echo "[preflight] If this message adds input, a change or a suggestion: log it in discussion.md, record any decision in decisions.md, update plan.md/notes.md to match, and end your reply with a 'preflight updates' list of what changed."
  case "$status" in
    draft)
      echo "[preflight] The plan is waiting for approval. Approval counts only if this message actually approves it; then set status: in-progress." ;;
    waiting-user)
      echo "[preflight] You asked the user a question. Treat this message as the answer only if it actually answers it; log it as a [user] row in decisions.md." ;;
  esac
else
  echo "[preflight] If this asks for a code change: state 'Size: S|M|L — reason' first and follow that size's process (triage skill). Skip this for questions that change nothing."
  [ -n "$LF_MANY" ] && printf '[preflight] Several tasks found below this folder; start Claude in one of their projects:\n%s\n' "$LF_MANY"
fi
exit 0
