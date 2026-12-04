---
Feature: 4 · Skill rules from the ML failure report (no silent deviation, checks stop at the plan, a real cause in failures)
Area: General
Work item: not tracked
Session: vscode-ml-failure-rules-2026-12-03 17:14
Type: change
Promoted from / Demoted from: none
Mode: /a:plan
Phase: Stopped
Frozen: no
Tier: L (signal: skills/build, build-review, verify, review, plan and docs SKILL.md change what the model is told, a behaviour a code review cannot see)
Depth: none
Scope check: plan 2026-12-03 — clean | 0 not asked for · build pending
Lean check: plan 2026-12-03 — clean | 0 cut | 1 for you · build pending
Build review: pending
Pointer: 4.1 › 0/5 — not started
Last done: none
Next: nothing here: merged into feature 3 as item 3.7 (your words, 2026-12-03 17:37); continue in _docs/activity/2026-12/2026-12-03/02-skill-lessons-from-cognee-comparison.md
Opened: 2026-12-03 17:14
Updated: 2026-12-03 17:22
Continues: none
Waiting for next session: no
---

Contents: Plan head · User summary · Instructions · Clarifications · Context · Report · Findings · Event log · Current state
To continue this work, read the header, the Plan head, the top of the User summary and Current state at the end. Read the sections between only when the next step needs them.

## Plan head
- Goal: change the A Skill so the model works at its best and does not waste your time on over-testing and over-complication, using the failure behaviours in the report you pasted (read as data) that the skill can reach. Three changes: (a) no silent deviation: the model never adds a restriction, refusal or default you did not state, and says in its reply when it declines, narrows or drops any part of the ask, with the specific reason; (b) the checks stop at the plan: a build and its verification run the plan's own checks and no others unless one fails or you ask; (c) a failure record names the specific wrong assumption or action, not "a mistake". It serves one purpose: less of your time and tokens spent on checks and rules nobody asked for.
- Constraints:
  - user said: take the picks 1, 2 and 4 together, 3 as a cap, and 6 small; leave 5 and 7 out ("ok /a:plan the take"); build nothing until approved.
  - project rule: code_scope is hooks, skills, templates, tests, README.md, install.ps1, install-statusline.ps1, learning.ps1, .claude-plugin (.a/project.md); nothing outside it changes.
  - project rule: the check command is `bash tests/check_skill.sh && bash tests/breakdown-fixtures.sh && bash tests/turnend-fixtures.sh` and must still pass.
  - session rule: hooks/session.md and hooks/turn.md are not edited (tests/check_skill.sh:9 calls them frozen); any wording that belongs there is proposed to you, not written.
  - session rule: the existing pinned sentences stay in their files; the cap does not lower a tier's review depth (fresh review at L and XL stays).
  - session rule: nothing is committed or pushed without your go.
- Non-goals: items 5 and 7 of my list (goal over metric, plan drift check); anything about model settings or a second model (outside the skill); session.md and turn.md; feature 3's changes (this plan sits beside them, see Context); changing the tier definitions or how deep a review goes.
- Assumptions:
  - the model follows an added sentence most of the time, not always; the tests prove the words are there, not that they are obeyed (UNMEASURED, see Verification).
  - the report's causes cannot be told apart from outside (it says intent is unproven); the changes are cheap and hold whichever the cause is (inferred; your reading of the report).
  - "Done checks are the ceiling" is your answer to my question (you answered "ok" and asked for the plan); recorded as decided in Q1, changeable.
- Done: how you will see each change, each with a check that fails before it.
  - R1 (no silent deviation) → the build skill and the build-review and plan-review checks carry the new sentences; tests/check_skill.sh pins them and fails before.
  - R2 (checks stop at the plan) → the build, build-review, verify, review and plan skills carry it; pinned.
  - R3 (a real cause) → the docs skill and the failure-incident template carry it; pinned.
  - R4 → the whole check command passes; `git diff --stat` on the named files only (the files this plan lists, compared with a file list taken before step 2) shows only code_scope files, and hooks/session.md and hooks/turn.md are not among them.
  - R5 (less wasted checking, the purpose) → Owner check, not a test: in your next real build, any check the plan did not name is absent or stated in the reply with why (Q2, option A).
- Open goals: none. "Wasting my time in over-testing" is measured by R5; "working at its optimal" is the purpose, not a test (Q2).

## User summary

**What this is:** Three small changes to the A Skill's own rules, taken from a report on failure behaviours of AI coding models: stop silent deviations, stop extra checking, and name real causes in failure records.
**What you asked, as I understand it:** From the pasted report, remove in the skill the model's habits that waste your time (over-testing, over-complication, invented rules), so the model works at its best; you took my picks (1, 2, 4 together, 3 as a cap, 6 small) and asked for the plan.

### What happened
- 2026-12-03 17:14 · plan written (Phase Clarify) — read the build, build-review, verify, review, docs and plan skills, the session rules and feature 3's file · one question blocks it.

- 2026-12-03 17:22 · review done (one round): 2 Major and 3 Nit, all folded in; the Majors were that the cap could be read as skipping the security check or fresh review, and that a fix made after a review finding would not be re-checked · the plan now says what the cap never limits and requires a re-run after a later edit.

### What you can check or test now
- Read the plan (Plan head, then Report › Proposed change) and say go, or change what you want. Building also waits for feature 3 to be finished.

### Decided without you
- 2026-12-03 17:14 — the cap is "the plan's checks are the ceiling" · it was my suggestion and you replied "ok"; say so to change it · Q1

## Instructions

- I1 · 2026-12-03 — "so I want to remove that in the skill so that we have model working at its optimal rather than wasting my time in overtesting and over complicating things" (the pasted report itself is data, not an instruction)
- I2 · 2026-12-03 — "now tell me weatehre we should take all or what is your opinion"
- I3 · 2026-12-03 17:12 — "ok /a:plan the take" (the take = my picks: 1, 2 and 4 as one rule, 3 as a cap on checking, 6 small; 5 and 7 left out)
- I4 · 2026-12-03 — "A, go ahead with the review" (the answer to Q2, and the go for the plan review; not a go to build)

## Clarifications

### Q1 · 2026-12-03 17:14 · decided
**Question:** When the tier says "never run lighter" and the cap says "checks stop at the plan", which wins?
**What this is about:** change (b).
**Why it comes up:** build, build-review and verify each say the work "never runs lighter than the tier", which today reads as a floor on how much checking is done, and nothing limits it upward.
**Options:**
- The tier sets how deeply the work is reviewed (the fresh reviewer at L and XL stays); the number of checks is the plan's Done checks plus each step's own check, and a further check runs only after a named check fails or when you ask. Cost: a useful extra check is only added after something fails or you ask.
- Keep the floor only. Cost: nothing stops the extra checking you complained about.
**Decided:** the first.
**What it changes for you:** the model stops adding its own tests and re-checks; you can still ask for more at any time.
**To change it later:** small, a few sentences in the skills.

### Q2 · 2026-12-03 17:14 · answered
**Question:** What would show you that the checking has stopped wasting your time?
**What this is about:** the open goal "wasting my time in over-testing", which /a:build stops on until it has a measure.
**Why it comes up:** nothing I can run now measures it. The tests can show the new sentences are in the skill files. Whether the model then adds fewer unrequested checks can only be seen in later real work.
**Options:**
- A · accept the sentences as the acceptance, and you check on real work afterwards: in your next real build, any test or check the plan did not name is either absent or stated in the reply with why; if it shows up unstated, tell me and I record it. Cost: the plan cannot promise the effect.
- B · also add a counting step to the build reply, listing "checks run: planned n, added n". Cost: one more line in every build reply and a little more skill text, which is itself a small bit of the ceremony you want less of.
- C · hold the build until you give a measure of your own. Cost: delay.
**Suggested:** A: it is enough to see whether the change works, and does not add ceremony.
**To change it later:** small.
**Answer:** "A, go ahead with the review" (2026-12-03) — option A: the pinned sentences are the acceptance; you check real work afterwards. Effect: Done gains R5 (an Owner check); the open goal is settled; the review runs.

## Context

- Constitution: _docs/constitution.md holds only the template's examples; nothing binds beyond the session rules and .a/project.md. Decisions: _docs/decisions.md has no entry for skills or checking (searched: skill, check, tier). Known failures: _docs/lessons.md has no P block; no global patterns file (searched for the area).
- Session rules that already say part of this (not edited, hooks/session.md): line 22 "Do the size of task the user asked for, nothing more"; line 26 "Change only what the ask needs"; line 27 "never ... settle a decision about ownership, scope or exclusions without asking"; line 29 "When your plan or code departs from one, say so and ask"; line 42 NOTHING SILENT; line 48 "Take the depth the task needs and no more". The failure is that the skill files, where the model works step by step, do not repeat them at the moment they apply, and three skill lines push the other way (floor on checking, see the Trace).
- Beside feature 3: feature 3 (skill lessons from the Cognee comparison) is built and its final check and build review are not done. It edits skills/build, docs, plan, review, build-review, rootcause, close, prepare-clear and tests/check_skill.sh, all uncommitted, and this plan edits most of the same files.

## Report

### What was asked
Remove, in the skill, the model habits that waste your time (over-testing, over-complication, inventing rules), using the report as data. Reading taken: only the behaviours the skill can reach; model training, settings and a second model are not the skill's. Picks per your "ok": 1, 2 and 4 as one rule, 3 as a cap, 6 small.

### What exists today
- Rules already in the session rules (see Context), but not in the step files.
- skills/build/SKILL.md:9 "Rigor is the header's Tier ...; the build and its review never run lighter without the user's recorded word"; step 3 runs the step's check; step 4 stops for anything that "settles something only the user decides"; step 5 "Run every Done check".
- skills/build-review/SKILL.md:11 "Never run lighter than that unless the user recorded a downgrade"; section 1 "The verification tests were done"; Authority invariant (line 31) lists widened, narrowed, reinterpreted, given a new default, decided for the user.
- skills/verify/SKILL.md:9 "Never run lighter than the Header's Tier"; step 4 "Run again only what changed since".
- skills/review/SKILL.md check 5 "Lean: nothing duplicates what exists." skills/plan/SKILL.md step 6 Verification "the checks, and the one check left behind if none exists".
- skills/docs/SKILL.md Failure records: "A raw incident may carry a LIKELY or HYPOTHESIS cause, labelled"; templates/failure-incident.md line 16 `Cause: <cause> · <CONFIRMED | LIKELY | HYPOTHESIS>`.
- tests/check_skill.sh pins sentences in three blocks (pins, pins2, pins3 added by feature 3).

#### Trace: where checking gets added
| # | Where (path:symbol) | What arrives | What leaves | Notes |
| --- | --- | --- | --- | --- |
| 1 | skills/plan/SKILL.md step 6 Verification | the Done lines | the checks the build must run | no limit on how many |
| 2 | skills/build/SKILL.md step 3 and step 5 | the plan's checks | every step check and "every Done check" run | a floor, no ceiling; the tier line (9) reads as "more is safer" |
| 3 | skills/build-review/SKILL.md section 1, then fresh review at L | the build | re-reads checks, a reviewer that "runs check commands yourself" | the fresh reviewer's run is review, kept |
| 4 | skills/verify/SKILL.md step 4 | the recorded checks | "Run again only what changed", "never lighter than the Tier" | cap only on re-runs |

#### Boundaries
| Boundary | Where | Risk if the change is wrong |
| --- | --- | --- |
| tier floor against the cap | build:9, build-review:11, verify:9 against the new sentences | a reader takes the cap as permission to skip review at L; handled by saying the tier sets review depth and the fresh review stays |
| a restriction the model makes up | build step 4 | the sentence is too broad and stops normal engineering decisions; handled by tying it to what you did not state and to asking |
| shared files with feature 3 | the files listed in Context | an edit lands in text feature 3 is still changing; handled by Needs: feature 3 finished first |
| a failure record's Cause | skills/docs, templates/failure-incident.md | an unknown cause is forced to look known; handled by HYPOTHESIS plus what would show the cause |

Neighbour read: skills/build/SKILL.md, skills/build-review/SKILL.md, skills/verify/SKILL.md, skills/review/SKILL.md, skills/plan/SKILL.md (from the copy loaded this turn), skills/docs/SKILL.md, templates/failure-incident.md and tests/check_skill.sh, each read in full in this chat in the state feature 3 left them; feature 3's file read for its Items, Changes and Event log (E8 to E14).

#### Caller inventory
| Changing | Callers and consumers (path:symbol, found by search) | Accounted for in the plan? |
| --- | --- | --- |
| build step 4 and 5 sentences | tests/check_skill.sh pins "A plan being ready is never a go.", "Baseline:", "run every Live facts command again" (lines 61, 89, 109); README skills table | yes: those lines are not edited; README has no row naming these sentences (E4) |
| build-review Authority invariant | pins "4. Authority:" (line 72) | yes: the line start stays |
| docs Failure records | pins "Area and Symptom lines", "the recording stage adds this one to the pattern" (lines 113-114) | yes: a new bullet only |
| review check 5, plan step 6, verify step 4 | no pin on those lines | yes |
| templates/failure-incident.md Cause | hooks/analyse.sh:150 reads the Cause field by name (field "$f" Cause) and hooks/analyse.sh:173 lists it among the fields; no other script, test or README row parses it (searched hooks, tests, installers, README, skills for "Cause:" and "failure-incident") | yes: the line keeps its field name and the " · <CONFIRMED \| LIKELY \| HYPOTHESIS>" ending |

### Assessment
Sound, with one limit. The three changes answer behaviours the report describes (invented rules, silent narrowing, stalling on extra checks, empty apologies), and the session rules already forbid them; the gap is that the step files do not say it where the model works, and three lines read as "more checking is safer". The honest limit: sentences change what the model is told, not what it does. Cost: nine short sentences and one block of pins, no new file, no new dependency.

### Instruction check
- I1 (remove over-testing and over-complicating): honoured by R2 and R1.
- I3 the picks: honoured; 5 and 7 left out.
- "No hooks/session.md or turn.md edit": honoured; nothing needs proposing there.
- The skill's own rule "never lighter than the tier": reconciled in Q1, not removed.

### Solution quality
Tactical but proportionate: prompt rules with pins are what this skill can do. A well-run team would also measure real sessions afterwards; that is the Owner check, not a harness.

### Proposed change
One slice, 5 steps. Needs: feature 3 finished (its final check and build review), because both edit the same skill files and tests/check_skill.sh. "Pins" means sentences added to tests/check_skill.sh as a fourth block.
1. tests/check_skill.sh: add the pins4 block with the fragments below. Check: `bash tests/check_skill.sh` fails listing each missing sentence (seen failing before the edits). Before step 2, take a list of the files this plan edits and their checksums, for R4.
2. skills/build/SKILL.md. Step 4 gains: "Never add a restriction, refusal or exclusion to the user's request that the user did not state: if the work seems to need one, ask. If you decline, narrow or drop any part of what was asked, say so in your reply, and in any summary or update you write, with the specific reason." (The existing rule for a default stays as it is.) Step 5 gains: "The checks stop at the plan. Run the step checks and the Done checks and no other test, fixture, study or re-check; the Tier sets how deeply the work is reviewed, not how many tests are added. A further test runs only when a named check fails or the user asks, and the reply says what was added and why. An edit made after a check ran re-runs the plan's checks that cover it. This limits only the tests you add: never the build review, the security check, the fresh reviewer, the known-failure look-up or a check the session rules require." Check: the pins pass; read-back shows steps 1, 3 and the lines pinned by earlier blocks unchanged.
3. skills/build-review/SKILL.md section 1 ("The verification tests were done") gains "The cap on added tests (the build skill, step 5) does not limit this review, the security check, the fresh reviewer or the known-failure look-up."; its Authority invariant reads "widened, narrowed, withheld, reinterpreted". skills/verify/SKILL.md step 4 gains "The cap on added tests (the build skill, step 5) does not limit this check, the invariants or the known-failure look-up." skills/review/SKILL.md check 5 reads "Lean: nothing duplicates what exists, and no step or check goes beyond what a Done line needs." skills/plan/SKILL.md step 6 Verification gains "each check proves a Done line; none is added for comfort". Check: pins pass; read-back.
4. skills/docs/SKILL.md Failure records: a bullet "Cause: the specific wrong assumption or action (what was believed or done, and what was right); "a mistake", "my bad" or an apology is not a cause: write it as HYPOTHESIS with what would show the cause." templates/failure-incident.md line 16: `Cause: <the specific wrong assumption or action, not "a mistake"> · <CONFIRMED | LIKELY | HYPOTHESIS>`. Check: pins pass.
5. Run the full check command; read each edit back; `git diff --stat` on the named files only. Check: exit 0; the named files are all in code_scope; hooks/session.md and hooks/turn.md are not among them; README needs no edit (it lists these skills without sizes or sentences, E4), and a search of README for each changed file name confirms it.

Pins (fragments, each verbatim in its file): skills/build: "Never add a restriction, refusal or exclusion", "The checks stop at the plan." and "re-runs the plan's checks that cover it"; skills/build-review: "does not limit this review" and "withheld, reinterpreted"; skills/verify: "does not limit this check"; skills/review: "beyond what a Done line needs"; skills/plan: "none is added for comfort"; skills/docs: "is not a cause"; templates/failure-incident.md: "not \"a mistake\"".

Build order: after feature 3 is finished, 1 first (written to fail), then 2, 3 and 4 (they share no file), then 5. Riskiest step: 2, the cap sentence, read wrongly as permission to skip review, the security check or a failing check; the last sentence of step 5's addition, and the matching lines in build-review and verify, guard that.

### Alternatives
- Do less: only the cap sentence (step 2, second half) and the deviation sentence. Costs: leaves the review-side and verify-side lines that push towards more checking, and the empty-apology gap.
- Put the rules in hooks/session.md instead. Costs: breaks the frozen-file convention; the model also reads session.md once, not at the step. Not chosen; nothing to propose there.
- A hook that counts checks and warns. Costs: a new script, test and README entry for a count the plan already gives; heavier than the problem.
- Add a "checks run: planned n, added n" line to every reply (Q2, option B). Costs more ceremony; left to Q2.

### Reuse candidates
| Need | Candidate (path:symbol) | Match | Decision |
| --- | --- | --- | --- |
| a stop for unstated decisions | skills/build/SKILL.md step 4 | close | extend in place |
| say deviation in the reply | skills/build/SKILL.md step 4 ("list it in the final reply") | close | extend in place |
| the deviation test in review | skills/build-review/SKILL.md Authority invariant | close | add one word |
| Lean check in plan review | skills/review/SKILL.md check 5 | close | extend |
| cause labels | skills/docs/SKILL.md Failure records (CONFIRMED, LIKELY, HYPOTHESIS) | exact | use them |
| pinned sentences | tests/check_skill.sh pins blocks | exact | a fourth block, same form |
| session rule text | hooks/session.md lines 22, 26-29, 42, 48 | exact | refer, do not copy, do not edit |

### Impact
- Skill text edits: each skill is loaded whole when used; the added sentences cost a few hundred tokens in total.
- Callers: only pins, README and the template; no script reads the new text (Caller inventory).
- Stored data: no record is rewritten; the template change affects only new incidents.
- Could break: a reworded pinned sentence fails the guard on purpose; the cap read as skipping review (guarded in the wording); an edit landing in feature 3's unfinished text (guarded by Needs).
- Reversible: by git; small.

### Verification
- R1 → pins for the build step 4 sentence and the Authority word fail before and pass after (steps 1, 2, 3) → proves the words are present, not that the model obeys them.
- R2 → pins for the cap in build, build-review, verify, review and plan (steps 1, 2, 3).
- R3 → pins for the cause bullet and the template (steps 1, 4).
- R4 → the full check command exits 0; `git diff --stat` on the named files shows only code_scope files; hooks/session.md and hooks/turn.md unchanged (step 5).
- UNMEASURED: whether a model in a real session adds fewer unrequested checks, states what it dropped, or names a real cause; what would measure it is Q2.

#### Owner checks
- [ ] In your next real build, see whether any check the plan did not name was run, and whether the reply says so when one was; tell me if one went unstated.

### After the change
- A build stops at the plan's checks and says when it adds one; a decline or a dropped part of the ask is stated with its reason; a failure record gives a real cause or says it is a hypothesis.

### Requirements (the outputs another step consumes)
- Pins: each fragment appears verbatim in its file; a reword fails check_skill.sh and names the file.
- Cause line in a failure record: a specific wrong assumption or action, or a HYPOTHESIS with what would show it; missing or an apology only is a defect found by the next failure lookup.

### Decisions needed
Q2 (what shows the checking has stopped wasting your time). Q1 is decided and can be changed.

## Findings

Review round 1, 2026-12-03: fresh review (a subagent that had not seen this chat; host instruction files visible). Result: no Blocker, 2 Major, 3 Nit. Both Majors cite lines I re-read (skills/build-review/SKILL.md:13, :18, :22 and hooks/session.md:59). Each Major is to be recorded as a raw incident (Stage review) as the docs skill says (see Event log E6).
- 1 · Major · FIX — the cap sentences in build-review and verify were bare and could be read as permission to skip the security check, the fresh reviewer, the invariants or the known-failure look-up, which no Done line names (build-review:18, :22). The cap now says in all three skills that it limits only the tests the builder adds, and names what it never limits.
- 2 · Major · FIX — "a further check runs only when a named check fails" could let a fix made after a review finding go out without a check run after the last change (session.md:59, build-review:53). Build step 5 now adds that an edit made after a check ran re-runs the plan's checks that cover it; pinned.
- 3 · Nit · FIX — "default" was wider than build step 4's existing rule and would remove its "decide, record, list" branch. The new sentence now covers a restriction, refusal or exclusion only; the default rule is untouched.
- 4 · Nit · FIX — README step had no Done line and README lists no sizes for these skills: step dropped; its check moved into step 5 (6 steps became 5).
- 5 · Nit · FIX — R4's `git diff --stat` was mixed with feature 3's edits: now on the named files only, against a file list taken before step 2.
- Reviewer's note, accepted: no pin guards the tier lines (build:9, build-review:11, verify:9), so a bad edit there would pass the guard; this plan does not edit them. Not judged: whether the model obeys the sentences (UNMEASURED); whether feature 3's unfinished text will collide (handled by Needs).

## Event log (technical, in order, append-only)

- E1 · 2026-12-03 17:14 — User asked: "so I want to remove that in the skill so that we have model working at its optimal rather than wasting my time in overtesting and over complicating things" and later "ok /a:plan the take".
- E2 · 2026-12-03 17:14 — Read: skills/build, verify, build-review, review, docs (whole), session.md, templates/work.md, failure-incident.md, .a/project.md, tests/check_skill.sh, feature 3's file, board and ledger; clock 17:14; highest feature number 3, so this is 4; git status shows feature 3's edits uncommitted in the same files. Found: the session rules already carry the principle (lines 22, 26-29, 42, 48); the step files do not, and build:9, build-review:11, verify:9 read as a floor on checking.
- E3 · 2026-12-03 17:14 — Count first: three changes that share files (build, build-review, verify, docs) and cannot ship alone with separate checks: counted as one deliverable, under the two-deliverable limit; the draft has 6 steps.
- E4 · 2026-12-03 17:20 — searched hooks, tests, installers, README and skills for "Cause:" and "failure-incident": only hooks/analyse.sh (lines 3, 150, 173) reads the Cause field, by name; README names the build-review and verify skills at lines 11-12 and 105-108 without sizes, so build step 5 is a check, not a likely edit. corrects the Caller inventory's earlier "see E4" before this search was run.

- E5 · 2026-12-03 — Q2 answered "A, go ahead with the review": recorded as I4; R5 added to Done; Open goals none. Review round 1 started with a fresh subagent.
- E6 · 2026-12-03 17:22 — Review round 1 returned (no Blocker, 2 Major, 3 Nit); folded in as under Findings. Re-read the cited lines before accepting (build-review:13, :18, :22; session.md:59: all as the reviewer said).
- E7 · 2026-12-03 17:22 — raw incidents written for the two Majors (Stage review): F-20261203-07 (finding 1) and F-20261203-08 (finding 2) in _docs/failures/raw/2026-12/, read back. No earlier incident shares the cause (searched the Symptom lines). The Event log line E4's "corrects" note above stands.
- E8 · 2026-12-03 17:22 — plan reached Phase Gate; Pointer 0/5; step count is 5 after the README step was dropped.

## Links

- Merged into feature 3 (2026-12-03 17:37, the user's "lets combine feature 4 and 3"): its three rules are item 3.7 of _docs/activity/2026-12/2026-12-03/02-skill-lessons-from-cognee-comparison.md; this plan's Q1 and Q2 are Q11 and Q12 there; its review findings are carried under that file's Findings. Incidents F-20261203-07 and F-20261203-08 stay as written.

## Current state

- Updated: 2026-12-03
- Read to continue: Plan head, Report › Proposed change, Findings
- Working tree: feature 3's uncommitted edits are present in the same files; this plan has changed nothing but its own records
- Context not recorded elsewhere: Q1 and Q2 answered; review round 1 done and folded in; nothing approved; build waits for feature 3 to finish and for your go
