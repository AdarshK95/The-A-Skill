#!/bin/bash
# Checks hooks/scope.sh (asks before an edit outside code_scope). Run: bash tests/scope-fixtures.sh
# Input is fed as Claude Code sends it: Windows paths with JSON-doubled backslashes.
here=$(cd "${0%/*}/.." && pwd); hook="$here/hooks/scope.sh"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1  <- $2"; }
esc() { local t=${1//\\/\\\\}; t=${t//\"/\\\"}; printf '%s' "$t"; }
msg() { local o=${1#*systemMessage\":\"}; o=${o%%\",\"hookSpecificOutput*}; o=${o%\"\}}; printf '%s' "$o"; }
# edit <session> <cwd> <path> [tool] [field]
edit() { printf '{"session_id":"%s","cwd":"%s","tool_name":"%s","tool_input":{"%s":"%s","old_string":"a \\"q\\"","new_string":"b"}}' "$1" "$(esc "$2")" "${4:-Edit}" "${5:-file_path}" "$(esc "$3")" | SCOPE_STATE_DIR="$tmp/st" bash "$hook"; }
mkdir -p "$tmp/st"

# a project with code_scope: hooks, src/app.ts, tests
p="$tmp/proj"; mkdir -p "$p/.a" "$p/sub"
printf 'name: x\ndocs: _docs\ncode_scope: hooks, src/app.ts, tests/\ncheck: true\n' > "$p/.a/project.md"
# its Windows form, as Claude Code sends it (cygpath when present, else the POSIX form)
w=$(cygpath -w "$p" 2>/dev/null) || w=$p

o=$(edit s1 "$w" "$w\\hooks\\scope.sh"); [ -z "$o" ] && ok "inside code_scope (Windows path, doubled backslashes): silent" || bad "inside Windows" "$o"
o=$(edit s1 "$p" "$p/hooks/scope.sh"); [ -z "$o" ] && ok "inside code_scope (POSIX path): silent" || bad "inside POSIX" "$o"
o=$(edit s1 "$w" "$w\\src\\app.ts"); [ -z "$o" ] && ok "an exact file in code_scope: silent" || bad "exact file" "$o"
o=$(edit s1 "$w" "$w\\tests\\x.sh" Write); [ -z "$o" ] && ok "a scope item written with a trailing /: silent" || bad "trailing /" "$o"
o=$(edit s1 "$w" "$w\\_docs\\board.md"); [ -z "$o" ] && ok "the docs folder: silent" || bad "docs" "$o"
o=$(edit s1 "$w" "$w\\sub\\x.ts"); [[ $o == *'"permissionDecision":"ask"'* && $(msg "$o") == "The A Skill scope: asked before editing sub/x.ts: outside code_scope (hooks, src/app.ts, tests/)" ]] && ok "outside code_scope: asks, with its line" || bad "outside" "$o"
o=$(edit s1 "$w" "$w\\hooks-old\\x.sh"); [[ $o == *'"permissionDecision":"ask"'* ]] && ok "hooks-old does not match hooks" || bad "prefix" "$o"
o=$(edit s1 "$w" "$w\\src\\app.tsx"); [[ $o == *'"permissionDecision":"ask"'* ]] && ok "src/app.tsx does not match src/app.ts" || bad "exact file prefix" "$o"
o=$(edit s1 "$w" "sub/rel.ts"); [[ $o == *'"permissionDecision":"ask"'* ]] && ok "a relative path outside: asks" || bad "relative" "$o"
o=$(edit s1 "$w" "$w\\sub\\n.ipynb" NotebookEdit notebook_path); [[ $o == *'"permissionDecision":"ask"'* ]] && ok "NotebookEdit outside: asks" || bad "notebook" "$o"
o=$(edit s1 "$w" "$w\\.a\\project.md"); [[ $o == *'"permissionDecision":"ask"'* && $(msg "$o") == "The A Skill scope: asked before editing "*".a/project.md: the A Skill settings (.a/project.md), which only you change" ]] && ok ".a/project.md: always asks" || bad "project.md" "$o"
q="$tmp/new"; mkdir -p "$q"
o=$(edit s1 "$q" "$q/.a/project.md" Write); [[ $o == *'"permissionDecision":"ask"'* ]] && ok ".a/project.md being created: asks" || bad "project.md create" "$o"
o=$(edit s1 "$w" "$tmp/elsewhere/x.txt"); [ -z "$o" ] && ok "a file outside the project: silent" || bad "outside project" "$o"
o=$(edit s1 "$w\\sub" "$w\\sub\\deep.ts"); [[ $o == *'"permissionDecision":"ask"'* ]] && ok "cwd below the project folder: the project is found" || bad "cwd below" "$o"
o=$(edit s1 "$q" "$q/x.ts"); [ -z "$o" ] && ok "no .a/project.md: silent" || bad "no project" "$o"

# non-canonical paths and another working folder (build review round 1, findings 5.2-1 and 5.2-2)
o=$(edit s1 "$w" "$w\\hooks\\..\\.a\\.\\project.md" Write); [[ $(msg "$o") == *".a/project.md: the A Skill settings"* ]] && ok "hooks/../.a/./project.md: resolved, asks as .a/project.md" || bad "dotdot project.md" "$o"
o=$(edit s1 "$w" "$w\\hooks\\..\\.a\\project.md." Write); [[ $(msg "$o") == *".a/project.md: the A Skill settings"* ]] && ok "a trailing dot (Windows drops it): asks as .a/project.md" || bad "trailing dot" "$o"
o=$(edit s1 "$w" "$w\\hooks\\..\\secret.txt"); [[ $(msg "$o") == *"asked before editing secret.txt: outside code_scope"* ]] && ok "hooks/../secret.txt: resolved, asks" || bad "dotdot outside" "$o"
o=$(edit s1 "$w" "$w\\_docs\\..\\.git\\config"); [[ $o == *'"permissionDecision":"ask"'* ]] && ok "_docs/../.git/config: not taken as the docs folder" || bad "docs dotdot" "$o"
o=$(edit s1 "$w" "hooks/../other.txt"); [[ $o == *'"permissionDecision":"ask"'* ]] && ok "relative hooks/../other.txt: asks" || bad "relative dotdot" "$o"
o=$(edit s1 "$w" "\\\\?\\$w\\other.txt"); [[ $o == *'"permissionDecision":"ask"'* ]] && ok "a \\\\?\\ long path: asks" || bad "long path prefix" "$o"
o=$(edit s1 "$w" "$w\\hooks\\\\x.sh"); [ -z "$o" ] && ok "a doubled separator inside code_scope: silent" || bad "double sep" "$o"
o=$(edit s1 "$tmp" "$w\\sub\\x.ts"); [[ $o == *'"permissionDecision":"ask"'* ]] && ok "cwd above the project: the project is found from the file" || bad "cwd above" "$o"
o=$(edit s1 "$w" "$w\\HOOKS\\x.sh"); [ -z "$o" ] && ok "a Windows path in another case: same folder, silent" || bad "windows case" "$o"
o=$(printf '{"session_id":"s1","tool_name":"Edit","tool_input":{"file_path":"sub/x.ts"}}' | SCOPE_STATE_DIR="$tmp/st" bash "$hook"); [[ $o != *permissionDecision* && $(msg "$o") == "The A Skill scope: could not resolve sub/x.ts (no working folder given); not checked" ]] && ok "a relative path with no cwd: says so, no decision" || bad "no cwd" "$o"

# build review round 2 (5.2: a network path, a stream suffix, and Q10: another project is named in the line)
unc="//localhost/${w:0:1}\$${w:2}"; unc=${unc//\\//}
if [ -f "$unc/.a/project.md" ]; then
  o=$(edit s1 "$w" "\\\\localhost\\${w:0:1}\$${w:2}\\sub\\x.ts"); [[ $o == *'"permissionDecision":"ask"'* ]] && ok "a \\\\server\\share path into the project: asks" || bad "unc" "$o"
else ok "a \\\\server\\share path: skipped (the admin share is not reachable here)"; fi
o=$(edit s1 "$w" "$w\\.a\\project.md::\$DATA"); [[ $(msg "$o") == *".a/project.md: the A Skill settings"* ]] && ok "a ::\$DATA stream on .a/project.md: asks as the settings file" || bad "ads" "$o"
x="$tmp/other"; mkdir -p "$x/.a"; printf 'docs: _docs\ncode_scope: src\n' > "$x/.a/project.md"
xw=$(cygpath -w "$x" 2>/dev/null) || xw=$x
o=$(edit s1 "$w" "$xw\\notes.txt"); [[ $(msg "$o") == "The A Skill scope: asked before editing notes.txt in other: outside code_scope (src)" ]] && ok "an edit in another A Skill project: checked against its code_scope, the project named (Q10)" || bad "other project" "$o"

# code_scope not set: one line per session, no decision
r="$tmp/noscope"; mkdir -p "$r/.a"; printf 'name: x\ndocs: _docs\ncode_scope: <the only paths the agent may change, comma separated>\n' > "$r/.a/project.md"
o=$(edit s2 "$r" "$r/a.ts"); [[ $o != *permissionDecision* && $(msg "$o") == "The A Skill scope: code_scope is not set in .a/project.md; edits are not limited" ]] && ok "unset code_scope: one notice line" || bad "unset first" "$o"
o=$(edit s2 "$r" "$r/b.ts"); [ -z "$o" ] && ok "unset code_scope: not repeated in the same session" || bad "unset second" "$o"
o=$(edit s3 "$r" "$r/b.ts"); [[ $(msg "$o") == *"code_scope is not set"* ]] && ok "unset code_scope: shown again in a new session" || bad "unset new session" "$o"

# a project that names its docs folder with the older key docs_root: (feature 2)
d="$tmp/oldkey"; mkdir -p "$d/.a"; printf 'name: x\ndocs_root: docs/\ncode_scope: src\n' > "$d/.a/project.md"
o=$(edit s1 "$d" "$d/docs/board.md"); [ -z "$o" ] && ok "docs_root: the docs folder is silent, as docs: is" || bad "docs_root docs folder" "$o"

# unreadable input
o=$(printf '{"session_id":"s4"}' | SCOPE_STATE_DIR="$tmp/st" bash "$hook"); [[ $o != *permissionDecision* && $(msg "$o") == "The A Skill scope: could not read the file path; not checked" ]] && ok "unreadable input: says so, no decision" || bad "unreadable" "$o"

# ---- A-OUT (feature 16): a subagent writes its own report with no prompt; a:reporter writes nothing else
rr=$tmp/runs; command -v cygpath >/dev/null 2>&1 && rr=$(cygpath -m "$tmp")/runs
mkdir -p "$rr/proj"
# sub <agent_type> <agent_id> <path> [tool]: a PreToolUse input as a subagent's Write arrives (real shape from the live test)
sub() { printf '{"session_id":"as1","cwd":"%s","permission_mode":"auto","agent_id":"%s","agent_type":"%s","hook_event_name":"PreToolUse","tool_name":"%s","tool_input":{"file_path":"%s","content":"x"}}' "$(esc "$w")" "$2" "$1" "${4:-Write}" "$(esc "$3")" | AOUT_RUNS="$rr" SCOPE_STATE_DIR="$tmp/st" bash "$hook"; }
id=ab12cd34ef56
o=$(sub general-purpose $id "$rr/proj/16-03-review-ab12cd.md"); [[ $o == *'"permissionDecision":"allow"'* ]] && ok "A-OUT: a general-purpose subagent writes its own report with no prompt" || bad "own report allowed" "$o"
o=$(sub a:reporter $id "$rr/proj/16-03-review-ab12cd.md"); [[ $o == *'"permissionDecision":"allow"'* ]] && ok "A-OUT: a:reporter writes its own report with no prompt" || bad "reporter own report" "$o"
o=$(sub a:reporter $id "$rr/proj/16-03-review-ab12cd.md" Edit); [[ $o == *'"permissionDecision":"allow"'* ]] && ok "A-OUT: ... also with Edit (the one reformat)" || bad "own report by Edit" "$o"
o=$(sub a:reporter $id "$rr/proj/16-03-review-ffffff.md"); [[ $o == *'"permissionDecision":"deny"'* ]] && ok "A-OUT: a:reporter is refused another agent's report" || bad "reporter other report" "$o"
o=$(sub a:reporter $id "$w/hooks/scope.sh"); [[ $o == *'"permissionDecision":"deny"'* ]] && ok "A-OUT: a:reporter is refused a source file" || bad "reporter source" "$o"
o=$(sub a:reporter $id "$p/.a/notes.md"); [[ $o == *'"permissionDecision":"deny"'* ]] && ok "A-OUT: a:reporter is refused a file in the project's settings folder" || bad "reporter settings" "$o"
o=$(sub a:reporter $id "$rr/proj/../../x-ab12cd.md"); [[ $o == *'"permissionDecision":"deny"'* ]] && ok "A-OUT: a:reporter is refused a .. path out of the runs folder" || bad "reporter .." "$o"
o=$(sub a:reporter $id "C:/Windows/Temp/x-ab12cd.md"); [[ $o == *'"permissionDecision":"deny"'* ]] && ok "A-OUT: a:reporter is refused a name ending -id6.md outside the runs folder" || bad "reporter outside" "$o"
o=$(sub general-purpose $id "$rr/proj/16-03-review-ffffff.md"); [ -z "$o" ] && ok "A-OUT: a general-purpose subagent writing another agent's report is left to the normal prompt" || bad "other report, general" "$o"
o=$(sub general-purpose $id "$w/hooks/scope.sh"); [ -z "$o" ] && ok "A-OUT: a general-purpose subagent's other writes are unchanged (inside code_scope: silent)" || bad "general other write" "$o"
o=$(sub council:reviewer $id "$rr/proj/16-03-review-ab12cd.md"); [ -z "$o" ] && ok "A-OUT: another plugin's agent is not touched" || bad "other plugin" "$o"
o=$(sub "" $id "$rr/proj/16-03-review-ab12cd.md"); [ -z "$o" ] && ok "A-OUT: an empty agent_type (Claude Code's own agent) is not touched" || bad "empty type" "$o"
o=$(printf '{"session_id":"as2","cwd":"%s","tool_name":"Write","tool_input":{"file_path":"%s","content":"x"}}' "$(esc "$w")" "$(esc "$rr/proj/16-03-review-ab12cd.md")" | AOUT_RUNS="$rr" SCOPE_STATE_DIR="$tmp/st" bash "$hook"); [ -z "$o" ] && ok "A-OUT: the main agent (no agent_id) is not touched" || bad "main agent" "$o"

printf '\n%s passed, %s failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
