#!/bin/bash
# The A Skill: finding the open work across the user's projects. Sourced by hooks/start.sh (the offer at session start) and
# hooks/resume.sh (the /a:resume command). Bash builtins only. Nothing here writes a record: it reads work-file headers and keeps
# the project list (a cache in the Claude config folder) that a background scan refreshes. Callers set $st (the Claude config
# folder's a-skill folder), $root (the plugin folder) and $here ($root/hooks); find_work leaves the answer in the b* variables.

resume_for() {
  case "$1" in
    Start*|Read*|Evaluate*|Clarify*) REPLY="/a:plan: read $root/skills/plan/SKILL.md first and follow it (the plan is still being written)";;
    Gate*) REPLY="the user's go: the plan waits for approval (/a:review first if its triggers hold), then /a:build";;
    Approved*|Implement*) REPLY="/a:build, resuming from Next: before any change, read $root/skills/build/SKILL.md and follow it from its step 1 (Resuming) to its last step";;
    pending_realign*) REPLY="the user's yes to fix the gaps the review listed (Next names the first): then /a:build, which reads $root/skills/build/SKILL.md first and follows it; it ends at the build review again";;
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
# day_of <work file>: REPLY = the date of its day folder (yyyy-mm-dd), or empty
day_of() { local d=${1%/*}; d=${d##*/}; case "$d" in [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) REPLY=$d;; *) REPLY="";; esac; }
# read_head <work file>: h_* = the fields of an A Skill work file header (to its closing ---, at most 40 lines)
read_head() {
  h_title=""; h_phase=""; h_ptr=""; h_next=""; h_upd=""; h_wait=""; h_review=""; h_last=""; h_cc=""
  local l n=0 fence=0
  while IFS= read -r l && [ "$n" -lt 40 ]; do
    n=$((n+1)); l=${l%$'\r'}
    case "$l" in
      "---") fence=$((fence+1)); [ "$fence" -ge 2 ] && break;;
      "Feature:"*) [ -z "$h_title" ] && h_title=${l#Feature: };;
      "Phase:"*) [ -z "$h_phase" ] && h_phase=${l#Phase: };;
      "Pointer:"*) [ -z "$h_ptr" ] && h_ptr=${l#Pointer: };;
      "Next:"*) [ -z "$h_next" ] && h_next=${l#Next: };;
      "Updated:"*) [ -z "$h_upd" ] && h_upd=${l#Updated: };;
      "Waiting for next session:"*) [ -z "$h_wait" ] && h_wait=${l#Waiting for next session: };;
      "Build review:"*) [ -z "$h_review" ] && h_review=${l#Build review: };;     # read by hooks/status.sh only
      "Last done:"*) [ -z "$h_last" ] && h_last=${l#Last done: };;
      "Considered closed:"*) [ -z "$h_cc" ] && h_cc=${l#Considered closed: };;     # the build review's last clean pass (feature 19)
    esac
  done < "$1"
}
# read_old <work file>: h_title, h_status of an old "Activity log" file (a "# " title line, a "- **Status:**" bullet, in its first 14 lines)
read_old() {
  h_title=""; h_status=""
  local l n=0
  while IFS= read -r l && [ "$n" -lt 14 ]; do
    n=$((n+1)); l=${l%$'\r'}
    case "$l" in
      "# "*) [ -z "$h_title" ] && h_title=${l#\# };;
      "- **Status:**"*) h_status=${l#- \*\*Status:\*\*}; h_status=${h_status# }; break;;
    esac
  done < "$1"
}
. "${BASH_SOURCE[0]%/*}/portable.sh"
a_now '%Y-%m-%d %H:%M'; nowstamp=$REPLY
# Work at Review_ok is "considered closed": never open, listed for cc_hours after the build review's clean pass (its header line
# "Considered closed: yyyy-mm-dd hh:mm"). With no valid stamp, or an older one, no hook lists it (a file with no stamp is counted by
# consider() so the start hook can offer the one-time migration).
cc_hours=${A_SKILL_CC_HOURS:-72}; case "$cc_hours" in ''|*[!0-9]*|0) cc_hours=72;; esac
# cc_in_window <stamp>: true when it is a valid stamp, not later than now, and not older than now minus cc_hours
cc_in_window() {
  local st=${1:0:16}
  [[ $st =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}\ [0-9]{2}:[0-9]{2}$ ]] || return 1
  a_now '%Y-%m-%d %H:%M'; [[ "$st" > "$REPLY" ]] && return 1
  a_now %s; a_at $((REPLY - cc_hours * 3600)) '%Y-%m-%d %H:%M'
  [[ ! "$st" < "$REPLY" ]]
}
# is_cc_phase <phase text>: Review_ok, and the two old phase words (read as Review_ok; the migration rewrites them)
is_cc_phase() {
  case "$1" in
    Review_ok*) return 0;;
    Realign*|Verified*) return 0;;
  esac
  return 1
}
# rmode (set by the caller; empty for start.sh): /a:resume's rule: a marked work outranks any unmarked one and a Stopped work is skipped.
# consider <work file> <project folder> <A = an A Skill work file | O = an old Activity log file>: keeps it in best* when it is
# open and has the newest stamp so far (equal stamps: the one considered first stays). The stamp is Updated:, else the day
# folder's date at 00:00 (always so for the old format); a stamp later than now is ignored.
consider() {
  local f=$1 st day
  day_of "$f"; day=$REPLY
  if [ "$3" = O ]; then
    [ -n "$day" ] || return 0
    [ "$brank" -gt 0 ] && return 0                              # the old format has no mark: it cannot beat a marked work
    st="$day 00:00"
    [[ -n "$bstamp" && ! "$st" > "$bstamp" ]] && return 0      # cannot win: the file is not even read
    [[ "$st" > "$nowstamp" ]] && return 0
    read_old "$f"
    case "$h_status" in "In Progress"*|Blocked*) ;; *) return 0;; esac
    best=$f; bproj=$2; bfmt=O; bstamp=$st; btitle=$h_title; bts=""; bnext="no Next recorded"; bupd=$day
    h_status=${h_status:0:40}; blabel="Status ${h_status%% *}"; bres="Status $h_status: on the user's yes, read the file and continue it as the user says"
    return 0
  fi
  read_head "$f"
  case "$h_phase" in Closed*|"") return 0;; Stopped*) [ -n "$rmode" ] && return 0;; esac   # a Stopped work is skipped by /a:resume (rmode)
  if is_cc_phase "$h_phase"; then      # considered closed: never the open work; an unstamped one of the chat's project is counted for the migration offer
    if [ -z "$h_cc" ] && [ "$2" = "$pd" ]; then mig_n=$((mig_n+1)); [ "$mig_n" -le 10 ] && mig_list="$mig_list ${f#"$pd/"}"; fi
    return 0
  fi
  st=${h_upd:0:16}
  if ! [[ $st =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}\ [0-9]{2}:[0-9]{2}$ ]]; then
    [ -n "$day" ] || return 0
    st="$day 00:00"
  fi
  [[ "$st" > "$nowstamp" ]] && return 0
  rank=0; if [ -n "$rmode" ]; then case "$h_wait" in "yes, "*) rank=1;; esac; fi   # /a:resume: a marked work outranks any unmarked one
  [ "$rank" -lt "$brank" ] && return 0
  [[ "$rank" -eq "$brank" && -n "$bstamp" && ! "$st" > "$bstamp" ]] && return 0
  brank=$rank; best=$f; bproj=$2; bfmt=A; bstamp=$st; btitle=$h_title; bnext=$h_next; bupd=$h_upd
  case "$h_wait" in "yes, "*) bts=${h_wait#yes, };; *) bts="";; esac
  blabel="Phase ${h_phase%% *}"; resume_for "$h_phase"; bres="Phase ${h_phase%% *}: on the user's yes, continue with $REPLY"
}
# the scan: from the drive root, the folders one to three levels down; a folder that holds work records is listed
# "project|records folder|format" (A: <docs key, _docs or docs>/activity/<month>/<day>/*.md; O: z_Documentation/Activity log/<month>/<day>/*.md).
# A project with only CLAUDE.md, AGENTS.md or features holds no work file, so it lists nothing.
skipped() { local b=${1%/}; b=${b##*/}; case "$b" in node_modules|'$RECYCLE.BIN'|'System Volume Information'|Windows|'Program Files'|'Program Files (x86)'|ProgramData|AppData) return 0;; esac; return 1; }
probe() {
  local p=${1%/} r k
  count=$((count+1))
  docs_of "$p"; k=$REPLY
  for r in "$k" _docs docs; do
    case "$r" in /*|*..*) continue;; esac
    if [ -d "$p/$r/activity" ]; then printf '%s|%s|A\n' "$p" "$r"; return 0; fi
  done
  [ -d "$p/z_Documentation/Activity log" ] && printf '%s|z_Documentation/Activity log|O\n' "$p"
  return 0
}
# scan_projects <root> <cache file>: writes the cache whole (a temporary file, then a rename): the first line is the time in seconds
scan_projects() {
  local root=${1%/} out=$2 d1 d2 d3 count=0 cap=${A_SKILL_SCAN_CAP:-2000}
  [ -n "$A_SKILL_SCAN_DELAY" ] && sleep "$A_SKILL_SCAN_DELAY"   # test only: makes the scan slow
  {
    a_now %s; printf '# %s\n' "$REPLY"
    for d1 in "$root"/*/; do
      [ -d "$d1" ] || continue; skipped "$d1" && continue; [ "$count" -ge "$cap" ] && break
      probe "$d1"
      for d2 in "$d1"*/; do
        [ -d "$d2" ] || continue; skipped "$d2" && continue; [ "$count" -ge "$cap" ] && break 2
        probe "$d2"
        for d3 in "$d2"*/; do
          [ -d "$d3" ] || continue; skipped "$d3" && continue; [ "$count" -ge "$cap" ] && break 3
          probe "$d3"
        done
      done
    done
  } > "$out.$$"
  mv -f "$out.$$" "$out"
}

# find_work: sets best (the work file chosen, or empty), bts (its mark, or empty), btitle, bnext, bupd, bproj, bfmt, blabel, bres
find_work() {
mig_n=0; mig_list=""; brank=0; best=""; bts=""; btitle=""; bphase=""; bnext=""; bstate=""; bres=""; bupd=""; bproj=""; bfmt=""; bstamp=""; blabel=""
  pd="${CLAUDE_PROJECT_DIR:-$PWD}"; pd=${pd//\\//}; pd=${pd%/}
  # the drive root of the chat folder (A_SKILL_SCAN_ROOT replaces it in the tests); a path with no drive letter is not scanned
  scanroot=""
  if [ -n "$A_SKILL_SCAN_ROOT" ]; then scanroot=${A_SKILL_SCAN_ROOT//\\//}
  else case "$pd" in [A-Za-z]:/*) scanroot=${pd:0:3};; esac; fi
  cache="$st/projects"; projs=()
  if [ -n "$scanroot" ]; then
    # the scan never runs on the start path: a missing or old (6 hours) list starts a refresh in the background, unless one
    # started in the last 10 minutes; this start uses the list as it is (none: only the chat folder)
    a_now %s; epoch=$REPLY; fresh=0
    if [ -f "$cache" ]; then
      IFS= read -r l1 < "$cache"; ce=${l1#\# }
      [[ $ce =~ ^[0-9]+$ ]] && [ $((epoch-ce)) -lt 21600 ] && fresh=1
    fi
    if [ "$fresh" -eq 0 ]; then
      sf="$st/projects.scanning"; busy=0
      if [ -f "$sf" ]; then se=$(< "$sf"); [[ $se =~ ^[0-9]+$ ]] && [ $((epoch-se)) -lt 600 ] && busy=1; fi
      if [ "$busy" -eq 0 ]; then
        printf '%s' "$epoch" > "$sf"
        if [ -n "$A_SKILL_SCAN_NOW" ]; then scan_projects "$scanroot" "$cache"; rm -f "$sf"   # test only: scan in the foreground
        else ( scan_projects "$scanroot" "$cache"; rm -f "$sf" ) </dev/null >/dev/null 2>&1 &
        fi
      fi
    fi
    if [ -f "$cache" ]; then
      while IFS= read -r l; do l=${l%$'\r'}; case "$l" in "#"*|"") ;; *) projs+=("$l");; esac; done < "$cache"
    fi
  fi
  # the candidates: the chat folder's own records first (so it wins a tie), then the A Skill projects, then the old-format ones
  docs_of "$pd"; docs=$REPLY
  case "$docs" in /*|*..*) ;; *) for f in "$pd/$docs"/activity/*/*/*.md; do [ -f "$f" ] && consider "$f" "$pd" A; done;; esac
  for pass in A O; do
    for e in "${projs[@]}"; do
      fm=${e##*|}; [ "$fm" = "$pass" ] || continue
      p=${e%%|*}; r=${e#*|}; r=${r%|*}
      [ "$p" = "$pd" ] && continue; [ -d "$p" ] || continue
      if [ "$fm" = A ]; then for f in "$p/$r"/activity/*/*/*.md; do [ -f "$f" ] && consider "$f" "$p" A; done
      else for f in "$p/$r"/*/*/*.md; do [ -f "$f" ] && consider "$f" "$p" O; done; fi
    done
  done
}

# list_work: the list for /a:resume. Two modes (lw_all, set by the caller; empty = one row per project):
#   one row per project: the open work file edited last in that project (by file edit time, not by the Updated: text);
#   lw_all=1: every open work of every project, one row each; lw_filter (a case-insensitive part of the project's full path) keeps
#   only the matching projects; lw_only (a folder) keeps only that one project (exact, any case).
# Call it after find_work (which has set pd and projs and started any rescan; list_work reads no cache and starts no scan). Open means
# the Phase is not Closed, not Stopped and not empty; an old-format file counts when its Status is In Progress or Blocked. A date
# quirk (a stamp in the future, no date anywhere) never hides a work: the row says "date unknown". The rows are in lw_* arrays,
# newest edited file first (lw_n of them): lw_path, lw_pfull (the project's folder), lw_proj (the folder name, parent/name when two
# listed projects share a name), lw_title, lw_state, lw_upd, lw_next.
list_work() {
  lw_n=0; lw_no=0; lw_nc=0; lw_path=(); lw_pfull=(); lw_proj=(); lw_title=(); lw_state=(); lw_upd=(); lw_next=(); lw_kind=()
  local ldocs lpass le lfm lp lr
  docs_of "$pd"; ldocs=$REPLY
  case "$ldocs" in /*|*..*) ;; *) lw_scan "$pd" "$ldocs" A;; esac
  for lpass in A O; do
    for le in "${projs[@]}"; do
      lfm=${le##*|}; [ "$lfm" = "$lpass" ] || continue
      lp=${le%%|*}; lr=${le#*|}; lr=${lr%|*}
      lc "$lp"; lw_a=$REPLY; lc "$pd"; [ "$lw_a" = "$REPLY" ] && continue; [ -d "$lp" ] || continue     # the chat folder is listed once (a drive letter may differ in case)
      lw_scan "$lp" "$lr" "$lfm"
    done
  done
  local i j
  for ((i=0; i<lw_n; i++)); do if [ "${lw_kind[i]}" = c ]; then lw_nc=$((lw_nc+1)); else lw_no=$((lw_no+1)); fi; done
  for ((i=0; i<lw_n; i++)); do           # two listed projects with one folder name: show parent/name
    for ((j=0; j<lw_n; j++)); do
      if [ "$i" -ne "$j" ] && [ "${lw_pfull[i]##*/}" = "${lw_pfull[j]##*/}" ] && [ "${lw_pfull[i]}" != "${lw_pfull[j]}" ]; then
        lp=${lw_pfull[i]%/*}; lw_proj[i]="${lp##*/}/${lw_pfull[i]##*/}"; break
      fi
    done
  done
}
# lw_scan <project folder> <records folder> <A|O>: finds that project's open work(s) and adds the row(s) (see list_work)
lw_scan() {
  local lp=$1 lr=$2 lfm=$3 f day bf="" bt="" bs="" bu="" bn="" t s u n
  local lcv; lc "$lp"; lcv=$REPLY
  if [ -n "$lw_filter" ]; then lc "$lw_filter"; [[ $lcv == *"$REPLY"* ]] || return 0; fi
  if [ -n "$lw_only" ]; then lc "$lw_only"; [ "$lcv" = "$REPLY" ] || return 0; fi
  if [ "$lfm" = A ]; then set -- "$lp/$lr"/activity/*/*/*.md; else set -- "$lp/$lr"/*/*/*.md; fi
  for f; do
    [ -f "$f" ] || continue
    day_of "$f"; day=$REPLY
    if [ "$lfm" = O ]; then
      read_old "$f"; case "$h_status" in "In Progress"*|Blocked*) ;; *) continue;; esac
      t=${h_title:0:80}; s="Status ${h_status:0:40}"; n="no Next recorded"; u=${day:-"date unknown"}
      [ -n "$day" ] && u="$day (folder date)"
    else
      read_head "$f"
      case "$h_phase" in Closed*|Stopped*|"") continue;; esac
      if is_cc_phase "$h_phase"; then      # considered closed: never an open row; a row of its own for cc_hours after the clean build review
        if cc_in_window "$h_cc"; then lw_put "$f" "$lp" "${h_title:0:80}" "Considered closed ${h_cc:0:16}" "${h_cc:0:16}" "${h_next:0:100}" c; fi
        continue
      fi
      t=${h_title:0:80}; s="Phase ${h_phase%% *}"; case "$h_wait" in "yes, "*) s="$s (prepared)";; esac
      if [ -n "$h_next" ]; then n=${h_next:0:100}
      elif [ -n "$h_ptr" ]; then n="${h_ptr:0:100} (pointer)"
      elif [ -n "$h_last" ]; then n="${h_last:0:100} (last done)"
      else n="no Next recorded"; fi
      if [ -n "$h_upd" ]; then u=${h_upd:0:18}; elif [ -n "$day" ]; then u="$day (folder date)"; else u="date unknown"; fi
    fi
    if [ -n "$lw_all" ]; then lw_put "$f" "$lp" "$t" "$s" "$u" "$n"; continue; fi
    # keep the newer file; equal edit times: the larger Updated: text, then the one found first
    if [ -z "$bf" ] || [ "$f" -nt "$bf" ] || { ! [ "$bf" -nt "$f" ] && [[ "$u" > "$bu" ]]; }; then bf=$f; bt=$t; bs=$s; bu=$u; bn=$n; fi
  done
  [ -n "$bf" ] && lw_put "$bf" "$lp" "$bt" "$bs" "$bu" "$bn"
  return 0
}
# lw_put <file> <project folder> <title> <state> <update> <next> [o|c]: adds one row (c = considered closed), newest edit first (equal times keep the one found first)
lw_put() {
  local i
  for ((i=0; i<lw_n; i++)); do [ "$1" -nt "${lw_path[i]}" ] && break; done
  lw_path=("${lw_path[@]:0:i}" "$1" "${lw_path[@]:i}"); lw_pfull=("${lw_pfull[@]:0:i}" "$2" "${lw_pfull[@]:i}"); lw_proj=("${lw_proj[@]:0:i}" "${2##*/}" "${lw_proj[@]:i}")
  lw_title=("${lw_title[@]:0:i}" "$3" "${lw_title[@]:i}"); lw_state=("${lw_state[@]:0:i}" "$4" "${lw_state[@]:i}")
  lw_upd=("${lw_upd[@]:0:i}" "$5" "${lw_upd[@]:i}"); lw_next=("${lw_next[@]:0:i}" "$6" "${lw_next[@]:i}"); lw_kind=("${lw_kind[@]:0:i}" "${7:-o}" "${lw_kind[@]:i}")
  lw_n=$((lw_n+1))
}
# lw_match <word> ...: after list_work with lw_all=1, keeps only the rows whose "project title" holds every word (any case); the
# title starts with the work's number. Rows that stay are in lm_* (indexes into the lw_* arrays) and lm_n counts them.
lw_match() {
  local i w hay; lm_n=0; lm_i=()
  for ((i=0; i<lw_n; i++)); do
    hay="${lw_proj[i]} ${lw_title[i]}"; lc "$hay"; hay=$REPLY
    for w; do lc "$w"; [[ $hay == *"$REPLY"* ]] || continue 2; done
    lm_i+=("$i"); lm_n=$((lm_n+1))
  done
}
