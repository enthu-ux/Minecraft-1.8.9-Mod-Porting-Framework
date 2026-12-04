# IMPLEMENTATION_NOTES — Extra Utilities

> Mod-specific implementation detail. Universal 1.8.9/Forge facts and recipes are **referenced, not duplicated**: `docs/core/*`, `docs/reference/*`, `docs/subsystems/*`. Evidence: `staging/_audit/extrautilities.md` §C/§I/§K/§N; records `MODEL-*`, `RENDER-014/015`, `TE-004/011/015`, `API-008`, `WORLDGEN-017`, `NET-006`, `ITEM-014/016`.

## Important implementation details
- **Baked-vs-TESR policy:** static axis-aligned geometry → baked block/item JSON models, **no TESR**; TESR retained only for animation/overlays (enchanted-spike glint, angel-ring wings) — `RENDERING.md` line 3 and per-module §Layer/§Decision; `RENDER-001`.
- **Custom geometry:** XU2 spike construction = thin base slab + 4 single-sided triangular fins, discrete slab shades (0.5/1.0/0.8/0.8/0.6/0.6), continuous fin shade `a2*0.6+b2*0.75+0.25b+c2*0.8` — `PORTING_LOG.md` M3g.
- **Drum capacities:** 256,000 mB (iron) / 65,536,000 mB (bedrockium); comparator = `amount*14/capacity` floor + 1 — record `TE-015`; `PORTING_LOG.md` M15.
- **Item model registration** at end of preInit via `ModelLoader`; dynamic models at `ModelBakeEvent` — `PORTING_LOG.md` M1 item 15, M3b, M15 item 2 (cf. `MODEL-020`).
- **Event handlers registered by instance** on `MinecraftForge.EVENT_BUS` (class registration silently fails) — `PORTING_LOG.md` M1 item 14; `REG-007`.
- **TE sync:** `getDescriptionPacket`/`onDataPacket` full `writeToNBT`; `markDirty()` + `markBlockForUpdate(pos)` — record `TE-004`.
- **Persistence:** filing-cabinet drops carry `item_no`/`item_i`/`Size`; drum contents in NBT `tank`/`capacity`; drum pickup via stick/sneak-wrench retains contents — record `TE-011`.
- **Process:** one feature (or user-ordered bundle) per milestone; build GREEN → reobf `javap` verification → jar contents check → jar SHA256 + Prism hash match → in-game user checklist — `staging/_audit/extrautilities.md` §J.

## Target API differences (1.8.9 vs source 1.7.10 / secondary 1.12.2)
Mod-specific deltas exercised (from `staging/_audit/extrautilities.md` §K; general facts in `docs/reference/MINECRAFT_1.8.9.md`):
- `IIcon`/`registerBlockIcons`/`getIcon` → JSON models; only JSON-referenced textures get stitched — M3c.
- Render layer must be set (`getBlockLayer()=CUTOUT`) or transparent sprite texels render opaque — M1 item 12, M4 item 3 (`RENDER-015`).
- `getBlockState`/`IBlockState`, `BlockPos`, `EnumFacing` replace `world.getBlock`/`ForgeDirection` — M1 item 4.
- New `IInventory` methods required (`getName/hasCustomName/getDisplayName/getField/setField/getFieldCount/clear/removeStackFromSlot`) — M2 item 4.
- `TileEntity.validate()` needs `super.validate()` — M1 item 8, M11 item 1 (`TE-018`).
- `BlockCompressed` (MapColor ctor) gone → plain `Block`; `BlockCompressedPowered` is the only remaining compressed variant — M7 item 1.
- `canPlaceEntityOnSide` → `canBlockBePlaced`; `tryPlaceItemIntoWorld` → `ItemStack.onItemUse`; `destroyBlock` replaces `func_147480_a` — M5 items 2–3.
- `Blocks.fence` split into per-wood variants (`Blocks.oak_fence`) — M6 item 2.
- `EnumParticleTypes` replaces particle strings; `PlaySoundEvent17` → `PlaySoundEvent` — M1 item 6, M9a item 2 (`API-016`).
- `spawnRandomCreature` gone → weighted biome-list pick — M10a, M12 item 3.
- `BlockBush.canPlaceBlockAt` demands `canSustainPlant`; `IPlantable` loses `getPlantMetadata` — M10b (`WORLDGEN-017`).
- `doesContainerItemLeaveCraftingGrid` gone → `getRemainingItems` — M12 item 8.
- `EnumDifficulty` lives in `net.minecraft.world`, not `.util` — M13 §Tests.
- `getExplosionResistance` 6-arg gone → state-sensitive `(World,BlockPos,Entity,Explosion)`; `explosion.exploder` private — M9b item 3.
- `EntityItem.age` private with no setter; `setDead()` operative — M12 item 5.
- **No `ItemColors`/`BlockColors` tint stage** — M12 fix round 4 / M15 item 2 (`ITEM-018`).
- **No per-quad diffuse opt-out** in 1.8.9 `BakedQuad` — M3i (`RENDER-009`).
- `ItemModelMesher` per-meta cache is checked before the mesh → registering meta 0 pins the sprite — M12 fix round 4 (`ITEM-017`).
- `ForgeHooksClient.handleCameraTransforms` applies the perspective map instead of JSON `display` for `IPerspectiveAwareModel` — M3h.
- Third-person held items render inside `RendererLivingEntity` (`scale(-1,-1,1)`), requiring roll 170 for asymmetric full blocks — M15 fix round 13 (`RENDER-014`; `CONFLICT-063`).
- `RenderItem.renderQuads` overwrites baked vertex colours via `LightUtil.renderQuadColor`; use `builder.setQuadColored()`/`IColoredBakedQuad` — M15 fix round 12 (`ITEM-011`).
- `BlockContainer.getRenderType` returns −1 by default → override to 3 or the block is invisible — M10c (`RENDER-002`; `CONFLICT-064`).
- `ForgeHooks.onPickBlock` matches the hotbar by strict `isItemEqual` (item+damage)+tags — record `API-008`; M3k.
- Stitched sprites must be square/power-of-two (e.g. `rwtemaBlade.png` 18×87 fails) — M12 fix rounds 5/6 (`MODEL-012`).
- Extra Utilities source asset folder `assets/extrautils/` must be renamed to match lowercased modid `extrautilities` — M1 fix 2026-10-02 (`MODEL-010`).

## Reusable framework references (docs/core, docs/reference, docs/subsystems)
- Process/gates: `docs/core/PORTING_WORKFLOW.md` (EU milestone model cited as the exemplar for one-feature-per-milestone).
- Authority/conflicts: `docs/core/SOURCE_AUTHORITY.md` (no LICENSE found; conflicts not resolved).
- Baseline: `docs/core/TARGET_ENVIRONMENT.md` §2.
- Build/verify: `docs/core/VALIDATION_AND_TESTING.md` §3–§6 (EU build+reobf `javap` + Prism hash pattern).
- Vanilla/Forge facts: `docs/reference/MINECRAFT_1.8.9.md` (`getPickBlock`, model rules, texture atlas), `docs/reference/FORGE_1.8.9.md`.
- Subsystem recipes: `docs/subsystems/RENDERING.md` (baked vs TESR, held-item roll), `docs/subsystems/MODELS_AND_TEXTURES.md`, `docs/subsystems/TILE_ENTITIES_AND_DATA.md`, `docs/subsystems/WORLDGEN.md`, `docs/subsystems/NETWORKING.md`, `docs/subsystems/BLOCKS_AND_ITEMS.md`.
- Records: `MODEL-008/010/011/014/018/021/027`, `RENDER-014/015`, `TE-004/011/015`, `API-008`, `WORLDGEN-017`, `NET-006`, `ITEM-014/016`.

## Port-specific workarounds (labelled as workarounds)
- **(WORKAROUND) Baked JSON instead of TESR** for static geometry (M1–M11); ISBRH/IItemRenderer removed on 1.8.9 — `RENDERING.md`; `RENDER-001`.
- **(WORKAROUND) `setQuadColored()`/`IColoredBakedQuad`** to stop `RenderItem` overwriting the drum's baked tint (ModelDynBucket pattern) — M15 fix round 12.
- **(WORKAROUND) Pre-baked textures offline** replacing runtime texture stitching (verbatim math) — M9b item 4 (`MODEL-011`).
- **(WORKAROUND) Local chat instead of `PacketTempChat`** — "M9 precedent" reused M15 item 7; `ARCHITECTURE.md` lines 22–26.
- **(WORKAROUND) `getDescriptionPacket`/`onDataPacket` TE sync** — M3l precedent reused M15 (`TE-004`; `CONFLICT` around render-not-marked is general).
- **(USER-ORDERED DEVIATION) XU2 spike rendering backport** — user rejected the "no defect" verdict; source-XU2 geometry imported — M3g (`CONFLICT-062`).
- **(DEVIATION) `sendUsePacket` dropped** ("server runs the same path") — record `NET-006`, classified an unverified assumption; residual risk if client/server paths differ.
- **(DEVIATION) Spike sword not ported; other generator tiers + XU2 mechanics omitted** — `FEATURES.md` line 17; `PORTING_LOG.md` M11/M3g.
- **(WORKAROUND) `hasTileEntity` always true** (M3 item 3) was **reverted** as lower fidelity in M3b — `staging/_audit/extrautilities.md` §O.
