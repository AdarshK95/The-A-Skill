---
Feature: 6 · New phase flow after the build review: Review_ok or pending_realign
Area: General
Work item: not tracked
Session: claude-code-6-phase-flow-2026-12-03
Type: change
Promoted from / Demoted from: none
Mode: /a:plan
Phase: Closed
Frozen: 03 Dec 26
Tier: L (signals: skills/*/SKILL.md and hooks/start.sh are prompts and resume logic, a behaviour a code review cannot see; it also reverses the logged flow "Realign then verify or close")
Depth: none
Scope check: plan 03 Dec 26 — clean · build 03 Dec 26 — clean
Lean check: plan 03 Dec 26 — clean · build 03 Dec 26 — clean
Build review: Sound once fixed (round 1, fresh reviewer, 03 Dec 26; Owner check open)
Pointer: 6.1 › 7/7 done
Last done: steps 1 to 7
Next: none (closed)
Opened: 03 Dec 26, 08:00 PM
Updated: 03 Dec 26, 08:00 PM
Continues: none
Waiting for next session: no
---

Contents: Plan head · User summary · Instructions · Clarifications · Context · Report · Items · Changes · Verification · Build review · Event log · Current state
Closed record; follow-up work starts a new feature with Continues: #6

## Plan head
- Goal: after the build review the work has one of two states, set by the review itself. Review_ok: the review found nothing open. pending_realign: the review found issues; the work stops, and only the user's yes sends it to /a:build to fix them, then back to the build review. /a:verify runs only from Review_ok, and /a:close runs only when the state is Review_ok. Nobody has to remember which of "Realign" or "Verified" means what.
- Constraints: names are the user's (Review_ok, pending_realign, I2); close runs only at Review_ok (user said, I2); the "Realign" section of a feature file keeps its meaning, a plan that must be realigned to a changed goal (user said, I1); every skill still ends in a hard stop; nothing is built before the user's go; hooks/session.md and hooks/turn.md stay frozen.
- Non-goals: changing the build review's checks or what counts as Sound, Shallow or Sound once fixed; changing any other phase (Start to Implement, Stopped, Closed); renaming the Realign section of the feature template.
- Assumptions: awaiting the user: Verified goes away as a phase (Q1, decided but changeable); old feature files that say Realign or Verified are still read correctly (Q2).
- Done: R1 build review sets Review_ok when no gap and no open Fail, pending_realign otherwise; R2 /a:build resumes from pending_realign only after the user's yes, fixes, sets Implement and ends at the build review again; R3 /a:verify runs only at Review_ok; a failed check sets pending_realign; R4 /a:close refuses every Phase except Review_ok; R5 a new session shows the right next step for Review_ok and pending_realign (and for old Realign and Verified files); R6 no skill, hook, README line or test still says Realign or Verified as a phase, apart from the two legacy mappings.
- Open goals: none

## User summary

**What this is:** the phase after the build review, changed so that a clean review reads Review_ok and a review with issues reads pending_realign.
**What you asked, as I understand it:** after the build review, only if it found issues the work waits as pending_realign; after your yes it goes to build, then build review again, then verify; when all is fine, close. Close runs only at Review_ok.

### What happened
- 03 Dec 26, 08:00 PM · plan written · nothing built

### What went wrong or needs your attention
- none

### Decided without you
- 03 Dec 26, 08:00 PM — a failed /a:verify sets pending_realign too, and a passed one leaves Review_ok, so there is no separate Verified phase · it is the only reading where close runs only at Review_ok · asked as Q1

### Changes of direction
- none

### What you can check or test now
- nothing yet

## Instructions

- I1 · 03 Dec 26 — "this is swrong realign is the phase or skill when i ahve a plan that needs realigining to a different or changed goal"
- I2 · 03 Dec 26 — "after build review is complete and make it as so build rewview complete and only if review found some issues then only pending realign after realign then next step is build and then build verify and if all ok then next will be close" / "Review_ok and other condition pending_realign. Q2: close can only run once the status is set to Review_ok"

- I3 · 03 Dec 26 — "Q1 yes, Q2 first option, Q3 yes, go ahead"
- I4 · 03 Dec 26 — "waive owner check and close feature 6"

## Clarifications

### Q1 · 03 Dec 26, 08:00 PM · answered: yes
**Question:** what happens to the old Verified phase, and what does /a:verify do when it finds a problem?
**Options:**
- Drop Verified. A passed verify is only recorded under Verification and the work stays Review_ok; a failed verify sets pending_realign, so it goes the same way as a failed review. Costs: the header no longer shows by itself that verify ran (the Verification section does).
- Keep Verified between Review_ok and close, close then accepts Review_ok or Verified. Unproven lines never move the phase, only failed ones do. Costs: a third state, and "close only at Review_ok" is no longer true.
**Suggested:** drop it. It is the only reading where close runs only at Review_ok, as you said, and where a problem found anywhere takes the same path.
**Answer:** (see the heading)
**What it changes for you:** after /a:verify passes, the Phase still says Review_ok.
**To change it later:** small — one line in the verify skill, one in docs, one in start.sh.

### Q2 · 03 Dec 26, 08:00 PM · answered: first option
**Question:** two feature files already sit at Phase Realign (feature 1, file 2026-11-30/01-whole-project-review-skill.md, and feature 3, file 2026-12-03/02-skill-lessons-from-cognee-comparison.md; feature 4's file is Stopped) in the old meaning "built and reviewed". How should they be treated?
**Options:**
- Read an old Realign as Review_ok and an old Verified as Review_ok, in the session-start text only; the files stay as they are and you change their line when you next work on them. Costs: two legacy words stay in hooks/start.sh, the board rows for features 1 and 3 keep saying Realign, and an old Verified file loses the fact that verify ran (it stays in its Verification section).
- Edit the two feature files and the board now to Review_ok. Costs: two feature files and two board rows (_docs/board.md lines 11 and 14) edited outside this feature, and feature 3's own record is edited in the middle of its verify.
- Do nothing: old files give "read the header, then ask". Costs: session start no longer offers to continue them.
**Suggested:** the first. It touches no other records and nothing is lost.
**Answer:** (see the heading)

### Q3 · 03 Dec 26, 08:00 PM · answered: yes
**Question:** may the build add one case to tests/start-fixtures.sh (a Review_ok file, a pending_realign file and an old Realign file give the right next-step text), besides the sentence checks in tests/check_skill.sh that every skill change here already carries?
**Options:**
- Yes, one small case. It is the only way to see session start name the right next step.
- No fixture; only the sentence checks. Costs: the session-start text is only checked by reading it.
**Suggested:** yes, one case, because hooks/start.sh is the only place a wrong word would not show up in any skill file.
**Answer:** (see the heading)

## Context

- Docs skill, Continuing by Phase (skills/docs/SKILL.md:66-75) is the one table that says which skill continues each Phase; hooks/start.sh resume_for repeats it for new sessions.
- Constitution and lessons: no rule binds the phase names; decisions.md has no entry on them (E2).

## Report

### What was asked
Rename and re-order what follows a build review: clean gives Review_ok; issues give pending_realign, which stops for the user, then build, then the build review again, then verify, then close, and close is allowed only at Review_ok. Taken as: this changes the phase names and the move rules only, not what the review checks.

### What exists today
- skills/build-review/SKILL.md:9 runs "only at Phase Implement, Realign or Verified"; :67 sets "Phase: Realign" when clean, else Phase: Implement.
- skills/verify/SKILL.md:9 runs "only at Phase Realign or Verified"; step 6 (line 18) sets Phase: Verified.
- skills/close/SKILL.md:9 step 1 needs "Phase is Realign or Verified".
- skills/docs/SKILL.md:21 lists the phases; :73-74 Continuing by Phase says "Realign: built and reviewed" and "Verified: /a:close"; :35 uses Realign for the section's meaning (kept).
- hooks/start.sh:57-58 maps Realign* and Verified* for a new session.
- skills/build/SKILL.md step 1 resumes only Approved or Implement; README.md:168 names Realign in the feature-file row; templates/work.md:98 has the Realign section (kept).
- Searched Realign|Verified|Review_ok|pending_realign over skills, hooks, templates, tests, README, installers (E1). tests/check_skill.sh pins no phase name; tests/start-fixtures.sh:15 uses Phase: Implement only.

### Assessment
Sound as stated. It removes the confusion that made "Realign" mean two things (the section and the built-and-reviewed phase), and puts the stop where the user wanted it. Cost: a few small prompt edits and one hook edit; no logic beyond a case pattern.

### Instruction check
- I1: honoured. The Realign section keeps its meaning; the phase of that name goes away (step 6).
- I2: honoured (steps 2 to 5). One reading is decided, not asked: a failed verify sets pending_realign (Q1).

### Solution quality
Robust: one state table (docs Continuing by Phase) that the other files point to, rather than each file restating it.

### Proposed change
One item, 6.1. Needs: nothing. Each step names its files; each skill step's check is its sentence pin in tests/check_skill.sh, seen failing before the edit.

6.1 · New phase flow
1. Pins first: add to the pins3 block a check that fails when "Phase: Realign" or "Phase: Verified" appears in skills/ or hooks/ outside the legacy lines of hooks/start.sh, and add of tests/check_skill.sh sentences for steps 2 to 5 and the docs lines of step 6 (build-review sets Review_ok and pending_realign; build resumes from pending_realign after the user's yes; verify runs at Review_ok and a failure sets pending_realign; close only at Review_ok; docs Continuing by Phase). Run: they must fail.
2. skills/build-review/SKILL.md (unchanged: the review still fixes a Fail itself and re-reviews, and "Sound once fixed" still counts as clean, so Review_ok follows Sound, Sound (Owner checks open) and Sound once fixed; pending_realign follows only a gap or a Fail the review leaves open (Shallow, or pending) because it cannot fix it itself): line 9 "runs only at Phase Implement, Review_ok or pending_realign"; line 67: no gap and no open Fail → Phase: Review_ok, Next: /a:verify, or /a:close on the user's word; otherwise Phase: pending_realign, Next names the first gap, then stop: the user's yes sends it to /a:build, which fixes and ends at this review again.
3. skills/build/SKILL.md: description (line 3), the go rule (line 9) and the Phase check (line 11) also name pending_realign, only after the user's yes. Its Pointer already counts every step done, so the gaps the review listed are added as new numbered steps at the end of the item (Pointer's N grows, nothing already done is redone), Phase: Implement is set before step 2 reads, and the last step ends at the build review again.
4. skills/verify/SKILL.md: line 9 "only at Phase Review_ok" (wrong Phase: name the stage that comes first, pending_realign → /a:build); step 6: all lines verified or accepted → Phase stays Review_ok and the result is recorded under Verification; a failed check or regression → Phase: pending_realign, raw incident as today; a line that could not be run (an Owner check) stays Review_ok with the gap listed, because /a:build cannot fix it and sending it there would loop. At any other Phase it names the stage that comes first, at pending_realign /a:build.
5. skills/close/SKILL.md step 1: "Phase is Review_ok" (nothing else), the rest of the check unchanged.
6. skills/docs/SKILL.md: line 21 phase list (Implement, Review_ok, pending_realign, Stopped, Closed; Realign and Verified out); Continuing by Phase lines 73-74 replaced by Review_ok (the user chooses /a:verify or /a:close) and pending_realign (waits for the user's yes, then /a:build); line 35 reworded so Realign names only the section and a change of direction. hooks/start.sh resume_for: add Review_ok* and pending_realign*; keep Realign* and Verified* mapped like Review_ok (legacy, Q2). README.md: the size of each skill row whose file changed (build, build-review, verify, close, docs), measured, not guessed; line 168 is the section list and stays.
7. Run the full check command; add the one start fixture case if Q3 is yes. Pins all pass.

Build order: step 1 first; steps 2 to 5 in any order after it (no shared file); step 6 after them; step 7 last. Riskiest step: 6, because hooks/start.sh is the only place that decides the next step in a new session.

### Impact
- Callers: every file naming a phase is in steps 2 to 6 (E1); none outside. Stored data: the two feature files and the board rows at Realign (Q2). Reversible: yes, one commit.
- Could break: a feature file left at the old word gets "read the header, then ask" if the legacy mapping is dropped (kept, Q2).
- Nothing runs beside or supervises another system: no Neighbour read needed.

### Live facts
none

### Verification

Verify run 03 Dec 26, 09:30 PM (Phase Review_ok; nothing changed in the files since the build review's fixes).
- R1 build-review sets Review_ok or pending_realign → skills/build-review/SKILL.md:9,67 read; bash tests/check_skill.sh PASS (this run) → verified for the text, behaviour not run
- R2 build resumes from pending_realign after the user's yes → skills/build/SKILL.md:3,9,11 read; pins pass → built, not shown working (Owner check)
- R3 verify only at Review_ok; failed check sets pending_realign; unrunnable line stays → skills/verify/SKILL.md:9,18 read; pins pass → built, not shown working (Owner check); this very run followed it
- R4 close only at Review_ok → skills/close/SKILL.md:9 read; pin passes → built, not shown working (Owner check)
- R5 session start names the next step → bash tests/start-fixtures.sh 7/7 (this run), covers Review_ok, pending_realign, old Realign; the old Verified line is read only → verified (Verified legacy: built)
- R6 old phase names gone → search over skills, hooks, README, templates, tests, installers: the only hit is the check's own pattern at tests/check_skill.sh:163; the check passes → verified
- Plan: steps 1 to 7 are in the Event log (E6 to E9) and the Changes files match; no file outside Changes was edited for this feature.
- Known failures: project lessons.md has no matching pattern; the global patterns file does not exist here, so it could not be looked at.

### Owner checks

- WAIVED by the user, 03 Dec 26, 09:45 PM (I4): the lines R2, R3, R4 and the old Verified line are accepted without being shown working.
- Not shown working by me: R2 to R4 and the old Verified line (above). Finish a small feature end to end with the new flow: a clean review, then a review with a planted gap (pending_realign, your yes, build, review again).

## Event log (technical, in order, append-only)

- E1 · 03 Dec 26, 08:00 PM — Searched Realign|Verified|Review_ok|pending_realign: skills/build-review:9,67; skills/verify:9,18; skills/close:9; skills/docs:18,21,35,73-74; hooks/start.sh:57-58; README.md:168; templates/work.md:98. Tests pin no phase name.
- E2 · 03 Dec 26, 08:00 PM — decisions.md and constitution not found to bear on phase names.
- E3 · 03 Dec 26, 08:00 PM — Plan written, Phase Gate; Q1, Q2, Q3 open.
- E4 · 03 Dec 26, 08:20 PM — Fresh plan review, one round (cold read: lessons, constitution and project.md not read by the reviewer): 0 Blocker, 4 Major, all fixed in the plan (build-review keeps fixing in place; build's description, go rule, Phase check and Pointer; unproven verify lines stay Review_ok; a negative pin for R5/R6), 6 Minor handled (wrong-phase wording, board rows, README rows, file names, Verified fact, Q1 asked rather than decided).

- E5 · 03 Dec 26, 08:30 PM — Go given (I3). Baseline: d419be3; uncommitted before the build: the files in the session's git status, including the feature 3 edits to skills/build, build-review, verify, close, docs, hooks/start.sh, README.md, tests/check_skill.sh, tests/start-fixtures.sh (this session's own work, named by the plan; the build adds to them and never reverts them).

- E6 · 03 Dec 26, 08:50 PM — Step 1: 9 pins and one negative check added to tests/check_skill.sh; seen failing (10 FAIL) before the edits.
- E7 · 03 Dec 26, 08:50 PM — Steps 2 to 5: build-review lines 9, 67; build description, go rule, new pending_realign paragraph in step 1; verify line 9 and step 6; close step 1. Pins pass.
- E8 · 03 Dec 26, 08:50 PM — Step 6: docs phase list, Realign line 35 (section only), Continuing by Phase lines 73-75; hooks/start.sh resume_for (pending_realign*; Review_ok*|Realign*|Verified*); README sizes (build 7.2, build-review 9.1, verify 3.1) and two row sentences. Negative pin passes.
- E9 · 03 Dec 26, 08:50 PM — Step 7: tests/start-fixtures.sh case 5 (3 phases): 7/7 pass; check_skill PASS; breakdown fixtures 27/27. Not seen failing first: start.sh was edited before the case was added (the case was run after, not against the old file).

- E10 · 03 Dec 26, 09:10 PM — Build review, round 1, fresh reviewer (read-only): 0 Blocker, 0 Major, 8 Minor. Fixed: build pending_realign branch now runs the resume consistency check and names Verification as a gap source; "step 6" named as this skill's; Phase wording; start.sh legacy words split from Review_ok; negative check tightened (any Phase ... Realign/Verified, templates added, only the start.sh legacy line exempt; seen catching a planted line). Left: pin substring strength (accepted); the Verified legacy path not in the fixture. Result Sound once fixed. Phase: Review_ok.

## Build review

Round 1, fresh reviewer, 03 Dec 26: Sound once fixed (see E10). Not looked at by the reviewer: README sizes, feature 3's own edits, the old feature files and board rows. R2 to R4 are read, not shown working (Owner check).

- E11 · 03 Dec 26, 09:45 PM — /a:verify run (see Verification). User waived the Owner check (I4). Lesson: nothing further; the user's correction about the word Realign is global incident F-20261203-19 (pending, not distilled: one incident, not two) and the old-phase-name check now guards the fix. Closed.

## Current state

- Updated: 03 Dec 26, 08:00 PM
- Read to continue: Plan head, Clarifications
- Working tree: no code changed by this feature
- Context not recorded elsewhere: none
