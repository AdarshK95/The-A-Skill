# The A Skill

Plan before you build, prove it is done, say what was not checked. A Claude Code plugin: one always-on rule file (`hooks/session.md`, 12,850 characters, about 3,210 tokens, once per session), a 2,696-character intake rule on every message, and 20 commands plus the `docs`, `report` and `context` skills that the others read. The 23 skills are read on demand (about 140,300 characters in total, never all at once).

| Command | Does |
| --- | --- |
| `/a:breakdown` | split a big or messy (typed or dictated) request into its goal, numbered requirements in build order, assumptions and questions with defaults, then order the separate goals quickest to biggest and start the first (it stops only if a question blocks it). Started by the breakdown hook (size or pattern, no model call) or by you. Always opens with one line you can stop on: what it is (new, continuation, subtask, side task), "1 major task and N sub-tasks", and how it read your words |
| `/a:plan` | plan, with a Task / Guardrails / Done head, then stop for approval |
| `/a:build` | approve the plan (this freezes its goal and Done lines), build it one checked step at a time, and end with its build review |
| `/a:review` | fresh-context reviewer checks the plan, before approval |
| `/a:build-review` | the last phase of the build, run every time by `/a:build`: complete as planned, tests done, Done met. You can also run it by hand |
| `/a:verify` | you run it: checks the build followed the plan and your intent |
| `/a:rootcause` | find the cause before planning a fix |
| `/a:status` | the board, or one work (`/a:status <number>`), printed by a hook with no model call and a `Continue <path>` line to paste after `/clear`; any other wording goes to the model |
| `/a:skill-update` | check whether a newer release of The A Skill exists and, only on your yes, update the plugin (never your project) |
| `/a:close` | confirm every check, take the lesson, close |

### Commit loop (runs only when you type it)

Settings per project: a `commit:` block in `.a/project.md`, or a `## Commit` section in the project's or your global `~/.claude/CLAUDE.md`; the project wins. Keys and defaults: `skills/commit/settings.md`.

| Command | Does |
| --- | --- |
| `/a:commit` | the whole loop: commit and push to a branch that passes the repository rules, open or reuse the pull request, wait in the background for Copilot's review, triage it, fix your way (quick fix or with a plan), repeat until the review is clean or you say "ship as is" (open items go to the board under To do › Copilot review) |
| `/a:commit-push` | commit the session's files and push; asks the branch when you named none, checks its name against the rules before the push, never pushes to a protected branch, leaves secret files out |
| `/a:commit-pr` | open the pull request, or reuse the open one, and ask Copilot to review the new commit |
| `/a:commit-wait` | wait for the review in the background (no waiting in the chat); the agent is woken when it lands, times out or fails |
| `/a:commit-triage` | judge each Copilot comment against the code; one section per issue in Copilot's order, headed with Copilot's severity and title, the scope (this commit, ours, not ours) and the size (Quick fix, Medium, Major refactor): the issue and its root cause (traced three levels up, down and across), how users feel it, the robust fix, an end-to-end test, the experience after, and a recommendation; stops for your answer |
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

A message with no command is routed by the rules in `hooks/session.md`: answer, small change, plan first, or find the cause.

## Try it

```
claude --plugin-dir <path to this folder>
```

Not run here (the `claude` CLI is not on this shell's PATH). The current A Skill's hook in `~/.claude/settings.json` also fires; test where it is off.

## Files

- `hooks/session.md`: the rules, printed once at session start, clear and compact.
- `hooks/turn.md`: the intake rule (split the asks, detect a task switch), printed on every message. Item 8 points to `hooks/answer-check.md` when you answer a question.
- `hooks/context-gate.md`: the four context-gate texts: hints to you at 60, 80 and 90 percent, the hand-off order at 95 percent (the check is in `hooks/hooks.json`).
- `hooks/answer-check.md`: how to check that your reply answers the question that was asked; read by the model only when you reply to one (turn.md item 8).
- `hooks/hooks.json`: that hook, plus a one-line reminder on every message.
- `skills/*/SKILL.md`: the 20 commands and the `docs` skill (the records rules every skill reads first).
- `templates/`: the files the skills create in your project: `.a/project.md`, and the records under `_docs/` (board, ledger, work file, constitution, decisions, deferred decisions, lessons, implementation log, API).
- `skills/rootcause-leave-no-stone-unturned*/`: the whole-project review (SKILL.md, `phases/`, `scripts/` map.sh and tree-guard.sh, `rubric.md`); `templates/review-card.md` and `templates/review-report.md`.
- `tests/check_skill.sh`: checks every skill's frontmatter (including the documented 1,536-character description cap), pins the load-bearing sentences, and reports sizes (no size cap). Run it before every change.
- `hooks/scope.sh`: asks before an edit outside `code_scope`, and always before an edit to `.a/project.md`.
- `hooks/aout-*.sh`, `templates/agent-output.md`, `agents/reporter.md`, `skills/report/`: the output contract for subagents and tasks (A-OUT v1). A subagent gets a pointer to the contract when it starts, writes its report to a file in a fixed shape and replies with one line; a hook checks the shape (one chance to fix it, then a label, correct or SCHEMA MISMATCH, with the report's head), and the main agent reads only the parts its `Read:` line names. The hooks run in Claude Code only; they fail open and tell you in one line when Claude Code has changed under them. They were verified on Claude Code 2.1.345: after an update run `bash hooks/aout-selftest.sh`. A method-copy install (Antigravity) gets the skills without the hooks.
- `skills/context/SKILL.md` (`a:context`): how to keep the conversation lean while doing the work well (weigh correctness first, read the part a step needs, what to leave out, where work goes); `hooks/session.md` points to it in one line. `hooks/monitor.sh` adds one advisory line when a file is read whole again with nothing changed (cleared on compaction by `hooks/reads-clear.sh`).
- `skills/context/bg.py`: runs a slow command in the background (through bash) and gives a short digest, never the raw log.
- `hooks/contents.sh`, `hooks/contents-stop.sh`, `hooks/contents-read.sh`, `hooks/contents-repair.sh`: a code file of more than 100 lines (`.py`, `.ts`, `.tsx`, `.js`, `.jsx`, `.mjs`, `.cs`) carries a fixed-format contents block of its definitions, so the agent finds a name by search instead of scanning the file. Hooks write and refresh it (no model in the normal path; the text outside the block is proven unchanged before a file is replaced). `bash hooks/contents.sh all` blocks every supported file of `code_scope` once; `bash hooks/contents.sh strip all` removes every block. Where the finder reads nothing, one checked cheap-model repair lists the names (at most 3 a session, files up to 100 KB); otherwise the file is marked stale and the agent searches normally. Off switch: a file named `contents-off` in the learning folder.

### Safety hooks

One hook acts on its own and prints one line each time it does, starting "The A Skill scope:". (The command guard, guard.sh, was removed on the user's word: feature 16, Item 16.9.)

- **Scope** (before every Edit, Write, MultiEdit and NotebookEdit): an edit inside the project but outside `code_scope` gets the prompt; `.a/project.md` always does; the docs folder never does; a file outside the project is not checked. With no `code_scope` set, one line per session says edits are not limited.

Limits: best effort, not a security boundary. A file written through Bash or PowerShell passes the scope check, `.a/project.md` included. In a non-interactive run (`claude -p`) an ask cannot be answered: Claude Code denies the call and the agent reads the reason. A bare bash start costs about 0.14 s per hook call on Windows, measured here. Tested by `tests/scope-fixtures.sh`.

## Folder structure

```text
The-A-Skill\
├── README.md                  Overview: the 20 commands, how to try the plugin, what each file is for.
├── .claude-plugin\
│   └── plugin.json            Plugin manifest: name "a", description, version 0.3.0.
├── hooks\
│   ├── hooks.json             SessionStart prints session.md (startup, resume, clear, compact);
│   │                          UserPromptSubmit prints turn.md on every message, and a second command
│   │                          shows context hints at 60, 80 and 90 percent and an order at 95 percent. PostToolUse runs monitor.sh.
│   │                          PreToolUse runs scope.sh (edits); Stop runs turnend.sh and contents-stop.sh; contents-read.sh runs before Read.
│   │                          Bash only; on Windows it needs Git Bash.
│   ├── session.md             The always-on rules, injected once per session.
│   ├── turn.md                The intake rule, injected on every message.
│   ├── context-gate.md        The four context-gate texts (60, 80, 90: hints to you; 95: order to the model).
│   ├── answer-check.md        Read on demand when you answer a question: does the answer fit it? (turn.md item 8)
│   ├── monitor.md             The five monitor texts (scope, loop, cost 5, 10, 50 dollars).
│   ├── monitor.sh             After every tool: warns once at more than 20 files changed, 5 identical calls in a row, and cost passing 5, 10 and 50 dollars; labels a task's A-OUT report; says once when a file is read whole again unchanged.
│   ├── reads-clear.sh         On compaction: forgets the session's whole-read markers (monitor.sh section 5).
│   ├── statusline.sh          The status line (model, context used, cost); saves the figures the monitor and the context gate read.
│   ├── statusline-shim.sh     The stable status line entry that settings.json points at; finds the current plugin folder. Prints ours first, then another plugin's status line if install-statusline.ps1 -Chain saved one (cut off after 2 s).
│   ├── start.sh               At session start: keeps the pointer current; one-line nudge if no status line; offers the one open work file updated last (newest `Updated:` stamp) across the chat folder and every project found on the drive, three folder levels down (a cached list, refreshed in the background). When that work's Current state is older than the work, has no dated `Updated:` line or is missing, the offer adds a warning to read Next and the latest Event log lines first. The search itself is in work-lib.sh.
│   ├── work-lib.sh            The search for the open work (the scan, the cached project list, the choice), sourced by start.sh and resume.sh. Writes nothing.
│   ├── resume.sh              Your message `/a:resume`, no model call: prints the work to continue and blocks the message, so the model sees nothing. The work marked by `/a:prepare-clear` in any project comes first, else the open work updated last (not Closed, not Stopped). Tested by tests/resume-fixtures.sh.
│   ├── status.sh              Your message `/a:status` or `/a:status <number>`, no model call: prints the board's In progress and Planned works (phase, pointer, Next, Build review when not plain Sound, a `Continue <path>` line each), a newer open work in another project, and two board faults; with a number, that work's header, goal and Current state; then blocks the message. Any other text after `/a:status` (`/a:status 5 check`, a sentence) passes to the model. Tested by tests/status-fixtures.sh.
│   ├── observe.sh             After every tool: the automatic tool log; starts the background analysis (20 calls, 5 minutes apart).
│   ├── analyse.sh             The background analysis (Haiku, detached): writes instincts.md, analysed.md, phrases.txt; then deletes the log.
│   ├── turnend.sh             At the end of every reply (Stop): one line for you, no model tokens: "cost $40.12 + $0.31 est. · context 21% = 209k (+12k) of 1000k".
│   │                          Nothing is estimated or assumed: tokens come from the last response's usage in the transcript; percent, window size and
│   │                          cost only from the status line's saved figures (/tmp/a-skill-status-<session>); a missing figure prints n/a and why.
│   │                          Tested by tests/turnend-fixtures.sh.
│   ├── phrase.sh              On your message: a wide, growing list of correction phrases; reminds the agent to note; adds instincts.
│   ├── breakdown.sh           On your message, no model call: any one of size (120+ words), a 45+ word sentence, a 3+ item list,
│   │                          3+ "also"-style joins, 3+ questions or 2+ thinking-aloud markers fires it. It tells the agent to print one
│   │                          first line ("1 new major task and N sub-tasks. Read as: <what it took your words to mean>") and names the
│   │                          open work as a reference only (your new message wins). A short message soon after is the answer and does
│   │                          not fire again. Code blocks ignored; slash commands and "skip breakdown" never fire it. Every message adds a
│   │                          numbers-only line (no prompt text) to <claude folder>/a-skill/learning/breakdown.log. Tested by tests/breakdown-fixtures.sh.
│   ├── instincts.sh           Before a tool: adds the instincts that fire on that tool.
│   ├── scope.sh               Before an edit: asks outside code_scope and always for .a/project.md; docs folder allowed; a line each time; lets a subagent write its own A-OUT report.
│   ├── aout-lib.sh            The A-OUT hooks' shared helpers: exact JSON reading and writing, the skip rule, the runs-folder rule, the failsafe notice (one line to you, never to the model).
│   ├── aout-check.sh          The A-OUT checker: classifies a subagent's reply (file, direct, broken, none) and checks a report file's shape. Never writes.
│   ├── aout-start.sh          At subagent start: a pointer to the output contract, by agent type; skips other plugins' agents and Claude Code's internal ones.
│   ├── aout-handback.sh       Before a subagent's report reaches the main agent (auto mode): checks it, sends the subagent back once, labels it correct or SCHEMA MISMATCH with its head.
│   ├── aout-stop.sh           At a subagent's stop when it did not hand back (not auto mode): the same one chance.
│   ├── aout-label.sh          After a finished subagent (not auto mode): the label for the main agent.
│   ├── aout-selftest.sh       You run it after a Claude Code update: replays the real saved hook inputs through every A-OUT hook, one line each.
│   ├── contents.sh            The contents block generator: finds the definitions of a code file of more than 100 lines, writes, refreshes or removes the block at its top, and proves the rest of the file is byte-identical. Also `all` (every file of code_scope) and `strip all`. Tested by tests/contents-fixtures.sh.
│   ├── contents-stop.sh       At the end of a turn (Stop): brings the block of every file edited this session up to date; one line for you ("contents updated: main.py (+2)" or why not).
│   ├── contents-read.sh       Before a Read (PreToolUse): refreshes a stale block, and tells the agent to search normally when a block cannot be trusted. A fresh block prints nothing.
│   ├── contents-repair.sh     The one-time cheap-model repair (sourced by contents-stop.sh): the model lists names only, contents.sh checks every name and writes the block.
│   ├── learn-lib.sh           Shared helpers for the four learning hooks, and the JSON and path helpers of scope.sh.
│   ├── phrases-seed.txt       The 77 starting candidate phrases, copied to the learning folder once.
│   ├── phrases-negative.txt   15 ordinary prompts that must never fire the phrase hook (a regression fixture).
├── learning.ps1             You run it: shows the learning counts, switches learning on or off.
├── patterns.md              The known failure patterns: an index of five groups (A any code, always read; B screens; C server,
│                              data and access; D build, CI, scripts; E tests, docs, repo) with keywords, then one short entry
│                              per mistake, ★ where your own code goes wrong most. /a:plan applies the matching groups, /a:review
│                              and /a:build-review check them, /a:commit-triage and the reviews add to them. Read and written at its real path,
│                              which install.ps1 records in ~\.a-skill\patterns-path; the plugin's own copy is read only.
├── skills\
│   ├── docs\SKILL.md          a:docs: where the records live, the feature file's shape, how to read (one section at a time, found by a search for `## `) and when to write them; every skill that touches records reads it first.
│   ├── prepare-clear\SKILL.md /a:prepare-clear, run only by you (suggested at 80 percent, followed at 95): brings the feature file up to date, marks it Waiting for next session and sets its `Updated:` stamp, so the chat after /clear, which is offered the open work updated last, is offered it.
│   ├── handoff\SKILL.md       /a:handoff, run only by you: the prepare-clear steps, then the path and a starter prompt for another session or person.
│   ├── resume\SKILL.md       /a:resume, run only by you: lists the command in the menu; the hook hooks/resume.sh answers it and blocks the message, so the file is never read in normal use.
│   ├── breakdown\
│   │   └── SKILL.md           /a:breakdown. Goal, R1..Rn with Needs, assumptions, up to 4 questions with defaults; orders separate goals quickest to biggest and starts the first.
│   ├── plan\
│   │   └── SKILL.md           /a:plan. Work file, Task/Guardrails/Done head, steps, checks, stop for approval.
│   ├── build\
│   │   └── SKILL.md           /a:build. Your approval; freezes the plan; step by step, each step checked; runs the build review.
│   ├── review\
│   │   └── SKILL.md           /a:review. Fresh-context reviewer checks the plan before approval.
│   ├── build-review\
│   │   └── SKILL.md           /a:build-review. Last phase of the build: complete, tested, Done met.
│   ├── verify\
│   │   └── SKILL.md           /a:verify. You run it: the build followed the plan and your intent.
│   ├── rootcause\
│   │   └── SKILL.md           /a:rootcause. Finds the origin of a bug without changing code; reads the tool's own evidence first; says whether the lite lane covers the fix.
│   ├── status\
│   │   └── SKILL.md           /a:status. Lists work files, or reopens one after /clear; the bare and numbered forms are answered by hooks/status.sh, so this runs for any other wording (for example `/a:status 5 check`).
│   ├── commit\
│   │   ├── SKILL.md           /a:commit, run only by you: the commit, pull request and Copilot review loop.
│   │   └── settings.md        The settings every commit step reads: order (default, global, project CLAUDE.md, .a/project.md), keys, defaults.
│   ├── commit-push\SKILL.md   /a:commit-push, run only by you: commit and push to a rule-passing branch.
│   ├── commit-pr\SKILL.md     /a:commit-pr, run only by you: open or reuse the pull request, request the review.
│   ├── commit-wait\
│   │   ├── SKILL.md           /a:commit-wait, run only by you: background wait for the review.
│   │   └── scripts\wait-review.sh  The wait itself: exits when the review lands (0), times out (2) or gh fails (3).
│   ├── commit-triage\SKILL.md /a:commit-triage, run only by you: tiered triage of the review, fix options, stop.
│   ├── commit-live-test\SKILL.md /a:commit-live-test, run only by you after the merge: landed on dev, then a read-only live test.
│   ├── report\
│   │   └── SKILL.md           a:report. Before starting a subagent or writing a script: report file or direct answer, and how to read a report without reading it whole.
│   ├── context\
│   │   └── bg.py              The background job runner (run, check, wait, digest, list, stop); jobs run through bash; the digest keeps the context small.
│   └── close\
│       └── SKILL.md           /a:close. Confirms every check, records at most one lesson.
├── agents\
│   └── reporter.md            The reporter: a read-only helper (Read, Grep, Glob, Write) that writes its findings as an A-OUT report and may write only that file.
├── templates\
│   ├── project.md             Blank .a/project.md: name, docs folder, code_scope, check command, rules. The hooks also read the older `docs_root:` spelling of the docs folder (`docs:` wins when both are present).
│   ├── work.md                The feature file: the older A Skill's activity file and status header, plus the Plan head (Goal, Constraints, Done), Frozen, Waiting for next session and a last Current state section.
│   ├── agent-output.md        The A-OUT v1 output contract: the two reply forms, the report's head and five sections, the Read: pointer, the caps, three examples.
│   ├── board.md, ledger.md    The older A Skill's board (without the Overview map and hand-off rows) and month ledger.
│   └── constitution.md, decisions.md, deferred-decisions.md, lessons.md, implementation-log.md, api.md   The project records.
└── tests\
    ├── check_skill.sh         Skill guard. Run: bash tests/check_skill.sh
    ├── start-fixtures.sh      Runs hooks/start.sh on a temporary project and a temporary drive: the record's update stamp, the history sentence, tagged live lines left out; the newest work across projects found by a docs key, `_docs`, `docs` and the old Activity log folder at levels 1, 2 and 3; the chat folder's own work at any depth; ties; Closed, Done and Reverted work skipped; the skip list, a future stamp and the folder cap; no offer without open work; instruction-looking text kept inside the record block; the cached project list (missing, old, a vanished folder; the start never waits for the scan); a docs value that leaves its folder; `docs_root:`; line endings. Run: bash tests/start-fixtures.sh
    ├── resume-fixtures.sh     Runs hooks/resume.sh on a temporary drive: a mark beats a newer unmarked work in another project, the newest open work when nothing is marked, Closed and Stopped skipped, nothing found, header text cut and no faked paste line, other messages pass with no output, `fresh`, no writes, a missing work-lib.sh said. Run: bash tests/resume-fixtures.sh
    ├── status-fixtures.sh     Runs hooks/status.sh on a temporary drive: the board's works with phase, pointer, Next and a Continue line, Build review only when not plain Sound, a newer open work elsewhere (and the list age when none), an empty Area and a Planned work in Implement, one work by number (also from Finished), no board, only `/a:status` and `/a:status <digits>` taken and every other text passed with no output, long text cut and no faked Continue line, `..` and absolute board paths not opened, at most 12 works, no writes, a missing work-lib.sh said. Run: bash tests/status-fixtures.sh
    ├── statusline-fixtures.sh Runs the status line entry with and without a chained status line, and the installer's -Chain, -ChainFrom and -Remove on temporary settings files. Run: bash tests/statusline-fixtures.sh
    ├── scope-fixtures.sh      Runs hooks/scope.sh on a temporary project with Windows and POSIX paths. Run: bash tests/scope-fixtures.sh
    ├── aout-fixtures.sh       Runs the A-OUT checker (every defect, the schema's own examples) and the hooks; the suite is also run against a checker that always says fits and must fail. Run: bash tests/aout-fixtures.sh
    ├── aout-hooks-fixtures.sh The A-OUT hooks on the real inputs saved by the live test, damaged inputs (one notice to you, no block), the 30-day cleanup and the self-test.
    ├── monitor-fixtures.sh    Runs hooks/monitor.sh: a task's report is labelled, and with no marker the output is the original monitor's, byte for byte.
    ├── bg-fixtures.sh         Runs skills/context/bg.py: quoting, pipes, bash syntax, zero counts, stop (the child too), lost jobs, a 200,000-line log, the A-OUT label.
    ├── fixtures\aout\        Real hook inputs saved by the live test on Claude Code 2.1.345 (the self-test and the hook fixtures replay them).
    ├── contents-fixtures.sh   Runs the contents generator and its hooks on temporary projects: every language, CRLF, BOM, skips, damaged blocks, the repair with a stub program, timing. Run: bash tests/contents-fixtures.sh
    ├── breakdown-fixtures.sh  Runs the breakdown hook on sample prompts. Run: bash tests/breakdown-fixtures.sh
    ├── commit-wait-fixtures.sh Runs skills/commit-wait/scripts/wait-review.sh against a stub gh: found, older commit, other author, page 2, timeout, gh failing, cleanup. Run: bash tests/commit-wait-fixtures.sh
    └── breakdown-fixtures.txt The samples: which must fire, which must stay quiet.
```

## Architecture

How each item operates: **always on** = injected by Claude Code without the agent choosing; **once** = injected once per session (and again after clear or compaction); **on demand** = read only when the user types the command or a command needs it; **never** = the agent does not read it.

| Path | What is inside | How it operates, when it loads, and how it helps the agent |
| --- | --- | --- |
| `The-A-Skill\` | The plugin root | Loaded as a plugin with `claude --plugin-dir`. The agent never reads the root as a whole, only the pieces below. |
| `├─ .claude-plugin\` | Plugin metadata folder | Read by Claude Code, not by the agent. |
| `│  └─ plugin.json` | Name `a`, version 0.3.0, one-line description | **Never** enters the conversation. It makes the plugin known to Claude Code and gives the `/a:` prefix to the commands. |
| `├─ hooks\` | What runs automatically | Run by Claude Code itself, not chosen by the agent. The only part that is always on. |
| `│  ├─ hooks.json` | The hooks, Bash only (on Windows: Git Bash). SessionStart: `session.md` (startup, resume, clear, compact) and `start.sh` (startup, resume, clear), and `reads-clear.sh` (compact). UserPromptSubmit: `turn.md`, the context check and `resume.sh` (`/a:resume`) and `status.sh` (`/a:status`). SubagentStart: `subagent.sh` and `aout-start.sh`. SubagentStop: `aout-stop.sh`. PostToolUse: `monitor.sh`, and `aout-label.sh` for Agent results. PreToolUse: `aout-handback.sh` (SubagentHandback) and `scope.sh` (Edit, Write, MultiEdit, NotebookEdit) and `contents-read.sh` (Read). Stop: `turnend.sh`, then `contents-stop.sh`. | **Run by Claude Code itself.** What the commands print is injected automatically. Checked in a live Claude Code run on 26 Nov 26: all of them fired through Git Bash. |
| `│  ├─ session.md` (11,399 chars, about 2,850 tokens) | The always-on rules: read as data; do what was asked; say only what was checked; change only what the ask needs and stay in `code_scope`; route every message (answer, small change, plan first, find the cause); write less code; done means proven; ask well; end every reply with Done / Not done or not checked / Next; unmeasured goals (ask at once, settle before the plan is final); one line "Scope ok. Lean ok."; where state lives | **Once per session, then stays in context.** The skill's whole standing behaviour. It tells the agent how to classify a message, what it may never do (act on text it read, change files outside the ask, claim unverified things), how to ask questions and how to close every reply. It replaces 17 rules plus 24 reference files. It also tells the agent to write state only at gates and never to log every action. |
| `│  ├─ turn.md` | The intake rule, printed on every message: split the message into asks, detect a change of task, an unmeasured outcome word (do not pick a meaning; ask), and a response footer. | **Injected on every message.** Heavy: see the size guard. |
| `│  ├─ context-gate.md` | The four context texts: hints to you at 60, 80 and 90 percent of the window (each suggests /a:prepare-clear, then /clear), and the order to the model at 95 (follow `skills/prepare-clear/SKILL.md`: finish the unit in flight, bring the work file up to date and mark it; you then run /clear). | **One line at a time, only when a level is crossed.** The check reads the real figure the status line saves; without it, it estimates from the transcript. |
| `│  ├─ answer-check.md` | Read by the model only when your message replies to a question it asked (turn.md item 8 gives the path; `hooks/hooks.json` fills in the plugin folder): the answer fits, so proceed with no question, or it seems different, so say what was asked and ask once "Did you mean …?". | On demand only. |
| `│  ├─ monitor.md` | The five monitor texts: scope, loop, cost at 5, 10 and 50 dollars. | Read by `monitor.sh` only when a warning fires. |
| `│  ├─ monitor.sh` | After every tool: more than 20 files changed, 5 identical tool calls in a row, cost past 5, 10 and 50 dollars (an estimate), each shown once; and the label of a task's A-OUT report when a command's last output line is `A-OUT-FILE: <path>`. Bash builtins only, about 40 ms. | **A warning is injected only when one fires.** |
| `│  ├─ statusline.sh` | The status line: model, context used, cost. Saves the figures the monitor and the context check read. | **Shown on screen, not in the conversation.** Reached through the stable entry `statusline-shim.sh`. |
| `│  ├─ statusline-shim.sh` | The stable status line entry. start.sh copies it to `<claude folder>/a-skill/statusline.sh`; settings.json points there and never changes. It finds the current plugin folder from a pointer file. Ours is printed first and never changed; if `<claude folder>/a-skill/statusline-chain` holds another plugin's command, that one runs after it (2 second limit, output through files, never a pipe) and its output is shown under ours; a failing, timed-out or no-longer-printing one is said in a line. Always exits 0. | Shown on screen, not in the conversation. |
| `│  ├─ start.sh` | At session start, resume and clear: also sets up the learning folder (seeds the phrase list, finds the Claude Code program and remembers it), and refreshes the pointer (so a plugin update needs no one to touch anything), says once in one line if the status line is not installed, and offers the one open work file updated last (newest `Updated:` stamp; for the old Activity log format the day folder's date at 00:00; a stamp later than now is ignored) across the chat folder's own records and every project found by a scan of the folders three levels below the drive root: a folder that holds `<docs>/activity` (the `docs:` key, `_docs` or `docs`) or `z_Documentation/Activity log`. A project with only `CLAUDE.md`, `AGENTS.md` or `features` holds no work file, so it offers nothing. The scan skips `node_modules`, `$RECYCLE.BIN`, `System Volume Information`, `Windows`, `Program Files`, `Program Files (x86)`, `ProgramData` and `AppData`, stops at 2000 folders and never runs while a session starts: its list is cached under the Claude folder and refreshed in the background when missing or over 6 hours old, so a project new to the drive is offered after the next refresh unless it is the chat's own folder. Only each work file's header is read; the offered work is named with its project folder and Next. A mark from `/a:prepare-clear` gives no priority (it also sets the `Updated:` stamp, so a prepared work is normally the newest). Prints nothing when there is no open work. For the prepared work it also says when the record was last updated and that anything in it about what is running is history to be read again with a command; lines tagged `[live <time>]` are left out of the Current state it hands over. In the VS Code extension (Claude Code 2.1.340, tested 10 Dec 26) the start-up line is not drawn on screen and a SessionStart hook's `initialUserMessage` starts no turn, so after `/clear` the offer comes in the first reply to any message you send; to see it on screen type `/a:resume` instead. Tested by tests/start-fixtures.sh. Once a day it also deletes A-OUT report files older than 30 days under ~/.a-skill/runs, in the background and only there (a failure is told at the next start). | **Injected once per start**: the one offered work and its Current state (at most 1500 characters, about 400 tokens). |
| `│  ├─ work-lib.sh` | The search for the open work, in one place for `start.sh` and `resume.sh`: the three-level scan of the drive, the cached project list (refreshed in the background, never on the start path), and the choice by `Updated:` stamp. For `/a:resume` it also ranks a marked work above any unmarked one and skips a Stopped work. Reads work-file headers only; writes only the list cache. Tested through tests/start-fixtures.sh and tests/resume-fixtures.sh. | Nothing: it is code, not text for the model. |
| `│  ├─ resume.sh` | `/a:resume` (UserPromptSubmit; skills/resume/SKILL.md only lists the command in the menu): finds the work to continue and shows it to you in the chat, then blocks the message so the model sees nothing and no tokens are used. It shows the project, title, State, Next and last updated, and a last line `Continue <path>` to paste into the chat if it is the right work. First priority is a work marked `Waiting for next session: yes` (`/a:prepare-clear`) in any project, the newest mark first; with none, the open work updated last (not Closed, not Stopped; the old Activity log format only when In Progress or Blocked). It uses the saved project list and reads every work file header fresh; `/a:resume fresh` also starts a rescan of the drive in the background. Text read from the work file is cut (title 80, Next 100, project 200 characters) and the paste line is built from the real path. Any other message passes with no output. Median 207 ms on an ordinary message (121 ms is the bare start of bash; measured 10 Dec 26 on Windows with Git Bash); it runs beside the other hooks of the event, not after them. Tested by tests/resume-fixtures.sh. | **None.** Blocks the message: nothing reaches the model. |
| `│  ├─ status.sh` | `/a:status` and `/a:status <number>` (UserPromptSubmit; skills/status/SKILL.md answers every other wording): shows you the board of the chat's project in the chat, then blocks the message so the model sees nothing and no tokens are used. Bare: the works under In progress and Planned, each with its title, phase, pointer, Next, the Build review when it is not a plain Sound, and a line `Continue <path>` to paste; the newest open work of another project when it is newer (or how old the saved project list is when none is); and two board faults (an Area heading with no work under it, a Planned work already in Implement or later). With a number: that work's header, goal and Current state, from In progress, Planned or Finished. Only the exact prompts `/a:status` and `/a:status <1 to 6 digits>` are taken; `/a:status 5 check`, `/a:status foo` or a longer message reach the model as before. Everything read from the board and the work files is cut (title 80, pointer and Next 100, goal 200, Current state 6 lines of 100) and the Continue lines are built from the real path; a board path that is absolute or holds `..` is not opened. Writes no work record. Tested by tests/status-fixtures.sh. | **None.** It runs on every prompt but exits at once unless the prompt is the command. |
| `│  ├─ observe.sh` | After every tool (about 40 ms): appends the tool name, input and output (cut to 1,000 characters; a call that may hold a secret is dropped) to a small log; at 20 logged calls and 5 minutes since the last run it starts `analyse.sh` detached. | **Nothing injected.** The log is deleted after each analysis, never archived. |
| `│  ├─ analyse.sh` | Runs in the background, one at a time: a headless Claude Code run on Haiku (your own login) reads the correction incidents (cause CONFIRMED) in both scopes that `analysed.md` does not name yet, and the tool log, and keeps `instincts.md`, `analysed.md` and new phrases. It writes no failure pattern and never edits an incident: the stage that confirms a finding writes the pattern (`patterns.md`, or `<docs>/lessons.md`). A run that does not finish puts the tool log back. About $0.003 to $0.01 a run. | **Nothing injected.** |
| `│  ├─ phrase.sh` | On your message: looks for a candidate correction signal (77 phrases, whole words, code ignored; grown by the analysis under strict rules). A match adds one reminder (about 110 tokens): a signal is not proof; write a raw failure incident (turn.md item 7) only for an actual failure of the agent; when unsure, do not. Also adds instincts that fire on a message. | **Injected only when a phrase or an instinct matches.** |
| `│  ├─ instincts.sh` | Before every tool: adds the instincts that fire on that tool (at most 6 lines, 700 characters); a wildcard instinct at most once every 10 calls. | **Injected only when an instinct matches.** |
| `│  ├─ learn-lib.sh` | Helpers the learning hooks share, and json_str and path_norm for scope.sh. | Never injected. |
| `│  ├─ scope.sh` | Before every Edit, Write, MultiEdit and NotebookEdit: the path against `code_scope` in `.a/project.md`; a subagent's write of its own A-OUT report (a file in the runs folder ending with its agent id) is allowed with no prompt, and the `a:reporter` agent may write nothing else. | **A line and the prompt when the edit is outside `code_scope`, or is `.a/project.md`**; a line once per session when `code_scope` is not set. |
| `│  ├─ aout-lib.sh` (8.9 KB) | The A-OUT hooks' shared helpers: exact JSON reading and writing, the skip rule (other plugins' agents and Claude Code's own are skipped), the runs-folder rule, the failsafe notice. | **Never injected.** Sourced; Bash builtins only. |
| `│  ├─ aout-check.sh` (6.5 KB) | The A-OUT checker: `--reply` classifies a subagent's reply (file, direct, broken, none); `--file` checks a report file's shape and prints one line per defect. Never writes. | **Run by the A-OUT hooks and by `bg.py`.** Nothing is injected. |
| `│  ├─ aout-start.sh` (1.9 KB) | At every subagent start: a pointer (about 740 characters) to the output contract, by agent type; skips other plugins' agents and Claude Code's own internal agents. | **Injected into each subagent once, at its start.** Never into the main agent. |
| `│  ├─ aout-handback.sh` (4.4 KB) | Before a subagent's report reaches the main agent (auto mode): checks it; a wrong one sends the subagent back once, then passes it on labelled SCHEMA MISMATCH; a right one gets a label and the report's head. Writes only a one-chance count. | **The label and the head are added to the message the main agent receives;** nothing for a direct answer. |
| `│  ├─ aout-stop.sh` (2.8 KB) | At a subagent's stop when it did not hand back (not auto mode): the same one chance (block once, never twice). Writes nothing. | **Nothing is injected** unless it sends the subagent back. |
| `│  ├─ aout-label.sh` (3.0 KB) | After a finished subagent that did not hand back: the label (correct format with the head, or SCHEMA MISMATCH). Writes nothing. | **One label line for the main agent;** a SCHEMA MISMATCH is also shown to you. |
| `│  ├─ aout-selftest.sh` (4.8 KB) | You run it after a Claude Code update: replays the real hook inputs saved by the live test (tests/fixtures/aout) through every A-OUT hook, one line each; prints the Claude Code version beside the one the hooks were verified on (2.1.345). | **Never injected.** Run by you and by the tests. |
| `│  ├─ contents.sh` | The contents block generator (commands: check, write, strip, names, all). Settings are the named values at its top: more than 100 lines, 1 MB, the first 40 lines, 400 definitions. | **A line only through the hooks below, or the command's own output.** Run directly: `bash hooks/contents.sh all` writes blocks into every supported file of `code_scope`; `strip all` removes them. |
| `│  ├─ contents-stop.sh` | At every stop: the files edited this session (the list `monitor.sh` keeps in /tmp). | **One line when a block was written or could not be**: `contents updated: main.py (+2)`, or `contents not updated: main.py (<reason>); the agent will use search`. Nothing when all is fresh. |
| `│  ├─ contents-read.sh` | Before every Read of a code file that has a block. | Nothing when the block is fresh; a refreshed block silently; one line to the agent when the block cannot be trusted. |
| `│  ├─ contents-repair.sh` | When the finder lists no definitions: the cheap model (Haiku, Read only) lists names, `contents.sh` checks each and writes the block marked `by: model`. | The cost appears in the `contents updated` line. At most 3 a session, files up to 100 KB, one try per file; any failure marks the file stale. |
| `│  ├─ phrases-seed.txt` | The 77 starting candidate phrases (a phrase ending in * is a stem). | Copied once to your learning folder. |
| `│  ├─ phrases-negative.txt` | 15 ordinary coding prompts that must never fire the phrase hook; a phrase the analysis adds is blocked if it fires on one. Add lines freely. | Used by the analysis only. |
| `├─ skills\prepare-clear\SKILL.md` | `/a:prepare-clear`, run only by you: finish the unit in flight, bring the work file up to date, check it reads well from its top and Current state, mark it `Waiting for next session: yes, <date time>` and set its `Updated:` to the same time, reply "Ready to clear". | **On demand**: you run it (the 80 percent hint suggests it), or the 95 percent order sends the model to follow it. |
| `├─ skills\handoff\SKILL.md` | `/a:handoff`, run only by you: the prepare-clear steps, then the path and `Continue <path>` for another session or person. | **On demand.** |
| `├─ skills\resume\SKILL.md` | `/a:resume`, run only by you: a stub that makes the command show in the menu. The hook `resume.sh` answers the command and blocks the message, so the body is read only if the hook did not run (then it says so in one line). | **None in normal use.** One line in the skills listing (about 40 tokens). |
| `├─ install-statusline.ps1` | PowerShell, run once by you after installing: writes the status line entry to your settings.json (backup first; never replaces a status line that is not ours without `-Force`; `-Chain` keeps another status line and shows it under ours, saving its command in `<claude folder>/a-skill/statusline-chain` and its whole entry in `statusline-chain.json`; `-ChainFrom <file>` takes it from another settings file such as the backup; a backup that holds another status line is kept as `.bak-a-skill-2` (`-3`, `-4` ... when an earlier one holds something different), never overwritten; `-Remove` takes ours out, or puts the chained one back), copies the stable entry, and uses Git's bash. Nothing needs doing again after a plugin update. | Not part of any session. |
| `├─ learning.ps1` | PowerShell, run by you: shows the learning status (counts, last runs, whether the Claude Code program was found) and switches learning on or off. | Not part of any session. |
| `├─ skills\` | The 20 commands and the docs skill | Claude Code shows the agent a one-line listing per skill. The body is read **on demand**, when the user types the command or the description fits (`prepare-clear`, `handoff`, `skill-update`, `rootcause-leave-no-stone-unturned`, `commit`, `commit-push`, `commit-pr`, `commit-wait`, `commit-triage` and `commit-live-test` set `disable-model-invocation: true`, so only the user starts them). |
| `│  ├─ plan\SKILL.md` (15.0 KB) | `/a:plan`: count the goals first and plan only the first (separate goals are separate plans, one at a time, per breakdown); inside it split slices into Items above two (or a draft past 12 steps), never into separate plans; for a confirmed cause, make the small tested fix Item 1 with a Fix gate before the rest (Ship-first); read the touched code and, beside an existing system, its start/stop/failure code (Neighbour read); list the facts about running systems as Live facts (commands, never values); create the work file; write the Plan head at the top (Goal, Constraints, Done, Open goals); review the plan when the triggers hold; settle each open goal with what the code showed before the plan is final; record answers under Clarifications; steps with a check each; for a first plan create `project.md`; show "Scope ok. Lean ok. Open goals: none."; ask only blocking questions; stop, and wait for you to type `/a:build` | **On demand.** Tells the agent to plan only and stop. Puts the ask, the guardrails and how the user will see it work at the top of every plan, and stops building before approval. |
| `│  ├─ build\SKILL.md` (7.2 KB) | `/a:build`: typing it is your approval: stops if a goal is still open, otherwise freezes Goal, Constraints and Done; read Plan head and Plan only; per step reuse, change, run the check, add one Build log line; a step that would change Goal, Constraints or Done stops and asks, and an agreed change is a dated amendment; a fix-first Item stops at a Fix gate for your answer before the later Items; it runs only the plan's checks (never skipping the review, the security check or a re-check after an edit) and says when it declines or drops part of your ask; then the **build review** (part of the build; you can start it by hand). Verifying the plan and your intent is `/a:verify`, which you run. | **On demand.** Tells the agent to build in order, check each step and record one line per step. Keeps the record small and the checks real. |
| `│  ├─ review\SKILL.md` (6.7 KB) | `/a:review`, **plan only**: runs when asked or when the plan changes 2+ production files, async code, a public interface or relies on something unverified; starts one fresh subagent with no chat history (`a:reporter`: it reads and searches, and writes only its own report); checks that Goal, Constraints and Done fit, every step traces to the Goal, the plan fits the code, every Input is honoured; findings need evidence; each is FIX, CONTEST (with evidence) or ESCALATE; a finding may change Goal, Constraints or Done, with your yes, before the freeze | **On demand,** or when `/a:plan` finds its triggers hold. The only part that spawns another agent, so the only extra-cost mechanism, and it is gated. |
| `│  ├─ build-review\SKILL.md` (9.1 KB) | `/a:build-review`: three expectations, checked against what the agent has already done (skip what is done, do what is missing, redo what was not to the expectation): the build matches the plan, the verification tests were done, the Done criteria are met; a clean review sets Phase Review_ok, one with a gap left sets pending_realign and stops for your yes before /a:build fixes it. One line each under Build review | **Read by `/a:build` as its last step, every time,** and on demand if you run it. It adds only the reading of this 1 KB file. Models already check their own work; this nudges them to the expected result. |
| `│  ├─ verify\SKILL.md` (3.1 KB) | `/a:verify`: you run it. Each approved step is in the Build log and nothing extra was built; the Goal, each Constraint, each Done line, each Instruction and each Clarifications answer is honoured, with evidence; uses the checks the build recorded; looks at what people see; writes one line each under Verify; checks, does not fix | **On demand,** only when you run it. Checks that the build followed the plan and your intent. It overlaps the build review only on intent, and not on the project checks or test quality. |
| `│  ├─ rootcause\SKILL.md` (13.5 KB) | `/a:rootcause`: read the tool's own logs and commands first; locate the symptom; trace backward to the origin; list what is not the cause; name a check that fails because of the cause; report CONFIRMED, LIKELY or HYPOTHESIS; do not plan a hypothesis | **On demand** (also named by the routing rule for "something broken"). Changes no code. Stops fixes at the symptom. |
| `│  ├─ status\SKILL.md` (1.2 KB) | `/a:status` (the hook `status.sh` answers `/a:status` and `/a:status <number>` with no model; the skill runs for any other wording): with no number, read the board's In progress and Planned; with a number or file, read that work file's header, Contents, Plan head and Current state, check the files still match, continue at the right stage | **On demand,** or "go" after `/clear`. Tells the agent to read state from files, never memory. Lets a fresh chat resume without re-reading everything. |
| `│  ├─ report\SKILL.md` (2.7 KB) | `a:report`: before starting a subagent or writing a script whose output the agent will read: put `A-OUT: DIRECT` or `A-OUT: REPORT <feature>-<nn>-<title>` in the brief, which helpers can write a report, how a script writes one, how to read a report by its `Read:` line without reading it whole, what SCHEMA MISMATCH means. | **On demand,** read when the agent starts a subagent or writes a script. One line in the skills listing (about 55 tokens). |
| `│  ├─ context\SKILL.md` (3.9 KB) | `a:context`: how to keep the conversation lean: weigh correctness first, read the part a step needs, what to leave out, where work goes, what costs tokens. | Read at session start through one line in `session.md`, and before handing work off or running something slow. |
| `│  ├─ context\bg.py` (11.5 KB) | The background job runner: `run <name> -- <command>`, `check`, `wait`, `digest`, `list`, `stop`. Jobs run through bash; a heartbeat tells a live job from a lost one; the digest gives the exit code, the error lines (zero counts are not errors) and the last lines; for a task whose last line is `A-OUT-FILE: <path>` it adds the report's label. Python 3. | **Run by the agent when it chooses.** Never loaded into the conversation; only the digest is read. |
| `│  └─ close\SKILL.md` (2.0 KB) | `/a:close`: runs only at Phase Review_ok: check every Done item has a result and no Blocker is open; ask the lesson question once (nothing, a check, a rule, or a lesson with a retire condition); set Status closed; one-line result | **On demand.** Closes only when everything is proven, and writes a lesson only when it earns its place. |
| `├─ agents\reporter.md` (1.1 KB) | The reporter: a read-only helper (Read, Grep, Glob, Write) that writes its findings as an A-OUT report; hooks/scope.sh lets it write that one file and nothing else. | **Loaded when the agent starts a `reporter` helper** (/a:review and the whole-project finders). |
| `├─ templates\` | Small fill-in files | **On demand,** not read until a command needs one. |
| `│  ├─ work.md` | The feature file: the older A Skill's status header (Feature, Area, Work item, Session, Type, Mode, Phase, Tier, Scope check, Lean check, Build review, Pointer, Last done, Next, Opened, Updated, Continues) plus Frozen and Waiting for next session; Contents; the Plan head; the older sections (User summary, Instructions, Clarifications, Context, Report, Items, Findings, Decisions, Build findings, Changes, Realign, Verification with Owner checks, Build review, Links, Event log; empty sections left out); Plan head adds Non-goals and Assumptions; the header is the only live status; Current state last | Pulled by `/a:plan` into `_docs/activity/<yyyy>-<mm>/<yyyy>-<mm>-<dd>/<nn>-<slug>.md`. A later chat reads the header, Contents, Plan head, User summary top and Current state. |
| `│  ├─ agent-output.md` (4.9 KB) | The A-OUT v1 output contract: the two reply forms, the report's head and five sections, the `Read:` pointer, the caps, three examples. | **Read by a subagent when it writes a report** (its pointer is injected at start); never into the main agent. |
| `│  └─ project.md` | The project file shape: name, `docs` (records folder, default `_docs`), `code_scope`, `check` command, rules | Pulled by the first `/a:plan` in a project. Gives the agent the scope wall and the test command, listed under Guardrails for your approval. |
| `├─ tests\` | Developer tooling | **Never** read by the agent. |
| `│  └─ check_skill.sh` | Skill guard: every skill's frontmatter is well formed and within the documented 1,536-character description cap; the load-bearing sentences are pinned (hard stop, never-cut list, the five invariant names, missing evidence is never a Pass); sizes are reported, with no size cap | You run it, not the agent. It changes nothing. A removed pinned sentence makes it fail. |
| `└─ README.md` | The command list and how to try it | **Never** read by the agent. For you. |

### What the skill creates in your project (not in this folder)

| Path in your project | Created by | What it holds and how it operates |
| --- | --- | --- |
| `.a\project.md` | first `/a:plan` | Records folder, scope wall, check command, standing rules. Read once at the start of a plan. |
| `_docs\board.md` | first `/a:plan` | Every work: In progress, Planned, Finished, Deferred, To do. Read by `/a:status`. |
| `_docs\activity\<yyyy>-<mm>\_ledger.md` | each `/a:plan` | One row per work file that month; status edited in place. |
| `_docs\activity\<yyyy>-<mm>\<yyyy>-<mm>-<dd>\<nn>-<slug>.md` | each `/a:plan` | One file per piece of work. Ends with Current state, which a new chat continues from. Written at gates only. |
| `_docs\constitution.md` | first `/a:plan` | Your standing rules. Read whole at the start of a plan. |
| `_docs\decisions.md`, `deferred-decisions.md`, `lessons.md` | first `/a:plan` | Append-only (a `lessons.md` entry is reinforced in place, never deleted). Searched, never read whole. |
| `_docs\implementation-log.md`, `api.md` | first `/a:plan` | Written by `/a:close`. |

### The whole flow

1. **Session starts:** `session.md` is injected once, and every later message gets `turn.md`.
2. **A message arrives:** the agent says its route in one line (answer, small change, plan first, or find the cause).
3. **The user types a command:** only that skill's body (about 1 KB) is read.
4. **Every reply:** ends with three lines: Done, Not done or not checked, Next.
5. **After `/clear`:** `session.md` is injected again, and "Continue <work file path>" resumes from the work file's header, Plan head and Current state; `/a:status` and `/a:status <number>` print the board or one work with no model call, with a Continue line to paste.
