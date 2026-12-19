# The A Skill

Plan before you build, prove it is done, and say what wasn't checked.

I built this Claude Code plugin to help developers design, build, and ship reliable, bug-free code while keeping LLM hallucinations and careless mistakes out of the way. It runs in auto mode by default, picking the right phase for you so you don't have to keep steering commands by hand. When there's an open decision, it doesn't guess or quietly assume things: it puts the options on the table and asks for your take. Every skill loads on demand too, so your context window stays clean.

The A Skill is always evolving, borrowing the best ideas from across the AI dev world: Google's Elephant-Goldfish model, Anthropic's AI-native SDLC playbook and official Claude plugins, Andrej Karpathy's skills, Affaan's ECC (Anthropic hackathon winner), Matt Pocock's skills, Spec Kit, Superpowers, YRFX AI-native SDLC, the Compound Engineering plugin, Humanizer, and more. The whole point is a near-zero-touch yet thorough AI-assisted workflow, so your time goes into designing, evolving, and shipping real product work instead of grinding through routine, menial tasks.

## The main flow

```mermaid
block-beta
  columns 27

  TOP[" "]:27
  RC["Rootcause<br/>/a:rootcause"]:3 space PLAN["Plan<br/>/a:plan"]:3 space REV["Review<br/>/a:review"]:3 space BLD["Build<br/>/a:build"]:3 space VER["Verify<br/>/a:verify<br/>(optional)"]:3 space CMT["Commit<br/>/a:commit<br/>(adjacent)"]:3 space CLS["Close<br/>/a:close<br/>(optional)"]:3
  space:27
  LNSU["Leave No Stone<br/>Unturned<br/>(comprehensive)"]:3 space:9 BR["Build Review<br/>/a:build-review<br/>(auto at end)"]:3 space:5 CPR["Commit PR<br/>/a:commit-pr"]:3 space:4
  space:27
  space:20 CTR["Commit Triage<br/>/a:commit-triage"]:3 space:4
  space:27
  space:20 CLT["Commit Live Test<br/>/a:commit-live-test"]:3 space:4

  RC --> PLAN
  PLAN --> REV
  REV --> BLD
  BLD --> VER
  VER --> CMT
  CMT --> CLS
  RC --> LNSU
  BLD --> BR
  CMT --> CPR
  CPR --> CTR
  CTR --> CLT

  classDef pad fill:transparent,stroke:none
  classDef main stroke-width:2px
  classDef opt stroke-dasharray:5 5
  classDef sub stroke-dasharray:3 3

  class TOP pad
  class RC,PLAN,REV,BLD,CMT main
  class VER,CLS opt
  class LNSU,BR,CPR,CTR,CLT sub
```

After a clean build review the work is **considered closed** (Phase Review_ok, not marked Closed). The agent suggests a manual check and asks you to report any issue; `/a:verify` and `/a:close` are your optional choice. For 72 hours `/a:resume` and `/a:status` list it under "Considered closed", below the project's open work.

1. **Rootcause** (`/a:rootcause`): something is broken and the cause is not known. Finds the cause with evidence; changes no code, plans no fix. For a deep, comprehensive audit across a folder or the whole project, use its variant `/a:rootcause-leave-no-stone-unturned`.
2. **Plan** (`/a:plan`): you want something new or changed, or a confirmed cause needs its fix. Writes the plan (Task, Guardrails, Done) and stops for your approval.
3. **Review** (`/a:review`): a fresh-context reviewer checks the plan before you approve it.
4. **Build** (`/a:build`): typing it is your approval. Freezes the plan's goal and Done lines, builds one checked step at a time, then runs the build review (`/a:build-review`) automatically at the end.
5. **Verify** (`/a:verify`, optional): you run it. Checks the build followed the plan and your intent.
6. **Commit** (`/a:commit`, adjacent): runs the commit-and-review loop when you're ready to ship — push, open or reuse the PR (`/a:commit-pr`), wait for Copilot's review, triage each comment (`/a:commit-triage`), and after merge verify the change live on dev (`/a:commit-live-test`).
7. **Close** (`/a:close`, optional): confirms every check, takes the lesson, closes the work.

Every stage ends in a hard stop. The agent never starts the next stage itself; it may suggest it, and only you move the work on. A message with no command is routed by the rules in `hooks/session.md`: answer, small change, plan first, or find the cause.

## What makes The A Skill different

Most AI coding skills are just big prompt files that burn your context window and only show you what the model misunderstood *after* it has already edited ten files. The A Skill pairs lightweight on-demand skills with deterministic local hooks so you stay in control from the first second:

- **See what the agent understood before it acts (`a:breakdown`) — built for voice input and long brain-dumps:** dictate a prompt, or drop a long, messy message with several asks, and a zero-token hook notices on its own. Before any work, the agent prints a short labelled block: `Task` (what kind of job), `Sub-tasks` (how it split your request, in your words), `Read as` (every informal or misheard word and what it took it to mean) and `Next`. If it got something wrong, you stop or correct it right there, instead of finding out after the work is done. Short prompts are never interrupted, and every message you type gets a short Plan line below (`hooks/plan.md`), so you see what it will do before it does it. A message you send while the agent is working is sorted against that work (a correction, an addition, a quick question, a side task, or a separate feature with three choices for how to run it), shown in its own `Mid-run message` block and written to the feature file's Tasks list, so the running work is finished and never silently dropped.
- **Zero-token hooks for routine commands & guardrails:** `/a:status`, `/a:resume`, `/a:help`, context-window alerts (60 / 80 / 90 / 95%), per-turn cost & token summaries, and the GitHub update check (one background lookup at every session start) all run in local bash hooks — instant answers, zero model calls, zero wasted tokens.
- **Context stays lean even on big codebases:** Skills load strictly on demand. Code files over 100 lines automatically get a top-of-file **Contents** block of definitions (verified byte-identical outside the block) so the agent jumps straight to the symbol it needs instead of reading whole files. Subagents follow the **A-OUT** report contract, writing structured reports to disk so the main chat only reads the lines that matter.
- **Effortless `/clear` and cross-project continuity:** When context fills up, `/a:prepare-clear` saves clean state and the next fresh session automatically finds and offers your latest open work across projects — stripping stale `[live ...]` process notes and warning you if the saved state is older than the work.
- **Built-in runaway protection:** `monitor.sh` warns you automatically on 5 identical tool calls in a row, >20 edited files, unchanged whole-file re-reads, and $5 / $10 / $50 cost milestones.
- **Learns from your corrections automatically:** When you correct the agent, lightweight background hooks notice recurring friction and turn it into reusable instincts in `instincts.md`, so you stop repeating the same preferences every session.
- **Full shipping & audit loops included:** `/a:commit` handles branch-rule validation, PRs, background waiting for Copilot review, deep root-cause triage of every comment (`/a:commit-triage`), and post-merge read-only live testing on dev (`/a:commit-live-test`, never production). When you need a deep audit, `/a:rootcause-leave-no-stone-unturned` maps hotspots with zero-token scripts first, shows scope and cost before spending a cent, and uses a fresh verifier to try to refute every finding before reporting it.
- **Hard stops, and "done" has to be proven:** every stage ends in a stop and only you move the work on. Plans get an independent review before you approve them, and finished work is labelled built, verified or accepted, never just "done". A bug fix shows the check failing before and passing after.
- **Effort that fits the task:** a small exact change just happens, a small change across a few files takes a quick lane with a short plan in the reply, and a new feature gets a full plan. A bug gets its cause found first, with no code changed.
- **Honest by rule:** every claim has to trace to something the agent actually read or ran in the session, otherwise it says "not verified". Errors and fallbacks are never swallowed. Every reply ends with the same short summary: what you must decide, what was decided for you, what is done, what is not, and what is next.
- **Safe, optional self-updates:** when a newer version exists, the agent pauses your first request once and asks: Yes, No, Don't ask me again (auto-update always, never update, or keep asking), or Snooze for 4 weeks. "Newer" means the copy that actually runs is behind GitHub (a clone you registered as a folder is compared by its own commit, a plugin-manager copy by its record), so an up-to-date install never asks; a check that cannot finish (offline, no access, a timeout) shows nothing and writes the reason to `~/.claude/a-skill/update-check.log`. Your choice lives in one line you can edit, `~/.claude/a-skill/update-preference`. Updates happen only before work starts, never in the middle of it, and touch only the plugin, never your project.
- **One master skill instead of a pile of competing ones:** many skills are written by many people for different scopes, and dropping them in as they are makes them fight over the same task. The skill extractor (`/a:extractor`) studies a skill you give it, works out its goal, method and taste, weighs it against The A Skill, and asks what you want from it before anything is added. What it adds lives in its own folder that updates never touch, so The A Skill works fine without it.
- **Only the checks a change needs, never the whole suite by default:** a small change used to start the project's whole test run, which cost time and tokens and proved nothing about a change no test looks at. Now a project groups its own checks into buckets under `checks:` in `.a/project.md`, named for the part of the product they protect (the agent proposes them from your product and you confirm; none are built in), with one `full check` that runs everything. After a change the agent runs only the buckets that cover it, runs nothing when no test reads what changed (and says so), and always says what ran and what did not. The whole rule is one on-demand file, `skills/docs/checks.md`, which also records why it exists and when to realign it (cut it back) if it ever grows complicated.

## Auto skills (nobody types these)

The A Skill itself is an always-on auto skill that picks the right phase for the job. You can still call any skill manually whenever you want, while the ones below kick in automatically at the right moment through hooks or the agent — you never need to run them yourself.

| Skill | Starts when | Does |
| --- | --- | --- |
| `a:breakdown` | the breakdown hook flags a big or messy message (size or pattern, no model call), one message holds several separate asks, or a message arrives while work runs or is still open | splits the request into its goal, numbered requirements in build order, assumptions and questions with defaults, orders the separate goals quickest to biggest and starts the first (it stops only if a question blocks it). Always opens with a labelled block in a code fence that you can stop on: Task (new major task, continuation, subtask or side task), Sub-tasks (the count, then one numbered line per ask), Read as (each informal term and what it was taken to mean), and Next (continuing, or breaking this down); below it, outside the box, the Plan line. You can also type `/a:breakdown` |
| `a:build-review` | the last step of every `/a:build` | checks the build is complete as planned, the tests were done and Done is met. You can also run `/a:build-review` by hand |
| `a:docs` | before any skill creates, reads or updates the project records | where the records live (feature file, board, ledger, decisions, lessons), their shape, and when to write them |
| `a:report` | before a subagent or a script whose output the agent will read | report file or direct answer, and how to read a report without reading it whole |
| `a:context` | at session start and before a hand-off or a slow run | how to keep the conversation lean |

## Manual skills (you type these)

### Stage commands, in the order you use them

| Command | Does |
| --- | --- |
| `/a:rootcause` | find the cause before planning a fix |
| `/a:plan` | plan, with a Task / Guardrails / Done head, then stop for approval |
| `/a:review` | fresh-context reviewer checks the plan, before approval |
| `/a:build` | approve the plan (this freezes its goal and Done lines), build it one checked step at a time, and end with its build review |
| `/a:verify` | optional, you run it: checks the build followed the plan and your intent |
| `/a:close` | when you say "close", "verified" or "skip verification and close": take the lesson, mark it Closed |

### Keeping track of the work

| Command | Does |
| --- | --- |
| `/a:status` | the board, or one work (`/a:status <number>`), printed by a hook with no model call and a `Continue <path>` line to paste after `/clear`; any other wording goes to the model |
| `/a:help` | the workflow and every command with one line each, printed by a hook with no model call |
| `/a:resume` | the open work of each project, one row each, with a `Continue <path>` line; `/a:resume <phase> <feature words>` starts that phase on the matching work. `/a:resume-open-feature-list [name part]` lists every open work of one project |
| `/a:prepare-clear` | before `/clear` (suggested at 80 percent of the context, ordered at 95): brings the work file up to date and marks it waiting for the next session |
| `/a:handoff` | the prepare-clear steps, then the path and a starter prompt for another session or person |
| `/a:skill-update` | check whether a newer release of The A Skill exists and, only on your yes, update the plugin (never your project). A `SessionStart` hook (`hooks/update-check.sh`, with `hooks/update-lib.sh`) also checks GitHub in the background at every session start (never waited for; a failed one is simply tried again at the next start, and only the log, `~/.claude/a-skill/update-check.log`, says why). When an update is available the agent asks once (Yes, No, Don't ask me again, Snooze for 4 weeks); the saved choice is the one line in `~/.claude/a-skill/update-preference` (`ask`, `auto`, `never` or `snooze-until yyyy-mm-dd`), which you can edit any time |
| `/a:extractor` | add a skill someone else wrote (its name, a SKILL.md, a folder, a link or pasted text): it works out what the skill is for and how it works, weighs it against the A Skill, reports collisions and whether it is safe to use as is, and on your yes installs it as an add-on, unchanged or adapted, into `~/.a-skill/extensions/` (outside the plugin, so updates never touch it). `/a:extractor list`, `off <name>`, `on <name>`. A `SessionStart` hook (`hooks/extensions.sh`) tells the model one line per add-on that is on, and the model reads its file only when its moment comes |

### Commit loop (runs only when you type it)

Settings per project: a `commit:` block in `.a/project.md`, or a `## Commit` section in the project's or your global `~/.claude/CLAUDE.md`; the project wins. Keys and defaults: `skills/commit/settings.md`. The steps below are in the order the loop runs them; `/a:commit` runs the first four for you.

| Command | Does |
| --- | --- |
| `/a:commit-push` | commit the session's files and push; asks the branch when you named none, checks its name against the rules before the push, never pushes to a protected branch, leaves secret files out |
| `/a:commit-pr` | open the pull request, or reuse the open one, and ask Copilot to review the new commit |
| `/a:commit-wait` | wait for the review in the background (no waiting in the chat); the agent is woken when it lands, times out or fails |
| `/a:commit-triage` | judge each Copilot comment against the code; one section per issue in Copilot's order, headed with Copilot's severity and title, the scope (this commit, ours, not ours) and the size (Quick fix, Medium, Major refactor): the issue and its root cause (traced three levels up, down and across), how users feel it, the robust fix, an end-to-end test, the experience after, and a recommendation; stops for your answer |
| `/a:commit` | the whole loop in one: commit and push to a branch that passes the repository rules, open or reuse the pull request, wait in the background for Copilot's review, triage it, fix your way (quick fix or with a plan), repeat until the review is clean or you say "ship as is" (open items go to the board under To do › Copilot review) |
| `/a:commit-live-test` | type it after you merge: checks the change has landed on dev (the pipeline for the merge commit plus a version URL on dev as the standard; otherwise the agent works out how, and says so), never production, then tests what was built live, vertically and horizontally, read-only; each failure triaged to its root cause and sized like a Copilot issue; stops for your answer |
### Whole-project review (one dormant skill: runs only when you type it, read-only)

`/a:rootcause-leave-no-stone-unturned [path ...] [--focus "<issue>"] [--only defects|simplify] [--exclude <regex>] [--depth S|M|L|XL] [--resume] [--auto] [--emit-docs] [--out <dir>]`

Aim it so it does not run on the whole project: give one or more folders (`src/billing`), say what you are chasing (`--focus "refunds are applied twice"`), or both. Folders limit what is mapped, carded and hunted; the focus ranks the components that mention it first, tells every finder to look at it first, and adds an "Answer to your focus" section to the report. `--only simplify` skips the defect hunt, `--only defects` skips the simplification pass.

| Phase | Does | Why it helps |
| --- | --- | --- |
| 1 Map | Scripts (no model tokens) list files, hotspots and import edges and rank components by risk; writes a 60-line project card; proposes scope and cost, then **stops** (`--auto` skips; `--resume` continues). | You see what the project is and where the risk is before any money is spent. |
| 2 Cards | A 40-line card only for the riskiest components, each ending in the 3 to 6 checks that matter; cards are compared with each other and the map. Unchanged components reuse their card. | Documents are working memory, written where they pay off; mismatches between parts surface here. |
| 3 Hunt | Blind finders work from each card's checks; maintainability findings come as themes (bloat, duplication, dead weight, over-engineering, inconsistent patterns). | Looks for bugs with context instead of file by file. |
| 4 Verify and report | A fresh verifier tries to refute every finding; dedup by root cause; one report, every Critical and High finding plus at most 10 others and 5 themes, coverage first; tree check proves nothing changed. **Hard stop.** | Few findings, each with evidence; simplification as a sized, ordered roadmap. |
| 5 Emit docs | Only with `--emit-docs`: readable project and component references written from the cards. | Full reference documents when you want them, not by default. |

Writes only under `_docs/review/` (or `--out <dir>`); fixes nothing. Details: `skills/rootcause-leave-no-stone-unturned/`.

### Skill extractor (`/a:extractor`)

`/a:extractor` brings in someone else's skill without copying it blindly. Why it exists: skills are written by many people for different scopes and tasks, and when several of them are installed side by side they compete for the same work and make it worse. The aim is one master skill, The A Skill, with add-ons on top of it.

What it does, in order:
1. Read the skill you give it and work out its crux: what it is for, how it helps, what it actually does.
2. Compare it with The A Skill and note where they overlap, conflict or over-complicate.
3. Ask you what you want from it before it builds anything.
4. Report what it does, how it works, where it would collide with The A Skill, whether it is safe to bring in as it is, and how to bring it in safely.
5. On your yes, install it as an add-on: unchanged when nothing collides, otherwise adapted to your workflow.

Add-ons live in one central folder outside the plugin, so an update to The A Skill never changes or removes them. Each session the model sees one line per add-on and opens the full file only when it is needed. An add-on never adds, replaces or skips an A Skill stage.

Type `/a:extractor` with a skill's name (it finds the official source on the web and fetches it), a skill folder, a SKILL.md, a link or pasted text; `/a:extractor list`, `off <name>` and `on <name>` manage what is installed. Add-ons live in `~/.a-skill/extensions/` (one line each in its `index.md`); removing one is by hand: delete its folder and its line. Once the installer has added its rules (re-run it after updating), installing, turning off and turning on are meant to ask no permission; check this the first time you install one.

## Try it

Full out-of-the-box support (including the automated hooks and status line) is currently built for **Claude Code** — if you use another IDE or AI coding tool, the skills themselves still work there too (see [Using it in other IDEs and AI coding tools](#using-it-in-other-ides-and-ai-coding-tools) below).

The plugin is not published in the official Claude Code plugin list, so installing it from there does not work. Install it by hand: clone the repository, then run the installer. The installer registers the clone as the marketplace `a-skill`, installs the plugin `a`, and sets up the status line (context and cost on screen; it also feeds the context warnings at 60, 80, 90 and 95 percent) and `~/.a-skill/patterns-path`, which tells the skills where the failure-pattern list is. It needs the `claude` command on your PATH.

### Windows

PowerShell, with Git for Windows (it provides the bash the hooks use):

```
git clone https://github.com/AdarshK95/The-A-Skill.git
cd The-A-Skill
powershell -File .\install.ps1
```

`install.ps1` shows a menu (arrows move, space ticks, Enter installs). To install only the status line later: `powershell -File .\install-statusline.ps1`.

### Mac (and Linux)

```
git clone https://github.com/AdarshK95/The-A-Skill.git
cd The-A-Skill
bash install.sh
```

Options: `bash install.sh --targets statusline`, `--dry-run`, `--uninstall`, `--force` (replace a status line that is not ours). Optional check, after the install:

```
bash tests/mac-smoke.sh
```

Every line should say OK.

### After either install

Start a new chat (in VS Code also reload the window). The commands appear as `/a:plan`, `/a:build` and so on. To check the install, type `/a:status` and `/a:resume`: both should answer with no error lines. Updates happen by themselves by default (see "Updates" under how a session runs; set `ask` or `never` in `~/.claude/a-skill/update-preference` to change that). To update by hand, run `git pull` in the clone and the installer again, or type `/a:skill-update`.

On a Mac nothing else is needed: the hooks run on the bash 3.2 and BSD tools the system ships (`tests/portable-lint.sh` fails the change that adds a bash 4 feature or a GNU-only option; `hooks/portable.sh` holds the few forms that differ). `install.sh` edits `settings.json` with `perl` (on every Mac); `python3` is needed only by `skills/context/bg.py`. Known differences on a Mac: lower-casing in the hooks is for ASCII letters only (a capital letter with an accent in a folder name is not folded), `install.sh` writes `settings.json` with its keys sorted (the content is the same; a backup `settings.json.bak-a-skill` is written first), `install.sh` does not keep another plugin's status line under ours (`-Chain` is Windows only) and the open-work offer at session start looks only at the chat's own project (the scan of other projects needs a drive letter). To check a Mac install, run `bash tests/mac-smoke.sh` in the clone: every line should say OK.

### Trying it for one session only

```
claude --plugin-dir <path to this folder>
```

The current A Skill's hook in `~/.claude/settings.json` also fires; test where it is off.

### Using it in other IDEs and AI coding tools

The one-click installer and the automated hooks are currently built specifically for **Claude Code** — so things like the zero-token hook commands, auto-triggers, and Claude-specific wiring only run there today.

Everything else, though, is intentionally kept simple: **the skills themselves are plain, portable Markdown files** designed to work with any IDE or AI workflow. The hooks add nice extra value, but they are completely optional — you still get the full planning, root-cause, review, build, and verification discipline without them.

Until official support lands for other IDEs, the easiest way to get started is to **clone this repository and ask your AI assistant to adapt and install the skills for your IDE**. Because the skill files are clean and self-contained, it's quick to set up and start using right away.

## Files

- `hooks/session.md`: the rules, printed once at session start, clear and compact.
- `hooks/turn.md`: the intake rule (split the asks, detect a task switch), printed on every message. Item 8 points to `hooks/answer-check.md` when you answer a question.
- `hooks/plan.sh` and `hooks/plan.md`: after each message you type (not a slash command, an agent's report or a task notice; `hooks/typed.sh` tells them apart), the agent weighs its steps, what already exists and is reused, what is new and what it leaves out, silently, and prints only a short note in the voice of Jarvis (one to three sentences, calm and dry, stating only what it has actually checked), outside any code box so it wraps. Nothing the note does not cover gets done; if more is needed it prints a new one first. Tested by `tests/plan-fixtures.sh`. In an app without hooks (installed by `install.ps1` for other hosts), `plan.md` is part of the always-on rule only after `install.ps1` is run again.
- `hooks/context-gate.md`: the four context-gate texts: hints to you at 60, 80 and 90 percent, the hand-off order at 95 percent (the check is in `hooks/hooks.json`).
- `hooks/answer-check.md`: how to check that your reply answers the question that was asked; read by the model only when you reply to one (turn.md item 8).
- `hooks/hooks.json`: that hook, plus a one-line reminder on every message.
- `skills/*/SKILL.md`: the 25 commands and the `docs` skill (the records rules every skill reads first).
- `skills/docs/checks.md`: how a stage chooses which checks to run: a project's `checks:` buckets and its one `full check` in `.a/project.md`, run only what a change needs, say what did not run. Read only when a stage is about to run a check (the `docs` skill points to it); it also records why it exists and when to cut it back.
- `templates/`: the files the skills create in your project: `.a/project.md`, and the records under `_docs/` (board, ledger, work file, constitution, decisions, deferred decisions, lessons, implementation log, API).
- `skills/rootcause-leave-no-stone-unturned*/`: the whole-project review (SKILL.md, `phases/`, `scripts/` map.sh and tree-guard.sh, `rubric.md`); `templates/review-card.md` and `templates/review-report.md`.
- `tests/check_skill.sh`: checks every skill's frontmatter (including the documented 1,536-character description cap), pins the load-bearing sentences, and reports sizes (no size cap). Run it before every change.
- `hooks/aout-*.sh`, `templates/agent-output.md`, `agents/reporter.md`, `skills/report/`: the output contract for subagents and tasks (A-OUT v1). A subagent gets a pointer to the contract when it starts, writes its report to a file in a fixed shape and replies with one line; a hook checks the shape (a label, correct or SCHEMA MISMATCH, with the report's head, and a warning line for you; nothing is sent back or blocked), and the main agent reads only the parts its `Read:` line names. The hooks run in Claude Code only; they fail open and tell you in one line when Claude Code has changed under them. They were verified on Claude Code 2.1.345: after an update run `bash hooks/aout-selftest.sh`. A method-copy install (Antigravity) gets the skills without the hooks.
- `skills/context/SKILL.md` (`a:context`): how to keep the conversation lean while doing the work well (weigh correctness first, read the part a step needs, what to leave out, where work goes); `hooks/session.md` points to it in one line. `hooks/monitor.sh` adds one advisory line when a file is read whole again with nothing changed (cleared on compaction by `hooks/reads-clear.sh`).
- `skills/context/bg.py`: runs a slow command in the background (through bash) and gives a short digest, never the raw log.
- `hooks/contents.sh`, `hooks/contents-stop.sh`, `hooks/contents-read.sh`, `hooks/contents-repair.sh`: a code file of more than 100 lines (`.py`, `.ts`, `.tsx`, `.js`, `.jsx`, `.mjs`, `.cs`) carries a fixed-format contents block of its definitions, so the agent finds a name by search instead of scanning the file. Hooks write and refresh it (no model in the normal path; the text outside the block is proven unchanged before a file is replaced). `bash hooks/contents.sh all` blocks every supported file of `code_scope` once; `bash hooks/contents.sh strip all` removes every block. Where the finder reads nothing, one checked cheap-model repair lists the names (at most 3 a session, files up to 100 KB); otherwise the file is marked stale and the agent searches normally. Off switch: a file named `contents-off` in the learning folder.

### What the skill creates in your project (not in this folder)

| Path in your project | Created by | What it holds and how it operates |
| --- | --- | --- |
| `.a\project.md` | first `/a:plan` | Records folder, scope wall, checks (the full check and any buckets), standing rules. Read once at the start of a plan. |
| `_docs\board.md` | first `/a:plan` | Every work: In progress, Planned, Finished, Deferred, To do. Read by `/a:status`. |
| `_docs\activity\<yyyy>-<mm>\_ledger.md` | each `/a:plan` | One row per work file that month; status edited in place. |
| `_docs\activity\<yyyy>-<mm>\<yyyy>-<mm>-<dd>\<nn>-<slug>.md` | each `/a:plan` | One file per piece of work. Ends with Current state, which a new chat continues from. Written at gates only. |
| `_docs\constitution.md` | first `/a:plan` | Your standing rules. Read whole at the start of a plan. |
| `_docs\decisions.md`, `deferred-decisions.md`, `lessons.md` | first `/a:plan` | Append-only (a `lessons.md` entry is reinforced in place, never deleted). Searched, never read whole. |
| `_docs\implementation-log.md`, `api.md` | first `/a:plan` | Written by `/a:close`. |

### The whole flow

1. **Session starts:** `session.md` is injected once, and every later message gets `turn.md`; each message you type also gets `plan.md`.
2. **A message arrives:** the agent says its route in one line (answer, small change, plan first, or find the cause).
3. **The user types a command:** only that skill's body (about 1 KB) is read.
4. **Every reply:** ends with three lines: Done, Not done or not checked, Next.
5. **After `/clear`:** `session.md` is injected again, and "Continue <work file path>" resumes from the work file's header, Plan head and Current state; `/a:status` and `/a:status <number>` print the board or one work with no model call, with a Continue line to paste.
6. **Updates:** by default the skill updates itself. At every session start the background check (`update-check.sh`) looks at GitHub and, when the copy that runs is behind, updates it silently: no question, no model call, no wait. The new version loads in your next chat or after `/reload-plugins`. You can change this in the one-line file `~/.claude/a-skill/update-preference` (under `CLAUDE_CONFIG_DIR` if set): `auto` (the default, also when the file is missing), `ask` (the first message shows one line and the agent asks before updating, every time there is an update) or `never` (no check at all, no update, no question). Local edits in a clone are never overwritten: an update that would do so is skipped and logged in `a-skill/update-check.log`.
