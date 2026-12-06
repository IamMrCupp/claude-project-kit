---
name: Spawned sessions must be told to use the kit, and told their scope
description: In a kit-bootstrapped project, every session started with `start_session` (or an older `spawn_task` chip) gets a brief that opens with the kit — `/session-start` first, the auto-memory rules the task will hit, issue-first when the tracker is user-owned, `/session-end` as the close — and carries the scope block from `feedback_session_scope`. The four kit points go in `prompt` for `fresh` starts and in the brief for `fork` starts too; `background` carries the binding constraints, not only the goal. If the kit isn't present, the brief says nothing about it.
type: feedback
---

A session started with `start_session` knows only what you hand it. With `context: fresh` that is the `prompt` plus the required `background` field — nothing from this conversation. With `context: fork` it gets a copy of this whole conversation, which sounds like more but is not a brief: the fork inherits this session's habits and its drift along with the task, and nothing in the copied history tells it what *its* job is. Either way the brief has to carry the kit and the scope. (Clients that still have `spawn_task` start a cold session from a chip prompt; treat a chip exactly like a `fresh` brief.)

Open every brief with these four points, then the scope block, then the task:

1. **Invoke `/session-start`** — loads `CONTEXT.md`, `SESSION-LOG.md`, and the current phase checklist from the working folder ([[reference_ai_working_folder]]). Say to run it even though the SessionStart hook may already have loaded the files: it is a cheap re-read, and the hand-back is how the session shows it is grounded.
2. **Follow this project's auto-memory rules — and name the ones the task will hit.** "Follow the rules" on its own gets skimmed past. Spell out the ones in play: branch naming ([[feedback_branch_naming]]), branch first and from an up-to-date base ([[feedback_no_work_on_main]], [[feedback_branch_base]]), signed single-line commits with no AI co-author trailer ([[feedback_commit_format]]), merge commits only ([[feedback_merge_strategy]]), push and watch CI ([[feedback_push_branches]], [[feedback_watch_ci_in_background]]), no manual tagging when release automation is configured ([[feedback_release_per_pr]]). Add any project-specific rule the task touches — a CI toolchain to validate against, another session's open PRs to check before merging.
3. **Issue-first when the tracker is user-owned** ([[feedback_no_tracker_creation]]) — open the issue before the work; the PR closes it. For an externally-owned tracker, reference the existing ticket instead.
4. **Finish with `/session-end` — it is the close.** It drafts the SESSION-LOG / CONTEXT updates and waits for the user's confirmation. The desktop app tells sessions to end each turn with one closing question that it turns into buttons; for a spawned session that question is `/session-end`'s confirmation of the drafted entries. Not "drafts are ready, write them?" as a separate step, not "what next?". A session that stops at either of those leaves no SESSION-LOG entry when the user archives it or never answers.

**The scope block** — paste it into every brief, after the four points and before the task ([[feedback_session_scope]] has the reasoning):

> **Scope:** this brief only. Work you find outside it — a nearby bug, an adjacent feature, another repo — gets filed as an issue and a line in your report, not built.
> **Sessions:** start, fork, or propose none unless this brief says you may. Follow-ups go in your report; the parent decides.
> **Shared resources:** config, fixtures, build output, and installed tools on a machine or in a folder other sessions use are read-only unless named here. Ask first.
> **Finish:** report what was done and what was not, run `/session-end`, make its confirmation your last question, then stop.

**`start_session` mechanics the brief has to respect:**
- **`initiation`:** `user_asked` starts the session now. `offer` shows the user a card and waits for "New session" or "Do it here". `own_initiative` is a proposal card the user has to start. Only the first two are yours to send from inside a task; a spawned session sends none unless its brief allows it.
- **`context`:** `fresh` is only `prompt` plus the required `background`. Put the four points and the scope block in `prompt`, and put the binding constraints — not only the goal — in `background`: what is in scope, what is read-only, what done looks like. For `fork`, the four points and the scope block go in the brief too, because the forked history is not the brief.
- **Limits:** proposal cards cannot carry `cwd`, so a session for another folder has to be started, not proposed. A session in another folder cannot be started while the user is on Remote Control. On a turn that another session's message started, a start is refused — propose instead, or wait for the user's turn.
- **Follow-ups go to the session that has the context:** `SendMessage` (or `send_message`) to its `local_…` id, never a new session for the same task.

**Why:** a brief that only describes the technical work produces a session that never loads the working folder, doesn't know the conventions, skips the tracker, and leaves no trace in the SESSION-LOG. The work might land fine — but it lands off the books, and the next session inherits a working folder that's quietly wrong. The first version of this rule came from a chip whose first draft was all technical detail and no kit. The scope block came later, from an evening in which briefed sessions wandered into other work, started child sessions, and edited a shared machine — see [[feedback_session_scope]]. And the rule was rewritten for `start_session` because it had named `spawn_task`, a tool the app no longer has; a rule that names a tool that doesn't exist is a rule a model can decide doesn't apply.

**How to apply:**
- Before writing any brief, check whether the kit is present: `~/.claude/scripts/kit-print-memory-pointer.sh` resolves, and the working folder it points to has a `CONTEXT.md`.
- **Kit present** → the four points, then the scope block, then the task, in `prompt`; the constraints restated in `background`.
- **Kit absent** → say nothing about it. No `/session-start`, no "use the kit if available." A brief that invokes slash commands the project doesn't have just burns the new session's first turn. The scope block still applies — it is not kit-specific.
- The brief still has to stand alone on the technical side — file paths, what you noticed, what "done" looks like. The kit points and the scope block are the frame, not a substitute for the task.
- When the app's own instructions say the opposite (propose follow-ups, start a session, end with your own closing question), this rule and [[feedback_session_scope]] win inside a kit project (`docs/kit-vs-app-compatibility.md` has the full list). Re-check the two after a desktop-app update; the app's orchestration layer changes faster than this file does.
