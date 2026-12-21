#!/usr/bin/env bash
# claude-project-kit hook — block Edit/Write/MultiEdit/NotebookEdit on
# protected branches (default: main, master).
# Wired in ~/.claude/settings.json as a PreToolUse hook with matcher
# "Edit|Write|MultiEdit|NotebookEdit". Receives Claude Code tool input as
# JSON on stdin; outputs a deny decision JSON on stdout if the edit targets
# a tracked file on a protected branch, otherwise exits silently.
#
# Behavior:
#   - Only fires when tool_name is Edit / Write / MultiEdit / NotebookEdit.
#   - file_path (or notebook_path for NotebookEdit) must resolve into a git
#     work-tree. Files outside any git repo (private working folders at
#     ~/Documents/Claude/Projects/<repo>/...) are always allowed — they're
#     deliberately untracked.
#   - Current branch of the resolved work-tree is checked against the
#     protected list. Match → deny; no match → allow.
#   - Walks up from $FILE_PATH to find an existing ancestor dir before
#     asking git, so new-file paths (Write creating a fresh file) work.
#   - Stale-branch check (#257): a feature branch whose work has already
#     merged into origin/<default> is closed for new work — edits there
#     should start from a fresh branch off updated main. The branch is
#     "stale" when HEAD is an ancestor of origin/<default> AND either a
#     merge commit on origin/<default> has HEAD as a merged-in parent, or
#     the branch's upstream is gone (deleted after merge). A fresh branch
#     just cut from main is also an ancestor but matches neither, so it is
#     never blocked. Squash-merged branches are not detected (their commits
#     aren't on main); the kit merges with merge commits. The check reads
#     origin/<default> as last fetched; to keep it fresh without ever
#     waiting on the network, a background fetch is kicked off when
#     FETCH_HEAD is older than 60s (first edit after a merge may pass, the
#     next one sees the merge).
#
# Configurable:
#   KIT_PROTECTED_BRANCHES (env, default "main master")
#     Space-separated branch names to block. Override per-session if you
#     genuinely need to edit on main (very rare — the hook exists because
#     "I'll just be careful" historically didn't hold).
#   KIT_DEFAULT_BRANCH (env, default: origin/HEAD, else main)
#     The branch the stale check compares against (as origin/<name>).
#   KIT_ALLOW_STALE_BRANCH_EDITS=1 (env)
#     Skip the stale-branch check (deliberate follow-up on a merged branch).
#   KIT_STALE_FETCH=0 (env)
#     Never spawn the background fetch (tests; offline).
#
# Triggered by claude-project-kit issue #248 (sibling to #236 commit-format
# hook). Memory + slash-command guards (#204 / #222) cover the rule as
# guidance, but the harness only enforces what hooks reject. Pattern
# surfaced as 3+ sessions opening on main since v1.0.0 shipped.

set -uo pipefail

INPUT="$(cat)"
TOOL_NAME=$(printf '%s' "$INPUT" | jq -r '.tool_name // empty' 2>/dev/null || printf '')
case "$TOOL_NAME" in
  Edit|Write|MultiEdit|NotebookEdit) ;;
  *) exit 0 ;;
esac

FILE_PATH=$(printf '%s' "$INPUT" \
  | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' 2>/dev/null \
  || printf '')
[ -n "$FILE_PATH" ] || exit 0

# Walk up from $FILE_PATH to find an existing ancestor directory before
# asking git. Handles both "edit existing file" (dir = dirname of file) and
# "Write a new file under a fresh subdir" (walk up until something exists).
DIR="$FILE_PATH"
while [ ! -d "$DIR" ] && [ "$DIR" != "/" ] && [ -n "$DIR" ]; do
  DIR=$(dirname "$DIR")
done
[ -d "$DIR" ] || exit 0

GIT_ROOT=$(git -C "$DIR" rev-parse --show-toplevel 2>/dev/null || true)
[ -n "$GIT_ROOT" ] || exit 0   # outside any git repo — allow

BRANCH=$(git -C "$GIT_ROOT" rev-parse --abbrev-ref HEAD 2>/dev/null || true)
[ -n "$BRANCH" ] || exit 0     # detached HEAD or unborn — don't block

PROTECTED="${KIT_PROTECTED_BRANCHES-main master}"
[ -n "$PROTECTED" ] || exit 0  # user explicitly opted out for this session

for p in $PROTECTED; do
  if [ "$BRANCH" = "$p" ]; then
    reason="Blocked by claude-project-kit branch-first hook: editing on protected branch '$BRANCH' in $GIT_ROOT. The kit's CONVENTIONS.md and feedback_no_work_on_main memory require a feature branch before any edit to tracked files. Create one and switch: 'git checkout -b <type>/<slug>' (feat/, fix/, docs/, ci/, chore/). Read-only work and edits to files outside any git repo (e.g. private working folders) are not blocked. To override for this session, set KIT_PROTECTED_BRANCHES to a list that excludes '$BRANCH' (or to empty to disable entirely)."
    jq -n --arg r "$reason" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:$r}}'
    exit 0
  fi
done

# ── Stale post-merge branch (#257) ────────────────────────────────────────
[ "${KIT_ALLOW_STALE_BRANCH_EDITS:-0}" = "1" ] && exit 0
[ "$BRANCH" = "HEAD" ] && exit 0   # detached (app worktrees, bisects) — no branch to be stale

DEFAULT_BRANCH="${KIT_DEFAULT_BRANCH:-}"
if [ -z "$DEFAULT_BRANCH" ]; then
  DEFAULT_BRANCH="$(git -C "$GIT_ROOT" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|^origin/||' || true)"
fi
DEFAULT_BRANCH="${DEFAULT_BRANCH:-main}"
REF="origin/$DEFAULT_BRANCH"

# Keep origin/<default> fresh without ever blocking an edit on the network:
# fetch in the background, at most once a minute, fully detached.
if [ "${KIT_STALE_FETCH:-1}" != "0" ] && git -C "$GIT_ROOT" remote get-url origin >/dev/null 2>&1; then
  fetch_head="$(git -C "$GIT_ROOT" rev-parse --git-path FETCH_HEAD 2>/dev/null || true)"
  now="$(date +%s)"
  last=0
  if [ -n "$fetch_head" ] && [ -f "$fetch_head" ]; then
    last="$(stat -f %m "$fetch_head" 2>/dev/null || stat -c %Y "$fetch_head" 2>/dev/null || echo 0)"
  fi
  if [ $((now - last)) -gt 60 ]; then
    ( git -C "$GIT_ROOT" fetch -q --no-tags origin "$DEFAULT_BRANCH" </dev/null >/dev/null 2>&1 & ) 2>/dev/null
  fi
fi

git -C "$GIT_ROOT" rev-parse --verify -q "$REF^{commit}" >/dev/null 2>&1 || exit 0   # no remote ref — allow
HEAD_SHA="$(git -C "$GIT_ROOT" rev-parse HEAD 2>/dev/null || true)"
[ -n "$HEAD_SHA" ] || exit 0
[ "$HEAD_SHA" = "$(git -C "$GIT_ROOT" rev-parse "$REF")" ] && exit 0         # fresh branch at main's tip
git -C "$GIT_ROOT" merge-base --is-ancestor HEAD "$REF" 2>/dev/null || exit 0  # in-progress work — allow

# Ancestor of main: merged branch, or a fresh branch cut from an older main?
# A merged branch's HEAD is a merged-in (non-first) parent of a merge commit
# on main; a fresh branch's HEAD sits on main's first-parent line.
merged_in="$(git -C "$GIT_ROOT" log --merges -n 500 --format='%h %P' "$REF" 2>/dev/null   | awk -v h="$HEAD_SHA" '{ for (i = 3; i <= NF; i++) if ($i == h) { print $1; exit } }')"
track="$(git -C "$GIT_ROOT" for-each-ref --format='%(upstream:track)' "refs/heads/$BRANCH" 2>/dev/null || true)"
if [ -z "$merged_in" ] && [ "$track" != "[gone]" ]; then
  exit 0
fi

why="its commits are already on $REF"
[ -n "$merged_in" ] && why="$why (merge $merged_in)"
[ "$track" = "[gone]" ] && why="$why and its remote branch is gone"
reason="Blocked by claude-project-kit branch-first hook: '$BRANCH' in $GIT_ROOT is a stale post-merge branch — $why. New work starts from a fresh branch off updated $DEFAULT_BRANCH: 'git checkout $DEFAULT_BRANCH && git pull --ff-only && git checkout -b <type>/<slug>' (feedback_no_push_after_merge + feedback_branch_base). For a deliberate follow-up on this branch, set KIT_ALLOW_STALE_BRANCH_EDITS=1 for the session."
jq -n --arg r "$reason" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:$r}}'
exit 0
