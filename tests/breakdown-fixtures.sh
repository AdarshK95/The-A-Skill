#!/bin/bash
# Checks hooks/breakdown.sh. Run: bash tests/breakdown-fixtures.sh
# Part 1: every case in tests/breakdown-fixtures.txt ("=== fire <name>" or "=== quiet <name>", text to the next "===").
# Part 2: the behaviours: injected first-line text, answer window, open-work reference, numbers-only log, big-paste speed.
# Add a case for every prompt that fired when it should not have, or stayed quiet when it should have fired.
here=$(cd "${0%/*}/.." && pwd); hook="$here/hooks/breakdown.sh"
esc() { local s=${1//\\/\\\\}; s=${s//\"/\\\"}; s=${s//$'\n'/\\n}; printf '%s' "$s"; }
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1"; }
# fire <session> <prompt>: runs the hook with its own state and log under $tmp; prints its output
fire() { BD_STATE_DIR="$tmp/state" BD_LOG="$tmp/log" CLAUDE_PROJECT_DIR="${PROJ:-$tmp/none}" bash "$hook" <<< "{\"session_id\":\"$1\",\"cwd\":\"x\",\"prompt\":\"$(esc "$2")\"}"; }
mkdir -p "$tmp/state"

run() {
  [ -z "$name" ] && return
  rm -rf "$tmp/state"; mkdir -p "$tmp/state"
  local out; out=$(fire "t" "$text")
  local got=quiet; [ -n "$out" ] && got=fire
  local why=${out#*this message matched (}; why=${why%%)*}
  if [ "$got" = "$want" ]; then ok "$want  $name ${out:+($why)}"; else bad "want $want got $got  $name ${out:+($why)}"; fi
}
name=""; text=""
while IFS= read -r line; do
  if [[ $line == "=== "* ]]; then run; set -- ${line#=== }; want=$1; shift; name="$*"; text=""
  else text+="$line"$'\n'; fi
done < "$here/tests/breakdown-fixtures.txt"
run

dump="I want you to look at the plan and also fix the hook and also the skill and maybe the readme etcetera"
answer=$'1. defaults\n2. trial\n3. yes'

# the injected text carries the first-line rule
out=$(fire a "$dump")
[[ $out == *"Read as"* && $out == *"Sub-tasks:"* && $out == *"turn.md item 2"* && $out == *"fenced code block"* ]] && ok "injected text asks for the first line (type, count, Read as)" || bad "injected text is missing the first-line rule"
[[ $out == *'"hookEventName":"UserPromptSubmit"'* ]] && ok "output is a UserPromptSubmit hook result" || bad "output shape"
node -e 'JSON.parse(process.argv[1])' "$out" 2>/dev/null && ok "output is valid JSON" || bad "output is not valid JSON"
sm=${out#*\"systemMessage\":\"}; sm=${sm%%\"*}
[[ $sm == "The A Skill: "?* && $sm != *[0-9]" words"* ]] && ok "the line you see reads like the agent speaking, with no counts" || bad "the line you see is not the agent-style line" "$sm"

# the answer window: a short message right after a fire is the answer; another session and an expired window fire again
rm -rf "$tmp/state"; mkdir -p "$tmp/state"
fire s1 "$dump" >/dev/null
[ -z "$(fire s1 "$answer")" ] && ok "answer right after a fire stays quiet" || bad "answer re-fired"
[ -n "$(fire s2 "$answer")" ] && ok "the same list in another session fires" || bad "other session was suppressed"
[ -n "$(BD_ANSWER_SECS=0 fire s1 "$answer")" ] && ok "an expired window fires again" || bad "expired window still suppressed"
big=$(printf 'word also line? %.0s' $(seq 1 60))
[ -n "$(fire s1 "$big")" ] && ok "a long message right after a fire still fires" || bad "a long message was suppressed as an answer"

# the open work is shown as a reference only, and never when it is closed or absent
PROJ="$tmp/proj"; mkdir -p "$PROJ/_docs/activity/2026-12/2026-12-03"
printf 'Feature: Test feature\nPhase: Plan (clarify)\n' > "$PROJ/_docs/activity/2026-12/2026-12-03/01-x.md"
out=$(fire c1 "$dump")
[[ $out == *'Test feature'* && $out == *"for reference only"* ]] && ok "open work named as a reference" || bad "open work not shown"
printf 'Feature: Test feature\nPhase: Closed\n' > "$PROJ/_docs/activity/2026-12/2026-12-03/01-x.md"
out=$(fire c2 "$dump")
[[ $out != *'Test feature'* ]] && ok "closed work is not shown" || bad "closed work shown"
PROJ=""; out=$(fire c3 "$dump")
[[ $out == *"four indented labelled lines"* && $out == *"the Plan line as hooks/plan.md says"* && $out != *"My plan"* ]] && ok "injected text asks for a four-line box and the Plan line below it (feature 29)" || bad "injected text still has My plan in the box, or no Plan line" "$out"
[[ $out == *"Read as"* && $out != *"Open work, for reference"* ]] && ok "no project: still asks for the first line, no open work" || bad "no-project case"
# feature 29 R7: an agent's report or a task notice is not the user's words: the breakdown stays quiet, however long it is
rep='Another Claude session sent a message:\n<agent-message from="x">\nreport with many words also also also and then maybe i think etcetera'
for p in "$rep" '<agent-message from="x">\n[Subagent hand-back] report also also also maybe i think etcetera' '<system-reminder>\n[SYSTEM NOTIFICATION - NOT USER INPUT]\nalso also also maybe i think etcetera?' '<task-notification>\nalso also also maybe i think?'; do
  out=$(fire r7 "$(printf '%b' "$p") $(printf 'word %.0s' $(seq 1 150))")
  [ -z "$out" ] && ok "agent report or task notice stays quiet: ${p:0:30}" || bad "fired on an agent report or task notice: ${p:0:30}"
done
# a project that names its docs folder with the older key docs_root: (feature 2)
PROJ="$tmp/proj2"; mkdir -p "$PROJ/.a" "$PROJ/docs/activity/2026-12/2026-12-03"
printf 'name: x\ndocs_root: docs/\n' > "$PROJ/.a/project.md"
printf 'Feature: Old key feature\nPhase: Plan (clarify)\n' > "$PROJ/docs/activity/2026-12/2026-12-03/01-x.md"
out=$(fire c4 "$dump")
[[ $out == *'Old key feature'* && $out == *"for reference only"* ]] && ok "docs_root: names the docs folder: open work named" || bad "docs_root not read"
PROJ=""

# the log holds numbers only, never the prompt
: > "$tmp/log"; fire l1 "I want you to rename zebraquartz and also fix it etcetera maybe" >/dev/null; fire l2 "go" >/dev/null
grep -q 'fired=Y' "$tmp/log" && grep -q 'fired=N' "$tmp/log" && ok "log has a line for a fire and for a quiet message" || bad "log lines missing"
grep -qi 'zebraquartz\|rename' "$tmp/log" && bad "the log holds prompt text" || ok "the log holds no prompt text"

# a big paste is fast: 20,000 words used to take 11 seconds
long=$(printf 'word %.0s' $(seq 1 20000)); s=$(date +%s%N); out=$(fire b1 "$long"); e=$(date +%s%N); ms=$(( (e-s)/1000000 ))
[ -n "$out" ] && [ "$ms" -lt 3000 ] && ok "20,000-word paste fires in ${ms} ms (limit 3000)" || bad "20,000-word paste: ${ms} ms or did not fire"

# feature 23: a message sent while the agent works. Transcript shapes copied from a real chat (E11 of feature 23):
# the mid-run message is a queued_command attachment with origin human, written before the hook runs; a fresh one is a user entry.
firet() { BD_STATE_DIR="$tmp/state" BD_LOG="$tmp/log" CLAUDE_PROJECT_DIR="$tmp/none" bash "$hook" <<< "{\"session_id\":\"$1\",\"transcript_path\":\"$2\",\"cwd\":\"x\",\"prompt\":\"$(esc "$3")\"}"; }
tr_tool='{"parentUuid":"a","type":"assistant","message":{"role":"assistant","content":[{"type":"tool_use","name":"Bash"}],"stop_reason":"tool_use"}}
{"parentUuid":"b","type":"user","message":{"role":"user","content":[{"type":"tool_result","content":"Command was moved to the background"}]}}'
tr_q='{"parentUuid":"c","isSidechain":false,"attachment":{"type":"queued_command","prompt":[{"type":"text","text":"which python?"}],"commandMode":"prompt","origin":{"kind":"human"}},"type":"attachment"}'
tr_noise='{"type":"queue-operation","operation":"dequeue"}
{"parentUuid":"d","attachment":{"type":"hook_success","hookEvent":"UserPromptSubmit"},"type":"attachment"}
{"type":"file-history-snapshot"}'
tr_notice='{"parentUuid":"e","attachment":{"type":"queued_command","prompt":"<task-notification>done</task-notification>","commandMode":"task-notification"},"type":"attachment"}'
tr_fresh='{"parentUuid":"f","type":"user","message":{"role":"user","content":"which python?"}}'
tr_int='{"parentUuid":"g","type":"user","message":{"role":"user","content":[{"type":"text","text":"[Request interrupted by user]"}]}}'
mk() { printf '%s\n' "$@" > "$tmp/tr.jsonl"; }
rm -rf "$tmp/state"; mkdir -p "$tmp/state"
mk "$tr_tool" "$tr_q" "$tr_noise"; out=$(firet m1 "$tmp/tr.jsonl" "which python?")
[[ $out == *"inflight.md"* ]] && ok "a short message sent mid-run fires and points to inflight.md" || bad "a mid-run message was not sorted"
sm=${out#*\"systemMessage\":\"}; sm=${sm%%\"*}
[[ $sm == "The A Skill: sorting your message against the running work." ]] && ok "the mid-run line you see says it is sorting" || bad "mid-run line you see" "$sm"
node -e 'JSON.parse(process.argv[1])' "$out" 2>/dev/null && ok "the mid-run output is valid JSON" || bad "the mid-run output is not valid JSON"
mk "$tr_tool" "${tr_q//which python?//a:plan build x}"; out=$(firet m2 "$tmp/tr.jsonl" "/a:plan build x")
[[ $out == *"inflight.md"* ]] && ok "a slash command sent mid-run is sorted too" || bad "a mid-run slash command was let through"
mk "$tr_tool" "$tr_int" "$tr_fresh" "$tr_noise"; out=$(firet m3 "$tmp/tr.jsonl" "which python?")
[ -z "$out" ] && ok "a short fresh message after an interrupt stays quiet (not mid-run)" || bad "a message after an interrupt was taken as mid-run"
mk "$tr_tool" "$tr_notice" "$tr_fresh" "$tr_noise"; out=$(firet m4 "$tmp/tr.jsonl" "which python?")
[ -z "$out" ] && ok "a fresh message after a task notice stays quiet" || bad "a fresh message after a task notice was taken as mid-run"
mk "$tr_tool" "$tr_q" "$tr_noise"; out=$(BD_STATE_DIR="$tmp/state" BD_LOG="$tmp/log" CLAUDE_PROJECT_DIR="$tmp/none" bash "$hook" <<< '{"session_id":"m5","cwd":"x","prompt":"which python?"}')
[ -z "$out" ] && ok "no transcript_path: a short message stays quiet, as before" || bad "no transcript_path changed the old behaviour"
out=$(firet m6 "$tmp/missing.jsonl" "which python?"); [ -z "$out" ] && ok "a missing transcript (first message of a chat): silent, treated as new" || bad "a missing transcript was not silent or was sorted" "$out"
out=$(firet m6 "$tmp/missing.jsonl" "which python?"); [ -z "$out" ] && ok "a missing transcript stays silent on a repeat" || bad "a missing transcript repeated a notice" "$out"
mk "$tr_tool" "$tr_q" "$tr_noise"; firet m7 "$tmp/tr.jsonl" "which python?" >/dev/null
mk "$tr_fresh"; [ -n "$(firet m7 "$tmp/tr.jsonl" "$answer")" ] && ok "a short list after a mid-run fire is not taken as an answer" || bad "a mid-run fire opened the answer window"
# the human-origin check can fail: a task notice as the newest entry is not a message from the user
mk "$tr_tool" "$tr_notice" "$tr_noise"; out=$(firet m8 "$tmp/tr.jsonl" "which python?")
[ -z "$out" ] && ok "a task notice as the newest entry is not mid-run" || bad "a task notice was taken as the user's mid-run message"
# a long transcript costs little: real lines reach 600 KB; the read is bounded in bytes, not lines
big=$(printf 'x%.0s' $(seq 1 600000)); bl="{\"type\":\"api-request-blob\",\"body\":\"$big\"}"
{ for k in 1 2 3 4 5 6; do printf '%s\n' "$bl"; done; printf '%s\n' "$tr_tool" "$tr_q" "$tr_noise"; } > "$tmp/big.jsonl"
s0=$(date +%s%N); firet m9b "$tmp/none.jsonl" "which python?" >/dev/null; e0=$(date +%s%N); base=$(( (e0-s0)/1000000 ))
s0=$(date +%s%N); out=$(firet m9 "$tmp/big.jsonl" "which python?"); e0=$(date +%s%N); ms=$(( (e0-s0)/1000000 ))
[[ $out == *"inflight.md"* ]] && [ "$ms" -lt $((base + 700)) ] && ok "a 3.6 MB transcript: mid-run found in ${ms} ms (no transcript: ${base} ms; limit +700)" || bad "big transcript: ${ms} ms (no transcript: ${base} ms) or not found"
mid=$(printf 'y%.0s' $(seq 1 100000)); ml="{\"type\":\"queue-operation\",\"body\":\"$mid\"}"
{ for k in 1 2 3 4 5 6; do printf '%s\n' "$bl"; done; printf '%s\n' "$tr_q" "$ml"; } > "$tmp/big2.jsonl"
out=$(firet m10 "$tmp/big2.jsonl" "which python?"); [[ $out == *"inflight.md"* ]] && ok "a mid-run message behind a 100 KB line is still found (the wider scan)" || bad "the wider scan missed a mid-run message"
# R7: a few typed words plus a marked paste is sized by the typed words; a paste alone is sized whole
pst=$(printf 'line of pasted log text number %s\n' $(seq 1 40))
mk "$tr_fresh"; out=$(firet p1 "$tmp/tr.jsonl" "continue
<pasted_content id=\"ab12\">
$pst
</pasted_content id=\"ab12\">")
[ -z "$out" ] && ok "\"continue\" plus a 40-line paste stays quiet (sized by the typed word)" || bad "a typed word plus a paste fired on the paste"
out=$(firet p2 "$tmp/tr.jsonl" "<pasted_content id=\"cd34\">
$pst
</pasted_content id=\"cd34\">")
[ -n "$out" ] && ok "a message that is only a paste is sized whole" || bad "a paste-only message stayed quiet"
out=$(firet p3 "$tmp/tr.jsonl" "I want you to fix the hook and also the skill and also the readme etcetera maybe
<pasted_content id=\"ef56\">
short
</pasted_content id=\"ef56\">")
[ -n "$out" ] && ok "a big typed message with a small paste still fires" || bad "a big typed message with a paste was quiet"
# a readable transcript with no deciding line (format drift, or only bookkeeping lines) is said, never silently fresh
mk "$tr_noise"; out=$(firet m11 "$tmp/tr.jsonl" "which python?")
[[ -z $out ]] && ok "a transcript with no deciding line: treated as new, logged, nothing shown" || bad "an undecided transcript showed something" "$out"
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
