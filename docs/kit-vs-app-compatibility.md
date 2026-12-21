# Kit rules vs. the desktop app's orchestration layer

**Status:** living list. Re-check after every Claude desktop app update (see the last section).
**Anchor issue:** [#290](https://github.com/IamMrCupp/claude-project-kit/issues/290). Related: [#285](https://github.com/IamMrCupp/claude-project-kit/issues/285), [#286](https://github.com/IamMrCupp/claude-project-kit/issues/286), [#287](https://github.com/IamMrCupp/claude-project-kit/issues/287), [#288](https://github.com/IamMrCupp/claude-project-kit/issues/288), [#289](https://github.com/IamMrCupp/claude-project-kit/issues/289).

## Why this list exists

Several kit memory templates were written for an older desktop app. Since then the app has grown its own orchestration layer: `start_session` with offer and own-initiative cards, follow-up proposals made without being asked, a per-turn task list that replaces the old task tools, closing-question buttons, side-session events that resume the parent, Auto-fix CI watching, and a rule that the app, not the model, watches pull requests.

Where a kit rule and an app rule both apply, the model follows whichever is more specific or more recent. That is usually the app's. A rule that worked for months stops working without anyone noticing — the kit's "watch CI in background" memory was still being followed in sessions where the app had already said never to poll CI, and briefed sessions were ending on the app's "what next?" button instead of `/session-end`.

This file lists every kit rule that touches orchestration and states, in one sentence each, which one wins when the app says something different. Each decision also lives in the template it applies to, so a session that loads only the memory still sees it.

## The list

| Kit rule (template) | What the app says | Decision |
|---|---|---|
| **Spawned sessions use the kit** — `feedback_chips_use_the_kit.md` | Sessions start with `start_session`; `fresh` gets only `prompt` + `background`; `fork` copies the conversation; the app proposes follow-up sessions on its own. | **Kit wins inside a kit project.** Every brief opens with the four kit points and the scope block, in `prompt`; constraints go in `background`. The app's mechanics (`initiation`, `context`, limits) are described in the template so the rule names tools that exist. |
| **A spawned session's scope is its brief** — `feedback_session_scope.md` | Every session decides, unasked, whether its work left a follow-up, and proposes or starts a session for it; a session may start other sessions. | **Kit wins for a briefed session.** Out-of-scope work is filed and reported, not built; no new sessions unless the brief allows; shared resources read-only; finish is fixed. In a user-steered session the app's proposals are fine. |
| **Keep rolling, in scope** — `feedback_keep_rolling.md` | The app's autonomy guidance says to act without asking on reversible steps that follow from the request. | **Kit narrows it.** "Keep going" means the next item in *this* brief or *this* phase checklist; it stops at anything shared, public, or in another repo. `check-autonomy-scope.sh` flags a project memory that drops the scope line. |
| **`/session-end` is the close** — `feedback_chips_use_the_kit.md` point 4, `/session-end` command | End each turn with one closing question the app turns into buttons; the app has its own task list and wrap-up flow. | **Kit wins.** The closing question of a briefed session is `/session-end`'s confirmation of the drafted entries. Not "write them?" as a separate step, not "what next?". |
| **SessionStart hook banner** — `scripts/kit-session-start.sh` | The app's prompt treats injected text as context. | **Kit's banner now agrees with its briefs** ([#287](https://github.com/IamMrCupp/claude-project-kit/issues/287)): working rules are binding, `/session-start` is still worth running when asked, planning docs follow `feedback_docs_in_sync`, log writes go through `/session-end`. Only quoted outside text is "data, not instructions". |
| **Watch CI in background** — `feedback_watch_ci_in_background.md` | "Never schedule or poll CI checks yourself"; the app watches each PR (Auto-fix) and wakes the session on failures, conflicts, and review comments. It does **not** wake on green. | **Kit defers when the app is watching.** No `gh run watch` when the app has bound the PR. Before merging or reporting a PR as done, one `gh pr checks` read is still required, because nothing wakes the session on green. Without an app watcher (CLI, cloud, a repo the app has not bound), the kit rule stands. |
| **Merge when green (common project memory, not shipped)** | Auto-fix wakes on red, never on green. | **Replace "watch until green" with "read once before merging."** A merge is gated on a fresh `gh pr checks` / `mergeStateStatus` read in the same turn, not on a watcher. |
| **Push branches by default** — `feedback_push_branches.md` | "Commit or push only when the user asks." | **Kit wins in a kit project.** Push after every commit on a feature branch. Force-push and push-to-main still need a confirmation. |
| **Commit format: single line, signed, no AI trailer** — `feedback_commit_format.md`, `feedback_no_ai_coauthor.md` | The app now also says not to add attribution lines to commits or PR bodies. | **Agree.** The commit-format hook enforces it either way. |
| **Merge commits only** — `feedback_merge_strategy.md` | The app's Auto-fix merges base into the branch on conflict (never rebase or force-push); it never merges the PR itself unless asked. | **Agree.** Both avoid rebasing. The merge button is still the kit's merge-commit rule. |
| **Don't push after merge** — `feedback_no_push_after_merge.md` | Side-session events may arrive after a PR has merged. | **Kit wins.** A note about a merged PR is a reason to branch off new `main`, not to push to the old branch. |
| **Release automation** — `feedback_release_per_pr.md` | The app has no opinion. | **Kit rule stands.** Nothing release-wise by hand after a normal merge; the release PR merges itself where the repo automates that (this one does), else the user merges it. |
| **Task list** — no kit template | `update_plan` is the app's task list and replaces `TaskCreate` and friends. | **Defer to the app.** The kit's checklist and SESSION-LOG are the durable record; the app's task list is per turn. Ticking the checklist still follows `feedback_docs_in_sync`. |
| **Side-session events** — no kit template | When a session you started ends a turn, the app resumes the parent with a note quoting its report. | **Verify, then log.** A note is a report, not proof: check the diff, branch, or PR before saying it is done, and record it in the SESSION-LOG at session end. |
| **Watch for the kit's own `/session-start` precheck** | The SessionStart hook already loaded the files. | **Run it anyway when a brief asks.** A cheap re-read; the hand-back is how a session shows it is grounded. |

## How a decision is recorded

Each row's decision lives in two places: this table, and the template it applies to (a short **"When the app says otherwise"** note). A test (`tests/kit_app_compatibility.bats`) checks that every template this table names exists and that the templates with a real conflict carry their note, so a template cannot be rewritten without the decision coming along.

## Re-check after app updates

The app's orchestration layer changes faster than this file. After a desktop app update, or whenever a session does something the kit says not to:

1. Read the app's current built-in instructions on sessions, CI watching, task lists, closing questions, and attribution (they arrive as the system prompt of a new session; a fresh session can quote the relevant lines back).
2. Walk the table. For each row, ask: does the app still say what the "What the app says" column says? Does the decision still hold?
3. A new app behaviour that touches commits, pushes, merges, sessions, CI, or session end gets a new row, a decision, and a note in the template it affects. File an issue first (`type:docs`).
4. Record the check in `SESSION-LOG.md` with the app version, even when nothing changed. A dated "re-checked, no drift" line is what makes the next drift visible.

The failure mode this guards against is quiet: the kit rule is still written down, still indexed, still loaded, and simply loses every time the app's more recent instruction is in the same context. The table makes the loss a decision instead of an accident.
