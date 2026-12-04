# KNOWN_ISSUES — Thermal Expansion (Copy B, "archive / Thermal Series")

> Copy B: TE 1.7.10R4.1.5 (4.1.5), MC 1.7.10 → 1.8.9. Source tree `archive\thermal series\`.
> Audit `staging\_audit\thermal-expansion.md`; conflicts in `staging\07_DOCUMENTATION_CONFLICTS.md`. Contradictions are recorded, not resolved.

## Existing bugs
- **White-dot shimmer at fluid-window seams:** PARKED as documented-open ("user order 2026-09-22, may return later"); prime suspect open: environmental/driver-level — `PORTING_STATUS.md` §5; `SESSION_HANDOFF.md` §5.
- "Transposer running face: CLOSED 2026-09-22" (resolved; listed under known bugs) — `PORTING_STATUS.md` §5.
- "Cell item brightness/trim: CLOSED 2026-10-24" — `PORTING_STATUS.md` §5.
- Runtime crash reports present (5) in `ThermalExpansion-1.8.9\run\crash-reports\`; e.g. `crash-2026-09-22_18.17.02-server.txt` shows `NoClassDefFoundError: cofh/thermalexpansion/test/TestPrecipExtruder` from `ThermalExpansion.java:147` (a dev-harness leftover, not a shipped bug). Not referenced in any prose doc — audit §F.

## Known root causes
- B-FRAME: any model with both `parent` and `elements` throws `JsonParseException("...found both")` in the Forge 1.8.9 `ModelBlock.Deserializer` — `PORTING_LOG.md` §"2026-09-08 — Session 3"; `MODEL-001`.
- B-INV: `getMetaFromState` returning a constant 0 collapsed 8 states onto one global id (chunk corruption) → fixed with a bijective 0–7 mapping — same section.
- TESR overlay F3+A flicker → replaced by baked two-pass `BakedMachineModel` (TESR frame-lag is unfixable in a TESR) — `RENDERING.md` §R5; `RENDER-021`.
- GUI energy short-truncation (S31) → capacity+energy split across 4 bars, capacity first — `SESSION_HANDOFF.md` §6; `NET-005`.
- Energy NBT load-clamp (up-tier data loss) → restore capacity first — `PORTING_STATUS.md` §6; `ENERGY-006`.
- Accumulator rain: Forge `getTopSolidOrLiquidBlock`/`canSeeSky` incorrect → direct column scan — `PORTING_STATUS.md` §6.
- FML `RecipeSorter.getPriority()` infinite-hang on unregistered recipe classes → `RecipeSorter.register` for every custom `IRecipe` — `SESSION_HANDOFF.md` §6.
- Cell item all-Creative metadata collapse (damageable item → `ItemModelMesher.getMetadata` returns 0) — `SESSION_HANDOFF.md` §6.
- Cell item GUI orientation mismatch (`R_x(210)*R_y(-45)` vs `R_x(210)*R_y(-135)`) → `display.gui.rotation [0,90,0]` — `SESSION_HANDOFF.md` §6.
- Cell item tint via `getColorFromItemStack` (RenderItem overwrites vertex colours) — `SESSION_HANDOFF.md` §6; `ITEM-011`.
- RF-API `EnergyStorage.setCapacity` `NoSuchMethodError` (cross-mod classpath clash) — see "Unresolved problems".

## Failed fixes
- All-tin frames RETIRED; B-INV and B-HELD outcomes SUPERSEDED by the session-4 rebuild; "Tabs absent by design" SUPERSEDED by session 5 — `PORTING_STATUS.md` §5.
- "NO defect" rounds investigated and closed as non-defects (Session 10 trim thread; Session 3 round 2 "placeable frames"; Session 14 white dots) — audit §M.
- Stale-deploy rounds recurred ("the deployed jar was stale (my fault)", Session 14 round 4; "stale incremental build shipped old diag", Session 10 round 13) — audit §M.
- "Fixed the WRONG files" (Session 7 round 2: "live models found via getModelName") — audit §M.
- Frame/trim misrender cost multiple rounds before `BakedMachineModel` — `RENDERING.md` §R5; audit §M.
- **Two different stated fixes** for the `EnergyStorage.setCapacity` symptom: `FIX_SUMMARY.md` (reflection fallback in `TileMachineBase.applyClientEnergy()`) vs `PORTING_STATUS.md` §6 (`EnergyStorageAdv` subclass) — `staging\07` CONFLICT-126; `ENERGY-005` vs `ENERGY-010`; **not resolved**.

## Unresolved problems
- White-dot shimmer (documented-open; may return) — `PORTING_STATUS.md` §5.
- Which RF fix shipped (reflection vs `EnergyStorageAdv`) — `staging\07` CONFLICT-126; `06_UNRESOLVED_QUESTIONS.md` UQ-ENERGY-2.
- Energy-cell bar count "16" vs "bars 20–25" — `staging\07` CONFLICT-122; `06_UNRESOLVED_QUESTIONS.md` UQ-NET-2/UQ-API-6.
- Dynamo status COMPLETE vs IMPLEMENTED vs pending user verification — `staging\07` CONFLICT-123.
- Deploy instance `1.8.9(6)` (log) vs `1.8.9` (D13) — `staging\07` CONFLICT-125.
- `FEATURES.md` `[?] NEEDS INVESTIGATION` items (Pump, Extender, Workbench-false proxy, ChunkLoader/Lexicon; Miner "appears unregistered/dead") — audit §H.
- `RENDERING.md` R4/R9/R13 unresolved approach decisions — audit §H.
- `FIX_SUMMARY.md` states no mod version or date — audit §Q.
- Framework references: `docs\subsystems\ENERGY_AND_CAPABILITIES.md` (`ENERGY-005`/`ENERGY-006`), `docs\subsystems\RENDERING.md` (`RENDER-021`), `docs\core\VALIDATION_AND_TESTING.md` §7.
