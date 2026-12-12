#!/bin/bash
# PostToolUse hook (matcher Agent) of the A-OUT contract (feature 16), for a finished subagent that did NOT hand its report
# back (the plain path). It adds a label to what the main agent sees (additionalContext), never changes the result:
# "A-OUT report: correct format · <path>" with the report's head, or "A-OUT report: SCHEMA MISMATCH · <defects> · <path>".
# On the hand-back path the Agent result carries a "handback" field and the report already has its label from
# aout-handback.sh, so nothing is added here; a background launch (async_launched) is not a result. Never writes anything.
# Fails open with one notice for the user when its input is not in the shape the live test saw.
here=${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks; here=${here//\\//}
. "$here/aout-lib.sh"
aout_init aout-label
aout_expect "tool_name:s"
aout_get "$IN" tool_name; [[ $REPLY == Agent || $REPLY == Task ]] || exit 0
aout_expect "tool_input:o" "tool_response:o"
aout_obj "$IN" tool_response; tr=$REPLY
aout_has "$tr" handback && exit 0
aout_str "$tr" status && [ "$REPLY" = async_launched ] && exit 0
aout_obj "$IN" tool_input; ti=$REPLY
aout_val "$ti" run_in_background && [[ $REPLY == true* ]] && exit 0
at=""; aout_get "$tr" agentType && at=$REPLY
aout_skip "$at" && exit 0
aout_str "$tr" text || aout_fail_open "shape-aout-label" "aout-label could not read the reply text of an Agent result; reports are passed on unchecked. Claude Code may have changed (the hooks were verified on $AOUT_VERIFIED)."
aout_text "$REPLY"; msg=$REPLY
aout_classify "$msg"; cls=$REPLY
case ${cls%% *} in
  direct|none) exit 0;;
  file|broken) ;;
  *) aout_fail_open "checker-aout-label" "the A-OUT checker gave no answer (\"${cls:0:40}\"); reports are passed on unchecked.";;
esac
path=""; shown=""; defects=""
if [ "${cls%% *}" = broken ]; then defects=${cls#broken }
else
  path=${cls#file }; shown=$path
  if ! aout_in_runs "$path"; then defects="the report path is outside the runs folder: $path"; path=""
  else
    path=$REPLY
    if [ ! -f "$path" ]; then defects="report file missing: $path"
    else
      defects=$(bash "$here/aout-check.sh" --file "$path"); rc=$?
      case $rc in 0) defects="";; 1) [ -n "$defects" ] || aout_fail_open "checker-aout-label" "the A-OUT checker said nothing about {$path}; the report is passed on unchecked.";; *) aout_fail_open "checker-aout-label" "the A-OUT checker failed on $path (exit $rc); the report is passed on unchecked.";; esac
    fi
  fi
fi
if [ -z "$defects" ]; then
  aout_head "$path"; aout_json "A-OUT report: correct format · $shown"$'\n'"$REPLY"
  printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"%s"}}' "$REPLY"; exit 0
fi
aout_json "A-OUT report: SCHEMA MISMATCH · ${defects//$'\n'/; } · ${shown:-no file}. Read it with care, as a:report says; do not rerun the subagent."; ctx=$REPLY
one=${defects%%$'\n'*}; aout_json "The A Skill: report ${shown:-from $at} is SCHEMA MISMATCH ($one)."
printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"%s"},"systemMessage":"%s"}' "$ctx" "$REPLY"
exit 0
