#!/usr/bin/env bash
# Shared inference helpers for the kit's helper scripts.
#
# Source-able from sync-memory.sh, sync-templates.sh, rename-workspace.sh —
# any helper that today takes an explicit path and could reasonably infer it
# from $PWD when run inside a kit-bootstrapped repo.
#
# Functions are pure (no side effects, no exits) so the calling script
# decides how to handle empty returns. All return paths use absolute,
# unresolved-symlink form to match bootstrap.sh's sanitization rule
# (sed 's|[/.]|-|g').
#
# Conventions:
#   - All functions take an optional first arg (defaults to $PWD).
#   - Empty stdout = could not infer. Caller must check.
#   - Functions never error / never call exit. Caller decides.

# Sanitize a filesystem path the way the Claude harness keys auto-memory:
# replace `/` and `.` with `-`. Result is the directory name under
# ~/.claude/projects/. The dot replacement matters for any user with a `.`
# in their `$HOME` (e.g. macOS username `firstname.lastname`) or repo path
# — without it, the kit seeds memory at one path and Claude Code's runtime
# auto-loads from a different one.
sanitize_path_for_memory() {
  echo "$1" | sed 's|[/.]|-|g'
}

# Walk up from $1 (default $PWD) to find a directory that contains .git.
# Echoes the repo root on success. Echoes the original $1 (or $PWD) if no
# .git is found in any ancestor, since some target repos may not be git
# repos at all.
find_repo_root() {
  local start="${1:-$PWD}"
  local dir="$start"
  while [ "$dir" != "/" ] && [ -n "$dir" ]; do
    if [ -d "$dir/.git" ]; then
      echo "$dir"
      return 0
    fi
    dir="$(dirname "$dir")"
  done
  echo "$start"
}

# Claude Code's config dir: $CLAUDE_CONFIG_DIR when set, else ~/.claude.
# Every per-user file the kit reads or writes (projects/, settings.json,
# scripts/) hangs off this (#306).
claude_config_dir() {
  if [ -n "${CLAUDE_CONFIG_DIR:-}" ]; then
    echo "${CLAUDE_CONFIG_DIR%/}"
  else
    echo "$HOME/.claude"
  fi
}

# Read one top-level string setting from the settings.json files Claude Code
# consults, in its precedence order: the repo's .claude/settings.local.json,
# then .claude/settings.json, then the user's settings.json. Echoes the first
# non-empty value, or nothing. jq when present; a one-line grep otherwise.
#   $1 = key, $2 = repo root
read_claude_setting() {
  local key="$1" repo="$2" f v
  for f in "$repo/.claude/settings.local.json" "$repo/.claude/settings.json" "$(claude_config_dir)/settings.json"; do
    [ -f "$f" ] || continue
    if command -v jq >/dev/null 2>&1; then
      v="$(jq -r --arg k "$key" '.[$k] // empty' "$f" 2>/dev/null || true)"
    else
      v="$(grep -oE "\"$key\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" "$f" 2>/dev/null | head -1 | sed -E 's/.*:[[:space:]]*"([^"]*)"$/\1/')"
    fi
    if [ -n "$v" ]; then
      echo "$v"
      return 0
    fi
  done
  return 0
}

# Echo the auto-memory dir for a given repo path (default: walk up from
# $PWD to find the repo root). Does NOT check that the dir exists; callers
# decide how to handle missing dirs.
#
# Resolves the way Claude Code does (#306; docs: memory.md "Storage
# location", sessions.md "Name the project directory yourself"), so every kit
# reader and writer lands where the runtime actually loads MEMORY.md from:
#   1. `autoMemoryDirectory` in settings.json (repo-local, repo, then user)
#      names the memory dir outright. Must be absolute or start with `~/`;
#      anything else is not a valid value and is ignored.
#   2. Otherwise $CLAUDE_CONFIG_DIR (default ~/.claude) + /projects/<key>/memory.
#      <key> is $CLAUDE_CODE_PROJECT_DIR_NAME when CLAUDE_CONFIG_DIR is also
#      set and the name is 1-64 of [A-Za-z0-9_-] (the runtime ignores it
#      otherwise), else the sanitized absolute repo path.
# With none of the three set this is byte-identical to the historical
# ~/.claude/projects/<sanitized>/memory.
infer_memory_dir() {
  local start="${1:-$PWD}"
  local repo
  repo="$(find_repo_root "$start")"
  local tilde='~'

  local override
  override="$(read_claude_setting autoMemoryDirectory "$repo")"
  case "$override" in
    "$tilde")    echo "$HOME"; return 0 ;;
    "$tilde"/*)  echo "${HOME}/${override#"$tilde"/}" | sed 's|/$||'; return 0 ;;
    /*)          echo "${override%/}"; return 0 ;;
    *)           ;;   # empty, or not absolute / ~-prefixed — the runtime rejects it too
  esac

  local key=""
  if [ -n "${CLAUDE_CONFIG_DIR:-}" ] && [ -n "${CLAUDE_CODE_PROJECT_DIR_NAME:-}" ]; then
    case "$CLAUDE_CODE_PROJECT_DIR_NAME" in
      *[!A-Za-z0-9_-]*) ;;
      *) [ "${#CLAUDE_CODE_PROJECT_DIR_NAME}" -le 64 ] && key="$CLAUDE_CODE_PROJECT_DIR_NAME" ;;
    esac
  fi
  [ -n "$key" ] || key="$(sanitize_path_for_memory "$repo")"
  echo "$(claude_config_dir)/projects/${key}/memory"
}

# Echo the working-folder path for the kit-bootstrapped project rooted at
# $1 (default $PWD).
#
# Strategy: read reference_ai_working_folder.md from the repo's auto-memory
# and extract the first backtick-quoted path ending in /CONTEXT.md. Both
# absolute (`/Users/...`) and `~/`-prefixed (`~/Documents/...`) forms are
# matched; tilde is expanded to $HOME at the inference layer (#251).
# Strip the trailing /CONTEXT.md and return the parent directory.
#
# Returns empty string on any failure (no memory dir, no reference file,
# no parseable path). Does not error.
infer_working_folder() {
  local start="${1:-$PWD}"
  local memory_dir
  memory_dir="$(infer_memory_dir "$start")"
  local ref_file="$memory_dir/reference_ai_working_folder.md"
  [ -f "$ref_file" ] || return 0

  # Match: backtick + [/~] + non-backtick chars + /CONTEXT.md + backtick.
  # Both absolute (`/Users/.../CONTEXT.md`) and tilde-prefixed
  # (`~/Documents/.../CONTEXT.md`) pointer forms are valid — Cowork-migrated
  # and hand-written memory files routinely use the tilde form. See #251.
  local match
  match="$(grep -oE '`[/~][^`]+/CONTEXT\.md`' "$ref_file" 2>/dev/null | head -1)"
  [ -n "$match" ] || return 0

  # Strip surrounding backticks and trailing /CONTEXT.md
  match="${match#\`}"
  match="${match%\`}"
  match="${match%/CONTEXT.md}"

  # Expand leading tilde — kit tooling treats `~/...` and absolute pointers
  # interchangeably (#251). The Read tool itself doesn't expand `~/`, so the
  # expansion happens here at the inference layer.
  local tilde='~'
  case "$match" in
    "$tilde"|"$tilde"/*) match="${HOME}${match#"$tilde"}" ;;
  esac

  echo "$match"
}

# Echo the workspace root for the project at $1 (default $PWD). Workspace
# root = the directory containing workspace-CONTEXT.md.
#
# Tries three strategies in order:
#   1. $dir itself is a workspace root.
#   2. $dir's parent is a workspace root (i.e. $dir is a per-repo subfolder
#      of a workspace).
#   3. $dir is a kit-bootstrapped repo whose working folder is per-repo
#      under a workspace — infer the working folder via auto-memory, then
#      check the working folder's parent for workspace-CONTEXT.md.
#
# Returns empty string if none of the strategies find a workspace root.
infer_workspace_root() {
  local start="${1:-$PWD}"

  if [ -f "$start/workspace-CONTEXT.md" ]; then
    echo "$start"
    return 0
  fi

  if [ -f "$start/../workspace-CONTEXT.md" ]; then
    (cd "$start/.." && pwd)
    return 0
  fi

  local wf
  wf="$(infer_working_folder "$start")"
  if [ -n "$wf" ] && [ -f "$wf/../workspace-CONTEXT.md" ]; then
    (cd "$wf/.." && pwd)
    return 0
  fi

  return 0
}
