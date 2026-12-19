---
name: verify
description: 'Use when the user asks to check the finished build against the plan and their intent.'
argument-hint: "[work number]"
---

Records: read ${CLAUDE_PLUGIN_ROOT}/skills/docs/SKILL.md first and follow it for every record this step reads or writes.

End-to-end check of the whole build against the plan and the user's intent. Optional: nothing waits for it and the work is already considered closed after a clean build review. Run on request, only at Phase Review_ok; at any other Phase name the stage that comes first (at pending_realign, /a:build) and stop. Check, do not fix. The build review may already have shown some items with evidence: skip those if nothing changed since. Never run lighter than the header's Tier without the user's recorded word.

**States.** Each result is one of: built (made, not shown working), verified (the outcome observed after the last change to it) or accepted (the user's yes). A check that ran before the last change to what it checks is not verified.

1. **Read** the work file: Plan head, Instructions, Clarifications, Report, Changes, Event log, Verification.
2. **The plan.** Each approved step is in the Event log, and nothing extra was built (compare with the diff, or with the files under Changes when there is no repository).
3. **Your intent.** The Goal, each Constraint, each Done line, each Instruction and each Clarifications answer is honoured. Evidence for each: path:line or a check result. A deviation is named, not fixed.
4. **Checks.** Use the results the build recorded. Run again only what changed since, choosing the checks as ${CLAUDE_PLUGIN_ROOT}/skills/docs/checks.md says. The cap on added tests (the build skill, step 5) does not limit this check, the invariants or the known-failure look-up. Look up known failures for the area (project and global patterns, as the docs skill says) and check each for its symptom in the outcome. A check that executed zero tests, skipped them all or could not run is not proven, never verified. "Could not look" (a timeout, an unreadable file, a failed search) is never "nothing found": say what you could not look at. Copy every count and state from the output of a command run in this turn (or, for a check nothing has changed since, from the build's recorded Verification line), never from memory.
5. **What people see.** Look at it yourself when you can reach it; otherwise say "not looked at", why, and add it as an Owner check. For behaviour users see, say whether it was verified where users are or only locally.
6. **Write** one line each under Verification, with its state and evidence (R<n> → check → state on M, L and XL work); checks you cannot run go under Owner checks. When every line is verified or accepted, Phase stays Review_ok and the header is updated; a line that could not be run (an Owner check) stays Review_ok with the gap listed, since /a:build cannot fix it; a check that fails or a regression sets Phase: pending_realign and Next names it, since that is a gap for /a:build. Run the checks that cover the work yourself first (${CLAUDE_PLUGIN_ROOT}/skills/docs/checks.md). Record each regression or check that fails as a raw incident (Stage verify), as the docs skill's Failure records say. Tell the user a scope or lean finding in a plain sentence; say nothing about them when both are clean. End the reply with "Not tried and why:" and "What this does not prove:", one short line each.
