# Changelog

All notable changes to `claude-project-kit`. Format loosely follows [Keep a Changelog](https://keepachangelog.com/). Tagged releases are published on [GitHub Releases](https://github.com/IamMrCupp/claude-project-kit/releases); entries below include version tags where applicable.

See [Upgrading an existing project](SETUP.md#upgrading-an-existing-project) for the general migration pattern. Each entry below has a **For existing adopters** section with specifics for that release.

---

## [1.15.1](https://github.com/IamMrCupp/claude-project-kit/compare/v1.15.0...v1.15.1) (2026-12-29)


### Documentation

* **readme:** there are four starter agents ([9f7270e](https://github.com/IamMrCupp/claude-project-kit/commit/9f7270e5c14d2428dc63c0854c3a120ff1bd4dd3))
* **readme:** there are four starter agents ([506f301](https://github.com/IamMrCupp/claude-project-kit/commit/506f3011c10776a6e0df7cb434b098a9932106c8))

## [1.15.0](https://github.com/IamMrCupp/claude-project-kit/compare/v1.14.1...v1.15.0) (2026-12-24)


### Features

* **memory:** make /session-handoff the close for spawned sessions ([f2e9d49](https://github.com/IamMrCupp/claude-project-kit/commit/f2e9d490780776f7e49168f49c9a990e0e23a2f6))
* **memory:** make /session-handoff the close for spawned sessions ([841250e](https://github.com/IamMrCupp/claude-project-kit/commit/841250e0ddfb80736809027f05a56d04241b687c))

## [1.14.1](https://github.com/IamMrCupp/claude-project-kit/compare/v1.14.0...v1.14.1) (2026-12-21)


### Bug Fixes

* **hooks:** post-merge reminder reads the PR from the invocation line and requires a recent merge ([70c554d](https://github.com/IamMrCupp/claude-project-kit/commit/70c554dbf14a31d89dff857699fb1a7b9ca15235))
* **hooks:** post-merge reminder reads the PR from the invocation line and requires a recent merge ([2375506](https://github.com/IamMrCupp/claude-project-kit/commit/23755068af1cc42c09523330abd0c7d8a04b140e))

## [1.14.0](https://github.com/IamMrCupp/claude-project-kit/compare/v1.13.1...v1.14.0) (2026-12-21)


### Features

* **scripts:** check-all.sh runner, check-install-drift.sh lint with .kit-source stamp, kit-doctor agent ([4b5fbfd](https://github.com/IamMrCupp/claude-project-kit/commit/4b5fbfd83837fcfeb52e11b7afc26497096f185a))
* **scripts:** check-all.sh runner, check-install-drift.sh lint with .kit-source stamp, kit-doctor agent ([e5f8260](https://github.com/IamMrCupp/claude-project-kit/commit/e5f8260868c88ad7bb357f72258113f9a29d97de))

## [1.13.1](https://github.com/IamMrCupp/claude-project-kit/compare/v1.13.0...v1.13.1) (2026-12-21)


### Bug Fixes

* **scripts:** infer_memory_dir honours autoMemoryDirectory, CLAUDE_CONFIG_DIR and CLAUDE_CODE_PROJECT_DIR_NAME ([7008203](https://github.com/IamMrCupp/claude-project-kit/commit/7008203532b291397d113b297ab48be44a3a089e))
* **scripts:** infer_memory_dir honours autoMemoryDirectory, CLAUDE_CONFIG_DIR and CLAUDE_CODE_PROJECT_DIR_NAME ([417a2dd](https://github.com/IamMrCupp/claude-project-kit/commit/417a2dd55ada8e6fe5cdd5a4de6771868a71485e))

## [1.13.0](https://github.com/IamMrCupp/claude-project-kit/compare/v1.12.0...v1.13.0) (2026-12-21)


### Features

* **hooks:** branch-first hook also blocks edits on a stale post-merge branch ([e373620](https://github.com/IamMrCupp/claude-project-kit/commit/e3736204278e7cf1ce4ea18f22093006e247bb42))

## [1.12.0](https://github.com/IamMrCupp/claude-project-kit/compare/v1.11.0...v1.12.0) (2026-12-21)


### Features

* **scripts:** check-log-gap.sh flags a SESSION-LOG that has fallen behind the default branch ([b042411](https://github.com/IamMrCupp/claude-project-kit/commit/b042411185b706d310ea50f5a250c64249ff2dc2))
* **scripts:** check-log-gap.sh flags a SESSION-LOG that has fallen behind the default branch ([d06526c](https://github.com/IamMrCupp/claude-project-kit/commit/d06526c29a6732671cbbb27e22d5ce42b3cb82c7))

## [1.11.0](https://github.com/IamMrCupp/claude-project-kit/compare/v1.10.1...v1.11.0) (2026-12-21)


### Features

* **hooks:** kit-post-merge-writeback.sh fires the SESSION-LOG reminder after a verified gh pr merge ([c4706e0](https://github.com/IamMrCupp/claude-project-kit/commit/c4706e0cb56a4f34406d6d6201e3b9055fd71eb5))
* **hooks:** kit-post-merge-writeback.sh fires the SESSION-LOG reminder after a verified gh pr merge ([6eaee0c](https://github.com/IamMrCupp/claude-project-kit/commit/6eaee0cce01ffa55b1cc352d462012cc6be6a272))

## [1.10.1](https://github.com/IamMrCupp/claude-project-kit/compare/v1.10.0...v1.10.1) (2026-12-21)


### Bug Fixes

* **bootstrap:** tracker default comes from the origin remote on both prompt and flag paths ([791d8c5](https://github.com/IamMrCupp/claude-project-kit/commit/791d8c5fa5468f79dd7295010f4d7242e582867c))

## [1.10.0](https://github.com/IamMrCupp/claude-project-kit/compare/v1.9.0...v1.10.0) (2026-12-21)


### Features

* **scripts:** sync-memory refreshes unedited kit copies and keeps MEMORY.md index lines in step ([e035a11](https://github.com/IamMrCupp/claude-project-kit/commit/e035a118e9ae3e05938904b8e75fd0b339cc6f00))
* **scripts:** sync-memory refreshes unedited kit copies and keeps MEMORY.md index lines in step ([c369bd6](https://github.com/IamMrCupp/claude-project-kit/commit/c369bd6eed43d630fded44f267e133ffe988f532))

## [1.9.0](https://github.com/IamMrCupp/claude-project-kit/compare/v1.8.0...v1.9.0) (2026-12-21)


### Features

* keep binding rules working now that Claude Code treats auto-memory as notes ([75990e3](https://github.com/IamMrCupp/claude-project-kit/commit/75990e3b38c480e729a919c66bcfc287d560d745))


### Bug Fixes

* **scripts:** install-hooks writes through a symlinked settings.json ([00b2a05](https://github.com/IamMrCupp/claude-project-kit/commit/00b2a05f26cb5f82a4b5c22434d1d9fa187c87e6))
* **scripts:** sync-rules refuses a half-marked block, keys memory like bootstrap, excludes CLAUDE.local.md locally ([3170e86](https://github.com/IamMrCupp/claude-project-kit/commit/3170e86d0968bc93ec4d887771716f09af13484a))

## [1.8.0](https://github.com/IamMrCupp/claude-project-kit/compare/v1.7.1...v1.8.0) (2026-12-21)


### Features

* **memory:** /session-end is the close for briefed sessions ([#288](https://github.com/IamMrCupp/claude-project-kit/issues/288)) ([017bcfa](https://github.com/IamMrCupp/claude-project-kit/commit/017bcfa58c7e03ca2b81e51af49c79e2bcf8ad5b))
* **memory:** feedback_keep_rolling — scope line for autonomy memories ([#289](https://github.com/IamMrCupp/claude-project-kit/issues/289)) ([54f4b02](https://github.com/IamMrCupp/claude-project-kit/commit/54f4b02829c809aa233bc246d931e655073559a6))
* **memory:** feedback_session_scope — a spawned session's scope is its brief ([#286](https://github.com/IamMrCupp/claude-project-kit/issues/286)) ([e4a76c2](https://github.com/IamMrCupp/claude-project-kit/commit/e4a76c2201005e955bca9721f6c05b4bafc35050))
* **memory:** keep-rolling scope guidance + check-autonomy-scope.sh lint ([#289](https://github.com/IamMrCupp/claude-project-kit/issues/289)) ([7a100ee](https://github.com/IamMrCupp/claude-project-kit/commit/7a100eebc54ce6ce46d1e4d512998306efaf82ff))
* **memory:** spawned-session contract — scope block, start_session chip rule, /session-end close ([#285](https://github.com/IamMrCupp/claude-project-kit/issues/285) [#286](https://github.com/IamMrCupp/claude-project-kit/issues/286) [#288](https://github.com/IamMrCupp/claude-project-kit/issues/288)) ([d623575](https://github.com/IamMrCupp/claude-project-kit/commit/d623575c8447b597c41cffb5c15cb3c03068ab9b))
* **scripts:** check-autonomy-scope.sh flags autonomy memories without a scope line ([#289](https://github.com/IamMrCupp/claude-project-kit/issues/289)) ([53d389e](https://github.com/IamMrCupp/claude-project-kit/commit/53d389e27cbe228e2b375a4bc0b3ccecac13b6a3))


### Bug Fixes

* **hooks:** SessionStart banner keeps briefs and working rules binding ([#287](https://github.com/IamMrCupp/claude-project-kit/issues/287)) ([cbd82a0](https://github.com/IamMrCupp/claude-project-kit/commit/cbd82a02f2801230d3d5921290b98f3427b97090))
* **hooks:** SessionStart banner keeps briefs and working rules binding ([#287](https://github.com/IamMrCupp/claude-project-kit/issues/287)) ([8b45623](https://github.com/IamMrCupp/claude-project-kit/commit/8b456238d7bcc1d3dd9bb8fc223db8af42bb1826))
* **memory:** rewrite the chip rule for start_session with the scope block ([#285](https://github.com/IamMrCupp/claude-project-kit/issues/285)) ([cf9e9c3](https://github.com/IamMrCupp/claude-project-kit/commit/cf9e9c377796082a060ea626d7b41e768e1e1325))


### Documentation

* **memory:** kit-vs-app orchestration compatibility list with per-template decisions ([#290](https://github.com/IamMrCupp/claude-project-kit/issues/290)) ([f079dd4](https://github.com/IamMrCupp/claude-project-kit/commit/f079dd4fbefefeb0f29a8691e134d742ecf0f878))
* **memory:** kit-vs-app orchestration compatibility list with per-template decisions ([#290](https://github.com/IamMrCupp/claude-project-kit/issues/290)) ([6041e25](https://github.com/IamMrCupp/claude-project-kit/commit/6041e25f279e68f945ccdf2bf346846a8fee0976))


### CI

* **release:** release PR merges itself — automerge workflow plus a no-PAT fallback ([d9a5bf8](https://github.com/IamMrCupp/claude-project-kit/commit/d9a5bf8578d242ebe4994776fbfd90fde28a4a15))
* **release:** release PR merges itself — automerge workflow plus a no-PAT fallback ([3f35f75](https://github.com/IamMrCupp/claude-project-kit/commit/3f35f757a8c09fac3610f1f3fca2c32356f7c38a))

## [1.7.1](https://github.com/IamMrCupp/claude-project-kit/compare/v1.7.0...v1.7.1) (2026-11-12)


### CI

* **bats:** run the suite on every path the tests read ([04f544c](https://github.com/IamMrCupp/claude-project-kit/commit/04f544c792ae8c6930ac45aa1630a2be5c9f40f7))
* **bats:** run the suite on every path the tests read ([#282](https://github.com/IamMrCupp/claude-project-kit/issues/282)) ([a152492](https://github.com/IamMrCupp/claude-project-kit/commit/a1524927be791644a951f7a9732f19fc2fe1bf71))

## [1.7.0](https://github.com/IamMrCupp/claude-project-kit/compare/v1.6.0...v1.7.0) (2026-11-07)


### Features

* **hooks:** add SessionStart auto-grounding hook with capped floor and opt-in full load ([#266](https://github.com/IamMrCupp/claude-project-kit/issues/266)) ([38f5f0e](https://github.com/IamMrCupp/claude-project-kit/commit/38f5f0ea8805164aa802ce3534da37e899238694))
* **hooks:** SessionStart auto-grounding hook for kit-bootstrapped repos ([bc5e56c](https://github.com/IamMrCupp/claude-project-kit/commit/bc5e56c2f3ad61e8cbd88a00fb370eb0d6a51b0d))
* **memory-templates:** add feedback_chips_use_the_kit starter ([9d28ac2](https://github.com/IamMrCupp/claude-project-kit/commit/9d28ac2a6fd2012e7e727355d541a7cf5823990e))
* **memory-templates:** add feedback_chips_use_the_kit starter ([#276](https://github.com/IamMrCupp/claude-project-kit/issues/276)) ([9d1845d](https://github.com/IamMrCupp/claude-project-kit/commit/9d1845dae8513b2d931a5a0eaac95443c18125e2))


### Documentation

* **hooks:** document the SessionStart auto-grounding hook and --trust-kit-paths hook registration ([#266](https://github.com/IamMrCupp/claude-project-kit/issues/266)) ([f463d2c](https://github.com/IamMrCupp/claude-project-kit/commit/f463d2c2e0473f4c8a4f1455f5b0c38c9a5d7a4b))
* sync memory example and tests README with what ships ([51cc815](https://github.com/IamMrCupp/claude-project-kit/commit/51cc815c646016d6b58aefbcf7dee6b9b24e0d45))
* sync memory example and tests README with what ships ([#278](https://github.com/IamMrCupp/claude-project-kit/issues/278)) ([13f906a](https://github.com/IamMrCupp/claude-project-kit/commit/13f906a2499612e1bd7af03bc6f81330eb58addd))


### Tests

* **hooks:** cover the SessionStart hook, its install, and idempotent bootstrap registration ([#266](https://github.com/IamMrCupp/claude-project-kit/issues/266)) ([ee13e86](https://github.com/IamMrCupp/claude-project-kit/commit/ee13e862c4d7f49849979c273ec4c1b4f1b7e1bc))

## [1.6.0](https://github.com/IamMrCupp/claude-project-kit/compare/v1.5.1...v1.6.0) (2026-08-18)


### Features

* **commands:** run the convention-drift lint as /session-verify Step 5 ([#258](https://github.com/IamMrCupp/claude-project-kit/issues/258)) ([e107dbe](https://github.com/IamMrCupp/claude-project-kit/commit/e107dbec9c80788ddadd65629ee992ef93cf4687))
* **scripts:** add check-convention-drift.sh lint for CONTEXT vs memory ([#258](https://github.com/IamMrCupp/claude-project-kit/issues/258)) ([6618ceb](https://github.com/IamMrCupp/claude-project-kit/commit/6618ceb5f358597a62aa33173907c9a3d0b9738f))
* **scripts:** convention-drift lint for CONTEXT.md vs auto-memory ([#258](https://github.com/IamMrCupp/claude-project-kit/issues/258)) ([a08cd30](https://github.com/IamMrCupp/claude-project-kit/commit/a08cd3005f92f013b259a8305f99e057d6fd2656))


### Documentation

* **context:** single-source mutable conventions in auto-memory ([#258](https://github.com/IamMrCupp/claude-project-kit/issues/258)) ([31e3cd9](https://github.com/IamMrCupp/claude-project-kit/commit/31e3cd9fec18d974e0b5b2f265351fa3269ab06b))
* **context:** single-source mutable conventions in auto-memory ([#258](https://github.com/IamMrCupp/claude-project-kit/issues/258)) ([9358323](https://github.com/IamMrCupp/claude-project-kit/commit/93583231778f7ecad3e69d2711ce7ac21756322e))
* **conventions:** require branching from an up-to-date default branch ([ce2f6e2](https://github.com/IamMrCupp/claude-project-kit/commit/ce2f6e2cfea019f034361800953f6fa49b6ea57d))
* **conventions:** require branching from an up-to-date default branch ([83f9818](https://github.com/IamMrCupp/claude-project-kit/commit/83f98187508fb0bc4f6373a6495c4aa7e9b0d355))
* **setup:** document the convention-drift check and optional git hook ([#258](https://github.com/IamMrCupp/claude-project-kit/issues/258)) ([e8fdb25](https://github.com/IamMrCupp/claude-project-kit/commit/e8fdb2503769f5bb64eeed9f974071fa87ec002d))
* trigger SESSION-LOG entry on PR merge, not session end ([fb7f824](https://github.com/IamMrCupp/claude-project-kit/commit/fb7f824b9bf409817ab6c4272b8265c4c93fbc02))
* trigger SESSION-LOG entry on PR merge, not session end ([#263](https://github.com/IamMrCupp/claude-project-kit/issues/263)) ([8f0700a](https://github.com/IamMrCupp/claude-project-kit/commit/8f0700a61409a49fe6ba3cccb7cbf9557697c7bb))

## [1.5.1](https://github.com/IamMrCupp/claude-project-kit/compare/v1.5.0...v1.5.1) (2026-05-29)


### Bug Fixes

* **infer:** match and expand ~/-prefixed pointers in infer_working_folder ([#251](https://github.com/IamMrCupp/claude-project-kit/issues/251)) ([ab4c773](https://github.com/IamMrCupp/claude-project-kit/commit/ab4c773df3f60713ba20222abd7029e24408cefc))
* **infer:** match and expand ~/-prefixed pointers in infer_working_folder ([#251](https://github.com/IamMrCupp/claude-project-kit/issues/251)) ([a0bba1d](https://github.com/IamMrCupp/claude-project-kit/commit/a0bba1ddf649768e2c1caca29c69a6fb23cbe498))

## [1.5.0](https://github.com/IamMrCupp/claude-project-kit/compare/v1.4.0...v1.5.0) (2026-05-29)


### Features

* **hooks:** block edits to tracked files on protected branches ([#248](https://github.com/IamMrCupp/claude-project-kit/issues/248)) ([74a6812](https://github.com/IamMrCupp/claude-project-kit/commit/74a6812766f86ee443bcef84dbf361e4dc09613f))
* **hooks:** block edits to tracked files on protected branches ([#248](https://github.com/IamMrCupp/claude-project-kit/issues/248)) ([98cea57](https://github.com/IamMrCupp/claude-project-kit/commit/98cea57adf8171020762f1041626b0ca4b42808f))

## [1.4.0](https://github.com/IamMrCupp/claude-project-kit/compare/v1.3.0...v1.4.0) (2026-05-29)


### Features

* **convert-to-shared:** warn about relative ../ links in moved working folder ([#245](https://github.com/IamMrCupp/claude-project-kit/issues/245)) ([1f4780f](https://github.com/IamMrCupp/claude-project-kit/commit/1f4780fe62ea716a7b6fb71b187512b6a983d2e8))
* **convert-to-shared:** warn about relative ../ links in moved working folder ([#245](https://github.com/IamMrCupp/claude-project-kit/issues/245)) ([6e019ce](https://github.com/IamMrCupp/claude-project-kit/commit/6e019ce513267696b75c996afce89122c584fed5))


### Bug Fixes

* **convert-to-shared:** seed TODO placeholder in appended bullet ([#243](https://github.com/IamMrCupp/claude-project-kit/issues/243)) ([8485cb3](https://github.com/IamMrCupp/claude-project-kit/commit/8485cb3f703b2a092284e76cb539482ab46734ce))
* **convert-to-shared:** seed TODO placeholder in appended bullet ([#243](https://github.com/IamMrCupp/claude-project-kit/issues/243)) ([1a551f8](https://github.com/IamMrCupp/claude-project-kit/commit/1a551f844f566549545e366a4ceaefd86795aa53))

## [1.3.0](https://github.com/IamMrCupp/claude-project-kit/compare/v1.2.0...v1.3.0) (2026-05-28)


### Features

* **bootstrap:** --shared and --reference flags for shared repos (PR A of [#199](https://github.com/IamMrCupp/claude-project-kit/issues/199)) ([d69e437](https://github.com/IamMrCupp/claude-project-kit/commit/d69e4371f33405763e922342bbaa2af2cf3828ba))
* **bootstrap:** --shared and --reference flags for shared repos across workspaces ([#199](https://github.com/IamMrCupp/claude-project-kit/issues/199) PR A) ([229907b](https://github.com/IamMrCupp/claude-project-kit/commit/229907ba4ef8eee56ab25b319af477f4a8ca834f))
* **scripts:** convert-to-shared.sh migration helper ([#199](https://github.com/IamMrCupp/claude-project-kit/issues/199) PR B) ([efcc53e](https://github.com/IamMrCupp/claude-project-kit/commit/efcc53ecb8a3782f160bd0f6e874a610915cca96))
* **scripts:** convert-to-shared.sh migration helper (PR B of [#199](https://github.com/IamMrCupp/claude-project-kit/issues/199)) ([53d623c](https://github.com/IamMrCupp/claude-project-kit/commit/53d623c4376a6c8067228c0570eecf6917bd217c))
* **session-start:** shared-repo surfacing + ADR-0003 (PR C of [#199](https://github.com/IamMrCupp/claude-project-kit/issues/199)) ([958b635](https://github.com/IamMrCupp/claude-project-kit/commit/958b63577e4f24f605a9b5bd4193b9371f410291))
* **session-start:** surface Referenced by for shared repos + ADR-0003 (closes [#199](https://github.com/IamMrCupp/claude-project-kit/issues/199)) ([5115793](https://github.com/IamMrCupp/claude-project-kit/commit/5115793efbb87621ed82c1ff97ff830d240e27fc))

## [1.2.0](https://github.com/IamMrCupp/claude-project-kit/compare/v1.1.0...v1.2.0) (2026-05-28)


### Features

* **hooks:** commit-format enforcement hook ([#204](https://github.com/IamMrCupp/claude-project-kit/issues/204) Option C) ([cfe3111](https://github.com/IamMrCupp/claude-project-kit/commit/cfe31113eb565bd1aa5926e01f2f69332ea5cebe))
* **hooks:** ship commit-format enforcement hook (closes [#236](https://github.com/IamMrCupp/claude-project-kit/issues/236)) ([c91ec41](https://github.com/IamMrCupp/claude-project-kit/commit/c91ec418f37fc428a7229a034f69d7d837e65a98))

## [1.1.0](https://github.com/IamMrCupp/claude-project-kit/compare/v1.0.0...v1.1.0) (2026-05-27)


### Features

* add ticket archival helper — /archive-ticket + archive-ticket.sh (closes [#134](https://github.com/IamMrCupp/claude-project-kit/issues/134)) ([7d81462](https://github.com/IamMrCupp/claude-project-kit/commit/7d8146204e062fc3a3599ce96b8e3e8c73e9aea9))
* **bootstrap:** add opt-in --with-labels triage scheme, relax label stance (closes [#58](https://github.com/IamMrCupp/claude-project-kit/issues/58)) ([1f621f2](https://github.com/IamMrCupp/claude-project-kit/commit/1f621f25eada359675c36094a3fcca39e5060535))
* **bootstrap:** opt-in --with-labels triage scheme ([596e9c3](https://github.com/IamMrCupp/claude-project-kit/commit/596e9c31e631448a7aaccaf36a56e8fa5ed7f490))
* document subagent fan-out pattern + ship research-question agent (closes [#62](https://github.com/IamMrCupp/claude-project-kit/issues/62)) ([e4ecb82](https://github.com/IamMrCupp/claude-project-kit/commit/e4ecb82f1f41c67b52a9ccf992f91badf4303f00))
* encourage test-first workflow where the code shape fits ([fbd5bab](https://github.com/IamMrCupp/claude-project-kit/commit/fbd5bab5583870d1be30e52de8f029372dbedbdb))
* encourage test-first workflow where the code shape fits (closes [#63](https://github.com/IamMrCupp/claude-project-kit/issues/63)) ([a3a72f6](https://github.com/IamMrCupp/claude-project-kit/commit/a3a72f616d2e5eb4284d0828785594503d002c57))
* subagent fan-out pattern + research-question agent ([426cc27](https://github.com/IamMrCupp/claude-project-kit/commit/426cc2743f01c258760ced37ac2a3b7633414854))
* ticket archival helper — /archive-ticket + archive-ticket.sh ([8f80eab](https://github.com/IamMrCupp/claude-project-kit/commit/8f80eab5a31083875255304ea50ff1d48b18a4a1))


### Documentation

* **bootstrap:** correct header constraint comment for --with-labels exception ([87e6c40](https://github.com/IamMrCupp/claude-project-kit/commit/87e6c4024ca646f44d0dabfe53eea822449d917a))
* **context:** free-tier branch-protection limits + two-tier issue tracking ([bb7d9ba](https://github.com/IamMrCupp/claude-project-kit/commit/bb7d9ba961ab653efcbce12b349077f2a382a136))
* **context:** note free-tier branch-protection limits + two-tier issue tracking (closes [#64](https://github.com/IamMrCupp/claude-project-kit/issues/64), closes [#57](https://github.com/IamMrCupp/claude-project-kit/issues/57)) ([6963b8a](https://github.com/IamMrCupp/claude-project-kit/commit/6963b8a50bb19cb8d8b388e328ce1ef861b86923))
* **seed-prompt:** add GitHub Projects decision prompt ([a2ccafe](https://github.com/IamMrCupp/claude-project-kit/commit/a2ccafe19b80216609f39c8a2e83fc765e7444ec))
* **seed-prompt:** add GitHub Projects decision prompt (closes [#59](https://github.com/IamMrCupp/claude-project-kit/issues/59)) ([580b96d](https://github.com/IamMrCupp/claude-project-kit/commit/580b96d60b5e62918b4e72003926c2b9816c479f))
* **seed-prompt:** surface IaC state/secrets/migration decisions ([3e71c29](https://github.com/IamMrCupp/claude-project-kit/commit/3e71c29ee8118990de0590ac77579a5509313dfc))
* **seed-prompt:** surface IaC state/secrets/migration decisions (closes [#60](https://github.com/IamMrCupp/claude-project-kit/issues/60)) ([f583acc](https://github.com/IamMrCupp/claude-project-kit/commit/f583acc4f46d96bfcf361dddbc874d97f14ba5c4))

## [1.0.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.41.0...v1.0.0) (2026-05-27)


### Features

* **sync-memory:** report kit-template drift without overwriting ([5e56557](https://github.com/IamMrCupp/claude-project-kit/commit/5e56557a1a90c0475c8ecece091bbe7e5869562f))
* **sync-memory:** report kit-template drift without overwriting (closes [#221](https://github.com/IamMrCupp/claude-project-kit/issues/221)) ([32c72df](https://github.com/IamMrCupp/claude-project-kit/commit/32c72df2cbe055324183af281c2003a6d52b682b))


### Bug Fixes

* surface no-work-on-main rule in memory + slash commands (closes [#204](https://github.com/IamMrCupp/claude-project-kit/issues/204)) ([8e27ac1](https://github.com/IamMrCupp/claude-project-kit/commit/8e27ac1d21cb580b792093369e70f51300a24159))
* surface no-work-on-main rule so fresh sessions don't edit main ([d36adea](https://github.com/IamMrCupp/claude-project-kit/commit/d36adeaba6ff33b32879b17674909156594e675a))


### Documentation

* add STABILITY.md and switch to post-1.0 semver (closes [#157](https://github.com/IamMrCupp/claude-project-kit/issues/157)) ([f062294](https://github.com/IamMrCupp/claude-project-kit/commit/f0622942df46ed91413a7ba78d2c99f3830a1efa))
* **issue-templates:** align labels with type:* family ([e232228](https://github.com/IamMrCupp/claude-project-kit/commit/e232228747012f3817a9adf222b1719be506ebac))
* **issue-templates:** align labels with type:* family (closes [#216](https://github.com/IamMrCupp/claude-project-kit/issues/216)) ([84e318d](https://github.com/IamMrCupp/claude-project-kit/commit/84e318dff1dcf22ba43d2c933ba1e6fefbc90e14))


### Chores

* release 1.0.0 ([5076bf1](https://github.com/IamMrCupp/claude-project-kit/commit/5076bf14145a5a66b9c9fdc2140abce8b0268e5b))

## [0.41.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.40.2...v0.41.0) (2026-05-17)


### Features

* **precheck:** extract precheck bash into helper script for allowlisting ([3835226](https://github.com/IamMrCupp/claude-project-kit/commit/3835226b50d1e36ee728d1ac86f85cb86f0196ab))
* **precheck:** extract precheck bash into helper script for allowlisting (closes [#218](https://github.com/IamMrCupp/claude-project-kit/issues/218)) ([18d3bd8](https://github.com/IamMrCupp/claude-project-kit/commit/18d3bd818fa9da8ae0bb147e35bd939b7513b808))

## [0.40.2](https://github.com/IamMrCupp/claude-project-kit/compare/v0.40.1...v0.40.2) (2026-05-15)


### Documentation

* add discussion issue template ([76f793b](https://github.com/IamMrCupp/claude-project-kit/commit/76f793be0c510edb63396e390f213045e96cbd06))
* add discussion issue template + point CONTRIBUTING at it ([73ef673](https://github.com/IamMrCupp/claude-project-kit/commit/73ef673eb6c2102273944eead8a5a61434bb14a1))
* **contributing:** point open-ended questions at the new discussion template ([700f677](https://github.com/IamMrCupp/claude-project-kit/commit/700f677ca13177046e0a461e16a0b35aca046992))

## [0.40.1](https://github.com/IamMrCupp/claude-project-kit/compare/v0.40.0...v0.40.1) (2026-05-06)


### Bug Fixes

* **precheck:** walk up from worktree to parent repo before sanitizing path ([3a8891f](https://github.com/IamMrCupp/claude-project-kit/commit/3a8891f7a5390b439b77e60525486ba24050bdbe))
* **precheck:** walk up from worktree to parent repo before sanitizing path (closes [#210](https://github.com/IamMrCupp/claude-project-kit/issues/210)) ([a665a4a](https://github.com/IamMrCupp/claude-project-kit/commit/a665a4a0ad20412a903289bf38f1ce6bcc169253))

## [0.40.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.39.2...v0.40.0) (2026-05-06)


### Features

* **commands:** add /session-verify for post-session-start verification ([ff1cdfd](https://github.com/IamMrCupp/claude-project-kit/commit/ff1cdfdfb40f15395a9cb10f92d991164374c7c1))
* **commands:** add /session-verify for post-session-start verification (closes [#207](https://github.com/IamMrCupp/claude-project-kit/issues/207)) ([c0cb910](https://github.com/IamMrCupp/claude-project-kit/commit/c0cb91046ba60c081e0f159f39135917fbac15a4))

## [0.39.2](https://github.com/IamMrCupp/claude-project-kit/compare/v0.39.1...v0.39.2) (2026-05-06)


### Bug Fixes

* **memory:** sanitize dots in auto-memory path key (closes [#205](https://github.com/IamMrCupp/claude-project-kit/issues/205)) ([90fee35](https://github.com/IamMrCupp/claude-project-kit/commit/90fee35f95b3aa64dd373dfae86ed4f8be2327e9))
* **memory:** sanitize dots in auto-memory path key (closes [#205](https://github.com/IamMrCupp/claude-project-kit/issues/205)) ([5c70682](https://github.com/IamMrCupp/claude-project-kit/commit/5c70682d43e97435316fe9bbc6c1c7169af95f9c))


### Documentation

* **demo:** document GIF to MP4 conversion for social posts ([88c27e0](https://github.com/IamMrCupp/claude-project-kit/commit/88c27e053865356e4a61109626c64194d59c5985))
* **demo:** document GIF to MP4 conversion for social posts ([49d0a03](https://github.com/IamMrCupp/claude-project-kit/commit/49d0a03d9f397303dab719428fdd608e2d334c8b))

## [0.39.1](https://github.com/IamMrCupp/claude-project-kit/compare/v0.39.0...v0.39.1) (2026-05-05)


### Documentation

* **setup:** document shared-repos-across-workspaces workaround (refs [#199](https://github.com/IamMrCupp/claude-project-kit/issues/199)) ([267232d](https://github.com/IamMrCupp/claude-project-kit/commit/267232d6059f235fe956a7941c9c7a8426669c1a))
* **setup:** document shared-repos-across-workspaces workaround pattern (refs [#199](https://github.com/IamMrCupp/claude-project-kit/issues/199)) ([0f87823](https://github.com/IamMrCupp/claude-project-kit/commit/0f87823b695f23d37743195fbe574be28f8cd52d))

## [0.39.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.38.4...v0.39.0) (2026-05-05)


### Features

* **bootstrap:** manage adopter .gitignore with --no-gitignore opt-out ([79be513](https://github.com/IamMrCupp/claude-project-kit/commit/79be513aa3527e822b5dea7b30fba25ade3a7372))
* **bootstrap:** manage adopter .gitignore with --no-gitignore opt-out ([eba6774](https://github.com/IamMrCupp/claude-project-kit/commit/eba6774d41537b1a41c243d75704deed553a7b91))


### Documentation

* cover bootstrap .gitignore management in README, SETUP, FEATURES ([20e6889](https://github.com/IamMrCupp/claude-project-kit/commit/20e68895b7c344677026134de6589813c0428cd9))

## [0.38.4](https://github.com/IamMrCupp/claude-project-kit/compare/v0.38.3...v0.38.4) (2026-05-05)


### Bug Fixes

* **memory:** flag override-authoritative rules in MEMORY.md index ([7f61714](https://github.com/IamMrCupp/claude-project-kit/commit/7f617149b8cb3a80434d343461772e75360ea824))
* **memory:** flag override-authoritative rules in MEMORY.md index ([bd51a8f](https://github.com/IamMrCupp/claude-project-kit/commit/bd51a8f18a0a77b81789dbeba2016be94d4b034c))

## [0.38.3](https://github.com/IamMrCupp/claude-project-kit/compare/v0.38.2...v0.38.3) (2026-05-04)


### Bug Fixes

* **commands:** resolve absolute path via Bash before Read ([44a61d4](https://github.com/IamMrCupp/claude-project-kit/commit/44a61d462aaedc18d45b24e948aa7b32147d29f3))
* **commands:** resolve absolute path via Bash before Read ([01fbf02](https://github.com/IamMrCupp/claude-project-kit/commit/01fbf02e5f2d8ff99576a8bdb28dbcbd3fc51f29))

## [0.38.2](https://github.com/IamMrCupp/claude-project-kit/compare/v0.38.1...v0.38.2) (2026-05-04)


### Bug Fixes

* **commands:** rewrite precheck to read pointer file directly ([d02a887](https://github.com/IamMrCupp/claude-project-kit/commit/d02a88750415e2edad1b6006cc5c195be32d9a37))
* **commands:** rewrite precheck to read pointer file directly ([b1744ae](https://github.com/IamMrCupp/claude-project-kit/commit/b1744aeaea5b68e30eb1fffadb71a7ce7c628b7e))

## [0.38.1](https://github.com/IamMrCupp/claude-project-kit/compare/v0.38.0...v0.38.1) (2026-05-04)


### Bug Fixes

* **bootstrap:** stamp working-folder path into MEMORY.md index line ([df57be5](https://github.com/IamMrCupp/claude-project-kit/commit/df57be5d848c4f3f783cec93267025e68d9c625b))
* **bootstrap:** stamp working-folder path into MEMORY.md index line ([2498002](https://github.com/IamMrCupp/claude-project-kit/commit/2498002e9f963bf8ad1dbc1065febd349d2503da))

## [0.38.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.37.1...v0.38.0) (2026-05-04)


### Features

* **conventions:** add issue-first sub-section for user-owned trackers ([83208f2](https://github.com/IamMrCupp/claude-project-kit/commit/83208f27be9db6134010285a1f0e1a4788144061))
* issue-first defaults when you own the tracker ([f1131d7](https://github.com/IamMrCupp/claude-project-kit/commit/f1131d7cd493eabc8f5eeb2ed88ba2a7064c7fe3))
* **memory:** graduate personally-owned tracker carve-out to issue-first default ([db604aa](https://github.com/IamMrCupp/claude-project-kit/commit/db604aa019873348d0213ba1755b40b48684d02e))
* **templates:** add Tracker authority field and Issue: per checklist item ([5130c3f](https://github.com/IamMrCupp/claude-project-kit/commit/5130c3f36c851879e530986b05a90be40bef4c2c))


### Documentation

* **prompts:** add Prompt 12 — carve a phase checklist into issues ([99e9f11](https://github.com/IamMrCupp/claude-project-kit/commit/99e9f11545854967d018554ed4efb5e6f1de760d))
* surface issue-first defaults in FEATURES and SETUP ([fe9fb94](https://github.com/IamMrCupp/claude-project-kit/commit/fe9fb945cf5b614699503fc85a3ca66c2f6acf25))


### Tests

* cover issue-first defaults across kit surfaces ([f645d14](https://github.com/IamMrCupp/claude-project-kit/commit/f645d144bcbf9f0e93c9741a83c92e7095f4dd4b))

## [0.37.1](https://github.com/IamMrCupp/claude-project-kit/compare/v0.37.0...v0.37.1) (2026-05-03)


### Documentation

* **adr:** ADR-0002 multi-initiative workspace tracking (PR C of [#133](https://github.com/IamMrCupp/claude-project-kit/issues/133)) ([1ea78e3](https://github.com/IamMrCupp/claude-project-kit/commit/1ea78e35009fcaf28af40acb04aa0830ed314f68))
* **adr:** record multi-initiative workspace tracking design ([#133](https://github.com/IamMrCupp/claude-project-kit/issues/133)) ([f8a4008](https://github.com/IamMrCupp/claude-project-kit/commit/f8a40089c0e84ab7e2a8b3d158d56ac7d05830dc))

## [0.37.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.36.0...v0.37.0) (2026-05-03)


### Features

* **examples:** multi-initiative workspace exemplar in acme-platform (PR B of [#133](https://github.com/IamMrCupp/claude-project-kit/issues/133)) ([727d7c6](https://github.com/IamMrCupp/claude-project-kit/commit/727d7c684bfe3f5f74dec3faa0098bc8b2cc783a))
* **examples:** turn acme-platform into a multi-initiative workspace exemplar ([#133](https://github.com/IamMrCupp/claude-project-kit/issues/133)) ([f85c369](https://github.com/IamMrCupp/claude-project-kit/commit/f85c36953cc498e6f76b0dad6e14c19f2c159530))


### Documentation

* surface acme-platform's multi-initiative shape in README + FEATURES ([#133](https://github.com/IamMrCupp/claude-project-kit/issues/133)) ([da9dcb1](https://github.com/IamMrCupp/claude-project-kit/commit/da9dcb194a7627b4ebd16ea9631dd65a976fb614))

## [0.36.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.35.0...v0.36.0) (2026-05-03)


### Features

* **bootstrap:** copy workspace-phase-N-checklist.md on workspace creation ([#133](https://github.com/IamMrCupp/claude-project-kit/issues/133)) ([94a1a82](https://github.com/IamMrCupp/claude-project-kit/commit/94a1a821ea4d5a96753ec7291a2f0df5d9fa46e2))
* **commands:** /session-start loads workspace-phase-N-checklist.md ([#133](https://github.com/IamMrCupp/claude-project-kit/issues/133)) ([cf27a52](https://github.com/IamMrCupp/claude-project-kit/commit/cf27a523571c5c8c09681027b357c7a8dcff2a65))
* **workspace:** add workspace-phase-N-checklist.md template ([#133](https://github.com/IamMrCupp/claude-project-kit/issues/133)) ([ec08881](https://github.com/IamMrCupp/claude-project-kit/commit/ec08881b330a67f34f7bfe7319c1d1738817671d))
* **workspace:** workspace-phase-N-checklist.md + long-running workspace docs (PR A of [#133](https://github.com/IamMrCupp/claude-project-kit/issues/133)) ([880277d](https://github.com/IamMrCupp/claude-project-kit/commit/880277d674fd0a4da7f8e671e676f4e83b8fb261))


### Documentation

* long-running workspace layout in SETUP + Prompt 11 in PROMPTS ([#133](https://github.com/IamMrCupp/claude-project-kit/issues/133)) ([aaefb12](https://github.com/IamMrCupp/claude-project-kit/commit/aaefb12c91c810f4eeb22c8a0dac31aaa02bcce8))


### Tests

* **bootstrap:** assert workspace-phase-N-checklist.md is created ([#133](https://github.com/IamMrCupp/claude-project-kit/issues/133)) ([cf6bdf1](https://github.com/IamMrCupp/claude-project-kit/commit/cf6bdf1253c3a774160cc5fc119d406114360dac))

## [0.35.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.34.0...v0.35.0) (2026-05-03)


### Features

* **scripts:** --force-update flag for install-commands.sh + --force-commands for upgrade.sh ([dd05a2c](https://github.com/IamMrCupp/claude-project-kit/commit/dd05a2c6ee89aaf6daf818c2018c06de46014678))
* **scripts:** install-commands.sh --force-update flag ([#170](https://github.com/IamMrCupp/claude-project-kit/issues/170)) ([376d218](https://github.com/IamMrCupp/claude-project-kit/commit/376d2184ef69e962c23f0d5b9669919a6038b3c7))
* **scripts:** upgrade.sh --force-commands propagates to install-commands ([#170](https://github.com/IamMrCupp/claude-project-kit/issues/170)) ([cdd7291](https://github.com/IamMrCupp/claude-project-kit/commit/cdd729190e8e4ad552c976e2d04ec19cc2f63292))


### Documentation

* surface --force-commands path in SETUP + FEATURES ([#170](https://github.com/IamMrCupp/claude-project-kit/issues/170)) ([b984b25](https://github.com/IamMrCupp/claude-project-kit/commit/b984b250e384e9a3c285a65da0c52be428c2abcd))


### Tests

* **scripts:** bats coverage for --force-update + --force-commands ([#170](https://github.com/IamMrCupp/claude-project-kit/issues/170)) ([8982e90](https://github.com/IamMrCupp/claude-project-kit/commit/8982e90f3d2b5e1691377100d9a110a3547d7a05))

## [0.34.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.33.0...v0.34.0) (2026-05-03)


### Features

* **scripts:** upgrade.sh — one-command kit + project upgrade orchestrator ([e9a4546](https://github.com/IamMrCupp/claude-project-kit/commit/e9a45468c1fc13897163f5563d60edb77413e9c2))
* **scripts:** upgrade.sh orchestrator — one-command kit + project upgrade ([#169](https://github.com/IamMrCupp/claude-project-kit/issues/169)) ([62c2937](https://github.com/IamMrCupp/claude-project-kit/commit/62c2937cafd4621c718a30c10f41784144af642b))


### Documentation

* surface upgrade.sh as the upgrade front-door ([#169](https://github.com/IamMrCupp/claude-project-kit/issues/169)) ([227a78a](https://github.com/IamMrCupp/claude-project-kit/commit/227a78ae342e3e19cd968afe4a3b4bccc6f112e2))


### Tests

* **scripts:** bats coverage for upgrade.sh orchestrator ([#169](https://github.com/IamMrCupp/claude-project-kit/issues/169)) ([8438ad0](https://github.com/IamMrCupp/claude-project-kit/commit/8438ad0ec6806cb7f41fd5a426e4b1978e88395f))

## [0.33.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.32.0...v0.33.0) (2026-05-03)


### Features

* **commands:** /research + /plan slash commands (Boris Tane-inspired) ([1792255](https://github.com/IamMrCupp/claude-project-kit/commit/179225530e93ede9d89dbd91c9e03b13b5bde818))
* **commands:** add /research + /plan slash commands ([#166](https://github.com/IamMrCupp/claude-project-kit/issues/166)) ([b9ed16b](https://github.com/IamMrCupp/claude-project-kit/commit/b9ed16bc9e47c918ca97dcaa14013cc07921ec11))


### Documentation

* bump slash-command counts to 9 + future-proof count regex ([#166](https://github.com/IamMrCupp/claude-project-kit/issues/166)) ([7c04530](https://github.com/IamMrCupp/claude-project-kit/commit/7c045303db84a399f31289722c9849be8c2e6f53))
* **prompts:** add Prompt 9 (research) + Prompt 10 (plan) ([#166](https://github.com/IamMrCupp/claude-project-kit/issues/166)) ([9791023](https://github.com/IamMrCupp/claude-project-kit/commit/9791023edc850f862fcab46caf3ab93ff7dc6a63))

## [0.32.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.31.0...v0.32.0) (2026-05-03)


### Features

* **scripts:** $PWD-inferred paths for sync-memory / sync-templates / rename-workspace ([2411a5d](https://github.com/IamMrCupp/claude-project-kit/commit/2411a5d0a1d200d44eb85257763faaf1753144a3))
* **scripts:** add lib/infer.sh shared inference helpers ([#163](https://github.com/IamMrCupp/claude-project-kit/issues/163)) ([3e43ab3](https://github.com/IamMrCupp/claude-project-kit/commit/3e43ab3370c83083d126703ef58abf75b1373b63))
* **scripts:** rename-workspace.sh infers OLD from $PWD when omitted ([#163](https://github.com/IamMrCupp/claude-project-kit/issues/163)) ([e918f41](https://github.com/IamMrCupp/claude-project-kit/commit/e918f41df23812e6a22fdbe50a3f365c9205910f))
* **scripts:** sync-memory.sh infers memory-dir from $PWD when omitted ([#163](https://github.com/IamMrCupp/claude-project-kit/issues/163)) ([911821a](https://github.com/IamMrCupp/claude-project-kit/commit/911821ad4abff95558250ad80671d9a0cf2cdd64))
* **scripts:** sync-templates.sh infers target from $PWD when omitted ([#163](https://github.com/IamMrCupp/claude-project-kit/issues/163)) ([e400e66](https://github.com/IamMrCupp/claude-project-kit/commit/e400e66bf783bd3a5d8a70ff3df1f1cf69bff585))


### Documentation

* surface $PWD-inferred upgrade flow in SETUP + FEATURES ([#163](https://github.com/IamMrCupp/claude-project-kit/issues/163)) ([2f5d9b1](https://github.com/IamMrCupp/claude-project-kit/commit/2f5d9b17b2b833ddaa9ed58a9d90c8a907ac3c89))


### Tests

* **scripts:** bats coverage for $PWD-inference modes ([#163](https://github.com/IamMrCupp/claude-project-kit/issues/163)) ([b95110a](https://github.com/IamMrCupp/claude-project-kit/commit/b95110a3d3d933602da32163a93bf5efb07fdf08))

## [0.31.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.30.0...v0.31.0) (2026-05-02)


### Features

* /run-acceptance + PR-body writeback as kit conventions ([b4b345e](https://github.com/IamMrCupp/claude-project-kit/commit/b4b345ec2d9b29a49f2458eed3125a683c9c2536))
* **commands:** /close-phase offers /run-acceptance when ATs pending ([da7299d](https://github.com/IamMrCupp/claude-project-kit/commit/da7299d94a752225e1b7450aa94eb3166c9c2a23))
* **commands:** /run-acceptance attempts automatable ATs and proposes writebacks ([52288cb](https://github.com/IamMrCupp/claude-project-kit/commit/52288cbbcc52a1338423d9fb8e466e29a30bb9c8))


### Documentation

* **conventions:** add acceptance-test execution + PR-body writeback rules ([61f9743](https://github.com/IamMrCupp/claude-project-kit/commit/61f9743c7a1669f4e34037320815be36a0e61500))
* **prompts:** add Prompt 8 mirroring /run-acceptance ([e59ab53](https://github.com/IamMrCupp/claude-project-kit/commit/e59ab534fff614fab4df4cfb57fed41fe65b01d5))
* surface AT execution + writeback in FEATURES.md and SETUP.md ([d0895a9](https://github.com/IamMrCupp/claude-project-kit/commit/d0895a9b10ca98042ba92afe29670009853b4d7d))


### Tests

* bats coverage for /run-acceptance + writeback conventions ([d7fcbac](https://github.com/IamMrCupp/claude-project-kit/commit/d7fcbacd3780181c673f7425bb5c3b4e35bd5769))

## [0.30.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.29.3...v0.30.0) (2026-05-02)


### Features

* **commands:** /close-phase refuses without acceptance results ([bd6bcb2](https://github.com/IamMrCupp/claude-project-kit/commit/bd6bcb2a823ad1f2e69cd3463bc9adc0650ad88f))
* enforce acceptance tests as a mandatory phase exit criterion ([800b9b5](https://github.com/IamMrCupp/claude-project-kit/commit/800b9b53a30faf1e42561a2508fe13dac26e14dd))


### Documentation

* **conventions:** require acceptance tests at every phase exit ([aa5ecf5](https://github.com/IamMrCupp/claude-project-kit/commit/aa5ecf5e9429c42d4acf9152630777a8ff08e94a))
* surface acceptance-tests rule in FEATURES.md and SETUP.md ([1530d9b](https://github.com/IamMrCupp/claude-project-kit/commit/1530d9bfce6030bfe1e15733969da7d279042df0))
* **templates:** reinforce acceptance-tests section in phase-N-checklist ([07fb6f0](https://github.com/IamMrCupp/claude-project-kit/commit/07fb6f0b90eb00062a8a76dc2420e0f59f3cde2a))


### Tests

* bats coverage for phase-exit acceptance enforcement ([8a0f25f](https://github.com/IamMrCupp/claude-project-kit/commit/8a0f25f27a057c32b5a42603fdb30f6a8c385772))

## [0.29.3](https://github.com/IamMrCupp/claude-project-kit/compare/v0.29.2...v0.29.3) (2026-05-02)


### Refactors

* **examples:** use clearly-fictional tracker key across docs and examples
* **examples:** use clearly-fictional tracker key in multi-repo example

## [0.29.2](https://github.com/IamMrCupp/claude-project-kit/compare/v0.29.1...v0.29.2) (2026-05-02)


### Documentation

* genericize multi-initiative workspace examples
* genericize multi-initiative workspace examples

## [0.29.1](https://github.com/IamMrCupp/claude-project-kit/compare/v0.29.0...v0.29.1) (2026-05-01)


### Documentation

* **readme:** catch up on v0.21-v0.29 helpers + /session-handoff
* **readme:** catch up on v0.21-v0.29 helpers + /session-handoff

## [0.29.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.28.0...v0.29.0) (2026-05-01)


### Features

* **scripts:** add sync-templates.sh for working-folder + workspace template upgrades
* **scripts:** add sync-templates.sh for working-folder + workspace template upgrades

## [0.28.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.27.0...v0.28.0) (2026-05-01)


### Features

* **commands:** graceful degradation when invoked outside a kit working folder
* **commands:** graceful degradation when invoked outside a kit working folder

## [0.27.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.26.0...v0.27.0) (2026-05-01)


### Features

* **scripts:** add rename-workspace.sh helper

## [0.26.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.25.0...v0.26.0) (2026-05-01)


### Features

* **workspace:** scaffold multi-initiative shape (current initiative + workspace-plan.md)
* **workspace:** scaffold multi-initiative shape (current initiative + workspace-plan.md)

## [0.25.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.24.0...v0.25.0) (2026-05-01)


### Features

* include Next session prompt in SESSION-LOG entries on close
* include Next session prompt in SESSION-LOG entries on close

## [0.24.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.23.0...v0.24.0) (2026-05-01)


### Features

* **scripts:** add install-commands.sh for global/per-project slash command + agent install
* **scripts:** add install-commands.sh for global/per-project slash command + agent install

## [0.23.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.22.0...v0.23.0) (2026-05-01)


### Features

* **bootstrap:** opt-in --trust-working-folder-root flag and interactive prompt
* **bootstrap:** opt-in --trust-working-folder-root flag and interactive prompt


### Tests

* **interactive:** add expect for new trust-root prompt in 5 .exp tests

## [0.22.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.21.1...v0.22.0) (2026-05-01)


### Features

* durable bootstrap session via SESSION-LOG entry + /session-handoff
* durable bootstrap session via SESSION-LOG entry + /session-handoff

## [0.21.1](https://github.com/IamMrCupp/claude-project-kit/compare/v0.21.0...v0.21.1) (2026-05-01)


### Documentation

* explain .claude/settings.local.json and recommend gitignore

## [0.21.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.20.3...v0.21.0) (2026-05-01)


### Features

* **scripts:** add sync-memory.sh helper for kit-on-kit memory drift
* **scripts:** add sync-memory.sh helper for kit-on-kit memory drift

## [0.20.3](https://github.com/IamMrCupp/claude-project-kit/compare/v0.20.2...v0.20.3) (2026-04-30)


### Bug Fixes

* **bootstrap:** surface per-repo bootstrap requirement in workspace mode
* **bootstrap:** surface per-repo bootstrap requirement in workspace mode

## [0.20.2](https://github.com/IamMrCupp/claude-project-kit/compare/v0.20.1...v0.20.2) (2026-04-30)


### Documentation

* clarify additionalDirectories setup is per-machine
* clarify additionalDirectories setup is per-machine

## [0.20.1](https://github.com/IamMrCupp/claude-project-kit/compare/v0.20.0...v0.20.1) (2026-04-30)


### Documentation

* document one-time additionalDirectories setup for working folder
* document one-time additionalDirectories setup for working folder

## [0.20.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.19.2...v0.20.0) (2026-04-30)


### Features

* dogfood the kit's slash commands and agents in .claude/ with sync test
* dogfood the kit's slash commands and agents in .claude/ with sync test

## [0.19.2](https://github.com/IamMrCupp/claude-project-kit/compare/v0.19.1...v0.19.2) (2026-04-30)


### Documentation

* **examples:** add acme-platform multi-repo workspace exemplar (Phase 4 §G)
* **examples:** add acme-platform multi-repo workspace exemplar (Phase 4 G.1)
* reference acme-platform exemplar from README/SETUP/FEATURES (Phase 4 G.2)

## [0.19.1](https://github.com/IamMrCupp/claude-project-kit/compare/v0.19.0...v0.19.1) (2026-04-30)


### Documentation

* **features:** add workspace mode, per-ticket scratchpads, and tracker config sections (Phase 4 F.5)
* **readme:** surface workspace mode and /pull-ticket in features list (Phase 4 F.1)
* **setup:** document pull-ticket flow, prune stale --workspace caveats (Phase 4 F.2)
* surface Phase 4 features (workspace, tickets, /pull-ticket) in README/SETUP/FEATURES

## [0.19.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.18.0...v0.19.0) (2026-04-30)


### Features

* **pull-ticket:** /pull-ticket command + helper script + Prompt 6 (Phase 4 §E + C.5)
* **pull-ticket:** add /pull-ticket slash command for ticket scratchpads (Phase 4 E.1-E.3, C.5)
* **pull-ticket:** add pull-ticket.sh helper script with bats coverage


### Documentation

* **prompts:** add Prompt 6 for pulling tracker tickets

## [0.18.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.17.0...v0.18.0) (2026-04-30)


### Features

* **seed-prompt:** handle tracker config, workspace mode, and Terraform signals (Phase 4 C.4)
* **seed-prompt:** tracker config + workspace + Terraform signals (Phase 4 §C.4)

## [0.17.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.16.3...v0.17.0) (2026-04-30)


### Features

* **bootstrap:** assert kit never creates tracker resources (Phase 4 D.2)
* **bootstrap:** fill tracker config and detect Terraform sibling repos (Phase 4 D.1, D.3, D.5)
* **bootstrap:** tracker config + Terraform detection (Phase 4 §D)

## [0.16.3](https://github.com/IamMrCupp/claude-project-kit/compare/v0.16.2...v0.16.3) (2026-04-30)


### Documentation

* **demo:** add VHS second-session walkthrough — daily-use demo
* **demo:** add VHS second-session walkthrough source ([#87](https://github.com/IamMrCupp/claude-project-kit/issues/87))
* **readme:** embed second-session demo GIF ([#87](https://github.com/IamMrCupp/claude-project-kit/issues/87))

## [0.16.2](https://github.com/IamMrCupp/claude-project-kit/compare/v0.16.1...v0.16.2) (2026-04-29)


### Documentation

* **demo:** add VHS bootstrap walkthrough source
* **demo:** add VHS bootstrap walkthrough source ([#87](https://github.com/IamMrCupp/claude-project-kit/issues/87))
* **readme:** embed bootstrap demo GIF ([#87](https://github.com/IamMrCupp/claude-project-kit/issues/87))

## [0.16.1](https://github.com/IamMrCupp/claude-project-kit/compare/v0.16.0...v0.16.1) (2026-04-29)


### Documentation

* surface the auto-memory short-form session-start prompt

## [0.16.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.15.0...v0.16.0) (2026-04-28)


### Features

* **memory-templates:** add four behavioral feedback starters
* **memory-templates:** promote four behavioral feedback starters

## [0.15.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.14.0...v0.15.0) (2026-04-28)


### Features

* **memory-templates:** add feedback_no_push_after_merge starter
* **memory-templates:** add feedback_no_push_after_merge starter

## [0.14.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.13.1...v0.14.0) (2026-04-28)


### Features

* **bootstrap:** add --workspace flag for multi-repo initiatives ([#61](https://github.com/IamMrCupp/claude-project-kit/issues/61))
* **bootstrap:** add --workspace flag for multi-repo initiatives ([#61](https://github.com/IamMrCupp/claude-project-kit/issues/61))


### Documentation

* **setup:** document --workspace flag and workspace migration


### Tests

* **bootstrap:** cover --workspace flag mechanics

## [0.13.1](https://github.com/IamMrCupp/claude-project-kit/compare/v0.13.0...v0.13.1) (2026-04-28)


### Documentation

* **conventions:** reframe CI principle as 'PR not done until green'

## [0.13.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.12.1...v0.13.0) (2026-04-28)


### Features

* **templates:** add workspace + ticket templates (Phase 4 §C.1–C.3, [#61](https://github.com/IamMrCupp/claude-project-kit/issues/61))


### Bug Fixes

* **link-check:** ignore {{PLACEHOLDER}} URLs and demote source-only link to code-style

## [0.12.1](https://github.com/IamMrCupp/claude-project-kit/compare/v0.12.0...v0.12.1) (2026-04-28)


### Documentation

* **adr:** add ADR-0001 multi-repo + ticket-driven folder model ([#61](https://github.com/IamMrCupp/claude-project-kit/issues/61))
* **adr:** add ADR-0001 multi-repo + ticket-driven folder model ([#61](https://github.com/IamMrCupp/claude-project-kit/issues/61))
* **adr:** set up docs/adr/ pattern and link from README
* **conventions:** add ticket-driven workflows section ([#61](https://github.com/IamMrCupp/claude-project-kit/issues/61))
* **conventions:** add ticket-driven workflows section ([#61](https://github.com/IamMrCupp/claude-project-kit/issues/61))

## [0.12.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.11.1...v0.12.0) (2026-04-28)


### Features

* **commands:** add /session-start and /refresh-context slash command starters
* **commands:** add /session-start and /refresh-context slash command starters


### Documentation

* **prompts:** add Prompt 5 for mid-session context refresh

## [0.11.1](https://github.com/IamMrCupp/claude-project-kit/compare/v0.11.0...v0.11.1) (2026-04-28)


### Documentation

* add Features section to README, FEATURES.md reference, and polish bootstrap.sh -h
* add Features section to README, FEATURES.md reference, and polish bootstrap.sh -h

## [0.11.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.10.1...v0.11.0) (2026-04-25)


### Features

* add .claude/ starter agents and slash commands
* **bootstrap:** copy templates/.claude/ to working folder
* **templates:** add .claude/ starter agents and commands


### Documentation

* document templates/.claude/ in README and SETUP


### Tests

* **bootstrap:** verify .claude/ copy

## [0.10.1](https://github.com/IamMrCupp/claude-project-kit/compare/v0.10.0...v0.10.1) (2026-04-25)


### Documentation

* add SECURITY.md with disclosure policy
* add SECURITY.md with disclosure policy
* **tests:** document expect suite in tests/README.md


### Tests

* interactive-mode coverage with expect-based suite
* **interactive:** add expect-based interactive-mode test suite


### CI

* run expect interactive suite alongside bats

## [0.10.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.9.1...v0.10.0) (2026-04-25)


### Features

* **bootstrap:** preview actual MEMORY.md index lines in --dry-run
* **bootstrap:** preview actual MEMORY.md index lines in --dry-run
* **prompts:** add Prompt 4 for resuming mid-PR
* **prompts:** add Prompt 4 for resuming mid-PR


### Bug Fixes

* scope MEMORY.md links to files present in snapshot


### Documentation

* add CONTRIBUTING.md
* add issue templates
* add pull request template
* add widget-tracker memory-example snapshot
* add widget-tracker memory-example snapshot
* contributor onboarding (CONTRIBUTING + PR/issue templates)
* flag --tracker other / --ci other follow-up in SETUP
* flag --tracker other / --ci other follow-up in SETUP
* link memory-example from examples README


### Tests

* **bootstrap:** verify --dry-run previews actual index lines

## [0.9.1](https://github.com/IamMrCupp/claude-project-kit/compare/v0.9.0...v0.9.1) (2026-04-24)


### Documentation

* add ko-fi and buymeacoffee funding links
* add ko-fi and buymeacoffee funding links

## [0.9.0](https://github.com/IamMrCupp/claude-project-kit/compare/v0.8.0...v0.9.0) (2026-04-24)


### Features

* **ci:** automate releases with release-please
* **ci:** automate releases with release-please

## 2026-04-24 — Bats test suite for `bootstrap.sh`

**Tag:** [v0.8.0](https://github.com/IamMrCupp/claude-project-kit/releases/tag/v0.8.0)

### Added
- `tests/` — [Bats](https://bats-core.readthedocs.io/) test suite with 61 tests across five files: arg parsing, template + memory seeding, tracker variants, CI variants, `--dry-run` behavior. ([#19](https://github.com/IamMrCupp/claude-project-kit/pull/19))
- `tests/helpers.bash` — sandboxed-setup helpers that override `HOME` and `cwd` per test so auto-memory writes stay isolated. ([#19](https://github.com/IamMrCupp/claude-project-kit/pull/19))
- `tests/README.md` — how to run tests locally, what's covered, how to add new tests. ([#19](https://github.com/IamMrCupp/claude-project-kit/pull/19))
- `.github/workflows/bats.yml` — CI workflow runs the suite on PRs that touch `bootstrap.sh`, `memory-templates/`, `templates/`, or `tests/`. ([#19](https://github.com/IamMrCupp/claude-project-kit/pull/19))

### Fixed
- `bootstrap.sh` — tilde expansion in the `~/path` working-folder argument was broken: bash's tilde expansion in parameter-expansion word context caused `${WORKING_FOLDER#~/}` to try stripping the expanded `$HOME/` prefix (which doesn't match `~/foo`), leaving the literal `~/` in the path. Fix: quote the pattern — `${WORKING_FOLDER#"~/"}`. Caught by the new test suite. ([#19](https://github.com/IamMrCupp/claude-project-kit/pull/19))

### For existing adopters
- No runtime changes apart from the tilde fix (which only improves broken behavior — no scripts should have relied on the buggy output).
- Contributors to the kit itself: run `brew install bats-core` (macOS) or `apt install bats` (Debian/Ubuntu), then `bats tests/` from the kit root.

---

## 2026-04-24 — CI/automation reference memory

**Tag:** [v0.7.0](https://github.com/IamMrCupp/claude-project-kit/releases/tag/v0.7.0)

### Added
- `memory-templates/ci/` — seven reference-memory variants describing how Claude should interact with each CI/automation platform: `github-actions.md`, `gitlab-ci.md`, `jenkins.md`, `circleci.md`, `atlantis.md`, `ansible-cli.md`, `other.md`. Each documents the CLI of record, log-fetching patterns, and conventions specific to that tool (e.g. Atlantis's PR-comment model, Ansible's local operator discipline). ([#18](https://github.com/IamMrCupp/claude-project-kit/pull/18))
- `bootstrap.sh --ci TYPE` — new flag. Seeds `reference_ci.md` into the project's auto-memory from the selected variant and appends an index line to `MEMORY.md`. ([#18](https://github.com/IamMrCupp/claude-project-kit/pull/18))
- Interactive mode now prompts for CI/automation tool after the tracker prompt (default `none`). ([#18](https://github.com/IamMrCupp/claude-project-kit/pull/18))
- `bootstrap.sh --dry-run` output includes the CI reference copy in the plan. ([#18](https://github.com/IamMrCupp/claude-project-kit/pull/18))

### Changed
- This release replaces the originally-planned CI *workflow* starters (ship `test.yml` / `lint.yml` scaffolds). Workflow starters fit too narrow a slice of real CI landscapes (Jenkins, CircleCI, Atlantis, Ansible CLI, etc. all bypassed) and duplicated thin scaffolds adopters already know how to write. Reference-memory variants scale across all of them and teach Claude *how to interact with* the chosen tool instead. ([#18](https://github.com/IamMrCupp/claude-project-kit/pull/18))

### For existing adopters
- No breaking changes. Non-interactive invocations without `--ci` behave identically — no CI reference file is seeded.
- To add CI awareness to an already-bootstrapped project, copy `memory-templates/ci/<TYPE>.md` from the kit into your project's auto-memory folder as `reference_ci.md` and add a line referencing it in your `MEMORY.md`.

---

## 2026-04-23 — End-of-session prompt and `--dry-run`

**Tag:** [v0.6.0](https://github.com/IamMrCupp/claude-project-kit/releases/tag/v0.6.0)

### Added
- `PROMPTS.md` — new **Prompt 3: Wrapping up a session**. Scaffolds the end-of-session hygiene from SETUP.md §7: drafts a `SESSION-LOG.md` entry, suggests `CONTEXT.md` status-line updates, flags checklist items missing PR numbers, and surfaces memory candidates — all in draft form, waiting on confirmation before writing. ([#17](https://github.com/IamMrCupp/claude-project-kit/pull/17))
- `bootstrap.sh --dry-run` — preview every action (paths, placeholder substitutions, tracker memory copy, MEMORY.md index append) and exit without writing anything. Safe to re-run. ([#17](https://github.com/IamMrCupp/claude-project-kit/pull/17))
- `SETUP.md §7` — pointer to Prompt 3 for users who want a scaffolded wrap-up rather than doing the checklist by hand. ([#17](https://github.com/IamMrCupp/claude-project-kit/pull/17))

### For existing adopters
- No breaking changes. `--dry-run` is opt-in; existing invocations behave identically.
- To use Prompt 3, pull the updated `PROMPTS.md` from the kit — the prompt is self-contained and doesn't require any memory or template changes in your project.

---

## 2026-04-23 — More tracker variants

**Tag:** [v0.5.0](https://github.com/IamMrCupp/claude-project-kit/releases/tag/v0.5.0)

### Added
- `memory-templates/trackers/linear.md`, `gitlab.md`, `shortcut.md` — three new reference-memory variants. Complements the existing `github.md` / `jira.md` / `other.md`. ([#16](https://github.com/IamMrCupp/claude-project-kit/pull/16))
- `bootstrap.sh` — `--tracker` now accepts `linear`, `gitlab`, `shortcut` in addition to the existing values. ([#16](https://github.com/IamMrCupp/claude-project-kit/pull/16))
- `bootstrap.sh` — new `--linear-team KEY` flag (analogous to `--jira-project`). Implies `--tracker linear`. Required in non-interactive mode when tracker is Linear. ([#16](https://github.com/IamMrCupp/claude-project-kit/pull/16))
- Interactive mode now lists all seven tracker options and prompts for the team key when Linear is selected. ([#16](https://github.com/IamMrCupp/claude-project-kit/pull/16))

### For existing adopters
- No breaking changes. Existing `--tracker github` / `--tracker jira` invocations behave identically.
- To add tracker awareness to an already-bootstrapped project using one of the new trackers, copy `memory-templates/trackers/<TYPE>.md` from the kit into your project's auto-memory folder as `reference_issue_tracker.md` and fill in placeholders by hand.

---

## 2026-04-23 — Issue tracker awareness

**Tag:** [v0.4.0](https://github.com/IamMrCupp/claude-project-kit/releases/tag/v0.4.0)

### Added
- `bootstrap.sh` — new `--tracker TYPE` (`github` | `jira` | `other` | `none`) and `--jira-project KEY` flags. In interactive mode, bootstrap prompts for tracker type (default: `github`) and, when `jira` is selected, the JIRA project key. Non-interactive invocations without either flag behave as before — no tracker file seeded. ([#15](https://github.com/IamMrCupp/claude-project-kit/pull/15))
- `memory-templates/trackers/` — three reference memory variants (`github.md`, `jira.md`, `other.md`). Bootstrap copies the selected variant into the project's auto-memory as `reference_issue_tracker.md`, substitutes `{{JIRA_PROJECT_KEY}}` when applicable, and appends an index line to `MEMORY.md`. ([#15](https://github.com/IamMrCupp/claude-project-kit/pull/15))

### For existing adopters
- No breaking changes. Non-interactive invocations without the new flags behave identically — no tracker file is seeded, no existing memory file is touched.
- To add tracker awareness to an already-bootstrapped project: copy the appropriate `memory-templates/trackers/<TYPE>.md` from the kit into your project's auto-memory folder as `reference_issue_tracker.md`, fill in `{{JIRA_PROJECT_KEY}}` / `{{PROJECT_NAME}}` / `{{REPO_SLUG}}` by hand, and add a line referencing it in your `MEMORY.md`.

---

## 2026-04-22 — Phase 2: zero manual-fill onboarding

**Tag:** [v0.2.0](https://github.com/IamMrCupp/claude-project-kit/releases/tag/v0.2.0)

### Added
- `templates/SEED-PROMPT.md` — one-shot project bootstrap instruction prompt. Claude deep-reads the target repo, classifies `CONTEXT.md` fields into derivable / `[CLAUDE-INFERRED]` / `[HUMAN-CONFIRM]` buckets, drafts `research.md` from code, summarizes, asks ≤5 targeted questions, and stops for user review. ([#7](https://github.com/IamMrCupp/claude-project-kit/pull/7))
- `bootstrap.sh` — auto-substitutes four memory-template placeholders post-copy: `{{WORKING_FOLDER}}`, `{{REPO_PATH}}`, `{{PROJECT_NAME}}` (default = basename of working folder), `{{REPO_SLUG}}` (opportunistic from `git remote get-url origin`, graceful fallback if no remote). ([#8](https://github.com/IamMrCupp/claude-project-kit/pull/8))
- `bootstrap.sh` — new `--project-name NAME` flag to override the auto-derived project name. ([#8](https://github.com/IamMrCupp/claude-project-kit/pull/8))

### Changed
- `bootstrap.sh` next-steps message leads with the seed-prompt invocation line (working-folder path pre-substituted). ([#7](https://github.com/IamMrCupp/claude-project-kit/pull/7))
- `README.md` + `SETUP.md` — onboarding flow rewritten around the seed-prompt; manual placeholder fill-in demoted to the `Manual alternative` appendix. SETUP.md §4 reframed around memory auto-fill. ([#7](https://github.com/IamMrCupp/claude-project-kit/pull/7), [#8](https://github.com/IamMrCupp/claude-project-kit/pull/8))

### For existing adopters
- **To use the seed-prompt flow:** copy `templates/SEED-PROMPT.md` into your existing working folder:
  ```bash
  cp <kit-dir>/templates/SEED-PROMPT.md <your-working-folder>/
  ```
- **Stale placeholders won't auto-upgrade.** If your `reference_ai_working_folder.md` in auto-memory still has `{{PROJECT_NAME}}` / `{{WORKING_FOLDER}}` / `{{REPO_PATH}}` / `{{REPO_SLUG}}` placeholders from a pre-#8 bootstrap, fill them manually once — future bootstraps on *new* projects will auto-fill them.
- The `--project-name` flag is opt-in and only affects new bootstraps; existing projects' behavior is unchanged.

---

## 2026-04-22 — CONVENTIONS: human-only commit attribution

*Included in [v0.2.0](https://github.com/IamMrCupp/claude-project-kit/releases/tag/v0.2.0).*

### Added
- `CONVENTIONS.md` — explicit rule forbidding AI co-author trailers on commits (complements the existing "single line, signed off, no body" rule). ([#6](https://github.com/IamMrCupp/claude-project-kit/pull/6))
- `memory-templates/feedback_no_ai_coauthor.md` — starter auto-memory file so new projects inherit the rule pre-seeded. ([#6](https://github.com/IamMrCupp/claude-project-kit/pull/6))

### For existing adopters
- Going forward, commit with `git commit -s -m "type(scope): description"` — single line, no HEREDOC body, no `Co-Authored-By` trailer.
- Optionally copy `memory-templates/feedback_no_ai_coauthor.md` into your project's auto-memory to bind the rule at the memory layer.
- **Do not rewrite already-merged history** to remove past trailers — destructive and visible to anyone with a clone.

---

## 2026-04-22 — Phase 1: polish + dogfood fixes

**Tag:** [v0.1.0](https://github.com/IamMrCupp/claude-project-kit/releases/tag/v0.1.0)

### Added
- `bootstrap.sh` — one-command onboarding helper. Creates the working folder, seeds auto-memory, prints next-steps. Flags: `--skip-memory`, `--force`, `-h`/`--help`. ([#2](https://github.com/IamMrCupp/claude-project-kit/pull/2))
- `examples/widget-tracker/` — filled-in reference project (fictional Go CLI, mid-Phase-1 snapshot) with `CONTEXT.md`, `plan.md`, `phase-1-checklist.md`, `SESSION-LOG.md`. ([#3](https://github.com/IamMrCupp/claude-project-kit/pull/3))
- `examples/README.md` — framing doc explaining the "read, don't copy" distinction between `templates/` and `examples/`. ([#3](https://github.com/IamMrCupp/claude-project-kit/pull/3))

### Fixed
- `README.md` memory-templates file list drift — replaced hard-coded `*_example.md` names with pattern-based listing that stays accurate as the starter set grows. ([#1](https://github.com/IamMrCupp/claude-project-kit/pull/1))
- `{{PLATFORM_TARGETS}}` placeholder added to `templates/CONTEXT.md` — was referenced in `SETUP.md` but didn't exist in the template. ([#1](https://github.com/IamMrCupp/claude-project-kit/pull/1))
- `{{REPO_URL}}` listed in `SETUP.md` step 3 fill-in — was in the template but missing from the fill-in instructions. ([#4](https://github.com/IamMrCupp/claude-project-kit/pull/4))
- `SETUP.md` + `README.md` — clarified that the kit works for existing repos, not just greenfield. ([#5](https://github.com/IamMrCupp/claude-project-kit/pull/5))

### For existing adopters
- Copy `bootstrap.sh` from the new kit checkout if you want the scripted flow — your existing manual-setup still works.
- New memory-templates files — copy any that apply into your project's auto-memory.
- Re-read `SETUP.md`: numbering and content shifted (manual alternative is now an appendix; `bootstrap.sh` is the primary flow).

---

## Initial — 2026-04-21 (`13fd99d`)

First commit. Seeded the kit with:

- `README.md`, `SETUP.md`, `CONVENTIONS.md`, `PROMPTS.md`, `LICENSE`
- `templates/` — `CONTEXT.md`, `SESSION-LOG.md`, `plan.md`, `implementation.md`, `phase-N-checklist.md`, `acceptance-test-results.md`, `research.md`
- `memory-templates/` — `MEMORY.md`, `user_role.md`, feedback starters (commit format, docs in sync, merge strategy, PR test plans, PR check-off, push branches, watch CI in background), `project_current.md`, `reference_ai_working_folder.md`
