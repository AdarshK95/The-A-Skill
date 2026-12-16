#!/bin/bash
# Shared by the A-OUT hooks (aout-start, aout-handback, aout-stop, aout-label, aout-selftest). Sourced, never run.
# Bash builtins only (a program started per call is slow on Windows). Nothing here writes a report; the only file an
# A-OUT hook ever writes is the one-chance count (aout-handback) and the once-per-session notice markers.
# The hooks were verified on this Claude Code version (feature 16, Item 16.1 live test, saved in
# tests/fixtures/aout/); aout-selftest.sh re-checks them after an update.
AOUT_VERIFIED=2.1.345
AOUT_NOWRITE="Explore Plan claude-code-guide"   # agent types with no Write tool: they can only answer A-OUT-DIRECT

here_lib=${BASH_SOURCE[0]%/*}
. "$here_lib/learn-lib.sh"

# ---- JSON, exactly (learn_esc and json_str are lossy: they turn a tab into a space and drop \r)
# aout_val <json> <key>: REPLY = everything after  "key":  with leading spaces dropped; 1 when the key is absent. A match
# counts only when a colon follows the quoted name (so the VALUE "text" in {"type":"text","text":"x"} is skipped)
aout_val() {
  local v=$1 t
  while [[ $v == *"\"$2\""* ]]; do
    v=${v#*\"$2\"}
    t=${v#"${v%%[![:space:]]*}"}
    if [[ ${t:0:1} == ':' ]]; then t=${t:1}; REPLY=${t#"${t%%[![:space:]]*}"}; return 0; fi
  done
  return 1
}
# aout_has <json> <key>: the key is present
aout_has() { aout_val "$1" "$2"; }
# aout_str <json> <key>: REPLY = the still-escaped content of the first string value of "key"; 1 when absent or not a string
aout_str() {
  local v acc="" part bs
  aout_val "$1" "$2" || return 1
  v=$REPLY
  [[ ${v:0:1} == '"' ]] || return 1
  v=${v:1}
  while :; do
    [[ $v == *\"* ]] || return 1
    part=${v%%\"*}
    acc+=$part
    bs=${part##*[!\\]}
    if (( ${#bs} % 2 == 0 )); then REPLY=$acc; return 0; fi
    acc+='"'; v=${v#*\"}
  done
}
# aout_utf8 <code point>: REPLY = its UTF-8 bytes, built by hand (printf's \U follows the locale, which a hook cannot rely on)
aout_utf8() {
  local cp=$1 h b
  if (( cp < 128 )); then printf -v h '%02x' "$cp"; printf -v REPLY "\\x$h"
  elif (( cp < 2048 )); then printf -v h '%02x' $(( 192 | (cp >> 6) )); printf -v REPLY "\\x$h"; printf -v h '%02x' $(( 128 | (cp & 63) )); printf -v b "\\x$h"; REPLY+=$b
  elif (( cp < 65536 )); then printf -v h '%02x' $(( 224 | (cp >> 12) )); printf -v REPLY "\\x$h"; printf -v h '%02x' $(( 128 | ((cp >> 6) & 63) )); printf -v b "\\x$h"; REPLY+=$b; printf -v h '%02x' $(( 128 | (cp & 63) )); printf -v b "\\x$h"; REPLY+=$b
  else printf -v h '%02x' $(( 240 | (cp >> 18) )); printf -v REPLY "\\x$h"; printf -v h '%02x' $(( 128 | ((cp >> 12) & 63) )); printf -v b "\\x$h"; REPLY+=$b; printf -v h '%02x' $(( 128 | ((cp >> 6) & 63) )); printf -v b "\\x$h"; REPLY+=$b; printf -v h '%02x' $(( 128 | (cp & 63) )); printf -v b "\\x$h"; REPLY+=$b
  fi
}
# aout_text <escaped>: REPLY = the decoded text (\" \\ \/ \b \f \n \r \t and \uXXXX with surrogate pairs)
aout_text() {
  local r=$1 out="" esc hex cp lo
  while [[ $r == *\\* ]]; do
    out+=${r%%\\*}; r=${r#*\\}; esc=${r:0:1}; r=${r:1}
    case $esc in
      n) out+=$'\n';; r) out+=$'\r';; t) out+=$'\t';; b) out+=$'\b';; f) out+=$'\f';;
      '"') out+='"';; '\') out+='\';; /) out+='/';;
      u) hex=${r:0:4}; r=${r:4}; cp=$((16#$hex))
         if (( cp >= 55296 && cp <= 56319 )) && [[ ${r:0:2} == '\u' ]]; then
           lo=$((16#${r:2:4})); r=${r:6}; cp=$(( 65536 + ((cp - 55296) << 10) + (lo - 56320) ))
         fi
         aout_utf8 "$cp"; out+=$REPLY;;
      *) out+="\\$esc";;
    esac
  done
  REPLY=$out$r
}
# aout_json <text>: REPLY = the text escaped for a JSON string (tab, CR, other control characters kept exactly)
aout_json() {
  local s=$1 c i h t
  s=${s//\\/\\\\}; s=${s//\"/\\\"}; s=${s//$'\n'/\\n}; s=${s//$'\r'/\\r}; s=${s//$'\t'/\\t}; s=${s//$'\b'/\\b}; s=${s//$'\f'/\\f}
  if [[ $s == *[[:cntrl:]]* ]]; then
    for i in {1..31}; do printf -v h '%02x' "$i"; printf -v c "\\x$h"; [[ $s == *"$c"* ]] && { printf -v t '\\u%04x' "$i"; s=${s//"$c"/$t}; }; done
  fi
  REPLY=$s
}
# aout_get <json> <key>: REPLY = the decoded string; 1 when absent or not a string
aout_get() { aout_str "$1" "$2" || return 1; aout_text "$REPLY"; }
# aout_obj <json> <key>: REPLY = the raw text of the object value of "key" (braces and strings respected); 1 when absent
aout_obj() {
  local v rest="" ch depth=0 instr=0 esc=0 i n
  aout_val "$1" "$2" || return 1
  v=$REPLY
  [[ ${v:0:1} == '{' ]] || return 1
  n=${#v}
  for ((i=0; i<n; i++)); do
    ch=${v:i:1}
    if (( instr )); then
      if (( esc )); then esc=0; elif [[ $ch == '\' ]]; then esc=1; elif [[ $ch == '"' ]]; then instr=0; fi
    else
      case $ch in
        '"') instr=1;;
        '{') depth=$((depth+1));;
        '}') depth=$((depth-1)); if (( depth == 0 )); then REPLY=${v:0:i+1}; return 0; fi;;
      esac
    fi
  done
  return 1
}

# ---- the hook's own input
# aout_init <hook name>: reads the hook input into IN and sets SID (session) and HOOK
aout_init() {
  HOOK=$1
  IFS= read -r -d '' IN
  IN=${IN//$'\r'/}
  SID=nosession
  if aout_str "$IN" session_id; then SID=${REPLY//[!A-Za-z0-9_-]/}; [ -n "$SID" ] || SID=nosession; fi
}
# aout_notice <cause> <text>: ONE line for the user (a systemMessage, never sent to the model), once per session per cause
aout_notice() {
  local m="${AOUT_TMP:-/tmp}/a-skill-aout-notice-$SID-$1"
  [ -e "$m" ] && return 0
  : > "$m" 2>/dev/null
  aout_json "The A Skill: $2"
  printf '{"systemMessage":"%s"}' "$REPLY"
}
# aout_fail_open <cause> <text>: tell the user once, take no decision, end the hook
aout_fail_open() { aout_notice "$1" "$2"; exit 0; }
# aout_expect <field:type>...: every field the hook depends on must be present and of the type the live test saw
# (s string, b true or false, o object); otherwise no block, no deny, one notice, exit 0
aout_expect() {
  local spec key typ ok
  for spec in "$@"; do
    key=${spec%%:*}; typ=${spec##*:}; ok=0
    if aout_val "$IN" "$key"; then
      case $typ in
        s) [[ ${REPLY:0:1} == '"' ]] && ok=1;;
        b) [[ $REPLY == true* || $REPLY == false* ]] && ok=1;;
        o) [[ ${REPLY:0:1} == '{' ]] && ok=1;;
      esac
    fi
    (( ok )) || aout_fail_open "shape-$HOOK" "$HOOK could not read the field \"$key\" (a $typ); reports are passed on unchecked. Claude Code may have changed (the hooks were verified on $AOUT_VERIFIED)."
  done
}

# ---- who is ours
# aout_skip [type]: 0 (skip) for a learning run, an empty agent_type (Claude Code's own internal agents, seen in the live test),
# or another plugin's agent <plugin>:<agent>; this plugin's own agent types (a:reporter) are not skipped
aout_skip() {
  local at own pj
  [ -n "$A_SKILL_LEARNING" ] && return 0
  if [ $# -ge 1 ]; then at=$1; else aout_get "$IN" agent_type || return 0; at=$REPLY; fi
  [ -n "$at" ] || return 0
  if [[ $at == *:* ]]; then
    own=a
    if [ -f "${here_lib%/*}/.claude-plugin/plugin.json" ]; then pj=$(< "${here_lib%/*}/.claude-plugin/plugin.json"); aout_str "$pj" name && own=$REPLY; fi
    [ "${at%%:*}" = "$own" ] || return 0
  fi
  return 1
}
# aout_nowrite <agent_type>: the type has no Write tool
aout_nowrite() { [[ " $AOUT_NOWRITE " == *" $1 "* ]]; }

# ---- paths (the runs folder is ~/.a-skill/runs/<project>/, absolute, forward slashes)
aout_home() { if [ -n "$USERPROFILE" ]; then REPLY=${USERPROFILE//\\//}; else REPLY=$HOME; fi; }
aout_runs_root() { aout_home; REPLY=${AOUT_RUNS:-$REPLY/.a-skill/runs}; }
# aout_project <cwd>: REPLY = <parent folder>-<folder>, safe characters only
aout_project() {
  local p=${CLAUDE_PROJECT_DIR:-$1} q d b
  path_norm "$p"; p=$REPLY
  b=${p##*/}; q=${p%/*}; d=${q##*/}; d=${d%:}   # a drive 'd:' as the parent becomes 'd'
  REPLY=${d}-${b}; REPLY=${REPLY//[!A-Za-z0-9._-]/-}
}
# aout_in_runs <path>: 0 when the path is inside the runs folder; REPLY = the normalized path. Accepts C:\, C:/ and /c/ forms,
# resolves . and .. (path_norm), and compares the physical folder so a symlink out of the runs folder is refused
aout_in_runs() {
  local p=${1//\\//} root phys proot a b
  [[ $p =~ ^/([a-zA-Z])/(.*)$ ]] && p="${BASH_REMATCH[1]}:/${BASH_REMATCH[2]}"
  [[ -n $p ]] || return 1
  path_norm "$p"; p=$REPLY
  aout_runs_root; path_norm "$REPLY"; root=$REPLY
  lc "$p"; a=$REPLY; lc "$root"; b=$REPLY
  [[ $a == "$b/"* ]] || return 1
  if [ -d "${p%/*}" ]; then
    phys=$(cd -P "${p%/*}" 2>/dev/null && pwd -P); proot=$(cd -P "$root" 2>/dev/null && pwd -P)
    if [ -n "$proot" ] && [ -n "$phys" ]; then lc "$phys"; a=$REPLY; lc "$proot"; b=$REPLY; [[ $a/ != "$b/"* ]] && return 1; fi
  fi
  REPLY=$p     # last: lc above also sets REPLY
  return 0
}
# aout_state: REPLY = the folder of the one-chance counts
aout_state() { aout_runs_root; REPLY=${AOUT_STATE:-$REPLY/.state}; }
# aout_head <report file>: the head lines (above the first "## ", at most 12), for the label
aout_head() {
  local n=0 line out=""
  while IFS= read -r line || [ -n "$line" ]; do
    line=${line%$'\r'}; [[ $line == '## '* ]] && break
    [ -z "${line//[[:space:]]/}" ] && continue
    out+=$line$'\n'; n=$((n+1)); (( n >= 12 )) && break
  done < "$1"
  REPLY=${out%$'\n'}
}
# aout_classify <decoded reply>: REPLY = file <path> | direct | broken <why> | none (hooks/aout-check.sh --reply)
aout_classify() { REPLY=$(printf '%s' "$1" | bash "${here_lib}/aout-check.sh" --reply); }
