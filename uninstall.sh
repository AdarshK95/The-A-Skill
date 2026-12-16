#!/usr/bin/env sh
# Remove ONLY what install.sh created. Never touches any project's .a/project.md, .a/shared, documentation,
# board, activity files, or the always-on block in instruction files. ~/.a/projects.md (the user's index) is kept.
#   sh uninstall.sh --list                 show what would be removed, remove nothing
#   sh uninstall.sh --yes                  global uninstall
#   sh uninstall.sh --project DIR --yes    project-level uninstall inside DIR
set -e
MODE=list; GLOBAL=1; DEST="$HOME"
while [ $# -gt 0 ]; do case "$1" in
  --yes) MODE=yes;; --list) MODE=list;; --project) GLOBAL=0; DEST="$(cd "$2" && pwd)"; shift;; *) echo "unknown option $1"; exit 2;; esac; shift; done
if [ "$GLOBAL" = 1 ]; then
  TARGETS="$DEST/.a/skills $DEST/.a/templates $DEST/.a/commands $DEST/.a/registry.md $DEST/.a/VERSION $DEST/.a/SOURCE $DEST/.a/auto-pointer.md $DEST/.a/clear-pointer.md $DEST/.a/skills-dirs $DEST/.copilot/instructions/a-skill.instructions.md $DEST/.gemini/config/plugins/a-skill"
  GLOBS="$DEST/.claude/commands/A.*.md"
else
  TARGETS="$DEST/.a/skills $DEST/.a/templates $DEST/.a/registry.md $DEST/.a/VERSION $DEST/.a/SOURCE $DEST/.a/skills-dirs"
  GLOBS="$DEST/.claude/commands/A.*.md $DEST/.github/prompts/A.*.prompt.md"
fi
# The commands written as skills into other hosts' folders (listed in .a/skills-dirs): only folders the installer wrote.
wrappers() {
  [ -f "$DEST/.a/skills-dirs" ] || return 0
  while IFS= read -r dir; do grep -l "command of The A Skill" "$dir"/a-*/SKILL.md 2>/dev/null | sed 's|/SKILL\.md$||'; done < "$DEST/.a/skills-dirs"
}
echo "The A Skill uninstall ($([ "$GLOBAL" = 1 ] && echo global || echo "project: $DEST")) — would remove:"
for t in $TARGETS; do [ -e "$t" ] && echo "  $t"; done
wrappers | sed 's/^/  /'
for g in $GLOBS; do [ -e "$g" ] && echo "  $g"; done
SETTINGS="$DEST/.claude/settings.json"; HAS_HOOK=0
[ "$GLOBAL" = 1 ] && [ -f "$SETTINGS" ] && grep -Eq "(auto|clear)-pointer\.md" "$SETTINGS" && HAS_HOOK=1
# Auto mode the A Skill set (recorded in ~/.a/settings.md) is put back to what was there before; read before ~/.a goes.
SET_AUTO=0; [ "$GLOBAL" = 1 ] && [ -f "$SETTINGS" ] && grep -Eq '^auto_permission_state[[:space:]]*:[[:space:]]*set:' "$DEST/.a/settings.md" 2>/dev/null && SET_AUTO=1
[ "$HAS_HOOK" = 1 ] && echo "  the A Skill hooks in $SETTINGS (only those entries; backup first)"
[ "$SET_AUTO" = 1 ] && echo "  Claude Code's default permission mode auto in $SETTINGS: put back to what it was before the A Skill set it"
echo "Kept (yours): every project's .a/project.md, .a/shared/, documentation, board, activity files, instruction-file blocks; ~/.a/projects.md; ~/.a/subskills (your plug-in skills)"
[ "$MODE" = yes ] || { echo "Nothing removed (dry run). Re-run with --yes to remove the paths above."; exit 0; }
if [ "$HAS_HOOK" = 1 ] || [ "$SET_AUTO" = 1 ]; then   # before the templates folder (which holds settings_hook.py) is removed
  PY=""; for c in python3 python; do "$c" -c "" 2>/dev/null && PY="$c" && break; done   # skips stubs that exist but do not run
  if [ -n "$PY" ]; then "$PY" "$DEST/.a/templates/settings_hook.py" "$SETTINGS" "" --restore "$DEST/.a/settings.md" | sed 's/^AUTO: /Claude Code default permission mode: /'
  else echo "NOTE: Python not found; remove the UserPromptSubmit entry mentioning auto-pointer.md and the SessionStart entry mentioning clear-pointer.md from $SETTINGS by hand, and permissions.defaultMode if the A Skill set it ($DEST/.a/settings.md, auto_permission_state)."; fi
fi
wrappers | while IFS= read -r d; do rm -rf "$d"; done   # before the list of folders itself is removed
for t in $TARGETS; do [ -e "$t" ] && rm -rf "$t"; done
for g in $GLOBS; do [ -e "$g" ] && rm -f "$g"; done
echo "Removed. Start a new chat for the commands to disappear."
