#!/bin/bash
# DEVELOPMENT ONLY: for whoever edits this skill. Reports how much the working tree changed against a base
# (default HEAD): per changed file the words, characters and estimated tokens (characters / 4, the same
# estimate check_skill.sh uses) before and after, the change and how big it is; then the totals for what
# every session loads (always-on) and for each skill body. It reports, never fails, and is not run by any hook,
# not copied by install.ps1's method copy and not read by any skill, so it never reaches a session that uses the skill.
# Run: bash tests/size-delta.sh [base-ref]
root=$(cd "${0%/*}/.." && pwd); cd "$root" || exit 1
base=${1:-HEAD}
git rev-parse --verify -q "$base" >/dev/null || { echo "no such ref: $base"; exit 1; }
# measure <text on stdin> -> "words chars tokens"
m() { local t; t=$(cat; printf x); t=${t%x}; local c=${#t} w; w=$(printf '%s' "$t" | wc -w); echo "$w $c $((c/4))"; }
size() { # size <file> <before|after>
  if [ "$2" = before ]; then git show "$base:$1" 2>/dev/null | m; else [ -f "$1" ] && m < "$1" || echo "0 0 0"; fi; }
label() { # label <token delta> <before tokens>
  local d=${1#-} b=$2 pct=0; [ "$b" -gt 0 ] && pct=$((d*100/b))
  if [ "$d" -le 25 ]; then echo "trivial"; elif [ "$d" -le 100 ]; then echo "small"; elif [ "$d" -le 300 ]; then echo "medium"; else echo "large"; fi
}
scope='^(skills/.*\.md|hooks/(session|turn|answer-check|context-gate|monitor)\.md|templates/.*\.md|README\.md)$'
files=$( { git diff --name-only "$base" -- .; git ls-files --others --exclude-standard; } | sort -u | grep -E "$scope")
[ -n "$files" ] || { echo "no changed skill files against $base"; exit 0; }
printf '%-42s %17s %19s %15s  %s\n' file "words b>a" "chars b>a" "tokens b>a (±)" size
tw0=0; tw1=0; tt0=0; tt1=0; al0=0; al1=0
while IFS= read -r f; do
  read -r w0 c0 t0 <<< "$(size "$f" before)"; read -r w1 c1 t1 <<< "$(size "$f" after)"
  d=$((t1-t0)); pct="new"; [ "$t0" -gt 0 ] && pct="$((d*100/t0))%"
  printf '%-42s %7s>%-7s %8s>%-8s %6s>%-6s %+5d %5s  %s\n' "$f" "$w0" "$w1" "$c0" "$c1" "$t0" "$t1" "$d" "$pct" "$(label "$d" "$t0")"
  tw0=$((tw0+w0)); tw1=$((tw1+w1)); tt0=$((tt0+t0)); tt1=$((tt1+t1))
  case "$f" in hooks/session.md|hooks/turn.md|hooks/plan.md) al0=$((al0+t0)); al1=$((al1+t1));; esac
done <<< "$files"
echo
printf 'TOTAL changed files: words %s>%s (%+d), tokens %s>%s (%+d)\n' "$tw0" "$tw1" $((tw1-tw0)) "$tt0" "$tt1" $((tt1-tt0))
if [ "$al0" != "$al1" ]; then printf 'ALWAYS-ON (session.md + turn.md + plan.md, paid on every message; plan.md on typed ones only): tokens %s>%s (%+d)\n' "$al0" "$al1" $((al1-al0)); else echo "ALWAYS-ON (session.md + turn.md + plan.md): unchanged"; fi
echo "Guide: trivial <=25 tokens, small <=100, medium <=300, large >300 (per file). A small change should land trivial or small."
