# PORTING_PLAN — JustEnoughItems (JEI)

> Plan as documented in `JEI/PORTING/PORT_PLAN.md` (header: "# PORT_PLAN.md — Phase 3 final (2026-10-09)") plus `STATE.md` and `PORTING_LOG.md`. Recorded as evidence; **not** a claim of completion. Process/gates per `docs/core/PORTING_WORKFLOW.md`; verification labels per `docs/core/VALIDATION_AND_TESTING.md` §2. Evidence: `staging/_audit/jei.md` §D/§E/§H/§J; `staging/00_DOCUMENTATION_INVENTORY.md` §1.1 (#11).

## Porting milestones
Per-slice plan (from `PORT_PLAN.md`; written future-tense, later implemented S1–S6):
- **Phase 0 — toolchain/offline scaffold:** empty `@Mod` builds + reobfuscates; `setupDecompWorkspace`; client/server scaffold runs. Passed — `STATE.md` §Gates passed (evidence `setupDecompWorkspace.log`, `empty-build.log`, `runClient.log`, `runServer.log`).
- **Phase 1 — import surface + special API + coverage:** 182 distinct imports; `COVERAGE-OK`; every ledger row has a strategy. Passed — `STATE.md` §Gates passed.
- **Phase 2 — type resolution + buses + AT:** 151/176 present, 25 missing types resolved (A01–A25); event buses confirmed unified; AT re-derived. Passed — `STATE.md` §Gates passed; record `BUILD-018`/`MIXIN-014`.
- **Slice 1 (S1):** scaffold / lifecycle / config / keybinds / resources / AT (F00/F01/F05/F20) — `FEATURE_LEDGER.md` §Rows; `staging/_audit/jei.md` §C.
- **Slice 2 (S2):** public API surface + utils + colour utils (F04/F18/F19).
- **Slice 3 (S3):** startup wiring + ingredient registries + vanilla ingredients + internal plugins (F02/F03/F16/F17).
- **Slice 4 (S4):** overlay GUI + batched renderer + input/search (F06/F07/F09).
- **Slice 5 (S5):** recipe GUI + crafting + furnace + brewing reimplementation (F08/F13/F14/F15).
- **Slice 6 (S6):** network + recipe transfer + cheat path (F10/F11/F12).
- **Slice 7 (S7):** Polish/verification — log audit pass, asset linter, release-jar Prism test, docs (`ARCHITECTURE`/`FEATURES`/`RENDERING`/`DEPENDENCIES`/`CHANGELOG`/`PORTING_NOTES`), `FINAL_REPORT`, commit. **Excluded by instruction / outstanding** — `PORTING_LOG.md` §Remaining; `PORT_PLAN.md` §Slice 7.
- Slice order rationale: "JEI registers no blocks/items/worldgen, so the default slice order collapses to: scaffold → foundation → data → overlay → recipes → sync → polish." — `PORT_PLAN.md` header.

## Dependencies between milestones
- S1 (scaffold/lifecycle/AT) precedes all; S2 (public API/utils) underpins S3–S6; S3 (startup wiring + registries) is required before overlay/recipes; S4 (overlay/input) precedes S5 (recipe GUI); S6 (network/transfer) depends on S3–S5; S7 depends on all.
- Event-bus unification decision (no per-handler bus changes) is a dependency for S4/S5 wiring — `API_DELTA.md` §C.
- AT re-derivation (Phase 2) is a S1 dependency for calling the private `RenderItem.renderModel` — `MIXIN-014`.

## Required investigations (unresolved API/behaviour questions)
Cited from `staging/_audit/jei.md` §H/§E; records and conflict IDs:
- **Transfer slot indices in-game** — `API_DELTA.md` §D ("verified in-game per TEST_MATRIX"); MP transfer/cheat **UNVERIFIED** (`PORTING_LOG.md` §Remaining). (No resolution in evidence.)
- **`getRecipes()` in 1.8.9 `BrewingRecipeRegistry`** — absent vs present (`CONFLICT-053`; records `MIXIN-014` open Q context, `COMPAT-004`). **Not resolved.**
- **AT entry count 6 vs 7** — docs vs `jei_at.cfg`/runtime log (`CONFLICT-056`; `MIXIN-014` Open Q 3). **Not resolved** (`staging/06_UNRESOLVED_QUESTIONS.md` UQ-MIXIN-3).
- **`GuiConfig` 7/8-arg overloads (unused)**; `Item.getCreativeTabs()` call-site shape; `getSubBlocks` error paths; `GlStateManager` members (compile-verified) — `API_DELTA.md` §D.
- **Bundled-lib versions** (Guava/commons-lang3/authlib/netty) never recorded — `API_DELTA.md` §D.
- **`VersionChecker` IMC behaviour on 1.8.9** — silent-degrade assumption — `ASSUMPTIONS.md` item 8.
- **No observed 1.10.2 behavioural baseline** — `ASSUMPTIONS.md` item 3 (contradicted by the "client user-tested" claim; `CONFLICT-057`).

## Implementation scope (in / out of scope; exclusions)
- **In scope:** Slices 1–6 implement all rows marked port/adapt/reimplement/drop (F00–F20) — `PORT_PLAN.md` §Coverage statement (Phase 3 gate). Status "**100% implemented**" is a documentation claim (`CONFLICT-058`).
- **Deferred / excluded by instruction:** the whole of Slice 7 (log audit, asset linter, release-jar Prism test, final docs, `FINAL_REPORT`, commit) — `PORTING_LOG.md` §Remaining.
- **Unverified within scope:** MP recipe-transfer and cheat paths — `PORTING_LOG.md` §Remaining.
- **Explicitly absent by design (no need to port):** blocks/items/tiles/entities/biomes/dimensions/worldgen/loot/commands, TESR/ISBRH/IIcon, sounds.json, owned GUI containers — `FEATURE_LEDGER.md` §Explicitly absent.
- **Top-5 risks carried in the plan:** F15 brewing reimplementation; F07 batched `RenderItem` fast path + AT'd `renderModel`; F20/F09 AT re-derivation; F03 fluid-capability subtype check; F13 tipped-arrow feature-loss — `FEATURE_LEDGER.md` §Top 5 risks.
