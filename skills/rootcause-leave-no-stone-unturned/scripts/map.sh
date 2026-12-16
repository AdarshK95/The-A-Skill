#!/bin/bash
# map.sh <repo> [outdir] [--scope <path>]... [--exclude <regex>] [--focus "<words>"]
# Deterministic project map: no model, no network. Bash, git, grep, awk; optional tools only if on PATH.
# --scope (repeatable) keeps only files under that folder or equal to that file; --exclude drops paths matching the regex;
# --focus ranks components by how often the words appear in their paths and contents (a hint, not proof).
# Writes <outdir>/MAP.md (the one page to read), rank.tsv, hotspots.tsv, edges.tsv, files.txt, signals/*. Never touches the repo.
LC_ALL=C; export LC_ALL
repo=${1:-.}; out=${2:-}
shift $(( $# < 2 ? $# : 2 ))
scopes=(); excl=""; focus=""
while [ $# -gt 0 ]; do
  case $1 in
    --scope)   [ $# -ge 2 ] || { echo "map.sh: --scope needs a path" >&2; exit 2; }; s=${2#./}; s=${s%/}; [ -z "$s" ] || [ "$s" = . ] || scopes+=("$s"); shift 2;;
    --exclude) [ $# -ge 2 ] || { echo "map.sh: --exclude needs a regex" >&2; exit 2; }; excl=$2; shift 2;;
    --focus)   [ $# -ge 2 ] || { echo "map.sh: --focus needs words" >&2; exit 2; }; focus=$2; shift 2;;
    *) echo "map.sh: unknown option: $1" >&2; exit 2;;
  esac
done
cd "$repo" 2>/dev/null || { echo "map.sh: no such folder: $repo" >&2; exit 2; }
repo=$(pwd)
for s in "${scopes[@]}"; do [ -e "$s" ] || { echo "map.sh: scope not found in the repository: $s" >&2; exit 2; }; done
[ -n "$out" ] || out="$repo/_docs/review/map"
case $out in /*|?:*) ;; *) out="$repo/$out";; esac
mkdir -p "$out/signals" || exit 2
have() { command -v "$1" >/dev/null 2>&1; }
TAB=$(printf '\t')

# 1. files: tracked files (git) or a plain walk; generated, vendored and binary paths dropped
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then isgit=1; else isgit=0; fi
if [ "$isgit" = 1 ]; then git ls-files -co --exclude-standard; else find . -type f -not -path './.git/*' | sed 's|^\./||'; fi | grep -v '^_docs/review/' > "$out/files.txt"
if [ ${#scopes[@]} -gt 0 ]; then
  : > "$out/scope.tmp"
  for s in "${scopes[@]}"; do awk -v s="$s" '$0==s || index($0, s "/")==1' "$out/files.txt" >> "$out/scope.tmp"; done
  sort -u "$out/scope.tmp" > "$out/files.txt"; rm -f "$out/scope.tmp"
fi
if [ -n "$excl" ]; then grep -Ev -- "$excl" "$out/files.txt" > "$out/files.tmp"; mv "$out/files.tmp" "$out/files.txt"; fi
[ -s "$out/files.txt" ] || { echo "map.sh: scope and exclude left no files to map" >&2; exit 3; }
grep -Ev '(^|/)(node_modules|vendor|dist|build|target|out|\.venv|venv|__pycache__|\.next|coverage|\.git)/|\.(min\.js|map|lock|svg|png|jpe?g|gif|ico|pdf|woff2?|ttf|eot|zip|gz|jar|class|pyc|exe|dll|so|bin)$|(^|/)(package-lock\.json|yarn\.lock|pnpm-lock\.yaml|go\.sum|Cargo\.lock|poetry\.lock)$' "$out/files.txt" > "$out/src.txt"
nfiles=$(wc -l < "$out/src.txt")

# 2. lines per file, churn per file (12 months of git history)
tr '\n' '\0' < "$out/src.txt" | xargs -0 wc -l 2>/dev/null | grep -v ' total$' | awk '{n=$1; $1=""; sub(/^ /,""); print n "\t" $0}' > "$out/loc.tsv"
: > "$out/churn.tsv"
if [ "$isgit" = 1 ]; then
  git log --since="12 months ago" --name-only --format= 2>/dev/null | grep -v '^$' | sort | uniq -c | awk '{c=$1; $1=""; sub(/^ /,""); print c "\t" $0}' > "$out/churn.tsv"
fi

# 3. components: first folder; second folder under src, packages, apps, services and the like
cat > "$out/comp.awk" <<'AWK'
function comp0(p,   a, n) { n = split(p, a, "/"); if (n == 1) return "(root)"
  if (a[1] ~ /^(src|packages|apps|services|libs|lib|modules|cmd|internal|pkg|plugins|crates|projects)$/ && n >= 3) return a[1] "/" a[2]
  return a[1] }
# with one scope folder (pre = "folder/"), components are named below that folder
function comp(p,   c) { if (pre == "") return comp0(p)
  c = comp0(substr(p, length(pre) + 1)); if (c == "(root)") return substr(pre, 1, length(pre) - 1) " (top level)"
  return pre c }
function istest(p) { return (p ~ /(^|\/)(tests?|__tests__|spec|specs)\// || p ~ /[._-](test|spec)\.[a-z]+$/ || p ~ /_test\.[a-z]+$/) }
FILENAME == ARGV[1] { loc[$2] = $1; next }
{ ch[$2] = $1 }
END {
  for (p in loc) { c = comp(p); f[c]++; l[c] += loc[p]; if (istest(p)) t[c]++; x[c] += ch[p]
    print c "\t" p > fc
    if (!istest(p)) print ch[p] * loc[p] "\t" ch[p] + 0 "\t" loc[p] "\t" p > hs }
  for (c in f) print c "\t" f[c] "\t" l[c] "\t" t[c] + 0 "\t" x[c] + 0
}
AWK
: > "$out/filecomp.tsv"; : > "$out/hotspots.raw"
pre=""; if [ ${#scopes[@]} -eq 1 ] && [ -d "${scopes[0]}" ]; then pre="${scopes[0]}/"; fi
awk -F'\t' -v pre="$pre" -v fc="$out/filecomp.tsv" -v hs="$out/hotspots.raw" -f "$out/comp.awk" "$out/loc.tsv" "$out/churn.tsv" > "$out/components.tsv"
sort -t"$TAB" -k1,1nr "$out/hotspots.raw" | awk -F'\t' '$1>0' | head -15 > "$out/hotspots.tsv"
rm -f "$out/hotspots.raw" "$out/comp.awk"

# 4. edges: textual hints only (an import line that names another component's folder); skipped above 60 components
: > "$out/edges.tsv"
ncomp=$(wc -l < "$out/components.tsv")
if [ "$ncomp" -le 60 ]; then
  GENERIC=' src lib libs test tests docs doc utils util common core app main index types config scripts templates hooks (root) '
  while IFS="$TAB" read -r c _; do
    awk -F'\t' -v c="$c" '$1==c{print $2}' "$out/filecomp.tsv" | grep -E '\.(js|jsx|ts|tsx|mjs|cjs|py|go|java|kt|rb|rs|c|cc|cpp|h|hpp|cs|php|swift|sh|ps1)$' | tr '\n' '\0' \
      | xargs -0 grep -hE '(^|[[:space:]])(import|from|require|use|include|using|source)[[:space:](]|require\(|import\(|^#include|^\. ' 2>/dev/null > "$out/imp.tmp"
    [ -s "$out/imp.tmp" ] || continue
    while IFS="$TAB" read -r d _; do
      [ "$d" = "$c" ] && continue
      n=${d##*/}; [ ${#n} -ge 3 ] || continue
      case "$GENERIC" in *" $n "*) continue;; esac
      grep -qiw -- "$n" "$out/imp.tmp" && printf '%s\t%s\n' "$c" "$d" >> "$out/edges.tsv"
    done < "$out/components.tsv"
  done < "$out/components.tsv"
  rm -f "$out/imp.tmp"
fi

# 4b. focus: the user's words (3+ letters) counted in each file's path (3 per hit) and content (1 per line), summed per component
: > "$out/focuscomp.tsv"; hasfocus=0
if [ -n "$focus" ]; then
  fre=""; for w in $focus; do w=${w//[^A-Za-z0-9_]/}; [ ${#w} -ge 3 ] && fre="$fre|$w"; done; fre=${fre#|}   # letters, digits, underscore only: no regex or option injection
  if [ -n "$fre" ]; then   # one ERE: several -e with -i aborts GNU grep 3.0 on Git Bash
    hasfocus=1
    { grep -Ei -- "$fre" "$out/src.txt" | awk '{print 3 "\t" $0}'
      tr '\n' '\0' < "$out/src.txt" | xargs -0 grep -HciE -- "$fre" 2>/dev/null | awk -F: '{n=$NF; if (n>0) {sub(/:[0-9]+$/,""); print n "\t" $0}}'
    } | awk -F'\t' 'FILENAME==ARGV[1]{c[$2]=$1; next} {h[c[$2]]+=$1} END{for (k in h) print k "\t" h[k]}' "$out/filecomp.tsv" - > "$out/focuscomp.tsv"
  fi
fi

# 5. rank: churn x fan-in x size, doubled when the component has no test file. Higher = look first.
# With a focus, components whose paths or contents mention it come first (risk x hits), then the rest by risk.
awk -F'\t' -v hf="$hasfocus" 'FILENAME==ARGV[1]{fi[$2]++; fo[$1]++; next} FILENAME==ARGV[2]{fh[$1]=$2; next}
{r=(1+$5)*(1+fi[$1])*sqrt($3+1)*($4==0?2:1); if (hf && fh[$1]>0) r=r*(1+fh[$1])+1000000000
 printf "%.0f\t%s\t%d\t%d\t%d\t%d\t%d\t%d\t%d\n", r, $1, $2, $3, $4, $5, fi[$1], fo[$1], fh[$1]}' "$out/edges.tsv" "$out/focuscomp.tsv" "$out/components.tsv" | sort -t"$TAB" -k1,1nr > "$out/rank.tsv"

# 6. optional local tools: only if installed; never installed, never networked here
tools=""; T=""; have timeout && T="timeout 300"
for t in scc ast-grep jscpd lizard gitleaks ctags osv-scanner ruff knip madge; do if have "$t"; then tools="$tools $t+"; else tools="$tools $t-"; fi; done
if have jscpd; then $T jscpd . --silent --reporters json --output "$out/signals/jscpd" --ignore "**/node_modules/**,**/vendor/**,**/dist/**,**/_docs/review/**" >/dev/null 2>&1 || true; fi
if have lizard; then $T lizard . --csv -x "*/node_modules/*" -x "*/vendor/*" -x "*/_docs/review/*" > "$out/signals/lizard.csv" 2>/dev/null || true; fi
if have gitleaks; then
  $T gitleaks detect --no-git --source . --redact --report-format json --report-path "$out/signals/gitleaks.json" >/dev/null 2>&1 \
    || $T gitleaks dir . --redact --report-format json --report-path "$out/signals/gitleaks.json" >/dev/null 2>&1 || true
fi

# 7. MAP.md
{
echo "# Project map (generated by map.sh, deterministic; edges are textual hints, not proof)"
echo
echo "Contents: Facts · Languages · Manifests and docs · Components ranked · Hotspots · Edges · Tools"
echo
echo "## Facts"
commits=n/a; [ "$isgit" = 1 ] && commits=$(git rev-list --count --since='12 months ago' HEAD 2>/dev/null || echo n/a)
echo "- Repo: $repo · files considered: $nfiles · git: $([ "$isgit" = 1 ] && echo yes || echo no) · commits in 12 months: $commits"
echo "- Components: $ncomp · test files: $(grep -Ec '(^|/)(tests?|__tests__|spec|specs)/|[._-](test|spec)\.[a-z]+$' "$out/src.txt")"
echo "- Scope: ${scopes[*]:-whole repository}${excl:+ · excluded: $excl} · Focus: ${focus:-none}"
echo
echo "## Languages (files by extension, top 10)"
sed -n 's/.*\.\([A-Za-z0-9]*\)$/\1/p' "$out/src.txt" | sort | uniq -c | sort -rn | head -10 | awk '{printf "- %s: %s\n", $2, $1}'
echo
echo "## Manifests and docs"
grep -E '(^|/)(package\.json|pyproject\.toml|setup\.py|requirements\.txt|go\.mod|pom\.xml|build\.gradle|Cargo\.toml|Gemfile|composer\.json|Dockerfile|docker-compose\.ya?ml|Makefile|Jenkinsfile|\.gitlab-ci\.yml|README(\.md)?|CHANGELOG\.md|constitution\.md|AGENTS\.md|CLAUDE\.md)$|\.github/workflows/|\.tf$' "$out/src.txt" | head -40 | sed 's/^/- /'
grep -Ei '(^|/)(docs?|adr|adrs|decisions)/' "$out/src.txt" | head -15 | sed 's/^/- /'
echo
echo "## Components ranked (risk = churn x fan-in x size, doubled with no tests)"
echo "| # | component | files | loc | test files | churn 12m | fan-in | fan-out | focus hits |"
echo "| --- | --- | --- | --- | --- | --- | --- | --- | --- |"
head -40 "$out/rank.tsv" | awk -F'\t' '{printf "| %d | %s | %s | %s | %s | %s | %s | %s | %s |\n", NR, $2,$3,$4,$5,$6,$7,$8,$9}'
echo
echo "## Hotspots (churn x size, non-test files)"
awk -F'\t' '{printf "- %s (churn %s, %s lines)\n", $4,$2,$3}' "$out/hotspots.tsv"
echo
echo "## Edges (from -> to)"
sort -u "$out/edges.tsv" | head -80 | awk -F'\t' '{printf "- %s -> %s\n",$1,$2}'
echo
echo "## Tools (+ available, - missing)"
echo "-$tools"
ls "$out/signals" 2>/dev/null | sed 's/^/- signal: signals\//'
} > "$out/MAP.md"
echo "map.sh: wrote $out/MAP.md ($nfiles files, $ncomp components)"
