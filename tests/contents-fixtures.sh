#!/bin/bash
# Checks hooks/contents.sh (the contents block generator) and, as the items are built, the contents hooks.
# Run: bash tests/contents-fixtures.sh
here=$(cd "${0%/*}/.." && pwd)
export CLAUDE_PLUGIN_ROOT="$here"
unset CLAUDE_CODE_EXECPATH   # a test must never reach the real model: only the stub program is used
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
export CLAUDE_CONFIG_DIR="$tmp/cfg"; mkdir -p "$CLAUDE_CONFIG_DIR"
pass=0; fail=0
ok() { pass=$((pass+1)); printf 'ok    %s\n' "$1"; }
bad() { fail=$((fail+1)); printf 'FAIL  %s\n' "$1  <- $2"; }
. "$here/hooks/contents.sh"

# a project: code_scope src, big.py; not_targets src/gen (with a parenthetical, as .a/project.md writes it)
p="$tmp/proj"; mkdir -p "$p/.a" "$p/src/gen" "$p/src/node_modules" "$p/other" "$p/src/with space"
printf 'name: t\ndocs: _docs\ncode_scope: src, big.py\nnot_targets: src/gen (generated)\ncheck: true\n' > "$p/.a/project.md"
cd "$p"

# fixture files ------------------------------------------------------------------------------------------------------
fill() { local i; for ((i = 0; i < $1; i++)); do printf '# filler %d\n' "$i"; done; }
mkpy() { # <file> <eol> : shebang, coding line, docstring, defs and a class with methods, then filler (150 lines)
  { printf '#!/usr/bin/env python3\n# -*- coding: utf-8 -*-\n"""doc"""\nimport os\n\ndef create_app():\n    pass\n\nclass Users:\n    def a(self):\n        pass\n\n    async def b(self):\n        pass\n\n    class Inner:\n        pass\n\ndef helper(x):\n    return x\n'; fill 130; } > "$1"
  [ "$2" = crlf ] && { sed -i 's/$/\r/' "$1"; }
}
mkts() { { printf "import x from 'y';\nexport function main() {\n  return 1;\n}\nexport const arrow = async (a) => {\n  return a;\n};\nexport class Svc {\n  constructor() {}\n  public async load(id) {\n    return foo(id);\n  }\n  static make() { return 1; }\n  handler = (e) => { return e; };\n}\ninterface Foo {\n  a: number;\n}\ntype Bar = { a: number };\n"; for ((i=0;i<130;i++)); do printf '// filler %d\n' "$i"; done; } > "$1"; }
mkcs() { { printf 'using System;\r\nnamespace N\r\n{\r\n    public class Foo\r\n    {\r\n        public Foo(int a) { }\r\n        public static void Main(string[] args)\r\n        {\r\n            var x = new Bar();\r\n        }\r\n        private async Task<int> Load<T>(T x) { return 1; }\r\n        public int Prop { get; set; }\r\n    }\r\n    internal interface IBar { }\r\n}\r\n'; for ((i=0;i<130;i++)); do printf '// filler %d\r\n' "$i"; done; } > "$1"; }

names() { cx_run names "$1" | tr '\n' ' '; }
st() { cx_run "$1" "$2" >/dev/null 2>&1; echo $?; }
run() { cx_run "$1" "$2" "${3:-}" >"$tmp/out" 2>&1; RC=$?; OUT=$CX_MSG; }

# 2.1 step 1: the finder, per language ---------------------------------------------------------------------------------
mkpy src/m.py lf; mkts src/a.ts; mkcs src/c.cs
[ "$(names src/m.py)" = "0 create_app 0 Users 1 a 1 b 1 Inner 0 helper " ] && ok "finder: python (functions, a class and its methods, nested class)" || bad "finder python" "$(names src/m.py)"
[ "$(names src/a.ts)" = "0 main 0 arrow 0 Svc 1 constructor 1 load 1 make 1 handler 0 Foo 0 Bar " ] && ok "finder: typescript (function, arrow const, class members, interface, type)" || bad "finder ts" "$(names src/a.ts)"
[ "$(names src/c.cs)" = "0 Foo 1 Foo 1 Main 1 Load 0 IBar " ] && ok "finder: c# (class, constructor, methods, interface; a statement is not a definition)" || bad "finder cs" "$(names src/c.cs)"
cp src/a.ts src/a.js; cp src/a.ts src/a.tsx; cp src/a.ts src/a.jsx; cp src/a.ts src/a.mjs
n=0; for e in js tsx jsx mjs; do [ "$(names src/a.$e)" = "$(names src/a.ts)" ] && n=$((n+1)); done
[ "$n" = 4 ] && ok "finder: .js .tsx .jsx .mjs read as typescript/javascript" || bad "finder extensions" "$n of 4"
rm -f src/a.js src/a.tsx src/a.jsx src/a.mjs

# 2.1 steps 2 and 5: the block, idempotence, and the text outside it ---------------------------------------------------
roundtrip() { # <label> <file>: write, second write changes nothing, strip restores the original bytes
  local f=$2 label=$1 before t1 t2
  cp "$f" "$f.orig"
  run write "$f"; [ $RC = 0 ] && [[ $OUT == written:* ]] || { bad "$label: write" "rc=$RC $OUT"; return; }
  t1=$(stat -c %Y "$f"); cp "$f" "$f.w1"; sleep 1.1
  run write "$f"; t2=$(stat -c %Y "$f")
  [ $RC = 0 ] && [[ $OUT == fresh:* ]] && cmp -s "$f" "$f.w1" && [ "$t1" = "$t2" ] && ok "$label: a second write changes nothing (bytes and modified time)" || bad "$label: second write" "rc=$RC $OUT t1=$t1 t2=$t2"
  run strip "$f"
  cmp -s "$f" "$f.orig" && ok "$label: strip restores the original bytes" || bad "$label: strip" "differs"
}
roundtrip "python (shebang, coding line)" src/m.py
run write src/m.py; l1=$(sed -n 1p src/m.py); l2=$(sed -n 2p src/m.py); l3=$(sed -n 3p src/m.py)
[ "$l1" = '#!/usr/bin/env python3' ] && [ "$l2" = '# -*- coding: utf-8 -*-' ] && [[ $l3 == '# >>> A-SKILL-CONTENTS v1: '* ]] && ok "block goes after the shebang and the encoding line" || bad "placement" "$l1 | $l2 | $l3"
run strip src/m.py
roundtrip "typescript" src/a.ts
roundtrip "c# with CRLF line ends" src/c.cs
mkpy src/crlf.py crlf; roundtrip "python with CRLF" src/crlf.py
{ printf '\xef\xbb\xbf'; cat src/a.ts; } > src/bom.ts; roundtrip "typescript with a BOM" src/bom.ts
head -c 3 src/bom.ts | od -An -tx1 | grep -q 'ef bb bf' && ok "BOM kept at the very start" || bad "BOM" "lost"
mkts src/nonl.ts; printf '// last line without a newline' >> src/nonl.ts; roundtrip "no newline at the end" src/nonl.ts
mkpy src/m.py lf
run write src/m.py; run write src/m.py
c=$(grep -c '>>> A-SKILL-CONTENTS' src/m.py); [ "$c" = 1 ] && ok "one block after two writes" || bad "one block" "$c"
run strip src/m.py

# 2.1 step 3: a corrupting write is rejected and the file is untouched ------------------------------------------------
mkts src/x.ts; cp src/x.ts src/x.ts.orig
CONTENTS_INJECT=drop-byte run write src/x.ts
[ $RC = 3 ] && [[ $OUT == error:* ]] && cmp -s src/x.ts src/x.ts.orig && ok "a corrupting write is rejected and the original stays byte for byte" || bad "corrupting write" "rc=$RC $OUT"
ls src | grep -q '\.tmp\|a-skill-cx' && bad "no stray temporary file" "$(ls src)" || ok "no temporary file left beside the source"

# 2.1 step 4: skips, each with its reason, file untouched --------------------------------------------------------------
skip() { # <label> <file> <reason>
  local before; before=$(cksum < "$2"); run write "$2"
  [ $RC = 2 ] && [ "$OUT" = "n/a: $3" ] && [ "$(cksum < "$2")" = "$before" ] && ok "skip: $1" || bad "skip $1" "rc=$RC '$OUT' (wanted n/a: $3)"
}
cp src/x.ts.orig src/x.txt; skip "unsupported language (.txt)" src/x.txt "unsupported language"
{ cat src/x.ts.orig; printf '\000\001'; } > src/bin.ts; skip "binary (a NUL byte)" src/bin.ts "binary"
{ cat src/x.ts.orig; printf '// caf\xe9\n'; } > src/latin.ts; skip "not UTF-8" src/latin.ts "not UTF-8"
{ cat src/x.ts.orig; head -c 1100000 /dev/zero | tr '\0' 'a'; echo; } > src/huge.ts; skip "over 1 MB" src/huge.ts "over 1 MB"
cp src/x.ts.orig other/o.ts; skip "outside code_scope" other/o.ts "outside code_scope"
cp src/x.ts.orig src/gen/g.ts; skip "in not_targets" src/gen/g.ts "in not_targets"
cp src/x.ts.orig src/node_modules/n.ts; skip "in node_modules" src/node_modules/n.ts "in node_modules"
printf 'const a = 1;\nfunction f() {}\n' > src/small.ts; skip "100 lines or fewer" src/small.ts "100 lines or fewer"
cp src/x.ts.orig "src/with space/sp.ts"; run write "src/with space/sp.ts"; [[ $OUT == written:* ]] && ok "a path with spaces is written" || bad "spaces" "$OUT"
mkdir -p "$tmp/noproj"; cp src/x.ts.orig "$tmp/noproj/x.ts"; skip "no .a/project.md (no code_scope)" "$tmp/noproj/x.ts" "no code_scope"
mkdir -p "$tmp/p2/.a" "$tmp/p2/src"; printf 'name: t\ncode_scope: <folders>\n' > "$tmp/p2/.a/project.md"; cp src/x.ts.orig "$tmp/p2/src/x.ts"; skip "code_scope not set (template placeholder)" "$tmp/p2/src/x.ts" "no code_scope"
mkdir -p "$CLAUDE_CONFIG_DIR/a-skill/learning"; : > "$CLAUDE_CONFIG_DIR/a-skill/learning/contents-off"
skip "the contents-off switch is present" src/x.ts "contents switched off"; rm -f "$CLAUDE_CONFIG_DIR/a-skill/learning/contents-off"
ln -s "$p/other/o.ts" src/link.ts 2>/dev/null
if [ -L src/link.ts ]; then skip "a symlink (to a file outside code_scope)" src/link.ts "symlink"; else ok "skip: symlink (not creatable on this system; checked where it is)"; fi
rm -f src/link.ts

# 2.1 step 5: malformed blocks and marker text that is user code -------------------------------------------------------
mkts src/b.ts; run write src/b.ts; cp src/b.ts src/b.ts.blk
# hand-edited line inside the block: regenerated, one block
sed -i '4s/.*/\/\/ hand edited line!/' src/b.ts; run write src/b.ts
c=$(grep -c '>>> A-SKILL-CONTENTS' src/b.ts); h=$(grep -c 'hand edited' src/b.ts)
[ $RC = 0 ] && [ "$c" = 1 ] && [ "$h" = 0 ] && ok "a hand-edited line inside the block: block regenerated, one block" || bad "hand-edited" "rc=$RC blocks=$c leftover=$h"
# start marker without an end marker, user code directly below: only the grammar lines go, the code stays
run strip src/b.ts
{ printf '// >>> A-SKILL-CONTENTS v1: definitions in this file. Find one by searching for its name; if it is missing, search the file. Generated, do not edit.\n// updated: 2026-12-03 13:05 | defs: 1 | sig: 00000000 | by: script\n// main\nconst keep = 1;\nfunction userCode() {}\n'; sed -n 2,200p src/x.ts.orig; } > src/nend.ts
cp src/nend.ts src/nend.ts.in; run write src/nend.ts
{ grep -c 'const keep = 1;' src/nend.ts; grep -c 'function userCode() {}' src/nend.ts; grep -c '>>> A-SKILL-CONTENTS' src/nend.ts; } | tr '\n' ' ' > "$tmp/c3"
[ "$(cat "$tmp/c3")" = "1 1 1 " ] && ok "a start marker with no end marker: user code below it stays, one block results" || bad "no end marker" "$(cat "$tmp/c3") rc=$RC $OUT"
run strip src/nend.ts; cmp -s <(sed -n '4,$p' src/nend.ts.in) src/nend.ts && ok "strip then leaves exactly the user lines" || bad "no end marker strip" "differs"
# marker text deeper in the file (a string, a test of this feature) is never touched
mkts src/s.ts; printf 'const t = `\n// >>> A-SKILL-CONTENTS v1: fake\n// <<< A-SKILL-CONTENTS\n`;\n' >> src/s.ts; cp src/s.ts src/s.ts.orig
run write src/s.ts; r1=$RC; run write src/s.ts; run strip src/s.ts
cmp -s src/s.ts src/s.ts.orig && [ $r1 = 0 ] && ok "marker text after line $CX_FIND_WINDOW stays byte-identical through write, rewrite and strip" || bad "marker in a string" "rc=$r1"
# a line inserted above the block does not orphan it
mkts src/i.ts; run write src/i.ts; { printf "import z from 'z';\n"; cat src/i.ts; } > src/i2.ts; mv src/i2.ts src/i.ts
sed -i '/^function main/d' src/i.ts; printf 'export function newone() {}\n' >> src/i.ts
run write src/i.ts; c=$(grep -c '>>> A-SKILL-CONTENTS' src/i.ts)
[ $RC = 0 ] && [ "$c" = 1 ] && grep -q 'newone' src/i.ts && ok "a line inserted above the block: still one block, refreshed in place" || bad "insert above" "rc=$RC blocks=$c"
# a second block far below is left alone, with a note
mkts src/d.ts; run write src/d.ts; { cat src/d.ts; printf '// >>> A-SKILL-CONTENTS v1: second\n// <<< A-SKILL-CONTENTS\n'; } > src/d2.ts; mv src/d2.ts src/d.ts
run write src/d.ts; [ "$CX_NOTE" != "" ] && [[ $CX_NOTE == "note: a second contents block at line "* ]] && ok "a second block below the window is left alone, with a note" || bad "second block" "note='$CX_NOTE'"

# 2.1 step 6: the bulk command ----------------------------------------------------------------------------------------
rm -rf src other; mkdir -p src/gen src/node_modules other
mkpy src/a.py lf; mkts src/b.ts; mkcs src/c.cs; printf 'const a = 1;\n' > src/tiny.ts; mkts src/gen/g.ts; mkts src/node_modules/n.ts; mkts other/o.ts; printf 'text' > src/notes.txt
: > "$tmp/o1"; bash "$here/hooks/contents.sh" all "$p" > "$tmp/o1"; o=$(cat "$tmp/o1")
[[ $o == "contents written: 3 files, skipped: "* ]] && ok "bulk: 3 files written, others skipped ($o)" || bad "bulk first run" "$o"
bash "$here/hooks/contents.sh" all "$p" > "$tmp/o2"; o=$(cat "$tmp/o2")
[[ $o == "contents written: 0 files, skipped: "* ]] && ok "bulk: a second run writes 0 files" || bad "bulk second run" "$o"
grep -q 'A-SKILL-CONTENTS' other/o.ts src/gen/g.ts src/node_modules/n.ts 2>/dev/null && bad "bulk walls" "a block went outside the walls" || ok "bulk: nothing written in other/, not_targets or node_modules"
bash "$here/hooks/contents.sh" strip all > "$tmp/o3" 2>&1; (cd "$p"; bash "$here/hooks/contents.sh" strip all) > "$tmp/o3"; c=$(grep -rl 'A-SKILL-CONTENTS' src | wc -l)
[ "$c" = 0 ] && ok "strip all removes every block" || bad "strip all" "$c files still have one"

# 2.2: the Stop and Read hooks ----------------------------------------------------------------------------------------
export CX_STATE_DIR="$tmp/st"; mkdir -p "$CX_STATE_DIR"; cx_state=$CX_STATE_DIR
stop() { printf '{"session_id":"%s"}' "$1" | bash "$here/hooks/contents-stop.sh"; }
rd() { printf '{"session_id":"%s","cwd":"%s","tool_name":"Read","tool_input":{"file_path":"%s"}}' "$1" "$2" "$3" | bash "$here/hooks/contents-read.sh"; }
msg() { local o=${1#*systemMessage\":\"}; printf '%s' "${o%\"\}}"; }
rm -rf src other; mkdir -p src other
mkpy src/a.py lf; mkts src/b.ts; mkcs src/c.cs; printf 'const a = 1;\n' > src/tiny.ts; mkts src/pre.ts; run write src/pre.ts
printf '%s\n' "$p/src/a.py" "$p/src/b.ts" "$p/src/pre.ts" "$p/src/tiny.ts" > "$cx_state/a-skill-files-s1"
o=$(stop s1)
[ "$(msg "$o")" = "The A Skill: contents updated: src/a.py (+6), src/b.ts (+9)" ] && ok "Stop: updates exactly the files that needed it, and says so in one line" || bad "stop line" "$o"
grep -q '>>> A-SKILL-CONTENTS' src/a.py && grep -q '>>> A-SKILL-CONTENTS' src/b.ts && ! grep -q 'A-SKILL-CONTENTS' src/tiny.ts && ok "Stop: blocks written in the 100+ line files, none in the small one" || bad "stop files" "see files"
o=$(stop s1); [ -z "$o" ] && ok "Stop: a second Stop with nothing changed prints nothing" || bad "stop again" "$o"
# a Windows-style stored path (JSON text, doubled backslashes), as monitor.sh stores it
mkpy src/w.py lf; w=$(cygpath -w "$p/src/w.py" 2>/dev/null)
if [ -n "$w" ]; then
  printf '%s\n' "${w//\\/\\\\}" > "$cx_state/a-skill-files-s2"; o=$(stop s2)
  [[ $(msg "$o") == "The A Skill: contents updated: "*"w.py (+6)" ]] && grep -q '>>> A-SKILL-CONTENTS' src/w.py && ok "Stop: a Windows-style stored path (doubled backslashes) is found and written" || bad "windows path" "$o"
else ok "Stop: Windows-style path (no cygpath here; the POSIX form is exercised above)"; fi
# a path that still holds a backslash after the pairs are turned into / is skipped, never guessed
printf '%s\n' 'C:\\x\\caf\u00e9.py' > "$cx_state/a-skill-files-s2b"; o=$(stop s2b); [ -z "$o" ] && ok "Stop: a path with a JSON escape (\\u00e9) is skipped silently" || bad "escaped path" "$o"
# a failure: the line, the file untouched, listed as stale; fixed once the file changes
mkts src/x.ts; cp src/x.ts src/x.ts.orig; printf '%s\n' "$p/src/x.ts" > "$cx_state/a-skill-files-s3"
o=$(CONTENTS_INJECT=drop-byte stop s3)
[ "$(msg "$o")" = "The A Skill: contents not updated: src/x.ts (text outside the block would change; the file was left as it was); the agent will use search" ] && cmp -s src/x.ts src/x.ts.orig && ok "Stop: an invariant failure shows a line and leaves the file byte for byte" || bad "stop failure" "$o"
grep -qxF "$p/src/x.ts" "$cx_state/a-skill-contents-stale-s3" && ok "Stop: the failed file is on the stale list" || bad "stale list" "missing"
o=$(stop s3); [ -z "$o" ] && ok "Stop: the same failure is not shown again while the file is unchanged" || bad "failure repeated" "$o"
# the Read hook: a stale-listed file gets the line before anything else
o=$(rd s3 "$p" "$p/src/x.ts"); [[ $o == *'"hookEventName":"PreToolUse"'*'search the file normally'* ]] && ok "Read: a file on the stale list gets the use-search line" || bad "read stale" "$o"
touch -d '+5 seconds' src/x.ts; o=$(stop s3)
[[ $(msg "$o") == "The A Skill: contents updated: src/x.ts (+9)" ]] && ! grep -qxF "$p/src/x.ts" "$cx_state/a-skill-contents-stale-s3" && ok "Stop: after the file changes it is retried, written, and taken off the stale list" || bad "retry" "$o"
# Read: fresh prints nothing; stale is refreshed before the read; no block is left alone; relative path
o=$(rd s1 "$p" "$p/src/a.py"); [ -z "$o" ] && ok "Read: a fresh block prints nothing" || bad "read fresh" "$o"
sed -i 's/^def helper(x):/def helper_two(x):/' src/a.py; touch -d '+5 seconds' src/a.py
o=$(rd s1 "$p" "$p/src/a.py"); [ -z "$o" ] && grep -q '^# helper_two' src/a.py && ok "Read: a stale block is refreshed before the read returns" || bad "read stale refresh" "$o"
o=$(rd s1 "$p" "$p/src/c.cs"); [ -z "$o" ] && ! grep -q 'A-SKILL-CONTENTS' src/c.cs && ok "Read: a file with no block is left alone" || bad "read no block" "$o"
sed -i 's/^def helper_two(x):/def helper_three(x):/' src/a.py; touch -d '+9 seconds' src/a.py
o=$(rd s1 "$p/src" "a.py"); [ -z "$o" ] && grep -q '^# helper_three' src/a.py && ok "Read: a relative path is resolved against the working folder" || bad "read relative" "$o"
o=$(rd s1 "$p" "$p/notes.txt"); [ -z "$o" ] && ok "Read: an unsupported file is ignored" || bad "read txt" "$o"
# the learning-run gate: nothing is rewritten and nothing printed while A_SKILL_LEARNING is set
sed -i 's/^def helper_three(x):/def helper_four(x):/' src/a.py; touch -d '+14 seconds' src/a.py; cp src/a.py src/a.py.gate
o1=$(A_SKILL_LEARNING=1 rd s1 "$p" "$p/src/a.py"); printf '%s\n' "$p/src/a.py" > "$cx_state/a-skill-files-s4"; o2=$(A_SKILL_LEARNING=1 stop s4)
[ -z "$o1$o2" ] && cmp -s src/a.py src/a.py.gate && ok "with A_SKILL_LEARNING set, a stale block stays untouched and nothing is printed (both hooks)" || bad "learning gate" "$o1$o2"

# timing: the fast path starts no program (the budgets are the plan's)
mkts src/t0.ts; for ((i=0;i<1960;i++)); do printf '// more %d\n' "$i"; done >> src/t0.ts
for i in 1 2 3 4 5; do cp src/t0.ts src/t$i.ts; done
for i in 1 2 3 4 5; do run write src/t$i.ts; done
printf '%s\n' "$p"/src/t[1-5].ts > "$cx_state/a-skill-files-s5"; stop s5 >/dev/null
for i in 1 2 3 4 5; do rd s5 "$p" "$p/src/t$i.ts" >/dev/null; done
# every call is its own hook process (input from a file, as Claude Code feeds it); the cost is counted beyond a bare shell
# start-up on this machine, so the check measures the hook and not the computer (the plan's 2 s for 20 calls = 100 ms each)
b0=$EPOCHREALTIME; for ((i=0;i<5;i++)); do bash -c ':'; done; b1=$EPOCHREALTIME; base=$(( (${b1/./} - ${b0/./}) / 5000 ))
for i in 1 2 3 4 5; do printf '{"session_id":"s5","cwd":"%s","tool_name":"Read","tool_input":{"file_path":"%s"}}' "$p" "$p/src/t$i.ts" > "$tmp/rd$i.json"; done
t0=$EPOCHREALTIME; for ((i=0;i<20;i++)); do bash "$here/hooks/contents-read.sh" < "$tmp/rd$((i%5+1)).json" >/dev/null; done; t1=$EPOCHREALTIME
per=$(( (${t1/./} - ${t0/./}) / 20000 ))
[ $((per - base)) -lt 100 ] && ok "timing: a Read of a fresh 2000-line file costs $((per - base)) ms beyond a ${base} ms shell start (budget 100 ms each, 20 calls)" || bad "read timing" "$((per - base)) ms beyond a ${base} ms shell start, per call (budget 100 ms)"
printf '{"session_id":"s5"}' > "$tmp/st.json"
t0=$EPOCHREALTIME; bash "$here/hooks/contents-stop.sh" < "$tmp/st.json" >/dev/null; t1=$EPOCHREALTIME
ms=$(( (${t1/./} - ${t0/./}) / 1000 ))
[ $((ms - base)) -lt 1000 ] && ok "timing: the end-of-turn check of 5 edited files took $((ms - base)) ms beyond shell start-up (budget 1000 ms)" || bad "stop timing" "$((ms - base)) ms beyond a ${base} ms shell start (budget 1000 ms)"

# 2.3: the cheap-model repair, with a stub program in place of the model -----------------------------------------------
ld="$CLAUDE_CONFIG_DIR/a-skill/learning"; mkdir -p "$ld"
cat > "$tmp/stubclaude" <<'STUB'
#!/bin/bash
# stands in for the Claude Code program: prints the answer file, and records that it was called (and with which tools)
printf '%s\n' "$*" >> "${STUB_LOG:-/dev/null}"
[ -n "$A_SKILL_LEARNING" ] && printf 'learning-flag\n' >> "${STUB_LOG:-/dev/null}"
cat "$STUB_ANSWER"; exit "${STUB_RC:-0}"
STUB
printf '%s' "$tmp/stubclaude" > "$ld/claude-path"
export STUB_LOG="$tmp/stub.log" STUB_ANSWER="$tmp/answer.json"
BS='\n'    # the two characters backslash and n, as JSON writes a line break
ans() { printf '{"type":"result","result":"%s","total_cost_usd":0.0012}' "$1" > "$STUB_ANSWER"; }
mknosyn() { local i; for ((i=1;i<=$2;i++)); do printf 'n%d = lambda x: x + %d\n' "$i" "$i"; done > "$1"; }   # no def or class: the finder lists nothing
rstop() { printf '%s\n' "$p/$2" > "$cx_state/a-skill-files-$1"; stop "$1"; }
mknosyn src/n1.py 120; : > "$STUB_LOG"
ans "n3${BS}n1${BS}"; o=$(rstop r1 src/n1.py)
[ "$(msg "$o")" = "The A Skill: contents updated: src/n1.py (by model, defs 2, cost "'$'"0.0012)" ] && ok "repair: a good answer writes the block, marked by model" || bad "repair good" "$o"
[ "$(sed -n '1p;3,4p' src/n1.py | tr '\n' '|')" = '# >>> A-SKILL-CONTENTS v1: definitions in this file. Find one by searching for its name; if it is missing, search the file. Generated, do not edit.|# n1|# n3|' ] && sed -n 2p src/n1.py | grep -q 'by: model$' && ok "repair: names sorted by first appearance (n1 before n3), the block line says by: model" || bad "repair block" "$(sed -n 1,5p src/n1.py)"
grep -q -- '--allowedTools Read ' "$STUB_LOG" && grep -q 'learning-flag' "$STUB_LOG" && ok "repair: the model gets the Read tool only, and the call carries A_SKILL_LEARNING" || bad "repair call shape" "$(cat "$STUB_LOG")"
run check src/n1.py; [ $RC = 0 ] && [[ $OUT == fresh:* ]] && ok "repair: a model-made block stays fresh while its names are in the file" || bad "model block fresh" "rc=$RC $OUT"
sed -i 's/^n3 = /m3 = /' src/n1.py; run check src/n1.py; [ $RC = 1 ] && ok "repair: a name that left the file makes the model-made block stale" || bad "model block stale" "rc=$RC $OUT"
RN=1
reject() { # <label> <answer text> <wanted reason>
  mknosyn "src/r$RN.py" 120; ans "$2"; o=$(rstop "rr$RN" "src/r$RN.py")
  [ "$(msg "$o")" = "The A Skill: contents not updated: src/r$RN.py ($3); the agent will use search" ] && ! grep -q 'A-SKILL-CONTENTS' "src/r$RN.py" && ok "repair rejected: $1" || bad "repair $1" "$o"
  RN=$((RN+1))
}
reject "prose instead of names" "Here are the names:${BS}n1" "model names rejected: a line is not a plain identifier"
reject "a name that is not in the file" "n1${BS}zzz" "model names rejected: name zzz is not in the file"
reject "a duplicate name" "n1${BS}n2${BS}n1" "model names rejected: a duplicate name"
mknosyn src/big500.py 600; names500=""; for ((i=1;i<=500;i++)); do names500+="n$i${BS}"; done
ans "$names500"; o=$(rstop rbig src/big500.py)
[ "$(msg "$o")" = "The A Skill: contents not updated: src/big500.py (model names rejected: more than 200 names); the agent will use search" ] && ok "repair rejected: 500 names" || bad "repair 500 names" "$o"
# limits: too large, one attempt per file, three a session, no program, a model that fails
for ((i=1;i<=1500;i++)); do printf 'n%d = lambda x: x + %d  # padding padding padding padding padding padding padding padding\n' "$i" "$i"; done > src/large.py
ans "n1"; o=$(rstop rl src/large.py)
[ "$(msg "$o")" = "The A Skill: contents not updated: src/large.py (too large for repair (over 100 KB)); the agent will use search" ] && ok "repair not triggered: a file over 100 KB" || bad "repair too large" "$o"
mknosyn src/once.py 120; ans "zzz"; printf '%s\n' "$p/src/once.py" > "$cx_state/a-skill-files-ro"; stop ro >/dev/null
touch -d '+8 seconds' src/once.py; ans "n1"; o=$(stop ro)
[ "$(msg "$o")" = "The A Skill: contents not updated: src/once.py (a repair was already tried for this file this session); the agent will use search" ] && ok "repair: one attempt per file per session" || bad "repair once" "$o"
: > "$STUB_LOG"; for k in 1 2 3 4; do mknosyn "src/cap$k.py" 120; done; ans "n1"
printf '%s\n' "$p"/src/cap[1-4].py > "$cx_state/a-skill-files-rc"; o=$(stop rc)
[ "$(grep -c -- '--model haiku' "$STUB_LOG")" = 3 ] && [[ $(msg "$o") == *"cap4.py (repair limit reached (3 a session))"* ]] && ok "repair: at most 3 a session (the fourth file is marked stale with a line)" || bad "repair cap" "calls=$(grep -c -- '--model haiku' "$STUB_LOG") $o"
mknosyn src/np.py 120; rm -f "$ld/claude-path"; o=$(rstop rn src/np.py)
[ "$(msg "$o")" = "The A Skill: contents not updated: src/np.py (the cheap model could not be started (no Claude Code program found)); the agent will use search" ] && ok "repair: with no program found the file stays stale, with a line" || bad "repair no program" "$o"
mknosyn src/fb.py 120; ans "n1"; o=$(CLAUDE_CODE_EXECPATH="$tmp/stubclaude" rstop rfb src/fb.py)
[ "$(msg "$o")" = "The A Skill: contents updated: src/fb.py (by model, defs 1, cost "'$'"0.0012)" ] && ok "repair: with no saved path (learning off) the program Claude Code names in CLAUDE_CODE_EXECPATH is used" || bad "repair execpath fallback" "$o"
printf '%s' "$tmp/stubclaude" > "$ld/claude-path"
mknosyn src/rcf.py 120; ans "n1"; o=$(STUB_RC=1 rstop rf src/rcf.py)
[ "$(msg "$o")" = "The A Skill: contents not updated: src/rcf.py (the cheap model gave no answer (exit 1)); the agent will use search" ] && ok "repair: a model that fails ends at stale, with a line" || bad "repair model fails" "$o"
mkts src/small_ok.ts; printf '%s\n' "$p/src/small_ok.ts" > "$cx_state/a-skill-files-rs"; : > "$STUB_LOG"; stop rs >/dev/null
[ ! -s "$STUB_LOG" ] && ok "repair: not triggered for a file the finder can read" || bad "repair needless" "$(cat "$STUB_LOG")"
printf 'const a = 1;\n' > src/tiny2.ts; printf '%s\n' "$p/src/tiny2.ts" > "$cx_state/a-skill-files-rt"; : > "$STUB_LOG"; stop rt >/dev/null
[ ! -s "$STUB_LOG" ] && ok "repair: not triggered for a file of 100 lines or fewer" || bad "repair small" "$(cat "$STUB_LOG")"

# build review round 1: an edit that lands during a write, the repair on a small file, and a stale repair lock ---------------
mkts src/bomrace0.ts; { printf '\xef\xbb\xbf'; cat src/bomrace0.ts; } > src/bomrace.ts; rm -f src/bomrace0.ts
eval "$(declare -f cx_analyse | sed '1s/cx_analyse/cx_analyse_orig/')"
cx_analyse() { cx_analyse_orig "$@"; printf '// USER EDIT MADE DURING THE WRITE\n' >> "$1"; }
run write src/bomrace.ts
eval "$(declare -f cx_analyse_orig | sed '1s/cx_analyse_orig/cx_analyse/')"; unset -f cx_analyse_orig
[ $RC = 1 ] && [[ $OUT == "stale: "*"(changed while the block was built)" ]] && grep -q 'USER EDIT MADE' src/bomrace.ts && ! grep -q 'A-SKILL-CONTENTS' src/bomrace.ts && ok "an edit landing while a BOM file's block is built is kept, and the write gives up" || bad "edit during a BOM write" "rc=$RC $OUT"
mkpy src/tb.py lf; run write src/tb.py; sed -n '1,68p' src/tb.py | sed 's/^def /xdef /; s/^class /xclass /; s/^    def /    xdef /; s/^    async def /    xasync /; s/^    class /    xclass /' > src/tb2.py; mv src/tb2.py src/tb.py
: > "$STUB_LOG"; o=$(rstop rtb src/tb.py)
[ ! -s "$STUB_LOG" ] && [ "$(msg "$o")" = "The A Skill: contents not updated: src/tb.py (no definitions found); the agent will use search" ] && ok "repair: not triggered for a file of 100 lines or fewer that already has a block" || bad "repair on a small file with a block" "log=$(cat "$STUB_LOG") out=$o"
lock="$cx_state/a-skill-contents-repair-lock"
mknosyn src/lk.py 120; mkdir "$lock"; touch -d '10 minutes ago' "$lock"; ans "n1"; o=$(rstop rlk src/lk.py)
[[ $(msg "$o") == "The A Skill: contents updated: src/lk.py (by model, defs 1, "* ]] && ok "repair: a lock left behind by a killed run (older than 3 minutes) does not block repairs for good" || bad "stale repair lock" "$o"
mknosyn src/lk2.py 120; mkdir "$lock"; o=$(rstop rlk2 src/lk2.py); rmdir "$lock" 2>/dev/null
[ "$(msg "$o")" = "The A Skill: contents not updated: src/lk2.py (another repair is running); the agent will use search" ] && ok "repair: a fresh lock still means another repair is running" || bad "fresh repair lock" "$o"

# 2.2 step 4, 2.4 step 2 and R7: the wiring, the docs and independence -------------------------------------------------
# (tests/check_skill.sh only greps hooks.json for a skill name and does not check README rows, so these are checked here)
hj=$(cat "$here/hooks/hooks.json")
open=${hj//[^\{]/}; close=${hj//[^\}]/}
[ "${#open}" = "${#close}" ] && ok "hooks.json: braces balance" || bad "hooks.json braces" "${#open} open, ${#close} close"
[[ $hj == *'"matcher": "Read"'*'hooks/contents-read.sh'* ]] && ok "hooks.json: contents-read.sh is registered on Read (PreToolUse)" || bad "hooks.json read" "entry missing"
stopblock=${hj#*\"Stop\"}; stopblock=${stopblock%%\"PostToolUse\"*}
[[ $stopblock == *'hooks/contents-stop.sh'* && $stopblock == *'hooks/turnend.sh'* ]] && ok "hooks.json: contents-stop.sh is registered on Stop beside turnend.sh" || bad "hooks.json stop" "entry missing"
n=0; for f in contents.sh contents-stop.sh contents-read.sh contents-repair.sh; do bash -n "$here/hooks/$f" 2>/dev/null && n=$((n+1)); done
[ "$n" = 4 ] && ok "the four new scripts parse (bash -n)" || bad "bash -n" "$n of 4"
readme=$(cat "$here/README.md" "$here/Architecture.md" 2>/dev/null); m=0
for f in hooks/contents.sh hooks/contents-stop.sh hooks/contents-read.sh hooks/contents-repair.sh tests/contents-fixtures.sh; do b=${f##*/}; [[ $readme == *"$b"* ]] && m=$((m+1)); done
[ "$m" = 5 ] && ok "README names all four hook files and the new suite" || bad "README" "$m of 5 named"
tr=$(cat "$here/README.md" "$here/Architecture.md" 2>/dev/null | grep -c 'contents-fixtures.sh'); [ "$tr" -ge 1 ] && ok "README: the new suite is in the tests tree" || bad "README tests tree" "$tr"
pm=$(cat "$here/.a/project.md"); [[ $pm == *"check: "*"bash tests/contents-fixtures.sh"* ]] && ok ".a/project.md: the project check includes this suite" || bad "project check" "not in the check line"
# R7: no dependence on another package, and the learning switch does not turn this feature off
dep=$(grep -il 'cognee\|ctags\|jq \|superpowers\|/plugins/' "$here"/hooks/contents*.sh 2>/dev/null)
[ -z "$dep" ] && ok "independence: the contents files name no other plugin or tool (cognee, ctags, jq, superpowers, /plugins/)" || bad "independence" "$dep"
: > "$ld/off"; mkts src/lo.ts; run write src/lo.ts; rm -f "$ld/off"
[ $RC = 0 ] && [[ $OUT == written:* ]] && ok "independence: the learning switch (off) does not turn the contents feature off" || bad "learning switch" "rc=$RC $OUT"

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" = 0 ]
