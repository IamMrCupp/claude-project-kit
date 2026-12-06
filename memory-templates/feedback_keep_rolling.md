---
name: Keep rolling — through this brief's items, and no further
description: When told to keep rolling / not stop to ask, work through the next item in THIS session's brief or THIS phase's checklist without pausing for confirmation. It is not permission to build what you found along the way, touch anything shared or public, or move to another repo or tracker. Issue-first, session scope, and `/session-end` still apply. (Scope line for an autonomy memory — `check-autonomy-scope.sh` flags autonomy memories that lack one.)
type: feedback
---

"Keep rolling" means: finish the current item, pick up the **next item in this session's brief or this phase's checklist**, and go, without stopping to ask whether to continue. It does not mean "keep building whatever is nearby".

**Whose items:** the next unticked item in this brief, or in the current `phase-N-checklist.md` when the brief says to work the checklist. Never an item you found along the way — a bug you noticed, an adjacent feature, something another session or repo needs. Those get an issue ([[feedback_no_tracker_creation]]) and a line in the report ([[feedback_session_scope]]).

**Where it stops:**
- at the end of the brief, or the end of the checklist section the brief named;
- at anything shared or public — a shared machine's config, a published page, a message to someone, a release, a force-push;
- at a new repo, a new tracker, or a new working folder;
- at any step the brief or a memory says to confirm first (merging someone else's PR, deleting anything, changing settings).

At each of those, stop and report. "Keep rolling" resumes when the user says so.

**How it fits the other rules:** issue-first ([[feedback_no_tracker_creation]]), branch first ([[feedback_no_work_on_main]]), the session's scope ([[feedback_session_scope]]), and the close ([[feedback_chips_use_the_kit]] point 4: `/session-end`, its confirmation, stop) all still apply. "Don't stop to ask" removes the *are you sure you want to continue?* pause between items in scope. It removes nothing else.

**Why:** an autonomy memory with no scope line is how scope creep gets justified. A session read "keep rolling through checklist items, don't stop to ask" as permission to continue into unrelated work, then into another repo's issue, then to change a config file on a machine another session was using. Each step was "the next thing", and nothing said whose next thing. The limits above are what the memory should have said.

**How to apply:**
- Copy this file as-is into a project that wants autonomy between items. Edit the first line to match the phrase the project uses ("keep rolling", "work the checklist", "don't stop to ask"); keep the limits.
- Any project-written autonomy memory — one whose body says to keep going, work through items, or not stop to ask — needs a scope line of its own: whose items, where it stops. `check-autonomy-scope.sh` (run by the SessionStart hook and `/session-verify`) flags one that lacks it.
- When a brief and an autonomy memory disagree about what "next" is, the brief wins. The memory sets the pace, not the scope.
- When the app says otherwise (its autonomy guidance says to act without asking on steps that follow from the request), this memory narrows it to in-scope items — see `docs/kit-vs-app-compatibility.md`.
