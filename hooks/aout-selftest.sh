#!/bin/bash
# The A-OUT self-test (feature 16, R16). Run it after a Claude Code update:  bash hooks/aout-selftest.sh
# It replays the REAL hook inputs saved by the live test (tests/fixtures/aout/, Claude Code 2.1.345) through every A-OUT hook
# and prints one line per hook: ok, or FAILED with the reason; exit 1 when any hook fails. It also prints the Claude Code
# version it can read next to the version the hooks were verified on. It uses a temporary runs folder and writes nothing else.
here=${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks; here=${here//\\//}
root=${here%/hooks}
. "$here/aout-lib.sh"
fx=${AOUT_FIXTURES:-$root/tests/fixtures/aout}
if [ ! -f "$fx/start-general.json" ]; then echo "aout-selftest: the saved inputs are not installed ($fx); nothing was checked"; exit 1; fi
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
rr=$tmp/runs; if command -v cygpath >/dev/null 2>&1; then rr=$(cygpath -m "$tmp")/runs; fi
mkdir -p "$tmp/runs/proj" "$tmp/st"
export AOUT_RUNS=$rr AOUT_STATE=$tmp/st AOUT_TMP=$tmp CLAUDE_PLUGIN_ROOT=$root
unset A_SKILL_LEARNING
# a good report: the example in the schema file
awk '$0=="<!-- example: report -->"{f=1;next} f&&/^```$/{c++; if(c==2){exit} next} f&&c==1{print}' "$root/templates/agent-output.md" > "$tmp/runs/proj/report.md"
# a bad one
printf 'A-OUT v1\nKind: essay\n' > "$tmp/runs/proj/bad.md"
input() { local t; t=$(< "$fx/$1"); printf '%s' "${t//@@RUNS@@/$rr}"; }
run() { local h=$1; shift; printf '%s' "$1" | bash "$here/$h.sh" 2>&1; }
bad=0; failed=""
fail() { failed+="$1; "; }

# aout-start
o=$(run aout-start "$(input start-general.json)")
[[ $o == *additionalContext*"Output contract:"* && $o != *"Kind: review"* ]] || fail "writer pointer missing"
o=$(run aout-start "$(input start-explore.json)"); [[ $o == *"cannot write files"* ]] || fail "no-Write wording missing"
t=$(input start-general.json); o=$(run aout-start "${t/\"agent_type\":\"general-purpose\"/\"agent_type\":\"\"}"); [ -z "$o" ] || fail "an empty agent_type was not skipped"
[ -z "$failed" ] && echo "aout-start: ok" || { echo "aout-start: FAILED: $failed"; bad=1; failed=""; }

# aout-handback
o=$(run aout-handback "$(input handback-file.json)")
[[ $o == *'"permissionDecision":"allow"'*"correct format"* ]] || fail "a good report was not labelled correct"
t=$(input handback-file.json); o=$(run aout-handback "${t//report.md/bad.md}")
[[ $o == *'"permissionDecision":"deny"'*"A-OUT contract:"* ]] || fail "a bad report was not sent back once"
o=$(run aout-handback "${t//report.md/bad.md}"); [[ $o == *'"permissionDecision":"allow"'*"SCHEMA MISMATCH"* ]] || fail "the second hand-back was not passed on with a mismatch label"
o=$(run aout-handback "$(input handback-direct.json)"); [ -z "$o" ] || fail "a direct answer was touched"
[ -z "$failed" ] && echo "aout-handback: ok" || { echo "aout-handback: FAILED: $failed"; bad=1; failed=""; }

# aout-stop
o=$(run aout-stop "$(input stop-plain.json)"); [ -z "$o" ] || fail "a good report was blocked"
t=$(input stop-plain.json); o=$(run aout-stop "${t//report.md/bad.md}"); [[ $o == *'"decision":"block"'*"A-OUT contract:"* ]] || fail "a bad report was not blocked once"
o=$(run aout-stop "${t//\"stop_hook_active\":false/\"stop_hook_active\":true}"); [ -z "$o" ] || fail "the second stop was blocked"
o=$(run aout-stop "$(input stop-handback.json)"); [ -z "$o" ] || fail "a hand-back stop (no message) was touched"
o=$(run aout-stop "$(input stop-internal.json)"); [ -z "$o" ] || fail "an internal agent was touched"
[ -z "$failed" ] && echo "aout-stop: ok" || { echo "aout-stop: FAILED: $failed"; bad=1; failed=""; }

# aout-label
o=$(run aout-label "$(input label-plain.json)"); [[ $o == *additionalContext*"correct format"* ]] || fail "a good report was not labelled"
t=$(input label-plain.json); o=$(run aout-label "${t//report.md/bad.md}"); [[ $o == *"SCHEMA MISMATCH"*systemMessage* ]] || fail "a bad report got no mismatch label and no user line"
o=$(run aout-label "$(input label-handback.json)"); [ -z "$o" ] || fail "a hand-back result was labelled twice"
o=$(run aout-label "$(input label-async.json)"); [ -z "$o" ] || fail "a background launch was labelled"
[ -z "$failed" ] && echo "aout-label: ok" || { echo "aout-label: FAILED: $failed"; bad=1; failed=""; }

# the checker
bash "$here/aout-check.sh" --file "$tmp/runs/proj/report.md" >/dev/null || fail "the schema's own example does not pass"
o=$(printf 'A-OUT-FILE: x.md\n' | bash "$here/aout-check.sh" --reply); [ "$o" = "file x.md" ] || fail "reply classification"
[ -z "$failed" ] && echo "aout-check: ok" || { echo "aout-check: FAILED: $failed"; bad=1; failed=""; }

# the version
v=""
c=${CLAUDE_CODE_EXECPATH:-}; [ -n "$c" ] && [ -x "$c" ] && v=$("$c" --version 2>/dev/null)
[ -z "$v" ] && command -v claude >/dev/null 2>&1 && v=$(claude --version 2>/dev/null)
echo "Claude Code: ${v:-unknown} (the hooks were verified on $AOUT_VERIFIED)"
exit $bad
