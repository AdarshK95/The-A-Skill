#!/bin/bash
# The A-OUT v1 checker (templates/agent-output.md). Shape only, never truth. Bash builtins only (no program is started
# per call), CRLF-safe. Two modes:
#   aout-check.sh --reply        reads a subagent's reply on stdin and prints ONE classification word:
#                                  file <path>   the whole reply is exactly one line  A-OUT-FILE: <path>
#                                  direct        the reply starts with the line  A-OUT-DIRECT
#                                  broken <why>  it is neither but holds an A-OUT marker (a report dumped as text, a
#                                                path line with other text around it, text before the marker)
#                                  none          no A-OUT marker at all (another plugin's helper, a plain answer)
#   aout-check.sh --file <path>  checks a report file: prints nothing and exits 0 when it fits, otherwise one line per
#                                defect (at most 8, then "... and N more") and exits 1.
# Never writes, moves or rewrites anything.
mode=$1

if [ "$mode" = "--reply" ]; then
  IFS= read -r -d '' txt
  txt=${txt//$'\r'/}
  t=$txt
  while [[ $t == *$'\n' || $t == *' ' || $t == *$'\t' ]]; do t=${t%?}; done
  while [[ $t == $'\n'* || $t == ' '* ]]; do t=${t#?}; done
  first=${t%%$'\n'*}
  if [[ $t != *$'\n'* && $t == "A-OUT-FILE: "?* ]]; then printf 'file %s\n' "${t#A-OUT-FILE: }"; exit 0; fi
  if [[ $first == "A-OUT-DIRECT" ]]; then echo direct; exit 0; fi
  if [[ $t == *"A-OUT v1"* ]]; then echo "broken the report is in the reply; write it to a file and reply with one line: A-OUT-FILE: <path>"; exit 0; fi
  if [[ $t == *"A-OUT-FILE:"* ]]; then echo "broken the reply must be exactly one line: A-OUT-FILE: <path>"; exit 0; fi
  echo none; exit 0
fi

if [ "$mode" != "--file" ]; then echo "usage: aout-check.sh --reply | --file <path>" >&2; exit 2; fi
f=$2
[ -f "$f" ] || { echo "report file missing: $f"; exit 1; }

defects=(); d() { defects+=("$1"); }
fields=(Kind Status Task Answer Counts Read)
names=("" "S1 Findings" "S2 Evidence" "S3 Not checked" "S4 Questions" "S5 Notes")
letters=("" F E N Q)
lineno=0 bytes=0 phase=head cur=0 fence=0 fi_=0 headlines=0 headchars=0 answer_extra=0 s5lines=0 toolong=0
# seen and ids are space-padded lists (" 1 2 ", " F1 E2 ", so F1 never matches F10); vals holds the head values by the index of the field in fields
seen=" "; ids=" "; vals=()
last=(0 0 0 0 0)
end_head() {
  [ "$phase" = head ] || return 0
  local i
  for ((i=fi_; i<6; i++)); do d "missing head field: ${fields[i]}"; done
  (( headlines > 12 || headchars > 1000 )) && d "head too long: $headlines lines, $headchars characters (limit 12 lines, 1000 characters)"
  case "${vals[0]}" in review|build-review|rootcause-lane|finder|verifier|task|other) ;; *) [ -n "${vals[0]}" ] && d "unknown Kind: ${vals[0]}";; esac
  case "${vals[1]}" in done|partial|failed|blocked) ;; *) [ -n "${vals[1]}" ] && d "unknown Status: ${vals[1]}";; esac
  [ -n "${vals[4]}" ] && [[ ${vals[4]} =~ ^findings\ [0-9]+\ [^\ ]+\ questions\ [0-9]+\ [^\ ]+\ not\ checked\ [0-9]+$ ]] || { [ -n "${vals[4]}" ] && d "Counts is not 'findings <n> . questions <n> . not checked <n>': ${vals[4]}"; }
  [ -n "${vals[5]}" ] && ! [[ ${vals[5]} =~ ^(none|(S[1-5]|[FENQ][0-9]+)(,\ (S[1-5]|[FENQ][0-9]+))*)$ ]] && d "Read is not 'none' or ids like 'F3, S4' (no ranges, no prose): ${vals[5]}"
  phase=sec
}

while IFS= read -r line || [ -n "$line" ]; do
  line=${line%$'\r'}
  lineno=$((lineno+1)); bytes=$((bytes+${#line}+1))
  if (( bytes > 1048576 )); then toolong=1; break; fi
  if (( lineno == 1 )); then
    if [[ $line != "A-OUT v1" ]]; then echo "first line must be A-OUT v1"; exit 1; fi
    headlines=1; headchars=$((${#line}+1)); continue
  fi
  tl=${line#"${line%%[![:space:]]*}"}
  if [ "$phase" = sec ] && [[ $tl == '```'* ]]; then fence=$((1-fence)); [ "$cur" = 5 ] && s5lines=$((s5lines+1)); continue; fi
  if [ "$phase" = sec ] && [ "$fence" = 1 ]; then [ "$cur" = 5 ] && s5lines=$((s5lines+1)); continue; fi
  if [[ $line == '## '* ]] && [ "$cur" != 5 ]; then
    end_head
    n=0; for i in 1 2 3 4 5; do [[ $line == "## ${names[i]}" ]] && n=$i; done
    if (( n == 0 )); then d "unknown section: $line"; continue; fi
    (( n != cur + 1 )) && d "section out of order: ## ${names[n]} after ${names[cur]:-the head}"
    cur=$n; seen="$seen$n "; continue
  fi
  if [ "$phase" = head ]; then
    headlines=$((headlines+1)); headchars=$((headchars+${#line}+1))
    if [[ $line =~ ^(Kind|Status|Task|Answer|Counts|Read):\ ?(.*)$ ]]; then
      nm=${BASH_REMATCH[1]}; val=${BASH_REMATCH[2]}
      idx=0; for i in 0 1 2 3 4 5; do [ "${fields[i]}" = "$nm" ] && idx=$i; done
      if [ -n "${vals[idx]+x}" ]; then d "duplicate head field: $nm"
      else
        for ((i=fi_; i<idx; i++)); do d "missing head field: ${fields[i]}"; done
        (( idx < fi_ )) && d "head field out of order: $nm"
        vals[idx]=$val; fi_=$((idx+1)); answer_extra=0
      fi
    elif [[ $line == "  "* && ${vals[3]+x} && $fi_ == 4 ]]; then
      answer_extra=$((answer_extra+1)); (( answer_extra > 2 )) && d "Answer is longer than 3 lines"
    elif [[ -z ${line//[[:space:]]/} ]]; then :
    else d "unexpected head line: ${line:0:60}"; fi
    continue
  fi
  case $cur in
    0) ;;
    5) s5lines=$((s5lines+1));;
    *)
      if [[ -z ${line//[[:space:]]/} || $line == "none" || $line == "  "* ]]; then continue; fi
      if [[ $line =~ ^([FENQ])([0-9]+)\  ]]; then
        L=${BASH_REMATCH[1]}; N=$((10#${BASH_REMATCH[2]}))
        if [ "$L" != "${letters[cur]}" ]; then d "item $L$N does not belong in ${names[cur]}"; continue; fi
        if (( N <= last[cur] )); then d "item id out of order or duplicate: $L$N"; else last[$cur]=$N; fi
        ids="$ids$L$N "; [ "$L" = F ] && fcount=$((fcount+1))
      else d "unindented continuation, line $lineno: ${line:0:50}"; fi;;
  esac
done < "$f"

(( lineno == 0 )) && { echo "empty file"; exit 1; }
end_head
for i in 1 2 3 4 5; do [[ $seen != *" $i "* ]] && d "section missing: ${names[i]}"; done
if [ -n "${vals[5]}" ] && [[ ${vals[5]} =~ ^[SFENQ] ]]; then
  IFS=', ' read -r -a toks <<< "${vals[5]}"
  for tk in "${toks[@]}"; do [[ $tk =~ ^[FENQ][0-9]+$ ]] && [[ $ids != *" $tk "* ]] && d "Read names a missing item: $tk"; done
fi
(( fcount > 30 )) && d "S1 lists $fcount findings (at most 30: list the most severe and add an N item counting the rest)"
(( toolong )) && d "file over 1 MB"
(( lineno > 400 )) && d "report over 400 lines ($lineno)"
(( bytes > 40000 )) && d "report over 40,000 characters ($bytes)"
(( s5lines > 40 )) && d "S5 over 40 lines ($s5lines)"

n=${#defects[@]}
(( n == 0 )) && exit 0
c=0; for x in "${defects[@]}"; do c=$((c+1)); (( c > 8 )) && break; echo "$x"; done
(( n > 8 )) && echo "... and $((n-8)) more"
exit 1
