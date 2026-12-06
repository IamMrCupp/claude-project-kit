#!/usr/bin/env bash
# check-autonomy-scope.sh — flag an autonomy memory that has no scope line.
#
# Background (#289, #286): projects often add an auto-memory such as "keep
# rolling through checklist items, don't stop to ask". Without limits, a
# session reads it as permission to keep building whatever is nearby — the
# next bug it notices, another repo's issue, an adjacent feature — and that is
# how scope creep gets justified. The kit's own feedback_keep_rolling.md shows
# the shape: whose items, where it stops, how it fits the other rules.
#
# This is a READ-ONLY lint over the repo's auto-memory. It looks at every
# feedback_*.md whose body tells the model to keep going without pausing (an
# "autonomy memory") and checks that the same file also says where that
# autonomy stops (a "scope line"). It exits:
#   0  — every autonomy memory has a scope line (or nothing to check)
#   1  — at least one autonomy memory has no scope line
#   2  — usage error
#
# Usage:
#   check-autonomy-scope.sh [WORKING_FOLDER]
#
# WORKING_FOLDER is accepted for parity with the other check-* lints (the
# SessionStart hook passes it to every check-*.sh); this lint reads only the
# auto-memory dir, inferred from $PWD's repo root.
#
# The match is heuristic and deliberately narrow. Autonomy phrases are the
# "keep going across items" kind — "keep rolling", "work through", "don't stop
# to ask", "without stopping" — not every "without asking" (a push rule that
# says to push without asking is narrow by construction, not an autonomy
# memory). Scope phrases are generous: any mention of scope, a brief, a
# checklist, a stop point, or "never work you found" counts. When in doubt it
# favours silence over noise.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ ! -f "$SCRIPT_DIR/lib/infer.sh" ]; then
  echo "check-autonomy-scope: missing shared lib at $SCRIPT_DIR/lib/infer.sh" >&2
  echo "  re-run install-scripts.sh to (re)install the kit helpers." >&2
  exit 2
fi
# shellcheck source=lib/infer.sh
. "$SCRIPT_DIR/lib/infer.sh"

usage() {
  sed -n '2,33p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
  exit 2
}

case "${1:-}" in
  -h|--help) usage ;;
esac
[ "$#" -le 1 ] || usage

MEMORY_DIR="$(infer_memory_dir "$PWD")"

if [ ! -d "$MEMORY_DIR" ]; then
  echo "check-autonomy-scope: no auto-memory dir at $MEMORY_DIR — nothing to check." >&2
  exit 0
fi

# Phrases that make a memory an autonomy memory: it tells the model to keep
# going across items without pausing. Case-insensitive, matched against the
# whole file (frontmatter included — the description is what gets scanned
# for relevance, so a description that says "keep rolling" counts).
# "keep working" is deliberately absent: it appears in ordinary prose ("keep
# working on something else while CI runs") and is not an autonomy grant.
AUTONOMY='keep rolling|keep going|roll(ing)? through|work(ing)? through (the|all|every|each)|don.t stop to ask|without stopping|don.t pause|no need to (ask|pause|check in)|run autonomous|work autonomous|keep (the )?momentum|move (straight )?on to the next'

# Phrases that count as a scope line. Any one of them means the author said
# where the autonomy stops or whose items it covers. "checklist items" on its
# own does NOT count — "keep rolling through checklist items" is the canonical
# unscoped memory (#289); only "THIS brief / THIS phase" style words do.
SCOPE='scope|this brief|the brief|this session.s|this phase|stops? at|where it stops|stop and report|never (an item|work|something) (you|it) (found|noticed)|not permission|does not mean|in-scope|out-of-scope|out of scope'

flagged=0
checked=0
for f in "$MEMORY_DIR"/feedback_*.md; do
  [ -f "$f" ] || continue
  if grep -qiE "$AUTONOMY" "$f"; then
    checked=$((checked + 1))
    if ! grep -qiE "$SCOPE" "$f"; then
      flagged=$((flagged + 1))
      echo "NO SCOPE LINE — $(basename "$f"):"
      echo "  tells the model to keep going (matched: \"$(grep -oiE "$AUTONOMY" "$f" | head -1)\")"
      echo "  but never says whose items or where it stops."
      echo "  → add a scope line: the next item in THIS brief or THIS phase checklist; stops at anything"
      echo "    shared or public, at a new repo or tracker, and at the end of the brief."
      echo "    (see memory-templates/feedback_keep_rolling.md, and #289)"
    fi
  fi
done

if [ "$flagged" -gt 0 ]; then
  echo "check-autonomy-scope: $flagged autonomy memory(ies) without a scope line." >&2
  exit 1
fi

if [ "$checked" -eq 0 ]; then
  echo "check-autonomy-scope: no autonomy memories in $MEMORY_DIR — nothing to check."
  exit 0
fi

echo "check-autonomy-scope: every autonomy memory has a scope line ($checked checked)."
exit 0
