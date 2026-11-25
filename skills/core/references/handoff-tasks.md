# Handoff tasks — work left for a fresh chat

A **handoff task** is a piece of work this chat leaves for the next one: at a phase end, or when a task does not fit in one chat. It is tracked like work, so a fresh chat or a parallel session sees what is open, what is taken, and by whom. Not the same as `.a/shared/handoffs.md`, which records one session *waiting* for another (`shared.md › Handoffs`).

## Where they live

- **The feature file**, under `## Handoff tasks`, one row each: `| # | Task | Status | Picked by | Since | Starter prompt |`. The starter prompt is complete: what to read (full path and `##` heading), what to do, where to stop.
- **The board**, in that feature's block, one row per task that is not done, in the block's item table: `| handoff <#> | <task> | handoff | — | — | <status> | <picked by, since> |`. The board is the one list a fresh chat reads.

## Numbering and order

Top-level tasks are `1`, `2`, `3` in the order they must run. A task that must hand off part of its own work adds a sub-task under itself (`1.1`, then `1.2`; `1.1.1` under `1.1`), never a new top-level one. Order is depth first: `1.1` and `1.2` come before `2`. A task is done only when every sub-task under it is done.

A chat finishes its own task. It adds a sub-task only when the rest truly does not fit (context past about half the window, at a safe point: nothing half-edited, checks run; `../SKILL.md › Pointer and Next`).

## Statuses

`open` · `in progress` (picked by `<session tag>`, since `<time>`) · `handed off to <#>` (waits for its sub-task) · `done` (`<time>`, where the result is).

## Taking one

1. Read the board's handoff rows. Show the user the open and in-progress ones, one line each.
2. An `in progress` task is never taken silently. Name its session and time, and ask whether it was left unclosed. Older than `claim_stale_hours` (config, default 4) with no newer update from its session: say it looks abandoned and offer to take it over.
3. Otherwise offer the next open task in order. On the user's go: claim the feature file and the board (`shared.md › Claims`), re-read both, set `in progress` with this session's tag and time in both, release, then run the starter prompt.
4. On finishing: set `done` in the feature file and remove the board row; when the last sub-task is done, the parent becomes `open` again for its remaining work, or `done` if nothing remains.
