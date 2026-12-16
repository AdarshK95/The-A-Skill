#!/bin/bash
# portable-lint: finds the bash 4+ and GNU-only forms that break the A Skill's hooks on macOS (bash 3.2, BSD tools).
# Run: bash tests/portable-lint.sh [root folder]   Exit 0 and "portable-lint: OK" when none is found, else 1 and one line per site.
# A line may carry `# bash4 fast branch` (a branch that runs only on bash 4 and up) or `# portable-ok` (reason on the line).
# hooks/portable.sh is the one file that holds the fast and fallback forms; it is not scanned.
root=${1:-${0%/*}/..}
cd "$root" || { echo "portable-lint: cannot open $root"; exit 2; }
files=""
for f in hooks/*.sh hooks/hooks.json tests/mac-smoke.sh install.sh; do
  [ -f "$f" ] || continue
  case "$f" in hooks/portable.sh) continue;; esac
  files="$files $f"
done
[ -n "$files" ] || { echo "portable-lint: no files to scan"; exit 2; }
found=0
# scan <reason> <regex> [<keep-out regex>]: every non-comment line of the files that matches, unless it carries a marker
scan() {
  local out
  out=$(grep -n -E -e "$2" $files 2>/dev/null \
    | grep -v -E '^[^:]+:[0-9]+:[[:space:]]*#' \
    | grep -v -E '# (bash4 fast branch|portable-ok)' )
  [ -n "$3" ] && out=$(printf '%s\n' "$out" | grep -v -E -e "$3")
  if [ -n "$out" ]; then
    printf '%s\n' "$out" | while IFS= read -r l; do printf '%s: %s\n' "$1" "$(printf '%s' "$l" | cut -c1-150)"; done
    found=1
  fi
}
scan "case-changing expansion (bash 4+)" '\$\{[A-Za-z_][A-Za-z_0-9]*(\[[^]]*\])?(,,?|\^\^?)(\}|[^}]*\})'
scan "associative array (bash 4+)" '(declare|typeset|local) +-[a-zA-Z]*A[a-zA-Z]* '
scan "negative array index (bash 4.3+)" '\[-[0-9]+\]'
scan "printf time format (bash 4.2+) without a date fallback" '%\([^)]*\)T' '2>/dev/null *\|\|'
scan "timeout is not on a Mac: use a_timeout" '(^|[;&|(`]|[$][(]|then|do|else|=[^ ]+) *timeout +["$0-9]'
scan "chmod --reference is GNU only" 'chmod +--reference'
scan "mapfile or readarray (bash 4+)" '(^|[^A-Za-z_])(mapfile|readarray)( |$)'
scan "bash 4+ redirection or test" '[|&]&?>>|\|&|;;&|\[\[ +-v '
scan "namerefs or \${x@op} (bash 4+)" '(local|declare) +-n |\$\{[A-Za-z_]+@[QEPAa]\}'
scan "\$EPOCHREALTIME, \$EPOCHSECONDS or \$BASHPID (bash 5)" '\$\{?(EPOCHREALTIME|EPOCHSECONDS|BASHPID)'
scan "GNU-only tool option" '(sed +-i[^ ]* +[^ ]|stat +-c |date +-d |readlink +-f|grep +-[a-zA-Z]*P|sort +-[a-zA-Z]*V|xargs +-r)'
[ "$found" -eq 0 ] && { echo "portable-lint: OK ($(echo $files | wc -w | tr -d ' ') files)"; exit 0; }
exit 1
