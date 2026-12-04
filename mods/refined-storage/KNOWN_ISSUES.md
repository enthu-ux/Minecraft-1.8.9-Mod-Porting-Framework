# KNOWN_ISSUES — Refined Storage (Tree A)

## Existing bugs
- The tree has **no dedicated "Known bugs" section**. `PORTING_STATUS.md` states only "Blocked: none." plus a "known non-bugs" line — anything beyond that is `NOT STATED` (audit §F).
- Documented "known non-bugs" (by design / source-faithful), quoted from `PORTING_STATUS.md` heading `# PORTING_STATUS — Refined Storage 0.7.19 → 1.8.9`:
  > "Blocked: none. Known non-bugs: processor-gated recipes need solderer progression (by design); crafting_upgrade ModelBakery quirk (source-faithful); JEI search sync needs JEI installed (falls back cleanly)."
- The 1.9-only API remaps listed in `PORTING_LOG.md` `## Incompatibility register` items 2, 3, 5, 7 are marked "pending"/"verify per-feature" and their final resolution is not recorded (audit §H, §O.10).

## Known root causes
- M01 held-item bug: source screenshots showed silicon / quartz-enriched iron held flat/oversized because 1.8.9 `builtin/generated` lacks 1.9 implicit hand transforms; fixed by adding the vanilla `display` block (audit §G; `MODEL-018`).
- M04 crash: startup NPE `ModelLoader.setCustomModelResourceLocation (ModelLoader.java:1078)` ← `ClientProxy.preInit:60`; root cause = missing `registerBlock(RefinedStorageBlocks.CABLE)` (audit §G, §K.13).
- M05 missing GUI textures: multi-source `Copy-Item` into a non-existent `textures/gui/` silently misplaced files (first PNG landed as a file named `gui`) (audit §G, §M.4).

## Failed fixes
- None recorded as "failed fixes" for Tree A. The `PORTING_LOG.md` `## Incompatibility register` records the initial DROP→restore reversals for JEI/Storage Drawers/MFR, not failed technical fixes (audit §G, §I). Exact failed-fix list: NOT STATED.

## Unresolved problems
- Packet/message count 17 vs 19 remains an open documentation conflict (`UQ-BUILD-5`; audit §P.1) — needs `jar tf` of the built artifact.
- StorageDrawers/MFR integration status contradiction: `ARCHITECTURE.md` says StorageDrawers `DrawerStorage` and MFR `DeepStorageUnitStorage` were "DROPPED per user", while `PORTING_STATUS.md` M09 says Storage Drawers compat was "restored … deployed, gameplay test pending" (audit §P.2; `COMPAT-002`). This tree does not resolve it.
- `ARCHITECTURE.md` is stale (still says "17 packets" and DROPPED integrations) versus later `PORTING_STATUS.md`/`PORTING_LOG.md` (audit §Q.1).
- Gameplay of M03/M04/M06/M07/M09/M10 is unverified ("gameplay test pending"); the "Port complete" headline is not gameplay proof (audit §O.1; `staging/06` investigation item 4).
- A-vs-B authority (this tree vs `refined storage porting project\`) is UNRESOLVED and is **not** resolved in this file — see `staging/07_DOCUMENTATION_CONFLICTS.md` and `staging/06_UNRESOLVED_QUESTIONS.md` C13.
