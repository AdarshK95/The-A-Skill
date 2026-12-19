#!/bin/bash
# UserPromptSubmit: decides, with no model call, whether a message must be read as a break-down first.
# Any one signal fires it (OR): size, a run-on sentence, a list, many "also"-style joins, several questions, or
# thinking-out-loud markers. Code blocks are ignored, and so is a marked paste when the user also typed words. Slash commands
# and "skip breakdown" never fire it, except that every message sent while the agent works (commands too; read from the
# transcript, feature 23) fires the mid-run text that points to skills/breakdown/inflight.md.
# When it fires, the text it injects tells the agent to print one first line (what the message is, how many tasks,
# what it read the user's words as) and names the open work as a reference only: the new message wins as the reading of the
# ask, never as leave to drop that work.
# A short message right after a fire (not a mid-run fire) is taken as the answer and does not fire again. Every message adds one numbers-only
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
. "$here/typed.sh"

IFS= read -r -d '' in
[[ $in == *\"prompt\"* ]] || exit 0
if [[ $in == *\"session_id\"* ]]; then s=${in#*\"session_id\"}; s=${s#*:}; s=${s#*\"}; s=${s%%\"*}; s=${s//[^A-Za-z0-9_-]/}; s=${s:0:64}; fi
[ -n "$s" ] || s=nosession
cw=""; if [[ $in == *\"cwd\"* ]]; then cw=${in#*\"cwd\"}; cw=${cw#*:}; cw=${cw#*\"}; cw=${cw%%\"*}; cw=${cw//\\\\//}; fi
trp=""; if [[ $in == *\"transcript_path\"* ]]; then trp=${in#*\"transcript_path\"}; trp=${trp#*:}; trp=${trp#*\"}; trp=${trp%%\"*}; trp=${trp//\\\\//}; fi
p=${in#*\"prompt\"}; p=${p#*:}; p=${p#*\"}
p=${p:0:60000}
p=${p//\\\\/$'\x01'}; p=${p//\\\"/$'\x02'}; p=${p%%\"*}       # the prompt string, up to its closing quote
p=${p//\\r/}; p=${p//\\t/ }; p=${p//\\n/$'\n'}; p=${p//$'\x02'/\"}; p=${p//$'\x01'/\\}
while [[ $p == *'```'*'```'* ]]; do                          # drop fenced code
  pre=${p%%'```'*}; rest=${p#*'```'}; rest=${rest#*'```'}; p="$pre"$'\n'"$rest"
done
# a paste the host marks (<pasted_content ...> ... </pasted_content ...>, VS Code) is material: when the user also typed
# words outside it, the message is sized by those words; a message that is only a paste is sized whole (feature 23, R7)
if [[ $p == *'<pasted_content'*'</pasted_content'* ]]; then
  q=$p; typed=""
  while [[ $q == *'<pasted_content'*'</pasted_content'* ]]; do
    pre=${q%%'<pasted_content'*}; rest=${q#*'</pasted_content'}; rest=${rest#*'>'}; typed+="$pre"$'\n'; q=$rest
  done
  typed+="$q"
  [[ $typed == *[![:space:]]* ]] && p=$typed
fi

a_now %s; now=$REPLY
words=0 long=0 n=0 j=0 q=0 th=0 fired=N reason=quiet log=""
if [ -n "$BD_LOG" ]; then log=$BD_LOG
else [ -f "$here/learn-lib.sh" ] && { . "$here/learn-lib.sh"; learn_init && log="$ld/breakdown.log"; }; fi
logit() { [ -n "$log" ] && printf '%s words=%s sentence=%s list=%s joins=%s questions=%s thinking=%s fired=%s %s\n' "$now" "$words" "$long" "$n" "$j" "$q" "$th" "$fired" "$reason" >> "$log" 2>/dev/null; }
trap logit EXIT

# feature 23: a message sent while the agent works. Claude Code writes it to the transcript as a queued_command attachment
# with origin human before this hook runs; a fresh message is a user entry. Walk back over the last 40 lines (one bounded
# read), skipping bookkeeping lines: a human queued_command first means mid-run; a user or assistant entry first means fresh.
# Anything unexpected is fresh (today's behaviour); a transcript named but unreadable is logged, never shown.
# The very first message of a chat has no transcript yet: nothing is read and nothing is said.
midrun=N note=""
if [ -n "$trp" ]; then
  if [ -r "$trp" ]; then
    # The newest entries are almost always small, so: one tail of the last 16 KB, walked from the newest line with bash
    # string operations (a program start costs 150-300 ms on Windows); only when that window holds no deciding line,
    # one tail and one awk over the last 256 KB (real lines reach 600 KB; reading whole lines in bash took seconds).
    # A line cut at the start of a window does not begin with "{" and is dropped.
    dec=0; x=$(tail -c 16384 "$trp" 2>/dev/null); [[ ${x:0:1} == "{" ]] || x=${x#*$'\n'}
    while [ -n "$x" ]; do
      l=${x##*$'\n'}; if [[ $x == *$'\n'* ]]; then x=${x%$'\n'*}; else x=""; fi
      if [[ $l == *'"attachment":{"type":"queued_command"'* ]]; then
        [[ $l == *'"origin":{"kind":"human"}'* ]] && { midrun=Y; dec=1; break; }
        continue
      fi
      [[ $l == *'"type":"user"'* || $l == *'"type":"assistant"'* ]] && { dec=1; break; }
    done
    x=""
    if [ "$dec" = 0 ]; then
      midrun=$(tail -c 262144 "$trp" 2>/dev/null | awk 'NR > 1 || substr($0, 1, 1) == "{" {
        if (index($0, "\"attachment\":{\"type\":\"queued_command\"")) { if (index($0, "\"origin\":{\"kind\":\"human\"}")) k = "Y"; next }
        if (index($0, "\"type\":\"user\"") || index($0, "\"type\":\"assistant\"")) k = "N" }
        END { print (k == "Y") ? "Y" : (k == "N") ? "N" : "U" }')
      if [ "$midrun" = U ]; then                             # nothing decided in 256 KB: a format change, logged only
        midrun=N
        printf '%s format\n' "$s" >> "$state/breakdown-transcript.log" 2>/dev/null
      fi
      [ "$midrun" = Y ] || midrun=N
    fi
  elif [ -e "$trp" ]; then
    # a transcript that exists but cannot be opened: logged only, and the message is treated as new (no message to the user)
    printf '%s unreadable\n' "$s" >> "$state/breakdown-transcript.log" 2>/dev/null
  fi   # no transcript yet (the first message of a chat): nothing to read, nothing to say
fi
quiet() { reason=$1; [ -n "$note" ] && printf '{"systemMessage":"%s"}' "$note"; exit 0; }
t=${p#"${p%%[![:space:]]*}"}
lc "$p"; low=$REPLY
[[ $low == *"skip breakdown"* || $low == *"no breakdown"* || $low == *"skip the breakdown"* ]] && quiet skipped
a_not_typed "$t" && quiet agent                               # an agent's report or a task notice: not the user's words
if [ "$midrun" = Y ]; then                                    # every mid-run message, whatever its size, commands too
  fired=Y reason=midrun
  inf="${here%/hooks}/skills/breakdown/inflight.md"
  ctx="A Skill breakdown hook: this message was sent while you were working. Before any tool call, read $inf and follow it: sort the message against the running work, print its Mid-run message note in its own fenced block (never mixed into the reply text), record its Tasks row, and finish what you started; never stop, pause or drop the running work for it without the user's word."
  ctx=${ctx//\\/\\\\}; ctx=${ctx//\"/\\\"}
  printf '{"systemMessage":"The A Skill: sorting your message against the running work.","hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"%s"}}' "$ctx"
  exit 0
fi
[[ $t == /* ]] && quiet command                               # a command: the user chose the stage

set -f
hits=()
if [ "${#p}" -gt "$BD_CAP" ]; then
  words=big; hits+=("size over $BD_CAP characters")
else
  w=( $p ); words=${#w[@]}
  if [ "$words" -lt "$BD_ANSWER_WORDS" ] && [ -f "$state/a-skill-breakdown-$s" ]; then
    read -r ts < "$state/a-skill-breakdown-$s"
    [[ $ts =~ ^[0-9]+$ ]] && [ $((now - ts)) -lt "$BD_ANSWER_SECS" ] && quiet answer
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
[ "${#hits[@]}" -eq 0 ] && quiet quiet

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
[ -n "$cur" ] && ctx="$ctx Open work, for reference only; what the user just said wins as the reading of the ask, never as leave to drop that work (finish it first unless the user says to stop or pin it; ${here%/hooks}/skills/breakdown/inflight.md): $cur."
ctx="$ctx Before any tool call, make the first block of your reply a heading line Breakdown followed by four indented labelled lines, each on its own line, and nothing else in the block. Print the whole block inside a fenced code block (three backticks, no language) so the line breaks and indentation survive the chat's markdown. Task: <new major task | continuation of \"<open work>\" | subtask of \"<open work>\" | side task>. Sub-tasks: <N>, then the N asks numbered one per line as short phrases of the user's words, never run together in one line. Read as: one line per misheard or informal term, \"term\" = what you took it to be, plus any scope you chose that the user did not state, or: nothing to resolve. Next: <continuing | breaking this down>. Then, below the block and outside the fence, the Plan line as hooks/plan.md says. N counts only the asks the user made in their own words; pasted text, logs, lists and quoted output are material, never sub-tasks, and your own answer items are never counted. A side task is only a short unrelated interruption while open work carries on; a separate piece of work with its own deliverable is a new major task. Use the task-continuity call you already make under turn.md item 2; do not decide it twice. If the message is one ask or one deliverable, set Next to continuing and carry on. Otherwise set Next to breaking this down and run the a:breakdown skill, which ends with a brief and a stop."
ctx=${ctx//\\/\\\\}; ctx=${ctx//\"/\\\"}
# Display wording only (theme): the line the user sees is picked at random from a set that matches the message size.
# Tiers by word count: small < BD_TIER_MED, medium < BD_TIER_LARGE, large < BD_TIER_HUGE, very large above (or over BD_CAP).
# Keep every line free of double quotes and backslashes: it is printed inside JSON.
BD_TIER_MED=70; BD_TIER_LARGE=140; BD_TIER_HUGE=300
if [ "$words" = big ] || [ "$words" -ge "$BD_TIER_HUGE" ]; then
  tier=(
    "Yowza... that was a big one! Give me a moment to untangle all of this before I lose the plot. :)"
    "Whoa, that's quite a brain dump! Let me get everything in order. Don't want to miss the good bits!"
    "Well, someone had a lot on their mind! Ha! Let me break this mountain of thoughts into something manageable."
    "Okay... that's a LOT to unpack. Let me take this one step at a time."
    "Phew! Quite the download you've just handed me. Let me digest all of that properly."
    "Now THAT is a detailed prompt! Give me a moment. I want to make sure every little piece gets its attention."
    "Haha, where do we even begin? There's a whole lot here, so let me get my thoughts straight first."
    "Alright, big one! Let me get my head around the whole picture before diving in. Wouldn't want to jump the gun!")
elif [ "$words" -ge "$BD_TIER_LARGE" ]; then
  tier=(
    "Ooh, there's quite a bit packed in here. Let me break it down."
    "Now that's a detailed one! Let's make sure I don't miss anything."
    "Alright, quite the collection of thoughts! Time to bring some order to them."
    "There's a lot to connect here. Let me work through it piece by piece."
    "Okay, this deserves more than a quick glance. Let's get into the details."
    "Whoa, quite a few threads to follow! Let me sort through them."
    "That's a substantial amount to work with. Time to put the pieces together."
    "Right, let's roll up our sleeves. There's some proper thinking to do here.")
elif [ "$words" -ge "$BD_TIER_MED" ]; then
  tier=(
    "Hmm, there's a bit more going on here. Let me look closer."
    "Okay, now we're getting somewhere! Let me sort this out."
    "Quite a few things to consider. Give me a moment."
    "I see a few moving pieces here. Let's connect them."
    "Alright, there's some thinking involved in this one."
    "That's a fair bit to chew on. Let me dig in."
    "Interesting! Let me untangle these thoughts a little."
    "Not a quick one, this. Let's give it some proper attention.")
else
  tier=(
    "Alright, let's take a look at this."
    "Got it! Let me put my thinking cap on."
    "A little something to work with. Let's see."
    "Okay, I see where we're going with this."
    "Right then, let's make sense of this."
    "Not too much to unpack here. Let's get into it."
    "Alrighty, give me a moment to connect the dots."
    "I've got you. Let's work through this.")
fi
sm="The A Skill: ${tier[RANDOM % ${#tier[@]}]}"; [ -n "$note" ] && sm="$sm ${note#The A Skill: }"
printf '{"systemMessage":"%s","hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"%s"}}' "$sm" "$ctx"
exit 0
