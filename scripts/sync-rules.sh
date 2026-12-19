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

if [ -z "$REPO_DIR" ]; then
  REPO_DIR="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
fi
if [ ! -d "$REPO_DIR" ]; then
  echo "error: repo dir not found: $REPO_DIR" >&2
  exit 1
fi
REPO_DIR="$(cd "$REPO_DIR" && pwd)"

if [ -z "$MEMORY_DIR" ]; then
  # Same derivation as kit-print-memory-pointer.sh: the main checkout keys
  # auto-memory, so a linked worktree resolves to the main repo's memory.
  common_dir="$(git -C "$REPO_DIR" rev-parse --path-format=absolute --git-common-dir 2>/dev/null || true)"
  if [ -n "$common_dir" ]; then
    key_root="$(dirname "$common_dir")"
  else
    key_root="$REPO_DIR"
  fi
  MEMORY_DIR="$HOME/.claude/projects/$(printf '%s' "$key_root" | sed 's|[/.]|-|g')/memory"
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
    echo "  ! CLAUDE.local.md is not git-ignored in $REPO_DIR — add it to .gitignore so it is never committed."
  fi
fi
if [ -f "$REPO_DIR/AGENTS.md" ]; then
  echo "  ! This repo has an AGENTS.md. With a CLAUDE.local.md present, Claude Code reads it instead of"
  echo "    AGENTS.md unless /config → Project instructions is set to claude-md-and-agents-md."
fi

exit 0
