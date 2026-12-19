# A message while work is running or open

Read when a message arrives while you work ("The user sent a new message while you were working"). A fresh message while this chat's work is still open (a plan waiting, a build part done, a task not yet finished and handed over) runs breakdown steps 1 to 7 first; breakdown step 8 then uses this file's table and choices for each goal. It works with or without hooks: the breakdown hook points here when it runs, and breakdown step 0 points here when it does not. A slash command sent mid-run is a message like any other.

**The rule.** Finish what you started, prove it and hand it over. A new message never stops, pauses or drops open work without the user's word; when unsure, ask whether to stop the current task or pin it.

1. **An answer first.** If the message answers an open question (in Clarifications, a brief or your last reply), record it as that answer and go on. It is not a new ask.
2. **The note.** Before any tool call, print the note in its own fenced block (three backticks, no language), never mixed into the reply text, like the Breakdown block:
   ```
   Mid-run message
     Label:      <Redirect | Add to current | Next goal | Separate task | Quick question | Unclear>, size <S | M | L>
     Ask:        <the ask, a short phrase in the user's words>
     Read as:    <your reading of an informal word, or: nothing to resolve>
     Continuing: <what carries on, or: stopped at <step> because <why>>
     Recorded:   <T number, I number>
   ```
   Then the Plan line below the note, as ${CLAUDE_PLUGIN_ROOT}/hooks/plan.md says.
3. **Record it.** One row in the Tasks section of the feature file in use (the docs skill's Tasks), the moment it is sorted.
4. **No feature file yet.** Ask once, when the second ask arrives (not on every message), whether to keep the asks in the reply footer only; on yes create no file, and the asks become the first Tasks rows if the work grows into a plan.
5. **Act by its label.** Size: S is done in minutes and touches no file the main work changes; M is a real change on one stack with no open design question; L is a new system, several stacks, a migration or an open design question.

| Label | Test | Action |
| --- | --- | --- |
| Redirect | it changes what the current step should produce, or makes its output wrong | stop at the next safe point, say what changes, re-plan the step |
| Add to current | same deliverable, a new requirement, no conflict | a new R in the current goal, at its place; no stop |
| Quick question | answered in seconds | answer in one line; the work goes on |
| Separate task, S | small and unrelated, needs real work | a background subagent (step 6); show its result when it returns |
| Next goal, S | small, its own deliverable, after the current one | a queued Tasks row, done after the current task without a question; say so in the note |
| Next goal or Separate task, M or L | its own deliverable | never started mid-run: put it to the user at once (step 7) |
| Unclear | you cannot tell | keep reading; pause before any write it could affect; ask once |

   Weigh where the main work stands: near its end, finishing first costs the user little; early, a side task waits less in a subagent.

6. **Subagents for side tasks.** One per independent side task that shares no file with the main work or with another subagent; group side tasks that read the same area; no fixed number. Use an agent type without file-writing tools; a change is returned as a proposal for the user's approval. Never commit; never skip a stage approval. Only you write the Tasks row: running, then result not shown, then done once the result is in your reply.
7. **A big separate ask.** Say: "This seems to be a different task than the one I'm doing." Recommend a separate feature for a big one (mixing complicates the build) and offer:
   - (a) A subagent plans it now as a new feature, and I report back. You reserve its number first (its board block and ledger row, one at a time) and give the number and path in the brief; use a write-capable agent. The subagent follows /a:plan but skips the board and ledger writes, the review and the questions, and returns the questions as text. You then run /a:review and ask the questions before presenting the plan.
   - (b) Queue it in this feature, handled after the current task is finished and proven: a later Item here, the one exception to one goal per feature file.
   - (c) A separate session: write its feature file and the starter prompt "Continue <full path>"; a handoff note only for a huge feature that relates to this work or needs this chat's context.
   Weigh the recommendation by how far the current work is, the context used, and any priority the user stated. Word it for the user's app: one chat with no parallel sessions, (a) or (b); the VS Code extension or the desktop app, where a second session is easy, (c); a terminal, (c) means a second terminal. When you cannot tell the app, ask once. Do what the user picks.
