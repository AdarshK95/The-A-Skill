---
Feature: 5 · Destructive-command guard, code_scope check and skill contracts (three hooks adopted from gstack)
Area: General
Work item: not tracked
Session: claude-code-5-guard-scope-contracts-2026-12-03 19:13
Type: feature
Promoted from / Demoted from: none
Mode: /a:plan
Phase: Closed
Frozen: 03 Dec 26
Tier: L (signals: permission decisions on every Bash, PowerShell and edit call: a permission boundary, hooks/hooks.json PreToolUse; and a Stop hook that can block the model's stop: a behaviour a code review cannot see)
Depth: none
Scope check: plan 03 Dec 26 — clean · build 03 Dec 26 — clean
Lean check: plan 03 Dec 26 — clean · build 03 Dec 26 — clean (helpers shared, D3)
Build review: Sound once fixed (Owner checks open), 03 Dec 26, 10:39 PM, round 2, fresh review
Pointer: closed
Last done: /a:close (04 Dec 26, 10:37 AM)
Next: none (follow-up work starts a new feature with Continues: #5)
Opened: 03 Dec 26, 07:13 PM
Updated: 04 Dec 26, 10:37 AM
Continues: none
Waiting for next session: no
---

Contents: Plan head · User summary · Instructions · Clarifications · Context · Report · Items · Findings · Decisions · Build findings · Changes · Verification · Build review · Event log · Current state
Closed record; follow-up work starts a new feature with Continues: #5

## Plan head
- Goal: three hooks that stop the agent from doing silent damage or silently skipping a skill's required output: (R1) a destructive Bash, PowerShell or Monitor command asks you first (amended 03 Dec 26, 09:53 PM, I10); (R2) an edit outside .a/project.md's code_scope asks you first; (R3) a skill that stops without its required output is blocked once in that turn, each contract set by you, per tool: block, allow in this turn only, or allow always (Q8); (R4) every time one of these hooks acts, it prints one visible line saying what it did, so nothing it does goes unnoticed; (R5) a broken hooks.json, which would switch all of them off, fails the project check.
- Constraints: our own patterns, not gstack's code (user said, I2); code_scope outside → ask, not deny (user said, I3); contracts: allow per tool, allow always, block, allow in this turn only (user said, I3, I5; how each works: Q8); every hook action prints a line, including allowed always (off), block and the quiet cases (user said, I4); Bash builtins only on the per-tool-call path, as monitor.sh (project rule: hooks/monitor.sh header, Windows speed); code_scope: hooks, skills, templates, tests, README.md, install.ps1, install-statusline.ps1, learning.ps1, .claude-plugin (project rule); check: bash tests/check_skill.sh && bash tests/breakdown-fixtures.sh && bash tests/turnend-fixtures.sh (project rule); hooks/session.md and hooks/turn.md are frozen (project rule: tests/check_skill.sh:9 and :169).
- Non-goals: a security boundary (Bash or PowerShell can still write files outside code_scope; a command built at run time can pass the guard); gstack's /freeze command; changing turnend.sh's cost line; the skill-text adoptions (plan B: items 4–8 of the gstack comparison); measuring rootcause (item 10).
- Assumptions: (a) a PreToolUse hook's permissionDecision "ask" shows Claude Code's own permission prompt with the reason, and its systemMessage is shown to you — unverified: taken from gstack's careful hook (hookSpecificOutput nesting), not from Claude Code's docs; 5.1 step 2 reads the docs first, and a live run is an Owner check; (b) a Stop hook's {"decision":"block","reason":…} makes the model continue, and the next stop carries stop_hook_active: true — unverified here, checked live (Owner check); (c) the turn's start in the transcript is the last "type":"user" line carrying "origin":{"kind":"human"} — verified in this session's transcript (7 such lines, one per user message; skill bodies carry "isMeta":true and agent reports "kind":"peer"); the fixtures in 5.3 step 3 use those three shapes; (d) in a headless run (claude -p) an "ask" cannot be answered — unverified; R1 and R2 then say so in the line (Owner check).
- Done: R1 → tests/guard-fixtures.sh: each destructive pattern (bash and PowerShell, inside a chain) returns ask with its line; scratch paths and harmless commands do not ask; R2 → tests/scope-fixtures.sh: outside → ask with line; inside → nothing; docs folder → nothing; unset code_scope → one notice line per session; R3 → tests/contract-fixtures.sh: a missing output blocks once, the second stop passes with its line; allow in this turn only and allow always print their line and never block; R4 → every fixture above asserts the printed line text; R5 → tests/check_skill.sh checks hooks/hooks.json's structure (bash only) and fails on an unbalanced bracket, a missing or extra comma, or a hooks/*.sh it names that does not exist; plus the project check passes and one live run in Claude Code shows each line (Owner check).
- Open goals: none

## User summary

**What this is:** three safety hooks for the A Skill: ask before destructive commands, ask before edits outside the allowed folders, and stop a skill that skips its required output, each printing a line when it acts.
**What you asked, as I understand it:** plan A from the gstack comparison (items 1, 2, 3), with our own guard patterns, code_scope set to ask, contracts with your four modes (allow per tool, allow always, block, allow in this turn only), and a visible line every time a hook acts, so nothing happens silently. It is for: no irreversible command or out-of-scope edit without your yes, and no skipped review step without you seeing it.

### What happened
- 03 Dec 26, 07:13 PM · plan — read the hooks this runs beside (monitor.sh, instincts.sh, turnend.sh, learn-lib.sh, hooks.json), the project settings and a real transcript; wrote this plan · waiting on five questions, then your approval
- 03 Dec 26, 08:20 PM · plan reviewed three times by fresh reviewers (premise, full, fixes); every finding fixed or answered by you; contracts now also see a command you type yourself · ready for your approval

### Decided without you
- 03 Dec 26, 07:13 PM — the guard and the scope check are two separate scripts, not one · each tool call starts only one of them anyway (their tool matchers do not overlap), and they can be built and tested apart · say "one script" to change it · Q7

## Instructions

- I1 · 03 Dec 26 (time not recorded) — "tell me what things we are adopting and where they will be put and what are you going to put"
- I2 · 03 Dec 26 (time not recorded) — "1. implement distructive command , 2,3, ok, ... 5. ok, ... 7. 8 ok, ... 10 ok"
- I3 · 03 Dec 26 (time not recorded) — "no seperate /build-check it should be first step of the build review not seperate and if the agnet has already done that then ignore, skip 9. code scope ask. contract allow per tool allow, allow alaways and block and allow in this turn only. split ok"
- I4 · 03 Dec 26 (time not recorded) — "yes thats it, plan A but make sure in every contract execution a line is printed by the hook saying waht was done even for allow always or block or the silent tools that may go unnoticed"
- I5 · 03 Dec 26, 07:30 PM — "contract allow per tool allow, allow alaways and block and allow in this turn only. every contract execution a line is printed by the hook saying waht was done even for allow always or block or the silent tools that may go unnoticed." (in reply to the premise review's question on the contract settings)
- I6 · 03 Dec 26, 07:40 PM — "yes, defaults" (Q8 yes; Q2–Q6 the suggested options)
- I7 · 03 Dec 26, 08:13 PM — "yes keep Q5 ask" (in reply to gate decision D: Q5 best-effort and Q6 three test scripts; A, B and C not yet answered)
- I8 · 03 Dec 26, 08:17 PM — answers to the gate questions: Split: "Keep together"; Typed skill: "Allow transcript reads"; JSON check: "Bash-only check (Recommended)"
- I9 · 03 Dec 26, 09:09 PM — "a" (5.4: add on top of the uncommitted edits in README.md and tests/check_skill.sh; leave them as they are, stage nothing)
- I10 · 03 Dec 26, 09:53 PM — "ok" (to Q9, read as the suggested option A: the guard also watches the Monitor tool). Amendment 03 Dec 26, 09:53 PM: R1 now reads "a destructive Bash, PowerShell or Monitor command".
- I11 · 03 Dec 26, 10:27 PM — "ok" (to Q10 and Q11, read as the suggested option A for both)
- I12 · 04 Dec 26, 10:37 AM — "waived, close it" (the four live Owner checks waived; /a:close)

## Clarifications

### Q1 · 03 Dec 26 (time not recorded) · answered
**Question:** One plan for the three hooks, or one per hook?
**What this is about:** the shape of plan A
**Why it comes up:** three deliverables (guard, scope, contracts) are more than two, so the plan skill offers a split
**Options:**
- one plan with Items — one approval, one review; items built in order
- three plans — three approvals and reviews
**Answer:** "split ok" (I3) for A = hooks 1, 2, 3 and B = skill text; "plan A" (I4). One plan with three Items and a wiring item.

### Q2 · 03 Dec 26, 07:13 PM · answered
**Question:** When exactly does each hook print its line?
**What this is about:** R4, "a line ... even for allow always or block or the silent tools that may go unnoticed"
**Why it comes up:** a line on every Bash call or every edit would print dozens of lines a turn; a line only on action could miss the quiet cases you named
**Options:**
- A (suggested): guard — a line whenever a pattern matched: "asked before <command> (<why>)" or "let through <command>: scratch path"; nothing for a command that matches no pattern. Scope — a line when it asks; one line per session when code_scope is not set ("edits are not limited"); nothing for an edit inside scope. Contracts — one line at every stop where a contract applied, listing each contract: passed, BLOCKED (what is missing), allowed this turn by you, allowed always; nothing in a turn where no A Skill stage ran.
- B: a line on every call each hook sees, also "checked, nothing to do" — nothing is ever unseen, but many lines a turn
**Suggested:** A — every action and every quiet allowance is shown, without a line per harmless command
**To change it later:** small — the line is one printf per case
**Answer:** "defaults" (I6) — option A

### Q3 · 03 Dec 26, 07:13 PM · answered
**Question:** Should an edit outside the project folder (for example a scratch script in d:/tmp, or the memory folder) also ask?
**What this is about:** R2
**Why it comes up:** code_scope lists project paths; files outside the project are outside it by definition, and agents often write helper scripts outside the project
**Options:**
- A (suggested): check only files inside the project folder; outside the project nothing asks — no prompt for scratch files; an edit to another repository goes unchecked
- B: everything outside code_scope asks, inside or outside the project — strictest; a prompt for every scratch file
**Suggested:** A — code_scope describes this project; other places are not its business
**To change it later:** small — one condition
**Answer:** "defaults" (I6) — option A

### Q4 · 03 Dec 26, 07:13 PM · answered
**Question:** Which contracts should exist at first?
**What this is about:** R3
**Why it comes up:** each contract is a check the hook can make from the transcript alone
**Options:**
- A (suggested): three — review-subagent: when /a:review ran this turn, an Agent call or the words "review not run"; build-review-fresh: when /a:build-review ran, an Agent call or the words "cold self-review" or "self-check"; work-file-written: when /a:plan, /a:rootcause, /a:build, /a:build-review, /a:verify or /a:close ran, a Write or Edit to a file under <docs>/activity/
- B: A plus reply-footer: every reply ends with the five footer lines (Decisions for you … What's next) — checks every turn, so a line every turn
**Suggested:** A — each is cheap and catches a skipped step that has happened before; the footer is visible to you already
**To change it later:** small — one line in hooks/contracts.md
**Answer:** "defaults" (I6) — option A

### Q5 · 03 Dec 26, 07:13 PM · answered
**Question:** Should an edit to .a/project.md always ask, even though .a/ was to be allowed?
**What this is about:** R2 and R3: "set only by you"
**Why it comes up:** "allow always" is set in .a/project.md (Q8); if the agent may edit that file freely, it can set it itself; this is an extra prompt beyond what you asked for
**Options:**
- A (suggested): .a/project.md always asks (with its line), whatever code_scope says; the docs folder stays allowed
- B: .a/ allowed, as first proposed — the agent can change contract settings without your yes
**Suggested:** A — it makes "set only by you" hold for edits; the cost is one prompt when the plan skill creates the file in a new project. Corrected after the full review (Findings, round 2, finding 6): Bash and PowerShell writes to the file are covered best-effort by a guard pattern (5.1 step 1); a write built at run time still passes
**To change it later:** small
**Answer:** "defaults" (I6) — option A

### Q6 · 03 Dec 26, 07:13 PM · answered
**Question:** May the build add the two new test scripts to this project's check line in .a/project.md?
**What this is about:** Constraints: the project check
**Why it comes up:** .a/project.md is outside code_scope; without the change the new fixtures run only when someone runs them
**Options:**
- A (suggested): yes — check: gains `&& bash tests/guard-fixtures.sh && bash tests/scope-fixtures.sh && bash tests/contract-fixtures.sh` (the scope fixtures got their own file after the full review, finding 5)
- B: no — run them by hand; the project check does not cover the hooks
**Suggested:** A
**To change it later:** small
**Answer:** "defaults" (I6) — option A

### Q7 · 03 Dec 26, 07:13 PM · decided
**Question:** One script for the guard and the scope check, or two?
**What this is about:** item layout
**Why it comes up:** I proposed one hooks/guard.sh earlier
**Options:**
- one script, one hooks.json entry — shared parsing; the two items share a file
- two scripts (hooks/guard.sh on Bash|PowerShell, hooks/scope.sh on Edit|Write|MultiEdit|NotebookEdit) — matchers do not overlap, so each tool call still starts one script; built and tested apart
**Decided:** two scripts — same cost per call, independent items
**What it changes for you:** nothing you see
**To change it later:** small

### Q8 · 03 Dec 26, 07:30 PM · answered
**Question:** How does each of your four contract modes work?
**What this is about:** R3, the contract settings
**Why it comes up:** the premise review found the plan had mapped I3 to block | warn | off with a fixed one-block cap; "warn" is not your word, "allow per tool" was dropped, and "allow in this turn only" was made automatic. You restated the four modes in I5.
**Options (proposed, each in your words):**
- per tool — each contract (review-subagent, build-review-fresh, work-file-written) has its own setting; one does not change another
- block — the default: a missing output blocks the stop once, naming what is missing; if it is still missing at the next stop, the turn ends and the line says so (never a loop)
- allow in this turn only — your choice for one turn: you write "allow <contract> this turn" in your message; contract.sh finds it in this turn's prompt, and that turn the contract does not block; the line says "allowed this turn by you"
- allow always — `contracts: <contract>=allow-always` in .a/project.md; it never blocks in this project; the line says "allowed always"
- no warn mode
- every contract execution prints the line, in each of these cases
**Suggested:** as above
**To change it later:** small — the modes are read from one setting and one marker
**Answer:** "yes" (I6) — the four modes as shown above

### Q9 · 03 Dec 26, 09:43 PM · answered
**Question:** Should the guard also watch the Monitor tool?
**What this is about:** R1, build review round 1 finding 5.1-2
**Why it comes up:** Monitor runs a shell command (its input has a command field), like Bash, so `Monitor({command:"rm -rf src"})` reaches no guard today; the plan named Bash and PowerShell only
**Options:**
- A (suggested): add Monitor to the guard's matcher (Bash|PowerShell|Monitor) and one fixture — the same patterns apply; no other change
- B: leave it — Monitor stays a way around the guard
**Suggested:** A
**To change it later:** small — one matcher word
**Answer:** "ok" (I10), taken as A; the reply said how to undo it

### Q10 · 03 Dec 26, 10:27 PM · answered
**Question:** Should the scope check also check an edit that lands in another A Skill project, against that project's code_scope?
**What this is about:** R2; build review round 2 (5.2 Authority)
**Why it comes up:** round 1 made the check find the project from the file (so a moved cwd cannot skip it); an edit into another repository with its own .a/project.md is then checked too, which Q3 A did not say
**Options:**
- A (suggested): yes, and the line names that project ("… in other: outside code_scope (src)")
- B: only the session's own project (from cwd); a cwd above the project skips the check again
**Suggested:** A
**To change it later:** small
**Answer:** "ok" (I11), taken as A

### Q11 · 03 Dec 26, 10:27 PM · answered
**Question:** Should a Read of skills/<skill>/SKILL.md count as that stage only when the stage that reads it as a step is running (plan reads review, build reads build-review)?
**What this is about:** R3; build review round 2 (5.3 F3); D6
**Why it comes up:** the narrowing (D6) was decided without your yes; without it, reading a skill file to edit it blocks
**Options:**
- A (suggested): keep the narrowing
- B: every Read of a skill file counts; this repository blocks when it edits its own skills
**Suggested:** A
**To change it later:** small — the reads line in hooks/contracts.md
**Answer:** "ok" (I11), taken as A

## Context

- Constitution: no rules yet (placeholders only, _docs/constitution.md).
- Decisions: none on hooks except the status-line shim (decisions.md line 18), not touched here.
- Known failures: no project lesson and no global pattern for hooks, permissions or Windows shells (searched _docs/lessons.md and ~/.a-skill/failures/patterns.md, 03 Dec 26).
- Rules in force: hooks/session.md: "If .a/project.md lists code_scope, never change a path outside it" (line 26) — today a written rule only; this plan enforces it. Per-call hooks use Bash builtins only (hooks/monitor.sh header).

## Report

### What was asked
Build items 1–3 of the gstack comparison as hooks: a destructive-command guard, a code_scope check that asks, and skill contracts you set per check, each printing a line whenever it acts. The contract modes are the user's four (I3, I5); how each works is Q8, answered (I6).

### What exists today
- hooks/hooks.json: PreToolUse runs hooks/instincts.sh for every tool (no matcher); PostToolUse runs monitor.sh and observe.sh; Stop runs turnend.sh; UserPromptSubmit runs turn.md, the context gate, phrase.sh, breakdown.sh.
- hooks/instincts.sh: adds context only (additionalContext); never a permission decision.
- hooks/monitor.sh: after an edit, records the path (file_path or notebook_path, parsed with builtins) and warns once past 20 files; nothing stops an edit outside code_scope.
- hooks/turnend.sh: prints the cost and context line as a systemMessage at every stop; never blocks.
- hooks/learn-lib.sh:learn_esc: JSON-escapes text into REPLY.
- .a/project.md is read by start.sh:64, breakdown.sh:85, analyse.sh:39, each with the same loop for the docs: line.
- Nothing asks before a destructive command; nothing checks a skill's outputs.
- Transcript (this session, read 03 Dec 26): a skill call is a tool_use with "name":"Skill","input":{"skill":"a:plan",…}; a skill can also be followed by reading its SKILL.md (build reads build-review/SKILL.md), so a contract must count both; user prompts, skill bodies and agent reports are all "type":"user" lines with a promptId; only the user's carry "origin":{"kind":"human"}; a command the user types is that human-origin line holding <command-name>/a:<name></command-name>, with no Skill tool_use after it (transcript d--Code/5bca741e…, line 717, read 03 Dec 26 with the user's leave, I8); skill bodies carry "isMeta":true and the skill's own text (for example "review not run", skills/review/SKILL.md:15).

### Assessment
Sound. All three are hooks Claude Code already supports; nothing in the skills changes. The guard is string matching: best effort, not a boundary (a command built at run time passes). The scope check sees only Edit, Write, MultiEdit and NotebookEdit; Bash writes pass. The contracts read the transcript, whose format is Claude Code's and not documented as stable: a format change makes a contract unable to see a skill, so the line then says "not checked (transcript unreadable)", never "passed". Cost: one more bash start per Bash or edit call (two today: instincts.sh and the new one) and one per stop.

### Instruction check
- I2 our own patterns — honoured (5.1, hooks/guard-patterns.txt written here).
- I3 code_scope asks — honoured (5.2); contracts: the four modes in your words — 5.3, as answered in Q8 (I6); I5 restates I3 — honoured the same way; build-check placement and item 9 — plan B, not here.
- I4 a line every time a hook acts — honoured as Q2 option A; the reading of "every" is Q2.

### Solution quality
Robust for what hooks can do: each hook fails open on input it cannot parse (a guard that blocks every call on a parse error would stop all work) and says so in its line; except the scope check on .a/project.md (Q5), which asks when unsure. A well-run team would add exactly these with fixtures for each pattern and one live run.

### Alternatives
- Do less: only the guard (5.1) — gstack measured its own guard at 98.1% of destructive commands (d:/tmp/gstack-src/gstack/README.md:12); our patterns are our own, so that figure does not carry over; scope and contracts stay written rules. Cost: skipped review steps stay possible.
- Claude Code permission rules (settings.json "ask": ["Bash(rm -rf:*)", …]) instead of a guard script — no code; but prefix rules miss chained commands (a && rm -rf b) and cannot exempt scratch paths, and print no line of ours. Lean: the script.
- Contracts in turnend.sh instead of a new Stop hook — one script per stop; but turnend.sh's job is the cost line, and a block must not stop the cost line. Lean: a separate contract.sh.

### Reuse candidates
| Need | Candidate (path:symbol) | Match | Decision |
| --- | --- | --- | --- |
| read session_id, tool_name from stdin with builtins | hooks/monitor.sh lines 7–11 | pattern | follow it for these short fields only; a string that can hold an escaped quote (the command, a path) is decoded, 5.1 step 2 |
| file_path / notebook_path from tool_input | hooks/monitor.sh lines 17–20 | pattern | follow it in scope.sh, then the path rule of turnend.sh:14 (doubled backslashes first) |
| JSON-escape the line | hooks/learn-lib.sh:learn_esc | exact | source learn-lib.sh and use it (instincts.sh does) |
| read docs: from .a/project.md | hooks/start.sh:64-65 | pattern | follow it for docs:, code_scope:, contracts: |
| once-per-session marker | hooks/monitor.sh /tmp/a-skill-warn-* files | pattern | follow it (/tmp/a-skill-scope-unset-<session>) |
| transcript path from Stop input | hooks/turnend.sh:14 | pattern | follow it |
| texts kept beside the script | hooks/monitor.md, context-gate.md | pattern | hooks/contracts.md holds the checks; guard-patterns.txt the patterns |
| fixture harness | tests/turnend-fixtures.sh ok/bad | pattern | follow it |
| a permission prompt | Claude Code's own "ask" | exact | used, not rebuilt |

### Proposed change

Items: 5.1 guard, 5.2 scope check, 5.3 contracts, 5.4 wiring and docs.

**5.1 · Destructive-command guard (L)** — Needs: nothing
1. hooks/guard-patterns.txt: one pattern per line, `<kind>|<pattern>|<why>`; bash: rm -r/-rf (not scratch), rm of an absolute or ~ path outside cwd (the hook reads cwd from its input), find -delete, rsync --delete, shred, git push -f/--force/--force-with-lease/+ref, git push --delete, git reset --hard, git checkout -f / -- <path>, git restore, git clean -f, git stash drop/clear, git branch -D, git worktree remove --force, git filter-branch, reflog expire, DROP TABLE/DATABASE, TRUNCATE, DELETE FROM without WHERE, dropdb, FLUSHALL, prisma migrate reset, terraform destroy, aws/gcloud/az … delete, kubectl delete, docker rm -f, docker system prune; PowerShell and cmd: Remove-Item/rm/ri/del/erase/rd/rmdir with -Recurse or -Force (parameter prefixes), rd /s, del /s, Format-Volume, Clear-Disk, Clear-Content, [IO.Directory]::Delete, [IO.File]::Delete, -EncodedCommand, iex, Invoke-Expression; a write to .a/project.md (a > or >> redirect, tee, sed -i, cp or mv onto it, Set-Content, Add-Content, Out-File) asks, so the contract settings stay yours (Q5). Scratch (never asks for a recursive delete): /tmp/, /var/tmp/, $TMPDIR, node_modules, dist, build, .next, .venv, __pycache__, ~/.cache; a path with .. is never scratch. Check: the fixtures in step 3 load it.
2. hooks/guard.sh. First read Claude Code's hook docs (claude-code-guide) for the PreToolUse output (permissionDecision "ask", permissionDecisionReason, systemMessage; assumption a); if they differ, stop and report before writing. Reads the command (tool_input.command) with builtins, decoding the JSON string: from its opening quote, an escaped quote is a quote, an escaped backslash a backslash, escaped n and t are whitespace, and the string ends at the first unescaped quote; splits on && || ; | and newlines, unwraps bash -c '…', pwsh/powershell -Command, cmd /c, sudo, xargs; matches each part case-insensitively against the patterns; on a match prints {"systemMessage":"The A Skill guard: asked before <command, cut to 80> (<why>)","hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"The A Skill guard: <why>"}}; scratch-only target: {"systemMessage":"The A Skill guard: let through <command>: scratch path"} and no decision; no match: no output (Q2); unparsable input: no decision, line "The A Skill guard: could not read the command; not checked". Failure cases: a pattern file missing → line "guard patterns missing; not checked", no decision.
3. tests/guard-fixtures.sh: every case fed as real JSON-escaped hook input, including a command with an escaped-quoted argument before the destructive part and a pwsh -Command with an escaped-quoted script; one case per pattern (asks), each inside a chain, in bash -c and in pwsh -Command; harmless look-alikes (git push, rm file.txt in the project, git reset --soft, Remove-Item one file, echo "rm -rf /") do not ask; scratch cases let through with their line; the printed lines asserted. Check: bash tests/guard-fixtures.sh passes; it fails if a pattern line is removed.

**5.2 · code_scope check (L)** — Needs: nothing
1. hooks/scope.sh: reads file_path or notebook_path (Edit, Write, MultiEdit, NotebookEdit), and cwd; finds the project folder (cwd up to the folder with .a/project.md); reads docs: and code_scope: there. Normalises the path as turnend.sh:14 does (doubled backslashes to / first, then single ones), then the drive letter lowercase and the project folder stripped. Outside the project → nothing (Q3 A). .a/project.md → ask (Q5 A). Under the docs folder → nothing. code_scope not set → one line per session "The A Skill scope: code_scope is not set in .a/project.md; edits are not limited", no decision. Inside one of the code_scope paths (a path prefix with a trailing /, or the exact file) → nothing. Otherwise → ask, line "The A Skill scope: asked before editing <path>: outside code_scope (<list>)". No .a/project.md → nothing. Check: step 2.
2. tests/scope-fixtures.sh: a temporary project with .a/project.md; Windows paths fed with real doubled escapes as Claude Code sends them, and POSIX paths; src-old not matching src; docs folder; .a/project.md; unset code_scope prints once per session; outside the project silent. Check: passes; fails if the prefix rule drops its trailing /.

**5.3 · Skill contracts (L)** — Needs: nothing
1. hooks/contracts.md: one line per contract, `<name>|<skills that trigger it>|<what must appear this turn>|<what the block says>` (Q4). templates/project.md gains `contracts: <name>=allow-always, …  (empty: every contract blocks)` (Q8).
2. hooks/contract.sh. First read Claude Code's hook docs (claude-code-guide) for the Stop output: decision "block", reason, stop_hook_active (assumption b); if they differ, stop and report before writing. Reads transcript_path, session_id, cwd and stop_hook_active; finds this turn's lines (from the last "type":"user" line with "origin":{"kind":"human"}, assumption c); finds the A Skill stages that ran, in three shapes: a command the user typed (the human-origin line that starts the turn holds <command-name>/a:<name></command-name>; verified in a transcript of d--Code, line 717, followed by the isMeta skill body and no Skill call), a Skill tool_use a:<name> in an assistant line, or an assistant Read tool_use of skills/<name>/SKILL.md (how /a:build runs its build review, build/SKILL.md:16); for each contract they trigger, looks for its evidence in assistant lines only (tool_use inputs and assistant text), never in user, isMeta or tool_result lines, which carry the skills' own text; an Agent call counts only when its prompt starts with the brief's first sentence ("You review a plan you did not write" for review-subagent, "You review a finished build you did not write" for build-review-fresh); reads the setting from .a/project.md (default block) and looks in that human-origin prompt only for "allow <name> this turn" (Q8), never in a peer or isMeta line. Prints one line: "The A Skill contracts: <name> passed · <name> BLOCKED: <missing> · <name> allowed this turn by you · <name> allowed always". A missing output with block and stop_hook_active false → {"decision":"block","reason":"<what is missing; produce it or say why you cannot>","systemMessage":"<the line>"}; with stop_hook_active true → no block, the line says "<name> still missing after one block; allowed this turn". No stage ran → no output (Q2). Transcript missing or unreadable → line "contracts not checked (transcript unreadable)". Check: step 3.
3. tests/contract-fixtures.sh: transcripts built from a real excerpt of this session's format (a human-origin prompt, a typed command line <command-name>/a:review</command-name> with no Skill call after it, a Skill call, the isMeta skill body containing "review not run", a peer line containing "allow review-subagent this turn", a SKILL.md Read, an Agent call with and without the brief's first sentence, an Edit under _docs/activity); the skill body's "review not run" does not pass review-subagent; an unrelated Agent call does not pass it; the peer line allows nothing; each contract passes, blocks once, passes on the second stop with its line, is allowed this turn by a prompt, is allowed always; a turn with no stage prints nothing; an older turn's Agent call does not count. Check: passes; fails if the turn boundary is moved one line.

**5.4 · Wiring and docs (M)** — Needs: 5.1, 5.2, 5.3
1. hooks/hooks.json: PreToolUse gains {"matcher":"Bash|PowerShell", guard.sh} and {"matcher":"Edit|Write|MultiEdit|NotebookEdit", scope.sh}, beside instincts.sh (unchanged); Stop gains contract.sh after turnend.sh. .a/project.md check line (Q6). tests/check_skill.sh gains a bash-only hooks.json check (I8; its rule at line 2 kept): brackets and braces balance outside strings, no comma before a closing bracket or brace, no two values without a comma between them, and each hooks/*.sh it names exists. Check: the project check passes; the new check fails on a copy of hooks.json with a comma removed.
2. README.md: Files list, folder tree and the Architecture rows for guard.sh, guard-patterns.txt, scope.sh, contract.sh, contracts.md and the three test scripts; the limits (not a security boundary; Bash writes pass the scope check; headless runs). Check: tests/check_skill.sh passes; each new file named in README (grep).

Build order: 5.1, 5.2 and 5.3 can be built at the same time (no shared file); 5.4 last (it also changes tests/check_skill.sh). Riskiest step: 5.3 step 2 (the turn boundary in the transcript: wrong, it counts an older turn's evidence or misses this one's).

### Impact
- Every Bash and PowerShell call: one more bash start (guard.sh), about 40 ms with builtins (the figure README.md:143 documents for monitor.sh, not measured here); every edit: one more (scope.sh). Accepted.
- A false "ask" interrupts you; fixtures hold harmless look-alikes, and scratch paths are exempt. A missed pattern is the same as today.
- Auto or bypass permission modes: a hook's "ask" is meant to show the prompt anyway (assumption a); a headless run cannot answer it (assumption d). Owner check.
- Stop: turnend.sh and contract.sh both run at each stop; after a block the model continues, so the cost line prints twice in that turn. Accepted; turnend.sh unchanged.
- .a/project.md always asks (Q5): the plan skill's first-run creation of it asks once.
- monitor.sh still records the edit after it runs; a denied edit (you say no) never reaches PostToolUse.
- Reversible: removing the three hooks.json entries turns everything off.

### Live facts (read at use, never stored)
| What | Command that reads it | Used at |
| --- | --- | --- |
| Claude Code's hook output fields for PreToolUse and Stop | the Claude Code hooks documentation (claude-code-guide) | 5.1 step 2, 5.3 step 2 |
| the transcript line shapes this Claude Code writes | `grep -o '"name":"Skill","input":{[^}]*}' <transcript>`; `grep -n '<command-name>/a:' <transcript>`; `grep '"type":"user"' <transcript> \| tail -3` | 5.3 steps 2–3 |
| the bash used for hooks on this machine | `bash --version` | 5.4 check |
| the plugin copy the live session loads (this checkout, D:\tmp\lean-publish, not d:\The-A-Skill) | the "Base directory for this skill:" line of any /a: skill in that session | Owner checks |

### Verification

- R1 → bash tests/guard-fixtures.sh → 111 passed, 0 failed (03 Dec 26, 10:39 PM, after the last edit); each asks case also in a chain and a nested shell; mutation (each of the 39 pattern lines removed in turn, run by the round-2 reviewer) → each removal failed a fixture → verified
- R2 → bash tests/scope-fixtures.sh → 32 passed, 0 failed (after the last edit); mutation: trailing / dropped → 2 FAIL (round 1) → verified
- R3 → bash tests/contract-fixtures.sh → 34 passed, 0 failed (after the last edit); mutation: turn start one line earlier → FAIL, n+1 → 22 FAIL, the active check off → FAIL (round-2 reviewer) → verified
- R4 → each fixture asserts the exact line text → verified
- R5 → bash tests/check_skill.sh → PASS; mutations on a copy: a comma removed, a comma added, a script renamed → each FAIL → verified
- Project check (.a/project.md check line, each part, after the last edit) → check_skill PASS, breakdown 27/27, turnend 18/18, guard 111/111, scope 32/32, contract 34/34 → verified
- Live: not run here (the running session has not reloaded hooks.json) → Owner checks

### /a:verify · 04 Dec 26, 09:19 AM
- Plan: every approved step and the round-1, round-2 and Q9 changes are in the Event log (E13–E23) and under Changes; nothing built outside them except the decided D1–D7 (Decisions) → verified
- R1 → bash tests/guard-fixtures.sh, rerun now because hooks/hooks.json changed after the last run (feature 2 added its own hooks at 09:15) → 111 passed, 0 failed; "hooks.json sends Monitor to the guard" ok → verified
- R2 → bash tests/scope-fixtures.sh → 32 passed, 0 failed (build review, 10:39 PM; hooks/scope.sh, learn-lib.sh and the fixture unchanged since, mtimes 22:25–22:26) → verified
- R3 → bash tests/contract-fixtures.sh → 34 passed, 0 failed (10:39 PM; contract.sh, contracts.md and the fixture unchanged since) → verified
- R4 → the line in every case: guard.sh:13,17 (say, ask), scope.sh:39,73,85, contract.sh:15–26,101–129; each fixture asserts the text → verified
- R5 → bash tests/check_skill.sh, rerun now on the changed hooks.json → PASS (exit 0) → verified
- Constraints: ask, never deny (no "deny" in guard.sh or scope.sh, grep); Bash builtins only in guard.sh and scope.sh (no $( command substitution outside comments, grep); hooks/session.md and turn.md untouched (git status); our own patterns (hooks/guard-patterns.txt, 70 lines) → verified
- Instructions I1–I11 and Q1–Q11 honoured as answered (Clarifications); Q9–Q11 taken as A from "ok" (I10, I11) → built as recorded, your yes on those readings is the accepted state
- Known failures: project lessons P-1 to P-3 checked by the two review rounds, symptoms fixed; no General pattern; global store missing (searched) → no open symptom
- What people see (the lines, the prompt, the block) → not looked at: the running session has not loaded the new hooks.json; stays an Owner check
- Result: every line verified except the live run (Owner checks); Phase stays Review_ok


### Owner checks
- [waived] In a live Claude Code session started with `claude --plugin-dir D:\tmp\lean-publish` (its skill base directory line names this checkout): `rm -rf somefolder` inside the project shows the prompt and the guard line.
- [waived] An edit outside code_scope shows the prompt and the scope line.
- [waived] /a:review with the subagent skipped is blocked once, with the contracts line.
- [waived] In auto mode the guard still asks (assumption a).

### After the change
You will see lines starting "The A Skill guard:", "The A Skill scope:" and "The A Skill contracts:" whenever one of them acts, and Claude Code's permission prompt before a destructive command or an edit outside code_scope.

### Requirements
| Output | Consumed by | Valid shape | When missing or malformed |
| --- | --- | --- | --- |
| guard.sh / scope.sh stdout | Claude Code PreToolUse | empty, or one JSON object with systemMessage and optionally hookSpecificOutput.permissionDecision "ask" | Claude Code ignores invalid JSON: no prompt; the fixtures parse every output |
| contract.sh stdout | Claude Code Stop | empty, or JSON with systemMessage and optionally decision "block" with reason | invalid JSON: no block, no line; fixtures parse it |
| hooks/guard-patterns.txt | guard.sh | kind\|pattern\|why per line, # comments | missing: line "guard patterns missing; not checked" |
| hooks/contracts.md | contract.sh | name\|skills\|evidence\|message per line | missing: line "contracts missing; not checked" |
| contracts: in .a/project.md | contract.sh | name=allow-always, comma separated | an unknown name or value: that contract blocks, and the line says "unknown setting <x>" |

### Decisions needed
None open (Q2–Q11 answered).
### Revision 03 Dec 26, 10:27 PM (after build review rounds 1 and 2; Q9–Q11)
- 5.1: the guard watches Bash, PowerShell and Monitor (Q9); shell keywords, grouping and wrapper options are dropped; bash -lc style nested shells and find -exec are checked; a /x word is a cmd flag only for PowerShell and cmd patterns; scratch is a temp folder's contents, ~/.cache and build output; patterns added: git checkout ., push -fu/:branch/--mirror, switch -f, branch --delete --force, pwsh -ec, copies into .a/.
- 5.2: the project is found from the file's own folders (not cwd); a project other than the session's is checked against its own code_scope and named in the line (Q10); paths are resolved first (. and .., \\?\, \\server\share, :stream, Windows trailing dots); case kept except the drive letter, names compared without case on Windows paths (D7).
- 5.3: a stage is a typed command, a Skill call (any key order) or a Read of a skill by the stage that reads it (reads| line, Q11); evidence from the agent's lines only; work-file-written needs a Write, Edit, MultiEdit or NotebookEdit path; a missing human-origin line says not checked; a misspelt contract name is named; Agent or Task; a brief quoted with >.


## Items

### 5.1 · Destructive-command guard (feature, L)
Phase: Review_ok · Pointer: 3/3 done · Last done: build review round 2 · Next: none · Result: built, fixtures 111/111, reviewed (2 rounds)

### 5.2 · code_scope check (feature, L)
Phase: Review_ok · Pointer: 2/2 done · Last done: build review round 2 · Next: none · Result: built, fixtures 32/32, reviewed (2 rounds)

### 5.3 · Skill contracts (feature, L)
Phase: Review_ok · Pointer: 3/3 done · Last done: build review round 2 · Next: none · Result: built, fixtures 34/34, reviewed (2 rounds)

### 5.4 · Wiring and docs (change, M)
Phase: Review_ok · Pointer: 2/2 done · Last done: step 2 · Next: none · Result: built, check_skill PASS (self-check)

## Findings

### Plan review round 1 · 03 Dec 26, 07:20 PM · premise only (check 0) · fresh review, host instruction files visible
1. Major — the contract modes were the planner's (block | warn | off, a fixed one-block cap) and marked as confirmed by the user; "warn" not the user's word, "allow per tool" dropped. FIX: Q8 reopened with the user's four modes (I5); warn removed; the confirmation claim removed. The user corrected the same point (I5): recorded once as F-20261203-20 (global), which covers findings 1 and 2.
2. Major — "set only by you" credited to the user (I3, I4) and used as Q5's reason. FIX: attribution removed; Q5 now says the extra prompt goes beyond the ask. Incident: F-20261203-20.
3. Nit — wrong citation for the frozen files. FIX: tests/check_skill.sh:9 and :158.
4. Nit — 98.1% given without source. FIX: attributed to gstack's own guard, with the note that it does not carry over.
Notes taken: assumptions (a) and (b) now verified from Claude Code's docs at the start of 5.1 step 2 and 5.3 step 2, before writing.
Not examined: checks 1–8 (wait for Q2–Q8); assumptions a–d against the docs.

### Plan review round 2 · 03 Dec 26, 07:48 PM · full review (checks 0–8) · fresh review, host instruction files visible
1. Major — the guard would read the command with the cut-at-next-quote pattern; an escaped quote hides the destructive part. FIX: 5.1 step 2 decodes the JSON string; fixtures feed real escaped input. F-20261203-18
2. Major — Windows paths arrive with doubled backslashes; a single replace breaks every scope match. FIX: 5.2 step 1 follows turnend.sh:14; fixtures use real doubled escapes. F-20261203-19
3. Major — assumption (c) put the turn start on lines that skill bodies and agent reports share; a peer report could also waive a contract. FIX: turn starts at the last "origin":{"kind":"human"} line (verified: 7 lines, one per user message); waivers read only from that line. F-20261203-20
4. Major — the hooks.json check could not fail. FIX: tests/check_skill.sh parses hooks.json (python, node or pwsh; none found fails) and checks each named script; new R5. F-20261203-21
5. Major — the scope fixtures could split into a file nothing runs. FIX: tests/scope-fixtures.sh always; Done R2, Verification and the Q6 check line name it. F-20261203-22
6. Major — Q5 promised "only you set it", but Bash or PowerShell could write .a/project.md unprompted. FIX: a guard pattern asks on writes to .a/project.md; Q5 now states it is best-effort. Told to the user at the gate. F-20261203-23
7. Major — evidence searched anywhere in the turn; the skill bodies contain "review not run", "self-check", "cold self-review". FIX: evidence from assistant lines only; an Agent call counts only with the brief's first sentence (also finding 11). CONTEST in part: build reading build-review/SKILL.md is the build review running (build/SKILL.md:16), so triggering build-review-fresh there is right; with assistant-only evidence the agent's own "self-check" label passes it. F-20261203-24
8. Nit — citations: frozen files at tests/check_skill.sh:9 and :169; transcript path at turnend.sh:14; 40 ms is README.md:143's documented figure. FIX.
9. Nit — Report said Q8 open. FIX.
10. Nit — "rm outside the project" needed a project root. FIX: the guard reads cwd; an absolute or ~ path outside cwd.
11. Nit — any Agent call passed review-subagent. FIX: with finding 7.
Invariants: Identity Fail → FIX: the live run names `claude --plugin-dir D:\tmp\lean-publish` and a Live facts row reads the loaded copy. Evidence Fail → FIX: findings 3, 8. Completion Fail → FIX: findings 4, 5. Authority Pass. Sequence Pass.
Not examined by the reviewer: assumptions (a), (b), (d) against Claude Code's docs (read first in 5.1 step 2 and 5.3 step 2); completeness of the pattern list.
Round 3: one fresh round on what changed (review skill: one more round after fixes to a Major).

### Plan review round 3 · 03 Dec 26, 07:52 PM · on what round 2 changed · fresh review, host instruction files visible
1. Major — a skill the user types (/a:review, /a:plan …) may start with no Skill tool_use, so the contract never fires; fixtures only use the model-called shape. ESCALATE → answered: the user allowed transcript reads (I8); the shape was read (d--Code transcript line 717: human-origin line with <command-name>/a:review</command-name>, then the isMeta body, no Skill call). FIX: 5.3 step 2 detects the typed shape; 5.3 step 3 has its fixture. F-20261203-25
2. Major (plan-mandated) — the round-2 hooks.json parse check uses python, node or pwsh, against tests/check_skill.sh:2 ("Bash and grep only"). ESCALATE → answered: bash-only structural check (I8). FIX: 5.4 step 1 and R5. F-20261203-26
3. Nit — Goal lists R1–R4, Done has R5. FIX: R5 added to the Goal.
4. Nit — Q5's suggestion and Q6's option A were changed after "defaults" (I6). Shown to the user: "yes keep Q5 ask" (I7).
Invariants: Identity Pass; Evidence Fail (finding 1); Completion Pass; Authority Fail (finding 2, finding 4); Sequence Pass.
Second full round not clean: per the review skill, no third round; a split was proposed; the user chose to keep the items together (I8). The round-3 fixes were not reviewed by a fresh reviewer; /a:build-review's fresh review (L) is the next independent look.

## Decisions

- D1 · 03 Dec 26, 08:51 PM — contract.sh also reads last_assistant_message from the Stop input for text evidence, besides the transcript · Claude Code's hook docs (code.claude.com/docs/en/hooks.md, Stop input) say the transcript is not guaranteed to hold the final message at Stop time · rejected: transcript only (misses the final reply's "review not run") · also in decisions.md
- D2 · 03 Dec 26, 08:51 PM — npx and bunx are dropped as wrappers in the guard, like sudo and env · `npx prisma migrate reset` otherwise names npx as the program and is missed · rejected: a pattern per runner · also in decisions.md
- D3 · 03 Dec 26, 08:54 PM — the JSON-string decoder and path normaliser live in hooks/learn-lib.sh (json_str, path_norm), used by guard.sh and scope.sh · one copy instead of two; learn-lib.sh is already the helper file guard.sh sources · rejected: a copy in each hook, a new helper file · also in decisions.md
- D4 · 03 Dec 26, 09:05 PM — a Read of skills/<skill>/SKILL.md counts as that stage running only when another A Skill stage started the same turn (typed or Skill call) · in this repository the skill files are read to edit them; counting every Read would block those turns; the two flows that read a skill (plan → review, build → build-review) both start with a stage · rejected: every Read counts; a fixed parent table · also in decisions.md
- D5 · 03 Dec 26, 09:05 PM — contract.sh lowercases with tr and greps without -i · Git Bash's grep 3.0 aborts on -i with -F -f (exit 134, reproduced) · rejected: grep -i per phrase (one process each) · also in decisions.md
- D6 · 03 Dec 26, 09:43 PM — revises D4: a Read of skills/<skill>/SKILL.md counts only for the stage that reads it as a step (hooks/contracts.md reads| line: plan:review, build:build-review) · D4 (any Read beside any running stage) falsely blocked a build that read a skill file to edit it (build review 5.3) · rejected: D4 as it was · also in decisions.md
- D7 · 03 Dec 26, 09:43 PM — path_norm keeps case except the drive letter, as the plan said; comparisons on drive paths ignore case · build review 5.2 Authority finding · rejected: lowercasing the whole path · also in decisions.md

## Build findings

- 5.1 · Impact's per-call cost (about 40 ms, README.md:143) does not hold on this machine: bash start alone 135 ms, guard.sh about 270 ms, monitor.sh about 220 ms per call (5 runs each, `time`, 03 Dec 26, 08:51 PM) · effect: each Bash or PowerShell call starts one more bash, about 0.27 s · proposed handling: accepted as the plan accepted the extra start; README states the measured figure · decided (no Goal, Constraint or Done change)
- 5.3 · contract.sh cost per stop: first version 2.5–3.6 s (greps on a shell variable holding the turn), a bash-string version 45–57 s (string handling on a turn of several MB), final version about 2.5 s on this session's transcript (1.3 MB+, a long turn): mostly process starts on Windows (about 10 per stop). Effect: each stop takes about 2.5 s longer in long sessions. Accepted for now; a cheaper turn scan is possible later · decided (no Goal, Constraint or Done change)
- 5.3 · grep 3.0 (Git Bash) aborts on -i -F -f together (D5); the hooks use no other grep -i -f.

## Changes

- hooks/guard-patterns.txt — new: 45 patterns (kinds del, any, out, proj, text), header documents the format
- hooks/guard.sh — new: PreToolUse guard; decodes tool_input.command, splits segments, checks patterns, ask or scratch line
- tests/guard-fixtures.sh — new: 69 cases fed as real JSON-escaped hook input
- hooks/learn-lib.sh — json_str and path_norm added (moved from guard.sh); header names guard.sh and scope.sh
- hooks/guard.sh — its own jstr and norm removed; calls json_str and path_norm
- hooks/guard.sh — round 1 fixes: keywords and wrapper options dropped, split at ( ) { }, find -exec, scratch and outside rules; Monitor: a WebSocket Monitor (no command) exits silently
- hooks/learn-lib.sh — path_norm resolves . and .., drops \\?\ and Windows trailing dots, keeps case except the drive letter; json_str returns absent for a non-string value
- hooks/scope.sh — project found from the file; resolved paths; case-insensitive compare on drive paths; relative path without cwd says so
- hooks/contract.sh, hooks/contracts.md — not-checked line without a human-origin line; write evidence from Write/Edit/MultiEdit/NotebookEdit paths only; reads| line; evidence from assistant lines only; docs trailing slash; full first line
- tests/*-fixtures.sh — round 1 and Q9 cases (guard 97, scope 29, contract 28)
- hooks/scope.sh — new: PreToolUse code_scope check; .a/project.md always asks; docs folder allowed; outside the project silent; unset code_scope once per session
- tests/scope-fixtures.sh — new: 19 cases, Windows paths with JSON-doubled backslashes
- hooks/contracts.md — new: three contracts (review-subagent, build-review-fresh, work-file-written), format documented
- templates/project.md — contracts: line added after normal_crossings
- hooks/contract.sh — new: Stop hook; turn from the last human-origin line; stages typed, called or read; evidence from agent lines and last_assistant_message; per-contract settings; one line; block once
- tests/contract-fixtures.sh — new: 20 cases on real transcript shapes
- hooks/hooks.json — PreToolUse: guard.sh (matcher Bash|PowerShell, then Bash|PowerShell|Monitor after Q9) and scope.sh (Edit|Write|MultiEdit|NotebookEdit) beside instincts.sh; Stop: contract.sh after turnend.sh
- tests/check_skill.sh — section 5 added at the end (bash-only hooks.json structure check, each named script exists); the uncommitted edits already in the file left as they were (I9)
- .a/project.md — check: gains guard-fixtures.sh, scope-fixtures.sh, contract-fixtures.sh (Q6)
- README.md — Files list and Safety hooks section, folder tree rows, Architecture rows, hooks.json descriptions; the uncommitted edits already in the file left as they were (I9)

## Verification

- R1 → bash tests/guard-fixtures.sh → 69 passed, 0 failed (03 Dec 26, after the last edit); mutation: a pattern row removed → 2 FAIL → verified
- R2 → bash tests/scope-fixtures.sh → 19 passed, 0 failed; mutation: trailing / dropped → 2 FAIL → verified
- R3 → bash tests/contract-fixtures.sh → 20 passed, 0 failed; mutation: turn start one line earlier → 1 FAIL → verified
- R4 → each fixture above asserts the exact line text (asked before, let through, scope lines, contracts lines) → verified
- R5 → bash tests/check_skill.sh → PASS; mutations on a copy: a comma removed → FAIL (two values without a comma), a comma added before ] → FAIL, a script renamed → FAIL → verified
- Project check (.a/project.md check line, each part) → check_skill PASS, breakdown 27/27, turnend 18/18, guard 69/69, scope 19/19, contract 20/20 → verified
- On this session's own transcript, contract.sh printed "work-file-written passed" for the typed /a:build → built (a live stop, not a fixture)

### Owner checks
- [waived] Live: a destructive command, an edit outside code_scope and an /a:review without its subagent each show their line and their prompt or block, in a session started with claude --plugin-dir D:\tmp\lean-publish
- [waived] Live: in auto mode the guard still shows the prompt

## Build review

### Round 1 · 03 Dec 26, 09:43 PM · fresh review per item (5.1, 5.2, 5.3 at L), fresh review, host instruction files visible; 5.4 (M) self-check
Self-check: build matches the plan — done earlier (Event log E13–E19); checks after the last edit — done now (full check line green after the fixes); Done lines — done (Verification).
5.1 (guard): security Fail 1 — literal commands in grouping, keywords and wrapper options passed (F-20261203-36) → FIX: split at ( ) { }; keywords and wrapper options dropped; find -exec checked; git checkout ., git push -fu, rm ../x, ~/.cache, /tmp itself; 25 new fixtures, 21 seen failing first, now 94/94. Fail 2 — the Monitor tool runs shell commands and is not matched (F-20261203-37) → ESCALATED to the user (widens the plan's "Bash or PowerShell"). Identity Pass; Evidence Pass (fixture comment corrected); Completion Not assessable (live run → Owner check); Authority Pass; Sequence Pass.
5.2 (scope): security Fail 1 — .. and . not resolved, .a/project.md writable unprompted (F-20261203-38) → FIX: path_norm resolves segments, drops \\?\ and Windows trailing dots and spaces. Fail 2 — project found from cwd (F-20261203-39) → FIX: from the file's own folders. Authority Fail — whole path lowercased (F-20261203-40) → FIX: back to the plan (drive letter only; case-insensitive compare on drive paths). Evidence Fail — stale Current state (F-20261203-41) → FIX: rewritten. Missing cwd with a relative path now says so; empty session id uses "nosession". 10 new fixtures, 8 seen failing first, now 29/29.
5.3 (contracts): Evidence Fail — silent without a human-origin line (F-20261203-42) → FIX: "not checked (no prompt line of yours found in the transcript)". Completion Fail — work-file-written passed on a Read (F-20261203-43) → FIX: Write, Edit, MultiEdit, NotebookEdit paths only. False block on editing a skill file (F-20261203-44) → FIX: reads| line (plan reads review, build reads build-review), D6. User's words as evidence (F-20261203-45) → FIX: evidence from assistant lines only. Notes fixed: docs: trailing slash; allow phrase past 4,000 bytes; json_str no longer takes the next key for a null value. 7 new fixtures, 8 seen failing first (one hardened after it passed by luck), now 28/28. Mutation (turn start one line earlier) → 1 FAIL, still caught.
Known failures: project patterns P-1 to P-3 checked by the reviewers; global store missing. Security check: run by the fresh reviewers (all three).
Round 2: a fresh reviewer per item on what changed.

### Round 2 · 03 Dec 26, 10:39 PM · fresh review per item (5.1, 5.2, 5.3 at L), fresh review, host instruction files visible
5.1 (guard): F1 /c as a flag let a drive root through as scratch (F-20261203-46) → FIX: /x is a flag only for PowerShell and cmd patterns. F2 bash -lc not unwrapped (-47) → FIX. F3 pwsh -ec missed (-48) → FIX. Completion: fixtures not in chains and nested shells (-49) → FIX: every asks case also runs in a chain and nested. Evidence: stale counts (-50) → FIX below. Notes fixed: env -i, time -p, cp into .a/, git push :branch, --mirror, switch -f, branch --delete --force, .cache only ~/.cache, a read redirect from .a/project.md no longer asks. 14 new cases, 40 runs failing first; now 111/111.
5.2 (scope): UNC path skipped the check (-51) → FIX: //server/share kept by path_norm. Authority: other projects checked without a yes (-52) → Q10, answered A: checked and named in the line. Note fixed: a :stream suffix. 3 new cases failing first; now 32/32.
5.3 (contracts): F1 Skill input keys in another order (-53) → FIX. F2 misspelt contract name silent (-54) → FIX: "unknown setting <x> (no such contract)". F3 the D6 narrowing without a yes (-55) → Q11, answered A. Notes fixed: a brief quoted with >, Write with content before file_path, the Task tool name, docs: ./_docs. 6 new cases failing first; now 34/34.
Identity Pass (all three). Known failures: P-2 and P-3 symptoms were present and are fixed; no General pattern; global store missing.
The fixes after round 2 were not reviewed by a third fresh reviewer (the skill caps the build review at two rounds); each has a fixture seen failing first and the full check green after the last edit.
Still open (not Fails; for you to know): PowerShell single-file deletes outside the session folder are not asked (the plan covered bash rm); `cd .a && cp x project.md` and writes through python or perl pass the guard (best effort, Q5); 8.3 short names are not expanded; hooks/contracts.md in the plugin folder can be edited without a prompt; text evidence ("review not run", "self-check") can be met by saying the words, and work-file-written accepts any file under <docs>/activity/ (as Q4 approved); cost per stop about 2.5 s in a long session; the live checks below.
Verdict: Sound once fixed (Owner checks open), round 2, fresh review.

### Close · 04 Dec 26, 10:37 AM
- Owner checks: all live checks waived by the user: "waived, close it" (I12). The prompts, lines and the stop block are proven by fixtures on the hooks' output only, not in a running Claude Code session.
- Findings not applied, kept as documented limits (listed by the round-2 reviewers as notes; left open by the agent, closed with them listed by the user, I12): PowerShell single-file deletes outside the session folder not asked; writes to .a/project.md through cd .a && cp, python or perl pass the guard; 8.3 short names not expanded; hooks/contracts.md editable without a prompt; text evidence can be met by saying the words and work-file-written accepts any file under <docs>/activity/ (as Q4 approved); about 2.5 s per stop in a long session (Build findings).
- Lesson (one rung): a check that goes red if it recurs. Each wrong belief this work corrected now has a fixture seen failing first: a JSON string read by cutting at the next quote (guard fixtures with escaped quotes), paths matched as text without resolving . .. \\?\ \\server :stream (scope fixtures), Windows /c taken as a cmd flag (guard), nested -lc shells (guard, every case wrapped), grep -i -F -f aborting in Git Bash's grep 3.0 (contract fixture "the agent says review not run" failed while it aborted), the user's or a skill's own text counted as the agent's evidence (contract fixtures 1, 21). No pattern distilled: every raw incident of this work has a LIKELY cause, and patterns come only from CONFIRMED causes.

## Event log (technical, in order, append-only)

- E1 · 03 Dec 26, 07:13 PM — User asked: "yes thats it, plan A but make sure in every contract execution a line is printed by the hook saying waht was done even for allow always or block or the silent tools that may go unnoticed".
- E2 · 03 Dec 26, 07:13 PM — Read hooks/hooks.json, monitor.sh, instincts.sh, learn-lib.sh, turnend.sh (lines 1–104), tests/turnend-fixtures.sh (1–40), tests/check_skill.sh (40–54), .a/project.md, _docs/constitution.md, board, ledgers; searched decisions.md, lessons.md, ~/.a-skill/failures/patterns.md (no hook patterns); grep of this session's transcript for the Skill call and user line shapes; gstack careful/freeze SKILL.md for the hook output nesting.
- E3 · 03 Dec 26, 07:20 PM — Premise review round 1 (fresh subagent): 2 Major, 2 Nit; resolved under Findings. An edit recording Q8 as answered was refused by the auto-mode classifier (undermining oversight); not retried.
- E4 · 03 Dec 26, 07:30 PM — User restated the four contract modes (I5); Q8 reopened in the user's words; warn removed; correction recorded as F-20261203-20.
- E5 · 03 Dec 26, 07:40 PM — User: "yes, defaults": Q8 yes, Q2–Q6 option A. Phase Gate.
- E6 · 03 Dec 26, 07:48 PM — Full review round 2 (fresh subagent): 7 Major, 4 Nit, 3 invariant Fails; all fixed in the plan text (Findings, round 2); incidents F-20261203-18, F-20261203-19, F-20261203-20, F-20261203-21, F-20261203-22, F-20261203-23, F-20261203-24.
- E7 · 03 Dec 26, 07:52 PM — Review round 3: 2 Major (escalated), 2 Nit; incidents F-20261203-25, F-20261203-26. A transcript search for the typed-command shape was refused by auto mode; not retried.
- E8 · 03 Dec 26, 08:13 PM — User: "yes keep Q5 ask": D yes (Q5 stays ask, best-effort for shell writes; Q6 three scripts). A, B, C asked again.
- E9 · 03 Dec 26, 08:17 PM — User chose: keep 5.1–5.4 together; allow reading transcripts under ~/.claude/projects to find the typed-command shape; hooks.json check bash-only (tests/check_skill.sh:2 kept).
- E10 · 03 Dec 26, 08:18 PM — With the user's leave (I8), read ~/.claude/projects/d--Code/5bca741e-d466-4217-9497-a7c6bb73dcf2.jsonl line 717–722: a typed /a:review is a human-origin user line with <command-name>/a:review</command-name>, then an isMeta line, attachments, no Skill tool_use. 5.3 steps 2–3, Report and Live facts updated; round-3 findings resolved. Phase Gate.
- E11 · 03 Dec 26, 08:45 PM — User: /a:build (the go). Gate: Phase Gate, Open goals none, no open question. Phase Approved, Frozen 03 Dec 26, then Implement.
- E12 · 03 Dec 26, 08:45 PM — Baseline: d419be3; uncommitted before the build: README.md, hooks/breakdown.sh, hooks/start.sh, hooks/statusline-shim.sh, hooks/turnend.sh, install-statusline.ps1, skills/*/SKILL.md (breakdown, build-review, build, close, docs, plan, prepare-clear, review, rootcause, verify), templates/failure-incident.md, tests/check_skill.sh, tests/turnend-fixtures.sh, _docs records; untracked hooks/learn-prices.awk, tests/start-fixtures.sh, tests/statusline-fixtures.sh (git status). Of this plan's files, README.md and tests/check_skill.sh have uncommitted edits: 5.4 stops and asks before touching them. Target: this checkout D:\tmp\lean-publish, environment local (.a/project.md environments). Live facts: bash 5.2.37 (msys); hook docs asked of claude-code-guide.
- E13 · 03 Dec 26, 08:51 PM — Live fact (claude-code-guide, hooks.md): PreToolUse ask = hookSpecificOutput.permissionDecision "ask" + permissionDecisionReason, shown to the user in the prompt; in auto mode ask goes to the prompt; in -p it is denied and Claude reads the reason; systemMessage shown to the user on PreToolUse and Stop; Stop block = decision "block" + reason (to Claude); stop_hook_active true while continuing because of a stop hook; Stop input has session_id, transcript_path, cwd, last_assistant_message; matcher "Bash|PowerShell" is an exact-name list; PowerShell uses tool_input.command; precedence deny > defer > ask > allow. Assumptions a and b hold; d: the reason reaches Claude in -p.
- E14 · 03 Dec 26, 08:51 PM — 5.1 step 1: hooks/guard-patterns.txt written. Step 2: hooks/guard.sh written. Sanity run: quoted command before a force-push asks; scratch lets through; echo look-alike silent. Found: `rm -rf src` hit the PowerShell row (glob -[a-zA-Z]*[rR]* needs a second letter) → added -[rR]*; timing measured (Build findings).
- E15 · 03 Dec 26, 08:51 PM — 5.1 step 3: tests/guard-fixtures.sh; first run 65/69: [IO.*] brackets are glob classes (escaped \[ \]), git clean glob same leading-letter error (→ -*f*), npx in front of prisma (→ npx, bunx dropped as wrappers, D2). Rerun 69/69. Mutation: a copy of the patterns without the git reset row → 2 FAIL. guard.sh and guard-patterns.txt read back.
- E16 · 03 Dec 26, 08:54 PM — 5.2 step 1: moved jstr/norm from guard.sh into hooks/learn-lib.sh as json_str/path_norm (D3; no other hook defines those names: grep of hooks, skills, tests); guard fixtures rerun 69/69. hooks/scope.sh written: .a/project.md asks before the project lookup, so its creation asks too (Impact line). Step 2: tests/scope-fixtures.sh 19/19 first run; mutation (trailing / dropped from the prefix rule, scratch copy) → 2 FAIL; Windows form via cygpath -w (C:\Users\...\Temp). Files read back.
- E17 · 03 Dec 26, 09:05 PM — 5.3 step 1: hooks/contracts.md (agent:, text:, write: evidence kinds) and the contracts: line in templates/project.md. Step 2: hooks/contract.sh; on this session's transcript it printed "work-file-written passed" for the typed /a:build; reworked twice for speed (E-cost under Build findings); Read narrowed (D4). Step 3: tests/contract-fixtures.sh; first run 14/20: 5 fixture errors (stop() read cwd and transcript from the wrong arguments; paths had four backslashes where Claude Code writes two) fixed in the fixture to match the real shapes; 1 real: grep -i -F -f aborts in grep 3.0 → tr (D5). Rerun 20/20. Mutation (turn start one line earlier, scratch copy) → 1 FAIL (older turn). Files read back.
- E18 · 03 Dec 26, 09:05 PM — Stopped before 5.4: README.md and tests/check_skill.sh have uncommitted edits from before the build (baseline E12); the build rule says stop and ask before changing them.
- E19 · 03 Dec 26, 09:22 PM — User: "a" (I9). 5.4 step 1: hooks/hooks.json wired (two PreToolUse entries with matchers, contract.sh in Stop); tests/check_skill.sh section 5 (hj_check, script names [A-Za-z0-9_.-]); first mutation run showed the name pattern missed digits (scope2.sh) → widened; three mutations then FAIL as they should, clean copy PASS. .a/project.md check line (no prompt appeared: the running session has not reloaded hooks.json; live run stays an Owner check). Step 2: README.md (Files, Safety hooks, tree, Architecture, hooks.json lines); every new file named (grep counts 2–10). Done checks: every part of the check line green.
- E20 · 03 Dec 26, 09:43 PM — Build review round 1: three fresh reviewers (5.1, 5.2, 5.3). Fails fixed with fixtures seen failing first (guard 21, scope 8, contract 8 failing before; all green after); incidents F-20261203-36, F-20261203-37, F-20261203-38, F-20261203-39, F-20261203-40, F-20261203-41, F-20261203-42, F-20261203-43, F-20261203-44, F-20261203-45; Monitor escalated as Q9. Full check line green; contract turn-boundary mutation still caught.
- E21 · 03 Dec 26, 09:53 PM — User: "ok" to Q9 (I10, taken as A). Monitor tool schema read (ToolSearch): input command (shell) or ws (WebSocket). Fixtures first: "hooks.json sends Monitor to the guard" and "a WebSocket Monitor: silent" failed; then hooks.json matcher Bash|PowerShell|Monitor and the ws exit in guard.sh; guard 97/97, check_skill PASS. README names Monitor in six places.
- E22 · 03 Dec 26, 10:27 PM — Build review round 2 (fresh, per item): 5.1 three security Fails, Completion and Evidence Fails; 5.2 a UNC Fail and an Authority Fail (Q10); 5.3 F1, F2 and an Authority Fail (Q11). User "ok" (I11): Q10 A, Q11 A. Fixtures first: contract 6 new failed, guard 40 failed (14 new cases, each also in a chain and nested), scope 3 failed; then the fixes. Incidents F-20261203-46, F-20261203-47, F-20261203-48, F-20261203-49, F-20261203-50, F-20261203-51, F-20261203-52, F-20261203-53, F-20261203-54, F-20261203-55. Report revision added.
- E23 · 03 Dec 26, 10:39 PM — Fixes after round 2: guard 111/111 (40 failing first), scope 32/32 (3 failing first), contract 34/34 (6 failing first). Full check line green after the last edit. Build review: Sound once fixed (Owner checks open). Phase Review_ok.
- E24 · 04 Dec 26, 09:19 AM — /a:verify (the skill on disk: runs at Review_ok; the session had loaded an older copy saying Realign). Only hooks/hooks.json changed since the build review (feature 2, 09:15; also .a/project.md check line gained tests/contents-fixtures.sh). Reran check_skill (PASS) and guard fixtures (111/111, Monitor wiring ok). Scope and contract fixtures unchanged since, recorded results kept. Plan, constraints and answers checked with line evidence. Live run not looked at. Phase stays Review_ok.
- E25 · 04 Dec 26, 10:37 AM — User: "waived, close it" (I12). /a:close: Owner checks waived and recorded; limits left open recorded with who decided; lesson at the checks rung; Phase Closed; board to Finished; ledger closed; implementation-log row; api.md section for the hook settings.

## Current state

- Updated: 04 Dec 26, 10:37 AM
- Read to continue: none (closed)
- Working tree: the feature's files are uncommitted (see Changes); README.md and tests/check_skill.sh also hold earlier uncommitted edits (I9)
- Context not recorded elsewhere: reviewer scratch left in D:/tmp/rv52 (outside the repository)
