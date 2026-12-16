#!/bin/bash
# PostToolUse: the automatic log of tool calls (ECC's "observations"), and the trigger for the analysis.
# The log is small, lives in the learning folder, and is deleted after each analysis; it is never archived.
# Same shape as ECC: the tool name, the input and the output, cut short. Unlike ECC (which masks secrets),
# a call that may hold a secret is dropped from the log entirely. Bash builtins only (about 40 ms).
# Trigger as ECC: at least 20 logged calls and at least 5 minutes since the last analysis; then analyse.sh
# runs detached in the background (one at a time) and also analyses the agent's own notes.
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' in
in=${in//$'\n'/ }; in=${in//$'\r'/ }
here="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks"; here=${here//\\//}
. "$here/learn-lib.sh"
learn_init || exit 0
x=${in#*\"tool_name\"}; x=${x#*\"}; tn=${x%%\"*}
ti=${in#*\"tool_input\"}; ti=${ti%%\"tool_response\"*}; ti=${ti%%\"tool_use_id\"*}
tr=${in#*\"tool_response\"}; tr=${tr%%\"tool_use_id\"*}; tr=${tr%%\"duration_ms\"*}
ti=${ti:0:1000}; tr=${tr:0:1000}
lc "$ti"; lcx=$REPLY; lc "$tr"; lcx=$lcx$REPLY
case "$lcx" in
  *password*|*secret*|*authorization*|*credential*|*api_key*|*api-key*|*apikey*|*token=*|*token:*|*token\"*:*|*"private key"*|*ghp_*|*akia*|*[!a-z0-9]sk-[a-z0-9]*)
    ti="<dropped: may hold a secret>"; tr="";;
esac
printf -v now '%(%s)T' -1 2>/dev/null || now=$(date +%s)
printf '%s|%s|%s|%s\n' "$now" "$tn" "$ti" "$tr" >> "$ld/tool-log.txt"
c=0; [ -f "$ld/.count" ] && read -r c < "$ld/.count"
case "$c" in ''|*[!0-9]*) c=0;; esac
c=$((c+1)); printf '%s' "$c" > "$ld/.count"
if [ "$c" -gt 400 ]; then tail -n 200 "$ld/tool-log.txt" > "$ld/tool-log.t" && mv "$ld/tool-log.t" "$ld/tool-log.txt"; printf '200' > "$ld/.count"; c=200; fi
if [ "$c" -ge 20 ] && [ ! -d "$ld/.lock" ]; then
  last=0; [ -f "$ld/.last" ] && read -r last < "$ld/.last"
  case "$last" in ''|*[!0-9]*) last=0;; esac
  if [ $((now - last)) -ge 300 ]; then
    A_SKILL_LEARNING=1 nohup bash "$here/analyse.sh" > /dev/null 2>&1 < /dev/null &
  fi
fi
exit 0
