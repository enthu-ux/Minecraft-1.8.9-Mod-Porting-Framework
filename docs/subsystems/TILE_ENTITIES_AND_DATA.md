# TILE_ENTITIES_AND_DATA
### Subsystem: TileEntities, NBT, client sync, and world data

- **Owns:** TE registration/persistence/sync recipe. **Facts** from `MINECRAFT_1.8.9.md` §6 and `FORGE_1.8.9.md` §2/§5.
- **Evidence:** `staging/extractions/07_tileentity_worlddata.md` (`TE-*`), `05_networking_sync.md` (`NET-*`). Status per `docs/core/VALIDATION_AND_TESTING.md`.

## 1. Decision tree

```
New TE class?                 → register ONCE with a unique id (duplicate = crash)   [TE-001/REG-017]
Persisted state?              → writeToNBT/readFromNBT (source-identical keys)      [TE-010]
Client-visible live state?    → getDescriptionPacket → S35 + markBlockForUpdate     [TE-004/NET-004]
Block state change same block → extend shouldRefresh for identity properties        [TE-002]
Metadata used?                → bijective getMetaFromState; client meta is stripped [TE-013]
Container contents on break?  → stash live TE NBT; prefer in getDrops               [TE-011]
Neighbour probing?             → guard with chunkExists before touching neighbours  [TE-009]
```

## 2. Recipes

### 2.1 Registration & identity
- Register every TE class (including **base** classes) exactly once, with a unique id; preserve the source's TE id strings, NBT keys, and registry names (`TE-001`, `TE-012`, `TE-020`).
- Duplicate id → `IllegalArgumentException: Duplicate id` at registration (`REG-017`).

### 2.2 NBT
- `writeToNBT`/`readFromNBT` with source-identical keys; 1.8.9 NBT stores item ids as registry-name `String`s, so cross-version saves are incompatible (`TE-010`).
- Restore capacity/level **before** energy (see `ENERGY_AND_CAPABILITIES.md`) (`ENERGY-006`).
- `hasKey`-guard new keys so pre-fix saves read a safe default (`TE-005`).

### 2.3 `shouldRefresh`
- The source pattern `oldState.getBlock() != newState.getBlock()` misses same-block upgrades. Return `true` when a **stored identity property** changes, comparing all properties **except** those supplied by `getActualState` (`facing`/`active`/`recipe`) (`TE-002`).

### 2.4 Client sync
- Override `getDescriptionPacket`/`onDataPacket` to ship `writeToNBT`/`readFromNBT`; call `markBlockForUpdate(pos)` on live change (`TE-004`, `NET-004`).
- 1.8.9 chunk packets carry only `writeToNBT` and there is no update-tag; the S35 handler applies data but does **not** re-render — also call `markBlockRangeForRenderUpdate` (`TE-005`, `NET-009`).

### 2.5 Metadata
- Make `getMetaFromState`/`getStateFromMeta` **bijective** (a constant collapses states → chunk corruption) (`TE-013`).
- On the client, `getBlockMetadata()` is render-stripped; if exact metadata is needed, widen the raw field with an AT and read `tile.blockMetadata` (`TE-013`, `MIXIN-011`).

### 2.6 Containers on break
- Prefer the live TE NBT in `getDrops`; default break paths call an NBT-aware drop, so an empty drop means the live TE lookup failed (`TE-011`; OpenBlocks root cause `UNRESOLVED`).

### 2.7 World time / side
- Use `getTotalWorldTime()` for intervals (`TE-007`, `API-013`).
- Use `getEffectiveSide()` where single-player correctness matters (`TE-008`, `API-015`).
- `validate()` must call `super.validate()` (`TE-018`).
- `worldObj` is protected → use `getWorld()` (`TE-019`).

### 2.8 Chunk recursion
- Guard neighbour loads with `ChunkProvider.chunkExists` (+ lazy rebuild) before probing during `validate()` (`TE-009`, `GUI-009`).

## 3. Failure cases

| Failure | Cause | Record |
|---|---|---|
| Server crash at registration | duplicate TE id | `TE-001` |
| Client never updates an upgraded machine | over-broad `shouldRefresh` | `TE-002` |
| Chunk corruption | non-bijective `getMetaFromState` | `TE-013` |
| Client always decodes SINGLE | read render-stripped `getBlockMetadata()` on client | `TE-013`, `MIXIN-011` |
| Client data stale after S35 | no render-range update | `NET-009` |
| `StackOverflowError` on chunk load | neighbour probing without `chunkExists` | `TE-009` |
| Empty tank drop | live TE lookup / NBT not stashed | `TE-011` (`UNRESOLVED`) |
| Ghost tile shadows restored TE | `Chunk.setBlockState` auto-creates a TE | `TE-017` |

## 4. Verification

- `TE-001/002/004` → `SERVER`/`USER`.
- `TE-005/010/013` → `BUILD`/deploy.
- `TE-009` → server smoke.
- `TE-011`/`TE-017` → `USER` (per docs); OpenBlocks root cause `UNRESOLVED`.

## 5. Missing verification

- OpenBlocks tank drop root cause — `UNRESOLVED`.
- Refined Storage drive-disk client visibility — `UNVERIFIED` (deploy hash verified, client not).
- No dedicated-server test for several mods (`docs/KNOWN_LIMITATIONS.md`).

## 6. References

- `docs/reference/MINECRAFT_1.8.9.md` §6; `docs/reference/FORGE_1.8.9.md` §2/§5.
- `docs/subsystems/NETWORKING.md`, `ENERGY_AND_CAPABILITIES.md`, `COMPATIBILITY.md`.
- `staging/extractions/07_tileentity_worlddata.md`.
