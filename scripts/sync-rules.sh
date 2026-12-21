#!/usr/bin/env bash
# Mirror a project's binding working rules into <repo>/CLAUDE.local.md.
#
# Why: since Claude Code 2.1.348, auto memory's MEMORY.md "is no longer
# presented to Claude as instructions it must follow exactly; put strict rules
# in CLAUDE.md". Topic files such as feedback_commit_format.md were never
# loaded at session start in the first place — only their one-line index
# entry. The kit's feedback_* memories are the project's binding rules, so
# they need a foothold in a CLAUDE instruction file (#298).
#
# What it does: reads every feedback_*.md in the project's auto-memory, takes
# the frontmatter `description:` (the rule's headline — CONVENTIONS.md already
# requires it to be flipped together with the body), and writes one line per
# rule into a marker-bracketed managed block in <repo>/CLAUDE.local.md.
# Auto-memory stays the single source (#258): edit the memory file, re-run
# this script, and the digest follows. Text outside the block is never
# touched. CLAUDE.local.md is personal and git-ignored (the kit's .gitignore
# block lists it), so nothing is committed.
#
# Idempotent — a re-run with unchanged memory is a no-op.
set -euo pipefail

if [ -z "${BASH_VERSION:-}" ]; then
  echo "error: sync-rules.sh requires bash" >&2
  exit 1
fi

BLOCK_START="<!-- claude-project-kit rules — managed block START (regenerate with sync-rules.sh; edits inside are overwritten) -->"
BLOCK_END="<!-- claude-project-kit rules — managed block END -->"
BLOCK_START_PREFIX="<!-- claude-project-kit rules — managed block START"

usage() {
  cat <<EOF
Usage: sync-rules.sh [options] [repo-dir]

Write a one-line digest of each feedback_*.md auto-memory rule into a
kit-managed block in <repo-dir>/CLAUDE.local.md, so Claude Code loads the
project's binding rules as instructions (auto-memory is advisory since
Claude Code 2.1.348). Text outside the block is never touched.

Arguments:
  [repo-dir]          Optional. The checkout to write CLAUDE.local.md into.
                      Defaults to the git top-level of \$PWD (the current
                      worktree), or \$PWD outside git.

Options:
  --memory-dir DIR    Auto-memory directory to read. Defaults to the one
                      Claude Code uses for this repo: derived from the main
                      checkout (git common dir), so every worktree reads the
                      same memory.
  --dry-run           Print the block and what would change; write nothing.
  -h, --help          Show this help and exit.

Run it again after editing a feedback_*.md memory (its description: line is
what lands in the digest), and once in each new git worktree — CLAUDE.local.md
is per checkout.
EOF
}

DRY_RUN=0
MEMORY_DIR=""
REPO_DIR=""

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --memory-dir)
      [ $# -ge 2 ] || { echo "error: --memory-dir needs a path" >&2; exit 2; }
      MEMORY_DIR="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "error: unknown option: $1" >&2; usage >&2; exit 2 ;;
    *)
      [ -z "$REPO_DIR" ] || { echo "error: more than one repo-dir given" >&2; exit 2; }
      REPO_DIR="$1"; shift ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/infer.sh
. "$SCRIPT_DIR/lib/infer.sh"

if [ -z "$REPO_DIR" ]; then
  # Logical path, like bootstrap.sh and upgrade.sh (git's --show-toplevel
  # resolves symlinks, which would key a different memory dir).
  REPO_DIR="$(find_repo_root "$PWD")"
fi
if [ ! -d "$REPO_DIR" ]; then
  echo "error: repo dir not found: $REPO_DIR" >&2
  exit 1
fi
REPO_DIR="$(cd "$REPO_DIR" && pwd)"

if [ -z "$MEMORY_DIR" ]; then
  # Same key bootstrap.sh / infer.sh use: the repo path with / and . → -,
  # taken as typed (logical). A linked worktree's .git is a file pointing at
  # the main checkout, and the main checkout keys the memory, so every
  # worktree reads the same dir. git stores that pointer as a physical path,
  # so both forms are tried: logical first, physical second, first hit wins.
  repo_phys="$(cd "$REPO_DIR" && pwd -P)"
  main_log="$REPO_DIR"
  main_phys="$repo_phys"
  if [ -f "$REPO_DIR/.git" ]; then
    common_dir="$(git -C "$REPO_DIR" rev-parse --path-format=absolute --git-common-dir 2>/dev/null || true)"
    if [ -n "$common_dir" ]; then
      main_phys="$(dirname "$common_dir")"
      # Map the main checkout's physical path back onto the logical one by
      # the same worktree → main hop (../.. etc.), so a symlinked parent dir
      # (/tmp → /private/tmp) still lands on the key bootstrap wrote.
      main_log="$(python3 -c 'import os,sys; print(os.path.normpath(os.path.join(sys.argv[1], os.path.relpath(sys.argv[2], sys.argv[3]))))' \
        "$REPO_DIR" "$main_phys" "$repo_phys" 2>/dev/null || echo "$main_phys")"
    fi
  fi
  for key_root in "$main_log" "$main_phys"; do
    candidate="$HOME/.claude/projects/$(sanitize_path_for_memory "$key_root")/memory"
    [ -z "$MEMORY_DIR" ] && MEMORY_DIR="$candidate"   # first candidate names the error if none exists
    if [ -d "$candidate" ]; then
      MEMORY_DIR="$candidate"
      break
    fi
  done
fi

if [ ! -d "$MEMORY_DIR" ]; then
  echo "error: auto-memory directory not found: $MEMORY_DIR" >&2
  echo "       Bootstrap the project first, or pass --memory-dir." >&2
  exit 1
fi

# frontmatter_field <file> <field> — first value of a top-level frontmatter
# field, from the leading --- ... --- block only. Empty if absent.
frontmatter_field() {
  awk -v key="$2" '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---"  { exit }
    NR > 1 {
      if (index($0, key ":") == 1) {
        val = substr($0, length(key) + 2)
        sub(/^[ \t]+/, "", val); sub(/[ \t]+$/, "", val)
        if (val ~ /^".*"$/ || val ~ /^'\''.*'\''$/) val = substr(val, 2, length(val) - 2)
        print val
        exit
      }
    }
  ' "$1"
}

RULE_LINES=()
while IFS= read -r file; do
  [ -n "$file" ] || continue
  desc="$(frontmatter_field "$file" description)"
  [ -n "$desc" ] || continue
  name="$(frontmatter_field "$file" name)"
  base="$(basename "$file")"
  if [ -n "$name" ]; then
    RULE_LINES+=("- **${name}** — ${desc} (\`${base}\`)")
  else
    RULE_LINES+=("- ${desc} (\`${base}\`)")
  fi
done < <(find "$MEMORY_DIR" -maxdepth 1 -type f -name 'feedback_*.md' | LC_ALL=C sort)

TARGET="$REPO_DIR/CLAUDE.local.md"

if [ "${#RULE_LINES[@]}" -eq 0 ]; then
  echo "No feedback_*.md rules with a description: in $MEMORY_DIR — nothing to mirror."
  exit 0
fi

emit_block() {
  echo "$BLOCK_START"
  echo "## Working rules (claude-project-kit)"
  echo
  echo "These are this project's binding working rules. Follow them. Each line is the headline of an"
  echo "auto-memory file in \`$MEMORY_DIR/\` — open that file for the reasons and edge cases"
  echo "before acting on a rule that applies. To change a rule, edit the memory file (body and"
  echo "\`description:\` together), then re-run \`sync-rules.sh\`."
  echo
  local line
  for line in "${RULE_LINES[@]}"; do
    echo "$line"
  done
  echo "$BLOCK_END"
}

NEW_BLOCK="$(emit_block)"

# Current block (if any), byte-exact, for the no-op check.
CURRENT_BLOCK=""
HAS_BLOCK=0
if [ -f "$TARGET" ] && grep -Fq "$BLOCK_START_PREFIX" "$TARGET"; then
  if ! grep -Fxq "$BLOCK_END" "$TARGET"; then
    echo "error: $TARGET has the rules block START marker but no END marker." >&2
    echo "       Rebuilding would drop everything after the START line. Restore the END line" >&2
    echo "       ($BLOCK_END) or delete the block by hand, then re-run." >&2
    exit 1
  fi
  HAS_BLOCK=1
  CURRENT_BLOCK="$(awk -v s="$BLOCK_START_PREFIX" -v e="$BLOCK_END" '
    index($0, s) == 1 { inb = 1 }
    inb { print }
    inb && $0 == e { exit }
  ' "$TARGET")"
fi

if [ "$HAS_BLOCK" -eq 1 ] && [ "$CURRENT_BLOCK" = "$NEW_BLOCK" ]; then
  echo "  ✓ $TARGET already has the current rules block — no change"
  ACTION="none"
elif [ "$HAS_BLOCK" -eq 1 ]; then
  ACTION="replace"
elif [ -f "$TARGET" ]; then
  ACTION="append"
else
  ACTION="create"
fi

if [ "$DRY_RUN" -eq 1 ]; then
  case "$ACTION" in
    replace) echo "Would update the rules block in $TARGET (${#RULE_LINES[@]} rules):" ;;
    append)  echo "Would append a rules block to $TARGET (${#RULE_LINES[@]} rules):" ;;
    create)  echo "Would create $TARGET with a rules block (${#RULE_LINES[@]} rules):" ;;
  esac
  if [ "$ACTION" != "none" ]; then
    printf '%s\n' "$NEW_BLOCK" | sed 's/^/    /'
    echo "  (dry-run — no changes written)"
  fi
elif [ "$ACTION" != "none" ]; then
  tmp="$(mktemp "${TARGET}.tmp.XXXXXX")"
  trap 'rm -f "$tmp"' EXIT
  case "$ACTION" in
    replace)
      # Rebuild: lines before the block, the new block, lines after it.
      awk -v s="$BLOCK_START_PREFIX" -v e="$BLOCK_END" '
        index($0, s) == 1 { exit }
        { print }
      ' "$TARGET" > "$tmp"
      printf '%s\n' "$NEW_BLOCK" >> "$tmp"
      awk -v s="$BLOCK_START_PREFIX" -v e="$BLOCK_END" '
        index($0, s) == 1 { inb = 1; next }
        inb && $0 == e { inb = 0; after = 1; next }
        after { print }
      ' "$TARGET" >> "$tmp"
      ;;
    append)
      cat "$TARGET" > "$tmp"
      if [ -s "$TARGET" ] && [ -n "$(tail -c 1 "$TARGET")" ]; then
        printf '\n' >> "$tmp"
      fi
      [ -s "$TARGET" ] && printf '\n' >> "$tmp"
      printf '%s\n' "$NEW_BLOCK" >> "$tmp"
      ;;
    create)
      printf '%s\n' "$NEW_BLOCK" > "$tmp"
      ;;
  esac
  mv "$tmp" "$TARGET"
  trap - EXIT
  case "$ACTION" in
    replace) echo "  ✓ Updated the rules block in $TARGET (${#RULE_LINES[@]} rules)" ;;
    append)  echo "  ✓ Appended a rules block to $TARGET (${#RULE_LINES[@]} rules)" ;;
    create)  echo "  ✓ Created $TARGET with a rules block (${#RULE_LINES[@]} rules)" ;;
  esac
fi

# Caveats worth surfacing on every run that touches a git repo.
if git -C "$REPO_DIR" rev-parse --git-dir >/dev/null 2>&1; then
  if ! git -C "$REPO_DIR" check-ignore -q "CLAUDE.local.md" 2>/dev/null; then
    # .git/info/exclude is local-only, so this keeps "the kit commits nothing
    # to your repo" while closing the `git add -A` trap for adopters whose
    # .gitignore block predates CLAUDE.local.md.
    exclude="$(git -C "$REPO_DIR" rev-parse --git-path info/exclude 2>/dev/null || true)"
    if [ "$DRY_RUN" -eq 0 ] && [ -n "$exclude" ]; then
      mkdir -p "$(dirname "$exclude")"
      grep -qxF 'CLAUDE.local.md' "$exclude" 2>/dev/null || printf 'CLAUDE.local.md\n' >> "$exclude"
      echo "  ! CLAUDE.local.md is not git-ignored in $REPO_DIR — added it to $exclude (local only)."
      echo "    Add it to .gitignore to make that stick for every checkout."
    else
      echo "  ! CLAUDE.local.md is not git-ignored in $REPO_DIR — add it to .gitignore so it is never committed."
    fi
  fi
fi
if [ -f "$REPO_DIR/AGENTS.md" ]; then
  echo "  ! This repo has an AGENTS.md. With a CLAUDE.local.md present, Claude Code reads it instead of"
  echo "    AGENTS.md unless /config → Project instructions is set to claude-md-and-agents-md."
fi

exit 0
