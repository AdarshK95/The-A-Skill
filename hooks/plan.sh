#!/bin/bash
# UserPromptSubmit: prints hooks/plan.md (the Plan line rule, feature 29) for a message the user typed. Prints nothing for a
# slash command (its stage carries out a plan already made), an agent's report or a task notice (hooks/typed.sh).
# Bash builtins only. Test: tests/plan-fixtures.sh.
[ -n "$A_SKILL_LEARNING" ] && exit 0
here="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks"; here=${here//\\//}
. "$here/typed.sh"
IFS= read -r -d '' in
[[ $in == *\"prompt\"* ]] || exit 0
p=${in#*\"prompt\"}; p=${p#*:}; p=${p#*\"}; p=${p:0:200}; p=${p//\\n/$'\n'}   # the start of the prompt string, decoded enough to match
p=${p#"${p%%[![:space:]]*}"}
[[ $p == /* ]] && exit 0
a_not_typed "$p" && exit 0
printf '%s\n' "$(<"$here/plan.md")"
exit 0
