#!/bin/bash
# Checks hooks/status.sh (the /a:status command: a UserPromptSubmit hook that prints the board, or one work, and blocks the prompt,
# so no model turn happens). Run: bash tests/status-fixtures.sh
# It runs in a temporary drive and a temporary Claude config folder: the real ~/.claude is never touched.
here=$(cd "${0%/*}/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1  <- $2"; }
mkdir -p "$tmp/cfg"
# mkw <file> <title> <Phase> <Pointer> <Next> <Build review> <Updated> [mark]: an A Skill work file with a Plan head goal and a Current state
mkw() {
  mkdir -p "${1%/*}"
  printf -- '---\nFeature: %s\nPhase: %s\nBuild review: %s\nPointer: %s\nLast done: %s\nNext: %s\nUpdated: %s\nWaiting for next session: %s\n---\n\nContents: Plan head · Current state\n\n## Plan head\n- Goal: goal of %s\n- Constraints: none\n\n## Current state\n\n- Read to continue: read-%s\n- Working tree: tree-%s\n' \
    "$2" "$3" "$6" "$4" "last-of-$2" "$5" "$7" "${8:-no}" "$2" "$2" "$2" > "$1"
}
mkold() { mkdir -p "${1%/*}"; printf -- '# %s\n\n- **Date:** 02 Nov 26\n- **Status:** %s\n' "$2" "$3" > "$1"; }
# rr <prompt text> <chat folder> <scan root>: the hook with the prompt on stdin; the project list is rebuilt first unless KEEP=1
rr() {
  [ -n "$KEEP" ] || rm -rf "$tmp/cfg/a-skill/projects" "$tmp/cfg/a-skill/projects.scanning"
  printf '{"session_id":"x","cwd":"%s","prompt":"%s"}' "$2" "$1" | A_SKILL_SCAN_ROOT="$3" A_SKILL_SCAN_NOW="${SCAN_NOW-1}" CLAUDE_PROJECT_DIR="$2" CLAUDE_CONFIG_DIR="$tmp/cfg" CLAUDE_PLUGIN_ROOT="${PR:-$here}" bash "${PR:-$here}/hooks/status.sh"
}
has() { [[ $1 == *"$2"* ]]; }
cut1() { printf '%s' "$1" | cut -c1-260; }
new() { r="$tmp/$1"; c="$r/chat"; A="$c/_docs/activity"; mkdir -p "$A"; } # a fresh drive: $r the scan root, $c the chat folder, $A its activity folder
# board <file>: stdin is the board text
BD='## In progress

### Area: General
'
M=2026-11/2026-11-20
# 1 the board's works: In progress and Planned, each with title, phase, pointer, Next and its own Continue line
new s1
mkw "$A/$M/01-a.md" "WORK-A" Implement "Item 1 › 2/4 PTR-A" "NEXT-A" "Sound — 2026-11-20, round 1" "2026-11-20 10:00"
mkw "$A/$M/02-b.md" "WORK-B" Implement "Item 2 › 4/4 PTR-B" "NEXT-B" "Sound (Owner checks open) — 2026-11-20" "2026-11-20 11:00"
mkw "$A/$M/03-c.md" "WORK-C" Gate "Item 3 › 0/3 PTR-C" "NEXT-C" "pending" "2026-11-20 12:00"
cat > "$c/_docs/board.md" <<EOF
# Project board

## In progress

### Area: General

### 1 · Board title A · feature · Implement · pointer Item 1 · updated 20 Nov 26 · $M/01-a.md

### 2 · Board title B · fix · Implement · pointer Item 2 · updated 20 Nov 26 · $M/02-b.md
| # | Item | Type | Phase | Step | Status | Next |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | An item row, not a work | fix | Implement | 1/2 | x | y |

## Planned

### Area: General

### 3 · Board title C · feature · Gate · pointer Item 3 · updated 20 Nov 26 · $M/03-c.md

## Finished

| Area | # | Feature | Type | Tier | Closed | One-line result | File |
| --- | --- | --- | --- | --- | --- | --- | --- |
| General | 9 | FINISHED-NINE | change | M | 10 Dec 26 | done | $M/09-f.md |
EOF
mkw "$A/$M/09-f.md" "FINISHED-NINE" Closed "none" "nothing" "Sound — x" "2026-11-10 10:00"
o=$(rr "/a:status" "$c" "$r")
has "$o" WORK-A && has "$o" WORK-B && has "$o" WORK-C && has "$o" Implement && has "$o" Gate && has "$o" PTR-B && has "$o" PTR-A && has "$o" NEXT-B && has "$o" "\\nContinue $A/$M/01-a.md" && has "$o" "\\nContinue $A/$M/02-b.md" && has "$o" "\\nContinue $A/$M/03-c.md" && ! has "$o" "An item row" && ! has "$o" FINISHED-NINE && ok "the board's works are listed with phase, pointer, Next and a Continue line each" || bad "listing" "$(cut1 "$o")"
# 2 the Build review is shown only when it is not a plain Sound
has "$o" "Owner checks open" && has "$o" "Build review: pending" && ! has "$o" "round 1" && ! has "$o" "Build review: Sound\\n" && ok "Build review shown only when not plain Sound" || bad "build review" "$(cut1 "$o")"
# 3 valid JSON with a block decision
printf '%s' "$o" | node -e 'const j=JSON.parse(require("fs").readFileSync(0,"utf8")); if(j.decision!=="block"||typeof j.reason!=="string"||!j.reason) process.exit(1)' 2>/dev/null && ok "valid JSON: decision block with a reason" || bad "json" "$(cut1 "$o")"
# 4 newer open work in another project: named with its Continue line; else "no newer" with the list age and project count
new s4; mkw "$A/$M/01-a.md" "CHAT-OLD" Implement "p" "n" "Sound — x" "2026-11-05 10:00"
printf '## In progress\n\n### Area: General\n\n### 1 · t · feature · Implement · pointer p · updated x · %s/01-a.md\n\n## Planned\n' "$M" > "$c/_docs/board.md"
mkw "$r/pb/_docs/activity/$M/01-o.md" "ELSEWHERE-NEW" Implement "p" "n" "Sound — x" "2026-11-20 10:00"
o=$(rr "/a:status" "$c" "$r"); has "$o" "Newer open work in other projects" && has "$o" ELSEWHERE-NEW && has "$o" "\\nContinue $r/pb/_docs/activity/$M/01-o.md" && ok "a newer open work in another project is named with its Continue line" || bad "elsewhere" "$(cut1 "$o")"
new s4b; mkw "$A/$M/01-a.md" "CHAT-NEW" Implement "p" "n" "Sound — x" "2026-11-20 10:00"
printf '## In progress\n\n### Area: General\n\n### 1 · t · feature · Implement · pointer p · updated x · %s/01-a.md\n\n## Planned\n' "$M" > "$c/_docs/board.md"
mkw "$r/pb/_docs/activity/$M/01-o.md" "ELSEWHERE-OLD" Implement "p" "n" "Sound — x" "2026-11-05 10:00"
o=$(rr "/a:status" "$c" "$r"); has "$o" "No newer open work in other projects" && ! has "$o" ELSEWHERE-OLD && has "$o" "projects" && has "$o" "minutes old" && ok "none newer elsewhere: said with the list age and project count" || bad "none elsewhere" "$(cut1 "$o")"
# 4c the start rule (Q3): a newer Stopped work in another project is still offered (the resume rule would hide it)
new s4c; mkw "$A/$M/01-a.md" "CHAT-OLD" Implement "p" "n" "Sound — x" "2026-11-05 10:00"
printf '## In progress\n\n### Area: General\n\n### 1 · t · feature · Implement · pointer p · updated x · %s/01-a.md\n\n## Planned\n' "$M" > "$c/_docs/board.md"
mkw "$r/pb/_docs/activity/$M/01-o.md" "STOPPED-NEW" Stopped "p" "n" "Sound — x" "2026-11-20 10:00"
o=$(rr "/a:status" "$c" "$r"); has "$o" STOPPED-NEW && has "$o" "Phase Stopped" && ok "the start rule: a newer Stopped work elsewhere is offered" || bad "stopped" "$(cut1 "$o")"
# 5 no saved list and no scan: said, not read as none
mkdir -p "$tmp/cfg/a-skill"; rm -f "$tmp/cfg/a-skill/projects"
rm -f "$tmp/cfg/a-skill/projects" "$tmp/cfg/a-skill/projects.scanning"; o=$(SCAN_NOW= A_SKILL_SCAN_DELAY=2 KEEP=1 rr "/a:status" "$c" "$r"); has "$o" "No newer open work in other projects" && has "$o" "no list yet" && ok "no saved project list: said, not read as none" || bad "no list" "$(cut1 "$o")"
# 6 board faults: an Area heading with no work under it; a Planned work already past approval
new s6; mkw "$A/$M/01-a.md" "PLANNED-IMPL" Implement "p" "n" "Sound — x" "2026-11-20 10:00"
cat > "$c/_docs/board.md" <<EOF
## In progress

### Area: Empty-area

## Planned

### Area: General

### 4 · t · feature · Implement · pointer p · updated x · $M/01-a.md
EOF
o=$(rr "/a:status" "$c" "$r"); has "$o" "Board faults" && has "$o" "Empty-area" && has "$o" "has no work" && has "$o" "Work 4" && has "$o" "Planned" && has "$o" "Implement" && ! has "$o" "Board faults: none" && ok "an empty Area heading and a Planned work in Implement are reported" || bad "faults" "$(cut1 "$o")"
new s1b
cp "$tmp/s1/chat/_docs/board.md" "$c/_docs/board.md"; for f in 01-a 02-b 03-c 09-f; do mkdir -p "$A/$M"; cp "$tmp/s1/chat/_docs/activity/$M/$f.md" "$A/$M/$f.md"; done
o=$(rr "/a:status" "$c" "$r"); has "$o" "Board faults: none" && ok "a clean board reports no fault" || bad "clean" "$(cut1 "$o")"
# 7 one work: /a:status <n> prints its header fields, goal, Current state and the Continue line; an unknown number says so; a Finished work is found; 05 is 5
o=$(rr "/a:status 2" "$c" "$r"); has "$o" WORK-B && has "$o" "Implement" && has "$o" "PTR-B" && has "$o" "last-of-WORK-B" && has "$o" "NEXT-B" && has "$o" "Owner checks open" && has "$o" "goal of WORK-B" && has "$o" "read-WORK-B" && has "$o" "tree-WORK-B" && has "$o" "/a:status 2 check" && has "$o" "\\nContinue $A/$M/02-b.md" && ! has "$o" WORK-A && ok "/a:status <n> prints that work: header, goal, Current state, Continue line" || bad "number" "$(cut1 "$o")"
o=$(rr "/a:status 99" "$c" "$r"); has "$o" '"decision"' && has "$o" "No work number 99" && ok "an unknown number says so" || bad "unknown" "$(cut1 "$o")"
o=$(rr "/a:status 9" "$c" "$r"); has "$o" FINISHED-NINE && ok "a work in Finished is found" || bad "finished" "$(cut1 "$o")"
o=$(rr "/a:status 02" "$c" "$r"); has "$o" WORK-B && ok "a number is a number: 02 is 2" || bad "leading zero" "$(cut1 "$o")"
# 8 no board: one line with the folder
new s8; o=$(rr "/a:status" "$c" "$r"); has "$o" '"decision"' && has "$o" "No board" && has "$o" "$c" && ok "no board: said in one line with the folder" || bad "no board" "$(cut1 "$o")"
o=$(rr "/a:status 3" "$c" "$r"); has "$o" "No board" && ok "no board: also for a number" || bad "no board number" "$(cut1 "$o")"
# 9 a board with no work blocks: said
printf '## In progress\n\n### Area: General\n\n## Planned\n\n### Area: General\n' > "$c/_docs/board.md"
o=$(rr "/a:status" "$c" "$r"); has "$o" "No work under In progress or Planned" && ok "a board with no work: said" || bad "no work" "$(cut1 "$o")"
# 10 the match: only /a:status and /a:status <digits> (a trailing space or newline allowed) are taken; everything else passes with no output
new s10; mkw "$A/$M/01-a.md" "PASS-A" Implement "p" "n" "Sound — x" "2026-11-20 10:00"
printf '## In progress\n\n### Area: General\n\n### 1 · t · feature · Implement · pointer p · updated x · %s/01-a.md\n\n## Planned\n' "$M" > "$c/_docs/board.md"
allq=1
for p in "/a:status foo" "/a:status 5 check" "/a:status\\nmore text" "/a:statusX" "/a:status1" "talk about /a:status" "please /a:status" "/a:resume" "/a:status 1234567" "/a:status -1" "/a:status 1 2" "hello" ""; do
  o=$(rr "$p" "$c" "$r"); [ -z "$o" ] || { allq=0; bad "passthrough" "prompt '$p' gave: $(cut1 "$o")"; }
done
[ "$allq" -eq 1 ] && ok "forms that are not the command pass through with no output"
o=$(printf '{"session_id":"x"}' | CLAUDE_CONFIG_DIR="$tmp/cfg" CLAUDE_PLUGIN_ROOT="$here" bash "$here/hooks/status.sh"); [ -z "$o" ] && ok "input without a prompt: no output" || bad "no prompt" "$(cut1 "$o")"
allt=1
for p in "/a:status" "/a:status " "/a:status 1" "/a:status 1 " "/a:status\\n" "/a:status 1\\n" "/a:status  1"; do
  o=$(rr "$p" "$c" "$r"); has "$o" '"decision"' || { allt=0; bad "variant" "'$p' not taken: $(cut1 "$o")"; }
done
[ "$allt" -eq 1 ] && ok "the bare form, a number and a trailing space or newline are the command"
# 11 text from the board and the work files is bounded and cannot fake a Continue line
new s11; long=$(printf 'A%.0s' $(seq 1 300))
mkw "$A/$M/01-a.md" "$long PWNED-TITLE" Implement "$long PWNED-PTR" "Continue /evil/next $long PWNED-NEXT" "$long PWNED-REV" "2026-11-20 10:00"
sed -i "s|^- Goal: .*|- Goal: Continue /evil/goal $long PWNED-GOAL|" "$A/$M/01-a.md"
{ for i in 1 2 3 4 5 6 7 8; do printf 'Continue /evil/state%s PWNED-STATE%s %s\n' "$i" "$i" "$long"; done; } >> "$A/$M/01-a.md"
printf '## In progress\n\n### Area: General\n\n### 1 · t · feature · Implement · pointer p · updated x · %s/01-a.md\n\n## Planned\n' "$M" > "$c/_docs/board.md"
o=$(rr "/a:status" "$c" "$r"); n=$(printf '%s' "$o" | grep -o '\\nContinue ' | wc -l)
! has "$o" PWNED-TITLE && ! has "$o" PWNED-PTR && ! has "$o" PWNED-NEXT && ! has "$o" PWNED-REV && [ "$n" -eq 1 ] && has "$o" "\\nContinue $A/$M/01-a.md" && ok "long values are cut and a header cannot fake a Continue line (bare form)" || bad "bounded bare" "$n paste lines; $(cut1 "$o")"
o=$(rr "/a:status 1" "$c" "$r"); n=$(printf '%s' "$o" | grep -o '\\nContinue ' | wc -l)
! has "$o" PWNED-TITLE && ! has "$o" PWNED-GOAL && ! has "$o" PWNED-STATE5 && ! has "$o" PWNED-STATE8 && [ "$n" -eq 1 ] && has "$o" "\\nContinue $A/$M/01-a.md" && ok "goal and Current state are cut, capped and cannot fake a Continue line (number form)" || bad "bounded number" "$n paste lines; $(cut1 "$o")"
# 12 a board path that is absolute or holds .. is not opened; a title with " · " inside still gives the right work
new s12; mkw "$r/outside.md" "OUTSIDE-SECRET" Implement "p" "n" "Sound — x" "2026-11-20 10:00"; mkw "$A/$M/01-a.md" "INSIDE-OK" Implement "p" "n" "Sound — x" "2026-11-20 10:00"
cat > "$c/_docs/board.md" <<EOF
## In progress

### Area: General

### 1 · Title · with · dots · inside · feature · Implement · pointer p · updated x · $M/01-a.md

### 2 · evil abs · feature · Implement · pointer p · updated x · $r/outside.md

### 3 · evil dots · feature · Implement · pointer p · updated x · ../../../outside.md

## Planned
EOF
o=$(rr "/a:status" "$c" "$r"); has "$o" INSIDE-OK && ! has "$o" OUTSIDE-SECRET && ok "a title with ' · ' inside still gives the right work; an absolute or .. path is not opened" || bad "paths" "$(cut1 "$o")"
o=$(rr "/a:status 2" "$c" "$r"); ! has "$o" OUTSIDE-SECRET && ok "a number whose board path is absolute is not opened" || bad "path number" "$(cut1 "$o")"
# 13 at most 12 works are listed, with a count of the rest
new s13; { printf '## In progress\n\n### Area: General\n\n'; for i in $(seq 1 15); do mkw "$A/$M/$(printf '%02d' $i)-w.md" "LISTED-$i" Implement "p" "n" "Sound — x" "2026-11-20 10:00"; printf '### %s · t · feature · Implement · pointer p · updated x · %s/%02d-w.md\n\n' "$i" "$M" "$i"; done; printf '## Planned\n'; } > "$c/_docs/board.md"
o=$(rr "/a:status" "$c" "$r"); n=$(printf '%s' "$o" | grep -o 'LISTED-[0-9]*' | sort -u | wc -l)
[ "$n" -eq 12 ] && has "$o" "3 more" && ok "12 works are listed and the rest counted" || bad "cap" "$n listed; $(cut1 "$o")"
# 14 it writes no work record: the board and the work files are the same, byte for byte and in time
new s14; mkw "$A/$M/01-a.md" "KEEP-A" Implement "p" "n" "Sound — x" "2026-11-20 10:00" "yes, 2026-11-20 10:05"
printf '## In progress\n\n### Area: General\n\n### 1 · t · feature · Implement · pointer p · updated x · %s/01-a.md\n\n## Planned\n' "$M" > "$c/_docs/board.md"
b=$(cksum "$A/$M/01-a.md" "$c/_docs/board.md"); m=$(stat -c %Y "$A/$M/01-a.md" "$c/_docs/board.md"); rr "/a:status" "$c" "$r" >/dev/null; rr "/a:status 1" "$c" "$r" >/dev/null
a=$(cksum "$A/$M/01-a.md" "$c/_docs/board.md"); m2=$(stat -c %Y "$A/$M/01-a.md" "$c/_docs/board.md")
[ "$a" = "$b" ] && [ "$m" = "$m2" ] && has "$(grep '^Waiting' "$A/$M/01-a.md")" "yes, 2026-11-20 10:05" && ok "the board, the work file and its mark are untouched" || bad "writes" "changed"
# 15 a learning or repair run gets nothing
o=$(A_SKILL_LEARNING=1 rr "/a:status" "$c" "$r"); [ -z "$o" ] && ok "a learning run: no output" || bad "learning" "$(cut1 "$o")"
# 16 a missing library is said for /a:status only, never silently
mkdir -p "$tmp/pr/hooks"; cp "$here/hooks/status.sh" "$here/hooks/learn-lib.sh" "$tmp/pr/hooks/" 2>/dev/null
o=$(PR="$tmp/pr" rr "/a:status" "$c" "$r"); has "$o" '"decision"' && has "$o" "work-lib.sh" && ok "status.sh says so when work-lib.sh is missing" || bad "missing lib" "$(cut1 "$o")"
o=$(PR="$tmp/pr" rr "hello" "$c" "$r"); [ -z "$o" ] && ok "and passes another prompt even then" || bad "missing lib passthrough" "$(cut1 "$o")"
# 17 an unreadable work file: its line says so; the others still show
new s17; mkw "$A/$M/01-a.md" "READABLE" Implement "p" "n" "Sound — x" "2026-11-20 10:00"
printf '## In progress\n\n### Area: General\n\n### 1 · t · feature · Implement · pointer p · updated x · %s/01-a.md\n\n### 2 · t · feature · Implement · pointer p · updated x · %s/99-gone.md\n\n## Planned\n' "$M" "$M" > "$c/_docs/board.md"
o=$(rr "/a:status" "$c" "$r"); has "$o" READABLE && has "$o" "99-gone.md" && has "$o" "not found" && ok "an unreadable work file is named, the rest shows" || bad "gone" "$(cut1 "$o")"
# 18 names the library uses are not disturbed: values in the environment under the library's own names change nothing
o1=$(rr "/a:status" "$c" "$r"); o2=$(best=/evil bproj=/evil docs=../evil pd=/evil projs=x fresh=0 count=9 rank=9 rmode=1 brank=9 cache=/evil p=/evil f=/evil r=/evil e=/evil rr "/a:status" "$c" "$r")
[ -n "$o1" ] && [ "$o1" = "$o2" ] && ok "variables named like the library's globals in the environment change nothing" || bad "names" "$(cut1 "$o2")"
pos() { local s=${1%%"$2"*}; echo ${#s}; }
# ---- feature 19: work considered closed (Review_ok with a "Considered closed:" stamp), shown 72 hours in its own section
ago() { date -d "$1 hours ago" "+%Y-%m-%d %H:%M" 2>/dev/null || date -v-"$1"H "+%Y-%m-%d %H:%M"; }   # plain date, never the library's a_at
mkcc() { # <file> <title> <Phase> <stamp, or none>
  mkdir -p "${1%/*}"
  { printf -- '---\nFeature: %s\nPhase: %s\nNext: next of %s\nUpdated: %s\n' "$2" "$3" "$2" "$(ago 200)"
    [ "$4" = none ] || printf 'Considered closed: %s\n' "$4"
    printf -- 'Waiting for next session: no\n---\n\nContents: Current state\n\n## Current state\n\n- Read to continue: Plan head\n'; } > "$1"
}
new s19; mkw "$A/$M/01-a.md" "OPEN-W" Implement "Item 1 › 2/4 P" "N" "Sound" "2026-11-20 10:00"
mkw "$A/$M/02-b.md" "CC-IN-W" Review_ok "Item 2 › 4/4 P" "N" "Sound" "2026-11-20 11:00"; mkw "$A/$M/03-c.md" "CC-OLD-W" Review_ok "Item 3 › 4/4 P" "N" "Sound" "2026-11-20 11:00"
mkw "$A/$M/04-d.md" "CC-NONE-W" Review_ok "Item 4 › 4/4 P" "N" "Sound" "2026-11-20 11:00"
sed -i "s/^Updated: 2026-11-20 11:00/Considered closed: $(ago 12)\nUpdated: 2026-11-20 11:00/" "$A/$M/02-b.md"; sed -i "s/^Updated: 2026-11-20 11:00/Considered closed: $(ago 73)\nUpdated: 2026-11-20 11:00/" "$A/$M/03-c.md"
cat > "$c/_docs/board.md" <<EOF
# Project board

## In progress

### Area: General

### 1 · t · feature · Implement · pointer p · updated x · $M/01-a.md

### 2 · t · feature · Review_ok · pointer p · updated x · $M/02-b.md

### 3 · t · feature · Review_ok · pointer p · updated x · $M/03-c.md

### 4 · t · feature · Review_ok · pointer p · updated x · $M/04-d.md
EOF
for br in "" 1; do
  lbl="fast date branch"; [ -n "$br" ] && lbl="forced fallback branch"
  o=$(A_SKILL_PORTABLE_FORCE=$br rr "/a:status" "$c" "$r")
  has "$o" OPEN-W && has "$o" "Considered closed (last 72 hours)" && has "$o" CC-IN-W && [ "$(pos "$o" OPEN-W)" -lt "$(pos "$o" "Considered closed (last 72 hours)")" ] && [ "$(pos "$o" "Considered closed (last 72 hours)")" -lt "$(pos "$o" CC-IN-W)" ] && ok "F19 R4 ($lbl): /a:status shows the in-window work in its own section below the open work" || bad "F19 status section $lbl" "$(cut1 "$o")"
  ! has "$o" CC-OLD-W && ! has "$o" CC-NONE-W && ok "F19 R4 ($lbl): /a:status hides a 73 h stamp and a Review_ok with no stamp" || bad "F19 status hidden $lbl" "$(cut1 "$o")"
done
o=$(rr "/a:status 2" "$c" "$r"); has "$o" "A Skill /a:status 2" && has "$o" "CC-IN-W" && has "$o" "Phase: Review_ok" && ok "F19: /a:status <n> still shows a work at Review_ok, as before" || bad "F19 status n" "$(cut1 "$o")"
echo "$pass passed, $fail failed"; [ "$fail" -eq 0 ]
