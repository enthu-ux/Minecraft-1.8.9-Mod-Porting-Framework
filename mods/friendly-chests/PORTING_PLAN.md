# PORTING_PLAN — Friendly Chests
## Porting milestones
Sessions 1–12 as logged in `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` (summarised in `staging/_audit/baubles-friendlychests.md` §C–§E):
- Sessions 1–3 — establish 1.12.2 source, scaffold, explicit `ChestType`-blockstate design, ASM/AT surface; fix 43 compile errors from 1.8.9 API gaps.
- Session 4 — fix private `@Mod` constructor crash (public required).
- Sessions 5–6 — client render of doubles; AT on `TileEntity.field_145847_g`.
- Sessions 7–11 — migration fixer (pairing), registration bug, clean-fixture verification.
- Session 12 — "all checks passed": full matrix green.
- Sign-off: "Awaiting explicit feature sign-off per scope rules."

## Dependencies between milestones
- Scaffold → ASM/AT → placement/merge (Sessions 1–3).
- Migration (Sessions 8–11) depends on the coremod registration path; the `register(Class)` bug (Session 9) had to be fixed before migration could run at all.
- Client render (Session 6) depends on the AT widening the raw metadata field.

## Required investigations (unresolved API/behaviour questions)
Per `docs/KNOWN_ISSUES.md` (and `staging/06_UNRESOLVED_QUESTIONS.md` UQ-TE-*):
- `correctFacing`: whether the vanilla 1.8.9 facing fixup needs a TYPE-aware variant (summarised item 4; `docs/ARCHITECTURE.md` §5).
- `shouldRefresh` for modded `BlockChest` subclasses: non-vanilla TEs use state-inequality → TYPE-only change would wipe inventory without the hook (item 5; `TE-002`).
- Client state-mapper ignore: the added property may still need a `StateMap` ignore for the blockstate JSON variants (item 6).
- Migration residual risks: (a) chunk-border straddle stays split; (b) crash between pairing and autosave can re-pair a legit pair + an adjacent intentional single; (c) parallel-axis pre-mod pairs adopt a perpendicular facing (item 7).

## Implementation scope (in / out of scope; exclusions)
- In scope: vanilla chests + `BlockChest` subclass support; explicit `ChestType` blockstate; migration of pre-existing doubles; trapped chests (`new BlockChest(1)`, same class); break-one-half.
- Out of scope / not planned: per-mod ASM for Atum/Quark/Lootr/CarryOn (no 1.8.9 targets; `MIXIN-009`; CONFLICT-021); Atum-on-1.8.9 support "possible but not planned" (`docs/KNOWN_ISSUES.md` item 3); non-`BlockChest` chest mods need per-mod ASM (item 2).
- Distribution: strictly private pending jbRedwards' permission (`docs/KNOWN_ISSUES.md` §Blockers).

> Contradictions are catalogued in `staging/07_DOCUMENTATION_CONFLICTS.md` §1.3 (CONFLICT-016…021) and not resolved here.
