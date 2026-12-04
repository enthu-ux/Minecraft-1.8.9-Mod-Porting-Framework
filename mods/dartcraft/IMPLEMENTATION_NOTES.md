# IMPLEMENTATION_NOTES — DartCraft

> Port-specific implementation detail, preserved from `staging/_audit/dartcraft.md` and the DartCraft
> docs. Universal patterns are referenced by path/record ID, not restated. Workarounds are labelled
> `(WORKAROUND)`.

## Important implementation details

- **Boundary-first, core compat-free:** "Core has zero hard compat imports; IC2/TE checks live in `compat/`" (`DEVIATIONS.md` #4; `M12_FEASIBILITY.md` §4 item 4). Compat is registered but mostly disabled via `CompatModules.init()` in `postInit` (`M12_FEASIBILITY.md` §4 item 3).
- **BC isolation `(WORKAROUND)`:** every BuildCraft tile reference was moved into `BCCompatTiles` to fix `NoClassDefFoundError: TileForceEngineBC` in a no-BC boot (`PORTING_LOG.md` §"2026-12-03 - M12 Phase B: BuildCraft MJ power"; `COMPAT-006`).
- **Networking:** 15 message classes on one `SimpleNetworkWrapper`; fresh discriminators `0–14`; each class carries its 1.5.2 numeric `id` as a payload field (legacy handler/FX numbers kept verbatim); registered in `NetworkHandler.init` (preInit) (`M03_FEASIBILITY.md` §2/§3; `NET-008`).
- **Ghost-tile purge** (TileBox): `Chunk.setBlockState:733-741` auto-creates an empty TE that shadows the restored one → purge it (`removeTileEntity` after `setBlockState`, before install) + `updateContainingBlockInfo()` (`PORTING_LOG.md` §"2026-09-20 — ghost-tile hunt"; `KNOWN_ISSUES.md` C1; `TE-017`).
- **GUI side-tabs:** copy the real Thermal Expansion 1.8.9 CoFH tab framework into `bluedart.*` (`gui/GuiRoot`, `gui/SessionVars`, `gui/element/ElementRoot`, `gui/element/TabRoot` (TE source verbatim, only skin paths changed), `render/IconRegistry`, `render/RenderUtils`, `util/CoreUtils`, `client/GuiIconRegistrar`); delete `GuiTab.java`; register icons via `TextureStitchEvent.Pre`; keep 1.5.2 tab content and `overlayColor` (energy `0xD43B11`, info `0x1292EC`, error `0xFF0000`) (`GUI-004`; `DEVIATIONS.md` #22; `KNOWN_ISSUES.md` C13).
- **Machine render:** engine = TESR (piston/trunk animation + active/inactive trunk skin swap); infuser/frame = static multi-element baked models (`DEVIATIONS.md` #18; `M08_FEASIBILITY.md` UPDATE 2026-11-30). Infuser skin bottom half is 100% transparent; engine skin whites are transparent (flattened over white) (`PORTING_LOG.md` §"2026-10-04 - M08 faithful machine shapes").
- **Ore glow:** baked fullbright overlay, no TESR (`DEVIATIONS.md` #15).
- **Textures:** non-square textures are rejected by the 1.8.9 stitcher ("broken aspect ratio and not an animation"); fixed by square crops / flat solid texture for thin parts (`PORTING_STATUS.md` §"Key discoveries"; `M08_FEASIBILITY.md` §3; `DEVIATIONS.md` #19; `MODEL-012`).
- **`bluedart.fly` was never a registered sound** (only `fly1`–`fly3`) (`PORTING_STATUS.md` §"Key discoveries").
- **Wrench dismantle** drops meta 0 (`DEVIATIONS.md` #12); decode table = glass/pane/bookshelf/enchantTable/enderChest/ice/dragonEgg/web (`PROVENANCE.md`).
- **Pickup delay** 10 ticks (not 1.5.2's 40) (`DEVIATIONS.md` #7).
- **Infuser collision footprint** = full cell `0,0,0 → 1,0.7,1` (QoL deviation) (`DEVIATIONS.md` #20; `KNOWN_ISSUES.md` #9).
- **`PacketHandler.java:100` fallthrough fixed** (`DEVIATIONS.md` #5).
- **Machine item models** named after block registry names (`DEVIATIONS.md` #21; `KNOWN_ISSUES.md` C15).
- **Deploy target:** DartCraft deploys to `...\instances\1.8.9(2)\minecraft\mods`; earlier instances `1.8.9`, `1.8.9(1)`, `1.8.9(3)` are DIFFERENT and must not be used (`HANDOFF.md` §2; `BUILD-019`).

## Target API differences (1.8.9 vs source)

Transcribed from `PORTING_STATUS.md` §"Key discoveries", the feasibility docs, and audit §K.
Universal recipes live in `docs/subsystems/*` and `docs/reference/*`.

- **Packages/names:** `cpw.mods.fml.*` → `net.minecraftforge.fml.*`; `ForgeDirection` → `EnumFacing`; `ChunkCoordinates` → `BlockPos`; `TileEntity.xCoord/yCoord/zCoord` → `getPos()` (`REG-009`; `TE-019`; `API-015`).
- **Liquids:** `LiquidStack/LiquidTank/ITankContainer/LiquidContainerRegistry` gone → Forge Fluids (`FluidStack`/`FluidTank`/`IFluidHandler`) (`ENERGY-009`; `M08_FEASIBILITY.md` §2).
- **Icons/models:** `Icon`/`IconRegister` → `TextureAtlasSprite`/`TextureMap`; per-icon registration replaced by JSON models (`MODEL-011`; `MODEL-012`). `registerTESRItemStack` rejected — passes null TE + no stack (dead for per-stack renders); TileBox uses `ItemMeshDefinition`; chest-family via dummy-TE TEISR (`SOURCE_MAP.md` §M02; `DEVIATIONS.md` #2/#11).
- **Rendering:** `BlockContainer.getRenderType()` default is `-1` → override to `3` or the block is invisible (`RENDER-002`). `ISimpleBlockRenderingHandler`/custom render types gone → baked models or TESR (`RENDER-001`/`RENDER-017`).
- **Block/registry:** numeric block/item IDs gone → registry-name strings (`M04_FEASIBILITY.md` §3; `REG-015`). `setBlockBounds` has no state param (`PORTING_STATUS.md` §"Key discoveries").
- **Recipes:** `IRecipe.getRemainingItems` required on 1.8.9 (`PORTING_LOG.md` §"2026-09-20 — M04 Phase B implement").
- **Tiles/sync:** `MovingObjectPosition.getBlockPos()`, `Chunk.getWorld()`, `S35PacketUpdateTileEntity`; `Packet132TileEntityData` → `SPacketUpdateTileEntity`; TE sync via description packets + `detectAndSendChanges`/`updateProgressBar` (`PORTING_LOG.md` §"2026-09-20 — M05 Phase B2"; `M05_FEASIBILITY.md` §2; `M08_FEASIBILITY.md` §2; `TE-004`). `ITileEntityProvider` required for TE creation (`PORTING_LOG.md` §"2026-09-20 — M05 Phase B2").
- **Tools/armor:** `MinecraftForge.setToolClass` → `Item.setHarvestLevel` + `ItemTool`; `EnumHelper.addToolMaterial(String,int,int,float,float,int)`, `EnumHelper.addArmorMaterial(String,int,int[],int)` (`M06_FEASIBILITY.md` §2; `M07_FEASIBILITY.md` §2). `Item.getArmorTexture(ItemStack,Entity,int,String)` called via `ForgeHooksClient` (`PORTING_STATUS.md` §"Key discoveries").
- **Ticking:** `ITickHandler`/`ITickType` gone → `ClientTickEvent`/`ServerTickEvent`/`RenderWorldLastEvent` (`M07_FEASIBILITY.md` §2).
- **Lifecycle:** `@PreInit`/`@Init`/`@PostInit` → `@Mod.EventHandler` + `FML*Event` (`REG-009`).
- **Other name changes proven by compiler/jar:** `isBlockSolid`; `crafters`+`onCraftGuiOpened`; `ITickable.update`; `canUpdate` gone; `getMaxStackSize` on `ItemStack`; `GuiTextField(int,FontRenderer,…)`; `addItemStackToInventory` returns boolean; `getEntitiesWithinAABB` returns `List<Entity>`; `PotionEffect(int,int,int,boolean,boolean)`; `rayTraceBlocks` 5-arg; `MONSTER`; `Block.soundTypeWood`; `sendToDimension(msg,dimId)`; `mouseClicked` throws `IOException`; `renderToolTip` split; `ENCHANT` stable (`PORTING_STATUS.md` §"Key discoveries").
- **Capabilities (M07):** `75100_b` = `isFlying` / `75101_c` = `allowFlying` — **inverted from memory** (`PORTING_STATUS.md` §"Key discoveries"; `PORTING_LOG.md` §"2026-09-28 - M07").
- **Mappings decodes:** `71950_I`=coal, `72101_ab`=cloth=wool, `77743_bc`=cookie, `72043_aJ`=lever (`PORTING_STATUS.md` §"Key discoveries"). `stable_22` mappings live in the Gradle cache at `de/oceanlabs/mcp/mcp_stable/22/fields.csv` (`HANDOFF.md` §2; `BUILD-022`).
- **ModelBox face-UV layout** for mapping Techne skins to baked models (`PORTING_STATUS.md` §"Key discoveries"; `PORTING_LOG.md` §"2026-10-04 - M08 exact-UV").
- **Diagnostics** appear in the instance's `logs/fml-client-latest.log` as `[Server thread/INFO] [STDOUT/]`, never `latest.log` (`PORTING_STATUS.md` §"Key discoveries"; `HANDOFF.md` §2).

## Reusable framework references (docs/core, docs/reference, docs/subsystems)

| DartCraft concern | Framework reference (do not duplicate) |
|---|---|
| Build/verification labels, build→reobf→deploy ritual | `docs/core/VALIDATION_AND_TESTING.md` (`BUILD-002`–`016`) |
| Target baseline / absent-API facts | `docs/core/TARGET_ENVIRONMENT.md`, `docs/reference/MINECRAFT_1.8.9.md`, `docs/reference/FORGE_1.8.9.md` |
| Symbol proof (SRG/MCP, `javap`, AT re-derivation) | `docs/reference/MAPPINGS_AND_API_DISCOVERY.md` (`BUILD-005/006/018`) |
| Source authority / conflicts | `docs/core/SOURCE_AUTHORITY.md` |
| Registration, `@ObjectHolder`, lifecycle | `docs/subsystems/REGISTRIES_AND_LIFECYCLE.md` (`REG-*`) |
| Client/server side safety | `docs/subsystems/CLIENT_SERVER_SEPARATION.md` (`REG-001`–`006`, `NET-010`) |
| JSON models, blockstates, texture stitching | `docs/subsystems/MODELS_AND_TEXTURES.md` (`MODEL-*`) |
| Baked vs TESR, vertex formats, held-item | `docs/subsystems/RENDERING.md` (`RENDER-*`, `ITEM-014`) |
| Packets/threading/sync | `docs/subsystems/NETWORKING.md` (`NET-*`) |
| TE registration/NBT/description sync | `docs/subsystems/TILE_ENTITIES_AND_DATA.md` (`TE-*`) |
| GUI/container/slot rules | `docs/subsystems/GUI_AND_CONTAINERS.md` (`GUI-*`) |
| Energy/RF interop, capabilities | `docs/subsystems/ENERGY_AND_CAPABILITIES.md` (`ENERGY-*`) |
| Compat/vendoring/classpath | `docs/subsystems/COMPATIBILITY.md` (`COMPAT-*`) |
| Recurring pitfalls pre-flight | `docs/subsystems/COMMON_MIGRATION_PROBLEMS.md` |

## Port-specific workarounds (labelled)

1. **`BCCompatTiles` BC-reference isolation** `(WORKAROUND)` — defers JVM resolution of BuildCraft tile classes so a no-BC boot does not throw `NoClassDefFoundError` (`COMPAT-006`; `PORTING_LOG.md` §"2026-12-03 - M12 Phase B").
2. **Legacy numeric packet IDs carried as payload fields** `(WORKAROUND)` — preserves 1.5.2 handler tables/FX numbers while using fresh `SimpleNetworkWrapper` discriminators `0–14` (`M03_FEASIBILITY.md` §3; `NET-008`).
3. **Guarded reflection/no-op compat stubs** `(WORKAROUND)` — `bluedart.compat`, one class per `integration/*`, each `load()` no-op/reflection by default, real work only behind `Loader.isModLoaded` + config (`M12_FEASIBILITY.md`; `COMPAT-005`/`COMPAT-006`). Reflection drift across 1.8.9 compat-mod versions is an explicit risk (`M12_FEASIBILITY.md` §10).
4. **Registry-name storage replacing numeric IDs** — modernization choice; format string-based (`M04_FEASIBILITY.md` §3).
5. **Ghost-tile purge** (see above) — required by the 1.8.9 `Chunk.setBlockState` auto-creation path (`TE-017`).
6. **Full-cell infuser collision footprint** — intentional QoL deviation, not a faithful-port artifact (`DEVIATIONS.md` #20; `KNOWN_ISSUES.md` #9).
