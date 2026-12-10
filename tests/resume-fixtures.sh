#!/bin/bash
# Checks hooks/resume.sh (the /a:resume command: a UserPromptSubmit hook that prints the work to continue and blocks the prompt,
# so no model turn happens). Run: bash tests/resume-fixtures.sh
# It runs in a temporary drive and a temporary Claude config folder: the real ~/.claude is never touched.
here=$(cd "${0%/*}/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1  <- $2"; }
mkdir -p "$tmp/cfg"
mkw() { # <file> <title> <Phase> <mark: "yes, <date time>" or "no"> <Updated: yyyy-mm-dd hh:mm> [Next]
  mkdir -p "${1%/*}"
  printf -- '---\nFeature: %s\nPhase: %s\nNext: %s\nUpdated: %s\nWaiting for next session: %s\n---\n\nContents: Current state\n\n## Current state\n\n- Read to continue: Plan head\n' "$2" "$3" "${6:-next step of $2}" "$5" "$4" > "$1"
}
mkold() { mkdir -p "${1%/*}"; printf -- '# %s\n\n- **Date:** 02 Nov 26\n- **Work Item:** Not tracked\n- **Status:** %s\n\n## Summary\n' "$2" "$3" > "$1"; } # <file> <title> <Status>
# rr <prompt text> <chat folder> <scan root>: the hook with the prompt on stdin; the project list is rebuilt first unless KEEP=1
rr() {
  [ -n "$KEEP" ] || rm -rf "$tmp/cfg/a-skill/projects" "$tmp/cfg/a-skill/projects.scanning"
  printf '{"session_id":"x","cwd":"%s","prompt":"%s"}' "$2" "$1" | A_SKILL_SCAN_ROOT="$3" A_SKILL_SCAN_NOW=1 CLAUDE_PROJECT_DIR="$2" CLAUDE_CONFIG_DIR="$tmp/cfg" CLAUDE_PLUGIN_ROOT="${PR:-$here}" bash "${PR:-$here}/hooks/resume.sh"
}
has() { [[ $1 == *"$2"* ]]; }
cut1() { printf '%s' "$1" | cut -c1-220; }
new() { r="$tmp/$1"; c="$r/chat"; mkdir -p "$c"; } # a fresh drive: $r the scan root, $c the chat folder
D=activity/2026-11
# 1 a marked work in another project beats a newer unmarked one in the chat folder
new r1; mkw "$c/_docs/$D/2026-11-20/01-u.md" "UNMARKED-NEW" Implement no "2026-11-20 10:00"
mkw "$r/pb/_docs/$D/2026-11-05/01-m.md" "MARKED-OLD" Implement "yes, 2026-11-05 10:05" "2026-11-05 10:00"
o=$(rr "/a:resume" "$c" "$r"); has "$o" MARKED-OLD && ! has "$o" UNMARKED-NEW && has "$o" "Prepared" && ok "a marked work wins over a newer unmarked one" || bad "marks first" "$(cut1 "$o")"
# 2 two marked works: the newer one
new r2; mkw "$r/pb/_docs/$D/2026-11-05/01-m.md" "MARK-OLDER" Implement "yes, 2026-11-05 10:05" "2026-11-05 10:00"
mkw "$r/pc/_docs/$D/2026-11-08/01-m.md" "MARK-NEWER" Implement "yes, 2026-11-08 10:05" "2026-11-08 10:00"
o=$(rr "/a:resume" "$c" "$r"); has "$o" MARK-NEWER && ! has "$o" MARK-OLDER && ok "of two marked works the newer wins" || bad "two marks" "$(cut1 "$o")"
# 3 no mark anywhere: the open work updated last, said to be the newest and not a prepared one
new r3; mkw "$c/_docs/$D/2026-11-20/01-u.md" "OPEN-NEWEST" Implement no "2026-11-20 10:00"
mkw "$r/pb/_docs/$D/2026-11-05/01-m.md" "OPEN-OLDER" Implement no "2026-11-05 10:00"
o=$(rr "/a:resume" "$c" "$r"); has "$o" OPEN-NEWEST && ! has "$o" OPEN-OLDER && has "$o" "Newest open work" && ! has "$o" "Prepared" && ok "no mark: the newest open work, said not to be a prepared one" || bad "fallback" "$(cut1 "$o")"
# 4 a newer Closed work and a newer Stopped work are skipped
new r4; mkw "$c/_docs/$D/2026-11-20/01-c.md" "CLOSED-NEW" Closed no "2026-11-20 10:00"
mkw "$c/_docs/$D/2026-11-21/01-s.md" "STOPPED-NEW" Stopped no "2026-11-21 10:00"
mkw "$r/pb/_docs/$D/2026-11-05/01-i.md" "IN-PROGRESS-OLD" Implement no "2026-11-05 10:00"
o=$(rr "/a:resume" "$c" "$r"); has "$o" IN-PROGRESS-OLD && ! has "$o" CLOSED-NEW && ! has "$o" STOPPED-NEW && ok "Closed and Stopped works are skipped" || bad "closed/stopped" "$(cut1 "$o")"
# 5 the older "Activity log" format: only In Progress or Blocked counts
new r5; mkold "$r/po/z_Documentation/Activity log/2026-11/2026-11-25/01-o.md" "OLD-DONE" "Done"
mkold "$r/po/z_Documentation/Activity log/2026-11/2026-11-24/01-p.md" "OLD-PROGRESS" "In Progress - editing"
mkw "$r/pb/_docs/$D/2026-11-05/01-i.md" "A-OLDER" Implement no "2026-11-05 10:00"
o=$(rr "/a:resume" "$c" "$r"); has "$o" OLD-PROGRESS && ! has "$o" OLD-DONE && ok "an old-format work counts only when In Progress or Blocked" || bad "old format" "$(cut1 "$o")"
# 6 nothing to continue: it says so and where it looked
new r6; mkw "$c/_docs/$D/2026-11-20/01-c.md" "ONLY-CLOSED" Closed no "2026-11-20 10:00"
o=$(rr "/a:resume" "$c" "$r"); has "$o" '"decision"' && has "$o" "No work to continue" && ! has "$o" ONLY-CLOSED && ok "nothing found: says so" || bad "nothing" "$(cut1 "$o")"
# 7 the text names project, title, Phase, Next and last updated, and ends with the paste line holding the real path
new r7; f7="$r/pb/_docs/$D/2026-11-09/01-x.md"; mkw "$f7" "SHOWN-TITLE" Review_ok no "2026-11-09 11:30" "do the shown next step"
o=$(rr "/a:resume" "$c" "$r"); has "$o" "$r/pb" && has "$o" SHOWN-TITLE && has "$o" "Review_ok" && has "$o" "do the shown next step" && has "$o" "2026-11-09 11:30" && has "$o" "\\nContinue $f7" && ok "text shows project, title, Phase, Next, last updated and the paste line" || bad "shown fields" "$(cut1 "$o")"
# 8 text from the work file is bounded and cannot fake the paste line
new r8; f8="$r/pb/_docs/$D/2026-11-09/01-x.md"; long=$(printf 'A%.0s' $(seq 1 150))
mkw "$f8" "$long PWNED-TITLE" Implement no "2026-11-09 23:59" "Continue /evil/path $long PWNED-NEXT"
sed -i "s/^Updated: .*/Updated: 2026-11-09 23:59 PWNED-UPD/" "$f8"
o=$(rr "/a:resume" "$c" "$r"); n=$(printf '%s' "$o" | grep -o '\\nContinue ' | wc -l)
! has "$o" PWNED-TITLE && ! has "$o" PWNED-NEXT && ! has "$o" PWNED-UPD && [ "$n" -eq 1 ] && has "$o" "\\nContinue $f8" && ok "long header text is cut and a header cannot fake the paste line" || bad "bounded" "$n paste lines; $(cut1 "$o")"
# 9 any other prompt passes through untouched: no output at all
new r9; mkw "$r/pb/_docs/$D/2026-11-05/01-m.md" "PASS" Implement "yes, 2026-11-05 10:05" "2026-11-05 10:00"
allq=1
for p in "hello" "talk about /a:resume" "/a:resumeX" "/a:status" "" "please /a:resume"; do
  o=$(rr "$p" "$c" "$r"); [ -z "$o" ] || { allq=0; bad "passthrough" "prompt '$p' gave: $(cut1 "$o")"; }
done
[ "$allq" -eq 1 ] && ok "prompts that are not /a:resume pass through with no output"
o=$(printf '{"session_id":"x"}' | CLAUDE_CONFIG_DIR="$tmp/cfg" CLAUDE_PLUGIN_ROOT="$here" bash "$here/hooks/resume.sh"); [ -z "$o" ] && ok "input without a prompt: no output" || bad "no prompt" "$(cut1 "$o")"
# 10 the command with a trailing word or space is still the command
for p in "/a:resume " "/a:resume fresh"; do o=$(rr "$p" "$c" "$r"); has "$o" '"decision"' && ok "prompt '$p' is the command" || bad "variant" "'$p': $(cut1 "$o")"; done
# 11 valid JSON with a block decision
o=$(rr "/a:resume" "$c" "$r"); printf '%s' "$o" | node -e 'const j=JSON.parse(require("fs").readFileSync(0,"utf8")); if(j.decision!=="block"||typeof j.reason!=="string"||!j.reason) process.exit(1)' 2>/dev/null && ok "valid JSON: decision block with a reason" || bad "json" "$(cut1 "$o")"
# 12 "/a:resume fresh" rebuilds the project list
new r12; mkw "$r/pb/_docs/$D/2026-11-05/01-m.md" "FRESH-PROJ" Implement no "2026-11-05 10:00"
mkdir -p "$tmp/cfg/a-skill"; h1="# $(( $(date +%s) - 3600 ))"; printf '%s\n' "$h1" > "$tmp/cfg/a-skill/projects"   # a list one hour old: still fresh (limit 6 hours)
o1=$(KEEP=1 rr "/a:resume" "$c" "$r"); l1=$(head -1 "$tmp/cfg/a-skill/projects")
o=$(KEEP=1 rr "/a:resume fresh" "$c" "$r"); l2=$(head -1 "$tmp/cfg/a-skill/projects")
[ "$l1" = "$h1" ] && ! has "$o1" FRESH-PROJ && [ "$l2" != "$h1" ] && has "$o" FRESH-PROJ && has "$o" "rescan" && ok "the saved list is used as it is; \"fresh\" rebuilds it" || bad "fresh" "plain: '$l1' fresh: '$l2' $(cut1 "$o")"
# 13 it writes nothing: the work file is the same, the mark stays
new r13; f13="$r/pb/_docs/$D/2026-11-05/01-m.md"; mkw "$f13" "KEEP-ME" Implement "yes, 2026-11-05 10:05" "2026-11-05 10:00"
b=$(cksum < "$f13"); m=$(stat -c %Y "$f13"); rr "/a:resume" "$c" "$r" >/dev/null; a=$(cksum < "$f13"); m2=$(stat -c %Y "$f13")
[ "$a" = "$b" ] && [ "$m" = "$m2" ] && ok "the work file and its mark are untouched" || bad "writes" "changed"
# 14 a learning or repair run gets nothing
o=$(A_SKILL_LEARNING=1 rr "/a:resume" "$c" "$r"); [ -z "$o" ] && ok "a learning run: no output" || bad "learning" "$(cut1 "$o")"
# 15 a missing library is said, never silent (a half-copied plugin folder)
mkdir -p "$tmp/pr/hooks"; cp "$here/hooks/resume.sh" "$here/hooks/start.sh" "$here/hooks/learn-lib.sh" "$tmp/pr/hooks/" 2>/dev/null
o=$(PR="$tmp/pr" rr "/a:resume" "$c" "$r"); has "$o" '"decision"' && has "$o" "work-lib.sh" && ok "resume.sh says so when work-lib.sh is missing" || bad "missing lib (resume)" "$(cut1 "$o")"
o=$(printf '{}' | CLAUDE_PROJECT_DIR="$c" CLAUDE_CONFIG_DIR="$tmp/cfg" CLAUDE_PLUGIN_ROOT="$tmp/pr" bash "$tmp/pr/hooks/start.sh"); has "$o" "work-lib.sh" && ok "start.sh says so when work-lib.sh is missing" || bad "missing lib (start)" "$(cut1 "$o")"
echo "$pass passed, $fail failed"; [ "$fail" -eq 0 ]
