#!/bin/bash
# portable.sh: the one place that knows how this machine's bash and tools differ from the ones the hooks were written on.
# Sourced by the hooks (never run). It gives:
#   lc <text>                REPLY = the text in lower case (ASCII letters only on the fallback)
#   a_now <date format>      REPLY = the time now in that format, for example a_now %s or a_now '%Y-%m-%d %H:%M'
#   a_at <epoch> <fmt>       REPLY = that moment in that format (the 72-hour cut of work considered closed)
#   a_timeout <secs> <cmd..> runs the command and ends it after the time; exit 124 when it was cut off, as GNU timeout does
# The fast branch uses what bash 4 and up has (lower-case expansion, printf's time format, a timeout program); the fallback
# uses what a Mac has (bash 3.2: tr, date, a watchdog). Both give the same answers. A_SKILL_PORTABLE_FORCE=1 forces the
# fallback, so a test can run it on a machine that has the fast branch. A second source does nothing.
[ -n "${A_SKILL_PORTABLE_LOADED:-}" ] && return 0
A_SKILL_PORTABLE_LOADED=1
a_fast_case=0; a_fast_time=0
if [ -z "${A_SKILL_PORTABLE_FORCE:-}" ]; then
  [ "${BASH_VERSINFO[0]:-0}" -ge 4 ] && a_fast_case=1
  if [ "${BASH_VERSINFO[0]:-0}" -gt 4 ] || { [ "${BASH_VERSINFO[0]:-0}" -eq 4 ] && [ "${BASH_VERSINFO[1]:-0}" -ge 2 ]; }; then a_fast_time=1; fi
fi

if [ "$a_fast_case" = 1 ]; then
  lc() { REPLY=${1,,}; }
else
  # the x keeps a trailing newline that $( ) would drop
  lc() { REPLY=$(printf '%sx' "$1" | tr '[:upper:]' '[:lower:]'); REPLY=${REPLY%x}; }
fi

if [ "$a_fast_time" = 1 ]; then
  a_now() { printf -v REPLY "%($1)T" -1; }
  a_at() { printf -v REPLY "%($2)T" "$1"; }
else
  a_now() { REPLY=$(date "+$1"); }
  a_at() { REPLY=$(date -d "@$1" "+$2" 2>/dev/null) || REPLY=$(date -r "$1" "+$2"); }   # GNU date -d, else BSD date -r
fi

a_timeout() {
  local secs=$1 pid w rc
  shift
  if [ -z "${A_SKILL_PORTABLE_FORCE:-}" ]; then
    if command -v timeout >/dev/null 2>&1; then timeout "$secs" "$@"; return $?; fi
    if command -v gtimeout >/dev/null 2>&1; then gtimeout "$secs" "$@"; return $?; fi
  fi
  # no timeout program: the command runs in the background (with our input) and a watchdog ends it when the time is up
  "$@" <&0 &
  pid=$!
  ( i=0; while [ "$i" -lt "$secs" ]; do kill -0 "$pid" 2>/dev/null || exit 0; sleep 1; i=$((i+1)); done; kill "$pid" 2>/dev/null; exit 124 ) >/dev/null 2>&1 &
  w=$!
  wait "$pid" 2>/dev/null; rc=$?
  if kill -0 "$w" 2>/dev/null; then kill "$w" 2>/dev/null; wait "$w" 2>/dev/null; return "$rc"; fi   # done in time: the watchdog is stopped, nothing waits for its sleep
  wait "$w" 2>/dev/null && return "$rc"
  [ $? -eq 124 ] && return 124
  return "$rc"
}
