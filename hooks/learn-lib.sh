#!/bin/bash
# Shared helpers for the learning hooks. Sourced, never run. Bash builtins only.
# The learning folder is at the user level, so what is learned carries across projects:
#   <claude folder>/a-skill/learning/
#     analysed.md      the analysis of each correction incident, with what it concluded and decided (kept)
#   the raw failure incidents and patterns are in ~/.a-skill/failures/, outside the claude folder (see analyse.sh)
#     instincts.md     what was learned: fires|trigger|action|source|retire, one per line
#     phrases.txt      candidate correction signals; the analysis adds to it, guarded by phrases-negative.txt
#     tool-log.txt     automatic log of tool calls; deleted after analysis, never archived
#     off              create this file to switch learning off

# learn_init: sets cfg and ld; returns 1 when learning is switched off
learn_init() {
  cfg="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"; ld="$cfg/a-skill/learning"
  [ -f "$ld/off" ] && return 1
  [ -d "$ld" ] || mkdir -p "$ld"
  return 0
}

# learn_esc <text>: JSON-escapes into REPLY
learn_esc() { REPLY=${1//\\/\\\\}; REPLY=${REPLY//\"/\\\"}; REPLY=${REPLY//$'\n'/\\n}; REPLY=${REPLY//$'\r'/}; REPLY=${REPLY//$'\t'/ }; }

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
  t=${t,,}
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
