# IMPLEMENTATION_NOTES — Applied Energistics 1 (AE1), 1.6.4 → 1.7.10

> Target is **1.7.10**; these mappings are **reference-only** for the 1.8.9 framework
> (`staging/03_VERSION_SPECIFIC_KNOWLEDGE.md` §B.2). Slice-2/slice-3 notes are implemented; later notes are plan.

## Important implementation details
- **Deobf/licence:** source decompiled (547 files; 7,511 SRG replacements); licence flagged; private-use until user confirms (audit §B/§H).
- **Build:** offline scaffold builds green (`evidence\phase0_build.txt` etc. show `BUILD SUCCESSFUL` plus the recurring ForgeGradle 404).
- **Vertical slices** (see `PORTING_PLAN.md`); slice-3 artifact evidence `slice3_artifact.txt` classes=54, sha `d229f08f…` (vs `STATE.md`'s `d56e03a7…` — **CONFLICT-141 unresolved**).
- **Preserved source identity:** `appeng.*`, TE registry strings, NBT keys, config keys, unlocalized names, `AE` channel (`ARCHITECTURE.md` §Package/source identity).

## Target API differences (1.6.4 → 1.7.10)
From `API_DELTA.md` §§A–I (general 1.7.10 mapping; not 1.8.9):
- `Block(Material)`/`Item()` (no id ctors); `Block.blocksList[]`→`Block.blockRegistry`; `Item.itemsList[]`→`Item.itemRegistry` (§A).
- `world.getBlockId`→`world.getBlock`; `getBlockTileEntity`→`getTileEntity`; `setBlock` takes `Block`; `World.getBlockMetadata` present (**contrast with 1.8.9** where it is derived from `IBlockState`) (§B).
- `Icon`→`IIcon`; `IconRegister`→`IIconRegister`; `registerIcons` name unchanged; **no JSON model pipeline** (§C).
- `IInventory.getInvName`→`getInventoryName`; `isInvNameLocalized`→`hasCustomInventoryName`; `onInventoryChanged`→`markDirty`; `ISidedInventory.getAccessibleSlotsFromSide`→`getSlotsForFace` (§D).
- `@NetworkMod`/`IPacketHandler`/`Packet250CustomPayload`/`PacketDispatcher` removed → `SimpleNetworkWrapper`/`IMessage`/`IMessageHandler`; handlers on Netty thread; **no server `addScheduledTask`** → tick-drained queue (record **`NET-003`**) (§E).
- Tick registration bus split: `FMLCommonHandler.instance().bus()` for `TickEvent`, `MinecraftForge.EVENT_BUS` for world events (`REG-008`) (§F).
- `Configuration.getItem/getBlock` removed → `get(category,key,default)`; `WorldGenMinable` ctor `(Block,int,int,Block)` (§G).
- **Systems that must NOT be invented in 1.7.10:** `BlockPos`, `EnumFacing`, `IBlockState`, `IProperty`, `ITickable`, `EnumHand`, JSON blockstates/models, capability handlers (§I).
- `field_82253_i`→`field_146123_n`/`hovered` (§H).

## Reusable framework references (docs/core, docs/reference, docs/subsystems)
Refer to, do not duplicate. **Note: the framework's reference/subsystem docs target 1.8.9 — apply them to this port only where the 1.7.10 target matches.**
- `docs/core/SOURCE_AUTHORITY.md` (behaviour-vs-implementation, deviations), `docs/core/VALIDATION_AND_TESTING.md` (labels, build ritual), `docs/core/TARGET_ENVIRONMENT.md` §6 (deviation: this port is 1.7.10).
- `docs/subsystems/TILE_ENTITIES_AND_DATA.md`, `NETWORKING.md`, `RENDERING.md`, `BLOCKS_AND_ITEMS.md`, `COMMON_MIGRATION_PROBLEMS.md`, `CLIENT_SERVER_SEPARATION.md`.
- Extraction IDs: `TE-009` (chunkExists guard; `staging/extractions/07_tileentity_worlddata.md`), `NET-003` (`staging/extractions/05_networking_sync.md`), `U-021` (chunk-existence guard, `staging/01_UNIVERSAL_CANDIDATES.md`), `API-010`, `REG-008`.

## Port-specific workarounds (labelled as workarounds)
- **Manual `Tessellator` box** to bypass `renderBlocks`/ISBRH render recursion (`PORTING_LOG.md` "Client crash fix 3-1") — recorded as a workaround replacing the recursive inventory render.
- **`ChunkProvider.chunkExists` + lazy rebuild** guard to stop chunk-load recursion in `TileCableBase.validate()` (`PORTING_LOG.md` "Client fix 3-3"; record `TE-009`).
- **Live-compute cable connections** rather than trusting persisted masks (`PORTING_LOG.md` "Client fix 3-2").
- **One central queued network dispatcher** instead of per-packet ad-hoc scheduling (`ARCHITECTURE.md` lines 78–84; record `NET-003`).
- **Local stubs + `Loader.isModLoaded`** for optional integrations (`ARCHITECTURE.md` lines 94–102).
- **Local Maven mirror** for offline builds (`ASSUMPTIONS.md` §Toolchain; `ARCHITECTURE.md` §Build).
