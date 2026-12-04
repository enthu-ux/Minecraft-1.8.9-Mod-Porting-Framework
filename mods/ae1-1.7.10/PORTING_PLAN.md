# PORTING_PLAN — Applied Energistics 1 (AE1), 1.6.4 → 1.7.10

> **Port not complete.** A 9-slice plan; slices 1–3 done, **slices 4–9 not started**; Phase 2/4 in progress.

## Porting milestones
Source: `PORT_PLAN.md` (9 slices; "No slice starts until the previous slice's server-testable acceptance passes", lines 125–129).

| Slice | Scope (documented) | Status |
|---|---|---|
| 1 | scaffold — `@Mod`, proxies, `mcmod.info`, assets, config surface (SCAFFOLD ONLY), build | **done / deployed** (`PORTING_STATUS.md` §Completed; `FINAL_REPORT.md` lines 17–18) |
| 2 | multi-block framework + metadata order; quartz ore/block/glass/lamp/pillar/chiseled; materials item (33 metas) | **code-complete + SERVER-VERIFIED** (`STATE.md` lines 56–76) |
| 3 | reduced ME grid, cables, controller, power | **deployed + server-verified** (`STATE.md` lines 77–92) |
| 4–9 | registries/gameplay/storage/GUIs/crafting/spatial/recipes | **NOT STARTED** (`PORTING_STATUS.md` §Not started; `PORT_PLAN.md` lines 55–123) |

Phases: 0 PASSED, 1 PASSED, 2 IN PROGRESS, 3 PASSED (draft final), 4 IN PROGRESS, 5–7 not started (`STATE.md` §Phase gate table).

## Dependencies between milestones
- Vertical order enforced: each slice's **server-testable acceptance** must pass before the next (`PORT_PLAN.md` lines 125–129).
- Slice 3 (grid/cables/controller/power) depends on slice 2's multi-block/metadata framework.
- **Network layer:** the tick-drained queue is foundational for later slices (record `NET-003`; `ARCHITECTURE.md` lines 78–84).
- Optional integrations depend on stub infrastructure (`Loader.isModLoaded`; `ARCHITECTURE.md` lines 94–102).
- Spatial/storage (slice 8) is H-risk and deferred (`ARCHITECTURE.md` §World/storage dimension).

## Required investigations (unresolved API/behaviour questions)
- **Phase 2 per-slice API sweep** — the delta is done top-level but per-slice sweep remains (`API_DELTA.md` §J marks slices 2/3 "NOT STARTED" though STATE reports them PASS — an out-of-date table; audit §Q).
- **Evidence-reference drift:** `TEST_MATRIX.md` and `FINAL_REPORT.md` cite evidence files that **do not exist** (`slice2_smoke.txt`, `slice3_smoke.txt`, `artifact_*.txt`, `*_registry/nbt/behaviour/packets/logaudit/world.txt`, `client_*`) — `staging/07` **CONFLICT-169**; audit §H. Closest real matches: `smoke-20261204-164108.txt` (slice-2 PASS), `smoke-20261204-165756.txt` (slice-3 PASS).
- **Source-provenance:** decompiled-jar-only, no original sources (`ASSUMPTIONS.md` line 15); one unmapped token `field_82253_i`.
- **Chunk-load recursion guard** (`chunkExists`) — record `TE-009`/`U-021`; whether the 1.7.10 guard name transfers to 1.8.9 is `UNRESOLVED` (`staging/extractions/07_tileentity_worlddata.md` TE-009 Limitations).
- **No server `addScheduledTask`** in 1.7.10 → tick-drained queue (record `NET-003`).

## Implementation scope (in / out of scope; exclusions)
- **In scope:** slices 1–9 of the faithful AE1 1.6.4 port.
- **Out of scope / deferred:** optional integrations (stubbed; `FINAL_REPORT.md` line 29; `DEPENDENCIES.md`); spatial-storage high-risk world/storage dimension deferred to slice 8.
- **Preserved invariants:** package/class names, TE registry strings, NBT keys, config keys, unlocalized names, `AE` channel (`ARCHITECTURE.md` lines 112–117).
- **Config:** numeric IDs become inert (`ARCHITECTURE.md` lines 30–34).
- **Save compat:** cross-version load not promised.
- **Target deviation:** target is 1.7.10, not 1.8.9 (see `STATUS.md`).
