#!/bin/bash
# The A Skill status line. Claude Code runs this and sends session data as JSON on standard input.
# It prints one line (model, context used, cost) and saves the figures for the hooks to read:
# /tmp/a-skill-status-<session_id> holds four fields: used-percent remaining-percent window-size cost.
# Bash builtins only (a program started per call is slow on Windows).
IFS= read -r -d '' in
in=${in//$'\n'/ }; in=${in//$'\r'/ }
# g <key>: the value after "key": up to the next comma or brace, without spaces or quotes
g() { local v="${in#*\"$1\":}"; [ "$v" = "$in" ] && { REPLY=""; return; }; v=${v%%[,\}]*}; v=${v//\"/}; while [ "${v# }" != "$v" ]; do v=${v# }; done; while [ "${v% }" != "$v" ]; do v=${v% }; done; REPLY=$v; }
g session_id; s=$REPLY
g remaining_percentage; rem=$REPLY
g context_window_size; size=$REPLY
g total_cost_usd; cost=$REPLY
g display_name; model=$REPLY
case "$rem" in ''|*[!0-9.]*) used=-1; rem="-";; *) used=$((100 - ${rem%%.*}));; esac
case "$size" in ''|*[!0-9]*) size="-";; esac
case "$cost" in ''|*[!0-9.]*) cost=0;; esac
[ -n "$s" ] && printf '%s %s %s %s\n' "$used" "$rem" "$size" "$cost" > "/tmp/a-skill-status-$s"
sz=""
if [ "$size" != "-" ]; then if [ "$size" -ge 1000000 ]; then sz=" of $((size/1000000))M"; else sz=" of $((size/1000))k"; fi; fi
if [ "$used" -ge 0 ]; then ctx="ctx ${used}%${sz}"; else ctx="ctx -"; fi
d=${cost#*.}; [ "$d" = "$cost" ] && d="00"; d="${d}00"; d=${d:0:2}
printf '%s | %s | $%s.%s\n' "${model:-Claude}" "$ctx" "${cost%%.*}" "$d"
