# IMPLEMENTATION_NOTES — Applied Energistics 1 (AE1), 1.5.2 / rv14.dev2 → 1.8.9

> Slices 1–5 attempted; slices 4/5 client-pending. Notes below are implemented where a slice is CLOSED.

## Important implementation details
- **Block state:** metadata index → `PropertyInteger("variant",0,15)` + `createBlockState`/`getStateFromMeta`/`getMetaFromState`; `getActualState` visual-only (`ARCHITECTURE.md` #1).
- **Rendering:** JSON models + `ISmartBlockModel`; cable/controller as a single `AEMultiBlockModel` (3a); textures stitched into one atlas; non-JSON textures registered on `TextureStitchEvent.Pre` (`ARCHITECTURE.md` #2; `RENDERING.md`).
- **Cable two passes** (0.11 core + 0.18 sleeve; `isCovered`) — record `RENDER-011`.
- **Controller meter seam** → panel + overlay coplanar; opaque composited `controllerfront.png` — record `RENDER-012`.
- **Networking:** channel `AE`; slice 5 has 5 messages; handlers schedule world work on the main thread (`ARCHITECTURE.md` #3).
- **Lifecycle:** `@PreInit`→`@Mod.EventHandler`; `TickRegistry`→`ITickable` + `ServerTickEvent` (`ARCHITECTURE.md` #4).
- **Equipment/energy:** energy cell 200,000 ME; controller buffer 10000, drain `6 + cables/16`; relay 8,000 (`STATE.md` Slice 3b).

## Target API differences (1.8.9 vs source 1.5.2)
From `API_DELTA.md` §§1–17 and `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md` §B.1:
- `cpw.mods.fml.*`→`net.minecraftforge.fml.*` (≈310 imports) (§1).
- `ForgeDirection`→`EnumFacing`; `ChunkCoordinates`→`BlockPos`; `TileEntity.xCoord/yCoord/zCoord`→`getPos()` (§1) — records `TE-019`, `API-015`.
- `World.getBlockMetadata(x,y,z)` absent → derive from `IBlockState`; `AxisAlignedBB`/`Vec3` immutable (§1, §2) — record `TE-013`.
- `Icon`/`IconRegister`→`TextureAtlasSprite`/`TextureMap`; one stitched atlas — records `MODEL-011`, `MODEL-012`.
- Legacy packet stack → `SimpleNetworkWrapper`; handlers off-thread → `addScheduledTask` — records `NET-001`, `NET-002`.
- `Configuration.getBlock/getItem` (numeric ids) have **NO EQUIVALENT** → registry names (§7) — record `REG-015`.
- `ItemStack.writeToNBT` writes the inner item `id` as a registry-name String (SAVE_COMPAT = no) (§11) — record `TE-010`.
- `@PreInit/@Init/@PostInit`→`@Mod.EventHandler`; two event buses (`REG-008`) (§1/§7) — record `REG-009`.
- `IInventory` gained `removeStackFromSlot`/`openInventory`/`closeInventory`/`getField…`/`clear`; `ISidedInventory` uses `EnumFacing`; `onInventoryChanged`→`markDirty` (§1) — record `TE-019` context.
- **`Block.getRenderType()` is `-1` for `BlockContainer` unless overridden** (§1) — record `RENDER-002`.
- `PropertyInteger.create(String,int,int)` (§1).
- `FaceBakery` U convention requires reversing some sprite U rectangles (§17).
- `LayerHeldItem` extra 0.375 scale on `renderType == 2` ItemBlocks — record `ITEM-015`.
- **`getEffectiveSide()`** for single-player correctness (physical vs logical side) — record **`TE-008`**.
- **Blockstate `"model"` refs are relative to `models/block/`** — record **`MODEL-005`** (`API_DELTA.md` §9).
- 1.5.2 storage bus `IOBusCollision(0.1,…)`, level emitter `IOBusCollision(0.4,…)` (§14); `AppEngMultiItemBlock.getItemDisplayName` appends `" - " + AppEng.Colors.<colour>` for `IColoredMETile` (§14).

## Reusable framework references (docs/core, docs/reference, docs/subsystems)
Refer to, do not duplicate:
- `docs/core/TARGET_ENVIRONMENT.md` (baseline + absent-API list: Forge Energy, `RegistryEvent`, `ModelRegistryEvent`, `getUpdateTag`, `isGlobalRenderer`, `ItemColors`), `docs/core/VALIDATION_AND_TESTING.md` (build/reobf/deploy, labels), `docs/core/SOURCE_AUTHORITY.md` (deviations/conflicts).
- `docs/reference/MINECRAFT_1.8.9.md`, `docs/reference/FORGE_1.8.9.md`, `docs/reference/MAPPINGS_AND_API_DISCOVERY.md`.
- `docs/subsystems/RENDERING.md` (`RENDER-006` GlStateManager, `RENDER-011`, `RENDER-012`), `MODELS_AND_TEXTURES.md` (`MODEL-005`), `TILE_ENTITIES_AND_DATA.md` (`TE-008`), `NETWORKING.md` (`NET-001`/`NET-002`), `CLIENT_SERVER_SEPARATION.md`, `CONFIGURATION.md`.
- Extraction IDs: `TE-008`, `TE-010`, `TE-019`, `MODEL-005`, `MODEL-011`, `MODEL-012`, `RENDER-002`, `RENDER-011`, `RENDER-012`, `RENDER-006`, `NET-001`, `NET-002`, `REG-008`, `REG-009`, `ITEM-015`, `API-015`.

## Port-specific workarounds (labelled as workarounds)
- **Opaque composited texture for a static front; opaque backing behind dynamic overlays** ("Client fix 5"; grid-coloured backing) — replaces see-through item/front faces.
- **Two-pass 0.11 core + 0.18 sleeve** for the base cable (fix 2) — replaces a single-pass renderer.
- **`getEffectiveSide()`** guard for the single-player grid (`STATE.md` "Root-cause fix 3b-4"; record `TE-008`).
- **Interface re-declaration fix** — an interface re-declaring a vanilla-inherited method (`getWorld`→`func_145831_w`) threw `AbstractMethodError`; call through the correct owner (`STATE.md` "Crash fix 3b-5"; record `BUILD-010`).
- **Re-run the light engine on power change** for powered machines (fix 4).
