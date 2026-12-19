#!/bin/bash
# Checks the status line entry (hooks/statusline-shim.sh) and its chain to another plugin's status line, and the
# installer's -Chain / -ChainFrom / -Remove (install-statusline.ps1). Run: bash tests/statusline-fixtures.sh
# Everything runs in a temporary folder: the real ~/.claude is never touched.
here=$(cd "${0%/*}/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1  <- $2"; }
json='{"session_id":"fxsl-SID","model":{"display_name":"Opus"},"context_window":{"remaining_percentage":79,"context_window_size":1000000},"cost":{"total_cost_usd":1.5}}'
# a fresh config folder per case: the plugin pointer is set, and an optional chain command
newcfg() { local d="$tmp/$1"; mkdir -p "$d/a-skill"; printf '%s' "$here" > "$d/a-skill/plugin-root"; [ -n "$2" ] && printf '%s\n' "$2" > "$d/a-skill/statusline-chain"; printf '%s' "$d"; }
run() { printf '%s' "${json//SID/$2}" | CLAUDE_CONFIG_DIR="$1" bash "$here/hooks/statusline-shim.sh"; }
now() { date +%s%N; }

# (a) no chain file: only our line, and the status file is saved
c=$(newcfg a); o=$(run "$c" a1)
[[ $o == "Opus | ctx 21% of 1M | \$1.50" ]] && [ -f /tmp/a-skill-status-fxsl-a1 ] && [[ $(cat /tmp/a-skill-status-fxsl-a1) == "21 79 1000000 1.5" ]] && ok "no chain: only our line, status file saved" || bad "no chain" "$o"
base=$o; basefile=$(cat /tmp/a-skill-status-fxsl-a1)
# (b) a chain command: our line first, then its output; the same JSON reaches it
c=$(newcfg b 'bash -c '"'"'in=$(cat); echo "cognee saw ${#in} bytes"'"'"''); o=$(run "$c" b1); want=$(printf '%s' "${json//SID/b1}" | wc -c)
[[ $o == "$base"$'\n'"cognee saw $want bytes" ]] && ok "chain: our line, then the other line, same JSON" || bad "chain" "$o"
# (c) a chain that fails: our line and a visible notice
c=$(newcfg c 'echo boom; exit 3'); o=$(run "$c" c1)
[[ $o == "$base"$'\n'"other status line failed" ]] && ok "failing chain: said, ours untouched" || bad "failing" "$o"
# (d) a chain that has never printed and prints nothing: only our line
c=$(newcfg d 'true'); o=$(run "$c" d1)
[[ $o == "$base" ]] && ok "silent chain that never printed: only our line" || bad "silent" "$o"
# (f) a chain that hangs, with a child process that keeps running: cut off, ours printed, captured through a pipe. The delay it adds
# (against a run with no chain, so the machine's own process start-up time does not count) stays near the 2 second limit, far from the 20 seconds the child runs
t0=$(now); run "$(newcfg f0)" f0 | cat > /dev/null; t1=$(now); base_ms=$(( (t1-t0)/1000000 ))
c=$(newcfg f 'echo start; sleep 20 | cat; echo end'); t0=$(now); o=$(run "$c" f1 | cat); t1=$(now); ms=$(( (t1-t0)/1000000 )); add=$((ms-base_ms))
[[ $o == "$base"$'
'"other status line timed out" && $add -lt 3000 ]] && ok "hanging chain: cut off, ours printed, adds ${add} ms (run ${ms} ms, without chain ${base_ms} ms)" || bad "hanging" "adds ${add} ms (run ${ms}, base ${base_ms}): $o"
# (g) our line and the saved file are identical with no chain, a chain, a failing chain and a hanging chain
same=1
for v in b c f; do
  cv=$(newcfg "g$v" "$(cat "$tmp/$v/a-skill/statusline-chain")"); ov=$(run "$cv" a1 | head -n 1)
  [[ $ov == "$base" ]] && [[ $(cat /tmp/a-skill-status-fxsl-a1) == "$basefile" ]] || same=0
done
[ $same = 1 ] && ok "our line and the status file are identical with and without a chain" || bad "identical" "differs"
# (h) hooks/turnend.sh is not edited by this feature: pass its recorded checksum in TURNEND_SUM to check it
sum=$(sha256sum "$here/hooks/turnend.sh" | cut -d' ' -f1)
if [ -n "$TURNEND_SUM" ]; then [ "$sum" = "$TURNEND_SUM" ] && ok "turnend.sh checksum unchanged" || bad "turnend" "$sum"; else echo "skipped: TURNEND_SUM not given (turnend.sh checksum)"; fi
# (i) a chain that printed once and now prints nothing: a hint; one that never printed stays silent (case d)
c=$(newcfg i 'echo hello'); run "$c" i1 > /dev/null; printf '%s\n' 'true' > "$c/a-skill/statusline-chain"; o=$(run "$c" i1)
[[ $o == "$base"$'\n'"other status line printed nothing (it worked before: its command may have moved, run install-statusline.ps1 -Chain again)" ]] && ok "chain that worked and now prints nothing: a hint" || bad "printed nothing" "$o"

# (e) the installer, on temporary settings files (skipped where PowerShell is absent)
ps=$(command -v powershell.exe || command -v pwsh)
if [ -z "$ps" ]; then echo "skipped: no powershell (installer cases)"; else
  w() { cygpath -w "$1" 2>/dev/null || printf '%s' "$1"; }
  mkdir -p "$tmp/home"   # the installer's uninstall touches <USERPROFILE>\.a-skill\bin (feature 30): a temporary home, so the real one is never touched
  inst() { USERPROFILE="$(w "$tmp/home")" "$ps" -NoProfile -ExecutionPolicy Bypass -File "$(w "$here/install-statusline.ps1")" -PluginRoot "$(w "$here")" "$@" 2>&1; }
  cog='[ -x \"C:\\x\\cognee-statusline.sh\" ] && exec \"C:\\x\\cognee-statusline.sh\" || true'
  s="$tmp/e1/settings.json"; mkdir -p "$tmp/e1"; printf '{"statusLine":{"type":"command","command":"%s","refreshInterval":2}}\n' "$cog" > "$s"
  o=$(inst -SettingsPath "$(w "$s")"); [[ $o == *"-Chain"* ]] && grep -q cognee-statusline "$s" && ok "installer: another status line is refused and -Chain is named" || bad "refuse" "$o"
  inst -SettingsPath "$(w "$s")" -Chain > /dev/null
  grep -q 'a-skill/statusline.sh' "$s" && ! grep -q refreshInterval "$s" && grep -q 'cognee-statusline' "$tmp/e1/a-skill/statusline-chain" && ok "installer -Chain: ours installed with no refresh interval, the old command stored" || bad "chain" "$(cat "$s")"
  inst -SettingsPath "$(w "$s")" -Remove > /dev/null
  grep -q 'cognee-statusline' "$s" && grep -q refreshInterval "$s" && [ ! -f "$tmp/e1/a-skill/statusline-chain" ] && ok "installer -Remove: the old status line is restored, the chain files removed" || bad "restore" "$(cat "$s")"
  # -Remove with a chain saved, but the status line was changed to another one since: it is left alone
  s="$tmp/e3/settings.json"; mkdir -p "$tmp/e3"; printf '{"statusLine":{"type":"command","command":"%s","refreshInterval":2}}\n' "$cog" > "$s"
  inst -SettingsPath "$(w "$s")" -Chain > /dev/null
  printf '{"statusLine":{"type":"command","command":"echo mine-x"}}\n' > "$s"
  o=$(inst -SettingsPath "$(w "$s")" -Remove)
  grep -q 'mine-x' "$s" && ! grep -q 'cognee-statusline' "$s" && [[ $o == *"not ours"* ]] && ok "installer -Remove: a status line that is not ours is left alone, even with a chain saved" || bad "remove foreign" "$o | $(cat "$s")"
  # -ChainFrom a backup, and a backup holding another status line is never overwritten
  s="$tmp/e2/settings.json"; mkdir -p "$tmp/e2"; printf '{"statusLine":{"type":"command","command":"bash \\"%s/a-skill/statusline.sh\\""}}\n' "$tmp/e2" > "$s"
  printf '{"statusLine":{"type":"command","command":"%s","refreshInterval":2}}\n' "$cog" > "$s.bak-a-skill"
  o=$(inst -SettingsPath "$(w "$s")" -Chain -ChainFrom "$(w "$s.bak-a-skill")")
  grep -q 'cognee-statusline' "$tmp/e2/a-skill/statusline-chain" && grep -q 'cognee-statusline' "$s.bak-a-skill-2" && [[ $o == *cognee-statusline* ]] && ok "installer -ChainFrom: the command is stored and shown, the backup kept as .bak-a-skill-2" || bad "chainfrom" "$o"
  # a second, different foreign backup: the earlier .bak-a-skill-2 is kept and the new one goes to -3
  s="$tmp/e4/settings.json"; mkdir -p "$tmp/e4"; printf '{"statusLine":{"type":"command","command":"bash \\"%s/a-skill/statusline.sh\\""}}\n' "$tmp/e4" > "$s"
  printf '{"statusLine":{"type":"command","command":"%s","refreshInterval":2}}\n' "$cog" > "$s.bak-a-skill"
  printf '{"statusLine":{"type":"command","command":"echo other-b"}}\n' > "$s.bak-a-skill-2"
  inst -SettingsPath "$(w "$s")" -Chain -ChainFrom "$(w "$s.bak-a-skill")" > /dev/null
  grep -q 'other-b' "$s.bak-a-skill-2" && grep -q 'cognee-statusline' "$s.bak-a-skill-3" && ok "installer: a second foreign backup is kept as .bak-a-skill-3, the first one untouched" || bad "backup numbering" "$(ls "$tmp/e4")"
  # feature 30: the seven permission rules (failure records, add-on folder, add-ons command) are added, and -Remove takes them
  # out with the add-ons command's fixed copy, while the add-ons themselves stay
  s="$tmp/e5/settings.json"; mkdir -p "$tmp/e5"; printf '{}\n' > "$s"
  inst -SettingsPath "$(w "$s")" > /dev/null
  al=$(perl -MJSON::PP -e 'local $/; my $j=decode_json(<STDIN>); print join("\n", @{$j->{permissions}{allow}})' < "$s")
  [ "$(printf '%s\n' "$al" | grep -c .)" = 7 ] && printf '%s\n' "$al" | grep -qx 'Write(~/.a-skill/extensions/\*\*)' && printf '%s\n' "$al" | grep -qx 'Bash(bash ~/.a-skill/bin/extensions.sh:\*)' \
    && ok "installer: the seven permission rules, with the add-on folder and the add-ons command" || bad "ps1 rules" "$al"
  mkdir -p "$tmp/home/.a-skill/bin" "$tmp/home/.a-skill/extensions/kept"; : > "$tmp/home/.a-skill/bin/extensions.sh"; : > "$tmp/home/.a-skill/extensions/kept/SKILL.md"
  inst -SettingsPath "$(w "$s")" -Remove > /dev/null
  al=$(perl -MJSON::PP -e 'local $/; my $j=decode_json(<STDIN>); my $a=$j->{permissions}{allow}; print ref($a) ? scalar(@$a) : 0' < "$s")
  [ "$al" = 0 ] && [ ! -e "$tmp/home/.a-skill/bin/extensions.sh" ] && [ -f "$tmp/home/.a-skill/extensions/kept/SKILL.md" ] \
    && ok "installer -Remove: the rules and the fixed copy go, the add-ons stay" || bad "ps1 remove" "rules=$al $(ls -R "$tmp/home/.a-skill" 2>&1)"
fi

echo "$pass passed, $fail failed"; [ "$fail" -eq 0 ]
