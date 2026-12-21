#!/usr/bin/env bats
# Tests for scripts/check-install-drift.sh (#272): installed kit scripts,
# commands and agents vs the kit checkout named in the .kit-source stamp the
# installers write. Read-only; 0 match-or-nothing / 1 drift / 2 usage.

load 'helpers'

SCRIPT="$KIT_ROOT/scripts/check-install-drift.sh"

setup() {
  bootstrap_setup
  export HOME="$TEST_HOME"
}

teardown() { bootstrap_teardown; }

install_all() {
  run "$KIT_ROOT/scripts/install-scripts.sh" --global;  [ "$status" -eq 0 ]
  run "$KIT_ROOT/scripts/install-commands.sh" --global; [ "$status" -eq 0 ]
  LINT="$TEST_HOME/.claude/scripts/check-install-drift.sh"
}

@test "honours the exit-code contract (--help / extra args → 2)" {
  [ -x "$SCRIPT" ]
  run "$SCRIPT" --help; [ "$status" -eq 2 ]
  run "$SCRIPT" a b;    [ "$status" -eq 2 ]
}

@test "no .kit-source stamp beside the lint → 0, nothing to compare" {
  mkdir -p "$TEST_TMP/bare"; cp "$SCRIPT" "$TEST_TMP/bare/"
  run "$TEST_TMP/bare/check-install-drift.sh"
  [ "$status" -eq 0 ]
  [[ "$output" == *"nothing to compare"* ]]
}

@test "stamp pointing at a checkout that is gone → 0 with a hint" {
  mkdir -p "$TEST_TMP/bare"; cp "$SCRIPT" "$TEST_TMP/bare/"
  printf '%s\nabc\n' "$TEST_TMP/no-such-kit" > "$TEST_TMP/bare/.kit-source"
  run "$TEST_TMP/bare/check-install-drift.sh"
  [ "$status" -eq 0 ]
  [[ "$output" == *"is not there"* ]]
}

@test "fresh install matches the checkout → 0, with a compared count" {
  install_all
  run "$LINT"
  [ "$status" -eq 0 ]
  [[ "$output" == *"every installed kit file matches the checkout at $KIT_ROOT"* ]]
  [[ "$output" =~ \(([0-9]+)\ compared\) ]]
  [ "${BASH_REMATCH[1]}" -gt 10 ]
}

@test "a stale installed script is flagged by name → 1" {
  install_all
  echo "# local edit" >> "$TEST_HOME/.claude/scripts/kit-session-start.sh"
  run "$LINT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"DRIFT — $TEST_HOME/.claude/scripts/kit-session-start.sh"* ]]
  [[ "$output" == *"differs from kit: $KIT_ROOT/scripts/kit-session-start.sh"* ]]
  [[ "$output" == *"--force-update"* ]]
}

@test "a stale installed command and agent are flagged → 1" {
  install_all
  echo "stale" >> "$TEST_HOME/.claude/commands/session-start.md"
  echo "stale" >> "$TEST_HOME/.claude/agents/kit-doctor.md"
  run "$LINT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"commands/session-start.md"* ]]
  [[ "$output" == *"agents/kit-doctor.md"* ]]
  [[ "$output" == *"2 installed kit file(s) differ"* ]]
}

@test "a stale installed lib file is flagged → 1" {
  install_all
  echo "# edit" >> "$TEST_HOME/.claude/scripts/lib/infer.sh"
  run "$LINT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"scripts/lib/infer.sh"* ]]
}

@test "user-added files with no kit counterpart are never reported" {
  install_all
  echo "mine" > "$TEST_HOME/.claude/commands/my-own.md"
  echo "mine" > "$TEST_HOME/.claude/scripts/my-helper.sh"
  run "$LINT"
  [ "$status" -eq 0 ]
}

@test "KIT_SOURCE_DIR overrides the stamp" {
  install_all
  rm "$TEST_HOME/.claude/scripts/.kit-source"
  run "$LINT";                               [ "$status" -eq 0 ]; [[ "$output" == *"nothing to compare"* ]]
  KIT_SOURCE_DIR="$KIT_ROOT" run "$LINT";    [ "$status" -eq 0 ]; [[ "$output" == *"matches the checkout"* ]]
}

@test "check-all.sh from the install location surfaces the drift" {
  install_all
  echo "stale" >> "$TEST_HOME/.claude/commands/session-end.md"
  run "$TEST_HOME/.claude/scripts/check-all.sh" --quiet "$TEST_TMP/nope"
  [ "$status" -eq 1 ]
  [[ "$output" == *"flagged: check-install-drift.sh"* ]]
}
