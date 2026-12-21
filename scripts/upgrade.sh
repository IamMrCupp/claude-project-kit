#!/usr/bin/env bash
# Upgrade orchestrator — runs the kit upgrade flow end-to-end with one
# command. Replaces the multi-step ritual of: pull the kit, run
# sync-memory.sh, run sync-templates.sh (+ --workspace if applicable), run
# install-commands.sh --global.
#
# Run from inside any kit-bootstrapped repo. Paths are inferred from $PWD
# via lib/infer.sh (per #163), so no path args are needed.
#
# Pre-flight:
#   - Kit checkout (where this script lives) must be clean. Refuses to run
#     if uncommitted changes are present, to protect against upgrading
#     against in-flight kit work. Pass --skip-pull to bypass.
#   - $PWD must be inside a kit-bootstrapped repo (must have an auto-memory
#     dir at ~/.claude/projects/<sanitized>/memory/).
#
# Default flow (each step is a separately-tested helper, well-isolated):
#   1. git pull --ff-only on the kit checkout
#   2. sync-memory.sh           — auto-memory templates
#   2b. sync-rules.sh           — working-rules digest in CLAUDE.local.md (#298)
#   3. sync-templates.sh        — working-folder templates
#   4. sync-templates.sh --workspace  — only if $PWD is inside a workspace
#   5. install-scripts.sh --global    — runtime helper scripts (precheck etc.)
#   6. install-commands.sh --global   — slash commands + agents
#
# Each step is invoked with the same $PWD-inference the user would get if
# they ran the helper themselves. See scripts/lib/infer.sh.
#
# Closes #169.
set -euo pipefail

if [ -z "${BASH_VERSION:-}" ]; then
  echo "error: upgrade.sh requires bash" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# shellcheck source=lib/infer.sh
. "$SCRIPT_DIR/lib/infer.sh"

usage() {
  cat <<EOF
Usage: upgrade.sh [options]

Run the kit upgrade flow end-to-end:
  1. (kit checkout) Verify clean, then git pull --ff-only
  2. (current project) sync-memory.sh
  2b. (current project) sync-rules.sh — rules digest in CLAUDE.local.md
  3. (current project) sync-templates.sh
  4. (workspace, if applicable) sync-templates.sh --workspace
  5. (global) install-scripts.sh --global
  6. (global) install-commands.sh --global

Run from inside any kit-bootstrapped repo. Paths inferred from \$PWD.

Options:
  --dry-run         Print the plan; run nothing destructive. Sub-scripts
                    run in their own --dry-run mode where supported.
  --skip-rules      Don't refresh the working-rules block in CLAUDE.local.md.
  --skip-pull       Don't git-pull the kit; assume already current.
                    Also bypasses the kit-checkout-clean pre-flight check.
  --skip-scripts    Don't install/update global helper scripts (Step 5).
                    The slash-command precheck depends on
                    kit-print-memory-pointer.sh being installed at
                    ~/.claude/scripts/ — skipping leaves the precheck
                    broken until you re-run install-scripts.sh manually.
  --skip-commands   Don't install/update global slash commands or agents.
  --force-scripts   Pass --force-update --yes through to install-scripts.sh
                    in Step 5. Overwrites kit-shipped helper scripts in
                    the target with the kit's current versions (with
                    .bak.<timestamp> backups). Use after a kit release
                    that updated existing helper scripts you already have
                    installed (the install-scripts.sh write-once default
                    won't pick those changes up).
  --force-commands  Pass --force-update --yes through to install-commands.sh
                    in Step 6. Overwrites kit-shipped commands / agents in
                    the target with the kit's current templates (with
                    .bak.<timestamp> backups). Files NOT in the kit's
                    templates are still preserved. Use after a kit release
                    that updated existing commands you already have
                    installed (the install-commands.sh write-once default
                    won't pick those changes up).
  -h, --help        Show this help and exit.

Examples:
  # Default — from inside any kit-bootstrapped repo
  cd ~/Code/some-project && ~/Code/claude-project-kit/scripts/upgrade.sh

  # Preview without writing
  ~/Code/claude-project-kit/scripts/upgrade.sh --dry-run

  # Kit already pulled separately
  ~/Code/claude-project-kit/scripts/upgrade.sh --skip-pull

After completion, restart Claude.app (Cmd+Q + reopen) to pick up new
slash commands. Existing commands are preserved (write-once invariant);
to update changed commands, see install-commands.sh --force-update once
issue #170 ships.
EOF
}

DRY_RUN=0
SKIP_PULL=0
SKIP_RULES=0
SKIP_SCRIPTS=0
SKIP_COMMANDS=0
FORCE_SCRIPTS=0
FORCE_COMMANDS=0

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --skip-pull) SKIP_PULL=1; shift ;;
    --skip-rules) SKIP_RULES=1; shift ;;
    --skip-scripts) SKIP_SCRIPTS=1; shift ;;
    --skip-commands) SKIP_COMMANDS=1; shift ;;
    --force-scripts) FORCE_SCRIPTS=1; shift ;;
    --force-commands) FORCE_COMMANDS=1; shift ;;
    -h|--help) usage; exit 0 ;;
    --*) echo "error: unknown option: $1" >&2; usage >&2; exit 2 ;;
    *) echo "error: unexpected positional argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [ "$FORCE_SCRIPTS" -eq 1 ] && [ "$SKIP_SCRIPTS" -eq 1 ]; then
  echo "error: --force-scripts and --skip-scripts are mutually exclusive" >&2
  exit 2
fi
if [ "$FORCE_COMMANDS" -eq 1 ] && [ "$SKIP_COMMANDS" -eq 1 ]; then
  echo "error: --force-commands and --skip-commands are mutually exclusive" >&2
  exit 2
fi

# ─── Pre-flight 1: kit checkout cleanliness ────────────────────────────────
if [ "$SKIP_PULL" -eq 0 ]; then
  if ! git -C "$KIT_ROOT" rev-parse --git-dir >/dev/null 2>&1; then
    echo "error: kit checkout at $KIT_ROOT is not a git repository." >&2
    echo "       Either point this script at a proper checkout, or pass --skip-pull." >&2
    exit 1
  fi
  if ! git -C "$KIT_ROOT" diff --quiet 2>/dev/null \
     || ! git -C "$KIT_ROOT" diff --cached --quiet 2>/dev/null \
     || [ -n "$(git -C "$KIT_ROOT" ls-files --others --exclude-standard 2>/dev/null)" ]; then
    echo "error: kit checkout has uncommitted changes — refusing to upgrade." >&2
    git -C "$KIT_ROOT" status --short | head -5 | sed 's/^/         /' >&2
    echo "       Resolve first (commit / stash / clean), then re-run, or pass --skip-pull." >&2
    exit 1
  fi
fi

# ─── Pre-flight 2: $PWD must be a kit-bootstrapped repo ───────────────────
INFERRED_MEMORY="$(infer_memory_dir)"
if [ ! -d "$INFERRED_MEMORY" ]; then
  echo "error: \$PWD is not inside a kit-bootstrapped repo." >&2
  echo "       Inferred memory path: $INFERRED_MEMORY" >&2
  echo "       cd into a kit-bootstrapped repo first, then re-run." >&2
  exit 1
fi

WORKING_FOLDER="$(infer_working_folder)"
WORKSPACE_ROOT="$(infer_workspace_root)"

# ─── Plan summary ─────────────────────────────────────────────────────────
if [ "$DRY_RUN" -eq 1 ]; then
  echo "=== DRY RUN — no changes will be made ==="
fi
echo "Upgrade plan"
echo "  Kit:             $KIT_ROOT"
echo "  Repo (\$PWD):     $PWD"
if [ "$SKIP_PULL" -eq 1 ]; then
  echo "  Step 1 (pull):       SKIPPED (--skip-pull)"
else
  echo "  Step 1 (pull):       git pull --ff-only origin main"
fi
echo "  Step 2 (memory):     sync-memory.sh        → $INFERRED_MEMORY"
if [ "$SKIP_RULES" -eq 1 ]; then
  echo "  Step 2b (rules):     SKIPPED (--skip-rules)"
else
  echo "  Step 2b (rules):     sync-rules.sh         → CLAUDE.local.md"
fi
if [ -n "$WORKING_FOLDER" ]; then
  echo "  Step 3 (templates):  sync-templates.sh     → $WORKING_FOLDER"
else
  echo "  Step 3 (templates):  SKIPPED (no working folder inferred from auto-memory)"
fi
if [ -n "$WORKSPACE_ROOT" ]; then
  echo "  Step 4 (workspace):  sync-templates.sh --workspace  → $WORKSPACE_ROOT"
else
  echo "  Step 4 (workspace):  SKIPPED (not in a workspace)"
fi
if [ "$SKIP_SCRIPTS" -eq 1 ]; then
  echo "  Step 5 (scripts):    SKIPPED (--skip-scripts)"
elif [ "$FORCE_SCRIPTS" -eq 1 ]; then
  echo "  Step 5 (scripts):    install-scripts.sh --global --force-update --yes"
else
  echo "  Step 5 (scripts):    install-scripts.sh --global"
fi
if [ "$SKIP_COMMANDS" -eq 1 ]; then
  echo "  Step 6 (commands):   SKIPPED (--skip-commands)"
elif [ "$FORCE_COMMANDS" -eq 1 ]; then
  echo "  Step 6 (commands):   install-commands.sh --global --force-update --yes"
else
  echo "  Step 6 (commands):   install-commands.sh --global"
fi
echo

if [ "$DRY_RUN" -eq 1 ]; then
  echo "(dry-run; no changes were made — re-run without --dry-run to execute)"
  exit 0
fi

# ─── Step 1 — pull ────────────────────────────────────────────────────────
if [ "$SKIP_PULL" -eq 0 ]; then
  echo "── Step 1 — pulling kit checkout ──"
  git -C "$KIT_ROOT" pull --ff-only origin main
  echo
fi

# ─── Step 2 — sync memory ─────────────────────────────────────────────────
echo "── Step 2 — syncing memory ──"
"$SCRIPT_DIR/sync-memory.sh"
echo

# ─── Step 2b — refresh the working-rules digest in CLAUDE.local.md ────────
if [ "$SKIP_RULES" -eq 0 ]; then
  echo "── Step 2b — refreshing working rules in CLAUDE.local.md ──"
  if ! "$SCRIPT_DIR/sync-rules.sh" --memory-dir "$INFERRED_MEMORY"; then
    echo "  ! sync-rules.sh failed — CLAUDE.local.md not refreshed; the rest of the upgrade continues." >&2
  fi
  echo
fi

# ─── Step 3 — sync templates (working-folder mode) ────────────────────────
if [ -n "$WORKING_FOLDER" ]; then
  echo "── Step 3 — syncing working-folder templates ──"
  "$SCRIPT_DIR/sync-templates.sh"
  echo
else
  echo "── Step 3 — skipped (no working folder inferred) ──"
  echo
fi

# ─── Step 4 — sync templates (workspace mode) ─────────────────────────────
if [ -n "$WORKSPACE_ROOT" ]; then
  echo "── Step 4 — syncing workspace templates ──"
  "$SCRIPT_DIR/sync-templates.sh" --workspace
  echo
fi

# ─── Step 5 — install scripts ─────────────────────────────────────────────
if [ "$SKIP_SCRIPTS" -eq 0 ]; then
  if [ "$FORCE_SCRIPTS" -eq 1 ]; then
    echo "── Step 5 — installing/updating global helper scripts (--force-update) ──"
    "$SCRIPT_DIR/install-scripts.sh" --global --force-update --yes
  else
    echo "── Step 5 — installing global helper scripts ──"
    "$SCRIPT_DIR/install-scripts.sh" --global
  fi
  echo
fi

# ─── Step 6 — install commands ────────────────────────────────────────────
if [ "$SKIP_COMMANDS" -eq 0 ]; then
  if [ "$FORCE_COMMANDS" -eq 1 ]; then
    echo "── Step 6 — installing/updating global slash commands + agents (--force-update) ──"
    "$SCRIPT_DIR/install-commands.sh" --global --force-update --yes
  else
    echo "── Step 6 — installing global slash commands + agents ──"
    "$SCRIPT_DIR/install-commands.sh" --global
  fi
  echo
fi

echo "✓ Upgrade complete."
echo
echo "Next steps:"
echo "  • Restart Claude.app (Cmd+Q + reopen) to pick up new slash commands."
if [ "$FORCE_SCRIPTS" -eq 0 ] && [ "$SKIP_SCRIPTS" -eq 0 ]; then
  echo "  • Existing helper scripts were preserved (write-once invariant). To update"
  echo "    changed scripts to the kit's current versions, re-run with --force-scripts."
fi
if [ "$FORCE_COMMANDS" -eq 0 ] && [ "$SKIP_COMMANDS" -eq 0 ]; then
  echo "  • Existing commands were preserved (write-once invariant). To update"
  echo "    changed commands to the kit's current templates, re-run with --force-commands."
fi
