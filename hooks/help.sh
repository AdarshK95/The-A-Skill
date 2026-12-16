#!/bin/bash
# UserPromptSubmit: the /a:help command. Typing exactly /a:help prints hooks/help.md (the workflow and every typed command, one line
# each) and BLOCKS the prompt, so no model turn happens and nothing is written. /a:help <words> passes on with one context line for
# the model's a:help skill (it tells the user to type /a:help alone); any other text (/a:helpful, a longer message that mentions it)
# passes with no output. Bash builtins only; tests/help-fixtures.sh checks it, and checks that help.md names every skill.
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' -t 2 h_in
[[ $h_in == *\"prompt\"* ]] || exit 0
h_p=${h_in#*\"prompt\"}; h_p=${h_p#*:}; h_p=${h_p#*\"}      # the prompt string, from its first character
case "$h_p" in '/a:help'*) ;; *) exit 0;; esac
# the whole prompt must be the command: /a:help; spaces and a final newline are allowed
h_re='^/a:help *((\\r)?\\n)*"'
if ! [[ $h_p =~ $h_re ]]; then
  # /a:help and words on the same line (a space after the command): one context line for the skill; anything else (/a:helpful, a second line) passes
  h_w=${h_p%%\"*}; h_w=${h_w%\\}
  [[ $h_w =~ ^/a:help\ +[^\ ] && $h_w != *\\n* ]] || exit 0
  printf '{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"A Skill /a:help: the hook saw words after /a:help and did not answer."}}'
  exit 0
fi
root="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}"; root=${root//\\//}
here="$root/hooks"
. "$here/learn-lib.sh"
# block <text>: the text is shown to the user and the prompt goes no further
block() { learn_esc "$1"; printf '{"decision":"block","reason":"%s"}' "$REPLY"; exit 0; }
[ -f "$here/help.md" ] || block "A Skill /a:help: help.md is missing from $here, so there is no list to show. Run /reload-plugins, or reinstall the plugin."
h_t=""
while IFS= read -r h_l || [ -n "$h_l" ]; do h_l=${h_l%$'\r'}; h_t="$h_t$h_l"$'\n'; done < "$here/help.md"
block "$h_t"
