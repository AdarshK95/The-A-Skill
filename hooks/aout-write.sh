#!/bin/bash
# PreToolUse (Edit, Write, MultiEdit, NotebookEdit) of the A-OUT contract (feature 16): lets a SUBAGENT write its own A-OUT
# report with no prompt, a file in the runs folder (~/.a-skill/runs/<project>/) whose name ends with -<first 6 characters of
# its agent id>.md (writes outside the project need approval in the default mode). The plugin's own a:reporter agent type is
# meant to write nothing else: another file only gets a warning line for the user. This hook never asks and never denies.
# Another plugin's agents, an empty agent_type (Claude Code's own agents) and the main agent are not touched.
# Bash builtins only.
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' in
[[ $in == *'"agent_id"'* ]] || exit 0
here="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks"; here=${here//\\//}
. "$here/learn-lib.sh"
. "$here/aout-lib.sh"
case "$in" in *'"tool_input"'*) ;; *) exit 0;; esac
aout_get "$in" agent_id && [ -n "$REPLY" ] || exit 0
aid=$REPLY; aout_get "$in" agent_type; at=$REPLY
aout_skip "$at" && exit 0
ti=${in#*\"tool_input\"}
json_str "$ti" file_path || json_str "$ti" notebook_path || exit 0
raw=$REPLY; shown=${raw//\\//}
# a relative path is relative to cwd; then . and .. are resolved (path_norm)
case "$shown" in /*|[a-zA-Z]:*|~*) path_norm "$raw";;
  *) json_str "$in" cwd || exit 0; path_norm "$REPLY/$raw";;
esac
fp=$REPLY
if aout_in_runs "$fp" && [[ $REPLY == *"-${aid:0:6}.md" ]]; then
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow","permissionDecisionReason":"A-OUT: a subagent writes its own report"}}'
elif [ "$at" = "a:reporter" ]; then
  learn_esc "The A Skill: warning, a:reporter should write only its own report (a file in the runs folder ending -${aid:0:6}.md), not $fp"
  printf '{"systemMessage":"%s"}' "$REPLY"
fi
exit 0
