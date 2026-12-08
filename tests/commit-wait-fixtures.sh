#!/bin/bash
# Checks skills/commit-wait/scripts/wait-review.sh (waits for a review by given logins on a given commit).
# Run: bash tests/commit-wait-fixtures.sh
# A stub gh on PATH prints review lines as the script's --jq would ("id<TAB>login<TAB>commit<TAB>state"). Without
# --paginate it prints only the first 30 lines, as GitHub's first page would. The cases run in a subshell whose trap
# removes the temporary folder; the parent then checks that the folder is gone and no wait is left running.
here=$(cd "${0%/*}/.." && pwd); script="$here/skills/commit-wait/scripts/wait-review.sh"
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1  <- $2"; }
tmp=$(mktemp -d "${TMPDIR:-/tmp}/commit-wait-fx.XXXXXX")

# The cases run in a subshell: they print ok/FAIL lines, which the parent counts.
out=$(
  trap 'rm -rf "$tmp"' EXIT
  mkdir -p "$tmp/bin"
  cat > "$tmp/bin/gh" <<'STUB'
#!/bin/bash
# stub gh: case in $STUB_CASE, call counter in $STUB_DIR/n
n=$(( $(cat "$STUB_DIR/n" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$STUB_DIR/n"
page=30; case " $* " in *" --paginate "*) page=100000;; esac
line() { printf '%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4"; }
case "$STUB_CASE" in
  found) line 11 someone abc COMMENTED; line 12 copilot-pull-request-reviewer[bot] abc COMMENTED;;
  later) line 21 copilot-pull-request-reviewer[bot] old COMMENTED
         [ "$n" -ge 3 ] && line 22 copilot-pull-request-reviewer[bot] abc COMMENTED;;
  other) line 31 a-human abc APPROVED;;
  page2) { for i in $(seq 1 30); do line "$((100+i))" a-human abc COMMENTED; done
           line 200 Copilot abc COMMENTED; } | head -n "$page";;
  none) :;;
  fails) echo "HTTP 502: Bad Gateway" >&2; exit 1;;
esac
STUB
  chmod +x "$tmp/bin/gh"
  export PATH="$tmp/bin:$PATH" STUB_DIR="$tmp"
  logins='copilot-pull-request-reviewer[bot], Copilot'
  # expect <case> <timeout s> <exit code> <output pattern>
  expect() {
    rm -f "$tmp/n"; local o rc
    o=$(STUB_CASE=$1 bash "$script" ghe.example owner/repo 7 abc "$logins" 0 "$2" 2>&1); rc=$?
    [ "$rc" = "$3" ] && [[ $o == $4 ]] && ok "$1: exit $rc, $o" || bad "$1" "exit $rc, output: $o"
  }
  expect found 5 0 'review 12 COMMENTED'
  expect later 5 0 'review 22 COMMENTED'
  expect other 1 2 'timeout after 1s'
  expect page2 5 0 'review 200 COMMENTED'
  expect none 1 2 'timeout after 1s'
  expect fails 0 3 'gh failed: HTTP 502: Bad Gateway'   # the one-call pre-check: a failure is not "timeout"
  expect fails 5 3 'gh failed: HTTP 502: Bad Gateway'
  o=$(bash "$script" 2>&1); rc=$?
  [ "$rc" = 4 ] && [[ $o == usage:* ]] && ok "no arguments: exit 4, usage" || bad "no arguments" "exit $rc, output: $o"
  [ "$(cat "$tmp/n" 2>/dev/null)" = 3 ] && ok "fails: three tries before giving up" || bad "fails: three tries" "calls: $(cat "$tmp/n" 2>/dev/null)"
)
printf '%s\n' "$out"
pass=$(printf '%s\n' "$out" | grep -c '^ok '); fail=$(printf '%s\n' "$out" | grep -c '^FAIL ')
[ -d "$tmp" ] && bad "cleanup" "temporary folder left: $tmp" || ok "cleanup: temporary folder removed"
left=$(ps -ef 2>/dev/null | grep '[w]ait-review.sh' | grep -c 'owner/repo')
[ "$left" = 0 ] && ok "cleanup: no wait left running" || bad "cleanup" "$left wait-review.sh still running"
echo "commit-wait fixtures: $pass passed, $fail failed"
[ "$fail" = 0 ]
