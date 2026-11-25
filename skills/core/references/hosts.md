# Hosts — what the skill needs from the agent it runs in

The method is plain files; nothing in it belongs to one agent product. A host (Claude Code, GitHub Copilot, Antigravity, Cursor, OpenCode, Codex, or another) supplies four things. Each is given below as the principle, one worked example, and the equivalents checked so far.

**On a host that is not listed, apply the equivalent.** Find the host's own mechanism in its official documentation, use it, and say which you used. Never guess a folder or file name, and never skip the step because the host is not listed: a guessed location fails silently, and the user cannot tell that the skill is not loaded. Not found in the documentation → say so and name the fallback you are using.

## Contents

- The four things a host supplies
- Is the skill active?
- Fresh reviewers: the principle, with Claude Code as the example
- Cold self-review, when no fresh reviewer exists
- Isolation probe
- XL hand-off

## The four things a host supplies

| Need | Principle | Example: Claude Code | Checked equivalents |
| --- | --- | --- | --- |
| **Always-loaded pointer** | A short text the host puts in front of every conversation, so a message with no command still runs auto mode | A `UserPromptSubmit` hook prints `~/.a/auto-pointer.md`; a `SessionStart` hook (matcher `clear`) prints `~/.a/clear-pointer.md`, which offers the next handoff task after `/clear` | Copilot: `~/.copilot/instructions/a-skill.instructions.md`. Antigravity: an always-on rule, `~/.gemini/config/plugins/a-skill/rules/a-skill.md`. The installer writes all three |
| **Project instruction file** | The file the host always reads inside a project; `/A.project.start` puts the always-on block at its top (`always_on_files` in config) | `CLAUDE.md` | `AGENTS.md` (Antigravity reads it, and so do many others: confirm in yours); `.github/copilot-instructions.md` for Copilot |
| **Commands** | One entry per `/A.*` command that sends the agent to the method file for it | Command files in `~/.claude/commands/`: `/A.plan` | Copilot: prompt files in `~/.a/commands/copilot`. A host that discovers **skills** gets one folder per command, `a-plan/SKILL.md`: Antigravity in `~/.gemini/config/skills/` (written by the installer when Antigravity is present); any other skills folder by re-running the installer with `--skills-dir <folder>` (`-SkillsDir <folder>` in PowerShell) |
| **Fresh agents** | A reviewer or builder that has not seen this conversation, with tools that can be limited | The Agent tool: one subagent per lens | Decided per host by the isolation probe below, never assumed |

Skill names allow only lower-case letters, digits and hyphens, so on a host that lists skills `/A.plan` is `a-plan` and `/A.build.review.xl` is `a-build-review-xl`. Typing the dotted name still works there: an unknown command lands in auto, which maps it.

## Is the skill active?

In a **new** conversation ask "Is the A Skill active?". The pointer makes the reply start with `A Skill <version> active` and say how the text reached the agent (a hook, an instructions file, a rule or a skill). Any other reply means the pointer is not reaching this host: check its row above, then the host's documentation. On a host that discovers skills, "What skills are available?" must list the `a-*` skills. Inside a started project the always-on block in the project instruction file still applies when the pointer does not.

## Fresh reviewers: the principle, with Claude Code as the example

A lens (`goldfish-lenses.md`) is only a fresh review if the reviewer has no access to this conversation. On Claude Code, spawn one subagent per lens with the Agent tool; on another host use its own way of starting an agent with a clean context. Give it:

- the lens prompt, verbatim, with its shared preamble;
- the path of the activity file (or its `## Report` section) and the paths of every file the report cites;
- the constitution path;
- read-only tools only (read, search, list); no edit, no shell;
- an instruction to return findings as the list format in `goldfish-lenses.md`, or `INCOMPLETE: <file>` when a file could not be read.

Give it nothing else: no summary of the conversation, no "the user wants", no instruction files. If the host offers a setting to withhold project instruction files from subagents, use it. Run the lenses of one round in parallel; rounds in sequence. While a reviewer runs, wait for it: no filler tool calls.

For a **build review** the list is different and stricter: the ask, the approved plan, the diff, the constitution, and nothing of the builder's account (`build-review.md › Who reviews`). Where no fresh reviewer exists, a new conversation is the fresh reviewer for it.

**Any host, the same two questions:** can a reviewer be started that did not see this conversation, and can its tools be limited to reading? Both yes, confirmed by the probe → fresh review. Either no → cold self-review, labelled, and said to the user once per activity. On GitHub Copilot in VS Code, a custom agent (`.github/agents/*.agent.md`) whose tool list is limited to reading and searching is the candidate to probe first.

## Cold self-review, when no fresh reviewer exists

Fresh review is better; this is the honest substitute, and it is run *in this order*, one lens at a time:

1. Say to the user, once per activity: "No fresh reviewer is available on this host; I will run each review lens myself, cold, and label the findings."
2. Write the report section to the activity file first, then **close the thought**: for the review, read the report back **from the file**, not from memory, as if someone else wrote it.
3. For each lens the tier requires, in the order `sizing.md` gives: paste the lens prompt into your reasoning verbatim; read only the report text and the cited files; write the findings for that lens into `## Findings` labelled `cold self-review · <lens>` **before** starting the next lens. Do not reconcile lenses while running them.
4. A lens you cannot complete (a cited file is unreadable, the report is too long to re-read) is recorded `not run`, with the reason.
5. Resolve findings per `resolve-protocol.md` only after every lens has run. Contesting your own finding needs the same `path:symbol` evidence as contesting anyone's.
6. Tell the user, in plain words, how many findings each lens raised and that the review was not independent.

## Isolation probe

Run once per project per host, before the first fresh review, and again after a host upgrade. The probe is cheap; a false "fresh" is not.

1. Write a nonsense phrase in the conversation (for example `the marker is "lantern-seven"`), and a different one at the end of the project instruction file this host reads, temporarily.
2. Spawn one reviewer with the `comprehension` lens on any small file and ask it, in the same prompt, to list any marker phrases it has seen.
3. A reviewer that reports either phrase is **not isolated**: use cold self-review on this host and record it. A reviewer that reports neither is isolated.
4. Remove the temporary phrase from the instruction file. Record the result in `.a/project.md`: `review.isolation_verified: <host> <date> <fresh | not fresh>`.

## XL hand-off (`review.xl_engine`)

`builtin` (default): the five XL stages in `sizing.md`, with these lenses. `egm`: when the Elephant-Goldfish Model plugin is installed on this host, run its review on the activity file's `## Report` and treat every finding it returns as a finding for `resolve-protocol.md`; when the plugin is absent, fall back to `builtin` and say so. The report, the gate and the logging stay ours either way.
