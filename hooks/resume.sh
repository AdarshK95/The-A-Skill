#!/bin/bash
# UserPromptSubmit: the /a:resume command. Typing /a:resume in the chat fires this hook, which finds the work to continue and prints it
# to the user, then BLOCKS the prompt, so no model turn happens and nothing is written. The user reads the text and, if it is right,
# pastes the "Continue <path>" line of the work they want into the chat; if not, nothing reached the model, and /a:resume again looks again.
# The list: one row per project, the open work file (not Closed, not Stopped) edited last in that project, the rows ordered by file edit
# time, newest first (a "prepared" mark is only a tag in the row). The search is hooks/work-lib.sh (list_work), shared with hooks/start.sh.
# "/a:resume fresh" also starts a rescan of the drive for new projects (it runs in the background; type /a:resume again after a minute).
# Also answered here: the word "resume" alone (any case) = /a:resume; "/a:resume-open-feature-list [name part]" lists every open work of the
# matching project (default: the chat folder's project); "/a:resume <phase> <feature words>" lets the prompt through with one added line
# for the model (run that phase's skill on the one matching work file; several or no match, an unknown phase or an unsafe path block).
# Any other prompt passes with no output. Bash builtins only; tests/resume-fixtures.sh checks it.
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' -t 2 in
[[ $in == *\"prompt\"* ]] || exit 0
p=${in#*\"prompt\"}; p=${p#*:}; p=${p#*\"}      # the prompt string, from its first character
# the message: cut at the first quote and at the first line break (the prompt is raw JSON text), spaces around it dropped
m0=${p%%\"*}; m0=${m0%\\}; m=${m0%%\\n*}; multi=0
if [ "$m" != "$m0" ]; then rest=${m0#"$m"}; rest=${rest//\\n/}; rest=${rest//\\r/}; rest=${rest// /}; [ -n "$rest" ] && multi=1; fi   # more text after a line break = a longer message
m=${m%\\r}; m=${m#"${m%%[! ]*}"}; m=${m%"${m##*[! ]}"}
case "$m" in /*|[Rr]*) ;; *) exit 0;; esac     # only a message that can be the command goes on (any other prompt costs nothing more)
root="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}"; root=${root//\\//}
here="$root/hooks"
# a half-copied plugin folder is said, never silent: portable.sh (lc, a_now) and work-lib.sh (the search) must both be there
missing=""; nm=0
for f in portable.sh work-lib.sh; do [ -f "$here/$f" ] || { missing=${missing:+$missing and }$f; nm=$((nm+1)); }; done
if [ "$nm" -gt 0 ]; then
  R=[Rr][Ee][Ss][Uu][Mm][Ee]   # only the command itself is told, as the case below matches it (any other prompt passes, as before)
  case "$m" in
    $R) [ "$multi" -eq 0 ] || exit 0;;
    /[Aa]:$R|/[Aa]:$R-[Oo][Pp][Ee][Nn]-[Ff][Ee][Aa][Tt][Uu][Rr][Ee]-[Ll][Ii][Ss][Tt]|/[Aa]:$R-[Oo][Pp][Ee][Nn]-[Ff][Ee][Aa][Tt][Uu][Rr][Ee]-[Ll][Ii][Ss][Tt]\ *|/[Aa]:$R\ *) ;;
    *) exit 0;;
  esac
  vb=is; [ "$nm" -gt 1 ] && vb=are
  printf '{"decision":"block","reason":"A Skill /a:resume: %s %s missing from %s, so no work can be found. Run /reload-plugins, or reinstall the plugin."}' "$missing" "$vb" "$here"; exit 0
fi
. "$here/portable.sh"
lc "$m"; lm=$REPLY
want_fresh=0; mode=list; name=""; ph=""; fw=()
case "$lm" in
  resume) [ "$multi" -eq 0 ] || exit 0;;                         # the word alone, any case; "resume the build" is for the model
  /a:resume) ;;
  /a:resume-open-feature-list|"/a:resume-open-feature-list "*)
    mode=flist; name=${m:27}; name=${name#"${name%%[! ]*}"}; name=${name:0:60};;
  "/a:resume "*)
    w=${m:10}; w=${w#"${w%%[! ]*}"}
    lc "$w"; case "$REPLY" in
      fresh|"fresh "*) want_fresh=1;;
      *) mode=phase; set -f; fw=($w); set +f; lc "${fw[0]}"; ph=$REPLY; ph=${ph#/a:}; fw=("${fw[@]:1}")
         case "$ph" in plan|review|build|build-review|verify|close|rootcause) ;; *) ph="!$ph";; esac;;
    esac;;
  *) exit 0;;
esac
cfg="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"; st="$cfg/a-skill"
. "$here/learn-lib.sh"
# block <text>: the text is shown to the user and the prompt goes no further
block() { learn_esc "$1"; printf '{"decision":"block","reason":"%s"}' "$REPLY"; exit 0; }
. "$here/work-lib.sh"
mkdir -p "$st"
[ "$want_fresh" -eq 1 ] && rm -f "$st/projects" "$st/projects.scanning"      # no list: find_work starts a rescan (in the background)
rmode=1
find_work        # fills projs (the saved project list), starts a rescan when it is old; list_work then reads those projects
age="no list yet"
if [ -f "$st/projects" ]; then IFS= read -r l1 < "$st/projects"; ce=${l1#\# }; [[ $ce =~ ^[0-9]+$ ]] && { a_now %s; age="list $(( (REPLY - ce) / 60 )) minutes old"; }; fi
np=${#projs[@]}; inl=0; lc "$pd"; pdl=$REPLY; for e in "${projs[@]}"; do e=${e%%|*}; lc "$e"; [ "$REPLY" = "$pdl" ] && inl=1; done; [ "$inl" -eq 0 ] && np=$((np+1))     # the chat folder counts once
lw_all=""; lw_filter=""; lw_only=""
# rows_text: REPLY = the numbered rows of the lw_* arrays, one line each (every cell is already cut at its source)
# Each work is a small block: head line (number · project · title), then Phase and date, then Next, then its own paste line
# ("Continue <path>", at column 0 so it copies clean), and a blank line between blocks.
rows_text() {
  local i j k=0 later cc_done=" " pf
  REPLY=""
  for ((i=0; i<lw_n; i++)); do
    [ "${lw_kind[i]}" = c ] && continue
    k=$((k+1)); REPLY="$REPLY$k · ${lw_proj[i]:0:60} · ${lw_title[i]}"$'\n'"    ${lw_state[i]} · ${lw_upd[i]}"$'\n'"    Next: ${lw_next[i]}"$'\n'"Continue ${lw_path[i]}"$'\n\n'
    later=0; for ((j=i+1; j<lw_n; j++)); do [ "${lw_kind[j]}" != c ] && [ "${lw_pfull[j]}" = "${lw_pfull[i]}" ] && later=1; done
    [ "$later" -eq 1 ] && continue
    cc_rows "${lw_pfull[i]}"
  done
  for ((i=0; i<lw_n; i++)); do            # projects with considered-closed work and no open work
    [ "${lw_kind[i]}" = c ] || continue; pf=${lw_pfull[i]}
    case "$cc_done" in *" $pf "*) continue;; esac
    REPLY="$REPLY${lw_proj[i]:0:60} · no open work"$'\n'; cc_rows "$pf"
  done
}
# cc_rows <project folder>: appends that project's considered-closed rows under their own subheading (once per project), numbered on
cc_rows() {
  local j h=0
  for ((j=0; j<lw_n; j++)); do
    [ "${lw_kind[j]}" = c ] && [ "${lw_pfull[j]}" = "$1" ] || continue
    [ "$h" -eq 0 ] && { REPLY="$REPLY    Considered closed (last $cc_hours hours):"$'\n'; h=1; }
    k=$((k+1)); REPLY="$REPLY$k · ${lw_proj[j]:0:60} · ${lw_title[j]}"$'\n'"    ${lw_state[j]}"$'\n'"    Next: ${lw_next[j]}"$'\n'"Continue ${lw_path[j]}"$'\n\n'
  done
  cc_done="$cc_done$1 "
}
case "$mode" in
phase)
  case "$ph" in "!"*) block "A Skill /a:resume: \"${ph:1:30}\" is not a phase. Type /a:resume <phase> <words of the feature>, the phase one of: plan, review, build, build-review, verify, close, rootcause.";; esac
  [ "${#fw[@]}" -gt 0 ] || block "A Skill /a:resume: say which work: /a:resume $ph <words of its project or title>. /a:resume lists the open work."
  [ "${#fw[@]}" -le 8 ] || block "A Skill /a:resume: use fewer words (at most 8) after the phase, so that one work matches."
  lw_all=1; list_work
  fwc=(); for w in "${fw[@]}"; do fwc+=("${w:0:40}"); done
  lw_match "${fwc[@]}"
  if [ "$lm_n" -eq 0 ]; then block "A Skill /a:resume: No open work matches \"${fwc[*]}\" (every word must be in the project name or the work's number and title, any case; $np projects, $age). /a:resume lists the open work."; fi
  if [ "$lm_n" -gt 1 ]; then
    t="A Skill /a:resume: $lm_n open works match \"${fwc[*]}\"; nothing was started. Type it again with more words so that only one matches:"$'\n'
    for i in "${lm_i[@]}"; do t="$t${lw_proj[i]:0:60} · ${lw_title[i]} · ${lw_state[i]}"$'\n'; done
    block "$t"
  fi
  i=${lm_i[0]}; path=${lw_path[i]}
  safe='^[A-Za-z0-9 ._/:~+()-]+$'; sp=${path//[! ]/}
  if ! [[ $path =~ $safe ]] || [ "${#path}" -gt 200 ] || [ "${#sp}" -gt 6 ]; then
    block "A Skill /a:resume: the path of that work is not safe to hand to the model (only letters, digits, spaces and . _ - / : ~ + ( ) , at most 200 characters and 6 spaces), so nothing was started. Type /a:$ph followed by the path yourself."
  fi
  ctx="A Skill /a:resume phase: run skill a:$ph for the existing work file at \\\"$path\\\": read its header, continue that work, start no new one"
  printf '{"systemMessage":"A Skill /a:resume: starting a:%s on %s. If nothing starts, type /a:%s %s","hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"%s"}}' "$ph" "$path" "$ph" "$path" "$ctx"
  exit 0;;
flist)
  lw_all=1; if [ -n "$name" ]; then lw_filter=$name; else lw_only=$pd; fi
  list_work
  if [ "$lw_n" -eq 0 ]; then
    known=""; for e in "${projs[@]}"; do e=${e%%|*}; known="$known${known:+, }${e##*/}"; done
    if [ -n "$name" ]; then block "A Skill /a:resume-open-feature-list: No project matching \"$name\" has open work. Projects I know ($age): ${known:0:600}."
    else block "A Skill /a:resume-open-feature-list: No open work in this chat's project. Type /a:resume-open-feature-list <part of a project name>. Projects I know ($age): ${known:0:600}."; fi
  fi
  rows_text; t="A Skill /a:resume-open-feature-list: $lw_no open works$([ "$lw_nc" -gt 0 ] && printf " and %s considered closed" "$lw_nc")${name:+ in projects matching \"$name\"}, the file edited last first"$'\n'"To continue one, paste its Continue line into the chat. Not the one you want? Do nothing (the model has not seen this)."$'\n\n'"$REPLY"
  block "$t""looked in $np projects, $age";;
esac
list_work
if [ "$lw_n" -eq 0 ]; then
  block "A Skill /a:resume: No work to continue found. No open work (not Closed, not Stopped) is left in $np projects ($age). To look for new projects type /a:resume fresh."
fi
rows_text; t="A Skill /a:resume: the open work of each project ($lw_no open, $lw_nc considered closed in the last $cc_hours hours below it), the file edited last first"$'\n'"To continue one, paste its Continue line into the chat. Not the one you want? Do nothing (the model has not seen this)."$'\n\n'"$REPLY"
[ "$want_fresh" -eq 1 ] && t="$t""A rescan for new projects was started; type /a:resume again in a minute to include them."$'\n'
t="$t""looked in $np projects, $age; /a:resume fresh rescans"
block "$t"
