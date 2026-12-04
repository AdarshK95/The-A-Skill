---
Feature: 7 · Remove the skill-contract hook (follow-up of feature 5)
Area: General
Work item: not tracked
Session: claude-code-7-remove-contract-hook-2026-12-04 12:10
Type: change
Promoted from / Demoted from: none
Mode: /a:plan
Phase: Closed
Frozen: 2026-12-04
Tier: M (signals: several connected files and a contained contract change: the contracts: setting in .a/project.md and its api.md section go away; hooks/hooks.json Stop list changes)
Depth: none
Scope check: plan 04 Dec 26 — clean · build 04 Dec 26 — clean
Lean check: plan 04 Dec 26 — clean · build 04 Dec 26 — clean
Build review: Sound (Owner checks open) — 04 Dec 26, round 1, self-check
Pointer: 7.1 › 6/6 — done (all 6 steps built); build review done
Last done: 7.1 step 6 — the R2 greps and the project check line, all pass (04 Dec 26, 12:42 PM)
Next: none (closed 04 Dec 26)
Opened: 04 Dec 26, 12:10 PM
Updated: 04 Dec 26, 01:16 PM
Continues: #5 (2026-12/2026-12-03/04-guard-scope-and-skill-contracts.md)
Waiting for next session: no
---

Contents: Plan head · User summary · Instructions · Clarifications · Context · Report · Findings · Changes · Verification · Build review · Event log · Current state
Closed record; follow-up work starts a new feature with Continues: #7
To continue this work, read the header, the Plan head, the top of the User summary and Current state at the end. Read the sections between only when the next step needs them.

## Plan head
- Goal: the skill-contract hook is gone, so no stop is ever blocked by it and the agent never continues a turn on its own because of it; the guard and the scope check stay as they are. (R1) no Stop hook runs contract.sh and the file, its settings file and its tests are gone; (R2) nothing in the plugin, its template or its docs still tells anyone to set contracts: or write "allow <contract> this turn"; (R3) the guard and the scope check behave exactly as before (their fixtures pass unchanged in behaviour); (R4) the project check passes after the last change.
- Constraints: remove entirely, not switch off (user said, I1, "Remove it entirely"); remove only the contract, nothing else undone: no shared file is restored from an older copy unless that copy differs only by the contract (user said, I2; Q2); keep the guard and scope hooks (user said, I1); feature 5's closed record is not edited (project rule: docs skill, a closed record; follow-up starts a new feature); decisions.md is appended to, not rewritten (project rule); code_scope: hooks, skills, templates, tests, README.md, install.ps1, install-statusline.ps1, learning.ps1, .claude-plugin (project rule); check: the .a/project.md check line, which loses only tests/contract-fixtures.sh (project rule).
- Non-goals: changing the guard's or the scope check's behaviour (except Q1's answer); feature 2's contents hooks; plan B; a replacement for the contracts.
- Assumptions: (a) no skill text names the contract hook or the contracts: setting — verified (grep of the repository for contract.sh, contracts.md, contract-fixtures, contracts:, allow <contract>, The A Skill contracts: only the files listed under What exists today); (b) contents-stop.sh does not depend on contract.sh — verified (hooks/contents-stop.sh, no "contract"; grep).
- Done: R1 → hooks/hooks.json Stop list holds turnend.sh and contents-stop.sh only, tests/check_skill.sh PASS (hooks.json well formed, every script it runs exists), and the three files are absent (ls); R2 → a grep of hooks, skills, templates, tests, README.md and _docs/api.md for contract.sh, contracts.md, contract-fixtures, "contracts:", "allow <contract>" and "The A Skill contracts" finds nothing, and hooks/scope.sh, hooks/guard-patterns.txt and _docs/api.md no longer say "contract settings", "contract hook", "three safety hooks", "allow <contract>" or "contracts:"; R3 → bash tests/guard-fixtures.sh and bash tests/scope-fixtures.sh pass; R4 → every part of the .a/project.md check line passes after the last edit.
- Open goals: none

## User summary

**What this is:** taking out the skill-contract hook that blocked a refused /a:close and made the agent act without you.
**What you asked, as I understand it:** remove the contract hook completely (the hook, its settings, its tests, its docs), keep the guard and the scope check. It is for: no more stops blocked by it and no more turns the agent continues on its own because of it.

### What happened
- 04 Dec 26, 12:10 PM · plan — found every place that names the contract hook; wrote this plan
- 04 Dec 26, 12:18 PM · your "remove only the contract": Q1 (keep the .a/project.md prompt) and Q2 (restore only where a copy differs by the contract alone) read from your words; checked VS Code and Claude Code file history
- 04 Dec 26, 12:44 PM · built, all six steps: the contract hook, its settings file, its tests and every doc line about it are gone; the guard and scope fixtures pass; the whole check line passes · build review done · one Owner check left for you
- 04 Dec 26, 12:23 PM · plan review round 1: two Majors fixed (the three files are in git after all; the live check now names this checkout) · review round 2: two more Majors in my round-1 edits, fixed · waiting on your approval

### What went wrong or needs your attention
- 04 Dec 26, 12:23 PM — I told you twice the contract files were never committed; HEAD 5938b23 holds them · they can be restored with git checkout · fixed in the plan (F-20261204-01)
- 04 Dec 26 — while this plan waits, the contract hook is live in this checkout and can still block stops falsely (a write made through a script does not count; a review started in an earlier turn is not seen) · ends when this plan is built

### Decided without you
- 04 Dec 26, 12:18 PM — Q1 A: .a/project.md still asks; only the reason text changes · read from "remove only the contract" · say B to drop the prompt · Q1
- 04 Dec 26, 12:26 PM — Q2: restore a file from a backup only where it differs by the contract alone, cut lines elsewhere · git and older backups would undo the guard and scope · Q2

### What you can check or test now
- Start a session with claude --plugin-dir D:\tmp\lean-publish, run a refused /a:close → no "The A Skill contracts" line, and the agent does not continue on its own (Owner check below)

## Instructions

- I1 · 04 Dec 26 (time not recorded) — "hook blocked contract design completely", then, to the question what to do with the contract hook: "Remove it entirely"
- I2 · 04 Dec 26, 12:18 PM — "cant you simply restore a older version without this to shared files and simply remove the new files that you created for this"; then "check the vs code file history"; then "ok remove only the contract i dont want the entire skill to be undone buy this revert. plan this /a:plan"
- I3 · 04 Dec 26 (time not recorded) — "/a:review" (typed while the plan review was already running)
- I4 · 04 Dec 26, 12:29 PM — "/a:prepare-clear"
- I5 · 04 Dec 26, 12:31 PM — "go" (after the offer to continue; approves the plan)
- I6 · 04 Dec 26, 01:16 PM — "check is done close"

## Clarifications

### Q1 · 04 Dec 26, 12:10 PM · decided
**Question:** With the contracts gone, should an edit to .a/project.md still always ask?
**What this is about:** the scope check (hooks/scope.sh:39) and the guard's write-to-.a/project.md patterns (hooks/guard-patterns.txt:68–70, guard.sh redirect check)
**Why it comes up:** feature 5 made .a/project.md always ask so that only you set the contract switches (feature 5, Q5); that reason goes away, but the file still holds code_scope and the check command, which the agent could otherwise change for itself
**Options:**
- A (suggested): keep asking; only the wording changes from "the contract settings" to "the A Skill settings (code_scope, the check command)" — no behaviour change; one prompt when a plan creates the file in a new project
- B: stop asking for .a/project.md; it is treated like any other file (inside or outside code_scope) — one less prompt; the agent can widen its own code_scope unasked
**Decided:** A — read from I2 ("remove only the contract … I don't want the entire skill to be undone"): everything but the contract hook stays, including this protection; only the wording changes
**What it changes for you:** nothing you see, except the reason text in the prompt
**To change it later:** small — say B

### Q2 · 04 Dec 26, 12:18 PM · decided
**Question:** Restore shared files from an older copy, or cut the contract lines?
**What this is about:** I2, how the removal is done
**Why it comes up:** you asked whether older versions could simply be restored; VS Code's local history holds nothing for this checkout; Claude Code's own backups (~/.claude/file-history/<session>/) hold versions of each file this session edited
**Options:**
- restore every shared file from a backup — no backup of hooks.json, README.md or .a/project.md has the guard and scope without the contract (they were wired in one edit, 03 Dec 9:09 PM), and the older ones lack feature 2's hooks and other features' edits: the guard, scope and features 2, 3, 6 would be undone
- restore from git — HEAD 5938b23 (04 Dec 11:33) holds features 2, 3, 5 and 6 in one commit; its parent d419be3 has no guard, scope or contract hook: restoring a shared file from d419be3 undoes the guard and scope as well (`git show --stat 5938b23`)
- restore where a backup differs only by the contract, cut the contract lines elsewhere — templates/project.md's v1 (29 Nov) differs from today only by the contracts: line
**Decided:** the third (restore only where a backup differs by the contract alone; cut the contract lines everywhere else) — it removes only the contract (I2); the first two would also undo the guard and scope
**What it changes for you:** nothing else is undone
**To change it later:** small

## Context

- Constitution: no rules (placeholders only).
- Decisions: D1, D4, D6 of feature 5 (decisions.md) are about contract.sh only and stop applying; D5 (no grep -i with -F -f in hooks) keeps its reason for any hook; D2, D3, D7 (guard and scope) stay.
- Known failures: none for this area (project lessons P-1 to P-3 are about skills, installer and records; global store missing).
- Neighbour read: hooks/hooks.json Stop list (turnend.sh, contract.sh, contents-stop.sh, run in that order); hooks/contents-stop.sh header and a grep for "contract" in hooks/contents-*.sh and tests/contents-fixtures.sh: nothing depends on contract.sh.

## Report

### What was asked
Remove the skill-contract hook entirely (I1) and only that: the rest of the skill is not undone (I2). Reading taken: every file and every doc line that exists only for the contracts goes; shared helpers it used (json_str in hooks/learn-lib.sh) stay, because guard.sh and scope.sh use them.

### What exists today
- hooks/hooks.json:59–63: the Stop entry that runs hooks/contract.sh, between turnend.sh and contents-stop.sh.
- hooks/contract.sh (the hook), hooks/contracts.md (its three contracts and the reads line), tests/contract-fixtures.sh (34 cases).
- templates/project.md:13: the contracts: line.
- .a/project.md:6: the check line runs tests/contract-fixtures.sh.
- README.md:56 (Files), :61 and :65 (Safety hooks: "Three hooks", the Contracts bullet), :67 (the 2.5 s per stop limit), :80 (tree: Stop runs … contract.sh), :107, :112, :150 (tree rows), :166 (hooks.json row: Stop), :183–184 (Architecture rows).
- _docs/api.md:7 (heading "… guard, scope and contract hooks"), :9 ("the three safety hooks"), :10, :11, :14 (contracts:, allow-this-turn, contracts.md: contract only), :15 (output: shared by the guard, scope and contracts). :5 is the file's own template header ("Contracts this project exposes …"), not about this hook.
- Wording that names the contracts as the reason .a/project.md is protected: hooks/scope.sh:3, hooks/guard-patterns.txt:7 and :68, tests/guard-fixtures.sh:75 (a test command that writes "contracts: x=allow-always").
- hooks/learn-lib.sh json_str: used by contract.sh, guard.sh, scope.sh (grep) — stays.

### Assessment
Sound and small: the hook is self-contained (one Stop entry, three files, docs). The only coupling is wording about why .a/project.md is protected (Q1). Cost: one plan, one build of six steps.

### Instruction check
- I1 "Remove it entirely" — honoured (steps 1–5); "keep the guard and scope" — honoured (step 4 changes wording only, behaviour per Q1).

### Solution quality
Robust: a clean removal with a grep that proves nothing is left, and the kept hooks' fixtures as the regression check.

### Alternatives
- Do less: `contracts: review-subagent=allow-always, build-review-fresh=allow-always, work-file-written=allow-always` in .a/project.md — no code change; the hook still runs and prints a line at every stage stop, and every other project still gets blocks. You chose removal.
- Keep it, never block (lines only) — offered; you chose removal.

### Reuse candidates
| Need | Candidate (path:symbol) | Match | Decision |
| --- | --- | --- | --- |
| none: this change removes code and adds no function, route or setting | — | — | — |

### Caller inventory
| Changing | Callers and consumers (found by search) | Accounted for in the plan? |
| --- | --- | --- |
| hooks/contract.sh | hooks/hooks.json:61; tests/contract-fixtures.sh:5; README.md:107, :183 | yes (steps 1, 2, 5) |
| hooks/contracts.md | hooks/contract.sh:11; README.md:56, :65, :112, :184; _docs/api.md:14; templates/project.md:13 (text) | yes (steps 2, 3, 5) |
| contracts: setting | hooks/contract.sh:58; templates/project.md:13; _docs/api.md:10; tests/guard-fixtures.sh:75 (text only) | yes (steps 3, 4, 5) |
| tests/contract-fixtures.sh | .a/project.md:6; README.md:150 | yes (steps 3, 5) |
| learn-lib.sh json_str | guard.sh, scope.sh (keep using it) | kept |

### Proposed change
One item (one deliverable).
**7.1 · Remove the contract hook (M)** — Needs: nothing
1. hooks/hooks.json: remove the Stop entry for contract.sh (turnend.sh and contents-stop.sh stay, in that order). Check: bash tests/check_skill.sh PASS; fails if the JSON is left broken (its section 5).
2. Delete hooks/contract.sh, hooks/contracts.md, tests/contract-fixtures.sh. Check: ls shows them absent; check_skill PASS (no hooks.json entry names a missing script).
3. templates/project.md: restore it from Claude Code's backup ff590e859ac03ad6@v1 (29 Nov), after a diff shows it differs from today's file only by the contracts: line (Q2); if the diff shows anything else, remove the line by hand instead. .a/project.md: remove `&& bash tests/contract-fixtures.sh` from check:. Check: grep finds no contracts: in templates; the check line runs.
4. Wording (Q1): hooks/scope.sh:3, hooks/guard-patterns.txt:7 and :68 say the A Skill settings (code_scope, the check command) instead of the contract settings; tests/guard-fixtures.sh:75 writes `code_scope: x` instead of a contracts: line (same case: a write to .a/project.md asks). Check: bash tests/guard-fixtures.sh and bash tests/scope-fixtures.sh pass.
5. Docs: README.md (Files, Safety hooks with two hooks and no 2.5 s per stop, tree, Architecture, hooks.json row); _docs/api.md: the feature 5 section loses its contract-only lines (:10, :11, :14); its heading (:7) and purpose line (:9) name two hooks, the guard and the scope check; the output line (:15) is reworded to the guard and scope lines only, not removed; _docs/decisions.md: one appended entry saying the contract hook was removed (feature 7) and D1, D4, D6 no longer apply (D5's reason still holds for any hook). Check: the R2 grep finds nothing; check_skill PASS.
6. The R2 grep; `grep -n -i -e "contract settings" -e "contract hook" -e "three safety hooks" -e "allow <contract>" -e "contracts:" hooks/scope.sh hooks/guard-patterns.txt _docs/api.md` (no match; the bare word "contract" stays in api.md:5, the file's template header); and every part of the project check line, after the last edit.
Build order: steps in order (1 before 2 so hooks.json never names a missing script). Riskiest step: 1 (a broken hooks.json switches every hook off; check_skill section 5 catches it).

### Impact
- Stops are no longer blocked by a contract, and skipped review subagents or unwritten work files are no longer caught by a hook (accepted: your choice).
- One bash start fewer per stop (the contract check took about 2.5 s in a long session).
- Projects that set contracts: in their .a/project.md keep a line nothing reads (harmless).
- Reversible: the three files are committed in HEAD 5938b23 (04 Dec 11:33, `git show --stat 5938b23`), so `git checkout 5938b23 -- hooks/contract.sh hooks/contracts.md tests/contract-fixtures.sh` brings them back; the shared-file edits are small and recorded under Changes.
- .a/project.md is outside code_scope and always asks (hooks/scope.sh:39): step 3's edit to it shows the permission prompt; that is expected.

### Verification
- R1 → hooks.json Stop list read back, ls of the three files, bash tests/check_skill.sh
- R2 → grep -rn -e 'contract\.sh' -e 'contracts\.md' -e 'contract-fixtures' -e 'contracts:' -e 'allow <contract>' -e 'The A Skill contracts' hooks skills templates tests README.md _docs/api.md → no match; grep -n -i -e "contract settings" -e "contract hook" -e "three safety hooks" -e "allow <contract>" -e "contracts:" hooks/scope.sh hooks/guard-patterns.txt _docs/api.md → no match
- R3 → bash tests/guard-fixtures.sh, bash tests/scope-fixtures.sh → pass
- R4 → every part of the .a/project.md check line → pass

### Owner checks
- [ ] In a new session started with `claude --plugin-dir D:\tmp\lean-publish` (this checkout, .a/project.md environments; a plain session loads the cached 0.1.0 plugin, which never had the contract hook), a refused /a:close shows no "The A Skill contracts" line and the agent does not continue on its own.

### After the change
No more "The A Skill contracts" lines and no blocked stops; the guard and scope lines are unchanged.

### Decisions needed
None open (Q1 and Q2 decided from I1 and I2).

## Findings

### Plan review round 1 · 04 Dec 26, 12:23 PM · full review · fresh review, host instruction files visible
1. Major (Evidence) — the plan said feature 5's files were uncommitted and could not be restored from git; HEAD 5938b23 (04 Dec 11:33) holds them (git ls-files, git show --stat). FIX: Impact and Current state corrected; git added to Q2's options (rejected: 5938b23 holds features 2, 3, 5, 6 together). Incident F-20261204-01.
2. Nit (records) — User summary said waiting on Q1; Current state time stale. FIX.
3. Nit — _docs/api.md:7, :8 (heading, "three safety hooks") missed. FIX: step 5 and What exists today.
4. Nit — step 4's wording had no check. FIX: step 6 and R2 grep "contract" in scope.sh, guard-patterns.txt, api.md.
5. Nit (lean) — step 4 kept a Q1 B branch. FIX: removed.
6. Major (Identity) — the owner check did not name the plugin copy; a plain session loads the cached 0.1.0 plugin with no contract hook, so the check passes whatever the build does. FIX: the check names claude --plugin-dir D:\tmp\lean-publish. Incident F-20261204-02.
Note from the reviewer: step 3 edits .a/project.md, outside code_scope; it always asks (scope.sh:39) — added to Impact. Q1 was decided from I2, not answered directly — shown to the user again at the gate.
Round 2: one fresh round on what changed.

### Plan review round 2 · 04 Dec 26, 12:26 PM · on what round 1 changed · fresh review, host instruction files visible
1. Major (Completion, plan-mandated) — the round-1 grep for the bare word "contract" in _docs/api.md could never pass: api.md:5 is the file's template header. FIX: the grep names the phrases this feature removes. Incident F-20261204-03.
2. Major (records, Authority) — after round 1 added "restore from git" as Q2's second option, "Decided: the second" named git restore, which undoes the guard and scope. FIX: "Decided: the third", spelled out. Incident F-20261204-04.
3. Nit — api.md:15 (output) also describes the guard and scope. FIX: reworded, not removed.
4. Nit — api.md purpose line is :9, not :8; "three" had no check. FIX: cited :9; the grep looks for "three safety hooks".
5. Nit — D5 (no grep -i -F -f in hooks) still holds for any hook. FIX: D1, D4, D6 retire; D5 stays.
Second round not clean: no third round (review skill); splitting is not offered because this is one small deliverable; the fixes are text-only and shown to you at the gate.

## Changes

- hooks/hooks.json: Stop entry for contract.sh removed (turnend.sh, contents-stop.sh stay)
- hooks/contract.sh, hooks/contracts.md, tests/contract-fixtures.sh: deleted (restorable: git checkout 5938b23 -- <paths>)
- templates/project.md: restored from Claude Code's backup v1; the contracts: line is the only difference
- .a/project.md: check: loses `&& bash tests/contract-fixtures.sh`
- hooks/scope.sh:3, hooks/guard-patterns.txt:7 and :68: wording "the A Skill settings (code_scope, the check command)"; tests/guard-fixtures.sh:75: writes `code_scope: x` instead of a contracts: line
- README.md: contract rows, bullet, limits cost and tree lines removed; "Two hooks"; Stop list reworded
- _docs/api.md: heading, purpose and output reworded; contracts:, allow-this-turn and contracts.md lines removed
- _docs/decisions.md: one entry appended (feature 7; D1, D4, D6 no longer apply)

## Verification

- R1 → hooks.json Stop list read back (turnend.sh, contents-stop.sh); ls of the three files: absent; bash tests/check_skill.sh → PASS
- R2 → grep -rn for contract.sh, contracts.md, contract-fixtures, contracts:, allow <contract>, The A Skill contracts over hooks skills templates tests README.md _docs/api.md → no match; the second grep ran on lowercased files (grep -i aborts with exit 134 here, D5) → no match
- R3 → bash tests/guard-fixtures.sh 111 passed, 0 failed; bash tests/scope-fixtures.sh 32 passed, 0 failed
- R4 → whole check line after the last edit: check_skill PASS, breakdown 27, turnend 18, guard 111, scope 32, contents 92 passed, 0 failed; exit 0

Owner checks:
- [x] (done by the user, 04 Dec 26: "check is done"; plugin reloaded from D:\tmp\lean-publish) In a new session started with `claude --plugin-dir D:\tmp\lean-publish`, a refused /a:close shows no "The A Skill contracts" line and the agent does not continue on its own.

### /a:verify · 04 Dec 26, 12:49 PM (nothing in code changed since the build; re-run where cheap)
- R1 → hooks.json Stop list (turnend.sh, contents-stop.sh) read; ls of the three files: absent; check_skill PASS → verified
- R2 → repo grep for the six phrases over hooks skills templates tests README.md _docs/api.md .a → no match (exit 1) → verified
- R3 → the diff of the kept hooks is wording and one fixture line only; guard 111 passed, 0 failed; scope 32 passed, 0 failed → verified
- R4 → whole check line: recorded by the build after the last edit (breakdown 27, turnend 18, contents 92, plus the three re-run now) → verified
- Instructions and Clarifications: I1 (removed entirely, guard and scope kept) and I2 (only the contract undone: git status shows only contract-related files and wording) honoured; Q1 A kept (.a/project.md still asks, fixture passes), Q2 third option used (templates/project.md differed only by the contracts: line). Constraint "feature 5's closed record not edited": git status shows no change to it.
- Known failures: P-1 (a new rule contradicts or is never read by another file) → symptom absent (repo-wide grep above); no global pattern store exists.
- What people see: not looked at — needs a live session with claude --plugin-dir; stays the Owner check.

## Build review

### Round 1 · 04 Dec 26, 12:44 PM · self-check (tier M)
- Build matches the plan: done now. Steps 1–6 each have an Event log line; git status shows exactly the files under Changes and nothing extra.
- Checks ran after the last edit and none fail: done now (R1–R4 above); the greps can fail (a leftover would match).
- Done criteria: R1–R4 met with evidence; the Owner check needs a live session (open).
- Security check: the build changes no trust boundary; the guard and scope behave as before (fixtures pass; only wording changed).
- Scope ok. Lean ok.
- Gaps: none.

## Event log (technical, in order, append-only)

- E1 · 04 Dec 26, 12:10 PM — User: "hook blocked contract design completely"; to the clarifying question: "Remove it entirely". Searched the repository for every reference (contract.sh, contracts.md, contract-fixtures, contracts:, allow <contract>, The A Skill contracts, "contract" in the kept hooks); read hooks/hooks.json Stop list and hooks/contents-stop.sh header (neighbour).
- E2 · 04 Dec 26, 12:18 PM — I2. VS Code local history (Code and Code - Insiders): no entries for D:/tmp/lean-publish. Claude Code backups (~/.claude/file-history/5b3be5f8…): hooks.json v1–v4, README v1–v4, learn-lib v1–v4, check_skill v1–v2, templates/project.md v1–v2, .a/project.md v1–v3; diff templates/project.md v1 vs now: only the contracts: line; hooks.json v2 (9:09 PM) already holds guard, scope and contract together. Q1 and Q2 decided from I2. Phase Gate.
- E3 · 04 Dec 26, 12:23 PM — Plan review round 1 (fresh): 2 Major, 4 Nit; all FIX; git checked (git log, git show --stat 5938b23, git ls-files); incidents F-20261204-01, F-20261204-02.
- E4 · 04 Dec 26, 12:26 PM — Plan review round 2 (fresh): 2 Major, 3 Nit, all FIX (text only); incidents F-20261204-03, F-20261204-04. No third round (skill cap). Phase Gate.
- E5 · 04 Dec 26 — User typed /a:review while round 1 was running; no duplicate reviewer started. The contract hook blocked two of my stops falsely (a script write not counted; a running reviewer not seen); answered in words.
- E6 · 04 Dec 26, 12:29 PM — /a:prepare-clear: nothing in flight (plan at Gate); git status read; removed my /tmp/*.out test outputs; marked Waiting for next session.
- E7 · 04 Dec 26, 12:31 PM — User: "go" (approval; I5). Gate passed, Phase Implement, Frozen 2026-12-04. Baseline: 5938b23; uncommitted before the build: _docs/board.md, _docs/activity/2026-12/_ledger.md, _docs/activity/2026-12/2026-12-03/01-contents-block-for-code-files.md (feature 2's), this feature's records and F-20261204-01…04; no hook, test, template or README change.
- E8 · 04 Dec 26, 12:33 PM — step 1: removed the contract.sh Stop entry from hooks/hooks.json; read back; check_skill PASS.
- E9 · 04 Dec 26, 12:35 PM — step 2: deleted hooks/contract.sh, hooks/contracts.md, tests/contract-fixtures.sh; ls absent; check_skill PASS.
- E10 · 04 Dec 26, 12:36 PM — step 3: diff of backup ff590e859ac03ad6@v1 against templates/project.md showed only the contracts: line; restored it from the backup; .a/project.md check line lost tests/contract-fixtures.sh (permission prompt shown).
- E11 · 04 Dec 26, 12:38 PM — step 4: reworded hooks/scope.sh:3, hooks/guard-patterns.txt:7 and :68, tests/guard-fixtures.sh:75; guard 111 and scope 32 pass.
- E12 · 04 Dec 26, 12:41 PM — step 5: README.md, _docs/api.md edited (CRLF kept), _docs/decisions.md appended; R2 greps no match. The plan's second grep used -i and aborted (exit 134, D5): re-ran on lowercased input, same patterns, no match.
- E13 · 04 Dec 26, 12:43 PM — step 6: whole check line passes (exit 0). Build review round 1 (self-check): Sound (Owner checks open).
- E14 · 04 Dec 26, 12:50 PM — /a:verify: R1–R4 verified; guard, scope, check_skill re-run; Owner check open; Phase stays Review_ok.
- E15 · 04 Dec 26, 01:16 PM — /a:close: user "check is done close" (I6): Owner check done by the user. No lesson: P-1 and P-2 already cover the plan-review slips, and the four incidents (F-20261204-01…04) have LIKELY causes, so none is distilled; they stay pending. Closed; board, ledger, implementation-log updated.

## Current state

- Updated: 04 Dec 26, 12:44 PM
- Read to continue: Verification, Build review. Left: the Owner check in a session started with claude --plugin-dir D:\tmp\lean-publish.
- Working tree (git status --short): this feature's work file (_docs/activity/2026-12/2026-12-04/), _docs/board.md, _docs/activity/2026-12/_ledger.md, _docs/failures/raw/2026-12/F-20261204-01…04.md; _docs/activity/2026-12/2026-12-03/01-contents-block-for-code-files.md is modified by feature 2's session, not this one. The hook, test, template, README, api.md, decisions.md and .a/project.md edits are uncommitted (see Changes).
- Context not recorded elsewhere: my helper scripts are in d:/tmp/w (outside the repository, safe to delete); the gstack reference clone is in d:/tmp/gstack-src; a reviewer's scratch is in D:/tmp/rv52. Claude Code's backups used by Q2 are in ~/.claude/file-history/5b3be5f8-0c09-443f-a3bc-5c8d97b4a119/ (templates/project.md v1 = ff590e859ac03ad6@v1).
