---
description: "Add, list or remove other skills as plug-ins"
argument-hint: "[add <folder or link> | fit <name> | list | remove <name>]"
---

Run the `/A.skill.subskills` command of The A Skill.

1. Resolve the method: if `<workspace root>/.a/mirror/skills/` exists, use it as the skills folder; otherwise use `{{SKILLS_ROOT}}`. Read `<skills folder>/skill-subskills/SKILL.md` and follow it. It will send you to `<skills folder>/core/SKILL.md` for the shared spine and its `references/`.
   Every action ends with a question to the user; ask it and stop. Copy, fit or delete nothing until the user answers yes.
2. `.a/project.md` is needed only when the user says "for this project".
3. Do only what the skill says for this command; stop at every gate the spine defines.

User's request: $ARGUMENTS
