# SOURCE_ARCHITECTURE — Applied Energistics 1 (AE1), 1.6.4 → 1.7.10

> Populated from `ae1\port-1.7.10\PORTING\`. Target is **1.7.10**, not 1.8.9 — API facts differ from the framework baseline.

## Original mod architecture
- **Identity:** Applied Energistics 1, source 1.6.4 (`rv14.finale3`) decompiled from a jar (547 Java files; 7,511 SRG replacements).
- **Packages preserved:** `appeng.*`, class names, TE registry strings, NBT keys, config keys, unlocalized names, and the `AE` channel are kept; renames only when forced, each logged (`ARCHITECTURE.md` §Package/source identity, lines 112–117).
- **Multi-block model:** **four** metadata multi-blocks — `blockMulti`, `blockMulti2`, `blockMulti3`, `blockWorld` — with metadata 0–15 (`ARCHITECTURE.md` lines 22–26), preserved via `AppEngMultiBlock`/`AppEngSubBlock` and `GameRegistry.registerBlock(block, ItemBlock.class, name)`.
- **Asset namespace:** `appeng`, although the mod ID is `AppliedEnergistics` (`RENDERING.md` lines 24–26).

## Important classes and systems
- **Vertical slices:** 1 = scaffold; 2 = multi-block framework + metadata order + quartz set; 3 = reduced ME grid, cables, controller, power. Slice 3 counted **54 classes** (`evidence\slice3_artifact.txt`).
- **Multi-block metadata orders (preserved):**
  - `blockWorld` order 0–9 (`STATE.md` lines 60–62).
  - `blockMultiA` 16-slot order (`PORTING_LOG.md` lines 85–88); slice 2 materials item = 33 metas (`FINAL_REPORT.md` lines 19–21).
  - Controller buffer 10000 ME; drain `6 + cables/16` per tick (`STATE.md` line 83).
- **Rendering:** keeps the **legacy** pipeline — ISBRH/TESR/`IItemRenderer`; **no JSON blockstate/models** ("those do not exist in this target") (`ARCHITECTURE.md` lines 55–56; `RENDERING.md` lines 19–20).
- **Networking:** `SimpleNetworkWrapper` with a **tick-drained server queue** because there is no `MinecraftServer.addScheduledTask` in 1.7.10 (`ARCHITECTURE.md` lines 71–84; `API_DELTA.md` §E; `PORTING_LOG.md` D002).
- **Coremod/optional integrations:** local stubs + `Loader.isModLoaded`; ASM "retained only if a verified 1.7.10 `IClassTransformer` path is required" (`ARCHITECTURE.md` lines 94–102).

## Dependencies (required/optional/embedded; licenses)
- **Optional integrations:** ~15–16 optional mods (`DEPENDENCIES.md`); packaging + compatibility contract; integrations are **stubbed/deferred** (`FINAL_REPORT.md` line 29; `DEPENDENCIES.md`).
- **Embedded/vendored:** `NOT STATED` for AE1 (no RF/vendored API is recorded for this port).
- **Licenses:** `reference\1.7.10-src\lgpl-3.0.txt` present (MCP/reference tree); AE1 mod permission basis **"Not stated"** (`ASSUMPTIONS.md` §Behavioural; audit §B). Legal/private-use flagged (`STATE.md` §Blockers).

## Mechanics and data flow
- **Config:** numeric block/item IDs become **inert** (`ARCHITECTURE.md` lines 30–34; `PORTING_LOG.md` D001).
- **World/storage dimension:** high-risk, deferred to the spatial-storage slice (`ARCHITECTURE.md` §World/storage dimension, lines 104–110).
- **Save compatibility:** a raw 1.6.4 world is **not promised to load**; no 1.6.4 test world available (`ASSUMPTIONS.md` §Mission parameters line 22).
- **Unmapped token:** one unmapped token `field_82253_i` → `field_146123_n`/`hovered` (§H).

## Important source locations
- Port docs: `ae1\port-1.7.10\PORTING\` (STATE, PORTING_STATUS, PORTING_LOG, TEST_MATRIX, PORT_PLAN, API_DELTA, ARCHITECTURE, ASSUMPTIONS, DEPENDENCIES, RENDERING, FINAL_REPORT, FEATURE_LEDGER).
- Evidence: `ae1\port-1.7.10\PORTING\evidence\` (30 files).
- Decompiled reference: `ae1\ae1 decompiled`; `reference\1.7.10-src\`.
- Audit: `staging/_audit/lp-tinkers-ae1.md` Project 3 §A–Q.
