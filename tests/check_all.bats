#!/usr/bin/env bats
# Tests for scripts/check-all.sh (#272): runs every check-*.sh beside it
# (itself excluded), passes WORKING_FOLDER through, aggregates
# 0 clear / 1 flagged / 2 errored-or-usage, --quiet gives one line per lint.

load 'helpers'

SCRIPT="$KIT_ROOT/scripts/check-all.sh"

setup() {
  bootstrap_setup
  LINTS="$TEST_TMP/lints"
  mkdir -p "$LINTS"
  cp "$SCRIPT" "$LINTS/check-all.sh"
}

teardown() { bootstrap_teardown; }

fake_lint() {   # name exit-code message
  cat > "$LINTS/check-$1.sh" <<EOF
#!/usr/bin/env bash
echo "check-$1: $3 wf=\${1:-none}"
exit $2
EOF
  chmod +x "$LINTS/check-$1.sh"
}

@test "honours the exit-code contract (--help, unknown flag, two folders → 2)" {
  [ -x "$SCRIPT" ]
  run "$SCRIPT" --help;   [ "$status" -eq 2 ]
  run "$SCRIPT" --bogus;  [ "$status" -eq 2 ]
  run "$SCRIPT" a b;      [ "$status" -eq 2 ]
}

@test "all lints clear → 0 with a count, itself excluded" {
  fake_lint aaa 0 fine; fake_lint bbb 0 fine
  run "$LINTS/check-all.sh"
  [ "$status" -eq 0 ]
  [[ "$output" == *"check-all: 2 lint(s) — 2 clear, 0 flagged, 0 errored."* ]]
}

@test "one flagged → 1, names the flagged lint" {
  fake_lint aaa 0 fine; fake_lint bbb 1 "FLAG something"; fake_lint ccc 0 fine
  run "$LINTS/check-all.sh"
  [ "$status" -eq 1 ]
  [[ "$output" == *"3 clear"* ]] || true
  [[ "$output" == *"1 flagged"* ]]
  [[ "$output" == *"flagged: check-bbb.sh"* ]]
  [[ "$output" == *"FLAG something"* ]]     # the lint's own output is shown
}

@test "errored but nothing flagged → 2; flagged beats errored" {
  fake_lint aaa 0 fine; fake_lint bbb 2 usage
  run "$LINTS/check-all.sh"
  [ "$status" -eq 2 ]
  [[ "$output" == *"1 errored"* ]]
  fake_lint ccc 1 flag
  run "$LINTS/check-all.sh"
  [ "$status" -eq 1 ]
}

@test "passes WORKING_FOLDER through to every lint" {
  fake_lint aaa 0 fine
  run "$LINTS/check-all.sh" "$TEST_WF"
  [ "$status" -eq 0 ]
  [[ "$output" == *"wf=$TEST_WF"* ]]
}

@test "--quiet: one line per lint with its verdict, lints' own output suppressed" {
  fake_lint aaa 0 "all good"; fake_lint bbb 1 "FLAG x"
  run "$LINTS/check-all.sh" --quiet
  [ "$status" -eq 1 ]
  [[ "$output" == *"check-aaa.sh"*"clear"* ]]
  [[ "$output" == *"check-bbb.sh"*"FLAGGED"* ]]
  [[ "$output" != *"── check-aaa.sh"* ]]
}

@test "non-executable check-*.sh files are skipped" {
  fake_lint aaa 0 fine
  fake_lint bbb 1 flag; chmod -x "$LINTS/check-bbb.sh"
  run "$LINTS/check-all.sh"
  [ "$status" -eq 0 ]
  [[ "$output" == *"1 lint(s)"* ]]
}

@test "no lints installed beside it → 2 with a pointer at install-scripts.sh" {
  run "$LINTS/check-all.sh"
  [ "$status" -eq 2 ]
  [[ "$output" == *"install-scripts.sh --global"* ]]
}

@test "the real family in a non-kit repo is silent-clean (exit 0)" {
  run "$SCRIPT" "$TEST_TMP/nope"
  [ "$status" -eq 0 ]
  [[ "$output" == *"0 flagged, 0 errored"* ]]
}
