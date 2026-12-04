#!/bin/bash
# Stop: the skill contracts (hooks/contracts.md). For each A Skill stage that ran this turn, checks that its required
# output is in the agent's own lines; a missing one blocks the stop once (the agent produces it or says why it cannot).
# Every contract that applied prints in one line: passed, BLOCKED, still missing after one block, allowed this turn
# by you, or allowed always. A turn where no stage ran prints nothing. Settings: contracts: in .a/project.md (only the
# user changes it: scope.sh and guard.sh ask before an edit). Runs once per stop: a few greps, then bash matching.
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' in
here="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks"; here=${here//\\//}
. "$here/learn-lib.sh"
cf="${CONTRACTS_FILE:-$here/contracts.md}"

out() { learn_esc "The A Skill contracts: $1"; printf '{"systemMessage":"%s"}' "$REPLY"; exit 0; }

json_str "$in" transcript_path || out "not checked (transcript unreadable)"
tp=${REPLY//\\//}
[ -f "$tp" ] || out "not checked (transcript unreadable)"
[ -f "$cf" ] || out "contracts missing ($cf); not checked"
active=0; [[ $in == *'"stop_hook_active":true'* || $in == *'"stop_hook_active": true'* ]] && active=1
last=""; json_str "$in" last_assistant_message && last=$REPLY

# this turn: from the last line you typed (origin human); skill bodies (isMeta) and agent reports (peer) never start it.
# Kept in a temp file: that line and the agent's own lines (type assistant), JSON-doubled backslashes made /. Only
# small pieces are then pulled out with grep -o: bash string handling on a turn of several MB takes far too long.
n=$(grep -n '"origin":{"kind":"human"}' "$tp" | tail -n 1); n=${n%%:*}
[ -n "$n" ] || out "not checked (no prompt line of yours found in the transcript)"
tf=$(mktemp 2>/dev/null || echo "/tmp/a-skill-contract-$$"); trap 'rm -f "$tf" "$tf.p" "$tf.l" "$tf.a" "$tf.w"' EXIT
tail -n +"$n" "$tp" | grep -e '"origin":{"kind":"human"}' -e '"type":"assistant"' | sed 's#\\\\#/#g' > "$tf"
human=$(head -n 1 "$tf")
# the agent's own lines only: evidence is never taken from your line
grep '"type":"assistant"' "$tf" > "$tf.a"

# the stages that ran: a typed /a:<skill>, a Skill call, then a Read of skills/<skill>/SKILL.md, counted only when a
# running stage is the one that reads that skill (the reads| line of contracts.md: plan reads review, build reads
# build-review); a Read to edit a skill file starts nothing
ran=" "
x=$human; while [[ $x == *'<command-name>/a:'* ]]; do x=${x#*<command-name>/a:}; ran="$ran${x%%<*} "; done
for k in $(grep -o '"name":"Skill","input":{[^}]*"skill":"a:[a-z-]*' "$tf.a" | sed 's/.*"a://'); do ran="$ran$k "; done
if [ "$ran" != " " ]; then
  reads=$(grep -m1 '^reads|' "$cf"); reads=${reads#reads|}; reads=${reads%%|*}; reads=${reads%$'\r'}
  for k in $(grep -o '"name":"Read","input":{"file_path":"[^"]*skills/[a-z-]*/SKILL\.md' "$tf.a" | sed 's#/SKILL\.md$##; s#.*/##'); do
    IFS=',' read -ra a <<< "$reads"
    for e in "${a[@]}"; do [[ ${e#*:} == "$k" && $ran == *" ${e%%:*} "* ]] && ran="$ran$k "; done
  done
fi
[ "$ran" = " " ] && exit 0

# the evidence the contracts name, pulled out once (small): Agent prompt openings, reply phrases, tool calls naming a path
docs=_docs
# the settings: contracts: and docs: in .a/project.md, found from cwd upward
set=""
if json_str "$in" cwd; then
  d=${REPLY//\\//}; d=${d%/}
  while [ -n "$d" ]; do
    if [ -f "$d/.a/project.md" ]; then
      while IFS= read -r l; do
        l=${l%$'\r'}
        case "$l" in "docs:"*) v=${l#docs:}; v=${v# }; v=${v%/}; v=${v#./}; [ -n "$v" ] && docs=$v;; "contracts:"*) set=${l#contracts:};; esac
      done < "$d/.a/project.md"
      break
    fi
    [ "${d%/*}" = "$d" ] && break
    d=${d%/*}
  done
fi
case "${set# }" in '<'*) set="";; esac
hl=${human,,}
agents=""; texts=""; tools=""
while IFS='|' read -r _n _s ev _m; do
  case "$_n" in ''|\#*|reads) continue;; esac
  IFS=',' read -ra a <<< "${ev%$'\r'}"
  for e in "${a[@]}"; do
    case "$e" in
      agent:*) printf '"prompt":"%s\n"prompt":"> %s\n' "${e#agent:}" "${e#agent:}" >> "$tf.p";;
      text:*) printf '%s\n' "${e#text:}" >> "$tf.p";;
      write:*) v=${e#write:}; printf '%s\n' "${v//<docs>/$docs}" >> "$tf.p";;
    esac
  done
done < "$cf"
if [ -f "$tf.p" ]; then
  agents=$(grep -E '"name":"(Agent|Task)"' "$tf.a" | grep -oF -f "$tf.p" | sed 's/"prompt":"> /"prompt":"/' | sort -u)
  # lowercased with tr, not grep -i: Git Bash's grep 3.0 aborts on -i with -F -f
  tr 'A-Z' 'a-z' < "$tf.p" > "$tf.l"
  texts=$(grep '"type":"text"' "$tf.a" | tr 'A-Z' 'a-z' | grep -oF -f "$tf.l" | sort -u)
  # a write: the file path of a Write, Edit, MultiEdit or NotebookEdit call (a Read or a Bash command does not count)
  grep -E '"name":"(Write|Edit|MultiEdit|NotebookEdit)"' "$tf.a" | grep -oE '"(file_path|notebook_path)":"[^"]*' > "$tf.w"
  tools=$(grep -oF -f "$tf.p" "$tf.w" | sort -u)
fi
texts="${texts,,} ${last,,}"

line=""; block=""
add() { line="${line:+$line · }$1"; }
while IFS='|' read -r name skills evidence missing; do
  name=${name%$'\r'}; missing=${missing%$'\r'}
  case "$name" in ''|\#*|reads) continue;; esac
  hit=0; IFS=',' read -ra a <<< "$skills"; for k in "${a[@]}"; do [[ $ran == *" $k "* ]] && hit=1; done
  [ "$hit" = 1 ] || continue
  # the setting for this contract
  mode=block; IFS=',' read -ra a <<< "$set"
  for k in "${a[@]}"; do k=${k// /}; [[ $k == "$name="* ]] && mode=${k#*=}; done
  if [ "$mode" = allow-always ]; then add "$name allowed always"; continue; fi
  [ "$mode" != block ] && add "$name: unknown setting $name=$mode, so it blocks"
  if [[ $hl == *"allow $name this turn"* ]]; then add "$name allowed this turn by you"; continue; fi
  # the evidence, in the agent's own lines only
  ok=0; IFS=',' read -ra a <<< "$evidence"
  for e in "${a[@]}"; do
    v=${e#*:}
    case "$e" in
      agent:*) [[ $agents == *"\"prompt\":\"$v"* ]] && ok=1;;
      text:*) [[ $texts == *"${v,,}"* ]] && ok=1;;
      write:*) v=${v//<docs>/$docs}; [[ $tools == *"$v"* ]] && ok=1;;
    esac
  done
  if [ "$ok" = 1 ]; then add "$name passed"
  elif [ "$active" = 1 ]; then add "$name still missing after one block; allowed this turn"
  else add "$name BLOCKED: $missing missing"; block="${block:+$block; }$missing"; fi
done < "$cf"

# a setting that names no contract (a misspelt name) is shown, so a block with an allow-always set is explained
if [ -n "$line" ]; then
  known=" "; while IFS='|' read -r k _; do case "$k" in ''|\#*|reads) ;; *) known="$known${k%$'\r'} ";; esac; done < "$cf"
  IFS=',' read -ra a <<< "$set"
  for k in "${a[@]}"; do k=${k// /}; [ -n "$k" ] || continue; [[ $known == *" ${k%%=*} "* ]] || add "unknown setting $k (no such contract)"; done
fi
[ -n "$line" ] || exit 0
learn_esc "The A Skill contracts: $line"; m=$REPLY
if [ -n "$block" ]; then
  learn_esc "The A Skill contract check: this turn ran an A Skill stage without its required output: $block. Produce it now, or say plainly why you cannot. The user can allow it for one turn by writing \"allow <contract> this turn\", or always in .a/project.md."
  printf '{"decision":"block","reason":"%s","systemMessage":"%s"}' "$REPLY" "$m"
else
  printf '{"systemMessage":"%s"}' "$m"
fi
exit 0
