---
Feature: 3 · Skill lessons from the Cognee comparison (seven changes to the A Skill)
Area: General
Work item: not tracked
Session: vscode-skill-lessons-2026-12-03 16:14
Type: feature
Promoted from / Demoted from: none
Mode: /a:plan
Phase: Closed
Frozen: 2026-12-03
Tier: L (signals: skills/*/SKILL.md and hooks/start.sh change what the model is told, a behaviour a code review cannot see; install-statusline.ps1 rewrites the user's settings.json and the status line shim would run a stored command, a machine-setup boundary)
Depth: none
Scope check: plan 2026-12-03 — clean | 0 not asked for · build pending
Lean check: plan 2026-12-03 — clean | 0 cut | 3 for you · build pending
Build review: items 3.1–3.5: Sound (Owner checks open) — 2026-12-03 18:08, round 2, fresh review (host instruction files visible); round 1 Fail 1 fixed, Fail 2 decided by the user (keep the changed check). Items 3.6 and 3.7: Sound once fixed (Owner checks open) — 2026-12-03 18:40, round 2 (the maximum at L), fresh review of the fixes; round 1 found 3 Fails and round 2 found 2, all fixed and seen passing by the check command; one decision open for the user (a broken goal in a mixed message)
Pointer: 3.7 › 5/5 done
Last done: review notes fixed on the user's word (18:51, I8); full check command PASS, 27/27, 18/18
Next: none (closed)
Opened: 2026-12-03 16:14
Updated: 2026-12-03 22:00
Continues: none
Waiting for next session: no
---

Contents: Plan head · User summary · Instructions · Clarifications · Context · Report · Items · Findings · Decisions · Changes · Verification · Build review · Event log · Current state
Closed record; follow-up work starts a new feature with Continues: #3

## Plan head
- Goal: seven changes to the A Skill, taken from the comparison of a session with the skill against one without it, so that the skill behaves this way in real use: (1) a small, tested fix at a confirmed cause is planned as Item 1 and shipped first, with a gate (a stop for the user's yes, showing the check seen failing then passing) before the rest of the tasks, which are later Items of the same plan [revised I5, I6]; (2) a message or plan holding several separate deliverables is split into Items of one plan, one Item per deliverable, as soon as the count shows it (before reading code, or when the draft passes 12 steps), never into separate plans or feature files [revised I5, I6]; (3) old facts about a running system are never read as current, and only the latest is used (the user's wording: "close the problem rather than forcing a different rule"); (4) before designing something that runs beside an existing system, that system's start, stop and failure code is read first; (5) repeated failure records of one cause end up as one pattern; (6) the tool's own logs and commands are read before theories or tests; (7) the A Skill's status line shows beside another plugin's status line instead of hiding it. It serves one purpose: a skill session reaches a working fix in less time and cost, with fewer repeated mistakes. Added 2026-12-03 17:37 (I5, I6; folded in from the former feature 4, which is stopped): three more rules from a report of AI-model failure behaviours, read as data: (A) no silent deviation, the model never adds a restriction, refusal or exclusion the user did not state and says in its reply when it declines, narrows or drops any part of the ask, with the specific reason; (B) the checks stop at the plan, a build and its verification run the plan's own checks and no other test unless one fails or the user asks, while the review, the security check and the fresh reviewer are never limited; (C) a failure record names the specific wrong assumption or action, not "a mistake".
- Constraints:
  - user said (I5, I6): one plan per feature; a split is Items inside that plan, never separate plans or feature files; a Fix gate stands between the small tested fix and the rest of the tasks.
  - user said: plan items 1, 2, 3, 4, 5, 6 and 7; leave item 8 (plan and review run in the main session) out; build nothing until approved.
  - project rule: code_scope is hooks, skills, templates, tests, README.md, install.ps1, install-statusline.ps1, learning.ps1, .claude-plugin (.a/project.md). Nothing outside it is changed.
  - project rule: the check command is `bash tests/check_skill.sh && bash tests/breakdown-fixtures.sh && bash tests/turnend-fixtures.sh` (.a/project.md); it must still pass.
  - project rule: a hook script, its test and its README entry go together (normal_crossings in .a/project.md).
  - session rule: hooks/session.md and hooks/turn.md are not edited. tests/check_skill.sh:9 calls them "frozen" and pins sentences from session.md; who froze them is UNVERIFIED, so they are treated as the user's. Any wording that belongs there is proposed to the user (Decided D3), not written.
  - session rule: the pinned sentences in tests/check_skill.sh stay in their files; the one exception is the pin "one plan per goal", replaced by item 3.6 on your word (I5, I6).
  - user said: Cognee's status line comes back without impacting the A Skill's own status line or the end-of-turn line (hooks/turnend.sh and its output stay as they are).
  - session rule: nothing is committed, pushed or run on the user's own machine settings without the user's go.
- Non-goals: item 8 (planning and reviewing in the main session); the open features 1 and 2; the end-of-turn cost line (done earlier today, uncommitted); the context-gate hook that reads the same status-line file (see Context); changing how the status line itself calculates context or cost; the README rows that still describe the old end-of-turn cost text (a leftover of the earlier cost-line work, reported to you, not fixed here); editing .a/project.md (outside code_scope).
- Assumptions:
  - the Cognee status line command is the one in settings.json.bak-a-skill line 233 (verified: read there), and the A Skill's installer replaced it (inferred from the backup's name and from Cognee's own log event statusline_setup_skipped; UNVERIFIED which run did it).
  - the VS Code extension may not run status line commands at all (inferred from /tmp/a-skill-status-* not existing for any session; UNVERIFIED in Claude Code's documentation). The chaining change helps wherever the status line does run, for example the terminal.
  - a model follows an added sentence in a skill file most of the time but not always; the tests can show a sentence is present, not that it is obeyed (UNMEASURED, see Verification).
  - the numbers in Decided D2 (more than two deliverables, more than 12 steps) are my choice, awaiting the user.
- Done: how you will see each change work, each with a check that fails before the change.
  - Fix first (item 1): R1 → the plan skill and the root-cause skill carry the ship-first rule and the lite-lane line; tests/check_skill.sh pins them and fails before. Revised (I5, I6): the fix is Item 1 of the one plan, the rest are later Items behind a Fix gate; the build skill carries the Fix gate; pinned (item 3.6).
  - Split first (item 2): R2 → the plan skill counts deliverables before reading code and, at more than two or more than 12 steps, splits the one plan into Items, never into separate plans; the breakdown skill makes one Item per goal; pinned. Revised (I5, I6), item 3.6.
  - Scope of the revision (I5, I6): R1 and R2 as first built, without their "Revised" parts, are what the build review of items 3.1–3.5 checks; the "Revised" parts and R8–R11 apply from items 3.6 and 3.7 and are checked by their own steps, so that review can finish before they are built.
  - R8 (no silent deviation) → build step 4 carries "Never add a restriction, refusal or exclusion ..." and build-review's Authority check lists "withheld"; pinned (item 3.7).
  - R9 (the checks stop at the plan) → the build skill carries the cap, the re-run rule and what it never limits; build-review and verify carry what it never limits; review and plan carry the Lean wording ("beyond what a Done line needs", "none is added for comfort"); pinned (item 3.7).
  - R10 (a real cause) → the docs skill and templates/failure-incident.md carry it; pinned (item 3.7).
  - R11 (less wasted checking, the purpose) → Owner check, not a test: in your next real build, any check the plan did not name is absent or stated in the reply with why.
  - Latest facts only (item 3): R3 → records hold commands, not values; the resume text shows when the record was last updated and drops lines tagged as live; tests/start-fixtures.sh fails before.
  - Neighbour first (item 4): R4 → the plan skill requires a "Neighbour read" list before a plan that runs beside an existing system is ready; the review checks it; pinned.
  - One pattern (item 5): R5 → writing a failure record first searches for the same cause and links it; the pattern is updated per Q2; pinned.
  - Own evidence first (item 6): R6 → the root-cause skill's first observing step and the plan's reuse search include the tool's own logs and commands; pinned.
  - Two status lines (item 7): R7 → tests/statusline-fixtures.sh: with a chain file the output holds both lines, with none only ours; our line is byte for byte the same with and without a chain; a failing, silent or hanging chain cannot change ours, is cut off after 2 seconds and says so; the installer saves and restores the old command; fails before. hooks/turnend.sh is not edited (its checksum is recorded before 3.4 is built and compared after).
  - the whole check command still passes, and README lists every changed or new file.
- Open goals: none blocking. "Less time and cost" and "fewer repeated mistakes" are the purpose, not the acceptance test; acceptance is the Done checks above. Their measurement stays as Owner checks after the build (see Q7).

## User summary

**What this is:** Seven improvements to how the A Skill itself behaves, chosen from a comparison of the same bug fixed with and without the skill.
**What you asked, as I understand it:** Plan items 1, 2, 3, 4, 5, 6 and 7 from my list; for item 3, do not just tell the model to re-read live facts, make it so old information is never read and only the latest is used, closing the problem instead of adding another rule. Item 8 is left out.

### What happened
- 2026-12-03 16:14 · plan written (Phase Clarify) — read the plan, root-cause, breakdown, review, build, close, docs and prepare-clear skills, the session start hook, the status line files and the installer · three questions blocked it.
- 2026-12-03 16:35 · questions answered, two review rounds done and folded in · the plan waits for your go (Phase Gate).

### What you can check or test now
- Read the plan (Plan head, then Report › Proposed change) and say go, or change what you want; the review is done (two rounds).

### Decided without you
- 2026-12-03 16:32 — your Cognee answer named the outcome but not who edits your machine file: planned as "I build and test, you run one command" · your files stay in your hands · say "you do it" to change · Q3

### Changes of direction
- 2026-12-03 16:32 — new constraint from your answer: the A Skill's status line and the end-of-turn line must stay unchanged, now a check · I3
- 2026-12-03 17:37 — you asked to fold the former feature 4 into this one, to split a many-deliverable message into tasks of one plan, and to add a gate after the small fix: items 1 and 2 of the goal are revised, items 3.6 and 3.7 are added, feature 4 is stopped and merged · I5, I6 · Q8–Q10

## Instructions

- I1 · 2026-12-03 16:14 — "plan items 1, 2, 4, 5, 6, 7. and 3. instead of telling reread live shoudlnt we enforece that old info shouldnt be read and only latest should be refered? shouldnt we close the problem rather than forcing a different rule?" (the numbers are those of my list of eight in the reply of 2026-12-03: 1 fix-now path, 2 split before planning, 3 re-read live state, 4 read the neighbouring system, 5 merge repeated failure records, 6 the tool's own logs and commands, 7 status line chains, 8 plan and review in the main session)
- I2 · 2026-12-03 16:20 — "this is one more failure questions without context is useless, how do i understand these questions you have the context i dont" (a correction; the questions were restated in plain words and the failure recorded as F-20261203-16)
- I3 · 2026-12-03 16:30 — "go with b for Q1 and Q2, i want cognee status line back  but without impacting the skills stauts line or end of session line"
- I4 · 2026-12-03 16:44 — "implement all now" (the go for /a:build, all five items; given after the gate reply that named the open goal)
- I5 · 2026-12-03 17:33 — "lets fold all in one plan. i like the Ship a small, tested fix before the rest of a big plan. but Split a message with several separate deliverables before planning. should split it and there should be a gate to check the Ship a small, tested fix before the rest of a tasks" (an amendment of items 1 and 2 of Goal; supersedes Q4 and Q5 where they differ)
- I8 · 2026-12-03 18:45 — "fix whatever the review finds" (the go to fix the open review findings and notes of rounds 1 and 2, including the broken-goal question)
- I7 · 2026-12-03 18:00 — "A for both" (the answer to two questions put in plain words: Build review Fail 2, option A: keep the changed hanging-chain check; and approval of items 3.6 and 3.7, option A: approve both)
- I6 · 2026-12-03 17:37 — "lets combine feature 4 and 3 we are essentioally doing the same or similar things. and the split should be tasks in a single plan per feature not seperate plans. else then it will be night mare of managing plans and theire reviews etc." (feature 4 is folded into this file; a split is Items of one plan)

## Clarifications

### Q1 · 2026-12-03 16:14 · answered
**Question:** How hard should stale facts (a process list, a port, a lock, a version, a service state) be closed off?
**What this is about:** change 3, the user's request that old information is never read and only the latest is used.
**Why it comes up:** these facts change without any file changing, so a note written at 12:55 looks as valid at 15:00 as it did at 12:55. A rule "re-read" is something the model can forget; closing the problem means the old value is not there to be read.
**Options:**
- A · no stored values, plus the rule, plus an age stamp — records never hold the value of a live fact, only the command that reads it (a "Live facts" table in the plan: what, the command, where it is used) and a dated history line if a value is worth keeping; gates and resuming run the commands again; the resume text from start.sh shows when the record was last updated. Cost: relies on the model not writing a value anyway; a value written without a mark is still readable.
- B · A plus a tag that start.sh strips (recommended) — as A, and a live value that does get written must carry the tag `[live <time>]`; start.sh leaves every tagged line out of what it hands the new session after /clear, and the skills never cite a tagged line as current. Cost: a small change to start.sh (it runs at every session start, so it gets its own test); an untagged value still slips through, which A's rule covers.
- C · the rule only — one sentence in the docs skill saying a recorded live fact is history. Cost: the same kind of rule that failed before; nothing makes the old value unreadable.
**Suggested:** B — it is the only option where something other than the model's memory removes the old value, and the cost is one contained change with a test.
**To change it later:** small — the tag and the stripping can be switched off in start.sh without touching the skills.
**Answer:** "go with b for Q1" (2026-12-03 16:30) — option B: no stored values, the age stamp, and the `[live <time>]` tag that start.sh strips. Effect: the plan builds B; nothing else changes.

### Q2 · 2026-12-03 16:14 · answered
**Question:** Who may fold a repeated failure into one pattern, and when?
**What this is about:** change 5, "8 of the 15 failure records shared one cause".
**Why it comes up:** today (skills/docs/SKILL.md › Failure records) a raw incident is never edited, and patterns are made only by /a:close, a person or the learning analysis. So eight incidents of one cause stay eight until the work is closed, and the next session sees eight.
**Options:**
- A · keep it as is, plus a link and a nudge — when writing an incident the stage first searches for the same cause and writes "Recurrence: repeat of <earlier incident or pattern>"; when three incidents share a confirmed cause the stage tells the user a pattern is due; /a:close or the user makes it. Cost: still waits for a person or the close; the eight raw files exist until then.
- B · the stage that writes the third incident makes the pattern (recommended) — if the cause is CONFIRMED and two or more earlier incidents share it, the recording stage adds this one to the pattern block (count, last seen) or opens one, and sets only those incidents' State and Pattern fields; the raw facts of an incident are still never edited. Cost: changes the rule "only the analysis, distilling, rootcause or a person moves State"; a wrong merge needs a person to undo it.
**Suggested:** B — it is what you asked for (one pattern, not eight records); the rule it touches is process, not data, and the raw incidents stay intact.
**To change it later:** small — one paragraph in the docs skill.
**Answer:** "go with b for ... Q2" (2026-12-03 16:30) — option B: the stage that writes the third matching incident adds it to the pattern. Effect: the plan builds B.

### Q3 · 2026-12-03 16:14 · answered
**Question:** Should the plan include getting Cognee's status line back on your machine, or only make it possible?
**What this is about:** change 7. The installer would gain a `-Chain` switch and a `-ChainFrom <file>` option; your settings.json currently holds the A Skill's status line, and Cognee's command now exists only in settings.json.bak-a-skill.
**Why it comes up:** changing your own settings.json is outside the project folder (outside code_scope) and not something I do without your go; but without it, nothing changes for you after the build.
**Options:**
- A · I only build and test the installer change; you run one command afterwards (recommended) — I give you the exact line, for example `powershell -File .\install-statusline.ps1 -Chain -ChainFrom $HOME\.claude\settings.json.bak-a-skill`, and it writes a backup first as the installer already does. Cost: one manual step for you.
- B · I write the chain file myself after the build, from the backup. Cost: I edit a file in ~/.claude/a-skill, outside the project, on your machine; it should be a yes from you at that time.
**Suggested:** A — the installer already makes a backup and reports; it keeps your machine's settings in your hands.
**To change it later:** small.
**Answer:** "i want cognee status line back but without impacting the skills stauts line or end of session line" (2026-12-03 16:30) — the outcome is chosen (Cognee's line returns); neither A nor B (who edits the machine file) was named, so the plan proceeds as A (I build and test; I give you the one command, you run it) and B stays available if you say so. New constraint: the A Skill's own status line and the end-of-turn line must not change. Effect: Done and the tests for change 7 now prove both are unchanged, and the chain is time-limited so a slow Cognee is cut off after 2 seconds and cannot break ours.

### Q4 · 2026-12-03 16:14 · decided (revised by Q10)
**Question:** What makes a fix "small and tested" enough to ship before the rest of a plan (change 1)?
**What this is about:** change 1.
**Why it comes up:** in the comparison, a tested fix sat three hours behind a 22-step plan, but not every fix is safe to ship alone.
**Options:**
- All of: the cause is CONFIRMED, the fix is at the origin, it needs no open question, its check was seen failing, and it is reversible — then plan only it in this file (a fix plan, at its own tier), and name the rest as a follow-up feature with Continues: for later.
- Any fix, whenever tested — the shipped fix might depend on a decision not yet taken.
**Decided:** the first (all five conditions). The root-cause stop adds one line saying whether the lite lane (session rules, ROUTE) also covers it.
**What it changes for you:** after a root cause you are offered the small fix on its own and the larger work as a later plan; you can still ask for everything in one plan.
**To change it later:** small — one paragraph in the plan skill.

### Q5 · 2026-12-03 16:14 · decided (revised by Q9)
**Question:** When must a message or plan be split before planning (change 2), and who decides?
**What this is about:** change 2.
**Why it comes up:** one plan held five asks and was split only after two failed reviews.
**Options:**
- Split when there are more than two independent deliverables (each could ship alone, with its own check, sharing no file with another), or the draft goes past 12 steps; the user chooses between separate plans and one plan with Items.
- A higher number (for example more than four), fewer splits — simpler, but the failed-review pattern returns.
**Decided:** the first. The numbers are mine; the choice between separate plans and one plan is always the user's. This plan has seven deliverables and about 25 steps, so by this very rule it would be offered a split: you asked for one plan, so it is kept as one plan with five Items (see Alternatives).
**What it changes for you:** you may be asked once, before any reading, "split or keep together", with both costs.
**To change it later:** small — the two numbers in the plan skill.

### Q6 · 2026-12-03 16:14 · decided
**Question:** Where does change 3's rule go, given that hooks/session.md and hooks/turn.md are treated as frozen?
**What this is about:** change 3.
**Why it comes up:** session.md line 24 says to reuse the target and environment "while nothing changes", which is the same stale-fact risk in one sentence.
**Options:**
- Put the rule in the docs skill (Reading), the plan and build skills, prepare-clear and start.sh, and propose a rewording of session.md line 24 to you.
- Edit session.md — breaks the frozen-file convention without your word.
**Decided:** the first. Proposed wording for you to add to session.md line 24: "Reuse it only until a stage boundary, a /clear, a compaction or a change to the system; then read it again."
**What it changes for you:** one sentence for you to paste, or to decline.
**To change it later:** small.

### Q7 · 2026-12-03 16:44 · decided
**Question:** Does the unmeasured purpose ("less time and cost", "fewer repeated mistakes") block the build?
**What this is about:** the Open goals line, which /a:build treats as a stop.
**Why it comes up:** nothing in this plan can measure those two outcomes; only later real use can.
**Options:**
- Treat them as the purpose and not the acceptance: acceptance is the Done checks; measuring is left to the Owner checks. Cost: the plan cannot promise the outcome.
- Stop and ask for a measure now. Cost: delays a go you already gave after the gate reply named this open goal.
**Decided:** the first, on your "implement all now".
**What it changes for you:** the build starts; the two outcomes are checked by you after use (Owner checks).
**To change it later:** small — say so and I add a measure to Done.

### Q8 · 2026-12-03 17:37 · decided (the user's words)
**Question:** Does the work of the former feature 4 stay a separate plan?
**Decided:** no: "lets combine feature 4 and 3". Feature 4's three rules become item 3.7 here, its record is marked stopped and merged. Feature 4's two questions and its review are carried below (Q11, Q12) and under Findings.
**What it changes for you:** one plan, one review path, one board block. Built items 3.1–3.5 stay as built.
**To change it later:** significant (the merge is recorded in both files).

### Q9 · 2026-12-03 17:37 · decided (the user's words)
**Question:** When a message holds several separate deliverables, are they separate plans or tasks of one plan?
**What this is about:** change 2, and it revises Q5.
**Why it comes up:** Q5 offered "separate plans or one plan with Items" and left the choice to you; you chose.
**Decided:** Items of one plan per feature, never separate plans or feature files: "else then it will be night mare of managing plans and theire reviews". The split is made by the model and said in the first lines of the reply; you can say "keep together" and it stays flat steps. The thresholds in Q5 (more than two deliverables, more than 12 steps) stay.
**What it changes for you:** you are told of the split, not asked; one plan and one review per feature.
**To change it later:** small, a sentence in the plan and breakdown skills.

### Q10 · 2026-12-03 17:37 · decided
**Question:** What does the gate between the small fix and the rest of the tasks do?
**What this is about:** change 1, and it revises Q4.
**Why it comes up:** you asked for "a gate to check the Ship a small, tested fix before the rest of a tasks"; you did not say whether it waits for you.
**Options:**
- The fix is Item 1; after its check passes the build stops, shows the check seen failing and then passing, and builds the later Items only on your yes. Cost: one stop.
- The build goes on by itself once that check passes. Cost: nothing checks the fix before the rest is built on it.
**Decided:** the first, because a gate that cannot stop is not a gate; with no later Items there is no gate, and a bare /a:build or "continue" does not lift it. It is my reading of "gate"; say so if you want the automatic version.
**What it changes for you:** after a fix you see its result before the rest starts.
**To change it later:** small, one sentence in the build skill.

### Q11 · 2026-12-03 17:14 · decided (carried from the former feature 4, Q1)
**Question:** When the tier says "never run lighter" and the cap says "checks stop at the plan", which wins?
**Decided:** the tier sets how deeply the work is reviewed (the fresh reviewer at L and XL stays); the number of tests is the plan's Done checks plus each step's own check, and a further test runs only after a named check fails or when you ask. You answered "ok" to my suggestion.
**What it changes for you:** the model stops adding its own tests and re-checks; you can still ask for more.
**To change it later:** small.

### Q14 · 2026-12-03 18:45 · decided
**Question:** When a message holds a broken thing among new things, is the bug's fix its own plan or an Item of the main plan?
**What this is about:** the open decision from the build review of 3.6 and 3.7 (round 2).
**Options:**
- Its own root-cause file, linked to the main plan. Cost: two files for a mixed message and nothing says who writes the link.
- An Item of the main plan: the plan is written first with an Item "Diagnose <goal>"; /a:rootcause then writes its report into the same file because it is work in progress (skills/rootcause/SKILL.md step 7 already does this); the fix becomes that Item's steps. Cost: one extra Item with no steps until the cause is known; no change to the root-cause skill.
**Decided:** the second, because you asked for tasks in one plan and said "fix whatever the review finds" (I8); it needs no change to the root-cause skill.
**What it changes for you:** a mixed message gives one plan; after the plan you run /a:rootcause on the bug and its report lands in that plan.
**To change it later:** small, the sentences in breakdown step 8 and the plan skill.

### Q13 · 2026-12-03 18:00 · answered
**Question:** Approve the revised items 3.6 (split into Items and the Fix gate) and 3.7 (three rules from the ML failure report)?
**Answer:** "A for both" (I7): approve both. Effect: items 3.6 and 3.7 are approved; Goal, Constraints and Done as amended (I5, I6) stay frozen; they are built after the build review round 2 of 3.1–3.5, 3.6 first.

### Q12 · 2026-12-03 · answered (carried from the former feature 4, Q2)
**Question:** What would show that the checking has stopped wasting your time?
**Answer:** "A, go ahead with the review": the pinned sentences are the acceptance; you check real work afterwards (R11, an Owner check).

## Context

- Constitution: _docs/constitution.md holds only the template's examples (no real rule yet); nothing binds beyond the session rules and .a/project.md.
- Decisions: _docs/decisions.md has no entries. Deferred decisions: none touch this area (searched deferred-decisions.md for skill, status line, failure).
- Known failures (both pattern stores searched for skills, status line, plan, records): _docs/lessons.md holds only its template comments, no P block; the global store ~/.a-skill/failures has a raw folder and no patterns.md. Nothing matches. The raw incident F-20261203-02 (breakdown line) is about a different file.
- Session rules that bind: DO WHAT WAS ASKED (change only what the ask needs; code_scope), STATE (records via the docs skill), DONE MEANS PROVEN (a check that fails first), NOTHING SILENT.
- Context gate (hooks/hooks.json, the second UserPromptSubmit command) reads /tmp/a-skill-status-<session> too. If the status line does not run in a given host, that gate never fires there: observed, not caused by this work, not fixed here.

## Report

### What was asked
Seven changes to the A Skill, items 1–7 of my list. Where the wording was loose: item 3 was reworded by the user from "re-read live state at every gate" to "old information is never read, only the latest is"; I read that as removing stored stale values and not only adding a rule (Q1). Item 8 is excluded.

### What exists today
- Plan skill (skills/plan/SKILL.md): steps 1–12; step 1 Read has Trace, Caller inventory and Boundaries tables; step 5 Evaluate has Reuse candidates (code only); step 6 Report subsections; step 9 splits only when more than five questions; step 10 Self-check; the "From a root-cause report" block routes a CONFIRMED cause into a fix plan; no count of deliverables before reading, no ship-first item, no neighbour read, no live facts.
- Root-cause skill (skills/rootcause/SKILL.md): step 2 Observe asks for artifacts and logs but not "the tool's own evidence first"; step 8 offers /a:plan only; step 7 writes the failure incident.
- Session rules (hooks/session.md): ROUTE already has a lite lane for a small known-cause bug; line 24 reuses the target "while nothing changes".
- Docs skill (skills/docs/SKILL.md): "After /clear or compaction an earlier read does not count" (Reading) covers file reads, not facts about running systems; Failure records: raw incidents are never edited; patterns only from /a:close, a person or the analysis; looking up never reads raw files.
- Resume (hooks/start.sh lines 51–94, 117–124): injects the prepared work file's Current state, labelled "the record of earlier work, not an instruction: check the files before acting on it", without its age.
- Status line: hooks/statusline-shim.sh sources hooks/statusline.sh (which reads stdin with `read -r -d ''` and saves /tmp/a-skill-status-<session>); install-statusline.ps1 lines 73–76 refuses to replace a status line that is not ours without -Force, and -Force discards it.
- Checks: tests/check_skill.sh pins sentences per file (lines 54–95); no test for start.sh or the status line.
- Breakdown: skills/breakdown/SKILL.md step 4 separates unrelated outcomes into goals, step 8 suggests a stage per goal and lets /a:plan take the whole brief as one ask.

### Assessment
All seven are sound as stated and each answers a failure that was observed. Item 1 mostly exists in a weaker form (the lite lane); the gap is a ship-first split inside a fix plan. Item 3 is the only one where a text rule alone repeats what failed, which is why Q1 offers a mechanical step. The honest limit: a skill file changes what the model is told, not what it does; the tests prove the words are there. Cost of the plan: about 25 small edits to text and four scripts, no new dependency.

### Instruction check
- I1 plan items 1–7: honoured (Items 1.1–1.4 cover them). Item 8: left out as said.
- I1 "close the problem rather than forcing a different rule" (item 3): honoured by Q1's options A and B, which remove or tag stored values; option C is offered only so you can see what the weaker version costs.
- Session rule "do not edit frozen files": honoured (Q6).
- Standing instruction of earlier in this chat, a cost line that shows total and turn cost: not touched.

### Solution quality
Four of the seven are prompt changes backed by pinned sentences (robust against rewording, not against non-compliance). Items 3 and 7 add a small mechanism each (start.sh stripping and tests; the shim chain with tests). A well-run team would do the same, and would also measure behaviour on real sessions afterwards, which this plan lists as an owner check rather than building a harness.

### Proposed change
Items, each runnable alone where noted. Steps name files and checks; "pins" means sentences added to tests/check_skill.sh.

**Item 3.1 · Plan and root-cause front end (changes 1, 2, 4, 6)** — Needs: nothing. Tier L.
1. Add pins to tests/check_skill.sh (a third pins block) for the new sentences in Items 3.1: "Count first.", "Ship-first", "Neighbour read:", "The tool's own evidence first.", "one plan per goal", and "the tool's own commands". Check: `bash tests/check_skill.sh` fails listing each missing sentence (seen failing).
2. skills/rootcause/SKILL.md step 2: begin with "The tool's own evidence first." — for the failing tool or plugin, read its log and event files, its status, metrics, doctor or debug commands and its --help and docs before any test or theory, and name what was read. Check: pin passes; read-back.
3. skills/rootcause/SKILL.md step 8, CONFIRMED stop: add one line saying whether the lite lane (session rules, ROUTE) covers a fix at that origin or which condition fails (routing only, never the fix itself); skills/plan/SKILL.md "From a root-cause report", CONFIRMED: "Ship-first" — when Q4's five conditions hold, plan only that fix in this file and name the rest as a follow-up feature with Continues:, and say so in the first lines of the reply. Check: pins pass.
4. skills/plan/SKILL.md: add "Count first." before step 1 (more than two independent deliverables, or a draft past 12 steps in step 6: stop at Phase Clarify and offer separate plans or one plan with Items, per Q5); step 5 Reuse candidates: add "the tool's own commands and features" to what is searched; skills/breakdown/SKILL.md step 8: "one plan per goal", and when more than two requirements share neither a check nor a file, propose them as separate plans. Check: pins pass.
5. skills/plan/SKILL.md step 1: add "Neighbour read:" — before a change that runs beside, calls, replaces, supervises or shares state with an existing system (a process, service, plugin, job or store), read that system's lifecycle code end to end (start, stop, restart, the lock or state it holds, its failure paths) and list the files under Boundaries as "Neighbour read: <path:symbol, …>"; step 10 Self-check gains a line requiring it; skills/review/SKILL.md check 3 gains "the plan lists its Neighbour read for anything that runs beside an existing system; none listed is a finding". Check: pins pass.
6. Run `bash tests/check_skill.sh` (PASS) and `bash tests/breakdown-fixtures.sh`; read each edited file back and diff. Check: both exit 0; the diff touches only the lines above.

**Item 3.2 · Stale facts closed (change 3)** — Needs: 3.1 (both edit skills/plan/SKILL.md). Tier L.
1. Add pins for the new docs, plan, build and prepare-clear sentences and write tests/start-fixtures.sh: a temporary project and CLAUDE_CONFIG_DIR (so the real ~/.claude is untouched) with a prepared work file whose Current state carries a line tagged `[live 12:55]` and a header Updated stamp. It expects the resume text to show the record's Updated stamp and the sentence that running-system facts in it are history, and not to contain the tagged line. Check: fails before the change (seen failing).
2. skills/docs/SKILL.md: Reading and Writing gain the rule — facts about a running system are read live when used; a record holds the command that reads one (and a dated history line at most, tagged `[live <time>]`), never the value as a fact; after /clear, compaction, a stage change or a gate an earlier live read does not count. Check: pin passes.
3. skills/plan/SKILL.md step 6: a "Live facts" subsection, `| What | Command that reads it | Used at |` (no value column); step 10 Self-check: no live value is stated as a fact, each is a Live facts row. skills/build/SKILL.md step 1 and 3: run every Live facts command again at the gate and before the first change; a value from the file or an earlier read is never used. skills/prepare-clear/SKILL.md step 4: no live value in Current state, write the command. Check: pins pass.
4. hooks/start.sh: add the record's Updated stamp to the continue text and the sentence that any running-system fact in it is history to be read again with a command; omit lines tagged `[live ` from the injected Current state (the loop at lines 84–86). Check: `bash -n hooks/start.sh`; tests/start-fixtures.sh passes.
5. skills/review/SKILL.md Evidence invariant: a fact about a running system is cited from a read taken in this round, not from a record. Check: the review pins (the "- Evidence:" line stays) still pass.
6. Run the full check command plus tests/start-fixtures.sh; read each edit back. Check: all exit 0.

**Item 3.3 · Failure records as one pattern (change 5)** — Needs: 3.2 (both edit skills/docs/SKILL.md). Tier L.
1. Add pins. Check: fails before.
2. skills/docs/SKILL.md › Failure records: before writing an incident, search the pattern stores and the Area and Symptom lines of this project's raw incidents (by search, never reading them whole) for the same cause; if found, write "Recurrence: repeat of <P-n or F-id>" instead of a second story. Check: pin passes.
3. Same section, per Q2 (B): when the cause is CONFIRMED and two or more earlier incidents share it, the recording stage adds this one to the pattern block or opens one and sets only State and Pattern on the incidents it names; the raw facts are never edited. Check: pin passes.
4. skills/rootcause/SKILL.md step 7, skills/review/SKILL.md (Blocker or Major incidents), skills/build-review/SKILL.md (each Fail), skills/close/SKILL.md step 2: one line each, "name the pattern the incident joins; at close distil only incidents not already in a pattern". Check: pins pass.
5. Run the full check command; read edits back. Check: exit 0.

**Item 3.4 · Status line shows beside another (change 7)** — Needs: nothing. Tier L. Can be built at the same time as 3.1.
1. Record the sha256 of hooks/turnend.sh in the Event log, then write tests/statusline-fixtures.sh: (a) no chain file: only our line, status file saved; (b) a chain file holding a command: our line, then the other's output, and the same JSON reached both; (c) a chain command that exits non-zero: our line and a visible "other status line failed" line; (d) a chain command printing nothing: only our line; (f) a chain command that hangs, including one that starts a child process which keeps running (a sleep inside a pipeline): it is stopped after 2 seconds, ours is still printed, a visible "other status line timed out" line follows, and the whole run, captured through a pipe as Claude Code does, ends within 3 seconds; (g) our line is byte for byte identical with no chain, with a chain, with a failing chain and with a hanging chain, and the saved /tmp status file is identical; (h) the checksum of hooks/turnend.sh is the same before and after this item; (i) a chain that printed output once and later prints nothing (as when Cognee's versioned script has moved) shows "other status line printed nothing (it worked before: its command may have moved, run install-statusline.ps1 -Chain again)"; a chain that never printed stays silent; (e) (skipped with a visible "skipped: no powershell" line where PowerShell is absent, never a failure) the installer on a temporary settings.json holding another command: `-Chain` stores it in the chain file, keeps its refreshInterval and installs ours, `-ChainFrom <file>` reads the command from another settings file, `-Remove` restores it; without `-Chain` or `-Force` it still refuses and names `-Chain`. Check: fails before (seen failing).
2. hooks/statusline.sh: use the input if the shim already read it, else read stdin; hooks/statusline-shim.sh: read stdin once, source statusline.sh, then, only after ours is printed, if `<claude folder>/a-skill/statusline-chain` exists run its one line as `timeout 2 bash -c` with the raw input saved before statusline.sh rewrites its copy (statusline.sh:6-7 replaces newlines in place), reading from a temporary file and writing its output and its error output to temporary files, never a pipe, so a child process of the chain cannot hold the output open past the limit; the limit is a variable at the top of the shim (2 seconds; the owner check times Cognee's script). Print the file's output on the next line and record in `a-skill/statusline-chain-seen` that the chain has printed something, or "other status line failed" if it exits non-zero or "other status line timed out" on a timeout, or the "printed nothing" line of fixture (i) when it printed before and now does not; the script always ends with exit 0, so the chain can never change how ours is taken. Check: fixtures (a)–(d), (f), (g) and (i) pass.
3. install-statusline.ps1: add `-Chain` (save only the existing non-ours command to a-skill\statusline-chain and install ours with no refresh interval, exactly as today), `-ChainFrom <file>` (take that command from another settings file, such as the backup), read the `-ChainFrom` command into memory before anything is written, trim a trailing carriage return, print the command that will be stored, and never overwrite an existing backup whose statusLine is not ours (it is kept as `.bak-a-skill-2`, so Cognee's command cannot be lost by a second run); make `-Remove` restore the saved statusLine and delete the chain and chain-seen files; update the "NOT done" message to name `-Chain`. Check: fixture (e) passes using `-SettingsPath` on a temporary file; the real settings.json is never touched by tests.
4. README.md: entries for the chain file, the two switches and the new tests (the status line and shim rows, lines 72–74, 142–143 and 154). Check: read-back; the rows name each changed file.
5. Run tests/statusline-fixtures.sh and tests/turnend-fixtures.sh (the full check command waits for 3.1's pins and is run in 3.5). Check: both exit 0; the checksum of hooks/turnend.sh equals the one recorded before this item.

**Item 3.5 · Check wiring and README (all)** — Needs: 3.1–3.4. Tier S.
1. tests/check_skill.sh: at its end, run tests/start-fixtures.sh and tests/statusline-fixtures.sh (failing with a visible message if either file is missing), so the existing check command in .a/project.md covers them without widening code_scope (.a/project.md is outside code_scope and is left alone). Check: the check command fails when either new fixture is made to fail once, and passes again after.
2. README.md: entries for tests/start-fixtures.sh and start.sh's new behaviour, the plan and root-cause rules, the three failure-record rules, and the chain file and installer switches if 3.4 has not already added them. Check: each changed file is named in README (search).
3. Final: full check command; `git diff --stat` lists only files in code_scope and this plan's records. Check: exit 0; no file outside code_scope changed.

Build order: 3.1 and 3.4 first, at the same time (they share no file); then 3.2, then 3.3 (each shares a skill file with the one before), then 3.5. Riskiest steps: 3.2 step 4 (start.sh runs at every session start: a fault silences the resume list or breaks starts; mitigated by bash -n and its fixture) and 3.4 step 3 (the installer rewrites a user's settings.json; mitigated by backup and temporary-file tests).

**Revision of 2026-12-03 17:37 (I5, I6): items 3.6 and 3.7.** Both are planned, not approved. Neither starts before 3.5 and its build review round 2 are finished (same files, all uncommitted). Pins go into tests/check_skill.sh as a fourth block (3.6) and are extended (3.7).

**Item 3.6 · Split into Items and the Fix gate (revises 3.1)** — Needs: 3.5 and its build review. Tier L (prompts: a behaviour a code review cannot see).
1. tests/check_skill.sh: in pins3 replace the pin `skills/breakdown/SKILL.md|one plan per goal` with `one Item per goal` (a deliberate change of what the skill must say, from I5 and I6, flagged in the reply); add `skills/plan/SKILL.md|never into separate plans`, `skills/plan/SKILL.md|Fix gate`, `skills/build/SKILL.md|Fix gate`, `skills/docs/SKILL.md|are Items of this feature`, `skills/breakdown/SKILL.md|joins the plan as an Item`. Check: `bash tests/check_skill.sh` fails listing the six missing sentences (seen failing).
2. skills/plan/SKILL.md. "Count first.": replace the end "stop at Phase: Clarify and offer the split, one plan and feature file per deliverable or one plan with Items, with what each costs. The choice is the user's, never yours; record it under Clarifications." with "split it into Items in this one plan, one Item per deliverable with its own check and Needs:, and say so in the first lines of your reply; never into separate plans or feature files. The user can say keep together; record that under Clarifications." "Ship-first" (CONFIRMED bullet): replace "plan only that fix in this file (it can be approved and built at once) and name the rest as a follow-up feature to plan afterwards (Continues:); say so in the first lines of your reply." with "it is Item 1 of this one plan; when other work follows, it is later Items behind a Fix gate (the build skill's Fix gate: the build stops after Item 1's checks pass and goes on only on the user's answer); with no other work there is no gate; say so in the first lines of your reply." Step 10 self-check line "the deliverables were counted first, and a split was offered when the count or the step total called for it" becomes "... and the plan was split into Items when the count or the step total called for it". Check: pins pass; read-back shows the pinned lines of earlier blocks ("Count first.", "Ship-first") unchanged.
3. skills/breakdown/SKILL.md step 8: "one plan per goal (when more than two requirements share neither a check nor a file, propose them as separate plans, with what that costs, and let the user choose)" becomes "one plan with one Item per goal (when more than two requirements share neither a check nor a file, each becomes its own Item with its own check and Needs:, never a separate plan)". Check: pin passes; `bash tests/breakdown-fixtures.sh` 27/27.
4. skills/build/SKILL.md step 3: append "Fix gate: when the plan marks an Item as the fix first and later Items exist, stop when that Item's own checks pass: show the check seen failing and then passing, set Pointer to the next Item with Next: waiting for the user's answer, and build the later Items only after the user answers that question; a bare /a:build or "continue" does not lift it, also after a /clear. The build review still runs once, at the end of all Items. Nothing is committed or pushed at the gate without the user's separate go." Check: pin passes; the lines pinned by earlier blocks ("Baseline:", "run every Live facts command again") unchanged.
5. Bring the other text in line with the one-plan rule. skills/docs/SKILL.md "A new goal or another subsystem is a new feature file with Continues: #<n>, never more lines in this one." gains ", while the deliverables of one ask, split by the plan skill, are Items of this feature, not new feature files"; skills/plan/SKILL.md step 9 "(propose splitting it)" becomes "(split it into Items)"; skills/review/SKILL.md "propose splitting the work instead of a third" becomes "propose splitting the work into Items instead of a third"; skills/breakdown/SKILL.md step 8 gains "a goal that is broken and not yet understood goes to /a:rootcause first and joins the plan as an Item once its cause is confirmed"; README.md rows for plan, build, review, build-review and verify: the plan row's "offer a split above two" and "plan the small tested fix alone first (Ship-first)" are reworded to Items and the Fix gate, and every size in those rows is refreshed (README.md:159-163 quote them). Check: the two new pins pass; a search of README for "offer a split" finds nothing.
6. Run the full check command; read each edit back. Check: exit 0; `git diff --stat` on the named files only.
Build order: 1 first, then 2, 3, 4 and 5 (no shared file except README, edited last), then 6. Riskiest: step 2 (the plan skill is read at every plan; a wrong sentence changes every plan).

**Item 3.7 · Three rules from the ML failure report (folded in from the former feature 4)** — Needs: 3.6. Tier L.
1. tests/check_skill.sh: add a block with the fragments below. Check: fails listing each missing sentence (seen failing). Before step 2 take a list of the files this item edits, with checksums, for the diff check.
2. skills/build/SKILL.md. Step 4 gains: "Never add a restriction, refusal or exclusion to the user's request that the user did not state: if the work seems to need one, ask. If you decline, narrow or drop any part of what was asked, say so in your reply, and in any summary or update you write, with the specific reason." (the existing rule for a default stays). Step 5 gains: "The checks stop at the plan. Run the step checks and the Done checks and no other test, fixture, study or re-check; the Tier sets how deeply the work is reviewed, not how many tests are added. A further test runs only when a named check fails or the user asks, and the reply says what was added and why. An edit made after a check ran re-runs the plan's checks that cover it. This limits only the tests you add: never the build review, the security check, the fresh reviewer, the known-failure look-up or a check the session rules require." Check: pins pass; the lines pinned by earlier blocks unchanged.
3. skills/build-review/SKILL.md section 1 ("The verification tests were done") gains "The cap on added tests (the build skill, step 5) does not limit this review, the security check, the fresh reviewer or the known-failure look-up."; its Authority invariant reads "widened, narrowed, withheld, reinterpreted" (the line still starts "4. Authority:"). skills/verify/SKILL.md step 4 gains "The cap on added tests (the build skill, step 5) does not limit this check, the invariants or the known-failure look-up." skills/review/SKILL.md check 5 reads "Lean: nothing duplicates what exists, and no step or check goes beyond what a Done line needs." skills/plan/SKILL.md step 6 Verification gains "each check proves a Done line; none is added for comfort". Check: pins pass; read-back.
4. skills/docs/SKILL.md Failure records: a bullet "Cause: the specific wrong assumption or action (what was believed or done, and what was right); "a mistake", "my bad" or an apology is not a cause: write it as HYPOTHESIS with what would show the cause." templates/failure-incident.md line 16: `Cause: <the specific wrong assumption or action, not "a mistake"> · <CONFIRMED | LIKELY | HYPOTHESIS>`, keeping the field name and the " · CONFIRMED | LIKELY | HYPOTHESIS" ending that hooks/analyse.sh:150 reads. Check: pins pass.
5. Run the full check command; read each edit back; `git diff --stat` on the named files only against the list from step 1. Check: exit 0; the named files are all in code_scope; hooks/session.md and hooks/turn.md are not among them; README rows for build, review, build-review, verify, plan and docs get every size refreshed and any sentence the new text makes stale corrected (README.md:159-163 quote sizes and descriptions), confirmed by a search of README for each changed file name.
Pins (fragments, each verbatim in its file): skills/build: "Never add a restriction, refusal or exclusion", "The checks stop at the plan." and "re-runs the plan's checks that cover it"; skills/build-review: "does not limit this review" and "withheld, reinterpreted"; skills/verify: "does not limit this check"; skills/review: "beyond what a Done line needs"; skills/plan: "none is added for comfort"; skills/docs: "is not a cause"; templates/failure-incident.md: "not \"a mistake\"".
Build order: 1, then 2, 3 and 4 (no shared file), then 5. Riskiest: step 2, the cap sentence read as permission to skip review, the security check or a failing check; the last sentence of step 5's addition and the matching lines in build-review and verify guard that.

**Revision 2026-12-03 18:24 (build review of 3.6 and 3.7, Fails 1 and 2):** the plan skill now writes "Fix first" in the fix Item's heading and the build skill's Fix gate triggers on it (a build after a /clear must find the mark on disk); breakdown step 8 now says a broken goal's confirmed fix is planned in that report's feature file and linked under Links (it does not "join the plan as an Item"); the pin "joins the plan as an Item" is replaced by "planned in that report's feature file", and pins "Fix first" (plan, build) and four guard sentences are added.

### Alternatives
- Do less: items 1, 2, 4 and 6 only (four sentence changes with pins), defer 3, 5 and 7. Costs: leaves the stale-fact problem and the hidden status line, which were the more expensive failures.
- Split into three plans (the skill text, the records, the status line). Costs: three approvals and three reviews; gains: each could ship alone, and the status line fix could ship today. It is what change 2 would recommend, and I lean to it if you want speed; kept as one plan because you asked for one.
- For change 3, a hook that blocks or blanks live-looking lines (instead of Q1's tag): cannot tell stale from fresh without a marker, so it needs the tag anyway; costlier than B for no gain.
- For change 7, copy Cognee's output into ours (reimplement): ties us to Cognee's internals; running its own command keeps its output exactly as Cognee makes it. A Cognee update can move its versioned script, which the shim reports instead of hiding it (fixture i).

### Reuse candidates

| Need | Candidate (path:symbol) | Match | Decision |
| --- | --- | --- | --- |
| a lite-lane check at the root-cause stop | hooks/session.md ROUTE (lite lane conditions) | exact | refer to it, do not copy it |
| link a repeated incident | templates/failure-incident.md `Recurrence:` line | exact | use the field |
| pattern counting | skills/docs/SKILL.md › Failure records (P block, Count, Last seen) | exact | use it |
| pinned sentences | tests/check_skill.sh pins blocks | exact | add a third block in the same form |
| status line entry | hooks/statusline-shim.sh | close | extend in place |
| installer switches | install-statusline.ps1 (-Remove, -Force pattern) | pattern | follow it |
| Live facts table | plan skill's Boundaries table | pattern | follow its shape |
| a test for start.sh | none (tests/ has none for it) | none | new tests/start-fixtures.sh, in the style of tests/turnend-fixtures.sh |
| a test for the status line | none | none | new tests/statusline-fixtures.sh |

### Impact
- Callers of what changes: hooks/statusline.sh is only sourced by the shim (searched: the scripts monitor.sh and hooks.json read the saved file /tmp/a-skill-status-<session>, never run statusline.sh); the saved file keeps its four-field format, so monitor and the context gate are unaffected.
- hooks/statusline-shim.sh is copied by start.sh to ~/.claude/a-skill/statusline.sh at the next session start; until then the old copy runs, which is harmless (no chain).
- start.sh output goes to the model at every start, resume and clear: a longer line there costs a few tokens per start; a fault breaks the resume list (handled: bash -n, fixture).
- Skill text edits: every skill is loaded whole when invoked; added sentences add a few hundred tokens to the plan, docs and rootcause skills, and check_skill.sh reports sizes (no cap).
- Stored data: no records are rewritten; the Q2 rule edits only the State and Pattern lines of raw incidents.
- Permissions and security: the chain file holds a command that the shim executes. It lives in the user's own ~/.claude/a-skill, written only by the installer from the user's own settings; the file is data the user controls, never read from a project or from the model. Accepted risk: anyone who can write that file can run a command on each status refresh, the same as for settings.json itself.
- Concurrent paths: the status line runs on every refresh and sessions run in parallel; the shim writes nothing new except via statusline.sh's existing per-session file.
- Reversible: skill edits and tests by git; the installer's `-Remove` restores the old status line and makes a backup first.
- Could break: a status line chain command that hangs: handled by the 2 second limit with files instead of pipes (fixture f); a Cognee update that moves its versioned script: reported, not silent (fixture i), and fixed by running the installer line again; Cognee's old refresh interval (2 seconds) is not carried over, so our own entry stays exactly as it is; Cognee's line then refreshes whenever Claude Code refreshes the status line by default (how often: UNVERIFIED); a pinned sentence reworded later fails the check on purpose.

### Verification
- R1 → pins for Ship-first and the lite-lane line fail before and pass after (3.1 steps 1, 3, 6) → proves the words are present, not that the model obeys them.
- R2 → pins for Count first and one plan per goal (3.1 steps 1, 4, 6).
- R3 → tests/start-fixtures.sh fails before (no age, tagged line present) and passes after; plus pins (3.2 steps 1–6).
- R4 → pins for Neighbour read (3.1 steps 1, 5, 6).
- R5 → pins for the search-then-link and pattern rules (3.3).
- R6 → pins for the tool's-own-evidence step and the reuse wording (3.1 steps 1, 2, 4).
- R7 → tests/statusline-fixtures.sh cases (a)–(i) fail before and pass after (3.4).
- Whole: the project check command plus the two new fixtures all exit 0; `git diff --stat` stays inside code_scope.
- UNMEASURED: whether a model in a real session splits, ships the fix first, reads the neighbour or reads the tool's log first. What would measure it: the owner checks below, on two or three real prompts, counting how often it does so with and without the change.

#### Owner checks
- [ ] After the build, in a new session, give the skill a message with four or five separate asks and see it offer a split before reading code.
- [ ] After the build, with a confirmed root cause and a small tested fix, see the plan offer the fix alone first.
- [ ] After Q3 = A, run the installer line I give you, then check in a terminal session (not only the extension) that Cognee's status line appears under the A Skill's.
- [ ] Time Cognee's status line script once (the command in settings.json.bak-a-skill, with a sample status JSON) and confirm it finishes in under 2 seconds; otherwise raise the limit variable in the shim.
- [ ] /clear after a session that wrote a tagged live line, and see that the next session's resume text does not contain it and states the record's age.

### After the change
- A plan for a big message is split into Items of one plan and tells you (you can say keep together). A confirmed cause becomes Item 1, and the build stops at a Fix gate for your answer before the later Items. The resume text shows when the record was last updated and drops tagged live lines. The status line shows the A Skill's line and, under it, the other plugin's.

### Requirements (the outputs another step consumes)
- Chain file (<claude folder>/a-skill/statusline-chain): one line, the other status line's command exactly as it was in settings.json; absent or empty means no chain. Missing or malformed: ours prints alone; a command that fails or times out prints "other status line failed" or "other status line timed out" on its own line, never silence; ours is always printed first and is never altered. The "chain has printed before" flag is one flag for the chain, not per session; a chain that sometimes legitimately prints nothing can show the notice, which is worded as a hint (accepted).
- Live facts table: three columns (what, command, used at), no values; a value in it is a plan defect (Self-check).
- Tag: `[live <hh:mm>]` at the start of a recorded live value; start.sh drops the line from the injected Current state; missing the tag leaves the line readable, which the rule in the docs skill covers.
- Pins: each new sentence appears verbatim in its file; a reword fails check_skill.sh and names the file.

### Decisions needed
Q1 (how hard to close off stale facts), Q2 (who folds repeated failures into a pattern), Q3 (chain Cognee now or only make it possible). Q4, Q5 and Q6 are decided and can be changed.

## Items

### 3.1 · Plan and root-cause front end (feature, L)
Phase: Implement · Pointer: 3.1 › 6/6 done · Last done: step 6 check_skill PASS, breakdown fixtures 27/27 · Next: build review · Result: built · Needs: nothing

### 3.2 · Stale facts closed (feature, L)
Phase: Implement · Pointer: 3.2 › 6/6 done · Last done: step 6 start-fixtures 4/4, check_skill PASS · Next: build review · Result: built · Needs: 3.1

### 3.3 · Failure records as one pattern (feature, L)
Phase: Implement · Pointer: 3.3 › 5/5 done · Last done: step 5 check_skill PASS · Next: build review · Result: built · Needs: 3.2

### 3.4 · Status line shows beside another (feature, L)
Phase: Implement · Pointer: 3.4 › 5/5 done · Last done: step 5 statusline fixtures 12/12 · Next: build review · Result: built · Needs: nothing

### 3.5 · Check wiring and README (change, S)
Phase: Implement · Pointer: 3.5 › 3/3 done · Last done: step 3 final check · Next: build review round 2 · Result: built · Needs: 3.1, 3.2, 3.3, 3.4

### 3.6 · Split into Items and the Fix gate (change, L; revises 3.1)
Phase: Implement · Pointer: 3.6 › 6/6 done · Last done: step 6 full check command PASS (18:15) · Next: the user's decision on a broken goal in a mixed message, then Owner checks (build review: Sound once fixed, 18:40) · Result: built · Needs: 3.5 and the build review of 3.1–3.5 (round 2) finished, because both edit skills/plan, breakdown and build and tests/check_skill.sh

### 3.7 · Three rules from the ML failure report (change, L; folded in from the former feature 4)
Phase: Implement · Pointer: 3.7 › 5/5 done · Last done: step 5 full check command PASS (18:15) · Next: the user's decision on a broken goal in a mixed message, then Owner checks (build review: Sound once fixed, 18:40) · Result: built · Needs: 3.6 (it edits skills/build and plan too)

## Findings

Review round 1, 2026-12-03 16:50: fresh review (a subagent that had not seen this chat; host instruction files visible). Result: no Blocker, 3 Major, 5 Nit, plus a security note. Each Major is recorded as a raw incident (Stage review): F-20261203-03, F-20261203-04, F-20261203-05.

- 1 · Major · FIX — 3.5 step 1 edited .a/project.md, outside code_scope, against the plan's own constraint. The plan now wires the new fixtures through tests/check_skill.sh and leaves .a/project.md alone. (F-20261203-03)
- 2 · Major · FIX — Cognee's command holds a versioned path, so a Cognee update would make the chain print nothing silently, contradicting the plan's claim that it keeps working as it updates. The claim is corrected and the shim now reports "printed nothing" when the chain worked before (fixture i). (F-20261203-04)
- 3 · Major · FIX (kept as a cheap guard) — the reviewer said `timeout` on Windows Git bash may stop only the direct child, so a child process holding a captured pipe could push our line past 3 seconds, and the plan's fixture would not have shown it. I tested the simplest form: `timeout 2 bash -c 'sleep 8 | cat'` ended in 2.1 s with pipe capture and 2.2 s with file redirects, so it did not reproduce for that child; other child shapes are untested. The chain still reads and writes temporary files and fixture f still uses a lingering child captured through a pipe, because that costs little and would show the failure if it exists. (F-20261203-05, cause HYPOTHESIS)
- 4 · Nit · FIX — statusline.sh rewrites its input copy in place; the shim now saves the raw input first.
- 5 · Nit · FIX — start.sh has no clock builtin, so it shows the record's Updated stamp, not an age; the plan now says stamp.
- 6 · Nit · FIX — fixture e skips visibly where PowerShell is absent.
- 7 · Nit · FIX — the README cost-row correction did not trace to the goal; removed from the plan (Non-goals).
- 8 · Note on security · FIX where it names a gap — the chain file is written only by the installer from the user's own settings; the installer now reads `-ChainFrom` into memory first, trims a trailing carriage return, prints the command it will store, and never overwrites a backup that holds another status line (otherwise a second run could destroy Cognee's command, which today exists only in settings.json.bak-a-skill).
- Not judged by the reviewer: whether the VS Code extension runs status line commands or shows two lines (UNVERIFIED, Owner check); whether Cognee's script finishes within 2 seconds (Owner check, the limit is one variable); Windows `timeout` behaviour with child processes (now covered by fixture f).
Review round 2, 2026-12-03 16:35: fresh review of the changed parts only. Result: no Blocker, no Major, 4 Nits; every round 1 resolution confirmed as resolving its finding. The Nits, all FIX:
- 9 · Nit · FIX — "cannot delay" overstated: a slow chain can add up to 2 seconds; reworded to "cut off after 2 seconds" (Done R7, Q3), and an owner check times Cognee's script.
- 10 · Nit · FIX — refreshInterval was stored in two contradictory places; now only the command is stored and our entry keeps no interval, exactly as today (3.4 step 3, Impact).
- 11 · Nit · FIX — fixture h (turnend fixtures) cannot fail on a shim change; replaced by a checksum of hooks/turnend.sh before and after, and fixture g (identical saved status file) is the real guard; the chain's error output also goes to a file.
- 12 · Nit · FIX — "(a)–(e)" corrected to "(a)–(i)"; 3.4 step 5 no longer needs 3.1's pins to pass; `-Remove` also deletes the chain and chain-seen files; 3.5 step 1 fails visibly if a fixture file is missing. The reviewer's note that the "printed before" flag is global is accepted and written in Requirements.
- Not judged: whether Claude Code cancels a slow status line; whether Cognee finishes within 2 seconds; whether the VS Code extension runs status lines (all Owner checks).
Carried from the former feature 4 (its plan review round 1, 2026-12-03, fresh review, host instruction files visible; no Blocker, 2 Major, 3 Nit, all FIX and already folded into item 3.7 above): Major 1: the cap, worded bare in build-review and verify, could be read as skipping the security check or fresh reviewer (skills/build-review/SKILL.md:18, :22), now scoped to the tests the builder adds and naming what it never limits (F-20261203-07). Major 2: "a further test only when a named check fails" could let a fix after a review finding go unchecked (hooks/session.md:59), now an explicit re-run rule (F-20261203-08). Nits: "default" narrowed to restriction, refusal or exclusion; README step dropped; the diff check limited to named files. 3.6 and 3.7 are new text, so they need their own fresh review round before approval (see Event log).
Review round 1 of the revision (items 3.6 and 3.7, Goal and Done changes), 2026-12-03 17:44: fresh review (a subagent that had not seen this chat; host instruction files visible). Result: no Blocker, 4 Major, 5 Nit. Each cited line was re-read before accepting. Each Major is recorded as a raw incident (Stage review): F-20261203-09 to -12.
- 1 · Major · FIX — the new "never separate plans or feature files" contradicted text 3.6 left alone: skills/docs/SKILL.md:54, skills/plan/SKILL.md:58, skills/review/SKILL.md:47 and the breakdown goals that go to different stages. 3.6 step 5 aligns all of them and says a broken goal goes to /a:rootcause first and joins the plan as an Item. (F-20261203-09)
- 2 · Major · FIX — README.md:159-163 quote sizes and the old "offer a split" and "Ship-first" wording, so the earlier "README needs no edit" was wrong. 3.6 step 5 and 3.7 step 5 refresh those rows; Q4 and Q5 are marked revised; the "After the change" text is rewritten. (F-20261203-10)
- 3 · Major · FIX — the Fix gate sentence was underspecified. It now applies only when later Items exist, a bare /a:build or "continue" does not lift it (also after a /clear), the build review still runs once at the end, and nothing is committed at the gate without a separate go. (F-20261203-11)
- 4 · Major · FIX — circular Needs: round 2 of the build review of 3.1–3.5 would have failed Completion on the unbuilt revised Done lines. A scope line under Done says the revised parts apply from 3.6 and 3.7. (F-20261203-12)
- 5 · Nit · FIX — the constraint "pinned sentences stay in their files" now names the one replaced pin. 6 · Nit · FIX — Items 3.5 now matches the header (3/3 done). 7 · Nit · FIX — Goal item 2 now says the split is made as soon as the count shows it, before reading code or when the draft passes 12 steps. 8 · Nit · FIX — R9 now lists what each skill carries.
- 9 · Nit · CONTEST — "the new step 4 sentence repeats build step 4": evidence: skills/build/SKILL.md:14 stops only for "a step the plan did not foresee", so a refusal or restriction the model invents inside a planned step does not reach it; the new sentence is the point of rule A and is kept.
- Authority (low severity, accepted): Goal and Done were amended in place while the header still says Frozen: 2026-12-03; the amendments are dated I5 and I6 (build step 4's mechanism) and items 3.6 and 3.7 are at Gate, awaiting approval.
- Not judged: whether hooks/analyse.sh reads Cause only by field name beyond line 150 (read earlier, line 150 only); whether a model obeys the sentences (UNMEASURED).

## Decisions

- D1 · 2026-12-03 17:13 — the shim feeds hooks/statusline.sh through a here-string (`. statusline.sh <<< "$raw"`) instead of changing statusline.sh to accept preset input, as 3.4 step 2 first said. Why: same result, one file less changed, and the stable old shim copy keeps working with the new statusline.sh. Rejected: editing statusline.sh. Also in decisions.md.
- D2 · 2026-12-03 17:13 — fixture f of tests/statusline-fixtures.sh now measures the delay the chain adds against a run without a chain (must stay under 3 s, the child runs 20 s), not the absolute run time. Why: on this machine starting bash costs 0.5 s or more, and under load (the full check, or a parallel run) the absolute time reached 3.6 s and 6 s though the chain was cut off correctly; the check was measuring the machine, not the chain. Standalone the chain adds about 2.1 s. The 2 second limit itself is unchanged. Rejected: raising the absolute bound (still machine-dependent). A change to a check made during the build, so it is flagged for you in the reply. Also in decisions.md.
- D3 · 2026-12-03 17:13 — the installer also saves the whole original status line entry in a-skill/statusline-chain.json (plan said "restore the saved statusLine"); `-Remove` restores it from there with its refresh interval, and deletes the chain files.
- D4 · 2026-12-03 17:13 — a real limit found while building: on this machine bash start-up alone is 0.5 s, so under load a chained command may not finish inside 2 seconds and Cognee's line would show "timed out" on some refreshes. The limit is the variable `limit` at the top of hooks/statusline-shim.sh. Not changed without you (an Owner check times Cognee's script).

## Changes

- tests/check_skill.sh — pins3 block (8 sentences) added after pins2
- skills/rootcause/SKILL.md — step 2 start, step 8 stop line
- skills/plan/SKILL.md — From a root-cause report (Ship-first), Count first paragraph, step 1 Neighbour read bullet, step 5 Reuse candidates wording, step 10 two self-check lines
- skills/breakdown/SKILL.md — step 8 (one plan per goal); step 0 wording was already changed earlier today
- skills/review/SKILL.md — check 3 (Neighbour read)
- tests/statusline-fixtures.sh — new, 12 cases
- hooks/statusline-shim.sh — reads status data once, chains another status line after ours (2 s limit, files, exit 0)
- install-statusline.ps1 — -Chain, -ChainFrom, protected backup, -Remove restores
- README.md — shim, installer and tests rows for the chain
- skills/docs/SKILL.md — Reading (Live state is never read from a record), Writing (no live value), Failure records (search before writing, merge at once, State and lookup wording)
- skills/plan/SKILL.md — step 6 Live facts subsection, step 10 live-value self-check line
- skills/build/SKILL.md — step 3 target reuse and Live facts commands
- skills/prepare-clear/SKILL.md — step 4 No live value
- hooks/start.sh — Updated stamp, history sentence, [live ...] lines left out
- tests/start-fixtures.sh — new, 4 cases
- skills/rootcause/SKILL.md, skills/review/SKILL.md, skills/build-review/SKILL.md — name the pattern the incident joins; review Evidence invariant
- skills/close/SKILL.md — incidents already merged are left as they are
- tests/check_skill.sh — 12 more pins and the two fixture runs at its end
- README.md — start.sh, plan, rootcause rows and sizes, tests tree
- Items 3.6 and 3.7 (2026-12-03 18:15): tests/check_skill.sh — pin "one plan per goal" replaced by "one Item per goal" (on the user's word, I5 and I6), 5 more pins for 3.6 and 10 for 3.7; skills/plan/SKILL.md — Count first, Ship-first, step 9, step 10 self-check, step 6 Verification; skills/breakdown/SKILL.md — step 8; skills/build/SKILL.md — Fix gate (step 3), deviation sentence (step 4), cap (step 5); skills/docs/SKILL.md — Items are not new feature files, Cause bullet; skills/review/SKILL.md — "into Items", check 5; skills/build-review/SKILL.md — cap does not limit this review, "withheld"; skills/verify/SKILL.md — cap does not limit this check; templates/failure-incident.md — Cause placeholder; README.md — plan row wording, sizes of plan, build, review and verify. Review fixes (18:25): skills/plan/SKILL.md — Fix first in the fix Item's heading and a self-check line; skills/build/SKILL.md — Fix gate triggers on that heading; skills/breakdown/SKILL.md — a broken goal's fix is planned in that report's file; tests/check_skill.sh — pin "joins the plan as an Item" replaced, "Fix first" (plan, build) and four guard sentences pinned; README.md — plan size 14.8 KB. Review round 2 fixes (18:40): skills/build/SKILL.md step 2 — reads the Items headings; tests/check_skill.sh — the plan pin "Fix first" replaced by two longer fragments, "the Items headings" added for build

## Verification

R<n> → check → result (all run after the last edit to what they check; each was seen failing first except where noted):
- R1 fix first → pins "Ship-first" and "lite lane (session rules, ROUTE)" in tests/check_skill.sh → failed before (8 missing), PASS after. Proves the words are present, not that a model obeys them (UNMEASURED).
- R2 split first → pins "Count first." and "one plan per goal" → failed before, PASS after. (History: item 3.6 replaced the pin "one plan per goal" by "one Item per goal" on the user's word; see Results for 3.6 and 3.7.)
- R3 latest facts only → tests/start-fixtures.sh: resume text shows the Updated stamp, says running-system facts are history, leaves the `[live ...]` line out, valid JSON → 3 of 4 failed before, 4/4 after; pins for docs, plan, build, prepare-clear, review, start.sh → failed before (6), PASS after.
- R4 neighbour first → pins "Neighbour read:" (plan) and "Neighbour read" (review) → failed before, PASS after.
- R5 one pattern → pins (docs x2, rootcause, review, build-review, close) → failed before (6), PASS after.
- R6 own evidence first → pins "The tool's own evidence first." and "the tool's own commands" → failed before, PASS after.
- R7 two status lines → tests/statusline-fixtures.sh: our line first and unchanged with and without a chain, both lines with the same JSON, failing chain said, silent chain silent, hanging chain cut off (adds about 2.1 s), "printed nothing" hint, turnend.sh checksum equal (TURNEND_SUM given), installer refuses without -Chain and names it, -Chain, -Remove restore, -ChainFrom with the backup kept as .bak-a-skill-2 → 7 of 12 failed before, 12/12 after.
- Whole: `bash tests/check_skill.sh && bash tests/breakdown-fixtures.sh && bash tests/turnend-fixtures.sh` → PASS, 27/27, 18/18, exit 0. check_skill.sh also runs the two new fixture files; shown by a forced-failing start-fixtures in a temporary copy ("tests/start-fixtures.sh failed"). sha256 of hooks/turnend.sh equals the recorded 8208619c...12fe12b.
- Files changed by this build are all in code_scope (README.md, hooks/start.sh, hooks/statusline-shim.sh, install-statusline.ps1, skills/*, tests/*) plus this plan's records; .a/project.md untouched.
- Revision (I5, I6), built 2026-12-03 18:15 (history; the results are in the next line): R1 and R2 above were met by the first build; item 3.6 revises what they pin (Items instead of separate plans, the Fix gate), so they are re-run after 3.6. R8 → pins for the deviation sentence and the Authority word (3.7 steps 1–3); R9 → pins for the cap in build, build-review, verify, review and plan (3.7); R10 → pins for the cause bullet and the template (3.7); R4 of the old feature 4 → the full check command exits 0 and `git diff --stat` on the named files shows only code_scope files, session.md and turn.md untouched (3.7 step 5). UNMEASURED: whether a model in a real session splits into Items, stops at the Fix gate, adds fewer unrequested tests, states what it dropped or names a real cause; R11 is the measure.
- Results for 3.6 and 3.7 (18:15): the 6 pins of 3.6 failed before (6 missing), the 10 pins of 3.7 failed before (10 missing, seen); after the edits `bash tests/check_skill.sh && bash tests/breakdown-fixtures.sh && bash tests/turnend-fixtures.sh` → PASS, 27/27, 18/18, exit 0. R1 and R2 (revised) → pins "Fix gate" (plan, build), "never into separate plans", "one Item per goal", "joins the plan as an Item", "are Items of this feature" pass. R8 → pins "Never add a restriction, refusal or exclusion", "withheld, reinterpreted". R9 → pins "The checks stop at the plan.", "re-runs the plan's checks that cover it", "does not limit this review", "does not limit this check", "beyond what a Done line needs", "none is added for comfort". R10 → pins "is not a cause", template `not "a mistake"`. Old wording gone: a search of the plan and breakdown skills for "offer the split", "follow-up feature" and "separate plans, with what" finds 0. hooks/session.md and hooks/turn.md not modified (git status empty); the 8 files this work edited all differ from their checksums taken before 3.7, as expected; README rows for the plan, build, review and verify skills refreshed (the build-review size rounds to the same 8.8 KB). R11 is an Owner check. UNMEASURED: whether a model obeys the new sentences.
- Not run: anything on the real ~/.claude (the installer only ever ran on temporary settings files); a live session test of the new skill rules.

### Verify run · 2026-12-03 (Phase word Realign, read as Review_ok under feature 6)

- R1 to R6, R8, R9, R10: pins in tests/check_skill.sh → `bash tests/check_skill.sh && bash tests/breakdown-fixtures.sh && bash tests/turnend-fixtures.sh` run this turn after the last edit → PASS, 27/27, 18/18, exit 0 → verified as present text; whether a model obeys them is not shown (UNMEASURED).
- R3 and R7 fixtures: bash tests/statusline-fixtures.sh run this turn → 13/13; the start fixtures (now 7 cases, 3 added by feature 6) pass inside check_skill.sh → verified, against temporary files only.
- turnend.sh unchanged → sha256 8208619c…12fe12b, equal to the recorded value → verified.
- Scope: every changed file outside _docs is in code_scope (README.md, hooks, skills, tests, templates, install-statusline.ps1); .a/project.md untouched → verified. Nothing extra found beyond the plan's items and the I8 review fixes.
- Gaps, not failures: the fixes after round 2 (18:51) were not re-reviewed by a fresh reviewer; every Owner check below is open and is the user's; two review notes are undecided (turnend.sh line 102 backslash, shim temp-file names). Nothing was run against the real ~/.claude. Known failures: project lessons.md had no entry for this area; the global patterns file does not exist here, so it could not be looked at.
- Result: nothing failed. Phase is left as it was (no gap for /a:build; the open items are the user's).

### Owner checks

WAIVED by the user, 2026-12-03 22:00 ("waive owner checks and close feature 3"): every box below is accepted without being run; none was run.

- [ ] In a new session, give the skill a message with four or five separate asks and see it offer a split before reading code.
- [ ] With a confirmed root cause and a small tested fix, see the plan offer the fix alone first.
- [ ] Run the installer line to bring Cognee's status line back (from your backup; it makes a backup first): `powershell -File D:\tmp\lean-publish\install-statusline.ps1 -Chain -ChainFrom "$HOME\.claude\settings.json.bak-a-skill"`, then check in a terminal session that Cognee's line appears under the A Skill's, and whether the VS Code extension shows it at all (UNVERIFIED).
- [ ] Time Cognee's status line script once (its command is in settings.json.bak-a-skill) and confirm it finishes in under 2 seconds on a loaded machine; otherwise raise `limit` in hooks/statusline-shim.sh.
- [ ] /clear after a session that wrote a tagged live line, and see that the next session's resume text does not contain it and shows when the record was last updated.
- [ ] After a few real sessions, judge whether the skill saved time and cost and repeated fewer mistakes (the two unmeasured purposes, Q7).
- [ ] After 3.6: give the skill a message with four or five separate asks and see it split them into Items of one plan and tell you (this replaces the first check above, which expected only an offer). With a confirmed root cause and a small tested fix, see the fix as Item 1 and the build stop at the Fix gate for your yes (this replaces the second).
- [ ] After 3.7 (R11): in your next real build, any test the plan did not name is absent or stated in the reply with why; tell me if one went unstated.

## Build review

2026-12-03 17:21, round 1, fresh review, host instruction files visible. Items 3.1–3.4 at L, 3.5 at S.

- Self-check: build matches the plan (done earlier); checks ran after the last edit (done earlier, rerun now after the fix); Done lines each have a check (done earlier).
- Security check (3.4 trust boundary: the stored chain command, settings.json): ran in the fresh review. Notes, not Fails: the chain file is the boundary and is written from the user's own settings; temp file names in the shim are predictable (no mktemp); without a `timeout` binary every refresh shows "failed" while our line still prints.
- Invariants: Identity Pass. Evidence Pass (E11's "7 of 12 failed before" not reproduced by the reviewer; taken as the builder's observation). Completion Fail, fixed (Fail 1). Authority Fail, open (Fail 2). Sequence Pass.
- Known failures: no pattern store has entries; none present.
- **Fail 1 (fixed):** `install-statusline.ps1 -Remove`, chain branch, restored the saved entry without checking the status line was ours, so a status line set after `-Chain` was overwritten. Fixed: the branch refuses with "not ours" unless `-Force`. New fixture case seen failing first (11/12), now 13/13. Recorded as F-20261203-06.
- **Fail 2 (open, user decision):** fixture f (hanging chain) was changed during the build from "whole run under 3 s" to "added delay under 3000 ms against a no-chain baseline" without the user's yes. Recorded in D2. The new check can still fail (a shim that waits for the 20 s child). Decision for the user: keep the new check, or restore the 3 s bound and accept it failing on a loaded machine.
- Notes: fixture h runs only when TURNEND_SUM is set, so check_skill.sh never enforces "turnend.sh unchanged" (checked by hand, matches); `.bak-a-skill-2` is made once, so a different foreign backup in `.bak-a-skill` is overwritten on a later run; the docs "Merging at once" rule requires only the recording incident's cause to be CONFIRMED (earlier incidents could be HYPOTHESIS); hooks/session.md line 24 still says "Reuse it while nothing changes" (Q6: the session.md rewording is a proposal for the user, not built); start.sh drops only the tagged line, not continuation lines; the numbers in Q5 were accepted through "implement all now".
- Fail 2 decided 2026-12-03 18:00 (I7, option A): keep the changed hanging-chain check; the change in D2 is accepted by the user. Not a reversal of the Fail: the check was changed without the user's yes, and that is stated in D2 and recorded.
- Not done: round 2 (a fresh reviewer on the changed files) was waiting for the Fail 2 decision; it is now started.

### Round 2 · 2026-12-03 18:08 · fresh review (host instruction files visible) · items 3.1–3.4 at L, 3.5 at S
- Result: no Fail. All five invariants Pass; both round 1 Fails confirmed closed. The reviewer ran check_skill.sh (PASS), breakdown fixtures 27/27, turnend fixtures 18/18, statusline fixtures 12/12, start fixtures 4/4, and the checksum of hooks/turnend.sh equals the recorded one.
- Fail 1 (the -Remove guard): install-statusline.ps1:101 refuses a status line that is not ours without -Force; its fixture passes (the reviewer took the builder's "seen failing" as stated).
- Fail 2 (fixture f): decided by the user (I7). The reviewer checked it can still fail: with `timeout` removed from a temporary copy of the shim, it reported "FAIL hanging <- adds 20344 ms".
- Security check: no Fail; notes: predictable temp file names in the shim, temp files left behind if the host kills the shim mid-run, `.bak-a-skill-2` made once only.
- Known failure patterns: none exist to match (searched both stores).
- Notes, not Fails: (a) hooks/turnend.sh line 102 reads `msg=${msg//\/\\}`, which the reviewer ran and found no longer doubles a backslash (HEAD had `${msg//\\/\\\\}`); it comes from the earlier uncommitted cost-line work and is outside this build; no failing input exists today; pre-existing, reported to the user, not fixed. (b) README sizes for build, review and build-review are stale after this build; items 3.6 and 3.7 refresh them. (c) the round 1 notes stand (docs "Merging at once" needs only the recording incident's cause CONFIRMED; session.md line 24 unchanged, Q6 is a proposal; start.sh drops only the tagged line; fixture h runs only with TURNEND_SUM).
- Not assessable: whether a model in a real session follows the new sentences (Owner checks).
- Verdict for items 3.1–3.5: Sound (Owner checks open).

### Round 1 for items 3.6 and 3.7 · 2026-12-03 18:24 · fresh review (host instruction files visible) · rigor L
- Result: 3 Fails, 1 note on pin strength; Identity, Evidence, Authority and Sequence Pass; Completion Fail (minor, Fail 3). The reviewer ran the full check command (exit 0), read plan, build, build-review and verify whole, and searched for stale text (none left apart from Fail 1).
- Fail 1 (fixed): breakdown step 8 said a broken goal "joins the plan as an Item", but skills/rootcause/SKILL.md:58 creates its own feature file and skills/plan/SKILL.md:11 plans the fix in that file, so a mixed message would end in two plans. Fixed in what the text says, not in how root-cause works: breakdown now says the fix is planned in that report's feature file and linked under Links; the pin "joins the plan as an Item" is replaced by "planned in that report's feature file". Open for the user: whether such a fix should instead be an Item of the main plan (see the reply). F-20261203-13.
- Fail 2 (fixed): the build's Fix gate keyed on a mark the plan was not told to write, so after a /clear a build could run through every Item. The plan skill now says the fix Item's heading says Fix first (self-check line added); the build skill triggers on that heading; pins "Fix first" in both. F-20261203-14.
- Fail 3 (fixed, minor): this file's header Updated stamp, Current state and older Verification lines were stale after the 18:15 build; E19 sat after E23. Brought up to date. F-20261203-15.
- Note on pin strength (accepted, handled): the guard sentences "never the build review, the security check, the fresh reviewer ...", "does not lift it, also after a /clear", "Nothing is committed or pushed at the gate" and "If you decline, narrow or drop any part of what was asked" were not pinned; pinned now. They already existed, so those four pins passed at once and were not seen failing; the reviewer showed by removing sentences on temporary copies that the other pins fail when their sentence is removed.
- Answers to the specific questions: the cap sentence cannot reasonably be read as permission to skip a failing check, the review, the security check or the fresh reviewer (it exempts them in build, build-review and verify); the Fix gate is consistent with the resume rules, hard stops and step 6 (single Item: no gate); no other text still says a split is offered; the pin replacement is sound.
- Notes, not Fails: "study" and "re-check" in the cap are vague; "At the gate" in the Live-facts sentence of build step 3 now has two meanings; the gate question is not a numbered Clarification; with "the build review runs once at the end" an L fix could be committed (on the user's go) before its review, and the text does not say when the review runs if the user drops the later Items (build step 6 "every time" most likely covers it); the README build row does not mention the Fix gate, the cap or the deviation rule.

### Round 2 for items 3.6 and 3.7 · 2026-12-03 18:40 · fresh review of the fixes only (host instruction files visible)
- Result: 2 Fails and one decision for the user. Identity and Authority Pass; Completion Pass (the broken-goal point below is a decision, not a defect); Evidence Fail; Sequence Fail. The reviewer ran the full check command (exit 0).
- Fail (Sequence, fixed): the Fix first marker is in the Items headings, but build step 2 read only the header, Plan head, Report and the User summary's top lines (skills/build/SKILL.md:12), so a new session could pass the gate unseen. Build step 2 now reads the Items headings; pin "the Items headings" (seen failing first). F-20261203-16.
- Fail (Evidence, fixed): the pin "Fix first" matches twice in skills/plan/SKILL.md (Ship-first and the self-check line), so removing either stayed green. Replaced by two longer fragments, one per line: "and its Items heading says Fix first" and "has Fix first in its Items heading". They already existed, so they passed at once and were not seen failing. F-20261203-17.
- The Fix first marker fits the Items heading format (skills/docs/SKILL.md:30, the title is free text); the gate text is clear (single Item: no gate; a bare /a:build or "continue" does not lift it).
- Broken goal in a mixed message: breakdown step 8 now matches rootcause step 7 and the plan's root-cause rule, but it does not meet the wish for one plan: the bug's fix has its own feature file, linked to the main plan; nothing says who writes the link, and the link is written under Links of a file that may not exist yet when root-cause runs. The alternative is to change rootcause step 7 and the plan's root-cause rule so the fix is an Item of the main plan. Left to the user (see the reply and Decisions below).
- Pins seen failing on removal by the reviewer: build "Fix first", "does not lift it, also after a /clear", "Nothing is committed or pushed at the gate", "never the build review, the security check, the fresh reviewer"; "If you decline ..." and "planned in that report's feature file" occur once each (inferred, not observed). 
- Not examined: whether docs:54 "a new goal ... is a new feature file" clashes with breakdown's goals G1, G2 (the text was not changed this round). README build row does not mention the Fix gate, the cap or the deviation rule.
- Verdict for items 3.6 and 3.7: Sound once fixed (two rounds, the maximum at L); all Fails fixed and seen passing by the check command; Owner checks open; one decision open for the user (the broken goal).

### Fixes after round 2 · 2026-12-03 18:51 (I8, "fix whatever the review finds")
- Fixed, each with a check seen failing first: (1) the broken-goal question, Q14: breakdown step 8 and the plan skill now make a broken goal an Item "Diagnose <goal>" of the one plan, with the root-cause report written into the same file (pins "becomes an Item in that plan", "Diagnose <goal>"); (2) hooks/start.sh now also leaves out the indented continuation lines of a tagged live line (start fixtures 3 of 4 passed before, 4/4 after); (3) install-statusline.ps1 keeps a second, different foreign backup as .bak-a-skill-3, -4 ... instead of overwriting (statusline fixtures 12 of 13 before, 13/13 after); (4) docs "Merging at once" now needs the earlier incidents' causes CONFIRMED too (pin "share it with a CONFIRMED cause"); (5) the cap in build step 5 says "repeat of a check that already passed" instead of "re-check" (pin); (6) build step 3's "At the gate" is "At the approval gate" (pin); (7) the Fix gate says to record its question under Clarifications and that the build review runs when the user drops the later Items (pin "the build review runs then"); (8) README: build row mentions the Fix gate, the cap and reporting a declined or dropped part, the installer row names -3, -4, sizes of plan (15.0 KB) and build (6.7 KB).
- Not fixed, with the reason: (a) hooks/turnend.sh line 102 backslash escaping (`msg=${msg//\/\\}` removes nothing and no longer doubles a backslash): pre-existing, from the earlier uncommitted cost-line work; no input can carry a backslash today (the text holds model names and fixed text); this feature's constraint and the recorded checksum say turnend.sh stays as it is; put on the board To do for you to decide; (b) the shim's temp file names are predictable and are left behind if the host kills the shim mid-run (hooks/statusline-shim.sh): needs a kill test harness; only matters on a shared machine; not a defect today; (c) docs:54 against breakdown's goals G1, G2: read again, consistent (deliverables of one ask are Items, a later new goal is a new feature file); no change; (d) fixture h runs only with TURNEND_SUM, and session.md line 24 is Q6's proposal: unchanged by design.
- These fixes were not re-reviewed by a fresh reviewer (two rounds is the maximum at L); they are checked by the pins and fixtures named above and by the full check command: PASS, 27/27, 18/18.

## Event log (technical, in order, append-only)

- E15 · 2026-12-03 17:21 — Build review round 1 reconciled (see Build review). Fix for Fail 1: install-statusline.ps1 -Remove chain branch now refuses a status line that is not ours; tests/statusline-fixtures.sh gained a case, seen failing (11 passed, 1 failed) then 13 passed, 0 failed with TURNEND_SUM set. F-20261203-06 written.
- E1 · 2026-12-03 16:14 — User asked: "plan items 1, 2, 4, 5, 6, 7. and 3. instead of telling reread live shoudlnt we enforece that old info shouldnt be read and only latest should be refered? shouldnt we close the problem rather than forcing a different rule?"
- E2 · 2026-12-03 16:14 — Read: skills/docs, plan, rootcause, breakdown, review, build (first 60 lines), close, prepare-clear; hooks/session.md, turn.md, hooks.json, start.sh, statusline-shim.sh; install-statusline.ps1; tests/check_skill.sh; templates/work.md, lessons.md, failure-incident.md; .a/project.md; _docs/constitution.md, decisions.md, board.md, lessons.md. Found: the lite lane already exists in session.md ROUTE; session.md line 24 reuses the target "while nothing changes"; install-statusline.ps1 lines 73–76 refuse or discard another status line; settings.json.bak-a-skill line 233 holds Cognee's status line command; no pattern store has entries.
- E3 · 2026-12-03 16:14 — Checked: no /tmp/a-skill-status-* file exists for any session (the status line has not run); README lines 72–79 and 142–154 describe the status line and the old end-of-turn cost text.

- E4 · 2026-12-03 16:32 — User answered: "go with b for Q1 and Q2, i want cognee status line back  but without impacting the skills stauts line or end of session line". Plan updated: Q1 = B, Q2 = B, Q3 answered as above; change 7 gained a 2 second limit on the chain, an always-zero exit, and checks that our line and the end-of-turn line are unchanged. Checked `timeout` exists in Git bash (/usr/bin/timeout, exit 124 on timeout).

- E5 · 2026-12-03 16:50 — Review round 1 returned (no Blocker, 3 Major, 5 Nit); all folded into the plan as under Findings; incidents F-20261203-03 to -05 written.

- E6 · 2026-12-03 16:35 — Review round 2 returned (no Blocker or Major, 4 Nits); folded in as under Findings. Finding 3 of round 1 tested: `timeout 2 bash -c 'sleep 8 | cat'` ended in 2.1 s (pipe capture) and 2.2 s (file redirects). Phase set to Gate.
- E7 · 2026-12-03 16:35 — corrects E2 to E6 and the stamps on Q answers, I2, I3, Findings, the header and incidents F-20261203-03 to -05 (written 16:52): times from 16:20 to 16:52 were written from memory, not read from the clock, and the later ones lie in the future; the clock read 16:35 when the plan reached Gate. The order of events stands; the times between 16:14 and 16:35 are approximate.

- E8 · 2026-12-03 16:44 — Gate passed on the user's "implement all now". Phase: Implement, Frozen: 2026-12-03. Baseline: starting commit d419be3 on branch lean; uncommitted before the build: hooks/breakdown.sh, hooks/turnend.sh, skills/breakdown/SKILL.md, tests/turnend-fixtures.sh, hooks/learn-prices.awk (new), _docs/failures/raw/2026-12/F-20261203-02.md to -05.md (new), _docs/board.md, _docs/activity/2026-12/_ledger.md and this file. Of these, skills/breakdown/SKILL.md also receives step 4 of item 3.1; its earlier edit (the breakdown line wording, step 0) is ours from this chat at the user's "fix", so it is kept and the build review diffs around it. Target and environment: the local checkout D:\tmp\lean-publish (.a/project.md; production: no); nothing outside code_scope is touched except the installer run on a temporary settings file in tests.
- E9 · 2026-12-03 16:44 — sha256 of hooks/turnend.sh before this build: 8208619c095259969d5d3259f2e71b51aaa7df2a4e3b1ac756fdccf4612fe12b (for item 3.4's unchanged check).
- E10 · 2026-12-03 16:50 — Item 3.1 built (6 steps). Step 1: added pins3 to tests/check_skill.sh (8 sentences); check_skill.sh failed with 8 missing-sentence lines before the edits (seen failing). Steps 2-5: skills/rootcause/SKILL.md step 2 (The tool's own evidence first.) and step 8 (lite lane line); skills/plan/SKILL.md (Ship-first, Count first, Neighbour read bullet, the tool's own commands in Reuse candidates, two self-check lines); skills/breakdown/SKILL.md step 8 (one plan per goal); skills/review/SKILL.md check 3 (Neighbour read). Step 6: bash tests/check_skill.sh PASS; bash tests/breakdown-fixtures.sh 27 passed, 0 failed.
- E11 · 2026-12-03 16:50 — Item 3.4 built (5 steps). Step 1: tests/statusline-fixtures.sh written; 7 of 12 cases failed before the change (seen failing). Step 2: hooks/statusline-shim.sh reads the status data once and feeds it to statusline.sh by here-string, so hooks/statusline.sh needed no change (a decision: simpler than the plan's step 2, same result); chain run as timeout 2 bash -c with files for stdin, output and errors; always exit 0. Step 3: install-statusline.ps1 gained -Chain, -ChainFrom, a protected backup (.bak-a-skill-2) and a -Remove that restores the saved entry from statusline-chain.json. Step 4: README rows for the shim, the installer and the new test. Step 5: tests/statusline-fixtures.sh with TURNEND_SUM = the recorded checksum: 12 passed, 0 failed; hooks/turnend.sh checksum still 8208619c...12fe12b (unchanged).
- E12 · 2026-12-03 17:00 — Item 3.2 built (6 steps). Step 1: 6 pins added and tests/start-fixtures.sh written; check_skill.sh failed with 6 missing sentences and start-fixtures with 3 of 4 cases before the edits (seen failing). Steps 2-5: skills/docs/SKILL.md (Reading: Live state is never read from a record; Writing: no live value as a fact), skills/plan/SKILL.md (Live facts subsection, self-check line), skills/build/SKILL.md (reuse the target only until a boundary, run every Live facts command again), skills/prepare-clear/SKILL.md (No live value), hooks/start.sh (Updated stamp and the history sentence in the resume text; lines tagged [live ...] left out of the Current state it injects), skills/review/SKILL.md (Evidence invariant). Step 6: bash -n hooks/start.sh ok; tests/start-fixtures.sh 4 passed; check_skill PASS; turnend 18/18, breakdown 27/27, statusline 12/12.
- E13 · 2026-12-03 17:00 — Item 3.3 built (5 steps). Step 1: 6 pins added; check_skill failed with 6 missing sentences (seen failing). Steps 2-4: skills/docs/SKILL.md (search before writing, merge at once by the recording stage, State bullet and lookup wording adjusted); name-the-pattern lines in skills/rootcause, review, build-review; skills/close/SKILL.md (leave already merged incidents). Step 5: check_skill PASS.
- E14 · 2026-12-03 17:00 — Item 3.5 built (3 steps). Step 1: tests/check_skill.sh runs tests/start-fixtures.sh and tests/statusline-fixtures.sh at its end (a missing file or a failing fixture fails the guard); shown by running a temporary copy with a forced-failing start-fixtures: FAIL tests/start-fixtures.sh failed. Step 2: README rows for start.sh, the plan and rootcause skills (and their sizes), the rootcause tree line and tests/start-fixtures.sh. Step 3: see Verification. Observed: check_skill.sh now takes about 50 seconds because the installer cases start PowerShell several times; fixture f (hanging chain) took 6 s once under heavy parallel load against its 3 s bound.
- E16 · 2026-12-03 17:37 — User asked (I5, I6) to fold the former feature 4 into this one, to split a many-deliverable message into Items of one plan (not separate plans) and to add a gate behind the small fix. Re-read this file first: it had moved on (build review round 1 done, one Fail open for the user). Decision: add items 3.6 and 3.7 as a dated revision under Items and Report, amend Goal and Done (marked [revised]), add Q8–Q12 and I5, I6; Phase stays Implement because 3.1–3.5 are built and their build review is open; 3.6 and 3.7 are Phase Gate and Needs: 3.5 and its build review round 2.
- E17 · 2026-12-03 17:37 — Feature 4's file marked Stopped and merged (Links), its board block and ledger status changed; its incidents F-20261203-07 and -08 stay where they are.
- E18 · 2026-12-03 17:44 — Review round 1 of the revision returned (no Blocker, 4 Major, 5 Nit); cited lines re-read (docs:54, plan:58, review:47, breakdown:15, README:159-163: all as the reviewer said); folded in as under Findings. Incidents F-20261203-09 to -12 written (Stage review), cause CONFIRMED each, no earlier incident shares them.
- E20 · 2026-12-03 18:08 — Build review round 2 returned: no Fail (see Build review). The user's "A for both" (I7, 18:00) approved items 3.6 and 3.7 and kept the changed fixture f.
- E21 · 2026-12-03 18:08 — Baseline for the build of 3.6 and 3.7: starting commit d419be3 on branch lean; uncommitted before this build: everything feature 3's items 3.1–3.5 changed (README.md, hooks/start.sh, hooks/statusline-shim.sh, install-statusline.ps1, skills/breakdown, build, build-review, close, docs, plan, prepare-clear, review, rootcause, tests/check_skill.sh, tests/start-fixtures.sh, tests/statusline-fixtures.sh), the earlier cost-line work (hooks/breakdown.sh, hooks/turnend.sh, hooks/learn-prices.awk, tests/turnend-fixtures.sh), _docs/decisions.md, board, ledger and records. Those edits are ours or the user's and are never staged or overwritten; 3.6 and 3.7 edit lines in skills/plan, breakdown, build, build-review, verify, review, docs, templates/failure-incident.md, tests/check_skill.sh and README.md. Target and environment: the local checkout D:\tmp\lean-publish (.a/project.md; production: no).
- E22 · 2026-12-03 18:15 — Item 3.6 built (6 steps) on the go given by "A for both" (I7; the question said items are built after round 2). Step 1: pin replaced and 5 added; check_skill.sh failed with 6 missing sentences (seen failing). Steps 2–4: plan (Count first, Ship-first, step 9, self-check), breakdown step 8, build Fix gate, docs, review. Step 5: README plan row and sizes. Step 6: full check command PASS, 27/27, 18/18.
- E23 · 2026-12-03 18:15 — Item 3.7 built (5 steps). Step 1: 10 pins added, failed with 10 missing sentences (seen failing); checksums of the 8 files it edits taken first (temporary list, removed after). Steps 2–4: build steps 4 and 5, build-review, verify, review check 5, plan Verification, docs Cause bullet, template. Step 5: README sizes; full check command PASS; session.md and turn.md untouched. One check step kept to the plan: no extra test was added. Observed, not fixed: hooks/turnend.sh line 102 backslash escaping (round 2 note a): pre-existing, outside this work.
- E24 · 2026-12-03 18:25 — Build review round 1 of 3.6 and 3.7 returned (3 Fails, 1 note); cited lines re-read (breakdown:32, rootcause:58, plan:11-12, build:13: as the reviewer said). Pins added first: 3 failed (seen), 4 guard pins passed at once (existing sentences). Edits: plan Ship-first ("its Items heading says Fix first") and a self-check line; build Fix gate trigger ("an Item's heading says Fix first"); breakdown step 8 reworded; README plan size 14.8 KB. Full check command PASS, 27/27, 18/18, session.md and turn.md untouched. Incidents F-20261203-13 to -15 written (Stage build-review).
- E27 · 2026-12-03 18:51 — Fixed the open review findings on the user's "fix whatever the review finds" (I8), as listed under "Fixes after round 2". Tests first: start fixtures 3 of 4 passed, statusline fixtures 12 of 13, six new pins failed (all seen). Edits: hooks/start.sh, install-statusline.ps1, skills/breakdown, plan, build, docs, README.md, tests/start-fixtures.sh, tests/statusline-fixtures.sh, tests/check_skill.sh (the pin "planned in that report's feature file" replaced). Full check command PASS, 27/27, 18/18; hooks/turnend.sh checksum still 8208619c...; session.md and turn.md untouched. The turnend.sh backslash note and the shim temp files were not fixed (reasons above).
- E26 · 2026-12-03 18:40 — Build review round 2 of 3.6 and 3.7 returned (2 Fails, 1 decision for the user); cited lines re-read (build:12-13, the two "Fix first" lines in plan: 2 occurrences, build: 1). Pins first: "the Items headings" failed (seen); the two longer plan fragments passed at once. Fix: skills/build/SKILL.md step 2 reads "the Items headings". Full check command PASS, 27/27, 18/18; README build row 6.6 KB matches; session.md and turn.md untouched. Incidents F-20261203-16 and -17 written. Phase: Realign.
- E25 · 2026-12-03 18:25 — corrects the order of the Event log: E19 (written at 17:44) is listed after E23 because of an insertion error; the numbers and times stand.
- E19 · 2026-12-03 17:44 — item 3.6 now has 6 steps (step 5 aligns the other text, step 6 runs the checks); 3.7 step 5 corrected for README. The revision stays at Gate: the user has not approved it.

- E28 · 2026-12-03 22:00 — /a:verify run, nothing failed (Verify run block). The user waived the Owner checks and asked to close. Left open, by the user's closing without a decision (recorded as not applied): the hooks/turnend.sh line 102 backslash note (board To do) and the shim temp-file names note (added to board To do); no fresh re-review of the I8 fixes. Lesson: three failure patterns distilled into lessons.md (P-1, P-2, P-3) from incidents F-20261203-03, -04, -06 to -17; F-20261203-02 (LIKELY) and F-20261203-05 (HYPOTHESIS) stay pending. Closed.

## Current state

- Updated: 2026-12-03 18:51
- Read to continue: Build review (the two sections for 3.6 and 3.7), then Verification › Owner checks
- Working tree: uncommitted from earlier today and not part of this plan: hooks/breakdown.sh, skills/breakdown/SKILL.md, hooks/turnend.sh, hooks/learn-prices.awk, tests/turnend-fixtures.sh, _docs/failures/raw/2026-12/F-20261203-02.md; other sessions' edits may also be present
- Context not recorded elsewhere: Q1–Q3 are answered; review rounds 1 and 2 are done and folded in (see Findings); the plan was approved on "implement all now" and built; build review round 1 is done (one Fail fixed, one open for the user); a revision (I5, I6) added items 3.6 and 3.7, approved by "A for both" (I7), built 18:15, build review round 1 found 3 Fails and round 2 found 2 (all fixed by 18:40, check command PASS); items 3.1–3.5 are Sound (Owner checks open) after their round 2; open for the user: how a broken goal in a mixed message is planned
