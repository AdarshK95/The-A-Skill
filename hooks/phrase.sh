#!/bin/bash
# UserPromptSubmit: looks for candidate correction signals in the user's message and, only then, reminds the agent to
# check whether it was really corrected. A phrase is a signal, never proof. Also adds the instincts that fire on a
# user message. Matching is by whole words (see learn_match); code in the message is ignored. Bash builtins only.
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' in
in=${in//$'\n'/ }; in=${in//$'\r'/ }
here="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks"; here=${here//\\//}
. "$here/learn-lib.sh"
learn_init || exit 0
p=${in#*\"prompt\":}; p=${p%\}*}
add=""
if learn_match "$p" "$ld/phrases.txt"; then
  add="A Skill learning: the user's message contains a possible correction signal (\"$HIT\"). A signal is a candidate, not proof. Write a raw failure incident (turn.md item 7) only if the user is identifying an actual failure of yours: an instruction you ignored, intent you misread, something you made up, an assumption or decision nobody approved, work beyond the ask, or a failure you repeated. A new instruction, a preference change, a question, a bug report or frustration is not a correction. When unsure, do not record."
fi
learn_instincts UserPromptSubmit ""
[ -n "$REPLY" ] && add="$add"$'\n'"A Skill instincts:"$'\n'"$REPLY"
[ -z "$add" ] && exit 0
learn_esc "$add"
printf '{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"%s"}}' "$REPLY"
exit 0
