---
name: close
description: 'Use only when the user says the work is finished. Records any lesson and closes the work.'
argument-hint: "[work number]"
---

Records: read ${CLAUDE_PLUGIN_ROOT}/skills/docs/SKILL.md first and follow it for every record this step reads or writes.

1. **Check.** Phase is Review_ok, the header's Build review is Sound, Sound (Owner checks open) or Sound once fixed with no open gap, every Blocker and Major in Findings is fixed, contested, declined by the user or escalated and answered, and every Owner check is done or waived by the user. The user's word is that record: "skip verification and close" or a plain "close" waives every open Owner check (write "waived by the user"); "verified" records them as done by the user. /a:verify is never required. If /a:verify was run, each of its lines is verified or accepted. If not, say what is missing and stop.
2. **Lesson, once.** Did this work correct a wrong belief about how the system behaves, or did the user stop a drift? If so, take the cheapest rung that holds:
   - Nothing: it would not recur.
   - A check that goes red if it recurs. Trust it only after you saw it fail.
   - A standing rule: propose its wording for <docs>/constitution.md. The user adds it.
   - A failure pattern: patterns are written at once by the stage that confirms a finding; close only catches up this work's raw incidents still pending with a CONFIRMED cause, joining each as the docs skill's Joining a pattern says (its store, the shape of patterns.md); incidents already merged into a pattern by the recording stage are left as they are. A lesson with no raw incident behind it keeps the older shape (date, what happened, instead, retire when).
3. **Close.** Make sure each finding that was not applied (contested, declined, escalated or left open by the user) is recorded in the file with who decided and why. Set Phase: Closed and update the header; the line under Contents becomes "Closed record; follow-up work starts a new feature with Continues: #<n>". Move its board block to Finished with a one-line result, set its ledger row to closed, add a row to <docs>/implementation-log.md, and update <docs>/api.md if a contract changed. Report the result in one line: what the user now has; then name each raw incident of this work still pending. When the work came from a brief with more goals, say which goal is next in the brief's order and why in one line, and stop; never start it. The order is breakdown step 5's, not restated here.
