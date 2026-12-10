#!/usr/bin/env bash
# preflight shared helpers. Sourced by every hook script.
# Pure bash + coreutils. Uses jq when present, falls back to sed otherwise.

# Read the hook's JSON input exactly once.
LF_INPUT="$(cat 2>/dev/null || true)"

# lf_json <jq-path> <fallback-key>
#   lf_json '.cwd' cwd
#   lf_json '.tool_input.file_path' file_path
lf_json() {
  local path="$1" key="$2" out=""
  if [ "${LF_NO_JQ:-}" != "1" ] && command -v jq >/dev/null 2>&1; then
    out="$(printf '%s' "$LF_INPUT" | jq -r "$path // empty" 2>/dev/null)"
  else
    out="$(printf '%s' "$LF_INPUT" \
      | tr '\n' ' ' \
      | sed -n "s/.*\"$key\"[[:space:]]*:[[:space:]]*\"\{0,1\}\([^\",}]*\)\"\{0,1\}.*/\1/p" \
      | head -n 1)"
  fi
  printf '%s' "$out"
}

# Project root: Claude Code sets CLAUDE_PROJECT_DIR for hooks; fall back to cwd from input, then PWD.
LF_ROOT="${CLAUDE_PROJECT_DIR:-}"
[ -z "$LF_ROOT" ] && LF_ROOT="$(lf_json '.cwd' cwd)"
[ -z "$LF_ROOT" ] && LF_ROOT="$PWD"
LF_PLANNING="$LF_ROOT/.planning"

# Claude may be started in a parent folder of the project. Walk up from the edited
# file (or the hook's cwd) to the nearest .planning/ACTIVE; keep LF_ROOT if none.
lf_start="$(lf_json '.tool_input.file_path // .tool_input.notebook_path' file_path)"
case "$lf_start" in
  /*) lf_start="$(dirname "$lf_start")" ;;
  *)  lf_start="$(lf_json '.cwd' cwd)" ;;
esac
LF_FOUND=""
while [ -n "$lf_start" ] && [ "$lf_start" != "/" ]; do
  if [ -f "$lf_start/.planning/ACTIVE" ]; then LF_PLANNING="$lf_start/.planning"; LF_FOUND=1; break; fi
  lf_start="$(dirname "$lf_start")"
done

# No file being edited and nothing above: look up to 3 folders below the root
# (e.g. Claude started in ~ for ~/Desktop/Projects/app). Use it only if exactly
# one task is found; LF_MANY lists them otherwise. Never for edits, so the plan
# gate only guards files inside the project.
LF_MANY=""
if [ -z "$LF_FOUND" ] && [ ! -f "$LF_PLANNING/ACTIVE" ] \
   && [ -z "$(lf_json '.tool_input.file_path // .tool_input.notebook_path' file_path)" ]; then
  # Match .planning dirs (not files inside them) so find never descends to depth 5.
  # -mindepth 1, not 2: prune only fires from mindepth on, else ~/Library is walked.
  lf_below="$(find "$LF_ROOT" -mindepth 1 -maxdepth 4 \
      \( -name node_modules -o -name Library \) -prune \
      -o -name .planning -type d -print -prune \
      -o -name '.*' -prune 2>/dev/null \
    | while read -r d; do [ -f "$d/ACTIVE" ] && printf '%s\n' "$d"; done)"
  case "$(printf '%s' "$lf_below" | grep -c .)" in
    0) ;;
    1) LF_PLANNING="$lf_below" ;;
    *) LF_MANY="$lf_below" ;;
  esac
fi

lf_disabled() {
  [ "${PREFLIGHT_DISABLE:-}" = "1" ] && return 0
  [ -f "$LF_PLANNING/.lf-off" ] && return 0
  return 1
}

# Sets LF_SLUG, LF_DIR, LF_PLAN, LF_NOTES, LF_DECISIONS, LF_PROGRESS. Returns 1 if no usable active task.
lf_active() {
  LF_SLUG="" ; LF_DIR=""
  [ -f "$LF_PLANNING/ACTIVE" ] || return 1
  LF_SLUG="$(tr -d '[:space:]' < "$LF_PLANNING/ACTIVE")"
  [ -n "$LF_SLUG" ] || return 1
  case "$LF_SLUG" in */*|*..*) return 1 ;; esac   # slug must be a plain folder name
  LF_DIR="$LF_PLANNING/$LF_SLUG"
  LF_PLAN="$LF_DIR/plan.md"
  LF_NOTES="$LF_DIR/notes.md"
  LF_DECISIONS="$LF_DIR/decisions.md"
  LF_PROGRESS="$LF_DIR/progress.md"
  [ -f "$LF_PLAN" ] || return 1
  return 0
}

# lf_field <key>  -> value of "key: value" header line in plan.md, lowercased, trimmed
lf_field() {
  grep -m 1 -E "^$1:[[:space:]]*" "$LF_PLAN" 2>/dev/null \
    | sed -E "s/^$1:[[:space:]]*//" \
    | tr -d '[:space:]' \
    | tr '[:upper:]' '[:lower:]'
}

# Phase numbers that exist / are ticked, one per line.
lf_phases_all()    { grep -E '^[[:space:]]*- \[[ xX]\] Phase [0-9]+' "$LF_PLAN" 2>/dev/null | sed -E 's/.*Phase ([0-9]+).*/\1/'; }
lf_phases_ticked() { grep -E '^[[:space:]]*- \[[xX]\] Phase [0-9]+'  "$LF_PLAN" 2>/dev/null | sed -E 's/.*Phase ([0-9]+).*/\1/'; }

# lf_phase_passed <N> -> 0 if the LAST "VERIFY phase N:" line in progress.md says PASS
lf_phase_passed() {
  local last
  last="$(grep -E "^VERIFY phase $1:" "$LF_PROGRESS" 2>/dev/null | tail -n 1)"
  printf '%s' "$last" | grep -q 'PASS'
}

# Print a file without HTML comment blocks (saves tokens when injecting context).
lf_strip_comments() {
  # Strips only the comment text, so a line like "| D1 | x <!-- y --> |" keeps its row.
  awk '
    {
      line = $0; out = ""; touched = incomment
      while (1) {
        if (incomment) {
          i = index(line, "-->"); if (!i) { line = ""; break }
          line = substr(line, i + 3); incomment = 0
        }
        i = index(line, "<!--"); if (!i) { out = out line; break }
        out = out substr(line, 1, i - 1); line = substr(line, i + 4); incomment = 1; touched = 1
      }
      if (!touched || out ~ /[^[:space:]]/) print out
    }
  ' "$1" 2>/dev/null
}
