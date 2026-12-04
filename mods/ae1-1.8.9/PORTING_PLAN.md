# PORTING_PLAN — Applied Energistics 1 (AE1), 1.5.2 / rv14.dev2 → 1.8.9

> **Port not complete.** Slices 1–5 attempted; slices 6–11 not started; Phase 2/4 in progress.

## Porting milestones
Source: `PORT_PLAN.md` (11 slices); phase gates `STATE.md` / `PORTING_STATUS.md`.

| Slice | Scope (documented) | Status |
|---|---|---|
| 1 | bootstrap/identity/config/proxies/lang | **CLOSED / CLIENT-VERIFIED** (`FEATURES.md` row 1) |
| 2 | multi-block framework + quartz set (meta order preserved) | **CLOSED / CLIENT-VERIFIED** (`FEATURES.md` rows 2,3) |
| 3a | ME grid core + cables + controller | **CLOSED / CLIENT-VERIFIED** (`FEATURES.md` rows 4,5) |
| 3b | energy cell + power relay | **CLOSED / CLIENT-VERIFIED** (`FEATURES.md` row 6) |
| 4 | storage & cells | **code-complete + server-verified + deployed; CLIENT PENDING** (`FEATURES.md` rows 7,8) |
| 5 | terminals/GUIs/networking | **code-complete + server-verified + deployed; CLIENT PENDING** (`FEATURES.md` rows 9–11) |
| 6 | autocrafting | **NOT STARTED** — "waits for explicit approval" (`PORTING_STATUS.md` Next) |
| 7 | tools/grinder/TNT | **NOT STARTED** (`FEATURES.md` rows 12–23) |
| 8 | worldgen/dimension/spatial | **NOT STARTED** |
| 9 | P2P/quantum/facades | **NOT STARTED** |
| 10 | integrations | planned soft-depend/drop (`DEPENDENCIES.md`) |
| 11 | final packaging/report | **NOT STARTED** (Phase 6/7) |

## Dependencies between milestones
- Each slice's acceptance must pass before the next (project follows the vertical-slice rule; cf. the sibling 1.7.10 port's `PORT_PLAN.md` rule and `docs/core/PORTING_WORKFLOW.md`).
- Slice 4 (storage/cells) and slice 5 (terminals/GUIs/networking) are tested **together** (`STATE.md` HANDOFF).
- Slice 6 (autocrafting) depends on slice 5 networking and awaits explicit approval.
- Rendering deferrals (LampFX particles; quartz-glass frame renderer) gate visual acceptance (`FEATURES.md` row 3; `API_DELTA.md` §15).

## Required investigations (unresolved API/behaviour questions)
- **Phase 2 per-slice API sweep** not closed (`API_DELTA.md` §6 "IN PROGRESS"; `PORTING_LOG.md` Open) — Phase 3 plan "finalises when Phase 2 closes".
- **Client retest of slices 4+5** pending — **CONFLICT-130/134** unresolved (fix 3 vs 4 vs 5).
- **Artifact identity** — class/size/SHA conflicts (**CONFLICT-129/131/132**) must be settled against the built jar (`docs/core/VALIDATION_AND_TESTING.md` §4; records `BUILD-016`, `BUILD-020`).
- **Deobf caveats** — 124 SRG ids had client/server name conflicts (client name kept); 4 unmapped tokens (`API_DELTA.md` §5).
- **Rendering deferrals** — LampFX particles; tab/priority sub-GUIs; crafting-monitor jobs (slice 6); storage-monitor world render; wireless range extenders; most remaining 1.5.2 packets (`PORTING_STATUS.md` Known bugs).
- **Integrations** — each is "verify API" planned, not verified (`DEPENDENCIES.md`).

## Implementation scope (in / out of scope; exclusions)
- **In scope:** faithful AE1 1.5.2 port, slices 1–11.
- **Deferred:** slices 6–11; rendering-polish items; integrations (soft-depend/drop).
- **Preserved invariants:** `@Mod` id, resource domain, tile registry strings, NBT keys, GUI ids, packet discriminators, metadata meanings, recipe shapes, energy numbers (`ARCHITECTURE.md` Invariants).
- **Save compat:** cross-version **no** (`ASSUMPTIONS.md` §5).
- **Deviations logged:** AutoID + version-checker deviations (from `FEATURES.md` row 1).
