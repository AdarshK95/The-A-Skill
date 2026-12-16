# Working on The A Skill itself (development only)

This file is for sessions that edit this repository. It is not part of the plugin: Claude Code does not load a plugin's own CLAUDE.md, install.ps1's method copy takes only skills, templates and two hooks files, and no skill or hook reads this file or tests/.

When you finish a change to any file under skills/, hooks/*.md, templates/ or README.md, and before you suggest the next step:
1. Run `bash tests/size-delta.sh` (optionally with a base ref) and show its table: words, characters and estimated tokens before and after, per file, with the size label, plus the always-on total.
2. Say in one line per file how significant the change was and why it is that big. A small change that grows a skill by more than about 100 tokens, or any growth in session.md or turn.md (paid on every message), needs a reason or a cut.
3. Do not add this rule, the script or any size check to a skill, hook or template.
