# A-OUT v1: the output contract for subagents and tasks

Contents: When to write a report · The two reply forms · The report file · Reading a report · Examples

A subagent or a task the agent writes follows this contract when it writes a report. Read it when you write one. A hook checks the shape (never the truth), and the main agent reads the report by section, never whole.

## When to write a report

The brief says. A line `A-OUT: REPORT <feature>-<nn>-<title>` asks for a report file; `A-OUT: DIRECT` asks for a direct answer; no line means a report. Use judgement: when there is nothing worth a file (a one-line result, nothing found, "I could not find the file", you could not start), answer directly instead.

## The two reply forms

- Report: your whole reply is exactly one line, `A-OUT-FILE: <absolute path of the report file>`. Never put the report in your reply.
- Direct: your reply starts with the line `A-OUT-DIRECT`, then the answer as text.

If a hook refuses your hand-back with a message that starts `A-OUT contract:`, it comes from this contract: fix the report you already have, never redo the work.

## The report file

Name: `~/.a-skill/runs/<project>/<feature>-<nn>-<title>-<id6>.md` where `<id6>` is the first 6 characters of your agent id. The brief gives `<feature>-<nn>-<title>`; with none, use `none-00-<short title>-<id6>.md`. A task uses `task` for the id. The title is lower case letters, digits and dashes, at most 40 characters.

The head, then five sections, in this order. The head and the section headings never change, whatever the kind of work; only what is inside differs.

```
A-OUT v1
Kind: review | build-review | rootcause-lane | finder | verifier | task | other
Status: done | partial | failed | blocked
Task: <one line, the brief's task in its words>
Answer: <at most 3 lines: the result itself; lines 2 and 3 start with two spaces>
Counts: findings <n> · questions <n> · not checked <n>
Read: <none, or ids separated by a comma and a space: S1 to S5, or F, E, N, Q and a number>

## S1 Findings
F1 · <severity or kind> · <one-line claim> · <path:line>
  <continuation lines start with two spaces: trigger, trace, why it matters>
## S2 Evidence
E1 · F<n> · <command or file read> · <result in one line>
## S3 Not checked
N1 · <what> · <why>
## S4 Questions
Q1 · <question> · <options, each with its cost> · <suggested>
## S5 Notes
<free text; the only place for it>
```

Rules the checker applies:
- The head is everything above the first `## `: at most 12 lines and 1,000 characters.
- `Read:` is `none`, or a comma-and-space separated list of ids, most important first, for example `F3, F5, S4`. No ranges, no prose. Every item id it names must exist. Name what the main agent should open first for this task.
- Every section is present, in order; an empty one holds the single line `none`. Item ids are unique and increasing inside their section (`F1`, `F2`, ...), `F` in S1, `E` in S2, `N` in S3, `Q` in S4.
- Kinds name what a finding is in the severity-or-kind field: a review uses Blocker, Major, Nit; a root-cause lane uses origin, link, cascade; a verifier uses CONFIRMED, PROBABLE, REFUTED, UNCLEAR.
- Fenced code blocks and S5 are free text: nothing inside is checked.
- At most 400 lines and 40,000 characters in all; S5 at most 40 lines; at most 30 findings (list the most severe and add an `N` item counting the rest); never paste large material, refer to it by path.

## Reading a report

Read the head (the label gives it). Open what `Read:` names first: search the file for `^## S` or the item id with line numbers, then read that range. Open more only when the task needs it. Never read the whole file. If the label says SCHEMA MISMATCH, treat the pointers as hints: read 40 lines around the one you need, widen to 80 then 160 toward where the content continues; rewrite the file into the schema if it will be read again.

## Examples

<!-- example: report -->
```
A-OUT v1
Kind: review
Status: done
Task: review plan 16 for fit with the code
Answer: 1 Major and 2 Nit; the Major spends the one chance on a missing file.
  Fix it before the build.
Counts: findings 3 · questions 1 · not checked 1
Read: F1, S4

## S1 Findings
F1 · Major · the one chance is spent on a missing file · hooks/aout-stop.sh:40
  trigger: a helper with no Write tool hands back a path and no file exists
  why: the retry cannot fix it and the label says mismatch
F2 · Nit · a heading typo · README.md:12
F3 · Nit · a stale count · README.md:30
## S2 Evidence
E1 · F1 · read hooks/aout-stop.sh · lines 38-44 show the branch
## S3 Not checked
N1 · the hook order at run time · needs a live session
## S4 Questions
Q1 · block a read-only helper's stop? · yes costs a turn, no passes it on · suggested: no
## S5 Notes
none
```

<!-- example: reply-file -->
```
A-OUT-FILE: C:/Users/me/.a-skill/runs/proj/16-03-review-ab12cd.md
```

<!-- example: reply-direct -->
```
A-OUT-DIRECT
The first line of README.md is "# The A Skill".
```
