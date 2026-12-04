# PORTING_PLAN — IC2 Classic (1.7.10 line)

Source of record: `ic2 classic\MILESTONES.md` (15-milestone plan, binding workflow), `PORTING_STATUS.md`, `HANDOFF.md`, the `M*_FEASIBILITY.md` files, and audit `staging\_audit\ic2-classic.md` §C.1/§D.1/§E.1/§I.1/§Q.

## Porting milestones
The plan is a **15-milestone** sequence (`MILESTONES.md`; audit §A.1). Documented state per milestone:

| Milestone | Scope (as documented) | Documented state |
|---|---|---|
| M01 | bootstrap/config/module-lockdown | APPROVED (commit `ce0d17a`) |
| M02 | atlas/audio/client infra | APPROVED |
| M03 | custom network stack | APPROVED |
| M04 | energy net + wiring/cables/storage/transformers/pads/luminator | APPROVED |
| M05 | generators incl. render-only nuclear placeholder | APPROVED |
| M06 | basic processing machines/recipes/upgrades | APPROVED |
| M07 | fluids/cells/fluid machines | APPROVED |
| M08 | advanced machines + scrapbox | APPROVED |
| M09 | nuclear reactors/chambers/planner/enricher | APPROVED (commit `c4c2d45`) |
| M10 | crops | ACCEPTED (also recorded "Phase B code-complete"; retest conflict — see below) |
| M11 | tools/handhelds/vehicles | ACCEPTED |
| M12 | armor, wearables & protection | Phase-B code-complete; **USER TEST PENDING** |
| M13 | world/gen/construction/explosives | Phase A complete; verdict **FEASIBLE**; no code |
| M14 | (defined in `MILESTONES.md`) | NOT STATED as started |
| M15 | (defined in `MILESTONES.md`) | NOT STATED as started |

Plus a superseding 2026-11-30 **TESR→baked rendering migration** for machines/generators/pads/storage/cables (`ic2 classic\RENDERING_MIGRATION.md` §Slices; audit §C.1).

## Dependencies between milestones
- M04 (energy net) is the substrate for M05–M09 machines/reactors (`PORTING_STATUS.md`; `KNOWN_ISSUES.md` §M04/§M05).
- M06 recipe/upgrade framework feeds M07 (fluid machines) and M08 (advanced machines) (`KNOWN_ISSUES.md` §M06–§M08).
- M09 nuclear depends on M05 generators and M06 machine framework (`KNOWN_ISSUES.md` §M09).
- M12 depends on M02 rendering + M01 item/armour registration (`KNOWN_ISSUES.md` §M12).
- The 2026-11-30 rendering migration is a **cross-cutting** dependency laid over the completed rendering of M04–M12 (`RENDERING_MIGRATION.md`).
- M13 (world/explosives) is independent of the machine chain; depends on M04 (blocks/energy) only (`M13_FEASIBILITY.md`).

## Required investigations (unresolved API/behaviour questions)
From `KNOWN_ISSUES.md` §Investigation-phase and `M13_FEASIBILITY.md` (audit §H.1):
- #2 `?` Exact TE↔block assignment for `BlockMachine` vs `BlockMachine2`.
- #6 `?` Identify the one `Village`-touching file (trading? M15).
- #13 `?` `IC2.java:1471` `gregtech` oredict-circuit branch — "keep as-is".
- #11 `!` Sprite atlas is the largest behaviour risk; #12 `!` `ru_RU.lang` completeness diff.
- U-items U1–U14 (`M04_RECOVERY.md` §8; §M04 U-status "PARTIAL: U2 ... U3").
- M13 E-items E1–E10 need user sign-off; E8 Barrel `enforceUndetailed` condition flagged, default "flag in PORTING_LOG; do not silently change".
- Cursor-invisible-in-IC2-GUIs bug: OPEN, no log trace (`KNOWN_ISSUES.md` §M04).

## Implementation scope (in / out of scope; exclusions)
- **In scope:** faithful 1:1 port of the 1.7.10 source, mechanical API swaps only, obvious bugs fixed with `// FIX` markers (`HANDOFF.md` §4 rules 2–3; audit §I.1).
- **Explicitly out / placeholder:** nuclear generator rendering is a render-only placeholder (M05); M13 world/construction/explosives is Phase-A only.
- **Exclusions / rejected choices:** the baked-cable prototype was **REJECTED** verdict C (keep TESR) (`M04_CABLE_BAKED_MODEL_FEASIBILITY.md` §I; `RENDER-020`); the 2026-11-30 migration later adopted `ISmartBlockModel` for cables/machines using the 1.10.2 backport mechanism (`RENDERING_MIGRATION.md`; audit §Q).
- **Not started:** M14/M15.

> Milestone state here is **status**, not verification. See `TESTING.md` and `docs\core\VALIDATION_AND_TESTING.md` for the evidence labels. The M12 Phase A-vs-B and M10 accepted-vs-retest conflicts remain **open** (`staging\07_DOCUMENTATION_CONFLICTS.md` CONFLICT-035/036/040).
