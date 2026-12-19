---
name: report
description: 'Use before you start a subagent or write a script whose output you will read, and when a hook labels an A-OUT report: whether to ask for a report file or a direct answer, and how to read a report without reading it whole.'
---

What a helper or a script hands back is read by you, and everything you read stays in this conversation and is paid for again on every later turn. The A-OUT contract keeps that small: the helper writes a report file in a fixed shape and you open only the part you need. The shape is in `${CLAUDE_PLUGIN_ROOT}/templates/agent-output.md`; helpers are given a pointer to it automatically when they start, so there is nothing to paste into a brief.

**Starting a helper.** Put one line in its brief:
- `A-OUT: DIRECT` for a small answer you will use at once: a lookup, a yes or no, one location.
- `A-OUT: REPORT <feature>-<nn>-<title>` when the result is long, has several findings, or will be read again; number the helpers in the order you start them.

A report needs a helper that can write files: `a:reporter` for read-only work, a general-purpose helper when it must also run commands. Explore, Plan and the other helpers with no Write tool can only answer directly, so use them for `A-OUT: DIRECT` only. A helper may still answer directly when it finds nothing worth a file; that is fine.

**Writing a script** whose output you will read: read the schema file, write the report in it under the runs folder named in a helper's pointer, with `task` as the id (`<feature>-<nn>-<title>-task.md`), keep long output in the report or a log and never in the terminal, and print `A-OUT-FILE: <path>` as the last line. A hook checks it, or `bg.py` when the script runs in the background.

**Reading a report.** The label a hook adds gives you the head: status, answer, counts and a `Read:` line that names what to open first. Open those items: search the file for `## S` or the item id (`F3 `, `E2 `, `N1 `, `Q1 `) with line numbers and read that range. Open more only if the task needs it, and never the whole file: a whole read puts every line into the conversation for good. The exception is a report you must judge before you adopt anything from it (research, a comparison of options, a recommendation): read that one whole, because its summary holds the helper's conclusions, not the evidence for them.

**When the label says SCHEMA MISMATCH** the shape is off but the content is probably usable. Treat the pointers as hints: read 40 lines around the one you need, widen to 80 and then 160 toward where the content continues (a file shorter than the window is one read). If the file will be read again, rewrite it into the schema and check it with `bash ${CLAUDE_PLUGIN_ROOT}/hooks/aout-check.sh --file <path>`. The helper already had its one chance to fix it.

Never rerun a helper or a script to get the format right or to recover its output: the work is already paid for, so salvage what it produced.
