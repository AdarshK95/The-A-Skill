#!/bin/bash
# Checks hooks/plan.sh (feature 29). Run: bash tests/plan-fixtures.sh
# A typed message gets hooks/plan.md; a slash command, an agent's report and a task notice get nothing.
# The agent-report shape is copied from a real transcript (feature 29 E5).
here=$(cd "${0%/*}/.." && pwd); hook="$here/hooks/plan.sh"
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1"; [ -n "$2" ] && printf '      %s\n' "${2:0:200}"; }
run() { CLAUDE_PLUGIN_ROOT="$here" bash "$hook" <<< "{\"session_id\":\"t\",\"cwd\":\"x\",\"prompt\":\"$1\"}"; }
first=$(head -1 "$here/hooks/plan.md")

out=$(run 'add the local app to the repo and keep its chat')
[[ $out == "$first"* ]] && ok "a typed message gets plan.md" || bad "a typed message did not get plan.md" "$out"
out=$(run '  yes')
[[ $out == "$first"* ]] && ok "a short typed answer gets plan.md" || bad "a short typed answer did not get plan.md" "$out"
out=$(run '<system-reminder>\n<tools-used-before-summary>Glob</tools-used-before-summary>\n</system-reminder>go')
[[ $out == "$first"* ]] && ok "a typed message with another leading system-reminder gets plan.md" || bad "another system-reminder was skipped" "$out"
for p in '/a:build' '  /a:plan 29' '<agent-message from=\"x\">\n[Subagent hand-back] report' 'Another Claude session sent a message:\n<agent-message from=\"x\">\nreport' \
         '<system-reminder>\n[SYSTEM NOTIFICATION - NOT USER INPUT]\nThis is an automated event' '<task-notification>\n<task-id>x</task-id>'; do
  out=$(run "$p")
  [ -z "$out" ] && ok "nothing for: ${p:0:40}" || bad "printed for: ${p:0:40}" "$out"
done
out=$(A_SKILL_LEARNING=1 run 'hello')
[ -z "$out" ] && ok "nothing in learning mode" || bad "printed in learning mode"
out=$(CLAUDE_PLUGIN_ROOT="$here" bash "$hook" <<< '{"session_id":"t"}')
[ -z "$out" ] && ok "no prompt field: nothing" || bad "printed with no prompt field"

printf '%s passed, %s failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
