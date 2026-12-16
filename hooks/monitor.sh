#!/bin/bash
# The A Skill monitor. Claude Code runs this after every tool and sends the tool call as JSON on standard input.
# It warns the model (once each) when: more than 20 files were changed, the same tool call was made 5 times in a row,
# or the cost the status line saved passes 5, 10 or 50 dollars. The texts are in monitor.md, next to this file.
# Written with Bash builtins only: a program started per call is slow on Windows (about 1 second for 25 of them).
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' in
in=${in//$'\n'/ }; in=${in//$'\r'/ }
case "$in" in *'"tool_input"'*) ;; *) exit 0;; esac
x=${in#*\"session_id\"}; x=${x#*\"}; s=${x%%\"*}
x=${in#*\"tool_name\"}; x=${x#*\"}; tn=${x%%\"*}
ti=${in#*\"tool_input\"}; ti=${ti%%\"tool_response\"*}; ti=${ti%%\"tool_use_id\"*}
if [ -n "$CLAUDE_PLUGIN_ROOT" ]; then mf="$CLAUDE_PLUGIN_ROOT/hooks/monitor.md"; else mf="${0%/*}/monitor.md"; fi
w=""

# 1. scope: more than 20 different files changed
case "$tn" in
  Edit|Write|MultiEdit|NotebookEdit)
    fp=${ti#*\"file_path\"}
    [ "$fp" = "$ti" ] && fp=${ti#*\"notebook_path\"}
    if [ "$fp" != "$ti" ]; then
      fp=${fp#*\"}; fp=${fp%%\"*}
      f="/tmp/a-skill-files-$s"
      if [ ! -f "$f" ] || ! grep -qxF -- "$fp" "$f"; then
        printf '%s\n' "$fp" >> "$f"
        n=$(wc -l < "$f"); n=${n// /}
        if [ "$n" -gt 20 ] && [ ! -f "/tmp/a-skill-warn-scope-$s" ]; then
          : > "/tmp/a-skill-warn-scope-$s"; w="$w $(grep '^scope|' "$mf" | cut -d'|' -f2-)"
        fi
      fi
    fi;;
esac

# 2. loop: the same tool call 5 times in a row
sig="$tn:${#ti}:${ti:0:60}:${ti: -60}"
rf="/tmp/a-skill-recent-$s"; hist=()
if [ -f "$rf" ]; then while IFS= read -r l; do hist+=("$l"); done < "$rf"; fi
hist+=("$sig")
while [ "${#hist[@]}" -gt 5 ]; do hist=("${hist[@]:1}"); done
printf '%s\n' "${hist[@]}" > "$rf"
same=1; for l in "${hist[@]}"; do [ "$l" = "$sig" ] || same=0; done
lf="/tmp/a-skill-warn-loop-$s"
if [ "${#hist[@]}" -eq 5 ] && [ "$same" -eq 1 ]; then
  if [ ! -f "$lf" ]; then : > "$lf"; w="$w $(grep '^loop|' "$mf" | cut -d'|' -f2-)"; fi
elif [ -f "$lf" ]; then rm -f "$lf"; fi

# 3. cost: the figure the status line saved (an estimate)
sf="/tmp/a-skill-status-$s"; cf="/tmp/a-skill-warn-cost-$s"
if [ -f "$sf" ]; then
  read -r _u _r _z cost < "$sf"
  c=${cost%%.*}; case "$c" in ''|*[!0-9]*) c=0;; esac
  ct=0; [ "$c" -ge 5 ] && ct=5; [ "$c" -ge 10 ] && ct=10; [ "$c" -ge 50 ] && ct=50
  cl=0; [ -f "$cf" ] && read -r cl < "$cf"
  if [ "$ct" -gt "$cl" ]; then printf '%s' "$ct" > "$cf"; w="$w $(grep "^cost$ct|" "$mf" | cut -d'|' -f2-)"; fi
fi

[ -n "$w" ] && printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"%s"}}' "$w"
exit 0
