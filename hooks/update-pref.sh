#!/bin/bash
# Library (sourced, prints nothing): the user's standing choice about updating The A Skill.
# up_pref <state dir>: reads <state>/update-preference and sets UP_PREF to one of
#   auto   the default (no file, empty, unknown text, or a snooze that has run out): the background check updates the plugin by
#          itself, silently, with no question and no model call
#   ask    tell the user and ask before updating, at every session where an update is available
#   never  do not check for updates, do not update and do not ask
#   snooze (snooze-until yyyy-mm-dd, the date not yet passed) stay silent until the date
# The file is one line the user can edit by hand. Needs portable.sh (a_now). Bash builtins only.
up_pref() {
  UP_PREF=auto; local f="$1/update-preference" v="" d t
  [ -f "$f" ] || return 0
  IFS= read -r v < "$f" 2>/dev/null
  v=${v%$'\r'}; v=${v#"${v%%[![:space:]]*}"}; v=${v%"${v##*[![:space:]]}"}
  case "$v" in
    auto|never|ask) UP_PREF=$v;;
    snooze-until\ *)
      d=${v#snooze-until }; d=${d//[[:space:]]/}
      if [[ $d =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
        a_now %Y%m%d; t=$REPLY; d=${d//-/}
        [ "$((10#$d))" -ge "$((10#$t))" ] && UP_PREF=snooze    # the date itself is still snoozed
      fi;;
  esac
  return 0
}
