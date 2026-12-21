#!/usr/bin/env bash
# check-install-drift.sh — flag installed kit files that differ from the kit
# checkout they were installed from.
#
# Background (#272): slash commands, agents and helper scripts reach a
# machine only on install (install-commands.sh / install-scripts.sh, both
# write-once by default). An adopter who pulled the kit but didn't re-run the
# installers is running old command bodies and old hooks, with nothing
# saying so. Same class as the other check-* lints: two sources of truth,
# nothing comparing them. This compares them.
#
# How it knows where the kit is: the installers leave a stamp next to what
# they install — `.kit-source` in <target>/scripts/, <target>/commands/ and
# <target>/agents/ — holding the absolute path of the kit checkout (line 1)
# and its commit (line 2). This lint reads the stamp beside itself, then
# compares every installed file that has a same-named source in the kit
# (scripts/, scripts/lib/, templates/.claude/commands/, templates/.claude/
# agents/). Files with no kit counterpart are the user's own and are never
# reported. No stamp → nothing to compare → exit 0, so installs older than
# the stamp stay quiet until their next install-*.sh run writes one.
#
# READ-ONLY. Exits:
#   0  — every installed kit file matches the checkout (or nothing to compare)
#   1  — at least one installed file differs from, or is missing in, the kit
#   2  — usage error
#
# Usage:
#   check-install-drift.sh [WORKING_FOLDER]
#
# WORKING_FOLDER is accepted for parity with the other check-* lints (the
# SessionStart hook passes it to every check-*.sh) and ignored.
#
# Override the stamp with KIT_SOURCE_DIR=<kit checkout> (tests; a moved
# checkout).

set -uo pipefail

SELF_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  echo "usage: check-install-drift.sh [WORKING_FOLDER]" >&2
  exit 2
}
case "${1:-}" in
  -h|--help) usage ;;
esac
[ "$#" -le 1 ] || usage

KIT=""
if [ -n "${KIT_SOURCE_DIR:-}" ]; then
  KIT="${KIT_SOURCE_DIR%/}"
elif [ -f "$SELF_DIR/.kit-source" ]; then
  KIT="$(sed -n 1p "$SELF_DIR/.kit-source")"
fi
if [ -z "$KIT" ]; then
  echo "check-install-drift: no .kit-source stamp next to $SELF_DIR — nothing to compare (re-run install-scripts.sh --global to write one)."
  exit 0
fi
if [ ! -d "$KIT/scripts" ] || [ ! -d "$KIT/templates/.claude" ]; then
  echo "check-install-drift: kit checkout recorded at $KIT is not there — nothing to compare (re-run install-scripts.sh from the kit's new location)." >&2
  exit 0
fi

# Installed location → kit source. Scripts live beside this lint; commands
# and agents are siblings of the scripts/ dir (~/.claude/{scripts,commands,agents}
# or <repo>/.claude/{scripts,commands,agents}).
BASE="$(dirname "$SELF_DIR")"
PAIRS=(
  "$SELF_DIR|$KIT/scripts|*.sh"
  "$SELF_DIR/lib|$KIT/scripts/lib|*.sh"
  "$BASE/commands|$KIT/templates/.claude/commands|*.md"
  "$BASE/agents|$KIT/templates/.claude/agents|*.md"
)

compared=0
drifted=0
for pair in "${PAIRS[@]}"; do
  IFS='|' read -r installed src glob <<<"$pair"
  [ -d "$installed" ] || continue
  for f in "$installed"/$glob; do
    [ -f "$f" ] || continue
    name="$(basename "$f")"
    [ -f "$src/$name" ] || continue           # not kit-shipped: the user's own
    compared=$((compared + 1))
    if ! cmp -s "$f" "$src/$name"; then
      drifted=$((drifted + 1))
      echo "DRIFT — $f"
      echo "  differs from kit: $src/$name"
    fi
  done
done

if [ "$drifted" -gt 0 ]; then
  echo ""
  echo "check-install-drift: $drifted installed kit file(s) differ from the checkout at $KIT ($compared compared)." >&2
  echo "  → if the kit moved on: scripts/install-scripts.sh --global --force-update && scripts/install-commands.sh --global --force-update (or scripts/upgrade.sh)." >&2
  echo "  → if you customised a file on purpose: copy it under a new name; kit-shipped names are overwritten on update." >&2
  exit 1
fi

if [ "$compared" -eq 0 ]; then
  echo "check-install-drift: nothing to compare — no installed file has a kit counterpart under $KIT."
  exit 0
fi
echo "check-install-drift: every installed kit file matches the checkout at $KIT ($compared compared)."
exit 0
