#!/bin/bash
# SubagentStart hook of The A Skill: adds the subagent rules (hooks/subagent.md) to the start of every subagent.
# Session rules (session.md) reach only the main agent; a subagent sees the host instruction files and not the
# hook output (skills/review/SKILL.md, the J-121 note). Bash builtins only, no Python or Node.
# A learning or repair run (A_SKILL_LEARNING) gets nothing. A missing rules file is said, never silent.
[ -n "$A_SKILL_LEARNING" ] && exit 0
here="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks"; here=${here//\\//}
. "$here/learn-lib.sh"
f="$here/subagent.md"
if [ ! -f "$f" ]; then
  learn_esc "The A Skill: the subagent rules file is missing: $f"
  printf '{"systemMessage":"%s"}' "$REPLY"
  exit 0
fi
txt=$(< "$f")
learn_esc "$txt"
printf '{"hookSpecificOutput":{"hookEventName":"SubagentStart","additionalContext":"%s"}}' "$REPLY"
exit 0
