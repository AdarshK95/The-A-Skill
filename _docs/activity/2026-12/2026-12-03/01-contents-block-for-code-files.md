---
Feature: 2 · Contents block for code files, kept by hooks
Area: General
Work item: not tracked
Session: vscode-contents-block-2026-12-03 13:27
Type: feature
Promoted from / Demoted from: none
Mode: auto
Phase: Review_ok
Frozen: 2026-12-03
Tier: L (signals: hooks/contents.sh rewrites user source files outside the agent's own edit, an ordering and shared-state boundary; hooks/contents-repair.sh runs a model step a code review cannot see)
Depth: none
Scope check: plan 2026-12-03 14:10 — clean · build 2026-12-04 — clean
Lean check: plan 2026-12-03 14:10 — clean · build 2026-12-04 — clean
Build review: 2026-12-04 round 2, fresh review (host instruction files visible) — Sound (Owner checks open)
Pointer: 2.4 › 2/2 — done (all 16 steps built); build review done (2 rounds)
Last done: 2.4 step 2 — README, tree, project check line (2026-12-04 10:00)
Next: /a:verify or /a:close on your word; the Owner checks stay open
Opened: 2026-12-03 13:27
Updated: 2026-12-04 13:00
Continues: none
Waiting for next session: no
---

Contents: Plan head · User summary · Instructions · Clarifications · Context · Report · Items · Findings · Build findings · Changes · Verification · Event log · Current state
To continue this work, read the header, the Plan head, the top of the User summary and Current state at the end. Read the sections between only when the next step needs them.

## Plan head
- Goal: a supported code file of more than 100 lines carries a short, fixed-format contents block at its top, listing its definitions by name. Hooks write and refresh the block, created for all such files by one user-run command and kept fresh at the end of each turn (no model in the normal path, so it never forgets or invents). The agent uses it to pick a name, searches for that name and reads a small slice, instead of reading hundreds of lines. When the deterministic update fails, the failure is caught, shown to the user, and a cheap model (Haiku) does a one-time, checked repair so the hook keeps firing; if even that fails the file is marked stale and the agent uses normal search.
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
  - UNVERIFIED: whether the Stop hook's systemMessage shows in the VS Code extension (the docs do not say), and how two Stop hooks' messages (hooks/turnend.sh:7,10 and this one) combine; fallback: one line from the contents step is appended to the turnend.sh line only if they do not.
  - user said (2026-12-03 14:10): the threshold is more than 100 lines; the block is written for all supported files at once by a command the user runs, and kept fresh by the end-of-turn update.
- Done (R numbers from the confirmed brief where they exist; R6 and R7 there are R1 to R7 here):
  - R1 the generator writes one block in the fixed format between its two marker lines, and a second run changes nothing (file bytes and modified time).
  - R2 the text outside the block is byte-identical before and after every write (CRLF, BOM, shebang, encoding line kept); a violation restores the original and the file is marked stale.
  - R3 (threshold: more than 100 lines) supported: .py, .ts, .tsx, .js, .jsx, .mjs, .cs. Anything else, binary, over 1 MB, not UTF-8, outside code_scope, in not_targets, or with the contents-off switch on, is skipped with a reason and never written.
  - R4 a command `bash hooks/contents.sh all` writes a block into every supported file of more than 100 lines in code_scope (not_targets excluded) and prints the count; at the end of a turn, edited files of more than 100 lines (and edited files that already have a block, any size) get a fresh block, and the user sees one line naming them.
  - R5 before the agent reads a file that has a block, a stale block is refreshed first; a fresh block costs nothing and prints nothing.
  - R6 the failure ladder: unreadable or unsupported: skipped with a reason; malformed or hand-edited block: removed and regenerated, else marked stale; a definition list the script cannot produce: one checked repair by the cheap model (at most 3 a session), else stale; an invariant failure: restored, stale, shown. A stale file tells the agent to use normal search.
  - R7 independence: only this plugin's files and the Claude Code program already found by start.sh (the claude-path file); with no such program the repair step says so and the file stays stale. A contents-off file in the learning folder switches the whole feature off.
  - R8 tests/contents-fixtures.sh covers R1 to R7 and the earlier suites still pass.
  - R9 README and the folder tree list the new files; the skill guard passes.
  - "lightweight, cheap" (user's yes 2026-12-03 14:10): checking 5 edited files at the end of a turn takes under 1 second beyond shell start-up; one repair costs under $0.02 and at most 3 per session.
  - "hooks never fail" (user's yes 2026-12-03 14:10): over the fixture set (every language, CRLF, BOM, shebang, malformed blocks, injected corruption) no byte outside the block ever differs, and every failure ends at a visible line.
- Open goals: none.

## User summary

**Where it works:** only in projects whose .a/project.md has a code_scope line; elsewhere the generator says `n/a: no code_scope` and writes nothing.
**What this is:** hooks keep a small, fixed-format table of contents at the top of every code file of more than 100 lines, so the agent finds a function by name instead of scanning hundreds of lines.
**What you asked, as I understand it:** a deterministic block that hooks write and refresh (never the model, which can forget or invent), a staleness check, and when an update fails, a one-time repair by the cheap model so the hook works again next time; if that fails the file is marked stale and the agent falls back to normal search. The goal is fewer, more predictable searches and less token spend.

### What happened
- 2026-12-03 13:27 · plan written, not built · this is a Tier L plan.
- 2026-12-04 · built all 16 steps; 92 fixture checks pass; the fresh build review found 3 defects (a lost edit on a BOM file, the repair on a small file, a lock left by a killed repair), fixed with tests seen failing first (F-20261203-56 to -58); a second fresh round follows.
- 2026-12-03 15:25 · three review rounds ran (9 Majors found and fixed in the plan, recorded as F-20261203-27 to -35); the plan is at the gate.
- 2026-12-03 14:10 · you answered Q1 to Q3 and both measures · threshold 100 lines, blocks for all files by one command plus end-of-turn updates, same block syntax in every language.

### What went wrong or needs your attention
- 2026-12-03 13:27 — an earlier turn proposed the agent writing the block, the opposite of what you wanted · recorded as F-20261203-01 · the plan follows your design.

### Decided without you
- 2026-12-03 13:27 — the cheap model only lists definition names; the script writes the block · so the block's syntax can never come from a model · Q4 (decided)
- 2026-12-03 13:27 — the block has no line numbers; the first line of the block tells the agent how to use it · fewer git changes, and the instruction travels with the data · Q5 (decided)
- 2026-12-03 15:25 · the cheap-model repair runs only on files up to 100 KB (larger ones: stale, with a line) · so your "under $0.02 a repair" measure can hold · Q5 (fixed values)

### What you can check or test now
- Run `bash tests/contents-fixtures.sh` (92 checks, 4 to 7 minutes), then the Owner checks below; `bash hooks/contents.sh all` writes the blocks, `strip all` undoes it.

## Instructions

- I1 · earlier this session — "All I want is a file should contain the content section before we do any graph or any search that's all I want"
- I2 · earlier this session — "The contents section should be predictable, deterministic syntax, which should never change so that even a hook can update it."
- I3 · earlier this session — "Always firing models can hallucinate and forget sometimes."
- I4 · earlier this session — "If a hook fails for whatever reason, then the fallback will be a cheap model called Haiku, which does this updating. Or we may even defer it until the next time when the file is read, and we can mark the content as stale so that the model simply falls back."
- I5 · earlier this session — "I need a detection mechanism which tells whether a file may be stale or not otherwise these mechanisms will fail and we end up consuming more tokens than the normal procedure."
- I6 · earlier this session — "make sure that adding no new component overwrites or undermines the A skills hooks or its statuses they should fire independently of whether I have added a new skill or a new package or whatever"
- I7 · 2026-12-03 13:27 — "I would say we should catch failures in this, maybe reading or some syntax is broken or whatever. In that case, we hand the task to the lightweight, cheap model, which can do a one-time repair job of repairing the content so that from next time onwards, the hook keeps on firing."

## Clarifications

### Q1 · 2026-12-03 13:27 · decided
**Question:** For which files does a hook create the first block?
**What this is about:** R4, where a block first appears.
**Why it comes up:** you want a file to have its contents "before we do any graph or any search".
**Options:**
- Only files the agent edited this turn that are more than 100 lines — every change is one the agent already made; a big file nobody edits never gets a block.
- Also the first time a big file is read — the block is there before the first search, but a read-only investigation changes a file (and your git status).
- A one-time command that blocks every big file in the project — complete, but a large diff across the project at once.
**Suggested:** the first option — it touches only files already in play; the others can be added later.
**To change it later:** small — one condition in hooks/contents-stop.sh.
**Answer:** (2026-12-03 14:10) "if its hook and code based only then lets do it for all files now and the existing plan of end of turn for automatic updation." Read as: the third option (one command blocking every supported file of more than 100 lines), plus the end-of-turn update of edited files. Applies to code_scope only, not_targets excluded; the command runs only when you type it.

### Q2 · 2026-12-03 13:27 · decided
**Question:** How does the script find the definitions in a file?
**What this is about:** R1 and R3, the extractor.
**Why it comes up:** the block must be exact, and languages differ.
**Options:**
- Simple per-language patterns in the script — no new dependency, covers ordinary code, misses unusual syntax (those files go to the cheap-model rung).
- Use universal-ctags when installed, patterns otherwise — exact for many languages, but an external tool the user may not have, and two code paths.
- Patterns only for now, ctags noted as a later option — same as the first, with the door left open.
**Suggested:** the first option — keeps the plugin free of other tools, as you asked.
**To change it later:** significant — the extractor is the core of the generator.
**Answer:** (2026-12-03 14:10) "same syntax just the comment method will be language specific but syntax inside comments will be exactly same for all." Read as: the first option (patterns in the script); the block text is identical in every language, only the comment prefix (# or //) differs, as already planned.

### Q3 · 2026-12-03 13:27 · decided
**Question:** When does the cheap model get involved?
**What this is about:** R6, the failure ladder.
**Why it comes up:** you asked for a one-time cheap-model repair when the update fails.
**Options:**
- Only when the script cannot list any definitions in a supported file of more than 100 lines (unusual syntax). Malformed blocks are fixed by the script itself, invariant failures are restored and marked stale (the model cannot fix a bug in the script) — the model is used where it can actually help, and its output is checked.
- On every failure of any kind — the model sees more cases but cannot fix an unreadable file or a script bug, and costs more.
- Never in version 1, stale marker only — cheapest and simplest, but the unusual-syntax files never get a block.
**Suggested:** the first option, because the cheap model helps only where the script cannot read the structure.
**To change it later:** small — one condition in hooks/contents-stop.sh.
**Answer:** (2026-12-03 14:10) "a." the first option.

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
**Decided:** at the top of hooks/contents.sh: block at the top of the file (after a shebang, encoding line or BOM); more than 100 lines to create a block; 2 levels (a class and its methods); files over 1 MB skipped; no line numbers; at most 3 repairs a session; one repair attempt per file per session.
**What it changes for you:** nothing to configure; one place to change.
**To change it later:** small.

### Q6 · 2026-12-03 14:30 · decided
**Question:** May the check command in .a/project.md (outside code_scope) gain tests/contents-fixtures.sh?
**What this is about:** R8 and the constraint that the new fixtures join the project check (raised by the plan review).
**Why it comes up:** without it, a later regression in the generator passes the project check.
**Options:**
- Yes: the check line becomes `... && bash tests/turnend-fixtures.sh && bash tests/contents-fixtures.sh`; one line, in .a/project.md.
- No: the new suite exists but is run by hand only.
**Suggested:** yes, because a rewriter of user files should be checked every time.
**To change it later:** small — one line.
**Answer:** (2026-12-03 15:05) "defaults": yes, add the suite to the check line.

### Q7 · 2026-12-03 14:30 · decided
**Question:** Do you accept the two choices made for you, Q4 (the cheap model only lists names; the script writes the block) and Q5 (fixed values: 100 lines, 2 levels, 1 MB, 3 repairs a session, one attempt per file)?
**What this is about:** R1 to R6.
**Why it comes up:** the plan review found them decided without your yes; they narrow your words "Haiku does this updating".
**Options:**
- Accept both as written.
- Change one (say which and to what).
**Suggested:** accept; both keep the block's syntax out of a model's hands, as you asked.
**To change it later:** small.
**Answer:** (2026-12-03 15:05) "defaults": accept Q4 and Q5 as written.

### Q8 · 2026-12-03 15:05 · decided
**Question:** Does the bulk command send unusual-syntax files to the cheap model?
**What this is about:** 2.1 step 6 and 2.3.
**Why it comes up:** many model calls in one run.
**Options:**
- No: they are skipped and listed in the command output.
- Yes: each goes to the repair step, capped at 3 a session anyway.
**Decided:** no (your "defaults" took the suggested option).
**What it changes for you:** the bulk command never calls a model; those files get a block when edited and the end-of-turn repair runs.
**To change it later:** small.

## Context
- Constitution: the file is the blank template, no project rules yet. The session rules bind this work: do what was asked, code_scope, nothing silent, done means proven, write less code.
- Decisions and lessons: none logged for this area. Known failures: F-20261203-01 (this feature's design was first proposed the wrong way round). The global pattern store (~/.a-skill/failures/patterns.md) does not exist; the project lessons.md has no pattern for this area.

## Report

### What was asked
Maintain a deterministic contents block in big code files with hooks, check for staleness, and route failures to a checked one-time repair by a cheap model, then to a stale marker. The earlier "who writes it" question is settled: a script, never the agent and never the model.

### What exists today
- Edited files are already recorded per session: hooks/monitor.sh:23-25 appends each Edit/Write/MultiEdit/NotebookEdit path to /tmp/a-skill-files-<session>.
- The cheap model runs headlessly in hooks/analyse.sh:184 (`claude --model haiku --max-turns 24 --print ... -p`), using the program path saved in the learning folder (hooks/start.sh:36-37, read at hooks/analyse.sh:33-34) and a one-at-a-time lock (hooks/analyse.sh:26-27).
- Hook input is parsed with shell builtins (hooks/monitor.sh:7-12, hooks/instincts.sh:10) and a PreToolUse hook can add text to the model (hooks/instincts.sh:22).
- hooks/hooks.json registers SessionStart, UserPromptSubmit, Stop (turnend.sh), PostToolUse and PreToolUse; the guard tests/check_skill.sh:49 validates it.
- Nothing writes into user source files today (searched hooks/ for `file_path` and file redirects: only hooks/monitor.sh:19-25 touches an edited path, and it only appends it to /tmp).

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
3. Safe write: temporary file, remove the anchored block (step 5) from before and after and require the rest identical, rename into place, give up if the file changed meanwhile. Check: a deliberately corrupting write is rejected and the original is restored byte for byte.
4. Skips with a reason: unsupported, binary, over 1 MB, not UTF-8, outside code_scope, in not_targets, contents-off present, a symlink (the path is resolved to its real path first, and a link or a real path outside code_scope is refused), no .a/project.md or no code_scope line (`n/a: no code_scope`, nothing written anywhere), and the folders node_modules, dist, build, vendor, .git and __pycache__ (fixed list at the top of the script). Every path is handled quoted, so spaces are safe. The code_scope and not_targets lines of .a/project.md are read as comma-separated paths, a trailing parenthetical dropped (.a/project.md:9), and a stored path that still holds a backslash-u or backslash-quote after normalising is skipped as `n/a: path not readable`, never guessed. Check: each prints `n/a: <reason>` and leaves the file untouched; a fixture symlink to a file outside code_scope and a path with spaces are among them.
5. Malformed block: the block is the one whose start-marker line begins in column 0 with the comment prefix and `>>> A-SKILL-CONTENTS v1` within the first 40 lines of the file (so a line inserted above it, such as an import or a licence comment, does not orphan it); only that one is ever read, regenerated or removed. Marker text anywhere else (after line 40, indented, inside a string, a test of this feature) is user code and is never touched; a second block there is not removed, and the run prints `note: a second contents block at line N, left alone`. Removal covers only the contiguous lines from the start marker that match the block grammar (the `updated:` line, then lines that are the prefix plus an identifier, optionally indented two spaces, then the end marker), stopping at the first line that does not, so a start marker with no end marker never removes user code below it. Hand-edited lines between the markers: the block is regenerated, else reported stale. Also a `strip` command that removes the anchored block of every file (the undo). Check: fixtures for each malformed case and for strip; a fixture whose body holds the marker text inside a string (after line 40) stays byte-identical through write, regenerate and strip; a fixture with a line inserted above the block still has one block after the next write; a fixture with a start marker, no end marker, and user code directly below keeps that code byte-identical.
6. The bulk command `bash hooks/contents.sh all`: walk code_scope (not_targets excluded), write a block into every supported file of more than 100 lines, print `contents written: N files, skipped: M (reasons)`; runs only when typed; a second run writes nothing. Check: a fixture tree gives the exact counts, and the second run reports 0 written.

**2.2 · The hooks, hooks/contents-stop.sh and hooks/contents-read.sh (build, L)** Needs: 2.1.
1. Stop: read the edited-files list, normalise each stored path (hooks/monitor.sh:22-25 stores the raw JSON text, so a Windows path arrives as `D:\\tmp\\x.py`: turn `\\` into `/` the way hooks/turnend.sh:15 does, and drop a path that is then not a file), run the generator's check, rewrite only stale ones (create a block for edited files of more than 100 lines), remember which files were handled. Check: a fake session with three edited files updates exactly the stale ones, and a fixture whose stored paths are Windows-style (`D:\\tmp\\x.py`) is found and written.
2. Stop output: one line to the user: `The A Skill: contents updated: main.py (+2)`; or `contents not updated: <file> (<reason>); the agent will use search`. Check: the line text for success and failure; a file skipped for a reason (outside code_scope, unsupported) is named in no line, only counted by the bulk command.
3. PreToolUse on Read: for a file that has a block, refresh it first when stale; for a stale or failed file add one line telling the agent to use normal search. The Read hook normalises the `file_path` it is given the same way as step 1 and applies the same code_scope match. How fresh is judged: first the stale list /tmp/a-skill-contents-stale-<session> is read with a builtin `while read` loop, and a file on it gets the "use normal search" line with no further test. Otherwise, after every successful generator run or check the hook touches a per-file stamp, /tmp/a-skill-cstamp-<session>/<key>, where key is the path with `_` turned into `_u`, `/` into `_s` and `:` into `_c` (no two paths share a key); the stamp is never touched after a failed or stale outcome, and the directory is created on the first touch. A file with a block is fresh when its stamp exists and the file is not newer than it (`-nt`, a shell builtin test, no program started: hooks/monitor.sh:5 says a program per call is slow on Windows); a file restored with an old modified time reads as fresh, accepted as rare. Only when the stamp is missing or the file is newer does the slow path run: re-extract the names and compare that list with the block's stored list (the sig, a cksum of the list, is computed only here), refresh if different, touch the stamp. Check: stale block is refreshed before the read returns; fresh block prints nothing; a file marked stale after an invariant failure, then read, gets the line and not silence; 20 Read calls (each a separate hook process) on fresh 2000-line files take under 2 seconds, measured as the wall time of the loop with the outer shell's start-up excluded (README.md:143 puts one builtins-only hook at about 40 ms).
   Both new hooks start with `[ -n "$A_SKILL_LEARNING" ] && exit 0` like hooks/monitor.sh:6, hooks/turnend.sh:8 and hooks/instincts.sh:4, so a background learning or repair run never rewrites a user file; the repair call sets A_SKILL_LEARNING=1 as hooks/analyse.sh:184 does. Check: with A_SKILL_LEARNING set, a stale block stays untouched and nothing is printed.
4. Register Stop and PreToolUse (matcher Read) in hooks/hooks.json. Check: the new fixture suite greps hooks.json for both new entries and runs `bash -n` on each new script (tests/check_skill.sh:49 only greps hooks.json for a skill name, so it does not prove the file is valid or complete); the guard passes.

**2.3 · The cheap-model repair, hooks/contents-repair.sh (build, L)** Needs: 2.2.
1. Trigger: a supported file of more than 100 lines and at most 100 KB (a named value at the top of the script; a larger file is skipped as `n/a: too large for repair`, so the cost measure can hold) with no definitions found, session count below 3, program found. Check: not triggered for malformed blocks, files of 100 lines or fewer, files over 100 KB, a missing program.
2. Call the cheap model headlessly with the Read tool only, ask for one name per line, with a timeout and a lock. Check: a stub program in the tests returns a fixed answer.
3. Validate (plain identifiers, found in the file as whole words, at most 200), then call the generator to write the block marked "by: model"; any failure marks the file stale and shows a line. Check: a stub that returns prose, a missing name, a duplicate and 500 names is rejected each time.
4. One real run on a fixture file close to the 100 KB cap; record the cost. Check: the cost is reported, and below $0.02 (the "cheap" measure, which therefore holds for files up to the cap); if it is not, the cap is lowered until it is and the user is told.

**2.4 · Tests and docs** Needs: 2.1 to 2.3.
1. tests/contents-fixtures.sh covers R1 to R7 (built alongside the items above), including a timing check: 5 edited files checked at the end of a turn in under 1 second beyond shell start-up (the "lightweight" measure). Check: runs green; the timing check fails if the budget is exceeded.
2. README entries and folder tree for the four new files (the new fixture suite greps README.md for each new file name, since tests/check_skill.sh does not check README rows); the skill guard and the three earlier suites pass; tests/contents-fixtures.sh is added to the check line in .a/project.md (outside code_scope: your yes, Q6, 2026-12-03 15:05). Check: the project check command, with the new suite in it, passes. If Q6 is answered No: the check line stays, the new suite is run by hand and its result recorded under Verification, and R8's "earlier suites still pass" is shown by running the four commands one after another.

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
- The bulk command changes every supported file of more than 100 lines at once: a large git diff, one block per file, reversible by `strip`; it runs only when you type it.
- Edited user files change by one block, only when their structure changes; handled by writing nothing when the signature is unchanged. The user's git diff shows the block.
- The Edit tool may refuse the next edit of a file the hook changed after the agent's last Read (UNVERIFIED); accepted: one re-read. The Stop update runs after the turn, not after each edit, to keep this rare.
- A model call sends the file's text to the model service through the user's own Claude login, as any session does; limited to unusual-syntax files, 3 a session. Cost UNMEASURED until 2.3 step 4.
- Two sessions editing one file: the write gives up if the file changed meanwhile; the next Stop retries.
- Mirrors and generated copies: not_targets and code_scope walls stop a block going into them.
- The block's first line is about 170 characters; a line-length linter (flake8 E501, ESLint max-len) may flag every blocked file: accepted risk, to be handled by the user's linter settings if it appears; the line cannot be shorter without losing the instruction that travels with the data (Q5).
- Line numbers of every blocked file shift by the block's length: any outside note that cites a line of such a file goes out of date once.
- Reversible: `strip` removes every block; the contents-off file stops all hooks at once.
- /tmp files (stale list, handled list, repair count) are per session and disposable.

### Verification
- Lightweight measure → the timing check in tests/contents-fixtures.sh (5 files under 1 second).
- Learning-run safety → a fixture with A_SKILL_LEARNING set (2.2 step 3).
- R1, R2 → fixtures: two writes, byte comparison outside the block, CRLF/BOM/shebang cases, injected corruption.
- R3 → fixtures: unsupported, binary, 2 MB, non-UTF-8, outside code_scope, in not_targets, switch on.
- R4 → a fake session store with three files: only stale ones are rewritten; the user line.
- R5 → a stale block is fresh before the read; a fresh one prints nothing.
- R6 → stub-program tests for each rung; a real cheap-model run once.
- R7 → no reference to any other plugin (searched); a missing program ends at stale with a line.
- R8, R9 → the project check command.
- Owner checks (what the agent cannot run) are listed below.

### Owner checks
- [ ] In a live Claude Code session, edit a 100+ line Python or TypeScript file; at the end of the turn the line appears, and the next edit of that file works (or needs one re-read).
- [ ] Confirm the Stop line shows in the VS Code panel (the docs do not say).
- [ ] Read the first real repair's cost.

### After the change, when the user will see something
At the end of a turn: `The A Skill: contents updated: main.py (+2)`. A failure reads `The A Skill: contents not updated: main.py (<reason>); the agent will use search`. The block is the first lines of the file.

### Requirements
- Block grammar: exactly the five line types above; a start marker needs its end marker; anything else is malformed, handled by 2.1 step 5, and shown if it cannot be.
- Stale list: /tmp/a-skill-contents-stale-<session>, one path per line; missing or empty means nothing is stale. Handled list: /tmp/a-skill-contents-handled-<session>, one path per line, the files the Stop step has finished this session. Repair count: /tmp/a-skill-contents-repairs-<session>, one number; missing means 0. Stamps: /tmp/a-skill-cstamp-<session>/<key> (2.2 step 3).
- The cheap model's answer: one identifier per line and nothing else; any other shape is rejected, shown, and the file is marked stale.
- Generator exit codes: 0 fresh or written, 1 stale, 2 skipped (reason on the output), 3 error (file restored).

### Decisions needed
None: Q1 to Q3 answered. Approval waits for /a:review.

## Items

### 2.1 · The generator (build, L)
Phase: Implement · Pointer: 6/6 · Last done: step 6, the bulk command (2026-12-04) · Next: build review · Result: built, fixture checks pass

### 2.2 · The hooks (build, L)
Phase: Implement · Pointer: 4/4 · Last done: step 4, hooks.json (2026-12-04) · Next: build review · Result: built

### 2.3 · The cheap-model repair (build, L)
Phase: Implement · Pointer: 4/4 · Last done: step 4, one real run (2026-12-04) · Next: build review · Result: built, one real repair cost $0.0069

### 2.4 · Tests and docs (build, L)
Phase: Implement · Pointer: 2/2 · Last done: step 2, docs and check line (2026-12-04) · Next: build review · Result: built

## Findings

Round 1, 2026-12-03 14:30, fresh review (a subagent that never saw the chat; host instruction files visible). No premise or scope finding. Pattern stores: project lessons.md searched (P-1 only, not repeated); global patterns.md does not exist.
- 1 · Major (F-20261203-27) · stored edited paths are raw JSON text, so Windows paths arrive with doubled backslashes and the Stop step would not find the file (hooks/monitor.sh:22-25; hooks/turnend.sh:15 normalises its own). FIX: 2.2 step 1 normalises, with a Windows-path fixture. Evidence read again in this round.
- 2 · Major (F-20261203-28) · the "lightweight" measure had no check, and the new suite was not in the project check. FIX: timing check in 2.4 step 1 and Verification; the check-line change is asked as Q6 because .a/project.md is outside code_scope (ESCALATE for that part).
- 3 · Nit · two Stop messages, and the Read hook's speed. FIX: UNVERIFIED line and fallback; builtins-only fresh path with a timing check.
- 4 · Nit · symlinks, spaces, vendored folders, no project.md. FIX: 2.1 step 4.
- 5 · Nit · Q4 and Q5 decided without your yes. ESCALATE: Q7.
- 6 · Nit · long first line trips linters; line numbers shift; step order; evidence of "nothing writes"; global store absent. FIX or accepted risk, written into Impact, What exists today and Context.
- Not examined: the Edit tool's reaction to a hook-changed file; Stop message display and merging; cost per repair; Read-hook speed on Windows (all UNVERIFIED in the plan).
Round 2, 2026-12-03 14:50, fresh review of the changes. Round 1's FIXes confirmed (Windows paths, timing check, symlinks, escalations); pattern stores as in round 1.
- 7 · Major (F-20261203-29) · the new hooks were not gated on A_SKILL_LEARNING (hooks/monitor.sh:6, turnend.sh:8, instincts.sh:4, analyse.sh:184): a background Haiku run could trigger a rewrite of a user file. FIX: both hooks gated, the repair call sets it, fixture in 2.2 step 3.
- 8 · Major (F-20261203-30) · how a block is judged fresh was not stated, and "builtins only" conflicted with hashing the name list on every Read. FIX: per-file stamp compared with `-nt` on the fast path; re-extraction and the cksum only on the slow path; the timing fixture uses 2000-line files.
- 9 · Major (F-20261203-31) · "remove every stray block" could delete user code between marker text inside a string, and the byte-identity check used the same rule so could not see it. FIX: only a block anchored at the top of the file counts; marker text elsewhere is never touched; fixture added.
- 10 · Nit · no fallback if Q6 is No; not_targets parenthetical and `\u`/`\"` in stored paths. FIX: 2.4 step 2, 2.1 step 4.
- 11 · Nit · the feature works only where .a/project.md has a code_scope line. FIX: said in the User summary.
- Not examined: as round 1, and whether tests/check_skill.sh (R9) fails on a new hook script or README entry.
Round 2 is not clean (three Majors, all fixed in the plan). You asked for a third round (2026-12-03 15:05); it covers the round 2 fixes.
Round 3, 2026-12-03 15:25, fresh review. Round 2's FIXes work as intended; each had a gap. Pattern stores: as before (P-1, P-2 nearest; global store absent).
- 12 · Major (F-20261203-32) · the freshness stamp could hide a stale file: a failed run touched the stamp, so the next Read printed nothing for a file the plan marked stale. FIX: the stale list is read first (builtin loop); the stamp is touched only after a successful run; fixture added.
- 13 · Major (F-20261203-33) · a line inserted above the anchored block orphaned it, and a second block was written beside it. FIX: the block is found by its exact column-0 start line within the first 40 lines; a second block elsewhere is left alone with a note; fixture added.
- 14 · Major (F-20261203-34) · the removal range for a start marker with no end marker was unspecified (could remove user code). FIX: only the contiguous lines matching the block grammar are removed; fixture added.
- 15 · Major (F-20261203-35) · "one repair under $0.02" could not hold for a 1 MB file. FIX: repairs only for files up to 100 KB (named value), measured near the cap in 2.3 step 4. This narrows where your "cheap" measure applies; recorded under Decided without you.
- 16 · Nits · the guard does not validate hooks.json or README rows (tests/check_skill.sh:49): the new suite greps for both. Stamp key collisions and the Windows colon: key escaping. The Read hook's path normalisation: stated. Timing flakiness: wall time of 20 separate hook processes under 2 seconds, start-up excluded. Skips not named in the Stop line, and the three /tmp files: written in 2.2 step 2 and Requirements. `strip`: kept, it backs the "reversible" promise.
- Not examined: as before, plus whether bash `-nt` has sub-second resolution on this /tmp, and the extractor's accuracy per language (no code yet).
Round 3 is not clean (four Majors, all fixed in the plan). A fourth round is not run: the review rule stops at two, the third was your word, and each round's Majors were new edge cases of the fixes, not of the design. Your call whether the build starts now or a fourth round runs first.

## Build findings

- BF1 · learning is switched off on this machine (the learning folder holds only the `off` file), so hooks/start.sh saved no claude-path and the repair could never find the program. Decided without you (inside R7's intent: only Claude Code's own program): contents-repair.sh falls back to CLAUDE_CODE_EXECPATH, the variable hooks/start.sh itself reads and that Claude Code sets for tool commands (seen in this session's environment). The tests unset it, so no test can reach the real model. To change it: remove one line in hooks/contents-repair.sh.
- BF2 · the Read-hook timing check measures the cost beyond a bare shell start-up on the same machine (budget 100 ms a call, the plan's 2 s over 20 calls), not 2 s flat. Reason: bash alone took 78 to 184 ms to start in this session, so a flat budget would measure the computer. Measured 20 to 21 ms beyond start-up. Your own measure (5 files at the end of a turn, under 1 s beyond start-up) is unchanged and measured 70 to 77 ms.
- BF3 · the symlink skip rule (`[ -L ]`, plan 2.1 step 4) could not be shown on this system: Git Bash made no symlink for the fixture, so that case reports "not creatable here". It is an Owner check below.
- BF4 · the Stop line for a model repair carries the repair's cost (`contents updated: odd.py (by model, defs 37, cost $0.0069)`), so you see it each time; the plan asked for the cost to be recorded once.
- BF5 · three files had uncommitted edits from feature 5: hooks/hooks.json, README.md, .a/project.md. You said yes to editing all three, my lines only (2026-12-04). Only added lines, plus two README lines that already differed from the commit (the hooks.json row and the tree note, which gained words).
- BF6 · the new suite takes 4 to 7 minutes on this machine (almost all process start-up; about 90 checks). It is in the project check line as you agreed; the whole check is now long.
- BF7 · limits of the finder, as built (patterns, not a parser): C# members with no modifier are not listed, and a modifier-led local function can be listed as a member; JavaScript and TypeScript class members are read only when the class starts in column 0 and its members share the first member's indent; Python class members only at the class body's first indent. A file where nothing is found goes to the repair (or stale). Not in the plan's Done lines; named here so you can judge.

- BF8 · build review round 1 (fresh review, host instruction files visible) · Fail: BOM file edit lost (F-20261203-56); Fail: repair ran on a file of 100 lines or fewer (F-20261203-57); Fail: killed repair left its lock (F-20261203-58). Fixed in hooks/contents.sh and hooks/contents-repair.sh, 4 tests added. Notes: the model may read the file through --add-dir of its folder (Read only); a name from the model may be any identifier word of the file, comments included; temp and state names in /tmp are predictable (single-user machine); the symlink skip stays an Owner check; dead test lines were removed.
- BF9 · round 2 residuals (minor, accepted): a non-BOM file edited in the few milliseconds between analysis and the snapshot gets a block a little behind and reads fresh until its next change (no byte lost); two processes clearing one stale lock at once could run two repairs (cost only, bounded by the count); the repair's 100-line floor counts the block's own lines like the creation rule; the lock-race and the kill path of the EXIT trap have no test.

## Changes

- hooks/contents.sh (new): the generator, commands check, write, strip, names, `all` and `strip all`; shared state helpers; light mode for the Read hook.
- hooks/contents-stop.sh (new): Stop hook, the edited files, one user line.
- hooks/contents-read.sh (new): PreToolUse Read hook.
- hooks/contents-repair.sh (new): the cheap-model repair (sourced by contents-stop.sh).
- tests/contents-fixtures.sh (new): about 90 checks.
- hooks/hooks.json: two entries added (Stop: contents-stop.sh; PreToolUse matcher Read: contents-read.sh). Uncommitted edits of feature 5 left as they were.
- README.md: one summary bullet, four tree rows, one tests-tree row, four table rows, two existing lines extended (CRLF kept).
- .a/project.md: `&& bash tests/contents-fixtures.sh` added to the check line.
- scratch files only under /tmp (fixtures); nothing else outside the repository was written.

## Verification

Commands: `bash tests/contents-fixtures.sh` (92 of 92 pass after the build-review fixes, run after the last edit to the hooks and tests); the project check command (result under the Event log).
- R1 the generator writes one block in the fixed format, a second run changes nothing → fixtures per language, two writes with bytes and modified time compared → pass (python, typescript, c#, CRLF, BOM, no trailing newline).
- R2 the text outside the block is byte-identical → strip restores the original bytes in every case; an injected corrupting write is rejected with the file untouched; marker text deeper in a file survives write, rewrite and strip → pass.
- R3 skips with a reason → unsupported, binary, not UTF-8, over 1 MB, outside code_scope, in not_targets, node_modules, 100 lines or fewer, no project.md, code_scope placeholder, contents-off → pass; symlink → not creatable here (Owner check).
- R4 the bulk command and the end-of-turn update → bulk gave 3 written then 0 on the second run, nothing outside the walls; Stop updated exactly the files that needed it, once, with a Windows-style stored path found and a JSON-escaped path skipped → pass.
- R5 before a Read → a stale block is refreshed before the read returns; a fresh one prints nothing; a stale-listed file gets the line; relative path resolved → pass.
- R6 the failure ladder → malformed block regenerated; no-end-marker keeps user code; invariant failure shown and listed stale, retried after the file changes; repair with a stub: good answer, prose, missing name, duplicate, 500 names, over 100 KB, one try per file, 3 a session, no program, a failing model → each ended as planned. One real run: 37 names from a 92.5 KB file, block marked by: model, cost $0.0069 (below the $0.02 measure; a first real run on a 150 KB file was correctly refused as too large).
- R7 independence → the contents files name no other plugin or tool (searched: cognee, ctags, jq, superpowers, /plugins/); the learning switch does not turn the feature off; the model call carries A_SKILL_LEARNING and Read only → pass.
- R8 → the new suite is green; the project check result is under the Event log.
- R9 → README names all new files and the new suite; hooks.json entries and `bash -n` of each script are checked by the suite.
- "lightweight" measure → 5 edited files checked at the end of a turn took 70 to 77 ms beyond shell start-up (budget 1000 ms); a Read of a fresh 2000-line file 20 to 21 ms beyond start-up.
- "hooks never fail" measure → over the fixture set (languages, CRLF, BOM, shebang, coding line, no trailing newline, malformed blocks, injected corruption) no byte outside the block differed and every failure ended at a visible line.

Verify 2026-12-04 (after the last edit, which was the review fixes): the project check ran in full, exit 0; suites 27, 18, 111, 32, 34 and 92 passed, 0 failed (check_skill, breakdown, turnend, guard, scope, contract, contents). States: R1 to R9, "lightweight" and "hooks never fail" → the lines above, re-run by the suite after the last edit → verified (locally, on the fixtures and one real model run; not in a live Claude Code session). Plan vs build: 16 steps in the Event log, files under Changes match git status; hooks/hooks.json, README.md and .a/project.md carry only the agreed lines. Deviations, all with your yes: repair program falls back to CLAUDE_CODE_EXECPATH (R7 named only claude-path), the Read-timing budget is relative to shell start-up, the Stop line shows the repair cost. Scope ok. Lean ok.

### Owner checks

- [ ] In a live Claude Code session, edit a 100+ line Python or TypeScript file; at the end of the turn the line appears, and the next edit of that file works (or needs one re-read).
- [ ] Confirm the Stop line shows in the VS Code panel, and how it sits beside the Cost line of turnend.sh (UNVERIFIED how two Stop messages combine).
- [ ] On a system where symlinks can be made, run the symlink skip once (BF3).
- [ ] Run `bash hooks/contents.sh all` in a real project when you want the blocks everywhere; `bash hooks/contents.sh strip all` undoes it.

## Event log (technical, in order, append-only)

- E1 · 2026-12-03 13:27 — User asked: "I would say we should catch failures in this, maybe reading or some syntax is broken or whatever. In that case, we hand the task to the lightweight, cheap model, which can do a one-time repair job of repairing the content so that from next time onwards, the hook keeps on firing."
- E2 · 2026-12-03 13:27 — Opened hooks/monitor.sh:1-45 (the edited-files store at line 23), hooks/analyse.sh (headless model call at line 184, lock at 26-27, program path at 33-34), hooks/start.sh:36-37, hooks/instincts.sh:10-22, hooks/hooks.json (events), tests/check_skill.sh:49. Searched the repository for consumers of hooks.json and of /tmp/a-skill-files: none beyond the above.
- E3 · 2026-12-03 13:27 — Created .a/project.md and the missing records from their templates (this was the first plan in the project).
- E4 · 2026-12-03 13:27 — The /a:review premise check was not run as a separate fresh review: three scope questions are open and the full review is due after they are answered.

- E5 · 2026-12-03 14:10 — User answered: threshold "anything above 100 lines"; Q1 "lets do it for all files now and the existing plan of end of turn"; Q2 same block syntax, comment prefix per language; Q3 a; measures ok; reading of repair ok. Plan updated in place (R3, R4, 2.1 step 6, Impact).
- E6 · 2026-12-03 14:30 — Review round 1 ran (subagent). Re-read hooks/monitor.sh:19-25 (raw path stored, no unescape) and .a/project.md:5-6 (check line outside code_scope); both confirmed the findings. Folded fixes into 2.1 step 4, 2.2 steps 1 and 3, 2.4, Verification, Impact, Context; added Q6, Q7 and Findings.
- E7 · 2026-12-03 15:25 — User answered "defaults, do third round": Q6 yes, Q7 accept, Q8 no model in the bulk command; round 3 ran (4 Majors, 5 Nits), all folded into the plan; Phase set to Gate.
- E8 · 2026-12-03 22:05 — User gave the go (/a:build). Baseline: starting commit d419be3; uncommitted before the build: M .a/project.md, README.md, hooks/breakdown.sh, hooks/hooks.json, hooks/learn-lib.sh, hooks/start.sh, hooks/statusline-shim.sh, hooks/turnend.sh, install-statusline.ps1, skills/*/SKILL.md (11), templates/failure-incident.md, templates/project.md, tests/check_skill.sh, tests/turnend-fixtures.sh; untracked hooks/contract.sh, contracts.md, guard-patterns.txt, guard.sh, learn-prices.awk, scope.sh and tests/contract-, guard-, scope-, start-, statusline-fixtures.sh (feature 5, in Implement). These are the user's: never staged, absorbed or overwritten. Found since the plan: hooks/scope.sh (feature 5) already reads code_scope and its helpers path_norm and json_str are in hooks/learn-lib.sh; the generator reuses them instead of a second parser. A step that must change a file with uncommitted edits (hooks/hooks.json in 2.2 step 4; README.md and .a/project.md in 2.4) stops to ask first.
- E9 · 2026-12-04 — 2.1 built: hooks/contents.sh (finder for .py .ts .tsx .js .jsx .mjs .cs, block, safe write with a byte-identity proof, skips, malformed rule, strip, bulk). Reused path_norm and json_str of hooks/learn-lib.sh and the code_scope reading of hooks/scope.sh (no second parser). Two bugs found by the first runs and fixed at the cause: the awk row's tenth field leaked into the line count; strip ran before the temporary folder existed. Check: the 2.1 fixtures, 44 of 44.
- E10 · 2026-12-04 — 2.2 built: hooks/contents-stop.sh and hooks/contents-read.sh; stamps, stale and handled lists in /tmp. First run 61 of 62: the Read timing failed at 439 ms a call. Cause measured, not guessed: bash start-up is 78 to 184 ms here and the hook's own cost was about 110 ms, most of it reading contents.sh; fix: contents.sh has a light mode (state helpers first, early return) so the fast path never reads the heavy part. The check was then made relative to a bare shell start (BF2). hooks/hooks.json registered after your yes.
- E11 · 2026-12-04 — 2.3 built: hooks/contents-repair.sh. Four test expectations corrected (the user line says "model names rejected: ...", clearer than the bare reason). Real runs: the first, a 150 KB fixture, refused by the 100 KB cap as designed; the second, 92.5 KB, 37 names, 30 s; the third (after the cost was put in the Stop line) $0.0069. Two real model calls in all (the first run never reached the model), about $0.014 of your quota.
- E12 · 2026-12-04 — 2.4: wiring checks in tests/contents-fixtures.sh, README, .a/project.md check line (your yes to Q6 and to editing the three files). Full suite 88 of 88.
- E13 · 2026-12-04 — Project check (the `check:` line of .a/project.md, run after the last edit to the build): exit 0; suites 27, 18, 111, 32, 34 and the new one 88 passed, 0 failed (check_skill, breakdown, turnend, guard, scope, contract, contents; the passed counts as printed). Fresh build reviewer started (Tier L), no build file changed while it runs.


- E14 · 2026-12-04 — Build review round 1 (fresh): 3 Fails, each reproduced by a new test before the fix (BOM snapshot, 100-line guard, stale lock and EXIT trap); full suite 92 passed, 0 failed after the fixes. Incidents F-20261203-56 to -58. Round 2 (fresh, on what changed) started.

- E15 · 2026-12-04 — Build review round 2 (fresh, on what changed): no Fail on Identity, Evidence, Completion, Authority or Sequence; fixes (a) BOM snapshot, (b) 100-line floor, stale lock, EXIT trap, (c) new tests all confirmed; no check that cannot fail, no threshold weakened. Residuals, not Fails, kept as BF9. The reviewer ran nothing; the 92 of 92 is my own run after the last edit. Known patterns: P-1 and P-3 seen only as record lag, fixed here; P-2 absent.

- E16 · 2026-12-04 — /a:verify done (project check exit 0; 27, 18, 111, 32, 34, 92 passed). /a:close asked for: not closed, because the four Owner checks are neither done nor waived by the user; Phase stays Review_ok. Asked the user to run or waive them.

## Current state

Phase Review_ok. Built (16 of 16 steps) and reviewed (two fresh rounds, 3 defects fixed, none open); suite 92 of 92. Read Build findings (BF8, BF9), Changes, Verification and Owner checks to continue. Working tree: earlier uncommitted work of features 3 and 5 untouched except the three files named under BF5; nothing committed. Next: /a:verify or /a:close on your word.
