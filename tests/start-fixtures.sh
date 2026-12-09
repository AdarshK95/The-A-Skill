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
# 6 a work file marked in a direct sub-project is offered when the session folder (the workspace root) holds none
ws="$tmp/ws"; mkdir -p "$ws/.a" "$ws/_docs/activity/2026-12/2026-12-03" "$ws/sub/.a" "$ws/sub/docs/activity/2026-12/2026-12-09"
printf 'name: ws\ndocs: _docs\n' > "$ws/.a/project.md"
printf 'name: sub\ndocs: docs\n' > "$ws/sub/.a/project.md"
cat > "$ws/sub/docs/activity/2026-12/2026-12-09/38-sub-work.md" <<'EOF'
---
Feature: 38 · Sub project work
Phase: Clarify
Pointer: 0/3 — waiting
Next: Q3 then approval
Updated: 2026-12-09 19:16
Waiting for next session: yes, 2026-12-09 19:17
---

Contents: Current state

## Current state

- Read to continue: Plan head
EOF
o=$(printf '{}' | CLAUDE_PROJECT_DIR="$ws" CLAUDE_CONFIG_DIR="$tmp/cfg" CLAUDE_PLUGIN_ROOT="$here" bash "$here/hooks/start.sh")
[[ $o == *"ready to continue: 38 · Sub project work"* && $o == *"sub/docs/activity/2026-12/2026-12-09/38-sub-work.md"* ]] && ok "a work marked in a direct sub-project is offered from the workspace root" || bad "sub-project mark" "$(printf '%s' "$o" | cut -c1-200)"
# cases 7-13: what a sub-project must not change, and the edges of the sub-project search
mkwork() { # <file> <title> <Phase> <mark: "yes, <date time>" or "no"> [crlf]
  mkdir -p "${1%/*}"
  printf -- '---\nFeature: %s\nPhase: %s\nNext: next step\nUpdated: 2026-12-09 10:00\nWaiting for next session: %s\n---\n\nContents: Current state\n\n## Current state\n\n- Read to continue: Plan head\n' "$2" "$3" "$4" > "$1"
  [ -n "$5" ] && sed -i 's/$/\r/' "$1"
}
mkproj() { mkdir -p "$1/.a"; printf 'name: x\ndocs: %s\n' "$2" > "$1/.a/project.md"; } # <folder> <docs>
run() { printf '{}' | CLAUDE_PROJECT_DIR="$1" CLAUDE_CONFIG_DIR="$tmp/cfg" CLAUDE_PLUGIN_ROOT="$here" bash "$here/hooks/start.sh"; }
# 7 the session folder's own mark stands when a sub-project has only unmarked work
a="$tmp/c7"; mkproj "$a" _docs; mkwork "$a/_docs/activity/2026-12/2026-12-03/01-own.md" "1 · Own work" Implement "yes, 2026-12-03 10:05"
mkproj "$a/sub" docs; mkwork "$a/sub/docs/activity/2026-12/2026-12-09/02-sub-open.md" "2 · Sub open work" Implement "no"
o=$(run "$a"); [[ $o == *"ready to continue: 1 · Own work"* && $o != *"Sub open work"* ]] && ok "own mark offered; a sub-project's unmarked work is not" || bad "own mark" "$(printf '%s' "$o" | cut -c1-200)"
# 8 the newer mark wins, from either side
a="$tmp/c8"; mkproj "$a" _docs; mkwork "$a/_docs/activity/2026-12/2026-12-03/01-own.md" "1 · Own work" Implement "yes, 2026-12-03 10:05"
mkproj "$a/sub" docs; mkwork "$a/sub/docs/activity/2026-12/2026-12-09/02-sub.md" "2 · Sub work" Implement "yes, 2026-12-09 19:17"
o=$(run "$a"); [[ $o == *"ready to continue: 2 · Sub work"* ]] && ok "a newer sub-project mark wins" || bad "newer sub mark" "$(printf '%s' "$o" | cut -c1-200)"
mkwork "$a/_docs/activity/2026-12/2026-12-03/01-own.md" "1 · Own work" Implement "yes, 2026-12-10 08:00"
o=$(run "$a"); [[ $o == *"ready to continue: 1 · Own work"* ]] && ok "a newer session-folder mark wins" || bad "newer own mark" "$(printf '%s' "$o" | cut -c1-200)"
# 9 unmarked work in sub-projects changes neither the notice, the count nor the list
a="$tmp/c9"; mkproj "$a" _docs; mkwork "$a/_docs/activity/2026-12/2026-12-03/01-own.md" "1 · Own work" Implement "no"
mkproj "$a/sub" docs; mkwork "$a/sub/docs/activity/2026-12/2026-12-09/02-sub-a.md" "2 · Sub open A" Implement "no"; mkwork "$a/sub/docs/activity/2026-12/2026-12-09/03-sub-b.md" "3 · Sub open B" Implement "no"
o=$(run "$a"); [[ $o == *"1 open work file(s)"* && $o == *"Own work"* && $o != *"Sub open"* ]] && ok "unmarked sub-project work: same notice, count and list as today" || bad "unmarked sub work" "$(printf '%s' "$o" | cut -c1-200)"
# 10 a sub-folder without its own .a/project.md is ignored
a="$tmp/c10"; mkproj "$a" _docs; mkwork "$a/plain/docs/activity/2026-12/2026-12-09/02-plain.md" "2 · Plain work" Implement "yes, 2026-12-09 19:17"
o=$(run "$a"); [[ $o != *"ready to continue"* && $o != *"Plain work"* ]] && ok "a sub-folder without .a/project.md is ignored" || bad "plain sub-folder" "$(printf '%s' "$o" | cut -c1-200)"
# 11 a sub-project whose docs value leaves its folder is skipped
a="$tmp/c11"; mkproj "$a" _docs; mkproj "$a/sub" "../outside"; mkwork "$a/outside/activity/2026-12/2026-12-09/02-out.md" "2 · Outside work" Implement "yes, 2026-12-09 19:17"
o=$(run "$a"); [[ $o != *"ready to continue"* && $o != *"Outside work"* ]] && ok "a docs value with .. is skipped" || bad "dotdot docs" "$(printf '%s' "$o" | cut -c1-200)"
# 12 Windows line endings in a sub-project's project.md and work file
a="$tmp/c12"; mkproj "$a" _docs; mkproj "$a/sub" docs; sed -i 's/$/\r/' "$a/sub/.a/project.md"
mkwork "$a/sub/docs/activity/2026-12/2026-12-09/05-crlf.md" "5 · Crlf work" Implement "yes, 2026-12-09 19:17" crlf
o=$(run "$a"); [[ $o == *"ready to continue: 5 · Crlf work"* ]] && ok "CRLF project.md and work file in a sub-project are read" || bad "crlf" "$(printf '%s' "$o" | cut -c1-200)"
# 13 a session folder with no .a/project.md still reads _docs
a="$tmp/c13"; mkwork "$a/_docs/activity/2026-12/2026-12-03/01-own.md" "1 · Own work" Implement "yes, 2026-12-03 10:05"
o=$(run "$a"); [[ $o == *"ready to continue: 1 · Own work"* ]] && ok "no .a/project.md: _docs is still read" || bad "no project.md" "$(printf '%s' "$o" | cut -c1-200)"
# cases 14-15: a project that names its docs folder with the older key docs_root: (feature 2)
a="$tmp/c14"; mkproj "$a" _docs; mkproj "$a/sub" docs; sed -i 's/^docs: docs$/docs_root: docs\//' "$a/sub/.a/project.md"
mkwork "$a/sub/docs/activity/2026-12/2026-12-09/06-oldkey-sub.md" "6 · Old key sub-project" Implement "yes, 2026-12-09 19:17"
o=$(run "$a"); [[ $o == *"ready to continue: 6 · Old key sub-project"* ]] && ok "a sub-project with docs_root: is found" || bad "docs_root sub-project" "$(printf '%s' "$o" | cut -c1-200)"
a="$tmp/c15"; mkdir -p "$a/.a"; printf 'name: x\ndocs_root: docs/\n' > "$a/.a/project.md"
mkwork "$a/docs/activity/2026-12/2026-12-09/07-oldkey-own.md" "7 · Old key own folder" Implement "yes, 2026-12-09 19:17"
o=$(run "$a"); [[ $o == *"ready to continue: 7 · Old key own folder"* ]] && ok "the session folder with docs_root: is read" || bad "docs_root own folder" "$(printf '%s' "$o" | cut -c1-200)"
# cases 16-19: both keys in either order (docs: wins), an empty docs_root: value, CRLF
for variant in "docs: docs\ndocs_root: other/" "docs_root: other/\ndocs: docs"; do
  a="$tmp/c16"; rm -rf "$a"; mkdir -p "$a/sub/.a"; printf "name: x\n$variant\n" > "$a/sub/.a/project.md"
  mkwork "$a/sub/docs/activity/2026-12/2026-12-09/08-both.md" "8 · Both keys" Implement "yes, 2026-12-09 19:17"
  o=$(run "$a"); [[ $o == *"ready to continue: 8 · Both keys"* ]] && ok "both keys: docs: wins" || bad "both keys" "$(printf '%s' "$o" | cut -c1-200)"
done
a="$tmp/c18"; mkdir -p "$a/sub/.a"; printf 'name: x\ndocs_root:\n' > "$a/sub/.a/project.md"
mkwork "$a/sub/_docs/activity/2026-12/2026-12-09/09-empty.md" "9 · Empty root" Implement "yes, 2026-12-09 19:17"
o=$(run "$a"); [[ $o == *"ready to continue: 9 · Empty root"* ]] && ok "empty docs_root: falls back to _docs" || bad "empty docs_root" "$(printf '%s' "$o" | cut -c1-200)"
a="$tmp/c19"; mkdir -p "$a/sub/.a"; printf 'name: x\r\ndocs_root: docs/\r\n' > "$a/sub/.a/project.md"
mkwork "$a/sub/docs/activity/2026-12/2026-12-09/10-crlf.md" "10 · CRLF root" Implement "yes, 2026-12-09 19:17"
o=$(run "$a"); [[ $o == *"ready to continue: 10 · CRLF root"* ]] && ok "docs_root: with CRLF is read" || bad "crlf docs_root" "$(printf '%s' "$o" | cut -c1-200)"
echo "$pass passed, $fail failed"; [ "$fail" -eq 0 ]
