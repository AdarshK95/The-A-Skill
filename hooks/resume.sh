#!/bin/bash
# UserPromptSubmit: the /a:resume command. Typing /a:resume in the chat fires this hook, which finds the work to continue and prints it
# to the user, then BLOCKS the prompt, so no model turn happens and nothing is written. The user reads the text and, if it is right,
# pastes its last line ("Continue <path>") into the chat; if not, nothing reached the model, and /a:resume again looks again.
# The work: a work file marked "Waiting for next session: yes" (by /a:prepare-clear) in any project comes first, the newest mark first;
# with none, the open work updated last (not Closed, not Stopped). The search is hooks/work-lib.sh, shared with hooks/start.sh.
# "/a:resume fresh" also starts a rescan of the drive for new projects (it runs in the background; type /a:resume again after a minute).
# Any other prompt passes with no output. Bash builtins only; tests/resume-fixtures.sh checks it.
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' -t 2 in
[[ $in == *\"prompt\"* ]] || exit 0
p=${in#*\"prompt\"}; p=${p#*:}; p=${p#*\"}      # the prompt string, from its first character
want_fresh=0
case "$p" in
  '/a:resume"'*|'/a:resume\n'*) ;;
  '/a:resume '*) w=${p#/a:resume }; w=${w# }; case "$w" in 'fresh"'*|'fresh '*|'fresh\n'*) want_fresh=1;; esac;;
  *) exit 0;;
esac
cfg="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"; st="$cfg/a-skill"
root="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}"; root=${root//\\//}
here="$root/hooks"
. "$here/learn-lib.sh"
# block <text>: the text is shown to the user and the prompt goes no further
block() { learn_esc "$1"; printf '{"decision":"block","reason":"%s"}' "$REPLY"; exit 0; }
[ -f "$here/work-lib.sh" ] || block "A Skill /a:resume: work-lib.sh is missing from $here, so no work can be found. Run /reload-plugins, or reinstall the plugin."
. "$here/work-lib.sh"
mkdir -p "$st"
[ "$want_fresh" -eq 1 ] && rm -f "$st/projects" "$st/projects.scanning"      # no list: find_work starts a rescan (in the background)
rmode=1
find_work
if [ -z "$best" ]; then
  age="no list yet"
  if [ -f "$st/projects" ]; then IFS= read -r l1 < "$st/projects"; ce=${l1#\# }; [[ $ce =~ ^[0-9]+$ ]] && age="list $(( ($(printf '%(%s)T' -1) - ce) / 60 )) minutes old"; fi
  block "A Skill /a:resume: No work to continue found. Nothing is marked \"Waiting for next session\" and no open work is left in the chat folder or in ${#projs[@]} other projects ($age). To look for new projects type /a:resume fresh."
fi
if [ -n "$bts" ]; then kind="Prepared work (marked ${bts:0:16})"; else kind="Newest open work (nobody prepared it: it is simply the one updated last)"; fi
t="A Skill /a:resume: $kind"$'\n'
t="$t""Work: ${btitle:0:80}"$'\n'"Project: ${bproj:0:200}"$'\n'"State: ${blabel:0:40}"$'\n'"Next: ${bnext:0:100}"$'\n'"Last updated: ${bupd:0:16}"$'\n'
[ "$want_fresh" -eq 1 ] && t="$t""A rescan for new projects was started; type /a:resume again in a minute to include them."$'\n'
t="$t""Not the right one? Do nothing (the model has not seen this). If it is, paste the line below into the chat:"$'\n'"Continue $best"
block "$t"
