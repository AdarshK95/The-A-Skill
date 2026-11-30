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
[ "$fail" -eq 0 ] && echo "PASS" || echo "FAILED"
exit "$fail"
