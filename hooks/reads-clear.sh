#!/bin/bash
# SessionStart (compact): after the conversation is compacted an earlier read is no longer in it, so the session's markers of
# whole reads (hooks/monitor.sh, section 5) are forgotten and the "you read it already" line cannot be wrong. Bash builtins
# except the one rm, which runs only on a compaction.
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' -t 2 in
x=${in#*\"session_id\"}; x=${x#*\"}; s=${x%%\"*}; s=${s//[^A-Za-z0-9_-]/}
[ -n "$s" ] && rm -f /tmp/a-skill-rd-"$s"-* 2>/dev/null
exit 0
