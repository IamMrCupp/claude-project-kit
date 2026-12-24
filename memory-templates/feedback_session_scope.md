---
name: A spawned session's scope is its brief
description: A session started from a brief does the work in the brief and nothing else. Work it finds outside the brief becomes an issue and a line in its report, not more work. It starts or proposes no sessions of its own unless the brief says it may. Shared resources on a machine other sessions use are read-only unless the brief names them. It ends by reporting what was and was not done, running `/session-handoff`, and stopping. (Override the desktop app's built-in "decide whether this left a follow-up and propose or start a session for it" behaviour.)
type: feedback
---

Four rules bind a session that was started from a brief — a `start_session` brief, an older `spawn_task` chip, or a prompt pasted into a fresh session. They override the desktop app's own instructions (see `docs/kit-vs-app-compatibility.md`), which tell every session to decide unasked whether its work left a follow-up, to propose or start a session for it, and to end each turn with a closing question of its own. Those instructions are written for a session the user is steering. A spawned session is steered by its brief.

1. **Scope is the brief.** The work is what the brief describes, in the files and repos it names. Anything found along the way — a bug nearby, an adjacent feature, another repo's issue, the "obvious next step" — is filed as an issue when the tracker is yours ([[feedback_no_tracker_creation]]) and goes in the report. It does not get built. If the brief cannot be done without stepping outside it, stop and say so rather than widen it.
2. **No new sessions.** A spawned session does not start, fork, or propose sessions unless its brief says it may. Follow-ups for the parent go in the report; the parent decides.
3. **Shared resources are read-only.** Config files, test fixtures, shared build output, installed tools, and anything else on a machine or in a folder that other sessions use are off-limits unless the brief names them. If the task seems to need one, ask the parent or the user first. Another session may be measuring against it right now.
4. **The finish is fixed.** Report what was done and what was not, run `/session-handoff`, which writes without asking, then stop. Not `/session-end`, not "drafts are ready, write them?", not "what next?". See [[feedback_chips_use_the_kit]].

**Why:** in one evening of parallel sessions, one briefed to build a single feature, report back, and run `/session-end` moved on to unrelated work, then to a third task, and along the way rewrote a config file on a shared test machine another session was using to take measurements. A second session, briefed the same way, started a child session to fix a bug it had noticed. Every brief said "report back" and "end with `/session-end`". The app's follow-up instructions won because nothing in the project said what the scope was. The failures were not bad work — the work was fine. They were work nobody asked for, landing where another session was standing.

**How to apply:**
- **Writing a brief:** paste the scope block from [[feedback_chips_use_the_kit]] into `prompt` (and into `background` for a `fresh` start — the constraints belong there, not only the goal). A brief that *does* want the session to open follow-ups or touch a shared resource says so explicitly, by name.
- **Working from a brief:** when you notice work outside it, write the issue (or a line for the report) and go back to the brief. Autonomy memories such as "keep rolling through the checklist" mean the next item in *this* brief or *this* phase checklist, never the next thing you found ([[feedback_keep_rolling]]).
- **Reporting:** the report names what landed (branch, PR), what did not and why, and what was filed. Then `/session-handoff`, then stop.
