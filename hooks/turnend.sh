#!/bin/bash
# Stop: at the end of every reply, shows the user one line: the session cost with this turn's part, and the context in
# use with its change since the last turn. Nothing is estimated and no window size is assumed:
#   cost, context percent and window size come from the figures The A Skill's status line saves from Claude Code's own
#   status line data (/tmp/a-skill-status-<session>: used% remaining% window cost); tokens come from the last API
#   response's usage in the transcript (input + cache creation + cache read, the formula Claude Code uses).
# A figure that is not available prints n/a and the reason. The line is a systemMessage: it is not added to the
# model's context, so it costs the model no tokens. Bash builtins plus grep and tail.
[ -n "$A_SKILL_LEARNING" ] && exit 0
state=${TE_STATE_DIR:-/tmp}
IFS= read -r -d '' in
[[ $in == *\"session_id\"* ]] || exit 0
s=${in#*\"session_id\"}; s=${s#*:}; s=${s#*\"}; s=${s%%\"*}; s=${s//[^A-Za-z0-9_-]/}; s=${s:0:64}
[ -n "$s" ] || exit 0
tp=""; if [[ $in == *\"transcript_path\"* ]]; then tp=${in#*\"transcript_path\"}; tp=${tp#*:}; tp=${tp#*\"}; tp=${tp%%\"*}; tp=${tp//\\\\//}; tp=${tp//\\//}; fi

# tokens in the context now: from the last assistant response's usage in the transcript
tok=""; why_tok="no usage found in the transcript"
if [ -n "$tp" ] && [ -f "$tp" ]; then
  l=$(tail -n 80 "$tp" | grep '"type":"assistant"' | grep '"usage"' | tail -n 1)
  if [ -n "$l" ]; then
    n=0; for k in input_tokens cache_read_input_tokens cache_creation_input_tokens; do
      v=$(printf '%s' "$l" | grep -o "\"$k\": *[0-9]*" | head -1 | grep -o '[0-9]*$'); [ -z "$v" ] && v=0; n=$((n+v))
    done
    [ "$n" -gt 0 ] && tok=$n
  fi
fi

# percent, window and cost: only from the status line's saved figures
used=""; size=""; cents=""; why_cost="the status line has not run in this window, so Claude Code gave no cost; if install-statusline.ps1 is already done, this window may not run a status line"
sf="$state/a-skill-status-$s"
if [ -f "$sf" ]; then
  read -r u r z c < "$sf"
  [[ $u =~ ^[0-9.]+$ && $u != "-1" ]] && used=${u%%.*}
  [[ $z =~ ^[0-9]+$ && $z -gt 0 ]] && size=$z
  if [[ $c =~ ^[0-9]+(\.[0-9]*)?$ ]]; then
    ci=${c%%.*}; cd=${c#*.}; [ "$cd" = "$c" ] && cd=00; cd="${cd}00"; cd=${cd:0:2}; cents=$((10#$ci*100+10#$cd))
  else why_cost="the status line has not reported a cost yet"; fi
fi

# the last turn's figures, to show the change
lf="$state/a-skill-last-$s"; ptok=""; pcents=""
[ -f "$lf" ] && read -r ptok pcents < "$lf"
k() { local n=$1 sg=""; [ "$n" -lt 0 ] && { sg="-"; n=$((-n)); }; if [ "$n" -ge 1000 ]; then printf '%s%sk' "$sg" "$((n/1000))"; else printf '%s%s' "$sg" "$n"; fi; }
usd() { printf '$%s.%02d' "$(($1/100))" "$(($1%100))"; }

if [ -n "$cents" ]; then
  cost="cost $(usd "$cents")"
  [[ $pcents =~ ^[0-9]+$ ]] && [ "$cents" -ge "$pcents" ] && cost="$cost + $(usd $((cents-pcents)))"
  cost="$cost est."
else cost="cost n/a ($why_cost)"; fi
if [ -n "$tok" ]; then
  ctx="context "; [ -n "$used" ] && ctx="${ctx}${used}% = "; ctx="$ctx$(k "$tok")"
  [[ $ptok =~ ^[0-9]+$ ]] && ctx="$ctx ($( [ "$tok" -ge "$ptok" ] && printf '+'; k $((tok-ptok))))"
  [ -n "$size" ] && ctx="$ctx of $(k "$size")"
else ctx="context n/a ($why_tok)"; fi

printf '%s %s' "${tok:-x}" "${cents:-x}" > "$lf" 2>/dev/null
msg="The A Skill: $cost · $ctx"
msg=${msg//\\/\\\\}; msg=${msg//\"/\\\"}
printf '{"systemMessage":"%s"}' "$msg"
exit 0
