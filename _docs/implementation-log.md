# Implementation log

Contents: one row per closed feature and per direct change, newest first

_What has shipped. One entry per closed feature, written by `/a:close`, and one per direct change (no number, tier `direct`, your words as the summary), newest first._

| Closed | # | Feature | Area | Type | Tier | Summary | File |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 04 Dec 26 | 7 | Remove the skill-contract hook | General | change | M | The skill-contract hook is gone: no Stop is blocked by it and no turn continues on its own because of it; the guard and the scope check are unchanged, .a/project.md still always asks. | 2026-12-04/01-remove-skill-contract-hook.md |
| 04 Dec 26 | 5 | Destructive-command guard, code_scope check and skill contracts | General | feature | L | Guard (Bash, PowerShell, Monitor; asks, scratch let through), scope check (code_scope, .a/project.md always asks, other projects named), skill contracts (review-subagent, build-review-fresh, work-file-written; block once, allow this turn, allow always); every action prints a line; hooks.json structure check; live checks waived | 2026-12/2026-12-03/04-guard-scope-and-skill-contracts.md |
| 03 Dec 26 | 6 | New phase flow after the build review | General | change | L | Build review now sets Review_ok (clean) or pending_realign (gap: waits for the user's yes, then build, then review again); verify and close run from Review_ok only; Verified phase dropped; old Realign/Verified files read as Review_ok | 2026-12/2026-12-03/05-phase-flow-review-ok-pending-realign.md |
| 03 Dec 26 | 3 | Skill lessons from the Cognee comparison | General | feature | L | Seven changes to the A Skill (fix first behind a gate; split into Items of one plan; stale facts closed; neighbour read; one failure pattern; own evidence first; status line beside another) plus three rules from the ML report; Owner checks waived | 2026-12/2026-12-03/02-skill-lessons-from-cognee-comparison.md |
