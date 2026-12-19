#!/bin/bash
# Checks install.sh (the Mac installer): a stub `claude`, a temporary home and a temporary settings.json, so nothing real is touched.
# Run: bash tests/install-sh-fixtures.sh      Needs perl with JSON::PP (the same as install.sh).
here=$(cd "${0%/*}/.." && pwd); inst="$here/install.sh"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/a-skill-inst.XXXXXX"); trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1  <- $2"; }
export HOME=$tmp/home; mkdir -p "$HOME" "$tmp/bin" "$tmp/cfg"
unset CLAUDE_CODE_EXECPATH CLAUDE_CONFIG_DIR USERPROFILE   # a Mac has no USERPROFILE; with it, install.sh would touch the real Windows home (feature 30)
S=$tmp/cfg/settings.json
log=$tmp/claude.log
# the stub: records its arguments; STUB_FAIL_ADD, STUB_FAIL_UPDATE and STUB_FAIL_INSTALL make that call exit 1
cat > "$tmp/bin/claude" <<'EOF'
#!/bin/bash
printf '%s\n' "$*" >> "$STUB_LOG"
case "$1 $2 $3" in
  "plugin marketplace add") [ -n "$STUB_FAIL_ADD" ] && { echo "already exists"; exit 1; };;
  "plugin marketplace update") [ -n "$STUB_FAIL_UPDATE" ] && { echo "cannot update"; exit 1; };;
  "plugin install a@a-skill") [ -n "$STUB_FAIL_INSTALL" ] && { echo "install failed"; exit 1; };;
esac
echo "stub ok: $*"; exit 0
EOF
chmod +x "$tmp/bin/claude"
export STUB_LOG=$log
P="$tmp/bin:$PATH"
run() { PATH=$P bash "$inst" --settings "$S" "$@" 2>&1; }
# jget <file> <perl expression on $s>: the value inside the parsed JSON
jget() { SL_F=$1 SL_E=$2 perl -MJSON::PP -e 'local $/; open(my $f,"<",$ENV{SL_F}) or exit 9; my $s=JSON::PP->new->decode(<$f>); my $v=eval $ENV{SL_E}; print defined $v ? $v : "UNDEF"'; }
reset() { rm -rf "$tmp/cfg" "$HOME/.a-skill" "$log"; mkdir -p "$tmp/cfg"; unset STUB_FAIL_ADD STUB_FAIL_UPDATE STUB_FAIL_INSTALL; }

# 1. a dry run changes nothing
reset; o=$(run --dry-run); rc=$?
[ "$rc" -eq 0 ] && [[ $o == *"would: claude plugin marketplace add"* && $o == *"Dry run finished"* ]] && [ ! -e "$S" ] && [ ! -e "$HOME/.a-skill" ] && [ ! -e "$log" ] && ok "dry run: says what it would do, writes nothing, calls nothing" || bad "dry run" "rc=$rc $o"

# 2. a full install on a machine with no settings.json
reset; o=$(run); rc=$?
[ "$rc" -eq 0 ] && [[ $o == *"Done."* ]] && ok "install: exit 0 and Done" || bad "install exit" "rc=$rc $o"
grep -q "^plugin marketplace add $here\$" "$log" && grep -q '^plugin install a@a-skill --scope user$' "$log" && ok "install: the two claude commands, as install.ps1 runs them" || bad "claude commands" "$(cat "$log" 2>/dev/null)"
[ "$(jget "$S" '$s->{statusLine}{type}')" = command ] && [[ $(jget "$S" '$s->{statusLine}{command}') == *"a-skill/statusline.sh"* ]] && ok "install: statusLine entry written with the marker" || bad "statusLine entry" "$(cat "$S" 2>/dev/null | head -c 300)"
[ "$(jget "$S" 'scalar @{$s->{permissions}{allow}}')" = 7 ] && ok "install: the seven permission rules added (failure records, add-on folder, add-ons command)" || bad "permission rules" "$(cat "$S" | head -c 300)"
[ "$(jget "$S" 'join("\n", @{$s->{permissions}{allow}})' | grep -c -e '^Write(~/.a-skill/extensions/\*\*)$' -e '^Bash(bash ~/.a-skill/bin/extensions.sh:\*)$')" = 2 ] && ok "install: the add-on folder and the add-ons command are among them (feature 30)" || bad "add-on rules" "$(cat "$S" | head -c 600)"
[ -f "$tmp/cfg/a-skill/statusline.sh" ] && [ "$(cat "$tmp/cfg/a-skill/plugin-root")" = "$here" ] && ok "install: the stable status line file and the plugin pointer" || bad "stable files" "$(ls "$tmp/cfg/a-skill" 2>&1)"
pp=$(cat "$HOME/.a-skill/patterns-path" 2>/dev/null); [ -n "$pp" ] && [ -f "$pp" ] && ok "install: patterns-path names an existing file" || bad "patterns-path" "got '$pp'"
[ ! -e "$S.bak-a-skill" ] && ok "install: no backup when there was no settings.json" || bad "backup" "unexpected backup"

# 3. the same install again (ours is there): updated, nothing doubled
o=$(run --targets statusline); rc=$?
[ "$rc" -eq 0 ] && [[ $o == *"statusLine updated"* ]] && [ "$(jget "$S" 'scalar @{$s->{permissions}{allow}}')" = 7 ] && [ -f "$S.bak-a-skill" ] && ok "a second run updates and keeps seven rules, with a backup" || bad "second run" "rc=$rc $o"

# 4. another status line is refused without --force, settings.json untouched
reset; printf '{"statusLine":{"type":"command","command":"mystatus"},"theme":"dark"}' > "$S"; cp "$S" "$tmp/orig.json"
o=$(run --targets statusline); rc=$?
[ "$rc" -eq 1 ] && [[ $o == *"not ours"* ]] && cmp -s "$S" "$tmp/orig.json" && [ ! -e "$S.bak-a-skill" ] && ok "another status line: refused, exit 1, file untouched" || bad "refuse another" "rc=$rc $o"

# 5. --force replaces it and keeps theirs in the backup; a second run does not lose it
o=$(run --targets statusline --force); rc=$?
[ "$rc" -eq 0 ] && grep -q mystatus "$S.bak-a-skill" && [[ $(jget "$S" '$s->{statusLine}{command}') == *"a-skill/statusline.sh"* ]] && [ "$(jget "$S" '$s->{theme}')" = dark ] && ok "--force: replaced, the old entry is in the backup, other keys kept" || bad "force" "rc=$rc $o"
o=$(run --targets statusline); rc=$?
grep -q mystatus "$S.bak-a-skill-2" && ok "a second run after --force keeps the original status line in .bak-a-skill-2" || bad "backup rotation" "rc=$rc $(ls "$tmp/cfg")"

# 6. settings.json that is not JSON is left alone
reset; printf '{ not json' > "$S"; cp "$S" "$tmp/orig.json"
o=$(run --targets statusline); rc=$?
[ "$rc" -eq 1 ] && [[ $o == *"not plain JSON"* ]] && cmp -s "$S" "$tmp/orig.json" && ok "invalid JSON: NOT done, exit 1, file untouched" || bad "invalid JSON" "rc=$rc $o"

# 7. an empty object gets the entry
reset; printf '{}' > "$S"
o=$(run --targets statusline); rc=$?
[ "$rc" -eq 0 ] && [[ $o == *"statusLine added"* ]] && ok "an empty settings object: added" || bad "empty object" "rc=$rc $o"

# 8. uninstall takes out ours, the rules and the stable files; a status line that is not ours stays
reset; run > /dev/null; mkdir -p "$HOME/.a-skill/bin" "$HOME/.a-skill/extensions/kept"; : > "$HOME/.a-skill/bin/extensions.sh"; : > "$HOME/.a-skill/extensions/kept/SKILL.md"
o=$(run --uninstall); rc=$?
[ "$rc" -eq 0 ] && [ "$(jget "$S" '$s->{statusLine}')" = UNDEF ] && [ "$(jget "$S" 'scalar @{$s->{permissions}{allow}}')" = 0 ] && [ ! -e "$tmp/cfg/a-skill" ] && grep -q '^plugin uninstall a@a-skill$' "$log" && grep -q '^plugin marketplace remove a-skill$' "$log" && ok "uninstall: entry, rules and stable files gone; plugin and marketplace removed" || bad "uninstall" "rc=$rc $o $(ls "$tmp/cfg")"
[ ! -e "$HOME/.a-skill/bin/extensions.sh" ] && [ -f "$HOME/.a-skill/extensions/kept/SKILL.md" ] && ok "uninstall: the add-ons command's fixed copy is removed, the add-ons stay (feature 30)" || bad "add-ons on uninstall" "$(ls -R "$HOME/.a-skill" 2>&1)"
reset; printf '{"statusLine":{"type":"command","command":"mystatus"}}' > "$S"; cp "$S" "$tmp/orig.json"
o=$(run --targets statusline --uninstall); rc=$?
[ "$rc" -eq 1 ] && cmp -s "$S" "$tmp/orig.json" && ok "uninstall leaves a status line that is not ours (exit 1)" || bad "uninstall not ours" "rc=$rc $o"

# 9. a failing claude call: exit non-zero, no Done
reset; export STUB_FAIL_INSTALL=1
o=$(run --targets claude); rc=$?
[ "$rc" -ne 0 ] && [[ $o != *"Done."* && $o == *"NOT installed"* ]] && ok "a failed plugin install: exit non-zero, no Done" || bad "failed install" "rc=$rc $o"
reset; export STUB_FAIL_ADD=1
o=$(run --targets claude); rc=$?
[ "$rc" -eq 0 ] && grep -q '^plugin marketplace update a-skill$' "$log" && ok "a failed marketplace add followed by a good update is not a failure" || bad "add then update" "rc=$rc $o"
reset; export STUB_FAIL_ADD=1 STUB_FAIL_UPDATE=1
o=$(run --targets claude); rc=$?
[ "$rc" -ne 0 ] && [[ $o != *"Done."* ]] && ok "a failed add and a failed update: exit non-zero, no Done" || bad "add and update fail" "rc=$rc $o"

# 10. no claude program: the two /plugin lines are printed
reset; o=$(PATH="/usr/bin:/bin" bash "$inst" --settings "$S" --targets claude 2>&1); rc=$?
[ "$rc" -eq 0 ] && [[ $o == *"/plugin marketplace add $here"* && $o == *"/plugin install a@a-skill"* ]] && ok "no claude program: the two /plugin lines are printed" || bad "no claude" "rc=$rc $o"

# 11. an unknown option and --chain are said, not ignored
o=$(run --chain); rc=$?; [ "$rc" -eq 2 ] && [[ $o == *"not in install.sh"* ]] && ok "--chain: said, exit 2" || bad "--chain" "rc=$rc $o"
o=$(run --nope); rc=$?; [ "$rc" -eq 2 ] && ok "an unknown option: exit 2" || bad "unknown option" "rc=$rc $o"

# 12. the form the README gives: `bash install.sh` run inside its own folder (no slash in $0)
reset; o=$(cd "$here" && PATH=$P bash install.sh --dry-run --settings "$S" --targets claude 2>&1); rc=$?
[ "$rc" -eq 0 ] && [[ $o == *"Dry run finished"* ]] && ok "bash install.sh from its own folder runs" || bad "relative run" "rc=$rc $o"

# 13. --uninstall: a failing claude call is a failed step, not Done
reset; printf '#!/bin/bash\nexit 1\n' > "$tmp/bin/claude.fail"; cp "$tmp/bin/claude" "$tmp/bin/claude.ok"; cp "$tmp/bin/claude.fail" "$tmp/bin/claude"; chmod +x "$tmp/bin/claude"
o=$(run --targets claude --uninstall); rc=$?; cp "$tmp/bin/claude.ok" "$tmp/bin/claude"; chmod +x "$tmp/bin/claude"
[ "$rc" -ne 0 ] && [[ $o != *"Done."* ]] && ok "--uninstall with a failing claude: exit non-zero, no Done" || bad "uninstall failure" "rc=$rc $o"

echo "install-sh: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
