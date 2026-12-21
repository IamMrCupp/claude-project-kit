#!/usr/bin/env bash
# claude-project-kit hook — SESSION-LOG writeback reminder after `gh pr merge`.
# Wired in ~/.claude/settings.json as a PostToolUse Bash hook (#267).
#
# Why: #264 made "a merged PR" the trigger for writing the SESSION-LOG entry,
# because a long-running session has no moment that feels like the end. But
# the trigger was still a human remembering to run /session-end — the same
# class of thing that produced the ten-day gap in #263. This hook fires at
# the one moment the branch name, PR number, commit list and reasoning are
# all still in front of the model, and says so.
#
# Behaviour:
#   - Reads the PostToolUse JSON on stdin. Only a Bash command that runs
#     `gh pr merge` (without --auto, which only arms GitHub's auto-merge) is
#     of interest; everything else exits 0 silently.
#   - PostToolUse fires only after a successful tool call (a non-zero exit
#     goes to PostToolUseFailure), and the hook still verifies with
#     `gh pr view --json state` that the PR is MERGED before speaking —
#     the payload carries no exit code, so the state check is the contract.
#   - Only speaks inside a kit-bootstrapped repo (one whose auto-memory
#     points at a working folder with a SESSION-LOG.md). Elsewhere: silent.
#   - Output is a PostToolUse `additionalContext` block, so the reminder
#     lands next to the tool result for the model to act on. Exit 0 always;
#     a reminder must never break the merge that just happened.
#
# Env:
#   KIT_POST_MERGE_SKIP_VERIFY=1   trust the command, skip the gh state check
#                                  (tests; offline).

set -uo pipefail

command -v jq >/dev/null 2>&1 || exit 0

INPUT="$(cat 2>/dev/null || true)"
[ -n "$INPUT" ] || exit 0

tool_name="$(printf '%s' "$INPUT" | jq -r '.tool_name // empty' 2>/dev/null || true)"
[ "$tool_name" = "Bash" ] || [ -z "$tool_name" ] || exit 0

cmd="$(printf '%s' "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null || true)"
[ -n "$cmd" ] || exit 0

# `gh pr merge` anywhere in the command (chains like `cd x && gh pr merge 5`
# are the common shape). `--auto` arms GitHub's auto-merge; nothing merged yet.
grep -qE '(^|[^[:alnum:]_-])gh[[:space:]]+pr[[:space:]]+merge([[:space:]]|$)' <<< "$cmd" || exit 0
grep -qE -- '(^|[[:space:]])--auto([[:space:]]|$)' <<< "$cmd" && exit 0

# The merge's arguments: everything after `gh pr merge` up to a shell
# operator. The first bare number or PR URL names the PR; none → the PR of
# the current branch, which gh resolves itself.
args="$(printf '%s' "$cmd" | sed -E 's/.*gh[[:space:]]+pr[[:space:]]+merge//; s/(&&|\|\||;|\|).*$//')"
pr=""
for tok in $args; do
  case "$tok" in
    --*) ;;
    [0-9]*) pr="$tok"; break ;;
    http*://*/pull/*) pr="${tok##*/pull/}"; pr="${pr%%[^0-9]*}"; break ;;
  esac
done

# Kit repo? Resolve the working folder the same way the slash commands do.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ -f "$SCRIPT_DIR/lib/infer.sh" ] || exit 0
# shellcheck source=lib/infer.sh
. "$SCRIPT_DIR/lib/infer.sh"
cwd="$(printf '%s' "$INPUT" | jq -r '.cwd // empty' 2>/dev/null || true)"
[ -n "$cwd" ] && [ -d "$cwd" ] || cwd="$PWD"
wf="$(infer_working_folder "$cwd")"
[ -n "$wf" ] && [ -f "$wf/SESSION-LOG.md" ] || exit 0

# Confirm the merge actually happened.
title=""
url=""
if [ "${KIT_POST_MERGE_SKIP_VERIFY:-0}" != "1" ]; then
  command -v gh >/dev/null 2>&1 || exit 0
  view="$(cd "$cwd" && gh pr view ${pr:+"$pr"} --json number,state,title,url 2>/dev/null)" || exit 0
  [ "$(printf '%s' "$view" | jq -r '.state // empty')" = "MERGED" ] || exit 0
  pr="$(printf '%s' "$view" | jq -r '.number // empty')"
  title="$(printf '%s' "$view" | jq -r '.title // empty')"
  url="$(printf '%s' "$view" | jq -r '.url // empty')"
fi

label="PR${pr:+ #$pr}"
[ -n "$title" ] && label="$label — $title"

msg="$label just merged. That is the SESSION-LOG writeback trigger (kit rule: a merged PR, not \"the session is over\").
Draft the entry now, while the branch, PR, commit list and reasoning are still in front of you:
run /session-end — it drafts the SESSION-LOG.md entry and CONTEXT.md status update and waits for a yes before writing.
Working folder: $wf${url:+
PR: $url}"

jq -n --arg m "$msg" '{hookSpecificOutput:{hookEventName:"PostToolUse",additionalContext:$m}}'
exit 0
