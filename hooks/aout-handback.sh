#!/bin/bash
# PreToolUse hook (matcher SubagentHandback) of the A-OUT contract (feature 16): the one hook that does the whole job on
# the hand-back path (the mode this setup runs in: a subagent delivers its report as a SubagentHandback message, before
# the main agent receives it). It classifies the message (hooks/aout-check.sh --reply):
#   direct / none  -> allowed untouched
#   file <path>    -> the report file is checked once (--file): it fits -> allowed, with a label and the report's head at
#                     the top of the message; it does not fit -> the message is allowed with a SCHEMA MISMATCH label and a
#                     warning line for the user (nothing is denied or sent back)
#   broken         -> a report dumped as text, a path with text around it: the same label and warning
# Never writes, moves or rewrites a report. Fails open with one notice for the user when its input is not in the shape the
# live test saw. Skips another plugin's agents and Claude Code's internal agents. Bash builtins (one bash for the checker).
here=${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks; here=${here//\\//}
. "$here/aout-lib.sh"
aout_init aout-handback
aout_expect "tool_name:s"
aout_get "$IN" tool_name; [ "$REPLY" = SubagentHandback ] || exit 0
aout_expect "agent_id:s" "agent_type:s" "tool_input:o"
aout_skip && exit 0
aout_get "$IN" agent_type; at=$REPLY
aout_get "$IN" agent_id; aid=${REPLY//[!A-Za-z0-9_-]/}
aout_obj "$IN" tool_input; tio=$REPLY
aout_str "$tio" message || aout_fail_open "shape-aout-handback" "aout-handback could not read tool_input.message; reports are passed on unchecked. Claude Code may have changed (the hooks were verified on $AOUT_VERIFIED)."
rawmsg=$REPLY; aout_text "$rawmsg"; msg=$REPLY

aout_classify "$msg"; cls=$REPLY
case ${cls%% *} in
  direct|none) exit 0;;
  file|broken) ;;
  *) aout_fail_open "checker-aout-handback" "the A-OUT checker gave no answer (\"${cls:0:40}\"); reports are passed on unchecked.";;
esac
path=""; shown=""; defects=""
if [ "${cls%% *}" = broken ]; then
  defects=${cls#broken }
else
  path=${cls#file }; shown=$path
  if ! aout_in_runs "$path"; then
    defects="the report path is outside the runs folder: $path"; path=""
  else
    path=$REPLY
    if [ ! -f "$path" ]; then
      defects="report file missing: $path"
    else
      defects=$(bash "$here/aout-check.sh" --file "$path"); rc=$?
      case $rc in 0) defects="";; 1) [ -n "$defects" ] || aout_fail_open "checker-aout-handback" "the A-OUT checker said nothing about {$path}; the report is passed on unchecked.";; *) aout_fail_open "checker-aout-handback" "the A-OUT checker failed on $path (exit $rc); the report is passed on unchecked.";; esac
    fi
  fi
fi

q='"'
# allow, with a copy of the whole tool_input in which only the message changed (updatedInput replaces the whole object)
allow() {  # $1 = the lines that go at the top of the message, $2 = optional user line
  aout_json "$1"$'\n\n'"$msg"; local newraw=$REPLY pat="$q$rawmsg$q" rep new
  rep="$q$newraw$q"; new=${tio/"$pat"/"$rep"}
  local out="{\"hookSpecificOutput\":{\"hookEventName\":\"PreToolUse\",\"permissionDecision\":\"allow\",\"updatedInput\":$new}"
  if [ -n "$2" ]; then aout_json "$2"; out+=",\"systemMessage\":\"$REPLY\""; fi
  printf '%s}' "$out"; exit 0
}
if [ -z "$defects" ]; then
  aout_head "$path"
  allow "A-OUT report: correct format · $shown"$'\n'"$REPLY"
fi
one=${defects%%$'\n'*}
allow "A-OUT report: SCHEMA MISMATCH · ${defects//$'\n'/; } · ${shown:-no file}. Read it with care, as a:report says; do not rerun the subagent." "The A Skill: warning, report ${shown:-from $at} is SCHEMA MISMATCH ($one)."
