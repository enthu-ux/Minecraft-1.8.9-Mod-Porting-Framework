# IMPLEMENTATION_NOTES — Friendly Chests
## Important implementation details
- Type-aware merge uses a `ChestType` blockstate with meta `facing | type<<2` (`LEFT/RIGHT/SINGLE/UNDEFINED`) (`docs/ARCHITECTURE.md` §1; `TE-013`).
- `IChestMatchable` default = `Block.isEqualTo`; generic `BlockChest` subclasses inherit the vanilla transformer (`docs/ARCHITECTURE.md` §1; `MIXIN-009`).
- Vanilla `canPlaceBlockAt` gate deleted; placement handled by `onBlockPlaced`/`onBlockPlacedBy` (`docs/ARCHITECTURE.md` §2; `PORTING_LOG.md` §Session 3).
- Migration via `ChunkEvent.Load` scan: pairs pre-existing vanilla doubles into LEFT/RIGHT (no capabilities/DataFixers on 1.8.9) (`docs/ARCHITECTURE.md` §5).
- `isChestAt` on the client must read raw `tile.blockMetadata` (AT on `TileEntity.field_145847_g`), because client `getBlockMetadata()` is render-stripped (TYPE bits removed) (`MIXIN-011`; `TE-013`).

## Target API differences (1.8.9 vs source)
- No `getStateForPlacement`; placement is `onBlockPlaced` + `onBlockPlacedBy` (`docs/ARCHITECTURE.md` §3; `PORTING_LOG.md` §Session 2).
- `onNeighborBlockChange(World, BlockPos, IBlockState, Block)` has no `fromPos` (`docs/ARCHITECTURE.md` §3).
- Bounds via `setBlockBoundsBasedOnState(IBlockAccess, BlockPos)`; no AABB fields (`docs/ARCHITECTURE.md` §3).
- `getLockableContainer(World, BlockPos)` replaces `getContainer(...)`; no `allowBlocking` param; `hasWorldObj()` replaces `hasWorld()` (`TE-006`).
- Meta uses 3D `getIndex()`; port encodes `getHorizontalIndex() | type<<2` (`docs/ARCHITECTURE.md` §3).
- `createBlockState(): BlockState` (class renamed in 1.9+); trapped chest is `new BlockChest(1)` (same class) (`docs/ARCHITECTURE.md` §3).
- No `ModelRegistryEvent` (bind at preInit end) (`API-003`; `PORTING_LOG.md` §Session 3).
- `util.math.BlockPos` → `util.BlockPos`; `IBlockSource` has no `getBlockState`; `WorldEvent.getWorld()` absent → `event.world`; `IChunkProvider.getLoadedChunk` absent → `ChunkProviderServer chunkExists + provideChunk` (`PORTING_LOG.md` §Session 3).
- `FMLLaunchHandler.isDeobfuscatedEnvironment` absent → use `Launch.blackboard`; FML `JavaAdapter` requires a public `@Mod` constructor (`REG-010`; `PORTING_LOG.md` §Session 3/§Session 4).
- `EventBus.register(Class)` registers nothing on 1.8.9 → use instance `@SubscribeEvent` methods (`REG-007`; `MIXIN-010`).
- SRG/mapping deltas: `onBlockAdded` = `func_176213_c` (differs from 1.12.2's `func_180633_a`); `isBlocked` = `func_176457_m`; `TileEntity.setNeighbor` has no MCP name (`PORTING_LOG.md` §Session 3).

## Reusable framework references (docs/core, docs/reference, docs/subsystems)
- `docs/core/TARGET_ENVIRONMENT.md` §2 (baseline), §4.2 (absent APIs: no capabilities/DataFixers, `hasWorldObj`), §4.3 (traps).
- `docs/core/VALIDATION_AND_TESTING.md` §2 (taxonomy), §3–§4 (build/deploy).
- `docs/reference/FORGE_1.8.9.md`, `docs/reference/MAPPINGS_AND_API_DISCOVERY.md`, `docs/reference/MINECRAFT_1.8.9.md`.
- `docs/subsystems/MIXINS_AND_ACCESS_TRANSFORMERS.md`, `TILE_ENTITIES_AND_DATA.md`, `EVENTS.md`, `REGISTRIES_AND_LIFECYCLE.md`, `CLIENT_SERVER_SEPARATION.md`.
- Record IDs: `MIXIN-009`, `MIXIN-010`, `MIXIN-011`, `MIXIN-015`, `REG-007`, `REG-010`, `TE-002`, `TE-006`, `TE-013`, `API-003`.

## Port-specific workarounds (labelled as workarounds)
- (WORKAROUND) Migrate pre-mod doubles via `ChunkEvent.Load` scanning rather than capabilities/DataFixers (which do not exist on 1.8.9) (`docs/ARCHITECTURE.md` §5).
- (WORKAROUND) Read raw `tile.blockMetadata` through an AT because the client `getBlockMetadata()` is render-stripped (`MIXIN-011`).
- (1.8.9-idiomatic) Event registration as instance `@SubscribeEvent` + `register(new ChestMigrationHandler())` (`REG-007`).
- (Fidelity) Client-side pairing prediction deliberately NOT added (kept the split-second pairing delay as vanilla-parity) (`PORTING_LOG.md` §Session 7).
