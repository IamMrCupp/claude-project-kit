#!/usr/bin/env bats
# scripts/block-edit-on-protected-branch.sh — the PreToolUse Edit/Write hook
# that enforces the kit's "branch first" rule (#248 / #204 sibling to #236).
#
# Tests pipe a synthetic Claude Code hook-input JSON to the script and check
# whether it emits a deny-decision JSON (block) or exits silently (allow).
# Coverage matrix:
#   - Tool dispatch (only Edit/Write/MultiEdit/NotebookEdit fire)
#   - Branch dispatch (main, master block by default; feature branches pass)
#   - Working-folder case (files outside any git repo always pass)
#   - KIT_PROTECTED_BRANCHES env override (custom list, empty list)
#   - New-file path (Write creating a file under a not-yet-existing subdir)
#   - Deny message names branch, repo, override env var
#   - Stale post-merge branch (#257): HEAD already merged into origin/<default>
#     blocks; in-progress branches, fresh branches off main, and the
#     KIT_ALLOW_STALE_BRANCH_EDITS override pass

load 'helpers'

HOOK="$KIT_ROOT/scripts/block-edit-on-protected-branch.sh"

setup() {
  # Minimal sandbox — just need a writeable TEST_TMP for git repo fixtures.
  TEST_TMP="$(mktemp -d)"
  export KIT_STALE_FETCH=0   # never touch the network from tests
  unset KIT_ALLOW_STALE_BRANCH_EDITS KIT_DEFAULT_BRANCH
}

teardown() {
  [ -n "${TEST_TMP:-}" ] && rm -rf "$TEST_TMP"
}

# Helper: pipe synthetic hook-input JSON, capture stdout.
hook_decision() {
  local tool="$1"
  local file_path="$2"
  printf '{"tool_name":"%s","tool_input":{"file_path":%s}}' \
    "$tool" \
    "$(printf '%s' "$file_path" | jq -Rs .)" \
    | "$HOOK"
}

decision() {
  hook_decision "$1" "$2" | jq -r '.hookSpecificOutput.permissionDecision // empty' 2>/dev/null
}

# Helper: stage a git repo at $TEST_TMP/repo with current branch set.
# Sets REPO global.
stage_git_repo() {
  local branch="${1:-main}"
  REPO="$TEST_TMP/repo"
  mkdir -p "$REPO"
  git -C "$REPO" init -q -b "$branch"
  git -C "$REPO" -c user.email=t@t -c user.name=t commit --allow-empty -q -m "init"
  # If init -b isn't supported (older git), rename:
  if [ "$(git -C "$REPO" rev-parse --abbrev-ref HEAD)" != "$branch" ]; then
    git -C "$REPO" branch -m "$branch"
  fi
  echo "tracked content" > "$REPO/tracked.md"
  git -C "$REPO" -c user.email=t@t -c user.name=t add tracked.md
  git -C "$REPO" -c user.email=t@t -c user.name=t commit -q -m "add tracked"
}

# --- Smoke ---

@test "hook script exists and is executable" {
  [ -x "$HOOK" ]
}

@test "hook outputs nothing and exits 0 on empty stdin" {
  run bash -c "printf '' | $HOOK"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "hook outputs nothing on benign JSON with no tool_name" {
  run bash -c "printf '%s' '{}' | $HOOK"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

# --- Tool dispatch (only Edit/Write/MultiEdit/NotebookEdit fire) ---

@test "passes through when tool is Bash" {
  stage_git_repo main
  [ -z "$(decision 'Bash' "$REPO/tracked.md")" ]
}

@test "passes through when tool is Read" {
  stage_git_repo main
  [ -z "$(decision 'Read' "$REPO/tracked.md")" ]
}

# --- Block cases (protected branch) ---

@test "blocks Edit on main" {
  stage_git_repo main
  [ "$(decision 'Edit' "$REPO/tracked.md")" = "deny" ]
}

@test "blocks Write on main" {
  stage_git_repo main
  [ "$(decision 'Write' "$REPO/new-file.md")" = "deny" ]
}

@test "blocks MultiEdit on main" {
  stage_git_repo main
  [ "$(decision 'MultiEdit' "$REPO/tracked.md")" = "deny" ]
}

@test "blocks NotebookEdit on main (notebook_path field)" {
  stage_git_repo main
  REPO_PATH="$REPO/nb.ipynb"
  result=$(printf '{"tool_name":"NotebookEdit","tool_input":{"notebook_path":%s}}' \
    "$(printf '%s' "$REPO_PATH" | jq -Rs .)" \
    | "$HOOK" | jq -r '.hookSpecificOutput.permissionDecision // empty')
  [ "$result" = "deny" ]
}

@test "blocks Edit on master" {
  stage_git_repo master
  [ "$(decision 'Edit' "$REPO/tracked.md")" = "deny" ]
}

@test "blocks Write to a new file under a not-yet-existing subdir on main" {
  stage_git_repo main
  # Subdir doesn't exist yet — hook walks up to find existing ancestor.
  [ "$(decision 'Write' "$REPO/new-subdir/nested/file.md")" = "deny" ]
}

# --- Allow cases ---

@test "allows Edit on a feature branch" {
  stage_git_repo feat/some-work
  [ -z "$(decision 'Edit' "$REPO/tracked.md")" ]
}

@test "allows Edit on fix/* branch" {
  stage_git_repo fix/bug
  [ -z "$(decision 'Edit' "$REPO/tracked.md")" ]
}

@test "allows Edit on a file outside any git repo (working-folder case)" {
  # No git init anywhere — simulates ~/Documents/Claude/Projects/<repo>/CONTEXT.md
  WF="$TEST_TMP/wf"
  mkdir -p "$WF"
  echo "context" > "$WF/CONTEXT.md"
  [ -z "$(decision 'Edit' "$WF/CONTEXT.md")" ]
}

@test "allows Write to a brand-new file in a non-git path" {
  WF="$TEST_TMP/wf"
  mkdir -p "$WF"
  [ -z "$(decision 'Write' "$WF/brand-new.md")" ]
}

# --- KIT_PROTECTED_BRANCHES override ---

@test "KIT_PROTECTED_BRANCHES override: custom list ('production') allows main" {
  stage_git_repo main
  result=$(printf '{"tool_name":"Edit","tool_input":{"file_path":%s}}' \
    "$(printf '%s' "$REPO/tracked.md" | jq -Rs .)" \
    | KIT_PROTECTED_BRANCHES="production" "$HOOK" \
    | jq -r '.hookSpecificOutput.permissionDecision // empty')
  [ -z "$result" ]
}

@test "KIT_PROTECTED_BRANCHES override: empty disables hook entirely" {
  stage_git_repo main
  result=$(printf '{"tool_name":"Edit","tool_input":{"file_path":%s}}' \
    "$(printf '%s' "$REPO/tracked.md" | jq -Rs .)" \
    | KIT_PROTECTED_BRANCHES="" "$HOOK" \
    | jq -r '.hookSpecificOutput.permissionDecision // empty')
  [ -z "$result" ]
}

@test "KIT_PROTECTED_BRANCHES override: custom list still blocks listed branches" {
  stage_git_repo production
  result=$(printf '{"tool_name":"Edit","tool_input":{"file_path":%s}}' \
    "$(printf '%s' "$REPO/tracked.md" | jq -Rs .)" \
    | KIT_PROTECTED_BRANCHES="production staging" "$HOOK" \
    | jq -r '.hookSpecificOutput.permissionDecision // empty')
  [ "$result" = "deny" ]
}

# --- Deny message content ---

@test "deny message names the branch, the repo, and the override env var" {
  stage_git_repo main
  reason=$(hook_decision 'Edit' "$REPO/tracked.md" \
    | jq -r '.hookSpecificOutput.permissionDecisionReason')
  [[ "$reason" == *"branch 'main'"* ]]
  [[ "$reason" == *"$REPO"* ]]
  [[ "$reason" == *"feedback_no_work_on_main"* ]]
  [[ "$reason" == *"git checkout -b"* ]]
  [[ "$reason" == *"KIT_PROTECTED_BRANCHES"* ]]
}

# --- Stale post-merge branch (#257) ---

gitc() { git -C "$REPO" -c user.email=t@t -c user.name=t "$@"; }

# Repo with a bare origin, main pushed, origin/HEAD set. Sets REPO.
stage_repo_with_origin() {
  local default="${1:-main}"
  stage_git_repo "$default"
  git init -q --bare "$TEST_TMP/origin.git"
  gitc remote add origin "$TEST_TMP/origin.git"
  gitc push -q -u origin "$default"
  gitc remote set-head origin "$default" >/dev/null 2>&1 || true
}

# Feature branch with one commit, merged into <default> with a merge commit
# (the kit's PR strategy), main pushed, remote branch deleted, branch checked out.
stage_merged_branch() {
  local default="${1:-main}" branch="${2:-feat/done}"
  gitc checkout -q -b "$branch"
  echo "feature" > "$REPO/feature.md"
  gitc add feature.md && gitc commit -q -m "feat: done"
  gitc push -q -u origin "$branch"
  gitc checkout -q "$default"
  gitc merge -q --no-ff -m "Merge pull request #1 from example/$branch" "$branch"
  gitc push -q origin "$default"
  gitc push -q origin --delete "$branch"
  gitc fetch -q -p origin
  gitc checkout -q "$branch"
}

@test "stale: blocks Edit on a branch already merged into origin/main (merge commit)" {
  stage_repo_with_origin main
  stage_merged_branch main feat/done
  [ "$(decision Edit "$REPO/tracked.md")" = "deny" ]
  msg="$(hook_decision Edit "$REPO/tracked.md" | jq -r '.hookSpecificOutput.permissionDecisionReason')"
  [[ "$msg" == *"feat/done"* ]]
  [[ "$msg" == *"stale post-merge branch"* ]]
  [[ "$msg" == *"origin/main"* ]]
  [[ "$msg" == *"KIT_ALLOW_STALE_BRANCH_EDITS"* ]]
}

@test "stale: blocks when the merge is on origin/main but the remote branch still exists" {
  stage_repo_with_origin main
  gitc checkout -q -b feat/kept
  echo x > "$REPO/x.md"; gitc add x.md; gitc commit -q -m "feat: x"
  gitc push -q -u origin feat/kept
  gitc checkout -q main
  gitc merge -q --no-ff -m "Merge pull request #2 from example/feat/kept" feat/kept
  gitc push -q origin main
  gitc checkout -q feat/kept
  [ "$(decision Edit "$REPO/tracked.md")" = "deny" ]
}

@test "stale: allows a branch with commits not yet on origin/main (in-progress work)" {
  stage_repo_with_origin main
  gitc checkout -q -b feat/wip
  echo wip > "$REPO/wip.md"; gitc add wip.md; gitc commit -q -m "wip"
  [ -z "$(decision Edit "$REPO/tracked.md")" ]
}

@test "stale: allows a fresh branch just cut from main (HEAD == origin/main)" {
  stage_repo_with_origin main
  gitc checkout -q -b feat/fresh
  [ -z "$(decision Edit "$REPO/tracked.md")" ]
}

@test "stale: allows a fresh branch cut from an older main (HEAD behind origin/main on the first-parent line)" {
  stage_repo_with_origin main
  gitc checkout -q -b feat/behind
  gitc checkout -q main
  gitc commit -q --allow-empty -m "chore: main moved on"
  gitc push -q origin main
  gitc checkout -q feat/behind
  [ -z "$(decision Edit "$REPO/tracked.md")" ]
}

@test "stale: allows a detached HEAD parked on a merged commit" {
  stage_repo_with_origin main
  stage_merged_branch main feat/done
  gitc checkout -q --detach
  [ -z "$(decision Edit "$REPO/tracked.md")" ]
}

@test "stale: allows when there is no origin remote at all" {
  stage_git_repo main
  gitc checkout -q -b feat/local
  [ -z "$(decision Edit "$REPO/tracked.md")" ]
}

@test "stale: KIT_ALLOW_STALE_BRANCH_EDITS=1 allows a deliberate follow-up on a merged branch" {
  stage_repo_with_origin main
  stage_merged_branch main feat/done
  KIT_ALLOW_STALE_BRANCH_EDITS=1 run bash -c "printf '{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$REPO/tracked.md\"}}' | '$HOOK'"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "stale: KIT_DEFAULT_BRANCH picks the branch to compare against (trunk)" {
  stage_repo_with_origin trunk
  stage_merged_branch trunk feat/done
  KIT_PROTECTED_BRANCHES="trunk" KIT_DEFAULT_BRANCH=trunk run bash -c "printf '{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$REPO/tracked.md\"}}' | '$HOOK' | jq -r '.hookSpecificOutput.permissionDecision'"
  [ "$output" = "deny" ]
}

@test "stale: the protected-branch check still wins on main itself" {
  stage_repo_with_origin main
  [ "$(decision Edit "$REPO/tracked.md")" = "deny" ]
  msg="$(hook_decision Edit "$REPO/tracked.md" | jq -r '.hookSpecificOutput.permissionDecisionReason')"
  [[ "$msg" == *"protected branch 'main'"* ]]
}
