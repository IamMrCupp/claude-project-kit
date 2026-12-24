#!/usr/bin/env bats
# Regression guard for #276 / #285 / #286 / #288 — the spawned-session starters.
#
# A session started with `start_session` (or a legacy `spawn_task` chip) knows
# only what its brief says. `feedback_chips_use_the_kit.md` tells Claude to open
# every brief in a kit project with the kit itself — /session-start, the
# auto-memory rules the task will hit, issue-first when the tracker is
# user-owned, /session-handoff as the close — then the scope block from
# `feedback_session_scope.md`, and to say nothing about the kit when it isn't
# present. #285 rewrote the rule for `start_session` (the app no longer has
# `spawn_task`; a rule naming a missing tool is a rule a model skips). #286
# added the scope block. #288 made /session-end's confirmation the closing
# question; #322 moved the close to /session-handoff, which writes without asking.
#
# Also guards the template set as a whole: every shipped memory template must
# have an index line in memory-templates/MEMORY.md, because auto-memory loads
# only the index — an unindexed template is invisible to a fresh session.

load 'helpers'

TEMPLATES="$KIT_ROOT/memory-templates"
CHIPS="$TEMPLATES/feedback_chips_use_the_kit.md"
SCOPE="$TEMPLATES/feedback_session_scope.md"
MEMORY_INDEX="$TEMPLATES/MEMORY.md"
EXAMPLE_INDEX="$KIT_ROOT/examples/widget-tracker/memory-example/MEMORY.md"
SESSION_END_CMD="$KIT_ROOT/templates/.claude/commands/session-end.md"
HANDOFF_CMD="$KIT_ROOT/templates/.claude/commands/session-handoff.md"
ROLLING="$TEMPLATES/feedback_keep_rolling.md"

# Only the bootstrap test builds a sandbox; the rest are static reads.
teardown() { [ -z "${TEST_TMP:-}" ] || bootstrap_teardown; }

# Every [[link]] in a template must resolve to a shipped template.
assert_links_resolve() {
  local file="$1" links name
  links="$(grep -oE '\[\[[a-z_]+\]\]' "$file" | tr -d '[]' | sort -u)"
  [ -n "$links" ]
  for name in $links; do
    [ -f "$TEMPLATES/$name.md" ] || { echo "dangling link in $(basename "$file"): [[$name]]"; return 1; }
  done
}

# ---------------------------------------------------------------------------
# feedback_chips_use_the_kit.md — the brief rule (#285 rewrite)
# ---------------------------------------------------------------------------

@test "feedback_chips_use_the_kit.md exists with feedback frontmatter written for start_session" {
  [ -f "$CHIPS" ]
  [ "$(head -1 "$CHIPS")" = "---" ]
  grep -q '^name: ' "$CHIPS"
  grep -q '^description: .*start_session' "$CHIPS"
  grep -q '^type: feedback$' "$CHIPS"
}

@test "chip rule keeps a note for clients that still have spawn_task" {
  grep -q 'spawn_task' "$CHIPS"
  # ...but the rule itself is no longer framed around it.
  run grep -c 'spawn_task' "$CHIPS"
  [ "$output" -le 3 ]
}

@test "chip rule opens with /session-start and says to run it even when the hook has loaded the files" {
  grep -q '1\. \*\*Invoke `/session-start`' "$CHIPS"
  grep -q 'even though the SessionStart hook may already have loaded' "$CHIPS"
}

@test "chip rule says to name the auto-memory rules the task will hit" {
  grep -q '2\. \*\*Follow this project.s auto-memory rules — and name the ones the task will hit' "$CHIPS"
}

@test "chip rule is issue-first for user-owned trackers and links the tracker-authority starter" {
  grep -q '3\. \*\*Issue-first when the tracker is user-owned\*\* (\[\[feedback_no_tracker_creation\]\])' "$CHIPS"
}

@test "chip rule finishes with /session-handoff as the close, not /session-end (#322)" {
  grep -q '4\. \*\*Finish with `/session-handoff` — it is the close' "$CHIPS"
  grep -q 'Not `/session-end`: that one stops and waits for a yes' "$CHIPS"
}

@test "chip rule says the four points go in prompt for fresh starts and in the brief for fork starts (#285)" {
  grep -q 'Put the four points and the scope block in `prompt`' "$CHIPS"
  grep -q 'For `fork`, the four points and the scope block go in the brief too' "$CHIPS"
}

@test "chip rule says background carries the binding constraints, not only the goal (#285)" {
  grep -q 'the binding constraints — not only the goal — in `background`' "$CHIPS"
}

@test "chip rule covers initiation, fork vs fresh, the start limits, and SendMessage follow-ups (#285)" {
  grep -q '`user_asked` starts the session now' "$CHIPS"
  grep -q '`offer` shows the user a card' "$CHIPS"
  grep -q '`own_initiative` is a proposal card' "$CHIPS"
  grep -q 'proposal cards cannot carry `cwd`' "$CHIPS"
  grep -q 'cannot be started while the user is on Remote Control' "$CHIPS"
  grep -q 'a start is refused' "$CHIPS"
  grep -q '`SendMessage`' "$CHIPS"
}

@test "chip rule carries the four-line scope block for every brief (#286)" {
  grep -q '^> \*\*Scope:\*\* this brief only' "$CHIPS"
  grep -q '^> \*\*Sessions:\*\* start, fork, or propose none unless this brief says you may' "$CHIPS"
  grep -q '^> \*\*Shared resources:\*\* .*read-only unless named here' "$CHIPS"
  grep -q '^> \*\*Finish:\*\* report what was done and what was not, run `/session-handoff`, then stop' "$CHIPS"
}

@test "chip rule says nothing about the kit when the kit is absent" {
  grep -q '\*\*Kit absent\*\* → say nothing about it' "$CHIPS"
}

@test "chip rule carries no project-specific leftovers from its source" {
  run grep -niE 'openscad|3d-printer|ubuntu|audio|device picker' "$CHIPS" "$SCOPE"
  [ "$status" -ne 0 ]
}

@test "every [[link]] in the chip rule resolves to a shipped memory template" {
  assert_links_resolve "$CHIPS"
}

# ---------------------------------------------------------------------------
# feedback_session_scope.md — the scope rule (#286)
# ---------------------------------------------------------------------------

@test "feedback_session_scope.md exists with feedback frontmatter and flags the app-default override" {
  [ -f "$SCOPE" ]
  [ "$(head -1 "$SCOPE")" = "---" ]
  grep -q '^name: ' "$SCOPE"
  grep -q '^description: ' "$SCOPE"
  grep -q '^type: feedback$' "$SCOPE"
  grep -qi '^description: .*override the desktop app' "$SCOPE"
}

@test "scope rule states the four rules: scope, no new sessions, shared read-only, fixed finish" {
  grep -q '1\. \*\*Scope is the brief\.\*\*' "$SCOPE"
  grep -q '2\. \*\*No new sessions\.\*\*' "$SCOPE"
  grep -q '3\. \*\*Shared resources are read-only\.\*\*' "$SCOPE"
  grep -q '4\. \*\*The finish is fixed\.\*\*' "$SCOPE"
}

@test "scope rule is issue-first for out-of-scope work and ends with /session-handoff (#322)" {
  grep -q 'filed as an issue' "$SCOPE"
  grep -q 'run `/session-handoff`, which writes without asking, then stop' "$SCOPE"
  grep -q 'Then `/session-handoff`, then stop' "$SCOPE"
}

@test "scope rule and chip rule link each other" {
  grep -qF '[[feedback_chips_use_the_kit]]' "$SCOPE"
  grep -qF '[[feedback_session_scope]]' "$CHIPS"
  assert_links_resolve "$SCOPE"
}

# ---------------------------------------------------------------------------
# /session-handoff is the close (#322, was /session-end in #288)
# ---------------------------------------------------------------------------

@test "session-handoff command says it is the close for a briefed session (#322)" {
  grep -q '^description: .*The close for spawned sessions' "$HANDOFF_CMD"
  grep -q 'command is the close' "$HANDOFF_CMD"
  grep -q 'feedback_session_scope' "$HANDOFF_CMD"
}

@test "session-end command sends a briefed session to /session-handoff (#322)" {
  grep -q "command isn't the close — \`/session-handoff\` is" "$SESSION_END_CMD"
  grep -q 'feedback_session_scope' "$SESSION_END_CMD"
}

@test "keep-rolling rule names /session-handoff as the close (#322)" {
  grep -q 'point 4: `/session-handoff`, stop' "$ROLLING"
  run grep -c '/session-end' "$ROLLING"
  [ "$output" -eq 0 ]
}

# ---------------------------------------------------------------------------
# Index + example + bootstrap plumbing
# ---------------------------------------------------------------------------

@test "MEMORY.md index carries lines for both rules, framed for start_session" {
  grep -qF '(feedback_chips_use_the_kit.md)' "$MEMORY_INDEX"
  grep -qF '(feedback_session_scope.md)' "$MEMORY_INDEX"
  grep -q '(feedback_chips_use_the_kit.md) — every `start_session` brief' "$MEMORY_INDEX"
  grep -q '(feedback_session_scope.md) — .*override the app' "$MEMORY_INDEX"
}

@test "every shipped memory template has an index line in MEMORY.md" {
  for f in "$TEMPLATES"/*.md; do
    name="$(basename "$f")"
    [ "$name" = "MEMORY.md" ] && continue
    grep -qF "($name)" "$MEMORY_INDEX" || { echo "unindexed template: $name"; return 1; }
  done
}

@test "widget-tracker memory example lists both rules among shipped starters" {
  grep -qF '`feedback_chips_use_the_kit.md`' "$EXAMPLE_INDEX"
  grep -qF '`feedback_session_scope.md`' "$EXAMPLE_INDEX"
}

@test "bootstrap copies both rules into auto-memory" {
  bootstrap_setup
  run "$BOOTSTRAP" "$TEST_WF"
  [ "$status" -eq 0 ]
  [ -f "$(memory_dir)/feedback_chips_use_the_kit.md" ]
  [ -f "$(memory_dir)/feedback_session_scope.md" ]
}

@test "every MEMORY.md template index line stays one short line (<= 150 chars) (#301)" {
  # Claude Code loads the index as notes, "one line per memory"; rule text
  # belongs in the topic file and the CLAUDE.local.md digest, not here.
  while IFS= read -r line; do
    len="$(printf '%s' "$line" | wc -m | tr -d ' ')"
    [ "$len" -le 150 ] || { echo "index line is $len chars: $line"; return 1; }
  done < <(grep -E '^- \[' "$MEMORY_INDEX")
}
