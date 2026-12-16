#!/bin/bash
# UserPromptSubmit: the /a:status command. Typing exactly /a:status, or /a:status and a work number, fires this hook, which prints
# where things stand and BLOCKS the prompt, so no model turn happens and nothing is written. Any other typed text (/a:status foo,
# /a:status 5 check, a longer message that mentions it) passes with no output, so the model's a:status skill answers it as before.
# /a:status: the board's In progress and Planned works (number, title, phase, pointer, Next, Build review when not plain Sound, and a
# "Continue <path>" line to paste), the newest open work of another project if one is newer, and two board faults (an Area heading with
# no work under it, a Planned work already past approval). /a:status <n>: that work's header, goal, Current state and its Continue line.
# The board gives the number, the section and the file only; every other value is read from the work file's header (hooks/work-lib.sh).
# Bash builtins only; tests/status-fixtures.sh checks it. Variables here start with s_ so they never meet the sourced library's names.
[ -n "$A_SKILL_LEARNING" ] && exit 0
IFS= read -r -d '' -t 2 s_in
[[ $s_in == *\"prompt\"* ]] || exit 0
s_p=${s_in#*\"prompt\"}; s_p=${s_p#*:}; s_p=${s_p#*\"}      # the prompt string, from its first character
case "$s_p" in '/a:status'*) ;; *) exit 0;; esac
# the whole prompt must be the command: /a:status, or /a:status and 1 to 6 digits; spaces and a final newline are allowed
s_re='^/a:status( +([0-9]{1,6}))? *((\\r)?\\n)*"'
[[ $s_p =~ $s_re ]] || exit 0
s_num=""; [ -n "${BASH_REMATCH[2]}" ] && s_num=$((10#${BASH_REMATCH[2]}))
cfg="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"; st="$cfg/a-skill"
root="${CLAUDE_PLUGIN_ROOT:-${0%/*}/..}"; root=${root//\\//}
here="$root/hooks"
. "$here/learn-lib.sh"
# block <text>: the text is shown to the user and the prompt goes no further
block() { learn_esc "$1"; printf '{"decision":"block","reason":"%s"}' "$REPLY"; exit 0; }
[ -f "$here/work-lib.sh" ] || block "A Skill /a:status: work-lib.sh is missing from $here, so the work records cannot be read. Run /reload-plugins, or reinstall the plugin."
. "$here/work-lib.sh"
mkdir -p "$st"
rmode=""
s_pd="${CLAUDE_PROJECT_DIR:-$PWD}"; s_pd=${s_pd//\\//}; s_pd=${s_pd%/}
docs_of "$s_pd"; s_docs=$REPLY
case "$s_docs" in /*|*..*) block "A Skill /a:status: the docs setting of $s_pd (${s_docs:0:80}) is not a folder inside the project, so no board is read." ;; esac
s_board="$s_pd/$s_docs/board.md"
[ -f "$s_board" ] || block "A Skill /a:status: No board at ${s_board:0:300}. The board is made by the first /a:plan in a project; type /a:resume to look for work in other projects."

# the board: the works (number, section, file) and the Area headings with no work under them. Sections: I In progress, P Planned,
# F Finished (table rows), O any other. A "### <n> · ... · <file>" line is a work; the file is its last " · " field.
s_wn=(); s_ws=(); s_wf=(); s_faults=()
s_sec=""; s_area=""; s_ahas=0; s_lines=0
s_flush() { if [ -n "$s_area" ] && [ "$s_ahas" -eq 0 ]; then case "$s_sec" in I) s_faults+=("Area \"${s_area:0:40}\" under In progress has no work.");; P) s_faults+=("Area \"${s_area:0:40}\" under Planned has no work.");; esac; fi; s_area=""; s_ahas=0; }
while IFS= read -r s_l && [ "$s_lines" -lt 2000 ]; do
  s_lines=$((s_lines+1)); s_l=${s_l%$'\r'}
  case "$s_l" in
    "## In progress"*) s_flush; s_sec=I;;
    "## Planned"*) s_flush; s_sec=P;;
    "## Finished"*) s_flush; s_sec=F;;
    "## "*) s_flush; s_sec=O;;
    "### Area:"*) s_flush; s_area=${s_l#\#\#\# Area:}; s_area=${s_area# }; [ -n "$s_area" ] || s_area="(no name)";;
    "### "[0-9]*)
      s_t=${s_l#\#\#\# }; s_n=${s_t%% *}; s_f=${s_l##* · }
      if [[ $s_n =~ ^[0-9]{1,6}$ && $s_f == *.md && ( $s_sec == I || $s_sec == P ) ]]; then
        s_ahas=1; s_wn+=("$((10#$s_n))"); s_ws+=("$s_sec"); s_wf+=("$s_f")
      fi;;
    "| "*)
      if [ "$s_sec" = F ]; then
        IFS='|' read -ra s_c <<< "$s_l"
        s_n=${s_c[2]//[[:space:]]/}; s_f=${s_c[${#s_c[@]}-1]}; s_f=${s_f#"${s_f%%[![:space:]]*}"}; s_f=${s_f%"${s_f##*[![:space:]]}"}
        if [[ $s_n =~ ^[0-9]{1,6}$ && $s_f == *.md ]]; then s_wn+=("$((10#$s_n))"); s_ws+=(F); s_wf+=("$s_f"); fi
      fi;;
  esac
done < "$s_board"
s_flush

# s_open <file as the board names it>: sets s_path and returns 0 when it is a work file inside the activity folder that can be read
s_open() {
  s_path=""
  case "$1" in ""|/*|*..*|?:*) return 1;; esac
  [ "${#1}" -le 300 ] || return 1
  [ -f "$s_pd/$s_docs/activity/$1" ] || return 2
  s_path="$s_pd/$s_docs/activity/$1"; return 0
}
# s_title <work number>: s_ti = the header's title without its leading "<n> · "
s_title() { s_ti=$h_title; case "$s_ti" in "$1 · "*) s_ti=${s_ti#"$1 · "};; esac; s_ti=${s_ti:0:80}; }

if [ -n "$s_num" ]; then
  # /a:status <n>: one work, from In progress, Planned or Finished
  s_k=-1; for s_i in "${!s_wn[@]}"; do [ "${s_wn[$s_i]}" -eq "$s_num" ] && { s_k=$s_i; break; }; done
  [ "$s_k" -ge 0 ] || block "A Skill /a:status $s_num: No work number $s_num on the board of ${s_pd:0:200} (In progress, Planned or Finished). Type /a:status to see the board."
  s_open "${s_wf[$s_k]}"; s_rc=$?
  [ "$s_rc" -eq 0 ] || block "A Skill /a:status $s_num: work $s_num is on the board, but its file was not found or is not usable: ${s_wf[$s_k]:0:200}"
  read_head "$s_path"; s_title "$s_num"
  s_goal=""; s_cs=0; s_n=0; s_state=""; s_ns=0; s_lines=0
  while IFS= read -r s_l && [ "$s_lines" -lt 4000 ]; do
    s_lines=$((s_lines+1)); s_l=${s_l%$'\r'}
    [ -z "$s_goal" ] && [ "$s_lines" -le 80 ] && case "$s_l" in "- Goal:"*) s_goal=${s_l#- Goal: };; esac
    case "$s_l" in "## Current state"*) s_cs=1; continue;; "## "*) s_cs=0;; esac
    if [ "$s_cs" -eq 1 ] && [ -n "$s_l" ] && [ "$s_ns" -lt 6 ]; then s_ns=$((s_ns+1)); s_state="$s_state"$'\n'"  | ${s_l:0:100}"; fi
  done < "$s_path"
  s_rv=${h_review:0:60}
  t="A Skill /a:status $s_num: $s_ti"$'\n'"Project: ${s_pd:0:200}"$'\n'"Phase: ${h_phase:0:20} · Updated: ${h_upd:0:16}"$'\n'"Pointer: ${h_ptr:0:100}"$'\n'"Last done: ${h_last:0:100}"$'\n'"Next: ${h_next:0:100}"$'\n'"Build review: ${s_rv:-none recorded}"$'\n'
  case "$h_wait" in "yes, "*) t="$t""Marked to continue (Waiting for next session): ${h_wait:0:30}"$'\n';; esac
  t="$t""Goal: ${s_goal:0:200}"$'\n'"Current state:${s_state:-"  | (none found)"}"$'\n'
  t="$t""The model has not seen this. To have the model check that Last done matches the file, type /a:status $s_num check. To continue this work, paste the line below:"$'\n'"Continue $s_path"
  block "$t"
fi

# /a:status: the works of In progress and Planned, at most 12
s_max=12; s_shown=0; s_more=0; s_out=""; s_secnow=""; s_faultw=(); s_cc=""
for s_i in "${!s_wn[@]}"; do
  s_sc=${s_ws[$s_i]}; [ "$s_sc" = F ] && continue
  # work at Review_ok is considered closed (feature 19): never listed as open; listed under its own heading for cc_hours after the build review's clean pass
  if s_open "${s_wf[$s_i]}"; then
    read_head "$s_path"
    if is_cc_phase "$h_phase"; then
      [ "$s_sc" = P ] && s_faults+=("Work ${s_wn[$s_i]} under Planned is in phase ${h_phase%% *}: it belongs under In progress.")
      if cc_in_window "$h_cc"; then s_title "${s_wn[$s_i]}"; s_cc="$s_cc ${s_wn[$s_i]} · $s_ti — considered closed ${h_cc:0:16}"$'\n'"Continue $s_path"$'\n'; fi
      continue
    fi
  fi
  if [ "$s_shown" -ge "$s_max" ]; then s_more=$((s_more+1)); continue; fi
  s_shown=$((s_shown+1))
  if [ "$s_sc" != "$s_secnow" ]; then s_secnow=$s_sc; case "$s_sc" in I) s_out="$s_out"$'\n'"In progress"$'\n';; P) s_out="$s_out"$'\n'"Planned"$'\n';; esac; fi
  s_n=${s_wn[$s_i]}
  s_open "${s_wf[$s_i]}"; s_rc=$?
  if [ "$s_rc" -ne 0 ]; then
    if [ "$s_rc" -eq 2 ]; then s_out="$s_out $s_n · (file not found: ${s_wf[$s_i]:0:120})"$'\n'; else s_out="$s_out $s_n · (the board's file path is not used: it is outside the activity folder)"$'\n'; fi
    continue
  fi
  read_head "$s_path"; s_title "$s_n"
  s_rv=${h_review%% — *}; s_rv=${s_rv:0:60}
  s_rtxt=""; case "$s_rv" in ""|Sound) ;; *) s_rtxt=" · Build review: $s_rv";; esac
  s_out="$s_out $s_n · $s_ti — ${h_phase%% *}$s_rtxt"$'\n'"   Pointer: ${h_ptr:0:100} · Next: ${h_next:0:100}"$'\n'"Continue $s_path"$'\n'
  case "$s_sc:${h_phase%% *}" in P:Approved|P:Implement|P:Review_ok|P:pending_realign) s_faults+=("Work $s_n under Planned is in phase ${h_phase%% *}: it belongs under In progress.");; esac
done
t="A Skill /a:status: the board of ${s_pd:0:200}"$'\n'
if [ "$s_shown" -eq 0 ]; then t="$t""No work under In progress or Planned."$'\n'; else t="$t$s_out"; fi
[ -n "$s_cc" ] && t="$t"$'\n'"Considered closed (last $cc_hours hours)"$'\n'"$s_cc"
[ "$s_more" -gt 0 ] && t="$t""... and $s_more more not shown (type /a:status <number> for one work)."$'\n'
# a newer open work in another project: the start hook's rule (find_work); never a scan on this path
find_work
if [ -n "$best" ] && [ "$bproj" != "$s_pd" ]; then
  t="$t"$'\n'"Newer open work in other projects: ${btitle:0:80} (project ${bproj:0:200}, ${blabel:0:40}, last updated ${bupd:0:16})"$'\n'"   Next: ${bnext:0:100}"$'\n'"Continue $best"$'\n'
else
  s_age="no list yet: a rescan of the drive was started, type /a:status again in a minute"
  if [ -f "$st/projects" ]; then IFS= read -r s_l1 < "$st/projects"; s_ce=${s_l1#\# }; [[ $s_ce =~ ^[0-9]+$ ]] && { a_now %s; s_age="list $(( (REPLY - s_ce) / 60 )) minutes old, ${#projs[@]} projects"; }; fi
  t="$t"$'\n'"No newer open work in other projects ($s_age)."$'\n'
fi
if [ "${#s_faults[@]}" -eq 0 ]; then t="$t"$'\n'"Board faults: none"$'\n'
else t="$t"$'\n'"Board faults:"$'\n'; for s_f in "${s_faults[@]}"; do t="$t - $s_f"$'\n'; done; fi
t="$t""The model has not seen this. To continue a work, paste its Continue line. /a:status <number> shows one work."
block "$t"
