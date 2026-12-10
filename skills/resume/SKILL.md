---
name: resume
description: 'Show the work to continue (the prepared work, else the open work updated last) without the model. Run only by the user: /a:resume. A hook answers it and blocks the message; this file only lists the command.'
disable-model-invocation: true
---

/a:resume is answered by the hook hooks/resume.sh, which prints the work to continue and blocks this message, so you should never be reading this.

If you are reading it, the hook did not run (the plugin may not be reloaded). Say so in one line: "/a:resume did not reach its hook: run /reload-plugins and try again." Do nothing else: read no record, offer no work and start no stage.
