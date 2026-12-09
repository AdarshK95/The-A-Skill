# Decisions

Contents: one entry per decision, newest at the bottom

_Append-only. Why things are the way they are. One entry per decision, newest at the bottom. Agents append at every approval gate and read before proposing changes. A reversal is a new entry naming the one it reverses._

<!--
## 13 Nov 26, 04:40 PM — <one-line decision>
Context: <the situation>
Decision: <what was chosen>
Reasons: <why>
Rejected: <alternatives and why not>
Activity: <feature file>
-->

## 03 Dec 26, 17:13 — status line shim feeds statusline.sh by here-string
Context: chaining another status line needs the status data twice (ours and the chain).
Decision: hooks/statusline-shim.sh reads stdin once and feeds hooks/statusline.sh with `<<< "$raw"`; statusline.sh is unchanged.
Reasons: same result with one file less changed; an old stable shim copy still works with the new statusline.sh.
Rejected: changing statusline.sh to accept preset input.
Activity: _docs/activity/2026-12/2026-12-03/02-skill-lessons-from-cognee-comparison.md

## 03 Dec 26, 17:13 — hanging-chain fixture measures the added delay, not the absolute time
Context: the fixture failed at 3.6 s and 6 s under load although the chain was cut off after 2 s; bash start-up alone costs 0.5 s here.
Decision: tests/statusline-fixtures.sh case f compares against a run without a chain and requires the added delay under 3 s.
Reasons: the check was measuring the machine; the chain limit (2 s) is unchanged.
Rejected: a higher absolute bound (still machine-dependent).
Activity: _docs/activity/2026-12/2026-12-03/02-skill-lessons-from-cognee-comparison.md

### 2026-12-03 · contract hook reads last_assistant_message
Decision: hooks/contract.sh looks for text evidence in the Stop input's last_assistant_message as well as the transcript.
Reason: Claude Code's hook docs say the transcript is not guaranteed to hold the final message at Stop time.
Rejected: transcript only.
Work file: _docs/activity/2026-12/2026-12-03/04-guard-scope-and-skill-contracts.md (D1)

### 2026-12-03 · guard drops npx and bunx as wrappers
Decision: hooks/guard.sh drops npx and bunx in front of a command, like sudo and env.
Reason: `npx prisma migrate reset` otherwise names npx as the program and is missed.
Rejected: a pattern per runner.
Work file: _docs/activity/2026-12/2026-12-03/04-guard-scope-and-skill-contracts.md (D2)

### 2026-12-03 · JSON and path helpers shared in learn-lib.sh
Decision: json_str and path_norm live in hooks/learn-lib.sh and are used by guard.sh and scope.sh.
Reason: one copy instead of two; learn-lib.sh is already sourced by guard.sh.
Rejected: a copy in each hook; a new helper file.
Work file: _docs/activity/2026-12/2026-12-03/04-guard-scope-and-skill-contracts.md (D3)

### 2026-12-03 · a skill-file Read counts only beside a running stage
Decision: hooks/contract.sh counts a Read of skills/<skill>/SKILL.md as that stage only when another A Skill stage started the same turn.
Reason: in this repository the skill files are read to edit them; plan → review and build → build-review both start with a stage.
Rejected: every Read counts; a fixed parent table.
Work file: _docs/activity/2026-12/2026-12-03/04-guard-scope-and-skill-contracts.md (D4)

### 2026-12-03 · no grep -i with -F -f in hooks
Decision: hooks/contract.sh lowercases with tr and greps without -i.
Reason: Git Bash's grep 3.0 aborts (exit 134) on -i with -F -f.
Rejected: one grep -i per phrase.
Work file: _docs/activity/2026-12/2026-12-03/04-guard-scope-and-skill-contracts.md (D5)

### 2026-12-03 · a skill-file Read counts only for the stage that reads it (revises the entry above)
Decision: hooks/contract.sh counts a Read of skills/<skill>/SKILL.md only for the stage that reads it as a step (contracts.md reads| line: plan:review, build:build-review).
Reason: counting any Read beside a running stage blocked a build that read a skill file to edit it.
Rejected: any Read beside any running stage.
Work file: _docs/activity/2026-12/2026-12-03/04-guard-scope-and-skill-contracts.md (D6)

### 2026-12-03 · path_norm keeps case except the drive letter
Decision: path_norm lowercases only the drive letter; scope.sh and guard.sh compare drive paths without case.
Reason: the approved plan said the drive letter; lowercasing the whole path made Hooks/ and hooks/ one folder on case-sensitive systems.
Rejected: lowercasing the whole path.
Work file: _docs/activity/2026-12/2026-12-03/04-guard-scope-and-skill-contracts.md (D7)

### 2026-12-04 · the skill-contract hook is removed
Decision: hooks/contract.sh, hooks/contracts.md, tests/contract-fixtures.sh and the contracts: setting are removed; the guard and the scope check stay, and .a/project.md still always asks (reason text: the A Skill settings). D1, D4 and D6 no longer apply; D5 (no grep -i with -F -f) still holds for any hook.
Reason: the hook blocked stops falsely and made the agent continue a turn on its own; the user said "Remove it entirely" and "remove only the contract".
Rejected: restoring shared files from an older copy or git (would undo the guard, scope and features 2, 3, 6); contracts: allow-always (the hook would still run).
Work file: _docs/activity/2026-12/2026-12-04/01-remove-skill-contract-hook.md (feature 7)

### 2026-12-09 · /a:commit's third pointer to /a:commit-live-test sits in the run-alone list, not step 9
Decision: skills/commit/SKILL.md names /a:commit-live-test in :8 (the commands run alone) and in step 6's "ship as is" and "clean review" stops; step 9's reply is unchanged. tests/check_skill.sh counts the three.
Reason: step 6's two stops already put the pointer in the reply at the only stops where a merge follows; a step 9 copy would repeat it at every stop, including mid-loop.
Rejected: a sentence in step 9 (the plan's wording).
Work file: _docs/activity/2026-12/2026-12-09/01-commit-land-and-live-test.md (feature 11, D1)
