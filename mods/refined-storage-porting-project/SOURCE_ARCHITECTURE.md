# SOURCE_ARCHITECTURE — Refined Storage (Tree B)

> Tree B is independent of Tree A: source 1.4.21 on MC 1.11.2 → 1.8.9 (audit §B). Never merge with `mods/refined-storage/`.

## Original mod architecture
- Source: Refined Storage 1.4.21 on MC 1.11.2 (`refined storage porting project\refinedstorage 1.11.2\`). MOD_ID `refinedstorage` (audit §B).
- Source inventory (documented): "497 .java / 840 files"; "33 block classes + 30 item classes"; "27 containers + 25 GUIs + 30 packets"; assets "blocks ×29, models/block ×22, models/item ×54, textures ×223, lang ×8" (`STATE.md` `## Mission`; `FEATURE_LEDGER.md` L1/L2/L5/L8; `PORT_PLAN.md` `## Slice 2`) (audit §K.30).
- 1.8.9 adaptations are enumerated as 9 points in `ARCHITECTURE.md` (`# ARCHITECTURE.md — adaptations (Slice 1)`) (audit §I):
  1. Registration: `setRegistryName` gone → `BlockBase/ItemBase/ItemBlockBase.getName()` passed to `GameRegistry.registerBlock(block, null, name)`.
  2. BlockState: `BlockStateContainer.Builder` gone → `getStateProperties()` list accumulation; disk drive/manipulator use `ExtendedBlockState` with a mod-local `PropertyObject`.
  3. Energy: no `CapabilityEnergy` → `energy.EnergyStorageAdv` + RF 1.8 `IEnergyHandler` (tiles) / `IEnergyContainerItem` (items); Tesla/Forge Energy bridges deleted.
  4. Fluids: no fluid capabilities → classic side-aware `IFluidHandler`.
  5. Sync: vanilla `DataSerializer(s)` gone → mod-local `tile.data` interfaces + impls (same wire encoding).
  6. Containers: `PlayerContainerEvent` gone → open hooked in `GuiHandler.getServerGuiElement`, close in `ContainerBase.onContainerClosed`; tick listener on FML+Forge buses.
  7–9. Items/text/rendering collapses; rendering uses pass-through shells restored in Slice 5.

## Important classes and systems
- Energy: `energy.EnergyStorageAdv` (own fields, same CoFH math) (audit §C, §K.25; `ENERGY-003`/`ENERGY-010`).
- Fluids: `TileReader`/`TileWriter` implement classic `IFluidHandler` → channels `tankReader`/`tankWriter` (audit §C, §F).
- Sync: mod-local `TileData` shim; 30 packets (audit §C).
- Rendering: TRSR baked models, smart models, TESR fullbright; custom loader path with a `_smart` blockstate split (`disk_drive_smart`/`disk_manipulator_smart`) (audit §C, §G; `MODEL-024`).
- Integration: JEI plugin (9 files); Storage Drawers drawer specialization dropped in favour of the generic `IItemHandler` path (audit §C, §F).

## Dependencies (required/optional/embedded; licenses)
Per `DEPENDENCIES.md` (`# DEPENDENCIES.md (Slice 1)`) and audit §K:
- Target baseline (required): MC 1.8.9, Forge 11.15.1.2318, MCP stable_22, JDK 8, FG 2.1, Gradle 2.7.
- JEI 1.8.9 2.28.18.186 — `deobfProvided` compile-only, `after:JEI` load order; RESTORED 2026-10-09 as soft-dep (`COMPAT-004`).
- RedstoneFlux API 1.8 (`cofh.api.energy`, 12 files) — EMBEDDED as the energy bridge; **LGPLv3**, attribution kept (`ENERGY-008`).
- Tesla 1.3.0 — DROPPED (user decision) (`COMPAT-005`).
- MCMultiPart 2.0 — DROPPED (user decision).
- OpenComputers — DROPPED (user decision).
- Storage Drawers — drawer specialization dropped (generic `IItemHandler` path covers drawers) (audit §F item 8; `COMPAT-002`).
- Licence: Refined Storage MIT (`refinedstorage 1.11.2\LICENSE.md`; audit §A).

## Mechanics and data flow
- Capability-centric storage network; controller/grid handled through `forge.common.capabilities.*` (present at class level) with the item-handler capability wrapped for players (audit §K; `ENERGY-007`; `GUI-006`).
- Energy flows through the embedded RF bridge; `EnergyStorageAdv` decoupled from cofh to survive classpath skew (audit §G, §K.24–26).
- Sync uses mod-local `TileData` wire encoding; chunk packets carry only `writeToNBT`, so derived disk state is persisted in `write()`/`read()` and the client is re-rendered via `markBlockRangeForRenderUpdate` from `onDataPacket` (audit §G, §K.7/8; `TE-005`, `NET-009`).
- Reader/writer fluid IO substitutes capability fan-out with facing-gated classic `IFluidHandler` (audit §K.32).

## Important source locations
- Original source (read-only): `refined storage porting project\refinedstorage 1.11.2\` (audit §A).
- Port tree and docs: `refined storage porting project\refinedstorage-1.8.9\`; `refined storage porting project\PORTING\` (audit §A).
- Evidence directory: `refined storage porting project\PORTING\evidence\` (`source-imports.txt` 206 lines, `missing-classes.txt`, `server-boot.txt`, `client-load.txt`, `build-proof.log`, jar `.sha256`) (audit §A, §J).
- Vendored RF reference copy: `refined storage porting project\RedstoneFlux-API-1.8-master\` (audit §A).
