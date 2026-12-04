#!/bin/bash
# Checks hooks/start.sh (the session start that offers the prepared work). Run: bash tests/start-fixtures.sh
# It runs in a temporary project and a temporary Claude config folder: the real ~/.claude is never touched.
here=$(cd "${0%/*}/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1  <- $2"; }
proj="$tmp/proj"; mkdir -p "$proj/.a" "$proj/_docs/activity/2026-12/2026-12-03" "$tmp/cfg"
printf 'name: fixture\ndocs: _docs\n' > "$proj/.a/project.md"
w="$proj/_docs/activity/2026-12/2026-12-03/01-fixture.md"
cat > "$w" <<'EOF'
---
Feature: 1 · Fixture work
Phase: Implement
Pointer: 1.1 › 2/5 — a step — in progress
Next: 1.1 step 3
Updated: 2026-12-03 10:00
Waiting for next session: yes, 2026-12-03 10:05
---

Contents: Current state

## Current state

- Updated: 2026-12-03 10:00
- Working tree: clean
- [live 12:55] two servers running: pid 4012 and pid 5133
  (second line of the same value: still running, pid 7777)
- Read to continue: Plan head
EOF
out=$(printf '{}' | CLAUDE_PROJECT_DIR="$proj" CLAUDE_CONFIG_DIR="$tmp/cfg" CLAUDE_PLUGIN_ROOT="$here" bash "$here/hooks/start.sh")
# 1 the prepared work's resume text says when its record was last updated
[[ $out == *"last updated 2026-12-03 10:00"* ]] && ok "resume text shows when the record was last updated" || bad "stamp" "$(printf '%s' "$out" | cut -c1-200)"
# 2 and says that facts about what is running are history, to be read again with a command
[[ $out == *"is history"* && $out == *"read it again with a command"* ]] && ok "resume text says running-system facts are history" || bad "history sentence" ""
# 3 a line tagged [live ...] is left out of what the new session is shown; the rest of Current state stays
[[ $out != *"pid 4012"* && $out != *"pid 7777"* && $out == *"Working tree: clean"* && $out == *"Read to continue"* ]] && ok "tagged live line and its indented continuation left out, the rest kept" || bad "tag strip" "$(printf '%s' "$out" | grep -o 'pid 4012' | head -1)"
# 4 output is valid JSON
printf '%s' "$out" | node -e 'JSON.parse(require("fs").readFileSync(0,"utf8"))' 2>/dev/null && ok "valid JSON" || bad "json" "not valid"
# 5 the next step named for each phase after the build review (Review_ok, pending_realign, an old file's Realign)
for ph in Review_ok pending_realign Realign; do
  sed "s/^Phase: Implement/Phase: $ph/" "$w" > "$w.tmp" && mv "$w.tmp" "$w"
  o=$(printf '{}' | CLAUDE_PROJECT_DIR="$proj" CLAUDE_CONFIG_DIR="$tmp/cfg" CLAUDE_PLUGIN_ROOT="$here" bash "$here/hooks/start.sh")
  case $ph in
    pending_realign) [[ $o == *"yes to fix the gaps"* && $o == *"/a:build"* && $o != *"/a:verify or /a:close"* ]] && ok "Phase $ph names the user's yes, then /a:build" || bad "Phase $ph" "$(printf '%s' "$o" | cut -c1-160)";;
    *) [[ $o == *"/a:verify or /a:close"* && $o != *"yes to fix the gaps"* ]] && ok "Phase $ph names /a:verify or /a:close" || bad "Phase $ph" "$(printf '%s' "$o" | cut -c1-160)";;
  esac
  sed "s/^Phase: $ph/Phase: Implement/" "$w" > "$w.tmp" && mv "$w.tmp" "$w"
done
echo "$pass passed, $fail failed"; [ "$fail" -eq 0 ]
