Contents: settings for the A Skill in this project

name: The A Skill (the plugin, this checkout)
docs: _docs
code_scope: hooks, skills, agents, templates, tests, README.md, Architecture.md, install.ps1, install-statusline.ps1, install.sh, learning.ps1, .claude-plugin, patterns.md
checks: (this project's own development checks, the A Skill being the product built here; tests/size-delta.sh only reports and never fails, so it is in no bucket)
- docs: covers README.md, Architecture.md, patterns.md; run bash tests/check_skill.sh
- rule and prompt text: covers skills/**/*.md, templates/*.md, agents/*.md, hooks/session.md, hooks/turn.md, hooks/context-gate.md, hooks/monitor.md, hooks/subagent.md, hooks/analyse.sh, hooks/learn-prices.awk, hooks/phrases-*.txt; run bash tests/check_skill.sh
- message hooks (what the agent and the user are shown on a message): covers hooks/plan.sh, hooks/plan.md, hooks/typed.sh, hooks/breakdown.sh, hooks/help.sh, hooks/help.md, hooks/status.sh, hooks/resume.sh, hooks/learn-lib.sh, hooks/answer-check.md; run bash tests/check_skill.sh && bash tests/plan-fixtures.sh && bash tests/breakdown-fixtures.sh && bash tests/help-fixtures.sh && bash tests/status-fixtures.sh && bash tests/resume-fixtures.sh
- agent reports (the A-OUT contract): covers hooks/aout-*.sh, hooks/monitor.sh, hooks/reads-clear.sh, hooks/subagent.sh, templates/agent-output.md, agents/reporter.md, skills/context/bg.py, skills/report/; run bash tests/aout-fixtures.sh && bash tests/aout-hooks-fixtures.sh && bash tests/aout-write-fixtures.sh && bash tests/monitor-fixtures.sh && bash tests/bg-fixtures.sh
- turn and session hooks: covers hooks/start.sh, hooks/update-*.sh, hooks/work-lib.sh, hooks/turnend.sh, hooks/tasks-stop.sh, hooks/statusline-shim.sh, hooks/statusline.sh, hooks/timing-lib.sh, hooks/extensions.sh, hooks/contents*.sh; run bash tests/start-fixtures.sh && bash tests/turnend-fixtures.sh && bash tests/tasks-stop-fixtures.sh && bash tests/statusline-fixtures.sh && bash tests/extensions-fixtures.sh && bash tests/contents-fixtures.sh
- install and portability: covers install.ps1, install.sh, install-statusline.ps1, hooks/portable.sh, hooks/instincts.sh, hooks/observe.sh, hooks/phrase.sh, hooks/hooks.json; run bash tests/install-sh-fixtures.sh && bash tests/mac-smoke.sh && bash tests/portable-lint.sh .
- commit loop: covers skills/commit-wait/; run bash tests/commit-wait-fixtures.sh
- full check: bash tests/check_skill.sh && bash tests/breakdown-fixtures.sh && bash tests/tasks-stop-fixtures.sh && bash tests/turnend-fixtures.sh && bash tests/aout-write-fixtures.sh && bash tests/aout-fixtures.sh && bash tests/monitor-fixtures.sh && bash tests/bg-fixtures.sh && bash tests/contents-fixtures.sh && bash tests/commit-wait-fixtures.sh && bash tests/portable-lint.sh . && bash tests/mac-smoke.sh && bash tests/install-sh-fixtures.sh && bash tests/extensions-fixtures.sh
environments:
- local: this checkout, D:\The-A-Skill; production: no
not_targets: _docs/activity, _docs/failures (records the skill writes itself)
names:
- the A Skill = the plugin named "a" (.claude-plugin/plugin.json)
- early store = /tmp/a-skill-files-<session>, the list of files edited this session (written by hooks/monitor.sh)
normal_crossings: a hook script plus its test plus its README entry
