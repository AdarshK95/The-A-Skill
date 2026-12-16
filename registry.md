# /A.* commands — by stage

Type `/A.` and keep typing: the picker filters on any word in a name (`/A.scope` and `/A.drift` both find the scope/drift check). No command typed means **auto** — say what you want and the right command runs. A mistyped command also lands in auto. In an agent that lists skills instead of commands, each command is the skill of the same name in lower case with hyphens: `/A.plan` is `a-plan`.

## rootcause — find why, before deciding what

| Command | Does |
|---|---|
| `/A.rootcause <what went wrong>` | Understand your account (symptom, expectation, your insights, what you want next — kept apart); observe the real artifacts; run reverse, forward and zoom-out passes in parallel, each to an origin; check coverage for gaps along the path, lateral and vertical; reconcile; confirm by a test. Output: the cause at CONFIRMED or LIKELY with its condition and chain, what was ruled out, your insights with verdicts — or an honest "not found" with what would find it. Never a fix |
| `/A.rootcause.m` · `.l` · `.xl` | The same at the depth you choose; plain `/A.rootcause` chooses from the signals and escalates when a shallower pass doesn't close |

## plan — decide what to do

| Command | Does |
|---|---|
| `/A.plan <idea>` | Plan something new — or, from a root-cause report, plan the fix at the origin where the passes converged |
| `/A.plan.realign <what>` | Realign the plan to what exists: continue or change built work; baseline, drift, remaining steps. Reopens a closed feature |
| `/A.plan.scope_check_drift_check` | Runs on its own before every plan is shown and after every build, and always says its result. Scope check / drift check: has the work outgrown its type (promote or demote); has the plan drifted from the ask, or the code from the plan |
| `/A.plan.lean_overcomplication_check` | Runs on its own before every plan is shown and after every build, and always says its result. Is the plan lean: duplication, speculative generality, reuse missed, hardcoding |

## review — fresh eyes before building

| Command | Does |
|---|---|
| `/A.review` | Fresh-eyes review of the current plan; effort chosen by the rubric. Paste reviewer comments and it triages them instead. Something already built goes to `/A.build.review` |
| `/A.review.m` · `/A.review.l` · `/A.review.xl` | The same review at the effort you choose |

## build — make it

| Command | Does |
|---|---|
| `/A.build` | Build the approved plan step by step: look around before each edit, wire and check after; realign and simplify inside |
| `/A.build.resume` | Pick up an interrupted build: tracker read, done steps verified against the files, continue at the pointer |
| `/A.build.review` | Is it really built, and is it what you asked? Fresh reviewers get your own words and the code — not the builder's account — and run three passes in parallel: intent (your words → the need → the plan → the code), forward (each promised behaviour followed to where it lands), reverse (each protected thing traced back to every way in, including code the build never touched). Output: Sound / Sound once fixed / Shallow / Off target, with where each rule is enforced, what was decided without you, what was not examined. Never a fix. Depth chosen from what the build touched |
| `/A.build.review.s` · `.m` · `.l` · `.xl` | The same build review at the depth you choose. `.s` is the quick check: one reviewer, the places that matter most for what you asked, and it says what it left out |

## verify · close — prove it, finish it

| Command | Does |
|---|---|
| `/A.verify` | Run the checks, tick requirements with evidence, diff the build against the plan |
| `/A.close` | Finish the feature: ledgers, element histories, board to Finished |

## project — manage and see

| Command | Does |
|---|---|
| `/A.project.start` | Make this folder a project (one confirmation) |
| `/A.project.status` | Where are we, what is pending, what is next — from the files. The same answer is always open as a page: `docs/pages/index.html`, rebuilt every time the skill writes (`/A.show` opens it live) |
| `/A.show` | Open the project pages live: builds them, starts the page server, opens the browser. Stop: the command it prints; the page's **Help** section has every start/stop command and the address |
| `/A.project.repair` | Bring this project up to the installed version: missing config keys, the always-on block, old helper-script copies; reports first, fixes after you confirm |
| `/A.project.board` | The tracker: planned, in progress, finished, deferred, to do |
| `/A.project.map` | The visual map of the system's elements and connections, with state; `/A.project.map <element>` pulls the thread: everything that happened to it, in order |
| `/A.project.drift` | Documents, decisions, elements and map versus the code |
| `/A.project.list` | All projects on this machine and how they depend on each other |

## skill — the tool itself

| Command | Does |
|---|---|
| `/A.skill.update` | Check for a newer release; install after you confirm |
| `/A.skill.repair` | Check the installed files against the release; restore after you confirm |
| `/A.skill.uninstall` | Remove the skill's own files after you confirm; never your projects' data |
| `/A.skill.subskills` | Other skills as plug-ins of this one: `add <folder or link>` (listed, or fitted into the flow after one read), `fit <name>`, `list`, `remove <name>`. They live in one folder outside the method, are read only when the work needs them, and never change the flow. Dropping a skill's folder into `~/.a/subskills/` works too |
| `/A.skill.help` · `/A.help` | This page |
