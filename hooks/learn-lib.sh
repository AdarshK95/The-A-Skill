#!/bin/bash
# Shared helpers for the learning hooks, and the JSON and path helpers of scope.sh. Sourced, never run.
# Bash builtins only.
# The learning folder is at the user level, so what is learned carries across projects:
#   <claude folder>/a-skill/learning/
#     analysed.md      the analysis of each correction incident, with what it concluded and decided (kept)
#   the raw failure incidents are in ~/.a-skill/failures/, outside the claude folder (see analyse.sh); the global pattern list is patterns.md in the skill repository (skills/docs/SKILL.md)
#     instincts.md     what was learned: fires|trigger|action|source|retire, one per line
#     phrases.txt      candidate correction signals; the analysis adds to it, guarded by phrases-negative.txt
#     tool-log.txt     automatic log of tool calls; deleted after analysis, never archived
#     off              create this file to switch learning off

# portable.sh: lc, a_now and a_timeout, the forms that differ between bash 4 and up (Windows) and a Mac's bash 3.2
. "${BASH_SOURCE[0]%/*}/portable.sh"

# learn_init: sets cfg and ld; returns 1 when learning is switched off
learn_init() {
  cfg="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"; ld="$cfg/a-skill/learning"
  [ -f "$ld/off" ] && return 1
  [ -d "$ld" ] || mkdir -p "$ld"
  return 0
}

# learn_esc <text>: JSON-escapes into REPLY
learn_esc() { REPLY=${1//\\/\\\\}; REPLY=${REPLY//\"/\\\"}; REPLY=${REPLY//$'\n'/\\n}; REPLY=${REPLY//$'\r'/}; REPLY=${REPLY//$'\t'/ }; }

# json_str <json> <key>: REPLY = the decoded JSON string value of the first "<key>": "..." in the text; returns 1 if
# absent. Escaped quotes and backslashes are decoded, so a value that holds \" is read whole (also used by
# scope.sh).
json_str() {
  local v=$1
  [[ $v == *"\"$2\""* ]] || { REPLY=""; return 1; }
  v=${v#*\"$2\"}; v=${v#*:}; v=${v#"${v%%[! ]*}"}
  # not a string (null, a number, an object): absent, never the next key's text
  [[ ${v:0:1} == '"' ]] || { REPLY=""; return 1; }
  v=${v:1}
  v=${v//\\\\/$'\x01'}; v=${v//\\\"/$'\x02'}
  v=${v%%\"*}
  v=${v//\\n/$'\n'}; v=${v//\\t/ }; v=${v//\\r/}; v=${v//\\\//\/}
  v=${v//$'\x02'/\"}; v=${v//$'\x01'/\\}
  REPLY=$v
}

# path_norm <path>: REPLY = the path with / separators, a \\?\ prefix dropped (\\?\UNC\s\x is //s/x), ~ expanded,
# /d/x as d:/x with the drive letter lowercased (the rest keeps its case), //server/share kept, . and empty parts
# dropped, .. resolved, no trailing /. On a Windows path (drive or //server) a :stream suffix and the trailing dots and
# spaces Windows drops from a name are dropped too, so x/../.a/./project.md.::$DATA is .a/project.md.
path_norm() {
  local p=${1//\\//} pre="" s d segs=() out=()
  if [[ ${p:0:8} == "//?/UNC/" || ${p:0:8} == "//?/unc/" ]]; then p="//${p:8}"
  elif [[ ${p:0:4} == "//?/" || ${p:0:4} == "//./" ]]; then p=${p:4}; fi
  [[ ${p:0:2} == "~/" || $p == "~" ]] && p="${HOME//\\//}${p:1}"
  if [[ ${p:0:2} == "//" ]]; then pre="//"; p=${p:2}
  else
    if [[ $p =~ ^/([a-zA-Z])/(.*)$ ]]; then p="${BASH_REMATCH[1]}:/${BASH_REMATCH[2]}"; fi
    if [[ $p =~ ^([a-zA-Z]):(.*)$ ]]; then d=${BASH_REMATCH[1]}; p=${BASH_REMATCH[2]}; lc "$d"; pre="$REPLY:"; fi
    [[ ${p:0:1} == / ]] && pre="$pre/"
  fi
  IFS=/ read -ra segs <<< "$p"
  for s in "${segs[@]}"; do
    # a Windows path (drive or \\server\share): a :stream suffix and trailing dots and spaces are not part of the name
    if [[ $pre == ?:* || $pre == // ]]; then s=${s%%:*}; while [[ $s == *[.\ ] && $s != . && $s != .. ]]; do s=${s%?}; done; fi
    case "$s" in
      ''|.) ;;
      ..) if [ "${#out[@]}" -gt 0 ] && [ "${out[${#out[@]}-1]}" != .. ]; then unset "out[${#out[@]}-1]"; elif [ -z "$pre" ]; then out+=(..); fi;;
      *) out+=("$s");;
    esac
  done
  local IFS=/; REPLY="$pre${out[*]}"
}

# learn_norm <text>: REPLY = the text made comparable. Fenced code and inline code are removed (an unclosed fence runs
# to the end), then: lowercase; curly apostrophes and apostrophes removed (didn't = didnt); "did not", "do not",
# "will not", "cannot", "you are", "you have", "I have", "I am" turned into their contracted forms; everything that
# is not a letter or a digit becomes one space; one space on each side, so that a word can be matched as a whole.
learn_norm() {
  local t=$1 pre rest w
  while [[ $t == *'```'* ]]; do
    pre=${t%%'```'*}; rest=${t#*'```'}
    if [[ $rest == *'```'* ]]; then t="$pre ${rest#*'```'}"; else t=$pre; fi
  done
  while [[ $t == *'`'* ]]; do
    pre=${t%%'`'*}; rest=${t#*'`'}
    if [[ $rest == *'`'* ]]; then t="$pre ${rest#*'`'}"; else t="$pre $rest"; fi
  done
  t=${t//\\n/ }; t=${t//\\t/ }; t=${t//\\r/ }
  lc "$t"; t=$REPLY
  t=${t//\\u2019/\'}; t=${t//\\u2018/\'}; t=${t//$'\xe2\x80\x99'/\'}; t=${t//$'\xe2\x80\x98'/\'}
  t=${t//\'/}
  t=${t//[^a-z0-9]/ }
  t=" $t "
  while [[ $t == *'  '* ]]; do t=${t//  / }; done
  for w in did do does have has had is are was were would could should must; do t=${t// $w not / ${w}nt }; done
  t=${t// will not / wont }; t=${t// can not / cant }; t=${t// cannot / cant }
  t=${t// you are / youre }; t=${t// you have / youve }; t=${t// i have / ive }; t=${t// i am / im }
  REPLY=$t
}

# learn_match <text> <phrase file>: HIT = the first phrase of the file found in the text, empty when none; returns 1
# when none. A phrase matches only as whole words, so "again" never matches "against". A phrase that ends in *
# is a stem and matches any ending (hallucinat* finds hallucinating). Lines that start with # are comments.
learn_match() {
  HIT=""; local f=$2 nt ph stem q
  [ -f "$f" ] || return 1
  learn_norm "$1"; nt=$REPLY
  while IFS= read -r ph; do
    ph=${ph%$'\r'}
    case "$ph" in ''|\#*) continue;; esac
    stem=0; case "$ph" in *\*) stem=1; ph=${ph%\*};; esac
    learn_norm "$ph"; q=${REPLY% }
    [ "$q" = " " ] && continue
    if [ "$stem" = 1 ]; then case "$nt" in *"$q"*) HIT=$ph; return 0;; esac
    else case "$nt" in *"$q "*) HIT=$ph; return 0;; esac; fi
  done < "$f"
  return 1
}

# learn_instincts <event> [tool] [wildcard]: REPLY = the instincts that fire at this event (at most 6, about 700
# characters). A wildcard instinct (fires = <event>:*) is included only when the third argument is not 0, because
# it would otherwise be repeated before every tool call.
learn_instincts() {
  REPLY=""; local f="$ld/instincts.md" l fires rest trig act n=0 take
  [ -f "$f" ] || return 0
  while IFS= read -r l; do
    l=${l%$'\r'}
    case "$l" in ''|\#*) continue;; esac
    fires=${l%%|*}; rest=${l#*|}; trig=${rest%%|*}; rest=${rest#*|}; act=${rest%%|*}
    take=0
    case "$fires" in "$1"|"$1:$2") take=1;; "$1:*") [ "${3:-1}" != 0 ] && take=1;; esac
    if [ "$take" = 1 ]; then
      REPLY="$REPLY- When $trig: $act"$'\n'; n=$((n+1))
      if [ "$n" -ge 6 ] || [ "${#REPLY}" -ge 700 ]; then break; fi
    fi
  done < "$f"
}
