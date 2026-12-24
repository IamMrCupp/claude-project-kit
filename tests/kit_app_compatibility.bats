#!/usr/bin/env bats
# Regression guard for #290 — the kit-vs-app orchestration compatibility list.
#
# docs/kit-vs-app-compatibility.md lists every kit rule that touches
# orchestration (spawning sessions, CI watching, pushing, merging, session
# end) and states which side wins when the Claude desktop app's own
# instructions say something different. Each decision also lives in the
# template it applies to, so a session that loads only the memory sees it.
# These tests keep the table and the templates in step.

load 'helpers'

DOC="$KIT_ROOT/docs/kit-vs-app-compatibility.md"
TEMPLATES="$KIT_ROOT/memory-templates"

@test "the compatibility list exists with its anchor issue and a re-check section" {
  [ -f "$DOC" ]
  grep -q 'issues/290' "$DOC"
  grep -q '^## Re-check after app updates' "$DOC"
  grep -q 'Record the check in `SESSION-LOG.md`' "$DOC"
}

@test "every memory template the table names ships in memory-templates/" {
  names="$(grep -oE 'feedback_[a-z_]+\.md' "$DOC" | sort -u)"
  [ -n "$names" ]
  for n in $names; do
    [ -f "$TEMPLATES/$n" ] || { echo "table names a template that does not ship: $n"; return 1; }
  done
}

@test "the table covers the known conflicts the issue lists" {
  grep -q 'feedback_watch_ci_in_background.md' "$DOC"
  grep -q 'feedback_chips_use_the_kit.md' "$DOC"
  grep -q 'feedback_session_scope.md' "$DOC"
  grep -q 'feedback_keep_rolling.md' "$DOC"
  grep -q 'feedback_push_branches.md' "$DOC"
  grep -qi 'merge when green' "$DOC"
  grep -q '`/session-handoff` is the close' "$DOC"
  grep -q 'Auto-fix' "$DOC"
  grep -q 'update_plan' "$DOC"
  grep -qi 'side-session' "$DOC"
}

@test "every row of the table has a decision in bold" {
  # Table rows: lines starting with "| **" (skip header + separator). Each
  # must have a bolded decision in its last cell.
  rows="$(grep -E '^\| \*\*' "$DOC")"
  [ -n "$rows" ]
  while IFS= read -r row; do
    decision="$(echo "$row" | awk -F'|' '{print $(NF-1)}')"
    echo "$decision" | grep -qE '\*\*[^*]+\*\*' || { echo "row without a bold decision: $row"; return 1; }
  done <<<"$rows"
}

@test "templates with a real app conflict carry their 'When the app says otherwise' note and point at the list" {
  for t in feedback_watch_ci_in_background.md feedback_push_branches.md feedback_keep_rolling.md; do
    grep -q 'When the app says otherwise' "$TEMPLATES/$t" || { echo "$t: missing note"; return 1; }
    grep -q 'docs/kit-vs-app-compatibility.md' "$TEMPLATES/$t" || { echo "$t: missing pointer"; return 1; }
  done
  # The two spawned-session templates state the override in their own words.
  grep -q 'docs/kit-vs-app-compatibility.md' "$TEMPLATES/feedback_session_scope.md"
  grep -q 'docs/kit-vs-app-compatibility.md' "$TEMPLATES/feedback_chips_use_the_kit.md"
}

@test "watch-CI template defers to the app's watcher but still requires one green read before merging" {
  t="$TEMPLATES/feedback_watch_ci_in_background.md"
  grep -q 'Auto-fix' "$t"
  grep -q "don't spawn \`gh run watch\`" "$t"
  grep -q 'does not wake on \*green\*' "$t"
  grep -q 'read `gh pr checks' "$t"
  # The description flips with the body (CONVENTIONS.md → Auto-memory).
  grep -q '^description: .*Auto-fix' "$t"
}

@test "README and FEATURES point at the list" {
  grep -q 'docs/kit-vs-app-compatibility.md' "$KIT_ROOT/README.md"
  grep -q 'docs/kit-vs-app-compatibility.md' "$KIT_ROOT/FEATURES.md"
}

@test "the table records Claude Code 2.1.348's advisory auto-memory and where binding rules now live (#300)" {
  grep -q '2\.1\.348' "$DOC"
  grep -q 'sync-rules.sh' "$DOC"
  grep -q 'install-hooks.sh' "$DOC"
  grep -q 'Claude Code CHANGELOG' "$DOC"
  # The old claim that a memory-only session sees each decision must not return.
  run grep -q 'a session that loads only the memory still sees it' "$DOC"
  [ "$status" -ne 0 ]
}
