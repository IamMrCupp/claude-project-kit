#!/usr/bin/env bash
# Wire the kit's enforcement hooks into ~/.claude/settings.json (#265, #299).
#
# install-scripts.sh copies the hook scripts to ~/.claude/scripts/, but until
# now SETUP.md left the last mile — "back up settings.json and merge this
# JSON" — to the user, and that step kept not happening. Since Claude Code
# 2.1.348 treats auto-memory as notes rather than instructions, these hooks are
# the only layer that still holds the commit-format and branch-first rules no
# matter what the model decides, so wiring them is not optional polish.
#
# Registers, as command hooks:
#   - block-forbidden-commit-patterns.sh   (PreToolUse, matcher: Bash)
#   - block-edit-on-protected-branch.sh    (PreToolUse, matcher: Edit|Write|MultiEdit|NotebookEdit)
#   - kit-post-merge-writeback.sh          (PostToolUse, matcher: Bash) — the
#     SESSION-LOG writeback reminder right after `gh pr merge` (#267)
# Optionally (--clear-attribution) hides Claude Code's own commit trailer, PR
# attribution line and session link, so they stop competing with
# feedback_no_ai_coauthor every session.
#
# Idempotent: keyed on the command string (settings.json is strict JSON, so
# the .gitignore managed-block marker trick doesn't transfer). Non-kit hooks,
# permissions and attribution values are never changed. Timestamped backup
# before any write. Uses python3 for the JSON merge, like bootstrap.sh's
# other settings.json writers — no jq needed for the install itself.
set -euo pipefail

if [ -z "${BASH_VERSION:-}" ]; then
  echo "error: install-hooks.sh requires bash" >&2
  exit 1
fi

usage() {
  cat <<EOF
Usage: install-hooks.sh --global [options]

Register the kit's hooks in ~/.claude/settings.json:
  - block-forbidden-commit-patterns.sh  (PreToolUse: Bash)
  - block-edit-on-protected-branch.sh   (PreToolUse: Edit|Write|MultiEdit|NotebookEdit)
  - kit-post-merge-writeback.sh         (PostToolUse: Bash — SESSION-LOG
                                         writeback reminder after gh pr merge)
The scripts must already be installed in ~/.claude/scripts/ (run
install-scripts.sh --global first); a missing script is skipped, not wired.

Options:
  --global             Target ~/.claude/settings.json (required; the only
                       scope supported today).
  --clear-attribution  Also hide Claude Code's own commit trailer, PR
                       attribution line and session link: sets
                       attribution.commit and attribution.pr to "" and
                       attribution.sessionUrl to false, leaving any key you
                       already set untouched.
  --dry-run            Print the resulting settings.json; write nothing.
  --yes                Don't ask before writing (required when stdin is not
                       a terminal).
  -h, --help           Show this help and exit.

Idempotent: re-running is a no-op. Existing hooks, permissions and other
settings survive untouched. A timestamped backup is written before any change.
EOF
}

GLOBAL=0
DRY_RUN=0
ASSUME_YES=0
CLEAR_ATTRIBUTION=0

while [ $# -gt 0 ]; do
  case "$1" in
    --global) GLOBAL=1; shift ;;
    --clear-attribution) CLEAR_ATTRIBUTION=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    --yes) ASSUME_YES=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "error: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [ "$GLOBAL" -eq 0 ]; then
  echo "error: pass --global (the only supported scope)" >&2
  usage >&2
  exit 2
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "error: python3 not found — needed to merge ~/.claude/settings.json safely." >&2
  echo "       See SETUP.md §Optional: commit-format enforcement hook for the manual snippet." >&2
  exit 1
fi

SCRIPTS_DIR="$HOME/.claude/scripts"
SETTINGS_DIR="$HOME/.claude"
SETTINGS_FILE="$SETTINGS_DIR/settings.json"

# event|name|matcher triples — single source of truth for what this script wires.
HOOKS=(
  "PreToolUse|block-forbidden-commit-patterns.sh|Bash"
  "PreToolUse|block-edit-on-protected-branch.sh|Edit|Write|MultiEdit|NotebookEdit"
  "PostToolUse|kit-post-merge-writeback.sh|Bash"
)

HOOK_ARGS=()
for entry in "${HOOKS[@]}"; do
  event="${entry%%|*}"
  rest="${entry#*|}"
  name="${rest%%|*}"
  matcher="${rest#*|}"
  path="$SCRIPTS_DIR/$name"
  if [ -x "$path" ]; then
    HOOK_ARGS+=("$event" "$matcher" "$path")
  else
    echo "  ! $path not installed — skipping (run install-scripts.sh --global, then re-run)" >&2
  fi
done

if [ "${#HOOK_ARGS[@]}" -gt 0 ] && ! command -v jq >/dev/null 2>&1; then
  echo "  ! jq not found — the hooks read their input with jq and will let everything through without it." >&2
fi

if [ "${#HOOK_ARGS[@]}" -eq 0 ] && [ "$CLEAR_ATTRIBUTION" -eq 0 ]; then
  echo "Nothing to install."
  exit 0
fi

# Python does the plan (and, with APPLY=1, the write to a temp file). Output:
# line 1 = NOCHANGE | CHANGE, then human-readable plan lines, then (dry-run)
# the merged JSON after a "---JSON---" line.
merge() {
  # merge <apply 0|1> <out-file>
  python3 - "$SETTINGS_FILE" "$1" "$2" "$CLEAR_ATTRIBUTION" "$DRY_RUN" "${HOOK_ARGS[@]+"${HOOK_ARGS[@]}"}" <<'PY'
import json, os, sys

settings_file, apply, out_file, clear_attr, dry_run = sys.argv[1:6]
pairs = sys.argv[6:]
hooks_wanted = [(pairs[i], pairs[i + 1], pairs[i + 2]) for i in range(0, len(pairs), 3)]

if os.path.exists(settings_file):
    try:
        with open(settings_file) as f:
            data = json.load(f)
    except json.JSONDecodeError as e:
        print(f"ERROR could not parse {settings_file}: {e}", file=sys.stderr)
        sys.exit(2)
    if not isinstance(data, dict):
        print(f"ERROR {settings_file} is not a JSON object", file=sys.stderr)
        sys.exit(2)
else:
    data = {}

plan = []

hooks = data.get("hooks", {})
if not isinstance(hooks, dict):
    print(f"ERROR hooks in {settings_file} is not an object", file=sys.stderr)
    sys.exit(2)
events = {}
for event, _, _ in hooks_wanted:
    lst = hooks.get(event, [])
    if not isinstance(lst, list):
        print(f"ERROR hooks.{event} in {settings_file} is not a list", file=sys.stderr)
        sys.exit(2)
    events[event] = lst

def registered(event, cmd):
    return any(
        isinstance(h, dict) and h.get("command") == cmd
        for group in events[event] if isinstance(group, dict)
        for h in (group.get("hooks") or [])
    )

for event, matcher, cmd in hooks_wanted:
    if registered(event, cmd):
        plan.append(f"  ✓ {event} hook already registered: {cmd}")
    else:
        events[event].append({"matcher": matcher, "hooks": [{"type": "command", "command": cmd}]})
        plan.append(f"  + {event} hook ({matcher}): {cmd}")

if hooks_wanted:
    for event, lst in events.items():
        hooks[event] = lst
    data["hooks"] = hooks

if clear_attr == "1":
    attr = data.get("attribution")
    if attr is False:
        plan.append("  ✓ attribution already off (false)")
    elif attr is None or isinstance(attr, dict):
        attr = dict(attr or {})
        wanted = {"commit": "", "pr": "", "sessionUrl": False}
        for key, val in wanted.items():
            if key in attr:
                plan.append(f"  ✓ attribution.{key} already set — left as is")
            else:
                attr[key] = val
                plan.append(f"  + attribution.{key} = {json.dumps(val)}")
        data["attribution"] = attr
    else:
        plan.append("  ! attribution has an unexpected type — left as is")

changed = any(line.startswith("  +") for line in plan)
print("CHANGE" if changed else "NOCHANGE")
for line in plan:
    print(line)

if changed and dry_run == "1":
    print("---JSON---")
    print(json.dumps(data, indent=2))

if changed and apply == "1":
    with open(out_file, "w") as f:
        json.dump(data, f, indent=2)
        f.write("\n")
PY
}

result="$(merge 0 /dev/null)" || { echo "error: could not read $SETTINGS_FILE" >&2; exit 1; }
status_line="$(printf '%s\n' "$result" | head -1)"

echo "Kit hooks → $SETTINGS_FILE"
printf '%s\n' "$result" | tail -n +2 | sed '/^---JSON---$/,$d'

if [ "$status_line" = "NOCHANGE" ]; then
  echo "Already in place — no change."
  exit 0
fi

if [ "$DRY_RUN" -eq 1 ]; then
  echo
  echo "Resulting settings.json:"
  printf '%s\n' "$result" | sed -n '/^---JSON---$/,$p' | tail -n +2
  echo "(dry-run — no changes written)"
  exit 0
fi

if [ "$ASSUME_YES" -eq 0 ]; then
  if [ -t 0 ]; then
    printf 'Write these changes to %s? [y/N] ' "$SETTINGS_FILE"
    read -r ans || ans=""
    case "$ans" in
      y|Y|yes|YES) ;;
      *) echo "Aborted — nothing written."; exit 1 ;;
    esac
  else
    echo "error: not a terminal — re-run with --yes to write the changes above." >&2
    exit 1
  fi
fi

mkdir -p "$SETTINGS_DIR"
backup=""
if [ -f "$SETTINGS_FILE" ]; then
  backup="$SETTINGS_FILE.bak.$(date +%Y%m%d-%H%M%S).$RANDOM"
  cp "$SETTINGS_FILE" "$backup"
fi

tmp="$(mktemp "$SETTINGS_DIR/settings.json.tmp.XXXXXX")"
if ! merge 1 "$tmp" >/dev/null || ! python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$tmp"; then
  rm -f "$tmp"
  echo "error: settings.json merge failed — nothing changed" >&2
  exit 1
fi
# cat, not mv: a symlinked settings.json (dotfiles managers) keeps its link
# and the target gets the change.
cat "$tmp" > "$SETTINGS_FILE"
rm -f "$tmp"

if [ -n "$backup" ]; then
  echo "  ✓ updated $SETTINGS_FILE (backup: $backup)"
else
  echo "  ✓ created $SETTINGS_FILE"
fi
echo "New sessions pick the hooks up; in an open session, open /hooks once or restart."
