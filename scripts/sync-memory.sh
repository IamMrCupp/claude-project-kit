#!/usr/bin/env bash
# Sync memory-templates/*.md into a target auto-memory directory.
#
# Bootstrap seeds memory at first-run only. When the kit ships new or reworded
# starter memory files, existing adopters (and the kit's own dogfood memory)
# drift behind. This helper:
#
#   1. copies any template not already present in the target memory dir;
#   2. refreshes a present copy that is byte-for-byte an OLDER KIT VERSION of
#      the same template (checked against the kit's git history) — nobody
#      edited it, the kit moved on, so it takes the current version (#296);
#   3. leaves every other differing copy alone and reports it as "outdated"
#      with a diff hint — memory files are designed to be edited and grown,
#      so a copy that matches no kit version differs on purpose;
#   4. keeps MEMORY.md's index in step for kit-authored lines only: adds the
#      kit's index line for a template that has none, and replaces a line
#      that still reads as an OLDER KIT index line with the current one. A
#      line the user wrote or edited is never touched.
#
# Never touches project_current.md or user_role.md (user-curated), never
# creates MEMORY.md, and never edits a MEMORY.md line it did not author.
# --no-refresh and --no-index restore the copy-missing-only behaviour.
# (Counterpart to scripts/sync-templates.sh, which stays detect-and-report.)
#
# Run after pulling kit updates to absorb new starter rules. Idempotent —
# re-running is a no-op once everything is in sync.
set -euo pipefail

if [ -z "${BASH_VERSION:-}" ]; then
  echo "error: sync-memory.sh requires bash" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TEMPLATES_DIR="$KIT_ROOT/memory-templates"

# shellcheck source=lib/infer.sh
. "$SCRIPT_DIR/lib/infer.sh"

# Files in memory-templates/ that are user-customized scaffolds (not generic
# rules) and must NEVER be auto-synced — overwriting them would clobber the
# user's project notes / role profile / curated index.
SKIP_FILES=(MEMORY.md project_current.md user_role.md)

usage() {
  cat <<EOF
Usage: sync-memory.sh [options] [memory-dir]

Sync memory-templates/*.md into the auto-memory directory: copy missing
templates, refresh copies that are an unedited older kit version, and keep
MEMORY.md's kit-authored index lines current. A copy that matches no kit
version was edited on purpose — it is reported ("outdated"), never changed.
Never touches project_current.md or user_role.md (user-customized).

Arguments:
  [memory-dir]   Optional. Absolute path to an auto-memory directory.
                 If omitted, inferred from \$PWD: walks up to find the
                 repo root, then derives ~/.claude/projects/<sanitized>/memory.

Options:
  --dry-run      Print what would change; write nothing.
  --no-refresh   Copy missing templates only; report an older kit version
                 as outdated instead of refreshing it.
  --no-index     Leave MEMORY.md alone; print suggested index lines instead.
  -h, --help     Show this help and exit.

Examples:
  # Inferred mode — run from inside any kit-bootstrapped repo
  cd ~/Code/some-project && sync-memory.sh

  # Explicit mode — useful for scripting or when not inside the repo
  sync-memory.sh ~/.claude/projects/-Users-you-Code-some-project/memory

  # Preview without writing
  sync-memory.sh --dry-run

MEMORY.md: when the target has one, the kit's index line is added for any
template that has no line, and a line that still reads as an older kit
index line is replaced. Lines you wrote or edited are never touched. With
no MEMORY.md (or --no-index) the suggested lines are printed instead.
EOF
}

is_skipped() {
  local name="$1"
  local skip
  for skip in "${SKIP_FILES[@]}"; do
    [ "$name" = "$skip" ] && return 0
  done
  return 1
}

# Extract the matching MEMORY.md index line for a memory file, if any.
# Reads memory-templates/MEMORY.md and returns the line that links to the
# file (e.g. "- [Title](feedback_foo.md) — hook"). Empty string if not found.
suggested_index_line() {
  local name="$1"
  local index_src="$TEMPLATES_DIR/MEMORY.md"
  [ -f "$index_src" ] || return 0
  grep -F "($name)" "$index_src" || true
}

# ── kit-history helpers ──────────────────────────────────────────────────
# The kit checkout is a git repo in normal use; a tarball or shallow clone
# has little or no history, in which case nothing is refreshed and every
# differing copy is reported as outdated (the pre-#296 behaviour).

kit_has_history() {
  git -C "$KIT_ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1
}

# kit_history_blobs <template-name> — one blob id per line for every version
# of memory-templates/<name> in the kit's history (HEAD included).
kit_history_blobs() {
  local name="$1" sha
  git -C "$KIT_ROOT" log --format=%H -- "memory-templates/$name" 2>/dev/null |
    while IFS= read -r sha; do
      git -C "$KIT_ROOT" rev-parse --verify -q "$sha:memory-templates/$name" 2>/dev/null || true
    done | sort -u
}

# is_unedited_kit_copy <template-name> <file> — true when <file> is identical
# to some version of the template the kit has ever shipped.
is_unedited_kit_copy() {
  local name="$1" file="$2" blob
  blob="$(git hash-object "$file" 2>/dev/null)" || return 1
  [ -n "$blob" ] || return 1
  grep -qx "$blob" < <(kit_history_blobs "$name")
}

# kit_history_index_lines — every "- [" index line the kit's MEMORY.md
# template has ever carried, one per line, deduplicated.
kit_history_index_lines() {
  local sha
  git -C "$KIT_ROOT" log --format=%H -- memory-templates/MEMORY.md 2>/dev/null |
    while IFS= read -r sha; do
      git -C "$KIT_ROOT" show "$sha:memory-templates/MEMORY.md" 2>/dev/null || true
    done | grep '^- \[' | sort -u
}

# target_index_lines <memory.md> <template-name> — the target's index
# line(s) for a template (a "- [" line linking to it).
target_index_lines() {
  grep -F "($2)" "$1" | grep '^- \[' || true
}

# replace_line <file> <old-line> <new-line> — exact whole-line replacement,
# via files so awk sees no escapes. Keeps every other byte.
replace_line() {
  local file="$1" oldf newf tmp
  oldf="$(mktemp)"; newf="$(mktemp)"; tmp="$(mktemp)"
  printf '%s\n' "$2" > "$oldf"
  printf '%s\n' "$3" > "$newf"
  awk -v oldf="$oldf" -v newf="$newf" '
    BEGIN { getline old < oldf; getline new < newf }
    $0 == old { print new; next }
    { print }
  ' "$file" > "$tmp"
  cat "$tmp" > "$file"
  rm -f "$oldf" "$newf" "$tmp"
}

# append_line <file> <line> — append on its own line, adding the missing
# trailing newline first if the file lacks one.
append_line() {
  if [ -s "$1" ] && [ -n "$(tail -c 1 "$1")" ]; then
    printf '\n' >> "$1"
  fi
  printf '%s\n' "$2" >> "$1"
}

DRY_RUN=0
REFRESH=1
INDEX=1
TARGET=""

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --no-refresh) REFRESH=0; shift ;;
    --no-index) INDEX=0; shift ;;
    -h|--help) usage; exit 0 ;;
    --*) echo "error: unknown option: $1" >&2; usage >&2; exit 2 ;;
    *)
      if [ -z "$TARGET" ]; then
        TARGET="$1"
      else
        echo "error: unexpected extra argument: $1" >&2
        usage >&2
        exit 2
      fi
      shift
      ;;
  esac
done

INFERRED=0
if [ -z "$TARGET" ]; then
  TARGET="$(infer_memory_dir)"
  INFERRED=1
fi

case "$TARGET" in
  "~") TARGET="$HOME" ;;
  "~/"*) TARGET="$HOME/${TARGET#"~/"}" ;;
esac

case "$TARGET" in
  /*) ;;
  *) echo "error: memory-dir must be an absolute path (got: $TARGET)" >&2; exit 2 ;;
esac

if [ ! -d "$TEMPLATES_DIR" ]; then
  echo "error: kit memory-templates/ not found at $TEMPLATES_DIR" >&2
  exit 1
fi

if [ ! -d "$TARGET" ]; then
  if [ "$INFERRED" -eq 1 ]; then
    echo "error: couldn't find an auto-memory dir for \$PWD." >&2
    echo "       Inferred path: $TARGET" >&2
    echo "       Either cd into a kit-bootstrapped repo first, or pass the" >&2
    echo "       memory-dir explicitly: sync-memory.sh <path>" >&2
  else
    echo "error: target memory dir does not exist: $TARGET" >&2
    echo "       Run bootstrap.sh first to seed initial memory." >&2
  fi
  exit 1
fi

if [ "$DRY_RUN" -eq 1 ]; then
  echo "=== DRY RUN — no files will be written ==="
fi
echo "Source:  $TEMPLATES_DIR"
if [ "$INFERRED" -eq 1 ]; then
  echo "Target:  $TARGET  (inferred from \$PWD)"
else
  echo "Target:  $TARGET"
fi
echo

COPIED=()
REFRESHED=()
SKIPPED_EXISTING=()
SKIPPED_RESERVED=()
OUTDATED=()
PRESENT=()

HISTORY=0
if kit_has_history; then
  HISTORY=1
elif [ "$REFRESH" -eq 1 ] || [ "$INDEX" -eq 1 ]; then
  echo "note: $KIT_ROOT is not a git checkout — no kit history to compare against;"
  echo "      differing copies are reported, not refreshed, and MEMORY.md is left alone."
  echo
fi

for src in "$TEMPLATES_DIR"/*.md; do
  [ -e "$src" ] || continue
  name="$(basename "$src")"

  if is_skipped "$name"; then
    SKIPPED_RESERVED+=("$name")
    continue
  fi

  if [ -e "$TARGET/$name" ]; then
    PRESENT+=("$name")
    if cmp -s "$src" "$TARGET/$name"; then
      SKIPPED_EXISTING+=("$name")
    elif [ "$REFRESH" -eq 1 ] && [ "$HISTORY" -eq 1 ] && is_unedited_kit_copy "$name" "$TARGET/$name"; then
      if [ "$DRY_RUN" -eq 1 ]; then
        echo "  ~ would refresh $name (unedited older kit version)"
      else
        cp "$src" "$TARGET/$name"
        echo "  ✓ refreshed $name (was an unedited older kit version)"
      fi
      REFRESHED+=("$name")
    else
      OUTDATED+=("$name")
    fi
    continue
  fi

  if [ "$DRY_RUN" -eq 1 ]; then
    echo "  + would copy $name"
  else
    cp "$src" "$TARGET/$name"
    echo "  ✓ copied $name"
  fi
  COPIED+=("$name")
  PRESENT+=("$name")
done

# ── MEMORY.md index ──────────────────────────────────────────────────────
INDEX_ADDED=()
INDEX_REPLACED=()
INDEX_KEPT=()
INDEX_FILE="$TARGET/MEMORY.md"
INDEX_ACTIVE=0
if [ "$INDEX" -eq 1 ] && [ "$HISTORY" -eq 1 ] && [ -f "$INDEX_FILE" ] && [ "${#PRESENT[@]}" -gt 0 ]; then
  INDEX_ACTIVE=1
  HIST_LINES="$(mktemp)"
  kit_history_index_lines > "$HIST_LINES"
  for name in "${PRESENT[@]}"; do
    current="$(suggested_index_line "$name" | head -1)"
    [ -n "$current" ] || continue
    existing="$(target_index_lines "$INDEX_FILE" "$name")"
    if [ -z "$existing" ]; then
      if [ "$DRY_RUN" -eq 1 ]; then
        echo "  + would add MEMORY.md line for $name"
      else
        append_line "$INDEX_FILE" "$current"
        echo "  ✓ added MEMORY.md line for $name"
      fi
      INDEX_ADDED+=("$name")
    elif [ "$(printf '%s\n' "$existing" | wc -l | tr -d ' ')" -ne 1 ]; then
      INDEX_KEPT+=("$name (more than one line)")
    elif [ "$existing" = "$current" ]; then
      :
    elif grep -qxF -- "$existing" "$HIST_LINES"; then
      if [ "$DRY_RUN" -eq 1 ]; then
        echo "  ~ would replace older kit MEMORY.md line for $name"
      else
        replace_line "$INDEX_FILE" "$existing" "$current"
        echo "  ✓ replaced older kit MEMORY.md line for $name"
      fi
      INDEX_REPLACED+=("$name")
    else
      INDEX_KEPT+=("$name")
    fi
  done
  rm -f "$HIST_LINES"
fi

echo
if [ "${#COPIED[@]}" -eq 0 ] && [ "${#REFRESHED[@]}" -eq 0 ] && [ "${#OUTDATED[@]}" -eq 0 ] \
   && [ "${#INDEX_ADDED[@]}" -eq 0 ] && [ "${#INDEX_REPLACED[@]}" -eq 0 ]; then
  echo "Already in sync — no files to copy or refresh, no outdated content."
  if [ "${#SKIPPED_RESERVED[@]}" -gt 0 ]; then
    echo "Skipped (user-customized, never auto-synced): ${SKIPPED_RESERVED[*]}"
  fi
  exit 0
fi

if [ "${#COPIED[@]}" -gt 0 ]; then
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "Would copy ${#COPIED[@]} file(s). Re-run without --dry-run to apply."
  else
    echo "Copied ${#COPIED[@]} file(s) into $TARGET."
  fi
fi

if [ "${#REFRESHED[@]}" -gt 0 ]; then
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "Would refresh ${#REFRESHED[@]} file(s) that are unedited older kit versions."
  else
    echo "Refreshed ${#REFRESHED[@]} file(s) that were unedited older kit versions."
  fi
fi

if [ "$INDEX_ACTIVE" -eq 1 ]; then
  if [ "${#INDEX_ADDED[@]}" -gt 0 ] || [ "${#INDEX_REPLACED[@]}" -gt 0 ]; then
    if [ "$DRY_RUN" -eq 1 ]; then
      echo "Would update MEMORY.md: ${#INDEX_ADDED[@]} line(s) added, ${#INDEX_REPLACED[@]} older kit line(s) replaced."
    else
      echo "MEMORY.md: ${#INDEX_ADDED[@]} line(s) added, ${#INDEX_REPLACED[@]} older kit line(s) replaced."
    fi
  fi
  if [ "${#INDEX_KEPT[@]}" -gt 0 ]; then
    echo "MEMORY.md lines kept as you wrote them (differ from every kit version): ${INDEX_KEPT[*]}"
  fi
elif [ "${#COPIED[@]}" -gt 0 ]; then
  echo
  echo "Suggested MEMORY.md additions (paste the ones you want):"
  echo
  for name in "${COPIED[@]}"; do
    line="$(suggested_index_line "$name")"
    if [ -n "$line" ]; then
      echo "  $line"
    else
      echo "  - [TITLE]($name) — TODO: write a one-line hook"
    fi
  done
  echo
  if [ "$INDEX" -eq 0 ]; then
    echo "MEMORY.md left alone (--no-index)."
  elif [ ! -f "$INDEX_FILE" ]; then
    echo "No MEMORY.md in $TARGET — this script never creates one."
  fi
fi

if [ "${#OUTDATED[@]}" -gt 0 ]; then
  echo
  echo "Outdated files (exist locally but differ from kit's current template):"
  for name in "${OUTDATED[@]}"; do
    echo "  - $name"
  done
  echo
  if [ "$REFRESH" -eq 1 ] && [ "$HISTORY" -eq 1 ]; then
    echo "These match no version the kit has shipped, so they were edited on purpose —"
    echo "this script never overwrites them. Review the kit's version and merge by hand"
    echo "if you want a wording or rule update. Compare with:"
  else
    echo "These were NOT modified. Memory files are meant to be edited and grown,"
    echo "so a local copy almost always differs on purpose — this script never"
    echo "overwrites them. Review the kit's version and merge by hand if you want"
    echo "a wording or rule update. Compare with:"
  fi
  echo
  for name in "${OUTDATED[@]}"; do
    echo "    diff $TEMPLATES_DIR/$name $TARGET/$name"
    break  # show one example, the user can extrapolate
  done
fi
