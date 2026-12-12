#!/bin/bash
# Checks skills/context/bg.py, the background job runner. Run: bash tests/bg-fixtures.sh
# Needs Python 3 (python3, python or py -3). Every job runs in a temporary jobs folder (A_JOBS) and is stopped at the end.
here=$(cd "${0%/*}/.." && pwd); bgpy=${BG:-$here/skills/context/bg.py}
tmp=$(mktemp -d); export A_JOBS=$tmp/jobs
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1  <- $2"; }
py=""; for c in python3 python; do command -v $c >/dev/null 2>&1 && { py=$c; break; }; done
[ -z "$py" ] && command -v py >/dev/null 2>&1 && py="py -3"
if [ -z "$py" ]; then echo "bg fixtures: no Python 3 here; nothing checked"; exit 0; fi
PYX=$($py -I -c 'import sys; print(sys.executable)')
tmpw=$tmp; command -v cygpath >/dev/null 2>&1 && tmpw=$(cygpath -m "$tmp")   # a path inside Python code is not translated for us
bg() { $py -I "$bgpy" "$@"; }
trap 'for j in "$A_JOBS"/*/; do [ -d "$j" ] && bg stop "$(basename "$j")" >/dev/null 2>&1; done; sleep 1; rm -rf "$tmp"' EXIT
has() { [[ $2 == *"$3"* ]] && ok "$1" || bad "$1" "no '$3' in ${2:0:160}"; }
lacks() { [[ $2 != *"$3"* ]] && ok "$1" || bad "$1" "found '$3' in ${2:0:160}"; }
finish() { bg wait "$1" --timeout 60; }

# ---- quoting, pipes, zero counts
bg run q -- "$PYX" -c "import sys; print('arg=' + sys.argv[1])" "two words" >/dev/null; o=$(finish q); has "an argument with spaces arrives intact" "$o" "arg=two words"
bg run pipe -- "echo abc | tr a-z A-Z" >/dev/null; o=$(finish pipe); has "one argument is a shell line: its pipe works" "$o" "ABC"
bg run sh -- 'echo "sum=$((1+2)) host=$(echo ok)"' >/dev/null; o=$(finish sh); has "bash syntax works as in the agent's Bash tool" "$o" "sum=3 host=ok"
bg run z -- "$PYX" -c "print('ran 12 tests, 0 errors, 0 failures'); print('errors: 0'); print('failed=0')" >/dev/null; o=$(finish z); has "a clean summary is ok" "$o" "ok exit=0"; lacks "zero counts are not error lines" "$o" "error lines"
bg run e -- "$PYX" -c "import sys; print('step one'); print('FAIL: the build is broken'); sys.exit(2)" >/dev/null; o=$(finish e); has "a failing command is failed with its exit code" "$o" "failed exit=2"; has "... and its error line" "$o" "FAIL: the build is broken"

# ---- the running, the lost and the stopped
bg run slow -- "$PYX" -c "import time; time.sleep(8)" >/dev/null; o=$(bg wait slow --timeout 1); has "wait with a short timeout says still running" "$o" "still running"
o=$(bg run slow -- "$PYX" -c "print(1)"); rc=$?; [ $rc -ne 0 ] && has "a second run of a live job is refused" "$o" "still running" || bad "a second run of a live job is refused" "rc=$rc $o"
o=$(bg stop slow); has "stop ends a live job" "$o" "stopped"; o=$(bg check slow); has "... and it shows as failed" "$o" "failed"
mkdir -p "$A_JOBS/ghost"; $py -I -c "import json,time; json.dump({'state':'running','cmd':'x','started':time.time()-500,'hb':time.time()-400,'exit':None,'pid':999999}, open('$tmpw/jobs/ghost/status.json','w'))"
o=$(bg check ghost); has "a stale running job shows as lost" "$o" "lost"
o=$(bg stop ghost); rc=$?; [ $rc -ne 0 ] && has "stop refuses a job whose heartbeat is stale (never by a stored pid)" "$o" "nothing stopped" || bad "stop refuses a stale job" "rc=$rc $o"
bg run tree -- "$PYX" -c "import os,time; open(r'$tmpw/child.pid','w').write(str(os.getpid())); time.sleep(60)" >/dev/null
for i in 1 2 3 4 5 6 7 8 9 10; do [ -s "$tmp/child.pid" ] && break; sleep 0.5; done; cpid=$(cat "$tmp/child.pid" 2>/dev/null)
bg stop tree >/dev/null; sleep 1
alive() { if command -v tasklist >/dev/null 2>&1; then tasklist //FI "PID eq $1" //NH 2>/dev/null | grep -q " $1 "; else kill -0 "$1" 2>/dev/null; fi; }
[ -n "$cpid" ] && ! alive "$cpid" && ok "stop ends the job's child too" || bad "stop ends the job's child" "pid=$cpid still alive"

# ---- size, names, files
bg run big -- "$PYX" -c "
for i in range(200000): print('line', i)" >/dev/null; $py -I -c "import time; time.sleep(4)"
s=$(date +%s); o=$(bg digest big); e=$(date +%s); has "a 200,000-line log gives a digest" "$o" "of 200000 lines"; (( e - s <= 2 )) && ok "... in under 2 seconds" || bad "digest time" "$((e-s)) s"
[ "$(cat "$A_JOBS/.gitignore" 2>/dev/null)" = "*" ] && ok "the jobs folder has its own .gitignore" || bad ".gitignore" "missing"
o=$(bg run "bad name" -- echo hi); rc=$?; [ $rc -ne 0 ] && has "a bad job name is refused" "$o" "bad job name" || bad "bad name refused" "rc=$rc"
o=$(bg run "../x" -- echo hi); rc=$?; [ $rc -ne 0 ] && ok "a path as a job name is refused" || bad "path name refused" "rc=$rc"
o=$(bg check nope); has "an unknown job" "$o" "no such job"
o=$(bg list); has "list shows every job on one line each" "$o" "q: ok exit=0"

# ---- the A-OUT label of a task's report (feature 16)
mkdir -p "$tmp/runs"; export AOUT_RUNS=$tmpw/runs   # the runs folder for these cases: reports under it are read, reports elsewhere are not
rep=$tmp/runs/report.md
awk '$0=="<!-- example: report -->"{f=1;next} f&&/^```$/{c++; if(c==2){exit} next} f&&c==1{print}' "$here/templates/agent-output.md" > "$rep"
repw=$rep; command -v cygpath >/dev/null 2>&1 && repw=$(cygpath -m "$rep")
bg run t1 -- "$PYX" -c "print('done'); print('A-OUT-FILE: $repw')" >/dev/null; o=$(finish t1); has "a task's good report is labelled correct" "$o" "correct format"
printf 'A-OUT v1\nKind: essay\n' > "$tmp/runs/bad.md"; badw=$tmp/runs/bad.md; command -v cygpath >/dev/null 2>&1 && badw=$(cygpath -m "$tmp/runs/bad.md")
bg run t2 -- "$PYX" -c "print('A-OUT-FILE: $badw')" >/dev/null; o=$(finish t2); has "a task's bad report is labelled SCHEMA MISMATCH" "$o" "SCHEMA MISMATCH"; has "... and the digest is still printed (the job result is never lost)" "$o" "t2: ok exit=0"
o=$(AOUT_CHECK=/nonexistent/aout-check.sh bg digest t1); has "a missing checker is said, not hidden" "$o" "checker not installed"
printf '#!/bin/bash\nexit 7\n' > "$tmp/broken-check.sh"; o=$(AOUT_CHECK="$tmp/broken-check.sh" bg digest t1); has "a checker that fails is said, and the digest is still printed" "$o" "checker failed"; has "... with the job line" "$o" "t1: ok exit=0"

mkdir -p "$tmp/outside-dir"; printf 'A-OUT v1\nsecret line one\n' > "$tmp/outside-dir/o.md"; outw=$tmp/outside-dir/o.md; command -v cygpath >/dev/null 2>&1 && outw=$(cygpath -m "$outw")
bg run t3 -- "$PYX" -c "print('A-OUT-FILE: $outw')" >/dev/null; o=$(finish t3)
lacks "a report outside the runs folder is not read (its text never reaches the digest)" "$o" "secret line one"; has "... and the digest says it is outside the runs folder" "$o" "outside the runs folder"
# a job started from Git Bash prints a POSIX-form path (/c/Users/x or /tmp/x); it is the same file and is checked
if command -v cygpath >/dev/null 2>&1; then
  repu=$(cygpath -u "$tmp/runs/report.md"); bg run t4 -- "$PYX" -c "print('A-OUT-FILE: $repu')" >/dev/null; o=$(finish t4)
  has "a POSIX-form path to a report inside the runs folder is checked, not refused" "$o" "correct format"
fi
printf '\nbg: %s passed, %s failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
