#!/usr/bin/env bats
# scripts/install-hooks.sh — wire the kit's PreToolUse enforcement hooks (and,
# optionally, clear Claude Code's own attribution) into ~/.claude/settings.json
# (#265, #299). Plus bootstrap --trust-kit-paths running it.

load 'helpers'

INSTALL_HOOKS="$KIT_ROOT/scripts/install-hooks.sh"

setup() {
  bootstrap_setup
  SETTINGS="$TEST_HOME/.claude/settings.json"
  COMMIT_HOOK="$TEST_HOME/.claude/scripts/block-forbidden-commit-patterns.sh"
  EDIT_HOOK="$TEST_HOME/.claude/scripts/block-edit-on-protected-branch.sh"
}

teardown() {
  bootstrap_teardown
}

install_kit_scripts() {
  "$KIT_ROOT/scripts/install-scripts.sh" --global >/dev/null
}

# json_get <python expr over d> — evaluate against the parsed settings.json
json_get() {
  python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(eval(sys.argv[2], {"d": d}))' "$SETTINGS" "$1"
}

@test "install-hooks.sh -h prints usage" {
  run "$INSTALL_HOOKS" -h
  [ "$status" -eq 0 ]
  [[ "$output" == *"Usage: install-hooks.sh --global"* ]]
  [[ "$output" == *"--clear-attribution"* ]]
}

@test "install-hooks.sh requires --global" {
  run "$INSTALL_HOOKS" --yes
  [ "$status" -eq 2 ]
  [[ "$output" == *"pass --global"* ]]
}

@test "install-hooks.sh errors on unknown flag" {
  run "$INSTALL_HOOKS" --global --bogus
  [ "$status" -eq 2 ]
  [[ "$output" == *"unknown option"* ]]
}

@test "install-hooks.sh creates settings.json with both PreToolUse hooks" {
  install_kit_scripts
  run "$INSTALL_HOOKS" --global --yes
  [ "$status" -eq 0 ]
  [ -f "$SETTINGS" ]
  [ "$(json_get 'len(d["hooks"]["PreToolUse"])')" -eq 2 ]
  [ "$(json_get '[g["matcher"] for g in d["hooks"]["PreToolUse"] if g["hooks"][0]["command"].endswith("block-forbidden-commit-patterns.sh")][0]')" = "Bash" ]
  [ "$(json_get '[g["matcher"] for g in d["hooks"]["PreToolUse"] if g["hooks"][0]["command"].endswith("block-edit-on-protected-branch.sh")][0]')" = "Edit|Write|MultiEdit|NotebookEdit" ]
  grep -Fq "\"$COMMIT_HOOK\"" "$SETTINGS"
  grep -Fq "\"$EDIT_HOOK\"" "$SETTINGS"
}

@test "install-hooks.sh registers the post-merge writeback hook as PostToolUse Bash (#267)" {
  install_kit_scripts
  run "$INSTALL_HOOKS" --global --yes
  [ "$status" -eq 0 ]
  [ "$(json_get 'len(d["hooks"]["PostToolUse"])')" -eq 1 ]
  [ "$(json_get 'd["hooks"]["PostToolUse"][0]["matcher"]')" = "Bash" ]
  [ "$(json_get 'd["hooks"]["PostToolUse"][0]["hooks"][0]["command"]')" = "$TEST_HOME/.claude/scripts/kit-post-merge-writeback.sh" ]
  [[ "$output" == *"PostToolUse hook (Bash)"* ]]
}

@test "install-hooks.sh keeps an existing PostToolUse hook and does not duplicate the kit's" {
  install_kit_scripts
  mkdir -p "$TEST_HOME/.claude"
  printf '{"hooks": {"PostToolUse": [{"matcher": "Bash", "hooks": [{"type": "command", "command": "/opt/after.sh"}]}]}}\n' > "$SETTINGS"
  "$INSTALL_HOOKS" --global --yes >/dev/null
  run "$INSTALL_HOOKS" --global --yes
  [ "$status" -eq 0 ]
  [[ "$output" == *"no change"* ]]
  [ "$(json_get 'len(d["hooks"]["PostToolUse"])')" -eq 2 ]
  [ "$(json_get 'd["hooks"]["PostToolUse"][0]["hooks"][0]["command"]')" = "/opt/after.sh" ]
}

@test "install-hooks.sh keeps existing hooks, permissions and other keys" {
  install_kit_scripts
  mkdir -p "$TEST_HOME/.claude"
  cat > "$SETTINGS" <<'JSON'
{
  "model": "opus",
  "permissions": {"allow": ["Bash(ls)"]},
  "hooks": {
    "PreToolUse": [{"matcher": "Bash", "hooks": [{"type": "command", "command": "/opt/mine.sh"}]}],
    "SessionStart": [{"hooks": [{"type": "command", "command": "/opt/start.sh"}]}]
  }
}
JSON
  run "$INSTALL_HOOKS" --global --yes
  [ "$status" -eq 0 ]
  [ "$(json_get 'd["model"]')" = "opus" ]
  [ "$(json_get 'd["permissions"]["allow"]')" = "['Bash(ls)']" ]
  [ "$(json_get 'd["hooks"]["PreToolUse"][0]["hooks"][0]["command"]')" = "/opt/mine.sh" ]
  [ "$(json_get 'd["hooks"]["SessionStart"][0]["hooks"][0]["command"]')" = "/opt/start.sh" ]
  [ "$(json_get 'len(d["hooks"]["PreToolUse"])')" -eq 3 ]
}

@test "install-hooks.sh is a no-op on second run" {
  install_kit_scripts
  "$INSTALL_HOOKS" --global --yes --clear-attribution >/dev/null
  before="$(cat "$SETTINGS")"
  backups_before="$(ls "$TEST_HOME/.claude" | grep -c 'settings.json.bak' || true)"
  run "$INSTALL_HOOKS" --global --yes --clear-attribution
  [ "$status" -eq 0 ]
  [[ "$output" == *"no change"* ]]
  [ "$(cat "$SETTINGS")" = "$before" ]
  [ "$(ls "$TEST_HOME/.claude" | grep -c 'settings.json.bak' || true)" = "$backups_before" ]
}

@test "install-hooks.sh writes through a symlinked settings.json and keeps the link" {
  install_kit_scripts
  mkdir -p "$TEST_HOME/.claude" "$TEST_HOME/dotfiles"
  printf '{"model": "opus"}\n' > "$TEST_HOME/dotfiles/settings.json"
  ln -s "$TEST_HOME/dotfiles/settings.json" "$SETTINGS"
  run "$INSTALL_HOOKS" --global --yes
  [ "$status" -eq 0 ]
  [ -L "$SETTINGS" ]
  [ "$(json_get 'd["model"]')" = "opus" ]
  [ "$(python3 -c 'import json,sys; print(len(json.load(open(sys.argv[1]))["hooks"]["PreToolUse"]))' "$TEST_HOME/dotfiles/settings.json")" -eq 2 ]
}

@test "install-hooks.sh --dry-run prints the resulting JSON and writes nothing" {
  install_kit_scripts
  run "$INSTALL_HOOKS" --global --dry-run --clear-attribution
  [ "$status" -eq 0 ]
  [[ "$output" == *"Resulting settings.json"* ]]
  [[ "$output" == *"block-edit-on-protected-branch.sh"* ]]
  [[ "$output" == *"dry-run"* ]]
  [ ! -e "$SETTINGS" ]
}

@test "install-hooks.sh writes a valid JSON backup before changing settings.json" {
  install_kit_scripts
  mkdir -p "$TEST_HOME/.claude"
  echo '{"model": "opus"}' > "$SETTINGS"
  run "$INSTALL_HOOKS" --global --yes
  [ "$status" -eq 0 ]
  backup="$(ls "$TEST_HOME/.claude"/settings.json.bak.* | head -1)"
  [ -f "$backup" ]
  python3 -c 'import json,sys; assert json.load(open(sys.argv[1])) == {"model": "opus"}' "$backup"
}

@test "install-hooks.sh refuses to write without --yes when stdin is not a terminal" {
  install_kit_scripts
  run "$INSTALL_HOOKS" --global </dev/null
  [ "$status" -eq 1 ]
  [[ "$output" == *"--yes"* ]]
  [ ! -e "$SETTINGS" ]
}

@test "install-hooks.sh skips a hook whose script is not installed" {
  run "$INSTALL_HOOKS" --global --yes
  [ "$status" -eq 0 ]
  [[ "$output" == *"not installed"* ]]
  [ ! -e "$SETTINGS" ]
}

@test "install-hooks.sh errors on malformed settings.json and leaves it alone" {
  install_kit_scripts
  mkdir -p "$TEST_HOME/.claude"
  echo '{not json' > "$SETTINGS"
  run "$INSTALL_HOOKS" --global --yes
  [ "$status" -ne 0 ]
  [ "$(cat "$SETTINGS")" = '{not json' ]
}

@test "install-hooks.sh --clear-attribution sets unset keys and keeps ones already set" {
  install_kit_scripts
  mkdir -p "$TEST_HOME/.claude"
  echo '{"attribution": {"commit": "Mine"}}' > "$SETTINGS"
  run "$INSTALL_HOOKS" --global --yes --clear-attribution
  [ "$status" -eq 0 ]
  [ "$(json_get 'd["attribution"]["commit"]')" = "Mine" ]
  [ "$(json_get 'repr(d["attribution"]["pr"])')" = "''" ]
  [ "$(json_get 'd["attribution"]["sessionUrl"]')" = "False" ]
}

@test "install-hooks.sh --clear-attribution leaves attribution: false alone" {
  install_kit_scripts
  mkdir -p "$TEST_HOME/.claude"
  echo '{"attribution": false}' > "$SETTINGS"
  run "$INSTALL_HOOKS" --global --yes --clear-attribution
  [ "$status" -eq 0 ]
  [ "$(json_get 'd["attribution"]')" = "False" ]
}

@test "without --clear-attribution, attribution is not touched" {
  install_kit_scripts
  run "$INSTALL_HOOKS" --global --yes
  [ "$status" -eq 0 ]
  [ "$(json_get '"attribution" in d')" = "False" ]
}

# ── bootstrap wiring ─────────────────────────────────────────────────────

@test "bootstrap --trust-kit-paths registers both enforcement hooks and clears attribution" {
  run "$BOOTSTRAP" "$TEST_WF" --skip-memory --trust-kit-paths
  [ "$status" -eq 0 ]
  grep -Fq "\"$COMMIT_HOOK\"" "$SETTINGS"
  grep -Fq "\"$EDIT_HOOK\"" "$SETTINGS"
  [ "$(json_get 'repr(d["attribution"]["commit"])')" = "''" ]
  [ "$(json_get 'repr(d["attribution"]["pr"])')" = "''" ]
}

@test "bootstrap --trust-kit-paths does not duplicate the enforcement hooks on re-run" {
  run "$BOOTSTRAP" "$TEST_WF" --skip-memory --trust-kit-paths
  [ "$status" -eq 0 ]
  run "$BOOTSTRAP" "$TEST_TMP/wf2" --skip-memory --trust-kit-paths
  [ "$status" -eq 0 ]
  [ "$(grep -c 'block-forbidden-commit-patterns.sh' "$SETTINGS")" -eq 1 ]
  [ "$(grep -c 'block-edit-on-protected-branch.sh' "$SETTINGS")" -eq 1 ]
}

@test "bootstrap --trust-kit-paths --dry-run previews the enforcement hooks and writes nothing" {
  run "$BOOTSTRAP" --dry-run "$TEST_WF" --skip-memory --trust-kit-paths
  [ "$status" -eq 0 ]
  [[ "$output" == *"hooks.PreToolUse"* ]]
  [[ "$output" == *"attribution"* ]]
  [ ! -e "$SETTINGS" ]
}
