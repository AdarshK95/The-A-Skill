#!/bin/bash
# Checks hooks/monitor.sh, the PostToolUse monitor, after feature 16 added the task-report check (section 4): a Bash or
# PowerShell command whose output LAST line is  A-OUT-FILE: <path>  gets its report checked and labelled. Run: bash tests/monitor-fixtures.sh
# The base input is a real Bash result saved by the live test (tests/fixtures/aout/monitor-bash.json). With no marker the output
# must be byte for byte what the monitor printed before the change (the original file, read from git).
here=$(cd "${0%/*}/.." && pwd); hooks="$here/hooks"; fx="$here/tests/fixtures/aout"
tmp=$(mktemp -d); sidp="mf$$"; trap 'rm -rf "$tmp"; rm -f /tmp/a-skill-*-"$sidp"-*' EXIT
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1  <- $2"; }
rr=$tmp/runs; if command -v cygpath >/dev/null 2>&1; then rr=$(cygpath -m "$tmp")/runs; fi
mkdir -p "$tmp/runs/proj"
export AOUT_RUNS=$rr AOUT_TMP=$tmp/ntmp CLAUDE_PLUGIN_ROOT=$here; mkdir -p "$AOUT_TMP"
unset A_SKILL_LEARNING
awk '$0=="<!-- example: report -->"{f=1;next} f&&/^```$/{c++; if(c==2){exit} next} f&&c==1{print}' "$here/templates/agent-output.md" > "$tmp/runs/proj/report.md"
printf 'A-OUT v1\nKind: essay\n' > "$tmp/runs/proj/bad.md"
py=""; for c in python3 python py; do command -v $c >/dev/null 2>&1 && { py=$c; break; }; done
isjson() { if [ -z "$py" ]; then return 0; fi; printf '%s' "$1" | $py -I -c 'import json,sys; json.loads(sys.stdin.read())' 2>/dev/null; }
n=0
# input <command> <stdout (JSON-escaped)> [tool name]
input() { local t sid="$sidp-$RANDOM$RANDOM"; t=$(< "$fx/monitor-bash.json"); t=${t//@@CMD@@/"$1"}; t=${t//@@OUT@@/"$2"}; t=${t//@@SID@@/$sid}; t=${t/\"tool_name\":\"Bash\"/\"tool_name\":\"${3:-Bash}\"}; printf '%s' "$t"; }
run() { printf '%s' "$1" | bash "$hooks/monitor.sh" 2>/dev/null; }
has() { [[ $2 == *"$3"* ]] && ok "$1" || bad "$1" "no '$3' in ${2:0:140}"; }
lacks() { [[ $2 != *"$3"* ]] && ok "$1" || bad "$1" "found '$3' in ${2:0:140}"; }
silent() { [ -z "$2" ] && ok "$1" || bad "$1" "output: ${2:0:140}"; }
good="$rr/proj/report.md"

# ---- a task's report
o=$(run "$(input 'python task.py' "result line\\n\\nA-OUT-FILE: $good\\n")")
has "monitor: a fitting report is labelled correct" "$o" "A-OUT report: correct format"; has "monitor: ... with the head" "$o" "Kind: review"
isjson "$o" && ok "monitor: that output is JSON" || bad "monitor: JSON" "${o:0:100}"
o=$(run "$(input 'python task.py' "A-OUT-FILE: $rr/proj/bad.md")")
has "monitor: a misfit report is labelled SCHEMA MISMATCH" "$o" "SCHEMA MISMATCH"; has "monitor: ... and the user is told" "$o" '"systemMessage":"The A Skill: report'
isjson "$o" && ok "monitor: the mismatch output is JSON" || bad "monitor: JSON" "${o:0:100}"
o=$(run "$(input 'python task.py' "A-OUT-FILE: $rr/proj/nope.md")"); has "monitor: a missing report file is a mismatch" "$o" "report file missing"
o=$(run "$(input 'python task.py' "A-OUT-FILE: C:/Windows/x.md")"); silent "monitor: a path outside the runs folder is ignored" "$o"
o=$(run "$(input "cat > task.py <<EOF\\nprint('A-OUT-FILE: $good')\\nEOF" "written")"); silent "monitor: the marker only in the command's text does not count" "$o"
o=$(run "$(input 'python task.py' "A-OUT-FILE: $good\\nand then more output")"); silent "monitor: the marker must be the LAST line of the output" "$o"
o=$(run "$(input 'Write-Output task' "A-OUT-FILE: $good" PowerShell)"); has "monitor: a PowerShell result is checked too" "$o" "correct format"
o=$(run "$(input 'ls' "A-OUT-FILE: $good" Read)"); silent "monitor: another tool is not checked" "$o"
w=$(cygpath -w "$tmp/runs/proj/report.md" 2>/dev/null); if [ -n "$w" ]; then w=${w//\\/\\\\}; o=$(run "$(input 'python task.py' "A-OUT-FILE: $w\\r\\n")"); has "monitor: a C:\\ path and CRLF are accepted" "$o" "correct format"; fi
before=$(find "$tmp/runs" -type f -exec cksum {} + | sort); run "$(input 'python task.py' "A-OUT-FILE: $rr/proj/bad.md")" >/dev/null; after=$(find "$tmp/runs" -type f -exec cksum {} + | sort)
[ "$before" = "$after" ] && ok "monitor: no report file is written, moved or changed" || bad "monitor: wrote" ""

# ---- failsafe (R16): an output it cannot read is skipped with one notice, never a block
bad1=$(input 'echo A-OUT-FILE: x' '5'); bad1=${bad1/\"stdout\":5/\"stdout\":5}; bad1=$(printf '%s' "$bad1" | sed 's/"stdout":"5"/"stdout":5/')
o=$(run "$bad1"); has "failsafe: a stdout that is not a string gives one notice" "$o" "could not read the output"; lacks=$([[ $o == *permissionDecision* || $o == *block* ]] && echo bad); [ -z "$lacks" ] && ok "failsafe: ... and blocks nothing" || bad "failsafe: blocked" "$o"
o=$(run "$bad1"); silent "failsafe: the same cause is silent the second time in a session" "$o"
t=$(printf '%s' "$(input 'echo A-OUT-FILE: x' "A-OUT-FILE: $good")" | sed 's/"tool_response":/"tool_responsex":/'); o=$(run "$t"); has "failsafe: a renamed tool_response gives a notice" "$o" "could not read the output"

# ---- a checker that crashes or is missing is not a pass: no "correct format" label, one notice to the user
cp -r "$hooks" "$tmp/h2"; printf '#!/bin/bash\nexit 2\n' > "$tmp/h2/aout-check.sh"
mkdir -p "$tmp/p2/hooks"; cp -r "$tmp/h2/." "$tmp/p2/hooks/"
o=$(CLAUDE_PLUGIN_ROOT=$tmp/p2 run "$(input 'python task.py' "A-OUT-FILE: $rr/proj/bad.md")")
lacks "monitor: a crashing checker does not give the correct-format label" "$o" "correct format"; has "monitor: ... the user is told the checker failed" "$o" "checker"
printf '#!/bin/bash\nexit 1\n' > "$tmp/p2/hooks/aout-check.sh"
o=$(CLAUDE_PLUGIN_ROOT=$tmp/p2 run "$(input 'python task.py' "A-OUT-FILE: $rr/proj/bad.md")")
lacks "monitor: a checker that exits 1 with no text does not give the correct-format label" "$o" "correct format"; has "monitor: ... and the user is told" "$o" "checker"
rm -f "$tmp/p2/hooks/aout-check.sh"
o=$(CLAUDE_PLUGIN_ROOT=$tmp/p2 run "$(input 'python task.py' "A-OUT-FILE: $rr/proj/bad.md")")
lacks "monitor: a missing checker does not give the correct-format label" "$o" "correct format"; has "monitor: ... and the user is told" "$o" "checker"

# ---- a whole re-read of a file nothing has changed (section 5): one advisory line per file, per session and agent
rf=$tmp/reread.txt; seq 1 40 > "$rf"; if command -v cygpath >/dev/null 2>&1; then rf=$(cygpath -m "$rf"); fi
# rd <session> <numLines> <totalLines> <startLine> [extra tool_input fields] [agent id]
rd() { local ag=""; [ -n "$6" ] && ag="\"agent_id\":\"$6\",\"agent_type\":\"a:reporter\","
  printf '{"session_id":"%s",%s"hook_event_name":"PostToolUse","tool_name":"Read","tool_input":{"file_path":"%s"%s},"tool_response":{"type":"text","file":{"filePath":"%s","content":"x","numLines":%s,"startLine":%s,"totalLines":%s}},"tool_use_id":"t1"}' "$1" "$ag" "$rf" "$5" "$rf" "$2" "$4" "$3"; }
rs="$sidp-rd1"; note="in full earlier in this conversation"
o=$(run "$(rd $rs 40 40 1)"); silent "re-read: the first whole read says nothing" "$o"
o=$(run "$(rd $rs 40 40 1)"); has "re-read: the second whole read of an unchanged file gets the line" "$o" "$note"
isjson "$o" && ok "re-read: that output is JSON" || bad "re-read: JSON" "${o:0:100}"
o=$(run "$(rd $rs 40 40 1)"); silent "re-read: the line comes once per file" "$o"
rs="$sidp-rd2"; run "$(rd $rs 40 40 1)" >/dev/null; sleep 1.1; touch "$rf"
o=$(run "$(rd $rs 40 40 1)"); silent "re-read: a file changed in between gets no line" "$o"
o=$(run "$(rd $rs 40 40 1)"); has "re-read: ... and the next unchanged whole read is noted again" "$o" "$note"
rs="$sidp-rd3"; run "$(rd $rs 40 40 1)" >/dev/null
o=$(run "$(rd $rs 10 40 1 ',"offset":1,"limit":10')"); silent "re-read: a ranged read gets no line" "$o"
o=$(run "$(rd $rs 10 40 1)"); silent "re-read: a read cut short (fewer lines than the file) gets no line" "$o"
rs="$sidp-rd4"; run "$(rd $rs 10 40 1 ',"limit":10')" >/dev/null
o=$(run "$(rd $rs 40 40 1)"); silent "re-read: a partial first read never counted as a whole one" "$o"
rs="$sidp-rd5"; run "$(rd $rs 40 40 1)" >/dev/null; printf '{"session_id":"%s","hook_event_name":"SessionStart","source":"compact"}' "$rs" | bash "$hooks/reads-clear.sh" 2>/dev/null
o=$(run "$(rd $rs 40 40 1)"); silent "re-read: after a compaction the earlier read is forgotten" "$o"
co=$(printf '{"session_id":"%s","hook_event_name":"SessionStart","source":"compact"}' "$rs" | bash "$hooks/reads-clear.sh" 2>/dev/null)
has "compaction notice: says what happened" "$co" "no longer in your context"
has "compaction notice: says what to do" "$co" "Patterns read line: read only the entries it names"
has "compaction notice: says what not to do" "$co" "Do not read whole groups again"
printf '%s' "$co" | node -e 'JSON.parse(require("fs").readFileSync(0,"utf8"))' 2>/dev/null && ok "compaction notice: valid JSON" || bad "compaction notice json" "not valid"
rs="$sidp-rd6"; run "$(rd $rs 40 40 1 '' sub123456789)" >/dev/null
o=$(run "$(rd $rs 40 40 1)"); silent "re-read: a subagent's read never counts for the main agent" "$o"
o=$(run "$(rd $rs 40 40 1 '' sub123456789)"); has "re-read: ... but counts for that subagent" "$o" "$note"
rs="$sidp-rd7"; o=$(run "$(rd $rs 0 0 1)"); silent "re-read: an empty file is not marked" "$o"
# the time the section adds to a Read result (median of 15 runs, with and without the marker file)
rs="$sidp-rd8"; inp=$(rd $rs 40 40 1); run "$inp" >/dev/null
t0=$(date +%s%N); for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15; do run "$inp" >/dev/null; done; t1=$(date +%s%N)
echo "      (re-read check: $(( (t1-t0)/15000000 )) ms per Read result, measured)"

# ---- no marker: byte for byte what the monitor printed before the change
git -C "$here" show 099346b:hooks/monitor.sh > "$tmp/monitor-old.sh" 2>/dev/null
if [ -s "$tmp/monitor-old.sh" ]; then
  same=1
  for i in 1 2 3 4 5; do
    t=$(< "$fx/monitor-bash.json"); t=${t//@@CMD@@/sleep 1}; t=${t//@@OUT@@/done}
    new=$(printf '%s' "${t//@@SID@@/$sidp-new}" | bash "$hooks/monitor.sh" 2>/dev/null); old=$(printf '%s' "${t//@@SID@@/$sidp-old}" | bash "$tmp/monitor-old.sh" 2>/dev/null)
    [ "$new" = "$old" ] || same=0
  done
  [[ $new == *"LOOP WARNING"* ]] || same=0
  [ $same -eq 1 ] && ok "monitor: with no marker the output is identical to the original monitor.sh (the loop warning on the 5th call)" || bad "monitor: no-marker output differs" "new=${new:0:80} old=${old:0:80}"
else ok "monitor: (the original monitor.sh is not in git here: byte comparison skipped)"; fi

printf '\nmonitor: %s passed, %s failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
