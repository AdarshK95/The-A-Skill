#!/bin/bash
# update-lib.sh: the one place that works out what is installed and whether a newer commit exists (feature 22).
# Sourced by start.sh, update-check.sh and update-notice.sh (never run); hooks/portable.sh must be sourced first (a_timeout, a_now).
# It is the only code in the hooks that reads the plugin manager's install record. Bash 3.2, builtins plus git. Prints nothing.
#
# "Installed" is the copy the host runs (the plugin folder, CLAUDE_PLUGIN_ROOT):
#   kind git    the folder has its own .git (a clone registered as a directory marketplace): its own commit is read
#   kind record any other folder (a plugin-manager cache copy): the record's commit for it
#
#   up_installed <config dir> <plugin folder>   0 = known: UP_KIND, UP_SHA (40 hex), UP_VER, UP_MKT; 1 = not known: UP_ERR
#   up_newer <plugin folder> <remote sha>       0 = newer, 1 = not newer, 2 = could not tell (UP_ERR=error)
#   up_notice_ok <cfg> <folder> <fmt> <old> <new> <mkt>   0 = the cached notice is still true for the running code
#   up_log <state dir> <result> [detail]        one line in <state>/update-check.log, the last 50 kept; never raw git output
# Every git call is bounded by a_timeout 2. A git that fails (refused folder, corrupt, hangs) is an error: no notice, never
# the record's answer, because the record of a folder install is the one that stands still.
UP_HEX='^[0-9a-fA-F]{40}$'
UP_MKTRE='^[A-Za-z0-9._-]+$'

up_installed() {
  local cfg=$1 root=$2 inst l t in_a=0 rsha="" rver="" pj=""
  UP_KIND=""; UP_SHA=""; UP_VER=""; UP_MKT=""; UP_ERR=""
  inst="$cfg/plugins/installed_plugins.json"
  if [ -f "$inst" ]; then
    while IFS= read -r l; do
      l=${l%$'\r'}
      if [ "$in_a" -eq 0 ]; then
        case "$l" in
          *'"a@'*'":'*) t=${l#*\"a@}; UP_MKT=${t%%\"*}; in_a=1;;
        esac
      else
        case "$l" in
          *'"version"'*) t=${l#*\"version\"}; t=${t#*:}; t=${t#*\"}; rver=${t%%\"*};;
          *'"gitCommitSha"'*) t=${l#*\"gitCommitSha\"}; t=${t#*:}; t=${t#*\"}; rsha=${t%%\"*}; break;;
          *']'*) break;;
        esac
      fi
    done < "$inst"
  fi
  if ! [[ $UP_MKT =~ $UP_MKTRE ]]; then UP_ERR=skipped; return 1; fi
  if [ -e "$root/.git" ]; then
    UP_KIND=git
    UP_SHA=$( a_timeout 2 git -C "$root" rev-parse HEAD 2>/dev/null) || { UP_SHA=""; UP_ERR=error; return 1; }
    [[ $UP_SHA =~ $UP_HEX ]] || { UP_SHA=""; UP_ERR=error; return 1; }
    [ -f "$root/.claude-plugin/plugin.json" ] && pj=$(< "$root/.claude-plugin/plugin.json")
    if [[ $pj =~ \"version\"[[:space:]]*:[[:space:]]*\"([0-9A-Za-z._+-]+)\" ]]; then UP_VER=${BASH_REMATCH[1]}; fi
    return 0
  fi
  UP_KIND=record
  if ! [[ $rsha =~ $UP_HEX ]]; then UP_ERR=skipped; return 1; fi
  UP_SHA=$rsha; UP_VER=$rver
  return 0
}

up_newer() {
  local root=$1 rsha=$2 rc
  UP_ERR=""
  if [ "$UP_KIND" != git ]; then [ "$rsha" != "$UP_SHA" ]; return; fi
  [ "$rsha" = "$UP_SHA" ] && return 1
  # exit codes (tested on git 2.51): cat-file -e <sha> 0 present, 1 absent; --is-ancestor 0 contained, 1 not; anything else is a failure
  a_timeout 2 git -C "$root" cat-file -e "$rsha" >/dev/null 2>&1; rc=$?
  if [ "$rc" -eq 1 ]; then return 0; fi
  if [ "$rc" -ne 0 ]; then UP_ERR=error; return 2; fi
  a_timeout 2 git -C "$root" merge-base --is-ancestor "$rsha" "$UP_SHA" >/dev/null 2>&1; rc=$?
  if [ "$rc" -eq 0 ]; then return 1; fi
  if [ "$rc" -eq 1 ]; then return 0; fi
  UP_ERR=error; return 2
}

up_notice_ok() {
  local cfg=$1 root=$2 fmt=$3 old=$4 new=$5 mkt=$6
  [ "$fmt" = 2 ] && [[ $old =~ $UP_HEX && $new =~ $UP_HEX && $mkt =~ $UP_MKTRE ]] || return 1
  up_installed "$cfg" "$root" || return 1
  up_newer "$root" "$new"
}

up_log() {
  local st=$1 res=$2 det=${3:-} log n=0 l line
  log="$st/update-check.log"
  a_now '%Y-%m-%d %H:%M'
  line="$REPLY|$res"; [ -n "$det" ] && line="$line|$det"
  [ -d "$st" ] || mkdir -p "$st" 2>/dev/null
  printf '%s\n' "$line" >> "$log" 2>/dev/null || return 0
  if [ -f "$log" ]; then
    while IFS= read -r l; do n=$((n+1)); done < "$log"
    if [ "$n" -gt 50 ]; then tail -n 50 "$log" > "$log.$$.tmp" 2>/dev/null && mv -f "$log.$$.tmp" "$log" 2>/dev/null; fi
  fi
  return 0
}
