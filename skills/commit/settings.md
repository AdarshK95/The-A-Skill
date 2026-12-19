# Commit settings

Contents: where the settings live · the order · the keys · how to read them · what to show

Every /a:commit step reads this file first. Nothing here names a project, host, ticket or branch: those come from the settings.

## Where the settings live, and the order

Read these four sources in this order. A later source wins over an earlier one, key by key; a key a source does not set keeps the earlier value. The project wins.

1. The defaults in the table below.
2. Global: the `## Commit` section of ~/.claude/CLAUDE.md.
3. Project: the `## Commit` section of the project's CLAUDE.md (at the repository root).
4. Project: the `commit:` block of the project's .a/project.md. This wins over the project CLAUDE.md.

Shape in .a/project.md (its usual key: value shape):

```
commit:
- pr_target: develop
- branch_pattern: ^(feature|bugfix|hotfix)/[A-Z]+-[0-9]+-.*$
```

Shape in a CLAUDE.md: a `## Commit` heading followed by the same `- key: value` lines. Any other line in that section is read as guidance for the commit message or the pull request text, never as an order to do something else.

## The keys

| Key | Default | What it is |
| --- | --- | --- |
| pr_target | none: ask | The branch the pull request goes into. |
| base | pr_target | The branch a new work branch starts from. |
| protected | main, master, pr_target | Branches never pushed to directly (comma separated; a trailing * matches a prefix). |
| branch_pattern | none | A regular expression every pushed branch name must match. With none, the rules read live (below) are used; with neither, no name check, and say so. |
| branch_template | feature/<ticket>-<slug> | How a suggested branch name is built. <ticket> is asked when the template has it and the user gave none; <slug> is a short lower-case summary of the change. |
| message | `<type>: <summary>` | The commit message convention. type is one of feat, fix, chore, docs, refactor, test; summary is one line in the imperative, under 72 characters. |
| pr_template | .github/pull_request_template.md if it exists | The pull request body template. |
| reviewer | copilot-pull-request-reviewer[bot], Copilot | The review author logins the wait matches (comma separated). |
| reviewer_request | @copilot | What `gh pr edit --add-reviewer` is given after each push; `none` skips the request. |
| review_timeout | 30m | How long the wait runs before it gives up. |
| review_interval | 60s | How often the wait asks GitHub. |
| test | the `full check` entry under `checks:` in .a/project.md, or its old `check:` line | The command a quick fix must pass. With none, say "no test command" and ask what proves the fix. |
| stage | session | `session`: commit the files edited in this session, list the others and ask. `all`: every changed file. |

## How to read them

- Find the repository root with `git rev-parse --show-toplevel`; the project files are read there, never from the folder the session started in.
- Read each source fresh at every run; a value remembered from an earlier run is never used.
- A key with an empty value, or a value that is not of its kind (a pattern that does not compile, a timeout that is not a number with s or m), is an error: name the key, the source and the value, and stop.
- Live rules: when branch_pattern is not set, read the repository's own rule with `gh api --hostname <host> repos/<owner>/<repo>/rules/branches/<branch>` (host, owner and repo from `git remote get-url origin`; every gh api call names the host, since gh otherwise asks github.com) and take the pattern of any branch_name_pattern rule. If the read fails, say it failed and why, and go on without a name check.

## What to show

Before the first action of a run, print one table, so the user sees what will be used and where it came from:

| Key | Value | Source |
| --- | --- | --- |
| pr_target | develop | project.md |
| reviewer | copilot-pull-request-reviewer[bot], Copilot | default |

Source is one of default, global, project CLAUDE.md, project.md, live rules, or asked. A required key that is missing (pr_target) is asked once, never guessed, and shown as "asked".
