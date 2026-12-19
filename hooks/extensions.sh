#!/bin/bash
# The A Skill add-ons (feature 30). The one place that finds the add-on folder, checks names and reads or writes its index.
#   bash extensions.sh                       the session-start list: one line per add-on that is on (nothing when none)
#   bash extensions.sh list                  every add-on, on and off
#   bash extensions.sh install <name> <source-folder> <stage> <what it does> <when to open it> [--skill-md-stdin]
#                                            copy the source folder unchanged (checked byte for byte); with --skill-md-stdin,
#                                            SKILL.md is then replaced by stdin (the adapted version)
#   bash extensions.sh fetch <name> <address>   clone a skill's repository into .incoming/<name> (a skill given by name)
#   bash extensions.sh discard <name>           remove a staged source the user skipped
#   bash extensions.sh off <name> | on <name>
# The folder is $A_SKILL_EXTENSIONS, else <home>/.a-skill/extensions: outside the plugin, so an update never touches it.
# Exit 0 on success; 1 with one reason line on stderr, and nothing left behind, on any refusal or failed check.

dir=${A_SKILL_EXTENSIONS:-}
if [ -z "$dir" ]; then if [ -n "$USERPROFILE" ]; then dir=${USERPROFILE//\\//}/.a-skill/extensions; else dir=$HOME/.a-skill/extensions; fi; fi
dir=${dir//\\//}; dir=${dir%/}
idx=$dir/index.md
stages=" rootcause plan review build build-review verify any "

die() { printf 'extensions: %s\n' "$1" >&2; exit 1; }
name_ok() { [[ $1 =~ ^[a-z0-9][a-z0-9-]*$ ]]; }
stage_ok() { [[ -n $1 && $stages == *" $1 "* ]]; }
field_ok() { case $1 in ''|*'|'*|*$'\n'*|*$'\r'*) return 1;; esac; return 0; }
trim() { local s=$1; s=${s#"${s%%[![:space:]]*}"}; s=${s%"${s##*[![:space:]]}"}; REPLY=$s; }
# parse <line>: sets n s w o st for a well-formed index line and returns 0; 1 for a comment or blank line; 2 for a malformed one
parse() {
  local raw=${1%$'\r'} a b c d e extra
  case $raw in ''|'#'*) return 1;; esac
  IFS='|' read -r a b c d e extra <<< "$raw"
  trim "$a"; n=$REPLY; trim "$b"; s=$REPLY; trim "$c"; w=$REPLY; trim "$d"; o=$REPLY; trim "$e"; st=$REPLY
  [ -z "$extra" ] && name_ok "$n" && stage_ok "$s" && [ -n "$w" ] && [ -n "$o" ] && { [ "$st" = on ] || [ "$st" = off ]; } || return 2
  return 0
}
has_name() {
  [ -f "$idx" ] || return 1
  local line
  while IFS= read -r line || [ -n "$line" ]; do parse "$line" && [ "$n" = "$1" ] && return 0; done < "$idx"
  return 1
}

case ${1:-} in
'')
  # the session-start list (SessionStart hook): plain text the model reads; nothing at all when there is nothing to say
  [ -n "$A_SKILL_LEARNING" ] && exit 0
  [ -f "$idx" ] || exit 0
  out=""; bad=0
  while IFS= read -r line || [ -n "$line" ]; do
    parse "$line"; r=$?
    [ $r -eq 2 ] && { bad=$((bad+1)); continue; }
    [ $r -eq 0 ] && [ "$st" = on ] || continue
    out="$out- $n ($s): ${w%.}. Open when: ${o%.}. File: $dir/$n/SKILL.md"$'\n'
  done < "$idx"
  if [ -n "$out" ]; then
    printf 'A Skill add-ons, installed by the user through /a:extractor. Each supports the stage it names and never adds, replaces or skips an A Skill stage or hard stop. Read an add-on'"'"'s file only when its moment comes:\n%s' "$out"
  fi
  [ $bad -gt 0 ] && printf 'A Skill add-ons: %s line(s) in %s could not be read (wrong shape) and are not listed.\n' "$bad" "$idx"
  exit 0
  ;;
list)
  [ -f "$idx" ] || { printf 'No add-ons installed (%s does not exist).\n' "$idx"; exit 0; }
  any=0
  while IFS= read -r line || [ -n "$line" ]; do
    parse "$line"; r=$?
    [ $r -eq 2 ] && { printf 'not readable: %s\n' "${line%$'\r'}"; continue; }
    [ $r -eq 0 ] || continue
    any=1; printf '%s (%s, %s): %s. Open when: %s.\n' "$n" "$s" "$st" "${w%.}" "${o%.}"
  done < "$idx"
  [ $any -eq 1 ] || printf 'No add-ons in %s.\n' "$idx"
  exit 0
  ;;
install)
  [ $# -eq 6 ] || [ $# -eq 7 ] || die "usage: install <name> <source-folder> <stage> <what it does> <when to open it> [--skill-md-stdin]"
  an=$2; src=${3//\\//}; src=${src%/}; as=$4; aw=$5; ao=$6; stdin=0
  if [ $# -eq 7 ]; then [ "$7" = --skill-md-stdin ] || die "unknown option: $7"; stdin=1; fi
  name_ok "$an" || die "bad name '$an': lowercase letters, digits and dashes, starting with a letter or digit"
  stage_ok "$as" || die "bad stage '$as': one of$stages"
  field_ok "$aw" || die "'what it does' must be one line, not empty, without |"
  field_ok "$ao" || die "'when to open it' must be one line, not empty, without |"
  [ -d "$src" ] || die "source folder not found: $src"
  # only a skill folder is copied (it holds SKILL.md), also when the adapted SKILL.md comes on stdin: this command runs
  # with no permission prompt, so it must not copy any other folder into the add-on folder
  [ -f "$src/SKILL.md" ] || die "no SKILL.md in $src: only a skill folder can be installed"
  real=$(cd "$src" && pwd -P) || die "cannot open the source folder $src"
  # a link (symlink or Windows junction) inside the source would pull files from elsewhere into the add-on folder
  [ -z "$(find "$src" -type l 2>/dev/null)" ] && [ "$(find "$src" -type f 2>/dev/null | wc -l)" -eq "$(find -L "$src" -type f 2>/dev/null | wc -l)" ] \
    || die "$src holds a link to another place; copy the skill without links and install that copy"
  dest=$dir/$an
  [ -e "$dest" ] && die "an add-on named $an already exists: $dest"
  has_name "$an" && die "$an is already in $idx"
  [ -d "$dir" ] || mkdir -p "$dir" || die "could not create $dir"
  cp -R "$src" "$dest" 2>/dev/null && rm -rf "$dest/.git" || { rm -rf "$dest"; die "copy from $src failed"; }   # git's own folder of a cloned source is never part of an add-on
  # every file must match its source byte for byte, or nothing is kept
  files=$(cd "$src" && find . -path ./.git -prune -o -type f -print) || { rm -rf "$dest"; die "cannot list the files of $src; nothing installed"; }
  if ! printf '%s\n' "$files" | while IFS= read -r f; do [ -z "$f" ] || cmp -s "$src/$f" "$dest/$f" || exit 1; done; then
    rm -rf "$dest"; die "the copy of $src is not identical to the source; nothing installed"
  fi
  if [ $stdin -eq 1 ]; then
    cat > "$dest/SKILL.md" && [ -s "$dest/SKILL.md" ] || { rm -rf "$dest"; die "no adapted SKILL.md on stdin; nothing installed"; }
  fi
  if [ ! -f "$idx" ]; then
    printf '%s\n' '# A Skill add-ons, written by the A Skill (hooks/extensions.sh) when /a:extractor installs one. One add-on per line:' \
      '# name | stage | what it does | when to open it | on or off' \
      '# stage: rootcause, plan, review, build, build-review, verify or any. Turn one off or on with /a:extractor off <name> or on <name>.' > "$idx" \
      || { rm -rf "$dest"; die "could not write $idx"; }
  fi
  [ -s "$idx" ] && [ -n "$(tail -c 1 "$idx")" ] && printf '\n' >> "$idx"
  entry="$an | $as | $aw | $ao | on"
  printf '%s\n' "$entry" >> "$idx" || { rm -rf "$dest"; die "could not write $idx"; }
  has_name "$an" || { rm -rf "$dest"; die "the line for $an did not read back from $idx"; }
  # a staged source (a name looked up and cloned, a link or pasted text saved by /a:extractor) is removed with the whole
  # staged entry it sits in (a clone's other files too), judged on resolved paths so ".." cannot reach out,
  # and never through a .incoming that is itself a link
  inc=""; if [ -d "$dir/.incoming" ] && [ ! -L "$dir/.incoming" ]; then inc=$(cd "$dir" && pwd -P)/.incoming; fi
  if [ -n "$inc" ] && [ "$(cd "$dir/.incoming" && pwd -P)" = "$inc" ]; then
    case $real in "$inc"/?*) rel=${real#"$inc"/}; top=${rel%%/*}; [ -n "$top" ] && rm -rf "$inc/$top";; esac
  fi
  printf 'installed: %s\nfile: %s/SKILL.md\n' "$entry" "$dest"
  exit 0
  ;;
fetch)
  # a skill named by the user and looked up on the web: its repository is cloned into .incoming/<name>, the staging
  # folder install reads from (and removes after a good install); nothing left behind on failure
  [ $# -eq 3 ] || die "usage: fetch <name> <repository address>"
  name_ok "$2" || die "bad name '$2': lowercase letters, digits and dashes, starting with a letter or digit"
  [ -n "$3" ] || die "usage: fetch <name> <repository address>"
  stage=$dir/.incoming/$2
  [ -L "$dir/.incoming" ] && die "$dir/.incoming is a link; nothing fetched"
  mkdir -p "$dir/.incoming" && mkdir "$stage" 2>/dev/null || die "$stage already exists or cannot be made: install it, or discard it with: discard $2"   # mkdir is atomic: two fetches of one name never share a folder
  GIT_TERMINAL_PROMPT=0 GCM_INTERACTIVE=never git -c credential.helper= -c core.autocrlf=false -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=30 clone -q --depth 1 -- "$3" "$stage" 2>&1 \
    || { rm -rf "$stage"; die "could not clone $3 (no sign-in is asked; a private or wrong address fails here); nothing kept"; }
  printf 'fetched: %s\nfolder: %s\n' "$3" "$stage"
  exit 0
  ;;
discard)
  # a staged source the user skipped (or a failed install left): removed only from inside the real .incoming
  [ $# -eq 2 ] || die "usage: discard <name>"
  name_ok "$2" || die "bad name '$2'"
  [ -d "$dir/.incoming" ] && [ ! -L "$dir/.incoming" ] || die "nothing staged in $dir/.incoming"
  [ -e "$dir/.incoming/$2" ] || die "nothing staged under the name $2"
  inc=$(cd "$dir" && pwd -P)/.incoming
  [ "$(cd "$dir/.incoming" && pwd -P)" = "$inc" ] || die "$dir/.incoming does not resolve inside the add-on folder; nothing removed"
  rm -rf "$inc/$2" || die "could not remove $inc/$2"
  printf 'discarded: %s\n' "$inc/$2"
  exit 0
  ;;
off|on)
  new=$1; [ $# -eq 2 ] || die "usage: $new <name>"
  name_ok "$2" || die "bad name '$2'"
  [ -f "$idx" ] || die "no add-ons installed ($idx does not exist)"
  tmp=$idx.tmp.$$; found=0
  while IFS= read -r line || [ -n "$line" ]; do
    if parse "$line" && [ "$n" = "$2" ]; then found=1; line="$n | $s | $w | $o | $new"; else line=${line%$'\r'}; fi
    printf '%s\n' "$line"
  done < "$idx" > "$tmp" || { rm -f "$tmp"; die "could not write $tmp"; }
  [ $found -eq 1 ] || { rm -f "$tmp"; die "no add-on named $2 in $idx"; }
  mv -f "$tmp" "$idx" || { rm -f "$tmp"; die "could not replace $idx"; }
  printf '%s is now %s\n' "$2" "$new"
  exit 0
  ;;
*)
  die "unknown command '$1': use list, fetch, install, discard, off or on (no argument prints the session-start list)"
  ;;
esac
