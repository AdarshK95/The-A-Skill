Contents: settings for the A Skill in this project

name: <project name>
docs: _docs
code_scope: <the only paths the agent may change, comma separated>
checks: <this project's own development checks, grouped so a change runs only those that cover it; how to define and choose them: skills/docs/checks.md>
- <bucket, named for the part of the product it protects>: covers <paths or areas>; run <commands>
- full check: <the command that runs everything>
environments:
- <name>: <how to tell it apart: a setting, an endpoint, a resource id>; production: <yes|no>
not_targets: <paths that look like the code but must never be changed: generated copies, files other people own>
names:
- <name people use> = <name in the code>
normal_crossings: <changes that cross layers in almost every feature here and do not raise the tier>
commit: (optional; the /a:commit settings for this project, each line overrides the global ## Commit in ~/.claude/CLAUDE.md; keys and defaults in the A Skill's skills/commit/settings.md)
- pr_target: <the branch pull requests go into>
- branch_pattern: <regular expression every pushed branch name must match, or leave out to read the repository's rule>
- branch_template: <how a suggested branch name is built, for example feature/<ticket>-<slug>>
- protected: <branches never pushed to directly, comma separated>
- test: <the command a quick fix must pass, or leave out to use the full check>
