#!/usr/bin/env bats
# scripts/sync-rules.sh and its bootstrap wiring — mirror the feedback_*
# auto-memory rules into a kit-managed block in <repo>/CLAUDE.local.md (#298).
# Claude Code 2.1.348 stopped presenting MEMORY.md as instructions to follow
# exactly; CLAUDE.md-family files are where strict rules now belong.

load 'helpers'

SYNC_RULES="$KIT_ROOT/scripts/sync-rules.sh"
START_PREFIX="<!-- claude-project-kit rules — managed block START"
END_MARKER="<!-- claude-project-kit rules — managed block END -->"

setup() {
  bootstrap_setup
  MEM="$(memory_dir)"
  mkdir -p "$MEM"
}

teardown() {
  bootstrap_teardown
}

write_rule() {
  # write_rule <file> <name> <description>
  printf -- '---\nname: %s\ndescription: %s\ntype: feedback\n---\n\nBody of %s.\n' "$2" "$3" "$2" > "$MEM/$1"
}

@test "sync-rules.sh -h prints usage" {
  run "$SYNC_RULES" -h
  [ "$status" -eq 0 ]
  [[ "$output" == *"Usage: sync-rules.sh"* ]]
  [[ "$output" == *"--memory-dir"* ]]
  [[ "$output" == *"--dry-run"* ]]
}

@test "sync-rules.sh errors on unknown flag" {
  run "$SYNC_RULES" --bogus
  [ "$status" -ne 0 ]
  [[ "$output" == *"unknown option"* ]]
}

@test "sync-rules.sh errors when the memory dir does not exist" {
  run "$SYNC_RULES" --memory-dir "$TEST_TMP/nope"
  [ "$status" -eq 1 ]
  [[ "$output" == *"auto-memory directory not found"* ]]
}

@test "sync-rules.sh infers the memory dir from the repo and creates CLAUDE.local.md" {
  write_rule feedback_merge_strategy.md "Merge strategy" "Always merge commits; never squash or rebase."
  run "$SYNC_RULES"
  [ "$status" -eq 0 ]
  [ -f "$TEST_REPO/CLAUDE.local.md" ]
  grep -Fq "$START_PREFIX" "$TEST_REPO/CLAUDE.local.md"
  grep -Fq "$END_MARKER" "$TEST_REPO/CLAUDE.local.md"
  grep -Fq -- '- **Merge strategy** — Always merge commits; never squash or rebase. (`feedback_merge_strategy.md`)' "$TEST_REPO/CLAUDE.local.md"
}

@test "sync-rules.sh lists only feedback_* files, sorted, and skips ones without a description" {
  write_rule feedback_zeta.md "Zeta" "Zeta rule."
  write_rule feedback_alpha.md "Alpha" "Alpha rule."
  printf -- '---\nname: No desc\ntype: feedback\n---\nbody\n' > "$MEM/feedback_nodesc.md"
  write_rule project_current.md "Project" "Not a rule."
  write_rule reference_ci.md "CI" "Not a rule either."
  run "$SYNC_RULES"
  [ "$status" -eq 0 ]
  run grep -c '^- ' "$TEST_REPO/CLAUDE.local.md"
  [ "$output" -eq 2 ]
  first="$(grep -n 'Alpha rule' "$TEST_REPO/CLAUDE.local.md" | cut -d: -f1)"
  second="$(grep -n 'Zeta rule' "$TEST_REPO/CLAUDE.local.md" | cut -d: -f1)"
  [ "$first" -lt "$second" ]
  run grep -q 'Not a rule' "$TEST_REPO/CLAUDE.local.md"
  [ "$status" -ne 0 ]
}

@test "sync-rules.sh is a no-op on re-run" {
  write_rule feedback_a.md "A" "Rule A."
  "$SYNC_RULES" >/dev/null
  before="$(cat "$TEST_REPO/CLAUDE.local.md")"
  run "$SYNC_RULES"
  [ "$status" -eq 0 ]
  [[ "$output" == *"no change"* ]]
  [ "$(cat "$TEST_REPO/CLAUDE.local.md")" = "$before" ]
}

@test "sync-rules.sh keeps user text before and after the block byte-identical" {
  write_rule feedback_a.md "A" "Rule A."
  printf 'my own notes\nline two\n' > "$TEST_REPO/CLAUDE.local.md"
  "$SYNC_RULES" >/dev/null
  printf 'trailing note\n' >> "$TEST_REPO/CLAUDE.local.md"
  write_rule feedback_a.md "A" "Rule A, changed."
  run "$SYNC_RULES"
  [ "$status" -eq 0 ]
  [[ "$output" == *"Updated the rules block"* ]]
  [ "$(sed -n 1p "$TEST_REPO/CLAUDE.local.md")" = "my own notes" ]
  [ "$(sed -n 2p "$TEST_REPO/CLAUDE.local.md")" = "line two" ]
  [ "$(tail -n 1 "$TEST_REPO/CLAUDE.local.md")" = "trailing note" ]
  grep -Fq 'Rule A, changed.' "$TEST_REPO/CLAUDE.local.md"
  run grep -Fq 'Rule A. (' "$TEST_REPO/CLAUDE.local.md"
  [ "$status" -ne 0 ]
  run grep -c "$START_PREFIX" "$TEST_REPO/CLAUDE.local.md"
  [ "$output" -eq 1 ]
}

@test "sync-rules.sh --dry-run prints the block and writes nothing" {
  write_rule feedback_a.md "A" "Rule A."
  run "$SYNC_RULES" --dry-run
  [ "$status" -eq 0 ]
  [[ "$output" == *"Would create"* ]]
  [[ "$output" == *"Rule A."* ]]
  [ ! -e "$TEST_REPO/CLAUDE.local.md" ]
}

@test "sync-rules.sh does nothing when there are no feedback rules" {
  write_rule project_current.md "Project" "Not a rule."
  run "$SYNC_RULES"
  [ "$status" -eq 0 ]
  [[ "$output" == *"nothing to mirror"* ]]
  [ ! -e "$TEST_REPO/CLAUDE.local.md" ]
}

@test "sync-rules.sh warns when CLAUDE.local.md is not git-ignored, and about AGENTS.md" {
  write_rule feedback_a.md "A" "Rule A."
  touch "$TEST_REPO/AGENTS.md"
  run "$SYNC_RULES"
  [ "$status" -eq 0 ]
  [[ "$output" == *"not git-ignored"* ]]
  [[ "$output" == *"claude-md-and-agents-md"* ]]
}

@test "sync-rules.sh in a linked worktree reads the main checkout's memory and writes into the worktree" {
  write_rule feedback_a.md "A" "Rule A."
  git -C "$TEST_REPO" -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m init
  git -C "$TEST_REPO" worktree add -q "$TEST_TMP/wt" -b wt-branch
  cd "$TEST_TMP/wt"
  run "$SYNC_RULES"
  [ "$status" -eq 0 ]
  [ -f "$TEST_TMP/wt/CLAUDE.local.md" ]
  grep -Fq 'Rule A.' "$TEST_TMP/wt/CLAUDE.local.md"
  [ ! -e "$TEST_REPO/CLAUDE.local.md" ]
}

@test "sync-rules.sh refuses to rebuild when the END marker is missing and leaves the file alone" {
  write_rule feedback_a.md "A" "Rule A."
  "$SYNC_RULES" >/dev/null
  grep -Fv "$END_MARKER" "$TEST_REPO/CLAUDE.local.md" > "$TEST_TMP/broken"
  printf 'USER TRAILING NOTE\n' >> "$TEST_TMP/broken"
  cp "$TEST_TMP/broken" "$TEST_REPO/CLAUDE.local.md"
  write_rule feedback_b.md "B" "Rule B."
  run "$SYNC_RULES"
  [ "$status" -eq 1 ]
  [[ "$output" == *"no END marker"* ]]
  cmp -s "$TEST_TMP/broken" "$TEST_REPO/CLAUDE.local.md"
}

@test "sync-rules.sh adds CLAUDE.local.md to .git/info/exclude when it is not git-ignored (once)" {
  write_rule feedback_a.md "A" "Rule A."
  run "$SYNC_RULES"
  [ "$status" -eq 0 ]
  [[ "$output" == *"info/exclude"* ]]
  git -C "$TEST_REPO" check-ignore -q CLAUDE.local.md
  "$SYNC_RULES" >/dev/null
  [ "$(grep -c '^CLAUDE.local.md$' "$TEST_REPO/.git/info/exclude")" -eq 1 ]
}

@test "sync-rules.sh --dry-run does not touch .git/info/exclude" {
  write_rule feedback_a.md "A" "Rule A."
  run "$SYNC_RULES" --dry-run
  [ "$status" -eq 0 ]
  [[ "$output" == *"not git-ignored"* ]]
  ! grep -qs '^CLAUDE.local.md$' "$TEST_REPO/.git/info/exclude"
}

@test "sync-rules.sh keys the memory dir on the logical repo path, like bootstrap (symlinked parent)" {
  # bootstrap run from a symlinked path keys memory on that path as typed;
  # sync-rules must not resolve the symlink and look somewhere else.
  ln -s "$TEST_REPO" "$TEST_TMP/link"
  link_mem="$TEST_HOME/.claude/projects/$(echo "$TEST_TMP/link" | sed 's|[/.]|-|g')/memory"
  mkdir -p "$link_mem"
  printf -- '---\nname: L\ndescription: Linked rule.\ntype: feedback\n---\n' > "$link_mem/feedback_l.md"
  cd "$TEST_TMP/link"
  run "$SYNC_RULES"
  [ "$status" -eq 0 ]
  grep -Fq 'Linked rule.' "$TEST_TMP/link/CLAUDE.local.md"
}

# ── bootstrap wiring ─────────────────────────────────────────────────────

@test "bootstrap writes the rules block into CLAUDE.local.md and git-ignores it" {
  rmdir "$MEM"
  run "$BOOTSTRAP" --skip-scripts "$TEST_WF"
  [ "$status" -eq 0 ]
  [ -f "$TEST_REPO/CLAUDE.local.md" ]
  grep -Fq "$START_PREFIX" "$TEST_REPO/CLAUDE.local.md"
  grep -Fq '(`feedback_merge_strategy.md`)' "$TEST_REPO/CLAUDE.local.md"
  grep -qx 'CLAUDE.local.md' "$TEST_REPO/.gitignore"
  git -C "$TEST_REPO" check-ignore -q CLAUDE.local.md
}

@test "bootstrap mirrors every shipped feedback_* template" {
  rmdir "$MEM"
  run "$BOOTSTRAP" --skip-scripts "$TEST_WF"
  [ "$status" -eq 0 ]
  for f in "$KIT_ROOT"/memory-templates/feedback_*.md; do
    grep -Fq "(\`$(basename "$f")\`)" "$TEST_REPO/CLAUDE.local.md"
  done
}

@test "bootstrap --no-claude-local leaves CLAUDE.local.md alone" {
  rmdir "$MEM"
  run "$BOOTSTRAP" --skip-scripts --no-claude-local "$TEST_WF"
  [ "$status" -eq 0 ]
  [ ! -e "$TEST_REPO/CLAUDE.local.md" ]
}

@test "bootstrap --skip-memory writes no CLAUDE.local.md" {
  rmdir "$MEM"
  run "$BOOTSTRAP" --skip-scripts --skip-memory "$TEST_WF"
  [ "$status" -eq 0 ]
  [ ! -e "$TEST_REPO/CLAUDE.local.md" ]
}

@test "bootstrap --dry-run previews the rules digest and writes nothing" {
  rmdir "$MEM"
  run "$BOOTSTRAP" --skip-scripts --dry-run "$TEST_WF"
  [ "$status" -eq 0 ]
  [[ "$output" == *"Would write working-rules digest"* ]]
  [ ! -e "$TEST_REPO/CLAUDE.local.md" ]
}
