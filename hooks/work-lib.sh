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
# day_of <work file>: REPLY = the date of its day folder (yyyy-mm-dd), or empty
day_of() { local d=${1%/*}; d=${d##*/}; case "$d" in [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) REPLY=$d;; *) REPLY="";; esac; }
# read_head <work file>: h_* = the fields of an A Skill work file header (to its closing ---, at most 40 lines)
read_head() {
  h_title=""; h_phase=""; h_ptr=""; h_next=""; h_upd=""; h_wait=""; h_review=""; h_last=""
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
nowstamp=$(printf '%(%Y-%m-%d %H:%M)T' -1)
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
    printf '# %(%s)T\n' -1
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
brank=0; best=""; bts=""; btitle=""; bphase=""; bnext=""; bstate=""; bres=""; bupd=""; bproj=""; bfmt=""; bstamp=""; blabel=""
  pd="${CLAUDE_PROJECT_DIR:-$PWD}"; pd=${pd//\\//}; pd=${pd%/}
  # the drive root of the chat folder (A_SKILL_SCAN_ROOT replaces it in the tests); a path with no drive letter is not scanned
  scanroot=""
  if [ -n "$A_SKILL_SCAN_ROOT" ]; then scanroot=${A_SKILL_SCAN_ROOT//\\//}
  else case "$pd" in [A-Za-z]:/*) scanroot=${pd:0:3};; esac; fi
  cache="$st/projects"; projs=()
  if [ -n "$scanroot" ]; then
    # the scan never runs on the start path: a missing or old (6 hours) list starts a refresh in the background, unless one
    # started in the last 10 minutes; this start uses the list as it is (none: only the chat folder)
    epoch=$(printf '%(%s)T' -1); fresh=0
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
