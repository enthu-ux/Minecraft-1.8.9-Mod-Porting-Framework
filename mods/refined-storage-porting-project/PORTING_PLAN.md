# PORTING_PLAN — Refined Storage (Tree B)

> Transcribed from `PORT_PLAN.md` (v1), `PORTING_STATUS.md` and `STATE.md` via audit §C–§E. Tree B is explicitly **incomplete**; this plan records what remains.

## Porting milestones
Phase structure (Phase 0–6) implemented as Slices:
| Phase / Slice | Documented result | Verification |
|---|---|---|
| Phase 0 preflight | done | Phase 0 gate PASSED 2026-10-05 (audit §E, §J) |
| Phase 1 ledger (all 497 classes + resources in rows L0–L9) | done | `ASSERTED`/plan gate |
| Phase 2 class-level API delta (206 imports mapped) | done | `ASSERTED` (`API_DELTA.md`) |
| Phase 3 plan + test matrix | user-approved (plan-approval conflict, audit §P.10) | `ASSERTED` |
| Slice 1 — scaffold + foundation | builds GREEN, reobf verified, dev server boots, deployed (hash-verified); user-approved | `BUILD_VERIFIED` + `SERVER_VERIFIED` + `USER_ATTESTED` |
| Slice 2 — blocks/items/assets | user-verified + committed | `USER_ATTESTED` |
| Slices 3+4a+4b — tiles/sync, containers/GUIs/recipes/storage | USER-VERIFIED in Prism and COMMITTED (conflict: `STATE.md` says user test pending, audit §P.11) | `USER_ATTESTED` (contested) |
| JEI support (new scope) | all 9 integration files ported | `BUILD_VERIFIED`; awaiting user retest with/without JEI |
| **Slice 5 — meshes/TESR/tinting** | **IN PROGRESS**; built + deployed mapped; drive disks unconfirmed; "tree is dirty" | statically verified only (`PARTIALLY_VERIFIED`) |
| Slice 6 — events/keybind + worldgen check + polish/docs/packaging (incl. `FINAL_REPORT`) | NOT STARTED | `UNVERIFIED` |
| Phase 5 verification | NOT STARTED | `UNVERIFIED` |
| Phase 6 packaging | NOT STARTED | `UNVERIFIED` |

## Dependencies between milestones
- Slice 1 (scaffold + registration/lifecycle) precedes all later slices.
- Slice 2 (blocks/items/assets) precedes slices 3/4.
- Slices 3+4a+4b (tiles/sync, containers/GUIs/storage) precede Slice 5 rendering.
- Energy decoupling (`EnergyStorageAdv`) and the RF bridge are prerequisites for controller/grid behaviour.
- JEI is a soft dependency added on top of the completed slices.
- Slice 5 must resolve drive-disk rendering before Slice 6 and Phase 5 (`STATE.md` `## Next action`) (audit §E).

## Required investigations (unresolved API/behaviour questions)
From `ASSUMPTIONS.md` `## Open blocking questions for user` (7 items, never struck) and audit §H, `staging/06`:
1. SCOPE: full parity vs explicit feature list? (defaulted, not confirmed) (`UQ-ENERGY-8`).
2. SAVE COMPAT: must 1.11.2 worlds load? (assumed no).
3. Permission basis: "I am the author" / "have written permission" / relying on MIT license? (open; Phase 0 0a "PASSED (provisional)") (audit §O.7).
4. Integrations for 1.8.9 (JEI / Tesla / MCMultiPart / OpenComputers): keep as soft-deps where 1.8.9 builds exist, else stub? (defaulted, not confirmed) (audit §O.12).
- Drive-disk visibility (`UQ-BUILD-12`, `UQ-NET-3`): was the render ever user-confirmed after the fix? Requires a fresh user retest against the confirmed size/hash (audit §O.3, §O.4).
- Initial capability-availability risk "UNVERIFIED" was never explicitly closed with a quoted runtime test (`UQ-ENERGY-4`; audit §O.6, §P.9).
- Source version 1.4.21 not corroborated by the changelog (audit §O.5).
- RF classpath-order claim needs a classpath dump (`UQ-ENERGY-3`, `UQ-BUILD-6`).

## Implementation scope (in / out of scope; exclusions)
- In scope: blocks/items/assets, tiles/sync, containers/GUIs/recipes/storage, energy (mod-local + RF bridge), fluids (classic `IFluidHandler`), JEI soft-dep, Slice-5 rendering (in progress), Slice 6 events/keybind/polish.
- Out of scope / dropped per user decision: Tesla, MCMultiPart, OpenComputers (`COMPAT-005`). Storage Drawers drawer specialization dropped in favour of the generic `IItemHandler` path (audit §F item 8).
- No runtime baseline of the original 1.11.2 mod was run; "waive to source-derived parity" proposed (`STATE.md` gate 0d; audit §O.8).
