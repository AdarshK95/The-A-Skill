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

asst() { printf '{"type":"assistant","message":{"model":"%s","id":"%s","usage":{"input_tokens":%s,"cache_creation_input_tokens":%s,"cache_read_input_tokens":%s,"output_tokens":%s}}}\n' "$1" "$2" "$3" "$4" "$5" "$6"; }

# 1 no cost saved: n/a with the reason; context exact
usage 5 1000 208000; o=$(stop a1)
[[ $(msg "$o") == "The A Skill: Cost: n/a (Claude Code has saved no cost for this session yet). Context: 209K" ]] && ok "no cost saved: n/a with reason, context exact" || bad "first turn" "$(msg "$o")"
# 2 second turn: the change since the last turn
usage 5 1000 220000; o=$(stop a1)
[[ $(msg "$o") == "The A Skill: Cost: n/a (Claude Code has saved no cost for this session yet). Context: 221K + 12K" ]] && ok "second turn: context + change" || bad "second turn" "$(msg "$o")"
# 3 the context shrinks (compact or clear): a minus
usage 5 500 100000; o=$(stop a1)
[[ $(msg "$o") == "The A Skill: Cost: n/a"*"Context: 100K - "* ]] && ok "a smaller context shows a minus" || bad "shrink" "$(msg "$o")"
# 4 status line figure: exact cost, and this turn's part
printf '21 79 1000000 40.1234\n' > "$tmp/st/a-skill-status-b1"; usage 5 1000 208000; o=$(stop b1)
[[ $(msg "$o") == 'The A Skill: Cost: $40.12. Context: 209K' ]] && ok "status line cost" || bad "figures" "$(msg "$o")"
printf '21 79 1000000 40.5500\n' > "$tmp/st/a-skill-status-b1"; usage 5 1000 220000; o=$(stop b1)
[[ $(msg "$o") == 'The A Skill: Cost: $40.55 + $0.43. Context: 221K + 12K' ]] && ok "cost + this turn's part" || bad "turn cost" "$(msg "$o")"
# 5 a status line that reported no cost: no cost part, nothing invented
printf -- '-1 -1 0 x\n' > "$tmp/st/a-skill-status-c1"; usage 5 0 1000; o=$(stop c1)
[[ $(msg "$o") == "The A Skill: Cost: n/a"*"Context: 1K" ]] && ok "no cost reported: n/a" || bad "no cost" "$(msg "$o")"
# 6 no transcript and no status line: cost n/a, no context part
o=$(stop d1 "$tmp/missing.jsonl"); [[ $(msg "$o") == "The A Skill: Cost: n/a ("*")" ]] && ok "nothing known: cost n/a only" || bad "no transcript" "$o"
# 7 a tool result that mentions usage is not taken as the model's usage
printf '{"type":"user","message":{"content":"\\"usage\\":{\\"input_tokens\\":999999}"}}\n' >> "$tr"; usage 5 0 3000; printf '{"type":"user","message":{"content":"\\"usage\\": {\\"input_tokens\\":999999}"}}\n' >> "$tr"
o=$(stop e1); [[ $(msg "$o") == *"Context: 3K" ]] && ok "text in a user line is not mistaken for usage" || bad "user line" "$(msg "$o")"
# 8 Claude Code's saved cost-state; cost text in a user line is not a cost-state
usage 5 1000 208000
printf '{"type":"cost-state","sessionId":"h1","totalCostUSD":12.66839425,"modelUsage":{}}\n' >> "$tr"
o=$(stop h1); [[ $(msg "$o") == 'The A Skill: Cost: $12.66. Context: 209K' ]] && ok "saved cost-state" || bad "cost-state" "$(msg "$o")"
printf '{"type":"user","message":{"content":"\\"totalCostUSD\\":99.0"}}\n' >> "$tr"; o=$(stop h1)
[[ $(msg "$o") == 'The A Skill: Cost: $12.66. Context: 209K' ]] && ok "cost text in a user line ignored" || bad "user cost" "$(msg "$o")"
# 9 prices learned from Claude Code's saved costs for the same model. other.jsonl holds 6 saved records of claude-test-1 at $2 in, $10 out, $0.1 read, $2.5 write per million
rec() { awk -v m="$1" 'BEGIN { srand(7); for (i = 1; i <= 6; i++) { I = int(rand() * 600000); O = int(rand() * 300000); R = int(rand() * 9000000); W = int(rand() * 400000)
    printf "{\"type\":\"cost-state\",\"sessionId\":\"o%d\",\"totalCostUSD\":%.6f,\"modelUsage\":{\"%s\":{\"inputTokens\":%d,\"outputTokens\":%d,\"thinkingTokens\":0,\"cacheReadInputTokens\":%d,\"cacheCreationInputTokens\":%d,\"costUSD\":%.6f}}}\n", i, (I*2+O*10+R*0.1+W*2.5)/1e6, m, I, O, R, W, (I*2+O*10+R*0.1+W*2.5)/1e6 } }'; }
rec claude-test-1 > "$tmp/other.jsonl"
asst claude-test-1 msg_A 1000000 1000000 1000000 1000000 > "$tr"
o=$(stop j1); [[ $(msg "$o") == 'The A Skill: Cost: ~$14.60. Context: 3000K' ]] && ok "price learned per model, cost worked out (~)" || bad "learned" "$(msg "$o")"
{ asst claude-test-1 msg_A 1000000 1000000 1000000 1000000; asst claude-test-1 msg_B 1000000 0 0 0; } > "$tr"
o=$(stop j1); [[ $(msg "$o") == 'The A Skill: Cost: ~$16.60 + ~$2.00. Context: 1000K - 2000K' ]] && ok "turn cost: the change since the last turn" || bad "turn" "$(msg "$o")"
# 10 never another model's price: a second model with no saved costs makes the cost n/a, naming it
{ asst claude-test-1 msg_A 1000000 0 0 0; asst claude-new-2 msg_B 10 0 0 5; } > "$tr"
o=$(stop k1); [[ $(msg "$o") == "The A Skill: Cost: n/a (Claude Code has too few saved costs for claude-new-2 to learn its price from). Context: 10" ]] && ok "unknown price: n/a naming the model, no borrowed price" || bad "missing model" "$(msg "$o")"
# 11 Claude Code's own saved total when larger than the worked-out one (it counts sub-agents); exact, no ~
{ asst claude-test-1 msg_A 1000000 0 0 0; printf '{"type":"cost-state","sessionId":"x","totalCostUSD":9.5,"modelUsage":{"claude-test-1":{"costUSD":9.5}},"hasUnknownModelCost":false}\n'; } > "$tr"
o=$(stop l1); [[ $(msg "$o") == 'The A Skill: Cost: $9.50. Context: 1000K' ]] && ok "larger saved total wins, exact" || bad "saved wins" "$(msg "$o")"
# 12 no saved costs anywhere for the model: n/a with the reason
rm -f "$tmp/other.jsonl" "$tmp/st/a-skill-prices"; { asst claude-test-1 msg_A 1000 0 0 5; } > "$tr"
o=$(stop m1); [[ $(msg "$o") == "The A Skill: Cost: n/a (Claude Code has too few saved costs for claude-test-1 to learn its price from). Context: 1K" ]] && ok "no saved costs: n/a with reason" || bad "none" "$(msg "$o")"
# 11 learning runs print nothing; output is valid JSON with the prefix
[ -z "$(A_SKILL_LEARNING=1 stop f1)" ] && ok "silent in learning runs" || bad "learning" ""
usage 5 0 3000; o=$(stop g1); node -e 'const j=JSON.parse(process.argv[1]);if(!j.systemMessage.startsWith("The A Skill: "))process.exit(1)' "$o" && ok "valid JSON, starts with The A Skill:" || bad "json" "$o"
# 12 no session id: no output, no crash
[ -z "$(TE_STATE_DIR="$tmp/st" bash "$hook" <<< '{}')" ] && ok "no session id: quiet" || bad "no id" ""

echo "$pass passed, $fail failed"; [ "$fail" -eq 0 ]
