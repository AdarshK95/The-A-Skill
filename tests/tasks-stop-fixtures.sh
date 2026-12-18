#!/bin/bash
# Checks hooks/tasks-stop.sh (feature 23). Run: bash tests/tasks-stop-fixtures.sh
# The hook warns (never blocks) at the end of a turn while a feature file this session edited has a Tasks row in State "new" or
# "result not shown"; never on the other States, never twice in a row, never on a table it cannot read (one notice).
here=$(cd "${0%/*}/.." && pwd); hook="$here/hooks/tasks-stop.sh"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s %s\n' "$1" "$2"; }
hdr='| T | Ask | Kind | Parent | From | Owner | State | Result or where |'
sep='| --- | --- | --- | --- | --- | --- | --- | --- |'
# feature <file> <state of T2> [header]: writes a feature file with a Tasks table
feature() { mkdir -p "${1%/*}"; printf '# x\n\n## Clarifications\n\n## Tasks\n\n%s\n%s\n| T1 | main | main | — | I1 | this chat | running | Pointer |\n| T2 | side ask | side | — | I2 | subagent | %s | x |\n\n## Context\n' "${3:-$hdr}" "$sep" "$2" > "$1"; }
# stop <session> [stop_hook_active]: runs the hook with the early store of that session
stop() { TS_STATE_DIR="$tmp/state" bash "$hook" <<< "{\"session_id\":\"$1\",\"stop_hook_active\":${2:-false},\"hook_event_name\":\"Stop\"}"; }
store() { mkdir -p "$tmp/state"; printf '%s\n' "${@:2}" > "$tmp/state/a-skill-files-$1"; }
f1="$tmp/proj/_docs/activity/2026-12/2026-12-17/01-a.md"; f2="$tmp/proj/_docs/activity/2026-12/2026-12-17/02-b.md"

feature "$f1" new; store s1 "$f1"; out=$(stop s1)
[[ $out == *'systemMessage":"The A Skill: warning'* && $out != *'"decision":"block"'* && $out == *T2* ]] && ok "warns on a row in State new, naming it" || bad "no warning on new" "$out"
node -e 'JSON.parse(process.argv[1])' "$out" 2>/dev/null && ok "the block is valid JSON" || bad "the block is not valid JSON" "$out"
feature "$f1" "result not shown"; out=$(stop s1)
[[ $out == *'systemMessage":"The A Skill: warning'* && $out != *'"decision":"block"'* ]] && ok "warns on result not shown" || bad "no warning on result not shown" "$out"
for st in done "waiting for you" queued running "dropped by you"; do
  feature "$f1" "$st"; out=$(stop s1); [ -z "$out" ] && ok "quiet on $st" || bad "blocked on $st" "$out"
done
feature "$f1" new; out=$(stop s1 true); [ -z "$out" ] && ok "never blocks twice in a row (stop_hook_active)" || bad "blocked with stop_hook_active" "$out"
out=$(stop nostore); [ -z "$out" ] && ok "quiet when the session edited nothing" || bad "output with no store" "$out"
feature "$f1" done; feature "$f2" new; store s2 "$tmp/proj/README.md" "$f1" "$f2"; out=$(stop s2)
[[ $out == *'systemMessage":"The A Skill: warning'* && $out != *'"decision":"block"'* ]] && ok "reads every feature file in the store (the second one has the open row)" || bad "missed the second file" "$out"
if command -v cygpath >/dev/null 2>&1; then
  feature "$f1" new; w=$(cygpath -w "$f1"); w=${w//\\/\\\\}; store s3 "$w"; out=$(stop s3)
  [[ $out == *'systemMessage":"The A Skill: warning'* && $out != *'"decision":"block"'* ]] && ok "reads a Windows path stored with doubled backslashes" || bad "missed a Windows path" "$w $out"
fi
feature "$f1" new "| T | Ask | State |"; store s4 "$f1"; out=$(stop s4)
[[ $out != *'"decision":"block"'* && $out == *systemMessage* && $out == *01-a.md* ]] && ok "a drifted header never blocks and is said" || bad "drifted header" "$out"
out=$(stop s4); [ -z "$out" ] && ok "the notice comes once per session" || bad "the notice repeated" "$out"
feature "$f2" new; chmod 000 "$f2" 2>/dev/null
if [ -r "$f2" ]; then printf 'skip  an unreadable file (this file system cannot take read permission away)\n'
else store s7 "$f2"; out=$(stop s7); [[ $out != *'"decision":"block"'* && $out == *systemMessage* && $out == *02-b.md* ]] && ok "an unreadable file never blocks and is said" || bad "unreadable file" "$out"; fi
chmod 644 "$f2" 2>/dev/null
printf '# x\n\n## Tasks\n\n%s\n%s\n| T7 | run ls | grep x | side | — | I2 | subagent | new | x |\n' "$hdr" "$sep" > "$f1"; store s8 "$f1"; out=$(stop s8)
[[ $out == *'systemMessage":"The A Skill: warning'* && $out != *'"decision":"block"'* && $out == *T7* ]] && ok "a | inside the Ask cell does not hide the State" || bad "a | in a cell turned the file off" "$out"
feature "$f1" "maybe"; store s5 "$f1"; out=$(stop s5)
[[ $out != *'"decision":"block"'* && $out == *systemMessage* ]] && ok "an unknown State never blocks and is said" || bad "unknown State" "$out"
feature "$f1" new; store s6 "$f1"; out=$(A_SKILL_LEARNING=1 TS_STATE_DIR="$tmp/state" bash "$hook" <<< '{"session_id":"s6","stop_hook_active":false}')
[ -z "$out" ] && ok "quiet in a learning run" || bad "ran in a learning run" "$out"

echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
