#!/usr/bin/env bash
# Unit tests for preflight hooks. No Claude Code needed.
# Usage: bash tests/hooks.test.sh          (uses jq if installed)
#        LF_NO_JQ=1 bash tests/hooks.test.sh  (forces the no-jq fallback)
set -u
HOOKS="$(cd "$(dirname "$0")/../hooks" && pwd)"
PASS=0; FAIL=0

ok()   { PASS=$((PASS+1)); echo "  ok   $1"; }
bad()  { FAIL=$((FAIL+1)); echo "  FAIL $1"; [ -n "${2:-}" ] && echo "       $2"; }

# run_hook <script> <json>  -> sets RC, OUT, ERR
run_hook() {
  local o e
  o="$(mktemp)"; e="$(mktemp)"
  printf '%s' "$2" | CLAUDE_PROJECT_DIR="$PROJ" bash "$HOOKS/$1" >"$o" 2>"$e"
  RC=$?; OUT="$(cat "$o")"; ERR="$(cat "$e")"; rm -f "$o" "$e"
}

expect_rc() { if [ "$RC" -eq "$2" ]; then ok "$1"; else bad "$1" "expected exit $2, got $RC. stderr: $ERR"; fi; }
expect_out() { if printf '%s' "$OUT$ERR" | grep -q -- "$2"; then ok "$1"; else bad "$1" "missing '$2' in output"; fi; }
expect_no_out() { if printf '%s' "$OUT$ERR" | grep -q -- "$2"; then bad "$1" "unexpected '$2' in output"; else ok "$1"; fi; }

# make_task <size> <status> <phase> <plan-phase-lines...>
make_task() {
  rm -rf "$PROJ/.planning"; mkdir -p "$PROJ/.planning/demo"
  echo "demo" > "$PROJ/.planning/ACTIVE"
  {
    echo "# Plan: Demo"; echo
    echo "size: $1"; echo "status: $2"; echo "phase: $3"; echo
    echo "<!-- comment that should be stripped -->"
    echo "## Phases"
    shift 3; for l in "$@"; do echo "$l"; done
  } > "$PROJ/.planning/demo/plan.md"
  printf '# Notes\n- 2026-12-01 [user] approved plan\n' > "$PROJ/.planning/demo/notes.md"
  printf '# Progress\n' > "$PROJ/.planning/demo/progress.md"
}

PROJ="$(mktemp -d)"
EDIT_SRC='{"tool_name":"Edit","tool_input":{"file_path":"'"$PROJ"'/src/App.tsx","old_string":"a","new_string":"b"}}'
EDIT_PLAN='{"tool_name":"Write","tool_input":{"file_path":"'"$PROJ"'/.planning/demo/plan.md","content":"x"}}'
STOP='{"session_id":"t","stop_hook_active":false}'
STOP_AGAIN='{"session_id":"t","stop_hook_active":true}'

echo "preflight hook tests (jq: $([ "${LF_NO_JQ:-}" = 1 ] && echo off || echo on))"

echo "• no active task"
rm -rf "$PROJ/.planning"
run_hook plan-gate.sh "$EDIT_SRC";      expect_rc "edit allowed with no task" 0
run_hook stop-gate.sh "$STOP";          expect_rc "stop allowed with no task" 0
run_hook prompt-submit.sh '{"prompt":"fix typo"}'; expect_out "prompt reminder asks for size" "Size: S|M|L"
expect_out "prompt reminder skips pure questions" "Skip this for questions"
run_hook session-start.sh '{"source":"startup"}';  expect_no_out "no .planning: session start silent" "preflight"
mkdir -p "$PROJ/.planning"
run_hook session-start.sh '{"source":"startup"}';  expect_out "session start bootstrap" "This project uses preflight"
run_hook session-start.sh '{"source":"startup"}';  expect_no_out "no ACTIVE TASK block" "ACTIVE TASK"

echo "• plan gate"
make_task L draft 1 "- [ ] Phase 1: Toggle"
run_hook plan-gate.sh "$EDIT_SRC";      expect_rc "L + draft blocks code edit" 2
expect_out "block reason mentions approval" "not approved"
run_hook plan-gate.sh "$EDIT_PLAN";     expect_rc "L + draft allows .planning edit" 0
make_task L waiting-user 1 "- [ ] Phase 1: Toggle"
run_hook plan-gate.sh "$EDIT_SRC";      expect_rc "L + waiting-user blocks code edit" 2
make_task L in-progress 1 "- [ ] Phase 1: Toggle"
run_hook plan-gate.sh "$EDIT_SRC";      expect_rc "L + in-progress allows edit" 0
make_task L approved 1 "- [ ] Phase 1: Toggle"
run_hook plan-gate.sh "$EDIT_SRC";      expect_rc "L + approved allows edit" 0
make_task M draft 1 "- [ ] Phase 1: Toggle"
run_hook plan-gate.sh "$EDIT_SRC";      expect_rc "M + draft never blocks" 0
make_task S draft 1 "- [ ] Phase 1: Toggle"
run_hook plan-gate.sh "$EDIT_SRC";      expect_rc "S + draft never blocks" 0
make_task l DRAFT 1 "- [ ] Phase 1: Toggle"
run_hook plan-gate.sh "$EDIT_SRC";      expect_rc "lowercase/uppercase header values still parsed" 2

echo "• stop gate"
make_task L in-progress 1 "- [ ] Phase 1: A" "- [ ] Phase 2: B"
run_hook stop-gate.sh "$STOP";          expect_rc "mid-phase, nothing ticked: stop allowed" 0
make_task L in-progress 2 "- [x] Phase 1: A" "- [ ] Phase 2: B"
run_hook stop-gate.sh "$STOP";          expect_rc "ticked phase without VERIFY blocks" 2
expect_out "reason names the phase" "Phase 1 is ticked"
printf 'VERIFY phase 1: PASS\n$ npm test\n3 passed\n' >> "$PROJ/.planning/demo/progress.md"
run_hook stop-gate.sh "$STOP";          expect_rc "ticked phase with PASS allows stop" 0
printf 'VERIFY phase 1: FAIL\n$ npm test\n1 failed\n' >> "$PROJ/.planning/demo/progress.md"
run_hook stop-gate.sh "$STOP";          expect_rc "latest result FAIL blocks again" 2
run_hook stop-gate.sh "$STOP_AGAIN";    expect_rc "stop_hook_active prevents infinite loop" 0
make_task L done 2 "- [x] Phase 1: A" "- [ ] Phase 2: B"
printf 'VERIFY phase 1: PASS\n' >> "$PROJ/.planning/demo/progress.md"
run_hook stop-gate.sh "$STOP";          expect_rc "done with unticked phase blocks" 2
expect_out "reason names unticked phase" "Phase 2 is not ticked"
make_task L done 2 "- [x] Phase 1: A" "- [x] Phase 2: B"
printf 'VERIFY phase 1: PASS\nVERIFY phase 2: PASS\n' >> "$PROJ/.planning/demo/progress.md"
run_hook stop-gate.sh "$STOP";          expect_rc "fully verified done allows stop" 0
make_task L in-progress 1 "- [X] Phase 10: A"
printf 'VERIFY phase 1: PASS\n' >> "$PROJ/.planning/demo/progress.md"
run_hook stop-gate.sh "$STOP";          expect_rc "phase 10 not satisfied by phase 1 PASS" 2

echo "• resume + compaction"
make_task L in-progress 2 "- [x] Phase 1: A" "- [ ] Phase 2: B"
printf 'VERIFY phase 1: PASS\nnext: wire toggle into header\n' >> "$PROJ/.planning/demo/progress.md"
run_hook session-start.sh '{"source":"clear"}'
expect_out "resume shows active task" "ACTIVE TASK: demo"
expect_out "resume includes plan" "Phase 2: B"
expect_out "resume includes progress tail" "wire toggle into header"
expect_no_out "html comments stripped" "comment that should be stripped"
expect_no_out "resume without discussion.md is fine" "discussion.md"
printf '# Discussion\n## 2026-12-02 10:00\nUser: "drop vercel"\n' > "$PROJ/.planning/demo/discussion.md"
run_hook session-start.sh '{"source":"clear"}'
expect_out "resume includes discussion tail" "drop vercel"
expect_out "resume without decisions.md asks to create it" "no decisions.md"
{ printf '# Decisions\n<!-- decisions comment -->\n| # | Decision |\n|---|---|\n'
  for i in $(seq 1 40); do printf '| D%s | decision-row-%s |\n' "$i" "$i"; done; } > "$PROJ/.planning/demo/decisions.md"
run_hook session-start.sh '{"source":"clear"}'
expect_out "resume includes first decision of 40" "decision-row-1 "
expect_out "resume includes last decision of 40" "decision-row-40 "
expect_no_out "decisions comments stripped" "decisions comment"
expect_no_out "decisions.md present: no create hint" "no decisions.md"
printf '| D41 | keep <!-- why --> inline-row |\n<!-- a\n  b -->tail-after-comment\n' >> "$PROJ/.planning/demo/decisions.md"
run_hook session-start.sh '{"source":"clear"}'
expect_out "row with inline comment kept" "| D41 | keep  inline-row |"
expect_no_out "inline comment text stripped" "why -->"
expect_out "text after multi-line comment kept" "tail-after-comment"
run_hook prompt-submit.sh '{"prompt":"continue"}'
expect_out "prompt shows phase x of y" "phase 2 of 2"
expect_out "prompt asks to log input + show changes" "discussion.md"
expect_out "prompt asks to record decisions in decisions.md" "decisions.md"
run_hook pre-compact.sh '{"trigger":"auto"}'
if grep -q "context compacted (auto) — resume at phase 2" "$PROJ/.planning/demo/progress.md"; then ok "pre-compact writes marker"; else bad "pre-compact writes marker"; fi
make_task L draft 1 "- [ ] Phase 1: A"
run_hook prompt-submit.sh '{"prompt":"yes"}'; expect_out "draft reminder about approval" "waiting for approval"
make_task L waiting-user 1 "- [ ] Phase 1: A"
run_hook prompt-submit.sh '{"prompt":"option 2"}'
expect_out "answer is logged as [user] row in decisions.md" "\[user\] row in decisions.md"
expect_no_out "answer no longer logged in notes.md" "\[user\] in notes.md"

echo "• safety + off switch"
make_task L draft 1 "- [ ] Phase 1: A"
echo "../../etc" > "$PROJ/.planning/ACTIVE"
run_hook plan-gate.sh "$EDIT_SRC";      expect_rc "path-like ACTIVE slug ignored" 0
make_task L draft 1 "- [ ] Phase 1: A"
touch "$PROJ/.planning/.lf-off"
run_hook plan-gate.sh "$EDIT_SRC";      expect_rc ".lf-off disables gate" 0
run_hook session-start.sh '{}';         expect_no_out ".lf-off silences session start" "preflight"
rm -f "$PROJ/.planning/.lf-off"
printf '%s' "$EDIT_SRC" | PREFLIGHT_DISABLE=1 CLAUDE_PROJECT_DIR="$PROJ" bash "$HOOKS/plan-gate.sh" >/dev/null 2>&1
RC=$?; expect_rc "PREFLIGHT_DISABLE=1 disables gate" 0
printf '' | CLAUDE_PROJECT_DIR="$PROJ" bash "$HOOKS/stop-gate.sh" >/dev/null 2>&1
RC=$?; [ $RC -eq 0 ] || [ $RC -eq 2 ] && ok "empty stdin does not crash (rc $RC)" || bad "empty stdin crashed (rc $RC)"

echo "• project below the session root (Claude started in a parent folder)"
ROOT="$PROJ"; PROJ="$ROOT/app"
rm -rf "$ROOT/.planning"
make_task L draft 1 "- [ ] Phase 1: A"
run_from_root() {
  local o e
  o="$(mktemp)"; e="$(mktemp)"
  printf '%s' "$2" | CLAUDE_PROJECT_DIR="$ROOT" bash "$HOOKS/$1" >"$o" 2>"$e"
  RC=$?; OUT="$(cat "$o")"; ERR="$(cat "$e")"; rm -f "$o" "$e"
}
run_from_root plan-gate.sh '{"tool_input":{"file_path":"'"$PROJ"'/src/new/App.tsx"}}'
expect_rc "edit inside nested project is gated" 2
run_from_root plan-gate.sh '{"tool_input":{"file_path":"'"$ROOT"'/other/x.ts"}}'
expect_rc "edit outside nested project not gated" 0
run_from_root plan-gate.sh '{"tool_input":{"file_path":"'"$PROJ"'/.planning/demo/plan.md"}}'
expect_rc "nested .planning edit allowed" 0
run_from_root prompt-submit.sh '{"prompt":"go","cwd":"'"$PROJ"'/src"}'
expect_out "prompt finds task from cwd below session root" "Active task 'demo'"
run_from_root prompt-submit.sh '{"prompt":"go","cwd":"'"$ROOT"'"}'
expect_out "cwd at session root finds task below" "Active task 'demo'"
run_from_root session-start.sh '{"source":"startup","cwd":"'"$ROOT"'"}'
expect_out "session start at root finds task below" "ACTIVE TASK: demo"
PROJ="$ROOT/a/b/c"; make_task L draft 1 "- [ ] Phase 1: A"; rm -rf "$ROOT/app"
run_from_root prompt-submit.sh '{"prompt":"go","cwd":"'"$ROOT"'"}'
expect_out "task 3 levels down found" "Active task 'demo'"
rm -rf "$ROOT/a"; PROJ="$ROOT/a/b/c/d"; make_task L draft 1 "- [ ] Phase 1: A"
run_from_root prompt-submit.sh '{"prompt":"go","cwd":"'"$ROOT"'"}'
expect_out "task 4 levels down ignored" "Size: S|M|L"
rm -rf "$ROOT/a"
PROJ="$ROOT/one"; make_task L draft 1 "- [ ] Phase 1: A"
PROJ="$ROOT/two"; make_task L draft 1 "- [ ] Phase 1: A"
run_from_root prompt-submit.sh '{"prompt":"go","cwd":"'"$ROOT"'"}'
expect_no_out "two tasks below: none picked" "Active task"
expect_out "two tasks below: both named" "one/.planning"
run_from_root plan-gate.sh '{"tool_input":{"file_path":"'"$ROOT"'/other/x.ts"},"cwd":"'"$ROOT"'"}'
expect_rc "downward search never gates edits outside project" 0
rm -rf "$ROOT/one" "$ROOT/two"
PROJ="$ROOT"

rm -rf "$PROJ"
echo
echo "passed: $PASS  failed: $FAIL"
[ "$FAIL" -eq 0 ]
