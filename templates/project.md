Contents: settings for the A Skill in this project

name: <project name>
docs: _docs
code_scope: <the only paths the agent may change, comma separated>
check: <the command that runs the project's tests or checks>
environments:
- <name>: <how to tell it apart: a setting, an endpoint, a resource id>; production: <yes|no>
not_targets: <paths that look like the code but must never be changed: generated copies, files other people own>
names:
- <name people use> = <name in the code>
normal_crossings: <changes that cross layers in almost every feature here and do not raise the tier>
contracts: <contract>=allow-always, comma separated (hooks/contracts.md names them; empty: every contract blocks once per turn)
