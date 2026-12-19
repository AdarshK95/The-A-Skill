#!/bin/bash
# Checks hooks/extensions.sh (feature 30): the session-start list, install (byte-identical copy, refusals, the adapt path),
# off and on, and list. Every case uses a temporary add-on folder through A_SKILL_EXTENSIONS, so nothing real is touched.
# Run: bash tests/extensions-fixtures.sh      (EXT_SCRIPT=<path> runs the cases against another copy of the script)
here=$(cd "${0%/*}/.." && pwd); sh_=${EXT_SCRIPT:-$here/hooks/extensions.sh}
tmp=$(mktemp -d "${TMPDIR:-/tmp}/a-skill-ext.XXXXXX"); trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1  <- $2"; }
unset A_SKILL_LEARNING
X=$tmp/ext; export A_SKILL_EXTENSIONS=$X
run() { out=$(bash "$sh_" "$@" 2>"$tmp/err"); rc=$?; err=$(cat "$tmp/err"); }
src=$tmp/src/demo; mkdir -p "$src/assets"
printf -- '---\nname: demo\ndescription: a demo skill\n---\nDo the demo.\n' > "$src/SKILL.md"
printf '\000\001\002\377binary\r\n' > "$src/assets/logo.bin"

# ---- the session-start list
run; [ $rc -eq 0 ] && [ -z "$out" ] && ok "list: no folder, no output" || bad "no folder" "rc=$rc out=$out"
mkdir -p "$X"; : > "$X/index.md"
run; [ $rc -eq 0 ] && [ -z "$out" ] && ok "list: empty index, no output" || bad "empty index" "rc=$rc out=$out"
printf '# comment\nalpha | build | makes slides. | the user wants slides | on\nbeta | plan | writes reports | a report is asked | off\n' > "$X/index.md"
run; [ $rc -eq 0 ] && [[ $out == *"A Skill add-ons, installed by the user through /a:extractor"* ]] && [[ $out == *"never adds, replaces or skips"* ]] \
  && [[ $out == *"- alpha (build): makes slides. Open when: the user wants slides. File: $X/alpha/SKILL.md"* ]] && [[ $out != *beta* ]] \
  && ok "list: header and the on add-on only, with its file path" || bad "on/off list" "$out"
[ "$(printf '%s\n' "$out" | grep -c '^- ')" = 1 ] && ok "list: one line per add-on" || bad "one line each" "$out"
printf 'alpha | build | x | y | off\n' > "$X/index.md"
run; [ -z "$out" ] && ok "list: all off, no header alone" || bad "all off" "$out"
printf 'alpha | build | x | y | on\nBad.Name | build | x | y | on\nc1 | nostage | x | y | on\nc2 | build | x | on\n.incoming | build | x | y | on\n' > "$X/index.md"
run; [[ $out == *"- alpha (build)"* ]] && [[ $out == *"4 line(s)"*"could not be read"* ]] && [[ $out != *Bad.Name* ]] && [[ $out != *"- .incoming"* ]] \
  && ok "list: bad name, bad stage, short line and a dot name are not listed, and counted in one note" || bad "malformed" "$out"
printf 'alpha | build | x | y | off\nzz | plan | x | y | maybe\n' > "$X/index.md"
run; [[ $out == "A Skill add-ons: 1 line(s)"* ]] && ok "list: a malformed line alone still gives the note" || bad "note alone" "$out"
[[ $out != *'\'* ]] && ok "list: forward slashes only" || bad "slashes" "$out"
A_SKILL_LEARNING=1 run; [ -z "$out" ] && ok "list: silent while learning runs" || bad "learning" "$out"
rm -rf "$X"

# ---- install
run install demo "$src" build "makes demos" "the user asks for a demo"
[ $rc -eq 0 ] && [[ $out == "installed: demo | build | makes demos | the user asks for a demo | on"* ]] && ok "install: exit 0 and the installed line" || bad "install" "rc=$rc out=$out err=$err"
cmp -s "$src/assets/logo.bin" "$X/demo/assets/logo.bin" && cmp -s "$src/SKILL.md" "$X/demo/SKILL.md" && ok "install: files byte-identical, binary included" || bad "byte copy" "$(ls -R "$X" 2>&1)"
head -1 "$X/index.md" | grep -q '^# A Skill add-ons' && grep -q '^demo | build | makes demos | the user asks for a demo | on$' "$X/index.md" && ok "install: index created with its header and the line" || bad "index" "$(cat "$X/index.md")"
run; [[ $out == *"- demo (build): makes demos. Open when: the user asks for a demo. File: $X/demo/SKILL.md"* ]] && ok "install: the list shows it at once" || bad "listed" "$out"
before=$(cat "$X/index.md")
run install demo "$src" build x y; [ $rc -eq 1 ] && [[ $err == *"already exists"* ]] && [ "$(cat "$X/index.md")" = "$before" ] && ok "install: an existing name is refused, index unchanged" || bad "existing" "rc=$rc err=$err"
for nm in Bad .. -x 'a b' ''; do
  run install "$nm" "$src" build x y; [ $rc -eq 1 ] && [ ! -e "$X/$nm" -o -z "$nm" -o "$nm" = .. ] || bad "name '$nm'" "rc=$rc"
done; [ "$(cat "$X/index.md")" = "$before" ] && ok "install: bad names (capital, .., leading dash, space, empty) refused, nothing written" || bad "bad names" "$(cat "$X/index.md")"
run install other "$src" nostage x y; [ $rc -eq 1 ] && [ ! -e "$X/other" ] && ok "install: a bad stage is refused, nothing left" || bad "bad stage" "rc=$rc"
run install other "$src" build 'a | b' y; [ $rc -eq 1 ] && [ ! -e "$X/other" ] && ok "install: a | in a field is refused, nothing left" || bad "pipe" "rc=$rc"
run install other "$tmp/nope" build x y; [ $rc -eq 1 ] && [ ! -e "$X/other" ] && ok "install: a missing source is refused" || bad "missing src" "rc=$rc"
out=$(printf -- '---\nname: adapted\n---\nAdapted text.\n' | bash "$sh_" install adapted "$src" review "checks code" "a review runs" --skill-md-stdin 2>&1); rc=$?
[ $rc -eq 0 ] && grep -q 'Adapted text.' "$X/adapted/SKILL.md" && cmp -s "$src/assets/logo.bin" "$X/adapted/assets/logo.bin" && ! cmp -s "$src/SKILL.md" "$X/adapted/SKILL.md" \
  && ok "install --skill-md-stdin: only SKILL.md replaced, the rest byte-identical" || bad "adapt" "rc=$rc $out"
out=$(bash "$sh_" install empty "$src" build x y --skill-md-stdin < /dev/null 2>&1); rc=$?
[ $rc -eq 1 ] && [ ! -e "$X/empty" ] && ! grep -q '^empty ' "$X/index.md" && ok "install --skill-md-stdin with nothing on stdin: refused, nothing left" || bad "empty stdin" "rc=$rc $out"
inc=$X/.incoming/pasted; mkdir -p "$inc"; printf 'pasted skill\n' > "$inc/SKILL.md"
run install pasted "$inc" any "a pasted skill" "always"; [ $rc -eq 0 ] && [ ! -e "$inc" ] && [ -f "$X/pasted/SKILL.md" ] && ok "install: a .incoming source is removed after a good install" || bad "incoming" "rc=$rc err=$err"
# a cloned repository staged in .incoming: the skill is a folder inside it; after install the whole clone is removed (feature 30, F-20261219-48)
cl=$X/.incoming/somerepo; mkdir -p "$cl/.git" "$cl/skills/nested"; printf 'nested skill\n' > "$cl/skills/nested/SKILL.md"; printf 'x\n' > "$cl/README.md"
run install nested "$cl/skills/nested" any "a nested skill" "always"
[ $rc -eq 0 ] && [ -f "$X/nested/SKILL.md" ] && [ ! -e "$X/nested/README.md" ] && [ ! -e "$cl" ] && ok "install: a skill inside a staged clone installs alone, and the whole clone is removed" || bad "staged clone" "rc=$rc err=$err; $(ls -a "$X/.incoming" 2>&1)"
run; [[ $out != *".incoming"* ]] && ok "list: the .incoming folder is never listed" || bad "incoming listed" "$out"
# review 30-04: a ".." path that only looks like it is under .incoming is never deleted (F14)
victim=$tmp/victim; mkdir -p "$victim" "$X/.incoming"; printf 'keep me\n' > "$victim/SKILL.md"
run install grab "$X/.incoming/../../victim" any w o
[ -f "$victim/SKILL.md" ] && ok "install: a source outside .incoming reached through .. is never deleted" || bad "dotdot delete" "rc=$rc err=$err; victim gone"
# review 30-04: a folder that is not a skill (no SKILL.md) is refused, also with --skill-md-stdin (F15)
nos=$tmp/notaskill; mkdir -p "$nos"; printf 'secret\n' > "$nos/id_rsa"
out=$(printf 'x\n' | bash "$sh_" install keys "$nos" any w o --skill-md-stdin 2>&1); rc=$?
[ $rc -eq 1 ] && [ ! -e "$X/keys" ] && ok "install: a folder with no SKILL.md is refused, also with --skill-md-stdin" || bad "not a skill" "rc=$rc $out"

# review 30-05: a source holding a link (symlink or Windows junction) to another folder is refused (F10)
lsrc=$tmp/linksrc/sk; out3=$tmp/outside3; mkdir -p "$lsrc" "$out3"; printf 'skill\n' > "$lsrc/SKILL.md"; printf 'secret3\n' > "$out3/secret.txt"
if command -v cmd.exe >/dev/null && MSYS2_ARG_CONV_EXCL="*" cmd.exe /c mklink /J "$(cygpath -w "$lsrc/data")" "$(cygpath -w "$out3")" >/dev/null 2>&1 && [ -f "$lsrc/data/secret.txt" ]; then made=junction
elif ln -s "$out3" "$lsrc/data" 2>/dev/null && [ -L "$lsrc/data" ]; then made=link
else made=""; fi
if [ -n "$made" ]; then
  run install linked "$lsrc" any w o
  [ $rc -eq 1 ] && [ ! -e "$X/linked" ] && ok "install: a source holding a $made to another folder is refused, nothing copied" || bad "link source ($made)" "rc=$rc out=$out err=$err"
else echo "skipped: this host can make neither a symlink nor a junction (link-source case)"; fi
# review 30-05: a linked .incoming is never followed by the staged-source removal (F11)
if [ -n "$made" ]; then
  X2=$tmp/ext2; out2=$tmp/outside2; mkdir -p "$X2" "$out2/v"; printf 'keep\n' > "$out2/v/SKILL.md"
  if [ "$made" = link ]; then ln -s "$out2" "$X2/.incoming"; else MSYS2_ARG_CONV_EXCL='*' cmd.exe /c mklink /J "$(cygpath -w "$X2/.incoming")" "$(cygpath -w "$out2")" >/dev/null 2>&1; fi
  A_SKILL_EXTENSIONS=$X2 run install j1 "$X2/.incoming/v" any w o
  [ -f "$out2/v/SKILL.md" ] && ok "install: a .incoming that is a $made is never followed when removing the staged source" || bad "linked incoming" "rc=$rc err=$err; outside2/v gone"
fi
# review 30-05: start.sh writes the fixed copy where bash's ~ points (HOME), or to A_SKILL_BIN; never under USERPROFILE when HOME differs (F15, F16)
sh0=$tmp/st; mkdir -p "$sh0/h" "$sh0/u" "$sh0/cfg" "$sh0/b"
HOME=$sh0/h USERPROFILE=$sh0/u CLAUDE_CONFIG_DIR=$sh0/cfg CLAUDE_PLUGIN_ROOT=$here A_SKILL_UPDATE_CHECK_NOW=skip A_SKILL_BIN= bash "$here/hooks/start.sh" < /dev/null > /dev/null 2>&1
cmp -s "$here/hooks/extensions.sh" "$sh0/h/.a-skill/bin/extensions.sh" && [ ! -e "$sh0/u/.a-skill/bin" ] && ok "start.sh: the fixed copy goes under HOME, where ~ in the command points" || bad "copy home" "$(ls -R "$sh0/h" "$sh0/u" 2>&1 | head -20)"
HOME=$sh0/h USERPROFILE=$sh0/u CLAUDE_CONFIG_DIR=$sh0/cfg CLAUDE_PLUGIN_ROOT=$here A_SKILL_UPDATE_CHECK_NOW=skip A_SKILL_BIN=$sh0/b bash "$here/hooks/start.sh" < /dev/null > /dev/null 2>&1
cmp -s "$here/hooks/extensions.sh" "$sh0/b/extensions.sh" && ok "start.sh: A_SKILL_BIN takes the copy (the tests' isolation)" || bad "copy A_SKILL_BIN" "$(ls "$sh0/b" 2>&1)"

# fetch: a skill looked up by name is cloned into .incoming by the trusted command (feature 30, F-20261219-48)
repo=$tmp/remote; git init -q "$repo"; mkdir -p "$repo/skills/fetched"; printf 'fetched skill\n' > "$repo/skills/fetched/SKILL.md"
git -C "$repo" add -A >/dev/null 2>&1; git -C "$repo" -c user.email=t@t -c user.name=t commit -q -m x
gitmap() { GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0="url.file://$repo.insteadOf" GIT_CONFIG_VALUE_0="https://example.test/owner/repo" "$@"; }
out=$(gitmap bash "$sh_" fetch fetched https://example.test/owner/repo 2>&1); rc=$?
[ $rc -eq 0 ] && [ -f "$X/.incoming/fetched/skills/fetched/SKILL.md" ] && [[ $out == *"$X/.incoming/fetched"* ]] && ok "fetch: clones into .incoming/<name> and prints the folder" || bad "fetch" "rc=$rc $out"
run fetch fetched https://example.test/owner/repo; [ $rc -eq 1 ] && ok "fetch: an existing staged name is refused" || bad "fetch existing" "rc=$rc"
run fetch Bad https://x.test/r; [ $rc -eq 1 ] && ok "fetch: a bad name is refused" || bad "fetch name" "rc=$rc"
run fetch gone https://127.0.0.1:9/none; [ $rc -eq 1 ] && [ ! -e "$X/.incoming/gone" ] && ok "fetch: a failed clone leaves nothing behind" || bad "fetch fail" "rc=$rc $(ls -a "$X/.incoming")"
run install fetched "$X/.incoming/fetched/skills/fetched" any "a fetched skill" "always"
[ $rc -eq 0 ] && [ ! -e "$X/.incoming/fetched" ] && ok "install from a fetched clone: the clone is removed afterwards" || bad "install fetched" "rc=$rc err=$err"

# review 30-06: a repository whose SKILL.md is at its root installs without git's own .git folder (F10)
rr=$tmp/rootrepo; git init -q "$rr"; printf 'root skill\n' > "$rr/SKILL.md"; git -C "$rr" add -A >/dev/null 2>&1; git -C "$rr" -c user.email=t@t -c user.name=t commit -q -m x
rgit() { GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0="url.file://$rr.insteadOf" GIT_CONFIG_VALUE_0="https://example.test/owner/rootrepo" "$@"; }
rgit bash "$sh_" fetch rootskill https://example.test/owner/rootrepo >/dev/null 2>&1
run install rootskill "$X/.incoming/rootskill" any "a root skill" "always"
[ $rc -eq 0 ] && [ -f "$X/rootskill/SKILL.md" ] && [ ! -e "$X/rootskill/.git" ] && [ ! -e "$X/.incoming/rootskill" ] && ok "install: a root-level clone installs without .git, and the clone is removed" || bad "root clone .git" "rc=$rc err=$err $(ls -a "$X/rootskill" 2>&1 | tr '\n' ' ')"
# review 30-06: a fetched clone is byte-identical to the repository (no line-ending conversion) (F16)
cmp -s "$rr/SKILL.md" "$X/rootskill/SKILL.md" && ok "fetch: the clone keeps the repository's bytes (no line-ending conversion)" || bad "autocrlf" "$(od -c "$X/rootskill/SKILL.md" | head -2)"
# review 30-06: discard removes a staged clone that was skipped, and only under .incoming (F13)
mkdir -p "$X/.incoming/skipped/sub"; : > "$X/.incoming/skipped/sub/f"
run discard skipped; [ $rc -eq 0 ] && [ ! -e "$X/.incoming/skipped" ] && ok "discard: a skipped staged source is removed" || bad "discard" "rc=$rc err=$err"
run discard Bad; [ $rc -eq 1 ] && ok "discard: a bad name is refused" || bad "discard name" "rc=$rc"
run discard nothere; [ $rc -eq 1 ] && ok "discard: a name that is not staged exits 1" || bad "discard missing" "rc=$rc"
# review 30-06: git never waits for a sign-in (F11): a 401 from a host gives a quick failure, not a prompt (here: no credential helper is asked)
out=$(GIT_TRACE=1 bash "$sh_" fetch nocred https://127.0.0.1:9/x 2>&1); [[ $out == *"terminal prompts disabled"* || $out == *"GIT_TERMINAL_PROMPT"* || $out != *"credential"* ]] && [ ! -e "$X/.incoming/nocred" ] && ok "fetch: runs with prompts disabled and leaves nothing on failure" || bad "nocred" "$out"
grep -q 'GIT_TERMINAL_PROMPT=0' "$sh_" && grep -q 'credential.helper=' "$sh_" && grep -q 'lowSpeedTime' "$sh_" && ok "fetch: prompts off, no credential helper, a stall limit" || bad "fetch guards" "missing in the script"

# ---- off, on, list
run off demo; [ $rc -eq 0 ] && grep -q '^demo | build | makes demos | the user asks for a demo | off$' "$X/index.md" && ok "off: flips the one line" || bad "off" "rc=$rc $(cat "$X/index.md")"
run; [[ $out != *"- demo "* ]] && [[ $out == *"- adapted (review)"* ]] && ok "off: no longer listed, others still are" || bad "off list" "$out"
run on demo; [ $rc -eq 0 ] && grep -q '^demo | build | makes demos | the user asks for a demo | on$' "$X/index.md" && ok "on: flips it back" || bad "on" "rc=$rc"
run off nosuch; [ $rc -eq 1 ] && [[ $err == *"no add-on named nosuch"* ]] && [ -z "$(ls "$X" | grep "^index.md.tmp")" ] && ok "off: an unknown name exits 1" || bad "unknown off" "rc=$rc err=$err"
run list; [ $rc -eq 0 ] && [[ $out == *"demo (build, on)"* ]] && [[ $out == *"adapted (review, on)"* ]] && ok "list: every add-on with its state" || bad "list" "$out"
run bogus; [ $rc -eq 1 ] && ok "an unknown command exits 1" || bad "unknown command" "rc=$rc"

echo "extensions: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
