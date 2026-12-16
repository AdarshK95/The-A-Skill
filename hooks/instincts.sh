#!/bin/bash
# PreToolUse: adds the instincts that fire before this tool runs (fires = PreToolUse:<Tool> or PreToolUse:*).
# Exits at once when there are none. Bash builtins only.
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' in
in=${in//$'\n'/ }; in=${in//$'\r'/ }
here="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks"; here=${here//\\//}
. "$here/learn-lib.sh"
learn_init || exit 0
x=${in#*\"tool_name\"}; x=${x#*\"}; tn=${x%%\"*}
# wildcard instincts (PreToolUse:*) are shown at most once every 10 tool calls of a session
s=${in#*\"session_id\"}; s=${s#*\"}; s=${s%%\"*}
cf="/tmp/a-skill-inst-$s"; cnt=0; lastw=-100
[ -f "$cf" ] && read -r cnt lastw < "$cf"
case "$cnt" in ''|*[!0-9]*) cnt=0;; esac; case "$lastw" in ''|*[!0-9-]*) lastw=-100;; esac
cnt=$((cnt+1)); wild=0
if [ $((cnt - lastw)) -ge 10 ]; then wild=1; lastw=$cnt; fi
printf '%s %s\n' "$cnt" "$lastw" > "$cf"
learn_instincts PreToolUse "$tn" "$wild"
[ -z "$REPLY" ] && exit 0
learn_esc "A Skill instincts:"$'\n'"$REPLY"
printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","additionalContext":"%s"}}' "$REPLY"
exit 0
