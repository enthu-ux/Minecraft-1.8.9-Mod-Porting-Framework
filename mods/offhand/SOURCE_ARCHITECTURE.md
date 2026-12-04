# SOURCE_ARCHITECTURE — Offhand Backport

## Original mod architecture

- A from-vanilla backport: the 1.9 offhand mechanic ported to 1.8.9 for Forge via MixinBooter 11.17 / CleanMix 0.7.2 with SRG-direct, refmap-less mixins. [audit §B/§C; `staging/04_MOD_SPECIFIC_KNOWLEDGE.md` §10]
- Scope lock (`offhand/PORTING_STATUS.md` §Scope lock): "Milestone 1: **minimal slot first** — offhand slot + persistence + swap key + inventory GUI + rendering. Full dual use/attack deferred."
- 1.9 source facts: offhand is `ItemStack[1]` `field_184439_c`; `getSizeInventory` = 41 (main 0-35, armor 36-39, offhand 40); `ContainerPlayer` appends `new Slot(playerInventory, 40, 77, 62)` at container index 45 with `getSlotTexture()="minecraft:items/empty_armor_slot_shield"`; swap key `new KeyBinding("key.swapHands", 33, "key.categories.inventory")`, C07 `SWAP_HELD_ITEMS`. [audit §K; `staging/03` §B.4]

## Important classes and systems

- **Storage (additive):** `@Unique ItemStack[] offHandInventory = new ItemStack[1]` added to `InventoryPlayer` via `MixinInventoryPlayer`, plus the `OffhandInventoryAccess` interface API; `getSizeInventory` stays 40. (audit §C; `ITEM-001`)
- **NBT persistence:** write/read injects on `func_70442_a` (`writeToNBT`) / `func_70443_b` (`readFromNBT`); offhand NBT slot id `-106` (unsigned 150). (audit §C; `ITEM-003`)
- **Lifecycle coverage:** injects into `dropAllItems func_70436_m`, `copyInventory func_70455_b`, `clear func_174888_l`. (audit §C; `ITEM-004`)
- **Swap key / networking:** F keybind via `ClientRegistry` + `KeyInputEvent`; one server-bound `SimpleNetworkWrapper` message `SwapHandsPacket`; server-side spectator validation + a 3-line rotate via `addScheduledTask`. (audit §C; `NET-001`/`NET-002`)
- **Inventory GUI slot:** a 1-slot `OffhandSlotInventory implements IInventory` wrapper + `Slot(wrapper,0,77,62)` at container index 45; the 1.9 crafting layout ported (result `144,36 → 154,28`, grid `88,26 → 98,18`, label `86,16 → 97,8`). (audit §C; `ITEM-005`; `GUI-007`)
- **Container/GUI mixins:** `MixinContainer` + `OffhandContainerAccess` forwarder for the superclass `addSlotToContainer`/`func_75146_a`; `MixinGuiInventory` in the config `"client"` section; `OffhandGuiAccess`. (audit §C/§N; `MIXIN-004`)
- **Rendering (M5):** first-person camera-attached render; third-person mirrored vanilla chain with pre-set `heldItemLeft=1`; HUD slot via `Post(HOTBAR)`; `MixinModelBiped`. (audit §C; `ITEM-006`)
- **Sided proxies:** `CommonProxy` / `client.ClientProxy`. (audit §C)
- **Mixin wiring:** 8 mixins incl. `MixinModelBiped`; SRG-direct, refmap-less, `remap=false`; discovered via manifest `MixinConfigs: mixins.offhand.json`. (audit §C; `MIXIN-001`–`008`; `BUILD-015`)

## Dependencies (required/optional/embedded; licenses)

- **Required:** Minecraft 1.8.9 + Forge 11.15.1.2318 (`offhand/DEPENDENCIES.md` §Required; `offhand/PORTING_STATUS.md` §Scope lock); hard `required-after:mixinbooter` (`offhand/ARCHITECTURE.md`; `offhand/DEPENDENCIES.md`). [audit §C]
- **MixinBooter 11.17:** consumed as the published jar, never built or bundled ("compile-only"; mod jar ships "zero org/spongepowered" classes). [audit §I/§K; `MIXIN-001`]
- **Optional:** `NOT STATED` in the audited docs.
- **Embedded:** `offhand/MixinBooter-main/` is vendored upstream source (README/CHANGELOG/consumer-test) — not project-authored; not shipped. [audit §A]
- **Licenses:** audit excluded license files as noise; `offhand/RENDERING.md` §M4 records a license stance for the texture override: pasted Mojang UI chrome, "Private mod, not for distribution". [audit §A/§H]

## Mechanics and data flow

1. **Persistence:** `MixinInventoryPlayer` writes the offhand `ItemStack` into the player NBT `NBTTagList` at slot byte `-106` (unsigned 150) on `func_70442_a` and reads it on `func_70443_b`; a fresh world starts empty. (`ITEM-003`)
2. **Death/dimension/clear:** the additive field is included in `dropAllItems`, `copyInventory`, `clear` by injection, since vanilla 1.8.9 methods only iterate main+armor arrays. (`ITEM-004`)
3. **Swap:** F → `SwapHandsPacket` (server-bound) → server validates spectator state and performs a 3-line rotate on a scheduled task → container-tick sync-back. No client prediction. (audit §C/§G)
4. **GUI:** `ContainerPlayer` receives a new 1-slot wrapper at index 45; `MixinGuiInventory` draws the "Crafting" label; the offhand sprite comes from an overridden `inventory.png`. (`ITEM-005`; `GUI-007`)
5. **Rendering:** third person renders through the mirrored vanilla right-hand chain; first person uses a camera-attached render (documented deviation). (`ITEM-006`)

## Important source locations

- Documentation: `offhand/ARCHITECTURE.md`, `offhand/PORTING_STATUS.md`, `offhand/PORTING_LOG.md`, `offhand/RENDERING.md`, `offhand/FEATURES.md`, `offhand/DEPENDENCIES.md`, `offhand/MixinBooter-main/*` (vendored).
- Non-doc artifacts consulted: `offhand/build.gradle`, `offhand/src/main/resources/mcmod.info`, `offhand/src/main/resources/mixins.offhand.json`. [audit §A]
- Audit/extractions: `staging/_audit/offhand-189fix.md` §A–§Q; `ITEM-001`…`007`; `MIXIN-001`…`008`; `BUILD-015`; `GUI-007`; `staging/04` §10.
- Framework references: `docs/core/TARGET_ENVIRONMENT.md` §2, `docs/core/SOURCE_AUTHORITY.md` §2/§3, `docs/reference/MINECRAFT_1.8.9.md` §1/§5, `docs/reference/FORGE_1.8.9.md` §8, `docs/subsystems/ITEMS_AND_INVENTORY.md` §4, `docs/subsystems/MIXINS_AND_ACCESS_TRANSFORMERS.md` §3/§4, `docs/subsystems/GUI_AND_CONTAINERS.md` §2.2.
- The mod Java/mixin sources exist under `offhand/src/**` but were declared noise (read-only); this document records architecture only. [audit §A]
