#!/bin/bash
# Checks hooks/help.sh (the /a:help command: a UserPromptSubmit hook that prints hooks/help.md and blocks the prompt, so no model
# turn happens). Run: bash tests/help-fixtures.sh
# It works on temporary copies of the plugin folder: the real one is never changed.
here=$(cd "${0%/*}/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1  <- $2"; }
has() { [[ $1 == *"$2"* ]]; }
# rr <prompt text> [plugin root]: the hook with the prompt on stdin
rr() { printf '{"session_id":"x","cwd":"%s","prompt":"%s"}' "$tmp" "$1" | CLAUDE_PLUGIN_ROOT="${2:-$here}" bash "$here/hooks/help.sh" 2>&1; }
# named <text> <command name>: the whole name is in the text (followed by a space, a bracket, a backslash-n or the end)
named() { [[ $1 =~ /a:$2([[:space:]\[\\]|$) ]]; }
cmds() { for d in "$here"/skills/*/; do n=${d%/}; n=${n##*/}; case "$n" in docs|context|report) ;; *) echo "$n";; esac; done; }

# R1 the hook prints and blocks; every typed command is in the text by whole name
o=$(rr '/a:help')
has "$o" '"decision":"block"' && ok "R1 /a:help blocks the prompt" || bad "R1 /a:help blocks the prompt" "${o:0:120}"
has "$o" 'WORKFLOW' && ok "R1 the workflow line is printed" || bad "R1 the workflow line is printed" "${o:0:120}"
miss=""; for n in $(cmds); do named "$o" "$n" || miss="$miss $n"; done
[ -z "$miss" ] && ok "R1 every typed command is named" || bad "R1 every typed command is named" "missing:$miss"
o2=$(rr '/a:help  \n'); has "$o2" '"decision":"block"' && ok "R1 trailing spaces and a final newline are allowed" || bad "R1 trailing spaces and a final newline are allowed" "${o2:0:100}"
# R4 the considered-closed sentence
has "$o" 'considered closed' && has "$o" '/a:verify' && has "$o" '/a:close' && ok "R4 the considered-closed sentence" || bad "R4 the considered-closed sentence" "${o:0:200}"

# R2 other text passes with no output (a following words case gets one line of context for the model, no block)
for p in '/a:helpful' '/a:status' 'please run /a:help now' 'hello' '/a:help\nmore text'; do
  o=$(rr "$p"); [ -z "$o" ] && ok "R2 passes: $p" || bad "R2 passes: $p" "${o:0:120}"
done
o=$(rr '/a:help foo')
{ has "$o" 'additionalContext' && has "$o" 'A Skill /a:help' && ! has "$o" '"decision"'; } && ok "R2 /a:help foo adds one context line, no block" || bad "R2 /a:help foo adds one context line, no block" "${o:0:160}"
o=$(rr '/a:help'); has "$o" 'additionalContext' && bad "R2 plain /a:help adds no context line" "$o" || ok "R2 plain /a:help adds no context line"

# R3 the list cannot go stale: a skill folder without a line, a line without a skill folder, a prefix-named folder
mkdir -p "$tmp/p1"; cp -r "$here/skills" "$here/hooks" "$tmp/p1/"
chk() { # chk <root>: names the skill folders missing from the list and the listed names with no folder
  local r=$1 txt n m=""; txt=$(cat "$r/hooks/help.md" 2>/dev/null)
  for d in "$r"/skills/*/; do n=${d%/}; n=${n##*/}; case "$n" in docs|context|report) continue;; esac; [[ $txt =~ /a:$n([[:space:]\[]|$) ]] || m="$m $n"; done
  while IFS= read -r n; do [ -d "$r/skills/$n" ] || m="$m ?$n"; done < <(grep -o '/a:[a-z][a-z-]*' <<< "$txt" | sed 's|/a:||' | sort -u)
  printf '%s' "$m"
}
r=$(chk "$here"); [ -z "$r" ] && ok "R3 the list matches skills/" || bad "R3 the list matches skills/" "$r"
mkdir -p "$tmp/p1/skills/zzfake"; r=$(chk "$tmp/p1"); [[ $r == *zzfake* ]] && ok "R3 a new skill without a line is caught" || bad "R3 a new skill without a line is caught" "got '$r'"
rm -rf "$tmp/p1/skills/zzfake"; mkdir -p "$tmp/p1/skills/commit-p"; r=$(chk "$tmp/p1"); [[ $r == *commit-p* ]] && ok "R3 a prefix-named folder is not hidden by a longer name" || bad "R3 a prefix-named folder is not hidden by a longer name" "got '$r'"
rm -rf "$tmp/p1/skills/commit-p"; rm -rf "$tmp/p1/skills/handoff"; r=$(chk "$tmp/p1"); [[ $r == *'?handoff'* ]] && ok "R3 a line without a skill is caught" || bad "R3 a line without a skill is caught" "got '$r'"

# a missing help.md is said in one line, never silent
mkdir -p "$tmp/p2/hooks"; cp "$here"/hooks/*.sh "$tmp/p2/hooks/"
o=$(rr '/a:help' "$tmp/p2"); has "$o" '"decision":"block"' && has "$o" 'help.md' && ok "a missing help.md is told" || bad "a missing help.md is told" "${o:0:160}"

# R5 hooks.json runs hooks/help.sh (seen failing on a copy without the entry); the skill file exists
grep -q 'hooks/help.sh' "$here/hooks/hooks.json" && ok "R5 hooks.json runs hooks/help.sh" || bad "R5 hooks.json runs hooks/help.sh" "no entry"
grep -v 'hooks/help.sh' "$here/hooks/hooks.json" > "$tmp/hooks-without.json"
grep -q 'hooks/help.sh' "$tmp/hooks-without.json" && bad "R5 the entry check fails without the entry" "still found" || ok "R5 the entry check fails without the entry"
[ -f "$here/skills/help/SKILL.md" ] && grep -q 'disable-model-invocation: true' "$here/skills/help/SKILL.md" && ok "R5 skills/help/SKILL.md exists" || bad "R5 skills/help/SKILL.md exists" "missing"
grep -q $'\r' "$here/hooks/help.sh" "$here/hooks/help.md" 2>/dev/null && bad "LF endings" "CR found" || ok "LF endings"

printf '%s passed, %s failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
