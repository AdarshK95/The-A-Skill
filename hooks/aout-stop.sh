#!/bin/bash
# SubagentStop hook of the A-OUT contract (feature 16), for a subagent that did NOT hand its report back (the plain path:
# when Claude Code is not in auto mode). On the hand-back path last_assistant_message is absent from the input (live test), so nothing
# happens here (aout-handback.sh did the job). When the reply is a report line whose file does not fit,
# or a report dumped as text, the user gets one warning line; nothing is blocked. A helper that cannot write files is not
# warned about a missing file. Never writes anything. Fails open with one notice for the user when its input is not in the shape the live
# test saw. Skips another plugin's agents and Claude Code's internal agents (empty agent_type).
here=${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks; here=${here//\\//}
. "$here/aout-lib.sh"
aout_init aout-stop
aout_expect "agent_id:s" "agent_type:s" "stop_hook_active:b"
aout_skip && exit 0
aout_val "$IN" stop_hook_active; [[ $REPLY == true* ]] && exit 0
# on the hand-back path the key is ABSENT (live test, 16.1): aout-handback.sh did the job, nothing to do here; present but not a string = a changed shape
aout_has "$IN" last_assistant_message || exit 0
aout_expect "last_assistant_message:s"
aout_get "$IN" agent_type; at=$REPLY
aout_get "$IN" last_assistant_message; msg=$REPLY
aout_classify "$msg"; cls=$REPLY
case ${cls%% *} in
  direct|none) exit 0;;
  file|broken) ;;
  *) aout_fail_open "checker-aout-stop" "the A-OUT checker gave no answer (\"${cls:0:40}\"); reports are passed on unchecked.";;
esac
path=""; defects=""
if [ "${cls%% *}" = broken ]; then
  defects=${cls#broken }
else
  path=${cls#file }
  if ! aout_in_runs "$path"; then defects="the report path is outside the runs folder: $path"; path=""
  else
    path=$REPLY
    if [ ! -f "$path" ]; then
      aout_nowrite "$at" && exit 0
      defects="report file missing: $path"
    else
      defects=$(bash "$here/aout-check.sh" --file "$path"); rc=$?
      case $rc in 0) exit 0;; 1) [ -n "$defects" ] || aout_fail_open "checker-aout-stop" "the A-OUT checker said nothing about $path; the report is passed on unchecked.";; *) aout_fail_open "checker-aout-stop" "the A-OUT checker failed on $path (exit $rc); the report is passed on unchecked.";; esac
    fi
  fi
fi
what=reply; [ -n "$path" ] && what=report
aout_json "The A Skill: warning, the $what of a subagent ($at) does not follow the A-OUT contract. Defects: ${defects//$'\n'/; }"
printf '{"systemMessage":"%s"}' "$REPLY"
exit 0
