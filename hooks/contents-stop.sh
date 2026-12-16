#!/bin/bash
# Stop: at the end of a turn, brings the contents block of every file edited this session up to date (hooks/contents.sh
# does the work), and shows the user one line: "contents updated: main.py (+2)", or why a file was not updated.
# The edited files come from /tmp/a-skill-files-<session>, which hooks/monitor.sh writes. A file whose stamp says it was
# handled and has not changed since costs no process at all. A file the finder cannot read ("no definitions found") is
# handed once to the cheap-model repair (hooks/contents-repair.sh); every other failure marks the file stale, so that the
# agent searches it normally. Writes only through contents.sh, which proves that the text outside the block is unchanged.
# A learning or repair run (A_SKILL_LEARNING) never touches a file. Bash builtins in the normal path.
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' in
here="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks"; here=${here//\\//}
. "$here/contents.sh"
json_str "$in" session_id || exit 0
s=$REPLY; case "$s" in ''|*[!A-Za-z0-9_-]*) exit 0;; esac
lf="$cx_state/a-skill-files-$s"; [ -f "$lf" ] || exit 0
stale="$cx_state/a-skill-contents-stale-$s"; handled="$cx_state/a-skill-contents-handled-$s"
upd=""; fail=""
while IFS= read -r raw || [ -n "$raw" ]; do
  [ -n "$raw" ] || continue
  # monitor.sh stores the path as the JSON text, so a Windows path has doubled backslashes: pairs become /, and a path
  # that still holds a backslash (é, \") cannot be read exactly and is skipped, never guessed
  q=${raw//\\\\//}; case "$q" in *\\*) continue;; esac
  path_norm "$q"; p=$REPLY
  case "$p" in /*|?:*) ;; *) continue;; esac
  [ -f "$p" ] || continue
  if cx_list_has "$handled" "$p"; then
    cx_stamp_fresh "$s" "$p" && continue
    cx_stamp_fresh "$s" "$p" .failed && continue
  fi
  cx_run write "$p"; rc=$?
  cx_list_add "$handled" "$p"
  name=${CX_F#"$CX_PD"/}; [ -n "$CX_PD" ] && [ "$name" != "$CX_F" ] || name=${p##*/}
  reason=""
  case $rc in
    0) cx_stamp_touch "$s" "$p"; cx_stamp_drop "$s" "$p" .failed; cx_list_del "$stale" "$p"
       case "$CX_MSG" in written:*) d=${CX_MSG##*, }; d=${d%)}; upd+="${upd:+, }$name ($d)";; esac;;
    2) cx_stamp_touch "$s" "$p";;
    1) case "$CX_MSG" in
         *"(changed while the block was built)") cx_list_del "$handled" "$p";;   # another writer; the next Stop retries
         *"(no definitions found)")
           reason="no definitions found"
           if [ -f "$here/contents-repair.sh" ]; then
             . "$here/contents-repair.sh"
             if cr_repair "$s" "$p"; then
               cx_stamp_touch "$s" "$p"; cx_stamp_drop "$s" "$p" .failed; cx_list_del "$stale" "$p"; reason=""
               cst="cost n/a"; printf -v cc '%.4f' "$CR_COST" 2>/dev/null && cst="cost $"$cc
               upd+="${upd:+, }$name (by model, defs $CR_DEFS, $cst)"
             else reason=$CR_WHY; fi
           fi;;
         *) reason=${CX_MSG#*(}; reason=${reason%)};;
       esac;;
    *) reason=${CX_MSG#error: };;
  esac
  if [ -n "$reason" ]; then
    cx_list_add "$stale" "$p"; cx_stamp_touch "$s" "$p" .failed
    fail+="${fail:+$'\n'}The A Skill: contents not updated: $name ($reason); the agent will use search"
  fi
done < "$lf"
out=""
[ -n "$upd" ] && out="The A Skill: contents updated: $upd"
[ -n "$fail" ] && out+="${out:+$'\n'}$fail"
[ -n "$out" ] || exit 0
learn_esc "$out"; printf '{"systemMessage":"%s"}' "$REPLY"
exit 0
