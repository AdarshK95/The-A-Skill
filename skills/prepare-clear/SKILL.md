---
name: prepare-clear
description: 'Prepare the active work for /clear: reach a verified safe point, bring the work file up to date in place, point the next session to what it needs, and mark the work waiting. Run only by the user.'
disable-model-invocation: true
---

Records: read ${CLAUDE_PLUGIN_ROOT}/skills/docs/SKILL.md first and follow it for every record this step reads or writes.

The work file is the only record that carries the work across /clear. Do not write a separate hand-off or add a hand-off section, and do not repeat what earlier sections already say. The next session will not recheck or clean up after you: what you leave is what it starts from.

1. **Reach a safe point.**
   - Finish and prove the unit of work in flight, with its checks, the tests it needs and its cleanup, if that can be done safely in the context left. Everything you touched is yours to prove. Start nothing new and do not move to another stage.
   - If it is blocked, a needed check cannot run, or the context is too tight, stop editing at the safest point that destroys nothing, and record exactly where it stopped. Never rush, and never leave a half-edit unrecorded.
   - If the project is a git repository, read git status (staged, unstaged and untracked). Remove only temporary files you created and can name. Never run git stash, git clean, git reset --hard, a checkout over changes or a forced ref move (branch -f, push --force), and never revert or discard changes to make the tree look clean.
   - Keep "done and proven" apart from "stopped safely, not finished". Never call unfinished or unproven work done.
2. **The work file.** The one this chat is working on; if that is unclear, find it on the board. If two could be the one, ask. If the work so far lives only in the chat (an analysis, a decision, a plan not yet written), create a work file with the /a:plan file shape (Plan head with Goal, Constraints and Done) without running the /a:plan stage.
3. **Bring it up to date, in place.** Write each fact once, in its own section. Keep what is already recorded (decisions, findings, evidence, history); never overwrite or relabel it.
   - Header: Phase, Pointer, Last done, Next, Updated.
   - Event log and Changes: every change made in this chat, with the check that ran and its result, and every dead end with why it was ruled out. Never invent a result.
   - Instructions and Clarifications: every instruction, answer and approved decision from this chat in the user's words, and every question still open.
   - Tasks: every ask from this chat has its row, with its State as it is now.
   - Decisions and Build findings: what this chat decided or found. Verification: results, and what you could not run under Owner checks.
   - User summary: its trails (what happened, what went wrong, decided without you, changes of direction, what can be checked now).
   - The board block and the ledger row show the same Phase as the header.
4. **Current state, rewritten in place.** Only what fits no other section; never repeat the header or the User summary:
   - Read to continue: the exact headings beyond the header, Plan head, User summary top and Tasks that the next session must read, and how to prove the whole work end to end (or where that check is written).
   - Working tree: clean, or the exact files still modified or untracked.
   - Context not recorded elsewhere, or "none".
   - No live value in Current state or anywhere else: write the command that reads a fact about a running system (a process, port, lock, version, service state), never its value.
5. **Check it cold.** As if you had no memory of this chat, read only the header, Contents, Plan head, the User summary's top lines, Tasks and Current state, and confirm every heading named in Read to continue exists. Then confirm:
   - each Current state line appears once (replaced, not added again);
   - the header, the board, the ledger and git status agree;
   - every step the Pointer counts as done has its proof in the Event log or Verification and will not be redone;
   - what remains, what waits on the user, the risks, the ruled-out approaches, the next action and the end-to-end check can be found without reading the whole file.
   Fix any gap in the section it belongs to.
6. **Mark it**, as the last write: in the header, `Waiting for next session: yes, <yyyy-mm-dd hh:mm>` (the actual local time). Mark only this work file. Set its `Updated:` to the same time: the next chat is offered the open work updated last, and this keeps the prepared work the newest.
7. **Reply and stop.** This reply replaces the usual reply footer.
   - Done and proven: "Ready to clear: <title>, <full path>. Run /clear; the next chat will offer to continue it."
   - Stopped safely, not finished: say so first, name what is left or blocked, then give the path and the /clear instruction.
   - Until the user runs /clear, answer further messages only from what is recorded. Edit nothing, run no new checks, start nothing. Remind the user that the context is nearly full, that compaction can lose detail, and that after /clear the next chat continues from this point.
