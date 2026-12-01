#!/usr/bin/env bash
# PreToolUse (Edit | Write | MultiEdit | NotebookEdit)
# Blocks code edits on an L task until its plan is approved.
# Never blocks: S/M tasks, no active task, or files inside .planning/.
# Exit 2 = block; stderr is shown to Claude as the reason.
. "$(dirname "$0")/lib.sh"
lf_disabled && exit 0
lf_active || exit 0

target="$(lf_json '.tool_input.file_path // .tool_input.notebook_path' file_path)"
case "$target" in
  */.planning/*|.planning/*) exit 0 ;;
esac

size="$(lf_field size)"
status="$(lf_field status)"
[ "$size" = "l" ] || exit 0

case "$status" in
  approved|in-progress|done) exit 0 ;;
  draft|"")
    echo "preflight: '$LF_SLUG' is an L task and its plan is not approved yet (status: ${status:-missing}). Show the plan, ask the user to approve it, and stop. Edit code only after they approve and you set status: in-progress in .planning/$LF_SLUG/plan.md. If this edit is not part of '$LF_SLUG', tell the user and ask whether to switch tasks or use /preflight:size." >&2
    exit 2 ;;
  waiting-user)
    echo "preflight: '$LF_SLUG' is waiting for the user's answer (status: waiting-user). Do not edit code until they answer. End your turn with the question." >&2
    exit 2 ;;
  *)
    exit 0 ;;
esac
