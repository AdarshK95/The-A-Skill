#!/bin/bash
# The A Skill monitor. Claude Code runs this after every tool and sends the tool call as JSON on standard input.
# It warns the model (once each) when: more than 20 files were changed, the same tool call was made 5 times in a row,
# or the cost the status line saved passes 5, 10 or 50 dollars. The texts are in monitor.md, next to this file.
# It also labels a task's A-OUT report (section 4 below) and says, once per file, when a file is read whole again with nothing
# changed (section 5), both feature 16.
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

# 4. a task's A-OUT report (feature 16): when the LAST line of a Bash or PowerShell command's output is  A-OUT-FILE: <path>  the
# report file is checked once and labelled for the model (correct format with its head, or SCHEMA MISMATCH); a mismatch is also
# told to the user (a systemMessage). Costs one substring test when the marker is not in the input; the A-OUT library is
# sourced only when it is. The marker in the command's own text (a heredoc that writes a task) does not count: the OUTPUT
# decides. Fails open: an output it cannot read is skipped, with one notice for the user.
um=""
case "$tn" in
  Bash|PowerShell)
    if [[ $in == *"A-OUT-FILE: "* ]]; then
      ah=${CLAUDE_PLUGIN_ROOT:+$CLAUDE_PLUGIN_ROOT/hooks}; ah=${ah:-${0%/*}}; ah=${ah//\\//}
      IN=$in; SID=$s; HOOK=monitor
      . "$ah/aout-lib.sh"
      if aout_obj "$IN" tool_response && tr=$REPLY && aout_str "$tr" stdout; then
        aout_text "$REPLY"; so=$REPLY
        while [[ $so == *$'\n' || $so == *' ' || $so == *$'\r' ]]; do so=${so%?}; done
        last=${so##*$'\n'}; last=${last%$'\r'}
        if [[ $last == "A-OUT-FILE: "?* ]]; then
          ap=${last#A-OUT-FILE: }
          if aout_in_runs "$ap"; then
            apn=$REPLY
            if [ ! -f "$apn" ]; then dfx="report file missing: $apn"
            else dfx=$(bash "$ah/aout-check.sh" --file "$apn"); rc=$?; case $rc in 0) dfx="";; 1) [ -n "$dfx" ] || ckfail=1;; *) dfx=""; ckfail=1;; esac; fi
            if [ -n "$ckfail" ]; then
              nt=$(aout_notice checker-monitor "the A-OUT checker failed or is missing (exit $rc), so a task report was not checked. Claude Code or the plugin files may have changed."); um=${nt#\{\"systemMessage\":\"}; um=${um%\"\}}
            elif [ -z "$dfx" ] && [ -f "$apn" ]; then
              aout_head "$apn"; aout_json "A-OUT report: correct format · $ap"$'\n'"$REPLY"; w="$w $REPLY"
            elif [ -n "$dfx" ]; then
              aout_json "A-OUT report: SCHEMA MISMATCH · ${dfx//$'\n'/; } · $ap. Read it with care, as a:report says; do not rerun the task."; w="$w $REPLY"
              aout_json "The A Skill: report $ap is SCHEMA MISMATCH (${dfx%%$'\n'*})."; um=$REPLY
            fi
          fi
        fi
      else
        nt=$(aout_notice shape-monitor "monitor could not read the output of a command that mentions an A-OUT report; the task report is not checked. Claude Code may have changed (the hooks were verified on $AOUT_VERIFIED)."); um=${nt#\{\"systemMessage\":\"}; um=${um%\"\}}
      fi
    fi;;
esac

# 5. a whole re-read of a file nothing has changed (feature 16, a:context): ONE advisory line per file, never a block. A read counts
# as "whole and complete" when it has no offset and no limit, starts at line 1 and returned every line (the Read tool can cut a
# large file short). The first such read leaves a marker; a later whole read while the file is NOT newer than the marker gets
# the line, once. A change by any tool, script or background job makes the file newer and starts again; a ranged or partial
# read never counts; hooks/reads-clear.sh forgets the markers when the conversation is compacted. Markers are per session
# and per agent (a subagent's read never counts for the main agent). Only a Read call reaches this code.
case "$tn" in
  Read)
    if [[ $ti != *'"offset"'* && $ti != *'"limit"'* ]]; then
      rf=${ti#*\"file_path\"}; rf=${rf#*\"}; rf=${rf%%\"*}; rf=${rf//\\\\//}
      nl_=${in#*\"numLines\"}; nl_=${nl_#*:}; nl_=${nl_%%[,\}]*}; nl_=${nl_// /}
      tl_=${in#*\"totalLines\"}; tl_=${tl_#*:}; tl_=${tl_%%[,\}]*}; tl_=${tl_// /}
      sl_=${in#*\"startLine\"}; sl_=${sl_#*:}; sl_=${sl_%%[,\}]*}; sl_=${sl_// /}
      if [ -n "$rf" ] && [[ $nl_ =~ ^[0-9]+$ && $tl_ =~ ^[0-9]+$ && $sl_ == 1 ]] && (( nl_ >= tl_ )); then
        ag=main; case "$in" in *'"agent_id":"'*) ag=${in#*\"agent_id\":\"}; ag=${ag%%\"*}; ag=${ag:0:12};; esac
        rk=${rf//[^A-Za-z0-9]/_}; rk=${rk: -120}; rm_="/tmp/a-skill-rd-$s-${ag//[^A-Za-z0-9]/}-$rk"
        if [ -f "$rm_" ] && [ -f "$rf" ] && ! [ "$rf" -nt "$rm_" ]; then
          if [ ! -f "$rm_.n" ]; then : > "$rm_.n"; w="$w You read ${rf##*/} in full earlier in this conversation and it has not changed since: the copy above is current."; fi
        else
          : > "$rm_"; rm -f "$rm_.n" 2>/dev/null
        fi
      fi
    fi;;
esac

out=""
[ -n "$w" ] && out="\"hookSpecificOutput\":{\"hookEventName\":\"PostToolUse\",\"additionalContext\":\"$w\"}"
[ -n "$um" ] && out="${out:+$out,}\"systemMessage\":\"$um\""
[ -n "$out" ] && printf '{%s}' "$out"
exit 0
