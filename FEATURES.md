# Features

A feature-by-feature reference. For setup steps, see [SETUP.md](SETUP.md). For the high-level pitch, see [README.md](README.md).

## Contents

- [Bootstrap](#bootstrap)
- [Workspace mode (multi-repo)](#workspace-mode-multi-repo)
- [Issue tracker awareness](#issue-tracker-awareness)
- [Per-ticket scratchpads](#per-ticket-scratchpads)
- [CI awareness](#ci-awareness)
- [Auto-memory seeding](#auto-memory-seeding)
- [Phase-based planning docs](#phase-based-planning-docs)
- [SEED-PROMPT auto-fill](#seed-prompt-auto-fill)
- [Starter agents](#starter-agents)
- [Starter slash commands](#starter-slash-commands)
- [Worked example](#worked-example)
- [Conventions baseline](#conventions-baseline)
- [Manual mode](#manual-mode)
- [What the kit does NOT do](#what-the-kit-does-not-do)

---

## Bootstrap

### Idempotent, write-once

`bootstrap.sh` is conservative on purpose — it refuses to clobber a populated working folder or auto-memory directory. Re-running on the same target prints what's already there and exits clean.

- `--dry-run` — preview every path that would be created, every placeholder substitution, the tracker memory file, and the `MEMORY.md` index line. Writes nothing. Safe to run repeatedly.
- `--force` — override the working-folder check (auto-memory is **still** protected; existing memory files are never overwritten).
- `--skip-memory` — seed the working folder only, leave `~/.claude/projects/<sanitized-path>/memory/` alone.

### Initial SESSION-LOG entry

Every successful run appends a factual "Bootstrap" entry to `<working-folder>/SESSION-LOG.md` capturing the date, mode (single-repo / workspace), working folder, repo path, tracker, CI, auto-memory location, kit version, and next-step pointers. Deterministic write — no LLM in the loop, no confirmation gate. The bootstrap-time state stays durable even if the user hands off before running `/session-end`. Pairs with `/session-handoff` to make the entire bootstrap-and-seed-prompt session resilient to interrupts.

```bash
bootstrap.sh ~/Documents/Claude/Projects/foo --dry-run
```

### Interactive vs. scripted modes

Run with no path argument and a TTY → **interactive**. Bootstrap prompts for working folder, project name, memory seeding, tracker, and CI, then shows a summary and asks to confirm before any file writes.

Run with a path argument → **non-interactive**. Flags drive everything; bootstrap errors fast on bad input rather than hanging. Piped or redirected stdin without a path argument also errors (no silent hang).

```bash
# Interactive
bootstrap.sh

# Scripted
bootstrap.sh ~/Documents/Claude/Projects/foo \
  --tracker jira --jira-project INFRA \
  --ci github-actions
```

### `--project-name`

Override the auto-derived project name used to fill `{{PROJECT_NAME}}` in seeded memory files. By default bootstrap uses the basename of `<working-folder>`; pass this when the basename doesn't match the human-friendly name you want.

```bash
bootstrap.sh ~/Documents/Claude/Projects/foo --project-name "Foo Service"
```

### Terraform sibling-repo detection

Bootstrap detects Terraform-shaped repos (signals: `*.tf`, `*.tfvars`, `.terraform.lock.hcl`, `terragrunt.hcl`, or `terraform/` / `modules/` subdirs containing `.tf` files) and prompts about a possible sibling envs/modules repo. In interactive mode it asks "Sibling envs/modules repo for this initiative?" and recommends `--workspace` if yes. In non-interactive mode it emits a one-line stderr hint. Suppressed under `--workspace`.

The signal list comes from [ADR-0001 §A.6](docs/adr/0001-multi-repo-folder-model.md). Pulumi (`Pulumi.yaml`) and CDK (`cdk.json`) are deferred — promote in a follow-up if the demand surfaces.

### Managed `.gitignore` block

Bootstrap appends a marker-bracketed managed block to the target repo's `.gitignore` covering local-user state that doesn't belong in source control:

- `CLAUDE.local.md` — the personal Claude instruction file that holds the kit's working-rules digest (see [Working rules in `CLAUDE.local.md`](#working-rules-in-claudelocalmd))
- `.claude/` — local-only Claude Code state (`settings.local.json` permissions allowlist, `worktrees/` chip-spawned scratch checkouts, optional per-project commands installed via `install-commands.sh --project`)
- macOS junk: `.DS_Store`, `._*`, `.AppleDouble`, `.LSOverride`
- Editors / IDEs: `.vscode/`, `.idea/`, `*.swp`, `*.swo`, `*~`

Idempotent — re-runs detect the existing `# claude-project-kit — managed block START` / `END` markers and skip. Creates `.gitignore` if absent; preserves any pre-existing entries when the file already exists. Honors `--dry-run` (preview only) and `--no-gitignore` (opt out entirely; you manage your own).

The kit's stance: **`.claude/` stays local to the user — never committed to the source-code repo it's being used on.** The kit's own repo is the one exception; it dogfoods `.claude/commands/` + `.claude/agents/` (those *are* tracked here) and only gitignores `.claude/settings.local.json` + `.claude/worktrees/`.

### Working rules in `CLAUDE.local.md`

Claude Code 2.1.348 changed auto memory so that `MEMORY.md` "is no longer presented to Claude as instructions it must follow exactly; put strict rules in `CLAUDE.md`." Topic files such as `feedback_commit_format.md` were never loaded at session start either — only their one-line index entry is ([#298](https://github.com/IamMrCupp/claude-project-kit/issues/298)).

So bootstrap runs `scripts/sync-rules.sh`, which reads every `feedback_*.md` in the project's auto-memory and writes one line per rule — its frontmatter `name` and `description:` plus the file name — into a marker-bracketed managed block in `<repo>/CLAUDE.local.md`. Claude Code loads that file as instructions in every session. Auto-memory is still the single source ([#258](https://github.com/IamMrCupp/claude-project-kit/issues/258)): edit the memory file (body and `description:` together), then re-run `sync-rules.sh` — `upgrade.sh` does it for you.

- Text outside the block is never touched; a re-run with unchanged memory is a no-op; `--dry-run` previews.
- `CLAUDE.local.md` is git-ignored by the kit's `.gitignore` block, so nothing is committed. The script warns if it isn't ignored.
- `CLAUDE.local.md` is per checkout: run `sync-rules.sh` once in each new git worktree (it reads the main checkout's memory).
- In a repo that relies on `AGENTS.md`, a `CLAUDE.local.md` makes Claude Code read it instead of `AGENTS.md` unless `/config` → **Project instructions** is `claude-md-and-agents-md`. The script prints this reminder when it sees an `AGENTS.md`.
- Opt out with `bootstrap.sh --no-claude-local` (also implied by `--skip-memory`) or `upgrade.sh --skip-rules`.

### Opt-in label scheme (`--with-labels`)

`--with-labels` creates a standard triage label scheme on the current GitHub repo via `gh label create`:

- `type:bug`, `type:feature`, `type:docs`, `type:chore` — mirror the kit's own commit-type / changelog vocabulary
- `priority:P0`, `priority:P1`, `priority:P2`
- `blocker` (gates other work) and `decision-needed` (waiting on a deliberate human call) — pair with the two-tier tracking pattern
- `phase-0`, `phase-1` — lifecycle starters; create further `phase-N` on demand

**Off by default.** This is the *one* structural change the kit will make to a repo — and only on a repo you own, only when you pass the flag. It skips labels that already exist (non-destructive), no-ops cleanly when `gh` isn't installed or there's no GitHub remote, honors `--dry-run` (previews the scheme, creates nothing), and never touches an externally-owned tracker. See `CONVENTIONS.md` → "What the kit does NOT do with trackers" for the rationale behind the carve-out.

```bash
bootstrap.sh ~/Documents/Claude/Projects/foo --with-labels
```

---

## Workspace mode (multi-repo)

`--workspace <path>` flips bootstrap into multi-repo mode for initiatives that span repos (the canonical case: Terraform environment definitions in one repo + Terraform modules in another). Bootstrap creates a workspace folder above per-repo subfolders:

```
~/Documents/Claude/Projects/<initiative>/
├── workspace-CONTEXT.md      ← cross-repo overview, shared tracker config
├── tickets/                  ← per-ticket scratchpads
│   └── archive/              ← closed tickets
├── <repo-a>/                 ← per-repo working folder (CONTEXT.md, SESSION-LOG.md, …)
└── <repo-b>/                 ← second repo joins via re-running bootstrap
```

```bash
# First repo in a new workspace
cd ~/Code/my-terraform-modules
~/Code/claude-project-kit/bootstrap.sh --workspace \
  ~/Documents/Claude/Projects/acme-platform/ \
  --tracker jira --jira-project ACME --ci atlantis

# Second repo joins the same workspace
cd ~/Code/my-terraform-envs
~/Code/claude-project-kit/bootstrap.sh --workspace \
  ~/Documents/Claude/Projects/acme-platform/ \
  --tracker jira --jira-project ACME --ci atlantis
```

Re-running against an existing workspace (detected via `workspace-CONTEXT.md` presence) is idempotent: per-repo subfolders get added without recreating workspace files. User edits to `workspace-CONTEXT.md` survive.

Tracker config flags (`--tracker jira --jira-project ACME`) substitute into `workspace-CONTEXT.md`'s Tracker Configuration section AND into each per-repo `CONTEXT.md`. MCP availability and tracker link stay as prose hints for SEED-PROMPT or human fill.

Auto-memory keys to the repo (`~/.claude/projects/<sanitized-repo-path>/memory/`), not the workspace path. Workspace is a working-folder layout choice; memory stays per-repo.

For converting an existing single-repo working folder into a workspace by hand, see [SETUP.md §Upgrading a single-repo working folder to a workspace](SETUP.md#upgrading-a-single-repo-working-folder-to-a-workspace). The kit doesn't ship an automated migration helper — the manual flow is a handful of `mv` commands.

---

## Issue tracker awareness

`--tracker {github,jira,linear,gitlab,shortcut,other,none}` seeds a tracker-specific `reference_issue_tracker.md` into auto-memory. Each variant ships the conventions Claude needs to reference tickets correctly: URL pattern, ticket-reference format in commits / PRs, branch-naming convention, and the CLI tool of choice (`gh`, `jira`, `linear`, `glab`, etc.).

| Tracker | Key flag | Notes |
|---|---|---|
| `github` | — | Default. Issues live on the same repo. |
| `jira` | `--jira-project KEY` | Implies `--tracker jira`. JIRA MCP integration assumed if available. |
| `linear` | `--linear-team KEY` | Implies `--tracker linear`. |
| `gitlab` | — | Issues on the same project. |
| `shortcut` | — | Story IDs in commits / PRs. |
| `other` | — | Escape hatch — seeds a placeholder-rich file you fill in by hand. |
| `none` | — | Skips tracker memory entirely. |

Omitting `--tracker` (flag path or prompt) defaults to `github` when the repo's origin remote is on github.com and to `none` otherwise — bootstrap reads the remote, it doesn't guess. Pass `--tracker none` to opt out on a GitHub repo.

`--tracker` and `--jira-project` / `--linear-team` also fill `{{TRACKER_TYPE}}` and `{{TRACKER_KEY}}` in `CONTEXT.md` (and `workspace-CONTEXT.md` in workspace mode), so the working folder's Tracker Configuration section is pre-populated alongside the auto-memory file. MCP availability + tracker link stay as prose hints for SEED-PROMPT or human fill.

**Read-only constraint for tracker *structure*:** the kit never creates tracker projects, workflows, or sprint configurations on your behalf — those are externally-owned across most contexts (work JIRA, team Linear, etc.). Project-level structural artifacts must exist before bootstrap. The one carve-out is **labels on a GitHub repo you own**, via the explicit opt-in `bootstrap.sh --with-labels` (off by default) — see [Opt-in label scheme](#opt-in-label-scheme---with-labels). See [ADR-0001 §D3](docs/adr/0001-multi-repo-folder-model.md) and `CONVENTIONS.md` "Ticket-driven workflows → What the kit does NOT do with trackers".

**Issue-first defaults when you own the tracker:** for personally-owned trackers (your own GitHub repo's Issues, your own Linear team, etc.), the kit's convention shifts: trackable work is mirrored as issues *before* it starts. The bright line is **tracker authority** — `CONTEXT.md`'s Tracker Configuration captures `Tracker authority: user-owned | externally-owned | unknown`, and the convention only applies to user-owned. Mechanics: 1 issue ≈ 1 phase-checklist item, PR body uses `Closes #N`, `phase-N-checklist.md` items record `Issue:` alongside `Branch:` / `PR:`, and bulk-creation always waits for explicit confirmation (single ad-hoc issues during a session don't). [PROMPTS.md Prompt 12](PROMPTS.md#12-carving-a-phase-checklist-into-issues) packages the carve-checklist-into-issues flow. See `CONVENTIONS.md` → "Ticket-driven workflows → Issue-first when you own the tracker" for the full rule.

---

## Per-ticket scratchpads

For ticket-driven work (JIRA, GitHub Issues, Linear, GitLab, Shortcut), the kit ships a per-ticket scratchpad pattern: `tickets/<KEY>-<slug>.md` accumulates working notes, branches, and PRs as the ticket progresses; the upstream tracker stays the source of truth.

Two entry points fetch tracker data and seed the scratchpad — both **read-only** against the tracker:

- **`/pull-ticket <KEY>` slash command** — reads tracker config from `CONTEXT.md` (or `../workspace-CONTEXT.md` in workspace mode), fetches via the relevant tracker MCP, fills `templates/workspace/ticket.md`, updates the workspace-CONTEXT "Active tickets" list, and stages a `SESSION-LOG.md` entry. Use from inside Claude.

- **`pull-ticket.sh <KEY>` helper script** — terminal-driven equivalent. Uses `gh issue view` for GitHub Issues, `jira` (jira-cli) for JIRA, `glab issue view` for GitLab; falls back to a placeholder stub for Linear / Shortcut / `other` (or if no CLI is available). Writes the scratchpad; doesn't update workspace-CONTEXT or SESSION-LOG.

Both refuse to overwrite an existing scratchpad with the same `<KEY>-` prefix (active or archived) — your working notes survive a re-pull.

```bash
# In Claude:  /pull-ticket ACME-1234

# In a terminal:
cd ~/Code/my-terraform-modules
~/Code/claude-project-kit/pull-ticket.sh ACME-1234
# → writes <workspace>/tickets/ACME-1234-fix-lb-routing.md (or stub if no CLI)
```

`templates/workspace/ticket.md` defines the file shape: tracker link, status, summary, AC, working notes, branches/PRs across repos (for multi-repo tickets), decisions, cross-references. When the upstream ticket closes, move the file to `tickets/archive/` with a 1-2 sentence "what shipped" note — the archive becomes a grep-able record of what the team delivered for each ticket.

The branch / PR / commit conventions for ticket-driven work (JIRA-style key in the branch slug, PR title, and commit subject) are in `CONVENTIONS.md` "Ticket-driven workflows".

---

## CI awareness

`--ci {github-actions,gitlab-ci,jenkins,circleci,atlantis,ansible-cli,other,none}` seeds a CI-specific `reference_ci.md` into auto-memory: where the pipeline config lives, how to query status from CLI, what a passing build looks like, and the kit's "CI in the background" convention.

`atlantis` and `ansible-cli` cover the Terraform / infra-automation cases that don't fit a standard CI shape. `other` and `none` work the same as for trackers.

```bash
bootstrap.sh ~/Documents/Claude/Projects/foo --ci atlantis
```

---

## Auto-memory seeding

Bootstrap copies `memory-templates/` into the harness-expected path (`~/.claude/projects/<sanitized-path>/memory/` by default; `autoMemoryDirectory`, `CLAUDE_CONFIG_DIR` and `CLAUDE_CODE_PROJECT_DIR_NAME` are honoured the way Claude Code applies them — #306) and substitutes placeholders from the current repo:

- `{{PROJECT_NAME}}` — derived or `--project-name`
- `{{WORKING_FOLDER}}` — the path you provided
- `{{REPO_PATH}}` — absolute path to the target repo
- `{{REPO_SLUG}}` — derived from `git remote get-url origin` if available

Anything that can't be derived stays as `{{PLACEHOLDER}}` so it's grep-able. The end-of-run output flags any unsubstituted placeholders so you know what to fill in.

The memory files are **starters**, not commandments. Prune what doesn't apply, add your own, keep `MEMORY.md` (the index) in sync. The harness loads only `MEMORY.md` (the first 200 lines / 25KB) at session start, as notes rather than instructions; topic files are read on demand. Keep it one short line per memory. The binding version of the `feedback_*` rules lives in the `CLAUDE.local.md` digest (above).

When the kit ships new or reworded starter rules, `scripts/sync-memory.sh` copies any missing templates into an existing auto-memory dir, refreshes copies that are an unedited older kit version (checked against the kit's git history), and never overwrites a copy that matches no kit version. `MEMORY.md` gets the kit's index line for new templates and a replacement for index lines the kit itself has since reworded; lines you wrote are left alone. `project_current.md` and `user_role.md` are never synced. When run from inside a kit-bootstrapped repo, paths are inferred from `$PWD` — pass an explicit memory-dir arg only if you're not in the repo. The companion helper for working-folder and workspace templates is `scripts/sync-templates.sh`, with the same write-once shape and the same `$PWD`-based inference.

Both feed into **`scripts/upgrade.sh`**, the one-command orchestrator that runs the full kit upgrade flow end-to-end: pulls the kit checkout, runs the sync helpers (auto-detecting workspace mode if applicable), installs any new global helper scripts (under `~/.claude/scripts/`), installs any new global slash commands, prints a clean summary. Refuses to run if the kit checkout is dirty so you don't upgrade against in-flight kit work. It also refreshes the `CLAUDE.local.md` working-rules digest (`--skip-rules` to skip). Flags: `--dry-run`, `--skip-pull`, `--skip-rules`, `--skip-scripts`, `--skip-commands`, `--force-scripts`, `--force-commands`. See [SETUP.md §Upgrading an existing project](SETUP.md#upgrading-an-existing-project) for the orchestrator's place in the flow plus the manual fallback steps.

**Updating changed kit-shipped commands and scripts.** By default the orchestrator (and `install-commands.sh` + `install-scripts.sh` underneath) is write-once — they add new files without overwriting existing ones. When a kit release ships an *updated* version of a command or helper script you already have installed, pass `--force-commands` and/or `--force-scripts` (orchestrator) or `--force-update --yes` (installers directly). Each overwritten file gets a `.bak.<timestamp>` backup, and files you added that aren't in the kit's templates / scripts stay untouched.

---

## Phase-based planning docs

The working-folder template includes a planning structure that scales from weekend project to multi-quarter work:

- **`plan.md`** — phases at a high level. One section per phase, with goals and exit criteria.
- **`phase-N-checklist.md`** — current phase's task list. Tick boxes, branch + PR per item.
- **`implementation.md`** — running design / decision log for the active phase.
- **`acceptance-test-results.md`** — end-of-phase verification record. **Required at every phase exit** — `/close-phase` refuses to close without it. See [`CONVENTIONS.md`](CONVENTIONS.md) → "Acceptance tests at phase boundaries" for the rule and the explicit-skip escape hatch.
- **`research.md`** — exploratory notes, references, dead ends.

Bootstrap renames the phase-N template to `phase-0-checklist.md` so you can start filling it immediately. Subsequent phases follow the `phase-1-checklist.md`, `phase-2-checklist.md` pattern — the `/close-phase` slash command handles the writeback when one wraps.

You don't have to use all of these. Bare minimum for a small project: `CONTEXT.md` + `SESSION-LOG.md`. Add the rest when scope warrants.

---

## SEED-PROMPT auto-fill

Bootstrap drops `SEED-PROMPT.md` into the working folder. After bootstrap, open Claude Code in the target repo and say:

> Follow the instructions in `<working-folder>/SEED-PROMPT.md`.

Claude reads your README, package manifests, CI config, source layout, and recent git activity, then fills `CONTEXT.md` for you. Inferred fields are tagged `[CLAUDE-INFERRED: reasoning]`; fields it can't derive are tagged `[HUMAN-CONFIRM: question]`. It drafts an initial `research.md`, then **stops**, summarizes, and asks ≤5 targeted questions before going further.

Saves ~30 minutes of manual fill-in on a real project, and the inference markers make the human review pass fast (grep, confirm, move on).

---

## Starter agents

Four agents stage in `<working-folder>/.claude/agents/`. **Recommended install: globally, once per machine** so they're available across every kit project:

```bash
<kit-dir>/scripts/install-commands.sh --global
```

The helper is idempotent and never overwrites existing files. To scope to one repo instead, pass `--project <repo-path>`. To copy by hand, the source is `<kit-dir>/templates/.claude/agents/`.

- **`code-reviewer`** — reviews diffs, branches, or files for security / correctness / performance / style. Project-agnostic; works anywhere.
- **`session-summarizer`** — drafts SESSION-LOG entries, CONTEXT.md status bumps, checklist scans, and memory candidates from the current session's activity. Specific to projects using the kit's working-folder pattern.
- **`research-question`** — investigates one focused question and returns a structured, self-contained brief. Project-agnostic; **built to be spawned in parallel** — fire several at once on independent questions, then merge the briefs. See `CONVENTIONS.md` → *Subagent fan-out* and [`examples/fan-out-walkthrough.md`](examples/fan-out-walkthrough.md).
- **`kit-doctor`** — runs `check-all.sh` and *explains* the findings: which two sources disagree, which one is authoritative, and the exact fix. The lints report; the doctor interprets. Read-only — it hands back a diagnosis, never edits. Specific to kit projects.

These are **starters**. Edit the frontmatter (model, tool allowlist), customize the prompts, write your own. The kit seeds the pattern, not the content. See [`templates/.claude/README.md`](templates/.claude/README.md) for the activation flow and how to add new ones.

---

## Starter slash commands

Eleven slash commands stage in `<working-folder>/.claude/commands/`. Same install path as agents — `scripts/install-commands.sh --global` (recommended, covers every project) or `--project <repo-path>` (scope to one repo).

- **`/session-start`** — packages Prompt 1 from `PROMPTS.md`. Loads `CONTEXT.md`, `SESSION-LOG.md`, and the current phase checklist; hands back a 3–5 bullet grounding summary. Use at the start of a fresh session.
- **`/session-verify`** — packages Prompt 13 from `PROMPTS.md`. Dumps every kit-loaded resource — auto-memory dir path, MEMORY.md disk-vs-runtime parity, working-folder file metadata, workspace files — as a verification table. Use after `/session-start` (or when you suspect auto-memory is loading from the wrong path). Read-only.
- **`/refresh-context`** — re-reads the working folder mid-session, after a `/close-phase` or `/session-end` writeback or when a long session has drifted. Hands back a delta read against the latest state.
- **`/close-phase`** — packages Prompt 7 from `PROMPTS.md`. Runs the phase-close writeback (checklist tick, `plan.md` status bump, `CONTEXT.md` update, acceptance-results archive). Refuses to close without a non-empty `acceptance-test-results.md` or an explicit skip-rationale line — see [`CONVENTIONS.md`](CONVENTIONS.md) → "Acceptance tests at phase boundaries". Takes a phase number or infers from `CONTEXT.md`.
- **`/session-end`** — packages Prompt 3 from `PROMPTS.md`. Drafts the four end-of-session updates (SESSION-LOG entry, CONTEXT bump, checklist scan, memory candidates) and waits for confirmation before writing.
- **`/session-handoff`** — same drafting work as `/session-end`, but **writes immediately** without a confirmation gate. It's the close for a session or agent working from a brief, and the one to use whenever waiting risks losing work: right after a merge, switching to Claude desktop, context-window pressure, abrupt pause. Persistence > polish; review on the next `/session-start`. Pairs with `bootstrap.sh`'s automatic Bootstrap entry — between the two, the bootstrap-and-seed-prompt session is durable end-to-end even if the user pauses without a clean wrap-up.
- **`/pull-ticket <KEY>`** — packages Prompt 6 from `PROMPTS.md`. Fetches a tracker ticket (JIRA / GitHub Issues / Linear / GitLab / Shortcut) via the relevant MCP, creates `tickets/<KEY>-<slug>.md` from the kit's ticket template, updates `workspace-CONTEXT.md` "Active tickets" list, stages a `SESSION-LOG.md` line. Read-only against the tracker. See [Per-ticket scratchpads](#per-ticket-scratchpads) for the full flow.
- **`/archive-ticket <KEY>`** — the resolution counterpart to `/pull-ticket`. Moves a done `tickets/<KEY>-<slug>.md` into `tickets/archive/` (flat) so a long-running workspace's `tickets/` folder stays scannable, then notes the archival in `SESSION-LOG.md`. Never touches the external tracker — transition the ticket there yourself. Terminal equivalent: `archive-ticket.sh <KEY>`.
- **`/run-acceptance [test-N | all]`** — packages Prompt 8 from `PROMPTS.md`. Runs the current phase's acceptance tests, classifying each per the run-automatically / run-with-confirmation / defer-to-human heuristic in [`CONVENTIONS.md`](CONVENTIONS.md) → "Automating acceptance tests where it makes sense". Attempts the automatable items, then proposes writebacks to **both** `acceptance-test-results.md` and the open PR body via `gh pr edit`. Posting back is the default, not opt-in. `/close-phase` will offer to run this first when ATs are pending.
- **`/research <topic-or-area>`** — packages Prompt 9 from `PROMPTS.md`. Deep-reads the codebase area passed as the argument and writes a research artifact in the working folder. Ticket-aware: appends `## Research: <topic>` to the active ticket scratchpad if you're inside one, otherwise writes `research-<slug>.md`. Load-bearing rule: **read + write artifact only, never proposes code changes**. Pairs with `/plan` — research first, then plan against the artifact. Inspired by [Boris Tane's "How I use Claude Code"](https://boristane.com/blog/how-i-use-claude-code/).
- **`/plan <feature>`** — packages Prompt 10 from `PROMPTS.md`. Writes a feature-scoped plan (Goal / Approach / Code snippets / Open questions / numbered todo list at the bottom) to the active ticket scratchpad or `plan-<slug>.md`. Reads any prior `/research` artifact on the same topic before writing. Load-bearing rule: **plan-and-stop, never implements**. Refinement supported via inline annotations on the plan file — re-invoke and the command addresses notes without writing code. Inspired by [Boris Tane's "How I use Claude Code"](https://boristane.com/blog/how-i-use-claude-code/).

---

## Worked example

Two filled-in reference examples in `examples/`:

- **`widget-tracker/`** — a fictional Go CLI mid-Phase 1 (single-repo working folder). `CONTEXT.md`, `plan.md`, `phase-0-checklist.md`, `phase-1-checklist.md`, `SESSION-LOG.md`, `implementation.md`, plus a `memory-example/` snapshot. Best reference for phase-driven solo work.
- **`acme-platform/`** — a fictional AWS Terraform multi-repo workspace driven by JIRA tickets, shaped as a **long-running workspace** hosting multiple initiatives over time. `workspace-CONTEXT.md` (Current Initiative + Past initiatives), `workspace-plan.md` (Active / Planned / Completed roster), `workspace-phase-1-checklist.md` for the active initiative ("Production hardening") + an archived `vpc-foundations-phase-1-checklist.md` from the completed initiative. Per-repo subfolders (`terraform-modules/`, `terraform-envs/`) with their own `CONTEXT.md` / `SESSION-LOG.md`, an active ticket scratchpad ([ACME-1234](examples/acme-platform/tickets/ACME-1234-fix-lb-routing.md)) showing branches/PRs across both repos, and an archived ticket ([ACME-1100](examples/acme-platform/tickets/archive/ACME-1100-add-vpc-module.md)). Best reference for ticket-driven multi-repo work *and* the multi-initiative pattern.

Read, don't copy.

---

## Conventions baseline

`CONVENTIONS.md` captures defaults that have held up across projects: Conventional Commits, single-line commit messages, merge-commit PR strategy, detailed PR test plans, CI-in-background. Read once, keep what fits, drop what doesn't. For work projects, vet against employer policy first.

The kit's own development follows these conventions, so the repo is a worked example of the conventions in action.

Where a convention touches orchestration — spawning sessions, watching CI, pushing, session end — the Claude desktop app has instructions of its own, and the more recent one tends to win silently. [docs/kit-vs-app-compatibility.md](docs/kit-vs-app-compatibility.md) lists every such kit rule and states which side wins; the decision is also written into the template it applies to, and `tests/kit_app_compatibility.bats` keeps the two in step. Re-check it after app updates ([#290](https://github.com/IamMrCupp/claude-project-kit/issues/290)).

### Commit-format enforcement hook (optional, recommended)

`scripts/install-hooks.sh --global` wires this hook and the branch-first hook into `~/.claude/settings.json` in one idempotent, backed-up step (`--dry-run` previews; `--clear-attribution` also hides Claude Code's own commit / PR attribution). `bootstrap.sh --trust-kit-paths` runs it with `--clear-attribution`. Claude Code's docs are explicit that CLAUDE.md and auto-memory are context, not enforced configuration — a `PreToolUse` hook is how a rule holds regardless ([#265](https://github.com/IamMrCupp/claude-project-kit/issues/265), [#299](https://github.com/IamMrCupp/claude-project-kit/issues/299)).


For the commit-format subset of `CONVENTIONS.md` (no `Co-Authored-By: Claude` trailers, no `--no-verify` / `--no-gpg-sign` / `commit.gpgsign=false` bypasses, no "Generated with Claude Code" / 🤖 markers), memory and prose are guidance — they're not always enough across long or fresh sessions. The kit ships `scripts/block-forbidden-commit-patterns.sh` as a Claude Code `PreToolUse` hook that **blocks** forbidden Bash commands at the harness level, before they reach your repo. The model sees the denial reason (which pattern matched + the canonical commit form) and corrects.

Opt-in, per machine: `scripts/install-scripts.sh --global` installs the script, then `scripts/install-hooks.sh --global` wires it into `~/.claude/settings.json` (the hand-merge snippet in [SETUP.md → Optional: commit-format enforcement hook](SETUP.md#optional-commit-format-enforcement-hook) is the fallback). The hook explicitly allows `gh issue|pr|release` write-subcommands so describing the rules in issue/PR bodies isn't a false positive. Closes #236 (the deferred Option C from #204).

### Post-merge writeback reminder hook (optional, recommended)

The kit's SESSION-LOG trigger is "a PR merged", not "the session is over" (#264) — but a trigger only a human remembers is the gap #263 documented. `scripts/kit-post-merge-writeback.sh` is a `PostToolUse` hook on `Bash` that recognises a successful `gh pr merge`, verifies the PR is `MERGED` via `gh pr view`, and — only in a kit-bootstrapped repo — puts a note next to the tool result: this PR, this moment, run `/session-handoff`. `--auto`, failed merges, unrelated commands, non-kit repos, and commands that merely *mention* `gh pr merge` (the PR is read from the invocation's own line and must have merged within the last 15 minutes) get nothing. `install-hooks.sh --global` wires it with the enforcement hooks.

### SessionStart auto-grounding hook (optional, recommended)

Grounding used to be manual — every session started with someone remembering to run `/session-start`, and the kit's lints only ran when a command invoked them. The kit ships `scripts/kit-session-start.sh` as a Claude Code `SessionStart` hook that injects a grounding block automatically at the start of every session in a kit-bootstrapped repo. Default output is a **≤25-line floor** — working-folder path, current phase/status, the newest `SESSION-LOG.md` entry, each `check-*` lint's verdict, and an open-PR summary (the class of fact that goes stale in `CONTEXT.md` between sessions) — ending in a pointer to `/session-start` for the full load. `CONTEXT.md` is **never inlined** in the floor (it runs ~32KB; this is a context tax paid by every session). Set `KIT_SESSION_FULL=1` to have the hook load the full `/session-start`-equivalent context every session instead.

Detection reuses the kit's own `kit-print-memory-pointer.sh` (worktree-aware), and the hook is **fail-open and silent** — a non-kit repo prints nothing and pays nothing (no git / gh / lint work runs until kit membership is confirmed), and `resume` sessions are skipped since their context is already present. Opt-in, per machine: `bootstrap.sh --trust-kit-paths` installs the script and registers the hook in `~/.claude/settings.json` (or wire it by hand — snippet in [SETUP.md → Optional: SessionStart auto-grounding hook](SETUP.md#optional-sessionstart-auto-grounding-hook)). A `SessionStart` *command* hook is not run through the Bash tool, so it needs no `permissions.allow` entry. Closes #266.

---

## Manual mode

Every step has a manual alternative — see [SETUP.md §Manual alternative](SETUP.md#manual-alternative). Useful when Bash isn't available, you're in a restricted environment, or you just want to see what bootstrap would do without running it.

---

## What the kit does NOT do

- **Doesn't modify your target repo.** Templates land in the working folder; memory lands in the harness path. Your repo stays clean.
- **Doesn't *silently* write to `~/.claude/settings.json`.** That file is global, cross-project, and per-user-per-machine; the kit doesn't sync it from the repo or mutate it without your explicit consent. **One opt-in exception**: `bootstrap.sh --trust-kit-paths` (or the interactive prompt during setup) makes three coordinated additions — appends the working-folder parent to `permissions.additionalDirectories` (silences read-prompts on `CONTEXT.md` / `SESSION-LOG.md`), appends `Bash(<absolute path to kit-print-memory-pointer.sh>)` to `permissions.allow` (silences the per-session prompt every kit slash command's precheck triggers; absolute path required because the matcher does not expand `~/` or `$HOME` — see [anthropics/claude-code#16800](https://github.com/anthropics/claude-code/issues/16800)), and registers `<absolute path to kit-session-start.sh>` as a `hooks.SessionStart` command hook (auto-grounds every session — see above). All three writes are idempotent (skip if already present), back up the existing settings.json to `settings.json.bak.<timestamp>` first, and honor `--dry-run`. The kit only touches those `permissions` fields and its own `SessionStart` entry; nothing else in the file is changed. The older `--trust-working-folder-root` flag stays as a deprecation alias with identical behavior. Manual hand-edit stays the alternative for users who'd rather curate the file themselves — see [SETUP.md §1](SETUP.md#1-pick-a-working-folder-location).
- **Doesn't create or manage `<repo>/.claude/settings.local.json`.** That file is written by Claude Code itself when you grant Bash / MCP / read-path permissions interactively; it is per-project and machine-specific. The kit doesn't create it, edit it, or have an opinion on its contents. **Recommend gitignoring it** — see [SETUP.md §1](SETUP.md#1-pick-a-working-folder-location) for the exact pattern. To graduate a frequently-used permission so it applies across every project, hand-edit `~/.claude/settings.json` (the global counterpart).
- **Doesn't make network calls.** No telemetry, no auto-update check, no remote dependencies at runtime.
- **Doesn't manage your tracker / CI structure.** The kit doesn't create tracker projects, workflows, sprint scaffolding, or CI pipelines — those stay user/PM-owned. (One opt-in carve-out: `bootstrap.sh --with-labels` creates a standard label scheme on a GitHub repo *you* own — off by default; see [Opt-in label scheme](#opt-in-label-scheme---with-labels).) Bootstrap-time tracker integration (`/pull-ticket`, `pull-ticket.sh`) is **one-way read** against *any* tracker — fetches summary / AC / status, never creates / edits / transitions / comments. *Work-time* issue creation for **user-owned** trackers is governed by the issue-first convention (Claude proposes the list, user confirms before bulk-create); externally-owned trackers stay read-only. See [ADR-0001 §D3](docs/adr/0001-multi-repo-folder-model.md) and `CONVENTIONS.md` → "Ticket-driven workflows".
- **Doesn't replace `CLAUDE.md`.** They're complementary — the kit handles cross-session state and preferences; `CLAUDE.md` handles in-repo guidance Claude reads automatically.
- **Doesn't auto-upgrade installed projects.** When the kit ships new templates, existing adopters apply changes manually with the diff in [CHANGELOG.md](CHANGELOG.md). Bootstrap is write-once by design.
