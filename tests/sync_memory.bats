#!/usr/bin/env bats
# scripts/sync-memory.sh — copy missing memory templates into a target
# auto-memory dir without overwriting existing files. Closes the dogfood-drift
# class of bug (kit ships new starter rules; existing adopters' memory
# silently falls behind).

load 'helpers'

SYNC="$KIT_ROOT/scripts/sync-memory.sh"

setup() {
  TEST_TMP="$(mktemp -d)"
  TARGET="$TEST_TMP/memory"
  mkdir -p "$TARGET"
}

teardown() {
  [ -n "${TEST_TMP:-}" ] && rm -rf "$TEST_TMP"
}

# Set up an isolated $HOME with a kit-bootstrapped fake repo so inference
# tests can run sync-memory.sh without an explicit path arg.
inferred_setup() {
  TEST_HOME="$TEST_TMP/home"
  TEST_REPO="$TEST_TMP/repo"
  mkdir -p "$TEST_HOME" "$TEST_REPO"
  git -C "$TEST_REPO" init -q
  export HOME="$TEST_HOME"
  local sanitized
  sanitized="$(echo "$TEST_REPO" | sed 's|[/.]|-|g')"
  INFERRED_MEMORY="$HOME/.claude/projects/${sanitized}/memory"
  mkdir -p "$INFERRED_MEMORY"
}

@test "sync-memory.sh -h prints usage" {
  run "$SYNC" -h
  [ "$status" -eq 0 ]
  [[ "$output" == *"Usage: sync-memory.sh"* ]]
  [[ "$output" == *"--dry-run"* ]]
}

@test "sync-memory.sh errors on unknown flag" {
  run "$SYNC" --bogus "$TARGET"
  [ "$status" -ne 0 ]
  [[ "$output" == *"unknown option"* ]]
}

@test "sync-memory.sh errors on relative path" {
  run "$SYNC" relative/path
  [ "$status" -ne 0 ]
  [[ "$output" == *"must be an absolute path"* ]]
}

@test "sync-memory.sh errors when target dir does not exist" {
  run "$SYNC" "$TEST_TMP/does-not-exist"
  [ "$status" -ne 0 ]
  [[ "$output" == *"target memory dir does not exist"* ]]
}

@test "sync-memory.sh copies all generic templates into empty target" {
  run "$SYNC" "$TARGET"
  [ "$status" -eq 0 ]

  # Every shipped template (except user-customized) should land in the target
  for src in "$KIT_ROOT/memory-templates/"*.md; do
    name="$(basename "$src")"
    case "$name" in
      MEMORY.md|project_current.md|user_role.md) continue ;;
    esac
    [ -f "$TARGET/$name" ]
  done
}

@test "sync-memory.sh skips MEMORY.md, project_current.md, user_role.md" {
  run "$SYNC" "$TARGET"
  [ "$status" -eq 0 ]

  [ ! -f "$TARGET/MEMORY.md" ]
  [ ! -f "$TARGET/project_current.md" ]
  [ ! -f "$TARGET/user_role.md" ]
}

@test "sync-memory.sh never overwrites an existing file" {
  # Pre-seed target with a customized version of a known template
  cat > "$TARGET/feedback_commit_format.md" <<'EOF'
---
name: customized
---
USER_EDITED_CONTENT
EOF
  ORIGINAL_HASH="$(md5 -q "$TARGET/feedback_commit_format.md" 2>/dev/null || md5sum "$TARGET/feedback_commit_format.md" | awk '{print $1}')"

  run "$SYNC" "$TARGET"
  [ "$status" -eq 0 ]

  # File contents preserved
  AFTER_HASH="$(md5 -q "$TARGET/feedback_commit_format.md" 2>/dev/null || md5sum "$TARGET/feedback_commit_format.md" | awk '{print $1}')"
  [ "$ORIGINAL_HASH" = "$AFTER_HASH" ]
  grep -q "USER_EDITED_CONTENT" "$TARGET/feedback_commit_format.md"
}

@test "sync-memory.sh is idempotent — second run is a no-op" {
  run "$SYNC" "$TARGET"
  [ "$status" -eq 0 ]

  run "$SYNC" "$TARGET"
  [ "$status" -eq 0 ]
  [[ "$output" == *"Already in sync"* ]]
}

@test "sync-memory.sh --dry-run writes nothing" {
  run "$SYNC" --dry-run "$TARGET"
  [ "$status" -eq 0 ]
  [[ "$output" == *"DRY RUN"* ]]
  [[ "$output" == *"would copy"* ]]
  [[ "$output" == *"Re-run without --dry-run"* ]]

  # Nothing actually written
  [ -z "$(ls -A "$TARGET" 2>/dev/null)" ]
}

@test "sync-memory.sh prints suggested MEMORY.md additions for copied files" {
  run "$SYNC" "$TARGET"
  [ "$status" -eq 0 ]
  [[ "$output" == *"Suggested MEMORY.md additions"* ]]
  # Index lines come from memory-templates/MEMORY.md, e.g. push_branches
  [[ "$output" == *"feedback_push_branches.md"* ]]
  [[ "$output" == *"never creates one"* ]]
}

@test "sync-memory.sh tilde expansion works" {
  HOME_BACKUP="$HOME"
  export HOME="$TEST_TMP"
  mkdir -p "$HOME/mem"

  run "$SYNC" "~/mem"
  [ "$status" -eq 0 ]
  [ -f "$HOME/mem/feedback_commit_format.md" ]

  export HOME="$HOME_BACKUP"
}

@test "sync-memory.sh against a partially-populated target only copies missing" {
  cp "$KIT_ROOT/memory-templates/feedback_commit_format.md" "$TARGET/"
  cp "$KIT_ROOT/memory-templates/feedback_merge_strategy.md" "$TARGET/"

  run "$SYNC" "$TARGET"
  [ "$status" -eq 0 ]

  # Pre-existing files NOT mentioned as copied
  [[ "$output" != *"copied feedback_commit_format.md"* ]]
  [[ "$output" != *"copied feedback_merge_strategy.md"* ]]
  # Other files DID get copied
  [[ "$output" == *"copied feedback_push_branches.md"* ]]
}

# ─── Drift detection (issue #221) ─────────────────────────────────────────

@test "sync-memory.sh reports an outdated file when the local copy differs" {
  # Seed a divergent copy of a shipped template
  printf 'DIVERGED LOCAL CONTENT\n' > "$TARGET/feedback_commit_format.md"

  run "$SYNC" "$TARGET"
  [ "$status" -eq 0 ]
  [[ "$output" == *"Outdated files"* ]]
  [[ "$output" == *"feedback_commit_format.md"* ]]
  [[ "$output" == *"diff "* ]]

  # Never overwritten — local content preserved
  grep -q "DIVERGED LOCAL CONTENT" "$TARGET/feedback_commit_format.md"
}

@test "sync-memory.sh reports no outdated files when local copies are identical" {
  # Fully populate target with identical kit content
  run "$SYNC" "$TARGET"
  [ "$status" -eq 0 ]

  # Second run: everything identical → no drift report
  run "$SYNC" "$TARGET"
  [ "$status" -eq 0 ]
  [[ "$output" != *"Outdated files"* ]]
  [[ "$output" == *"Already in sync"* ]]
}

@test "sync-memory.sh --dry-run still reports outdated files and writes nothing" {
  printf 'DIVERGED\n' > "$TARGET/feedback_commit_format.md"

  run "$SYNC" --dry-run "$TARGET"
  [ "$status" -eq 0 ]
  [[ "$output" == *"DRY RUN"* ]]
  [[ "$output" == *"Outdated files"* ]]
  [[ "$output" == *"feedback_commit_format.md"* ]]

  # Divergent file untouched
  grep -q "DIVERGED" "$TARGET/feedback_commit_format.md"
}

@test "sync-memory.sh suggests a real index line for every shipped template" {
  run "$SYNC" "$TARGET"
  [ "$status" -eq 0 ]
  # Regression guard for the suggested_index_line gap class (#221 chip):
  # a shipped template with no matching MEMORY.md index line emits the
  # "TODO: write a one-line hook" placeholder. None should.
  [[ "$output" != *"TODO: write a one-line hook"* ]]
}

# ─── Inference tests (issue #163) ─────────────────────────────────────────

@test "sync-memory.sh inferred mode works when run from a kit-bootstrapped repo" {
  HOME_BACKUP="$HOME"
  inferred_setup

  cd "$TEST_REPO"
  run "$SYNC"

  [ "$status" -eq 0 ]
  [[ "$output" == *"(inferred from \$PWD)"* ]]
  [ -f "$INFERRED_MEMORY/feedback_commit_format.md" ]

  export HOME="$HOME_BACKUP"
}

@test "sync-memory.sh inferred mode walks up to find repo root from a subdir" {
  HOME_BACKUP="$HOME"
  inferred_setup
  mkdir -p "$TEST_REPO/src/deep"

  cd "$TEST_REPO/src/deep"
  run "$SYNC"

  [ "$status" -eq 0 ]
  # Inferred memory should be the repo's, NOT a subdirectory's
  [ -f "$INFERRED_MEMORY/feedback_commit_format.md" ]

  export HOME="$HOME_BACKUP"
}

@test "sync-memory.sh inferred mode errors when not in a kit-bootstrapped repo" {
  HOME_BACKUP="$HOME"
  TEST_HOME="$TEST_TMP/home"
  NON_KIT="$TEST_TMP/random"
  mkdir -p "$TEST_HOME" "$NON_KIT"
  export HOME="$TEST_HOME"

  cd "$NON_KIT"
  run "$SYNC"

  [ "$status" -ne 0 ]
  [[ "$output" == *"couldn't find an auto-memory dir"* ]]
  [[ "$output" == *"cd into a kit-bootstrapped repo"* ]]

  export HOME="$HOME_BACKUP"
}

# ── #296: refresh unedited older kit copies + keep MEMORY.md index lines ──
# A throwaway kit checkout with two commits, so the history checks run the
# same everywhere (CI clones the real kit shallow).

fake_kit_setup() {
  FAKE_KIT="$TEST_TMP/kit"
  mkdir -p "$FAKE_KIT/scripts/lib" "$FAKE_KIT/memory-templates"
  cp "$KIT_ROOT/scripts/sync-memory.sh" "$FAKE_KIT/scripts/"
  cp "$KIT_ROOT/scripts/lib/infer.sh" "$FAKE_KIT/scripts/lib/"
  git -C "$FAKE_KIT" init -q
  printf -- '---\nname: Rule A\ndescription: A v1\n---\n\nRule A, first wording.\n' > "$FAKE_KIT/memory-templates/feedback_a.md"
  printf -- '---\nname: Rule B\ndescription: B v1\n---\n\nRule B.\n' > "$FAKE_KIT/memory-templates/feedback_b.md"
  printf '# Memory Index\n\n- [Rule A](feedback_a.md) — a, first hook\n- [Rule B](feedback_b.md) — b hook\n' > "$FAKE_KIT/memory-templates/MEMORY.md"
  git -C "$FAKE_KIT" add -A
  git -C "$FAKE_KIT" -c user.name=t -c user.email=t@example.com commit -q -m v1
  printf -- '---\nname: Rule A\ndescription: A v2\n---\n\nRule A, second wording.\n' > "$FAKE_KIT/memory-templates/feedback_a.md"
  printf -- '---\nname: Rule C\ndescription: C v1\n---\n\nRule C.\n' > "$FAKE_KIT/memory-templates/feedback_c.md"
  printf '# Memory Index\n\n- [Rule A](feedback_a.md) — a, second hook\n- [Rule B](feedback_b.md) — b hook\n- [Rule C](feedback_c.md) — c hook\n' > "$FAKE_KIT/memory-templates/MEMORY.md"
  git -C "$FAKE_KIT" add -A
  git -C "$FAKE_KIT" -c user.name=t -c user.email=t@example.com commit -q -m v2
  FAKE_SYNC="$FAKE_KIT/scripts/sync-memory.sh"
  A_V1="$(git -C "$FAKE_KIT" show HEAD~1:memory-templates/feedback_a.md)"
  A_V2="$(cat "$FAKE_KIT/memory-templates/feedback_a.md")"
}

seed_target_v1() {
  # A project seeded from kit v1: a (old), b (unchanged), kit-authored index.
  printf '%s\n' "$A_V1" > "$TARGET/feedback_a.md"
  cp "$FAKE_KIT/memory-templates/feedback_b.md" "$TARGET/feedback_b.md"
  printf '# Memory Index\n\n- [Rule A](feedback_a.md) — a, first hook\n- [Rule B](feedback_b.md) — b hook\n- [Mine](mine.md) — my own note\n' > "$TARGET/MEMORY.md"
}

@test "sync-memory.sh refreshes a copy that is an unedited older kit version" {
  fake_kit_setup; seed_target_v1
  run "$FAKE_SYNC" "$TARGET"
  [ "$status" -eq 0 ]
  [[ "$output" == *"refreshed feedback_a.md"* ]]
  [[ "$output" == *"copied feedback_c.md"* ]]
  [ "$(cat "$TARGET/feedback_a.md")" = "$A_V2" ]
  [[ "$output" != *"Outdated files"* ]]
}

@test "sync-memory.sh never refreshes a copy that matches no kit version" {
  fake_kit_setup; seed_target_v1
  printf '\nMy own addition.\n' >> "$TARGET/feedback_a.md"
  before="$(cat "$TARGET/feedback_a.md")"
  run "$FAKE_SYNC" "$TARGET"
  [ "$status" -eq 0 ]
  [[ "$output" == *"Outdated files"* ]]
  [[ "$output" == *"feedback_a.md"* ]]
  [[ "$output" == *"match no version the kit has shipped"* ]]
  [ "$(cat "$TARGET/feedback_a.md")" = "$before" ]
}

@test "sync-memory.sh --no-refresh reports an older kit version as outdated and leaves it" {
  fake_kit_setup; seed_target_v1
  run "$FAKE_SYNC" --no-refresh "$TARGET"
  [ "$status" -eq 0 ]
  [[ "$output" == *"Outdated files"* ]]
  [ "$(cat "$TARGET/feedback_a.md")" = "$A_V1" ]
}

@test "sync-memory.sh adds a missing MEMORY.md line, replaces an older kit line, keeps user lines" {
  fake_kit_setup; seed_target_v1
  run "$FAKE_SYNC" "$TARGET"
  [ "$status" -eq 0 ]
  [[ "$output" == *"replaced older kit MEMORY.md line for feedback_a.md"* ]]
  [[ "$output" == *"added MEMORY.md line for feedback_c.md"* ]]
  expected="$(printf '# Memory Index\n\n- [Rule A](feedback_a.md) — a, second hook\n- [Rule B](feedback_b.md) — b hook\n- [Mine](mine.md) — my own note\n- [Rule C](feedback_c.md) — c hook\n')"
  [ "$(cat "$TARGET/MEMORY.md")" = "$expected" ]
}

@test "sync-memory.sh keeps a MEMORY.md line the user edited" {
  fake_kit_setup; seed_target_v1
  printf '# Memory Index\n\n- [Rule A](feedback_a.md) — my own hook for a\n' > "$TARGET/MEMORY.md"
  run "$FAKE_SYNC" "$TARGET"
  [ "$status" -eq 0 ]
  [[ "$output" == *"kept as you wrote them"* ]]
  grep -Fxq -- '- [Rule A](feedback_a.md) — my own hook for a' "$TARGET/MEMORY.md"
  ! grep -Fq -- 'a, second hook' "$TARGET/MEMORY.md"
}

@test "sync-memory.sh --no-index leaves MEMORY.md alone and prints suggestions" {
  fake_kit_setup; seed_target_v1
  before="$(cat "$TARGET/MEMORY.md")"
  run "$FAKE_SYNC" --no-index "$TARGET"
  [ "$status" -eq 0 ]
  [[ "$output" == *"Suggested MEMORY.md additions"* ]]
  [[ "$output" == *"left alone (--no-index)"* ]]
  [ "$(cat "$TARGET/MEMORY.md")" = "$before" ]
}

@test "sync-memory.sh --dry-run previews refresh and index changes and writes nothing" {
  fake_kit_setup; seed_target_v1
  before_idx="$(cat "$TARGET/MEMORY.md")"
  run "$FAKE_SYNC" --dry-run "$TARGET"
  [ "$status" -eq 0 ]
  [[ "$output" == *"would refresh feedback_a.md"* ]]
  [[ "$output" == *"would replace older kit MEMORY.md line for feedback_a.md"* ]]
  [[ "$output" == *"would add MEMORY.md line for feedback_c.md"* ]]
  [ "$(cat "$TARGET/feedback_a.md")" = "$A_V1" ]
  [ "$(cat "$TARGET/MEMORY.md")" = "$before_idx" ]
  [ ! -e "$TARGET/feedback_c.md" ]
}

@test "sync-memory.sh refresh + index is idempotent" {
  fake_kit_setup; seed_target_v1
  "$FAKE_SYNC" "$TARGET" >/dev/null
  snapshot="$(cat "$TARGET"/*.md)"
  run "$FAKE_SYNC" "$TARGET"
  [ "$status" -eq 0 ]
  [[ "$output" == *"Already in sync"* ]]
  [ "$(cat "$TARGET"/*.md)" = "$snapshot" ]
}

@test "sync-memory.sh without kit git history falls back to report-only" {
  fake_kit_setup; seed_target_v1
  rm -rf "$FAKE_KIT/.git"
  before_idx="$(cat "$TARGET/MEMORY.md")"
  run "$FAKE_SYNC" "$TARGET"
  [ "$status" -eq 0 ]
  [[ "$output" == *"not a git checkout"* ]]
  [[ "$output" == *"Outdated files"* ]]
  [ "$(cat "$TARGET/feedback_a.md")" = "$A_V1" ]
  [ "$(cat "$TARGET/MEMORY.md")" = "$before_idx" ]
}
