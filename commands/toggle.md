---
description: Turn preflight's hooks off or on for this project (/preflight:toggle off)
argument-hint: on | off
---

The user wants preflight **$ARGUMENTS** for this project.

- `off`: create the empty file `.planning/.lf-off`. All preflight hooks check for it and do nothing while it exists. Skills stay installed but you should stop following the preflight process unless asked.
- `on`: delete `.planning/.lf-off` if it exists.
- Anything else: ask whether they meant on or off.

Confirm in one line. To disable preflight everywhere, the user can uninstall the plugin or set the environment variable `PREFLIGHT_DISABLE=1`.
