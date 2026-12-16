#!/bin/bash
# UserPromptSubmit: decides, with no model call, whether a message must be read as a break-down first.
# Any one signal fires it (OR): size, a run-on sentence, a list, many "also"-style joins, several questions, or
# thinking-out-loud markers. Code blocks are ignored. Slash commands and "skip breakdown" never fire it.
# When it fires, the text it injects tells the agent to print one first line (what the message is, how many tasks,
# what it read the user's words as) and names the open work as a reference only; the user's new message wins.
# A short message right after a fire is taken as the answer and does not fire again. Every message adds one numbers-only
# line to the learning folder's breakdown.log (never the prompt text), so thresholds can be tuned on real use.
# Bash builtins (plus mkdir for the log folder). Thresholds are the BD_* values below; tests/breakdown-fixtures.sh checks them.
[ -n "$A_SKILL_LEARNING" ] && exit 0
BD_WORDS=120        # size: words outside code blocks
BD_SENTENCE=45      # run-on: words in one sentence (voice input often has no full stops)
BD_LIST=3           # list: lines that start with "-", "*" or "1."
BD_JOINS=3          # joins: "also", "on top of that", "similarly" ...
BD_QUESTIONS=3      # questions: question marks
BD_THINKING=2       # thinking aloud: "etcetera", "rough idea", "i think", "maybe" ...
BD_CAP=20000        # characters (code removed) above which it fires on size alone and counts nothing else
BD_ANSWER_WORDS=80  # a message shorter than this, soon after a fire, is the answer to it
BD_ANSWER_SECS=${BD_ANSWER_SECS:-1800}
state=${BD_STATE_DIR:-${TMPDIR:-/tmp}}
here="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks"; here=${here//\\//}
. "$here/portable.sh"

IFS= read -r -d '' in
[[ $in == *\"prompt\"* ]] || exit 0
if [[ $in == *\"session_id\"* ]]; then s=${in#*\"session_id\"}; s=${s#*:}; s=${s#*\"}; s=${s%%\"*}; s=${s//[^A-Za-z0-9_-]/}; s=${s:0:64}; fi
[ -n "$s" ] || s=nosession
cw=""; if [[ $in == *\"cwd\"* ]]; then cw=${in#*\"cwd\"}; cw=${cw#*:}; cw=${cw#*\"}; cw=${cw%%\"*}; cw=${cw//\\\\//}; fi
p=${in#*\"prompt\"}; p=${p#*:}; p=${p#*\"}
p=${p:0:60000}
p=${p//\\\\/$'\x01'}; p=${p//\\\"/$'\x02'}; p=${p%%\"*}       # the prompt string, up to its closing quote
p=${p//\\r/}; p=${p//\\t/ }; p=${p//\\n/$'\n'}; p=${p//$'\x02'/\"}; p=${p//$'\x01'/\\}
while [[ $p == *'```'*'```'* ]]; do                          # drop fenced code
  pre=${p%%'```'*}; rest=${p#*'```'}; rest=${rest#*'```'}; p="$pre"$'\n'"$rest"
done

a_now %s; now=$REPLY
words=0 long=0 n=0 j=0 q=0 th=0 fired=N reason=quiet log=""
if [ -n "$BD_LOG" ]; then log=$BD_LOG
else [ -f "$here/learn-lib.sh" ] && { . "$here/learn-lib.sh"; learn_init && log="$ld/breakdown.log"; }; fi
logit() { [ -n "$log" ] && printf '%s words=%s sentence=%s list=%s joins=%s questions=%s thinking=%s fired=%s %s\n' "$now" "$words" "$long" "$n" "$j" "$q" "$th" "$fired" "$reason" >> "$log" 2>/dev/null; }
trap logit EXIT

t=${p#"${p%%[![:space:]]*}"}
[[ $t == /* ]] && { reason=command; exit 0; }                # a command: the user chose the stage
lc "$p"; low=$REPLY
[[ $low == *"skip breakdown"* || $low == *"no breakdown"* || $low == *"skip the breakdown"* ]] && { reason=skipped; exit 0; }

set -f
hits=()
if [ "${#p}" -gt "$BD_CAP" ]; then
  words=big; hits+=("size over $BD_CAP characters")
else
  w=( $p ); words=${#w[@]}
  if [ "$words" -lt "$BD_ANSWER_WORDS" ] && [ -f "$state/a-skill-breakdown-$s" ]; then
    read -r ts < "$state/a-skill-breakdown-$s"
    [[ $ts =~ ^[0-9]+$ ]] && [ $((now - ts)) -lt "$BD_ANSWER_SECS" ] && { reason=answer; exit 0; }
  fi
  [ "$words" -ge "$BD_WORDS" ] && hits+=("size $words words")
  sn=${p//[.!?;]/$'\n'}
  while IFS= read -r line; do x=( $line ); [ "${#x[@]}" -gt "$long" ] && long=${#x[@]}; done <<< "$sn"
  [ "$long" -ge "$BD_SENTENCE" ] && hits+=("run-on sentence $long words")
  while IFS= read -r line; do [[ $line =~ ^[[:space:]]*([-*]|[0-9]+[.\)])[[:space:]] ]] && n=$((n+1)); done <<< "$p"
  [ "$n" -ge "$BD_LIST" ] && hits+=("list of $n items")
  flat=" ${low//[^a-z0-9]/ } "; flat=${flat//  / }; flat=${flat//  / }
  count() { local c=0 k r; for k in "$@"; do r=${flat//" $k "/}; c=$((c + (${#flat} - ${#r}) / (${#k} + 2))); done; echo $c; }
  j=$(count "also" "on top of that" "similarly" "in addition" "apart from that" "as well as" "another thing" "secondly" "and then" "plus")
  [ "$j" -ge "$BD_JOINS" ] && hits+=("$j joins")
  qs=${p//[^?]/}; q=${#qs}; [ "$q" -ge "$BD_QUESTIONS" ] && hits+=("$q questions")
  th=$(count "etcetera" "etc" "rough idea" "i think" "maybe" "basically" "something like" "or something" "what i mean" "i want you to" "i need you to")
  [ "$th" -ge "$BD_THINKING" ] && hits+=("$th thinking-aloud markers")
fi
[ "${#hits[@]}" -eq 0 ] && exit 0

fired=Y reason=fire
printf '%s' "$now" > "$state/a-skill-breakdown-$s" 2>/dev/null
why=$(IFS=,; echo "${hits[*]}"); why=${why//,/, }

# the open work, as a reference only: the work file changed most recently, if it is not closed
cur=""
opentask() {
  set +f
  local pd=${CLAUDE_PROJECT_DIR:-$cw} docs=_docs dkey="" drkey="" l v f newest="" title="" phase="" c=0
  [ -n "$pd" ] || { set -f; return; }
  pd=${pd//\\//}
  if [ -f "$pd/.a/project.md" ]; then
    while IFS= read -r l; do
      l=${l%$'\r'}
      case "$l" in
        "docs:"*) v=${l#docs:}; v=${v# }; [ -n "$v" ] && dkey=$v;;
        "docs_root:"*) v=${l#docs_root:}; v=${v# }; v=${v%/}; [ -n "$v" ] && drkey=$v;;
      esac
    done < "$pd/.a/project.md"
    docs=${dkey:-${drkey:-_docs}}
  fi
  for f in "$pd/$docs/activity"/*/*/*.md; do
    [ -f "$f" ] || continue
    if [ -z "$newest" ] || [ "$f" -nt "$newest" ]; then newest=$f; fi
  done
  set -f
  [ -n "$newest" ] || return
  while IFS= read -r l && [ "$c" -lt 40 ]; do
    c=$((c+1)); l=${l%$'\r'}
    case "$l" in "Feature:"*) [ -z "$title" ] && title=${l#Feature: };; "Phase:"*) [ -z "$phase" ] && phase=${l#Phase: };; esac
    [ -n "$title" ] && [ -n "$phase" ] && break
  done < "$newest"
  case "$phase" in Closed*|"") return;; esac
  cur="\"${title:0:80}\" (Phase ${phase%% *})"
}
opentask

ctx="A Skill breakdown hook: this message matched ($why)."
[ -n "$cur" ] && ctx="$ctx Open work, for reference only; what the user just said wins where they differ: $cur."
ctx="$ctx Before any tool call, make the first block of your reply a heading line Breakdown followed by five indented labelled lines, each on its own line, and nothing else in the block. Print the whole block inside a fenced code block (three backticks, no language) so the line breaks and indentation survive the chat's markdown. Task: <new major task | continuation of \"<open work>\" | subtask of \"<open work>\" | side task>. Sub-tasks: <N>, then the N asks numbered one per line as short phrases of the user's words, never run together in one line. Read as: one line per misheard or informal term, \"term\" = what you took it to be, plus any scope you chose that the user did not state, or: nothing to resolve. My plan: one plain line, what you understood the user wants and what you will do first, in your own words (no more than one sentence each). Next: <continuing | breaking this down>. N counts only the asks the user made in their own words; pasted text, logs, lists and quoted output are material, never sub-tasks, and your own answer items are never counted. A side task is only a short unrelated interruption while open work carries on; a separate piece of work with its own deliverable is a new major task. Use the task-continuity call you already make under turn.md item 2; do not decide it twice. If the message is one ask or one deliverable, set Next to continuing and carry on. Otherwise set Next to breaking this down and run the a:breakdown skill, which ends with a brief and a stop."
ctx=${ctx//\\/\\\\}; ctx=${ctx//\"/\\\"}
printf '{"systemMessage":"The A Skill: this seems to be a big one. Let me break this down properly.","hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"%s"}}' "$ctx"
exit 0
