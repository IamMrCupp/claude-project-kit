#!/usr/bin/env bats
# infer_memory_dir must resolve the auto-memory dir the way Claude Code does
# (#306): `autoMemoryDirectory` in settings.json (repo-local > repo > user),
# else $CLAUDE_CONFIG_DIR (default ~/.claude) + projects/<key>/memory with
# <key> = $CLAUDE_CODE_PROJECT_DIR_NAME when set, else the sanitized repo
# path. With none set the result is byte-identical to the historical path.
# bootstrap.sh and kit-print-memory-pointer.sh must agree with the lib.

load 'helpers'

source "$KIT_ROOT/scripts/lib/infer.sh"
POINTER="$KIT_ROOT/scripts/kit-print-memory-pointer.sh"

setup() {
  bootstrap_setup                      # TEST_REPO (cwd), TEST_HOME, TEST_WF
  unset CLAUDE_CONFIG_DIR CLAUDE_CODE_PROJECT_DIR_NAME
  SANITIZED="$(echo "$TEST_REPO" | sed 's|[/.]|-|g')"
  DEFAULT="$TEST_HOME/.claude/projects/$SANITIZED/memory"
  # The pointer script and bootstrap resolve the repo through git, which
  # reports the physical path (macOS: /var → /private/var), so their expected
  # key is built from pwd -P.
  SANITIZED_P="$(cd "$TEST_REPO" && pwd -P | sed 's|[/.]|-|g')"
}

teardown() { bootstrap_teardown; }

user_settings() {   # json
  mkdir -p "$TEST_HOME/.claude"
  printf '%s' "$1" > "$TEST_HOME/.claude/settings.json"
}

@test "default: none of the overrides set → historical ~/.claude/projects/<sanitized>/memory" {
  [ "$(infer_memory_dir "$TEST_REPO")" = "$DEFAULT" ]
}

@test "CLAUDE_CONFIG_DIR relocates the whole tree" {
  CLAUDE_CONFIG_DIR="$TEST_TMP/cfg" run infer_memory_dir "$TEST_REPO"
  [ "$output" = "$TEST_TMP/cfg/projects/$SANITIZED/memory" ]
  # trailing slash tolerated
  CLAUDE_CONFIG_DIR="$TEST_TMP/cfg/" run infer_memory_dir "$TEST_REPO"
  [ "$output" = "$TEST_TMP/cfg/projects/$SANITIZED/memory" ]
}

@test "CLAUDE_CODE_PROJECT_DIR_NAME replaces the sanitized project key (with CLAUDE_CONFIG_DIR set)" {
  CLAUDE_CONFIG_DIR="$TEST_TMP/cfg" CLAUDE_CODE_PROJECT_DIR_NAME="my_key-1" run infer_memory_dir "$TEST_REPO"
  [ "$output" = "$TEST_TMP/cfg/projects/my_key-1/memory" ]
  # empty value is "not set"
  CLAUDE_CONFIG_DIR="$TEST_TMP/cfg" CLAUDE_CODE_PROJECT_DIR_NAME="" run infer_memory_dir "$TEST_REPO"
  [ "$output" = "$TEST_TMP/cfg/projects/$SANITIZED/memory" ]
}

@test "CLAUDE_CODE_PROJECT_DIR_NAME is ignored without CLAUDE_CONFIG_DIR, and when the name is invalid (runtime rule)" {
  CLAUDE_CODE_PROJECT_DIR_NAME="my-key" run infer_memory_dir "$TEST_REPO"
  [ "$output" = "$DEFAULT" ]
  CLAUDE_CONFIG_DIR="$TEST_TMP/cfg" CLAUDE_CODE_PROJECT_DIR_NAME="has space" run infer_memory_dir "$TEST_REPO"
  [ "$output" = "$TEST_TMP/cfg/projects/$SANITIZED/memory" ]
  CLAUDE_CONFIG_DIR="$TEST_TMP/cfg" CLAUDE_CODE_PROJECT_DIR_NAME="a/b" run infer_memory_dir "$TEST_REPO"
  [ "$output" = "$TEST_TMP/cfg/projects/$SANITIZED/memory" ]
  long="$(printf 'x%.0s' $(seq 1 65))"
  CLAUDE_CONFIG_DIR="$TEST_TMP/cfg" CLAUDE_CODE_PROJECT_DIR_NAME="$long" run infer_memory_dir "$TEST_REPO"
  [ "$output" = "$TEST_TMP/cfg/projects/$SANITIZED/memory" ]
}

@test "autoMemoryDirectory in user settings.json names the memory dir outright" {
  user_settings "{\"autoMemoryDirectory\": \"$TEST_TMP/shared-mem\"}"
  [ "$(infer_memory_dir "$TEST_REPO")" = "$TEST_TMP/shared-mem" ]
}

@test "autoMemoryDirectory: ~/ expands and a trailing slash is dropped; a relative value is not valid and is ignored" {
  user_settings '{"autoMemoryDirectory": "~/mem/"}'
  [ "$(infer_memory_dir "$TEST_REPO")" = "$TEST_HOME/mem" ]
  user_settings '{"autoMemoryDirectory": ".memory"}'
  [ "$(infer_memory_dir "$TEST_REPO")" = "$DEFAULT" ]
}

@test "autoMemoryDirectory wins over CLAUDE_CODE_PROJECT_DIR_NAME; is read from CLAUDE_CONFIG_DIR's settings.json" {
  mkdir -p "$TEST_TMP/cfg"
  printf '{"autoMemoryDirectory": "%s"}' "$TEST_TMP/abs-mem" > "$TEST_TMP/cfg/settings.json"
  CLAUDE_CONFIG_DIR="$TEST_TMP/cfg" CLAUDE_CODE_PROJECT_DIR_NAME="k" run infer_memory_dir "$TEST_REPO"
  [ "$output" = "$TEST_TMP/abs-mem" ]
}

@test "project .claude/settings.json beats user settings; settings.local.json beats both" {
  user_settings "{\"autoMemoryDirectory\": \"$TEST_TMP/user-mem\"}"
  mkdir -p "$TEST_REPO/.claude"
  printf '{"autoMemoryDirectory": "%s"}' "$TEST_TMP/proj-mem" > "$TEST_REPO/.claude/settings.json"
  [ "$(infer_memory_dir "$TEST_REPO")" = "$TEST_TMP/proj-mem" ]
  printf '{"autoMemoryDirectory": "%s"}' "$TEST_TMP/local-mem" > "$TEST_REPO/.claude/settings.local.json"
  [ "$(infer_memory_dir "$TEST_REPO")" = "$TEST_TMP/local-mem" ]
}

@test "a settings.json without the key, or with other keys only, falls through to the default" {
  user_settings '{"permissions": {"allow": ["Bash(ls:*)"]}, "autoMemoryDirectory": ""}'
  [ "$(infer_memory_dir "$TEST_REPO")" = "$DEFAULT" ]
  user_settings '{"model": "opus"}'
  [ "$(infer_memory_dir "$TEST_REPO")" = "$DEFAULT" ]
}

@test "malformed settings.json is ignored, not fatal" {
  user_settings '{ not json'
  run infer_memory_dir "$TEST_REPO"
  [ "$status" -eq 0 ]
  [ "$output" = "$DEFAULT" ]
}

@test "infer_working_folder follows the override (pointer file read from the overridden dir)" {
  user_settings "{\"autoMemoryDirectory\": \"$TEST_TMP/shared-mem\"}"
  mkdir -p "$TEST_TMP/shared-mem"
  printf 'Working folder: `%s/CONTEXT.md`\n' "$TEST_WF" > "$TEST_TMP/shared-mem/reference_ai_working_folder.md"
  [ "$(infer_working_folder "$TEST_REPO")" = "$TEST_WF" ]
}

@test "bootstrap.sh seeds memory where the override points" {
  CLAUDE_CONFIG_DIR="$TEST_TMP/cfg" run "$KIT_ROOT/bootstrap.sh" "$TEST_WF" --tracker none
  [ "$status" -eq 0 ]
  [ -d "$TEST_TMP/cfg/projects" ]
  [ -f "$TEST_TMP/cfg/projects/$SANITIZED/memory/reference_ai_working_folder.md" ] || \
    [ -f "$TEST_TMP/cfg/projects/$SANITIZED_P/memory/reference_ai_working_folder.md" ]
  [ ! -d "$TEST_HOME/.claude/projects" ]
}

@test "kit-print-memory-pointer.sh agrees with the lib under each override" {
  CLAUDE_CONFIG_DIR="$TEST_TMP/cfg" run "$POINTER"
  [ "$output" = "$TEST_TMP/cfg/projects/$SANITIZED_P/memory/reference_ai_working_folder.md" ]
  CLAUDE_CONFIG_DIR="$TEST_TMP/cfg" CLAUDE_CODE_PROJECT_DIR_NAME="k" run "$POINTER"
  [ "$output" = "$TEST_TMP/cfg/projects/k/memory/reference_ai_working_folder.md" ]
  user_settings "{\"autoMemoryDirectory\": \"$TEST_TMP/shared-mem\"}"
  run "$POINTER"
  [ "$output" = "$TEST_TMP/shared-mem/reference_ai_working_folder.md" ]
}

@test "installed pointer script (next to lib/infer.sh) honours the overrides too" {
  run "$KIT_ROOT/scripts/install-scripts.sh" --global
  [ "$status" -eq 0 ]
  CLAUDE_CONFIG_DIR="$TEST_TMP/cfg" CLAUDE_CODE_PROJECT_DIR_NAME="k" run "$TEST_HOME/.claude/scripts/kit-print-memory-pointer.sh"
  [ "$output" = "$TEST_TMP/cfg/projects/k/memory/reference_ai_working_folder.md" ]
}
