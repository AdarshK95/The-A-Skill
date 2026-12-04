#!/bin/bash
# PreToolUse (Read): before the agent reads a code file that has a contents block, makes sure the block is fresh, and
# tells the agent to search normally when it is not. A fresh block costs nothing and prints nothing: the file's stamp
# (hooks/contents.sh) is compared with the file by a shell test, and no program is started. Only a stale or unchecked
# file takes the slow path (one contents.sh run). A file with no block is left alone (blocks are made for files the
# agent edits, and by the bulk command). A learning or repair run (A_SKILL_LEARNING) never touches a file.
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' in
case "$in" in *'"tool_input"'*) ;; *) exit 0;; esac
here="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks"; here=${here//\\//}
CX_LIGHT=1 . "$here/contents.sh"
json_str "$in" session_id || exit 0
s=$REPLY; case "$s" in ''|*[!A-Za-z0-9_-]*) exit 0;; esac
ti=${in#*\"tool_input\"}
json_str "$ti" file_path || exit 0
raw=$REPLY
case "${raw##*.}" in py) pre='#';; ts|tsx|js|jsx|mjs|cs) pre='//';; *) exit 0;; esac
case "$raw" in /*|[a-zA-Z]:*|\\\\*|~*) path_norm "$raw";;
  *) json_str "$in" cwd || exit 0; path_norm "$REPLY/$raw";;
esac
p=$REPLY
[ -f "$p" ] || exit 0
say() { learn_esc "$1"; printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","additionalContext":"%s"}}' "$REPLY"; exit 0; }
note="The A Skill: the contents block of ${p##*/} is out of date or could not be updated; search the file normally and do not trust its block."
stale="$cx_state/a-skill-contents-stale-$s"
# a file the Stop step could not update: say so, before anything else (a stamp must never hide it)
cx_list_has "$stale" "$p" && say "$note"
# fresh: its stamp is newer than the file
cx_stamp_fresh "$s" "$p" && exit 0
# unchecked or changed: is there a block at all? (the first lines, builtins only)
has=0; n=0
while IFS= read -r l || [ -n "$l" ]; do
  case "$l" in "$pre >>> A-SKILL-CONTENTS v1"*) has=1; break;; esac
  n=$((n+1)); [ "$n" -ge "$CX_FIND_WINDOW" ] && break
done < "$p"
[ "$has" = 1 ] || exit 0
CX_LIGHT="" . "$here/contents.sh"
cx_run write "$p"; rc=$?
case $rc in
  0) cx_stamp_touch "$s" "$p"; exit 0;;
  2) exit 0;;
  *) cx_list_add "$stale" "$p"; say "$note";;
esac
