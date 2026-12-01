#!/usr/bin/env bash
# Stop: refuse to end the turn while the plan claims work is done that was never verified.
#  - every ticked phase "- [x] Phase N" needs a last "VERIFY phase N: PASS" in progress.md
#  - status: done needs every phase ticked
# Ends turns freely otherwise (asking questions, mid-phase work, S/M tasks without a plan).
# Exit 2 = block; stderr is shown to Claude as the reason.
. "$(dirname "$0")/lib.sh"
lf_disabled && exit 0

# Avoid infinite loops: if we already blocked once in this stop cycle, let it stop.
active_flag="$(lf_json '.stop_hook_active' stop_hook_active)"
[ "$active_flag" = "true" ] && exit 0

lf_active || exit 0

problems=""
for n in $(lf_phases_ticked); do
  if ! lf_phase_passed "$n"; then
    problems="${problems}
- Phase $n is ticked in plan.md but progress.md has no passing 'VERIFY phase $n: PASS' as its latest result."
  fi
done

if [ "$(lf_field status)" = "done" ]; then
  ticked="$(lf_phases_ticked | sort -n | tr '\n' ' ')"
  for n in $(lf_phases_all); do
    case " $ticked " in
      *" $n "*) ;;
      *) problems="${problems}
- status is 'done' but Phase $n is not ticked." ;;
    esac
  done
fi

if [ -n "$problems" ]; then
  echo "preflight: '$LF_SLUG' claims more than has been verified:${problems}
Run the phase's verify commands now and append the real result to .planning/$LF_SLUG/progress.md, or untick the phase / change status if it isn't actually done. If you can't verify (no tool, needs the user), set status: waiting-user and say so plainly." >&2
  exit 2
fi
exit 0
