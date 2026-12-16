---
name: resume-open-feature-list
description: 'List every open work of one project (a part of its name, default the chat folder''s project) without the model. Run only by the user: /a:resume-open-feature-list [name part]. A hook answers it and blocks the message; this file only lists the command.'
disable-model-invocation: true
---

/a:resume-open-feature-list is answered by the hook hooks/resume.sh, which prints every open work of the matching project and blocks this message, so you should never be reading this.

If you are reading it, the hook did not run (the plugin may not be reloaded). Say so in one line: "/a:resume-open-feature-list did not reach its hook: run /reload-plugins and try again." Do nothing else: read no record, offer no work and start no stage.
