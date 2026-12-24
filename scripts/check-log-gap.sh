#!/usr/bin/env bash
# check-log-gap.sh — flag when SESSION-LOG.md has fallen behind the default
# branch: commits landed on main after the newest `## Session:` entry.
#
# Background (#263): a downstream project shipped ten working days — four
# merged PRs, three releases, a whole model printed and in use — with no
# SESSION-LOG entry. CONTEXT.md and the checklist were reconciled later from
# the tree; the log could not be, because it holds what only lived in the
# conversation. Nothing compared "what the log says happened" with "what the
# repo says happened". This lint is that comparison. (#264 made "a PR merged"
# the writeback trigger and kit-post-merge-writeback.sh fires it; this is the
# backstop that notices when the trigger was missed.)
#
# This is a READ-ONLY lint. It never edits anything, never fetches. It exits:
#   0  — the log is current (or nothing to compare: no working folder, no
#        log, no dated entry, no git history, no default branch to read)
#   1  — commits on the default branch are dated after the newest entry
#   2  — usage error
#
# Usage:
#   check-log-gap.sh [WORKING_FOLDER]
#
# WORKING_FOLDER defaults to the folder inferred from $PWD (the same
# auto-memory pointer every kit helper uses). The repo is $PWD's repo root.
#
# What counts as a gap: a commit on origin/<default> (fallback: local main /
# master) whose committer date is a later calendar day than the newest
# `## Session: YYYY-MM-DD` heading. Same-day commits never count — the entry
# for today's merges is written at today's session end. Release automation's
# own commits (release-please's `chore(main): release …` and its merge) are
# ignored: they follow a merge the log already owes an entry for, and they
# land on their own clock. Compared against the remote-tracking ref as last
# fetched, not HEAD — a feature branch lies about main, and an unfetched
# remote only under-reports, which keeps the bias toward silence.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ ! -f "$SCRIPT_DIR/lib/infer.sh" ]; then
  echo "check-log-gap: missing shared lib at $SCRIPT_DIR/lib/infer.sh" >&2
  echo "  re-run install-scripts.sh to (re)install the kit helpers." >&2
  exit 2
fi
# shellcheck source=lib/infer.sh
. "$SCRIPT_DIR/lib/infer.sh"

usage() {
  echo "usage: check-log-gap.sh [WORKING_FOLDER]" >&2
  exit 2
}

case "${1:-}" in
  -h|--help) usage ;;
esac
[ "$#" -le 1 ] || usage

WORKING_FOLDER="${1:-$(infer_working_folder "$PWD")}"
if [ -z "$WORKING_FOLDER" ] || [ ! -f "$WORKING_FOLDER/SESSION-LOG.md" ]; then
  echo "check-log-gap: no SESSION-LOG.md to compare — nothing to check."
  exit 0
fi
LOG="$WORKING_FOLDER/SESSION-LOG.md"

newest_entry="$(grep -oE '^## Session: [0-9]{4}-[0-9]{2}-[0-9]{2}' "$LOG" 2>/dev/null \
  | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' | sort | tail -1 || true)"
if [ -z "$newest_entry" ]; then
  echo "check-log-gap: no dated '## Session:' entry in $LOG — nothing to compare."
  exit 0
fi

REPO="$(find_repo_root "$PWD")"
if ! git -C "$REPO" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "check-log-gap: $REPO is not a git repo — nothing to compare."
  exit 0
fi

# The default branch as the remote knows it; local main/master as a fallback.
ref=""
default_branch="$(git -C "$REPO" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|^origin/||' || true)"
for candidate in ${default_branch:+"origin/$default_branch"} origin/main origin/master main master; do
  if git -C "$REPO" rev-parse --verify -q "$candidate^{commit}" >/dev/null 2>&1; then
    ref="$candidate"
    break
  fi
done
if [ -z "$ref" ]; then
  echo "check-log-gap: no default branch to read in $REPO — nothing to compare."
  exit 0
fi

# Commits dated strictly after the newest entry, minus release automation.
# %cs = committer date YYYY-MM-DD; %s = subject.
later="$(git -C "$REPO" log --since="${newest_entry}T23:59:59" --format='%cs%x09%s' "$ref" 2>/dev/null \
  | awk -F'\t' -v d="$newest_entry" '$1 > d' \
  | grep -vE $'\t(chore\\(main\\): release |Merge pull request #[0-9]+ from [^ ]*release-please)' || true)"

if [ -z "$later" ]; then
  echo "check-log-gap: SESSION-LOG.md is current (newest entry $newest_entry; nothing on $ref dated after it)."
  exit 0
fi

count="$(printf '%s\n' "$later" | grep -c . || true)"
newest_commit="$(printf '%s\n' "$later" | cut -f1 | sort | tail -1)"
prs="$(printf '%s\n' "$later" | grep -oE 'Merge pull request #[0-9]+' | grep -oE '#[0-9]+' | sort -u -t'#' -k2,2n | tr '\n' ' ' | sed 's/ $//' || true)"

{
  echo "check-log-gap: SESSION-LOG.md is behind $ref."
  echo "  newest entry:        $newest_entry"
  echo "  commits after it:    $count on $ref (newest $newest_commit)"
  [ -n "$prs" ] && echo "  merged PRs unlogged: $prs"
  echo "  → run /session-handoff to write the entry for that work (/session-end to review it first)."
  echo "    log: $LOG"
} >&2
exit 1
