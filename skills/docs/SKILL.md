---
name: docs
description: 'Use before creating, reading or updating the project records (the feature file, board, ledger, decisions, lessons): where they live, their shape, how to read and when to write them.'
---

The records are the A Skill's documentation, carried over from the older A Skill with the user's changes. Templates: ${CLAUDE_PLUGIN_ROOT}/templates/.

**Where.** Settings: .a/project.md. Records: the folder project.md names in docs (default _docs/):
- board.md: every feature, In progress, Planned, Finished, Deferred, To do (with its Copilot review table: review items deferred by /a:commit or /a:commit-live-test (Tier "live test"), rows added by them and cleared by the user when fixed, not part of any feature block), Log. Rewrite a feature's own block, never the whole file.
- activity/<yyyy>-<mm>/_ledger.md: one row per feature file that month.
- activity/<yyyy>-<mm>/<yyyy>-<mm>-<dd>/<nn>-<slug>.md: the feature file, one per piece of work (nn counts that day's files).
- failures/raw/<yyyy-mm>/<ID>.md: raw failure incidents of this project (see Failure records).
- constitution.md (the user's standing rules, read whole), decisions.md, deferred-decisions.md, lessons.md (the project's patterns: added to or reinforced in place, never deleted; searched, never read whole), implementation-log.md, api.md.
- A feature's number is the highest number on the board and in every month's ledger, plus one; never from memory.
- Before creating a feature file, search the board and the open feature files for the same symptom or part. If one exists, continue it; if that is unclear, ask.
- An older project.md may still have a rules: list: propose moving each line into constitution.md, for the user to confirm; never drop one.

**Shape.** Every file the skill writes has a Contents line under its title, naming the sections it has. The feature file (templates/work.md): the status header (Feature, Phase, Pointer, Last done, Next and the rest, with Frozen and Waiting for next session), the Plan head (Goal, Constraints, Non-goals, Assumptions, Done, Open goals), the User summary, the sections below it (Instructions, Clarifications, Tasks, Context, Report, Items, Findings, Decisions, Build findings, Changes, Realign, Verification with Owner checks, Build review, Links, Event log), and last Current state. A section with nothing in it is left out. Each fact is written once, in its own section.

**Filling the feature file.** Before you create a feature file, or write its header or any section other than Instructions, Clarifications and Tasks (the User summary included) for the first time in this chat, read ${CLAUDE_PLUGIN_ROOT}/skills/docs/filling.md (what the header and each section hold). Open it once per chat: after a compaction an earlier read does not count, so open it again when you next need it.
- The first three sections (User summary, Instructions, Clarifications) are for the user; everything below is for agents, fully technical. A reply to the user is written for them, never cut down from the agent sections. Nothing in the file is deleted; the two lines at the top of the User summary are rewritten in place, everything else is added to.
- Instructions: the user's words, numbered as they arrive, never paraphrased or merged. A later instruction that changes an earlier one is its own line, and the earlier is marked "superseded by I<n>". Every stage and every reviewer checks the work against this list.
- Clarifications: every question asked and every choice made for the user, as a full block in the user's words (a question: Question, What this is about, Why it comes up, Options with what each means, Suggested, To change it later, Answer in the user's words with its effect on the Instructions; a choice made: the same with Decided and What it changes for you). An answer that changes the ask is also added to Instructions.
- Tasks: one row for every ask the user makes in this work's chat, at the start or mid-run, written the moment it arrives: `| T | Ask | Kind | Parent | From | Owner | State | Result or where |`. Ask is a short label (the user's words stay in Instructions; From names the I number). Kind: main, sub, side, quick, delegated, spun off. State: new (not yet acted on), running, waiting for you, queued, result not shown (finished, not yet reported), done (finished and reported), dropped by you; rewritten in place. The main task's row points to the header Pointer and Items and never copies their steps; a sub-task carries its R number. Nothing about an ask is kept only in memory.

**Where the work stands.** Only in the header: Phase, Pointer, Last done, Next. When an open question blocks the next step, Next names it first ("Q2 (date format), then 7.1 step 4 ..."). Rewrite them after every step and keep the board block and the ledger row in step, so anyone can continue the work from the file at any point. The User summary's two top lines (what this is, what was asked) change only when the ask changes. Current state holds only what fits no other section: the headings to read to continue, the working tree, and context recorded nowhere else.

**Reading.** To start, resume or continue a feature file, read its header and Contents, the Plan head, the User summary's top lines, Tasks and Current state. Read another section only when the work needs it; never read the whole file. To read one section, find its line with a search for `^## ` (with line numbers), then read from that line to the next `## ` line. A truncated read does not count: re-read what was cut off. A skill or record file a step requires that cannot be read in full stops that step, and you say so. After /clear or compaction an earlier read does not count: read it again. When you take up a feature file marked Waiting for next session: yes, set it to no at once. Live state is never read from a record: a fact about a running system (a process, a port, a lock, a version, a service state, anything that changes without a file changing) is read live when it is used. A record holds the command that reads it, never its value as a fact; a value worth keeping is one dated history line tagged `[live <hh:mm>]`, never cited as current. After /clear, compaction, a stage change or a gate, an earlier live read does not count: run the command again.

**Writing.**
- At gates only: approval, a change of stage, a step done, before the turn ends, and at once when the user gives an instruction (Instructions), answers a question (Clarifications) or you take a decision (Decisions and decisions.md). Never log every action.
- Dates and times come from the system clock (run date), never from memory.
- No live value is written as a fact in any record: write the command that reads it, or a history line tagged `[live <hh:mm>]` (see Reading).
- Instructions, Clarifications and the Event log run in ascending order; an I, Q, D or E number is never reused in a file. A question's heading changes from open to answered the moment it is answered.
- Never replace a feature file or the board with a whole-file write: edit the section in place, then read it back and check the line count and the diff, so nothing outside the section changed.
- Changes always matches the actual diff: a reverted change is marked there at once, not only in the Event log.
- Verification lists every check the agent cannot run under Owner checks; on M, L and XL work, one line per requirement: R<n> → check → result.
- A new goal or another subsystem is a new feature file with Continues: #<n>, never more lines in this one (the one exception: a separate goal the user chose, while work ran, to queue in this feature is a later Item here, breakdown/inflight.md step 7 b; and a small next goal sent while work runs is a queued Tasks row here), while the slices of one goal, split by the plan skill, are Items of this feature, not new feature files. The goals of one message are separate feature files, one at a time, in the order the breakdown brief sets (breakdown step 5).
- At close, the line under Contents becomes: Closed record; follow-up work starts a new feature with Continues: #<n>.
- A standalone read-only audit file is written only when the user asks for one; it starts with one line: Valid for <date, state>; stale after any change to <paths>.

**Failure records.** Three layers, kept apart: raw incidents (what happened), the queue state in each raw file, and the patterns (how to catch it next time).
- Before you write a raw incident or add to a pattern (Raw incident, Cause, Writing one, Before writing one, When a stage records one, State, Joining a pattern), read ${CLAUDE_PLUGIN_ROOT}/skills/docs/failures.md.
- Before you look up known failures (Looking up known failures, Reuse before reading), read ${CLAUDE_PLUGIN_ROOT}/skills/docs/lookup.md.
- When the user corrects you (the per-message rules, item 7), read ${CLAUDE_PLUGIN_ROOT}/skills/docs/correction.md before you answer: first the work, then the note.
- Open each once per chat: after a compaction an earlier read does not count, so open it again when you next need it.

**Choosing checks.** Before a stage runs a check or decides none is needed (plan Verification, build step 5, verify steps 4 and 6, build-review, a small change's last check), read ${CLAUDE_PLUGIN_ROOT}/skills/docs/checks.md. Open it once per chat: after a compaction an earlier read does not count, so open it again when you next need it.

**Continuing by Phase.** The header's Phase says which skill continues the work:
- Start, Read, Evaluate, Clarify: the plan is still being written: /a:plan (also where /a:rootcause hands a confirmed cause on).
- Gate: the plan waits for the user's go; /a:review first if its triggers hold; then /a:build only on the user's go.
- Approved, Implement: /a:build, resuming from Next (its step 1).
- Review_ok: built and reviewed with nothing open: the work is considered closed, not marked Closed (the header holds "Considered closed: <yyyy-mm-dd hh:mm>", written by /a:build-review at the clean pass). Verifying by hand, /a:verify and /a:close are the user's optional choice, never required; /a:close runs only at this Phase. /a:verify leaves it at Review_ok when it passes. For 72 hours the work is listed under "Considered closed" in /a:resume and /a:status, below its project's open work; with no stamp or an older one no hook lists it.
- pending_realign: waits for the user's yes after the build review or /a:verify found a gap, or after the user reported an issue or added something new to work considered closed; then /a:build fixes it (there is no separate realign skill) and the build review runs again.
- Old files whose header still holds the former "Realign" or "Verified" are read as Review_ok.
- Stopped: ask the user. Closed: nothing; new work is a new feature.

**Continuity.** There is no separate hand-off: the feature file is what the next chat continues from. When a phase ends, say to run /a:prepare-clear before /clear (a clear without it leaves Current state as the last prepare wrote it), then give the work file's full path and the starter prompt "Continue <full path>". Before /clear the user runs /a:prepare-clear, which marks the file Waiting for next session; the next session is offered it at start.

**Migration (once per project).** When the start hook says older work files exist (at Review_ok, "Realign" or "Verified" with no "Considered closed:" line) and .a/project.md has no "considered_closed_migration:" line, read ${CLAUDE_PLUGIN_ROOT}/skills/docs/migration.md and do what it says.
