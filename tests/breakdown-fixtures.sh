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
[[ $sm == "The A Skill: this seems to be a big one. Let me break this down properly." ]] && ok "the line you see reads like the agent speaking, with no counts" || bad "the line you see is not the agent-style line" "$sm"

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
[[ $out == *"My plan:"* && $out == *"five indented labelled lines"* ]] && ok "injected text asks for the My plan line (understood + what happens first)" || bad "injected text is missing the My plan line"
[[ $out == *"Read as"* && $out != *"Open work, for reference"* ]] && ok "no project: still asks for the first line, no open work" || bad "no-project case"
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

echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
