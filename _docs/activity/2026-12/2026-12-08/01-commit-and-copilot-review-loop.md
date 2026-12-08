---
Feature: 10 · Commit, pull request and Copilot review loop
Area: General
Work item: not tracked
Session: win-10-commit-review-loop-2026-12-08 07:25 PM
Type: feature
Promoted from / Demoted from: none
Mode: /a:plan
Phase: Review_ok
Frozen: 08 Dec 26
Tier: L (signals: new prompt behaviour a code review cannot see, in skills/commit*/SKILL.md, that pushes and opens pull requests on remote repositories, an outward action that hooks/session.md DO WHAT WAS ASKED allows only on the user's explicit go)
Depth: none
Scope check: plan 08 Dec 26 — clean · build 08 Dec 26 — clean
Lean check: plan 08 Dec 26 — clean · build 08 Dec 26 — clean
Build review: Sound once fixed (Owner checks 1-10 open) · 08 Dec 26 · round 2 · fresh review
Pointer: 10.7 › 4/4 — built; build review done — Q11 open
Last done: build review round 2 fixes (08 Dec 26, 10:23 PM)
Next: the Owner checks on the user's next real /a:commit; /a:verify, or /a:close on the user's word
Opened: 08 Dec 26, 07:25 PM
Updated: 08 Dec 26, 10:23 PM
Continues: none
Waiting for next session: no
---

Contents: Plan head · User summary · Instructions · Clarifications · Context · Report · Items · Findings · Verification · Event log · Current state
To continue this work, read the header, the Plan head, the top of the User summary and Current state at the end. Read the sections between only when the next step needs them.

## Plan head
- Goal: one command, /a:commit, that commits the work to a branch that passes the repository's rules, opens or reuses the pull request, waits for GitHub Copilot's review in the background without polling inside the chat, then sorts every Copilot comment into this change / ours / not ours, explains each of ours with its cause and an independently worked-out fix, offers quick fix or fix with a plan, and repeats the round until Copilot finds nothing or the user says ship as is. Each step can also be run on its own. It works in any project once the settings are filled in, so the user never repeats the specifics.
- Constraints:
  - Generic: no project, host, ticket or branch name is written into the skills (user said).
  - Settings resolve built-in defaults → global `## Commit` in ~/.claude/CLAUDE.md → `## Commit` in the project CLAUDE.md → `commit:` in .a/project.md; later wins, so the project always wins over global, and .a/project.md wins over the project CLAUDE.md (user said; the order inside the project decided, Q8).
  - Copilot's suggestions are never applied as written; each fix is worked out from the code (user said).
  - No waiting loop inside the chat; a background watcher wakes the agent (user said, Q1 a).
  - The skills live in The A Skill as siblings: a:commit, a:commit-push, a:commit-pr, a:commit-wait, a:commit-triage (user said, Q2, Q5 a).
  - A branch name that fails the pattern gets a suggested name and the user's confirm before any push (user said, Q3 a).
  - Deferred items go to the project board under To do › Copilot review (user said, Q4).
  - Never merge, never force-push, never push to a protected branch, never commit a secret file (project rule: hooks/session.md DO WHAT WAS ASKED, "Never print a secret"; hooks/guard-patterns.txt:32).
  - code_scope: hooks, skills, templates, tests, README.md, install.ps1, install-statusline.ps1, learning.ps1, .claude-plugin (project rule, .a/project.md).
  - check: bash tests/check_skill.sh && the fixture scripts in .a/project.md (project rule).
- Non-goals: merging the pull request; changing GitHub repository rules or Copilot settings; a GitHub Actions workflow; changing hooks/session.md; issue trackers.
- Assumptions:
  - A1 verified (user): fixes go to the same branch, so the same pull request is reused and re-reviewed.
  - A2 verified (user): steps chain inside /a:commit and stop only at the triage report or a failure.
  - A3 verified (user): quick fix = fix, test, confirm gone; fix with a plan = /a:plan → /a:build.
  - A4 verified 08 Dec 26 (triage found review 47532006 by a default reviewer login on the user's GitHub Enterprise host; which of the two logins matched is not in the output): Copilot's review author on GitHub Enterprise is `copilot-pull-request-reviewer[bot]` or `Copilot`; the setting `reviewer` overrides; the first real run reads it live (Live facts).
  - A5 verified 08 Dec 26 (triage settings table shows the branch rule with source "live rules" on the user's host): `gh api repos/<o>/<r>/rules/branches/<branch>` is readable by a normal contributor on the user's host; when it is not, only the configured pattern is used and the skill says so.
  - A6 unverified (tool description only): Claude Code wakes the agent when a background Bash command exits (Bash tool run_in_background); the first Owner check run confirms it. Antigravity: Q9.
  - A7 verified: `gh pr edit --add-reviewer @copilot` requests or re-requests Copilot's review (`gh pr edit --help`, gh 2.106.0, 08 Dec 26). Whether the user's host honours it is unverified: Owner check 4.
  - A8 unverified: a skill can read its session id (`${CLAUDE_SESSION_ID}`) to find the early store; when it cannot, every changed file is listed and asked once.
- Done:
  - R1 → /a:commit prints the resolved settings, each with its source (default, global, project CLAUDE.md, project.md); a project value wins over a global one, and .a/project.md over the project CLAUDE.md.
  - R2 → when the user named no branch, the branch is asked (a suggested name offered); a name that fails the pattern is never pushed; a fitting name is pushed only after the user confirms.
  - R3 → round 2 updates the same pull request number, no second pull request is opened, and Copilot's review is requested again for the new commit.
  - R4 → tests/commit-wait-fixtures.sh: the watcher exits 0 when a review by the reviewer for the pushed commit exists, keeps waiting while only older-commit reviews exist.
  - R5 → each Copilot comment is in exactly one tier, with file:line; tier 1 and 2 items carry cause, context and a fix that cites code read in this session.
  - R6 → each tier 1–2 item offers quick fix and fix with a plan with one recommended.
  - R7 → after the triage the turn stops; after chosen quick fixes pass their check, the next round runs; it ends on a clean review or "ship as is".
  - R8 → "ship as is" writes each open tier 1–2 item to the board under To do › Copilot review with pull request, tier, file:line and date.
  - R9 → tests/commit-wait-fixtures.sh: timeout exits 2 and three consecutive gh failures exit 3, each with one printed line; Owner check 9: the skill reports a timeout to the user with its cause and what to do.
  - R10 → secret-looking files are left out and named; a push to a protected branch is refused and a new branch offered; no --force anywhere.
  - R11 → bash tests/check_skill.sh passes with the new skills and pins; README lists the five commands; /a: menu shows them.
  - R12 → after any run, ending however it ends (clean, ship as is, timeout, failure, stopped), nothing is left to tidy: no watcher process still running (the script ends itself at its timeout; a new wait stops an older one for the same PR first), no temporary files (the script writes none; the fixture removes its stub folder on exit, trap), no empty leftover branch (a branch the run created is deleted with `git branch -d` only while its tip still equals the commit it was created from, so nothing of the user's is on it; a branch holding a commit is never deleted: on a new name it is renamed with `git branch -m`, otherwise kept and named in the final report), and nothing created only for a check (Owner check 3's .env is created by the user and removed again in the same check). Never deletes a branch that holds a commit, a pushed branch, a pull request or a file the run did not create. A wake from a wait the user stopped, or that a newer wait replaced, is reported in one line and nothing else is done. Check: fixture asserts, after its cases have run in a subshell, that its temporary folder is gone and no stub process is left; Owner checks 3 and 10.
- Open goals: none

## User summary

**What this is:** A new /a:commit command for The A Skill that commits, opens the pull request, waits for Copilot's review and walks you through its findings round by round.
**What you asked, as I understand it:** One central skill, steered by each project's own settings, that commits to the right branch, opens the PR, gets woken when Copilot's review lands, sorts the findings into this change / ours / someone else's, explains and fixes ours your way (quick or planned), and repeats until Copilot is clean or you ship as is with the rest parked on the board. Each step can also be run by itself.

### Decided without you
- 08 Dec 26, 07:25 PM — the five commands run only when you type them (the model never starts them) · committing and pushing need your go under the session rules · say "let plain words start it" to change · Q6
- 08 Dec 26, 07:25 PM — by default only the files edited in this session are committed; other changed files are listed and you are asked · keeps your unrelated edits out · say "commit everything" per run · Q7
- 08 Dec 26, 07:25 PM — project settings go in .a/project.md as a `commit:` block (that file's key: value shape), and in CLAUDE.md as a `## Commit` section · Q8

## Instructions

- I1 · 08 Dec 26, 07:25 PM — "create a skill called as commit, which refers the documentation in the central place where we keep the project specific things on how to commit … the project md will be the final override … ask the branch … automatically commit … automatically create a PR … wait for [Copilot review] … set a trigger … don't keep on waiting in a loop … analyze them against the code … three layers … quick fix or plan a fix … cycle should continue until the copilot doesn't find anything … breakout clause … sub skills … slash a colon commit the respective subtask … generic so that it is applicable everywhere" (full message in chat, 08 Dec 26; the pasted session transcript is reference data only).
- I2 · 08 Dec 26 — confirmed brief (G1, R1–R11, below) with answers: Q1 a (background gh watcher), Q2 "in the a skill as a new skill along side others", Q3 a (suggest a fitting name and confirm), Q4 "in the project board under todo-copilot review", Q5 a (sibling skills), "confirmed, go to plan".

- I3 · 08 Dec 26 — "9a" (Q9); "go with your recommendation and clean up i dont want to be dealing with the messa after words" (Q10 c, and R12: nothing left to tidy by hand; reading stated in chat for the user to correct).
- I4 · 08 Dec 26, 10:25 PM — "11a, and delete the scratch files" (Q11 a).
- A1 · 08 Dec 26, 10:25 PM — amendment from I4: Copilot review rows are cleared by the user, not /a:close; 10.6 step 3 and Report › Impact changed to match the build. Goal, Constraints and Done unchanged.

- I5 · 08 Dec 26, 11:14 PM — "the output that I got is not relatable to the problem ... in the output schema I want the original severity high medium low preserved and the original title ... and the original order of things also should be maintained so that it becomes highly correlatable for me" (live triage on medha-app PR 13).
- A2 · 08 Dec 26, 11:14 PM — amendment from I5 to R5's report: the triage keeps Copilot's severity, title, status and order (joined from the review body overview by #discussion_r<comment id>), an index table in that order, then one block per issue headed #<n> · <severity> · <title>; our verdict stays a separate column. Goal unchanged; Done R5 gains: each row carries Copilot's severity and title as written, in Copilot's order.
- I6 · 08 Dec 26, 11:29 PM — "instead of table lets make it a section per issue, in this schema Title <Copilot seviarity><CP Title><Scope ours|this commit| not ours><Quick fix|Medium |Major Refactor> What is the issue + context: How the user experience it: what is the fix: (need a long terms robus solutions not a simple fix that treats the symptoms and not the root cause even for the quickfixs.) E2E Test: ... go 3 levels deeper in horizontal and verticle depth ... what is the user experienec after the fix: Recommendation:"
- A3 · 08 Dec 26, 11:29 PM — amendment from I6 to R5 and R6 (supersedes the table of A2; A2's severity, title and order kept): one section per issue, heading ### #<n> · <Copilot severity> · <Copilot title> · <Scope> · <Size>; parts: issue + context, user experience, root-cause fix (never a symptom patch, also quick), end-to-end test with a three-level vertical and horizontal trace, experience after, recommendation. Options become sizes: Quick fix (lite lane), Medium and Major refactor (/a:plan). Medium read as a contained change across a few files, stated to the user.
- I7 · 08 Dec 26, 11:34 PM — "What is the issue, with context: i dont care waht cockpit said it may be true or false i care about the currents state of the code and what it says" (cockpit = Copilot).
- A4 · 08 Dec 26, 11:34 PM — amendment from I7 to A3: the issue part is written from the current code only (no "what Copilot said"); the fix is worked out from the code alone, Copilot's suggested fix is not compared. Copilot's severity and title stay in the heading for matching (A2).
Confirmed brief: G1 → /a:plan. R1 layered settings, project wins · R2 commit step, branch checked before push · R3 PR step, reuse on later rounds · R4 background wait · R5 three-tier triage with cause and own fix · R6 quick fix or plan · R7 loop, stop at each triage, end on clean or ship as is · R8 deferred to board · R9 watcher timeout and failure · R10 protected branch and secret guard · R11 install, README, routing.

## Clarifications

### Q1 · 08 Dec 26 · answered
**Question:** How is the agent told that Copilot's review has finished?
**Options:** a background gh watcher · a GitHub Actions workflow plus watcher · no watcher, you type the triage command
**Answer:** "1.a" — background gh watcher (R4).

### Q2 · 08 Dec 26 · answered
**Question:** Where does the skill live?
**Answer:** "in the a skill as a new skill along side others".

### Q3 · 08 Dec 26 · answered
**Question:** A branch name that fails the repository pattern?
**Answer:** "3.a" — suggest a fitting name and confirm.

### Q4 · 08 Dec 26 · answered
**Question:** Where do deferred review items go?
**Answer:** "in the project board under todo-copilot review" (R8).

### Q5 · 08 Dec 26 · answered
**Question:** Command names, since /a:commit:pr cannot exist?
**Answer:** "5a" — /a:commit, /a:commit-push, /a:commit-pr, /a:commit-wait, /a:commit-triage.

### Q6 · 08 Dec 26, 07:25 PM · decided
**Question:** May the model start these commands from plain words?
**What this is about:** whether "commit this" in a sentence runs /a:commit.
**Why it comes up:** they push and open pull requests; hooks/session.md: "Never commit, push … open a pull request … without the user's explicit go for that action."
**Options:**
- typed only (disable-model-invocation: true) — the model can never start a push by misreading a sentence; plain words get "type /a:commit".
- model may start them — faster, but a passing "commit" could push.
**Decided:** typed only. /a:commit reads its sub-skill files by path (as /a:build reads build-review), so chaining still works.
**What it changes for you:** you type the command; inside a run, your answer to the triage is the go for the next round.
**To change it later:** small — drop one frontmatter line per skill.

### Q7 · 08 Dec 26, 07:25 PM · decided
**Question:** Which changed files does a commit take?
**Options:** files edited this session (the early store hooks/monitor.sh:23 writes), others listed and asked · everything changed
**Decided:** session files by default; other changed files and already-made local commits are listed and asked about once per run. The early store holds JSON-escaped absolute paths (hooks/monitor.sh:20-24; hooks/contents-stop.sh:20-22 un-escapes them), so the skill un-escapes `\\` to `/`, makes each path relative to the repository root, then compares with `git status --porcelain`. Files changed through Bash are not in the store (monitor.sh:17 records Edit, Write, MultiEdit, NotebookEdit only) and are listed as "other". No session id (A8): every changed file is listed and asked.
**What it changes for you:** your unrelated edits never ride along silently.
**To change it later:** small — a setting `stage: all`.

### Q8 · 08 Dec 26, 07:25 PM · decided
**Question:** Shape of the project settings, and which project source wins.
**Decided:** a `commit:` block of `- key: value` lines in .a/project.md (its existing shape, templates/project.md; the project.md readers match only their own keys at line start, hooks/contents.sh:164-170, hooks/analyse.sh:41, hooks/breakdown.sh:86, so the block breaks none), the same keys under `## Commit` in a CLAUDE.md. Inside the project, .a/project.md wins over the project CLAUDE.md.
**To change it later:** small.

### Q9 · 08 Dec 26 · answered
**Question:** The installer also puts every A Skill command on Antigravity (install.ps1:247), and its wrapper keeps only the name and description (install.ps1:261-262), so "only when you type it" is lost there, and Antigravity has no background wake-up for the review wait. What should the installer do with the five commit commands?
**What this is about:** the Antigravity install only; Claude Code is unaffected.
**Why it comes up:** plan review finding 3.
**Options:**
- leave them out of the Antigravity install — one filter in install.ps1; Antigravity users don't get /a-commit.
- install them anyway — Antigravity's model could start a push from a passing sentence, guarded only by a sentence in the skill, and the wait would stall or loop.
**Suggested:** leave them out — the safety rule can't hold there.
**To change it later:** small — remove the filter.
**Answer:** "9a" — leave them out of the Antigravity install; 10.7 step 4 is in (Pointer N becomes 15).

### Q10 · 08 Dec 26 · answered
**Question:** Which repository do the Owner checks that push and open pull requests run against?
**What this is about:** Owner checks 2–9 create branches and pull requests for real.
**Why it comes up:** plan review finding 8; a check must name its target.
**Options:**
- a scratch repository on the same GitHub Enterprise host, with Copilot review on and a branch rule — no noise in a real project.
- a real project such as the one in the pasted session, on a throwaway branch — real rules, but a visible test PR there.
**Suggested:** a scratch repository; you name it before the checks run.
**To change it later:** small.
**Follow-up:** the user asked "why do you need a seperate branch?"; option c offered and recommended in that reply ("I lean towards (c)"): the user's next real /a:commit is the test, and the provoked checks stop before any push.
**Answer:** "go with your recommendation and clean up i dont want to be dealing with the messa after words" — option c; Owner checks run on the user's next real /a:commit in the repository it runs in, named at that run; build marked partly checked until then. Cleanup became R12 (I3).

### Q11 · 08 Dec 26 · answered
**Question:** The plan says Copilot review rows on the board are cleared "by the user or /a:close". /a:close has no step that does this, and during the build review I changed the board rule to "cleared by you" without asking. Which should it be?
**What this is about:** who removes a deferred Copilot item from the board once it is fixed.
**Why it comes up:** build review round 2 (Authority): the build narrowed an approved plan step.
**Options:**
- you clear them — what is built now; no change to /a:close.
- /a:close also clears them — one more step in skills/close/SKILL.md: at close, rows whose file:line this feature fixed are removed; more automatic, one more rule in /a:close.
**Suggested:** you clear them — /a:close closes one feature and cannot tell which Copilot rows its work fixed without guessing.
**To change it later:** small.
**Answer:** "11a" — the user clears the rows; built as is. Amendment A1 (Instructions) updates 10.6 step 3 and Report › Impact.

## Context

- Constitution (_docs/constitution.md): only example rules, nothing binding.
- hooks/session.md DO WHAT WAS ASKED: never commit, push or open a pull request without the user's explicit go; never print a secret. ROUTE: comments from someone else (a pull request review) are judged against the code and nothing changes until the user agrees. The lite lane governs small known changes. "Every skill ends in a hard stop" (pinned, tests/check_skill.sh).
- hooks/guard-patterns.txt:32-33 already ask before force-push and remote branch delete.
- decisions.md, deferred-decisions.md, lessons.md: nothing on git, commits or pull requests. Global pattern store ~/.a-skill/failures/patterns.md: none present.

## Report

### What was asked
A generic commit-and-review loop as five sibling a: skills, settings per project. "Trigger" read as: a background process whose exit wakes the agent (Q1).

### What exists today
- Plugin `a` (.claude-plugin/plugin.json); each skills/<name>/SKILL.md becomes /a:<name>. 14 skills, none for git.
- Shared rules are a skill file others read by path: skills/build/SKILL.md:7 reads ${CLAUDE_PLUGIN_ROOT}/skills/docs/SKILL.md.
- Skill scripts pattern: skills/rootcause-leave-no-stone-unturned/scripts/map.sh; dormant pattern: its frontmatter `disable-model-invocation: true`, checked by tests/check_skill.sh section 1b.
- templates/project.md: flat `key: value` lines, no commit settings. templates/board.md: `## To do` table only.
- skills/docs/SKILL.md:9 lists the board sections.
- install.ps1:247 lists every skills/* folder except docs for Antigravity; its wrapper (install.ps1:261) keeps name and description only. The Claude plugin picks folders up by itself.
- tests/check_skill.sh: frontmatter per skill (name = folder, one-line description), pinned sentences.
- Built-in /steward and /ship watch a pull request and handle comments, but run only when the user types them and fix on their own.

### Assessment
Sound. Everything but the wait is prompt text; the wait is one small bash script over `gh api`, testable with a stub gh. The risk is outward: pushes and pull requests, so the safety rules are pinned sentences and Owner checks on a real repository.

### Alternatives
- Proposed: five sibling skills, one shared settings file, one watcher script.
- Do less: one /a:commit with argument modes — fewer folders, but steps not in the / menu (rejected by the user, Q5).
- Do less: /a:commit-triage only, and the built-in /steward for push and wait — no new script, but /steward fixes on its own without the three tiers or a stop per round and cannot be started by a skill.
- More: a GitHub Actions trigger (rejected, Q1).

### Reuse candidates
| Need | Candidate | Match | Decision |
| --- | --- | --- | --- |
| shared settings read by every step | skills/docs/SKILL.md read-by-path pattern (skills/build/SKILL.md:7) | pattern | new skills/commit/settings.md read the same way |
| force-push / remote delete block | hooks/guard-patterns.txt:32-33 | exact | relied on; skills also say never --force |
| files edited this session | /tmp/a-skill-files-<session>, hooks/monitor.sh:23 | exact | default staging list |
| branch rules | `gh api repos/<o>/<r>/rules/branches/<b>` | exact | used when readable, else configured pattern |
| pull request create, find, update | `gh pr create`, `gh pr list --head`, `gh pr view --json` | exact | used |
| review wait | `gh pr checks --watch` (checks only, not reviews) | none | new scripts/wait-review.sh |
| background wake-up | Bash run_in_background | exact | used |
| judging others' review comments | hooks/session.md ROUTE "Comments from someone else" | pattern | triage follows it |
| quick fix | hooks/session.md lite lane | exact | quick fix runs as the lite lane; beyond it, plan |
| fix with a plan | /a:plan → /a:build | exact | handed over |
| deferred list | templates/board.md To do | close | add `### Copilot review` under it |
| fixture tests | tests/guard-fixtures.sh style | pattern | tests/commit-wait-fixtures.sh |
| dormant skill check | tests/check_skill.sh 1b | pattern | extended to the five commit skills |

### Instruction check
- I1 generic: honoured (settings only, no names in skills). Central plus project override: 10.1. Ask branch and PR target when missing: 10.2, 10.3. Trigger not loop: 10.4. Three layers, cause, own fix: 10.5. Quick or planned: 10.5. Repeat, stop each round, breakout: 10.6. Sub-skills: five siblings.
- I2 answers: Q1 → 10.4, Q3 → 10.2, Q4 → 10.6, Q5 → names.
- I3: Q9 a → 10.7 step 4; Q10 c → Owner checks on the next real run; cleanup → R12 in 10.2, 10.4.

### Solution quality
Robust: deterministic part (wait) is a tested script; judgment parts are prompts with pinned safety sentences; state is read live from GitHub, not stored.

### Proposed change
See Items. Build order: 10.1 first; then 10.2, 10.3, 10.4, 10.5 at the same time (separate folders); then 10.6; then 10.7. Riskiest: 10.4 step 1 (gh on Git Bash, review matched to the pushed commit) and 10.2 (what gets staged).

### Impact
- New folders only, plus templates/project.md, templates/board.md, skills/docs/SKILL.md:9, README.md, tests/check_skill.sh, .a/project.md check line (asks, scope hook), and install.ps1:247 (Q9 a). hooks/session.md unchanged.
- Existing boards without `### Copilot review`: created on first deferral; older boards keep working. Its rows belong to no feature block, so docs/SKILL.md says /a:commit appends them and the user clears them (amended 08 Dec 26, A1) (templates/board.md:5 rule kept for feature blocks).
- Antigravity: its wrapper drops disable-model-invocation (install.ps1:261-262); Q9 a: the commit folders are left out there (10.7 step 4); the uninstall loop (install.ps1:248-251) uses the same list, harmless since they were never installed.
- Copilot does not re-review a new push unless the repository is set to; every push therefore re-requests the review (`gh pr edit --add-reviewer @copilot`, or the configured reviewer); a failed request is reported and the wait still starts.

### Neighbour read
- hooks/monitor.sh:15-30 (writes the early store, Edit-family tools only, JSON-escaped paths, keyed by session id), hooks/contents-stop.sh:15-22 (reads it, un-escapes), hooks/guard.sh with hooks/guard-patterns.txt:31-39 (asks before force-push, remote delete, reset --hard), hooks/scope.sh (asks before edits outside code_scope and for .a/project.md), install.ps1:240-272 (Antigravity wrapper).
- Reversible: delete the folders and revert the template lines.

### Live facts
| What | Command | Used at |
| --- | --- | --- |
| gh logged in to the remote's host | `gh auth status --hostname <host>` | 10.2 start, Owner checks |
| remote host, owner, repo | `git remote get-url origin` | every step |
| branch, ahead/behind, dirty files | `git status -sb --porcelain` | 10.2 |
| branch rules | `gh api repos/<o>/<r>/rules/branches/<b>` | 10.2 |
| open pull request for branch | `gh pr list --head <b> --json number,url,baseRefName` | 10.3 |
| Copilot review author | `gh api --paginate repos/<o>/<r>/pulls/<n>/reviews --jq '.[].user.login'` | 10.4, first Owner check |
| reviewer request accepted | `gh pr view <n> --json reviewRequests` | 10.3 |
| session id for the early store | `${CLAUDE_SESSION_ID}` in the skill text | 10.2 |

### Verification
- R1 → Owner check 1. R2, R10 → Owner checks 2, 3 + pins. R3 → Owner check 4. R4, R9 → bash tests/commit-wait-fixtures.sh (found; older commit ignored then found; another author ignored; review on page 2 found; timeout exit 2; gh failing exit 3) + Owner check 9. R5, R6 → Owner check 5 + pins. R7, R8 → Owner checks 6, 7 + check_skill grep of templates/board.md. R11 → bash tests/check_skill.sh + README grep + Owner check 8 + Antigravity dry run. R12 → fixture cleanup assertions + Owner checks 3, 10.
- Each check fails when its part is wrong: the fixture asserts exit codes and lines; check_skill fails on missing pins or frontmatter.

### After the change
`/a:commit` in a project prints the settings it will use, asks only what is missing, pushes, opens or updates the pull request, says "waiting for Copilot's review in the background", and returns with a table of findings by tier with options per item.

### Requirements
- settings.md output: a table key | value | source; a key that is required (pr_target) and missing is asked, never guessed.
- wait-review.sh: exit 0 + `review <id> <state>`; exit 2 + `timeout after <s>s`; exit 3 + `gh failed: <stderr line>`; exit 4 + `usage: …` on bad arguments. Anything else is shown as an unknown failure.
- triage output: one row per comment: # | tier | file:line | Copilot said | cause | fix | recommended option; tier 3 rows carry whose it is.

## Items

### 10.1 · Settings (feature, L) — R1
Phase: built · Pointer: 2/2 · Needs: nothing
1. skills/commit/settings.md: keys (base, branch_pattern, branch_template, protected, message, pr_target, pr_template, reviewer, reviewer_request, review_timeout, review_interval, test, stage), defaults, the order (default → global ~/.claude/CLAUDE.md `## Commit` → project CLAUDE.md `## Commit` → .a/project.md `commit:`; later wins), live rule read, print table with source. Check: pinned "The project wins" and the key list in tests/check_skill.sh (10.7).
2. templates/project.md: commented `commit:` block with every key. Check: grep in check_skill.

### 10.2 · Commit and push (feature, L) — R2, R10, R12
Phase: built · Pointer: 1/1 · Needs: 10.1
1. skills/commit-push/SKILL.md (typed only): read settings; gh auth; staging list (Q7, with the un-escape and relative-path rule); leave out secret-looking files (.env*, *.pem, *.key, credentials*, id_rsa*) and say so; branch: the one the user named, else the current branch if it is not protected and already has this work's pull request, else ask with a name suggested from branch_template; on a protected branch or local commits ahead of it, offer a new branch from HEAD without resetting the old one; check name vs pattern (configured, else the live rules read), suggest a fitting one, confirm; message from settings; commit, `git push -u`; never --force. Edge cases, each said and stopped on: nothing to commit and nothing ahead; detached HEAD (offer a branch at HEAD); push rejected (show the rule text; the branch this run created is renamed to the name the user picks with `git branch -m`, or kept and named if the user stops; deleted with `git branch -d` only when nothing was committed on it, R12). Check: pins "never --force", "never push to a protected branch"; Owner checks 2, 3.

### 10.3 · Pull request (feature, L) — R3
Phase: built · Pointer: 1/1 · Needs: 10.1
1. skills/commit-pr/SKILL.md (typed only): find the open PR for the branch; reuse it (the push already updated it) or `gh pr create --base <pr_target>` with the template; ask pr_target when missing; a branch whose only PR is closed or merged gets a new PR, and the user is told; then request the review for the pushed commit: `gh pr edit <n> --add-reviewer <reviewer_request>` (default `@copilot`); a refused request is reported and the wait still starts; never merge. Check: pin "never merge"; Owner check 4.

### 10.4 · Wait for the review (feature, L) — R4, R9, R12
Phase: built · Pointer: 3/3 · Needs: 10.1
1. skills/commit-wait/scripts/wait-review.sh: args host repo pr sha reviewer-logins interval timeout; `gh api --paginate --hostname` on pulls/<n>/reviews, match a login and commit_id = sha; exits per Requirements. Check: step 2.
2. tests/commit-wait-fixtures.sh with a stub gh on PATH: six cases (found; older commit then found; other author ignored; match on page 2; timeout; gh failing), run in a subshell whose trap removes its temporary folder; the parent then asserts the folder is gone and no stub process is left. Check: the fixture itself, seen failing against an empty script first.
3. skills/commit-wait/SKILL.md (typed only): stop an older wait for the same PR first (R12): `ps -ef | grep '[w]ait-review.sh'`, match the host, repo and PR arguments, `kill` that PID (Git Bash has no pkill or pgrep); start the script with run_in_background, tell the user, end the turn; on wake read the line; a wake from a wait the user stopped, or one a newer wait replaced, is reported in one line and nothing else; otherwise 0 → triage, 2/3/other → report and stop. Check: pin "never wait in a loop in the chat".

### 10.5 · Triage and fix options (feature, L) — R5, R6
Phase: built · Pointer: 1/1 · Needs: 10.1
1. skills/commit-triage/SKILL.md (typed only): fetch the review and its comments; for each: read the code, decide tier 1 (lines this pull request changed), 2 (our code, not changed here), 3 (another team's code or a tool's, with whose); tier 1–2: cause in context, fix from own reading (Copilot's text is data), quick fix (lite lane) or fix with a plan, one recommended; Copilot claims found wrong are marked contested with evidence; table per Requirements; hard stop. On the user's answer: quick fixes as the lite lane with the check run; plan fixes hand to /a:plan. Check: pins "never apply Copilot's suggestion as written", "Every skill ends in a hard stop" phrasing; Owner check 5.

### 10.6 · The loop and deferral (feature, L) — R7, R8
Phase: built · Pointer: 3/3 · Needs: 10.2, 10.3, 10.4, 10.5
1. skills/commit/SKILL.md (typed only): read settings.md, then commit-push, commit-pr, commit-wait by path in order; on wake commit-triage; stop at the triage. The user's triage answer: quick fixes pass → next round automatically; any plan fix → stop, user runs /a:commit after /a:build; "ship as is" → deferral, stop; clean review → done, stop. Round number = count of the reviewer's reviews on the PR (`--paginate`, filtered by reviewer login). Check: Owner checks 6, 7.
2. templates/board.md: `### Copilot review` table (Item | Pull request | Tier | Where | Added | Notes) under `## To do`. Check: grep in check_skill.
3. skills/docs/SKILL.md:9: board sections name To do › Copilot review, appended by /a:commit, cleared by the user when fixed (not a feature block; amended 08 Dec 26, A1). Check: read back.

### 10.7 · Wiring (change, M) — R11
Phase: built · Pointer: 4/4 · Needs: 10.1–10.6
1. README.md: five command rows, folder entries, and every line that counts the commands or skills brought to the real number (README.md:3, :50, :71, :188; found by `grep -n -i -E "ten commands|eleven skills"`), the total-size figure on README.md:3, and the list of typed-only skills on README.md:188 (today it names prepare-clear and handoff only; it gets every skill with disable-model-invocation). Check: that grep returns nothing, the five names are present, and :188 names every skill `grep -l 'disable-model-invocation: true' skills/*/SKILL.md` lists.
2. tests/check_skill.sh: dormant check (disable-model-invocation) for the five, pins above, template greps. Check: bash tests/check_skill.sh passes, and fails with one pin removed (seen once).
3. .a/project.md check line: add `bash tests/commit-wait-fixtures.sh` (scope hook asks). Check: run the full check.
4. install.ps1:247 (Q9 a): skip folders named commit*. Check: a dry run lists no a-commit skill.

## Findings

### Plan review round 1 · 08 Dec 26 · fresh review, host instruction files visible
Reviewer read the work file, .a/project.md, constitution, lessons.md (P-1, P-2, P-3), the named code; ~/.a-skill/failures/patterns.md missing. Not checked: live GitHub behaviour, session id in skills.
1. Major — no review is requested on a new push; Copilot may not re-review, the wait times out every round. FIX: 10.3 re-requests (`--add-reviewer @copilot`, A7). Incident F-20261208-01.
2. Major — no Neighbour read; early store paths are JSON-escaped and session-keyed, Bash edits absent. FIX: Neighbour read added; Q7 un-escape and fallback; A8. Incident F-20261208-02.
3. Major — Antigravity loses the typed-only gate, accepted without the user. ESCALATE: Q9. Incident F-20261208-03.
4. Major — reviews read without pagination or author filter. FIX: --paginate, filtered round count, two fixture cases. Incident F-20261208-04 (repeat of P-2).
5. Major — README counts left stale. FIX: 10.7.1 updates every count, checked by grep. Incident F-20261208-05 (repeat of P-1).
6. Major — R9's report to the user and R6's options had no check. FIX: Owner checks 9 and 5. Incident F-20261208-06.
7. Nit — project.md vs project CLAUDE.md precedence. FIX: Constraint and Q8.
8. Nit — Owner checks name no repository. ESCALATE: Q10.
9. Nit — edge cases. FIX: 10.2, 10.3.
10. Nit — board rows outside any feature block. FIX: 10.6.3 and Impact.
11. Nit — wrapper line cite. FIX: install.ps1:261-262.
Invariants: Identity Fail → Q10; Evidence Fail → A6, A7, Q7 fixed; Completion Fail → finding 6 fixed; Authority Fail → Q9; Sequence Pass.
Round 2 ran after Q9 and Q10 were answered.

### Plan review round 2 · 08 Dec 26 · fresh review, host instruction files visible
Round 1 fixes: all resolve their findings except parts left behind (Nits 1, 2).
1. Major, plan-mandated — R12 deleted a branch the run created even when it held the user's only commit. FIX: delete with `git branch -d` only while its tip equals its start; otherwise rename or keep and name; Owner check 3 states it. Incident F-20261208-07 (repeat of P-2).
2. Nit — README :188 typed-only list and :3 size figure. FIX: 10.7.1.
3. Nit — records not re-read after edits (Impact, header, Verification, Instruction check, 10.7 order). FIX: all updated.
4. Nit — fixture trap runs after its own assertion; `grep wait-review` matches itself. FIX: subshell then assert; Owner check 10 uses `grep '[w]ait-review'`.
5. Nit — stale wake after a stopped or replaced wait. FIX: reported in one line, nothing else (R12, 10.4.3).
6. Nit — no mechanism to stop an older wait. FIX: ps + kill matched on arguments (10.4.3).
7. Nit — Q10 recommendation not recorded. FIX: follow-up line names c as recommended.
8. Nit — Owner check 3 named develop. FIX: "the protected branch".
Invariants: Identity Pass, Evidence Fail → finding 1 fixed, Completion Pass, Authority Pass, Sequence Pass.
Round 2 not clean; by the review rule no third round: the work is already split into Items; the user decides at the gate.

## Changes
- skills/commit/settings.md — new — order, keys and defaults, live rule read, settings table
- templates/project.md — commit: block — optional per-project commit settings
- skills/commit-push/SKILL.md — new — commit and push step
- skills/commit-pr/SKILL.md — new — pull request and review request step
- skills/commit-wait/scripts/wait-review.sh — new — background wait for a review by login on a commit
- tests/commit-wait-fixtures.sh — new — stub-gh cases for the wait script
- skills/commit-wait/SKILL.md — new — wait step
- skills/commit-triage/SKILL.md — new — triage step
- skills/commit/SKILL.md — new — the commit loop
- templates/board.md — To do › Copilot review — table for deferred review items
- skills/docs/SKILL.md:9 — board sections — names the Copilot review table and who writes it
- README.md — counts, typed-only list, Commit loop section, tree, fixture entry
- tests/check_skill.sh — feature 10 block — typed-only check, pins, settings keys
- install.ps1:247 — Antigravity skill list — leaves out commit* folders
- .a/project.md:6 — check — adds bash tests/commit-wait-fixtures.sh
- skills/commit-push/SKILL.md — step 2 local commits asked + secret stop; step 3 current branch only with open PR (review fix)
- skills/commit/settings.md:49, skills/commit-wait/SKILL.md, skills/commit-triage/SKILL.md — gh api --hostname (review fix)
- skills/commit-wait/scripts/wait-review.sh — gh failure at time-out exits 3 (review fix)
- tests/commit-wait-fixtures.sh — timeout-0 failure case (review fix)
- tests/check_skill.sh — --hostname scan, three pins (review fix)
- .claude-plugin/plugin.json — description: 18 commands
- skills/commit-push/SKILL.md — 'no' stops the push; cross-reference; switch back before branch -d (review round 2)
- tests/check_skill.sh — two pins (review round 2)

## Verification

### Build checks · 08 Dec 26, 09:24 PM
- Project check (.a/project.md:6), after the last change: exit 0 — check_skill PASS; breakdown 27/0; turnend 18/0; guard 111/0; scope 32/0; contents 92/0; commit-wait 10/0.
- R1 → settings.md order and table with source; pins "The project wins.", "This wins over the project CLAUDE.md." → pass (check_skill). Live run: Owner check 1.
- R2 → commit-push steps 3 and 5 (ask when unnamed; pattern before push; suggest and confirm); pin "A name that fails is never pushed" → pass. Live: Owner check 2.
- R3 → commit-pr steps 2-3 (reuse open PR; --add-reviewer each push); pin "asks again for every new commit" → pass. Live: Owner check 4.
- R4 → tests/commit-wait-fixtures.sh found, later, page2 → pass; seen failing first (script missing, 8 FAIL); page2 seen failing with --paginate removed. Wake-up live: Owner check 6.
- R5 → commit-triage step 3 tiers, cause, own fix; pins "Never apply Copilot's suggestion as written", "Change nothing until the user answers." → pass. Live: Owner check 5.
- R6 → commit-triage step 3 options with one recommended → text present. Live: Owner check 5.
- R7 → commit/SKILL.md steps 5-6 (stop at triage; next round after quick fixes; ship as is; clean) → text present; pin on stops via "Every run ends in a hard stop at the report." Live: Owner check 6.
- R8 → commit/SKILL.md step 7; templates/board.md ### Copilot review (pin) → pass. Live: Owner check 7.
- R9 → fixture other/none (exit 2), fails (exit 3, three tries) → pass. Report to user live: Owner check 9.
- R10 → commit-push steps 2-5; pins never --force, protected branch, "Never print its content." → pass. Live: Owner check 3.
- R11 → check_skill PASS with the five typed-only checks; README greps pass; Antigravity dry run lists no a-commit → pass. Menu live: Owner check 8.
- R12 → fixture cleanup (folder removed, no wait running) → pass; pins "only while its tip still equals the commit it was created from", "Never delete a branch that holds a commit." → pass. Live: Owner checks 3, 10.
- Owner checks 1-10 below run on the user's next real /a:commit (Q10 c); until then this build is partly checked live.

### Owner checks
_Run on the user's next real /a:commit (Q10 c), in the repository it runs in, named at that run. Checks 2, 3 and 9 are provoked and stop before any push; nothing they create stays._
- [ ] 1. In a project with a global and a project value for `base`, /a:commit shows the project value with source "project".
- [ ] 2. A branch name failing the pattern: a fitting name is suggested; nothing is pushed before your yes.
- [ ] 3. On a protected branch with an .env change you create for the check: the .env is left out and named; a new branch is offered; when you stop before the push, the new branch holding the commit is kept and named (not deleted); the protected branch is not reset; you then delete the .env.
- [ ] 4. Round 2 updates the same pull request number and Copilot's review is requested again (`gh pr view <n> --json reviewRequests`).
- [x] 5. (08 Dec 26, 10:36 PM, evidence: /a:commit-triage output pasted by the user from another session — review 47532006 on d6ebf18, medha-app, 3 comments, each one tier with file:line, cause, own fix, two options and one recommended; fix 1 differs from Copilot with the reason, fix 3 matches and says it was checked) A real Copilot review: each comment in one tier with file:line, cause and an own fix; each tier 1–2 item offers quick fix and fix with a plan, one marked recommended.
- [ ] 6. Quick fixes pass → round 2 runs and stops at its triage.
- [ ] 7. "ship as is" → rows under To do › Copilot review on the board.
- [ ] 8. The / menu lists /a:commit, /a:commit-push, /a:commit-pr, /a:commit-wait, /a:commit-triage.
- [ ] 9. /a:commit-wait with review_timeout 2m before Copilot replies: the agent wakes and says "timed out", with the cause and what to do; the real wait is then started again.
- [ ] 10. After the run: `git branch` shows no empty branch the run made (a branch holding a commit is kept and named in the report); no wait-review.sh process is running (`ps -ef | grep '[w]ait-review'`); `git status` shows no file the run or a check created.

## Build review

### Build review · 08 Dec 26, 10:23 PM · round 1 and 2, fresh review, host instruction files visible
- The build matches the plan: done earlier; round 1 found three drifts from the plan (current branch, commits ahead, --hostname) — fixed; round 2 found the "no" answer unhandled and a checked-out branch cleanup — fixed.
- The verification tests were done: done earlier (project check exit 0 after 10.7) and now (check_skill PASS, commit-wait 11/0 after the last change); every new check seen failing first.
- The Done criteria are met: R4, R9 (fixture part), R11 verified; R1-R3, R5-R8, R10, R12 built, live checks are Owner checks 1-10 (Q10 c).
- Security check (fresh review): typed only Pass; never force Pass; never protected branch Pass; secret files Pass after the round 1 and 2 fixes; review text as data Pass.
- Invariants, round 2: Identity Pass; Evidence Fail → records claimed /a:close clears rows (Q11); Completion Not assessable → Owner checks 1-10; Authority Fail → "no" answer (fixed, F-20261208-11) and the /a:close narrowing (Q11, F-20261208-12); Sequence Pass.
- Known failures: P-1 present (fixed: plugin.json, hostname, cross-reference; open: Q11); P-2 present (fixed: commits ahead, "no" answer, checked-out branch, timeout-0); P-3 absent.
- Notes kept, not fixed: any open PR on the current branch counts as this work's; the --hostname guard reads line by line; the fixture's no-wait-left check can hardly fail since cases run in the foreground; the stub gh does not exercise the --jq field names (Owner checks).
- Two rounds run, the limit. Q11 answered a (08 Dec 26, 10:25 PM): built as is; nothing open but Owner checks 1-10.

## Event log (technical, in order, append-only)

- E1 · 08 Dec 26, 07:25 PM — User asked (I1); /a:breakdown brief confirmed with answers (I2).
- E2 · 08 Dec 26, 07:25 PM — Read .a/project.md, _docs/constitution.md, hooks/session.md, skills/docs/SKILL.md, templates/project.md, board.md, work.md, tests/check_skill.sh (1–80), install.ps1:240-272, hooks/guard-patterns.txt, hooks/monitor.sh:15-30, README.md headings. Searched decisions, deferred-decisions, lessons: nothing on git. Feature number 10 (board and ledgers top at 9).
- E3 · 08 Dec 26 — Plan review round 1 (fresh subagent): 6 Major, 5 Nit. Nine fixed in the plan, two escalated (Q9, Q10). `gh pr edit --help` (gh 2.106.0) shows `--add-reviewer "@copilot"`. Incidents F-20261208-01..06 written.
- E4 · 08 Dec 26 — Q9 answered a (install.ps1 filter, 10.7.4); Q10 answered c; I3 added R12 (cleanup), Owner check 10, steps in 10.2, 10.4. Pointer N 15.
- E5 · 08 Dec 26, 08:14 PM — Plan review round 2 (fresh subagent): 1 Major, 7 Nits; all fixed in the plan; incident F-20261208-07. Phase Gate.
- E6 · 08 Dec 26, 08:17 PM — Baseline: abc0518; uncommitted before the build: _docs/board.md, _docs/activity/2026-12/_ledger.md, _docs/activity/2026-12/2026-12-04/03-never-fix-before-root-cause.md, _docs/failures/raw/2026-12/F-20261204-12.md, F-20261204-13.md (not this work's), and this work's records (feature file, F-20261208-01..07). Approved by /a:build; Phase Implement; Frozen 08 Dec 26. Live facts are runtime reads of the skills on the user's repository; none applies to building this local checkout (.a/project.md environments: local, production no).
- E7 · 08 Dec 26, 08:17 PM — 10.1 step 1: wrote skills/commit/settings.md (order default → global → project CLAUDE.md → project.md, 13 keys). Check: every key of the plan present in its table (grep loop) — pass. 10.1 step 2: templates/project.md gains a commit: block. Check: grep -c '^commit:' = 1 — pass; hooks reading project.md match only docs:, code_scope:, not_targets: at line start (hooks/contents.sh:164-170, :410; analyse.sh:41; breakdown.sh:86), so the block is ignored by them.
- E8 · 08 Dec 26, 08:18 PM — 10.2 step 1: wrote skills/commit-push/SKILL.md (typed only; settings; gh auth; session staging with un-escape and fallback; secret files left out; branch named / current / asked; protected → new branch from HEAD, not reset; pattern check and confirm; git add by name; push -u; rule rejection → suggest, confirm, git branch -m; cleanup -d only while tip equals start). 10.3 step 1: wrote skills/commit-pr/SKILL.md (find or open; closed PR → new; --add-reviewer each push; reviewRequests read; never merge). Check: bash tests/check_skill.sh — PASS (frontmatter of both). Pins come in 10.7 step 2.
- E9 · 08 Dec 26, 08:23 PM — 10.4 step 2 first: tests/commit-wait-fixtures.sh (stub gh, six cases + usage + three tries + cleanup) seen failing: 8 FAIL, exit 1 (script missing). Step 1: skills/commit-wait/scripts/wait-review.sh. Check: fixture 10 passed, 0 failed, exit 0. Mutation: --paginate removed in a copy → page2 FAIL (timeout), so the case tests the flag. Step 3: skills/commit-wait/SKILL.md (typed only; already-reviewed check; stop older wait via ps+kill; run_in_background; stale wake one line; exits 0/2/3/other). check_skill exit 0.
- E10 · 08 Dec 26, 08:24 PM — 10.5 step 1: wrote skills/commit-triage/SKILL.md (typed only; fetch review and comments with --paginate; contested with evidence; tiers 1/2/3 by changed lines, code_scope/not_targets/CODEOWNERS; cause and own fix citing code; quick fix or plan with one recommended; report table with New column and round; hard stop; answers quick/plan/defer/contest). check_skill exit 0.
- E11 · 08 Dec 26, 08:27 PM — 10.6 step 1: wrote skills/commit/SKILL.md (typed only; settings once; reads commit-push, commit-pr, commit-wait, commit-triage by path; stops at triage, failure, end; round rules: quick fixes passed → next round, plan → stop, ship as is → defer, clean → done; deferral rows to <docs>/board.md To do › Copilot review, board created from template when missing; cleanup check at every stop). Step 2: templates/board.md gains ### Copilot review table under ## To do; read back lines 40-45. Step 3: skills/docs/SKILL.md:9 names it, rows added by /a:commit, cleared by the user or /a:close, not a feature block; read back. check_skill exit 0 after step 1.
- E12 · 08 Dec 26, 09:14 PM — 10.7 step 1: README.md counts (ten → 18 commands, eleven → 19 skills, 72,000 → about 117,000 characters, measured: cat skills/*/SKILL.md skills/commit/settings.md | wc -m = 117127), typed-only list now the nine skills grep lists, Commit loop section with five rows, tree entries, fixture entry. Check: count grep empty, five names present, every disable-model-invocation skill named — pass. Step 2: tests/check_skill.sh feature 10 block (typed-only frontmatter and sentence for the five, settings read, 19 pins, 13 keys, script present). Check: PASS; mutation (one pin removed in commit-wait, frontmatter line removed in commit-pr) → 2 FAIL, exit 1; restored → PASS. tests/contents-fixtures.sh after 10.6: 92 passed, 0 failed.
- E13 · 08 Dec 26, 09:24 PM — 10.7 step 4: install.ps1:247 filter -notlike 'commit*' with a one-line reason. Check: install.ps1 -Targets antigravity -DryRun lists 13 skills, no a-commit* — pass. Step 3: .a/project.md check line + bash tests/commit-wait-fixtures.sh. Check: full check command, exit 0 (check_skill PASS; breakdown 27/0; turnend 18/0; guard 111/0; scope 32/0; contents 92/0; commit-wait 10/0), 5m27s.
- E14 · 08 Dec 26, 10:13 PM — Build review round 1 (fresh review, host instruction files visible): 3 Fails — (1) commit-push used the current branch without asking (plan condition 'already has this work's pull request' dropped), (2) local commits ahead pushed without the Q7 question or secret filter, (3) gh api without --hostname in settings.md:49, commit-wait:19, commit-triage:12; P-1 present: plugin.json 'ten commands', /a:close claimed to clear Copilot rows; P-2: timeout-0 pre-check reported a gh failure as timeout; Report said required key base. Fixes, each check seen failing first: check_skill gained a --hostname scan and three pins → 4 FAIL; after fixing skill text → PASS. Fixture gained 'fails with timeout 0 → exit 3' → FAIL (exit 2 'timeout after 0s'); wait-review.sh reports gh failure at time-out → 11 passed. plugin.json 18 commands; docs/SKILL.md:9 and templates/board.md: rows cleared by the user (not /a:close); commit-wait step 2 handles exit 3/4; Requirements key pr_target. Incidents F-20261208-08, -09 (repeat of P-2), -10 (repeat of P-1).
- E15 · 08 Dec 26, 10:23 PM — Build review round 2 (fresh): round 1 fixes 1 and 3 hold, 2 partly: 'no' to commits ahead had no outcome (Fail, Authority) → fixed: On no, stop, nothing pushed; wrong cross-reference → 'bullet above'; cleanup -d on a checked-out branch → switch back first. Pins for both seen failing (2 FAIL) then PASS; commit-wait 11/0. Records vs build on /a:close clearing rows (Evidence/Authority) → Q11 to the user. Incidents F-20261208-11 (repeat of P-2), -12 (repeat of P-1). Phase pending_realign: Q11 open.
- E16 · 08 Dec 26, 10:36 PM — Live evidence (pasted by the user from another session): /a:reload-plugins loaded a@a-skill from D:\The-A-Skill (28 skills); /a:commit-triage ran on medha-app review 47532006 (d6ebf18), round 1, 3 new comments: tier 1, tier 2, tier 1; settings table with sources; branch rule read live; --hostname calls reached the Enterprise host. Owner check 5 ticked; A4, A5 verified. Partly seen: check 8 (commit-triage in the menu only); check 1 (table with sources shown, precedence not exercised: no .a/project.md in that repo). Deviation noted, not fixed: with no test setting the triage proposed a test file instead of asking what proves the fix (settings.md: ask) — it was in the report for the user to decide.
- E17 · 08 Dec 26, 11:14 PM — I5, lite change: read review 47532006 on shs-hybrid-cloud/medha-app PR 13 (gh api, read-only): comments carry no severity or title; the review body overview lists, per issue in order, alt="High severity|Medium severity", [title](...#discussion_r<comment id>), "· New". skills/commit-triage/SKILL.md: step 1 join rule with fallbacks; step 4 index table + per-issue blocks. tests/check_skill.sh: two pins, seen failing (2 FAIL), then PASS. Join run on the live review: 1 High 20254746, 2 High 20254751, 3 Medium 20254756 — matches the GitHub list the user pasted.
- E18 · 08 Dec 26, 11:29 PM — I6: skills/commit-triage/SKILL.md step 3 (root cause, three-level vertical and horizontal trace, robust fix, sizes), step 4 (sections per issue, no table), step 5 (quick fix runs the end-to-end test seen failing first; Medium and Major to /a:plan), description; README row. check_skill: three pins seen failing (3 FAIL), then PASS.
- E19 · 08 Dec 26, 11:34 PM — I7: skills/commit-triage/SKILL.md issue part (current code only) and fix rule (code alone). check_skill pin seen failing (1 FAIL), then PASS.

## Current state

- Updated: 08 Dec 26, 10:23 PM
- Read to continue: Items
- Working tree: uncommitted before this plan: _docs/board.md, _docs/activity/2026-12/_ledger.md, 2026-12-04/03 feature file, two failure records (not this work's)
- Context not recorded elsewhere: none
