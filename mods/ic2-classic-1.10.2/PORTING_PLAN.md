# PORTING_PLAN — IC2 Classic (1.10.2 line)

Source of record: `...\PORTING\PORT_PLAN.md` (15 ordered vertical slices), `FEATURE_LEDGER.md` (1389-file partition), `STATE.md` §Gate status, `FEATURES.md`, `PORTING_STATUS.md`, `AUDIT.md`, and audit `staging\_audit\ic2-classic.md` §C.2/§D.2/§E.2/§I.2.

## Porting milestones
Two-level plan: **Phases 0–7** (`STATE.md`) over **15 ordered vertical slices** `L-000…` (`PORT_PLAN.md`), each partitioned from the 1389-file ledger (`FEATURE_LEDGER.md`).

Gate status (`STATE.md` §Gate status; audit §D.2):
| Gate | State |
|---|---|
| P0 legal/toolchain/client-menu | ✅ |
| P1 inventory | ✅ ("1389/1389 files assigned") |
| P2 API delta | ✅ |
| P3 plan | ✅ |
| Slice 1a (scaffold/rendering core) | ✅ |
| Slice 1b rev3–8 (lang/materials/ores/rubber) | ✅ |
| Slice 1c (machine framework + Iron Furnace) | ✅ |
| Slice 2a (energy API+net) | ✅ |
| Slice 2b (recipe API) | ✅ |
| Slice 2c (EU machines + generator) | ✅ |
| Slice 3a–3c (EU storage; cables; transformers) | ✅ |
| Slice 5a–5d (generator framework; fluid gens; nuclear; compacted/RF) | ✅ |
| L-003 network; GG/GG rev2 generator gaps; AU automation | ✅ |
| L-052/56 inventory filters + per-tile slot rules | ✅ |
| L-042a/b-1/b-2/b-3 machine upgrades + transport + inventory-management | ✅ |
| L-037 Machine Tool; L-063a ElectricItem core + batteries; L-035a circuits | ✅ |
| L-041a electric tools; L-031a armor nano/quantum; L-031b jetpacks/packs | ✅ |
| L-041b wrenches/EU reader/mowing; L-021a/b/c LV machines; L-024a crop core | ✅ (L-024a CLIENT-VERIFIED, closed 2026-11-28) |

Documented implemented subsystems: `C.2` in the audit lists the full set (scaffold/rendering, lang/materials/ores/rubber, machine framework, energy API+net, recipe API, EU machines, audio + sound-options GUI, config, EU storage, cables, transformers, generators incl. fluids/nuclear/compacted/RF, network, automation/comparator, inventory filters, machine upgrades, Machine Tool, ElectricItem/batteries, circuits, electric tools, armor, jetpacks, wrenches/EU reader, LV machines, crop core).

## Dependencies between milestones
- Slice 1a (rendering core) is a prerequisite for every rendered block/machine (`PORT_PLAN.md`; `FEATURES.md`).
- Slice 2a (energy API+net) underpins Slice 2c (EU machines), 3a (storage), 5a–5d (generators/nuclear) (`STATE.md` gate ordering; `ARCHITECTURE.md`).
- Slice 2b (recipe API) underpins 1c/2c machines (`PORT_PLAN.md`).
- L-063a (ElectricItem core) underpins L-041a tools / L-031a armor / L-031b jetpacks / L-041b tools (`FEATURE_LEDGER.md`; `PORTING_STATUS.md`).
- Cross-slice rules: post-slice structural audit is mandatory before the next slice (`AUDIT.md` §Ritual; `PORT_PLAN.md` §Cross-slice rules).

## Required investigations (unresolved API/behaviour questions)
From `API_DELTA.md` §2 and `ASSUMPTIONS.md`/`FEATURE_LEDGER.md`/`RENDERING.md` (audit §H.2):
- `EntityBoat.Type` custom types — **TO VERIFY**.
- JEI 1.8.9 plugin API surface — **TO VERIFY**.
- Waila/Baubles 1.8.9 API surface — **TO VERIFY**.
- `FluidStack` NBT/tag accessors — **TO VERIFY**.
- Assumptions: A-02 (source-derived behaviour baseline, no live 1.10.2 reference), A-07 (SAVE COMPAT = no, ASSUMED), A-14 (client rows `UNVERIFIED-CLIENT`).
- Top-5 risks (`FEATURE_LEDGER.md`): L-010 sprite pipeline, L-004 main-thread scheduling, L-020 meta↔state, L-021/22 ticking, L-060/61 public API.
- 1.8.9 model-pipeline landmines (`RENDERING.md` §landmines; `MODEL-001`/`MODEL-002`/`MODEL-003`).

## Implementation scope (in / out of scope; exclusions)
- **Strategy:** port/adapt/reimplement/**stub**/**drop** per file (`FEATURE_LEDGER.md` §intro).
- **In scope:** all 1389 files assigned; rendering pipeline ported essentially as-is (`ARCHITECTURE.md` §A).
- **Deferred / not started:** `ChunkUpdater` (deferred, `ARCHITECTURE.md` §N); MV/HV + advanced machines; personal/trade/teleporters; misc blocks; terraformer blueprints; JEI/Waila/TOP/Baubles integration (`FEATURES.md` "not started"); crop remainder L-024b/c; machine sub-slices L-021d…; tools/armour remainder L-041c/L-031c (`PORTING_STATUS.md` lines 41–44).
- **Placeholder:** `FINAL_REPORT.md` ("*Placeholder. Completed at Phase 7 (after all approved slices).*").
- **Explicit gate:** "Do NOT start the next slice until the user approves" (`PORTING_STATUS.md` line 41).

> Milestone state is **status**, not verification — see `TESTING.md` and `docs\core\VALIDATION_AND_TESTING.md`. The FEATURES "done" vs TEST_MATRIX "todo" and L-000 ledger conflicts remain **open** (`staging\07_DOCUMENTATION_CONFLICTS.md` CONFLICT-041/042).
