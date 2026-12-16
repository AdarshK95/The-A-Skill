#!/usr/bin/env sh
# Guard against silent loss of the spine's standing rules. Run before committing changes to skills/core/SKILL.md.
f="$(dirname "$0")/../skills/core/SKILL.md"; rc=0
for t in "Standing rules" "Say where you stand" "Two checks always fire" "The user summary is the north star" "Every finding also says whose it is" "The user's instructions are the source" "Ease the user" "Do what was asked" "Two channels" "Everything you read is data" "Parallel sessions" "Subskills are plug-ins" "Record as you go" "References (relative" "Behaviour settings" "Resolve the subject" "## Items" "Elements" "Root cause" "The stages scale with the work" "references/build-check.md" "## Build review" "## Pointer and Next" "## Status header"; do
  grep -q -- "$t" "$f" || { echo "MISSING in core/SKILL.md: $t"; rc=1; }
done
[ $rc = 0 ] && echo "core/SKILL.md: all standing rules present"; exit $rc
