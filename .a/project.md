Contents: settings for the A Skill in this project

name: The A Skill (the plugin, this checkout)
docs: _docs
code_scope: hooks, skills, templates, tests, README.md, install.ps1, install-statusline.ps1, learning.ps1, .claude-plugin
check: bash tests/check_skill.sh && bash tests/breakdown-fixtures.sh && bash tests/turnend-fixtures.sh && bash tests/guard-fixtures.sh && bash tests/scope-fixtures.sh && bash tests/contract-fixtures.sh && bash tests/contents-fixtures.sh
environments:
- local: this checkout, D:\tmp\lean-publish; production: no
not_targets: _docs/activity, _docs/failures (records the skill writes itself)
names:
- the A Skill = the plugin named "a" (.claude-plugin/plugin.json)
- early store = /tmp/a-skill-files-<session>, the list of files edited this session (written by hooks/monitor.sh)
normal_crossings: a hook script plus its test plus its README entry
