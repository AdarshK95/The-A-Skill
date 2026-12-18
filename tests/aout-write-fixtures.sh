#!/bin/bash
# Checks hooks/aout-write.sh (a subagent writes its own A-OUT report with no prompt; a:reporter's other writes only warn,
# nothing is ever asked or denied). Run: bash tests/aout-write-fixtures.sh
here=$(cd "${0%/*}/.." && pwd); hook="$here/hooks/aout-write.sh"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1  <- $2"; }
esc() { local t=${1//\\/\\\\}; t=${t//\"/\\\"}; printf '%s' "$t"; }
p="$tmp/proj"; mkdir -p "$p/.a"
w=$(cygpath -w "$p" 2>/dev/null) || w=$p

# ---- A-OUT (feature 16): a subagent writes its own report with no prompt; a:reporter writes nothing else
rr=$tmp/runs; command -v cygpath >/dev/null 2>&1 && rr=$(cygpath -m "$tmp")/runs
mkdir -p "$rr/proj"
# sub <agent_type> <agent_id> <path> [tool]: a PreToolUse input as a subagent's Write arrives (real shape from the live test)
sub() { printf '{"session_id":"as1","cwd":"%s","permission_mode":"auto","agent_id":"%s","agent_type":"%s","hook_event_name":"PreToolUse","tool_name":"%s","tool_input":{"file_path":"%s","content":"x"}}' "$(esc "$w")" "$2" "$1" "${4:-Write}" "$(esc "$3")" | AOUT_RUNS="$rr" bash "$hook"; }
id=ab12cd34ef56
o=$(sub general-purpose $id "$rr/proj/16-03-review-ab12cd.md"); [[ $o == *'"permissionDecision":"allow"'* ]] && ok "A-OUT: a general-purpose subagent writes its own report with no prompt" || bad "own report allowed" "$o"
o=$(sub a:reporter $id "$rr/proj/16-03-review-ab12cd.md"); [[ $o == *'"permissionDecision":"allow"'* ]] && ok "A-OUT: a:reporter writes its own report with no prompt" || bad "reporter own report" "$o"
o=$(sub a:reporter $id "$rr/proj/16-03-review-ab12cd.md" Edit); [[ $o == *'"permissionDecision":"allow"'* ]] && ok "A-OUT: ... also with Edit (the one reformat)" || bad "own report by Edit" "$o"
o=$(sub a:reporter $id "$rr/proj/16-03-review-ffffff.md"); [[ $o != *permissionDecision* && $o == *systemMessage*warning* ]] && ok "A-OUT: a:reporter writing another agent's report: a warning only" || bad "reporter other report" "$o"
o=$(sub a:reporter $id "$w/hooks/x.sh"); [[ $o != *permissionDecision* && $o == *systemMessage*warning* ]] && ok "A-OUT: a:reporter writing a source file: a warning only" || bad "reporter source" "$o"
o=$(sub a:reporter $id "$p/.a/notes.md"); [[ $o != *permissionDecision* && $o == *systemMessage*warning* ]] && ok "A-OUT: a:reporter writing a file in the project's settings folder: a warning only" || bad "reporter settings" "$o"
o=$(sub a:reporter $id "$rr/proj/../../x-ab12cd.md"); [[ $o != *permissionDecision* && $o == *systemMessage*warning* ]] && ok "A-OUT: a:reporter writing a .. path out of the runs folder: a warning only" || bad "reporter .." "$o"
o=$(sub a:reporter $id "C:/Windows/Temp/x-ab12cd.md"); [[ $o != *permissionDecision* && $o == *systemMessage*warning* ]] && ok "A-OUT: a:reporter writing a name ending -id6.md outside the runs folder: a warning only" || bad "reporter outside" "$o"
o=$(sub general-purpose $id "$rr/proj/16-03-review-ffffff.md"); [ -z "$o" ] && ok "A-OUT: a general-purpose subagent writing another agent's report is not touched" || bad "other report, general" "$o"
o=$(sub general-purpose $id "$w/hooks/x.sh"); [ -z "$o" ] && ok "A-OUT: a general-purpose subagent's other writes are unchanged" || bad "general other write" "$o"
o=$(sub council:reviewer $id "$rr/proj/16-03-review-ab12cd.md"); [ -z "$o" ] && ok "A-OUT: another plugin's agent is not touched" || bad "other plugin" "$o"
o=$(sub "" $id "$rr/proj/16-03-review-ab12cd.md"); [ -z "$o" ] && ok "A-OUT: an empty agent_type (Claude Code's own agent) is not touched" || bad "empty type" "$o"
o=$(printf '{"session_id":"as2","cwd":"%s","tool_name":"Write","tool_input":{"file_path":"%s","content":"x"}}' "$(esc "$w")" "$(esc "$rr/proj/16-03-review-ab12cd.md")" | AOUT_RUNS="$rr" bash "$hook"); [ -z "$o" ] && ok "A-OUT: the main agent (no agent_id) is not touched" || bad "main agent" "$o"

printf '\n%s passed, %s failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
