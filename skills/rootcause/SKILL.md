---
name: rootcause
description: 'Use when something is broken, wrong or failing and the cause is not known. Diagnoses the defect with its evidence and confidence; changes no code and plans no fix.'
argument-hint: "[what is broken] [depth S|M|L|XL]"
---

Records: read ${CLAUDE_PLUGIN_ROOT}/skills/docs/SKILL.md first and follow it for every record this step reads or writes.

Use only to diagnose an observed defect or failure whose cause is unknown, never to explore a system before new work. Establish the earliest causal condition the evidence supports within scope. Never propose a fix, never report a workaround or a downstream effect as the cause, and never edit tracked project files, configuration, tests or production data: write only the diagnosis and failure records, and run only the isolated read-only or temporary tests step 6 allows.

**Outcomes.** Every run ends in exactly one:
- CONFIRMED: discriminating tests support the cause and rule out the credible alternatives. Only this offers /a:plan.
- LIKELY: direct observed evidence (artifacts, runtime output) supports the origin, but confirmation is incomplete (the missing test and open alternatives named). Provisional: never shown as established, not routed to planning.
- HYPOTHESIS: code reading alone, or too little evidence. Never planned.
- NOT FOUND: the depth's lanes and tests are done, no cause established. Names the evidence that would find it.
- BLOCKED: missing access, evidence or permission stopped it. Names the blocker.

Run once per finding, or per group sharing an evidenced mechanism. NOT FOUND and BLOCKED go to the user; rerun only with new evidence, a new scope, the blocker removed, or the user's request.

**Depth.** Chosen from the signals, raised mid-way when a shallower pass does not close; the user may force it.

| Depth | Runs | Enough when |
| --- | --- | --- |
| S | 1, 2, the reverse lane yourself, 5 on that one lane, 6, 7 with a short coverage note (no coverage map) | One part, reproducible, the reverse lane reaches an origin in one or two hops and the test holds |
| M | + the forward lane: reverse and forward as two fresh subagents; 4 along the path; 5 across lanes, with rule-outs | More than one hop, or the first candidate is a link, not an origin |
| L | + the zoom-out lane as a third fresh subagent; 4 also lateral and vertical; environment, data and history checks | More than one part, intermittent, data- or environment-dependent, a regression, or recurring with no explanation |
| XL | + an independent critic; targeted experiments between candidates still open or competing | High impact or complex, competing candidates, or still open after L |

Signals that raise the depth: the cause is unknown after the reverse lane; more than one part is implicated; the failure is intermittent or depends on data or environment. Test the user's hypothesis at the current depth first; raise the depth only when it cannot settle it or tell it from the leading candidate. A recurrence (a verified repeat of a symptom or pattern whose fix was applied before, see 2) always starts with its history (what was tried, what changed, the evidence, the outcomes) and runs at L or deeper. Production exposure is not a depth; it calls for extra care with evidence and safety (6).

1. **Understand, and keep four boxes apart.** Capture them now, keep them apart throughout; step 7 writes them (the user's account verbatim, Symptom and Expectation under Instructions; Their insights and What they want next under Clarifications):
   - Symptom: what they saw, exactly. The thing to explain.
   - Expectation: what they expected instead. Defines "wrong".
   - Their insights: suspicions, hunches, context only they have. Hypotheses to test, never ignored, never assumed true; each gets a verdict.
   - What they want next: the fix they have in mind. Parked for the plan; it does not steer the diagnosis, which may show it is not the cure.

   When the input is a review finding, the finding is the symptom and the instruction or requirement it breaks, cited where it is written, is the expectation. Group findings only when the evidence shows a common mechanism; that mechanism is the first insight.
2. **Observe.** The tool's own evidence first. For the failing tool or plugin, read its log and event files, its status, metrics, doctor or debug commands, and its --help and docs before building any test or theory, and name what you read; a diagnosis that skips what the tool already says about the symptom is a guess. Then get the artifacts, not descriptions of them: outputs, logs, traces, stored records, request and response bodies; for a model or retrieval system, the question as sent, what was retrieved, the prompt as rendered, the output, the parameters. Note which environment and version produced each artifact (local, deployed or production), from a source that tells them apart (.a/project.md lists environments when it names them). Before you theorise, get a repeatable check that fails now (a command, request, test or replay that shows the symptom), or say what prevents one and stop at HYPOTHESIS, unless direct observed artifacts support LIKELY (see Outcomes); reading code to build a theory before such a check exists yields a guess. A diagnosis built on one pasted answer is a HYPOTHESIS. If your reasoning contains "quick fix for now", "this should work" or "let me just try", stop: that is a patch, not a cause. Mark each fact a hypothesis rests on as verified (observed in this run) or assumed, and test an assumed one first.

   Then look up known failures for the area and symptom, as the docs skill says (project and global). Record one line in the report, `Patterns read: groups <letters>; matched <entries, or none>`, so the plan reuses it instead of reading them again (docs skill, Reuse before reading). A match is an unverified candidate, never a conclusion; one whose fix was applied before makes this a recurrence (see Depth).
3. **The lanes the depth enables, each blind to the others.** At S run the reverse lane yourself. At M and above each lane is a fresh general-purpose subagent that keeps Bash only for commands that change nothing and writes only its own report, given only the four boxes, the observed artifacts, the code paths, what .a/project.md and <docs>/constitution.md say for the area, and the matching pattern blocks labelled "unverified candidates"; never this chat, your conclusions or the S lane's suspects. When the depth rises, pass on the raw artifacts, not the shallower conclusion; redo finished work only when new evidence calls for it. With no subagent tool, run the lanes yourself in turn, write "single-context" in the report and tell the user.
   - Reverse: from the symptom, backward hop by hop: where does correct input first become wrong output?
   - Forward (M and above): from the entry point through every stage: under what conditions could this error arise here? Continues past the first candidate. Written as a table: `| Stage | Input | Condition where the error could arise | Evidence |`.
   - Zoom-out (L and above): what this part was designed to do (earlier feature files, decisions.md, git history), when the behaviour started, and whether it is a design, data or configuration gap, a regression or a misuse.

   **Origin rule.** Trace to the earliest independently causal condition or defect: an external input, a configuration value, data content, the environment, an integration contract, a design decision, or a defect in the code itself (faulty logic, state transitions, concurrency, resource handling). Everything between that origin and the symptom is a cascade, written as a chain origin → effect → … → symptom; every link cites its evidence or is marked inference. A candidate only passing on an earlier fault is a link, not the cause. Tracing stops at the system's boundary: a cause upstream (another team's service, a provider, an outside feed) is named as a boundary, only after checking its contract or actual output. When several causes act together, report each contributing cause and how they interact.

   Each lane writes its report (`A-OUT: REPORT <feature>-<nn>-<lane>`, Kind: rootcause-lane; S1 holds one item per candidate, kind origin, link, cascade or boundary, with its chain in the continuation lines and its evidence (path:line, log line, record id); S3 the segments and layers it did not examine) and replies with the one line A-OUT-FILE: <path>; you read the head and the items its `Read:` line names (a:report).
4. **Coverage check (M and above), before reconciling.** Map this failure's execution path: entry → every stage → output, with the layer beneath each stage, as a table: `| Segment | Layer | Lanes examined | Could carry the error |`. Stay on that path and the dependencies the evidence ties to it; no general architecture audit. M covers gaps along the path (where the forward and reverse lanes did not meet); L and XL add lateral gaps (parts sharing state, configuration, data, timing or a session with this path: a cache, a queue, a concurrent writer) and vertical ones (network, authentication, the model or provider, storage, dev against prod, versions, flags). Give each unexamined segment that could carry the error a targeted pass; record the uncertainty left.
5. **Reconcile.** At S, judge the one lane's candidates. From M: implicated by two or more lanes, at an origin: root-cause candidate. In a cascade the origin is the cause and the rest are effects (masking the symptom there is not a fix). Agreement between lanes adds confidence, but one lane's candidate with direct evidence at an origin stays a candidate; the test decides, not a count of lanes. At every depth, the user's insights: each confirmed, refuted or untested, with why. An earlier hypothesis whose fix failed is not refuted by that alone, only by evidence against it.
6. **Confirm, safely.** Each surviving candidate gets a falsifiable prediction and the minimum discriminating tests that tell it apart from the alternatives: if this is the cause, then doing X makes the symptom appear or disappear. Prefer existing tests, logs, traces, read-only replays and temporary fixtures outside tracked files. Never edit tracked files or change production data or configuration without the user's explicit go; git bisect only in a throwaway worktree or clone. Afterwards remove only what you created, leave the user's uncommitted changes exactly as they were (never reset, check out or overwrite them), and check the working tree is as you found it.
   - The prediction holds and rules out the credible alternatives: CONFIRMED.
   - Direct observed evidence supports it, but a test is missing or alternatives stay open: LIKELY, naming the test, what it needs and the alternatives. Code reading alone is HYPOTHESIS; a test you cannot run never raises a candidate by itself.
   - The prediction fails: the candidate is rejected under the conditions tested (name them); the new fact goes back to 4 and 5.
   - Every candidate fails: NOT FOUND. Access, evidence or permission is missing: BLOCKED.

   At most two confirmation rounds per depth; then raise the depth or end NOT FOUND or BLOCKED. At XL a fresh read-only critic gets the raw symptom, the evidence and the chain, not your verdict: "where else could this symptom come from?" An alternative the evidence cannot rule out reopens 4 once; after that the cause stays LIKELY with it named.
7. **Report, written to the record before you reply.** If the finding came from work in progress, update that feature file. Otherwise create one from ${CLAUDE_PLUGIN_ROOT}/templates/work.md as the docs skill says (with its ledger row and board block, and the first records if the project has none), with Type: fix, Depth: the depth reached, Tier: none (no plan exists), every other header field the template has, and by outcome: CONFIRMED, Phase: Start, Next "/a:plan to plan the fix at <origin>"; otherwise Phase: Stopped, Next naming what the user decides. Never Phase: Gate (a plan awaiting a go). Write the four boxes as step 1 maps them and the report under Report. No fix plan, patch or implementation steps: only the origin, and box 4 labelled as the user's wish. Your reply is written for the user as the session rules say, not as a summary of the file: what went wrong, why, how sure, what it is not; then the file's path.

   Always:
   - Outcome; the cause with its condition (when the error happens) and chain, or what was not found, or the blocker.
   - Failure record: for every real observed failure, whatever the outcome, a raw incident (Stage rootcause) from templates/failure-incident.md as skills/docs/SKILL.md › Failure records says, its ID named here; NOT FOUND and BLOCKED write Cause: <candidate or unknown> · HYPOTHESIS. If one exists for this failure, name it instead of writing a second; at CONFIRMED, upgrade a needs-input one as the docs skill allows; name the pattern the incident joins, if any.
   - Contributing.
   - Same defect elsewhere: whether the same mistake exists on this path or its evidenced dependencies, and the search that answers it; no codebase-wide sweep.
   - Your insights, each with its verdict.
   - Confirmation tests and their results.
   - Not the cause, in three parts: ruled out (evidence disproved it), not implicated (the exact area and evidence examined), not examined (and why).
   - Decisions needed: confirmation tests you cannot run, and any access, safety or scope choice only the user can make.
   - Coverage: at S a short note of what was examined.

   From M:
   - Forward-pass table.
   - Coverage table.
8. **Stop.** At the outcome: CONFIRMED, with the offer "/a:plan to plan the fix at <origin>" and one line saying whether the lite lane (session rules, ROUTE) covers a fix at that origin or which of its conditions fails (routing only; never describe the fix itself); LIKELY, provisional, with the missing test, planned only if the user chooses (the plan skill's LIKELY rule); HYPOTHESIS, NOT FOUND or BLOCKED, with what would raise or unblock it, and no retry.
