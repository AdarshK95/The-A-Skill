#!/bin/bash
# Guard for The A Skill. Bash and grep only (no Python, no Node).
# Run: bash tests/check_skill.sh [plugin-root]        exit 0 = pass, 1 = fail
# Checks (these fail the run):
#   1. every skills/*/SKILL.md has well-formed frontmatter: name equals the folder, a one-line description,
#      and the description is within Claude Code's documented 1,536-character listing cap
#      (code.claude.com/docs/en/skills: description + when_to_use are truncated at 1,536 characters).
#   2. the load-bearing sentences are still there (PINNED below): a reword cannot silently drop them.
#   3. (report only) non-ASCII characters in hook text files are listed: session.md and turn.md are frozen and carry some.
# Reports (these never fail the run): sizes in bytes, characters and an estimate of tokens (characters / 4).
# There is NO size cap here. The docs say that after compaction Claude Code keeps the first 5,000 tokens of each
# invoked skill; the report shows each skill against that figure as information only.
LC_ALL=C.UTF-8; export LC_ALL
root=${1:-$(cd "$(dirname "$0")/.." && pwd)}
fail=0
bad() { printf 'FAIL  %s\n' "$1"; fail=1; }

# ---- 1. frontmatter
for f in "$root"/skills/*/SKILL.md; do
  d=$(basename "$(dirname "$f")"); rel="skills/$d/SKILL.md"
  [ "$(sed -n '1p' "$f")" = "---" ] || { bad "$rel: first line is not ---"; continue; }
  end=$(sed -n '2,20p' "$f" | grep -n '^---$' | head -1 | cut -d: -f1)
  [ -n "$end" ] || { bad "$rel: frontmatter is not closed within 20 lines"; continue; }
  fm=$(sed -n "2,$((end))p" "$f")
  nm=$(printf '%s\n' "$fm" | sed -n 's/^name: *//p' | head -1)
  [ "$nm" = "$d" ] || bad "$rel: name '$nm' does not equal the folder '$d'"
  desc=$(printf '%s\n' "$fm" | sed -n 's/^description: *//p' | head -1)
  [ -n "$desc" ] || { bad "$rel: no one-line description"; continue; }
  wtu=$(printf '%s\n' "$fm" | sed -n 's/^when_to_use: *//p' | head -1)
  n=$(( ${#desc} + ${#wtu} ))
  [ "$n" -le 1536 ] || bad "$rel: description (+ when_to_use) is $n characters, over the documented 1,536 cap"
done

# ---- 1b. the whole-project review skill is dormant: user-typed only, never model-invoked, one skill with internal phases
rv="$root/skills/rootcause-leave-no-stone-unturned"
if [ -d "$rv" ]; then
  f="$rv/SKILL.md"; rel="skills/rootcause-leave-no-stone-unturned/SKILL.md"
  sed -n '2,12p' "$f" | grep -qx 'disable-model-invocation: true' || bad "$rel: disable-model-invocation: true is missing (the review skill must stay dormant)"
  grep -qF 'Never run unless the user typed this command.' "$f" || bad "$rel: dormancy sentence missing"
  grep -qF 'Every run ends in a hard stop; never fix, plan or build' "$f" || bad "$rel: hard-stop sentence missing"
  grep -qF 'Read-only on the project' "$f" || bad "$rel: read-only rule missing"
  for p in 1-map 2-cards 3-hunt 4-verify-report 5-emit-docs; do
    [ -f "$rv/phases/$p.md" ] || bad "skills/rootcause-leave-no-stone-unturned/phases/$p.md is missing"
    grep -qF "$p.md" "$f" || bad "$rel does not point to phases/$p.md"
  done
  for r in rubric.md scripts/map.sh scripts/tree-guard.sh; do [ -f "$rv/$r" ] || bad "skills/rootcause-leave-no-stone-unturned/$r is missing"; done
  for t in review-card review-report; do [ -f "$root/templates/$t.md" ] || bad "templates/$t.md is missing"; done
fi
for f in "$root"/skills/*/SKILL.md "$root"/hooks/*.md "$root"/hooks/hooks.json; do
  case "$f" in */rootcause-leave-no-stone-unturned/*) continue;; esac
  grep -qF 'Skill(rootcause-leave-no-stone-unturned' "$f" 2>/dev/null && bad "$f invokes the review skill (it runs only when the user types it)"
done

# ---- 2. pinned sentences: file|exact text (fixed string)
pins=$(cat <<'PINS'
hooks/session.md|Every skill ends in a hard stop.
hooks/session.md|Never start the next stage yourself
hooks/session.md|Never cut: validation at trust boundaries, handling of data loss, security, privacy, accessibility, compatibility
hooks/session.md|Never call work done without a check that fails when the work is wrong
hooks/session.md|Never print a secret
skills/build/SKILL.md|A plan being ready is never a go.
skills/review/SKILL.md|- Identity:
skills/review/SKILL.md|- Evidence:
skills/review/SKILL.md|- Completion:
skills/review/SKILL.md|- Authority:
skills/review/SKILL.md|- Sequence:
skills/review/SKILL.md|Missing evidence is never a Pass.
skills/review/SKILL.md|Never lower a finding's severity.
skills/build-review/SKILL.md|1. Identity:
skills/build-review/SKILL.md|2. Evidence:
skills/build-review/SKILL.md|3. Completion:
skills/build-review/SKILL.md|4. Authority:
skills/build-review/SKILL.md|5. Sequence:
skills/build-review/SKILL.md|Missing evidence is never a Pass.
skills/build-review/SKILL.md|Never lower a finding's severity.
PINS
)
while IFS='|' read -r file text; do
  [ -n "$file" ] || continue
  grep -qF -- "$text" "$root/$file" 2>/dev/null || bad "pinned sentence missing from $file: $text"
done <<< "$pins"
# pins added by the J-121 hardening pass (only checked once the sentence exists in the shipped tree)
pins2=$(cat <<'PINS'
skills/review/SKILL.md|did not review
skills/build-review/SKILL.md|did not review
skills/verify/SKILL.md|not proven
skills/rootcause/SKILL.md|repeatable check that fails now
skills/docs/SKILL.md|A truncated read does not count
skills/build/SKILL.md|Baseline:
PINS
)
while IFS='|' read -r file text; do
  [ -n "$file" ] || continue
  grep -qF -- "$text" "$root/$file" 2>/dev/null || bad "J-121 sentence missing from $file: $text"
done <<< "$pins2"

# pins added by feature 3 (the lessons from the Cognee comparison): each rule that was added to a skill file
pins3=$(cat <<'PINS'
skills/plan/SKILL.md|Count first.
skills/plan/SKILL.md|Ship-first
skills/plan/SKILL.md|Neighbour read:
skills/plan/SKILL.md|the tool's own commands
skills/rootcause/SKILL.md|The tool's own evidence first.
skills/rootcause/SKILL.md|lite lane (session rules, ROUTE)
skills/breakdown/SKILL.md|one Item per goal
skills/breakdown/SKILL.md|becomes an Item in that plan
skills/plan/SKILL.md|Diagnose <goal>
skills/build/SKILL.md|At the approval gate
skills/build/SKILL.md|the build review runs then
skills/build/SKILL.md|repeat of a check that already passed
skills/docs/SKILL.md|share it with a CONFIRMED cause
skills/plan/SKILL.md|and its Items heading says Fix first
skills/plan/SKILL.md|has Fix first in its Items heading
skills/build/SKILL.md|Fix first
skills/build/SKILL.md|the Items headings
skills/build/SKILL.md|does not lift it, also after a /clear
skills/build/SKILL.md|Nothing is committed or pushed at the gate
skills/build/SKILL.md|If you decline, narrow or drop any part of what was asked
skills/build/SKILL.md|never the build review, the security check, the fresh reviewer
skills/plan/SKILL.md|never into separate plans
skills/plan/SKILL.md|Fix gate
skills/build/SKILL.md|Fix gate
skills/docs/SKILL.md|are Items of this feature
skills/build/SKILL.md|Never add a restriction, refusal or exclusion
skills/build/SKILL.md|The checks stop at the plan.
skills/build/SKILL.md|re-runs the plan's checks that cover it
skills/build-review/SKILL.md|does not limit this review
skills/build-review/SKILL.md|withheld, reinterpreted
skills/verify/SKILL.md|does not limit this check
skills/review/SKILL.md|beyond what a Done line needs
skills/plan/SKILL.md|none is added for comfort
skills/docs/SKILL.md|is not a cause
templates/failure-incident.md|not "a mistake"
skills/review/SKILL.md|Neighbour read
skills/docs/SKILL.md|Live state is never read from a record
skills/plan/SKILL.md|Live facts (read at use, never stored)
skills/build/SKILL.md|run every Live facts command again
skills/prepare-clear/SKILL.md|No live value
hooks/start.sh|is history
skills/review/SKILL.md|a fact about a running system is cited from a read taken in this round
skills/docs/SKILL.md|Area and Symptom lines
skills/docs/SKILL.md|the recording stage adds this one to the pattern
skills/rootcause/SKILL.md|the pattern the incident joins
skills/review/SKILL.md|the pattern the incident joins
skills/build-review/SKILL.md|the pattern the incident joins
skills/close/SKILL.md|already merged into a pattern
skills/build-review/SKILL.md|Phase: Review_ok, Next: /a:verify
skills/build-review/SKILL.md|Phase: pending_realign
skills/build/SKILL.md|pending_realign
skills/build/SKILL.md|added as new numbered steps at the end of the item
skills/verify/SKILL.md|only at Phase Review_ok
skills/verify/SKILL.md|stays Review_ok with the gap listed
skills/close/SKILL.md|Phase is Review_ok
skills/docs/SKILL.md|pending_realign: waits for the user's yes
skills/docs/SKILL.md|Review_ok: built and reviewed
PINS
)
while IFS='|' read -r file text; do
  [ -n "$file" ] || continue
  grep -qF -- "$text" "$root/$file" 2>/dev/null || bad "feature 3 sentence missing from $file: $text"
done <<< "$pins3"
# feature 6: the old phase names are gone (only the two legacy lines in hooks/start.sh may name them)
if grep -rnE "Phase[: ]+[^.]{0,80}(Realign|Verified)|Realign, Verified|Realign or Verified|Realign\*\)|Verified\*\)" "$root/skills" "$root/hooks" "$root/README.md" "$root/templates" 2>/dev/null | grep -vE "hooks/start\.sh:[0-9]+: +Realign\*\|Verified\*\)" | grep -q .; then bad "feature 6: an old phase name (Realign or Verified as a Phase) is still in skills, hooks, templates or README"; fi

# ---- report (never fails)
for f in "$root"/hooks/*.md; do
  [ -f "$f" ] || continue
  n=$(LC_ALL=C grep -o '[^ -~	]' "$f" | wc -l)
  [ "$n" -gt 0 ] && echo "note  hooks/$(basename "$f"): $n non-ASCII bytes (frozen file; can be garbled on some shells)"
done
echo "sizes (bytes / characters / est. tokens at 4 characters each):"
tot_on=0
for f in hooks/session.md hooks/turn.md; do
  b=$(wc -c < "$root/$f"); c=$(wc -m < "$root/$f"); echo "  always-on  $f: $b B, $c chars, ~$((c/4)) tokens"; tot_on=$((tot_on+c))
done
echo "  always-on total per session start: $tot_on chars (turn.md repeats every message)"
for f in "$root"/skills/*/SKILL.md; do
  d=$(basename "$(dirname "$f")"); b=$(wc -c < "$f"); c=$(wc -m < "$f"); t=$((c/4))
  note=""; [ "$t" -gt 5000 ] && note="  (over the documented 5,000-token post-compaction keep: info only)"
  printf '  skill      %-14s %6s B %6s chars ~%5s tokens%s\n' "$d" "$b" "$c" "$t" "$note"
done
# ---- 4. the fixtures added by feature 3 run beside the guard (a missing file fails visibly)
for t in start-fixtures statusline-fixtures; do
  if [ -f "$root/tests/$t.sh" ]; then
    o=$(bash "$root/tests/$t.sh" 2>&1) || { printf '%s\n' "$o" | grep -E 'FAIL|passed'; bad "tests/$t.sh failed"; }
  else bad "tests/$t.sh is missing"; fi
done
# ---- 5. hooks/hooks.json is well formed and every script it runs exists (feature 5). A broken hooks.json switches off
# every hook at once, and no fixture would notice: they call the scripts directly. Bash only (this file's rule), so it
# is a structure check, not a full JSON parse: strings closed, brackets balanced and matched, no comma before a closing
# bracket, no two values without a comma between them.
hj_check() {
  local t c prev="" str=0 esc=0 stack="" i n
  t=$(cat "$1"); n=${#t}
  for ((i=0; i<n; i++)); do
    c=${t:i:1}
    if [ "$str" = 1 ]; then
      if [ "$esc" = 1 ]; then esc=0; elif [ "$c" = '\' ]; then esc=1; elif [ "$c" = '"' ]; then str=0; prev='"'; fi
      continue
    fi
    case "$c" in
      ' '|$'\t'|$'\n'|$'\r') continue;;
      '"') case "$prev" in '"'|'}'|']'|[0-9a-z]) echo "two values without a comma at character $i"; return 1;; esac; str=1;;
      '{'|'[') case "$prev" in '"'|'}'|']'|[0-9a-z]) echo "two values without a comma at character $i"; return 1;; esac; stack="$stack$c";;
      '}'|']')
        [ "$prev" = ',' ] && { echo "a comma before $c at character $i"; return 1; }
        case "${stack: -1}$c" in '{}'|'[]') stack=${stack%?};; *) echo "unmatched $c at character $i"; return 1;; esac;;
    esac
    prev=$c
  done
  [ "$str" = 0 ] || { echo "a string is not closed"; return 1; }
  [ -z "$stack" ] || { echo "unclosed $stack"; return 1; }
  return 0
}
hj="$root/hooks/hooks.json"
if [ -f "$hj" ]; then
  r=$(hj_check "$hj") || bad "hooks/hooks.json is not well formed: $r"
  for s in $(grep -o 'hooks/[A-Za-z0-9_.-]*\.sh' "$hj" | sort -u); do [ -f "$root/$s" ] || bad "hooks/hooks.json runs $s, which does not exist"; done
else bad "hooks/hooks.json is missing"; fi

[ "$fail" -eq 0 ] && echo "PASS" || echo "FAILED"
exit "$fail"
