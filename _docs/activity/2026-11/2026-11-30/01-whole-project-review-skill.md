---
Feature: 1 · Whole-project review skill (/a:rootcause-leave-no-stone-unturned)
Area: General
Work item: not tracked
Session: claude-vscode-whole-project-review-2026-11-30 01:30
Type: feature
Promoted from / Demoted from: none
Mode: auto
Phase: Realign
Frozen: 2026-11-30 (Goal, Constraints, Done frozen on the user's "go build the actual work", 01:36)
Tier: L (signals: new dormant skill, scripts, guard test, README, spec)
Depth: none
Scope check: plan skipped (user asked to build directly) · build clean
Lean check: plan skipped · build clean (python, per-file ledgers and SARIF rejected)
Build review: Sound (Owner checks open) · 2026-11-30, round 2, fresh review (host instruction files visible)
Pointer: 1.1 › 6/6 — build review — done
Last done: 1.1 step 5 — merged Gemini, GPT, Copilot and own designs into one skill; applied review notes (Critical and High never capped; --out flag) (2026-11-30 01:30)
Next: the user runs the live run on a real project with claude --plugin-dir (try --focus and a folder); tune depth cut-offs, N and ranking weights from what it shows; then /a:verify or /a:close
Opened: 2026-11-30 01:30
Updated: 2026-11-30 01:30
Continues: none
Waiting for next session: no
---

Contents: Plan head · User summary · Instructions · Clarifications · Decisions · Changes · Verification · Build review · Links · Event log · Current state
To continue this work, read the header, the Plan head, the top of the User summary and Current state at the end.

## Plan head
- Goal: a dormant, user-typed-only skill that reviews a whole project like a senior developer: understand first (short cards), then find defects and simplifications, each verified by a fresh refuter; read-only on the project; cheap enough to use.
- Constraints: never auto-run (disable-model-invocation: true); read-only on the project, writes only under _docs/review/ or --out; no network, no installs; bash-only scripts (user said stdlib Python is acceptable but not needed); do not change /a:rootcause, hooks/session.md or hooks/turn.md.
- Non-goals: fixing findings; SARIF or hash-based fingerprints (deferred); security audit depth.
- Assumptions: Git Bash is available on Windows (verified: scripts ran here); .gitattributes forces LF for *.sh (verified).
- Done: skill present and guard test passes (verified); scripts run on this repo with tree check SAME (verified); a live run on a real project (not done).
- Open goals: depth cut-offs (150, 1,000, 5,000 files), N of 3, 8, 15 and up to 30, and ranking weights are untested guesses.

## User summary

**What this is:** one command that maps a project, writes short cards for its riskiest parts, hunts for bugs and bloat, and reports only findings that survived a refutation attempt.
**What you asked, as I understand it:** a whole-project review like Copilot's PR review but for the entire codebase, context first, dormant, read-only, with simplification advice; built as one unified skill after comparing the Gemini, GPT and Copilot versions.

### What happened
- 2026-11-30 · researched Copilot review, comparable products and tooling · spec written at d:\tmp\spec-rootcause-leave-no-stone-unturned.md
- 2026-11-30 · built a 3-skill lean cluster, then merged into one skill with phases/1-map to 5-emit-docs · one command, five phases
- 2026-11-30 · compared the three other LLM designs · d:\tmp\llm-compare\COMPARISON.md
- 2026-11-30 · applied review notes: Critical and High findings are never capped in the report; added --out <dir>

### What went wrong or needs your attention
- 2026-11-30 — the skill has not been run live, only its scripts and the guard test · nothing proves the phases work end to end yet · open

### Decided without you
- 2026-11-30 — bash scripts, no Python; no SARIF; findings use stable written IDs, not hashes · keeps it lean and portable · say so to add a small Python helper · Q1
- 2026-11-30 — review output defaults to _docs/review/ inside the repo (--out for elsewhere) · cards are reusable reference · say so to change the default · Q2

### What you can check or test now
- bash tests/check_skill.sh → PASS
- bash skills/rootcause-leave-no-stone-unturned/scripts/map.sh <repo> <tmp dir> → MAP.md with ranked components

## Instructions

- I1 · 2026-11-30 — "i need to build a skill in my exsting the a skill lean which does the exact same work the GitHub Copilot code review operates on Pull Requests same as that but for a entire project" (dormant, `/a:rootcause-leave-no-stone-unturned`, never auto, read-only, context first, simplification)
- I2 · 2026-11-30 — "do you feel the documentation oriented approach is wrong and is going to waste in token generation ... is there a more intelligent approach ... give me the step wise highlights ... not a essay"
- I3 · 2026-11-30 — "here is the putput from other llms compare all and lets build a unified single skill"
- I5 · 2026-11-30 — "b, fix phase 4 and rubric, then run review round 2. also make the skill customizabel so i can target it towards a specific folder or a project or specific issue that i am facing so it doesnt blindly tun every time on the entire project."
- I4 · 2026-11-30 — pasted review: keep Critical and High uncapped in the report, define the out-of-repo directory, check bash on Windows, drop or script SARIF and fingerprints

## Clarifications

### Q1 · 2026-11-30 · decided
**Question:** Python helper or bash only?
**Decided:** bash only; SARIF and hashes dropped — nothing computes a hash, and Git Bash ran the scripts here.
**To change it later:** small — add one stdlib script and a --sarif flag.

### Q2 · 2026-11-30 · decided
**Question:** where does the review folder live?
**Decided:** _docs/review/ by default; --out <dir> for a folder outside the repo (resume needs the same --out).
**To change it later:** small.

### Q3 · 2026-11-30 · answered
**Question:** may a verifier run a project's existing tests?
**What this is about:** SKILL.md:16 says no unless .a/project.md declares a check; phases/4-verify-report.md:10 and rubric.md:7 say yes (High needs "run or tested").
**Options:** (a) never run tests, High means traced by two paths (safest, matches read-only); (b) only a declared check, bounded, as SKILL.md says; (c) allow any existing test.
**Suggested:** (b), and fix phase 4 and the rubric to say so.
**Answer:** "b, fix phase 4 and rubric" (I5). Effect: only a declared check, bounded; phase 4 and rubric changed to match.
**To change it later:** small, three lines.

## Decisions
- D3 · include untracked, non-ignored files in the map (git ls-files -co --exclude-standard): a scoped run on a new folder otherwise mapped nothing (found while testing the scope flag)
- D1 · one skill with phase files, not a cluster (user asked for a single skill)
- D2 · cap noise, never verified Critical or High findings

## Changes
- README.md: section for /a:rootcause-leave-no-stone-unturned (+14 lines)
- tests/check_skill.sh: guard for the new skill (dormant frontmatter, files present) (+20 lines)
- skills/rootcause-leave-no-stone-unturned/ (new): SKILL.md, rubric.md, phases/1-map to 5-emit-docs, scripts/map.sh, scripts/tree-guard.sh
- templates/review-card.md, templates/review-report.md (new)
- skills/rootcause-leave-no-stone-unturned/scripts/tree-guard.sh:6: the exclusion folder defaults to the outdir instead of _docs/review (build-review Fail, F-20261130-02)

- skills/rootcause-leave-no-stone-unturned/scripts/map.sh: options --scope (repeatable), --exclude, --focus; focus-hits column; untracked non-ignored files included; components named below a single scope folder (I5, D3)
- SKILL.md, phases/1-map.md, 3-hunt.md, 4-verify-report.md, rubric.md: aim flags (path ..., --focus, --only, --exclude); tests rule per Q3 (b); report gains "Answer to your focus"
- templates/review-report.md: Aim line and "Answer to your focus"; README.md: usage line and paragraph

## Verification
- bash tests/check_skill.sh → PASS (2026-11-30)
- map.sh and tree-guard.sh run on this repo → MAP.md written, tree SAME (also with an outside --out path)

### Owner checks
- [ ] run /a:rootcause-leave-no-stone-unturned on a real project with claude --plugin-dir and read report.md
- [ ] confirm the depth cut-offs and N feel right on a large repo
- [ ] live-check the aim flags: --focus "<a real issue>", one folder, --only simplify, and --resume after changing the aim
- [ ] decide whether /a:status should list a review in progress

## Build review
### 2026-11-30 · round 1 · fresh review, host instruction files visible
- Self-check: build matches plan (done earlier; Report section absent, Plan head used); checks ran and pass (done now: check_skill.sh PASS, map.sh and tree-guard.sh reproduced); Done criteria: live run not met (gap, Owner check).
- Invariants: Identity Pass · Evidence Pass (after Fail 2 fixed) · Completion Not assessable (phases 2 to 5 never run; Owner check) · Authority Fail · Sequence Pass.
- Known failure patterns: no pattern store exists; F-20261130-01 symptom absent; rest Not assessable.
- Fail F-20261130-02 (Evidence): tree-guard false CHANGED. Fixed, seen failing then passing (SAME for a write in the review folder, CHANGED for a real edit).
- Fail F-20261130-03 (Authority): phase 4 and rubric allow running tests, SKILL.md forbids. Goes to the user as Q3; not changed.
- Not fixed, noted for the live run (reviewer's other findings): [path] scope not enforced by map.sh; map covers tracked files only (new untracked code is missed); card reuse hashes staged blobs only; guard misses gitignored paths and cannot limit subagents; map.sh swallows tool failures and the Tools line means "on PATH"; the dormancy test checks text, not the harness; rank uses sqrt(loc) but docs say size; docs folder hardcoded in map.sh filter.
- Fail 3 fixed per Q3 (b): phase 4:10 and rubric.md:7 now say a declared check only; reviewer grepped all skill files and templates, no sentence allows otherwise.

### 2026-11-30 · round 2 · fresh review, host instruction files visible
- Round-1 fixes confirmed by running them (tree-guard SAME / CHANGED / NOT-GIT / NO-SNAPSHOT; tests rule consistent). Targeting confirmed by running: whole, one scope, two scopes, file scope, ./x/, path with a space, no git, bad scope (exit 2), exclude-all (exit 3), hostile focus (no side effect). check_skill.sh PASS.
- Invariants: Identity Pass · Evidence Pass · Completion Not assessable (phases 2 to 5, --only, --focus text, --resume with a changed aim: never run live; Owner check) · Authority Pass · Sequence Pass. No Fail.
- Minor, not fixed (listed for the live run): a scope holding only binaries gives a phantom 0-file component (map.sh:37-42); a focus with no word of 3+ letters is silently ignored and reads as "no hits"; an invalid --exclude regex reports "left no files"; a backslash in --scope breaks awk; a tracked file deleted from disk is counted; jscpd, lizard and gitleaks ignore scope and exclude; docs folder hard-coded to _docs/review; Tools "+" means on PATH only.

## Links
- Spec: d:\tmp\spec-rootcause-leave-no-stone-unturned.md
- Comparison: d:\tmp\llm-compare\COMPARISON.md

## Event log
- E1 · 2026-11-30, 01:30 — skill built across earlier turns (see User summary › What happened); not logged step by step at the time.
- E2 · 2026-11-30, 01:36 — user: "fix hook later first go build the actual work we are doing". Baseline: 30cacfc; uncommitted before this resume: README.md, tests/check_skill.sh, the new skill, templates and _docs (all this feature's). Frozen set. Header and plan file checked against git status: they agree. bash tests/check_skill.sh → PASS.
- E3 · 2026-11-30, 01:37 — step 5/6 (live run) not run by me: the skill is dormant and runs only when the user types the command, so it stays an Owner check. Went to the Check and Build review (Tier L, fresh review).

- E4 · 2026-11-30, 01:50 — fresh review round 1 returned 2 Fails and 8 notes. Fail 2 reproduced (CHANGED with outdir rv), fixed at tree-guard.sh:6, re-run SAME and CHANGED as expected, check_skill.sh PASS; incident F-20261130-02. Fail 3 confirmed by reading the three lines; incident F-20261130-03; Q3 opened.

- E5 · 2026-11-30, 02:10 — Q3 answered (b). Fixed phase 4:10 and rubric.md:7. Added targeting (I5): map.sh --scope/--exclude/--focus, phase and SKILL.md text, report template, README. Tested on this repo: whole (64 files), --scope hooks (16), two scopes plus focus ("tree guard rank" → skills 42 hits, templates 2), bad scope exit 2, exclude-all exit 3, unknown option exit 2, hostile focus text harmless; check_skill.sh PASS. Found and fixed on the way: scoped run on the new untracked skill mapped nothing (tracked-only listing); GNU grep 3.0 on Git Bash aborts on -i with several -e (one ERE used).
- E7 · 2026-11-30, 02:25 — .gitignore restored on the user's word (git checkout -- .gitignore). Review round 2 reported no Fail: Build review Sound (Owner checks open); Phase Realign.
- E6 · 2026-11-30, 02:12 — noticed .gitignore is deleted in the working tree (tracked, ` D`). Not done by this build as far as the log shows; not restored; reported to the user.

## Current state

- Updated: 2026-11-30 01:30
- Read to continue: Plan head, Verification › Owner checks
- Working tree: uncommitted in d:\tmp\lean-publish: README.md, tests/check_skill.sh, skills/rootcause-leave-no-stone-unturned/ (new), templates/review-card.md and review-report.md (new), _docs/ (new, these records)
- Context not recorded elsewhere: none
