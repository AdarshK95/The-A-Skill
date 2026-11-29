#!/bin/bash
# The stable entry for the status line. settings.json points here, and this file never moves.
# It finds the current plugin folder from a pointer that start.sh refreshes at every session start,
# so a plugin update (which moves the plugin folder) needs no one to touch settings.json.
# start.sh copies this file to <claude config folder>/a-skill/statusline.sh.
r=""
p="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/a-skill/plugin-root"
[ -f "$p" ] && read -r r < "$p"
if [ -f "$r/hooks/statusline.sh" ]; then
  . "$r/hooks/statusline.sh"
else
  printf 'A Skill status line: plugin folder not found (start a new session)\n'
fi
