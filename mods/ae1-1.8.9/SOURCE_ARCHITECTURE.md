# SOURCE_ARCHITECTURE — Applied Energistics 1 (AE1), 1.5.2 / rv14.dev2 → 1.8.9

> Populated from `archive\Applied Energistics 1\AE-1.8.9\PORTING\` and the audit.

## Original mod architecture
- **Identity:** AE1 `rv14.dev2` (MC 1.5.2), mod ID `AppliedEnergistics`, resource domain `appliedenergistics`, coremod id `AppliedEnergistics-Core` (1.6.4/1.5.2; `staging/_audit/ae1-189.md` §K).
- **Scale:** **574 classes + 277 resources** (`FEATURE_LEDGER.md`; `STATE.md` Phase 1 evidence); **38 tile registrations, 23 packet classes** (Phase 1).
- **Multi-blocks (4, metadata 0–15):** `blockMultiA`, `blockMultiB`, `blockMultiC`, `blockWorld`; metadata meanings preserved (`STATE.md` Slices 2/3a/3b/4/5).
- **Invariants preserved:** `@Mod` id, resource domain, tile registry strings, NBT keys, GUI ids, packet discriminators, metadata meanings, recipe shapes, energy numbers; client-only classes isolated (`ARCHITECTURE.md` Invariants).

## Important classes and systems
- **Rendering:** 1.5.2 ISBRH/IIcon removed → JSON models + `ISmartBlockModel` + TESR where needed; slice 3a implements cables + controller as a single `AEMultiBlockModel` (smart baked model, no TESR) (`ARCHITECTURE.md` #2; record `RENDER-011`).
- **Cable rendering (two passes):** 0.11 coloured (or `MECableClear` when uncoloured) core + 0.18 `MECable` sleeve that appears only next to a non-cable node (`isCovered`) — record **`RENDER-011`**; `staging/extractions/03_rendering_tesr.md`.
- **Preserved metadata orders:** `blockMultiA` (7 coloured cables + controller); `blockMultiB` (storage bus B9, IO port B10, crafting monitor B11, storage monitor B12, colourless cable meta 14, fuzzy bus B15); `blockMultiC` (5 cell, 6 relay); `blockWorld` 0–9 (`STATE.md` Slices 2/3a/3b/4/5).
- **Cell NBT keys preserved:** `it/ic/#n/@n/PF/PF#n/PN/FP/fz/wb`; drive `#n`+`r`+`priority`; chest `storagecell`/`buffer`/`rotation`/`priority` (`PORTING_LOG.md` Slice 4).
- **Energy numbers:** energy cell 200,000 ME; controller buffer 10000 and drain `6 + cables/16` per tick; relay buffer 8,000 (`STATE.md` Slice 3b).
- **Networking:** channel `AE` kept; `SimpleNetworkWrapper`; slice 5 has 5 messages; handlers schedule world work on the main thread (`ARCHITECTURE.md` #3; `API_DELTA.md` §2; record `NET-001`/`NET-002`).
- **Lifecycle:** `@PreInit`→`@Mod.EventHandler`; `TickRegistry`→`ITickable` + `ServerTickEvent` (`ARCHITECTURE.md` #4).

## Dependencies (required/optional/embedded; licenses)
- **Optional integrations:** 13 integrations (`DEPENDENCIES.md`), all "Action (planned)" (soft-depend/drop) (`staging/_audit/ae1-189.md` §E).
- **Embedded/vendored:** `NOT STATED` in the AE1-1.8.9 docs.
- **Licenses:** `...\PORTING\reference\forge-1.8.9-src\lgpl-3.0.txt` (reference tree). AE1 permission basis **"Not stated"**; no licence file; private-use only until user confirms (`ASSUMPTIONS.md` §6; `README.md` line 8; `STATE.md` Blockers 1).

## Mechanics and data flow
- **Block state:** metadata index → `PropertyInteger("variant",0,15)` with `createBlockState`/`getStateFromMeta`/`getMetaFromState`; `getActualState` for **visual state only, never identity** (`ARCHITECTURE.md` #1; `API_DELTA.md` §2).
- **Rendering:** JSON models, `ISmartBlockModel`, TESR; textures stitched into one atlas; non-JSON textures registered at `TextureStitchEvent.Pre` (`ARCHITECTURE.md` #2; `RENDERING.md`).
- **Inventory:** `IInventory` gained methods; `ISidedInventory` uses `EnumFacing`; `onInventoryChanged`→`markDirty` (`ARCHITECTURE.md` #5).
- **Save compat:** cross-version **no** (`ASSUMPTIONS.md` §5; record `TE-010`).
- **Model-ref rule:** blockstate `"model"` refs are relative to `models/block/` — record **`MODEL-005`** (`API_DELTA.md` §9; `staging/extractions/02_models_blockstates_textures.md`).

## Important source locations
- Status/handoff: `archive\Applied Energistics 1\AE-1.8.9\PORTING\STATE.md`.
- Plan: `...\PORT_PLAN.md`; parity `...\FEATURES.md`; ledger `...\FEATURE_LEDGER.md`.
- API delta (authority): `...\API_DELTA.md` §§1–17.
- Rendering: `...\RENDERING.md`; log `...\PORTING_LOG.md`; evidence `...\evidence\*`.
- Reference source (read-only): `archive\Applied Energistics 1\Applied Energistics 1.5.2\`.
- Audit: `staging/_audit/ae1-189.md` §A–Q.
