#!/bin/bash
# The contents block generator. A code file of more than 100 lines gets a short, fixed-format block of its definitions at
# the top; this script writes it, refreshes it and removes it. No model is involved (the cheap-model repair only lists
# names, and this script validates them and writes the block).
#   contents.sh check <file>             0 fresh, 1 stale, 2 skipped, 3 error; one line of output
#   contents.sh write <file> [--names F] write or refresh the block; --names F: identifiers (one per line) from the repair
#   contents.sh strip <file>|all         remove the block (the undo)
#   contents.sh names <file>             print the definitions found: "<level> <name>"
#   contents.sh all [folder]             write blocks into every supported file of code_scope (typed by the user only)
# Output: "fresh: <file>", "written: <file> (defs N, +d)", "stale: <file> (<reason>)", "n/a: <reason>", "error: <reason>".
# Sourced by hooks/contents-stop.sh and contents-read.sh (they call cx_run); run directly it is the command above.
# Only the first block found in the first CX_FIND_WINDOW lines is ever read, rewritten or removed; marker text anywhere
# else is user code. The text of the file outside the block is proven byte-identical before the file is replaced.
# Needs awk, head, tail, cmp, cksum, cp, mv (standard), iconv when present. Settings are the named values below.

CX_MIN_LINES=100        # a block is created for a file of MORE than this many lines
CX_MAX_BYTES=1048576    # larger files are skipped
CX_FIND_WINDOW=40       # the block is found by its start line within this many lines of the top
CX_MAX_DEFS=400         # definitions listed in one block
CX_MODEL_MAX=200        # names accepted from the cheap model
CX_SKIP_DIRS="node_modules dist build vendor .git __pycache__"
# the finder lists top-level names and one level of members (a class and its methods)

export LC_ALL=C
cx_here="${CLAUDE_PLUGIN_ROOT:-${BASH_SOURCE[0]%/*}/..}/hooks"; cx_here=${cx_here//\\//}
. "$cx_here/learn-lib.sh"

# --- per-session state of the hooks (builtins only, no program started) -----------------------------------------------------
# stale list: /tmp/a-skill-contents-stale-<session>, handled list: .../a-skill-contents-handled-<session>, one path per line;
# stamps: /tmp/a-skill-cstamp-<session>/<key> (fresh) and <key>.failed; the key never repeats for two paths
cx_state=${CX_STATE_DIR:-/tmp}
cx_key() { local k=${1//_/_u}; k=${k//\//_s}; REPLY=${k//:/_c}; }
cx_stamp_fresh() { # <session> <path> [suffix]: a stamp exists and the file is not newer than it
  cx_key "$2"; local st="$cx_state/a-skill-cstamp-$1/$REPLY$3"; [ -f "$st" ] && [ ! "$2" -nt "$st" ]
}
cx_stamp_touch() { cx_key "$2"; local d="$cx_state/a-skill-cstamp-$1"; [ -d "$d" ] || mkdir -p "$d"; : > "$d/$REPLY$3"; }
cx_stamp_drop() { cx_key "$2"; rm -f "$cx_state/a-skill-cstamp-$1/$REPLY$3"; }
cx_list_has() { local l; [ -f "$1" ] || return 1; while IFS= read -r l || [ -n "$l" ]; do [ "$l" = "$2" ] && return 0; done < "$1"; return 1; }
cx_list_add() { cx_list_has "$1" "$2" || printf '%s
' "$2" >> "$1"; }
cx_list_del() { local l keep=(); [ -f "$1" ] || return 0; cx_list_has "$1" "$2" || return 0
  while IFS= read -r l || [ -n "$l" ]; do [ "$l" = "$2" ] || keep+=("$l"); done < "$1"
  if [ "${#keep[@]}" -gt 0 ]; then printf '%s
' "${keep[@]}" > "$1"; else : > "$1"; fi; }

# the Read hook needs only the settings, learn-lib and the state helpers above on its fast path: it sets CX_LIGHT=1 and the
# heavy part below (the finder, the writer) is not even read until a slow path needs it
[ -n "${CX_LIGHT:-}" ] && return 0


read -r -d '' CX_AWK <<'AWK'
function nm(s) { if (match(s, /^[A-Za-z_][A-Za-z0-9_]*/)) return substr(s, 1, RLENGTH); return "" }
function add(l, name) {
  if (name == "") return
  if ((l SUBSEP name) in seen) return
  seen[l SUBSEP name] = 1
  if (n < cap) { n++; out[n] = l "\t" name }
}
function indent(s,   t) { t = s; sub(/[^ \t].*$/, "", t); return length(t) }
BEGIN {
  n = 0; S = 0; E = 0; inb = 0; gl = 0; run = 1; wf = 0; by = "script"; extra = 0; nb = 0
  inclass = 0; bi = -1; seen_type = 0
  plen = length(pre); endm = pre " <<< A-SKILL-CONTENTS"
  updre = "^" pre " updated: [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9] [0-9][0-9]:[0-9][0-9] \\| defs: [0-9]+ \\| sig: [0-9a-f]+ \\| by: (script|model)$"
  split("if for while switch catch return function new await throw delete typeof void yield super else do try finally case with", ka, " ")
  for (i in ka) kw[ka[i]] = 1
}
{
  bytes += length($0) + 1
  line = $0; sub(/\r$/, "", line)
  if (NR > win && extra == 0 && index(line, hdr) == 1) extra = NR
  if (S == 0 && NR <= win && index(line, hdr) == 1) {
    S = NR; inb = 1; gl = NR; run = (line == hdrfull) ? 1 : 0; next
  }
  if (inb) {
    if (substr(line, 1, plen) == pre) {
      ok = 0
      if (NR == S + 1) { ok = (line ~ updre); if (ok && line ~ /by: model$/) by = "model" }
      else if (line == endm) ok = 1
      else if (index(line, pre " ") == 1 && substr(line, plen + 2) ~ /^(  )?[A-Za-z_][A-Za-z0-9_]*$/) { ok = 1; bl[++nb] = line }
      if (!ok) run = 0
      if (run) gl = NR
      if (line == endm) { E = NR; inb = 0; if (run) wf = 1 }
      next
    }
    inb = 0
  }
  if (ext == "py") {
    if (line ~ /^(async[ \t]+)?def[ \t]+[A-Za-z_]/) { t = line; sub(/^(async[ \t]+)?def[ \t]+/, "", t); add(0, nm(t)); inclass = 0; next }
    if (line ~ /^class[ \t]+[A-Za-z_]/) { t = line; sub(/^class[ \t]+/, "", t); add(0, nm(t)); inclass = 1; bi = -1; next }
    if (inclass) {
      if (line ~ /^[ \t]*$/ || line ~ /^[ \t]*#/) next
      if (line ~ /^[^] \t@#)}]/) { inclass = 0; next }
      ind = indent(line)
      if (bi < 0) bi = ind
      if (ind == bi && line ~ /^[ \t]+(async[ \t]+)?(def|class)[ \t]+[A-Za-z_]/) {
        t = line; sub(/^[ \t]+(async[ \t]+)?(def|class)[ \t]+/, "", t); add(1, nm(t))
      }
    }
  } else if (ext == "js") {
    if (line ~ /^}/) { inclass = 0; next }
    if (line ~ /^[^ \t]/) {
      t = line
      sub(/^export[ \t]+/, "", t); sub(/^default[ \t]+/, "", t); sub(/^declare[ \t]+/, "", t); sub(/^abstract[ \t]+/, "", t)
      if (t ~ /^(async[ \t]+)?function[ \t*]/) { sub(/^(async[ \t]+)?function[ \t*]*/, "", t); add(0, nm(t)); inclass = 0 }
      else if (t ~ /^class[ \t]+[A-Za-z_]/) { sub(/^class[ \t]+/, "", t); add(0, nm(t)); inclass = 1; bi = -1 }
      else if (t ~ /^(interface|enum|namespace|module)[ \t]+[A-Za-z_]/) { sub(/^(interface|enum|namespace|module)[ \t]+/, "", t); add(0, nm(t)); inclass = 0 }
      else if (t ~ /^type[ \t]+[A-Za-z_][A-Za-z0-9_]*[ \t]*[=<]/) { sub(/^type[ \t]+/, "", t); add(0, nm(t)) }
      else if (t ~ /^(const|let|var)[ \t]+[A-Za-z_]/) {
        sub(/^(const|let|var)[ \t]+/, "", t); w = nm(t); rest = substr(t, length(w) + 1)
        if (rest ~ /^[ \t]*(:[^=]*)?=[ \t]*(async[ \t]*)?(\(|function|[A-Za-z_$][A-Za-z0-9_$]*[ \t]*=>)/) add(0, w)
      }
    } else if (inclass) {
      if (line ~ /^[ \t]*$/ || line ~ /^[ \t]*(\/\/|\*|\/\*)/) next
      ind = indent(line)
      if (bi < 0) bi = ind
      if (ind == bi) {
        t = line; sub(/^[ \t]+/, "", t)
        while (t ~ /^(public|private|protected|static|readonly|override|abstract|async|get|set|declare)[ \t]+/) sub(/^[a-z]+[ \t]+/, "", t)
        sub(/^\*[ \t]*/, "", t)
        if (t ~ /^[A-Za-z_][A-Za-z0-9_]*[ \t]*(\(|<|=[ \t]*(async[ \t]*)?(\(|[A-Za-z_$][A-Za-z0-9_$]*[ \t]*=>))/) {
          w = nm(t); if (!(w in kw)) add(1, w)
        }
      }
    }
  } else if (ext == "cs") {
    t = line; sub(/^[ \t]+/, "", t)
    if (t == "" || t ~ /^(\/\/|\/\*|\*)/) next
    while (t ~ /^\[[^]]*\][ \t]*/) sub(/^\[[^]]*\][ \t]*/, "", t)
    nmods = 0
    while (t ~ /^(public|private|protected|internal|static|sealed|abstract|partial|unsafe|readonly|ref|file|virtual|override|async|extern|const)[ \t]+/) { sub(/^[a-z]+[ \t]+/, "", t); nmods++ }
    if (t ~ /^(class|interface|struct|enum)[ \t]+[A-Za-z_]/) { sub(/^[a-z]+[ \t]+/, "", t); add(0, nm(t)); seen_type = 1 }
    else if (t ~ /^record([ \t]+(class|struct))?[ \t]+[A-Za-z_]/) { sub(/^record[ \t]+/, "", t); sub(/^(class|struct)[ \t]+/, "", t); add(0, nm(t)); seen_type = 1 }
    else if (seen_type && nmods > 0 && index(t, "(") > 0) {
      head = substr(t, 1, index(t, "(") - 1)
      if (head !~ /[=;.]/) {
        sub(/[ \t]+$/, "", head); sub(/<[^<>]*>$/, "", head); sub(/[ \t]+$/, "", head)
        if (match(head, /[A-Za-z_][A-Za-z0-9_]*$/)) add(1, substr(head, RSTART, RLENGTH))
      }
    }
  }
}
END {
  same = 0
  if (wf && nb == n) {
    same = 1
    for (i = 1; i <= n && same; i++) { split(out[i], a, "\t"); e = pre " " (a[1] == 1 ? "  " : "") a[2]; if (bl[i] != e) same = 0 }
  }
  for (i = 1; i <= n; i++) print "N\t" out[i]
  print "M\t" S "\t" E "\t" gl "\t" wf "\t" same "\t" by "\t" extra "\t" NR "\t" nb "\t" bytes
}
AWK

# cx_scope <abs normalised file path>: reads .a/project.md; sets CX_PD (project folder) and CX_REL; returns 1 with CX_WHY
cx_scope() {
  local fp=$1 d pd="" l scope="" nt="" ci=0 it low rel s
  d=${fp%/*}
  while [ -n "$d" ]; do
    [ -f "$d/.a/project.md" ] && { pd=$d; break; }
    [ "${d%/*}" = "$d" ] && break
    d=${d%/*}
  done
  [ -n "$pd" ] || { CX_WHY="no code_scope"; return 1; }
  while IFS= read -r l; do
    l=${l%$'\r'}
    case "$l" in
      "code_scope:"*) scope=${l#code_scope:}; scope=${scope# };;
      "not_targets:"*) nt=${l#not_targets:}; nt=${nt# };;
    esac
  done < "$pd/.a/project.md"
  case "$scope" in ''|'<'*) CX_WHY="no code_scope"; return 1;; esac
  nt=${nt%%(*}
  [[ $fp == ?:* ]] && ci=1
  rel=${fp#"$pd"/}
  if [ "$ci" = 1 ]; then lc "$rel"; rel=$REPLY; fi
  CX_PD=$pd; CX_REL=$rel
  local items
  IFS=',' read -ra items <<< "$nt"
  for it in "${items[@]}"; do
    it=${it# }; it=${it% }; it=${it%% }; [ -n "$it" ] || continue
    path_norm "$it"; it=$REPLY; [ "$ci" = 1 ] && { lc "$it"; it=$REPLY; }
    [[ $rel == "$it" || $rel == "$it"/* ]] && { CX_WHY="in not_targets"; return 1; }
  done
  IFS=',' read -ra items <<< "$scope"
  for it in "${items[@]}"; do
    it=${it# }; it=${it% }; [ -n "$it" ] || continue
    path_norm "$it"; it=$REPLY; [ "$ci" = 1 ] && { lc "$it"; it=$REPLY; }
    if [[ $rel == "$it" || $rel == "$it"/* ]]; then
      for s in $CX_SKIP_DIRS; do
        [[ "/$rel/" == *"/$s/"* ]] && { CX_WHY="in $s"; return 1; }
      done
      return 0
    fi
  done
  CX_WHY="outside code_scope"; return 1
}

# cx_eligible <file> <mode>: the skips that never depend on the file's text. Sets CX_F (resolved path), CX_EXT, CX_PRE,
# CX_KIND. Returns 2 with CX_MSG "n/a: <reason>" when skipped.
cx_eligible() {
  local f=$1 dir rd base
  local cfg="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
  [ -f "$cfg/a-skill/learning/contents-off" ] && { CX_MSG="n/a: contents switched off"; return 2; }
  [ -L "$f" ] && { CX_MSG="n/a: symlink"; return 2; }
  [ -f "$f" ] || { CX_MSG="n/a: not a file"; return 2; }
  case "${f##*.}" in
    py) CX_EXT=py; CX_PRE='#'; CX_KIND=py;;
    ts|tsx|js|jsx|mjs) CX_EXT=${f##*.}; CX_PRE='//'; CX_KIND=js;;
    cs) CX_EXT=cs; CX_PRE='//'; CX_KIND=cs;;
    *) CX_MSG="n/a: unsupported language"; return 2;;
  esac
  path_norm "$f"; f=$REPLY
  case "$f" in /*|?:*) ;; *) path_norm "$PWD/$f"; f=$REPLY;; esac
  dir=${f%/*}; base=${f##*/}
  rd=$(cd "$dir" 2>/dev/null && pwd -P) || { CX_MSG="n/a: not a file"; return 2; }
  path_norm "$rd/$base"; CX_F=$REPLY
  cx_scope "$CX_F" || { CX_MSG="n/a: $CX_WHY"; return 2; }
  return 0
}

# cx_content_ok: the skips that need the file's bytes (more processes, so run only when a write or a decision needs them)
cx_content_ok() {
  if ! tr -d '\000' < "$CX_F" | cmp -s - "$CX_F"; then CX_MSG="n/a: binary"; return 2; fi
  if command -v iconv >/dev/null 2>&1; then
    iconv -f UTF-8 -t UTF-8 "$CX_F" >/dev/null 2>&1 || { CX_MSG="n/a: not UTF-8"; return 2; }
  fi
  return 0
}

# cx_mk: the temporary folder, made only when a step needs it
cx_mk() { [ -n "$cx_tmp" ] || cx_tmp=$(mktemp -d "${TMPDIR:-/tmp}/a-skill-cx.XXXXXX"); }

# cx_analyse <file>: runs the finder on the file (without a BOM) and sets the block facts
#   CX_NL (array level TAB name), CX_S CX_E CX_GL CX_WF CX_SAME CX_BY CX_EXTRA CX_LINES CX_BOM CX_SRC
cx_analyse() {
  local f=$1 hdr hdrfull l tag a b c d e g h i j k
  hdr="$CX_PRE >>> A-SKILL-CONTENTS v1"
  hdrfull="$hdr: definitions in this file. Find one by searching for its name; if it is missing, search the file. Generated, do not edit."
  CX_BOM=0; CX_SRC=$f
  local first3; LC_ALL=C read -r -n3 first3 < "$f"
  if [ "$first3" = $'\xef\xbb\xbf' ]; then
    cx_mk; CX_BOM=1; CX_SRC="$cx_tmp/nobom"; cp -p "$f" "$cx_tmp/snap" && tail -c +4 "$cx_tmp/snap" > "$CX_SRC"
  fi
  CX_NL=(); CX_S=0; CX_E=0; CX_GL=0; CX_WF=0; CX_SAME=0; CX_BY=script; CX_EXTRA=0; CX_LINES=0; CX_BYTES=0
  local kind=$CX_KIND
  while IFS=$'\t' read -r tag a b c d e g h i j k; do
    case "$tag" in
      N) CX_NL+=("$a"$'\t'"$b");;
      M) CX_S=$a; CX_E=$b; CX_GL=$c; CX_WF=$d; CX_SAME=$e; CX_BY=$g; CX_EXTRA=$h; CX_LINES=$i; CX_BYTES=$k;;
    esac
  done < <(awk -v ext="$kind" -v pre="$CX_PRE" -v win="$CX_FIND_WINDOW" -v cap="$CX_MAX_DEFS" -v hdr="$hdr" -v hdrfull="$hdrfull" "$CX_AWK" "$CX_SRC")
  # the awk row fields: M S E gl wf same by extra NR nb
}

# cx_block <by>: builds the block text from CX_NL into CX_BLK (lines joined with CX_EOL) and sets CX_BODYN
cx_block() {
  local by=$1 e=$CX_EOL x lvl nm body="" sig ts
  for x in "${CX_NL[@]}"; do
    lvl=${x%%$'\t'*}; nm=${x#*$'\t'}
    if [ "$lvl" = 1 ]; then body+="$CX_PRE   $nm"$'\n'; else body+="$CX_PRE $nm"$'\n'; fi
  done
  sig=$(printf '%s' "$body" | cksum); sig=${sig%% *}; printf -v sig '%08x' "$sig"
  a_now '%Y-%m-%d %H:%M'; ts=$REPLY
  CX_BODYN=${#CX_NL[@]}
  CX_BLK="$CX_PRE >>> A-SKILL-CONTENTS v1: definitions in this file. Find one by searching for its name; if it is missing, search the file. Generated, do not edit.$e"
  CX_BLK+="$CX_PRE updated: $ts | defs: $CX_BODYN | sig: $sig | by: $by$e"
  while IFS= read -r x; do [ -n "$x" ] && CX_BLK+="$x$e"; done <<< "$body"
  CX_BLK+="$CX_PRE <<< A-SKILL-CONTENTS$e"
  CX_BLKN=$((CX_BODYN + 3))
}

# cx_model_names <file> <names file>: replaces CX_NL with the validated names, ordered by first appearance. Returns 1 with
# CX_WHY when anything is wrong (the whole answer is rejected).
cx_model_names() {
  local src=$CX_SRC nf=$2 n l cnt=0 ln seen="" rows=""
  [ -f "$nf" ] || { CX_WHY="no names file"; return 1; }
  while IFS= read -r n || [ -n "$n" ]; do
    n=${n%$'\r'}; [ -n "$n" ] && [ -z "${n//[ 	]/}" ] && continue; [ -z "$n" ] && continue
    [[ $n =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || { CX_WHY="a line is not a plain identifier"; return 1; }
    case " $seen " in *" $n "*) CX_WHY="a duplicate name"; return 1;; esac
    seen+="$n "; cnt=$((cnt+1))
    [ "$cnt" -le "$CX_MODEL_MAX" ] || { CX_WHY="more than $CX_MODEL_MAX names"; return 1; }
    ln=$(grep -nw -m1 -- "$n" "$src") || { CX_WHY="name $n is not in the file"; return 1; }
    rows+="${ln%%:*}"$'\t'"$n"$'\n'
  done < "$nf"
  [ "$cnt" -gt 0 ] || { CX_WHY="no names"; return 1; }
  CX_NL=()
  while IFS=$'\t' read -r ln n; do CX_NL+=("0"$'\t'"$n"); done < <(printf '%s' "$rows" | sort -n -s -k1,1)
  return 0
}

# cx_compose <src> <keep-head-lines> <skip-to-line> <block text> <out>: head, block, then the rest after the skipped lines
cx_compose() {
  { head -n "$2" "$1"; printf '%s' "$4"; tail -n +"$(($3 + 1))" "$1"; } > "$5"
  [ "${CONTENTS_INJECT:-}" = drop-byte ] && { local sz; sz=$(wc -c < "$5"); head -c "$((sz - 1))" "$5" > "$5.x"; mv -f "$5.x" "$5"; }
  return 0
}

# the extent of the block to remove: S..E when its end marker was reached, else the contiguous grammar run S..GL
cx_extent() { if [ "$CX_E" -gt 0 ]; then CX_TO=$CX_E; else CX_TO=$CX_GL; fi; }

# cx_run <mode> <file> [namesfile]: the whole job for one file. Sets CX_MSG; returns 0 fresh or written, 1 stale, 2 skipped, 3 error
cx_run() {
  local mode=$1 f=$2 nf=${3:-} rc
  CX_MSG=""; CX_NOTE=""
  cx_eligible "$f" || return 2
  f=$CX_F; cx_tmp=""
  cx_run_inner "$mode" "$f" "$nf"; rc=$?
  [ -n "$cx_tmp" ] && rm -rf "$cx_tmp"
  return $rc
}

cx_run_inner() {
  local rc mode=$1 f=$2 nf=$3 total keep skipto line1 line2 hadblock delta oldn=0 by=script x
  cx_analyse "$f"
  total=$CX_LINES
  [ "$CX_EXTRA" -gt 0 ] && CX_NOTE="note: a second contents block at line $CX_EXTRA, left alone"
  hadblock=0; [ "$CX_S" -gt 0 ] && hadblock=1
  [ "$CX_BYTES" -gt "$CX_MAX_BYTES" ] && { CX_MSG="n/a: over 1 MB"; return 2; }
  # the fast path: a well-formed block that matches what the finder lists needs no further look (one process in all)
  if [ "$mode" != strip ] && [ "$mode" != names ] && [ "$hadblock" = 1 ] && [ "$CX_WF" = 1 ] && [ "$CX_SAME" = 1 ] && [ "${#CX_NL[@]}" -gt 0 ]; then
    CX_MSG="fresh: $f"; return 0
  fi
  if [ "$hadblock" = 0 ] && [ "$total" -le "$CX_MIN_LINES" ] && [ "$mode" != strip ] && [ "$mode" != names ]; then CX_MSG="n/a: $CX_MIN_LINES lines or fewer"; return 2; fi
  cx_content_ok || return 2
  if [ "$mode" = strip ]; then
    [ "$hadblock" = 1 ] || { CX_MSG="n/a: no block"; return 2; }
    cx_extent
    cx_replace "$f" "$((CX_S - 1))" "$CX_TO" ""; rc=$?; [ $rc = 0 ] || { [ $rc = 4 ] && return 1; return 3; }
    CX_MSG="written: $f (block removed)"; return 0
  fi
  if [ "$mode" = names ]; then
    local x; for x in "${CX_NL[@]}"; do printf '%s %s\n' "${x%%$'\t'*}" "${x#*$'\t'}"; done; CX_MSG=""; return 0
  fi
  cx_mk
  # the end-of-line style is the first line's
  CX_EOL=$'\n'; line1=$(head -n1 "$CX_SRC"); [[ $line1 == *$'\r' ]] && CX_EOL=$'\r\n'
  # a block made by the model stays fresh while the script finds nothing and its names are still in the file
  if [ "${#CX_NL[@]}" -eq 0 ] && [ "$hadblock" = 1 ] && [ "$CX_BY" = model ] && [ "$CX_WF" = 1 ] && cx_model_fresh; then
    CX_MSG="fresh: $f"; return 0
  fi
  if [ "${#CX_NL[@]}" -eq 0 ]; then
    if [ -n "$nf" ]; then
      cx_model_names "$f" "$nf" || { CX_MSG="stale: $f (model names rejected: $CX_WHY)"; return 1; }
      by=model
    else
      CX_MSG="stale: $f (no definitions found)"; return 1
    fi
  fi
  if [ "$hadblock" = 1 ] && [ "$CX_WF" = 1 ] && [ "$CX_SAME" = 1 ] && [ "$by" = script ]; then CX_MSG="fresh: $f"; return 0; fi
  [ "$mode" = check ] && { if [ "$hadblock" = 1 ]; then CX_MSG="stale: $f (block out of date)"; else CX_MSG="stale: $f (no block)"; fi; return 1; }
  [ "$hadblock" = 1 ] && oldn=$(sed -n "$((CX_S + 1))p" "$CX_SRC" | sed -n 's/.*defs: \([0-9]*\) .*/\1/p')
  cx_block "$by"
  if [ "$hadblock" = 1 ]; then cx_extent; keep=$((CX_S - 1)); skipto=$CX_TO
  else
    keep=0
    line1=$(head -n1 "$CX_SRC"); line1=${line1%$'\r'}
    [[ $line1 == '#!'* ]] && keep=1
    if [ "$CX_KIND" = py ]; then
      line2=$(sed -n "$((keep + 1))p" "$CX_SRC"); line2=${line2%$'\r'}
      case "$line2" in '#'*coding[:=]*) keep=$((keep + 1));; esac
    fi
    skipto=$keep
  fi
  cx_replace "$f" "$keep" "$skipto" "$CX_BLK"; rc=$?; [ $rc = 0 ] || { [ $rc = 4 ] && return 1; return 3; }
  delta=$((CX_BODYN - oldn)); [ "$delta" -ge 0 ] && delta="+$delta"
  CX_MSG="written: $f (defs $CX_BODYN, $delta)"
  return 0
}

# for a block made by the model: fresh while every listed name is still a whole word in the rest of the file
cx_model_fresh() {
  local rest="$cx_tmp/rest" name
  sed "${CX_S},${CX_E}d" "$CX_SRC" > "$rest"
  while IFS= read -r name; do
    name=${name%$'\r'}; name=${name#"$CX_PRE"}; name=${name# }
    [ -n "$name" ] || return 1
    grep -qw -- "$name" "$rest" || return 1
  done < <(sed -n "$((CX_S + 2)),$((CX_E - 1))p" "$CX_SRC")
  return 0
}

# cx_replace <file> <keep-head-lines> <skip-to-line> <block text>: builds the new file beside the old one, proves that
# the text outside the block is identical, and renames it into place
cx_replace() {
  cx_mk
  local f=$1 keep=$2 skipto=$3 blk=$4 new="$cx_tmp/new" snap="$cx_tmp/snap" fin="$cx_tmp/final"
  # a BOM file was copied at analysis (cx_analyse), so that an edit made since then is seen; any other is copied now
  [ -f "$snap" ] || cp -p "$f" "$snap" || { CX_MSG="error: cannot read the file"; return 1; }
  cx_compose "$CX_SRC" "$keep" "$skipto" "$blk" "$new"
  # proof: with the block removed from both, the rest is identical, and the block is exactly what was meant
  local blkn=0; [ -n "$blk" ] && blkn=$(printf '%s' "$blk" | grep -c '')
  if ! cmp -s <({ head -n "$keep" "$new"; tail -n +"$((keep + blkn + 1))" "$new"; }) <({ head -n "$keep" "$CX_SRC"; tail -n +"$((skipto + 1))" "$CX_SRC"; }); then
    CX_MSG="error: text outside the block would change; the file was left as it was"; return 1
  fi
  if [ -n "$blk" ] && ! cmp -s <(sed -n "$((keep + 1)),$((keep + blkn))p" "$new") <(printf '%s' "$blk"); then
    CX_MSG="error: the block was not written as built; the file was left as it was"; return 1
  fi
  if [ "$CX_BOM" = 1 ]; then { printf '\xef\xbb\xbf'; cat "$new"; } > "$fin"; else cp "$new" "$fin"; fi
  cmp -s "$f" "$snap" || { CX_MSG="stale: $f (changed while the block was built)"; return 4; }
  chmod --reference="$f" "$fin" 2>/dev/null || cx_copy_mode "$f" "$fin"   # portable-ok: GNU chmod first, a BSD chmod (no --reference) falls through
  mv -f "$fin" "$f" || { CX_MSG="error: could not replace the file"; return 1; }
  return 0
}

# cx_copy_mode <from> <to>: the permission letters of one file given to another, for a chmod that has no --reference (BSD)
cx_copy_mode() {
  local m u g o
  m=$(ls -ld "$1" 2>/dev/null) || return 1
  u=${m:1:3}; g=${m:4:3}; o=${m:7:3}
  u=${u//-/}; g=${g//-/}; o=${o//-/}
  u=${u//[st]/x}; g=${g//[st]/x}; o=${o//[st]/x}; u=${u//[ST]/}; g=${g//[ST]/}; o=${o//[ST]/}
  chmod "u=$u,g=$g,o=$o" "$2" 2>/dev/null
}
# cx_cnt_add <reason>: one more of that reason in the summary of cx_walk (cnt on bash 4 and up keeps today's order; bash 3.2 keeps first-seen order)
cx_cnt_add() {
  local i
  if [ "$a_fast_case" = 1 ]; then cnt["$1"]=$(( ${cnt["$1"]:-0} + 1 )); return 0; fi   # bash4 fast branch
  for i in "${!cx_ck[@]}"; do [ "${cx_ck[i]}" = "$1" ] && { cx_cn[i]=$((cx_cn[i] + 1)); return 0; }; done
  cx_ck+=("$1"); cx_cn+=(1)
}

# cx_walk <project folder> <mode>: every supported file of code_scope, one cx_run each; prints the summary line
cx_walk() {
  local pd=$1 mode=$2 l scope="" it files f rc w=0 sk=0 fr=0 fl=0 reasons="" r i
  cx_ck=(); cx_cn=()
  [ "$a_fast_case" = 1 ] && declare -A cnt   # bash4 fast branch
  while IFS= read -r l; do l=${l%$'\r'}; case "$l" in "code_scope:"*) scope=${l#code_scope:}; scope=${scope# };; esac; done < "$pd/.a/project.md"
  case "$scope" in ''|'<'*) echo "n/a: no code_scope"; return 2;; esac
  IFS=',' read -ra items <<< "$scope"
  for it in "${items[@]}"; do
    it=${it# }; it=${it% }; [ -n "$it" ] || continue
    [ -e "$pd/$it" ] || continue
    while IFS= read -r f; do
      cx_run "$mode" "$f"; rc=$?
      case $rc in
        0) case "$CX_MSG" in written:*) w=$((w+1));; *) fr=$((fr+1)); cx_cnt_add "fresh";; esac;;
        1) fl=$((fl+1)); cx_cnt_add "stale: ${CX_MSG#*(}";;
        2) sk=$((sk+1)); r=${CX_MSG#n/a: }; cx_cnt_add "$r";;
        3) fl=$((fl+1)); cx_cnt_add "error"; echo "$CX_MSG";;
      esac
      [ -n "$CX_NOTE" ] && echo "$CX_NOTE"
    done < <(find "$pd/$it" -type f \( -name '*.py' -o -name '*.ts' -o -name '*.tsx' -o -name '*.js' -o -name '*.jsx' -o -name '*.mjs' -o -name '*.cs' \) 2>/dev/null | sort)
  done
  if [ "$a_fast_case" = 1 ]; then for r in "${!cnt[@]}"; do reasons+="$r x${cnt[$r]}, "; done   # bash4 fast branch
  else for i in "${!cx_ck[@]}"; do reasons+="${cx_ck[i]} x${cx_cn[i]}, "; done; fi
  reasons=${reasons%, }
  if [ "$mode" = strip ]; then echo "contents removed: $w files, skipped: $((sk+fr)) ($reasons)"
  else echo "contents written: $w files, skipped: $((sk+fr)) (${reasons:-none})$([ "$fl" -gt 0 ] && echo ", not written: $fl")"; fi
  return 0
}

cx_main() {
  local cmd=${1:-} f=${2:-} nf="" rc pd d
  case "$cmd" in
    check|write|strip|names)
      if [ "$cmd" = strip ] && [ "$f" = all ]; then
        pd=$PWD; d=$pd; while [ -n "$d" ] && [ ! -f "$d/.a/project.md" ]; do [ "${d%/*}" = "$d" ] && break; d=${d%/*}; done
        [ -f "$d/.a/project.md" ] || { echo "n/a: no code_scope"; return 2; }
        cx_walk "$d" strip; return $?
      fi
      [ -n "$f" ] || { echo "usage: contents.sh $cmd <file>"; return 3; }
      [ "${3:-}" = --names ] && nf=${4:-}
      cx_run "$cmd" "$f" "$nf"; rc=$?
      [ -n "$CX_NOTE" ] && echo "$CX_NOTE"
      [ -n "$CX_MSG" ] && echo "$CX_MSG"
      return $rc;;
    all)
      pd=${2:-$PWD}; path_norm "$pd"; d=$REPLY
      while [ -n "$d" ] && [ ! -f "$d/.a/project.md" ]; do [ "${d%/*}" = "$d" ] && break; d=${d%/*}; done
      [ -f "$d/.a/project.md" ] || { echo "n/a: no code_scope"; return 2; }
      cx_walk "$d" write; return $?;;
    *) echo "usage: contents.sh check|write|strip|names <file> | all [folder] | strip all"; return 3;;
  esac
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then cx_main "$@"; exit $?; fi
