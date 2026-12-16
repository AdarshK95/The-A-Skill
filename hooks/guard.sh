#!/bin/bash
# PreToolUse (Bash, PowerShell, Monitor): asks before a destructive command, using the patterns in guard-patterns.txt.
# Prints one line whenever a pattern matched: "asked before ..." with Claude Code's permission prompt, or "let through
# ...: scratch path". A command that matches nothing prints nothing. Best effort, not a security boundary: a command
# built at run time, or in a shell form the splitter does not know, passes. Bash builtins only (a program started per
# call is slow on Windows).
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' in
here="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks"; here=${here//\\//}
. "$here/learn-lib.sh"
pf="${GUARD_PATTERNS:-$here/guard-patterns.txt}"

say() { learn_esc "The A Skill guard: $1"; printf '{"systemMessage":"%s"}' "$REPLY"; exit 0; }
ask() {
  learn_esc "The A Skill guard: asked before $1 ($2)"; local m=$REPLY
  learn_esc "The A Skill guard: $2"
  printf '{"systemMessage":"%s","hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"%s"}}' "$m" "$REPLY"
  exit 0
}

# scratch <path>: true when deleting it loses nothing: temp folders, caches, build output. A path with .. never is.
scratch() {
  [[ $1 == *..* || -z $1 ]] && return 1
  path_norm "$1"; local p=${REPLY,,} t
  # a temp folder's contents, never the folder itself
  case "$p" in /tmp/*|/var/tmp/*|*/appdata/local/temp/*) return 0;; esac
  path_norm "$HOME/.cache"; t=${REPLY,,}; [[ $p == "$t" || $p == "$t"/* ]] && return 0
  if [ -n "$TMPDIR" ]; then path_norm "$TMPDIR"; t=${REPLY,,}; [[ -n $t && $p == "$t"/* ]] && return 0; fi
  case "/$p/" in */node_modules/*|*/dist/*|*/build/*|*/.next/*|*/.venv/*|*/__pycache__/*) return 0;; esac
  return 1
}

# outside <path>: true when the path is absolute (or ~) and not inside the session folder, or relative and climbs out (..)
outside() {
  case "$1" in /*|~*|[a-zA-Z]:*) ;; ../*|..|..\\*) return 0;; *) return 1;; esac
  path_norm "$1"; local p=${REPLY,,}
  [[ -n $cwdn && ( $p == "$cwdn" || $p == "$cwdn"/* ) ]] && return 1
  return 0
}

case "$in" in *'"tool_input"'*) ;; *) say "could not read the command; not checked";; esac
ti=${in#*\"tool_input\"}
if ! json_str "$ti" command; then
  # a Monitor on a WebSocket runs no shell command: nothing to check
  json_str "$in" tool_name && [ "$REPLY" = Monitor ] && [[ $ti == *'"ws"'* ]] && exit 0
  say "could not read the command; not checked"
fi
cmd=$REPLY
[ -n "${cmd// /}" ] || exit 0
[ -f "$pf" ] || say "guard patterns missing ($pf); not checked"
cwdn=""; if json_str "$in" cwd; then path_norm "$REPLY"; cwdn=${REPLY,,}; fi
show=${cmd//$'\n'/ }; show=${show//$'\r'/}; [ "${#show}" -gt 80 ] && show="${show:0:77}..."

# the patterns, read once
P=(); while IFS= read -r l; do l=${l%$'\r'}; case "$l" in ''|\#*) continue;; esac; P+=("$l"); done < "$pf"

let_through=""
# check <segment text>: asks (and exits) on the first pattern that matches; notes a scratch-only delete
check() {
  local seg=$1 w=() first i j k pat kind cs progs need any why words lw low ok a p found
  read -ra w <<< "$seg"
  # drop shell keywords, wrappers (with their own options) and VAR=value words
  while [ "${#w[@]}" -gt 0 ]; do
    case "${w[0],,}" in
      if|then|elif|else|fi|do|done|while|until|'!'|eval|%|foreach-object|where-object|'?'|try|finally|begin|process|end)
        w=("${w[@]:1}");;
      sudo) w=("${w[@]:1}")
        while [[ ${#w[@]} -gt 0 && ${w[0]} == -* ]]; do
          case "${w[0]}" in -u|-g|-h|-p|-C|-D|-R|-T|-U|-r|-t) w=("${w[@]:2}");; *) w=("${w[@]:1}");; esac
        done;;
      xargs) w=("${w[@]:1}")
        while [[ ${#w[@]} -gt 0 && ${w[0]} == -* ]]; do
          case "${w[0]}" in -I|-n|-L|-P|-d|-E|-s|-a) w=("${w[@]:2}");; *) w=("${w[@]:1}");; esac
        done;;
      timeout) w=("${w[@]:1}")
        while [[ ${#w[@]} -gt 0 && ${w[0]} == -* ]]; do
          case "${w[0]}" in -k|-s) w=("${w[@]:2}");; *) w=("${w[@]:1}");; esac
        done
        w=("${w[@]:1}");;
      nice) w=("${w[@]:1}")
        while [[ ${#w[@]} -gt 0 && ${w[0]} == -* ]]; do
          case "${w[0]}" in -n) w=("${w[@]:2}");; *) w=("${w[@]:1}");; esac
        done;;
      env|time) w=("${w[@]:1}")
        while [[ ${#w[@]} -gt 0 && ${w[0]} == -* ]]; do
          case "${w[0]}" in -u|-C|-S|-f|-o) w=("${w[@]:2}");; *) w=("${w[@]:1}");; esac
        done;;
      nohup|exec|command|builtin|npx|bunx) w=("${w[@]:1}");;
      *=*) [[ ${w[0]} == -* ]] && break; w=("${w[@]:1}");;
      *) break;;
    esac
  done
  [ "${#w[@]}" -gt 0 ] || return 0
  first=${w[0]//\\//}; first=${first##*/}; first=${first,,}; first=${first%.exe}
  # a nested shell: check what it runs as its own command
  case "$first" in bash|sh|zsh|dash|pwsh|powershell|cmd)
    for ((i=1; i<${#w[@]}; i++)); do
      case "${w[i],,}" in -c|-command|/c|/k) check "${w[*]:i+1}"; break;; esac
      if [[ $first == bash || $first == sh || $first == zsh || $first == dash ]] && [[ ${w[i]} == -[a-zA-Z]*c ]]; then check "${w[*]:i+1}"; break; fi
    done;;
  # find runs a command for each file: check what -exec, -execdir, -ok and -okdir run
  find)
    for ((i=1; i<${#w[@]}; i++)); do
      case "${w[i]}" in -exec|-execdir|-ok|-okdir) check "${w[*]:i+1}"; break;; esac
    done;;
  esac
  low=${seg,,}
  # a redirect into .a/project.md
  if [[ $seg == *">"* ]]; then
    k=${low##*>}
    [[ $k == *".a/project.md"* || $k == *'.a\project.md'* ]] && ask "$show" "writes .a/project.md"
  fi
  for l in "${P[@]}"; do
    IFS='|' read -r kind cs progs need any why <<< "$l"
    if [ "$kind" = text ]; then
      # shellcheck disable=SC2053
      if [[ $low == $progs ]] && ! [[ $need != - && $low == $need ]]; then ask "$show" "$why"; fi
      continue
    fi
    found=0; IFS=',' read -ra a <<< "$progs"; for p in "${a[@]}"; do [ "$p" = "$first" ] && found=1; done
    [ "$found" = 1 ] || continue
    words=("${w[@]:1}")
    if [ "$cs" = ci ]; then lw=(); for k in "${words[@]}"; do lw+=("${k,,}"); done; words=("${lw[@]}"); fi
    ok=1
    if [ "$need" != "*" ]; then
      IFS=',' read -ra a <<< "$need"
      for p in "${a[@]}"; do j=0; for k in "${words[@]}"; do [[ $k == $p ]] && j=1; done; [ "$j" = 1 ] || ok=0; done
    fi
    [ "$ok" = 1 ] || continue
    if [ "$any" != "*" ]; then
      j=0; IFS=',' read -ra a <<< "$any"
      for k in "${words[@]}"; do for p in "${a[@]}"; do [[ $k == $p ]] && j=1; done; done
      [ "$j" = 1 ] || continue
    fi
    # the paths the command names: words that are not flags (cmd's /s, /q are flags)
    local args=()
    for k in "${words[@]}"; do
      case "$k" in -*) continue;; esac
      [[ $cs == ci && $k == /[a-zA-Z] ]] && continue
      args+=("$k")
    done
    case "$kind" in
      any) ask "$show" "$why";;
      del)
        [ "${#args[@]}" -gt 0 ] || ask "$show" "$why"
        for k in "${args[@]}"; do scratch "$k" || ask "$show" "$why"; done
        let_through=1;;
      out) for k in "${args[@]}"; do outside "$k" && ! scratch "$k" && ask "$show" "$why"; done;;
      proj) for k in "${args[@]}"; do path_norm "$k"; k=${REPLY,,}; [[ $k == *.a/project.md || $k == .a || $k == */.a ]] && ask "$show" "$why"; done;;
    esac
  done
}

# split into segments at ; & | newlines $( ` ( ) { } and drop quotes
c=$cmd
for s in '&&' '||' ';' '&' '|' '$(' '`' ')' '(' '{' '}' $'\n' $'\r'; do c=${c//"$s"/$'\x1f'}; done
c=${c//\"/ }; c=${c//\'/ }
IFS=$'\x1f' read -r -d '' -a segs <<< "$c"
for seg in "${segs[@]}"; do check "$seg"; done
[ -n "$let_through" ] && say "let through $show: scratch path"
exit 0
