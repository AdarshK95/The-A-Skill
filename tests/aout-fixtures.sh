#!/bin/bash
# Checks hooks/aout-check.sh, the A-OUT v1 checker (templates/agent-output.md). Run: bash tests/aout-fixtures.sh
# Every defect fixture must fail with its message; the examples and the tolerant cases must pass. The last test runs this
# whole suite against a checker stub that always says "fits" and requires the suite to fail (the tests can fail).
here=$(cd "${0%/*}/.." && pwd)
check=${AOUT_CHECK:-$here/hooks/aout-check.sh}
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1  <- $2"; }

# the schema file's own examples
example() { awk -v n="$1" '$0=="<!-- example: " n " -->"{f=1;next} f&&/^```$/{c++; if(c==2){exit} next} f&&c==1{print}' "$here/templates/agent-output.md"; }
example report > "$tmp/ex-report.md"; example reply-file > "$tmp/ex-file.txt"; example reply-direct > "$tmp/ex-direct.txt"

# the report in parts, so a fixture can change one part
H='A-OUT v1
Kind: review
Status: done
Task: review a plan
Answer: one Major
Counts: findings 2 · questions 1 · not checked 1
Read: F1, S4
'
S1='## S1 Findings
F1 · Major · a claim · a.sh:1
  why it matters
F2 · Nit · another claim · a.sh:2'
S2='## S2 Evidence
E1 · F1 · read a.sh · lines 1-2'
S3='## S3 Not checked
N1 · the run · needs a session'
S4='## S4 Questions
Q1 · block? · yes or no · no'
S5='## S5 Notes
none'
compose() { printf '%s\n' "$1"; shift; local x; for x in "$@"; do printf '%s\n' "$x"; done; }

# fits <name> <file>: the checker prints nothing and exits 0
fits() { local o; o=$(bash "$check" --file "$2" 2>&1); local rc=$?; if [ $rc -eq 0 ] && [ -z "$o" ]; then ok "$1"; else bad "$1" "rc=$rc out=${o:0:100}"; fi; }
# defect <name> <file> <text>: exit 1 and the message holds the text
defect() { local o; o=$(bash "$check" --file "$2" 2>&1); local rc=$?; if [ $rc -eq 1 ] && [[ $o == *"$3"* ]]; then ok "$1"; else bad "$1" "rc=$rc out=${o:0:100}"; fi; }
# reply <name> <text> <expected output>
reply() { local o; o=$(printf '%b' "$2" | bash "$check" --reply 2>&1); if [[ $o == "$3"* ]]; then ok "$1"; else bad "$1" "got ${o:0:100}"; fi; }

# ---- the examples in the schema file
fits "example: the report" "$tmp/ex-report.md"
o=$(bash "$check" --reply < "$tmp/ex-file.txt"); [[ $o == "file C:/Users/me/.a-skill/runs/proj/16-03-review-ab12cd.md" ]] && ok "example: the file reply" || bad "example: the file reply" "$o"
o=$(bash "$check" --reply < "$tmp/ex-direct.txt"); [[ $o == direct ]] && ok "example: the direct reply" || bad "example: the direct reply" "$o"

# ---- the 30-findings rule of the schema (a report that lists more is a defect)
mk_findings() { local i; printf '## S1 Findings\n'; for ((i=1;i<=$1;i++)); do printf 'F%s · Nit · claim %s · a.sh:%s\n' "$i" "$i" "$i"; done; }
compose "$H" "$(mk_findings 30)" "$S2" "$S3" "$S4" "$S5" > "$tmp/f30.md"; fits "30 findings fit" "$tmp/f30.md"
compose "$H" "$(mk_findings 31)" "$S2" "$S3" "$S4" "$S5" > "$tmp/f31.md"; defect "31 findings are a defect" "$tmp/f31.md" "at most 30"

# ---- cases that must pass
compose "$H" "$S1" "$S2" "$S3" "$S4" "$S5" > "$tmp/good.md"; fits "a plain report" "$tmp/good.md"
sed 's/^Read: .*/Read: none/' "$tmp/good.md" > "$tmp/r-none.md"; fits "Read: none" "$tmp/r-none.md"
sed 's/^Read: .*/Read: S1, F2, Q1/' "$tmp/good.md" > "$tmp/r-mix.md"; fits "Read: S1, F2, Q1" "$tmp/r-mix.md"
compose "$(printf '%s' "$H" | sed 's/^Status: done/Status: blocked/; s/^Read: .*/Read: Q1/')" '## S1 Findings
none' '## S2 Evidence
none' '## S3 Not checked
N1 · the file · could not find it' '## S4 Questions
Q1 · where is the file? · ask the user · ask' "$S5" > "$tmp/blocked.md"; fits "a question-only report (Status: blocked)" "$tmp/blocked.md"
compose "$H" '## S1 Findings
F1 · Major · a claim · a.sh:1
  ```
## not a heading
unindented code
  ```
F2 · Nit · another claim · a.sh:2' "$S2" "$S3" "$S4" '## S5 Notes
free text
## a heading-looking line in notes
more text' > "$tmp/fence.md"; fits "fenced code and S5 free text are not checked" "$tmp/fence.md"
sed 's/$/\r/' "$tmp/good.md" > "$tmp/crlf.md"; fits "CRLF line ends" "$tmp/crlf.md"
compose "$H" "$S1" "$S2" "$S3" "$S4" '## S5 Notes
none' > /dev/null
printf 'A-OUT v1\nKind: task\nStatus: done\nTask: t\nAnswer: a\n  b\n  c\nCounts: findings 0 · questions 0 · not checked 0\nRead: none\n\n## S1 Findings\nnone\n## S2 Evidence\nnone\n## S3 Not checked\nnone\n## S4 Questions\nnone\n## S5 Notes\nnone\n' > "$tmp/empty-sections.md"; fits "every section 'none', Answer on three lines" "$tmp/empty-sections.md"

# ---- defects
printf '' > "$tmp/empty.md"; defect "empty file" "$tmp/empty.md" "empty file"
printf 'hello, here is my answer\n' > "$tmp/other.md"; defect "another shape entirely" "$tmp/other.md" "first line must be A-OUT v1"
defect "a missing file" "$tmp/nope.md" "report file missing"
grep -v '^Task:' "$tmp/good.md" > "$tmp/d1.md"; defect "missing head field" "$tmp/d1.md" "missing head field: Task"
sed 's/^Counts:/Owner: me\nCounts:/' "$tmp/good.md" > "$tmp/d2.md"; defect "extra head field" "$tmp/d2.md" "unexpected head line: Owner"
sed 's/^Kind: review/Kind: essay/' "$tmp/good.md" > "$tmp/d3.md"; defect "unknown Kind" "$tmp/d3.md" "unknown Kind: essay"
sed 's/^Status: done/Status: great/' "$tmp/good.md" > "$tmp/d3b.md"; defect "unknown Status" "$tmp/d3b.md" "unknown Status: great"
sed 's/^Read: .*/Read: F1-F2/' "$tmp/good.md" > "$tmp/d4.md"; defect "Read with a range" "$tmp/d4.md" "Read is not"
sed 's/^Read: .*/Read: the major ones/' "$tmp/good.md" > "$tmp/d5.md"; defect "Read with prose" "$tmp/d5.md" "Read is not"
sed 's/^Read: .*/Read: F9/' "$tmp/good.md" > "$tmp/d6.md"; defect "Read naming a missing item" "$tmp/d6.md" "Read names a missing item: F9"
sed 's/^Counts: .*/Counts: lots/' "$tmp/good.md" > "$tmp/d6b.md"; defect "Counts in another form" "$tmp/d6b.md" "Counts is not"
long=$(printf 'x%.0s' $(seq 1 1100)); sed "s/^Task: .*/Task: $long/" "$tmp/good.md" > "$tmp/d7.md"; defect "head too long" "$tmp/d7.md" "head too long"
compose "$H" "$S1" "$S2" "$S4" "$S5" > "$tmp/d8.md"; defect "section missing" "$tmp/d8.md" "section missing: S3 Not checked"
compose "$H" "$S1" "$S2" "$S3" '## S6 Extra
x' "$S4" "$S5" > "$tmp/d9.md"; defect "unknown section" "$tmp/d9.md" "unknown section: ## S6 Extra"
compose "$H" "$S1" "$S3" "$S2" "$S4" "$S5" > "$tmp/d10.md"; defect "section out of order" "$tmp/d10.md" "section out of order"
compose "$H" '## S1 Findings
F1 · Major · a claim · a.sh:1
F1 · Nit · same id · a.sh:2' "$S2" "$S3" "$S4" "$S5" > "$tmp/d11.md"; defect "duplicate item id" "$tmp/d11.md" "item id out of order or duplicate: F1"
compose "$H" '## S1 Findings
F1 · Major · a claim · a.sh:1
this line is not indented
F2 · Nit · another · a.sh:2' "$S2" "$S3" "$S4" "$S5" > "$tmp/d12.md"; defect "unindented continuation" "$tmp/d12.md" "unindented continuation"
compose "$H" '## S1 Findings
E1 · Major · wrong letter · a.sh:1' "$S2" "$S3" "$S4" "$S5" > "$tmp/d13.md"; defect "an E item in S1" "$tmp/d13.md" "does not belong in S1 Findings"
{ compose "$H" '## S1 Findings
F1 · Major · a claim · a.sh:1'; for i in $(seq 1 420); do echo "  line $i"; done; compose "$S2" "$S3" "$S4" "$S5"; } > "$tmp/d14.md"; defect "report over 400 lines" "$tmp/d14.md" "report over 400 lines"
{ compose "$H" "$S1" "$S2" "$S3" "$S4" '## S5 Notes'; for i in $(seq 1 45); do echo "note $i"; done; } > "$tmp/d15.md"; defect "S5 over 40 lines" "$tmp/d15.md" "S5 over 40 lines"
y150=$(printf 'y%.0s' $(seq 1 150))
{ compose "$H" "$S1" "$S2" "$S3" "$S4" '## S5 Notes'; for i in $(seq 1 300); do echo "$y150"; done; } > "$tmp/d16.md"; defect "report over 40,000 characters" "$tmp/d16.md" "over 40,000 characters"
sed 's/^Status: done/Status: done\nStatus: partial/' "$tmp/good.md" > "$tmp/d17.md"; defect "duplicate head field" "$tmp/d17.md" "duplicate head field: Status"

# ---- reply classification
reply "reply: one A-OUT-FILE line" 'A-OUT-FILE: D:/x/y.md\n' 'file D:/x/y.md'
reply "reply: one A-OUT-FILE line, CRLF and spaces" 'A-OUT-FILE: D:/x/y.md\r\n  \r\n' 'file D:/x/y.md'
reply "reply: A-OUT-DIRECT and an answer" 'A-OUT-DIRECT\nthe answer is 4\n' 'direct'
reply "reply: a report dumped as text" 'A-OUT v1\nKind: review\nStatus: done\n' 'broken the report is in the reply'
reply "reply: text before the marker" 'Done. Saved it.\nA-OUT-FILE: D:/x/y.md\n' 'broken the reply must be exactly one line'
reply "reply: marker with text around it" 'Saved as A-OUT-FILE: D:/x/y.md thanks' 'broken the reply must be exactly one line'
reply "reply: a plain answer (another plugin's helper)" 'The largest file is a.sh.\n' 'none'
reply "reply: empty" '' 'none'
reply "reply: a stub of the hand-back path" '' 'none'

# ---- the suite must fail against a checker that always says "fits"
if [ -z "$AOUT_META" ]; then
  printf '#!/bin/bash\nexit 0\n' > "$tmp/stub.sh"
  AOUT_META=1 AOUT_CHECK="$tmp/stub.sh" bash "$0" > "$tmp/stub.out" 2>&1; rc=$?
  nf=$(grep -c '^FAIL' "$tmp/stub.out")
  if [ $rc -ne 0 ] && [ "$nf" -ge 20 ]; then ok "the suite fails against a checker that always says fits ($nf cases)"; else bad "the suite fails against a stub" "rc=$rc failures=$nf"; fi
fi

# ---- the hooks and their failsafes (tests/aout-hooks-fixtures.sh)
if [ -z "$AOUT_META" ]; then
  bash "$here/tests/aout-hooks-fixtures.sh" > "$tmp/hooks.out" 2>&1; rc=$?
  cat "$tmp/hooks.out"
  [ $rc -eq 0 ] && ok "the A-OUT hooks and failsafes (tests/aout-hooks-fixtures.sh)" || bad "the A-OUT hooks and failsafes" "see above"
fi

printf '\n%s passed, %s failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
