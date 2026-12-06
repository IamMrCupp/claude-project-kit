#!/usr/bin/env bats
# Tests for scripts/check-autonomy-scope.sh (#289).
#
# The script is read-only: it flags an auto-memory feedback_*.md that tells
# the model to keep going across items ("keep rolling", "don't stop to ask")
# but never says whose items or where the autonomy stops. An autonomy memory
# with no scope line is how scope creep gets justified (#286).

load 'helpers'

SCRIPT="$KIT_ROOT/scripts/check-autonomy-scope.sh"
TEMPLATES="$KIT_ROOT/memory-templates"

setup() {
  bootstrap_setup           # gives TEST_REPO (cwd), TEST_HOME, memory_dir()
  MEM="$(memory_dir)"
  mkdir -p "$MEM"
}

teardown() { bootstrap_teardown; }

write_memory() {   # name, body
  cat > "$MEM/$1" <<MEMEOF
---
name: $1
description: test fixture
type: feedback
---
$2
MEMEOF
}

@test "script is executable and honours the lint exit-code contract (0 clear / 1 flagged / 2 usage)" {
  [ -x "$SCRIPT" ]
  run "$SCRIPT" --help
  [ "$status" -eq 2 ]
  run "$SCRIPT" a b
  [ "$status" -eq 2 ]
}

@test "flags an autonomy memory with no scope line" {
  write_memory feedback_keep_rolling.md "Keep rolling through checklist items. Don't stop to ask between them."
  run "$SCRIPT"
  [ "$status" -eq 1 ]
  echo "$output" | grep -q "NO SCOPE LINE — feedback_keep_rolling.md" || { echo "$output"; return 1; }
  echo "$output" | grep -q "whose items or where it stops" || return 1
  echo "$output" | grep -q "feedback_keep_rolling.md, and #289" || return 1
}

@test "passes an autonomy memory that says whose items and where it stops" {
  write_memory feedback_keep_rolling.md "Keep rolling: the next item in this brief or this phase checklist. It stops at the end of the brief, at anything shared or public, and at a new repo."
  run "$SCRIPT"
  [ "$status" -eq 0 ]
  echo "$output" | grep -q "every autonomy memory has a scope line (1 checked)" || { echo "$output"; return 1; }
}

@test "a narrow 'without asking' rule is not an autonomy memory (no false positive on push-without-asking)" {
  write_memory feedback_push_branches.md "After committing, run git push -u origin <branch> without asking. No confirmation needed."
  run "$SCRIPT"
  [ "$status" -eq 0 ]
  echo "$output" | grep -q "no autonomy memories" || { echo "$output"; return 1; }
}

@test "reports nothing to check when the repo has no auto-memory dir" {
  rm -rf "$MEM"
  run "$SCRIPT"
  [ "$status" -eq 0 ]
  echo "$output" | grep -q "nothing to check" || { echo "$output"; return 1; }
}

@test "accepts a WORKING_FOLDER argument for parity with the other check-* lints (SessionStart hook passes one)" {
  write_memory feedback_keep_rolling.md "Keep going through the brief's items; it stops at the end of the brief."
  run "$SCRIPT" "$TEST_TMP/some-working-folder"
  [ "$status" -eq 0 ]
}

@test "flags one and passes another in the same memory dir, counting both" {
  write_memory feedback_a.md "Keep rolling; don't stop to ask."
  write_memory feedback_b.md "Work through every item of this phase checklist; stop and report at anything shared."
  run "$SCRIPT"
  [ "$status" -eq 1 ]
  echo "$output" | grep -q "feedback_a.md" || return 1
  ! echo "$output" | grep -q "NO SCOPE LINE — feedback_b.md" || return 1
  echo "$output" | grep -q "1 autonomy memory(ies) without a scope line" || return 1
}

@test "the kit's own shipped templates all pass the lint" {
  # Install the shipped starters as a project's memory and lint them: the kit
  # must not ship an autonomy memory without a scope line, and the lint must
  # not false-positive on the kit's own wording.
  cp "$TEMPLATES"/feedback_*.md "$MEM"/
  run "$SCRIPT"
  [ "$status" -eq 0 ]
  # feedback_keep_rolling.md and feedback_session_scope.md both talk about
  # keeping going, and both carry scope lines, so at least two were checked.
  echo "$output" | grep -qE "every autonomy memory has a scope line \([2-9] checked\)" || { echo "$output"; return 1; }
}

@test "feedback_keep_rolling.md ships with the three limits the issue names" {
  f="$TEMPLATES/feedback_keep_rolling.md"
  [ -f "$f" ]
  grep -q '^type: feedback$' "$f"
  grep -q '^\*\*Whose items:\*\*' "$f"
  grep -q '^\*\*Where it stops:\*\*' "$f"
  grep -q '^\*\*How it fits the other rules:\*\*' "$f"
  grep -q 'check-autonomy-scope.sh' "$f"
  links="$(grep -oE '\[\[[a-z_]+\]\]' "$f" | tr -d '[]' | sort -u)"
  [ -n "$links" ]
  for name in $links; do
    [ -f "$TEMPLATES/$name.md" ] || { echo "dangling link: [[$name]]"; return 1; }
  done
}
