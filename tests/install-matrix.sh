#!/usr/bin/env sh
# Installer matrix for the on-by-default hook (install.sh / uninstall.sh). Runs the real scripts against throwaway
# home folders: settings.json missing, empty, full (other hook, token, non-English text), not plain JSON; a
# machine with no working Python; other hosts (Antigravity present, a skills folder given by hand). Needs a working Python itself (to read the results).  sh tests/install-matrix.sh
# Exit code 0 = every check passed. Never touches the real ~/.claude.
REPO="$(cd "$(dirname "$0")/.." && pwd)"
ROOT="$(mktemp -d)"; FAIL=0
PY=""; for c in python3 python; do "$c" -c "" 2>/dev/null && PY="$c" && break; done
[ -n "$PY" ] || { echo "this test needs a working python3 or python"; exit 2; }
native() { command -v cygpath >/dev/null 2>&1 && cygpath -m "$1" || echo "$1"; }   # Windows Python cannot read /d/... paths
check() { if [ "$2" = 1 ]; then echo "ok   $1"; else echo "FAIL $1"; FAIL=$((FAIL+1)); fi; }
q() { "$PY" -c "import json,sys; s=json.load(open(sys.argv[1],encoding='utf-8')); $1" "$(native "$2")"; }   # q '<expr printing 1/0>' file
UNI='café 日本 —'
STUB="$ROOT/no-python-bin"; mkdir -p "$STUB"; for c in python3 python; do printf '#!/bin/sh\nexit 9009\n' > "$STUB/$c"; chmod +x "$STUB/$c"; done
echo "install-matrix on sh ($PY for reading results)"
for case in missing empty full notjson nopython; do
  H="$ROOT/$case"; S="$H/.claude/settings.json"; mkdir -p "$H/.claude"
  case $case in
    empty) : > "$S";;
    full|nopython) printf '{"env":{"FAKE_TOKEN":"keep-me","NOTE":"%s"},"hooks":{"UserPromptSubmit":[{"hooks":[{"type":"command","command":"echo other"}]}],"SessionStart":[{"matcher":"clear","hooks":[{"type":"command","command":"echo mine"}]}]}}' "$UNI" > "$S";;
    notjson) printf '// a comment\n{"env":{}}' > "$S";;
  esac
  before="$(cat "$S" 2>/dev/null)"
  if [ $case = nopython ]; then LOG="$(HOME="$H" PATH="$STUB:$PATH" sh "$REPO/install.sh" 2>&1)"
  else LOG="$(HOME="$H" sh "$REPO/install.sh" 2>&1; HOME="$H" sh "$REPO/install.sh" 2>&1)"; fi   # twice: must not duplicate
  P="$H/.a/auto-pointer.md"
  check "[$case] pointer is plain ASCII" "$(LC_ALL=C grep -q '[^[:print:][:space:]]' "$P" && echo 0 || echo 1)"
  check "[$case] Copilot instructions file written" "$([ -f "$H/.copilot/instructions/a-skill.instructions.md" ] && echo 1 || echo 0)"
  if [ $case = notjson ] || [ $case = nopython ]; then
    check "[$case] settings left byte-for-byte untouched" "$([ "$(cat "$S")" = "$before" ] && echo 1 || echo 0)"
    check "[$case] installer says NOT added" "$(echo "$LOG" | grep -q "NOT added" && echo 1 || echo 0)"
    continue
  fi
  ours='[h for g in s["hooks"]["UserPromptSubmit"] for h in g["hooks"] if "auto-pointer.md" in h["command"]]'
  check "[$case] exactly one A Skill hook after two installs" "$(q "print(int(len($ours)==1))" "$S")"
  check "[$case] hook names its shell" "$(q "print(int($ours[0].get('shell')=='bash'))" "$S")"
  CMD="$(q "print($ours[0]['command'])" "$S")"
  OUT="$(bash -c "$CMD")"; CODE=$?
  check "[$case] hook prints the pointer, exit 0" "$(echo "$OUT" | head -1 | grep -q '^The A Skill is the default workflow' && [ $CODE = 0 ] && echo 1 || echo 0)"
  clr='[h for g in s.get("hooks",{}).get("SessionStart",[]) if g.get("matcher")=="clear" for h in g["hooks"] if "clear-pointer.md" in h["command"]]'
  check "[$case] exactly one /clear hook after two installs, with its shell" "$(q "print(int(len($clr)==1 and $clr[0].get('shell')=='bash'))" "$S")"
  OUT="$(bash -c "$(q "print($clr[0]['command'])" "$S")")"; CODE=$?
  check "[$case] /clear hook prints the clear pointer (plain ASCII, nothing unfilled), exit 0" "$(echo "$OUT" | head -1 | grep -q '^The A Skill: this chat started after /clear' && [ $CODE = 0 ] && ! LC_ALL=C grep -q '[^[:print:][:space:]]' "$H/.a/clear-pointer.md" && ! grep -q '{{' "$H/.a/clear-pointer.md" && echo 1 || echo 0)"
  if [ $case = full ]; then
    check "[$case] other hook, token, non-English text kept" "$(q "print(int(s['env']['FAKE_TOKEN']=='keep-me' and s['env']['NOTE']=='café 日本 —' and any(h['command']=='echo other' for g in s['hooks']['UserPromptSubmit'] for h in g['hooks'])))" "$S")"
    check "[$case] the user's own SessionStart hook kept" "$(q "print(int(any(h['command']=='echo mine' for g in s['hooks']['SessionStart'] for h in g['hooks'])))" "$S")"
  fi
  check "[$case] Claude Code default mode set to auto, recorded as set by the A Skill" "$([ "$(q "print(s.get('permissions',{}).get('defaultMode'))" "$S")" = auto ] && grep -q '^auto_permission_state: set:unset ' "$H/.a/settings.md" && echo 1 || echo 0)"
  mv "$P" "$P.hidden"; OUT="$(bash -c "$CMD")"; CODE=$?; mv "$P.hidden" "$P"
  check "[$case] pointer missing: hook says so, exit 0" "$(echo "$OUT" | grep -q 'pointer file missing' && [ $CODE = 0 ] && echo 1 || echo 0)"
  HOME="$H" sh "$H/.a/templates/uninstall.sh" --yes >/dev/null 2>&1
  check "[$case] uninstall removes the hook" "$(q "print(int(not [h for g in s.get('hooks',{}).get('UserPromptSubmit',[]) for h in g['hooks'] if 'auto-pointer.md' in h['command']]))" "$S")"
  check "[$case] uninstall removes the default mode it set" "$(q "print(int('permissions' not in s))" "$S")"
  check "[$case] uninstall removes pointer and Copilot file" "$([ ! -e "$P" ] && [ ! -e "$H/.copilot/instructions/a-skill.instructions.md" ] && echo 1 || echo 0)"
  check "[$case] uninstall removes the /clear hook and its text" "$(q "print(int(not $clr))" "$S" | grep -q 1 && [ ! -e "$H/.a/clear-pointer.md" ] && echo 1 || echo 0)"
  [ $case = full ] && check "[$case] after uninstall: other hooks, token, non-English text intact" "$(q "print(int(s['env']['FAKE_TOKEN']=='keep-me' and s['env']['NOTE']=='café 日本 —' and len(s['hooks']['UserPromptSubmit'])==1 and len(s['hooks']['SessionStart'])==1))" "$S")"
done
# --- Claude Code's default permission mode (auto_permission_mode): a mode the user set is changed only on their yes,
# asked once; a no is recorded so it is never asked again; uninstall and off put back what the A Skill replaced.
perm() { q "p=s.get('permissions',{}); print(p.get('$2'))" "$1/.claude/settings.json"; }   # perm <home> <key>
state() { sed -n 's/^auto_permission_state[[:space:]]*:[[:space:]]*\([^[:space:]#]*\).*/\1/p' "$1/.a/settings.md"; }
newhome() { h="$ROOT/am-$1"; mkdir -p "$h/.claude"; [ -z "$2" ] || printf '%s' "$2" > "$h/.claude/settings.json"; echo "$h"; }
run() { h="$1"; shift; HOME="$h" sh "$REPO/install.sh" "$@" 2>&1; }
unin() { HOME="$1" sh "$1/.a/templates/uninstall.sh" --yes >/dev/null 2>&1; }
H="$(newhome plan '{"permissions":{"defaultMode":"plan"}}')"
LOG="$(run "$H")"
check "[auto mode] a mode the user set is kept and the installer asks" "$([ "$(perm "$H" defaultMode)" = plan ] && echo "$LOG" | grep -q "NEEDS DECISION: .*'plan'" && echo 1 || echo 0)"
LOG="$(run "$H" --auto-mode no)"
check "[auto mode] answer no: kept, recorded with a no-reminders note" "$([ "$(perm "$H" defaultMode)" = plan ] && [ "$(state "$H")" = declined ] && grep -q 'user said no.*no reminders' "$H/.a/settings.md" && echo "$LOG" | grep -q 'never asked again' && echo 1 || echo 0)"
LOG="$(run "$H")"
check "[auto mode] after a no, the next update does not ask again" "$(echo "$LOG" | grep -q 'NEEDS DECISION' && echo 0 || echo 1)"
H="$(newhome yes '{"permissions":{"defaultMode":"acceptEdits","disableAutoMode":"disable"},"env":{"FAKE_TOKEN":"keep-me"}}')"
LOG="$(run "$H")"
check "[auto mode] auto mode turned off by the user: asks, names it" "$(echo "$LOG" | grep -q 'NEEDS DECISION: .*disableAutoMode' && [ "$(perm "$H" disableAutoMode)" = disable ] && echo 1 || echo 0)"
run "$H" --auto-mode yes >/dev/null
check "[auto mode] answer yes: auto, turn-off removed, old values recorded, token kept" "$([ "$(perm "$H" defaultMode)" = auto ] && [ "$(perm "$H" disableAutoMode)" = None ] && [ "$(state "$H")" = set:acceptEdits+disable ] && [ "$(q "print(s['env']['FAKE_TOKEN'])" "$H/.claude/settings.json")" = keep-me ] && echo 1 || echo 0)"
unin "$H"
check "[auto mode] uninstall puts back the user's mode and turn-off, record reset" "$([ "$(perm "$H" defaultMode)" = acceptEdits ] && [ "$(perm "$H" disableAutoMode)" = disable ] && [ "$(state "$H")" = none ] && echo 1 || echo 0)"
H="$(newhome off '')"; run "$H" >/dev/null
sed -i 's/^auto_permission_mode:[[:space:]]*on/auto_permission_mode: off/' "$H/.a/settings.md"
LOG="$(run "$H")"
check "[auto mode] switched off after the A Skill set it: put back, record reset" "$([ "$(perm "$H" defaultMode)" = None ] && [ "$(state "$H")" = none ] && echo "$LOG" | grep -q 'put back' && echo 1 || echo 0)"
run "$H" >/dev/null
check "[auto mode] off: never set on a later install" "$([ "$(perm "$H" defaultMode)" = None ] && echo 1 || echo 0)"
H="$(newhome changed '')"; run "$H" >/dev/null
sed -i 's/"auto"/"plan"/' "$H/.claude/settings.json"
LOG="$(run "$H")"
check "[auto mode] changed by the user after the A Skill set it: left alone, never asked" "$([ "$(perm "$H" defaultMode)" = plan ] && [ "$(state "$H")" = declined ] && ! echo "$LOG" | grep -q 'NEEDS DECISION' && echo 1 || echo 0)"
unin "$H"
check "[auto mode] uninstall leaves a mode the user changed" "$([ "$(perm "$H" defaultMode)" = plan ] && echo 1 || echo 0)"
H="$(newhome own '{"permissions":{"defaultMode":"auto"}}')"; run "$H" >/dev/null; unin "$H"
check "[auto mode] auto the user set themselves survives uninstall" "$([ "$(perm "$H" defaultMode)" = auto ] && [ "$(state "$H")" = none ] && echo 1 || echo 0)"
# --- the machine: settings from an older version, always_on, and which projects need /A.project.repair
H="$ROOT/machine"; mkdir -p "$H/.a"; SET="$H/.a/settings.md"
printf -- '---\n# old settings\nverbosity: normal          # the user'"'"'s own value\nreview:\n  auto_tier: on\n---\n\n# About this file\n' > "$SET"
for p in healthy stale moved; do mkdir -p "$H/$p/.a"; done
cp "$REPO/templates/project.md" "$H/healthy/.a/project.md"; cp "$REPO/templates/project.md" "$H/moved/.a/project.md"
{ sed "s|{{skills_root}}|$(native "$H/.a/skills")|g" "$REPO/templates/always-on.md"; printf "\n# the project's own rules\n"; } > "$H/healthy/CLAUDE.md"
sed 's|{{skills_root}}|C:/x/.a/skills|g' "$REPO/templates/always-on.md" > "$H/moved/CLAUDE.md"
printf -- '---\nproject_name: stale\ndocs_root: docs/\n---\n' > "$H/stale/.a/project.md"
printf "# the project's own rules\n\n<!-- A-skill: begin (managed by /A.project.start) -->\nan old block\n<!-- A-skill: end -->\n" > "$H/stale/CLAUDE.md"
mkdir -p "$H/stale/.a/scripts"; echo "# old copy" > "$H/stale/.a/scripts/map_build.py"
printf '| Project | Path |\n| --- | --- |\n| healthy | %s |\n| stale | %s |\n| gone | %s |\n| moved | %s |\n' "$(native "$H/healthy")" "$(native "$H/stale")" "$(native "$H/gone")" "$(native "$H/moved")" > "$H/.a/projects.md"
LOG="$(HOME="$H" sh "$REPO/install.sh" 2>&1)"
FRONT="$(awk '/^---[ \t]*$/ { n++; next } n == 1' "$SET")"
check "[machine] new settings keys added inside the front matter" "$(echo "$FRONT" | grep -q '^always_on' && echo "$FRONT" | grep -q '^pages_server' && echo 1 || echo 0)"
check "[machine] the user's own setting value kept" "$(grep -q '^verbosity: normal' "$SET" && echo 1 || echo 0)"
check "[machine] installer says which settings it added" "$(echo "$LOG" | grep -q 'New settings added .*always_on' && echo 1 || echo 0)"
check "[machine] stale project named with its findings" "$(echo "$LOG" | grep 'stale (' | grep -q 'config lacks' && echo "$LOG" | grep -q 'not at the top of CLAUDE.md' && echo "$LOG" | grep -q 'older version' && echo "$LOG" | grep -q "old copies of the A Skill's helper scripts" && echo 1 || echo 0)"
check "[machine] missing project folder named" "$(echo "$LOG" | grep -q 'gone (.*no .a/project.md there any more' && echo 1 || echo 0)"
check "[machine] project whose block points at a missing skills folder named" "$(echo "$LOG" | grep -q 'moved (.*points at C:/x/.a/skills, which has no core/SKILL.md' && echo 1 || echo 0)"
check "[machine] healthy project not mentioned" "$(echo "$LOG" | grep -q '  healthy (' && echo 0 || echo 1)"
sed -i 's/^always_on:[[:space:]]*on/always_on: off/' "$SET"; HOME="$H" sh "$REPO/install.sh" >/dev/null 2>&1
check "[machine] always_on off: no /clear hook" "$(q "print(int(not [h for g in s.get('hooks',{}).get('SessionStart',[]) for h in g['hooks'] if 'clear-pointer.md' in h['command']]))" "$H/.claude/settings.json")"
check "[machine] always_on off: no A Skill hook, no Copilot file" "$(q "print(int(not [h for g in s.get('hooks',{}).get('UserPromptSubmit',[]) for h in g['hooks'] if 'auto-pointer.md' in h['command']]))" "$H/.claude/settings.json" | grep -q 1 && [ ! -e "$H/.copilot/instructions/a-skill.instructions.md" ] && echo 1 || echo 0)"
sed -i 's/^always_on:[[:space:]]*off/always_on: on/' "$SET"; HOME="$H" sh "$REPO/install.sh" >/dev/null 2>&1
check "[machine] always_on back on: one /clear hook" "$(q "print(int(len([h for g in s['hooks']['SessionStart'] for h in g['hooks'] if 'clear-pointer.md' in h['command']])==1))" "$H/.claude/settings.json")"
check "[machine] always_on back on: hook and Copilot file back" "$(q "print(int(len([h for g in s['hooks']['UserPromptSubmit'] for h in g['hooks'] if 'auto-pointer.md' in h['command']])==1))" "$H/.claude/settings.json" | grep -q 1 && [ -e "$H/.copilot/instructions/a-skill.instructions.md" ] && echo 1 || echo 0)"
LOG="$(HOME="$H" PATH="$STUB:$PATH" sh "$REPO/install.sh" 2>&1)"
check "[machine] no working Python: project check says it was skipped" "$(echo "$LOG" | grep -q 'project check skipped' && echo 1 || echo 0)"
# --- other hosts: Antigravity on the machine, a skills folder given by hand, a skill of the user's own named a-*
H="$ROOT/hosts"; AGY="$H/.gemini/config"; OWN="$AGY/skills/a-mine"; EXTRA="$H/other host/skills"; mkdir -p "$OWN" "$H/.claude"
printf -- '---\nname: a-mine\ndescription: a skill the user wrote\n---\n' > "$OWN/SKILL.md"
SUB="$H/.a/subskills/demo"; mkdir -p "$SUB"; echo "a plug-in skill the user added" > "$SUB/SKILL.md"; echo "| demo | listed |" > "$H/.a/subskills/INDEX.md"
N_CMDS="$(ls "$REPO"/commands/copilot/A.*.prompt.md | wc -l | tr -d ' ')"
VERSION="$(tr -d '\r\n' < "$REPO/VERSION")"
LOG="$(HOME="$H" sh "$REPO/install.sh" --skills-dir "$EXTRA" 2>&1; HOME="$H" sh "$REPO/install.sh" 2>&1)"   # second run without the option: the folder is remembered
for d in "$AGY/skills" "$EXTRA"; do
  check "[hosts] one skill folder per command in $d" "$([ "$(ls -d "$d"/a-*/ | grep -vc a-mine)" = "$N_CMDS" ] && echo 1 || echo 0)"
  check "[hosts] a-plan names itself, points at the method, nothing unfilled" "$(grep -q '^name: a-plan$' "$d/a-plan/SKILL.md" && grep -q "$H/.a/skills" "$d/a-plan/SKILL.md" && ! grep -q '{{' "$d/a-plan/SKILL.md" && echo 1 || echo 0)"
done
check "[hosts] long command name becomes a valid skill name" "$([ -f "$AGY/skills/a-plan-lean-overcomplication-check/SKILL.md" ] && echo 1 || echo 0)"
RULE="$AGY/plugins/a-skill/rules/a-skill.md"
check "[hosts] Antigravity always-on rule carries the pointer and the version" "$(grep -q '^trigger: always_on$' "$RULE" && grep -q "A Skill $VERSION active" "$RULE" && [ -f "$AGY/plugins/a-skill/plugin.json" ] && echo 1 || echo 0)"
check "[hosts] pointer has its version filled in" "$(grep -q "A Skill $VERSION active" "$H/.a/auto-pointer.md" && ! grep -q '{{' "$H/.a/auto-pointer.md" && echo 1 || echo 0)"
check "[hosts] installer says how to check it is active" "$(echo "$LOG" | grep -q "A Skill $VERSION active" && echo 1 || echo 0)"
check "[hosts] two installs leave the user's subskills exactly as they were" "$([ "$(cat "$SUB/SKILL.md")" = "a plug-in skill the user added" ] && [ "$(cat "$H/.a/subskills/INDEX.md")" = "| demo | listed |" ] && [ "$(ls "$H/.a/subskills" | wc -l | tr -d ' ')" = 2 ] && echo 1 || echo 0)"
HOME="$H" sh "$H/.a/templates/uninstall.sh" --yes >/dev/null 2>&1
check "[hosts] uninstall leaves the user's subskills exactly as they were" "$([ "$(cat "$SUB/SKILL.md")" = "a plug-in skill the user added" ] && [ "$(cat "$H/.a/subskills/INDEX.md")" = "| demo | listed |" ] && echo 1 || echo 0)"
check "[hosts] uninstall removes every skill folder it wrote and the Antigravity rule" "$([ -z "$(ls -d "$AGY"/skills/a-*/ "$EXTRA"/a-*/ 2>/dev/null | grep -v a-mine)" ] && [ ! -e "$AGY/plugins/a-skill" ] && echo 1 || echo 0)"
check "[hosts] the user's own a-mine skill is untouched" "$(grep -q 'a skill the user wrote' "$OWN/SKILL.md" && echo 1 || echo 0)"
H="$ROOT/nohosts"; mkdir -p "$H/.claude"; HOME="$H" sh "$REPO/install.sh" >/dev/null 2>&1
check "[hosts] no Antigravity on the machine: nothing written under .gemini" "$([ ! -e "$H/.gemini" ] && echo 1 || echo 0)"
rm -rf "$ROOT"
[ $FAIL = 0 ] && echo "all checks passed on sh" || echo "$FAIL check(s) FAILED on sh"
exit $FAIL
