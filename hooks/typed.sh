#!/bin/bash
# typed.sh: the one place that knows which prompts the user did not type. Sourced by plan.sh and breakdown.sh (never run).
#   a_not_typed <prompt text, decoded, leading spaces removed>
#     true for an agent's report (queued as "<agent-message from=", shown in the chat as "Another Claude session sent a message:";
#     both seen in a real transcript, feature 29 E5 and E12)
#     and a task notice (a system-reminder that starts with [SYSTEM NOTIFICATION, or <task-notification>).
#     Only these exact starts: a typed prompt can carry a leading system-reminder of another kind.
a_not_typed() {
  case "$1" in
    "<agent-message from="*|"Another Claude session sent a message:"*|$'<system-reminder>\n[SYSTEM NOTIFICATION'*|"<task-notification"*) return 0;;
  esac
  return 1
}
