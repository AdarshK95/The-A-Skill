#!/bin/bash
# Background check for a newer commit of The A Skill, started by hooks/start.sh (at every session start, in the background).
# Never touches any user project file and never prints anything. What is installed, and whether the remote commit is newer,
# is decided in hooks/update-lib.sh (the copy that runs: its own git commit, else the plugin manager's record for it).
# Asks the origin (git ls-remote, bounded by a_timeout, no credential prompt) and writes <state>/update-available
# ("2|<installed sha>|<remote sha>|<marketplace>|<installed version>|<new version>") when a newer commit exists, removes it when not.
# Every run ends with one line in <state>/update-check.log (the reason class only); there is no day limit, so a failed run is
# simply tried again at the next start. Portable to bash 3.2 (hooks/portable.sh).
[ -n "$A_SKILL_LEARNING" ] && exit 0
cfg="${1:-${CLAUDE_CONFIG_DIR:-$HOME/.claude}}"
st="${2:-$cfg/a-skill}"
root="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}"; root=${root//\\//}
here="$root/hooks"
[ -f "$here/portable.sh" ] && [ -f "$here/update-lib.sh" ] || exit 0
. "$here/portable.sh"; . "$here/update-lib.sh"
if [ -f "$here/timing-lib.sh" ]; then . "$here/timing-lib.sh"; tm_start "$st"; tm_mark "1d background update check started"; fi

avail="$st/update-available"
fin() { up_log "$st" "$@"; type tm_mark >/dev/null 2>&1 && tm_mark "1d background update check finished" "result=$1"; exit 0; }
# classify <exit code> <stderr file>: REPLY = timeout, no-access, offline or error (best effort from the exit code and git's English text)
classify() {
  local e=""
  [ -f "$2" ] && e=$(< "$2")
  lc "$e"; e=$REPLY
  if [ "$1" -eq 124 ]; then REPLY=timeout; return; fi
  case "$e" in
    *"could not read username"*|*"authentication failed"*|*"permission denied"*|*"repository not found"*|*"error: 403"*|*"error: 404"*|*"access denied"*) REPLY=no-access;;
    *"could not resolve"*|*"network is unreachable"*|*"failed to connect"*|*"connection timed out"*|*"connection refused"*|*"unable to access"*) REPLY=offline;;
    *) REPLY=error;;
  esac
}

. "$here/update-pref.sh"; up_pref "$st"
case "$UP_PREF" in never|snooze) rm -f "$avail" 2>/dev/null; fin pref-off;; esac   # the user's choice: no lookup at all

# apply_update: the silent update of the default (auto) setting; runs here, in the background check, never in the model.
# A clone is fast-forwarded when it has no local edits; a plugin-manager copy is updated with the claude program (saved by start.sh).
# Sets AP_RES to updated or a short failure reason; prints nothing, never touches a project file.
apply_update() {
  local clone="" claude="" ld="$st/learning" ok=0
  AP_RES=failed
  if [ "$UP_KIND" = git ]; then clone=$root
  elif [ "$stype" = "directory" ] && [ -d "$spath/.git" ]; then clone=$spath; fi
  if [ -n "$clone" ]; then
    [ -z "$(a_timeout 5 git -C "$clone" status --porcelain 2>/dev/null)" ] || { AP_RES=local-edits; return 1; }
    GIT_TERMINAL_PROMPT=0 a_timeout 30 git -C "$clone" pull --ff-only >/dev/null 2>&1 || { AP_RES=pull-failed; return 1; }
    ok=1
  fi
  if [ "$UP_KIND" != git ]; then
    [ -f "$ld/claude-path" ] && read -r claude < "$ld/claude-path"
    [ -f "$claude" ] || { claude=${CLAUDE_CODE_EXECPATH:-}; claude=${claude//\\//}; }
    [ -f "$claude" ] || claude=$(command -v claude 2>/dev/null)
    [ -n "$claude" ] || { AP_RES=no-claude; return 1; }
    a_timeout 60 "$claude" plugin marketplace update "$UP_MKT" </dev/null >/dev/null 2>&1 || { AP_RES=marketplace-failed; return 1; }
    a_timeout 90 "$claude" plugin update "a@$UP_MKT" </dev/null >/dev/null 2>&1 || { AP_RES=update-failed; return 1; }
    ok=1
  fi
  [ "$ok" -eq 1 ] && AP_RES=updated
  [ "$ok" -eq 1 ]
}

command -v git >/dev/null 2>&1 || fin no-git
up_installed "$cfg" "$root" || { [ "$UP_ERR" = skipped ] && rm -f "$avail" 2>/dev/null; fin "${UP_ERR:-error}"; }

# the remote: a git folder asks its own origin; any other copy asks the marketplace source of its record
remote=""; rsha=""; srepo=""; stype=""; spath=""
if [ "$UP_KIND" = git ]; then
  remote=$( a_timeout 2 git -C "$root" config --get remote.origin.url 2>/dev/null)
  [ -n "$remote" ] || { rm -f "$avail" 2>/dev/null; fin skipped; }
  if [[ $remote =~ github\.com[:/]([A-Za-z0-9._-]+/[A-Za-z0-9._-]+) ]]; then srepo=${BASH_REMATCH[1]}; srepo=${srepo%.git}; fi
else
  mkts="$cfg/plugins/known_marketplaces.json"
  [ -f "$mkts" ] || { rm -f "$avail" 2>/dev/null; fin skipped; }
  surl=""; in_m=0; depth=0
  while IFS= read -r l; do
    l=${l%$'\r'}
    if [ "$in_m" -eq 0 ]; then
      case "$l" in
        *"\"$UP_MKT\""*':'*'{'*) in_m=1; depth=1 ;;
      esac
    else
      case "$l" in
        *'"source"'*':'*'"'*'"'*)
          t=${l#*\"source\"}; t=${t#*:}; t=${t#*\"}; v=${t%%\"*}
          [ -z "$stype" ] && stype=$v ;;
        *'"path"'*':'*'"'*'"'*)
          t=${l#*\"path\"}; t=${t#*:}; t=${t#*\"}; spath=${t%%\"*} ;;
        *'"repo"'*':'*'"'*'"'*)
          t=${l#*\"repo\"}; t=${t#*:}; t=${t#*\"}; srepo=${t%%\"*} ;;
        *'"url"'*':'*'"'*'"'*)
          t=${l#*\"url\"}; t=${t#*:}; t=${t#*\"}; surl=${t%%\"*} ;;
      esac
      case "$l" in *'{'*) depth=$((depth+1));; esac
      case "$l" in *'}'*) depth=$((depth-1)); [ "$depth" -le 0 ] && break;; esac
    fi
  done < "$mkts"
  if [ "$stype" = "github" ] && [ -n "$srepo" ]; then
    remote="https://github.com/$srepo.git"
  elif [ -n "$surl" ]; then
    remote="$surl"
  elif [ "$stype" = "directory" ] && [ -n "$spath" ]; then
    spath=${spath//\\\\//}; spath=${spath//\\//}   # unescape JSON \\ to /
    if [ -d "$spath" ]; then
      origin=$( a_timeout 2 git -C "$spath" config --get remote.origin.url 2>/dev/null)
      if [ -n "$origin" ]; then remote="$origin"; else rsha=$( a_timeout 2 git -C "$spath" rev-parse HEAD 2>/dev/null); fi
    fi
  fi
  [ -n "$remote" ] || [ -n "$rsha" ] || { rm -f "$avail" 2>/dev/null; fin skipped; }
fi

if [ -n "$remote" ]; then
  [ -d "$st" ] || mkdir -p "$st" 2>/dev/null
  errf="$st/.update-check.$$.err"
  out=$(GIT_TERMINAL_PROMPT=0 a_timeout 5 git ls-remote "$remote" HEAD 2>"$errf"); rc=$?
  if [ "$rc" -ne 0 ]; then classify "$rc" "$errf"; res=$REPLY; rm -f "$errf" 2>/dev/null; fin "$res"; fi
  rm -f "$errf" 2>/dev/null
  rsha=${out%%[[:space:]]*}
fi
[[ $rsha =~ $UP_HEX ]] || fin error

up_newer "$root" "$rsha"; nw=$?
[ "$nw" -eq 2 ] && fin error
[ -d "$st" ] || mkdir -p "$st" 2>/dev/null
if [ "$nw" -eq 0 ] && [ "$UP_PREF" = auto ]; then
  rm -f "$avail" 2>/dev/null
  apply_update
  fin "auto-$AP_RES" "$UP_KIND|${UP_SHA:0:7}>${rsha:0:7}"
fi
if [ "$nw" -eq 0 ]; then
  # the version of the new commit (its plugin.json), so the notice can name versions: from the folder's own git when it has the
  # commit, else the raw file of a GitHub source; empty when it cannot be read, and the notice then says "a new version"
  nver=""; pj=""
  if [ "$UP_KIND" = git ]; then pj=$( a_timeout 2 git -C "$root" show "$rsha:.claude-plugin/plugin.json" 2>/dev/null)
  elif [ "$stype" = "directory" ] && [ -d "$spath" ]; then pj=$( a_timeout 2 git -C "$spath" show "$rsha:.claude-plugin/plugin.json" 2>/dev/null); fi
  if [ -z "$pj" ] && [ -n "$srepo" ] && { [ "$UP_KIND" = git ] || [ "$stype" = "github" ]; } && command -v curl >/dev/null 2>&1; then
    pj=$( a_timeout 5 curl -fsS --max-time 4 "https://raw.githubusercontent.com/$srepo/$rsha/.claude-plugin/plugin.json" 2>/dev/null)
  fi
  if [[ $pj =~ \"version\"[[:space:]]*:[[:space:]]*\"([0-9A-Za-z._+-]+)\" ]]; then nver=${BASH_REMATCH[1]}; fi
  printf '2|%s|%s|%s|%s|%s\n' "$UP_SHA" "$rsha" "$UP_MKT" "$UP_VER" "$nver" > "$avail.$$.tmp" 2>/dev/null && mv -f "$avail.$$.tmp" "$avail" 2>/dev/null
else
  rm -f "$avail" 2>/dev/null
fi
fin ok "$UP_KIND|${rsha:0:7}"
