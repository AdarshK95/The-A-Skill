# Project board

Contents: In progress · Planned · Finished · Deferred · To do · Log

_Maintained by the A Skill (`/a:*`). Features are numbered sequentially and never reused. A session edits only its own feature's block. Re-read before writing. Dates `DD MMM YY`, times `hh:mm AM/PM`._

## In progress

### Area: General

### 10 · Commit, pull request and Copilot review loop · feature · Review_ok · pointer 10.7 › 4/4 · updated 08 Dec 26, 10:23 PM · 2026-12/2026-12-08/01-commit-and-copilot-review-loop.md
| # | Item | Type | Phase | Step | Status | Next |
| --- | --- | --- | --- | --- | --- | --- |
| 10.1 | Settings | feature | Review_ok | 2/2 | done | — |
| 10.2 | Commit and push | feature | Review_ok | 1/1 | done | — |
| 10.3 | Pull request | feature | Review_ok | 1/1 | done | — |
| 10.4 | Wait for the review | feature | Review_ok | 3/3 | done | — |
| 10.5 | Triage and fix options | feature | Review_ok | 1/1 | done | — |
| 10.6 | The loop and deferral | feature | Review_ok | 3/3 | done | — |
| 10.7 | Wiring | change | Review_ok | 4/4 | done | — |

### 1 · Whole-project review skill · feature · Realign · pointer 1.1 › 6/6 · updated 30 Nov 26, 02:25 AM · 2026-11/2026-11-30/01-whole-project-review-skill.md
| # | Item | Type | Phase | Step | Status | Next |
| --- | --- | --- | --- | --- | --- | --- |
| 1.1 | /a:rootcause-leave-no-stone-unturned | build | Realign | 6/6 | built, reviewed | live run on a real project, then /a:verify |

### 2 · Contents block for code files, kept by hooks · feature · Review_ok · pointer 2.4 › 2/2 · updated 04 Dec 26, 12:30 PM · 2026-12/2026-12-03/01-contents-block-for-code-files.md
| # | Item | Type | Phase | Step | Status | Next |
| --- | --- | --- | --- | --- | --- | --- |
| 2.1 | The generator (hooks/contents.sh) | build | Review_ok | 6/6 | built, reviewed | /a:verify |
| 2.2 | The hooks (Stop and Read) | build | Review_ok | 4/4 | built, reviewed | /a:verify |
| 2.3 | The cheap-model repair | build | Review_ok | 4/4 | built, reviewed | /a:verify |
| 2.4 | Tests and docs | build | Review_ok | 2/2 | built, reviewed | /a:verify |

### 8 · Make the new skill the main A skill, keep the old one as a backup · change · pending_realign · pointer 8.1 › 8/8 · updated 04 Dec 26, 02:21 PM · 2026-12/2026-12-04/02-promote-to-main.md
| # | Item | Type | Phase | Step | Status | Next |
| --- | --- | --- | --- | --- | --- | --- |
| 8.1 | Promote the new skill to main and clean up | change | pending_realign | 8/8 | built, reviewed (Shallow) | free D:\tmp\lean-publish, delete it, re-run the build review |

## Planned

### Area: General

## Finished

| Area | # | Feature | Type | Tier | Closed | One-line result | File |
| --- | --- | --- | --- | --- | --- | --- | --- |
| General | 7 | Remove the skill-contract hook | change | M | 04 Dec 26 | The skill-contract hook is gone: no Stop is blocked by it and no turn continues on its own because of it; the guard and the scope check are unchanged, .a/project.md still always asks. | 2026-12/2026-12-04/01-remove-skill-contract-hook.md |
| General | 5 | Destructive-command guard, code_scope check and skill contracts | feature | L | 04 Dec 26 | Three hooks, each printing a line when it acts: the guard asks before destructive Bash, PowerShell and Monitor commands; the scope check asks before edits outside code_scope and always for .a/project.md; the contracts block a stage that skipped its required output once per turn, per contract, allow this turn or allow always; live checks waived | 2026-12/2026-12-03/04-guard-scope-and-skill-contracts.md |
| General | 3 | Skill lessons from the Cognee comparison | feature | L | 03 Dec 26 | Seven changes to the A Skill: fix first behind a gate, split into Items of one plan, stale facts closed, neighbour read first, one failure pattern, own evidence first, two status lines, plus three rules from the ML report (no silent deviation, checks stop at the plan, a real cause) | 2026-12/2026-12-03/02-skill-lessons-from-cognee-comparison.md |
| General | 6 | New phase flow after the build review: Review_ok or pending_realign | change | L | 03 Dec 26 | After a build review the work reads Review_ok (clean) or pending_realign (waits for your yes, then build); verify and close run from Review_ok only | 2026-12/2026-12-03/05-phase-flow-review-ok-pending-realign.md |

## Deferred

| Area | Item | From | Reason | Revisit | File |
| --- | --- | --- | --- | --- | --- |
| General | SARIF export | 1 | no JSON tooling in bash-only scripts | if wanted | 2026-11/2026-11-30/01-whole-project-review-skill.md |

## To do

| Item | Due | Added | Notes |
| --- | --- | --- | --- |
| hooks/turnend.sh line 102: `msg=${msg//\/\\}` no longer doubles a backslash in the end-of-turn message (HEAD had `${msg//\\/\\\\}`) | before the cost-line work is committed | 03 Dec 26 | pre-existing, found in the build review of feature 3; no input can carry a backslash today; not fixed because feature 3 keeps turnend.sh as it is |
| hooks/statusline-shim.sh temp-file names: fixed names, so two status lines at once could collide | when the status line is next changed | 03 Dec 26 | found in the build review of feature 3; left open when it closed |

## Log

- 30 Nov 26, 01:30 AM · board created with feature 1.
- 03 Dec 26, 01:27 PM · feature 2 planned (Clarify): contents block for code files.
- 03 Dec 26, 04:14 PM · feature 3 planned (Clarify): seven changes to the A Skill from the Cognee comparison.
- 03 Dec 26, 07:13 PM · feature 5 planned (Clarify): guard, code_scope check and skill contracts (from the gstack comparison).
- 03 Dec 26, 05:20 PM · feature 4 planned (Clarify): three skill rules from the ML failure report.
- 03 Dec 26, 05:37 PM · feature 4 stopped and merged into feature 3 as item 3.7 (the user's word); feature 3 gained items 3.6 and 3.7 as a revision awaiting review and approval.
- 03 Dec 26, 08:00 PM · feature 6 planned (Gate): new phase flow after the build review (Review_ok, pending_realign).
- 03 Dec 26, 09:45 PM · feature 6 closed: new phase flow (Review_ok, pending_realign); Owner check waived by the user.
- 03 Dec 26, 10:00 PM · feature 3 closed (Owner checks waived by the user); three failure patterns written to lessons.md.
- 04 Dec 26, 10:37 AM · feature 5 closed: guard, code_scope check and skill contracts (live checks waived).
- 04 Dec 26, 12:10 PM · feature 7 planned (Clarify): remove the skill-contract hook (follow-up of feature 5).
