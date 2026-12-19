#!/bin/bash
# Installs The A Skill on a Mac (or Linux), where install.ps1 cannot run. It does for Claude Code what install.ps1 and
# install-statusline.ps1 do on Windows: registers this folder as the marketplace "a-skill" and installs the plugin "a" (commands
# /a:plan, /a:build ...), records where the known failure patterns live (~/.a-skill/patterns-path), and puts the status line
# (model, context, cost; it also feeds the context warnings at 60, 80, 90 and 95 percent) into settings.json.
# Written for bash 3.2 (a Mac's /bin/bash). The status line edit needs perl (every Mac has it, with JSON::PP).
#
#   bash install.sh                          both targets
#   bash install.sh --targets claude         only the plugin and the pattern pointer
#   bash install.sh --targets statusline     only the status line
#   bash install.sh --uninstall              take them out again (same --targets)
#   bash install.sh --dry-run                say what would be done, change nothing
#   bash install.sh --force                  replace (or on --uninstall remove) a status line that is not ours; never done without it
#   bash install.sh --settings <file>        another settings.json (default: <claude folder>/settings.json); the stable files go beside it
# Not ported from the Windows installers: keeping another plugin's status line under ours (-Chain), Antigravity, removing the
# old A Skill. settings.json is rewritten with its keys sorted (the content is the same); a backup is written first.
# It never prints the contents of your settings file. It exits 1 at the first step that fails and then does not say "Done".

d0=${0%/*}; [ "$d0" = "$0" ] && d0=.
root=$(cd "$d0" && pwd) || { echo "NOT done: cannot open the folder of install.sh"; exit 1; }
market="a-skill"
marker="a-skill/statusline.sh"
targets="claude,statusline"; dry=0; uninstall=0; force=0; settings=""
while [ $# -gt 0 ]; do
  case "$1" in
    --targets) targets=$2; shift;;
    --dry-run) dry=1;;
    --uninstall) uninstall=1;;
    --force) force=1;;
    --settings) settings=$2; shift;;
    --chain|--chain-from) echo "NOT done: $1 (keeping another status line under ours) is not in install.sh. Use --force to replace it, or add ours by hand."; exit 2;;
    -h|--help) sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'; exit 0;;
    *) echo "NOT done: unknown option $1 (see: bash install.sh --help)"; exit 2;;
  esac
  shift
done
case ",$targets," in *,claude,*) do_claude=1;; *) do_claude=0;; esac
case ",$targets," in *,statusline,*) do_status=1;; *) do_status=0;; esac
[ "$do_claude" = 1 ] || [ "$do_status" = 1 ] || { echo "NOT done: --targets names nothing known (claude, statusline)"; exit 2; }
home_=${HOME:-}
[ -n "$home_" ] || { echo "NOT done: HOME is not set"; exit 1; }
cfg=${CLAUDE_CONFIG_DIR:-$home_/.claude}
[ -n "$settings" ] || settings=$cfg/settings.json
fail=0
say() { printf '%s\n' "$1"; }
# act <what>: says what is done; in a dry run says it would be and returns 1, so the caller skips the work
act() { if [ "$dry" = 1 ]; then say "  would: $1"; return 1; fi; say "  $1"; return 0; }

# ---------- the Claude Code program ----------
find_claude() {
  local c best="" d
  c=$(command -v claude 2>/dev/null) && [ -n "$c" ] && { REPLY=$c; return 0; }
  if [ -n "${CLAUDE_CODE_EXECPATH:-}" ] && [ -x "$CLAUDE_CODE_EXECPATH" ]; then REPLY=$CLAUDE_CODE_EXECPATH; return 0; fi
  for d in "$home_"/.vscode/extensions/anthropic.claude-code-*/resources/native-binary/claude "$home_"/.vscode-insiders/extensions/anthropic.claude-code-*/resources/native-binary/claude; do
    [ -f "$d" ] && best=$d    # the glob is sorted, so the last is the highest version
  done
  [ -n "$best" ] && { REPLY=$best; return 0; }
  return 1
}
# run_claude <args>: OUT = what it printed, RC = its exit code
run_claude() { OUT=$("$claude_bin" "$@" 2>&1); RC=$?; }

if [ "$do_claude" = 1 ]; then
  say ""
  if [ "$uninstall" = 1 ]; then say "== Claude Code remove"; else say "== Claude Code install"; fi
  if find_claude; then claude_bin=$REPLY; else claude_bin=""; fi
  if [ -z "$claude_bin" ]; then
    say "  No claude program found. In Claude Code (terminal or VS Code panel) type these lines:"
    if [ "$uninstall" = 1 ]; then say "    /plugin uninstall a@$market"; say "    /plugin marketplace remove $market"
    else say "    /plugin marketplace add $root"; say "    /plugin install a@$market"; fi
  elif [ "$uninstall" = 1 ]; then
    if act "claude plugin uninstall a@$market"; then run_claude plugin uninstall "a@$market"; say "    $OUT"
      [ "$RC" -eq 0 ] || { say "    NOT uninstalled. Type in Claude Code:  /plugin uninstall a@$market"; fail=1; }; fi
    if act "claude plugin marketplace remove $market"; then run_claude plugin marketplace remove "$market"; say "    $OUT"
      [ "$RC" -eq 0 ] || { say "    NOT removed. Type in Claude Code:  /plugin marketplace remove $market"; fail=1; }; fi
  else
    say "  Using $claude_bin"
    if act "claude plugin marketplace add $root"; then
      run_claude plugin marketplace add "$root"
      if [ "$RC" -ne 0 ]; then
        say "    add said: $OUT"
        run_claude plugin marketplace update "$market"; say "    update said: $OUT"
        # a marketplace that is already there makes the add fail; the update then decides
        [ "$RC" -eq 0 ] || { say "    NOT registered. Type in Claude Code:  /plugin marketplace add $root"; fail=1; }
      else say "    $OUT"; fi
    fi
    if [ "$fail" = 0 ] && act "claude plugin install a@$market (scope user: every project)"; then
      run_claude plugin install "a@$market" --scope user; say "    $OUT"
      [ "$RC" -eq 0 ] || { say "    NOT installed. Type in Claude Code:  /plugin install a@$market"; fail=1; }
    fi
    if [ "$fail" = 0 ] && [ "$dry" = 0 ]; then
      run_claude plugin list; say "  Check (claude plugin list):"
      printf '%s\n' "$OUT" | grep -E "a@$market|^ *$market|(^| )a( |$)" | head -n 4 | sed 's/^/    /'
    fi
  fi
fi

# ---------- the status line ----------
# the one place that edits settings.json: perl with JSON::PP; every value reaches it through the environment, never inside its text
sl_perl() { perl -MJSON::PP -e '
my ($mode,$path,$out,$cmd,$marker,$force)=@ENV{qw(SL_MODE SL_SETTINGS SL_OUT SL_CMD SL_MARKER SL_FORCE)};
my @rules=("Read(~/.a-skill/failures/**)","Edit(~/.a-skill/failures/**)","Write(~/.a-skill/failures/**)","Read(~/.a-skill/extensions/**)","Edit(~/.a-skill/extensions/**)","Write(~/.a-skill/extensions/**)","Bash(bash ~/.a-skill/bin/extensions.sh:*)");
my $raw="";
if (-f $path) { local $/; open(my $f,"<:raw",$path) or exit 9; $raw=<$f>; close $f; }
$raw="{}" if $raw !~ /\S/;
my $js=JSON::PP->new->utf8->canonical->pretty->indent_length(2);
my $s=eval { $js->decode($raw) };
if (!$s || ref($s) ne "HASH") { print "invalid\n"; exit 3; }
my $ex=$s->{statusLine};
my $ours=(ref($ex) eq "HASH" && defined $ex->{command} && index($ex->{command},$marker)>=0) ? 1 : 0;
if ($mode eq "bakcheck") { print((ref($ex) eq "HASH" && defined $ex->{command} && !$ours) ? "other\n" : "same\n"); exit 0; }
sub take { my $p=$s->{permissions}; return unless ref($p) eq "HASH" && ref($p->{allow}) eq "ARRAY"; my %r=map{$_=>1}@rules; $p->{allow}=[grep{!$r{$_}}@{$p->{allow}}]; }
sub give { $s->{permissions}={} unless ref($s->{permissions}) eq "HASH"; my $p=$s->{permissions}; $p->{allow}=[] unless ref($p->{allow}) eq "ARRAY"; my %h=map{$_=>1}@{$p->{allow}}; for my $r (@rules) { push @{$p->{allow}},$r unless $h{$r}; } }
my $action;
if ($mode eq "remove") {
  take();
  if (!$ex) { print "nothing\n"; exit 5; }
  if (!$ours && !$force) { print "refused\n"; exit 4; }
  delete $s->{statusLine}; $action="removed";
} else {
  if ($ex && !$ours && !$force) { print "refused\n"; exit 4; }
  give(); $s->{statusLine}={type=>"command",command=>$cmd}; $action=$ours ? "updated" : "added";
}
open(my $o,">:raw",$out) or exit 9; print $o $js->encode($s); close $o;
print "$action\n"; exit 0;
'; }

if [ "$do_status" = 1 ]; then
  say ""
  if [ "$uninstall" = 1 ]; then say "== Status line remove"; else say "== Status line install"; fi
  shim=$root/hooks/statusline-shim.sh
  sdir=${settings%/*}; [ "$sdir" = "$settings" ] && sdir=.
  stabledir=$sdir/a-skill; stable=$stabledir/statusline.sh
  if [ "$uninstall" = 0 ] && [ ! -f "$shim" ]; then say "NOT done: $shim was not found. Run this from the plugin folder."; exit 1; fi
  if ! command -v perl >/dev/null 2>&1; then say "NOT done: perl was not found, and it edits settings.json. Add the statusLine entry by hand: {\"type\":\"command\",\"command\":\"bash \\\"$stable\\\"\"}"; exit 1; fi
  bashbin=$(command -v bash 2>/dev/null); [ -n "$bashbin" ] || bashbin=bash
  tmp="$settings.a-skill-tmp.$$"
  if [ "$dry" = 1 ]; then
    say "  would: $( [ "$uninstall" = 1 ] && echo remove || echo add ) the statusLine entry ($marker) in $settings, after a backup ($settings.bak-a-skill)"
  else
    mkdir -p "$sdir" || { say "NOT done: cannot create $sdir"; exit 1; }
    if [ "$uninstall" = 1 ]; then mode=remove; else mode=install; fi
    # the new file starts as a copy of the old one, so its mode (a 600 file with tokens in it) is kept; the user can always write it
    if [ -f "$settings" ]; then cp -p "$settings" "$tmp" 2>/dev/null && chmod u+w "$tmp" 2>/dev/null; fi
    res=$(SL_MODE=$mode SL_SETTINGS=$settings SL_OUT=$tmp SL_CMD="\"$bashbin\" \"$stable\"" SL_MARKER=$marker SL_FORCE=$force sl_perl); rc=$?
    case "$rc:$res" in
      0:added|0:updated|0:removed) action=$res;;
      3:*) rm -f "$tmp"; say "NOT done: $settings is not plain JSON; left untouched."; exit 1;;
      4:*) rm -f "$tmp"
           if [ "$uninstall" = 1 ]; then say "NOT removed: the statusLine in $settings is not ours. Use --force to remove it anyway."
           else say "NOT done: $settings already has a statusLine that is not ours. It was left as it is. Use --force to replace it."; fi
           exit 1;;
      5:*) rm -f "$tmp"; say "Nothing to remove: no statusLine in $settings."; action=none;;
      *) rm -f "$tmp"; say "NOT done: editing $settings failed (perl said: $rc $res)."; exit 1;;
    esac
    if [ "$action" != none ]; then
      # never overwrite a backup that holds another status line: it is kept as .bak-a-skill-2 first (-3, -4 ... when an earlier copy differs)
      bak=$settings.bak-a-skill
      if [ -f "$bak" ]; then
        b=$(SL_MODE=bakcheck SL_SETTINGS=$bak SL_OUT=/dev/null SL_CMD= SL_MARKER=$marker SL_FORCE=0 sl_perl 2>/dev/null)
        if [ "$b" = other ]; then
          n=2; while [ -e "$bak-$n" ] && ! cmp -s "$bak" "$bak-$n"; do n=$((n+1)); done
          [ -e "$bak-$n" ] || cp -p "$bak" "$bak-$n"
        fi
      fi
      [ -f "$settings" ] && { cp -p "$settings" "$bak" 2>/dev/null || { rm -f "$bak"; cp -p "$settings" "$bak"; }; }   # an earlier backup of a read-only file is read-only too
      # the script the entry points to is written first, so settings.json never points at a missing file
      if [ "$action" != removed ]; then
        mkdir -p "$stabledir" && cp "$shim" "$stable" && printf '%s' "$root" > "$stabledir/plugin-root" || { rm -f "$tmp"; say "NOT done: could not write the files in $stabledir"; exit 1; }
      fi
      [ -f "$settings" ] && [ ! -w "$settings" ] && chmod u-w "$tmp" 2>/dev/null   # a read-only file stays read-only
      mv -f "$tmp" "$settings" || { rm -f "$tmp"; say "NOT done: could not write $settings"; exit 1; }
      if [ "$action" = removed ]; then
        for f in statusline.sh statusline-render.sh portable.sh plugin-root statusline-chain statusline-chain.json statusline-chain-seen; do rm -f "$stabledir/$f"; done
        rmdir "$stabledir" 2>/dev/null
        rm -f "$HOME/.a-skill/bin/extensions.sh"; rmdir "$HOME/.a-skill/bin" 2>/dev/null   # the add-ons command's fixed copy (feature 30); the add-ons stay
      fi
      say "statusLine $action in $settings (backup: $bak)."
      [ "$action" = removed ] || say "Nothing more to do: the plugin keeps the pointer current at every session start."
    fi
  fi
fi

# ---------- the known failure patterns ----------
# the skills read and write the list at its real path in the main checkout: ~/.a-skill/patterns-path holds that path, one line
if [ "$do_claude" = 1 ]; then
  say ""; say "== Known failure patterns"
  pp=$home_/.a-skill/patterns-path
  if [ "$uninstall" = 1 ]; then
    [ -f "$pp" ] && say "  Left in place: $pp (one line naming the pattern list; delete it by hand if you like)."
  else
    main=$(git -C "$root" worktree list --porcelain 2>/dev/null | sed -n 's/^worktree //p' | head -n 1)
    if [ -z "$main" ] || [ ! -f "$main/patterns.md" ]; then
      say "  No pointer written: $root is not a git checkout with patterns.md (for example the plugin's cached copy). Run install.sh from the repository."
    elif act "pattern list pointer -> $pp ($main/patterns.md)"; then
      mkdir -p "${pp%/*}" && printf '%s\n' "$main/patterns.md" > "$pp" || { say "NOT done: could not write $pp"; fail=1; }
    fi
  fi
fi

say ""
if [ "$fail" -ne 0 ]; then say "NOT done: a step above failed."; exit 1; fi
if [ "$dry" = 1 ]; then say "Dry run finished. Nothing was changed."; else say "Done. Start a new chat (Claude Code: also reload the VS Code window) for the commands to appear."; fi
exit 0
