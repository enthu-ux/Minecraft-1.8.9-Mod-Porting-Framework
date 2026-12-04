# mods/ — individual mod documentation

Standardized per-mod port documentation. Each directory holds seven files:

| File | Contents |
|---|---|
| `STATUS.md` | versions, current status, milestones, blockers |
| `SOURCE_ARCHITECTURE.md` | original architecture, classes, dependencies, data flow, source locations |
| `PORTING_PLAN.md` | milestones, dependencies, investigations, scope |
| `IMPLEMENTATION_NOTES.md` | implementation details, target API differences, framework references, workarounds |
| `KNOWN_ISSUES.md` | bugs, root causes, failed fixes, unresolved problems |
| `TESTING.md` | build/runtime/dedicated-server/regression results, testing gaps |
| `DECISIONS.md` | decisions, reasons, alternatives, evidence |

**Rules:** every field is populated only from the frozen evidence in `staging/` (audit reports + extraction records). Missing information is written `NOT STATED`. An unfinished port is never marked complete. Port status and verification evidence are kept separate. Universal patterns are referenced, not duplicated (`docs/core/*`, `docs/reference/*`, `docs/subsystems/*`).

**Path note:** inside a mod's files, a bare `docs/<NAME>.md` (e.g. `docs/ARCHITECTURE.md`) refers to the **original mod's own documentation** under its source tree (e.g. `Friendly-Chests-1.8.9/docs/ARCHITECTURE.md`), **not** the framework's `docs/`. Framework documents use the qualified paths `docs/core/*`, `docs/reference/*`, `docs/subsystems/*`.

## Index

| Directory | Mod | Original → Target | Documented status | Verification |
|---|---|---|---|---|
| `refined-storage/` | Refined Storage (Tree A) | 0.7.19 / MC 1.9.4 → 1.8.9 | claims complete; several milestones "gameplay test pending" | contested |
| `refined-storage-porting-project/` | Refined Storage (Tree B) | 1.4.21 / MC 1.11.2 → 1.8.9 | Phase 4, Slice 5 in progress | build + deploy, client pending |
| `dartcraft/` | DartCraft | Beta 0.1.20 / 1.5.2 → 1.8.9 | M01–M04 done; M05–M10 awaiting test; M12 partial | contested |
| `ic2-classic/` | IC2 Classic (1.7.10 line) | 1.7.10 (JAR 1.2.6) → 1.8.9 | M01–M11 accepted; M12 pending | contested |
| `ic2-classic-1.10.2/` | IC2 Classic (1.10.2 line) | 1.10.2 (v2.6.800) → 1.8.9 | slices built/deployed; several remaining | contested |
| `actually-additions/` | Actually Additions | 1.11.2 r110 → 1.8.9 | early; M0 done; M1 slices r28–r31 | build, client pending |
| `thermal-expansion-classic/` | Thermal Expansion (Copy A) | 2.4.6.0 / 1.5.2 → 1.8.9 | slices 1–6 client-verified/closed | contested |
| `thermal-series/` | Thermal Expansion (Copy B) | 1.7.10R4.1.5 / 1.7.10 → 1.8.9 | machines + devices + dynamos committed; 1 open bug | contested |
| `mekanism/` | Mekanism | 1.7.10 → 1.8.9 | split status (STATE vs PORTING_STATUS) | build + server |
| `buildcraft/` | BuildCraft | 3.7.4 / 1.5.2 → 1.8.9 | 17 slices closed; slices 13/14 deployed after release | contested |
| `jei/` | JEI | 3.14.8 / 1.10.2 → 1.8.9 | Phase 4 batch implemented, uncommitted; all tests `untested` | build + server only |
| `extra-utilities/` | Extra Utilities | 1.2.12 / 1.7.10 → 1.8.9 | 15 milestones; M12/M13 contested; ~450 files not started | contested |
| `baubles/` | Baubles | 1.5.2 / 1.12.2 → 1.8.9 | "PORT DONE" vs log "AWAITING USER TEST" | contested |
| `friendly-chests/` | Friendly Chests | 1.12.2 → 1.8.9 (upstream version NOT STATED) | implemented/deployed; status self-contradictory | contested |
| `openblocks/` | OpenBlocks | 0.11.4 / 1.12.2 → 1.8.9 | 12 features completed; 29 blocks + ~30 items not started | contested |
| `offhand/` | Offhand backport | vanilla 1.9 → 1.8.9 | M0/M1 done; M2–M4 committed; M5 tuning; M6 not started | partial |
| `legacy-fixer/` | 1.8.9fix (Legacy Fixer) | fix project (mezz/NoPotionShift) → 1.8.9 | two event fixes; held-item coremod built then removed | partial |
| `logistics-pipes/` | Logistics Pipes | 1.5.2 → 1.8.9 | **plan only** (no implementation) | none |
| `tinkers-construct/` | Tinkers' Construct + Mantle | 1.7.10 → 1.8.9 | one feature implemented/deployed; Mantle embedded | build |
| `ae1-1.7.10/` | Applied Energistics 1 | 1.6.4 → 1.7.10 | phases 0/1/3 passed; slices 1–3 server-verified | server |
| `ae1-1.8.9/` | Applied Energistics 1 | 1.5.2 / rv14.dev2 → 1.8.9 | slices 1–3 client-verified; 4/5 retest pending | contested |

### Present in the workspace but not a 1.8.9 port (no port docs here)

`archive/ae2/` (AE2 1.7.10 + an AE3 1.8.9 fork, READMEs only), `Sophisticated Mods/` (1.19.x), `tom storage/` (1.16), `create/` (1.14), `carpentersblocks/`, and the decompiled reference trees. `brainstorming/` is a from-scratch reimplementation of 1.8.9 (worldgen/perf), not a Forge mod; see `staging/04_MOD_SPECIFIC_KNOWLEDGE.md`.

## Supporting evidence

- Inventory: `staging/00_DOCUMENTATION_INVENTORY.md`
- Per-mod audits: `staging/_audit/<mod>.md`
- Extraction records: `staging/extractions/` (cite record IDs)
- Analysis: `staging/01`…`staging/07`
