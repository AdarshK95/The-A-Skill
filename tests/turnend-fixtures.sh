#!/bin/bash
# Checks hooks/turnend.sh (the end-of-reply cost and context line). Run: bash tests/turnend-fixtures.sh
here=$(cd "${0%/*}/.." && pwd); hook="$here/hooks/turnend.sh"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1  <- $2"; }
tr="$tmp/t.jsonl"
usage() { printf '{"type":"assistant","message":{"usage":{"input_tokens":%s,"cache_creation_input_tokens":%s,"cache_read_input_tokens":%s,"output_tokens":9}}}\n' "$1" "$2" "$3" > "$tr"; }
stop() { TE_STATE_DIR="$tmp/st" bash "$hook" <<< "{\"session_id\":\"$1\",\"transcript_path\":\"${2:-$tr}\"}"; }
msg() { local o=${1#*systemMessage\":\"}; printf '%s' "${o%%\"*}"; }
mkdir -p "$tmp/st"

# 1 first turn, no status line: tokens exact, cost n/a with the reason, no change shown
usage 5 1000 208000; o=$(stop a1)
[[ $(msg "$o") == "The A Skill: cost n/a (the status line has not run in this window"*"· context 209k" ]] && ok "first turn without a status line: tokens, cost n/a with reason" || bad "first turn" "$(msg "$o")"
# 2 second turn: the change since the last turn
usage 5 1000 220000; o=$(stop a1)
[[ $(msg "$o") == *"context 221k (+12k)" ]] && ok "second turn shows the change (+12k)" || bad "second turn" "$(msg "$o")"
# 3 the context shrinks (compact or clear): a minus sign
usage 5 500 100000; o=$(stop a1)
[[ $(msg "$o") == *"context 100k (-"* ]] && ok "a smaller context shows a minus" || bad "shrink" "$(msg "$o")"
# 4 with the status line's figures: percent, window and cost, and this turn's cost
printf '21 79 1000000 40.1234\n' > "$tmp/st/a-skill-status-b1"; usage 5 1000 208000; o=$(stop b1)
[[ $(msg "$o") == "The A Skill: cost \$40.12 est. · context 21% = 209k of 1000k" ]] && ok "status line figures: cost, percent, window" || bad "figures" "$(msg "$o")"
printf '21 79 1000000 40.5500\n' > "$tmp/st/a-skill-status-b1"; usage 5 1000 220000; o=$(stop b1)
[[ $(msg "$o") == "The A Skill: cost \$40.55 + \$0.43 est. · context 21% = 221k (+12k) of 1000k" ]] && ok "this turn's cost and the context change" || bad "turn cost" "$(msg "$o")"
# 5 a status line that has not reported a cost: n/a, never a guess
printf -- '-1 -1 0 x\n' > "$tmp/st/a-skill-status-c1"; usage 5 0 1000; o=$(stop c1)
[[ $(msg "$o") == *"cost n/a (the status line has not reported a cost yet)"* && $(msg "$o") != *"% ="* ]] && ok "no cost yet: n/a, no percent invented" || bad "no cost" "$(msg "$o")"
# 6 no transcript: context n/a with the reason
o=$(stop d1 "$tmp/missing.jsonl")
[[ $(msg "$o") == *"context n/a (no usage found in the transcript)" ]] && ok "no transcript: context n/a with reason" || bad "no transcript" "$(msg "$o")"
# 7 a tool result that mentions usage is not taken as the model's usage
printf '{"type":"user","message":{"content":"\\"usage\\":{\\"input_tokens\\":999999}"}}\n' >> "$tr"; usage 5 0 3000; printf '{"type":"user","message":{"content":"\\"usage\\": {\\"input_tokens\\":999999}"}}\n' >> "$tr"
o=$(stop e1); [[ $(msg "$o") == *"context 3k" ]] && ok "text in a user line is not mistaken for usage" || bad "user line" "$(msg "$o")"
# 8 learning runs print nothing; output is valid JSON with the prefix
[ -z "$(A_SKILL_LEARNING=1 stop f1)" ] && ok "silent in learning runs" || bad "learning" ""
usage 5 0 3000; o=$(stop g1); node -e 'const j=JSON.parse(process.argv[1]);if(!j.systemMessage.startsWith("The A Skill: "))process.exit(1)' "$o" && ok "valid JSON, starts with The A Skill:" || bad "json" "$o"
# 9 no session id: no output, no crash
[ -z "$(TE_STATE_DIR="$tmp/st" bash "$hook" <<< '{}')" ] && ok "no session id: quiet" || bad "no id" ""

echo "$pass passed, $fail failed"; [ "$fail" -eq 0 ]
