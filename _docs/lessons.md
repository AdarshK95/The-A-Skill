# Lessons

Contents: one entry per failure pattern or lesson, newest at the bottom; retired entries are marked, not deleted

_Append-only, and the last resort: written by /a:close or a person (or, in Stage 2, the analysis) only when nothing cheaper stops the mistake recurring (a check that goes red, or a rule in constitution.md). Each entry is a failure symptom of this project: what went wrong in how work was done here, and what to do instead. Searched by area, never read whole: /a:plan reads the entries for the area it touches, and /a:review, /a:build-review and /a:verify check each one for its symptom. Newest at the bottom. Nothing is deleted: when an entry's retire condition arrives it gets a `Retired:` line saying when and why, and is no longer checked._

<!-- A failure pattern: distilled from raw incidents (templates/failure-incident.md) whose cause is CONFIRMED; never from a LIKELY or HYPOTHESIS cause. The global store ~/.a-skill/failures/patterns.md uses the same block.
## P-<n> · <symptom family> · <area>
Symptom: <how it shows, in searchable words>
Check: <how to catch it next time>
Cause: <the confirmed cause>
Incidents: F-<id>, F-<id>
Count: <n> · Last seen: <date>
Retire when: <the condition that makes it unnecessary>
-->

<!-- An older lesson (still valid, read like a pattern):
## 13 Nov 26, 05:40 PM — <one-line lesson>
What happened: <in plain words>
Instead: <what to do next time>
Retire when: <the condition under which this is no longer needed — a check exists, a rule is in the constitution, the module is gone>
Activity: <feature file>
-->

## P-1 · A change written at one place without reading the other places that say or read the same thing · skills and plans
Symptom: a new rule, claim or marker contradicts or is never read by another file (a sentence elsewhere says the opposite; a marker is written where the reader does not look; a cap copied bare; a plan edits a file outside code_scope; a claim about another system never checked against its own file)
Check: before writing it, search the whole repository for the topic's words and list every file that says or reads it; check each file a step names against code_scope; for a marker, name the file and section that reads it
Cause: the change was written from the one place the author was looking at, without a search for the other sentences, readers and constraints on the same topic · CONFIRMED
Incidents: F-20261203-03, F-20261203-04, F-20261203-07, F-20261203-09, F-20261203-10, F-20261203-13, F-20261203-14, F-20261203-16
Count: 8 · Last seen: 2026-12-03
Retire when: a plan-review check (or a hook) searches for other text on a changed topic automatically

## P-2 · A new rule or branch written for the normal case only · skills and installer
Symptom: a new rule or branch leaves out a case: what lifts a gate, a fix made without a failing check, a revision's Done lines applied to unbuilt items, a restore branch without the guard the old branch had
Check: for each new rule list the edge cases (lifted, skipped, partial, an old guard) and write what happens in each before showing it
Cause: the rule was worded for the normal case, and its neighbours' guards and exits were not copied or considered · CONFIRMED
Incidents: F-20261203-06, F-20261203-08, F-20261203-11, F-20261203-12
Count: 4 · Last seen: 2026-12-03
Retire when: the skills carry a standing edge-case check in plan self-check, seen to catch one

## P-3 · A record or a check not re-read after an edit batch · records and tests
Symptom: the header, Current state and older Verification lines disagree after a step, or a pin stays green after one of its sentences is removed
Check: after each batch re-read Pointer, Updated, Current state and the Verification history together; count how often a pin's fragment occurs before trusting it, and see it fail
Cause: only the fields the author had in mind were updated, and the short pin fragment was never counted in the file · CONFIRMED
Incidents: F-20261203-15, F-20261203-17
Count: 2 · Last seen: 2026-12-03
Retire when: a hook or script keeps the header and Current state in step; pins are checked for unique matches
