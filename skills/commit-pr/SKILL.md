---
name: commit-pr
description: 'Open the pull request for the pushed branch, or reuse the open one, and ask Copilot to review the new commit. Run only by the user (/a:commit-pr), or by /a:commit.'
argument-hint: "[target branch]"
disable-model-invocation: true
---

Run only when the user typed /a:commit-pr or /a:commit. Typing it is the user's go to open or update this pull request, nothing more: never merge it, never close it, never approve it.

Settings: read ${CLAUDE_PLUGIN_ROOT}/skills/commit/settings.md first, resolve the settings and show the table, unless /a:commit already showed it this run.

1. **Which branch.** The current branch, which must be pushed: `git ls-remote --heads origin <branch>` shows it at the local HEAD. Not pushed, or behind: say so and point to /a:commit-push; stop.
2. **Find or open.** `gh pr list --head <branch> --state open --json number,url,baseRefName`.
   - One open pull request: reuse it; the push already updated it. Its target differs from pr_target: say so, change nothing.
   - None open: target = the branch the user named, else pr_target, else ask. A pull request for this branch that is closed or merged is not reopened; say so, then open a new one: `gh pr create --base <target> --head <branch> --title <title> --body-file <file>`. Title: the commit subject, or a summary of the commits for several. Body: pr_template filled in from the diff when it exists, else what changed, why, and how it was tested. Write the body to a temporary file and remove it after the call.
3. **Ask for the review.** Unless reviewer_request is none: `gh pr edit <number> --add-reviewer <reviewer_request>`. This asks again for every new commit, because a repository may not review new pushes by itself. Then `gh pr view <number> --json reviewRequests`. A refused or missing request is said, with gh's message; the wait still starts, since the repository may review on its own.
4. **Reply.** The pull request number and link, opened or reused, the target, the head commit, and whether the review request was accepted. Then stop, unless /a:commit called this step.
