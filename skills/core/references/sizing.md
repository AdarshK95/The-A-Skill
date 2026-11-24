# Sizing — how much review a piece of work gets

The tier is computed at the end of Evaluate from what Reading found, not from how the request was phrased. A one-line bug report that touches a function with twelve callers is not small.

## Signals

Start at **S**. Each signal that applies moves the tier up one step; stop at **XL**.

| Signal | Why it raises the tier |
|---|---|
| A function or module you will change has callers outside the file you are editing | A fix in one caller's path can leave siblings broken |
| A contract changes: API shape, payload, schema, stored format, event name | Consumers you cannot see depend on it |
| The change touches cache, permission, authentication, timestamp or ordering logic | These produce stale or wrong results silently |
| The change touches concurrency: multiple tabs, users, workers or retries acting on the same state | Races do not show in a single-path test |
| The plan contradicts, extends or reinterprets an entry in the decisions log | The earlier reason must be weighed, not overwritten |
| More than one module or layer changes in the same activity | Cross-module effects are where plans drift |
| New subsystem, new design document, or an extend activity where drift between doc and code is large | The design itself needs fresh eyes before detail |

Limits come from settings (`~/.a/settings.md`, overridable per project): `review.default_floor` is the lowest tier; `review.max_tier` is the highest the rubric may choose on its own; `review.auto_tier: off` disables the rubric and uses the floor unless the user sets a tier. The user may set the tier directly at the gate in either direction, or run `/A.review.m` / `.l` / `.xl` to review at a chosen effort; record `Tier: M (user override, rubric said XL)`. The report always says the tier and the signals, in one phrase in chat ("touches shared code and two contracts, so I'll have it reviewed in depth first"), so the user can change it before anything runs.

## Direct changes — the same flow at its smallest

The stages scale with the work, and at the smallest size they fit in one turn. This is not a second path: it is Start, Read, the build and its check, each in its shortest form, for work whose plan is already in the user's words. "Make the Save button blue", "rename this label", "raise the page size to 50": a report and a gate would only say the request back.

A change is **direct** when all of these hold, **checked in the code, not read from the phrasing**:

1. **The ask names the change and its result.** Nothing is left to choose: no open point survives the filter (`clarify.md`), neither a question nor a choice that had a real alternative.
2. **No signal above applies**, nothing in `lean.md › When not to be lean` is touched, and the project asks for no second approver (`approval.second_reviewer`).
3. **It stays local:** one element, a few small steps, inside `code_scope`; every user of what changes was found by the look-around (`build-check.md › Before editing a symbol`) and is unaffected.
4. **It is not a wrong behaviour with an unknown cause.** That is `/A.rootcause`, however small the likely fix looks.

Then, in one turn:

- **Start** as written (project, shared folder, `code_scope`, constitution), except that nothing is created: no folder, no activity file, no board block.
- **Say the reading in one line before the edit:** "Direct change: the Save button's colour, in `ui/Button.css`; nothing else uses that rule." The user's exact request is the approval; there is no separate "go".
- **Build it as any step is built** (`build-check.md`): only the lines the ask names, written the way the project already writes them (`lean.md › Follow what is there`).
- **Check it:** the nearest check; for anything a person sees, a look at it, or "not looked at" with what the user should check.
- **Say the two checks' results**, one line each, as after any build (`Scope check: clean · Lean check: clean`).
- **Record it in one line:** a row in the implementation log (`#` empty, tier `direct`, the user's words as the summary, the file changed). A change that belongs to a feature in progress is an item of that feature instead (`core/SKILL.md › Items`). With no project there is nowhere to record it; say so.
- End with the Done / Not done / Your next step block.

**The moment one condition stops holding** (a user of the symbol turns up elsewhere, a choice appears, a second element is involved, the check fails for a reason that is not plain) the work is no longer direct: say so in one line and carry on in the full flow from Evaluate, keeping what was read. It never goes the other way: work that was planned is not finished as a direct change.

## What each tier runs

| Tier | Review | Who |
|---|---|---|
| **S** | None. Implement with the ladder; leave one runnable check | — |
| **M** | `implementation-readiness` + `impact` + `lean` lenses on the report | Fresh reviewers, or cold self-review |
| **L** | Group 1: `zoom-out`. Group 2 (parallel): `critic` + `implementation-readiness` + `impact` + `lean` | The two groups are one **round**; then rounds per `goldfish-lenses.md › Rounds` |
| **XL** | Group 1: `zoom-out`. Group 2 (parallel): `comprehension` + `critic`. Group 3 (parallel): `zoom-out` (additions only) + `implementation-readiness` + `codebase-details` + `impact` + `lean` — or the EGM review when `review.xl_engine: egm` (`hosts.md`) | The three groups are one **round**; findings of a group are resolved before the next group runs; then rounds per `goldfish-lenses.md › Rounds` |

Groups run in sequence because later lenses read the text the earlier ones corrected; lenses inside a group are independent and run in parallel. A **stage group is not a round**: the whole sequence is one round.

Lens prompts are in `goldfish-lenses.md`. Findings are handled with `resolve-protocol.md`.

## Build review depth

The review of what was built (`build-review.md › Depth`) uses the same tier, **recomputed over what the build actually touched** — a plan sized M whose build crossed a permission path is reviewed at L. S: not a stage in the flow; run by name it is the quick check — one reviewer, the weighted places only. M: `intent` + one depth reviewer (Forward then Reverse) + `correctness`. L: `intent`, `forward`, `reverse`, `correctness`, `impact` in parallel, with rounds. XL: L plus `lean` and the critic on what was held. `/A.build.review.s`, `.m`, `.l`, `.xl` force the depth.

## Writing the tier

In the status header: `Tier: L (signals: shared callers in api/handlers.ts, contract change on /v2/items, contradicts decision 2026-03-14 "version-based invalidation")`. The signals are what the user checks, so name the file or decision for each.

## Root-cause depth

`/A.rootcause` has its own depth table (`rootcause.md › Depth`), chosen from its own signals (cause unknown after the reverse lane, more than one element, intermittent, data- or environment-dependent, production, an untested user hypothesis). The review tier of the *fix* plan that follows is computed here as usual.
