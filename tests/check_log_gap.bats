#!/usr/bin/env bats
# Tests for scripts/check-log-gap.sh (#263 part 2).
#
# Read-only lint: flags when commits on the default branch are dated after
# the newest `## Session: YYYY-MM-DD` entry in SESSION-LOG.md. Same-day
# commits and release automation's own commits never count. Exit 0 clear /
# 1 flagged / 2 usage.

load 'helpers'

SCRIPT="$KIT_ROOT/scripts/check-log-gap.sh"

setup() {
  bootstrap_setup           # TEST_REPO (cwd, has origin URL), TEST_HOME, TEST_WF
  MEM="$(memory_dir)"
  mkdir -p "$MEM" "$TEST_WF"
  printf 'Working folder: `%s/CONTEXT.md`\n' "$TEST_WF" > "$MEM/reference_ai_working_folder.md"
  # A bare "origin" so origin/<default> exists like in a real clone.
  git -C "$TEST_REPO" remote set-url origin "$TEST_TMP/origin.git"
  git init -q --bare "$TEST_TMP/origin.git"
  git -C "$TEST_REPO" checkout -q -b main
}

teardown() { bootstrap_teardown; }

# commit <YYYY-MM-DD> <subject> — one empty commit on main with that date.
commit() {
  GIT_AUTHOR_DATE="$1T12:00:00" GIT_COMMITTER_DATE="$1T12:00:00" \
    git -C "$TEST_REPO" -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m "$2"
}

push_main() {
  git -C "$TEST_REPO" push -q origin main
  git -C "$TEST_REPO" remote set-head origin main >/dev/null 2>&1 || true
}

log_entry() {   # <YYYY-MM-DD>
  printf '## Session: %s — work\n\n**Focus:** x\n\n' "$1" >> "$TEST_WF/SESSION-LOG.md"
}

@test "honours the lint exit-code contract (--help and extra args → 2)" {
  [ -x "$SCRIPT" ]
  run "$SCRIPT" --help
  [ "$status" -eq 2 ]
  run "$SCRIPT" a b
  [ "$status" -eq 2 ]
}

@test "no working folder / no SESSION-LOG.md → 0, nothing to check" {
  rm -f "$MEM/reference_ai_working_folder.md"
  run "$SCRIPT"
  [ "$status" -eq 0 ]
  [[ "$output" == *"nothing to check"* ]]
  run "$SCRIPT" "$TEST_TMP/nope"
  [ "$status" -eq 0 ]
}

@test "log without a dated entry → 0" {
  printf '# Session Log\n' > "$TEST_WF/SESSION-LOG.md"
  commit 2026-01-10 "feat: x"; push_main
  run "$SCRIPT"
  [ "$status" -eq 0 ]
  [[ "$output" == *"no dated"* ]]
}

@test "no commits after the newest entry → 0, current" {
  commit 2026-01-10 "feat: x"
  commit 2026-01-12 "Merge pull request #4 from example/feat-x"
  push_main
  log_entry 2026-01-12
  run "$SCRIPT"
  [ "$status" -eq 0 ]
  [[ "$output" == *"is current (newest entry 2026-01-12"* ]]
}

@test "same-day commits after the entry do not count" {
  commit 2026-01-12 "Merge pull request #4 from example/feat-x"; push_main
  log_entry 2026-01-12
  run "$SCRIPT"
  [ "$status" -eq 0 ]
}

@test "commits dated after the newest entry → 1, with count, newest date and PR numbers" {
  commit 2026-01-10 "feat: x"; log_entry 2026-01-10
  commit 2026-01-14 "Merge pull request #7 from example/feat-y"
  commit 2026-01-15 "fix: z"
  commit 2026-01-16 "Merge pull request #9 from example/fix-z"
  push_main
  run "$SCRIPT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"behind origin/main"* ]]
  [[ "$output" == *"newest entry:        2026-01-10"* ]]
  [[ "$output" == *"3 on origin/main (newest 2026-01-16)"* ]]
  [[ "$output" == *"merged PRs unlogged: #7 #9"* ]]
  [[ "$output" == *"run /session-handoff"* ]]
}

@test "release automation commits after the entry are ignored" {
  commit 2026-01-10 "Merge pull request #7 from example/feat-y"; log_entry 2026-01-10
  commit 2026-01-11 "chore(main): release 1.4.0"
  commit 2026-01-11 "Merge pull request #8 from example/release-please--branches--main--components--kit"
  push_main
  run "$SCRIPT"
  [ "$status" -eq 0 ]
}

@test "compares against origin/<default>, not the checked-out feature branch" {
  commit 2026-01-10 "feat: x"; push_main; log_entry 2026-01-10
  git -C "$TEST_REPO" checkout -q -b feat/later
  commit 2026-01-20 "wip on a branch"
  run "$SCRIPT"
  [ "$status" -eq 0 ]
}

@test "falls back to local main when there is no origin ref" {
  git -C "$TEST_REPO" remote remove origin
  commit 2026-01-10 "feat: x"; log_entry 2026-01-10
  commit 2026-01-13 "Merge pull request #2 from example/y"
  run "$SCRIPT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"behind main"* ]]
}

@test "uses the newest entry even when entries are out of order in the file" {
  commit 2026-01-10 "feat: x"; commit 2026-01-13 "feat: y"; push_main
  log_entry 2026-01-13; log_entry 2026-01-09
  run "$SCRIPT"
  [ "$status" -eq 0 ]
}
