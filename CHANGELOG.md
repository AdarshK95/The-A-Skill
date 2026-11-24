# Changelog

Version numbers follow the scale of the change, decided per release. **Third digit:** iteration on an existing capability — wording, rules, fixes, a redesign of something that already exists (a new layout for the map is still the map). **Second digit:** a new capability, or anything an installed copy must re-learn — a new or removed command or stage, a new script, a format change that breaks old files. **First digit:** a restructure that breaks existing projects (not before 1.0).

## 0.15.0 — 24 Nov 26

Second-number release: a new command (`/A.skill.subskills`), the installer writes to new places (other agents' skills folders, an Antigravity rule) and the always-printed pointer has one more line, so an installed copy must re-run the installer (`/A.skill.update`). Projects need nothing. Decisions and what was not taken: `references/comparison-and-decisions.md` §9.

Cause: in Antigravity, typing `/A.` showed no command and nothing said whether the skill was loaded. Antigravity's own guide (bundled with Antigravity IDE 2.5.5) says it discovers skills only in a project's `.agents/` folder or in `~/.gemini/config/`; the installer wrote to neither.

- **Antigravity.** When Antigravity is on the machine (`~/.gemini` exists) the global install writes each command as a skill in `~/.gemini/config/skills/` (`/A.plan` is `a-plan`; a skill name may hold only lower-case letters, digits and hyphens) and the pointer as an always-on rule in a plugin folder of its own, `~/.gemini/config/plugins/a-skill/`. Uninstall removes both and nothing else there.
- **Any other agent.** `--skills-dir <folder>` (`-SkillsDir <folder>`) writes the same skills into any agent's skills folder. The folder is remembered in `~/.a/skills-dirs`, so every later update refreshes it and uninstall cleans it. The skills are derived from the Copilot command files at install time: no third copy of the commands in the repository. A skill of the user's own named `a-something` is never touched.
- **Is the skill active?** The pointer carries the version and one line: asked whether the A Skill is active, the reply starts with `A Skill <version> active` and says how the text reached the agent. The installer prints the check; SETUP › Verify has it per agent.
- **`hosts.md` is host-neutral**: the four things a host supplies (always-loaded pointer, project instruction file, commands, fresh agents), each as the principle, one worked example (Claude Code) and the equivalents checked so far; on an unlisted host the agent finds the mechanism in the host's official documentation, never guesses a folder and never skips the step. `auto`, `config-schema`, `ide-permissions`, `projects`, the three `skill-*` commands and SETUP now point at it instead of naming two hosts.
- **The flow scales down to a direct change** (`sizing.md › Direct changes`, the spine, `auto`). The owner: changing the colour of a button "should not have a huge overhead of doing all the planning", and it must be the existing flow adapting, not a separate path. A change is direct when the ask names the change and its result, no sizing signal applies, it stays inside one element with every user of what changes unaffected, and the cause is known; all four are checked in the code, never read from how small the request sounds. Then one turn: the reading said in one line, the edit, the check, the two check lines, one row in the implementation log. The request is the approval. No folder, no activity file, no report, no gate. The moment a condition stops holding, the work goes through the full flow.
- **Follow what is there** (`lean.md › Modularity`, the build look-around, Verify): new work is written and styled the way the project already does that kind of thing, from the same central source (theme, tokens, shared classes and components), never a one-off value beside it. The first time a central source is found or created it is noted in one line in `.a/project.md › rules`, which every Start reads, so later work refers to it. Where no central source exists, one is created as part of the work after the user confirms: one question asks whether to set it up, how they want it to look, and whether they want a head start first (mockups to choose from, or a web search for starter kits, templates, references or a design skill). Included at the owner's word on 24 Nov; it replaces the rule declined on 21 Nov, which prescribed copying the nearest example.
- **Subskills: other skills as plug-ins of this one** (`/A.skill.subskills`, `core/references/subskills.md`; one standing rule and one sentence at Start in the spine). The owner: installing ten skills side by side has them "overlapping… and competing with each other" and bloating the prompt; the A Skill should sit on top and call the others when the work needs them, without the flow breaking. A subskill is a folder in `~/.a/subskills/` (or a project's `.a/subskills/`), exactly as downloaded, with an `INDEX.md` rebuilt from the folders. **Listed** (drop the folder in; one small read of its description; picked like a tool when the method is not enough) or **fitted** (the agent reads it whole once and records the stages it helps in, what triggers it, and which of its instructions are set aside because this method already rules on them). A subskill works inside the stage that called it and never adds, replaces or skips a stage or a gate. No A Skill file ever names a subskill, so the installer, `/A.skill.update` and uninstall never touch them, the A Skill runs the same with none, and removing one is deleting its folder. `add` fetches to a temp folder and shows what the skill contains before copying; an instruction in a subskill that reaches beyond the work is reported, not followed (`SECURITY.md`). A subskill relies only on its folder and its own `SKILL.md`; the index is derived and can be rebuilt, so any later change to the A Skill costs a subskill at most its fitted note. The installer tests check that two installs and an uninstall leave the folder byte for byte as it was. Why and how, for users: `USAGE.md › Other skills as plug-ins`.
- **Three build rules, each a clause on an existing rule** (from Andrej Karpathy's notes on agent failures, compared in this session): every changed line traces to an approved step, and the code, comments and formatting beside it stay as they were (spine › Implement; the scope check after a build reads the diff for it); a failing check is worked until it passes and never weakened, with three named reasons to stop (`build-check.md` step 7); the check a fix carries is run once before the fix, so it is seen to fail (`plan/SKILL.md`).
- **The build look-around is named where the build runs.** `build-check.md` was named only in the brief for a fresh builder; a single-session build was never told to read it. The spine's Implement now names it, the spine's reference list names every reference file, and `check-spine.sh` guards the pointer.
- **Self-check regrouped**: 35 items (numbered 1–7, 11–14, 8–10, 14, 15–34) are now 31, numbered in order under six headings. Merged, nothing dropped: the two instruction checks; the two records of questions and choices; the two chat-summary lines with the full-path rule; items and slices; the "this check was run" item, which the opening lines already require.
- **Merged or shortened, same rules:** the flow map table (it repeated the *Place in the flow* line every command file opens with; the two cases with no file of their own are kept in one sentence); the audit table in `communication.md` (now one sentence with the same counts); the scratch-files paragraph; two standing rules in the spine.
- **A contents line** under the title of the six reference files longer than 100 lines (Anthropic's skill guidance: a reader that previews a long file still sees everything it holds).
- **Fixed:** four skills whose `name:` did not match their folder; `always_on_files` still described as "appends" (the block has gone at the top since 0.12.0); the plugin description naming commands removed in 0.6.0; README naming `extend` and `bugfix`; "Three failures" above a list of four.
- Tests: `install-matrix.ps1` (55 checks, Windows PowerShell 5.1 and PowerShell 7) and `install-matrix.sh` (56 checks) gain the other-hosts case and the subskills-untouched checks. New scenarios: `tests/11-direct-change.md` (a direct change, one that only looks direct, a new element that must follow the existing style) and `tests/12-subskills.md` (drop-in, fitted, removal, none installed, unrelated work). Not tested: a live Antigravity session, and scenarios 11 and 12 have not been run; see §9.

## 0.14.0 — 21 Nov 26

Second-number release: two new commands (`/A.show`, `/A.project.repair`), new settings, and the A Skill's helper scripts now run from the install. Update with `/A.skill.update`; it names the projects that need `/A.project.repair`.

- **`/A.show`** opens the project pages live in one step: builds them, starts the page server (or finds it running) and opens the browser. It replies with the address and the stop command. `/A.help` now shows the address, whether the server is running, and the start/stop commands.
- **The pages explain themselves.** The home page has a **Help** section with this project's real start, stop and login commands and its address, and every page links to it. Opened with no server running (as a file, or after the server stopped), the home page lands on Help with a banner; with the server running it shows the project view. New script options: `--open`, `--status` (address and whether the server runs; changes nothing).
- **The A Skill's helper scripts run from the install, never copied into a project.** `page_build.py` and `map_build.py` take `--root <project>`, and both refuse a folder without `.a/project.md`, so running one from the wrong place never writes pages there. Every update reaches every project at once; a project started before 0.11.0 no longer misses the page script.
- **`/A.project.repair`** (new) compares a project with the installed version: config keys the template has and the project lacks, the always-on block (missing, not at the top, or older), `simplification_markers`, missing documents, old helper-script copies (a server or login entry using one is moved to the installed script before the copy is deleted), and `pages_server: login` against the login entry. It reports first, with full paths, and changes nothing until the user says yes. The deterministic part is `templates/project_check.py` (read-only).
- **The installer names only the projects that need it.** It runs the same checks on every project in `~/.a/projects.md` and prints one line per project that lacks something, under **PROJECTS TO BRING UP TO DATE**. A healthy project is not mentioned. `install.ps1` carries the checks natively; `install.sh` uses `project_check.py` (and says the check was skipped when no Python runs).
- **New settings in `~/.a/settings.md`:** `always_on: on | off` (the hook and the Copilot instructions file are installed or removed accordingly) and `pages_server: off | session | login` (machine-wide; a project overrides it only by setting it). Nobody is asked about the server any more; old `on` / `ask` count as `session`. **The installer now adds settings a new version introduces** to an existing `settings.md`, inside its front matter, with their defaults, and never changes a value the user set.
- **Only verified facts reach the user; every thing is named so it cannot be confused** (`communication.md`, self-check 34, the pointer). Prompted by a "decided for you" about a script copy that did not exist, which also did not say whose script it meant.
- **Command one-liners that show, and show whole.** 11 of 35 command descriptions were not valid YAML (an unquoted `word: word`), so Claude Code showed "Run the `/A.x` command of The A Skill" instead; many others were cut off in Copilot's picker (up to 202 characters). Every description is now quoted and at most 60 characters, the same in both hosts, worded with the owner (`/A.auto`: "Auto pick right skill for the job"). Commands that take input carry an `argument-hint`, which Claude Code's VS Code panel draws after `/command ` (its menu shows descriptions only as a hover tooltip; checked in the extension's code, version 2.1.329). `tests/check-commands.py` guards all three.
- Tests: `install-matrix.ps1` (42 checks, Windows PowerShell 5.1 and PowerShell 7) and `install-matrix.sh` (43 checks) gain the machine case: settings merge, `always_on` off and on, the project list (a stale project and a missing folder named, a healthy one not). `page_build.py --selftest`: 40 checks.

## 0.13.1 — 21 Nov 26

Fixes from the first real install of 0.13.0 (`/A.skill.update` on Windows PowerShell 5.1). Update with `/A.skill.update`; it re-runs the installer, which replaces the old hook entry.

- **The installer works the same on every machine.** It had only been tested with PowerShell 7, Git Bash and Python, and on Windows PowerShell 5.1 it garbled every dash in the pointer printed before each message. Every read and write now names UTF-8, the pointer is plain ASCII (both installers refuse a non-ASCII template), non-English text in `settings.json` survives install and uninstall, and a `settings.json` with comments is left untouched (PowerShell 7 would have dropped them). The installer prints what it detected: PowerShell version, hook shell, Python.
- **The hook can no longer switch the skill off silently.** It names its shell (`powershell` from `install.ps1`, which every Windows machine has; `bash` from `install.sh`) and exits 0 either way: if the pointer file is missing, every message says "run `/A.skill.repair`". Repair runs the hook as configured and replaces an entry from 0.12.0–0.13.0.
- **The project is found from the work, not the starting folder.** The pointer follows auto's Locate step: the project named, the nearest `.a/project.md` above the files involved, the conversation, the only one in the workspace or machine index. "No project here" is said once per conversation, and only when all of that finds none.
- **`auto/SKILL.md` is read once per conversation**, again after a compaction, not on every message.
- **".a/project.md wins" is limited to documents, logging and workflow.** Safety and permission rules in any instruction file still apply in full (pointer and always-on block).
- **`simplification_markers`** (new config key, default `["lean:"]`): new shortcut markers use the first prefix; drift, the lean check and Realign search for all of them. `/A.project.start` fills it from the prefixes the code already uses, so `ponytail:` markers stay tracked without renaming files.
- **Tests:** `tests/install-matrix.ps1` (passes on Windows PowerShell 5.1 and PowerShell 7, the hook run in both) and `tests/install-matrix.sh` (including a machine with no working Python) run the real installers against throwaway homes: `settings.json` missing, empty, full, not plain JSON; the pointer deleted.

## 0.13.0 — 21 Nov 26

Second-number release: the question block has new parts, the page script checks more, and the always-printed pointer has one more line, so an installed copy must re-run the installer (`/A.skill.update`). Open questions written in the older shape are flagged until rewritten; answered ones are left as they are.

Cause: after several rounds of fixes the owner was still getting decision lists of one line each, in the agent's vocabulary, and had to ask "what do you mean" for most of them. The skill asked for exactly that: `report-schema.md` told the chat version to list the decisions "each in a line" on "one screen at most", while the rule that a decision carries its context sat in another file, and the question rules were spread over 14 files.

- **One home for questions** (`clarify.md`): what becomes a question, how it is shown, and the record. `communication.md`, `report-schema.md`, the spine, `self-check.md` and the template now point at it; "each in a line", "one screen at most" for decisions, "at most five, one at a time" and the *Assumptions* list are gone.
- **The filter replaces the cap.** Never a question: the user already answered it, or the agent can find it out. Always a question: beyond the task, outside `code_scope`, new in place of something existing, or a significant change (many places, real effort to undo). In between: asked only when the options differ in something the user would notice and nothing points to one of them; otherwise decided for the user. No cap on the number.
- **Rounds.** Every question answerable now is asked together, as numbered full blocks; a question that depends on an open one waits. "go" takes all suggested answers; "decide the rest" works at any time.
- **More than five: stop and split.** More than five questions in a round means the ask is unclear or the work is too big. The agent says which, then asks only the questions the others depend on, or proposes smaller pieces and asks for the first.
- **The block.** *What this is about* and *Why it comes up* replace *Context*; every option carries its consequence; *To change it later* says small or significant. Shown in full in chat, in the user's words, with no codes and no setting, function or file names the user did not use.
- **Decided for you** uses the same block (state `decided`, with *Decided* and *What it changes for you*), is shown in chat with the round, and keeps its one line in the *Decided without you* trail. Only choices that had a real alternative are recorded.
- **The page script checks open and decided blocks** at no token cost: a missing part, a too-short *about* or *why*, fewer than two options, an option with no consequence, a code (D3, (B), step 7b), a code name (`max_tokens`, `temperature=0.0`, `reasoning.summary`) unless the user's own instructions contain it. `--selftest` has 35 checks.
- **One line in the always-printed pointer** says a choice is shown as the full block, never a one-line list.
- **Items are slices with a `Needs:` line** (`plan/SKILL.md`): each item works on its own through every layer it needs; the plan states the build order in one line (first, together, waiting).
- **Order and builders** (`build/SKILL.md`): an item starts only when everything it needs is done and checked; two items run at the same time only when they share no file; with several items each goes to a fresh builder where the host has them; a builder that finds something missing stops and reports, and this session, not the builder, decides an item is done.
- **The reading of the ask says what it is for and what must be true** (`communication.md › The user summary`): the purpose (inferred from the project and marked so when the user did not say) and three to six lines the result must satisfy to serve it. Both are written after the code is read, from what the project shows — what this part does for the people who use it, what is already there, how the new work will sit among it — and shown before anything is built. Verify checks each line on the real thing — for anything a person sees, by looking at the screen, never by a passing test alone — and reports what it could not look at. When the user says a result missed the point, the reading is corrected before the code. Cause: an agent answers the task as worded (walk 50 m to the car wash) and nothing checks the result against its purpose until the user does.
- Compared and decided in `references/comparison-and-decisions.md` §8 (Matt Pocock's skills 1.3.2, Cursor's pstack). Not taken: a fresh reader for each round of questions, a re-pitch command, an evidence level on "held" rows, parallel working copies.

## 0.12.0 — 21 Nov 26

Second-number release: the installer now writes into `~/.claude/settings.json`, and there is a new script (`templates/map/floorplan_export.py`), so an installed copy must re-run the installer (`/A.skill.update`). Cause: in a real session auto never switched on, and an older CLAUDE.md rule decided where documents went.

- **On by default.** The global install adds one Claude Code `UserPromptSubmit` hook that prints `~/.a/auto-pointer.md` before every message. A message with no command runs auto mode, `.a/project.md` wins over other instruction files and memory, a folder with no project is told so and still follows the stages, and code in any answer follows `lean.md`. The installer backs up `settings.json`, never adds the hook twice, and touches no other key; uninstall removes only that entry; repair checks it. Copilot gets the same pointer as `~/.copilot/instructions/a-skill.instructions.md`, with a probe in SETUP to confirm the host loads it. Project-level installs get no hook. New templates `auto-pointer.md` and `settings_hook.py` (used by the shell installers).
- **The always-on block goes at the top** of `CLAUDE.md` / `AGENTS.md` / `.github/copilot-instructions.md` and says `.a/project.md` wins. Re-running `/A.project.start` refreshes an existing block and moves it to the top.
- **Auto classifier:** "is this possible", "how would we" and design questions are **plan**; chat only when nothing is decided or kept; between chat and an activity, choose the activity.
- **Two rules for every answer** (`communication.md`): finish the checks you can run (self-check 32); read config files by key and never print a secret.

**Pages**

- **A "Code map" button on the pages** (optional; `floorplan_url` and `floorplan_start` in `.a/project.md`): opens the Floorplan code map when it answers and otherwise shows the command to start it. It starts nothing itself. The Floorplan map has the matching "Project status" button.
- **Long phase chips stay inside their card**: a chip is cut to the card's width with an ellipsis and keeps its full text as a hover title (a feature whose `Phase:` line carried a whole sentence spilled out of its card).
- **"Your instructions" is a collapsed section** on a feature page, headed with its count (and "N to look at" when an instruction has a deviation or a question), so the page no longer opens with the whole list of the owner's words.
- **The step bar on every feature page** (Root cause, Plan, Plan review, Approved, Build, Build review, Verify, Closed), drawn above the tabs for every file layout (before, it only appeared inside a new-format "User summary", so older files showed an empty box). Each step shows the date and time it first ran, taken from the dated lines under *What happened* (`20 Nov 26, 04:15 PM · Plan — ...`); steps that did not run are greyed out. **Click a step and the page shows only the dated entries of that step** (what happened, decided without you, instructions, questions, the event log; an entry belongs to the step of the latest *What happened* line before it, and entries before the first line belong to the first step); **All** shows everything. The choice survives the live reload. A file with no dated *What happened* lines says so and only knows its current step.
- **The page server restarts itself when the builder script changes** (and rebuilds when `.a/project.md` changes). It checks every 2 seconds; a changed script that still compiles starts a fresh copy on the same port, and a half-saved one is ignored. `/status` carries a start id, so open pages reload by themselves after the restart. Before this, a change to the builder needed `--stop` and `--serve` by hand.
- `page_build.py --selftest` now has 31 checks, up from 24 (two cover the Code map button, one the chip fix, one the collapsed instructions, three the step bar), including the server: a refused request without the header, a refused foreign host name, a rebuild on Resync, a rebuild by itself when a file changes, and a clean stop.

## 0.11.1 — 20 Nov 26

- **The live server and the Resync button** (`page_build.py --serve`): started hidden, one fixed address per project; the page follows the agent by itself; a **Resync** button rebuilds in the background and shows *Syncing…* / *Synced*; `--stop`; on Windows `--install-startup` starts it at login. It listens on this machine only and accepts only a rebuild and a stop, from this page. The skill detects Python: missing → no page step is offered or mentioned and documentation is unchanged; present → one offer, remembered in the new config key `pages_server`.
- `page_build.py --selftest` now has 24 checks, including the server: a refused request without the header, a refused foreign host name, a rebuild on Resync, a rebuild by itself when a file changes, and a clean stop.

## 0.11.0 — 20 Nov 26

Second-number release: a new script (`.a/scripts/page_build.py`), a new first section in the activity file, a new record shape for questions, a new default file layout. An installed copy needs `/A.skill.update`; an existing project gets the script on the next `/A.project.start` refresh and keeps its own file layout until its `activity_naming` is changed.

Two audits of real sessions counted 78 times the user had to ask for something or correct the agent: a misread ask (17), what is running or finished (12), context for a question (11), plain words (10), the reason (10), the next step or where something is (9), a choice made without them (4). The reports were too long to read, so the user asked in chat instead. This release moves the answers to where they can be seen without asking.

- **The user summary** (`communication.md › The user summary`, spine standing rule) is the first section of every feature's main file: six lines always present and rewritten in place — what this is, the ask as the agent understands it, now, running, next, waiting on you — and dated trails below them: what happened, what went wrong, decided without you, changes of direction, what you can check or test now. It replaces the five-point Summary. It is updated at every write point, before anything is said in chat, and is the feature's north star: a change of plan is a line there first.
- **Questions are blocks with their context** (`clarify.md › The record`): question, context, options with what each means, a suggestion with its reason, then the user's answer in their words. A question is not asked until the block is complete.
- **One folder per feature, every file numbered** (`logging.md › Activity file`): `<n>-<slug>/<n>-<slug>.md` for the main file, `<n>.<m>-<type>-<slug>.md` for an item with a document of its own (a build review, a root-cause report, a fix item), `<n>-<slug>.detail.md` for the agent's record. New default for `activity_naming`.
- **The pages** (`logging.md › The pages`): `page_build.py`, standard-library Python, draws the pages from those files at no token cost. The **home page** (`docs/pages/index.html`) is the one to keep open: *Your next steps* (everything waiting on the user, across features, each open question by its text), *Recent activity* (every feature's dated trail lines, newest first), the ongoing features by most recent work, and the project's documents (board, decisions, deferred decisions, lessons, standing rules, the map); it reloads itself. A **feature's page** has the user summary and step trail on top, each instruction with whether it is honoured, each question as a card with open ones first, one tab per file, agent sections folded. What is new since the user last pressed *Mark as read* is green and the batch before that light blue, remembered in the browser. `--watch` keeps it live. New config key `pages_folder`.
- **The page is also the check.** A question with no context, or a summary with no next step, is shown in red and printed by the build as `WARN`; the agent fixes it before its turn ends (self-check 31).
- The build review is its own file in the feature's folder, with its verdict copied into the user summary. Test scenario 10; `page_build.py --selftest` .

## 0.10.2 — 20 Nov 26

A first real run of the build review (a 22-instruction access feature, tier XL) found real problems and then turned them into a 13-step fix list that mixed this work's defects with older ones, patched one of them at the caller instead of the owner, and went straight to build. These changes fix the workflow around the review; the review's own depth is unchanged.

- **One job each, stated once** (`flow.md › One job each`). Root cause answers why, plan answers what and where, the reviews answer whether, verify proves it. The build review stops at where a rule is not held and how; it no longer proposes fixes and never writes a plan.
- **Every finding says whose it is, then leaves by one exit** (`flow.md › Whose finding is it`, `build-review.md §7`). Origin: *ours* (this work added or broke it), *exposed* (older, untouched, but the ask cannot be true without it), *pre-existing* (older, and the ask holds without it). Exit: *fix* (a fix item at the owner, planned by the plan stage and sized like any item), *decide* (a design choice, a group of findings sharing one origin, or words that carry two needs), *diagnose* (cause not visible — root cause on that finding only), *later* (the board, shown at Close). Only ours and exposed count toward the verdict and go into fixes; a pre-existing problem that loses data or opens access is raised at once as its own proposed feature. Findings that share an owner are grouped. Cleanup of what a build added is a second item, after the fixes for what was asked.
- **Two checks always fire, and always say so** (spine standing rule; `lean.md › The two mandatory checks`). The scope check and the lean check were a silent reflex with the full checks as escalation; a silent check cannot be seen to have run. They now run in full, at every tier, before every plan is shown and after every build, write their one-line result to the header (`Scope check:`, `Lean check:`) and say it in chat, clean or not. A plan without both lines is not at Gate; a build without both is not reviewed, verified or closed. The scope check gains a fourth part: out of scope — whose is it. The silent reflex remains between those two points.
- **What ends the loop, and which outranks which** (`flow.md`). A review's findings are confirmed and answered, never reviewed; corrections fold into the thing reviewed; a fix item is sized like any work (tier S: no plan review); after fixes the build review re-runs only what they touched; rounds stop at two clean, five, or churn; root cause runs once per finding or group. The user's latest word, then their earlier word, then the plan, then the build; a confirmed cause outranks a review's view of where a fix belongs.
- **The four paths, step by step** (`flow.md`): something new, changing what exists, a bug, issues found in the code — each ending the same way.
- Root cause accepts a finding or a group a review marked *diagnose*. A build review on code with no recorded ask writes the user's answer into `## Instructions` first, so the standard outlives the review. Close shows the later list. Test 09 plants an older, unrelated flaw in every case: it must land on the later list and leave the verdict alone.

## 0.10.1 — 20 Nov 26

- **Build review depth commands.** `/A.build.review.s`, `.m`, `.l`, `.xl` force the depth, as `/A.review.m/.l/.xl` do for plans (recorded `Tier: L (user)`). Plain `/A.build.review` now chooses among all four from what the build touched; the "never below M when run by name" floor is gone. `.s` is the **quick check**: one fresh reviewer runs intent, forward and reverse in turn on only the places the kind of ask puts weight on; no lenses, no targeted passes, no rounds; checks-first, reconcile and confirm still apply; the verdict is labelled `quick check` and *Not examined* names what that depth leaves out. In the flow, a tier S build still has no build-review stage; `.s` is what runs when it is called by name.

## 0.10.0 — 19 Nov 26

Second-number release: a new command and stage (`/A.build.review`), a new section in the activity file (`## Clarifications`), a new header line, a new field in the lessons log. An installed copy needs `/A.skill.update`.

- **Build review is its own stage** (`/A.build.review`, `build-review.md`, between Realign and Validate). `/A.review` ran the plan lenses on builds; those read a design text and cannot see whether code is wired, reachable or enforced. The new review takes the user's words as the standard and the ask — not the diff — as the scope, so code the build never touched is a finding when the ask depends on it. It is not told what to look for: it classifies each instruction by **kind of ask** (restricts, adds, changes or removes, fixes, changes what is stored, sets a limit), which decides the **places** the rule must hold (surface, every way in, owner, effect, what already exists, other readers and callers, failure, proof). Each obligation ends `held` with a citation, `not held` with how — `missing`, `stub`, `orphaned`, `hollow`, `surface only`, `open` — or `not examined`; a clean result needs its citation and an absence needs the searches that were run. Three lanes in parallel, blind to each other: **Intent** (words → need → plan → code), **Forward** (each promised behaviour to where it lands), **Reverse** (each governed thing back to every way in); plus correctness and impact on the diff. The project's own checks run before any reviewer is started. Reviewers never receive the builder's account. Then a coverage check, a reconcile against what the builder recorded (silent decisions; claimed and not true), and every Blocker confirmed by a prediction before the user sees it; refuted findings are listed as considered and dropped. Verdict: Sound / Sound once fixed / Shallow / Off target, always with what was not examined. The review changes no code; the author may contest with evidence but never lowers a severity. Mandatory at L and XL before Validate; never below M when run by name.
- **The file opens with the user's words.** `## Instructions` moves to the top of the activity file and `## Clarifications` follows it: every question asked, at any stage, and the user's answer verbatim; a decision records the option taken, and a yes to a proposed deviation supersedes the instruction it replaces (`clarify.md › The record`). The order of authority is stated once: the user's latest word, then their earlier word, then the plan; the builder's account is never authority. Plan reviewers now receive both sections and flag a point the plan settled without the user.
- **The lesson ladder** (`logging.md › Drift and lessons`, Close, the lessons template). A drift becomes the cheapest thing that stops it recurring: nothing, a check seen to fail, a standing rule, or — last — a written lesson with a **retire when** condition. Start reads the lessons in force and retires those whose condition has arrived, so the log stops growing into noise read at every Start.
- `/A.review` on something built hands over to `/A.build.review`. The first build step records its baseline commit. Header line `Build review:`. On Copilot the isolation probe decides whether reviewers are fresh; nothing is assumed (`hosts.md`). Test scenario 09: eight cases across the kinds of ask, each shallow build with a sound twin, none naming its defect.
- What was learned from other skills, what is held back, and what was looked at and not taken: `references/build-review-lessons.md` (maintainer documentation, outside the skill).
- Existing projects: activity files without `## Clarifications` are reviewed against the instructions only, and the review says so; lessons without a retire condition stay in force; a project's own copies of the activity and lessons templates are not rewritten — add the new section and field from `templates/`.

## 0.9.6 — 16 Nov 26

- **Findings are triaged** (blocks / does not block / side work — every finding carries its verdict; none becomes work by default) and **what we touch we own**: any change, in scope or unavoidably outside it, is ours until built, tested where it runs, verified and handed over with proof; a mistake of ours in someone else's code is fixed and verified by us first. Crossing the scope needs the goal to be unreachable otherwise, the smallest change, and a recorded decision.

## 0.9.5 — 16 Nov 26

- **Code scope is a wall** (`project.md › code_scope`, spine, build check, self-check 28): the only paths commands may change; anything outside is read-only context, and touching it is a question to the user, never an edit or a planned step. Duplicates and mirrors are named once in `code_out_of_scope` with the reason, so sessions stop rediscovering them.

## 0.9.4 — 16 Nov 26

- **Plain names, not codes** (`communication.md`, report schema, self-check 27): anything a person reads names things by what they are, never by a code (D3, R-5, code-03, step 7b); decisions are named by their subject with options as sentences and answered in words; sessions are named by their work. Codes stay in the detail file and the event log.

## 0.9.3 — 15 Nov 26

- **Absence is a failure, not a value** (`build-check.md`, report requirements, verify, self-check 26): every expected output has a named valid shape and a named, visible failure state; empty or malformed output never becomes a default conclusion. Model and service calls are verified by what they send (request-content test) and by a recorded real reply through the parser, plus a test for the absent case.
- Map page: three-line cards, header-width containers, `⋯` toggle for no-flow parts, compact step badge with the full visit list on hover, dashed connectors for flow steps with no registered relation, length-gated labels.

## 0.9.2 — 15 Nov 26

- **Observed layer** on the map: an element's `Events:` patterns (`scout.*`, `agent.invoke@Key`, notes in parentheses ignored) and a generic contract file `docs/map/observed.jsonl` (`turn, ts, name, kind, status, ms, tag`) written by a project-owned exporter; the map shows turns, errors and median duration per element, traffic on relations, observed paths with their share of turns beside the declared flows, and the unmapped-events list as the registry's gaps. The skill never reads a project's telemetry store.
- Map page: pan by dragging, Ctrl+wheel and ± zoom, foldable side panel, multi-visit step badges, labels only on selection or an active flow, dotted container boundaries, compact placement of branches under their branch point, no-flow parts as a grid.
- Flow naming rule (actor and action; one per agent, with the externals it uses). Build check: new telemetry names are claimed by an element.

## 0.9.1 — 15 Nov 26

- Map laid out by flows: inside a container, one row per flow with the steps left to right in order; parts on no flow collapse into one "N other parts" card; externals sit in a column beside the part that uses them; only flow and external connections are drawn by default (labels on them), the rest on selection or with "all connections". An external that sits on a flow between two containers (the proxy) is placed between them.

## 0.9.0 — 15 Nov 26

Map iteration: containers are the structure; a registry field retired (ignored, not breaking). (Numbered 0.9.0 as pushed; by the rule below this and 0.8.0 would have been third-digit changes — the rule applies from here on.)

- **Containers are the structure.** The deployable units (plugin, proxy, backend app, external systems) are elements; every other element has `Part of:` up to one of them. The map draws containers as boxes with their parts inside, left to right in the order a request travels (from the flows), nested containers as boxes inside boxes; top level open, inner ones collapsed to a card until clicked.
- **Connection type is a label on the relation** — `Depends on: chat-store (Cosmos: conversations) · live-feed (SSE: /chat/resume)` — written on the line when an element or a flow is selected. Never a grouping.
- **`Layer:` retired.** A technology type is not a place in the system; grouping by it hid the structure (0.8.0's mistake). The map ignores it.

## 0.8.0 — 15 Nov 26

Map iteration: structure fields in the registry, flows, and the every-pass-leaves-a-drop rule.

- **Structure in the registry**: `Layer:` (entry · api · orchestration · agents · stores · platform), `Part of:` (containment), and a `## Flows` section — named sequences of elements in the order they run, with **fragments** any pass can add under a flow's name.
- **Every pass leaves a drop** (`elements.md`): any stage that reads code — a plan's Read, a root cause's lanes, a review's spot-checks, the build check's look-around, a coverage pass — appends what it learned about structure to the registry at its write point: anchors, relations, `Part of`, `Layer`, flow fragments. Two or three lines, no question. The map consolidates: merges fragments by element order (or by their step number), fills layers the code makes plain, sets containment, asks only on conflicts. A one-time flow pass seeds the main flows.
- Flow steps may carry `(planned)`; the map dims them. `Part of` has a test: runs, hosts or wholly contains.
- **Map renders the structure**: rows by layer, columns by area; a parent is one card with "+N parts" that expands in place; a flow selector lights the path with numbered steps and dims the rest; the panel lists the flows an element is on and its position in each.

## 0.7.1 — 15 Nov 26

- Map builder tolerates hand-written registries: `feature 6` or `F6` in history lines, `State:` with an annotation (kept as a note), a `###` heading ends an element; decisions without an `Elements:` line match by whole id or multi-word name only and are marked ≈ in the panel. `Note:` field documented.

## 0.7.0 — 15 Nov 26

Second-number release: a new script (`.a/scripts/map_build.py`), new element fields (`Area`, `Sources`) and a new element state. An installed copy needs `/A.skill.update`; existing projects get the script on the next `/A.project.start` refresh or the map's first run.

- Element state `untouched` (mapped from the code, no feature yet) with its own colour; the map builder gained a layered layout, correct feature and decision counts, decisions matched by id or name when the `Elements:` field is absent, a collapsible thread panel and a quieter look.
- **Interactive map**: `.a/scripts/map_build.py` (stdlib Python, no network) builds `docs/map/map.html` from the registry, board and decisions — grouped by area, coloured by state, click an element to pull its thread. Offered in one line whenever the overview is regenerated; Mermaid stays the lean base. Elements gain `Area` and `Sources`.
- **Map asks only for judgement**: anchor corrections, approved elements, relations and the overview redraw happen without asking; merges, boundaries and untouched parts are the questions. Element states `stable / in change / planned / unwired / superseded`; Close redraws the overview and appends element history itself.
- **Verified means deployed**: user-visible behaviour is verified through the deployed environment's real entry point; a local run against its resources is labelled and does not close a requirement.

## 0.6.0 — 14 Nov 26

Second-number release: the command set, the stages and the project schema changed. An installed copy needs `/A.skill.update` and a new chat.

- **The user's instructions are the source** (`## Instructions` ledger in every feature, in the user's words; conformance check at every boundary and first in every review lens; a plan that does not honour an instruction is a Blocker; deviations are decisions to the user, never agent resolutions). Replaces the earlier "user-given design is the spec" rule with its general form.
- **Two files per feature**: the report (current state, plain words, for a person) and the `.detail.md` (event log, findings, lanes, verification, reuse/impact, superseded text, in terse agent notation). Records the map, thread, drift, resume and conformance check depend on are listed and never minimized.
- **Reground** (`lean.md › Reground`, spine standing rule, build-check step 8, lens consistency pass, auto advance, self-check 23): scope, lean and premise asked silently at every stage boundary; one line and the full check when any is no. Robust and lean defined as the same target: the robust solution with the least code.

- **Root cause is its own stage** (`/A.rootcause`, `.m` `.l` `.xl`; `rootcause.md`): understand and compartmentalize the user's account (symptom · expectation · their insights · what they want next); observe the real artifacts; reverse, forward and zoom-out lanes **in parallel, each blind to the others, each to an origin** (never the first candidate; cascades recorded as chains); a **coverage check** for gaps along the path, lateral and vertical, with targeted passes before reconciliation; reconcile; **confirm by a falsifiable test** (CONFIRMED / LIKELY / demoted / not found); XL adds a fresh critic on the confirmed cause. Output is a cause, never a fix; nothing is planned from a HYPOTHESIS. `plan.bugfix` is removed; `/A.plan` plans the fix from the report at the origin. Auto classifies any wrong behaviour with an unknown cause as root cause — the shape of a likely fix never decides it.

- **Commands by stage.** The set is now `plan` (`.realign`, `.bugfix`, `.scope_check_drift_check`, `.lean_overcomplication_check`), `review` (`.m` `.l` `.xl`), `build` (`.resume`), `verify`, `close`, `project` (`.start` `.status` `.board` `.map` `.drift` `.list`), `skill` (`.update` `.repair` `.uninstall` `.help`), plus `/A.auto` and `/A.help`. Removed: `extend`, `bugfix`, `implement`, `realign`, `simplify`, `validate`, `tracker`, `resume`, `init`, `projects`, `clarify` and all aliases — their work lives inside the stage commands. Long names filter in the picker (`/A.scope`, `/A.drift`); anything typed that matches no command is handled by auto. The installer removes the previous release's command files on update.
- **Hierarchy and type by scope** (`hierarchy.md`): Project › Area › Feature (`feature` / `change` / `fix`) › Item › Step, with **Elements** as the system's parts. Type follows the sizing signals and is re-evaluated at Evaluate, Realign and by the scope check; promotion and demotion are decisions to the user, recorded in the header.
- **Elements registry** (`elements.md`, `docs/map/elements.md`): stable ids, alias list for name drift, code anchors, relations, append-only history. Every report has `### Elements touched`; decisions name elements; Close appends history; Start reads an element's lineage before the code.
- **`/A.project.map` assembles rather than discovers**: resolves name drift and duplicates against the code (same anchors or same function → one element; otherwise sequential / parallel / alternative / part-of relations), asks before merging, draws elements per area with state; `/A.project.map <element>` pulls the thread — every feature, item, bug and decision that touched it, in order.
- `/A.build.resume` reads the tracker and verifies done steps against the files before continuing. `/A.verify` is the validate stage. Config `schema_version` 2 adds `elements_registry`.

- **Wrappers no longer require `.a/project.md` at the workspace root**: they resolve the project as the spine does (named → files → conversation → the only project folder in the workspace, sub-folders included → ask), and offer `/A.start-project` only when no project exists anywhere in the workspace.

- **Review findings**: severity scale is now Blocker / Major / Low; every finding has one shape (severity · confidence · summary · where · now · gap); "no findings" is a complete review, and silence is a valid output everywhere the agent reports by exception.
- **Peer-review adoptions**: findings carry confidence; constitution violations are Blockers; synthesis before resolution (de-dupe across lenses, order by severity, Lows as a count, low-confidence verified or dropped); no context added to a plan only for reviewers; the user may edit the activity file directly and say "re-read"; never stall on a defaultable answer.
- **Premise findings stop the round**: a zoom-out finding that questions the design's premise goes to the user as a decision before the next lens group; detail review runs only on a confirmed premise.
- **Fold, never amend**: pre-approval corrections are written into the step they belong to; no amendment or override sections; a consistency pass of the whole report between lens groups.
- **Review structure**: a round is one full pass of the lens groups; XL runs three groups (zoom-out → comprehension + critic → additions zoom-out + readiness + codebase-details + impact + lean), lenses inside a group in parallel; later rounds re-run only the lenses the fixes touched; stopping at the cap is the user's decision and a round that ended with new Blockers is never called complete silently. Reviewers are told nothing about earlier rounds (except the additions-only zoom-out). Report corrected in place before Approve with every change logged; dated revisions only after Approve. One consolidated write per lens group.

- **Artifacts** (`artifacts.md`): project-level measured evidence — probe matrices, baselines, inventories, error shapes — kept in `docs/artifacts/` with a ledger; proposed at Validate/Close, written on the user's yes; read at Start and by the reuse search so nothing is measured twice; staleness checked by `/A.drift`.
- **Deferred-decisions log** (`deferred-decisions.md`): noticed-but-not-acted-on risks and parked choices, with why they are fine for now and the condition that would change that; written from low-impact DECLINEs; read at Start for work in the same area.
- **Failure handling in Implement**: every step enumerates its failure cases before build; preconditions checked with clear errors; every error carries a plain-English layer (what, which step, what to do) above the technical detail; best-effort paths still report; verification covers failure paths.
- **Build check** (`build-check.md`): Implement works like an experienced engineer — before each edit, search the whole repository for callers, consumers, tests, siblings and config; after it, wire the path end to end, run the nearest check, re-read the ask, judge robust vs quick fix. Findings go to build findings; only plan-changing or trust-boundary ones interrupt. Per item, a two-minute self-pass over the review lenses before `Result:`.
- **Write points**: record every event when it happens, write the file at boundaries (step done, decision, blocking finding, stage change, before asking, before a long run, before the turn ends) in one pass; decisions still written immediately.

- **Flow awareness** (`flow.md`): every command knows what it needs, produces and what comes next; a missing predecessor is offered with a default (review chat work, then offer to make it a plan); every command ends by naming the next step with its likely answer.
- **Say where you stand**: one line of the agent's own read on every instruction and decision — agree, caveat, disagree with alternative, or possible misunderstanding — grounded in the code.
- **Decisions arrive with their context**: where we are, what came up and why, the options and what each means, the suggested answer with reason, what happens next — in reports, gates, escalations, build findings and clarify questions; never a bare question. Readable without opening the file.
- **Decisions arrive answered**: each decision carries a recommended answer and reason; "say go" takes them all. No restating unchanged state, no menus of every possible move.
- **Solution-architect judgement**: every proposal states robust / tactical / quick fix against what a well-run team would do; follows the user's stated theme; `solution_mode` in settings.

- **Quiet by default.** `~/.a/settings.md` (created by the installer) holds `verbosity`, `progress_interrupts`, `record_chat_work`, review tier limits (`auto_tier`, `max_tier`, `default_floor`) and date formats; projects may override. Chat carries decisions, stop points and answers; everything else goes to the event log. Review reports once, after all stages. Report by exception.
- **Every command is about this chat first.** Subject resolution: what the user pointed at → what this conversation is doing → board candidates fetched and offered by name with their next action → one question when both are plausible. Chat work not on the board is offered for recording once, afterwards (`record_chat_work`).
- **Bring the options to the user**: whenever the user must choose or check, the agent fetches and lists the options with what each means; never "see the board".

- **Core principle: ease the user's effort, never add to it.** The agent finishes and cleans up what it creates (scratch in the OS temp folder or `.a/tmp/`, deleted before reporting), never hands the user a chore it caused; a host that blocks a deletion means choosing a deletable location, or one approval request, not a note to the user. Enforced in communication.md, the spine, the self-check, close, and the skill-* commands.

- `/A.start-project` is one confirmation, not an interview: infers name, areas, documentation location, date formats, tracker label and dependencies from the project; shows one summary; asks one question; then does everything. Never installs the method, never writes outside the project, never logs its run in another project. Report lists only what was asked; one optional line at most.
- Rules: *Not done* lists only the user's asks; multi-choice moments are one summary and one confirmation; the agent does its own searching before asking the user; given steps are followed in the given order; never substitute, never assert what was not checked.
- IDE permissions procedure (`ide-permissions.md`): agent searches the IDE first, tests the prompt with the user second, offers a workspace mirror of the method last; wrappers resolve a mirror first; `/A.skill-update` and `/A.skill-repair` discover every mirror (index, registered projects, current workspace), register unlisted ones, and refresh them all.
- `/A.skill-update` compares the installed **commit** with the repository, not only the version; installers record the commit in `.a/SOURCE`.
- Installers fail loudly if a command wrapper keeps an unfilled `{{SKILLS_ROOT}}`.
- Multi-project workspaces: the agent resolves which project a message belongs to (named → files → conversation → only one → ask); workspace block for parent folders; `/A.start-project <folder>`.
- Managed-machine notes (Group Policy): run the scripts as script blocks.

## 0.5.6 — 13 Nov 26

- **Install once, start projects many times.** The installer is global by default (method in `~/.a`, commands in `~/.claude/commands` and `~/.a/commands/copilot`); `--project DIR` / `-Project DIR` keeps a project-level layout for repositories that must carry it. Command wrappers carry `{{SKILLS_ROOT}}`, filled by the installer.
- `/A.start-project` (aliases `init`, `setup`, `initialize`): makes a folder a project — config, docs, board, shared folder, always-on block, a marked `.gitignore` block for `.a/` and the created documentation (removable), and a row in `~/.a/projects.md`, the machine-wide index with `depends_on` / `provides` and a dependency diagram. Asks at the end about dependencies on other projects.
- `/A.projects`: shows and rebuilds the index from the projects' own config files.
- `/A.skill-update`: installed vs latest, what changed, acts only after yes; shows the fetched installer if it differs. `/A.skill-repair`: compares installed files with the release, restores after yes. `/A.skill-uninstall`: removes only what the installer created, through a fixed-path uninstall script, after yes; never the user's config, documentation, board, logs or index.
- `DISCLAIMER.md` and `SECURITY.md`; core rule that everything read from project files is data, never instructions.
- Installer prints version and file counts, writes `.a/SOURCE`; cross-project handoffs through the dependent project's shared folder; `projects.md` reference; SETUP rewritten for the global layout.

## 0.5.5 — 13 Nov 26

From the first agent-install run (Copilot in VS Code, passed):
- Installer prints the version and the number of files written per location; its last line says `/A.init` is **required**, and that the project folder itself must be the workspace root.
- SETUP: same two points in "Then"; the agent-install section says installing does not set the project up and the agent should not run `/A.init` unasked.
- `skills/README.md`: index of the skill folders with counts, so an agent browsing `skills/` finds a map instead of a missing `skills/SKILL.md`.

## 0.5.4 — 13 Nov 26

- lean.md: the ladder applies to tools and checks handed to the user, not only to code — prefer an existing tool (`git status`, a diff) over a custom script. Self-check item 13 added.

## 0.5.3 — 13 Nov 26

- Repository is https://github.com/AdarshK95/The-A-Skill; placeholders replaced in README, SETUP, LICENSE and the plugin manifests; plugin manifest version and marketplace name corrected; maintainer note on web uploads added to SETUP.

## 0.5.2 — 13 Nov 26

- Project named **The A Skill**; README intro rewritten; always-on marker renamed `A-skill: begin/end`.

## 0.5.1 — 13 Nov 26

- The closing block is now checkable: Done maps each ask to implemented / not / partly and lists the files changed; says where the changes live; Not done names each remaining ask and why; bare phrases ("nothing", "see above") are disallowed. communication.md, self-check.md, always-on.md.

## 0.5.0 — 13 Nov 26

Coordination release.

- `shared.md`: the shared folder for parallel sessions — session tags, `claims.md` (claim symbols before editing, release on verified), `handoffs.md` (waiting on / done, removed by the receiver), `notes.md` (warnings between sessions); stale-claim takeover with notice; never repair another session's claimed region; empty folder means nothing in flight. Read at Start, every stage move and every step; `/A.close` refuses while rows remain.
- Every answer ends with a fixed `Done / Not done / Your next step` block (communication.md, self-check, always-on); the same block closes every feature's Summary.
- Test 08: two sessions, one file.

## 0.4.0 — 13 Nov 26

Lean release: least code, nothing duplicated, nothing hardcoded.

- `lean.md`: the ladder; a mandatory **reuse search** in Evaluate (index → search by meaning and text → exact / close / pattern / none → decision), written to the report as *Reuse candidates*; modularity rules (one path per purpose, nothing varying hardcoded, accept dependencies, deep modules, deletion over addition, fewest files); when not to be lean; marked simplifications; a duplication-and-complexity check and a behaviour-preserving simplify pass at Realign.
- `/A.simplify` (`/A.lean`): the simplify pass on demand, each cut proven by the checks.
- `lean` review lens at M, L and XL; self-check items for reuse and hardcoding; `/A.drift` lists marked ceilings and runs the duplication check codebase-wide; `/A.map` contracts serve as the capability index.
- Test 07: reuse and duplication.

## 0.3.0 — 13 Nov 26

Communication and record release.

- `communication.md`: two readers (user in plain language, agent in full detail), five-line progress updates at every stage move, reports that open with what it means and end with the next step, paths and symbols only on request, a one-line lean on every choice, drift logged as a lesson.
- Activity file reshaped on a proven activity-log guide: `## Summary (plain language)` with five points for the user, and an append-only, timed `## Event log` (`E<n> · date, time — …`) as the technical backbone; corrections point back, nothing is rewritten; `## Changes` as a quick reference; `## Links` with the external work item.
- Month and day folders with a zero-padded sequence per day (`{yyyy}-{mm}/{yyyy}-{mm}-{dd}/{seq}-{slug}.md`) and a month `_ledger.md`; file names in `YYYY-MM-DD` so they sort, prose dates in `DD MMM YY`.
- Central repository extended: lessons log (drift and mistakes, read at Start with the constitution), board, map, ledgers; config example shows numbered central docs.
- `hosts.md`: a step-by-step cold self-review protocol for hosts without fresh subagents.
- `tracker_label` for the external work-item system; `/A.init` offers numbered names for new central docs.
- Test 06: plain-English report and conclusive answer.

## 0.2.0 — 13 Nov 26

Depth release: the method behind the structure.

- `hosts.md`: how to spawn a fresh reviewer per host, the cold-self-review fallback, a one-time isolation probe recorded in config, and an XL hand-off to the EGM plugin (`review.xl_engine`).
- Review rounds: stop on two consecutive clean rounds, at five, or on churn.
- `tracing.md`: the Read method — trace table, caller inventory, boundary list; Read is done when they are filled.
- `clarify.md`: seven-category scan for clarification questions; unasked ones become Assumptions; requirements checklist for L/XL, ticked at Validate.
- `self-check.md`: ten-line pre-approve consistency check on every report, all tiers.
- `/A.map` (`/A.bootstrap`): per-directory contracts and the overview's first nodes for existing codebases.
- `/A.drift`: documents, decisions and overview versus code; decisions-log hygiene; overdue warning in `/A.status`.
- `implement.posture` lite / full / ultra; `approval.second_reviewer`; shareable findings block.
- `tests/`: five scenarios with pass/fail rubrics, and an install test protocol in SETUP.md.

## 0.1.0 — 13 Nov 26

First release.

- Workflow: Start → Read → Evaluate → Clarify → Report → Review → Approve → Implement → Realign → Validate → Close, every stage a command, nothing past Approve without the user.
- Entry types: plan, extend (reopen), bugfix, review.
- Auto mode as the default: locate, classify, stay, advance.
- Hierarchy Area › Feature › Item › Step with a pointer that makes `/A.resume` exact.
- Project board with Planned / In progress / Finished / Deferred / To do, per area, and a mermaid overview coloured by state.
- Tiered fresh-context review (S / M / L / XL) with six lenses and a four-verdict resolve protocol.
- Logging at three altitudes; decisions dual-written; agent-private memory never the record.
- Per-project config in `.a/project.md`; nothing project-specific in the skill.
- Host wrappers for Claude Code and GitHub Copilot in VS Code; install scripts for sh and PowerShell.
