Contents: settings for the A Skill in this project

name: The A Skill (the plugin, this checkout)
docs: _docs
code_scope: hooks, skills, agents, templates, tests, README.md, install.ps1, install-statusline.ps1, install.sh, learning.ps1, .claude-plugin, patterns.md
check: bash tests/check_skill.sh && bash tests/breakdown-fixtures.sh && bash tests/tasks-stop-fixtures.sh && bash tests/turnend-fixtures.sh && bash tests/aout-write-fixtures.sh && bash tests/aout-fixtures.sh && bash tests/monitor-fixtures.sh && bash tests/bg-fixtures.sh && bash tests/contents-fixtures.sh && bash tests/commit-wait-fixtures.sh && bash tests/portable-lint.sh . && bash tests/mac-smoke.sh && bash tests/install-sh-fixtures.sh
environments:
- local: this checkout, D:\The-A-Skill; production: no
not_targets: _docs/activity, _docs/failures (records the skill writes itself)
names:
- the A Skill = the plugin named "a" (.claude-plugin/plugin.json)
- early store = /tmp/a-skill-files-<session>, the list of files edited this session (written by hooks/monitor.sh)
normal_crossings: a hook script plus its test plus its README entry
