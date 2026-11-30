#!/bin/bash
# tree-guard.sh snap|check <repo> <outdir> [reviewdir]
# Proves the review changed nothing outside its own folder. snap records git status plus content hashes of every
# tracked change and untracked file; check compares and prints SAME or CHANGED (exit 1). Not a git tree: NOT-GIT (exit 3).
LC_ALL=C; export LC_ALL
mode=$1; repo=${2:-.}; out=$3; rev=${4:-$out}
[ -n "$out" ] || { echo "usage: tree-guard.sh snap|check <repo> <outdir> [reviewdir]" >&2; exit 2; }
cd "$repo" 2>/dev/null || exit 2
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "NOT-GIT: cannot prove the tree is unchanged"; exit 3; }
mkdir -p "$out"
case $rev in /*|?:*) rev="";; esac   # an output folder outside the repo needs no exclusion
excl=(); [ -n "$rev" ] && excl=(":(exclude)$rev")
state() {
  git status --porcelain=v1 -uall -- . "${excl[@]}"
  git diff HEAD -- . "${excl[@]}" 2>/dev/null | sha1sum
  git ls-files -o --exclude-standard -z -- . "${excl[@]}" | xargs -0 sha1sum 2>/dev/null
}
case $mode in
  snap)  state > "$out/tree.snap"; echo "tree-guard: snapshot saved";;
  check) [ -f "$out/tree.snap" ] || { echo "NO-SNAPSHOT"; exit 3; }
         state > "$out/tree.now"
         if diff -q "$out/tree.snap" "$out/tree.now" >/dev/null; then echo SAME; rm -f "$out/tree.now"
         else echo CHANGED; diff "$out/tree.snap" "$out/tree.now" | head -20; exit 1; fi;;
  *) echo "usage: tree-guard.sh snap|check <repo> <outdir> [reviewdir]" >&2; exit 2;;
esac
