---
name: plan
description: 'Use when the user wants something new or changed, or a confirmed root cause needs its fix planned, and there is no approved plan. Writes the plan and stops for approval.'
argument-hint: "[what to build]"
---

Records: read ${CLAUDE_PLUGIN_ROOT}/skills/docs/SKILL.md first and follow it for every record this step reads or writes.

Plan the user's request. Build nothing. A small exact change in one place, or a small well-understood change the lite lane covers, never comes here (session rules, ROUTE); if you are here for work that qualifies for it, say why it does not.

**From a root-cause report.** When the subject is a /a:rootcause report, this is a fix plan, written in that report's feature file (no second file: skip creating one in step 2, and add the plan under Report after the diagnosis). A broken goal of a confirmed brief is an Item of that brief's plan: write the plan first with that Item titled "Diagnose <goal>" (Type: fix, no steps yet), and the root-cause report is written into this same file. Its state decides:
- CONFIRMED: the ask is the report's expectation box. The change goes at the origin, never at a cascade link or the symptom. The report's Not the cause goes into Constraints and Non-goals. The user's parked wish is weighed against the cause and kept, adapted or set aside, with the reason. The fix carries a check that fails while the cause is present, run once before the fix so it is seen failing. Ship-first: when the fix is at the origin, needs no open question, its check was seen failing and it is reversible, it is Item 1 of this one plan and its Items heading says Fix first; when other work follows, it is later Items behind a Fix gate (the build skill's Fix gate: the build stops after Item 1's checks pass and goes on only on the user's answer); with no other work there is no gate; say so in the first lines of your reply.
- LIKELY: plan only if the user accepts the risk in their words (recorded under Clarifications), or if step 1 of the plan runs the missing confirmation test before any edit and stops if it fails.
- HYPOTHESIS, NOT FOUND or BLOCKED: do not plan. Send it back to /a:rootcause with what would raise it.

**Tier.** The lowest tier that reviews the change well enough, set by the highest independent risk that applies; signals do not add up, and the crossings .a/project.md lists under normal_crossings do not count. Two risks that interact into a worse failure may raise it one step: name the interaction. Write it in the header's Tier line with the signal that set it, naming its file or decision. Items whose risk differs sharply carry their own tier in their Items heading; the header shows the highest. A symptom that was fixed before and came back goes to /a:rootcause first (history before diagnosis), and its fix plan is at least L. The user may set it at the gate; write their reason in one line. It is never lowered afterwards except by the user's word or a scope they removed.
- S: a local change in one module; no shared callers, no contract change.
- M: several connected files or modules, shared callers, or a contained contract or signature change (ordinary multi-file work, reviewed).
- L: risky mechanics: a permission or security boundary, shared state or concurrency, caching, ordering or time, a data migration, production data or pipelines, a behaviour a code review cannot see (prompts, model settings), a complex contract, or a plan that contradicts a logged decision.
- XL: a new subsystem or a major change across the system's architecture.
Never go above L on your own without a new subsystem or the user's word; you may recommend a higher tier by naming the concrete risk.

**What each tier writes.** Each tier adds to the one before; a section that would say nothing is left out.
- S: Plan head; under Report a brief What exists today, Proposed change as flat numbered steps, Verification (with Owner checks). The read tables, Fit, Alternatives and Items only if a shared caller or a boundary turns up.
- M: + the caller inventory, Reuse candidates, Alternatives (including "do less"), Impact, R<n> → check in Verification; Items only when there are two or more slices.
- L and XL: the full set below, with every read table and Requirements.

**Count first.** Before reading any code, count the independent deliverables in the ask (or in the confirmed brief): one that could ship alone, with its own check, sharing no file with another. More than two, or a draft past 12 steps once step 6 is written: split it into Items in this one plan, one Item per deliverable with its own check and Needs:, and say so in the first lines of your reply; never into separate plans or feature files. The user can say keep together; record that under Clarifications.

1. **Read.** Find the code the ask touches: search, then read what matters. If .a/project.md exists, read it; the records folder is its docs value (default _docs). Read <docs>/constitution.md whole. Search <docs>/decisions.md and deferred-decisions.md for the touched area, not whole, and look up known failures (project and global patterns) as the docs skill says; a lesson whose retire condition has arrived is marked retired. Every statement about the code cites path:symbol or path:line, or says UNVERIFIED. By tier, fill:
   - Trace: `| # | Where (path:symbol) | What arrives | What leaves | Notes |`, one row per hop from where the request enters to where the result leaves; a hop you did not open is not a row.
   - Caller inventory: `| Changing | Callers and consumers (path:symbol, found by search) | Accounted for in the plan? |`, the whole repository including tests and scripts; an unaccounted caller is a finding.
   - Boundaries: `| Boundary | Where | Risk if the change is wrong |`, where data changes shape, is stored or cached, checked for permission, ordered or timestamped, or touched by more than one actor; each gets a line in Impact.
   - Neighbour read: before a change that runs beside, calls, replaces, supervises or shares state with an existing system (a process, service, plugin, job or store), read that system's lifecycle code end to end (start, stop, restart, the lock or state it holds, its failure paths) and list it under Boundaries as "Neighbour read: <path:symbol, …>". A plan beside an existing system with no Neighbour read is not ready.
2. **Create the work file** <docs>/activity/<yyyy>-<mm>/<yyyy>-<mm>-<dd>/<nn>-<slug>.md from ${CLAUDE_PLUGIN_ROOT}/templates/work.md (today's date; nn is the next two-digit number in that day's folder). Its number n is the highest number on <docs>/board.md and in every month's _ledger.md, plus one; never from memory. Fill the header (Feature, Area, Session, Type, Mode, Opened). Put the user's words under Instructions as I1; when the ask came through a confirmed /a:breakdown brief, add the brief under it and keep its R numbers as the plan's R numbers, whatever the tier. Add its row to that month's _ledger.md and its block under Planned on the board; create either from ${CLAUDE_PLUGIN_ROOT}/templates/ledger.md or board.md if missing. First plan in a project: create .a/project.md from ${CLAUDE_PLUGIN_ROOT}/templates/project.md, and in <docs> the missing records from their templates (board.md, constitution.md, decisions.md, deferred-decisions.md, lessons.md, implementation-log.md, api.md); fill code_scope and the check command from what you found and list them under Constraints.
3. **Context**, written once: the constitution rules and lessons that bind this work and the decisions that bear on it, with references.
4. **Plan head**, in its place right under Contents (the template's order; never moved). Goal: the outcome the user would recognise, what it is for, and what must be true for the result to serve it. Constraints (user said, project rule), Non-goals, Assumptions (verified, unverified or awaiting the user), Done (one check per requirement, R1, R2 … from M), Open goals. Copy every unmeasured goal word as an open goal.
5. **Evaluate**, and write its results to the work file now, before any question in step 9 is asked; a plan that stops at Phase Clarify still has them.
   - Fit: each part of the idea is already supported (cite), supported with a change (cite what changes), or new; say which parts the constitution or a logged decision bears on.
   - Alternatives (M and above), under Report: at least one way other than the obvious one, including the "do less" version, each with what it costs. When a blocking question keeps you from choosing, list them and say what stays undecided and which answer decides it; do not lock in a winner early.
   - Shape: never choose an architecture, data-shape or scope question for the user; present it as options with what each costs. Decide everything else and record it as a decided block under Clarifications.
   - Reuse candidates (M and above), under Report: for every new function, route, query, component or config path, search by meaning and by name, the whole repository, and the tool's own commands and features (its CLI, status or metrics commands, settings): `| Need | Candidate (path:symbol) | Match (exact, close, pattern, none) | Decision |`. Exact: use it. Close: extend it in place for all callers. Pattern: follow it. None: new, with why.
6. **Report**, under Report, beside the Alternatives and Reuse candidates written in step 5. Each part below is a ### subsection of Report; never add a ## section the template does not have. The header already holds Tier and Type, the Plan head holds the goal, non-goals, assumptions and Done, and Clarifications holds every question and choice: do not repeat them here.
   - What was asked: one or two sentences; where it was ambiguous, the reading taken and why.
   - What exists today: the code as it is, cited, the baseline a stranger would need.
   - Assessment: whether the idea is sound as stated, what the code supports and does not, and what it costs.
   - Instruction check: one line per instruction in force: honoured (where), a deviation (with the question that proposes it), or a question.
   - Solution quality: robust, tactical or quick fix, and what a well-run team would do.
   - Proposed change: the items, each a slice that runs through every layer it needs and can be shown working on its own, with Needs: (the items that must be finished first, or nothing) and numbered steps, each one unit of work with its files and its check. One change that fans across the codebase is the exception: the new form beside the old, callers moved in batches, the old removed last. Then one Build order line a person can read: what starts first, what can be built at the same time (items that need nothing from each other and share no file), what waits. Name the riskiest step.
   - Impact: what else the change touches (callers, consumers, stored data, caches, permissions, concurrent paths), each handled or accepted as a risk with why; what could break; what is reversible.
   - Live facts (read at use, never stored): `| What | Command that reads it | Used at |`, one row per fact about a running system (a process, port, lock, version, service state) the plan relies on; no value column. A value written as a fact anywhere in the plan is a defect.
   - Verification: the checks (each proves a Done line; none is added for comfort), and the one check left behind if none exists; R<n> → check from M; Owner checks for what the agent cannot run.
   - After the change, when the user will see something: what they will see.
   - Requirements (L and XL): for every output another step consumes, its valid shape and the visible failure when it is missing or malformed.
   - Decisions needed: the open questions, named by subject; the questions themselves are the open blocks under Clarifications.
7. **Review the plan** at M and above, or when /a:review's triggers hold, before the user sees it: read ${CLAUDE_PLUGIN_ROOT}/skills/review/SKILL.md and follow it. While a question that changes scope, target, ownership, architecture or acceptance is open, the review checks only the premise; the full review runs after step 9 has its answer. A finding can change the Goal, Constraints or Done: put the change to the user and record the answer under Clarifications.
8. **Settle the goals.** Take each open goal back to the user with what the code showed. Say what you understood, how it would be done and how it will be measured, and get a yes. Write the measure into Done. If the user still cannot say, write your reading under Assumptions as awaiting the user, keep the goal under Open goals (/a:build stops on it) and say so.
9. **Questions** that block the plan: ask them as the session rules say, and record each, with its answer, under Clarifications as it arrives. More than five in one round means the ask is unclear (ask the root questions first) or the work is big (split it into Items).
10. **Self-check** before showing the plan; fix what fails:
    - every step traces to a sentence in What was asked or to an approved finding;
    - a fix plan names its root-cause report and its state, and changes the origin; a fix with other work after it has Fix first in its Items heading;
    - every file a step names exists at that path, and every cited function, type or endpoint has the shape described;
    - anything that runs beside an existing system has its Neighbour read listed;
    - no live value is stated as a fact: each is a Live facts row with its command;
    - the deliverables were counted first, and the plan was split into Items when the count or the step total called for it;
    - the caller inventory is complete, each caller handled (M and above);
    - no step contradicts the constitution or reverses a decision without saying so and asking;
    - the tier is the one its highest signal sets, and that signal names a file or a decision;
    - Reuse candidates covers every new symbol, route, query or config path, each none with a reason (M and above);
    - no step adds a second path to something an existing path reaches, or a varying literal outside configuration;
    - every item has Needs:, the Build order agrees with it, items built at the same time share no file, and Pointer's N is the real step count;
    - every step has its check, together they cover the change, and each names its failure cases and what the user sees then;
    - at M and above, the Alternatives (with the "do less" version) and Reuse candidates written in step 5 are there (this check does not write them);
    - every option offered has its cost on each side and one line saying which way you lean;
    - nothing a person reads names a thing by a code alone.
11. **Show**, in your reply, the line "Scope ok. Lean ok. Open goals: none." or the finding, and write the plan part of the Scope check and Lean check header lines. Scope: every step traces to the ask. Lean: nothing duplicates what exists.
12. **Stop.** Phase: Clarify while any question blocks the plan (Next names them first); Phase: Gate when none does. Pointer: step 0/N, Next: the open questions, else the user's approval. Write the User summary's two top lines and its trails. Before approval, fix the plan in place (no amendment sections); after approval, a change is a dated revision under Report and goes back to approval. The user approves by /a:build or by saying so, which freezes Goal, Constraints and Done.
