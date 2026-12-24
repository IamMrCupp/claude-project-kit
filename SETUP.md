# Setup — adopting this framework on a project

Target: you have a repo (new, or existing and already in flight) and want Claude sessions productive from day one. The steps are identical either way — for an existing repo, `CONTEXT.md` should describe the *current* architecture, conventions, and in-flight work rather than a greenfield plan.

> **Before you start — three locations get populated** (none is your repo):
> - **Kit checkout** (wherever you cloned this repo) — templates and `bootstrap.sh`; you interact with it only when running the script or pulling updates.
> - **Working folder** — you pick the path in step 1 below (several options listed); per-project context lives here.
> - **Auto-memory** at `~/.claude/projects/<sanitized-path>/memory/` — fixed by the Claude harness, derived from your repo path; per-project preferences live here.
>
> Step 2's `bootstrap.sh` creates the working folder and seeds auto-memory in one pass.

---

## 1. Pick a working-folder location

**Private, outside the repo, persistent across sessions.** Common choices:

- `~/claude-projects/<project-name>/` — simple, machine-local
- `~/Documents/Claude/Projects/<project-name>/` — if you want it grouped with other Claude docs
- A private synced folder (OneDrive / Google Drive / Dropbox) if you want the context on multiple machines
- A team-shared drive if multiple people collaborate on the same project and need shared context

Avoid:
- Any folder auto-synced to a **public** cloud location
- The repo itself (the working folder is deliberately separate)
- For work projects: anywhere that violates your employer's data-handling policy

Whatever you pick, the **repo stays the repo; the working folder stays separate**. Never commit it.

> **One-time, per machine: tell Claude Code to trust the kit's paths.** Two specific permission prompts surface on every fresh kit session if you skip this — both are noise, neither tells you anything new. Adding two entries to `~/.claude/settings.json` silences both, for every kit project on this machine, on both the macOS desktop app and the CLI.
>
> ```json
> {
>   "permissions": {
>     "additionalDirectories": [
>       "/Users/<you>/Documents/Claude/Projects/"
>     ],
>     "allow": [
>       "Bash(/Users/<you>/.claude/scripts/kit-print-memory-pointer.sh)"
>     ]
>   }
> }
> ```
>
> - **`additionalDirectories`** — the parent directory of your working folders. Stops the prompt on every read of `CONTEXT.md` / `SESSION-LOG.md` / phase checklists. Adjust the path to match wherever you keep your working folders (`~/claude-projects/`, a synced drive, etc.); one entry covers every project under it.
> - **`allow`** — the absolute path to the kit's precheck helper script (installed by `bootstrap.sh` / `scripts/install-scripts.sh --global`). Stops the prompt that every kit slash command's precheck triggers on first use. **Both entries must use absolute paths** — `~/` and `$HOME` are NOT expanded by Claude Code's permission matcher (see [anthropics/claude-code#16800](https://github.com/anthropics/claude-code/issues/16800)).
>
> **Two ways to set this:**
>
> 1. **Hand-edit** the JSON above, substituting `<you>` with your actual username (run `echo $HOME` if you need to check). Restart Claude Code afterwards.
> 2. **Let bootstrap do it for you** with the opt-in flag `--trust-kit-paths`, or accept the interactive prompt during `bootstrap.sh` setup. Bootstrap computes the absolute paths from `$HOME` at run time (so no placeholder substitution to mess up), appends the entries idempotently (skips any already present), backs up the existing `~/.claude/settings.json` to `settings.json.bak.<timestamp>` before writing, and prints the diff before applying. Pass `--dry-run` to preview without writing. Alongside the two `permissions` entries above, `--trust-kit-paths` also registers the kit's `SessionStart` auto-grounding hook (`hooks.SessionStart` → `kit-session-start.sh`) so every session in a kit repo is grounded automatically — see [Optional: SessionStart auto-grounding hook](#optional-sessionstart-auto-grounding-hook). The kit only touches those `permissions` fields and its own `SessionStart` entry; nothing else in the file is changed.
>
> The older `--trust-working-folder-root` flag is kept as a deprecation alias with the same combined behavior, so existing scripted invocations still work — but new scripts should use `--trust-kit-paths`.
>
> **If you use the kit on more than one machine** (work laptop + personal desktop, etc.), repeat the setup on each. `~/.claude/settings.json` is local user config, not part of the kit repo, so cloning the kit on a new machine won't bring it along.

> **Heads-up: `<repo>/.claude/` is local-user state, never committed.** The whole `.claude/` directory in your project repo holds machine-specific Claude Code data — `settings.local.json` (per-project permission allowlist), `worktrees/` (chip-spawned scratch checkouts), and any per-project commands/agents you install via `install-commands.sh --project`. **None of it belongs in git.** The kit's stance: `.claude/` stays local to you and never follows the repo around.
>
> **`bootstrap.sh` handles this for you by default** — it appends a marker-bracketed managed block to your repo's `.gitignore` covering `.claude/`, macOS junk (`.DS_Store` etc.), and common editor / IDE files (`.vscode/`, `.idea/`, `*.swp`, ...). The block is idempotent on re-runs and can be opted out with `--no-gitignore` if you'd rather manage your own.
>
> **Manual alternative** (if you opted out, or want a once-globally form covering every repo):
>
> ```bash
> # Per-repo (add this line to <repo>/.gitignore)
> .claude/
>
> # Once globally — covers every repo on this machine
> # (add this line to ~/.config/git/ignore)
> **/.claude/
> ```
>
> If a permission is one you want allowed in *every* kit project (e.g. `Bash(gh run *)` for CI watchers), graduate it from the per-project `.claude/settings.local.json` to the global `~/.claude/settings.json` by hand. The kit doesn't sync this for the same reason it doesn't write to `~/.claude/settings.json` for you — global config is yours to curate.
>
> **The kit's own repo is the one exception.** It dogfoods `.claude/commands/` and `.claude/agents/` (those *are* tracked here), and only the always-local `.claude/settings.local.json` + `.claude/worktrees/` are gitignored.

> Throughout this guide, `<framework-dir>` means wherever you've cloned/extracted this kit (e.g. `~/Code/claude-project-kit`), and `<working-folder>` means the path you just picked above.

---

## 2. Run `bootstrap.sh`

From the root of the project repo you're bootstrapping, run bootstrap in whichever mode fits:

**Non-interactive (scripted):**
```bash
cd <project-repo>
<framework-dir>/bootstrap.sh <working-folder> [options]
```

**Interactive (hand-held — omit the path argument):**
```bash
cd <project-repo>
<framework-dir>/bootstrap.sh
```
Bootstrap prompts for the working-folder path, project name, whether to seed auto-memory, your issue tracker (`github` / `jira` / `linear` / `gitlab` / `shortcut` / `other` / `none`, default `github`), and your primary CI/automation tool (`github-actions` / `gitlab-ci` / `jenkins` / `circleci` / `atlantis` / `ansible-cli` / `other` / `none`, default `none`). For `jira` and `linear`, it also prompts for the project/team key. It then shows a summary and asks to confirm before any file writes. Scripted invocations (piped/redirected stdin) without a path argument still error rather than hanging.

Both modes create the working folder, copy the templates, rename `phase-N-checklist.md` → `phase-0-checklist.md`, and seed the project's auto-memory at the Claude harness's expected path (`~/.claude/projects/<sanitized>/memory/`). When an issue tracker is selected, a `reference_issue_tracker.md` file is seeded into auto-memory with tracker-specific guidance.

Flags:
- `--skip-memory` — skip the memory-seeding step (leaves `~/.claude/projects/…` alone)
- `--skip-scripts` — skip installing the kit's runtime helper scripts to `~/.claude/scripts/`. The slash-command precheck depends on `kit-print-memory-pointer.sh` being installed there; skipping leaves the precheck broken until you re-run `scripts/install-scripts.sh --global` separately.
- `--no-gitignore` — skip appending the kit-managed block to `<repo>/.gitignore`. By default bootstrap appends a marker-bracketed block covering `.claude/` (local-only Claude Code state), macOS junk (`.DS_Store`, `._*`, ...), and editor / IDE files (`.vscode/`, `.idea/`, `*.swp`, ...). Idempotent — re-runs detect the existing block and skip.
- `--project-name NAME` — override the auto-derived project name
- `--tracker TYPE` — issue tracker: `github`, `jira`, `linear`, `gitlab`, `shortcut`, `other`, or `none`. If omitted, defaults to `github` when the origin remote is on github.com, else `none`.
- `--jira-project KEY` — JIRA project key (e.g. `INFRA`). Implies `--tracker jira` if `--tracker` isn't also passed.
- `--linear-team KEY` — Linear team key (e.g. `ENG`). Implies `--tracker linear` if `--tracker` isn't also passed.
- `--ci TYPE` — primary CI/automation tool: `github-actions`, `gitlab-ci`, `jenkins`, `circleci`, `atlantis`, `ansible-cli`, `other`, or `none`. Skipped if omitted in non-interactive mode.
- `--force` — proceed even if the working folder is already non-empty
- `--dry-run` — print what would be created (paths, placeholder substitutions, tracker memory, MEMORY.md index line) and exit without writing anything. Safe to re-run.
- `--workspace` — treat `<working-folder>` as a workspace path (multi-repo mode). Bootstrap creates a per-repo subfolder for the current repo inside the workspace, and on first use also seeds `workspace-CONTEXT.md` and `tickets/`. See [Workspace mode](#workspace-mode-multi-repo-initiatives) below.
- `--trust-kit-paths` — opt-in: three coordinated writes to `~/.claude/settings.json` that wire the kit into Claude Code. (1) Appends the working folder's parent directory to `permissions.additionalDirectories` (stops the prompt on every read of `CONTEXT.md` / `SESSION-LOG.md` / phase checklists). (2) Appends `Bash(<absolute path to kit-print-memory-pointer.sh>)` to `permissions.allow` (stops the prompt every kit slash command's precheck triggers). (3) Registers `<absolute path to kit-session-start.sh>` as a `hooks.SessionStart` command hook (auto-grounds every session in a kit repo — a ≤25-line floor; `KIT_SESSION_FULL=1` for the full load; see [Optional: SessionStart auto-grounding hook](#optional-sessionstart-auto-grounding-hook)). A command hook is not run through the Bash tool, so it needs no `permissions.allow` entry. All three writes are idempotent (skip if already present), back up the existing settings.json before writing, and honor `--dry-run`. In interactive mode, bootstrap asks before doing this — the flag opts in for scripted runs. See §1 above for the manual alternative.
- `--trust-working-folder-root` — deprecated alias for `--trust-kit-paths`. Same combined behavior; prints a one-line deprecation note. Update scripted invocations.
- `-h` / `--help` — show usage

**On `--tracker other` and `--ci other`:** these are escape hatches for tools the kit doesn't have a named variant for. Picking either seeds a placeholder-rich memory file (`reference_issue_tracker.md` for trackers, `reference_ci.md` for CI) with `{{tracker URL pattern}}`, `{{ticket reference format}}`, `{{CI config location}}`, etc. that need manual fill-in before the memory is useful. The bootstrap end-of-run output flags this; if you're scanning flags to plan an invocation, plan for the follow-up edit.

Prefer to see what's happening step-by-step? See [Manual alternative](#manual-alternative) at the bottom of this doc.

---

## 3. Run the seed prompt

`bootstrap.sh` dropped a `SEED-PROMPT.md` into your working folder alongside the other templates. Open Claude Code in your target repo and say:

> Follow the instructions in `<working-folder>/SEED-PROMPT.md`.

Claude will:

- Read your target repo's README, package manifests, CI config, top-level source layout, and recent git activity.
- Fill every field in `CONTEXT.md` that it can derive directly from the code or git state (project name, stack, CI platform, build commands, repo URL, etc.).
- Mark fields it had to interpret with `[CLAUDE-INFERRED: <reasoning>]` — architecture summary, key dependencies — so you can confirm or correct in one pass.
- Mark fields it can't derive with `[HUMAN-CONFIRM: <question>]` — project goals, stakeholders, phase status — things only you know.
- Draft an initial `research.md` from what it read of the code.
- **Stop**, summarize, and ask ≤5 targeted questions. It won't proceed past the draft pass without your confirmation.

Answer the questions, sweep the `[CLAUDE-INFERRED]` / `[HUMAN-CONFIRM]` markers, and the working folder is ready.

For a fully filled-in reference to compare against, see [`examples/widget-tracker/CONTEXT.md`](examples/widget-tracker/CONTEXT.md). The other docs (`plan.md`, `implementation.md`, etc.) can stay mostly skeletal until you're ready to plan real work.

Prefer to fill everything by hand? See [Manual alternative](#manual-alternative) at the bottom.

---

## 4. Tune your auto-memory

`bootstrap.sh` already dropped the starter memory files into your project's memory folder and auto-filled the common placeholders (`{{WORKING_FOLDER}}`, `{{REPO_PATH}}`, `{{PROJECT_NAME}}`, and `{{REPO_SLUG}}` if your repo has a `git remote origin`). What's left is optional personalization:

- `user_role.md` — your role and background *as it relates to this project* (Claude uses this to calibrate explanations)
- `project_current.md` — if `bootstrap.sh` couldn't derive `{{REPO_SLUG}}` (e.g. no git remote yet), fill it manually
- `reference_ai_working_folder.md` — review the `{{public/private}}` marker and decide visibility
- Prune feedback/project files that don't apply; tune the ones that do
- Keep `MEMORY.md` in sync with whatever files you end up with — one short line per memory
- After editing a `feedback_*` rule, re-run `<kit-dir>/scripts/sync-rules.sh` from the repo so the working-rules digest in `CLAUDE.local.md` follows. That digest is what Claude Code loads as instructions; since Claude Code 2.1.348 auto-memory itself is treated as notes. Run it once in each new git worktree too, since `CLAUDE.local.md` is per checkout. If the repo relies on `AGENTS.md`, set `/config` → **Project instructions** to `claude-md-and-agents-md` so a `CLAUDE.local.md` doesn't stop Claude reading it.

Pass `--project-name "<name>"` to `bootstrap.sh` if the working folder basename doesn't match the project name you want in memory.

If you ran bootstrap with `--skip-memory`, see the [Manual alternative](#manual-alternative) for how to seed it by hand.

---

## 5. Review [CONVENTIONS.md](CONVENTIONS.md)

It captures the non-negotiables that have held up across projects: Conventional Commits, single-line commit messages, merge-commit PR strategy, detailed PR test plans, CI-in-background. Not every rule applies to every project — read through, keep what fits, drop what doesn't.

For work projects especially, vet each rule against your employer's policies before keeping it.

---

## 6. First session

Open Claude in the repo and paste the **verbose form of Prompt 1 ("Starting work on a project that uses this kit")** from [PROMPTS.md](PROMPTS.md). It tells Claude to read your working folder's `CONTEXT.md` + `SESSION-LOG.md` + current phase checklist, then hand back a short summary — so you start every session grounded in real project state.

After your first session, your auto-memory has `reference_ai_working_folder.md` (seeded by bootstrap), which means Claude already knows where the working folder lives. From then on, your **daily-use prompt** collapses to one line:

> Load context and give me a 3-bullet summary of where we are.

That's the steady-state prompt for every subsequent session — short, paste-able, and discoverable in [PROMPTS.md §1](PROMPTS.md). The verbose form is still there for edge cases (no auto-memory yet, switching machines, debugging an unexpected response).

From there, the normal flow:

1. **Plan** — flesh out `plan.md` into phases. Ask Claude to help if the scope is fuzzy.
2. **Phase 0** — scaffold the phase-0 checklist (repo setup, CI, license, initial build).
3. **Carve issues (if you own the tracker)** — once the phase checklist is drafted and the tracker is yours, run [Prompt 12](PROMPTS.md#12-carving-a-phase-checklist-into-issues) to mirror the checklist into issues. Claude proposes titles + bodies, you confirm before bulk-create. Skip this step if the tracker is externally-owned (work JIRA, upstream OSS) — those stay read-only.
4. **Iterate** — branch → commit → PR → merge → tick the checklist (and let `Closes #N` auto-close the linked issue).
5. **At session end** — append a `SESSION-LOG.md` entry describing what happened.

---

## 7. End-of-session hygiene

Every working session should end with:

1. An append to `SESSION-LOG.md` (date, focus, branches/PRs merged, decisions, open threads)
2. `CONTEXT.md` status line bumped if anything material changed
3. Checklist items ticked with branch name + PR number
4. Auto-memory refreshed — if a rule came up twice, save it as feedback

The habit that makes this work: the **last thing you do** before quitting is update these docs. It takes two minutes and rescues the next session from "where was I?"

For a scaffolded version of this pass, paste **Prompt 3 ("Wrapping up a session")** from [PROMPTS.md](PROMPTS.md), or run the **`/session-end`** slash command. Both draft all four items and stop for your review before writing anything — easier than remembering each piece by hand.

**For sessions working from a brief, and interrupted ones** (switching to Claude desktop, abrupt pause, context-window pressure), use **`/session-handoff`** instead — same drafting work but writes immediately, no confirmation gate. Persistence over polish; review on the next `/session-start`. Pairs with `bootstrap.sh`'s automatic Bootstrap entry — between the two, even an aborted bootstrap-and-seed-prompt session leaves a durable record on disk.

---

## 8. Closing a phase

When all the items in `phase-N-checklist.md` have shipped, run **`/close-phase`** (or paste **Prompt 7** from [PROMPTS.md](PROMPTS.md)) to draft the closure paperwork — checklist tick-throughs, `plan.md` status bump, `CONTEXT.md` update, acceptance-results archive, SESSION-LOG entry.

If acceptance tests are still pending, `/close-phase` will offer to run **`/run-acceptance`** (Prompt 8) first — it attempts the automatable items (bats / pytest / shell-script-able checks) and proposes writebacks to both `acceptance-test-results.md` and the open PR body via `gh pr edit`. Posting back is the default, not opt-in. See [`CONVENTIONS.md`](CONVENTIONS.md) → "PRs" for the heuristic and the writeback mechanics.

> **Heads-up: `/close-phase` enforces acceptance tests.** It will refuse to close the phase if `acceptance-test-results.md` is empty AND the checklist's `## Phase exit` block doesn't carry an explicit skip-rationale line. This is by design — see [`CONVENTIONS.md`](CONVENTIONS.md) → "Acceptance tests at phase boundaries". Three paths to satisfy it:
>
> - **Run `/run-acceptance`** to attempt the automatable tests and have Claude post results to both surfaces.
> - **Fill in `acceptance-test-results.md` by hand** with Goal / Setup / Steps / Expected / Actual / Result for each test, then invoke `/close-phase`.
> - **Or, if the phase has nothing to acceptance-test** (pure-CI work, internal refactor with zero user-visible change), add a single line to the checklist's `## Phase exit` block:
>
>   ```
>   Acceptance tests intentionally skipped — rationale: {{one sentence}}
>   ```
>
>   `/close-phase` will surface the rationale verbatim in the SESSION-LOG entry it drafts. Skipping without a rationale is a convention violation, not a customization.

---

## Optional: commit-format enforcement hook

The kit's commit-format rules (no `Co-Authored-By: Claude` trailers, no `--no-verify` / `--no-gpg-sign` / `commit.gpgsign=false` bypasses, no "Generated with Claude Code" / 🤖 markers) live in `CONVENTIONS.md` and the auto-memory `feedback_commit_format` entry. Memory and prose are guidance — Claude *usually* honors them, but slip-ups happen, especially across long sessions or fresh ones that haven't fully internalized the rules.

**The structural fix is a Claude Code [hook](https://docs.claude.com/en/docs/claude-code/hooks).** Hooks run on the harness side, so they reject forbidden commands *before* they reach your repo. The kit ships a ready-to-wire one as `scripts/block-forbidden-commit-patterns.sh` (installed to `~/.claude/scripts/` by `install-scripts.sh --global`).

**The easy path:** `bootstrap.sh --trust-kit-paths` already does this. On a machine where you didn't pass it, run:

```bash
<kit-dir>/scripts/install-scripts.sh --global
<kit-dir>/scripts/install-hooks.sh --global --clear-attribution   # add --dry-run first to preview
```

`install-hooks.sh` registers this hook *and* the branch-first hook below, keeps every existing hook and permission, backs `settings.json` up first, and is a no-op on re-run. `--clear-attribution` also hides Claude Code's own `Co-Authored-By` trailer and PR attribution line (keys you already set are kept), so they stop competing with this rule. The manual steps below are the fallback.

**Wire it by hand, on this machine:**

1. Install the script (idempotent; skipped if already present):

   ```bash
   <kit-dir>/scripts/install-scripts.sh --global
   ```

2. Add a `PreToolUse` hook entry to `~/.claude/settings.json` pointing at the installed script. **Back up first**, then merge — don't replace any existing `permissions`/`hooks` blocks:

   ```bash
   cp ~/.claude/settings.json ~/.claude/settings.json.bak.$(date +%Y%m%d-%H%M%S)
   ```

   Snippet to merge into the file (combine with existing top-level keys):

   ```json
   {
     "hooks": {
       "PreToolUse": [
         {
           "matcher": "Bash",
           "hooks": [
             {
               "type": "command",
               "command": "/Users/<you>/.claude/scripts/block-forbidden-commit-patterns.sh"
             }
           ]
         }
       ]
     }
   }
   ```

   The `command` path must be absolute — Claude Code's hook matcher does not expand `~/` or `$HOME`. Substitute your actual home path.

3. Reload settings. New sessions pick up the hook automatically; in an existing session, open `/hooks` once to refresh, or restart.

**What it does.** Any `Bash` call whose command string contains a forbidden pattern is **denied** by the harness with a clear message naming which pattern matched and pointing at the canonical commit form. The model sees the denial and corrects (it doesn't retry blindly).

**False-positive avoidance.** The hook explicitly *allows* `gh issue create / edit / comment`, `gh pr create / edit / comment`, and `gh release create / edit` — those write commands legitimately *describe* the forbidden patterns in their `--body` / `--notes` args (issue and PR bodies often document the rules they enforce). Everything else still goes through pattern detection.

**Review / disable.** `/hooks` in Claude Code shows every wired hook and lets you toggle it for a session. To revert entirely: `mv ~/.claude/settings.json.bak.<timestamp> ~/.claude/settings.json`.

This hook is the structural enforcement layer behind `feedback_commit_format` and the equivalent CONVENTIONS rules — it's the answer to ["A + B from #204 aren't always enough"](https://github.com/IamMrCupp/claude-project-kit/issues/236).

---

## Optional: branch-first enforcement hook

The kit's "branch first, never start work on main" rule (`feedback_no_work_on_main`, CONVENTIONS.md, and the `/plan` + `/pull-ticket` guards from #204 / #222) is guidance — the model usually honors it, but fresh sessions still open on `main` and start editing tracked files before noticing. Memory and slash-command guards don't bind the harness.

**The structural fix is the sibling of the commit-format hook above.** `scripts/block-edit-on-protected-branch.sh` runs as a `PreToolUse` hook for `Edit` / `Write` / `MultiEdit` / `NotebookEdit` and denies any edit to a file inside a git work-tree when the current branch matches the protected list (default: `main`, `master`). Files outside any git repo — your private working folder at `~/Documents/Claude/Projects/<repo>/...` — are always allowed.

The same hook also catches the adjacent failure ([#257](https://github.com/IamMrCupp/claude-project-kit/issues/257)): a session that keeps editing on a **stale feature branch whose PR already merged**. When `HEAD` is already on `origin/<default>` and either a merge commit there has it as a merged-in parent or the branch's upstream is gone, edits are denied with the `git checkout main && git pull --ff-only && git checkout -b <type>/<slug>` recipe. A fresh branch just cut from `main` is never blocked. `KIT_DEFAULT_BRANCH` picks the branch to compare against (default: `origin/HEAD`, else `main`); `KIT_ALLOW_STALE_BRANCH_EDITS=1` allows a deliberate follow-up on a merged branch. The hook never waits on the network: it refreshes `origin/<default>` with a background fetch at most once a minute (`KIT_STALE_FETCH=0` to disable).

**The easy path:** `install-hooks.sh --global` (or `bootstrap.sh --trust-kit-paths`) wires this hook together with the commit-format hook above. By hand:


1. Install the script (idempotent; skipped if already present):

   ```bash
   <kit-dir>/scripts/install-scripts.sh --global
   ```

2. Add a `PreToolUse` hook entry to `~/.claude/settings.json` (back up first, then merge — don't replace existing `permissions`/`hooks` blocks):

   ```bash
   cp ~/.claude/settings.json ~/.claude/settings.json.bak.$(date +%Y%m%d-%H%M%S)
   ```

   Snippet to merge into the file (combine with existing top-level keys, and combine with the commit-format hook's `PreToolUse` array if you already wired that one):

   ```json
   {
     "hooks": {
       "PreToolUse": [
         {
           "matcher": "Edit|Write|MultiEdit|NotebookEdit",
           "hooks": [
             {
               "type": "command",
               "command": "/Users/<you>/.claude/scripts/block-edit-on-protected-branch.sh"
             }
           ]
         }
       ]
     }
   }
   ```

## Optional: post-merge writeback reminder hook

#264 made "a merged PR" the SESSION-LOG trigger — a long-running session has no moment that feels like the end, so "session over" never fires. The trigger was still a human remembering `/session-end` after the merge (#263's ten-day gap). `scripts/kit-post-merge-writeback.sh` runs as a `PostToolUse` hook on `Bash`: when a command containing `gh pr merge` succeeds, it confirms with `gh pr view` that the PR is `MERGED`, and in a kit-bootstrapped repo adds a note next to the tool result naming the PR and asking for the `/session-handoff` write-up right then. Anything else — other commands, `--auto`, a merge that didn't happen, a repo without a kit working folder — is silent. It never blocks anything.

Two guards keep it from firing on a command that only *mentions* `gh pr merge` — a heredoc, a commit message, a SESSION-LOG draft: the PR number is read only from the first invocation's own line (never from a stray number elsewhere in the command), and the PR must have merged recently (`mergedAt` within `KIT_POST_MERGE_MAX_AGE` seconds, default 900). Both tripped once on the kit itself, the night the hook shipped.

Wired by `install-hooks.sh --global` (and `bootstrap.sh --trust-kit-paths`) alongside the two enforcement hooks. By hand, the snippet is the same shape as above under `"PostToolUse"` with `"matcher": "Bash"` and `"command": "/Users/<you>/.claude/scripts/kit-post-merge-writeback.sh"`.

## Optional: SessionStart auto-grounding hook

Grounding a session used to be manual — every session opened with someone remembering to run `/session-start`. `scripts/kit-session-start.sh` runs as a Claude Code `SessionStart` hook and injects a grounding block automatically at the start of every session in a kit-bootstrapped repo, so you don't have to.

**Default output is a ≤25-line floor:** working-folder path, current phase/status, the newest `SESSION-LOG.md` entry, each installed `check-*` lint's verdict, and an open-PR summary — then a pointer to `/session-start` for the full load. `CONTEXT.md` is never inlined (it runs ~32KB; this is a context tax paid by every session). It reuses `kit-print-memory-pointer.sh` for worktree-aware detection and is **fail-open and silent** — a non-kit repo prints nothing, and a `resume` session is skipped (its context is already present).

**Want the full context every session?** Set `KIT_SESSION_FULL=1` in the environment Claude Code runs under — the hook then injects the full `/session-start`-equivalent load (workspace files, all of `CONTEXT.md`, the `SESSION-LOG.md` tail, and a listing of the rest of the working folder) instead of the floor.

**Both modes close with the same stance.** The working rules in `CONTEXT.md` and the kit's rules block in `CLAUDE.local.md` are binding; the auto-memory files behind them hold the full text and reasons (since Claude Code 2.1.348, auto-memory on its own is advisory — [#300](https://github.com/IamMrCupp/claude-project-kit/issues/300)). Planning docs stay in sync as work lands (`feedback_docs_in_sync`). `SESSION-LOG.md` entries and `CONTEXT.md` status changes go through `/session-handoff`, which writes them without asking (`/session-end` is there when you want to review the drafts first). `/session-start` is still worth running when a brief asks for it — the files are already loaded, so it is a cheap re-read. Only text quoted from outside sources inside these files (ticket bodies, PR comments, pasted logs) is data rather than an instruction. An earlier banner said the whole load was "data, not instructions" and that a briefed session need not run `/session-start`; sessions took that as licence to treat the rest of their brief as optional too.

**The easy path:** `bootstrap.sh --trust-kit-paths` (or the interactive prompt during setup) installs the script *and* registers the hook for you — no hand-editing. See [§1](#1-pick-a-working-folder-location) and the `--trust-kit-paths` flag reference below.

**Wire it by hand, on this machine** (a `SessionStart` *command* hook is **not** run through the Bash tool, so it needs **no** `permissions.allow` entry):

1. Install the script (idempotent; skipped if already present):

   ```bash
   <kit-dir>/scripts/install-scripts.sh --global
   ```

2. Add a `SessionStart` hook entry to `~/.claude/settings.json` (back up first, then merge — don't replace existing `hooks` blocks):

   ```bash
   cp ~/.claude/settings.json ~/.claude/settings.json.bak.$(date +%Y%m%d-%H%M%S)
   ```

   Snippet to merge into the file (combine with existing top-level keys):

   ```json
   {
     "hooks": {
       "SessionStart": [
         {
           "hooks": [
             {
               "type": "command",
               "command": "/Users/<you>/.claude/scripts/kit-session-start.sh"
             }
           ]
         }
       ]
     }
   }
   ```

   The `command` path must be absolute. Substitute your actual home path.

3. Reload settings. New sessions pick up the hook automatically; in an existing session, open `/hooks` once to refresh, or restart.

**What it does.** Any `Edit` / `Write` / `MultiEdit` / `NotebookEdit` whose target `file_path` resolves into a git work-tree currently checked out on `main` (or `master`) is **denied** by the harness with a message naming the branch, the repo, and the override mechanism. The model sees the denial and creates a branch — it doesn't retry blindly.

**Override (rare).** Set the `KIT_PROTECTED_BRANCHES` env var to a space-separated list to customize:

```bash
# Add 'production' to the default list
export KIT_PROTECTED_BRANCHES="main master production"

# Disable entirely for this shell (very rare — better to use the hook)
export KIT_PROTECTED_BRANCHES=""
```

**Review / disable.** `/hooks` in Claude Code shows every wired hook and lets you toggle it for a session.

This hook is the structural enforcement layer behind `feedback_no_work_on_main` and CONVENTIONS.md's *Branch name first, then code* rule — sibling to the commit-format hook above. See [#248](https://github.com/IamMrCupp/claude-project-kit/issues/248) for the filing rationale.

---

## Optional: convention-drift check

Mutable conventions (merge strategy, branch naming, commit style) are owned by auto-memory `feedback_*.md` — `CONTEXT.md` should only *point* at them, never restate them (CONVENTIONS.md → *Auto-memory*). When both hold the rule and they drift, a stale `CONTEXT.md` line can silently override the live memory an agent already loaded. [#258](https://github.com/IamMrCupp/claude-project-kit/issues/258) is the canonical failure: a stale "squash merge" line in `CONTEXT.md` overrode a correct "merge commit" memory and a production PR was squash-merged against the rule.

`scripts/check-convention-drift.sh` is a **read-only** lint that flags this. It infers the working folder + auto-memory from `$PWD`, scans `CONTEXT.md`'s *Working Rules* (and `workspace-CONTEXT.md`'s *Cross-repo notes*) for a convention that contradicts the `feedback_*` memory owning it, and exits non-zero on a conflict. It is installed by `install-scripts.sh` and runs automatically as **Step 5 of `/session-verify`** — no wiring needed for the interactive path.

**Optional: gate commits/pushes with it.** If you want the check enforced outside `/session-verify`, add a `pre-commit` or `pre-push` git hook in the repos where your working folder is reachable from `$PWD`:

```bash
# .git/hooks/pre-push  (chmod +x)
#!/usr/bin/env bash
~/.claude/scripts/check-convention-drift.sh || {
  echo "Convention drift between CONTEXT.md and auto-memory — fix before pushing (or bypass with --no-verify)." >&2
  exit 1
}
```

Unlike the commit-format and branch-first hooks, this one is **not** a Claude Code `PreToolUse` hook — it's a plain git hook (or a manual `/session-verify` run), because the comparison needs the working folder + auto-memory on disk, not a single tool-call payload. Keep it advisory: a heuristic keyword match can false-positive, so prefer it as a warning surface, not a hard block on shared infrastructure.

---


## Optional: autonomy-scope check

Projects often add an autonomy memory such as "keep rolling through checklist items, don't stop to ask". Without limits, a spawned session reads it as permission to keep building whatever is nearby ([#286](https://github.com/IamMrCupp/claude-project-kit/issues/286), [#289](https://github.com/IamMrCupp/claude-project-kit/issues/289)). The kit ships `memory-templates/feedback_keep_rolling.md` as the safe shape — whose items, where it stops, how it fits issue-first and the session's scope — and `scripts/check-autonomy-scope.sh`, a **read-only** lint that flags any `feedback_*.md` in the repo's auto-memory that tells the model to keep going but never says where that stops. Installed by `install-scripts.sh`; the SessionStart hook runs every installed `check-*.sh` and reports a `Lint FLAG` line when one trips.

## Optional: log-gap check

`SESSION-LOG.md` is the one planning doc that cannot be rebuilt from the repo — it holds what only lived in the conversation — and it is the one that silently falls behind ([#263](https://github.com/IamMrCupp/claude-project-kit/issues/263): ten working days, four merged PRs, no entry). `scripts/check-log-gap.sh` compares the newest `## Session: YYYY-MM-DD` heading with the commits on `origin/<default>` and exits 1 when commits are dated after it, listing the count, the newest date and the merged PR numbers the log doesn't account for. Same-day commits and release automation's own commits don't count. Read-only, no fetch; the SessionStart hook runs it with the other `check-*` lints, so a stale log shows up as a `Lint FLAG` line at the next session start. Install with `install-scripts.sh --global`.

## Optional: run every lint at once, and check the install itself

`scripts/check-all.sh` runs the whole `check-*` family installed under `~/.claude/scripts/` and aggregates: one summary line, exit 0 when every lint is clear, 1 when any flagged, 2 when one errored. `--quiet` gives one line per lint. It's the single entry point `/session-verify` and the `kit-doctor` agent use; the SessionStart hook keeps running the lints individually so its output stays capped.

The family gains a fourth member here: `check-install-drift.sh` compares the installed copies of kit scripts, commands and agents with the kit checkout they came from and flags any that differ — the "I pulled the kit but never re-ran the installers" case ([#272](https://github.com/IamMrCupp/claude-project-kit/issues/272)). It finds the checkout through a `.kit-source` stamp (path + commit) that `install-scripts.sh` and `install-commands.sh` write next to what they install. Installs older than the stamp report "nothing to compare" until their next install run; `KIT_SOURCE_DIR=<path>` overrides the stamp. Files you added yourself (no kit counterpart) are never reported. The fix for a flag is the installers' `--force-update` (or `scripts/upgrade.sh`) — unless you customised the file on purpose, in which case copy it under a new name.

## Manual alternative

If you can't run `bootstrap.sh` (no Bash available, restricted environment, or you just want to see what it does) **or** you'd rather fill the templates by hand instead of running the seed prompt, perform the same work manually.

### Copy templates
```bash
mkdir -p "<working-folder>"
cp <framework-dir>/templates/*.md "<working-folder>/"
mv "<working-folder>/phase-N-checklist.md" "<working-folder>/phase-0-checklist.md"
[ -d "<framework-dir>/templates/.claude" ] && cp -R "<framework-dir>/templates/.claude" "<working-folder>/"
```

The `.claude/` directory holds starter agents and slash commands that match the kit's session-start, session-end, session-handoff, and phase-close conventions. **Recommended install: globally, once per machine** so they're available across every kit project:

```bash
<framework-dir>/scripts/install-commands.sh --global
```

The helper is idempotent and never overwrites existing files. To scope to one repo instead, use `--project <repo-path>`. See [`templates/.claude/README.md`](templates/.claude/README.md) for the full list (four agents + eleven slash commands), the kit-coupling caveat (most commands assume a kit working folder), and manual-copy alternatives.

### Seed auto-memory
The harness expects memory at `~/.claude/projects/<sanitized-path>/memory/`. Sanitization rule: absolute repo path with `/` and `.` replaced by `-`, prefixed with `-`. Example: `/Users/you/Code/acme/foo` → `-Users-you-Code-acme-foo`.

If you've moved it, the kit follows ([#306](https://github.com/IamMrCupp/claude-project-kit/issues/306)): every helper resolves the directory through one function (`lib/infer.sh::infer_memory_dir`) that honours `autoMemoryDirectory` in `settings.json` (repo-local, then repo, then user — absolute or `~/` paths), `CLAUDE_CONFIG_DIR` (the whole `~/.claude` tree), and `CLAUDE_CODE_PROJECT_DIR_NAME` (the per-project key, which Claude Code only applies alongside `CLAUDE_CONFIG_DIR`). Run `~/.claude/scripts/kit-print-memory-pointer.sh` to see the resolved path; substitute it for `<sanitized-path>` below. With none of the three set, the path is exactly the one above.

```bash
PROJECT_MEMORY=~/.claude/projects/<sanitized-path>/memory
mkdir -p "$PROJECT_MEMORY"
cp <framework-dir>/memory-templates/*.md "$PROJECT_MEMORY/"
```

### Fill placeholders by hand

Every template uses `{{PLACEHOLDER}}` markers. Search-and-replace in your editor. Start with `CONTEXT.md` — it drives everything else. Minimum fill-in:

- `{{PROJECT_NAME}}` — human-friendly name
- `{{REPO_SLUG}}` — e.g. `owner/repo`
- `{{REPO_URL}}` — full URL, e.g. `https://github.com/owner/repo`
- `{{REPO_PATH}}` — absolute local path
- `{{WORKING_FOLDER}}` — path to this folder
- `{{ONE_PARAGRAPH_DESCRIPTION}}` — what the project is, in plain English
- `{{PLATFORM_TARGETS}}` — macOS / Linux / Windows / web / etc.

For fully filled-in references, see [`examples/widget-tracker/CONTEXT.md`](examples/widget-tracker/CONTEXT.md) (a fictional Go CLI single-repo project, mid-Phase 1) and [`examples/acme-platform/`](examples/acme-platform/) (a fictional Terraform multi-repo workspace driven by JIRA tickets, with active + archived ticket scratchpads).

---

## Upgrading an existing project

`bootstrap.sh` is deliberately **write-once** — it won't touch a working folder or auto-memory dir that's already populated. When the kit evolves, existing adopters upgrade with one command:

```bash
cd ~/Code/<your-project>
~/Code/claude-project-kit/scripts/upgrade.sh
```

That runs the full flow end-to-end: pulls the kit, syncs auto-memory, refreshes the working-rules digest in `CLAUDE.local.md`, syncs working-folder templates, runs workspace-mode sync if the project is in a workspace, installs any new global helper scripts (under `~/.claude/scripts/`), and installs any new global slash commands. Pass `--dry-run` first to preview, `--skip-pull` if you've already pulled the kit, `--skip-scripts` to skip the helper-script install, or `--skip-commands` to skip the slash-command install. After completion, restart Claude.app (Cmd+Q + reopen) to pick up new slash commands.

**Updating *changed* kit-shipped commands and scripts** — `upgrade.sh` (and the underlying `install-commands.sh` + `install-scripts.sh`) is **write-once by default**: existing files in your global `~/.claude/{commands,agents,scripts}/` stay untouched. When a kit release ships an updated version of a command or helper script you already have installed (e.g. `/close-phase` got new behavior between v0.30 and v0.31, or `kit-print-memory-pointer.sh` gets a bug fix), pass `--force-commands` and/or `--force-scripts` to overwrite kit-shipped files with the kit's current versions:

```bash
~/Code/claude-project-kit/scripts/upgrade.sh --force-commands --force-scripts
```

Both flags are safe in two ways: every overwritten file gets a `.bak.<timestamp>` backup so local edits are recoverable, and **files you added that aren't in the kit's templates / scripts are never touched** — only kit-shipped files are candidates for overwrite. Skip the flags for the conservative default; opt in when you actually want the latest kit versions.

If you'd rather run the steps manually (or want to understand exactly what the orchestrator does), here they are:

1. Check [`CHANGELOG.md`](CHANGELOG.md) to see what's landed since your bootstrap SHA (or since the last time you upgraded). Each entry has a **For existing adopters** section with specifics.
2. **New files in `templates/`** — easiest path is the sync helper. From inside the kit-bootstrapped repo, paths are inferred automatically:
   ```bash
   # cd into the bootstrapped repo, then:
   <kit-dir>/scripts/sync-templates.sh                  # working-folder mode
   <kit-dir>/scripts/sync-templates.sh --workspace      # workspace-root mode
   ```
   The helper reads `reference_ai_working_folder.md` from the repo's auto-memory to find the right target. Pass an explicit path if you'd rather, or if you're not inside the repo:
   ```bash
   <kit-dir>/scripts/sync-templates.sh <working-folder>
   <kit-dir>/scripts/sync-templates.sh --workspace <workspace-root>
   ```
   Pass `--dry-run` first to preview. The helper never overwrites — when an existing file differs from the kit's current template, it reports "outdated; review and merge by hand if desired" rather than clobbering your filled-in content. To copy a single file by hand instead:
   ```bash
   cp <kit-dir>/templates/<NEW_FILE>.md <working-folder>/
   ```
3. **New files in `memory-templates/`** — same pattern: from inside the bootstrapped repo, the auto-memory dir is inferred from `$PWD`:
   ```bash
   # cd into the bootstrapped repo, then:
   <kit-dir>/scripts/sync-memory.sh
   ```
   Or pass the path explicitly:
   ```bash
   <kit-dir>/scripts/sync-memory.sh ~/.claude/projects/<sanitized-path>/memory
   ```
   Pass `--dry-run` first to preview. The helper copies missing templates, **refreshes a copy that is byte-for-byte an older kit version** (nobody edited it, so it takes the current one), and leaves any copy that matches no kit version alone ("outdated" — yours to merge by hand). It also keeps `MEMORY.md` in step for kit-authored lines only: adds the kit's index line for a template that has none and replaces a line that still reads as an older kit line; lines you wrote or edited are never touched. `--no-refresh` / `--no-index` turn those off. `project_current.md` and `user_role.md` are never synced. To copy a single template by hand instead:
   ```bash
   cp <kit-dir>/memory-templates/<NEW_FILE>.md ~/.claude/projects/<sanitized-path>/memory/
   ```
   **One-time fix for projects bootstrapped before v0.39:** the `[AI working folder location]` line in those `MEMORY.md` files reads `at session start` instead of the absolute working-folder path. `/session-start`'s precheck only sees `MEMORY.md` content, so the missing path makes the precheck bail. Hand-edit the line to end with `at <absolute-working-folder-path>/ before work` — sync-memory leaves `MEMORY.md` alone by design, so this is a one-shot manual edit.
4. **New files in `templates/.claude/`** — easiest path is to re-run the install helper, which adds any missing commands or agents without overwriting existing files:
   ```bash
   <kit-dir>/scripts/install-commands.sh --global   # or --project <repo-path>
   ```
   To copy a single file by hand instead:
   ```bash
   cp <kit-dir>/templates/.claude/<commands_or_agents>/<NEW_FILE>.md ~/.claude/<commands_or_agents>/
   ```
5. **New or changed kit helper scripts** (`scripts/kit-print-memory-pointer.sh` and friends) — install them to the user-global runtime location so kit slash commands can invoke them with a single allowlist-friendly call:
   ```bash
   <kit-dir>/scripts/install-scripts.sh --global             # write-once
   <kit-dir>/scripts/install-scripts.sh --global --force-update --yes   # overwrite to latest
   ```
   Write-once by default (existing files preserved); `--force-update` overwrites kit-shipped scripts with `.bak.<timestamp>` backups. The slash-command precheck depends on `kit-print-memory-pointer.sh` being installed here — if you upgrade `templates/.claude/commands/` without also running this, the precheck will fail with `command not found`.
6. **Changed prose in kit-level files** (e.g. `CONVENTIONS.md`, `SETUP.md`, `README.md`) — re-read them. Your local copies of working-folder templates and memory files are yours; they don't auto-upgrade.
7. **New `bootstrap.sh` flags or behavior** — apply only to *new* projects you bootstrap going forward. Already-bootstrapped projects keep their current state.
8. **Don't re-run `bootstrap.sh`** on a populated working folder — it errors by design. If you really need to re-seed, clear the auto-memory dir manually and pass `--force` to the working folder, but you'll lose local customizations.

If a future change is *not* backwards-compatible (rare for a docs-only kit — only likely if a template structure fundamentally changes), the CHANGELOG entry will call that out explicitly.

---

## Workspace mode (multi-repo initiatives)

> **Run `bootstrap.sh --workspace` once from EACH repo's root.** Both the per-repo subfolder and auto-memory are keyed to each repo's path (auto-memory at `~/.claude/projects/<sanitized-repo-path>/memory/`), so every repo participating in the workspace needs its own bootstrap. The first run creates the workspace folder + `workspace-CONTEXT.md`; subsequent runs add new per-repo subfolders without recreating workspace-level files. Skip this step on a sibling repo and `/session-start` will fail there — the repo won't have `reference_ai_working_folder.md` in auto-memory.

When a single piece of work spans multiple repos (e.g. Terraform environment definitions in one repo and modules in another), use `--workspace` so bootstrap creates a workspace folder above per-repo subfolders. The model is documented in [ADR-0001](docs/adr/0001-multi-repo-folder-model.md); summary:

```
~/<projects-root>/<workspace-name>/
├── workspace-CONTEXT.md      ← cross-repo overview + current initiative
├── workspace-plan.md         ← initiative list (current, planned, completed)
├── tickets/                  ← per-ticket scratchpads
│   ├── <KEY>-<slug>.md
│   └── archive/
├── <repo-a>/                 ← per-repo subfolder (today's working-folder shape)
│   ├── CONTEXT.md, SESSION-LOG.md, plan.md, ...
└── <repo-b>/
    └── ...
```

### Single-initiative vs. long-running workspaces

Workspace mode supports two patterns at the same layout — pick the framing that matches your work:

- **Single-initiative workspace** — the workspace exists for one piece of work spanning multiple repos (e.g. "ship ACME-1234 across envs + modules"). Once that work ships, the workspace's lifecycle ends. Use this for short-lived, scoped multi-repo changes.
- **Long-running multi-initiative workspace** — the workspace is a persistent program (e.g. "platform-infra", "platform observability"), hosting a sequence of initiatives over months or years. The active initiative changes over time; past initiatives are chronicled in `workspace-CONTEXT.md`'s "Past initiatives" section and `workspace-plan.md`'s "Completed initiatives" section.

The templates support both. For single-initiative use, fill in "Current Initiative" once and leave "Past initiatives" empty. For long-running use, update "Current Initiative" each time the active piece of work changes; old entries roll into "Past initiatives". `workspace-plan.md` mirrors per-repo `plan.md` at workspace scope — it's where initiative scope notes, planned-but-not-started work, and completed-initiative chronicles live.

If a workspace's purpose drifts substantially (e.g. a "platform-infra" workspace that started for Terraform now becoming a general program), consider whether the right move is a new workspace rather than retrofitting the old one.

#### Long-running workspace layout

When a workspace hosts many initiatives over time, three workspace-scope files do the heavy lifting (each mirrors a per-repo file at workspace scope):

| File | Purpose | Per-repo counterpart |
|---|---|---|
| `workspace-CONTEXT.md` | Workspace overview, working rules, "Current Initiative" pointer | `CONTEXT.md` |
| `workspace-plan.md` | Initiative roster — Active / Planned-or-on-deck / Completed | `plan.md` |
| `workspace-phase-N-checklist.md` | Phase tracking for the **active initiative**'s current phase. One file at a time; archive when the initiative wraps. | `phase-N-checklist.md` |

Per-repo working folders live as subfolders under the workspace root, each with their own `CONTEXT.md`, `SESSION-LOG.md`, and per-repo `plan.md` / `phase-N-checklist.md` for repo-internal phases. The workspace-level checklist tracks the **cross-repo arc** of an initiative; per-repo checklists track repo-internal phases that may have nothing to do with the active initiative.

**When the active initiative wraps:**

1. Move it from "Active initiative" to "Completed initiatives" in `workspace-plan.md` with a one-paragraph outcome.
2. Archive the workspace phase checklist — either rename `workspace-phase-N-checklist.md` → `<initiative-slug>-phase-{{N}}-checklist.md`, or move all the initiative's phase checklists into an `archive/` subfolder. The next initiative starts with a fresh `workspace-phase-N-checklist.md` (renumbering from 1).
3. Archive any active tickets for the initiative — see [Per-ticket scratchpads](#pulling-a-ticket-into-the-workspace).
4. Append a `workspace-SESSION-LOG.md` entry summarizing the initiative arc (or update the per-repo SESSION-LOG entries that touched it — your call which lives where).

### First repo in a new workspace

```bash
cd <repo-a>
<framework-dir>/bootstrap.sh --workspace ~/Documents/Claude/Projects/<initiative>/ \
  --tracker jira --jira-project <KEY> --ci <TOOL>
```

Bootstrap creates `<initiative>/`, drops `workspace-CONTEXT.md` and `tickets/archive/` at the workspace root, and creates `<initiative>/<repo-a>/` populated with the standard per-repo templates. Auto-memory still keys to the repo (`~/.claude/projects/<sanitized-repo-path>/memory/`) — workspace mode doesn't change memory pathing.

### Adding more repos to an existing workspace

```bash
cd <repo-b>
<framework-dir>/bootstrap.sh --workspace ~/Documents/Claude/Projects/<initiative>/
```

Bootstrap detects the existing workspace (via the presence of `workspace-CONTEXT.md`), preserves it, and adds `<initiative>/<repo-b>/` as a new per-repo subfolder. Repeat for each repo in the initiative.

### Pulling a ticket into the workspace

Once a workspace is set up with tracker config (`--tracker jira --jira-project ACME`), the `/pull-ticket <KEY>` slash command (in `templates/.claude/commands/`) or the `pull-ticket.sh <KEY>` helper script at the kit root fetch ticket data from the configured tracker and seed `tickets/<KEY>-<slug>.md`. Read-only against the tracker — fetches summary / AC / status; never creates, edits, transitions, or comments.

```bash
# In Claude:  /pull-ticket ACME-1234
# In a terminal:
~/Code/claude-project-kit/pull-ticket.sh ACME-1234
```

Idempotence: both refuse to overwrite an existing scratchpad with the same `<KEY>-` prefix (active or archived). Re-pull by removing or archiving the old file first, or do it from Claude (the slash command can re-pull if you confirm).

When a ticket's work is done, archive its scratchpad so the `tickets/` folder stays scannable — the `/archive-ticket <KEY>` slash command (or `archive-ticket.sh <KEY>` at the kit root) moves `tickets/<KEY>-<slug>.md` into `tickets/archive/` and the slash command notes it in `SESSION-LOG.md`. Like pull, it's read-only against the tracker — transition the ticket in your tracker yourself.

```bash
# In Claude:  /archive-ticket ACME-1234
# In a terminal:
~/Code/claude-project-kit/archive-ticket.sh ACME-1234
```

### Renaming a workspace

A naive `mv` of the workspace folder works for the directory tree, but **leaves stale references** in per-repo auto-memory at `~/.claude/projects/<sanitized-repo-path>/memory/reference_ai_working_folder.md` (which pins the workspace path baked in at bootstrap time). Use the rename helper instead:

```bash
# From inside the workspace (or a member repo) — old path is inferred:
<framework-dir>/scripts/rename-workspace.sh ~/Documents/Claude/Projects/<new-name>/

# Or explicit form, works from anywhere:
<framework-dir>/scripts/rename-workspace.sh \
  ~/Documents/Claude/Projects/<old-name>/ \
  ~/Documents/Claude/Projects/<new-name>/
```

The helper:

1. `mv`s the workspace directory.
2. Rewrites every auto-memory file across `~/.claude/projects/*/memory/*.md` that referenced the old path.
3. Backs each rewritten memory file up to `<file>.bak.<timestamp>` first.
4. Reports any old-path references **inside** the workspace tree (in `workspace-CONTEXT.md`, per-repo `CONTEXT.md`, etc.) — these are NOT auto-rewritten because prose may legitimately reference history. Review and edit by hand if appropriate.

Pass `--dry-run` to preview before committing:

```bash
<framework-dir>/scripts/rename-workspace.sh --dry-run \
  ~/Documents/Claude/Projects/<old-name>/ \
  ~/Documents/Claude/Projects/<new-name>/
```

### Shared repos across workspaces

Some repos get pulled into more than one program of work — a shared `flux/k8s` config repo consumed by multiple platforms, an internal Terraform module repo touched by several initiatives, a Helm chart repo referenced from a handful of deployment programs. The kit's auto-memory keys to the **repo path**, so a single repo has exactly one canonical working folder; bootstrapping it twice under two different workspaces would clobber the auto-memory pointer each time.

The kit ships first-class support for this via two `bootstrap.sh` flags (PR A of [#199](https://github.com/IamMrCupp/claude-project-kit/issues/199)):

- **`--shared`** — bootstraps the shared repo as a standalone working folder (no `--workspace`), and keeps an optional `## Referenced by` section in the seeded `CONTEXT.md` template so the shared repo's state can list which workspaces depend on it.
- **`--workspace <ws> --reference <shared-wf>`** — bootstraps (or re-runs against) a workspace and declares that the workspace depends on the shared repo's standalone working folder. Adds a `## Shared repos` entry to the workspace's `workspace-CONTEXT.md` *without* creating a per-repo subfolder for the shared repo. **Read-only on the shared side** — never modifies the shared repo's working folder or auto-memory. Repeatable: pass `--reference` multiple times for several shared repos at once.

The resulting layout:

```
~/Documents/Claude/Projects/
├── shared-flux-config/              ← standalone working folder (--shared)
│   ├── CONTEXT.md                   ← canonical per-repo state lives here
│   │   └── "## Referenced by" lists workspaces that use this repo
│   ├── SESSION-LOG.md
│   └── plan.md
├── platform-infra/                  ← workspace A
│   ├── workspace-CONTEXT.md         ← "## Shared repos" entry → shared-flux-config
│   └── terraform-modules/           ← per-repo subfolder for a non-shared repo
└── data-platform/                   ← workspace B (same shared-repo reference)
    ├── workspace-CONTEXT.md
    └── ...
```

**Step-by-step.** Bootstrap the shared repo once, then opt each workspace in:

```bash
# 1. Bootstrap the shared repo as a standalone working folder
cd ~/Code/shared-flux-config
~/Code/claude-project-kit/bootstrap.sh --shared
# Working folder lands at ~/Documents/Claude/Projects/shared-flux-config/
# CONTEXT.md gets the "## Referenced by" section ready for entries

# 2. Bootstrap workspace A and declare the shared-repo reference
cd ~/Code/platform-infra
~/Code/claude-project-kit/bootstrap.sh \
  --workspace ~/Documents/Claude/Projects/platform-infra/ \
  --reference ~/Documents/Claude/Projects/shared-flux-config/

# 3. Same for workspace B
cd ~/Code/data-platform
~/Code/claude-project-kit/bootstrap.sh \
  --workspace ~/Documents/Claude/Projects/data-platform/ \
  --reference ~/Documents/Claude/Projects/shared-flux-config/
```

After step 3, each workspace's `workspace-CONTEXT.md` has a populated `## Shared repos` section pointing at `shared-flux-config`. Edit the auto-generated entries to fill in the per-workspace "why" descriptions, and add matching entries to the shared repo's `## Referenced by` section by hand (the shared side stays user-curated).

Re-running `bootstrap.sh --workspace <existing-ws> --reference <new-shared-wf>` from a different cwd against an existing workspace **appends** the new reference — useful when a workspace picks up dependency on another shared repo later.

**Why standalone + reference (and not symlinks or per-workspace copies):**

- **One source of truth.** Branches, history, and SESSION-LOG entries for the shared repo live in one place. Per-workspace copies drift over time.
- **Auto-memory stays consistent.** `reference_ai_working_folder.md` for the shared repo points at the standalone working folder regardless of which workspace you're working in.
- **Symlinks are tooling-fragile.** Some tools don't follow them; future-you will be confused.

#### Manual alternative

If you can't run `bootstrap.sh` (no Bash available, restricted environment) or you prefer to wire the reference by hand:

1. Bootstrap the shared repo as a regular single-repo working folder (no `--workspace`, no `--shared`).
2. Add the `## Referenced by` and `## Shared repos` sections by hand using the template shape under the `<!-- BEGIN OPTIONAL: REFERENCED_BY -->` / `<!-- BEGIN OPTIONAL: SHARED_REPOS -->` markers in `templates/CONTEXT.md` and `templates/workspace/workspace-CONTEXT.md` respectively as the reference. Drop the marker comments — they're just there so `bootstrap.sh` knows what to strip when the flags aren't passed.

#### Migrating an existing per-repo subfolder into a standalone shared working folder

If a repo currently lives as a per-repo subfolder under a workspace and you want to promote it to a standalone shared repo (so other workspaces can reference it), use `scripts/convert-to-shared.sh`:

```bash
# Default target path (~/Documents/Claude/Projects/<repo-basename>/)
~/Code/claude-project-kit/scripts/convert-to-shared.sh ~/Code/shared-flux-config

# Custom target + multiple workspaces get the back-reference at once
~/Code/claude-project-kit/scripts/convert-to-shared.sh ~/Code/shared-flux-config \
  --to ~/Documents/Claude/Projects/shared-flux/ \
  --reference-from ~/Documents/Claude/Projects/data-platform/ \
  --reference-from ~/Documents/Claude/Projects/ml-platform/

# Preview before applying
~/Code/claude-project-kit/scripts/convert-to-shared.sh ~/Code/shared-flux-config --dry-run
```

The script:

- `mv`s the per-repo working folder out of the workspace into the standalone path (the default falls back to `<basename>-<sanitized-org>` if there's a name collision).
- Repoints `~/.claude/projects/<sanitized-repo-path>/memory/reference_ai_working_folder.md` to the new path. **This file is normally never modified by the kit** — the migration justifies the write with a `.bak.<timestamp>` backup, a `--dry-run` preview, and a confirmation prompt (pass `--yes` to skip).
- Appends a "Shared repos" entry to the source workspace's `workspace-CONTEXT.md` pointing at the new standalone path. Repeatable `--reference-from <other-workspace>` adds the same entry to additional workspaces in one go.
- Backs up every mutated file before writing, so a botched migration is fully recoverable.
- Refuses to proceed if the repo isn't currently a per-repo subfolder under a workspace, or if the target standalone path already exists.

After the script runs, the source workspace's `## Repos in this workspace` table still has the old per-repo row — review and remove it by hand if you want the table to reflect the new shared status (the new `## Shared repos` section is the source of truth going forward).

### What `--workspace` does NOT do (yet)

- **Interactive workspace prompt** — `--workspace` requires the explicit flag. Interactive mode still defaults to single-repo. Use the flag-based form above for workspace bootstraps.

(Tracker config substitution into `CONTEXT.md` / `workspace-CONTEXT.md` and the Terraform sibling-repo prompt landed in v0.17.0. The interactive workspace prompt is the only remaining `--workspace` polish item.)

---

## Upgrading a single-repo working folder to a workspace

If you bootstrapped a single-repo working folder (the default shape) and later realize the work is going to span multiple repos, you can convert that folder into a workspace by hand. Both shapes coexist — there's no requirement to migrate.

Target shape per [ADR-0001](docs/adr/0001-multi-repo-folder-model.md):

```
~/<projects-root>/<initiative>/                ← was: ~/<projects-root>/<repo-a>/
├── workspace-CONTEXT.md                       ← new file
├── tickets/                                   ← new directory
│   └── archive/
└── <repo-a>/                                  ← your existing files move here
    ├── CONTEXT.md
    ├── SESSION-LOG.md
    ├── plan.md
    └── ...
```

### Steps

```bash
INITIATIVE=<initiative-name>                   # e.g. acme-platform
PROJECTS_ROOT=~/Documents/Claude/Projects      # wherever you keep working folders
REPO_A=<existing-folder-name>                  # the working folder you're upgrading

# 1. Rename the existing folder to act as the workspace
mv "$PROJECTS_ROOT/$REPO_A" "$PROJECTS_ROOT/$INITIATIVE"

# 2. Create the per-repo subfolder and move per-repo docs into it
cd "$PROJECTS_ROOT/$INITIATIVE"
mkdir "$REPO_A"
mv CONTEXT.md SESSION-LOG.md plan.md implementation.md research.md \
   acceptance-test-results*.md phase-*.md SEED-PROMPT.md \
   ".claude" "$REPO_A/" 2>/dev/null || true

# 3. Create the workspace-level scaffolding
touch workspace-CONTEXT.md
mkdir -p tickets/archive
```

### Edits required after the move

- **`workspace-CONTEXT.md`** — fill in the cross-repo overview: what initiative this is, why it exists, which repos belong to it. Link each repo's subfolder. Use [`templates/workspace/workspace-CONTEXT.md`](templates/workspace/workspace-CONTEXT.md) in the kit as a starting template.
- **`<repo-a>/CONTEXT.md`** — under "How to load this context," update the path: was `<initiative>/CONTEXT.md`, now `<initiative>/<repo-a>/CONTEXT.md`.
- **Auto-memory** (`~/.claude/projects/<sanitized-path>/memory/reference_ai_working_folder.md`) — update the working-folder path so Claude knows to read from `<initiative>/<repo-a>/` instead of the old single-repo location.

### Adding more repos

Once the workspace exists, additional repos bootstrap into it via `--workspace` (see [Workspace mode](#workspace-mode-multi-repo-initiatives) above).

---

## Troubleshooting

**Claude doesn't read the working folder automatically.** It has to be told each session. Either say it explicitly ("Read CONTEXT.md and SESSION-LOG.md…") or rely on the `reference_ai_working_folder.md` memory entry to remind it.

**Auto-memory path looks wrong.** If you can't find `~/.claude/projects/<sanitized-path>/memory/`, just launch `claude` once in the repo — the harness creates it. Then `ls ~/.claude/projects/` and find yours by mtime.

**Templates feel like too much structure for a small project.** You don't need all of them. Bare minimum for a weekend project: `CONTEXT.md` + `SESSION-LOG.md`. Add the rest when scope warrants.
