#!/bin/bash
# The A Skill start-up. Claude Code runs this at session start, resume and clear. Bash builtins only.
# 1. Keeps the status line's stable entry and its copies current (self-heals after a plugin update).
# 1c. Deletes A-OUT reports older than 30 days (in the background, at most once a day).
# 1d. Starts the update check in the background, and tells you once when a newer version is available.
# 1b. The learning folder and its session-start instincts (only when learning is on).
# The open work is not searched here: /a:resume (hooks/resume.sh) does that when the user asks for it.
[ -n "$A_SKILL_LEARNING" ] && exit 0
_tm_e0=${EPOCHREALTIME//[!0-9]/}   # the timing of this start begins here (startup-timing.log) # portable-ok: empty on bash 3.2, tm_start then reads the clock itself
# the hook's input is not read: nothing here uses it, and a read could wait up to its timeout while the host keeps stdin open
cfg="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"; st="$cfg/a-skill"
root="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}"; root=${root//\\//}
here="$root/hooks"
. "$here/portable.sh"
if [ -f "$here/timing-lib.sh" ]; then . "$here/timing-lib.sh"; else tm_start() { :; }; tm_mark() { :; }; fi
tm_start "$st" "$(( ${_tm_e0:-0} / 1000 ))"
tm_mark "0 setup"

# 1. the pointer and the stable status line entry
[ -d "$st" ] || mkdir -p "$st"
cur=""; [ -f "$st/plugin-root" ] && cur=$(< "$st/plugin-root")
[ "$cur" = "$root" ] || printf '%s' "$root" > "$st/plugin-root"
if [ -f "$here/statusline-shim.sh" ]; then
  have=""; [ -f "$st/statusline.sh" ] && have=$(< "$st/statusline.sh")
  new=$(< "$here/statusline-shim.sh")
  [ "$have" = "$new" ] || cp "$here/statusline-shim.sh" "$st/statusline.sh"
fi
# the status line runs from these copies beside it, so it needs no plugin path: each is refreshed when it differs
for pair in statusline.sh:statusline-render.sh portable.sh:portable.sh; do
  s=${pair%%:*}; dst=${pair#*:}
  if [ -f "$here/$s" ]; then
    have=""; [ -f "$st/$dst" ] && have=$(< "$st/$dst"); new=$(< "$here/$s")
    [ "$have" = "$new" ] || cp "$here/$s" "$st/$dst"
  fi
done
# the add-ons command (feature 30) runs from a fixed copy in the home folder, so the installers' one allow rule
# (Bash(bash ~/.a-skill/bin/extensions.sh:*)) names it whatever the plugin path or CLAUDE_CONFIG_DIR; refreshed when it differs
xmsg=""
if [ -f "$here/extensions.sh" ]; then
  xb=${A_SKILL_BIN:-}   # tests set it to a temporary folder, so the real trusted copy is never written by a test
  [ -n "$xb" ] || xb=$HOME/.a-skill/bin   # HOME: the folder ~ expands to when bash runs `bash ~/.a-skill/bin/extensions.sh`
  have=""; [ -f "$xb/extensions.sh" ] && have=$(< "$xb/extensions.sh"); new=$(< "$here/extensions.sh")
  if [ "$have" != "$new" ]; then
    { [ -d "$xb" ] || mkdir -p "$xb"; } 2>/dev/null && cp "$here/extensions.sh" "$xb/extensions.sh" 2>/dev/null \
      || xmsg="could not refresh $xb/extensions.sh, so /a:extractor cannot install add-ons until it is."
  fi
fi

tm_mark "1 pointer and status line copy"

# 1c. the A-OUT report folder (feature 16): files older than 30 days under ~/.a-skill/runs are deleted, in the background and
#     only there (the path must end in /.a-skill/runs), at most once a day. An error is kept in <runs>/.state/cleanup.err and told, in one line,
#     at the next start, so a failed cleanup is never silent.
cmsg=""
runs=${AOUT_RUNS:-}
if [ -z "$runs" ]; then if [ -n "$USERPROFILE" ]; then runs=${USERPROFILE//\\//}/.a-skill/runs; else runs=$HOME/.a-skill/runs; fi; fi
if [[ $runs == */.a-skill/runs && -d $runs ]]; then
  cerr="$runs/.state/cleanup.err"
  if [ -s "$cerr" ]; then ce=$(< "$cerr"); ce=${ce%%$'\n'*}; cmsg="the cleanup of old A-OUT reports failed last time ($ce)."; rm -f "$cerr"; fi
  # the deleting runs at most once a day (the other starts cost only these builtin tests)
  a_now %Y%m%d; today=$REPLY; last=""; [ -f "$runs/.state/last-cleanup" ] && last=$(< "$runs/.state/last-cleanup")
  if [ "$last" != "$today" ]; then
    [ -d "$runs/.state" ] || mkdir -p "$runs/.state" 2>/dev/null
    printf '%s' "$today" > "$runs/.state/last-cleanup" 2>/dev/null
    ( find "$runs" -type f -mtime +30 -delete 2>"$cerr.tmp"; if [ -s "$cerr.tmp" ]; then mv -f "$cerr.tmp" "$cerr"; else rm -f "$cerr.tmp"; fi ) </dev/null >/dev/null 2>&1 &
  fi
fi

tm_mark "1c old A-OUT reports cleanup" "${cmsg:+problem reported}"

# 1d. update check (feature 22): hooks/update-check.sh asks GitHub in the background at every session start (one lookup, never waited
#     for), and writes <state>/update-available when the copy that runs is behind. What is installed is worked out in hooks/update-lib.sh.
#     The cached notice is checked against the running code at every start, so a notice that is already true of what runs is removed.
#     Nothing is printed for a check that fails (its reason goes to update-check.log).
umsg=""; uadd=""
if [ -f "$cfg/plugins/installed_plugins.json" ] && [ -f "$here/update-check.sh" ] && [ -f "$here/update-lib.sh" ]; then
  . "$here/update-lib.sh"
  [ -e "$st/last-update-check" ] && rm -f "$st/last-update-check" 2>/dev/null   # day markers of the earlier designs: the check now runs at every start
  [ -e "$st/update-check-ok" ] && rm -f "$st/update-check-ok" 2>/dev/null
  . "$here/update-pref.sh"; up_pref "$st"
  # auto (the default): update-check.sh updates by itself in the background, silently; never: no lookup; ask: it only records that one exists
  [ "$UP_PREF" = never ] && A_SKILL_UPDATE_CHECK_NOW=skip
  case "${A_SKILL_UPDATE_CHECK_NOW:-}" in
    1) bash "$here/update-check.sh" "$cfg" "$st" >/dev/null 2>&1;;      # a test: the check runs inside this start
    skip) ;;                                                          # a test: no check at all
    *) bash "$here/update-check.sh" "$cfg" "$st" </dev/null >/dev/null 2>&1 &;;
  esac
  if [ -s "$st/update-available" ]; then
    IFS='|' read -r u_fmt u_old u_new u_mkt u_iv u_nv < "$st/update-available"
    UP_ERR=""
    if up_notice_ok "$cfg" "$root" "$u_fmt" "$u_old" "$u_new" "$u_mkt"; then
      u_iv=${UP_VER:-$u_iv}
      u_vre='^[0-9A-Za-z._+-]{1,30}$'; u_what="a new version"
      [[ $u_nv =~ $u_vre && $u_iv =~ $u_vre && $u_nv != "$u_iv" ]] && u_what="version $u_nv (you have $u_iv)"
      u_pf="$st/update-preference"; u_pf=${u_pf//\\//}
      u_to="Never update in the middle of work: this happens only now, before the user's first request, and the update loads after /reload-plugins or a new chat."
      case "$UP_PREF" in
        never|snooze|auto) ;;   # silent: the user's choice, or the default background update (done by update-check.sh, no model, no line)
        *)
          umsg="$u_what is available. The agent will ask whether to update before starting your request."
          uadd="A Skill: a newer update of The A Skill is available on GitHub ($u_what, marketplace $u_mkt). Before you do anything the user's first message asks for, put that request on hold and ask them, with the question tool if you have it: Yes (update now) / No (not now, ask again next session) / Don't ask me again / Snooze for 4 weeks. If they pick Don't ask me again, ask a second question: Auto-update always / Never update / Keep asking me every time. Then act: Yes: read $root/skills/skill-update/SKILL.md and do its steps 1 and 4 (the yes is the consent), update only the plugin, never touch any user project file. No: nothing, and do not ask again in this session. Auto-update always: write the single word auto to $u_pf, then update as for Yes. Never update: write never to $u_pf. Keep asking: write ask to $u_pf. Snooze: write snooze-until followed by the date 28 days from today (yyyy-mm-dd) to $u_pf. After any choice, say once: You can change this later in $u_pf (one line: ask, auto, never, or snooze-until yyyy-mm-dd). Then carry on with the user's request that was on hold. $u_to"
          ;;
      esac
    elif [ "$UP_ERR" != error ]; then
      rm -f "$st/update-available" 2>/dev/null   # not newer than what runs, an old format, or not ours: gone; a git that failed keeps it unshown
    fi
  fi
fi

ua=no; [ -s "$st/update-available" ] && ua=yes
tm_mark "1d update check (sync part; the lookup runs in background)" "notice file=$ua"

# 1b. the learning folder (user level): seed files, the path of the Claude Code program (the analysis needs it,
#     and it is not on the path inside a hook), and the instincts that fire at session start
. "$here/learn-lib.sh"
lmsg=""; linst=""
if learn_init; then
  [ -f "$ld/phrases.txt" ] || { [ -f "$here/phrases-seed.txt" ] && cp "$here/phrases-seed.txt" "$ld/phrases.txt"; }
  [ -f "$ld/analysed.md" ] || printf '# the notes after analysis: date, the entry, the analysis, the decision\n' > "$ld/analysed.md"
  [ -f "$ld/instincts.md" ] || printf '# one instinct per line: fires|trigger|action|source|retire   (fires: SessionStart, UserPromptSubmit, PreToolUse:<Tool> or PreToolUse:*)\n' > "$ld/instincts.md"
  tm_mark "1b learning folder: seed files and folders"
  cpath="${CLAUDE_CODE_EXECPATH:-}"
  if [ -z "$cpath" ]; then for cand in "$HOME"/.vscode*/extensions/anthropic.claude-code-*/resources/native-binary/claude*; do [ -f "$cand" ] && cpath=$cand; done; fi
  [ -z "$cpath" ] && cpath=$(command -v claude)
  cpath=${cpath//\\//}
  tm_mark "1b find the Claude Code program (globs the VS Code extension folders)" "path=${cpath:-none}"
  ccur=""; [ -f "$ld/claude-path" ] && ccur=$(< "$ld/claude-path")
  if [ -n "$cpath" ]; then [ "$ccur" = "$cpath" ] || printf '%s' "$cpath" > "$ld/claude-path"
  else lmsg="learning cannot run its analysis: the Claude Code program was not found."; fi
  tm_mark "1b claude path saved"
  learn_instincts SessionStart ""; linst=$REPLY
  tm_mark "1b SessionStart instincts"
fi

# the line the USER sees on screen (systemMessage) and the text the model gets (additionalContext)
um=""; add=""
[ -n "$linst" ] && add="A Skill instincts:"$'\n'"$linst"
[ -n "$lmsg" ] && um="$um The A Skill: $lmsg"
[ -n "$cmsg" ] && um="$um The A Skill: $cmsg"
[ -n "$xmsg" ] && um="$um The A Skill: $xmsg"
[ -n "$umsg" ] && um="$um The A Skill: $umsg"
[ -n "$uadd" ] && add="$add"$'\n'"$uadd"
esc() { REPLY=${1//\\/\\\\}; REPLY=${REPLY//\"/\\\"}; REPLY=${REPLY//$'\n'/\\n}; REPLY=${REPLY//$'\t'/ }; }
tm_mark "6 messages joined"
[ -z "$um$add" ] && { tm_mark "end: nothing to say"; exit 0; }
esc "$um"; um=$REPLY; esc "$add"; add=$REPLY
out='{'
[ -n "$um" ] && out="$out\"systemMessage\":\"${um# }\""
if [ -n "$add" ]; then [ -n "$um" ] && out="$out,"; out="$out\"hookSpecificOutput\":{\"hookEventName\":\"SessionStart\",\"additionalContext\":\"$add\"}"; fi
printf '%s}' "$out"
tm_mark "end: output written" "bytes=${#out}"
exit 0
