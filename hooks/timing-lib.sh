#!/bin/bash
# timing-lib.sh: one timed line per step of the session start, in <state>/startup-timing.log (sourced, prints nothing, never fails).
#   tm_start <state dir> [epoch ms]   starts the clock (now, or the given epoch ms); writes a header on a new log; keeps the last 2000 lines
#   tm_mark <step> [detail]           appends: wall time | step | ms since start | ms since the previous mark | detail
# Bash builtins only (EPOCHREALTIME, no fork per mark); portable.sh must be sourced first (a_now). A log that cannot be written
# is skipped silently: a timing must never slow or break a hook.
tm_now() {
  if [ -n "${EPOCHREALTIME:-}" ]; then local t=${EPOCHREALTIME//[!0-9]/}; REPLY=$(( t / 1000 ))   # portable-ok: empty on bash 3.2, which takes the else branch
  else a_now %s; REPLY=$(( REPLY * 1000 )); fi
}
tm_start() {
  _TM_LOG=""
  [ -n "${1:-}" ] || return 0
  _TM_LOG="$1/startup-timing.log"
  if [ "${2:-0}" -gt 0 ] 2>/dev/null; then _TM_T0=$2; else tm_now; _TM_T0=$REPLY; fi
  _TM_LAST=$_TM_T0
  [ -d "$1" ] || mkdir -p "$1" 2>/dev/null
  [ -f "$_TM_LOG" ] || printf '%s\n' 'wall|step|since start ms|step ms|detail' > "$_TM_LOG" 2>/dev/null
  if [ -f "$_TM_LOG" ] && [ "$(wc -l < "$_TM_LOG" 2>/dev/null)" -gt 3000 ] 2>/dev/null; then   # an unreadable log or a missing wc counts as short, never an error line
    tail -n 2000 "$_TM_LOG" > "$_TM_LOG.tmp" 2>/dev/null && mv -f "$_TM_LOG.tmp" "$_TM_LOG" 2>/dev/null
  fi
  return 0
}
tm_mark() {
  [ -n "${_TM_LOG:-}" ] || return 0
  tm_now; local now=$REPLY
  a_now '%Y-%m-%d %H:%M:%S'; local w="$REPLY.$(( now % 1000 ))"
  local d=${2:-}; d=${d//|/ }; d=${d//$'\n'/ }; d=${d//$'\r'/ }
  printf '%s|%s|%d|%d|%s\n' "$w" "$1" "$(( now - _TM_T0 ))" "$(( now - _TM_LAST ))" "$d" >> "$_TM_LOG" 2>/dev/null
  _TM_LAST=$now
  return 0
}
