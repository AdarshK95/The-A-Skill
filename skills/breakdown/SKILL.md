---
name: breakdown
description: 'Use when the breakdown hook flags a message, the user types /a:breakdown, or one message holds several separate asks, systems or roles. Splits a big or messy request into its goal, numbered requirements in build order, assumptions and open questions, then stops for the user to confirm. Plans and builds nothing.'
argument-hint: "[the request to break down]"
---

Break the user's message down. Change no code, write no plan, build nothing. The user may have typed or dictated it: never confuse imperfect English with imperfect intent. Your job is to rebuild what they meant, not to judge how they said it.

0. **First line, before any tool call.** The breakdown hook asks for it too; print it once, skip it if it is already printed: `Breakdown: <1 new major task | 1 continuation of "<open work>" | 1 subtask of "<open work>" | 1 side task> and <N> sub-tasks. N counts only the asks the user made in their own words; pasted text, logs, lists and quoted output are material, never sub-tasks, and your own answer items are never counted. A side task is only a short unrelated interruption while open work carries on; a separate piece of work with its own deliverable is a new major task. Read as: <each misheard or informal term and what you took it to be, and any scope you chose that the user did not state, or: nothing to resolve>.` Take the continuity call from turn.md item 2 and do not decide it twice. Any open work shown is a reference only; what the user said just now wins. The user reads this line and can stop you at once.
   **One ask or one deliverable?** It is let through: a long log, file or document with one question about it ("why does this fail", "review this"), a single change or a single study described at length, or answers to an earlier breakdown's questions. End the line with "Continuing." and route it as the session rules say; this skill adds no stop. Answers to an earlier breakdown update that brief (steps 4 to 7) instead of starting a new one. Anything else: go on.
1. **Read for meaning.** Dictated and typed thinking runs on, repeats itself and changes its mind. A later statement overrides an earlier one: keep the later one and note the reversal. Keep everything the user said they want kept.
2. **Show every normalisation.** Each misheard or informal term you map ("R back" to RBAC) is already on the first line's Read as, and is listed again under Assumptions. A name you cannot find in the project (search first) is a question. Never guess a proper noun, a system or a person.
3. **Look before you ask.** Search the code and the records for what the message touches, enough to locate it, not to plan it. What they answer is not a question; cite path:line. Say what you did not open.
4. **Classify every item.** Nothing in the message is dropped.
   - **Goal:** the outcome the user wants. Unrelated outcomes are separate goals (G1, G2), each with its stage: something broken goes to /a:rootcause, something new or changed to /a:plan, a question is answered.
   - **Requirement R<n>:** something that must be true for the goal, one per result that is checked on its own. Do not split what shares one check; do not merge what is checked differently. Number in the order the user said them.
   - **Constraint or non-goal:** what must be kept or avoided ("don't remove the hard coding").
   - **Proposal:** how the user suggested doing it ("check at every login"). Kept as the starting point; the plan may offer a better way with its cost.
   - **Assumption:** what you inferred, each confirm-or-correct.
   - **Open question:** a choice that changes the design which neither the user nor the code settles.
5. **Order.** Each requirement gets Needs: (the R numbers it depends on, or nothing). Order by real dependencies, never a fixed template; say what can be built at the same time.
6. **Gaps.** Add what the goal needs and the user did not say: a permission rechecked where it is enforced, a cache emptied when its source changes, what happens when a step fails or times out, conflicting rules (which wins). Mark each "added" with one line of why. At most three, unless a security or data-loss boundary needs more.
7. **Show the brief**, in this order, nothing else:
   - The count, the same as the first line: "1 major task and N sub-tasks" (the sub-tasks are the R rows below).
   - Goal (or G1, G2 with their stages), in one sentence each.
   - `| R | Requirement | Said or added | Needs |`
   - Constraints and non-goals.
   - Assumptions, one line each.
   - Questions: at most four, each with two or three options, their cost, and a recommended default, so the user can answer "defaults".
   - Build order: one line.
   - Coverage: "Every ask in the message is accounted for", or the sentence you set aside and why.
8. **Stop.** Nothing is written to the records yet. Next: the user confirms or corrects the brief. On their yes, suggest the stage for each goal, and one plan with one Item per goal (when more than two requirements share neither a check nor a file, each becomes its own Item with its own check and Needs:, never a separate plan; a goal that is broken and not yet understood becomes an Item in that plan (Type: fix, no steps yet) and goes to /a:rootcause, whose report is written into the same feature file because it is work in progress; its fix is then planned as that Item's steps); /a:plan takes the confirmed brief as its ask and keeps the R numbers as its R1, R2 … in Done, so verify can check every one. Never start the next stage yourself.
