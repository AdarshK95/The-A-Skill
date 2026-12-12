#!/bin/bash
# PreToolUse (Edit, Write, MultiEdit, NotebookEdit): asks before an edit outside .a/project.md's code_scope, and always
# before an edit to .a/project.md itself (the A Skill settings (code_scope, the check command) are the user's). The docs folder is always allowed; a
# file outside the project is not checked. Prints a line whenever it asks, and once per session when code_scope is not
# set. The project is the folder above the file that holds .a/project.md (named in the line when it is not the
# session's own, Q10); . and .. are resolved first, \\server\share and :stream forms too. Edits made
# through Bash or PowerShell are not seen here, .a/project.md included; 8.3 short names are not expanded.
# It also lets a subagent write its own A-OUT report with no prompt, and keeps a:reporter to that one file (see below).
# Bash builtins only.
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' in
here="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}/hooks"; here=${here//\\//}
. "$here/learn-lib.sh"
state=${SCOPE_STATE_DIR:-/tmp}

say() { learn_esc "The A Skill scope: $1"; printf '{"systemMessage":"%s"}' "$REPLY"; exit 0; }
ask() {
  learn_esc "The A Skill scope: asked before editing $1: $2"; local m=$REPLY
  learn_esc "The A Skill scope: $1 is $2"
  printf '{"systemMessage":"%s","hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"%s"}}' "$m" "$REPLY"
  exit 0
}

s=""; json_str "$in" session_id && s=${REPLY//[^A-Za-z0-9_-]/}; s=${s:-nosession}
case "$in" in *'"tool_input"'*) ;; *) say "could not read the file path; not checked";; esac
ti=${in#*\"tool_input\"}
json_str "$ti" file_path || json_str "$ti" notebook_path || say "could not read the file path; not checked"
raw=$REPLY; shown=${raw//\\//}
# a relative path is relative to cwd; then . and .. are resolved (path_norm), so x/../.a/project.md is seen for what it is
case "$shown" in /*|[a-zA-Z]:*|~*) path_norm "$raw";;
  *) json_str "$in" cwd || say "could not resolve $shown (no working folder given); not checked"; path_norm "$REPLY/$raw";;
esac
fp=$REPLY
# names compare without case on a drive path (Windows), as written elsewhere
ci=0; [[ $fp == ?:* || $fp == //* ]] && ci=1
low() { if [ "$ci" = 1 ]; then REPLY=${1,,}; else REPLY=$1; fi; }
low "$fp"; fl=$REPLY

# .a/project.md always asks, whatever code_scope says, also when the file is being created
case "$fl" in */.a/project.md|.a/project.md) ask "$fp" "the A Skill settings (.a/project.md), which only you change";; esac

# A-OUT (feature 16): a SUBAGENT may write ITS OWN report, a file in the runs folder (~/.a-skill/runs/<project>/) whose name ends
# with -<first 6 characters of its agent id>.md, with no prompt (writes outside the project need approval in the default mode);
# the plugin's own a:reporter agent type may write nothing else. Another plugin's agents, an empty agent_type (Claude Code's own
# agents) and the main agent are not touched here. aout-lib.sh is read only for a subagent's call.
if [[ $in == *'"agent_id"'* ]]; then
  . "$here/aout-lib.sh"
  if aout_get "$in" agent_id && [ -n "$REPLY" ]; then
    aid=$REPLY; aout_get "$in" agent_type; at=$REPLY
    if ! aout_skip "$at"; then
      if aout_in_runs "$fp" && [[ $REPLY == *"-${aid:0:6}.md" ]]; then
        printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow","permissionDecisionReason":"A-OUT: a subagent writes its own report"}}'
        exit 0
      elif [ "$at" = "a:reporter" ]; then
        learn_esc "The A Skill scope: a:reporter writes only its own report (a file in the runs folder ending -${aid:0:6}.md), not $fp"; m=$REPLY
        printf '{"systemMessage":"%s","hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"%s"}}' "$m" "$m"
        exit 0
      fi
    fi
  fi
fi

# the project: from the file's own folder up to the folder that holds .a/project.md (not from cwd, which can move)
# proj_of <folder>: REPLY = the nearest folder at or above it that holds .a/project.md, or empty
proj_of() {
  local d=$1; REPLY=""
  while [ -n "$d" ]; do
    [ -f "$d/.a/project.md" ] && { REPLY=$d; return 0; }
    [ "${d%/*}" = "$d" ] && return 1
    d=${d%/*}
  done
  return 1
}
proj_of "${fp%/*}"; pd=$REPLY
[ -n "$pd" ] || exit 0
low "$pd"; pn=$REPLY
rel=${fl#"$pn"/}

docs=_docs; dkey=""; drkey=""; scope=""
while IFS= read -r l; do
  l=${l%$'\r'}
  case "$l" in
    "docs:"*) v=${l#docs:}; v=${v# }; [ -n "$v" ] && dkey=$v;;
    "docs_root:"*) v=${l#docs_root:}; v=${v# }; v=${v%/}; [ -n "$v" ] && drkey=$v;;
    "code_scope:"*) scope=${l#code_scope:}; scope=${scope# };;
  esac
done < "$pd/.a/project.md"
docs=${dkey:-${drkey:-_docs}}
path_norm "$docs"; low "$REPLY"; dn=$REPLY
case "$rel" in "$dn"|"$dn"/*) exit 0;; esac

# code_scope not set (missing, empty or the template's placeholder): one line per session
case "$scope" in ''|'<'*)
  m="$state/a-skill-scope-unset-$s"
  [ -f "$m" ] && exit 0
  : > "$m" 2>/dev/null
  say "code_scope is not set in .a/project.md; edits are not limited";;
esac

IFS=',' read -ra items <<< "$scope"
for it in "${items[@]}"; do
  it=${it# }; it=${it% }; [ -n "$it" ] || continue
  path_norm "$it"; low "$REPLY"; it=$REPLY
  [[ $rel == "$it" || $rel == "$it"/* ]] && exit 0
done
# another A Skill project than the session's (Q10): it is checked against its own code_scope, and named
where=""
if json_str "$in" cwd; then path_norm "$REPLY"; proj_of "$REPLY"; low "$REPLY"; [ "$REPLY" != "$pn" ] && where=" in ${pd##*/}"; fi
ask "${fp#"$pd"/}$where" "outside code_scope ($scope)"
