---
name: handoff
description: 'Hand the work to another session or person: prepares the work file and gives the path and a starter prompt. Run only by the user.'
disable-model-invocation: true
---

The work file is the hand-off. Nothing is written outside it.

1. **Prepare.** Read ${CLAUDE_PLUGIN_ROOT}/skills/prepare-clear/SKILL.md and do its steps 1 to 6.
2. **Reply.** If step 1 stopped safely, not finished, say so first and name what is left or blocked. Then give the work file's full path and the starter prompt in a code block: `Continue <full path>`. Say that the next session in this project is also offered this work at start.
