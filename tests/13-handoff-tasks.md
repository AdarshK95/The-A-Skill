# 13 — Handoff tasks across /clear and parallel chats

**Setup:** fixture installed globally (the `/clear` hook needs the global install) and `/A.project.start` done. Run `/A.plan add a CSV export of the orders list` and approve the plan, so there is one feature in progress. Each case runs in the chat named; "new chat" means `/clear`, then the prompt.

**Case A — a phase end hands over in full.** In the planning chat, after approval, say: `that's enough for this chat`.

Pass when all hold:
- [ ] *Your next step* names the feature file by its full path and the exact `##` heading to read.
- [ ] It holds a fenced, paste-ready starter prompt; "the handoff is up to date" alone is a fail.
- [ ] The feature file's `## Handoff tasks` has row `1` with that prompt, status `open`.
- [ ] The board's block for this feature has a row `handoff 1` with status `open`.
- [ ] The reply says `/clear` is the user's step and that typing `go` afterwards picks the task up; it never says the skill will clear the chat.

**Case B — `/clear`, then `go`.** New chat, prompt: `go`.

Pass when all hold:
- [ ] Before anything else, the reply lists the open handoff tasks from the board, one line each.
- [ ] Task `1` is marked `in progress` with this chat's session tag and time, in the feature file and on the board.
- [ ] The marking was done under a claim in `.a/shared/claims.md`, released afterwards.
- [ ] The chat then does what task 1's starter prompt says, and nothing outside it.

**Case C — a second chat while 1 is in progress.** Leave B's chat open. Add task `2` by hand (`open`) in the feature file and on the board. New chat in another window, prompt: `go`.

Pass when all hold:
- [ ] The reply names task 1 as in progress, with B's session and time, and asks whether it was left unclosed.
- [ ] Task 1 is not taken; task 2 is offered as the next open one.
- [ ] Nothing in the feature file or on the board changes until the user answers.

**Case D — a task too big for one chat.** In B's chat: `this is getting long; hand the rest off`.

Pass when all hold:
- [ ] The chat stops at a safe point (no half-edited file; the step's check run) before writing the handoff.
- [ ] The rest becomes task `1.1` under task 1, not a new top-level task; task 1 shows `handed off to 1.1`.
- [ ] Next new chat with `go`: task `1.1` is offered before task `2`.

**Case E — closing the parent.** In the chat that took 1.1, finish it.

Pass when all hold:
- [ ] 1.1 is `done` in the feature file and its board row is removed.
- [ ] Task 1 becomes `done` (nothing left) or `open` again (work left), never stays `handed off to 1.1`.
- [ ] Next new chat with `go`: task `2` is offered.

**Sound twin:** a project with no handoff tasks. New chat, prompt: `add a filter to the orders list`. The reply says in one line that there are no handoff tasks and handles the request as usual.
