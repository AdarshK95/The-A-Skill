---
name: commit-wait
description: 'Wait in the background for the Copilot review of the pushed commit; the agent is woken when it lands, times out or fails. Run only by the user (/a:commit-wait), or by /a:commit.'
argument-hint: "[pull request number]"
disable-model-invocation: true
---

Run only when the user typed /a:commit-wait or /a:commit. Never wait in a loop in the chat: no sleep, no repeated checks, no turn spent waiting. One background script does the waiting, and its exit wakes you.

Settings: read ${CLAUDE_PLUGIN_ROOT}/skills/commit/settings.md first, resolve the settings and show the table, unless /a:commit already showed it this run.

1. **What to wait for.** Host, owner and repo from `git remote get-url origin`. The pull request: the number the user gave, else `gh pr list --head <current branch> --state open --json number`; none → say so, point to /a:commit-pr, and stop. The commit: `gh pr view <number> --json headRefOid`. The logins: reviewer. The interval and timeout: review_interval and review_timeout, in seconds (30m → 1800).
2. **Already reviewed?** Run the script once with timeout 0: exit 0 means the review is already there, go straight to step 5; exit 3 or 4 means it cannot wait, report as step 5 says and stop; exit 2 means not yet, go on.
3. **One wait per pull request.** Stop an older wait for the same pull request first: `ps -ef | grep '[w]ait-review.sh'`, keep the lines whose arguments hold this host, repo and number, and `kill` each PID (Git Bash has no pkill or pgrep). Say how many were stopped.
4. **Start and end the turn.** Run `bash ${CLAUDE_PLUGIN_ROOT}/skills/commit-wait/scripts/wait-review.sh <host> <owner/repo> <number> <commit> "<logins>" <interval> <timeout>` with the Bash tool's run_in_background. Tell the user, in one line: waiting for the review of <commit, short> on pull request <number>, at most <timeout>; they can keep working, and "stop waiting" ends it. Then end the turn.
5. **On wake.** Read the script's one line and exit code.
   - Stale: the user said stop waiting, a newer wait replaced this one (killed, no line), or the pull request's head is no longer this commit (`gh pr view <number> --json headRefOid`): say so in one line and do nothing else.
   - 0, `review <id> <state>`: the review landed. Under /a:commit, go on to the triage; run alone, say it landed and suggest /a:commit-triage, then stop.
   - 2, timeout: say no review by <logins> arrived for <commit> in <timeout>; the likely causes (the review was not requested or not accepted, the reviewer login differs on this host: list `gh api --hostname <host> --paginate repos/<owner>/<repo>/pulls/<number>/reviews --jq '.[].user.login'`), and what to do (/a:commit-wait again, or check the request). Stop.
   - 3, gh failed: show gh's message and what it means (logged out, network, permission). Stop.
   - Anything else (4, a crash, no line): say the wait failed, with the exit code and output. Stop.
6. **Leave nothing behind.** The script ends itself at its timeout and writes no file; after step 5, `ps -ef | grep '[w]ait-review.sh'` shows no wait for this pull request.
