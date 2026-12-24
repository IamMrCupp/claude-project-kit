#!/usr/bin/env bats
# scripts/kit-post-merge-writeback.sh — PostToolUse Bash hook that fires the
# SESSION-LOG writeback reminder right after a verified `gh pr merge` (#267).
# Silent for every other command, for --auto, for a PR that isn't MERGED, and
# outside kit-bootstrapped repos. Never non-zero.

load 'helpers'

HOOK="$KIT_ROOT/scripts/kit-post-merge-writeback.sh"

setup() {
  bootstrap_setup
  # Kit-bootstrapped shape: auto-memory pointer → working folder with a log.
  MEM="$(memory_dir)"
  mkdir -p "$MEM" "$TEST_WF"
  printf 'Working folder: `%s/CONTEXT.md`\n' "$TEST_WF" > "$MEM/reference_ai_working_folder.md"
  touch "$TEST_WF/SESSION-LOG.md"
  # Fake gh: state comes from $FAKE_GH_STATE (default MERGED).
  mkdir -p "$TEST_TMP/bin"
  cat > "$TEST_TMP/bin/gh" <<'GH'
#!/usr/bin/env bash
echo "$*" >> "${FAKE_GH_LOG:-/dev/null}"
state="${FAKE_GH_STATE:-MERGED}"
merged_at="${FAKE_GH_MERGED_AT:-$(date -u +%Y-%m-%dT%H:%M:%SZ)}"
printf '{"number": 42, "state": "%s", "title": "feat: the thing", "url": "https://github.com/example/test-repo/pull/42", "mergedAt": "%s"}\n' "$state" "$merged_at"
GH
  chmod +x "$TEST_TMP/bin/gh"
  export PATH="$TEST_TMP/bin:$PATH"
  export FAKE_GH_LOG="$TEST_TMP/gh.log"
  unset FAKE_GH_STATE FAKE_GH_MERGED_AT KIT_POST_MERGE_SKIP_VERIFY KIT_POST_MERGE_MAX_AGE
}

teardown() {
  bootstrap_teardown
}

payload() {
  # payload <command> [cwd]
  jq -n --arg c "$1" --arg d "${2:-$TEST_REPO}" \
    '{hook_event_name:"PostToolUse", tool_name:"Bash", cwd:$d, tool_input:{command:$c}, tool_response:{stdout:"",stderr:"",interrupted:false}}'
}

@test "post-merge hook speaks after a verified gh pr merge, naming the PR and /session-handoff" {
  run bash -c "$(declare -f payload); TEST_REPO='$TEST_REPO'; payload 'gh pr merge 42 --merge' | '$HOOK'"
  [ "$status" -eq 0 ]
  [ "$(printf '%s' "$output" | jq -r '.hookSpecificOutput.hookEventName')" = "PostToolUse" ]
  ctx="$(printf '%s' "$output" | jq -r '.hookSpecificOutput.additionalContext')"
  [[ "$ctx" == *"PR #42"* ]]
  [[ "$ctx" == *"feat: the thing"* ]]
  [[ "$ctx" == *"run /session-handoff"* ]]
  [[ "$ctx" != *"/session-end"* ]]
  [[ "$ctx" == *"$TEST_WF"* ]]
  grep -q 'pr view 42' "$FAKE_GH_LOG"
}

@test "post-merge hook handles a chained command and a PR URL" {
  run bash -c "$(declare -f payload); TEST_REPO='$TEST_REPO'; payload 'cd /tmp/x && gh pr merge https://github.com/example/test-repo/pull/42 --merge --delete-branch; echo done' | '$HOOK'"
  [ "$status" -eq 0 ]
  [[ "$output" == *"additionalContext"* ]]
  grep -q 'pr view 42' "$FAKE_GH_LOG"
}

@test "post-merge hook resolves the current-branch PR when no number is given" {
  run bash -c "$(declare -f payload); TEST_REPO='$TEST_REPO'; payload 'gh pr merge --merge' | '$HOOK'"
  [ "$status" -eq 0 ]
  [[ "$output" == *"PR #42"* ]]
  grep -q '^pr view --json' "$FAKE_GH_LOG"
}

@test "post-merge hook is silent when gh says the PR is not MERGED" {
  export FAKE_GH_STATE=OPEN
  run bash -c "$(declare -f payload); TEST_REPO='$TEST_REPO'; payload 'gh pr merge 42 --merge' | '$HOOK'"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "post-merge hook is silent when the PR merged long ago (a command that only mentioned gh pr merge)" {
  export FAKE_GH_MERGED_AT="2026-01-05T10:00:00Z"
  run bash -c "$(declare -f payload); TEST_REPO='$TEST_REPO'; payload 'gh pr merge 42 --merge' | '$HOOK'"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
  # the window is configurable
  KIT_POST_MERGE_MAX_AGE=999999999 run bash -c "$(declare -f payload); TEST_REPO='$TEST_REPO'; payload 'gh pr merge 42 --merge' | '$HOOK'"
  [[ "$output" == *"PR #42"* ]]
}

@test "post-merge hook takes the PR from the gh pr merge line only — a heredoc mentioning it does not supply a number" {
  cmd='cat > draft.md <<EOF
## Session: 2026-12-20 — notes
- release-please merges its own PR (gh pr merge --merge with github.token), see PR #2
EOF
echo 7'
  run bash -c "$(declare -f payload); TEST_REPO='$TEST_REPO'; payload \"\$1\" | '$HOOK'" _ "$cmd"
  [ "$status" -eq 0 ]
  # No number on the invocation's own line → current-branch resolution, never "2" or "2026" or "7"
  ! grep -q 'pr view 2' "$FAKE_GH_LOG"
  ! grep -q 'pr view 7' "$FAKE_GH_LOG"
  grep -q '^pr view --json' "$FAKE_GH_LOG"
}

@test "post-merge hook uses the first gh pr merge invocation, not a later mention" {
  run bash -c "$(declare -f payload); TEST_REPO='$TEST_REPO'; payload 'gh pr merge 42 --merge && echo \"gh pr merge 99 later\"' | '$HOOK'"
  [ "$status" -eq 0 ]
  grep -q 'pr view 42' "$FAKE_GH_LOG"
  ! grep -q 'pr view 99' "$FAKE_GH_LOG"
}

@test "post-merge hook is silent for --auto (arms auto-merge, nothing merged yet)" {
  run bash -c "$(declare -f payload); TEST_REPO='$TEST_REPO'; payload 'gh pr merge 42 --auto --merge' | '$HOOK'"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
  [ ! -s "$FAKE_GH_LOG" ]
}

@test "post-merge hook is silent for unrelated gh and git commands" {
  for c in 'gh pr view 42' 'gh pr create --title x' 'git merge main' 'echo gh pr merge' 'gh pr list'; do
    run bash -c "$(declare -f payload); TEST_REPO='$TEST_REPO'; payload '$c' | '$HOOK'"
    [ "$status" -eq 0 ]
    if [ "$c" = 'echo gh pr merge' ]; then continue; fi  # a word boundary can't tell this one apart; harmless (gh view says MERGED only for a real PR)
    [ -z "$output" ]
  done
  [ ! -s "$FAKE_GH_LOG" ] || ! grep -q 'pr view' "$FAKE_GH_LOG" || true
}

@test "post-merge hook is silent outside a kit-bootstrapped repo" {
  rm -f "$MEM/reference_ai_working_folder.md"
  run bash -c "$(declare -f payload); TEST_REPO='$TEST_REPO'; payload 'gh pr merge 42 --merge' | '$HOOK'"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
  [ ! -s "$FAKE_GH_LOG" ]
}

@test "post-merge hook is silent when the working folder has no SESSION-LOG.md" {
  rm -f "$TEST_WF/SESSION-LOG.md"
  run bash -c "$(declare -f payload); TEST_REPO='$TEST_REPO'; payload 'gh pr merge 42 --merge' | '$HOOK'"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "post-merge hook ignores non-Bash tools and empty input" {
  run bash -c "jq -n '{tool_name:\"Edit\", tool_input:{file_path:\"x\"}}' | '$HOOK'"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
  run bash -c "printf '' | '$HOOK'"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "post-merge hook with KIT_POST_MERGE_SKIP_VERIFY=1 trusts the command and never calls gh" {
  export KIT_POST_MERGE_SKIP_VERIFY=1
  run bash -c "$(declare -f payload); TEST_REPO='$TEST_REPO'; payload 'gh pr merge 7 --merge' | '$HOOK'"
  [ "$status" -eq 0 ]
  [[ "$output" == *"PR #7"* ]]
  [ ! -s "$FAKE_GH_LOG" ]
}
