# Rubric for the project review (read by the hunt and by every finder and verifier)

**Class.** CONFIRMED: traced, and a fresh verifier could not refute it. PROBABLE: strong evidence, one link not verified; the missing step is named. IMPROVEMENT: maintainability or simplification, no defect claimed. Anything weaker is not reported; it is counted under Discarded.

**Severity** (reachability and impact both stated). Critical: data loss, corruption, security breach or outage on a normal path. High: a defect on a normal path with significant impact. Medium: specific conditions or limited impact. Low: minor or hard to reach. Improvement: no defect. A verifier may lower severity; nobody raises it without new evidence.

**Confidence.** High: traced on two independent paths, or traced and confirmed by the project's declared check (never an ad-hoc test run). Medium: traced on one path. Low: partly traced; never above PROBABLE.

**A finding needs all of these before it is reported:** the card's context; a traced path with path:line; callers, consumers, tests and config read; an intent check (could it be deliberate: ADRs, comments, tests, history); a compensating-control check in other components; a fresh verifier's attempt to refute it.

**Fields.** ID (stable: component + rule + symbol), title, category, severity, confidence, class, component, files and symbols, evidence, root cause, why it matters, trigger or failure scenario, project-wide impact, remediation, validation or test, change size (Trivial under 1h, Small 1-4h, Medium 1-2d, Large multi-day), related findings, verifier verdict.

**Dedup.** Group by root cause, not by symptom site: one finding lists every instance and the common fix. Tool findings and model findings with the same cause merge.

**Not reported.** Formatting, naming taste, anything a configured formatter or linter already enforces, a rule the project's own docs set aside, unless it is part of a pattern with a maintenance cost (then it is a theme). Tool output (duplicates, complexity, dead code, secrets) is a lead, never a finding: dynamic dispatch, reflection and framework entry points make dead-code and duplicate hits unreliable.

**Simplification themes.** One theme per shared shape (for example "three ad-hoc retry loops, one retry helper"). Each: instances, proposed single shape, what depends on it, the check that shows it is safe, size, risk. Never propose removing behaviour a test or consumer depends on, intentional duplication across a boundary, or a compatibility layer still in use.

**Caps.** Never cap a verified Critical or High finding: every one is in report.md and findings.md. The caps apply to noise: report.md lists at most 10 Medium and Low findings and at most 5 themes (the full list is in findings.md), and the chat reply shows only the top few.
