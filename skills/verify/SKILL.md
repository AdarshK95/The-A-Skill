---
name: verify
description: 'Use when the user asks to check the finished build against the plan and their intent.'
argument-hint: "[work number]"
---

Records: read ${CLAUDE_PLUGIN_ROOT}/skills/docs/SKILL.md first and follow it for every record this step reads or writes.

End-to-end check of the whole build against the plan and the user's intent. Run on request, only at Phase Realign or Verified; at any other Phase name the stage that comes first and stop. Check, do not fix. The build review may already have shown some items with evidence: skip those if nothing changed since. Never run lighter than the header's Tier without the user's recorded word.

**States.** Each result is one of: built (made, not shown working), verified (the outcome observed after the last change to it) or accepted (the user's yes). A check that ran before the last change to what it checks is not verified.

1. **Read** the work file: Plan head, Instructions, Clarifications, Report, Changes, Event log, Verification.
2. **The plan.** Each approved step is in the Event log, and nothing extra was built (compare with the diff, or with the files under Changes when there is no repository).
3. **Your intent.** The Goal, each Constraint, each Done line, each Instruction and each Clarifications answer is honoured. Evidence for each: path:line or a check result. A deviation is named, not fixed.
4. **Checks.** Use the results the build recorded. Run again only what changed since. Look up known failures for the area (project and global patterns, as the docs skill says) and check each for its symptom in the outcome. A check that executed zero tests, skipped them all or could not run is not proven, never verified. "Could not look" (a timeout, an unreadable file, a failed search) is never "nothing found": say what you could not look at. Copy every count and state from the output of a command run in this turn (or, for a check nothing has changed since, from the build's recorded Verification line), never from memory.
5. **What people see.** Look at it yourself when you can reach it; otherwise say "not looked at", why, and add it as an Owner check. For behaviour users see, say whether it was verified where users are or only locally.
6. **Write** one line each under Verification, with its state and evidence (R<n> → check → state on M, L and XL work); checks you cannot run go under Owner checks. Set Phase: Verified only when every line is verified or accepted, and update the header; otherwise run every check you can yourself, list the gaps left, and leave Phase as it was. Record each regression or check that fails as a raw incident (Stage verify), as the docs skill's Failure records say. Show "Scope ok. Lean ok." or the finding. End the reply with "Not tried and why:" and "What this does not prove:", one short line each.
