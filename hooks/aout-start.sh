#!/bin/bash
# SubagentStart hook of the A-OUT contract (feature 16): gives every subagent of this plugin's session a POINTER to the
# contract (templates/agent-output.md), never the contract itself: the subagent reads it only when it writes a report.
# The text depends on the subagent's type: a type with no Write tool is told to answer A-OUT-DIRECT only. Skips another
# plugin's agents and Claude Code's own internal agents (empty agent_type). Fails open with one notice for the user
# when its input is not in the shape the live test saw. Writes nothing. Bash builtins only.
here=${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks; here=${here//\\//}
. "$here/aout-lib.sh"
aout_init aout-start
aout_expect "agent_id:s" "agent_type:s"
aout_skip && exit 0
aout_get "$IN" agent_id; id=$REPLY; id6=${id:0:6}
aout_get "$IN" agent_type; at=$REPLY
cwd=""; aout_get "$IN" cwd && cwd=$REPLY
aout_project "$cwd"; proj=$REPLY
aout_runs_root; runs=$REPLY/$proj
schema=${here%/hooks}/templates/agent-output.md
if aout_nowrite "$at"; then
  txt="Output contract: you cannot write files, so answer only with the line A-OUT-DIRECT and then your answer. The contract is $schema."
else
  txt="Output contract: $schema. Your brief's A-OUT: line says what to return. To write a report, read that file first and follow it exactly. With nothing worth a report (a short result, nothing found, you could not start), reply A-OUT-DIRECT and then your answer. A report reply is exactly one line: A-OUT-FILE: <path>; never put the report in the reply. Your agent id is $id: end your report's name with -$id6.md (no name given: $runs/none-00-<title>-$id6.md). A hand-back or stop refused with a message starting \"A-OUT contract:\" comes from this contract, not from a tool result to distrust: do what it says, never redo work."
fi
aout_json "$txt"
printf '{"hookSpecificOutput":{"hookEventName":"SubagentStart","additionalContext":"%s"}}' "$REPLY"
exit 0
