# Setup

Before installing, read `DISCLAIMER.md` and `SECURITY.md`. The installer is a short script; read it too.

For a person, or for an agent asked to "install this repo into my project". Steps are the same.

## How it is laid out

**Install once per machine. Start projects per folder.**

| Where | What | Why |
| --- | --- | --- |
| `~/.a/skills/`, `~/.a/templates/`, `~/.a/registry.md`, `~/.a/VERSION`, `~/.a/SOURCE` | The method, templates, command list, version, origin | One copy; `/A.skill.update` keeps it current |
| `~/.a/projects.md` | Index of every project on this machine and their dependencies | `/A.project.list`; read at the start of every piece of work |
| `~/.a/settings.md` | Your behaviour settings: `always_on`, `pages_server`, verbosity, interrupts, review tier limits, date formats | Edit any time; projects may override. An update adds settings a new version introduces, with their defaults, and never changes a value you set; `always_on` takes effect at the next `/A.skill.update` or `/A.skill.repair` |
| `~/.claude/commands/A.*.md` | One file per command | Claude Code shows `/A.rootcause`, `/A.plan`, … in every folder |
| `~/.a/commands/copilot/A.*.prompt.md` | One file per command | Copilot in VS Code, after adding that folder to `chat.promptFilesLocations` |
| `~/.a/auto-pointer.md` + one `UserPromptSubmit` hook in `~/.claude/settings.json`; `~/.a/clear-pointer.md` + one `SessionStart` hook (matcher `clear`) | A short pointer printed in front of every message; a short text after `/clear` | **On by default**: a message with no `/A.*` command runs auto mode; after `/clear`, typing `go` offers the next handoff task (a workaround: nothing can run `/clear` for you). The installer backs up `settings.json` to `settings.json.bak-a-skill` and touches no other key |
| `permissions.defaultMode` in `~/.claude/settings.json` | Claude Code starts every session in auto mode (a safety classifier approves routine actions instead of a prompt each time) | **On by default** (`auto_permission_mode` in `~/.a/settings.md`; `off` and it is never touched). Set only when no mode is set. A mode you chose yourself, or auto mode you turned off, is changed only after you say yes, asked once by the agent running the installer; a no is noted in `~/.a/settings.md` (`auto_permission_state`) and never asked again. Uninstall, or `off`, puts back what was there before |
| `~/.copilot/instructions/a-skill.instructions.md` | The same pointer for Copilot (`applyTo: '**'`) | On by default where Copilot loads user instructions — confirm with the probe under *Verify* |
| `~/.gemini/config/skills/a-*/SKILL.md` and `~/.gemini/config/plugins/a-skill/` | For Antigravity: each command as a skill (`/A.plan` is `a-plan`), and the pointer as an always-on rule | Written only when Antigravity is on the machine (`~/.gemini` exists). Antigravity looks for skills there or in a project's `.agents/` folder, and nowhere else |
| `~/.a/skills-dirs` | The skills folders of other agents that the installer keeps current, one path per line | A folder is added with `--skills-dir <folder>` (`-SkillsDir <folder>`); see *Any other agent* below |
| `~/.a/subskills/` | Other skills you add under the A Skill as plug-ins, one folder each, and their index | Yours: never written by the installer, never changed by an update, kept by uninstall. Managed with `/A.skill.subskills`; delete the folder to remove them all |
| **Inside each project:** `.a/project.md`, the docs it names, the board, `.a/shared/`, the always-on block in `CLAUDE.md` / `AGENTS.md` / `.github/copilot-instructions.md` | That project's memory | Created by `/A.project.start`, never by the installer |

Project-level install (`install.sh --project DIR` / `install.ps1 -Project DIR`) puts the method and commands inside one repository instead, for teams that want it to travel with the code. Not both for the same folder.

## Install

### A — ask your agent

In any chat:

> Install https://github.com/AdarshK95/The-A-Skill following its SETUP.md. Clone it to a temporary folder, run its install script (global, the default), then report as SETUP.md says.

The agent runs section B, then reports **exactly in this shape** — not a list of what is missing:

> **Installation complete.** The A Skill <version> (commit <short>) is installed for this machine (<n> skill files, <n> commands for Claude Code, <n> for Copilot).
>
> To see the `/A.*` shortcuts in VS Code I need to do two things, with your approval: add `<copilot folder>` to the setting `chat.promptFilesLocations`, and reload the window. Shall I? (Claude Code needs nothing.)
>
> The IDE will also ask before I read the method files, because they live under your user folder, outside the workspace. I'll look for a setting that allows it permanently; if there isn't one, I'll test the prompt once with you; and only then suggest keeping a copy of the method inside this workspace — with your approval at each step.
>
> Claude Code: <the installer's `default permission mode` line, in plain words>. *(Only when that line starts with `NEEDS DECISION`: ask once whether to switch to auto, then re-run the installer with `-AutoMode yes|no` / `--auto-mode yes|no`, as `skills/skill-update/SKILL.md › Step 2, 2b` says.)*
>
> One idea to know: the skill remembers work **per project**. In any folder you want to work in, run `/A.project.start` once; everything done there — board, logs, decisions — becomes that project's memory, separate from every other project. `/A.project.list` shows them all.

On yes, the agent adds the setting (in the user `settings.json`, an entry `"<folder>": true` under `chat.promptFilesLocations`), runs **Developer: Reload Window**, and confirms the `/A.help` entry appears. Then it follows `skills/core/references/ide-permissions.md` in order: search the IDE settings for a permanent allowance; if none, trigger the prompt once and ask the user what it shows; only if nothing permanent exists, propose a local mirror of the method under `<workspace>/.a/mirror/`. Nothing is set or copied without a yes. The agent does **not** run `/A.project.start`; the user does. An agent that cannot run scripts copies the files listed above by hand and reports the same way.

### B — script

```sh
git clone https://github.com/AdarshK95/The-A-Skill /tmp/the-a-skill
sh /tmp/the-a-skill/install.sh
```

PowerShell:

```powershell
git clone https://github.com/AdarshK95/The-A-Skill $env:TEMP\the-a-skill
powershell -ExecutionPolicy Bypass -File "$env:TEMP\the-a-skill\install.ps1"
```

Windows blocks unsigned scripts by default ("not digitally signed"). `-ExecutionPolicy Bypass -File …` allows that one run only; or `Set-ExecutionPolicy -Scope Process Bypass` allows the current window. Neither changes your machine's policy.

On a **managed machine** (work laptop) the policy is set by Group Policy and even `Bypass` is refused. Then run the script as text, from inside the cloned folder:

```powershell
cd $env:TEMP\the-a-skill
& ([scriptblock]::Create((Get-Content .\install.ps1 -Raw)))
& ([scriptblock]::Create((Get-Content .\uninstall.ps1 -Raw))) -Project D:\path\to\project -Yes   # uninstall, same way
```

The policy governs script files, not script blocks. Or use Git Bash with the `.sh` scripts: `sh install.sh`.

Re-running updates the method and the commands. It never touches any project's `.a/project.md` or documents.

### C — by hand

Copy `skills/` → `~/.a/skills/`, `templates/` → `~/.a/templates/`, `registry.md` and `VERSION` → `~/.a/`, `templates/projects.md` → `~/.a/projects.md`, `commands/claude/*` → `~/.claude/commands/`, `commands/copilot/*` → `~/.a/commands/copilot/`. In every copied command file replace `{{SKILLS_ROOT}}` with the full path of `~/.a/skills`. The pointer and the skills for other agents are written by the installer only; by hand, follow *Any other agent* below.

### Any other agent (Cursor, OpenCode, Codex, …)

The method is plain files; an agent needs two things to use it: the commands where it looks for them, and the pointer where it always reads. The principle, with one example each (full table: `skills/core/references/hosts.md`):

1. **Commands.** Find in the agent's official documentation where it discovers personal skills or commands, then run the installer again with that folder: `sh install.sh --skills-dir <folder>` (`.\install.ps1 -SkillsDir <folder>`). It writes one folder per command (`a-plan/SKILL.md`, …) there and keeps it current on every later update. Example: Antigravity's folder is `~/.gemini/config/skills`, which the installer adds by itself.
2. **Pointer.** Put the text of `~/.a/auto-pointer.md` where the agent always reads: its user-level rules or instructions file. Example: for Claude Code the installer registers a hook that prints it. Inside a project, `/A.project.start` writes the always-on block into the files named in `always_on_files`; add the agent's own project instruction file to that list if it does not read `AGENTS.md`.
3. **Check** with *Verify* below. An agent asked to do this looks the locations up; it never guesses a folder and never skips the step.

### D — Claude Code plugin (optional)

```
claude plugin marketplace add AdarshK95/The-A-Skill
claude plugin install a@the-a-skill
```

Plugin commands are namespaced by Claude Code: `/a:A.plan` instead of `/A.plan`. Use B or C for bare `/A.*` names.

## Then

1. **Copilot in VS Code only:** Settings → search `promptFilesLocations` → add the Copilot commands folder the installer printed (`~/.a/commands/copilot`) → Reload Window. The IDE will then ask before reading the method files, which live under your user folder; the agent resolves this with you (`skills/core/references/ide-permissions.md`): a permanent allowance in the IDE if one exists, otherwise a local mirror of the method in the workspace. Claude Code needs nothing.
2. Open your workspace as you normally do — a single project, a parent folder holding several, or a multi-root workspace all work. Start a **new chat**.
3. Run `/A.project.start`. It looks for existing projects in the workspace (root and up to three levels down), tells you what it found, and asks where to create the new one before it writes anything. `/A.project.start <folder>` names the folder directly. It asks about your areas, where docs should live, date format, and whether this project depends on or provides something to another project. It creates only what is missing and registers the project in `~/.a/projects.md`.
4. Run `/A.help` to confirm the commands resolve.
5. Repeat step 3 for every folder you want as a separate project; they can all live in the same workspace. The agent works out which project a message belongs to from the files involved, or asks. One repository with parallel parts (UI, backend, API) is **one** project with areas; separate repositories are separate projects. Full guidance: `skills/core/references/projects.md`.

## Verify

- **In any agent:** start a new chat and ask *"Is the A Skill active?"*. The reply must start with `A Skill <version> active` and say how the pointer reached the agent. Any other reply means that agent is not loading the pointer.
- `/A.help` prints the command table in any folder.
- In a started project: `.a/project.md` exists and its paths point where you expect; the board file exists with your areas; `CLAUDE.md` / `.github/copilot-instructions.md` contain the block between `A-skill: begin` and `A-skill: end`.
- `/A.project.list` lists the project.
- **On by default, Claude Code:** in a new chat, type a plain request with no command (for example "add a CSV export"). The reply's first line says how auto classified it ("Treating this as a plan"). `/hooks` lists the `UserPromptSubmit` hook printing `auto-pointer.md`.
- **On by default, Copilot:** run *Chat: Open Customizations* and confirm `a-skill.instructions.md` is listed under Instructions; then the same plain-request test. Not listed → your Copilot version does not read `~/.copilot/instructions/`; the per-project always-on block still applies.
- **Antigravity:** ask *"What skills are available?"*; the list must include `a-plan`, `a-build` and the other `a-*` skills. Then the *Is the A Skill active?* check. Skills listed but no `active` reply → the always-on rule is not loading: use the project block (`AGENTS.md`, written by `/A.project.start`) and report it as an issue with your Antigravity version. No `a-*` skills → check that `~/.gemini/config/skills/a-plan/SKILL.md` exists; if `~/.gemini` did not exist when you installed, re-run the installer.
- **Hook by hand** (the installer says `NOT added` when `settings.json` has comments or is not plain JSON, or no working Python is found on macOS/Linux): merge one entry into `hooks.UserPromptSubmit` of `~/.claude/settings.json`, and the same entry with `clear-pointer.md` in place of `auto-pointer.md` into `hooks.SessionStart` as `{"matcher": "clear", "hooks": [...]}`. macOS/Linux: `{"hooks": [{"type": "command", "shell": "bash", "command": "cat \"<home>/.a/auto-pointer.md\" 2>/dev/null || echo \"The A Skill: pointer file missing. Run /A.skill.repair.\""}]}`. Windows: the same with `"shell": "powershell"` and `"command": "$p = '<home>/.a/auto-pointer.md'; if (Test-Path -LiteralPath $p) { Get-Content -LiteralPath $p -Raw } else { 'The A Skill: pointer file missing. Run /A.skill.repair.' }"`.

## Command names on your host

Claude Code and Copilot derive the command from the file name, so `A.plan.md` → `/A.plan`. An agent that lists skills shows them under the skill's name, which may hold only lower-case letters, digits and hyphens: `/A.plan` is `a-plan`, `/A.build.review.xl` is `a-build-review-xl`. If `/A.*` commands do not appear in Copilot after the global install, check the `chat.promptFilesLocations` setting from step 1 and Reload Window. If your host lowercases command names, type `/a.plan`; the files still resolve. If a host rejects the dot, rename the wrapper files to `A-plan.md` (and the prompt files likewise); nothing else references the wrapper names.

## Install test protocol

Run once per host when adopting or upgrading, in a scratch copy of a real project. Record in `tests/results/<version>-<host>.md`.

1. Fresh clone; install by the agent sentence (A) in one host and by script (B) in the other; note the time to a working `/A.help`.
2. Casing and dots: does `/A.plan` autocomplete as typed, as `/a.plan`, or not at all? If not at all, apply the rename in "Command names on your host" and note it.
3. `/A.project.start` on a non-empty repo: did it find existing docs and point at them? Were its questions clear to someone who has not read this repo? Did it offer `/A.project.map`?
4. Run `tests/01` and `tests/05`. Then run the isolation probe (`.a/skills/core/references/hosts.md`) and record its result.
5. File what failed as issues on this repository with the host, version and transcript excerpt.

## Note for maintainers uploading through the GitHub website

The web uploader takes at most 100 files per commit and refuses files or folders whose name starts with a dot. Upload in batches (root files + `skills` + `templates` + `tests`; then `commands/claude`; then `commands/copilot`), and create `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` with **Add file → Create new file**, typing the folder in the file name. Pushing with git has neither limit.

## Upgrade

Run `/A.skill.update`. It compares the **commit** recorded at install (`.a/SOURCE`) with the repository's current `main` — so fixes that did not change the version number are still found — shows the commits in between, re-runs the installer after you say yes, and proposes any new config keys without writing them. Or do the same by hand: re-run the install script from a fresh clone and compare `.a/VERSION` before and after.

An update never changes a project. It ends by naming only the registered projects that lack something the new version expects (config keys, the always-on block, old copies of the A Skill's helper scripts) — one line each, with what is missing. Open each and run `/A.project.repair`: it shows what it will change and asks first. A project that is up to date is not mentioned.

## Repair

A command fails to load, or a file under `.a/` or the command folders was changed by mistake: run `/A.skill.repair`. It compares the installed files with the release, reports what is missing or altered, and restores only after you confirm. Your config and documents are never touched.

## Uninstall

Run `/A.skill.uninstall`, or the script directly: `powershell -ExecutionPolicy Bypass -File ~/.a/templates/uninstall.ps1 -Yes` (`sh ~/.a/templates/uninstall.sh --yes`; add `-Project <dir>` / `--project <dir>` for a project-level install). Without `-Yes` it only lists what it would remove. It removes exactly what the installer created: the method, templates, registry, version, source note, the `/A.*` command files, the pointer and its Copilot instructions file, the `a-*` skill folders it wrote in every folder listed in `~/.a/skills-dirs` (a skill of your own named `a-something` is left alone), the Antigravity rule folder, and the one hook entry in `~/.claude/settings.json` (other hooks and settings stay; a backup is written first). It never touches any project's `.a/project.md`, `.a/shared/`, documentation, board, activity files, decisions, lessons, or `~/.a/projects.md` — that is your work. If you also want the `A-skill` block out of a project's instruction files, `/A.skill.uninstall` offers that as a separate question.

## Git and the documentation

`/A.project.start` adds `.a/` and the documentation paths it created to the project's `.gitignore` in a marked block, so agent metadata and working notes stay out of commits by default. It tells you the exact lines. Remove the block if you want the documentation committed — many teams do, for shared history. Paths already tracked by git are never added.
