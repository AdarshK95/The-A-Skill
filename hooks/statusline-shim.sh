#!/bin/bash
# The stable entry for the status line. settings.json points here, and this file never moves.
# start.sh copies this file to <claude config folder>/a-skill/statusline.sh, and beside it the renderer (statusline-render.sh,
# a copy of hooks/statusline.sh) and portable.sh. The status line runs from those copies, so a plugin update (which moves the
# plugin folder) changes nothing here: start.sh refreshes the copies at every session start. Before the first start, the plugin
# folder named in plugin-root is the fallback.
# Another plugin's status line can be shown under ours: install-statusline.ps1 -Chain saves its command in
# <claude config folder>/a-skill/statusline-chain. Ours is printed first and is never changed by it; the other one
# runs afterwards, cut off after $limit seconds, and this script always ends with exit 0.
limit=2
cfg="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/a-skill"
d=${0%/*}
if [ -f "$d/statusline-render.sh" ]; then rend="$d/statusline-render.sh"; lib="$d/portable.sh"
else
  rend=""; lib=""
  if [ -f "$cfg/plugin-root" ]; then read -r p < "$cfg/plugin-root"; rend="$p/hooks/statusline.sh"; lib="$p/hooks/portable.sh"; fi
fi
a_loaded=0; [ -n "$lib" ] && [ -f "$lib" ] && { . "$lib"; a_loaded=1; }   # a_timeout for the chained status line (a Mac has no timeout)
IFS= read -r -d '' raw   # the status data, read once: ours and the other status line both need it
if [ -n "$rend" ] && [ -f "$rend" ]; then
  . "$rend" <<< "$raw"
else
  printf 'A Skill status line: its files are not in place yet (start a new session)\n'
fi
ch="$cfg/statusline-chain"
if [ -f "$ch" ]; then
  cmd=""; read -r cmd < "$ch"; cmd=${cmd%$'\r'}
  if [ -n "$cmd" ]; then
    t="${TMPDIR:-/tmp}/a-skill-chain-$$"
    printf '%s' "$raw" > "$t.in"
    # files, never a pipe: a child process of the other command cannot hold our output open
    if [ "$a_loaded" = 1 ]; then a_timeout "$limit" bash -c "$cmd" < "$t.in" > "$t.out" 2> "$t.err"; rc=$?
    else timeout "$limit" bash -c "$cmd" < "$t.in" > "$t.out" 2> "$t.err"; rc=$?   # portable-ok: a plugin folder without portable.sh
    fi
    if [ "$rc" -eq 124 ]; then printf 'other status line timed out\n'
    elif [ "$rc" -ne 0 ]; then printf 'other status line failed\n'
    elif [ -s "$t.out" ]; then
      cat "$t.out"; [ -n "$(tail -c 1 "$t.out")" ] && printf '\n'
      : > "$cfg/statusline-chain-seen"
    elif [ -f "$cfg/statusline-chain-seen" ]; then
      printf 'other status line printed nothing (it worked before: its command may have moved, run install-statusline.ps1 -Chain again)\n'
    fi
    rm -f "$t.in" "$t.out" "$t.err"
  fi
fi
exit 0
