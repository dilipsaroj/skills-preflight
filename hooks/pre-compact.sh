#!/usr/bin/env bash
# PreCompact (manual | auto): drop a marker in progress.md so the log shows where
# context was compacted. The SessionStart(compact) hook reloads state afterwards.
. "$(dirname "$0")/lib.sh"
lf_disabled && exit 0
lf_active || exit 0

trigger="$(lf_json '.trigger' trigger)"
phase="$(lf_field phase)"
{
  echo
  echo "## $(date '+%Y-%m-%d %H:%M') context compacted (${trigger:-unknown}) — resume at phase ${phase:-?}"
} >> "$LF_PROGRESS"
exit 0
