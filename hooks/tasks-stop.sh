#!/bin/bash
# Stop (feature 23): blocks the end of a turn ONCE while a feature file this session edited has a Tasks row the user has
# not been given: State "new" (an ask written but not acted on) or "result not shown" (a finished side task whose result
# is not in a reply yet). Never blocks on running, waiting for you, queued, done or dropped by you, and never twice in a
# row (stop_hook_active). The files are the feature files ("/activity/", ".md") in the early store
# /tmp/a-skill-files-<session> that hooks/monitor.sh writes, read the way contents-stop.sh reads it. A Tasks table it
# cannot read (header not the template's, an unknown State, a file it cannot open) never blocks: it is said once per
# session. Writes nothing but that notice marker. Bash builtins only. Tested by tests/tasks-stop-fixtures.sh.
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' in
here=${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks; here=${here//\\//}
. "$here/portable.sh"
. "$here/aout-lib.sh"
state=${TS_STATE_DIR:-/tmp}
json_str "$in" session_id || exit 0
s=$REPLY; case "$s" in ''|*[!A-Za-z0-9_-]*) exit 0;; esac
[[ $in == *'"stop_hook_active":true'* || $in == *'"stop_hook_active": true'* ]] && exit 0
lf="$state/a-skill-files-$s"; [ -f "$lf" ] || exit 0
hdr='| T | Ask | Kind | Parent | From | Owner | State | Result or where |'
open="" bad=""
while IFS= read -r raw || [ -n "$raw" ]; do
  [ -n "$raw" ] || continue
  # monitor.sh stores the path as JSON text: a Windows path has doubled backslashes (contents-stop.sh does the same)
  q=${raw//\\\\//}; case "$q" in *\\*) continue;; esac
  path_norm "$q"; f=$REPLY
  case "$f" in */activity/*.md) ;; *) continue;; esac
  [ -e "$f" ] || continue
  [ -r "$f" ] || { bad="$bad ${f##*/}"; continue; }
  intasks=0 seenhdr=0
  while IFS= read -r l || [ -n "$l" ]; do
    l=${l%$'\r'}
    case "$l" in
      "## Tasks"*) intasks=1; continue;;
      "## "*) [ "$intasks" = 1 ] && break; continue;;
    esac
    [ "$intasks" = 1 ] || continue
    [[ $l == '|'* ]] || continue
    if [ "$seenhdr" = 0 ]; then
      [ "$l" = "$hdr" ] && { seenhdr=1; continue; }
      bad="$bad ${f##*/}"; break
    fi
    [[ $l == '| ---'* ]] && continue
    # T is the first cell, State the next to last: read from both ends, so a "|" inside the Ask text changes nothing
    t=${l#|}; t=${t%%|*}; t=${t// /}
    r=${l%|}; r=${r%"${r##*[! ]}"}; r=${r%|}; r=${r%|*}; st=${r##*|}
    st=${st#"${st%%[! ]*}"}; st=${st%"${st##*[! ]}"}
    case "$st" in
      new|"result not shown") open="$open $t";;
      running|"waiting for you"|queued|done|"dropped by you") ;;
      *) bad="$bad ${f##*/}"; break;;
    esac
  done < "$f"
done < "$lf"
note=""
if [ -n "$bad" ] && [ ! -f "$state/a-skill-tasks-note-$s" ]; then
  : > "$state/a-skill-tasks-note-$s" 2>/dev/null
  aout_json "The A Skill: could not read the Tasks table in$bad, so asks left open there are not checked at the end of a turn."
  note=$REPLY
fi
if [ -n "$open" ]; then
  aout_json "Tasks rows$open are new (not acted on) or hold a result the user has not been shown. Before you end: for each new one, read ${here%/hooks}/skills/breakdown/inflight.md and follow it; put each finished result in your reply and set its row to done; set a row to waiting for you when it waits on the user. Do not redo finished work."
  if [ -n "$note" ]; then printf '{"decision":"block","reason":"%s","systemMessage":"%s"}' "$REPLY" "$note"
  else printf '{"decision":"block","reason":"%s"}' "$REPLY"; fi
elif [ -n "$note" ]; then
  printf '{"systemMessage":"%s"}' "$note"
fi
exit 0
