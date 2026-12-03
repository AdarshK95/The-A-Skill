---
Feature: 2 · Contents block for code files, kept by hooks
Area: General
Work item: not tracked
Session: vscode-contents-block-2026-12-03 13:27
Type: feature
Promoted from / Demoted from: none
Mode: auto
Phase: Clarify
Frozen: no
Tier: L (signals: hooks/contents.sh rewrites user source files outside the agent's own edit, an ordering and shared-state boundary; hooks/contents-repair.sh runs a model step a code review cannot see)
Depth: none
Scope check: plan 2026-12-03 13:27 — clean · build pending
Lean check: plan 2026-12-03 13:27 — clean · build pending
Build review: pending
Pointer: 2.1 › 0/15 — not started
Last done: none
Next: Q1 (where blocks are created), Q2 (how names are found), Q3 (when the cheap model is used), then your approval
Opened: 2026-12-03 13:27
Updated: 2026-12-03 13:27
Continues: none
Waiting for next session: no
---

Contents: Plan head · User summary · Instructions · Clarifications · Context · Report · Items · Event log · Current state
To continue this work, read the header, the Plan head, the top of the User summary and Current state at the end. Read the sections between only when the next step needs them.

## Plan head
- Goal: a code file of 300 lines or more that the agent edits carries a short, fixed-format contents block at its top, listing its definitions by name. Hooks write and refresh the block (no model in the normal path, so it never forgets or invents). The agent uses it to pick a name, searches for that name and reads a small slice, instead of reading hundreds of lines. When the deterministic update fails, the failure is caught, shown to the user, and a cheap model (Haiku) does a one-time, checked repair so the hook keeps firing; if even that fails the file is marked stale and the agent uses normal search.
- Constraints:
  - user said: the block's syntax is predictable and never changes shape, so a hook can maintain it.
  - user said: a model that always fires can hallucinate and forget, so no model in the normal path.
  - user said: a failure is caught and handed once to the cheap model; the file may instead be marked stale so the agent falls back to search.
  - user said: nothing is assumed or computed beyond Claude Code's own data; nothing goes in .ignore without the user's yes; The A Skill's hooks never depend on another package; no automatic refactor of user files.
  - project rule (session rules): never change a path outside code_scope; a generated or mirrored copy listed in not_targets is never touched.
  - project rule: the check is `bash tests/check_skill.sh && bash tests/breakdown-fixtures.sh && bash tests/turnend-fixtures.sh`, and the new contents fixtures join it.
- Non-goals: the cost and context line (feature built, turnend.sh), the status-line slot, the context-gate false 95% (gap A1), the .ignore proposals, big-read detection and split suggestions. Each is its own feature file when taken up. Also not: blocks for unsupported languages, line numbers in the block, any block written by a model.
- Assumptions:
  - verified: hooks/monitor.sh:23-25 already appends every edited file to /tmp/a-skill-files-<session>, and hooks/analyse.sh:184 already runs the cheap model headlessly.
  - UNVERIFIED: whether Claude Code's Edit tool refuses an edit to a file a hook changed after the last Read. If it does, the agent re-reads once.
  - UNVERIFIED: whether the Stop hook's systemMessage shows in the VS Code extension (the docs do not say).
  - awaiting the user: the 300-line threshold and the cost limits under Open goals.
- Done (R numbers from the confirmed brief where they exist; R6 and R7 there are R1 to R7 here):
  - R1 the generator writes one block in the fixed format between its two marker lines, and a second run changes nothing (file bytes and modified time).
  - R2 the text outside the block is byte-identical before and after every write (CRLF, BOM, shebang, encoding line kept); a violation restores the original and the file is marked stale.
  - R3 supported: .py, .ts, .tsx, .js, .jsx, .mjs, .cs. Anything else, binary, over 1 MB, not UTF-8, outside code_scope, in not_targets, or with the contents-off switch on, is skipped with a reason and never written.
  - R4 at the end of a turn, edited files of 300 lines or more (and edited files that already have a block, any size) get a fresh block, and the user sees one line naming them.
  - R5 before the agent reads a file that has a block, a stale block is refreshed first; a fresh block costs nothing and prints nothing.
  - R6 the failure ladder: unreadable or unsupported: skipped with a reason; malformed or hand-edited block: removed and regenerated, else marked stale; a definition list the script cannot produce: one checked repair by the cheap model (at most 3 a session), else stale; an invariant failure: restored, stale, shown. A stale file tells the agent to use normal search.
  - R7 independence: only this plugin's files and the Claude Code program already found by start.sh (the claude-path file); with no such program the repair step says so and the file stays stale. A contents-off file in the learning folder switches the whole feature off.
  - R8 tests/contents-fixtures.sh covers R1 to R7 and the earlier suites still pass.
  - R9 README and the folder tree list the new files; the skill guard passes.
- Open goals:
  - "lightweight, cheap": proposed measure: checking 5 edited files at the end of a turn takes under 1 second beyond shell start-up; one repair costs under $0.02 and at most 3 per session. Awaiting the user's yes.
  - "hooks never fail": proposed measure: over the fixture set (every language, CRLF, BOM, shebang, malformed blocks, injected corruption) no byte outside the block ever differs, and every failure ends at a visible line. Awaiting the user's yes.

## User summary

**What this is:** hooks keep a small, fixed-format table of contents at the top of big code files, so the agent finds a function by name instead of scanning hundreds of lines.
**What you asked, as I understand it:** a deterministic block that hooks write and refresh (never the model, which can forget or invent), a staleness check, and when an update fails, a one-time repair by the cheap model so the hook works again next time; if that fails the file is marked stale and the agent falls back to normal search. The goal is fewer, more predictable searches and less token spend.

### What happened
- 2026-12-03 13:27 · plan written, not built · this is a Tier L plan; three questions block it.

### What went wrong or needs your attention
- 2026-12-03 13:27 — an earlier turn proposed the agent writing the block, the opposite of what you wanted · recorded as F-20261203-01 · the plan follows your design.

### Decided without you
- 2026-12-03 13:27 — the cheap model only lists definition names; the script writes the block · so the block's syntax can never come from a model · Q4 (decided)
- 2026-12-03 13:27 — the block has no line numbers; the first line of the block tells the agent how to use it · fewer git changes, and the instruction travels with the data · Q5 (decided)

### What you can check or test now
- Read the three questions under Clarifications and answer, or say "defaults".

## Instructions

- I1 · earlier this session — "All I want is a file should contain the content section before we do any graph or any search that's all I want"
- I2 · earlier this session — "The contents section should be predictable, deterministic syntax, which should never change so that even a hook can update it."
- I3 · earlier this session — "Always firing models can hallucinate and forget sometimes."
- I4 · earlier this session — "If a hook fails for whatever reason, then the fallback will be a cheap model called Haiku, which does this updating. Or we may even defer it until the next time when the file is read, and we can mark the content as stale so that the model simply falls back."
- I5 · earlier this session — "I need a detection mechanism which tells whether a file may be stale or not otherwise these mechanisms will fail and we end up consuming more tokens than the normal procedure."
- I6 · earlier this session — "make sure that adding no new component overwrites or undermines the A skills hooks or its statuses they should fire independently of whether I have added a new skill or a new package or whatever"
- I7 · 2026-12-03 13:27 — "I would say we should catch failures in this, maybe reading or some syntax is broken or whatever. In that case, we hand the task to the lightweight, cheap model, which can do a one-time repair job of repairing the content so that from next time onwards, the hook keeps on firing."

## Clarifications

### Q1 · 2026-12-03 13:27 · open
**Question:** For which files does a hook create the first block?
**What this is about:** R4, where a block first appears.
**Why it comes up:** you want a file to have its contents "before we do any graph or any search".
**Options:**
- Only files the agent edited this turn that are 300 lines or more — every change is one the agent already made; a big file nobody edits never gets a block.
- Also the first time a big file is read — the block is there before the first search, but a read-only investigation changes a file (and your git status).
- A one-time command that blocks every big file in the project — complete, but a large diff across the project at once.
**Suggested:** the first option — it touches only files already in play; the others can be added later.
**To change it later:** small — one condition in hooks/contents-stop.sh.
**Answer:** 

### Q2 · 2026-12-03 13:27 · open
**Question:** How does the script find the definitions in a file?
**What this is about:** R1 and R3, the extractor.
**Why it comes up:** the block must be exact, and languages differ.
**Options:**
- Simple per-language patterns in the script — no new dependency, covers ordinary code, misses unusual syntax (those files go to the cheap-model rung).
- Use universal-ctags when installed, patterns otherwise — exact for many languages, but an external tool the user may not have, and two code paths.
- Patterns only for now, ctags noted as a later option — same as the first, with the door left open.
**Suggested:** the first option — keeps the plugin free of other tools, as you asked.
**To change it later:** significant — the extractor is the core of the generator.
**Answer:** 

### Q3 · 2026-12-03 13:27 · open
**Question:** When does the cheap model get involved?
**What this is about:** R6, the failure ladder.
**Why it comes up:** you asked for a one-time cheap-model repair when the update fails.
**Options:**
- Only when the script cannot list any definitions in a supported file of 300+ lines (unusual syntax). Malformed blocks are fixed by the script itself, invariant failures are restored and marked stale (the model cannot fix a bug in the script) — the model is used where it can actually help, and its output is checked.
- On every failure of any kind — the model sees more cases but cannot fix an unreadable file or a script bug, and costs more.
- Never in version 1, stale marker only — cheapest and simplest, but the unusual-syntax files never get a block.
**Suggested:** the first option, because the cheap model helps only where the script cannot read the structure.
**To change it later:** small — one condition in hooks/contents-stop.sh.
**Answer:** 

### Q4 · 2026-12-03 13:27 · decided
**Question:** Does the cheap model write the block?
**What this is about:** R6.
**Why it comes up:** you want a repair by the cheap model and a block that never changes shape.
**Options:**
- The model types the block — fast to build, but it can change the syntax or invent names.
- The model only lists definition names, the script validates them and writes the block — the syntax stays fixed; the model cannot change it.
**Decided:** the model only lists names, one per line; each must be a plain identifier that appears in the file as a whole word, at most 200 of them; the script sorts them by first appearance and writes the block, marked "by: model". Anything else is rejected and the file is marked stale.
**What it changes for you:** no block ever contains model-written syntax or an invented name.
**To change it later:** small.

### Q5 · 2026-12-03 13:27 · decided
**Question:** Fixed settings
**What this is about:** R1 to R6.
**Why it comes up:** they have to be something, and a wrong value is cheap to change.
**Options:**
- Fixed in the script as named values at its top.
- Settings in project.md — more to maintain.
**Decided:** at the top of hooks/contents.sh: block at the top of the file (after a shebang, encoding line or BOM); 300 lines to create a block; 2 levels (a class and its methods); files over 1 MB skipped; no line numbers; at most 3 repairs a session; one repair attempt per file per session.
**What it changes for you:** nothing to configure; one place to change.
**To change it later:** small.

## Context
- Constitution: the file is the blank template, no project rules yet. The session rules bind this work: do what was asked, code_scope, nothing silent, done means proven, write less code.
- Decisions and lessons: none logged for this area. Known failures: F-20261203-01 (this feature's design was first proposed the wrong way round). The global pattern store was not searched for this plan.

## Report

### What was asked
Maintain a deterministic contents block in big code files with hooks, check for staleness, and route failures to a checked one-time repair by a cheap model, then to a stale marker. The earlier "who writes it" question is settled: a script, never the agent and never the model.

### What exists today
- Edited files are already recorded per session: hooks/monitor.sh:23-25 appends each Edit/Write/MultiEdit/NotebookEdit path to /tmp/a-skill-files-<session>.
- The cheap model runs headlessly in hooks/analyse.sh:184 (`claude --model haiku --max-turns 24 --print ... -p`), using the program path saved in the learning folder (hooks/start.sh:36-37, read at hooks/analyse.sh:33-34) and a one-at-a-time lock (hooks/analyse.sh:26-27).
- Hook input is parsed with shell builtins (hooks/monitor.sh:7-12, hooks/instincts.sh:10) and a PreToolUse hook can add text to the model (hooks/instincts.sh:22).
- hooks/hooks.json registers SessionStart, UserPromptSubmit, Stop (turnend.sh), PostToolUse and PreToolUse; the guard tests/check_skill.sh:49 validates it.
- Nothing writes into user source files today.

### Assessment
Sound, with one weight on it: the whole design rests on a hook rewriting a file the agent also edits. The checks that make this safe are cheap: replace only between two marker lines, prove the rest of the file is byte-identical, write through a temporary file, give up if the file changed during the write. A model is never in the path unless the script cannot read the structure. The unverified part is how the Edit tool reacts to a changed file; the cost is at worst one extra re-read.

### Instruction check
- I1 honoured: blocks exist before the agent searches a file it edited (Q1 decides whether also on first read).
- I2 and I3 honoured: fixed syntax; no model in the normal path.
- I4 honoured: failure ladder with the cheap model, validated, then stale.
- I5 honoured: R5 compares the block against the file on every read, and the Stop step checks every edited file.
- I6 honoured: no dependency on any other plugin; own switch.
- I7 honoured by R6 and Q3, with one reading to confirm: "repairing the content" is taken as "listing the definitions the script could not", since a model cannot fix an unreadable file or a bug in the script.

### Solution quality
Robust for the normal path (deterministic, idempotent, reversible). The model rung is a fallback with a hard validation, which a well-run team would also keep narrow.

### Alternatives
| Option | What it costs |
| --- | --- |
| Chosen: generated block in the file, kept by hooks | Edits user files (git noise only when structure changes); one new script plus three hooks |
| Do less: no block; hint text only when a big file is read in full | No file edits and no syntax risk; but the agent has no map, so it still scans |
| A separate index file per source file (outside the code) | No edits to user code; but the agent needs an extra read, and the index can drift from the file |
| ctags for names (Q2) | Exact for many languages; adds an external tool and a second path |

I lean to the chosen option: it is what you asked for, and the checks bound its risk.

### Reuse candidates
| Need | Candidate (path:symbol) | Match | Decision |
| --- | --- | --- | --- |
| record edited files this session | hooks/monitor.sh:23 | exact | read the same /tmp/a-skill-files-<session>; write nothing new |
| parse hook input | hooks/monitor.sh:7-12, hooks/instincts.sh:10 | pattern | follow |
| run the cheap model headlessly | hooks/analyse.sh:184, claude-path (hooks/start.sh:36) | close | same call shape, read-only tool list, output parsed and checked |
| one run at a time | hooks/analyse.sh:26-27 (mkdir lock) | pattern | follow |
| JSON-escape text | hooks/learn-lib.sh:21 learn_esc | exact | source it |
| a switch | hooks/learn-lib.sh:13-18 learn_init (the `off` file) | close | its own `contents-off` file in the same folder; learning's switch does not turn this off |
| find definitions, write the block | none | none | new: hooks/contents.sh |
| test style | tests/breakdown-fixtures.sh | pattern | follow |

### Proposed change

**2.1 · The generator, hooks/contents.sh (build, L)** Needs: nothing.
1. Definition finder for .py, .ts, .tsx, .js, .jsx, .mjs, .cs: top-level names and one level of members. Files: hooks/contents.sh. Check: fixture files per language give the expected name list.
2. The block: fixed format below, a signature of the name list, safe placement (after shebang, encoding line, BOM; newline style kept). Check: writing twice changes nothing, including the modified time.
3. Safe write: temporary file, remove the block from before and after and require the rest identical, rename into place, give up if the file changed meanwhile. Check: a deliberately corrupting write is rejected and the original is restored byte for byte.
4. Skips with a reason: unsupported, binary, over 1 MB, not UTF-8, outside code_scope, in not_targets, contents-off present. Check: each prints `n/a: <reason>` and leaves the file untouched.
5. Malformed block (a start marker without an end, two blocks, hand-edited lines): remove every stray block and regenerate; otherwise report stale. Also a `strip` command that removes all blocks (the undo). Check: fixtures for each case and for strip.

**2.2 · The hooks, hooks/contents-stop.sh and hooks/contents-read.sh (build, L)** Needs: 2.1.
1. Stop: read the edited-files list, run the generator's check, rewrite only stale ones (create a block for edited files of 300+ lines), remember which files were handled. Check: a fake session with three edited files updates exactly the stale ones.
2. Stop output: one line to the user: `The A Skill: contents updated: main.py (+2)`; or `contents not updated: <file> (<reason>); the agent will use search`. Check: the line text for success, skip and failure.
3. PreToolUse on Read: for a file that has a block, refresh it first when stale; for a stale or failed file add one line telling the agent to use normal search. Check: stale block is refreshed before the read returns; fresh block prints nothing.
4. Register Stop and PreToolUse (matcher Read) in hooks/hooks.json. Check: hooks.json valid; the guard passes.

**2.3 · The cheap-model repair, hooks/contents-repair.sh (build, L)** Needs: 2.2.
1. Trigger: a supported file of 300+ lines with no definitions found, session count below 3, program found. Check: not triggered for malformed blocks, small files, a missing program.
2. Call the cheap model headlessly with the Read tool only, ask for one name per line, with a timeout and a lock. Check: a stub program in the tests returns a fixed answer.
3. Validate (plain identifiers, found in the file as whole words, at most 200), then call the generator to write the block marked "by: model"; any failure marks the file stale and shows a line. Check: a stub that returns prose, a missing name, a duplicate and 500 names is rejected each time.
4. One real run on a fixture file; record the cost. Check: the cost is reported, and below $0.02 (Open goal).

**2.4 · Tests and docs** Needs: 2.1 to 2.3.
1. tests/contents-fixtures.sh covers R1 to R7 (built alongside the items above). Check: runs green.
2. README entries and folder tree for the four new files; the skill guard and the three earlier suites pass. Check: the project check command passes.

The block format (fixed; the prefix is `#` for .py and `//` for the others):
```
# >>> A-SKILL-CONTENTS v1: definitions in this file. Find one by searching for its name; if it is missing, search the file. Generated, do not edit.
# updated: 2026-12-03 13:05 | defs: 31 | sig: 9f3a1c2e | by: script
# create_app
#   include_routers
#   lifespan
# users_router
# <<< A-SKILL-CONTENTS
```

Build order: 2.1 first (everything uses it), then 2.2, then 2.3 (it is called from 2.2's Stop script), then 2.4 finishes. Nothing can be built at the same time without sharing a file. Riskiest step: 2.1 step 3, the safe write.

### Impact
- Edited user files change by one block, only when their structure changes; handled by writing nothing when the signature is unchanged. The user's git diff shows the block.
- The Edit tool may refuse the next edit of a file the hook changed after the agent's last Read (UNVERIFIED); accepted: one re-read. The Stop update runs after the turn, not after each edit, to keep this rare.
- A model call sends the file's text to the model service through the user's own Claude login, as any session does; limited to unusual-syntax files, 3 a session. Cost UNMEASURED until 2.3 step 4.
- Two sessions editing one file: the write gives up if the file changed meanwhile; the next Stop retries.
- Mirrors and generated copies: not_targets and code_scope walls stop a block going into them.
- Reversible: `strip` removes every block; the contents-off file stops all hooks at once.
- /tmp files (stale list, handled list, repair count) are per session and disposable.

### Verification
- R1, R2 → fixtures: two writes, byte comparison outside the block, CRLF/BOM/shebang cases, injected corruption.
- R3 → fixtures: unsupported, binary, 2 MB, non-UTF-8, outside code_scope, in not_targets, switch on.
- R4 → a fake session store with three files: only stale ones are rewritten; the user line.
- R5 → a stale block is fresh before the read; a fresh one prints nothing.
- R6 → stub-program tests for each rung; a real cheap-model run once.
- R7 → no reference to any other plugin (searched); a missing program ends at stale with a line.
- R8, R9 → the project check command.
- Owner checks (what the agent cannot run) are listed below.

### Owner checks
- [ ] In a live Claude Code session, edit a 300+ line Python or TypeScript file; at the end of the turn the line appears, and the next edit of that file works (or needs one re-read).
- [ ] Confirm the Stop line shows in the VS Code panel (the docs do not say).
- [ ] Read the first real repair's cost.

### After the change, when the user will see something
At the end of a turn: `The A Skill: contents updated: main.py (+2)`. A failure reads `The A Skill: contents not updated: main.py (<reason>); the agent will use search`. The block is the first lines of the file.

### Requirements
- Block grammar: exactly the five line types above; a start marker needs its end marker; anything else is malformed, handled by 2.1 step 5, and shown if it cannot be.
- Stale list: /tmp/a-skill-contents-stale-<session>, one path per line; missing or empty means nothing is stale.
- The cheap model's answer: one identifier per line and nothing else; any other shape is rejected, shown, and the file is marked stale.
- Generator exit codes: 0 fresh or written, 1 stale, 2 skipped (reason on the output), 3 error (file restored).

### Decisions needed
Q1 (where the first block is created), Q2 (how definitions are found), Q3 (when the cheap model is used).

## Items

### 2.1 · The generator (build, L)
Phase: Start · Pointer: 0/5 · Last done: none · Next: after approval, step 1 · Result: pending

### 2.2 · The hooks (build, L)
Phase: Start · Pointer: 0/4 · Last done: none · Next: after 2.1 · Result: pending

### 2.3 · The cheap-model repair (build, L)
Phase: Start · Pointer: 0/4 · Last done: none · Next: after 2.2 · Result: pending

### 2.4 · Tests and docs (build, L)
Phase: Start · Pointer: 0/2 · Last done: none · Next: after 2.3 · Result: pending

## Event log (technical, in order, append-only)

- E1 · 2026-12-03 13:27 — User asked: "I would say we should catch failures in this, maybe reading or some syntax is broken or whatever. In that case, we hand the task to the lightweight, cheap model, which can do a one-time repair job of repairing the content so that from next time onwards, the hook keeps on firing."
- E2 · 2026-12-03 13:27 — Opened hooks/monitor.sh:1-45 (the edited-files store at line 23), hooks/analyse.sh (headless model call at line 184, lock at 26-27, program path at 33-34), hooks/start.sh:36-37, hooks/instincts.sh:10-22, hooks/hooks.json (events), tests/check_skill.sh:49. Searched the repository for consumers of hooks.json and of /tmp/a-skill-files: none beyond the above.
- E3 · 2026-12-03 13:27 — Created .a/project.md and the missing records from their templates (this was the first plan in the project).
- E4 · 2026-12-03 13:27 — The /a:review premise check was not run as a separate fresh review: three scope questions are open and the full review is due after they are answered.

## Current state

Phase Clarify. The plan is written; nothing is built. Read the Plan head and Clarifications Q1 to Q3. Working tree has the earlier uncommitted work (breakdown and end-of-turn hooks). Next: the user answers Q1 to Q3 and approves with /a:build or in words.
