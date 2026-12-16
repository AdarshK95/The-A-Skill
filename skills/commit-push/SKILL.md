---
name: commit-push
description: 'Commit the work and push it to a branch that passes the repository rules, from the project commit settings. Run only by the user (/a:commit-push), or by /a:commit.'
argument-hint: "[branch] [message]"
disable-model-invocation: true
---

Run only when the user typed /a:commit-push or /a:commit; a passing mention of committing in a sentence is not a go. Typing the command is the user's go to commit and push this round, nothing more: never merge, never push to a protected branch, never use --force or --force-with-lease, never rewrite history (no reset, rebase or amend of pushed commits).

Settings: read ${CLAUDE_PLUGIN_ROOT}/skills/commit/settings.md first, resolve the settings and show the table, unless /a:commit already showed it this run.

1. **Where.** Repository root: `git rev-parse --show-toplevel`. Remote: `git remote get-url origin`; take host, owner and repo from it. `gh auth status --hostname <host>`: not logged in → say so with the command to log in, and stop. Current state: `git status -sb --porcelain` and `git log --oneline @{upstream}..HEAD` when an upstream exists.
2. **What to commit.**
   - stage: session (the default): the files edited in this session are listed in `/tmp/a-skill-files-${CLAUDE_SESSION_ID}` (written by the A Skill's monitor hook; Edit, Write and NotebookEdit only, not edits made through a shell). Its paths are JSON-escaped: turn `\\` into `/`, make each path relative to the repository root, and keep those that `git status --porcelain` shows as changed. Every other changed file is listed as "other" and the user is asked once whether to add them, all or by name. If the session id is empty or the file is missing, list every changed file and ask once.
   - stage: all: every changed file.
   - Leave out, always, any file whose name looks like a secret: `.env`, `.env.*` (but not `.env.example` or `.env.sample`), `*.pem`, `*.key`, `*.p12`, `*.pfx`, `id_rsa*`, `id_ed25519*`, `credentials*`, `secrets.*`. Name each one left out and why. Never print its content.
   - Local commits already ahead of the remote (against the upstream, or the remote pr_target when there is none): list each with its hash, subject and files (`git log --name-only <remote>..HEAD`), and ask once whether they go with this push. On "no", stop: nothing is pushed, because a push always carries the commits under it; say so, and that moving this work onto a branch from the remote head is the user's call. A file among them that looks like a secret stops the run (the names in the bullet above): name the commit and the file, never push it, and tell the user how it can be taken out; taking it out is theirs to do, never rewrite history here.
   - Nothing to commit and nothing ahead: say "nothing to commit or push" and stop.
3. **Which branch.**
   - The branch the user named (in the command or in this chat): use it.
   - Else the current branch, when it is not protected, is not the pr_target, and already has an open pull request (an earlier round of this work): use it, and say so.
   - Else ask, with a name built from branch_template (ask the ticket when the template has one and the user gave none). Detached HEAD: the same; the branch is created at HEAD.
   - Protected branch or pr_target: never push to it. The new branch is created from HEAD with `git branch <name>` and checked out, so the user's local commits move with it; the protected branch itself is left as it is (not reset), and the reply says it is still ahead of its remote.
   - Check the name against branch_pattern (or the live rules). A name that fails is never pushed: suggest one that fits, built from branch_template, and push only after the user confirms it.
4. **Commit.** Stage only the files chosen in step 2, by name (`git add -- <files>`; never `git add -A` or `git add .`). Write the message in the message convention from the actual diff (`git diff --cached --stat` and the diff), one line, plus a short body when the change needs it. Commit. A commit hook that fails: show its output, keep the files staged, and stop; never skip hooks.
5. **Push.** `git push -u origin <branch>`.
   - Rejected by a rule: show the rule text; suggest a name that fits, built from branch_template, and ask the user to confirm or give another; rename the branch this run created with `git branch -m <old> <new>` and push again. Never delete a branch that holds a commit.
   - Rejected because the remote moved: say so and stop; never force.
   - Any other failure: show it and stop.
6. **Leave nothing behind.** A branch this run created and then left unused: first switch back to the branch the run started on (`git switch <branch>`; git will not delete the branch that is checked out), then delete it with `git branch -d <name>` only while its tip still equals the commit it was created from; a branch holding a commit is kept and named in the reply. Nothing else is deleted.
7. **Reply.** The branch, the commit (hash and subject), the files committed, the files left out and why, the remote head (`git ls-remote --heads origin <branch>`), and anything left for the user (a protected branch still ahead of its remote). Then stop, unless /a:commit called this step.
