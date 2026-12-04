# IMPLEMENTATION_NOTES — Offhand Backport

## Important implementation details

- **Additive storage, not a unified index.** `@Unique ItemStack[] offHandInventory = new ItemStack[1]` on `InventoryPlayer` + `OffhandInventoryAccess`; `getSizeInventory()` stays 40. Rationale: 1.8.9 `ContainerPlayer` derives armor slots from `getSizeInventory()-1-k`, so appending an index would shift armor. (`ITEM-001`, `ITEM-002`)
- **NBT slot id `-106` (unsigned 150).** 1.9 serialises the offhand with `(byte)(k+150)`; injected at `func_70442_a` (writeToNBT) / `func_70443_b` (readFromNBT). (`ITEM-003`)
- **Lifecycle injections** into `dropAllItems func_70436_m`, `copyInventory func_70455_b`, `clear func_174888_l` so the additive field is dropped/copied/cleared. (`ITEM-004`)
- **GUI slot:** 1-slot `OffhandSlotInventory implements IInventory` wrapper + `Slot(wrapper,0,77,62)` at container **index 45**; `OffhandSlotInventory` keeps the vanilla size-40 container arithmetic intact (`GUI-008` confirms the generic transfer else-range is unchanged).
- **Superclass access:** `MixinContainer` targets `Container` and exposes `inventorySlots`/`func_75146_a` through `OffhandContainerAccess`; `MixinContainerPlayer` calls that interface. `@Invoker`/`@Accessor` only resolve members declared in the target class (`MIXIN-004`).
- **Swap:** one `SimpleNetworkWrapper` channel, one server-bound `SwapHandsPacket`; spectator validation server-side; 3-line rotate via `MinecraftServer.addScheduledTask` (handlers run off the game thread, `NET-002`). No client prediction.
- **Rendering:** third person mirrors the vanilla 1.8.9 right-hand chain and pre-sets `heldItemLeft=1`; HUD via `Post(HOTBAR)`; first person is camera-attached. (`ITEM-006`)
- **Mixin list:** 8 mixins incl. `MixinModelBiped` (audit §C/§M).

## Target API differences (1.8.9 vs source)

- 1.9 has no `InventoryPlayer` offhand field and no unified 41-slot index; 1.8.9 is `mainInventory[36]+armorInventory[4]` (size 40), NBT slots 0-35 / 100-103. (`ITEM-001`; `staging/03` §B.4)
- 1.9 `ContainerPlayer` appends the shield slot at index 45; 1.8.9's container has neither the slot nor the `empty_armor_slot_shield` sprite — the 1.8.9 client jar LACKS that sprite. (`ITEM-005`)
- The 1.8.9 vanilla held-item chain is right-hand only; there is no second-hand chain. (`ITEM-006`)
- `EnumHand`/offhand concepts do not exist in 1.8.9; `stack.stackSize` is a public field (`staging/03` §A.3; `API-016`).
- Mixin toolchain: no annotation processor on Gradle 2.7; CleanMix 0.7.2 rejects classic refmaps (`BUILD-015`, `MIXIN-001`/`002`).
- Framework homes: `docs/core/TARGET_ENVIRONMENT.md` §2 (baseline), `docs/reference/MINECRAFT_1.8.9.md` §1/§5, `docs/reference/FORGE_1.8.9.md` §8.

## Reusable framework references (docs/core, docs/reference, docs/subsystems)

- `docs/core/PORTING_PRINCIPLES.md` §2 (principles 1–8), §3 (applicability classes).
- `docs/core/SOURCE_AUTHORITY.md` §2/§3 (behaviour = source authority; implementation = target).
- `docs/core/TARGET_ENVIRONMENT.md` §2 (baseline), §3 (verified-target meaning).
- `docs/core/VALIDATION_AND_TESTING.md` §2 (verification taxonomy), §3–§4 (build/deploy ritual).
- `docs/reference/MINECRAFT_1.8.9.md` §1/§5; `docs/reference/FORGE_1.8.9.md` §8.
- `docs/subsystems/ITEMS_AND_INVENTORY.md` §4 (offhand case study); `docs/subsystems/MIXINS_AND_ACCESS_TRANSFORMERS.md` §3/§4; `docs/subsystems/GUI_AND_CONTAINERS.md` §2.2 (port the canvas, not just coords); `docs/subsystems/RENDERING.md` §2.4 (held items); `docs/subsystems/NETWORKING.md` §2.2 (threading).

## Port-specific workarounds (labelled as workarounds)

- **(WORKAROUND) SRG-direct, refmap-less mixins.** No AP on Gradle 2.7 and CleanMix 0.7.2 rejects classic owner-keyed refmaps → `@Inject(method="func_...")` strings, `@Accessor("field_...", remap=false)`, `remap=false` everywhere, refmap deleted. Driven by the CleanMix format mismatch (`BUILD-015`, `MIXIN-002`).
- **(WORKAROUND) Interface + forwarder pattern** for members that live in a superclass (`OffhandInventoryAccess`, `OffhandContainerAccess`, `OffhandGuiAccess`), since casting to the `@Mixin` class `ClassCastException`s (`MIXIN-004`, `MIXIN-008`).
- **(WORKAROUND) Inventory-texture override** supplies the absent 1.9 shield sprite/art; documented as a private, client-side, resources-only deviation (`ITEM-005`; `RENDERING.md` §M4). The exact pasted region is a retained contradiction (CONFLICT-081).
- **(DEVIATION) First-person camera-attached render** ("TAIL + FIXED, no vanilla hand chain, no arm mesh — logged deviations"); visually "too high/flat vs 1.9" (`ITEM-006`).
- **(DISCIPLINE) TEMP probe → verify → remove before commit**, and hash-matched Prism copy with "no Gradle between verify/copy" (`BUILD-011`, `BUILD-016`; audit §N).
