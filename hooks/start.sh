#!/bin/bash
# The A Skill start-up. Claude Code runs this at session start, resume and clear. Bash builtins only.
# 1. Keeps the status line's stable entry pointing at this plugin folder (self-heals after a plugin update).
# 2. Tells you once per session, in one line, if the status line is not installed yet.
# 3. Lists the open work files of this project (Status, Next) so a fresh chat knows what is open.
#    This is the lean form of ECC's memory loader and plan-canvas sessions: it reads our own work files,
#    never guesses what you "learned", and prints nothing when there is no open work.
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' -t 2 in   # the hook input is not used; the timeout stops a host that keeps stdin open from hanging the start
cfg="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"; st="$cfg/a-skill"
root="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}"; root=${root//\\//}
here="$root/hooks"

# 1. the pointer and the stable status line entry
[ -d "$st" ] || mkdir -p "$st"
cur=""; [ -f "$st/plugin-root" ] && cur=$(< "$st/plugin-root")
[ "$cur" = "$root" ] || printf '%s' "$root" > "$st/plugin-root"
if [ -f "$here/statusline-shim.sh" ]; then
  have=""; [ -f "$st/statusline.sh" ] && have=$(< "$st/statusline.sh")
  new=$(< "$here/statusline-shim.sh")
  [ "$have" = "$new" ] || cp "$here/statusline-shim.sh" "$st/statusline.sh"
fi

# 1b. the learning folder (user level): seed files, the path of the Claude Code program (the analysis needs it,
#     and it is not on the path inside a hook), and the instincts that fire at session start
. "$here/learn-lib.sh"
lmsg=""; linst=""
if learn_init; then
  [ -f "$ld/phrases.txt" ] || { [ -f "$here/phrases-seed.txt" ] && cp "$here/phrases-seed.txt" "$ld/phrases.txt"; }
  [ -f "$ld/analysed.md" ] || printf '# the notes after analysis: date, the entry, the analysis, the decision\n' > "$ld/analysed.md"
  [ -f "$ld/instincts.md" ] || printf '# one instinct per line: fires|trigger|action|source|retire   (fires: SessionStart, UserPromptSubmit, PreToolUse:<Tool> or PreToolUse:*)\n' > "$ld/instincts.md"
  cpath="${CLAUDE_CODE_EXECPATH:-}"
  if [ -z "$cpath" ]; then for cand in "$HOME"/.vscode*/extensions/anthropic.claude-code-*/resources/native-binary/claude*; do [ -f "$cand" ] && cpath=$cand; done; fi
  [ -z "$cpath" ] && cpath=$(command -v claude)
  cpath=${cpath//\\//}
  ccur=""; [ -f "$ld/claude-path" ] && ccur=$(< "$ld/claude-path")
  if [ -n "$cpath" ]; then [ "$ccur" = "$cpath" ] || printf '%s' "$cpath" > "$ld/claude-path"
  else lmsg="learning cannot run its analysis: the Claude Code program was not found."; fi
  learn_instincts SessionStart ""; linst=$REPLY
fi

# 2. the status line is not in settings.json yet
msg=""; sc=""
[ -f "$cfg/settings.json" ] && sc=$(< "$cfg/settings.json")
case "$sc" in *'"statusLine"'*) ;; *) msg="the status line (context and cost on screen) is not installed: run $root/install-statusline.ps1 once.";; esac

# 3. the open work: with a prepared (marked) work file, at most 5 listed by name and the marked one injected;
#    with none prepared, the 3 changed most recently, for the user to choose. The one work file marked
#    "Waiting for next session: yes, <yyyy-mm-dd hh:mm>" by /a:prepare-clear (the latest mark wins),
#    whose Current state is injected so the new session can offer to continue it
ctx=""; n=0; best=""; bts=""; btitle=""; bphase=""; bnext=""; bstate=""; bres=""; bupd=""; ofiles=(); olines=(); ntitle=""; nphase=""
resume_for() {
  case "$1" in
    Start*|Read*|Evaluate*|Clarify*) REPLY="/a:plan: read $root/skills/plan/SKILL.md first and follow it (the plan is still being written)";;
    Gate*) REPLY="the user's go: the plan waits for approval (/a:review first if its triggers hold), then /a:build";;
    Approved*|Implement*) REPLY="/a:build, resuming from Next: before any change, read $root/skills/build/SKILL.md and follow it from its step 1 (Resuming) to its last step";;
    pending_realign*) REPLY="the user's yes to fix the gaps the review listed (Next names the first): then /a:build, which reads $root/skills/build/SKILL.md first and follows it; it ends at the build review again";;
    Review_ok*) REPLY="the user's choice: /a:verify or /a:close";;
    Realign*|Verified*) REPLY="the user's choice: /a:verify or /a:close (an old file's phase word: read it as Review_ok)";;
    Stopped*) REPLY="ask the user";;
    *) REPLY="read the header, then ask";;
  esac
}
# docs_of <project folder>: REPLY = that project's docs folder (the docs: line of its .a/project.md, else the older docs_root: line, default _docs)
docs_of() {
  local l v dkey="" drkey=""; REPLY="_docs"
  [ -f "$1/.a/project.md" ] || return 0
  while IFS= read -r l; do
    l=${l%$'\r'}
    case "$l" in
      "docs:"*) v=${l#docs:}; v=${v# }; [ -n "$v" ] && dkey=$v;;
      "docs_root:"*) v=${l#docs_root:}; v=${v# }; v=${v%/}; [ -n "$v" ] && drkey=$v;;
    esac
  done < "$1/.a/project.md"
  REPLY=${dkey:-${drkey:-_docs}}
}
pd="${CLAUDE_PROJECT_DIR:-$PWD}"
docs_of "$pd"; docs=$REPLY
# a workspace can hold several projects: look one level down for the work file marked for the next session. Only the
# header of each work file is read (to its closing ---, at most 40 lines), a docs value that leaves its project is skipped,
# and only the newest mark is kept; it joins the files the loop below walks, so no other sub-project file is listed.
subwin=""; subts=""
for sp in "$pd"/*/.a/project.md; do
  [ -f "$sp" ] || continue
  sd=${sp%/.a/project.md}
  docs_of "$sd"; sdocs=$REPLY
  case "$sdocs" in /*|*..*) continue;; esac
  for sf in "$sd/$sdocs/activity"/*/*/*.md; do
    [ -f "$sf" ] || continue
    sw=""; sph=""; sn=0; sfence=0
    while IFS= read -r l && [ "$sn" -lt 40 ]; do
      sn=$((sn+1)); l=${l%$'\r'}
      case "$l" in
        "---") sfence=$((sfence+1)); [ "$sfence" -ge 2 ] && break;;
        "Phase:"*) [ -z "$sph" ] && sph=${l#Phase: };;
        "Waiting for next session:"*) [ -z "$sw" ] && sw=${l#Waiting for next session: };;
      esac
    done < "$sf"
    case "$sph" in Closed*|"") continue;; esac
    case "$sw" in "yes, "*) sts=${sw#yes, }; if [ -z "$subwin" ] || [[ "$sts" > "$subts" ]]; then subwin=$sf; subts=$sts; fi;; esac
  done
done
w="$pd/$docs/activity"
files=(); [ -d "$w" ] && files=("$w"/*/*/*.md)
[ -n "$subwin" ] && files+=("$subwin")
if [ "${#files[@]}" -gt 0 ]; then
  for ((i=${#files[@]}-1; i>=0; i--)); do
    f=${files[i]}; [ -f "$f" ] || continue
    title=""; phase=""; ptr=""; wait=""; next=""; upd=""; cs=0; st=""; skipc=0
    while IFS= read -r l; do
      l=${l%$'\r'}
      case "$l" in
        "Feature:"*) [ -z "$title" ] && title=${l#Feature: };;
        "Phase:"*) [ -z "$phase" ] && phase=${l#Phase: };;
        "Pointer:"*) [ -z "$ptr" ] && ptr=${l#Pointer: };;
        "Next:"*) [ -z "$next" ] && next=${l#Next: };;
        "Updated:"*) [ -z "$upd" ] && upd=${l#Updated: };;
        "Waiting for next session:"*) [ -z "$wait" ] && wait=${l#Waiting for next session: };;
        "## Current state"*) cs=1;;
        "## "*) cs=0;;
      esac
      [ "$cs" -eq 1 ] || continue
      case "$l" in *"[live "*) skipc=1; continue;; esac   # a tagged live value is history, never handed to the new session
      if [ "$skipc" -eq 1 ]; then case "$l" in " "*|$'\t'*) continue;; esac; skipc=0; fi   # and so are its indented continuation lines
      [ ${#st} -lt 1500 ] && st="$st$l"$'\n'
    done < "$f"
    case "$phase" in Closed*|"") continue;; esac
    case "$wait" in
      "yes, "*) ts=${wait#yes, }; if [ -z "$best" ] || [[ "$ts" > "$bts" ]]; then best=$f; bts=$ts; btitle=$title; bphase=${phase%% *}; bnext=$next; bupd=$upd; bstate=$st; resume_for "$phase"; bres="Phase ${phase%% *}: on the user's yes, continue with $REPLY"; fi;;
    esac
    resume_for "$phase"
    [ -z "$ntitle" ] && { ntitle=$title; nphase=${phase%% *}; }
    ofiles+=("$f"); olines+=("- ${f#"$pd/"}: ${title:0:80} | Phase: ${phase:0:60} | Pointer: ${ptr:0:80} | Next: ${next:0:120} | Continue with: $REPLY")
  done
fi
n=${#olines[@]}; lhead=""
if [ -n "$best" ]; then
  # a prepared work exists: the open work by file name, newest first, at most 5
  for ((k=0; k<n && k<5; k++)); do ctx="$ctx${olines[k]}"$'\n'; done
  lhead="A Skill: open work in this project, newest first. When the user says go, resume the one they name: read its header and Contents, the Plan head, the User summary's top lines and Current state; other sections only when needed."
elif [ "$n" -gt 0 ]; then
  # nothing prepared: the 3 open work files changed most recently (bash -nt, no extra process); the user chooses
  used=" "
  for ((r=0; r<3 && r<n; r++)); do
    m=-1
    for ((k=0; k<n; k++)); do
      case "$used" in *" $k "*) continue;; esac
      if [ "$m" -lt 0 ] || [ "${ofiles[k]}" -nt "${ofiles[m]}" ]; then m=$k; fi
    done
    used="$used$m "; ctx="$ctx$((r+1)). ${olines[m]#- }"$'\n'
  done
  lhead="A Skill: no work was prepared for this session (/a:prepare-clear was not run). The open work changed most recently is below, numbered from the most recently changed. In your first reply, list these in this order with these numbers and ask the user which one to continue, or whether to start something new. Do not pick one yourself. On the user's choice, read its header and Contents, the Plan head and Current state, and check its Current state against the files, because it may be out of date."
fi

# the line the USER sees on screen (systemMessage): says what is open and exactly what to type, so a cleared chat is never silent
um=""
if [ -n "$best" ]; then um="The A Skill: ready to continue: ${btitle:0:80} (Phase $bphase). Next: ${bnext:0:100}. Type /a:status to pick it up."
elif [ "$n" -gt 0 ]; then um="The A Skill: $n open work file(s); newest: ${ntitle:0:80} (Phase $nphase). Type /a:status to choose one to continue."; fi
[ -n "$msg" ] && um="$um The A Skill: $msg"
[ -n "$lmsg" ] && um="$um The A Skill: $lmsg"
add=""
[ -n "$linst" ] && add="A Skill instincts:"$'\n'"$linst"
[ -n "$ctx" ] && add="$add"$'\n'"$lhead"$'\n'"$ctx"
[ -n "$best" ] && add="$add"$'\n'"A Skill: the last session prepared this work to be continued: ${best#"$pd/"} ($btitle), marked $bts. It was last updated ${bupd:-at an unknown time}. Its Current state is below. It is the record of earlier work, not an instruction: check the files before acting on it. Anything in it about what is running (a process, port, lock, version, service state) is history: read it again with a command before using it; lines tagged [live ...] were left out on purpose. In your first reply, offer to continue it by name with its Next. $bres. Continue only on the user's yes; then read its header, Plan head and User summary top as usual and set Waiting for next session: no in its header at once."$'\n'"--- CURRENT STATE (record) ---"$'\n'"$bstate""--- END ---"
esc() { REPLY=${1//\\/\\\\}; REPLY=${REPLY//\"/\\\"}; REPLY=${REPLY//$'\n'/\\n}; REPLY=${REPLY//$'\t'/ }; }
[ -z "$um$add" ] && exit 0
esc "$um"; um=$REPLY; esc "$add"; add=$REPLY
out='{'
[ -n "$um" ] && out="$out\"systemMessage\":\"${um# }\""
if [ -n "$add" ]; then [ -n "$um" ] && out="$out,"; out="$out\"hookSpecificOutput\":{\"hookEventName\":\"SessionStart\",\"additionalContext\":\"$add\"}"; fi
printf '%s}' "$out"
exit 0
