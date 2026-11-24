# The A Skill

A development method for coding agents, as `/A.*` commands. Standard workflow `Rootcause → Plan → Review → Build → Verify → Close`; a project board that always knows where you left off; plain-English reporting; logs that live in your repo, not in any one agent's memory. Works in **Claude Code**, **GitHub Copilot in VS Code** and **Antigravity** from one install; any other agent (Cursor, OpenCode, Codex, …) gets the same commands as skills with one more installer option ([SETUP.md](SETUP.md) › *Any other agent*).

This is a skill I built after using several separate skills, managing them and using them separately, and finding they did not suit my requirements — so I decided to build a skill of my own. It is being continuously tested, evaluated and updated.

## Before you install

This is a personal, experimental project, shared as is. Your agent acts on these instructions under your account; you stay in control through its permission prompts and this workflow's approval gates. Please read [DISCLAIMER.md](DISCLAIMER.md) (two minutes, plain English) and [SECURITY.md](SECURITY.md) (what it can and cannot touch) before installing.

## 60-second start

1. Install once on your machine (pick one):
   - Ask your agent: *"Install https://github.com/AdarshK95/The-A-Skill following its SETUP.md"*
   - Or: `git clone https://github.com/AdarshK95/The-A-Skill /tmp/the-a-skill && sh /tmp/the-a-skill/install.sh` (PowerShell: `.\install.ps1`)
2. In the folder you want to work in, start a new chat and run `/A.project.start`. It asks a few questions and gives that folder its own memory: config, docs, board. Do this once per project; projects never mix.
3. Describe what you want, or run `/A.plan <idea>`. You get a report to approve before anything is built.
4. To see it all in the browser: `/A.show` opens the project pages live (status, features, decisions). Any morning: `/A.project.status` → "where were we?" answered from the files. `/A.project.list` → every project on the machine and how they connect.

## What you get

| | |
| --- | --- |
| **Auto mode** | No command needed. Say what you want; it picks root cause / plan / realign / review, stays in the current stage, and stops at every approval. |
| **One workflow** | Read → Evaluate → Clarify → Report → Review → Approve → Implement → Realign → Build review → Validate → Close. Each stage is a command. |
| **Root cause first** | A wrong behaviour is diagnosed before it is planned: parallel passes to the origin, a coverage check, a confirming test. A cause, never a symptom treatment. |
| **Gate** | Nothing is built until you approve a report that cites the code it describes. |
| **Project board** | Planned · In progress · Finished · Deferred · To do, per area, plus an overview diagram coloured by state. |
| **Exact resume** | Every feature carries a pointer to the step it stopped at and the next concrete action. |
| **Review that scales** | Small change, no ceremony. Shared callers or a contract change: fresh-eyes reviewers on the plan first. |
| **Built, not just looking built** | After the build, `/A.build.review` checks the code against your own words, not the builder's account: every rule traced to where it is enforced and back from every way in. Catches work that is finished on the screen and open underneath, and decisions made without asking you. |
| **A page, not a pile of markdown** | `docs/pages/index.html` shows every feature: what is happening, what is next, what waits on you, what changed since you last looked. Drawn by a script from the skill's own files, at no token cost. |
| **Logs you own** | A plain-language summary for you and a timed, append-only event log for the agent, per feature; decisions with reasons; lessons from drift — all in your project's files, readable by any agent. |
| **Lean by construction** | Searches for what already exists before proposing anything new; one path per purpose; nothing varying hardcoded; a behaviour-preserving simplify pass before close. |
| **Many projects, one install** | Install once; `/A.project.start` gives each folder its own memory. Projects that work together declare it in their config; `/A.project.list` shows the map. Undeclared means independent. |
| **Other skills as plug-ins** | Add a UI, database or testing skill *under* the A Skill instead of beside it: one index line until the work needs it, then it helps inside the same flow, with the same approvals and records. One folder to delete; updates never touch it. |
| **Parallel sessions** | Several agents on one project coordinate through a small shared folder: claim before editing, hand off instead of merging, pick up where another left off. Empty folder means nothing in flight. |
| **Talks like a person** | Five-line progress updates you can stop; reports that say what it means; every answer ends with Done / Not done / Your next step; code paths only when you ask. |
| **Stays true** | `/A.project.map` learns an existing codebase; `/A.project.drift` finds where docs and code diverged; the first review proves its reviewers are really fresh. |

## Commands

See [registry.md](registry.md) — also shown by `/A.help`.

## Documentation

Repository: https://github.com/AdarshK95/The-A-Skill · Issues and install reports: https://github.com/AdarshK95/The-A-Skill/issues


- [SETUP.md](SETUP.md) — install, by agent or by hand, per host; verify; uninstall
- [USAGE.md](USAGE.md) — how to work with it day to day, with examples
- [sources.md](sources.md) — the ideas this method builds on and where they came from
- [SECURITY.md](SECURITY.md) — what the skill can touch, known risks, how to report
- [DISCLAIMER.md](DISCLAIMER.md) — terms of use in plain English
- [CHANGELOG.md](CHANGELOG.md)

## Layout

```
skills/          the method: core spine, auto mode, entry types, housekeeping commands
commands/        thin per-host wrappers (claude/, copilot/) that point at the skills; the installer derives the skill form for other agents from them
templates/       what /A.project.start creates in a project: config, board, docs, always-on block
registry.md      the command list /A.help shows
install.sh / install.ps1 / uninstall.sh / uninstall.ps1
```

MIT licence.
