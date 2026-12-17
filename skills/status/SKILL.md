---
name: status
description: 'Use when the user asks where things stand or what is open, or to pick work up after a clear.'
argument-hint: "[work number]"
---

Records: read ${CLAUDE_PLUGIN_ROOT}/skills/docs/SKILL.md first and follow it for every record this step reads or writes.

State comes from the files, never from memory.

**No number given.** Read <docs>/board.md (docs from .a/project.md, default _docs): In progress and Planned. Show one line each: number, title, pointer, file, and, from that work file's header, its Build review value when it is not plain Sound (Owner checks open, Shallow, pending). If a chat was just cleared, ask which one to continue; never pick one yourself.

**A number or file given.** Open that work file. Read its header and Contents, the Plan head, the User summary's top lines, Tasks and Current state; other sections only for this check: that Last done and each step the Pointer counts as done have their line under Changes or the Event log; name any that do not. Show where it stands, including what the header's Build review line says about open Owner checks, and offer the next step. Stop.

If there is no board, say so in one line.
