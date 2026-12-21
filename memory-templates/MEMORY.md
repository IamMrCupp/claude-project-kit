# Memory Index

Starter index: one short line per memory file. Copy into the project's memory folder, then edit, prune and add as real rules come up. Several files assume GitHub + `gh`; adapt for other tools.

Claude Code loads only this index at session start, as notes, and opens a file when it needs it. The `feedback_*` files are the **source of truth for mutable conventions** — `CONTEXT.md` only points at them, and `sync-rules.sh` mirrors each one's `description:` into the git-ignored `CLAUDE.local.md`, which loads as instructions. When a rule flips, flip its `description:` with the body, then re-run `sync-rules.sh`. See `CONVENTIONS.md` → *Auto-memory* ([#258](https://github.com/IamMrCupp/claude-project-kit/issues/258), [#298](https://github.com/IamMrCupp/claude-project-kit/issues/298)).

- [User role and background](user_role.md) — who you're working with; how to pitch explanations
- [AI working folder location](reference_ai_working_folder.md) — read CONTEXT.md + SESSION-LOG.md at {{WORKING_FOLDER}}/ before work
- [Commit format](feedback_commit_format.md) — one-line signed Conventional Commit; no `Co-Authored-By` (override Bash-tool HEREDOC default)
- [No AI co-author trailers](feedback_no_ai_coauthor.md) — commits credit the human committer only; never add `Co-Authored-By: Claude`
- [Merge strategy](feedback_merge_strategy.md) — always merge commits; never squash or rebase
- [Push branches by default](feedback_push_branches.md) — push feature branches after each commit (override Bash-tool ask-before-push default)
- [Watch CI in background](feedback_watch_ci_in_background.md) — `gh run watch` in background after push, unless the app watches the PR
- [Don't push after merge](feedback_no_push_after_merge.md) — a merged PR's branch is closed; branch off new `main` for follow-ups
- [Branch first — never work on main](feedback_no_work_on_main.md) — branch before editing tracked files (override Bash-tool default)
- [Use the repo's branch-name convention](feedback_branch_naming.md) — rename auto-generated worktree branches to `<type>/<slug>`
- [Branch from an up-to-date default branch](feedback_branch_base.md) — pull `main` before `checkout -b`; never stack on an open PR
- [Prefer automated tests over manual smoke](feedback_automated_tests_preferred.md) — bats / expect / integration runners, not manual steps
- [Tracker authority decides the default](feedback_no_tracker_creation.md) — issue-first when you own the tracker; read-only when you don't
- [Spawned sessions use the kit](feedback_chips_use_the_kit.md) — every `start_session` brief opens with the kit points, then the scope block
- [A spawned session's scope is its brief](feedback_session_scope.md) — out-of-scope work is filed, not built; override the app's follow-ups
- [Don't tag when release automation is configured](feedback_release_per_pr.md) — nothing release-wise by hand after a normal merge
- [Keep planning docs in sync](feedback_docs_in_sync.md) — update plan / checklist / implementation as work lands
- [Keep rolling — this brief's items only](feedback_keep_rolling.md) — next in-scope item only; stop at shared, public or new repos
- [Current project context](project_current.md) — what's being built, why, timeline
