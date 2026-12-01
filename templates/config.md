# preflight config

<!--
Optional. Put this file at .planning/config.md to override defaults.
Lines are "key: value".
-->

# Verification commands, run in this order. Leave empty to auto-detect from package.json.
verify: npm run typecheck && npm run lint && npm test

# Commit after each verified phase: yes | no
commit_per_phase: yes

# Ask before committing on main/master: yes | no
protect_main: yes
