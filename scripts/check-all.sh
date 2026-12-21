#!/usr/bin/env bash
# check-all.sh — run the kit's whole check-* lint family and aggregate.
#
# Background (#272): the kit ships a family of read-only drift lints, each
# comparing two sources of truth that nothing else compares — CONTEXT.md vs
# auto-memory, SESSION-LOG vs the default branch, autonomy memories vs their
# scope line, installed kit files vs the kit checkout. Three call sites
# (SessionStart hook, /session-verify, a human at a prompt) and no single
# entry point. This is the entry point: one command, one summary, one exit
# code. The kit-doctor agent runs it and explains the findings.
#
# Runs every executable check-*.sh installed alongside this file (itself
# excluded), in name order, passing WORKING_FOLDER through. Each lint's own
# contract is 0 clear / 1 flagged / 2 usage-or-error. Exits:
#   0  — every lint clear (or nothing to check)
#   1  — at least one lint flagged something
#   2  — no lint flagged, but at least one errored (exit >= 2), or usage
#
# Usage:
#   check-all.sh [--quiet] [WORKING_FOLDER]
#
#   --quiet   one line per lint (name + verdict) and the summary; the lints'
#             own output is suppressed. Default prints each lint's output
#             under a header, so a flagged run shows what to fix.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  echo "usage: check-all.sh [--quiet] [WORKING_FOLDER]" >&2
  exit 2
}

QUIET=0
WORKING_FOLDER=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    -h|--help) usage ;;
    -q|--quiet) QUIET=1 ;;
    -*) usage ;;
    *) [ -z "$WORKING_FOLDER" ] || usage; WORKING_FOLDER="$1" ;;
  esac
  shift
done

ran=0; clear=0; flagged=0; errored=0
flagged_names=""; errored_names=""

for lint in "$SCRIPT_DIR"/check-*.sh; do
  [ -x "$lint" ] || continue
  name="$(basename "$lint")"
  [ "$name" = "check-all.sh" ] && continue
  ran=$((ran + 1))

  if [ "$QUIET" -eq 1 ]; then
    out="$("$lint" ${WORKING_FOLDER:+"$WORKING_FOLDER"} 2>&1)"; rc=$?
  else
    echo "── $name"
    "$lint" ${WORKING_FOLDER:+"$WORKING_FOLDER"}; rc=$?
    echo
  fi

  case "$rc" in
    0) clear=$((clear + 1)); verdict="clear" ;;
    1) flagged=$((flagged + 1)); flagged_names="$flagged_names $name"; verdict="FLAGGED" ;;
    *) errored=$((errored + 1)); errored_names="$errored_names $name"; verdict="ERROR (exit $rc)" ;;
  esac
  if [ "$QUIET" -eq 1 ]; then
    first="$(grep -m1 . <<<"$out" || true)"
    printf '%-32s %s%s\n' "$name" "$verdict" "${first:+ — ${first#"${name%.sh}": }}"
  fi
done

if [ "$ran" -eq 0 ]; then
  echo "check-all: no check-*.sh lints installed next to $SCRIPT_DIR/check-all.sh — run install-scripts.sh --global." >&2
  exit 2
fi

echo "check-all: $ran lint(s) — $clear clear, $flagged flagged, $errored errored."
if [ "$flagged" -gt 0 ]; then
  echo "  flagged:$flagged_names"
  echo "  → re-run the flagged lint by name for detail, or ask the kit-doctor agent to explain." 
  exit 1
fi
if [ "$errored" -gt 0 ]; then
  echo "  errored:$errored_names" >&2
  exit 2
fi
exit 0
