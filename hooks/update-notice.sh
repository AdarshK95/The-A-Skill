#!/bin/bash
# UserPromptSubmit: tells the USER, once per session, that a newer version of The A Skill is available (a systemMessage, shown on
# screen the way the breakdown line is; it is not sent to the model). The SessionStart line of start.sh is not always shown by the
# host on a fresh chat, so this is the notice that is sure to be seen: on the first message of a session.
# Reads <state>/update-available (written by update-check.sh) and checks it against the running code with hooks/update-lib.sh
# (the one place that knows what is installed); changes nothing but a marker in the temp dir and a notice that is no longer true.
# The user's standing choice (hooks/update-pref.sh, <state>/update-preference) silences it for never and snooze. Bash builtins only; tests/update-pref-fixtures.sh checks it.
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' -t 2 in
cfg="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"; st="$cfg/a-skill"
[ -s "$st/update-available" ] || exit 0
root="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}"; root=${root//\\//}; here="$root/hooks"
. "$here/portable.sh"; . "$here/update-pref.sh"; [ -f "$here/update-lib.sh" ] && . "$here/update-lib.sh" || exit 0
up_pref "$st"
case "$UP_PREF" in never|snooze) exit 0;; esac      # the user's standing choice: silent
s=""; if [[ $in == *\"session_id\"* ]]; then s=${in#*\"session_id\"}; s=${s#*:}; s=${s#*\"}; s=${s%%\"*}; s=${s//[^A-Za-z0-9_-]/}; s=${s:0:64}; fi
[ -n "$s" ] || s=nosession
mark="${UN_STATE_DIR:-${TMPDIR:-/tmp}}/a-skill-update-notice-$s"
[ -f "$mark" ] && exit 0
IFS='|' read -r u_fmt u_old u_new u_mkt u_iv u_nv < "$st/update-available"
UP_ERR=""
if ! up_notice_ok "$cfg" "$root" "$u_fmt" "$u_old" "$u_new" "$u_mkt"; then
  [ "$UP_ERR" = error ] || rm -f "$st/update-available" 2>/dev/null   # already up to date, an old format or not ours: nothing to say; a git that failed shows nothing
  exit 0
fi
u_iv=${UP_VER:-$u_iv}
: > "$mark" 2>/dev/null
# versions, never commits: "version X is available" only when the version really changed, else just "a new version"
u_vre='^[0-9A-Za-z._+-]{1,30}$'; what="a new version"; have=""
[[ $u_nv =~ $u_vre && $u_iv =~ $u_vre && $u_nv != "$u_iv" ]] && { what="version $u_nv"; have=" (you have $u_iv)"; }
if [ "$UP_PREF" = auto ]; then tail="Auto-update is on: it updates before your request is worked on."
else tail="The agent will ask you about it before starting your request, or type /a:skill-update."; fi
printf '{"systemMessage":"The A Skill: %s is available%s. %s"}' "$what" "$have" "$tail"
exit 0
