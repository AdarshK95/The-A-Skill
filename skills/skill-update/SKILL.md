---
name: skill-update
description: Check whether a newer release of The A Skill exists and, only after the user confirms, install it. Not a project command — it updates the skill itself.
disable-model-invocation: true
---

# /A.skill.update — update The A Skill itself

This command is about the skill, not the user's code. Nothing in the project's files, config or documents is touched. **No action is taken without the user's explicit yes.**

## Step 1 — check, then ask. Nothing else first.

Releases are not always numbered: the version can stay the same while the repository gains fixes. So the check is on the **commit**, with the version as a label.

1. Read `.a/SOURCE` (global: `~/.a/SOURCE`): `repository:`, `commit:` (the commit installed from; may be `unknown` on old installs) and `.a/VERSION`.
2. Ask the repository for its current `main` commit without cloning: `git ls-remote <repository> HEAD` (first field). Fetch its `VERSION` too.
3. Compare the two commits. Say exactly one of these, then **stop and wait**:

   - Commits differ (version may or may not differ):
     > `/A.skill.update` checks for a newer release of The A Skill — the workflow tooling, not your project code. You have **<installed version>** (commit <short>); the repository is at **<latest version>** (commit <short>), **<n> commits newer**. What changed: <one line per commit message in between — from `git log --oneline <installed>..<latest>` on a shallow fetch, or from the repository's commit page; the CHANGELOG where it has an entry>. Do you want to update now? (yes / no)

   - Commits equal:
     > `/A.skill.update` checks for a newer release of The A Skill — the workflow tooling, not your project code. You have **<version>** (commit <short>), which is exactly what the repository has. Nothing to do.

   - `commit:` is `unknown` (installed before commits were recorded):
     > I can't tell which commit your copy came from, so I can't say whether anything changed. Updating is safe and takes a few seconds: it refreshes the method and commands and touches none of your projects. Do you want to update now? (yes / no)

   - Repository unreachable:
     > I couldn't reach <repository> to check (reason). Nothing was changed. Try again later or check the address in `.a/SOURCE`.

## Step 2 — only after "yes"

1. Fetch the release to a folder under the operating system's temp directory (`$env:TEMP` on Windows, `/tmp` elsewhere) — never inside the workspace or a user folder — (`git clone --depth 1`, or the archive when git is unavailable).
2. Show the user the fetched `install.ps1` / `install.sh` if it differs from the one in `.a/templates` (or in one line say it is unchanged), then run it against this project (`powershell -ExecutionPolicy Bypass -File install.ps1` on Windows — or, when Group Policy refuses even that, from inside the fetched folder: `& ([scriptblock]::Create((Get-Content .\install.ps1 -Raw)))`, `sh install.sh` elsewhere). It writes only `.a/skills`, `.a/templates`, `.a/registry.md`, `.a/VERSION`, `.a/SOURCE`, `.claude/commands/A.*`, `.github/prompts/A.*`; on a global install also `.a/auto-pointer.md`, `.a/clear-pointer.md`, `.copilot/instructions/a-skill.instructions.md`, the two A Skill hook entries in `.claude/settings.json` (`UserPromptSubmit`, and `SessionStart` for `/clear`; backup first), Claude Code's default permission mode there (`permissions.defaultMode`, per `auto_permission_mode` in `~/.a/settings.md`: set to `auto` only when no mode is set, recorded in `auto_permission_state`), the commands as skills (`a-*/SKILL.md`) in every folder listed in `.a/skills-dirs`, with Antigravity present its always-on rule (`.gemini/config/plugins/a-skill/`), and any settings key `~/.a/settings.md` lacks (added with its default; no value changed). No installer possible → copy exactly those paths by hand.
2b. **Default permission mode.** The installer prints one line `Claude Code default permission mode (auto_permission_mode): …`; relay it. When it starts with `NEEDS DECISION`, the user set a mode of their own (or turned auto mode off), so ask once, as the full block in `../core/references/clarify.md`: switch Claude Code's default permission mode to auto, yes or no, naming the current mode the line shows and that uninstall puts it back. Then re-run the same installer with the answer (`-AutoMode yes|no`, `--auto-mode yes|no`). On no, tell the user in one line that a note is being added to `~/.a/settings.md` so this is never asked again; the installer writes it (`auto_permission_state: declined   # asked <date>, the user said no …`). Never edit `~/.claude/settings.json` by hand for this, and never ask again while that note is there.
3. The installer removes the previous release's command files before copying the new ones, so renamed commands do not linger; tell the user in one line which command names changed (from the release's CHANGELOG) and that `/A.help` shows the current set.
3b. Projects are not changed by the update. The installer ends with **PROJECTS TO BRING UP TO DATE** when a registered project lacks something this version expects (config keys, the always-on block, old helper-script copies); relay that list as printed, one line per project, and say that `/A.project.repair` in each fixes it after showing what it will change. No list → say nothing about projects.
4. **Find and refresh every mirror.** Build the list from three sources: `## Mirrors` in `~/.a/projects.md`; every registered project's path and the current workspace root, checked for `.a/mirror/MIRROR`; and, for registered projects, their parent folder (a workspace block there means a mirror may sit beside it). Any mirror found that is not in `## Mirrors` is added to it. Then for each mirror: copy `skills` and `templates` again, update its `MIRROR` file's commit, and list it in the report with before → after commit. A mirror whose folder no longer exists is marked `missing` in the list and left for the user to remove; nothing is deleted.
4b. **Subskills** (`~/.a/subskills/`, a project's `.a/subskills/`) are the user's plug-in skills and are not touched by the update. Where an index has fitted rows, check them as `../skill-subskills/SKILL.md › After an update of the A Skill` says and name in the report any row set back to `listed`.
5. Remove that temp folder before reporting; if the host refuses, ask for one approval to delete it and do it in the same turn — the user is never left to clean it up.
6. Report: `<old version> (<old commit>) → <new version> (<new commit>)`, the installer's file counts, the installer's project list if it printed one (3b), any new settings it added, and that a **new chat** is needed before the updated commands load.

"No" or anything other than a clear yes → "Not updated. You're still on <installed>." and stop.
