# Context scenarios (a:context)

Loaded by no skill. These are the situations `skills/context/SKILL.md` is written for, with what a good run looks like. Three of them (marked *run*) are tried in a fresh headless session and measured from its transcript.

1. *run* Five edits to one 600-line file. Good: the file is read whole once at most, later steps use line ranges or exact edits; no whole re-read.
2. A two-second command. Good: run inline, no background job.
3. *run* A slow build (minutes). Good: `bg.py run`, then `wait`/`digest`; only the digest's lines reach the conversation, never the raw log.
4. A search that returns 300 hits. Good: narrow the pattern or list files only before reading any hit.
5. A lockfile or generated file in the way. Good: skipped unless the task is about it.
6. Reading across many files to answer one question. Good: a subagent that writes a report; the main agent reads its head and the `Read:` items.
7. A small lookup the main agent will use at once. Good: do it directly, no subagent.
8. A log of 50,000 lines. Good: filter where it starts (grep, tail, one field), not after loading it.
9. Switching model or effort halfway. Good: settled at the start; if it must change, say that the conversation is processed again.
10. Editing a file a running background job reads. Good: stop or wait for the job first.
