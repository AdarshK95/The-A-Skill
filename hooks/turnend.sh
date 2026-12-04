#!/bin/bash
# Stop: at the end of every reply, shows the user one line: "Cost: $20.00 + $2.00. Context: 68K + 2K" (the session total
# and this turn's part). Nothing is guessed: a cost that does not exist says "n/a" with the reason.
#   cost: Claude Code's own figures only (the status line's saved figure, else its last cost-state, per model, never
#   crossing one model's cost to another); context: the last API response's usage in the transcript
#   (input + cache creation + cache read, the formula Claude Code uses).
# The line is a systemMessage: it is not added to the model's context, so it costs the model no tokens.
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

# cost, in cents. The status line's saved figure when it ran (live, exact). Otherwise worked out from the transcript's own
# token usage at each model's own price, and a price is learned only from Claude Code's saved costs for that same model
# (hooks/learn-prices.awk fits it from the saved cost-state records in this project's transcripts, and it is cached for an
# hour). Never a price kept here, never one model's price used for another: a model whose price cannot be learned makes the
# cost n/a, with the reason. Claude Code's last saved total is used when it is larger (it also counts sub-agent work).
cents=""; why_cost="Claude Code has saved no cost for this session yet"; approx=""
sf="$state/a-skill-status-$s"
if [ -f "$sf" ]; then
  read -r u r z c < "$sf"
  if [[ $c =~ ^[0-9]+(\.[0-9]*)?$ ]]; then ci=${c%%.*}; cd=${c#*.}; [ "$cd" = "$c" ] && cd=00; cd="${cd}00"; cd=${cd:0:2}; c1=$((10#$ci*100+10#$cd)); [ "$c1" -gt 0 ] && cents=$c1; fi
fi
if [ -z "$cents" ] && [ -n "$tp" ] && [ -f "$tp" ]; then
  models=$(grep '"type":"assistant"' "$tp" | grep -o '"model":"[^"]*"' | sort -u | sed 's/"model":"\(.*\)"/\1/' | grep -v '^<synthetic>$')
  pc="$state/a-skill-prices"; fresh=""; [ -f "$pc" ] && [ -n "$(find "$pc" -mmin -60 2>/dev/null)" ] && fresh=1
  rt=""; miss=""
  for m in $models; do
    line=""; [ -f "$pc" ] && [ -n "$fresh" ] && line=$(grep -m1 "^$m " "$pc")
    if [ -z "$line" ]; then
      r=$(grep -h '^{"type":"cost-state"' "${tp%/*}"/*.jsonl 2>/dev/null | awk -v m="$m" -f "${0%/*}/learn-prices.awk")
      [ -n "$r" ] && [ "$r" != NA ] && line="$m $r" || line="$m NA"
      { [ -f "$pc" ] && grep -v "^$m " "$pc"; printf '%s\n' "$line"; } > "$pc.tmp" 2>/dev/null && mv "$pc.tmp" "$pc" 2>/dev/null
    fi
    if [ "${line#"$m "}" = NA ]; then miss="${miss:+$miss, }$m"; else rt="$rt${rt:+;}$line"; fi
  done
  est=""
  if [ -n "$miss" ]; then why_cost="Claude Code has too few saved costs for $miss to learn its price from"
  elif [ -n "$rt" ]; then
    est=$(grep '"type":"assistant"' "$tp" | awk -v rt="$rt" '
      function g(k,  v) { if (match($0, "\"" k "\": *[0-9]+")) { v = substr($0, RSTART, RLENGTH); sub(/.*: */, "", v); return v + 0 } return 0 }
      BEGIN { n = split(rt, a, ";"); for (i = 1; i <= n; i++) { split(a[i], f, " "); r[f[1]] = f[2] " " f[3] " " f[4] " " f[5] } }
      { if (!match($0, /"id":"msg_[A-Za-z0-9]+"/)) next; id = substr($0, RSTART + 6, RLENGTH - 7)
        mm = ""; if (match($0, /"model":"[^"]+"/)) mm = substr($0, RSTART + 9, RLENGTH - 10)
        M[id] = mm; A[id] = g("input_tokens"); B[id] = g("output_tokens"); C[id] = g("cache_read_input_tokens"); D[id] = g("cache_creation_input_tokens") }
      END { t = 0; for (id in M) { if (A[id] + B[id] + C[id] + D[id] == 0 || !(M[id] in r)) continue
              split(r[M[id]], p, " "); t += (A[id] * p[1] + B[id] * p[2] + C[id] * p[3] + D[id] * p[4]) / 1000000 }
            if (t > 0) printf "%d", t * 100 + 0.5 }')
    [[ $est =~ ^[0-9]+$ ]] || est=""
  fi
  saved=""
  cs=$(grep '^{"type":"cost-state"' "$tp" | tail -n 1)
  if [ -n "$cs" ] && [[ $cs != *'"hasUnknownModelCost":true'* ]]; then
    c=$(printf '%s' "$cs" | grep -o '"totalCostUSD": *[0-9.]*' | grep -o '[0-9.]*$')
    ok=1; for m in $models; do [[ $cs == *"\"$m\":{"* ]] || ok=""; done
    if [ -n "$ok" ] && [[ $c =~ ^[0-9]+(\.[0-9]*)?$ ]]; then ci=${c%%.*}; cd=${c#*.}; [ "$cd" = "$c" ] && cd=00; cd="${cd}00"; cd=${cd:0:2}; saved=$((10#$ci*100+10#$cd)); fi
  fi
  if [ -n "$est" ] && { [ -z "$saved" ] || [ "$est" -gt "$saved" ]; }; then cents=$est; approx="~"
  elif [ -n "$saved" ]; then cents=$saved
  elif [ -n "$est" ]; then cents=$est; approx="~"; fi
  [ "${cents:-0}" -gt 0 ] || cents=""
fi

# the last turn's figures, to show the change
lf="$state/a-skill-last-$s"; ptok=""; pcents=""
[ -f "$lf" ] && read -r ptok pcents < "$lf"
k() { local n=$1; if [ "$n" -ge 1000 ]; then printf '%sK' "$((n/1000))"; else printf '%s' "$n"; fi; }
usd() { printf '$%s.%02d' "$(($1/100))" "$(($1%100))"; }

# The line: "Cost: $20.00 + $2.00. Context: 68K + 2K". A cost that does not exist says so and why; no context figure: that part is left out.
parts=""
if [ -n "$cents" ]; then
  cost="Cost: $approx$(usd "$cents")"
  [[ $pcents =~ ^[0-9]+$ ]] && [ "$cents" -gt "$pcents" ] && cost="$cost + $approx$(usd $((cents-pcents)))"
  parts="$cost"
else parts="Cost: n/a ($why_cost)"; fi
if [ -n "$tok" ]; then
  ctx="Context: $(k "$tok")"
  if [[ $ptok =~ ^[0-9]+$ ]]; then
    if [ "$tok" -gt "$ptok" ]; then ctx="$ctx + $(k $((tok-ptok)))"; elif [ "$tok" -lt "$ptok" ]; then ctx="$ctx - $(k $((ptok-tok)))"; fi
  fi
  if [ -n "$parts" ]; then parts="$parts. $ctx"; else parts="$ctx"; fi
fi

printf '%s %s' "${tok:-x}" "${cents:-x}" > "$lf" 2>/dev/null
msg="The A Skill: $parts"
msg=${msg//\/\\}; msg=${msg//\"/\\\"}
printf '{"systemMessage":"%s"}' "$msg"
exit 0
