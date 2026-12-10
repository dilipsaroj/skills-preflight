#!/usr/bin/env bash
# SessionStart (startup | resume | clear | compact)
# Injects the preflight method, and the active task's state if there is one,
# so /clear and compaction lose nothing. Stdout becomes context for Claude.
. "$(dirname "$0")/lib.sh"
lf_disabled && exit 0
[ -d "$LF_PLANNING" ] || [ -n "$LF_MANY" ] || exit 0

cat <<'EOF'
[preflight] This project uses preflight. For any request that changes code: size it S/M/L first (triage skill). S: just do it and run the quick check. M: short plan, ask only on real choices, verify, commit. L: notes + plan skills, get approval before code, verify and commit each phase. Never answer your own questions. Never claim done without running checks.
EOF
[ -n "$LF_MANY" ] && printf '[preflight] Several tasks found below this folder; start Claude in one of their projects:\n%s\n' "$LF_MANY"

if lf_active; then
  echo
  echo "[preflight] ACTIVE TASK: $LF_SLUG — resume it. State below is from disk and is the source of truth."
  echo
  echo "=== $LF_SLUG/plan.md ==="
  lf_strip_comments "$LF_PLAN"
  echo
  if [ -f "$LF_DECISIONS" ]; then
    # In full: decisions at the top of a log are the ones a tail would drop.
    echo "=== $LF_SLUG/decisions.md ==="
    lf_strip_comments "$LF_DECISIONS"
  else
    echo "[preflight] This task has no decisions.md. Create it now (notes skill) and move any Decisions lines from notes.md into it."
  fi
  if [ -f "$LF_NOTES" ]; then
    echo
    echo "=== $LF_SLUG/notes.md (last 25 lines) ==="
    lf_strip_comments "$LF_NOTES" | tail -n 25
  fi
  if [ -f "$LF_DIR/discussion.md" ]; then
    echo
    echo "=== $LF_SLUG/discussion.md (last 20 lines) ==="
    lf_strip_comments "$LF_DIR/discussion.md" | tail -n 20
  fi
  if [ -f "$LF_PROGRESS" ]; then
    echo
    echo "=== $LF_SLUG/progress.md (last 30 lines) ==="
    lf_strip_comments "$LF_PROGRESS" | tail -n 30
  fi
  echo
  echo "[preflight] Before doing anything else, state in one line which phase you are on and what is next."
fi
exit 0
