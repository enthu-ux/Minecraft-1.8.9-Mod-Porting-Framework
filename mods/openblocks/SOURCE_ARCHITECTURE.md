# SOURCE_ARCHITECTURE — OpenBlocks
## Original mod architecture
OpenBlocks 1.7.4 for MC 1.12.2 is a large utilities mod built on the companion library **OpenModsLib 0.11.4**. The 1.8.9 port keeps `OpenBlocks-1.12.X/` as the primary authority (`ARCHITECTURE.md` §Standing constraints / intro) and — per a recorded decision — does **not** port OpenModsLib; it uses **per-feature local equivalents** (a local re-port of the `openmods.*` GUI/sync/inventory/RPC stack under the same package names) (`staging/_audit/openblocks.md` §C; `KNOWN_ISSUES.md` #1; CONFLICT-092).

## Important classes and systems
Per `FEATURES.md` `## COMPLETED` and matching `ARCHITECTURE.md` `## Decided` (all listed as user-confirmed; `staging/_audit/openblocks.md` §C):
- Hang Glider — `ItemHangGlider` + `EntityHangGlider` + renderer + vario/thermal + recipes + perspective-aware item model.
- Tank — `BlockTank` + `TileEntityTank` + `ItemTankBlock` + connected-frame smart model + TESR fluid + xpJuice fluid + harvest-stash NBT drops (16 buckets capacity).
- XP Drain + XP Shower — `BlockXPDrain`/`TileEntityXPDrain` + `BlockXPShower`/`TileEntityXPShower` + `EntityXPOrbNoFly`.
- Auto Enchantment Table — block/TE/container/GUI + book TESR + `VanillaEnchantLogic` + side-tab automation (30 levels).
- Auto Anvil — block/TE/container/GUI + `VanillaAnvilLogic` + `GuiComponentSprite` (45 levels).
- Vacuum Hopper — block/TE/container/GUI + nozzle smart model + shapeless recipe.
- Fan — `BlockFan` + `TileEntityFan` + `TileEntityFanRenderer` + `ModelFan` + `SyncableFloat`/`SyncableByte`.
- Last Stand enchantment — `EnchantmentLastStand` + `LastStandEnchantmentsHandler` (ID 180, UNCOMMON→weight 5).
- Elevator (basic only) — `BlockElevator` + `ElevatorActionHandler` + `ElevatorBlockRules` + movement packet.
- Sponge + Sponge On A Stick — `BlockSponge` + `ItemSpongeOnAStick` (config `spongeMaxDamage` 256, `spongeRange` 3, `spongeStickRange` 3).
- Slimalyzer — `ItemSlimalyzer` + active/inactive NBT-switched models + slime-chunk ping.
- JEI tab overlap — 1.8.9-targeted addition (side tabs report exclusion areas); optional local jar.
- Supporting ported `openmods.*` stack: `ContainerBase`, `GuiConfigurableSlots` + components, `SyncMap` + `Syncable*`, `GenericInventory`/`TileEntityInventory`/`ItemMover`, `SidedInventoryAdapter`/`SidedItemHandlerAdapter`, `SyncedTileEntity`/`OpenTileEntity`, `CommonGuiHandler`, RPC interfaces (`staging/_audit/openblocks.md` §C).

## Dependencies (required/optional/embedded; licenses)
- Required runtime: Forge for 1.8.9; OpenModsLib is **not** consumed as a real lib (per-feature local equivalents) (`KNOWN_ISSUES.md` #1).
- Optional: JEI 1.8.9 — optional local jar `lib-local/jei_1.8.9.jar`; absent → `openblocks/compat/jei/**` excluded (`ARCHITECTURE.md` §JEI; `staging/_audit/openblocks.md` §H).
- Embedded APIs: copied verbatim where possible — `DisplayListWrapper`, `Vario`/`IVarioController`, `openmods.utils.Diagonal` (`ARCHITECTURE.md` §Hang Glider/§Tank).
- License: upstream `LICENSE` files exist in `OpenBlocks-1.12.X/` and `OpenModsLib-1.12.X/` (audit inventory). Port-specific license: `NOT STATED`.

## Mechanics and data flow
- 1.12.2 source is the primary authority; everything is adaptation, not redesign (`ARCHITECTURE.md` intro).
- Use native 1.8.9 mechanisms rather than custom hacks: `ISmartBlockModel`/`ISmartItemModel`/`IPerspectiveAwareModel`; `S35PacketUpdateTileEntity` sync; old `IFluidHandler` + `FluidContainerRegistry` (no fluid caps); item-handler caps exist (`ARCHITECTURE.md` Tank/AutoEnchant/Hopper).
- 1.8.9 model/JSON rules: plain variant strings via `ModelBakery.addVariantName`/`registerItemVariants`; `"parent": "builtin/generated"` (not `item/generated`); hidden model `"parent": "builtin/entity"`; blockstates cannot serve item models; `block/block` parent absent (`ARCHITECTURE.md` §Hang Glider/§Auto Anvil).

## Important source locations
- `openblocks/OpenBlocks-1.8.9/docs/` — `PORT_STATUS.md`, `PORTING_LOG.md` (123 KB / 103 dated entries), `FEATURES.md`, `ARCHITECTURE.md` (56 KB), `KNOWN_ISSUES.md`.
- Read-only: `openblocks/OpenBlocks-1.12.X/README.md`; `openblocks/OpenModsLib-1.12.X/README.md` + `etc/notes.txt` + `etc/orientations/*.txt`.
- Audits: `staging/_audit/openblocks.md` §C/§I/§K.
