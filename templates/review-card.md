# Card: <project or component name>

Contents: Purpose · Plan head · Shape · Flows · Connects · Checks · Conflicts · Unknowns
Built from: <commit or "no git"> · files hash <hash> · <date> · tier: <project | component>
A card is working memory for the hunt: short, tagged, read by the next phase. Project card at most 60 lines, component card at most 40. Every claim ends in a tag: [C path:line] confirmed, [I basis] inferred, [X a vs b] conflict, [A] assumed, [?] unknown. Intent and "why" are [I] unless a source states them.

## Purpose
- What it is, why it exists, who it serves: <one to three lines, tagged>

## Plan head
- Goal: <what it is trying to achieve> <tag>
- Constraints: <runtime, compatibility, regulatory, performance> <tag>
- Non-goals: <what it deliberately leaves alone> <tag>
- Assumptions: <each guess, tagged [A] until checked>

## Shape
- Project card: architecture in five lines, then one line per component: name, role, why it is needed <tag>.
- Component card: what it owns, contracts in and out, state it mutates, how it works on the key path, failure behaviour, covering tests <tag>.

## Flows
- Up to three end-to-end paths (project) or the one key path (component), each one line: entry -> stages -> output <tag>

## Connects
- Depends on: <components, services, config> <tag>
- Used by: <consumers> <tag>
- Contracts it relies on or promises: <tag>

## Checks
- 3 to 6 invariants, contracts or failure modes specific to this card that the hunt must test. Each: what must hold, where to look, what breaking it looks like. (Component cards only; this is what makes the card worth writing.)

## Conflicts
- Where existing docs, comments or names disagree with the code: <doc claim> vs <code> <tag [X]>

## Unknowns
- What would settle each [?] and who can answer it.
