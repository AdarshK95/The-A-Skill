# Project review: <project> · <date>

Contents: Coverage · Answer to your focus · Top findings · Cross-component risks · Simplification roadmap · Doc conflicts · Questions for you · Discarded
Valid for <commit>; stale after any change to the covered paths. Findings are model-assisted and need developer judgement.

## Coverage
- Aim: scope <paths or whole repository> · focus <words or none> · only <defects|simplify|both> · excluded <regex or none>.
- Read by the model: <components and files>. Tool-scanned only: <list>. Not examined, and why: <list>.
- Tools that ran: <names, versions>. Missing: <names>. Tests run: <command and result, or none>.
- Tree check: SAME | CHANGED | NOT-GIT.
- Not a security audit: no taint analysis unless scanner output was supplied.

## Answer to your focus (only when --focus was given)
- <the user's words>: <what the review found about it, with finding IDs; or: nothing found, and what was examined>

## Findings (every verified Critical and High, then at most 10 Medium and Low, most severe first; the rest are in findings.md)
- <ID> · <severity> · <confidence> · <class> · <title> — <component> — <path:line> — <one-line why it matters>

## Cross-component risks
- <what fails, where it surfaces, which cards it crosses>

## Simplification roadmap
- <theme>: <instances> — <proposed single shape> — size Trivial|Small|Medium|Large — risk — prerequisite check

## Doc deltas (what the docs get wrong or leave out)
- <doc claim> vs <code>

## Questions for you
- <intent or constraint the cards could not settle>

## Discarded
- <n> candidates refuted or unverified and not reported.
