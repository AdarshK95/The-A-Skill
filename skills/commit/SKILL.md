---
name: commit
description: 'The commit loop: commit and push to a branch that passes the repository rules, open or reuse the pull request, wait in the background for the Copilot review, triage it, fix the user''s way, and repeat until the review is clean or the user ships as is. Run only by the user (/a:commit).'
argument-hint: "[branch] [target branch] [message]"
disable-model-invocation: true
---

Run only when the user typed /a:commit; a passing mention of committing in a sentence is not a go (tell them to type /a:commit). Typing it is the user's go to commit, push and open or update the pull request for this loop, nothing more: never merge, never force-push, never push to a protected branch. The steps below run one after another without stopping; the run stops at every triage report, at any failure, and when the loop ends. Each step can also be run alone: /a:commit-push, /a:commit-pr, /a:commit-wait, /a:commit-triage. After the merge, the user types /a:commit-live-test to check the change landed on dev and test it live; this loop never starts it.

1. **Settings.** Read ${CLAUDE_PLUGIN_ROOT}/skills/commit/settings.md, resolve the settings and show the table once. Take a branch, target or message the user gave with the command.
2. **Commit and push.** Read ${CLAUDE_PLUGIN_ROOT}/skills/commit-push/SKILL.md and do its steps. A stop there (a question, nothing to commit, a failure) stops the run.
3. **Pull request.** Read ${CLAUDE_PLUGIN_ROOT}/skills/commit-pr/SKILL.md and do its steps.
4. **Wait.** Read ${CLAUDE_PLUGIN_ROOT}/skills/commit-wait/SKILL.md and do its steps: the turn ends while the review is awaited, and the wake continues here.
5. **Triage.** On a review: read ${CLAUDE_PLUGIN_ROOT}/skills/commit-triage/SKILL.md and do its steps up to the report and the pattern step that follows it. Then stop for the user's answer.
6. **The user's answer decides the round.**
   - **Only quick fixes, contests or deferrals,** and every quick fix passed its test: the next round starts at step 2 on the same branch and the same pull request, with no new question. A quick fix that failed: stop and say so.
   - **Any fix with a plan:** do the quick fixes first, then stop: the plan items go to /a:plan; after /a:build the user types /a:commit again for the next round.
   - **"Ship as is"** (or "commit as is", "hold the rest for later"): every open tier 1 and tier 2 item is deferred (step 7); the pull request stays as it is, for the user to merge; say that once it is merged and the pipeline has deployed, they type /a:commit-live-test; stop.
   - **A clean review** (step 2 of the triage): say the loop is done, with the pull request link and the rounds it took, and that once it is merged and the pipeline has deployed, they type /a:commit-live-test; stop.
7. **Deferral.** Each deferred item gets one row on the project's board (<docs>/board.md, the folder .a/project.md names in docs, default _docs) under `## To do`, in the `### Copilot review` table: `| Item | Pull request | Tier | Where | Added | Notes |`, with the cause and fix in Notes. Create the `### Copilot review` heading and table when the board has none; create the board from ${CLAUDE_PLUGIN_ROOT}/templates/board.md when the project has none, and say so. Add rows only; never edit another section. Read the board back and say how many rows were added.
8. **Leave nothing behind.** At every stop: no wait running for this pull request (`ps -ef | grep '[w]ait-review.sh'`), no branch this run created and left empty, no temporary file. Say what was checked.
9. **Reply** at every stop: the round, the branch, the pull request link, what was pushed, what was fixed and tested, what was deferred and where, and what the user decides next.
