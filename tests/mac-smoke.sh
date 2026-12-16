#!/bin/bash
# mac-smoke: runs the hooks that were made portable (feature 18) once each on a tiny input, in a temporary home, and says OK or what
# went wrong. Written for bash 3.2 (a Mac's /bin/bash): no bash 4 syntax, no cygpath, no GNU-only option, so a Mac can run it.
# Run:  bash tests/mac-smoke.sh        Exit 0 when every line is OK, 1 otherwise. It changes nothing outside its own temporary folder.
# What it proves: the hooks start and finish without a shell error (bad substitution, command not found, invalid option) and give
# the answer they should on one small case. It does not replace the fixtures of tests/*-fixtures.sh, which need bash 5.
here=$(cd "${0%/*}/.." && pwd); H=$here/hooks
tmp=$(mktemp -d "${TMPDIR:-/tmp}/a-skill-smoke.XXXXXX") || { echo "FAIL  no temporary folder"; exit 1; }
trap 'rm -rf "$tmp"' EXIT
fail=0
ok() { echo "OK    $1"; }
bad() { echo "FAIL  $1: $2"; fail=1; }
ERRRE='bad substitution|command not found|invalid option|syntax error|unbound variable|not a valid identifier|illegal option|bad array subscript|unexpected token|No such file'

# a temporary home, so nothing of the real one is read or written
export HOME=$tmp/home USERPROFILE=$tmp/home CLAUDE_CONFIG_DIR=$tmp/cfg CLAUDE_PLUGIN_ROOT=$here CLAUDE_PROJECT_DIR=$tmp/proj
export BD_STATE_DIR=$tmp/bd BD_LOG= A_SKILL_LEARNING=
unset A_SKILL_SCAN_ROOT
mkdir -p "$HOME" "$CLAUDE_CONFIG_DIR" "$tmp/proj/.a" "$tmp/proj/src" "$BD_STATE_DIR"
printf 'name: smoke\ndocs: _docs\ncode_scope: src\ncheck: true\n' > "$tmp/proj/.a/project.md"
cd "$tmp/proj" || exit 1

# run <label> <expected stdout text or empty> <hook> [input]: the hook reads the input on stdin; its stderr must hold no shell error
OUT=""
run() {
  local label=$1 want=$2 hook=$3 input=${4:-}
  OUT=$(printf '%s' "$input" | bash "$H/$hook" 2> "$tmp/err"); local rc=$?
  if [ "$rc" -ne 0 ]; then bad "$label" "exit $rc: $(head -c 200 "$tmp/err")"; return 1; fi
  if grep -E -q "$ERRRE" "$tmp/err"; then bad "$label" "$(grep -E -m1 "$ERRRE" "$tmp/err")"; return 1; fi
  if [ -n "$want" ] && [[ $OUT != *"$want"* ]]; then bad "$label" "output has no '$want': $(printf '%s' "$OUT" | head -c 200)"; return 1; fi
  ok "$label"
}

# 1. the helper: the fast branch and the fallback give the same answers (a forced run of the whole script keeps its A_SKILL_PORTABLE_FORCE for the hooks below)
force0=${A_SKILL_PORTABLE_FORCE:-}
h() { bash -c ". '$H/portable.sh'; $1"; }
for mode in normal forced; do
  if [ "$mode" = forced ]; then export A_SKILL_PORTABLE_FORCE=1; else unset A_SKILL_PORTABLE_FORCE; fi
  r=$(h 'lc "Hello World_9-X"; printf "%s" "$REPLY"')
  [ "$r" = "hello world_9-x" ] && ok "lc ($mode)" || bad "lc ($mode)" "got '$r'"
  r=$(h 'lc ""; printf "[%s]" "$REPLY"')
  [ "$r" = "[]" ] && ok "lc of nothing ($mode)" || bad "lc of nothing ($mode)" "got '$r'"
  r=$(h 'a_now %s; printf "%s" "$REPLY"'); d=$(date +%s)
  [[ $r =~ ^[0-9]+$ ]] && [ $((d - r)) -le 3 ] && [ $((r - d)) -le 3 ] && ok "a_now %s ($mode)" || bad "a_now %s ($mode)" "got '$r', date says $d"
  r=$(h 'a_now "%Y-%m-%d %H:%M"; printf "%s" "$REPLY"')
  [[ $r =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}\ [0-9]{2}:[0-9]{2}$ ]] && ok "a_now date and time ($mode)" || bad "a_now date and time ($mode)" "got '$r'"
  h 'a_timeout 1 sleep 5'; rc=$?
  [ "$rc" -eq 124 ] && ok "a_timeout cuts off at the time, exit 124 ($mode)" || bad "a_timeout cut-off ($mode)" "exit $rc"
  h 'a_timeout 5 bash -c "exit 7"'; rc=$?
  [ "$rc" -eq 7 ] && ok "a_timeout passes the exit code ($mode)" || bad "a_timeout exit code ($mode)" "exit $rc"
  r=$(printf 'hi' | h 'a_timeout 5 cat')
  [ "$r" = "hi" ] && ok "a_timeout passes standard input ($mode)" || bad "a_timeout standard input ($mode)" "got '$r'"
done
if [ -n "$force0" ]; then export A_SKILL_PORTABLE_FORCE=$force0; else unset A_SKILL_PORTABLE_FORCE; fi

# 2. path_norm (learn-lib.sh): the case lc and the array index changed there
r=$(bash -c ". '$H/learn-lib.sh'; path_norm 'C:\\A\\..\\b/./c'; printf '%s' \"\$REPLY\"" 2> "$tmp/err")
[ "$r" = "c:/b/c" ] && ok "path_norm resolves .. and lowercases the drive letter" || bad "path_norm" "got '$r' $(head -c 150 "$tmp/err")"
r=$(bash -c ". '$H/learn-lib.sh'; path_norm '../../x'; printf '%s' \"\$REPLY\"" 2> "$tmp/err")
[ "$r" = "../../x" ] && ok "path_norm keeps leading .." || bad "path_norm leading .." "got '$r'"

# 3. the hooks, one small case each
run "/a:resume answers" '"decision":"block"' resume.sh '{"prompt":"/a:resume"}'
run "/a:resume with a phase and words runs" '' resume.sh '{"prompt":"/a:resume plan nothing"}'
run "/a:status answers" '"decision":"block"' status.sh '{"prompt":"/a:status"}'
run "a plain message passes resume.sh with no output" '' resume.sh '{"prompt":"hello there"}'
[ -z "$OUT" ] || bad "a plain message passes resume.sh with no output" "output: $OUT"
run "breakdown.sh runs (skip phrase)" '' breakdown.sh '{"prompt":"skip breakdown please do the thing","session_id":"smoke"}'
run "start.sh runs at a session start" '' start.sh '{}'
run "phrase.sh runs" '' phrase.sh '{"prompt":"that is wrong, you did not do what I asked","session_id":"smoke"}'
run "instincts.sh runs" '' instincts.sh '{"tool_name":"Read","tool_input":{"file_path":"a"},"session_id":"smoke"}'
run "observe.sh runs" '' observe.sh '{"tool_name":"Read","tool_input":{"file_path":"a"},"tool_response":"x","tool_use_id":"t1"}'
run "scope.sh asks outside code_scope" '"permissionDecision":"ask"' scope.sh "{\"session_id\":\"s\",\"cwd\":\"$tmp/proj\",\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$tmp/proj/other/x.txt\"}}"
run "scope.sh is silent inside code_scope" '' scope.sh "{\"session_id\":\"s\",\"cwd\":\"$tmp/proj\",\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$tmp/proj/src/x.txt\"}}"
[ -z "$OUT" ] || bad "scope.sh is silent inside code_scope" "output: $OUT"

# 4. the A-OUT checker and its self-test (aout-check.sh and aout-lib.sh)
bash "$H/aout-selftest.sh" > "$tmp/self.out" 2> "$tmp/err"; rc=$?
if [ "$rc" -ne 0 ] || grep -E -q "$ERRRE" "$tmp/err"; then bad "aout-selftest.sh" "exit $rc: $(tail -n 3 "$tmp/self.out" | head -c 300) $(head -c 150 "$tmp/err")"; else ok "aout-selftest.sh (the checker on the schema's examples)"; fi

# 5. contents.sh: a block is written, and the file keeps its mode (an executable file, and a read-only one)
i=0; : > "$tmp/proj/src/big.py"
while [ "$i" -lt 130 ]; do printf 'def f%s():\n    return %s\n' "$i" "$i" >> "$tmp/proj/src/big.py"; i=$((i+1)); done
cp "$tmp/proj/src/big.py" "$tmp/proj/src/ro.py"
chmod 755 "$tmp/proj/src/big.py"; chmod 444 "$tmp/proj/src/ro.py"
before_x=$(ls -l "$tmp/proj/src/big.py" | cut -c1-10); before_r=$(ls -l "$tmp/proj/src/ro.py" | cut -c1-10)
o=$(bash "$H/contents.sh" write "$tmp/proj/src/big.py" 2> "$tmp/err"); rc=$?
if [ "$rc" -ne 0 ] || grep -E -q "$ERRRE" "$tmp/err"; then bad "contents.sh writes a block" "exit $rc: $o $(head -c 150 "$tmp/err")"
elif ! grep -q "A-SKILL-CONTENTS" "$tmp/proj/src/big.py"; then bad "contents.sh writes a block" "no block in the file: $o"
else ok "contents.sh writes a block"; fi
after_x=$(ls -l "$tmp/proj/src/big.py" | cut -c1-10)
[ "$before_x" = "$after_x" ] && ok "the executable file keeps its mode ($after_x)" || bad "the executable file keeps its mode" "was $before_x, now $after_x (this case means something only where the system keeps mode bits, such as a Mac)"
o=$(bash "$H/contents.sh" write "$tmp/proj/src/ro.py" 2> "$tmp/err"); rc=$?
after_r=$(ls -l "$tmp/proj/src/ro.py" | cut -c1-10)
if grep -q "A-SKILL-CONTENTS" "$tmp/proj/src/ro.py" 2>/dev/null; then ok "a read-only file still gets its block"; else bad "a read-only file still gets its block" "exit $rc: $o"; fi
[ "$before_r" = "$after_r" ] && ok "the read-only file keeps its mode ($after_r)" || bad "the read-only file keeps its mode" "was $before_r, now $after_r"
bash "$H/contents.sh" all "$tmp/proj" > "$tmp/all.out" 2> "$tmp/err"; rc=$?
if [ "$rc" -ne 0 ] || grep -E -q "$ERRRE" "$tmp/err"; then bad "contents.sh all (the summary)" "exit $rc: $(head -c 200 "$tmp/all.out") $(head -c 150 "$tmp/err")"; else ok "contents.sh all: $(head -c 100 "$tmp/all.out")"; fi

# 6. the status line entry and its chained timeout
printf '%s' "$here" > "$CLAUDE_CONFIG_DIR/a-skill-root-unused"
mkdir -p "$CLAUDE_CONFIG_DIR/a-skill"; printf '%s' "$here" > "$CLAUDE_CONFIG_DIR/a-skill/plugin-root"
o=$(printf '{"session_id":"smoke","model":{"display_name":"M"},"context_window":{"used_percentage":5,"context_window_size":1000},"cost":{"total_cost_usd":0.5}}' | bash "$H/statusline-shim.sh" 2> "$tmp/err"); rc=$?
if [ "$rc" -ne 0 ] || grep -E -q "$ERRRE" "$tmp/err"; then bad "statusline-shim.sh" "exit $rc: $o $(head -c 150 "$tmp/err")"; else ok "statusline-shim.sh prints a status line: $(printf '%s' "$o" | head -c 80)"; fi
printf 'sleep 5' > "$CLAUDE_CONFIG_DIR/a-skill/statusline-chain"
o=$(printf '{}' | bash "$H/statusline-shim.sh" 2> "$tmp/err")
[[ $o == *"timed out"* ]] && ok "a chained status line that hangs is cut off" || bad "a chained status line that hangs is cut off" "output: $(printf '%s' "$o" | head -c 200)"

[ "$fail" -eq 0 ] && echo "mac-smoke: all OK" || echo "mac-smoke: FAILED (send this output to the person who maintains the plugin)"
exit "$fail"
