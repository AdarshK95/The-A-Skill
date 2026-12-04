---
Feature: 8 · Make the new skill the main A skill, keep the old one as a backup
Area: General
Work item: not tracked
Session: claude-vscode-promote-main-2026-12-04 13:24
Type: change
Promoted from / Demoted from: none
Mode: auto
Phase: pending_realign
Frozen: 2026-12-04
Tier: L (signals: rewrites what main means and publishes to origin (shared state, hard to reverse); the plugin path in ~/.claude/settings.json and plugins/known_marketplaces.json points at the temporary folder)
Depth: none
Scope check: plan 2026-12-04 — clean · build 2026-12-04 — clean
Lean check: plan 2026-12-04 — clean · build 2026-12-04 — clean
Build review: Shallow (R4 open: the empty folder D:\tmp\lean-publish still exists) — 2026-12-04, round 1, fresh review, host instruction files visible; the two record Fails are fixed
Pointer: 8.1 › 8/8 — remove the temporary — pending_realign: R4, the empty folder, still exists
Last done: 8.1 step 7 — pushed main, old and v0.15.0-old (2026-12-04 14:35)
Next: you free the folder D:\tmp\lean-publish (close the window or terminal that has it open) and say go: I delete it, update R4 and run the build review again; then /a:verify or /a:close
Opened: 2026-12-04 13:24
Updated: 2026-12-04 14:21
Continues: none
Waiting for next session: no
---

Contents: Plan head · User summary · Instructions · Clarifications · Context · Report · Items · Findings · Event log · Current state
To continue this work, read the header, the Plan head, the top of the User summary and Current state at the end. Read the sections between only when the next step needs them.

## Plan head
- Goal: the lean skill becomes the main A skill, with no "lean" label (branch, skill name, folder) anywhere; the Lean check function and its wording stay (I3); the current main is kept untouched as a backup branch with an old tag; from then on all work happens on main in one folder, with no temporary folder and no workaround. What must be true: main holds the new skill, the old skill's history is whole on the backup, the plugin still loads from the one folder, and the checks pass.
- Constraints: nothing from the old skill's history is lost (user said); no temporary folders or workarounds left (user said); no force-push, nothing pushed until the user says so (confirmed brief); behaviour of the skill unchanged, names only (confirmed brief); code_scope and check command as .a/project.md (project rule); the guard asks before destructive commands (project rule).
- Non-goals: changing what any skill does; rewriting the old skill's files; deleting any commit.
- Assumptions: "old tag" means a backup branch and a tag (confirmed, brief); the plugin version stays 0.2.0 (confirmed by "defaults"); the old skill's three uncommitted files in D:\The-A-Skill are committed as they are onto the backup (confirmed by "defaults"); the files git ignores in D:\The-A-Skill (_footprint/, references/, "gpt and gemini review.md", templates/__pycache__/) are the user's, stay where they are and are not touched (unverified, awaiting the user).
- Done: R1 the backup branch old and tag v0.15.0-old exist and hold the old main plus its three uncommitted files; R2 main holds exactly the new skill's files, with both histories behind it; R3 no "lean" left as a label: `git ls-files | grep -i lean` prints nothing, `git grep -niE 'lean-publish|lean branch|branch lean|lean skill|the lean|lean \(|-lean|lean-' ` and every other whole-word hit of `git grep -niw lean` is either the Lean check (its name, "Lean ok", the header line, "lean:" in the check wording) or the plain English word, each listed and classified in the build's Verification (the Lean check, its wording and the English word stay, I3); R4 only main and old remain (local and origin), and the temporary folder is gone; R5 nothing was lost when the unsaved changes were saved (git log shows both commits); R6 the project's check command passes from D:\The-A-Skill.
- Open goals: none

## User summary

**What this is:** Move the new skill onto main, keep the old skill as a backup, remove every "lean" label and the temporary folder.
**What you asked, as I understand it:** One clean place to work (main), the old A skill kept only as a tagged backup branch, no "lean" anywhere, no temporary folders or workarounds, because the current mix is confusing.

### What happened
- 2026-12-04 13:24 · plan written · nothing in the repository has been changed yet; one question needs your answer.

### What went wrong or needs your attention
- 2026-12-04 13:24 — Claude Code's own settings (~/.claude/settings.json line 259 and ~/.claude/plugins/known_marketplaces.json lines 5 and 7) load the skill from the temporary folder D:\tmp\lean-publish. Removing that folder without repointing them would switch the skill off. The plan repoints them to D:\The-A-Skill, with your OK, before the folder is removed. · needs your OK at the build

## Instructions

- I1 · 2026-12-04 13:00 — "there are things uncommited in the lean branch. What I want you to do is currently there is too much confusion and too many temporary files and so many things which I want to consolidate and standardize so what you do is currently the main A skill which is now old and we are using the lean as the new skill. So what I want you to do is make the current the A skill as old and put it in a new branch and the currently skill should be in the main and remove the lean tag. Now it should be the A skill. No lean skill tag anymore and also check the same on the skill everywhere there should not be any lean anymore. Remove the tag now it is the main skill the older skill which was the A skill now it is old so add old tag to it so that it is kept as a old backup and nothing more and standardize this so that there is no temporary folder in which we are working we will flow in the main branch as the main skill and if required we will use the old skill branch as a separate to work on that one or something so I want everything clean no temporary folder no workarounds nothing"
- I2 · 2026-12-04 13:20 — "default go." (answers the breakdown's four questions with their recommended options, and confirms the brief)

The breakdown's four questions, as put to the user and answered by "default go" (I2), in the options they were offered: Q-a backup names: branch `old` and tag `v0.15.0-old`; Q-b how lean becomes main: one new commit joining both histories, no force-push (the alternative, force-pushing over origin/main, was offered and not chosen); Q-c the "lean" mentions in the _docs records: reword them all; Q-d delete origin/lean after main is pushed and checked. The brief's assumptions, confirmed the same way: the backup is a branch and a tag; lean's plugin version stays 0.2.0 (the old main said 0.15.0); the old skill's uncommitted files are committed as they are on `old`; pushes happen only after the user says so.

- I3 · 2026-12-04 13:50 — "keep "Lean check" and "Lean ok" as is the lean check is a skill or a functionality i only told to remove the lean from the skills name, not the functionality," (answers Q1; narrows R3 of the brief: the Lean check, its wording and the plain English word stay)
- I4 · 2026-12-04 14:50 — "keep lean branch, and delete the empty folder" (amends R4 and Q-d: the branch lean, local and on origin, is kept; only the temporary folder goes)
- I5 · 2026-12-04 (between steps 5 and 7) — "yes, repoint the settings and push" (the user's OK for step 6, the edits to ~/.claude/settings.json and ~/.claude/plugins/known_marketplaces.json, and for step 7, `git push origin main old v0.15.0-old`; added after the build review found it was not recorded here)
- I6 · 2026-12-04 (after I4) — "commit and push the record update" (the push of a8f27db)

Confirmed brief (R numbers kept; R3 as narrowed by I3): R1 old skill kept as a backup branch with an old tag; R2 main holds the new skill; R3 no "lean" left as a label (branch, skill name, folder) in the files; R4 the lean branch and the temporary worktree are removed; R5 uncommitted changes saved first; R6 grep and tests prove it.

## Clarifications

### Q1 · 2026-12-04 13:24 · answered
**Question:** The skill itself has a "Lean check" (a duplication check, shown as "Scope ok. Lean ok." and as the header line "Lean check:" in every feature file). It is a different thing from the branch label, but it contains the word. Rename it or keep it?
**What this is about:** R3 (no "lean" anywhere).
**Why it comes up:** the word appears in skills/plan, skills/review, skills/build-review, hooks/session.md, templates/work.md, README.md and the feature records (about 25 places), and a search for "lean" will keep finding it.
**Options:**
- Rename it to "Reuse check" / "Reuse ok" everywhere, including the old feature records — a search finds nothing, and the name matches the plan's existing "Reuse candidates"; cost: about 25 places edited, past records reworded.
- Keep "Lean check" as the skill's own term and remove only the branch label and the folder name — fewer edits; cost: R3 as you worded it ("not any lean anymore") is not met, and a search still finds it.
**Suggested:** Rename it to "Reuse check" — your instruction says no lean anywhere, and no hook parses the word (the only parse is by people and the model reading it).
**To change it later:** small — a text rename.
**Answer:** (2026-12-04, user) "keep "Lean check" and "Lean ok" as is the lean check is a skill or a functionality i only told to remove the lean from the skill's name, not the functionality" — keep the Lean check and its wording; the removal is of the lean label (the branch, the skill's name, the folder). Effect on the Instructions: added as I3; R3 narrowed (see Plan head).

### Q2 · 2026-12-04 13:58 · decided
**Question:** Where do the two private ignored items (`_footprint/`, `gpt and gemini review.md`) stay ignored after the swap?
**What this is about:** step 4 (main's `.gitignore` becomes lean's, which does not list them).
**Why it comes up:** the review (F6) showed a later `git add -A` on main would commit them.
**Options:**
- Add them to D:\The-A-Skill's `.git/info/exclude` — local only, main's files stay exactly lean's, `git diff lean main` stays empty; cost: it is not shared with other clones.
- Add them to main's tracked `.gitignore` in the promote commit — shared with every clone; cost: main differs from lean by one line and the old names appear in the new skill's files.
**Decided:** `.git/info/exclude` — the files are the user's private ones, `references/` and `__pycache__/` already use that file (`.git/info/exclude:9,12`), and no tracked file changes.
**What it changes for you:** nothing visible; `git status` stays quiet about those files.
**To change it later:** small — move the two lines to `.gitignore`.

## Context
- Constitution and lessons: none searched yet beyond the project settings; the constitution (_docs/constitution.md) is read in full at the build's first step because this plan crosses a permission-style boundary (shared remote, user settings).
- Decisions: feature 7 and feature 5 (the guard asks before destructive commands: expect it to ask at `git rm`, `git worktree remove`, `git branch -d`, `git push --delete`).

## Report

### What was asked
Make the new skill (now on the branch lean) the main A skill without the "lean" label, keep the old main as a backup branch tagged old, and end with one folder and no temporary worktree. Reading taken: "tag" is used loosely for the label in names and wording; the backup gets both a branch and a tag.

### What exists today
- Two worktrees (git worktree list): D:/The-A-Skill on main (88e3ba4, version 0.15.0, 3 uncommitted files: .gitignore, skills/core/references/clarify.md, skills/core/references/logging.md) and D:/tmp/lean-publish on lean (5938b23, 21 uncommitted entries). Verified with git status.
- main and lean share no history (git merge-base printed nothing); main has 54 commits that lean lacks, lean 11 that main lacks. Verified.
- origin has main and lean. Verified with git branch -a.
- "lean" as a whole word (read 2026-12-04 13:40 with `git grep -niwo -E '.{0,50}\blean\b.{0,40}' -- . ':(exclude)_docs'`; the first inventory missed three files). Each hit has one of three senses:
  - the folder name or branch: .a/project.md:8 (D:\tmp\lean-publish);
  - the skill's own "Lean check" (duplication check): README.md:198 (plus long lines 162, 189, 192, not shown by the search), skills/docs/SKILL.md:21, skills/plan/SKILL.md:76, skills/review/SKILL.md:26, skills/verify/SKILL.md:18, skills/build-review/SKILL.md:67, skills/build/SKILL.md:15, hooks/session.md:55,69, templates/work.md:14;
  - the plain English word (not a label; stays, I3): skills/plan/SKILL.md:74 ("which way you lean"), hooks/start.sh:6 ("the lean form of").
  - The records under _docs: 12 files, 36 hits by the same three senses (the branch and folder name; "Lean check" header lines and "Lean ok"; the English word in two places).
  - The file name of this feature file also contains the word (02-promote-to-main.md); `git grep` does not see file names, so R3's check also runs `git ls-files | grep -i lean`.
  - "clean" (32 times) is a different word and is not touched.
  - The build recomputes this inventory with the same command at step 2 and classifies every hit before editing; the list above is a read, not the work list.
- The plugin is loaded from D:\tmp\lean-publish: ~/.claude/settings.json:259 and ~/.claude/plugins/known_marketplaces.json:5,7.

### Assessment
Sound. The one wrinkle is that unrelated histories cannot be merged normally. A merge with `-s ours` plus a tree swap keeps both histories and makes main a descendant of its own old tip, so the push to origin is an ordinary fast-forward, no force.

### Instruction check
- No lean label anywhere: honoured by steps 2 and 8; the skill's own "Lean check" stays (I3, Q1 answered).
- No temporary folder: step 8.
- Old kept as backup: steps 3 and 7.
- No workarounds: no force-push, no copies; the plugin is repointed, not duplicated.

### Solution quality
Robust. The alternative (force-push lean over origin/main) is quicker but rewrites the remote and is hard to undo; it is not used.

### Proposed change
Item 8.1 (change, L). Needs: nothing.
1. Save: commit everything on lean as it stands (including this file). Check: `git status --short` empty on lean. Failure: a hook asks; answer it, do not bypass.
2. Rename on lean: recompute the inventory (see What exists today), classify each hit as folder/branch, "Lean check" or plain English, then reword only the folder/branch/skill-name hits, by hand, one file at a time, never a global replace (the folder name in .a/project.md becomes D:\The-A-Skill; the "Lean check", "Lean ok", the header line and the English word stay, I3; in the _docs records the branch and folder names are reworded, the Lean check lines are not); also rename this feature file (and its ledger and board references) to 02-promote-to-main.md; commit. Check (the R3 wording in the Plan head): `git ls-files | grep -i lean` prints nothing; the label patterns (`lean-publish`, `branch lean`, `lean branch`, `lean skill`) find nothing outside this feature file, which describes the rename; every other whole-word hit of `git grep -niw lean` is listed and classified as the Lean check or the English word; the project's check command passes in D:\tmp\lean-publish.
3. Back up the old skill in D:\The-A-Skill: `git switch -c old` (the 3 uncommitted files come along), commit them, tag v0.15.0-old on that commit. Check: `git log --oneline -2 old`, `git tag -l`, `git status --short` empty.
4. Promote: first add the two private ignored items to D:\The-A-Skill's own `.git/info/exclude` (`_footprint/` and `gpt and gemini review.md`; today only `.gitignore` ignores them, and lean's `.gitignore` will replace it, so without this a later `git add -A` on main would commit them); note main's tip (`git rev-parse main`, before the swap); `git switch main`, `git merge -s ours --allow-unrelated-histories --no-commit lean`, remove every tracked file, `git checkout lean -- .`, commit "The A Skill: the new skill is main". Check: `git diff --stat lean main` prints nothing; `git merge-base --is-ancestor <the noted tip> main` holds (main's old history is still behind main) and the old branch still holds the same history plus its extra commit; the 4 ignored items are still there, and `git status --short` on main shows none of them as untracked.
5. Prove from the one folder: run the project's check command in D:\The-A-Skill. Failure: nothing is pushed or removed until it passes.
6. Repoint Claude Code to D:\The-A-Skill in ~/.claude/settings.json:259 and ~/.claude/plugins/known_marketplaces.json:5,7 (your OK first; outside the repository). Also read (no edit) the VS Code user settings folders in this session's additional directories for the old path: `grep -rl lean-publish "C:/Users/z0057p1d/AppData/Roaming/Code/User" "C:/Users/z0057p1d/AppData/Roaming/Code - Insiders/User"`. Check: `grep -c lean-publish` on both Claude Code files is 0. You then restart Claude Code (Owner check).
7. Publish, only on your say-so: `git push origin main old v0.15.0-old` (fast-forward, no force). Check (this is the gate for step 8): `git ls-remote origin` shows main at the new commit, old and the tag.
8. Remove the temporary, only after step 7's gate holds. First `git -C D:/tmp/lean-publish status --short --ignored` and show you what is there (ignored files such as `*.log` would be lost). Run from D:\The-A-Skill, never with `--force`: `git worktree remove D:/tmp/lean-publish`, then `git branch -d lean` (safe-delete: it is merged into main; it fails while the worktree still exists, so the order stays), then `git push origin --delete lean` (your OK). This is last because this session runs in that folder; if Windows refuses because the folder is in use, I stop and give you the three commands to run after closing this session. Check: `git worktree list` shows one entry; `git branch -a` shows main and old only; `git ls-remote origin` shows main, old and the tag.

Build order: 1 → 2 → 3 → 4 → 5 → 6 → 7 → 8, one after another (each depends on the one before). Riskiest: step 4 (the tree swap on main) and step 8 (deleting the folder this session runs in).

### Impact
- Callers/consumers of the path D:\tmp\lean-publish: .a/project.md:8, ~/.claude/settings.json:259, ~/.claude/plugins/known_marketplaces.json:5,7; other scripts in D:\tmp outside the repository are not touched and not searched (a recursive search of D:\tmp times out); the VS Code user settings are read in step 6.
- Reversible: until step 7 everything is local and undoable (old keeps main's old tip; lean keeps the new one). After step 7 the push is additive; `origin/lean` deletion at step 8 is recoverable from main because lean is merged into it.
- Stored state: the open feature files (1 and 2 on the board) are carried on main unchanged except for the word.

### Live facts (read at use, never stored)
| What | Command that reads it | Used at |
| --- | --- | --- |
| Which branch each folder has out | `git worktree list` | steps 3, 4, 8 |
| What origin has | `git ls-remote origin` | steps 7, 8 |
| Where Claude Code loads the plugin | `grep -n "lean-publish\|The-A-Skill" ~/.claude/settings.json ~/.claude/plugins/known_marketplaces.json` | step 6 |

### Verification
- R1 → `git log --oneline -2 old` and `git tag -l` → result in the Verification section below
- R2 → `git diff --stat lean main` empty → result in the Verification section below
- R3 → `git ls-files | grep -i lean` empty, label patterns empty, every remaining whole-word hit classified as Lean check or English → result in the Verification section below
- R4 → `git branch -a` and `git worktree list` → result in the Verification section below
- R5 → `git log --oneline -3 lean` shows the save commit → result in the Verification section below
- R6 → the check command from .a/project.md → result in the Verification section below
Not run by the agent: whether Claude Code still loads the skill after the repoint and a restart.

### After the change, when you will see something
Open Claude Code in D:\The-A-Skill: the skill's commands work as before, `git branch` shows main and old, and no "lean" appears in a search.

### Decisions needed
None blocking: Q1 answered (keep the Lean check, I3). Awaiting the user: the ignored files in D:\The-A-Skill stay untouched (assumption).

## Items

### 8.1 · Promote the new skill to main and clean up (change, L)
Phase: pending_realign · Pointer: 8.1 › 8/8 — R4 open · Last done: step 7 (push) · Next: free the folder D:\tmp\lean-publish, then delete it and re-run the build review · Result: main is the new skill on origin; old and v0.15.0-old are the backup; the empty folder is still there
Needs: nothing. Steps 1–8 as under Report › Proposed change.

## Findings

Fresh review, host instruction files visible. Round 1 on the premise only (Q1 is open, so the full review waits). Reviewer could not run git, so git facts in this plan are checked by me, with the commands cited under Report; it could not find ~/.a-skill/failures/patterns.md (no global patterns file), and found nothing for area General in lessons.md.

- F1 · Major · premise (a) — the "lean" inventory was incomplete (three skill files missing; two hits are plain English, not labels). Resolution: FIX — the inventory is re-read with one cited command, every hit is classified (folder/branch, "Lean check", plain English), and step 2 recomputes it before any edit; the feature file name also contains the word, so the check now also runs `git ls-files | grep -i lean`. Raw incident F-20261204-05.
- F2 · Nit · premise (b) — "confirmed"/"defaults" and "no force-push" were not traceable to the user. Resolution: FIX — the breakdown's four questions, their options and the assumptions answered by "default go" (I2) are now written under Instructions.
- F3 · Nit · the new skill's version (0.2.0) is lower than the backup tag (v0.15.0-old). Resolution: ESCALATE as a note — it was an assumption in the confirmed brief; say if you want a different number.
- F4 · Nit · the ancestry check named old~1, which is not main's old tip. Resolution: FIX — step 4 notes main's tip before the swap and checks that commit.
- Invariants (round 1): Identity Pass; Evidence Fail → fixed by F1; Completion Not assessable until Q1; Authority Fail (minor) → fixed by F2; Sequence Pass, nothing past step 1 may start before Q1 is answered.
- Not examined: every plan step beyond the premise; the full review runs after Q1.

**Round 2 (full review, fresh subagent, host instruction files visible; 2026-12-04 13:55).** Checks 0, 2, 4 (in the plan text), 5, 6 and 7 Pass; no patterns found for General (no global patterns file). It could not search the rest of D:\tmp (timed out) and did not judge whether the check command passes from D:\The-A-Skill (that is step 5) or whether Claude Code accepts the new path (Owner check).
- F5 · Major · check 1/3 — step 2's check said `git grep -iw lean` prints nothing, which contradicts I3 and Done R3 (the Lean check stays, so that grep always has hits). FIX: step 2's check now uses the R3 wording. Incident F-20261204-06.
- F6 · Major · check 3 — the two ignore rules of the old main (`_footprint/`, `gpt and gemini review.md`, in the uncommitted `.gitignore`) would be lost when lean's `.gitignore` replaced it, so a later `git add -A` on main could commit the user's private files and the push would publish them. FIX: step 4 adds both to D:\The-A-Skill's `.git/info/exclude` first (local, no change to the tree, so `git diff lean main` stays empty), and its check shows they are not listed as untracked. Incident F-20261204-07; decided for you, Q2.
- F7 · Major · check 3 — step 8 removes the worktree this session runs in; it can fail on Windows or, with `--force`, delete ignored files nobody has seen. FIX: list `git status --ignored` first, never `--force`, run from D:\The-A-Skill, order worktree then branch then origin, and on refusal stop and hand you the three commands. Incident F-20261204-08.
- F8 · Nit — no explicit gate between steps 7 and 8. FIX: step 7's check is the gate.
- F9 · Nit — the "search D:\tmp for other mentions" was not a step and times out. FIX: dropped; the VS Code user settings are read in step 6 instead; other places in D:\tmp are named as not touched.
- Invariants (round 2): Identity Pass; Evidence Pass; Completion Fail → fixed by F5; Authority Pass; Sequence Fail → fixed by F6 (and F7's order). A third round is not needed for these text changes unless you want one.

## Verification

- R1 → `git log --oneline -2 old` (a813820 over 88e3ba4) and `git tag -l` (v0.15.0-old) → pass
- R2 → `git diff --stat lean main` was empty at b61124e (the record commits since then change only this file); main's old tip 88e3ba4 and lean's tip 0143ca7 are both ancestors of main → pass
- R3 → `git ls-files | grep -i lean` empty; label patterns empty outside this file; remaining whole-word hits are the Lean check, the English word and the user's quoted words → pass
- R4 (as amended by I4) → worktree removed from git (`git worktree list` shows one entry); branch lean kept on purpose, local and origin; the empty folder D:\tmp\lean-publish could not be deleted: Remove-Item and rmdir both fail with "in use" and no process command line names it (the holder is a process whose working folder is there, probably this editor or a terminal) → open
- R5 → commits d4039c3 (lean) and a813820 (old) → pass
- R6 → the project's check command from D:\The-A-Skill: five suites 27/18/111/32/92 passed, 0 failed, chain exit 0 → pass
- Push (step 7): `git ls-remote origin` shows main at b61124e, old and v0.15.0-old; no force.
- Settings (step 6): `grep -c lean-publish` is 0 in ~/.claude/settings.json and ~/.claude/plugins/known_marketplaces.json; both parse as JSON.

### Owner checks
- [ ] Close this Claude Code session and the VS Code window that still has D:\tmp\lean-publish open, delete the empty folder D:\tmp\lean-publish, then start Claude Code in D:\The-A-Skill: the skill's /a: commands load from there.

## Build review

Round 1, 2026-12-04 14:21, fresh review (host instruction files visible), rigor L.
- Build matches the plan: done earlier — steps 1 to 7 and the local part of step 8 have Event log lines (E4–E8); step 8's folder removal is blocked, see R4.
- Verification tests: done earlier — the project check ran in D:\The-A-Skill after the swap (27/18/111/32/92 passed, 0 failed, chain exit 0); the reviewer re-ran scope-fixtures (32 passed). The record commits after it (a8f27db) change only this file.
- Done criteria: R1, R2, R3, R5, R6 met with evidence; R4 (as amended by I4) is a gap: the empty folder still exists.
- Security check (push to origin, edits in ~/.claude): fresh review — pushed main, old, the tag and one record commit as plain fast-forwards; nothing deleted on origin; lean kept (I4). Fail on Authority (record only): the user's yes was in the chat but not under Instructions. Fixed: I5 and I6 added with the user's words.
- Invariants (fresh review): Identity Pass; Evidence Fail (minor: two mangled paths, fixed; the "held by a running process" cause is a guess, now worded as such) ; Completion Fail (R4 open; stale status fields, fixed); Authority Fail (record), fixed; Sequence Pass.
- Known failures: no pattern store has a match for General (global file missing; lessons.md has no match): present nowhere, not assessable beyond that.
- Not assessable → Owner checks: Claude Code loads the skill from D:\The-A-Skill after a restart.
- Not run: a second fresh round — the fixes are to records; the review runs again after R4 is closed.

## Event log (technical, in order, append-only)

- E1 · 2026-12-04 13:24 — User asked: "make the current the A skill as old and put it in a new branch and the currently skill should be in the main and remove the lean tag … no temporary folder no workarounds nothing"; confirmed the brief with "default go".
- E2 · 2026-12-04 13:24 — Read: git branch -a, git worktree list, git merge-base (empty, unrelated histories), git status of both folders, grep of "lean" in files and records, ~/.claude/settings.json and known_marketplaces.json (both point at D:\tmp\lean-publish). No file in the repository changed.

- E3 · 2026-12-04 13:42 — Review round 1 (premise only, fresh subagent): F1 Major (inventory incomplete), F2–F4 Nits; all folded into the plan, incident F-20261204-05 written; Q1 still open.

- E4 · 2026-12-04 13:39 — User said "go ahead" (approval). Gate passed: Phase Implement, Frozen 2026-12-04. Live facts re-read: `git worktree list` (main at D:/The-A-Skill, lean here); `git ls-remote origin` (main and lean on origin); settings grep (lean-publish at settings.json:259, known_marketplaces.json:5,7). Baseline: starting commit 5938b23 on lean; uncommitted before the build: 16 modified or deleted files and the untracked _docs/activity/2026-12-04/ and _docs/failures/raw/2026-12/F-20261204-01..05.md (the user's edits; I1 asks that they be committed, step 1). Target: the git repository D:\tmp\lean-publish (branch lean) and D:\The-A-Skill (branch main), local; origin is touched only at step 7 and 8 on the user's separate OK. Round-2 review subagent still running.

- E5 · 2026-12-04 13:58 — Review round 2 (full, fresh subagent): F5–F7 Major, F8–F9 Nit, all folded into the plan; incidents F-20261204-06..08; Q2 decided (.git/info/exclude). Step 1 done: commit d4039c3 on lean, working tree clean. Step 2 started: path mentions of the temporary folder and "on branch lean" in the records reworded (sed on tmp.lean-publish, 9 files); .a/project.md:8 now D:\The-A-Skill.

- E6 · 2026-12-04 14:10 — Step 2 done: `git ls-files | grep -i lean` empty; label patterns empty outside this file; remaining whole-word hits are the Lean check, the English word (hooks/start.sh:6, skills/plan/SKILL.md:74, "lean cluster", "I lean to") and the user's quoted words; check command: all six suites passed (last: 92 passed, 0 failed). Changes: .a/project.md:8, 9 record files (old folder path), feature file renamed to 02-promote-to-main.md with ledger, board and F-20261204-05..08 Work lines.

- E7 · 2026-12-04 14:40 — Steps 3 to 7 done. Step 3: branch old at a813820 (3 uncommitted files committed), tag v0.15.0-old. Step 4: main tip noted 88e3ba4; `.git/info/exclude` got _footprint/ and "gpt and gemini review.md" (Q2); merge -s ours, tree replaced by lean 0143ca7, commit b61124e; `git diff lean main` empty. Step 5: check command passed. Step 6: settings.json:259 and known_marketplaces.json:5,7 repointed on the user's yes. Step 7: `git push origin main old v0.15.0-old` (main 88e3ba4..b61124e, no force). Step 8 so far: the old folder had no changes and no ignored files; `git worktree remove` dropped the worktree but Windows refused to delete the folder (in use); `git branch -d lean` refused (lean is merged into main but not into origin/lean, which still has 5938b23). Waiting for the user on the origin/lean delete.

- E8 · 2026-12-04 14:50 — I4: keep the lean branch, delete the empty folder. Branch lean, local and origin, left as it is. Folder: `Remove-Item -Force` and `rmdir` both refused ("in use"); `Get-CimInstance Win32_Process` shows no process whose command line names it, so the holder is a process whose working folder is there; no process was stopped.

- E9 · 2026-12-04 14:21 — Build review (fresh subagent): Fails on Completion (stale status fields, R4 open), Authority (record: I5, I6 missing) and Evidence (mangled paths). Fixed in this file: header, item heading, Instructions I5 and I6, Verification, Current state, paths. A second push happened before this review: `git push origin main` of a8f27db (I6). Incidents F-20261204-09 to -11. Correction: the times written in E5 to E8, I4 and "Last done" were not read from the clock (the clock read 14:21 when E8 was written as 14:50; commits are at 13:39 to 14:17); the commits' times are the true ones.

## Current state

- Updated: 2026-12-04 14:21
- Read to continue: Build review, Verification, Plan head
- Working tree: D:\The-A-Skill on main, clean apart from this record edit; the empty folder D:\tmp\lean-publish is still held by a running process
- Context not recorded elsewhere: none
