# SOURCE_ARCHITECTURE — Friendly Chests
## Original mod architecture
Friendly Chests (MC 1.12.2; upstream version `NOT STATED`) makes adjacent chests merge/behave "friendly". The 1.8.9 port is a **coremod + `@Mod` + access transformer (AT)**, no mixins (`Friendly-Chests-1.8.9/docs/ARCHITECTURE.md` §1; `PORTING_LOG.md` §Session 1). It replaces the source's implicit neighbour-scan merging with an explicit `ChestType` blockstate.

## Important classes and systems
- `api/` — `ChestType`, `IChestMatchable`, `BlockSource` (adapted) (`docs/PORT_STATUS.md` §Implementation status).
- Coremod — `ASMHandler` + `IASMClassTransformer` + 3 vanilla transformers (`TransformerBlockChest`, `TransformerTileEntityChest`, `TransformerVanillaDoubleChestItemHandler`) (`docs/PORT_STATUS.md` §Implementation status; `MIXIN-015` manifest: `FMLCorePlugin` + `FMLCorePluginContainsFMLMod` + `FMLAT`).
- Access transformer — `friendly_chests_at.cfg` (`isBlocked`/`func_176457_m`, `setNeighbor`/`func_174910_a`; later `TileEntity.field_145847_g` = raw `blockMetadata`) (`MIXIN-011`).
- `ChestMigrationHandler` (ChunkDataEvent Load/Save) — pre-existing vanilla doubles migrated to LEFT/RIGHT (`docs/ARCHITECTURE.md` §5; `MIXIN-010`).
- `ClientHandler` (fresh `StateMap` ignoring TYPE) (`docs/PORT_STATUS.md`).
- Mod class `FriendlyChests` (public `@Mod` constructor required — `REG-010`).
- Explicit `ChestType` blockstate (`UNDEFINED/SINGLE/LEFT/RIGHT`, meta `facing | type<<2`) replacing implicit neighbor-scan merging (`docs/ARCHITECTURE.md` §1).

## Dependencies (required/optional/embedded; licenses)
- Required: Forge 1.8.9 (coremod + AT + mod).
- Optional/cross-mod ASM targets in the 1.12.2 original: Atum ×5, Quark ×3, Lootr, CarryOn — none has 1.8.9 targets (`MIXIN-009`; `docs/KNOWN_ISSUES.md` item 3).
- License: no license file in the tree; `docs/KNOWN_ISSUES.md` §Blockers refers to the upstream "Mod Permissions License v1". Distribution is blocked pending jbRedwards' explicit permission.

## Mechanics and data flow
- Bypass the vanilla `canPlaceBlockAt` gate; delete it (`docs/ARCHITECTURE.md` §2; `PORTING_LOG.md` §Session 3).
- Minimal ASM scope: 3 vanilla classes + AT; generic `BlockChest` subclasses inherit support automatically via the default `Block.isEqualTo` matcher (`IChestMatchable` default) (`docs/ARCHITECTURE.md` §1/§4; `MIXIN-009`).
- Migration without capabilities/DataFixers: `ChunkEvent.Load` scan pairs pre-existing vanilla doubles into LEFT/RIGHT (`docs/ARCHITECTURE.md` §5).
- `isChestAt` must keep the `chestType` (normal/trapped) equality check; on the client it must read raw `blockMetadata` (TYPE bits are render-stripped by `getBlockMetadata()`) (`docs/ARCHITECTURE.md` §3; `MIXIN-011`; `TE-013`).

## Important source locations
- `Friendly-Chests-1.8.9/docs/` — `ARCHITECTURE.md`, `KNOWN_ISSUES.md`, `PORTING_LOG.md`, `PORT_STATUS.md`.
- `Friendly-Chests-1.8.9/src/main/resources/friendly_chests_at.cfg` (AT rules).
- Shared 1.8.9 ground-truth decompiled tree: `drum-port-1.8.9/build/tmp/recompileMc/sources` (`PORTING_LOG.md` §Session 2; cross-mod notes in `staging/_audit/baubles-friendlychests.md`).
- Audits: `staging/_audit/baubles-friendlychests.md` §C/§I/§K.
