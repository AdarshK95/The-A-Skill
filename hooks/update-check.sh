#!/bin/bash
# Daily background check for a newer commit of The A Skill.
# Called by hooks/start.sh at most once a day. Never touches any user project file.
# Reads ~/.claude/plugins/installed_plugins.json and known_marketplaces.json, checks the
# source (GitHub remote via git ls-remote, with a short timeout and no credential prompt),
# and writes <state>/update-available ("<installed_sha>|<remote_sha>|<marketplace>|<installed_version>|<new_version>") when
# a newer commit exists. Portable to bash 3.2 / macOS (uses hooks/portable.sh).
[ -n "$A_SKILL_LEARNING" ] && exit 0
cfg="${1:-${CLAUDE_CONFIG_DIR:-$HOME/.claude}}"
st="${2:-$cfg/a-skill}"
root="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}"; root=${root//\\//}
here="$root/hooks"
[ -f "$here/portable.sh" ] && . "$here/portable.sh"

inst="$cfg/plugins/installed_plugins.json"
mkts="$cfg/plugins/known_marketplaces.json"
avail="$st/update-available"
[ -f "$inst" ] && [ -f "$mkts" ] || exit 0
command -v git >/dev/null 2>&1 || exit 0

# 1. Find installed a@<marketplace> and its gitCommitSha (pure bash line-scan)
mkt=""; isha=""; iver=""; in_a=0
while IFS= read -r l; do
  l=${l%$'\r'}
  if [ "$in_a" -eq 0 ]; then
    case "$l" in
      *'"a@'*'":'*)
        t=${l#*\"a@}; mkt=${t%%\"*}; in_a=1 ;;
    esac
  else
    case "$l" in
      *'"version"'*)
        t=${l#*\"version\"}; t=${t#*:}; t=${t#*\"}; iver=${t%%\"*} ;;
      *'"gitCommitSha"'*)
        t=${l#*\"gitCommitSha\"}; t=${t#*:}; t=${t#*\"}; isha=${t%%\"*}
        break ;;
      *']'*) break ;;
    esac
  fi
done < "$inst"

hexre='^[0-9a-fA-F]{40}$'
mktre='^[A-Za-z0-9._-]+$'
[[ $mkt =~ $mktre ]] && [[ $isha =~ $hexre ]] || exit 0

# 2. Find that marketplace's source in known_marketplaces.json
stype=""; spath=""; srepo=""; surl=""; in_m=0; depth=0
while IFS= read -r l; do
  l=${l%$'\r'}
  if [ "$in_m" -eq 0 ]; then
    case "$l" in
      *"\"$mkt\""*':'*'{'*) in_m=1; depth=1 ;;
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

# 3. Resolve remote URL and query latest commit (never prompts, bounded by a_timeout)
rsha=""
remote=""
if [ "$stype" = "github" ] && [ -n "$srepo" ]; then
  remote="https://github.com/$srepo.git"
elif [ -n "$surl" ]; then
  remote="$surl"
elif [ "$stype" = "directory" ] && [ -n "$spath" ]; then
  # unescape JSON \\ to /
  spath=${spath//\\\\//}
  spath=${spath//\\//}
  if [ -d "$spath" ]; then
    origin=$(git -C "$spath" config --get remote.origin.url 2>/dev/null)
    if [ -n "$origin" ]; then
      remote="$origin"
    else
      rsha=$(git -C "$spath" rev-parse HEAD 2>/dev/null)
    fi
  fi
fi

if [ -n "$remote" ]; then
  out=$(GIT_TERMINAL_PROMPT=0 a_timeout 5 git ls-remote "$remote" HEAD 2>/dev/null) || exit 0
  rsha=${out%%[[:space:]]*}
fi

[[ $rsha =~ $hexre ]] || exit 0
[ -d "$st" ] || mkdir -p "$st" 2>/dev/null
if [ "$rsha" != "$isha" ]; then
  # the version of the new commit (its plugin.json), so the notice can name versions, not commits; empty when it cannot be read
  nver=""; pj=""
  if [ "$stype" = "directory" ] && [ -d "$spath" ]; then pj=$(git -C "$spath" show "$rsha:.claude-plugin/plugin.json" 2>/dev/null); fi
  if [ -z "$pj" ] && [ "$stype" = "github" ] && [ -n "$srepo" ] && command -v curl >/dev/null 2>&1; then
    pj=$( a_timeout 5 curl -fsS --max-time 4 "https://raw.githubusercontent.com/$srepo/$rsha/.claude-plugin/plugin.json" 2>/dev/null)
  fi
  if [[ $pj =~ \"version\"[[:space:]]*:[[:space:]]*\"([0-9A-Za-z._+-]+)\" ]]; then nver=${BASH_REMATCH[1]}; fi
  printf '%s|%s|%s|%s|%s\n' "$isha" "$rsha" "$mkt" "$iver" "$nver" > "$avail.tmp" 2>/dev/null && mv -f "$avail.tmp" "$avail" 2>/dev/null
else
  rm -f "$avail" 2>/dev/null
fi
exit 0
