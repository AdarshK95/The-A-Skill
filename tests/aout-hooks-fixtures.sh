#!/bin/bash
# Checks the A-OUT hooks (hooks/aout-start.sh, aout-handback.sh, aout-stop.sh, aout-label.sh) on the REAL inputs saved by the
# live test (tests/fixtures/aout/), and the failsafes (R16): inputs damaged the way a Claude Code update might damage them
# (a field missing, renamed, of another type, not JSON) must give no block, no deny and exactly one notice for the user.
# Run by tests/aout-fixtures.sh, or alone: bash tests/aout-hooks-fixtures.sh
here=$(cd "${0%/*}/.." && pwd); hooks="$here/hooks"; fx="$here/tests/fixtures/aout"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1  <- $2"; }
rr=$tmp/runs; if command -v cygpath >/dev/null 2>&1; then rr=$(cygpath -m "$tmp")/runs; fi
mkdir -p "$tmp/runs/proj"
py=""; for c in python3 python py; do command -v $c >/dev/null 2>&1 && { py=$c; break; }; done
unset A_SKILL_LEARNING
export CLAUDE_PLUGIN_ROOT=$here
awk '$0=="<!-- example: report -->"{f=1;next} f&&/^```$/{c++; if(c==2){exit} next} f&&c==1{print}' "$here/templates/agent-output.md" > "$tmp/runs/proj/report.md"
printf 'A-OUT v1\nKind: essay\n' > "$tmp/runs/proj/bad.md"
n=0
fresh() { n=$((n+1)); export AOUT_RUNS=$rr AOUT_STATE=$tmp/st$n AOUT_TMP=$tmp/tmp$n; mkdir -p "$AOUT_TMP"; }
swap() { local t=$1; printf '%s' "${t//"$2"/"$3"}"; }
sub() { local t; t=$(< "$fx/$1"); printf '%s' "${t//@@RUNS@@/$rr}"; }
run() { printf '%s' "$2" | bash "$hooks/$1.sh" 2>"$tmp/err"; RC=$?; }
has() { [[ $2 == *"$3"* ]] && ok "$1" || bad "$1" "no '$3' in ${2:0:120}"; }
lacks() { [[ $2 != *"$3"* ]] && ok "$1" || bad "$1" "found '$3' in ${2:0:120}"; }
silent() { [ -z "$2" ] && [ "$RC" = 0 ] && ok "$1" || bad "$1" "rc=$RC out=${2:0:120}"; }
isjson() { if [ -z "$py" ]; then ok "$1 (no python here: json not parsed)"; return; fi; printf '%s' "$2" | $py -I -c 'import json,sys; json.loads(sys.stdin.read())' 2>/dev/null && ok "$1" || bad "$1" "not JSON: ${2:0:100}"; }

# ---- aout-start: a pointer, never the schema; by type; skips
fresh; o=$(printf '%s' "$(sub start-general.json)" | bash "$hooks/aout-start.sh")
has "start: a writer gets a pointer to the contract" "$o" "Output contract:"; has "start: ... and its agent id" "$o" "ac8fe7cd8933fbe5b"
lacks "start: ... but not the schema itself" "$o" "Kind: review"; isjson "start: output is JSON" "$o"
len=${#o}; (( len < 1000 )) && ok "start: the injected text is short ($len characters of JSON)" || bad "start: length" "$len"
o=$(printf '%s' "$(sub start-explore.json)" | bash "$hooks/aout-start.sh"); has "start: a helper with no Write tool is told to answer A-OUT-DIRECT" "$o" "cannot write files"
t=$(sub start-general.json); o=$(printf '%s' "${t/\"general-purpose\"/\"a:reporter\"}" | bash "$hooks/aout-start.sh"); has "start: this plugin's own agent type (a:reporter) is not skipped" "$o" "Output contract:"
o=$(printf '%s' "${t/\"general-purpose\"/\"council:reviewer\"}" | bash "$hooks/aout-start.sh"); [ -z "$o" ] && ok "start: another plugin's agent is skipped" || bad "start: other plugin" "$o"
o=$(printf '%s' "${t/\"general-purpose\"/\"\"}" | bash "$hooks/aout-start.sh"); [ -z "$o" ] && ok "start: an empty agent_type (Claude Code's own agent) is skipped" || bad "start: empty type" "$o"
o=$(A_SKILL_LEARNING=1 bash "$hooks/aout-start.sh" <<< "$t"); [ -z "$o" ] && ok "start: a learning run gets nothing" || bad "start: learning" "$o"

# ---- aout-handback
fresh; H=$(sub handback-file.json)
o=$(printf '%s' "$H" | bash "$hooks/aout-handback.sh")
has "handback: a good report is allowed" "$o" '"permissionDecision":"allow"'; has "handback: ... with the label" "$o" "A-OUT report: correct format"; has "handback: ... and the report's head" "$o" "Kind: review"
has "handback: ... and the original line kept" "$o" "A-OUT-FILE:"; isjson "handback: output is JSON" "$o"
fresh; X=${H//\"message\":\"/\"extra\":7,\"message\":\"}; o=$(printf '%s' "$X" | bash "$hooks/aout-handback.sh"); has "handback: every other tool_input field is kept as it came" "$o" '"extra":7'
fresh; B=${H//report.md/bad.md}
o=$(printf '%s' "$B" | bash "$hooks/aout-handback.sh"); has "handback: a bad report is sent back once (deny)" "$o" '"permissionDecision":"deny"'
has "handback: ... with the contract prefix and no-redo sentence" "$o" "A-OUT contract:"; has "handback: ... and the defects" "$o" "unknown Kind: essay"; isjson "handback: deny output is JSON" "$o"
[ -f "$AOUT_STATE/a38197cec2bbe4e9d" ] && ok "handback: the one-chance count is written" || bad "handback: count" "no file"
o=$(printf '%s' "$B" | bash "$hooks/aout-handback.sh"); has "handback: the second time it is passed on (allow)" "$o" '"permissionDecision":"allow"'
has "handback: ... with a SCHEMA MISMATCH label" "$o" "SCHEMA MISMATCH"; has "handback: ... and a line for the user" "$o" '"systemMessage":"The A Skill: report'
fresh; M=${H//report.md/nope.md}; o=$(printf '%s' "$M" | bash "$hooks/aout-handback.sh"); has "handback: a missing file by a writer gets its one chance" "$o" "deny"
fresh; E=${M//general-purpose/Explore}; o=$(printf '%s' "$E" | bash "$hooks/aout-handback.sh"); lacks "handback: a missing file by a helper with no Write tool is not sent back" "$o" "deny"; has "handback: ... it is labelled" "$o" "SCHEMA MISMATCH"
fresh; Dr=$(sub handback-file.json); Dm=${Dr/A-OUT-FILE:/A-OUT v1\\nKind: review\\nA-OUT-FILE:}
o=$(printf '%s' "${Dr/A-OUT-FILE: /Saved. A-OUT-FILE: }" | bash "$hooks/aout-handback.sh"); has "handback: a path line with text before it counts as broken" "$o" "deny"
fresh; o=$(printf '%s' "$Dm" | bash "$hooks/aout-handback.sh"); has "handback: a report dumped as text counts as broken" "$o" "deny"
fresh; o=$(swap "$Dr" "$rr/proj/report.md" "C:/Windows/x.md" | bash "$hooks/aout-handback.sh"); has "handback: a path outside the runs folder counts as broken" "$o" "outside the runs folder"
fresh; o=$(swap "$Dr" "$rr/proj/report.md" "$rr/proj/../../x.md" | bash "$hooks/aout-handback.sh"); has "handback: a path with .. out of the runs folder is refused" "$o" "outside the runs folder"
if command -v cygpath >/dev/null 2>&1; then
  w=$(cygpath -w "$tmp/runs/proj/report.md"); w=${w//\\/\\\\}; fresh; o=$(swap "$Dr" "$rr/proj/report.md" "$w" | bash "$hooks/aout-handback.sh"); has "handback: a C:\\ path is accepted" "$o" "correct format"
  m=$(cygpath -m "$tmp/runs/proj/report.md"); u="/${m:0:1}${m:2}"; u=${u,}; fresh; o=$(swap "$Dr" "$rr/proj/report.md" "$u" | bash "$hooks/aout-handback.sh"); has "handback: a /c/ path is accepted" "$o" "correct format"
fi
fresh; o=$(printf '%s' "$(sub handback-direct.json)" | bash "$hooks/aout-handback.sh"); [ -z "$o" ] && ok "handback: a direct answer is untouched" || bad "handback: direct" "$o"
fresh; o=$(swap "$H" "A-OUT-FILE: $rr/proj/report.md" "just an answer" | bash "$hooks/aout-handback.sh"); [ -z "$o" ] && ok "handback: a plain answer with no marker is untouched" || bad "handback: none" "$o"
fresh; o=$(printf '%s' "${H/\"general-purpose\"/\"council:x\"}" | bash "$hooks/aout-handback.sh"); [ -z "$o" ] && ok "handback: another plugin's agent is untouched" || bad "handback: other plugin" "$o"
fresh; before=$(find "$tmp/runs" -path '*/.state' -prune -o -type f -exec cksum {} + | sort); printf '%s' "$B" | bash "$hooks/aout-handback.sh" > /dev/null; printf '%s' "$H" | bash "$hooks/aout-handback.sh" > /dev/null; after=$(find "$tmp/runs" -path '*/.state' -prune -o -type f -exec cksum {} + | sort)
[ "$before" = "$after" ] && ok "handback: no report file was written, moved or changed" || bad "handback: runs folder changed" ""

# ---- aout-stop (the plain path)
fresh; S=$(sub stop-plain.json)
o=$(printf '%s' "$S" | bash "$hooks/aout-stop.sh"); [ -z "$o" ] && ok "stop: a good report is not blocked" || bad "stop: good" "$o"
o=$(printf '%s' "${S//report.md/bad.md}" | bash "$hooks/aout-stop.sh"); has "stop: a bad report is blocked once" "$o" '"decision":"block"'; has "stop: ... with the contract prefix" "$o" "A-OUT contract:"; isjson "stop: block output is JSON" "$o"
o=$(printf '%s' "${S//\"stop_hook_active\":false/\"stop_hook_active\":true}" | bash "$hooks/aout-stop.sh"); [ -z "$o" ] && ok "stop: the second stop (stop_hook_active true) is never blocked" || bad "stop: second" "$o"
o=$(printf '%s' "$(sub stop-handback.json)" | bash "$hooks/aout-stop.sh"); [ -z "$o" ] && ok "stop: a hand-back path stop (no message in the input) is untouched and silent" || bad "stop: handback path" "$o"
o=$(printf '%s' "$(sub stop-internal.json)" | bash "$hooks/aout-stop.sh"); [ -z "$o" ] && ok "stop: an internal agent (empty agent_type) is untouched" || bad "stop: internal" "$o"
o=$(printf '%s' "${S//report.md/nope.md}" | bash "$hooks/aout-stop.sh"); has "stop: a missing file by a writer is blocked once" "$o" "block"
o=$(printf '%s' "${S//report.md/nope.md}" | sed 's/"general-purpose"/"Explore"/' | bash "$hooks/aout-stop.sh"); [ -z "$o" ] && ok "stop: a missing file by a helper with no Write tool is not blocked" || bad "stop: nowrite" "$o"
o=$(printf '%s' "${S/A-OUT-FILE: /Done. A-OUT-FILE: }" | bash "$hooks/aout-stop.sh"); has "stop: a path line with text before it is blocked as broken" "$o" "block"
before=$(find "$tmp/runs" -type f -exec cksum {} + | sort); printf '%s' "${S//report.md/bad.md}" | bash "$hooks/aout-stop.sh" >/dev/null; after=$(find "$tmp/runs" -type f -exec cksum {} + | sort)
[ "$before" = "$after" ] && ok "stop: nothing is written" || bad "stop: wrote" ""

# ---- aout-label (the plain path)
fresh; L=$(sub label-plain.json)
o=$(printf '%s' "$L" | bash "$hooks/aout-label.sh"); has "label: a good plain-path report is labelled correct" "$o" "correct format"; has "label: ... with the head" "$o" "Kind: review"; isjson "label: output is JSON" "$o"
o=$(printf '%s' "${L//report.md/bad.md}" | bash "$hooks/aout-label.sh"); has "label: a bad report is labelled SCHEMA MISMATCH" "$o" "SCHEMA MISMATCH"; has "label: ... and the user is told" "$o" '"systemMessage"'
o=$(printf '%s' "$(sub label-handback.json)" | bash "$hooks/aout-label.sh"); [ -z "$o" ] && ok "label: a hand-back result is not labelled again" || bad "label: handback" "$o"
o=$(printf '%s' "$(sub label-async.json)" | bash "$hooks/aout-label.sh"); [ -z "$o" ] && ok "label: a background launch is not a result" || bad "label: async" "$o"
o=$(printf '%s' "${L//\"description\"/\"run_in_background\":true,\"description\"}" | bash "$hooks/aout-label.sh"); [ -z "$o" ] && ok "label: run_in_background is skipped" || bad "label: bg" "$o"
o=$(swap "$L" "A-OUT-FILE: $rr/proj/report.md" 'A-OUT-DIRECT\nan answer' | bash "$hooks/aout-label.sh"); [ -z "$o" ] && ok "label: a direct answer is untouched" || bad "label: direct" "$o"

# ---- failsafes (R16): damaged inputs fail open and tell the user once
damage() { # <hook> <name> <json>: no block, no deny, exit 0, exactly one user line; the second run is silent
  fresh; local o1 o2; o1=$(printf '%s' "$3" | bash "$hooks/$1.sh" 2>/dev/null); local rc=$?; o2=$(printf '%s' "$3" | bash "$hooks/$1.sh" 2>/dev/null)
  if [ $rc -eq 0 ] && [[ $o1 == '{"systemMessage":"The A Skill: '*"could not read"* ]] && [[ $o1 != *deny* && $o1 != *block* && $o1 != *permissionDecision* ]] && [ -z "$o2" ]; then ok "failsafe: $2"; else bad "failsafe: $2" "rc=$rc first=${o1:0:100} second=${o2:0:40}"; fi
}
t=$(sub start-general.json)
damage aout-start "start: a missing agent_id" "${t/\"agent_id\"/\"agent_idx\"}"
damage aout-start "start: agent_type of another type" "${t/\"agent_type\":\"general-purpose\"/\"agent_type\":5}"
damage aout-start "start: not JSON" "this is not json"
damage aout-handback "handback: tool_input renamed" "${H/\"tool_input\"/\"tool_inputx\"}"
damage aout-handback "handback: message renamed" "${H/\"message\"/\"messagex\"}"
damage aout-handback "handback: message of another type" "$(printf '%s' "$H" | sed 's/"message":"[^"]*"/"message":5/')"
damage aout-handback "handback: not JSON" "<html>"
damage aout-stop "stop: stop_hook_active renamed" "${S/\"stop_hook_active\"/\"stop_hook_activex\"}"
damage aout-stop "stop: last_assistant_message of another type" "$(printf '%s' "$S" | sed 's/"last_assistant_message":"[^"]*"/"last_assistant_message":5/')"
damage aout-stop "stop: not JSON" ""
damage aout-label "label: tool_response renamed" "${L/\"tool_response\"/\"tool_responsex\"}"
damage aout-label "label: the reply text moved" "$(printf '%s' "$L" | sed 's/"text":/"textx":/')"
damage aout-label "label: not JSON" "{"
# the checker missing: no block, one notice
# (a hook finds the checker through CLAUDE_PLUGIN_ROOT/hooks, so each stub lives in its own plugin-shaped folder)
fresh; mkdir -p "$tmp/pr2"; cp -r "$hooks" "$tmp/pr2/hooks"; rm -f "$tmp/pr2/hooks/aout-check.sh"
o=$(printf '%s' "$B" | CLAUDE_PLUGIN_ROOT="$tmp/pr2" bash "$tmp/pr2/hooks/aout-handback.sh" 2>/dev/null); rc=$?
[ $rc -eq 0 ] && [[ $o != *deny* ]] && [[ $o == *systemMessage* ]] && ok "failsafe: a missing checker blocks nothing (exit 0, no deny) and tells the user" || bad "failsafe: missing checker" "rc=$rc out=${o:0:100}"
# a checker that exits 1 and says nothing is a failed checker, not a clean report (round 2 of the build review): no block, no deny, a notice
fresh; mkdir -p "$tmp/pr3"; cp -r "$hooks" "$tmp/pr3/hooks"; printf '#!/bin/bash\n[ "$1" = --reply ] && exec bash "%s/aout-check.sh" "$@"\nexit 1\n' "$hooks" > "$tmp/pr3/hooks/aout-check.sh"   # --reply works, --file says nothing
o=$(printf '%s' "${H//report.md/bad.md}" | CLAUDE_PLUGIN_ROOT="$tmp/pr3" bash "$tmp/pr3/hooks/aout-handback.sh" 2>/dev/null); rc=$?
[ $rc -eq 0 ] && [[ $o != *deny* ]] && [[ $o == *systemMessage* ]] && ok "failsafe: a checker that exits 1 with no text blocks nothing in handback and tells the user" || bad "failsafe: silent exit 1, handback" "rc=$rc out=${o:0:120}"
fresh; o=$(printf '%s' "${S//report.md/bad.md}" | CLAUDE_PLUGIN_ROOT="$tmp/pr3" bash "$tmp/pr3/hooks/aout-stop.sh" 2>/dev/null); rc=$?
[ $rc -eq 0 ] && [[ $o != *'"decision":"block"'* ]] && [[ $o == *systemMessage* ]] && ok "failsafe: ... and in stop" || bad "failsafe: silent exit 1, stop" "rc=$rc out=${o:0:120}"

# ---- the 30-day cleanup in hooks/start.sh (feature 16): old files under the runs folder only, an error told at the next start
cl=$tmp/cleanup; runsp="$cl/h/.a-skill/runs"; mkdir -p "$runsp/proj" "$cl/cfg" "$cl/other"
touch -d '31 days ago' "$runsp/proj/old-report.md" "$cl/other/old-elsewhere.md" 2>/dev/null
touch "$runsp/proj/new-report.md"
startrun() { printf '{}' | AOUT_RUNS="$1" CLAUDE_CONFIG_DIR="$cl/cfg" CLAUDE_PROJECT_DIR="$cl" CLAUDE_PLUGIN_ROOT="$here" A_SKILL_SCAN_ROOT="$cl/none" bash "$hooks/start.sh" 2>/dev/null; }
o=$(startrun "$runsp"); sleep 3
[ ! -e "$runsp/proj/old-report.md" ] && ok "cleanup: a file older than 30 days is deleted" || bad "cleanup: old file kept" ""
[ -e "$runsp/proj/new-report.md" ] && ok "cleanup: a file from today is kept" || bad "cleanup: new file deleted" ""
[ -e "$cl/other/old-elsewhere.md" ] && ok "cleanup: nothing outside the runs folder is touched" || bad "cleanup: touched another folder" ""
mkdir -p "$cl/notruns"; touch -d '31 days ago' "$cl/notruns/old.md"; o=$(startrun "$cl/notruns"); sleep 2
[ -e "$cl/notruns/old.md" ] && ok "cleanup: a path that does not end in /.a-skill/runs is never cleaned" || bad "cleanup: wrong path cleaned" ""
printf 'find: cannot delete a-file: Permission denied\n' > "$runsp/.state/cleanup.err"; o=$(startrun "$runsp"); sleep 1
[[ $o == *"cleanup of old A-OUT reports failed last time"* ]] && ok "cleanup: a failure of the last run is told in one line at the next start" || bad "cleanup: failure not told" "${o:0:160}"
[ ! -s "$runsp/.state/cleanup.err" ] && ok "cleanup: ... and told once" || bad "cleanup: error file kept" ""

# ---- the self-test replays the real inputs, and shows FAILED on a damaged one
o=$(bash "$hooks/aout-selftest.sh" 2>&1); rc=$?; [ $rc -eq 0 ] && [[ $o == *"aout-handback: ok"* ]] && ok "selftest: passes on the real saved inputs" || bad "selftest: pass" "rc=$rc ${o:0:200}"
mkdir -p "$tmp/fx"; cp "$fx"/*.json "$tmp/fx/"; sed -i 's/"tool_input"/"tool_inputx"/' "$tmp/fx/handback-file.json"
o=$(AOUT_FIXTURES="$tmp/fx" bash "$hooks/aout-selftest.sh" 2>&1); rc=$?; [ $rc -eq 1 ] && [[ $o == *"aout-handback: FAILED"* ]] && ok "selftest: a damaged saved input gives FAILED and exit 1 (seen failing)" || bad "selftest: damaged" "rc=$rc ${o:0:200}"

printf '\nhooks: %s passed, %s failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
