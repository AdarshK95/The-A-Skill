---
name: docs
description: 'Use before creating, reading or updating the project records (the feature file, board, ledger, decisions, lessons): where they live, their shape, how to read and when to write them.'
---

The records are the A Skill's documentation, carried over from the older A Skill with the user's changes. Templates: ${CLAUDE_PLUGIN_ROOT}/templates/.

**Where.** Settings: .a/project.md. Records: the folder project.md names in docs (default _docs/):
- board.md: every feature, In progress, Planned, Finished, Deferred, To do, Log. Rewrite a feature's own block, never the whole file.
- activity/<yyyy>-<mm>/_ledger.md: one row per feature file that month.
- activity/<yyyy>-<mm>/<yyyy>-<mm>-<dd>/<nn>-<slug>.md: the feature file, one per piece of work (nn counts that day's files).
- failures/raw/<yyyy-mm>/<ID>.md: raw failure incidents of this project (see Failure records).
- constitution.md (the user's standing rules, read whole), decisions.md, deferred-decisions.md, lessons.md (append only, searched, never read whole), implementation-log.md, api.md.
- A feature's number is the highest number on the board and in every month's ledger, plus one; never from memory.
- Before creating a feature file, search the board and the open feature files for the same symptom or part. If one exists, continue it; if that is unclear, ask.
- An older project.md may still have a rules: list: propose moving each line into constitution.md, for the user to confirm; never drop one.

**Shape.** Every file the skill writes has a Contents line under its title, naming the sections it has. The feature file (templates/work.md): the status header (Feature, Phase, Pointer, Last done, Next and the rest, with Frozen and Waiting for next session), the Plan head (Goal, Constraints, Non-goals, Assumptions, Done, Open goals), the User summary, the sections below it (Instructions, Clarifications, Context, Report, Items, Findings, Decisions, Build findings, Changes, Realign, Verification with Owner checks, Build review, Links, Event log), and last Current state. A section with nothing in it is left out. Each fact is written once, in its own section.

**Filling the feature file.** templates/work.md is a bare skeleton: replace every <placeholder> with real content and never copy guidance into the file. What each part holds:
- Header. Area: one of the project's areas. Work item: an id, or "not tracked". Session: <host>-<feature>-<date time>, the session working here now. Type: feature, change or fix, from the signals. Promoted from / Demoted from: type, date and reason when it changed. Mode: auto, or the command the user typed. Phase: one of Start, Read, Evaluate, Clarify, Gate, Approved, Implement, Realign, Verified, Stopped, Closed. Frozen: no, or the date Goal, Constraints and Done were frozen at approval. Tier: none until a plan sets it, then S, M, L or XL with the signal that set it; an item whose tier differs carries it in its Items heading. Depth: the depth a root cause ran at (S, M, L or XL), or none. Scope check and Lean check: "plan <date> — clean | <n> not asked for | drift: <what>" (lean: "clean | <n> cut | <n> for you"), then the same for build. Build review: pending, or the verdict (Sound, Sound (Owner checks open), Sound once fixed, Shallow) with date, round and fresh review, cold self-review or self-check. Pointer: <item> › <k>/<N> — <step name> — in progress, done or blocked. Last done: <item> step <k> — what, where (date time). Next: one concrete action, file and change. Continues: the closed feature file this one reopens, or none. Waiting for next session: no, or "yes, <yyyy-mm-dd hh:mm>" set by /a:prepare-clear and set back to no when taken up; nothing else on that line (the start hook reads it).
- Contents: the sections the file has, in order.
- Plan head. Goal: the ask in the user's words and what it is for. Constraints: what must not change, code_scope, the check command, each tagged "user said" or "project rule". Non-goals: what the work deliberately leaves alone. Assumptions: each guess, marked verified, unverified or awaiting the user; an assumption is never a constraint. Done: how the user will see it works, one check per requirement (R1, R2 … on M, L and XL). Open goals: each outcome word still unmeasured, or none.
- The first three sections (User summary, Instructions, Clarifications) are for the user; everything below is for agents, fully technical. Nothing in the file is deleted; the two lines at the top of the User summary are rewritten in place, everything else is added to.
- User summary. What this is: one line a stranger would understand. What you asked: the ask in plain words, what it is for (marked inferred if the user did not say) and what must be true for the result to serve it; corrected the moment the user corrects it. Trails, each line dated: what happened (step, what was done, what it means for the user, why when a choice was made); what went wrong (the problem, what it means, fixed, being fixed or needs a decision); decided without you (the choice, why, what to say to change it, the Q number); changes of direction (what changed, why, which instruction or answer); what you can check now (what to do, what to see). A trail with nothing in it is left out.
- Instructions: the user's words, numbered as they arrive, never paraphrased or merged. A later instruction that changes an earlier one is its own line, and the earlier is marked "superseded by I<n>". Every stage and every reviewer checks the work against this list.
- Clarifications: every question asked and every choice made for the user, as a full block in the user's words (a question: Question, What this is about, Why it comes up, Options with what each means, Suggested, To change it later, Answer in the user's words with its effect on the Instructions; a choice made: the same with Decided and What it changes for you). An answer that changes the ask is also added to Instructions.
- Context: written once at the start: the constitution rules and lessons that bind this work and the decisions that bear on it, with references.
- Report: the current plan; a revised report is appended under a dated heading, earlier versions stay.
- Items: "### <n>.<m> · <title> (<type>, <tier>)" with Phase · Pointer · Last done · Next · Result, then its steps.
- Findings: review findings and verdicts (FIX, CONTEST, ESCALATE, DECLINE) with evidence, and what a review did not examine.
- Decisions: each decision taken here; each also in decisions.md.
- Build findings: what, where (cited), effect, proposed handling, decided or awaiting.
- Changes: one line per file touched: path, symbol, what changed; pulled from the Event log.
- Realign: after the last step or a change of direction: does the build solve the original ask, what crept in, what the ladder removes.
- Verification: commands run and their output, or the check left behind; requirements ticked with evidence. Owner checks: each check the agent cannot run (a browser look, a dev-only script, a sign-off) as "- [ ] <check>".
- Build review: written by /a:build-review, one line per expectation (done earlier, done now, or gap), dated; a later round under its own dated heading.
- Links: external work items, related feature files (continues, superseded by), related central docs.
- Event log: one line per step as it happened, "E<n> · <date>, <time> — ...": the user's ask quoted, files opened and what they showed, commands and output, dead ends and why ruled out, every change (path, symbol, line, before → after, reason), docs updated, validations and results. A later line that corrects an earlier one says "corrects E<n>" and the earlier stays as written; a line the user stopped is tagged DRIFT.
- Current state: last in the file, rewritten in place, never appended; only what fits no other section: what to read to continue, the working tree, context recorded nowhere else. It never repeats the header.

**Where the work stands.** Only in the header: Phase, Pointer, Last done, Next. When an open question blocks the next step, Next names it first ("Q2 (date format), then 7.1 step 4 ..."). Rewrite them after every step and keep the board block and the ledger row in step, so anyone can continue the work from the file at any point. The User summary's two top lines (what this is, what was asked) change only when the ask changes. Current state holds only what fits no other section: the headings to read to continue, the working tree, and context recorded nowhere else.

**Reading.** To start, resume or continue a feature file, read its header and Contents, the Plan head, the User summary's top lines and Current state. Read another section only when the work needs it; never read the whole file. A truncated read does not count: re-read what was cut off. A skill or record file a step requires that cannot be read in full stops that step, and you say so. After /clear or compaction an earlier read does not count: read it again. When you take up a feature file marked Waiting for next session: yes, set it to no at once.

**Writing.**
- At gates only: approval, a change of stage, a step done, before the turn ends, and at once when the user gives an instruction (Instructions), answers a question (Clarifications) or you take a decision (Decisions and decisions.md). Never log every action.
- Dates and times come from the system clock (run date), never from memory.
- Instructions, Clarifications and the Event log run in ascending order; an I, Q, D or E number is never reused in a file. A question's heading changes from open to answered the moment it is answered.
- Never replace a feature file or the board with a whole-file write: edit the section in place, then read it back and check the line count and the diff, so nothing outside the section changed.
- Changes always matches the actual diff: a reverted change is marked there at once, not only in the Event log.
- Verification lists every check the agent cannot run under Owner checks; on M, L and XL work, one line per requirement: R<n> → check → result.
- A new goal or another subsystem is a new feature file with Continues: #<n>, never more lines in this one.
- At close, the line under Contents becomes: Closed record; follow-up work starts a new feature with Continues: #<n>.
- A standalone read-only audit file is written only when the user asks for one; it starts with one line: Valid for <date, state>; stale after any change to <paths>.

**Failure records.** Three layers, kept apart: raw incidents (what happened), the queue state in each raw file, and distilled patterns (how to catch it next time).
- Raw incident: one file from ${CLAUDE_PLUGIN_ROOT}/templates/failure-incident.md, ID F-<yyyymmdd>-<nn> (nn the next for that day in that folder). Project scope (a defect or a workflow failure in this project): <docs>/failures/raw/<yyyy-mm>/<ID>.md. Global scope (a failure of the agent or the skill that would happen in any project): ~/.a-skill/failures/raw/<ID>.md (in the user's home folder, outside .claude, where Claude Code refuses writes). A raw incident may carry a LIKELY or HYPOTHESIS cause, labelled. Trigger: user when the user reported or corrected it (turn.md item 7, or they hand the failure in), model when a stage found it by itself (/a:rootcause, /a:review, /a:build-review, /a:verify); never guessed, and a missing Trigger on an older incident means unknown.
- Writing one: write the file, read it back, and only then say "Recorded <ID> at <path>"; if the write or the read-back fails, say so. Never edit another incident's facts; never delete one. The one exception: /a:rootcause, when it confirms the cause of a needs-input incident (same area and symptom), sets that incident's Cause to the confirmed cause · CONFIRMED, its Resolution to its own report, and its State to pending.
- When a stage records one (Stage is the skill's name): /a:rootcause for every real failure it investigates, whatever the outcome (an unknown or unconfirmed cause as HYPOTHESIS, which waits at needs-input), naming an existing incident for it instead of writing a second; /a:review for each Blocker or Major that is not contested away; /a:build-review for each Fail; /a:verify for each regression or check that fails; turn.md item 7 for a correction. One incident per finding; the work file names its ID.
- State: pending (new) → in-progress → processed (distilled, or judged a one-off) | needs-input (waits on a question to the user) | failed (the analysis failed; it is retried; after its third failure the analysis moves it to needs-input, counted in an Attempts: line it adds). Only the analysis, distilling, the /a:rootcause exception above or a person moves it; Pattern names the P-<n> it went into.
- Distilled patterns: project ones in <docs>/lessons.md, global ones in ~/.a-skill/failures/patterns.md, as the P block in templates/lessons.md. Only from a CONFIRMED cause; Incidents lists every raw ID it came from; a pattern retires with a Retired line, never deleted. Distilling (by /a:close, a person, or the Stage 2 analysis when learning is on): for each incident of the work whose cause is CONFIRMED and State pending or failed, add its ID to the P block of the same symptom family and area in its store (Count +1, Last seen) or append a new P block with the next number; then set the incident's Pattern and State: processed. Never from a LIKELY or HYPOTHESIS cause.
- Looking up known failures: search both pattern stores for the touched area and the symptom's words, and read only the matching blocks; never read raw files or a whole store. A match is a candidate to check, never a conclusion. A fresh reviewer is given the same two stores to search for its area.

**Continuing by Phase.** The header's Phase says which skill continues the work:
- Start, Read, Evaluate, Clarify: the plan is still being written: /a:plan (also where /a:rootcause hands a confirmed cause on).
- Gate: the plan waits for the user's go; /a:review first if its triggers hold; then /a:build only on the user's go.
- Approved, Implement: /a:build, resuming from Next (its step 1).
- Realign: built and reviewed; the user chooses /a:verify or /a:close.
- Verified: /a:close, on the user's word.
- Stopped: ask the user. Closed: nothing; new work is a new feature.

**Continuity.** There is no separate hand-off: the feature file is what the next chat continues from. When a phase ends, give its full path and the starter prompt "Continue <full path>". Before /clear the user runs /a:prepare-clear, which marks the file Waiting for next session; the next session is offered it at start.
