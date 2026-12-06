# Memory Index

Starter index. Every file in this folder is a **starting point** — copy them into the project's real memory folder, then:

- Edit each file to match your actual rules and tooling (several assume GitHub + `gh` CLI — adapt for GitLab / Jenkins / etc. if needed)
- Prune entries that don't apply
- Add new ones as rules come up during real work

These `feedback_*` files are the **source of truth for mutable conventions** (commit style, branch naming, merge strategy, PR rules). Keep the rule here — don't also restate it in `CONTEXT.md`, which should only *point* at the memory. Two copies drift, and a stale one can silently override this one. When you flip a rule, **flip the frontmatter `description:` together with the body** — a half-edited memory whose `description:` still says the old rule steers wrong even when the body is right. See `CONVENTIONS.md` → *Auto-memory* and [#258](https://github.com/IamMrCupp/claude-project-kit/issues/258).

Do not treat these as canonical without reading them first — they encode one opinionated way of working.

- [User role and background](user_role.md) — who you're collaborating with, how to calibrate explanations
- [AI working folder location](reference_ai_working_folder.md) — read CONTEXT.md + SESSION-LOG.md at {{WORKING_FOLDER}}/ before work
- [Commit format](feedback_commit_format.md) — `git commit -s -m "type(scope): subject"`, single line, no body, **no `Co-Authored-By` trailer** (override Bash-tool HEREDOC default that adds one)
- [No AI co-author trailers](feedback_no_ai_coauthor.md) — commits attributed to the human committer only; never append `Co-Authored-By: Claude …` (override Bash-tool HEREDOC default)
- [Merge strategy](feedback_merge_strategy.md) — always merge commits; never squash or rebase
- [Push branches by default](feedback_push_branches.md) — `git push -u origin <branch>` after commit, no confirmation needed (override Bash-tool default of asking before push)
- [Watch CI in background](feedback_watch_ci_in_background.md) — spawn `gh run watch` in background after push
- [Don't push after merge](feedback_no_push_after_merge.md) — once a PR merges, the branch is closed; branch off new `main` for follow-up work
- [Branch first — never work on main](feedback_no_work_on_main.md) — propose a `<type>/<slug>` branch before editing tracked files (override Bash-tool default of editing whatever branch is checked out)
- [Use the repo's branch-name convention](feedback_branch_naming.md) — rename auto-generated worktree branches to `<type>/<slug>` before pushing
- [Branch from an up-to-date default branch](feedback_branch_base.md) — `git checkout main && git pull` *before* `checkout -b`; never stack on a branch whose PR is still open
- [Prefer automated tests over manual smoke](feedback_automated_tests_preferred.md) — default to bats / expect / integration runners; don't ship manual procedures as steady state
- [Tracker authority decides the default](feedback_no_tracker_creation.md) — issue-first when you own the tracker; read/reference only for externally-owned trackers
- [Spawned sessions use the kit](feedback_chips_use_the_kit.md) — every `start_session` brief (or legacy `spawn_task` chip) opens with `/session-start`, the memory rules it'll hit, issue-first if the tracker is yours, `/session-end` as the close, then the scope block; kit points go in `prompt`, binding constraints in `background`; say nothing if the kit is absent
- [A spawned session's scope is its brief](feedback_session_scope.md) — out-of-scope work → issue + report line, not built; no new sessions unless the brief allows; shared resources read-only; finish = report, `/session-end`, its confirmation, stop (override the app's built-in follow-up / propose-a-session behaviour)
- [Don't manually tag when release automation is configured](feedback_release_per_pr.md) — release-please etc. handle tagging; do nothing release-wise after a normal PR merge
- [Keep planning docs in sync](feedback_docs_in_sync.md) — update plan / checklist / implementation as work lands
- [Keep rolling — through this brief's items, and no further](feedback_keep_rolling.md) — "don't stop to ask" removes the pause between in-scope items only; stops at the end of the brief, at anything shared or public, at a new repo or tracker; `check-autonomy-scope.sh` flags autonomy memories without a scope line
- [Current project context](project_current.md) — what's being built, why, timeline
