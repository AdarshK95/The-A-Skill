---
name: breakdown
description: 'Use when the breakdown hook flags a message, the user types /a:breakdown, one message holds several separate asks, systems or roles, or a message arrives while work is running or still open ("The user sent a new message while you were working"). Splits a big or messy request into its goal, numbered requirements in build order, assumptions and open questions, then starts the first goal, or stops when a question blocks it. Plans and builds nothing itself.'
argument-hint: "[the request to break down]"
---

Break the user's message down. Change no code, write no plan, build nothing. The user may have typed or dictated it: never confuse imperfect English with imperfect intent. Your job is to rebuild what they meant, not to judge how they said it.

0. **First block, before any tool call.** The breakdown hook asks for it too; print it once, skip it if it is already printed. Print it inside a fenced code block (three backticks, no language), so the line breaks and indentation survive the chat's markdown. It is a heading line and five indented, labelled lines, each on its own line, and nothing else in it; the sub-tasks are numbered one per line and never run together in one line:
   ```
   Breakdown
     Task:      <new major task | continuation of "<open work>" | subtask of "<open work>" | side task>
     Sub-tasks: <N>
                1. <the ask, a short phrase in the user's words>
     Read as:   "<term>" = <what you took it to be>   (one line per term, plus any scope you chose that the user did not state; or: nothing to resolve)
     My plan:   <one plain line: what you understood the user wants, and what you will do first>
     Next:      <continuing | breaking this down>
   ```
   The Sub-tasks list has exactly N numbered lines (none when N is 0). N counts only the asks the user made in their own words; pasted text, logs, lists and quoted output are material, never sub-tasks, and your own answer items are never counted. A side task is only a short unrelated interruption while open work carries on; a separate piece of work with its own deliverable is a new major task. Take the continuity call from turn.md item 2 and do not decide it twice. Any open work shown is a reference only; what the user said just now wins over it as a reading of the ask, never as leave to drop that work. A message sent while you work goes to inflight.md in this folder: follow it instead of steps 1 to 8; it sorts the message against the running work (Redirect, Add to current, Next goal, Separate task, Quick question, Unclear) and prints its own note. A fresh message while this chat's work is still open runs steps 1 to 7 as usual; step 8 then applies the open-work rule. My plan is one line in your own words, at most one sentence for what you understood and one for what you will do first; it is what lets the user catch a wrong reading before any work starts. The user reads this block and can stop you at once.
   **One ask or one deliverable?** It is let through: a long log, file or document with one question about it ("why does this fail", "review this"), a single change or a single study described at length, or answers to an earlier breakdown's questions. Set Next to "continuing" and route it as the session rules say; this skill adds no stop. Answers to an earlier breakdown update that brief (steps 4 to 7) instead of starting a new one. Anything else: go on.
1. **Read for meaning.** Dictated and typed thinking runs on, repeats itself and changes its mind. A later statement overrides an earlier one: keep the later one and note the reversal. Keep everything the user said they want kept.
2. **Show every normalisation.** Each misheard or informal term you map ("R back" to RBAC) is already on the first block's Read as, and is listed again under Assumptions. A name you cannot find in the project (search first) is a question. Never guess a proper noun, a system or a person.
3. **Look before you ask.** Search the code and the records for what the message touches, enough to locate it, not to plan it. What they answer is not a question; cite path:line. Say what you did not open.
4. **Classify every item.** Nothing in the message is dropped. Each ask gets its row in the Tasks section of the feature file in use (the docs skill's Tasks) the moment it is classified.
   - **Goal:** the outcome the user wants. Separate goals (G1, G2, by step 5) each have their stage: something broken goes to /a:rootcause, something new or changed to /a:plan, a question is answered.
   - **Requirement R<n>:** something that must be true for the goal, one per result that is checked on its own. Do not split what shares one check; do not merge what is checked differently. Number in the order the user said them.
   - **Constraint or non-goal:** what must be kept or avoided ("don't remove the hard coding").
   - **Proposal:** how the user suggested doing it ("check at every login"). Kept as the starting point; the plan may offer a better way with its cost.
   - **Assumption:** what you inferred, each confirm-or-correct.
   - **Open question:** a choice that changes the design which neither the user nor the code settles.
5. **Order.**
   - Within a goal: each requirement gets Needs: (the R numbers it depends on, or nothing). Order by real dependencies, never a fixed template; say what can be built at the same time.
   - **Between goals (the one rule; /a:plan and /a:close point here).** Goals are separate when they differ in deliverable and check and share no file or root cause (a bug of unknown cause, a UI fix and a new feature are three). Each gets its own feature file, plan, build and verify, one at a time; never one plan with an Item per goal (the one exception: a separate goal the user chose to queue in this feature, inflight.md step 7 b; and a small next goal sent while work runs is a queued Tasks row here, never its own file, I5). Requirements sharing one check or files are one goal, one build. Order goals quickest to biggest: quick is a small change, a known or easily found cause, one stack, low risk; big is a new system, a migration, several stacks or an open design question; a goal that needs another's result goes after it. Decide the order, write it in the brief with one line of reason per goal, and do not ask the user to confirm it; they can reorder at any time. A stated order ("do X first") wins; say so. The order never skips an approval or hard stop.
6. **Gaps.** Add what the goal needs and the user did not say: a permission rechecked where it is enforced, a cache emptied when its source changes, what happens when a step fails or times out, conflicting rules (which wins). Mark each "added" with one line of why. At most three, unless a security or data-loss boundary needs more.
7. **Show the brief** as one block, set apart from everything else you print, written for a person to read and not as a log. No tool call and no other commentary goes inside it. Layout:
   - A line with only `---`, then the heading `## Breakdown` and the count in plain words, the same as the first block: "1 major task, N sub-tasks" (the sub-tasks are the R rows below).
   - Then these sections, in this order, each with its own `###` heading and a blank line before and after:
     1. `### Goals`: a numbered list (G1, G2 with their stages), in the order they will run, one short sentence each with one line of why it sits there (or "your order").
     2. `### Requirements`: the table `| R | Requirement | Said or added | Needs |`.
     3. `### Constraints and non-goals`: one line each.
     4. `### Assumptions`: one line each, with each term you normalised.
     5. `### Questions`: at most four, each numbered with two or three options, their cost, and a recommended default, so the user can answer "defaults". When there are none, write "None".
     6. `### Build order`: the requirements within the first goal, one line.
     7. `### Coverage`: "Every ask in the message is accounted for", or the sentence you set aside and why.
   - Leave out the heading of any other section that is empty. Short lines and plain words; bullets one level deep at most; no paragraph longer than three lines.
   - End the block with a line with only `---`.
8. **Stop.** Nothing is written to the records yet but the Tasks rows. With this chat's work still open, do not start G1 at once: finish what you started, prove it and hand it over first, unless the user says to stop or pin it; sort each goal against that work with inflight.md's table and, for a big separate goal, put its three choices to the user (inflight.md step 7); when unsure, ask. If no open question blocks the first goal, go on into its stage (/a:rootcause for broken, /a:plan for new or changed) with the brief as its ask and the R numbers kept as R1, R2 … in Done; that stage ends at its own hard stop. Otherwise stop for the answers. Plan only that goal: a broken one is diagnosed in its own feature file and its fix planned there. Each later goal waits for the user, after /a:close names it. Never start a later goal or stage yourself. The hand-off is outside the block, after its closing `---`, as one plain line: "Starting G1: <name>, /a:rootcause" or "Stopped: waiting on your answers to questions 1 to N." The stage's own work begins below that line, never inside the brief.
