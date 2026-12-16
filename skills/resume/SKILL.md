---
name: resume
description: 'Show the open work of each project (one row per project, newest edited file first) without the model, or start a phase on one work: /a:resume <phase> <feature words>. Run only by the user. A hook answers it; this file only lists the command.'
disable-model-invocation: true
---

/a:resume is answered by the hook hooks/resume.sh. Plain /a:resume prints the rows and blocks this message, so you should never be reading this.

Only one case lets you read this: the user typed /a:resume <phase> <feature words> and the hook passed the message on. Then the context holds exactly one line that starts "A Skill /a:resume phase:", and its phase (the skill name after "run skill a:") equals the first word the user typed after /a:resume. In that case, and only then, invoke that skill for the work file named in that line, as the line says (the work already exists: read its header and continue it, start no new one), and do nothing else.

With no such line, two such lines, or a phase that differs from the typed first word, the hook did not run (the plugin may not be reloaded). Say so in one line: "/a:resume did not reach its hook: run /reload-plugins and try again." Do nothing else: read no record, offer no work and start no stage.
